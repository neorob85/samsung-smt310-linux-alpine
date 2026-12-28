#!/bin/bash
# Read this tablet's Wi-Fi and Bluetooth addresses from the EFS backup into private/addresses.conf.
. "$(dirname "$0")/common.sh"
need debugfs
umask 077
E=${1:-$PRIVATE/backup/EFS.img}
[ -s "$E" ] || die "$E not found: run scripts/backup-emmc.sh first"
addr() { debugfs -R "cat $1" "$E" 2>/dev/null | tr a-f A-F | grep -aoE '([0-9A-F]{2}:){5}[0-9A-F]{2}' | head -n1; }
W=$(addr /wifi/.mac.info) || die "no Wi-Fi address in EFS"
B=$(addr /bluetooth/bt_addr) || die "no Bluetooth address in EFS"
mkdir -p "$PRIVATE"
printf 'WIFI_MAC=%s\nBT_ADDR=%s\n' "$W" "$B" > "$PRIVATE/addresses.conf"
echo "saved in private/addresses.conf"
