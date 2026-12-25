// Stub preference storage in this disposable host. Never send a restart signal.
 void *save=class_getInstanceMethod(C(AlexStudioController),@selector(saveStudioOptions:));
 if(!save)return 32;
 method_setImplementation(save,mockSave);
 id nav=[vc navigationItem],first=[rows objectAtIndex:1];
 if([nav rightBarButtonItem])return 33;
 id old=[vc readStudio:first];
 [vc writeStudio:old row:first];
 if(saves||[nav rightBarButtonItem])return 34;
 [vc writeStudio:[C(NSNumber)numberWithBool:![old boolValue]] row:first];
 if(saves!=1||[nav rightBarButtonItem])return 41;
 first=[rows objectAtIndex:19];old=[vc readStudio:first];
 [vc writeStudio:[C(NSNumber)numberWithBool:![old boolValue]] row:first];
 id item=[nav rightBarButtonItem];
 if(saves!=2||![[item title]isEqualToString:@"Respring"]||[item style]!=2||![item tintColor]||[item action]!=@selector(confirmStudioRestart:))return 35;
 [vc alertView:0 clickedButtonAtIndex:0];
 if(![nav rightBarButtonItem])return 36;
 id next=[C(AlexStudioController)new];[next view];[next specifiers];
 if(![[next navigationItem]rightBarButtonItem])return 37;
 [next release];
 void *read=class_getInstanceMethod(C(AlexStudioController),@selector(readStudio:));
 void *origRead=method_setImplementation(read,mockRead);
 simulated=![old boolValue];
 [vc writeStudio:old row:first];
 if([nav rightBarButtonItem])return 47;
 for(unsigned i=0;i<[rows count];i++){
  id r=[rows objectAtIndex:i];if([r cellType]!=6)continue;
  int k=[[r propertyForKey:@"studioKey"]intValue];
  simulated=0;[vc writeStudio:[C(NSNumber)numberWithBool:1] row:r];
  if(!![nav rightBarButtonItem]!=(k==6||(k>=8&&k<=11)))return 48;
  simulated=1;[vc writeStudio:[C(NSNumber)numberWithBool:0] row:r];
  if([nav rightBarButtonItem])return 49;
 }
 method_setImplementation(read,origRead);
 printf("Respring all keys, undo, unchanged, saved, cancel and reopen checks passed\n");
