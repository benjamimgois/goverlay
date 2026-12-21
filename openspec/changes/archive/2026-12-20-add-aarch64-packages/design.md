# Design

## Context

See `proposal.md` for motivation. Currently:
- `.github/workflows/appimage.yml` and `.github/workflows/release.yml` already use `ubuntu-24.04-arm` for `build-flatpak` (`aarch64` / `arm64`), while their `build` job matrix only includes `x86_64` (`ubuntu-latest`) inside `ghcr.io/pkgforge-dev/archlinux:latest`.
- `appimage/get-dependencies.sh`, `packaging/deb/build-deb.sh`, and `packaging/rpm/build-rpm.sh` contain legacy `aarch64` branches that switch to Qt5 (`lazarus-qt5`, `qt5pas`, `libqt5pas1`), which conflicts with `LAZBUILDOPTS="--lazarusdir=/usr/lib/lazarus --widgetset=qt6"` in both workflows and `--ws=qt6` in `Makefile`.
- `release.yml` hardcodes `x86_64` / `amd64` filenames and artifact names (`stable-packages-x86_64`).

## Goals / Non-Goals

**Goals:**
- Run native `aarch64` package builds on `ubuntu-24.04-arm` using `ghcr.io/pkgforge-dev/archlinux:latest` in both `appimage.yml` and `release.yml`.
- Standardize `aarch64` and `x86_64` on Qt6 (`lazarus-qt6`, `qt6pas`, `libqt6pas6`, `qt6pas >= 6.2.0`).
- Publish `aarch64` `.AppImage`, `.AppImage.zsync`, `.deb`, and `.rpm` artifacts to both nightly and stable GitHub Releases using consistent naming (`goverlay-<version>-aarch64.<ext>` for stable releases).

**Non-Goals:**
- Cross-compiling `aarch64` from `x86_64` (native `ubuntu-24.04-arm` runners are already available and used for Flatpak).
- Modifying Flatpak build jobs (already building `aarch64` / `arm64`).
- Retaining Qt5 fallback builds for `aarch64`.

## Decisions

1. **Native ARM64 runner (`ubuntu-24.04-arm`) with `ghcr.io/pkgforge-dev/archlinux:latest`**
   - *Rationale*: Matches the existing `x86_64` Arch container packaging pipeline (`quick-sharun.sh`, `dpkg`, `rpm-org`) and avoids cross-compilation complexity for Free Pascal, Lazarus, and native C/C++ dependencies (`vkbasalt`, `vksumi`).
   - *Alternative considered*: Cross-compiling from `ubuntu-latest` or using a Debian/Fedora container per package format. Rejected because maintaining one container pipeline for AppImage/DEB/RPM is simpler and already established in the repo.

2. **Migrate `aarch64` to Qt6 (`lazarus-qt6` / `qt6pas`)**
   - *Rationale*: Aligns `aarch64` with `x86_64`, `Makefile` (`--ws=qt6`), and Flatpak (KDE 6.11 / Qt6). Eliminates diverging `deb`/`rpm` dependency overrides and avoids maintaining Qt5 UI compatibility.
   - *Alternative considered*: Keeping Qt5 on `aarch64` and overriding `LAZBUILDOPTS` to `--widgetset=qt5`. Rejected per user decision to standardize on Qt6.

3. **Keep `vkbasalt` AUR build on `aarch64`, Chaotic-AUR on `x86_64`**
   - *Rationale*: Chaotic-AUR only provides `x86_64` prebuilt binaries, whereas `makepkg -si --noconfirm -A` in `get-dependencies.sh` already handles `aarch64` for both `vkbasalt` and `vksumi`.

4. **Parameterize `release.yml` artifact naming and downloads**
   - *Rationale*: `dpkg-deb` produces `goverlay_<ver>_arm64.deb` while `rpmbuild` and `goverlay-appimage.sh` use `aarch64`. Mapping `matrix.arch == 'aarch64' ? 'arm64' : 'amd64'` for the intermediate `.deb` filename and renaming to `goverlay-${CLEAN_VERSION}-${{ matrix.arch }}.deb` keeps release asset names uniform with `.rpm`, `.AppImage`, and `.flatpak`.

## Risks / Trade-offs

- **Arch Linux ARM (`aarch64`) package availability in `ghcr.io/pkgforge-dev/archlinux:latest`** → `lazarus-qt6`, `qt6pas`, `vkbasalt` (AUR), `vksumi` (AUR), and `get-debloated-pkgs.sh` (`mangohud-mini`) + `quick-sharun.sh` must resolve cleanly on `aarch64` during the first CI run; any missing Arch ARM package or AUR build issue will surface immediately in the `build (aarch64)` job logs.
- **Qt6 runtime libs inside `aarch64` AppImage** → Verify `quick-sharun` bundles `libQt6Pas` and Qt6 plugins properly on `aarch64` without missing shared libraries.
