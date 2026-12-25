# Pocket Studio for iPhone 4S

Pocket Studio is a collection of eight tweaks for a **jailbroken iPhone 4S running iOS 6.1.3**. It adds camera controls, photo information, device statistics and iOS 6 interface customizations.

**Run `./install` on your computer in Ubuntu, inside WSL 2 or on native Linux.** The script transfers the prebuilt iPhone packages over USB, installs them on the phone and restarts SpringBoard. You can unplug the phone afterward. No compilation, manual file transfer or Wi-Fi connection is required for installation.

[Install](#installation) · [Troubleshoot](#troubleshooting) · [Use the tweaks](#using-the-phone) · [Rebuild](#maintenance-and-tests)

## Installation

### 1. Prepare the iPhone

- Check **Settings → General → About**. This build targets the iPhone 4S (`iPhone4,1`, N94AP) on iOS **6.1.3 (10B329)**. The packages require exactly 6.1.3 and use private interfaces specific to this device. Stop if your hardware or firmware differs.
- Back up the device and copy your photos somewhere safe. The installer does not create a backup, jailbreak the phone or install iOS.
- On an already jailbroken phone, open **Cydia → Installed** and check for **Cydia Substrate** (also called **Mobile Substrate**, package ID `mobilesubstrate`) and **OpenSSH**. Install any missing package through Cydia's Search → Install → Confirm, then complete any requested restart. You may need a network connection for this preparation. The phone also needs `dpkg`, `gzip` and `killall`.
- Have your phone's root SSH password ready. Change any default SSH password before exposing the phone to a network. Do not put passwords in scripts or Git. OpenSSH must be running when you connect.
- The reference phone used Cydia 1.1.30, MobileSubstrate 0.9.5101, OpenSSH 6.7p1-13 and dpkg 1.18.10-12. These are the tested versions.

### 2. Set up the computer

**Windows users** need Ubuntu running under WSL 2. In **PowerShell as Administrator**, check what is installed.

```powershell
wsl --list --verbose
```

If Ubuntu is missing, run `wsl --install -d Ubuntu`. Restart Windows if prompted, open Ubuntu and finish creating the Linux user. Check that Ubuntu shows version 2. If necessary, use `wsl --set-version Ubuntu 2` with the distribution name from the list. Install the USB bridge once in PowerShell.

```powershell
wsl --update
winget install --interactive --exact dorssel.usbipd-win
```

**Native Ubuntu users** can skip all Windows and usbipd steps. Plug the phone directly into Linux.

**Ubuntu terminal** — install the host tools and clone the repository in your Linux home directory. Use your normal Linux user for the repository scripts. Use `sudo` for the Ubuntu package manager.

```bash
sudo apt update
sudo apt install git openssh-client python3 dpkg gzip coreutils diffutils usbutils usbmuxd libusbmuxd-tools libimobiledevice-utils
cd ~
git clone https://github.com/normalm0de/PocketStudio.git
cd PocketStudio
sha256sum -c SHA256SUMS
```

Every entry should say `OK`. Stop on a mismatch. Keep this terminal open. For an existing clone, use `cd ~/PocketStudio` and `git pull --ff-only` instead of cloning again.

### 3. Attach the phone to WSL 2

**Windows only.** Unlock the iPhone, connect it with a data-capable cable and leave Ubuntu running. In **PowerShell as Administrator**, list USB devices.

```powershell
usbipd list
```

Find the iPhone's **BUSID**. Replace `4-4` below with the ID from your own list. Bind once if the phone is not already shared. Attach again after reconnecting the cable. Only the bind operation needs administrator privileges.

```powershell
usbipd bind --busid 4-4
usbipd attach --wsl --busid 4-4
usbipd list
```

The phone should show as attached. Windows applications cannot use it while WSL owns the connection. See [Microsoft's WSL USB guide](https://learn.microsoft.com/en-us/windows/wsl/connect-usb) for setup and driver troubleshooting.

### 4. Check the connection and sign in

**Ubuntu terminal** — connect just one iPhone. Run these commands from the repository root.

```bash
cd ~/PocketStudio
lsusb
idevice_id -l
ideviceinfo -k ProductType
ideviceinfo -k ProductVersion
ideviceinfo -k BuildVersion
```

Expect one device ID, then `iPhone4,1`, `6.1.3` and `10B329`. If USB pairing is missing, unlock the phone, run `idevicepair pair` and retry. Do not post your device ID publicly.

```bash
./usb connect
```

The helper starts `iproxy` if local port 2222 is unused. It forwards the computer's `127.0.0.1:2222` to port 22 on the iPhone and opens a reusable root SSH connection. On first connection, verify the SSH host fingerprint belongs to your phone before accepting it. Enter the **iPhone root password** when prompted. Characters do not appear while you type. Returning to the Ubuntu prompt is normal.

Confirm the remote shell and dependencies before installing.

```bash
./usb 'uname -m; dpkg-query -W firmware mobilesubstrate openssh dpkg gzip; command -v killall'
```

Check for `iPhone4,1`, firmware `6.1.3`, installed package versions and a path to `killall`. Resolve errors first. The quotes tell Ubuntu to send the enclosed commands to the phone.

### 5. Choose one installation

Close Camera and Photos, finish any recordings or edits and keep the USB cable connected. Run **one** of the following pairs in Ubuntu. The full set includes the core set.

| Choice | Included tweaks |
| --- | --- |
| Core (6) | Studio, FineCamera, ClassicLock, AirBadge, NoSpot and TwinSliders |
| Full (8) | Core plus StudioLoop for animated backgrounds and Pocket Utilities for the Demo and Field Test icons |

**Core**

```bash
./install && ./verify
```

**Full**

```bash
./install --all && ./verify --all
```

The installer checks local hashes and sends the selected `.deb` files and a Camera activity checker to a temporary directory under `/var/tmp` on the phone. It reads the packages back to compare them, runs a dry run of `dpkg`, checks Camera, then runs `dpkg -i` on the iPhone. After successful verification it removes its staged files and restarts SpringBoard. The screen briefly goes dark. The separate `./verify` command compares installed files with the local packages without reinstalling anything.

When the Home Screen returns, open **Settings → Studio**. In Camera, check for **PRO** and **KIT** in rear-camera Photo mode. The full install also exposes Demo and Field Test. AirBadge's carrier display is cosmetic. The install does not change airplane mode.

**Demo playback is optional.** Neither install command copies a movie. The retail clip is excluded. The original Pocket Studio sample is in `Utilities/Demo.mov`. After verifying the full installation, you can add the sample from Ubuntu if the phone has no existing Demo movie.

```bash
./usb 'test ! -e /var/mobile/Demo.mov && cat > /var/mobile/Demo.mov && chown mobile:mobile /var/mobile/Demo.mov && chmod 644 /var/mobile/Demo.mov' < Utilities/Demo.mov
./usb 'cat /var/mobile/Demo.mov' | cmp - Utilities/Demo.mov
```

A successful comparison prints nothing. If the transfer fails, check for an existing movie before continuing. StudioLoop suppresses automatic Demo launches. Removing it while a movie is present can restore automatic playback. See [Pocket Utilities](Utilities/README.md) and [StudioLoop](StudioLoop/README.md).

### 6. Disconnect

After verification, close the shared SSH session in **Ubuntu**. This also disconnects other terminals using that session.

```bash
ssh -F /dev/null -S "$HOME/iphone-ssh.sock" -O exit -p 2222 root@127.0.0.1
```

If you used WSL, return the phone to Windows in **PowerShell** using your BUSID.

```powershell
usbipd detach --busid 4-4
```

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| No phone in `lsusb` | Check the cable and, on Windows, run `usbipd list` again. The BUSID can change. |
| Visible in `lsusb` but missing from `idevice_id -l` | Unlock the phone and check `usbmuxd`. On Ubuntu with systemd, run `sudo systemctl restart usbmuxd`, then retry pairing. |
| Connection refused or bad file descriptor | Check USB attachment and OpenSSH on the phone. Close a stale SSH master with the command in step 6, then rerun `./usb connect`. Check that port 2222 belongs to the intended `iproxy` process. |
| Camera busy | Finish recording and close Camera. Retry when idle. |
| USB drops during installation | Reconnect, then run the matching verification command first. Check `./usb 'dpkg --audit'` for unfinished package operations before retrying. |
| Only six packages installed | The default is core. To add the remaining two, run the full installation. Installing core later does not remove optional packages. |

For an unwanted tweak, open **Cydia → Installed**, select the individual package, choose **Modify → Remove**, review the changes and confirm. Keep the original system apps and system files intact.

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

## Optional diagnostics and photo tools

After connecting through USB, run these from the Ubuntu checkout when needed.

```bash
./usb connect
python3 health.py
python3 audit.py --seconds 30
python3 FineCamera/exposure_check.py
```

For an unplugged drain comparison, redirect the first health report outside the repository, disconnect immediately, leave the display locked with the same settings for several hours, reconnect and immediately run the comparison. USB charging around either endpoint biases short samples. Keep the two battery samples separate from process activity reports.

```bash
mkdir -p ~/iphone-backup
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

Keep your own backups outside the checkout. The original device's private backups are excluded from Git. The baseline packages only cover earlier versions of this project. They cannot restore your firmware, personal settings or photos.

To stack selected camera-roll JPEGs directly over USB, specify each image explicitly. Use a new destination. Temporary input copies are discarded after processing. The originals stay on the phone. This example requires a stationary sequence from the same viewpoint.

```bash
python3 sequence.py average /tmp/stack.tif 100APPLE/IMG_{0340..0349}.JPG
python3 tests/test_stack.py
```

## Maintenance and tests

Building is optional. The root `./build` script expects an ARMv7 iOS toolchain under `~/.cache/classiclock/210562a/linux/iphone/bin`. See [ClassicLock toolchain setup](ClassicLock/scripts/toolchain.sh). Run `./build` for the core set or `./build --all` for all eight after installing the Pillow dependency above and the DejaVu Sans Bold font. Building replaces local packages and regenerates checksums. It does not contact the phone.

The USB scripts use standard OpenSSH, libimobiledevice tools and iproxy. The helper limits legacy RSA host key support to this loopback connection. Treat `~/iphone-ssh.sock` as a live root session while connected. The health script queries the 4S battery driver directly. There is no SSH credential or private backup inside this repository. The subdirectory READMEs describe historical standalone releases. Prefer the root installer and packages/current.

Use the ClassicLock host test from its own directory. The scripts in tests require the same ARMv7 toolchain as the tweaks. The camera host in tests/try loads a separate UIKit instance with a simulated view, actual device configuration and a no-op capture method. Use only with Camera closed. The test does not verify a saved JPEG. The printer in tests/memory measures allocator and resident deltas for individual libraries loaded in separate hosts. It cannot attribute all shared pages, dynamic allocations or runtime buffers to a single tweak. tests/session configures a graph without starting it. tests/battery reads power-source fields without changing them.
