// Share artwork with the lock screen, but never share playback state.
@interface NSObject (ShadeLoop)
- (id)linenView;
- (id)tableView;
- (id)listView;
- (id)slidingView;
- (id)superview;
- (Rect)frame;
- (void)setAlpha:(float)value;
- (void)insertSubview:(id)view belowSubview:(id)other;
- (void)setShowsNoNotificationsLabel:(BOOL)show animated:(BOOL)animated;
- (void)stopAnimating;
@end
static char shadeKey;
static void (*prepare)(id,SEL,BOOL,BOOL),(*label)(id,SEL,BOOL,BOOL);
static void (*cleanup)(id,SEL,BOOL),(*layout)(id,SEL,int),(*shown)(id,SEL);
static void emptyLabel(id list,SEL cmd,BOOL visible,BOOL animated){
 label(list,cmd,0,0);
}
// iOS adds 5pt and 23pt opaque linen segments at the table's top edge.
// The 23pt bottom fade also draws opaque linen above the grabber.
static void clearEdgeLinen(id table){
 id views=[table subviews];
 for(unsigned i=0;i<[views count];i++){
  id v=[views objectAtIndex:i];
  if([v isKindOfClass:C(SBBulletinLinenFadeView)]){
   if(![v isHidden])[v setHidden:1];
   continue;
  }
  if(![v isKindOfClass:C(SBBulletinLinenSegmentView)])continue;
  Rect r=[v frame];
  if(r.y>=0 && r.y+r.h<=28 && r.w==[table bounds].w && ![v isHidden])
   [v setHidden:1];
 }
}
static void placeShade(id list,BOOL create){
 id linen=[list linenView],parent=[linen superview];
 id base=objc_getAssociatedObject(list,&shadeKey);
 if(!parent||(!base&&!create))return;
 Rect r=[linen frame],b=[[list slidingView]bounds];
 if(b.w<240||b.h<200)return;
 BOOL wide=b.w>b.h;
 id center;
 if(!base){
  id frames=loopFrames();
  if(!frames)return;
  base=[[[C(UIImageView)alloc]initWithFrame:r]autorelease];
  [base setUserInteractionEnabled:0];
  center=[[[C(UIImageView)alloc]initWithFrame:R(0,0,0,0)]autorelease];
  [center setAnimationImages:frames];
  [center setAnimationDuration:6.0];
  [base addSubview:center];
  objc_setAssociatedObject(list,&shadeKey,base,1);
 }else center=[[base subviews]objectAtIndex:0];
 r.w=b.w;r.h=b.h;
 [base setFrame:r];
 [base setImage:[C(UIImage)imageWithContentsOfFile:wide?@"/Library/PocketStudioLoop/wide.png":@"/Library/PocketStudioLoop/shade.png"]];
 [center setFrame:wide?R(205,165,70,70):R(110,228,100,100)];
 if([base superview]!=parent)[parent insertSubview:base belowSubview:linen];
 [linen setAlpha:.40f];
 clearEdgeLinen([list tableView]);
 if(create){
  [list setShowsNoNotificationsLabel:0 animated:0];
  [center startAnimating];
  syslog(5,"StudioLoop: shade %d,%d %dx%d linen %dx%d",(int)r.x,(int)r.y,(int)b.w,(int)b.h,(int)[linen frame].w,(int)[linen frame].h);
 }
}
static void beginShade(id self,SEL cmd,BOOL a,BOOL b){
 prepare(self,cmd,a,b);
 placeShade([self listView],1);
}
static void finishShade(id self,SEL cmd){
 shown(self,cmd);
 placeShade([self listView],1);
}
static void arrangeShade(id self,SEL cmd,int orientation){
 layout(self,cmd,orientation);
 placeShade(self,0);
}
static void endShade(id self,SEL cmd,BOOL keep){
 id list=[self listView],base=objc_getAssociatedObject(list,&shadeKey);
 if(base){
  [[[base subviews]objectAtIndex:0]stopAnimating];
  [base removeFromSuperview];
  [[list linenView]setAlpha:1];
  objc_setAssociatedObject(list,&shadeKey,0,1);
 }
 cleanup(self,cmd,keep);
}
static void installShade(void){
 id c=C(SBBulletinListController),v=C(SBBulletinListView);
 if(!class_getInstanceMethod(c,@selector(listView))||!class_getInstanceMethod(v,@selector(linenView))||!class_getInstanceMethod(v,@selector(slidingView)))return;
 void *a=class_getInstanceMethod(c,@selector(prepareToShowListViewAnimated:aboveBanner:));
 void *b=class_getInstanceMethod(c,@selector(_cleanupAfterHideListViewKeepingWindow:));
 void *d=class_getInstanceMethod(v,@selector(layoutForOrientation:));
 void *e=class_getInstanceMethod(v,@selector(setShowsNoNotificationsLabel:animated:));
 void *f=class_getInstanceMethod(c,@selector(finishShowingListView));
 if(!a||!b||!d||!e||!f||strcmp(method_getTypeEncoding(a),"v16@0:4c8c12")||
 strcmp(method_getTypeEncoding(b),"v12@0:4c8")||strcmp(method_getTypeEncoding(d),"v12@0:4i8")||
 strcmp(method_getTypeEncoding(e),"v16@0:4c8c12")||strcmp(method_getTypeEncoding(f),"v8@0:4"))return;
 prepare=method_setImplementation(a,beginShade);
 cleanup=method_setImplementation(b,endShade);
 layout=method_setImplementation(d,arrangeShade);
 label=method_setImplementation(e,emptyLabel);
 shown=method_setImplementation(f,finishShade);
}
