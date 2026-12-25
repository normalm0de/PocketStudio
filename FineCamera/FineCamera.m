#include "Legacy.h"
#include "Studio.h"
#include "../Chrome.h"
#define F(...) [C(NSString) stringWithFormat:__VA_ARGS__]
#define ctl [C(PLCameraController) sharedInstance]
#define color(r,g,b,a) [C(UIColor) colorWithRed:r green:g blue:b alpha:a]
#define dark color(.065,.078,.09,.96)
#define keyColor color(.16,.19,.22,1)
#define accent color(1,.75,.22,1)
#define white color(.98,.98,.98,1)
enum {Speed,Gain,Bias,AE,FX,FY,EX,EY,Temp,Sat,Contrast,WB,Zoom,Timer,Grid,AF};
static float clamp(float x,float a,float b){return x<a?a:x>b?b:x;}
static BOOL available(id v) {
    return [v window] && [v cameraMode]==0 && [[ctl currentDevice] position]==1
        && ![ctl isCapturingVideo] && ![ctl isCapturingPanorama];
}
static id dialImage(BOOL thumb,id fill) {
    float w=thumb?28:7,h=thumb?28:5;
    UIGraphicsBeginImageContextWithOptions((Point){w,h},0,0);
    [fill setFill];
    [[C(UIBezierPath) bezierPathWithRoundedRect:R(0,0,w,h) cornerRadius:h/2] fill];
    if(thumb){
        [dark setFill];
        [[C(UIBezierPath) bezierPathWithRoundedRect:R(13,7,2,14) cornerRadius:1] fill];
    }
    id image=UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return thumb?image:[image stretchableImageWithLeftCapWidth:3 topCapHeight:0];
}
// iOS 6 exposes custom mode only after manual support is enabled.
// The time/gain setters stage a pair. Mode 0 simply freezes autoexposure.
static void exposureLog(id d,const char *phase) {
    if(phase[0]!='w')return;
    Time t=[d exposureDuration];
    syslog(5,"FineCamera: %s mode=%d duration=%lld/%d gain=%.2f",phase,[d exposureMode],t.value,t.scale,[d exposureGain]);
}
static id exposureState(id d) {
    int mode=[d exposureMode];
    return mode==3?@"Manual":mode==0?@"Locked":@"Auto";
}
// Keep the requested pair only for this rear-photo session.
static id manualDevice,activePanel;
@interface NSObject (TypeCheck)
- (BOOL)isKindOfClass:(id)c;
@end
static BOOL fullQuality;
static void (*originalRequest)(id,SEL,id);
static void request(id o,SEL s,id r){
 @try {
  if(fullQuality && [r isKindOfClass:C(AVCaptureStillImageRequest)] && ![r isHDRImage]){
    [r setJpegQuality:1.f];[r setJpegQualitySpecified:1];
  }
 }@catch(id ex){}
 originalRequest(o,s,r);
}
static Time savedTime;
static float savedGain;
static BOOL configureManual(id d,int field,float x) {
    Time t=[d exposureDuration];
    float gain=[d exposureGain];
    if(manualDevice==d){t=savedTime;gain=savedGain;}
    manualDevice=0;
    if(field==Speed || t.value<=0 || t.scale<=0)
        t=(Time){1,field==Speed?(int)roundf(x):30,1,0};
    if(field==Gain)gain=x;
    if(!(gain>=1 && gain<=16))gain=1;
    @try {
        [d setManualExposureSupportEnabled:1];
        if([d isExposureModeSupported:3]){
            if([d exposureMode]==3)[d setExposureMode:0];
            [d setExposureDuration:t];
            [d setExposureGain:gain];
            [d setExposureMode:3];
            exposureLog(d,"applied");
            if([d exposureMode]==3){
                savedTime=t; savedGain=gain; manualDevice=d;
                return 1;
            }
        }
    } @catch(id e) {syslog(4,"FineCamera: manual request rejected");}
    [d setExposureMode:2];
    [d setManualExposureSupportEnabled:0];
    return 0;
}
static void restoreExposure(id c) {
    id d=[c currentDevice];
    if(!manualDevice || d!=manualDevice || [c cameraMode]!=0 || [d position]!=1)return;
    Time t=[d exposureDuration];
    if([d exposureMode]==3 && t.value==savedTime.value && t.scale==savedTime.scale &&
       [d exposureGain]==savedGain)return;
    exposureLog(d,"before restore");
    if(![d lockForConfiguration:0]){syslog(4,"FineCamera: device busy before capture");return;}
    @try {configureManual(d,Gain,savedGain);}
    @finally {[d unlockForConfiguration];}
}
@interface FCPanel:NSObject {
    id host,pro,box,tabs[4],items[4],readout,slider,minus,plus,action;
    int field,delay,remaining;
    BOOL expanded,busy;
    float initialBias,initialSat,initialContrast,initialTemp;
    BOOL baseline;
    int retries;
    id kitButton,kit,run,hud,guide,scope,level,motion,output,session;
    int scopeMode,gridMode,series,bracket,interval,waiting;
    float baseSpeed,beforeDim,dimValue;
    double lastUse,lastFrame,messageUntil;
    BOOL shortcut,showMeter,eco,dimmed,allowDim,monitoring,staged;
}
- (void)layout;
- (void)refresh;
- (void)cancel;
- (void)apply:(float)x op:(int)op;
- (void)suspend:(id)e;
- (float)value;
- (id)label:(float)x;
- (void)checkExposure:(id)sender;
@end
@implementation FCPanel
- (id)targetAt:(Point)pt event:(id)e{
 if(!available(host))return 0;
 id candidates[]={run,kit,box,kitButton,pro};
 for(int i=0;i<5;i++){
  id v=candidates[i];if(!v||[v isHidden]||[v superview]!=host)continue;
  Point local=[v convertPoint:pt fromView:host];
  id hit=[v hitTest:local withEvent:e];
  if(hit)return hit;
 }
 return 0;
}
#include "Scope.inc"
#include "Kit.inc"
- (BOOL)volumeShortcut{
 [self wake];if(!shortcut || !expanded || !available(host) || remaining)return 0;
 if(field==FX||field==FY||field==AF){field=AF;[self apply:0 op:1];return 1;}
 if(field==Speed||field==Gain||field==AE){field=AE;[self apply:0 op:1];return 1;}
 return 0;
}
- (id)button:(id)parent title:(id)name tag:(int)n rect:(Rect)r {
    id b=[C(UIButton) buttonWithType:0];
    [b setFrame:r]; [b setTag:n]; [b setTitle:name forState:0];
    [b setTitleColor:white forState:0]; [b setTitleColor:accent forState:1];
    chrome(b);
    [[b titleLabel] setFont:[C(UIFont) boldSystemFontOfSize:n==40||n==41?22:12]];

    [[b titleLabel]setShadowColor:color(0,0,0,1)];[[b titleLabel]setShadowOffset:(Point){0,-1}];
    [b addTarget:self action:@selector(pressed:) forControlEvents:64];
    [parent addSubview:b]; return b;
}
- (void)attach:(id)v {
    host=v; delay=3;
    [[C(NSNotificationCenter) defaultCenter] addObserver:self selector:@selector(suspend:)
        name:@"UIApplicationWillResignActiveNotification" object:0];
    #include "KitUI.inc"
    pro=[self button:v title:@"PRO" tag:1 rect:R(8,54,55,34)];

    box=[[[C(UIView) alloc] initWithFrame:R(8,235,304,169)] autorelease];
    [box setBackgroundColor:dark]; [[box layer] setCornerRadius:10];
    [box setHidden:1]; [host addSubview:box];
    id titles[]={@"Exposure",@"Points",@"Color",@"Tools"};
    for(int i=0;i<4;i++){
        tabs[i]=[self button:box title:titles[i] tag:10+i rect:R(6+74*i,6,70,30)];
        items[i]=[self button:box title:@"" tag:20+i rect:R(6+74*i,40,70,30)];
    }
    readout=[[[C(UILabel) alloc] initWithFrame:R(5,72,294,21)] autorelease];
    [readout setBackgroundColor:color(0,0,0,0)]; [readout setTextColor:white];
    [readout setFont:[C(UIFont) boldSystemFontOfSize:13]]; [readout setTextAlignment:1];
    [box addSubview:readout];
    minus=[self button:box title:@"−" tag:40 rect:R(6,94,40,34)];
    plus=[self button:box title:@"+" tag:41 rect:R(258,94,40,34)];
    slider=[[[C(UISlider) alloc] initWithFrame:R(54,94,196,34)] autorelease];
    [slider setContinuous:1];
    [slider setThumbImage:dialImage(1,white) forState:0];
    [slider setThumbImage:dialImage(1,accent) forState:1];
    [slider setMinimumTrackImage:dialImage(0,accent) forState:0];
    [slider setMaximumTrackImage:dialImage(0,color(.36,.39,.42,1)) forState:0];
    [slider addTarget:self action:@selector(drag:) forControlEvents:4096];
    [slider addTarget:self action:@selector(finish:) forControlEvents:64|128];
    [box addSubview:slider];
    [self button:box title:@"Reset all" tag:30 rect:R(6,133,78,30)];
    action=[self button:box title:@"Auto" tag:31 rect:R(88,133,132,30)];
    [self button:box title:@"Done" tag:32 rect:R(224,133,74,30)];
    syslog(5,"FineCamera: controls attached");
}
- (void)layout {
    if(busy || !pro || !box) return;
    busy=1;
    @try {
        Rect r=[host bounds];
        BOOL ok=available(host) && r.w>=310 && r.h>=300;
        if(!ok){if([host cameraMode]!=0 || [[ctl currentDevice] position]!=1)manualDevice=0; expanded=0; [self cancel];}
        [kitButton setHidden:!ok||series];[pro setHidden:!ok||series];
        if(!ok && monitoring)[self suspend:0];
        if(!ok){[kit setHidden:1];[hud setHidden:1];[guide setHidden:1];[level setHidden:1];}
        if(ok){[self beginMeter];[guide setFrame:R(0,44,r.w,r.h-114)];[kit setFrame:R((r.w-304)/2,r.h-279,304,205)];} [box setHidden:!expanded];
        if(ok) {
            [box setFrame:R((r.w-304)/2,r.h-239,304,169)];
            // Keep both launchers above native overlays, with the active panel last.
            id top=series?run:![kit isHidden]?kit:expanded?box:pro;
            if([[host subviews] lastObject]!=top){
             [host bringSubviewToFront:guide];[host bringSubviewToFront:scope];
             [host bringSubviewToFront:hud];[host bringSubviewToFront:level];
             [host bringSubviewToFront:kitButton];[host bringSubviewToFront:pro];
            }
            [pro setSelected:expanded];[kitButton setSelected:![kit isHidden]];
            if([[host subviews] lastObject]!=top)[host bringSubviewToFront:top];
        }
    } @finally {busy=0;}
}
- (float)value {
    id d=[ctl currentDevice];
    switch(field){
        case Speed:{Time t=[d exposureDuration]; return t.value>0 && t.scale>0?(float)t.scale/(int)t.value:30;}
        case Gain:return [d exposureGain];
        case Bias:return [d autoExposureBias];
        case FX:return [d focusPointOfInterest].x;
        case FY:return [d focusPointOfInterest].y;
        case EX:return [d exposurePointOfInterest].x;
        case EY:return [d exposurePointOfInterest].y;
        case Temp:return [d whiteBalanceTemperature];
        case Sat:return [d saturation];
        case Contrast:return [d contrast];
        case Zoom:return [ctl zoomFactor];
        case Timer:return delay;
        default:return 0;
    }
}
- (float)low {return field==Speed?30:field==Gain||field==Timer?1:field==Contrast?-1:field==Zoom?[ctl minimumZoomFactor]:0;}
- (float)high {return field==Speed?4000:field==Gain?16:field==Timer?30:field==Zoom?[ctl maximumZoomFactor]:1;}
- (id)label:(float)x {
    switch(field){
        case Speed:return F(@"Shutter   1/%.0f s",x);
        case Gain:return F(@"Sensor gain   %.2f×",x);
        case Bias:return F(@"Auto exposure bias   %.2f",x);
        case FX:case FY:case EX:case EY:return F(@"%@   %@    %.0f%%",field<EX?@"Focus":@"Metering",field%2?@"Y":@"X",x*100);
        case Temp:return F(@"White balance   %.2f",x);
        case Sat:return F(@"Saturation   %.2f",x);
        case Contrast:return F(@"Contrast   %+.2f",x);
        case Zoom:return F(@"Digital zoom   %.2f×",x);
        case Timer:return F(@"Self-timer   %.0f s",x);
        case AF:return [[ctl currentDevice] focusMode]==0?@"Focus locked":@"Autofocus";
        case AE:return F(@"Exposure   ·   %@",exposureState([ctl currentDevice]));
        case WB:return [[ctl currentDevice] whiteBalanceMode]==0?@"White balance locked":@"Auto white balance";
        default:return [host gridIsOn]?@"Grid on":@"Grid off";
    }
}
- (void)refresh {
    id d=[ctl currentDevice];
    if(!d) return;
    id names[]={@"Shutter",@"Gain",@"Bias",@"AE lock",@"Focus X",@"Focus Y",@"Meter X",@"Meter Y",@"Temp",@"Sat",@"Contrast",@"WB lock",@"Zoom",@"Timer",@"Grid",@"AF lock"};
    for(int i=0;i<4;i++){
        [tabs[i] setSelected:i==field/4]; [items[i] setSelected:i==field%4];
        [tabs[i] setTitleColor:white forState:0];
        [items[i] setTitle:names[field/4*4+i] forState:0];
        [items[i] setTitleColor:white forState:0];
    }
    BOOL toggle=field==AE||field==AF||field==WB||field==Grid;
    [minus setHidden:toggle];[plus setHidden:toggle];[slider setHidden:toggle];
    float v=[self value],lo=[self low],hi=[self high];
    if(hi>lo && !toggle){
        float x=clamp(v,lo,hi);
        [slider setValue:field<=Gain?log2f(x/lo)/log2f(hi/lo):(x-lo)/(hi-lo)];
        [slider setAccessibilityLabel:names[field]];
    }
    id text=[self label:v];
    if(field<=Gain)text=F(@"%@   ·   %@",text,exposureState(d));
    [readout setText:text];
    id name=@"Auto exposure";
    if(field==Timer) name=remaining?@"Cancel timer":@"Start timer";
    else if(field==Grid)name=[host gridIsOn]?@"Hide grid":@"Show grid";
    else if(field==Zoom)name=@"Reset zoom";
    else if(field==AF||field==FX||field==FY)name=[d focusMode]==0?@"Autofocus":@"Lock focus";
    else if(field==AE||field==EX||field==EY)name=[d exposureMode]==0?@"Auto exposure":@"Lock exposure";
    else if(field==WB||field==Temp)name=[d whiteBalanceMode]==0?@"Auto WB":@"Lock WB";
    else if(field==Sat||field==Contrast)name=@"Reset color";
    [action setTitle:name forState:0];[action setTitleColor:accent forState:0];
}
// op 0 adjusts a value, 1 runs the contextual action, 2 restores defaults.
- (void)apply:(float)x op:(int)op {
    if(!available(host) || [host hasInFlightCaptures]){[readout setText:@"Camera busy"];return;}
    id d=[ctl currentDevice];
    if (op!=2 && field==Timer){delay=(int)roundf(x);[self refresh];return;}
    if (op!=2 && field==Grid){[host setGridIsOn:![host gridIsOn]];[self refresh];return;}
    if (op!=2 && field==Zoom){
        if(![ctl supportsZoom]){[readout setText:@"Zoom unavailable"];return;}
        [host _setZoomFactor:op?[ctl minimumZoomFactor]:x]; [self refresh];return;
    }
    if(![d lockForConfiguration:0]){[readout setText:@"Camera busy · try again"];return;}
    if(op==2 || field==Bias || field==AE || field==EX || field==EY || (op==1 && field<=Gain))
        manualDevice=0;
    BOOL ok=1;
    @try {
        if(op==2){
            [d setExposureMode:2];
            [d setManualExposureSupportEnabled:0];
            [d setAutoExposureBias:initialBias];
            [d setWhiteBalanceTemperature:initialTemp];
            [d setContrast:initialContrast]; [d setSaturation:initialSat];
            if([d isExposurePointOfInterestSupported])[d setExposurePointOfInterest:(Point){.5,.5}];
            if([d isFocusPointOfInterestSupported])[d setFocusPointOfInterest:(Point){.5,.5}];
            [d setExposureMode:2];[d setFocusMode:2];[d setWhiteBalanceMode:2];
        } else if(op) {
            if(field==FX||field==FY||field==AF){
                int mode=[d focusMode]==0?2:0;
                if([d isFocusModeSupported:mode])[d setFocusMode:mode];else ok=0;
            } else if(field==WB||field==Temp){
                int mode=[d whiteBalanceMode]==0?2:0;
                if([d isWhiteBalanceModeSupported:mode])[d setWhiteBalanceMode:mode];else ok=0;
            } else if(field==Sat||field==Contrast){
                [d setContrast:initialContrast];[d setSaturation:initialSat];
            } else {
                int mode=(field==AE||field==EX||field==EY) && [d exposureMode]!=0?0:2;
                [d setExposureMode:mode];
                [d setManualExposureSupportEnabled:0];
                if(mode==2)[d setAutoExposureBias:initialBias];
            }
        } else switch(field){
            case Speed:case Gain:
                ok=configureManual(d,field,x);
                break;
            case Bias:
                [d setExposureMode:2];[d setManualExposureSupportEnabled:0];[d setAutoExposureBias:x];break;
            case FX:case FY:{
                if(![d isFocusPointOfInterestSupported]){ok=0;break;}
                Point p=[d focusPointOfInterest];if(field==FX)p.x=x;else p.y=x;
                [d setFocusPointOfInterest:p];[d setFocusMode:1];break;}
            case EX:case EY:{
                if(![d isExposurePointOfInterestSupported]){ok=0;break;}
                Point p=[d exposurePointOfInterest];if(field==EX)p.x=x;else p.y=x;
                [d setExposureMode:2];[d setManualExposureSupportEnabled:0];[d setExposurePointOfInterest:p];[d setExposureMode:2];break;}
            case Temp:[d setWhiteBalanceMode:0];[d setWhiteBalanceTemperature:x];break;
            case Sat:[d setSaturation:x];break;
            case Contrast:[d setContrast:x];break;
        }
    } @catch(id e){ok=0;}
    @finally{[d unlockForConfiguration];}
    if(!op && field<=Gain && ok && manualDevice){
        retries=0;
        [C(NSObject) cancelPreviousPerformRequestsWithTarget:self selector:@selector(checkExposure:) object:0];
        [self performSelector:@selector(checkExposure:) withObject:0 afterDelay:.2];
    }
    if(op==2){
        delay=3;
        if([ctl supportsZoom])[host _setZoomFactor:[ctl minimumZoomFactor]];
        [host setGridIsOn:0];
    }
    [self refresh];
    if(!ok)[readout setText:@"Setting unavailable in this mode"];
}
// Restore interrupted manual exposure during preview, not only at the shutter.
// Stop on an explicit auto request, a session change or persistent rejection.
- (void)checkExposure:(id)sender {
    @try {
        if(!manualDevice || [ctl currentDevice]!=manualDevice || !available(host) ||
           [[C(UIApplication) sharedApplication] applicationState]!=0)return;
        Time actual=[manualDevice exposureDuration];
        BOOL drift=actual.scale<=0 || actual.value<=0 || actual.value*savedTime.scale!=actual.scale*savedTime.value || [manualDevice exposureGain]!=savedGain;
        if(![host hasInFlightCaptures] && ![host irisIsClosed] && ([manualDevice exposureMode]!=3||drift)){
            if(retries>=3){
                manualDevice=0;
                [readout setText:@"Exposure reset · reselect shutter"];
                syslog(4,"FineCamera: repeated automatic overrides");
                return;
            }
            retries++;
            syslog(5,"FineCamera: preview restore %d",retries);
            restoreExposure(ctl);
            if(expanded && field<=Gain && !remaining)[self refresh];
        }
        if(manualDevice)[self performSelector:@selector(checkExposure:) withObject:0 afterDelay:.25];
    } @catch(id e){syslog(4,"FineCamera: preview monitor stopped");}
}
- (void)cancel {
    if(remaining){[C(NSObject) cancelPreviousPerformRequestsWithTarget:self selector:@selector(tick:) object:0];remaining=0;}
}
- (void)suspend:(id)notification {
    if(activePanel==self)activePanel=0;
    fullQuality=0;monitoring=0;[self wake];[self stopSeries];[self stopScope];
    [motion stopDeviceMotionUpdates];[motion release];motion=0;
    [hud setHidden:1];[kit setHidden:1];[level setHidden:1];[guide setHidden:1];gridMode=0;
    manualDevice=0; [self cancel];
    [C(NSObject) cancelPreviousPerformRequestsWithTarget:self];
    expanded=0; [box setHidden:1];
}
- (void)dealloc {
    if(activePanel==self)activePanel=0;
    [[C(NSNotificationCenter) defaultCenter] removeObserver:self];
    [super dealloc];
}
- (void)tick:(id)sender {
    @try {
        if(!remaining)return;
        if(!expanded || [box isHidden] || !available(host) || [[C(UIApplication) sharedApplication] applicationState]!=0 || [host irisIsClosed] || [host hasInFlightCaptures]){
            [self cancel];[self refresh];return;
        }
        if(--remaining){
            [readout setText:F(@"Photo in %d s",remaining)];
            [self performSelector:@selector(tick:) withObject:0 afterDelay:1];
        }else{
            [self refresh];
            if([ctl canCapturePhoto])[host _shutterButtonClicked];
            else [readout setText:@"Camera busy · timer cancelled"];
        }
    } @catch(id e){[self cancel];[readout setText:@"Timer unavailable"];}
}
- (void)pressed:(id)b {
    @try {
        int n=[b tag];[self wake];
        if(n==30){[self stopScope];gridMode=0;[guide setHidden:1];}
        if(n==99){[self stopSeries];return;}
        if(series)return;
        if((n==2||n>=50)&&available(host)){
         [self cancel];if(!baseline){id d=[ctl currentDevice];initialBias=[d autoExposureBias];initialTemp=[d whiteBalanceTemperature];initialSat=[d saturation];initialContrast=[d contrast];baseline=1;}
         [self kitAction:n];return;}
        [kit setHidden:1];
        BOOL running=remaining>0; [self cancel];
        if(n==32 || (n==1 && expanded)){expanded=0;[self layout];return;}
        if(!available(host))return;
        if(n==1){
            id d=[ctl currentDevice];
            if(!baseline){
                initialBias=[d autoExposureBias];initialTemp=[d whiteBalanceTemperature];
                initialSat=[d saturation];initialContrast=[d contrast];baseline=1;
            }
            expanded=1;[self layout];
        }else if(n>=10 && n<=13)field=(n-10)*4;
        else if(n>=20 && n<=23)field=field/4*4+n-20;
        else if(n==31 && field==Timer){
            if(!running){remaining=delay+1;[self refresh];[self tick:0];return;}
        }else if(n==30||n==31){[self apply:0 op:n==30?2:1];return;}
        else if(n==40||n==41){
            float step=field==Speed||field==Timer?1:field==Gain?.05f:.01f;
            float x=[self value]+(n==41?step:-step);
            [self apply:clamp(x,[self low],[self high]) op:0];return;
        }
        [self refresh];
    } @catch(id e){[readout setText:@"Control unavailable"];}
}
- (float)selection {
    float t=[slider value],lo=[self low],hi=[self high];
    float v=field<=Gain?lo*exp2f(t*log2f(hi/lo)):lo+t*(hi-lo);
    return clamp((field==Speed||field==Timer)?roundf(v):roundf(v*100)/100,lo,hi);
}
- (void)drag:(id)s {
    @try{[self cancel];[readout setText:[self label:[self selection]]];}@catch(id e){}
}
- (void)finish:(id)s {
    @try{[self apply:[self selection] op:0];}@catch(id e){[readout setText:@"Setting unavailable"];}
}
@end

static void (*sendEvent)(id,SEL,id);
static void activity(id app,SEL sel,id event){
 if(activePanel)[activePanel wake];
 sendEvent(app,sel,event);
}
static char key;
static id (*nativeHit)(id,SEL,Point,id);
static id cameraHit(id view,SEL s,Point p,id e){
 FCPanel *panel=objc_getAssociatedObject(view,&key);
 id hit=[panel targetAt:p event:e];
 return hit?:nativeHit(view,s,p,e);
}
static void (*oldLayout)(id,SEL);
static void refreshView(id view) {
    @try {
        FCPanel *p=objc_getAssociatedObject(view,&key);
        if(!p && [view window]){
            p=[[FCPanel new] autorelease];
            objc_setAssociatedObject(view,&key,p,1);
            [p attach:view];
        }
        [p layout];
    } @catch(id e){syslog(4,"FineCamera: layout unavailable");}
}
static void (*oldPreview)(id,SEL,id),(*oldPhoto)(id,SEL,id),(*oldStop)(id,SEL,id);
static void (*oldMove)(id,SEL);
static void layout(id view,SEL cmd) {
    oldLayout(view,cmd);
    refreshView(view);
}
static void preview(id view,SEL cmd,id c) {
    oldPreview(view,cmd,c);
    refreshView(view);
    [objc_getAssociatedObject(view,&key) beginMeter];
}
static void move(id view,SEL cmd) {
    oldMove(view,cmd);
    if(![view window])[objc_getAssociatedObject(view,&key) suspend:0];
}
static void stop(id view,SEL cmd,id c) {
    [objc_getAssociatedObject(view,&key) suspend:0];
    oldStop(view,cmd,c);
}
static void photo(id view,SEL cmd,id c) {
    FCPanel *panel=objc_getAssociatedObject(view,&key);
    [panel cancel];
    @try {if([[c currentDevice] position]==1)exposureLog([c currentDevice],"will capture");} @catch(id e){}
    oldPhoto(view,cmd,c);
}
static void (*oldShutter)(id,SEL),(*oldCapture)(id,SEL);
static void (*oldDown)(id,SEL),(*oldUp)(id,SEL);
static id consumed;
static void down(id v,SEL s){
 if([objc_getAssociatedObject(v,&key) volumeShortcut]){consumed=v;return;}consumed=0;oldDown(v,s);
}
static void up(id v,SEL s){if(consumed==v){consumed=0;return;}oldUp(v,s);}
static void shutter(id view,SEL cmd) {
    [objc_getAssociatedObject(view,&key) wake];
    @try {if(manualDevice && available(view))restoreExposure(ctl);}
    @catch(id e){syslog(4,"FineCamera: shutter check failed");}
    oldShutter(view,cmd);
}
static void capture(id c,SEL cmd) {
    @try {if(manualDevice)restoreExposure(c);}
    @catch(id e){syslog(4,"FineCamera: capture check failed");}
    oldCapture(c,cmd);
}
static int matches(const char *name,const char *expected) {
    char b[64]={0};unsigned size=sizeof b;
    return !sysctlbyname(name,b,&size,0,0)&&size<sizeof b&&!strcmp(b,expected);
}

__attribute__((constructor)) static void loadPanel(void) {
 if(!enabled(@"FineCamera",1))return;
    if(!matches("hw.machine","iPhone4,1")||!matches("kern.osversion","10B329"))return;
    id cls=C(PLCameraView);
    if(!cls||!C(PLCameraController))return;
    void *m=class_getInstanceMethod(cls,@selector(layoutSubviews));
    if(!m||strcmp(method_getTypeEncoding(m),"v8@0:4"))return;
    void *a=class_getInstanceMethod(cls,@selector(cameraControllerPreviewDidStart:));
    void *b=class_getInstanceMethod(cls,@selector(cameraControllerWillTakePhoto:));
    void *c=class_getInstanceMethod(cls,@selector(cameraControllerWillStopSession:));
    void *d=class_getInstanceMethod(cls,@selector(didMoveToWindow));
    if(!a||!b||!c||!d||strcmp(method_getTypeEncoding(a),"v12@0:4@8")||
       strcmp(method_getTypeEncoding(b),"v12@0:4@8")||strcmp(method_getTypeEncoding(c),"v12@0:4@8")||
       strcmp(method_getTypeEncoding(d),"v8@0:4"))return;
    void *sh=class_getInstanceMethod(cls,@selector(_shutterButtonClicked));
    void *cap=class_getInstanceMethod(C(PLCameraController),@selector(capturePhoto));
    if(!sh||!cap||strcmp(method_getTypeEncoding(sh),"v8@0:4")||strcmp(method_getTypeEncoding(cap),"v8@0:4"))return;
    void *dn=class_getInstanceMethod(cls,@selector(_handleVolumeButtonDown)),*upm=class_getInstanceMethod(cls,@selector(_handleVolumeButtonUp));
    if(dn&&upm){oldDown=method_setImplementation(dn,down);oldUp=method_setImplementation(upm,up);}
    void *rq=class_getInstanceMethod(C(AVCaptureStillImageOutput),@selector(configureAndInitiateCopyStillImageForRequest:));
    if(rq&&!strcmp(method_getTypeEncoding(rq),"v12@0:4@8"))originalRequest=method_setImplementation(rq,request);
    void *events=class_getInstanceMethod(C(UIApplication),@selector(sendEvent:));
    if(events && !strcmp(method_getTypeEncoding(events),"v12@0:4@8"))sendEvent=method_setImplementation(events,activity);
    oldShutter=method_setImplementation(sh,shutter);
    oldCapture=method_setImplementation(cap,capture);
    oldPreview=method_setImplementation(a,preview);
    oldPhoto=method_setImplementation(b,photo);
    oldStop=method_setImplementation(c,stop);
    oldMove=method_setImplementation(d,move);
    oldLayout=method_setImplementation(m,layout);
    void *hit=class_getInstanceMethod(cls,@selector(hitTest:withEvent:));
    if(hit&&!strcmp(method_getTypeEncoding(hit),"@20@0:4{CGPoint=ff}8@16"))nativeHit=method_setImplementation(hit,cameraHit);
    syslog(5,"FineCamera: loaded 1.2.0");
}
