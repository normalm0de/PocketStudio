#!/bin/bash
set -eo pipefail
cd "$(dirname "$0")/.."
stage=/var/tmp/studioloop
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
./usb "mkdir -p $stage && chmod 700 $stage"
./usb 'cat /var/mobile/Demo.mov'|cmp - Utilities/Demo.mov
split -b 48000 -a 3 private/retail.mov "$tmp/part"
for path in "$tmp"/part*; do
 timeout 8 ./usb "cat >$stage/${path##*/}" <"$path"
done
./usb "cd $stage && cat part??? >retail.mov && cat retail.mov"|cmp - private/retail.mov
./usb "cd $stage && chown mobile:mobile retail.mov && chmod 644 retail.mov && mv retail.mov /var/mobile/Demo.mov && rm part???"
./usb 'cat /var/mobile/Demo.mov'|cmp - private/retail.mov
echo verified
