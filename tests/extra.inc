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
 class_addMethod(listClass,@selector(tableView),zero,"@8@0:4");objc_registerClassPair(listClass);
 if(!dlopen("./studio.dylib",2)){printf("studio load %s\n",dlerror());return 9;}
 id list=[[listClass alloc]initWithFrame:R(0,0,320,480)];
 [list layoutForOrientation:1];[list layoutForOrientation:1];
 printf("NC cards %u\n",[[list subviews]count]);fflush(0);
 if([[list subviews]count]!=1)return 24;
 id root=[rootClass new];id rootRows=[root specifiers];
 printf("Settings link %s, total %u\n",[[[rootRows objectAtIndex:1]name]UTF8String],[[root specifiers]count]);fflush(0);
 if([[root specifiers]count]!=3)return 25;
 id vc=[C(AlexStudioController)new];id rows=[vc specifiers];
 printf("studio native specifiers %u\n",[rows count]);fflush(0);
 if([rows count]!=17)return 23;
 for(unsigned j=0;j<[rows count];j++){
  id r=[rows objectAtIndex:j];
  if([r cellType]==6)printf("switch %s %d\n",[[r name]UTF8String],[[vc readStudio:r]boolValue]);
 }
 [vc release];
