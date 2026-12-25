"""decall.py DEC_DIR OUT PROGRAM_OLD PROGRAM_NEW: all published December households 2021-25; which agreed with PolicyEngine within $15 before and don't now."""
import csv,gzip,os,sys
from collections import defaultdict
from common import run
D,O,A,B=sys.argv[1:5]; os.makedirs(O,exist_ok=True); f=lambda v:float(v or 0); AG=[f'age{i}' for i in range(1,11)]
C='taxsimid year state mstat page sage depx pwages psemp swages ssemp dividends intrec stcg ltcg otherprop nonprop pensions gssi pui sui transfers rentpaid proptax otheritem childcare mortgage scorp idtl'.split()+AG
head=','.join(C)+',opt1,opt1v'; fw=gzip.open(f'{O}/lost.csv.gz','wt'); w=csv.writer(fw); w.writerow(['col','old','new','pe']+C); T=defaultdict(lambda:[0]*8)
for Y in range(2021,2026):
    L=[];P={};N={}
    with gzip.open(f'{D}/comparison_results_{Y}.csv.gz','rt',newline='') as fh:
        it=iter(csv.DictReader(fh))
        for n,t in enumerate(it,1):
            p=next(it); d=min(int(f(t['depx'])),10)
            for i,a in enumerate(AG): t[a]=('10' if f(t.get(a))<=0 else t[a]) if i<d else '0'
            r=[str(n)]+[(t.get(c) or '0') for c in C[1:]]; L.append(','.join(r)+',30,1'); P[n]=(f(p['fiitax']),f(p['siitax']),f(p['siitax'])+f(p['srebate'])); N[n]=(t['state_code'],[t['taxsimid']]+r[1:])
    a,b=run(A,head,L,4000),run(B,head,L,4000)
    for q in a.keys()&b.keys():
        for j,col in((0,'fiitax'),(1,'siitax')):
            x,y,z=a[q][j],b[q][j],P[q][j]; k=(col,N[q][0]); t=T[k]; t[0]+=1
            if abs(x-y)<=.011: continue
            d0,d1=abs(x-z),abs(y-z)
            if j==1: d0,d1=(min(d,abs(v[1]+v[5]-P[q][2])) for d,v in((d0,a[q]),(d1,b[q])))
            t[1]+=1; t[2]+=d1<d0; t[3]+=d1>d0; t[4]+=d1<=15<d0
            if d0<=15<d1: t[5]+=1; t[6]=max(t[6],d1); w.writerow([col,x,y,z]+N[q][1])
    print(Y,len(L),len(a),len(b),flush=True)
fw.close()
print('col state | households | moved | nearer PolicyEngine | further | agree now | no longer agree | largest')
for k,t in sorted(T.items(),key=lambda u:-u[1][5]): print(*k,'|',*t[:6],round(t[6],2))
