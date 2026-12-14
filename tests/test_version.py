"""Exercise tools/version.py on small git repositories."""

import json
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

    def git(self, *args):
        return subprocess.run(["git", "-C", self.repo, *args], check=True,
                              capture_output=True, text=True).stdout

    def commit(self, files, remove=()):
        for name, text in files.items():
            path = self.repo / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text)
        for name in remove:
            self.git("rm", "-q", name)
        self.git("add", "-A")
        self.git("commit", "-q", "-m", "change", "--allow-empty")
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

    def notes(self):
        out = self.repo / "build/version"
        result = self.run_script("notes", "--out", str(out))
        self.assertEqual(result.returncode, 0, result.stderr)
        info = json.loads((out / "version.json").read_text())
        return info, (out / "release-notes.md").read_text(), \
            (out / "moved-rows.csv").read_text().splitlines()

    def test_first_version_is_1_0_0(self):
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n"})
        info, notes, _ = self.notes()
        self.assertEqual(info["next_version"], "1.0.0")
        self.assertIsNone(info["last_release"])
        self.assertIn("would make it version 1.0.0", notes)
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
        self.assertIn("No changelog fragments since v1.0.0", notes)
        # A fragment edited after its release doesn't count again.
        self.commit({"changelog.d/a.fixed.md": "Fix a, reworded.\n"})
        self.assertIsNone(self.notes()[0]["next_version"])

    def test_date_pre_release_and_head_tags_are_not_the_last_release(self):
        self.tag("v2026.12.08")
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n"})
        self.tag("v2026.12.10", annotated=False)
        self.tag("v1.0.0-rc.1")
        info, _, _ = self.notes()
        self.assertIsNone(info["last_release"])
        self.assertEqual(info["next_version"], "1.0.0")
        self.tag("v1.0.0")
        info, notes, _ = self.notes()
        # The tag on HEAD is the release this commit makes, not the last one.
        self.assertIsNone(info["last_release"])
        self.assertIn("TAXSIM 1.0.0, built from commit", notes)

    def test_moved_rows_compare_with_the_last_release(self):
        self.tag("v2026.12.08")
        self.commit({"changelog.d/a.fixed.md": "Fix a.\n",
                     "tests/expected/case.csv":
                         HEADER + "1.,2024,0,100.0,0,0\n2.,2024,0,5.00,0,0\n"})
        info, notes, moved = self.notes()
        self.assertEqual(info["compared_with"], "v2026.12.08")
        # 100.00 and 100.0 are the same number.
        self.assertEqual(moved[1:], ["case.csv,2.,added,,,"])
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
        self.assertEqual(moved[1:], ["case.csv,1.,changed,fiitax,100.0,90.00",
                                     "case.csv,2.,removed,,,",
                                     "new.csv,7.,added,,,"])
        self.assertIn("Since v1.0.0: 1 row changed, 1 added and 1 removed, in 2 case files.", notes)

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
        for tag, ok in (("v1.0.0", True), ("v1.0.0-rc.1", True),
                        ("v1.0.1", False), ("v2026.12.08", False),
                        ("1.0.0", False), ("v01.0.0", False)):
            result = self.run_script("check-tag", tag)
            self.assertEqual(result.returncode == 0, ok, (tag, result.stderr))


if __name__ == "__main__":
    unittest.main()
