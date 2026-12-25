"""One time: valgrind over made-up rows, which also sees EQUIVALENCE and automatic arrays."""
import sys, subprocess, re, collections, os, random, time
from concurrent.futures import ThreadPoolExecutor
sys.path.insert(0, "tests"); import row_order as r
exe, out = sys.argv[1:3]
rows = collections.defaultdict(list)
for n, (k, x) in enumerate(y for s in range(1, 20) for y in r.made_up(700 + s)): rows[k].append((n + 1, r.line(k, dict(x, taxsimid=n + 1))))
tasks = [(k, p) for k, v in rows.items() for p in r.chunks(v, 400)]; random.Random(1).shuffle(tasks); end = time.time() + int(os.environ.get("MIN", "45")) * 60; done = [0]
def one(t):
    if time.time() > end: return ""
    k, p = t; good = [x for x in p if r.run("build/taxsim", k, [x[1]]).returncode == 0]
    text = "\n".join([",".join(r.HEADERS[k]), *[x for _, x in good], ""])
    q = subprocess.run(["valgrind", "-q", "--track-origins=yes", "--error-limit=no", "--num-callers=6", exe], input=text.encode(), stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
    done[0] += len(good); return q.stderr.decode(errors="replace")
C = collections.Counter()
with ThreadPoolExecutor(4) as pool:
    for e in pool.map(one, tasks):
        for b in re.split(r"\n==\d+== \n", e):
            f = re.findall(r"(?:at|by) 0x\w+: (\S+) \((?:in )?([^)]*)\)", b); m = re.search(r"==\d+== (\S.*)", b)
            if m: C[m[1][:70], tuple(f"{a} {c}" for a, c in f[:3]), (re.search(r"created by.*\n.*?: (.*)", b) or [0, ""])[1]] += 1
print(done[0], "rows under valgrind,", len(C), "kinds of report")
for k, v in C.most_common(200): print(v, *k, sep=" | ")
