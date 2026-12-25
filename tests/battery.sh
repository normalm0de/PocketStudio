#!/bin/sh
set -eu
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# Mirror the on-device package layout under a disposable staging directory.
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
stub System /usr/lib/libSystem.B.dylib '__Unwind_SjLj_Register, __Unwind_SjLj_Resume, __Unwind_SjLj_Unregister, __Unwind_Resume, ___stack_chk_fail, ___stack_chk_guard, _printf, _strstr, _dlopen, _dlsym, _dlerror, _fflush, dyld_stub_binder'
stub CF /System/Library/Frameworks/CoreFoundation.framework/CoreFoundation '___CFConstantStringClassReference, _CFRelease'
stub IOKit /System/Library/Frameworks/IOKit.framework/IOKit "_IOServiceMatching, _IOServiceGetMatchingService, _IORegistryEntryCreateCFProperty, _IOObjectRelease"
stub Foundation /System/Library/Frameworks/Foundation.framework/Foundation '_OBJC_CLASS_$_NSObject'
stub objc /usr/lib/libobjc.A.dylib '_OBJC_EHTYPE_id, _objc_begin_catch, _objc_end_catch, ___objc_personality_v0, _objc_getClass, _objc_getClassList, _objc_msgSend, _objc_msgSend_stret, _object_getClass, _class_copyMethodList, _sel_getName, _class_getName, _method_getName, _method_getTypeEncoding'
clang -target armv7-apple-ios6.1 -fobjc-exceptions -fexceptions -Os -ffreestanding -c battery.m -o "$tmp/p.o"
ld -arch armv7 -iphoneos_version_min 6.1 -pie -e _main "$tmp/p.o" "$tmp"/*.tbd -o battery
ldid -S battery
