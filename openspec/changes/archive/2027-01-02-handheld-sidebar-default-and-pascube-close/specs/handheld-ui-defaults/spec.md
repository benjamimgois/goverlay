# handheld-ui-defaults Specification

## Purpose

Defines first-run navigation sidebar defaults on handheld/Steam Deck sessions and persistence of explicit user sidebar choices.

## ADDED Requirements

### Requirement: Handheld first-run sidebar auto-collapse
On a first run with no saved sidebar preference, Goverlay SHALL start with the left navigation sidebar collapsed when running on a handheld or Steam Deck session, while desktop sessions SHALL start expanded.

#### Scenario: First run on Steam Deck or handheld
- **WHEN** Goverlay starts on a handheld/Steam Deck session and no `ui_state` preference exists
- **THEN** the navigation sidebar starts collapsed

#### Scenario: First run on desktop
- **WHEN** Goverlay starts on a desktop session and no `ui_state` preference exists
- **THEN** the navigation sidebar starts expanded

### Requirement: Persisted sidebar user choice overrides handheld default
The system SHALL persist every explicit user sidebar expand/collapse toggle and SHALL honor the saved choice on later launches regardless of handheld detection.

#### Scenario: Handheld user expands sidebar
- **WHEN** the user expands the collapsed sidebar on a handheld session and later restarts Goverlay
- **THEN** the sidebar remains expanded

#### Scenario: Desktop user collapses sidebar
- **WHEN** the user collapses the sidebar on a desktop session and later restarts Goverlay
- **THEN** the sidebar remains collapsed

#### Scenario: Missing or malformed state file
- **WHEN** no `ui_state` file exists or its first line is not `0` or `1`
- **THEN** the sidebar falls back to the handheld-aware first-run default
