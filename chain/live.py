"""live.py SET_DIR LIVE_PROGRAM DEC8_PROGRAM MAIN_PROGRAM OUT: years before 2021, where the calculator runs TAXSIM itself.
A row counts as further when the December 8 build is further from main than the live build is. Main isn't the law: a list to check, not a verdict."""
import csv,gzip,os,sys
from collections import defaultdict
from common import run,load
SD,A,B,C,O=sys.argv[1:6]; os.makedirs(O,exist_ok=True); head,rows,meta=load(SD); rows=[r for r in rows if int(meta[int(r.split(',')[0])]['year'])<2021]; print(len(rows),'rows',flush=True)
a,b,c=(run(p,head,rows) for p in(A,B,C)); K=a.keys()&b.keys()&c.keys(); print('answers',len(a),len(b),len(c),'all three',len(K),flush=True)
for nm,p,u in(('live',A,a),('second',B,b),('main',C,c)):   # the same program on the same returns once more
    v=run(p,head,rows); q=[k for k in u.keys()&v.keys() if any(abs(u[k][j]-v[k][j])>.011 for j in(0,1,2))]; print(nm,'answers once more:',len(v),'differ',len(q),'only one run answered',len(u.keys()^v.keys()),[(k,meta[k]['set'],meta[k]['year'],meta[k]['mstat'],meta[k]['opt'],u[k][:3],v[k][:3]) for k in q[:5]],flush=True)
I={int(r.split(',')[0]):r for r in rows}; fw=gzip.open(f'{O}/live.csv.gz','wt'); w=csv.writer(fw); w.writerow('id set state year mstat opt col live dec8 main'.split()+head.split(','))
def table(col,j):
    T=defaultdict(lambda:[0]*8)
    for q in K:
        m=meta[q]; x,y,z=a[q][j],b[q][j],c[q][j]; d0,d1=abs(x-z),abs(y-z); S=m['state'] if col in('siitax','srate') else 'all'
        for k in((S,int(m['year'])//10*10,'no option' if m['opt']=='none' else 'option'),('TOTAL','',m['opt']=='none')):
            t=T[k]; t[0]+=1; t[1]+=abs(x-y)>.011; t[2]+=d1<d0-.011; t[3]+=d1>d0+.011; t[4]+=d1>d0+50; t[5]=max(t[5],d1-d0); t[6]+=d0>.011; t[7]+=d1>.011
        if abs(x-y)>1: w.writerow([q,m['set'],m['state'],m['year'],m['mstat'],m['opt'],col,x,y,z]+I[q].split(','))
    print(f'\n== {col}: key | rows | moved live to dec8 | nearer main | further | further by over 50 | largest | live off main | dec8 off main')
    for k,t in sorted(T.items(),key=lambda u:(u[0][0]!='TOTAL',-u[1][4],-u[1][3])):
        if t[3]: print(*k,'|',*t[:5],round(t[5],2),*t[6:])
for j,col in((0,'fiitax'),(1,'siitax'),(2,'fica')): table(col,j)
fw.close()
print('\n== ordinary households (set H): column state | households | second nearer by over 1 | live nearer by over 1 | second nearer by over 50 | live nearer by over 50')
H=defaultdict(lambda:[0]*5)
for q in K:
    if meta[q]['set']!='H': continue
    y=int(meta[q]['year']); e='1960-76' if y<1977 else '1977-86' if y<1987 else '1987-93' if y<1994 else '1994-2020'
    for j,col in((0,'fiitax'),(1,'siitax'),(2,'fica')):
        g=abs(a[q][j]-c[q][j])-abs(b[q][j]-c[q][j])
        for k in((col,'all',e),)+(((col,meta[q]['state'],'1977-2020'),) if col=='siitax' else ()):
            h=H[k]; h[0]+=1; h[1]+=g>1; h[2]+=g<-1; h[3]+=g>50; h[4]+=g<-50
for k,h in sorted(H.items(),key=lambda t:(t[0][0],t[0][1]!='all',str(t[0]))): print(*k,'|',*h)
