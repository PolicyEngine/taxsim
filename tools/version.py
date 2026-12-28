#!/usr/bin/env python3
"""Compute TAXSIM's next version and its Release notes.

Usage:
  python3 tools/version.py notes [--tag TAG] [--out DIR]
      Write version.json, release-notes.md and moved-rows.csv to DIR
      (default build/version). With --tag, check TAG as check-tag does
      and write the notes for that release.
  python3 tools/version.py check BASE
      Fail if the change from BASE to HEAD edits src/ or tools/build.sh,
      or changes or removes a tests/expected file, without adding a
      changelog fragment. Also fail if it removes a fragment, if a
      released fragment changed, or if any fragment is invalid.
  python3 tools/version.py check-tag TAG
      Fail unless TAG is v followed by the computed version, optionally
      with a pre-release suffix (v1.1.0-rc.1), in at most 32 characters
      after the v.

Versions follow semantic versioning on the CSV interface (issue #257).
The last release is the highest vX.Y.Z tag reachable from HEAD, other
than a tag on HEAD itself. Pre-release tags and the date tags from
before versioning (v2026.12.08) don't count. Each changelog fragment
added since that release raises the version: breaking raises the major,
added the minor, fixed the patch. With no release yet, the next version
is 1.0.0. We release from one line: each release's history holds the
releases before it, and a commit whose history holds a release that the
last release doesn't fails. Every fragment a release holds must still be
at HEAD at the same path with the same text, and counts as released.

The Release notes list the fragments and every tests/expected row that
moved since the last release. Where tests/expected holds only a case's
checksum, they say whether the checksum changed. If the last release holds no
tests/expected, or there is no release yet, they compare with the
newest date tag from before versioning that does. A date tag on a commit
that holds changelog.d came later, so CI rejected it and the notes skip it.
"""
import argparse
from collections import Counter, deque
import csv
import datetime
from decimal import Decimal
import io
import json
import re
import subprocess
import sys
import unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FRAGMENTS = "changelog.d"
FRAGMENT = re.compile(
    r"changelog\.d/([A-Za-z0-9][A-Za-z0-9._-]*)\.(breaking|added|fixed)\.md")
NOT_FRAGMENTS = {"changelog.d/README.md", "changelog.d/.gitkeep"}
SOURCE = ("src", "tools/build.sh")
EXPECTED = "tests/expected"
TYPES = ("breaking", "added", "fixed")
HEADINGS = {"breaking": "Breaking changes", "added": "Added", "fixed": "Fixed"}
NUM = r"(?:0|[1-9][0-9]*)"
IDENT = r"(?:0|[1-9][0-9]*|[0-9]*[A-Za-z-][0-9A-Za-z-]*)"
SEMVER = re.compile(rf"({NUM})\.({NUM})\.({NUM})(?:-({IDENT}(?:\.{IDENT})*))?")
DATE_MAJOR = 1000
NOTES_LIMIT = 120_000
CUT = "[\u2026]"
# An entry cut after a word keeps at least this many characters, CUT included.
SHORTEST = 60
# An escaped character, or code between equal runs of backticks.
ATOM = re.compile(r"\\.|(?<!`)(`+)(?!`).+?(?<!`)\1(?!`)")
# A full stop after one of these doesn't end a sentence.
ABBREVIATIONS = {"Ann", "Laws", "Minn", "No", "Rev", "St", "Stat", "U", "S",
                 "art", "c", "ch", "no", "p", "pp", "par", "s", "sec", "secs",
                 "ss", "subd", "subds", "vs", "Stats", "Gen", "Pub", "L", "P"}
# Characters a fragment can't hold: controls (tabs and line breaks among
# them), invisible formatting, undecodable bytes, and line separators.
ODD = ("Cc", "Cf", "Cs", "Zl", "Zp")
DATE_TAG = re.compile(r"v([0-9]{4})\.([0-9]{2})\.([0-9]{2})")
# tools/build.sh writes the release into a fixed-form Fortran line.
MAX_RELEASE = 32
STAMP = re.compile(r"cd[0-9]{10}")
# tests/run.py checks a case against case.csv or, where we don't publish
# its rows, against the SHA-256 in case.csv.sha256.
CHECKSUM = ".sha256"
DIGEST = re.compile(r"[0-9a-f]{64}")
# A number as TAXSIM prints one. Decimal reads more, such as 1_2 for 12.
NUMBER = re.compile(r"[+-]?(?:[0-9]+\.?[0-9]*|\.[0-9]+)(?:[Ee][+-]?[0-9]+)?")
# The active assignment: a fixed-form statement, not a comment line.
CDATE = re.compile(r'^ +cdatev="([0-9]{10})"', re.M)
TABLE_ROWS = 50
# Git's modes for a regular file; a link or submodule has another.
REGULAR = ("100644", "100755")
# Columns that tell apart rows sharing a taxsimid, as in an all-state run.
PLACE = ("year", "state")


class VersionError(Exception):
    pass


def git(*args):
    result = subprocess.run(["git", "-C", str(ROOT), *args], capture_output=True)
    if result.returncode:
        raise VersionError(f"git {' '.join(args)}: "
                           f"{result.stderr.decode(errors='replace').strip()}")
    return result.stdout.decode("utf-8", "surrogateescape")


def listed(*args):
    """Fields of a NUL-separated git listing (-z), so no path is quoted."""
    return [field for field in git(*args).split("\0") if field]


def commit_of(ref):
    return git("rev-parse", "--verify", "-q", f"{ref}^{{commit}}").strip()


def parse_version(text):
    """(major, minor, patch, pre-release) for a strict semver string, or None.

    A major of DATE_MAJOR or more is a date tag from before versioning."""
    match = SEMVER.fullmatch(text)
    if not match:
        return None
    major, minor, patch = (int(part) for part in match.groups()[:3])
    if major >= DATE_MAJOR:
        return None
    return major, minor, patch, match.group(4)


def format_version(version):
    return ".".join(str(part) for part in version[:3])


def tags_before_head():
    """v tags reachable from HEAD, other than tags on HEAD."""
    head = commit_of("HEAD")
    # One name per line; a tag name can hold other whitespace.
    names = [name for name in
             git("tag", "--merged", "HEAD", "--list", "v*").split("\n") if name]
    return [name for name in names if commit_of(f"refs/tags/{name}") != head]


def releases(tags):
    """(version, tag) for each vX.Y.Z tag that isn't a pre-release, in order."""
    found = []
    for name in tags:
        version = parse_version(name[1:])
        if version and version[3] is None:
            found.append((version[:3], name))
    return sorted(found)


def last_release(tags):
    found = releases(tags)
    return found[-1] if found else None


def fragment_blobs(ref):
    """{path: (mode, object id)} for each entry in ref's changelog.d."""
    blobs = {}
    for entry in listed("ls-tree", "-r", "-z", ref, "--", FRAGMENTS):
        meta, path = entry.split("\t", 1)
        if path not in NOT_FRAGMENTS:
            mode, _, blob = meta.split()
            blobs[path] = mode, blob
    return blobs


def read_fragment(path, mode):
    match = FRAGMENT.fullmatch(path)
    if not match:
        raise VersionError(
            f"{path}: name it changelog.d/<name>.<type>.md, where <name> has "
            f"letters, digits, '.', '_' and '-' and <type> is one of "
            f"{', '.join(TYPES)}")
    if mode not in REGULAR:
        raise VersionError(f"{path}: make it a regular file, not a link or a submodule")
    # The line as written, less its line ending (LF or CRLF) and any blank
    # lines after it. We check the characters before trimming spaces, so
    # the notes give the line as written.
    line = re.sub(r"(\r?\n)+\Z", "", git("show", f"HEAD:{path}"))
    if "\n" in line or not line.strip():
        raise VersionError(f"{path}: write one line saying what changed")
    odd = sorted({char for char in line if unicodedata.category(char) in ODD})
    if odd:
        raise VersionError(
            f"{path}: write it in UTF-8 without tabs or other control, "
            f"invisible format or line-separator characters "
            f"(found {', '.join(ascii(char) for char in odd)})")
    return {"path": path, "type": match.group(2), "text": line.strip(" ")}


def head_fragments():
    """HEAD's fragments, {path: (mode, object id)}, each one checked."""
    blobs = fragment_blobs("HEAD")
    for path, (mode, _) in blobs.items():
        read_fragment(path, mode)
    return blobs


def released_fragments(tags, head_blobs):
    """The fragments that a release in tags holds. Fail unless each one is
    at HEAD, unchanged."""
    released = set()
    for _, tag in releases(tags):
        blobs = fragment_blobs(f"refs/tags/{tag}")
        for path, blob in blobs.items():
            if head_blobs.get(path) != blob:
                raise VersionError(
                    f"{path} was in {tag} and has changed or gone since. "
                    "Restore it as released; describe a new change in a new "
                    "fragment.")
        released |= set(blobs)
    return released


def is_ancestor(older, newer):
    """Whether commit older is in commit newer's history."""
    result = subprocess.run(
        ["git", "-C", str(ROOT), "merge-base", "--is-ancestor", older, newer],
        capture_output=True)
    if result.returncode not in (0, 1):
        raise VersionError(f"git merge-base --is-ancestor {older} {newer}: "
                           f"{result.stderr.decode(errors='replace').strip()}")
    return result.returncode == 0


def one_line(tags):
    """Fail if a release in tags is missing from the last release's history.

    We release from one line, so each release holds the ones before it. A
    merge of another branch's release would break that."""
    last = last_release(tags)
    if not last:
        return
    for _, tag in releases(tags):
        if not is_ancestor(f"refs/tags/{tag}", f"refs/tags/{last[1]}"):
            raise VersionError(
                f"{tag} is in this commit's history but not in {last[1]}, the "
                "last release. We release from one line: to bring in a fix "
                f"from {tag}'s branch, cherry-pick it with a fragment of its "
                "own rather than merging the branch.")


def next_version(base_version, fragments):
    if base_version is None:
        return 1, 0, 0
    types = {fragment["type"] for fragment in fragments}
    major, minor, patch = base_version
    if "breaking" in types:
        version = major + 1, 0, 0
    elif "added" in types:
        version = major, minor + 1, 0
    elif "fixed" in types:
        version = major, minor, patch + 1
    else:
        return None
    if version[0] >= DATE_MAJOR:
        raise VersionError(f"{format_version(version)} would read as a date tag")
    return version


def has_expected(ref):
    return bool(git("ls-tree", "--name-only", ref, "--", EXPECTED))


def comparison(release_tag, tags):
    """The tag whose tests/expected the notes compare with.

    The last release, if it holds tests/expected; otherwise the date tag
    with the latest date that does and holds no changelog.d. CI rejects a
    date tag pushed since versioning began, and one left in place mustn't
    hide what moved before it. Never a pre-release."""
    if release_tag and has_expected(f"refs/tags/{release_tag}"):
        return release_tag
    dates = sorted((date, name) for name in tags if (date := tag_date(name)))
    return next((name for _, name in reversed(dates)
                 if has_expected(f"refs/tags/{name}")
                 and not fragment_blobs(f"refs/tags/{name}")), None)


def tag_date(name):
    """The date a date tag names, or None (v2026.13.45 names none)."""
    match = DATE_TAG.fullmatch(name)
    if not match:
        return None
    try:
        return datetime.date(*(int(part) for part in match.groups()))
    except ValueError:
        return None


def build_stamp():
    """The build stamp in src/cdates.for at HEAD, such as cd2026120313."""
    try:
        stamps = set(CDATE.findall(git("show", "HEAD:src/cdates.for")))
    except VersionError:
        return None
    return f"cd{stamps.pop()}" if len(stamps) == 1 else None


def expected_files(ref):
    """{case file under tests/expected: path} for each case at ref.

    The path ends in .csv, or in .csv.sha256 for a case held as a checksum.
    Fail if tests/expected, its parent or anything in it is a link or a
    submodule, since git lists a link without the files it points to."""
    for entry in listed("ls-tree", "-z", ref, "--", EXPECTED.rsplit("/", 1)[0]):
        meta, path = entry.split("\t", 1)
        if meta.split()[1] != "tree":
            raise VersionError(f"{path} at {ref}: make it a directory, "
                               "not a link or a submodule")
    files = {}
    for entry in listed("ls-tree", "-r", "-z", ref, "--", EXPECTED):
        meta, path = entry.split("\t", 1)
        if meta.split()[0] not in REGULAR:
            raise VersionError(f"{path} at {ref}: make it a regular file "
                               "or directory, not a link or a submodule")
        name = path[len(EXPECTED) + 1:].removesuffix(CHECKSUM)
        if name.endswith(".csv"):
            if name in files:
                raise VersionError(f"{EXPECTED}/{name} at {ref}: keep its rows "
                                   "or its checksum, not both")
            files[name] = path
    return files


def read_checksum(ref, path):
    digest = git("show", f"{ref}:{path}").strip()
    if not DIGEST.fullmatch(digest):
        raise VersionError(f"{path} at {ref}: write one SHA-256 in lower-case hex")
    return digest


def moved_checksums(old_ref):
    """(case file, change, old, new) for each case that either ref holds as
    a checksum and that differs between them. Old and new are the checksums,
    blank where the case has none.

    A checksum doesn't say which rows moved. Nor can we tell whether any did
    when a case switches between rows and a checksum."""
    old_files, new_files = expected_files(old_ref), expected_files("HEAD")
    moves = []
    for name in sorted(set(old_files) | set(new_files)):
        before, after = old_files.get(name, ""), new_files.get(name, "")
        old = read_checksum(old_ref, before) if before.endswith(CHECKSUM) else ""
        new = read_checksum("HEAD", after) if after.endswith(CHECKSUM) else ""
        if old == new:
            continue
        if old and new:
            change = "checksum changed"
        elif new:
            change = "rows replaced by checksum" if before else "checksum added"
        else:
            change = "checksum replaced by rows" if after else "checksum removed"
        moves.append((name, change, old, new))
    return moves


def canonical(text):
    """An exact key for a value: 1, 1. and 1.0 share one, as do 0 and -0.

    It reads every digit, with no rounding to a precision. Anything
    TAXSIM wouldn't print as a number is text, compared as written."""
    if not NUMBER.fullmatch(text):
        return "text", text
    sign, digits, exponent = Decimal(text).as_tuple()
    digits = list(digits)
    while len(digits) > 1 and digits[-1] == 0:
        digits.pop()
        exponent += 1
    if digits == [0]:
        return "number", 0, (0,), 0
    return "number", sign, tuple(digits), exponent


def same(old, new):
    return canonical(old) == canonical(new)


def key_order(key):
    if key[0] == "number":
        return 0, Decimal(key[1:]), ""
    return 1, Decimal(0), key[1]


# A CSV field, quoted with any quote in it doubled, or unquoted with none.
FIELD = r'(?:"(?:[^"]|"")*"|[^",\r\n]*)'
RECORD = re.compile(rf"{FIELD}(?:,{FIELD})*(?:\r?\n|\Z)")


def check_quoting(text, where):
    """Fail at the first record with a quote outside a quoted field, or a
    quoted field left open."""
    pos = 0
    while pos < len(text):
        match = RECORD.match(text, pos)
        if not match or match.end() == pos:
            line = text.count("\n", 0, pos) + 1
            raise VersionError(
                f"{where}, line {line}: quote each field that holds a quote, "
                "and double the quotes inside it")
        pos = match.end()


def read_rows(ref, path):
    """(header, {taxsimid key: [((taxsimid, occurrence), {column: value})]}).

    Rows come in file order. occurrence counts the rows sharing a taxsimid
    from 1, and is blank for a taxsimid on one row."""
    text = git("show", f"{ref}:{path}").removeprefix("\ufeff")
    check_quoting(text, f"{path} at {ref}")
    reader = csv.reader(io.StringIO(text, newline=""), strict=True)
    groups = {}
    try:
        # The last column is named after the build stamp, which changes
        # whenever Dan's stamp does; compare it under one name.
        first = next(reader, None)
        if first == []:
            raise VersionError(f"{path} at {ref}, line 1: an empty line")
        header = ["stamp" if STAMP.fullmatch(name.strip()) else name.strip()
                  for name in first or []]
        repeated = sorted(name for name, n in Counter(header).items() if n > 1)
        if repeated:
            raise VersionError(
                f"{path} at {ref}: the header repeats {', '.join(repeated)}")
        if "taxsimid" not in header:
            raise VersionError(f"{path} at {ref}: the header has no taxsimid")
        key = header.index("taxsimid")
        for row in reader:
            if not row:
                raise VersionError(
                    f"{path} at {ref}, line {reader.line_num}: an empty line")
            if len(row) != len(header):
                raise VersionError(
                    f"{path} at {ref}, line {reader.line_num}: {len(row)} "
                    f"fields, but the header has {len(header)}")
            cells = dict(zip(header, (cell.strip() for cell in row)))
            groups.setdefault(canonical(row[key].strip()), []).append(
                (row[key].strip(), cells))
    except csv.Error as error:
        raise VersionError(f"{path} at {ref}, line {reader.line_num}: {error}")
    return header, {
        key: [((taxsimid, "" if len(group) == 1 else str(n)), cells)
              for n, (taxsimid, cells) in enumerate(group, 1)]
        for key, group in groups.items()}


def pair(old, new, columns):
    """Pair rows sharing a taxsimid, as (old index, new index).

    Identical rows pair first. Then rows with the same year and state pair
    in file order, and the rest pair in file order; an index is None for a
    row added or removed."""
    def content(row):
        return tuple(canonical(row[1].get(column, "")) for column in columns)

    def place(row):
        return tuple(canonical(row[1].get(column, ""))
                     for column in PLACE if column in columns)

    waiting = {}
    for j, row in enumerate(new):
        waiting.setdefault(content(row), deque()).append(j)
    taken, old_left = set(), []
    for i, row in enumerate(old):
        queue = waiting.get(content(row))
        if queue:
            taken.add(queue.popleft())
        else:
            old_left.append(i)
    new_left = [j for j in range(len(new)) if j not in taken]
    pairs = []
    if any(column in columns for column in PLACE):
        new_at = {}
        for j in new_left:
            new_at.setdefault(place(new[j]), deque()).append(j)
        for i in old_left:
            queue = new_at.get(place(old[i]))
            if queue:
                pairs.append((i, queue.popleft()))
        paired_old = {i for i, _ in pairs}
        paired_new = {j for _, j in pairs}
        old_left = [i for i in old_left if i not in paired_old]
        new_left = [j for j in new_left if j not in paired_new]
    for n in range(max(len(old_left), len(new_left))):
        pairs.append((old_left[n] if n < len(old_left) else None,
                      new_left[n] if n < len(new_left) else None))
    return sorted(pairs, key=lambda p: (p[0] is None, p[0] or 0, p[1] or 0))


def moved_rows(old_ref):
    """(row, case file, taxsimid, occurrence, change, column, old, new) for
    every moved row.

    The first field tells rows apart; moved-rows.csv leaves it out. A
    changed row gives one record per changed value. An added or removed
    row gives one record naming it; tests/expected holds its values. A case
    that either ref holds as a checksum gives none; see moved_checksums."""
    old_files, new_files = expected_files(old_ref), expected_files("HEAD")
    moves = []
    for name in sorted(set(old_files) | set(new_files)):
        if any(files.get(name, "").endswith(CHECKSUM)
               for files in (old_files, new_files)):
            continue
        old_header, old = (read_rows(old_ref, old_files[name])
                           if name in old_files else ([], {}))
        new_header, new = (read_rows("HEAD", new_files[name])
                           if name in new_files else ([], {}))
        columns = old_header + [c for c in new_header if c not in old_header]
        for key in sorted(set(old) | set(new), key=key_order):
            before_rows, after_rows = old.get(key, []), new.get(key, [])
            for i, j in pair(before_rows, after_rows, columns):
                row = name, key, i, j
                if i is None:
                    moves.append((row, name, *after_rows[j][0], "added", "", "", ""))
                elif j is None:
                    moves.append((row, name, *before_rows[i][0], "removed", "", "", ""))
                else:
                    (_, before), (label, after) = before_rows[i], after_rows[j]
                    for column in columns:
                        old_value = before.get(column, "")
                        new_value = after.get(column, "")
                        if not same(old_value, new_value):
                            moves.append((row, name, *label, "changed", column,
                                          old_value, new_value))
    return moves


def changed_since(base):
    """The source files and changed or removed case files that differ
    between base and HEAD. A new case file alone moves no result."""
    source = listed("diff", "-z", "--name-only", "--no-renames", base, "HEAD",
                    "--", *SOURCE)
    # A changed or removed snapshot means results moved, whatever moved
    # them (a compiler flag in CI, say).
    moved = listed("diff", "-z", "--name-only", "--no-renames",
                   "--diff-filter=MDT", base, "HEAD", "--", EXPECTED)
    return source + moved


def compute():
    tags = tags_before_head()
    one_line(tags)
    release = last_release(tags)
    base_version, base_tag = release if release else (None, None)
    head_blobs = head_fragments()
    released = released_fragments(tags, head_blobs)
    fragments = [read_fragment(path, head_blobs[path][0])
                 for path in sorted(head_blobs) if path not in released]
    version = next_version(base_version, fragments)
    return {
        "next_version": format_version(version) if version else None,
        "release": None,
        "last_release": base_tag,
        "compared_with": comparison(base_tag, tags),
        "commit": commit_of("HEAD"),
        "stamp": build_stamp(),
        "fragments": fragments,
    }


def count_moves(moves):
    files = {}
    for row, name, _, _, change, *_ in moves:
        counts = files.setdefault(name, {"changed": set(), "values": 0,
                                         "added": 0, "removed": 0})
        if change == "changed":
            counts["changed"].add(row)
            counts["values"] += 1
        else:
            counts[change] += 1
    totals = {
        "case_files": len(files),
        "rows_changed": sum(len(c["changed"]) for c in files.values()),
        "values_changed": sum(c["values"] for c in files.values()),
        "rows_added": sum(c["added"] for c in files.values()),
        "rows_removed": sum(c["removed"] for c in files.values()),
    }
    return files, totals


def shown(text):
    """text with any bytes that aren't UTF-8 written as backslash escapes."""
    return text.encode("utf-8", "surrogateescape").decode("utf-8", "backslashreplace")


def printable(text):
    """shown(text) with backslashes doubled, then control characters
    escaped, so a name's backslash reads apart from an escape."""
    return "".join(char if char.isprintable() else f"\\x{ord(char):02x}"
                   for char in shown(text.replace("\\", "\\\\")))


def cell(text):
    """printable(text) as one Markdown table cell renders it."""
    return printable(text).replace("\\", "\\\\").replace("|", "\\|")


def rows(count):
    return f"{count:,} row" if count == 1 else f"{count:,} rows"


def joined(clauses):
    return clauses[0] if len(clauses) == 1 else \
        ", ".join(clauses[:-1]) + " and " + clauses[-1]


def summary_sentence(compare, totals):
    clauses = []
    if totals["rows_changed"]:
        clauses.append(f"results changed in {rows(totals['rows_changed'])}")
    if totals["rows_added"]:
        clauses.append(f"we added {rows(totals['rows_added'])}")
    if totals["rows_removed"]:
        clauses.append(f"we removed {rows(totals['rows_removed'])}")
    files = totals["case_files"]
    return (f"Since {compare}, {joined(clauses)}, in {files:,} "
            f"case file{'' if files == 1 else 's'}.")


def csv_sentence(compare, totals):
    sentences = []
    values = totals["values_changed"]
    if values:
        which = ("the one changed result" if values == 1
                 else f"each of the {values:,} changed results")
        sentences.append(f"moved-rows.csv gives the old and new value of {which}.")
    subject = "It" if sentences else "moved-rows.csv"
    added, removed = totals["rows_added"], totals["rows_removed"]
    if added and removed:
        sentences.append(f"{subject} names each row we added or removed; "
                         "tests/expected at this commit holds the added rows, "
                         f"and at {compare} the removed ones.")
    elif added:
        sentences.append(f"{subject} names each row we added; tests/expected "
                         "at this commit holds their values.")
    elif removed:
        sentences.append(f"{subject} names each row we removed; tests/expected "
                         f"at {compare} holds their values.")
    return " ".join(sentences)


def table_end(names):
    """A line for the names past TABLE_ROWS, if any."""
    more = len(names) - TABLE_ROWS
    if more <= 0:
        return []
    return ["", f"moved-rows.csv lists {more} more case file{'' if more == 1 else 's'}."]


def first_sentence(text):
    """text up to its first full stop that ends a sentence, or all of it."""
    for end in re.finditer(r"([\w%)`']+)\.(?= +[A-Z0-9`$(])", text):
        if end.group(1) not in ABBREVIATIONS:
            return text[:end.end()]
    return text


def utf16_units(text):
    return len(text.encode("utf-16-le", "surrogatepass")) // 2


def fit(items, room):
    """The items' texts, the longest cut to their first sentences until they
    take up at most room UTF-16 units. Breaking changes stay whole."""
    texts = [item["text"] for item in items]
    size = sum(map(utf16_units, texts))
    for i in sorted(range(len(items)), key=lambda i: -utf16_units(texts[i])):
        if size <= room:
            break
        if items[i]["type"] == "breaking":
            continue
        short = f"{first_sentence(texts[i])} {CUT}"
        saved = utf16_units(texts[i]) - utf16_units(short)
        if saved > 0:
            texts[i], size = short, size - saved
    return texts


def whole_spans(text):
    """The (start, end) of each escape, code span and link in text."""
    atoms = {m.start(): m.end() for m in ATOM.finditer(text)}

    def closing(i):
        """The end of the parentheses that open at i, or None."""
        depth = 0
        while i < len(text):
            if text[i] == "\\":
                i += 1
            elif text[i] == "(":
                depth += 1
            elif text[i] == ")":
                depth -= 1
                if not depth:
                    return i + 1
            i += 1
        return None

    spans, opened, i = list(atoms.items()), [], 0
    while i < len(text):
        if i in atoms:
            i = atoms[i]
            continue
        if text[i] == "[":
            opened.append(i)
        elif text[i] == "]" and opened:
            start = opened.pop()
            end = closing(i + 1) if text[i + 1:i + 2] == "(" else None
            if end:
                spans.append((start, end))
                i = end
                continue
        i += 1
    return spans


def word_cuts(text):
    """text cut after each word outside code and links, the shortest first,
    without the cuts that leave fewer than SHORTEST characters."""
    whole = text.removesuffix(f" {CUT}")
    spans = whole_spans(whole)
    cuts = [f"{whole[:i].rstrip(' ,;:')} {CUT}"
            for i, char in enumerate(whole)
            if char == " " and not any(a < i < b for a, b in spans)]
    return [cut for cut in cuts
            if SHORTEST <= utf16_units(cut) < utf16_units(text)]


def fit_words(items, texts, room):
    """texts, the longest cut after a word, all to the widest width at which
    they take up at most room UTF-16 units, or to the narrowest if none is.
    An entry with no word cut that narrow gets its shortest one. Breaking
    changes stay whole."""
    choices = [[(utf16_units(t), t) for t in
                ([] if item["type"] == "breaking" else word_cuts(text)) + [text]]
               for item, text in zip(items, texts)]

    def at(width):
        return [max((c for c in choice if c[0] <= width), default=choice[0],
                    key=lambda c: c[0]) for choice in choices]

    # No choice gets shorter as the width grows, so halving finds the widest.
    low = SHORTEST
    high = max((choice[-1][0] for choice in choices), default=0) + 1
    while high - low > 1:
        width = (low + high) // 2
        if sum(size for size, _ in at(width)) <= room:
            low = width
        else:
            high = width
    return [text for _, text in at(low)]


def write_notes(info, moves, checksums, out):
    out.mkdir(parents=True, exist_ok=True)
    version, commit = info["next_version"], info["commit"]
    # CI writes these before the builds finish, and keeps them if one fails,
    # so they say nothing about executables. The release job adds that.
    stamp = f" Its source sets build stamp {info['stamp']}." if info["stamp"] else ""
    if info["release"]:
        lines = [f"TAXSIM {info['release']} is commit {commit}.{stamp}"]
    elif version is None:
        lines = [f"tools/version.py found no changelog fragment added since "
                 f"{info['last_release']}, so it gives no next version."]
    else:
        lines = [f"Not a release. If we tag commit {commit}, it becomes "
                 f"version {version}.{stamp}"]
    entries = len(lines)
    compare = info["compared_with"]
    files, totals = count_moves(moves)
    lines += ["", "## Results that moved", ""]
    if compare is None:
        lines.append("No earlier release or date tag holds tests/expected "
                     "to compare with.")
    elif not files and not checksums:
        lines.append(f"No tests/expected result moved since {compare}.")
    if files:
        lines += [summary_sentence(compare, totals), "",
                  csv_sentence(compare, totals), "",
                  "| Case file | Rows changed | Rows added | Rows removed |",
                  "|---|---:|---:|---:|"]
        for name in sorted(files)[:TABLE_ROWS]:
            c = files[name]
            lines.append(f"| {cell(name)} | {len(c['changed'])} | {c['added']} | {c['removed']} |")
        lines += table_end(files)
    if checksums:
        if files:
            lines.append("")
        lines += ["For these cases, tests/expected holds one checksum of all the "
                  f"results in place of the rows, now or in {compare}. The notes "
                  "can't list which of their rows moved.", "",
                  "| Case file | Change |", "|---|---|"]
        lines += [f"| {cell(name)} | {change} |"
                  for name, change, *_ in checksums[:TABLE_ROWS]]
        lines += table_end(checksums)

    def notes(texts, cut=""):
        listed = []
        if cut:
            listed += ["", f"An entry that ends in {CUT} gives only {cut}. "
                       "changelog.d at this commit holds the whole text."]
        for kind in TYPES:
            of_kind = [text for text, item in zip(texts, info["fragments"])
                       if item["type"] == kind]
            if of_kind:
                listed += ["", f"## {HEADINGS[kind]}", ""]
                listed += [f"- {text}" for text in of_kind]
        return shown("\n".join(lines[:entries] + listed + lines[entries:]) + "\n")

    # GitHub keeps 125,000 UTF-16 units of a Release's text; leave room
    # for the checksums CI adds. If the entries don't fit, cut some to their
    # first sentences. Cut further only if that isn't enough.
    whole = texts = [item["text"] for item in info["fragments"]]
    text = notes(texts)
    over = utf16_units(text) - NOTES_LIMIT
    if over > 0:
        # 200 units leave room for the line that explains the cuts.
        texts = fit(info["fragments"],
                    sum(map(utf16_units, texts)) - over - 200)
        text = notes(texts, "its first sentence" if texts != whole else "")
    if utf16_units(text) > NOTES_LIMIT:
        cut = "its first sentence, or the start of it"
        over = utf16_units(notes(texts, cut)) - NOTES_LIMIT
        texts = fit_words(info["fragments"], texts,
                          sum(map(utf16_units, texts)) - over)
        text = notes(texts, cut)
    size = utf16_units(text)
    if size > NOTES_LIMIT:
        raise VersionError(
            f"The Release notes run to {size:,} characters, over the "
            f"{NOTES_LIMIT:,} that fit; shorten the fragments.")
    (out / "release-notes.md").write_text(text, encoding="utf-8")
    # The case files' own bytes, whatever their encoding.
    with open(out / "moved-rows.csv", "w", newline="", encoding="utf-8",
              errors="surrogateescape") as stream:
        writer = csv.writer(stream)
        writer.writerow(["case", "taxsimid", "occurrence", "change", "column",
                         "old", "new"])
        writer.writerows(move[1:] for move in moves)
        writer.writerows((name, "", "", change, "", old, new)
                         for name, change, old, new in checksums)
    summary = dict(info, **totals, checksum_cases=len(checksums))
    (out / "version.json").write_text(json.dumps(summary, indent=2) + "\n")


def check_change(base):
    head_blobs, base_blobs = head_fragments(), fragment_blobs(base)
    gone = sorted(set(base_blobs) - set(head_blobs))
    if gone:
        raise VersionError(
            f"This change removes or renames {', '.join(gone)}. Keep "
            "fragments in place; to correct one not yet released, edit it.")
    tags = tags_before_head()
    one_line(tags)
    # We tag releases on main, so a pull request's base holds every release
    # its head does. A change that brings one in was tagged elsewhere.
    for _, tag in releases(tags):
        if not is_ancestor(f"refs/tags/{tag}", base):
            raise VersionError(
                f"This change brings in {tag}, which {base} doesn't hold. We "
                "tag releases on main after merging; to bring in a fix from "
                f"{tag}'s branch, cherry-pick it with a fragment of its own.")
    released = released_fragments(tags, head_blobs)
    added = sorted(set(head_blobs) - set(base_blobs) - released)
    if changed_since(base) and not added:
        raise VersionError(
            "This change edits src/ or tools/build.sh or changes tests/expected, "
            "so it needs a changelog fragment: add changelog.d/<name>.fixed.md "
            "(or .added.md or .breaking.md) with one line saying what changed. "
            "See changelog.d/README.md.")
    print(f"Changelog fragments added: {', '.join(added) or 'none needed'}")


def check_tag(tag, info=None):
    """The release TAG names, if it matches the computed version."""
    info = info or compute()
    version = info["next_version"]
    if version is None:
        raise VersionError(f"{tag}: no changelog fragments since the last release")
    parsed = parse_version(tag[1:]) if tag.startswith("v") else None
    if parsed is None or format_version(parsed) != version:
        raise VersionError(
            f"{tag}: the fragments since the last release make this "
            f"v{version} (or a pre-release such as v{version}-rc.1)")
    if parsed[3] and parsed[3] != parsed[3].lower():
        raise VersionError(
            f"{tag}: write the pre-release in lower case, such as "
            f"v{version}-rc.1, so no two release tags differ only in case")
    if len(tag) - 1 > MAX_RELEASE:
        raise VersionError(
            f"{tag}: keep the version to {MAX_RELEASE} characters, since "
            "tools/build.sh writes it into the executable")
    return tag[1:]


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    sub = parser.add_subparsers(dest="command", required=True)
    notes = sub.add_parser("notes")
    notes.add_argument("--tag")
    notes.add_argument("--out", type=Path, default=ROOT / "build/version")
    sub.add_parser("check").add_argument("base")
    sub.add_parser("check-tag").add_argument("tag")
    args = parser.parse_args(argv)
    try:
        if args.command == "notes":
            info = compute()
            if args.tag:
                info["release"] = check_tag(args.tag, info)
            compare = info["compared_with"]
            if compare is None:
                # Nothing to compare with, but check HEAD's case files.
                for path in expected_files("HEAD").values():
                    read = read_checksum if path.endswith(CHECKSUM) else read_rows
                    read("HEAD", path)
            write_notes(info, moved_rows(compare) if compare else [],
                        moved_checksums(compare) if compare else [], args.out)
            print(f"next version {info['next_version']}; wrote {args.out}")
        elif args.command == "check":
            check_change(args.base)
        else:
            print(f"{args.tag} matches the computed version {check_tag(args.tag)}")
    except VersionError as error:
        sys.exit(f"version.py: {error}")


if __name__ == "__main__":
    main()
