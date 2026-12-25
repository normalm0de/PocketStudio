 [p layout];[v layoutIfNeeded];
 id target=[p targetAt:(Point){94,71} event:0];
 printf("KIT hit tag %d\n",[target tag]);fflush(0);
 if([target tag]!=2)return 20;
 click(target,p);[v layoutIfNeeded];
 for(int i=0;i<20;i++){
 id result=[p targetAt:(Point){49+74*(i%4),225+39*(i/4)} event:0];
 if([result tag]!=50+i){printf("button %d missed %d\n",i,[result tag]);return 21;}
 }
 printf("All twenty Kit positions matched\n");fflush(0);
 id close=[p targetAt:(Point){271,381} event:0];click(close,p);
 if([p targetAt:(Point){49,225} event:0])return 22;
 printf("Kit closed, preview released\n");fflush(0);
 dlopen("/System/Library/PrivateFrameworks/Preferences.framework/Preferences",1);
 id rootClass=objc_allocateClassPair(C(PSListController),"PrefsListController",0);
 class_addMethod(rootClass,@selector(specifiers),fakeRows,"@8@0:4");objc_registerClassPair(rootClass);
 id listClass=objc_allocateClassPair(C(UIView),"SBBulletinListView",0);
 class_addMethod(listClass,@selector(layoutForOrientation:),zero,"v12@0:4i8");
 class_addMethod(listClass,@selector(slidingView),win,"@8@0:4");
 class_addMethod(listClass,@selector(tableView),getTable,"@8@0:4");objc_registerClassPair(listClass);
 if(!dlopen("./studio.dylib",2)){printf("studio load %s\n",dlerror());return 9;}
 id list=[[listClass alloc]initWithFrame:R(0,0,320,480)];
 mockTable=[[[C(UIView)alloc]initWithFrame:R(0,20,320,440)]autorelease];[list addSubview:mockTable];
 [list layoutForOrientation:1];[list layoutForOrientation:1];
 printf("NC cards %u\n",[[list subviews]count]);fflush(0);
 if([[list subviews]count]!=2)return 24;
 id card=[[list subviews]lastObject];Rect frame=[card frame],tab=[mockTable frame];
 printf("Widget free space %s\n",[[[[card subviews]objectAtIndex:1]text]UTF8String]);
 if(frame.y<20||tab.y<frame.y+frame.h||tab.y+tab.h!=460)return 26;
 id background=[[[card subviews]objectAtIndex:0]image];if(!background)return 27;
 printf("Widget y=%.1f..%.1f table y=%.1f..%.1f\n",frame.y,frame.y+frame.h,tab.y,tab.y+tab.h);fflush(0);
 id linen=[C(UIImage)imageWithContentsOfFile:@"/System/Library/CoreServices/SpringBoard.app/BulletinListLinen@2x.png"];
 if(linen)[list setBackgroundColor:[C(UIColor)colorWithPatternImage:linen]];
 [list layoutIfNeeded];UIGraphicsBeginImageContextWithOptions((Point){320,110},0,2);
 [[list layer]renderInContext:UIGraphicsGetCurrentContext()];
 [UIImagePNGRepresentation(UIGraphicsGetImageFromCurrentImageContext())writeToFile:@"mock.png" atomically:1];
 UIGraphicsEndImageContext();
 id root=[rootClass new];id rootRows=[root specifiers];
 printf("Settings link %s, total %u\n",[[[rootRows objectAtIndex:1]name]UTF8String],[[root specifiers]count]);fflush(0);
 if([[root specifiers]count]!=3)return 25;
 id vc=[C(AlexStudioController)new]; [vc view]; [vc viewWillAppear:0]; printf("Cold open sections %d\n",[vc numberOfSectionsInTableView:[vc view]]);id rows=[vc specifiers];
 printf("studio native specifiers %u\n",[rows count]);fflush(0);
 if([rows count]!=22)return 23;
 int expectedKeys[]={7,0,3,12,1,2,4,11,6,5,9,10,8};
 int cursor=0;
 for(unsigned j=0;j<[rows count];j++){
  id r=[rows objectAtIndex:j];
  if([r cellType]==6 && (cursor>=13||[[r propertyForKey:@"studioKey"]intValue]!=expectedKeys[cursor++]))return 38;
  if([r cellType]==6)printf("switch %s %d\n",[[r name]UTF8String],[[vc readStudio:r]boolValue]);
 }
 id table=[vc view];[vc viewWillAppear:0];[table layoutIfNeeded];
 int sections=[vc numberOfSectionsInTableView:table];printf("Table sections %d\n",sections);fflush(0);
 int expectedCounts[]={4,2,1,2,1,2,1,1};
 if(sections!=8||cursor!=13)return 39;
 int actual=0;for(int j=0;j<sections;j++){int n=[vc tableView:table numberOfRowsInSection:j];if(n!=expectedCounts[j])return 40;actual+=n;printf("section %d rows %d\n",j,n);}
 fflush(0);if(actual!=14)return 29;
#include "render.inc"
#include "device.inc"
#include "respring.inc"
#include "resume.inc"
 [vc release];
