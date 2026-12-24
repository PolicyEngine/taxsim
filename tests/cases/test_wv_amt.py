"""Check young joint filers without snapshotting law87's child cap."""

import csv
import os
from pathlib import Path
import subprocess
import unittest


class WestVirginiaAMT(unittest.TestCase):
    def test_joint_exemption(self):
        case = Path(__file__).with_name("west-virginia-family-credit-and-survivors.csv")
        exe = Path(os.environ.get("TAXSIM_EXE", case.parents[2] / "build/taxsim"))
        if not exe.is_file():
            self.skipTest("Build taxsim or set TAXSIM_EXE")
        header, *lines = case.read_text().splitlines()
        prefix = "# WV-only "
        young = [line[len(prefix):] for line in lines if line.startswith(prefix)]
        expected = case.parents[1] / "expected" / case.name
        controls = {row["taxsimid"]: row for row in csv.DictReader(expected.read_text().splitlines())}
        result = subprocess.run([exe], input="\n".join([header, *young, ""]),
                                text=True, capture_output=True, check=True)
        rows = list(csv.DictReader(result.stdout.splitlines()))
        self.assertEqual(len(rows), 9)
        for line, row in zip(young, rows):
            tid = line.split(",")[0] + "."
            self.assertEqual(row["taxsimid"], tid)
            for field in ("siitax", "staxbc", "samt", "v40"):
                self.assertEqual(row[field], controls[tid][field], (tid, field))
