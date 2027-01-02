# Proposal

## Why

The Profile Hub's primary **Apply** button (Game and Global hubs) only shows Goverlay's cyan accent color on the first visit. After opening any sidebar tool tab and returning to the Hub, the button reverts to the default slate-gray button style because the Hub's direct Qt stylesheets are lost when LCL destroys and recreates the Games tab handle.

## What Changes

- Reapply the Profile Hub's theme styles every time the Hub is shown, not only when it is first constructed, so the **Apply** button keeps its cyan accent color regardless of navigation history.
- Ensure all Hub controls styled directly through Qt (Apply button, row cards, badges, sidebar action buttons) recover their intended styling after the Games tab is hidden and re-added.
- Add a regression test covering hide/navigate-away and return-to-Hub flows for the Apply button styling.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `game-profile-hub`: Add a requirement that the Profile Hub's accent and custom styling, including the cyan Apply button, persist across navigation away from and back to the Hub.

## Impact

- `game_hub.pas`: Hub entry/refresh lifecycle (`InitHub`, `RefreshHub`, `ApplyTheme`, `ShowGameHub`, `ShowGlobalHub`, `HideHub`).
- `tests/gui/gui_test_cases.pas`: GUI regression coverage for Hub styling after navigation.
- No public API, configuration, or data format changes.
