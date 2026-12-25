#include "../FineCamera/Legacy.h"
@interface NSObject (Loop)
- (BOOL)dimmed;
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
static char key;
static void update(id self,BOOL asleep){
 id old=objc_getAssociatedObject(self,&key);
 if(asleep||![self window]){
  [old removeFromSuperview];
  objc_setAssociatedObject(self,&key,0,1);
  return;
 }
 if(old)return;
 Rect b=[self bounds];
 if(b.w!=320||b.h!=480)return;
 id frame=[C(UIImage) imageWithContentsOfFile:@"/Library/PocketStudioLoop/base.png"];
 if(!frame)return;
 id frames=[C(NSMutableArray) array];
 for(int i=0;i<90;i++){
  id img=[C(UIImage) imageWithContentsOfFile:[C(NSString) stringWithFormat:@"/Library/PocketStudioLoop/f%d.png",i]];
  if(!img)return;
  [frames addObject:img];
 }
 id base=[[[C(UIImageView) alloc] initWithFrame:b] autorelease];
 [base setUserInteractionEnabled:0];
 [base setImage:frame];
 id center=[[[C(UIImageView) alloc] initWithFrame:R(88,168,144,144)] autorelease];
 [center setAnimationImages:frames];
 [center setAnimationDuration:6.0];
 [base addSubview:center];
 [self insertSubview:base atIndex:0];
 objc_setAssociatedObject(self,&key,base,1);
 [center startAnimating];
}
static void windowChanged(id self,SEL cmd){
 moved(self,cmd);
 update(self,[self dimmed]);
}
static void dimChanged(id self,SEL cmd,BOOL value){
 dim(self,cmd,value);
 update(self,value);
}
__attribute__((constructor)) static void setup(void){
 id cls=C(SBAwayView);
 void *a=class_getInstanceMethod(cls,@selector(didMoveToWindow)),*b=class_getInstanceMethod(cls,@selector(setDimmed:));
 if(!a||!b||!class_getInstanceMethod(cls,@selector(dimmed))||strcmp(method_getTypeEncoding(a),"v8@0:4")||strcmp(method_getTypeEncoding(b),"v12@0:4c8"))return;
 moved=method_setImplementation(a,windowChanged);
 dim=method_setImplementation(b,dimChanged);
}
