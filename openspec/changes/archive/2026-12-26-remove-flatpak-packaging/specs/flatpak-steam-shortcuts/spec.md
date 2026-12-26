# Spec Delta

## REMOVED Requirements

### Requirement: Read-Only Steam Directory Permissions in Flatpak Manifests
**Reason**: The Flatpak manifests containing Steam permission declarations are removed.
**Migration**: AppImage and native builds access Steam directories directly without sandbox restrictions.

### Requirement: User Guidance Dialog in Flatpak Runtime
**Reason**: Goverlay no longer runs inside a Flatpak sandbox where Steam shortcut creation is blocked.
**Migration**: Shortcut creation runs directly via *Create Steam Shortcut* or the AppImage first-launch integration dialog.
