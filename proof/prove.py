"""prove.py REPO I N OUT [FIXED_SET]: the dense set on the changes of examples.json (every Nth from I), each against its parent, with states and years found by blocks.py.
For each known bad move: how many households of the dense set show it, without and with an option, and whether one of them is among the five rows of a kind of move in the report. The known example households only say what to look for; the check at the end makes sure none of them is in the set."""
import csv,gzip,json,os,subprocess,sys,time
from collections import defaultdict
HERE=os.path.dirname(os.path.abspath(__file__)); DN=HERE+'/../dense'; sys.path[:0]=[HERE,DN,HERE+'/../grid']
from blocks import plan,ST; from common import run,load,refused; from gen import FIPS; from known import *
R,I,N,O=sys.argv[1:5]; I,N=int(I),int(N); SD=sys.argv[5] if len(sys.argv)>5 else None; os.makedirs(O,exist_ok=True); X=json.load(open(HERE+'/examples.json'))[I::N]; sys.stdout.reconfigure(line_buffering=True)
def holds(q,*a):
    try: return bool(q(*a))
    except TypeError: return False                                       # an amount too wide to print
def near(b,a,c):
    try: return val(b,c)-val(a,c)
    except (TypeError,KeyError): return 0.
def nums(l):
    o=[]
    for x in l.split(','):
        try: o.append(float(x))
        except ValueError: o.append(None)
    return o
def example(e,PA,PB):
    H=e['header'].split(','); q=dict(zip(H,e['row'].split(','))); q['taxsimid']='1'; H=['taxsimid']+[h for h in H if h!='taxsimid']
    for k in('opt1','opt1v','opt2','opt2v','mtr'):
        if k not in q: q[k]='0'; H.append(k)
    l=','.join(q[h] or '0' for h in H); h=','.join(H); (ha,a),(hb,b)=run(PA,h,[(1,l)]),run(PB,h,[(1,l)]); r={k:float(v or 0) for k,v in q.items() if k!='taxsimid'}; return dict(e,r={k:v for k,v in r.items() if v},a=D(ha,nums(a.get(1,''))),b=D(hb,nums(b.get(1,''))))
key=lambda r:frozenset((k,float(v)) for k,v in r.items() if float(v) and k not in('taxsimid','idtl'))
for x in X:
    t0=time.time(); pr=x['pr']; o=f'{O}/{pr}'; w=f'/tmp/work-{pr}'; os.makedirs(o,exist_ok=True); p=plan(R,dict(name='change-'+pr,before='parent',after=x['commit']),SD); PA,PB=p['programs']; json.dump(p,open(f'{o}/plan.json','w'),indent=1); t1=time.time(); ex=[example(e,PA,PB) for e in x['ex']]
    print(pr,len(p['blocks']),'blocks',len(p['left_out']),'left out'); env=dict(os.environ,ALL_MOVES='1')
    if not p['blocks']: json.dump(dict(pr=pr,blocks=0,findings=[]),open(f'{O}/{pr}.json','w')); continue
    subprocess.run([sys.executable,DN+'/make.py',PA,PB,f'{o}/plan.json',w],check=True,env=env,stdout=open(f'{o}/make.log','w')); t2=time.time(); subprocess.run([sys.executable,DN+'/compare.py',PA,PB,w,o,f'{o}/plan.json'],check=True,env=env,stdout=subprocess.DEVNULL); t3=time.time()
    same=0; EK={key(e['r']) for e in ex}
    for f in os.listdir(w):
        if f.endswith('.gz'):
            with gzip.open(f'{w}/{f}','rt') as h:
                C=h.readline().strip()[1:].split(',')
                for l in h:
                    v=l.rstrip('\n').partition('|')[2].split(','); same+=frozenset((c,float(z)) for c,z in zip(C,v) if z!='0' and c not in('taxsimid','idtl')) in EK
    K5={int(q['id']):int(q['kind']) for q in csv.DictReader(open(f'{o}/kinds.csv'))}; F=defaultdict(list)
    for e in ex: F[e['finding'],e['plain']].append(e)
    W={}
    for (f,pl),E in F.items():
        E2=[(sig(e['a'],e['b']),numb(e['r']),opts(e['r']),e['r'].get('state',0),e['col'],val(e['b'],e['col'])-val(e['a'],e['col']),ly(e['r'])) for e in E]; q=Q.get((pr,f)) if pl else None
        W[f,pl]=dict(E=[z for z in E2 if abs(z[5])>1e-9],q=q,s={e['r'].get('state',0) for e in E},strict_none=[],strict_opt=[],none=[],opt=[],like=[],none_max=0.,opt_max=0.,cols=sorted({e['col'] for e in E}),covered=all(any(b['state']==int(e['r'].get('state',0)) and b['year']==ly(e['r']) for b in p['blocks']) for e in E))
    OWN={}                                                                                 # does each condition hold for the report's own examples?
    for e in ex:
        q=Q.get((pr,e['finding'])) if e['plain'] else None; r=dict(e['r']); r.setdefault('state',0); r.setdefault('sage',0); r.setdefault('page',0); a,b=e['a'],e['b']; m=abs(val(b,e['col'])-val(a,e['col']))>1e-9
        t=OWN.setdefault((e['finding'],e['plain']),[0,0,0]); t[0]+=1; t[1]+=m; t[2]+=bool(q) and holds(q,r,a,b,lambda c:(b[c] or 0)-(a[c] or 0))
    def meet(i,r,a,b,line,W):
        r.setdefault('state',0); r.setdefault('sage',0); r.setdefault('page',0); g=sig(a,b); nb,op=numb(r),opts(r); d=lambda c:(b[c] or 0)-(a[c] or 0)
        if r.get('statefip'): r['state']=FI.index(int(r['statefip']))+1
        for (f,pl),t in W.items():
            hit=False; wide=False
            if t['q'] and (f=='Dividends' or r['state'] in t['s']): hit=holds(t['q'],r,a,b,d)
            if not t['q']:
                for sg,nn,oo,s,c,dv,_ in t['E']:
                    if r['state']!=s or c.lower() not in a and '+' not in c: continue
                    hd=val(b,c)-val(a,c)
                    if hd*dv<=0 or c=='srate' and abs(dv)>90 and abs(hd)<=90 or c!='srate' and abs(hd)<=T_: continue
                    if g==sg and nn==nb: wide=True; hit=hit or oo==op
                if wide and not hit: t['like'].append(i)
            if hit and any(ly(r)==yy and hd*dv>0 and abs(hd)>=abs(dv)/2 for c,dv,yy,hd in((e[4],e[5],e[6],near(b,a,e[4])) for e in t['E'])): t['strict_opt' if nb else 'strict_none'].append(i)   # also the example's year and at least half its move
            if hit: z='opt' if nb else 'none'; t[z].append(i); t[z+'_max']=max(t[z+'_max'],abs(d('siitax')),abs(d('fiitax'))); len(t.setdefault(z+'_rows',[]))<3 and t[z+'_rows'].append(line)
    n=0
    for l in gzip.open(f'{o}/all-moves.jsonl.gz','rt'):
        h=json.loads(l); n+=1; C=h['head'].split(','); meet(h['i'],{k:float(v) for k,v in zip(C,h['line'].split(',')) if v!='0' and k!='taxsimid'},D(h['ha'],nums(h['a'])),D(h['hb'],nums(h['b'])),h['line'],W)
    WF={k:dict(t,strict_none=[],strict_opt=[],none=[],opt=[],like=[],none_max=0.,opt_max=0.) for k,t in W.items()}; [t.pop(z,None) for t in WF.values() for z in('none_rows','opt_rows')]
    if SD and os.environ.get('FIXED'):                                                     # the fixed set by the same rule, in the states of the findings
        import glob; want={int(s) for t in W.values() for s in t['s']}
        for path in sorted(glob.glob(f'{SD}/*.txt.gz')):
            head,_,L=load(path); C=head.split(','); so,sf=(C.index(c) if c in C else None for c in('state','statefip')); bad=set(refused(PA,head))|set(refused(PB,head)); keep=[j for j,c in enumerate(C) if c not in bad]; J=[]
            for i,l in L:
                f=l.split(',')
                if (FIPS.index(int(f[sf])) if sf is not None else int(f[so])) in want and not any(f[C.index(c)]!='0' for c in bad): J.append((i,','.join(f[j] for j in keep)))
            C=[C[j] for j in keep]; ha,a=run(PA,','.join(C),J); hb,b=run(PB,','.join(C),J)
            for i,l in J:
                if i in a and i in b and a[i]!=b[i]: meet(i,{k:float(v) for k,v in zip(C,l.split(',')) if v!='0' and k!='taxsimid'},D(ha,nums(a[i])),D(hb,nums(b[i])),l,WF)
    res=[dict(finding=f,plain=pl,columns=t['cols'],own=bool(t['q']),examples=OWN[f,pl],fixed_none=len(WF[f,pl]['none']),fixed_with=len(WF[f,pl]['opt']),strict_none=len(t['strict_none']),strict_with=len(t['strict_opt']),strict_five=sorted({K5[i] for i in t['strict_none']+t['strict_opt'] if i in K5})[:6],fixed_strict_none=len(WF[f,pl]['strict_none']),fixed_strict_with=len(WF[f,pl]['strict_opt']),covered=t['covered'],none=len(t['none']),with_option=len(t['opt']),like=len(t['like']),none_max=round(t['none_max'],2),with_option_max=round(t['opt_max'],2),in_five=sorted({K5[i] for i in t['none']+t['opt'] if i in K5})[:6],rows=t.get('none_rows',[])+t.get('opt_rows',[])) for (f,pl),t in W.items()]
    mf=json.load(open(f'{w}/manifest.json')); json.dump(dict(pr=pr,blocks=len(p['blocks']),left_out=len(p['left_out']),households=mf['rows'],per_block=mf['per_block'],moved=n,kinds=json.load(open(f'{o}/summary.json'))['kinds'],example_households_in_set=same,seconds=[round(b-a) for a,b in((t0,t1),(t1,t2),(t2,t3),(t3,time.time()))],findings=res),open(f'{O}/{pr}.json','w'),indent=1); json.dump(mf,open(f'{o}/manifest.json','w'))
    print(pr,'households',mf['rows'],'moved',n,'same as an example',same,'seconds',[round(b-a) for a,b in((t0,t1),(t1,t2),(t2,t3),(t3,time.time()))]); [print('  ',q['finding'],'plain' if q['plain'] else 'option','none',q['none'],'with',q['with_option'],'like',q['like'],'five',q['in_five'][:3],'covered',q['covered']) for q in res]
    os.remove(f'{o}/all-moves.jsonl.gz'); subprocess.run(['rm','-r',w])
