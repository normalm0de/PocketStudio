#include "UI.h"
extern void *dlopen(const char*,int),*dlsym(void*,const char*);
extern int printf(const char*,...);
@interface NSObject (Launch)
+ (id)defaultDeviceWithMediaType:(id)t;
- (BOOL)isEqualToString:(id)o;
- (BOOL)isInUseByAnotherApplication;
@end
int main(int argc,char **argv){
 [C(NSAutoreleasePool) new];
 void* sb=dlopen("/System/Library/PrivateFrameworks/SpringBoardServices.framework/SpringBoardServices",1);
 id (*front)(void)=dlsym(sb,"SBSCopyFrontmostApplicationDisplayIdentifier");
 dlopen("/System/Library/Frameworks/AVFoundation.framework/AVFoundation",1);
 id d=[C(AVCaptureDevice) defaultDeviceWithMediaType:@"vide"];
 if(!front||!d)return 2;
 id app=front();
 printf("camera foreground=%d no front app=%d device busy=%d\n",[app isEqualToString:@"com.apple.camera"],!app,[d isInUseByAnotherApplication]);
 return 0;
}
