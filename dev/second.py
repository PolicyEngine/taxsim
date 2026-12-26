"""second.py OUT NAME...: for the faults that got past, the older check of the build job, and one more kind of header in both new checks."""
import os, re, shutil, subprocess, sys
from pathlib import Path
from planted import X
R = Path(__file__).resolve().parent.parent; O = Path(sys.argv[1]).resolve(); W = Path('/tmp/f'); W.mkdir(exist_ok=True); os.environ.update(FC='gfortran', FFLAGS='-O0 -w -static')
def more(d):
    """A fourth kind of header, without pui, sui, dep6, dep17 and dep18. The household has ui."""
    p = d / 'tests/row_order.py'; s = p.read_text()
    def one(a, b):
        nonlocal s; assert s.count(a) == 1, a; s = s.replace(a, b)
    one('HEADERS = {"ages": BASE + AGES, "counts": BASE + COUNTS, "depx": BASE}', 'HEADERS = {"ages": BASE + AGES, "counts": BASE + COUNTS, "depx": BASE,\n           "few": [x for x in BASE if x not in ("pui", "sui")] + ["dep13"]}')
    one('                    kind = rng.choice(("ages",) * 4 + ("counts", "depx"))', '                    kind = rng.choice(("ages",) * 3 + ("few", "counts", "depx"))')
    one('                    elif kind == "counts":', '                    elif kind in ("counts", "few"):\n                        if kind == "few":\n                            row["ui"] = round(row.get("ui", 0) + row.pop("pui") + row.pop("sui"), 2)')
    p.write_text(s)
def sh(c, d, name):
    p = subprocess.run(c, cwd=d, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors='replace'); (O / name).write_text(p.stdout[-2000000:]); return p.returncode, p.stdout
for name in sys.argv[2:]:
    k = next(x for x in X if x.split('-')[0] == name); d = W / k; shutil.copytree(R, d, ignore=shutil.ignore_patterns('.git', 'out', 'build')); X[k][1](d); more(d)
    c, o = sh(['sh', 'tools/build.sh', 'build/taxsim'], d, f'{k}-build.txt'); print('=====', k, 'build', c, flush=True)
    c, o = sh(['sh', 'tools/uninit_check.sh'], d, f'{k}-uninit.txt'); print('  uninit_check exit', c, [x[:150] for x in o.split('\n') if re.match('UNINIT|ROW|REC|No ', x)][:4], flush=True)
    for n, cmd in (('files', ['row_order.py', 'build/taxsim', '--rounds', '4', '--part', 'files']), ('unset', ['unset_values.py', '--rounds', '3'])):
        c, o = sh([sys.executable, 'tests/' + cmd[0], *cmd[1:]], d, f'{k}-few-{n}.txt'); print('  with one more header:', n, 'exit', c, [x[:200] for x in o.split('\n') if re.match('ROW|UNSET|REFUSED|FAULTY|DETAILED|No |Trace', x)][:4], flush=True)
    shutil.rmtree(d)
