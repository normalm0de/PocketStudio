"""Compare task counters. Context switches are not equivalent to idle wakeups."""
from health import *
import gzip, secrets, tarfile, io, re
def snapshot(seconds):
    stage='/var/tmp/ps-'+secrets.token_hex(6)
    jobs={int(fields[0]):fields[2] for row in phone('launchctl list').splitlines() if len(fields:=row.split())==3 and fields[0].isdigit()}
    pids=' '.join(map(str,jobs))
    binary=(base/'Monitor/report').read_bytes()
    subprocess.run([base/'usb',f'mkdir -m700 {stage} && cd {stage} && gzip -dc >report && chmod 700 report'],input=gzip.compress(binary),check=True,timeout=15)
    try:
        def sample():
            return {int(s[0]):list(map(int,s[1:])) for row in phone(stage+'/report '+pids).splitlines() if len(s:=row.split())==5}
        a=sample();time.sleep(seconds);b=sample()
        print('switches   CPU ticks    RSS MiB   threads   launch label')
        for pid in sorted(a.keys()&b.keys(),key=lambda p:b[p][2]-a[p][2],reverse=True):
            rss,cpu,sw,threads=b[pid]
            print(f'{sw-a[pid][2]:8} {cpu-a[pid][1]:11} {rss/1048576:10.2f} {threads:8}   {jobs[pid]}')
    finally:phone('rm '+stage+'/report && rmdir '+stage)
if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--seconds',type=int,default=30)
    snapshot(max(1,p.parse_args().seconds))
    print('On-disk tweak sizes in bytes, not heap usage')
    print(phone('ls -l /Library/MobileSubstrate/DynamicLibraries/*.dylib'))
