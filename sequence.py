"""Read a selected group of originals from DCIM over USB and stack it in WSL."""
from stack import combine, Image
from health import phone, base
import pathlib, argparse, re, subprocess, tempfile
def selected(name):
    if not re.fullmatch(r'[0-9]{3}APPLE/IMG_[0-9]{4}\.JPG',name):
        raise ValueError('Use a camera path such as 100APPLE/IMG_0330.JPG')
    return '/var/mobile/Media/DCIM/'+name
def fetch(name,work):
    path=selected(name)
    size=int(phone("ls -ln "+path).split()[4])
    target=work/name.replace('/','_')
    if size>50000000 or size<100:raise ValueError('Unexpected JPEG size')
    with target.open('xb') as out:
        subprocess.run([base/'usb','cat '+path],stdout=out,check=True,timeout=120)
    if target.stat().st_size!=size:raise IOError('Incomplete USB read')
    with Image.open(target) as im:
        if im.format!='JPEG':raise ValueError(name)
        im.load()
    return target
if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('mode',choices=['average','trails','tiff'])
    p.add_argument('dest',type=pathlib.Path)
    p.add_argument('frames',nargs='+')
    a=p.parse_args()
    if a.dest.exists():p.error('Choose a new output path')
    if (a.mode=='tiff')!=(len(a.frames)==1):p.error('Use one photo for TIFF or multiple for a stack')
    for f in a.frames:selected(f)
    with tempfile.TemporaryDirectory() as tmp:
        files=[fetch(f,pathlib.Path(tmp)) for f in a.frames]
        if len({Image.open(f).size for f in files})!=1:raise ValueError('Frame dimensions differ')
        result=combine(files,a.mode)
        with a.dest.open('xb') as out:result.save(out,format='TIFF',compression='raw')
