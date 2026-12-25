// 40-point artwork in a 44-point touch target. Separate inactive and active faces.
@interface NSObject (SwitcherArt)
- (void)setSelected:(BOOL)b;
- (void)setImage:(id)i forState:(unsigned)s;
- (void)setAdjustsImageWhenHighlighted:(BOOL)b;
- (void)addLineToPoint:(Point)p;
- (void)closePath;
- (void)addArcWithCenter:(Point)p radius:(float)r startAngle:(float)a endAngle:(float)b clockwise:(BOOL)c;
+ (id)bezierPathWithRoundedRect:(Rect)r cornerRadius:(float)c;
- (void)addClip;
@end
extern void UIRectFill(Rect);
static id gray(float v){return [C(UIColor)colorWithWhite:v alpha:1];}
static void tile(Rect rect,float radius,id color){
 [color setFill];[[C(UIBezierPath)bezierPathWithRoundedRect:rect cornerRadius:radius]fill];
}
static void line(id path,float x,float y,float a,float b){
 [path moveToPoint:(Point){x,y}];[path addLineToPoint:(Point){a,b}];
}
static id symbol(BOOL rotation,BOOL on){
 UIGraphicsBeginImageContextWithOptions((Point){40,41},0,2);
 tile(R(0,1,40,40),8,gray(.03));
 tile(R(.5,0,39,39.5),7.5,gray(.95));
 [[C(UIBezierPath)bezierPathWithRoundedRect:R(1,.5,38,38.5) cornerRadius:7]addClip];
 for(int i=0;i<78;i++){
  float t=i/77.f;
  [gray(t<.43f?.98f-.65f*t:.49f+.51f*t)setFill];UIRectFill(R(1,.5+i*.5,38,.5));
 }
 tile(R(2,1.5,36,36.5),6,gray(.035));
 [[C(UIBezierPath)bezierPathWithRoundedRect:R(2.5,2,35,35) cornerRadius:5.5]addClip];
 for(int i=0;i<70;i++){
  float t=i/70.f;
  [gray(t<.45f?.36f-.31f*t:.086f+.095f*t)setFill];UIRectFill(R(2.5,2+i*.5f,35,.5));
 }
 // Deep shadow, hairline highlight and satin face.
 for(int pass=0;pass<3;pass++){
  float d=pass==0?1:pass==1?-.5f:0;
  id ink=gray(pass==0?.025f:pass==1?.98f:.77f);
  if(on&&!rotation&&pass==2)ink=[C(UIColor)colorWithRed:1 green:.81f blue:.33f alpha:1];
  [ink setFill];[ink setStroke];
  id p=[C(UIBezierPath)bezierPath];[p setLineWidth:3.25f];
  if(rotation){
   [p addArcWithCenter:(Point){19.5,19.5+d} radius:11.25f startAngle:.67f endAngle:6.26f clockwise:1];[p stroke];
   id a=[C(UIBezierPath)bezierPath];[a moveToPoint:(Point){25.75f,18+d}];
   [a addLineToPoint:(Point){35.5f,18+d}];[a addLineToPoint:(Point){30.75f,23.5f+d}];[a closePath];[a fill];
   if(on){
    id bow=[C(UIBezierPath)bezierPath];[bow setLineWidth:2];
    [bow addArcWithCenter:(Point){19.5,18+d} radius:3 startAngle:3.14159 endAngle:6.28318 clockwise:1];
    [bow addLineToPoint:(Point){22.5,20+d}];line(bow,16.5,18+d,16.5,20+d);[bow stroke];
    tile(R(14.5,18.5+d,10,7),1.25,ink);
   }
  }else{
   if(on){
    [p setLineWidth:1.5];[p setLineCapStyle:1];
    line(p,20,6+d,20,8+d);line(p,13,7+d,14.5,9+d);line(p,27,7+d,25.5,9+d);[p stroke];
   }
   tile(R(11.5,11+d,17,2.5),1,ink);
   [p moveToPoint:(Point){12,15+d}];[p addLineToPoint:(Point){28,15+d}];
   [p addLineToPoint:(Point){24,20+d}];[p addLineToPoint:(Point){16,20+d}];[p closePath];[p fill];
   tile(R(16,19+d,8,12),1.5,ink);
  }
 }
 if(!rotation)tile(R(19,21,2,4),1,gray(.23));
 id image=UIGraphicsGetImageFromCurrentImageContext();UIGraphicsEndImageContext();return image;
}
