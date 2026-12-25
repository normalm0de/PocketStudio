@interface NSObject (StudioShade)
- (id)slidingView;
- (Rect)frame;
- (void)removeFromSuperview;
@end
static char cardKey;
static void updateShade(id list,BOOL refresh){
 @try{
 id parent=[list slidingView]?:list,table=[list tableView];
 if(!parent)return;
 id card=objc_getAssociatedObject(list,&cardKey);
 Rect r=[parent bounds];if(r.w<200)return;
 BOOL show=refresh?yes(@"Status panel",1):(!card||![card isHidden]);
 if(!card&&!show)return;
 if(!card){
  card=[[[C(UIView)alloc]initWithFrame:R(0,0,r.w,56)]autorelease];
  objc_setAssociatedObject(list,&cardKey,card,1);
  [card setBackgroundColor:chromeColor(.08,.09,.12,.78)];
  [card setUserInteractionEnabled:0];
  id title=label(card,R(14,5,290,23),@"Camera");
  id detail=label(card,R(14,28,290,22),@"");
  [detail setFont:[C(UIFont)boldSystemFontOfSize:13]];
  [detail setTextColor:chromeColor(.8,.84,.89,1)];
  [title setShadowColor:chromeColor(0,0,0,1)];[title setShadowOffset:(Point){0,1}];
  id rule=[[[C(UIView)alloc]initWithFrame:R(0,55,r.w,1)]autorelease];
  [rule setBackgroundColor:chromeColor(1,1,1,.24)];[rule setAutoresizingMask:2];[card addSubview:rule];
  refresh=1;
 }
 [card setHidden:!show];
 if([card superview]!=parent)[parent addSubview:card];
 [parent bringSubviewToFront:card];
 [card setFrame:R(0,0,r.w,56)];
 if(table && [table superview]==parent){
  Rect f=[table frame];
  if(show&&f.y<56&&f.h>120){f.h-=56-f.y;f.y=56;[table setFrame:f];}
  else if(!show&&f.y==56){f.y=0;f.h+=56;[table setFrame:f];}
 }
 if(!refresh||!show)return;
 id dev=[C(UIDevice)currentDevice];BOOL was=[dev isBatteryMonitoringEnabled];
 [dev setBatteryMonitoringEnabled:1];float battery=[dev batteryLevel];[dev setBatteryMonitoringEnabled:was];
 id info=[[C(NSFileManager)defaultManager]attributesOfFileSystemForPath:@"/var/mobile" error:0];
 double gb=[[info objectForKey:@"NSFileSystemFreeSize"]doubleValue]/1073741824.;
 [[[card subviews]objectAtIndex:0]setText:F(@"Camera     ·     %@ battery     ·     %@",battery<0?@"–":F(@"%.0f%%",battery*100),yes(@"Power saver",0)?@"Eco":@"Normal")];
 [[[card subviews]objectAtIndex:1]setText:F(@"%.1f GB free     ·     About %.0f photos",gb,gb*1024/3)];
 syslog(5,"PocketStudio: status summary %dx56",(int)r.w);
 }@catch(id e){syslog(4,"PocketStudio: status summary failed");}
}
static void (*orientation)(id,SEL,int),(*finish)(id,SEL),(*notify)(id,SEL,BOOL,BOOL);
static void nc(id o,SEL s,BOOL a,BOOL b){notify(o,s,a,b);updateShade([o listView],1);}
static void laidOut(id o,SEL s,int i){orientation(o,s,i);updateShade(o,0);}
static void appeared(id o,SEL s){finish(o,s);updateShade([o listView],1);}
