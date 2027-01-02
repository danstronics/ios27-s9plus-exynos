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

## Added on 2 January 2027

- **Web pages run their scripts 2.7 times faster.** Safari compiles JavaScript into code full of signed branches (arm64e), which the phone's cores do not have. The kernel worked out each one by hand, up to 1.4 million times a second. Now it writes the plain instruction in its place the first time. Speedometer 3.1, three rounds, one run each: 1.78 before, 4.76 after. `kern.hakios.jit_fix=0` turns this off.
- **Programs no longer die when a signal arrives during a page-in.** The code that applies a program's links to a page read the neighbouring pages too, and reported an interruption there as a memory error. The program was killed with SIGBUS. The App Store's signing helper died this way. Clearing the file cache and opening the App Store triggered it on the first try; after the fix it did not happen in 8 tries. The same mistake was in the code for system libraries and is fixed there too.
- **Reading just past the end of a file gives zeros.** iOS programs see 16 KB pages, and the kernel uses 4 KB ones. Reading in the last 16 KB page, but after the file's end, was an error. This probably explains a crash of the wallpaper extension, which was not reproduced.
- **The disk driver copies straight to a request's pages.** Files read and written the old and the new way had the same checksums. `kern.hakios.ufs_direct=0` turns this off.
- **Liquid Glass is off by default.** The system's own switch does it for the apps, and `ng.dylib` for SpringBoard.
- About 10 minutes of the app test, 10 rounds: no app crashed and SpringBoard did not restart.

## Added on 2 January 2027, midday

- **Things move as soon as they are touched.** SpringBoard and the apps need 0.3 to 0.8 s of CPU time before their own animation starts. The window server is a separate process, so it can already move a ready picture in that time.
  - *Opening an app* (`qo.m`): the app's last picture grows out of the icon 4 to 9 ms after the tap is recognised. Before, nothing moved for about 300 ms. It works from the Home screen, the dock and the App Library, not from Search, notifications or links.
  - *Notification shade* (`nq.m`): its last picture follows the finger from the first frame; a small thread reads the finger from the kernel (`kern.hakios.finger`). The real shade replaces it when both are at the same place. Short pulls that go back, quick flicks and pulls over an app were checked frame by frame. The clock in the picture can be a few minutes old for about half a second.
  - *Keyboard* (`kb.m`): a picture of the same keyboard slides up 7 to 30 ms after the field is tapped, and the real one is ready after about 370 ms instead of 790 to 1030 ms. It is not active in Photos; it was added to Safari later the same day. (Since the afternoon of 2 January, keys touched while only the picture is there are kept and typed.)
  - Turn them off with empty files: `/private/var/db/qo.off`, `nq.off`, `ko.off`.
- **The apps used most are started asleep after a restart**, one at a time from 40 s on, as long as memory allows. From the tap to the end of SpringBoard's own transition: about 0.6 s for Phone, Safari and Messages when they were started this way, 0.8 to 1.3 s when they were not running. One run each. `/private/var/db/prewarm.off` turns this off.
- **New pages of code no longer empty the instruction cache of all eight cores**, unless the page held code before. In the first minutes after a start that was 188,207 pages against 361 full clears. The effect on speed was not measured on its own. `kern.hakios.icache_skip=0` turns this off. The idea comes from UniXNU.
- **The wallpaper extension is no longer killed after running for a while.** Half-precision instructions, which the big cores do not have, could be sent to a small core only four times for each place in a program. The limit now counts only repeats within 20 ms.
- Gestures on this build, mean time per frame: Control Centre opens at 16.7 ms and closes at 16.7, the shade opens at 19.3 (one pause of about 45 ms when the real one is drawn for the first time) and closes at 16.8, apps open at 18.7 and close at 16.7.
- The app test ran nine rounds on the kernel before the last one, and nine more on the last one. No app crashed and no process restarted.
- The kernel compiles from these patches and the public sources. That exact build was not installed on the phone, and the changed `99-zs9plus.sh` step was not run on a whole root: its libraries were built, and its change to the list of services was made and undone on a copy.

## Added on 2 January 2027, afternoon

- **Apps also open at once from Search, folders and links.** From Search and links, the app's last picture was on screen 8 to 13 ms after the request; before, the first movement came about 200 ms after the tap for a running app and about 1.5 s for one that was not. When one app opens another, the new one slides in from the right. Opening from a notification was not tested.
- **Files over USB.** The phone asks what the cable is for. After "Transfer files" a Windows PC saw a 512 MB disk; 60 MB copied to it in 7 s and arrived with the same checksum, in the Files app's HAKIOS folder. An IPA copied to the disk was offered for installation, installed, and later deleted with Remove App. Ejecting the disk in Windows and pulling the cable during a copy were not tested. The disk is in RAM only while the phone is on.
  - `/private/var/db/usbdrop.mode` holding `off` never asks, and `always` gives the disk without asking. The boot argument `usb_msc=1` turns the whole function on; without it the port is a serial port only.
  - If a computer does not accept the phone with the disk, the phone goes back to the plain serial port after two minutes. This was not seen to happen on the final build.
- **The USB cable no longer loses data.** The phone's USB transmitter kept the weak settings the bootloader leaves. Linux takes stronger ones from the device tree, and the kernel now uses those. Before, about 1.6 transfers a second failed, and long copies stopped with bus resets. After, none failed in the minutes of use that were checked (`kern.hakios.usb.clears`).
- iOS 27.2 no longer answers the install calls that Scion's `unixnu-appinst` made. It now uses InstallCoordination.
- The app test ran nine rounds on this kernel. No app crashed. The kernel and the libraries also compile from these patches on a clean tree; that exact build was not installed.

## Added on 2 January 2027, evening

- **Typing can start before the keyboard is ready.** Letters, signs, space and delete touched on the keyboard's picture are kept and typed in order. Five keys at six different delays in Settings' search field: all arrived, one run each. Before, at most one of the five did. In one run the first letter was not a capital.
- **The keyboard's picture comes up in 1 to 5 ms in Settings too.** It took 310 to 390 ms there, because it waited for the app's own layout. A separate thread now puts it on the screen.
- **The keyboard no longer flashes.** When the real keyboard took the picture's place, two to four frames were plain grey, because another program draws the keys a little later. The picture now stays until the app is idle and 0.25 s more. On the very first opening a grey block grew from the middle of the screen; the background now slides up. Checked frame by frame in Settings, in the light theme.
- **The notification shade drops fewer frames.** The real shade is not drawn while its picture covers it. Six openings each way, in turns: frames over 20 ms went from 29% to 14%, the mean from 21.6 to 18.6 ms. One pause of 40 to 47 ms is still there.
- **The light theme was looked at** in Home, Control Centre, the notification list, a banner, Settings, Messages and Files: all readable.
- **Search and FaceTime are whole again.** With Liquid Glass off, Search had an empty text field and cut off app names, and FaceTime stayed black. Both now keep the glass. The call screen does too, but it was not seen: there is no SIM in the phone. The first opening of FaceTime after a restart was still black after 8 s once; the next four showed its page.
- 41 Apple apps were opened and photographed with Liquid Glass off. No other app had missing parts on its first page. Several photos were partly covered by a location alert.
- Running the app test all day made Apple's server refuse the App Store's catalogue for a while (HTTP 429, too many requests).
- The app test ran nine rounds on this build without a crash. The kernel and libraries compile from these patches.

## Added on 2 January 2027, night

- **CoreImage writes video pictures correctly.** Every 4:2:0 picture it drew had only its first four pixels; the rest stayed as it was. The Metal compiler dropped a matrix when a function returned it inside a struct that also held textures. A test drew a gradient into five formats: all are right now. The old and new compilers were compared on 11,094 system shaders: 9 changed, and none stopped compiling.
- **Text in pictures can be read** (Live Text, Magnifier, any app that uses Apple's text recognition). Before, such an app crashed. The networks now run on the processors. A test picture with four lines was read without a mistake, from a pixel buffer and from a file. In Photos, the text button appears and a word can be selected with a long press (one test picture; system patches `live-text` and `photos-text`). The detector's network comes from the iOS simulator on your Mac (see `docs/PROPRIETARY-FILES.md`).
- **Camera apps get the 1080p, 720p and 640 × 480 presets.** Only Photo and 4K were offered before.
- **Magnifier** asks for 1080p instead of 12-megapixel pictures: the camera service went from 415% to about 230% of a core, and the picture from 24 to 30 frames a second. Its Capture button no longer crashes the app. The phone lay in the dark, so the picture itself was not judged.
- **Snapshots are complete.** `CARenderServerSnapshot` answers before the GPU has finished, so a program that read its picture at once could find it empty or half drawn: 12 and 17 times out of 30 in two runs. Locking an IOSurface now waits for another process's GPU work on it: 0 and 0 out of 30, with a mean wait of about 1 ms. `kern.hakios.surf_gpuwait=0` turns it off.
- **The quick keyboard works in Safari too.** In one filmed opening each, the keyboard was up at about 0.66 s instead of 1.45 s. Photos and the photo picker are left out: Photos crashes with any extra library loaded, even an empty one. Why is not known.
- **A safe start.** When SpringBoard starts for the third time within three minutes, the phone leaves this project's interface libraries out until the next restart, instead of restarting for ever. Tested with a library that always crashes: the phone stayed up 11 s after the first start. Holding Volume Down while the phone starts is meant to do the same; that was not tested. `sysctl kern.hakios.safemode` shows it (0 no, 1 key, 2 restarts). The idea comes from [Open Mapple](https://open-mapple.pages.dev/); none of its code is used.
- Mean time per frame on the kernel before the safe start: Home 17.6 ms, Settings 17.3, App Store 17.6, Safari 17.8, Photos 17.6, Maps 17.5, Notes 17.6, Calendar 17.6, Weather 21.6, Files 16.7, Messages 16.8. The app test ran seven rounds on it without a crash.
- The changed `99-zs9plus.sh` step was not run on a whole root. Its two new scripts were run and undone on copies.

## Added on 2 January 2027, late evening

- **The phone vibrates.** Scion's driver for the S9 motor is now on unless the boot line has `haptics=0`, and the boot image tells iOS that the phone has a motor. Samsung's device tree for the S9+ names the same PWM channel and boost pin the driver uses. System sounds and a long press on the Home screen ran the motor, according to the driver's own count, with no error on the bus. Nobody has yet reported how it feels. The driver limits strength to 60% of Samsung's maximum and stops any run after 0.5 s.
  - On a phone that already ran without this, delete iOS's saved answers once and restart: `/private/var/containers/Shared/SystemGroup/systemgroup.com.apple.mobilegestaltcache/Library/Caches/com.apple.MobileGestalt.plist`. iOS makes the file again.
- **The first sound after a start is heard.** Without a motor, the first system sound that also vibrates waited for one without end. It stayed silent, and the audio service then used up to half a core for three minutes. After two restarts with the charging cable in, the audio service was idle within two minutes.
- **Double tap to wake respects the proximity sensor.** With the sensor's answer set to "near" by hand, two taps left the screen off; with the real sensor uncovered they woke it. A real pocket or hand was not tried.
- Scrolling did not get slower with the motor on. Mean time per frame: Home 18.2 ms, App Library 16.8, Settings 17.3, App Store 16.8, Safari 17.7, Photos 18.3, Maps 17.2, Notes 17.5, Calendar 17.5, Weather 29.8, Music 18.9, Files 16.7, Messages 16.7.
- The app test ran for 25 minutes: 31 rounds, no app crash and no restarted process. Seven of those rounds do not count, because the USB question covered the screen.
- **The USB question no longer comes back by itself.** The computer had set the link up again, and the phone took that for an unplugged cable. The answer is now kept until the port loses power. After a forced link restart the phone did not ask again. Pulling the cable out and putting it back was not tried with this change.
- The App Store's catalogue loads again. Apple's server had refused it for part of the day, after too many requests from the tests.
- **Apps open at once from a notification banner too.** The app's picture was on screen 10 ms after the finger left the banner, in one timed run; it was 96 ms. Opening from the lock screen or the notification list still takes iOS's own time.
- **Notifications are readable with Liquid Glass off.** Banners and the notification list still had the clear glass, and the widgets behind them showed through. They now have a flat, darker blur. Seen in the dark theme only.
- After a restart with these two changes, the app test ran six more rounds with no app crash and no restarted process.
- The kernel compiles from these patches. That exact build was not installed.
