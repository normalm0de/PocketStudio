#include "../FineCamera/Legacy.h"
extern void *dlopen(const char*,int);
extern void *dlsym(void*,const char*);
extern int printf(const char*,...);
extern int fflush(void*);
extern char *dlerror(void);
@interface NSObject (Probe)
- (id)_startToolbarItems;
- (id)objectAtIndex:(unsigned)i;
- (unsigned)count;
- (void)setItems:(id)items;
- (void)layoutIfNeeded;
- (id)title;
- (id)target;
- (SEL)action;
- (id)view;
- (Rect)frame;
- (BOOL)isEqualToString:(id)s;
- (const char*)UTF8String;
@end
int main(){
 id pool=[C(NSAutoreleasePool) new];
 void *gs=dlopen("/System/Library/PrivateFrameworks/GraphicsServices.framework/GraphicsServices",1); void (*init)(void)=dlsym(gs,"GSInitialize"); if(init)init();
 dlopen("/System/Library/Frameworks/UIKit.framework/UIKit",1);
 void (*ui)(void)=dlsym((void*)-2,"UIApplicationInitialize");printf("UIKit init %d\n",!!ui);fflush(0);if(ui)ui();else return 1;
 dlopen("/System/Library/PrivateFrameworks/PhotoLibrary.framework/PhotoLibrary",1);
 if(dlopen("/var/tmp/psedit/Studio.dylib",1))printf("loaded\n");
 id controller=[C(PLEditPhotoController)new];
 id a=[controller _startToolbarItems];
 printf("count=%u\n",[a count]);fflush(0);
 if([a count]!=9)return 2;
 id last=[a objectAtIndex:8];
 if(![[last title]isEqualToString:@"EXIF"]||![[last target]respondsToSelector:[last action]])return 3;
 id bar=[[[C(UIToolbar)alloc]initWithFrame:R(0,0,320,44)]autorelease];
 [bar setItems:a];[bar layoutIfNeeded];
 float end=0;
 for(unsigned i=0;i<9;i+=2){
  id item=[a objectAtIndex:i];
  Rect r=[[item view]frame];
  printf("item %u x=%.1f width=%.1f\n",i,r.x,r.w);
  if(r.x<end||r.w<=0||r.x+r.w>320)return 4;
  end=r.x+r.w;
 }
 [controller release];[pool release];return 0;
}
