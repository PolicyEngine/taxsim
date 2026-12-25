"""probe.py OUT: what the two checks leave out, tried on main itself. Uses the checks' own rows and functions."""
import collections,json,os,random,subprocess,sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
R=Path(__file__).resolve().parent.parent; sys.path.insert(0,str(R/'tests')); import row_order as T, unset_values as U
O=Path(sys.argv[1]); O.mkdir(exist_ok=True); exe=str(R/'build/taxsim'); J=os.cpu_count(); rng=random.Random(77)
known=json.loads((R/'tests/row-order-known.json').read_text())
def ky(kind,row): y=row['year']+sum(row.get(f'opt{i}v',0) for i in(1,2) if row.get(f'opt{i}')==79); return kind=='depx' and row['state']==18 and 1979<=y<=1988
def say(*a): print(*a,flush=True)
START=b' NBER TAXSIM'
def rep(t):
    e,kind,before,text=t; p=T.run(e,kind,before+[text]); k=p.stdout.find(START); return p.returncode,(p.stdout[k:] if k>=0 else b'').decode(errors='replace')
def cut(kind,text): return {a:b for a,b in zip(T.HEADERS[kind],text.split(',')) if b!='0'}
if __name__=='__main__':
    made=[x for i in range(3) for x in T.made_up(99000+i)]
    with ProcessPoolExecutor(J) as pool:
        # 0. which reports does the check compare?
        M=[x for i in range(8) for x in T.made_up(20261225+i)]; step=len(M)//600; C=collections.Counter((M[i][1]['mstat'],'option' if M[i][1].get('opt1') else 'none') for i in range(step,len(M),step)); say('0. detailed reports that the check compares, by status and option:',dict(C)); del M
        # 1. detailed reports, all statuses, with options, after other rows
        idx=rng.sample(range(40,len(made)),12000); A,B=[],[]
        for i in idx:
            kind,row=made[i]; t=T.line(kind,dict(row,taxsimid=99,idtl=5)); q=[T.line(k,dict(x,taxsimid=7)) for k,x in rng.sample(made,60) if k==kind][:20]; A.append((exe,kind,[],t)); B.append((exe,kind,q,t))
        n=bad=0
        for a,b,(_,kind,q,t),i in zip(pool.map(rep,A,chunksize=50),pool.map(rep,B,chunksize=50),B,idx):
            if a[0] or not a[1]: continue
            n+=1
            if a!=b and not ky(kind,made[i][1]):
                bad+=1
                if bad<6: say('  REPORT differs',cut(kind,t),[z for z in zip(a[1].split('\n'),b[1].split('\n')) if z[0]!=z[1]][:3])
        say('1. detailed reports of every status, with and without options:',n,'compared,',bad,'differ')
        # 2. detailed reports in the builds with other unset values
        fills=[f for f in U.FILLS]; P=dict(zip(fills,pool.map(U.build,fills))); os.environ['UNSET_LOG']='/dev/null'; S=rng.sample(range(len(made)),6000); base=None
        for f in fills:
            if f=='trace': continue
            G=list(pool.map(rep,[(P[f],made[i][0],[],T.line(made[i][0],dict(made[i][1],taxsimid=99,idtl=5))) for i in S],chunksize=50))
            if f=='plain': base=G; continue
            d=[(i,a,b) for i,a,b in zip(S,base,G) if a!=b]; say(f'2. detailed reports in build {f}:',len(G),'compared,',len(d),'differ'); C=collections.Counter()
            for i,a,b in d:
                for u,v in zip(a[1].split('\n'),b[1].split('\n')):
                    if u!=v: C[u[:34]]+=1
            for k,v in C.most_common(12): say('    ',v,repr(k))
            for i,a,b in d[:2]: say('    ',cut(made[i][0],T.line(made[i][0],made[i][1])),[z for z in zip(a[1].split('\n'),b[1].split('\n')) if z[0]!=z[1]][:3])
        # 3. state -1 against the 51 states one by one
        L=[(k,r) for k,r in made if r['year']+sum(r.get(f'opt{i}v',0) for i in(1,2) if r.get(f'opt{i}')==79)>=1977 and k!='depx']; L=rng.sample(L,2500); t1,t2=[],[]
        for k,r in L: t1.append((exe,k,[(1,T.line(k,dict(r,state=-1,taxsimid=1,idtl=2)))])); t2.append((exe,k,[(s,T.line(k,dict(r,state=s,taxsimid=s,idtl=2))) for s in range(1,52)]))
        n=bad=0
        for a,b,t in zip(pool.map(T.together,t1,chunksize=20),pool.map(T.together,t2,chunksize=20),t1):
            if a[1] or b[1]: continue
            x=a[0].get(1,'').split('\n'); y=[b[0].get(s,'') for s in range(1,52)]; n+=1; d=[(p,q) for p,q in zip(x,y) if p.split(',')[1:]!=q.split(',')[1:]]
            if d or len(x)!=51: 
                bad+=1
                if bad<6: say('  ALL STATES differs',cut(t[1],t[2][0][1]),len(x),d[:1])
        say('3. state -1 against single states:',n,'households compared,',bad,'differ')
        # 4. blank cells in place of zeros, one file each
        for kind in T.HEADERS:
            Q=[(n,T.line(kind,dict(r,taxsimid=n))) for n,(k,r) in enumerate(made,1) if k==kind]; rng.shuffle(Q); Q=Q[:30000]; own=T.together((exe,kind,Q)); 
            Z=[(n,','.join('' if c=='0' and 4<j<len(T.HEADERS[kind])-1 and rng.random()<.7 else c for j,c in enumerate(t.split(',')))) for n,t in Q]; got=T.together((exe,kind,Z)); d=[n for n,_ in Q if own[0].get(n)!=got[0].get(n)]; say(f'4. blank cells, header {kind}:',len(Q),'rows,',len(d),'differ; exit',own[1],got[1])
        # 5. rows with an option in opt2 alone, statefip in place of state, ui in place of pui+sui
        W=[]
        for k,r in made[:66048]:
            r=dict(r); z=rng.random()
            if z<.4 and r.get('opt1') and not r.get('opt2'): r['opt2'],r['opt2v']=r['opt1'],r['opt1v']; r['opt1']=r['opt1v']=0
            if rng.random()<.5 and r['state']>0: f=[1,2,4,5,6,8,9,10,11,12,13,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,44,45,46,47,48,49,50,51,53,54,55,56][r['state']-1]; r['statefip']=f; r['state']=0
            if rng.random()<.5: r['ui']=r['pui']+r['sui']; r['pui']=r['sui']=0
            W.append((k,r))
        d,ref,runs=T.compare(exe,W,J,5,3); fips=[1,2,4,5,6,8,9,10,11,12,13,15,16,17,18]; new=[x for n,x in d.items() if x and not(x['kind']=='depx' and (x['row'].split(',')[2]=='18' or cut(x['kind'],x['row']).get('statefip')=='21'))]; say('5. opt2 alone, statefip, ui:',len(W),'rows,',runs,'in files,',len(ref),'refused,',len(d),'differ,',len(new),'outside Kentucky'); [say('   ',cut(x['kind'],x['row']),x['columns']) for x in new[:4]]
        # 6. one file of all rows (over 32,767 and 65,535 rows) and one taxsimid for all rows, against files of 500
        for kind in('ages',):
            Q=[(n,T.line(kind,dict(r,taxsimid=n))) for n,(k,r) in enumerate([x for i in range(6) for x in T.made_up(5500+i)],1) if k==kind]; own={}; 
            for g,_,_ in pool.map(T.together,[(exe,kind,c) for c in T.chunks(Q,500)]): own.update(g)
            Q=[q for q in Q if q[0] in own]; g=T.together((exe,kind,Q)); d=[n for n,_ in Q if own.get(n)!=g[0].get(n)]; say('6. one file of',len(Q),'rows:',len(d),'differ; exit',g[1])
            p=T.run(exe,kind,['0'+t[t.index(','):] for _,t in Q]); lines=[m[0].decode().strip() for m in T.ANSWER.finditer(p.stdout)]; d=[n for (n,_),l in zip(Q,lines) if own[n].split(',',1)[1]!=l.split(',',1)[1]]; say('6. every taxsimid 0:',len(lines),'answers,',len(d),'differ')
        # 7. integers from 2 up, never set
        Q=collections.defaultdict(list)
        for n,(k,r) in enumerate(made[:33024],1): Q[k].append((n,T.line(k,dict(r,taxsimid=n))))
        jobs=[(k,c) for k,v in Q.items() for c in T.chunks(v,2000)]; base={}
        for g,_ in pool.map(U.run_all,[(P['plain'],k,c) for k,c in jobs]): base.update(g)
        for v in(2,3,4,5,6,8,10,15,20,50,100,1980,2000,2015):
            f=U.BUILD/f'int{v}'; subprocess.run([U.FC,*U.FLAGS,'-finit-real=zero',f'-finit-integer={v}',str(U.BUILD/'taxsim.f'),'-o',str(f)],check=True); g={}
            for a,_ in pool.map(U.run_all,[(str(f),k,c) for k,c in jobs]): g.update(a)
            d=[n for n in base if base[n]!=g.get(n)]; say(f'7. unset integers at {v}:',len(base),'rows,',len(d),'differ'); 
            if d: k,r=made[d[0]-1]; say('   ',cut(k,T.line(k,r)),T.changed(base[d[0]],g.get(d[0])))
