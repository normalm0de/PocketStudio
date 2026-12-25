#include "../FineCamera/Legacy.h"
extern void *dlopen(const char*,int);
extern void *dlsym(void*,const char*);
extern int printf(const char*,...);
extern int fflush(void*);
extern char *dlerror(void);
@interface NSObject (Test)
- (int)intValue;
- (id)navigationItem;
- (id)rightBarButtonItem;
- (id)title;
- (int)style;
- (id)tintColor;
- (SEL)action;
- (void)writeStudio:(id)v row:(id)r;
- (void)alertView:(id)a clickedButtonAtIndex:(int)i;
+ (id)numberWithBool:(BOOL)b;
- (void)setSpecifiers:(id)rows;
- (id)imageView;
+ (id)colorWithWhite:(float)w alpha:(float)a;
+ (id)bezierPath;
- (void)setStroke;
- (void)stroke;
- (void)setLineWidth:(float)w;
- (void)setLineCapStyle:(int)x;
- (void)moveToPoint:(Point)p;
- (void)drawInRect:(Rect)r;
- (void)reloadData;
- (void)reloadSpecifiers;
- (id)table;
- (id)class;
- (int)numberOfSectionsInTableView:(id)t;
- (int)tableView:(id)t numberOfRowsInSection:(int)i;
- (id)tableView:(id)t cellForRowAtIndexPath:(id)k;
+ (id)indexPathForRow:(int)i inSection:(int)s;
- (void)viewWillAppear:(BOOL)y;
- (id)propertyForKey:(id)k;
+ (id)dictionaryWithContentsOfFile:(id)path;
- (id)pageForProperties:(id)p file:(id)name;
- (id)controllerForSpecifier:(id)s;
- (Rect)frame;
- (id)image;
- (void)setBackgroundColor:(id)c;
+ (id)colorWithPatternImage:(id)i;
+ (id)imageWithContentsOfFile:(id)p;
- (void)layout;
- (void)layoutForOrientation:(int)i;
- (id)actionsForTarget:(id)o forControlEvent:(unsigned)i;
- (id)performSelector:(SEL)s withObject:(id)o;
+ (id)array;
+ (id)emptyGroupSpecifier;
- (void)addObject:(id)x;
- (id)viewWithTag:(int)t;
- (void)finishShowingListView;
- (BOOL)isEqualToString:(id)b;
- (id)targetAt:(Point)p event:(id)e;
- (void)sendActionsForControlEvents:(unsigned)e;
- (id)specifiers;
- (int)cellType;
- (id)name;
- (id)readStudio:(id)s;
- (BOOL)boolValue;
- (void)setValue:(id)v forKey:(id)k;
- (void)open:(id)b;
- (void)close:(id)b;
- (id)view;
- (void)attach:(id)v;
- (void)refresh;
- (void)capturePhoto;
- (void)checkExposure:(id)sender;
- (void)suspend:(id)sender;
- (id)description;
- (id)recursiveDescription;
- (void)layoutIfNeeded;
- (void)renderInContext:(void*)ctx;
- (BOOL)writeToFile:(id)path atomically:(BOOL)b;
- (void)pressed:(id)b;
- (id)objectAtIndex:(unsigned)i;
- (void)apply:(float)value op:(int)op;
- (id)text;
+ (id)defaultDeviceWithMediaType:(id)t;
- (BOOL)isInUseByAnotherApplication;
- (id)subviews;
- (unsigned)count;
- (void)drain;
- (const char*)UTF8String;
- (id)reason;
@end
extern id objc_allocateClassPair(id,const char*,unsigned);extern void objc_registerClassPair(id);
extern BOOL class_addMethod(id,SEL,void*,const char*);
static id dev;
static int saves;
static BOOL simulated;
static id mockRead(id self,SEL s,id r){return [C(NSNumber)numberWithBool:simulated];}
static BOOL mockSave(id self,SEL s,id d){saves++;return 1;}
static id mockTable;
static id getTable(id o,SEL s){return mockTable;}
static id fakeRows(id o,SEL s){
 static id a;
 if(!a){a=[C(NSMutableArray)array];[a addObject:[C(PSSpecifier)emptyGroupSpecifier]];[a addObject:[C(PSSpecifier)emptyGroupSpecifier]];}
 return a;
}
static void click(id target,id p){
 id actions=[target actionsForTarget:p forControlEvent:64];
 if([actions count]!=1||![[actions lastObject]isEqualToString:@"pressed:"]){printf("no action");return;}
 [p performSelector:@selector(pressed:) withObject:target];
}

static id current(id o,SEL s){return dev;}
static int zero(id o,SEL s){return 0;}
static BOOL attached=1;static id win(id o,SEL s){return attached?o:0;}
static void setZoom(id o,SEL s,float z){}
extern void UIGraphicsBeginImageContextWithOptions(Point,BOOL,float),UIGraphicsEndImageContext(void);extern void* UIGraphicsGetCurrentContext(void);extern id UIGraphicsGetImageFromCurrentImageContext(void),UIImagePNGRepresentation(id);
#include "../TwinSliders/Glyphs.inc"
int main(){
 id pool=[C(NSAutoreleasePool) new];
 void *gs=dlopen("/System/Library/PrivateFrameworks/GraphicsServices.framework/GraphicsServices",1); void (*init)(void)=dlsym(gs,"GSInitialize"); if(init)init();
 dlopen("/System/Library/Frameworks/UIKit.framework/UIKit",1);
 void (*ui)(void)=dlsym((void*)-2,"UIApplicationInitialize");printf("UIKit init %d\n",!!ui);fflush(0);if(ui)ui();else return 1;
 dlopen("/System/Library/PrivateFrameworks/PhotoLibrary.framework/PhotoLibrary",1);
 void *capture=class_getInstanceMethod(C(PLCameraController),@selector(capturePhoto));
 if(!capture)return 10;
 method_setImplementation(capture,zero);
 method_setImplementation(class_getInstanceMethod(C(PLCameraController),@selector(cameraMode)),zero);
 if(!dlopen("./fc.dylib",2)){printf("load: %s\n",dlerror());return 1;}
 fflush(0); printf("loaded %p\n",C(FCPanel));fflush(0);
 @try{
 id host=objc_allocateClassPair(C(UIView),"TestHost",0);objc_registerClassPair(host);id v=[[host alloc] initWithFrame:R(0,0,320,480)];
 printf("view %p\n",v);fflush(0);id p=[C(FCPanel) new];
 printf("panel %p\n",p);fflush(0);[p attach:v]; printf("controls added %u\n",[[v subviews] count]);fflush(0);
 dev=[C(AVCaptureDevice) defaultDeviceWithMediaType:@"vide"];
 if(!dev || [dev isInUseByAnotherApplication])return 2;
 id ctrl=[C(PLCameraController) sharedInstance];
 if(!ctrl)return 3;
 method_setImplementation(class_getInstanceMethod(C(PLCameraController),@selector(currentDevice)),current);
 class_addMethod(host,@selector(window),win,"@8@0:4");
 class_addMethod(host,@selector(cameraMode),zero,"i8@0:4");
 class_addMethod(host,@selector(hasInFlightCaptures),zero,"c8@0:4");
class_addMethod(host,@selector(irisIsClosed),zero,"c8@0:4");
 class_addMethod(host,@selector(gridIsOn),zero,"c8@0:4");
class_addMethod(host,@selector(_setZoomFactor:),setZoom,"v12@0:4f8");class_addMethod(host,@selector(setGridIsOn:),zero,"v12@0:4c8");
 id b=[C(UIButton) buttonWithType:0];
 [b setTag:1];[p pressed:b];
 id box=[[v subviews] lastObject];printf("panel views %u\n",[[box subviews] count]);fflush(0);
 id label=[[box subviews] objectAtIndex:8];
 float values[]={30,2,.25,0,.45,.6,.35,.55,.5,.4,.1,0,0,4,0,0};
 for(int i=0;i<16;i++){
 if(i%4==0){[b setTag:10+i/4];[p pressed:b];}
 [b setTag:20+i%4];[p pressed:b];
if(i==0){[v layoutIfNeeded];[box layoutIfNeeded];[[[box subviews] objectAtIndex:11] layoutIfNeeded];printf("slider %s\n",[[[[box subviews] objectAtIndex:11] recursiveDescription] UTF8String]);UIGraphicsBeginImageContextWithOptions((Point){320,480},0,2);[[v layer] renderInContext:UIGraphicsGetCurrentContext()]; [UIImagePNGRepresentation(UIGraphicsGetImageFromCurrentImageContext()) writeToFile:@"mock.png" atomically:1]; UIGraphicsEndImageContext();}
 if(values[i]!=0)[p apply:values[i] op:0];
 else if(i==3||i==11||i==15)[p apply:0 op:1];
 if(i==1){
   if(![dev lockForConfiguration:0])return 11;
   [dev setExposureMode:2]; [dev unlockForConfiguration];
   printf("simulated reset mode %d\n",[dev exposureMode]);
   [p checkExposure:0];printf("preview mode %d\n",[dev exposureMode]); if([dev exposureMode]!=3)return 14;
   [ctrl capturePhoto]; // original capture has been replaced by a no-op
   Time t=[dev exposureDuration];
   printf("preflight mode %d time %lld/%d gain %.2f\n",[dev exposureMode],t.value,t.scale,[dev exposureGain]);
   if([dev exposureMode]!=3||t.scale!=30||[dev exposureGain]!=2)return 12;
 }
 if(i==2){[ctrl capturePhoto];printf("after bias mode %d\n",[dev exposureMode]);if([dev exposureMode]!=2)return 13;}
 printf("field %d %s\n",i,[[label text] UTF8String]);fflush(0);
 }
#include "extra.inc"
 [b setTag:30];[p pressed:b];
[p suspend:0];attached=0;
 [p release]; [v release];
 }@catch(id e){printf("error %s\n",[[e reason] UTF8String]);return 2;}
 [pool drain];return 0;
}
