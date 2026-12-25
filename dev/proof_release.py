"""The December 8 release: rows without options in files of 40, against each row alone. Known faults?"""
import sys, random, collections, os
sys.path.insert(0, "tests"); import row_order as r
from concurrent.futures import ThreadPoolExecutor
exe = os.path.abspath(sys.argv[1]); C = collections.defaultdict(list)
rows = [(k, x) for s in range(1, 13) for k, x in r.made_up(s) if not x.get("opt1") and not x.get("mtr") and x["idtl"] == 2 and k == "ages"]
T = [(n, r.line(k, dict(x, taxsimid=n)), x) for n, (k, x) in enumerate(rows, 1)]; random.Random(5).shuffle(T)
def one(part):
    own = {n: r.alone((exe, "ages", [(n, t)]))[0][1] for n, t, _ in part}; part = [p for p in part if own[p[0]]]
    f, *_ = r.together((exe, "ages", [(n, t) for n, t, _ in part]))
    return [(x, own[n], f[n], [(a, b) for a, b, _ in part[:i]], (n, t)) for i, (n, t, x) in enumerate(part) if n in f and f[n] != own[n]], len(f)
total = 0
with ThreadPoolExecutor(4) as pool:
    for D, n in pool.map(one, r.chunks(T, 40)):
        total += n
        for d in D:
            x, a, b = d[:3]; c = r.changed(a, b); s, y = x["state"], x["year"]
            C["all"].append((d, c))
            if s == 8 and y < 1987: C["Delaware before 1987"].append((d, c))
            if s == 40 and "v32" in c: C["Rhode Island v32"].append((d, c))
            if s == 12 and "v40" in c: C["Hawaii v40"].append((d, c))
            if s == 47 and {"v41", "staxbc", "v40"} & set(c): C["Virginia v40 v41 staxbc"].append((d, c))
            if s == 47 and x["mstat"] == 2 and 1990 <= y <= 1999 and "siitax" in c: C["Virginia couples 1990-99 state tax"].append((d, c))
print(total, "answers")
for k, L in C.items():
    print("==", k, len(L), "years", min(d[0]["year"] for d, _ in L), max(d[0]["year"] for d, _ in L)); 
    if k == "all": print(collections.Counter(d[0]["state"] for d, _ in L)); continue
    small = None
    for d, c in L[:12]:
        q = r.shorten(exe, "ages", d[3], d[4], d[1])
        if q and (small is None or len(q) < len(small[0])): small = q, d, c
    if small:
        q, d, c = small; f, *_ = r.together((exe, "ages", q + [d[4]])); c = r.changed(d[1], f.get(d[4][0]))
        for _, t in q + [d[4]]: print("   ", ",".join(f"{a}={b}" for a, b in zip(r.HEADERS["ages"], t.split(",")) if b != "0"))
        print("   ", c)
