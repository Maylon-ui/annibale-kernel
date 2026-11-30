# POCO F8 Pro (annibale) — kernel build preflight

This repository scaffold prepares a **safe source-validation stage** for a future
custom kernel build targeting POCO F8 Pro (`annibale`).

## Target facts

- Device codename: `annibale`
- Reported running kernel: `6.6.118-android15-8-g0908354dac1b-ab16143355-4k`
- Architecture/page size: ARM64 / 4 KB
- Reported toolchain: Android Clang 18
- Desired features: KernelSU built into the kernel (not LKM) and SUSFS kernel patches

## Important: this is not a flashable kernel

No kernel source tree or device-specific, verified build configuration is included.
The publicly identified Xiaomi `annibale-w-oss` source branch inspected so far
declares Linux `6.6.57`, while the device reports `6.6.118`. These must not be
mixed blindly. The workflow below only checks source metadata and records the
result; it deliberately does not compile, package, or flash a kernel.

## How to use

1. Open **Actions** and run **Kernel source preflight** (`workflow_dispatch`).
2. Review the generated `preflight-report.txt` artifact.
3. Do not proceed to a build until the exact vendor/common source baseline,
   commit, KMI/ABI, module set, defconfig, and boot image layout are verified.

## Planned build requirements

A real build workflow still needs:
- the exact source revision matching the running `6.6.118` kernel;
- the matching vendor device source/configuration and Kleaf build entrypoint;
- the matching `vendor_dlkm` modules and symbol/version information;
- a pinned KernelSU revision configured for built-in integration;
- a pinned SUSFS revision and compatible patch series;
- reproducible toolchain and packaging steps.

The workflow intentionally does not download moving `main` branches or select
unverified commits automatically.
