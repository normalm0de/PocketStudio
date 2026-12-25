#include "UI.h"
extern BOOL class_addMethod(id,SEL,void*,const char*);
extern void *method_getImplementation(void*);
extern void UIRectFill(Rect);
@interface NSObject (AirBadge)
+ (id)imageWithContentsOfFile:(id)path;
- (void)drawInRect:(Rect)r;
- (id)textColorForStyle:(int)s;
- (BOOL)getWhite:(float*)w alpha:(float*)a;
- (Point)drawAtPoint:(Point)p withFont:(id)font;
@end
static id (*original)(id,SEL,int);
static id badge(id self,SEL cmd,int style){
 id color=[self textColorForStyle:style];
 float white=1,alpha=1;
 [color getWhite:&white alpha:&alpha];
 id logo=white>.5f?[C(UIImage) imageWithContentsOfFile:@"/System/Library/Carrier Bundles/iPhone/ATT_US.bundle/FSO_CARRIER_ATT@2x.png"]:0;
 UIGraphicsBeginImageContextWithOptions((Point){54,20},0,2);
 for(int pass=0;pass<2;pass++){
  id ink=pass?color:[C(UIColor) colorWithWhite:white>.5f?0:1 alpha:.65f];
  [ink setFill];
  for(int i=0;i<5;i++){
   float h=3+2*i;
   UIRectFill(R(1+4*i,15-h+(pass?0:1),3,h));
  }
  if(!logo)[@"AT&T" drawAtPoint:(Point){22,pass?2.5f:3.5f} withFont:[C(UIFont) boldSystemFontOfSize:12]];
 }
 if(logo)[logo drawInRect:R(22,0,31.5f,20)];
 id result=UIGraphicsGetImageFromCurrentImageContext();
 UIGraphicsEndImageContext();
 static int logged;
 if(!logged && result){logged=1;syslog(5,"AirBadge: rendered 5 bars, style %d, carrier artwork %d",style,logo!=0);}
 return result?:original(self,cmd,style);
}
#include "../Options.h"
__attribute__((constructor)) static void install(void){
 if(!enabled(@"AirBadge",1))return;
 id cls=C(UIStatusBarAirplaneModeItemView);
 if(!cls)return;
 SEL sel=@selector(contentsImageForStyle:);
 void *method=class_getInstanceMethod(cls,sel);
 if(!method || !class_getInstanceMethod(cls,@selector(textColorForStyle:)))return;
 original=method_getImplementation(method);
 // Override only this subclass. Other status items inherit the original.
 class_addMethod(cls,sel,badge,method_getTypeEncoding(method));
}
