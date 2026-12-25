#include "UI.h"
#include "../Chrome.h"
#define F(...) [C(NSString) stringWithFormat:__VA_ARGS__]
#define PATH @"/var/mobile/Library/Preferences/local.alex.studio.plist"
extern void *CGImageSourceCreateWithURL(id,id);
extern id CGImageSourceCopyPropertiesAtIndex(void*,unsigned,id);
extern void CFRelease(void*);
@interface NSObject (Studio)
- (id)currentAsset;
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
@interface PSStudioTools:NSObject { @public id host, panel; }
@end
@implementation PSStudioTools
- (void)exif:(id)sender{
 @try{
 id a=[host currentAsset];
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
static PSStudioTools *helper(id o){
 PSStudioTools *h=objc_getAssociatedObject(o,&marker);
 if(!h){h=[[PSStudioTools new]autorelease];h->host=o;objc_setAssociatedObject(o,&marker,h,1);}
 return h;
}
static void (*photos)(id,SEL);
static void browser(id o,SEL s){
 photos(o,s);if(!yes(@"Photo EXIF",1))return;
 id v=[o view]; if(objc_getAssociatedObject(v,&marker))return;
 id b=[C(UIButton)buttonWithType:0]; [b setFrame:R(8,52,54,34)];
 chrome(b);
 [b setTitle:@"EXIF" forState:0];[[b titleLabel]setFont:[C(UIFont)boldSystemFontOfSize:12]];
 [b addTarget:helper(o) action:@selector(exif:) forControlEvents:64];[v addSubview:b];objc_setAssociatedObject(v,&marker,b,1);
}
#include "Shade.inc"
#define HOOK(c,sel,old,fn) do{void *m=class_getInstanceMethod(C(c),@selector(sel));if(m)old=method_setImplementation(m,fn);}while(0)
__attribute__((constructor)) static void start(void){
 nativeSettings();
 if(!C(SpringBoard)){HOOK(PLPhotoBrowserController,viewDidAppear,photos,browser);}
 HOOK(SBBulletinListView,layoutForOrientation:,orientation,laidOut);
 HOOK(SBBulletinListController,finishShowingListView,finish,appeared);
 HOOK(SBBulletinListController,prepareToShowListViewAnimated:aboveBanner:,notify,nc);
 syslog(5,"PocketStudio: settings=%d photos=%d center=%d",!!oldRows,!!photos,!!notify);
}
