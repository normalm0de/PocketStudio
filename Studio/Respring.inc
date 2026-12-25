// Pending state lasts for this Settings session, including navigation back to Studio.
extern int posix_spawn(int*, const char*, const void*, const void*,char *const[],char *const[]);
extern int waitpid(int,int*,int);
@interface NSObject (StudioRestart)
- (void)setTintColor:(id)color;
- (void)setEnabled:(BOOL)b;
- (BOOL)saveStudioOptions:(id)d;
- (int)cancelButtonIndex;
@end
static unsigned pending,baseline;
static void showRespring(id self){
 id nav=[self navigationItem];
 if(!pending){[nav setRightBarButtonItem:0];return;}
 id button=[[[C(UIBarButtonItem)alloc]initWithTitle:@"Respring" style:2 target:self action:@selector(confirmStudioRestart:)]autorelease];
 [button setTintColor:chromeColor(.13,.39,.77,1)];
 [nav setRightBarButtonItem:button];
}
// Keys read at SpringBoard startup or when the switcher is built.
static void updatePending(id self,int i,BOOL old,BOOL value){
 if(i!=6&&i!=8&&i!=9&&i!=10&&i!=11)return;
 unsigned bit=1u<<i;
 if(!(pending&bit))baseline=(baseline&~bit)|(old?bit:0);
 if(value==!!(baseline&bit))pending&=~bit;
 else pending|=bit;
 showRespring(self);
}
static BOOL saveOptions(id self,SEL cmd,id d){
 return [d writeToFile:PATH atomically:1];
}
static void confirmRestart(id self,SEL cmd,id sender){
 if(!pending)return;
 id prompt=[[[C(UIAlertView)alloc]initWithTitle:@"Respring?" message:@"Restart the Home Screen to apply your changes. Open apps will close." delegate:self cancelButtonTitle:@"Cancel" otherButtonTitles:@"Respring",0]autorelease];
 [prompt show];
}
static void answerRestart(id self,SEL cmd,id prompt,int index){
 if(!pending||index!=1||index==[prompt cancelButtonIndex])return;
 id button=[[self navigationItem]rightBarButtonItem];
 [button setEnabled:0];
 // Fixed executable and arguments. launchd restarts SpringBoard after SIGTERM.
 char *argv[]={"/usr/bin/killall","-TERM","SpringBoard",0};
 char *env[]={"PATH=/usr/bin:/bin",0};
 int pid=0,status=-1;
 if(posix_spawn(&pid,argv[0],0,0,argv,env)!=0||waitpid(pid,&status,0)!=pid||status!=0){
  [button setEnabled:1];alert(@"Studio",@"Could not restart SpringBoard. Your changes are saved.");return;
 }
 pending=0;
 [[self navigationItem]setRightBarButtonItem:0];
}
