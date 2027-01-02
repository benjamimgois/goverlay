# Design

## Context

See `proposal.md`. Steam Input exposes a virtual mouse with `REL_WHEEL` and `REL_WHEEL_HI_RES`; under gamescope/Xwayland smooth scroll can arrive in Qt6 with `QWheelEvent.pixelDelta` populated while `angleDelta` is zero or too small for LCL. LCL's Qt6 `SlotMouseWheel` maps only `angleDelta` into `WheelDelta`, so scrollboxes do not move. Existing custom handlers further truncate small deltas with `WheelDelta div 4`. The hint bar is currently `Align := alBottom`, height 28, full width, opaque.

On Steam Deck Game Mode, Steam Input's default gamepad template (`controller_neptune_gamepad_fps.vdf`) maps the left touchpad to a D-pad, not to the mouse wheel, so touchpad swipes in a non-Steam game produce no `QEventWheel` at all. A Right Stick scroll mode independent of Steam Input's touchpad mapping works consistently across all joysticks and handhelds and removes the need for a virtual cursor/mouse-click mode.

## Goals / Non-Goals

**Goals:**
- Scroll every scrollable Goverlay surface with Steam Deck touchpad smooth/high-resolution wheel input when a wheel event is delivered.
- Replace right-stick virtual mouse with smooth Right Stick scrolling that works on every gamepad/handheld regardless of Steam Input touchpad mapping.
- Keep standard mouse wheel behavior and avoid double scrolling.
- Make hint bar a compact click-through floating icon pill that reserves no layout and avoids the action dock.
- Keep changes testable with deterministic helpers and Deck manual validation.

**Non-Goals:**
- Touchpad gesture support beyond wheel scrolling (pinch/zoom, swipes).
- Virtual cursor or mouse-click emulation from the Right Stick.
- Redesigning the floating action dock or sidebar.

## Decisions

1. **Persistent Qt application wheel hook**: Install a `QEventWheel` hook on `QCoreApplication` similar to existing capture event hook. Read `pixelDelta` and `angleDelta`; normalize to a vertical pixel delta and support horizontal when present. Accumulate fractional/non-notch deltas per target with a minimum one-pixel step after threshold; ignore zero deltas.
2. **Scroll target resolution**: Resolve the LCL control under the global pointer. If it is a registered custom-painted scroller (Tweaks/Args, ReShade/Pipeline, Mural/Designer, vkPost), update its scroll position via a shared normalized-delta helper. Otherwise walk ancestors to the nearest `TScrollBox` and adjust its vertical scrollbar position. Consume the event only when a target handled it; otherwise allow normal pass-through.
3. **Shared custom-handler normalization**: Custom `OnMouseWheel` handlers call the same normalization/accumulation helper (rather than integer `div 4`), preserving ordinary mouse-wheel behavior while fixing tiny touchpad deltas. Avoid double-handling by having the global hook skip when LCL already handled or by centralizing all scroll targets through the hook.
4. **Floating hint pill**: Change `TGamepadHintBar` to a non-aligned panel/rounded pill sized to its label text, positioned bottom-center with margins, repositioned on text/resize/page changes, and clamped left of the floating dock when they would overlap. Set Qt `WA_TransparentForMouseEvents` on panel/label (and child controls) so wheel/clicks pass to underlying content. Keep hidden until gamepad input; keep visible/hidden semantics unchanged.
5. **Tests**: Unit-test delta normalization/accumulation pure logic (angle-only, pixel-only, small fractional deltas, sign/min-step); GUI-test hint pill bounds (within form, not reserving client layout height, click-through, non-overlap with dock) and custom scroll handlers accepting small deltas.
6. **Right Stick scroll replaces virtual mouse**: `HandleRightStick` computes a normalized radial magnitude after the deadzone, applies progressive speed (`1..16 px` per poll tick at 16 ms), accumulates fractional pixels, and routes the dominant axis delta through `ScrollRouter.RouteWheelToControl` on the focused control/virtual target anchor. If focus is not inside a scroller, it falls back to `ScrollRouter.FindPrimaryScrollable` (largest visible scrollable surface on the active form/tab). Spatial focus, focus ring, and the hint bar remain active; `[RS] Scroll` replaces `[RS] Mouse` and the virtual mouse/click actions and class are removed.
7. **Hint pill button glyphs**: The pill parses `[Token] Label` segments and paints controller glyphs directly (colored A/B/X/Y discs, D-pad cross, LB/RB/LT/RT badges, RS/R3, Start menu icon, Left/Right arrows) plus labels, keeping the same click-through, non-layout, dock-avoiding pill geometry.

## Risks / Trade-offs

- **Double scrolling** if both global hook and LCL/custom handlers act on same event → consume handled events in hook and route custom targets through the single normalized path; test wheel step magnitude.
- **Wheel over controls with native wheel semantics** (combo/spin/slider) → keep existing behavior for standard controls unless they are inside a scrollable content area where smooth scroll would otherwise be lost; validate on desktop + Deck.
- **Floating pill still overlaps content transiently** → compact size, bottom margin, dock avoidance, click-through; no layout reservation.
- **Qt hook compatibility across Qt6 versions** → use bindings already available in bundled Qt6Pas (`QWheelEvent_pixelDelta`, `QWheelEvent_angleDelta`, `QApplication_widgetAt`/widget mapping), guard with `{$IFDEF LCLqt6}` and keep desktop fallback behavior.
