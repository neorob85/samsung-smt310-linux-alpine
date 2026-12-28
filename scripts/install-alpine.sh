#!/bin/bash
# With the tablet in TWRP: write Alpine to USERDATA and the kernel to BOOT, and check both.
# ERASES all Android user data. Does not touch SYSTEM, RECOVERY, EFS, PARAM or the bootloader.
. "$(dirname "$0")/common.sh"
for f in alpine.img.gz alpine.img.sha256 boot.img; do [ -s "$OUT/$f" ] || die "out/$f is missing: build it first"; done
[ -s "$PRIVATE/backup/SHA256SUMS" ] || die "no backup: run scripts/backup-emmc.sh first"
(cd "$PRIVATE/backup" && sha256sum -c --quiet SHA256SUMS) || die "the backup is damaged"
check_twrp
U=$(part USERDATA)
B=$(part BOOT)
SECTORS=$(twrp "cat /sys/block/mmcblk0/$U/size"); [ "$SECTORS" -gt 10000000 ] || die "unexpected size of $U"
[ "$(twrp "cat /sys/block/mmcblk0/$B/size")" = $((BOOT_SIZE / 512)) ] || die "unexpected size of $B"
echo "This ERASES $U (USERDATA, $((SECTORS / 2097152)) GiB: Android's apps and files) and replaces $B (BOOT)."
read -rp "Type ERASE to continue: " a; [ "$a" = ERASE ] || die "cancelled"

# In pieces: on this tablet adb can drop during long transfers
T=/tmp/smt310; D=$(mktemp -d); trap 'rm -rf "$D"' EXIT
split -b 32M "$OUT/alpine.img.gz" "$D/part-"
twrp "rm -rf $T; mkdir -p $T" || die "cannot write to $T"
put() { # file: copy it and check it, up to 5 times
	local n s; n=$(basename "$1"); s=$(sha256sum < "$1" | cut -d' ' -f1)
	for _ in 1 2 3 4 5; do
		adb push "$1" "$T/$n" >/dev/null 2>&1 && [ "$(twrp "sha256sum $T/$n" | grep -oE '[0-9a-f]{64}')" = "$s" ] && { echo "  $n"; return 0; }
		sleep 3; timeout 30 adb wait-for-recovery || true
	done
	die "cannot copy $n: check the cable. Nothing was written to the eMMC"
}
echo "== copying to the tablet's memory"
for f in "$D"/part-*; do put "$f"; done
put "$OUT/boot.img"

echo "== writing Alpine to $U"
twrp "umount /sdcard 2>/dev/null || true; umount /data 2>/dev/null || true; if grep -q '^/dev/block/$U ' /proc/mounts; then echo '$U is mounted'; exit 1; fi" || die "cannot unmount $U. Nothing was written"
twrp "cat $T/part-* | gunzip -c | dd of=/dev/block/$U bs=1048576; sync; echo 3 > /proc/sys/vm/drop_caches" || die "writing $U failed. BOOT was not touched"
S=$(twrp "dd if=/dev/block/$U bs=1048576 count=$IMAGE_MIB 2>/dev/null | sha256sum" | grep -oE '[0-9a-f]{64}') || S=
[ "$S" = "$(cat "$OUT/alpine.img.sha256")" ] || die "$U does not match the image: run this script again. BOOT was not touched"

echo "== writing the kernel to $B"
twrp "dd if=$T/boot.img of=/dev/block/$B bs=1048576; sync; echo 3 > /proc/sys/vm/drop_caches" || die "writing $B failed: do not restart, run this script again"
S=$(twrp "head -c $(stat -c%s "$OUT/boot.img") /dev/block/$B | sha256sum" | grep -oE '[0-9a-f]{64}') || S=
[ "$S" = "$(sha256sum < "$OUT/boot.img" | cut -d' ' -f1)" ] || die "$B does not match boot.img: do not restart, run this script again"
twrp "rm -rf $T" || true
echo "Installed. Start it with: adb reboot"
