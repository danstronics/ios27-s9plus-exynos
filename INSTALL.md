# Build and install

This page covers only what differs on the S9+. The full procedure is Scion's [iOS 27 on a Galaxy S9](https://github.com/Scion-Project/scion-kernel/blob/5a71d08647b47ae160189fb4e99faa44806682f5/docs/ios27/INSTALL-S9.md). **Read all of it first.** It lists the tools, the disk space (about 110 GB) and the time you need.

> **Warning**
> - This is only for the **SM-G965F** (Exynos). Snapdragon models have different hardware.
> - Installing the system **erases USERDATA**, which holds everything stored in Android.
> - You need an unlocked bootloader and TWRP in recovery.
> - Back up BOOT and EFS from TWRP, and keep both on your computer. Never write to the bootloader, EFS or the partition table.
> - Do not share what you build. The images contain Apple's files and Samsung's firmware.

## 1. Kernel

On an Apple silicon Mac, with Xcode and Apple's Kernel Debug Kit 26.5 (25F71):

```sh
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
export KDKROOT=/path/to/KDK_26.5_25F71.kdk
scripts/build-kernel.sh
```

The script clones the Scion kernel into `work/scion-kernel` at the commit these patches were made for, applies the three patches, and leaves the kernel in `work/scion-kernel/hakios-kernel`. Run all the later commands from `work/scion-kernel`.

## 2. Your iOS files, the graphics libraries and the root

Follow sections 2, 4 and 5 of Scion's guide, using the iPhone 11 image of **iOS 27.2.1 (24B156)**. Other versions will not work: the system changes check for this exact build and stop if it differs.

Where the guide says `sync starlte`, use `sync star2lte`. Give the root build these settings, all on its own `sudo` line:

```sh
sudo PY=$PY DEVELOPER_DIR=$DEVELOPER_DIR IOS27_BUILD=24B156 STRICT=1 SCION_CA_DEEP=0 \
    FIRMWARE_DEVICE=star2lte FIRMWARE_DIR=$PWD/devices/star2lte/firmware \
    METAL_EVERYWHERE=1 MTL2_NATIVE=1 ENABLE_METAL_CA=1 ENABLE_WIFI=1 ENABLE_AUDIO_BT=1 \
    ENABLE_SENSORS=1 ENABLE_CAMERA=1 ENABLE_MODEM=0 \
    tools/ios27/s9/build-root.sh inputs
```

This repository adds a last step to the root build, `99-zs9plus.sh`. It runs by itself and adds:

- the S9+ libraries
- looksmgr, in `/Applications`
- the shared cache changes

To start at the higher resolution, add `S9PLUS_SCREEN="1170 2406"` to that line.

## 3. Boot image

Follow section 3 of Scion's guide **after** the root is built, with these differences for the S9+:

- Pass `--board star2lte`.
- Pass `--cmdline-file tools/ios27/cmdline/star2lte-s9plus.txt`.
- As `--template`, use the stock BOOT of your own S9+.
- Pass your root's `.inject` file with `--inject-record`.

**The boot image and the root must come from the same build.** This kernel loads `s9sb.dylib` and `kb.dylib`, so with a root that lacks them iOS will not reach the Home screen.

## 4. Flash

Follow the flashing sections of Scion's guide. Keep TWRP installed: it is the way back if iOS does not start. To return to Android, restore your BOOT backup and format data in TWRP.

## Voltage

The boot line uses the safer GPU voltage setting and leaves the CPU voltage alone. The test phone runs with the CPU 6% lower (`uv=606`). That value depends on the individual chip: too low a voltage causes silent calculation errors or freezes. Do not copy it without a long stress test.
