"""prove.py OUT_DIR WHAT: did the set see a fault that we know of? WHAT: business (counted twice, 1977-86), minnesota (1994-96), or STATE:YEAR[:KIND WORD]."""
import csv,gzip,sys
from collections import Counter
O,W=sys.argv[1:3]; f=float; M=list(csv.DictReader(gzip.open(f'{O}/moved.csv.gz','rt'))); C=list(csv.DictReader(open(f'{O}/cells.csv')))
def show(L):
    for r in L[:6]: print('  ',r['id'],r['part'],'|',r['household'],'| federal',r['fiitax_before'],'to',r['fiitax_after'],'| state',r['siitax_before'],'to',r['siitax_after'],'| AGI',r['v10_before'],'to',r['v10_after'])
def cells(w):
    L=[c for c in C if w(c)]; return sum(int(c['households']) for c in L),sum(int(c['moved']) for c in L),sum(int(c['federal_moved']) for c in L),sum(int(c['state_moved']) for c in L),sum(f(c['weight_moved']) for c in L)
if W=='business':
    ok=0
    for k in('pbusinc','sbusinc','pprofinc','sprofinc'):
        n,m,fm,_,_=cells(lambda c:c['kind']==k and c['part']=='alone' and c['option']=='none' and c['years'] in('1977-1981','1982-1986'))
        L=[]
        for r in M:
            if r['kind']==k and r['part']=='alone' and r['option']=='none' and 1977<=int(r['year'])<=1986:
                a=dict(x.split('=') for x in r['household'].split()); v=f(a[k])
                if abs(f(r['v10_before'])-2*f(r['v10_after']))<=.03*v and f(r['v10_after'])<=1.01*v: L.append(r)
        print(f'{k} alone, 1977-86, no option: {n} households, {m} moved, {fm} in federal tax; income (AGI) twice as large before in {len(L)}'); show(L); ok+=bool(L) if k in('pbusinc','sbusinc') else 0
    n,m,fm,_,w=cells(lambda c:c['part']=='ordinary' and c['option']=='none' and c['years'] in('1977-1981','1982-1986')); print(f'ordinary, 1977-86, no option: {n} households, {m} moved, {fm} in federal tax'); sys.exit(0 if ok==2 else 1)
if W=='minnesota': s,ys,kw='MN',{1994,1995,1996},''
else: s,y,*kw=W.split(':'); ys={int(y)}; kw=kw[0] if kw else ''
L=[r for r in M if r['state']==s and int(r['year']) in ys and r['siitax_before']!=r['siitax_after'] and kw in r['household']]; N=[r for r in L if r['option']=='none']
print(f'{s} {sorted(ys)}{" with "+kw if kw else ""}: {len(L)} listed households moved in state tax, {len(N)} without an option; by part and kind',dict(Counter((r['part'],r['kind']) for r in N).most_common(12))); show(sorted(N,key=lambda r:-abs(f(r['siitax_after'])-f(r['siitax_before']))))
if s=='MN': print('all 1994-96 cells, no option: households, moved, federal, state',cells(lambda c:c['state']=='MN' and c['years']=='1994-1996' and c['option']=='none')[:4],'; ordinary',cells(lambda c:c['state']=='MN' and c['years']=='1994-1996' and c['option']=='none' and c['part']=='ordinary')[:4])
sys.exit(0 if N else 1)
