#!/bin/bash
set -eo pipefail
cd "$(dirname "$0")"
remote=../iphone-backup/remote
temp="/var/tmp/twins.$RANDOM$RANDOM"
"$remote" "mkdir -m 700 $temp"
gzip -c idle | "$remote" "gzip -dc >$temp/idle && chmod 700 $temp/idle"
"$remote" "cat >$temp/new.deb" <TwinSliders.deb
"$remote" "cat $temp/new.deb"|cmp - TwinSliders.deb
"$remote" "cd $temp && ./idle |grep 'camera foreground=0 .*device busy=0' && dpkg --no-act -i new.deb && dpkg -i new.deb && dpkg -V local.alex.twinsliders && rm idle new.deb && cd / && rmdir $temp && killall -TERM SpringBoard"
