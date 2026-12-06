# bgmod-timezone-safety Specification

## Purpose

Makes the `bgmod` wrapper family start reliably on hosts and Steam runtimes whose timezone
configuration the Free Pascal runtime cannot parse, without changing the timezone seen by the game.

## Requirements

### Requirement: Timezone source validated before runtime initialization

Every wrapper binary SHALL validate the effective timezone source before the Free Pascal runtime
reads it during unit initialization, and SHALL only let the runtime parse a source that is a
well-formed `TZif` file.

#### Scenario: Steam runtime rewrites the timezone environment

- **GIVEN** Steam launches `bgmod` inside a runtime that sets `TZDIR` and rewrites `/etc/timezone`
  and `/etc/localtime`
- **WHEN** the wrapper process starts
- **THEN** the resolved timezone file is inspected before runtime initialization and the process
  never reaches the runtime timezone parser with an unvalidated file

#### Scenario: Valid TZif source is accepted unchanged

- **WHEN** the resolved timezone source is a `TZif` file with valid magic, sane section counts and
  only `0`/`1` daylight flags
- **THEN** the wrapper marks the source as accepted and keeps using it

### Requirement: Safe fallback when the timezone source is unusable

When the resolved timezone source cannot be read, is not a `TZif` file, is truncated, or carries an
out-of-range daylight flag, the wrapper SHALL substitute a known-good fallback timezone file
instead of letting the runtime parse the bad source.

#### Scenario: Non-TZif file in the resolution chain

- **WHEN** `TZ`, `TZDIR`-relative name, `/etc/timezone` or `/etc/localtime` resolve to a file that
  is not a well-formed `TZif` file
- **THEN** the process starts normally and logs that the fallback timezone was used

#### Scenario: Unreadable timezone location

- **WHEN** the timezone location is a directory or cannot be opened
- **THEN** the wrapper treats it as unusable and starts with the fallback timezone

### Requirement: Local time preserved when the source is valid

When the resolved timezone source is valid, the wrapper SHALL keep timestamps in local time rather
than forcing the fallback.

#### Scenario: Log timestamps follow the host zone

- **WHEN** the host timezone file is valid and the wrapper starts
- **THEN** log timestamps reflect the host's local time

### Requirement: Game process environment unaffected by timezone sanitizing

The wrapper SHALL remove or restore any timezone environment change it made for its own startup in
the environment inherited by the launched game.

#### Scenario: Game inherits the original timezone variables

- **WHEN** the wrapper adjusted `TZ` or `TZDIR` to start safely and then launches the game
- **THEN** the game process receives the original `TZ` and `TZDIR` values, or no `TZ`/`TZDIR` when
  they were originally unset

### Requirement: Guard applied to all wrapper binaries

The timezone guard SHALL be active in every wrapper executable that may run under Steam:
`bgmod`, `bgmod-uninstaller` and `bgmod-splash`.

#### Scenario: Uninstaller and splash start under Steam

- **WHEN** `bgmod-uninstaller` or `bgmod-splash` is launched in the same Steam runtime that breaks
  the timezone parser
- **THEN** both start without a runtime error
