# Design

## Context

See `proposal.md` for motivation and scope. Existing code:
- `overlayunit.pas` hosts `frameLimiterTabSheet`, `FFrameLimiterHeaderCard`, `FVkNemuPresetBtns[0..4]`, `FFrameLimiterParamsCard`, `FVkNemuIdleFpsSpin`, `FVkNemuTimeoutSpin`, `FVkNemuInputCombo`, `FVkNemuDelaySpin`, `FVkNemuUnfocusedToggle`, `FVkNemuFlowCard`, and `UpdateVkNemuFlowDiagram`.
- MangoHud Classic stores `fps_limit` via `FFpsLimitEdit` (`TEdit`, comma-separated string where the first entry is the primary cap) and saves to `MangoHud.conf` (`overlay_config.pas:4805`).
- MangoHud Next stores `FpsLimit: Double` in `mangohud_next_config.pas:54` and saves to YAML (`fps_limit`).

## Goals / Non-Goals

**Goals:**
- Provide a clean Radeon Chill-inspired experience inside **Upscalers → Frame Limiter** using the existing Qt6/LCL widget stack and theme colors.
- Keep **Min FPS** and **Max FPS** sliders and spin edits synchronized bidirectionally with vkNemu and the active MangoHud engine (Classic or Next).
- Automatically adapt **Gaming** and **eSports** presets to the primary monitor's refresh rate.

**Non-Goals:**
- Modifying vkNemu's runtime Vulkan layer or environment variable format (`VKNEMU_*`).
- Automatically enabling `GOVERLAY_MANGOHUD=1` when the user drags Max FPS (confirmed decision: show a discrete warning instead).
- Replacing MangoHud's own multi-value `fps_limit` field in the Performance/Next tabs.

## Decisions

### 1. Monitor Refresh Rate Detection (`overlayunit.pas`)
- Add `function GetPrimaryMonitorRefreshHz: Integer;`:
  - Under `{$IFDEF LCLqt6}`, query `QGuiApplication_primaryScreen` and `QScreen_refreshRate(Screen)`. Round to integer.
  - Validate result is in `30..360`; otherwise fall back to `60`.
  - Cache for the session (or refresh when the tab opens) so opening Frame Limiter is instantaneous.

### 2. 4 Profile Cards Replacing `FVkNemuPresetBtns[0..4]` (`overlayunit.pas`)
- Replace the 5 text buttons with 4 styled `TPanel` cards (`FChillProfileCards[0..3]`) laid out evenly in one row above the FPS Limits card:
  - Icon (`TLabel` with Nerd Font glyph or vector `TImage` matching existing sidebar/hub icons), bold title (`Gaming`, `eSports`, `Mobile`, `Custom`), and dynamic range subtitle (`72–144 FPS`, `141–141 FPS`, `20–40 FPS`, `Manual values`).
  - Active card uses Goverlay's highlight accent border/tint (theme-aware light/dark).
- `DetectChillProfile` checks exact match on `(MinFps, MaxFps, Timeout)` and falls back to `Custom` when deviated.

### 3. Unified FPS Limits Card with Coupled Sliders (`overlayunit.pas`)
- Create `FFrameLimiterLimitsCard` between the header/profile cards and `FFrameLimiterParamsCard`.
- Row 1 (**Min FPS — vkNemu idle**): `TTrackBar` (`10..300`) + `TSpinEdit` (`10..300`) kept strictly synced with `FVkNemuIdleFpsSpin` (single source of truth; hiding or repurposing the duplicate spin inside `FFrameLimiterParamsCard`).
- Row 2 (**Max FPS — MangoHud cap**): `TTrackBar` (`0..300`, `0 = Unlimited`) + `TSpinEdit` (`0..300`) + subtle unit label (`fps` / `Unlimited`).
  - Guard against feedback loops with `FUpdatingChillLimits: Boolean`.
  - Coupled clamping when `MaxFps > 0`: changing `Min` above `Max` bumps `Max := Min`; changing `Max` below `Min` drops `Min := Max`.
  - Reading/writing MangoHud Classic: parse the first integer token from `FFpsLimitEdit.Text` (preserving empty/`0` as `0`); on write, replace only the first token (or write `0` if Unlimited) and trigger `StartAutoSaveTimer`.
  - Reading/writing MangoHud Next: read/write `FMangoHudNextUi`'s `FpsLimit` config field (add small getter/setter helper on `TMangoHudNextUiHelper` if not already public) and trigger save/sync.
- Warning label (`FChillMangoWarnLbl`) placed directly below the Max FPS row, visible iff `(not FNavToolEnabled[0]) and (MaxFps > 0)`.

### 4. Parameters & Flow Diagram (`overlayunit.pas`)
- Keep `FFrameLimiterParamsCard` (Timeout, Wake on input, Resume delay, Limit unfocused) and `FVkNemuFlowCard` directly below `FFrameLimiterLimitsCard`, reflowing vertically in `ReflowFrameLimiterTab`.
- Update `UpdateVkNemuFlowDiagram` so the Active Gameplay node shows `≤ <Max> FPS` when `MaxFps > 0` or `Unlimited` when `MaxFps = 0`.

## Risks / Trade-offs

- **Risk**: `QScreen_refreshRate` may return `0` or bogus value on headless/X11/Wayland VMs -> **Mitigation**: clamp/validate `30..360 Hz`, falling back cleanly to `60 Hz`.
- **Risk**: Feedback loop between `TTrackBar.OnChange` and `TSpinEdit.OnChange` -> **Mitigation**: guard both handlers with `FUpdatingChillLimits: Boolean`.
- **Risk**: MangoHud Classic `fps_limit` can contain comma-separated lists (e.g., `60,30,0`) -> **Mitigation**: parse and replace only the first numeric entry when edited from Frame Limiter.
