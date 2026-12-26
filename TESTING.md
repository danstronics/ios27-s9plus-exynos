# What was checked

25 December 2026, on one SM-G965F.

## Checked

- **Clean kernel build.** The patches were applied to fresh clones of the public Scion repositories, and `scripts/build-kernel.sh` built the kernel on an Apple silicon Mac with Xcode 27.2.
- **That kernel starts on the phone**, with the boot line of this repository. The Home screen, widgets, Liquid Glass, Wi-Fi, scrolling in nine screens and opening the Camera were checked over about 30 minutes. The phone already had a working iOS root.
- **Loader.** Built from the public sources, it is identical to the one the test phone uses.
- **System libraries and looksmgr** build from the source in this repository.
- **The `99-zs9plus.sh` root step** was applied to a copy of an iOS 27.2.1 S9+ root, run a second time, then undone. The changed system programs were then identical to the originals.
- **Bluetooth.** Turned on, off and on again in Settings without a crash. It found a nearby device.
- **`scripts/pull-from-phone.sh`** on the phone. With the files it copied, `fetch-firmware.sh` accepted 16 of the 24 firmware files and downloaded the other 8. All 24 checksums matched.
- **Double tap to wake.** Quick simulated taps woke the screen and slow ones did not.
- **looksmgr**, installed as an IPA: its resolution setting was changed and the phone restarted at 828 × 1702.

## Not checked

- **A complete install from this repository, from the restore image to a working phone, has not been done.** The test phone was updated piece by piece.
- `flash.sh` accepts the S9+ since 25 December. Its own tests pass with a pretend phone, but it has not written to a real S9+. The test phone was written with other tools.
- The Homebrew list in `INSTALL.md` was put together from the scripts' requirements, not tried on a new Mac.
- `boot.img` from Samsung's stock firmware, or `recovery.img`, as the boot image template.
- looksmgr as a built-in app in `/Applications`.
- Bluetooth pairing and audio.
- Long daily use of the clean-built kernel.

## Added on 25 December, afternoon

- The Metal driver changes (safe reference counts, remembered refusals, reused functions) and the widget patch ran on the phone: eight rounds of opening apps, scrolling, Control Centre and widgets, with no crash and no restarted process.
- That phone used the author's own build of these changes. From this repository, the patches were checked to apply to a clean tree and the frontend to compile, but the graphics driver was not rebuilt and installed.
- Weather's invisible animated sky is now shown once a second instead of 30 times. With Weather open and still, the CPU load of the whole phone fell from 118% to 3% of one core. Scrolling in Weather did not get faster. This change was measured on the phone, but it has not been through the long test above.
- **Auto-brightness.** Tested with simulated light readings. The backlight went to its highest level (255) at 20,000 lux, settled at 131 at 300 lux and dimmed slowly in the dark. If brightness never changes, turn Auto-Brightness off and on again in Accessibility > Display & Text Size, which resets what iOS learned from the slider. The sensor properties iOS expects come from [UniXNU's QcomQshSensors](https://github.com/UniXNU/QcomQshSensors).
- The kernel with auto-brightness and the Weather change then ran six more rounds of the app test with no restarted process.

## Added on 25 December, evening

- **The window server's GPU work now starts while the frame is still being prepared.** Before, the GPU waited for the whole frame. In Control Centre, the slowest 5% of frames went from 24 ms to 18 ms, and slow frames while it opens went from 33% to 10%. App Store scrolling went from 23.5 ms to about 17 ms per frame, together with the other driver changes of the day: smaller constant copies, shared cache cleaning and no list of every buffer at each submit.
- `SWEET_MTL2_EAGER=0` in `/private/var/local/mtl2-env` turns the early start off.
- Apps now convert video pictures on the CPU when VideoToolbox asks for its GPU scaler, which was much slower on this GPU. `SWEET_MTL2_VTGPU=1` restores the scaler.
- The Files service (`fileproviderd`) no longer stops because the system volume is HFS+.
- This build ran seven rounds of the app test with no crash and no restarted process. As before, the driver on the phone is the author's own build. The patches were checked to apply to a clean tree.

## Added on 26 December

- **Frames reach the screen sooner.** The kernel used to hand frames to the panel 1.5 ms after the panel had taken the previous one, so every finished frame waited about 15 ms, and a frame 1 ms late lost a whole refresh. Now the hand-over is 8 ms after, and a frame that just missed it is still shown in the same refresh if there is time.
- Time from the finished drawing commands to the panel, fast swipes: Control Centre from about 20 to 12 ms, Settings from 27 to 20 ms. These times are calculated from the kernel's timeline, not filmed. The share of frames shown twice stayed about the same: 6% in Control Centre and 4% in Settings on the final build, against 4 to 10% before.
- `kern.hakios.sweetfb_lock=1500` and `kern.hakios.sweetfb_late=0` bring the old behaviour back until the next restart.
- The kernel with these settings ran nine rounds of the app test in two sessions with no crash.
- **Control Centre appears sooner.** iOS built two status bars again and prepared the keyboard at every opening, before the first frame. The bars are now kept between openings (upright only), and the window takes the keyboard 1.2 s later. First frame after a very fast swipe: 138 to 147 ms, against 241 to 249 ms with this turned off. Portrait screenshots looked the same with and without it. Control Centre in landscape was not checked.
- `/private/var/db/ccb.off` (an empty file) turns this off.
- After a restart with this change, six rounds of the app test ran without a SpringBoard restart. The audio service restarted once, for a reason that was not found.
