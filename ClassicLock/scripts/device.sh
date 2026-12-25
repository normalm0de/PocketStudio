#!/usr/bin/env bash
# OPTIONAL. Only run via ./classiclock device ... on a connected phone.
# The default prints help. No credentials or device IDs are embedded.
set -euo pipefail
cd "$(dirname "$0")/.."
socket=${CLASSICLOCK_SOCKET:-$HOME/iphone-ssh.sock}
port=${CLASSICLOCK_PORT:-2222}
target=root@127.0.0.1
opts=(-F /dev/null -S "$socket" -o HostKeyAlgorithms=+ssh-rsa -p "$port")
remote() {
  # Use the interactive master connection. Do not store a root password.
  ssh "${opts[@]}" -o BatchMode=yes -o ConnectTimeout=8 "$target" "$@"
}
check_phone() {
  # Refuse changes on an untested model or firmware.
  remote 'test "$(uname -m)" = iPhone4,1 && test "$(sysctl -n kern.osversion)" = 10B329 && dpkg-query -W firmware mobilesubstrate'
}
backup() {
  # Keep personal settings and package state outside the project, with two
  # reads per file to catch a dropped USB connection or a changing file.
  local dir path
  dir=$(mktemp -d "$HOME/ClassicLock-backup.XXXXXXXX")
  echo "Saving private files in $dir"
  for path in /var/lib/dpkg/status /var/mobile/Library/Preferences/com.apple.springboard.plist /var/mobile/Library/SpringBoard/IconState.plist; do
    mkdir -p "$dir$(dirname "$path")"
    remote "cat '$path'" >"$dir$path"
    test -s "$dir$path"
    remote "cat '$path'" | cmp "$dir$path" -
    sha256sum "$dir$path" >>"$dir/manifest"
  done
  sha256sum -c "$dir/manifest"
  remote 'ls -l /Library/MobileSubstrate/DynamicLibraries; launchctl list | grep SpringBoard' > "$dir/before.txt"
}
restart() {
  # The SSH connection can briefly drop during the SpringBoard restart.
  local old now
  old=$(remote 'launchctl list | grep com.apple.SpringBoard$' | awk '{print $1}')
  remote 'sbreload' || echo 'Checking whether SpringBoard restarted' >&2
  for _ in {1..20}; do
    sleep 2
    now=$(remote 'launchctl list | grep com.apple.SpringBoard$' | awk '{print $1}') || continue
    if [[ $now =~ ^[0-9]+$ && $now != "$old" ]]; then
      echo "SpringBoard restarted with PID $now"
      return 0
    fi
  done
  echo 'Restart unconfirmed. Check SSH and the screen before proceeding.' >&2
  return 1
}
case "${1:-help}" in
  proxy) exec iproxy -s 127.0.0.1 "$port:22" ;;
  connect)
    # Interactive terminal. Keep it open and run other commands in another tab.
    exec ssh -M "${opts[@]}" -o ServerAliveInterval=15 -o ServerAliveCountMax=3 "$target" ;;
  status) check_phone; remote 'launchctl list | grep SpringBoard; dpkg-query -W local.alex.classiclock || true' ;;
  inspect)
    check_phone
    mkdir -p -m 700 private
    remote 'cat /System/Library/CoreServices/SpringBoard.app/SpringBoard' > private/SpringBoard
    ./classiclock inspect ;;
  backup) check_phone; backup ;;
  logs) exec idevicesyslog -m ClassicLock ;;
  install|rollback)
    # Use the preserved release archives. Never install a local test build by accident.
    version=1.1.0
    if [[ $1 == rollback ]]; then version=1.0.0; fi
    pkg=releases/$version/ClassicLock.deb
    ./classiclock verify
    check_phone
    backup
    # Transfer only our package into a dedicated, newly created directory.
    stage="/var/tmp/classiclock-$$-$RANDOM"
    remote "umask 077; mkdir '$stage' && cat >'$stage/package.deb'" <"$pkg"
    trap 'remote "rm -f $stage/package.deb && rmdir $stage" || true' EXIT
    remote "cat '$stage/package.deb'" | cmp "$pkg" -
    remote "dpkg --no-act -i '$stage/package.deb' && dpkg -i '$stage/package.deb'"
    remote 'dpkg-query -W local.alex.classiclock; dpkg -V local.alex.classiclock'
    restart ;;
  remove)
    check_phone
    backup
    remote 'dpkg -r local.alex.classiclock'
    restart ;;
  help) echo 'Optional phone commands: proxy | connect | status | inspect | backup | logs | install | rollback | remove' ;;
  *) exit 2 ;;
esac
