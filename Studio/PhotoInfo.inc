// A grouped UIKit sheet, independent of the Settings framework.
@interface NSObject (PhotoSheet)
+ (id)array;
- (void)addObject:(id)value;
- (int)section;
- (int)row;
- (id)initWithFrame:(Rect)r style:(int)style;
- (id)initWithStyle:(int)style reuseIdentifier:(id)name;
- (id)initWithRootViewController:(id)root;
- (void)setTitle:(id)title;
- (void)setView:(id)view;
- (void)setDataSource:(id)source;
- (void)setAllowsSelection:(BOOL)b;
- (id)textLabel;
- (id)detailTextLabel;
- (id)text;
- (void)setAccessoryView:(id)v;
+ (id)systemFontOfSize:(float)size;
- (void)setAdjustsFontSizeToFitWidth:(BOOL)b;
- (void)setMinimumFontSize:(float)s;
- (id)keyWindow;
- (id)rootViewController;
- (id)presentedViewController;
- (id)navigationController;
- (void)presentModalViewController:(id)v animated:(BOOL)b;
- (void)dismissModalViewControllerAnimated:(BOOL)b;
- (int)intValue;
@end
static char assetKey,sourceKey;
static void rightValue(id cell,id text,float width){
 id value=[[[C(UILabel)alloc]initWithFrame:R(0,0,width,32)]autorelease];
 [value setFont:[C(UIFont)systemFontOfSize:16]];
 [value setTextColor:chromeColor(.20,.31,.49,1)];
 [value setTextAlignment:2];[value setBackgroundColor:chromeColor(0,0,0,0)];
 [value setAdjustsFontSizeToFitWidth:1];[value setMinimumFontSize:11];
 [value setText:text];[cell setAccessoryView:value];
}
static id group(id list,id name){
 id section=[C(NSMutableArray) array];
 [section addObject:name];[list addObject:section];return section;
}
static void field(id section,id name,id value){
 [section addObject:name];[section addObject:value?:@"–"];
}
static id photoRows(id p,id file){
 id rows=[C(NSMutableArray)array];
 id e=[p objectForKey:@"{Exif}"],t=[p objectForKey:@"{TIFF}"];
 id g=group(rows,@"Photo");
 field(g,@"File",file);
 id w=[p objectForKey:@"PixelWidth"],h=[p objectForKey:@"PixelHeight"];
 field(g,@"Dimensions",w&&h?F(@"%@ × %@ px",w,h):0);
 field(g,@"Captured",[e objectForKey:@"DateTimeOriginal"]?:[t objectForKey:@"DateTime"]);
 field(g,@"Camera",[t objectForKey:@"Model"]);
 g=group(rows,@"Exposure");
 double s=[[e objectForKey:@"ExposureTime"]doubleValue];
 field(g,@"Shutter",s<=0?0:s<1?F(@"1/%.0f s",1/s):F(@"%g s",s));
 id iso=[e objectForKey:@"ISOSpeedRatings"],ap=[e objectForKey:@"FNumber"];
 field(g,@"Aperture",ap?F(@"f/%@",ap):0);
 field(g,@"ISO",[iso count]?[iso objectAtIndex:0]:0);
 id bias=[e objectForKey:@"ExposureBiasValue"];
 field(g,@"Bias",bias?F(@"%+.2g EV",[bias doubleValue]):0);
 g=group(rows,@"Lens & Lighting");
 id mm=[e objectForKey:@"FocalLength"],flash=[e objectForKey:@"Flash"],meter=[e objectForKey:@"MeteringMode"];
 field(g,@"Focal Length",mm?F(@"%@ mm",mm):0);
 field(g,@"Flash",flash?F(@"%@ (%@)",([flash intValue]&1)?@"Fired":@"Off",flash):0);
 id modes[]={@"Unknown",@"Average",@"Center-weighted",@"Spot",@"Multi-spot",@"Pattern",@"Partial"};
 unsigned m=[meter intValue];
 field(g,@"Metering",meter?(m<7?modes[m]:F(@"Other (%@)",meter)):0);
 return rows;
}
@interface PSStudioTools:NSObject { id sections; id page; @public id editor; }
@end
@implementation PSStudioTools
- (void)dealloc{[sections release];[super dealloc];}
- (int)numberOfSectionsInTableView:(id)table{return [sections count];}
- (int)tableView:(id)table numberOfRowsInSection:(int)s{return ([[sections objectAtIndex:s]count]-1)/2;}
- (id)tableView:(id)table titleForHeaderInSection:(int)s{return [[sections objectAtIndex:s]objectAtIndex:0];}
- (id)tableView:(id)table cellForRowAtIndexPath:(id)path{
 id values=[sections objectAtIndex:[path section]];
 int i=1+2*[path row];
 id cell=[[[C(UITableViewCell)alloc]initWithStyle:1 reuseIdentifier:0]autorelease];
 [[cell textLabel]setText:[values objectAtIndex:i]];
 rightValue(cell,F(@"%@",[values objectAtIndex:i+1]),155);
 return cell;
}
- (void)closeInfo:(id)sender{[[page navigationController]dismissModalViewControllerAnimated:1];}
- (id)pageForProperties:(id)p file:(id)file{
 page=[[[C(UIViewController)alloc]init]autorelease];
 sections=[photoRows(p,file)retain];
 id table=[[[C(UITableView)alloc]initWithFrame:R(0,0,320,416) style:1]autorelease];
 [table setAutoresizingMask:18];[table setAllowsSelection:0];[table setDataSource:self];
 [page setView:table];[page setTitle:@"Photo Info"];
 objc_setAssociatedObject(page,&sourceKey,self,1);
 [[page navigationItem]setRightBarButtonItem:[[[C(UIBarButtonItem)alloc]initWithBarButtonSystemItem:0 target:self action:@selector(closeInfo:)]autorelease]];
 return page;
}
- (void)exif:(id)sender{
 @try{
 id a=objc_getAssociatedObject(self,&assetKey);
 id url=[a respondsToSelector:@selector(mainFileURL)]?[a mainFileURL]:0;
 if(!url && [a respondsToSelector:@selector(pathForImageFile)] && [a pathForImageFile])url=[C(NSURL) fileURLWithPath:[a pathForImageFile]];
 void *src=url?CGImageSourceCreateWithURL(url,0):0;
 id p=src?CGImageSourceCopyPropertiesAtIndex(src,0,0):0;
 if(src)CFRelease(src);
 if(!p){alert(@"Photo Info",@"Original image unavailable.");return;}
 [p autorelease];
 id presenter=editor;
 if(![presenter respondsToSelector:@selector(presentModalViewController:animated:)])presenter=[[[C(UIApplication)sharedApplication]keyWindow]rootViewController];
 while([presenter presentedViewController])presenter=[presenter presentedViewController];
 if(!presenter){alert(@"Photo Info",@"Unable to open the photo viewer.");return;}
 id source=[[PSStudioTools new]autorelease];
 id vc=[source pageForProperties:p file:[url lastPathComponent]];
 id nav=[[[C(UINavigationController)alloc]initWithRootViewController:vc]autorelease];
 [presenter presentModalViewController:nav animated:1];
 }@catch(id ex){alert(@"Photo Info",@"Metadata unavailable.");}
}
@end
