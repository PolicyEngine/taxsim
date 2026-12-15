"""Exercise tools/version.py on small git repositories."""

import json
import os
from pathlib import Path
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

    def test_first_version_is_1_0_0(self):
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n"})
        info, notes, _ = self.notes()
        self.assertEqual(info["next_version"], "1.0.0")
        self.assertIsNone(info["last_release"])
        self.assertIn("it becomes version 1.0.0.", notes)
        self.assertIn("## Fixed\n\n- Fix a.", notes)

    def test_bumps_follow_the_highest_fragment(self):
        self.tag("v1.2.3")
        for name, version in (("a.fixed.md", "1.2.4"), ("b.added.md", "1.3.0"),
                              ("c.fixed.md", "1.3.0"), ("d.breaking.md", "2.0.0")):
            self.commit({f"changelog.d/{name}": f"{name}\n"})
            self.assertEqual(self.notes()[0]["next_version"], version, name)

    def test_no_fragment_since_the_release_means_no_version(self):
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n"})
        self.tag("v1.0.0")
        self.commit({"README.md": "docs\n"})
        info, notes, _ = self.notes()
        self.assertIsNone(info["next_version"])
        self.assertIn("no changelog fragment added since v1.0.0", notes)
        # A released fragment stays as released.
        self.commit({"changelog.d/a.fixed.md": "Fix a, reworded.\n"})
        result = self.run_script("notes")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("changelog.d/a.fixed.md was in v1.0.0", result.stderr)

    def test_date_pre_release_and_head_tags_are_not_the_last_release(self):
        self.tag("v2026.12.08")
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n"})
        self.tag("v2026.12.10", annotated=False)
        self.tag("v1.0.0-rc.1")
        info, _, _ = self.notes()
        self.assertIsNone(info["last_release"])
        self.assertEqual(info["next_version"], "1.0.0")
        self.tag("v1.0.0")
        info, notes, _ = self.notes("--tag", "v1.0.0")
        # The tag on HEAD is the release this commit makes, not the last one.
        self.assertIsNone(info["last_release"])
        self.assertIn("CI built TAXSIM 1.0.0 from commit", notes)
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
        self.tag("v1.0.0")
        self.commit({"changelog.d/b.fixed.md": "Fix b.\n",
                     "tests/expected/case.csv":
                         HEADER.replace("2026120313", "2027010112")
                         + "1.,2024,0,90.00,0,0\n",
                     "tests/expected/new.csv": HEADER + "7.,2024,0,1.00,0,0\n"})
        info, notes, moved = self.notes()
        self.assertEqual(info["compared_with"], "v1.0.0")
        self.assertEqual(info["next_version"], "1.0.1")
        # A new build stamp in the header is not a moved row.
        self.assertEqual(moved[1:], ["case.csv,1.,,changed,fiitax,100.0,90.00",
                                     "case.csv,2.,,removed,,,",
                                     "new.csv,7.,,added,,,"])
        self.assertIn("Since v1.0.0, results changed in 1 row, we added 1 row and we removed 1 row, in 2 case files.", notes)
        self.assertIn("the old and new value of the one changed result. It names each row we added or removed;", notes)
        self.assertEqual((info["rows_changed"], info["values_changed"],
                          info["rows_added"], info["rows_removed"]), (1, 1, 1, 1))

    def test_release_without_tests_expected_falls_back(self):
        # A tag in Dan's history holds no tests/expected.
        self.tag("v2026.12.08")
        history = self.commit({}, remove=["tests/expected/case.csv"])
        self.git("tag", "v1.4.2", history)
        self.commit({"changelog.d/a.added.md": "Add a.\n",
                     "tests/expected/case.csv": HEADER + "1.,2024,0,100.00,0,0\n"})
        info, _, moved = self.notes()
        self.assertEqual(info["last_release"], "v1.4.2")
        self.assertEqual(info["next_version"], "1.5.0")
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
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n"})
        # tools/build.sh takes a release of at most 32 characters.
        longest = "v1.0.0-rc." + "1" * 23
        for tag, ok in (("v1.0.0", True), ("v1.0.0-rc.1", True),
                        ("v1.0.1", False), ("v2026.12.08", False),
                        ("1.0.0", False), ("v01.0.0", False),
                        ("v1.0.0-RC.1", False), ("v1.0.0-Rc.1", False),
                        (longest, True), (longest + "1", False)):
            result = self.run_script("check-tag", tag)
            self.assertEqual(result.returncode == 0, ok, (tag, result.stderr))

    def test_notes_name_the_tag_they_were_given(self):
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n",
                     "src/cdates.for": '      cdatev="2026120313"\n'})
        self.tag("v1.0.0-rc.2")
        self.tag("v1.0.0-rc.3")
        info, notes, _ = self.notes("--tag", "v1.0.0-rc.3")
        self.assertEqual(info["release"], "1.0.0-rc.3")
        self.assertIn("CI built TAXSIM 1.0.0-rc.3 from commit", notes)
        self.assertIn("Its executables hold build stamp cd2026120313.", notes)
        result = self.run_script("notes", "--tag", "v1.0.1")
        self.assertNotEqual(result.returncode, 0)

    def test_renamed_or_reused_fragments_fail(self):
        self.commit({"changelog.d/a.breaking.md": "Drop a.\n"})
        self.tag("v1.2.3")
        base = self.git("rev-parse", "HEAD").strip()
        # Renaming a released fragment would count it again as 2.0.0.
        self.git("mv", "changelog.d/a.breaking.md", "changelog.d/b.breaking.md")
        self.commit({})
        result = self.run_script("check", base)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("removes or renames changelog.d/a.breaking.md", result.stderr)
        # The notes still count it once, as released.
        self.assertIsNone(self.notes()[0]["next_version"])
        # Deleting it, then reusing its name, would lose the next bump.
        self.git("reset", "-q", "--hard", base)
        self.commit({}, remove=["changelog.d/a.breaking.md"])
        middle = self.git("rev-parse", "HEAD").strip()
        self.commit({"src/a.for": "fix\n", "changelog.d/a.breaking.md": "Fix a.\n"})
        result = self.run_script("check", middle)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("was in v1.2.3", result.stderr)

    def test_a_fragment_released_on_a_merged_branch_does_not_count(self):
        main = self.git("rev-parse", "HEAD").strip()
        self.git("checkout", "-q", "-b", "feature")
        self.commit({"src/a.for": "b\n", "changelog.d/a.breaking.md": "Drop a.\n"})
        self.tag("v1.0.0")
        self.commit({"src/a.for": "c\n",
                     "tests/expected/case.csv": HEADER + "1.,2024,0,90.00,0,0\n"})
        self.git("checkout", "-q", "main")
        self.git("merge", "-q", "--no-ff", "-m", "merge", "feature")
        result = self.run_script("check", main)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("needs a changelog fragment", result.stderr)
        self.commit({"changelog.d/b.fixed.md": "Fix a again.\n"})
        self.assertEqual(self.run_script("check", main).returncode, 0)
        self.assertEqual(self.notes()[0]["next_version"], "1.0.1")

    def test_nested_case_files_keep_their_paths(self):
        self.commit({"tests/expected/sub/case.csv": HEADER + "1.,2024,0,5.00,0,0\n"})
        self.tag("v2026.12.08")
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n",
                     "tests/expected/case.csv": HEADER + "1.,2024,0,90.00,0,0\n",
                     "tests/expected/sub/case.csv": HEADER + "1.,2024,0,6.00,0,0\n"})
        self.assertEqual(self.notes()[2][1:], ["case.csv,1.,,changed,fiitax,100.00,90.00",
                                               "sub/case.csv,1.,,changed,fiitax,5.00,6.00"])

    def test_a_patch_release_from_a_maintenance_branch_counts_as_released(self):
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n"})
        self.tag("v1.0.0")
        self.git("checkout", "-q", "-b", "maint")
        self.commit({"src/b.for": "b\n", "changelog.d/hotfix.fixed.md": "Fix b.\n"})
        self.tag("v1.0.1")
        self.git("checkout", "-q", "main")
        self.commit({"src/c.for": "c\n", "changelog.d/feature.added.md": "Add c.\n"})
        self.tag("v1.1.0")
        main = self.git("rev-parse", "HEAD").strip()
        self.git("merge", "-q", "--no-ff", "-m", "merge", "maint")
        # 1.0.1's fix is released, so it raises no version on main, and
        # merging it into main needs a fragment of its own.
        result = self.run_script("notes")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("are in another release", result.stderr)
        result = self.run_script("check", main)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("needs a changelog fragment", result.stderr)
        self.commit({"changelog.d/merge.fixed.md": "Bring in 1.0.1's fix of b.\n"})
        info, notes, _ = self.notes()
        self.assertEqual((info["last_release"], info["next_version"]), ("v1.1.0", "1.1.1"))
        self.assertNotIn("Fix b.", notes)
        self.commit({"changelog.d/hotfix.fixed.md": "Fix b, reworded.\n"})
        result = self.run_script("notes")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("changelog.d/hotfix.fixed.md was in v1.0.1", result.stderr)

    def test_two_releases_that_used_one_name_can_both_be_kept(self):
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n"})
        self.tag("v1.0.0")
        self.git("checkout", "-q", "-b", "maint")
        self.commit({"src/b.for": "b\n", "changelog.d/b.fixed.md": "Fix b.\n"})
        self.tag("v1.0.1")
        self.git("checkout", "-q", "main")
        self.commit({"src/c.for": "c\n", "changelog.d/b.fixed.md": "Fix c.\n",
                     "changelog.d/d.added.md": "Add d.\n"})
        self.tag("v1.1.0")
        main = self.git("rev-parse", "HEAD").strip()
        result = subprocess.run(["git", "-C", self.repo, "merge", "-q", "maint"],
                                capture_output=True, text=True)
        self.assertNotEqual(result.returncode, 0)
        # Keep main's text at the name and 1.0.1's at a new one.
        (self.repo / "changelog.d/b.fixed.md").write_text("Fix c.\n")
        self.commit({"changelog.d/b-1.0.1.fixed.md": "Fix b.\n"})
        result = self.run_script("notes")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("are in another release", result.stderr)
        self.assertNotEqual(self.run_script("check", main).returncode, 0)
        self.commit({"changelog.d/merge.fixed.md": "Bring in 1.0.1's fix of b.\n"})
        self.assertEqual(self.run_script("check", main).returncode, 0)
        info, notes, _ = self.notes()
        self.assertEqual(info["next_version"], "1.1.1")
        self.assertNotIn("Fix b.", notes)
        # Dropping 1.0.1's text still fails.
        self.commit({}, remove=["changelog.d/b-1.0.1.fixed.md"])
        result = self.run_script("notes")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("changelog.d/b.fixed.md was in v1.0.1", result.stderr)

    def test_a_change_without_a_fragment_gets_notes_then_fails_check(self):
        # In CI's order: notes, then check against the base.
        self.commit({"changelog.d/a.added.md": "Add a.\n"})
        self.tag("v1.0.0")
        base = self.git("rev-parse", "HEAD").strip()
        self.commit({"src/a.for": "changed\n"})
        self.assertIsNone(self.notes()[0]["next_version"])
        result = self.run_script("check", base)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("needs a changelog fragment", result.stderr)

    def test_a_merge_that_releases_the_only_fragment_needs_a_new_one(self):
        self.commit({"changelog.d/a.added.md": "Add a.\n"})
        self.tag("v1.0.0")
        fixed = HEADER + "1.,2024,0,90.00,0,0\n"
        self.git("checkout", "-q", "-b", "maint")
        self.commit({"tests/expected/case.csv": fixed,
                     "changelog.d/b.fixed.md": "Fix b.\n"})
        self.tag("v1.0.1")
        self.git("checkout", "-q", "main")
        self.commit({"src/c.for": "c\n", "changelog.d/c.added.md": "Add c.\n"})
        self.tag("v1.1.0")
        # The same fix copied onto main, then the branch merged.
        self.commit({"tests/expected/case.csv": fixed,
                     "changelog.d/b.fixed.md": "Fix b.\n"})
        self.assertEqual(self.notes()[0]["next_version"], "1.1.1")
        self.git("merge", "-q", "--no-edit", "maint")
        result = self.run_script("notes")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("are in another release", result.stderr)
        self.commit({"changelog.d/maint.fixed.md": "Bring in 1.0.1's fix of b.\n"})
        self.assertEqual(self.notes()[0]["next_version"], "1.1.1")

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

    def test_case_files_are_checked_with_nothing_to_compare(self):
        # No date tag, so the notes compare with nothing.
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n",
                     "tests/expected/ragged.csv": HEADER + "1.,2024,0\n"})
        result = self.run_script("notes", "--tag", "v1.0.0")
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
        self.assertEqual(info["next_version"], "1.0.0")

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
        (self.repo / "changelog.d/a.fixed.md").write_bytes(b"Fix \xff.\n")
        self.commit({f"tests/expected/{name}": HEADER + "1.,2024,0,2.00,0,0\n"
                     for name in names})
        _, notes, moved = self.notes()
        self.assertIn("- Fix \\xff.", notes)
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
        self.tag("v1.0.0-rc.1")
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
