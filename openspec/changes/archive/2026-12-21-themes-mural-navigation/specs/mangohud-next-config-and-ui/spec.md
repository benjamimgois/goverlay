# Spec Delta

## MODIFIED Requirements

### Requirement: Themes mural grouped by category with real previews
The `Themes` tab SHALL render every discovered theme as a card in a scrollable mural grouped under counted category headers (`Horizontal · <n>`, `Vertical · <n>`, `Minimal · <n>`, `User · <n>`). The mural SHALL scroll by mouse wheel regardless of which card child is under the cursor, and SHALL show an always-visible vertical scrollbar whose thumb size and range track the full content height. Each card SHALL show its real preview (`preview.png`, placeholder when absent) contain-fit — never cropped or stretched — inside a matte preview frame, with the preview area height sized per section (short and wide for `Horizontal`, tall for `Vertical`, medium for `Minimal`/`User`), plus name, creator/source metadata and category. Card density SHALL adapt to the available width (about 240px minimum card width, so the default window size shows three columns), and the pinned `Stock` hero card SHALL shrink to a compact height at low viewport heights while showing an enlarged matte-framed preview at taller ones. The active theme's card SHALL carry the `Active` badge and selection highlight, and `Stock` SHALL be pinned first under `All` and under matching searches.

#### Scenario: Fresh open shows categorized mural with Stock pinned
- **WHEN** the user opens the `Themes` tab with no search text and `All` selected
- **THEN** GOverlay shows the `Stock` hero card pinned first with its matte-framed preview, followed by counted theme sections under their category headers, each card with its real preview sized to its section, and the active theme highlighted with its `Active` badge

#### Scenario: Active theme is identifiable from any category view
- **WHEN** a YAML theme (or `Stock` in Builder Mode) is active and the user switches category filters on `Themes`
- **THEN** that theme's card remains visibly marked active wherever it appears, with no separate summary strip needed

#### Scenario: Missing preview falls back to placeholder
- **WHEN** a theme folder has no `preview.png`
- **THEN** its mural card renders a placeholder preview with the theme's name from the folder, and remains selectable like any other card

### Requirement: Clicking a mural card applies the theme immediately
Activating a mural card — by click or by navigation confirm (Enter / gamepad south) — SHALL apply that theme immediately through the existing theme-application semantics (editable themes load `layout.json` into `Designer`, YAML-only themes enter Theme Mode, `Stock` returns to Builder Mode), trigger the debounced `MangoHud.yml` recompilation, and be undoable in `Designer`. No separate Apply step SHALL be required on this tab.

#### Scenario: Clicking an editable theme card loads it into Designer
- **WHEN** the user clicks a theme card whose theme includes `layout.json`
- **THEN** GOverlay applies the theme, loads its layout into the `Designer` canvas, highlights its card as active, and recompiles `MangoHud.yml` via autosave

#### Scenario: Clicking a YAML-only theme card enters Theme Mode
- **WHEN** the user clicks a YAML-only theme card
- **THEN** GOverlay composes `MangoHud.yml` from the user's `options:` plus the theme's `hud:`, persists the active theme ID, and marks the card active

#### Scenario: Clicking the pinned Stock card returns to Builder Mode
- **WHEN** a YAML theme is active and the user clicks the pinned `Stock` card
- **THEN** GOverlay clears the active YAML theme selection, returns to Builder Mode preserving the current Designer document, and marks the `Stock` card active

## ADDED Requirements

### Requirement: Mouse wheel scrolling and visible scrollbar affordance

Scrolling the mouse wheel anywhere over the mural (toolbar excluded) SHALL
scroll the mural content, and the vertical scrollbar SHALL remain visible
whenever content exceeds the viewport, with thumb size proportional to the
visible fraction. No bottom fade, pill, or equivalent "more below" hint
SHALL be shown.

#### Scenario: Wheel over a card scrolls the mural

- **WHEN** the user rotates the mouse wheel while the cursor is over any
  theme card, preview, or section header
- **THEN** the mural scrolls by the wheel delta and the scrollbar thumb
  moves proportionally

#### Scenario: Scrollbar indicates total content height

- **WHEN** the mural content is taller than the viewport at default window
  size
- **THEN** a vertical scrollbar is visible with a thumb smaller than the
  track, growing to fill the track when the window is tall enough for all
  content

### Requirement: Keyboard and gamepad focus navigation on the mural

While the `Themes` tab is active and focus is not in a text-entry control,
arrow keys / D-Pad SHALL move a visible focus ring spatially between the
pinned Stock card and theme cards, scrolling the focused card fully into
view; Enter / gamepad confirm SHALL apply the focused card exactly like
clicking it; PgUp/PgDn SHALL scroll by page. The focus ring and hint bar
(English labels) SHALL be shown only while keyboard/gamepad navigation is
the active input mode, and SHALL hide on mouse click.

#### Scenario: Directional input moves focus and scrolls into view

- **WHEN** the user presses Down or D-Pad Down repeatedly on the `Themes`
  tab until moving past the visible rows
- **THEN** the focus ring moves card by card and the mural auto-scrolls so
  the focused card is fully visible

#### Scenario: Confirm applies the focused theme

- **WHEN** a theme card holds the focus ring and the user presses Enter (or
  gamepad south)
- **THEN** that theme is applied with the same semantics as clicking its
  card, and its `Active` badge updates

#### Scenario: Mouse use hides navigation chrome

- **WHEN** the user clicks a card with the mouse after navigating by keys
- **THEN** the theme applies and the focus ring and hint bar are hidden
  until the next directional key

### Requirement: Responsive mural density at default window sizes

The mural SHALL adapt column count and hero size to the available space:
at the default window size it SHALL show three columns, widening to four
columns on wide windows without exceeding four, and the pinned Stock hero
SHALL compact (shorter panel and preview) when the viewport height is
small, expanding again at taller heights.

#### Scenario: Three columns at default size

- **WHEN** the `Themes` tab is open at the default window size
- **THEN** theme cards lay out in three columns within each section

#### Scenario: Compact hero at low height

- **WHEN** the window height is small (default size)
- **THEN** the pinned Stock hero card is shorter than at tall window
  heights, with its preview still fully visible inside the matte frame
