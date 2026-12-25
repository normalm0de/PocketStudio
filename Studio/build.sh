#!/bin/sh
set -eu
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# Mirror the on-device package layout under a disposable staging directory.
dest="$tmp/pkg/Library/MobileSubstrate/DynamicLibraries"
mkdir -p "$dest" "$tmp/pkg/DEBIAN"
cp control "$tmp/pkg/DEBIAN/"
cp Studio.plist "$dest/"
# Minimal linker stubs describe symbols provided by iOS. No SDK is bundled.
stub() {
cat > "$tmp/$1.tbd" <<END
--- !tapi-tbd-v2
archs: [ armv7 ]
platform: ios
install-name: '$2'
exports:
  - archs: [ armv7 ]
    symbols: [ $3 ]
...
END
}
stub System /usr/lib/libSystem.B.dylib '__Unwind_SjLj_Register, __Unwind_SjLj_Resume, __Unwind_SjLj_Unregister, __Unwind_Resume, _posix_spawn, _waitpid, _sysctlbyname, _strcmp, _syslog, _log2f, _exp2f, _roundf, ___stack_chk_guard, ___stack_chk_fail, _printf, _strstr, _dlopen, _dlsym, dyld_stub_binder'
stub CF /System/Library/Frameworks/CoreFoundation.framework/CoreFoundation '___CFConstantStringClassReference, _CFRelease'
stub objc /usr/lib/libobjc.A.dylib '_OBJC_EHTYPE_id, _objc_begin_catch, _objc_end_catch, ___objc_personality_v0, _objc_allocateClassPair, _objc_registerClassPair, _class_addMethod, _method_getImplementation, _method_setImplementation, _objc_getAssociatedObject, _objc_setAssociatedObject, _class_getInstanceMethod, _objc_terminate, _objc_exception_rethrow, __objc_empty_cache, _objc_msgSendSuper2, _objc_getClass, _objc_getClassList, _objc_msgSend, _objc_msgSend_stret, _object_getClass, _class_copyMethodList, _sel_getName, _class_getName, _method_getName, _method_getTypeEncoding'
stub UI /System/Library/Frameworks/UIKit.framework/UIKit '_UIRectFill, _UIGraphicsBeginImageContextWithOptions, _UIGraphicsEndImageContext, _UIGraphicsGetImageFromCurrentImageContext'
stub IO /System/Library/Frameworks/ImageIO.framework/ImageIO "_CGImageSourceCreateWithURL, _CGImageSourceCopyPropertiesAtIndex"
stub IOKit /System/Library/Frameworks/IOKit.framework/IOKit "_IOServiceMatching, _IOServiceGetMatchingService, _IORegistryEntryCreateCFProperty, _IOObjectRelease"
stub Foundation /System/Library/Frameworks/Foundation.framework/Foundation '_OBJC_CLASS_$_NSObject, _OBJC_METACLASS_$_NSObject'
clang -target armv7-apple-ios6.1 -fobjc-exceptions -fexceptions -ffreestanding -Os -Wall -Werror -c Studio.m -o "$tmp/t.o"
ld -dylib -arch armv7 -iphoneos_version_min 6.1 -install_name /Library/MobileSubstrate/DynamicLibraries/Studio.dylib "$tmp/t.o" "$tmp"/*.tbd -o "$dest/Studio.dylib"
ldid -S "$dest/Studio.dylib"
# Include legacy dpkg checksums and gzip compression for iOS 6.
chmod 755 "$tmp/pkg" "$tmp/pkg/DEBIAN" "$dest/Studio.dylib"
(cd "$tmp/pkg" && md5sum Library/MobileSubstrate/DynamicLibraries/Studio.* > DEBIAN/md5sums)
dpkg-deb -Zgzip --root-owner-group --build "$tmp/pkg" Studio.deb
