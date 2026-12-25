# Build and install

This page has the S9+ commands in order. The background is in Scion's [iOS 27 on a Galaxy S9](https://github.com/Scion-Project/scion-kernel/blob/5a71d08647b47ae160189fb4e99faa44806682f5/docs/ios27/INSTALL-S9.md). **Read that page first**, but use the commands here.

> **Warning**
> - This is only for the **SM-G965F** (Exynos). Snapdragon models have different hardware.
> - Installing the system **erases USERDATA**, which holds everything stored in Android.
> - You need an unlocked bootloader and TWRP in recovery.
> - Back up BOOT and EFS, and keep both on your computer. Never write to the bootloader, EFS or the partition table.
> - Do not share what you build. The images contain Apple's files and Samsung's firmware.

## 1. What you need

- An Apple silicon Mac with about **110 GB free**
- Homebrew, and the tools below
- Xcode. Scion's guide asks for **16.4** for the graphics libraries. The kernel and the S9+ libraries here were built with 27.2
- Apple's Kernel Debug Kit 26.5 (25F71)
- Android's `adb` and a USB cable

```sh
brew install jq gum xcodes cmake ninja meson bison flex llvm zstd
brew install --cask android-platform-tools
brew install blacktop/tap/ipsw
python3 -m venv ~/s9plus-venv && ~/s9plus-venv/bin/pip install numpy ziglang
```

Set these in every new terminal:

```sh
export DEVELOPER_DIR=/Applications/Xcode_16.4.app/Contents/Developer
export KDKROOT=/path/to/KDK_26.5_25F71.kdk
export PY=$HOME/s9plus-venv/bin/python
export IOS27_BUILD=24B156
```

**Before you change anything on the phone**, save what is on it. Start it in TWRP, find its serial with `adb devices`, and run:

```sh
EFS=1 scripts/pull-from-phone.sh SERIAL from-phone
```

[docs/PROPRIETARY-FILES.md](docs/PROPRIETARY-FILES.md) explains what this saves and lists every other file you need.

## 2. Kernel

```sh
scripts/build-kernel.sh
cd work/scion-kernel
```

The script clones the Scion kernel at the commit these patches were made for, applies the three patches and builds `hakios-kernel`. The build step took about 10 minutes on the test Mac. **Run all the commands below from `work/scion-kernel`.**

## 3. Apple's files and the libraries

```sh
tools/ios27/s9/fetch-apple-inputs.sh /path/to/iPhone12,1_27.2.1_24B156_Restore.ipsw inputs
tools/ios27/s9/build-overlay.sh inputs overlay
```

Compare the checksums in `inputs/SOURCE.txt` with [the expected ones](docs/PROPRIETARY-FILES.md#1-from-apple).

```sh
mkdir -p /tmp/sysos
hdiutil attach -readonly -nobrowse -imagekey diskimage-class=CRawDiskImage -mountpoint /tmp/sysos inputs/systemos.dmg
tools/ios27/s9/prepare-root-inputs.sh /tmp/sysos/System/Library/Caches/com.apple.dyld overlay
hdiutil detach /tmp/sysos
```

## 4. Root image

```sh
sudo PY=$PY DEVELOPER_DIR=$DEVELOPER_DIR IOS27_BUILD=24B156 STRICT=1 SCION_CA_DEEP=0 \
    FIRMWARE_DEVICE=star2lte FIRMWARE_DIR=$PWD/devices/star2lte/firmware \
    METAL_EVERYWHERE=1 MTL2_NATIVE=1 ENABLE_METAL_CA=1 ENABLE_WIFI=1 ENABLE_AUDIO_BT=1 \
    ENABLE_SENSORS=1 ENABLE_CAMERA=1 ENABLE_MODEM=0 \
    tools/ios27/s9/build-root.sh inputs
```

Keep every setting on the `sudo` line: `sudo` drops the others. To start at the higher resolution, add `S9PLUS_SCREEN="1170 2406"`.

The result is `tools/ios27/fullroot/out/root-full.img`, with a small `root-full.img.inject` beside it.

The last step of the build, `99-zs9plus.sh`, comes from this repository. It runs by itself and adds:

- the S9+ libraries
- looksmgr, in `/Applications`
- the shared cache changes
- four microphone channels, and a fix so that Bluetooth can be switched off without a crash

## 5. Boot image

Make it **after** the root, and again after every new root:

```sh
tools/ios27/s9/build-loader.sh
tools/ios27/s9/make-boot-image.sh --board star2lte --kernel hakios-kernel \
    --donor-adt inputs/n104ap.adt --template ../../from-phone/boot.img \
    --cmdline-file tools/ios27/cmdline/star2lte-s9plus.txt \
    --inject-record tools/ios27/fullroot/out/root-full.img.inject \
    --out out/xnu-boot-s9plus.img
```

`from-phone/boot.img` must be the phone's Android BOOT, saved in section 1.

**The boot image and the root must come from the same build.** This kernel loads `s9sb.dylib` and `kb.dylib`, so with a root that lacks them iOS will not reach the Home screen.

## 6. Install

With the phone in TWRP:

```sh
tools/ios27/s9/flash.sh SERIAL info
tools/ios27/s9/flash.sh SERIAL root tools/ios27/fullroot/out/root-full.img
tools/ios27/s9/flash.sh SERIAL boot out/xnu-boot-s9plus.img reboot
```

- `info` only reads. Stop if it refuses anything.
- `root` asks you to type `ERASE`, then erases Android's data and writes iOS.
- `boot` writes the boot image and starts the phone.

The first start is slower than later ones. The log is on the phone's USB serial port: `screen /dev/cu.usbmodem*`.

**To return to TWRP**, run `tools/ios27/s9/to-recovery.sh`, or hold Volume Down + Power until the screen goes black and then Volume Up + Bixby + Power.

**To return to Android**, write your saved BOOT with `flash.sh SERIAL boot ../../from-phone/boot.img`, then format data in TWRP. Keep TWRP installed: it is the way back if iOS does not start.

## Voltage

The boot line uses the safer GPU voltage setting and leaves the CPU voltage alone. The test phone normally runs with the CPU 6% lower (`uv=606`). That value depends on the individual chip: too low a voltage causes silent calculation errors or freezes. Do not copy it without a long stress test.
