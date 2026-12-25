- (void)wake {
 lastUse=CFAbsoluteTimeGetCurrent();
 if(dimmed){id s=[C(UIScreen)mainScreen];if([s brightness]==dimValue)[s setBrightness:beforeDim];dimmed=0;}
}
- (void)meter:(id)x {
 if(!monitoring)return;
 @try {
 if(!available(host)||[[C(UIApplication)sharedApplication]applicationState]!=0){[self suspend:0];return;}
 id d=[ctl currentDevice];
 Time t=[d exposureDuration];float gain=[d exposureGain];
 double now=CFAbsoluteTimeGetCurrent();
 if(allowDim && !dimmed && !remaining && !series && now-lastUse>60){
 id s=[C(UIScreen)mainScreen];beforeDim=[s brightness];
 if(beforeDim>.24f){[s setBrightness:.22f];dimValue=[s brightness];dimmed=1;}
 }
 if(motion && [motion deviceMotion]){
 Gravity g=[[motion deviceMotion]gravity];
 [level setText:F(@"Roll  %+.1f°",__builtin_atan2(g.x,-g.y)*57.29578)];
 }
 if(!showMeter && !series && now>=messageUntil)[hud setHidden:1];
 if(showMeter && now>=messageUntil && !series && t.value>0 && t.scale>0){
 [hud setText:F(@"1/%.0f   ~ISO %.0f   %@%@",(double)t.scale/t.value,gain*50,manualDevice?@"M":exposureState(d),eco?@"  ECO":@"")];}
 [self performSelector:@selector(meter:) withObject:0 afterDelay:eco?1.5:.5];
 }@catch(id e){monitoring=0;}
}
- (void)beginMeter {
 if(monitoring||!available(host))return;
 monitoring=1;fullQuality=enabled(@"Max JPEG request",0);
 id still=[ctl imageOutput];
 if([still respondsToSelector:@selector(isRawCaptureSupported)])syslog(5,"FineCamera: RAW support %d, full quality request %d",[still isRawCaptureSupported],fullQuality);
 eco=enabled(@"Power saver",0);allowDim=enabled(@"Dim after 60 s",0);
 showMeter=enabled(@"Camera readout",1);shortcut=enabled(@"Volume shortcut",0);
 if(allowDim)activePanel=self;
 [self wake];[hud setHidden:!showMeter];[self performSelector:@selector(meter:) withObject:0 afterDelay:.45];
}
- (void)message:(id)name{
 [hud setHidden:0];[hud setText:name];messageUntil=CFAbsoluteTimeGetCurrent()+3;
}
- (void)guides {
 gridMode=(gridMode+1)%4;
 [guide setHidden:!gridMode];if(!gridMode)return;
 Rect r=[guide bounds];if(!r.w||!r.h)return;
 UIGraphicsBeginImageContextWithOptions((Point){r.w,r.h},0,0);
 [color(1,1,1,.7)setFill];
 float offset=gridMode==1?1.f/3:.382f;
 for(int i=0;i<2;i++){
 float k=i?1-offset:offset;
 if(gridMode==3){float side=r.h<r.w?r.h:r.w;
 UIRectFill(R((r.w-side)/2,(r.h-side)/2+i*(side-1),side,1));
 UIRectFill(R((r.w-side)/2+i*(side-1),(r.h-side)/2,1,side));}
 else {UIRectFill(R(roundf(k*r.w),0,.5,r.h));UIRectFill(R(0,roundf(k*r.h),r.w,.5));}
 }
 [guide setImage:UIGraphicsGetImageFromCurrentImageContext()];UIGraphicsEndImageContext();
}
- (void)stopSeries {
 [C(NSObject)cancelPreviousPerformRequestsWithTarget:self selector:@selector(sequence:) object:0];
 if(bracket && series && manualDevice && available(host)){
 field=Speed;[self apply:baseSpeed op:0];}
 series=bracket=0;[run setHidden:1];[hud setHidden:!showMeter];
}
- (void)sequence:(id)x{
 @try{
 if(!series)return;
 if(!available(host)||[[C(UIApplication)sharedApplication]applicationState]!=0 || [host irisIsClosed]){[self stopSeries];return;}
 if([host hasInFlightCaptures]||![ctl canCapturePhoto]||![ctl imageWriterQueueIsAvailable]){
 if(++waiting>15){[self stopSeries];return;}
 [self performSelector:@selector(sequence:) withObject:0 afterDelay:.25];return;
 }
 waiting=0;
 if(series==1){[self stopSeries];[self message:@"Sequence complete"];return;}
 if(bracket&&!staged){
 int i=bracket+1-series;
 field=Speed;[self apply:baseSpeed*exp2f(bracket/2-i) op:0];
 if(!manualDevice){[self stopSeries];return;}
 staged=1;[self performSelector:@selector(sequence:) withObject:0 afterDelay:.65];return;
 }
 if(bracket&&(!manualDevice||[manualDevice exposureMode]!=3)){[self stopSeries];return;}
 [self message:F(@"Sequence   ·   %d left",series-1)];
 series--;staged=0;[host _shutterButtonClicked];
 [self performSelector:@selector(sequence:) withObject:0 afterDelay:bracket?1.25:interval];
 }@catch(id ex){[self stopSeries];}
}
- (void)kitAction:(int)n {
 [self wake];
 if(n==99){[self stopSeries];return;}
 if(n==2){BOOL opening=[kit isHidden];expanded=0;[box setHidden:1];[kit setHidden:!opening];[self layout];syslog(5,"FineCamera: Kit visible=%d",![kit isHidden]);return;}
 [kit setHidden:1];[kitButton setSelected:0];
 id d=[ctl currentDevice];
 if(n>=50&&n<=53){[self scopeMode:n-49];return;}
 if(n==54){[self guides];return;}
 if(n==55){
 if(motion){[motion stopDeviceMotionUpdates];[motion release];motion=0;[level setHidden:1];return;}
 if(!C(CMMotionManager))dlopen("/System/Library/Frameworks/CoreMotion.framework/CoreMotion",1);
 motion=[C(CMMotionManager)new];
 if(![motion isDeviceMotionAvailable]){[motion release];motion=0;[self message:@"Motion unavailable"];return;}
 [motion setDeviceMotionUpdateInterval:.25];[motion startDeviceMotionUpdates];[level setHidden:0];return;
 }
 if(n==56){field=Sat;[self apply:[d saturation]>.01?0:initialSat op:0];[self message:[d saturation]<.01?@"Monochrome":@"Color"];return;}
 if(n==57){field=AF;[self apply:0 op:1];[self message:[self label:0]];return;}
 if(n>=58&&n<=60){
 int speeds[]={250,60,30};float gains[]={1,3,6};
 field=Speed;[self apply:speeds[n-58] op:0];field=Gain;[self apply:gains[n-58] op:0];return;
 }
 if(n==61||n==62){
 id prefs=[C(NSUserDefaults)standardUserDefaults];int keys[]={Speed,Gain,Sat,Contrast,Temp};
 for(int i=0;i<5;i++){
 field=keys[i];id k=F(@"PocketStudio.%d",field);
 if(n==61)[prefs setFloat:[self value] forKey:k];else if([prefs objectForKey:k])[self apply:[prefs floatForKey:k] op:0];else{[self message:@"Save a preset first"];return;}
 }
 [self message:n==61?@"Preset saved":@"Preset recalled"];return;}
 if(n==63){interval=interval==5?10:interval==10?30:5;[self message:F(@"Interval   %d s",interval)];return;}
 if(n==64||n==65||n==66){
 if(n!=66 && !manualDevice){[self message:@"Choose manual shutter first"];return;}
 baseSpeed=savedTime.scale;bracket=n==64?3:n==65?5:0;
 if(bracket && (baseSpeed<(bracket==3?60:120)||baseSpeed>(bracket==3?2000:1000))){bracket=0;[self message:@"Choose 1/120 to 1/1000"];return;}
 [self stopScope];series=(bracket?:10)+1;waiting=staged=0;[run setHidden:0];[self sequence:0];return;}
 if(n==67){[self stopScope];[self message:@"Preview analysis off"];return;}
 if(n==68){field=Speed;[self apply:125 op:0];field=Gain;[self apply:2 op:0];return;}
}
