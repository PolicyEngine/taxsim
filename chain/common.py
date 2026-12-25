import csv,gzip,io,os,subprocess,tempfile
from multiprocessing.pool import ThreadPool as Pool
KEEP=('fiitax','siitax','fica','frate','srate','srebate')
def one(a):
    """Run rows (header, lines) on a program. A piece that fails is halved down to 25 rows; those are left out and counted."""
    prog,head,lines=a
    with tempfile.TemporaryDirectory() as d:
        try: p=subprocess.run([prog],input=head+'\n'+'\n'.join(lines)+'\n',capture_output=True,text=True,errors='replace',cwd=d,timeout=300); o=p.stdout.split('\n')
        except subprocess.TimeoutExpired: o=[]
    k=next((j for j,l in enumerate(o) if l.lstrip().startswith('taxsimid')),None); R={}
    if k is not None:
        for r in csv.DictReader(io.StringIO('\n'.join(l for l in o[k:] if ',' in l)),skipinitialspace=True):
            try: R[int(float(r['taxsimid']))]=tuple(float(r.get(c) or 0) for c in KEEP)
            except (ValueError,TypeError): pass
    if len(R)==len(lines): return R
    if len(lines)<=25: return R
    h=len(lines)//2; R=one((prog,head,lines[:h])); R.update(one((prog,head,lines[h:]))); return R
def run(prog,head,lines,size=1500,procs=4):
    out={}
    with Pool(procs) as P:
        for r in P.imap_unordered(one,[(prog,head,lines[i:i+size]) for i in range(0,len(lines),size)]): out.update(r)
    return out
def build(repo,sha,where):
    p=f'{where}/{sha[:12]}'
    if not os.path.exists(p):
        subprocess.run(['git','-C',repo,'checkout','-q','-f',sha],check=True); subprocess.run(['rm','-rf',f'{repo}/build'],check=True)
        r=subprocess.run(['sh','tools/build.sh','build/taxsim'],cwd=repo,capture_output=True,text=True,env=dict(os.environ,FC='gfortran',FFLAGS='-O0 -w -static'))
        if r.returncode: raise SystemExit(f'build {sha}: {r.stderr[-800:]}')
        os.makedirs(where,exist_ok=True); subprocess.run(['cp',f'{repo}/build/taxsim',p],check=True)
    return p
def load(d): 
    s=gzip.open(f'{d}/set.csv.gz','rt').read().split('\n'); s=[l for l in s if l]
    return s[0],s[1:],{int(r['id']):r for r in csv.DictReader(gzip.open(f'{d}/meta.csv.gz','rt'))}
