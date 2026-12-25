Run sh frames.sh then sh build.sh from this directory with Pillow, DejaVu Sans Bold and the legacy toolchain. The package displays the Pocket Studio chart behind lock controls, animating only the center. It releases frames on dim or removal. On charge, the standard battery appears briefly before the native fade runs. SpringBoard sees the retail movie as absent so it cannot trigger Demo automatically. The Demo process still sees the original file. Removing StudioLoop also restores the retail trigger if Demo.mov remains in place. Remove local.alex.studioloop and restart SpringBoard to undo.

The separate retail.sh script expects private/retail.mov in the repo root. This video stays outside Git. Source https://www.youtube.com/watch?v=F1Dgbu6M0g4 (video-only format 135, H.264 remuxed to MOV). The script requires the existing sample to match Utilities/Demo.mov and compares the entire uploaded replacement before moving it into place. It sets no idle triggers.

On the 4S the clock ends at y=116 and the slider begins at y=384.
The Retina chart centers on y=250 with a full-screen grid. The animation
runs above the stock wallpaper until unlock. At deactivation StudioLoop
pauses its local Core Animation clock and moves the frozen view into
the system wallpaper so it follows the native transition.

Notification Center uses a separate instance of the chart, positioned below
the Studio status card. The original linen remains at 40% opacity. Only the
empty-state label is suppressed. The animation is released on dismissal.
Run frames.sh before building to generate both orientations.
