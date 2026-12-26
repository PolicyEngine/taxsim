"""compare.py BEFORE_PROGRAM AFTER_PROGRAM SET_DIR OUT_DIR PLAN.json: two built programs on the dense set that make.py wrote.
Says what moved and by how much. It says nothing about the law: a move can be a repair or a fault.
The report has the form of ../grid/compare.py. New: 'Kinds of move', with the returns without an option, the largest move and five rows to check for each."""
import csv,glob,gzip,json,os,sys,time
from collections import Counter,defaultdict
sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','grid')); from common import run,load,refused; from gen import FIPS,MONEY
PA,PB,SD,O,PLAN=sys.argv[1:6]; os.makedirs(O,exist_ok=True); sys.stdout.reconfigure(line_buffering=True); PLAN=json.load(open(PLAN)); NAME,A,B,TITLE=PLAN['name'],PLAN['before'],PLAN['after'],PLAN['titles']; BLOCKS=sorted({(b['year'],b['year']) for b in PLAN['blocks']}); block=str; ONLY=()
MF=json.load(open(f'{SD}/manifest.json')); MOVES=gzip.open(f'{O}/all-moves.jsonl.gz','wt',compresslevel=3) if os.environ.get('ALL_MOVES') else None
ST='XX AL AK AZ AR CA CO CT DE DC FL GA HI ID IL IN IA KS KY LA ME MD MA MI MN MS MO MT NE NV NH NJ NM NY NC ND OH OK OR PA RI SC SD TN TX UT VT VA WA WV WI WY'.split(); ST[0]='none'
STATUS={'1':'1 single or head','2':'2 couple','3':'3 head','5':'5 surviving spouse','6':'6 separate','8':'8 claimed by others'}
TAX=('fiitax','siitax','fica'); RATE=('frate','srate','ficar'); LET='federal','state','payroll'
def num(x):
    try: return float(x)
    except ValueError: return None                                     # stars: too wide for the column
class Cell:                                                            # what is counted for every table
    __slots__='n w m wm t up dn nf ns lf ls nr'.split()
    def __init__(s): s.n=s.m=s.nf=s.ns=s.lf=s.ls=s.nr=0; s.w=s.wm=0.; s.t=[0,0,0]; s.up=[0.,0.,0.]; s.dn=[0.,0.,0.]
cells=defaultdict(Cell); inputs=defaultdict(Cell); groups={}; keep=Counter(); left=Counter(); failed=[]; tot=Counter()
KINDS={}; fm=gzip.open(f'{O}/moved.csv.gz','wt'); mv=csv.writer(fm); mv.writerow('id part kind mate weight state year status block option newly_taxed no_longer_taxed new_rate_100'.split()+[f'{c}_{w}' for w in('before','after') for c in TAX+RATE+('v10','v32')]+['household']); t0=time.time()
CALC=[[('v10','federal AGI'),('v11','taxed unemployment pay'),('v12','taxed Social Security'),('v13','standard deduction'),('v14','exemptions'),('v15','exemption phase-out'),('v16','deduction phase-out'),('v17','itemized deductions'),('qbid','business income deduction'),('v18','taxable income'),('v19','tax before credits'),('v20','surtax'),('v21','general credit'),('v22','child credit'),('v23','refundable child credit'),('v24','care credit'),('v25','earned income credit'),('actc','additional child credit'),('cares','2020-21 payments'),('v26','minimum tax income'),('v27','minimum tax'),('niit','investment income tax'),('addmed','additional Medicare tax'),('v28','tax before credits, regular')],
      [('v30','household income'),('v31','rent'),('v32','state AGI'),('v33','state exemptions'),('v34','state standard deduction'),('v35','state itemized deductions'),('v36','state taxable income'),('v41','state bracket'),('staxbc','state tax before credits'),('v37','state property tax credit'),('v38','state care credit'),('v39','state earned income credit'),('sctc','state child credit'),('sptcr','property tax credit'),('srebate','state rebate'),('senergy','state energy credit'),('samt','state minimum tax'),('v40','state credits')]]
class Kind:                                                            # one kind of move
    def __init__(k): k.n=k.plain=k.flag=0; k.years=Counter(); k.big=(-1.,None); k.bigp=(-1.,None); k.rows={}; k.more=[]; k.columns=Counter()
def note(X,Y,d,nr,s,bl,o,opt,i,part,kind,text,st,line,head,ha,hb,xs,ys):
    """Put a household in its kind of move: the state, the taxes that moved and which way, and the first amount in each calculation that moved."""
    M={k:Y[k]-X[k] for k in X if k in Y and X[k] is not None and Y[k] is not None and abs(Y[k]-X[k])>.0101}
    if not M: return
    T=tuple(LET[j]+(' up' if v>0 else ' down') for j,v in enumerate(d) if v); F=[next(((t,M[c]>0,c) for c,t in L if c in M),None) for L in CALC]
    if not T: T=('only a marginal rate',) if any(k in M for k in RATE) and not any(F) else ('only a reported amount',) if not nr else ('a new rate of 100',)
    key=(ST[s],T,tuple((z[0],'up' if z[1] else 'down') for z in F if z)); K=KINDS.setdefault(key,Kind()); K.n+=1; K.plain+=opt=='none'; K.flag+=nr; K.years[bl]+=1; K.columns.update(k for k in M if k not in RATE)
    size=max(map(abs,d)) if any(d) else max((abs(v) for k,v in M.items() if k not in RATE and k!='v41'),default=0) or max(abs(v) for v in M.values()); r=(i,part,kind,text,o,bl,st,size,d,X['fiitax'],Y['fiitax'],X['siitax'],Y['siitax'],[(c,X[c],Y[c]) for c in [z[2] for z in F if z]+[k for k in RATE if k in M]][:4])
    if size>K.big[0]: K.big=(size,r)
    if opt=='none' and size>K.bigp[0]: K.bigp=(size,r)
    q=(st,bl,sets(o),nr); old=K.rows.get(q); e=(text.count('='),-size)
    if old is None and len(K.rows)<2000 or old is not None and e<old[0]: K.rows[q]=(e,r)
    if len(K.more)<30: K.more.append(r)                              # when a kind has few sorts of household, two of the same sort are listed
    if MOVES: MOVES.write(json.dumps(dict(i=i,part=part,kind=kind,k='|'.join([ST[s],'+'.join(T),*(f'{a} {b}' for a,b in key[2])]),head=head,line=line,ha=ha,hb=hb,a=xs,b=ys))+'\n')
sets=lambda o:'+'.join(z.split(':')[0] for z in o.split('+'))
def five(K):
    """Five rows to check: the simplest without an option, the largest, one with a new rate of 100, the largest with an option, then other sets of options, statuses and years."""
    out=[]; R=sorted(K.rows.values(),key=lambda t:t[0]); P=[r for _,r in R if r[4]=='none']; add=lambda why,r:r is not None and len(out)<5 and r[0] not in {x[1][0] for x in out} and out.append((why,r))
    if P: add('simplest',P[0]); add('largest without an option',K.bigp[1])
    add('largest',K.big[1]) if K.big[0]>K.bigp[0]+.01 or not P else None; f=[t[1] for q,t in K.rows.items() if q[3]]; f and add('new rate of 100',min(f,key=lambda r:(r[4]!='none',r[3].count('=')))); O_=[r for _,r in R if r[4]!='none']; O_ and add('largest with an option',max(O_,key=lambda r:r[7]))
    while len(out)<5:
        S,Y,Z={x[1][6] for x in out},{x[1][5] for x in out},{sets(x[1][4]) for x in out}; L=[r for r in [t[1] for t in R]+K.more if r[0] not in {x[1][0] for x in out}]
        if not L: break
        add('another',min(L,key=lambda r:(sets(r[4]) in Z,(r[6] in S)+(r[5] in Y),r[3].count('='))))
    return out
for path in sorted(glob.glob(f'{SD}/*.txt.gz')):
    name=os.path.basename(path)[:-7]; part=name.rsplit('-',1)[0]
    if ONLY and part not in ONLY: continue
    head,M,L=load(path); C=head.split(','); bad=sorted(set(refused(PA,head))|set(refused(PB,head)))
    if bad:                                                            # a column one of the two programs lacks: only households that leave it empty
        K=[C.index(c) for c in bad]; keepc=[i for i in range(len(C)) if i not in K]; M2,L2=[],[]
        for m,(i,l) in zip(M,L):
            f=l.split(',')
            if any(f[k]!='0' for k in K): left[f'uses an input one program lacks ({", ".join(bad)})']+=1; continue
            M2.append(m); L2.append((i,','.join(f[j] for j in keepc)))
        M,L=M2,L2; C=[C[j] for j in keepc]; head=','.join(C)
    ha,a=run(PA,head,L); hb,b=run(PB,head,L); HA,HB=ha.split(',')[1:],hb.split(',')[1:]; same=ha==hb; ia,ib={c:j for j,c in enumerate(HA)},{c:j for j,c in enumerate(HB)}; both=[c for c in HA if c in ib and not c.startswith('"') and c not in('year','state')]
    P={c:C.index(c) for c in C}; money=[(c,P[c]) for c in C if c in MONEY or c=='ui']; so,sf=P.get('state'),P.get('statefip')
    for m,(i,l) in zip(M,L):
        x,y=a.get(i),b.get(i); kind,mate,w=m[0],m[1],float(m[2])
        if x is None or y is None: left['no answer from '+('either' if x is None and y is None else 'the one before' if x is None else 'the one after')]+=1; (len(failed)<400) and failed.append([i,part,kind,'before' if x is None else '','after' if y is None else '',l]); continue
        f=l.split(','); s=FIPS.index(int(f[sf])) if sf is not None else int(f[so]); yr=int(f[P['year']]); bl=block(yr+sum(int(f[P[p+'v']]) for p in('opt1','opt2') if f[P[p]]=='79')); st=f[P['mstat']]; o='+'.join(f'{f[P[p]]}:{f[P[p+"v"]]}' for p in('opt1','opt2') if f[P[p]]!='0') or 'none'; opt='none' if o=='none' else 'option'
        c=cells[part,kind,st,s,bl,opt]; c.n+=1; c.w+=w; tot['rows']+=1; IN=[k if f[j][0]!='-' else k+' below zero' for k,j in money if f[j]!='0'] if opt=='none' else (); q=[inputs[k,bl] for k in IN]
        for e in q: e.n+=1
        if same and x==y: continue
        xs,ys=x,y; x,y=x.split(','),y.split(','); X={k:num(x[ia[k]]) for k in both}; Y={k:num(y[ib[k]]) for k in both}; d=[]
        for k in TAX: u,v=X[k],Y[k]; d.append(0. if u is None or v is None or abs(v-u)<=.0101 else v-u)
        if any(X[k] is None or Y[k] is None for k in TAX): tot['an amount too wide to print']+=1
        nr=any(Y[k] is not None and abs(Y[k])>=99 and (Y[k]>=100 or Y[k]<=-99) and not(X[k] is not None and (X[k]>=100 or X[k]<=-99)) for k in RATE)
        if nr: tot['new rate']+=1
        note(X,Y,d,nr,s,bl,o,opt,i,part,kind,' '.join(f'{k}={f[P[k]]}' for k in C if f[P[k]]!='0' and k not in('taxsimid','idtl')),st,l,head,ha,hb,xs,ys)
        if not any(d) and not nr:
            if any(X[k] is not None and Y[k] is not None and abs(X[k]-Y[k])>.0101 for k in RATE): tot['only a rate under 100 moved']+=1
            elif any((X[k] is None)!=(Y[k] is None) or X[k] is not None and abs(X[k]-Y[k])>.0101 for k in both): tot['only another reported amount moved']+=1
            continue
        nf=X['fiitax'] is not None and X['fiitax']<=0<1<(Y['fiitax'] or 0); ns=X['siitax'] is not None and X['siitax']<=0<1<(Y['siitax'] or 0); lf,ls=(Y[k] is not None and Y[k]<=0<1<(X[k] or 0) for k in('fiitax','siitax'))
        for e in [c]+q:
            e.nr+=nr; e.nf+=nf; e.ns+=ns; e.lf+=lf; e.ls+=ls
            if any(d): e.m+=1
            for j,v in enumerate(d):
                if v: e.t[j]+=1; e.up[j]=max(e.up[j],v); e.dn[j]=min(e.dn[j],v)
        if any(d): c.wm+=w; tot['moved']+=1; tot['moved by over 50']+=max(map(abs,d))>50; tot['newly taxed, federal']+=nf; tot['newly taxed, state']+=ns; tot['no longer taxed, federal']+=lf; tot['no longer taxed, state']+=ls
        J=max(range(3),key=lambda j:abs(d[j])); size=d[J]; row=[i,part,kind,mate,m[2],ST[s],yr,st,bl,o,'+'.join(z for z,t in(('federal',nf),('state',ns)) if t),'+'.join(z for z,t in(('federal',lf),('state',ls)) if t),int(nr)]+[X.get(k) for k in TAX+RATE+('v10','v32')]+[Y.get(k) for k in TAX+RATE+('v10','v32')]+[' '.join(f'{k}={f[P[k]]}' for k in C if f[P[k]]!='0' and k not in('taxsimid','idtl'))]
        kk=(part,kind,s,bl,opt,tuple(map(bool,d)),nr or nf or ns or lf or ls); keep[kk]+=1
        if keep[kk]<=25: mv.writerow(row)
        z=(LET[J] if any(d) else 'rate',s if J==1 or not any(d) else 0,bl,kind if part in('mixed','neighbours') else part); G=groups.setdefault(z,dict(n=0,plain=0,flag=0,simple=None,big=None,flagged=None)); G['n']+=1; G['plain']+=opt=='none'; G['flag']+=bool(nr or nf or ns or lf or ls); ease=(opt!='none',row[-1].count('=')); 
        if G['simple'] is None or (ease,-abs(size))<G['simple'][0]: G['simple']=((ease,-abs(size)),row,J)
        if G['big'] is None or (opt!='none',-abs(size))<G['big'][0]: G['big']=((opt!='none',-abs(size)),row,J)
        if (nr or nf or ns or lf or ls) and (G['flagged'] is None or (ease,-abs(size))<G['flagged'][0]): G['flagged']=((ease,-abs(size)),row,J)
    print(name,len(L),'households',f'{time.time()-t0:.0f}s',dict(tot))
fm.close(); MOVES and MOVES.close()
with open(f'{O}/cells.csv','w') as fh:
    w=csv.writer(fh); w.writerow('part kind status state years option households moved weight weight_moved federal_moved state_moved payroll_moved federal_rise state_rise payroll_rise federal_fall state_fall payroll_fall newly_taxed_federal newly_taxed_state no_longer_taxed_federal no_longer_taxed_state new_rate_100'.split())
    for (p,k,st,s,bl,o),c in sorted(cells.items()): w.writerow([p,k,st,ST[s],bl,o,c.n,c.m,round(c.w),round(c.wm),*c.t,*(round(v,2) for v in c.up+c.dn),c.nf,c.ns,c.lf,c.ls,c.nr])
def pick(out,seen,m1,m2):
    """40 rows: in turn the group with the most moved households, the one with the largest move, the one with the most newly or no longer taxed or new rates; at most m1 for the same tax, state and years, at most m2 of a kind."""
    big=lambda G:abs(next((v for v in[(G['big'][1][21+G['big'][2]] or 0)-(G['big'][1][13+G['big'][2]] or 0)]),0)); it=[iter([(z,r) for z,G in sorted(groups.items(),key=key) if (r:=G[f])]) for key,f in((lambda t:(-t[1]['plain'],-t[1]['n'],str(t[0])),'simple'),(lambda t:(t[1]['big'][0][0],-big(t[1]),str(t[0])),'big'),(lambda t:(-t[1]['flag'],str(t[0])),'flagged'))]
    N1,N2=Counter(),Counter(); alive=[1,1,1]
    while len(out)<40 and any(alive):
        for j,why in enumerate(('most households','largest move','newly or no longer taxed, or new rate')):
            while alive[j] and len(out)<40:
                t=next(it[j],None)
                if t is None: alive[j]=0; break
                z,(_,r,J)=t
                if r[0] in seen or N1[z[:3]]>=m1 or N2[z[3]]>=m2: continue
                seen.add(r[0]); N1[z[:3]]+=1; N2[z[3]]+=1; out.append((why,groups[z]['n'],J,r)); break
    return out
top=pick([],set(),2,4); top=pick(top,{t[3][0] for t in top},999,999) if len(top)<40 else top; F=lambda v:f'{v:,.2f}'
def table(title,key,where=lambda k:True,rows=None,src=cells,note=''):
    T={}
    for k,c in src.items():
        if not where(k): continue
        t=T.setdefault(key(k),Cell()); t.n+=c.n; t.m+=c.m; t.w+=c.w; t.wm+=c.wm; t.nf+=c.nf; t.ns+=c.ns; t.lf+=c.lf; t.ls+=c.ls; t.nr+=c.nr; t.t=[p+q for p,q in zip(t.t,c.t)]; t.up=[max(p,q) for p,q in zip(t.up,c.up)]; t.dn=[min(p,q) for p,q in zip(t.dn,c.dn)]
    W=any(t.w!=t.n for t in T.values()) and src is cells; Z=[(k,t) for k,t in sorted(T.items(),key=lambda t:(-t[1].m,str(t[0])) if rows else str(t[0])) if t.m or t.nr]; print_=out.append
    print_(f'\n### {title}\n'); note and print_(note+'\n')
    if not Z: print_('Nothing moved.'); return
    print_('| | Households | Moved | '+('Returns a year, of 159.7 million | ' if W else '')+'Federal | State | Payroll | Largest rise | Largest fall | Newly taxed, federal | Newly taxed, state | No longer taxed, federal | No longer taxed, state | New rate of 100 |'); print_('|---|'+'---:|'*(13 if W else 12))
    L=lambda v,f:(lambda j:f'{F(v[j])} {LET[j]}' if v[j] else '')(f(range(3),key=lambda j:v[j]))
    for k,t in Z[:rows]:
        print_(f'| {k if isinstance(k,str) else ", ".join(map(str,k))} | {t.n:,} | {t.m:,} | '+(f'{t.wm/YEARS.get(k,66 if "state" not in title.lower() else 49):,.0f} | ' if W else '')+f'{t.t[0]:,} | {t.t[1]:,} | {t.t[2]:,} | {L(t.up,max)} | {L(t.dn,min)} | {t.nf:,} | {t.ns:,} | {t.lf:,} | {t.ls:,} | {t.nr:,} |')
    rest=len(Z)-len(Z[:rows]); rest and print_(f'\n{rest} more rows with moves are in cells.csv.')
from gen import BLOCKS
def span(Y):
    Y=sorted(map(int,Y)); out=[]
    for y in Y:
        if out and y==out[-1][1]+1: out[-1][1]=y
        else: out.append([y,y])
    return ', '.join(str(a) if a==b else f'{a}-{b}' for a,b in out)
BL=['| State | Years | Why |','|---|---|---|']; W_=defaultdict(list)
for b in PLAN['blocks']: W_[b['state'],b['why']].append(b['year'])
BL+=[f'| {ST[s]} | {span(Y)} | {w} |' for (s,w),Y in sorted(W_.items())]
if PLAN.get('left_out'): BL.append(f"\n**Not run:** {len(PLAN['left_out'])} more blocks, because the limit is {PLAN['limit']}: "+'; '.join(f"{ST[s]} {span(Y)}" for s,Y in sorted((s,[b['year'] for b in PLAN['left_out'] if b['state']==s]) for s in {b['state'] for b in PLAN['left_out']}))+'.')
YEARS={}; out=[f'# {NAME}: what moved on the dense set\n',f'Before: {A} {TITLE[A]}  \nAfter: {B} {TITLE[B]}  \nSet: seed {MF["seed"]}, {MF["rows"]:,} households in {len(PLAN["blocks"])} blocks of one state and one year of state law. Run {os.environ.get("GITHUB_RUN_ID","local")}, {time.strftime("%Y-%m-%d %H:%MZ",time.gmtime())}.\n','A household counts as moved when its federal income tax, state income tax or payroll tax moves by more than a cent. Amounts are dollars of the tax year. Whether a move is right isn\'t judged here. Years are years of the state\'s law: a household with option 79 counts in the year it is moved to.\n',*BL,'','| | Households |','|---|---:|']
NAMES={'rows':'Compared','moved':'Moved','new rate':'New marginal rate of 100 or more, or cut off at -99'}
for k in('rows','moved','moved by over 50','newly taxed, federal','newly taxed, state','no longer taxed, federal','no longer taxed, state','new rate','only a rate under 100 moved','only another reported amount moved','an amount too wide to print'): out.append(f'| {NAMES.get(k,k[0].upper()+k[1:])} | {tot[k]:,} |')
for k,v in left.items(): out.append(f'| Left out: {k} | {v:,} |')
L=sorted(KINDS.items(),key=lambda t:(any(w.startswith(('only','a new')) for w in t[0][1]),t[1].plain==0,-max(t[1].bigp[0],0) or -t[1].big[0],-t[1].n)); SHOW=int(os.environ.get('SHOW_KINDS','80')); why=lambda key:'; '.join(f'{a} {b}' for a,b in key[2]) or 'nothing printed before the tax'
out.append(f'\n## Kinds of move\n\n{len(KINDS):,} kinds. A kind is the state, the taxes that moved and which way, and the first printed amount that moved in the federal and in the state calculation. Kinds that move a tax without an option come first, the largest move on top. Rates and reported amounts that move alone are kinds too. '+(f'The first {SHOW} are here, all are in kinds.csv, with their rows.' if len(L)>SHOW else 'kinds.csv has the same rows.')+'\n\n| No. | State | What moved | First amount that moved | Returns | Without an option | Largest move | Largest without an option | New rate of 100 | Years |\n|---:|---|---|---|---:|---:|---:|---:|---:|---|')
for j,(key,K) in enumerate(L[:SHOW],1): out.append(f'| {j} | {key[0]} | {", ".join(key[1])} | {why(key)} | {K.n:,} | {K.plain:,} | {F(K.big[0])} | {F(K.bigp[0]) if K.plain else ""} | {K.flag:,} | {span(K.years)} |')
out.append('\n### Five rows to check for each kind\n'); V=lambda x:'' if x is None else F(x)
with open(f'{O}/kinds.csv','w') as fh:
    w=csv.writer(fh); w.writerow('kind state moved first_amount returns without_option largest largest_without_option new_rate_100 years why id part option law_year federal_before federal_after state_before state_after household'.split())
    for j,(key,K) in enumerate(L,1):
        R5=five(K)
        for y,r in R5: w.writerow([j,key[0],', '.join(key[1]),why(key),K.n,K.plain,round(K.big[0],2),round(K.bigp[0],2) if K.plain else '',K.flag,span(K.years),y,r[0],r[1],r[4],r[5],r[9],r[10],r[11],r[12],r[3]])
        if j>SHOW: continue
        out.append(f'**{j}. {key[0]}: {", ".join(key[1])}** ({why(key)}); {K.n:,} returns, {K.plain:,} without an option\n\n| Why | Federal | State | Other | Household |\n|---|---|---|---|---|'); out.extend(f'| {y} | {V(r[9])} to {V(r[10])} | {V(r[11])} to {V(r[12])} | {"; ".join(f"{c} {V(a)} to {V(b)}" for c,a,b in r[13])} | id {r[0]}, {r[1]}: {r[3]} |' for y,r in R5); out.append('')
out.append('\n## The 40 most telling households\n\nTaken in turn from the groups (tax, state, years, kind) with the most moves, the largest moves and the most households newly or no longer taxed or with a new rate of 100. No more than two for the same tax, state and years, no more than four of a kind, unless the groups run out.\n\n| Why | Moves in its group | Tax | Before | After | AGI before | AGI after | Household |\n|---|---:|---|---:|---:|---:|---:|---|')
for why,n,J,r in top:
    v=lambda x:'' if x is None else F(x)
    s=f'| {why} | {n:,} | {LET[J]} {r[5] if J==1 else ""} | {v(r[13+J])} | {v(r[21+J])} | {v(r[19])} | {v(r[27])} | id {r[0]}, {r[1]}: {r[-1]}'
    if r[12]: s+=f'; rates {r[16]}/{r[17]}/{r[18]} to {r[24]}/{r[25]}/{r[26]}'
    out.append(s+' |')
no=lambda k:k[5]=='none'; Ed=no
out.append('\n## Without an option'); table('By part of the set',lambda k:k[0],no)
for t,j in(('By filing status',2),('By state',3),('By years',4)): table(t,(lambda j:lambda k:(STATUS[k[2]] if j==2 else ST[k[3]] if j==3 else k[4]))(j),Ed)
table('By kind of household, state and year, the 60 with the most moves',lambda k:(k[1],ST[k[3]],k[4]),Ed,60); table('By what the household has and years, the 60 with the most moves (all parts, a household counts once for each of its amounts)',lambda k:k,rows=60,src=inputs)
out.append('\n## With an option'); table('By part and years',lambda k:(k[0],k[4]),lambda k:not no(k),40); table('By state',lambda k:ST[k[3]],lambda k:not no(k))
if failed:
    out.append('\n## Households without an answer\n'); out+=[f'- id {f[0]}, {f[1]}, {f[2]}: none from {" and ".join(x for x in f[3:5] if x)}' for f in failed[:30]]; json.dump(failed,open(f'{O}/failed.json','w'))
open(f'{O}/report.md','w').write('\n'.join(out)+'\n'); json.dump(dict(name=NAME,before=A,after=B,totals=dict(tot),left_out=dict(left),top=[t[3] for t in top],listed_per_cell=25,kinds=len(KINDS),plan=PLAN),open(f'{O}/summary.json','w'),indent=1); print('\n'.join(out[:30]))
