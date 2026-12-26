# Spec Delta

## REMOVED Requirements

### Requirement: CI Workflow Flatpak Runtime Version
**Reason**: All Flatpak build jobs and workflows (`flatpak-release.yml` and `build-flatpak` jobs in `appimage.yml` and `release.yml`) are removed.
**Migration**: CI builds and publishes AppImage, `.deb`, and `.rpm` artifacts only.

### Requirement: Local Build Script Runtime Version
**Reason**: `flatpak/build-flatpak.sh` and the `flatpak/` directory are removed.
**Migration**: Build locally via `make` or the AppImage packaging scripts under `appimage/`.
