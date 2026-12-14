"""Check the source round trip and the splitter's import safeguards."""

import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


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

    def test_map_matches_src(self):
        sys.path.insert(0, str(ROOT / "tools"))
        from split import UNIT, read_map

        found = {}
        for f in sorted((ROOT / "src").glob("*.for")):
            for line in f.read_bytes().splitlines():
                match = UNIT.match(line)
                if match:
                    found[match[1].decode("ascii").lower()] = f.name
        mapped = read_map()
        add = [f"{u}\t{f}" for u, f in sorted(found.items()) if mapped.get(u) != f]
        remove = [f"{u}\t{f}" for u, f in sorted(mapped.items()) if found.get(u) != f]
        if add or remove:
            self.fail(
                "tools/units.tsv doesn't match src/.\n"
                + "".join(f"  add:    {row}\n" for row in add)
                + "".join(f"  remove: {row}\n" for row in remove)
            )

    def test_files_end_with_code(self):
        sys.path.insert(0, str(ROOT / "tools"))
        from split import is_comment_or_blank

        for f in sorted((ROOT / "src").glob("*.for")):
            lines = f.read_bytes().splitlines(keepends=True)
            if lines and is_comment_or_blank(lines[-1]):
                self.fail(
                    f"src/{f.name} ends with a blank or comment line. The splitter "
                    "gives those lines to the next file; move them there or delete them."
                )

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
