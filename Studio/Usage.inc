static id categoryColor(int i,float k){
 static const float rgb[][3]={{.98,.59,.06},{.18,.56,.91},{.58,.39,.75},{.76,.78,.81}};
 return chromeColor(rgb[i][0]*k,rgb[i][1]*k,rgb[i][2]*k,1);
}
static id capacityImage(double *bytes,double total){
 UIGraphicsBeginImageContextWithOptions((Point){280,22},0,2);
 mixerPart(R(0,0,280,22),6,chromeColor(.29,.31,.36,1));
 [[C(UIBezierPath)bezierPathWithRoundedRect:R(1,1,278,20) cornerRadius:5]addClip];
 float x=1;
 for(int i=0;i<4;i++){
  float w=278*bytes[i]/total;
  for(int j=0;j<40;j++){
   [categoryColor(i,1-j*.006f)setFill];UIRectFill(R(x,1+j*.5,w,.5));
  }
  x+=w;
 }
 [chromeColor(1,1,1,.28)setFill];UIRectFill(R(1,1,278,9));
 id image=UIGraphicsGetImageFromCurrentImageContext();UIGraphicsEndImageContext();return image;
}

extern void *dlopen(const char*,int),*dlsym(void*,const char*);
#define GB_UNIT 1073741824.0
// Same MobileGestalt dictionary used by UsageStorageMonitor. AmountDataAvailable
// already excludes the reserve. It must not be deducted a second time.
static BOOL diskSpace(double *total,double *available){
 static id (*answer)(id);
 if(!answer){
  void *mg=dlopen("/usr/lib/libMobileGestalt.dylib",1);
  if(mg)answer=dlsym(mg,"MGCopyAnswer");
 }
 id disk=answer?answer(@"DiskUsage"):0;
 id freeValue=[disk objectForKey:@"AmountDataAvailable"];
 *total=[[disk objectForKey:@"TotalDataCapacity"]doubleValue];
 *available=[freeValue doubleValue];
 BOOL valid=freeValue&&*total>0&&*available>=0&&*available<=*total;
 if(disk)CFRelease(disk);
 return valid;
}
static id spaceText(double n){
 return n>=GB_UNIT?F(@"%.1f GB",n/GB_UNIT):F(@"%.1f MB",n/1048576.);
}
static id usagePanel(void){
 double total,bytes[4]={0};
 if(!diskSpace(&total,&bytes[3]))return 0;
 id fm=[C(NSFileManager)defaultManager];
 id files=[fm enumeratorAtPath:@"/var/mobile/Media/DCIM"],path;
 while((path=[files nextObject])){
  id ext=[[path pathExtension]lowercaseString];
  BOOL video=[ext isEqualToString:@"mov"]||[ext isEqualToString:@"mp4"]||[ext isEqualToString:@"m4v"];
  if(video||[ext isEqualToString:@"jpg"]||[ext isEqualToString:@"jpeg"]||[ext isEqualToString:@"png"])
   bytes[video?1:0]+=[[[files fileAttributes]objectForKey:@"NSFileSize"]doubleValue];
 }
 bytes[2]=total-bytes[0]-bytes[1]-bytes[3];

 if(bytes[2]<0)return 0;
 id panel=[[[C(UIView)alloc]initWithFrame:R(0,0,320,90)]autorelease];
 [panel setUserInteractionEnabled:0];
 id bar=[[[C(UIImageView)alloc]initWithFrame:R(10,0,300,22)]autorelease];
 [bar setImage:capacityImage(bytes,total)];[panel addSubview:bar];
 id names[]={@"Photos",@"Videos",@"Other",@"Capacity"};
 for(int i=0;i<4;i++){
  float x=10+154*(i%2),y=28+25*(i/2);
  if(i<3){
   id dot=[[[C(UIView)alloc]initWithFrame:R(x,y+6,10,10)]autorelease];
   [dot setBackgroundColor:categoryColor(i,1)];[[dot layer]setCornerRadius:5];[panel addSubview:dot];
  }
  id name=label(panel,R(x+14,y,65,22),names[i]);
  id value=label(panel,R(x+78,y,68,22),!files&&i<2?@"–":spaceText(i==3?total:bytes[i]));
  [name setFont:[C(UIFont)boldSystemFontOfSize:14]];[name setTextColor:chromeColor(.22,.28,.36,1)];
  [value setFont:[C(UIFont)systemFontOfSize:14]];[value setTextAlignment:2];[value setTextColor:chromeColor(.24,.31,.42,1)];
  [name setShadowColor:chromeColor(1,1,1,.9)];[name setShadowOffset:(Point){0,1}];
  [value setShadowColor:chromeColor(1,1,1,.9)];[value setShadowOffset:(Point){0,1}];
 }
 return panel;
}
static char panelKey;
static float (*preferred)(id,SEL,float);
static void (*usageLayout)(id,SEL),(*setAvailable)(id,SEL,id);
static float expandedHeight(id header,SEL cmd,float width){
 return preferred(header,cmd,width)+86;
}
static void resetPanel(id header,SEL cmd,id text){
 [objc_getAssociatedObject(header,&panelKey) removeFromSuperview];
 objc_setAssociatedObject(header,&panelKey,0,1);
 setAvailable(header,cmd,text);
 [header setNeedsLayout];
}
static void layoutUsage(id header,SEL cmd){
 usageLayout(header,cmd);
 Rect bounds=[header bounds];
 if(bounds.w<320||bounds.h<100)return;
 id panel=objc_getAssociatedObject(header,&panelKey);
 if(!panel){
  panel=usagePanel();if(!panel)return;
  objc_setAssociatedObject(header,&panelKey,panel,1);
  [header addSubview:panel];
  syslog(5,"PocketStudio: native Usage header %dx%d",(int)bounds.w,(int)bounds.h);
 }
 [panel setFrame:R((bounds.w-320)/2,bounds.h-86,320,86)];
}
@interface NSObject (UsageEvents)
+ (id)defaultCenter;
- (void)addObserver:(id)target selector:(SEL)s name:(id)n object:(id)o;
- (void)removeObserver:(id)target name:(id)n object:(id)o;
@end
@interface PSUsageObserver:NSObject
@end
@implementation PSUsageObserver
+ (void)bundleLoaded:(id)note{
 id cls=C(UsageTotalUsedHeader);
 if(!cls||preferred)return;
 void *h=class_getInstanceMethod(cls,@selector(preferredHeightForWidth:));
 void *l=class_getInstanceMethod(cls,@selector(layoutSubviews));
 void *a=class_getInstanceMethod(cls,@selector(setAvailable:));
 if(!h||!l||!a||strcmp(method_getTypeEncoding(h),"f12@0:4f8")||
    strcmp(method_getTypeEncoding(l),"v8@0:4")||strcmp(method_getTypeEncoding(a),"v12@0:4@8"))return;
 preferred=method_setImplementation(h,expandedHeight);
 usageLayout=method_setImplementation(l,layoutUsage);
 setAvailable=method_setImplementation(a,resetPanel);
 [[C(NSNotificationCenter)defaultCenter]removeObserver:self name:@"NSBundleDidLoadNotification" object:0];
}
@end
static void watchUsage(void){
 [[C(NSNotificationCenter)defaultCenter]addObserver:C(PSUsageObserver) selector:@selector(bundleLoaded:) name:@"NSBundleDidLoadNotification" object:0];
 [PSUsageObserver bundleLoaded:0];
}
