#!/usr/bin/env python3
"""Run every test case through a TAXSIM build.

Usage: python3 tests/run.py [path/to/taxsim]   (default build/taxsim)
       Add --inputs-only to run just the input and report checks.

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


def rows(text):
    lines = [l for l in text.splitlines() if l[:1].isdigit() or l.startswith("taxsimid")]
    return {r["taxsimid"].split(".")[0]: r for r in csv.DictReader(io.StringIO("\n".join(lines)))}


def num(r, k):
    try:
        return float(r.get(k, "nan"))
    except (TypeError, ValueError):
        return float("nan")


def check_federal_year(exe):
    # A positive age1 exercises the age tables before year validation.
    header = "taxsimid,year,state,mstat,page,depx,age1,pwages,idtl\n"
    for year, age in ((1959, 8), (2026, 6), (2026, 8), (2027, 8)):
        batch = header + f"1,{year},0,1,40,1,{age},24000,2\n"
        result = subprocess.run([exe], input=batch, capture_output=True, text=True)
        if (
            result.returncode != 1
            or "Federal tax calculator available" not in result.stdout
            or rows(result.stdout)
        ):
            sys.exit(f"Expected a federal year rejection for:\n{batch}"
                     f"{result.stdout}{result.stderr}")


def check_options(exe):
    # Accept the last slot, then stop at the unsupported request.
    for field, option in (("opt1", 101), ("opt2", 112)):
        batch = (f"taxsimid,year,state,mstat,page,pwages,{field},{field}v\n"
                 "1,1960,0,1,40,24000,100,1\n"
                 f"2,1960,0,1,40,24000,{option},1\n"
                 "3,1960,0,1,40,24000,0,0\n")
        result = subprocess.run([exe], input=batch, capture_output=True, text=True)
        if (
            result.returncode != 1
            or f"Unsupported option {field} = {option}" not in " ".join(result.stdout.split())
            or set(rows(result.stdout)) != {"1"}
        ):
            sys.exit(f"Expected an option rejection for:\n{batch}"
                     f"{result.stdout}{result.stderr}")


def check_get(exe):
    # Ten encoded equals signs let the decoder reach byte 1024. Keep
    # &idtl= literal for GET detection and put the wages at the very end.
    fields = ("taxsimid=1&year=2025&state=0&mstat=1&page=40&depx=0"
              "&swages=0&intrec=0&rentpaid=0&dividend=0")
    short = fields + "&idtl=5&pwages=24000"
    prefix = fields.replace("=", "%3D") + "&idtl=5&pwages="
    full = prefix.ljust(1024 - len("24000"), "+") + "24000"
    expected = subprocess.check_output([exe], input=short + "\n", text=True)
    actual = subprocess.check_output([exe], input=full + "\n", text=True)
    if "Basic Output" not in expected or actual != expected:
        sys.exit("The 1024-character GET did not reproduce the short report")


def check_state_year(exe):
    # Rejections have no CSV row to snapshot. Check them both as the first
    # request and after a successful Michigan calculation.
    header = "taxsimid,year,state,mstat,page,pwages,idtl,statefip,opt1,opt1v\n"
    michigan = "1,2021,23,1,40,0,2,0,0,0\n"
    for request in (
        "2,1976,5,0,40,90000,2,0,0,0",
        "2,1976,-1,0,40,90000,2,0,0,0",
        "2,1976,0,0,40,90000,2,6,0,0",
        "2,1976,0,1,40,90000,2,56,0,0",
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


def check_dependent_counts(exe):
    # Each run should emit the control at depx, then stop at depx + 1.
    # The 2021 exception for dep13 vs dep17 does not apply to depx.
    for columns, row in (
        ("dep6,dep13,dep17,dep18", "2024,22,1,40,20000,1,{},1,1,1,2"),
        ("dep13", "2021,0,1,40,20000,1,{},2"),
        ("dep17", "2024,0,1,40,20000,1,{},2"),
        ("dep18", "2024,0,1,40,20000,1,{},2"),
    ):
        column = columns.split(",")[0]
        batch = (f"taxsimid,year,state,mstat,page,pwages,depx,{columns},idtl\n"
                 f"1,{row.format(1)}\n2,{row.format(2)}\n")
        result = subprocess.run([exe], input=batch, capture_output=True, text=True)
        output = rows(result.stdout)
        if (
            result.returncode != 1
            or f"TAXSIM: {column} exceeds depx" not in result.stdout
            or set(output) != {"1"}
        ):
            sys.exit(f"Expected only the second row to exceed depx for:\n{batch}"
                     f"{result.stdout}{result.stderr}")
        control = output["1"]
        if column == "dep6" and (num(control, "sctc"), num(control, "v25")) != (440, 4213):
            sys.exit(f"Wrong one-child Massachusetts credit or EITC:\n{result.stdout}")


def check_credit_counts(exe):
    # Check the legal amount with individual ages, then give the same
    # family as complete counts. Only override a count result where the
    # relevant birthday falls inside a band. A missing count requires a
    # different header, since a named zero is an explicit answer.
    def check(year, state, wages, ages, field, expected, *, keep="",
              count_expected=None, mstat=1, **extras):
        individual = {f"age{i}": age for i, age in enumerate(ages, 1)}
        counts = dict(dep6=sum(age < 6 for age in ages),
                      dep13=sum(age < 13 for age in ages),
                      dep17=sum(age < (18 if year == 2021 else 17) for age in ages),
                      dep18=sum(age <= 18 for age in ages))
        if count_expected is None:
            count_expected = expected
        examples = [(individual, expected), (counts, count_expected)]
        if keep:
            examples.append(({k: counts[k] for k in keep.split()}, count_expected))
        for columns, target in examples:
            detail = 5 if field in ("2008 Recovery Rebate", "Federal tax deduction") else 2
            row = dict(taxsimid=1, year=year, state=state, mstat=mstat, page=40,
                       pwages=wages, depx=len(ages), idtl=detail, **extras, **columns)
            batch = ",".join(row) + "\n" + ",".join(map(str, row.values())) + "\n"
            out = subprocess.check_output([exe], input=batch, text=True)
            if detail == 5:
                # The verbose report shows the base and the +$1 trial.
                actual = next((float(line.split()[-2]) for line in out.splitlines()
                               if line.strip().startswith(field)), None)
            else:
                actual = num(rows(out).get("1", {}), field)
            if actual != target:
                sys.exit(f"Expected {field} {target} for:\n{batch}{out}")

    # Maine and Vermont apply 25% and 38% of the one-child federal EITC.
    # An 18-year-old still qualifies even with an explicit dep17 of zero.
    for ages, keep in (((5,), "dep6"), ((18,), "dep17")):
        check(2024, 20, 20000, ages, "v39", 1053.25, keep=keep)
        check(2025, 46, 20000, ages, "v39", 1644.64, keep=keep)
    check(2021, 33, 50000, (12,), "sctc", 330, keep="dep13 dep18")

    # WI 908 has two CTC children and one other dependent. Only the
    # 2021 rebate includes the third dependent. Assume no prior payments.
    mixed = (14, 16, 19)
    check(2020, 50, 18000, mixed, "cares", 4000, keep="dep18", pui=10000)
    check(2021, 50, 18000, mixed, "cares", 5600, keep="dep18", pui=10000)
    check(2020, 0, 18000, (18,), "cares", 1800, keep="dep17 dep18")

    # 2008 Form 1040, pp. 62-63. Test both routes to the minimum and
    # supplement, and line 9 alone when explicitly electing itemization.
    partial = "dep6 dep18"
    rebate = "2008 Recovery Rebate"
    check(2008, 0, 0, (5,), rebate, 0, keep=partial, intrec=10000)
    # $8,000 standard deduction plus two $3,500 exemptions leaves no tax.
    check(2008, 0, 0, (5,), rebate, 0, intrec=15000)
    check(2008, 0, 0, (5,), rebate, 600, intrec=16000)
    check(2008, 0, 0, (5,), rebate, 300, intrec=10000, opt1=51, opt1v=2)
    for wages, amount in ((2999, 0), (3000, 600), (10000, 600), (23000, 900)):
        check(2008, 0, wages, (5,), rebate, amount, keep=partial)
    check(2008, 0, 3000, (5,), rebate, 900, mstat=2, sage=40, swages=0)
    check(2008, 0, 0, (5,), rebate, 600, psemp=4000)
    check(2008, 0, 0, (5,), rebate, 0, gssi=3500, psemp=-1000)

    # Alabama recomputes 2020 credits on $16,857 of tax. A 17-year-old
    # is in 2021 dep17, so only explicit ages can identify the $500 ODC.
    deduction = "Federal tax deduction"
    check(2021, 1, 120000, (16,), deduction, 14857)
    check(2021, 1, 120000, (17,), deduction, 16357, count_expected=14857)
    check(2021, 1, 120000, (18,), deduction, 16357)

    # NM PIT-RC covers ages 13 and 14, but dep17 also includes older
    # children. In the mixed family all expenses are for the 5-year-old.
    check(2025, 32, 20000, (5, 16), "v38", 480, childcare=2400)
    check(2025, 32, 20000, (14,), "v38", 480, count_expected=0,
          keep="dep17", childcare=1200)
    check(2025, 32, 20000, (5,), "v38", 480, keep=partial, childcare=1200)
    for age in (5, 14):
        check(2021, 32, 20000, (age,), "v38", 0, mstat=2, sage=40,
              swages=0, childcare=1200)
    check(2021, 32, 19000, (14,), "v38", 480, count_expected=0,
          mstat=2, sage=40, swages=1000, childcare=1200)

    # MN follows federal TAXSIM's under-13 rule. The input provides no
    # dates to identify care before a child's 13th birthday.
    check(2024, 24, 33000, (12,), "v38", 780, childcare=3000)
    for age in (13, 14):
        for field in ("v24", "v38"):
            check(2024, 24, 33000, (age,), field, 0, childcare=3000)
    check(2022, 7, 50000, (18,), "srebate", 250)

    # IRC 44A(d) limits expenses to the lower earner's $500.
    for year in (1976, 1979):
        for primary, spouse in ((30000, 500), (500, 30000)):
            check(year, 0, primary, (5,), "v24", 100, keep=partial,
                  mstat=2, sage=40, swages=spouse, childcare=2000)
        check(year, 0, 30000, (5,), "v24", 100, mstat=2, sage=40,
              ssemp=500, childcare=2000)

    # NY age 3 isolates family relief in total credits (no Empire State
    # child credit). Exercise both IT-216 expense tables as well.
    check(2016, 33, 45000, (3,), "v40", 350, keep=partial)
    for year in (2016, 2021):
        check(year, 33, 45000, (3,), "v38", 600, keep=partial, childcare=3000)
    check(2020, 31, 45000, (5,), "v38", 120, keep=partial, childcare=3000)

    # Exercise both federal routines and independent state expense caps.
    check(2023, 0, 33000, (5,), "v24", 780, keep=partial, childcare=3000)
    check(2024, 0, 29900, (5,), "actc", 1700, keep=partial, childcare=3000)
    check(2024, 0, 29900, (14,), "v24", 0, keep="dep13 dep18", childcare=3000)
    check(2024, 6, 20000, (5,), "v38", 500, keep=partial, childcare=3000)
    check(2024, 41, 50000, (5,), "v38", 210, keep=partial, childcare=3000)
    check(2022, 7, 50000, (5,), "srebate", 250, keep=partial)
    check(2017, 34, 30000, (5,), "v40", 125, keep=partial)

    # IRC section 21 covered children under 15 through 1988.
    check(1988, 0, 30000, (14,), "v24", 400, count_expected=0, childcare=2000)
    check(1989, 0, 30000, (14,), "v24", 0, childcare=2000)


def check_statefip(exe):
    # A conflict stops the run even when both codes name valid states.
    header = "taxsimid,year,state,statefip,mstat,pwages,idtl\n"
    invalid = "is not a valid FIPS state code"
    for state, fips, message in (
        (5, 26, "State and statefip disagree"),
        (5, 56, "State and statefip disagree"),
        (5, 3, "State and statefip disagree"),
        (0, 1.5, "State code must be integer"),
        (0, -1, invalid),
        (0, 87, invalid),
    ):
        batch = header + f"1,2024,{state},{fips},1,50000,2\n"
        result = subprocess.run([exe], input=batch, capture_output=True, text=True)
        if result.returncode != 1 or message not in result.stdout or rows(result.stdout):
            sys.exit(f"Expected a state code rejection for:\n{batch}"
                     f"{result.stdout}{result.stderr}")
    # A nonzero state must match FIPS 1-56 and wins outside that range.
    for state, fips, expected in (
        (0, 3, 0), (0, 57, 0), (0, 72, 0), (0, 86, 0), (51, 86, 51),
        (0, 56, 51), (51, 56, 51), (5, 6, 5), (23, 26, 23),
        (5, -1, 5), (5, 87, 5),
    ):
        batch = header + f"1,2024,{state},{fips},1,50000,2\n"
        result = subprocess.run([exe], input=batch, capture_output=True, text=True)
        got = [float(r["state"]) for r in rows(result.stdout).values()]
        if result.returncode != 0 or got != [expected]:
            sys.exit(f"Expected state {expected} for:\n{batch}"
                     f"{result.stdout}{result.stderr}")


def check_all_state_ficar(exe):
    # All states share one taxsimid, so rows() would keep only the last.
    request = ("year,state,mstat,pwages,swages,mtr,idtl\n"
               "2024,-1,2,180000,60000,11,2\n")
    out = subprocess.check_output([exe], input=request, text=True)
    rates = [(int(r["state"]), r["ficar"]) for r in csv.DictReader(io.StringIO(out))]
    # The taxpayer's 75% share faces 2.90% and the spouse's 25% faces 15.30%.
    if rates != [(state, "6.00") for state in range(1, 52)]:
        sys.exit(f"Expected 6.00% FICA in all 51 states, got {rates}")


def verbose_rates(report):
    labels = ("7. Federal Marginal Rate", "8. State Marginal Rate",
              "9. FICA Marginal Rate", "FICA (selected mtr)")
    return [line.split()[-1] for line in report.splitlines()
            if line.strip().startswith(labels)]


def check_combined_wages(exe):
    # 2010 Schedule SE leaves $14,450 of the $106,800 Social Security
    # base after $92,350 of net earnings. Only a joint return puts
    # another $25,000 under the spouse's cap. Medicare covers all $50,000.
    header = "year,mstat,pwages,swages,psemp,mtr,opt1,opt1v,idtl\n"
    for mstat in (1, 2, 3, 6, 8, 33, 66):
        request = header + f"2010,{mstat},0,0,100000,11,52,50000,"
        out = subprocess.check_output([exe], input=request + "2\n", text=True)
        report = subprocess.check_output([exe], input=request + "5\n", text=True)
        rate = "12.68" if mstat == 2 else "6.48"
        csv_rates = [r["ficar"] for r in csv.DictReader(io.StringIO(out))]
        verbose = verbose_rates(report)[2:]
        if csv_rates != [rate] or verbose != [rate, rate]:
            sys.exit(f"Expected {rate}% FICA for mstat={mstat}, "
                     f"got CSV {csv_rates} and verbose {verbose}")


def check_verbose(exe):
    # idtl=5 ends the run and prints a report instead of a CSV row.
    header = "taxsimid,year,state,mstat,page,pwages,idtl,mtr,opt1,opt1v\n"
    michigan = "1,2021,23,1,40,0,2,56,0,0\n"
    for request, federal, state, fica in (
        ("2,2024,5,0,40,90000,5,0,0,0\n", "0.00", "0.00", "0.00"),
        ("2,2024,5,1,40,90000,5,0,0,0\n", "22.00", "9.30", "15.30"),
        # ficar.csv row 16 crosses the $168,600 wage base halfway.
        ("16,2024,0,1,0,168550,5,85,52,100\n", "24.00", "0.00", "9.10"),
        # Cross federal and California brackets. Only FICA uses the full
        # increase in verbose mode, so the income rates stay at their +$1 values.
        ("3,2024,5,1,40,50000,5,85,52,150000\n", "12.00", "6.00", "12.70"),
    ):
        alone = subprocess.check_output([exe], input=header + request, text=True)
        after = subprocess.check_output([exe], input=header + michigan + request, text=True)
        if "Basic Output" not in alone or not after.endswith(alone):
            sys.exit(f"Verbose report changed after Michigan for {request}")
        rates = verbose_rates(alone)
        expected = [federal, state, fica, fica]
        if rates != expected:
            sys.exit(f"Expected verbose rates {expected}, got {rates} for {request}")

    # The default cent stays below the 2024 wage base. The $1 detail
    # crosses it halfway, unless option 30 suppresses the marginal pass.
    for options, federal, rate, agi, fica in (
        ("0,0", "24.00", "15.30", "168600.50", "25795.81"),
        ("52,1", "24.00", "9.10", "168600.50", "25795.81"),
        ("30,1", "0.00", "0.00", "168599.50", "25795.72"),
    ):
        request = f"4,2024,0,1,0,168599.50,5,85,{options}\n"
        report = subprocess.check_output([exe], input=header + request, text=True)
        rates = verbose_rates(report)
        detail = [line.split()[-2:] for line in report.splitlines()
                  if line.strip().startswith(("10. Federal AGI", "29. FICA"))]
        expected = [["168599.50", agi], ["25795.72", fica]]
        if rates != [federal, "0.00", rate, rate] or detail != expected:
            sys.exit(f"Unexpected verbose rates {rates} or AGI/FICA {detail} for {request}")

    batch = ("year,mstat,page,depx,dep13,dep17,dep18,pwages,idtl\n"
             "2025,1,40,14,14,14,14,24000,5\n")
    report = subprocess.check_output([exe], input=batch, text=True)
    # Ten age slots, but all fourteen dependents count for the credits.
    expected = ("7. Dependent Ages " + "0 " * 10 + "Birth years " + "2025 " * 10
                + "8. #deps for CCC/CTC/EIC: 14 14 14")
    if expected not in " ".join(report.split()) or "Basic Output" not in report:
        sys.exit(f"Unexpected dependent ages for:\n{batch}{report}")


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
    args = [a for a in sys.argv[1:] if a not in ("--update", "--inputs-only")]
    update = "--update" in sys.argv
    exe = os.path.abspath(args[0] if args else os.path.join(ROOT, "build", "taxsim"))
    check_federal_year(exe)
    check_options(exe)
    check_get(exe)
    check_state_year(exe)
    check_dependent_counts(exe)
    check_statefip(exe)
    check_all_state_ficar(exe)
    check_verbose(exe)
    check_combined_wages(exe)
    if "--inputs-only" in sys.argv:
        return
    check_credit_counts(exe)
    check_eitc(exe)
    changed, agree, total = [], 0, 0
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
