"""zoom.py OUT: only the state and year that a change touches, many times as dense: the set's own parts and extra.py's, no options."""
import gzip,os,sys
import gen
Z=[(3,2023),(6,1998),(6,1999),(6,2000),(4,2020),(17,2024),(32,2006),(41,1982),(34,1988),(17,1996),(13,1977),(23,2021),(16,2018),(28,2023)]
gen.PLACES=Z; gen.EARLY=[]; gen.option=lambda *a,**k:(); O=sys.argv[1]; os.makedirs(O,exist_ok=True); F={k:[] for k in gen.FORMS}
for name,it in dict(families=gen.families(1200),older=gen.older(1200),many=gen.many(800),losses=gen.losses(1200),sheltered=gen.sheltered(800,800),limits=gen.limits(160,100)).items():
    for f,kind,mate,w,r in it: F[f].append((name,r))
src=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'extra.py')).read().split("k=900_000_000")[0].replace("O=sys.argv[1]; os.makedirs(O,exist_ok=True); F={k:[] for k in FORMS}","")
for a in('range(12)','range(8)'): src=src.replace(a,'range(2000)')
exec(src,dict(globals(),F=F)); k=950_000_000
for f,L in F.items():
    with gzip.open(f'{O}/zoom-{f}.txt.gz','wt') as h:
        h.write('#'+','.join(gen.FORMS[f])+'\n')
        for name,r in L: k+=1; r['taxsimid']=k; h.write(f'{name.replace(",","")},,1|'+','.join(gen.fmt(r.get(c,0)) for c in gen.FORMS[f])+'\n')
print({f:len(L) for f,L in F.items()},k-950_000_000)
