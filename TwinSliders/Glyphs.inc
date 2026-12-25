// Native switcher bezel and grille, drawn at the original Retina scale.
@interface NSObject (SwitcherArt)
- (void)setSelected:(BOOL)b;
- (void)setImage:(id)i forState:(unsigned)s;
- (void)setAdjustsImageWhenHighlighted:(BOOL)b;
- (void)addLineToPoint:(Point)p;
- (void)closePath;
+ (id)bezierPathWithRoundedRect:(Rect)r cornerRadius:(float)c;
- (void)addClip;
- (void)drawInRect:(Rect)r;
+ (id)imageWithContentsOfFile:(id)p;
@end
extern void UIRectFill(Rect);
static id gray(float v){return [C(UIColor)colorWithWhite:v alpha:1];}
static void tile(Rect rect,float radius,id color){
 [color setFill];[[C(UIBezierPath)bezierPathWithRoundedRect:rect cornerRadius:radius]fill];
}
static id grille(void){
 id face=[C(UIImage)imageWithContentsOfFile:@"/System/Library/CoreServices/SpringBoard.app/RotationUnlockButton@2x~iphone.png"];
 if(!face)return 0;
 // Repeat one four-point column of unobstructed mesh across the arrow.
 UIGraphicsBeginImageContextWithOptions((Point){4,43},0,2);
 [face drawInRect:R(-6,-8,59,60)];
 id strip=UIGraphicsGetImageFromCurrentImageContext();UIGraphicsEndImageContext();
 UIGraphicsBeginImageContextWithOptions((Point){59,60},0,2);
 [face drawInRect:R(0,0,59,60)];
 [[C(UIBezierPath)bezierPathWithRoundedRect:R(9,8,44,43) cornerRadius:6]addClip];
 for(int x=6;x<53;x+=4)[strip drawInRect:R(x,8,4,43)];
 id result=UIGraphicsGetImageFromCurrentImageContext();UIGraphicsEndImageContext();return result;
}
static id torchPath(float d){
 id p=[C(UIBezierPath)bezierPath];
 [p moveToPoint:(Point){16.5,18+d}];[p addLineToPoint:(Point){42.5,18+d}];
 [p addLineToPoint:(Point){42.5,22+d}];[p addLineToPoint:(Point){35.5,29+d}];
 [p addLineToPoint:(Point){35.5,46+d}];[p addLineToPoint:(Point){34,47.5+d}];
 [p addLineToPoint:(Point){25,47.5+d}];[p addLineToPoint:(Point){23.5,46+d}];
 [p addLineToPoint:(Point){23.5,29+d}];[p addLineToPoint:(Point){16.5,22+d}];
 [p closePath];return p;
}
static id lampArt(BOOL lit){
 UIGraphicsBeginImageContextWithOptions((Point){59,60},0,2);
 id face=grille();
 if(face)[face drawInRect:R(0,0,59,60)];
 else tile(R(1,1,57,57),10,gray(.2));
 for(int pass=0;pass<3;pass++){
  float d=pass==0?1.5:pass==1?-.5:0;
  id ink=gray(pass==0?.04:pass==1?1:.72);
  [ink setFill];[torchPath(d)fill];
  tile(R(16,12+d,27,4),1,ink);
 }
 if(lit){
  id rays=[C(UIBezierPath)bezierPath];[rays setLineWidth:2];[rays setLineCapStyle:1];
  for(int i=-1;i<=1;i++){
   [rays moveToPoint:(Point){29.5+8*i,9.5}];[rays addLineToPoint:(Point){29.5+10*i,6.5}];
  }
  [[C(UIColor)colorWithRed:1 green:.84 blue:.33 alpha:1]setStroke];[rays stroke];
  tile(R(16,12,27,4),1,[C(UIColor)colorWithRed:1 green:.78 blue:.26 alpha:1]);
 }
 [torchPath(0)addClip];
 for(int i=0;i<60;i++){
  [gray(.94f-.009f*i)setFill];UIRectFill(R(16,18+i*.5f,27,.5));
 }
 tile(R(27.5,31,4,8),2,gray(.8));tile(R(27.5,30.5,4,8),2,gray(.18));
 tile(R(28,lit?31:34,3,4),1.5,lit?[C(UIColor)colorWithRed:1 green:.8 blue:.25 alpha:1]:gray(.6));
 id image=UIGraphicsGetImageFromCurrentImageContext();UIGraphicsEndImageContext();return image;
}
