#!/bin/sh
set -eu
# Same six-second Pocket Studio artwork, redrawn at Retina scale in the
# 268-point strip between the iOS 6 clock and slider. Extend the grid.
PYTHONPATH=../.lib python3 - <<'PY'
from PIL import Image, ImageDraw, ImageFont
from math import pi,sin
base=Image.new('RGB',(640,960),'#0b1a29')
d=ImageDraw.Draw(base)
for x in range(0,961,28):
 d.line((0,x,640,x),'#142b42')
 d.line((x,0,x,960),'#142b42')
d.text((320,288),'Pocket Studio',font=ImageFont.truetype('DejaVuSans-Bold.ttf',36),anchor='mm',fill='white')
for j,c in enumerate(['#eee','#ffd649','#39d6ec','#43de85','#df55b6','#fe5543','#497afa']):
 d.rectangle((166+j*44,704,209+j*44,730),c)
for r in range(140,0,-14):
 d.ellipse((320-r,500-r,320+r,500+r),fill='#143652' if r%28==0 else '#23608a')
base.save('base.png')
# Center the chart in the space below Studio's 71-point status card.
portrait=base.copy()
portrait.paste(base.crop((0,0,640,56)),(0,0))
portrait.paste(base.crop((0,0,640,904)),(0,56))
portrait.save('shade.png')
wide=Image.new('RGB',(960,640),'#0b1a29')
d=ImageDraw.Draw(wide)
for x in range(0,961,20):
 d.line((0,x,960,x),'#142b42')
 d.line((x,0,x,640),'#142b42')
wide.paste(base.crop((0,240,640,760)).resize((448,364),Image.Resampling.LANCZOS),(256,218))
wide.save('wide.png')
for i in range(90):
 f=base.crop((220,400,420,600)).resize((400,400),Image.Resampling.NEAREST)
 r=round(110+77*sin(i*pi/45))
 ImageDraw.Draw(f).ellipse((200-r,200-r,200+r,200+r),fill='#081120',outline='#6cdfff',width=5)
 f.resize((200,200),Image.Resampling.LANCZOS).quantize(32).save('f%d.png'%i)
PY
