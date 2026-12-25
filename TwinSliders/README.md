# TwinSliders

SpringBoard tweak for the iPhone 4S on iOS 6.1.3. Double-press Home
and swipe right twice to the volume page. The original volume slider
sits above brightness. Both icons sit in a dedicated left column. The music controls retain their stock layout.

The tweak hooks SBNowPlayingBar and SBAirPlayBarView layoutSubviews.
It uses SBAppSwitcherSlider with the native brightness transaction
handlers and SBAppSwitcherVolumeSlider for the current audio route.
It stores no settings and runs no background timer.

## Build and install in WSL

Use the existing armv7 toolchain, ldid and dpkg-deb. From this folder
with an authenticated USB SSH session and the phone idle, run

```sh
export PATH="$HOME/.cache/classiclock/210562a/linux/iphone/bin:$PATH"
sh build.sh
sh idle.sh
bash install.sh
```

The installer uses ../iphone-backup/remote, checks the transferred package,
checks Camera usage and restarts SpringBoard. The backup for the initial
install is in ../iphone-backup/pre-twinsliders. To uninstall while idle

```sh
../iphone-backup/remote 'dpkg -r local.alex.twinsliders && killall -TERM SpringBoard'
```

To inspect activation and first layout

```sh
idevicesyslog | grep TwinSliders
```

Version 1.0.4 draws the sun at 2× scale with rounded rays and two shadow
passes. The speaker uses its original 34 × 38 physical pixels. Both controls
use the volume slider's track and thumb artwork when available. After the
page appears, a single delayed check realigns the rails and logs the
subview edges in physical pixels. Row 0 is volume and row 1 is brightness.
