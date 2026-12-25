"""thin.py SET PROGRAM: what the set holds little of, counted on the set itself; and how many households with option 49 the option changes at all."""
import glob,os,sys
from collections import Counter,defaultdict
from common import load,run; from gen import FIPS,block
SD,P=sys.argv[1:3]; C1=defaultdict(Counter); S49=defaultdict(lambda:[0,0,0]); OPT=defaultdict(lambda:[0,0]); n0=0
INC='pwages swages psemp ssemp dividends intrec stcg ltcg otherprop nonprop pensions gssi scorp pbusinc sbusinc pprofinc sprofinc pui sui ui'.split()
for path in sorted(glob.glob(f'{SD}/*.txt.gz')):
    head,M,L=load(path); C=head.split(','); X={c:C.index(c) for c in C}; plain=[]; op=[]
    for m,(i,l) in zip(M,L):
        f=l.split(','); v=lambda c:float(f[X[c]]) if c in X else 0.; y=int(v('year')); s=FIPS.index(int(v('statefip'))) if v('statefip') else int(v('state'))
        if f[X['opt1']]!='0': op.append((i,l)); continue
        n0+=1; inc=sum(v(c) for c in INC); ms=v('mstat'); K=[]
        gifts=v('charcash')+v('charprop')
        if gifts and inc>0 and gifts>.6*inc: K.append('gifts over 60 percent of income'+(' and income under 100,000' if inc<1e5 else ''))
        if ms==8 and v('depx'): K.append('claimed, with a dependent'); (not any(v(f'age{j}') for j in range(1,11))) and K.append('claimed, with a dependent, no ages')
        if ms in(1,2,3,5,6) and v('depx') and 0<inc<30000*(1 if y>1995 else .5): K.append('children and low income')
        if any(0<abs(v(c))<3 for c in INC): K.append('an income under 3 dollars')
        if v('page')>=60 and inc<20000*(1 if y>1995 else .5) and v('proptax')+v('rentpaid')>0 and inc>0: K.append('60 and over, low income, property tax or rent')
        if ms==5: K.append('surviving spouse')
        if v('mtr'): K.append('mtr')
        if any(v(c) for c in('dep6','dep13','dep17','dep18','dep19')): K.append('counts of dependents')
        if ms in(6,) and v('scorp')>0 and v('depx'): K.append('separate, S corporation, dependents')
        for k in K: C1[k][s,y]+=1
    for a in range(0,len(op),400000):
        part=op[a:a+400000]; o1=X['opt1']; z=[(i,','.join('0' if o1<=j<o1+4 else c for j,c in enumerate(l.split(',')))) for i,l in part]; _,p=run(P,head,part); _,q=run(P,head,z)
        for i,l in part:
            f=l.split(','); o=[(f[X[a]],f[X[a+'v']]) for a in('opt1','opt2') if f[X[a]]!='0']; ch=p.get(i)!=q.get(i); s=int(f[X['state']]) if 'state' in X else 1
            e=OPT['+'.join(k for k,_ in o)]; e[0]+=1; e[1]+=ch
            if len(o)==1 and o[0][0]=='49': e=S49[int(float(o[0][1]))]; e[0]+=1; e[1]+=ch
print('households without an option',n0,'; state-years 2,499'); 
for k,c in sorted(C1.items(),key=lambda t:sum(t[1].values())): st=[c[s,y] for s in range(1,52) for y in range(1977,2026)]; print(f'{k}: {sum(c.values())}; in a state and year from 1977 on average {sum(st)/2499:.2f}, none in {sum(x==0 for x in st)}')
print('option: households, changed by the option'); [print(k,*v,f'{v[1]/v[0]:.0%}') for k,v in sorted(OPT.items(),key=lambda t:-t[1][0])]
print('option 49 alone by slot: households, changed'); [print(k,*v[:2],f'{v[1]/v[0]:.0%}') for k,v in sorted(S49.items())]
