"""Targeted: a family of 5 or 10 children, then a smaller family, header with depx only. All states, years, statuses."""
import sys, random, collections, json
sys.path.insert(0, "tests"); import row_order as r
from concurrent.futures import ProcessPoolExecutor
exe, out = sys.argv[1:3]; OPT = len(sys.argv) > 3
def job(year):
    rng = random.Random(year + 7000 * OPT); H = collections.defaultdict(list); n = 0; rows = []
    for state in (range(52) if year >= 1977 else [0]):
        for m in r.STATUSES:
            for i in range(40):
                x = r.household(rng, year, m); x.pop("ages")
                if m != 8: x["depx"] = rng.choice((0, 1, 1, 2, 3))
                if x["depx"]: x["childcare"] = round(rng.choice((0, 1500, 4000, 9000)) * r.prices(year))
                if m == 5: x["depx"] = max(1, x["depx"])
                n += 1; o = {}
                if OPT and i % 2:
                    k = rng.choice((30, 49, 51, 79, 88)); v = {30: 1, 88: 1, 49: rng.choice((8, 11, 12, 14, 17, 56, 64)), 51: rng.choice((1, 2, 3))}.get(k)
                    if k == 79:
                        v = rng.randint(1977 if year >= 1977 else year, 2025) - year
                        if year < 1977 <= year + v: o["state"] = rng.randint(1, 51)
                    o.update(opt1=k, opt1v=v)
                rows.append({**x, "taxsimid": n, "year": year, "state": state, "mstat": m, "idtl": 2, **o})
    big = dict(taxsimid=999999, year=year, state=0, mstat=1, page=40, pwages=9000, depx=10, idtl=2); rows.sort(key=lambda x: x["depx"])  # in this order no slot is left over
    def go(before):
        return r.answers(r.run(exe, "depx", [r.line("depx", x) for x in before + rows]))
    a, b = go([]), go([big])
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
