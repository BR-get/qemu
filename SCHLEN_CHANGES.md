# Schlen fork baseline

- Upstream: https://github.com/qemu/qemu
- Baseline: `v11.1.4` (`d82d183997549b1c62836a19621dad1cb48fbaf5`)
- Schlen branch: `schlen/main`
- License: GPL-2.0 (see `COPYING` / `LICENSE`)
- Upstream `master`, `stable-*` branches and tags are preserved in this fork.

## Purpose

This fork is the source and patch home for the controlled QEMU build used by Schlen Terminal's QEMU TCG runtime on Android ARM64.

## Schlen changes

- Initial fork baseline only; Android/NDK build scripts, Termux-derived Android patches, and 16 KB page-alignment notes will be tracked here.