"""USB health report. Keep live measurements outside Git."""
import argparse, pathlib, subprocess, plistlib, time, json
base=pathlib.Path(__file__).resolve().parent
def cmd(*a):return subprocess.check_output(a,timeout=24)
def phone(q):return cmd(base/'usb',q).decode().strip()
def battery():
    b=plistlib.loads(cmd('idevicediagnostics','ioregentry','AppleD1881PMUPowerSource'))['IORegistry']
    return dict(utc=time.time(),mAh=b['CurrentCapacity'],max_mAh=b['MaxCapacity'],design_mAh=b['DesignCapacity'],cycles=b['CycleCount'],C=b['Temperature']/100,mV=b['Voltage'],USB=b['ExternalConnected'],charging=b['IsCharging'])
def main():
    p=argparse.ArgumentParser()
    p.add_argument('--samples',type=int,default=1)
    p.add_argument('--seconds',type=int,default=60)
    p.add_argument('--compare',type=pathlib.Path,help='Earlier JSON battery sample, taken immediately before disconnecting')
    a=p.parse_args()
    for i in range(a.samples):
        if i:time.sleep(max(5,a.seconds))
        b=battery()
        print(json.dumps(b),flush=True)
        if a.compare:
            old=json.loads(a.compare.read_text().splitlines()[0])
            hours=(b['utc']-old['utc'])/3600
            if hours>=.25:print('Net capacity loss %.1f mAh/h. Valid only if unplugged and idle between readings.'%((old['mAh']-b['mAh'])/hours))
    print(phone("sysctl hw.model hw.memsize kern.osversion; df -h /var/mobile; dpkg-query -W 'local.alex.*'"))
    jobs=phone('launchctl list').splitlines()
    active=[j for j in jobs if j.split()[0].isdigit()]
    print(len(active),'active launch jobs')
    print('\n'.join(j for j in jobs if any(x in j.lower() for x in ['search','power','camera','springboard','crash','syslog'])))
    print('Camera or SpringBoard crash reports')
    print(phone("ls /var/mobile/Library/Logs/CrashReporter |grep -Ei 'camera|springboard' || true") or 'None found')
if __name__=='__main__':main()
