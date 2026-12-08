# Design

## Context

See `proposal.md` for motivation (GitHub issue #487 comment `#7494049420`). Currently:
1. `reshade_tab.pas` renders `FMethodCard` (`TOP_ROW_H = 108`) with three radio + logo slots (`None`, `ReShade`, `vkBasalt`) and no platform subtitles or tooltips. `FConfigCard` already uses `FProxyHintLbl` in its header strip for `"Detected <API> — recommended proxy: ..."`, so any ReShade platform notice must live outside `FProxyHintLbl` to avoid collision.
2. `games_tab.pas:1970` sets `IsNativeLinux := False` for all Steam games during discovery, whereas `game_discovery.pas` provides `InspectGameFolder(ADir, AMaxDepth, out AHasExe, out AIsNativeLinux)` and `FindMainGameExecutable(ADir)`.
3. `overlayunit.pas:10986-10992` (`GetVkBasaltLaunchEnv`) checks only `FNavToolEnabled[1]`, unlike `IsReshadeActive` (`overlayunit.pas:7509-7515`) which checks `FNavToolEnabled[1]`, `MODULE_POSTPROCESSING`, and `SelectedMethod`. Meanwhile, the vkBasalt implicit layer manifest (`optiscaler_update.pas:9406`) honors `DISABLE_VKBASALT=1`.
4. `reshade_tab.pas:1372-1392` (`RefreshStatus`) checks only `GetVkBasaltVersion <> ''`, whereas `home_tab.pas:468-479` (`SetModuleStatus`) checks `IsVkBasaltInstalled` and falls back to `'installed'`.
5. `first_run_dialog.pas:1017-1022` describes `vkBasalt` and `ReShade` without mentioning Native Linux vs Windows/Proton scope.

## Goals / Non-Goals

**Goals:**
- Make platform compatibility immediately visible in the `Method` card, contextual notice strip, tooltips, and First-Run/Modules dialog.
- Warn (non-blocking) when a native Linux game is selected with ReShade active, without false-positiving on dual-platform games that ship a Windows `.exe`.
- Prevent vkBasalt from activating in PasCube/vkcube when `None` or `ReShade` is selected.
- Fix the false-negative `—` / gray dot status for user-space vkBasalt in the Post Processing Software Status card.

**Non-Goals:**
- Implementing Linux-native ReShade (`vkBasalt` already covers native Vulkan post-processing).
- Blocking or disabling the ReShade radio button when a native Linux game is selected (users may force Proton in Steam on dual-platform titles).
- Changing Steam game card discovery badges in `games_tab.pas`.

## Decisions

### 1. Method Card Subtitles & Reflow (`reshade_tab.pas`)
- Increase `TOP_ROW_H` slightly (e.g., from `108` to `118`) and adjust `RadioY` so each slot has room for a centered `TLabel` subtitle (`Font.Size := 8`, muted theme color) directly beneath the logo:
  - `None` → `Disabled`
  - `ReShade` → `Windows / Proton`
  - `vkBasalt` → `Native & Proton`
- Add `Hint` and `ShowHint := True` to each radio and logo image.
- **Alternative considered**: Baking text into PNG assets. Rejected because PNGs don't adapt cleanly to Light/Dark theme text colors or DPI scaling.

### 2. Separate Contextual Notice Strip (`reshade_tab.pas`)
- Add a dedicated `FPlatformNoticePanel` / `FPlatformNoticeLbl` positioned between `FMethodCard` and `FConfigCard`, visible only when `FSelectedMethod = rmReshade`.
- In `ReflowReShadeTab`, allocate its height (~32–36px + `CARD_GAP`) only when `FSelectedMethod = rmReshade`, and hide it in `rmNone` and `rmVkBasalt`.
- **Alternative considered**: Reusing `FProxyHintLbl` inside `FConfigCard`. Rejected because `FProxyHintLbl` is already used to display `"Detected DirectX X — recommended proxy: ..."` in `LoadConfig`.

### 3. Native Linux Game Detection (`reshade_tab.pas`, `game_discovery.pas`)
- In `TReshadeTabHelper.LoadConfig`, when `MainForm.FActiveGameName <> ''` and `MainForm.FActiveGamePath <> ''`:
  - Call `InspectGameFolder(MainForm.FActiveGamePath, 2, HasExe, IsNative)` and verify `FindMainGameExecutable(MainForm.FActiveGamePath) = ''`.
  - Store `FIsNativeLinuxGame := HasExe and IsNative and (WinExePath = '')`.
  - When `FIsNativeLinuxGame` is `True`, style the notice strip with amber/warning colors and text; otherwise use subtle info styling mentioning Windows/Proton & PasCube preview.
- **Alternative considered**: Reading `DiscoveredGames[j].IsNativeLinux`. Rejected because `games_tab.pas:1970` hardcodes `IsNativeLinux := False` for all Steam games.

### 4. PasCube vkBasalt Launch Env Gating (`overlayunit.pas`)
- Add `Tgoverlayform.IsVkBasaltActive: Boolean` mirroring `IsReshadeActive`:
  - Checks `FNavToolEnabled[1]` and `TConfigManager.IsModuleEnabled(MODULE_POSTPROCESSING)`.
  - If `Assigned(FReshadeHelper)`, checks `TReshadeTabHelper(FReshadeHelper).SelectedMethod = rmVkBasalt`.
  - Fallback if `FReshadeHelper` is not yet assigned: reads `GOVERLAY_VKBASALT` from `GetEffectiveConfigDir + 'bgmod.conf'`.
- In `GetVkBasaltLaunchEnv`:
  - If `not IsVkBasaltActive`, return `'ENABLE_VKBASALT=0 DISABLE_VKBASALT=1 '` (matching `MANGOHUD=0 DISABLE_MANGOHUD=1 ` and the vkBasalt layer manifest's `disable_environment`).
  - Otherwise return `GetVkBasaltConfigEnvPrefix + 'ENABLE_VKBASALT=1 '`.

### 5. User-Space vkBasalt Status (`reshade_tab.pas`)
- In `TReshadeTabHelper.RefreshStatus`:
  - Check `VkInstalled := (VkVer <> '') or (Assigned(FForm) and (FForm is Tgoverlayform) and Tgoverlayform(FForm).IsVkBasaltInstalled)`.
  - When `VkInstalled` is `True`, set `FVkStatDot.Brush.Color := CLR_OK`, `FVkStatVerLbl.Caption := IfThen(VkVer <> '', VkVer, 'Installed')`, and `FVkStatVerLbl.Font.Color := CYAN_VER`.

## Risks / Trade-offs

- [Native Linux false positive on non-standard game layouts] → Guarded by requiring `FindMainGameExecutable = ''` and keeping the warning non-blocking so the user can still choose ReShade if forcing Proton.
- [Method card height increase on small screens] → +10px on `TOP_ROW_H` is absorbed by the flexible vertical height of `FShadersCard` / `FVkReshadeCard` inside `FScrollBox`.
- [Existing GUI tests checking `TOP_ROW_H` or `GetVkBasaltLaunchEnv`] → Update/add assertions in `tests/gui/gui_test_cases.pas` and verify full test suite pass.
