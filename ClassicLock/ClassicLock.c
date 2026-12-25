// SpringBoard, iPhone4,1, 10B329. All method signatures checked at load time.
typedef void *Obj;
typedef void *Sel;
typedef signed char Bool;
typedef void (*IMP)(void);
typedef void (*Action)(Obj,Sel);
typedef Bool (*Query)(Obj,Sel);
typedef void (*Event)(Obj,Sel,Obj);
typedef void (*Setter)(Obj,Sel,Bool);
extern Obj objc_getClass(const char *);
extern Sel sel_registerName(const char *);
extern Obj class_getInstanceMethod(Obj,Sel);
extern const char *method_getTypeEncoding(Obj);
extern IMP method_setImplementation(Obj,IMP);
extern Obj class_getInstanceVariable(Obj,const char *);
extern Obj object_getIvar(Obj,Obj);
extern void objc_msgSend(void);
extern int sysctlbyname(const char *,void *,unsigned *,void *,unsigned);
extern int strcmp(const char *,const char *);
extern void syslog(int,const char *,...);
#ifndef MOCK
#define send(T) ((T)objc_msgSend)
#define S(x) sel_registerName(x)
#define obj(o,x) send(Obj(*)(Obj,Sel))(o,S(x))
#define yes(o,x) send(Query)(o,S(x))
#define call(o,x) send(Action)(o,S(x))
#define integer(o,x) send(unsigned(*)(Obj,Sel))(o,S(x))
#endif
static Query originalAllowed,originalDouble;
static Action originalShow,originalHide,originalDealloc;
static Setter originalGrabber;
static Obj grabberIvar,shownView;
static int insideDouble;

static Bool allowed(Obj app,Sel s) {
    return shownView && originalAllowed(app,s);
}
static Bool doubleHome(Obj controller,Sel s) {
    ++insideDouble;
    Bool result=originalDouble(controller,s);
    --insideDouble;
    return result;
}
static void show(Obj view,Sel s) {
    originalShow(view,s);
    if (insideDouble && yes(view,"isShowingMediaControls")) {
        shownView=view;
        call(view,"updateLockBarLabel");
    }
}
static void hide(Obj view,Sel s) {
    int refresh=(view==shownView);
    if (refresh) shownView=0;
    originalHide(view,s);
    if (refresh) call(view,"updateLockBarLabel");
}
static void teardown(Obj view,Sel s) {
    if (shownView==view) shownView=0;
    originalDealloc(view,s);
}
#ifndef MOCK
typedef struct { float x,y,width,height; } Rect;
extern void objc_msgSend_stret(Rect *,Obj,Sel);
static Obj cameraArt(void) {
    static Obj artwork;
    if (!artwork) {
        Obj path=send(Obj(*)(Obj,Sel,const char *))(objc_getClass("NSString"),
            S("stringWithUTF8String:"),"/Library/Application Support/ClassicLock/Camera@2x.png");
        Obj image=send(Obj(*)(Obj,Sel,Obj))(objc_getClass("UIImage"),S("imageWithContentsOfFile:"),path);
        artwork=obj(image,"retain");
    }
    return artwork;
}
static void grabber(Obj bar,Sel s,Bool visible) {
    originalGrabber(bar,s,visible);
    if (!visible) return;
    Obj icon=object_getIvar(bar,grabberIvar);
    Obj gestures=obj(icon,"gestureRecognizers");
    Obj pan=objc_getClass("UIPanGestureRecognizer");
    for(unsigned i=0;i<integer(gestures,"count");i++) {
        Obj g=send(Obj(*)(Obj,Sel,unsigned))(gestures,S("objectAtIndex:"),i);
        if (send(Bool(*)(Obj,Sel,Obj))(g,S("isKindOfClass:"),pan))
            send(Setter)(g,S("setEnabled:"),0);
    }
    // Position a 52-point button with a 10-point gap and 20-point outer inset.
    // Only change the well in the double-Home state. SpringBoard restores its
    // default width itself whenever it hides the camera shortcut.
    Obj art=cameraArt();
    if (!art || !icon || !send(Bool(*)(Obj,Sel,Sel))(icon,S("respondsToSelector:"),S("setImage:"))) return;
    Rect frame;
    objc_msgSend_stret(&frame,icon,S("frame"));
    frame.x=248.0f;
    frame.y+=(frame.height-52.0f)*0.5f;
    frame.width=frame.height=52.0f;
    send(Event)(icon,S("setImage:"),art);
    send(void(*)(Obj,Sel,Rect))(icon,S("setFrame:"),frame);
    send(void(*)(Obj,Sel,float))(bar,S("setKnobWellWidth:"),218.0f);
}
#endif
static void tap(Obj controller,Sel s,Obj gesture) {
    Obj view=shownView;
    if (!view || integer(gesture,"state")!=3 || !yes(controller,"isLockedAndUndimmed")
        || yes(controller,"cameraIsActive") || obj(controller,"awayView")!=view
        || !yes(view,"isShowingMediaControls")) return;
    Obj app=obj(objc_getClass("UIApplication"),"sharedApplication");
    if (!originalAllowed(app,S("canShowLockScreenCameraGrabber"))) return;
    // Use SpringBoard's restricted camera session, never launch the unlocked app.
    // Run the same preparation and upward completion as a completed camera swipe.
    call(controller,"_prewarmCamera");
    call(controller,"_setupCameraSlideUpAnimation");
    send(void(*)(Obj,Sel,float))(controller,S("_handleCameraPanGestureEndedWithVelocity:"),-500.0f);
}
#ifndef MOCK
static int matches(const char *key,const char *expected) {
    char buf[64]={0}; unsigned n=sizeof(buf);
    return !sysctlbyname(key,buf,&n,0,0) && n<sizeof(buf) && !strcmp(buf,expected);
}
static Obj method(Obj cls,const char *name,const char *type) {
    Obj m=class_getInstanceMethod(cls,S(name));
    if (!m) return 0;
    const char *actual=method_getTypeEncoding(m);
    return actual && !strcmp(actual,type) ? m : 0;
}
__attribute__((constructor)) static void install(void) {
#ifndef MOCK
    Obj str=objc_getClass("NSString");
    Obj path=send(Obj(*)(Obj,Sel,const char*))(str,S("stringWithUTF8String:"),"/var/mobile/Library/Preferences/local.alex.studio.plist");
    Obj key=send(Obj(*)(Obj,Sel,const char*))(str,S("stringWithUTF8String:"),"ClassicLock");
    Obj prefs=send(Obj(*)(Obj,Sel,Obj))(objc_getClass("NSDictionary"),S("dictionaryWithContentsOfFile:"),path);
    Obj option=send(Obj(*)(Obj,Sel,Obj))(prefs,S("objectForKey:"),key);
    if(option && !yes(option,"boolValue"))return;
#endif
    if (!matches("hw.machine","iPhone4,1") || !matches("kern.osversion","10B329")) return;
    Obj app=objc_getClass("SpringBoard"),ctrl=objc_getClass("SBAwayController");
    Obj v=objc_getClass("SBAwayView"),b=objc_getClass("SBAwayLockBar");
    if (!app || !ctrl || !v || !b) return;
    Obj a=method(app,"canShowLockScreenCameraGrabber","c8@0:4");
    Obj d=method(ctrl,"handleMenuButtonDoubleTap","c8@0:4");
    Obj t=method(ctrl,"handleCameraTapGesture:","v12@0:4@8");
    Obj sh=method(v,"showMediaControls","v8@0:4");
    Obj h=method(v,"hideMediaControls","v8@0:4");
    Obj de=method(v,"dealloc","v8@0:4");
    Obj g=method(b,"setShowsCameraGrabber:","v12@0:4c8");
    grabberIvar=class_getInstanceVariable(b,"_cameraGrabber");
    if (!a || !d || !t || !sh || !h || !de || !g || !grabberIvar ||
        !method(v,"updateLockBarLabel","v8@0:4") || !method(v,"isShowingMediaControls","c8@0:4") ||
        !method(ctrl,"_prewarmCamera","v8@0:4") ||
        !method(ctrl,"_setupCameraSlideUpAnimation","v8@0:4") ||
        !method(ctrl,"_handleCameraPanGestureEndedWithVelocity:","v12@0:4f8") ||
        !method(ctrl,"activateCamera","v8@0:4") || !method(ctrl,"awayView","@8@0:4") ||
        !method(ctrl,"cameraIsActive","c8@0:4") || !method(ctrl,"isLockedAndUndimmed","c8@0:4")) {
        syslog(4,"ClassicLock: incompatible methods, no changes");
        return;
    }
    originalDouble=(Query)method_setImplementation(d,(IMP)doubleHome);
    originalShow=(Action)method_setImplementation(sh,(IMP)show);
    originalHide=(Action)method_setImplementation(h,(IMP)hide);
    originalDealloc=(Action)method_setImplementation(de,(IMP)teardown);
    originalGrabber=(Setter)method_setImplementation(g,(IMP)grabber);
    method_setImplementation(t,(IMP)tap);
    originalAllowed=(Query)method_setImplementation(a,(IMP)allowed);
    syslog(5,"ClassicLock 1.1.1: active");
}
#endif
