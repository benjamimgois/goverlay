# bgmod-launcher-resolution Specification

## Purpose
Provides reliable, case-insensitive game launcher target executable resolution and correct Wine DLL override environment variable formatting in `bgmod` and `bgmod-uninstaller`.

## Requirements

### Requirement: Case-insensitive launcher substitution
The `bgmod` and `bgmod-uninstaller` executables SHALL evaluate launcher substitution rules case-insensitively for both the game identifier key and the launcher executable filename.

#### Scenario: Launching game with lowercase launcher binary name
- **WHEN** a game is launched via an external store or runner (such as Epic Games or Heroic) where the launcher executable has different casing than the rule definition (e.g., `redprelauncher.exe` vs `REDprelauncher.exe`)
- **AND** a matching launcher rule exists in `bgmod.conf` or the built-in launcher defaults
- **THEN** `ResolveGameDirectory` matches the launcher argument case-insensitively, substitutes the target executable path, and resolves `GameDir` to the actual game binary directory.

#### Scenario: Parity in bgmod-uninstaller
- **WHEN** `bgmod-uninstaller` executes for a game launched via a lowercase launcher executable
- **THEN** `bgmod-uninstaller` matches the launcher rule case-insensitively and targets the correct game binary directory for uninstallation and cleanup.

### Requirement: Semicolon delimiter for Wine DLL overrides
The `bgmod` wrapper SHALL format multiple entries in the `WINEDLLOVERRIDES` environment variable using a semicolon (`;`) delimiter, adhering strictly to Wine's configuration syntax.

#### Scenario: Appending ReShade override to existing overrides
- **WHEN** `bgmod` prepares the environment for a Wine game and `WINEDLLOVERRIDES` already contains an override (such as `d3dcompiler_47=n,b`)
- **AND** ReShade is configured with a proxy DLL (such as `dxgi.dll`)
- **THEN** `bgmod` sets `WINEDLLOVERRIDES` to `d3dcompiler_47=n,b;dxgi=n,b` using a semicolon as the delimiter.

#### Scenario: OptiScaler and ReShade coexisting with distinct overrides
- **WHEN** both OptiScaler (e.g. `version.dll`) and ReShade (e.g. `dxgi.dll`) are active in a Wine game
- **THEN** `WINEDLLOVERRIDES` separates the overrides with semicolons (e.g. `version=n,b;dxgi=n,b`), allowing Wine to recognize and load each DLL independently.

### Requirement: Merging custom launcher rules with built-in defaults
The `bgmod` and `bgmod-uninstaller` executables SHALL merge custom entries from the `[Launchers]` section of `bgmod.conf` with the built-in default launcher replacement rules, evaluating custom rules first while preserving built-in rules for remaining games.

#### Scenario: Custom launcher rule present alongside built-in games
- **WHEN** `bgmod.conf` defines a `[Launchers]` section containing a custom game rule
- **AND** the user launches a different game covered by the built-in default launcher list (e.g., `Cyberpunk 2077` with `REDprelauncher.exe`)
- **THEN** `bgmod` evaluates the custom rule first and still applies the built-in default rule for `Cyberpunk 2077`.

### Requirement: Heuristic launcher and real game executable detection
When no explicit `[Launchers]` rule matches the command-line `.exe` argument, `bgmod` and `bgmod-uninstaller` SHALL evaluate whether the incoming `.exe` is a launcher/bootstrapper or whether a higher-scoring game executable exists within the game installation root, and resolve `GameDir` and `TargetExeName` to the highest-scoring game executable.

#### Scenario: Unity game launched via Paradox or sub-directory launcher (e.g. Cities: Skylines II)
- **WHEN** a game is launched with a command-line argument pointing to a launcher executable (such as `Launcher/dowser.exe` or `Paradox Launcher.exe`)
- **AND** the game installation root (resolved via `STEAM_COMPAT_INSTALL_PATH` or parent directory inference) contains a Unity game executable accompanied by `UnityPlayer.dll` (or `GameAssembly.dll`) and a matching `<ExeName>_Data` folder
- **THEN** `bgmod` and `bgmod-uninstaller` reject the launcher executable and resolve `GameDir` and `TargetExeName` to the Unity game executable and its directory.

#### Scenario: Unreal Engine game launched via a launcher subfolder
- **WHEN** a game is launched via an executable inside a launcher subfolder (such as `Launcher/FuncomLauncher.exe`)
- **AND** the game installation root contains an Unreal Engine shipping executable under `<Project>/Binaries/Win64/`
- **THEN** `bgmod` and `bgmod-uninstaller` climb to the installation root, detect the Unreal Engine shipping binary, and resolve `GameDir` and `TargetExeName` to `<Project>/Binaries/Win64/` and its shipping `.exe`.

#### Scenario: Candidate scoring prioritizes directory with native upscaler DLLs and 3D PE imports
- **WHEN** an installation root contains both a bootstrapper/launcher executable (or CEF/Qt launcher with `libcef.dll` / `Qt5Core.dll` / `Qt6Core.dll`) and a game executable in a subdirectory (such as `bin/`, `bin/x64/`, `Retail/`, or `binaries/`)
- **AND** the game executable imports 3D graphics APIs (`d3d12.dll`, `d3d11.dll`, `dxgi.dll`, `d3d9.dll`, or `opengl32.dll`) or shares its directory with native upscaler DLLs (`nvngx_dlss*.dll`, `libxess*.dll`, `amd_fidelityfx_*.dll`, `sl.interposer.dll`)
- **THEN** the candidate scoring system selects the 3D game executable directory over the launcher directory.

#### Scenario: Direct game executable without launcher remains unchanged
- **WHEN** a game is launched directly with its real game `.exe` (not a launcher, and no higher-scoring candidate exists in the installation tree)
- **THEN** `bgmod` and `bgmod-uninstaller` keep the original executable's directory and filename.

### Requirement: Deep nested Unreal Engine and WebView2 launcher heuristic calibration
The executable detection heuristic in both Goverlay (`pe_utils`) and `bgmod` / `bgmod-uninstaller` SHALL scan up to 6 directory levels below the installation root (skipping non-executable engine/anti-cheat subtrees) and penalize WebView2/Electron launcher directories so deeply nested Unreal Engine executables resolve reliably.

#### Scenario: Depth-5 Unreal Engine game launched from root wrapper or launcher
- **WHEN** a game installation root contains a root-level launcher executable and a real Unreal Engine executable nested 5 levels deep (e.g. `<Root>/<GameSubdir>/<Project>/Binaries/Win64/<Game>-Win64-Shipping.exe`)
- **THEN** both `ResolveRealGameExecutable` / `FindMainGameExecutable` and `bgmod` / `bgmod-uninstaller` locate the shipping executable and resolve `GameDir` to `<Root>/<GameSubdir>/<Project>/Binaries/Win64/`

#### Scenario: WebView2 or Electron launcher without "launcher" in filename
- **WHEN** an initial executable shares its directory with `WebView2Loader.dll` or `icudtl.dat`/`resources.pak` (without engine or upscaler signatures) and a 3D game executable exists in a subdirectory
- **THEN** the heuristic penalizes the WebView2/Electron executable and selects the real 3D game executable directory

### Requirement: Steam library root anchoring and launcher-evidence parent climb
When inferring the game installation root for heuristic executable discovery without an explicit `STEAM_COMPAT_INSTALL_PATH` environment variable, `bgmod` and `bgmod-uninstaller` SHALL anchor Steam library paths at `/steamapps/common/<GameFolder>` and, for non-Steam paths where the initial executable exhibits launcher evidence, SHALL climb one parent directory level unless that parent is a generic game library container directory.

#### Scenario: Steam game launched from custom launcher folder without STEAM_COMPAT_INSTALL_PATH
- **WHEN** a Steam game is launched via an executable inside a custom-named subfolder (e.g. `.../steamapps/common/Neverness To Everness/NTEGlobal/NTEGlobalLauncher.exe`) and `STEAM_COMPAT_INSTALL_PATH` is unset
- **THEN** root inference anchors the installation root at `.../steamapps/common/Neverness To Everness` and resolves `Client/WindowsNoEditor/HT/Binaries/Win64/HTGame.exe`

#### Scenario: Non-Steam game launched from custom-named launcher folder climbs one level
- **WHEN** a non-Steam game is launched via an executable with launcher evidence inside a custom-named subfolder (e.g. `/mnt/Games/SomeGame/StudioGlobal/GameLauncher.exe` accompanied by `libcef.dll`)
- **THEN** root inference climbs one level to `/mnt/Games/SomeGame` and resolves the real 3D game executable inside that installation tree

#### Scenario: Generic library container safety guard prevents over-climbing
- **WHEN** a non-Steam game launcher sits directly inside the game root under a generic library container (e.g. `/mnt/Games/SomeGame/Launcher.exe`, or under `common`, `Heroic`, `Lutris`, `$HOME`, or `/`)
- **THEN** root inference stops at `/mnt/Games/SomeGame` and SHALL NOT climb into `/mnt/Games` or any generic container directory

### Requirement: Self-poisoning immunity for Goverlay-managed directories
Candidate directories containing Goverlay's own deployment marker (`goverlay.vars`) SHALL NOT be awarded the native upscaler DLL bonus during heuristic scoring, preventing previously misdetected Goverlay installations from outranking the real game binary on subsequent launches.

#### Scenario: Previously misdetected directory with goverlay.vars and copied upscaler DLLs
- **WHEN** a non-game directory (such as `NTEGlobal/i18n/`) contains `goverlay.vars` alongside Goverlay-copied upscaler DLLs (`nvngx_dlss.dll`, `libxess.dll`, `amd_fidelityfx_upscaler_dx12.dll`)
- **THEN** the candidate scorer withholds the native upscaler bonus for that directory so the real game executable (e.g. `HTGame.exe`) wins resolution

### Requirement: Non-game directory/helper pruning and 3D evidence threshold
Heuristic executable discovery SHALL prune localization, anti-cheat, and redistributable subtrees, ignore crash/web/login/anti-cheat helper executables, withhold Unreal Engine game bonuses from non-shipping binaries inside `Engine/Binaries/`, remove free positive scoring for tiny non-3D/non-engine executables, and require a minimum confidence score of 25 before redirecting away from the initial executable.

#### Scenario: Localization, anti-cheat, redistributable folders and helper binaries excluded
- **WHEN** a game installation tree contains directories named `i18n`, `l10n`, `locale`, `locales`, `localization`, `translation`, `translations`, `anticheatexpert`, `extras`, or `redist`, or executables matching `crashclientreporter`, `crashcapture`, `epicwebhelper`, `unrealcefsubprocess`, `loginhelper`, `errrep`, `webbooster`, `ace-service`, or `ace-setup`
- **THEN** directory scanning skips those subtrees and candidate scoring ignores those helper executables

#### Scenario: Unreal Engine non-shipping binary inside Engine/Binaries/ penalized
- **WHEN** an executable without `-shipping` in its filename resides under an `Engine/Binaries/` path
- **THEN** candidate scoring does not grant the Unreal Engine shipping bonus and applies a penalty instead

#### Scenario: Tiny non-3D executable cannot win redirection without 3D or engine evidence
- **WHEN** an executable smaller than 512 KB lacks 3D graphics API imports, engine signatures, and native upscaler DLLs
- **THEN** candidate scoring does not award a free positive file-size bonus, and redirection occurs only when the best candidate reaches a score of at least 25

### Requirement: Silent CUSTOM_GAME_DIR override in bgmod.conf
Both `bgmod` and `bgmod-uninstaller` SHALL honor an optional `CUSTOM_GAME_DIR` key under `[Config]` in `bgmod.conf` with highest precedence over `[Launchers]` rules, heuristic detection, and Unreal Engine subfolder post-processing, without modifying or overwriting `CUSTOM_GAME_DIR`.

#### Scenario: Valid CUSTOM_GAME_DIR overrides automatic resolution and is preserved
- **WHEN** `bgmod.conf` defines `[Config] CUSTOM_GAME_DIR` pointing to an existing directory
- **THEN** `bgmod` and `bgmod-uninstaller` set `GameDir` to that directory (skipping `[Launchers]`, heuristics, and `FindUEShippingExe`), resolve `TargetExeName` from the highest-scoring direct `.exe` in that directory (falling back to cached `TARGET_EXE` or the CLI `.exe` basename), and leave `CUSTOM_GAME_DIR` untouched when caching `GAME_DIR` and `TARGET_EXE`

#### Scenario: CUSTOM_GAME_DIR expands leading tilde home path
- **WHEN** `CUSTOM_GAME_DIR` starts with `~/`
- **THEN** `bgmod` and `bgmod-uninstaller` expand `~/` using `$HOME` before checking directory existence

#### Scenario: Non-existent CUSTOM_GAME_DIR warns and falls back gracefully
- **WHEN** `CUSTOM_GAME_DIR` points to a directory that does not exist
- **THEN** `bgmod` and `bgmod-uninstaller` log a warning, leave `CUSTOM_GAME_DIR` untouched in `bgmod.conf`, and fall back to standard executable resolution

### Requirement: Diagnostic heuristic redirect logging
When heuristic executable detection redirects from an initial executable to a higher-scoring candidate, `bgmod` and `bgmod-uninstaller` SHALL log the inferred installation root along with the initial and selected candidate scores.

#### Scenario: Redirect log includes install root and candidate scores
- **WHEN** `bgmod` redirects an initial launcher `.exe` via heuristic detection
- **THEN** the `bgmod` log entry records the inferred installation root, the initial executable score, and the selected candidate score
