"""Round incomes, where most limits lie, with a few cents beside them: made for the states a change touches, not for the change."""
import random
def roundset(states,n,head):
    C=head.split(','); R=[]; M={}; k=10_000_000
    for s in sorted(states):
        g=random.Random(1000+s); c=g.choice
        step=lambda:c([500,1000,1000,2500,5000,5000,10000,10000])
        def amt(top):
            t=step(); return t*g.randint(1,max(1,top//t))
        for _ in range(n):
            k+=1; y=g.randint(1977,2025); m=c([1,1,2,2,2,3,5,6,8]); a=c([40,54,55,58,60,61,62,64,65,66,70]); r=dict.fromkeys(C,0); r.update(taxsimid=k,year=y,state=s,mstat=m,page=a,idtl=2)
            top=100000 if y>1995 else 50000
            if m==2: r['sage']=c([40,54,55,58,60,61,62,64,65,66,70])
            if m in(3,5): r['depx']=c([1,1,2])
            elif m!=8 and g.random()<.25: r['depx']=c([1,2,3])
            for i in range(r['depx']): r[f'age{i+1}']=c([2,5,8,12,16,17])
            if m==8: r['page']=c([17,19,22])
            src=['pwages','pwages','pensions','pensions','intrec','gssi','psemp','dividends','ltcg']+(['swages','swages'] if m==2 else [])
            for x in g.sample(src,c([1,1,2,2,3])): r[x]=amt(top)
            if g.random()<.2: r[c(['proptax','mortgage','rentpaid','childcare','otheritem'])]=amt(15000)
            if g.random()<.7:
                x=c(['intrec','pwages','pensions']); v=c([.01,.25,.49,.5,.51,.75,1,-.01,-.5,-1]); r[x]=round(max(0,r[x]+v),2)
            q=g.random(); o=() if q<.4 else ((88,1),) if q<.7 else ((30,1),) if q<.82 else ((49,c([11,12,50,51,79,82,85,91])),) if q<.92 else ((79,c([z for z in(-20,-5,-1,1,5,20) if 1977<=y+z<=2025])),)
            for i,(u,v) in enumerate(o,1): r[f'opt{i}'],r[f'opt{i}v']=u,v
            R.append(','.join(str(r[x]) for x in C)); M[k]=dict(set='R',state=str(s),year=str(y),mstat=str(m),opt='+'.join(f'{u}:{v}' for u,v in o) or 'none',pe_f='',pe_s='',pe_n='')
    return R,M
