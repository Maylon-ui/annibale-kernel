# Two experimental kernel tracks

This branch keeps two candidate source lines separate. Neither is currently
approved as a flashable POCO F8 Pro kernel.

## Track A — Xiaomi device source

- Repository: https://github.com/MiCode/Xiaomi_Kernel_OpenSource
- Ref: `annibale-w-oss`
- Device build config: `build.config.msm.annibale`
- Previously inspected Linux version: 6.6.57
- Purpose: preserve Xiaomi's device/platform integration as a reference baseline.
- Risk: the phone currently reports 6.6.118; old vendor_dlkm modules and ABI must
  be verified rather than assumed compatible.

## Track B — Android Common Kernel

- Repository: https://android.googlesource.com/kernel/common
- Ref: `android15-6.6-2026-01_r1`
- Previously inspected Linux version: 6.6.118
- Purpose: match the running kernel's upstream version line.
- Risk: ACK alone is not the complete Xiaomi device kernel. Vendor changes,
  device configuration, ABI/KMI, symbol CRCs and module outputs are not yet
  proven to match this POCO F8 Pro build.

## Shared requested features

- KernelSU integrated into the kernel (not a loadable module).
- SUSFS applied as kernel patches.
- ARM64, 4 KB pages.
- Preserve MODVERSIONS, KMI and symbol trimming requirements unless verified
  device build metadata explicitly says otherwise.

## Current status

The workflow `.github/workflows/dual-source-validation.yml` only checks out
both source candidates, records exact commits and verifies their Linux version.
It does not compile a kernel or create boot/vendor_boot images yet.

Before enabling compilation, each track needs pinned and reviewed KernelSU/SUSFS
commits, a matching defconfig and build target, vendor module/ABI evidence, and
verified image packaging. Do not flash artifacts from an unverified track.
