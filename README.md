# davinvi-hyper-os-4-fix
A simple fix for xiaomi MI 9T or redmi K20 (codename:davinci) it fixes ERROR 1 when u try to flash hyper os 4
# davinci-prep-super

A recovery-flashable preparation package for Xiaomi Mi 9T / Redmi K20 (`davinci`) that adapts a legacy (non-dynamic) partition layout to satisfy the preconditions expected by a HyperOS 4 DSP/Super-based installer.

## Background

`davinci` ships with a legacy A-only partition scheme (`system`, `vendor`, `cust` as discrete block devices) and no `super` dynamic partition. HyperOS 4 installers built around the DSP/Super flow assume the presence of a `super` partition (and the corresponding boot properties / liblp metadata) before they can map and write logical partitions. This package bridges that mismatch by presenting the existing `system` partition as a `super` target and seeding it with a minimal liblp-compatible super image.

## Methodology

The package is delivered as a standard Android recovery update ZIP (`META-INF/com/google/android/updater-script` + `update-binary`). At runtime, the updater extracts two payloads into `/tmp` and executes `prep.sh` under `/sbin/sh`. The script performs the following steps:

1. **Environment capture.** Records kernel command line, slot suffix, bootconfig, the `/dev/block/by-name/` layout, and the reported sizes of `system`, `vendor`, and `cust` to a log (`/tmp/prep.log`, later copied to `/sdcard/prep.log`) for post-run inspection.

2. **Target validation.** Confirms that `/dev/block/by-name/system` exists and is a block device. If it is not, the script aborts to avoid writing to an invalid target.

3. **Super partition aliasing.** Removes any existing `/dev/block/by-name/super` node and creates a symbolic link `super -> /dev/block/by-name/system`. This makes the legacy `system` block device resolvable through the `super` name that the downstream installer looks up.

4. **Boot-property override.** Sets the runtime properties `ro.boot.force_super_partition=system` and `ro.boot.super_partition=system` via `setprop`, signaling to the installer that the super partition is backed by `system`.

5. **liblp metadata seeding.** Writes `super_dummy.img` to `/dev/block/by-name/system` with `dd` (`bs=1024`) and issues a `sync`. The dummy image provides the liblp/super metadata structure the installer expects to find on the target device.

6. **Post-write verification.** Reads back and logs the liblp magic at offset `12288` and the geometry field at offset `4096` from both the `super` alias and the `system` device directly, confirming that the written metadata is visible through the aliased path.

## Package Contents

| File | Role |
|---|---|
| `META-INF/com/google/android/updater-script` | Recovery entry point; extracts payloads and invokes the preparation script. |
| `META-INF/com/google/android/update-binary` | Updater binary used by recovery to execute the script. |
| `prep.sh` | Core preparation logic (aliasing, property overrides, image write, verification). |
| `super_dummy.img` | Minimal liblp/super metadata image written to the target partition. |

## Scope and Limitations

- This package performs **preparation only**; it does not flash a ROM, modify `vendor`/`cust`, or reboot the device.
- It is designed specifically for the `davinci` legacy partition layout. The hard-coded target (`system`) and the assumptions about block-device naming make it unsuitable for other devices or partition schemes without adaptation.
- The operation overwrites the beginning of the `system` partition with the dummy super image. Any data previously stored there is destroyed as part of this process.

## License

This project is distributed under the terms of the MIT License. See [`LICENSE`](LICENSE) for details.
