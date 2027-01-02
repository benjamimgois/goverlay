# Tasks

## 1. High-resolution wheel input

- [x] 1.1 Add pure normalized wheel-delta helpers (angleDelta/pixelDelta, fractional accumulation, minimum step) with logic tests covering pixel-only, angle-only, tiny deltas, sign changes, and no-delta cases
- [x] 1.2 Install a persistent Qt6 application wheel-event hook and implement scroll-target resolution for standard `TScrollBox` and custom-painted scrollers with single-target consumption and pass-through when unhandled; verify with GUI tests using synthetic wheel events over standard and custom scroll areas
- [x] 1.3 Route existing custom `OnMouseWheel` handlers through the shared normalized delta path and remove `div 4` truncation; verify small/high-resolution deltas scroll custom lists and normal wheel steps do not double-scroll
- [x] 1.4 Replace Right Stick virtual-mouse mode with Right Stick scrolling through the shared scroll router (deadzone, progressive speed, fractional accumulation, focused-surface routing with primary-tab fallback); remove virtual mouse/click mode; update hint labels to `[RS] Scroll` and verify scrolling focused and fallback surfaces plus preserved spatial focus

## 2. Floating hint pill

- [x] 2.1 Redesign `TGamepadHintBar` as a non-layout rounded floating pill sized to text, positioned bottom-center with margins, repositioned on text/resize/tab changes, and clamped away from the floating action dock; verify GUI tests for bounds, no layout-height reservation, and dock non-overlap
- [x] 2.2 Mark the hint pill panel and label click-through in Qt and ensure it consumes no mouse/wheel events; verify GUI test for click-through/flags and manual check that controls beneath remain interactive
- [x] 2.3 Render controller button glyphs/icons in the hint pill (A/B/X/Y discs, D-pad cross, LB/RB/LT/RT badges, RS/R3, Start, Left/Right arrows) with labels; verify parsed item count and paint path

## 3. Verification and Deck delivery

- [x] 3.1 Run `make test-logic`, `make test-gui`, and `openspec validate fix-steamdeck-touchpad-scroll-and-hint-pill --strict` with zero failures/errors; record any unrelated pre-existing `test-tzguard` failure
- [x] 3.2 Rebuild and deploy AppImage to Steam Deck; manually verify Right Stick up/down scrolls all scrollable tabs (Library, Tweaks/Args, MangoHud/Mural, ReShade/vkPost), spatial focus navigation stays active without a virtual mouse, mouse wheel still works, and the icon hint pill no longer obstructs controls; capture confirmation for archive/commit

## Workflow follow-up

- Archive the change and commit/push after manual validation on Steam Deck.
