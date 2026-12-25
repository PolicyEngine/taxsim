"""gen.py OUT_DIR [PART,...]: the fixed set of households. No tax law is read or applied here, and no example from a report is in it.
Two parts, see README.md: 'ordinary' (weighted, shares from shares.json) and 'edges' (each kind of input on its own and in pairs).
OUT_DIR/<part>-<header>.txt.gz: first line '#' + the CSV header, then one line a household: kind,mate,weight|CSV line.
Every piece has its own random stream, named by part, kind, state and year, so a new kind changes no old row but its number.
Only random() of the Mersenne Twister and plain arithmetic are used: no logarithm, so every machine gives the same file.
"""
import gzip,hashlib,json,os,random,sys
from math import fsum                 # sum() of fractions differs between Python versions, fsum doesn't
from collections import Counter,defaultdict
SEED=20261225; HERE=os.path.dirname(os.path.abspath(__file__)); SH=json.load(open(f'{HERE}/shares.json'))
# consumer prices, yearly, rounded: they only scale amounts
CPI=dict(zip(range(1960,2026),[29.6,29.9,30.2,30.6,31.0,31.5,32.4,33.4,34.8,36.7,38.8,40.5,41.8,44.4,49.3,53.8,56.9,60.6,65.2,72.6,82.4,90.9,96.5,99.6,103.9,107.6,109.6,113.6,118.3,124.0,130.7,136.2,140.3,144.5,148.2,152.4,156.9,160.5,163.0,166.6,172.2,177.1,179.9,184.0,188.9,195.3,201.6,207.3,215.3,214.5,218.1,224.9,229.6,233.0,236.7,237.0,240.0,245.1,251.1,255.7,258.8,271.0,292.7,304.7,313.7,322.0]))
AGES=[f'age{i}' for i in range(1,11)]
BASE='taxsimid year mstat page sage depx pwages swages psemp ssemp dividends intrec stcg ltcg otherprop nonprop pensions gssi transfers rentpaid proptax otheritem childcare mortgage scorp pbusinc sbusinc pprofinc sprofinc idtl mtr opt1 opt1v opt2 opt2v'.split()
# four headers, because TAXSIM refuses ageN next to depNN; gifts stand last, so that a program without those two columns can be given the rest
FORMS={'ages':BASE+['state','pui','sui']+AGES+['charcash','charprop'],
       'counts':BASE+['state','pui','sui','dep6','dep13','dep17','dep18','dep19','charcash','charprop'],
       'plain':BASE+['state','pui','sui','charcash','charprop'],
       'other':BASE+['statefip','ui']+AGES+['charcash','charprop']}
FIPS=[0,1,2,4,5,6,8,9,10,11,12,13,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,44,45,46,47,48,49,50,51,53,54,55,56]
SPECIAL=[55,59,60,62,64,65,66,70]
QUANT=[(0,.15),(.05,.23),(.1,.32),(.25,.54),(.5,1.),(.75,1.84),(.9,3.2),(.95,4.4),(.99,8.),(1,20.)]    # a long right tail around 1
class G:
    def __init__(s,*k): s.r=random.Random(int.from_bytes(hashlib.sha256('|'.join(map(str,(SEED,)+k)).encode()).digest()[:8],'big')).random
    def p(s,x): return s.r()<x
    def u(s,a,b): return a+(b-a)*s.r()
    def n(s,a,b): return a+int(s.r()*(b-a+1))
    def pick(s,L): return L[int(s.r()*len(L))]
    def w(s,L):
        q=s.r()*fsum(w for _,w in L)
        for v,w in L:
            q-=w
            if q<0: return v
        return L[-1][0]
    def log(s,lo,hi):                     # as many between 1,000 and 2,000 as between 2,000 and 4,000
        P=[lo]
        while P[-1]*2<hi: P.append(P[-1]*2)
        P.append(hi); i=int(s.r()*(len(P)-1)); return s.u(P[i],P[i+1])
    def mult(s):
        q=s.r()
        for (a,x),(b,y) in zip(QUANT,QUANT[1:]):
            if q<=b: return (x+(y-x)*(q-a)/(b-a))/1.5
        return 20/1.5
def money(g,v): return float(int(v+.5)) if g.p(.5) else int(v*100+.5)/100
SPOUSE={'swages','ssemp','sbusinc','sprofinc','sui'}
def finish(g,r,y,s,o,exact=False):
    """Put the household on one of the four headers. Half of the amounts are whole dollars, unless they are exact already."""
    for k in () if exact else [k for k,v in r.items() if k in MONEY and v]: r[k]=(1 if r[k]>0 else -1)*money(g,abs(r[k]))
    r.update(year=y,idtl=2); kids=r.pop('kids',[]); r['depx']=len(kids)
    for i,(a,b) in enumerate(o,1): r[f'opt{i}'],r[f'opt{i}v']=a,b
    if g.p(.1): r['mtr']=g.pick([86,86,17,17,70,70,11,12,14,20,22,56,57,58,59,60,62,63,65,68] if r['mstat']==2 else [17,17,70,70,11,12,14,20,22,56,57,58,59,60,62,63,65,68])
    f=g.w([('ages',82),('counts',8),('plain',5),('other',5)])
    if len(kids)>10: f='plain'
    if f in('ages','other'):
        for i,a in enumerate(kids[:10]): r[AGES[i]]=a
    if f=='counts':
        for lim in(6,13,17,18,19): r[f'dep{lim}']=sum(a<lim if lim<18 else a<=lim for a in kids)
    if f=='other':
        r['statefip']=FIPS[s]; t=r.pop('pui',0)+r.pop('sui',0)
        if t: r['ui']=t
    else: r['state']=s
    return f,r
MONEY=set('pwages swages psemp ssemp dividends intrec stcg ltcg otherprop nonprop pensions gssi transfers rentpaid proptax otheritem childcare mortgage scorp pbusinc sbusinc pprofinc sprofinc pui sui charcash charprop'.split())
def shift(g,y,state):
    for _ in range(40):
        s=g.pick([-40,-30,-20,-12,-6,-3,-2,-1,1,2,3,6,12,20,30,40])
        if (1977 if state else 1960)<=y+s<=2025: return s
    return 1977-y if y<1977 else -1
DROP=[11,12,14,15,17,20,21,50,51,54,56,68,70,79,82,85,86,91,216]    # option 49: the program's numbers for incomes and deductions
def option(g,y,state,ordinary=False):
    q=g.r()
    if ordinary: return ((88,1),) if q<.5 else ((30,1),) if q<.75 else ((51,1),) if q<.81 else ((51,2),) if q<.87 else ((27,1),) if q<.93 else ((79,shift(g,y,state)),)
    for o,w in ((lambda:((88,1),),.22),(lambda:((30,1),),.12),(lambda:((49,g.pick(DROP)),),.17),(lambda:((51,g.n(1,4)),),.09),(lambda:((79,shift(g,y,state)),),.14),(lambda:((27,g.n(1,2)),),.03),(lambda:((75,g.pick([1,1000])),),.02),(lambda:((91,3),),.02),(lambda:((52,g.pick([1,100])),),.03),(lambda:((36,5000),),.02),(lambda:((89,1),),.02),
        (lambda:((49,g.pick(DROP)),(79,shift(g,y,state))),.04),(lambda:((49,g.pick(DROP)),(88,1)),.03),(lambda:((79,shift(g,y,state)),(88,1)),.03),(lambda:((51,g.n(1,2)),(88,1)),.01),(lambda:((79,shift(g,y,state)),(30,1)),.01)):
        q-=w
        if q<0: return o()
    return ((88,1),)
# ---------------------------------------------------------------- ordinary
LO=[0,1,10e3,25e3,50e3,75e3,100e3,200e3,500e3,1e6]; HI=[1,10e3,25e3,50e3,75e3,100e3,200e3,500e3,1e6,8e6]
QC=[.04,.10,.15,.19,.14,.10,.14,.08,.04,.02]                                            # income classes as drawn; the weight puts the shares right
QS=dict(single=.24,claimed=.08,head=.13,couple=.34,surviving=.06,separate=.15)
CLAIMED=[.2,.35,.08,.02,.01,.01,0,0,0,0]                                                # assumed: singles whom somebody else claims
YOUNG=[(17,24,.17),(25,34,.27),(35,44,.24),(45,54,.20),(55,59,.12)]; OLD=[(60,64,.26),(65,69,.24),(70,74,.19),(75,79,.14),(80,90,.17)]    # assumed
def ages(kind,e):
    if kind=='claimed': return {**{a:.88/7 for a in range(17,24)},**{a:.12/67 for a in range(24,91)}}
    return {a:w/(hi-lo+1)*(1-e if L is YOUNG else e) for L in(YOUNG,OLD) for lo,hi,w in L for a in range(lo,hi+1)}
def draw(g,P): return g.w(list(P.items()))
SPAN={d:.12 if abs(d)<=1 else .07 if abs(d)<=3 else .04 if abs(d)<=5 else .015 for d in range(-12,13)}; _t=fsum(SPAN.values()); SPAN={d:v/_t for d,v in SPAN.items()}    # assumed: age of the spouse less that of the first
def ordinary(st,y,n):
    k=CPI[y]/CPI[2022]
    for i in range(n):
        g=G('ordinary',st,y,i); c=g.w(list(enumerate(QC))); C=SH['classes'][c]; has,mean=C['has'],C['mean']; w=C['share']/QC[c]*(SH['state'][st]*51 if st else 1)
        rest=max(0,1-C['single']-C['couple']-C['head']); PS=dict(single=C['single']*(1-CLAIMED[c]),claimed=C['single']*CLAIMED[c],head=C['head'],couple=C['couple'],surviving=rest*.02,separate=rest*.98)
        q={a:b for a,b in QS.items() if PS[a]>0}; t=fsum(q.values()); m=draw(g,q); w*=PS[m]/(q[m]/t)
        P=ages(m,C['elderly']); a=g.pick(SPECIAL) if g.p(.4) else draw(g,P); w*=P[a]/(.6*P[a]+.4/len(SPECIAL)*(a in SPECIAL)); r=dict(mstat=dict(single=1,claimed=8,head=1+2*(i//2%2),couple=2,surviving=5,separate=6)[m],page=a); old=a>=60; b=0
        if m=='couple':
            side=[d for d in SPAN if d and any(min(a,a+d)<L<=max(a,a+d) for L in(60,62,65,66,70))]; d=g.pick(side) if side and g.p(.25) else draw(g,SPAN); w*=SPAN[d]/((.75 if side else 1)*SPAN[d]+(.25/len(side) if d in side else 0)); b=r['sage']=max(17,a+d)
        kids=g.w([(1,55),(2,30),(3,11),(4,4)]) if m in('head','surviving') else g.w([(1,38),(2,40),(3,15),(4,5),(5,2)]) if m=='couple' and g.p(.08 if old else .5) or m=='separate' and g.p(.04 if old else .2) else 0
        r['kids']=[g.n(1,18) if (z:=g.r())<.88 else g.n(19,23) if z<.97 else g.n(24,85) for _ in range(kids)]; two=m=='couple'; e=C['elderly']
        def split(x):                       # a share for each age group that gives x together, x*f for the old
            return lambda f:min(.95,x*f) if old else max(0,min(.98,(x-e*min(.95,x*f))/(1-e)))
        v={}; wage=split(has['wages'])(.5) if m!='claimed' else .9; T={}
        if g.p(wage): T['wages']=mean['wages']*g.mult()
        if g.p(split(has['interest'])(1.4)): T['intrec']=mean['interest']*g.mult()
        if g.p(split(has['dividends'])(1.4)): T['dividends']=mean['dividends']*g.mult()
        if g.p(split(1-(1-has['ira'])*(1-has['pension']))(2.4)): T['pensions']=mean['pension']*g.mult()
        if g.p(has['unemployment']): v['pui']=mean['unemployment']*g.mult()
        if g.p(has['gains']): T['ltcg' if g.p(.85) else 'stcg']=abs(mean['gains'])*g.mult()
        if c>0 and g.p(has['business']): T[g.w([('psemp',50),('pbusinc',35),('pprofinc',15)])]=abs(mean['business'])*g.mult()
        if c>0 and g.p(has['partnership']): x=g.w([('scorp',50),('pbusinc',35),('pprofinc',15)]); T[x]=T.get(x,0)+abs(mean['partnership'])*g.mult()
        if g.p(.06): T['otherprop']=.12*(LO[c]+HI[c])/2*g.mult()+500
        if g.p(.02): T['nonprop']=.1*(LO[c]+HI[c])/2*g.mult()+300
        ss=lambda z:.03 if z<62 else .35 if z<65 else .6 if z<67 else .92                 # assumed
        ben=(g.p(ss(a)) and 21000*(.4+.6*g.u(0,1.6)) or 0)+(two and g.p(ss(b)) and 15000*(.4+.6*g.u(0,1.6)) or 0)
        if c>0 and not T: T['wages' if a<66 else 'pensions']=1.
        if c>0:                             # stretch the incomes to the class the household was drawn in
            t=fsum(T.values()); x=g.u(LO[c],HI[c]) if c<9 else g.log(1e6,8e6); T={h:u*x/t for h,u in T.items()}
        elif g.p(.5): T[g.w([('psemp',35),('pbusinc',20),('scorp',20),('otherprop',25)])]=-30000*g.mult()
        if c>0 and g.p(.2):                 # losses beside other income
            x=g.pick(['psemp','pbusinc','scorp','otherprop']); T.setdefault(x,-(2000+.1*LO[c])*g.mult())
        if c>0 and has['gains'] and g.p(has['gains']*.3): T.setdefault(g.pick(['stcg','ltcg']),-4000*g.mult())
        W=T.pop('wages',0)
        if two and W and g.p(.4 if old else .66): z=g.u(.1,.9); v['pwages'],v['swages']=W*z,W*(1-z)
        elif W: v['pwages']=W
        for h,sp in(('psemp','ssemp'),('pbusinc','sbusinc'),('pprofinc','sprofinc')):
            if h in T and two and (z:=g.r())<.4:
                if z<.25: T[sp]=T.pop(h)
                else: T[sp]=T[h]*.4; T[h]*=.6
        if two and 'pui' in v and g.p(.4): v['sui']=v.pop('pui')
        v.update(T)
        if ben: v['gssi']=ben
        if g.p(.05): v['transfers']=5000*g.mult()
        own=g.p((.3 if a<35 else .6 if a<65 else .78)*(1.2 if two else .75)*(.6 if c<3 else 1))
        if own and m!='claimed':
            v['proptax']=(1500+.012*min(HI[c],1e6))*g.mult()
            if g.p(.65 if a<65 else .3): v['mortgage']=(4000+.03*min(HI[c],6e5))*g.mult()
        elif g.p(.75) and m!='claimed': v['rentpaid']=(7000+.05*min(HI[c],3e5))*g.mult()
        if g.p(min(.9,.2+has['gifts'])): v['charcash']=(200+.02*min(HI[c],2e6))*g.mult()
        if g.p(.03+.1*(c>7)): v['charprop']=(200+.02*min(HI[c],2e6))*g.mult()
        if g.p(.05): v['otheritem']=(1000+.03*min(HI[c],5e5))*g.mult()
        if any(x<13 for x in r['kids']) and W and g.p(.3): v['childcare']=5000*g.mult()
        r.update({h:x*k for h,x in v.items()}); f,r=finish(g,r,y,st,option(g,y,st,True) if i%2 else ()); yield f,'household','',w,r
# ---------------------------------------------------------------- edges
SPENDING={'rentpaid','proptax','otheritem','childcare','mortgage','charcash','charprop','transfers','otheritem_neg'}
KINDS=[]
for x in 'pwages swages psemp ssemp pbusinc sbusinc pprofinc sprofinc scorp dividends intrec stcg ltcg otherprop nonprop pensions gssi pui sui'.split():
    KINDS.append(x)
    if x in('psemp','ssemp','pbusinc','sbusinc','pprofinc','sprofinc','scorp','stcg','ltcg','otherprop','nonprop','intrec'): KINDS.append(x+'_neg')
KINDS+='transfers rentpaid proptax otheritem childcare mortgage charcash charprop'.split()
RANGE=dict(gssi=(2000,60000),pui=(500,40000),sui=(500,40000),transfers=(500,40000),rentpaid=(1000,40000),proptax=(200,40000),childcare=(200,20000),mortgage=(500,60000),charcash=(50,200000),charprop=(50,200000),otheritem=(100,60000))
CLASS=[(100,8e3),(8e3,30e3),(30e3,90e3),(30e3,90e3),(90e3,300e3),(300e3,1e6),(1e6,6e6)]    # 2022 dollars
def people(g,couple=None,kids=None,m=None):
    m=m or (2 if couple else g.w([(1,25),(2,30),(3,7),(1.5,5),(5,8),(6,15),(8,10)])); a=g.w([(0,45),(1,10),(2,45)]); a=g.pick(SPECIAL) if a==0 else g.n(17,24) if a==1 else g.n(25,90); r=dict(mstat=int(m),page=a)
    if m==8 and g.p(.7): r['page']=g.n(17,24)
    if m==2:
        q=g.r(); L=g.pick(SPECIAL)
        if q<.35: r['page'],r['sage']=(L-g.n(1,6),L+g.n(0,6)) if g.p(.5) else (L+g.n(0,6),L-g.n(1,6))
        else: r['sage']=max(17,min(90,a+g.n(-5,5))) if q<.8 else g.n(17,90)
    n=kids if kids is not None else g.n(1,3) if m in(1.5,3,5) else g.n(1,4) if g.p({2:.4,6:.3,8:.03}.get(m,0)) else 0
    r['kids']=[child(g) for _ in range(n)]; return r
def child(g): return g.w([(g.pick([1,2,3,4,5,6,7]),35),(g.pick([12,13,14,15,16,17,18,19]),40),(g.n(8,11),10),(g.pick([20,21,22,23,24,25]),10),(g.n(26,88),5)])
def value(g,kind,c):
    x=kind.removesuffix('_neg'); lo,hi=RANGE.get(x) or CLASS[c]
    if x in RANGE and x!='gssi':                                  # spending goes up with the income class, slowly
        t=(hi/lo)
        while t>64: lo*=2; t=hi/lo
        lo,hi=lo*(1+c*.5),min(hi,lo*(8+c*8)); hi=max(hi,lo*2)
    return x,(-1 if kind.endswith('_neg') else 1)*g.log(lo,hi)
def add(r,x,v): r[x]=r.get(x,0)+v
def level(g): return g.w([(0,12),(1,24),(2,38),(4,16),(5,8),(6,2)])
def emit(g,r,y,s,i,kind,mate=''):
    k=CPI[y]/CPI[2022]
    for x in list(r):
        if x in MONEY: r[x]*=k
    f,r=finish(g,r,y,s,option(g,y,s) if i%2 else ()); return f,kind,mate,1,r
PLACES=[(s,y) for s in range(52) for y in range(1977,2026)]; EARLY=range(1960,1977)
def place(g):                                                     # one state and year at random; before 1977 there is no state tax
    y=g.n(1960,2025); return (0 if y<1977 or g.p(.03) else g.n(1,51)),y
def alone(n=6):                                                   # one kind of input, nothing else; spending needs an income, so wages or a pension stand beside it
    for kind in KINDS:
        for s,y in PLACES:
            for i in range(n): yield one(kind,s,y,i,'alone')
        for y in EARLY:
            for i in range(24): yield one(kind,0,y,i,'alone')
def one(kind,s,y,i,part):
    g=G(part,kind,s,y,i); c=(i+s+y)%5 if i<5 else g.pick([5,5,6]); c=[0,1,2,3,4][c] if i<5 else c; r=people(g,kind.removesuffix('_neg') in SPOUSE); x,v=value(g,kind,c); add(r,x,v); mate=''
    if x in SPENDING: mate='pensions' if r['page']>64 and g.p(.6) else 'pwages'; add(r,mate,g.log(*CLASS[c]))
    if x=='childcare' and not any(a<13 for a in r['kids']): r['kids']=[g.n(1,12)]+r['kids'][:2]
    if part=='with-wages':
        mate='pwages'; add(r,'pwages',g.log(*CLASS[level(g)]))
        if r['mstat']==2 and x not in SPOUSE and g.p(.5): add(r,'swages',g.log(*CLASS[g.n(0,2)]))
    return emit(g,r,y,s,i,kind,mate)
def with_wages():                                                 # the same kinds beside ordinary wages
    for kind in KINDS:
        if kind in('pwages','swages') or kind in SPENDING: continue
        for s,y in PLACES:
            for i in range(2): yield one(kind,s,y,i,'with-wages')
def pairs(n=250):                                                 # every two kinds together
    for i1,k1 in enumerate(KINDS):
        for k2 in KINDS[i1+1:]:
            if k1.removesuffix('_neg')==k2.removesuffix('_neg'): continue
            for i in range(n):
                g=G('pairs',k1,k2,i); s,y=place(g); c=level(g); r=people(g,{k1.removesuffix('_neg'),k2.removesuffix('_neg')}&SPOUSE)
                for k in(k1,k2): add(r,*value(g,k,c if g.p(.6) else level(g)))
                if {k1,k2}<=SPENDING or g.p(.3): add(r,'pwages',g.log(*CLASS[c]))
                yield emit(g,r,y,s,i,k1,k2)
GAIN=['ltcg','ltcg','stcg','dividends','otherprop','intrec']; LOSS=['psemp_neg','pbusinc_neg','pprofinc_neg','scorp_neg','otherprop_neg','stcg_neg','ltcg_neg','nonprop_neg']; GIVE=['charcash','charprop','mortgage','proptax','otheritem']
def losses(n=40):                                                 # income from property, a loss, and things that can be deducted
    for s,y in PLACES+[(0,y) for y in EARLY]:
        for i in range(n):
            g=G('losses',s,y,i); r=people(g); c=g.w([(1,10),(2,40),(4,35),(5,12),(6,3)]); u=g.pick(GAIN); l=g.pick(LOSS)
            while l.startswith(u): l=g.pick(LOSS)
            add(r,*value(g,u,c)); x,v=value(g,l,max(0,c-g.n(0,2))); add(r,x,v)
            for d in sorted({g.pick(GIVE) for _ in range(g.n(0,3))}): add(r,*value(g,d,c))
            if g.p(.35): add(r,'pwages',g.log(*CLASS[g.n(0,2)]))
            yield emit(g,r,y,s,i,u+' and a loss',l)
def older(n=24):                                                  # Social Security under, between and over the amounts at which it is taxed, with pensions, wages, interest
    for s,y in PLACES+[(0,y) for y in EARLY]:
        k=CPI[y]/CPI[2022]
        for i in range(n):
            g=G('older',s,y,i); r=people(g); a,b=(r['page'],r.get('sage',0))
            if r['mstat']!=8 and a<50: r['page']=g.pick(SPECIAL) if g.p(.6) else g.n(55,90)
            ben=g.log(3000,34000)*(1.5 if r['mstat']==2 and g.p(.5) else 1); lim=g.pick([32000,44000] if r['mstat']==2 else [0,25000] if r['mstat']==6 else [25000,34000]); at=lim*{0:g.u(.2,.95),1:1.,2:g.u(1.05,1.5),3:g.u(1.5,5)}[z:=i//2%4]+(g.u(-700,700) if z==1 else 0)
            r['gssi']=ben; rest=max(0,at/k-ben/2); m=g.pick(['pensions','pensions','pensions','pwages','intrec','dividends','ltcg','pbusinc','psemp','otherprop'])    # the limits are in dollars of the year, the rest is scaled below
            if rest:
                h=g.u(.3,1) if g.p(.5) else 1; add(r,m,rest*h)
                if h<1: add(r,g.pick(['pensions','intrec','pwages','ltcg']),rest*(1-h))
            for d,p in(('proptax',.35),('rentpaid',.2),('transfers',.06),('charcash',.2),('otheritem',.1)):
                if g.p(p): add(r,*value(g,d,2))
            yield emit(g,r,y,s,i,'older: benefits '+('under the limits','at a limit','over the limits','well over')[z],m)
def families(n=20):                                               # dependents of every age that matters, low and middle pay, child care
    for s,y in PLACES+[(0,y) for y in EARLY]:
        for i in range(n):
            g=G('families',s,y,i); c=g.w([(1,12),(2,14),(3,22),(4,18),(5,14),(6,10),(9,6),(12,4)]); m=g.w([(1.5,25),(3,20),(2,35),(5,8),(6,10),(8,2)]); r=people(g,None,c,m); src=g.w([('pwages',70),('psemp',8),('pbusinc',8),('pui',6),('pensions',4),('sprofinc' if m==2 else 'pprofinc',4)]); add(r,src,g.log(2000,120000))
            if m==2 and g.p(.6): add(r,'swages',g.log(2000,70000))
            if g.p(.5): add(r,*value(g,'childcare',2))
            for d,p in(('rentpaid',.3),('proptax',.25),('transfers',.1),('intrec',.15)):
                if g.p(p): add(r,*value(g,d,1))
            yield emit(g,r,y,s,i,f'family of {c if c<5 else "5 and more"} dependents',src)
def nothing(n=6):                                                 # no income at all, some with rent, property tax or transfers
    for s,y in PLACES+[(0,y) for y in EARLY]:
        for i in range(n):
            g=G('nothing',s,y,i); r=people(g); d=g.pick(['','','rentpaid','proptax','transfers'])
            if d: add(r,*value(g,d,0))
            yield emit(g,r,y,s,i,'no income',d)
def many(n=12):                                                   # four to seven kinds at once
    for s,y in PLACES+[(0,y) for y in EARLY]:
        for i in range(n):
            g=G('many',s,y,i); r=people(g); c=level(g)
            for _ in range(g.n(4,7)):
                k=g.pick(KINDS)
                if k.removesuffix('_neg') in SPOUSE and r['mstat']!=2 or k.removesuffix('_neg') in r: continue
                add(r,*value(g,k,c if g.p(.6) else level(g)))
            yield emit(g,r,y,s,i,'four to seven kinds')
def shifted(n=40):                                                # years before 1977 under a later state law: option 79 only
    for y in EARLY:
        for s in range(1,52):
            for i in range(n):
                g=G('shifted',s,y,i); r=people(g); c=level(g); k=g.pick(['pwages','pwages','pensions','ltcg','pbusinc','intrec']); add(r,*value(g,k,c))
                if g.p(.4): add(r,*value(g,g.pick(GIVE),c))
                kk=CPI[y]/CPI[2022]
                for x in list(r):
                    if x in MONEY: r[x]*=kk
                q=g.r(); o=((79,shift(g,y,s)),)+(((88,1),) if q<.25 else ((49,g.pick(DROP)),) if q<.4 else ())
                f,r=finish(g,r,y,s,o); yield f,'before 1977 with a later state law',k,1,r
def sheltered(n=40,early=600):                                    # a capital gain and a loss about as large as the taxed part of the gain: little income, much untaxed gain
    for s,y in PLACES+[(0,y) for y in EARLY]:
        for i in range(early if 1977<=y<=1986 else n):            # more of them while part of a gain was untaxed and state taxes are calculated
            g=G('sheltered',s,y,i); r=people(g); v=g.log(*CLASS[g.w([(3,15),(4,60),(5,20),(6,5)])]); l=g.pick([x for x in LOSS if x!='ltcg_neg']).removesuffix('_neg')
            gift=g.log(300,20000) if g.p(.7) or i%4 else 0; few=1.
            if i%4:                                               # three in four: the gain less the loss is a round amount or up to one and a half times the gifts more
                q=g.pick([.4,.4,.4,.5,.6])*g.u(.8,1.15); v=(g.pick([15e3,20e3,25e3,30e3,40e3,50e3,60e3,75e3,100e3])/(CPI[y]/CPI[2022])+gift*g.u(0,1.5))/(1-q); few=.5
            else: q=g.pick([.4,.4,.5,1.])*g.u(.75,1.2)
            add(r,'ltcg',v); add(r,l,-v*q)
            if gift: add(r,g.pick(['charcash','charcash','charprop']),gift)
            for d,p in(('proptax',.2*few),('mortgage',.15*few),('otheritem',.1*few),('dividends',.1*few),('pwages',.15*few)):
                if g.p(p): add(r,d,g.log(200,12000))
            yield emit(g,r,y,s,i,'gain sheltered by a loss',l)
SSBASE=dict(zip(range(1990,2026),[51300,53400,55500,57600,60600,61200,62700,65400,68400,72600,76200,80400,84900,87000,87900,90000,94200,97500,102000,106800,106800,106800,110100,113700,117000,118500,118500,127200,128400,132900,137700,142800,147000,160200,168600,176100]))
def half(y,x,wages=0):                                            # the deduction for half of the self-employment tax. It only serves to place a total at a round amount; were it wrong, the household would stand beside the amount
    if y<1990: return 0.
    e=.9235*x; hi={1990:51300,1991:125000,1992:130200,1993:135000}.get(y,1e18); return .062*min(e,max(0,SSBASE[y]-wages))+.0145*min(e,max(0,hi-wages))
ROUND=[10e3,15e3,20e3,25e3,30e3,40e3,50e3,60e3,75e3,100e3,125e3,150e3,200e3,250e3,500e3,1e6]
def limits(n=24,more=16):                                                 # total income at a round amount: on it, a dollar or a cent beside it, or at the half cent where rounding turns. Dollars of the year, not scaled
    for s,y in PLACES+[(0,y) for y in EARLY]:
        for L in ROUND:
            for i in range(n+more if y>=1990 else n):
                g=G('limits',s,y,L,i); r=people(g); o=option(g,y,s) if i%2 else (); near=g.pick([0,.01,-.01,1,-1])
                if i%6<4 or i>=n:                                         # two thirds with business income; its self-employment tax gives totals with parts of a cent
                    two=r['mstat']==2 and g.p(.3); x=g.pick(['ssemp','sbusinc','sprofinc'] if two else ['psemp','pbusinc','pprofinc']); z=g.w([('pensions',30),('intrec',30),('otherprop',25),('pwages',15)]); a=g.u(.5,.97)
                    if y>=1990 and (g.p(.75) or i>=n):
                        T=L+(.005 if i>=n or g.p(.8) else -.005)+g.u(-6e-5,6e-5); best=None
                        for _ in range(600):
                            v=float(g.n(int(L*(a-.03)),int(L*(a+.03)))); rest=T-v+half(y,v); w=int(rest*100+.5)/100; e=abs(rest-w)
                            if z=='pwages' and not two: w=int((T-v+half(y,v,rest))*100+.5)/100; e=abs(v-half(y,v,w)+w-T)
                            if best is None or e<best[0]: best=(e,v,w)
                            if e<1e-5: break
                        _,v,w=best; mate='at the half cent'
                    else:
                        v=float(int(L*a)); w=int((L+near-v+half(y,v))*100+.5)/100; mate='within a dollar'
                        if z=='pwages' and not two:
                            for _ in range(5): w=int((L+near-v+half(y,v,w))*100+.5)/100
                    r[x]=v; r[z]=w; kind='round total with business income'
                else:
                    z=g.pick(['pwages','pwages','pensions','intrec','dividends','ltcg','pui','otherprop']); t=int((L+near)*100+.5)/100; mate='within a dollar'; kind='round total of other income'
                    if g.p(.5): b=g.pick([q for q in('pensions','intrec','pwages','swages' if r['mstat']==2 else 'otherprop') if q!=z]); q=float(int(t*g.u(.1,.9))); r[b]=q; r[z]=int((t-q)*100+.5)/100
                    else: r[z]=t
                f,r=finish(g,r,y,s,o,True); yield f,kind,mate,1,r
def ordinary_all(n=160):
    """Weights of the households without an option add up to the state's returns of 2022 in every year; those with an option add up to the same once more."""
    for y in range(1960,2026):
        for s in(range(1,52) if y>1976 else (0,)):
            L=list(ordinary(s,y,n if s else 1000)); T=[fsum(t[3] for t in L[i::2]) for i in(0,1)]; R=SH['returns_2022']*(SH['state'][s] if s else 1)
            for i,t in enumerate(L): yield t[:3]+(t[3]*R/T[i%2],)+t[4:]
PARTS=dict(ordinary=ordinary_all,alone=alone,**{'with-wages':with_wages},pairs=pairs,losses=losses,older=older,families=families,nothing=nothing,many=many,shifted=shifted,sheltered=sheltered,limits=limits)
FIRST={p:(i+1)*10_000_000 for i,p in enumerate(PARTS)}
def fmt(v): return '0' if not v else f'{v:.2f}'.rstrip('0').rstrip('.') if isinstance(v,float) else str(v)
def block(y):
    for a,b in BLOCKS:
        if a<=y<=b: return f'{a}-{b}'
BLOCKS=[(1960,1969),(1970,1976),(1977,1981),(1982,1986),(1987,1990),(1991,1993),(1994,1996),(1997,2000),(2001,2005),(2006,2012),(2013,2017),(2018,2020),(2021,2025)]
def make(part,O):
    F=defaultdict(list); n=0
    for f,kind,mate,w,r in PARTS[part]():
        o='+'.join(f'{r[a]}:{r[b]}' for a,b in(('opt1','opt1v'),('opt2','opt2v')) if r.get(a)); F[f].append((o,r.get('mtr',0),n,f'{kind},{mate},{w:.6g}|',r)); n+=1
    M={}; k=FIRST[part]
    for f,L in sorted(F.items()):
        L.sort(key=lambda t:t[:3]); C=FORMS[f]; H=hashlib.sha256(); N=dict(rows=len(L)); T={x:Counter() for x in('kind','status','block','state','option','age','input')}
        with gzip.open(f'{O}/{part}-{f}.txt.gz','wb',compresslevel=6) as h:
            def put(s): b=(s+'\n').encode(); H.update(b); h.write(b)
            put('#'+','.join(C))
            for o,_,_,m,r in L:                                      # rows with the same options and mtr stand together: older programs carry both over to later rows
                k+=1; r['taxsimid']=k; put(m+','.join([fmt(r.get(c,0)) for c in C]))
                T['kind'][m.split(',')[0]]+=1; a,b=r['page'],r.get('sage',0); T['age'][str(a) if a in SPECIAL else 'under 25' if a<25 else '25 to 54' if a<55 else 'other ages from 55']+=1; T['age']['couples on two sides of 60, 62, 65, 66 or 70']+=bool(b) and any(min(a,b)<L<=max(a,b) for L in(60,62,65,66,70)); T['input'].update([(c if r[c]>0 else c+' below zero') for c in C if r.get(c)]); T['status'][str(r['mstat'])]+=1; T['block'][block(r['year'])]+=1; T['option']['+'.join(z.split(':')[0] for z in o.split('+')) or 'none']+=1; T['state'][str(FIPS.index(r['statefip']) if f=='other' and r.get('statefip') else r.get('state',0))]+=1
        M[f'{part}-{f}']=dict(N,sha256=H.hexdigest(),**{x:dict(sorted(c.items())) for x,c in T.items()})
    return M
if __name__=='__main__':
    O=sys.argv[1]; os.makedirs(O,exist_ok=True); W=sys.argv[2].split(',') if len(sys.argv)>2 else list(PARTS); from multiprocessing import Pool; M={}
    with Pool(int(os.environ.get('PROCS','4'))) as P:
        for m in P.starmap(make,[(p,O) for p in W],chunksize=1): M.update(m)
    json.dump(dict(seed=SEED,rows=sum(m['rows'] for m in M.values()),files=dict(sorted(M.items()))),open(f'{O}/manifest.json','w'),indent=1)
    for k,m in sorted(M.items()): print(k,m['rows'],m['sha256'][:12])
    print('rows',sum(m['rows'] for m in M.values()))
