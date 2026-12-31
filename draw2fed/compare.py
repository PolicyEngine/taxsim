"""Compare IRS worksheets with a single TAXSIM run. Write CSV to stdout."""
import csv
import io
import subprocess
import sys
from decimal import Decimal
from forms import calculate, compute, facts as parse


def compare(data):
    rows = list(compute(io.StringIO(data)))
    facts = list(csv.DictReader(io.StringIO(data)))
    output = subprocess.run(["build/taxsim"], input=data, text=True,
                            stdout=subprocess.PIPE, check=True)
    for r, f, raw in zip(facts, rows, csv.DictReader(io.StringIO(output.stdout)),
                         strict=True):
        assert Decimal(raw["taxsimid"]) == f["taxsimid"]
        assert int(raw["year"]) == f["year"] and int(raw["state"]) == 0
        assert Decimal(raw["siitax"]) + Decimal(raw["srebate"]) == 0
        actual = Decimal(raw["fiitax"])
        gap = actual-f["fiitax"]
        wide = abs(gap) > 5
        alt = f["fiitax"]
        if f["estimated"]:
            args = parse(r)
            alt = calculate(args, sufficient_wages=True)["fiitax"]
        paired = {name: Decimal(raw[col]) for name, col in [
            ("agi", "v10"), ("ss", "v12"), ("taxable", "v18"),
            ("tax", "v28"), ("amt", "v27"), ("niit", "niit"),
            ("qbi", "qbid"), ("refundable", "actc"), ("care", "v24"),
            ("eic", "v25"), ("rebate", "cares")]}
        # In 2021 v22 repeats the refundable credit. Infer the used ODC
        # by reconciling tax with reported credits (may include cents).
        if f["year"] == 2021:
            paired["child"] = (paired["tax"]+paired["amt"]+paired["niit"]
                               - paired["refundable"]-paired["care"]
                               - paired["eic"]-paired["rebate"]-f["elderly"]-actual)
        else:
            paired["child"] = Decimal(raw["v22"])
        reason = "Schedule R omitted initially" if abs(actual-f["initial"]) > 5 else ""
        if wide:
            if f["estimated"] and abs(actual-alt) <= 5:
                reason = "business wages and basis unknown"
            elif (f["tax"] and abs(paired["tax"]-f["tax"]) > 4
                  and abs(paired["tax"]-f["tax"]-gap) < 1):
                reason = "tax table"
            else:
                reason = "review"
        yield dict(**f, sufficient_wages_tax=alt, taxsim=actual,
                   first_delta=actual-f["initial"], delta=gap, over5=int(wide),
                   investigation=reason,
                   **{"sim_"+k: v for k, v in paired.items()})


if __name__ == "__main__":
    results = list(compare(sys.stdin.read()))
    out = csv.DictWriter(sys.stdout, results[0], lineterminator="\n")
    out.writeheader()
    out.writerows(r for r in results if r["over5"] or abs(r["first_delta"]) > 5)
