# Proposal

## Why

Since introducing the unified `bgmod/bgmod` launch command (`unified-bgmod-launcher`), Goverlay displays `FGameProfileStatusPanel` + `FUseGlobalBtn` (`overlayunit.pas:3383-3415, 11733-11762`) in the top-right corner when a game is selected on a configuration tab. That control is a sharp-cornered (`0px` radius), flat dark-green `TPanel` (`RGB(30, 74, 56)`, `230x24px`) that clashes with Goverlay's rounded slate-navy pill design language (`TFloatingActionDock`), breaks contrast in Light Theme (hardcoded dark colors overwritten by `DoApplyTheme` and not refreshed on live theme switches), crowds MangoHud's 6-tab bar (`Presets`, `Visual`, `Performance`, `Metrics`, `Extras`, `PasPlot`) at minimum window width (`1045px`), leaks onto `FHomeTabSheet` (Status), and only supports one-way switching (`Custom -> Global`) with no way to resume a paused (`ENABLED=0`) custom profile from configuration tabs.

## What Changes

- Replace `FGameProfileStatusPanel`, `FGameProfileStatusLbl`, and `FUseGlobalBtn` with a compact custom-drawn segmented pill (`TGameProfilePill` in `profile_pill.pas`) anchored in the top-right header (`Global | ● Custom`, `~168x28px`, `6px` corner radius) using the approved emerald accent (`#2ECC71` Dark / `#27AE60` Light) and full Dark & Light theme support.
- Support bidirectional 1-click profile switching from any tool configuration tab:
  - Clicking `Global` while `Custom` is active pauses the custom profile (`ENABLED=0`, preserving saved config files) and reloads Global settings.
  - Clicking `Custom` while `Global` is active resumes a paused custom profile (`ENABLED=1`) without overwriting saved files, or clones Global into a new custom profile if none exists yet.
  - Display a subtle amber indicator and contextual tooltip on the `Custom` segment when a paused custom profile exists (`ENABLED=0` with `bgmod.conf` present).
- Hide the pill on `FHomeTabSheet` (Status) in addition to `gamesTabSheet`, and refresh its theme palette in `themeMenuItemClick` (protected from `DoApplyTheme` clobbering via `Tag = 9999`).
- Update and expand automated GUI tests in `tests/gui/gui_test_cases.pas` to cover the segmented pill states, bidirectional switching, paused-profile resumption, tab visibility, and live theme switching.

## Capabilities

### New Capabilities
<!-- None -->

### Modified Capabilities
- `unified-bgmod-launcher`: Replace the legacy top-right `Custom Profile` / `Use Global` banner requirement scenarios with the harmonized `Global | Custom` segmented profile pill, adding bidirectional switching (including resuming paused custom profiles without overwriting), theme-aware rendering, and `FHomeTabSheet` visibility exclusion.

## Impact

- `profile_pill.pas` (new unit implementing `TGameProfilePill` and `TGameProfilePillState`)
- `goverlay.lpi` (register `profile_pill.pas`)
- `overlayunit.pas` (replace `FGameProfileStatusPanel` / `FGameProfileStatusLbl` / `FUseGlobalBtn` with `FGameProfilePill`, add `UseCustomProfileClick`, update `UpdateGameProfileStatusUI` and `themeMenuItemClick`)
- `tests/gui/gui_test_cases.pas` (update existing auto-promotion GUI test and add segmented pill tests)
