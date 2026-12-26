"""iowa.py BEFORE AFTER: 20,000 Iowa couples in both programs. Every byte of the answers must be equal."""
import collections, random, subprocess, sys
sys.path.insert(0, 'tests'); import row_order as r
rng = random.Random(16); rows = []
for n in range(1, 20001):
    year = rng.randint(1977, 2025); row = r.household(rng, year, 2) if n % 2 else r.every_income(rng, year, 2, (.3, 1.5, 6, 30))
    row.pop('ages', None); row.update(taxsimid=n, year=year, state=16, mstat=2, idtl=2); a = rng.choice((500, 10000, 7345.67, 90000))
    how = n % 5
    if how == 0:   # one's loss cancels the other's or own business income
        row.update(psemp=0, ssemp=0, pbusinc=0, sbusinc=0, pprofinc=0, sprofinc=0); row[rng.choice(('sbusinc', 'sprofinc'))] = a; row['ssemp'] = -a * rng.choice((1, 1, 1.5, .5)); row['psemp'] = rng.choice((0, 0, 0, -3000, 5000))
    if how == 1: row.update(pbusinc=a, psemp=-a, ssemp=rng.choice((0, 4000, -4000)), sbusinc=0, sprofinc=0, pprofinc=0)
    if n % 3 == 0: r.set_option(rng, row, 1, rng.choice(r.SETTINGS))
    if n % 7 == 0: row['mtr'] = rng.choice(r.MTR)
    rows.append((n, r.line('ages', row), how))
A, B = sys.argv[1:3]
def out(exe, texts): return r.run(exe, 'ages', texts)
same = n = 0
for part in r.chunks(rows, 2000):
    a, b = (out(x, [t for _, t, _ in part]) for x in (A, B)); n += len(r.listed(a)); same += a.stdout == b.stdout; assert a.returncode == b.returncode == 0
    print('file of', len(part), 'answers', len(r.listed(a)), len(r.listed(b)), 'equal bytes', a.stdout == b.stdout, 'columns', a.stdout.split(b'\n')[1].count(b','))
print('answers', n, 'files equal', same, 'of', len(r.chunks(rows, 2000)))
C = collections.Counter(); lone = [x for x in rows if x[2] < 2][:4000]
for i, t, how in lone:
    a, b = out(A, [t]), out(B, [t]); C['alone'] += 1; C['alone equal'] += a.stdout == b.stdout; C['note before'] += b'INVALID' in a.stderr; C['note after'] += b'INVALID' in b.stderr; C['any stderr after'] += bool(b.stderr)
for i, t, how in rng.sample(rows, 1000):
    c = t.split(','); c[r.HEADERS['ages'].index('idtl')] = '5'; a, b = (out(x, [','.join(c)]).stdout for x in (A, B)); C['reports'] += 1; C['reports equal'] += a == b
print(dict(C)); sys.exit(same != 10 or n != 20000 or C['alone'] != C['alone equal'] or C['reports'] != C['reports equal'] or C['note after'] or not C['note before'])
