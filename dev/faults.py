"""faults.py OUT ROUNDS NAME...: plant one fault at a time in a copy of the tree and run both checks."""
import json, os, re, shutil, subprocess, sys, time
from pathlib import Path
from planted import X
R = Path(__file__).resolve().parent.parent; O = Path(sys.argv[1]).resolve(); O.mkdir(exist_ok=True)
W = Path('/tmp/f'); W.mkdir(exist_ok=True); os.environ.update(FC='gfortran', FFLAGS='-O0 -w -static')
def sh(c, d):
    a = time.time()
    try: p = subprocess.run(c, cwd=d, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors='replace', timeout=1500); return p.returncode, p.stdout, round(time.time() - a)
    except subprocess.TimeoutExpired as e: return 'timeout', (e.stdout or b'').decode(errors='replace')[-3000:], 1500
for name in sys.argv[3:]:
    old = name.endswith('+old'); name = name.replace('+old', ''); k = next(x for x in X if x.split('-')[0] == name)
    d = W / k; shutil.copytree(R, d, ignore=shutil.ignore_patterns('.git', 'out')); X[k]['edit'](d)
    c, o, _ = sh(['sh', 'tools/build.sh', 'build/taxsim'], d); print('=====', k, X[k]['what'], 'build', c, flush=True)
    if c: print(o[-2000:]); continue
    for which in ('old', 'new') if old else ('new',):
        t = 'dev/old' if which == 'old' else 'tests'; r = '8' if which == 'old' else sys.argv[2]
        if which == 'old':  # the first version of the checks, on the same source
            for f in (d / 'dev/old').iterdir(): shutil.copy(d / 'tests' / f.name, d / f'dev/new-{f.name}'); shutil.copy(f, d / 'tests' / f.name)
        res = dict(k=k, what=X[k]['what'], which=which)
        for check, cmd in (('files', ['row_order.py', 'build/taxsim', '--rounds', r, '--part', 'files']), ('settings', ['row_order.py', 'build/taxsim', '--part', 'settings']), ('unset', ['unset_values.py', '--rounds', '3'])):
            code, text, s = sh([sys.executable, 'tests/' + cmd[0], *cmd[1:], '--out', f'{check}.jsonl'], d)
            n = sum(1 for _ in open(d / f'{check}.jsonl')) if (d / f'{check}.jsonl').exists() else None
            says = [x for x in text.split('\n') if re.match(r'ROW ORDER|FAULTY ROW|DETAILED|UNSET|REFUSED|TOO MANY|Known|This line|The example|No |Traceback|\w*Error|.*exit status', x)][:12]
            res[check] = dict(exit=code, seconds=s, rows=n, says=says); (O / f'{k}-{which}-{check}.txt').write_text(text)
            print(which, check, 'exit', code, s, 's', n, 'rows', *says, sep='\n   ', flush=True)
        (O / f'{k}-{which}.json').write_text(json.dumps(res, indent=1))
        if which == 'old':
            for f in (d / 'dev/old').iterdir(): shutil.copy(d / f'dev/new-{f.name}', d / 'tests' / f.name)
    shutil.rmtree(d)
