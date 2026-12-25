"""sort.py REPO findings.json I N MAIN OUT: every example of a review finding on the version before the change, the change and main, each row alone, against the report's amount by law."""
import csv,io,json,os,subprocess,sys
repo,fj,i,n,main,out=sys.argv[1:7]; i,n=int(i),int(n); F=json.load(open(fj)); T=.0111; repo=os.path.abspath(repo)
g=lambda *a:subprocess.run(['git','-C',repo,*a],check=True,capture_output=True,text=True).stdout.strip()
prs=sorted({f['pr'] for f in F}); mine=[p for k,p in enumerate(prs) if k%n==i]; built={}
def prog(c):
    if c not in built:
        d=f'{repo}/../w-{c[:10]}'; g('worktree','add','--detach',d,c)
        r=subprocess.run('sh tools/build.sh build/taxsim',shell=True,cwd=d,env={**os.environ,'FC':'gfortran','FFLAGS':'-O0 -w -static'},capture_output=True,text=True)
        p=os.path.join(d,'build/taxsim'); built[c]=os.path.abspath(p) if r.returncode==0 and os.path.exists(p) else None
        if not built[c]: print('BUILD FAILED',c,r.stderr[-300:],flush=True)
    return built[c]
def run(c,e):
    p=prog(c)
    if not p: return None
    try: o=subprocess.run([p],input=e['header'].strip()+'\n'+e['row'].strip()+'\n',capture_output=True,text=True,timeout=60,errors='replace').stdout
    except subprocess.TimeoutExpired: return None
    r=list(csv.DictReader(io.StringIO('\n'.join(l for l in o.split('\n') if l.count(',')>5)),skipinitialspace=True))
    if not r: return None
    D={}
    for k,v in r[0].items():
        try: D[k.strip().lower()]=float(v)
        except (ValueError,TypeError,AttributeError): pass
    return D
def cell(D,c):
    if D is None: return None
    try: return sum(D[x.strip()] for x in c.lower().split('+'))
    except KeyError: return None
def find(b,a,e):
    # the report names no output column: the one whose amounts before and after are the report's (or their negative)
    if not b or not a or e.get('before') is None or e.get('after') is None or abs(e['before']-e['after'])<.02: return None
    for sg in(1,-1):
        c=[k for k in b if k in a and abs(sg*b[k]-e['before'])<.011 and abs(sg*a[k]-e['after'])<.011]
        for k in('siitax','fiitax'):
            if k in c: return sg,k
        if c: return sg,c[0]
def group(b,a,m,L):
    if None in(b,a,m): return 'NO ANSWER'
    if L is None: return 'NO LAW AMOUNT'
    eb,ea,em=(abs(x-L) for x in(b,a,m))
    if ea>eb+T: return 'BLOCKS' if em>eb+T else 'WORSE THEN, REPAIRED SINCE'
    if em>eb+T: return 'BLOCKS, WORSE BY A LATER CHANGE'
    if em>T: return 'OLDER FAULT, NEARER NOW' if em<eb-T else 'OLDER FAULT, SAME'
    return 'RIGHT ON MAIN'
os.makedirs(out,exist_ok=True)
with open(f'{out}/sorted-{i}.jsonl','w') as w:
    for f in F:
        if f['pr'] not in mine: continue
        h=g('rev-parse',f['commit']); par=g('rev-parse',h+'^'); R=[]
        for e in f['examples']:
            Db,Da,Dm=run(par,e),run(h,e),run(main,e); L=e.get('law'); c=(e.get('column') or '').strip(); how='named'
            b,a,m=(cell(D,c) for D in(Db,Da,Dm))
            if None in(b,a,m):
                q=find(Db,Da,e)
                if q: how=('minus ' if q[0]<0 else '')+q[1]; b,a,m=(None if D is None or q[1] not in D else q[0]*D[q[1]] for D in(Db,Da,Dm))
            alld={k:[(D or {}).get(k) for D in(Db,Da,Dm)] for k in sorted(set(Db or{})|set(Da or{})|set(Dm or{})) if len({(D or {}).get(k) for D in(Db,Da,Dm)})>1 and k!='taxsimid'}
            # the report's own figures: does the example behave as the report says?
            off=[k for k,x in(('before',b),('after',a)) if e.get(k) is not None and x is not None and abs(e[k]-x)>.51]
            R.append({**e,'run_before':b,'run_after':a,'run_main':m,'group':group(b,a,m,L),'column_used':how,'all_that_differ':alld,'differs_from_report':off})
        w.write(json.dumps({**f,'commit':h,'parent':par,'examples':R})+'\n'); w.flush()
print('done',mine)
