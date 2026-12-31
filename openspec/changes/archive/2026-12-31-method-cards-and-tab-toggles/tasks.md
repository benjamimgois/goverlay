# Tasks

## 1. Shared Selectable Card & Logo Helpers

- [x] 1.1 Extract `PaintSelectableCard` from `Tgoverlayform.ChillProfileCardPaint` (`overlayunit.pas`) into `themeunit.pas` supporting Dark and Light theme colors, `CORNER_R = 10`, `2px` active / `1px` inactive border, and Qt6 antialiasing; verify `ChillProfileCardPaint` delegates to it with identical rendering.
- [x] 1.2 Add a shared optical logo-sizing helper (`CalcOpticalLogoSize`, target `sqrt(content_w * content_h) ≈ 72px`, clamped to `maxH = 52px` and available inner width with preserved aspect ratio) and 50% RGB dimming helper (`0.50` brightness multiplier, preserved alpha) in `themeunit.pas`; verify compilation with `lazbuild`.

## 2. Frame Interpolation Tab (`lossless_scaling_tab.pas`)

- [x] 2.1 Replace the visible `TRadioButton` + loose image layout in `FLsMethodCard` with 3 equal-width selectable `TPanel` cards (`LSFG-VK`, `MAKO`, `AFMF`, `82px` height, `10px` gap, no `None` card, no subtitles) using `PaintSelectableCard`, optical logo sizing (`41px`/`46px`/`46px` at default width), and 50% dimming; keep hidden synced `TRadioButton`s (`Visible := False`) for compatibility.
- [x] 2.2 Add a right-aligned `TToggleSwitch` in the `Method` card header wired to `FEnabled`/`FLastSelected` (default `LSFG-VK`): toggling OFF persists `GOVERLAY_LOSSLESS=0` and `INTERPOLATION_METHOD=none`, keeps cards visible/dimmed, and hides/disables downstream cards; toggling ON restores `FLastSelected`; clicking any card while OFF activates it in 1 click (respecting OptiScaler conflict guards).
- [x] 2.3 Verify Frame Interpolation card switching, header toggle OFF/ON persistence, 1-click activation, Dark/Light theme repaint, and gamepad focus navigation in GUI tests.

## 3. OptiScaler Tab (`optiscaler_tab.pas`)

- [x] 3.1 Replace the visible `TRadioButton` + loose image layout in `FOsUpscalerCard` with 4 equal-width selectable `TPanel` cards (`OptiScaler`, `DLSS Enabler`, `HelixSR`, `DLSS-NR`, `82px` height, `10px` gap, no `None` card, no subtitles) using `PaintSelectableCard`, optical logo sizing (`47px`/`49px`/`35px`/`31px` at default width), and 50% dimming; keep hidden synced `TRadioButton`s (`Visible := False`) for compatibility.
- [x] 3.2 Add a right-aligned `TToggleSwitch` in the `Method` card header wired to `FEnabled`/`FLastSelected` (default `OptiScaler`): toggling OFF persists the `none` upscaler state, keeps cards visible/dimmed, and hides/disables downstream panels; toggling ON restores `FLastSelected`; clicking any card while OFF activates it in 1 click (respecting Frame Interpolation conflict guards).
- [x] 3.3 Verify OptiScaler card selection, header toggle OFF/ON persistence, 1-click activation, and `TestOptiMethodRadioAutoSave` / related GUI tests pass.

## 4. ReShade / Post-Processing Tab (`reshade_tab.pas`)

- [x] 4.1 Replace the visible `TRadioButton` + loose image layout in `FMethodCard` with 3 equal-width selectable `TPanel` cards (`ReShade`, `vkBasalt`, `vkPost`, `82px` height, `10px` gap, no `None` card, no subtitles) using `PaintSelectableCard`, optical logo sizing (`35px`/`27px`/`44px` at default width), and 50% dimming; move former platform subtitles (`Proton`, `Native / Proton`) into card `Hint` tooltips; keep hidden synced `TRadioButton`s (`Visible := False`) for compatibility.
- [x] 4.2 Add a right-aligned `TToggleSwitch` in the `Method` card header wired to `FEnabled`/`FLastSelected` (default `ReShade`): toggling OFF sets `GOVERLAY_RESHADE=0`, `GOVERLAY_VKBASALT=0`, `GOVERLAY_VKPOST=0`, keeps cards visible/dimmed, and hides effect panels and `FPlatformNoticePanel`; toggling ON restores `FLastSelected`; clicking any card while OFF activates it in 1 click.
- [x] 4.3 Gate `FPlatformNoticePanel` visibility strictly to `Toggle ON` and `ReShade` selected (preserving native-Linux detection message adaptation), and verify ReShade GUI tests pass.

## 5. Frame Limiter Tab (`overlayunit.pas` & `mangohud_ui.pas`)

- [x] 5.1 Add a right-aligned `TToggleSwitch` in the `Profiles` card header (`FFrameLimiterHeaderCard`) on the same row as the `Profiles` title, wired to `FEnabled`/`FLastSelected` (default `Custom`): toggling OFF disables the active Frame Limiter state and keeps all 4 preset cards (`Gaming`, `eSports`, `Mobile`, `Custom`) visible without active border/fill and dimmed icon/text; toggling ON restores `FLastSelected`; clicking any preset card while OFF turns the toggle ON and activates that preset in 1 click.
- [x] 5.2 Verify `ReflowFrameLimiterTab` and `ApplyFrameLimiterTheme` align the header toggle cleanly in Dark and Light themes without overlapping the `Profiles` title.

## 6. Integration Verification

- [x] 6.1 Build GOverlay cleanly with `lazbuild` (zero new warnings/errors) and verify all unit/logic and GUI test suites pass (`tests/logic` and `tests/gui`), including tests covering the 4 new header toggles, 1-click activation from OFF, and Dark/Light theme repainting.
- [x] 6.2 Visually inspect all 4 tabs in both Dark and Light themes (plus narrow window width) to confirm balanced PNG logo sizing with zero distortion, 50% inactive dimming, ReShade notice banner gating, and clean card/toggle alignment.

## Workflow follow-up

- Archive `method-cards-and-tab-toggles` after implementation and review pass.
