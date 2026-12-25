# Building ClassicLock from the original investigation

The project is self-contained for checking releases. The compiler is cached on
this WSL machine. A fresh build machine needs the tools in step 1. Steps 2
and 6 are optional and involve a phone. You can build, test and push without
attaching one. All shell examples run from the repository root in WSL unless
marked PowerShell.

## 1. Prepare the toolchain

On the original WSL Ubuntu installation, start here.

```bash
cd /home/alex/ClassicLock
./classiclock verify
./classiclock check
```

On a new x86-64 Ubuntu machine run these first from your clone.

```bash
./classiclock deps
./classiclock setup
```

The [command runner](../classiclock) contains the apt package list.
[toolchain.sh](../scripts/toolchain.sh) downloads the pinned
[Linux iOS toolchain](https://github.com/L1ghtmann/llvm-project/releases/tag/test-210562a),
checks its SHA-256 against the original build archive, and extracts it under
`~/.cache/classiclock/210562a`. For an offline setup, pass an existing
archive to `./classiclock setup /path/to/iOSToolchain-x86_64.tar.xz`.
Set `CLASSICLOCK_BIN` to use a different compatible bin directory.
The compiler and linker are host dependencies and are kept outside Git.

## 2. Reproduce the original inspection if needed

The phone used OpenSSH and MobileSubstrate. With Ubuntu running, use Windows
PowerShell from the project folder to identify the iPhone. Replace the example
BUSID with yours. Binding needs an elevated PowerShell once.

```powershell
.\scripts\usb.ps1
.\scripts\usb.ps1 -BusId 1-1 -Bind
# On a later reconnect, omit -Bind
.\scripts\usb.ps1 -BusId 1-1
```

In WSL use three terminals. Skip the first two if the tunnel and authenticated
master socket already exist. Use only one attached iPhone.

```bash
# Terminal 1. Keep the USB tunnel listening on loopback only.
./classiclock device proxy
# Terminal 2. Confirm the phone's host identity and type its password here.
./classiclock device connect
# Terminal 3. Confirm the model, build and packages, then inspect.
./classiclock device status
./classiclock device inspect
```

[device.sh](../scripts/device.sh) scopes the legacy ssh-rsa host-key option to
this connection. It uses port 2222 and a control socket in the user's home
directory. Override these with CLASSICLOCK_PORT and CLASSICLOCK_SOCKET.
Close the master terminal and stop the proxy when finished. Protect the socket
like a logged-in root session. Never put passwords or private keys in Git.

The inspection copies SpringBoard to the ignored private directory on WSL.
With an existing local copy you can run `./classiclock inspect /path/to/SpringBoard`
without a phone. The host tools produce Objective-C metadata, Thumb disassembly,
a warning log and a heuristic list of selector references. The stripped binary
contains embedded data, so disassembly can report invalid instructions.
The [selector helper](../scripts/selectors.py) interprets PC-relative references
using addresses from this exact build. Treat these as clues. The independent
[signature checker](../verify.py) verifies the 16 method names and type
encodings used by the tweak plus the SpringBoard-only filter.

## 3. Understand the lock-screen changes

Search the generated files locally to follow the call paths.

```bash
grep -E 'SBAwayView|SBAwayLockBar|SBAwayController|_cameraGrabber' private/meta
grep -E 'toggleMediaControls|setShowsCameraGrabber|setKnobWellWidth' private/selectors.txt
```

The [C implementation](../ClassicLock.c) uses typed Objective-C runtime calls.
The constructor checks hw.machine and kern.osversion and validates all methods
and the camera ivar before replacing seven implementations. The Substrate
[filter](../ClassicLock.plist) restricts injection to com.apple.springboard.

| Stage | What the hook does |
| --- | --- |
| Normal lock screen | The camera visibility query returns false. SpringBoard selects its built-in full-width layout. |
| Double Home | The original double-tap handler runs. Only a successful media-controls presentation during that handler marks the view as eligible. |
| Layout | The original camera permission check must still pass. Refreshing the lock bar makes SpringBoard reserve camera space. |
| Camera button | The tweak disables the camera pan recognizer, keeps the native tap recognizer and swaps the image. |
| Tap | Only an ended tap on the active locked, lit screen proceeds. The tweak checks the camera is inactive and rechecks permission, then uses SpringBoard's camera preparation and upward completion animation. |
| Dismissal | Hide and teardown clear the view reference. Hiding refreshes the full-width layout. |

The code calls the restricted camera path. It contains no passcode override.
These private classes and 32-bit calling conventions make other firmware
versions separate porting projects. Do not simply remove the guards.

## 4. Recreate the button

Version 1.0.0 used the stock grabber glyph. Version 1.1.0 was drawn from
the [October 2011 OS X Daily reference](https://osxdaily.com/2011/10/14/camera-lock-screen-ios-5/)
and [MacStories coverage](https://www.macstories.net/stories/ios-5-improvements-in-safari-camera-photos-mail-calendar-music-video/).
The [vector artwork](../Camera.svg) layers a dark rounded well, edge highlights,
a glass reflection and a white camera silhouette with a hollow lens. The PNG
is 104 × 104 pixels, displayed at 52 × 52 points on the Retina screen.
The 320-point layout uses 20 + 218 + 10 + 52 + 20 points for the left margin,
slider, gap, button and right margin.

```bash
./classiclock art
cmp build/Camera@2x.png Camera@2x.png
```

The release used librsvg 2.61.3. Different renderers may encode equivalent
images differently. Inspect build/button.png before replacing the tracked PNG.
Keep preserved releases unchanged when preparing a new version.

## 5. Build and verify

```bash
./classiclock test
./classiclock build
dpkg-deb -I ClassicLock.deb
dpkg-deb -c ClassicLock.deb
./classiclock verify
```

[test.sh](../test.sh) runs [mocked tests](../test.c) on Linux. These cover
visibility, rejected tap states, camera restrictions, activation, dismissal
and teardown. Real UIKit rendering and Home-button delivery require the phone.

[build.sh](../build.sh) creates a temporary package tree, declares just the
system symbols used, compiles ARMv7 with Clang and links a Mach-O dylib with
ld64. It applies an ad hoc signature using ldid, adds payload checksums, and
uses gzip for older dpkg. The legacy deployment target and temporary linker
stubs can produce warnings. No Apple SDK or Apple executable is distributed.

The root ClassicLock.deb is a disposable rebuild. The two original archives
under releases/ are the deployment copies. Verification checks SHA-256,
the package metadata, per-file checksums, ARMv7 architecture, dylibs, filter
and artwork. Build timestamps can change the archive hash. The historical
source tags predate this packaging tutorial. Use main for the full kit.

## 6. Optional deployment, testing and recovery

Skip this section if the working tweak is already installed. These commands
change the phone and restart SpringBoard. Save any active work first.

```bash
# Optional manual backup. Installation also performs one automatically.
./classiclock device backup
# Install the archived 1.1.0 release.
./classiclock device install
./classiclock device status
# Watch for the current SpringBoard PID and ClassicLock 1.1.0: active.
./classiclock device logs
```

The installer backs up package status, SpringBoard preferences and icon state
outside the repo, verifies each file twice, compares the uploaded package,
performs a dry run, installs and checks for a new SpringBoard PID.
These are targeted backups. Never restore the entire package database just
to remove a tweak. No SpringBoard system file needs replacing.

On the phone, lock and wake it, check the wide slider, double-press Home,
tap the button and dismiss the camera. Check normal unlocking, media-control
dismissal and any camera restrictions. The owner verified the behavior and
the 1.1.0 appearance on the original phone.

If necessary, choose one recovery command over the authenticated SSH tunnel.

```bash
./classiclock device rollback   # Restore the archived 1.0.0 package
./classiclock device remove     # Alternatively remove ClassicLock entirely
```

Cydia can also remove ClassicLock. If the launcher repeatedly crashes, use
the existing SSH connection and run `dpkg -r local.alex.classiclock && sbreload`
from the phone's root shell. If USB drops, reconnect and check status before
retrying. A restart can take several seconds.

## 7. Export and publish

```bash
git status --short --branch
git log --oneline --decorate
git ls-files
./classiclock export
git bundle verify build/ClassicLock.bundle
```

The bundle preserves main, history and tags. The ZIP contains tracked files
at the tip of main. Restore a portable copy with
`git clone -b main /home/alex/ClassicLock/build/ClassicLock.bundle ClassicLock-copy` from outside the project
using the full bundle path if necessary. Neither archive contains local backups,
SSH sockets, toolchain binaries or proprietary SpringBoard files.

Create an empty repository on your Git host. Replace USER and run this once
when ready to publish. The helper refuses to replace an existing remote.

```bash
./classiclock push git@github.com:USER/ClassicLock.git
```

The helper pushes main and both release tags without force. Inspect any
existing remote with `git remote -v`. No distribution license has been selected.
