# POCO F8 Pro (`annibale`) — compatibility audit

Date: 2026-11-30

## Scope and evidence

This audit uses the current-turn files in the working environment plus previously supplied device command output. It does **not** claim a successful kernel build or a boot test.

### Confirmed target runtime

- Device: POCO F8 Pro, codename `annibale` (user supplied).
- Firmware: `OS4.0.2.0.XPKEUXM` (user supplied).
- Runtime kernel:
  `6.6.118-android15-8-g0908354dac1b-ab16143355-4k`.
- Embedded boot image build string: Android Clang 18.0.0, LLD 18.0.0, build date Thu Aug 20 09:40:32 UTC 2026.
- `boot.img` is recognized as an Android boot image.
- `vendor_boot_b` contains the same 6.6.118 kernel release string.
- `dtbo_b` contains Qualcomm `sun` / `sun-mtp` compatibles.

## Source candidates

| Candidate | Resolved revision | Kernel version | Assessment |
|---|---|---:|---|
| Xiaomi `annibale-w-oss` | `f66f8c8bcbe38044fab61d44ea7f7c224f82b3ea` | 6.6.57 | Correct device source branch, but not the current runtime kernel baseline. Not approved as a drop-in replacement. |
| ACK `android15-6.6-2026-01_r1` | `f9c84f40b6ba6152b6f51daba0193c9564af4172` | 6.6.118 | Version line matches, but the tag is only a candidate baseline. It is not proven to contain the exact vendor commit or Xiaomi device integration used by this firmware. |

The abbreviated commit `g0908354dac1b` could not be resolved by the previous source-audit workflow using a fetch-by-abbreviated-SHA attempt. This is inconclusive: a server may refuse an unadvertised abbreviated SHA. Exact stock source provenance remains unresolved.

## Configuration comparison

`running_kernel_config.gz` was decompressed and compared line-by-line:

- `/mnt/data/config` is byte-for-byte identical to the decompressed running config.
- `/mnt/data/kernel_config` differs by one option: it omits `CONFIG_ARM64_ERRATUM_4118414=y`.

Relevant runtime settings include:

- `CONFIG_ARM64_4K_PAGES=y`
- `CONFIG_MODULES=y`
- `CONFIG_MODVERSIONS=y`
- `CONFIG_CFI_CLANG=y`
- `CONFIG_LTO_NONE=y`
- `CONFIG_SHADOW_CALL_STACK=y`
- `CONFIG_TRIM_UNUSED_KSYMS=y`
- `CONFIG_UNUSED_KSYMS_WHITELIST="abi_symbollist.raw"`
- `CONFIG_GKI_HACKS_TO_FIX=y`

Use `/mnt/data/config` as the exact captured config baseline, not the older `kernel_config`. Do not disable symbol trimming or change the ABI whitelist as a shortcut.

## Vendor modules: blocking discrepancy

The supplied `vendor_dlkm.img` is an EROFS image. Previously extracted module metadata from this same user-supplied image reported 384 `.ko` files, all with `vermagic` families based on Linux **6.6.57**, including:

- `6.6.57-android15-8-4k`
- `6.6.57-android15-8-gac38060c57b2-4k`
- `6.6.57-4k-gac38060c57b2`

The runtime kernel is **6.6.118**. This is a material mismatch requiring explanation before choosing the source baseline.

Important limitations:
- `vermagic` mismatch alone does not provide the full ABI/KMI verdict.
- `Module.symvers`, per-module `__versions` CRCs, exported-symbol lists, and the actual module load path have not yet been compared.
- The current analysis environment has no EROFS extraction utility, so the 384 modules could not be re-extracted from the EROFS image in this pass.
- A previous empty `dmesg` grep for module errors is not proof of compatibility.

Do not assume the 6.6.57 Xiaomi branch will preserve modules, and do not assume the 6.6.118 ACK tag will preserve vendor ABI merely because its version number matches.

## KernelSU / SUSFS state

- `/proc/modules` previously showed `kernelsu` loaded as an out-of-tree module (LKM).
- The requested target is KernelSU built into the kernel, not LKM.
- No KernelSU built-in patch has been applied or built.
- No SUSFS patch has been applied or tested with `git apply --check`.
- No `Image`, `Image.gz`, `boot.img`, or flashable package has been built.

## Current decision

**No candidate is approved for flashing.**

1. Xiaomi 6.6.57: correct device source, wrong kernel baseline relative to the running 6.6.118 runtime; treat as a vendor/device reference only until ABI evidence proves otherwise.
2. ACK 6.6.118: best version-line candidate, but not yet an `annibale`-ready source tree. Exact stock commit, Xiaomi downstream changes, device build config, KMI symbol list, and module CRCs must be recovered/verified.
3. Do not mix the Xiaomi 6.6.57 device tree with the ACK 6.6.118 source by copying files blindly.

## Remaining required checks

- Resolve the exact stock source commit corresponding to `g0908354dac1b`, or obtain Xiaomi's matching 6.6.118 source snapshot/patch series.
- Extract `vendor_dlkm.img` and preserve all 384 `.ko` files plus `modules.dep`, `modules.load`, `modules.alias`, and related metadata.
- Obtain the matching `Module.symvers` / KMI symbol list for the running kernel and compare each vendor module's `__versions` CRCs.
- Verify the source's `kernelrelease`, compiler, LTO/CFI/SCS settings, ABI whitelist, and Kleaf targets against the runtime image.
- Pin KernelSU and SUSFS commits, test every patch against the selected tree, then compile a non-flash test artifact.
- Only after successful build and ABI checks, inspect boot header v4 packaging and run a recovery/fastboot boot test with a verified rollback image.
