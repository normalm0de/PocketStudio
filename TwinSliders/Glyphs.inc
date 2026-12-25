#include "../Chrome.h"
@interface NSObject (SwitcherArt)
- (void)setImage:(id)i forState:(unsigned)s;
- (void)addLineToPoint:(Point)p;
- (void)closePath;
- (void)addArcWithCenter:(Point)p radius:(float)r startAngle:(float)a endAngle:(float)b clockwise:(BOOL)c;
@end
static void line(id path,float x,float y,float a,float b){
 [path moveToPoint:(Point){x,y}];[path addLineToPoint:(Point){a,b}];
}
static id symbol(BOOL rotation){
 UIGraphicsBeginImageContextWithOptions((Point){25,25},0,2);
 for(int pass=0;pass<2;pass++){
 float d=pass?0:1;
 id ink=pass?chromeColor(.97,.98,1,1):chromeColor(0,0,0,.83);
 [ink setFill];[ink setStroke];
 id p=[C(UIBezierPath)bezierPath];[p setLineWidth:2];[p setLineCapStyle:1];
 if(rotation){
  [p addArcWithCenter:(Point){12.5,12+d} radius:9 startAngle:-.6 endAngle:4.55 clockwise:1];[p stroke];
  id arrow=[C(UIBezierPath)bezierPath];[arrow moveToPoint:(Point){10,d}];
  [arrow addLineToPoint:(Point){16,3+d}];[arrow addLineToPoint:(Point){10,6+d}];[arrow closePath];[arrow fill];
  [[C(UIBezierPath)bezierPathWithRoundedRect:R(8.5,11+d,8,6.5) cornerRadius:1]fill];
  id bow=[C(UIBezierPath)bezierPath];[bow setLineWidth:1.5];
  [bow addArcWithCenter:(Point){12.5,10+d} radius:2.5 startAngle:3.14159 endAngle:6.28318 clockwise:1];
  [bow addLineToPoint:(Point){15,12+d}];line(bow,10,10+d,10,12+d);[bow stroke];
 }else{
  line(p,12.5,1+d,12.5,3+d);line(p,6,2+d,7.5,4+d);line(p,19,2+d,17.5,4+d);[p stroke];
  UIRectFill(R(6.5,6+d,12,2));id cone=[C(UIBezierPath)bezierPath];
  [cone moveToPoint:(Point){6.5,9+d}];[cone addLineToPoint:(Point){18.5,9+d}];
  [cone addLineToPoint:(Point){15.5,13+d}];[cone addLineToPoint:(Point){9.5,13+d}];[cone closePath];[cone fill];
  [[C(UIBezierPath)bezierPathWithRoundedRect:R(9.5,12+d,6,10) cornerRadius:1.5]fill];
 }
 }
 id image=UIGraphicsGetImageFromCurrentImageContext();UIGraphicsEndImageContext();return image;
}
