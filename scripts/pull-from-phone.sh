#!/bin/bash
# pull-from-phone.sh SERIAL [OUTDIR] : copies from YOUR OWN Galaxy S9+ (SM-G965F), started in TWRP, what the build needs. It only reads.
#   OUTDIR/boot.img, recovery.img      the two partitions, checked by SHA-256
#   OUTDIR/vendor/                     Samsung's and Broadcom's firmware, for FIRMWARE_FROM
#   OUTDIR/efs-PRIVATE.img             only with EFS=1: a backup of the phone's identity (IMEI, addresses). Never share it
# SERIAL is what `adb devices` shows. ADB=<path> if adb is not on PATH. Run it BEFORE installing anything: boot.img must be Android's.
set -euo pipefail
export MSYS_NO_PATHCONV=1
S=${1:?usage: pull-from-phone.sh SERIAL [OUTDIR]}; OUT=${2:-from-phone}; ADB=${ADB:-adb}
die() { echo "pull-from-phone: $*" >&2; exit 1; }
sh_() { "$ADB" -s "$S" shell "$1" </dev/null | tr -d '\r'; }
sum() { if command -v sha256sum >/dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -c1-64; }
[ "$("$ADB" -s "$S" get-state 2>/dev/null | tr -d '\r')" = recovery ] || die "$S is not in TWRP"
case $(sh_ 'getprop ro.product.device') in star2lte*) ;; *) die "this is not a Galaxy S9+ (star2lte)" ;; esac
umask 077; mkdir -p "$OUT/vendor/wifi"
part() { # NAME FILE
	"$ADB" -s "$S" exec-out "dd if=/dev/block/by-name/$1 bs=1048576 2>/dev/null" </dev/null > "$2.part"
	[ "$(sum "$2.part")" = "$(sh_ "sha256sum /dev/block/by-name/$1" | cut -c1-64)" ] || die "$1: the copy differs"
	mv "$2.part" "$2"; echo "$1 -> $2 ($(wc -c < "$2" | tr -d ' ') bytes, SHA-256 checked)"
}
part BOOT "$OUT/boot.img"; part RECOVERY "$OUT/recovery.img"
[ "$(head -c 8 "$OUT/boot.img")" = 'ANDROID!' ] || die "BOOT does not hold an Android boot image"
if [ "${EFS:-}" = 1 ]; then part EFS "$OUT/efs-PRIVATE.img"; fi
M=/tmp/s9p-vendor; trap 'sh_ "umount $M 2>/dev/null; rmdir $M 2>/dev/null" >/dev/null 2>&1 || true' EXIT
sh_ "mkdir -p $M; mount -t ext4 -o ro /dev/block/by-name/VENDOR $M; ls $M/firmware >/dev/null && echo mounted" | grep -q mounted ||
	die "cannot read VENDOR. The build can download the firmware instead: docs/PROPRIETARY-FILES.md"
"$ADB" -s "$S" pull "$M/firmware" "$OUT/vendor/" </dev/null | tail -1
"$ADB" -s "$S" pull "$M/etc/wifi/." "$OUT/vendor/wifi/" </dev/null | tail -1
"$ADB" -s "$S" pull "$M/bin/hw/gpsd" "$OUT/vendor/gpsd" </dev/null | tail -1
echo "done. These files are Samsung's, Broadcom's and yours: do not publish them."
