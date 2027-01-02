#!/bin/bash
# build-kernel.sh [WORKDIR]: the Galaxy S9+ iOS 27 kernel from public sources plus this repository's patches.
# Needs an Apple silicon Mac, DEVELOPER_DIR (Xcode), KDKROOT (Apple's Kernel Debug Kit 26.5, 25F71, unpacked), and jq, gum, xcodes,
# cmake, ninja, git, python3 from Homebrew (or in a directory named by TOOLS_BIN). Result: WORKDIR/scion-kernel/hakios-kernel
set -euo pipefail
HERE=$(cd "$(dirname "$0")/.." && pwd); W=${1:-$HERE/work}; J=${JOBS:-4}
SCION=5a71d08647b47ae160189fb4e99faa44806682f5
: "${DEVELOPER_DIR:?set it to an Xcode}" "${KDKROOT:?set it to the unpacked Kernel Debug Kit 26.5 (25F71)}"
mkdir -p "$W"; W=$(cd "$W" && pwd); K=$W/scion-kernel
if [ ! -d "$K/.git" ]; then
	git clone -q --filter=blob:none --no-checkout https://github.com/Scion-Project/scion-kernel.git "$K"
	git -C "$K" checkout -q "$SCION"
fi
[ "$(git -C "$K" rev-parse HEAD)" = "$SCION" ] || { echo "$K is not at $SCION" >&2; exit 1; }
cd "$K"
if [ ! -f .s9plus-1 ]; then git apply --whitespace=nowarn "$HERE/patches/0001-scion-kernel-s9plus.patch" "$HERE/patches/0003-userspace-s9plus.patch"; touch .s9plus-1; fi
[ -d devices/star2lte/configs ] || python3 tools/hakios-device.py sync star2lte
[ -f .config ] || python3 tools/hakios-config.py defconfig star2lte_defconfig
export OS_PROFILE=ios-27 STAR2_CAMERA=1
if [ ! -f .s9plus-2 ]; then        # the profile's XNU tree is made first, then patched
	ROOT=$K; DXB_WHO=s9plus; . tools/ios27/dxb-common.sh; dxb_env; dxb_setup
	git -C "$DXB/xnu" apply --whitespace=nowarn "$HERE/patches/0002-xnu-s9plus.patch" "$HERE/patches/0004-xnu-s9plus-january.patch"; touch .s9plus-2
fi
# darwin-xnu-build sets its own PATH, with Homebrew's directory and no other: tools kept elsewhere (TOOLS_BIN) are added to it
grep -q 'TOOLS_BIN' build/dxb-12377/build.sh ||
	sed -i '' 's|{SYSTEM_PATHS}${HOMEBREW_PATHS}"|{SYSTEM_PATHS}${HOMEBREW_PATHS}${TOOLS_BIN:+:$TOOLS_BIN}"|' build/dxb-12377/build.sh
make kernel JOBS="$J"
grep -aq 'a double tap: the screen on' hakios-kernel || { echo "the kernel lacks this repository's changes" >&2; exit 1; }
shasum -a 256 hakios-kernel
