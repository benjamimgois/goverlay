# bgmod-launch-wrappers Specification

## Purpose

Defines persistence, validation, and ordered command-prefix injection of custom and predefined game wrapper commands in `bgmod.conf` and the `bgmod` runtime supervisor.

## Requirements

### Requirement: Ordered wrapper persistence with embedded equals support
The system SHALL persist active wrapper commands under `[Wrappers]` and global catalog wrappers under `[CustomWrappers]` in `bgmod.conf` using `command=1` and `command=0` entries, preserving exact entry order and supporting `=` characters inside command arguments.

#### Scenario: Saving wrappers containing equals in flags
- **WHEN** the user enables `systemd-inhibit --what=idle:sleep` and `prime-run` in that order and saves
- **THEN** `[Wrappers]` in `bgmod.conf` stores `systemd-inhibit --what=idle:sleep=1` followed by `prime-run=1` without splitting or corrupting the `--what=idle:sleep` flag.

#### Scenario: Parsing hand-edited wrapper entry without toggle suffix
- **WHEN** `[Wrappers]` in `bgmod.conf` contains a line without a trailing `=0` or `=1` suffix
- **THEN** `bgmod` treats the entire trimmed line as an enabled wrapper command.

### Requirement: Quote-aware wrapper prefix injection order
`bgmod` SHALL split enabled `[Wrappers]` entries using quote-aware argument parsing and prepend them in list order before `game-performance` and the game command when constructing the subprocess argument vector.

#### Scenario: Combining user wrappers with game-performance
- **WHEN** `[Wrappers]` enables `kde-inhibit --notifications --screenSaver` and `game-performance` is enabled in `[Env]`
- **THEN** `bgmod` constructs the execution vector as `kde-inhibit --notifications --screenSaver game-performance <game command> <args>`.

#### Scenario: Wrapper arguments containing quoted strings
- **WHEN** an enabled wrapper entry contains single- or double-quoted arguments with spaces
- **THEN** `bgmod` preserves each quoted substring as a single argument token without literal quote characters.

### Requirement: Wrapper executable validation and graceful skip
Before prepending a wrapper to the game execution vector, `bgmod` SHALL verify that its executable token exists and is executable; if not, `bgmod` SHALL log a warning and skip that wrapper without aborting game launch.

#### Scenario: Missing wrapper binary in PATH
- **WHEN** an enabled entry in `[Wrappers]` references a binary that cannot be found or executed in the current environment
- **THEN** `bgmod` records a warning in `bgmod.log` and launches the game with the remaining valid wrappers.

### Requirement: Predefined wrapper catalog and launcher heuristic recognition
GOverlay SHALL provide always-visible predefined wrapper entries (`gamemoderun`, `game-performance`, `kde-inhibit --notifications --colorCorrect --screenSaver`, `systemd-inhibit --what=idle:sleep`, and `prime-run`), migrate legacy `gamemode`/`game-performance` settings from EnvVars into `[Wrappers]` without duplicating `game-performance`, and recognize common wrappers in `IsKnownWrapper`.

#### Scenario: Resolving game executable behind user-supplied wrappers
- **WHEN** a launcher passes `kde-inhibit --screenSaver` or `obs-gamecapture` on the incoming command line ahead of the game executable
- **THEN** `IsKnownWrapper` skips those wrapper tokens when identifying the target game executable.

#### Scenario: Migrating legacy EnvVars performance wrappers
- **WHEN** an existing `bgmod.conf` has `gamemode=1` in `[Config]` or `game-performance` in `[Env]`
- **THEN** GOverlay loads `gamemoderun` and/or `game-performance` enabled under Wrapper Commands and saves them under `[Wrappers]` without duplicating `game-performance` at launch.
