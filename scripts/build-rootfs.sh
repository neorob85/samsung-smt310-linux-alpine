#!/bin/bash
# Build the Alpine Linux armv7 system: out/alpine.img.gz. Does not touch the tablet and needs no root.
# There is no password: root is locked, you log in with an SSH key or from the USB serial port.
#   SSH_KEY=~/.ssh/other.pub  public key to install (default: private/authorized_keys)
#   TIMEZONE=Europe/Rome      default UTC
#   EXTRA_PACKAGES="htop vim" more Alpine packages
. "$(dirname "$0")/common.sh"
if [ "$(id -u)" != 0 ]; then
	need unshare newuidmap mke2fs e2fsck gzip
	# user namespace with all the IDs mapped: files get the right owners without sudo
	exec unshare --map-root-user --map-auto "$0" "$@"
fi
KEY=${SSH_KEY:-$PRIVATE/authorized_keys}; TIMEZONE=${TIMEZONE:-UTC}
[ -s "$KEY" ] || die "no SSH public key: cp ~/.ssh/id_ed25519.pub private/authorized_keys"
! grep -q 'PRIVATE KEY' "$KEY" || die "$KEY is a PRIVATE key: use the .pub file"
[ -x "$APK" ] || die "run scripts/fetch-sources.sh first"
[ -d "$WORK/modules/lib/modules" ] || die "run scripts/build-kernel.sh first"
WIFI_MAC= BT_ADDR=
[ ! -f "$PRIVATE/addresses.conf" ] || . "$PRIVATE/addresses.conf"
[ -n "$WIFI_MAC" ] || echo "warning: no private/addresses.conf: the Wi-Fi address will change at every start"
umask 022; mkdir -p "$OUT"; R=$(mktemp -d "$WORK/rootfs-XXXXXX"); chmod 755 "$R"; trap 'rm -rf "$R" "$WORK/alpine.img"' EXIT
PKG="alpine-base openrc busybox-openrc busybox-extras eudev udev-init-scripts-openrc kmod dbus iwd iwd-openrc bluez bluez-openrc bluez-btmgmt
 openresolv wireless-regdb openssh-server openssh-server-common-openrc tzdata ca-certificates e2fsprogs e2fsprogs-extra
 zram-init zram-init-openrc i2c-tools evtest v4l-utils alsa-utils alsa-ucm-conf linux-firmware-s5p-mfc"
"$APK" --root "$R" --initdb --arch armv7 --keys-dir "$ROOT/keys/alpine" \
	-X "$ALPINE_MIRROR/$ALPINE/main" -X "$ALPINE_MIRROR/$ALPINE/community" --update-cache add $PKG ${EXTRA_PACKAGES:-}
printf '%s\n' "https://dl-cdn.alpinelinux.org/alpine/$ALPINE/main" "https://dl-cdn.alpinelinux.org/alpine/$ALPINE/community" > "$R/etc/apk/repositories"

echo smt310 > "$R/etc/hostname"
printf '127.0.0.1\tlocalhost smt310\n' > "$R/etc/hosts"
# Bluetooth name (by default BlueZ calls itself "BlueZ <version>")
sed -i 's/^#Name = BlueZ$/Name = smt310/' "$R/etc/bluetooth/main.conf"
grep -qx 'Name = smt310' "$R/etc/bluetooth/main.conf" || die "cannot set the Bluetooth name in main.conf"
[ -e "$R/usr/share/zoneinfo/$TIMEZONE" ] || die "unknown time zone: $TIMEZONE"
ln -sf "/usr/share/zoneinfo/$TIMEZONE" "$R/etc/localtime"; echo "$TIMEZONE" > "$R/etc/timezone"
cp -r "$ROOT"/rootfs/. "$R/"; mkdir -p "$R/etc/udev/rules.d"
chmod 755 "$R"/etc/init.d/{bt-address,expand-rootfs,usb-dhcp} "$R/usr/local/sbin/usb-serial-shell" "$R/usr/local/bin/camera-setup"
mkdir -p "$R/root/.ssh"; chmod 700 "$R/root" "$R/root/.ssh"; install -m600 "$KEY" "$R/root/.ssh/authorized_keys"
# this tablet's own addresses: the drivers do not read them from EFS
if [ -n "$WIFI_MAC" ]; then
	printf 'ACTION=="add", SUBSYSTEM=="net", KERNEL=="wlan0", RUN+="/sbin/ip link set dev wlan0 address %s"\n' "$WIFI_MAC" > "$R/etc/udev/rules.d/70-wlan0-mac.rules"
fi
printf '# this tablet'"'"'s Bluetooth address; empty: keep the generic one of the chip\nBT_ADDR="%s"\n' "$BT_ADDR" > "$R/etc/conf.d/bt-address"
mkdir -p "$R/lib/modules" "$R/lib/firmware/brcm"
cp -r "$WORK"/modules/lib/modules/. "$R/lib/modules/"
cp "$WORK"/firmware/brcm/* "$R/lib/firmware/brcm/"
rm -f "$R/etc/machine-id"   # created on first boot

env -i PATH=/usr/sbin:/usr/bin:/sbin:/bin HOME=/root /usr/sbin/chroot "$R" /bin/sh -e <<'C' || die "cannot run armv7 programs: install qemu-user-static and binfmt-support"
sed -i 's/^root:[^:]*:/root:*:/' /etc/shadow
for s in devfs dmesg udev udev-trigger; do rc-update -q add $s sysinit; done
for s in modules hwclock hostname bootmisc sysctl networking loopback syslog; do rc-update -q add $s boot; done
for s in dbus iwd bt-address bluetooth sshd ntpd zram-init usb-dhcp expand-rootfs; do rc-update -q add $s default; done
for s in mount-ro killprocs savecache; do rc-update -q add $s shutdown; done
C
I=$WORK/alpine.img; rm -f "$I"; truncate -s "${IMAGE_MIB}M" "$I"
mke2fs -q -t ext4 -L alpine -m 1 -d "$R" "$I" || die "the system does not fit: raise IMAGE_MIB in scripts/common.sh"
e2fsck -fn "$I" >/dev/null 2>&1 || die "the file system has errors"
sha256sum "$I" | cut -d' ' -f1 > "$OUT/alpine.img.sha256"
gzip -c "$I" > "$OUT/alpine.img.gz"
ls -l "$OUT/alpine.img.gz"
echo "This image contains YOUR addresses and SSH key: do not share it."
