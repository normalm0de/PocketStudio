#include "../Options.h"
extern void *dlopen(const char*,int);
extern double CFAbsoluteTimeGetCurrent(void);
extern void *CMSampleBufferGetImageBuffer(void*);
extern int CVPixelBufferLockBaseAddress(void*,unsigned),CVPixelBufferUnlockBaseAddress(void*,unsigned);
extern unsigned CVPixelBufferGetPixelFormatType(void*),CVPixelBufferGetWidth(void*),CVPixelBufferGetHeight(void*),CVPixelBufferGetBytesPerRow(void*);
extern unsigned char *CVPixelBufferGetBaseAddress(void*);
extern void *UIGraphicsGetCurrentContext(void),*CGBitmapContextGetData(void*);
extern unsigned CGBitmapContextGetBytesPerRow(void*);
extern void UIRectFill(Rect);
extern char _dispatch_main_q;
typedef struct {double x,y,z;} Gravity;
@interface NSObject (Studio)
+ (id)mainScreen;
- (float)brightness;
- (void)setBrightness:(float)x;
- (void)setUserInteractionEnabled:(BOOL)x;
- (void)setImage:(id)i;
- (void)setBorderWidth:(float)x;
- (void)setBorderColor:(void*)c;
- (void)setShadowColor:(id)c;
- (void)setShadowOffset:(Point)p;
- (void*)CGColor;
- (void)setAlpha:(float)x;
- (id)currentSession;
- (BOOL)canAddOutput:(id)o;
- (void)addOutput:(id)o;
- (void)removeOutput:(id)o;
- (void)setAlwaysDiscardsLateVideoFrames:(BOOL)b;
- (void)setSampleBufferDelegate:(id)d queue:(void*)q;
- (id)outputs;
- (BOOL)containsObject:(id)o;
- (id)retain;
- (void)setDeviceMotionUpdateInterval:(double)t;
- (void)startDeviceMotionUpdates;
- (void)stopDeviceMotionUpdates;
- (id)deviceMotion;
- (Gravity)gravity;
- (BOOL)isDeviceMotionAvailable;
- (BOOL)imageWriterQueueIsAvailable;
+ (id)standardUserDefaults;
- (void)setFloat:(float)x forKey:(id)k;
- (float)floatForKey:(id)k;
- (void)setVideoSettings:(id)d;
+ (id)dictionaryWithObject:(id)v forKey:(id)k;
+ (id)numberWithInt:(int)n;
- (void)setClipsToBounds:(BOOL)v;
@end
extern id const kCVPixelBufferPixelFormatTypeKey;
@interface NSObject (JpegOption)
- (void)setJpegQuality:(float)x;
- (void)setJpegQualitySpecified:(BOOL)b;
- (BOOL)isHDRImage;
- (BOOL)isRawCaptureSupported;
- (id)imageOutput;
@end
@interface NSObject (KitTouch)
- (Point)convertPoint:(Point)p fromView:(id)source;
- (id)hitTest:(Point)p withEvent:(id)e;
- (Rect)frame;
- (id)superview;
@end
