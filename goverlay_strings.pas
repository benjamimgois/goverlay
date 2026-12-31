unit goverlay_strings;

{$mode objfpc}{$H+}

// Text Goverlay shows in message boxes.
//
// These live in a resourcestring section so the Lazarus IDE picks them up into
// languages/goverlay.pot the same way it picks up the form captions; a plain
// string constant in the middle of the code cannot be translated.
//
// Rules of thumb when adding one:
//   * keep the whole sentence in one string — translators need the context and
//     word order changes between languages, so never glue fragments together
//     at the call site;
//   * pass values in with Format and %s / %d instead of concatenating them.

interface

resourcestring
  // Opening links and video tutorials
  rsLinkOpenFailed = 'Unable to open the link in the default web browser.';
  rsLinkOpenError = 'Error opening the link: %s';
  rsVideoTutorialMissing = 'Video tutorial not found.';
  rsVideoPlayerMissing = 'Could not open video tutorial. Please install a media player.';

  // Blacklist window
  rsBlacklistNameRequired = 'Insert a program name';
  rsBlacklistDuplicate = 'This program is already on the blacklist.';
  rsBlacklistSelectToRemove = 'Select an item to remove.';

  // Games tab
  rsFolderAlreadyAdded = 'This folder has already been added.';
  rsRemoveFolderTitle = 'Remove non-Steam folder';
  rsRemoveFolderPrompt = 'Are you sure you want to remove the folder "%s" from Goverlay?';
  rsUninstallChangesTitle = 'Uninstall changes';
  rsUninstallChangesPrompt = 'Are you sure you want to uninstall all changes for "%s"?';

  // Home tab: clearing the configuration
  rsClearConfigTitle = 'Clear Configuration';
  rsClearConfigPrompt = 'All GOverlay settings, caches, installed user-space tools, '
    + 'and injected game modifications (OptiScaler, DLSS Enabler, HelixSR, DLSS-NR, ReShade) '
    + 'will be removed and original game files will be restored.' + sLineBreak + sLineBreak
    + 'GOverlay''s own desktop shortcut will remain intact, and backups for inaccessible games '
    + 'will be preserved.' + sLineBreak + sLineBreak
    + 'Do you want to continue?';
  rsClearConfigDone = 'Configuration cleared successfully.' + sLineBreak
    + 'Goverlay will now close.';
  rsClearConfigPartial = 'Some configuration folders could not be removed.'
    + sLineBreak + 'Please check file permissions. Goverlay will now close.';
  rsClearConfigSteamReminder = 'If you are uninstalling Goverlay permanently, remember to '
    + 'remove "bgmod %command%" from your Steam game launch options.';

  // Effects
  rsEffectSelectAvailable = 'Select at least one effect in "available effects".';
  rsEffectAlreadyActive = 'This effect is already active';
  rsEffectNoneActive = 'There are no active effects';
  rsEffectSelectToRemove = 'Select at least one effect to remove';
  rsVkBasaltDirMissing = 'vkBasalt directory not found';
  rsReshadeSyncFailed = 'Error while synchronizing reshade repo. Code: %d';

  // Intel CPU power fix
  rsIntelFixTitle = 'Intel CPU Power Fix';
  rsIntelFixRemovePrompt = 'The persistent udev rule fix is currently active.'
    + LineEnding + LineEnding + 'Do you want to disable and remove it?';
  rsIntelFixRemoved = 'Persistent udev rule removed. Please reboot to restore default permissions.';
  rsIntelFixApplyPrompt = 'Due to a known vulnerability in Intel CPUs, the energy_uj file '
    + 'has to be readable by your user.' + LineEnding
    + 'Having the file readable may potentially be a security vulnerability.'
    + LineEnding + LineEnding
    + 'How would you like to apply the fix?' + LineEnding + LineEnding
    + '- Yes: Apply PERMANENTLY (creates persistent udev rule).' + LineEnding
    + '- No: Apply TEMPORARILY for this session only (resets on reboot).' + LineEnding
    + '- Cancel: Abort changes.';
  rsActionAborted = 'Action aborted by user';

  // MangoHud Next RAPL CPU power banner
  rsMhNextRaplBannerTitle = 'CPU power monitoring requires RAPL read permission';
  rsMhNextRaplBannerDesc = 'Your user cannot read energy_uj, so CPU wattage shows 0 W. Enable read access to display CPU power.';
  rsMhNextRaplEnableBtn = 'Enable...';
  rsMhNextRaplDismissBtn = 'Hide forever';
  rsMhNextRaplDialogTitle = 'Enable CPU Power Monitoring';
  rsMhNextRaplDialogPrompt = 'To protect against power side-channel attacks (PLATYPUS, CVE-2020-8694 / CVE-2020-12912), Linux restricts reading /sys/class/powercap/intel-rapl:0/energy_uj to root by default on both Intel and AMD CPUs.'
    + LineEnding + LineEnding
    + 'Allowing your user to read energy_uj can theoretically expose power data to unprivileged local processes on shared or multi-user systems. On a personal gaming PC, the practical risk is very low.'
    + LineEnding + LineEnding
    + 'How would you like to enable CPU power monitoring?' + LineEnding + LineEnding
    + '- Yes: Enable PERMANENTLY (creates /etc/udev/rules.d/70-intel-rapl.rules and reloads udev rules).' + LineEnding
    + '- No: Enable TEMPORARILY for this session only (resets on reboot).' + LineEnding
    + '- Cancel: Abort without changes.';

  // MangoHud
  rsVkCubeRunning = 'vkcube is running!';
  rsMangoHudConfigMissing = 'Error: Could not find MangoHud configuration file.';
  rsMangoHudGlobalTitle = 'Enable MangoHud Globally';
  rsMangoHudGlobalPrompt = 'Enabling MangoHud globally may cause unexpected issues in '
    + 'some applications and desktop environments. Make sure you know what you are doing.'
    + LineEnding + LineEnding + 'Do you want to continue?';
  rsRestartSessionTitle = 'Restart Session';
  rsMangoHudEnabledPrompt = 'MangoHud has been enabled globally. A session restart is '
    + 'required for changes to take effect.' + LineEnding + LineEnding
    + 'Do you want to restart your session now?';
  rsMangoHudDisabledPrompt = 'MangoHud has been disabled globally. A session restart is '
    + 'required for changes to take effect.' + LineEnding + LineEnding
    + 'Do you want to restart your session now?';
  rsErrorTitle = 'Error';
  rsMangoHudGlobalFailed = 'Failed to toggle MangoHud global enable: %s';

  // MangoHud Next: Themes mural (first subtab)
  rsMhNextThemesTab = 'Themes';
  rsMhThemesSearchHint = 'Search themes…';
  rsMhThemesCatAll = 'All';
  rsMhThemesCatStock = 'Stock';
  rsMhThemesCatHorizontal = 'Horizontal';
  rsMhThemesCatVertical = 'Vertical';
  rsMhThemesCatMinimal = 'Minimal';
  rsMhThemesCatUser = 'User';
  rsMhThemesOpenUserFolder = 'User Themes Folder';
  rsMhThemesEditYaml = 'Edit YAML';
  rsMhThemesNoResults = 'No themes match your search.';
  rsMhThemesMeta = '%s · %s · %s';
  rsMhThemesActive = 'Active';
  rsMhThemesNavHint = 'Arrows/D-Pad Navigate · Enter Apply Theme · PgUp/PgDn Scroll';
  rsMhThemesBuiltin = 'Built-in';

  // Steam shortcut
  rsSteamRunning = 'Steam is currently running. Please close Steam completely '
    + '(Steam -> Exit) before creating the shortcut, as Steam will overwrite and '
    + 'discard any changes when it exits.';
  rsSteamHelperMissing = 'Steam shortcut helper script not found: %s';
  rsPython3Missing = 'python3 is not installed or not in PATH.';
  rsSteamShortcutFailed = 'Error (Code %d):' + LineEnding + '%s';

  // Tweaks tab
  rsAntiLagBlockedByKorthos = 'You cannot enable AMD Anti-Lag 2 [MESA] while any '
    + 'Korthos low latency layer option is active.';
  rsKorthosBlockedByAntiLag = 'You cannot enable any Korthos low latency layer option '
    + 'while AMD Anti-Lag 2 [MESA] is active.';
  rsSpoofBlockedByHideAmdGpu = 'You cannot enable both ''LOW_LATENCY_LAYER_SPOOF_NVIDIA'' '
    + 'and ''DXVK_CONFIG="dxgi.hideAmdGpu = True"'' at the same time.';

  // Wine prefix manager
  rsProtontricksFailed = 'Error: protontricks exited with code %d. '
    + 'Make sure protontricks is installed.';
  rsProtontricksError = 'Error executing protontricks: %s';

  // OptiScaler downloads and updates
  rsReleaseFetchFailed = 'Error getting latest release: %s' + sLineBreak
    + 'Check your internet connection and if curl is installed.';
  rsManifestFetchFailed = 'Error getting OptiScaler manifest: %s';
  rsDownloadCurlFailed = 'Error downloading file: curl exited with code %d' + sLineBreak
    + 'URL: %s' + sLineBreak
    + 'Check your internet connection and if curl is installed.';
  rsDownloadMissingFile = 'Error: Downloaded file does not exist.' + sLineBreak + 'URL: %s';
  rsDownloadFailed = 'Error downloading file: %s' + sLineBreak + 'URL: %s' + sLineBreak
    + 'Check your internet connection and if curl is installed.';
  rsZipExtractFailed = 'Error extracting ZIP: %s';
  rsSevenZipMissing = 'Error: 7z file not found at: %s';
  rsSevenZipFailed = 'Error extracting 7z file. Exit code: %d' + sLineBreak + sLineBreak
    + 'Check terminal output for details.' + sLineBreak + 'File: %s';
  rsSevenZipError = 'Error executing 7z: %s';
  rsCopyFileFailed = 'Error copying file: %s';
  rsUpdateCheckFailed = 'Error checking for updates: %s';
  rsOptiScalerChannelInvalid = 'Please select a valid OptiScaler channel.';
  rsOptiScalerChannelMissing = 'OptiScaler channel not configured.';
  rsCacheCleanFailed = 'Error: Could not clean cache directory.' + sLineBreak + '%s';
  rsVarsReadFailed = 'Warning: Could not read goverlay.vars: %s';

  // Startup downloads and integrity verification
  rsStartupDownloadFailedDetails = 'Could not download required libraries: %s. Check your internet connection.';
  rsStartupDownloadFailedSummary = 'Could not download %d required libraries. Check your internet connection.';

  // Profile Hub (Game & Global)
  rsHubBackToLibrary = '← Back to library';
  rsHubGlobalTitle = 'Global Configuration';
  rsHubGlobalDefaultBadge = 'Global Default Profile';
  rsHubGlobalSubtitle = 'Applied to all games without a custom profile';
  rsHubCustomProfileBadge = 'Custom Profile';
  rsHubCustomProfileSubtitle = 'Overrides the global configuration';
  rsHubInheritingGlobalBadge = 'Inheriting Global';
  rsHubInheritingGlobalSubtitle = 'Toggling any switch below creates a custom profile';
  rsHubCopyLaunchCmd = 'Copy Launch Command';
  rsHubApply = '✓ Apply';
  rsHubLaunchCmdCopied = 'Launch command copied to clipboard.';
  rsHubFolders = 'PROFILE FOLDERS';
  rsHubOpenConfigFolder = 'Open config folder';
  rsHubOpenLogFolder = 'Open log folder';
  rsHubGameLibrary = 'Game Library';
  rsHubCloneGlobal = 'Clone Global';
  rsHubOverwriteGlobal = 'Overwrite with Global';
  rsHubRevertGlobal = 'Revert to Global';
  rsHubSectionGame = 'GAME SETTINGS';
  rsHubSectionGlobal = 'GLOBAL TOOLS';
  rsHubHint = 'Click row to edit • Switch to toggle';
  rsHubSecMonitoring = 'Monitoring';
  rsHubSecUpscaling = 'Upscaling, Frame Gen & Limiter';
  rsHubSecPostProc = 'Post-Processing';
  rsHubSecSystem = 'Tweaks';
  rsHubRowMangoHud = 'MangoHud';
  rsHubRowVkNemu = 'Frame Limiter';
  rsHubRowUpscaler = 'Upscaler';
  rsHubRowFrameGen = 'Frame Generation';
  rsHubRowPostProc = 'Reshade method';
  rsHubRowVkSumi = 'Color grading';
  rsHubRowTweaks = 'Environment Variables & Proton';
  rsHubDisabled = 'Disabled';
  rsHubEnabled = 'Enabled';
  rsHubSource = 'SOURCE';
  rsHubInstallFolder = 'INSTALL FOLDER';
  rsHubOpenFolder = 'Open folder';
  rsHubPrefix = 'PROTON / WINE PREFIX';
  rsHubOpenPrefix = 'Open prefix';
  rsHubMods = 'MODS / DLLS IN FOLDER';
  rsHubModsNone = 'No mod DLLs detected';
  rsHubModsDetected = 'Mod DLLs detected: %s';
  rsHubUninstallMods = 'Uninstall mods';
  rsHubLaunchCmd = 'LAUNCH COMMAND';
  rsHubCopy = 'Copy';
  rsHubScope = 'SCOPE';
  rsHubScopeDesc = 'All games without a custom profile';
  rsHubConfigDir = 'CONFIG DIRECTORY';
  rsHubOpenConfigDir = 'Open config folder';
  rsHubCustomGames = 'CUSTOMIZED GAMES';
  rsHubCustomGamesCount = '%d game(s) with custom profile';
  rsHubCloneConfirm = 'Overwrite "%s" settings with the current Global configuration?';
  rsHubPromotedNote = '%s promoted to custom profile.';

implementation

end.
