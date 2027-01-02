# Design

## Context

`assets/goverlay-steam-shortcut.py` installs `goverlay-steam-launch.sh` and `goverlay.png` into `~/.local/share/goverlay/` so Steam's non-Steam shortcut references stable paths instead of a temporary AppImage mount. Clear Configuration runs `CleanDirectoryWithPreservedBackups` over `GetGOverlayDataDir()` and native `~/.local/share/goverlay`, which previously removed these integration assets.

## Goals / Non-Goals

**Goals:**
- Keep existing Steam shortcuts launchable after Clear Configuration.
- Preserve only the two persistent integration assets, not user configs, logs, caches, or generated payload files.
- Keep backup-preservation behavior for unrecovered game `backups/` folders unchanged.

**Non-Goals:**
- Rewriting Steam's `shortcuts.vdf` during Clear Configuration.
- Changing desktop shortcut handling (already preserved).

## Decisions

1. **Exact preserved-file matching**: Add `IsPathExactlyPreserved` to `overlay_config.pas` and skip matching entries in `CleanDirectoryWithPreservedBackups` before symlink/file deletion. This preserves exact files while retaining existing ancestor-directory recursion for nested backup paths.
2. **Collect Steam assets for preservation**: Add `PreserveSteamShortcutAssets` that appends existing `goverlay-steam-launch.sh` and `goverlay.png` from both dynamic GOverlay data dir and native `~/.local/share/goverlay/`. Call it from `TClearConfigThread.Execute` before directory cleanup.
3. **Regression test**: Exercise the real path collection and cleanup helper in the isolated test home, asserting the wrapper and icon survive while `goverlay.conf` and nested bgmod payload are removed.

## Risks / Trade-offs

- **[Risk] Stale wrapper after moving AppImage** → Wrapper itself is static (`exec env -u LD_LIBRARY_PATH -u LD_PRELOAD "$@"`); the AppImage path lives in Steam `LaunchOptions`, so preserving the wrapper remains valid.
- **[Risk] Preserving arbitrary files accidentally** → Only the two explicit integration asset paths are added to the preserved list.
