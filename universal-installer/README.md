# Zeus Universal Installer — kernel detection foundation

This directory contains the first, non-flashing part of the future
`OrangeFox-Zeus-Universal.zip`.

## Detection strategy

The installer reads `uname -r` **from recovery** and maps the release to
kernel family `5.10` or `6.6`. This is valid only when the recovery image
does not contain its own kernel and instead boots with the active Android
kernel.

The current Zeus OrangeFox 6.6 device-tree configuration explicitly sets:

```make
BOARD_EXCLUDE_KERNEL_FROM_RECOVERY_IMAGE := true
```

and documents that the kernel comes from `boot`, while DTB/modules come from
the matching `vendor_boot`. Therefore, for that kernel-less recovery design,
the running recovery kernel release identifies the kernel currently used by
Android. This avoids trying to parse a boot image from recovery and avoids
mistaking a recovery-bundled kernel for the installed Android kernel.

**Mandatory condition for the 5.10 build:** its device tree must use the same
kernel-less recovery arrangement. If the recovery image embeds a separate
kernel, `uname -r` is not a reliable Android-kernel detector and this
installer must not be used until boot-image extraction is implemented.

## Files

- `installer/verify_device.sh`: requires at least one Android/recovery device
  property to identify the device as `zeus`.
- `installer/detect_kernel.sh`: returns exactly `5.10` or `6.6`; rejects
  all other and malformed releases.
- `tests/test_detect_kernel.sh`: host-side regression tests.

## Current status

This is **not yet a flashable ZIP**. It deliberately does not write to
`boot`, `vendor_boot`, or `recovery`. The two validated recovery payloads,
the 5.10 device-tree build configuration, and the final recovery ZIP
entry-point/partition logic must be added and tested before flashing is
enabled.

## Run detector tests

```sh
sh universal-installer/tests/test_detect_kernel.sh
```
