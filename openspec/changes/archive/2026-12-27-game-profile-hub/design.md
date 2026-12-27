# Design

## Context

See [proposal.md](proposal.md) for motivation and scope.

In the current codebase:
- `games_tab.pas` (`TGamesTabHelper.GameCardClick`, lines 3544–3665) populates `FActiveGameName`, `FActiveGameAppId`, `FActiveGamePath`, `FActiveGameIsNonSteam`, updates the sidebar thumbnail (`ShowGameThumb`), calls `LoadGameToggleStates`, refreshes `FOptiscalerUpdate`, calls `SyncActiveConfigFilePaths`, recomputes `FLaunchCommand`, and immediately calls `mangohudLabelClick(nil)`.
- `games_tab.pas` builds the game card grid inside `FGamesScrollBox`, whose parent is `gamesTabSheet` (`games_tab.pas:1996`).
- `sidebar_nav.pas` (`GetGameToolEnabled` / `SetGameToolEnabled`, lines 731–810) exposes 4 aggregate sidebar toggles backed by individual flags inside `bgmod.conf`:
  - `[0] MangoHud`: `GOVERLAY_MANGOHUD` (plus `vknemu_enabled` inside the MangoHud/vkNemu config)
  - `[1] Post-Processing`: `GOVERLAY_RESHADE`, `GOVERLAY_VKBASALT`, `GOVERLAY_VKPOST`
  - `[2] Upscalers`: `GOVERLAY_OPTISCALER`, `GOVERLAY_LOSSLESS`
  - `[3] Tweaks`: `GOVERLAY_TWEAKS`
- Goverlay already ships `data/steam_grid/hero.png` and `data/steam_grid/cover.png`.
- Existing UI convention (`AGENTS.md`): every new tab or sub-tab must trigger `TriggerTabEntranceAnimation` / `FTabAnimator.StartForTab`.

## Goals / Non-Goals

**Goals:**
- Provide a single, modular Profile Hub unit (`game_hub.pas` / `TGameHubHelper`) that renders both Game and Global profile summaries.
- Preserve instantaneous return to the Games library grid by keeping `FGamesScrollBox` and `FCardPanels` alive in memory.
- Keep Hub toggles directly bound to individual `bgmod.conf` flags while automatically synchronizing the 4 aggregate sidebar indicators and the game card badge.
- Handle hero artwork resolution asynchronously for Steam games with a fast blurred-cover fallback for non-Steam games or missing assets.
- Respect `themeunit` light/dark contrast, `SECTION_MODULES` visibility, and `goverlay_strings.pas` / i18n.

**Non-Goals:**
- Changing the on-disk format of `bgmod.conf`, per-game config folders, or `games.index`.
- Rebuilding or redesigning the existing individual tool configuration tabs (MangoHud, ReShade, OptiScaler, Lossless Scaling, Tweaks).
- Adding a separate `TTabSheet` in `goverlayPageControl` solely for the Hub.

## Decisions

### 1. Host the Hub inside `gamesTabSheet` alongside `FGamesScrollBox`
Create `FGameHubPanel` (a `TScrollBox` with vertical auto-scroll and custom layout reflow) parented to `gamesTabSheet`. Toggling between the library grid and the Profile Hub simply flips `FGamesScrollBox.Visible` and `FGameHubPanel.Visible`.
- **Rationale**: Keeps `games_tab.pas` card panels untouched in memory so `← Back to library` is instantaneous and matches Option A (sub-view inside Games).
- **Alternative considered**: Adding a dedicated hidden `TTabSheet` for the Hub. Rejected because it complicates `goverlayPageControl` tab-visibility rules across all sidebar click handlers.

### 2. Extract Hub logic into a new unit `game_hub.pas` (`TGameHubHelper`)
Mirror the existing helper architecture (`games_tab.pas`, `home_tab.pas`, `optiscaler_tab.pas`, `lossless_scaling_tab.pas`, `sidebar_nav.pas`). `Tgoverlayform` holds `FGameHubHelper` and delegates show/refresh/toggle/resize calls.
- **Rationale**: Avoids bloating `games_tab.pas` (already 5,600+ lines) or `overlayunit.pas` (13,000+ lines).

### 3. Hero Banner Pipeline with Generation Guard and Fast Blur Fallback
- **Global mode**: Load `GetAppBaseDir + 'data/steam_grid/hero.png'` and `cover.png`.
- **Steam game**:
  1. Check local Steam cache paths (`~/.local/share/Steam/appcache/librarycache/<AppID>_library_hero.jpg`, `~/.steam/steam/...`, Flatpak Steam path).
  2. Check Goverlay cache dir (`GetGoverlayCacheDir + 'heroes/' + AppID + '.jpg'`).
  3. If missing, spawn a lightweight `THeroDownloadThread` using a monotonically increasing `FHeroLoadGen` counter. When complete, verify `ThreadGen = FHeroLoadGen` before painting onto the hero banner.
- **Fallback (non-Steam or missing hero)**: Scale-crop the card's existing cover `TBitmap` to a small working buffer (e.g., 160x90), apply a fast 2-pass box blur, upscale onto the hero canvas, and draw horizontal + vertical dark gradient overlays so title/badge contrast stays high.
- **Rationale**: Instant render with zero UI freeze, no stale image races on fast game switching, and box blur on a 160x90 buffer finishes in a few milliseconds.

### 4. Broken-Down Tool Rows Mapped Directly to Underlying Config Flags
Each Hub row maps to its real config flag and reads a live one-line summary:
| Section | Row | Flag / Config Source | Navigation Target |
|---|---|---|---|
| Monitoring & Frame Limiting | MangoHud | `GOVERLAY_MANGOHUD` (+ `MangoHud.conf` / `MangoHud.yml`) | `mangohudLabelClick(nil)` |
| Monitoring & Frame Limiting | vkNemu | `vknemu_enabled` (vkNemu config) | `mangohudLabelClick(nil)` + vkNemu sub-tab/panel |
| Upscaling & Frame Generation | Upscaler | `GOVERLAY_OPTISCALER` (+ `UPSCALER_TYPE`, `OptiScaler.ini`) | `optiscalerLabelClick(nil)` + `optiscalerTabSheet` |
| Upscaling & Frame Generation | Frame Generation | `GOVERLAY_LOSSLESS` (+ `INTERPOLATION_METHOD`) | `optiscalerLabelClick(nil)` + `losslessScalingTabSheet` |
| Post-Processing | ReShade | `GOVERLAY_RESHADE` (active preset/shaders) | `vkbasaltLabelClick(nil)` + `reshadeTabSheet` |
| Post-Processing | vkBasalt / vkPost / vkSumi | `GOVERLAY_VKBASALT` / `GOVERLAY_VKPOST` | `vkbasaltLabelClick(nil)` + `vkbasaltTabSheet` / `vksumiTabSheet` |
| System & Environment | EnvVars & Proton | `GOVERLAY_TWEAKS` (+ active envvars count) | `tweaksLabelClick(nil)` + `tweaksTabSheet` |

Disabled modules from `TConfigManager` (`SECTION_MODULES`) hide their corresponding rows.
- **Rationale**: Eliminates redundancy with the 4 aggregate sidebar toggles while reusing the exact flags already stored in `bgmod.conf`.

### 5. Auto-Promotion on Quick Toggle
Before writing a toggled flag in Game mode (`FActiveGameName <> ''`), check `IsGameProfileEnabled(GameCfgDir)`. If `False`, promote the game by calling `CloneGlobalConfigToGame(FActiveGameName, FActiveGamePath)` (or initializing its identity file and `bgmod.conf`), then apply the toggled flag. Afterwards call:
1. `LoadGameToggleStates` (syncs sidebar indicators)
2. `TGamesTabHelper(FGamesHelper).UpdateGameCardBadge(FActiveGameName)` (in-place card badge sync)
3. Recompute `FLaunchCommand` and refresh Hub row summary + status badge.
- **Rationale**: Users get immediate, predictable feedback without having to hunt for a separate "Enable Custom Profile" button.

### 6. Top-Left Logo & Bottom Thumbnail Navigation
- Add hit-testing in `goverlayPaintBox` for the top-left logo rectangle (and wire `FNavSmallIcon.OnClick` for the collapsed sidebar state) to clear `FActiveGameName`, call `LoadGlobalThumb`, and invoke `TGameHubHelper.ShowGlobalHub`.
- Add hit-testing on the bottom active-context thumbnail in `goverlayPaintBox` to jump back to the Profile Hub for the current context (`ShowGameHub` if `FActiveGameName <> ''`, otherwise `ShowGlobalHub`).

## Risks / Trade-offs

- **[Risk] Async hero download races when user switches games rapidly** → **Mitigation**: Guard UI image assignment with `FHeroLoadGen: PtrInt` checked on the main thread via `Queue`/`Synchronize`.
- **[Risk] Summary readers drifting from actual tool configs if files are missing or malformed** → **Mitigation**: Wrap INI/YAML reads in safe helpers returning concise fallback strings (e.g., "Enabled" / "Disabled" / "Default preset").
- **[Risk] Auto-promotion unexpectedly creating a profile when user only meant to browse** → **Mitigation**: Only promote on explicit quick-toggle interaction; merely opening a game card still never creates or enables a profile (preserving existing `RefreshGameProfileIdentity` behavior).
- **[Risk] Blur fallback performance on large covers** → **Mitigation**: Downscale to a small buffer (160x90) before running box blur, then stretch-draw into the hero panel.
