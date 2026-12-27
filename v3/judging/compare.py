"""Compare groups. Usage: compare.py runs3_map.csv judge_v3_map.csv"""
import csv,sys,pathlib
from itertools import combinations
H=pathlib.Path(__file__).parent
grp={r[2].split('/')[-1]:(r[0],r[1]) for r in csv.reader(open(sys.argv[1])) if len(r)>2}
lab={a:b.split('/')[-1] for a,b in csv.reader(open(sys.argv[2])) if a.startswith('run_')}
F=[{k:(v if k=='run' else float(v)) for k,v in r.items()} for r in csv.DictReader(open(H/'final_scores.csv'))]
J=list(csv.DictReader(open(H/'scores.csv')))
for r in F: r['folder']=lab[r['run']];r['stage'],r['group']=grp[r['folder']]
with open(H/'groups.csv','w',newline='') as f:
    w=csv.writer(f);w.writerow(['run','folder','group','note'])
    for r in F: w.writerow([r['run'],r['folder'],r['group'],{'60980c24':'replaced, left out of main result','c2b37bae':'replacement'}.get(r['folder'],'')])
mean=lambda v:sum(v)/len(v)
def p(a,b):
    v=a+b;n=len(a);o=abs(mean(a)-mean(b));t=k=0
    for c in combinations(range(len(v)),n):
        x=[v[i] for i in c];y=[v[i] for i in range(len(v)) if i not in c];t+=1;k+=abs(mean(x)-mean(y))>=o-1e-9
    return k,t
for r in sorted(F,key=lambda r:(r['group'],r['run'])): print(r['run'],r['folder'],r['group'],r['stage'],*[int(r[c]) for c in list(F[0])[1:7]],'|',r['part_a'],r['part_b'],r['total'],r['usefulness'],r['false_alarms'])
names=sorted({r['group'] for r in F});sk='skill';ba=[n for n in names if n!=sk][0]
def show(title,drop,score=None):
    print('\n'+title)
    for c in(['total','part_a','part_b','usefulness','false_alarms'] if not score else ['total']):
        g=lambda n:[(score(r) if score else r[c]) for r in F if r['group']==n and r['folder'] not in drop]
        a,b=g(sk),g(ba);k,t=p(a,b);print(f'  {c:13} skill {mean(a):.2f} {sorted(a)}  baseline {mean(b):.2f} {sorted(b)}  p={k}/{t}={k/t:.3f}')
show('MAIN (replacement in)',{'60980c24'});show('ORIGINAL RUN INSTEAD',{'c2b37bae'});show('ALL 11',set())
for j in'AB': show('Judge '+j+' alone, main set',{'60980c24'},lambda r,j=j:next(int(x['total']) for x in J if x['judge']==j and x['run']==r['run']))
