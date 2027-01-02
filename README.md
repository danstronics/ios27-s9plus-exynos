# iOS 27 on the Galaxy S9+ (Exynos)

iOS 27.2.1 (24B156) on the Samsung **SM-G965F / star2lte / Exynos 9810 / Mali-G72**, built on the [Scion kernel](https://github.com/Scion-Project/scion-kernel). This repository holds what the S9+ needs on top of it: a kernel patch, system libraries, small system changes and **looksmgr**, a built-in app for resolution and visual effects.

**This is experimental, and it is not a ready-to-flash ROM.** There are no ready-made downloads: you build the system on a Mac, from your own copy of Apple's restore image. Installing it erases Android's data partition. Apple files and Samsung firmware are not included, because they cannot be redistributed. [docs/PROPRIETARY-FILES.md](docs/PROPRIETARY-FILES.md) says where to get each one.

The earlier iOS 16.5 work is in [ios-s9plus-exynos](https://github.com/danstronics/ios-s9plus-exynos).

## What works

Tested on one phone, with builds up to 2 January 2027.

| Area | State |
| --- | --- |
| Graphics | Metal on the Mali-G72. Liquid Glass works, and is off by default because the phone is smoother without it |
| Touch | Works, including double tap to wake. With the proximity sensor covered, the screen stays off |
| Vibration | The motor runs with system sounds and with long presses. How it feels has not been judged |
| Auto-brightness | Works with the phone's light sensor |
| Wi-Fi | Works |
| Safari | Works. JavaScript scores 4.76 in Speedometer 3.1 (it was 1.78) |
| Sound, microphone | Work |
| Camera | Photos work. Video records at 720p, H.264, through the phone's hardware encoder |
| Reading text in pictures | Works on the processors, slowly: 2 to 7 s for a picture. Text in an open photo can be selected and copied. Needs one file from the iOS simulator on your Mac |
| Video playback | Hardware decoding, used by YouTube in Safari |
| Apps | 47 Apple apps opened one by one. IPA files install, and Remove App deletes them |
| Notifications | Banners and the notification list work, tested with local notifications. Push notifications from the internet do not work yet |
| Files over USB | The phone asks "Charge only" or "Transfer files". With the second, a computer sees a 512 MB disk. An IPA copied to it can be installed |
| App Store | The catalogue loads. Signing in and downloading are not tested |
| Bluetooth | Turns on and off, and finds devices. Pairing and audio are not tested |
| Charging | Works, about 1400 mA input |

## Speed

Average time per frame during fast scrolling at 828 × 1702, with Liquid Glass off, on 2 January 2027. In milliseconds: 60 FPS needs 16.7 ms.

| Screen | Time per frame |
| --- | --- |
| Files | 16.7 |
| Messages | 17.0 |
| App Library | 16.7–17.0 |
| App Store | 17.1 |
| Home | 17.1 |
| Calendar | 17.1 |
| Settings | 17.3 |
| Maps | 17.6 |
| Notes | 17.5 |
| Safari | 17.3 |
| Music | 19.1 |
| Photos | 18.6 |
| Weather | 20–29 |

Opening Control Centre takes 16.7 ms per frame. 13% of its frames were slow with Liquid Glass on, and 0 to 2% with it off.

- Safari stops for about 0.1 s when a scroll begins and its toolbar folds.
- Photos has a few pauses of 70 to 100 ms.
- Weather is the slowest app. One CPU core is busy the whole time it scrolls.
- Control Centre pulled down quickly starts about 0.14 s after the finger touches (it was 0.24 s).
- Apps, the notification shade and the keyboard start to move at once. iOS needs 0.3 to 0.8 s of CPU time before its own animation starts on this phone, so the last picture of the app, shade or keyboard moves first, and the real one takes its place when it is ready. The keyboard part is not active in Safari and Photos. The shade and app parts are not active in landscape.
- When the phone gets hot, the kernel lowers the CPU speed and everything slows down.

## looksmgr

An app on the Home screen with:

- **Resolution:** Low (828 × 1702) or High (1170 × 2406). Changing it needs a restart.
- **Fast Look:** on by default. It turns Liquid Glass off in the whole system and gives the Home screen and Control Centre flat tints over one shared blur. Photos, Maps, App Store, Safari, Search and FaceTime keep the glass, because they crash or lose parts of the screen without it.
- **Liquid Glass:** Clear, Half or Tinted, when Fast Look is off.
- **Reduce Transparency** and **Reduce Motion.**

## Known problems

- Magnifier uses a lot of CPU (about two and a half cores) and was only tried in a dark room.
- Signing in to iCloud does not work: Apple's server refuses the phone. This project does not try to get around that.
- Calls and mobile data do not work. GPS does not work.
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

The flat look of the Home screen follows findings from the **noglass** tweak by meowfox ([jinsb.meowfox.net](https://jinsb.meowfox.net)). The code here is written anew.

Most of this port is the work of the Scion project, HakiOS, Apple's open-source XNU and Mesa. The USB disk and its service come from [baxino/scion-kernel](https://github.com/baxino/scion-kernel). See [NOTICE](NOTICE) and [LICENSE](LICENSE). This is an independent project, not affiliated with Apple or Samsung.
