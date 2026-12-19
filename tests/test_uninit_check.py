"""Exercise the record check with identical fake TAXSIM builds."""

import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]


class RecordCheck(unittest.TestCase):
    def test_records(self):
        with tempfile.TemporaryDirectory() as tmp:
            work = Path(tmp)
            for path in ("build", "tools", "tests/cases"):
                (work / path).mkdir(parents=True)
            shutil.copy(ROOT / "tools/uninit_check.sh", work / "tools")
            (work / "tests/cases/example.csv").write_text(
                "# comment\ntaxsimid,year\n1,2024\n\n# comment\n2,2015\n"
            )
            (work / "tools/uninit_grid.py").write_text(
                'import sys\nprint("taxsimid,year")\n'
                'print("2,2015\\n1,2024" if "reverse" in sys.argv '
                'else "1,2024\\n2,2015")\n'
            )
            # Ignore the fake compiler flags. All five executables make
            # the same mistake, so comparing builds alone cannot catch it.
            exe = work / "build/taxsim"
            exe.write_text("""#!/bin/sh
first=$(awk -F, '/^[0-9]/ {print $1; exit}')
if [ "$first" = 2 ] && [ "$MODE" != reverse ]; then
  printf 'taxsimid,year\\n2.,2015\\n1.,2024\\n'
else
  printf '%s' "$OUTPUT"
fi""")
            exe.chmod(0o755)
            for variant in ("zero", "inf", "neg", "one"):
                shutil.copy(exe, work / f"build/taxsim-{variant}")

            header = "taxsimid,year\n"
            a, b = "1.,2024\n", "2.,2015\n"
            for mode, output in {
                "valid": header + a + b,
                "missing": header + a,
                "extra": header + a + b + "3.,2018\n",
                "duplicate": header + a + a,
                "diagnostics": "error\nno rows\nstopping\n",
                "replacement": header + a + "error\n",
                "reordered": header + b + a,
                "reverse": header + a + b,
            }.items():
                with self.subTest(mode=mode):
                    result = subprocess.run(
                        ["sh", "tools/uninit_check.sh"], cwd=work,
                        env=dict(os.environ, FC="true", MODE=mode, OUTPUT=output),
                        text=True, capture_output=True,
                    )
                    self.assertEqual(result.returncode, int(mode != "valid"),
                                     result.stdout + result.stderr)
                    if mode != "valid":
                        self.assertIn("RECORDS:", result.stdout)


if __name__ == "__main__":
    unittest.main()
