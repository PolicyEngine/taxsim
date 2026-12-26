"""make.py BEFORE AFTER BLOCKS.json OUT_DIR: about 30,000 households for each state and year of state law in BLOCKS.json.
BEFORE and AFTER are two built programs. No tax law is written here: every limit is read from what the two programs print.
OUT_DIR/<part>-<header>.txt.gz has the same form as the fixed set in ../grid. Parts:
  mixed       random households, each once without an option and once with one
  limits      households exactly on a limit of their own, and a cent, 50 cents and a dollar to each side
  half-cent   total income within a ten-thousandth of a dollar of the half cent beside a limit (business income, 1990 on)
  (in both: 20 percent with low income, 12 percent with a loss beside other income, 1.5 percent with large amounts that cancel)
  neighbours  households of 'mixed' that moved, with one or two things changed
The numbers are drawn from a stream named by seed, state, year and part, so the same two programs give the same households."""
import gzip,json,os,sys,time
from collections import Counter,defaultdict
sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','grid'))
from common import run,refused; from gen import G,CPI,FORMS,FIPS,MONEY,AGES,SPOUSE,ROUND,half,fmt
SEED='dense-20261225'; ALL=int(os.environ.get('PER_BLOCK','30000'))
INCOME='pwages psemp pbusinc pprofinc scorp dividends intrec stcg ltcg otherprop nonprop pensions gssi pui'.split(); SP=dict(pwages='swages',psemp='ssemp',pbusinc='sbusinc',pprofinc='sprofinc',pui='sui')
LOSS='psemp pbusinc pprofinc scorp stcg ltcg otherprop nonprop'.split(); SPEND='proptax mortgage charcash charprop otheritem rentpaid childcare transfers'.split()
RATE=dict(pwages=85,swages=86,psemp=17,dividends=12,intrec=14,stcg=68,ltcg=70,otherprop=79,nonprop=21,pensions=20,gssi=91,pui=82,transfers=41,proptax=51,otheritem=66,charcash=58,charprop=59,childcare=64,mortgage=56)   # the program's own number for each amount, so that it can print the rate on it
# ---------------------------------------------------------------- one household
def cents(g,v):
    """An amount as people write it: whole dollars, round hundreds, any cents, or an end where rounding turns."""
    q=g.r(); s=-1 if v<0 else 1; v=abs(v)
    if v<4: return s*max(1,int(v*100))/100
    if q<.35: return s*float(int(v))
    if q<.55 and v>=100: return s*float(int(v/50)*50 or 50)
    if q<.75: return s*int(v*100)/100
    return s*(int(v)+g.pick([.01,.49,.5,.51,.99,.25,.75]))
def age(g):
    q=g.r()
    if q<.02: return 0                                     # left out
    if q<.42: return max(17,min(90,g.pick([18,19,20,24,25,27,30,50,55,59,60,62,65,66,67,70,72,75])+g.pick([-1,0,0,1])))
    return g.n(17,90)
def child(g): q=g.r(); return 0 if q<.07 else g.pick([1,5,6,7,12,13,14,15,16,17,18,19,20]) if q<.55 else g.n(1,20) if q<.95 else g.n(21,85)   # 0: no age given
def size(g,k): return g.log(*g.w([((200,6000),14),((6000,20000),26),((20000,45000),26),((45000,120000),18),((120000,400000),9),((400000,3000000),4),((.01,4),1.5),((4,200),3)]))*k
def people(g):
    m=g.w([(1,24),(2,30),(3,12),(5,8),(6,14),(8,12)]); r=dict(mstat=m,page=age(g)); n=g.w([(0,6 if m==3 else 0),(1,40),(2,28),(3,13),(4,6),(5,4),(6,3)] if m in(3,5) else [(0,44),(1,20),(2,16),(3,9),(4,5),(5,3),(6,3)] if m!=8 else [(0,60),(1,20),(2,10),(3,5),(4,2),(5,2),(6,1)])
    if m==8 and g.p(.5): r['page']=g.n(17,24)
    if m==2: r['sage']=0 if g.p(.03) else max(17,min(90,r['page']+g.n(-9,9))) if r['page'] and g.p(.6) else age(g)
    r['kids']=[child(g) for _ in range(n)]; return r
def spend(g,r,x,inc,k):
    if x=='childcare': return g.log(200,20000)*k
    if x in('charcash','charprop') and g.p(.5): return max(1,inc*g.u(.05,1.3))        # gifts up to more than the income
    if g.p(.35): return max(1,inc*g.u(.02,.6))
    return g.log(100,40000)*k
def household(g,k,few=False):
    """k: prices of the year against 2022. Amounts are in dollars of the year."""
    r=people(g); two=r['mstat']==2; old=max(r['page'],r.get('sage',0))>=60; n=g.w([(0,2),(1,34),(2,26),(3,18),(4,10),(5,6),(6,4)] if not few else [(1,50),(2,35),(3,15)])
    W=dict(pwages=30,psemp=8,pbusinc=8,pprofinc=6,scorp=8,dividends=10,intrec=12,stcg=6,ltcg=12,otherprop=9,nonprop=5,pensions=30 if old else 8,gssi=25 if old else 3,pui=8); L=[]
    for _ in range(n):
        x=g.w([(a,b) for a,b in W.items() if a not in L]); L.append(x)
    for x in L:
        v=size(g,k)
        if x in LOSS and g.p(.18): v=-v
        if x=='gssi': v=min(v,60000*k)
        if x=='pui': v=min(v,40000*k)
        y=SP.get(x)
        if y and two and (q:=g.r())<.55:
            if q<.2: r[y]=v
            else: r[x]=v; r[y]=size(g,k)*(-1 if v<0 else 1)
        else: r[x]=v
    M=[x for x in r if x in MONEY]; inc=sum(abs(r[x]) for x in M)
    if M and g.p(.06):                                                                # a loss that takes away all the rest, or all but a little
        x=g.pick([z for z in LOSS if z not in r] or ['nonprop']); r[x]=-sum(r[z] for z in M if z!=x and r[z]>0) or -1000.; r[x]+=g.pick([0,0,1,-1,100,-100,1000,5000,-5000])
    for x in M: r[x]=cents(g,r[x]) if r[x] else 1.
    if g.p(.55):
        for x in {g.pick(SPEND):1 for _ in range(g.w([(1,45),(2,30),(3,15),(5,10)]))}: r[x]=cents(g,spend(g,r,x,inc,k))
    return {a:b for a,b in r.items() if b or a in('page','sage','kids')}
def small(g,k):
    """Low income: older people with benefits, pensions, transfers and property tax or rent, and families with low pay. State refund credits live here."""
    r=people(g); old=g.p(.6); two=r['mstat']==2
    if old and r['mstat']!=8: r['page']=g.n(60,90); r.update({'sage':g.n(58,90)} if two else {}); r['kids']=r['kids'][:g.w([(0,85),(1,15)])] if r['mstat']!=5 else r['kids'][:1]
    top=g.log(1000,40000)*k; L=[('gssi',80),('pensions',45),('nonprop',15),('intrec',35),('pwages',20),('otherprop',8),('ltcg',8),('dividends',10)] if old else [('pwages',85),('psemp',15),('pbusinc',10),('pui',12),('intrec',15),('nonprop',10),('ltcg',5)]; X=[x for x,p in L if g.p(p/100)] or ['gssi' if old else 'pwages']; w=[g.u(.1,1) for _ in X]
    for x,v in zip(X,w): r[x]=cents(g,max(.01,top*v/sum(w)) if not g.p(.1) else g.u(.01,200))
    if two and 'pwages' in r and g.p(.4): r['swages']=cents(g,g.log(200,20000)*k)
    if g.p(.3): r['transfers']=cents(g,g.log(50,12000)*k)
    q=g.r(); r.update({'proptax':cents(g,g.log(50,5000)*k)} if q<.5 else {'rentpaid':cents(g,g.log(300,15000)*k)} if q<.8 else {})
    if not old and r['kids'] and g.p(.3): r['childcare']=cents(g,g.log(100,8000)*k)
    return {a:b for a,b in r.items() if b or a in('page','sage','kids')}
def lossy(g,k):
    """Income from property or gains, a loss of a part of it from another source, and often a deduction."""
    r=people(g); v=g.log(1000,400000)*k; a=g.pick(['ltcg','ltcg','stcg','dividends','intrec','otherprop','pensions','scorp']); b=g.pick([x for x in LOSS if x!=a]); b=SP[b] if b in SP and r['mstat']==2 and g.p(.25) else b; r[a]=cents(g,v); r[b]=cents(g,-v*(g.u(.02,1.3) if g.p(.6) else g.pick([.2,.3,.4,.5,.6])*g.u(.75,1.1)))
    if g.p(.5): r['pwages']=cents(g,g.log(500,120000)*k)
    if g.p(.25): x=g.pick([z for z in INCOME if z not in r and z!='pwages']); r[x]=cents(g,size(g,k)*(.3 if x in('gssi','pui') else 1))
    for x in SPEND[:5]:
        if g.p(.25): r[x]=cents(g,max(1.,v*g.u(.01,.35)))
    return {a:b for a,b in r.items() if b or a in('page','sage','kids')}
def some(g,k,few=False):
    q=g.r()
    if q<.2: return small(g,k)
    if q<.32: return lossy(g,k)
    r=household(g,k,few)
    if q>.985:                                                                            # large amounts that cancel to the cent or nearly: digits get lost there
        v=float(g.pick([1,2,3,5])*10**g.n(6,9)); a,b=g.pick([('stcg','ltcg'),('ltcg','stcg'),('otherprop','pbusinc'),('intrec','otherprop'),('pwages','psemp'),('dividends','nonprop')]); r[a]=r.get(a,0)+v; r[b]=r.get(b,0)-v
    return r
def seat(g,r,y,s,o,f=None,mtr=0):
    """Put a household on one of the four headers of the fixed set."""
    r=dict(r); kids=r.pop('kids',[]); f=f or g.w([('ages',82),('counts',8),('plain',5),('other',5)]); r.update(year=y,idtl=2,depx=len(kids)); r.update({'mtr':mtr} if mtr else {})
    if not r.get('sage'): r.pop('sage',0)
    for i,(a,b) in enumerate(o,1): r[f'opt{i}'],r[f'opt{i}v']=a,b
    if f in('ages','other'): r.update({AGES[i]:a for i,a in enumerate(kids[:10]) if a})
    if f=='counts': r.update({f'dep{l}':sum(a<l if l<18 else a<=l for a in kids) for l in(6,13,17,18,19)})
    if f=='other':
        r['statefip']=FIPS[s]; t=r.pop('pui',0)+r.pop('sui',0)
        if t: r['ui']=t
    else: r['state']=s
    return f,r
# ---------------------------------------------------------------- the two programs
class Asker:
    def __init__(a,A,B,procs=1): a.P=(A,B); a.procs=procs; a.bad={f:sorted(set(refused(A,','.join(h)))|set(refused(B,','.join(h)))) for f,h in FORMS.items()}
    def __call__(a,rows,which=(0,1)):
        """rows: [(form, dict)]. For each row the printed columns of both programs, or None."""
        out=[[None,None] for _ in rows]; F=defaultdict(list)
        for i,(f,r) in enumerate(rows):
            if not any(r.get(c) for c in a.bad[f]): F[f].append(i)
        for f,I in F.items():
            C=[c for c in FORMS[f] if c not in a.bad[f]]; J=[(i+1,','.join([str(i+1)]+[fmt(rows[i][1].get(c,0)) for c in C[1:]])) for i in I]; K=[C.index(c) for c in('opt1','opt1v','opt2','opt2v','mtr')]; J.sort(key=lambda t:[(f:=t[1].split(','))[k] for k in K])
            for p in which:
                h,R=run(a.P[p],','.join(C),J,2000,a.procs); H=h.split(',')[1:]
                for i,x in R.items(): out[i-1][p]=(H,x)
        return out
def num(x):
    try: return float(x)
    except ValueError: return float('nan')
def cols(z): return {k:v for k,v in zip(z[0],map(num,z[1].split(','))) if k[0]!='"'}
FLAG='v11 v12 v13 v14 v15 v16 v17 v18 v20 v21 v22 v23 v24 v25 v27 v33 v34 v35 v36 v37 v38 v39 v40 srebate senergy sctc sptcr samt qbid niit addmed cares actc'.split()
SAY=dict(v11='taxed unemployment pay',v12='taxed Social Security',v13='standard deduction',v14='exemptions',v15='exemption phase-out',v16='deduction phase-out',v17='itemized deductions',v18='federal taxable income',v20='surtax',v21='general credit',v22='child credit',v23='refundable child credit',v24='care credit',v25='earned income credit',v27='minimum tax',v33='state exemptions',v34='state standard deduction',v35='state itemized deductions',v36='state taxable income',v37='state property tax credit',v38='state care credit',v39='state earned income credit',v40='state credits',v41='state bracket')
def look(z):
    """What one program prints, as far as it can show a limit."""
    if z is None: return None
    c=cols(z); return dict(f=tuple((v>0)-(v<0) for v in(c.get(k,0.) for k in FLAG)),b=c.get('v41',0.),r=(c['frate'],c['srate']),t=(c['fiitax'],c['siitax']),a=(c['v10'],c.get('v32',0.)))
def events(p,q,dx,own):
    """Which limits lie between two amounts dx apart. p, q: (before, after, same answer). own: the printed rate is the rate on this amount."""
    E=set()
    if p[2]!=q[2]: E.add('where the change begins or ends')
    for u,v in((p[0],q[0]),(p[1],q[1])):
        if u is None or v is None: continue
        E.update(f'{SAY.get(k,k)} starts or ends' for k,m,n in zip(FLAG,u['f'],v['f']) if m!=n)
        if abs(u['b']-v['b'])>.004: E.add('state bracket')
        for j,w in enumerate(('federal','state')):
            a,b=u['r'][j],v['r'][j]; far=lambda t:t>=99 or t<=-99
            if far(a)!=far(b) or not far(a) and abs(a-b)>.15: E.add(w+' rate')
            elif own and not far(a) and abs(v['t'][j]-u['t'][j]-a*dx/100)>.06+2e-4*dx: E.add(w+' jump')
    return E
# ---------------------------------------------------------------- option 49 on amounts that the household has
BLIND=set(range(10))|{93,96,100,101,102,103,105,200,201,205,206,255}                     # who and when, not an amount
def slots(ask,s,L):
    """For each input the numbers of option 49 that change a printed amount because of that input: with low pay, with middle pay, and beside a large mortgage. The program itself is asked."""
    k=CPI[L]/CPI[2022]; amount=lambda v:float(int(v*k)); IN=INCOME[1:]+list(SP.values())+SPEND; same=lambda u,v:all(u[c]==v[c] or u[c]!=u[c] for c in u if c in v and c not in('frate','srate','ficar'))
    base=lambda w,**x:dict(mstat=2,page=67,sage=66,kids=[],pwages=amount(w),**x); full=[base(w,**{x:amount(v) for x in IN}) for w,v in((9000,2000),(30000,9000),(70000,30000))]; full+=[dict(f,kids=[2,4,8]) for f in full]
    S0=[i for i in range(10,255) if i not in BLIND]; R=ask([seat(None,f,L,s,((49,i),) if i else (),'ages') for i in [0]+S0 for f in full]); n=len(full); T=[[z and cols(z) for z in r] for r in R]
    S=[i for j,i in enumerate(S0,1) if any(T[j*n+t][p] and T[t][p] and not same(T[j*n+t][p],T[t][p]) for t in range(n) for p in(0,1))]
    PAIR=[]                                                                                 # (input, household without it, household with it)
    for w,m,v in((14000,0,5000),(70000,0,30000),(70000,30000,9000)):
        B=base(w,**({'mortgage':amount(m)} if m else {})); K=dict(B,kids=[2,4,8]); PAIR+=[] if m else [('pwages',{x:y for x,y in B.items() if x!='pwages'},B),('kids',B,K)]
        for x in IN: Z=K if x=='childcare' else B; Z=dict(Z,swages=amount(w)) if x=='childcare' else Z; PAIR.append((x,Z,dict(Z,**{x:Z.get(x,0)+amount(v)})))
    H=[h for _,a,b in PAIR for h in(a,b)]; R=ask([seat(None,h,L,s,((49,i),) if i else (),'ages') for i in [0]+S for h in H]); n=len(H); T=[[z and cols(z) for z in r] for r in R]; M=defaultdict(set)
    act=lambda j,t:any(T[j*n+t][p] and T[t][p] and not same(T[j*n+t][p],T[t][p]) for p in(0,1))
    for q,(x,_,_) in enumerate(PAIR):
        M[x].update(i for j,i in enumerate(S,1) if act(j,2*q+1) and not act(j,2*q))
    M['swages']|=M['pwages']; return {x:sorted(v) for x,v in M.items()}
class Options:
    """The options used in one block: few different ones, because rows with different options can't share a run of the program."""
    def __init__(o,g,s,L,M):
        o.M,o.s,o.L=M,s,L; V=[v for v in(1,-1,2,-2,3,-3,5,-5,8,-8,12,-12,17,-17,20,-20,25,-25,30,-30,35,-35,40,-40,45,-45) if 1960<=L-v<=2025]; o.V=[]
        while len(o.V)<min(9,len(V)): v=g.pick(V[:6]) if g.p(.4) else g.pick(V); v in o.V or o.V.append(v)
    def slot(o,g,r):
        S=sorted({i for x in r if (r[x] if x!='kids' else len(r[x])) for i in o.M.get(x,())}); return g.pick(S) if S else None
    def draw(o,g,r,scan=False):
        """An option, or two, and the year of the federal return."""
        for _ in range(20):
            F=[('49',22),('79',15),('49+79',10)]+([] if scan else [('88',28),('30',7),('49+88',6),('79+88',4),('51',5),('27',1.5),('52',2),('36',2),('75',1),('89',1),('91',1.5),('79+91',1)]); f=g.w(F)
            if '79' in f and (not o.s or not o.V): continue
            v=g.pick(o.V[:3] if f=='49+79' else o.V) if '79' in f else 0; i=o.slot(g,r) if '49' in f else 0
            if i is None: continue
            P={'49':(49,i),'79':(79,v),'88':(88,1),'30':(30,1),'51':(51,g.n(1,4)),'27':(27,g.n(1,2)),'52':(52,g.pick([1,100])),'36':(36,5000),'75':(75,g.pick([1,1000])),'89':(89,1),'91':(91,3)}; return tuple(P[z] for z in f.split('+')),o.L-v
        return ((88,1),),o.L
# ---------------------------------------------------------------- a block
def name(r):
    M=[x+(' below zero' if r[x]<0 else '') for x in r if x in MONEY and r[x] and x not in SPEND]; return 'no income' if not M else ' and '.join(M) if len(M)<3 else 'three kinds of income' if len(M)==3 else 'four or more kinds'
def kind_of(a,b):
    """Which printed columns moved and which way: only to choose among moved households."""
    if a is None or b is None or a==b: return None
    A,B=cols(a),cols(b); return tuple(k+('+' if B[k]>A[k] else '-') for k in A if k in B and A[k]!=B[k] and k not in('frate','srate','v41','year','state'))
def rounds(D):
    """One from each kind in turn, the rarest kind first."""
    L=sorted(D.values(),key=len); i=0
    while any(i<len(x) for x in L):
        for x in L:
            if i<len(x): yield x[i]
        i+=1
def change(g,r,k):
    """A household with one or two things changed."""
    r=dict(r,kids=list(r['kids']))
    for _ in range(g.pick([1,1,2])):
        M=[x for x in r if x in MONEY]; q=g.r()
        if q<.14:
            m=g.pick([1,2,3,5,6,8]); r['mstat']=m
            if m!=2: [r.pop(x,0) for x in('sage',)+tuple(SP.values())]
            else: r.setdefault('sage',age(g))
        elif q<.26: r['page']=age(g)
        elif q<.32 and r['mstat']==2: r['sage']=age(g)
        elif q<.44: r['kids']=[child(g) for _ in range(g.n(0,4))]
        elif q<.52 and r['kids']: r['kids'][int(g.r()*len(r['kids']))]=child(g)
        elif q<.62 and M: r.pop(g.pick(M))
        elif q<.72: x=g.pick(INCOME+SPEND); r[x]=cents(g,size(g,k) if x in INCOME else spend(g,r,x,sum(abs(r[z]) for z in M),k))
        elif q<.8 and M: x=g.pick(M); r[x]=cents(g,g.u(.01,4))
        elif M: x=g.pick(M); r[x]=cents(g,r[x]*g.pick([.5,.8,.9,.95,.99,1.01,1.05,1.1,1.25,2.]))
    if r['mstat']==5 and not r['kids']: r['kids']=[child(g)]                            # the program refuses a surviving spouse without a dependent
    return r
def block(a):
    PA,PB,s,L,n=a; t0=time.time(); ask=Asker(PA,PB); k=CPI[L]/CPI[2022]; g=G(SEED,s,L,'options'); M=slots(ask,s,L); O=Options(g,s,L,M); OUT=[]; law=lambda *x:G(SEED,s,L,*x); stat=Counter()
    def put(part,kind,mate,rows): OUT.extend((part,kind,mate,f,r) for f,r in rows)
    # mixed: 40 percent of the block
    H=[]; rows=[]
    for i in range(int(n*.2)):
        g=law('mixed',i); r=some(g,k); o,y=O.draw(g,r); m=0
        if g.p(.12): m=g.pick([86,17,70,12,14,20,56,57,58] if r['mstat']==2 else [17,70,12,14,20,56,57,58])
        H.append((r,o,y)); rows+=[seat(g,r,L,s,(),mtr=m),seat(g,r,y,s,o)]
    R=ask(rows); D=defaultdict(list); 
    for j,(z,(f,r)) in enumerate(zip(R,rows)):
        put('mixed',name(r),'',[(f,r)]); c=kind_of(*z)
        if c is not None: D[c,j%2].append(H[j//2]+(j%2,))
    stat['mixed moved']=sum(map(len,D.values())); moved=list(rounds(D))
    # limits: half of the bases are households that moved, if any did
    B=[]; nb=int(n*.02); mv=iter(moved[:nb//2])
    while len(B)<nb:
        i=len(B); g=law('bases',i); z=next(mv,None) if i%2 else None; r,o,y,w=z if z else (some(g,k,g.p(.6)),(),L,0)
        if z is None: 
            if i%4>1: o,y=O.draw(g,r); w=1
        o=o if w else (); y=y if w else L; r={x:v for x,v in r.items()}; X=[x for x in r if x in MONEY and abs(r[x])>=4]
        if not X: r['pwages']=float(int(size(g,k))+50); X=['pwages']
        inc=[x for x in X if x not in SPEND]; x=g.pick(inc) if inc and g.p(.72) else g.pick(X)
        so=tuple(t for t in o if t[0] in(49,79))                                          # tables and rounding (88, 30) hide a limit: look for it without them, then stand on it with them
        top=abs(r[x])*g.pick([1.3,2.,2.,3.]); sg=-1 if r[x]<0 else 1; step=max(1,int(top*100/36)); P=sorted({0}|{(j*step//100)*100+g.pick([0,0,50,37]) for j in range(1,37)}); B.append(dict(r=r,o=o,so=so,y=y,x=x,P=P,sg=sg,g=g))
    def at(b,c,o=None,m=None):
        r=dict(b['r']); r[b['x']]=b['sg']*c/100; f,q=seat(None,r,b['y'],s,b['so'] if o is None else o,'ages'); 
        if m is None: m=RATE.get(b['x'],0)
        if m and m!=85: q['mtr']=m
        return f,q
    def see(L_): return [(look(u),look(v),u==v) for u,v in ask(L_)]
    J=[(b,c) for b in B for c in b['P']]; S=see([at(b,c) for b,c in J]); i=0; T=[]; seen=Counter()
    for b in B:
        N=len(b['P']); W=S[i:i+N]; i+=N; own=b['x'] in RATE; C=[(b['P'][j],b['P'][j+1],W[j],W[j+1],e) for j in range(N-1) for e in sorted(events(W[j],W[j+1],(b['P'][j+1]-b['P'][j])/100,own))]; b['C']=C
    for turn in range(4):                                                                  # up to four limits a household, the rarest sort first
        for b in B:
            C=[c for c in b['C'] if (id(b),c[0],c[4]) not in seen]
            if not C: continue
            c=min(C,key=lambda c:(seen[c[4]]*(1 if c[4].startswith(('state','where','s')) or not s else 2.5),b['g'].r())); seen[c[4]]+=1; seen[id(b),c[0],c[4]]+=1; T.append([b,*c])
    for _ in range(14):
        U=[t for t in T if t[2]-t[1]>1]
        if not U: break
        Q=[]
        for t in U: lo,hi=t[1],t[2]; Q.append(sorted({lo+(hi-lo)*z//4 for z in(1,2,3)}-{lo,hi}))
        S=see([at(t[0],c) for t,q in zip(U,Q) for c in q]); i=0
        for t,q in zip(U,Q):
            W=[(t[1],t[3])]+list(zip(q,S[i:i+len(q)]))+[(t[2],t[4])]; i+=len(q); E=[events(u[1],v[1],(v[0]-u[0])/100,t[0]['x'] in RATE) for u,v in zip(W,W[1:])]; j=next((j for j,e in enumerate(E) if t[5] in e),None)
            if j is None: t[1]=t[2]=-1; continue                                          # gone when looked at closely
            t[1],t[3],t[2],t[4]=W[j]+W[j+1]
    LIM=Counter(); done=set()
    for t in T:
        b,lo,hi=t[0],t[1],t[2]
        if lo<0: stat['lost']+=1; continue
        c=min((lo,hi),key=lambda c:(c%100!=0,c%50!=0,c%10!=0)); stat['limits']+=1; key=(id(b),c)
        if key in done: continue
        done.add(key); u=t[4][1] or t[4][0]
        if u:
            for v in u['a']:
                if v>=1000 and abs(v-round(v))<.02: LIM[round(v)]+=1
        m=RATE.get(b['x'],0) if b['g'].p(.5) else 0
        put('limits',t[5],b['x'],[at(b,c+d,b['o'],m) for d in(-100,-50,-1,0,1,50,100) if c+d>=0])
        if b['g'].p(.6):                                                                   # a small second income beside the limit, without an option and left out of federal income with option 49
            g=b['g']; x=g.pick([z for z in INCOME if z not in b['r'] and z!='pwages']); v=g.pick([.01,.5,1.,1.,100.,float(g.n(2,3000))]); b2=dict(b,r=dict(b['r'],**{x:v})); d=g.pick([0,0,-1,1]); d=d if c+d>0 else 0; rest=[t for t in b['so'] if t[0]==79]; put('limits',t[5]+' beside a small second income',b['x'],[at(b2,c+d,rest,m)]+[at(b2,c+d,[(49,i)]+rest,m) for i in M.get(x,())[-1:]])
    # total income at the half cent beside a limit
    if L>=1990:
        TL=[v for v,_ in sorted(LIM.items(),key=lambda t:(t[0]%1000!=0,t[0]%100!=0,-t[1],t[0]))[:40]]+ROUND
        for i in range(int(n*.02)):
            g=law('half',i); r=people(g); o,y=((),L) if i%2 else O.draw(g,dict(r,pbusinc=1.,pensions=1.)) if g.p(.3) else (((88,1),),L)      # half without an option
            if y<1990: o,y=((88,1),),L
            r=dict(r); two=r['mstat']==2 and g.p(.3); lim=g.pick(TL); x=g.pick(['ssemp','sbusinc','sprofinc'] if two else ['psemp','pbusinc','pprofinc']); z=g.pick(['pensions','intrec','otherprop']); a=g.u(.2,.97); T0=lim+(.005 if g.p(.8) else -.005)+g.u(-6e-5,6e-5); best=None
            for _ in range(400):
                v=float(g.n(int(lim*max(.02,a-.03)),int(lim*(a+.03)))); rest=T0-v+half(y,v); w=int(rest*100+.5)/100; e=abs(rest-w)
                if best is None or e<best[0]: best=(e,v,w)
                if e<1e-5: break
            _,r[x],r[z]=best; put('half-cent',f'total {lim:.0f}' if lim in ROUND else 'total at a limit found',x,[seat(g,r,y,s,o)])
    # neighbours of the households that moved
    for i in range(int(n*.17) if moved else 0):
        g=law('near',i); r,o,y,w=moved[i%len(moved)]; r=change(g,r,k); o2,y2=(o,y) if g.p(.6) else O.draw(g,r)
        if any(a==49 for a,_ in o2) and dict(o2)[49] not in {j for x in r for j in M.get(x,())}: o2,y2=((88,1),),L
        put('neighbours',name(r),'',[seat(g,r,L,s,())] if i%2 else [seat(g,r,y2,s,o2)])
    # the same household twice says nothing
    X=set(); K=[]
    for part,kind,mate,f,r in OUT:
        l=','.join(fmt(r.get(c,0)) for c in FORMS[f][1:])
        if (f,l) in X: continue
        X.add((f,l)); K.append((part,kind,mate,f,l,'opt1' not in r))
    stat.update(households=len(K),plain=sum(t[5] for t in K),seconds=int(time.time()-t0)); return s,L,K,dict(stat),{k:v for k,v in M.items()},dict(seen=dict((e,c) for e,c in seen.items() if isinstance(e,str)))
if __name__=='__main__':
    A,B,J,O=sys.argv[1:5]; os.makedirs(O,exist_ok=True); from multiprocessing import get_context; Pool=get_context('fork').Pool; BL=json.load(open(J))['blocks']; per=min(ALL,int(os.environ.get('TOTAL','6000000'))//max(1,len(BL))); fh={}; F=defaultdict(list); info=[]; i0=0; t0=time.time()
    with Pool(int(os.environ.get('PROCS','4'))) as P:
        for s,L,K,stat,M,seen in P.imap(block,[(A,B,b['state'],b['year'],per) for b in BL],chunksize=1):
            for part,kind,mate,f,l,_ in K:
                i0+=1; c=l.split(','); C=FORMS[f]; F[part,f].append(([c[C.index(x)-1] for x in('opt1','opt1v','opt2','opt2v','mtr')],i0,f'{kind},{mate},1|{i0},{l}'))
            info.append(dict(state=s,year=L,**stat,slots=M,limits_by_sort=seen['seen'])); print(f'state {s} year {L}',stat,f'{time.time()-t0:.0f}s',flush=True)
    for (part,f),R in sorted(F.items()):
        R.sort(key=lambda t:t[:2])
        with gzip.open(f'{O}/{part}-{f}.txt.gz','wt',compresslevel=4) as h: h.write('#'+','.join(FORMS[f])+'\n'); h.writelines(t[2]+'\n' for t in R)
    json.dump(dict(seed=SEED,rows=i0,per_block=per,blocks=info),open(f'{O}/manifest.json','w'),indent=1); print('households',i0)
