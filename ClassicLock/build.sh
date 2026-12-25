#!/bin/sh
set -eu
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# Mirror the on-device package layout under a disposable staging directory.
dest="$tmp/pkg/Library/MobileSubstrate/DynamicLibraries"
mkdir -p "$dest" "$tmp/pkg/DEBIAN"
cp control "$tmp/pkg/DEBIAN/"
cp ClassicLock.plist "$dest/"
art="$tmp/pkg/Library/Application Support/ClassicLock"
mkdir -p "$art"
cp Camera@2x.png "$art/"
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
stub System /usr/lib/libSystem.B.dylib '_sysctlbyname, _strcmp, _syslog, ___stack_chk_guard, ___stack_chk_fail, dyld_stub_binder'
stub objc /usr/lib/libobjc.A.dylib '_objc_getClass, _sel_registerName, _class_getInstanceMethod, _method_getTypeEncoding, _method_setImplementation, _class_getInstanceVariable, _object_getIvar, _objc_msgSend, _objc_msgSend_stret'
# Compile ARMv7 code, link as an iOS dylib, then sign it with ldid.
clang -target armv7-apple-ios6.1 -Os -ffreestanding -Wall -Werror -c ClassicLock.c -o "$tmp/t.o"
ld -dylib -arch armv7 -iphoneos_version_min 6.1 -install_name /Library/MobileSubstrate/DynamicLibraries/ClassicLock.dylib "$tmp/t.o" "$tmp"/*.tbd -o "$dest/ClassicLock.dylib"
ldid -S "$dest/ClassicLock.dylib"
# Include legacy dpkg checksums and gzip compression for iOS 6.
chmod 755 "$tmp/pkg" "$tmp/pkg/DEBIAN" "$dest/ClassicLock.dylib"
(cd "$tmp/pkg" && md5sum Library/MobileSubstrate/DynamicLibraries/ClassicLock.* "Library/Application Support/ClassicLock/Camera@2x.png" > DEBIAN/md5sums)
dpkg-deb -Zgzip --root-owner-group --build "$tmp/pkg" ClassicLock.deb
