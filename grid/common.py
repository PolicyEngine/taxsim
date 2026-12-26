import gzip,os,subprocess,tempfile
from itertools import groupby
from multiprocessing.pool import ThreadPool
def one(a):
    """Run rows on a program. If any answer is missing, halve the rows down to the single one that fails; that one is left out and named."""
    prog,head,rows=a
    with tempfile.TemporaryDirectory() as d:
        try: o=subprocess.run([prog],input=head+'\n'+'\n'.join(l for _,l in rows)+'\n',capture_output=True,text=True,errors='replace',cwd=d,timeout=300).stdout.split('\n')
        except subprocess.TimeoutExpired: o=[]
    j=next((j for j,l in enumerate(o) if l.lstrip().startswith('taxsimid')),None); R={}; h=o[j].strip() if j is not None else ''
    if j is not None:
        want={i for i,_ in rows}; n=h.count(',')
        for l in o[j+1:]:
            i,_,rest=l.partition(',')
            try: i=int(float(i))
            except ValueError: continue
            if i in want and l.count(',')==n: R[i]=rest
    if len(R)==len(rows) or len(rows)==1: return h,R
    m=len(rows)//2; h1,A=one((prog,head,rows[:m])); h2,B=one((prog,head,rows[m:])); A.update(B); return h1 or h2 or h,A
def run(prog,head,rows,size=2000,procs=4):
    """rows: [(id, line)]. Rows with other options or another mtr never share a process: older programs carry both over to later rows."""
    C=head.split(','); K=[C.index(c) for c in('opt1','opt1v','opt2','opt2v','mtr')]; key=lambda r:(f:=r[1].split(','),tuple(f[k] for k in K))[1]
    J=[]
    for _,g in groupby(rows,key): g=list(g); J+=[(prog,head,g[i:i+size]) for i in range(0,len(g),size)]
    H,out=set(),{}
    with ThreadPool(procs) as P:
        for h,r in P.imap_unordered(one,J):
            if r: H.add(h)
            out.update(r)
    if len(H)>1: raise SystemExit(f'{prog}: {len(H)} different output headers')
    return (H.pop() if H else ''),out
def refused(prog,head):
    """Input columns that this program doesn't know."""
    bad=[]; C=head.split(',')
    while True:
        o=subprocess.run([prog],input=','.join(C)+'\n'+','.join({'taxsimid':'1','year':'2000','mstat':'1','page':'40','idtl':'2'}.get(c,'0') for c in C)+'\n',capture_output=True,text=True,errors='replace').stdout
        x=[c for c in C if f"'{c}' is not a taxsimtest input variable" in o]
        if not x:
            if '\n1.,2000' not in o.replace(' ',''): raise SystemExit(f'{prog} refuses a plain household: {o[:600]}')
            return bad
        bad+=x; C=[c for c in C if c not in x]
def build(repo,sha,where):
    p=f'{where}/{sha[:12]}'
    if not os.path.exists(p):
        subprocess.run(['git','-C',repo,'checkout','-q','-f',sha],check=True); subprocess.run(['rm','-rf',f'{repo}/build'],check=True)
        r=subprocess.run(['sh','tools/build.sh','build/taxsim'],cwd=repo,capture_output=True,text=True,env=dict(os.environ,FC='gfortran',FFLAGS='-O0 -w -static'))
        if r.returncode: raise SystemExit(f'build {sha}: {r.stderr[-800:]}')
        os.makedirs(where,exist_ok=True); subprocess.run(['cp',f'{repo}/build/taxsim',p],check=True)
    return p
def load(path):
    with gzip.open(path,'rt') as f:
        head=f.readline().strip()[1:]; M,L=[],[]
        for l in f:
            m,_,x=l.rstrip('\n').partition('|'); M.append(m.split(',')); L.append((int(x.partition(',')[0]),x))
    return head,M,L
