"""Check the full draw, both passes and the gift sensitivity separately."""

from collections import Counter
from pathlib import Path
from types import SimpleNamespace

from check import audit, inputs, massachusetts, sample


def verify():
    rows = sample()
    folder = Path(__file__).parent
    people = [SimpleNamespace(**row) for row in rows]
    assert len(rows) == 5000
    assert Counter((r.year,r.state) for r in people) == {
        (year,state):500 for year in range(2021,2026) for state in (18,22)}
    assert all((r.opt1,r.opt1v,r.idtl) == (88,1,2) for r in people)
    assert sum(r.mstat == 6 for r in people) == 333
    assert sum(r.pwages+r.swages < 15000 for r in people) == 500
    assert sum(r.pwages+r.swages > 250000 for r in people) == 500
    assert sum(min(r.pbusinc,r.ltcg,r.stcg) < 0 for r in people) == 625
    assert sum(sum(map(bool,(r.pensions,r.gssi,r.ui,r.pbusinc))) >= 2
               for r in people) == 625
    assert sum(bool(r.mortgage >= 36000 and r.charcash and r.proptax)
               for r in people) == 1667
    assert inputs(rows) == (folder / "returns.csv").read_text()
    print("Draw, quotas and complete input passed")

    results = list(audit(rows))
    assert inputs(results) == (folder / "differences.csv").read_text()
    expected = [(493,500),(458,500),(497,500),(469,500),(497,500),
                (370,414),(496,500),(447,500),(499,500),(439,498)]
    for i, counts in enumerate(expected):
        block = results[i*500:(i+1)*500]
        assert tuple(sum(abs(x[key]) <= 5 for x in block)
                     for key in ("initial_gap","form_gap")) == counts
    print("Both calculations and all ten counts passed")

    # Sensitivity only, src/22ma.for matax22 lines 1391–1438.
    gaps = []
    for r,x in zip(people,results,strict=True):
        if abs(x["form_gap"]) <= 5:
            continue
        assert r.state == 22 and r.intrec and r.charcash
        room = r.pwages+r.swages+r.pbusinc+r.ui+r.pensions
        room -= min(2000,.0765*r.pwages+.153*.9235*max(0,r.pbusinc))
        room -= min(2000,.0765*r.swages)+min(r.rentpaid/2,2000 if r.mstat == 6 else 4000)
        if r.mstat == 6:
            room -= 4400+700*(r.page >= 65)+1000*r.depx
        bank = min(r.intrec,100*(1+(r.mstat == 2))) if r.year == 2023 else 0
        gift = max(0,min(room,r.charcash,.6*x["agi"])-bank)
        trial = SimpleNamespace(**(vars(r) | {"charcash":gift}))
        federal = SimpleNamespace(v10=x["agi"],v25=x["eitc"])
        gaps.append(abs(x["siitax"]+x["rebate"]-massachusetts(trial,federal,True)))
    assert len(gaps) == 88 and max(gaps) <= 5
    print("Gift sensitivity passed",len(gaps),max(gaps))


if __name__ == "__main__":
    verify()
