# Design

## Context

See `proposal.md` for motivation. Current state:

- The mural lives in `FPresetsScrollBox` (`TScrollBox`, `AutoScroll=True`,
  modern scrollbar stylesheet) — the same construction as the Games tab
  scroll box. No explicit mouse-wheel handler exists on either; wheel
  delivery to the scroll box depends on LCL bubbling from whichever child
  is under the cursor, which is unreliable over the cards' `TImage`/label
  children in Qt.
- `LayoutMural` computes columns from a 290px minimum card width
  (`(GridW+14) div 304`, cap 4) and a fixed 168px Stock hero, so the
  default window size (~950px page width) shows two wide columns and the
  hero dominates the first screen.
- Gamepad navigation (`gamepad_nav.pas`): `IsFocusableControl` already
  accepts clickable custom panels (`OnClick` assigned + `crHandPoint`),
  `CollectFocusableControls` walks the active page's tree, spatial moves
  auto-scroll enclosing `TScrollBox` containers, the universal focus ring
  frames the focused control, and the hint bar stays hidden until the
  first gamepad input. Mural card panels already carry
  `OnClick := @MuralCardClick` and `crHandPoint` — but so do their child
  image/labels, making them competing focus targets with the ring landing
  on inner children.

## Goals / Non-Goals

**Goals:**

- Wheel scrolling over the mural works everywhere, scrollbar is always
  visible with a proportional thumb, and no extra "more below" hint is
  added.
- Default-size density: 3 columns, compact hero at low heights, without
  touching wide-window presentation.
- Keyboard/gamepad users can traverse mural cards (including Stock),
  see focus, scroll it into view, and apply with confirm — through the
  existing gamepad navigation system for gamepad input and a mirrored
  keyboard path for desktop-only users.

**Non-Goals:**

- No new navigation framework: gamepad traversal/ring/hints stay owned by
  `gamepad_nav`; keyboard support mirrors its behavior locally.
- No changes to filtering, click-apply semantics, theme data, or other
  tabs' navigation.

## Decisions

### 1. Explicit wheel forwarding to the scroll box

Assign `OnMouseWheel` on the mural wrapper (and card children inherit via
the wrapper handler chain): adjust `VertScrollBar.Position` by
`Delta div 120` lines (3 lines per notch, clamped), mark handled. This
mirrors the net Games-tab behavior without relying on Qt/LCL bubbling
from graphic children. The toolbar (outside the scroll box) keeps
default behavior.

Alternative rejected: relying on `TScrollBox` default wheel handling —
that is today's unreliable path over card children.

### 2. Scrollbar visibility/range synced in LayoutMural

At the end of `LayoutMural`, sync the vertical scrollbar explicitly:
`Range := wrapper height`, `PageSize := scroll box client height`,
`Visible := content height > client height`, thumb follows via LCL.
`AutoScroll` remains on; explicit sync guarantees the thumb size/position
reflect the mural height after every rebuild/resize/filter change. No
fade/pill overlay is drawn (explicitly dropped per review).

### 3. Responsive density via existing layout metrics

Column computation uses a 240px minimum card width (cap still 4), giving
3 columns at the default ~950px page width. Hero height becomes
height-aware: when the scroll-box client height is small (default window
size, threshold ~750px), the Stock hero compacts (panel ~128px, preview
~240x104 matte-framed); otherwise the current 168px/300px presentation
from the visual refinement applies. All other section-aware preview
heights from that change stay as-is.

### 4. Focus navigation: gamepad via the existing collector, keyboard mirrored locally

- **Gamepad (primary):** mural cards must be clean collector targets —
  only the card `TPanel` (and Stock panel) should be focusable, not their
  image/label children. Spike outcome (apply): instead of stripping child
  mouse handlers (delivery through graphic children is not guaranteed in
  Qt), `IsFocusableControl` now generically excludes graphic-control
  children whose parent panel is already focusable. Mouse behavior is
  unchanged, the collector sees only card panels, and the existing
  spatial movement, auto-scroll into view, ring, and confirm-as-click
  work with no new nav-manager traversal code. GUI test asserts the
  collector includes card panels and excludes their image children.
- **Keyboard (desktop mirror):** extend `AppKeyDownHook` with a Themes
  branch (active tab + no text-entry focus): arrows/PgUp/PgDn/Enter are
  routed to the helper's mural focus state (`FMuralFocusThemeId`, seeded
  to the active theme's card or Stock), moving geometrically between
  visible card rects (nearest-center neighbor), scrolling the focused
  card into view, and applying on Enter via the existing
  `MuralCardClick` semantics.
- **Ring ownership:** gamepad mode keeps the nav-manager ring (existing
  behavior); keyboard mode draws the helper ring in card paint
  (`MuralCardPaint`/`MuralStockPaint` when the card matches the keyboard
  focus id) only while keyboard navigation was the last input. Mouse
  click/wheel clears keyboard-focus mode. This avoids double rings.
- **Hint bar:** a slim English hint label (`Navigate · Apply · Scroll`)
  at the mural bottom is shown only in keyboard-nav mode; gamepad users
  already get the universal hint bar from `gamepad_nav`. All strings via
  `goverlay_strings` resourcestrings (English, per project convention).

## Risks / Trade-offs

- [Child-click stripping breaks mouse activation if LCL does not deliver
  clicks to the parent panel] → Spike-gated (Decision 4): GUI test clicks
  the image/label area and asserts the theme applies before stripping is
  kept; fallback keeps child handlers.
- [Double focus rings (helper + nav manager)] → Ring ownership split by
  input mode (Decision 4); mouse input clears keyboard mode.
- [Focus state stale after filter/search rebuilds] → Focus id resolves
  against the visible card set on every rebuild; hidden focused theme
  falls back to Stock/first visible card, ring hidden if none.
- [Density change alters card sizes tests assert] → Existing mural layout
  asserts updated to the new metrics (columns at default width, hero
  heights) rather than weakened.
- [Wheel forwarding fights embedded controls that want wheel events] →
  Handler lives on the wrapper only; toolbar controls are outside it and
  keep default behavior.

## Migration Plan

1. Presentation/navigation only; no persisted-state or format changes.
   Rollback = revert.
2. Verify in dark and light themes (ring/matte colors come from existing
   tokens).

## Open Questions

- Exact compact-hero breakpoint and 240px column behavior at intermediate
  widths — tune against the default window size during apply; spec fixes
  the outcomes (3 columns at default, compact hero when small), not the
  constants.
- Whether gamepad confirm on a focused *child* (fallback path) needs the
  child click handlers retained permanently — resolved by the Decision 4
  spike result.
