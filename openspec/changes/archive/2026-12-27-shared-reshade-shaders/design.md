# Design

## Context

See `proposal.md` for motivation. Today:
- `ReShade` stores shaders in `~/.local/share/goverlay/reshade/shaders/` (`reshade_tab.pas` defines `RESHADE_PACKS` with 5 packs, but `CheckAndInstallReShade` only installs `standard` automatically).
- `vkPost` reads from `~/.local/share/goverlay/reshade/shaders/` (`vkpost_tab.pas:GetShadersRootDir`, `overlay_config.pas:SaveVkPostConfig`) but triggers zero shader downloads.
- `vkBasalt` downloads `benjamimgois/reshade-shaders` into `~/.config/vkBasalt/reshade-shaders` (`optiscaler_update.pas:CheckAndInstallVkBasaltShaders`, `configmanager.pas:GetReshadeShadersFolder`, `vkbasalt_tab.pas`, `overlayunit.pas`).

## Goals / Non-Goals

**Goals:**
- Provide the exact same 5-pack ReShade shader collection (`standard`, `sweetfx`, `quint`, `astrayfx`, `prod80`) in one shared directory for `ReShade`, `vkBasalt`, and `vkPost`.
- Trigger automatic download whenever any of `MODULE_RESHADE`, `MODULE_VKBASALT`, or `MODULE_VKPOST` is enabled.
- Ensure `vkBasalt` resolves nested pack shaders and `#include`/texture subdirectories without `**` globs.
- Keep the 5 pack status cards in `reshade_tab.pas` intact.

**Non-Goals:**
- Merging `benjamimgois/reshade-shaders` files into the shared directory (retired in favor of the 5 curated `RESHADE_PACKS` repos).
- Deleting existing user-created legacy `~/.config/vkBasalt/reshade-shaders` during upgrade.

## Decisions

### 1. Central helper `GetSharedReShadeShadersDir`
- Add `GetSharedReShadeShadersDir: string` in `configmanager.pas` (or `TConfigManager.GetSharedReShadeShadersDir`) returning `IncludeTrailingPathDelimiter(GetGOverlayDataDir()) + 'reshade' + PathDelim + 'shaders'`.
- Update `TConfigManager.GetReshadeShadersFolder` to return `GetSharedReShadeShadersDir` when it exists (or always when the legacy `~/.config/vkBasalt/reshade-shaders` folder does not exist), falling back to legacy `~/.config/vkBasalt/reshade-shaders` only if the shared folder is absent and legacy exists.
- Reuse `GetSharedReShadeShadersDir` in `vkpost_tab.pas:GetShadersRootDir` and `overlay_config.pas:SaveVkPostConfig`.

### 2. Shared 5-pack installer `CheckAndInstallSharedReShadeShaders`
- Define `RESHADE_PACKS` metadata (or expose a shared helper/constant in `optiscaler_update.pas`) so `optiscaler_update.pas` does not introduce a circular dependency with `reshade_tab.pas`.
- Implement `AreSharedReShadeShadersInstalled: Boolean` checking that `Shaders/ReShade.fxh`, `Shaders/ReShadeUI.fxh`, and each pack's `CheckFile` exist under `GetSharedReShadeShadersDir`.
- Implement `CheckAndInstallSharedReShadeShaders(AForce: Boolean = False; AOnProgress: TDownloadProgressProc = nil; AFailedFiles: TStrings = nil): Boolean`:
  - Always ensures `standard` (`crosire/reshade-shaders` slim) first so `ReShade.fxh` and `ReShadeUI.fxh` exist.
  - Iterates the remaining 4 packs (`sweetfx`, `quint`, `astrayfx`, `prod80`), skipping any pack whose `CheckFile` already exists when `not AForce`.
  - Downloads each tarball to `GetTempDir`, extracts into `GetSharedReShadeShadersDir` using `InstallReShadeShaderPack` (or shared extraction helper), and deletes the temporary tarball.
  - Logs errors and appends to `AFailedFiles` on failure without aborting remaining packs.
- Wire `CheckAndInstallSharedReShadeShaders` into:
  - `TStartupDownloadThread.Execute` in `overlayunit.pas` whenever `IsModuleEnabled(MODULE_RESHADE) or IsModuleEnabled(MODULE_VKBASALT) or IsModuleEnabled(MODULE_VKPOST)`.
  - `HasMissingMandatoryLibraries` in `optiscaler_update.pas` (checking `not AreSharedReShadeShadersInstalled` when any of the 3 modules is enabled, guarded by `GOVERLAY_TEST <> '1'` where appropriate or consistent with existing test isolation).
  - `CheckAndInstallVkBasaltShaders` delegates directly to `CheckAndInstallSharedReShadeShaders` for backward compatibility with existing callers/tests.

### 3. `vkBasalt` recursive subdirectory expansion in `SaveVkBasaltConfig`
- Add helper `BuildSubdirSearchPath(const ARootDir: string): string` in `overlay_config.pas`:
  - Collects `ARootDir` plus every subdirectory under `ARootDir` recursively (skipping hidden/`.`/`..` dirs) separated by `:`.
- In `SaveVkBasaltConfig`:
  - Resolve `RepoDir` preferring `Settings.BasaltFolder + '/reshade-shaders'` only when it exists and `Settings.BasaltFolder` explicitly contains `reshade-shaders` (preserving unit test isolation when tests seed a temp `BasaltFolder`), otherwise use `GetSharedReShadeShadersDir`.
  - Use `BuildSubdirSearchPath(RepoDir + '/Shaders')` for `reshadeIncludePath` and `BuildSubdirSearchPath(RepoDir + '/Textures')` for `reshadeTexturePath`.
- In `vkbasalt_tab.pas` and `overlayunit.pas`:
  - Scan `Shaders/` recursively when populating `vkBasalt`'s Available Effects list (preserving relative paths under `Shaders/`).
  - Update `vkbasalt_tab.pas`'s shader update/install action to call `CheckAndInstallSharedReShadeShaders(True, ...)` instead of `git clone/pull` of `benjamimgois/reshade-shaders`.

### 4. Keep ReShade tab's 5 pack status cards
- `reshade_tab.pas` continues rendering all 5 cards in `RESHADE_PACKS` pointing at `GetSharedReShadeShadersDir`. Because startup auto-provisions all 5, they will normally show as installed immediately and remain available for per-pack reinstall/update.

### 5. Safe shared uninstallation in `UninstallUserModule`
- Remove `SafeDeleteDir(IncludeTrailingPathDelimiter(GetVkBasaltConfigDir) + 'reshade-shaders')` only for `MODULE_VKBASALT`/`ALL`.
- Delete `GetSharedReShadeShadersDir` only when `AModuleName = 'ALL'` OR when none of `MODULE_RESHADE`, `MODULE_VKBASALT`, and `MODULE_VKPOST` are enabled after removing the target module.

## Risks / Trade-offs

- **Slightly larger initial download**: Downloading all 5 packs once (~10–25 MB total) instead of just `standard` adds a few seconds on first launch, mitigated by per-pack `CheckFile` skipping on subsequent launches.
- **Test isolation in `tests/logic/` and `tests/gui/`**: Existing `vkBasalt` tests seed `<TempBasaltFolder>/reshade-shaders`. Mitigated by `SaveVkBasaltConfig` preferring `<Settings.BasaltFolder>/reshade-shaders` when it exists on disk before falling back to `GetSharedReShadeShadersDir`.
