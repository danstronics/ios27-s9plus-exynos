# Files you must supply yourself

This repository contains no Apple software, Samsung firmware or device data. This page says where to get each file and how to check it. Keep all of them on your own computer.

| What | Where from | Used for |
| --- | --- | --- |
| iPhone 11 restore image, iOS 27.2.1 (24B156) | Apple's servers | the system, and the iPhone 11 device tree |
| Kernel Debug Kit 26.5 (25F71), Xcode | Apple's developer downloads | building the kernel and libraries |
| iOS 27.2 simulator | Xcode downloads it: `xcodebuild -downloadPlatform iOS` | optional: one network of Live Text, which the restore image holds only for the Neural Engine. `tools/ios27/s9plus/live-text-model.sh` copies it |
| BOOT partition | your phone | header and device-tree block of the boot image |
| Wi-Fi, Bluetooth, sensor, video, audio and GPS firmware | downloaded by the build, or your phone | the drivers |
| Camera sensor tables | downloaded by the kernel build | the cameras |

Not needed: Apple keys or certificates, an Apple account, files from a real iPhone, your EFS partition.

## 1. From Apple

**Restore image.** It must be `iPhone12,1`, build `24B156`, 10,977,415,204 bytes. The tools check offsets inside this exact build, so another version stops with an error. With [`ipsw`](https://github.com/blacktop/ipsw):

```sh
ipsw download ipsw --device iPhone12,1 --build 24B156
```

Then, from `work/scion-kernel`:

```sh
tools/ios27/s9/fetch-apple-inputs.sh /path/to/iPhone12,1_27.2.1_24B156_Restore.ipsw inputs
```

This unpacks and decrypts the three system images. The decryption key comes from Apple's public key service, so you need a network connection but no account. Expected SHA-256 values, as listed in `inputs/SOURCE.txt`:

| File | SHA-256 |
| --- | --- |
| `os.dmg` | `fc1e99eb48c1c4f733c1c0f5adee3f2ae42e54bf83bf8e55fb357495c94fa1ad` |
| `systemos.dmg` | `5dd6840557b06371956e2f3d94a527db853ac02c4714a17564e7a4cf98b9473e` |
| `appos.dmg` | `9c3cb1579bd2a740191d9c0d3345319ce4f6f960be0e872614fa4cfaee4de011` |
| `n104ap.adt` | `abece0d87aad2f469d6b6e71df25d52794ecc808832512c91a1ffbfe8e57025e` |

**Kernel Debug Kit and Xcode.** Download them from <https://developer.apple.com/download/all/> (a free account is enough). Unpack the kit without installing it: open the `.dmg`, then

```sh
pkgutil --expand-full /Volumes/Kernel*/KernelDebugKit.pkg /tmp/kdk     # the package's name may differ
find /tmp/kdk -name 'KDK_26.5_25F71.kdk'                               # this directory is KDKROOT
```

## 2. From your phone

Do this **before installing anything**, while BOOT is still Android's. Start the phone in TWRP, connect USB, and find its serial with `adb devices`:

```sh
scripts/pull-from-phone.sh SERIAL from-phone
```

Run it from the top of this repository. The script only reads. It copies:

- `boot.img`: use it as `--template`, and to go back to Android
- `recovery.img`: your TWRP
- `vendor/`: the phone's own firmware

Run it once more with `EFS=1` in front to back up EFS as well. **`efs-PRIVATE.img` holds the phone's IMEI and addresses.** Store it safely and never share it. The build does not use it.

**If BOOT is no longer Android's,** take `boot.img.lz4` from the `AP_...tar.md5` file of Samsung's stock firmware for your exact model, then unpack it:

```sh
tar -xf AP_*.tar.md5 boot.img.lz4 && lz4 -d boot.img.lz4 boot.img
```

This way has not been tried for this port. An image made with `recovery.img` as the template builds, but it has not been booted.

## 3. Firmware

**The simple way: do nothing.** `tools/hakios-device.py sync star2lte`, which the kernel script runs, brings the 24 firmware files from Scion's S9+ device repository. The root build checks each one against a fixed SHA-256 and stops if one is wrong. Check them yourself, from `work/scion-kernel`:

```sh
devices/star2lte/tools/fetch-firmware.sh --check
```

**From your own phone instead:**

```sh
devices/star2lte/tools/fetch-firmware.sh --force --from ../../from-phone/vendor
```

It uses the phone's file where the checksum matches and downloads the rest from public vendor repositories at fixed commits. Add `--offline` to forbid downloads.

On a phone with vendor build `G965FXXUHFVG4`, 16 files matched and 8 had to be downloaded:

| Kind | Files | On that phone |
| --- | --- | --- |
| Audio | 11: `calliope_*.bin`, `AP*_AUDIO_SLSI.bin`, `dsm*.bin`, `SoundBoosterParam.bin`, `cs47l92-dsp1-trace.wmfw` | all match |
| Video | `mfc_fw.bin` | matches |
| GPS | 3 pieces, cut from `/vendor/bin/hw/gpsd` | all match |
| Wi-Fi | `bcmdhd_sta.bin_b0` | matches |
| Wi-Fi | `bcmdhd_sta.bin_b2`, `bcmdhd_clm.blob`, 3 `nvram.txt_*` | another version: downloaded |
| Bluetooth | `bcm4361B2_murata.hcd`, `bcm4361B2_semco.hcd` | another version: downloaded |
| Sensors | `bcm_sensorhub_a1.bin` | not a file on the phone. It is made from a header in Samsung's GPL kernel source |

Do not replace a checksum to force another version in. Only the listed versions were tested.

## 4. Camera tables

`tools/mk-star2-setfiles.sh` runs during the kernel build. It downloads three headers of Samsung's GPL-2.0 kernel from the public [Apollo](https://github.com/ananjaser1211/Apollo) repository at a fixed commit and checks them. If your Mac is offline, the script prints the exact file names, checksums and the folder to put them in.

## Never publish

Never put these in a repository, an issue, a release or a chat:

- anything in `inputs/`, `overlay/` or `from-phone/`
- the finished boot and root images, which contain Apple's files and your firmware
- `efs-PRIVATE.img`, serial numbers, Wi-Fi names or passwords
