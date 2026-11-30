# Compatibility gate — read before any kernel build

## Known target data

| Item | Observed / requested value |
|---|---|
| Device | POCO F8 Pro (`annibale`) |
| Running release | `6.6.118-android15-8-g0908354dac1b-ab16143355-4k` |
| Architecture | ARM64 |
| Page size | 4 KB |
| Toolchain reported by `/proc/version` | Android Clang 18 |
| KernelSU currently observed | LKM (`kernelsu` appears in `/proc/modules`) |
| Desired KernelSU mode | Built-in |
| Desired SUSFS mode | Kernel patches |

## Known source mismatch

The Xiaomi open-source branch previously inspected:
https://github.com/MiCode/Xiaomi_Kernel_OpenSource/tree/annibale-w-oss

Its top-level Makefile reports Linux `6.6.57`. The running device reports
`6.6.118`. Therefore this branch is not accepted as a build baseline by this
scaffold.

A matching upstream Android Common Kernel tag is not automatically a matching
Xiaomi device kernel. The exact commit, vendor changes, KMI, symbol CRCs,
configuration, and module ABI must be verified.

## Module warning

A previously inspected `vendor_dlkm` set reported `vermagic` strings based on
`6.6.57`, while the running kernel reports `6.6.118`. This discrepancy is a
warning, not by itself a complete compatibility verdict. Validate module
loading requirements, `Module.symvers`, symbol CRCs, `modules.load`,
`modules.dep`, and the actual vendor build outputs before proceeding.

## Required evidence before enabling compilation

- Exact source commit that corresponds to the running kernel build.
- Xiaomi/vendor device source and exact Kleaf build target.
- Matching `.config` / defconfig and ABI symbol whitelist.
- Matching `Module.symvers` and vendor/vendor_dlkm module outputs.
- Verified KernelSU built-in integration commit.
- Verified SUSFS patch commit and clean patch application.
- Verified boot/vendor_boot/dtbo packaging layout and a tested recovery path.

Do not disable `CONFIG_MODVERSIONS`, `CONFIG_TRIM_UNUSED_KSYMS`, or other ABI
controls merely to make modules compile. Do not flash an image produced by an
unverified source tree.
