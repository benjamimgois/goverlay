# Proposal

## Why

On Steam Deck and handheld PCs, Goverlay's expanded left navigation sidebar consumes scarce horizontal screen space on first launch, so the app should start with the sidebar collapsed on handheld sessions while still respecting an explicit user expansion. Separately, PasCube runs fullscreen under SteamOS Game Mode without a compositor titlebar, leaving no on-screen Close button to exit the window.

## What Changes

- Default the left navigation sidebar to collapsed on the first launch when running on a handheld/Steam Deck session, while desktop sessions keep the expanded default.
- Persist the user's explicit sidebar collapse/expand toggle and always honor that saved choice on subsequent launches, including when a handheld user expands the sidebar.
- Centralize `ui_state` load/save in `TConfigManager` with logic tests covering first-run handheld/desktop defaults and saved-choice round trips.
- Add an always-visible, clickable `CLOSE` button to the PasCube overlay across idle, benchmark, results, and methodology screens, with hover/press feedback and immediate application termination on click.

## Capabilities

### New Capabilities
- `handheld-ui-defaults`: First-run handheld sidebar collapse default with persisted user override.

### Modified Capabilities
- `pascube-ui-presentation`: Adds an on-screen close control for fullscreen/Game Mode sessions.

## Impact

Affected code: `configmanager.pas`, `sidebar_nav.pas`, `pascube_src/src/UnitPasCubeScreen.pas`, and `tests/logic/logic_test_cases.pas`.
