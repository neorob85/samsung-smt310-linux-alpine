#!/bin/bash
# Build kernel, device tree, modules and initramfs. Does not touch the tablet.
#   out/boot.img   for the BOOT partition
#   work/modules   modules, used by build-rootfs.sh
. "$(dirname "$0")/common.sh"
need make bc bison flex clang ld.lld cpio xz perl python3 depmod mkbootimg
[ -e "$KERNEL/.smt310-patched" ] || die "run scripts/fetch-sources.sh first"
# Debian names the LLVM tools llvm-ar-19 and so on: use the same version as clang
if [ -z "${LLVM:-}" ]; then
	if command -v llvm-ar >/dev/null; then LLVM=1; else LLVM=-$(clang -dumpversion | cut -d. -f1); fi
fi
[ "$LLVM" = 1 ] || need "llvm-ar$LLVM" "clang$LLVM" "ld.lld$LLVM"
B=$WORK/kernel-build; mkdir -p "$B" "$OUT"
export KBUILD_BUILD_USER=build KBUILD_BUILD_HOST=smt310   # do not put your user and PC names in the kernel
km() { make -s -C "$KERNEL" O="$B" ARCH=arm LLVM="$LLVM" LOCALVERSION= -j"$(nproc)" "$@"; }

echo "== configuration"
cp "$ROOT/config/smt310_defconfig" "$KERNEL/arch/arm/configs/"
km smt310_defconfig
# without these the tablet does not start, or Wi-Fi does not
for o in EXT4_FS=y DEVTMPFS=y ARM_APPENDED_DTB=y ARM_ATAG_DTB_COMPAT=y USB_CONFIGFS_NCM=y USB_CONFIGFS_ACM=y CRYPTO_CMAC=y BRCMFMAC=m; do
	grep -qx "CONFIG_$o" "$B/.config" || die "kernel option not applied: CONFIG_$o"
done

echo "== kernel (10 to 40 minutes)"
km zImage modules "$DTB"
rm -rf "$WORK/modules"
km INSTALL_MOD_PATH="$WORK/modules" INSTALL_MOD_STRIP=1 modules_install
rm -f "$WORK"/modules/lib/modules/*/{build,source}

echo "== initramfs"
A=$WORK/alpine-initramfs
[ -x "$A/bin/busybox.static" ] || "$APK" --root "$A" --initdb --usermode --arch armv7 --no-scripts \
	--keys-dir "$ROOT/keys/alpine" -X "$ALPINE_MIRROR/$ALPINE/main" --update-cache add busybox-static
R=$(mktemp -d); trap 'rm -rf "$R"' EXIT; chmod 755 "$R"
install -D -m755 "$A/bin/busybox.static" "$R/bin/busybox"
install -m755 "$ROOT/initramfs/init" "$R/init"
(cd "$R" && find . | LC_ALL=C sort | cpio -o -H newc --owner=0:0 --reproducible 2>/dev/null | xz -9 --check=crc32) > "$WORK/initramfs.cpio.xz"

echo "== boot image"
cat "$B/arch/arm/boot/zImage" "$B/arch/arm/boot/dts/$DTB" > "$WORK/zImage-dtb"
# the same addresses as Samsung's own images
mkbootimg --kernel "$WORK/zImage-dtb" --ramdisk "$WORK/initramfs.cpio.xz" --base 0x10000000 \
	--kernel_offset 0x8000 --ramdisk_offset 0x01000000 --second_offset 0x00f00000 --tags_offset 0x100 \
	--pagesize 2048 -o "$OUT/boot.img"
[ "$(stat -c%s "$OUT/boot.img")" -le $BOOT_SIZE ] || die "boot.img is larger than the BOOT partition"
echo "kernel $(cat "$B/include/config/kernel.release")"; ls -l "$OUT/boot.img"
