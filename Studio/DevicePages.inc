#include "SectionArt.inc"
@interface NSObject (DeviceInfo)
- (id)enumeratorAtPath:(id)path;
- (id)nextObject;
- (id)fileAttributes;
- (id)pathExtension;
- (id)lowercaseString;
- (id)readDetail:(id)row;
@end
static id healthClass;
static char deviceRowsKey;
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
#include "Usage.inc"
static id deviceRows(id self,SEL cmd){
 id rows=objc_getAssociatedObject(self,&deviceRowsKey);if(rows)return rows;
 rows=[C(NSMutableArray)array];objc_setAssociatedObject(self,&deviceRowsKey,rows,1);
 [self setTitle:@"Battery"];batteryRows(self,rows);
 [self setSpecifiers:rows];return rows;
}
static void displayMetric(id owner,SEL cmd,id table,id cell,id path){
 id value=[[cell detailTextLabel]text];
 if(value){
  rightValue(cell,value,110);
  [[cell detailTextLabel]setHidden:1];
 }
}
static id deviceClass(const char *name){
 id cls=objc_allocateClassPair(C(PSListController),name,0);
 if(!cls)return 0;
 class_addMethod(cls,@selector(tableView:willDisplayCell:forRowAtIndexPath:),displayMetric,"v20@0:4@8@12@16");
 class_addMethod(cls,@selector(specifiers),deviceRows,"@8@0:4");
 class_addMethod(cls,@selector(readDetail:),detailValue,"@12@0:4@8");
 objc_registerClassPair(cls);return cls;
}
