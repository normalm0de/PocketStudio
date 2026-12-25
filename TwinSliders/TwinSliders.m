#include "UI.h"
static char key;
static id (*views)(id,SEL);
static void (*layout)(id,SEL),(*appear)(id,SEL,int);
static BOOL (*cancel)(id,SEL,id);
// Draw the glyph directly on a Retina pixel grid, including its relief.
static id sunImage(void){
 UIGraphicsBeginImageContextWithOptions((Point){19,19},0,2);
 const float d=.70710678f;
 const Point dirs[]={{1,0},{d,d},{0,1},{-d,d},{-1,0},{-d,-d},{0,-1},{d,-d}};
 for(int pass=0;pass<3;pass++){
  float x=9.5f,y=pass==0?10.25f:pass==1?9.75f:9;
  id color=[C(UIColor) colorWithWhite:pass==2?.96f:0 alpha:pass==0?.38f:pass==1?.85f:1];
  [color setFill]; [color setStroke];
  [[C(UIBezierPath) bezierPathWithOvalInRect:R(x-3.75f,y-3.75f,7.5f,7.5f)] fill];
  id rays=[C(UIBezierPath) bezierPath];
  [rays setLineWidth:1.5f]; [rays setLineCapStyle:1];
  for(int i=0;i<8;i++){
   [rays moveToPoint:(Point){x+5.75f*dirs[i].x,y+5.75f*dirs[i].y}];
   [rays addLineToPoint:(Point){x+7.75f*dirs[i].x,y+7.75f*dirs[i].y}];
  }
  [rays stroke];
 }
 id result=UIGraphicsGetImageFromCurrentImageContext();
 UIGraphicsEndImageContext();
 return result;
}


@interface TSControls:NSObject {
@public id light,volume,sun,speaker;
}
@end
static void alignTracks(TSControls *t);
@implementation TSControls
- (void)settled:(id)page{
 if(objc_getAssociatedObject(page,&key)!=self)return;
 alignTracks(self);
 for(int i=0;i<2;i++){
  id slider=i?light:volume;
  id children=[slider subviews];
  for(unsigned j=0;j<[children count];j++){
   id child=[children objectAtIndex:j];
   if([child isHidden])continue;
   Rect f=[child frame]; float x=[slider frame].x+f.x;
   syslog(5,"TwinSliders: row %d child %d x2=%d..%d h2=%d",i,j,(int)roundf(x*2),(int)roundf((x+f.w)*2),(int)roundf(f.h*2));
  }
 }
}
@end
static id item(id host,id cls){
 id v=[[cls alloc]initWithFrame:R(0,0,120,30)];
 [host addSubview:v];[v release];return v;
}
static id glyph(id host,id name){
 id v=item(host,C(UIImageView));
 [v setImage:[C(UIImage) imageNamed:name]];
 [v setContentMode:1];[v setUserInteractionEnabled:0];return v;
}
static void syncLight(TSControls *t){
 if(t && ![t->light isTracking])[t->light setValue:[[C(UIScreen) mainScreen] brightness]];
}
static id pages(id bar,SEL s){
 id list=views(bar,s);
 for(unsigned i=0;i<[list count];i++){
  id v=[list objectAtIndex:i];
  if(![v isKindOfClass:C(SBAirPlayBarView)] || objc_getAssociatedObject(v,&key))continue;
  TSControls *t=[TSControls new];
  objc_setAssociatedObject(v,&key,t,1);
  t->light=item(v,C(SBAppSwitcherSlider));
  t->volume=[v volumeSlider];
  t->sun=item(v,C(UIImageView));
  [t->sun setImage:sunImage()];
  [t->sun setUserInteractionEnabled:0];
  id slider=t->volume;
  if([slider currentMinimumTrackImage])[t->light setMinimumTrackImage:[slider currentMinimumTrackImage] forState:0];
  if([slider currentMaximumTrackImage])[t->light setMaximumTrackImage:[slider currentMaximumTrackImage] forState:0];
  if([slider currentThumbImage])[t->light setThumbImage:[slider currentThumbImage] forState:0];
  t->speaker=glyph(v,@"SwitcherVolumeIcon");
  [t->light setAccessibilityLabel:@"Brightness"];
  [t->volume setAccessibilityLabel:@"Media volume"];
  [t->light setContinuous:1];
  [t->light addTarget:bar action:@selector(_brightnessSliderChanged:) forControlEvents:4096];
  [t->light addTarget:bar action:@selector(_brightnessSliderTouchEnded:) forControlEvents:448];
  syncLight(t);
  [v setNeedsLayout];
  [t release];
 }
 return list;
}

static void shown(id bar,SEL s,int index){
 appear(bar,s,index);
 id list=views(bar,@selector(views));
 for(unsigned i=0;i<[list count];i++){ TSControls *t=objc_getAssociatedObject([list objectAtIndex:i],&key); syncLight(t); alignTracks(t); [t performSelector:@selector(settled:) withObject:[list objectAtIndex:i] afterDelay:.55]; }
}
static BOOL canCancel(id bar,SEL s,id v){
 if([v isKindOfClass:C(SBAppSwitcherSlider)]||[v isKindOfClass:C(SBAppSwitcherVolumeSlider)])return 0;
 return cancel(bar,s,v);
}
// Convert the native slider track to page coordinates, including any insets.
static Rect rail(id slider){
 Rect b=[slider bounds], f=[slider frame], r=[slider trackRectForBounds:b];
 r.x+=f.x-b.x;
 return r;
}
static void alignTracks(TSControls *t){
 if(!t || !t->volume || !t->light)return;
 Rect a=rail(t->volume), b=rail(t->light), f=[t->light frame];
 if(a.w<60 || b.w<60)return;
 if(a.x!=b.x || a.w!=b.w){
  f.x+=a.x-b.x;
  f.w+=a.w-b.w;
  [t->light setFrame:f];
  b=rail(t->light);
 }
 syslog(5,"TwinSliders: track edges (2x pixels) volume %d..%d brightness %d..%d",
 (int)roundf(a.x*2),(int)roundf((a.x+a.w)*2),(int)roundf(b.x*2),(int)roundf((b.x+b.w)*2));
}
static void adjust(id v,SEL s){
 layout(v,s);
 TSControls *t=objc_getAssociatedObject(v,&key);
 if(!t || !t->volume)return;
 Rect r=[v bounds], track=[t->volume frame];
 if(r.h<70 || track.w<60)return;
 float upper=roundf(r.h*.26f), lower=r.h-upper;
 // Reserve a fixed icon column while preserving the stock AirPlay margin.
 [[v valueForKey:@"speakerIcon"] setHidden:1];
 float right=track.x+track.w;
 track.x=40;
 track.w=right-track.x;
 [t->volume setFrame:R(track.x,upper-track.h*.5f,track.w,track.h)];
 [t->light setFrame:R(track.x,lower-track.h*.5f,track.w,track.h)];
 alignTracks(t);
 [t->speaker setFrame:R(11.5f,upper-9.5f,17,19)];
 [t->sun setFrame:R(10.5f,lower-9.5f,19,19)];
 static int logged;
 if(!logged++){
 syslog(5,"TwinSliders: volume page %dx%d track x=%d width=%d rows=%d,%d",(int)r.w,(int)r.h,(int)track.x,(int)track.w,(int)upper,(int)lower);
 }
}
#define M(c,s) class_getInstanceMethod(C(c),@selector(s))
__attribute__((constructor)) static void install(void){
 void *a=M(SBNowPlayingBar,views),*b=M(SBAirPlayBarView,layoutSubviews),*d=M(SBNowPlayingBar,shouldScrollCancelInContentForView:),*e=M(SBNowPlayingBar,viewAtIndexDidAppear:);
 if(!a||!b||!M(SBAirPlayBarView,volumeSlider)||!d||!e||!C(SBAppSwitcherSlider)||!C(SBAppSwitcherVolumeSlider)||!M(SBNowPlayingBar,_brightnessSliderChanged:)||!M(SBNowPlayingBar,_brightnessSliderTouchEnded:))return;
 layout=method_setImplementation(b,adjust);

 cancel=method_setImplementation(d,canCancel);
 appear=method_setImplementation(e,shown);
 views=method_setImplementation(a,pages);
 syslog(5,"TwinSliders: ready");
}
