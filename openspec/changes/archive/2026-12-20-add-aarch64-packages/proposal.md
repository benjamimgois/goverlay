# Proposal

## Why

Goverlay already builds and publishes `aarch64` Flatpak bundles for both nightly and stable releases, but `.deb`, `.rpm`, and `.AppImage` packages are currently built only for `x86_64`. Users on ARM64 Linux systems (such as Raspberry Pi, Apple Silicon Linux, and ARM64 desktops/handhelds) need native `.deb`, `.rpm`, and `.AppImage` packages published alongside `x86_64` in every nightly and release workflow.

## What Changes

- Expand the GitHub Actions package build matrix in both nightly (`.github/workflows/appimage.yml`) and stable release (`.github/workflows/release.yml`) workflows to build on `aarch64` (`ubuntu-24.04-arm`) in addition to `x86_64` (`ubuntu-latest`).
- Standardize `aarch64` builds on **Qt6** (`lazarus-qt6` and `qt6pas` / `libqt6pas6`) instead of the legacy Qt5 fallback in `appimage/get-dependencies.sh`, `packaging/deb/build-deb.sh`, and `packaging/rpm/build-rpm.sh`.
- Parameterize package renaming and artifact upload/download steps in `.github/workflows/release.yml` and `.github/workflows/appimage.yml` so `aarch64` `.AppImage` (+ `.zsync`), `.deb`, and `.rpm` artifacts are published to GitHub Releases alongside `x86_64` and Flatpak bundles.

## Capabilities

### New Capabilities
- `aarch64-linux-packages`: Automated building and release publication of Qt6-based `aarch64` `.deb`, `.rpm`, and `.AppImage` (with `.zsync`) packages in both nightly and stable release workflows.

### Modified Capabilities
<!-- No existing spec requirements are modified; appimage-delta-updates already parameterizes UPINFO and .zsync by architecture. -->

## Impact

- `.github/workflows/appimage.yml`: `build` matrix and `release_nightly` artifact downloads.
- `.github/workflows/release.yml`: `build` matrix, package renaming/upload steps, and `release` artifact downloads.
- `appimage/get-dependencies.sh`: Unified `lazarus-qt6` and `qt6pas` installation across architectures (keeping AUR build for `vkbasalt` on `aarch64`).
- `packaging/deb/build-deb.sh` and `packaging/rpm/build-rpm.sh`: Removal of `aarch64` Qt5 dependency overrides (`libqt5pas1` / `qt5pas`), aligning on `libqt6pas6` and `qt6pas >= 6.2.0`.
