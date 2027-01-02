# Instructions for coding agents

You are helping someone build iOS 27.2.1 for their own **Samsung Galaxy S9+ SM-G965F (star2lte, Exynos 9810)** and install it. Read `INSTALL.md`, `docs/PROPRIETARY-FILES.md` and `TESTING.md` before you start. Tell the user in plain words what works and what does not.

## Safety rules

1. Write only to **BOOT** and **USERDATA**, and only through `tools/ios27/s9/flash.sh`. Never write to the bootloader, EFS, CPEFS, RADIO, PARAM, the partition table or RECOVERY.
2. Pass the phone's serial to every `adb` command. Never act on another connected device.
3. Before writing USERDATA, tell the user that it erases everything stored in Android, and wait for a clear yes. Do not set `ERASE=yes` on your own.
4. Do not install until `boot.img` and `recovery.img` are saved and the user has an EFS backup.
5. If a check fails (checksum, build number, size, "refused"), stop and find out why. Never remove the check, change the expected value or use another iOS build.
6. Never upload, commit or paste images, firmware, EFS data, serials or passwords. Never ask for an Apple ID password or a Wi-Fi password.
7. Do not add `uv=` (lower CPU voltage) to the boot line. It depends on the individual chip and can corrupt data silently.

## What only the user can do

- unlock the bootloader and install TWRP
- sign in to download Xcode and the Kernel Debug Kit
- type the Mac's administrator password for `sudo`
- confirm the erase
- hold the phone's buttons

## Steps

You need an Apple silicon Mac with about 110 GB free. Work in order. Do not go on until the check passes.

| Step | Do | Check |
| --- | --- | --- |
| 1. Phone | Phone in TWRP. `scripts/pull-from-phone.sh SERIAL from-phone` | "SHA-256 checked" for BOOT and RECOVERY |
| 2. Tools | Install what `INSTALL.md` section 1 lists | each program prints its version |
| 3. Kernel | `scripts/build-kernel.sh` | prints a SHA-256, exits 0 |
| 4. Apple files | `docs/PROPRIETARY-FILES.md` section 1 | the four SHA-256 values match |
| 5. Libraries | `INSTALL.md` section 3 | `overlay/System/Library/Extensions/StarbiteMetal.bundle` exists |
| 6. Root | `INSTALL.md` section 4 | the last lines report no FAIL; `99-zs9plus: done` is in the log |
| 7. Boot image | `INSTALL.md` section 5 | the command line is at most 607 bytes |
| 8. Install | `INSTALL.md` section 6 | every write is read back and compared |
| 9. First start | Watch the USB console | the lock screen appears, normally within a few minutes |

`tools/ios27/s9/doctor.sh` lists what the Mac lacks. It was written for the S9, so its lines about `devices/starlte` do not apply. The S9+ uses `devices/star2lte`.

## Traps

- `sudo` drops your environment. Put every variable on the `sudo` line itself.
- Always give the root build `IOS27_BUILD=24B156` and `FIRMWARE_DEVICE=star2lte`.
- The boot image and the root belong together. This kernel loads `/usr/lib/s9sb.dylib` and `/usr/lib/kb.dylib`, so an S9 root or an older root will not reach the Home screen. After every root build, make the boot image again.
- Building the kernel without errors is not proof that the patches are in. `build-kernel.sh` checks for this; keep that check.
- `flash-guard-test.py` fails four tests on macOS unless you run it with `TMPDIR=/private/tmp`.
- `git apply --check` with patches 0001 and 0003 together reports a false error. Apply them, as the script does.
- Do not measure speed in the first minutes after a start or when the phone is hot.

## Getting back

- **Console.** The phone is a USB serial port (`/dev/cu.usbmodem*` on a Mac). Sending `return` restarts it into TWRP; `tools/ios27/s9/to-recovery.sh` does that.
- **Buttons.** Hold Volume Down + Power for about 10 seconds. When the screen goes black, hold Volume Up + Bixby + Power until TWRP appears.
- **The phone restarts every 30 to 40 seconds.** SpringBoard is probably crashing. Go to TWRP and check that the boot image and the root come from the same build. Adding `s9sb=0` to the boot line leaves out `s9sb.dylib`.
- **Back to Android.** Write the saved `boot.img` to BOOT with `flash.sh SERIAL boot`, then format data in TWRP.

## Changing the code

- XNU's own files are changed by `patches/0002` and `patches/0004`, applied inside `work/scion-kernel/build/dxb-12377/xnu`. Drivers and tools are changed by `0001` and `0003`, in `work/scion-kernel`.
- The build copies `drivers/` over the XNU tree. Edit a driver in `drivers/`, or your change disappears.
- Test a new library before you rely on it at startup. Three SpringBoard crashes in a row restart the phone.
- Say what you tested on a phone and what you did not, and update `TESTING.md`.
