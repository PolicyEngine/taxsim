#!/usr/bin/env python3
"""Run every test case through a TAXSIM build.

Usage: python3 tests/run.py [path/to/taxsim]   (default build/taxsim)

For each tests/cases/<name>.csv it:
  1. compares the output with tests/expected/<name>.csv (the snapshot of the
     current build). Any change in any column fails the run, so an edit cannot
     change results without the change being visible.
  2. reports how many rows agree with PolicyEngine (tests/pe/<name>.csv) on
     fiitax and siitax within $1. This is the scoreboard for fixes; it never
     fails the run, because PolicyEngine is a comparison, not ground truth.

After an intended change, refresh the snapshot with --update and commit the
new tests/expected files together with the source change.
"""
import csv, glob, io, os, subprocess, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def check_actc_rates(exe):
    # idtl=5 prints both the local rates and the $1 wage difference.
    for columns, three, one in (
        ("age1,age2,age3", "5,8,12", "5,0,0"),
        ("dep13,dep17,dep18,dep6", "3,3,3,1", "1,1,1,1"),
    ):
        header = ("taxsimid,year,state,mstat,page,sage,pwages,pensions,"
                  f"otheritem,depx,{columns},intrec,idtl,opt1,opt1v,opt2,opt2v\n")

        def check(case, actc, total, *, eic=0, credit=0, interest=0, amt=0,
                  refund=None, difference=None):
            batch = header + f"1,{case},{interest},5,88,1,{68 if amt else 0},{amt}\n"
            out = subprocess.check_output([exe], input=batch, text=True)
            # Amounts have base and +$1 columns. Rates have just one.
            checks = [
                ("7. Federal Marginal Rate:", -1, total if difference is None else difference),
                ("Refundable Part of CTC:", -1, actc),
                ("Earned Income Credit:", -1, eic),
                ("Total Marginal Rate:", -1, total),
                ("25. Earned Income Credit", -2, credit),
            ]
            if refund is not None:
                checks.append(("Additional CTC", -2, refund))
            for label, index, expected in checks:
                values = [float(line.split()[index]) for line in out.splitlines()
                          if line.strip().startswith(label)]
                if values != [expected]:
                    sys.exit(f"Expected {label} {expected}, got {values} for:\n{batch}")

        check(f"2023,0,2,45,45,80000,320500,350500,3,{three}", 12, 12)
        check(f"2023,0,1,45,0,2500,198000,200500,3,{three}", -7.65, -7.65)
        check(f"2023,0,1,45,0,20000,180500,200500,1,{one}", 0, 0)
        check(f"2023,0,1,45,0,10000,190500,200500,1,{one}", -15, -15)
        check(f"2020,0,2,45,45,80000,320500,347500,3,{three}", 0, 12)

        # taxsim.for adds .001 to dividends. At $46,560 AGI the EIC
        # phaseout is exactly $3,995. A cent below, +$1 crosses it.
        check(f"2023,0,1,45,0,1000,45559.999,50000,1,{one}", 0, 0)
        check(f"2023,0,1,45,0,1000,45559.989,50000,1,{one}", 0, 15.98,
              eic=15.98, difference=0.16)

        # Part II-B subtracts a positive EIC ($71.64) from $191.25
        # of payroll tax. Excess investment income instead bars the EIC.
        check(f"2023,0,1,45,0,2500,54000,60000,3,{three}", -28.71, -7.65,
              eic=21.06, credit=71.64, refund=119.61)
        for year in (2001, 2013, 2020, 2022, 2023):
            check(f"{year},0,1,45,0,2500,0,0,3,{three}", -7.65, -7.65,
                  interest=4000 if year < 2022 else 12000, refund=191.25)

        # Option 68 leaves $22,100 after each year's AMT exemption.
        # $5,950 less 26% of $22,100 leaves $204 refundable.
        for year, adjustment in ((2018, 81500), (2019, 83800), (2020, 85500),
                                 (2022, 90200), (2023, 98600)):
            check(f"{year},0,2,45,45,80000,320500,350500,3,{three}", 26, 26,
                  amt=adjustment, refund=204)


def check_actc_payroll_holiday(exe):
    # Before #182 the holiday override zeros the payroll amount. Check
    # the Part II-B rate independently via taxsim.for's base-pass dump
    # (ID below -1), then the applied rate against the $1 difference.
    header = ("taxsimid,year,state,mstat,page,depx,age1,age2,age3,"
              "pwages,pensions,otheritem,idtl,opt1,opt1v\n")
    for year in (2011, 2012):
        batch = header + f"-1.5,{year},0,1,45,3,5,8,12,2500,51000,40000,5,88,1\n"
        out = subprocess.check_output([exe], input=batch, text=True)
        base = out.split("comnew=", 1)[1].split()
        # c(207), c(118), c(144) and c(72) are the payroll alternative,
        # EIC, applied ACTC and total marginal rates, respectively.
        rates = tuple(float(base[i - 1]) for i in (207, 118, 144, 72))
        difference = next(float(line.split()[-1]) for line in out.splitlines()
                          if "7. Federal Marginal Rate:" in line)
        expected = (-5.65, 0, difference, difference)
        if rates != expected:
            sys.exit(f"Expected payroll, EIC, ACTC and total rates {expected}, "
                     f"got {rates} for:\n{batch}")


def rows(text):
    lines = [l for l in text.splitlines() if l[:1].isdigit() or l.startswith("taxsimid")]
    return {r["taxsimid"].split(".")[0]: r for r in csv.DictReader(io.StringIO("\n".join(lines)))}


def num(r, k):
    try:
        return float(r.get(k, "nan"))
    except (TypeError, ValueError):
        return float("nan")


def check_state_year(exe):
    # Rejections have no CSV row to snapshot. Check them both as the first
    # request and after a successful Michigan calculation.
    header = "taxsimid,year,state,mstat,page,pwages,idtl,statefip,opt1,opt1v\n"
    michigan = "1,2021,23,1,40,0,2,0,0,0\n"
    for request in (
        "2,1976,5,0,40,90000,2,0,0,0",
        "2,1976,-1,0,40,90000,2,0,0,0",
        "2,1976,0,0,40,90000,2,6,0,0",
        "2,1976,5,1,40,90000,2,0,51,4",
        "2,1976,5,1,40,90000,2,0,91,0.5",
        "2,1976,5,1,40,90000,2,0,0,0",
    ):
        for previous in ("", michigan):
            batch = header + previous + request + "\n"
            result = subprocess.run([exe], input=batch, capture_output=True, text=True)
            if (
                result.returncode != 1
                or "State tax calculator available 1977+ only" not in result.stdout
                or set(rows(result.stdout)) != ({"1"} if previous else set())
            ):
                sys.exit(f"Expected a pre-1977 state rejection for:\n{batch}"
                         f"{result.stdout}{result.stderr}")


def check_verbose(exe):
    # idtl=5 ends the run and prints a report instead of a CSV row.
    header = "taxsimid,year,state,mstat,page,pwages,idtl,mtr\n"
    michigan = "1,2021,23,1,40,0,2,56\n"
    for mstat in (0, 1):
        request = f"2,2024,5,{mstat},40,90000,5,0\n"
        alone = subprocess.check_output([exe], input=header + request, text=True)
        after = subprocess.check_output([exe], input=header + michigan + request, text=True)
        if "Basic Output" not in alone or not after.endswith(alone):
            sys.exit(f"Verbose report changed after Michigan for {request}")


def check_ptc(exe, case):
    """Check PTC MAGI, credit and rates omitted from the CSV."""
    with open(case) as f:
        records = list(csv.DictReader(f))
    # taxsim.for dumps the base result (comnew) to stdout for IDs below -1.
    # Stay above -2 to avoid tcalc2.for's separate unit 90 file.
    buf = io.StringIO()
    writer = csv.DictWriter(buf, fieldnames=records[0].keys(), lineterminator="\n")
    writer.writeheader()
    writer.writerows(dict(r, taxsimid="-1.5") for r in records)
    out = subprocess.run([exe], input=buf.getvalue(), capture_output=True,
                         text=True, check=True).stdout
    # taxsim.for prints one block per marginal-rate pass (isgn=0 is the
    # base pass, isgn=1 adds the rate difference); keep the base pass.
    results = []
    for block in out.split("isgn=")[1:]:
        head, _, rest = block.partition("comnew=")
        if int(head.split()[0]) == 0:
            results.append(rest.split())
    if len(results) != len(records):
        sys.exit(f"Expected {len(records)} PTC diagnostics, got {len(results)}")

    # IRC 36B(d)(2)(B): AGI plus untaxed Social Security, tax-exempt
    # interest and section 911 exclusions. The last two are zero here.
    # Each trio is wages alone, wages with transfers, then wages with
    # Social Security. Transfers add nothing. For the third row, add
    # only the benefits missing from AGI.
    expected_hagi = (
        11_490, 11_490, 17_490,  #  1-3
        61_950, 61_950, 62_050,  #  4-6    62,035 + 15
        18_210, 18_210, 22_210,  #  7-9
        16_460, 16_460, 25_460,  # 10-12
        51_430, 51_430, 51_530,  # 13-15   51,515 + 15
        26_130, 26_130, 31_130,  # 16-18
        35_000, 35_000, 50_000,  # 19-21   46,725 + (15,000 - 11,725)
        30_660, 30_660, 32_660,  # 22-24
        61_614, 61_614, 61_714,  # 25-27   61,699 + 15
        20_936, 20_936, 31_436,  # 28-30
    )
    if len(records) != len(expected_hagi):
        sys.exit(f"Expected {len(expected_hagi)} PTC rows, got {len(records)}")
    hagi_slot = 196  # /newshr/ in law87 and law24
    for record, result, magi in zip(records, results, expected_hagi):
        hagi = float(result[hagi_slot - 1])
        # taxsim.for adds $0.001 to dividends (data(12)), even when omitted.
        # Include it to check all three decimal places of the diagnostic.
        expected = magi + 0.001
        if hagi != expected:
            sys.exit(f"PTC row {record['taxsimid']} hagi: expected {expected}, got {hagi}")

    # Transfers must leave all four values unchanged. With a zero premium
    # the credit can stay zero even when Social Security raises MAGI.
    slots = [(hagi_slot, "hagi"), (191, "ptcr"), (193, "rptcr"),
             (72, "total marginal rate")]
    for i in range(0, len(records), 3):
        for slot, label in slots:
            base, transfers = (float(r[slot - 1]) for r in results[i:i + 2])
            if transfers != base:
                ids = ", ".join(r["taxsimid"] for r in records[i:i + 2])
                sys.exit(f"PTC rows {ids} {label} changed with transfers "
                         f"(base {base}, transfers {transfers})")


def check_eitc(exe):
    # Only idtl=5 exposes the EITC component of the marginal rate.
    header = "taxsimid,year,state,mstat,page,depx,age1,pwages,intrec,pbusinc,scorp,idtl\n"

    def check(row, credit, rate, ri=None, tolerance=0):
        request = header + f"1,{row},5\n"
        report = subprocess.check_output([exe], input=request, text=True)

        def value(label, column=-1):
            for line in report.splitlines():
                if line.strip().startswith(label):
                    return float(line.split()[column])
            sys.exit(f"Missing {label} for {request}")

        # The first of the two dollar amounts is the base return (v25).
        actual = value("25. Earned Income Credit", -2)
        component = value("Earned Income Credit:")
        if not (abs(actual - credit) <= tolerance and component == rate):
            sys.exit(f"Expected EITC ${credit} +/- {tolerance} and {rate}% for {request}"
                     f"Got ${actual} and {component}%")
        if ri is not None and value("Bracket Rate", -2) != ri:
            sys.exit(f"Expected Rhode Island v41 {ri}% for {request}{report}")

    # IRS one-child EIC tables (1996 Form 1040 instructions, 1997-2012
    # Pub. 596, 2013-25 Form 1040 instructions). Each pair gives the
    # investment limit and the phase-out credit at $21,025 plus that limit.
    # $2,025 and $21,025 put both slopes at the middle of $50 brackets.
    limits = [
        (2200, 296), (2250, 397), (2300, 503), (2350, 568), (2400, 637),  # 1996-2000
        (2450, 768), (2550, 899), (2600, 965), (2650, 1065), (2700, 1167),
        (2800, 1307), (2900, 1489), (2950, 1601), (3100, 1812), (3100, 1823),
        (3150, 1898), (3200, 2029), (3300, 2165), (3350, 2259), (3400, 2350),
        (3400, 2376), (3450, 2420), (3500, 2524), (3600, 2632), (3650, 2729),
        (10000, 1779), (10300, 1944), (11000, 2323), (11600, 2630), (11950, 2790),
    ]
    for year, (limit, table_credit) in enumerate(limits, 1996):
        # Allow $1 for rounding the maximum credit and the IRS table entry.
        # ymaxf also starts phase-out $10/$10/$40 late in these three years.
        offset = {2010: 10, 2012: 10, 2015: 40}.get(year, 0)
        for delta in (-1, 0, 1):
            phase_in = f"{year},0,1,35,1,18,2025,{limit + delta},0,0"
            phase_out = f"{year},0,1,35,1,18,21025,{limit + delta},0,0"
            if delta > 0:
                check(phase_in, 0, 0)
                check(phase_out, 0, 0)
            else:
                check(phase_in, 689, -34, tolerance=0.50)
                check(phase_out, table_credit, 15.98, tolerance=1 + 0.1598 * (offset - delta))

    # TAXSIM uses continuous slopes. The corresponding 2000 Pub. 596
    # table credits (p. 49) are $637, $581 and $781.
    check("2000,40,1,35,1,18,21000,2400,0,0", 641.54, 15.98, ri=8.05)
    check("2000,40,1,35,1,18,21000,0,3000,0", 579.53, 15.98, ri=8.05)
    check("2000,40,1,35,1,18,21000,0,0,1500", 785.36, 15.98, ri=8.05)
    check("2000,40,1,35,1,18,21000,2400.01,0,0", 0, 0, ri=3.90)

    # Pub. 596 rules 9 and 11. Assume no student or disability exception.
    # The $2,000-$2,049 bracket pays $689 (p. 47), $680 at 34% of $2,000.
    for age in (19, 35):
        check(f"2000,0,8,{age},1,2,2000,0,0,0", 680, -34)
    for age in (17, 18):
        check(f"2000,0,8,{age},1,2,2000,0,0,0", 0, 0)
    check("2000,0,8,35,0,0,2000,0,0,0", 0, 0)
    check("2000,0,8,35,1,19,2000,0,0,0", 0, 0)


def main():
    args = [a for a in sys.argv[1:] if a != "--update"]
    update = "--update" in sys.argv
    exe = os.path.abspath(args[0] if args else os.path.join(ROOT, "build", "taxsim"))
    check_state_year(exe)
    check_verbose(exe)
    check_eitc(exe)
    changed, agree, total = [], 0, 0
    check_actc_rates(exe)
    check_actc_payroll_holiday(exe)
    for case in sorted(glob.glob(os.path.join(ROOT, "tests", "cases", "*.csv"))):
        name = os.path.basename(case)
        if name == "ptc-magi-transfers.csv":
            check_ptc(exe, case)
        out = subprocess.run([exe], stdin=open(case), capture_output=True, text=True).stdout
        exp_path = os.path.join(ROOT, "tests", "expected", name)
        if update:
            open(exp_path, "w").write(out)
        new, old = rows(out), rows(open(exp_path).read())
        for t in sorted(set(new) | set(old), key=lambda x: int(x)):
            a, b = old.get(t, {}), new.get(t, {})
            diff = [k for k in set(a) | set(b) if not k.startswith("cd20") and a.get(k) != b.get(k)]
            if diff:
                changed.append(f"{name} row {t}: " + ", ".join(
                    f"{k} {a.get(k)} -> {b.get(k)}" for k in sorted(diff)))
        pe_path = os.path.join(ROOT, "tests", "pe", name)
        if os.path.exists(pe_path):
            pe = rows(open(pe_path).read())
            n = sum(1 for t in new if t in pe and all(
                abs(num(new[t], k) - num(pe[t], k)) < 1 for k in ("fiitax", "siitax")))
            total += len(new)
            agree += n
            print(f"{name}: {n}/{len(new)} rows agree with PolicyEngine")
    print(f"TOTAL: {agree}/{total} rows agree with PolicyEngine")
    if changed:
        print("\nOutput changed from tests/expected:")
        print("\n".join(changed))
        sys.exit(0 if update else 1)
    print("Output matches tests/expected.")


if __name__ == "__main__":
    main()
