# Proposal

## Why

Users testing Post Processing in GOverlay's native Linux preview (PasCube) have no visual indication that **ReShade** is a Windows/Proton-only DLL proxy while **vkBasalt** is the Vulkan layer that works on both native Linux and Proton games (see [GitHub issue #487](https://github.com/benjamimgois/goverlay/issues/487#issuecomment-7494049420)). This confusion is compounded by two bugs in the same flow: `GetVkBasaltLaunchEnv` leaks `ENABLE_VKBASALT=1` into PasCube even when `None` or `ReShade` is selected, and `TReshadeTabHelper.RefreshStatus` shows vkBasalt as `—` with a gray dot whenever it is installed in user space without a distro package version.

## What Changes

- **Method Card Platform Subtitles & Tooltips**: Add concise, centered platform subtitles beneath each option in the Post Processing `Method` card (`Disabled` under None, `Windows / Proton` under ReShade, `Native & Proton` under vkBasalt) along with descriptive `Hint` tooltips.
- **Contextual Platform Notice Banner**: Add a dedicated non-blocking notice strip below the `Method` card when `ReShade` is selected:
  - Default (Global profile or Windows/Proton game): subtle info notice stating ReShade only works with Windows/Proton games and will not appear in PasCube preview (suggesting vkBasalt for native Linux).
  - Native Linux game selected: amber warning notice stating a native Linux game was detected and recommending vkBasalt, while remaining non-blocking in case the user forces Proton.
- **First-Run / Modules Dialog Descriptions**: Clarify platform support in `first_run_dialog.pas` module cards (`vkBasalt` for Native Linux & Proton Vulkan; `ReShade` for Windows / Proton games only).
- **PasCube / Preview vkBasalt Activation Gating**: Add `IsVkBasaltActive` (mirroring `IsReshadeActive`) and update `GetVkBasaltLaunchEnv` so `ENABLE_VKBASALT=1` is only exported when Post Processing is enabled **and** `SelectedMethod = rmVkBasalt`; otherwise export `ENABLE_VKBASALT=0 DISABLE_VKBASALT=1 `.
- **User-Space vkBasalt Software Status Fix**: Update `TReshadeTabHelper.RefreshStatus` to check `MainForm.IsVkBasaltInstalled` in addition to `GetVkBasaltVersion`, showing a green dot and `'Installed'` fallback when installed in user space without a system package version.

## Capabilities

### New Capabilities
- None

### Modified Capabilities
- `reshade-post-processing`: Update the Post Processing tab layout and behavior to display Method platform subtitles and tooltips, a contextual ReShade platform/native-Linux notice, accurate user-space vkBasalt status detection, proper vkBasalt launch-env gating for PasCube preview, and clarified module descriptions.

## Impact

- `reshade_tab.pas`: `FMethodCard` layout/reflow (`TOP_ROW_H`, subtitles, `Hint`), new contextual notice banner/label, native Linux detection via `InspectGameFolder` + `FindMainGameExecutable` in `LoadConfig`, `RefreshStatus` vkBasalt fallback, and `UpdateReShadeTheme` support.
- `overlayunit.pas`: New `IsVkBasaltActive` method and updated `GetVkBasaltLaunchEnv`.
- `first_run_dialog.pas`: Updated `vkBasalt` and `ReShade` module card descriptions.
- `tests/`: New/updated unit and GUI tests covering platform subtitles/notices, `GetVkBasaltLaunchEnv` gating, and user-space vkBasalt status display.
