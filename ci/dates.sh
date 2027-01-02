# cal of this branch and of master with the same dates
cp build/cal new
cp ci/cal.c misc-utils/cal.c; cp ci/timeutils.c lib/timeutils.c; cp ci/timeutils.h include/timeutils.h
ninja -C build cal > make.log 2>&1 || tail -20 make.log
cp build/cal old
uname -a; export TERM=linux
t() { echo "TZ=$1 cal $2 | master: $(TZ=$1 ./old "$2" 2>&1 | head -1 | xargs) | branch: $(TZ=$1 ./new "$2" 2>&1 | head -1 | xargs)"; }
t Asia/Kathmandu 1986-01-01
t Asia/Kathmandu "1986-01-01 00:00"
t Asia/Baghdad 1918-01-01
t Asia/Kathmandu 86-01-01
for v in old new; do echo "$v: $(TZ=UTC ./$v --color=always 1700-02-29 2>&1 | cat -v | tail -3)"; done
echo "plain: $(./new | head -1)"
for d in 1965-05-05 1969-12-31 1900-01-01 1899-12-31 1850-05-05 "1850-05-05 12:00" @-3786825600 @-8500000000 2020-05-00 65-05-00 1700-02-29 1700-12-25 1752-09-14 0044-03-15 0001-01-01 2026-12-27 2100-02-28 9999-12-31 65-05-05 2026-02-31 0000-05-05 "60 years ago" "60.75 years ago" "1.6 years ago" "1.600000 years ago" @-1 @-2147483649 @10000000000000 today May; do t UTC "$d"; done
python3 - <<'P'
import subprocess,random,datetime
from concurrent.futures import ThreadPoolExecutor as T
def run(p,a,z): r=subprocess.run(['./'+p,'--color=always',*a],capture_output=True,env={'TZ':z,'TERM':'linux'}); return r.returncode,r.stdout
L=[(l.split()[0],l.split()[1]) for l in open('ci/skipped.txt')]; R=random.Random(1); Z=sorted({z for z,_ in L})
def date():
    while 1:
        try: return datetime.date(R.randint(1,9999),R.randint(1,12),R.randint(1,31)).isoformat()
        except ValueError: pass
for name,jobs in ('days without a midnight',L),('random dates, year 1 to 9999',[(R.choice(Z),date()) for _ in range(3000)]):
    for p in 'old','new':
        def one(j): y,m,d=j[1].split('-'); return run(p,[j[1]],j[0])==run('new',[str(int(d)),str(int(m)),str(int(y))],j[0])
        with T(6) as t: r=list(t.map(one,jobs))
        print(name,{'old':'master','new':'branch'}[p],len(r),'dates, not like cal DAY MONTH YEAR:',r.count(False),[j for j,x in zip(jobs,r) if not x][:3])
P
