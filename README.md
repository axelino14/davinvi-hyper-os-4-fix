# davinvi-hyper-os-4-fix
A simple fix for xiaomi MI 9T or redmi K20 (codename:davinci) it fixes ERROR 1 when u try to flash hyper os 4
## davinci-prep-super

Preparation package for Xiaomi Mi 9T / Redmi K20 (`davinci`) that adapts a legacy (non-dynamic) partition layout for a HyperOS 4 DSP/Super-based installer.

### What this release does

- Validates the presence of the legacy `system` block device on `davinci`.
- Aliases `/dev/block/by-name/super` to `/dev/block/by-name/system` so the installer can resolve a `super` target.
- Sets `ro.boot.force_super_partition` and `ro.boot.super_partition` to `system` at runtime.
- Writes a minimal liblp/super metadata image (`super_dummy.img`) to `system` and syncs.
- Verifies liblp magic/geometry at the expected offsets and writes a diagnostic log to `/sdcard/prep.log`.

### Scope

- Preparation only: does not flash a ROM and does not reboot the device.
- Targeted at the `davinci` legacy partition layout; not intended for other devices.

### Package contents

- `META-INF/com/google/android/updater-script`
- `META-INF/com/google/android/update-binary`
- `prep.sh`
- `super_dummy.img`
