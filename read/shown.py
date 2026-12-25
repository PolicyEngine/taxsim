"""shown.py REPO SET I N OUT: for each reviewed change, its blocking examples and the set's households in the same states, on the parent and on the change.
Writes every household for which any output moved, with both answers in full, and both answers for each example, run alone."""
import glob,gzip,json,os,subprocess,sys,time
from common import run,build,load,refused; from gen import FIPS
R,SD,I,N,O=sys.argv[1:6]; I,N=int(I),int(N); os.makedirs(O,exist_ok=True); X=json.load(open(os.path.dirname(os.path.abspath(__file__))+'/examples.json'))[I::N]; sys.stdout.reconfigure(line_buffering=True)
g=lambda *a:subprocess.run(['git','-C',R,*a],capture_output=True,text=True,check=True).stdout.strip()
want={s for x in X for s in x['states']}; S=[]; t0=time.time()
for path in sorted(glob.glob(f'{SD}/*.txt.gz')):
    head,M,L=load(path); C=head.split(','); so,sf=(C.index(c) if c in C else None for c in('state','statefip')); T={}
    for m,(i,l) in zip(M,L):
        f=l.split(','); s=FIPS.index(int(f[sf])) if sf is not None else int(f[so])
        if s in want: T.setdefault(s,[]).append((m,i,l))
    S.append((os.path.basename(path)[:-7],head,T)); del M,L
print('read',f'{time.time()-t0:.0f}s')
def nums(l):
    o=[]
    for x in l.split(','):
        try: o.append(float(x))
        except ValueError: o.append(None)
    return o
for x in X:
    c=x['commit']
    if subprocess.run(['git','-C',R,'cat-file','-e',c+'^{commit}'],capture_output=True).returncode: g('fetch','-q','origin',c)
    c=g('rev-parse',c+'^{commit}'); A=g('rev-parse',c+'^1'); pa,pb=build(R,A,'/tmp/bin'),build(R,c,'/tmp/bin'); n=mv=0; none=0
    with gzip.open(f'{O}/{x["pr"]}.jsonl.gz','wt') as w:
        for e in x['ex']:
            r=dict(zip(e['header'].split(','),e['row'].split(','))); H=e['header']; l=e['row']
            if 'taxsimid' not in r: H='taxsimid,'+H; l='1,'+l
            else: q=l.split(','); q[H.split(',').index('taxsimid')]='1'; l=','.join(q)
            if H.split(',')[0]!='taxsimid':
                k=H.split(',').index('taxsimid'); h=H.split(','); q=l.split(','); H=','.join([h.pop(k)]+h); l=','.join([q.pop(k)]+q)
            ha,a=run(pa,H,[(1,l)]) if 'opt1' in r and 'opt1v' in r and 'opt2' in r and 'opt2v' in r and 'mtr' in r else (None,None)
            if a is None:                                             # run() wants all option columns
                h=H.split(','); q=l.split(',')
                for k in('opt1','opt1v','opt2','opt2v','mtr'):
                    if k not in h: h.append(k); q.append('0')
                H,l=','.join(h),','.join(q); ha,a=run(pa,H,[(1,l)])
            hb,b=run(pb,H,[(1,l)]); w.write(json.dumps(dict(ex=e,ha=ha,hb=hb,a=nums(a.get(1,'')),b=nums(b.get(1,''))))+'\n')
        for name,head,T in S:
            rows=[t for s in x['states'] for t in T.get(s,())]
            if not rows: continue
            C=head.split(','); bad=sorted(set(refused(pa,head))|set(refused(pb,head)))
            if bad:
                K=[C.index(k) for k in bad]; keep=[j for j in range(len(C)) if j not in K]; z=[]
                for m,i,l in rows:
                    f=l.split(',')
                    if any(f[k]!='0' for k in K): none+=1
                    else: z.append((m,i,','.join(f[j] for j in keep)))
                rows=z; C=[C[j] for j in keep]; head=','.join(C)
            o=C.index('opt1'); rows.sort(key=lambda t:(t[2].split(',')[o:o+4],t[2].split(',')[C.index('mtr')])); L=[(i,l) for _,i,l in rows]; ha,a=run(pa,head,L); hb,b=run(pb,head,L)
            for m,i,l in rows:
                n+=1; p,q=a.get(i),b.get(i)
                if p==q and ha==hb: continue
                w.write(json.dumps(dict(i=i,part=name,kind=m[0],mate=m[1],w=float(m[2]),r={k:float(v) for k,v in zip(C,l.split(',')) if v!='0' and k!='taxsimid'},ha=ha if mv==0 else '',hb=hb if mv==0 else '',a=nums(p or ''),b=nums(q or '')))+'\n'); mv+=1
    print(x['pr'],x['states'][:4],'households',n,'moved in any output',mv,'left out (gift columns unknown)',none,f'{time.time()-t0:.0f}s'); json.dump(dict(pr=x['pr'],n=n,moved=mv,left=none),open(f'{O}/{x["pr"]}.json','w'))
