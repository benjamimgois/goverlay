# Proposal

## Why

The `Method` selectors in **Frame Interpolation**, **OptiScaler**, and **ReShade / Post-Processing** still use legacy `TRadioButton` controls paired with loose PNG logos and a pseudo `"None"` option. In dark mode the active selection relies on a small radio dot and 35% dimming, `"None"` relies on a white-text PNG with poor contrast on light themes, and OptiScaler's 5-slot row feels cramped. Meanwhile, the sidebar no longer houses global category toggles, leaving users without a clear per-tab ON/OFF switch matching the visual polish of the **Frame Limiter** profile cards.

## What Changes

- Replace the legacy `TRadioButton` + loose logo `Method` selectors in **Frame Interpolation**, **OptiScaler**, and **ReShade / Post-Processing** with **Frame Limiter-style selectable cards** (rounded `TPanel`, `82px` height, `10px` gap, 2px accent border + tinted fill when active, 1px subtle border when inactive, Dark and Light theme support).
- Extract a shared selectable-card paint helper and an optical logo-sizing helper (equal visual area `sqrt(content_w * content_h) ≈ 72px`, zero distortion) into `themeunit.pas`, reused across all four tabs.
- Increase inactive PNG logo brightness dimming from **35% to 50%** (preserving alpha transparency), keeping active logos at 100%.
- **Remove the `"None"` method card** from Frame Interpolation, OptiScaler, and ReShade / Post-Processing:
  - Frame Interpolation: 3 cards (`LSFG-VK`, `MAKO`, `AFMF`).
  - OptiScaler: 4 cards (`OptiScaler`, `DLSS Enabler`, `HelixSR`, `DLSS-NR`).
  - ReShade / Post-Processing: 3 cards (`ReShade`, `vkBasalt`, `vkPost`).
- **Add an explicit ON/OFF `TToggleSwitch` in the header** of the `Method` card (Frame Interpolation, OptiScaler, ReShade / Post-Processing) and the `Profiles` card (**Frame Limiter**):
  - Toggling **OFF** persists the existing disabled / none state (`GOVERLAY_LOSSLESS=0`, `INTERPOLATION_METHOD=none`, `UPSCALER_TYPE=none`, `GOVERLAY_RESHADE=0`/`GOVERLAY_VKBASALT=0`/`GOVERLAY_VKPOST=0`, Frame Limiter disabled), keeps all cards visible in an inactive/dimmed state, hides downstream config panels (and the ReShade notice strip), and remembers the last selected option.
  - Toggling **ON** restores the last selected option (or default: `LSFG-VK`, `OptiScaler`, `ReShade`, `Custom`).
  - Clicking any card directly while the toggle is **OFF** automatically turns the toggle **ON** and selects that card in a single click.
- **Remove subtitles from all Method cards**; move the former ReShade platform subtitles (`Proton`, `Native / Proton`) into card hover tooltips (`Hint`), and keep the contextual ReShade notice banner (`FPlatformNoticePanel`) visible below the Method card only when Post-Processing is ON and `ReShade` is selected.

## Capabilities

### New Capabilities
<!-- None; all changes modify existing UI/selector specifications. -->

### Modified Capabilities
- `optiscaler-method-selector`: Update `Upscaler Method Selection and Visual Highlighting` to 4 selectable cards (no `None`), header `TToggleSwitch`, 50% inactive dimming, optical logo sizing, last-method restore, and 1-click activation from OFF.
- `reshade-post-processing`: Update `ReShade Post Processing Tab Layout` and `Method Platform Compatibility Indicators and Contextual Notice` to 3 selectable cards (no `None`), header `TToggleSwitch`, no card subtitles, platform text in tooltips, ReShade notice shown only when ON and `ReShade` is selected, 50% dimming, optical logo sizing, and 1-click activation from OFF.
- `lossless-scaling-config`: Update `Multi-Engine Interpolation Method Selection` to 3 selectable cards (no `None`), header `TToggleSwitch`, 50% dimming, optical logo sizing, last-method restore, and 1-click activation from OFF.
- `vknemu-ui`: Update `Explicit ON/OFF Pill Toggle for vkNemu` (or add a requirement for the Frame Limiter `Profiles` header `TToggleSwitch` governing the 4 preset cards with visible/dimmed OFF state and 1-click activation).

## Impact

- **UI / Logic files**: `themeunit.pas`, `overlayunit.pas`, `mangohud_ui.pas`, `optiscaler_tab.pas`, `lossless_scaling_tab.pas`, `reshade_tab.pas`.
- **Tests**: `tests/gui/gui_test_cases.pas` (verify existing `TRadioButton` compatibility layer or migrated assertions, plus add assertions for card selection, header toggles, 1-click activation, and 50% dimming).
- **Non-goals**: No breaking changes to `bgmod.conf`, `goverlay.conf`, per-game profile schemas, or `bgmod` launch scripts; no new external dependencies; no changes to the sidebar navigation rail.
