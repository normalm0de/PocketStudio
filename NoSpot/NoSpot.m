typedef struct {float x,y;} Point;
typedef struct {float x,y,w,h;} Rect;
extern id objc_getClass(const char*);
extern void *class_getInstanceMethod(id,SEL), *method_setImplementation(void*,void*);
extern void syslog(int,const char*,...);
extern void UIGraphicsBeginImageContextWithOptions(Point,signed char,float),UIGraphicsEndImageContext(void);
extern id UIGraphicsGetImageFromCurrentImageContext(void);
@interface NSObject
- (Rect)bounds;
- (id)delegate;
- (signed char)isKindOfClass:(id)c;
@end
static void (*offset)(id,SEL,Point),(*page)(id,SEL,int,signed char);
static id (*dot)(id,SEL,int),(*current)(id,SEL,int);
static id controller;
static void move(id view,SEL cmd,Point p){
 // SpringBoard maps list index i to (i+1) times the page width.
 if([[view delegate] isKindOfClass:controller]){
   float width=[view bounds].w;
   if(width>0 && p.x<width)p.x=width;
 }
 offset(view,cmd,p);
}
static void scroll(id o,SEL s,int i,signed char animated){
 page(o,s,i<0?0:i,animated);
}
static void skip(id o,SEL s,signed char animated){}
static id indicator(id o,SEL s,int i){
 if(i)return (s==@selector(_pageIndicatorImageForPage:)?dot:current)(o,s,i);
 UIGraphicsBeginImageContextWithOptions((Point){1,1},0,1);
 id blank=UIGraphicsGetImageFromCurrentImageContext();
 UIGraphicsEndImageContext();
 return blank;
}
#define M(c,s) class_getInstanceMethod(objc_getClass(#c),@selector(s))
#include "../Options.h"
__attribute__((constructor)) static void install(void){
 if(!enabled(@"NoSpot",1))return;
 controller=objc_getClass("SBIconController");
 void *a=M(SBIconScrollView,setContentOffset:),*b=M(SBIconController,scrollToIconListAtIndex:animate:),*c=M(SpringBoard,goToSpotlight:),*d=M(SBIconListPageControl,_pageIndicatorImageForPage:),*e=M(SBIconListPageControl,_pageIndicatorCurrentImageForPage:);
 if(!a||!b||!c||!d||!e)return;
 offset=method_setImplementation(a,move);
 page=method_setImplementation(b,scroll);
 method_setImplementation(c,skip);
 dot=method_setImplementation(d,indicator);
 current=method_setImplementation(e,indicator);
 syslog(5,"NoSpot: installed all five hooks");
}
