# Tasks

## 1. Hub Scaffolding & View Switching

- [x] 1.1 Create `game_hub.pas` defining `TGameHubHelper` and wire `FGameHubHelper` lifecycle into `Tgoverlayform` (`overlayunit.pas`), registering `game_hub.pas` in the project file so it compiles cleanly.
- [x] 1.2 Host `FGameHubPanel` inside `gamesTabSheet` alongside `FGamesScrollBox` and implement `ShowGameHub`, `ShowGlobalHub`, and `HideHub` (back to library) toggling `Visible` in-place without destroying `FCardPanels`; verify `← Back to library` returns instantaneously.
- [x] 1.3 Update `TGamesTabHelper.GameCardClick` (`games_tab.pas`) to keep computing `FLaunchCommand` and syncing active config paths, and open the Game Profile Hub instead of calling `mangohudLabelClick(nil)`.

## 2. Hero Banner Pipeline

- [x] 2.1 Load bundled Global artwork (`data/steam_grid/hero.png` and `data/steam_grid/cover.png`) in Global mode and verify high-contrast overlay rendering in both dark and light themes.
- [x] 2.2 Implement Steam hero lookup (`library_hero.jpg` in local Steam `appcache/librarycache/` paths, then Goverlay hero cache, then async `THeroDownloadThread` from Steam CDN guarded by `FHeroLoadGen`) and verify stale downloads are ignored on rapid game switching.
- [x] 2.3 Implement fast cover-derived blurred hero fallback (downscale cover to 160x90, 2-pass box blur, upscale with dark horizontal/vertical gradients) for non-Steam games and missing Steam heroes; verify contrast and near-instant render time.

## 3. Granular Tool Summary Rows & Quick Toggles

- [x] 3.1 Implement safe summary readers for MangoHud (Classic/Next), vkNemu, Upscaler (OptiScaler / DLSS Enabler / HelixSR), Frame Generation (LSFG-VK / MAKO / AFMF), ReShade, vkBasalt / vkPost / vkSumi, and Environment Variables / Proton; verify missing/malformed config files fall back cleanly.
- [x] 3.2 Build the grouped Hub row layout respecting `TConfigManager` (`SECTION_MODULES`) visibility and `themeunit` colors, with a quick toggle switch and clickable row body.
- [x] 3.3 Implement granular toggle persistence directly to `bgmod.conf` flags (`GOVERLAY_MANGOHUD`, `vknemu_enabled`, `GOVERLAY_OPTISCALER`, `GOVERLAY_LOSSLESS`, `GOVERLAY_RESHADE`, `GOVERLAY_VKBASALT`/`GOVERLAY_VKPOST`, `GOVERLAY_TWEAKS`), followed by `LoadGameToggleStates`, `UpdateGameCardBadge`, and `FLaunchCommand` recomputation without navigating away from the Hub.
- [x] 3.4 Implement automatic profile promotion on quick toggle: when `FActiveGameName <> ''` and `not IsGameProfileEnabled(GameCfgDir)`, clone/create the game's custom profile before applying the toggled flag and refresh the Hub status badge to indicate a custom profile.

## 4. Direct Tool Navigation & Sidebar Entry Points

- [x] 4.1 Wire each Hub row body click to navigate directly to the corresponding configuration tab or sub-tab (`MangoHud` + tab visibility restoration, `vkNemu`, `OptiScaler`, `Lossless Scaling / Frame Gen`, `ReShade`, `vkBasalt`/`vkPost`/`vkSumi`, `Tweaks / EnvVars`) in the active context.
- [x] 4.2 Add hit-testing on the top-left Goverlay logo area of `goverlayPaintBox` and `OnClick` on `FNavSmallIcon` (collapsed mode) to clear `FActiveGameName`, call `LoadGlobalThumb`, and open `ShowGlobalHub`.
- [x] 4.3 Add hit-testing on the bottom active-context thumbnail in `goverlayPaintBox` to jump back to the Profile Hub for the active context (game or Global).

## 5. Right-Hand Details & Actions Panel

- [x] 5.1 Build Game mode sidebar panel displaying source/AppID, install path with `Open Folder`, Proton/Wine prefix with `Open Prefix`, installed mods/DLLs status with `Uninstall Mods`, active launch command with `Copy`, and profile actions (`Clone Global` / `Revert to Global`).
- [x] 5.2 Build Global mode sidebar panel displaying scope description, global launch command with `Copy`, config directory with `Open Config Folder`, and count of customized games.

## 6. Entrance Animation, i18n & Responsive Layout

- [x] 6.1 Trigger `TriggerTabEntranceAnimation` / `FTabAnimator.StartForTab` when revealing the Hub view in either Game or Global mode.
- [x] 6.2 Add all new Hub UI strings to `goverlay_strings.pas` (and corresponding i18n keys under `languages/`).
- [x] 6.3 Wire responsive resize/reflow on `FGameHubPanel` so hero banner, tool rows, and right sidebar stack cleanly on narrower window widths.

## 7. Integration Verification

- [x] 7.1 Build Goverlay (`make` / `lazbuild`) and confirm zero compilation errors or new warnings in `game_hub.pas`, `games_tab.pas`, `overlayunit.pas`, and `sidebar_nav.pas`.
- [x] 7.2 Manually verify end-to-end flows: game card click -> Game Hub -> `< Back to library` instant return; top-left Goverlay logo click -> Global Hub; auto-promotion on quick toggle; direct row click to MangoHud/OptiScaler/ReShade/Tweaks; in-place card badge sync; and launch command copy/Finish dialog sync.
