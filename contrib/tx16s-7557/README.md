# TX16S MKI USB reset test material

Source and test material for [EdgeTX #5899](https://github.com/EdgeTX/edgetx/issues/5899) and [AdsumSOK’s PR #7557](https://github.com/EdgeTX/edgetx/pull/7557). The code branch is `tx16s-usb-7557-merge`, at `e8820985b7f636a94e47205a309e469f3472ff01`. It preserves the original PR commits and adds the merge resolution and USB safety follow-up.

- [Diagnostic kit](tx16s-mki-e8820985.zip) contains the TX16S build, SHA-256 checksums, flashing and rollback helper, firmware symbols, and USB storage test file.
- [Flashing and test guide](FLASHING-AND-TESTING.md) explains the stock comparison, diagnostic testing, and restore procedure. [Results worksheet](RESULTS.md).
- [Build details](BUILD.txt) identifies the target and binary. [Static bank check](bank-check.txt).
- [Merge bundle](edgetx-pr7557-merge.zip) contains the two local commits and instructions for importing them on top of their original parents.
- [Investigation](INVESTIGATION.md) records the public discussion and ST errata.
- [Archive checksums](SHA256SUMS).

The standard and diagnostic TX16S builds passed the static flash-bank checks. Testing on an affected early MKI remains pending.
