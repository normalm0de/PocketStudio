#include "../FineCamera/Legacy.h"
extern void *dlopen(const char*,int);
extern void *dlsym(void*,const char*);
extern int printf(const char*,...);
extern int fflush(void*);
extern char *dlerror(void);
@interface NSObject (Probe)
+ (id)bundleWithPath:(id)p;
- (BOOL)load;
- (id)_startToolbarItems;
- (id)objectAtIndex:(unsigned)i;
- (unsigned)count;
- (id)description;
- (const char*)UTF8String;
- (id)totalUsedHeader;
- (void)fetchSystemSizeStrings;
- (id)recursiveDescription;
- (float)preferredHeightForWidth:(float)width;
- (void)setName:(id)n;
- (void)layoutSubviews;
- (void)layoutIfNeeded;
- (void)renderInContext:(void*)ctx;
- (BOOL)writeToFile:(id)path atomically:(BOOL)b;
@end
extern void *UIGraphicsGetCurrentContext(void);
extern id UIImagePNGRepresentation(id);
int main(){
 id pool=[C(NSAutoreleasePool) new];
 void *gs=dlopen("/System/Library/PrivateFrameworks/GraphicsServices.framework/GraphicsServices",1); void (*init)(void)=dlsym(gs,"GSInitialize"); if(init)init();
 dlopen("/System/Library/Frameworks/UIKit.framework/UIKit",1);
 void (*ui)(void)=dlsym((void*)-2,"UIApplicationInitialize");printf("UIKit init %d\n",!!ui);fflush(0);if(ui)ui();else return 1;
 dlopen("/System/Library/PrivateFrameworks/Preferences.framework/Preferences",1);
 if(!dlopen("./studio.dylib",2))return 2;
 if(![[C(NSBundle)bundleWithPath:@"/System/Library/PreferenceBundles/UsageSettings.bundle"]load])return 3;
 id m=[C(UsageStorageMonitor)new];
 id header=[m totalUsedHeader];[header setName:@"Storage"];[m fetchSystemSizeStrings];
 float h=[header preferredHeightForWidth:320];
 [header setFrame:R(0,0,320,h)];[header layoutSubviews];[header layoutIfNeeded];
 printf("height %.1f %s\n",h,[[header recursiveDescription]UTF8String]);fflush(0);
 UIGraphicsBeginImageContextWithOptions((Point){320,h},0,2);
 [[header layer]renderInContext:UIGraphicsGetCurrentContext()];
 [UIImagePNGRepresentation(UIGraphicsGetImageFromCurrentImageContext())writeToFile:@"usage.png" atomically:1];UIGraphicsEndImageContext();
 return 0;
}
