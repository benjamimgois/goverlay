# Spec Delta

## ADDED Requirements

### Requirement: Preserve AppImage Steam shortcut integration assets
Clear Configuration SHALL preserve the persistent Steam shortcut launch wrapper (`goverlay-steam-launch.sh`) and shortcut icon (`goverlay.png`) installed under GOverlay's user data directory so existing non-Steam GOverlay shortcuts remain launchable after configuration cleanup.

#### Scenario: Clear Configuration on Steam Deck with a Steam shortcut
- **WHEN** the user runs Clear Configuration from an AppImage installation that has a Steam non-Steam shortcut pointing to `~/.local/share/goverlay/goverlay-steam-launch.sh`
- **THEN** `goverlay-steam-launch.sh` and `goverlay.png` remain present while user configuration, caches, logs, and game/tool payload files are removed

#### Scenario: Repeated Clear Configuration preserves wrapper permissions
- **WHEN** Clear Configuration runs after the persistent Steam wrapper was already installed
- **THEN** the wrapper file is not unlinked or overwritten during cleanup and keeps its executable permissions
