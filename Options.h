@interface NSObject (StudioPreferences)
+ (id)dictionaryWithContentsOfFile:(id)p;
- (id)objectForKey:(id)key;
- (signed char)boolValue;
@end
static signed char enabled(id key,signed char fallback){
 id d=[objc_getClass("NSDictionary") dictionaryWithContentsOfFile:@"/var/mobile/Library/Preferences/local.alex.studio.plist"];
 id x=[d objectForKey:key];return x?[x boolValue]:fallback;
}
