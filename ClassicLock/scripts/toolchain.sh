#!/usr/bin/env bash
# Install the pinned Theos Linux toolchain in the user's WSL cache.
# Pass an existing tarball as the first argument for an offline install.
set -euo pipefail
cache=${XDG_CACHE_HOME:-$HOME/.cache}/classiclock/210562a
mkdir -p "$cache"
tmp=$(mktemp -d "$cache/setup.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
archive=${1:-$tmp/toolchain.tar.xz}
if [[ $# == 0 ]]; then
  curl -fL --retry 3 https://github.com/L1ghtmann/llvm-project/releases/download/test-210562a/iOSToolchain-x86_64.tar.xz -o "$archive"
fi
# This checksum pins the archive used to make the two tested releases.
echo "a72a7a577e2fbe2838b6b5e9c72034fa7d114af96f0e1d4b016f18730ce4056e  $archive" | sha256sum -c -
tar -xJf "$archive" -C "$tmp"
"$tmp/linux/iphone/bin/clang" --version
if [[ ! -e "$cache/linux" ]]; then mv "$tmp/linux" "$cache/"; fi
echo "Toolchain directory is $cache/linux/iphone/bin"
