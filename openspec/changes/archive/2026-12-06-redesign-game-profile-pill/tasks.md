# Tasks

## 1. Segmented Pill Component (`profile_pill.pas`)

- [x] 1.1 Create `profile_pill.pas` implementing `TGameProfilePill` and `TGameProfilePillState = (psGlobal, psCustom, psPausedCustom)` modeled on `floating_dock.pas` (`Tag = 9999`, `QPainterAntialiasing`, Dark/Light emerald palettes, hover/pressed states, tooltips, and `PerformGlobalClick`/`PerformCustomClick` test helpers); verify `profile_pill.pas` compiles cleanly.
- [x] 1.2 Register `profile_pill.pas` in `goverlay.lpi` and add `profile_pill` to `overlayunit.pas` `uses` clause; verify `lazbuild goverlay.lpi` succeeds without unit-not-found errors.

## 2. Main Form Integration (`overlayunit.pas`)

- [x] 2.1 Replace `FGameProfileStatusPanel`, `FGameProfileStatusLbl`, and `FUseGlobalBtn` on `Tgoverlayform` with `FGameProfilePill: TGameProfilePill`, instantiate it in `InitFloatingDock`, and free it in `Destroy`; verify clean build with no leftover references.
- [x] 2.2 Implement `Tgoverlayform.UseCustomProfileClick` to resume a paused custom profile (`ENABLED=1` when `bgmod.conf` exists, without overwriting saved files) or clone Global when unconfigured, and wire `OnSelectGlobal` / `OnSelectCustom` on `FGameProfilePill`; verify both transitions update `games.index`, card badge, and active UI/Preview.
- [x] 2.3 Update `Tgoverlayform.UpdateGameProfileStatusUI` to compute `psGlobal` / `psPausedCustom` / `psCustom`, hide the pill on `FHomeTabSheet` in addition to `gamesTabSheet`, and call `FGameProfilePill.RefreshTheme` inside `themeMenuItemClick` (and after startup theme load); verify visibility and theme refresh behavior.

## 3. Automated GUI Tests & Verification (`tests/gui/gui_test_cases.pas`)

- [x] 3.1 Update the existing auto-promotion GUI test (`tests/gui/gui_test_cases.pas`) to assert against `FGameProfilePill` state and `PerformGlobalClick`, and add GUI test cases for resuming a paused custom profile without overwriting `MangoHud.conf`, promoting from Global via `PerformCustomClick`, hiding on `gamesTabSheet` and `FHomeTabSheet`, and surviving `ToggleTheme` / `RefreshTheme`; verify all new assertions pass.
- [x] 3.2 Run full `lazbuild` and the logic + GUI test suites to verify zero regressions across the project.
