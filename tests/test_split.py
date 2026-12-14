"""Check the source round trip and the splitter's import safeguards."""

import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

# Keep a clean checkout clean when this file is run as a script.
sys.path.insert(0, str(ROOT / "tools"))
previous = sys.dont_write_bytecode
sys.dont_write_bytecode = True
try:
    from split import is_comment_or_blank, read_map, unit_headers
finally:
    sys.dont_write_bytecode = previous
    sys.path.pop(0)


class SplitTest(unittest.TestCase):
    def setUp(self):
        scratch = tempfile.TemporaryDirectory()
        self.addCleanup(scratch.cleanup)
        self.work = Path(scratch.name)
        tools = self.work / "tools"
        tools.mkdir()
        self.script = tools / "split.py"
        self.mapping = tools / "units.tsv"
        shutil.copyfile(ROOT / "tools/split.py", self.script)
        self.source = self.work / "taxsim.f"

    def split(self, destination, error=None):
        result = subprocess.run(
            [sys.executable, self.script, self.source, destination],
            capture_output=True, text=True,
        )
        if error is None:
            self.assertEqual(result.returncode, 0, result.stderr)
        else:
            self.assertNotEqual(result.returncode, 0)
            self.assertIn(error, result.stderr)
        return result

    def test_map_matches_src(self):
        found = {}
        for f in sorted((ROOT / "src").glob("*.for")):
            with f.open("rb") as source:
                for _, name in unit_headers(source):
                    found[name] = f.name
        mapped = {name: filename for name, (filename, _) in read_map().items()}
        add = [f"{u}\t{f}" for u, f in sorted(found.items()) if mapped.get(u) != f]
        remove = [f"{u}\t{f}" for u, f in sorted(mapped.items()) if found.get(u) != f]
        if add or remove:
            self.fail(
                "tools/units.tsv doesn't match src/.\n"
                + "".join(f"  add:    {row}\n" for row in add)
                + "".join(f"  remove: {row}\n" for row in remove)
            )

    def check_endings(self, directory):
        files = sorted(directory.glob("*.for"))
        for f in files:
            content = f.read_bytes()
            if f != files[-1] and not content.endswith(b"\n"):
                self.fail(f"src/{f.name} needs a final LF before the next file")
            lines = content.splitlines(keepends=True)
            if lines and is_comment_or_blank(lines[-1]):
                self.fail(
                    f"src/{f.name} ends with a blank or comment line. The splitter "
                    "gives those lines to the next file. Move them there or delete them."
                )

    def test_files_end_with_code(self):
        self.check_endings(ROOT / "src")

    def test_only_last_file_can_omit_lf(self):
        first = self.work / "a.for"
        first.write_bytes(b"      subroutine a\n      end")
        (self.work / "b.for").write_bytes(b"\n      subroutine b\n      end")
        with self.assertRaisesRegex(AssertionError, "a.for needs a final LF"):
            self.check_endings(self.work)
        first.write_bytes(first.read_bytes() + b"\n")
        self.check_endings(self.work)

    def test_round_trip(self):
        original = ROOT / "src"
        mapping = (ROOT / "tools/units.tsv").read_bytes()
        self.mapping.write_bytes(mapping)
        current = original
        for number in (1, 2):
            joined = b"".join(f.read_bytes() for f in sorted(current.glob("*.for")))
            self.source.write_bytes(joined)
            current = self.work / f"pass{number}"
            self.split(current)
            self.assertEqual(self.mapping.read_bytes(), mapping)
            self.assertCountEqual(
                (f.name for f in current.iterdir()), (f.name for f in original.iterdir())
            )
            for f in original.iterdir():
                if f.read_bytes() != (current / f.name).read_bytes():
                    self.fail(f"pass {number} changed {f.name}")

    def test_leading_comments_and_line_endings(self):
        first = b"      subroutine first\r\n      end\r\n"
        second = b"\r\nc header \xff\r\n      ! note\r\n      integer function second()\r\n      end"
        self.source.write_bytes(first + second)
        self.mapping.write_text("first\tone.for\nsecond\ttwo.for\n")
        destination = self.work / "out"
        self.split(destination)
        self.assertEqual((destination / "one.for").read_bytes(), first)
        self.assertEqual((destination / "two.for").read_bytes(), second)

    def check_boundary(self, first, second):
        self.source.write_bytes(first + second)
        self.mapping.write_bytes(b"a\ta.for\nb\tb.for\n")
        destination = self.work / "out"
        self.split(destination)
        self.assertEqual((destination / "a.for").read_bytes(), first)
        self.assertEqual((destination / "b.for").read_bytes(), second)
        shutil.rmtree(destination)

    def test_another_tree_needs_matching_units_and_boundaries(self):
        first = b"      subroutine a\n      end\n\n"
        second = b"      subroutine b\n      end\n"
        self.source.write_bytes(first + second)
        # Adding the branch's own row for b still leaves a newer unit absent.
        self.mapping.write_bytes(b"a\ta.for\nnewer\tc.for\nb\tb.for\n")
        self.split(self.work / "out", "units.tsv:2: mapped unit missing from input: newer")
        # With matching rows the join survives, but the blank changes owner.
        self.check_boundary(first[:-1], b"\n" + second)

    def test_declarations_and_assignments_are_not_headers(self):
        self.check_boundary(
            b"      subroutine a\n      character*8 program b\n      end\n",
            b"     0subroutine b\n      end\n",
        )
        self.check_boundary(
            b"      subroutine a\n      integer function, program\n"
            b"      function = 2\n      program=1\n      end\n",
            b"      subroutine b\n      end\n",
        )

    def test_header_forms_need_their_own_mapping(self):
        first = b"      subroutine a\n\tend! done\n"
        for header in (
            b"\tsubroutine b", b"    \tsubroutine b",
            b"      character*(*) function b()", b"  100 subroutine b",
            b"      subroutineb", b"      pure recursive subroutine b",
            b"      real recursive function b() result(v)",
            b"      subrou\n     &tine b", b"      subroutine\n     &b",
            b"      double precision\n     &function b()",
        ):
            with self.subTest(header=header):
                second = header + b"\n      end\n"
                self.source.write_bytes(first + second)
                self.mapping.write_bytes(b"a\ta.for\n")
                self.split(self.work / "out", "line 3: unit b is missing")
                self.check_boundary(first, second)

    def test_continued_end_keeps_column_six(self):
        self.check_boundary(
            b"      subroutine a\n      e\nc middle\n     !nd\n",
            b"\n      ! next\n      subroutine b\n      end\n",
        )

    def test_internal_function_stays_with_its_host(self):
        self.check_boundary(
            b"      subroutine a\n      contains\n      real function b()\n"
            b"      end function b\n      end subroutine a\n",
            b"      subroutine b\n      end subroutine b\n",
        )

    def test_unsupported_statements_stop_the_import(self):
        first = b"      subroutine a\n      end\n"
        for source, error in (
            (first + b"      integer function b\n      end\n", "line 3: unnamed"),
            (first + b"      integer subroutine b\n      end\n", "line 3: unnamed"),
            (first + b"      real function b(2)\n      end\n", "line 3: unnamed"),
            (first + b"      print *,1\n      end\n", "line 3: unnamed"),
            (first + b"      block data\n      end\n", "line 3: unnamed"),
            (first + b"      subroutine b; end; subroutine c\n      end\n",
             "line 3: semicolon"),
            (b"      subroutine a\n      interface\n      real function b()\n"
             b"      end function\n      end interface\n      end\n"
             b"      real function b()\n      end\n", "line 2: unsupported"),
        ):
            with self.subTest(source=source):
                self.source.write_bytes(source)
                self.mapping.write_bytes(b"a\ta.for\nb\tb.for\n")
                self.split(self.work / "out", error)
                self.assertFalse((self.work / "out").exists())

    def test_invalid_units(self):
        unit = b"      subroutine test\n      end\n"
        extra = b"      real*8 function extra(x)\n      end\n"
        row = b"test\ttest.for\n"
        destination = self.work / "out"
        for source, mapping, error in (
            (unit + extra, row, "unit extra is missing"),
            (unit + unit.upper(), row, "duplicate unit test"),
            (unit, row + row, "duplicate mapping for test"),
            (unit, row + b"absent\tother.for\n", "missing from input: absent"),
        ):
            with self.subTest(error=error):
                self.mapping.write_bytes(mapping)
                self.source.write_bytes(source)
                self.split(destination, error)
                self.assertFalse(destination.exists())
                self.assertEqual(self.mapping.read_bytes(), mapping)

    def test_map_errors_include_row_numbers(self):
        self.source.write_bytes(b"      subroutine a\n      end\n")
        destination = self.work / "out"
        self.mapping.write_bytes(b"a\ta.for\nb\tb.for\nc\tc.for\n")
        result = self.split(destination, "units.tsv:2: mapped unit missing from input: b")
        self.assertIn("units.tsv:3: mapped unit missing from input: c", result.stderr)
        self.mapping.write_bytes(b"a\ta.for\nb\t\xff.for\n")
        self.split(destination, "units.tsv:2: invalid UTF-8")
        self.assertFalse(destination.exists())

    def test_failed_writes_leave_no_output(self):
        self.source.write_bytes(
            b"      subroutine a\n      end\n      subroutine b\n      end\n"
        )
        destination = self.work / "out"
        for filename in ("A.for", "x" * 256 + ".for"):
            with self.subTest(filename=filename):
                self.mapping.write_text(f"a\ta.for\nb\t{filename}\n")
                self.split(destination, filename)
                self.assertFalse(destination.exists())

    def test_existing_directory(self):
        self.mapping.write_text("test\ttest.for\n")
        self.source.write_bytes(b"      program test\n      end\n")
        destination = self.work / "src"
        destination.mkdir()
        existing = destination / "test.for"
        existing.write_bytes(b"local edits")
        self.split(destination, "already exists")
        self.assertEqual(existing.read_bytes(), b"local edits")


if __name__ == "__main__":
    unittest.main()
