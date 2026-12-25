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
 id item=[nav rightBarButtonItem];
 if(saves!=1||![[item title]isEqualToString:@"Respring"]||[item style]!=2||![item tintColor]||[item action]!=@selector(confirmStudioRestart:))return 35;
 [vc alertView:0 clickedButtonAtIndex:0];
 if(![nav rightBarButtonItem])return 36;
 id next=[C(AlexStudioController)new];[next view];[next specifiers];
 if(![[next navigationItem]rightBarButtonItem])return 37;
 [next release];
 printf("Respring hidden, unchanged, saved, cancel and reopen checks passed\n");
