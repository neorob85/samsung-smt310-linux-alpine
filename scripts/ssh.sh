#!/bin/bash
# SSH to the tablet over USB. Usage: ssh.sh [command]   (SSH_ID=~/.ssh/other to choose the private key)
. "$(dirname "$0")/common.sh"
# this is a direct USB cable: the host key is not checked
exec ssh ${SSH_ID:+-i "$SSH_ID" -o IdentitiesOnly=yes} -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
	-o LogLevel=ERROR -o ConnectTimeout=5 "root@$TABLET_IP" "$@"
