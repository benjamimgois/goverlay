# Spec Delta

## REMOVED Requirements

### Requirement: Declare MangoHud and vkBasalt Flatpak Extensions
**Reason**: Goverlay Flatpak packaging is discontinued in favor of the official AppImage and native distro packages.
**Migration**: Users on SteamOS and immutable distros should install the official AppImage with built-in self-update and Desktop/Steam integration.

### Requirement: Vulkan Layer Extension Directory Mapping
**Reason**: Goverlay Flatpak packaging and its extension mount layout are removed.
**Migration**: Native and AppImage builds use standard host or bundled Vulkan layers directly without Flatpak extension directories.

### Requirement: Flatpak Extension Detection and Version Discovery
**Reason**: Goverlay no longer runs inside a Flatpak sandbox and no longer reads Flatpak extension manifest metadata.
**Migration**: Version detection relies on local user-space installs and host system binaries/package managers.
