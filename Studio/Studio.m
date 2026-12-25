#include "UI.h"
#include "../Chrome.h"
#define F(...) [C(NSString) stringWithFormat:__VA_ARGS__]
#define PATH @"/var/mobile/Library/Preferences/local.alex.studio.plist"
extern void *CGImageSourceCreateWithURL(id,id);
extern id CGImageSourceCopyPropertiesAtIndex(void*,unsigned,id);
extern void CFRelease(void*);
@interface NSObject (Studio)
- (id)initWithBarButtonSystemItem:(int)item target:(id)t action:(SEL)a;
- (id)mainFileURL;
- (id)pathForImageFile;
+ (id)fileURLWithPath:(id)p;
- (id)lastPathComponent;
- (id)view;
- (id)navigationItem;
- (id)rightBarButtonItem;
- (void)setRightBarButtonItem:(id)i;
- (id)initWithTitle:(id)t style:(int)s target:(id)o action:(SEL)a;
- (id)initWithTitle:(id)t message:(id)m delegate:(id)d cancelButtonTitle:(id)c otherButtonTitles:(id)o,...;
- (void)show;
- (id)objectForKey:(id)k;
+ (id)dictionaryWithContentsOfFile:(id)p;
+ (id)dictionary;
- (void)setObject:(id)v forKey:(id)k;
- (BOOL)writeToFile:(id)p atomically:(BOOL)a;
+ (id)numberWithBool:(BOOL)y;
- (BOOL)boolValue;
- (double)doubleValue;
- (void)setOn:(BOOL)y;
- (BOOL)isOn;
- (void)removeFromSuperview;
- (id)listView;
- (id)tableView;
- (id)tableHeaderView;
- (void)setTableHeaderView:(id)v;
+ (id)defaultManager;
- (id)attributesOfFileSystemForPath:(id)p error:(void*)e;
+ (id)currentDevice;
- (float)batteryLevel;
- (BOOL)isBatteryMonitoringEnabled;
- (void)setBatteryMonitoringEnabled:(BOOL)b;
- (void)setAutoresizingMask:(unsigned)m;
- (void)setNumberOfLines:(int)n;
- (void)setContentSize:(Point)s;
@end
#include "Battery.inc"
static id options(void){return [C(NSMutableDictionary) dictionaryWithContentsOfFile:PATH]?:[C(NSMutableDictionary) dictionary];}
static BOOL yes(id k,BOOL fallback){id x=[options() objectForKey:k];return x?[x boolValue]:fallback;}
static void alert(id t,id m){
 id a=[[C(UIAlertView) alloc]initWithTitle:t message:m delegate:0 cancelButtonTitle:@"Done" otherButtonTitles:0];[a show];[a release];
}
static id label(id v,Rect r,id text){
 id l=[[[C(UILabel) alloc]initWithFrame:r]autorelease];[l setText:text];
 [l setBackgroundColor:[C(UIColor) colorWithWhite:0 alpha:0]];
 [l setTextColor:[C(UIColor) colorWithWhite:1 alpha:1]];
 [l setFont:[C(UIFont) boldSystemFontOfSize:14]];[v addSubview:l];return l;
}
static id option(int i){
 id names[]={@"Camera readout",@"Power saver",@"Dim after 60 s",@"Volume shortcut",@"Photo EXIF",@"Status panel",@"Switcher tools",@"FineCamera",@"AirBadge",@"NoSpot",@"ClassicLock",@"TwinSliders",@"Max JPEG request"};
 return names[i];
}
static char assetKey;
@interface PSStudioTools:NSObject
@end
@implementation PSStudioTools
- (void)exif:(id)sender{
 @try{
 id a=objc_getAssociatedObject(self,&assetKey);
 id url=[a respondsToSelector:@selector(mainFileURL)]?[a mainFileURL]:0;
 if(!url && [a respondsToSelector:@selector(pathForImageFile)] && [a pathForImageFile])url=[C(NSURL) fileURLWithPath:[a pathForImageFile]];
 void *src=url?CGImageSourceCreateWithURL(url,0):0;
 id p=src?CGImageSourceCopyPropertiesAtIndex(src,0,0):0;
 if(src)CFRelease(src);
 if(!p){alert(@"Photo info",@"Original image unavailable.");return;}
 [p autorelease];
 id e=[p objectForKey:@"{Exif}"],t=[p objectForKey:@"{TIFF}"];
 double sec=[[e objectForKey:@"ExposureTime"]doubleValue];
 id speed=sec>0&&sec<1?F(@"1/%.0f s",1/sec):[e objectForKey:@"ExposureTime"]?:@"–";
 id iso=[e objectForKey:@"ISOSpeedRatings"];
 alert([url lastPathComponent],F(@"%@\n%@ × %@ px\n%@   ·   ISO %@\nf/%@   ·   %@ mm\nExposure bias %@ EV\nFlash code %@   ·   Metering %@\n%@",
 [t objectForKey:@"Model"]?:@"Image",[p objectForKey:@"PixelWidth"],[p objectForKey:@"PixelHeight"],speed,[iso count]?[iso objectAtIndex:0]:@"–",[e objectForKey:@"FNumber"]?:@"–",[e objectForKey:@"FocalLength"]?:@"–",[e objectForKey:@"ExposureBiasValue"]?:@"–",[e objectForKey:@"Flash"]?:@"–",[e objectForKey:@"MeteringMode"]?:@"–",[e objectForKey:@"DateTimeOriginal"]?:@""));
 }@catch(id ex){alert(@"Photo info",@"Metadata unavailable.");}
}
@end
#include "Native.inc"
static char marker;
static PSStudioTools *helper(id editor){
 PSStudioTools *h=objc_getAssociatedObject(editor,&marker);
 if(!h){h=[[PSStudioTools new]autorelease];objc_setAssociatedObject(editor,&marker,h,1);}
 return h;
}
static void (*editStart)(id,SEL,id,id,id);
static id (*photos)(id,SEL);
static void captureAsset(id editor,SEL cmd,id asset,id proxy,id completion){
 // Keep the original asset with this editor, never the last browser selection.
 objc_setAssociatedObject(helper(editor),&assetKey,asset,1);
 editStart(editor,cmd,asset,proxy,completion);
}
static id editItems(id editor,SEL cmd){
 id items=photos(editor,cmd);
 if(!yes(@"Photo EXIF",1)||![items count])return items;
 id result=[[items mutableCopy]autorelease];
 id space=[[[C(UIBarButtonItem)alloc]initWithBarButtonSystemItem:5 target:0 action:0]autorelease];
 id info=[[[C(UIBarButtonItem)alloc]initWithTitle:@"EXIF" style:1 target:helper(editor) action:@selector(exif:)]autorelease];
 [result insertObject:space atIndex:[result count]];
 [result insertObject:info atIndex:[result count]];
 return result;
}
static void installEditor(void){
 id cls=C(PLEditPhotoController);
 void *start=class_getInstanceMethod(cls,@selector(startEditingAsset:proxyImage:completion:));
 void *items=class_getInstanceMethod(cls,@selector(_startToolbarItems));
 if(!start||!items||strcmp(method_getTypeEncoding(start),"v20@0:4@8@12@?16")||
    strcmp(method_getTypeEncoding(items),"@8@0:4"))return;
 editStart=method_setImplementation(start,captureAsset);
 photos=method_setImplementation(items,editItems);
}
#include "Shade.inc"
#define HOOK(c,sel,old,fn) do{void *m=class_getInstanceMethod(C(c),@selector(sel));if(m)old=method_setImplementation(m,fn);}while(0)
__attribute__((constructor)) static void start(void){
 nativeSettings();
 if(!C(SpringBoard))installEditor();
 HOOK(SBBulletinListView,layoutForOrientation:,orientation,laidOut);
 HOOK(SBBulletinListController,finishShowingListView,finish,appeared);
 HOOK(SBBulletinListController,prepareToShowListViewAnimated:aboveBanner:,notify,nc);
 syslog(5,"PocketStudio: settings=%d photos=%d center=%d",!!oldRows,!!photos,!!notify);
}
