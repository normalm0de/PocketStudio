for(int i=0;i<3;i++){
 id page;
 if(i<2){
  id spec=[rows objectAtIndex:21+i];
  page=[vc controllerForSpecifier:spec];
  if(!page)return 50;
  [page view];[page viewWillAppear:0];
  id rr=[page specifiers];
  printf("Device page %d: %u rows\n",i,[rr count]);fflush(0);
  if([rr count]!=(i?8:10))return 45;
 }else{
  id src=[[C(PSStudioTools)new]autorelease];
  id attrs=[C(NSDictionary)dictionaryWithContentsOfFile:@"sample.plist"];
  page=[src pageForProperties:attrs file:@"IMG_0001.JPG"];
  if([src numberOfSectionsInTableView:[page view]]!=3)return 46;
 }
 id tv=[page view];
 [tv setFrame:R(0,0,320,640)];if([tv respondsToSelector:@selector(reloadData)])[tv reloadData];[tv layoutIfNeeded];

 UIGraphicsBeginImageContextWithOptions((Point){320,640},0,1);
 [[tv layer]renderInContext:UIGraphicsGetCurrentContext()];
 [UIImagePNGRepresentation(UIGraphicsGetImageFromCurrentImageContext())writeToFile:i==0?@"battery.png":i==1?@"storage.png":@"exif.png" atomically:1]; UIGraphicsEndImageContext();
}
