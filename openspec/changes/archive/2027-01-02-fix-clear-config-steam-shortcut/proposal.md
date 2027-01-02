# Proposal

## Why

On Steam Deck Game Mode, GOverlay's Steam non-Steam shortcut launches a persistent wrapper script at `~/.local/share/goverlay/goverlay-steam-launch.sh` with the AppImage path in its launch options. Clear Configuration recursively cleaned `~/.local/share/goverlay`, deleting that wrapper script and the shortcut icon. After clearing configuration the Steam shortcut silently failed to start GOverlay even though the AppImage itself was intact.

## What Changes

- Preserve the persistent Steam shortcut launch wrapper (`goverlay-steam-launch.sh`) and icon (`goverlay.png`) when Clear Configuration cleans GOverlay's data directories.
- Extend preserved-path cleanup to skip exact preserved files as well as preserved backup directories.
- Keep regular configuration, logs, caches, game configs, and tool uninstall cleanup unchanged.
- Add a regression test ensuring preserved Steam wrapper/icon files survive cleanup while `goverlay.conf` and payload directories are removed.

## Capabilities

### New Capabilities

### Modified Capabilities
- `clear-configuration`: Adds preservation of AppImage Steam shortcut integration assets across Clear Configuration.

## Impact

Affected code: `overlay_config.pas`, `home_tab.pas`, `tests/logic/logic_test_cases.pas`. No schema changes.
