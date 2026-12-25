# Pocket Utilities for iPhone 4S, iOS 6.1.3 (10B329)

This optional package changes SpringBoard's icon tags, labels and artwork for
com.apple.DemoApp and com.apple.fieldtest. Both Apple's Info.plists have
only the hidden tag. Their files stay unchanged. Airplane Mode limits Field
Test to what the offline modem can provide.

The separate Demo.mov is a silent six-second H.264 test chart for Apple's
player. Installing the package alone does not install or replace a movie.
Keep personal footage out of the test clip.

## Rebuild in WSL

From this folder with the PocketStudio build toolchain on PATH, run
`sh build.sh`. Both Retina PNGs are included. To regenerate the artwork
and clip, use `PYTHONPATH=../.lib python3 art.py` with Pillow, DejaVu Sans
Bold and ffmpeg with libx264 on PATH. Run the build again after regenerating.

## Install and remove

Back up the SpringBoard IconState.plist and both application Info.plists
before installing. Transfer Utilities.deb to a temporary directory on the
phone, verify the transfer and run `dpkg -i Utilities.deb` as root there.
For playback copy Demo.mov to /var/mobile/Demo.mov only if absent. Use
mobile:mobile ownership and mode 0644. Restart SpringBoard when Camera is idle
with `killall -TERM SpringBoard`.

To hide the apps again run `dpkg -r local.alex.pocketutilities` and restart
SpringBoard when idle. The separate sample movie remains. Only remove it
if it still matches the sample checksum. Never remove either app bundle.
