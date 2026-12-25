# AirBadge
Cosmetic status bar for iPhone 4S, iOS 6.1.3. Overrides only the airplane
item image in UIKit. The five bars are static. Check Settings for actual
Airplane Mode. The tweak reads AT&T artwork from the installed carrier
bundle and uses text when a dark foreground is needed or the file is absent.
Restart previously open apps to load changes.

Build in WSL with the existing toolchain and install via the USB SSH session
while Camera is idle. Installation restarts SpringBoard.

```sh
export PATH="$HOME/.cache/classiclock/210562a/linux/iphone/bin:$PATH"
sh build.sh
sh idle.sh
bash install.sh
```

To remove while idle, run from this directory

```sh
../iphone-backup/remote 'dpkg -r local.alex.airbadge && killall -TERM SpringBoard'
```
