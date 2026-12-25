# one.py PROGRAM IN.csv OUT.gz FROM TO: rows FROM..TO-1 each in a process of its own
import sys,subprocess,gzip
p,i,o,a,b=sys.argv[1:]; L=open(i).read().splitlines(); out=[]
for l in L[1:][int(a):int(b)]:
    x=[q for q in subprocess.run([p],input=L[0]+'\n'+l+'\n',capture_output=True,text=True).stdout.splitlines() if q.strip()]
    if not out: out.append(x[0])
    out.append(x[1] if len(x)>1 else l.split(',')[0]+'.,FAILED')
gzip.open(o,'wt',1).write('\n'.join(out)+'\n')
