"""Targeted: a family of 5 or 10 children, then a smaller family, header with depx only. All states, years, statuses."""
import sys, random, collections, json
sys.path.insert(0, "tests"); import row_order as r
from concurrent.futures import ProcessPoolExecutor
exe, out = sys.argv[1:3]
def job(year):
    rng = random.Random(year); H = collections.defaultdict(list); n = 0; rows = []
    for state in (range(52) if year >= 1977 else [0]):
        for m in r.STATUSES:
            for i in range(14):
                x = r.household(rng, year, m); x.pop("ages")
                if m != 8: x["depx"] = rng.choice((0, 1, 1, 2, 3))
                if x["depx"]: x["childcare"] = round(rng.choice((0, 1500, 4000, 9000)) * r.prices(year))
                if m == 5: x["depx"] = max(1, x["depx"])
                n += 1; rows.append(dict(x, taxsimid=n, year=year, state=state, mstat=m, idtl=2))
    big = dict(taxsimid=999999, year=year, state=0, mstat=1, page=40, pwages=9000, depx=10, idtl=2); small = dict(big, depx=0)
    def go(before):
        return r.answers(r.run(exe, "depx", [y for x in rows for y in (r.line("depx", before), r.line("depx", x))]))
    a, b = go(small), go(big)
    f = r.answers(r.run(exe, "depx", [r.line("depx", x) for x in rows[:1]]))
    return [(year, x, r.changed(a.get(x["taxsimid"]), b.get(x["taxsimid"]))) for x in rows if a.get(x["taxsimid"]) != b.get(x["taxsimid"])], len(rows), len(a)
if __name__ == "__main__":
    C = collections.defaultdict(list); N = A = 0
    with ProcessPoolExecutor(4) as pool:
        for d, n, a in pool.map(job, range(1960, 2026)):
            N += n; A += a
            for y, x, c in d: C[x["state"]].append((y, x, c))
    print(N, "rows", A, "answers, differing", sum(map(len, C.values())))
    with open(out + "/leak.jsonl", "w") as f:
        for s, L in sorted(C.items()):
            size = lambda t: max([abs(float(t[2][k][0]) - float(t[2][k][1])) for k in ("siitax", "fiitax") if k in t[2]] or [0]); L.sort(key=size, reverse=True)
            print(s, len(L), "years", sorted({y for y, _, _ in L}), "statuses", sorted({x["mstat"] for _, x, _ in L}), "columns", dict(collections.Counter(k for *_, c in L for k in c)), "largest", round(size(L[0]), 2))
            for t in L[:3]: print("   ", {k: v for k, v in t[1].items() if v}, t[2])
            for t in L: print(json.dumps(t), file=f)
