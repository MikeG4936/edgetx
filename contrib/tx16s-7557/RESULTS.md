# TX16S MKI hardware results for EdgeTX PR #7557

I tested an early RadioMaster TX16S MKI on the bench. The diagnostic build was `e8820985`, `tx16s` target, with `DIAG_BANK2_FENCE=ON`.

- Stock firmware/version and commit if displayed:
- Diagnostic version as shown on radio:
- USB host, OS, cable, direct port or hub:
- Radio and SD details: MKI board revision if already known, SD card, model USB override, RF module settings:
- Difference between stock and diagnostic setup, including any SD conversion:
- Original trigger and outcome, time measured from plug-in or mode selection:

| Firmware | USB mode / operation | Attempts | Duration | Host behavior / verified data | Radio after unplug or reboot |
| --- | --- | --- | --- | --- | --- |
| Stock | | | | | |
| e8820985 | Original failing case | | | | |
| e8820985 | Reconnect cycles | | | | |
| e8820985 | Joystick, stick/switch movement | | | | |
| e8820985 | Storage, SHA-256 after remount | | | | |
| e8820985 | Serial, enumeration or actual traffic | | | | |
| e8820985 | Shutdown during joystick session | | | | |

- Reset, freeze, or unexpected behavior and exact step:
- SD-root `bank2fence.log` after normal restart (attach if present):
- Anything untested:
- Original firmware and SD setup restored and checked:
