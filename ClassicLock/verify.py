"""Verify ABI assumptions against llvm-objdump --macho --objc-meta-data output."""
import re,sys,pathlib,plistlib
source=pathlib.Path('ClassicLock.c').read_text()
meta=pathlib.Path(sys.argv[1]).read_text()
classes=dict(app='SpringBoard',ctrl='SBAwayController',v='SBAwayView',b='SBAwayLockBar')
methods=re.findall(r'method\((\w+),"([^"]+)","([^"]+)"\)',source)
assert len(methods)==16
for short,name,sig in methods:
    body=re.split(r'name 0x\w+ '+classes[short]+r'\n',meta,maxsplit=1)[1].split('Meta Class')[0]
    assert re.search(r'name 0x\w+ '+re.escape(name)+r'\s+types 0x\w+ '+re.escape(sig)+r'\s',body),name
print(len(methods),'SpringBoard signatures match')
assert plistlib.loads(pathlib.Path('ClassicLock.plist').read_bytes())=={'Filter':{'Bundles':['com.apple.springboard']}}
