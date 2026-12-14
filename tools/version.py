#!/usr/bin/env python3
"""Compute TAXSIM's next version and its Release notes.

Usage:
  python3 tools/version.py notes [--out DIR]
      Write version.json, release-notes.md and moved-rows.csv to DIR
      (default build/version).
  python3 tools/version.py check BASE
      Fail if the change from BASE to HEAD edits src/ or tools/build.sh,
      or changes or removes a tests/expected file, without adding a
      changelog fragment, or if any fragment is invalid.
  python3 tools/version.py check-tag TAG
      Fail unless TAG is v followed by the computed version, optionally
      with a pre-release suffix (v1.1.0-rc.1).

Versions follow semantic versioning on the CSV interface (issue #257).
The last release is the highest vX.Y.Z tag reachable from HEAD, other
than a tag on HEAD itself. Pre-release tags and the date tags from
before versioning (v2026.12.08: a major of 1000 or more) don't count.
Each changelog fragment added since that release raises the version:
breaking raises the major, added the minor, fixed the patch. With no
release yet, the next version is 1.0.0.

The Release notes list the fragments and every tests/expected row that
moved since the last release. If the last release holds no
tests/expected, or there is no release yet, they compare with the
newest earlier v tag that does.
"""
import argparse
import csv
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
SOURCE = ("src/", "tools/build.sh")
TYPES = ("breaking", "added", "fixed")
HEADINGS = {"breaking": "Breaking changes", "added": "Added", "fixed": "Fixed"}
NUM = r"(?:0|[1-9][0-9]*)"
IDENT = r"(?:0|[1-9][0-9]*|[0-9]*[A-Za-z-][0-9A-Za-z-]*)"
SEMVER = re.compile(rf"({NUM})\.({NUM})\.({NUM})(?:-({IDENT}(?:\.{IDENT})*))?")
DATE_MAJOR = 1000
STAMP = re.compile(r"cd[0-9]{10}")
TABLE_ROWS = 50


class VersionError(Exception):
    pass


def git(*args):
    result = subprocess.run(["git", "-C", str(ROOT), *args],
                            capture_output=True, text=True)
    if result.returncode:
        raise VersionError(f"git {' '.join(args)}: {result.stderr.strip()}")
    return result.stdout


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
    """v tags reachable from HEAD, newest first, other than tags on HEAD."""
    head = commit_of("HEAD")
    names = git("tag", "--merged", "HEAD", "--sort=-creatordate",
                "--list", "v*").split()
    return [name for name in names if commit_of(name) != head]


def last_release(tags):
    releases = []
    for name in tags:
        version = parse_version(name[1:])
        if version and version[3] is None:
            releases.append((version[:3], name))
    return max(releases) if releases else None


def read_fragment(path):
    match = FRAGMENT.fullmatch(path)
    if not match:
        raise VersionError(
            f"{path}: name it changelog.d/<name>.<type>.md, where <type> is "
            f"one of {', '.join(TYPES)}")
    lines = [line.strip() for line in git("show", f"HEAD:{path}").splitlines()
             if line.strip()]
    if len(lines) != 1:
        raise VersionError(f"{path}: write one line saying what changed")
    return {"path": path, "type": match.group(2), "text": lines[0]}


def fragment_paths(base=None):
    """Fragment paths at HEAD, or only those added since base."""
    if base is None:
        paths = git("ls-tree", "-r", "--name-only", "HEAD", "--",
                    FRAGMENTS).split("\n")
    else:
        paths = git("diff", "--name-only", "--no-renames", "--diff-filter=A",
                    base, "HEAD", "--", FRAGMENTS).split("\n")
    return sorted(path for path in paths if path and path not in NOT_FRAGMENTS)


def next_version(base_version, fragments):
    if base_version is None:
        return 1, 0, 0
    types = {fragment["type"] for fragment in fragments}
    major, minor, patch = base_version
    if "breaking" in types:
        return major + 1, 0, 0
    if "added" in types:
        return major, minor + 1, 0
    if "fixed" in types:
        return major, minor, patch + 1
    return None


def has_expected(ref):
    return bool(git("ls-tree", "--name-only", ref, "--", "tests/expected"))


def expected_files(ref):
    paths = git("ls-tree", "-r", "--name-only", ref, "--",
                "tests/expected").split("\n")
    return {Path(path).name: path for path in paths if path.endswith(".csv")}


def read_rows(ref, path):
    """Rows keyed by (taxsimid, occurrence), each a {column: value} dict."""
    reader = csv.reader(io.StringIO(git("show", f"{ref}:{path}")))
    header = next(reader, [])
    # The last column is named after the build stamp, which changes
    # whenever Dan's stamp does; compare it under one name.
    header = ["stamp" if STAMP.fullmatch(name) else name for name in header]
    rows, seen = {}, {}
    for row in reader:
        if not row:
            continue
        key = row[0].strip()
        seen[key] = seen.get(key, 0) + 1
        rows[(key, seen[key])] = dict(zip(header, (cell.strip() for cell in row)))
    return rows


def same(old, new):
    try:
        return float(old) == float(new)
    except ValueError:
        return old == new


def moved_rows(old_ref):
    """(case file, taxsimid, change, column, old, new) for every moved row."""
    old_files, new_files = expected_files(old_ref), expected_files("HEAD")
    moves = []
    for name in sorted(set(old_files) | set(new_files)):
        old = read_rows(old_ref, old_files[name]) if name in old_files else {}
        new = read_rows("HEAD", new_files[name]) if name in new_files else {}
        for key in sorted(set(old) | set(new), key=row_order):
            taxsimid = key[0] if key[1] == 1 else f"{key[0]} ({key[1]})"
            if key not in old:
                moves.append((name, taxsimid, "added", "", "", ""))
            elif key not in new:
                moves.append((name, taxsimid, "removed", "", "", ""))
            else:
                for column in list(old[key]) + [c for c in new[key] if c not in old[key]]:
                    before, after = old[key].get(column, ""), new[key].get(column, "")
                    if not same(before, after):
                        moves.append((name, taxsimid, "changed", column, before, after))
    return moves


def row_order(key):
    try:
        return 0, float(key[0]), key[1], ""
    except ValueError:
        return 1, 0.0, key[1], key[0]


def compute():
    tags = tags_before_head()
    release = last_release(tags)
    base_version, base_tag = release if release else (None, None)
    fragments = [read_fragment(path) for path in fragment_paths(base_tag)]
    for path in fragment_paths():
        read_fragment(path)
    version = next_version(base_version, fragments)
    # Dan's history tags hold no tests/expected, so fall back to the
    # newest earlier tag that does.
    candidates = ([base_tag] if base_tag else []) + tags
    compare = next((name for name in candidates if has_expected(name)), None)
    head = commit_of("HEAD")
    return {
        "next_version": format_version(version) if version else None,
        "last_release": base_tag,
        "compared_with": compare,
        "commit": head,
        "tags_at_commit": git("tag", "--points-at", "HEAD", "--list", "v*").split(),
        "fragments": fragments,
    }


def rows(count):
    return f"{count} row" if count == 1 else f"{count} rows"


def write_notes(info, moves, out):
    out.mkdir(parents=True, exist_ok=True)
    lines = []
    version = info["next_version"]
    tagged = [tag for tag in info["tags_at_commit"]
              if version and parse_version(tag[1:])
              and format_version(parse_version(tag[1:])) == version]
    if version is None:
        lines.append(f"No changelog fragments since {info['last_release']}, "
                     "so there is no next version.")
    elif tagged:
        lines.append(f"TAXSIM {tagged[0][1:]}, built from commit {info['commit']}.")
    else:
        lines.append(f"Not a release. A tag on commit {info['commit']} would "
                     f"make it version {version}.")
    for kind in TYPES:
        items = [f for f in info["fragments"] if f["type"] == kind]
        if items:
            lines += ["", f"## {HEADINGS[kind]}", ""]
            lines += [f"- {item['text']}" for item in items]
    compare = info["compared_with"]
    lines += ["", "## Results that moved", ""]
    if compare is None:
        lines.append("No earlier tag holds tests/expected to compare with.")
    else:
        files = {}
        for name, taxsimid, change, *_ in moves:
            counts = files.setdefault(name, {"changed": set(), "added": 0, "removed": 0})
            if change == "changed":
                counts["changed"].add(taxsimid)
            else:
                counts[change] += 1
        if not files:
            lines.append(f"No tests/expected row moved since {compare}.")
        else:
            changed = sum(len(c["changed"]) for c in files.values())
            added = sum(c["added"] for c in files.values())
            removed = sum(c["removed"] for c in files.values())
            lines += [
                f"Since {compare}: {rows(changed)} changed, {added} added "
                f"and {removed} removed, in {len(files)} case files. "
                "moved-rows.csv lists every changed value, old and new.",
                "",
                "| Case file | Rows changed | Rows added | Rows removed |",
                "|---|---:|---:|---:|",
            ]
            for name in sorted(files)[:TABLE_ROWS]:
                c = files[name]
                lines.append(f"| {name} | {len(c['changed'])} | {c['added']} | {c['removed']} |")
            if len(files) > TABLE_ROWS:
                lines.append(f"\n{len(files) - TABLE_ROWS} more case files are in moved-rows.csv.")
    (out / "release-notes.md").write_text("\n".join(lines) + "\n")
    with open(out / "moved-rows.csv", "w", newline="") as stream:
        writer = csv.writer(stream)
        writer.writerow(["case", "taxsimid", "change", "column", "old", "new"])
        writer.writerows(moves)
    summary = dict(info, moved_values=len(moves))
    (out / "version.json").write_text(json.dumps(summary, indent=2) + "\n")


def check_change(base):
    changed = git("diff", "--name-only", "--no-renames", base, "HEAD").split("\n")
    # A changed or removed snapshot means results moved, whatever moved
    # them (a compiler flag in CI, say); a new case file alone does not.
    moved = git("diff", "--name-only", "--no-renames", "--diff-filter=MD",
                base, "HEAD", "--", "tests/expected").split("\n")
    for path in fragment_paths():
        read_fragment(path)
    added = fragment_paths(base)
    needs = any(path.startswith(SOURCE) for path in changed if path) or any(moved)
    if needs and not added:
        raise VersionError(
            "This change edits src/ or tools/build.sh or changes tests/expected, "
            "so it needs a changelog fragment: add changelog.d/<name>.fixed.md "
            "(or .added.md or .breaking.md) with one line saying what changed. "
            "See changelog.d/README.md.")
    print(f"Changelog fragments added: {', '.join(added) or 'none needed'}")


def check_tag(tag):
    version = compute()["next_version"]
    if version is None:
        raise VersionError(f"{tag}: no changelog fragments since the last release")
    parsed = parse_version(tag[1:]) if tag.startswith("v") else None
    if parsed is None or format_version(parsed) != version:
        raise VersionError(
            f"{tag}: the fragments since the last release make this "
            f"v{version} (or a pre-release such as v{version}-rc.1)")
    print(f"{tag} matches the computed version {version}")


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    sub = parser.add_subparsers(dest="command", required=True)
    notes = sub.add_parser("notes")
    notes.add_argument("--out", type=Path, default=ROOT / "build/version")
    sub.add_parser("check").add_argument("base")
    sub.add_parser("check-tag").add_argument("tag")
    args = parser.parse_args(argv)
    try:
        if args.command == "notes":
            info = compute()
            compare = info["compared_with"]
            write_notes(info, moved_rows(compare) if compare else [], args.out)
            print(f"next version {info['next_version']}; wrote {args.out}")
        elif args.command == "check":
            check_change(args.base)
        else:
            check_tag(args.tag)
    except VersionError as error:
        sys.exit(f"version.py: {error}")


if __name__ == "__main__":
    main()
