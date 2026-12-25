#include "../Studio/UI.h"
#define F(...) [C(NSString) stringWithFormat:__VA_ARGS__]
extern void CFRelease(void*);
extern int printf(const char*,...);
@interface NSObject (Data)
- (double)doubleValue;
- (const char*)UTF8String;
@end
#include "../Studio/Battery.inc"
int main(){[C(NSAutoreleasePool)new];printf("%s\n",[gauge()UTF8String]);return 0;}
