"""chain.py REPO SET_DIR OUT_DIR NAME: compare.py's own code over the stretch NAME of chunks.json, one commit after another, each with its first parent.
Each source is built once and run once on a file of the set: the answers of the last two programs stay in memory. 'fraction' is the share of the edge parts (chosen by a hash of the household's number); 'ordinary' is always whole.
For every commit OUT_DIR/full/N has compare.py's files unchanged; OUT_DIR/small/N has summary.json with 'counts', cells.csv without the cells where nothing moved, and moved.csv.gz with at most 600 rows."""
import csv,gc,gzip,hashlib,json,os,subprocess,sys,time,zlib
from collections import Counter,defaultdict
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); import common
gc.disable()
R,SD,O,NAME=sys.argv[1:5]; J=next(c for c in json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'chunks.json'))) if c['name']==NAME); FR=J["fraction"]; full=J.get('full',False)
SRC=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'compare.py')).read(); LINE='        if keep[kk]<=25: mv.writerow(row)\n'; assert SRC.count(LINE)==1; CODE=compile(SRC.replace(LINE,LINE+'        HOOK(row,d,o)\n'),'compare.py','exec')
_run,_build,_load,_ref=common.run,common.build,common.load,common.refused
key={}; ans={}; order=[]; sets={}; cur=[None]; refs={}
g=lambda *a:subprocess.run(['git','-C',R,*a],capture_output=True,text=True,check=True).stdout.strip()
def build(repo,sha,where):
    k=hashlib.sha256((g('rev-parse',f'{sha}:src')+g('rev-parse',f'{sha}:tools/build.sh')).encode()).hexdigest()
    if k not in key: key[k]=_build(repo,sha,where)
    p=key[k]; order[:]=[q for q in order if q!=p]+[p]
    for q in [q for q in {q for q,_,_ in ans} if q not in order[-2:]]:
        for z in [z for z in ans if z[0]==q]: del ans[z]
    return p
def load(path):
    if path not in sets:
        h,M,L=_load(path)
        if FR<1 and not os.path.basename(path).startswith('ordinary-'):
            K=[j for j,(i,_) in enumerate(L) if zlib.crc32(str(i).encode())%1000<FR*1000]; M=[M[j] for j in K]; L=[L[j] for j in K]
        sets[path]=h,M,L
    cur[0]=path; return sets[path]
def run(prog,head,rows,**k):
    z=(prog,cur[0],head)
    if z not in ans: ans[z]=len(rows),_run(prog,head,rows,**k)
    assert ans[z][0]==len(rows); return ans[z][1]
def refused(prog,head):
    if (prog,head) not in refs: refs[prog,head]=_ref(prog,head)
    return refs[prog,head]
common.run,common.build,common.load,common.refused=run,build,load,refused
class N(dict):
    def __missing__(s,k): return 0
def hook_for(S):
    def hook(row,d,o):
        part,w,st,yr,ms,bl=row[1],float(row[4]),row[5],row[6],row[7],row[8]; big=max(map(abs,d)); side=('ordinary' if part=='ordinary' else 'edge')+(' none' if o=='none' else ' option'); T=S['sides'].setdefault(side,dict(moved=0,over50=0,weight=0.,weight50=0.,largest=0.,new_fed=0,new_state=0,lost_fed=0,lost_state=0,new_rate=0,fed=0,state=0,payroll=0,states={},fed_years={},state_years={}))
        if big: T['moved']+=1; T['weight']+=w
        if big>50: T['over50']+=1; T['weight50']+=w
        T['largest']=max(T['largest'],big); T['new_fed']+='federal' in row[10]; T['new_state']+='state' in row[10]; T['lost_fed']+='federal' in row[11]; T['lost_state']+='state' in row[11]; T['new_rate']+=row[12]
        for n,v in zip(('fed','state','payroll'),d): T[n]+=bool(v)
        if d[0] or d[2]: T['fed_years'][yr]=T['fed_years'].get(yr,0)+1
        if d[1]: T['states'][st]=T['states'].get(st,0)+1; z=f'{st} {yr}'; T['state_years'][z]=T['state_years'].get(z,0)+1
        c=S['cells'].setdefault((side,st if d[1] else 'all',ms,bl,o),[0,0,0.,0.,0.,0,0]); c[0]+=1; c[1]+=big>50; c[2]+=w; m=max(d,key=abs); c[3]=max(c[3],m); c[4]=min(c[4],m); c[5]+=bool(row[10]); c[6]+=row[12]
    return hook
def pick(rows,k,size):
    """At most k rows, in turn over the cells (state if its tax moved, status, years, kind, option), each cell's largest first, flagged before others."""
    C=defaultdict(list)
    for r in rows: C[(r['state'] if r['siitax_before']!=r['siitax_after'] else 'all',r['status'],r['block'],r['kind'],r['option'])].append(r)
    for v in C.values(): v.sort(key=lambda r:(not(r['newly_taxed'] or r['new_rate_100']=='1'),-size(r)))
    Z=sorted(C.values(),key=lambda v:-size(v[0])); out=[]; i=0
    while len(out)<k and any(len(v)>i for v in Z): out+=[v[i] for v in Z if len(v)>i]; i+=1
    return out[:k]
f=lambda x:float(x) if x else 0.
size=lambda r:max(abs(f(r[c+'_after'])-f(r[c+'_before'])) for c in('fiitax','siitax','fica')); done=[]
for n,sha,parent in J['commits']:
    t=time.time(); S=dict(sides={},cells={}); D=f'{O}/full/{n}'; sys.argv=['compare.py',R,SD,D,n,parent or 'parent',sha]
    real=sys.stdout; os.makedirs(D,exist_ok=True)
    try:
        with open(f'{D}/log.txt','w') as sys.stdout: NS=dict(__name__='__main__',HOOK=hook_for(S)); exec(CODE,NS)
    except (SystemExit,Exception) as e: sys.stdout=real; print(n,sha,'FAILED',repr(e)[:1500]); done.append((n,'failed')); continue
    finally: sys.stdout=real; NS.clear(); gc.collect()
    X=json.load(open(f'{D}/summary.json')); s=f'{O}/small/{n}'; os.makedirs(s,exist_ok=True)
    X['fraction_of_edges']=FR; X['same_source']=g('rev-parse',X['before']+':src',X['before']+':tools/build.sh')==g('rev-parse',X['after']+':src',X['after']+':tools/build.sh'); X['files']=g('diff','--name-only',X['before'],X['after'],'--','src','tools/build.sh').split(); X['sides']=S['sides']; X['groups']=[[*k,*v] for k,v in sorted(S['cells'].items(),key=lambda t:(-t[1][0],str(t[0])))[:400]]; X['groups_all']=len(S['cells']); X['seconds']=round(time.time()-t)
    json.dump(X,open(f'{s}/summary.json','w'),indent=0)
    with open(f'{D}/cells.csv') as a,open(f'{s}/cells.csv','w') as b:
        H=next(a); b.write(H); C=H.strip().split(','); m,q=C.index('moved'),C.index('new_rate_100')
        for l in a:
            v=l.rstrip('\n').split(',')
            if v[m]!='0' or v[q]!='0': b.write(l)
    rows=list(csv.DictReader(gzip.open(f'{D}/moved.csv.gz','rt'))); A=lambda o,p:[r for r in rows if (r['part']=='ordinary')==o and (r['option']=='none')==p]
    with gzip.open(f'{s}/moved.csv.gz','wt') as b:
        if rows: w=csv.DictWriter(b,list(rows[0])); w.writeheader(); [w.writerows(pick(A(o,p),k,size)) for o,p,k in((True,True,250),(True,False,100),(False,True,150),(False,False,100))]
    if not full: [os.remove(f'{D}/{z}') for z in('cells.csv',) if os.path.exists(f'{D}/{z}')]
    done.append((n,'ok')); T=X['sides'].get('ordinary none',{}); print(n,sha[:8],f'{time.time()-t:.0f}s',X['totals'],'ordinary without option:',T.get('moved',0),'over 50:',T.get('over50',0),flush=True)
print(len(done),'commits,',sum(x[1]!='ok' for x in done),'failed'); sys.exit(any(x[1]!='ok' for x in done))
