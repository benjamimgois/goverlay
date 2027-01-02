# Tasks

## 1. Theme application cache

- [x] 1.1 Add a global theme revision in `themeunit.pas` and cache `(applied, mode, revision)` per tab in MangoHud Visual/Performance/Metrics/Extras, vkBasalt, and ReShade theme updaters; verify repeated updates skip and `ApplyTheme`/mode changes invalidate via GUI test
- [x] 1.2 Preserve non-theme show work (toggle/pill synchronization, status/banner updates) outside skipped theme blocks; verify existing GUI tests pass

## 2. Batched tab visibility updates

- [x] 2.1 Add batched visibility/page-update helpers using alignment and Qt update suppression, and wrap sidebar section visibility blocks in try/finally; verify final visible tab sets and active pages remain correct across section switches with a GUI test

## 3. Verification and delivery

- [x] 3.1 Run `make test-logic`, `make test-gui`, and `openspec validate optimize-tab-styling-and-visibility --strict` with zero failures/errors; note any unrelated pre-existing `test-tzguard` failure
- [x] 3.2 Rebuild and deploy updated AppImage to Steam Deck for manual Game Mode validation; confirm navigation remains responsive and same-tab revisits feel instant

## Workflow follow-up

- Archive the change and commit/push after manual validation.
