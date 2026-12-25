#include "UI.h"
#include "../Options.h"
#include "tools.inc"
#include "Glyphs.inc"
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
@public id light,volume,sun,speaker,lamp,rotate; BOOL lit;
}
@end
static void alignTracks(TSControls *t);
@implementation TSControls
- (void)settled:(id)page{alignTracks(self);}
- (void)dealloc{[lamp release];[super dealloc];}
- (void)turnOff:(id)sender{
 [C(NSObject)cancelPreviousPerformRequestsWithTarget:self selector:@selector(turnOff:) object:0];
 @try{
 if(lit && setTorch(0))lit=0;
 [lamp setSelected:lit];
 }@catch(id e){[lamp setSelected:lit];}
}
- (void)tap:(id)sender{
 @try{
 if(sender==rotate){
 id m=[C(SBOrientationLockManager) sharedInstance];
 if([m isLocked])[m unlock];else [m lock];
 [rotate setSelected:[m isLocked]];return;
 }
 if(lit){[self turnOff:0];return;}
 lit=setTorch(1);
 [lamp setSelected:lit];
 if(lit)[self performSelector:@selector(turnOff:) withObject:0 afterDelay:60];
 }@catch(id e){syslog(4,"TwinSliders: control unavailable");}
}
- (id)tool:(id)v title:(id)name{
 id button=[C(UIButton)buttonWithType:0];
 BOOL rotation=lamp!=0;
 [button setImage:symbol(rotation,0) forState:0];[button setImage:symbol(rotation,1) forState:4];[button setAdjustsImageWhenHighlighted:1];
 [button setAccessibilityLabel:rotation?@"Orientation lock":@"Flashlight"];
 if(rotation)[button setSelected:[[C(SBOrientationLockManager)sharedInstance]isLocked]];
 [button addTarget:self action:@selector(tap:) forControlEvents:64];
 [v addSubview:button];return button;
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
  if(enabled(@"Switcher tools",1)){t->lamp=[[t tool:v title:@"LED"]retain];t->rotate=[t tool:v title:@"Rotate"];}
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
 for(unsigned i=0;i<[list count];i++){ TSControls *t=objc_getAssociatedObject([list objectAtIndex:i],&key); syncLight(t); alignTracks(t); if(t&&t->rotate)[t->rotate setSelected:[[C(SBOrientationLockManager)sharedInstance]isLocked]]; [t performSelector:@selector(settled:) withObject:[list objectAtIndex:i] afterDelay:.55]; }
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
 if(t->lamp){
  [t->lamp setFrame:R(right-44,upper-22,44,44)];
  [t->rotate setFrame:R(right-44,lower-22,44,44)];
  right-=51;
 }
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
 if(!enabled(@"TwinSliders",1))return;
 void *a=M(SBNowPlayingBar,views),*b=M(SBAirPlayBarView,layoutSubviews),*d=M(SBNowPlayingBar,shouldScrollCancelInContentForView:),*e=M(SBNowPlayingBar,viewAtIndexDidAppear:);
 if(!a||!b||!M(SBAirPlayBarView,volumeSlider)||!d||!e||!C(SBAppSwitcherSlider)||!C(SBAppSwitcherVolumeSlider)||!M(SBNowPlayingBar,_brightnessSliderChanged:)||!M(SBNowPlayingBar,_brightnessSliderTouchEnded:))return;
 layout=method_setImplementation(b,adjust);

 cancel=method_setImplementation(d,canCancel);
 appear=method_setImplementation(e,shown);
 views=method_setImplementation(a,pages);
 syslog(5,"TwinSliders: ready");
}
