# iOS 27 on the Galaxy S9+ (Exynos)

Christmas 2026 release. iOS 27.2.1 (24B156) on the Samsung **SM-G965F / star2lte / Exynos 9810 / Mali-G72**, built on the [Scion kernel](https://github.com/Scion-Project/scion-kernel). This repository holds what the S9+ needs on top of it: a kernel patch, system libraries, small system changes and **looksmgr**, a built-in app for resolution and visual effects.

**This is experimental, and it is not a ready-to-flash ROM.** You build the system on a Mac, from your own copy of Apple's restore image. Installing it erases Android's data partition. No Apple file, Samsung firmware or prebuilt boot image is included here, because they cannot be redistributed.

The earlier iOS 16.5 work is in [ios-s9plus-exynos](https://github.com/danstronics/ios-s9plus-exynos).

## What works

Tested on one phone, with builds up to 25 December 2026.

| Area | State |
| --- | --- |
| Graphics | Metal on the Mali-G72; Liquid Glass works |
| Touch | Works, including double tap to wake |
| Wi-Fi | Works |
| Sound, microphone | Work |
| Camera | Photos work. Video records at 720p, H.264, through the phone's hardware encoder |
| Video playback | Hardware decoding, used by YouTube in Safari |
| Apps | 47 Apple apps opened one by one. IPA files install |
| App Store | The catalogue loads. Signing in and downloading are not tested |
| Bluetooth | Turns on and finds devices. Pairing and audio are not tested |
| Charging | Works, about 1400 mA input |

## Speed

Average time per frame while scrolling, at 1170 × 2406 with a cool phone. 60 FPS needs 16.7 ms.

| Screen | ms per frame | About |
| --- | --- | --- |
| Settings, Calendar | 16.7–16.8 | 60 FPS |
| App Library | 17.0 | 59 FPS |
| Safari | 17.6 | 57 FPS |
| Home | 18.3 | 55 FPS, with occasional hitches |
| Photos | 18.9 | 53 FPS |
| Notes, App Store | 20–21 | 48–50 FPS |
| Maps | 21.7 | 46 FPS |
| Weather | 25.7 | 39 FPS (few frames measured) |

1170 × 2406 can feel slow in daily use, so the build starts at 828 × 1702. That size has not been measured with this version yet. When the phone gets hot, the kernel lowers the CPU speed and everything slows down.

## looksmgr

An app on the Home screen with:

- **Resolution:** Low (828 × 1702) or High (1170 × 2406). Changing it needs a restart.
- **Liquid Glass:** Clear, Half or Tinted.
- **Reduce Transparency** and **Reduce Motion.**

If you already run this port, you can install `looksmgr.ipa` from the release page instead. Changing the resolution needs the kernel from this repository.

## Known problems

- Magnifier shows a black picture.
- Calls and mobile data do not work. GPS does not work.
- Double tap to wake does not use the proximity sensor, so the screen can turn on in a pocket.
- Rotation and landscape need more testing.
- Hardware video encoding has not been tried in a video call or a screen recording.
- Apps that use Metal argument buffers lose some effects. Weather has no particles.
- `backboardd`, the iOS display server, crashed twice on 24 December for an unknown reason.

## Install

See [INSTALL.md](INSTALL.md). What was checked for this release, and what was not, is in [TESTING.md](TESTING.md).

## Credits and licences

Most of this port is the work of the Scion project, HakiOS, Apple's open-source XNU and Mesa. See [NOTICE](NOTICE) and [LICENSE](LICENSE). This is an independent project, not affiliated with Apple or Samsung.
