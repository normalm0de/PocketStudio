static unsigned state;
static signed char status(const char *);
static void record(const char *);
static void mockSend(void *,void *,float);
#define MOCK
#define S(x) ((Sel)(x))
#define obj(o,x) ((void)(o),(Obj)1)
#define call(o,x) record(x)
#define yes(o,x) status(x)
#define integer(o,x) ((void)(o),state)
#define send(T) ((T)mockSend)
#include "ClassicLock.c"
static unsigned state=3;
static int media,permit=1,locked=1,active,step,refreshes;
static Bool status(const char *key) {
    if (!strcmp(key,"isShowingMediaControls")) return media;
    if (!strcmp(key,"isLockedAndUndimmed")) return locked;
    if (!strcmp(key,"cameraIsActive")) return active;
    return 0;
}
static void record(const char *name) {
    if (!strcmp(name,"updateLockBarLabel")) refreshes++;
    if (!strcmp(name,"_prewarmCamera")) step=1;
    if (!strcmp(name,"_setupCameraSlideUpAnimation") && step==1) step=2;
}
static void mockSend(Obj o,Sel s,float f) {
    if (!strcmp(s,"_handleCameraPanGestureEndedWithVelocity:") && f<0 && step==2) step++;
}
static Bool policy(Obj o,Sel s) {return permit;}
static void openMedia(Obj o,Sel s) {media=1;}
static void closeMedia(Obj o,Sel s) {media=0;}
static Bool toggle(Obj o,Sel s) {if(media) hide(o,s); else show(o,s);return 1;}
#define CHECK(x) if(!(x)) return __LINE__
int run(void) {
    Obj v=(Obj)1;
    originalShow=openMedia;originalHide=closeMedia;originalAllowed=policy;
    originalDouble=toggle;originalDealloc=closeMedia;
    CHECK(!allowed(v,0));
    show(v,0);CHECK(!allowed(v,0));hide(v,0);
    doubleHome(v,0);CHECK(allowed(v,0) && refreshes==1);
    permit=0;tap(v,0,v);CHECK(!step && !allowed(v,0));
    permit=1;state=2;tap(v,0,v);CHECK(!step);
    state=3;locked=0;tap(v,0,v);CHECK(!step);
    locked=1;active=1;tap(v,0,v);CHECK(!step);
    active=0;tap(v,0,v);CHECK(step==3);
    doubleHome(v,0);CHECK(!allowed(v,0) && refreshes==2);
    doubleHome(v,0);hide(v,0);CHECK(!allowed(v,0));
    doubleHome(v,0);teardown(v,0);CHECK(!allowed(v,0));
    return 0;
}
Obj objc_getClass(const char *name) {return (Obj)1;}
