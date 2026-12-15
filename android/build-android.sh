#!/usr/bin/env bash
set -euo pipefail

# Schlen QEMU 11.1.4 Android/NDK build script.
# Configure arguments are copied from the build node's build-aarch64/config.log.

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ANDROID_NDK_ROOT="${ANDROID_NDK_ROOT:-/opt/android-ndk-r27}"
TERMUX_SYSROOT="${TERMUX_SYSROOT:-/opt/termux-sysroot}"
TERMUX_PREFIX="$TERMUX_SYSROOT/data/data/com.termux/files/usr"
QEMU_SRC="${QEMU_SRC:-$PWD/qemu-11.1.4}"
BUILD_DIR="${BUILD_DIR:-$PWD/build-aarch64}"
INSTALL_PREFIX="${INSTALL_PREFIX:-/opt/schlen-qemu-install}"
CROSS_PREFIX="aarch64-linux-android29-"

export PATH="$SCRIPT_DIR/ndk-bin:$PATH"
export ANDROID_NDK_ROOT

if [ "${SKIP_PATCH:-0}" != "1" ]; then
    for patch_file in "$SCRIPT_DIR"/patches/*.patch; do
        patch -d "$QEMU_SRC" -p1 < "$patch_file"
    done
fi

# Build the aarch64 setjmp replacement archive (Android bionic workaround).
mkdir -p "$BUILD_DIR/_lib" "$BUILD_DIR/_setjmp-aarch64"
cp -r "$SCRIPT_DIR/setjmp-aarch64/." "$BUILD_DIR/_setjmp-aarch64/"
(
    cd "$BUILD_DIR/_setjmp-aarch64"
    "${CROSS_PREFIX}gcc" -O2 -g0 -I"$TERMUX_PREFIX/include" -I. -c setjmp.S -o setjmp.o
    "${CROSS_PREFIX}ar" cru "$BUILD_DIR/_lib/libandroid-setjmp.a" setjmp.o
)

export CFLAGS="-O2 -g0 -I$TERMUX_PREFIX/include"
export CXXFLAGS="$CFLAGS"
export LDFLAGS="-Wl,-z,max-page-size=16384 -Wl,-z,common-page-size=16384 -L$BUILD_DIR/_lib -L$TERMUX_PREFIX/lib -l:libandroid-setjmp.a -Wl,-rpath-link,$TERMUX_PREFIX/lib -landroid-shmem -llog"

mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"
"$QEMU_SRC/configure" \
    --target-list=aarch64-softmmu \
    --cross-prefix="$CROSS_PREFIX" \
    --prefix="$INSTALL_PREFIX" \
    --disable-docs \
    --disable-werror \
    --disable-stack-protector \
    --disable-guest-agent \
    --disable-gtk \
    --disable-sdl \
    --disable-sdl-image \
    --disable-vte \
    --disable-vnc \
    --disable-spice \
    --disable-curses \
    --disable-gnutls \
    --disable-nettle \
    --disable-gcrypt \
    --disable-curl \
    --disable-libssh \
    --disable-libnfs \
    --disable-libusb \
    --disable-usb-redir \
    --disable-lzo \
    --disable-snappy \
    --disable-bzip2 \
    --disable-lzfse \
    --disable-zstd \
    --disable-png \
    --disable-xen \
    --disable-xen-pci-passthrough \
    --disable-seccomp \
    --disable-libiscsi \
    --disable-libvduse \
    --disable-multiprocess \
    --disable-plugins \
    --disable-bpf \
    --disable-vhost-crypto \
    --disable-vhost-kernel \
    --disable-vhost-net \
    --disable-vhost-user \
    --disable-vhost-user-blk-server \
    --disable-vhost-vdpa \
    --enable-virtfs \
    --enable-slirp \
    --enable-fdt=system \
    --enable-trace-backends=nop

ninja -C "$BUILD_DIR" qemu-system-aarch64 qemu-img
echo "Built: $BUILD_DIR/qemu-system-aarch64 and $BUILD_DIR/qemu-img"
echo "Next: normalize NEEDED/SONAME/RUNPATH with patchelf 0.19.3 and verify 16 KB LOAD alignment."
