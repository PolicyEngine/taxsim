"""count.py REPO DEC MAIN OUT I N: what each of these changes does to households nobody chose for it.
A: every published December household of the change's states, 2021-25, against PolicyEngine. H: the same households, no option, moved to each year 1977-2025 with amounts scaled by prices."""
import csv,gzip,json,os,random,subprocess,sys
from collections import Counter,defaultdict
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from common import run
repo,D,main,O=sys.argv[1:5]; I,N=map(int,sys.argv[5:7]); os.makedirs(O,exist_ok=True); repo=os.path.abspath(repo); f=lambda v:float(v or 0)
g=lambda *a:subprocess.run(['git','-C',repo,*a],check=True,capture_output=True,text=True).stdout.strip(); built={}
def prog(c):
    if c not in built:
        d=os.path.abspath(f'{repo}/../w-{c[:10]}'); g('worktree','add','--detach',d,c); subprocess.run('sh tools/build.sh build/taxsim',shell=True,cwd=d,env={**os.environ,'FC':'gfortran','FFLAGS':'-O0 -w -static'},check=True,capture_output=True); built[c]=d+'/build/taxsim'
    return built[c]
AG=[f'age{i}' for i in range(1,11)]; C='taxsimid year state mstat page sage depx pwages psemp swages ssemp dividends intrec stcg ltcg otherprop nonprop pensions gssi pui sui transfers rentpaid proptax otheritem childcare mortgage scorp idtl'.split()+AG; MONEY=C[7:-11]; head=','.join(C)+',opt1,opt1v'
CP={1977:60.6,1980:82.4,1985:107.6,1990:130.7,1995:152.4,2000:172.2,2005:195.3,2010:218.1,2015:237.0,2020:258.8,2025:322.0}
def cpi(y):
    k=sorted(CP); a=max(x for x in k if x<=y); b=min(x for x in k if x>=y); return CP[a] if a==b else CP[a]+(CP[b]-CP[a])*(y-a)/(b-a)
P=defaultdict(list)
for Y in range(2021,2026):
    with gzip.open(f'{D}/comparison_results_{Y}.csv.gz','rt',newline='') as fh:
        it=iter(csv.DictReader(fh))
        for t in it:
            p=next(it); d=min(int(f(t['depx'])),10)
            for i,a in enumerate(AG): t[a]=('10' if f(t.get(a))<=0 else t[a]) if i<d else '0'
            P[int(f(t['state']))].append((Y,[(t.get(c) or '0') for c in C[1:]],(f(p['fiitax']),f(p['siitax']),f(p['siitax'])+f(p['srebate']))))
L=[l.split() for l in open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'changes.txt')) if l.strip()]; Z=open(f'{O}/count-{I}.jsonl','w')
for k,(pr,h,st) in enumerate(L):
    if k%N!=I: continue
    par=g('rev-parse',h+'^'); states=sorted(P) if st=='all' else [int(x) for x in st.split(',')]; res=dict(pr=pr,states=st)
    R=[];pe={}
    for s in states if os.environ.get('DEC','1')=='1' else ():
        for Y,r,z in P[s]: n=len(R)+1; R.append(f'{n},'+','.join(r)+',30,1'); pe[n]=(z,Y)
    a,b,m=(run(prog(c),head,R,4000) if R else {} for c in(par,h,main)); T=Counter(); yr=Counter(); big=0
    for q in a.keys()&b.keys()&m.keys():
        T['households']+=1; z=pe[q][0]
        for j,c in((0,'federal'),(1,'state')):
            x,y,w=a[q][j],b[q][j],m[q][j]
            if abs(x-y)<=.011: continue
            e=[min(abs(v[j]-z[j]),abs(v[1]+v[5]-z[2])) if j else abs(v[0]-z[0]) for v in(a[q],b[q],m[q])]
            T[c+' moved']+=1; T[c+(' nearer' if e[1]<e[0]-.011 else ' further' if e[1]>e[0]+.011 else ' equal')]+=1
            if e[1]>e[0]+.011: yr[pe[q][1]]+=1; big=max(big,e[1]-e[0]); T[c+' further and still further on main']+=e[2]>e[0]+.011
    res['december']=dict(T); res['further_years']=dict(yr); res['largest_further']=round(big,2)
    random.seed(1225); R=[];ye={}; per=max(20,400//len(states)) if st=='all' else 400
    for s in states:
        for y in range(1977,2026):
            for Y,r,_ in random.sample(P[s],min(per,len(P[s]))):
                r=list(r); r[0]=str(y); q=cpi(y)/cpi(Y)
                for i,c in enumerate(C[1:]):
                    if c in MONEY: r[i]=f'{f(r[i])*q:.2f}'
                n=len(R)+1; R.append(f'{n},'+','.join(r)+',0,0'); ye[n]=y
    a,b,m=(run(prog(c),head,R,4000) for c in(par,h,main)); T=Counter(); Yh=Counter(); VF=gzip.open(f'{O}/rows-{pr}.csv.gz','wt'); V=csv.writer(VF); V.writerow(['before','after','main','fed_before','fed_after']+C)
    for q in a.keys()&b.keys():
        T['households']+=1; d=max(abs(a[q][0]-b[q][0]),abs(a[q][1]-b[q][1]))
        if d>.011: V.writerow([a[q][1],b[q][1],m.get(q,('',''))[1],a[q][0],b[q][0]]+R[q-1].split(',')[:len(C)]); T['moved']+=1; T['moved over 1']+=d>1; T['moved over 50']+=d>50; T['state up']+=b[q][1]>a[q][1]+.011; T['state down']+=b[q][1]<a[q][1]-.011; Yh[ye[q]]+=1
    VF.close(); assert sum(1 for _ in gzip.open(f'{O}/rows-{pr}.csv.gz','rt'))==T['moved']+1
    res['ordinary']=dict(T); res['ordinary_years']=dict(sorted(Yh.items())); Z.write(json.dumps(res)+'\n'); Z.flush(); print(res,flush=True)
