#!/bin/sh
set -eu
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# Compile the actual hook state machine against the fake UIKit events in test.c.
clang -target x86_64-linux-gnu -ffreestanding -fPIC -O2 -c test.c -o "$tmp/test.o"
ld.bfd -shared "$tmp/test.o" -o "$tmp/test.so"
python3 - "$tmp/test.so" <<'PY'
import ctypes,sys
line=ctypes.CDLL(sys.argv[1]).run()
if line: raise SystemExit(f'test.c failed at line {line}')
print('Lock-screen state and action tests passed')
PY
