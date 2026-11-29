# bgmod-launch-hooks Specification

## Purpose

Defines persistence and lifecycle execution of ordered pre-launch and post-launch commands around the supervised game process in `bgmod.conf` and `bgmod`.

## Requirements

### Requirement: Ordered pre-launch and post-launch command persistence
The system SHALL persist active hook commands under `[PreLaunch]` and `[PostLaunch]` and global catalog hooks under `[CustomPreLaunch]` and `[CustomPostLaunch]` in `bgmod.conf` using `command=1` and `command=0` entries, preserving exact order and embedded `=` characters.

#### Scenario: Persisting pre-launch and post-launch hook commands
- **WHEN** the user configures `echo pre=1` in Pre-Launch and `echo post=0` in Post-Launch and saves
- **THEN** `bgmod.conf` writes `echo pre=1=1` under `[PreLaunch]` and `echo post=0=1` under `[PostLaunch]` in insertion/reordered order.

### Requirement: Sequential hook execution around game lifecycle
`bgmod` SHALL run enabled `[PreLaunch]` commands sequentially before forking the game process and enabled `[PostLaunch]` commands sequentially after waiting for the game process to exit, including when the game crashes or terminates by signal.

#### Scenario: Normal game session lifecycle
- **WHEN** `bgmod` launches a game with enabled `[PreLaunch]` and `[PostLaunch]` commands
- **THEN** all `[PreLaunch]` commands finish before the game starts, and all `[PostLaunch]` commands run after the game exits.

#### Scenario: Game exits abnormally via signal
- **WHEN** the supervised game process terminates with a fatal signal
- **THEN** `bgmod` still executes all enabled `[PostLaunch]` commands before exiting with the game's exit status.

### Requirement: Clean-environment shell execution with bounded timeout and logging
`bgmod` SHALL execute each hook command via `/bin/sh -c` using the original `bgmod` environment (prior to game `LD_PRELOAD` and `[Env]` injection), isolated in its own process group with a 15-second timeout, logging command output and exit status without blocking game launch on error.

#### Scenario: Hook runs without game overlay environment variables
- **WHEN** `[Env]` or GOverlay injects `LD_PRELOAD`, `MANGOHUD`, or `ENABLE_VKBASALT` for the game
- **THEN** `[PreLaunch]` and `[PostLaunch]` commands execute without those game-injected environment modifications.

#### Scenario: Failing or timed-out pre-launch command
- **WHEN** a `[PreLaunch]` command exits with a non-zero status or exceeds the 15-second timeout
- **THEN** `bgmod` terminates the hook's process group on timeout, logs the failure in `bgmod.log`, and proceeds to launch the game.
