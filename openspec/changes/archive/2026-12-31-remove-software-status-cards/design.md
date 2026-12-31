# Design

## Context

See `proposal.md` for motivation and scope. Currently:
- `optiscaler_tab.pas` mounts `optversionComboBox`, `unmanagedIniCheckBox` (`FUnmanagedIniToggle`), `FOsCustomInfoLbl`, `updateBitBtn`, `checkupdBitBtn`, `updateProgressBar`, `updatestatusLabel`, `FOsHelixLicenseBtn`, and `FDlssNrModelDllBrowseBtn` inside `FOsStatusCard`.
- `lossless_scaling_tab.pas` mounts `FLsDllPathEdit`, `FLsBrowseDllBtn`, `FLsDllStatusLabel`, `FLsLsfgAssistantBtn`, and `FLsMakoNoteLabel` inside `FLsStatusCard`.
- `reshade_tab.pas` mounts only passive status rows and update buttons inside `FStatusCard` (all duplicated on `home_tab.pas`).
- `overlayunit.pas` already hides `FFrameLimiterStatusCard` (`Visible := False`) while keeping the object allocated so legacy references remain safe.

## Goals / Non-Goals

**Goals:**
- Hide `FOsStatusCard`, `FLsStatusCard`, and `FStatusCard` cleanly (`Visible := False`, kept allocated for nil-safety).
- Reparent every functional control into the specific method card that owns it, eliminating cross-method clutter.
- Reclaim 126–170px of vertical height on all three tabs and eliminate visual overlap with the floating bottom-right dock (`[≡ | Preview | ✓ Apply]`).

**Non-Goals:**
- Modifying `home_tab.pas` module discovery, version checks, or update actions.
- Changing any configuration keys, INI/TOML serialization, or `bgmod` scripts.
- Deleting the hidden `TStatusCard` fields or passive labels in this pass.

## Decisions

1. **Keep status card panels allocated with `Visible := False`**
   - Matches the existing `FFrameLimiterStatusCard` pattern. Avoids nil-dereference risks in theme-update routines or legacy tests while completely removing them from layout and rendering.

2. **OptiScaler compact `Build` bar (`FOsBuildCard`)**
   - Create a dedicated compact `TPanel` (`FOsBuildCard`, height ~44px single-row or ~64px when `FOsCustomInfoLbl` is shown for `Custom Build`) positioned directly below `FOsUpscalerCard` (`Method`) and visible **only** when `optiscalerRadioButton.Checked`.
   - Reparent `optversionComboBox`, `updateBitBtn`, `checkupdBitBtn`, `unmanagedIniCheckBox` / `FUnmanagedIniToggle`, `FOsCustomInfoLbl`, `updateProgressBar`, and `updatestatusLabel` into `FOsBuildCard`.
   - Rationale: Keeps the `Options` card clean and symmetrical (4 equal columns) while making the build selector and update action immediately accessible when switching between `Stable`, `Nightly`, and `Custom Build`.

3. **DLSS-NR `Model DLL` row & HelixSR `View License` button**
   - Reparent `FDlssNrModelDllBrowseBtn` (plus a compact status dot and path/readiness label) to the top of the DLSS-NR options card, visible only when `dlssnrRadioButton.Checked`.
   - Reparent `FOsHelixLicenseBtn` to the top-right header area of the HelixSR options card, visible only when `helixsrRadioButton.Checked`.

4. **Frame Interpolation inline DLL row**
   - Reparent `FLsDllPathEdit`, `FLsBrowseDllBtn`, `FLsDllStatusLabel`, and `FLsLsfgAssistantBtn` into `FLsFrameGenCard` (top row inside the card, visible when `FInterpolationMethod in [imLsfg, imMako]`, with `FLsLsfgAssistantBtn` shown only for `imLsfg`).
   - Reparent `FLsMakoNoteLabel` into `FLsFrameGenCard` directly below the DLL row when `FInterpolationMethod = imMako`.
   - When `FInterpolationMethod = imAfmf`, hide all Lossless DLL / Assistant / MAKO note controls and give 100% of reclaimed vertical height to the AFMF cards.

5. **ReShade / Post-Processing (`reshade_tab.pas`)**
   - Set `FStatusCard.Visible := False` in all modes (`rmNone`, `rmReshade`, `rmVkBasalt`, `rmVkPost`) and remove `STATUS_H` from `ReflowReShadeTab` vertical reservations so `Shaders`, `vkBasalt`, and `vkPost` cards expand to fill the scrollbox.

## Risks / Trade-offs

- **Existing GUI tests asserting `StatusCard.Visible` or `StatNameLabel` bounds** → Update those tests in `tests/gui/gui_test_cases.pas` to assert `StatusCard.Visible = False` and verify the new contextual placements (`FOsBuildCard`, `FDlssNrModelDllBrowseBtn`, `FOsHelixLicenseBtn`, `FLsDllPathEdit`, `FLsLsfgAssistantBtn`).
- **Update progress bar width inside compact `Build` bar** → When an OptiScaler update is actively running (`updateProgressBar.Visible = True`), temporarily expand `FOsBuildCard` height or swap `FOsCustomInfoLbl`'s row so progress text is never clipped.
- **Floating bottom-right dock overlap on short viewports** → Add modest bottom padding (`BOTTOM_M`) in scrollbox height calculation so scrolled bottom controls remain reachable above the dock.
