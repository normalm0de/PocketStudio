#include "SectionArt.inc"
@interface NSObject (DeviceInfo)
- (id)enumeratorAtPath:(id)path;
- (id)nextObject;
- (id)fileAttributes;
- (id)pathExtension;
- (id)lowercaseString;
- (id)readDetail:(id)row;
@end
static id healthClass,storageClass;
static char deviceRowsKey,capacityKey;
static id detailValue(id self,SEL cmd,id row){return [row propertyForKey:@"studioValue"];}
static id metric(id rows,id owner,id name,id value){
 id row=[C(PSSpecifier)preferenceSpecifierNamed:name target:owner set:0 get:@selector(readDetail:) detail:0 cell:4 edit:0];
 [row setProperty:value forKey:@"studioValue"];[rows addObject:row];return row;
}
static id heading(id rows,id title){
 id g=[C(PSSpecifier)groupSpecifierWithName:title];[rows addObject:g];return g;
}
static void batteryRows(id self,id rows){
 double v[6]={0};
 if(!readGauge(v)){heading(rows,@"Battery details unavailable");return;}
 id g=heading(rows,@"Health");
 [g setProperty:@"Estimated from full capacity divided by design capacity, up to 100%. Readings refresh when you reopen this page." forKey:@"footerText"];
 double pct=v[2]>0?100*v[1]/v[2]:0;
 metric(rows,self,@"Battery Health",pct>0?F(@"%.0f%%",pct>100?100:pct):@"–");
 metric(rows,self,@"Cycle Count",F(@"%.0f",v[3]));
 heading(rows,@"Capacity");
 metric(rows,self,@"Remaining",F(@"%.0f mAh",v[0]));
 metric(rows,self,@"Full Charge",F(@"%.0f mAh",v[1]));
 metric(rows,self,@"Design",F(@"%.0f mAh",v[2]));
 heading(rows,@"Readings");
 metric(rows,self,@"Voltage",F(@"%.2f V",v[5]/1000));
 metric(rows,self,@"Temperature",F(@"%.1f °C",v[4]/100));
}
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
static id spaceText(double n){return n>=1e9?F(@"%.2f GB",n/1e9):F(@"%.1f MB",n/1e6);}
static void storageRows(id self,id rows){
 id fm=[C(NSFileManager)defaultManager];
 id disk=[fm attributesOfFileSystemForPath:@"/var/mobile" error:0];
 double total=[[disk objectForKey:@"NSFileSystemSize"]doubleValue],bytes[4]={0,0,0,[[disk objectForKey:@"NSFileSystemFreeSize"]doubleValue]};
 if(total<=0||bytes[3]>total||![disk objectForKey:@"NSFileSystemFreeSize"]){heading(rows,@"Storage unavailable");return;}
 id files=[fm enumeratorAtPath:@"/var/mobile/Media/DCIM"],path;
 while((path=[files nextObject])){
  id ext=[[path pathExtension]lowercaseString];
  BOOL video=[ext isEqualToString:@"mov"]||[ext isEqualToString:@"mp4"]||[ext isEqualToString:@"m4v"];
  if(video||[ext isEqualToString:@"jpg"]||[ext isEqualToString:@"jpeg"]||[ext isEqualToString:@"png"])
   bytes[video?1:0]+=[[[files fileAttributes]objectForKey:@"NSFileSize"]doubleValue];
 }
 bytes[2]=total-bytes[0]-bytes[1]-bytes[3];
 if(bytes[2]<0){heading(rows,@"Storage totals unavailable");return;}
 objc_setAssociatedObject(self,&capacityKey,capacityImage(bytes,total),1);
 id section=heading(rows,@"Storage");
 [section setProperty:files?@"Photos and videos include Camera Roll files. Other includes apps and remaining data on the user partition.":@"Camera Roll unavailable. Its files are included in Other." forKey:@"footerText"];
 id names[]={@"Photos",@"Videos",@"Other",@"Free"};
 for(int i=0;i<4;i++){
  id row=metric(rows,self,names[i],!files&&i<2?@"–":spaceText(bytes[i]));
  UIGraphicsBeginImageContextWithOptions((Point){16,16},0,2);disc(1,1,14,categoryColor(i,1));
  [row setProperty:UIGraphicsGetImageFromCurrentImageContext() forKey:@"iconImage"];UIGraphicsEndImageContext();
 }
 heading(rows,@"User Partition");
 metric(rows,self,@"Used",spaceText(total-bytes[3]));
 metric(rows,self,@"Capacity",spaceText(total));
}
static id deviceRows(id self,SEL cmd){
 id rows=objc_getAssociatedObject(self,&deviceRowsKey);if(rows)return rows;
 rows=[C(NSMutableArray)array];objc_setAssociatedObject(self,&deviceRowsKey,rows,1);
 BOOL storage=[self isKindOfClass:storageClass];
 [self setTitle:storage?@"Storage":@"Battery"];
 if(storage)storageRows(self,rows);else batteryRows(self,rows);
 [self setSpecifiers:rows];return rows;
}
static float barHeight(id self,SEL cmd,id table,int section){return section?36:60;}
static id barHeader(id self,SEL cmd,id table,int section){
 if(section)return 0;
 id image=objc_getAssociatedObject(self,&capacityKey);
 if(!image)return 0;
 id box=[[[C(UIView)alloc]initWithFrame:R(0,0,320,60)]autorelease];
 id bar=[[[C(UIImageView)alloc]initWithFrame:R(20,22,280,22)]autorelease];
 [bar setImage:image];[bar setAutoresizingMask:2];[box addSubview:bar];return box;
}
static void displayMetric(id owner,SEL cmd,id table,id cell,id path){
 id value=[[cell detailTextLabel]text];
 if(value){
  rightValue(cell,value,110);
  [[cell detailTextLabel]setHidden:1];
 }
}
static id deviceClass(const char *name,BOOL storage){
 id cls=objc_allocateClassPair(C(PSListController),name,0);
 if(!cls)return 0;
 class_addMethod(cls,@selector(tableView:willDisplayCell:forRowAtIndexPath:),displayMetric,"v20@0:4@8@12@16");
 class_addMethod(cls,@selector(specifiers),deviceRows,"@8@0:4");
 class_addMethod(cls,@selector(readDetail:),detailValue,"@12@0:4@8");
 if(storage){
  class_addMethod(cls,@selector(tableView:heightForHeaderInSection:),barHeight,"f16@0:4@8i12");
  class_addMethod(cls,@selector(tableView:viewForHeaderInSection:),barHeader,"@16@0:4@8i12");
 }
 objc_registerClassPair(cls);return cls;
}
