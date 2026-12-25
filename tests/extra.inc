 int buttons[]={2,54,54,54,54,55,55,56,56,57,58,59,60,63,68,69};
 for(int i=0;i<16;i++){[b setTag:buttons[i]];[p pressed:b];}
 printf("Kit smoke test finished\n");
 if(!dlopen("./studio.dylib",2)){printf("studio load %s\n",dlerror());return 9;}
 id tools=[C(PSStudioTools)new],vc=[C(UIViewController)new];
 [tools setValue:vc forKey:@"host"];[tools open:0];
 printf("studio panel count %u\n",[[[vc view]subviews]count]);
 [tools close:0];[tools release];[vc release];
