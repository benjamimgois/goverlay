# Proposal

## Why

The MangoHud Next chip palette is backed by a hardcoded catalog
(`CHIP_CATALOG` in `mangohud_next_designer_model.pas`), so every metric added
upstream is invisible in GOverlay until a GOverlay release ships a catalog
update. MangoHud Next is maintained by another author and exposes no catalog
endpoint over its D-Bus interface (`io.mangohud.socket1` only offers
`get_system`/`get_clients`/`set_option`/...), and `get_system` reports only
metrics present on the current hardware — so new upstream metrics can only
be discovered by inspecting the installed `mangohud-server` binary, whose
`.rodata` contains the metric-name string table (it already contains
`MEDIA_ALBUM`, `MEDIA_ARTIST`, `REFRESH_FRAMETIME_MIN`, ... which the
catalog does not carry). Discovering them at runtime lets new metrics reach
the palette without waiting for a GOverlay update.

## What Changes

- On startup (asynchronously, fire-and-forget), GOverlay fingerprints the
  installed `mangohud-server` binary (native, Flatpak-extension and aarch64
  locations). Only when the fingerprint changed does it scan the binary.
- The scan is anchored on the bare metric names already known to the
  built-in catalog: tokens found in the same string clusters are treated as
  candidate new metrics, with category and YAML reference form inferred from
  the anchoring cluster (GPU/CPU/RAM/extras). Candidates are filtered
  against the known catalog and a junk denylist.
- Discovered metrics are merged into the Designer chip palette as generic
  metric chips (`mckMetric`) and highlighted as new (section/badge) until
  first used; discovery never inserts chips into the user's layout or HUD
  automatically.
- A popup on screen lists every newly discovered metric by name when
  pending-new items appear, with an action to reveal the palette, where
  pending-new chips appear flagged in their inferred categories.
  Closing the popup is independent from marking chips as seen.
- Discovery state (server fingerprint, seen/pending discovered ids) is
  persisted next to the MangoHud Next state file. First run seeds all
  current catalog entries as seen, so nothing is announced spuriously.
- If the server binary is absent, unscannable, or anchors are not found
  (e.g. upstream changes how metric names are stored), discovery silently
  disables itself and the built-in catalog keeps working unchanged.
- Non-goals: discovering new widget kinds automatically (widget primitives
  require a new render kind in both the server-side `.so` and GOverlay's
  closed `TMhChipKind` enum), querying the server over D-Bus
  (`get_system` confirmation is out of scope for the first iteration), and
  any change to MangoHud Next itself.

## Capabilities

### New Capabilities

- `mangohud-next-metric-discovery`: fingerprint-gated anchored binary scan
  of the installed `mangohud-server`, candidate filtering/inference,
  persisted seen/pending state, discreet "new functionality" banner, and
  highlighting of discovered chips in the palette.

### Modified Capabilities

- `mangohud-next-config-and-ui`: the Designer chip palette/catalog gains
  runtime-discovered catalog items in addition to the built-in catalog;
  discovered items behave as ordinary metric chips once inserted.

## Impact

- Affected code (implementation phase): new discovery unit (binary scan,
  fingerprint, state persistence); `mangohud_next_designer_model.pas`
  (catalog merge/lookup accepting discovered items);
  `mangohud_next_ui.pas` (palette section/badges, banner on the MangoHud
  Next tab, startup trigger); `mangohud_next_config.pas` /
  `configmanager.pas` (discovery state location near
  `GetMangoHudNextStatePath`); `goverlay_system.pas` (server binary path
  resolution reusing the Flatpak/aarch64 locations already used by
  `IsMangoHudNextAvailable`).
- No changes to the MangoHud Next server, its D-Bus interface, or the
  emitted YAML schema: discovered chips compile through the existing
  generic metric path (`MetricKeyToYamlValue`, mock-preview fallback).
- Risk profile: heuristic by design. Mitigations are built into the scope —
  anchored clusters only, junk denylist, silent disable on anchor miss,
  never auto-inserting into user layouts, and graceful degradation of
  unknown metric keys already present in the compiler/preview.
