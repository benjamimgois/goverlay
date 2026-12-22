# Design

## Context

See `proposal.md` for motivation. Facts that constrain the design
(verified against the installed `mangohud-git` 0.8.5-rc1 build):

- The Designer catalog is compile-time static:
  `CHIP_CATALOG`/`EXTRA_WIDGETS` in `mangohud_next_designer_model.pas`,
  served through `GetChipCatalogCount`/`GetChipCatalogItem`/
  `FindChipCatalogItem` and enumerated by the palette rebuild in
  `mangohud_next_ui.pas` (`RebuildPaletteList`). Catalog items are plain
  records (`TMhChipCatalogItem`); `CreateChipFromCatalog` builds chips
  generically from them.
- Compilation is already generic: `MetricKeyToYamlValue` maps
  `GPU.`/`CPU.`/`RAM.` prefixes to `[GPU, i, KEY]`/`[CPU, KEY]`/`[RAM, KEY]`
  and passes other keys through bare; `MockSampleTextForChip` falls back to
  the chip label for unknown keys. Only a new *prefix* falls outside the
  existing rules — but discovered metrics arrive with their full reference
  form decided at discovery time.
- No upstream contract exists: `io.mangohud.socket1` offers no catalog
  method, and `get_system` only reports hardware-present metrics (e.g. a
  GPU with polling off exposes only `NAME`). The server is D-Bus-activated
  (`--stop-on-idle`), so it *can* be queried without a game, at the cost of
  spawning a sensor daemon briefly — deferred out of v1.
- The installed `mangohud-server` binary stores metric names as literal
  strings clustered in `.rodata` (bare sub-keys such as `VRAM_USED`,
  `POWER_LIMIT`, plus bare extras such as `MEDIA_ALBUM`), interleaved with
  unrelated literals (`DXVK`, `{pid}`, shell snippets). The layer library
  (`libMangoHud-next.so`) contains almost none of the key names. The binary
  already contains metrics the catalog lacks (`MEDIA_ALBUM`,
  `MEDIA_ARTIST`, `REFRESH_FRAMETIME_MIN/MAX`, `APP_/HUD_FRAMETIME_*`,
  `REFRESH_/APP_/HUD_FRAMETIMES`, `FOCUSED*`), which doubles as a test
  corpus for the scan.

## Goals / Non-Goals

**Goals:**

- Surface metrics added by newer `mangohud-server` builds in the Designer
  palette without a GOverlay release, by scanning the installed binary.
- Make discovery cheap at startup (fingerprint gate), invisible when it
  cannot work, and incapable of disturbing existing user layouts/YAML.
- Reuse the existing catalog/chip/YAML machinery: discovered items are
  `TMhChipCatalogItem` records with `Kind = mckMetric`, nothing downstream
  needs to know they were discovered (except the new-flag rendering).

**Non-Goals:**

- Automatic widget discovery (new render primitives need a new
  `TMhChipKind` and server-side `.so` support; manual co-evolution only).
- D-Bus confirmation via `get_system` in v1 (possible follow-up: adds a
  real unit and an availability badge; costs a daemon spawn).
- Reading upstream source trees (not present on end-user machines; the
  installed binary is the artifact that will actually run).
- Any change in MangoHud Next, its D-Bus interface, or the YAML schema.

## Decisions

### Binary source: `mangohud-server` only, located via existing path logic

Scan the server binary's string literals; do not scan
`libMangoHud-next.so` (keys are not literal there) nor the classic
`/usr/share/doc/mangohud/*.example` files (pre-Next config). Binary
location reuses the platform matrix already encoded in
`IsMangoHudNextAvailable` (`goverlay_system.pas`): native
`mangohud-server` on PATH/`/usr/bin`, Flatpak extension copies under
`/app/lib/extensions/...`, aarch64 equivalents. Flatpak is covered by the
extension copy inside the sandbox, which is also exactly the binary that
will run — no host-bus access needed. Alternative considered: shelling out
to `strings(1)` — rejected; reading the file and extracting printable runs
in-process avoids a binutils dependency that Flatpak/AppImage builds may
not ship.

### Anchored clustering, not global token mining

Extract all printable runs, then keep only tokens within a bounded distance
(in string-table order) of an *anchor*: a bare sub-key of an existing
catalog metric (`LOAD`, `VRAM_USED`, `MEDIA_TITLE`, ...). The anchor's
category defines the candidate's category and YAML reference form:

- anchors from `GPU.*` catalog entries → `[GPU, <idx>, CANDIDATE]`, GPU category
- anchors from `CPU.*` → `[CPU, CANDIDATE]`, CPU & RAM category
- anchors from `RAM.*` → `[RAM, CANDIDATE]`, CPU & RAM category
- bare anchors (`FPS`, `MEDIA_TITLE`, ...) → bare key, Performance/System &
  Extras per the anchor's own category

Candidates must be unknown (not equal to any catalog key, bare or full, and
not synthetic composites like `RAM.USED_TOTAL`), all-caps token shaped, and
not on a denylist of known non-metric literals seen in the table (`DXVK`,
`VKD3D`, engine names, `{pid}`-style placeholders, build fragments). A
candidate adjacent to anchors of two categories takes the nearest anchor's.
Rationale: unanchored global mining over a 2.9 MB binary yields mostly junk
(camera/symbol noise); anchoring trades recall of totally-new *sections*
for precision, and a new section would arrive with new anchors only after a
manual catalog entry — acceptable, and the fingerprint gate re-runs the
scan on every server update anyway.

### Titles, units, defaults for discovered items

Title = token humanized (`MEDIA_ALBUM` → "Media Album"); description marks
it as discovered from the installed server build. `DefaultPrecision = -1`
and `DefaultUnitMode = mumAuto` (server formats values with real units at
runtime; the existing auto path already handles this). Role color follows
the category's existing palette role (GPU/CPU/RAM/extras), so the palette
dot and presence badges work unchanged. `ProgressMaxKey` stays empty;
discovered metrics are not offered as progress bars until/unless a human
curates them — a discovered metric becomes a first-class catalog entry only
via the normal manual process, at which point discovery skips it forever
because it is then in the known set.

### Fingerprint: size + mtime + few sampled bytes, stored in discovery state

Fingerprint = file size, mtime, and a hash over the whole file (2.9 MB is
trivial to hash; sampled hashing risks missing an in-place rebuild with
identical size/mtime). Stored with the seen/pending sets in a JSON state
file next to `GetMangoHudNextStatePath` (same directory as
`mangohud-next-layout.json`), written only when a scan completes. The
startup sequence is: resolve binary path → fingerprint → if changed and
state exists (or no state yet), scan in the background → diff against seen
set → update pending set → persist. First-ever run seeds seen = current
built-in catalog ids + bare keys and records the fingerprint *without*
scanning-as-new: existing catalog metrics must never announce themselves.
Discovered candidates found on the very first scan of a pre-existing
install are by construction not in the built-in catalog, so they do
correctly become pending-new — that is the feature working, not noise.

### Catalog merge point: dynamic tail behind the static catalog

`GetChipCatalogCount`/`GetChipCatalogItem`/`FindChipCatalogItem` gain a
process-wide discovered-items list appended after
`EXTRA_WIDGETS`. Palette rebuild already enumerates through these
functions, so list/grid modes, search, counts, and drag/click insertion
work without palette-logic changes; the only UI additions are the new-flag
(dot/badge + "New" grouping at the top of the palette) and the banner. Chip
identity stays the catalog `Id`; discovered ids are derived deterministically
from the cluster category + bare key (`disc:gpu:POWER_LIMIT`) so layout
JSONs and presence counting remain stable across runs. Downgrade case: a
rescanned build lacking a token removes it from the dynamic tail; chips
already in layouts keep their stored `MetricKey` and compile/pass through
exactly as unknown keys do today.

### Popup announcement and seen lifecycle

A modal popup (built by `CreateDiscoveryPopup`, shown at most once per
session when pending items exist at startup or appear after a scan) lists
every pending-new metric; its action reveals the palette. Pending-new
catalog items are presented in their inferred category (flagged); only
an item whose inference yields no category lands in the trailing
"Uncategorized" group. Inserting a discovered chip — click or drag-begin —
removes its id from pending; merely closing the popup does not. Presence
in the document never clears pending (a chip predating discovery must not
consume the new flag).

### Failure posture: silent, total, reversible

Every failure path — binary missing, unreadable, fingerprint unreadable,
scan exception, or zero anchors found among printable runs — ends with:
no banner, no state advancement, built-in catalog untouched. Discovery is
strictly additive; deleting the state file resets it to the seeded
first-run behavior. Scanning runs off the UI thread (the palette must
never block on file I/O), with results applied via the same deferred
rebuild scheduling the palette already uses.

## Risks / Trade-offs

- [String-table adjacency is a compiler/linker implementation detail, not
  a contract; an upstream rebuild can reshuffle or drop literals]
  → Re-anchor from scratch on every scan; zero-anchor scan disables
  discovery silently. Worst case is "feature stops finding things", never
  broken palettes.
- [False positives (e.g. `FOCUSED`, `FOCUSED_SEATS` may not be plain
  metrics) surface as junk chips] → Denylist + anchor-proximity + unknown
  filter; junk chips are inert (worst case the server renders nothing for
  them) and the seen-lifecycle lets users dismiss them permanently by
  inserting-and-deleting or via the pending-clear path. Precision over
  recall is the explicit trade.
- [A genuinely new metric in a brand-new section has no anchor] → Missed
  until a human adds one catalog entry for that section, which then
  anchors future finds. Accepted v1 limitation.
- [Flatpak extension layout differs from assumptions] → Path resolution
  shares `IsMangoHudNextAvailable`'s matrix; unresolved on a given install,
  discovery simply never triggers there (fingerprint of nothing).
- [Heuristic titles/categories look amateur next to curated entries] →
  Description explicitly marks discovered items; category inference is
  anchor-based and usually right. Acceptable until curated.
- [Hashing the binary on every startup] → ~3 MB read+hash off-thread;
  negligible, and it is also the change detector for future scans.

## Migration Plan

- Additive only: no config/YAML/layout format changes. Existing state
  files load unchanged; the new discovery state file is created lazily.
- Ship enabled; if field reports show junk announcements, the denylist is
  the tuning knob, and in the worst case discovery can be feature-gated off
  without touching catalog code (dynamic tail stays empty).
- Rollback: revert the change; layouts containing discovered chips keep
  working because chip `MetricKey`s pass through the existing generic
  compiler today. The discovery state file becomes inert garbage.

## Open Questions

- Flatpak: confirm the exact in-sandbox path/name of the `mangohud-server`
  binary inside the MangoHud Vulkan extension on a real install; affects
  only path resolution, not the design.
- Whether `get_system` confirmation (unit + "available on this machine"
  badge) should become a fast follow-up once v1 scan quality is observed.
