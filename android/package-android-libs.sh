#!/usr/bin/env bash
# Reconstructed packaging step for Schlen QEMU Android native closure (patchelf 0.19.3).
set -euo pipefail
BUILD_DIR="${1:-/root/schlen-qemu/build-aarch64}"
SYSROOT_LIB="${2:-/opt/termux-sysroot/data/data/com.termux/files/usr/lib}"
OUT_DIR="${3:-/root/schlen-qemu/qemu-android-libs-clean}"

rm -rf "$OUT_DIR"
mkdir -p "$OUT_DIR"
cp -L "$BUILD_DIR/qemu-system-aarch64" "$OUT_DIR/libqemu-system-aarch64.so"
cp -L "$BUILD_DIR/qemu-img" "$OUT_DIR/libqemu-img.so"
for name in \
  libglib-2.0.so libgio-2.0.so libgobject-2.0.so libgmodule-2.0.so \
  libpixman-1.so libslirp.so libffi.so libpcre2-8.so libiconv.so \
  libandroid-shmem.so libandroid-support.so libz.so libfdt.so; do
  cp -L "$SYSROOT_LIB/$name" "$OUT_DIR/$name"
done

# Unversioned NEEDED replacement map recovered from the original packaged closure.
REPLACEMENTS=(
  "libz.so.1 libz.so"
  "libgio-2.0.so.0 libgio-2.0.so"
  "libgobject-2.0.so.0 libgobject-2.0.so"
  "libglib-2.0.so.0 libglib-2.0.so"
  "libgmodule-2.0.so.0 libgmodule-2.0.so"
  "libfdt.so.1 libfdt.so"
)

for file in "$OUT_DIR"/*.so; do
  name="$(basename "$file")"
  args=(--set-rpath '$ORIGIN')
  case "$name" in
    libqemu-*) ;;
    *) args+=(--set-soname "$name") ;;
  esac
  needed="$(patchelf --print-needed "$file")"
  for pair in "${REPLACEMENTS[@]}"; do
    read -r old new <<< "$pair"
    if printf '%s\n' "$needed" | grep -qx "$old"; then
      args+=(--replace-needed "$old" "$new")
    fi
  done
  patchelf "${args[@]}" "$file"
done

echo "Packaged closure in $OUT_DIR"
sha256sum "$OUT_DIR"/*.so | sort

