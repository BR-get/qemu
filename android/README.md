# Schlen QEMU Android build materials

Build inputs recovered from the Debian build node `/root/schlen-qemu` on 2026-12-16
for QEMU `v11.1.4` (`aarch64-softmmu`).

- `patches/`: 23 Android/Termux compatibility patches applied to QEMU 11.1.4.
- `setjmp-aarch64/`: bionic setjmp replacement sources compiled into `libandroid-setjmp.a`.
- `ndk-bin/`: NDK r27 compiler wrappers using `--target=aarch64-linux-android29` and Termux sysroot pkg-config.
- `build-android.sh`: reproducible build script reconstructed from the recorded configure args in `config.log`.
- `config.log` / `configure.log`: raw configure logs captured on the build node.

## Recorded configure options

Exact options are stored in `config.log` and mirrored in `build-android.sh`. The build uses
`--target-list=aarch64-softmmu`, `--cross-prefix=aarch64-linux-android29-`,
`--enable-virtfs --enable-slirp --enable-fdt=system --enable-trace-backends=nop`,
with graphics/audio/xen/seccomp/vhost/plugin features disabled.

Linker flags recorded in the build log include:

```text
-Wl,-z,max-page-size=16384 -Wl,-z,common-page-size=16384
-L<termux-prefix>/lib -l:libandroid-setjmp.a -Wl,-rpath-link,<termux-prefix>/lib
-landroid-shmem -llog
```

The 15 `.so` files packaged in `BR-get/schlen-runtime/prebuilt/qemu/arm64-v8a/`
were verified against the build node's `/root/schlen-qemu/qemu-android-libs` by SHA256.
`patchelf 0.19.3` was used to normalize NEEDED/SONAME/RUNPATH before packaging; the exact
patchelf invocation has not been recovered yet and remains a follow-up item.
