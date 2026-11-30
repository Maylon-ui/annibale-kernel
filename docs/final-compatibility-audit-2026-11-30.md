# POCO F8 Pro (annibale) — compatibility audit

Date: 2026-11-30  
Firmware: OS4.0.2.0.XPKEUXM  
Runtime kernel: 6.6.118-android15-8-g0908354dac1b-ab16143355-4k

## Executive result

- Stock boot.img contains an arm64 Linux 6.6.118 Image, built with Android Clang 18.0.0 / LLD 18.0.0.
- vendor_boot_b is header v4, 4096-byte pages. Its ramdisk was decompressed and parsed: 442 cpio entries, including 432 .ko files and module metadata.
- All 432 vendor_boot modules have an ELF __versions section. Every one records module_layout CRC 0x4e276f37.
- Their vermagic families are 6.6.57 (419 with gac38060c57b2, 12 without that suffix, 1 legacy variant).
- The running config has CONFIG_MODVERSIONS=y. With modversions enabled, Linux normally ignores the release-number portion of vermagic and validates symbol CRCs instead. Thus 6.6.57 vs 6.6.118 vermagic alone is NOT proof of incompatibility.
- Current /proc/modules snapshot has 605 entries; 291 names overlap vendor_boot's 432 modules and 298 overlap the 384-name vendor_dlkm manifest. This is positive runtime evidence for those loaded modules, not proof for every module.
- Exact CRC comparison against the running kernel's exported symbol CRC table / Module.symvers remains unavailable. No exact stock build manifest or Module.symvers was provided or identified.
- Neither candidate was built with KernelSU + SUSFS; no boot test or flashable image exists.

## Uploaded image inspection

### boot.img
- Android boot header v4.
- Kernel payload: 36,801,024 bytes; recognized as arm64 Linux Image.
- Release: 6.6.118-android15-8-g0908354dac1b-ab16143355-4k.
- Build string: Android Clang 18.0.0, LLD 18.0.0; Thu Aug 20 09:40:32 UTC 2026.

### vendor_boot_b
- Vendor Boot v4; page size 4096.
- Vendor ramdisk 36,264,509 bytes; DTB 4,113,104 bytes; one ramdisk table entry.
- Extracted 432 modules, modules.dep (432 entries), modules.load (150), modules.load.recovery (430), modules.alias, modules.blocklist and modules.softdep.
- All 432 modules have __versions; module_layout CRC is 0x4e276f37 for all.
- Per-module SHA-256, vermagic, dependencies and __versions section size are recorded in vendor_boot_modules_audit.tsv.

### vendor_dlkm.img
- EROFS, 4 KiB block size, LZ4_0PADDING.
- Earlier supplied manifest lists 384 modules with 6.6.57 vermagic families; 298 names overlap current /proc/modules.
- I could not mount this EROFS image in the container: host supports EROFS, but /dev/loop0 is unavailable and mknod is denied. Therefore I could not independently re-extract its .ko bytes and inspect their CRC tables in this pass.

## Running kernel config

running_kernel_config.gz decompresses to 211,882 bytes, SHA-256:
9aa0063c296300a886fe13c23b95030212c61587d790424151f1baaa9aa5de9d

It is byte-for-byte identical to /mnt/data/config. The older /mnt/data/kernel_config is 211,851 bytes and lacks CONFIG_ARM64_ERRATUM_4118414=y.

Relevant settings:
- CONFIG_ARM64_4K_PAGES=y
- CONFIG_MODULES=y
- CONFIG_MODULE_UNLOAD=y
- CONFIG_MODVERSIONS=y
- CONFIG_CFI_CLANG=y
- CONFIG_LTO_NONE=y
- CONFIG_SHADOW_CALL_STACK=y
- CONFIG_TRIM_UNUSED_KSYMS=y
- CONFIG_UNUSED_KSYMS_WHITELIST="abi_symbollist.raw"
- CONFIG_LOCALVERSION="-4k"

Compared with Xiaomi's annibale_consolidate.config fragment, nine options are absent/different in the running config: CONFIG_MTD, CONFIG_MTD_BLOCK, CONFIG_MTD_BLOCK2MTD, CONFIG_MTD_OOPS, CONFIG_MI_THERMAL_MULTI_CHARGE, CONFIG_MI_BOOT_TIME, CONFIG_LZ4ASM, CONFIG_MI_BOOT_MONITOR, CONFIG_NTSYNC. The fragment is not the complete final config; these deltas must be resolved rather than blindly merged.

## Source candidates

### Xiaomi annibale-w-oss
- Official Xiaomi branch identifies REDMI K90 / POCO F8 Pro, Android W.
- Branch tip: f66f8c8bcbe38044fab61d44ea7f7c224f82b3ea.
- Commit message says Xiaomi kernel changes for REDMI K90 / POCO F8 Pro Android W, based on Qualcomm tag LA.VENDOR.15.4.0.r1-15000-r1.0.r1_00044.1.
- Root Makefile declares Linux 6.6.57.
- Device fragments: arch/arm64/configs/vendor/annibale_consolidate.config and annibale_perf.config.
- build.config.msm.annibale inherits build.config.msm.sun; that config sets ARM64, boot header v4, 4096-byte pages, vendor_dlkm build, system_dlkm preparation, DT overlays and unused-module trimming.
- BUILD.bazel has no self-contained annibale Kleaf target. Legacy config references msm-kernel/build.config.common and msm-kernel/build.config.aarch64, absent from the fetched branch tree; the matching Qualcomm/MSM build support is still needed.
- Assessment: best official device/vendor reference, but not an exact 6.6.118 source tree and its config fragment differs from the captured runtime config.

### ACK android15-6.6-2026-01_r1
- Candidate commit reported in source audit: f9c84f40b6ba6152b6f51daba0193c9564af4172.
- Makefile declares Linux 6.6.118.
- Runtime abbreviated git id g0908354dac1b has not been resolved to this tag or a verified full commit. Exact ancestry is unproven.
- ACK alone does not include Xiaomi downstream/device integration or an annibale-specific build target.
- Assessment: plausible GKI base candidate, not an annibale-ready source tree.

## ABI/KMI interpretation

The release-number difference in vermagic is not itself a blocker because CONFIG_MODVERSIONS=y. The decisive test is the CRC table comparison. The current /proc/modules snapshot shows 298 vendor_dlkm-listed names and 291 vendor_boot-listed names currently loaded on the 6.6.118 runtime; these are positive runtime compatibility signals for the loaded set. They do not validate currently unloaded modules or a newly built kernel.

A previous empty dmesg grep for vermagic / unknown symbol / module_layout errors is supplementary only.

## KernelSU and SUSFS

- Runtime /proc/modules previously showed kernelsu loaded as an out-of-tree LKM.
- Requested target is built-in KernelSU, not LKM.
- Official KernelSU docs state GKI image mode support/distribution was discontinued starting with v3.0; LKM is the supported path. Built-in integration is therefore custom-source maintenance, not a supported prebuilt GKI image workflow.
- SUSFS has a gki-android15-6.6 branch, but patch applicability to either candidate source has not been tested.
- No KernelSU/SUSFS patches have been applied; no kernel build or boot test has occurred.

## Decisions / blockers

1. Keep Xiaomi 6.6.57 as the official device-specific downstream reference; do not treat it as an exact stock 6.6.118 tree.
2. Do not treat ACK 6.6.118 as exact stock source until g0908354dac1b is resolved.
3. Keep the captured runtime config and Xiaomi fragments separate until the nine config deltas are explained.
4. Full ABI/KMI sign-off requires the exact stock Module.symvers / ABI artifacts, or a reproducible build of the exact source revision and config. Not available yet.
5. No flashable image until exact source ancestry, ABI checks, patch applicability, successful build, and recovery/rollback path are established.

## Artifacts

- vendor_boot_modules_audit.tsv: manifest of 432 vendor_boot ramdisk modules.
- vendor_ramdisk_extracted/: extracted vendor ramdisk cpio files.
- config: exact decompressed running kernel config.
