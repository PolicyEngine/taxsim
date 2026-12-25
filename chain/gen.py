"""One fixed set of returns, no reading of any law in it. gen.py DECEMBER_DIR CASES_DIR OUT_DIR [ROWS_PER_STATE_YEAR ...]
A  December households 2021-25 as published, option 30, with PolicyEngine's answers
B  December households with another filing status, another year (1977-2025, amounts scaled by prices) and an option
C  made-up returns: every state, status and year; half without an option
D  every row of tests/cases on main (run file by file, see cases.py)"""
import csv,gzip,random,sys,os
D,_,O=sys.argv[1:4]; random.seed(int(os.environ.get('SEED','20261225'))); os.makedirs(O,exist_ok=True); NA,NB,NC=map(int,os.environ.get('ROWS','400,4000,6000').split(','))
AG=[f'age{i}' for i in range(1,11)]
C='taxsimid year state mstat page sage depx'.split()+AG+'pwages swages psemp ssemp dividends intrec stcg ltcg otherprop nonprop pensions gssi pui sui transfers rentpaid proptax otheritem childcare mortgage scorp pbusinc sbusinc pprofinc sprofinc idtl opt1 opt1v opt2 opt2v'.split()
MONEY=C[17:42]; f=lambda v:float(v or 0)
CP={1960:29.6,1965:31.5,1970:38.8,1975:53.8,1977:60.6,1980:82.4,1985:107.6,1990:130.7,1995:152.4,2000:172.2,2005:195.3,2010:218.1,2015:237.0,2020:258.8,2025:322.0}
def cpi(y):
    k=sorted(CP); a=max(x for x in k if x<=y); b=min(x for x in k if x>=y); return CP[a] if a==b else CP[a]+(CP[b]-CP[a])*(y-a)/(b-a)
def option(y):
    q=random.random()
    if q<.5: return ()
    if q<.62: return ((88,1),)
    if q<.70: return ((30,1),)
    if q<.80: return ((49,random.choice([11,12,14,15,17,20,21,50,51,54,56,68,70,79,82,85,86,91,216])),)
    if q<.87: return ((51,random.choice([1,2])),)
    if q<.90: return ((75,1),)
    s=random.choice([-30,-20,-12,-6,-3,-1,1,3,6,12,20,30])
    if not 1977<=y+s<=2025: s=-s
    if not 1977<=y+s<=2025: s=1 if y<2025 else -1
    return ((79,s),(88,1)) if q>.98 else ((79,s),)
W=gzip.open(f'{O}/set.csv.gz','wt'); W.write(','.join(C)+'\n'); M=gzip.open(f'{O}/meta.csv.gz','wt'); M.write('id,set,state,year,mstat,opt,pe_f,pe_s,pe_n\n'); n=0
def put(r,s,opt,pe=('','','')):
    global n; n+=1; r=dict(r,taxsimid=n,idtl=2,opt1=0,opt1v=0,opt2=0,opt2v=0)
    for i,(a,b) in enumerate(opt,1): r[f'opt{i}'],r[f'opt{i}v']=a,b
    g=lambda v:(f'{v:.2f}'.rstrip('0').rstrip('.') if isinstance(v,float) else str(v))
    W.write(','.join(g(r.get(c,0)) for c in C)+'\n'); M.write(f"{n},{s},{r['state']},{r['year']},{r['mstat']},{'+'.join(f'{a}:{b}' for a,b in opt) or 'none'},{pe[0]},{pe[1]},{pe[2]}\n")
def shape(r,m):
    r=dict(r,mstat=m)
    if m!=2:
        for k in('sage','swages','ssemp','sui','sbusinc','sprofinc'): r[k]=0
    if m in(3,5) and r['depx']<1: r['depx']=1; r['age1']=random.randint(1,17)
    if m==8:
        r['depx']=0; r['page']=random.randint(15,23)
        for a in AG: r[a]=0
    return r
P={}
for y in range(2021,2026):
    with gzip.open(f'{D}/comparison_results_{y}.csv.gz','rt',newline='') as fh:
        it=iter(csv.DictReader(fh))
        for t in it:
            p=next(it); assert (t['source'],p['source'])==('taxsim','policyengine') and f(t['taxsimid'])==f(p['taxsimid'])
            L=P.setdefault((int(f(t['state'])),y),[0,[]]); L[0]+=1          # reservoir sample
            if len(L[1])<900: L[1].append((t,p))
            else:
                j=random.randrange(L[0])
                if j<900: L[1][j]=(t,p)
def clean(t,y,k=1.):
    d=min(int(f(t['depx'])),10); r={c:round(f(t.get(c))*k,2) for c in MONEY}; r.update(year=y,state=int(f(t['state'])),mstat=int(f(t['mstat'])),page=int(f(t['page'])),sage=int(f(t['sage'])),depx=d)
    for i,a in enumerate(AG): r[a]=(int(f(t.get(a))) or 10) if i<d else 0
    return r
S=sorted({s for s,_ in P})
for s in S:
    for y in range(2021,2026):
        for t,p in P[s,y][1][:NA]: put(clean(t,y),'A',((30,1),),(p['fiitax'],p['siitax'],f(p['siitax'])+f(p['srebate'])))
    pool=[(t,y) for y in range(2021,2026) for t,_ in P[s,y][1][NA:]]
    for i in range(NB):
        t,y0=random.choice(pool); y=1977+i%49; put(shape(clean(t,y,cpi(y)/cpi(y0)),(1,2,3,5,6,8)[(i//49+i)%6]),'B',option(y))
    for i in range(NC):
        y=1977+i%49; m=(1,2,3,5,6,8)[(i//49+i)%6]; k=cpi(y)/cpi(2025); a=random.choice([25,35,45,55,61,63,66,72,80]); d=random.choice([0,0,1,2,3,4]) if a<62 else random.choice([0,0,0,1])
        q=lambda pr,x:round(random.uniform(0,x)*k,2) if random.random()<pr else 0.
        l=lambda pr,x:round(random.uniform(-x/3,x)*k,2) if random.random()<pr else 0.
        w=round(random.choice([0,6000,14000,24000,38000,60000,95000,160000,420000])*random.uniform(.6,1.4)*k,2) if a<70 or random.random()<.3 else 0.
        r=dict(year=y,state=s,page=a,sage=max(18,a+random.choice([-12,-4,0,3])),depx=d,pwages=w,swages=q(.55,90000),psemp=l(.15,60000),ssemp=l(.08,40000),dividends=q(.2,15000),intrec=q(.3,9000),stcg=l(.1,20000),ltcg=l(.15,60000),otherprop=l(.08,20000),nonprop=q(.05,8000),pensions=q(.7 if a>60 else .05,50000),gssi=q(.75 if a>61 else .04,40000),pui=q(.1,14000),sui=q(.06,10000),transfers=q(.06,9000),rentpaid=q(.25,18000),proptax=q(.35,12000),otheritem=q(.06,5000),childcare=q(.35,9000) if d else 0.,mortgage=q(.25,24000),scorp=l(.05,30000),pbusinc=q(.03,40000))
        for j,x in enumerate(AG): r[x]=random.randint(1,18) if j<d else 0
        put(shape(r,m),'C',option(y))
# E: every test case row on main (they sit on the limits), as it is and varied: cents, options, ages, status, year
import glob
SK=0
for p in sorted(glob.glob(sys.argv[2]+'/*.csv')):
    L=[l for l in open(p,errors='replace').read().split('\n') if l.strip() and not l.lstrip().startswith('#')]
    if not L: continue
    h=[x.strip().lower() for x in L[0].split(',')]
    if 'year' not in h or 'state' not in h or not os.environ.get('CASES'): continue
    for l in L[1:]:
        try: v={a:float(b or 0) for a,b in zip(h,[x.strip() for x in l.split(',')])}
        except ValueError: SK+=1; continue
        o=[(int(v.pop(f'opt{i}')),v.pop(f'opt{i}v',0.)) for i in range(1,10) if v.get(f'opt{i}')]
        for i in range(1,10): v.pop(f'opt{i}',0); v.pop(f'opt{i}v',0)
        if not 1977<=v['year']<=2025 or len(o)>2 or any(x not in C and v[x] for x in v): SK+=1; continue
        r={c:(v.get(c,0.) if c in MONEY else int(v.get(c,0))) for c in C[1:42]}; o=[(a,int(b) if b==int(b) else b) for a,b in o]; has={a for a,_ in o}; mon=[c for c in MONEY if r[c]]
        put(r,'E',o)
        x88=[t for t in o if t[0]!=88] if 88 in has else o+[(88,1)]
        cents=lambda r:dict(r,**({(c:=random.choice(mon)):round(r[c]+random.choice([.01,-.01,.49,.5,.51,.75,1,-1]),2)} if mon else {}))
        if len(x88)<=2: put(r,'E88',x88); put(cents(r),'E88c',x88)
        put(cents(r),'Ec',o); m=random.choice([k for k in(1,2,3,5,6,8) if k!=r['mstat']]); put(shape(r,m),'Em',o)
        q=dict(r,page=random.choice([54,55,59,60,61,62,64,65,66])); q['sage']=random.choice([54,55,58,59,60,61,62,64,65,66]) if r['mstat']==2 else 0; put(q,'Ea',o)
        if len(o)<2 and 30 not in has: put(cents(r),'E30',o+[(30,1)])
        if len(o)<2 and 49 not in has: put(r,'E49',o+[(49,random.choice([11,12,14,15,17,50,51,54,56,68,70,79,82,85,86,91,216]))])
        y=r['year']+random.choice([-1,1])
        if 1977<=y<=2025 and 79 not in has: put(dict(r,year=y),'Ey',o)
print('case rows left out',SK)
# H: December households as they are (own status, own family, no option), only in another year: how often something happens
for s in S if int(os.environ.get('H','0')) else ():
    pool=[(t,y) for y in range(2021,2026) for t,_ in P[s,y][1]]
    for i in range(int(os.environ['H'])):
        t,y0=random.choice(pool); y=random.randint(1960,2020); r=clean(t,y,cpi(y)/cpi(y0)); r['state']=r['state'] if y>1976 else 0; put(r,'H',())
W.close(); M.close(); print(n,'rows',len(S),'states')
