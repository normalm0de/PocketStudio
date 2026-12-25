// Pending state lasts for this Settings session, including navigation back to Studio.
extern int posix_spawn(int*, const char*, const void*, const void*,char *const[],char *const[]);
extern int waitpid(int,int*,int);
@interface NSObject (StudioRestart)
- (void)setTintColor:(id)color;
- (void)setEnabled:(BOOL)b;
- (BOOL)saveStudioOptions:(id)d;
- (int)cancelButtonIndex;
@end
static BOOL pending;
static void showRespring(id self){
 if(!pending)return;
 id nav=[self navigationItem];
 id button=[[[C(UIBarButtonItem)alloc]initWithTitle:@"Respring" style:2 target:self action:@selector(confirmStudioRestart:)]autorelease];
 [button setTintColor:chromeColor(.13,.39,.77,1)];
 [nav setRightBarButtonItem:button];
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
