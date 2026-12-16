# QEMU Android/NDK build record (Schlen fork)

This file records the provenance of the QEMU 11.1.4 binaries used by Schlen Terminal's QEMU TCG runtime. The recovered Termux-derived patches, aarch64 setjmp sources, NDK wrappers, configure logs and a reproducible build script are archived under `android/`.

## Baseline

- Upstream: https://github.com/qemu/qemu
- Tag: `v11.1.4` (`d82d183997549b1c62836a19621dad1cb48fbaf5`)
- Schlen branch: `schlen/main`
- License: GPL-2.0 (see `COPYING` / `LICENSE`); some components under LGPL/compatible licenses as marked in upstream source files.

## Build environment recorded on the Debian build node

- Target: Android AArch64 (`qemu-system-aarch64`, `qemu-img`), NDK r27 (`27.0.12077973`), Meson 1.12.1, Ninja 1.10.1.
- Termux AArch64 sysroot dependencies: glib, pixman, libslirp, libffi, pcre2, zlib, iconv; self-built `libfdt`.
- Termux Android patches and build scripts are archived under `android/patches/` and `android/build-android.sh`; exact configure arguments come from `android/config.log`.
- `patchelf` 0.19.3 was used to normalize `NEEDED`, `SONAME` and `RUNPATH` in the produced shared library closure.
- Every native ELF in the closure has 16 KB-aligned LOAD segments for Android 17 compatibility.

## Artifact correspondence

These binaries are packaged in `BR-get/schlen-runtime` under `prebuilt/qemu/arm64-v8a/` and copied into `:runtime-qemu` by Gradle:

| File | Bytes | SHA256 |
|---|---:|---|
| `libandroid-shmem.so` | 68089 | `04eb031e9f55b688046b0fc3c36c7c9774a1365e461254fb9a73c90f8682964b` |
| `libandroid-support.so` | 67865 | `aadf46f6e8c869dd6d029bb73d0d0d5c54435f271ca468f327d0947ca2674197` |
| `libfdt.so` | 40904 | `3eb814cb8a4ba3cdb1801e648d691753dd02d1a9f81be1d3ebbb248a303fbe3d` |
| `libffi.so` | 87560 | `49033a36358ba50e00722687692eec72bdadf0bb897637f3ba0faa2b95d4a19d` |
| `libgio-2.0.so` | 2573025 | `9fee447592b7d764b6a4e8f9e5dab2ff49d8ab4930e060e8c42e70b0dc550cd5` |
| `libglib-2.0.so` | 1354873 | `1389607b48af6ca848047e9f85863c24b2a5ab8fcc7d6981e427c56618f6306e` |
| `libgmodule-2.0.so` | 134713 | `e580a515abc26382ab13c8f98256bf3ecd70159c9089289d0059bed2ba71b022` |
| `libgobject-2.0.so` | 492529 | `9930a12dc69bef46bf7e56c4a381f3ab61be5aa0fd5166d60fcca7b4743f0368` |
| `libiconv.so` | 1083488 | `a724d732f41a944e3ba62a6d2623b54a0dc91d5fa89ea0a00ffc249fac99708f` |
| `libpcre2-8.so` | 479984 | `c377920ae65a2459379855f436d0fa794840e87f04102696998336b7134727b7` |
| `libpixman-1.so` | 566680 | `9255dc3246c20d3c70451f5cf1e1dec98ec28551642add6a9899c4594eba02d4` |
| `libqemu-img.so` | 2301553 | `09fb7b3eed7db82ddbf0bb00ea195a4a5e299eb3972bd1dd1d70c720521cf597` |
| `libqemu-system-aarch64.so` | 36127449 | `2fa69097049a239e7428c4e7e11f37e53622b37655377def0cb365a60b7056bd` |
| `libslirp.so` | 134321 | `86093801cd56caab1465aa2c1c63e1f5c105067387552a5f81b68bef8b007538` |
| `libz.so` | 134297 | `65edcdeff66cef9e0cb92f945c97a0aaea31ea6a317d57305d8847ff9af2607d` |

## Build inputs archived in this fork (2026-12-16)

- `android/patches/` (23 Termux/Android compatibility patches)
- `android/setjmp-aarch64/` (bionic setjmp assembly and headers)
- `android/ndk-bin/` (NDK r27 wrapper scripts)
- `android/build-android.sh` (reconstructed from the recorded configure arguments)
- `android/config.log`, `android/configure.log` (raw logs from the build node)
- All 15 packaged `.so` files were verified byte-for-byte against the build node output by SHA256.

## Follow-up required in this fork

- Recover/document the exact `patchelf` command sequence used to normalize NEEDED/SONAME/RUNPATH.
- Re-run `android/build-android.sh` from a clean source checkout and compare resulting SHA256 values before replacing the binary closure in `BR-get/schlen-runtime`.

## Clean rebuild attempt (2026-12-16, remote 20-core/40GB node)

- Clean source extracted from `qemu-11.1.4.tar.xz`, 23 Termux/Android patches applied, configured with the recorded flags, built with `ninja -j10` on a fresh 20-core/40GB Ubuntu node.
- First clean build (source/build dirs `clean-src` / `build-clean`): `qemu-system-aarch64` sha256 `c335ad5ac2d07b49ebe271d2e462aaa49b6685d2225025c0a5cc94df717a3ada`, `qemu-img` `f81a7af81e5a258da1428e3ad73fc606f8e39d64a4794c2242fde03815506e39`.
- Second clean build at the original path names (`qemu-11.1.4` / `build-aarch64`): `qemu-system-aarch64` sha256 `f838e703ea72d1bddd355f8a6398b25cfaf8be192a37fc46a07e846f58c29e25`, `qemu-img` `a03127b12ae2d0e7fed5d2b49701ad23a78252c05306e6d06ea68fcf0525b923`.
- Both clean builds succeeded; byte-for-byte identity with the originally packaged `.so` closure was not achieved (build paths/toolchain invocation affect hashes). The `patchelf` transformation was reconstructed: dependency libraries are copied from the Termux sysroot under unversioned names, given `--set-soname <name>` and `--set-rpath '$ORIGIN'`, and versioned `NEEDED` entries are rewritten via `--replace-needed` (`libz.so.1 -> libz.so`, `libgio-2.0.so.0 -> libgio-2.0.so`, `libgobject-2.0.so.0 -> libgobject-2.0.so`, `libglib-2.0.so.0 -> libglib-2.0.so`, `libgmodule-2.0.so.0 -> libgmodule-2.0.so`, `libfdt.so.1 -> libfdt.so`). The script is archived at `android/package-android-libs.sh`; byte-identical closure validation and device runtime validation of a replacement closure remain follow-up items.

## Closure replacement and device validation (2026-12-17)

- Fixed the packaging script race: `set -o pipefail` combined with `grep` -q` could terminate `patchelf --print-needed` early (SIGPIPE) and silently skip the first replacement (`libz.so.1 -> libz.so`). The script now captures `patchelf --print-needed` once and matches via `printf | grep -qx`.
- Packaged `qemu-android-libs-final` from the clean `build-aarch64` output on the 20-core/40GB node and replaced `schlen-runtime/prebuilt/qemu/arm64-v8a`:
  - `libqemu-system-aarch64.so`: 36,127,625 bytes, SHA256 `4ecbf72ee8fd2ce7466fe06abfd805c24c9b1c4797dbddd5ea403cb91928c831`
  - `libqemu-img.so`: 2,301,729 bytes, SHA256 `54463bc813bd104322f20c3f8ef8526a24600e6dadefe682c8d5e96c094cdc1e`
  - All NEEDED entries are unversioned (`libz.so`, `libgio-2.0.so`, `libgobject-2.0.so`, `libglib-2.0.so`, `libgmodule-2.0.so`, `libfdt.so`), RUNPATH is `$ORIGIN`.
- Device validation on 519dbac8 (Android 17 / arm64): installed APK reports SHA256 `09b49af7...` for `libqemu-system-aarch64.so` and `a6f89bad...` for `libqemu-img.so` after AGP stripping; both `--version` commands print QEMU 11.1.4. ST UI "启动 QEMU" booted Alpine 3.25.0 (kernel 7.3.7-1-virt) to `=== SCHLEN READY ===`; sending `uname -a` through the terminal returned the aarch64 Alpine kernel line.
- Byte-for-byte identity with the original closure is still not achieved (build paths / toolchain metadata / patchelf layout differ).

