# Patches

On top of Linux 7.2.9, applied in order. They come from [exynos4-mainline/linux](https://gitlab.com/exynos4-mainline/linux),
tag `v7.1.1-exynos4`: only those this tablet uses, unchanged. Each file keeps its author.
Patches from `0038` on are new, written for this tablet (see the end of the table).

| File | Original commit |
|---|---|
| `0001` ARM: decompressor: Flush tlb before swiching domain 0 to client mode | [95008b2e54](https://gitlab.com/exynos4-mainline/linux/-/commit/95008b2e54) |
| `0002` power_supply: max77693: change the supply type to POWER_SUPPLY_TYPE_MAINS | [7d4aa7cb7c](https://gitlab.com/exynos4-mainline/linux/-/commit/7d4aa7cb7c) |
| `0003` drm: Allow DRM_IOCTL_MODE_CREATE_DUMB on render nodes | [1fb1fc2615](https://gitlab.com/exynos4-mainline/linux/-/commit/1fb1fc2615) |
| `0004` (HACK) video: backlight: lp855x: workaround backlight shutting down at full brightness | [d8f655cca6](https://gitlab.com/exynos4-mainline/linux/-/commit/d8f655cca6) |
| `0005` ASoC: dt-bindings: midas-audio: Declare required properties for GPIO jack det | [711b576ddb](https://gitlab.com/exynos4-mainline/linux/-/commit/711b576ddb) |
| `0006` ASoC: dt-bindings: midas-audio: Add separate compatible for tab3 audio | [741d05abf8](https://gitlab.com/exynos4-mainline/linux/-/commit/741d05abf8) |
| `0007` ARM: dts: samsung: exynos4212-tab3: Drop dummy mic bias regulators | [50eb87c815](https://gitlab.com/exynos4-mainline/linux/-/commit/50eb87c815) |
| `0008` (HACK) ASoC: codecs: wm8994: Only print FIFO error once | [81d2daf970](https://gitlab.com/exynos4-mainline/linux/-/commit/81d2daf970) |
| `0009` dt-bindings: phy: samsung,usb2-phy: Fix list of Exynos chips w/ mode switch | [c10dfd0204](https://gitlab.com/exynos4-mainline/linux/-/commit/c10dfd0204) |
| `0010` dt-bindings: phy: samsung,usb2-phy: Add samsung,usb-connector property | [69ac89fa2a](https://gitlab.com/exynos4-mainline/linux/-/commit/69ac89fa2a) |
| `0011` phy: samsung: exynos4210-usb2: Drop mode switch defines | [e461383309](https://gitlab.com/exynos4-mainline/linux/-/commit/e461383309) |
| `0012` phy: samsung-usb2: Add common interface for USB mode switch | [c00fbcfd76](https://gitlab.com/exynos4-mainline/linux/-/commit/c00fbcfd76) |
| `0013` phy: samsung-usb2: Add extcon support for handling mode switch | [45db03dfef](https://gitlab.com/exynos4-mainline/linux/-/commit/45db03dfef) |
| `0014` ARM: dts: samsung: exynos4212-tab3: Connect USB connector to PHY mode switch | [1bcfe0d296](https://gitlab.com/exynos4-mainline/linux/-/commit/1bcfe0d296) |
| `0015` ARM: dts: samsung: exynos4212-tab3: Enable EHCI/OHCI nodes | [7ef3879e54](https://gitlab.com/exynos4-mainline/linux/-/commit/7ef3879e54) |
| `0016` extcon: max77693: Bug fix for irq handler, call handler depends on ADC. | [29e9719abf](https://gitlab.com/exynos4-mainline/linux/-/commit/29e9719abf) |
| `0017` extcon: max77693: Clear extcon status before detection | [83b50ffe5a](https://gitlab.com/exynos4-mainline/linux/-/commit/83b50ffe5a) |
| `0018` dt-bindings: power: supply: max77693: Add monitored-battery property | [e9453fb78f](https://gitlab.com/exynos4-mainline/linux/-/commit/e9453fb78f) |
| `0019` dt-bindings: power: supply: max77693: Add maxim,usb-connector property | [325536f260](https://gitlab.com/exynos4-mainline/linux/-/commit/325536f260) |
| `0020` power: supply: max77693: Set charge current limits during init | [7140fb52c0](https://gitlab.com/exynos4-mainline/linux/-/commit/7140fb52c0) |
| `0021` power: supply: max77693: Add USB extcon detection for enabling charging | [d3cf9c53d8](https://gitlab.com/exynos4-mainline/linux/-/commit/d3cf9c53d8) |
| `0022` power: supply: max77693: Add support for detecting and enabling OTG | [5bff6cfb76](https://gitlab.com/exynos4-mainline/linux/-/commit/5bff6cfb76) |
| `0023` power: supply: max77693: Set up charge/input current according to cable type | [fbd21e1827](https://gitlab.com/exynos4-mainline/linux/-/commit/fbd21e1827) |
| `0024` ARM: dts: samsung: exynos4212-tab3: Add battery node with charge current value | [ddd43252bc](https://gitlab.com/exynos4-mainline/linux/-/commit/ddd43252bc) |
| `0025` ARM: dts: samsung: exynos4212-tab3: Add USB connector node | [6c1f7ce60f](https://gitlab.com/exynos4-mainline/linux/-/commit/6c1f7ce60f) |
| `0026` ARM: dts: exynos4212-tab3: Drop CHARGER regulator | [127eed6fe2](https://gitlab.com/exynos4-mainline/linux/-/commit/127eed6fe2) |
| `0027` ARM: dts: samsung: exynos4212-tab3: Fix eMMC regulator | [5288feb0b7](https://gitlab.com/exynos4-mainline/linux/-/commit/5288feb0b7) |
| `0028` ARM: dts: samsung: exynos4212-tab3: Enable current sense in fuel gauge | [8eec49f7ad](https://gitlab.com/exynos4-mainline/linux/-/commit/8eec49f7ad) |
| `0029` ARM: dts: samsung: exynos4212-tab3: Make home key a wakeup source | [ecac0f4e42](https://gitlab.com/exynos4-mainline/linux/-/commit/ecac0f4e42) |
| `0030` ARM: dts: samsung: exynos4212-tab3: Use correct keycode for home key | [fa0c18407b](https://gitlab.com/exynos4-mainline/linux/-/commit/fa0c18407b) |
| `0031` ARM: dts: samsung: exynos4212-tab3: Use MMS252 compatible for touchscreen | [52170ed241](https://gitlab.com/exynos4-mainline/linux/-/commit/52170ed241) |
| `0032` usb: exynos: ehci-exynos: Call phy_init and phy_exit on init/remove | [21306c9f80](https://gitlab.com/exynos4-mainline/linux/-/commit/21306c9f80) |
| `0033` usb: exynos: ohci-exynos: Call phy_init and phy_exit on init/remove | [3c4bb17083](https://gitlab.com/exynos4-mainline/linux/-/commit/3c4bb17083) |
| `0034` power: supply: max77693: Set of_node property of charger config | [875161e5ee](https://gitlab.com/exynos4-mainline/linux/-/commit/875161e5ee) |
| `0035` ARM: dts: samsung: exynos4212-tab3: Connect power supply node to fuel gauge | [74aec7fa8f](https://gitlab.com/exynos4-mainline/linux/-/commit/74aec7fa8f) |
| `0036` ARM: dts: samsung: exynos4212-tab3: Use IRQ_TYPE_LEVEL_LOW for fuel alert | [cbae386bd4](https://gitlab.com/exynos4-mainline/linux/-/commit/cbae386bd4) |
| `0037` phy: samsung: fix compilation error if extcon is module | [a5c7982784](https://gitlab.com/exynos4-mainline/linux/-/commit/a5c7982784) |
| `0038` media: exynos4-is: fimc-capture: fix selection and failed stream start | new: a WARN on ACTIVE selection queries, and `-EBUSY` on every STREAMON after a sensor failed to start |
| `0039` media: i2c: add Sony ISX012 camera sensor driver | new, power sequence and register tables from Samsung's GPL kernel |
| `0040` media: i2c: add SiliconFile SR130PC20 camera sensor driver | new, power sequence and register tables from Samsung's GPL kernel |
| `0041` ARM: dts: samsung: exynos4212-tab3: add the cameras | new, wiring from Samsung's GPL kernel |
