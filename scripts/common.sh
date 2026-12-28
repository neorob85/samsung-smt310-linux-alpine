# Shared settings, sourced by the other scripts.
set -euo pipefail
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
WORK=$ROOT/work OUT=$ROOT/out PRIVATE=$ROOT/private
PATH=$PATH:/usr/sbin:/sbin

KERNEL_VERSION=7.2.9
KERNEL_URL=https://cdn.kernel.org/pub/linux/kernel/v7.x/linux-$KERNEL_VERSION.tar.xz
KERNEL_SHA256=b4c5dfbe51a364a6c7f03869200f88c8e1f77403539005f14b7fc6bc91b8d8ba
KERNEL=$WORK/linux-$KERNEL_VERSION
DTB=samsung/exynos4212-tab3-wifi8.dtb

# Samsung's Wi-Fi and Bluetooth firmware, the same files postmarketOS uses. Not distributed here.
FIRMWARE_URL=https://raw.githubusercontent.com/gr8nole/proprietary_vendor_samsung/38ea48dbc6a683874aaf3376b63fc97ff3823459

ALPINE=v3.25
ALPINE_MIRROR=${ALPINE_MIRROR:-https://dl-cdn.alpinelinux.org/alpine}
APK=$WORK/apk.static
APK_URL=https://gitlab.alpinelinux.org/api/v4/projects/5/packages/generic/v3.0.14/x86_64/apk.static
APK_SHA256=902685f072ab0f410e0755e7523566d3e7f9959c34c19b5ea98742c1b59d9bd4

BOOT_SIZE=8388608      # bytes in the BOOT partition
IMAGE_MIB=1024         # size of the Alpine image; it grows to the whole partition on first boot
TABLET_IP=172.16.42.1  # the tablet, on the USB network

die() { echo "error: $*" >&2; exit 1; }
need() { local c; for c; do command -v "$c" >/dev/null || die "missing program: $c (see docs/INSTALL.md, step 1)"; done; }

# Run a command as root on the tablet, in TWRP. Old versions of adb do not return its exit status.
twrp() {
	local o
	o=$(adb shell "( set -e; $1 ) 2>&1; echo \"STATUS=\$?\"" | tr -d '\r') || return 1
	printf '%s\n' "$o" | sed '$d'
	[ "${o##*$'\n'}" = STATUS=0 ]
}

# Stop unless the tablet is an SM-T310 running TWRP.
check_twrp() {
	need adb
	[ "$(adb get-state 2>/dev/null || true)" = recovery ] || die "the tablet is not in TWRP (check with: adb devices)"
	local m; m=$(twrp 'getprop ro.product.model; getprop ro.product.device; cat /proc/cmdline') || die "adb does not answer"
	grep -qE 'SM-T310|lt01wifi' <<< "$m" || die "this is not an SM-T310"
	[ "$(twrp 'id -u 2>/dev/null || echo 0')" = 0 ] || die "adb is not root"
}

# part NAME: device name (mmcblk0pN) of a partition, found by name in the GPT
part() {
	local p; p=$(twrp "for p in /sys/block/mmcblk0/mmcblk0p*; do if grep -qx PARTNAME=$1 \$p/uevent; then basename \$p; fi; done") || die "cannot read the partitions"
	[[ $p =~ ^mmcblk0p[0-9]+$ ]] || die "partition $1 not found"
	echo "$p"
}
