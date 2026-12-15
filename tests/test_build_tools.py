"""Exercise tools/build.sh and tools/check_build.sh without a compiler."""

import os
from pathlib import Path
import re
import shutil
import signal
import subprocess
import tempfile
import time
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

    def fixture(self, stamps, status=0, release="none", commit="abc",
                number=STAMP[2:]):
        """An executable that answers the probe; its bytes hold stamps."""
        path = self.dir / "taxsim"
        path.write_bytes(
            b"#!/bin/sh\n"
            + f"echo ' TAXSIM: Version of  {number}'\n"
              f"echo ' TAXSIM: Release: {release}'\n"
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
        # The printed number must be the stamp's, too.
        result = self.check(self.fixture(stamps, number="2025010100"))
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("does not print \" TAXSIM: Version of", result.stderr)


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

    def build(self, tree=None, release=None, env=None, fc="true"):
        env = dict({key: value for key, value in os.environ.items()
                    if not key.startswith("GIT_") and key != "TAXSIM_RELEASE"},
                   **(env or {}))
        env["FC"] = fc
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

    def test_a_windows_checkout_of_a_clean_commit_is_clean(self):
        self.git("init", "-q")
        self.git("config", "core.autocrlf", "false")
        self.git("add", "-A")
        self.git("commit", "-q", "-m", "tree")
        head = self.git("rev-parse", "HEAD")
        self.git("config", "core.autocrlf", "true")
        (self.tree / "src/bldver.for").unlink()
        self.git("checkout", "--", "src/bldver.for")
        self.assertIn(b"\r\n", (self.tree / "src/bldver.for").read_bytes())
        result, _ = self.build(release="1.0.0")
        self.assertIn(f"(release 1.0.0, commit {head})", result.stdout)
        # A change beyond line endings still marks it.
        path = self.tree / "src/bldver.for"
        path.write_bytes(path.read_bytes() + b"c more\r\n")
        result, _ = self.build(release="1.0.0")
        self.assertIn(f"(release none, commit {head}-dirty)", result.stdout)

    def test_a_git_filter_hides_no_change(self):
        (self.tree / "src/x.for").write_text("      print *, '$Id$'\n")
        self.git("init", "-q")
        self.git("add", "-A")
        self.git("commit", "-q", "-m", "tree")
        head = self.git("rev-parse", "HEAD")
        # An untracked ident attribute makes git hash the altered file as
        # HEAD's copy.
        (self.tree / ".gitattributes").write_text("src/x.for ident\n")
        (self.tree / "src/x.for").write_text("      print *, '$Id: altered $'\n")
        result, _ = self.build(release="1.0.0")
        self.assertIn(f"(release none, commit {head}-dirty)", result.stdout)

    def test_a_clean_filter_hides_no_change(self):
        (self.tree / "src/x.for").write_text("      x = 1\n")
        self.git("init", "-q")
        self.git("add", "-A")
        self.git("commit", "-q", "-m", "tree")
        head = self.git("rev-parse", "HEAD")
        # A filter, whatever its name, that cleans the edit back to HEAD's text.
        self.git("config", "filter.unset.clean", "sed 's/x = 2/x = 1/'")
        (self.tree / ".git/info/attributes").write_text("src/x.for filter=unset\n")
        (self.tree / "src/x.for").write_text("      x = 2\n")
        self.assertEqual(self.git("hash-object", "src/x.for"),
                         self.git("rev-parse", "HEAD:src/x.for"))
        result, source = self.build(release="1.0.0")
        self.assertIn(b"x = 2", source)
        self.assertIn(f"(release none, commit {head}-dirty)", result.stdout)

    def test_a_replacement_tree_hides_no_change(self):
        (self.tree / "src/x.for").write_text("      x = 1\n")
        self.git("init", "-q")
        self.git("add", "-A")
        self.git("commit", "-q", "-m", "tree")
        head = self.git("rev-parse", "HEAD")
        # A replacement for HEAD's tree that holds the altered file.
        (self.tree / "src/x.for").write_text("      x = 2\n")
        self.git("add", "src/x.for")
        self.git("replace", self.git("rev-parse", "HEAD^{tree}"),
                 self.git("write-tree"))
        result, _ = self.build(release="1.0.0")
        self.assertIn(f"(release none, commit {head}-dirty)", result.stdout)

    def test_a_source_restored_after_joining_marks_the_commit(self):
        (self.tree / "src/x.for").write_text("      x = 1\n")
        self.git("init", "-q")
        self.git("add", "-A")
        self.git("commit", "-q", "-m", "tree")
        head = self.git("rev-parse", "HEAD")
        (self.tree / "src/x.for").write_text("      x = 2\n")
        # A git that, on its first call, restores the source, as an editor
        # might between the build joining the sources and labelling them.
        shim = self.tree.parent / f"{self.tree.name}-bin"
        shim.mkdir()
        self.addCleanup(shutil.rmtree, shim)
        (shim / "git").write_text(
            "#!/bin/sh\n"
            f'if [ -f "{shim}/restore" ]; then\n'
            f'  rm "{shim}/restore"\n'
            f"  printf '      x = 1\\n' > \"{self.tree}/src/x.for\"\n"
            "fi\n"
            f'exec "{shutil.which("git")}" "$@"\n')
        (shim / "git").chmod(0o755)
        (shim / "restore").write_text("")
        result, source = self.build(
            release="1.0.0", env={"PATH": f"{shim}{os.pathsep}{os.environ['PATH']}"})
        self.assertFalse((shim / "restore").exists())
        self.assertIn(b"x = 2", source)
        self.assertIn(f"(release none, commit {head}-dirty)", result.stdout)

    def test_one_build_runs_at_a_time(self):
        # A checkout whose path holds a space.
        self.tree = self.tree / "a checkout"
        self.copy(self.tree)
        (self.tree / "src/x.for").write_text("      x = 1\n")
        self.git("init", "-q")
        self.git("add", "-A")
        self.git("commit", "-q", "-m", "tree")
        head = self.git("rev-parse", "HEAD")
        # A compiler that starts a second build in this checkout, as someone
        # might while the first compiles, and records how it ended.
        second = self.tree.parent / "second"
        bin = self.tree.parent / "bin"
        bin.mkdir()
        (bin / "stub-fc").write_text(
            "#!/bin/sh\n"
            f'FC=true sh "{self.tree}/tools/build.sh" build/second 2> "{second}.err"\n'
            f'echo $? > "{second}.rc"\n'
            f'[ -d "{self.tree}/build/taxsim.lock" ] && echo held > "{second}.lock"\n'
            "exit 0\n")
        (bin / "stub-fc").chmod(0o755)
        env = {"PATH": f"{bin}{os.pathsep}{os.environ['PATH']}"}
        result, source = self.build(release="1.0.0", env=env, fc="stub-fc")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn(f"(release 1.0.0, commit {head})", result.stdout)
        self.assertIn(f"      cmt='{head}'\n".encode(), source)
        self.assertIn(b"      x = 1\n", source)
        # The second build failed on the lock and left it to the first.
        self.assertEqual(Path(f"{second}.rc").read_text(), "1\n")
        self.assertIn("Another tools/build.sh holds build/taxsim.lock",
                      Path(f"{second}.err").read_text())
        self.assertEqual(Path(f"{second}.lock").read_text(), "held\n")
        # The first released it, whether it succeeds or fails.
        self.assertEqual(sorted(path.name for path in (self.tree / "build").iterdir()),
                         ["taxsim.f"])
        (self.tree / "src/bldver.for").write_text("c no version lines\n")
        result, _ = self.build()
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("needs exactly one line", result.stderr)
        self.assertEqual(sorted(path.name for path in (self.tree / "build").iterdir()),
                         ["taxsim.f"])

    def test_the_compiler_and_output_go_through_as_given(self):
        self.git("init", "-q")
        self.git("add", "-A")
        self.git("commit", "-q", "-m", "tree")
        args = self.tree.parent / f"{self.tree.name}-args"
        self.addCleanup(lambda: args.unlink(missing_ok=True))
        # A compiler named by a path relative to the checkout.
        (self.tree / "stub-fc").write_text(f'#!/bin/sh\nprintf \'%s\\n\' "$@" > "{args}"\n')
        (self.tree / "stub-fc").chmod(0o755)
        for out in ("build/taxsim", "D:/a/x.exe"):
            with self.subTest(out=out):
                result = subprocess.run(
                    ["sh", self.tree / "tools/build.sh", out],
                    env={**{key: value for key, value in os.environ.items()
                            if not key.startswith("GIT_")}, "FC": "./stub-fc"},
                    capture_output=True, text=True)
                self.assertEqual(result.returncode, 0, result.stderr)
                passed = args.read_text().splitlines()
                self.assertEqual(passed[-3:], ["build/taxsim.f", "-o", out])

    def test_an_interrupted_build_releases_the_lock(self):
        self.git("init", "-q")
        self.git("add", "-A")
        self.git("commit", "-q", "-m", "tree")
        bin = self.tree.parent / f"{self.tree.name}-bin"
        bin.mkdir()
        self.addCleanup(shutil.rmtree, bin)
        started = bin / "started"
        (bin / "stub-fc").write_text(
            f'#!/bin/sh\n: > "{started}"\nexec sleep 30\n')
        (bin / "stub-fc").chmod(0o755)
        shells = [shell for shell in ("sh", "dash", "bash") if shutil.which(shell)]
        for shell in shells:
            for sig in (signal.SIGINT, signal.SIGTERM, signal.SIGHUP):
                with self.subTest(shell=shell, signal=sig.name):
                    started.unlink(missing_ok=True)
                    env = {key: value for key, value in os.environ.items()
                           if not key.startswith("GIT_")}
                    env.update(FC="stub-fc", PATH=f"{bin}{os.pathsep}{env['PATH']}")
                    build = subprocess.Popen(
                        [shell, self.tree / "tools/build.sh"], env=env,
                        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                        start_new_session=True)
                    for _ in range(200):
                        if started.exists():
                            break
                        time.sleep(0.05)
                    self.assertTrue(started.exists())
                    os.killpg(build.pid, sig)
                    self.assertEqual(build.wait(timeout=30), 128 + sig)
                    self.assertEqual(
                        sorted(path.name for path in (self.tree / "build").iterdir()),
                        ["taxsim.f"])

    def test_a_deleted_source_or_changed_script_marks_the_commit(self):
        (self.tree / "src/extra.for").write_text("c extra\n")
        self.git("init", "-q")
        self.git("add", "-A")
        self.git("commit", "-q", "-m", "tree")
        head = self.git("rev-parse", "HEAD")
        dirty = f"(release none, commit {head}-dirty)"
        (self.tree / "src/extra.for").unlink()
        result, _ = self.build(release="1.0.0")
        self.assertIn(dirty, result.stdout)
        self.git("checkout", "--", "src/extra.for")
        script = self.tree / "tools/build.sh"
        script.write_text(script.read_text() + "# changed\n")
        result, _ = self.build(release="1.0.0")
        self.assertIn(dirty, result.stdout)

    def test_a_source_link_marks_the_commit(self):
        (self.tree / "outside.txt").write_text("      x = 3\n")
        (self.tree / "src/y.for").symlink_to("../outside.txt")
        self.git("init", "-q")
        self.git("add", "-A")
        self.git("commit", "-q", "-m", "tree")
        head = self.git("rev-parse", "HEAD")
        dirty = f"(release none, commit {head}-dirty)"
        # As committed, deleted, or a file holding the link's own text.
        result, _ = self.build(release="1.0.0")
        self.assertIn(dirty, result.stdout)
        (self.tree / "src/y.for").unlink()
        result, source = self.build(release="1.0.0")
        self.assertNotIn(b"x = 3", source)
        self.assertIn(dirty, result.stdout)
        (self.tree / "src/y.for").write_text("../outside.txt")
        result, _ = self.build(release="1.0.0")
        self.assertIn(dirty, result.stdout)

    def test_a_line_break_in_a_source_name_marks_the_commit(self):
        # cat joins it, but the check can't name it, so it counts as a change,
        # and so does deleting it.
        (self.tree / "src/n\nq.for").write_text("c odd name\n")
        self.git("init", "-q")
        self.git("add", "-A")
        self.git("commit", "-q", "-m", "tree")
        head = self.git("rev-parse", "HEAD")
        result, _ = self.build(release="1.0.0")
        self.assertIn(f"(release none, commit {head}-dirty)", result.stdout)
        (self.tree / "src/n\nq.for").unlink()
        result, _ = self.build(release="1.0.0")
        self.assertIn(f"(release none, commit {head}-dirty)", result.stdout)

    def test_a_source_file_the_build_skips_leaves_it_clean(self):
        # cat src/*.for skips names that start with a dot; others may hold one.
        (self.tree / "src/.extra.for").write_text("c not built\n")
        (self.tree / "src/a.b.for").write_text("c two dots\n")
        self.git("init", "-q")
        self.git("add", "-A")
        self.git("commit", "-q", "-m", "tree")
        head = self.git("rev-parse", "HEAD")
        result, _ = self.build(release="1.0.0")
        self.assertIn(f"(release 1.0.0, commit {head})", result.stdout)

    def test_release_must_fit_the_source_line(self):
        self.assertEqual(self.build(release="1.0.0-rc." + "1" * 23)[0].returncode, 0)
        self.assertNotEqual(self.build(release="1.0.0-rc." + "1" * 24)[0].returncode, 0)
        self.assertNotEqual(self.build(release="1.0'x")[0].returncode, 0)


class TagCheckTest(unittest.TestCase):
    """tools/tag_names_commit.sh, with a gh that answers from fixtures."""

    def setUp(self):
        scratch = tempfile.TemporaryDirectory()
        self.addCleanup(scratch.cleanup)
        self.bin = Path(scratch.name)
        gh = self.bin / "gh"
        # gh api PATH --jq EXPR prints the fixture for PATH, as the jq
        # expression would, or fails as a 404 does.
        gh.write_text('#!/bin/sh\nfile="$FIXTURES/$(printf %s "$2" | tr / _)"\n'
                      '[ -f "$file" ] || { echo "HTTP 404" >&2; exit 1; }\n'
                      'cat "$file"\n')
        gh.chmod(0o755)

    def check(self, answers, tag="v1.0.0", commit="c" * 40):
        for path, answer in answers.items():
            (self.bin / path.replace("/", "_")).write_text(answer + "\n")
        env = dict(os.environ, PATH=f"{self.bin}{os.pathsep}{os.environ['PATH']}",
                   FIXTURES=str(self.bin), GITHUB_REPOSITORY="o/r")
        return subprocess.run(["sh", ROOT / "tools/tag_names_commit.sh", tag, commit],
                              env=env, capture_output=True, text=True)

    def test_a_tag_naming_the_commit_passes(self):
        ref = "repos/o/r/git/ref/tags/v1.0.0"
        self.assertEqual(self.check({ref: "commit " + "c" * 40}).returncode, 0)
        # Through an annotated tag, and a tag of a tag.
        result = self.check({ref: "tag t1", "repos/o/r/git/tags/t1": "tag t2",
                             "repos/o/r/git/tags/t2": "commit " + "c" * 40})
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_a_moved_missing_or_odd_tag_fails(self):
        ref = "repos/o/r/git/ref/tags/v1.0.0"
        for answers in ({ref: "commit " + "d" * 40}, {}, {ref: "tag t1"},
                        {ref: "blob " + "c" * 40}):
            result = self.check(answers)
            self.assertNotEqual(result.returncode, 0, answers)
            for path in list(self.bin.glob("repos_*")):
                path.unlink()
        self.assertIn("v1.0.0 now names blob", result.stderr)
        # A tag of itself stops.
        result = self.check({ref: "tag t1", "repos/o/r/git/tags/t1": "tag t1"})
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("more than ten annotated tags", result.stderr)


class LatestTest(unittest.TestCase):
    """tools/is_latest.sh, with the same fixture gh."""

    setUp = TagCheckTest.setUp
    REFS = "repos/o/r/git/matching-refs/tags/v"

    def latest(self, tag, refs):
        if refs is not None:
            (self.bin / self.REFS.replace("/", "_")).write_text(
                "".join(f"refs/tags/{name}\n" for name in refs))
        env = dict(os.environ, PATH=f"{self.bin}{os.pathsep}{os.environ['PATH']}",
                   FIXTURES=str(self.bin), GITHUB_REPOSITORY="o/r")
        return subprocess.run(["sh", ROOT / "tools/is_latest.sh", tag], env=env,
                              capture_output=True, text=True)

    def test_only_the_highest_stable_tag_is_latest(self):
        refs = ["v2026.12.08", "v2026.12.20", "v1.0.9", "v1.0.10", "v1.0.11-rc.1",
                "v1/rc", "v01.2.0", "v1.0.2"]
        for tag, want in (("v1.0.10", "true"), ("v1.0.9", "false"),
                          ("v1.0.2", "false"), ("v1.0.11-rc.1", "false"),
                          ("v2026.12.20", "false"), ("v1.0.11", "true"),
                          ("v1.1.0", "true")):
            result = self.latest(tag, refs)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual(result.stdout, want + "\n", tag)
        # With no other stable tag, the first release is Latest.
        self.assertEqual(self.latest("v1.0.0", ["v2026.12.08"]).stdout, "true\n")
        # A pre-release is never Latest, even with no stable tag yet.
        self.assertEqual(self.latest("v1.0.0-rc.1", ["v2026.12.08"]).stdout, "false\n")

    def test_a_failed_read_fails(self):
        result = self.latest("v1.0.0", None)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("HTTP 404", result.stderr)


if __name__ == "__main__":
    unittest.main()
