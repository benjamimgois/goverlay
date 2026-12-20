# mangohud-next-metric-discovery Specification

## Purpose

Detects metrics added by newer MangoHud Next server builds by inspecting the
installed `mangohud-server` binary at runtime, so newly available metrics
reach the Designer palette without a GOverlay release carrying a catalog
update.

## Requirements

### Requirement: Fingerprint-gated discovery scan

GOverlay SHALL check on startup whether the installed `mangohud-server`
binary changed since the last recorded fingerprint, and SHALL run the
metric-discovery scan only when it changed or no fingerprint is recorded.
The check and any scan SHALL run asynchronously and never block startup.

#### Scenario: Server binary unchanged

- **WHEN** GOverlay starts and the recorded fingerprint matches the
  installed `mangohud-server` binary
- **THEN** no scan runs and no discovery UI is shown

#### Scenario: Server binary changed

- **WHEN** GOverlay starts and the installed `mangohud-server` binary's
  fingerprint differs from the recorded one (or none is recorded)
- **THEN** a discovery scan runs in the background and startup is not delayed

### Requirement: Anchored candidate extraction

The scan SHALL extract candidate metric names from the `mangohud-server`
binary string table only from the neighborhoods of already-known catalog
metric names (anchors), and SHALL reject candidates already present in the
built-in catalog, exact duplicates, and tokens on the known-junk denylist.
Candidates outside anchored neighborhoods SHALL NOT be reported.

#### Scenario: New metric adjacent to known metrics

- **WHEN** the server binary contains an unknown uppercase metric token in
  the same string cluster as known catalog metric tokens
- **THEN** the token is reported as a discovered metric candidate

#### Scenario: Junk token near a cluster

- **WHEN** a token near a cluster matches the denylist (e.g. engine/vendor
  identifiers or format placeholders rather than metric names)
- **THEN** the token is not reported as a discovered metric

### Requirement: Category and reference inference

Each discovered metric SHALL be presented with a human-readable title and a
category inferred from its anchoring cluster, and SHALL carry a YAML value
reference in the engine's form for that category (`[GPU, <index>, KEY]`,
`[CPU, KEY]`, `[RAM, KEY]`, or the bare key for extras). Items are born in
their inferred category (flagged while pending-new); only an item whose
inference yields no category lands in the trailing "Uncategorized" group.

#### Scenario: New GPU metric discovered

- **WHEN** a new token is found in the GPU anchor cluster
- **THEN** its chip compiles to a `[GPU, <index>, KEY]` value reference
  under the GPU category

#### Scenario: Title humanization

- **WHEN** a discovered token such as `MEDIA_ALBUM` is presented
- **THEN** its title reads "Media Album" and its description identifies it
  as discovered from the installed server build

### Requirement: Persisted discovery state

Discovered metric ids, the pending-new set, and the server fingerprint
SHALL be persisted alongside the MangoHud Next state. On the first run
after this feature exists, all then-current catalog entries SHALL be seeded
as seen so nothing is announced as new. A server that is absent or
unscannable SHALL NOT advance the seen state.

#### Scenario: First run after the feature ships

- **WHEN** GOverlay starts for the first time with discovery state absent
- **THEN** no banner is shown and existing catalog metrics are not flagged
  as new

#### Scenario: Server not installed

- **WHEN** no `mangohud-server` binary exists at any known location
- **THEN** discovery state is left unchanged and the built-in catalog is
  used as-is

### Requirement: Popup announcement of new metrics

When the pending-new set is non-empty at startup or becomes non-empty after
a scan, GOverlay SHALL show a popup listing every pending-new metric by
title and inferred category, with an action that reveals the palette.
The popup SHALL be shown at most once per session;
closing it SHALL NOT mark items seen.

#### Scenario: New metrics discovered

- **WHEN** a scan finds metrics not in the seen set
- **THEN** a popup lists all of them and their palette cards appear flagged
  in their inferred categories

#### Scenario: Popup closed but chips unseen

- **WHEN** the user closes the popup without using the new chips
- **THEN** the chips remain pending-new in the palette on later runs

### Requirement: Discovered chips never auto-insert

Discovery SHALL only add entries to the palette catalog. It SHALL NOT
modify the user's Designer document, layouts, themes, or emitted YAML;
a discovered metric enters a layout only when the user inserts its chip.

#### Scenario: Discovery with an existing layout

- **WHEN** new metrics are discovered while a user layout exists
- **THEN** the layout and its compiled YAML are byte-for-byte unchanged
  until the user inserts a discovered chip

### Requirement: Silent degradation when unscannable

If anchor metric names are not found in the binary (missing server,
different architecture/layout, or upstream no longer storing literal metric
names), discovery SHALL disable itself silently: no banner, no error, and
the built-in catalog remains fully functional.

#### Scenario: Anchors not found

- **WHEN** the scan cannot locate the known anchor tokens in the binary
- **THEN** GOverlay records nothing, shows nothing, and the palette keeps
  using the built-in catalog

### Requirement: Server downgrade keeps user chips

When a later server build no longer contains a previously discovered
metric, the metric SHALL disappear from the palette's new/discovered
offering, but chips already placed in user layouts SHALL be left untouched.

#### Scenario: Discovered metric removed upstream

- **WHEN** a rescanned server binary no longer contains a discovered token
- **THEN** it is no longer offered as new in the palette, and any user chip
  already using it remains in the layout unchanged

### Requirement: Seen lifecycle

A discovered metric SHALL stop being flagged as new when the user inserts
its chip into the canvas. Dismissing the banner alone SHALL NOT mark it
seen.

#### Scenario: First insertion clears the new flag

- **WHEN** the user drags or clicks a flagged-new discovered chip onto the
  canvas
- **THEN** that chip is no longer flagged as new in subsequent sessions
