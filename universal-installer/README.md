# Zeus Universal Installer — safety foundation

This directory contains the non-flashing foundation of the future
`OrangeFox-Zeus-Universal.zip`.

## Detection strategy

The installer reads `uname -r` **from recovery** and maps the release to
kernel family `5.10` or `6.6`. This is valid only when the recovery image
does not contain its own kernel and instead boots with the active Android
kernel.

This condition is confirmed in both device-tree configurations inspected:

- **5.10:** LineageOS `android_device_xiaomi_sm8450-common`, branch
  `lineage-24.0`, sets `BOARD_EXCLUDE_KERNEL_FROM_RECOVERY_IMAGE := true`.
  Its kernel source, `LineageOS/android_kernel_xiaomi_sm8450` branch
  `lineage-24.0`, declares Linux `5.10.276` in its Makefile.
- **6.6:** the Zeus-capable OrangeFox tree
  `dopaemon/TWRP-device_xiaomi_sm8450`, branch `fox_12.1-6.6`, also sets
  `BOARD_EXCLUDE_KERNEL_FROM_RECOVERY_IMAGE := true` and documents that
  the kernel comes from `boot`, while DTB/modules come from the matching
  `vendor_boot`. Its matching kernel source is
  `cupid-development/android_kernel_xiaomi_sm8450-6.6`, branch
  `lineage-24.0-6.6`, whose Makefile declares Linux `6.6.164`.

Because both recovery variants are kernel-less, the kernel running recovery
is the same kernel supplied by the active Android boot stack. The detector
must not be used if a future recovery image embeds a separate kernel.

## Safety scripts

- `installer/verify_device.sh`: requires at least one Android property to
  identify the device as `zeus`.
- `installer/detect_kernel.sh`: returns exactly `5.10` or `6.6`; rejects
  unsupported and malformed releases.
- `installer/select_payload.sh`: selects only the image matching the
  detected kernel family and verifies its SHA-256 against `payloads/SHA256SUMS`.
  It fails closed if the image, manifest, checksum utility, or valid digest
  is missing. It does not flash the image.
- `tests/`: host-side regression tests for device checks, kernel detection,
  payload selection, missing payloads, and checksum tampering.

## Payload naming contract

When the recovery images have been built and validated, package them using
these exact names:

- `payloads/OrangeFox-zeus-kernel-5.10.img`
- `payloads/OrangeFox-zeus-kernel-6.6.img`

Then create `payloads/SHA256SUMS` from inside the payload directory:

```sh
sha256sum OrangeFox-zeus-kernel-5.10.img OrangeFox-zeus-kernel-6.6.img > SHA256SUMS
```

Do not add placeholder images or fabricated checksums. The payload selector
is intentionally expected to fail until real, matching images are supplied.

## Current status

This is **not yet a flashable ZIP**. No partition is written by these scripts.
The actual 5.10/6.6 OrangeFox recovery payloads, image-header and kernel-less
validation, ZIP entry point, A/B slot and partition validation, and hardware
testing are still required before flashing can be enabled.

The 5.10 kernel source is identified, but a matching OrangeFox 5.10 build
configuration and tested recovery payload have not yet been produced.
The 6.6 tree documents a completed build, but hardware boot and decryption
still require validation. The 5.10 and 6.6 kernel modules must never be mixed.

## Run tests

```sh
sh universal-installer/tests/run_tests.sh
```
