#!/bin/bash
# Download the kernel, apply our patches, download the firmware and Alpine's package tool.
. "$(dirname "$0")/common.sh"
need curl sha256sum tar xz patch
[ "$(uname -m)" = x86_64 ] || die "these scripts expect an x86_64 PC"
mkdir -p "$WORK/firmware/brcm"

get() { # URL file sha256
	if ! echo "$3  $2" | sha256sum -c --status 2>/dev/null; then
		curl -fL --progress-bar -o "$2.part" "$1"
		echo "$3  $2.part" | sha256sum -c --status || die "wrong checksum: $1"
		mv "$2.part" "$2"
	fi
}

echo "== Linux $KERNEL_VERSION (about 150 MB)"
get "$KERNEL_URL" "$WORK/linux-$KERNEL_VERSION.tar.xz" "$KERNEL_SHA256"
SUM=$(cat "$ROOT"/patches/*.patch | sha256sum | cut -d' ' -f1)
if [ "$(cat "$KERNEL/.smt310-patched" 2>/dev/null || true)" = "$SUM" ]; then
	echo "patches already applied"
else
	# start again from the clean sources: the tree may have an older version of the patches
	rm -rf "$KERNEL"; tar -C "$WORK" -xf "$WORK/linux-$KERNEL_VERSION.tar.xz"
	for p in "$ROOT"/patches/*.patch; do echo "  $(basename "$p")"; patch -d "$KERNEL" -p1 -s --no-backup-if-mismatch < "$p"; done
	echo "$SUM" > "$KERNEL/.smt310-patched"
fi

echo "== Wi-Fi and Bluetooth firmware"
F=$WORK/firmware/brcm
get "$FIRMWARE_URL/lt01wifi/proprietary/system/etc/wifi/bcmdhd_sta.bin_b2" "$F/brcmfmac4334-sdio.samsung,t310.bin" 3f7348c888f8165a1659289c339347118458ada337d0c898faa25f5c4ac48e6e
get "$FIRMWARE_URL/lt01wifi/proprietary/system/etc/wifi/nvram_net.txt" "$F/brcmfmac4334-sdio.samsung,t310.txt" cc23c4693a8868335b50de8358e80fab78307dbc0b1dfbf12880f8aef7eb8e70
get "$FIRMWARE_URL/lt01-common/proprietary/system/bin/bcm4334.hcd" "$F/BCM4334B0.hcd" df6b8c588164a6be1766b9386204799a722eca291ed461a9645902412d53cde7

echo "== apk.static"
get "$APK_URL" "$APK" "$APK_SHA256"; chmod 755 "$APK"
echo "sources ready in $WORK"
