#!/usr/bin/env python3
"""Split a fixed-form taxsim.f into a new directory using tools/units.tsv."""

import argparse
import re
from collections import defaultdict
from pathlib import Path

MAP = Path(__file__).with_name("units.tsv")
UNIT = re.compile(
    rb"^\s{6,}(?:(?:recursive|pure|elemental)\s+)?"
    rb"(?:(?:double\s+precision|real|integer|logical|complex|character)"
    rb"(?:\s*\*\s*\d+|\s*\([^)]*\))?\s+)?"
    rb"(?:subroutine|function|program|block\s*data)\b\s*(\w*)", re.I
)

# Leading comments and blanks travel with the next unit. At these two
# boundaries both files have blank lines, so cat loses the split point.
TRAILING_BLANKS = {"njtax77": 2, "taxsim": 1}


def read_map():
    owners = {}
    for number, row in enumerate(MAP.read_text().splitlines(), 1):
        match = re.fullmatch(r"(\w+)\t([\w-]+\.for)", row)
        if not match:
            raise ValueError(f"{MAP}:{number}: expected a unit, a tab and a .for filename")
        name, filename = match.groups()
        name = name.lower()
        if name in owners:
            raise ValueError(f"{MAP}:{number}: duplicate mapping for {name}")
        owners[name] = filename
    return owners


def is_comment_or_blank(line):
    return line[:1] in b"cC*" or line.lstrip().startswith(b"!") or not line.strip()


def split(lines, owners):
    seen = {}
    starts = []
    for i, line in enumerate(lines):
        match = UNIT.match(line)
        if not match:
            continue
        name = match[1].decode("ascii").lower()
        if not name:
            raise ValueError(f"line {i + 1}: unnamed program unit")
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
            previous = starts[-1][0]
            for _ in range(TRAILING_BLANKS.get(previous, 0)):
                if lines[start].strip():
                    break
                start += 1
        starts.append((name, start))

    missing = owners.keys() - seen.keys()
    if missing:
        raise ValueError("mapped units missing from input: " + ", ".join(sorted(missing)))
    if not starts:
        raise ValueError("no program units found in input")

    files = defaultdict(list)
    for i, (name, start) in enumerate(starts):
        end = starts[i + 1][1] if i + 1 < len(starts) else len(lines)
        files[owners[name]].extend(lines[start:end])
    return files


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path, help="joined taxsim.f")
    parser.add_argument("destination", type=Path, help="new directory for .for files")
    args = parser.parse_args()
    try:
        owners = read_map()
        with args.source.open("rb") as source:
            files = split(source.readlines(), owners)
        args.destination.mkdir(parents=True)
        for filename, lines in files.items():
            with (args.destination / filename).open("xb") as out:
                out.writelines(lines)
    except FileExistsError as error:
        parser.error(f"{error.filename} already exists. Choose a new directory.")
    except (OSError, ValueError) as error:
        parser.error(str(error))
    print(f"{len(owners)} units -> {len(files)} files in {args.destination}")


if __name__ == "__main__":
    main()
