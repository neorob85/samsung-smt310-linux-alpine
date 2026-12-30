# Linux 7.2 + Alpine on the Samsung Galaxy Tab 3 8.0 WiFi (SM-T310)

Replace Android on the **Samsung Galaxy Tab 3 8.0 WiFi, SM-T310** (`lt01wifi`, Exynos 4212, 2013) with
the official Linux 7.2.9 kernel plus a few patches, and a small [Alpine Linux](https://alpinelinux.org) 3.25 system.

**→ [Step-by-step guide: build and install](docs/INSTALL.md)**

This repository has the kernel patches, the kernel configuration and the scripts that build
everything from source. The result is a minimal text system: Wi-Fi, Bluetooth, SSH and a console on the
screen. There is no desktop.

> ⚠️ **At your own risk.** Installing erases Android's user data, and a mistake can make the tablet
> unusable. Make the backup in the guide before you write anything. It was developed and tested on
> **one** tablet, an SM-T310 with bootloader `T310XXSBQB2`. The 3G and LTE models (SM-T311, SM-T315)
> need another device tree: **do not use it there**.

## What works

| Part | Status |
|---|---|
| Display (800×1280), backlight | ✅ native driver (`exynos-drm`) |
| GPU (Mali-400) | ✅ `lima`, OpenGL ES 2.0 with Mesa; tested with a full-screen program |
| Video decoder (H.264) | ✅ `s5p-mfc`, tested with a 640×360 camera stream |
| Touch | ✅ |
| Buttons | detected, not checked one by one |
| eMMC | ✅ |
| Wi-Fi (2.4 and 5 GHz) | ✅ |
| Bluetooth | ✅ scan, BLE connection and classic data transfer tested with a PC. Keyboards, mice and remotes: enabled, not tested. Audio: not set up |
| USB to a PC | ✅ serial + network, with DHCP for the PC |
| Charging, battery level | ✅ also from a PC |
| Clock, temperature, CPU frequency | ✅ |
| Sound (WM1811) | ✅ built-in speaker and microphone, with the included mixer settings; headphones not tested |
| Cameras | ✅ rear 5 Mpx (preview up to 1280×720, continuous autofocus) and front 1.3 Mpx (up to 640×480): [how to use them](docs/HARDWARE.md#cameras) |
| Accelerometer, magnetometer, light sensor | detected, values not checked |
| microSD, USB host (OTG), suspend | not tested |
| GPS, infrared | ❌ no driver |

About 950 MB of RAM are available: the official device tree uses 1 GB of the 1.5 GB, because the
rest needs special handling by Samsung's kernel.

## What is not here

- **Samsung's and Broadcom's firmware** for Wi-Fi and Bluetooth. `scripts/fetch-sources.sh` downloads
  it from the same public repository that postmarketOS uses.
- **Anything unique to a tablet.** The Wi-Fi and Bluetooth addresses come from **your own backup**.

Your data stays in `private/`, which git ignores. The system image you build contains your addresses
and SSH key too: **do not share your `alpine.img.gz`**.

## Contents

| Path | Contents |
|---|---|
| `patches/` | 41 kernel patches on top of Linux 7.2.9 ([origin of each one](patches/README.md)) |
| `config/smt310_defconfig` | kernel configuration |
| `initramfs/init` | sets up USB, then finds Alpine or starts rescue mode |
| `rootfs/` | files added to Alpine |
| `scripts/` | download, backup, build, test and install |
| `keys/alpine/` | Alpine's public package signing keys |
| `docs/` | [installation](docs/INSTALL.md) and [hardware notes](docs/HARDWARE.md) |

## Credits

- [exynos4-mainline/linux](https://gitlab.com/exynos4-mainline/linux): all the kernel patches. Most of
  the Galaxy Tab 3 work is by Artur Weber; the author of each patch is in its file
- Samsung's GPL kernel for this tablet ([gr8nole/android_kernel_samsung_smdk4x12](https://github.com/gr8nole/android_kernel_samsung_smdk4x12)):
  camera wiring, power sequences and register tables of the two camera drivers
- [postmarketOS](https://postmarketos.org) (`samsung-lt01`, `linux-postmarketos-exynos4`): starting point
  of the kernel configuration, sound settings, boot image parameters
- [gr8nole/proprietary_vendor_samsung](https://github.com/gr8nole/proprietary_vendor_samsung): firmware files

## License

GPL-2.0, see [LICENSE](LICENSE). Files with their own license header keep it; the sound settings in
`rootfs/usr/share/alsa` are under the MIT license. Not affiliated with Samsung.
