# Pocket Studio for iPhone 4S

This revision targets iPhone4,1 (N94AP) on iOS 6.1.3 build 10B329, Darwin 13.0.0, ARMv7. The phone runs Cydia 1.1.30, MobileSubstrate 0.9.5101, Safe Mode 0.9.6005 and OpenSSH 6.7p1-13. The package inventory does not conclusively identify the original jailbreak installer. AppSync libraries were already disabled. Airplane Mode stays enabled. AirBadge is cosmetic.

## WSL release

The complete setup includes eight packages. Studio 1.6.1 integrates storage into General → Usage. StudioLoop adds the animated lock screen, translucent linen Notification Center and manual Demo launch. Pocket Utilities exposes Demo and Field Test. The remaining packages are ClassicLock, AirBadge, FineCamera, NoSpot and TwinSliders.

Use `./verify --all` for a read-only comparison with the phone. The checked-in packages are ready for installation. To rebuild all eight from source, install the pinned Pillow dependency into .lib, make DejaVu Sans Bold available, and run `./build --all` with the iOS toolchain described below. Run `./install --all` only when intentionally installing all eight packages. It restarts SpringBoard and leaves existing media alone. Omitting `--all` keeps the original six-package workflow.

The original Pocket Studio chart clip is in Utilities/Demo.mov. The retail movie and phone backups stay private. See [Utilities](Utilities/README.md) and [StudioLoop](StudioLoop/README.md) for movie setup and rollback. Removing StudioLoop while Demo.mov exists can restore automatic Demo launches.

## Using the phone

Open the root Settings screen and tap **Studio** in the first group. A miniature mixing console marks the Studio link. The 13 switches are grouped by feature. Camera Power covers Power Saver and dimming for FineCamera. Photos, App Switcher, Notification Center, Home & Lock Screens and Status Bar have their own controls. The blue **Respring** button appears after a change to Twin Sliders, Flashlight Button, Hide Spotlight, Classic Lock or AT&T Badge. Reverting all five to their original values hides the button. Cancel keeps your changes and the button for the current Settings session. Use the native back button to return. Individual switches are written to the mobile user's local.alex.studio.plist. Reopen Camera and Photos to pick up changes. System hooks and slider tools take effect on SpringBoard restart.

Double-press Home and swipe right twice. The **flashlight icon** requests the rear light when available, with an automatic off attempt after 60 seconds. Tap again to stop early. Use the native rotation lock on the playback page. The flashlight is centered next to both sliders and displays gold rays when active. The standard playback page remains intact. The Notification Center summary displays battery health, cycle count, free space and an approximate shot count based on 3 MiB per picture. It uses the native 71-point Stocks widget background below the status bar. The notification list starts four points below the widget. From Photos or the Camera thumbnail, open one image and tap **Edit → EXIF** for the original file metadata. The grouped Photo Info sheet shows the original file, exposure and lens details. Done returns to editing without saving an edit. No GPS or image content is exported by the viewer.

Under **Settings → Studio → Device**, open **Battery** for estimated health, cycles, remaining charge, full and design capacities, voltage and temperature. Open **Settings → General → Usage** for the storage bar and breakdown above the native app list. Photos and videos are measured from Camera Roll file sizes. Other includes apps, caches, other files and reserved space. The gray portion is available space. iOS supplies Available and Used directly. Both the widget and the chart use the same MobileGestalt DiskUsage readings, excluding the system reserve from available space. Units follow iOS 6 (1 GB equals 1,073,741,824 bytes). Displayed categories round independently.

## Rear Camera in Photo mode

Use **PRO** for the original precision controls. **KIT** opens the new tools. The extra controls apply to the rear camera in Photo mode. Tap Close to hide the menu. The live readout estimates ISO at gain × 50 from this device's earlier 2× gain shots. Confirm actual shutter speed and ISO using Photos or the USB header check.

* **Day**, **Inside**, **Night** and **Portrait** request 1/250 at 1×, 1/60 at 3×, 1/30 at 6× and 1/125 at 2×. **Save** and **Recall** store one user preset with shutter, gain, saturation, contrast and color temperature.
* **Guides** cycles thirds, golden ratio lines, square and off. **Level** toggles a portrait roll reading. **Mono** changes saturation and can affect the saved picture. Toggle again or reset to restore color. **AF lock** toggles focus hold. The Points tab retains focus and metering positions. No supported continuous lens motor slider was identified.
* **Hist**, **Peak**, **Zebra** and **4× loupe** request a small portrait preview inset, updated up to five times a second. Peak highlights high-contrast edges in green. Zebra stripes pixels at luma 245 or above. The loupe magnifies the center without changing the captured zoom. Tap the same button again or **Feed off** to release the extra output. These are preview tools. Camera may reject the additional output. Heavy scenes and HDR may affect performance.
* **±1 EV** queues three frames. **±2 EV** queues five. Set a manual shutter between 1/120 and 1/1000 first. The sequence varies shutter at fixed requested gain, then attempts to restore it. Use a tripod with HDR and flash off. **Interval** cycles 5, 10 and 30 seconds. **10 shots** begins a ten-shot sequence at the chosen spacing. Keep Camera foregrounded. **STOP** cancels pending shots. Camera busy conditions can stop a series. Confirm file counts before relying on it.
* Optional **Volume shortcut** maps a volume click while PRO shows a focus or exposure setting to the corresponding lock. Otherwise stock shutter behavior remains. **Power saver** slows the display refresh and prevents the extra analysis feed. **Dim after 60 s** lowers brightness after inactivity and restores it on touch or exit unless changed independently. **Max JPEG request** asks for quality 1.0 on non-HDR still requests. It cannot recover lost detail or guarantee encoder behavior. The stock file format remains JPEG.

## WSL operations

From the repository root with the iPhone attached through usbipd, use the following commands as needed. Run the install command only for intentional upgrades with Camera closed. It restarts SpringBoard.

```bash
./usb connect
python3 health.py
python3 audit.py --seconds 30
python3 FineCamera/exposure_check.py
./verify
# To rebuild locally with the existing classiclock iOS toolchain
./build
./install
```

The USB helper checks the existing control socket, starts iproxy if needed, uses keepalives for new SSH masters and retries connectivity checks. It never replays a remote operation after execution starts. Password entry stays in the WSL terminal. SSH's legacy host key option is scoped to this loopback connection.

For an unplugged drain comparison, redirect the first health report outside the repository, disconnect immediately, leave the display locked with the same settings for several hours, reconnect and immediately run the comparison. USB charging around either endpoint biases short samples. Keep the two battery samples separate from process activity reports.

```bash
python3 health.py > ~/iphone-backup/before-idle.txt
# After the unplugged interval
python3 health.py --compare ~/iphone-backup/before-idle.txt
```

For a long-exposure effect use stationary, aligned shots already transferred to WSL. The tool averages frames or takes the brightest channels. It writes an uncompressed TIFF without overwriting an existing file. It normalizes EXIF orientation and discards source metadata. TIFF conversion preserves decoded pixels and cannot restore missing sensor data. Pillow is installed locally under .lib and excluded from Git. The pinned wheel targets CPython 3.14 on x86-64 Linux.

```bash
# Only on a fresh clone with pip available
python3 -m pip install --require-hashes --target .lib -r requirements.txt
python3 stack.py average /tmp/average.tif ~/Pictures/sequence/*.JPG
python3 stack.py trails /tmp/trails.tif ~/Pictures/sequence/*.JPG
python3 stack.py tiff /tmp/still.tif ~/Pictures/IMG_0001.JPG
```

## Preservation

The baseline tag contains the five earlier tweaks. packages/baseline and packages/current hold separate Debian packages. SHA256SUMS covers both sets. Source folders share Options.h and should be built from the complete checkout. Older project notes inside individual folders describe their original releases. The root documentation supersedes them for this release.

The private backup is outside Git under ~/iphone-backup/studio-before. It includes the MobileSubstrate tree, launch agents and daemons, launch overrides, dpkg database, APT sources, Cydia preferences, Camera and SpringBoard preferences, radio settings, Home Screen icon state and package inventory. It is a configuration backup. It excludes photos, keychains, SSH host keys and firmware. Verify using sha256sum -c SHA256SUMS in that directory. Never unpack the whole archive over a running phone. Reinstall individual known-good packages when necessary.

To stack selected camera-roll JPEGs directly over USB, specify each image explicitly. Use a new destination. Temporary input copies are discarded after processing. The originals stay on the phone. This example requires a stationary sequence from the same viewpoint.

```bash
python3 sequence.py average /tmp/stack.tif 100APPLE/IMG_{0340..0349}.JPG
python3 tests/test_stack.py
```

## Maintenance and tests

The local build uses the sibling Options.h file. Run ./build at the repository root. The USB scripts use standard OpenSSH, libimobiledevice tools and iproxy. The health script queries the 4S battery driver directly. There is no SSH credential or private backup inside this repository. The subdirectory READMEs describe historical standalone releases. Prefer the root installer and packages/current.

Use the ClassicLock host test from its own directory. The scripts in tests require the same ARMv7 toolchain as the tweaks. The camera host in tests/try loads a separate UIKit instance with a simulated view, actual device configuration and a no-op capture method. Use only with Camera closed. The test does not verify a saved JPEG. The printer in tests/memory measures allocator and resident deltas for individual libraries loaded in separate hosts. It cannot attribute all shared pages, dynamic allocations or runtime buffers to a single tweak. tests/session configures a graph without starting it. tests/battery reads power-source fields without changing them.
