@interface NSObject (PocketMemory)
- (id)retain;
@end
// Retina, stretchable iOS 6-style faces with a dark keyline, highlight and pressed state.
@interface NSObject (PocketChrome)
- (void)setBackgroundImage:(id)i forState:(unsigned)s;
- (void)setSelected:(BOOL)x;
- (void)setShadowColor:(id)c;
- (void)setShadowOffset:(Point)p;
- (id)stretchableImageWithLeftCapWidth:(int)w topCapHeight:(int)h;
+ (id)bezierPathWithRoundedRect:(Rect)r cornerRadius:(float)n;
- (void)addClip;
- (void)setFill;
- (void)fill;
@end
extern void UIRectFill(Rect);
static id chromeColor(float r,float g,float b,float a){return [C(UIColor)colorWithRed:r green:g blue:b alpha:a];}
static id face(int mode){
 static id faces[3];
 if(faces[mode])return faces[mode];
 UIGraphicsBeginImageContextWithOptions((Point){19,34},0,2);
 [chromeColor(1,1,1,.30)setFill];
 [[C(UIBezierPath)bezierPathWithRoundedRect:R(0,1,19,33) cornerRadius:6]fill];
 [chromeColor(.025,.032,.044,1)setFill];
 [[C(UIBezierPath)bezierPathWithRoundedRect:R(0,0,19,33) cornerRadius:6]fill];
 [[C(UIBezierPath)bezierPathWithRoundedRect:R(1,1,17,31) cornerRadius:5]addClip];
 for(int i=0;i<62;i++){
  float y=i/61.f;
  float v=(y<.48f?.49f-.41f*y:.22f-.095f*y);
  if(mode==1)v=.075f+.12f*y;
  float blue=mode==2?1:0;
  if(!i)v+=.25f;
  [chromeColor(v-.055f*blue,v+.02f+.15f*blue,v+.05f+.44f*blue,1)setFill];
  UIRectFill(R(1,1+i*.5f,17,.5f));
 }
 id img=UIGraphicsGetImageFromCurrentImageContext();UIGraphicsEndImageContext();
 faces[mode]=[[img stretchableImageWithLeftCapWidth:9 topCapHeight:16]retain];
 return faces[mode];
}
static inline void chrome(id b){
 [b setBackgroundColor:chromeColor(0,0,0,0)];
 [b setBackgroundImage:face(0) forState:0];
 [b setBackgroundImage:face(1) forState:1];
 [b setBackgroundImage:face(2) forState:4];
 [b setTitleColor:chromeColor(1,1,1,1) forState:0];
 [[b titleLabel]setShadowColor:chromeColor(0,0,0,.85)];
 [[b titleLabel]setShadowOffset:(Point){0,-1}];
}
