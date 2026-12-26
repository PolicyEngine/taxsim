"""probe.py DIR WHAT...: what the checks leave out, run on the program in DIR/build."""
import collections, multiprocessing, os, random, sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
multiprocessing.set_start_method('fork')
D = Path(sys.argv[1]).resolve(); sys.path.insert(0, str(D / 'tests')); os.chdir(D)
import row_order as R
exe = str(D / 'build/taxsim'); J = os.cpu_count(); BASE, COUNTS, AGES = R.BASE, R.COUNTS, R.AGES
def show(title, found, refused, total):
    print(f'{title}: {len(found)} of {total} rows change, {len(refused)} refused')
    g = collections.Counter((R.inputs(d)['state'], tuple(d['columns'])[:4]) for d in found.values())
    for k, n in g.most_common(5): print('    ', n, *k)
    for d in list(found.values())[:1]: R.show(exe, [d])
def fills(title, headers, rows):
    """The unset-value builds on these headers. Needs build/unset-* from the unset check."""
    import unset_values as U
    R.HEADERS = headers; names = [n for n in U.FILLS if n not in ('plain', 'trace')]
    if not (D / 'build/unset-plain').exists(): print(title, 'no unset builds'); return
    with ProcessPoolExecutor(J) as pool:
        for kind in headers:
            lines = [(n, R.line(kind, dict(r, taxsimid=n))) for n, (k, r) in enumerate(rows, 1) if k == kind]; parts = R.chunks(lines, 2000); out = {}
            for name in ['plain', *names, 'trace']:
                out[name] = {}; sites = collections.Counter()
                for a, s in pool.map(U.run_all, [(str(D / f'build/unset-{name}'), kind, p) for p in parts]): out[name].update(a); sites.update(s)
            bad = {n: name for name in names for n in out['plain'] if out[name].get(n) != out['plain'][n]}
            print(f'  unset, {title}, {kind}: {len(bad)} of {len(out["plain"])} rows change {dict(collections.Counter(bad.values()))}; trace places {len({a for a, _ in sites})}')
def headers():
    made = list(R.made_up(5))
    # 1. no sui column: the household has ui
    rows = []
    for k, r in made:
        r = dict(r); r['ui'] = round((r.get('ui') or 0) + r.pop('pui', 0) + r.pop('sui', 0), 2); rows.append((k, r))
    base = [x for x in BASE if x not in ('sui', 'pui')]; H = {'ages': base + AGES, 'counts': base + COUNTS, 'depx': base}
    rng = random.Random(3)
    for y in (2009, 2020):  # couples with unemployment pay in each state
        for s in range(1, 52):
            for _ in range(6):
                r = R.household(rng, y, 2); ages = r.pop('ages'); r.update(zip(AGES, ages)); r.update(year=y, state=s, mstat=2, idtl=2, pui=0, sui=0, ui=rng.randint(500, 25000), swages=20000, pwages=25000); rows.append(('ages', r))
    R.HEADERS = H; show('no sui', *R.compare(exe, rows, J, 1)[:2], len(rows)); fills('no sui', H, rows)
    # 2. only some of dep6, dep13, dep17, dep18
    fam = []
    for k, r in made:
        ages = [r[a] for a in AGES if r.get(a)]
        if k == 'ages' and ages: fam.append(('counts', dict({x: v for x, v in r.items() if x not in AGES}, **{n: sum(a < m for a in ages) for n, m in zip(COUNTS, (6, 13, 17, 19))})))
    for use in (['dep13'], ['dep17'], ['dep18'], ['dep6'], ['dep13', 'dep17'], ['dep13', 'dep18'], ['dep17', 'dep18'], ['dep6', 'dep13', 'dep17']):
        H = {'counts': BASE + use}; R.HEADERS = H; show('+'.join(use), *R.compare(exe, fam, J, 1)[:2], len(fam)); fills('+'.join(use), H, fam)
    R.HEADERS = {'ages': BASE + AGES, 'counts': BASE + COUNTS, 'depx': BASE}
def one(task):
    row, states = task; a = R.answers(R.run(exe, 'ages', [R.line('ages', dict(row, taxsimid=1, state=-1))])).get(1, '').split('\n')
    b = [R.answers(R.run(exe, 'ages', [R.line('ages', dict(row, taxsimid=1, state=s))])).get(1, '') for s in states]
    return [(s, R.changed(y, x)) for s, x, y in zip(states, a, b) if x != y] if len(a) == 51 else [(0, f'{len(a)} answers')]
def allstates():
    rng = random.Random(8); T = []
    for year in range(1977, 2026):
        for i in range(12):
            r = R.every_income(rng, year, rng.choice(R.STATUSES), (.3, 1.5, 6))
            if i % 2: R.set_option(rng, r, 1, rng.choice(R.SETTINGS))
            if i % 3 == 0: r['mtr'] = 11
            if r.get('opt1') != 79: T.append((r, range(1, 52)))
    with ProcessPoolExecutor(J) as pool: out = list(pool.map(one, T, chunksize=4))
    bad = [(t[0], x) for t, o in zip(T, out) for x in o]
    print(f'state -1 against 51 rows: {len(bad)} answers of {51 * len(T)} differ, from {sum(map(bool, out))} of {len(T)} rows; states', collections.Counter(x[0] for _, x in bad).most_common(8))
    for r, x in bad[:3]: print('   ', x, {k: v for k, v in r.items() if v and k in ('year', 'mstat', 'mtr', 'opt1', 'opt1v')})
def crlf():
    made = [(k, r) for k, r in R.made_up(6) if k == 'ages'][::9]; L = [R.line('ages', dict(r, taxsimid=n)) for n, (_, r) in enumerate(made, 1)]
    import subprocess
    def go(sep, wrap=lambda x: x):
        t = sep.join([','.join(R.HEADERS['ages']), *map(wrap, L), '']); p = subprocess.run([exe], input=t.encode(), stdout=subprocess.PIPE, stderr=subprocess.PIPE); return R.answers(p), p.returncode
    a = go('\n')
    for name, x in (('lines end in CR LF', go('\r\n')), ('CR LF and a blank line between rows', go('\r\n\r\n')), ('blanks around commas', go('\n', lambda x: x.replace(',', ' , '))), ('no line end after the last row', go('\n'))):
        print(f'{name}: status {x[1]}, {sum(a[0][n] != x[0].get(n) for n in a[0])} of {len(a[0])} rows differ')
def wide():
    """Every mtr code from 11 to 99 and every slot of option 49, in every state and year."""
    R.MTR = tuple(range(11, 100)); R.SETTINGS = [(49, s) for s in range(1, 256) if s not in R.SLOTS]
    with ProcessPoolExecutor(J) as pool: out = list(pool.map(R.after_settings, [exe] * 52, range(52), [7] * 52))
    found = {(i, d['n']): d for i, x in enumerate(out) for d in x[0]}
    show('all mtr codes and option 49 slots', found, [y for x in out for y in x[1]], sum(x[2] for x in out))
def statuses():
    rows = [(k, dict(r, mstat=random.Random(n).choice((3, 33)) if r['mstat'] in (1, 0) else r['mstat'])) for n, (k, r) in enumerate(R.made_up(9))]
    show('mstat 3 and 33', *R.compare(exe, rows, J, 1)[:2], len(rows))
for what in sys.argv[2:]: print('##', what, flush=True); globals()[what](); sys.stdout.flush()
