#!/bin/bash
# With the tablet in TWRP: copy the partitions that matter to private/backup. READ ONLY.
# Each one is read twice and compared. SYSTEM, CACHE and USERDATA (your apps and files) are NOT saved.
. "$(dirname "$0")/common.sh"
umask 077
check_twrp
DEST=$PRIVATE/backup
[ ! -e "$DEST" ] || die "$DEST already exists: rename it if you want a new backup"
mkdir -p "$DEST"

save() { # device MiB file
	local a b
	echo "  $3 ($2 MiB)"
	adb exec-out "dd if=/dev/block/$1 bs=1048576 count=$2 2>/dev/null" > "$DEST/$3"
	[ "$(stat -c%s "$DEST/$3")" = $(($2 * 1048576)) ] || die "$3: wrong size. Check the cable, delete $DEST and try again"
	a=$(sha256sum < "$DEST/$3" | cut -d' ' -f1)
	b=$(twrp "dd if=/dev/block/$1 bs=1048576 count=$2 2>/dev/null | sha256sum" | grep -oE '[0-9a-f]{64}') || die "$3: cannot read it again"
	[ "$a" = "$b" ] || die "$3: the two reads differ"
}
save mmcblk0 4 head.img            # GPT and Samsung's PIT
for e in EFS:20 PARAM:8 BOOT:8 RECOVERY:8; do p=$(part "${e%:*}"); save "$p" "${e#*:}" "${e%:*}.img"; done
e2fsck -fn "$DEST/EFS.img" >/dev/null 2>&1 || echo "note: EFS was in use; its journal is replayed when it is mounted"
(cd "$DEST" && sha256sum ./*.img > SHA256SUMS)
echo "BACKUP OK in $DEST. Copy it somewhere safe and keep it private."
