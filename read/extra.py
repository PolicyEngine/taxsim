"""extra.py OUT: a small addition to the set, by type of household, for every state and year from 1977. No example of a report is in it: every amount is drawn."""
import gzip,os,sys
from gen import G,CPI,FORMS,finish,option,fmt,PLACES,add
O=sys.argv[1]; os.makedirs(O,exist_ok=True); F={k:[] for k in FORMS}
def put(name,s,y,i,g,r,scale=True):
    if scale:
        k=CPI[y]/CPI[2022]
        for x in list(r):
            if isinstance(r[x],float): r[x]*=k
    f,r=finish(g,r,y,s,() if i%4 else option(g,y,s),not scale); F[f].append((name,r))
def fam(g,m=None,lo=1,hi=3,ages=(1,16)): m=m or g.pick([1,1,3,2,2,5,6]); r=dict(mstat=m,page=g.n(22,55),kids=[g.n(*ages) for _ in range(g.n(lo,hi))]); m==2 and r.update(sage=g.n(22,55)); return r
for s,y in PLACES:
    if not s: continue
    for i in range(12):                                                # low pay with children: where the federal tax ends and the refundable credits begin
        g=G('x-lowpay',s,y,i); r=fam(g); add(r,g.pick(['pwages','pwages','pwages','psemp','pbusinc']),g.u(6000,45000)*(1.6 if r['mstat']==2 else 1)); g.p(.3) and add(r,'childcare',g.u(300,6000)); g.p(.15) and add(r,'intrec',g.u(1,300)); put('low pay with children',s,y,i,g,r)
    for i in range(8):                                                 # gifts of 40 to 120 percent of income
        g=G('x-gifts',s,y,i); r=fam(g,None,0,3); v=g.u(12000,120000); add(r,g.pick(['pwages','pwages','pensions','pbusinc']),v); add(r,'charcash' if g.p(.8) else 'charprop',v*g.u(.4,1.2)); put('gifts of 40 to 120 percent of income',s,y,i,g,r)
    for i in range(8):                                                 # claimed by somebody else, with a dependent; every other one has no age for it
        g=G('x-claimed',s,y,i); r=fam(g,8,1,2,(1,19)); r['page']=g.pick([g.n(17,30),g.n(55,80)]); add(r,g.pick(['pwages','pensions','psemp','intrec']),g.u(300,45000)); k=CPI[y]/CPI[2022]
        for x in list(r):
            if isinstance(r[x],float): r[x]*=k
        f,q=finish(g,r,y,s,() if i%4 else option(g,y,s))
        if i%2 and f in('ages','other'): [q.pop(f'age{j}',None) for j in range(1,11)]
        F[f].append(('claimed, with a dependent',q))
    for i in range(8):                                                 # a cent to three dollars of interest, dividends or gains beside pay in whole dollars
        g=G('x-cents',s,y,i); r=fam(g,None,0,2); r['pwages']=float(g.n(4000,90000)); r[g.pick(['ltcg','ltcg','stcg','intrec','dividends'])]=g.n(1,300)/100; put('a few cents of property income',s,y,i,g,r,False)
    for i in range(8):                                                 # low income at 55 and over with property tax or rent
        g=G('x-old',s,y,i); m=g.pick([1,1,2,6]); r=dict(mstat=m,page=g.n(55,85),kids=[]); m==2 and r.update(sage=g.n(55,85)); add(r,g.pick(['pensions','gssi','pwages','intrec']),g.u(500,30000)); g.p(.6) and add(r,'gssi',g.u(2000,20000)); add(r,g.pick(['proptax','proptax','rentpaid']),g.u(300,5000)); g.p(.2) and add(r,'transfers',g.u(300,6000)); put('older, low income, property tax or rent',s,y,i,g,r)
k=900_000_000
for f,L in F.items():
    with gzip.open(f'{O}/extra-{f}.txt.gz','wt') as h:
        h.write('#'+','.join(FORMS[f])+'\n')
        for name,r in L: k+=1; r['taxsimid']=k; h.write(f'{name.replace(",","")},,1|'+','.join(fmt(r.get(c,0)) for c in FORMS[f])+'\n')
print({f:len(L) for f,L in F.items()},k-900_000_000)
