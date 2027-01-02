# Proposal

## Why

On Steam Deck Game Mode, left-touchpad scrolling does not reach Goverlay as a wheel event: the default Steam Input gamepad template maps the left touchpad to a D-pad, and wherever high-resolution/smooth wheel events do reach Qt6/LCL they were not handled by the old wheel path. The Right Stick was used for a virtual-mouse mode instead of scrolling, which is fragile across controllers and Steam Input layouts. The gamepad hint bar is also a full-width opaque `alBottom` strip that covers lower UI controls. These issues make gamepad/touchpad navigation feel incomplete.

## What Changes

- Add a persistent Qt application wheel-event filter/handler that consumes both `angleDelta` and `pixelDelta`, normalizes high-resolution smooth-scroll deltas with accumulation, and scrolls the nearest scrollable target under the cursor (standard `TScrollBox` or custom-painted list).
- Route existing custom-painted wheel handlers through the same normalized scroll delta logic so small/fractional touchpad deltas do not truncate to zero.
- Preserve existing standard mouse-wheel behavior and pass events through when no scroll target exists.
- Replace the Right Stick virtual-mouse fallback with Right Stick scrolling: deflecting the Right Stick scrolls the focused scrollable surface (or the active tab's primary scrollable surface when focus is elsewhere), with a deadzone, progressive speed, fractional accumulation, and the same scroll router used by wheel/touchpad input. Spatial focus navigation remains active and no virtual cursor or mouse clicks are used.
- Redesign the gamepad hint bar into a compact floating pill anchored to the bottom-center with margins, avoiding the action dock, not reserving layout space, marked click-through so it never blocks pointer or wheel events, and using controller button glyphs/icons similar to the Steam Deck overlay (`A/B/X/Y`, D-pad, `LB/RB`, `LT/RT`, sticks, Start).
- Add regression tests for wheel normalization/scroll target routing and hint-pill geometry/click-through behavior, then validate on Steam Deck Game Mode.

## Capabilities

### New Capabilities
- `high-resolution-scroll-input`: Handles high-resolution/smooth wheel input from touchpads across all Goverlay scrollable surfaces.

### Modified Capabilities
- `gamepad-ui-navigation`: The contextual button-hint bar becomes a floating, non-layout, click-through icon pill that avoids obstructing UI controls; the Right Stick virtual-mouse fallback is replaced by Right Stick scrolling of the focused/primary scrollable surface.

## Impact

Affected code: `overlayunit.pas`, `gamepad_nav.pas`, custom wheel handlers (`tweaks_md3.pas`, `vkbasalt_tab.pas`, `mangohud_next_ui.pas`, `mangohud_next_designer_canvas.pas`, `vkpost_tab.pas`), and GUI/logic tests. No config schema or gamepad button mapping changes.
