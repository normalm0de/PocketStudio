# Device validation • 24 December 2026

## Measured

* The installed files for all six packages matched their local builds byte for byte, including twelve libraries and filters and the ClassicLock camera image. SpringBoard, Settings and Camera logged successful hook activation. The radio preferences matched the pre-AirBadge backup.
* A simulated mode reset from manual to automatic recovered to mode 3 at 1/30 second and gain 2. In a separate live capture the log reported recovery before shutter, mode 3 at 1/30 second, gain 2. The resulting JPEG header recorded 1/30 second and ISO 100, flash off. This confirms one capture. HDR, flash and scene changes can override exposure.
* The stock rear still output reported raw support and allowed an additional video output in a test session. The advertised pixel formats included BGRA and two YUV variants. These results do not establish accessible sensor Bayer data. No RAW capture was enabled. No direct lens-position setter was found on the queried camera classes.
* The battery driver reported 1,407 mAh available, maximum 1,440 and design 1,430 mAh, one reported cycle. These are controller values, not independent battery health measurements. A spot sample read 4.18 V and 37.6 °C. No unplugged endurance claim is made.
* During a 30-second foreground-camera observation, mediaserverd and locationd recorded 8,138 and 7,567 context switches. A separate 30-second sample after SpringBoard restart with Camera closed recorded 139 and 97. Starting state differed. These are context switches, not counts of hardware wake events or proof the tweaks saved energy. Gyroscope activity appeared in locationd logs. Both search jobs were idle. No system daemon, thermal management, networking, USB, location or crash service was disabled. Activity from development logging was reduced in FineCamera and TwinSliders.
* Read-only A5 performance policy observation returned all three factors at 65536. Existing measurements did not demonstrate a reliable idle-frequency reduction. The CPU and PMU were left under system control.
* Isolated UIKit load deltas in KiB were 40 for AirBadge, 28 for ClassicLock, 24 for NoSpot, 28 for TwinSliders, 136 for FineCamera and 112 for Studio. MobileSafety and disabled AppSync libraries were left alone. Runtime overhead depends on use. Use audit.py for per-process resident memory, CPU counter differences and context switches.

## Remaining hands-on checks

Test the switcher LED away from eyes and confirm it switches off. Test rotation, the Notification Center header and opening a single photo in Photos. Check scope alignment, live output, orientation, focus assistance, presets, exposure bracketing, interval counts and restoration of brightness. Verify the optional quality setting against actual files. A 10-shot sequence takes at least 45 seconds at the shortest spacing. No multi-shot capture was started automatically. Test a representative scene before relying on the experimental features.

## Version 1.2.0

The test host located KIT by coordinates, checked the registered control action, verified the centers of all 20 menu items and checked that Close returned touches to the preview. It also verified the native Studio link, 13 switch rows and one Notification Center card after two layouts with an empty table. The live Settings process reported inserting the Studio link at index 4. The live SpringBoard process reported laying out the 320 × 56 summary. All installed files matched the current packages.
The live Camera process logged Kit visible=1 after the tap on the rear photo screen.

## Studio 1.2.1

Tested two consecutive layouts with a mock notification table on the device and inspected a 2× render using the Stocks background and original linen. The test preserved the bottom of the table. Live SpringBoard measured a 20-point status bar, widget from y=25 through y=96 and notification list starting at y=100. Only Studio was upgraded.

## Studio and TwinSliders 1.3.0

The previous settings test counted definitions and missed the empty list. A fresh native Preferences table initially returned zero sections. Passing the definitions to the native controller through setSpecifiers: produced four sections with 3, 2, 3 and 5 rows. The on-device test queried the root cell image view, opened the detail controller and rendered it with the original Settings camera icon and both states of each new control. The rendered preview stays outside the repository because it contains a live battery reading. SpringBoard loaded the switcher after the upgrade and reported the expected 320 × 94 page. No radio changes were made.

## TwinSliders 1.4.0

Removed the extra orientation button and all calls to the lock manager. The native playback page remains unchanged. The flashlight draws the native bezel and a tiled strip of its grille at runtime, with a silver torch and gold highlights while lit. Checked both states in an on-device render alongside the original button. The 59 × 60 point button is centered vertically beside the sliders. The physical LED was not activated by the test.

## Studio 1.5.0

The isolated Preferences host verified a hidden button initially and on unchanged input, a tinted Done-style Respring button after a simulated save, retention after Cancel and availability on a second Studio controller in the same process. No restart signal was sent in the test. The stored preferences matched the pre-install backup. Only Settings was closed for the upgrade.

## Studio 1.5.1

Verified the eight native sections and all 13 option keys in their new order. Inspected the full-height render including the read-only battery footer. The stored preferences matched the pre-install backup byte for byte. Settings was closed and SpringBoard stayed running.
