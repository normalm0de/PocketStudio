#include "../FineCamera/Legacy.h"
@interface NSObject (Loop)
- (BOOL)dimmed;
- (id)awayView;
- (void)setSpeed:(float)value;
- (void)setTimeOffset:(double)t;
- (double)convertTime:(double)t fromLayer:(id)source;
- (unsigned)count;
- (id)objectAtIndex:(unsigned)i;
- (BOOL)isKindOfClass:(id)cls;
- (void)insertSubview:(id)v aboveSubview:(id)sibling;
- (BOOL)isEqualToString:(id)path;
- (void)clearChargingViewTimer;
- (void)_chargingViewTimerFired;
- (id)chargingView;
- (void)insertSubview:(id)v atIndex:(int)i;
- (void)setUserInteractionEnabled:(BOOL)b;
- (void)setImage:(id)i;
- (void)setAnimationImages:(id)a;
- (void)setAnimationDuration:(double)t;
- (void)startAnimating;
- (void)removeFromSuperview;
+ (id)imageWithContentsOfFile:(id)path;
+ (id)array;
- (void)addObject:(id)o;
@end
static void (*moved)(id,SEL),(*dim)(id,SEL,BOOL);
static char key,leaving;
extern double CACurrentMediaTime(void);
static void (*deactivate)(id,SEL);
// Stop the local Core Animation clock before moving the view. This holds
// the displayed frame, unlike stopAnimating, which restores the poster.
static void freeze(id view){
 id base=objc_getAssociatedObject(view,&key);
 if(base&&!objc_getAssociatedObject(view,&leaving)){
  id layer=[base layer];
  double now=[layer convertTime:CACurrentMediaTime() fromLayer:0];
  [layer setSpeed:0];
  [layer setTimeOffset:now];
  objc_setAssociatedObject(view,&leaving,base,1);
  id views=[view subviews];
  for(unsigned i=0;i<[views count];i++){
   id wallpaper=[views objectAtIndex:i];
   if([wallpaper isKindOfClass:C(SBWallpaperView)]){
    [wallpaper addSubview:base];
    syslog(5,"StudioLoop: frozen frame handed to lock wallpaper");
    break;
   }
  }
 }
}
static void opening(id controller,SEL cmd){
 freeze([controller awayView]);
 deactivate(controller,cmd);
}
static void (*finish)(id,SEL,BOOL,int,BOOL);
static void finished(id controller,SEL cmd,BOOL sound,int source,BOOL automatic){
 freeze([controller awayView]);
 finish(controller,cmd,sound,source,automatic);
}
static void (*reset)(id,SEL);
static void resetting(id view,SEL cmd){
 freeze(view);
 reset(view,cmd);
}
static void position(id view,id base){
 id views=[view subviews];
 for(unsigned i=0;i<[views count];i++){
  id layer=[views objectAtIndex:i];
  if([layer isKindOfClass:C(SBWallpaperView)]){
   [view insertSubview:base aboveSubview:layer];
   return;
  }
 }
}
static id loopFrames(void){
 id frames=[C(NSMutableArray) array];
 for(int i=0;i<90;i++){
  id img=[C(UIImage) imageWithContentsOfFile:[C(NSString) stringWithFormat:@"/Library/PocketStudioLoop/f%d.png",i]];
  if(!img)return 0;
  [frames addObject:img];
 }
 return frames;
}
#include "Notification.inc"
static void update(id self,BOOL asleep){
 id old=objc_getAssociatedObject(self,&key);
 if(asleep||![self window]){
  objc_setAssociatedObject(self,&leaving,0,1);
  [old removeFromSuperview];
  objc_setAssociatedObject(self,&key,0,1);
  return;
 }
 if(objc_getAssociatedObject(self,&leaving))return;
 if(old){position(self,old);return;}
 Rect b=[self bounds];
 b=R(b.x,b.y+(b.h-480)/2,320,480);
 id frame=[C(UIImage) imageWithContentsOfFile:@"/Library/PocketStudioLoop/base.png"];
 if(!frame)return;
 id frames=loopFrames();
 if(!frames)return;
 id base=[[[C(UIImageView) alloc] initWithFrame:b] autorelease];
 [base setUserInteractionEnabled:0];
 [base setImage:frame];
 id center=[[[C(UIImageView) alloc] initWithFrame:R(110,200,100,100)] autorelease];
 [center setAnimationImages:frames];
 [center setAnimationDuration:6.0];
 [base addSubview:center];
 [self insertSubview:base atIndex:0];
 objc_setAssociatedObject(self,&key,base,1);
 position(self,base);
 [center startAnimating];
}
// SpringBoard alone checks this sentinel for retail playback.
// DemoApp runs in its own process and can still open the real movie.
static BOOL (*exists)(id,SEL,id);
static BOOL visibleFile(id self,SEL cmd,id path){
 if([path isEqualToString:@"/var/mobile/Demo.mov"] ||
    [path isEqualToString:@"/private/var/mobile/Demo.mov"]){
  syslog(5,"StudioLoop: suppressed retail movie check");
  return 0;
 }
 return exists(self,cmd,path);
}
static void (*show)(id,SEL);
static void cancelFade(id view){
 [C(NSObject) cancelPreviousPerformRequestsWithTarget:view selector:@selector(_chargingViewTimerFired) object:0];
}
static void scheduleFade(id view){
 cancelFade(view);
 if([view window]&&![view dimmed]&&[view chargingView]){
  [view clearChargingViewTimer];
  [view performSelector:@selector(_chargingViewTimerFired) withObject:0 afterDelay:2.0];
  syslog(5,"StudioLoop: scheduled battery fade");
 }
}
static void charging(id self,SEL cmd){
 show(self,cmd);
 scheduleFade(self);
}
static void (*fade)(id,SEL);
static void faded(id self,SEL cmd){
 fade(self,cmd);
 update(self,[self dimmed]);
}
static void windowChanged(id self,SEL cmd){
 moved(self,cmd);
 update(self,[self dimmed]);
 if(show)scheduleFade(self);
}
static void dimChanged(id self,SEL cmd,BOOL value){
 dim(self,cmd,value);
 update(self,value);
 if(show)scheduleFade(self);
}
__attribute__((constructor)) static void setup(void){
 installShade();
 void *file=class_getInstanceMethod(C(NSFileManager),@selector(fileExistsAtPath:));
 if(file&&!strcmp(method_getTypeEncoding(file),"c12@0:4@8"))
  exists=method_setImplementation(file,visibleFile);
 id ctrl=C(SBAwayController);
 void *start=class_getInstanceMethod(ctrl,@selector(animateDeactivation));
 if(start&&!strcmp(method_getTypeEncoding(start),"v8@0:4")&&class_getInstanceMethod(ctrl,@selector(awayView)))
  deactivate=method_setImplementation(start,opening);
 id cls=C(SBAwayView);
 void *end=class_getInstanceMethod(ctrl,@selector(_finishUnlockWithSound:unlockSource:isAutoUnlock:));
 if(end&&!strcmp(method_getTypeEncoding(end),"v20@0:4c8i12c16")&&class_getInstanceMethod(ctrl,@selector(awayView)))
  finish=method_setImplementation(end,finished);
 void *r=class_getInstanceMethod(cls,@selector(resetForDeactivation));
 if(r&&!strcmp(method_getTypeEncoding(r),"v8@0:4"))
  reset=method_setImplementation(r,resetting);
 void *f=class_getInstanceMethod(cls,@selector(_didFadeChargingView));
 if(f&&!strcmp(method_getTypeEncoding(f),"v8@0:4"))fade=method_setImplementation(f,faded);
 void *sh=class_getInstanceMethod(cls,@selector(showChargingView));
 void *fire=class_getInstanceMethod(cls,@selector(_chargingViewTimerFired));
 if(sh&&fire&&!strcmp(method_getTypeEncoding(sh),"v8@0:4")&&!strcmp(method_getTypeEncoding(fire),"v8@0:4")
 &&class_getInstanceMethod(cls,@selector(clearChargingViewTimer))&&class_getInstanceMethod(cls,@selector(chargingView)))
  show=method_setImplementation(sh,charging);
 void *a=class_getInstanceMethod(cls,@selector(didMoveToWindow)),*b=class_getInstanceMethod(cls,@selector(setDimmed:));
 if(!a||!b||!class_getInstanceMethod(cls,@selector(dimmed))||strcmp(method_getTypeEncoding(a),"v8@0:4")||strcmp(method_getTypeEncoding(b),"v12@0:4c8"))return;
 moved=method_setImplementation(a,windowChanged);
 dim=method_setImplementation(b,dimChanged);
}
