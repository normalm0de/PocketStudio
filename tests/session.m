#include "../FineCamera/Legacy.h"
extern void *dlopen(const char*,int);
extern int printf(const char*,...);
@interface NSObject (TestSession)
+ (id)defaultDeviceWithMediaType:(id)t;
+ (id)deviceInputWithDevice:(id)d error:(void*)e;
- (BOOL)canAddInput:(id)i;
- (void)addInput:(id)i;
- (BOOL)canAddOutput:(id)o;
- (void)addOutput:(id)o;
- (void)setSessionPreset:(id)p;
- (BOOL)isRawCaptureSupported;
- (id)availableImageDataCVPixelFormatTypes;
- (id)description;
- (const char*)UTF8String;
- (id)reason;
@end
int main(){
 [C(NSAutoreleasePool)new];dlopen("/System/Library/Frameworks/AVFoundation.framework/AVFoundation",1);
 @try{
 id dev=[C(AVCaptureDevice)defaultDeviceWithMediaType:@"vide"];
 id input=[C(AVCaptureDeviceInput)deviceInputWithDevice:dev error:0];
 id s=[C(AVCaptureSession)new],o=[C(AVCaptureStillImageOutput)new],v=[C(AVCaptureVideoDataOutput)new];
 if(!input||![s canAddInput:input])return 2;
 [s addInput:input];[s setSessionPreset:@"AVCaptureSessionPresetPhoto"];
 if(![s canAddOutput:o])return 3;
 [s addOutput:o];
 printf("rear=%d raw=%d video allowed=%d still pixel formats=%s\n",[dev position],[o isRawCaptureSupported],[s canAddOutput:v],[[[o availableImageDataCVPixelFormatTypes]description]UTF8String]);
 }@catch(id e){printf("exception %s\n",[[e reason]UTF8String]);return 4;}
 return 0;
}
