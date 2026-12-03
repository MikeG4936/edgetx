# RadioMaster TX16S MKI · EdgeTX 2.12.6 USB backport

[Download the firmware](./tx16s-2.12.6-usb.bin?raw=true)

Personal English firmware for the original RadioMaster TX16S. The USB fix and the static USB status screen come from EdgeTX PR #7557. The firmware is based on the official v2.12.6 release at `d218bfef`. The source for this binary is `1a7c9778`. The normal build has the diagnostic flash-bank trap switched off. [Official release](https://github.com/EdgeTX/edgetx/releases/tag/v2.12.6) · [Original PR](https://github.com/EdgeTX/edgetx/pull/7557) · [Firmware source](https://github.com/MikeG4936/edgetx/commit/1a7c9778d4eddd39c0be5c84088de8e85b8577c3)

## Install with the existing bootloader

1. Back up the full SD card. If you used the 3.x diagnostic build on this radio, prepare a spare card from your saved 2.12 radio and model settings. Keep the working diagnostic card and firmware for rollback.
2. Copy `tx16s-2.12.6-usb.bin` into `FIRMWARE` on the prepared SD card. If you used USB Storage to copy the file, safely eject the radio drives and unplug the cable.
3. With the radio off, hold both horizontal trims toward the center and press power. Select **Write Firmware** and pick the file. Confirm the preview shows **tx16s** and **2.12.6-usb**, then hold the roller to write. Wait for completion and select **Exit**. This procedure writes the application and preserves the installed bootloader. [EdgeTX bootloader guide](https://manual.edgetx.org/installing-and-updating-edgetx/update-from-an-earlier-version-of-edgetx-using-the-bootloader)
4. Confirm the version under **SYS → Version**. On the bench, check USB Joystick and a USB Storage copy/readback. After unplugging, confirm the radio menus work. With your model secured and propulsion disabled, check the selected model, channel directions, switches, RF link, range and failsafe before flying.

## Verification

SHA-256 of the complete flashable file (1,824,668 bytes):

```
86c92ecddeb5b2bb85aaf645008757a52d44cdbe2308029f2f031a23084538aa
```

Both fence-off and fence-on TX16S Release builds passed the flash-bank and USB-interrupt checks. Host-side checks ran the 2.12.6 bootloader's vector and model/version tests against the image. The complete binary matched a separate extraction from the linked ELF. Hardware testing on this exact 2.12.6 build is pending. The two-hour joystick and USB Storage results apply to the earlier 3.x diagnostic build.

To build from the source commit with its pinned submodules initialized, use Arm GNU 14.2.Rel1, the EdgeTX build dependencies, CMake and Ninja. Make the Arm toolchain available on PATH.

```sh
git switch --detach 1a7c9778
git submodule update --init --recursive
export EDGETX_VERSION_TAG=2.12.6-usb
cmake --preset firmware -B build/tx16s-usb -G Ninja -DPCB=X10 -DPCBREV=TX16S -DCMAKE_BUILD_TYPE=Release -DTRANSLATIONS=EN -DDIAG_BANK2_FENCE=OFF
cmake --build build/tx16s-usb --target firmware-size
bash tools/check_bank1.sh build/tx16s-usb/firmware.elf
```

The firmware includes its build date and time. The SHA-256 above identifies the downloadable file.
