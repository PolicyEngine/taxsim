"""Run once from the repository root after tools/build.sh."""

import csv
from collections import Counter
from hashlib import sha256
from pathlib import Path
from types import SimpleNamespace

from check import audit, inputs, massachusetts, sample, summary


def verify():
    folder = Path(__file__).parent
    rows = sample()
    assert len(rows) == 800
    assert sum(r["page"] >= 65 for r in rows) == 200
    assert sum(r["mstat"] == 6 for r in rows) == 40
    assert sum(bool(r["pwages"] and r["swages"]) for r in rows) == 160
    manifest = (folder / "returns.csv").read_text().splitlines()
    for i, block in enumerate(csv.DictReader(manifest)):
        group = rows[i * 80:(i + 1) * 80]
        assert all(str(r["year"]) == block["year"] and
                   str(r["state"]) == block["state"] for r in group)
        assert sum(bool(r["swages"]) for r in group) == int(block["two_wages"])
        assert sha256(inputs(group).encode()).hexdigest() == block["input_sha256"]
    assert len(manifest) == 11
    print("Sample composition and ten input hashes passed")

    results = list(audit(rows, "build/taxsim"))
    assert inputs(list(summary(results))) == (folder / "differences.csv").read_text()
    print("All 800 comparisons and ten aggregate rows passed")
    reasons = Counter(x["explanation"] for x in results)
    assert "review" not in reasons
    print(reasons)

    # Sensitivity check only. Reproduce the gift restriction in matax22
    # for the flagged cases without feeding state results into the forms.
    gaps = []
    for r, x in zip(rows, results, strict=True):
        if abs(x["form_gap"]) <= 5:
            continue
        assert r["state"] == 22 and r["intrec"] and r["charcash"]
        # For these cases, nonbank income either covers the entire gift
        # after deductions and reserved exemptions or leaves no room.
        room = r["pwages"] + r["swages"] + r["pbusinc"] + r["ui"] + r["pensions"]
        if r["mstat"] == 6:
            room -= 4400
        offset = 100 * (1 + (r["mstat"] == 2)) if r["year"] == 2023 else 0
        gift = max(0, min(room, r["charcash"]) - offset)
        trial = SimpleNamespace(**(r | {"charcash": gift}))
        tax = massachusetts(trial, x["federal_eitc"], True, x["federal_agi"])
        gaps.append(abs(round(x["siitax"] - tax, 2)))
    assert len(gaps) == 13 and max(gaps) <= 5
    print("Gift sensitivity passed for 13 cases, maximum residual", max(gaps))


if __name__ == "__main__":
    verify()
