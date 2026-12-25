"""chain.py REPO SET_DIR CASES_DIR OUT_DIR CHUNK CHUNKS COMMITS: every commit against its first parent on the fixed set."""
import csv,gzip,json,os,re,subprocess,sys,time
from collections import Counter
from common import build,run,load; from cases import cases
R,SD,CD,O,i,n,L=sys.argv[1:8]; i,n=int(i),int(n); os.makedirs(O,exist_ok=True); sys.stdout.reconfigure(line_buffering=True); g=lambda *a:subprocess.run(['git','-C',R,*a],capture_output=True,text=True,check=True).stdout.strip()
ALL=[l.split()[0] for l in open(L) if l.strip()]; k=(len(ALL)+n-1)//n; MY=ALL[i*k:(i+1)*k]; head,rows,meta=load(SD)
mv=csv.writer(gzip.open(f'{O}/moved-{i}.csv.gz','wt')); mc=csv.writer(gzip.open(f'{O}/cases-{i}.csv.gz','wt')); sm=open(f'{O}/summary-{i}.jsonl','w'); prev=None; last=None
for c in MY:
    t0=time.time(); par=g('rev-parse',c+'^1')
    if last!=par: b=build(R,par,'/tmp/bin'); prev=(run(b,head,rows),cases(b,CD))
    t1=time.time(); b=build(R,c,'/tmp/bin'); t2=time.time(); now=(run(b,head,rows),cases(b,CD)); a,z=prev[0],now[0]
    files=g('diff','--name-only',par,c,'--','src').split(); st={int(m[1]) for x in files if (m:=re.match(r'src/(\d\d)[a-z]',x))}; gen=any(not re.match(r'src/\d\d[a-z]',x) for x in files)
    N=Counter(); cell=Counter(); big=0; foreign=0; lost=0; gained=0
    for q in a.keys()&z.keys():
        x,y=a[q],z[q]
        if max(abs(u-v) for u,v in zip(x,y))<=.011: continue
        m=meta[q]; dS,dF=y[1]-x[1],y[0]-x[0]; tax=max(abs(dS),abs(dF))>.011; N['rows' if tax else 'rate or fica only']+=1
        if tax:
            cell[f"{m['state']}|{m['mstat']}|{int(m['year'])//5*5}|{m['opt'].split(':')[0]}"]+=1; big=max(big,abs(dS+dF)); foreign+=(not gen and int(m['state']) not in st)
            if m['set']=='A': d0,d1=abs(x[1]-float(m['pe_s'])),abs(y[1]-float(m['pe_s'])); lost+=d0<=15<d1; gained+=d1<=15<d0
        mv.writerow([c[:8],q,m['set'],m['state'],m['year'],m['mstat'],m['opt'],*x,*y,m['pe_f'],m['pe_s']])
    cm=0
    for p in prev[1]:
        u,v=prev[1][p],now[1].get(p,[])
        if len(u)!=len(v): mc.writerow([c[:8],p,'','','',f'{len(u)} rows before, {len(v)} after']); continue
        for j,(x,y) in enumerate(zip(u,v)):
            if max(abs(s-t) for s,t in zip(x[3:],y[3:]))>.011: cm+=1; mc.writerow([c[:8],p,j+1,x[1],x[2],*x[3:],*y[3:]])
    s=dict(commit=c[:12],title=g('log','-1','--format=%s',c),date=g('log','-1','--format=%cI',c),files=files,moved=dict(N),failed_before=len(rows)-len(a),failed_after=len(rows)-len(z),largest_total=round(big,2),foreign=foreign,lost_pe=lost,gained_pe=gained,case_rows=cm,cells=cell.most_common(400)); sm.write(json.dumps(s)+'\n'); sm.flush()
    print(c[:8],dict(N),'largest',round(big,2),'foreign',foreign,'lost',lost,'gained',gained,'cases',cm,'failed',s['failed_after'],f'build {t2-t1:.0f}s run {time.time()-t2:.0f}s',s['title'][:70],flush=True)
    prev,last=now,c; subprocess.run(['rm','-f',f'/tmp/bin/{par[:12]}'])
