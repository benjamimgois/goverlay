# Spec Delta

## REMOVED Requirements

### Requirement: Flatpak shared host config directory alignment
**Reason**: Goverlay no longer ships or runs as a Flatpak package requiring sandbox-specific `HOST_XDG_CONFIG_HOME` redirection.
**Migration**: Tool configuration directories resolve directly through standard XDG config paths (`XDG_CONFIG_HOME` / `~/.config`).

### Requirement: Flatpak application data directory alignment
**Reason**: Goverlay no longer runs inside a Flatpak sandbox with an isolated `XDG_DATA_HOME/goverlay` data root.
**Migration**: Migrating Flatpak users copy existing profiles from `~/.var/app/io.github.benjamimgois.goverlay/data/goverlay/` to `~/.local/share/goverlay/`.
