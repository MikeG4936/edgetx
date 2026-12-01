# TX16S MKI bench test for EdgeTX #5899

This kit contains the complete English TX16S diagnostic firmware for commit `e8820985b7f636a94e47205a309e469f3472ff01`. The on-radio version is `pre-3.1.0-selfbuild (e8820985)`. The test checks whether powered-on USB works on an affected early MKI and whether the radio recovers after unplugging. The desktop build and static checks passed. The physical radio test is the remaining step. [Issue #5899](https://github.com/EdgeTX/edgetx/issues/5899) · [PR #7557](https://github.com/EdgeTX/edgetx/pull/7557)

## Why this is the MKI target

EdgeTX's firmware manifest groups **RadioMaster TX16S / TX16S Mark II** under the filename prefix `tx16s-`. Its build guide selects the `tx16s` preset and the `firmware` target. The preset and the release build script both resolve to `PCB=X10`, `PCBREV=TX16S`. X10 is a shared board family. The executable was compiled for `RADIO_TX16S`, `STM32F429xx`, and `DIAG_BANK2_FENCE`. The version string inside the application identifies it as `edgetx-tx16s`. [Firmware manifest](https://github.com/EdgeTX/edgetx/blob/36f9f25797667c168f6f295d8678945528499791/fw.json#L48-L49) · [Build guide](https://github.com/EdgeTX/edgetx/blob/36f9f25797667c168f6f295d8678945528499791/docs/building/index.md#L38-L60) · [Presets](https://github.com/EdgeTX/edgetx/blob/36f9f25797667c168f6f295d8678945528499791/CMakePresets.json#L344-L353) · [Release target mapping](https://github.com/EdgeTX/edgetx/blob/36f9f25797667c168f6f295d8678945528499791/tools/build-common.sh#L152-L157)

One compilation-options table mislabels `T16` as an original RadioMaster TX16S. The actual `t16` board definition identifies it as a **Jumper T16**. The MK3 also has its own target. EdgeTX’s official 2.12.6 release archive ships three distinct files: `tx16s-d218bfe.bin`, `t16-d218bfe.bin`, and `tx16smk3-d218bfe.uf2`. The kit contains development firmware built from the proposed fix. [Table in question](https://github.com/EdgeTX/edgetx/blob/36f9f25797667c168f6f295d8678945528499791/docs/building/compilation-options.md#L74-L83) · [Jumper definition](https://github.com/EdgeTX/edgetx/blob/36f9f25797667c168f6f295d8678945528499791/radio/src/boards/hw_defs/t16.json) · [RadioMaster definition](https://github.com/EdgeTX/edgetx/blob/36f9f25797667c168f6f295d8678945528499791/radio/src/boards/hw_defs/tx16s.json) · [2.12.6 release](https://github.com/EdgeTX/edgetx/releases/tag/v2.12.6)

## 1. Capture the baseline and protect your setup

1. With USB unplugged, open **System → Version** on the radio. Photograph the firmware and version. Record the host OS, cable, port or hub, USB mode, selected model and RF settings in `RESULTS.md`. Leave the aircraft and all receivers powered off for this bench session.
2. Power the radio off. Use a card reader to copy the **entire SD card** to your computer. Verify that `RADIO` and `MODELS` and their contents are present. Copy the card onto a spare FAT32 card and set the original aside. Use the spare for the baseline and diagnostic tests so a development build can migrate files without touching your original setup. [RadioMaster backup guide](https://radiomasterrc.freshdesk.com/support/solutions/articles/64000248823-how-do-i-back-and-restore-my-sd-card-and-firmware-)
3. If the installed firmware exhibits #5899, reproduce it once or twice on the spare with a charged battery. Start with the radio fully booted, then connect the **top USB-C data port**. Time from plug-in or mode selection and say which you timed. Record whether the screen went dark, whether sticks stopped responding on the host, and whether the host saw a disconnect or an STM32 DFU device. For a storage baseline, try entering the mode or reading a disposable file first. If your installed version works, record that and any earlier failing version you know.
4. Quit Companion, EdgeTX Buddy, serial terminals and simulators before flashing. Keep the USB cable disconnected while powering off.

## 2. Install the diagnostic application from your Mac

Extract the diagnostic kit, open Terminal, and change to the extracted kit folder. Run the commands from that folder.

```sh
shasum -a 256 -c SHA256SUMS
bash radio.sh install
```

The helper takes the complete `tx16s-e8820985.bin` as input and extracts the application itself. It uses `dfu-util`; on a Mac that needs it, run `brew install dfu-util`. [Homebrew package](https://formulae.brew.sh/formula/dfu-util)

Follow the prompts with the radio **fully off**. Connect a data-capable cable to the **upper USB-C port beside the antenna**. Leave the trims and power button alone. A dark screen is expected here. The helper looks for the STM32 ROM DFU device and selects its internal flash. [EdgeTX DFU instructions](https://github.com/EdgeTX/edgetx/blob/36f9f25797667c168f6f295d8678945528499791/docs/troubleshooting/unbrick.md#L14-L26)

On the first install the helper reads the entire original application area twice, compares the reads, checks the TX16S identity, and saves the rollback file and checksum in `~/Documents/EdgeTX-7557-backups/<radio-serial>/baseline/`. It asks before the write. The write begins at **0x08020000**, after the installed 128 KiB bootloader. The helper reads back and compares every programmed byte. Keep the cable connected until it reports **Verified**. After verification, disconnect USB, power up normally with the spare card, and photograph **System → Version** showing **e8820985**. If startup stops on a conversion or SD-content warning, record the wording before changing anything. Any SD pack adjustment belongs on the spare; record it in the results. [TX16S memory layout](https://github.com/EdgeTX/edgetx/blob/36f9f25797667c168f6f295d8678945528499791/radio/src/targets/horus/board.h#L48-L54) · [dfu-util raw reads and writes](https://dfu-util.sourceforge.net/dfuse.html)

**Why DFU for this build?** EdgeTX's standard SD-card **Write Firmware** screen looks for a model/version string in the first 1,024 application bytes. The bank-placement changes in this PR put that string farther into flash, so the preview can say **Invalid firmware** for this correctly targeted file. Use the helper for this exact commit. [Version lookup](https://github.com/EdgeTX/edgetx/blob/36f9f25797667c168f6f295d8678945528499791/radio/src/stamp.cpp#L96-L118) · [Bootloader model check](https://github.com/EdgeTX/edgetx/blob/36f9f25797667c168f6f295d8678945528499791/radio/src/gui/colorlcd/boot_menu.cpp#L379-L395)

If discovery fails, run `dfu-util -l` (or `/opt/homebrew/bin/dfu-util -l`), reconnect the powered-off radio, and try a known data cable. If a write or readback fails, leave the radio on the bench, save the error, and follow the restore step. Keep the rollback folder until testing and recovery are complete.

## 3. Exercise the connection

Start with the mode that failed on stock. Use the same radio, spare card, model and model USB override, cable, computer, port, and RF settings for both runs where possible. The diagnostic firmware deliberately holds a static USB status screen. During a session, judge operation from the **host**. After unplugging, check that the radio menus respond again.

| Test | What to do | What to record |
| --- | --- | --- |
| First reproduction and reconnects | Repeat the original trigger. After a clean first run, do five plug/select/use/unplug cycles. In storage mode, eject mounted radio volumes before unplugging. | Failures out of attempts, elapsed time, radio and host behavior, whether menus return each time. |
| Joystick | Select **USB Joystick**. Use HELI-X or a host controller monitor. Move sticks and toggle switches periodically for a suggested **30 minutes**, including near the end. | Duration, live control response, any stuck channels or USB disconnects, UI recovery. |
| SD storage | Select **USB Storage (SD)**. Copy the supplied 8 MiB `USBTEST7557.DAT` from the kit to the root of the **test SD volume**. Wait for copy completion, safely eject all radio volumes, unplug, then reconnect in storage mode. Hash the copy on the remounted SD volume. Repeat three times if stable. | Number of complete write/eject/reconnect/read cycles, SHA-256 matches, elapsed time, I/O errors, UI recovery. |
| Serial, if you use it | Select **USB Serial (VCP)**. Note which serial device appears on the Mac. If the VCP is already configured for the EdgeTX CLI, open a terminal on that port, send the read-only `help` command, and check for a reply. Otherwise record enumeration separately from a data-transfer test. | Duration, port arrival and removal, whether actual bytes were exchanged, disconnects. |
| Power-down while connected | After the earlier tests, use **joystick mode** with no SD transfer in progress. Long-press power normally, release, unplug, then start the radio unplugged. | Whether shutdown completes, host disconnects, and the radio boots and responds normally. |

To hash the SD copy on macOS, type `shasum -a 256 ` with a trailing space, drag the file **from the remounted SD volume** into Terminal, and press Return. Expected SHA-256 for the test file:

```text
29bb540675da9dbf652387d6f45a193176c9d5cd24a425dc75aff64c9c67a953
```

An already-selected USB mode may start without a menu. If you switch settings to reach another mode, record it. A bench timeout is a measured duration; “passed 30 minutes” gives the reviewer a more useful result than “fixed.”

## 4. After a freeze, reboot, or disconnect

Stop that run and record the mode, elapsed time, action, display, host behavior and any SD error. A brief video that shows the transmitter and host together can help. Unplug USB and boot the **diagnostic** firmware with the writable test SD card. If the first restart is an unexpected-shutdown recovery, allow one normal clean shutdown and start it again before checking the card.

With the radio off, use a card reader to copy **`bank2fence.log` from the root of the test SD card** if it exists. Save the full file and note which lines are new. The diagnostic app appends fault details during a normal startup. A freeze or reset can leave no log; report that observation as well. `firmware-symbols.txt` corresponds to this exact image and can help a reviewer interpret a reported address. Preserve the results before rolling back. [PR author’s tester request](https://github.com/EdgeTX/edgetx/issues/5899#issuecomment-5035919335)

## 5. Restore the original setup

From the same kit folder, with the same radio fully off, run:

```sh
bash radio.sh restore
```

Connect the top cable when prompted. The helper selects the backup for that DFU serial, checks its checksum, writes the original application area, and verifies its readback. After **Verified**, unplug USB and reinstall your untouched original SD card while the radio is off. Boot and check the original firmware version, selected model, controls, and settings. Complete the usual radio/model checks before using it to fly. If recovery fails, keep the backup and error output. EdgeTX documents the powered-off ROM recovery path. [EdgeTX recovery guide](https://github.com/EdgeTX/edgetx/blob/36f9f25797667c168f6f295d8678945528499791/docs/troubleshooting/unbrick.md)

Use `RESULTS.md` to record the observed outcomes for the PR. The local backup path and DFU serial can stay private.
