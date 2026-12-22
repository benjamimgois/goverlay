# Proposal

## Why

On the Designer canvas a metric chip renders only its mock telemetry value (`GPU.POWER` → `185 W`), so while assembling a HUD the user cannot tell which chip is where — several chips can even show identical values, and chips with a `FormatStr` collapse to generic text like `GPU 68%`. The chip identity exists (catalog title via `DisplayLabel`, footer breadcrumb) but not where the user's eyes are: on the canvas.

User-approved direction (exploration): editor canvas shows chip **labels by default** with a **Labels/Values toggle**; hovering a chip shows a floating tag combining name and example value. Preview/export rendering keeps mock values.

## What Changes

- **Canvas text modes**: new editor text mode for metric chips — `Labels` (default: catalog title via existing `DisplayLabel`) or `Values` (current `MockTextForChip` behavior). Non-metric kinds (text/icon/graph/progress/divider/spacer/exec) render as today in both modes.
- **Mode toggle**: `Labels|Values` segmented pill in the status footer next to the zoom indicator, persisted across restarts (new config field, default Labels).
- **Hover chip tag**: while the mouse hovers a chip without dragging, a floating tag above the chip shows `Name · example value` (emphasis follows the inactive representation); hidden when name and value are identical (pure text/exec chips) and suppressed during drags.
- **Measurement follows the displayed text in the editor** (label widths differ from mock-value widths), while **anchored-window recalculation always uses mock-value measurement** so toggling modes never moves document windows.
- **Preview PNG unchanged**: preset preview rendering (`RenderPreviewPng`) always uses mock values, exactly as today.

Non-goals: no model/format-string changes, no per-chip mode (mode is global to the editor canvas), no real telemetry in the editor (mock values remain illustrative), no changes to the shipped HUD YAML/runtime rendering.

## Capabilities

### New Capabilities
<!-- none -->

### Modified Capabilities
- `mangohud-next-config-and-ui`: Designer canvas gains a persisted Labels/Values text mode (Labels default) for metric chips and a hover tag showing chip name plus example value; preview rendering and anchor recalculation keep mock-value semantics.

## Impact

- Code: `mangohud_next_designer_canvas.pas` (text-mode enum/property + change event, text-source selection in render and measure functions, hover hit state + tag painting), `mangohud_next_ui.pas` (footer segmented toggle, mode sync/persistence wiring), `mangohud_next_config.pas` (one persisted field + INI read/write/assign/defaults). `DisplayLabel` and `MockTextForChip` already exist; document model and YAML compiler untouched.
- Compatibility: additive canvas API (`CanvasTextMode` property, setter, change event); existing GUI-test-used members (`ZoomFit`, `HandleKeyDown`, selection APIs) unchanged. Default mode changes only editor display text, never saved layout data.
- Tests: GUI tests gain asserts for default mode, toggle switching, and hover-tag state resolution; existing zoom/keyboard asserts must keep passing.
