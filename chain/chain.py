"""chain.py REPO SET_DIR CASES_DIR OUT_DIR CHUNK CHUNKS COMMITS: every commit against its first parent on the fixed set."""
import csv,gzip,json,os,re,subprocess,sys,time
from collections import Counter
from common import build,run,load,KEEP; from cases import cases; from roundset import roundset; from limitset import limitset,amounts
R,SD,CD,O,i,n,L=sys.argv[1:8]; i,n=int(i),int(n); os.makedirs(O,exist_ok=True); sys.stdout.reconfigure(line_buffering=True); g=lambda *a:subprocess.run(['git','-C',R,*a],capture_output=True,text=True,check=True).stdout.strip()
ALL=[l.split()[0] for l in open(L) if l.strip()]; k=(len(ALL)+n-1)//n; MY=ALL[i*k:(i+1)*k]; head,rows,meta=load(SD)
F=sys.argv[8]; IN={int(r.split(',',1)[0]):r for r in rows}; subprocess.run(['cp',build(R,F,'/tmp/bin'),'/tmp/final'],check=True); FB='/tmp/final'; FIN=run(FB,head,rows,4000); META=meta
fm=gzip.open(f'{O}/moved-{i}.csv.gz','wt'); mv=csv.writer(fm); mv.writerow('commit id set state year mstat opt why now'.split()+['a_'+k for k in KEEP]+['b_'+k for k in KEEP]+['final_fiitax','final_siitax','pe_f','pe_s']+head.split(','))
fc=gzip.open(f'{O}/cases-{i}.csv.gz','wt'); mc=csv.writer(fc); sm=open(f'{O}/summary-{i}.jsonl','w'); prev=None; last=None; T=lambda r:r[0]+r[1]
for c in MY:
    t0=time.time(); par=g('rev-parse',c+'^1'); files=g('diff','--name-only',par,c,'--','src').split()
    if not files: continue
    if last!=par: b=build(R,par,'/tmp/bin'); prev=(run(b,head,rows,4000),cases(b,CD))
    b=build(R,c,'/tmp/bin'); t2=time.time(); now=(run(b,head,rows,4000),cases(b,CD)); a,z=dict(prev[0]),dict(now[0])
    st={int(m[1]) for x in files if (m:=re.match(r'src/(\d\d)[a-z]',x))}; gen=any(not re.match(r'src/\d\d[a-z]',x) for x in files)
    N=Counter(); cell={}; big=0; keep={}; meta,I,fin=META,IN,FIN
    if st or gen:
        near=amounts('\n'.join(l[1:] for l in g('diff','-U0',par,c,'--','src').split('\n') if l[:1] in '+-' and l[:3] not in('+++','---'))); whole=amounts('\n'.join(g('show',f'{c}:{x}') for x in files if re.match(r'src/\d\d[a-z]',x))) if st else []
        lr,lm=limitset(st or range(1,52),near,whole,160000,head); rr,rm=roundset(st or range(1,52),(240000//len(st)) if st else 5000,head); rr+=lr; rm.update(lm); pb=f'/tmp/bin/{par[:12]}'
        a.update(run(pb,head,rr,4000)); z.update(run(b,head,rr,4000)); meta={**META,**rm}; I={**IN,**{int(l.split(',',1)[0]):l for l in rr}}; fin={**FIN,**run(FB,head,rr,4000)}
    for q in a.keys()&z.keys():
        x,y=a[q],z[q]
        if x==y or max(abs(u-v) for u,v in zip(x,y))<=.011: continue
        m=meta[q]; dS,dF=y[1]-x[1],y[0]-x[0]; tax=max(abs(dS),abs(dF))>.011; N['rows' if tax else 'rate or fica only']+=1; why=[]
        w=fin.get(q); st8='gone' if w is None else 'undone' if abs(T(w)-T(x))<=.02 and abs(T(y)-T(x))>.02 else 'stands' if abs(T(w)-T(y))<=.02 else 'changed again'
        if max(abs(y[3]),abs(y[4]))>=99>max(abs(x[3]),abs(x[4])): why.append('new rate spike')
        if tax:
            if not gen and int(m['state']) not in st: why.append('other state')
            if x[1]<=0<1<y[1]: why.append('newly taxed')
            if m['set']=='A':
                d0,d1=(min(abs(v[1]-float(m['pe_s'])),abs(v[1]+v[5]-float(m['pe_n']))) for v in(x,y))
                if d0<=15<d1: why.append('lost PolicyEngine')
                if d1<=15<d0: N['agrees with PolicyEngine now']+=1
            N[st8]+=1; k=(m['state'],m['mstat'],int(m['year'])//5*5,m['opt'].split(':')[0] if m['opt']=='none' else '+'.join(t.split(':')[0] for t in m['opt'].split('+'))); d=dS+dF; big=max(big,abs(d))
            e=cell.setdefault(k,[0,0.,0.,None,None]); e[0]+=1
            if d>=e[1]: e[1],e[3]=d,q
            if d<=e[2]: e[2],e[4]=d,q
        for v in why:
            N[v]+=1; N[v+' '+st8]+=1
            if N[v]<=400: keep.setdefault(q,[]).append(v)
    top=sorted(cell.items(),key=lambda t:-max(t[1][1],-t[1][2]))
    for k,e in top[:700]:
        for q in {e[3],e[4]}-{None}: keep.setdefault(q,[]).append('largest of its kind')
    for q,why in keep.items():
        m=meta[q]; w=fin.get(q); x,y=a[q],z[q]; s8='' if w is None else 'undone' if abs(T(w)-T(x))<=.02 and abs(T(y)-T(x))>.02 else 'stands' if abs(T(w)-T(y))<=.02 else 'changed again'
        mv.writerow([c[:8],q,m['set'],m['state'],m['year'],m['mstat'],m['opt'],'; '.join(why),s8,*x,*y,*(w[:2] if w else ('','')),m['pe_f'],m['pe_s']]+I[q].split(','))
    cm=0
    for p in prev[1]:
        u,v=prev[1][p],now[1].get(p,[])
        if len(u)!=len(v): mc.writerow([c[:8],p,'','','',f'{len(u)} rows before, {len(v)} after']); continue
        for j,(x,y) in enumerate(zip(u,v)):
            if max(abs(s-t) for s,t in zip(x[3:],y[3:]))>.011:
                cm+=1
                if cm<=300: mc.writerow([c[:8],p,j+1,x[1],x[2],*x[3:],*y[3:]])
    N['limit returns made']=len(lr) if (st or gen) else 0
    s=dict(commit=c[:12],title=g('log','-1','--format=%s',c),date=g('log','-1','--format=%cI',c),files=files,moved=dict(N),failed_before=len(I)-len(a),failed_after=len(I)-len(z),largest_total=round(big,2),case_rows=cm,cells=[[*k,e[0],round(e[1],2),round(e[2],2),e[3],e[4]] for k,e in top[:1500]],cells_all=len(top)); sm.write(json.dumps(s)+'\n'); sm.flush(); fm.flush(); fc.flush()
    print(c[:8],dict(N),'largest',round(big,2),'cases',cm,'failed',s['failed_after'],f'{time.time()-t0:.0f}s',s['title'][:80])
    prev,last=now,c; subprocess.run(['rm','-f',f'/tmp/bin/{par[:12]}'])
fm.close(); fc.close(); sm.close()
