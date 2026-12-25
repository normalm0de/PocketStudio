#include "UI.h"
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
- (void)change:(id)b{
 id d=options();[d setObject:[C(NSNumber)numberWithBool:[b isOn]] forKey:option([b tag])];
 if(![d writeToFile:PATH atomically:1]){[b setOn:![b isOn]];alert(@"Studio",@"Unable to save.");}
}
- (void)close:(id)b{[panel removeFromSuperview];panel=0;}
- (void)open:(id)b{
 if(panel){[self close:b];return;}
 id root=[host view]; Rect r=[root bounds];
 panel=[[[C(UIScrollView)alloc]initWithFrame:r]autorelease];
 [panel setBackgroundColor:[C(UIColor)colorWithWhite:.14 alpha:1]];
 [panel setAutoresizingMask:18]; [root addSubview:panel];
 [panel setContentSize:(Point){r.w,763}];
 label(panel,R(14,8,290,28),@"Pocket Studio   /   iPhone 4S");
 [label(panel,R(14,38,294,68),gauge())setNumberOfLines:3];
 for(int i=0;i<13;i++){
  label(panel,R(14,111+i*44,185,36),option(i));
  id sw=[[[C(UISwitch)alloc]initWithFrame:R(r.w-98,115+i*44,80,30)]autorelease];
  [sw setTag:i];[sw setOn:yes(option(i),i==0||(i>=4&&i<12))];
  [sw addTarget:self action:@selector(change:) forControlEvents:4096];[panel addSubview:sw];
 }
 id note=label(panel,R(14,684,292,66),@"Reopen apps after changes. System tweaks apply on SpringBoard restart. Tap Studio again to close.");
 [note setNumberOfLines:3];
}
@end
static char marker;
static PSStudioTools *helper(id o){
 PSStudioTools *h=objc_getAssociatedObject(o,&marker);
 if(!h){h=[[PSStudioTools new]autorelease];h->host=o;objc_setAssociatedObject(o,&marker,h,1);}
 return h;
}
static void (*settings)(id,SEL,BOOL),(*photos)(id,SEL),(*notify)(id,SEL,BOOL,BOOL);
static void prefs(id o,SEL s,BOOL a){
 settings(o,s,a);
 id nav=[o navigationItem];
 if(![nav rightBarButtonItem]){
 id button=[[[C(UIBarButtonItem)alloc]initWithTitle:@"Studio" style:0 target:helper(o) action:@selector(open:)]autorelease];
 [nav setRightBarButtonItem:button];}
}
static void browser(id o,SEL s){
 photos(o,s);if(!yes(@"Photo EXIF",1))return;
 id v=[o view]; if(objc_getAssociatedObject(v,&marker))return;
 id b=[C(UIButton)buttonWithType:0]; [b setFrame:R(8,52,54,34)];
 [b setBackgroundColor:[C(UIColor)colorWithWhite:0 alpha:.65]];[[b layer]setCornerRadius:6];
 [b setTitle:@"EXIF" forState:0];[[b titleLabel]setFont:[C(UIFont)boldSystemFontOfSize:12]];
 [b addTarget:helper(o) action:@selector(exif:) forControlEvents:64];[v addSubview:b];objc_setAssociatedObject(v,&marker,b,1);
}
static void nc(id o,SEL s,BOOL a,BOOL b){
 notify(o,s,a,b);
 @try{
 id table=[[o listView]tableView],old=[table tableHeaderView];
 if(!table || (old && [old tag]!=60341))return;
 if(!yes(@"Status panel",1)){if(old)[table setTableHeaderView:0];return;}
 id dev=[C(UIDevice)currentDevice];BOOL was=[dev isBatteryMonitoringEnabled];
 [dev setBatteryMonitoringEnabled:1];float battery=[dev batteryLevel];[dev setBatteryMonitoringEnabled:was];
 id info=[[C(NSFileManager)defaultManager]attributesOfFileSystemForPath:@"/var/mobile" error:0];
 double gb=[[info objectForKey:@"NSFileSystemFreeSize"]doubleValue]/1073741824.;
 id v=old?:[[[C(UIView)alloc]initWithFrame:R(0,0,320,56)]autorelease];[v setTag:60341];
 id l=old?[[v subviews]objectAtIndex:0]:label(v,R(14,3,295,50),@"");
 [l setNumberOfLines:2]; [l setText:F(@"Camera   ·   %@ battery   ·   %.1f GB free\n≈ %.0f photos at 3 MB each   ·   %@",battery<0?@"–":F(@"%.0f%%",battery*100),gb,gb*1024/3,yes(@"Power saver",0)?@"Eco":@"Normal")];
 if(!old)[table setTableHeaderView:v];
 }@catch(id ex){}
}
#define HOOK(c,sel,old,fn) do{void *m=class_getInstanceMethod(C(c),@selector(sel));if(m)old=method_setImplementation(m,fn);}while(0)
__attribute__((constructor)) static void start(void){
 HOOK(PrefsListController,viewDidAppear:,settings,prefs);
 if(!C(SpringBoard)){HOOK(PLPhotoBrowserController,viewDidAppear,photos,browser);}
 HOOK(SBBulletinListController,prepareToShowListViewAnimated:aboveBanner:,notify,nc);
 syslog(5,"PocketStudio: settings=%d photos=%d center=%d",!!settings,!!photos,!!notify);
}
