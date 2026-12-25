// Approximate load cost in a disposable UIKit host, without replacing any system file.
#include "../FineCamera/Legacy.h"
extern void *dlopen(const char*,int);
extern char *dlerror(void);
extern int printf(const char*,...),getpid(void),proc_pidinfo(int,int,unsigned long long,void*,int);
extern unsigned long malloc_zone_statistics(void*,void*);
typedef struct {unsigned blocks,in_use,max,allocated;} Stats;
static unsigned rss(void){
 unsigned long long data[12]={0};if(proc_pidinfo(getpid(),4,0,data,sizeof data)<=0)return 0;
 return data[1];
}
int main(int n,char**v){
 if(n!=2)return 2;
 [C(NSAutoreleasePool)new];
 dlopen("/System/Library/Frameworks/UIKit.framework/UIKit",1);
 dlopen("/System/Library/PrivateFrameworks/PhotoLibrary.framework/PhotoLibrary",1);
 dlopen("/System/Library/Frameworks/ImageIO.framework/ImageIO",1);
 dlopen("/System/Library/Frameworks/AVFoundation.framework/AVFoundation",1);
 (void)rss();Stats a={0},b={0};malloc_zone_statistics(0,&a);
 unsigned before=rss();malloc_zone_statistics(0,&a);
 if(!dlopen(v[1],2)){printf("%s\n",dlerror());return 1;}
 malloc_zone_statistics(0,&b);unsigned after=rss();
 printf("%s heap_delta=%d resident_delta=%d\n",v[1],(int)(b.in_use-a.in_use),(int)(after-before));
 return 0;
}
