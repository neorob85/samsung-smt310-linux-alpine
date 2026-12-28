# Hardware and boot notes

## Components

| Function | Part | Connection |
|---|---|---|
| SoC | Samsung Exynos 4212, 2× Cortex-A9 up to 1.5 GHz | |
| GPU | ARM Mali-400 MP4 | |
| Video codec | Samsung MFC | |
| RAM / eMMC | 1.5 GB / 16 GB | |
| PMIC, RTC | Samsung S5M8767 | I²C `0x66` |
| Charger, USB cable detection | Maxim MAX77693 | I²C `0x66` |
| Fuel gauge | Maxim MAX17050 | I²C `0x36` |
| Display | 8" 800×1280, Samsung S6D7AA0 controller | MIPI-DSI |
| Backlight | TI LP8556 | I²C `0x2c` |
| Touch | Melfas MMS252 | I²C `0x48` |
| Sound | Wolfson WM1811 | I²C `0x1a` + I²S |
| Wi-Fi and Bluetooth | Broadcom BCM4334 | SDIO + UART 0 |
| Accelerometer | ST K3DH (`lis2dh12` driver) | I²C `0x19` |
| Magnetometer | Yamaha YAS532 | I²C `0x2e` |
| Light sensor | Capella CM3323 | I²C `0x10` |
| GPS | Broadcom BCM4752 (no driver) | UART 1 |
| Infrared | Abov MC96 (no driver) | I²C `0x50` |
| Cameras | Sony ISX012, SiliconFile SR130PC20 (no driver) | MIPI-CSI |

## Partitions that matter

| Partition | Number | Size | Use |
|---|---|---|---|
| `EFS` | 3 | 20 MiB | **Wi-Fi and Bluetooth addresses, calibration. Unique: never write it** |
| `PARAM` | 8 | 8 MiB | bootloader settings: never write it |
| `BOOT` | 9 | 8 MiB | our kernel |
| `RECOVERY` | 10 | 8 MiB | TWRP, not changed |
| `SYSTEM` | 20 | 2.1 GiB | Android's system, not changed |
| `USERDATA` | 21 | 11.9 GiB | Alpine, ext4 with label `alpine` |

The bootloader is in the hardware partition `boot0`, which nothing here touches: Download mode keeps
working even if `BOOT` is wrong.

## What the bootloader (S-BOOT) wants

- `BOOT` is an Android boot image, at most **8 MiB**, with the device tree appended to `zImage`.
- It ignores the command line of the image and passes its own, made for Samsung's kernel. That is why the
  root file system is found by the initramfs, by label, and not with `root=`.
- It loads the initramfs at `0x42000000`, whatever the image says; the device tree has that address.
- It passes `oops=panic`: after a kernel crash the tablet restarts by itself after 20 seconds.
- Kernel messages also go to UART 2 at 115200 baud, on the micro-USB pins with a JIG cable (not tested).

## Bluetooth address

The chip starts with a generic address, the same on every tablet. The service `bt-address` sets the one
from EFS with `btmgmt` before BlueZ starts. The controller must be **explicitly turned off** first: in the
first 2 seconds the kernel keeps it on by itself, and an address set then makes it disappear.

## Changing the kernel configuration

`iwd` needs some crypto options (`CRYPTO_CMAC`, `CRYPTO_USER_API_HASH` and others) and exits without them:
then there is no Wi-Fi. `grep iwd /var/log/messages` lists what is missing.

## Harmless messages in the kernel log

- `s5p_mfc_load_firmware: Firmware is not present`: too early, it is loaded when the decoder is used;
- `brcmf_c_preinit_dcmds: Default MAC is used`: a udev rule sets the right address just after;
- `brcmf_inetaddr_changed: fail to get arp ip table`.
