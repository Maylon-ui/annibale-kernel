# Source investigation — 2026-11-30

## Confirmed observations

Target device is POCO F8 Pro / Redmi K90 (`annibale`). The running release reported by the owner is:

`6.6.118-android15-8-g0908354dac1b-ab16143355-4k`

This identifies the Android Common Kernel family as Android 15, 6.6, KMI `android15-8`, 4 KB pages.

The official Android kernel release table lists the January 2026 `android15-6.6-2026-01` branch at Linux `6.6.118`, including tag `android15-6.6-2026-01_r1`.

## Xiaomi device source is not the same version

The official Xiaomi source repository lists `annibale-w-oss` for REDMI K90 / POCO F8 Pro.

Files inspected directly from that branch:

- `Makefile`: VERSION=6, PATCHLEVEL=6, SUBLEVEL=57
- `build.config.msm.annibale`: inherits `msm-kernel/build.config.msm.sun`
- `build.config.msm.sun`: header v4, page size 4096, vendor_dlkm build, system_dlkm preparation, module trimming, init_boot build, DT overlay support

Therefore, `annibale-w-oss` is device-specific source material, but its checked-out top-level kernel version is 6.6.57. It must not be treated as a direct, drop-in source tree for the running 6.6.118 kernel.

## What this proves — and does not prove

The Android Common Kernel release tag is a valid 6.6.118 baseline candidate. It is **not yet proven** to be the exact source commit used to build this device's running kernel.

The build fingerprint fragment `g0908354dac1b` has not yet been mapped conclusively to a public source commit. A matching `uname -r` prefix or matching Linux version alone does not establish ABI/KMI, symbol CRC, vendor module, or boot image compatibility.

The Xiaomi device branch and ACK tag may represent different layers or source snapshots. Do not combine them mechanically. A proper device kernel may require Xiaomi vendor patches, matching ACK commit history, Kleaf metadata, ABI symbol lists, and the exact module build outputs.

## Module evidence already supplied by the owner

The supplied `vendor_dlkm` set contained 384 modules with reported vermagic values based on 6.6.57 (three groups). The running kernel reports 6.6.118. This discrepancy requires investigation against `Module.symvers`, module ABI/KMI and actual load tests; vermagic alone is not a complete compatibility verdict.

## Next required artifacts

Before enabling compilation, obtain or identify:

1. Exact ACK commit used for the device build (not just the release tag).
2. Xiaomi vendor source commit(s) and patch series applied on top of ACK.
3. Exact Kleaf/Bazel target and build configuration.
4. Matching `.config`, `Module.symvers`, ABI symbol list/whitelist, and module outputs.
5. Exact boot/vendor_boot/dtbo packaging parameters for the current firmware.
6. Pinned KernelSU built-in integration revision and a SUSFS patch series that applies cleanly to that exact source.

No flashable image should be produced until these checks pass.
