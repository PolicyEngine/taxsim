import glob,os,subprocess,tempfile,io,csv
from common import KEEP
from multiprocessing.pool import ThreadPool as Pool
def f1(a):
    prog,p=a
    with tempfile.TemporaryDirectory() as d:
        try: o=subprocess.run([prog],stdin=open(p,'rb'),capture_output=True,cwd=d,timeout=120).stdout.decode(errors='replace').split('\n')
        except subprocess.TimeoutExpired: o=[]
    k=next((j for j,l in enumerate(o) if l.lstrip().startswith('taxsimid')),None); R=[]
    if k is not None:
        for r in csv.DictReader(io.StringIO('\n'.join(l for l in o[k:] if ',' in l)),skipinitialspace=True):
            try: R.append((r['taxsimid'].strip(),r.get('year','').strip(),(r.get('state') or '').strip())+tuple(float(r.get(c) or 0) for c in KEEP))
            except (ValueError,TypeError): pass
    return os.path.basename(p),R
def cases(prog,d):
    with Pool(4) as P: return dict(P.imap_unordered(f1,[(prog,p) for p in sorted(glob.glob(d+'/*.csv'))],chunksize=8))
