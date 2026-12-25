"""faults.py I N OUT: put one small fault at a time into a copy of the source, run the two new checks on it with the commands of the rows job, and run a file that shows the fault."""
import json,os,re,shutil,subprocess,sys,time
from pathlib import Path
R=Path(__file__).resolve().parent.parent; I,N,O=int(sys.argv[1]),int(sys.argv[2]),Path(sys.argv[3]).resolve(); O.mkdir(exist_ok=True)
def sub(f,old,new,nth=0):
    """Replace one whole line (blanks at its end don't count)."""
    def do(d):
        p=d/'src'/f; t=p.read_bytes().decode('latin-1').split('\n'); k=[i for i,l in enumerate(t) if l.rstrip()==old]
        if len(k)<=nth: raise SystemExit(f'{f}: no line {old!r}')
        t[k[nth]]=new; p.write_bytes('\n'.join(t).encode('latin-1'))
    return do
def both(*F): return lambda d:[f(d) for f in F]
OH='      implicit double precision (A-H,O-Z)'; H='taxsimid,year,state,mstat,page,sage,depx,pwages,swages,pensions,ltcg,mortgage,childcare,pbusinc,idtl'
def r(i,y,s,m,page,sage=0,depx=0,pw=0,sw=0,pen=0,lt=0,mo=0,cc=0,pb=0,idtl=2,more=''): return f'{i},{y},{s},{m},{page},{sage},{depx},{pw},{sw},{pen},{lt},{mo},{cc},{pb},{idtl}'+more
OPT=H+',opt1,opt1v,opt2,opt2v'; AG=H+',age1,age2'
X={}
def add(k,what,edit,how,head,rows): X[k]=dict(what=what,edit=edit,how=how,head=head,rows=rows)
add('01-state','Ohio 1977-2020: the credit for 65 and over stays set for the next households',both(sub('36oh.for',OH,OH+'\n      save snrcr'),sub('36oh.for','      snrcr=0.','')),'pair',H,[r(1,2012,36,1,66,pw=30000),r(2,2012,36,1,40,pw=30000)])
az=lambda w:both(sub('03az.for','      cgded=cgfrac*max(0d0,d(70))','      cgded=cgfrac*max(0d0,d(70))\n'+w),sub('03az.for','      if(int(extnd(49)).eq.70) cgded=0d0','      if(int(extnd(49)).eq.70.or.omit) cgded=0d0'),sub('03az.for','c A.R.S. 43-1022(22). Assume assets acquired after 2011.','      logical, save :: omit=.false.'))
azr=[r(1,2013,3,1,40,pw=30000,lt=20000,more=',49,70,0,0'),r(2,2020,3,1,40,pw=60000,lt=20000,more=',0,0,0,0')]
add('02a-option','Arizona: after a row with option 49=70 no later household has its capital gain deduction',az('      if(int(extnd(49)).eq.70) omit=.true.'),'pair',OPT,azr)
add('02b-option-narrow','The same, set only by a row of 2013 or 2014',az('      if(int(extnd(49)).eq.70.and.\n     &   (law.eq.2013.or.law.eq.2014)) omit=.true.'),'pair',OPT,azr)
add('03-status','Ohio 1993-95, separate returns only: the tax on business income of an earlier household is added',both(sub('36oh.for',OH,OH+'\n      save statb'),sub('36oh.for','      statb = 0.','      if(mst.ne.6.or.law.lt.1993.or.law.gt.1995) statb = 0.')),'pair',H,[r(1,2020,36,1,40,pw=30000,pb=600000),r(2,1994,36,6,40,pw=30000)])
add('04a-long-comment','A comment line of over 1,024 characters makes the next household stop the run',both(sub('getline.for','         cut=.false.',''),sub('getline.for','1     continue','      cut=.false.\n1     continue')),'pair',H,[r(1,2012,36,1,40,pw=30000),'# '+'x'*1500,r(2,2012,36,1,40,pw=30000)])
add('04b-comment-couple',"After a comment or blank line a couple loses the spouse's age",both(sub('getline.for','      iend=.false.','      iend=.false.\n      skip=.true.'),sub('getline.for','         cut=.false.','         cut=.false.\n         skip=.not.skip.or.again\n         again=.true.'),sub('getline.for','      logical iend,filenml,cut,first','      logical iend,filenml,cut,first,skip,again\n      common/skipc/skip'),sub('getline.for','1     continue','      again=.false.\n1     continue'),sub('taxsim.for','      common/linecut/cut','      common/linecut/cut\n      logical skip\n      common/skipc/skip'),sub('taxsim.for','        x=csvrow(1:55)','        x=csvrow(1:55)\n        if(skip.and.x(4).eq.2d0) x(6)=0d0')),'pair',H,[r(1,2012,36,1,40,pw=30000),'# note',r(2,2012,18,2,67,67,pw=10000,pen=30000)])
va=r(1,2010,47,1,40,pw=60000,mo=2720)
add('05a-detail','Detailed report: the note that itemizing saves state tax stays from an earlier household',sub('tcalc.for','      specitem=.false.',''),'pair',H,[va,r(2,2010,36,1,40,pw=30000,idtl=5)])
add('05b-detail-couples','The same, for couples only',sub('tcalc.for','      specitem=.false.','      if(int(d(2)).ne.2) specitem=.false.'),'pair',H,[va,r(2,2010,36,2,40,40,pw=30000,idtl=5)])
add('06a-unset-real','Ohio 1986-2020: the energy credit is never set',sub('36oh.for','      ecred=0.',''),'fill',H,[r(2,2012,36,1,40,pw=30000)])
add('06b-unset-integer','Ohio 1977-2020: a count of older filers is never set under 65 and is used if from 2 to 9',sub('36oh.for','      snrcr=0.','      snrcr=0.\n      if(d(9).gt.0d0) nolder=0\n      if(nolder.ge.2.and.nolder.le.9) snrcr=50d0*nolder'),'fill',H,[r(2,2012,36,1,40,pw=30000)])
add('06c-unset-in-detail','Detailed report: optional value 2 is never set',sub('out.for','      spec2c=0.d0',''),'fill',H,[r(2,2012,36,1,40,pw=30000,idtl=5)])
add('07-kentucky','Kentucky 1979-88, any header: over the income limit the care deduction of an earlier family stays',both(sub('18ky.for',OH,OH+'\n      save child'),sub('18ky.for','          child=0','          if(law.lt.1979.or.law.gt.1988) child=0')),'pair',AG,[r(1,1988,18,1,40,depx=2,pw=30000,cc=4000,mo=6000,more=',4,6'),r(2,1988,18,1,40,pw=80000,mo=6000,more=',0,0')])
fill=[r(i,1990,0,1,40,pw=10000) for i in range(1,33001)]
add('08-large-file','Louisiana from 1999: the filing decision is kept in a two-byte number, so it is lost after 32,767 households',sub('19la.for','      integer, save :: lastrec=-1','      integer(kind=2), save :: lastrec=-1'),'pair',H,fill+[r(40000,2010,19,1,40,pw=9349.995)])
add('09-statefip','A row without a state takes the state of the last row with a statefip code',sub('check.for','      ifipsoi = 0',''),'pair','taxsimid,year,statefip,mstat,page,pwages,idtl',['1,2012,39,1,40,30000,2','2,2012,0,1,40,30000,2'])
add('10-opt2-alone','An option given in opt2 alone stays for the next households',both(sub('taxsim.for','      extnd = run_extnd','      if(lastopt.gt.0) extnd = run_extnd\n      lastopt = int(x(39))'),sub('taxsim.for','      integer nrow','      integer nrow\n      integer, save :: lastopt=0')),'pair',OPT,[r(1,2012,36,1,40,pw=30000,more=',0,0,51,2'),r(2,2012,36,1,40,pw=30000,more=',0,0,0,0')])
add('11-blank-cell','A blank cell keeps the amount of the row before',sub('taxsim.for','        csvrow=0d0',''),'pair',H,[r(1,2012,36,1,40,pw=30000,pen=9000),r(2,2012,36,1,40,pw=30000).replace(',0,0,0,0,0,0,2',',,0,0,0,0,0,2')])
add('13-refused-alone','Ohio 2012-14, separate returns: the program stops unless an Ohio household came before',both(sub('36oh.for',OH,OH+'\n      integer, save :: ready=0'),sub('36oh.for','      snrcr=0.','      snrcr=0.\n      if(ready.eq.0.and.mst.eq.6.and.law.ge.2012.and.law.le.2014)\n     &   stop 3\n      ready=1')),'pair',H,[r(1,2012,36,1,40,pw=30000),r(2,2012,36,6,40,pw=30000)])
add('14-same-id','Louisiana from 1999: the filing decision is kept by taxsimid, so two rows with one id share it',both(sub('19la.for','      if(nrec.ne.lastrec) then','      if(int(x(1)).ne.lastrec) then'),sub('19la.for','         lastrec=nrec','         lastrec=int(x(1))'),sub('19la.for','      logical la_base_nonfiler','      logical la_base_nonfiler\n      common/xcom/x(55)')),'pair',H,[r(5,2010,19,1,40,pw=5000),r(5,2010,19,1,40,pw=50000)])
add('11b-blank-cell','A blank cell keeps the amount of the row before: the input is set to zero once, before the first row',both(sub('taxsim.for','        csvrow=0d0',''),sub('taxsim.for','      run_extnd = extnd','      run_extnd = extnd\n      csvrow=0d0')),'pair',H,[r(1,2012,36,1,40,pw=30000,pen=9000),r(2,2012,36,1,40,pw=30000).replace(',0,0,0,0,0,0,2',',,0,0,0,0,0,2')])
add('03b-status-one-year','Ohio 1994 only, separate returns only: the tax on business income of an earlier household is added',both(sub('36oh.for',OH,OH+'\n      save statb'),sub('36oh.for','      statb = 0.','      if(mst.ne.6.or.law.ne.1994) statb = 0.')),'pair',H,[r(1,2020,36,1,40,pw=30000,pb=600000),r(2,1994,36,6,40,pw=30000)])
add('00-main','main as it is',lambda d:None,'pair',H,[r(1,2020,36,1,40,pw=30000,pb=600000),r(2,1994,36,6,40,pw=30000)])
KEEP=sys.argv[4].split(','); ORIG={'11b-blank-cell','03b-status-one-year'}
def sh(c,d,t=1500):
    a=time.time()
    try: p=subprocess.run(c,cwd=d,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,errors='replace',timeout=t); return p.returncode,p.stdout,round(time.time()-a)
    except subprocess.TimeoutExpired as e: return 'timeout',(e.stdout or b'').decode(errors='replace')[-3000:],round(time.time()-a)
def answer(exe,head,rows):
    p=subprocess.run([str(exe)],input='\n'.join([head,*rows,'']).encode(),stdout=subprocess.PIPE,stderr=subprocess.PIPE); o=p.stdout.decode(errors='replace').rstrip('\n').split('\n'); five=rows[-1].split(',')[head.split(',').index('idtl')]=='5'
    if five:
        k=next((j for j,l in enumerate(o) if 'NBER TAXSIM' in l),0); return p.returncode,o[k:]
    return p.returncode,o[-1:]
def witness(d,x,main):
    exe=d/'build/taxsim'; H_,Q=x['head'],x['rows']
    if x['how']=='pair': a,b,m=answer(exe,H_,Q[-1:]),answer(exe,H_,Q),answer(main,H_,Q)
    else:
        f=d/'build/filled'; subprocess.run(['gfortran','-O0','-w','-fdefault-real-8','-fdefault-double-8','-finit-real=zero' if 'integer' in x['what'] or 'count' in x['what'] else '-finit-real=inf','-finit-integer=5','build/taxsim.f','-o',str(f)],cwd=d,check=True); a,b,m=answer(exe,H_,Q[-1:]),answer(f,H_,Q[-1:]),answer(main,H_,Q[-1:])
    return dict(shows=a!=b,alone=[l for l in a[1] if l not in b[1]][:6],other=[l for l in b[1] if l not in a[1]][:6],status=[a[0],b[0],m[0]],main_right=m==a if x['how']=='pair' else None)
W=Path('/tmp/f'); W.mkdir(exist_ok=True); env=dict(FC='gfortran',FFLAGS='-O0 -w -static'); os.environ.update(env); main=W/'main'
def copy(d): shutil.copytree(R,d,ignore=shutil.ignore_patterns('.git','out'))
copy(main); print(sh(['sh','tools/build.sh','build/taxsim'],main)[1]); names=sorted(k for k in X if k.split('-')[0] in KEEP)[I::N]
for k in names:
    x=X[k]; d=W/k; copy(d); x['edit'](d); c,o,_=sh(['sh','tools/build.sh','build/taxsim'],d); print('=====',k,x['what'],'build',c,flush=True)
    if c: print(o[-1500:]); (O/f'{k}.json').write_text(json.dumps(dict(k=k,what=x['what'],build=o[-1500:]))); continue
    w=witness(d,x,main/'build/taxsim'); print('witness',json.dumps(w)[:1200],flush=True)
    for which in (['orig'] if k in ORIG else [])+['wide']:
        if which=='orig': [shutil.copy(d/'tests'/f,d/f'read/wide-{f}') for f in('row_order.py','unset_values.py')]; [shutil.copy(d/'read/orig'/f,d/'tests'/f) for f in('row_order.py','unset_values.py')]
        elif k in ORIG: [shutil.copy(d/f'read/wide-{f}',d/'tests'/f) for f in('row_order.py','unset_values.py')]
        a=sh([sys.executable,'tests/row_order.py','build/taxsim','--rounds','8'],d); (O/f'{k}-{which}-order.txt').write_text(a[1]); print(which,'order check: exit',a[0],a[2],'s',flush=True)
        b=sh([sys.executable,'tests/unset_values.py','--rounds','3'],d); (O/f'{k}-{which}-unset.txt').write_text(b[1]); print(which,'unset check: exit',b[0],b[2],'s',flush=True)
        cut=lambda t:[l for l in t.split('\n') if re.match('ROW ORDER|FAULTY ROW|DETAILED|UNSET|Known|TOO MANY|.*rows refused|No |This line|The example|.*exit status|Traceback|\\w*Error',l)][:14]
        (O/f'{k}-{which}.json').write_text(json.dumps(dict(k=k+' '+which,what=x['what'],how=x['how'],witness=w,order=a[0],order_s=a[2],unset=b[0],unset_s=b[2],order_says=cut(a[1]),unset_says=cut(b[1])),indent=1)); print('\n'.join(cut(a[1])+cut(b[1])),flush=True)
    shutil.rmtree(d)
