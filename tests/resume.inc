// Reuse the same controller, as Preferences does when returning from Home.
for(int pass=1;pass<=3;pass++){
 [vc reloadSpecifiers];
 int groups=[vc numberOfSectionsInTableView:table];
 printf("Studio resume %d: %d sections\n",pass,groups);fflush(0);
 if(groups!=8)return 51;
 for(int j=0;j<groups;j++)
  if([vc tableView:table numberOfRowsInSection:j]!=expectedCounts[j])return 52;
}
id battery=[vc controllerForSpecifier:[[vc specifiers] objectAtIndex:21]];
[battery view];[battery viewWillAppear:0];
for(int pass=1;pass<=3;pass++){
 [battery reloadSpecifiers];
 int groups=[battery numberOfSectionsInTableView:[battery view]];
 printf("Battery resume %d: %d sections\n",pass,groups);fflush(0);
 if(groups!=3)return 53;
 for(int j=0;j<groups;j++)
  if([battery tableView:[battery view] numberOfRowsInSection:j]!=(j==1?3:2))return 54;
}
