"""Print exposure fields from the three most recent Camera JPEG headers over SSH."""
import struct, subprocess, re, os
def run(cmd):
    return subprocess.check_output(['ssh','-F','/dev/null','-o','BatchMode=yes','-S',os.path.expanduser('~/iphone-ssh.sock'),'-p','2222','root@127.0.0.1',cmd],timeout=6)
def report(jpeg):
    t=jpeg[jpeg.index(b'Exif\0\0')+6:]
    order={b'MM':'>',b'II':'<'}[t[:2]]
    def unpack(fmt,i):return struct.unpack_from(order+fmt,t,i)
    def directory(i):
        result={}
        for k in range(unpack('H',i)[0]):
            p=i+2+k*12
            tag,typ,n=unpack('HHI',p)
            if n!=1:continue
            if typ==3:result[tag]=unpack('H',p+8)[0]
            if typ==4:result[tag]=unpack('I',p+8)[0]
            if typ==5:result[tag]=unpack('II',unpack('I',p+8)[0])
        return result
    ex=directory(directory(unpack('I',4)[0])[0x8769])
    a,b=ex[0x829a]
    print(f'{a}/{b} s, ISO {ex.get(0x8827)}, flash fired {bool(ex.get(0x9209,0)&1)}, exposure mode {ex.get(0xa402)}')
for f in reversed(run('ls -t /var/mobile/Media/DCIM/100APPLE/*.JPG').decode().splitlines()[:3]):
    if re.fullmatch(r'/var/mobile/Media/DCIM/100APPLE/IMG_\d+\.JPG',f):
        print(f.split('/')[-1],end=' ')
        try:report(run('dd if='+f+' bs=4096 count=1 2>/dev/null'))
        except (KeyError,ValueError,struct.error):print('exposure metadata unavailable')
