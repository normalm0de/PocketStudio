@interface NSObject (StudioShade)
- (id)slidingView;
- (Rect)statusBarFrame;
+ (id)imageWithContentsOfFile:(id)path;
- (Point)size;
- (Point)convertPoint:(Point)p fromView:(id)v;
- (BOOL)isDescendantOfView:(id)v;
- (void)setAdjustsFontSizeToFitWidth:(BOOL)b;
+ (id)systemFontOfSize:(float)size;
@end
static char cardKey,shiftKey;
static id widgetFace(void){
 id image=[C(UIImage)imageWithContentsOfFile:@"/System/Library/WeeAppPlugins/StocksWeeApp.bundle/WeeAppBackground@2x.png"];
 if(!image)image=[C(UIImage)imageWithContentsOfFile:@"/System/Library/WeeAppPlugins/WeatherNotifications.bundle/weeapp_bg@2x.png"];
 return [image stretchableImageWithLeftCapWidth:(int)([image size].x*.5f) topCapHeight:0];
}
static id widgetText(id card,Rect f,float size,BOOL small,int align){
 id l=label(card,f,@"");
 [l setFont:small?[C(UIFont)systemFontOfSize:size]:[C(UIFont)boldSystemFontOfSize:size]];
 if(small)[l setTextColor:chromeColor(.86,.89,.93,1)];
 [l setTextAlignment:align];[l setAdjustsFontSizeToFitWidth:1];
 [l setShadowColor:chromeColor(0,0,0,.92)];[l setShadowOffset:(Point){0,1}];
 return l;
}
static id buildCard(float w){
 id card=[[[C(UIView)alloc]initWithFrame:R(0,0,w,71)]autorelease];
 [card setUserInteractionEnabled:0];
 id bg=[[[C(UIImageView)alloc]initWithFrame:[card bounds]]autorelease];
 id face=widgetFace();[bg setImage:face];[bg setAutoresizingMask:2];[card addSubview:bg];
 if(!face){[bg setBackgroundColor:chromeColor(.11,.13,.16,.88)];[[bg layer]setCornerRadius:9];}
 id main=widgetText(card,R(16,8,w-125,30),21,0,0);
 id detail=widgetText(card,R(16,36,w-125,24),13,1,0);
 [main setAutoresizingMask:2];[detail setAutoresizingMask:2];
 [widgetText(card,R(w-98,7,92,33),25,0,1)setAutoresizingMask:1];
 [widgetText(card,R(w-98,37,92,22),13,1,1)setAutoresizingMask:1];
 for(int i=0;i<2;i++){
  id rule=[[[C(UIView)alloc]initWithFrame:R(w-99+i*.5f,13,.5,44)]autorelease];
  [rule setAutoresizingMask:1];[rule setBackgroundColor:[C(UIColor)colorWithWhite:i alpha:i?.23:.65]];[card addSubview:rule];
 }
 return card;
}
// Preserve the native bottom edge and undo only the shift applied by Studio.
static void reserveSpace(id parent,id table,float bottom,BOOL show){
 if(!table||table==parent||![table isDescendantOfView:parent])return;
 id container=[table superview];
 Rect f=[table frame];
 id saved=objc_getAssociatedObject(table,&shiftKey);
 if(saved){
  float last=[[saved objectAtIndex:0]doubleValue],delta=[[saved objectAtIndex:1]doubleValue];
  if(f.y==last){f.y-=delta;f.h+=delta;}
  objc_setAssociatedObject(table,&shiftKey,0,1);
 }
 if(show){
  float y=[container convertPoint:(Point){0,bottom} fromView:parent].y;
  float delta=y-f.y;
  if(delta>0 && f.h-delta>60){
   id a=[C(NSMutableArray)array];
   [a addObject:[C(NSNumber)numberWithInt:(int)y]];[a addObject:[C(NSNumber)numberWithInt:(int)delta]];
   objc_setAssociatedObject(table,&shiftKey,a,1);
   f.y=y;f.h-=delta;
  }
 }
 if([table frame].y!=f.y || [table frame].h!=f.h)[table setFrame:f];
}
static void updateShade(id list,BOOL refresh){
 @try{
 id parent=[list slidingView]?:list,table=[list tableView];
 if(!parent)return;
 id card=objc_getAssociatedObject(list,&cardKey);
 Rect r=[parent bounds];if(r.w<240)return;
 BOOL show=refresh?yes(@"Status panel",1):(!card||![card isHidden]);
 if(!card&&!show)return;
 if(!card){card=buildCard(r.w-16);objc_setAssociatedObject(list,&cardKey,card,1);refresh=1;}
 Rect status=[[C(UIApplication)sharedApplication]statusBarFrame];
 float bar=status.h<status.w?status.h:status.w;
 if(bar<20||bar>60)bar=20;
 float y=r.y+bar+5;
 [card setHidden:!show];
 if([card superview]!=parent)[parent addSubview:card];
 [card setFrame:R(r.x+8,y,r.w-16,71)];
 reserveSpace(parent,table,y+75,show);
 if(!refresh||!show)return;
 id dev=[C(UIDevice)currentDevice];BOOL was=[dev isBatteryMonitoringEnabled];
 [dev setBatteryMonitoringEnabled:1];float battery=[dev batteryLevel];[dev setBatteryMonitoringEnabled:was];
 id info=[[C(NSFileManager)defaultManager]attributesOfFileSystemForPath:@"/var/mobile" error:0];
 double gb=[[info objectForKey:@"NSFileSystemFreeSize"]doubleValue]/1073741824.;
 id items=[card subviews];
 [[items objectAtIndex:1]setText:F(@"%.1f GB free",gb)];
 [[items objectAtIndex:2]setText:F(@"About %.0f photos",gb*1024/3)];
 [[items objectAtIndex:3]setText:battery<0?@"–":F(@"%.0f%%",battery*100)];
 [[items objectAtIndex:4]setText:yes(@"Power saver",0)?@"Battery · Eco":@"Battery"];
 syslog(5,"PocketStudio: shade status=%d widget=%d..%d table=%d",(int)bar,(int)y,(int)y+71,(int)[table frame].y);
 }@catch(id e){syslog(4,"PocketStudio: status summary failed");}
}
static void (*orientation)(id,SEL,int),(*finish)(id,SEL),(*notify)(id,SEL,BOOL,BOOL);
static void nc(id o,SEL s,BOOL a,BOOL b){notify(o,s,a,b);updateShade([o listView],1);}
static void laidOut(id o,SEL s,int i){orientation(o,s,i);updateShade(o,0);}
static void appeared(id o,SEL s){finish(o,s);updateShade([o listView],1);}
