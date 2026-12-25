# FineCamera

Manual controls for the stock Camera app on a jailbroken iPhone 4S running
iOS 6.1.3 build 10B329. Requires MobileSubstrate. The original Camera
executable and ClassicLock are separate and remain unchanged.

## Quick start

Unlock the phone and open the Camera app from the Home screen. Select the rear
camera in Photo mode and tap **PRO**. Pick a tab, then a setting. Drag the
slider and release to apply, or tap − and + to make small adjustments.
**Done** closes the panel. **Reset all** returns to automatic exposure, focus
and white balance, recenters the points, restores initial color settings,
sets minimum zoom, turns off the grid and resets the timer to 3 seconds.

| Tab | Choices | How to use it |
| --- | --- | --- |
| Exposure | Shutter, Gain, Bias, AE lock | Shutter and Gain request manual exposure. Bias returns to automatic exposure. Tap the lower middle button to toggle a lock or return to automatic control. |
| Points | Focus X/Y, Meter X/Y | Set separate normalized points in the sensor's coordinate system. Focus triggers one-shot autofocus. Moving a metering point restarts autoexposure. |
| Color | Temp, Sat, Contrast, WB lock | Adjust relative temperature, saturation and contrast. Temperature locks white balance. Tap Auto WB to resume automatic adjustment. |
| Tools | Zoom, Timer, Grid, AF lock | Set digital zoom or a 1–30 second countdown. Select Timer and tap Start timer. Leave the panel open until it fires. Tap Cancel timer to stop. Grid and AF lock use the lower middle button. |

Shutter requests span 1/30 through 1/4000 second. The stepper changes the
denominator by one. Gain ranges from 1 to 16 in 0.05 increments. Normalized
settings use 0.01 steps. Exposure bias, temperature and saturation run from
0 to 1. Contrast runs from −1 to +1. The adjustment values describe the
iOS 6 interface. They do not establish measured ISO, Kelvin or exposure stops.
The control panel displays configuration readback. The capture pipeline can
override values during autofocus, flash, HDR, low light and mode changes.
This version has no adjustable aperture, direct lens position, RAW export or
bulb mode. It keeps the native shutter, flash, HDR and image library.

### First experiments

* For motion in sunlight, try 1/500 s and 1× gain. Increase gain if the
  preview is dark. Compare two saved photos before relying on a setting.
* For a still subject, let the native viewfinder focus first. Open Tools,
  select AF lock and tap Lock focus. Recompose. Select Timer for a delayed shot.
* Return to Auto exposure or Reset all if the preview looks wrong.

### Testing and scope

![On-device rendering in an isolated test view with a transparent background](docs/panel.png)

The panel rendering came from a temporary UIKit host on the phone. The host
exercised the 16 setting selections and read back configuration from the
rear AVCaptureDevice without capturing images. The host simulated the Camera
view, including its zoom and grid callbacks. The timer was not fired. This
test does not verify image metadata or a live exposure change. Native Camera
and the lock-screen session have separate processes. The filter is limited to
com.apple.camera and does not inject into SpringBoard.

## WSL build

The shared ClassicLock compiler cache can be used with the following commands.

```bash
export PATH="$HOME/.cache/classiclock/210562a/linux/iphone/bin:$PATH"
./build.sh
dpkg-deb -c FineCamera.deb
sha256sum -c SHA256SUMS
```

The build requires the Linux iOS toolchain with ARMv7 clang, ld64 and ldid,
plus dpkg-deb. Legacy.h declares only the interfaces needed by the tweak.
The package places its dylib and filter under /Library/MobileSubstrate/DynamicLibraries.
To remove it through Cydia select FineCamera and Remove. Alternatively run
`dpkg -r local.alex.finecamera` as root over USB SSH. Close Camera when idle
and reopen it for the change to take effect.

## Installation verification

On the target iPhone, MobileSubstrate loaded the dylib in Camera. The app
confirmed controls attached and preview mode 0, rear position 1, eligible 1.
Both files matched the release payload byte for byte. Test helpers were removed.

## Exposure diagnostic update 1.0.1

A controlled test with 1.0.0 recorded 1/20 second at ISO 320 for three
different shutter requests. The original code enabled support and locked
automatic exposure. Its Manual label only checked the support switch.

On this build, AVCaptureFigVideoDevice reports support for mode 3 only after
manual support is enabled. The update stages duration and gain together
and explicitly selects mode 3. The panel reads back the mode to distinguish
Manual (3), Locked (0) and Auto (2). Bias and metering adjustments restore
autoexposure. Apply shutter and gain last, after focusing, with HDR and
flash disabled. An isolated configuration test verified mode 3 readback
at 1/30, 1/250 and 1/2000 second with gain 2. This test alone cannot
establish what the JPEG pipeline uses.

To compare requests with captures, run these on the WSL host with the USB
connection and the existing authenticated SSH master. The log command runs
until interrupted. Match the Camera process, ignoring any check helper.
The metadata reader prints exposure fields from the first 4096 bytes of each
of the latest three JPEGs in 100APPLE. It does not save the photo files.

```bash
idevicesyslog -m FineCamera
python3 exposure_check.py
```

## Exposure preflight 1.0.2

With version 1.0.1 a 1/1000 request stayed in custom mode until capture
and produced 1/1001 s at ISO 100. A 1/30 request had reverted to continuous
autoexposure before capture and produced 1/20 s at ISO 400. Both EXIF files
reported exposure mode 0. Compare the recorded exposure time with the request
and the live mode log instead of relying on the EXIF mode flag alone.

Version 1.0.2 keeps the last successful manual pair in memory for the rear
photo session. It checks the pair before the shutter action and at the photo
controller. If the device has changed modes or values it attempts to reapply
both. Explicit Auto, AE lock, bias, metering, reset or leaving the session
clears the pending override. A test host replaced the original capture call
with a no-op, forced mode 2 after a manual request and observed mode 3,
1/30 s and gain 2 after preflight. It also verified that switching to bias
left mode 2 selected. This simulation did not produce an image.

### Preview recovery in 1.0.3

With 1.0.2, requests for 1/30, 1/250 and 1/1000 second at 2× gain
produced JPEG exposures of 1/20 at ISO 400, 1/250 at ISO 100 and
1/1001 at ISO 100. The first capture log showed a switch back to auto
before preflight. Restoring manual mode at capture time was insufficient.

Version 1.0.3 checks exposure mode after 200 ms and then every 250 ms
during active manual preview. It tries up to three restores per adjustment.
The device test host confirmed recovery before preflight at 1/30 and 2×.
To check a real capture, turn off flash and HDR, select 2× and 1/30,
wait five seconds and take a photo. Run `python3 exposure_check.py`
from WSL to compare the saved exposure and ISO.
