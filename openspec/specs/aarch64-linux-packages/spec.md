# aarch64-linux-packages Specification

## Purpose

Defines automated multi-architecture packaging and release publication for `aarch64` Linux `.deb`, `.rpm`, and `.AppImage` (with `.zsync`) artifacts alongside `x86_64` in both nightly and stable release pipelines.

## Requirements

### Requirement: Build aarch64 packages in nightly and release pipelines
The CI/CD build pipelines SHALL build `.AppImage` (with `.zsync`), `.deb`, and `.rpm` packages for `aarch64` in addition to `x86_64` on every nightly and stable release run.

#### Scenario: Nightly CI build produces aarch64 packages
- **WHEN** the nightly workflow (`appimage.yml`) runs on a push, pull request, or manual dispatch
- **THEN** the `build` matrix executes both `x86_64` and `aarch64` jobs and produces `aarch64` `.AppImage`, `.AppImage.zsync`, `.deb`, and `.rpm` artifacts

#### Scenario: Stable release build produces aarch64 packages
- **WHEN** the stable release workflow (`release.yml`) runs on a release tag or manual dispatch
- **THEN** the `build` matrix executes both `x86_64` and `aarch64` jobs and produces `goverlay-<version>-aarch64.AppImage`, `goverlay-<version>-aarch64.AppImage.zsync`, `goverlay-<version>-aarch64.deb`, and `goverlay-<version>-aarch64.rpm`
### Requirement: Uniform Qt6 toolkit dependency across architectures
All `aarch64` `.deb`, `.rpm`, and `.AppImage` builds SHALL compile against Qt6 and declare Qt6 runtime dependencies (`libqt6pas6` for `.deb`, `qt6pas >= 6.2.0` for `.rpm`), matching `x86_64`.

#### Scenario: DEB package for arm64 declares Qt6 dependency
- **WHEN** `packaging/deb/build-deb.sh` runs on `aarch64`
- **THEN** the generated `.deb` control metadata sets `Architecture: arm64` and `Depends` includes `libqt6pas6` (not `libqt5pas1`)

#### Scenario: RPM package for aarch64 declares Qt6 dependency
- **WHEN** `packaging/rpm/build-rpm.sh` runs on `aarch64`
- **THEN** the generated `.rpm` spec requires `qt6pas >= 6.2.0` (not `qt5pas`)
### Requirement: Publish aarch64 packages to GitHub Releases
Both the nightly pre-release and stable GitHub Release jobs SHALL download and attach all `aarch64` `.AppImage`, `.AppImage.zsync`, `.deb`, and `.rpm` assets alongside `x86_64` and Flatpak bundles.

#### Scenario: Nightly pre-release includes aarch64 assets
- **WHEN** `release_nightly` runs on `main`
- **THEN** the `nightly` GitHub Release includes the `aarch64` `.AppImage`, `.AppImage.zsync`, `.deb`, and `.rpm` files

#### Scenario: Stable release includes aarch64 assets
- **WHEN** the `release` job runs for a release tag
- **THEN** the GitHub Release includes the `aarch64` `.AppImage`, `.AppImage.zsync`, `.deb`, and `.rpm` files
