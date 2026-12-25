# ClassicLock

![ClassicLock camera button on a dark background](docs/button.png)

ClassicLock restores the full-width slide-to-unlock bar on a jailbroken iPhone 4S.
Double-press Home to reveal the camera button next to the slider and tap it to
open the native lock-screen camera. Dismissing the media controls restores the
wide slider. The image above is a rendering of the button artwork.

**Tested target** — iPhone4,1, iOS 6.1.3 build 10B329, MobileSubstrate 0.9.5101.
The tweak checks the device and build at runtime. It changes SpringBoard in
memory and leaves the system application files intact.

| Release | Package | Source | Difference |
| --- | --- | --- | --- |
| 1.1.0 | [Installable deb](releases/1.1.0/ClassicLock.deb) | [Current source](ClassicLock.c) | Redrawn iOS 5-style Retina camera button and matching spacing |
| 1.0.0 | [Rollback deb](releases/1.0.0/ClassicLock.deb) | `git show v1.0.0:ClassicLock.c` | First working version with the stock camera glyph |

## Start on Ubuntu x86-64

See the [complete tutorial](docs/TUTORIAL.md) for the design, discovery,
build, verification, optional USB installation, recovery and Git publishing
steps. The checked-in packages work independently of the compiler.

```bash
./classiclock verify        # Check both preserved releases offline
./classiclock deps          # Optional prerequisites on a fresh Ubuntu system
./classiclock setup         # Cache the pinned compiler on a fresh machine
./classiclock check         # Verify, run the mocked tests and build locally
./classiclock export        # Write a Git bundle and ZIP under build/
```

Only explicit `device` subcommands interact with an iPhone. Only `push`
publishes. Run `./classiclock help` to see the command groups.
