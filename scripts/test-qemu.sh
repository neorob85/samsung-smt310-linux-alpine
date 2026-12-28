#!/bin/bash
# Optional: start the kernel and Alpine in QEMU's Exynos4210 board. Does not touch the tablet.
# Tests the kernel, the initramfs and Alpine's services, NOT the tablet's hardware (no screen, USB or Wi-Fi).
# Errors about usb0 and the hardware clock are expected.   RESCUE=1 tests rescue mode.
. "$(dirname "$0")/common.sh"
need qemu-system-arm e2label
B=$WORK/kernel-build; I=$WORK/qemu-sd.img
[ -s "$OUT/alpine.img.gz" ] || die "run scripts/build-rootfs.sh first"
make -s -C "$KERNEL" O="$B" ARCH=arm LLVM="${LLVM:-$(command -v llvm-ar >/dev/null && echo 1 || echo "-$(clang -dumpversion | cut -d. -f1)")}" LOCALVERSION= samsung/exynos4210-smdkv310.dtb
gunzip -c "$OUT/alpine.img.gz" > "$I"; truncate -s 4G "$I"
[ -z "${RESCUE:-}" ] || e2label "$I" other
timeout "${1:-240}" qemu-system-arm -M smdkc210 -smp 2 -m 1G -display none -monitor none -no-reboot \
	-kernel "$B/arch/arm/boot/zImage" -dtb "$B/arch/arm/boot/dts/samsung/exynos4210-smdkv310.dtb" -initrd "$WORK/initramfs.cpio.xz" \
	-drive file="$I",if=sd,index=2,format=raw -append "console=ttySAC1,115200n8" -serial null -serial stdio || true
rm -f "$I"
