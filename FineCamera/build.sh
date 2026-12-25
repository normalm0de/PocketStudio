#!/bin/sh
set -eu
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# Mirror the on-device package layout under a disposable staging directory.
dest="$tmp/pkg/Library/MobileSubstrate/DynamicLibraries"
mkdir -p "$dest" "$tmp/pkg/DEBIAN"
cp control "$tmp/pkg/DEBIAN/"
cp FineCamera.plist "$dest/"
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
stub System /usr/lib/libSystem.B.dylib '__Unwind_SjLj_Register, __Unwind_SjLj_Resume, __Unwind_SjLj_Unregister, __Unwind_Resume, _sysctlbyname, _strcmp, _syslog, _log2f, _exp2f, ___divsi3, ___udivsi3, ___floatdidf, _memset, _atan2, _roundf, ___stack_chk_guard, ___stack_chk_fail, _printf, __dispatch_main_q, _strstr, _dlopen, dyld_stub_binder'
stub CF /System/Library/Frameworks/CoreFoundation.framework/CoreFoundation '___CFConstantStringClassReference, _CFAbsoluteTimeGetCurrent'
stub objc /usr/lib/libobjc.A.dylib '_OBJC_EHTYPE_id, _objc_begin_catch, _objc_end_catch, ___objc_personality_v0, _method_setImplementation, _objc_getAssociatedObject, _objc_setAssociatedObject, _class_getInstanceMethod, _objc_terminate, _objc_exception_rethrow, __objc_empty_cache, _objc_msgSendSuper2, _objc_getClass, _objc_getClassList, _objc_msgSend, _objc_msgSend_stret, _object_getClass, _class_copyMethodList, _sel_getName, _class_getName, _method_getName, _method_getTypeEncoding'
stub UI /System/Library/Frameworks/UIKit.framework/UIKit '_UIRectFill, _UIGraphicsGetCurrentContext, _UIGraphicsBeginImageContextWithOptions, _UIGraphicsEndImageContext, _UIGraphicsGetImageFromCurrentImageContext'
stub CG /System/Library/Frameworks/CoreGraphics.framework/CoreGraphics "_CGBitmapContextGetData, _CGBitmapContextGetBytesPerRow"
stub CM /System/Library/Frameworks/CoreMedia.framework/CoreMedia "_CMSampleBufferGetImageBuffer"
stub CV /System/Library/Frameworks/CoreVideo.framework/CoreVideo "_kCVPixelBufferPixelFormatTypeKey, _CVPixelBufferLockBaseAddress, _CVPixelBufferUnlockBaseAddress, _CVPixelBufferGetPixelFormatType, _CVPixelBufferGetWidth, _CVPixelBufferGetHeight, _CVPixelBufferGetBytesPerRow, _CVPixelBufferGetBaseAddress"
stub Foundation /System/Library/Frameworks/Foundation.framework/Foundation '_OBJC_CLASS_$_NSObject, _OBJC_METACLASS_$_NSObject'
clang -target armv7-apple-ios6.1 -fobjc-exceptions -fexceptions -ffreestanding -Os -Wall -Werror -c FineCamera.m -o "$tmp/t.o"
ld -dylib -arch armv7 -iphoneos_version_min 6.1 -install_name /Library/MobileSubstrate/DynamicLibraries/FineCamera.dylib "$tmp/t.o" "$tmp"/*.tbd -o "$dest/FineCamera.dylib"
ldid -S "$dest/FineCamera.dylib"
# Include legacy dpkg checksums and gzip compression for iOS 6.
chmod 755 "$tmp/pkg" "$tmp/pkg/DEBIAN" "$dest/FineCamera.dylib"
(cd "$tmp/pkg" && md5sum Library/MobileSubstrate/DynamicLibraries/FineCamera.* > DEBIAN/md5sums)
dpkg-deb -Zgzip --root-owner-group --build "$tmp/pkg" FineCamera.deb
