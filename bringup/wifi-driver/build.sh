#!/bin/bash
# Builds the RTL8188EU wifi driver for the handheld's vendor kernel
# (5.10.160-g3ee18cae74dc-dirty, arm64). The vendor firmware ships no Realtek
# wifi driver, and the vendor kernel source is not published, so this builds
# against Rockchip's public 5.10.160 tree with the kernel configuration read
# off the device (docs/stock-firmware-report/kernel-config.txt).
#
# Run inside a debian:bookworm container with a work directory mounted at
# /build and the device's kernel configuration copied to /build/vendor.config:
#
#   docker run --rm -v "$WORK":/build debian:bookworm bash /build/build.sh
#
# Output: /build/8188eu.ko
set -euo pipefail
cd /build
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq --no-install-recommends build-essential gcc-aarch64-linux-gnu bc flex bison \
  libssl-dev libelf-dev git kmod python3 ca-certificates cpio rsync >/dev/null
export ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu-
REL=5.10.160-g3ee18cae74dc-dirty

[ -d kernel/.git ] || git clone -q --depth 1 -b rk-5.10-rkr6 https://github.com/armbian/linux-rockchip kernel
[ -d rtl8188eus/.git ] || git clone -q --depth 1 https://github.com/aircrack-ng/rtl8188eus rtl8188eus
git -C kernel log -1 --format='kernel source: %H %cd'
git -C rtl8188eus log -1 --format='driver source: %H %cd'

cd kernel
cp ../vendor.config .config
make -s olddefconfig
scripts/config --disable LOCALVERSION_AUTO --set-str LOCALVERSION "-g3ee18cae74dc-dirty"
make -s olddefconfig
touch .scmversion
# what did this source tree change relative to the vendor's configuration?
diff <(grep -E '^CONFIG_' ../vendor.config | sort) <(grep -E '^CONFIG_' .config | sort) >../config.diff || true
echo "config lines differing: $(wc -l <../config.diff)"
make -s -j"$(nproc)" modules_prepare
echo "kernel release: $(cat include/config/kernel.release)"
[ "$(cat include/config/kernel.release)" = "$REL" ]

cd ../rtl8188eus
git checkout -q . && git clean -fdxq
# The vendor kernel is Android-derived: file-reading helpers sit in a symbol
# namespace, and a module that uses them without declaring it is refused.
printf '\nMODULE_IMPORT_NS(VFS_internal_I_am_really_a_filesystem_and_am_NOT_a_driver);\n' >>os_dep/linux/usb_intf.c
# No stack protector: its per-task canary offset comes from the kernel's
# internal task layout, which cannot be confirmed to match the vendor's build.
make -j"$(nproc)" KSRC=/build/kernel KVER="$REL" ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- \
  USER_EXTRA_CFLAGS=-fno-stack-protector modules 2>&1 | tail -n 40
ls -l 8188eu.ko
aarch64-linux-gnu-strip --strip-debug 8188eu.ko
cp 8188eu.ko /build/8188eu.ko
modinfo /build/8188eu.ko | grep -E "^(vermagic|depends|name|version|filename)"
modinfo /build/8188eu.ko | grep -ci "v0BDAp0179" | sed 's/^/alias matches for 0bda:0179: /'
aarch64-linux-gnu-nm -u /build/8188eu.ko | awk '{print $2}' | sort >/build/undefined-symbols.txt
echo "undefined symbols: $(wc -l </build/undefined-symbols.txt)"
echo BUILD_DONE
