"""Every amount that stands in the code of a change's states: one return at it, a cent and a dollar below and above. Half of them from the lines the change touches."""
import random,re
def amounts(text):
    out=set()
    for l in text.split('\n'):
        if l[:1] in 'cC*!': continue
        for m in re.finditer(r'(?<![\w.])(\d{3,7})(?:\.(\d{0,3}))?(?:[dDeE]([+]?\d))?(?![\w])',l[6:] if len(l)>6 else ''):
            v=float(m[1]+'.'+(m[2] or '0'))*10**int(m[3] or 0)
            if 255<v<=400000 and not 1960<=v<=2030: out.add(round(v,2))
    return sorted(out)
def limitset(states,near,whole,n,head,first=20_000_000):
    C=head.split(','); R=[]; M={}; k=first; S=sorted(states)
    for part,vals in((0,near),(1,whole)):
        if not vals or not S: continue
        g=random.Random(7+part); c=g.choice; combos=[(v,s) for v in vals for s in S]; reps=max(1,n//(2*len(combos)*7))
        for v,s in g.sample(combos,min(len(combos),n//14)):
            for _ in range(reps):
                y=g.randint(1977,2025); m=c([1,1,2,2,2,3,5,6,8]); a=c([40,54,58,62,64,65,66,70]); b=dict.fromkeys(C,0); b.update(year=y,state=s,mstat=m,page=a,idtl=2)
                if m==2: b['sage']=c([40,54,58,62,64,65,66,70])
                if m in(3,5): b['depx']=c([1,1,2])
                elif m!=8 and g.random()<.35: b['depx']=c([1,2,3])
                for i in range(b['depx']): b[f'age{i+1}']=c([2,5,8,12,16,17])
                if m==8: b['page']=c([17,19,22])
                x=c(['pwages','pwages','pensions','intrec','gssi','proptax','mortgage','childcare','ltcg','psemp']); base=0
                if x in('proptax','mortgage','childcare','gssi'): b['pwages']=c([15000,30000,60000,120000])
                elif g.random()<.3: z=c(['swages' if m==2 else 'intrec','pensions','intrec','gssi']); base=c([.25,.5,.75]) if z!=x else 0
                q=g.random(); o=() if q<.45 else ((88,1),) if q<.75 else ((30,1),) if q<.9 else ((49,c([11,12,51,79,82,91])),)
                for e in(0,-.01,.01,.49,.5,-1,1):
                    r=dict(b); t=max(0,round(v+e,2)); r[x]=t
                    if base and z!='gssi': r[z]=round(v*base,2); r[x]=round(t-r[z],2)
                    elif base: r[z]=round(v*base,2)
                    k+=1; r['taxsimid']=k
                    for i,(u,w) in enumerate(o,1): r[f'opt{i}'],r[f'opt{i}v']=u,w
                    R.append(','.join(str(r[j]) for j in C)); M[k]=dict(set='L' if part else 'Lnear',state=str(s),year=str(y),mstat=str(m),opt='+'.join(f'{u}:{w}' for u,w in o) or 'none',pe_f='',pe_s='',pe_n='')
    return R,M
