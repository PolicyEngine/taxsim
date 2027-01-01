"""Exercise tools/version.py on small git repositories."""

import importlib.util
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import unittest

SCRIPT = Path(__file__).resolve().parents[1] / "tools/version.py"
HEADER = "taxsimid,year,state,fiitax,siitax,\"cd2026120313\"\n"


class VersionTest(unittest.TestCase):
    def setUp(self):
        scratch = tempfile.TemporaryDirectory()
        self.addCleanup(scratch.cleanup)
        self.repo = Path(scratch.name)
        (self.repo / "tools").mkdir()
        shutil.copyfile(SCRIPT, self.repo / "tools/version.py")
        self.git("init", "-q", "-b", "main")
        self.git("config", "user.name", "Test")
        self.git("config", "user.email", "test@example.com")
        self.git("config", "tag.gpgSign", "false")
        self.git("config", "commit.gpgSign", "false")
        self.commit({"src/a.for": "a\n",
                     "tests/expected/case.csv": HEADER + "1.,2024,0,100.00,0,0\n"})

    def git(self, *args, env=None):
        return subprocess.run(["git", "-C", self.repo, *args], check=True,
                              capture_output=True, text=True,
                              env=dict(os.environ, **(env or {}))).stdout

    def commit(self, files, remove=(), date=None):
        for name, text in files.items():
            path = self.repo / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text)
        for name in remove:
            self.git("rm", "-q", name)
        self.git("add", "-A")
        dates = {"GIT_AUTHOR_DATE": date, "GIT_COMMITTER_DATE": date} if date else None
        self.git("commit", "-q", "-m", "change", "--allow-empty", env=dates)
        return self.git("rev-parse", "HEAD").strip()

    def tag(self, name, annotated=True):
        if annotated:
            self.git("tag", "-a", name, "-m", name)
        else:
            self.git("tag", name)

    def run_script(self, *args):
        return subprocess.run(
            [sys.executable, "-B", self.repo / "tools/version.py", *args],
            capture_output=True, text=True)

    def notes(self, *args):
        out = self.repo / "build/version"
        result = self.run_script("notes", "--out", str(out), *args)
        self.assertEqual(result.returncode, 0, result.stderr)
        info = json.loads((out / "version.json").read_text())
        return info, (out / "release-notes.md").read_text(), \
            (out / "moved-rows.csv").read_text().splitlines()

    def test_versions_follow_the_imported_version(self):
        info, notes, _ = self.notes()
        self.assertIsNone(info["next_version"])
        self.assertIn("no changelog fragment added since 74.0.1", notes)
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n"})
        info, notes, _ = self.notes()
        self.assertEqual(info["next_version"], "74.0.2")
        self.assertIsNone(info["last_release"])
        self.assertIn("it becomes version 74.0.2.", notes)
        self.assertIn("## Fixed\n\n- Fix a.", notes)
        self.commit({"changelog.d/b.breaking.md": "Drop b.\n"})
        self.assertEqual(self.notes()[0]["next_version"], "75.0.0")

    def test_a_tag_on_an_older_version_does_not_lower_the_next(self):
        # main's first commit holds the version of January 9, 2023.
        self.tag("v44.0.0")
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n"})
        self.assertEqual(self.notes()[0]["next_version"], "74.0.2")
        self.commit({"changelog.d/b.breaking.md": "Drop b.\n"})
        self.assertEqual(self.notes()[0]["next_version"], "75.0.0")

    def test_a_release_uses_up_its_fragments_whatever_its_number(self):
        for tag in "v44.0.0", "v74.0.1":
            with self.subTest(tag):
                name = tag.replace(".", "-")
                self.commit({f"changelog.d/{name}.breaking.md": "Drop b.\n"})
                self.tag(tag)
                self.commit({f"changelog.d/{name}-after.fixed.md": "Fix a.\n"})
                info, _, _ = self.notes()
                self.assertEqual(info["next_version"], "74.0.2")
                self.assertEqual(info["last_release"], tag)

    def test_a_release_above_the_imported_version_sets_the_count(self):
        # Compare all three numbers with 74.0.1, not only the first.
        for tag, version in ("v74.0.2", "74.0.3"), ("v74.1.0", "74.1.1"):
            with self.subTest(tag):
                self.tag(tag)
                name = tag.replace(".", "-")
                self.commit({f"changelog.d/{name}-after.fixed.md": "Fix a.\n"})
                self.assertEqual(self.notes()[0]["next_version"], version)

    def test_bumps_follow_the_highest_fragment(self):
        self.tag("v75.2.3")
        for name, version in (("a.fixed.md", "75.2.4"), ("b.added.md", "75.3.0"),
                              ("c.fixed.md", "75.3.0"), ("d.breaking.md", "76.0.0")):
            self.commit({f"changelog.d/{name}": f"{name}\n"})
            self.assertEqual(self.notes()[0]["next_version"], version, name)

    def test_no_fragment_since_the_release_means_no_version(self):
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n"})
        self.tag("v75.0.0")
        self.commit({"README.md": "docs\n"})
        info, notes, _ = self.notes()
        self.assertIsNone(info["next_version"])
        self.assertIn("no changelog fragment added since v75.0.0", notes)
        # A released fragment stays as released.
        self.commit({"changelog.d/a.fixed.md": "Fix a, reworded.\n"})
        result = self.run_script("notes")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("changelog.d/a.fixed.md was in v75.0.0", result.stderr)

    def test_date_pre_release_and_head_tags_are_not_the_last_release(self):
        self.tag("v2026.12.08")
        self.commit({"changelog.d/a.breaking.md": "Fix a.\n"})
        self.tag("v2026.12.10", annotated=False)
        self.tag("v75.0.0-rc.1")
        info, _, _ = self.notes()
        self.assertIsNone(info["last_release"])
        self.assertEqual(info["next_version"], "75.0.0")
        self.tag("v75.0.0")
        info, notes, _ = self.notes("--tag", "v75.0.0")
        # The tag on HEAD is the release this commit makes, not the last one.
        self.assertIsNone(info["last_release"])
        self.assertIn(f"TAXSIM 75.0.0 is commit {info['commit']}.", notes)
        # Without --tag, the notes don't pick one of the tags on HEAD.
        self.assertIn("Not a release.", self.notes()[1])

    def test_moved_rows_compare_with_the_last_release(self):
        self.tag("v2026.12.08")
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n",
                     "tests/expected/case.csv":
                         HEADER + "1.,2024,0,100.0,0,0\n2.,2024,0,5.00,0,0\n"})
        info, notes, moved = self.notes()
        self.assertEqual(info["compared_with"], "v2026.12.08")
        # 100.00 and 100.0 are the same number.
        self.assertEqual(moved[1:], ["case.csv,2.,,added,,,"])
        self.tag("v75.0.0")
        self.commit({"changelog.d/b.fixed.md": "Fix b.\n",
                     "tests/expected/case.csv":
                         HEADER.replace("2026120313", "2027010112")
                         + "1.,2024,0,90.00,0,0\n",
                     "tests/expected/new.csv": HEADER + "7.,2024,0,1.00,0,0\n"})
        info, notes, moved = self.notes()
        self.assertEqual(info["compared_with"], "v75.0.0")
        self.assertEqual(info["next_version"], "75.0.1")
        # A new build stamp in the header is not a moved row.
        self.assertEqual(moved[1:], ["case.csv,1.,,changed,fiitax,100.0,90.00",
                                     "case.csv,2.,,removed,,,",
                                     "new.csv,7.,,added,,,"])
        self.assertIn("Since v75.0.0, results changed in 1 row, we added 1 row and we removed 1 row, in 2 case files.", notes)
        self.assertIn("the old and new value of the one changed result. It names each row we added or removed;", notes)
        self.assertEqual((info["rows_changed"], info["values_changed"],
                          info["rows_added"], info["rows_removed"]), (1, 1, 1, 1))

    def test_a_release_name_in_the_header_is_not_a_moved_row(self):
        self.tag("v75.0.0")
        rows = (self.repo / "tests/expected/case.csv").read_text()
        self.commit({"changelog.d/b.fixed.md": "Fix b.\n",
                     "tests/expected/case.csv":
                         rows.replace("cd2026120313", "taxsim_75_0_0_rc_1")})
        self.assertEqual(self.notes()[2][1:], [])

    def test_release_without_tests_expected_falls_back(self):
        # A tag in Dan's history holds no tests/expected.
        self.tag("v2026.12.08")
        history = self.commit({}, remove=["tests/expected/case.csv"])
        self.git("tag", "v75.4.2", history)
        self.commit({"changelog.d/a.added.md": "Add a.\n",
                     "tests/expected/case.csv": HEADER + "1.,2024,0,100.00,0,0\n"})
        info, _, moved = self.notes()
        self.assertEqual(info["last_release"], "v75.4.2")
        self.assertEqual(info["next_version"], "75.5.0")
        self.assertEqual(info["compared_with"], "v2026.12.08")
        self.assertEqual(moved[1:], [])

    def test_check_requires_a_fragment_for_source_changes(self):
        base = self.git("rev-parse", "HEAD").strip()
        self.commit({"README.md": "docs\n"})
        self.assertEqual(self.run_script("check", base).returncode, 0)
        self.commit({"src/a.for": "b\n"})
        result = self.run_script("check", base)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("needs a changelog fragment", result.stderr)
        self.commit({"changelog.d/fix-a.fixed.md": "Fix a.\n"})
        self.assertEqual(self.run_script("check", base).returncode, 0)
        base = self.git("rev-parse", "HEAD").strip()
        self.commit({"tools/build.sh": "flags\n"})
        self.assertNotEqual(self.run_script("check", base).returncode, 0)

    def test_check_requires_a_fragment_when_results_move(self):
        base = self.git("rev-parse", "HEAD").strip()
        # A new case file alone moves no result.
        self.commit({"tests/cases/new.csv": "taxsimid,year\n",
                     "tests/expected/new.csv": HEADER + "1.,2024,0,1.00,0,0\n"})
        self.assertEqual(self.run_script("check", base).returncode, 0)
        # A changed snapshot does, even with no change to src/.
        self.commit({".github/workflows/build.yml": "flags: -O2\n",
                     "tests/expected/case.csv": HEADER + "1.,2024,0,99.00,0,0\n"})
        result = self.run_script("check", base)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("changes tests/expected", result.stderr)

    def test_check_rejects_bad_fragments(self):
        base = self.git("rev-parse", "HEAD").strip()
        for name, text in (("changelog.d/a.changed.md", "Change a.\n"),
                           ("changelog.d/fix/a.fixed.md", "Fix a.\n"),
                           ("changelog.d/b.fixed.md", "\n"),
                           ("changelog.d/c.fixed.md", "Fix c.\nAnd more.\n")):
            self.commit({name: text})
            result = self.run_script("check", base)
            self.assertNotEqual(result.returncode, 0, name)
            self.assertIn(name, result.stderr)
            self.commit({}, remove=[name])
        self.commit({"changelog.d/README.md": "How to write fragments.\n"})
        self.assertEqual(self.run_script("check", base).returncode, 0)

    def test_check_tag(self):
        self.commit({"changelog.d/a.breaking.md": "Fix a.\n"})
        # tools/build.sh takes a release of at most 32 characters.
        longest = "v75.0.0-rc." + "1" * 22
        for tag, ok in (("v75.0.0", True), ("v75.0.0-rc.1", True),
                        ("v75.0.1", False), ("v2026.12.08", False),
                        ("75.0.0", False), ("v075.0.0", False),
                        ("v75.0.0-RC.1", False), ("v75.0.0-Rc.1", False),
                        ("v75.0.0-rc-1", False), ("v75.0.0-rc--1", False),
                        ("v75.0.0-rc-", False),
                        (longest, True), (longest + "1", False)):
            result = self.run_script("check-tag", tag)
            self.assertEqual(result.returncode == 0, ok, (tag, result.stderr))

    def test_notes_name_the_tag_they_were_given(self):
        self.commit({"changelog.d/a.breaking.md": "Fix a.\n",
                     "src/cdates.for": '      cdatev="2026120313"\n'})
        self.tag("v75.0.0-rc.2")
        self.tag("v75.0.0-rc.3")
        info, notes, _ = self.notes("--tag", "v75.0.0-rc.3")
        self.assertEqual(info["release"], "75.0.0-rc.3")
        # CI writes the notes before the builds finish, so they can't say
        # that a build succeeded.
        self.assertTrue(notes.startswith(
            f"TAXSIM 75.0.0-rc.3 is commit {info['commit']}. "
            "Its source sets build stamp cd2026120313.\n"), notes)
        self.assertNotIn("executable", notes)
        self.assertNotIn("built", notes)
        result = self.run_script("notes", "--tag", "v75.0.1")
        self.assertNotEqual(result.returncode, 0)

    def test_renamed_or_reused_fragments_fail(self):
        self.commit({"changelog.d/a.breaking.md": "Drop a.\n"})
        self.tag("v75.2.3")
        base = self.git("rev-parse", "HEAD").strip()
        # Renaming a released fragment would count it again as 76.0.0.
        self.git("mv", "changelog.d/a.breaking.md", "changelog.d/b.breaking.md")
        self.commit({})
        result = self.run_script("check", base)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("removes or renames changelog.d/a.breaking.md", result.stderr)
        self.assertNotEqual(self.run_script("notes").returncode, 0)
        # Deleting it, then reusing its name, would lose the next bump.
        self.git("reset", "-q", "--hard", base)
        self.commit({}, remove=["changelog.d/a.breaking.md"])
        middle = self.git("rev-parse", "HEAD").strip()
        self.commit({"src/a.for": "fix\n", "changelog.d/a.breaking.md": "Fix a.\n"})
        result = self.run_script("check", middle)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("was in v75.2.3", result.stderr)

    def test_a_change_that_brings_in_a_release_fails_the_check(self):
        main = self.git("rev-parse", "HEAD").strip()
        self.git("checkout", "-q", "-b", "feature")
        self.commit({"src/a.for": "b\n", "changelog.d/a.fixed.md": "Fix a.\n"})
        self.tag("v75.0.0")
        self.git("checkout", "-q", "main")
        self.git("merge", "-q", "--no-ff", "-m", "merge", "feature")
        # The release was tagged off main: with or without later edits or a
        # new fragment, the check names it rather than asking for one.
        for extra in ({}, {"src/a.for": "c\n", "changelog.d/b.fixed.md": "Fix b.\n"}):
            self.commit(extra)
            result = self.run_script("check", main)
            self.assertNotEqual(result.returncode, 0)
            self.assertIn(f"brings in v75.0.0, which {main} doesn't hold",
                          result.stderr)
        # notes still give the next version, from the fragment since v75.0.0.
        self.assertEqual(self.notes()[0]["next_version"], "75.0.1")
        # Checked against a base that holds the release, it passes.
        self.assertEqual(self.run_script("check", "v75.0.0").returncode, 0)

    def test_nested_case_files_keep_their_paths(self):
        self.commit({"tests/expected/sub/case.csv": HEADER + "1.,2024,0,5.00,0,0\n"})
        self.tag("v2026.12.08")
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n",
                     "tests/expected/case.csv": HEADER + "1.,2024,0,90.00,0,0\n",
                     "tests/expected/sub/case.csv": HEADER + "1.,2024,0,6.00,0,0\n"})
        self.assertEqual(self.notes()[2][1:], ["case.csv,1.,,changed,fiitax,100.00,90.00",
                                               "sub/case.csv,1.,,changed,fiitax,5.00,6.00"])

    def test_a_change_without_a_fragment_gets_notes_then_fails_check(self):
        # In CI's order: notes, then check against the base.
        self.commit({"changelog.d/a.added.md": "Add a.\n"})
        self.tag("v75.0.0")
        base = self.git("rev-parse", "HEAD").strip()
        self.commit({"src/a.for": "changed\n"})
        self.assertIsNone(self.notes()[0]["next_version"])
        result = self.run_script("check", base)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("needs a changelog fragment", result.stderr)

    def test_a_release_from_another_line_is_refused(self):
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n"})
        self.tag("v75.0.0")
        self.git("checkout", "-q", "-b", "maint")
        self.commit({"src/b.for": "b\n", "changelog.d/b.fixed.md": "Fix b.\n"})
        self.tag("v75.0.1")
        self.git("checkout", "-q", "main")
        self.commit({"src/c.for": "c\n", "changelog.d/c.added.md": "Add c.\n"})
        self.tag("v75.1.0")
        main = self.git("rev-parse", "HEAD").strip()
        self.git("merge", "-q", "--no-ff", "-m", "merge", "maint")
        for result in (self.run_script("notes"), self.run_script("check", main),
                       self.run_script("check-tag", "v75.1.1")):
            self.assertNotEqual(result.returncode, 0)
            self.assertIn("v75.0.1 is in this commit's history but not in v75.1.0",
                          result.stderr)
        # Merged before main's release, it is in that release's history.
        self.git("reset", "-q", "--hard", main)
        self.git("tag", "-d", "v75.1.0")
        self.git("merge", "-q", "--no-ff", "-m", "merge", "maint")
        self.assertEqual(self.run_script("check-tag", "v75.1.0").returncode, 0)
        # As a pull request into main, that merge brings in v75.0.1.
        result = self.run_script("check", main)
        self.assertIn("brings in v75.0.1", result.stderr)
        self.tag("v75.1.0")
        self.commit({"src/d.for": "d\n", "changelog.d/d.fixed.md": "Fix d.\n"})
        self.assertEqual(self.notes()[0]["next_version"], "75.1.1")

    def test_notes_give_each_fragment_as_written(self):
        line = ("Add `printf 'version\\n' | taxsim`, *as* [written](#x) \\ here, "
                "for $1\u00a0000 and 5\u202f%.")
        self.commit({"changelog.d/a.added.md": line + "\n"})
        _, notes, _ = self.notes()
        self.assertIn(f"- {line}\n", notes)
        # Spaces around the line go, and so do a CRLF ending and blank lines
        # after it; no-break spaces at either end stay.
        for written, shown in ((f"  {line} \r\n\r\n", line),
                               (f"\u00a0{line}\u202f", f"\u00a0{line}\u202f")):
            (self.repo / "changelog.d/a.added.md").write_bytes(written.encode())
            self.commit({})
            _, notes, _ = self.notes()
            self.assertIn(f"- {shown}\n", notes)

    def test_fragments_hold_text_only(self):
        for text in (b"Fix \xff.\n", b"Fix\x07 a.\n", "Fix \u202ea.\n".encode(),
                     "Fix\u200b a.\n".encode(), b"\tFix the rate.\t\n",
                     b"Fix the rate.\x1c\n", b"Fix\r the rate.\n",
                     "Fix\u2028the rate.\n".encode(), "Fix the rate.\u2029".encode()):
            (self.repo / "changelog.d").mkdir(exist_ok=True)
            (self.repo / "changelog.d/a.fixed.md").write_bytes(text)
            self.commit({})
            result = self.run_script("notes")
            self.assertNotEqual(result.returncode, 0, text)
            self.assertIn("without tabs or other control, invisible format or "
                          "line-separator characters", result.stderr)

    def test_long_notes_fail(self):
        self.commit({"changelog.d/a.fixed.md": "x" * 119_000 + "\n"})
        self.assertEqual(self.run_script("notes").returncode, 0)
        self.commit({"changelog.d/b.fixed.md": "y" * 2_000 + "\n"})
        result = self.run_script("notes")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("over the 120,000 that fit", result.stderr)

    def test_long_notes_cut_first_sentences_after_a_word(self):
        # 300 one-sentence entries of 600 characters don't fit whole.
        files = {f"changelog.d/n{i}.fixed.md": f"Entry {i}: " + "word " * 117
                 + "end.\n" for i in range(300)}
        link = "Iowa: see [" + "the page " * 60 + "here](http://x)"
        files["changelog.d/short.fixed.md"] = "Ohio: new rates.\n"
        files["changelog.d/drop.breaking.md"] = "Drop v99. " + "y" * 300 + "\n"
        files["changelog.d/link.fixed.md"] = link + " and more than that.\n"
        self.commit(files)
        _, notes, _ = self.notes()
        self.assertLessEqual(len(notes), 120_000)
        self.assertGreater(len(notes), 115_000)
        listed = [line for line in notes.splitlines() if line.startswith("- ")]
        self.assertEqual(len(listed), 303)
        self.assertIn("- Ohio: new rates.", listed)
        self.assertIn("- Drop v99. " + "y" * 300, listed)
        self.assertIn(f"- {link} and more than that.", listed)
        self.assertTrue(all(re.fullmatch(r"- Entry \d+:( word)+ \[\u2026\]", line)
                            for line in listed if "Entry" in line))
        self.assertIn("gives only its first sentence, or the start of it.", notes)

    def test_first_sentences_that_fit_are_not_cut_further(self):
        self.commit({
            "changelog.d/a.breaking.md": "B" * 119_614 + "\n",
            "changelog.d/b.fixed.md": "Fixed Ohio. " + "More " * 100 + "details.\n"})
        _, notes, _ = self.notes()
        self.assertIn("- Fixed Ohio. [\u2026]\n", notes)
        self.assertIn("gives only its first sentence. changelog.d", notes)

    def test_dc_does_not_end_a_sentence(self):
        self.commit({
            "changelog.d/a.breaking.md": "B" * 119_600 + "\n",
            "changelog.d/b.fixed.md": "D.C. 2022: new rates. " + "More " * 100
            + "details.\n"})
        _, notes, _ = self.notes()
        self.assertIn("- D.C. 2022: new rates. [\u2026]\n", notes)

    def test_schedule_c_ends_a_sentence(self):
        self.commit({
            "changelog.d/a.breaking.md": "B" * 119_600 + "\n",
            "changelog.d/b.fixed.md": "Losses go on Schedule C. " + "More " * 100
            + "details.\n"})
        _, notes, _ = self.notes()
        self.assertIn("- Losses go on Schedule C. [\u2026]\n", notes)

    def test_word_cuts(self):
        spec = importlib.util.spec_from_file_location("taxsim_version", SCRIPT)
        version = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(version)
        words = "word " * 30
        # A cut keeps to the plain text before the first mark.
        plain = "Ohio: " + words
        for marked in ("`a b`", "``a ` b``", "\\``a b`", "[a b](http://x 'y ) z')",
                       "[a \\] b](http://x)", "**a b**", "_a b_", "<b>a b</b>",
                       "~~a b~~", "~a b~", "$a b$", "| a b |"):
            cuts = version.word_cuts(f"{plain}{marked} {words}")
            self.assertEqual(cuts[-1], f"{plain}[\u2026]", marked)
            self.assertEqual(version.word_cuts(f"Ohio: {marked} {words}"), [])
        for text in (plain, "$5 (6%): a/b, " + words, "\U0001d7d8 " + words):
            sizes = [version.utf16_units(cut) for cut in version.word_cuts(text)]
            self.assertGreaterEqual(sizes[0], version.SHORTEST)
            self.assertEqual(sizes, sorted(sizes))
        self.assertEqual(version.word_cuts("A" * 100), [])
        fixed = {"type": "fixed"}
        text = "A" * 59 + " a " + "x" * 39
        self.assertEqual(version.fit_words([fixed], [text], 63),
                         ["A" * 59 + " [\u2026]"])
        self.assertEqual(version.fit_words([], [], -1), [])
        self.assertEqual(version.fit_words([{"type": "breaking"}], [words], 9), [words])
        # The width found is the widest that fits, whatever the room.
        texts = ["a" * (n % 9 + 1) + " " + " ".join(
            "b" * (n * k % 7 + 1) for k in range(n + 9)) for n in range(25)]
        items = [fixed] * len(texts)
        size = version.utf16_units
        sizes = {size(cut) for text in texts for cut in version.word_cuts(text) + [text]}
        previous = 0
        for room in range(800, sum(map(size, texts)) + 1, 37):
            total = sum(map(size, version.fit_words(items, texts, room)))
            best = max((sum(max([size(c) for c in version.word_cuts(t) + [t]
                                 if size(c) <= width]
                                or [size((version.word_cuts(t) + [t])[0])]) for t in texts)
                        for width in sizes), key=lambda s: (s <= room, s if s <= room else -s))
            self.assertEqual(total, best, room)
            self.assertGreaterEqual(total, previous)
            previous = total

    def test_long_notes_shorten_the_longest_entries(self):
        first = "Under Minn. Stat. 290.06 the credit is right."
        self.commit({
            "changelog.d/a.fixed.md": f"{first} " + "X" * 90_000 + "\n",
            "changelog.d/b.fixed.md": "Ohio: new rates. A second sentence.\n",
            "changelog.d/c.breaking.md": "Drop v99. " + "y" * 91_000 + "\n"})
        _, notes, _ = self.notes()
        self.assertLessEqual(len(notes), 120_000)
        self.assertIn(f"- {first} [\u2026]\n", notes)
        self.assertIn("- Ohio: new rates. A second sentence.\n", notes)
        self.assertIn("- Drop v99. " + "y" * 91_000 + "\n", notes)
        self.assertEqual(notes.count("changelog.d at this commit"), 1)
        # Notes that fit keep every word and don't mention shortening.
        self.commit({"changelog.d/a.fixed.md": f"{first} More.\n"})
        _, notes, _ = self.notes()
        self.assertIn(f"- {first} More.\n", notes)
        self.assertNotIn("changelog.d at this commit", notes)

    def test_case_files_need_a_taxsimid_and_quoted_quotes(self):
        self.tag("v2026.12.08")
        for text, error in (
                ("state,year,fiitax\n9,2024,100\n", "the header has no taxsimid"),
                (HEADER + '1.,2024,0,10"0.00,0,0\n', "line 2: quote each field"),
                (HEADER + "\r\n2.,2024,0,1,0,0\r\n", "line 2: an empty line"),
                ("\r\n" + HEADER + "2.,2024,0,1,0,0\n", "line 1: an empty line"),
                (HEADER + '1.,2024,0,"10""0",0,0\n2.,"20\n24",0,1,0,0\n', None)):
            self.commit({"changelog.d/a.fixed.md": "Fix a.\n",
                         "tests/expected/case.csv": text})
            result = self.run_script("notes")
            if error:
                self.assertNotEqual(result.returncode, 0, text)
                self.assertIn(error, result.stderr)
            else:
                self.assertEqual(result.returncode, 0, result.stderr)

    def test_rows_in_repeated_states_pair_within_their_state(self):
        rows = lambda pairs: "".join(f"1.,2024,{state},{tax}.00,0,0\n" for state, tax in pairs)
        self.commit({"tests/expected/case.csv": HEADER + rows(
            [(9, 100), (9, 200), (10, 300), (10, 400)])})
        self.tag("v2026.12.08")
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n",
                     "tests/expected/case.csv": HEADER + rows(
                         [(10, 301), (10, 401), (9, 101), (9, 201)])})
        self.assertEqual(self.notes()[2][1:], [
            "case.csv,1.,3,changed,fiitax,100.00,101.00",
            "case.csv,1.,4,changed,fiitax,200.00,201.00",
            "case.csv,1.,1,changed,fiitax,300.00,301.00",
            "case.csv,1.,2,changed,fiitax,400.00,401.00"])

    def test_rows_key_on_the_taxsimid_column(self):
        self.tag("v2026.12.08")
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n",
                     "tests/expected/case.csv":
                         "state,year,taxsimid,fiitax,siitax,\"cd2026120313\"\n"
                         "0,2024,1.,100.00,0,0\n"})
        self.assertEqual(self.notes()[2][1:], [])

    def test_a_linked_snapshot_directory_fails(self):
        self.tag("v2026.12.08")
        self.git("mv", "tests/expected", "tests/regular")
        (self.repo / "tests/expected").symlink_to("regular")
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n"})
        result = self.run_script("notes")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("tests/expected at HEAD: make it a regular file or directory",
                      result.stderr)
        # Nor may tests itself be a link.
        self.git("reset", "-q", "--hard", "v2026.12.08")
        self.git("mv", "tests", "checks")
        (self.repo / "tests").symlink_to("checks")
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n"})
        result = self.run_script("notes")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("tests at HEAD: make it a directory", result.stderr)

    def test_a_broken_quote_fails_with_its_line(self):
        self.tag("v2026.12.08")
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n",
                     "tests/expected/case.csv":
                         HEADER + '1.,2024,0,100.00,0,"0\n2.,2024,0,80.00,0,0\n'})
        result = self.run_script("notes")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("tests/expected/case.csv at HEAD, line", result.stderr)

    def test_checksum_cases_are_reported_apart_from_rows(self):
        one, two = "1" * 64 + "\n", "2" * 64 + "\n"
        rows = HEADER + "9.,2024,0,7.00,0,0\n"
        self.commit({"tests/expected/hidden.csv": rows,
                     "tests/expected/gone.csv.sha256": one,
                     "tests/expected/same.csv.sha256": one,
                     "tests/expected/shown.csv.sha256": one})
        self.tag("v2026.12.08")
        # Replacing a case's rows with a checksum removes no row.
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n",
                     "tests/expected/hidden.csv.sha256": one,
                     "tests/expected/new.csv.sha256": one,
                     "tests/expected/shown.csv": rows},
                    remove=("tests/expected/hidden.csv",
                            "tests/expected/gone.csv.sha256",
                            "tests/expected/shown.csv.sha256"))
        info, notes, moved = self.notes()
        self.assertEqual((info["checksum_cases"], info["case_files"],
                          info["rows_added"], info["rows_removed"]), (4, 0, 0, 0))
        self.assertEqual(moved[1:], [
            f"gone.csv,,,checksum removed,,{one.strip()},",
            f"hidden.csv,,,rows replaced by checksum,,,{one.strip()}",
            f"new.csv,,,checksum added,,,{one.strip()}",
            f"shown.csv,,,checksum replaced by rows,,{one.strip()},"])
        self.assertIn("| hidden.csv | rows replaced by checksum |", notes)
        self.assertNotIn("same.csv", notes)
        self.assertNotIn("we removed", notes)
        self.tag("v75.0.0")
        # A changed checksum alone counts as a result that moved.
        self.commit({"tests/expected/hidden.csv.sha256": two})
        result = self.run_script("check", "HEAD^1")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("needs a changelog fragment", result.stderr)
        self.commit({"changelog.d/b.fixed.md": "Fix b.\n"})
        info, notes, moved = self.notes()
        self.assertEqual(moved[1:], [
            f"hidden.csv,,,checksum changed,,{one.strip()},{two.strip()}"])
        self.assertIn("| hidden.csv | checksum changed |", notes)
        self.assertNotIn("No tests/expected result moved", notes)
        # With rows moved as well, the notes give both.
        self.commit({"tests/expected/case.csv": HEADER + "1.,2024,0,90.00,0,0\n"})
        info, notes, _ = self.notes()
        self.assertEqual((info["rows_changed"], info["checksum_cases"]), (1, 1))
        self.assertIn("| case.csv | 1 | 0 | 0 |\n\nFor these cases,", notes)

    def test_checksum_files_are_checked(self):
        # With no date tag and with one, so with and without a comparison.
        good = "1" * 64 + "\n"
        self.tag("v2026.12.08")
        for files, message in (
                ({"tests/expected/bad.csv.sha256": "abc\n"},
                 "write one SHA-256 in lower-case hex"),
                ({"tests/expected/bad.csv.sha256": good,
                  "tests/expected/bad.csv": HEADER}, "not both")):
            self.commit(dict(files, **{"changelog.d/a.fixed.md": "Fix a.\n"}))
            for tagged in (True, False):
                if not tagged:
                    self.git("tag", "-d", "v2026.12.08")
                result = self.run_script("notes")
                self.assertNotEqual(result.returncode, 0, (files, tagged))
                self.assertIn("tests/expected/bad.csv", result.stderr)
                self.assertIn(message, result.stderr)
                if not tagged:
                    self.git("tag", "v2026.12.08", "HEAD~1")
            self.git("reset", "-q", "--hard", "HEAD~1")

    def test_case_files_are_checked_with_nothing_to_compare(self):
        # No date tag, so the notes compare with nothing.
        self.commit({"changelog.d/a.breaking.md": "Fix a.\n",
                     "tests/expected/ragged.csv": HEADER + "1.,2024,0\n"})
        result = self.run_script("notes", "--tag", "v75.0.0")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("ragged.csv at HEAD, line 2", result.stderr)

    def test_rows_sharing_a_taxsimid_pair_by_year_and_state(self):
        # An all-state run gives each state's row the same taxsimid.
        self.commit({"tests/expected/case.csv": HEADER
                     + "1.,2024,1,10.00,0,0\n1.,2024,2,20.00,0,0\n"})
        self.tag("v2026.12.08")
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n",
                     "tests/expected/case.csv": HEADER
                     + "1.,2024,2,21.00,0,0\n1.,2024,1,11.00,0,0\n"})
        info, _, moved = self.notes()
        self.assertEqual(moved[1:], ["case.csv,1.,2,changed,fiitax,10.00,11.00",
                                     "case.csv,1.,1,changed,fiitax,20.00,21.00"])
        self.assertEqual((info["rows_changed"], info["values_changed"]), (2, 2))

    def test_rows_count_once_each_whatever_their_labels(self):
        # "1 (2)" is a taxsimid, not the second row with taxsimid 1.
        self.commit({"tests/expected/case.csv": HEADER
                     + "1,2024,1,1,0,0\n1,2024,1,2,0,0\n1 (2),2024,1,3,0,0\n"})
        self.tag("v2026.12.08")
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n",
                     "tests/expected/case.csv": HEADER
                     + "1,2024,1,1,0,0\n1,2024,1,5,0,0\n1 (2),2024,1,6,0,0\n"})
        info, _, moved = self.notes()
        self.assertEqual(info["rows_changed"], 2)
        self.assertEqual(moved, ["case,taxsimid,occurrence,change,column,old,new",
                                 "case.csv,1,2,changed,fiitax,2,5",
                                 "case.csv,1 (2),,changed,fiitax,3,6"])

    def test_taxsimids_compare_on_every_digit(self):
        big = "1" + "0" * 29
        self.commit({"tests/expected/case.csv": HEADER
                     + f"{big}1.,2024,0,1.00,0,0\n{big}2.,2024,0,2.00,0,0\n"})
        self.tag("v2026.12.08")
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n",
                     "tests/expected/case.csv": HEADER
                     + f"{big}1.,2024,0,1.00,0,0\n{big}2.,2024,0,3.00,0,0\n"})
        self.assertEqual(self.notes()[2][1:], [f"case.csv,{big}2.,,changed,fiitax,2.00,3.00"])

    def test_case_files_must_be_regular_rectangular_csv(self):
        self.tag("v2026.12.08")
        base = self.git("rev-parse", "HEAD").strip()
        # A byte order mark changes no result.
        (self.repo / "tests/expected/case.csv").write_bytes(
            b"\xef\xbb\xbf" + (HEADER + "1.,2024,0,100.00,0,0\n").encode())
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n"})
        self.assertEqual(self.notes()[2][1:], [])
        for name, text, error in (
                ("ragged.csv", HEADER + "1.,2024,0,1.00\n", "ragged.csv at HEAD, line 2: 4 fields"),
                ("twice.csv", "taxsimid,year,year\n1.,2024,2025\n", "the header repeats year")):
            self.git("reset", "-q", "--hard", base)
            self.commit({"changelog.d/a.fixed.md": "Fix a.\n", f"tests/expected/{name}": text})
            result = self.run_script("notes")
            self.assertNotEqual(result.returncode, 0, name)
            self.assertIn(error, result.stderr)
        self.git("reset", "-q", "--hard", base)
        (self.repo / "tests/expected/link.csv").symlink_to("case.csv")
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n"})
        result = self.run_script("notes")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("link.csv at HEAD: make it a regular file", result.stderr)

    def test_a_fragment_must_be_a_regular_file(self):
        base = self.git("rev-parse", "HEAD").strip()
        self.commit({"notes.txt": "Fix a.\n"})
        (self.repo / "changelog.d").mkdir()
        (self.repo / "changelog.d/a.fixed.md").symlink_to("../notes.txt")
        self.commit({"src/a.for": "b\n"})
        for args in (("notes",), ("check", base)):
            result = self.run_script(*args)
            self.assertNotEqual(result.returncode, 0, args)
            self.assertIn("changelog.d/a.fixed.md: make it a regular file", result.stderr)

    def test_tag_names_split_only_at_line_ends(self):
        self.git("tag", "v9.9.9\u2003x")
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n"})
        info, _, _ = self.notes()
        self.assertIsNone(info["last_release"])
        self.assertEqual(info["next_version"], "74.0.2")

    def test_an_impossible_date_tag_is_not_the_comparison(self):
        self.tag("v2026.12.08")
        self.commit({"tests/expected/case.csv": HEADER + "1.,2024,0,50.00,0,0\n"})
        self.tag("v2026.13.45")
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n",
                     "tests/expected/case.csv": HEADER + "1.,2024,0,60.00,0,0\n"})
        info, _, moved = self.notes()
        self.assertEqual(info["compared_with"], "v2026.12.08")
        self.assertEqual(moved[1:], ["case.csv,1.,,changed,fiitax,100.00,60.00"])

    def test_notes_show_any_case_file_name_and_fragment(self):
        names = ("a|b.csv", "c\\x0ad.csv", "c\nd.csv")
        self.commit({f"tests/expected/{name}": HEADER + "1.,2024,0,1.00,0,0\n"
                     for name in names})
        self.tag("v2026.12.08")
        (self.repo / "changelog.d").mkdir()
        self.commit({"changelog.d/a.fixed.md": "Fix c\\x0ad.\n",
                     **{f"tests/expected/{name}": HEADER + "1.,2024,0,2.00,0,0\n"
                        for name in names}})
        _, notes, moved = self.notes()
        self.assertIn("- Fix c\\x0ad.\n", notes)
        # Each cell renders as the name, a backslash in it apart from an
        # escaped line break: c\\x0ad.csv and c\x0ad.csv.
        self.assertIn("| a\\|b.csv | 1 | 0 | 0 |", notes)
        self.assertIn("| c\\\\\\\\x0ad.csv | 1 | 0 | 0 |", notes)
        self.assertIn("| c\\\\x0ad.csv | 1 | 0 | 0 |", notes)
        self.assertEqual("\n".join(moved[1:]), "\n".join([
            "a|b.csv,1.,,changed,fiitax,1.00,2.00",
            '"c\nd.csv",1.,,changed,fiitax,1.00,2.00',
            "c\\x0ad.csv,1.,,changed,fiitax,1.00,2.00"]))

    def test_notes_read_the_active_stamp(self):
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n",
                     "src/cdates.for": 'c     cdatev="2025120313"\n'
                                       '      cdatev="2026120313"\n'})
        self.assertEqual(self.notes()[0]["stamp"], "cd2026120313")

    def test_check_reads_every_path_git_can_hold(self):
        base = self.git("rev-parse", "HEAD").strip()
        # Git quotes non-ASCII paths unless asked not to.
        self.commit({"src/caf\u00e9.for": "x\n"})
        self.assertNotEqual(self.run_script("check", base).returncode, 0)
        self.git("reset", "-q", "--hard", base)
        # A snapshot replaced by a symlink changes type, not content.
        (self.repo / "tests/expected/case.csv").unlink()
        (self.repo / "tests/expected/case.csv").symlink_to("other.csv")
        self.commit({})
        self.assertNotEqual(self.run_script("check", base).returncode, 0)
        self.git("reset", "-q", "--hard", base)
        # tools/build.sh is one file, not a prefix.
        self.commit({"tools/build.sh.md": "notes\n"})
        self.assertEqual(self.run_script("check", base).returncode, 0)

    def test_moved_rows_read_non_ascii_case_files(self):
        self.commit({"tests/expected/pr\u00e9.csv": HEADER + "1.,2024,0,1.00,0,0\n"})
        self.tag("v2026.12.08")
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n",
                     "tests/expected/pr\u00e9.csv": HEADER + "1.,2024,0,2.00,0,0\n"})
        self.assertEqual(self.notes()[2][1:], ["pr\u00e9.csv,1.,,changed,fiitax,1.00,2.00"])

    def test_pre_release_is_never_the_comparison(self):
        self.tag("v2026.12.08")
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n",
                     "tests/expected/case.csv": HEADER + "1.,2024,0,90.00,0,0\n"})
        self.tag("v75.0.0-rc.1")
        self.commit({"README.md": "docs\n"})
        info, _, moved = self.notes()
        self.assertEqual(info["compared_with"], "v2026.12.08")
        self.assertEqual(moved[1:], ["case.csv,1.,,changed,fiitax,100.00,90.00"])

    def test_comparison_takes_the_latest_date_not_the_newest_tag(self):
        # v2026.12.20 sits on an older commit than v2026.12.08, so
        # ordering by creation date would pick the wrong one.
        self.git("checkout", "-q", "-b", "side")
        self.commit({"tests/expected/case.csv": HEADER + "1.,2024,0,80.00,0,0\n"},
                    date="2026-12-01T00:00:00Z")
        self.git("tag", "v2026.12.20")
        self.git("checkout", "-q", "main")
        self.commit({"tests/expected/case.csv": HEADER + "1.,2024,0,70.00,0,0\n"},
                    date="2026-12-05T00:00:00Z")
        self.git("tag", "v2026.12.08")
        self.git("merge", "-q", "-s", "ours", "-m", "merge", "side")
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n",
                     "tests/expected/case.csv": HEADER + "1.,2024,0,60.00,0,0\n"})
        info, _, moved = self.notes()
        self.assertEqual(info["compared_with"], "v2026.12.20")
        self.assertEqual(moved[1:], ["case.csv,1.,,changed,fiitax,80.00,60.00"])

    def test_a_date_tag_pushed_since_versioning_is_not_the_comparison(self):
        self.tag("v2026.12.08")
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n",
                     "tests/expected/case.csv": HEADER + "1.,2024,0,200.00,0,0\n"})
        self.tag("v2026.12.20")
        self.assertNotEqual(self.run_script("check-tag", "v2026.12.20").returncode, 0)
        self.commit({"README.md": "docs\n"})
        info, _, moved = self.notes()
        self.assertEqual(info["compared_with"], "v2026.12.08")
        self.assertEqual(moved[1:], ["case.csv,1.,,changed,fiitax,100.00,200.00"])

    def test_only_plain_numbers_compare_by_value(self):
        # Python's Decimal reads every spelling on the left as the number 12.
        for text in ("__12__", "1_2", "\uff11\uff12"):
            self.commit({"tests/expected/case.csv": HEADER + "1.,2024,0,12,0,0\n"})
            self.git("tag", "-f", "v2026.12.08")
            self.commit({"tests/expected/case.csv": HEADER + f"1.,2024,0,{text},0,0\n"})
            self.assertEqual(self.notes()[2][1:],
                             [f"case.csv,1.,,changed,fiitax,12,{text}"])
        for text in ("12.", "12.00", "+12", "1.2E+01", "120e-1"):
            self.commit({"tests/expected/case.csv": HEADER + "1.,2024,0,12,0,0\n"})
            self.git("tag", "-f", "v2026.12.08")
            self.commit({"tests/expected/case.csv": HEADER + f"1.,2024,0,{text},0,0\n"})
            self.assertEqual(self.notes()[2][1:], [], text)

    def test_rows_match_by_value_and_number(self):
        self.commit({"tests/expected/case.csv": HEADER
                     + "1.,2024,9,100.00,0,0\n1.,2024,10,80.00,0,0\n"
                     + "2.,2024,0,9007199254740992.00,0,0\n"})
        self.tag("v2026.12.08")
        # Drop the state 9 row, respell an ID, move a large number by one.
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n",
                     "tests/expected/case.csv": HEADER
                     + "1.0,2024,10,80.00,0,0\n"
                     + "2,2024,0,9007199254740993.00,0,0\n"})
        self.assertEqual(self.notes()[2][1:], [
            "case.csv,1.,1,removed,,,",
            "case.csv,2,,changed,fiitax,9007199254740992.00,9007199254740993.00"])


if __name__ == "__main__":
    unittest.main()
