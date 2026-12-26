"""faults.py OUT NAME...: one fault at a time in a copy of the tree, then the commands of the two jobs, and tests/run.py."""
import json, os, re, shutil, subprocess, sys, time
from pathlib import Path
from planted import X
R = Path(__file__).resolve().parent.parent; O = Path(sys.argv[1]).resolve(); O.mkdir(exist_ok=True)
W = Path('/tmp/f'); W.mkdir(exist_ok=True); os.environ.update(FC='gfortran', FFLAGS='-O0 -w -static')
def sh(c, d):
    a = time.time()
    try: p = subprocess.run(c, cwd=d, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors='replace', timeout=1800); return p.returncode, p.stdout, round(time.time() - a)
    except subprocess.TimeoutExpired as e: return 'timeout', (e.stdout or b'').decode(errors='replace')[-3000:], 1800
py = sys.executable
for name in sys.argv[2:]:
    k = next(x for x in X if x.split('-')[0] == name); what, edit = X[k]
    d = W / k; shutil.copytree(R, d, ignore=shutil.ignore_patterns('.git', 'out', 'build')); edit(d)
    c, o, _ = sh(['sh', 'tools/build.sh', 'build/taxsim'], d); print('=====', k, what, '| build', c, flush=True)
    if c: print(o[-2000:]); continue
    res = dict(k=k, what=what)
    for check, cmd in (('testrow', ['test_row_order.py']), ('files', ['row_order.py', 'build/taxsim', '--rounds', '4', '--part', 'files']),
                       ('settings', ['row_order.py', 'build/taxsim', '--rounds', '4', '--part', 'settings']), ('testunset', ['test_unset_values.py']),
                       ('unset', ['unset_values.py', '--rounds', '3']), ('run', ['run.py', 'build/taxsim'])):
        extra = ['--out', f'{check}.jsonl'] if check in ('files', 'settings', 'unset') else []
        code, text, s = sh([py, 'tests/' + cmd[0], *cmd[1:], *extra], d)
        j = d / f'{check}.jsonl'; n = sum(1 for _ in open(j)) if j.exists() else None
        says = [x[:260] for x in text.split('\n') if re.match(r'ROW ORDER|FAULTY ROW|DETAILED|UNSET|REFUSED|No |Traceback|\w*Error|.*exit status|[0-9]+ (rows|case)', x)][:9]
        if check == 'run': says = [x[:200] for x in text.split('\n') if re.match(r'(FAIL|CHANGED|ERROR|[0-9]+ )', x)][:3] + [text.strip().split('\n')[-1][:200]]
        res[check] = dict(exit=code, seconds=s, rows=n, says=says); (O / f'{k}-{check}.txt').write_text(text[:3000000])
        print(' ', check, 'exit', code, s, 's', n, 'rows', *(says if not check.startswith('test') or code else []), sep='\n   ', flush=True)
    (O / f'{k}.json').write_text(json.dumps(res, indent=1))
    c, o, s = sh([py, 'dev/probe.py', str(d), 'headers', 'allstates', 'crlf'] if name in ('p00', 'p01', 'p02', 'p03', 'p23', 'p24') else ['true'], R); print('  probe', s, 's\n' + o[-3500:], flush=True)
    shutil.rmtree(d)
