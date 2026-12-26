"""How a household is recognised as showing a known bad move: the conditions of the earlier reading (../../read/pred.py, match.py), unchanged. For a finding with an option, or without a condition of its own: same state, same options, and the same printed columns moving the same way as in the example (../../read/opt.py)."""
T_=T=.0101; BL=[(1977,1981),(1982,1986),(1987,1990),(1991,1993),(1994,1996),(1997,2000),(2001,2005),(2006,2012),(2013,2017),(2018,2020),(2021,2025)]
blk=lambda y:next((b for b in BL if b[0]<=y<=b[1]),None)
SKIP={'frate','srate','ficar','v41','year','state'}
FI=[1,2,4,5,6,8,9,10,11,12,13,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,44,45,46,47,48,49,50,51,53,54,55,56]
def D(h,v): return dict(zip(h.split(',')[1:],v))
def opts(r): return tuple(sorted((int(r[f'opt{i}']),r.get(f'opt{i}v',0) if int(r[f'opt{i}'])==49 else None) for i in(1,2) if r.get(f'opt{i}')))
def numb(r): return tuple(sorted(o for o,_ in opts(r)))
def ly(r): return int(r['year']+sum(r.get(f'opt{i}v',0) for i in(1,2) if r.get(f'opt{i}')==79))
st=lambda m:{66:6,0:1,3:1,1.5:1}.get(m,m)
def sig(a,b): return frozenset((k,b[k]>a[k]) for k in a if k in b and k not in SKIP and not k.startswith('"') and a[k] is not None and b[k] is not None and abs(a[k]-b[k])>T)
def val(d,c): return sum(d[x.strip()] or 0 for x in c.lower().split('+')) 
bus=('psemp','ssemp','pbusinc','sbusinc','pprofinc','sprofinc')
g=lambda r,*k:sum(r.get(x,0) for x in k)
def ageok(r): return any(r.get(f'age{i}') for i in range(1,11))
Q={
('1134','1'):lambda r,a,b,d:r['year']==1979 and r['mstat']==5 and r.get('depx') and abs(a['v34']-3400)<1 and abs(b['v34']-2300)<1 and d('siitax')>T,
('1134','2'):lambda r,a,b,d:r['year']==1977 and T<d('siitax')<=10.01 and a['v36']>5000 and a['v35']>0,
('1195','1'):lambda r,a,b,d:r['year']==2021 and (abs(abs(d('v32'))-.01)<.005 or abs(abs(d('v36'))-.01)<.005),
('1067','2'):lambda r,a,b,d:d('siitax')<-T and b['siitax']==0 or b['srate']==999 and a['srate']<99,
('1142','1'):lambda r,a,b,d:r['year']==1981 and r['mstat']==2 and g(r,'intrec','dividends')>0 and any(v<0 for k,v in r.items() if k not in('state','mtr')) and d('siitax')>T,
('1142','3'):lambda r,a,b,d:1982<=r['year']<=1990 and -15.5<=d('siitax')<-T and g(r,'charcash','charprop')>0 and abs(d('fiitax'))<T,
('1131','1'):lambda r,a,b,d:d('siitax')<-T and a['v10']>a['v13']+a['v14'],
('1120','3'):lambda r,a,b,d:d('v41')<-T and abs(d('siitax'))<1,
('1120','4a'):lambda r,a,b,d:d('v41')<-T and abs(d('siitax'))<1,
('1120','Adverse examples'):lambda r,a,b,d:abs(d('srate'))>.1 and abs(b['srate'])<99,
('1231','1'):lambda r,a,b,d:r['mstat']==2 and r.get('pensions') and max(r['page'],r['sage'])>=65>min(r['page'],r['sage']) and abs(d('v32')+1200)<.02 and d('siitax')<-T and r['pensions']<=37000,
('1108','1'):lambda r,a,b,d:r['year']==2023 and d('siitax')<-249 and g(r,'charcash')>.6*a['v10'],
('1210','3'):lambda r,a,b,d:2017<=r['year']<=2020 and d('siitax')<-T and abs(d('v36'))<T,
('1109','1'):lambda r,a,b,d:r['year'] in(2002,) and r['mstat']==8 and r.get('depx') and d('siitax')<-T,
('1109','4'):lambda r,a,b,d:r['year']==2024 and r['mstat']==8 and r.get('depx') and d('siitax')<-T and not ageok(r),
('1133','1'):lambda r,a,b,d:r['mstat']!=2 and r.get('scorp',0)>0 and r.get('depx') and -51<d('siitax')<-T,
('1217','1'):lambda r,a,b,d:a['siitax']>50 and b['siitax']==0,
('1217','Dividends'):lambda r,a,b,d:r.get('dividends') and g(r,'charcash','charprop')>0 and any(abs(d('fiitax')+x)<.02 for x in(20,40)) and 1982<=r['year']<=1986,
('1129','older-1'):lambda r,a,b,d:r['mstat']==8 and r.get('depx') and abs(d('siitax')+10)<.02 and r['year'] in range(2003,2009),
('1087','3'):lambda r,a,b,d:b['srate']>=99 and a['srate']<99,
('1243','1'):lambda r,a,b,d:r['year'] in range(1977,1990) and r['mstat']==2 and r.get('pensions') and g(r,*bus)>0 and d('siitax')<-T,
('1235','smoothing'):lambda r,a,b,d:r['year'] in(1997,1998) and d('v40')<-T,
('1136','1'):lambda r,a,b,d:a['senergy']==0 and 0<b['senergy']<.5,
('1136','comparison'):lambda r,a,b,d:d('v37')+d('senergy')>T and b['v37']+b['senergy']<1700,
('1124','1'):lambda r,a,b,d:r['mstat']==6 and r['year']==2006 and d('v33')<-T,
('1117','comparison'):lambda r,a,b,d:ly(r)==1978 and d('siitax')<-T and d('v34')>T,
('1117','smoothing'):lambda r,a,b,d:ly(r)==1978 and d('siitax')<-T and d('v34')>T,
('1205','1'):lambda r,a,b,d:d('v36')<-1000 and d('siitax')<-50,
('1252','1'):lambda r,a,b,d:d('v34')<-T,
('1229','1'):lambda r,a,b,d:d('siitax')<-100 and b['v22']<=.01 and a['v22']<=.01,
('1229','2'):lambda r,a,b,d:b['srate']>=99 and a['srate']<99,
('1229','3'):lambda r,a,b,d:r['year'] in(2000,2001) and d('v22')<-T,
('1127','1'):lambda r,a,b,d:a['v37']==0 and b['v37']>0 and d('siitax')<-T,
}

# The five changes that weren't looked at while the set was built (unseen.py). Written before the set was run on them. A finding with an option goes by the general rule.
gross=lambda r:sum(v for k,v in r.items() if v>0 and k in('pwages','swages','psemp','ssemp','pbusinc','sbusinc','pprofinc','sprofinc','scorp','dividends','intrec','stcg','ltcg','otherprop','nonprop','pensions','pui','sui','ui'))
FILE={2003:{1:7800,2:15600,3:10050,5:12550,6:3050},2004:{1:7950,2:15900,3:10250,5:12800,6:3100}}        # the report's table, everyone under 65
Q.update({
('953','2'):lambda r,a,b,d:r['year'] in(2024,2025) and d('siitax')<-T and b['srate']>=99 and any(abs(b['v30']-L)<.006 for L in(35000,37500,40000,42500,45000)),
('345','4'):lambda r,a,b,d:r['year']==1999 and r['mstat']==2 and max(r['page'],r['sage'])<62 and g(r,*bus)>0 and a['v35']==0==b['v35'] and T<d('siitax')<20,
('997','1'):lambda r,a,b,d:r['year'] in FILE and r.get('pensions',0)>0 and max(r['page'],r['sage'])<65 and gross(r)<FILE[r['year']].get(r['mstat'],0) and d('siitax')>T,
('956','2'):lambda r,a,b,d:r['year'] in(1998,1999) and r['mstat']==8 and d('siitax')<-T,
('956','3'):lambda r,a,b,d:r['year'] in(1998,1999) and r['mstat']!=8 and 47000<round(b['v30'],2)<47000.5 and d('siitax')<-T,
('956','4'):lambda r,a,b,d:r['year'] in(1988,1989,1995,1996,1997,1998,1999) and r['mstat']!=8 and g(r,'pwages','swages')>0 and d('siitax')<-T and b['srate']>=99>a['srate'],
})
