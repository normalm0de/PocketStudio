import pathlib, sys, tempfile
sys.path.insert(0,str(pathlib.Path(__file__).resolve().parents[1]))
from sequence import selected,combine,Image
with tempfile.TemporaryDirectory() as tmp:
    inputs=[]
    for n in (0,100,200):
        p=pathlib.Path(tmp)/f'{n}.png'
        Image.new('RGB',(16,16),(n,n,n)).save(p)
        inputs.append(p)
    for mode,expected in [('average',100),('trails',200),('tiff',100)]:
        path=pathlib.Path(tmp)/f'{mode}.tiff'
        combine(inputs if mode!='tiff' else inputs[1:2],mode).save(path,compression='raw')
        with Image.open(path) as t:
            assert t.getpixel((0,0))==(expected,)*3 and t.tag_v2[259]==1
assert selected('100APPLE/IMG_0330.JPG').endswith('/IMG_0330.JPG')
try:selected('../other.jpg')
except ValueError:pass
else:raise AssertionError
print('Stack, TIFF and path checks passed')
