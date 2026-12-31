# Zeus Universal Installer — kernel detection foundation

This directory contains the first, non-flashing part of the future
`OrangeFox-Zeus-Universal.zip`.

## Detection strategy

The installer reads `uname -r` **from recovery** and maps the release to
kernel family `5.10` or `6.6`. This is valid when the recovery image does
not contain its own kernel and instead boots with the active Android kernel.

This condition is confirmed in both device-tree configurations inspected:

- **5.10:** LineageOS `android_device_xiaomi_sm8450-common`, branch
  `lineage-24.0`, sets `BOARD_EXCLUDE_KERNEL_FROM_RECOVERY_IMAGE := true`.
  Its kernel source, `LineageOS/android_kernel_xiaomi_sm8450` branch
  `lineage-24.0`, declares Linux `5.10.276` in its Makefile.
- **6.6:** the Zeus-capable OrangeFox tree
  `dopaemon/TWRP-device_xiaomi_sm8450`, branch `fox_12.1-6.6`, also sets
  `BOARD_EXCLUDE_KERNEL_FROM_RECOVERY_IMAGE := true` and documents that the
  kernel comes from `boot`, while DTB/modules come from the matching
  `vendor_boot`. Its matching kernel source is
  `cupid-development/android_kernel_xiaomi_sm8450-6.6`, branch
  `lineage-24.0-6.6`, whose Makefile declares Linux `6.6.164`.

Because both recovery variants are kernel-less, the kernel running recovery
is the same kernel supplied by the active Android boot stack. This makes
`uname -r` the simplest and safest detection source for this device design:
it avoids parsing boot images and cannot accidentally read a separately
bundled recovery kernel.

**Build requirement:** both OrangeFox variants must preserve the
kernel-less recovery setting. The build pipeline must verify that the
resulting recovery image has no embedded kernel before packaging it. If a
future recovery build embeds its own kernel, this detector must not be used
for that build.

## Files

- `installer/verify_device.sh`: requires at least one device property to
  identify the device as `zeus`.
- `installer/detect_kernel.sh`: returns exactly `5.10` or `6.6`; rejects
  all other and malformed releases.
- `tests/test_detect_kernel.sh`: host-side regression tests.

## Current status

This is **not yet a flashable ZIP**. It deliberately does not write to
`boot`, `vendor_boot`, or `recovery`. The matching 5.10/6.6 OrangeFox
recovery payloads, image validation, ZIP entry point, slot-aware partition
handling, and final flashing logic must be added and tested before flashing
is enabled.

The 5.10 kernel source is identified, but a matching OrangeFox 5.10 build
configuration and a tested recovery payload have not yet been produced.
Likewise, the 6.6 tree documents a completed build but explicitly states
that hardware boot and decryption still require validation.

## Run detector tests

```sh
sh universal-installer/tests/test_detect_kernel.sh
```
