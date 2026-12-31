# Design

## Context

See `proposal.md` for motivation and scope. Currently:
- `overlayunit.pas` (`ChillProfileCardPaint`) paints the Frame Limiter rounded preset cards (`Gaming`, `eSports`, `Mobile`, `Custom`) directly with hardcoded Dark/Light RGB values.
- `lossless_scaling_tab.pas`, `optiscaler_tab.pas`, and `reshade_tab.pas` each build a `Method` card containing `TRadioButton`s, clickable `TImage`s, a `"None"` option using `upscaler_none.png`, and duplicated dimming logic (~35% RGB brightness).
- `gamepad_nav.pas` already recognizes any clickable `TPanel` with `OnClick` assigned and `Cursor = crHandPoint` as a focusable/activatable control.
- `tests/gui/gui_test_cases.pas` contains ~89 references to the legacy `TRadioButton` properties (`optiscalerRadioButton`, `dlssenablerRadioButton`, `ReshadeRadio`, `VkBasaltRadio`, `VkPostRadio`, `NoneRadio`, etc.).

## Goals / Non-Goals

**Goals:**
- Unify selectable card rendering, theming (Dark & Light), optical PNG sizing, and 50% dimming in shared helpers inside `themeunit.pas`.
- Eliminate `"None"` cards and introduce explicit header `TToggleSwitch` controls with consistent OFF/ON + 1-click activation semantics across all 4 tabs.
- Preserve full backwards compatibility with existing `bgmod.conf` / `goverlay.conf` keys, per-game profiles, `game_hub`, and PasCube preview gating.

**Non-Goals:**
- Altering configuration file schemas or `bgmod` runtime scripts.
- Redesigning downstream tool configuration cards beyond hiding/disabling them when the header toggle is OFF.
- Changing sidebar navigation structure.

## Decisions

1. **Shared card painter in `themeunit.pas` (`PaintSelectableCard`)**
   - Extract the drawing routine from `Tgoverlayform.ChillProfileCardPaint` (`overlayunit.pas:11010`) into `themeunit.pas`:
     - Dark: outer bg `RGB(26,30,46)`, inactive fill `RGB(32,38,56)` / border `1px RGB(52,62,86)`, active fill `RGB(24,52,74)` / border `2px RGB(48,190,240)`.
     - Light: outer bg `RGB(255,255,255)`, inactive fill `RGB(248,250,252)` / border `1px RGB(208,214,224)`, active fill `RGB(224,242,254)` / border `2px RGB(14,165,233)`.
     - `CORNER_R = 10`, Qt6 antialiasing preserved.
   - Rationale: Eliminates duplication across 4 tabs and guarantees visual consistency on theme switches.

2. **Optical logo sizing helper & 50% dimming**
   - Add a helper computing display height per PNG from its non-transparent bounding box (`sqrt(content_w * content_h) ≈ 72px`, clamped to `maxH = 52px` and available card inner width so narrow viewports never distort aspect ratio).
   - Reference balanced heights at default card width (validated in mockup):
     - Frame Interpolation: `LSFG-VK` `41px`, `MAKO` `46px`, `AFMF` `46px`.
     - OptiScaler: `OptiScaler` `47px`, `DLSS Enabler` `49px`, `HelixSR` `35px`, `DLSS-NR` `31px`.
     - Post-Processing: `ReShade` `35px`, `vkBasalt` `27px`, `vkPost` `44px`.
   - Dimming: Update the shared/per-tab dimmed bitmap generator from `0.35` to `0.50` RGB multiplier with preserved alpha channel.
   - Rationale: Solves `vkPost` appearing smaller than `ReShade`/`vkBasalt` without altering original PNG assets, and improves dark-logo readability (e.g., `AFMF`).

3. **Per-tab header `TToggleSwitch` state machine**
   - Each card header (`Method` on Frame Interpolation / OptiScaler / ReShade; `Profiles` on Frame Limiter) places a right-aligned `TToggleSwitch` on the same row as the title label.
   - State fields per tab: `FEnabled` (driven by toggle) and `FLastSelected` (enum/index of the most recent active option, defaulting to `LSFG-VK`, `OptiScaler`, `ReShade`, and `Custom`).
   - Transitions:
     - `Toggle -> OFF`: save `FLastSelected := Current`, persist existing disabled/`none` config keys, repaint all cards inactive + 50% dimmed, hide/disable downstream panels (and ReShade `FPlatformNoticePanel`).
     - `Toggle -> ON`: restore `FLastSelected` and persist it.
     - `Card Click` while `OFF`: set `Toggle := ON` and activate clicked card in a single handler invocation (1-click activation), persisting config once.
   - Guard re-entrancy with existing loading flags (`FLoading` / `FLoadingConfig`) so programmatic syncs never trigger duplicate saves or conflict dialogs.

4. **ReShade subtitles removed, tooltips enriched, notice banner preserved**
   - Hide/remove `FNoneSubLbl`, `FReshadeSubLbl`, `FVkBasaltSubLbl`, `FVkPostSubLbl`.
   - Prefix each card's `Hint` with its platform label (`Proton — ...`, `Native / Proton — ...`).
   - Show `FPlatformNoticePanel` only when `Toggle ON` and `ReShade` is selected (adapting message for native Linux games as specified).

5. **Hidden synchronized `TRadioButton` compatibility layer**
   - Keep existing `TRadioButton` fields (`Visible := False`) synchronized with card + toggle state during this change.
   - Rationale: Minimizes regression risk across ~89 references in `tests/gui/gui_test_cases.pas` and existing internal callers (e.g., conflict guards between Frame Interpolation and OptiScaler). Follow-up cleanup can remove hidden radios once callers/tests migrate to card properties.

6. **Gamepad navigation**
   - Because each selectable card is a `TPanel` with `OnClick` and `Cursor = crHandPoint`, `gamepad_nav.pas` automatically focuses the entire card and triggers `OnClick` on confirm. Ensure child `TImage`s inside the card forward `OnClick` to the same card click handler.

## Risks / Trade-offs

- **Conflict guard dialogs (OptiScaler vs Frame Interpolation)** → Triggering 1-click activation while toggled OFF must still respect existing mutual-exclusion conflict guards before flipping `Toggle := ON` and committing config; if the user cancels the dialog, leave the toggle OFF and cards inactive.
- **Hidden `TRadioButton`s receiving accidental gamepad focus** → Ensure `gamepad_nav.pas` skips invisible controls (already standard; verify in tests).
- **Narrow window width** → Clamp logo rendered width to `CardW - 16` proportionally so logos never clip or distort inside `82px`-tall cards.
