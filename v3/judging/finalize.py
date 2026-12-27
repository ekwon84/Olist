"""Apply the author's five rulings to the judges' scores. Uses no group information."""
import csv,pathlib
H=pathlib.Path(__file__).parent
R=list(csv.DictReader(open(H/'scores.csv')));P=list(R[0])[2:18]
D={(r['judge'],r['run']):r for r in R};runs=sorted({r['run'] for r in R})
RULE={(f'run_{n}','a5'):0 for n in('02','04','07','08','10')}
RULE|={('run_02','f3_fig'):1,('run_02','f3_word'):1,('run_01','f3_fig'):0,('run_03','a6'):0,('run_09','f4_word'):0}
out=[];used=set()
for x in runs:
    a,b=D['A',x],D['B',x];row={'run':x}
    for c in P:
        if a[c]==b[c]: row[c]=int(a[c])
        else: row[c]=RULE[x,c];used.add((x,c))
    row['part_a']=sum(row[c] for c in P[:6]);row['part_b']=sum(row[c] for c in P[6:])
    row['total']=row['part_a']+row['part_b']
    row['usefulness']=(int(a['usefulness'])+int(b['usefulness']))/2
    row['false_alarms']=(int(a['false_alarms'])+int(b['false_alarms']))/2
    out.append(row)
assert used==set(RULE),used^set(RULE)
w=csv.DictWriter(open(H/'final_scores.csv','w',newline=''),out[0].keys());w.writeheader();w.writerows(out)
print(len(used),'disagreements settled')
