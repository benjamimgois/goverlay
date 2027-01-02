# Design

## Context

`TSidebarNavHelper.BuildNavRail` previously loaded `ui_state` from Goverlay's config folder only to override an always-expanded default. Handheld detection already exists as `systemdetector.IsHandheldOrAPU`, using Steam Deck/Gamescope signals and handheld APU identifiers. PasCube renders all HUD controls with `TTextOverlay` and dispatches pointer input through `TPasCubeScreen.PointerEvent`, with `KEYCODE_ESCAPE` already terminating the app.

## Goals / Non-Goals

**Goals:**
- Collapse the sidebar automatically on handheld/Steam Deck first run while leaving desktops expanded.
- Honor any saved `ui_state` choice (`1` collapsed / `0` expanded) over the first-run default.
- Persist every user toggle so expanded sidebar on a handheld remains expanded in later sessions.
- Provide an obvious mouse/touch-accessible Close button in PasCube that works across every screen phase and during methodology dialogs.

**Non-Goals:**
- Changing the first-run setup wizard or resetting existing user preferences.
- Adding advanced titlebar/chrome controls or new PasCube keyboard shortcuts beyond the existing Escape behavior.

## Decisions

1. **Centralized sidebar preference helper**: Add `TConfigManager.GetUIStateFilePath`, `LoadSidebarCollapsedState`, and `SaveSidebarState`. The loader takes the handheld default as a parameter and only overrides it when `ui_state` contains a valid `0`/`1` first line; corrupt or missing state falls back to the handheld default. `BuildNavRail` passes `systemdetector.IsHandheldOrAPU`; both `NavToggleClick` and `CubeAutoLaunchMenuItemClick` save through the shared helper.
2. **PasCube close button geometry**: Place a `112x54` virtual-pixel button at `(10, 12)` in the top-left corner, inside the results left margin and clear of slide titles/content, visible across idle, benchmark, results, and methodology phases. Draw it last in `Update` using `DrawCyberButton` role 2 for danger/close styling with hover feedback.
3. **PasCube pointer handling**: Intercept left pointer Down inside the close-button rect before other interactions, arm a pressed flag without starting cube drag/slide actions, and terminate on Up only when still over the button. Track hover on Motion. This prevents accidental drags or button actions underneath the close control.
4. **Tests**: Add logic tests for first-run handheld/desktop defaults, saved `0`/`1` overrides, and save/load round trip; compile `pascube` with `make pascube`; run logic and GUI suites.

## Risks / Trade-offs

- **[Risk] Handheld detection can flag integrated APU desktops** → Existing `IsHandheldOrAPU` is the project-wide handheld signal used by gamepad/keyboard helpers; collapse is a default only and any user expansion is persisted.
- **[Risk] Close button overlaps results slide border** → Positioned within the 96px left margin; slide content starts at x=126 while button ends at x=122, so only the transparent card edge is under the button.
- **[Risk] Stale `PointerEvent` hover state** → Hover updates on Motion and Down/Up checks the current pointer position before terminating.
