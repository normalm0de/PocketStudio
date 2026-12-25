from PIL import Image, ImageDraw, ImageFilter, ImageChops, ImageFont
from math import sin,pi
import subprocess
N=456
def gradient(stops):
 im=Image.new('RGBA',(1,N))
 for (a,c),(b,d) in zip(stops,stops[1:]):
  for y in range(a,b):
   im.putpixel((0,y),tuple(round(x+(z-x)*(y-a)/(b-a)) for x,z in zip(c,d)))
 return im.resize((N,N))
def shape(inset):
 m=Image.new('L',(N,N))
 ImageDraw.Draw(m).rounded_rectangle((inset,inset,455-inset,455-inset),82-inset,255)
 return m
for field in (False,True):
 im=gradient([(0,(255,255,255)),(60,(172,181,190)),(208,(78,86,95)),(300,(244,247,255)),(449,(136,142,151)),(456,(40,43,49))])
 im.paste('#0c1420',mask=shape(14))
 face=gradient([(0,(5,19,26)),(260,(4,61,51)),(456,(5,23,27))] if field else [(0,(2,26,89)),(235,(14,100,202)),(456,(61,204,255))])
 d=ImageDraw.Draw(face)
 if field:
  for x in range(28,N,40):
   d.line((x,0,x,N),'#237160',2)
   d.line((0,x,N,x),'#237160',2)
  pts=[(0,249),(85,249),(113,226),(144,249),(173,249),(204,105),(244,351),(273,198),(299,249),(345,249),(368,232),(392,249),(456,249)]
  glow=Image.new('RGBA',im.size)
  ImageDraw.Draw(glow).line(pts,'#00ff73',28,joint='curve')
  face.alpha_composite(glow.filter(ImageFilter.GaussianBlur(17)))
  d.line(pts,'#50ff95',16,joint='curve')
  d.line(pts,'#e6ffdf',7,joint='curve')
 else:
  for x in [30,357]:
   d.rectangle((x,0,x+69,456),'#092653')
   for y in range(50,420,58):d.rounded_rectangle((x+15,y,x+54,y+21),5,'#95dcff')
  for y,c in [(10,'#023e88'),(4,'#bbd6e9'),(0,'white')]:
   d.polygon([(164,109+y),(348,227+y),(164,345+y)],c)
 gloss=gradient([(0,(255,255,255,160)),(280,(255,255,255,24)),(456,(255,255,255,0))])
 mask=Image.new('L',im.size)
 ImageDraw.Draw(mask).ellipse((-225,-380,680,223),255)
 gloss.putalpha(ImageChops.multiply(mask,gloss.getchannel('A')))
 face.alpha_composite(gloss)
 im.paste(face,mask=shape(21))
 im.putalpha(shape(0))
 im.resize((114,114),Image.Resampling.LANCZOS).save(('Field' if field else 'Demo')+'@2x.png')
# Silent looping focus chart, no personal media.
p=subprocess.Popen(['ffmpeg','-loglevel','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s','320x480','-r','15','-i','-','-c:v','libx264','-profile:v','baseline','-pix_fmt','yuv420p','-crf','21','-movflags','+faststart','Demo.mov'],stdin=subprocess.PIPE)
font=ImageFont.truetype('DejaVuSans-Bold.ttf',25)
for i in range(90):
 frame=Image.new('RGB',(320,480),'#0b1a29')
 d=ImageDraw.Draw(frame)
 for x in range(0,481,20):
  d.line((0,x,320,x),'#142b42')
  d.line((x,0,x,480),'#142b42')
 d.text((160,85),'Pocket Studio',font=font,anchor='mm')
 for r in range(102,0,-10):
  d.ellipse((160-r,240-r,160+r,240+r),fill='#143652' if r%20==2 else '#23608a')
 r=round(40+28*sin(i*pi/45))
 d.ellipse((160-r,240-r,160+r,240+r),fill='#081120',outline='#6cdfff',width=2)
 for j,c in enumerate(['#eee','#ffd649','#39d6ec','#43de85','#df55b6','#fe5543','#497afa']):
  d.rectangle((48+j*32,390,79+j*32,408),c)
 p.stdin.write(frame.tobytes())
assert p.stdin.close() is None
if p.wait():raise SystemExit(1)
