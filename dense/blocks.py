"""blocks.py REPO JOB.json OUT_DIR [FIXED_SET_DIR]: builds the two commits and chooses the states and years for the dense set.
JOB.json: {"name","before","after","states","years"}. before may be the word parent. states: letters (NE) or numbers (28; 0 = no state), or "auto". years: 2019, 2015-2023, or "auto"; years of the state law.
With both given, exactly those are used. Otherwise three things decide, and the report says which:
  source   a year written in a changed line, or in a condition around it, and the years on both sides of a limit such as law.ge.2013
  fixed    a household of the fixed set moved there (any printed column)
  thin     a household of a thin dense set (THIN households a year) moved there
Writes OUT_DIR/plan.json, with every block and its reason."""
import json,os,re,subprocess,sys,time
from collections import Counter,defaultdict
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,HERE+'/../grid'); sys.path.insert(1,HERE)
from common import run,build,load,refused; from gen import FIPS
ST='XX AL AK AZ AR CA CO CT DE DC FL GA HI ID IL IN IA KS KY LA ME MD MA MI MN MS MO MT NE NV NH NJ NM NY NC ND OH OK OR PA RI SC SD TN TX UT VT VA WA WV WI WY'.split(); LIMIT=int(os.environ.get('LIMIT','200')); THIN=int(os.environ.get('THIN','600'))
def spans(t,names=None):
    out=set()
    for x in re.split(r'[,\s]+',str(t).strip()):
        if names and x.upper() in names: out.add(names.index(x.upper())); continue
        m=re.fullmatch(r'(\d+)(?:-(\d+))?',x)
        if not m: raise SystemExit(f'I do not know {x!r}')
        out|=set(range(int(m[1]),int(m[2] or m[1])+1))
    return out
YEAR=re.compile(r'(?:\.(ge|gt|le|lt|eq|ne)\.|(>=|<=|==|/=|>|<))?\s*\b(19[6-9]\d|20[0-2]\d)\b(?!\.\d)',re.I)
def years(text):
    """Years written in a line of the program, with the year beside a limit."""
    Y=set()
    for m in YEAR.finditer(text):
        y=int(m[3]); o=(m[1] or {'>=':'ge','>':'gt','<=':'le','<':'lt'}.get(m[2],'') or '').lower(); Y.add(y)
        if o in('ge','lt'): Y.add(y-1)
        if o in('le','gt'): Y.add(y+1)
    return {y for y in Y if 1960<=y<=2025}
def comment(l): return not l.strip() or l[0] in 'cC*!dD' and not l.lower().startswith(('data','dimension','double','do ','call','common')) or l.lstrip()[0]=='!'
def around(L,i):
    """The conditions that hold at line i: walk up through the open if blocks of the routine."""
    deep=0; out=[]
    for j in range(i-1,-1,-1):
        t=L[j]
        if comment(t): continue
        u=re.sub(r'\s+','',t.lower()); u=re.sub(r'^\d+','',u)
        if re.match(r'(subroutine|function|program|blockdata|(real|doubleprecision|logical|integer)\w*function)',u): break
        if u.startswith(('endif','endselect')): deep+=1
        elif re.match(r'(if\(|elseif\(|selectcase)',u) and ('then' in u or 'then' in ''.join(L[j+1:j+6]).lower().split('endif')[0] and not re.search(r'\)(return|goto|[a-z(),0-9]+=)',u)) or u.startswith('selectcase'):
            if u.startswith('elseif'):
                if not deep: out.append(j)
            elif deep: deep-=1
            else: out.append(j)
    return out
def join(L,j):
    """A statement with its continuation lines."""
    t=L[j]
    for k in range(j+1,min(j+8,len(L))):
        if len(L[k])>5 and L[k][:5].strip()=='' and L[k][5] not in ' 0' and L[k][0] not in 'cC*': t+=L[k][6:]
        elif not comment(L[k]): break
    return t
def source(g,A,B):
    """State files that changed, whether a shared file changed, and the years written there."""
    S=defaultdict(set); shared=set(); names=set(); any_=False
    for f in g('diff','--name-only',A,B,'--','src').split('\n'):
        if not f.endswith('.for') or f.endswith('bldver.for'): continue
        Y=set(); hit=False
        for c,side in((A,'-'),(B,'+')):
            try: L=g('show',f'{c}:{f}').split('\n')
            except subprocess.CalledProcessError: continue
            for h in re.findall(r'^@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@',g('diff','-U0',A,B,'--',f),re.M):
                a,n=(int(h[0]),int(h[1] or 1)) if side=='-' else (int(h[2]),int(h[3] or 1))
                for i in range(a-1,a-1+n):
                    if i<len(L) and not comment(L[i]):
                        hit=True; Y|=years(L[i])
                        for j in around(L,i): Y|=years(join(L,j))
        if not hit: continue
        any_=True; names.add(f); m=re.fullmatch(r'src/(\d\d)[a-z]{2}(77)?\.for',f)
        if m and 1<=int(m[1])<=51: S[int(m[1])]|=Y
        else: shared|=Y or {0}
    return S,shared,sorted(names),any_
def law(f,P): return int(f[P['year']])+sum(int(float(f[P[p+'v']])) for p in('opt1','opt2') if f[P[p]]=='79')
def fixed(SD,PA,PB,want,cache={}):
    """Moves of any printed column on the fixed set, by state and year of state law. want: states, or None for all."""
    import glob
    N=Counter()
    for path in sorted(glob.glob(f'{SD}/*.txt.gz')):
        head,M,L=load(path); C=head.split(','); P={c:C.index(c) for c in C}; so,sf=P.get('state'),P.get('statefip'); st=lambda f:FIPS.index(int(f[sf])) if sf is not None else int(f[so]); bad=set(refused(PA,head))|set(refused(PB,head)); keep=[j for j,c in enumerate(C) if c not in bad]; J=[]
        for i,l in L:
            f=l.split(',')
            if want is not None and st(f) not in want or any(f[P[c]]!='0' for c in bad): continue
            J.append((i,','.join(f[j] for j in keep) if bad else l,st(f),law(f,P)))
        if not J: continue
        h=','.join(C[j] for j in keep); rows=[(i,l) for i,l,_,_ in J]; ha,a=run(PA,h,rows); hb,b=run(PB,h,rows); cut=ha.rsplit(',',1)[0]==hb.rsplit(',',1)[0]
        for i,_,s,y in J:
            u,v=a.get(i),b.get(i)
            if u is None or v is None: N[s,y]+=(u is None)!=(v is None); continue
            if (u.rsplit(',',1)[0]!=v.rsplit(',',1)[0]) if cut else u.split(',')[:35]!=v.split(',')[:35]: N[s,y]+=1
    return N
def thin(a):
    """A few hundred random households of one state and year: how many move?"""
    from make import Asker,household,seat,Options,G,CPI,SEED
    PA,PB,s,L,n=a; ask=Asker(PA,PB); g=G(SEED,'thin',s,L); k=CPI[L]/CPI[2022]; M={'pwages':[11],'dividends':[12],'intrec':[14],'ltcg':[70],'pensions':[20],'pui':[82],'proptax':[51],'mortgage':[50,56]}; O=Options(g,s,L,M); rows=[]
    for i in range(n//2):
        r=household(g,k); o,y=O.draw(g,r); rows+=[seat(g,r,L,s,()),seat(g,r,y,s,o)]
    return s,L,sum(u is not None and v is not None and u[1].rsplit(',',1)[0]!=v[1].rsplit(',',1)[0] for u,v in ask(rows))
def plan(R,job,SD=None,where='/tmp/bin'):
    g=lambda *a:subprocess.run(['git','-C',R,*a],capture_output=True,text=True,errors='replace',check=True).stdout.strip(); A,B=job['before'],job['after']; t0=time.time()
    for c in {A,B}-{'parent'}:
        if subprocess.run(['git','-C',R,'cat-file','-e',c+'^{commit}'],capture_output=True).returncode: g('fetch','-q','origin',c)
    B=g('rev-parse',B+'^{commit}'); A=g('rev-parse',B+'^1') if A=='parent' else g('rev-parse',A+'^{commit}'); PA,PB=build(R,A,where),build(R,B,where); S,shared,files,any_=source(g,A,B); auto=lambda k:str(job.get(k) or 'auto').lower()=='auto'
    out=dict(name=job['name'],before=A,after=B,titles={c:g('log','-1','--format=%s (%cs)',c) for c in(A,B)},programs=[PA,PB],files=files,limit=LIMIT); why=defaultdict(set); moved=Counter(); gs=None if auto('states') else spans(job['states'],ST); gy=None if auto('years') else spans(job['years'])
    ok=lambda s,y:(gs is None or s in gs) and (gy is None or y in gy) and (y>=1977 or not s) and 1960<=y<=2025
    if gs is not None and gy is not None:
        for s in gs:
            for y in gy: ok(s,y) and why[s,y].add('given')
    else:
        want=gs if gs is not None else None if shared else set(S)                      # a shared file can move any state
        for s,Y in S.items():
            for y in Y: ok(s,y) and why[s,y].add('source')
        for y in shared-{0}:
            for s in(gs if gs is not None else {0}): ok(s,y) and why[s,y].add('source')
        print('source',{ST[s]:sorted(Y) for s,Y in S.items()},'shared',sorted(shared),f'{time.time()-t0:.0f}s',flush=True)
        if SD and any_:
            N=fixed(SD,PA,PB,want); print('fixed set',len(N),'blocks',f'{time.time()-t0:.0f}s',flush=True)
            for (s,y),n in N.items():
                if n and ok(s,y): why[s,y].add('fixed'); moved[s,y]+=n
        from multiprocessing import get_context; Pool=get_context('fork').Pool
        c=sorted((gs if gs is not None else set(S))|({0} if shared and gs is None else set())); T=[(PA,PB,s,y,THIN) for s in c for y in range(1977 if s else 1960,2026) if ok(s,y)] if any_ else []
        with Pool(4) as P:
            for s,y,n in P.imap_unordered(thin,T):
                if n: why[s,y].add('thin'); moved[s,y]+=n
        print('thin set done',f'{time.time()-t0:.0f}s',flush=True)
    K=sorted(why,key=lambda k:(-('source' in why[k] and k[0]>0),-moved[k],k)); word=dict(given='given',source='year in the changed source',fixed='moved on the fixed set',thin='moved on a thin dense set'); row=lambda k:dict(state=k[0],year=k[1],why=', '.join(word[w] for w in('given','source','fixed','thin') if w in why[k]),moved=moved[k])
    out['blocks']=sorted(map(row,K[:LIMIT]),key=lambda b:(b['state'],b['year'])); out['left_out']=[row(k) for k in K[LIMIT:]]; return out
if __name__=='__main__':
    R,J,O=sys.argv[1:4]; os.makedirs(O,exist_ok=True); p=plan(R,json.load(open(J)),sys.argv[4] if len(sys.argv)>4 else None); json.dump(p,open(f'{O}/plan.json','w'),indent=1); print(len(p['blocks']),'blocks;',len(p['left_out']),'left out;',p['files'])
    for b in p['blocks']: print(' ',ST[b['state']],b['year'],b['why'],b['moved'])
