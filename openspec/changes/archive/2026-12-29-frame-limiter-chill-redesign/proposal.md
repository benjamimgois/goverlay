# Proposal

## Why

Today, active FPS capping (MangoHud `fps_limit`) and idle FPS throttling (vkNemu) live in separate tabs, and the **Frame Limiter** sub-tab only shows text preset buttons. Unifying both limits into a Radeon Chill-inspired UI with 4 visual profile cards (`Gaming`, `eSports`, `Mobile`, `Custom`) auto-tuned to the primary monitor's refresh rate and coupled **Min FPS** / **Max FPS** sliders makes frame limiting immediate and intuitive.

## What Changes

- **4 Radeon Chill-Style Profile Cards**: Replace the 5 text preset buttons in **Frame Limiter** (`FVkNemuPresetBtns[0..4]`) with 4 icon-and-label cards in a responsive row:
  - **Gaming**: `Min = max(30, round(R / 2))`, `Max = R`, Timeout `5s`, Delay `0ms`, Wake `all`, Unfocused `True`.
  - **eSports**: `Min = max(30, R - 3)`, `Max = max(30, R - 3)`, Timeout `15s`, Delay `0ms`, Wake `all`, Unfocused `True`.
  - **Mobile**: `Min = 20`, `Max = 40`, Timeout `3s`, Delay `0ms`, Wake `all`, Unfocused `True`.
  - **Custom**: preserves user values and is auto-selected whenever sliders or vkNemu parameters deviate from the presets.
  - `R` is the primary display's refresh rate (detected via Qt6 `QScreen_refreshRate` with `60 Hz` fallback).
- **Unified Min FPS (vkNemu) & Max FPS (MangoHud) Sliders**: Add an **FPS Limits** card directly below the profile cards with range sliders and direct numeric `TSpinEdit` inputs:
  - **Min FPS** (`10..300`) synchronized with `VKNEMU_IDLE_FPS`.
  - **Max FPS** (`0..300`, `0 = Unlimited`) synchronized with the active MangoHud engine (`fps_limit` in MangoHud Classic and `FpsLimit` in MangoHud Next).
  - Coupled clamping when `Max FPS > 0`: raising `Min` above `Max` raises `Max`, and lowering `Max` below `Min` lowers `Min`.
- **Discrete MangoHud Disabled Warning**: When `GOVERLAY_MANGOHUD=0` and `Max FPS > 0`, display a subtle warning line below the Max FPS slider advising the user to enable MangoHud in the Profile Hub.
- **vkNemu Parameters & Live Flow Diagram**: Keep Timeout, Wake on input, Resume delay, Limit unfocused, and the Flow Diagram directly below the sliders, updating the Active Gameplay node to reflect `Max FPS` in real time.

## Capabilities

### New Capabilities

_(None — all requirements extend existing capabilities.)_

### Modified Capabilities

- `vknemu-idle-limiter`: Add requirements for the 4 monitor-tuned profile cards and unified Min/Max FPS sliders with MangoHud sync + discrete warning, and update the Frame Limiter UI integration requirement.
- `vknemu-flow-diagram-ui`: Extend real-time flow diagram reflection to include the configured MangoHud `Max FPS` in the Active Gameplay node.

## Impact

- **Affected units**: `overlayunit.pas` (Frame Limiter sub-tab layout, profile cards, Min/Max sliders & spin edits, refresh-rate helper, MangoHud Classic/Next sync, warning label, Flow Diagram update), `mangohud_next_ui.pas` / `mangohud_next_config.pas` (helper read/write for `FpsLimit` if not already exposed).
- **No config format changes**: reuses existing `bgmod.conf` (`VKNEMU_*`), MangoHud Classic `MangoHud.conf` (`fps_limit`), and MangoHud Next YAML (`fps_limit`).
