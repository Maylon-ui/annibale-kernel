# POCO F8 Pro (annibale) — kernel build preflight

This repository is preparing a safe source-validation path for a future custom
kernel targeting POCO F8 Pro / Redmi K90 (`annibale`).

## Target facts

- Reported running kernel: `6.6.118-android15-8-g0908354dac1b-ab16143355-4k`
- Architecture/page size: ARM64 / 4 KB
- Reported toolchain: Android Clang 18
- Desired features: KernelSU built into the kernel (not LKM) and SUSFS kernel patches

## Current source findings

- Android's official release table lists the Android 15 common-kernel branch
  `android15-6.6-2026-01` at Linux `6.6.118`, tag
  `android15-6.6-2026-01_r1`.
- Xiaomi's official `annibale-w-oss` source branch is device-specific, but its
  inspected top-level Makefile declares Linux `6.6.57`.
- These are not interchangeable. The exact commit and vendor integration used
  for the device's running `6.6.118` kernel are not yet established.

See [source investigation](docs/source-investigation.md) and
[compatibility gate](docs/compatibility.md).

## Run the source audit

1. Open **Actions**.
2. Select **Compare public kernel source baselines**.
3. Choose **Run workflow** on branch `kernel-build-preflight`.
4. Download the `annibale-source-audit` artifact and inspect both resolved commits
   and Makefile version fields.

The audit only clones a sparse subset of public source trees and records metadata.
It does not compile, package, or flash a kernel.

## Safety gate

A real build still requires the exact source commit used by the device, Xiaomi
vendor patch integration, matching Kleaf target, `.config`, ABI symbol list,
`Module.symvers`, matching vendor modules, and verified boot image packaging.
KernelSU built-in and SUSFS patches must be pinned and validated against that
exact source.

**This repository does not yet contain a flashable kernel. Do not flash an
unverified image.**
