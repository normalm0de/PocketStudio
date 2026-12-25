#include "../FineCamera/Legacy.h"
@interface NSObject (UtilityIcons)
- (id)leafIdentifier;
- (BOOL)isEqualToString:(id)s;
+ (id)imageWithContentsOfFile:(id)path;
@end
static int target(id icon){
 id key=[icon leafIdentifier];
 return [key isEqualToString:@"com.apple.DemoApp"]?1:[key isEqualToString:@"com.apple.fieldtest"]?2:0;
}
static id (*tags)(id,SEL),(*name)(id,SEL),(*generate)(id,SEL,int),(*load)(id,SEL,id,int,float);
static id visible(id self,SEL s){
 // Both stock tag lists contain only "hidden" on 10B329.
 return target(self)?0:tags(self,s);
}
static id label(id self,SEL s){
 int t=target(self);
 return t==1?@"Demo":t==2?@"Field Test":name(self,s);
}
static id asset(id icon){
 int t=target(icon);
 if(!t)return 0;
 return [C(UIImage) imageWithContentsOfFile:t==1?@"/Library/PocketUtilities/Demo@2x.png":@"/Library/PocketUtilities/Field@2x.png"];
}
static id image(id self,SEL s,int f){
 return asset(self)?:generate(self,s,f);
}
static id background(id self,SEL s,id data,int f,float scale){
 return asset(self)?:load(self,s,data,f,scale);
}
static void *hook(SEL s,const char *encoding,void *imp){
 void *m=class_getInstanceMethod(C(SBApplicationIcon),s);
 return m&&!strcmp(method_getTypeEncoding(m),encoding)?method_setImplementation(m,imp):0;
}
__attribute__((constructor)) static void setup(void){
 tags=hook(@selector(tags),"@8@0:4",visible);
 name=hook(@selector(displayName),"@8@0:4",label);
 generate=hook(@selector(generateIconImage:),"@12@0:4i8",image);
 load=hook(@selector(__loadIconImage:format:scale:),"@20@0:4@8i12f16",background);
}
