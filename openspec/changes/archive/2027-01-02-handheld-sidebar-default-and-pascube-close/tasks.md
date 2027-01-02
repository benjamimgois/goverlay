# Tasks

## 1. Handheld sidebar default and persistence

- [x] 1.1 Add `LoadSidebarCollapsedState` / `GetUIStateFilePath` / `SaveSidebarState` helpers in `configmanager.pas` with handheld default fallback and valid saved-state override
- [x] 1.2 Update `sidebar_nav.pas` first-run default to use `IsHandheldOrAPU`, preserve explicit user toggle via shared save helper, and keep desktop expanded default
- [x] 1.3 Add logic tests for handheld/desktop first-run defaults, saved expanded/collapsed overrides, and save/load round trip

## 2. PasCube on-screen Close button

- [x] 2.1 Add always-visible PasCube `CLOSE` button drawing across all phases with hover/press styling and non-overlapping top-left placement
- [x] 2.2 Add pointer hit testing, press/release cancel semantics, and `pvApplication.Terminate` on click without triggering cube drag or slide actions
- [x] 2.3 Build `pascube` and verify clean compilation

## 3. Verification

- [x] 3.1 Run `make test-logic` and `make test-gui`; record the unrelated pre-existing `mangohud-server` discovery failure and the known `test-tzguard` baseline
- [x] 3.2 Manually validate on Steam Deck Game Mode: first launch sidebar collapsed, user expansion persists, and PasCube Close button is visible and clickable on idle/benchmark/results screens
