# Build and install, step by step

You need:

- a **Samsung SM-T310** charged to **at least 50%**;
- a **USB data cable**. If the connection drops, try another cable or port first;
- an **x86_64 PC with Debian 13** (or a recent Ubuntu) and about 10 GB of free disk space.

> ⚠️ **Read the whole page before you start.** Installing erases Android's apps and files. Do not skip
> the backup: the `EFS` partition is unique and nobody can give it back to you.

> **Status.** The same kernel runs on a real tablet, with an earlier version of this Alpine system; the
> files were then translated and cleaned up. That tablet was installed from another Linux system
> (postmarketOS) already on it, **not with these scripts**: `backup-emmc.sh` and `install-alpine.sh`,
> which work from TWRP, were only tested on a PC with a simulated tablet. Downloading and building were
> tested from a clean copy, and the result starts in QEMU. Reports are welcome.

| Step | Tablet |
|---|---|
| 1–2. Prepare the PC, download the sources | not needed |
| 3. Install TWRP | writes `RECOVERY` |
| 4. Back up | read only |
| 5–6. Build | not needed |
| 7. Install | **erases `USERDATA`**, writes `BOOT` |
| 8. First start | |

Run all the commands on the PC, from the directory of this repository, as a normal user.

## 1. Prepare the PC

```
sudo apt install git curl patch build-essential bc bison flex libssl-dev libelf-dev clang lld llvm \
  cpio xz-utils perl python3 kmod mkbootimg e2fsprogs uidmap qemu-user-static binfmt-support \
  adb heimdall-flash openssh-client
sudo usermod -aG plugdev,dialout "$USER"
```

Log out and back in, so that the new groups apply.

## 2. Download the sources

```
git clone https://github.com/neorob85/samsung-smt310-linux-alpine.git
cd samsung-smt310-linux-alpine
scripts/fetch-sources.sh
```

This downloads the official kernel and applies the patches. It also downloads the Wi-Fi and Bluetooth
firmware and Alpine's package tool. Every download is checked against a fixed checksum.

## 3. Install TWRP

Skip this step if the tablet already has it. You need a TWRP image for **`lt01wifi`**; this repository does
not provide one.

1. Turn the tablet off. Hold **volume down + home + power**, then press volume up: this is Download mode.
2. ```
   heimdall flash --RECOVERY twrp.img --no-reboot
   ```
3. Hold power until the tablet turns off, then start TWRP **immediately** with **volume up + home + power**.
   If Android starts first, it can put its own recovery back.

## 4. Back up

With the tablet in TWRP and the cable connected:

```
adb devices                     # must show one device, "recovery"
scripts/backup-emmc.sh
scripts/extract-addresses.sh
```

The first command copies the partition table, `EFS`, `PARAM`, `BOOT` and `RECOVERY`, reading each one twice.
The second takes the Wi-Fi and Bluetooth addresses from `EFS`. **Copy `private/backup` to another disk
and keep it private.**

Your apps, photos and files are **not** in this backup: save what you need from Android first.

## 5. Build the kernel

```
scripts/build-kernel.sh
```

It takes 10 to 40 minutes and creates `out/boot.img`.

## 6. Build Alpine

There are **no passwords**: you log in with an SSH key. If you have none, run `ssh-keygen -t ed25519`
first. Then copy the **public** key, the file ending in `.pub`:

```
cp ~/.ssh/id_ed25519.pub private/authorized_keys
TIMEZONE=Europe/London scripts/build-rootfs.sh
```

`TIMEZONE` is optional (default UTC). To add packages, for example for programs that use the GPU:
`EXTRA_PACKAGES="mesa-dri-gallium mesa-egl mesa-gles mesa-gbm" scripts/build-rootfs.sh`.
The result is `out/alpine.img.gz`.

Optional: `sudo apt install qemu-system-arm`, then `scripts/test-qemu.sh` starts the result on the PC,
without the tablet's hardware. It stops by itself after 4 minutes.

## 7. Install

> ⚠️ **This erases `USERDATA`.** Android will no longer have its data and will not start any more.

With the tablet in TWRP:

```
scripts/install-alpine.sh
adb reboot
```

The script finds the partitions by name, copies the files to the tablet's memory and checks them, asks you to
type `ERASE`, writes Alpine and reads it back. Only then does it write the kernel.

> ⚠️ Never choose "Wipe" or "Factory reset" in TWRP afterwards: it would erase Alpine.

## 8. First start

After about 40 seconds the PC gets an address on the USB network by itself:

```
scripts/ssh.sh
```

Connect the tablet to Wi-Fi, from its shell:

```
iwctl station wlan0 scan
iwctl station wlan0 get-networks
iwctl station wlan0 connect "Your network"
ip addr show wlan0
```

The network is remembered. From then on you can use `ssh root@<address>` over Wi-Fi. Alpine packages
are installed with `apk add`.

To pair a Bluetooth device, put it in pairing mode and run `bluetoothctl`:

```
scan on
scan off                   # when the device appears
pair <address>
trust <address>            # so that it can reconnect by itself
connect <address>
```

Useful to know:

- `echo 60 > /sys/class/backlight/lcd-bl/brightness` sets the brightness (0–255).
- `alsaucm -c TAB3 set _verb HiFi set _enadev Speaker` prepares the speaker (not tested).
- Anyone with a USB cable gets a **root shell without a password** on the serial port. To turn it off,
  remove the `usb-serial-shell` line from `/etc/inittab`.

## Updating the kernel

Build it, copy the modules to the running tablet, then write `BOOT` from Download mode:

```
git pull && scripts/fetch-sources.sh && scripts/build-kernel.sh
tar -C work/modules --owner=0 --group=0 -cf - lib/modules | scripts/ssh.sh 'tar -C / -xf - && sync && poweroff'
heimdall flash --BOOT out/boot.img      # tablet in Download mode: volume down + home + power, then volume up
```

## If something goes wrong

| Problem | What to do |
|---|---|
| `adb devices` is empty in TWRP | other cable or port; log in again after step 1 |
| `install-alpine.sh` stops | read its message, then run it again: it always starts from the beginning |
| The screen says "rescue mode" | the kernel works but found no Alpine. `scripts/serial.py 'dmesg \| grep smt310-init'` says why; then repeat step 7 |
| Black screen, nothing on USB | hold power for about 10 seconds, start TWRP (volume up + home + power) and write back `BOOT` |
| TWRP does not start either | Download mode (volume down + home + power): `heimdall flash --BOOT private/backup/BOOT.img` |
| No Wi-Fi | `dmesg \| grep brcmfmac` and `grep iwd /var/log/messages` |
| SSH refuses the key | use the key you put in `private/authorized_keys`: `SSH_ID=~/.ssh/key scripts/ssh.sh` |

## Going back to Android

This **erases Alpine**. `SYSTEM` was never changed, so only the kernel and the user data are missing. The
procedure has **not been tested**.

1. In Download mode: `heimdall flash --BOOT private/backup/BOOT.img`
2. In TWRP: **Wipe → Format Data**, then restart.
