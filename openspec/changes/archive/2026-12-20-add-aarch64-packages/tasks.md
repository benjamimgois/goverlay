# Tasks

## 1. Standardize Packaging Scripts on Qt6

- [x] 1.1 Update `appimage/get-dependencies.sh` to install `lazarus-qt6` and `qt6pas` unconditionally across architectures (keeping the `aarch64` AUR build block for `vkbasalt`), and verify via `sh -n appimage/get-dependencies.sh`.
- [x] 1.2 Update `packaging/deb/build-deb.sh` to keep `DEB_ARCH="arm64"` for `aarch64` while removing the `libqt6pas6` -> `libqt5pas1` substitution, and verify via `bash -n packaging/deb/build-deb.sh`.
- [x] 1.3 Update `packaging/rpm/build-rpm.sh` to remove the `qt6pas >= 6.2.0` -> `qt5pas` substitution for `aarch64`, and verify via `bash -n packaging/rpm/build-rpm.sh`.

## 2. Enable aarch64 in Nightly and Release Workflows

- [x] 2.1 Update `.github/workflows/appimage.yml` to add `arch: aarch64` (`runner: ubuntu-24.04-arm`) to `jobs.build.strategy.matrix.include` and download `AppImage-aarch64` in `jobs.release_nightly`, and verify YAML syntax is valid.
- [x] 2.2 Update `.github/workflows/release.yml` to add `arch: aarch64` (`runner: ubuntu-24.04-arm`) to `jobs.build.strategy.matrix.include`, parameterize the AppImage/DEB/RPM rename and `stable-packages-${{ matrix.arch }}` artifact upload, and download `stable-packages-aarch64` in `jobs.release`, and verify YAML syntax is valid.

## 3. CI Verification

- [ ] 3.1 Verify `openspec validate add-aarch64-packages` passes locally and confirm that the `build (aarch64)` job in `.github/workflows/appimage.yml` succeeds on GitHub Actions, producing `.AppImage`, `.AppImage.zsync`, `.deb`, and `.rpm` artifacts for `aarch64`.
