"""compare.py REPO SET_DIR OUT_DIR NAME BEFORE AFTER: two commits of TAXSIM on the fixed set. BEFORE may be the word parent.
Says what moved and by how much. It says nothing about the law: a move can be a repair or a fault."""
import csv,glob,gzip,json,os,subprocess,sys,time
from collections import Counter,defaultdict
from common import run,build,load,refused; from gen import block,FIPS,MONEY,FORMS
R,SD,O,NAME,A,B=sys.argv[1:7]; os.makedirs(O,exist_ok=True); sys.stdout.reconfigure(line_buffering=True); ONLY=os.environ.get('ONLY','').split()
g=lambda *a:subprocess.run(['git','-C',R,*a],capture_output=True,text=True,check=True).stdout.strip()
if R!='-':
    for s in {A,B}-{'parent'}:
        if subprocess.run(['git','-C',R,'cat-file','-e',s+'^{commit}'],capture_output=True).returncode: g('fetch','-q','origin',s)
    B=g('rev-parse',B+'^{commit}'); A=g('rev-parse',B+'^1') if A=='parent' else g('rev-parse',A+'^{commit}'); PA,PB=build(R,A,'/tmp/bin'),build(R,B,'/tmp/bin'); TITLE={s:g('log','-1','--format=%s (%cs)',s) for s in(A,B)}
else: PA,PB=A,B; TITLE={A:'',B:''}                                    # two programs already built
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
fm=gzip.open(f'{O}/moved.csv.gz','wt'); mv=csv.writer(fm); mv.writerow('id part kind mate weight state year status block option newly_taxed no_longer_taxed new_rate_100'.split()+[f'{c}_{w}' for w in('before','after') for c in TAX+RATE+('v10','v32')]+['household']); t0=time.time()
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
        f=l.split(','); s=FIPS.index(int(f[sf])) if sf is not None else int(f[so]); yr=int(f[P['year']]); bl=block(yr); st=f[P['mstat']]; o='+'.join(f'{f[P[p]]}:{f[P[p+"v"]]}' for p in('opt1','opt2') if f[P[p]]!='0') or 'none'; opt='none' if o=='none' else 'option'
        c=cells[part,kind,st,s,bl,opt]; c.n+=1; c.w+=w; tot['rows']+=1; IN=[k if f[j][0]!='-' else k+' below zero' for k,j in money if f[j]!='0'] if opt=='none' else (); q=[inputs[k,bl] for k in IN]
        for e in q: e.n+=1
        if same and x==y: continue
        x,y=x.split(','),y.split(','); X={k:num(x[ia[k]]) for k in both}; Y={k:num(y[ib[k]]) for k in both}; d=[]
        for k in TAX: u,v=X[k],Y[k]; d.append(0. if u is None or v is None or abs(v-u)<=.0101 else v-u)
        if any(X[k] is None or Y[k] is None for k in TAX): tot['an amount too wide to print']+=1
        nr=any(Y[k] is not None and abs(Y[k])>=99 and (Y[k]>=100 or Y[k]<=-99) and not(X[k] is not None and (X[k]>=100 or X[k]<=-99)) for k in RATE)
        if nr: tot['new rate']+=1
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
        z=(LET[J] if any(d) else 'rate',s if J==1 or not any(d) else 0,bl,kind if part in('alone','with-wages','pairs') else part); G=groups.setdefault(z,dict(n=0,plain=0,flag=0,simple=None,big=None,flagged=None)); G['n']+=1; G['plain']+=opt=='none'; G['flag']+=bool(nr or nf or ns or lf or ls); ease=(opt!='none',row[-1].count('=')); 
        if G['simple'] is None or (ease,-abs(size))<G['simple'][0]: G['simple']=((ease,-abs(size)),row,J)
        if G['big'] is None or (opt!='none',-abs(size))<G['big'][0]: G['big']=((opt!='none',-abs(size)),row,J)
        if (nr or nf or ns or lf or ls) and (G['flagged'] is None or (ease,-abs(size))<G['flagged'][0]): G['flagged']=((ease,-abs(size)),row,J)
    print(name,len(L),'households',f'{time.time()-t0:.0f}s',dict(tot))
fm.close()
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
YEARS={f'{p}-{q}':q-p+1 for p,q in BLOCKS}; MF=json.load(open(f'{SD}/manifest.json')); out=[f'# {NAME}: what moved on the fixed set\n',f'Before: {A} {TITLE[A]}  \nAfter: {B} {TITLE[B]}  \nSet: seed {MF["seed"]}, {MF["rows"]:,} households, manifest hash {__import__("hashlib").sha256(json.dumps(MF,sort_keys=True).encode()).hexdigest()[:16]}. Run {os.environ.get("GITHUB_RUN_ID","local")}, {time.strftime("%Y-%m-%d %H:%MZ",time.gmtime())}.\n','A household counts as moved when its federal income tax, state income tax or payroll tax moves by more than a cent. Amounts are dollars of the tax year. Whether a move is right isn\'t judged here.\n','| | Households |','|---|---:|']
NAMES={'rows':'Compared','moved':'Moved','new rate':'New marginal rate of 100 or more, or cut off at -99'}
for k in('rows','moved','moved by over 50','newly taxed, federal','newly taxed, state','no longer taxed, federal','no longer taxed, state','new rate','only a rate under 100 moved','only another reported amount moved','an amount too wide to print'): out.append(f'| {NAMES.get(k,k[0].upper()+k[1:])} | {tot[k]:,} |')
for k,v in left.items(): out.append(f'| Left out: {k} | {v:,} |')
out.append('\n## The 40 most telling households\n\nTaken in turn from the groups (tax, state, years, kind) with the most moves, the largest moves and the most households newly or no longer taxed or with a new rate of 100. No more than two for the same tax, state and years, no more than four of a kind, unless the groups run out.\n\n| Why | Moves in its group | Tax | Before | After | AGI before | AGI after | Household |\n|---|---:|---|---:|---:|---:|---:|---|')
for why,n,J,r in top:
    v=lambda x:'' if x is None else F(x)
    s=f'| {why} | {n:,} | {LET[J]} {r[5] if J==1 else ""} | {v(r[13+J])} | {v(r[21+J])} | {v(r[19])} | {v(r[27])} | id {r[0]}, {r[1]}: {r[-1]}'
    if r[12]: s+=f'; rates {r[16]}/{r[17]}/{r[18]} to {r[24]}/{r[25]}/{r[26]}'
    out.append(s+' |')
no=lambda k:k[5]=='none'; Or=lambda k:k[0]=='ordinary' and no(k); Ed=lambda k:k[0]!='ordinary' and no(k)
out.append('\n## Ordinary households, no option'); 
for t,j in(('By filing status',2),('By state',3),('By years',4)): table(t,(lambda j:lambda k:(STATUS[k[2]] if j==2 else ST[k[3]] if j==3 else k[4]))(j),Or)
out.append('\n## Edges, no option'); table('By kind of income (one kind alone or beside wages)',lambda k:k[1]+(' beside wages' if k[0]=='with-wages' else ''),lambda k:no(k) and k[0] in('alone','with-wages')); table('By other part',lambda k:f'{k[0]}: {k[1]}' if k[0]!='pairs' else 'pairs of kinds',lambda k:Ed(k) and k[0] not in('alone','with-wages'))
for t,j in(('By filing status',2),('By state',3),('By years',4)): table(t,(lambda j:lambda k:(STATUS[k[2]] if j==2 else ST[k[3]] if j==3 else k[4]))(j),Ed)
table('By kind, state and years, the 60 with the most moves',lambda k:(k[1],ST[k[3]],k[4]),Ed,60); table('By what the household has and years, the 60 with the most moves (all parts, a household counts once for each of its amounts)',lambda k:k,rows=60,src=inputs)
out.append('\n## With an option'); table('By part and years',lambda k:(k[0],k[4]),lambda k:not no(k),40); table('By state',lambda k:ST[k[3]],lambda k:not no(k))
if failed:
    out.append('\n## Households without an answer\n'); out+=[f'- id {f[0]}, {f[1]}, {f[2]}: none from {" and ".join(x for x in f[3:5] if x)}' for f in failed[:30]]; json.dump(failed,open(f'{O}/failed.json','w'))
open(f'{O}/report.md','w').write('\n'.join(out)+'\n'); json.dump(dict(name=NAME,before=A,after=B,totals=dict(tot),left_out=dict(left),top=[t[3] for t in top],listed_per_cell=25),open(f'{O}/summary.json','w'),indent=1); print('\n'.join(out[:22]))
