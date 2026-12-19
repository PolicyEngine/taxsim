# Virginia 1989 tax reform credit · #433 item 1

All seven issue rows match. The patch alone matches **5,148 of 6,000** Virginia returns under the assumptions below. With #345 it matches **6,000 of 6,000**, with none farther from the reference. Main's deduction fallback leaves 215 itemizers farther away on this patch alone. All 3,000 controls are unchanged. Built on main at 1c9c611.

## Authority

Former Va. Code §58.1-335, 1989 Acts ch. 590 (HB 1417), applies beginning January 1, 1989 per the [Department’s 1989 digest](https://www.tax.virginia.gov/laws-rules-decisions/legislative-summaries/89-211). [1990 Acts ch. 875, repeal note](https://law.lis.virginia.gov/vacode/title58.1/chapter3/section58.1-335/) ends it for years beginning January 1, 1990. The [1990 digest](https://www.tax.virginia.gov/laws-rules-decisions/legislative-summaries/90-233) confirms it preserved 1989.

The Department’s [withdrawal notice](https://register.dls.virginia.gov/vol07/iss14/v07i14.pdf#page=56) appeared April 8, 1991. [Proposed VR 630-2-335](https://register.dls.virginia.gov/vol06/iss06/v06i06.pdf#page=61), 6:6 Va. Reg. 884–887, Dec. 18, 1989, supplies the specific interpretations. §1 excludes the extra age and blindness exemptions. §3 A counts each started $1,000 and uses combined Virginia AGI for both forms of married filing together. §3 E limits the credit to liability, excludes dependent filers and those below filing limits, and puts it first. §4 allocates each spouse’s credit according to the exemptions that spouse claims.

I could not locate the enacted text of HB 1417, the 1989 Form 760 or its instructions in LIS, the Library of Virginia, Virginia Tax, NBER’s historical forms, Internet Archive, Google Books or HathiTrust. The proposal addresses all four questions but did not become final. The Act's schedule and dates are corroborated by Virginia Tax. The original $22.50 future schedule never took effect.

### Reference prepared before editing the Fortran

I wrote a separate decimal calculation using [§58.1-320](https://law.lis.virginia.gov/vacode/title58.1/chapter3/section58.1-320/) and the dated provisions of [§§58.1-321 and 322, 2004 Sp. Sess. I ch. 3](https://legacylis.virginia.gov/cgi-bin/legp604.exe?042+ful+CHAP0003) and [1996 ch. 401](https://legacylis.virginia.gov/cgi-bin/legp604.exe?961+ful+CHAP0401). [1987 Acts ch. 9 (HB 1119), summarized in Virginia Tax Bulletin 87-3](https://www.tax.virginia.gov/laws-rules-decisions/tax-bulletins/87-3), gives the effective years for the 1988–90 brackets, deductions, and exemptions. The $800 exemption starts in 1988. Joint standard deduction is $2,700 in 1988, $5,000 from 1989. Single and separate deductions are $3,000 and $2,500 from 1989. I used each build’s federal election, excluding state income tax from itemized deductions. I used $5,000/$4,000/$8,000 filing thresholds for single/separate/married. [§58.1-324(C)](https://law.lis.virginia.gov/vacode/title58.1/chapter3/section58.1-324/) and [VR 630-2-324 B](https://law.lis.virginia.gov/admincode/title23/agency10/chapter110/section170/) effective 1985 permit agreed splits. As in #345, I split shared deductions in proportion to income, kept each personal exemption with its owner and assigned dependents to the primary. I took the lower of net joint tax and the sum of the spouses’ net taxes.

For taxable income x, sum 2% of positive x, 1% of the excess over $3,000, 2% over $5,000 and 0.75% above $15,000/$16,000/$17,000 in 1988/89/90. For 1989 only, the amount per ordinary exemption is the count of inclusive $1,000 ceilings still covering income from $34,000 through $68,000 for couples. Count twice each ceiling from $17,000 through $33,000 plus once at $34,000 otherwise. Cap at each tax. No monetary rounding before CSV display. The proposal’s §3 B example 3 gives $605 − $31 = $574 at $18,500, matching the calculation. Example 1 gives $441 before credit at $15,200 where §58.1-320 gives $440. I used the statute’s continuous rates as in #433.

The 6,000 cases use 600 distinct amounts from $0 to $90,000 and ten profiles. They cover ±$1 around every $1,000 from $17k to $68k, the filing limits and tax caps, singles, separate, dependents, one- and two-earner couples and forced mortgage itemization. For ages 64–66 I use $20,000+ of wages or $3,000 of qualifying retirement income on top of lower wages. This isolates the exemption from the separate retirement credit under [1989 Special Session II ch. 3](https://www.tax.virginia.gov/laws-rules-decisions/legislative-summaries/89-211) and [former VR 630-2-330](https://register.dls.virginia.gov/vol23/iss08/v23i08.pdf#page=83).

## Changes

* The 1989 branch at [47va.for lines 156–179](../src/47va.for#L156) removes the $0.001 dividend before computing liability and testing thresholds unless option 49=12 has already removed it. It keeps real dividends. Two AGI corrections prevent the missing credit from masking other errors. [1999 Acts ch. 588](https://legacylis.virginia.gov/cgi-bin/legp604.exe?991+ful+CHAP0588) first allowed the unemployment subtraction for 2000 at the earliest. [1989 Special Session II ch. 3](https://www.tax.virginia.gov/laws-rules-decisions/rulings-tax-commissioner/89-208) requires age 55 to subtract retirement income. I assume the eligible spouse receives the pension where TAXSIM supplies only a household amount. See rows 32, 41, 44, 45.
* [Lines 372–407](../src/47va.for#L372) use Virginia AGI after subtractions. The $35 per ordinary exemption falls by $2 per started $1,000 above $17,000 single/separate or $1 above $34,000 joint/combined. The allowance for binary addition error is 64 × epsilon × the sum of the absolute values of the underlying inputs. No dollar rounding. §3 A's $1 single or $2 married minimum is the smallest scheduled credit. §3 E separately caps what can be used at tax.
* [Lines 408–471](../src/47va.for#L408) apply separate caps on the combined calculation. The tax computation keeps each spouse's wages, business income (`psemp`, `ssemp`, `pbusinc`, `sbusinc`, `pprofinc`, `sprofinc`), specified unemployment and personal and age exemptions. Household-only other income splits evenly. Each spouse keeps the unemployment reported in `pui` or `sui`, whether or not the file names both columns. Any balance of `ui` that neither column identifies splits equally. I assigned dependents to the primary and included child care in the shared deduction. With the old business split (#433 item 2), 28 marginal probes failed. For wages $20,000/$2,000 and a $0.001 primary business increase, the incorrect split gave 2.96% instead of 4.90% after credit. These changes apply throughout 1989, including above the cutoff, to avoid introducing a second change at $68,000. No new program units.
* [Lines 456–467](../src/47va.for#L456) compare joint and combined tax **after** this credit. Row 25 limits the spouse to $14.91. Row 26 has $523.50 combined before credits and $477.50 after, losing to $540 − $70 = $470 joint. [Lines 444–447, 463–466, 508 and 542](../src/47va.for#L444) include reform in total credits (`v40`) and restrict the later age credit in some cases where only one spouse qualifies. The household calculation still permits credit against the wrong spouse’s tax when both spouses are at least 62. See [former VR 630-2-330 B–C](https://register.dls.virginia.gov/vol23/iss08/v23i08.pdf#page=83) and its [effective date](https://law.lis.virginia.gov/admincode/title23/agency10/chapter110/section200/). Row 43 has only a younger earner. Row 42 retains the $2,400 care deduction for one five-year-old under §58.1-322 D 3 and [1989 Form 2441](https://www.irs.gov/pub/irs-prior/f2441--1989.pdf).

Of the 3,435 changed state taxes in the main comparison, 179 involved no reform credit used on this patch. These include the filing exclusion and changes to the spouses’ tax calculation. Two examples above the credit cutoff show the effect of splitting exemptions and assigning business income. Both couples are aged 40 without dependents.

| Income | Main | Patch | #345 | Both | Reference |
|---|---:|---:|---:|---:|---:|
| Wages $69,000 / $2,000 | 3,384.97 | 3,413.28 | 3,413.28 | 3,413.28 | 3,413.28 |
| Primary self-employment $73,000 | 3,318.00 | 3,568.00 | 3,318.00 | 3,568.00 | 3,568.00 |

## New cases and expected rows

[Case file](../tests/cases/va-1989-tax-reform-credit.csv) and [expected output](../tests/expected/va-1989-tax-reform-credit.csv). Dollars below are state tax except the final column. The first seven of the 47 cases are the issue inputs. Each new expected row matches the independent tax and credit calculation. The two patched executables also agree in every output field for these rows. No existing snapshots changed. I generated only the new expected file from the default build and did not run `--update`. The CSV interface lacks a blindness field. §1 excludes that extra exemption.

| Row | Case | Main | This change | #345 | Both | Law | Credit used |
|---:|---|---:|---:|---:|---:|---:|---:|
| 1 | #433 row 1 | 430.00 | 395.00 | 430.00 | 395.00 | 395.00 | 35.00 |
| 2 | #433 row 2 | 530.00 | 495.00 | 530.00 | 495.00 | 495.00 | 35.00 |
| 3 | #433 row 3 | 969.00 | 950.00 | 969.00 | 950.00 | 950.00 | 19.00 |
| 4 | #433 row 4 | 1,995.50 | 1,957.50 | 1,995.50 | 1,957.50 | 1,957.50 | 38.00 |
| 5 | #433 row 5 | 830.00 | 690.00 | 830.00 | 690.00 | 690.00 | 140.00 |
| 6 | #433 row 6 | 1,831.50 | 1,831.50 | 1,831.50 | 1,831.50 | 1,831.50 | 0.00 |
| 7 | #433 row 7 | 3,720.50 | 3,720.50 | 3,720.50 | 3,720.50 | 3,720.50 | 0.00 |
| 8 | Single | 530.05 | 497.05 | 530.05 | 497.05 | 497.05 | 33.00 |
| 9 | Single | 1,486.50 | 1,485.50 | 1,486.50 | 1,485.50 | 1,485.50 | 1.00 |
| 10 | Single | 1,486.56 | 1,486.56 | 1,486.56 | 1,486.56 | 1,486.56 | 0.00 |
| 11 | Married filing separately | 555.00 | 520.00 | 555.00 | 520.00 | 520.00 | 35.00 |
| 12 | Married filing separately | 555.05 | 522.05 | 555.05 | 522.05 | 522.05 | 33.00 |
| 13 | Married filing separately | 1,515.25 | 1,514.25 | 1,515.25 | 1,514.25 | 1,514.25 | 1.00 |
| 14 | Married filing separately | 1,515.31 | 1,515.31 | 1,515.31 | 1,515.31 | 1,515.31 | 0.00 |
| 15 | One earner, joint | 1,325.50 | 1,255.50 | 1,325.50 | 1,255.50 | 1,255.50 | 70.00 |
| 16 | One earner, joint | 1,325.56 | 1,257.56 | 1,325.56 | 1,257.56 | 1,257.56 | 68.00 |
| 17 | One earner, joint | 3,280.50 | 3,278.50 | 3,280.50 | 3,278.50 | 3,278.50 | 2.00 |
| 18 | One earner, joint | 3,280.56 | 3,280.56 | 3,280.56 | 3,280.56 | 3,280.56 | 0.00 |
| 19 | Two earners, combined | 1,110.00 | 1,040.00 | 1,110.00 | 1,040.00 | 1,040.00 | 70.00 |
| 20 | Two earners, combined | 1,110.05 | 1,042.05 | 1,110.05 | 1,042.05 | 1,042.05 | 68.00 |
| 21 | Two earners, combined | 3,030.50 | 3,028.50 | 3,030.50 | 3,028.50 | 3,028.50 | 2.00 |
| 22 | Two earners, combined | 3,030.56 | 3,030.56 | 3,030.56 | 3,030.56 | 3,030.56 | 0.00 |
| 23 | Single, $35 capped at tax | 28.00 | 0.00 | 28.00 | 0.00 | 0.00 | 28.00 |
| 24 | Joint, $105 capped at tax | 93.00 | 0.00 | 93.00 | 0.00 | 0.00 | 93.00 |
| 25 | Combined, spouse uses only $14.91 | 598.00 | 567.73 | 617.64 | 567.73 | 567.73 | 49.91 |
| 26 | Joint beats combined after the separate caps | 503.82 | 470.00 | 523.50 | 470.00 | 470.00 | 70.00 |
| 27 | No credit for the extra age exemption | 923.00 | 904.00 | 923.00 | 904.00 | 904.00 | 19.00 |
| 28 | Dependent filer | 470.00 | 470.00 | 470.00 | 470.00 | 470.00 | 0.00 |
| 29 | Below the filing exclusion | 22.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 |
| 30 | Two started thousands | 605.00 | 574.00 | 605.00 | 574.00 | 574.00 | 31.00 |
| 31 | Mixed income at the single cutoff | 1,486.50 | 1,485.50 | 1,486.50 | 1,485.50 | 1,485.50 | 1.00 |
| 32 | Taxable unemployment counts in 1989 | 530.00 | 652.50 | 530.00 | 652.50 | 652.50 | 29.00 |
| 33 | No synthetic dividend after option 49 | 530.00 | 497.00 | 530.00 | 497.00 | 497.00 | 33.00 |
| 34 | Marginal step lands on the $35 cap | 35.00 | 0.00 | 35.00 | 0.00 | 0.00 | 35.00 |
| 35 | Before enactment | 1,025.00 | 1,025.00 | 1,025.00 | 1,025.00 | 1,025.00 | 0.00 |
| 36 | After repeal | 910.00 | 910.00 | 910.00 | 910.00 | 910.00 | 0.00 |
| 37 | Primary claims the dependent and earns the profit | 510.41 | 492.73 | 519.68 | 492.73 | 492.73 | 84.91 |
| 38 | Spouse earns only business income | 619.00 | 567.73 | 640.00 | 567.73 | 567.73 | 49.91 |
| 39 | Credit makes the federal standard trial cheaper | 430.00 | 395.00 | 430.00 | 395.00 | 395.00 | 35.00 |
| 40 | Two ordinary exemptions and two dependents | 1,811.50 | 1,735.50 | 1,811.50 | 1,735.50 | 1,735.50 | 76.00 |
| 41 | Subtract qualifying retirement income before applying the bands | 530.00 | 495.00 | 530.00 | 495.00 | 495.00 | 35.00 |
| 42 | Combined tax includes $2,400 for child care | 750.00 | 645.00 | 750.00 | 645.00 | 645.00 | 105.00 |
| 43 | The older spouse has no tax against which to take an age credit | 310.60 | 280.00 | 310.60 | 280.00 | 280.00 | 70.00 |
| 44 | Under 55, so the pension counts in AGI | 530.00 | 547.00 | 530.00 | 547.00 | 547.00 | 33.00 |
| 45 | Only the spouse receives unemployment | 540.00 | 567.73 | 540.00 | 567.73 | 567.73 | 49.91 |
| 46 | Spouse earns business and professional profit | 619.00 | 567.73 | 640.00 | 567.73 | 567.73 | 49.91 |
| 47 | Primary earns business and professional profit | 510.41 | 492.73 | 519.68 | 492.73 | 492.73 | 84.91 |

## Comparison with the independent calculation

I compared against the supplied main (bf7140c) and #345 (32d387d) binaries. I used `-finit-local-zero` for both comparison builds. I extracted 32d387d with `git archive` into T and applied the 47va.for changes by hand, retaining its equivalent filing threshold, deduction and exemption logic. The two **Farther** columns compare the patch to main and both to #345. Exact means the reported state tax is within half a cent of the unrounded calculation, allowing for floating-point noise. The federal election is observed per build (`v17`). No federal liability is part of that independent reference.

| Profile (600 each) | Main exact | This change exact | Farther | #345 exact | Both exact | Farther |
|---|---:|---:|---:|---:|---:|---:|
| Single | 230 | 444 | 0 | 390 | 600 | 0 |
| Separate, 0–1 dependents | 168 | 380 | 0 | 388 | 600 | 0 |
| Single, 2 dependents | 387 | 592 | 0 | 395 | 600 | 0 |
| One earner, 1 dependent | 153 | 600 | 0 | 154 | 600 | 0 |
| Equal or near-equal pay | 150 | 600 | 0 | 154 | 600 | 0 |
| 2:1 pay, 2 dependents | 156 | 600 | 0 | 156 | 600 | 0 |
| Second earns up to $2,000 | 46 | 600 | 0 | 154 | 600 | 0 |
| Single itemizer | 277 | 409 | 68 | 400 | 600 | 0 |
| Married itemizer | 108 | 417 | 147 | 162 | 600 | 0 |
| Ages 64–66 | 297 | 506 | 0 | 391 | 600 | 0 |
| **Total** | 1972 | 5148 | 215 | 2744 | 6000 | 0 |

State tax changed on 3,435 returns relative to main and 3,306 relative to #345. The patch brought 3,183 closer and left 215 farther. The combination brought 3,256 closer and left none farther. The rest had unchanged distance under the display tolerance. See the final section for all 215.

The controls are a build-to-build comparison of all output values. Among 1,500 Virginia returns in 1988, 1990, 2001, 2017, 2019, 2021, 2024 and 2025, and 1,500 returns in the other 50 jurisdictions including 1989, there were zero changes in either pair.

<details><summary>Independent calculation and input generator</summary>

This Python excerpt reproduces the household reference for the chosen profiles. Pass `item=True` when the build reports positive federal itemized deductions in `v17`. For the 6,000 panel returns the four builds chose the same election. The generator also gives the controls, which were compared between builds only. The calculation is limited to the inputs and retirement assumptions described above.

```python
"""Independent resident Virginia law for selected 1988-90 samples, before any TAXSIM patch."""
from decimal import Decimal as D
from typing import NamedTuple
Z=D(0)
def dec(a): return D(str(a))
class Result(NamedTuple):
    gross:D
    credit:D
    net:D
    path:str
def brackets(x,year):
    # §58.1-320, 1987 Acts c.9. Continuous marginal schedule.
    top = {1988:15000, 1989:16000, 1990:17000}[year]
    return (2*max(0,x)+max(0,x-3000)+2*max(0,x-5000)+D('.75')*max(0,x-top))/100
def unit(income,married,year):
    # Virginia Acts 1989 c.590, 1990 c.875, proposed VR 630-2-335 §3 A.
    # Sum surviving dollar steps, testing each inclusive dollar limit.
    if year!=1989: return 0
    if married: return sum(income<=end for end in range(34000,68001,1000))
    return sum(2*(income<=end) for end in range(17000,34000,1000))+(income<=34000)
def ref(r,item=None,refund=False):
    # Limited to sample inputs. No care expenses unless specified.
    a=lambda k:dec(r.get(k,0))
    year=int(r['year'])
    m=int(r['mstat'])
    married=m==2
    n=int(a('depx'))
    p=a('pwages')+a('psemp')+a('pbusinc')+a('pprofinc')
    s=a('swages')+a('ssemp')+a('sbusinc')+a('sprofinc')
    other=sum(a(k) for k in ('dividends','intrec','stcg','ltcg','otherprop','nonprop'))
    if refund: other-=a('nonprop') # §58.1-322(C)(5)
    # §58.1-322 C 22 (1999 Acts ch. 588) unavailable in 1989.
    p+=a('pui')
    s+=a('sui')
    other+=max(0,a('ui')-a('pui')-a('sui'))
    # Social Security is excluded. For ages 62-66 use earned income
    # >=20k, or $3000 qualifying retirement, excluding a separate age credit.
    if a('pensions'):
        if max(a('page'),a('sage'))<55:p+=a('pensions')
        else:assert 2000<a('pensions')<=16000
    assert a('page')<62 or p>=20000 or a('pensions')>2000
    assert a('sage')<62 or s>=20000 or (s==0 and not other and p>0) # VR 630-2-330 B
    if married:
        p+=other/2
        s+=other/2
    else: p+=other
    income=p+s
    # §§58.1-321,322(D), 1987 ch.9; 1989 proposal §3 E
    if income < {2:8000,6:4000}.get(m,5000):return Result(Z,Z,Z,'excluded')
    std={2:5000,6:2500}.get(m,3000) if year>=1989 else (1350 if m==6 else 2700)
    if item is None: item=r.get('opt1')==51 and r.get('opt1v')==2
    ded=(a('mortgage')+a('proptax') if item else D(std))+a('allowedcare')+a('childcare')
    pc=(m!=8)+n
    sc=int(married)
    px=800*(pc+(a('page')>=65))
    sx=800*(sc+(a('sage')>=65))
    u=unit(income,married,year) if m!=8 else 0
    def trial(taxes,base,path):
        gross=sum(taxes)
        used=sum(min(t,u*b) for t,b in zip(taxes,base))
        return Result(gross,used,gross-used,path)
    j=trial([brackets(income-ded-px-sx,year)],[pc+sc],'joint' if married else 'individual')
    if not married: return j
    # §58.1-324 C, VR 630-2-324 B, proposed VR 630-2-335 §4.
    # By agreement split nonbusiness deductions by income, dependents on primary.
    c=trial([brackets(p-p*ded/income-px,year),brackets(s-s*ded/income-sx,year)],[pc,sc],'combined')
    return min(j,c,key=lambda z:z.net)

def make(p,m=1,s=0,n=0,age=40,sage=40,**kw):
    r=dict(year=1989,state=47,mstat=m,page=age,sage=sage if m==2 else 0,depx=n,pwages=p,swages=s,idtl=2)
    r.update(kw)
    return r
def samples():
    ends=[4000,5000,5050,5550,8000,10100,*range(17000,68001,1000)]
    values=[a+b for a in ends for b in (-1,0,1)]
    values+= [0,90000]
    for i in range(700):
        x=((i*937+741)%22499)*4
        if x not in values: values.append(x)
        if len(values)==600:break
    assert len(set(values))==600
    for x in values:
        a=64+x%3
        item=dict(opt1=51,opt1v=2)
        yield make(x)
        yield make(x,m=6,n=x%2)
        yield make(x,n=2)
        yield make(x,m=2,n=1)
        yield make(x//2,2,x-x//2)
        yield make(x-x//3,2,x//3,2)
        yield make(x-min(x//5,2000),2,min(x//5,2000),n=0 if x else 3)
        yield make(x,mortgage=[900,3750,8200][x%3],n=x%2,**item)
        yield make(x-x//4,2,x//4,x%2,mortgage=[1250,6250,9400][x%3],**item)
        yield make(x,age=a,n=x%2,pensions=3000 if x<20000 else 0)
def controls():
    for i in range(3000):
        x=(i*937)%90001
        m=[1,2,6][i%3]
        yr=([1988,1990,2001,2017,2019,2021,2024,2025][i%8] if i<1500 else [1989,1994,2008,2018,2021,2025][i%6])
        state=47 if i<1500 else [s for s in range(1,52) if s!=47][i%50]
        yield make(x,m,x//4 if m==2 else 0,i%4,40+i%27,45,year=yr,state=state,mortgage=5000*(i%2))
```

</details>

### Repeated checks

* 2,672 option checks on 167 inputs including the seven issue profiles. Tested 49 with 8, 11, 12, 14, 17, 20, 21, 79 and 82, then 86=1, 89=1, 30=1, 51=3 and 27=0/1/2. No deviations in tax before credits, credit or net tax on either patched build. For 89 the CSV field reports a different quantity. I checked `staxbc` and `v40` directly and verified the substituted field. Option 30 suppresses marginal rates.
* Federal results are comparisons between builds. In the main sample, 651 federal taxes changed versus main, 626 versus #345. No election switches within either pair. Repeating all 6,000 with option 51=1 to isolate the [standard trial](../src/tcalc.for#L36) changed 3,415 / 3,275 state taxes and **zero** federal taxes or elections.
* Row 39 checks a federal switch. The [1989 standard deduction](https://www.irs.gov/pub/irs-prior/i1040--1989.pdf#page=17) for a single filer is $3,100. Under main, $2,685 interest + $430 state tax clears it. The credit leaves only $3,080 on the forced itemized trial. With $3,000 or $4,000 interest the default remains itemized and federal tax rises $5.25. The following cells give federal / Virginia tax at $2,685 interest.

| Option 51 | Main | Patch | #345 | Both |
|---|---:|---:|---:|---:|
| Default | 1482.75 / 430 | 1485 / 395 | 1485 / 430 | 1485 / 395 |
| 1 | 1485 / 430 | 1485 / 395 | 1485 / 430 | 1485 / 395 |
| 2 | 1482.75 / 430 | 1488 / 395 | 1480.39 / 445.75 | 1485.64 / 410.75 |
| 3 | 1482.75 / 430 | 1485 / 395 | 1480.39 / 445.75 | 1485 / 395 |

### Cents and marginal rates

Each row of this table counts inputs tested on all four executables. "Changed" counts differences in `siitax` within each pair of builds. I also compared the patched results against the independent calculation. No unexplained changes remained.

| Sweep | Inputs | Changed vs main | Changed vs #345 | Reference failures, patch / both |
|---|---:|---:|---:|---:|
| Wage and self-employment cents | 26,000 | 25,063 | 24,464 | 0 / 0 |
| Unemployment cents and additional profiles | 15,000 | 14,551 | 14,152 | 0 / 0 |
| Business and professional income | 15,600 | 15,600 | 15,400 | 0 / 0 |
| Wages and self-employment at ages 54, 55 and 56 | 12,000 | 11,458 | 11,258 | 0 / 0 |
| Option 52 | 20,396 | 19,510 | 19,310 | 0 / 0 |

* The four one-cent sweeps total 68,600 returns. The first sweep varies primary wages and then primary self-employment from 50 cents below through 49 cents above 130 edges. There are 24 edges each for single and separate and 41 each for joint and combined. They include every started thousand and cutoff, filing limits, bracket boundaries and where liability reaches the full credit ($5,550 single, $5,050 separate, about $9,933.33 joint and $10,100 combined). The second sweep includes 13,000 unemployment changes at the same edges and another 2,000 wage and self-employment changes for couples with unequal income, dependent caps, ages, retirement and care.
* The business sweep covers the four named profit fields at 39 income levels. The age-55 sweep includes $3,000 of retirement income and 100 consecutive cents per income source at the filing line, tax cap and every single credit band. Another 120 option and marginal-rate probes check the assignments, including option 49 suppressing each business input and 89 repurposing two of them. The legal calculation gives $567.73 after $49.91 of credit for rows 38 and 46. Splitting the spouse's business income evenly had produced $570 after $70 of credit.
* I tested 5,099 returns for each step of $0.001, $0.005, $0.01 and $1, including below, at and above the edges. I used `mtr` 11, 12, 14, 17, 20, 21, 68, 70, 79, 82, 85, 86 and 91. Each reported state rate matched the difference in unrounded net tax divided by the step, expressed as a percentage and subject to [TAXSIM’s −99 to 999 output limits](../src/taxsim.for#L389). The upper limit applied on 3,513 of these probes in each patched build. I included steps crossing the credit bands. Additional checks covered 48 deduction changes with 51 and 56, 156 pension and care probes with 20 and 64, and 425 option or marginal-rate repetitions of the exact seven review inputs including child age. No failures.
* I checked net tax and credit to half a cent and rates to 0.005 percentage points, allowing 0.000005 for floating-point noise in the sweep. No continuous amount was rounded in the calculation. For the 6,000 returns, 57 main, 85 patch, 77 #345 and 108 combined outputs that passed the half-cent test differed from decimal ties-to-even rounding. The counts use distance from the unrounded liability.

### Checks run

All builds used `FC=gfortran MACOSX_DEPLOYMENT_TARGET=15.0`. The comparison flags were `-O0 -w -static-libgfortran -static-libgcc -static-libquadmath -finit-local-zero`. The temporary #345 extraction and build products were removed.

| Command | Output |
|---|---|
| `tools/build.sh` | `built build/taxsim` |
| `python3 tests/run.py` | `TOTAL: 374/460 rows agree with PolicyEngine, 86 disagree, 5218 unscored` then `Output matches tests/expected.` |
| `python3 tests/test_split.py` | `Ran 15 tests`, `OK` |
| `python3 tests/test_exchange.py` | `Ran 4 tests`, `OK` |
| `FFLAGS='-O0 -w -static-libgfortran -static-libgcc -static-libquadmath' tools/uninit_check.sh` | `No test case depends on an unset local variable.` |
| `FFLAGS='-O0 -w -fcheck=bounds' tools/build.sh build/bounds` | `built build/bounds` |
| `python3 tests/run.py build/bounds` | Same total and `Output matches tests/expected.` |
| `git diff --check` and column check on added Fortran lines | No whitespace errors or added text past column 72 |

The unset-variable runs repeated existing convergence warnings in states 11, 20 and 37. No Virginia warning appeared. The PolicyEngine total is the existing cross-model score. The new cases are regression snapshots with a separate statutory calculation.

## Inherited, not changed

### Deduction fallback and #345 integration

All **852** remaining misses in the 6,000-return comparison used federal itemization, yet matched the reference recalculated with Virginia’s standard deduction. Of these, 374 were forced itemizers and 478 elected itemization with state income tax. Main’s [larger-deduction fallback](../src/47va.for#L354) is #328. The missing credit happened to offset part of that error for 215 forced itemizers ($900 mortgage interest for singles, $1,250 for couples). The final CSV lists all 215. For example, #345 review row 107 has $14,000 income, $900 interest and $2,400 of exemptions. At $10,700 of taxable income, the tax is $405 less $105. Main applies a $3,000 deduction instead and charges $300 before credits.

| Review row | Main | Patch | #345 | Both | Reference tax |
|---|---:|---:|---:|---:|---:|
| #345 limits 17 | 2,176.50 | 2,176.50 | 2,349.00 | 2,349.00 | 2,349.00 |
| #345 round 3, 107 | 300.00 | 195.00 | 405.00 | 300.00 | 300.00 |

I checked all 151 rows of #345’s `va-itemizer-{limits,review,round3,standard}.csv` against that tree’s expected outputs. **Only 107** changes. The merge needs its case comment, expected row and `doc/va-itemizer-standard.md` lines 24–30 updated. Those files are absent from this checkout. The lower state tax reduces the federal itemized deduction by $105.

| Field | #345 | Both |
|---|---:|---:|
| fiitax | 470.25 | 486.00 |
| siitax | 405.00 | 300.00 |
| v17 | 1,305.00 | 1,200.00 |
| v18 | 6,695.00 | 6,800.00 |
| v19 | 1,004.25 | 1,020.00 |
| v28 | 1,004.25 | 1,020.00 |
| v40 | 0.00 | 105.00 |

### Other #433 findings

Items 2 and 3 outside 1989 are unchanged. Columns with pairs show `v36` / `siitax`. The last column reproduces #433’s law amounts for orientation only, with no independent 1999 or 2021 reference. Row 124 assumes $12,100 spouse income and both itemizing.

| Row | Main and patch | #345 and both | #433 state tax |
|---|---:|---:|---:|
| 101 | 39,867.61 / 1,777.39 | 33,867.61 / 1,433.38 | 1,689.89 |
| 102 | 66,633.81 / 3,364.67 | 66,633.81 / 3,368.77 | 3,316.44 |
| 124 | 56,500.00 / 2,991.25 | 60,000.00 / 3,192.50 | 2,502.50 |

```csv
taxsimid,year,state,mstat,page,sage,depx,age1,age2,pwages,swages,psemp,ssemp,childcare,mortgage,idtl,opt1,opt1v,opt2,opt2v
17,1989,47,1,40,0,2,13,12,50000,0,0,0,6000,0,2,51,2,27,2
107,1989,47,1,40,0,2,5,8,14000,0,0,0,0,900,2,51,2,0,0
101,1999,47,2,63,50,0,0,0,0,0,50000,0,0,0,2,0,0,0,0
102,1999,47,2,40,40,0,0,0,50000,0,0,25000,0,0,2,0,0,0,0
124,2021,47,6,70,0,0,0,0,62730,0,0,0,0,1000,2,51,2,27,2
```

### Ambiguous inputs

I used positive `nonprop` for taxable alimony or taxable fellowships, negative `nonprop` for allowable IRA or other adjustments and `otherprop` for taxable net passive rents, royalties or nonqualified dividends. With no owner indicated, joint returns split those amounts evenly. I tested $1,000 of each type at nine wage levels for single, joint and separate returns. Of 81 returns, 58 changed versus main, 55 versus #345. No case moved farther under these interpretations. All matched with #345. Twelve unchanged single or separate cases on main and patch have the deduction fallback. In 2021 `dep17` counts children under 18. This credit never reads it.

If positive `nonprop` is instead a federally taxable state income tax refund, Virginia subtracts it under [former §58.1-322 C 5](https://legacylis.virginia.gov/cgi-bin/legp604.exe?961+ful+CHAP0401) and [VR 630-2-322](https://register.dls.virginia.gov/vol03/iss06/v03i06.pdf#page=52). TAXSIM lacks a distinct refund input. Of 27 reinterpretations, these two move farther from the refund calculation than main because main's spouse allocation had partly offset the excess income. Neither moves farther than #345 on the combined build.

```csv
taxsimid,year,state,mstat,page,sage,pwages,nonprop,idtl
1,1989,47,2,40,40,67000,1000,2
2,1989,47,2,40,40,68000,1000,2
```

| Row | Main | Patch | #345 | Both | Taxable income interpretation | Refund interpretation |
|---|---:|---:|---:|---:|---:|---:|
| 1 | 3,263.57 | 3,278.50 | 3,280.50 | 3,278.50 | 3,278.50 | 3,219.00 |
| 2 | 3,321.04 | 3,338.00 | 3,338.00 | 3,338.00 | 3,338.00 | 3,278.50 |

### Retirement provisions

The legacy §58.1-330 calculation still uses a household amount and the age-65 count. The [retirement credit rule](https://register.dls.virginia.gov/vol23/iss08/v23i08.pdf#page=83) begins at age 62 and requires individual calculations. I could not verify the annual table. The [1989 digest](https://www.tax.virginia.gov/laws-rules-decisions/legislative-summaries/89-211) describes a choice between subtraction and age credit up to and including $2,000 of qualifying retirement income. The old routine may allow both below that amount and suppresses the credit at $2,000. The digest phases in half of the reduced subtraction above $16,000 through $40,000 for 1989. I could not verify the existing code’s $7,992 cap or the gap between $16,000 and $16,001. The reference sample isolates the reform credit from those unresolved cases.

<details><summary>All 215 itemizers farther from the reference on this change alone</summary>

The last four fields are results. The law column uses the combined build’s cent display, checked against the unrounded reference on every row.

```csv
taxsimid,year,state,mstat,page,sage,depx,pwages,swages,mortgage,idtl,opt1,opt1v,main,patch,pr345,law
108,1989,47,1,40,0,0,5550,0,900,2,51,2,35.00,0.00,85.50,50.50
148,1989,47,1,40,0,1,8001,0,900,2,51,2,72.03,2.03,145.05,75.05
178,1989,47,1,40,0,1,10101,0,900,2,51,2,145.05,75.05,250.05,180.05
179,1989,47,2,40,40,1,7576,2525,1250,2,51,2,54.02,0.00,150.17,51.92
208,1989,47,1,40,0,1,17001,0,900,2,51,2,490.05,424.05,595.05,529.05
209,1989,47,2,40,40,1,12751,4250,1250,2,51,2,278.05,179.05,444.80,339.80
228,1989,47,1,40,0,0,18000,0,900,2,51,2,580.00,547.00,687.25,654.25
229,1989,47,2,40,40,0,13500,4500,1250,2,51,2,354.50,296.50,529.75,459.75
248,1989,47,1,40,0,1,18999,0,900,2,51,2,589.95,527.95,698.69,636.69
249,1989,47,2,40,40,1,14250,4749,1250,2,51,2,362.97,263.97,534.72,429.72
298,1989,47,1,40,0,1,20001,0,900,2,51,2,640.05,586.05,756.31,702.31
299,1989,47,2,40,40,1,15001,5000,1250,2,51,2,407.05,306.55,579.80,474.80
318,1989,47,1,40,0,0,21000,0,900,2,51,2,739.00,712.00,859.75,832.75
319,1989,47,2,40,40,0,15750,5250,1250,2,51,2,488.00,426.00,664.75,594.75
338,1989,47,1,40,0,1,21999,0,900,2,51,2,750.44,700.44,871.19,821.19
339,1989,47,2,40,40,1,16500,5499,1250,2,51,2,496.96,395.97,669.72,564.72
388,1989,47,1,40,0,1,23001,0,900,2,51,2,808.06,766.06,928.81,886.81
389,1989,47,2,40,40,1,17251,5750,1250,2,51,2,542.05,441.05,714.80,609.80
408,1989,47,1,40,0,0,24000,0,900,2,51,2,911.50,890.50,1032.25,1011.25
409,1989,47,2,40,40,0,18000,6000,1250,2,51,2,623.00,561.00,801.72,731.72
428,1989,47,1,40,0,1,24999,0,900,2,51,2,922.94,884.94,1043.69,1005.69
429,1989,47,2,40,40,1,18750,6249,1250,2,51,2,631.97,530.97,809.04,704.04
478,1989,47,1,40,0,1,26001,0,900,2,51,2,980.56,950.56,1101.31,1071.31
479,1989,47,2,40,40,1,19501,6500,1250,2,51,2,677.05,576.05,864.78,759.78
498,1989,47,1,40,0,0,27000,0,900,2,51,2,1084.00,1069.00,1204.75,1189.75
499,1989,47,2,40,40,0,20250,6750,1250,2,51,2,760.00,696.00,966.34,896.34
518,1989,47,1,40,0,1,27999,0,900,2,51,2,1095.44,1069.44,1216.19,1190.19
519,1989,47,2,40,40,1,21000,6999,1250,2,51,2,769.95,665.97,975.92,870.92
568,1989,47,1,40,0,1,29001,0,900,2,51,2,1153.06,1135.06,1273.81,1255.81
569,1989,47,2,40,40,1,21751,7250,1250,2,51,2,821.56,718.06,1031.65,926.65
588,1989,47,1,40,0,0,30000,0,900,2,51,2,1256.50,1247.50,1377.25,1368.25
589,1989,47,2,40,40,0,22500,7500,1250,2,51,2,921.63,854.62,1133.22,1063.22
608,1989,47,1,40,0,1,30999,0,900,2,51,2,1267.94,1253.94,1388.69,1374.69
609,1989,47,2,40,40,1,23250,7749,1250,2,51,2,932.70,829.20,1142.79,1037.79
658,1989,47,1,40,0,1,32001,0,900,2,51,2,1325.56,1319.56,1446.31,1440.31
659,1989,47,2,40,40,1,24001,8000,1250,2,51,2,988.43,884.93,1198.53,1093.53
678,1989,47,1,40,0,0,33000,0,900,2,51,2,1429.00,1426.00,1549.75,1546.75
679,1989,47,2,40,40,0,24750,8250,1250,2,51,2,1088.50,1021.50,1300.09,1230.09
698,1989,47,1,40,0,1,33999,0,900,2,51,2,1440.44,1438.44,1561.19,1559.19
699,1989,47,2,40,40,1,25500,8499,1250,2,51,2,1099.57,996.07,1309.67,1204.67
749,1989,47,2,40,40,1,26251,8750,1250,2,51,2,1155.31,1057.81,1365.40,1266.40
769,1989,47,2,40,40,0,27000,9000,1250,2,51,2,1255.38,1192.38,1466.97,1400.97
789,1989,47,2,40,40,1,27750,9249,1250,2,51,2,1266.45,1171.95,1476.54,1380.54
839,1989,47,2,40,40,1,28501,9500,1250,2,51,2,1322.18,1233.68,1532.28,1442.28
859,1989,47,2,40,40,0,29250,9750,1250,2,51,2,1422.25,1365.25,1633.84,1573.84
879,1989,47,2,40,40,1,30000,9999,1250,2,51,2,1433.32,1347.82,1643.42,1556.42
929,1989,47,2,40,40,1,30751,10250,1250,2,51,2,1489.06,1409.56,1699.15,1618.15
949,1989,47,2,40,40,0,31500,10500,1250,2,51,2,1589.13,1538.12,1800.72,1746.72
969,1989,47,2,40,40,1,32250,10749,1250,2,51,2,1600.20,1523.70,1810.29,1732.29
1019,1989,47,2,40,40,1,33001,11000,1250,2,51,2,1655.93,1585.43,1866.03,1794.03
1039,1989,47,2,40,40,0,33750,11250,1250,2,51,2,1756.00,1711.00,1967.59,1919.59
1059,1989,47,2,40,40,1,34500,11499,1250,2,51,2,1767.07,1699.57,1977.17,1908.17
1109,1989,47,2,40,40,1,35251,11750,1250,2,51,2,1822.81,1761.31,2032.90,1969.90
1129,1989,47,2,40,40,0,36000,12000,1250,2,51,2,1922.88,1883.88,2134.47,2092.47
1149,1989,47,2,40,40,1,36750,12249,1250,2,51,2,1933.95,1875.45,2144.04,2084.04
1199,1989,47,2,40,40,1,37501,12500,1250,2,51,2,1989.68,1937.18,2199.78,2145.78
1219,1989,47,2,40,40,0,38250,12750,1250,2,51,2,2089.75,2056.75,2301.34,2265.34
1239,1989,47,2,40,40,1,39000,12999,1250,2,51,2,2100.82,2051.32,2310.92,2259.92
1289,1989,47,2,40,40,1,39751,13250,1250,2,51,2,2156.56,2113.06,2366.65,2321.65
1309,1989,47,2,40,40,0,40500,13500,1250,2,51,2,2256.63,2229.62,2468.22,2438.22
1329,1989,47,2,40,40,1,41250,13749,1250,2,51,2,2267.70,2227.20,2477.79,2435.79
1379,1989,47,2,40,40,1,42001,14000,1250,2,51,2,2323.43,2288.93,2533.53,2497.53
1399,1989,47,2,40,40,0,42750,14250,1250,2,51,2,2423.50,2402.50,2635.09,2611.09
1419,1989,47,2,40,40,1,43500,14499,1250,2,51,2,2434.57,2403.07,2644.67,2611.67
1469,1989,47,2,40,40,1,44251,14750,1250,2,51,2,2490.31,2464.81,2700.40,2673.40
1489,1989,47,2,40,40,0,45000,15000,1250,2,51,2,2590.38,2575.38,2801.97,2783.97
1509,1989,47,2,40,40,1,45750,15249,1250,2,51,2,2601.45,2578.95,2811.54,2787.54
1559,1989,47,2,40,40,1,46501,15500,1250,2,51,2,2657.18,2640.68,2867.28,2849.28
1579,1989,47,2,40,40,0,47250,15750,1250,2,51,2,2757.25,2748.25,2968.84,2956.84
1599,1989,47,2,40,40,1,48000,15999,1250,2,51,2,2768.32,2754.82,2978.42,2963.42
1649,1989,47,2,40,40,1,48751,16250,1250,2,51,2,2824.06,2816.56,3034.15,3025.15
1669,1989,47,2,40,40,0,49500,16500,1250,2,51,2,2924.13,2921.12,3135.72,3129.72
1689,1989,47,2,40,40,1,50250,16749,1250,2,51,2,2935.20,2930.70,3145.29,3139.29
1798,1989,47,1,40,0,0,14208,0,900,2,51,2,390.40,355.40,495.40,460.40
1799,1989,47,2,40,40,0,10656,3552,1250,2,51,2,193.34,140.30,364.72,294.72
1828,1989,47,1,40,0,0,25452,0,900,2,51,2,994.99,977.99,1115.74,1098.74
1829,1989,47,2,40,40,0,19089,6363,1250,2,51,2,688.34,626.34,880.24,810.24
1859,1989,47,2,40,40,0,27522,9174,1250,2,51,2,1294.09,1233.09,1505.68,1441.68
1889,1989,47,2,40,40,0,35955,11985,1250,2,51,2,1919.54,1880.54,2131.13,2089.13
1919,1989,47,2,40,40,0,44388,14796,1250,2,51,2,2544.99,2529.99,2756.58,2738.58
2028,1989,47,1,40,0,0,10416,0,900,2,51,2,200.80,165.80,305.80,270.80
2029,1989,47,2,40,40,0,7812,2604,1250,2,51,2,76.32,14.48,203.56,138.73
2058,1989,47,1,40,0,0,21660,0,900,2,51,2,776.95,751.95,897.70,872.70
2059,1989,47,2,40,40,0,16245,5415,1250,2,51,2,517.70,455.70,694.45,624.45
2088,1989,47,1,40,0,0,32904,0,900,2,51,2,1423.48,1420.48,1544.23,1541.23
2089,1989,47,2,40,40,0,24678,8226,1250,2,51,2,1083.16,1016.16,1294.75,1224.75
2119,1989,47,2,40,40,0,33111,11037,1250,2,51,2,1708.61,1663.61,1920.20,1872.20
2149,1989,47,2,40,40,0,41544,13848,1250,2,51,2,2334.06,2311.05,2545.65,2519.65
2179,1989,47,2,40,40,0,49977,16659,1250,2,51,2,2959.50,2958.50,3171.10,3167.10
2258,1989,47,1,40,0,0,6624,0,900,2,51,2,56.48,21.48,117.72,82.72
2288,1989,47,1,40,0,0,17868,0,900,2,51,2,573.40,540.40,679.66,646.66
2289,1989,47,2,40,40,0,13401,4467,1250,2,51,2,348.89,290.89,523.81,453.81
2318,1989,47,1,40,0,0,29112,0,900,2,51,2,1205.44,1196.44,1326.19,1317.19
2319,1989,47,2,40,40,0,21834,7278,1250,2,51,2,872.23,805.23,1083.82,1013.82
2349,1989,47,2,40,40,0,30267,10089,1250,2,51,2,1497.68,1444.68,1709.27,1653.27
2379,1989,47,2,40,40,0,38700,12900,1250,2,51,2,2123.13,2092.12,2334.72,2300.72
2409,1989,47,2,40,40,0,47133,15711,1250,2,51,2,2748.57,2739.57,2960.17,2948.17
2518,1989,47,1,40,0,0,14076,0,900,2,51,2,383.80,348.80,488.80,453.80
2519,1989,47,2,40,40,0,10557,3519,1250,2,51,2,187.73,135.35,359.11,289.11
2548,1989,47,1,40,0,0,25320,0,900,2,51,2,987.40,970.40,1108.15,1091.15
2549,1989,47,2,40,40,0,18990,6330,1250,2,51,2,682.40,620.40,872.89,802.89
2579,1989,47,2,40,40,0,27423,9141,1250,2,51,2,1286.75,1225.75,1498.34,1434.34
2609,1989,47,2,40,40,0,35856,11952,1250,2,51,2,1912.20,1873.20,2123.79,2081.79
2639,1989,47,2,40,40,0,44289,14763,1250,2,51,2,2537.64,2522.64,2749.24,2731.24
2748,1989,47,1,40,0,0,10284,0,900,2,51,2,194.20,159.20,299.20,264.20
2749,1989,47,2,40,40,0,7713,2571,1250,2,51,2,73.68,10.52,197.95,133.77
2778,1989,47,1,40,0,0,21528,0,900,2,51,2,769.36,744.36,890.11,865.11
2779,1989,47,2,40,40,0,16146,5382,1250,2,51,2,511.76,449.76,688.51,618.51
2808,1989,47,1,40,0,0,32772,0,900,2,51,2,1415.89,1412.89,1536.64,1533.64
2809,1989,47,2,40,40,0,24579,8193,1250,2,51,2,1075.82,1008.82,1287.41,1217.41
2839,1989,47,2,40,40,0,33012,11004,1250,2,51,2,1701.27,1656.27,1912.86,1864.86
2869,1989,47,2,40,40,0,41445,13815,1250,2,51,2,2326.71,2303.71,2538.31,2512.31
2899,1989,47,2,40,40,0,49878,16626,1250,2,51,2,2952.16,2951.16,3163.75,3159.75
2978,1989,47,1,40,0,0,6492,0,900,2,51,2,53.84,18.84,113.76,78.76
3008,1989,47,1,40,0,0,17736,0,900,2,51,2,566.80,533.80,672.07,639.07
3009,1989,47,2,40,40,0,13302,4434,1250,2,51,2,343.28,285.28,517.87,447.87
3038,1989,47,1,40,0,0,28980,0,900,2,51,2,1197.85,1186.85,1318.60,1307.60
3039,1989,47,2,40,40,0,21735,7245,1250,2,51,2,864.89,797.89,1076.48,1006.48
3069,1989,47,2,40,40,0,30168,10056,1250,2,51,2,1490.34,1437.33,1701.93,1645.93
3099,1989,47,2,40,40,0,38601,12867,1250,2,51,2,2115.78,2084.78,2327.38,2293.38
3129,1989,47,2,40,40,0,47034,15678,1250,2,51,2,2741.23,2732.23,2952.82,2940.82
3238,1989,47,1,40,0,0,13944,0,900,2,51,2,377.20,342.20,482.20,447.20
3239,1989,47,2,40,40,0,10458,3486,1250,2,51,2,182.12,130.40,353.50,283.50
3268,1989,47,1,40,0,0,25188,0,900,2,51,2,979.81,962.81,1100.56,1083.56
3269,1989,47,2,40,40,0,18891,6297,1250,2,51,2,676.46,614.46,865.55,795.55
3299,1989,47,2,40,40,0,27324,9108,1250,2,51,2,1279.41,1218.41,1491.00,1427.00
3329,1989,47,2,40,40,0,35757,11919,1250,2,51,2,1904.85,1865.85,2116.45,2074.45
3359,1989,47,2,40,40,0,44190,14730,1250,2,51,2,2530.30,2513.30,2741.89,2721.89
3468,1989,47,1,40,0,0,10152,0,900,2,51,2,187.60,152.60,292.60,257.60
3469,1989,47,2,40,40,0,7614,2538,1250,2,51,2,71.04,6.56,192.34,128.82
3498,1989,47,1,40,0,0,21396,0,900,2,51,2,761.77,736.77,882.52,857.52
3499,1989,47,2,40,40,0,16047,5349,1250,2,51,2,505.82,443.82,682.57,612.57
3528,1989,47,1,40,0,0,32640,0,900,2,51,2,1408.30,1405.30,1529.05,1526.05
3529,1989,47,2,40,40,0,24480,8160,1250,2,51,2,1068.48,1001.47,1280.07,1210.07
3559,1989,47,2,40,40,0,32913,10971,1250,2,51,2,1693.92,1646.92,1905.52,1855.52
3589,1989,47,2,40,40,0,41346,13782,1250,2,51,2,2319.37,2296.37,2530.96,2504.96
3619,1989,47,2,40,40,0,49779,16593,1250,2,51,2,2944.82,2943.82,3156.41,3152.41
3698,1989,47,1,40,0,0,6360,0,900,2,51,2,51.20,16.20,109.80,74.80
3728,1989,47,1,40,0,0,17604,0,900,2,51,2,560.20,527.20,665.20,632.20
3729,1989,47,2,40,40,0,13203,4401,1250,2,51,2,337.67,279.67,511.93,441.93
3758,1989,47,1,40,0,0,28848,0,900,2,51,2,1190.26,1179.26,1311.01,1300.01
3759,1989,47,2,40,40,0,21636,7212,1250,2,51,2,857.55,790.55,1069.14,999.14
3789,1989,47,2,40,40,0,30069,10023,1250,2,51,2,1482.99,1429.99,1694.59,1638.59
3819,1989,47,2,40,40,0,38502,12834,1250,2,51,2,2108.44,2077.44,2320.03,2286.03
3849,1989,47,2,40,40,0,46935,15645,1250,2,51,2,2733.89,2724.89,2945.48,2933.48
3958,1989,47,1,40,0,0,13812,0,900,2,51,2,370.60,335.60,475.60,440.60
3959,1989,47,2,40,40,0,10359,3453,1250,2,51,2,176.51,125.45,347.89,277.89
3988,1989,47,1,40,0,0,25056,0,900,2,51,2,972.22,955.22,1092.97,1075.97
3989,1989,47,2,40,40,0,18792,6264,1250,2,51,2,670.52,608.52,858.21,788.21
4019,1989,47,2,40,40,0,27225,9075,1250,2,51,2,1272.06,1211.06,1483.66,1419.66
4049,1989,47,2,40,40,0,35658,11886,1250,2,51,2,1897.51,1858.51,2109.10,2067.10
4079,1989,47,2,40,40,0,44091,14697,1250,2,51,2,2522.96,2505.96,2734.55,2714.55
4188,1989,47,1,40,0,0,10020,0,900,2,51,2,181.00,146.00,286.00,251.00
4189,1989,47,2,40,40,0,7515,2505,1250,2,51,2,68.40,2.60,186.73,123.88
4218,1989,47,1,40,0,0,21264,0,900,2,51,2,754.18,729.18,874.93,849.93
4219,1989,47,2,40,40,0,15948,5316,1250,2,51,2,499.88,437.88,676.63,606.63
4248,1989,47,1,40,0,0,32508,0,900,2,51,2,1400.71,1397.71,1521.46,1518.46
4249,1989,47,2,40,40,0,24381,8127,1250,2,51,2,1061.13,994.13,1272.73,1202.73
4279,1989,47,2,40,40,0,32814,10938,1250,2,51,2,1686.58,1639.58,1898.17,1848.17
4309,1989,47,2,40,40,0,41247,13749,1250,2,51,2,2312.03,2287.03,2523.62,2495.62
4339,1989,47,2,40,40,0,49680,16560,1250,2,51,2,2937.48,2936.48,3149.07,3145.07
4418,1989,47,1,40,0,0,6228,0,900,2,51,2,48.56,13.56,105.84,70.84
4448,1989,47,1,40,0,0,17472,0,900,2,51,2,553.60,520.60,658.60,625.60
4449,1989,47,2,40,40,0,13104,4368,1250,2,51,2,332.06,274.06,505.99,435.99
4478,1989,47,1,40,0,0,28716,0,900,2,51,2,1182.67,1171.67,1303.42,1292.42
4479,1989,47,2,40,40,0,21537,7179,1250,2,51,2,850.20,783.20,1061.80,991.80
4509,1989,47,2,40,40,0,29970,9990,1250,2,51,2,1475.65,1420.65,1687.24,1629.24
4539,1989,47,2,40,40,0,38403,12801,1250,2,51,2,2101.10,2070.10,2312.69,2278.69
4569,1989,47,2,40,40,0,46836,15612,1250,2,51,2,2726.55,2717.55,2938.14,2926.14
4678,1989,47,1,40,0,0,13680,0,900,2,51,2,364.00,329.00,469.00,434.00
4679,1989,47,2,40,40,0,10260,3420,1250,2,51,2,170.90,120.50,342.28,272.27
4708,1989,47,1,40,0,0,24924,0,900,2,51,2,964.63,945.63,1085.38,1066.38
4709,1989,47,2,40,40,0,18693,6231,1250,2,51,2,664.58,602.58,850.87,780.87
4739,1989,47,2,40,40,0,27126,9042,1250,2,51,2,1264.72,1203.72,1476.31,1412.31
4769,1989,47,2,40,40,0,35559,11853,1250,2,51,2,1890.17,1851.17,2101.76,2059.76
4799,1989,47,2,40,40,0,43992,14664,1250,2,51,2,2515.62,2498.61,2727.21,2707.21
4908,1989,47,1,40,0,0,9888,0,900,2,51,2,174.40,139.40,279.40,244.40
4909,1989,47,2,40,40,0,7416,2472,1250,2,51,2,65.76,0.00,181.12,118.93
4938,1989,47,1,40,0,0,21132,0,900,2,51,2,746.59,721.59,867.34,842.34
4939,1989,47,2,40,40,0,15849,5283,1250,2,51,2,493.94,431.94,670.69,600.69
4968,1989,47,1,40,0,0,32376,0,900,2,51,2,1393.12,1390.12,1513.87,1510.87
4969,1989,47,2,40,40,0,24282,8094,1250,2,51,2,1053.79,986.79,1265.38,1195.38
4999,1989,47,2,40,40,0,32715,10905,1250,2,51,2,1679.24,1632.24,1890.83,1840.83
5029,1989,47,2,40,40,0,41148,13716,1250,2,51,2,2304.69,2279.68,2516.28,2488.28
5059,1989,47,2,40,40,0,49581,16527,1250,2,51,2,2930.13,2929.13,3141.73,3137.73
5138,1989,47,1,40,0,0,6096,0,900,2,51,2,45.92,10.92,101.88,66.88
5168,1989,47,1,40,0,0,17340,0,900,2,51,2,547.00,514.00,652.00,619.00
5169,1989,47,2,40,40,0,13005,4335,1250,2,51,2,326.45,268.45,500.05,430.05
5198,1989,47,1,40,0,0,28584,0,900,2,51,2,1175.08,1164.08,1295.83,1284.83
5199,1989,47,2,40,40,0,21438,7146,1250,2,51,2,842.86,775.86,1054.45,984.45
5229,1989,47,2,40,40,0,29871,9957,1250,2,51,2,1468.31,1413.31,1679.90,1621.90
5259,1989,47,2,40,40,0,38304,12768,1250,2,51,2,2093.76,2062.76,2305.35,2271.35
5289,1989,47,2,40,40,0,46737,15579,1250,2,51,2,2719.20,2710.20,2930.80,2918.80
5398,1989,47,1,40,0,0,13548,0,900,2,51,2,357.40,322.40,462.40,427.40
5399,1989,47,2,40,40,0,10161,3387,1250,2,51,2,165.29,115.55,336.67,266.67
5428,1989,47,1,40,0,0,24792,0,900,2,51,2,957.04,938.04,1077.79,1058.79
5429,1989,47,2,40,40,0,18594,6198,1250,2,51,2,658.64,596.64,843.52,773.52
5459,1989,47,2,40,40,0,27027,9009,1250,2,51,2,1257.38,1196.38,1468.97,1404.97
5489,1989,47,2,40,40,0,35460,11820,1250,2,51,2,1882.83,1843.83,2094.42,2052.42
5519,1989,47,2,40,40,0,43893,14631,1250,2,51,2,2508.27,2491.27,2719.87,2699.87
5628,1989,47,1,40,0,0,9756,0,900,2,51,2,167.80,132.80,272.80,237.80
5629,1989,47,2,40,40,0,7317,2439,1250,2,51,2,63.12,0.00,175.51,113.97
5678,1989,47,1,40,0,0,32244,0,900,2,51,2,1385.53,1382.53,1506.28,1503.28
5679,1989,47,2,40,40,0,24183,8061,1250,2,51,2,1046.45,979.45,1258.04,1188.04
5709,1989,47,2,40,40,0,32616,10872,1250,2,51,2,1671.90,1624.89,1883.49,1833.49
5739,1989,47,2,40,40,0,41049,13683,1250,2,51,2,2297.34,2272.34,2508.94,2480.94
5769,1989,47,2,40,40,0,49482,16494,1250,2,51,2,2922.79,2919.79,3134.38,3128.38
5848,1989,47,1,40,0,0,5964,0,900,2,51,2,43.28,8.28,97.92,62.92
5878,1989,47,1,40,0,0,17208,0,900,2,51,2,540.40,507.40,645.40,612.40
5879,1989,47,2,40,40,0,12906,4302,1250,2,51,2,320.84,262.84,494.11,424.11
5908,1989,47,1,40,0,0,28452,0,900,2,51,2,1167.49,1156.49,1288.24,1277.24
5909,1989,47,2,40,40,0,21339,7113,1250,2,51,2,835.52,768.52,1047.11,977.11
5939,1989,47,2,40,40,0,29772,9924,1250,2,51,2,1460.97,1405.96,1672.56,1614.56
5969,1989,47,2,40,40,0,38205,12735,1250,2,51,2,2086.41,2053.41,2298.01,2262.01
5999,1989,47,2,40,40,0,46638,15546,1250,2,51,2,2711.86,2702.86,2923.45,2911.45
```

</details>

## Round 3: zero taxable income and partly taxable unemployment

Round 3 is the Poverty session's own edit, not a lane's.

- **Zero taxable income.** The age-credit tests compared each spouse's taxable income with exactly zero. They now use 64 × epsilon × the sum of the inputs' absolute values, deductions and exemptions included. In 9,000 couples built around zero (3,807 exactly on it), each with a wages-only twin, round 2 missed 452 and this version misses none.
- **Unemployment under option 79.** Option 79 can apply 1989 Virginia law to 2009 or 2020, when federal AGI leaves out part of unemployment. Each spouse's exclusion now comes out of that spouse's column. In 12,000 such couples, this version matches the twin with the taxable benefits as wages every time. Couples who both received 2009 benefits aren't in that count, because TAXSIM gives them one federal exclusion instead of two (#479).

The 17 rows are in [va-1989-spouse-income](../tests/cases/va-1989-spouse-income.csv).
