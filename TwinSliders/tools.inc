@interface NSObject (StudioTools)
- (id)retain;
- (BOOL)isLocked;
- (void)lock;
- (void)unlock;
- (BOOL)lockForConfiguration:(id*)error;
- (void)unlockForConfiguration;
+ (id)defaultDeviceWithMediaType:(id)t;
- (BOOL)isTorchAvailable;
- (BOOL)isTorchModeSupported:(int)m;
- (BOOL)isInUseByAnotherApplication;
- (void)setTorchMode:(int)m;
- (int)torchMode;
@end
extern void *dlopen(const char*,int);
static BOOL setTorch(BOOL on){
 static void *av; if(!av)av=dlopen("/System/Library/Frameworks/AVFoundation.framework/AVFoundation",1);
 id d=[C(AVCaptureDevice)defaultDeviceWithMediaType:@"vide"];
 if(!d || (on && (![d isTorchAvailable]||[d isInUseByAnotherApplication])) || ![d isTorchModeSupported:on] || ![d lockForConfiguration:0])return 0;
 @try{[d setTorchMode:on];return [d torchMode]==on;}
 @finally{[d unlockForConfiguration];}
}
