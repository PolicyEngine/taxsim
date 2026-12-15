"""Exercise tools/build.sh and tools/check_build.sh without a compiler."""

import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
CHECK = ROOT / "tools/check_build.sh"
# policyengine_taxsim/core/taxsim_binaries.py at
# 44b57dbc7aeadede824774a6a2b0a0450557d455
EMBEDDED_STAMP = re.compile(rb'"(cdate-[0-9A-Za-z]+|cd\d{10})(?="|\x00)')
STAMP = "cd" + re.search(r'^ +cdatev="([0-9]{10})"',
                         (ROOT / "src/cdates.for").read_text(), re.M).group(1)
# A different valid stamp, whatever the current one ends in.
OTHER = STAMP[:-1] + ("8" if STAMP[-1] == "9" else "9")


def emulator_stamp(data):
    """The stamp policyengine-taxsim reads, or None."""
    stamps = {m.group(1).decode() for m in EMBEDDED_STAMP.finditer(data)}
    return stamps.pop().removeprefix("cdate-") if len(stamps) == 1 else None


class CheckBuildTest(unittest.TestCase):
    def setUp(self):
        scratch = tempfile.TemporaryDirectory()
        self.addCleanup(scratch.cleanup)
        self.dir = Path(scratch.name)

    def fixture(self, stamps, status=0, release="none", commit="abc"):
        """An executable that answers the probe; its bytes hold stamps."""
        path = self.dir / "taxsim"
        path.write_bytes(
            b"#!/bin/sh\n"
            + f"echo ' TAXSIM: Release: {release}'\n"
              f"echo ' TAXSIM: Commit: {commit}'\nexit {status}\n".encode()
            + stamps)
        path.chmod(0o755)
        return path

    def check(self, path):
        return subprocess.run(["sh", CHECK, path, "none", "abc"],
                              capture_output=True, text=True)

    def test_stamps_read_as_the_emulator_reads_them(self):
        quoted = f'"{STAMP}"'.encode()
        cases = (
            (quoted, True),
            (f'"{STAMP}\0'.encode(), True),
            (f'"{STAMP}X'.encode(), False),
            (quoted + b'\n"cd0000000000X', True),
            (quoted + b' ' + quoted, True),
            (quoted + f'"{OTHER}"'.encode(), False),
            (f'"cdate-{STAMP}"'.encode(), True),
            (f'"{STAMP}"cd1111111111"'.encode(), False),
            (b'"cd1111111111"', False),
            (f'"{STAMP}\n'.encode(), False),
            (b"", False),
            # A stamp the file ends inside, with no quote or NUL after it.
            (quoted + b'"cdate-abc', True),
        )
        for stamps, ok in cases:
            path = self.fixture(stamps)
            self.assertEqual(emulator_stamp(path.read_bytes()) == STAMP, ok, stamps)
            result = self.check(path)
            self.assertEqual(result.returncode == 0, ok, (stamps, result.stderr))

    def test_probe_must_succeed_and_print_release_and_commit(self):
        stamps = f'"{STAMP}"'.encode()
        self.assertEqual(self.check(self.fixture(stamps)).returncode, 0)
        result = self.check(self.fixture(stamps, status=25))
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("the version probe failed", result.stderr)
        self.assertNotEqual(self.check(self.fixture(stamps, release="1.0.0")).returncode, 0)
        self.assertNotEqual(self.check(self.fixture(stamps, commit="abd")).returncode, 0)


class BuildScriptTest(unittest.TestCase):
    """tools/build.sh with FC=true, so nothing compiles."""

    def setUp(self):
        scratch = tempfile.TemporaryDirectory()
        self.addCleanup(scratch.cleanup)
        self.tree = Path(scratch.name)
        self.copy(self.tree)

    @staticmethod
    def copy(tree):
        (tree / "tools").mkdir(parents=True)
        (tree / "src").mkdir()
        shutil.copy(ROOT / "tools/build.sh", tree / "tools/build.sh")
        shutil.copy(ROOT / "src/bldver.for", tree / "src/bldver.for")

    def git(self, *args):
        return subprocess.run(
            ["git", "-C", self.tree, "-c", "user.name=Test",
             "-c", "user.email=test@example.com", "-c", "commit.gpgSign=false",
             *args], check=True, capture_output=True, text=True).stdout.strip()

    def build(self, tree=None, release=None, env=None):
        env = dict({key: value for key, value in os.environ.items()
                    if not key.startswith("GIT_") and key != "TAXSIM_RELEASE"},
                   **(env or {}))
        env["FC"] = "true"
        if release is not None:
            env["TAXSIM_RELEASE"] = release
        tree = tree or self.tree
        result = subprocess.run(["sh", tree / "tools/build.sh"], env=env,
                                capture_output=True, text=True)
        source = tree / "build/taxsim.f"
        return result, source.read_bytes() if source.exists() else b""

    def test_a_checkout_names_its_commit(self):
        self.git("init", "-q")
        self.git("add", "-A")
        self.git("commit", "-q", "-m", "tree")
        head = self.git("rev-parse", "HEAD")
        result, source = self.build(release="1.0.0")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn(f"(release 1.0.0, commit {head})", result.stdout)
        self.assertIn(f"      cmt='{head}'\n".encode(), source)
        self.assertIn(b"      ver='1.0.0'\n", source)
        # Local changes to src/ mark the commit and drop the release.
        (self.tree / "src/extra.for").write_text("c extra\n")
        result, _ = self.build(release="1.0.0")
        self.assertIn(f"(release none, commit {head}-dirty)", result.stdout)

    def test_a_copy_inside_another_checkout_names_no_commit(self):
        self.git("init", "-q")
        self.git("add", "-A")
        self.git("commit", "-q", "-m", "tree")
        inner = self.tree / "build/export"
        self.copy(inner)
        result, _ = self.build(tree=inner)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("(release none, commit unknown)", result.stdout)

    def test_untracked_and_ignored_source_marks_the_commit(self):
        self.git("init", "-q")
        self.git("add", "-A")
        self.git("commit", "-q", "-m", "tree")
        head = self.git("rev-parse", "HEAD")
        # Git settings that hide untracked or ignored files don't hide them
        # from the build, which joins every src/*.for.
        self.git("config", "status.showUntrackedFiles", "no")
        (self.tree / ".git/info/exclude").write_text("src/local.for\n")
        (self.tree / "src/local.for").write_text("c local\n")
        result, source = self.build(release="1.0.0")
        self.assertIn(f"(release none, commit {head}-dirty)", result.stdout)
        self.assertIn(b"c local", source)

    def test_a_sha256_checkout_names_no_commit(self):
        # Its 64-digit commits don't fit the fixed-form line.
        self.git("init", "-q", "--object-format=sha256")
        self.git("add", "-A")
        self.git("commit", "-q", "-m", "tree")
        result, source = self.build(release="1.0.0")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("(release 1.0.0, commit unknown)", result.stdout)
        self.assertIn(b"      cmt='unknown'\n", source)
        # Local changes still drop the release.
        (self.tree / "src/local.for").write_text("c local\n")
        result, _ = self.build(release="1.0.0")
        self.assertIn("(release none, commit unknown)", result.stdout)

    def test_git_settings_and_environment_hide_no_change(self):
        (self.tree / "src/extra.for").write_text("c extra\n")
        self.git("init", "-q")
        self.git("add", "-A")
        self.git("commit", "-q", "-m", "tree")
        head = self.git("rev-parse", "HEAD")
        (self.tree / "src/extra.for").write_text("c changed\n")
        # Another checkout named in the environment doesn't stand in for this one.
        other = self.tree / "build/other"
        self.copy(other)
        subprocess.run(["git", "-C", other, "init", "-q"], check=True)
        subprocess.run(["git", "-C", other, "add", "-A"], check=True)
        subprocess.run(["git", "-C", other, "-c", "user.name=Test",
                        "-c", "user.email=test@example.com", "-c",
                        "commit.gpgSign=false", "commit", "-q", "-m", "other"],
                       check=True)
        for env in ({"GIT_DIR": str(other / ".git"), "GIT_WORK_TREE": str(other)},
                    {"GIT_LITERAL_PATHSPECS": "1"}):
            result, _ = self.build(release="1.0.0", env=env)
            self.assertIn(f"(release none, commit {head}-dirty)", result.stdout, env)
        # Nor does a file marked assume-unchanged.
        self.git("update-index", "--assume-unchanged", "src/extra.for")
        result, _ = self.build(release="1.0.0")
        self.assertIn(f"(release none, commit {head}-dirty)", result.stdout)

    def test_a_link_whose_target_changed_marks_the_commit(self):
        (self.tree / "outside.txt").write_text("c outside\n")
        (self.tree / "src/link.for").symlink_to("../outside.txt")
        self.git("init", "-q")
        self.git("add", "-A")
        self.git("commit", "-q", "-m", "tree")
        head = self.git("rev-parse", "HEAD")
        (self.tree / "outside.txt").write_text("c moved\n")
        result, source = self.build(release="1.0.0")
        self.assertIn(b"c moved", source)
        self.assertIn(f"(release none, commit {head}-dirty)", result.stdout)

    def test_crlf_source_keeps_its_line_endings(self):
        path = self.tree / "src/bldver.for"
        path.write_bytes(path.read_bytes().replace(b"\n", b"\r\n"))
        self.git("init", "-q")
        self.git("config", "core.autocrlf", "false")
        self.git("add", "-A")
        self.git("commit", "-q", "-m", "tree")
        head = self.git("rev-parse", "HEAD")
        result, source = self.build(release="1.0.0")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn(b"      ver='1.0.0'\r\n", source)
        self.assertIn(f"      cmt='{head}'\r\n".encode(), source)

    def test_release_must_fit_the_source_line(self):
        self.assertEqual(self.build(release="1.0.0-rc." + "1" * 23)[0].returncode, 0)
        self.assertNotEqual(self.build(release="1.0.0-rc." + "1" * 24)[0].returncode, 0)
        self.assertNotEqual(self.build(release="1.0'x")[0].returncode, 0)


if __name__ == "__main__":
    unittest.main()
