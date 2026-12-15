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
is 1.0.0. Every fragment in the last release must still be at HEAD,
unchanged, so that no fragment counts twice or goes missing.

The Release notes list the fragments and every tests/expected row that
moved since the last release. If the last release holds no
tests/expected, or there is no release yet, they compare with the
newest date tag that does.
"""
import argparse
import csv
from decimal import Decimal, InvalidOperation
import io
import json
import re
import subprocess
import sys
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
DATE_TAG = re.compile(r"v([0-9]{4})\.([0-9]{2})\.([0-9]{2})")
# tools/build.sh writes the release into a fixed-form Fortran line.
MAX_RELEASE = 32
STAMP = re.compile(r"cd[0-9]{10}")
# The active assignment: a fixed-form statement, not a comment line.
CDATE = re.compile(r'^ +cdatev="([0-9]{10})"', re.M)
TABLE_ROWS = 50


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
    names = git("tag", "--merged", "HEAD", "--list", "v*").split()
    return [name for name in names if commit_of(name) != head]


def last_release(tags):
    releases = []
    for name in tags:
        version = parse_version(name[1:])
        if version and version[3] is None:
            releases.append((version[:3], name))
    return max(releases) if releases else None


def fragment_blobs(ref):
    """{path: blob id} for each fragment in ref's changelog.d."""
    blobs = {}
    for entry in listed("ls-tree", "-r", "-z", ref, "--", FRAGMENTS):
        meta, path = entry.split("\t", 1)
        if path not in NOT_FRAGMENTS:
            blobs[path] = meta.split()[2]
    return blobs


def read_fragment(path):
    match = FRAGMENT.fullmatch(path)
    if not match:
        raise VersionError(
            f"{path}: name it changelog.d/<name>.<type>.md, where <name> has "
            f"letters, digits, '.', '_' and '-' and <type> is one of "
            f"{', '.join(TYPES)}")
    lines = [line.strip() for line in git("show", f"HEAD:{path}").splitlines()
             if line.strip()]
    if len(lines) != 1:
        raise VersionError(f"{path}: write one line saying what changed")
    return {"path": path, "type": match.group(2), "text": lines[0]}


def check_released(release_tag, head_blobs):
    """Fail unless every fragment in the last release is unchanged at HEAD."""
    if release_tag is None:
        return
    for path, blob in fragment_blobs(release_tag).items():
        if head_blobs.get(path) != blob:
            raise VersionError(
                f"{path} was in {release_tag} and has changed or gone since. "
                "Restore it as released; describe a new change in a new "
                "fragment.")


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
    with the latest date that does. Never a pre-release."""
    if release_tag and has_expected(release_tag):
        return release_tag
    dates = sorted((match.groups(), name) for name in tags
                   if (match := DATE_TAG.fullmatch(name)))
    return next((name for _, name in reversed(dates) if has_expected(name)), None)


def build_stamp():
    """The build stamp in src/cdates.for at HEAD, such as cd2026120313."""
    try:
        stamps = set(CDATE.findall(git("show", "HEAD:src/cdates.for")))
    except VersionError:
        return None
    return f"cd{stamps.pop()}" if len(stamps) == 1 else None


def expected_files(ref):
    """{path under tests/expected: path} for each case file at ref."""
    paths = listed("ls-tree", "-r", "-z", "--name-only", ref, "--", EXPECTED)
    start = len(EXPECTED) + 1
    return {path[start:]: path for path in paths if path.endswith(".csv")}


def number(text):
    try:
        value = Decimal(text)
    except InvalidOperation:
        return None
    return value if value.is_finite() else None


def same(old, new):
    old_number, new_number = number(old), number(new)
    if old_number is not None and new_number is not None:
        return old_number == new_number
    return old == new


def same_row(old, new):
    return all(same(old.get(column, ""), new.get(column, ""))
               for column in set(old) | set(new))


def row_key(taxsimid):
    """One spelling per taxsimid: 1, 1. and 1.0 are the same row."""
    value = number(taxsimid)
    return taxsimid if value is None else format(value.normalize() + 0, "f")


def key_order(key):
    value = number(key)
    return (0, value, "") if value is not None else (1, Decimal(0), key)


def read_rows(ref, path):
    """{taxsimid key: [(label, {column: value}), ...]} in file order."""
    reader = csv.reader(io.StringIO(git("show", f"{ref}:{path}")))
    # The last column is named after the build stamp, which changes
    # whenever Dan's stamp does; compare it under one name.
    header = ["stamp" if STAMP.fullmatch(name.strip()) else name.strip()
              for name in next(reader, [])]
    groups = {}
    for row in reader:
        if row:
            cells = dict(zip(header, (cell.strip() for cell in row)))
            groups.setdefault(row_key(row[0].strip()), []).append(
                (row[0].strip(), cells))
    return {key: [(taxsimid if len(group) == 1 else f"{taxsimid} ({n})", cells)
                  for n, (taxsimid, cells) in enumerate(group, 1)]
            for key, group in groups.items()}


def pair(old, new):
    """Pair rows sharing a taxsimid: identical rows first, then in order."""
    old, new = list(old), list(new)
    for item in list(old):
        match = next((other for other in new if same_row(item[1], other[1])), None)
        if match is not None:
            old.remove(item)
            new.remove(match)
    for n in range(max(len(old), len(new))):
        yield (old[n] if n < len(old) else None), (new[n] if n < len(new) else None)


def moved_rows(old_ref):
    """(case file, taxsimid, change, column, old, new) for every moved row.

    A changed row gives one record per changed value. An added or removed
    row gives one record naming it; tests/expected holds its values."""
    old_files, new_files = expected_files(old_ref), expected_files("HEAD")
    moves = []
    for name in sorted(set(old_files) | set(new_files)):
        old = read_rows(old_ref, old_files[name]) if name in old_files else {}
        new = read_rows("HEAD", new_files[name]) if name in new_files else {}
        for key in sorted(set(old) | set(new), key=key_order):
            for before, after in pair(old.get(key, []), new.get(key, [])):
                if before is None:
                    moves.append((name, after[0], "added", "", "", ""))
                elif after is None:
                    moves.append((name, before[0], "removed", "", "", ""))
                else:
                    columns = list(before[1]) + [c for c in after[1] if c not in before[1]]
                    for column in columns:
                        old_value = before[1].get(column, "")
                        new_value = after[1].get(column, "")
                        if not same(old_value, new_value):
                            moves.append((name, after[0], "changed", column,
                                          old_value, new_value))
    return moves


def compute():
    tags = tags_before_head()
    release = last_release(tags)
    base_version, base_tag = release if release else (None, None)
    head_blobs = fragment_blobs("HEAD")
    for path in head_blobs:
        read_fragment(path)
    check_released(base_tag, head_blobs)
    released = set(fragment_blobs(base_tag)) if base_tag else set()
    fragments = [read_fragment(path) for path in sorted(head_blobs)
                 if path not in released]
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
    for name, taxsimid, change, *_ in moves:
        counts = files.setdefault(name, {"changed": set(), "values": 0,
                                         "added": 0, "removed": 0})
        if change == "changed":
            counts["changed"].add(taxsimid)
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


def write_notes(info, moves, out):
    out.mkdir(parents=True, exist_ok=True)
    version, commit = info["next_version"], info["commit"]
    stamp = f" Its executables hold build stamp {info['stamp']}." if info["stamp"] else ""
    if info["release"]:
        lines = [f"CI built TAXSIM {info['release']} from commit {commit}.{stamp}"]
    elif version is None:
        lines = [f"tools/version.py found no changelog fragment added since "
                 f"{info['last_release']}, so it gives no next version."]
    else:
        lines = [f"Not a release. If we tag commit {commit}, it becomes "
                 f"version {version}.{stamp}"]
    for kind in TYPES:
        items = [f for f in info["fragments"] if f["type"] == kind]
        if items:
            lines += ["", f"## {HEADINGS[kind]}", ""]
            lines += [f"- {item['text']}" for item in items]
    compare = info["compared_with"]
    files, totals = count_moves(moves)
    lines += ["", "## Results that moved", ""]
    if compare is None:
        lines.append("No earlier release or date tag holds tests/expected "
                     "to compare with.")
    elif not files:
        lines.append(f"No tests/expected row moved since {compare}.")
    else:
        lines += [summary_sentence(compare, totals), "",
                  csv_sentence(compare, totals), "",
                  "| Case file | Rows changed | Rows added | Rows removed |",
                  "|---|---:|---:|---:|"]
        for name in sorted(files)[:TABLE_ROWS]:
            c = files[name]
            lines.append(f"| {name} | {len(c['changed'])} | {c['added']} | {c['removed']} |")
        if len(files) > TABLE_ROWS:
            lines.append(f"\nmoved-rows.csv lists {len(files) - TABLE_ROWS} more case files.")
    (out / "release-notes.md").write_text("\n".join(lines) + "\n")
    with open(out / "moved-rows.csv", "w", newline="") as stream:
        writer = csv.writer(stream)
        writer.writerow(["case", "taxsimid", "change", "column", "old", "new"])
        writer.writerows(moves)
    summary = dict(info, **totals)
    (out / "version.json").write_text(json.dumps(summary, indent=2) + "\n")


def check_change(base):
    head_blobs, base_blobs = fragment_blobs("HEAD"), fragment_blobs(base)
    for path in head_blobs:
        read_fragment(path)
    gone = sorted(set(base_blobs) - set(head_blobs))
    if gone:
        raise VersionError(
            f"This change removes or renames {', '.join(gone)}. Keep "
            "fragments in place; to correct one not yet released, edit it.")
    release = last_release(tags_before_head())
    release_tag = release[1] if release else None
    check_released(release_tag, head_blobs)
    # A fragment counts only if no release holds it: one released on a
    # merged branch is new to BASE but raises no version.
    released = set(fragment_blobs(release_tag)) if release_tag else set()
    added = sorted(set(head_blobs) - set(base_blobs) - released)
    source = listed("diff", "-z", "--name-only", "--no-renames", base, "HEAD",
                    "--", *SOURCE)
    # A changed or removed snapshot means results moved, whatever moved
    # them (a compiler flag in CI, say); a new case file alone does not.
    moved = listed("diff", "-z", "--name-only", "--no-renames",
                   "--diff-filter=MDT", base, "HEAD", "--", EXPECTED)
    if (source or moved) and not added:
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
            write_notes(info, moved_rows(compare) if compare else [], args.out)
            print(f"next version {info['next_version']}; wrote {args.out}")
        elif args.command == "check":
            check_change(args.base)
        else:
            print(f"{args.tag} matches the computed version {check_tag(args.tag)}")
    except VersionError as error:
        sys.exit(f"version.py: {error}")


if __name__ == "__main__":
    main()
