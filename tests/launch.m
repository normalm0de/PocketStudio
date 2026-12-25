#include "../FineCamera/Legacy.h"
extern void *dlopen(const char*,int),*dlsym(void*,const char*);
extern int printf(const char*,...);
@interface NSObject (Launch)
- (BOOL)isEqualToString:(id)o;
+ (id)defaultDeviceWithMediaType:(id)t;
- (BOOL)isInUseByAnotherApplication;
@end
int main(int argc,char **argv){
 [C(NSAutoreleasePool) new];
 void* sb=dlopen("/System/Library/PrivateFrameworks/SpringBoardServices.framework/SpringBoardServices",1);
 id (*front)(void)=dlsym(sb,"SBSCopyFrontmostApplicationDisplayIdentifier");
 int (*launch)(id,BOOL)=dlsym(sb,"SBSLaunchApplicationWithIdentifier");
 dlopen("/System/Library/Frameworks/AVFoundation.framework/AVFoundation",1);
 id d=[C(AVCaptureDevice) defaultDeviceWithMediaType:@"vide"];
 if(!front||!d)return 2;
 id app=front();
 printf("camera foreground=%d no front app=%d device busy=%d\n",[app isEqualToString:@"com.apple.camera"],!app,[d isInUseByAnotherApplication]);
 if(argc>1 && launch && ![d isInUseByAnotherApplication])printf("launch result %d\n",launch(argv[1][0]==115?@"com.apple.Preferences":argv[1][0]==112?@"com.apple.mobileslideshow":@"com.apple.camera",0));
 return 0;
}
