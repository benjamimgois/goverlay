# Proposal

## Why

At the default window size the Themes mural is hard to navigate: the page
already scrolls (same `TScrollBox` construction as the Games tab), but
mouse-wheel events over cards are not guaranteed to reach the scroll box,
the thin modern scrollbar gives no reliable affordance that more content
exists below, the layout drops to two wide columns so whole sections sit
below the fold, and keyboard/gamepad users — who can navigate the Games
grid — have no way to move through themes at all. All user-visible text
introduced here stays in English, matching the existing string resources.

## What Changes

- Guaranteed wheel scrolling over the mural: an explicit mouse-wheel
  handler on the mural wrapper/cards forwards wheel movement to the
  scroll box, so scrolling works regardless of which card child is under
  the cursor (same net behavior as the Games tab).
- Always-visible vertical scrollbar for the mural with a proportional
  thumb that tracks the real content height. No bottom fade, pill, or
  other "more below" hint is added — the scrollbar alone is the affordance.
- Responsive density at default window sizes: smaller minimum card width
  (about 240px, yielding 3 columns at the default ~950px page width),
  and a compact pinned-Stock hero at low viewport heights while keeping
  the wide-window presentation from the visual refinement change.
- Keyboard/gamepad navigation integrated with the existing
  gamepad-ui-navigation system: mural cards join focus traversal while
  the Themes tab is active — directional input moves a visible focus ring
  spatially between cards (scrolling the focused card into view), Enter /
  gamepad confirm applies the focused theme (identical semantics to
  clicking it), and PgUp/PgDn scroll by page. Focus ring is shown only
  while keyboard/gamepad navigation is the active input mode.
- A slim hint bar appears while navigation focus is active, naming the
  controls in English (`Navigate`, `Apply`, `Scroll`); no hint is shown
  for mouse users by default.
- No changes to theme data, filtering/search behavior, click-to-apply
  semantics, persistence, or compiled YAML.

## Capabilities

### New Capabilities

<!-- None. Navigation and scroll affordance for the existing mural. -->

### Modified Capabilities

- `mangohud-next-config-and-ui`: mural requirements gain scroll
  guarantees (wheel forwarding, always-visible proportional scrollbar),
  responsive density/hero rules at default sizes, and keyboard/gamepad
  focus navigation with apply-via-confirm semantics.
- `gamepad-ui-navigation`: mural cards on the Themes tab become
  focus-traversal targets while that tab is active, consistent with the
  Games grid behavior (spatial movement, scroll-into-view, confirm to
  activate).

## Impact

- Code: `mangohud_next_ui.pas` (mural wheel forwarding, scrollbar
  visibility/range sync, `LayoutMural` density breakpoints and compact
  hero metrics, focus-ring paint + hint bar, confirm-to-apply routing
  through existing `SelectTheme`); gamepad navigation integration point
  used by the Games tab (focus manager/traversal registration from the
  mural, applied only while Themes is the active tab). New user-visible
  strings go through `goverlay_strings.pas` resourcestrings in English.
- Specs: deltas in `mangohud-next-config-and-ui` (mural navigation/scroll)
  and `gamepad-ui-navigation` (mural as a traversal surface). No other
  capabilities touched.
- Compatibility: purely navigational/presentation — persisted state,
  theme application results and compiled `MangoHud.yml` are unchanged;
  mouse/touch behavior is preserved (wheel forwarding, click-apply).
- Tests: GUI tests for wheel scrolling over a card, scrollbar thumb/range
  tracking content height, 3-column density at default width, compact
  hero at low height, and gamepad/keyboard focus movement + Enter-apply
  (including scroll-into-view and focus-ring visibility rules).
