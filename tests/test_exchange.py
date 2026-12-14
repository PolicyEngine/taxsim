"""Run the documented source exchange commands in a local repository."""

import os
import re
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GUIDE = (ROOT / "doc/GITHUB.md").read_text().split("## Working in one taxsim.f")[1]
EXPORT, CHECK, REPLACE = re.findall(r"```bash\n(.*?)```", GUIDE, re.S)


class ExchangeTest(unittest.TestCase):
    def setUp(self):
        scratch = tempfile.TemporaryDirectory()
        self.addCleanup(scratch.cleanup)
        self.repo = Path(scratch.name)
        # Keep Git operations local even if run from a hook or a linked worktree.
        self.env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
        self.env.update(GIT_CONFIG_GLOBAL=os.devnull, GIT_ALLOW_PROTOCOL="file")
        self.git("init", "-q", "-b", "main")
        self.git("config", "user.name", "Test")
        self.git("config", "user.email", "test@example.org")
        self.git("remote", "add", "origin", ".")
        self.source = self.repo / "src/a.for"
        self.source.parent.mkdir()
        self.source.write_bytes(b"      subroutine a\n      end\n")
        script = self.repo / "tools/split.py"
        script.parent.mkdir()
        # Older versions ignored the destination and wrote directly to src/.
        script.write_text("open('src/a.for', 'w').write('overwritten')\n")
        self.git("add", "src", "tools")
        self.git("commit", "-qm", "old splitter")
        self.git("tag", "old")
        shutil.copyfile(ROOT / "tools/split.py", script)
        script.with_name("units.tsv").write_text("a\ta.for\n")
        self.source.write_bytes(b"c newer edit\n" + self.source.read_bytes())
        self.git("add", "src", "tools")
        self.git("commit", "-qm", "current splitter")

    def git(self, *args):
        subprocess.run(["git", *args], cwd=self.repo, env=self.env, check=True)

    def shell(self, commands):
        return subprocess.run(["bash", "-c", commands], cwd=self.repo,
                              env=self.env, text=True, capture_output=True)

    def test_export_failure(self):
        for revision in ("no-such-tag", "main"):
            with self.subTest(revision=revision):
                if revision == "main":
                    self.git("remote", "set-url", "origin", "./nonexistent")
                result = self.shell(EXPORT.replace("origin/main", revision))
                self.assertNotEqual(result.returncode, 0)
                self.assertFalse(result.stdout.strip())
                self.assertFalse(list(self.repo.glob("build/*/taxsim.f")))

    def test_older_export(self):
        current = self.source.read_bytes()
        export = self.shell(EXPORT.replace("origin/main", "old"))
        self.assertEqual(export.returncode, 0, export.stderr)
        self.env["work"] = export.stdout.strip()
        work = self.repo / self.env["work"]
        returned = b"c returned edit\n" + (work / "taxsim.f").read_bytes()
        (work / "returned.f").write_bytes(returned)
        check = self.shell(CHECK)
        self.assertEqual(self.source.read_bytes(), current)
        self.assertEqual(check.returncode, 0, check.stderr)
        self.assertEqual((work / "candidate/a.for").read_bytes(), returned)
        # A clean tree can still have newer changes than the export.
        replace = self.shell(REPLACE)
        self.assertNotEqual(replace.returncode, 0)
        self.assertEqual(self.source.read_bytes(), current)
        self.assertFalse((work / "before").exists())

    def test_current_export(self):
        current = self.source.read_bytes()
        export = self.shell(EXPORT)
        self.assertEqual(export.returncode, 0, export.stderr)
        self.env["work"] = export.stdout.strip()
        work = self.repo / self.env["work"]
        self.assertEqual((work / "taxsim.f").read_bytes(), current)
        returned = b"c edited\n" + current
        (work / "returned.f").write_bytes(returned)
        check = self.shell(CHECK)
        self.assertEqual(check.returncode, 0, check.stderr)
        self.assertEqual(self.source.read_bytes(), current)
        replace = self.shell(REPLACE)
        self.assertEqual(replace.returncode, 0, replace.stderr)
        self.assertEqual(self.source.read_bytes(), returned)
        self.assertEqual((work / "before/a.for").read_bytes(), current)

    def test_readme_split(self):
        command = re.search(r"`(python3 tools/split.py [^`]+)`", (ROOT / "README.md").read_text())
        self.env["work"] = "build/exchange.test"
        work = self.repo / self.env["work"]
        work.mkdir(parents=True)
        shutil.copyfile(self.source, work / "returned.f")
        result = self.shell(command[1])
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual((work / "candidate/a.for").read_bytes(), self.source.read_bytes())


if __name__ == "__main__":
    unittest.main()
