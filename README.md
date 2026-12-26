# iOS 27 on the Galaxy S9+ (Exynos)

iOS 27.2.1 (24B156) on the Samsung **SM-G965F / star2lte / Exynos 9810 / Mali-G72**, built on the [Scion kernel](https://github.com/Scion-Project/scion-kernel). This repository holds what the S9+ needs on top of it: a kernel patch, system libraries, small system changes and **looksmgr**, a built-in app for resolution and visual effects.

**This is experimental, and it is not a ready-to-flash ROM.** There are no ready-made downloads: you build the system on a Mac, from your own copy of Apple's restore image. Installing it erases Android's data partition. Apple files and Samsung firmware are not included, because they cannot be redistributed. [docs/PROPRIETARY-FILES.md](docs/PROPRIETARY-FILES.md) says where to get each one.

The earlier iOS 16.5 work is in [ios-s9plus-exynos](https://github.com/danstronics/ios-s9plus-exynos).

## What works

Tested on one phone, with builds up to 25 December 2026.

| Area | State |
| --- | --- |
| Graphics | Metal on the Mali-G72; Liquid Glass works |
| Touch | Works, including double tap to wake |
| Auto-brightness | Works with the phone's light sensor |
| Wi-Fi | Works |
| Sound, microphone | Work |
| Camera | Photos work. Video records at 720p, H.264, through the phone's hardware encoder |
| Video playback | Hardware decoding, used by YouTube in Safari |
| Apps | 47 Apple apps opened one by one. IPA files install |
| App Store | The catalogue loads. Signing in and downloading are not tested |
| Bluetooth | Turns on and off, and finds devices. Pairing and audio are not tested |
| Charging | Works, about 1400 mA input |

## Speed

Average time per frame during fast scrolling on the evening of 25 December 2026, in milliseconds. 60 FPS needs 16.7 ms.

| Screen | 828 × 1702 (default) | 1170 × 2406 (earlier build) |
| --- | --- | --- |
| Calendar | 16.7 | 16.7 |
| App Library | 16.7 | 17.0 |
| Messages | 16.9 | not measured |
| Notes | 16.9 | 20.1 |
| App Store | 17.2 | 20–21 |
| Settings | 17.4 | 16.8 |
| Maps | 17.5 | 21.7 |
| Safari | 17.9–19.0 | 17.6 |
| Home | 18.5 | 18.3 |
| Photos | 18.9–19.2 | 18.9 |
| Weather | about 20 | not measured properly |

The first column comes from one run on the current build (Messages from an earlier one). It leaves out frames drawn before the finger touches the screen, which the second column may still include, so compare the two with care.

- Safari stops for about 0.1 s when a scroll begins and its toolbar folds.
- Photos has a few pauses of 70 to 100 ms.
- Weather still drops about one frame in seven. An earlier figure of 30 ms here was too high: the test took lines missing from the USB log for pauses.
- Control Centre pulled down quickly starts about 0.14 s after the finger touches (it was 0.24 s).
- Opening an app takes about a quarter of a second before the animation starts. In that time the CPU mostly waits for memory, so a faster clock hardly helps.
- When the phone gets hot, the kernel lowers the CPU speed and everything slows down.

## looksmgr

An app on the Home screen with:

- **Resolution:** Low (828 × 1702) or High (1170 × 2406). Changing it needs a restart.
- **Liquid Glass:** Clear, Half or Tinted.
- **Reduce Transparency** and **Reduce Motion.**

## Known problems

- Magnifier shows a black picture.
- Calls and mobile data do not work. GPS does not work.
- Double tap to wake does not use the proximity sensor, so the screen can turn on in a pocket.
- Rotation and landscape need more testing.
- Hardware video encoding has not been tried in a video call or a screen recording.
- Apps that use Metal argument buffers lose some effects. Weather has no animated sky or particles.
- `backboardd`, the iOS display server, crashed three times on 24 and 25 December. A driver bug that explains the last crash is fixed. It may not explain the first two.
- VoiceOver does not read the text inside widgets. Building those descriptions kept the Stocks widget at full CPU load after every start, so a system patch skips them.

## Install

1. [docs/PROPRIETARY-FILES.md](docs/PROPRIETARY-FILES.md): the files you must supply, and how to check them
2. [INSTALL.md](INSTALL.md): build and install
3. [TESTING.md](TESTING.md): what was checked, and what was not

**Using Codex or Claude Code?** Open this repository in it and ask it to build iOS for your S9+. [AGENTS.md](AGENTS.md) gives it the steps, the checks and the safety rules.

## Credits and licences

Most of this port is the work of the Scion project, HakiOS, Apple's open-source XNU and Mesa. See [NOTICE](NOTICE) and [LICENSE](LICENSE). This is an independent project, not affiliated with Apple or Samsung.
