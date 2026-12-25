"""Combine stationary sequences in WSL. Input order is chronological."""
import sys, pathlib, argparse
sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent/'.lib'))
from PIL import Image,ImageOps,ImageChops,ImageMath
def combine(inputs,mode):
    total=None
    for i,path in enumerate(inputs):
        with Image.open(path) as src:
            frame=ImageOps.exif_transpose(src).convert('RGB')
        if total is None:
            total=frame if mode=='trails' else [c.convert('F') for c in frame.split()]
        elif mode=='trails':
            total=ImageChops.lighter(total,frame)
        else:
            for n,c in enumerate(frame.split()):
                total[n]=ImageMath.lambda_eval(lambda args:args["a"]+args["b"],a=total[n],b=c.convert("F"))
    return total if mode=='trails' else Image.merge('RGB',[c.point(lambda x:x/len(inputs)+.5).convert("L") for c in total])
if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('mode',choices=['average','trails','tiff'])
    p.add_argument('dest',type=pathlib.Path)
    p.add_argument('photos',nargs='+')
    a=p.parse_args()
    if (a.mode=='tiff')!=(len(a.photos)==1):p.error('one input for tiff, multiple for average or trails')
    result=combine(a.photos,a.mode)
    with a.dest.open('xb') as out:result.save(out,format='TIFF',compression='raw')
