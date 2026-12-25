#include "Mixer.inc"
extern id objc_allocateClassPair(id,const char*,unsigned);
extern void objc_registerClassPair(id);
extern BOOL class_addMethod(id,SEL,void*,const char*);
@interface NSObject (PSNative)
+ (id)preferenceSpecifierNamed:(id)name target:(id)t set:(SEL)s get:(SEL)g detail:(id)c cell:(int)kind edit:(id)edit;
+ (id)groupSpecifierWithName:(id)n;
+ (id)array;
- (void)addObject:(id)obj;
- (void)insertObject:(id)o atIndex:(unsigned)n;
- (id)mutableCopy;
- (void)setIdentifier:(id)name;
- (id)identifier;
- (BOOL)isEqualToString:(id)s;
- (int)cellType;
- (id)propertyForKey:(id)k;
- (void)setProperty:(id)v forKey:(id)k;
- (int)intValue;
+ (id)numberWithInt:(int)v;
- (void)setTitle:(id)n;
- (id)specifiers;
- (id)readStudio:(id)row;
- (void)setSpecifiers:(id)x;
@end
// PSListController discards its section map on resume. Invalidate our
// generated rows first so the next specifiers call also rebuilds that map.
static char rowsKey;
extern void *method_getImplementation(void *method);
static void reloadStudioRows(id self,SEL cmd){
 objc_setAssociatedObject(self,&rowsKey,0,1);
 void (*reload)(id,SEL)=method_getImplementation(class_getInstanceMethod(C(PSListController),cmd));
 reload(self,cmd);
}
static void registerRows(id cls,void *builder){
 class_addMethod(cls,@selector(specifiers),builder,"@8@0:4");
 class_addMethod(cls,@selector(reloadSpecifiers),reloadStudioRows,"v8@0:4");
}
#include "DevicePages.inc"
#include "Respring.inc"
static id details;
static id getOption(id self,SEL cmd,id row){
 int i=[[row propertyForKey:@"studioKey"]intValue];
 return [C(NSNumber) numberWithBool:yes(option(i),i==0||(i>=4&&i<12))];
}
static void setOption(id self,SEL cmd,id value,id row){
 id d=options();int i=[[row propertyForKey:@"studioKey"]intValue];
 BOOL old=[[self readStudio:row]boolValue];
 if([value boolValue]==old)return;
 [d setObject:value forKey:option(i)];
 if(![self saveStudioOptions:d]){alert(@"Studio",@"Unable to save this setting.");return;}
 updatePending(self,i,old,[value boolValue]);
}
static id studioRows(id self,SEL cmd){
 id rows=objc_getAssociatedObject(self,&rowsKey);if(rows)return rows;
 rows=[C(NSMutableArray)array];
 objc_setAssociatedObject(self,&rowsKey,rows,1);
 [self setTitle:@"Studio"];showRespring(self);
 // Indices are persistent option() identifiers, independent of display order.
 struct Section { id title, footer; int count,keys[4]; };
 struct Section groups[]={
  {@"Camera", @"FineCamera adds the PRO and KIT controls to rear-camera Photo mode.",4,{7,0,3,12}},
  {@"Camera Power", @"Power Saver slows the exposure readout and turns off live analysis. Dimming works independently in Camera.",2,{1,2}},
  {@"Photos", @"Show EXIF under Edit in Photos and Camera.",1,{4}},
  {@"App Switcher", @"The flashlight appears beside the volume and brightness sliders.",2,{11,6}},
  {@"Notification Center", @"Show free space, estimated photo count, battery health and cycle count.",1,{5}},
  {@"Home & Lock Screens", @"Use the classic unlock slider and double-press Home for the camera shortcut when Classic Lock is on.",2,{9,10}},
  {@"Status Bar", @"Display five bars and AT&T in Airplane Mode. This only changes the icon.",1,{8}},

 };
 id labels[]={@"Exposure Readout",@"Power Saver",@"Dim After 1 Minute",@"Volume Shortcut",@"Photo Info",@"Status Summary",@"Flashlight Button",@"FineCamera",@"AT&T Badge",@"Hide Spotlight",@"Classic Lock",@"Twin Sliders",@"Max JPEG Quality"};
 for(unsigned g=0;g<sizeof groups/sizeof groups[0];g++){
  struct Section *section=&groups[g];
  id group=[C(PSSpecifier)groupSpecifierWithName:section->title];
  [group setProperty:section->footer forKey:@"footerText"];
  [rows addObject:group];
  for(int j=0;j<section->count;j++){
   int i=section->keys[j];
   id row=[C(PSSpecifier)preferenceSpecifierNamed:labels[i] target:self set:@selector(writeStudio:row:) get:@selector(readStudio:) detail:0 cell:6 edit:0];
   [row setProperty:[C(NSNumber)numberWithInt:i] forKey:@"studioKey"];
   if(!j)[row setProperty:tile(g) forKey:@"iconImage"];
   [rows addObject:row];
  }
 }
 heading(rows,@"Device");
 id link=[C(PSSpecifier)preferenceSpecifierNamed:@"Battery" target:self set:0 get:0 detail:healthClass cell:1 edit:0];
 [link setProperty:tile(7) forKey:@"iconImage"];
 [rows addObject:link];
 [self setSpecifiers:rows];
 return rows;
}
static id (*oldRows)(id,SEL);
static id rootRows(id o,SEL s){
 id rows=oldRows(o,s);
 if(!details||![rows count])return rows;
 @try{
  unsigned index=[rows count];
  for(unsigned i=0;i<[rows count];i++){
   id row=[rows objectAtIndex:i];
   if([[row identifier]isEqualToString:@"local.alex.studio"])return rows;
   if(i&&[row cellType]==0&&index==[rows count])index=i;
  }
  id link=[C(PSSpecifier)preferenceSpecifierNamed:@"Studio" target:o set:0 get:0 detail:details cell:1 edit:0];
  [link setIdentifier:@"local.alex.studio"];
  id image=mixerIcon();
  if(image)[link setProperty:image forKey:@"iconImage"];
  if(![rows isKindOfClass:C(NSMutableArray)])rows=[[rows mutableCopy]autorelease];
  [rows insertObject:link atIndex:index];
  syslog(5,"PocketStudio: inserted Studio at index %u",index);
 }@catch(id e){syslog(4,"PocketStudio: Settings row unavailable");}
 return rows;
}
static void nativeSettings(void){
 if(!C(PSListController)||!C(PSSpecifier))return;
 watchUsage();healthClass=deviceClass("PSStudioBattery");
 details=objc_allocateClassPair(C(PSListController),"AlexStudioController",0);
 if(!details)return;
 registerRows(details,studioRows);
 class_addMethod(details,@selector(readStudio:),getOption,"@12@0:4@8");
 class_addMethod(details,@selector(writeStudio:row:),setOption,"v16@0:4@8@12");
 class_addMethod(details,@selector(saveStudioOptions:),saveOptions,"c12@0:4@8");
 class_addMethod(details,@selector(confirmStudioRestart:),confirmRestart,"v12@0:4@8");
 class_addMethod(details,@selector(alertView:clickedButtonAtIndex:),answerRestart,"v16@0:4@8i12");
 objc_registerClassPair(details);
 void *m=class_getInstanceMethod(C(PrefsListController),@selector(specifiers));
 if(m)oldRows=method_setImplementation(m,rootRows);
}
