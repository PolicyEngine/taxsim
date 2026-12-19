#!/usr/bin/env python3
"""Split a fixed-form taxsim.f into a new directory using tools/units.tsv."""

import argparse
import re
from collections import defaultdict
from pathlib import Path

MAP = Path(__file__).with_name("units.tsv")
# Fixed form ignores spaces in keywords and identifiers. Match a whole
# statement only where a definition can begin.
UNIT = re.compile(
    rb"(?:program|blockdata|(?:recursive|pure|impure|elemental)*subroutine)"
    rb"([a-z]\w*)(?:\([\w,*]*\))?"
)
# Only functions can have a type prefix. Without the argument list,
# "integer function b" can declare the variable functionb in an unnamed main.
FUNCTION = re.compile(
    rb"(?:recursive|pure|impure|elemental|"
    rb"(?:doubleprecision|real|integer|logical|complex|character)"
    rb"(?:\*(?:\d+|\(\*\))|\([^()]*\))?)*"
    rb"function([a-z]\w*)\((?:[a-z]\w*(?:,[a-z]\w*)*)?\)(?:result\([a-z]\w*\))?"
)
END = re.compile(rb"end(?:(?:program|blockdata|subroutine|function)\w*)?")


def read_map():
    owners = {}
    filenames = {}
    for number, raw in enumerate(MAP.read_bytes().splitlines(), 1):
        try:
            row = raw.decode("utf-8")
        except UnicodeDecodeError as error:
            raise ValueError(f"{MAP}:{number}: invalid UTF-8") from error
        match = re.fullmatch(r"(\w+)\t([\w-]+\.for)", row)
        if not match:
            raise ValueError(f"{MAP}:{number}: expected a unit, a tab and a .for filename")
        name, filename = match.groups()
        name = name.lower()
        if name in owners:
            raise ValueError(f"{MAP}:{number}: duplicate mapping for {name}")
        other = filenames.setdefault(filename.casefold(), filename)
        if other != filename:
            raise ValueError(f"{MAP}:{number}: {filename} conflicts with {other}")
        owners[name] = filename, number
    return owners


def statement_field(line):
    """Return the continuation flag and columns 7-72 of a fixed-form card."""
    line = line.rstrip(b"\r\n")
    if line.startswith((b"c", b"C", b"*", b"!")) or line[:5].lstrip(b" ").startswith(b"!"):
        return False, b""
    tab = line[:6].find(b"\t")
    if tab >= 0:
        # A leading tab advances to the statement field. A nonzero digit
        # immediately after it occupies the continuation column instead.
        rest = line[tab + 1:]
        continued = bool(rest) and rest[0] in b"123456789"
        line = (b"     " if continued else b"      ") + rest
    field = line[6:72].strip()
    if field.startswith(b"!"):
        return False, b""
    return line[5:6] not in (b"", b" ", b"0"), field


def is_comment_or_blank(line):
    return not statement_field(line)[1]


def statements(lines):
    """Yield the first physical line index and compact text for each statement."""
    parts = []
    for i, line in enumerate(lines):
        continued, field = statement_field(line)
        if not field:
            continue
        if b";" in field:
            raise ValueError(f"line {i + 1}: semicolon in statement field")
        if not continued:
            if parts:
                yield start, b"".join(parts)
            start = i
            parts = []
        elif not parts:
            raise ValueError(f"line {i + 1}: unexpected continuation")
        # Only headers and structural statements are inspected. Keep the
        # original lines intact for output, including comments and padding.
        parts.append(b"".join(field.partition(b"!")[0].lower().split()))
    if parts:
        yield start, b"".join(parts)


def unit_headers(lines):
    """Yield top-level definitions. Procedures after CONTAINS stay in their host."""
    depth = 0
    need_header = True
    for i, statement in statements(lines):
        if depth and END.fullmatch(statement):
            depth -= 1
            need_header = True
        elif need_header:
            match = UNIT.fullmatch(statement) or FUNCTION.fullmatch(statement)
            if not match:
                raise ValueError(f"line {i + 1}: unnamed or unsupported program unit")
            if depth == 0:
                yield i, match[1].decode("ascii")
            depth += 1
            need_header = False
        elif statement == b"contains":
            need_header = True
        elif statement.startswith((b"interface", b"abstractinterface", b"include'", b'include"')):
            raise ValueError(f"line {i + 1}: unsupported INTERFACE or INCLUDE")
    if depth:
        raise ValueError(f"line {i + 1}: missing END for program unit")


def split(lines, owners):
    seen = {}
    starts = []
    for i, name in unit_headers(lines):
        if name in seen:
            raise ValueError(f"line {i + 1}: duplicate unit {name} (first on line {seen[name]})")
        if name not in owners:
            raise ValueError(f"line {i + 1}: unit {name} is missing from {MAP}")
        seen[name] = i + 1

        start = 0
        if starts:
            start = i
            while start and is_comment_or_blank(lines[start - 1]):
                start -= 1
        starts.append((name, start))

    missing = [
        f"{MAP}:{row}: mapped unit missing from input: {name}"
        for name, (_, row) in owners.items() if name not in seen
    ]
    if missing:
        raise ValueError("\n".join(missing))
    if not starts:
        raise ValueError("no program units found in input")

    files = defaultdict(list)
    for i, (name, start) in enumerate(starts):
        end = starts[i + 1][1] if i + 1 < len(starts) else len(lines)
        filename, _ = owners[name]
        files[filename].extend(lines[start:end])
    return files


def write_files(destination, files):
    # An existing directory must never enter the cleanup path.
    destination.mkdir(parents=True)
    created = []
    try:
        for filename, lines in files.items():
            path = destination / filename
            with path.open("xb") as out:
                created.append(path)
                out.writelines(lines)
    except BaseException:
        for path in created:
            path.unlink()
        destination.rmdir()
        raise


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path, help="joined taxsim.f")
    parser.add_argument("destination", type=Path, help="new directory for .for files")
    args = parser.parse_args()
    try:
        owners = read_map()
        with args.source.open("rb") as source:
            files = split(source.readlines(), owners)
        write_files(args.destination, files)
    except FileExistsError as error:
        parser.error(f"{error.filename} already exists. Choose a new directory.")
    except (OSError, ValueError) as error:
        parser.error(str(error))
    print(f"{len(owners)} units -> {len(files)} files in {args.destination}")


if __name__ == "__main__":
    main()
