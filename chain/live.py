"""live.py SET_DIR LIVE_PROGRAM DEC8_PROGRAM MAIN_PROGRAM OUT: years before 2021, where the calculator runs TAXSIM itself.
A row counts as further when the December 8 build is further from main than the live build is. Main isn't the law: a list to check, not a verdict."""
import csv,gzip,os,sys
from collections import defaultdict
from common import run,load
SD,A,B,C,O=sys.argv[1:6]; os.makedirs(O,exist_ok=True); head,rows,meta=load(SD); rows=[r for r in rows if int(meta[int(r.split(',')[0])]['year'])<2021]; print(len(rows),'rows',flush=True)
a,b,c=(run(p,head,rows) for p in(A,B,C)); K=a.keys()&b.keys()&c.keys(); print('answers',len(a),len(b),len(c),'all three',len(K),flush=True)
I={int(r.split(',')[0]):r for r in rows}; fw=gzip.open(f'{O}/live.csv.gz','wt'); w=csv.writer(fw); w.writerow('id set state year mstat opt col live dec8 main'.split()+head.split(','))
def table(col,j):
    T=defaultdict(lambda:[0]*8)
    for q in K:
        m=meta[q]; x,y,z=a[q][j],b[q][j],c[q][j]; d0,d1=abs(x-z),abs(y-z); S=m['state'] if col in('siitax','srate') else 'all'
        for k in((S,int(m['year'])//10*10,'no option' if m['opt']=='none' else 'option'),('TOTAL','',m['opt']=='none')):
            t=T[k]; t[0]+=1; t[1]+=abs(x-y)>.011; t[2]+=d1<d0-.011; t[3]+=d1>d0+.011; t[4]+=d1>d0+50; t[5]=max(t[5],d1-d0); t[6]+=d0>.011; t[7]+=d1>.011
        if d1>d0+1 or (col!='siitax' and abs(x-y)>1): w.writerow([q,m['set'],m['state'],m['year'],m['mstat'],m['opt'],col,x,y,z]+I[q].split(','))
    print(f'\n== {col}: key | rows | moved live to dec8 | nearer main | further | further by over 50 | largest | live off main | dec8 off main')
    for k,t in sorted(T.items(),key=lambda u:(u[0][0]!='TOTAL',-u[1][4],-u[1][3])):
        if t[3]: print(*k,'|',*t[:5],round(t[5],2),*t[6:])
for j,col in((0,'fiitax'),(1,'siitax'),(2,'fica')): table(col,j)
fw.close()
