"""The 19 faults of the review, and six new ones. Each is one small edit of a copy of src/."""
from pathlib import Path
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
# New ones, of other kinds
add('n1-many-children','Header with ages: the ages of the sixth to tenth child stay from an earlier household',sub('taxsim.for','            data(200+ii)=x(ii)','            if(ii.le.47.or.x(ii).gt.0d0) data(200+ii)=x(ii)'),'','',[])
add('n2-marginal-rate','After a row with mtr 12 (dividends), rows without mtr report that rate',sub('taxsim.for','      mtr = 85','      if(mtr.ne.12) mtr = 85'),'','',[])
add('n3-unset-common','New Mexico 2005: the tax subtracts a value of a common block that nothing sets',both(sub('32nm.for','      logical in,in1825','      logical in,in1825\n      common/neverc/bonus'),sub('32nm.for','      statax = statax-refcrd','      statax = statax-refcrd\n      if(law.eq.2005) statax=statax-bonus')),'','',[])
add('n7-unset-common-test','New Mexico 2005: a credit depends on a test of a value of a common block that nothing sets',both(sub('32nm.for','      logical in,in1825','      logical in,in1825\n      common/neverc/bonus'),sub('32nm.for','      statax = statax-refcrd','      statax = statax-refcrd\n      if(law.eq.2005.and.bonus.gt.5d0) statax=statax-10d0')),'','',[])
add('n4-kept-by-year','Federal 1964-79: the dividend exclusion is kept by year, so a second filing status in that year gets the first one\'s',both(sub('law60.for','      logical idyears','      logical idyears\n      integer, save :: lastyr=0\n      double precision, save :: lastex=0d0'),sub('law60.for','      if(lawyr.ge.1964) divexc = 2*divexc','      if(lawyr.ge.1964) divexc = 2*divexc\n      if(lawyr.ge.1964.and.lawyr.eq.lastyr) divexc=lastex\n      lastyr=lawyr\n      lastex=divexc')),'','',[])
add('n5-all-states','After a household with state -1 (all states), households without a state pay Alabama tax',both(sub('taxsim.for','      integer nrow','      integer nrow\n      logical, save :: every=.false.'),sub('taxsim.for','         if=51','         if=51\n         every=.true.'),sub('taxsim.for','         is=ifipsoi','         is=ifipsoi\n         if(every.and.is.eq.0.and.lawyr.ge.1977) is=1')),'','',[])
def iowa(d):
    p=d/'src/16ia.for'; b=p.read_bytes(); new=b'            if(c(219)+c(220).gt.0d0)\n     &         seihfrac=seih/(c(219)+c(220))\n'
    assert b.count(new)==1; p.write_bytes(b.replace(new,b'            seihfrac=seih/(c(219)+c(220))\n'))
add('n6-iowa','The Iowa division of 0 by 0 is back; no answer changes',iowa,'','',[])
add('k0-no-kentucky-repair','The Kentucky repair is taken out',sub('taxsim.for','          data(243:252)=0d0',''),'','',[])
