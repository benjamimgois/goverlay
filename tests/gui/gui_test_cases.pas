unit gui_test_cases;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Buttons, fpcunit, testregistry, gamepad_input, gamepad_nav;

procedure ResetGuiBaselineState;

type
  TGoverlayGuiTests = class(TTestCase)
  private
    function ReadGpuDriver: string;
    function ReadFileText(const APath: string): string;
    procedure NavigateReshadeTab;
    procedure CloseFinishDialog(Sender: TObject);
    procedure NavigateVkBasaltTab;
    procedure NavigateVkSumiTab;
    procedure NavigateOptiScalerTab;
    procedure NavigateTweaksTab;
    procedure SeedOptiScalerFiles;
    function OptiIniPath: string;
    function FakeIniPath: string;
    function BgmodConfPath: string;
    function ReadBgmodConf(const ASection, AKey: string): string;
    procedure SaveOpti;
    procedure NavigateMangoHud;
    function MangoConfPath: string;
    procedure SaveMango;
    procedure CycleBtnUntilImage(ABtn: TBitBtn; AImageIndex, AMaxClicks: Integer);
    procedure CycleBtnUntilTag(ABtn: TBitBtn; ATag, AMaxClicks: Integer);
  published
    procedure TestFormCreated;
    procedure TestStartupDefersGamesCardBuild;
    procedure TestDriverToggleRoundTrip;
    procedure TestNavigateOptiScalerTab;
    procedure TestNavigateLosslessScalingTab;
    procedure TestLosslessScalingEnvVarsGeneration;
    procedure TestLosslessScalingBgmodConfRoundtrip;
    procedure TestLosslessScalingPerGameContextIsolation;
    procedure TestLosslessScalingDynamicConfigFileAndLog;
    procedure TestLosslessScalingDynamicDllAndMigrationAssistant;
    procedure TestNavigateReshadeTab;
    procedure TestReShadeTabOrderingAndCardControls;
    procedure TestReShadeConfigSaveAndLoad;
    procedure TestReShadeDynamicVersionStatus;
    procedure TestReShadeUpdateAvailableUI;
    procedure TestProxyDllMutualExclusionAndResolution;
    procedure TestNavigateVkBasaltTab;
    procedure TestVkBasaltCasToggleSave;
    procedure TestNavigateVkSumiTab;
    procedure TestVkSumiContrastSaveAndRestore;
    // OptiScaler tab - full control coverage
    procedure TestOptiMenuScaleSave;
    procedure TestOptiShortcutKeySave;
    procedure TestOptiSpoofToggleSave;
    procedure TestOptiOverrideNvapiSave;
    procedure TestOptiPatcherToggleSave;
    procedure TestOptiFsrVersionSelector;
    procedure TestCustomFsrBuildImport;
    procedure TestOptiLogLevelSelector;
    procedure TestOptiPreferredUpscalerSave;
    procedure TestOptiForceFsr4Int8Save;
    procedure TestOptiFilenameDllSave;
    procedure TestOptiChannelSave;
    procedure TestUpscalerChannelPersistence;
    procedure TestCustomOptiScalerBuildSupport;
    procedure TestOptiEmuFp8Save;
    procedure TestOptiForceReflexSave;
    procedure TestOptiForceReflexSeededZeroDoesNotCheck;
    procedure TestOptiForceReflexSaveSeedingWhenMissing;
    procedure TestOptiForceReflexAutoSave;
    procedure TestOptiMethodRadioAutoSave;
    procedure TestMethodAfterNoneEnablesOptions;
    procedure TestMangoFilterRadioGroupAutoSave;
    procedure TestCustomEditAutoSave;
    procedure TestOptiLatencyFlexSave;
    procedure TestOptiTraceLogSave;
    procedure TestOptiUpdateButtonsGuarded;
    procedure TestOptiShortcutCaptureBound;
    procedure TestOptiShortcutCapturePersistsAcrossTabSwitch;
    procedure TestMangoKeybindCapturePersistsAcrossMenuSwitch;
    procedure TestOptiScalerToggleNvidiaReEnableState;
    procedure TestGlobalOptiScalerToggleSync;
    procedure TestPciDevComboChangeStartsAutoSave;
    procedure TestCommandPanelRightMarginConsistency;
    procedure TestFloatingActionDockAndFinishDialog;
    procedure TestPasCubeAutoLaunchHiddenAndLowercaseUpscalers;
    procedure TestLaunchSplashSettingsMenuItem;
    procedure TestRuntimeProfileSettingAndStaticShortCommand;
    procedure TestGameCardClickNonPollutionAndAutoPromotion;
    procedure TestGameProfilePillBidirectionalThemeAndVisibility;
    procedure TestFinishDialogShortBgmodQuoting;
    procedure TestLaunchSplashPropagatesToAllGameConfigs;
    procedure TestBootSplashFullBrandingLogo;
    procedure TestPaletteBadgeCountsDocumentChips;
    procedure TestDiscoveredMetricPopupAndSeenLifecycle;
    procedure TestPaletteCanonicalGroupOrderAndDots;
    procedure TestDesignerStatusFooterState;
    procedure TestDlssEnablerTagMatchingNoFalseUpdate;
    procedure TestDlssEnablerUpdateStatusDisplay;
    procedure TestDlssEnablerChannelUpdateSuppressesDowngrades;
    procedure TestDlssEnablerSyncSupportingFiles;
    procedure TestDlssEnablerStreamlineBackupAndCleanup;
    procedure TestSafeUninstallChangesRestoresStreamlineBackups;
    procedure TestThirdPartyProxyDllPreservedDuringLaunchAndUninstall;
    procedure TestOptiscalerAndDlssEnablerToggleKeyDisplay;
    procedure TestOptiScalerOptionsCardHeightAndNoScroll;
    procedure TestOptiNoneUpscalerHidesOptionsSections;
    procedure TestHelixSRMethodSelectionAndPersistence;
    procedure TestOptiDlssNrHiddenControls;
    // MangoHud tabs - full control coverage
    procedure TestMangoNavigateAndPreset;
    procedure TestMangoVisualTab;
    procedure TestMangoMetricsGpuTab;
    procedure TestMangoMetricsCpuTab;
    procedure TestMetricsIconButtonsPaletteAfterToggle;
    procedure TestMangoMetricsMemIoTab;
    procedure TestMangoMetricsOtherTab;
    procedure TestMangoPerformanceTab;
    procedure TestMangoExtrasTab;
    procedure TestMangoGlobalSideEffects;
    procedure TestMangoSettingsPersistence;
    procedure TestVkBasaltRoundTrip;
    procedure TestVkSumiRoundTrip;
    procedure TestTweaksTabRoundTrip;
    procedure TestProtonLowLatencyBundlingTweak;
    procedure TestProtonLocalShaderCacheTweak;
    procedure TestProtonDiscordBridgeTweak;
    procedure TestExperimentalTweaksCard;
    procedure TestGamePerformanceTweak;
    procedure TestTweaksCardLayoutAndClick;
    procedure TestGlobalCustomVariablesReuseAndInheritance;
    procedure TestLaunchArgumentsCardAndInheritance;
    procedure TestTweaksEnvVarsAndArgumentsSubTabs;
    procedure TestTabSwitchingPersistence;
    procedure TestNonSteamRemoveFoldersMenu;
    procedure TestHomeTabHidesToggles;
    procedure TestHomeTabLibraries;
    procedure TestChunkedGameCardBuildAndCancel;
    procedure TestMethodCardsAndHeaderToggles;
    procedure TestSoftwareStatusCardsRemovedAndControlsRelocated;
    procedure TestGlobalUpdateBannerDisplayAndDismiss;
    procedure TestMangoHudVkSumiTweaksMasterToggles;
    procedure TestWindowResizabilityAndGeometry;
    procedure TestSidebarTabPathResetGlobalMode;
    procedure TestTweaksResetOnMissingConfig;
    procedure TestMangoPresetCardHighlightsResetOnProfileSwitch;
    procedure TestMissingConfigResetsControlsAllTabs;
    procedure TestGameCardClickSynchronizesAllToolPaths;
    procedure TestGameCardClickRestoresMangoHudTabVisibility;
    procedure TestVkBasaltRestoreDefaults;
    procedure TestVkBasaltPipelineCardVisibleAndBounds;
    procedure TestVkBasaltPipelineInteractions;
    procedure TestVkBasaltLutInteractions;
    procedure TestVkBasaltPipelineScrollOnManyEffects;
    procedure TestVkBasaltShadersListDeduplicationAndExclusions;
    procedure TestMissingDependencyWarningBanners;
    procedure TestPerformanceFiltersLayoutOnResize;
    procedure TestPerformanceVkNemuControlsAndLaunchEnv;
    procedure TestVkNemuInstallationAndIdempotency;
    procedure TestD3DCompilerOverrideDetection;
    procedure TestD3DCompilerOfferedOnApply;
    procedure TestMangoHudFrameTimingDetailed;
    procedure TestMangoHudMetricsCompactToggles;
    procedure TestMangoHudVisualCompactToggles;
    procedure TestMangoHudPerformanceCompactToggles;
    procedure TestMangoHudExtrasCompactToggles;
    procedure TestLosslessScalingCompactToggles;
    procedure TestLosslessScalingMakoTogglesLayoutAndNoScroll;
    procedure TestLosslessScalingMethodSwitching;
    procedure TestMakoV55FeaturesAndWaylandGuard;
    procedure TestMakoGpuHeadroomHandheldApuWarning;
    procedure TestMakoUpdateNotificationPersistenceAndHomeSync;
    procedure TestUniversalRuntimeUpdateDowngradesSuppressed;
    procedure TestLsfgVkUpdateNotificationPersistenceAndHomeSync;
    procedure TestAfmfUpdateNotificationPersistenceAndHomeSync;
    procedure TestAfmfMultiplierPersistenceAndEnv;
    procedure TestDlssNrAdvancedDialogHidesOptimizedLayersOnRdna4;
    procedure TestLsfgVkBuildsHtmlParsingIgnoresGitVersion;
    procedure TestMangoHudPresetsToggleSynchronization;
    procedure TestMangoHudMetricGraphs;
    procedure TestMangoHudLoadColorPresets;
    procedure TestIssue363MangoHudColorsAndOptionsLoadResilience;
    procedure TestFinishConfigurationDialogModernSteamUI;
    procedure TestDockOpenConfigFileAction;
    procedure TestDynamicLaunchCommandGeneration;
    procedure TestToggleSwitchAutoSave;
    procedure TestOptiScalerTogglesLoadFromDisk;
    procedure TestGlobalToolTogglesPersistenceAcrossLaunches;
    procedure TestGameCardFallbackCoverGeneration;
    procedure TestNonSteamCoverResolutionAndAspectFill;
    procedure TestGameCardCustomCoverMenuItems;
    procedure TestCustomCoverPersistenceAcrossRestart;
    procedure TestToolToggleOffPreservesConfigFiles;
    procedure TestPerGameLaunchCommandImmediateUpdate;
    procedure TestPreviewLaunchEnvironmentHonorsToolToggles;
    procedure TestFastGamesTabReturnAndInPlaceBadgeUpdate;
    procedure TestDownloadProgressNoFloatingBanner;
    procedure TestDownloadProgressSinglePercentage;
    procedure TestLsfgSteamBetaNoticeDialog;
    procedure TestMethodLogoDimming;
    procedure TestCloneGlobalConfigsToGameCard;
    procedure TestCloneGlobalConfigsDockMenu;
    procedure TestGameCardsAlphabeticalSorting;
    procedure TestRichChangelogViewerRender;
    procedure TestStartupHasMissingLibrariesChecksVkBasaltShaders;
    procedure TestIntelCpuPowerFixSuppressedOnConfigLoadAndFlatpak;
    procedure TestGameModeWarningSuppressedOnConfigLoad;
    procedure TestStartupHelixSRVerificationAndCompanionSync;
    procedure TestStartupHasMissingLibrariesChecksOptiPatcher;
    procedure TestStartupHasMissingLibrariesChecksVkSumi;
    procedure TestHelixSRLicenseButtonAndDialog;
    procedure TestHelixSRWineValidationAndPrefixCleanup;
    procedure TestGplotLogDirectoryAndAutoOrganization;
    procedure TestGplotCsvParserHighFpsAndShortDuration;
    procedure TestGplotWindowMultiRunComparisonAndPngExport;
    procedure TestFirstRunSetupDialogUI;
    procedure TestOnDemandTabPlaceholders;
    procedure TestSettingsMenuHasModulesItem;
    procedure TestOptiscalerToPostProcessingNavigation;
    procedure TestProfileSwitchAfmfToOptiscalerNoConflict;
    procedure TestSetGameToolEnabledUpscalerCoherence;
    procedure TestSidebarToggleMessageNamesSection;
    procedure TestSaveLosslessConfigRespectsToolEnabled;
    procedure TestCustomConfigCardMenuAndFileFlows;
    procedure TestMenuButtonSavePulse;
    procedure TestGlobalOptiScalerChannelAndReflexPersistence;
    procedure TestMangoHudProfileSwitchCancelsAutoSaveAndReloadsGlobal;
    procedure TestWrappersAndLaunchHooksPersistenceAndInheritance;
    procedure TestTweaksInlineEditCopyAndGlobalFork;
    procedure TestLsfgAndMakoPerGameExeAutoDetection;
    procedure TestGameCardActionButtonAndRightClick;
    procedure TestSteamNonSteamShortcutsCardAndIndex;
    procedure TestPostProcessingPlatformClarityAndStatus;
    procedure TestGamepadNavigationSpatialEditModeAndGuards;
    procedure TestGamepadFocusClearedWhenPopupFreed;
    procedure TestGamepadEditModeAndFocusRingClearedWhenPopupFreed;
    procedure TestGamepadJsFallbackRejectsMouse;
    procedure TestGamepadDisconnectHidesVisuals;
    procedure TestGamepadNavigationSettingsPersistence;
    procedure TestGamepadStartupPollIntervals;
    procedure TestGamepadLibraryStartupWithoutActiveForm;
    procedure TestGamepadVirtualTargetSpatialAndLifecycle;
    procedure TestGamepadVirtualTargetFocusRingRectAndClip;
    procedure TestGamepadVirtualTargetTabVisibility;
    procedure TestTweaksFocusLayoutGeometryAndScroll;
    procedure TestGamepadTweaksVirtualRowsAndMasterState;
    procedure TestGamepadLaunchArgsVirtualRows;
    procedure TestGamepadTweaksEnsureVisibleAndInvalidation;
    procedure TestScrollRouterSyntheticWheel;
    procedure TestRightStickScrollsFocusedSurface;
    procedure TestHintPillFloatingClickThroughAndDockAvoidance;
    procedure TestMangoHudEnginePillPositionThemeAndTabSwitching;
    procedure TestMangoHudNextPresetsYamlAndCustomMode;
    procedure TestMangoHudNextMissingDependencyBanner;
    procedure TestMangoHudNextThemesWallAndCustomMode;
    procedure TestMangoHudNextMuralNavigation;
    procedure TestMangoHudNextChipBorderInspector;
    procedure TestMangoHudNextDesignerKeyboardShortcuts;
    procedure TestFloatingDockVisibilityAcrossMangoHudNextAndSidebar;
    procedure TestCaptureKeyRightModifiers;
    procedure TestMangoHudNextGlobalSettingsAndYamlEditor;
    procedure TestHubApplyAccentPersistsAcrossNavigation;
    procedure TestResetGuiBaselineStateHelper;
    procedure TestPerfLogTelemetryGate;
    procedure TestSidebarNavigationTelemetryAndSingleSetup;
    procedure TestSidebarReflowOnlyActiveAndNoReflowOnSwitch;
    procedure TestSidebarAnimationElapsedAndSettles;
    procedure TestReducedMotionAndGameModeBypass;
    procedure TestEntranceAnimationTimePacingAndFrameSkip;
    procedure TestSidebarThumbnailPaintCache;
    procedure TestLibraryHoverTimeBasedAndNoBitmapRebuild;
    procedure TestTabThemeApplicationCacheSkipsAndInvalidates;
    procedure TestSidebarVisibilityBatchesPreserveTabSets;
  end;

implementation

uses
  overlayunit, games_tab, game_discovery, configmanager, overlay_config, optiscaler_update, finish_dialog, ExtCtrls, ComCtrls, StdCtrls, themeunit, IniFiles, FileUtil, test_isolation, Graphics, Forms, Controls, Clipbrd, lossless_scaling_tab, lsfg_migration_dialog, lsfg_steam_beta_dialog, mako_overlay_dialog, mako_spatial_dialog, vkbasalt_tab, toggle_switch, mangohud_ui, mangohud_engine_pill, mangohud_next_config, mangohud_next_ui, mangohud_next_themes, mangohud_next_yaml_editor, mangohud_next_designer_canvas, mangohud_next_designer_model, mangohud_next_discovery, optiscaler_tab, dlssnr_advanced_dialog, bgmod_resources, reshade_tab, Process, BaseUnix, tweaks_md3, changelogunit, overlay_utils, systemdetector, helixsr_license_dialog, apputils, aboutunit, constants, home_tab, pasplot_form, StrUtils, first_run_dialog, configkeys, profile_pill,
  {$IFDEF LCLqt6}
  qt6, qtobjects, qtwidgets, qtint,
  {$ENDIF}
  scroll_input, scroll_router, Types,
  game_hub, Spin, sidebar_nav, tab_anim, IntfGraphics;

{$IFDEF UNIX}
function gui_setenv(const name, value: PChar; overwrite: cint): cint; cdecl; external 'c' name 'setenv';
function gui_unsetenv(const name: PChar): cint; cdecl; external 'c' name 'unsetenv';
{$ENDIF}

procedure TestSetEnv(const AName, AValue: string);
begin
  {$IFDEF UNIX}
  gui_setenv(PChar(AName), PChar(AValue), 1);
  {$ENDIF}
end;

procedure TestUnsetEnv(const AName: string);
begin
  {$IFDEF UNIX}
  gui_unsetenv(PChar(AName));
  {$ENDIF}
end;

procedure TestRestoreEnv(const AName, AOldValue: string);
begin
  if AOldValue = '' then
    TestUnsetEnv(AName)
  else
    TestSetEnv(AName, AOldValue);
end;

function TestCountOccurrences(const ANeedle, AHaystack: string): Integer;
var
  P: Integer;
begin
  Result := 0;
  P := 1;
  while P <= Length(AHaystack) do
  begin
    P := Pos(ANeedle, AHaystack, P);
    if P = 0 then Break;
    Inc(Result);
    Inc(P, Length(ANeedle));
  end;
end;

type
  TTestVirtualProvider = class;

  TTestVirtualTarget = class(TGamepadVirtualTarget)
  public
    Index: Integer;
    function GetBounds: TRect; override;
    function IsEnabled: Boolean; override;
    function Activate: Boolean; override;
    procedure EnsureVisible; override;
  end;

  TTestVirtualProvider = class(TGamepadFocusProvider)
  public
    Anchor: TControl;
    Keys: array of string;
    Rects: array of TRect;
    EnabledFlags: array of Boolean;
    ActivationCounts: array of Integer;
    EnsureCounts: array of Integer;
    constructor Create(AAnchor: TControl);
    function Add(const AKey: string; const ARect: TRect; AEnabled: Boolean = True): Integer;
    procedure RebuildTargets; override;
  end;

function TTestVirtualTarget.GetBounds: TRect;
begin
  Result := TTestVirtualProvider(Provider).Rects[Index];
end;

function TTestVirtualTarget.IsEnabled: Boolean;
begin
  Result := TTestVirtualProvider(Provider).EnabledFlags[Index];
end;

function TTestVirtualTarget.Activate: Boolean;
begin
  Inc(TTestVirtualProvider(Provider).ActivationCounts[Index]);
  Result := True;
end;

procedure TTestVirtualTarget.EnsureVisible;
begin
  Inc(TTestVirtualProvider(Provider).EnsureCounts[Index]);
end;

constructor TTestVirtualProvider.Create(AAnchor: TControl);
begin
  inherited Create;
  Anchor := AAnchor;
end;

function TTestVirtualProvider.Add(const AKey: string; const ARect: TRect;
  AEnabled: Boolean): Integer;
var
  N: Integer;
begin
  N := Length(Keys);
  SetLength(Keys, N + 1);
  SetLength(Rects, N + 1);
  SetLength(EnabledFlags, N + 1);
  SetLength(ActivationCounts, N + 1);
  SetLength(EnsureCounts, N + 1);
  Keys[N] := AKey;
  Rects[N] := ARect;
  EnabledFlags[N] := AEnabled;
  ActivationCounts[N] := 0;
  EnsureCounts[N] := 0;
  Result := N;
end;

procedure TTestVirtualProvider.RebuildTargets;
var
  i: Integer;
  T: TTestVirtualTarget;
begin
  if not Assigned(Anchor) then Exit;
  for i := 0 to High(Keys) do
  begin
    T := TTestVirtualTarget.Create(Self, Keys[i], Anchor);
    T.Index := i;
    AddTarget(T);
  end;
end;

function FindFocusLayoutItem(const ALayout: TTweakFocusLayout;
  const AKey: string): Integer;
var
  i: Integer;
begin
  Result := -1;
  for i := 0 to High(ALayout) do
    if ALayout[i].Key = AKey then
      Exit(i);
end;

const
  // State the MangoHud toggle buttons already carry: the click handlers switch
  // on ImageIndex (and on Tag for the frames/joule pair), the caption is only
  // the text drawn on top of it. Tests match on these so they keep working
  // when the interface is translated.
  IMG_FRAMETIME_HISTOGRAM = 7;
  IMG_CORELOAD_GRAPH      = 7;
  IMG_FPSAVG_1PCT_LOW     = 9;
  IMG_FPSAVG_01PCT_LOW    = 10;
  TAG_FRAMES_PER_JOULE    = 0;
  TAG_JOULES_PER_FRAME    = 1;

function FindNamedControl(AParent: TWinControl; const AName: string): TControl;
var
  i: Integer;
begin
  Result := nil;
  if not Assigned(AParent) then Exit;
  for i := 0 to AParent.ControlCount - 1 do
  begin
    if AParent.Controls[i].Name = AName then
      Exit(AParent.Controls[i]);
    if AParent.Controls[i] is TWinControl then
    begin
      Result := FindNamedControl(TWinControl(AParent.Controls[i]), AName);
      if Assigned(Result) then Exit;
    end;
  end;
end;

type
  TTestWheelScroller = class
  public
    Calls: Integer;
    LastX: Integer;
    LastY: Integer;
    function Handle(AControl: TControl; ADeltaX, ADeltaY: Integer): Boolean;
  end;

function TTestWheelScroller.Handle(AControl: TControl;
  ADeltaX, ADeltaY: Integer): Boolean;
begin
  Inc(Calls);
  LastX := ADeltaX;
  LastY := ADeltaY;
  Result := True;
end;

{$IFDEF LCLqt6}
function SendSyntheticQtWheel(AWidget: TWinControl;
  const AGlobal: TPoint; AAngleY, APixelY: Integer): Boolean;
var
  Local: TPoint;
  PosF, GlobalF: TQtPointF;
  PixelPt, AnglePt: TQtPoint;
  Event: QWheelEventH;
begin
  Local := AWidget.ScreenToClient(AGlobal);
  PosF.x := Local.X;
  PosF.y := Local.Y;
  GlobalF.x := AGlobal.X;
  GlobalF.y := AGlobal.Y;
  PixelPt.x := 0;
  PixelPt.y := APixelY;
  AnglePt.x := 0;
  AnglePt.y := AAngleY;
  Event := QWheelEvent_Create(@PosF, @GlobalF, @PixelPt, @AnglePt,
    0, 0, NoScrollPhase, False, MouseEventNotSynthesized);
  if Event = nil then
    Exit(False);
  try
    if Assigned(QtWidgetSet) then
      QtWidgetSet.InvalidateWidgetAtCache;
    Result := QCoreApplication_sendEvent(
      QWidgetH(TQtWidget(AWidget.Handle).Widget), QEventH(Event));
  finally
    QWheelEvent_Destroy(Event);
  end;
end;
{$ENDIF}

function ReadNativeWidgetStyleSheet(ACtrl: TWinControl): string;
{$IFDEF LCLqt6}
var
  WS: WideString;
{$ENDIF}
begin
  Result := '';
  {$IFDEF LCLqt6}
  if Assigned(ACtrl) and ACtrl.HandleAllocated then
  begin
    WS := TQtWidget(ACtrl.Handle).StyleSheet;
    Result := UTF8Encode(WS);
  end;
  {$ENDIF}
end;

procedure ResetGuiBaselineState;
const
  BASELINE_DIRS: array[0..2] of string = ('.config', '.local/share', '.cache');
var
  HomeDir, BaselineRoot, Src, Dst: string;
  i: Integer;
  IsBaselineRoot: Boolean;

  procedure EnsureBaselineSnapshot;
  var
    j: Integer;
  begin
    HomeDir := IncludeTrailingPathDelimiter(IsolatedHome);
    BaselineRoot := HomeDir + '.gui_test_baseline';
    if DirectoryExists(BaselineRoot) then Exit;
    ForceDirectories(BaselineRoot);
    for j := 0 to High(BASELINE_DIRS) do
    begin
      Src := HomeDir + BASELINE_DIRS[j];
      if DirectoryExists(Src) then
        CopyDirTree(Src, BaselineRoot + '/dir' + IntToStr(j),
          [cffOverwriteFile, cffCreateDestDirectory, cffPreserveTime]);
    end;
  end;

  procedure RestoreBaselineDirs;
  var
    j: Integer;
  begin
    HomeDir := IncludeTrailingPathDelimiter(IsolatedHome);
    BaselineRoot := HomeDir + '.gui_test_baseline';
    for j := 0 to High(BASELINE_DIRS) do
    begin
      Dst := HomeDir + BASELINE_DIRS[j];
      Src := BaselineRoot + '/dir' + IntToStr(j);
      if DirectoryExists(Dst) then
        DeleteDirectory(Dst, False);
      if DirectoryExists(Src) then
      begin
        ForceDirectories(ExtractFileDir(Dst));
        CopyDirTree(Src, Dst,
          [cffOverwriteFile, cffCreateDestDirectory, cffPreserveTime]);
      end;
    end;
  end;

begin
  if not Assigned(goverlayform) then Exit;
  IsBaselineRoot := DirectoryExists(IncludeTrailingPathDelimiter(IsolatedHome) + '.gui_test_baseline');
  if not IsBaselineRoot then
    EnsureBaselineSnapshot;
  if IsBaselineRoot then
    RestoreBaselineDirs;

  goverlayform.FLoadingConfig := False;
  if Assigned(goverlayform.autoSaveTimer) then
    goverlayform.autoSaveTimer.Enabled := False;
  goverlayform.FActiveGameName := '';
  goverlayform.FActiveGamePath := '';
  goverlayform.FActiveGameAppId := '';
  goverlayform.FActiveGameIsNonSteam := False;
  goverlayform.FNavActive := 0;
  goverlayform.FRuntimeProfile := True;
  if Assigned(goverlayform.FRuntimeProfileItem) then
    goverlayform.FRuntimeProfileItem.Checked := True;
  goverlayform.FMangoHudEngine := mheClassic;
  if Assigned(goverlayform.FMangoHudEnginePill) then
    goverlayform.FMangoHudEnginePill.SetEngine(mheClassic, False);
  TConfigManager.SetMangoHudEngine(mheClassic);
  for i := 0 to High(goverlayform.FNavToolEnabled) do
    goverlayform.FNavToolEnabled[i] := True;
  goverlayform.SyncActiveConfigFilePaths;
  goverlayform.FLoadingConfig := True;
  try
    if Assigned(goverlayform.FMhClassicMasterToggle) then
      goverlayform.FMhClassicMasterToggle.Checked := False;
    if Assigned(goverlayform.FVsMasterToggle) then
      goverlayform.FVsMasterToggle.Checked := False;
    if Assigned(goverlayform.FVsEnabledCB) then
      goverlayform.FVsEnabledCB.Checked := False;
    if Assigned(goverlayform.FTweaksMasterToggle) then
      goverlayform.FTweaksMasterToggle.Checked := False;
    if Assigned(goverlayform.FMangoHudNextUi) then
    begin
      goverlayform.FMangoHudNextUi.SetMasterToggleChecked(False);
      goverlayform.FMangoHudNextUi.SetContentEnabled(True);
    end;
  finally
    goverlayform.FLoadingConfig := False;
  end;
  if Assigned(goverlayform.FLosslessScalingHelper) then
  begin
    goverlayform.FLoadingConfig := True;
    try
      TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper).SetInterpolationMethod(imNone);
      if Assigned(TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper).DllPathEdit) then
        TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper).DllPathEdit.Text := '';
    finally
      goverlayform.FLoadingConfig := False;
    end;
  end;
  Clipbrd.Clipboard.AsText := '';
  goverlayform.gamesLabelClick(nil);
end;

function TGoverlayGuiTests.ReadGpuDriver: string;
var
  Ini: TIniFile;
begin
  Ini := TIniFile.Create(GetConfigFilePath);
  try
    Result := LowerCase(Trim(Ini.ReadString('OptiScaler', 'GpuDriver', '')));
  finally
    Ini.Free;
  end;
end;

procedure TGoverlayGuiTests.TestFormCreated;
begin
  AssertTrue('goverlayform is assigned', Assigned(goverlayform));
  AssertTrue('mesaRadioButton is assigned', Assigned(goverlayform.mesaRadioButton));
  AssertTrue('nvidiaRadioButton is assigned', Assigned(goverlayform.nvidiaRadioButton));
  AssertTrue('optiscalerLabel is assigned', Assigned(goverlayform.optiscalerLabel));
end;

procedure TGoverlayGuiTests.TestDriverToggleRoundTrip;
begin
  // Harness seeds GpuDriver=nvidia before the form is created. Both
  // transitions below are asserted, so the test is falsifiable.
  AssertEquals('seed state must be nvidia', 'nvidia', ReadGpuDriver);
  AssertTrue('gpudriverComboBox is assigned', Assigned(goverlayform.gpudriverComboBox));
  AssertTrue('gpudriverLabel is assigned', Assigned(goverlayform.gpudriverLabel));

  // Options card requires an active upscaler method
  goverlayform.optiscalerRadioButton.Checked := True;
  goverlayform.optiscalerRadioButtonClick(goverlayform.optiscalerRadioButton);

  goverlayform.mesaRadioButton.Checked := True;
  AssertEquals('mesa persisted after checking mesa', 'mesa', ReadGpuDriver);
  AssertEquals('gpudriverComboBox synced to 0 (mesa)', 0, goverlayform.gpudriverComboBox.ItemIndex);
  AssertTrue('forcereflex enabled on mesa', goverlayform.forcereflexCheckBox.Enabled);
  AssertFalse('forcereflex unchecked by default on mesa', goverlayform.forcereflexCheckBox.Checked);

  goverlayform.nvidiaRadioButton.Checked := True;
  AssertEquals('nvidia persisted after checking nvidia', 'nvidia', ReadGpuDriver);
  AssertEquals('gpudriverComboBox synced to 1 (nvidia)', 1, goverlayform.gpudriverComboBox.ItemIndex);
  AssertFalse('forcereflex disabled on nvidia', goverlayform.forcereflexCheckBox.Enabled);
  AssertFalse('spoof unchecked on nvidia', goverlayform.spoofCheckBox.Checked);

  // Exercise dropdown change directly
  goverlayform.gpudriverComboBox.ItemIndex := 0;
  goverlayform.gpudriverComboBoxChange(goverlayform.gpudriverComboBox);
  AssertEquals('mesa persisted after selecting via dropdown', 'mesa', ReadGpuDriver);
  AssertTrue('mesaRadioButton checked after selecting dropdown', goverlayform.mesaRadioButton.Checked);

  goverlayform.gpudriverComboBox.ItemIndex := 1;
  goverlayform.gpudriverComboBoxChange(goverlayform.gpudriverComboBox);
  AssertEquals('nvidia persisted after selecting via dropdown', 'nvidia', ReadGpuDriver);
  AssertTrue('nvidiaRadioButton checked after selecting dropdown', goverlayform.nvidiaRadioButton.Checked);
end;

procedure TGoverlayGuiTests.TestNavigateOptiScalerTab;
begin
  // TControl.Click is protected; invoking OnClick directly exercises the
  // exact .lfm binding -> handler chain, which is what this test verifies.
  AssertTrue('optiscalerLabel.OnClick is bound', Assigned(goverlayform.optiscalerLabel.OnClick));
  goverlayform.nvidiaRadioButton.Checked := True;
  goverlayform.optiscalerLabel.OnClick(goverlayform.optiscalerLabel);
  AssertTrue('optiscaler tab is active after sidebar click',
    goverlayform.goverlayPageControl.ActivePage = goverlayform.optiscalerTabSheet);
  AssertTrue('lossless scaling tab is visible alongside optiscaler',
    goverlayform.losslessScalingTabSheet.TabVisible);
  AssertFalse('forcereflex stays disabled on nvidia after tab click', goverlayform.forcereflexCheckBox.Enabled);
  AssertFalse('spoof stays disabled on nvidia after tab click', goverlayform.spoofCheckBox.Enabled);
end;

procedure TGoverlayGuiTests.TestNavigateLosslessScalingTab;
begin
  goverlayform.optiscalerLabel.OnClick(goverlayform.optiscalerLabel);
  AssertTrue('lossless scaling tab is visible', goverlayform.losslessScalingTabSheet.TabVisible);
  AssertFalse('preview pill is hidden on optiscaler tab initially', goverlayform.FFADock.PreviewVisible);

  // Switch to Lossless Scaling tab
  goverlayform.goverlayPageControl.ActivePage := goverlayform.losslessScalingTabSheet;
  AssertTrue('lossless scaling tab is active',
    goverlayform.goverlayPageControl.ActivePage = goverlayform.losslessScalingTabSheet);
  AssertTrue('preview pill is visible in dock on lossless scaling tab',
    goverlayform.FFADock.PreviewVisible);

  // Switch back to OptiScaler tab
  goverlayform.goverlayPageControl.ActivePage := goverlayform.optiscalerTabSheet;
  AssertTrue('optiscaler tab is active',
    goverlayform.goverlayPageControl.ActivePage = goverlayform.optiscalerTabSheet);
  AssertFalse('preview pill is hidden in dock on optiscaler tab after tab switch',
    goverlayform.FFADock.PreviewVisible);

  // Switch back to Lossless Scaling again
  goverlayform.goverlayPageControl.ActivePage := goverlayform.losslessScalingTabSheet;
  AssertTrue('preview pill is visible again on lossless scaling tab',
    goverlayform.FFADock.PreviewVisible);
end;

procedure TGoverlayGuiTests.TestLosslessScalingEnvVarsGeneration;
var
  Helper: TLosslessScalingTabHelper;
  EnvVars: string;
  DummyDll: string;
  DummyFile: TFileStream;
begin
  Helper := TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper);
  AssertTrue('Lossless helper is assigned', Assigned(Helper));
  
  DummyDll := IsolatedHome + '/.local/share/goverlay/test_lsfg_env.dll';
  ForceDirectories(ExtractFilePath(DummyDll));
  DummyFile := TFileStream.Create(DummyDll, fmCreate);
  DummyFile.Free;
  try
    Helper.DllPathEdit.Text := DummyDll;
    
    // Default 1x (no framegen) -> empty env vars
    Helper.MultiplierTrackBar.Position := 1;
    Helper.MultiplierTrackBar.OnChange(Helper.MultiplierTrackBar);
    EnvVars := Helper.GetActiveEnvVars;
    AssertEquals('1x yields empty env vars', '', EnvVars);
    
    // 2x enabled -> exports LSFG_CONFIG pointing to lsfg.toml
    Helper.MultiplierTrackBar.Position := 2;
    Helper.MultiplierTrackBar.OnChange(Helper.MultiplierTrackBar);
    EnvVars := Helper.GetActiveEnvVars;
    AssertTrue('ENABLE_LSFGVK is present', Pos('ENABLE_LSFGVK=1', EnvVars) > 0);
    AssertTrue('LSFG_CONFIG is present', Pos('LSFG_CONFIG=', EnvVars) > 0);
  finally
    if FileExists(DummyDll) then DeleteFile(DummyDll);
  end;
end;

procedure TGoverlayGuiTests.TestLosslessScalingBgmodConfRoundtrip;
var
  Helper: TLosslessScalingTabHelper;
  DummyDll, TargetConfPath, TargetTomlPath: string;
  Ini: TIniFile;
  DummyFile: TFileStream;
  PrevToolEnabled: Boolean;
begin
  Helper := TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper);
  AssertTrue('Lossless helper is assigned', Assigned(Helper));
  PrevToolEnabled := goverlayform.FNavToolEnabled[2];
  goverlayform.FNavToolEnabled[2] := True;
  
  // Test invalid DLL path status label
  Helper.DllPathEdit.Text := '/nonexistent/path/Lossless.dll';
  AssertTrue('Status label warns when DLL is missing',
    (Pos('Switch Lossless Scaling to lsfg-vk beta branch', Helper.DllStatusLabel.Caption) > 0) or
    (Pos('Install Lossless scaling on steam', Helper.DllStatusLabel.Caption) > 0));
  
  // Create a temporary dummy DLL file to simulate valid Lossless.dll
  DummyDll := IsolatedHome + '/.local/share/goverlay/test_Lossless.dll';
  ForceDirectories(ExtractFilePath(DummyDll));
  DummyFile := TFileStream.Create(DummyDll, fmCreate);
  DummyFile.Free;
  try
    // Set UI values (Position 3 = 3x)
    Helper.DllPathEdit.Text := DummyDll;
    AssertTrue('Status label confirms DLL located', Pos('DLL file located', Helper.DllStatusLabel.Caption) > 0);
    
    Helper.MultiplierTrackBar.Position := 3; // 3x
    Helper.MultiplierTrackBar.OnChange(Helper.MultiplierTrackBar);
    Helper.FlowScaleTrackBar.Position := 85;
    Helper.PerfModeCheckBox.Checked := True;
    Helper.HdrModeCheckBox.Checked := True;
    Helper.NoFp16CheckBox.Checked := True;
    Helper.PacingComboBox.ItemIndex := 0; // vsync
    
    // Verify controls enabled when multiplier > 1
    AssertTrue('FlowScale enabled at 3x', Helper.FlowScaleTrackBar.Enabled);
    AssertTrue('PerfMode enabled at 3x', Helper.PerfModeCheckBox.Enabled);
    
    // Save configuration to bgmod.conf
    Helper.SaveLosslessConfig;
    
    TargetConfPath := goverlayform.GetGameConfigDir(goverlayform.FActiveGameName) + 'bgmod.conf';
    TargetTomlPath := goverlayform.GetGameConfigDir(goverlayform.FActiveGameName) + 'lsfg.toml';
    AssertTrue('bgmod.conf was created', FileExists(TargetConfPath));
    AssertTrue('lsfg.toml was created', FileExists(TargetTomlPath));

    with TStringList.Create do
    try
      LoadFromFile(TargetTomlPath);
      AssertTrue('lsfg.toml contains pascube entry', Pos('exe = "pascube"', Text) > 0);
      AssertTrue('lsfg.toml contains vkcube entry', Pos('exe = "vkcube"', Text) > 0);
      AssertTrue('lsfg.toml contains multiplier 3', Pos('multiplier = 3', Text) > 0);
    finally
      Free;
    end;

    Ini := TIniFile.Create(TargetConfPath);
    try
      AssertEquals('GOVERLAY_LOSSLESS is 1 in [Config]', '1', Ini.ReadString('Config', 'GOVERLAY_LOSSLESS', '0'));
      // Verify [Config] and [Env] do NOT have duplicate LS_* or LSFG_* keys
      AssertEquals('LS_DLL_PATH is not in [Config]', '', Ini.ReadString('Config', 'LS_DLL_PATH', ''));
      AssertEquals('LS_MULTIPLIER is not in [Config]', '', Ini.ReadString('Config', 'LS_MULTIPLIER', ''));
      AssertEquals('LSFG_DLL_PATH is not in [Env]', '', Ini.ReadString('Env', 'LSFG_DLL_PATH', ''));
      AssertEquals('LSFG_MULTIPLIER is not in [Env]', '', Ini.ReadString('Env', 'LSFG_MULTIPLIER', ''));
    finally
      Ini.Free;
    end;
    
    // Test LoadLosslessConfig roundtrip from lsfg.toml
    goverlayform.FLoadingConfig := True;
    try
      Helper.MultiplierTrackBar.Position := 1;
      Helper.PerfModeCheckBox.Checked := False;
    finally
      goverlayform.FLoadingConfig := False;
    end;
    Helper.LoadLosslessConfig;
    AssertEquals('Loaded Multiplier is 3x (Position 3) from lsfg.toml', 3, Helper.MultiplierTrackBar.Position);
    AssertTrue('Loaded PerfMode is True from lsfg.toml', Helper.PerfModeCheckBox.Checked);
    AssertTrue('Loaded NoFp16 is True from lsfg.toml', Helper.NoFp16CheckBox.Checked);
    AssertTrue('NoFp16 hint contains AMD uplift description', Pos('giant performance uplift on AMD GPUs', Helper.NoFp16CheckBox.Hint) > 0);
    AssertTrue('Controls enabled after loading 3x', Helper.FlowScaleTrackBar.Enabled);
    
    // Now test switching Multiplier to 1x (controls remain enabled under imLsfg)
    Helper.MultiplierTrackBar.Position := 1;
    Helper.MultiplierTrackBar.OnChange(Helper.MultiplierTrackBar);
    AssertTrue('FlowScale remains enabled at 1x under imLsfg', Helper.FlowScaleTrackBar.Enabled);
    AssertTrue('PerfMode remains enabled at 1x under imLsfg', Helper.PerfModeCheckBox.Enabled);
    AssertTrue('HdrMode remains enabled at 1x under imLsfg', Helper.HdrModeCheckBox.Enabled);
    AssertTrue('Pacing remains enabled at 1x under imLsfg', Helper.PacingComboBox.Enabled);
    AssertTrue('Gpu remains enabled at 1x under imLsfg', Helper.GpuComboBox.Enabled);
    
    Helper.SaveLosslessConfig;
    
    Ini := TIniFile.Create(TargetConfPath);
    try
      AssertEquals('GOVERLAY_LOSSLESS is 0 in [Config]', '0', Ini.ReadString('Config', 'GOVERLAY_LOSSLESS', '1'));
      AssertEquals('LS_DLL_PATH key is removed from [Config]', '', Ini.ReadString('Config', 'LS_DLL_PATH', ''));
      AssertEquals('LS_MULTIPLIER key is removed from [Config]', '', Ini.ReadString('Config', 'LS_MULTIPLIER', ''));
    finally
      Ini.Free;
    end;
    AssertFalse('lsfg.toml is removed when disabled', FileExists(TargetTomlPath));

    // Test WriteDefaultLsfgToml creates complete template with pascube and vkcube
    Helper.WriteDefaultLsfgToml(goverlayform.GetGameConfigDir(goverlayform.FActiveGameName));
    AssertTrue('Default lsfg.toml created', FileExists(TargetTomlPath));
    with TStringList.Create do
    try
      LoadFromFile(TargetTomlPath);
      AssertTrue('Default lsfg.toml contains pascube entry', Pos('exe = "pascube"', Text) > 0);
      AssertTrue('Default lsfg.toml contains vkcube entry', Pos('exe = "vkcube"', Text) > 0);
    finally
      Free;
    end;
  finally
    goverlayform.FNavToolEnabled[2] := PrevToolEnabled;
    if FileExists(DummyDll) then
      DeleteFile(DummyDll);
  end;
end;

procedure TGoverlayGuiTests.TestLosslessScalingPerGameContextIsolation;
var
  Helper: TLosslessScalingTabHelper;
  DummyDll, GlobalDir, GameDir, GlobalToml, GameToml, GlobalConf, GameConf: string;
  Ini: TIniFile;
  DummyFileSL: TStringList;
  OldRuntimeProfile: Boolean;
begin
  Helper := TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper);
  AssertNotNull('FLosslessScalingHelper is allocated', Helper);
  OldRuntimeProfile := goverlayform.FRuntimeProfile;
  goverlayform.FRuntimeProfile := False;

  GlobalDir := goverlayform.GetGameConfigDir('');
  GameDir   := goverlayform.GetGameConfigDir('TestGameIso');
  if not DirectoryExists(GlobalDir) then ForceDirectories(GlobalDir);
  if not DirectoryExists(GameDir) then ForceDirectories(GameDir);

  DummyDll := IncludeTrailingPathDelimiter(GlobalDir) + 'LosslessIsoTest.dll';
  GlobalToml := IncludeTrailingPathDelimiter(GlobalDir) + 'lsfg.toml';
  GameToml   := IncludeTrailingPathDelimiter(GameDir) + 'lsfg.toml';
  GlobalConf := GlobalDir + 'bgmod.conf';
  GameConf   := GameDir + 'bgmod.conf';

  // Clean up any old test artifacts
  if FileExists(GlobalToml) then DeleteFile(GlobalToml);
  if FileExists(GameToml) then DeleteFile(GameToml);

  DummyFileSL := TStringList.Create;
  try
    DummyFileSL.Text := 'dummy dll content';
    DummyFileSL.SaveToFile(DummyDll);
  finally
    DummyFileSL.Free;
  end;
  try
    // 1. Configure Global Mode with 4x FPS, 80% Flow Scale, PerfMode=True, HdrMode=True
    goverlayform.FActiveGameName := '';
    goverlayform.FLoadingConfig := True;
    try
      Helper.DllPathEdit.Text := DummyDll;
      Helper.MultiplierTrackBar.Position := 4;
      Helper.FlowScaleTrackBar.Position := 80;
      Helper.PerfModeCheckBox.Checked := True;
      Helper.HdrModeCheckBox.Checked := True;
      Helper.NoFp16CheckBox.Checked := True;
      Helper.PacingComboBox.ItemIndex := 1; // none
    finally
      goverlayform.FLoadingConfig := False;
    end;

    Helper.SaveLosslessConfig;

    AssertTrue('Global lsfg.toml created', FileExists(GlobalToml));
    AssertFalse('Game lsfg.toml not created by global save', FileExists(GameToml));

    // 2. Switch to Game Profile and trigger tab show
    goverlayform.FActiveGameName := 'TestGameIso';
    goverlayform.losslessScalingTabSheetShow(nil);

    // Verify game's unconfigured state on screen is default (1x Disabled, 100% flow)
    AssertEquals('Game initial Multiplier is 1x (Disabled)', 1, Helper.MultiplierTrackBar.Position);
    AssertEquals('Game initial FlowScale is 100%', 100, Helper.FlowScaleTrackBar.Position);
    AssertFalse('Game initial PerfMode is False', Helper.PerfModeCheckBox.Checked);
    AssertFalse('Game lsfg.toml was not prematurely created on tab show', FileExists(GameToml));

    // 3. Configure Game Profile with 2x FPS, 60% Flow Scale, PerfMode=False, HdrMode=False
    goverlayform.FLoadingConfig := True;
    try
      Helper.DllPathEdit.Text := DummyDll;
      Helper.MultiplierTrackBar.Position := 2;
      Helper.FlowScaleTrackBar.Position := 60;
      Helper.PerfModeCheckBox.Checked := False;
      Helper.HdrModeCheckBox.Checked := False;
      Helper.NoFp16CheckBox.Checked := True;
      Helper.PacingComboBox.ItemIndex := 0; // vsync
    finally
      goverlayform.FLoadingConfig := False;
    end;

    Helper.SaveLosslessConfig;

    AssertTrue('Game lsfg.toml created after explicit game save', FileExists(GameToml));

    // 4. Switch back to Global mode and trigger tab show
    goverlayform.FActiveGameName := '';
    goverlayform.losslessScalingTabSheetShow(nil);

    // Verify Global values were restored intact
    AssertEquals('Global restored Multiplier is 4x', 4, Helper.MultiplierTrackBar.Position);
    AssertEquals('Global restored FlowScale is 80%', 80, Helper.FlowScaleTrackBar.Position);
    AssertTrue('Global restored PerfMode is True', Helper.PerfModeCheckBox.Checked);
    AssertTrue('Global restored HdrMode is True', Helper.HdrModeCheckBox.Checked);
    AssertEquals('Global restored Pacing is none (1)', 1, Helper.PacingComboBox.ItemIndex);

    // 5. Switch back to Game Profile and verify Game values remain intact
    goverlayform.FActiveGameName := 'TestGameIso';
    goverlayform.losslessScalingTabSheetShow(nil);

    AssertEquals('Game restored Multiplier is 2x', 2, Helper.MultiplierTrackBar.Position);
    AssertEquals('Game restored FlowScale is 60%', 60, Helper.FlowScaleTrackBar.Position);
    AssertFalse('Game restored PerfMode is False', Helper.PerfModeCheckBox.Checked);
    AssertFalse('Game restored HdrMode is False', Helper.HdrModeCheckBox.Checked);
    AssertEquals('Game restored Pacing is vsync (0)', 0, Helper.PacingComboBox.ItemIndex);

  finally
    goverlayform.FActiveGameName := '';
    goverlayform.FRuntimeProfile := OldRuntimeProfile;
    if FileExists(DummyDll) then DeleteFile(DummyDll);
    if FileExists(GlobalToml) then DeleteFile(GlobalToml);
    if FileExists(GameToml) then DeleteFile(GameToml);
    if DirectoryExists(GameDir) then DeleteDirectory(GameDir, False);
  end;
end;

procedure TGoverlayGuiTests.TestLosslessScalingDynamicConfigFileAndLog;
var
  Helper: TLosslessScalingTabHelper;
  ConfigFile, LogFile: string;
begin
  Helper := TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper);
  AssertTrue('Lossless helper is assigned', Assigned(Helper));

  goverlayform.goverlayPageControl.ActivePage := goverlayform.losslessScalingTabSheet;

  // 1. Test lsfg-vk method
  Helper.InterpolationMethod := imLsfg;
  ConfigFile := goverlayform.GetActiveTabConfigFile;
  AssertEquals('lsfg-vk selected opens conf.toml', 'conf.toml', ExtractFileName(ConfigFile));
  LogFile := goverlayform.GetActiveTabLogFile;
  AssertEquals('lsfg-vk selected opens lsfg.log', 'lsfg.log', ExtractFileName(LogFile));

  // 2. Test MAKO method
  Helper.InterpolationMethod := imMako;
  ConfigFile := goverlayform.GetActiveTabConfigFile;
  AssertEquals('MAKO selected opens conf.toml', 'conf.toml', ExtractFileName(ConfigFile));
  LogFile := goverlayform.GetActiveTabLogFile;
  AssertEquals('MAKO selected opens mako.log', 'mako.log', ExtractFileName(LogFile));

  // 3. Test MangoHud tab
  goverlayform.goverlayPageControl.ActivePage := goverlayform.presetTabSheet;
  LogFile := goverlayform.GetActiveTabLogFile;
  AssertEquals('MangoHud preset tab opens mangohud.log', 'mangohud.log', ExtractFileName(LogFile));

  // 4. Test OptiScaler tab with OptiScaler selected
  goverlayform.goverlayPageControl.ActivePage := goverlayform.optiscalerTabSheet;
  if Assigned(goverlayform.optiscalerRadioButton) then
    goverlayform.optiscalerRadioButton.Checked := True;
  if Assigned(goverlayform.dlssenablerRadioButton) then
    goverlayform.dlssenablerRadioButton.Checked := False;
  if Assigned(goverlayform.helixsrRadioButton) then
    goverlayform.helixsrRadioButton.Checked := False;
  LogFile := goverlayform.GetActiveTabLogFile;
  AssertEquals('OptiScaler selected opens optiscaler.log', 'optiscaler.log', ExtractFileName(LogFile));

  // 5. Test OptiScaler tab with DLSS Enabler selected
  if Assigned(goverlayform.optiscalerRadioButton) then
    goverlayform.optiscalerRadioButton.Checked := False;
  if Assigned(goverlayform.dlssenablerRadioButton) then
    goverlayform.dlssenablerRadioButton.Checked := True;
  LogFile := goverlayform.GetActiveTabLogFile;
  AssertEquals('DLSS Enabler selected opens dlss-enabler.log', 'dlss-enabler.log', ExtractFileName(LogFile));

  // 6. Test OptiScaler tab with HelixSR selected
  goverlayform.optiscalerRadioButton.Checked := False;
  goverlayform.dlssenablerRadioButton.Checked := False;
  goverlayform.helixsrRadioButton.Checked := True;
  LogFile := goverlayform.GetActiveTabLogFile;
  AssertEquals('HelixSR selected opens helixsr.log', 'helixsr.log', ExtractFileName(LogFile));

  // 7. Test Lossless Scaling tab with AFMF selected
  goverlayform.goverlayPageControl.ActivePage := goverlayform.losslessScalingTabSheet;
  Helper.InterpolationMethod := imAfmf;
  LogFile := goverlayform.GetActiveTabLogFile;
  AssertEquals('AFMF selected opens afmf.log', 'afmf.log', ExtractFileName(LogFile));

  // 8. Test ReShade tab
  goverlayform.goverlayPageControl.ActivePage := goverlayform.reshadeTabSheet;
  LogFile := goverlayform.GetActiveTabLogFile;
  AssertEquals('ReShade tab opens reshade.log', 'reshade.log', ExtractFileName(LogFile));

  // Reset upscaler selection and lossless method to preserve test isolation
  if Assigned(Helper) then
    Helper.InterpolationMethod := imNone;
  if Assigned(goverlayform.noneUpscalerRadioButton) then
    goverlayform.noneUpscalerRadioButton.Checked := True;
  if Assigned(goverlayform.helixsrRadioButton) then
    goverlayform.helixsrRadioButton.Checked := False;
  if Assigned(goverlayform.optiscalerRadioButton) then
    goverlayform.optiscalerRadioButton.Checked := False;
  if Assigned(goverlayform.dlssenablerRadioButton) then
    goverlayform.dlssenablerRadioButton.Checked := False;
end;

procedure TGoverlayGuiTests.TestLosslessScalingDynamicDllAndMigrationAssistant;
var
  Helper: TLosslessScalingTabHelper;
  DummyDir, DummyLosslessDll, DummyLsfgDll: string;
  UserConfigFile, BackupFile: string;
  ConfigSL: TStringList;
  CfgPath: string;
  OrigUserConfig: string;
  HadOrigUserConfig: Boolean;
  Dialog: TLSFGVkMigrationDialog;
begin
  Helper := TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper);
  AssertTrue('Lossless helper is assigned', Assigned(Helper));

  goverlayform.goverlayPageControl.ActivePage := goverlayform.losslessScalingTabSheet;

  DummyDir := IsolatedHome + '/.local/share/goverlay/test_steam_ls';
  ForceDirectories(DummyDir);
  DummyLosslessDll := IncludeTrailingPathDelimiter(DummyDir) + 'Lossless.dll';
  DummyLsfgDll := IncludeTrailingPathDelimiter(DummyDir) + 'lsfg-vk.dll';

  // 1. Dynamic DLL swapping between lsfg-vk and MAKO
  Helper.DllPathEdit.Text := DummyLosslessDll;
  Helper.InterpolationMethod := imLsfg;
  AssertEquals('Switching to lsfg-vk updates DLL path to lsfg-vk.dll',
    DummyLsfgDll, Helper.DllPathEdit.Text);
  AssertTrue('TextHint reflects lsfg-vk.dll',
    Pos('lsfg-vk.dll', Helper.DllPathEdit.TextHint) > 0);
  AssertTrue('Browse button hint reflects lsfg-vk.dll',
    Pos('lsfg-vk.dll', Helper.BrowseDllBtn.Hint) > 0);

  Helper.InterpolationMethod := imMako;
  AssertEquals('Switching to MAKO updates DLL path to Lossless.dll',
    DummyLosslessDll, Helper.DllPathEdit.Text);
  AssertTrue('TextHint reflects Lossless.dll',
    Pos('Lossless.dll', Helper.DllPathEdit.TextHint) > 0);
  AssertTrue('Browse button hint reflects Lossless.dll',
    Pos('Lossless.dll', Helper.BrowseDllBtn.Hint) > 0);

  // 2. Status label adaptation
  Helper.InterpolationMethod := imLsfg;
  Helper.DllPathEdit.Text := '/nonexistent/dir/lsfg-vk.dll';
  Helper.UpdateDllStatus;
  AssertTrue('Missing lsfg-vk.dll status warns to switch to lsfg-vk beta branch',
    Pos('Switch Lossless Scaling to lsfg-vk beta branch', Helper.DllStatusLabel.Caption) > 0);

  Helper.InterpolationMethod := imMako;
  Helper.DllPathEdit.Text := '/nonexistent/dir/Lossless.dll';
  Helper.UpdateDllStatus;
  AssertTrue('Missing Lossless.dll status warns to install Lossless scaling',
    Pos('Install Lossless scaling on steam', Helper.DllStatusLabel.Caption) > 0);

  // 3. User configuration health check and modernization
  UserConfigFile := IncludeTrailingPathDelimiter(GetUserDir) + '.config/lsfg-vk/conf.toml';
  ForceDirectories(ExtractFilePath(UserConfigFile));
  HadOrigUserConfig := FileExists(UserConfigFile);
  OrigUserConfig := '';
  if HadOrigUserConfig then
  begin
    ConfigSL := TStringList.Create;
    try
      ConfigSL.LoadFromFile(UserConfigFile);
      OrigUserConfig := ConfigSL.Text;
    finally
      ConfigSL.Free;
    end;
  end;

  BackupFile := '';
  try
    ConfigSL := TStringList.Create;
    try
      ConfigSL.Add('# Legacy v1 configuration test');
      ConfigSL.Add('version = 1');
      ConfigSL.Add('pacing = "immediate"');
      ConfigSL.Add('multiplier = 2');
      ConfigSL.SaveToFile(UserConfigFile);

      AssertTrue('CheckUserConfigHealth flags legacy config hazard',
        Helper.CheckUserConfigHealth(CfgPath));

      AssertTrue('ModernizeUserConfig succeeds',
        Helper.ModernizeUserConfig(BackupFile));
      AssertTrue('Backup file was created', FileExists(BackupFile));

      ConfigSL.Clear;
      ConfigSL.LoadFromFile(BackupFile);
      AssertTrue('Backup contains original legacy pacing', Pos('pacing = "immediate"', ConfigSL.Text) > 0);

      ConfigSL.Clear;
      ConfigSL.LoadFromFile(UserConfigFile);
      AssertTrue('Modernized config uses version = 2', Pos('version = 2', ConfigSL.Text) > 0);
      AssertTrue('Modernized config uses pacing = "vsync"', Pos('pacing = "vsync"', ConfigSL.Text) > 0);

      AssertFalse('CheckUserConfigHealth passes on modernized config',
        Helper.CheckUserConfigHealth(CfgPath));
    finally
      ConfigSL.Free;
    end;
  finally
    if (BackupFile <> '') and FileExists(BackupFile) then
      DeleteFile(BackupFile);
    if HadOrigUserConfig then
    begin
      ConfigSL := TStringList.Create;
      try
        ConfigSL.Text := OrigUserConfig;
        ConfigSL.SaveToFile(UserConfigFile);
      finally
        ConfigSL.Free;
      end;
    end
    else if FileExists(UserConfigFile) then
      DeleteFile(UserConfigFile);
  end;

  // 4. Migration Alert Card visibility
  Helper.InterpolationMethod := imMako;
  Helper.UpdateMigrationAlertState;
  AssertFalse('Migration alert card is hidden when MAKO is active', Helper.MigrationAlertCard.Visible);

  // 5. TLSFGVkMigrationDialog instantiation, checks refresh, and lifecycle
  Dialog := TLSFGVkMigrationDialog.Create(nil, Helper);
  try
    AssertNotNull('Dialog created successfully', Dialog);
    Dialog.RefreshAllChecks;
    AssertNotNull('Step1Dot is initialized', Dialog.Step1Dot);
    AssertNotNull('Step1GuideBtn is initialized', Dialog.Step1GuideBtn);
    AssertNotNull('Step1Thumbnail is initialized', Dialog.Step1Thumbnail);
    AssertNotNull('Step2CleanBtn is initialized', Dialog.Step2CleanBtn);
    AssertNotNull('Step4UpdateBtn is initialized', Dialog.Step4UpdateBtn);
  finally
    Dialog.Free;
  end;

  // 6. Test Hamburger Menu integration in popsaveMenu (lsfgMigrationMenuItem)
  AssertNotNull('Hamburger migration menu item is allocated', goverlayform.lsfgMigrationMenuItem);
  AssertEquals('lsfgMigrationMenuItem caption is correct', 'lsfg-vk Migration Assistant', goverlayform.lsfgMigrationMenuItem.Caption);

  // When on Lossless Scaling tab and lsfg-vk is selected -> visible below Open log file
  goverlayform.goverlayPageControl.ActivePage := goverlayform.losslessScalingTabSheet;
  Helper.InterpolationMethod := imLsfg;
  goverlayform.UpdateDockMenuItemsVisibility;
  AssertTrue('Migration menu item is visible in hamburger menu when on Lossless tab and lsfg-vk selected',
    goverlayform.lsfgMigrationMenuItem.Visible);

  // When on Lossless Scaling tab and MAKO is selected -> hidden
  Helper.InterpolationMethod := imMako;
  goverlayform.UpdateDockMenuItemsVisibility;
  AssertFalse('Migration menu item is hidden in hamburger menu when MAKO selected',
    goverlayform.lsfgMigrationMenuItem.Visible);

  // When on Lossless Scaling tab and None is selected -> hidden
  Helper.InterpolationMethod := imNone;
  goverlayform.UpdateDockMenuItemsVisibility;
  AssertFalse('Migration menu item is hidden in hamburger menu when None selected',
    goverlayform.lsfgMigrationMenuItem.Visible);

  // When on another tab (e.g. OptiScaler tab) even if lsfg-vk selected -> hidden
  Helper.InterpolationMethod := imLsfg;
  goverlayform.goverlayPageControl.ActivePage := goverlayform.optiscalerTabSheet;
  goverlayform.UpdateDockMenuItemsVisibility;
  AssertFalse('Migration menu item is hidden in hamburger menu when on another tab',
    goverlayform.lsfgMigrationMenuItem.Visible);

  // 7. Test lsfg-vk Assistant button on the main interface (FrameGenCard row)
  goverlayform.goverlayPageControl.ActivePage := goverlayform.losslessScalingTabSheet;
  Helper.SetInterpolationMethod(imLsfg);
  Helper.ReflowLosslessScalingTab(935);
  AssertNotNull('LsfgAssistantBtn is allocated', Helper.LsfgAssistantBtn);
  AssertEquals('LsfgAssistantBtn caption is correct', 'lsfg-vk Assistant', Helper.LsfgAssistantBtn.Caption);
  AssertTrue('LsfgAssistantBtn is visible in FrameGenCard', Helper.LsfgAssistantBtn.Visible);
  AssertTrue('LsfgAssistantBtn parented to FrameGenCard', Helper.LsfgAssistantBtn.Parent = Helper.FrameGenCard);
  AssertTrue('LsfgAssistantBtn OnClick is assigned', Assigned(Helper.LsfgAssistantBtn.OnClick));

  AssertTrue('LsfgAssistantBtn has valid width and height',
    (Helper.LsfgAssistantBtn.Width >= 120) and (Helper.LsfgAssistantBtn.Height > 0));
  AssertTrue('LsfgAssistantBtn is to the right of DllPathEdit',
    Helper.LsfgAssistantBtn.Left >= Helper.DllPathEdit.Left + Helper.DllPathEdit.Width);
end;

function TGoverlayGuiTests.ReadFileText(const APath: string): string;
var
  Lines: TStringList;
begin
  Result := '';
  if not FileExists(APath) then Exit;
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(APath);
    Result := Lines.Text;
  finally
    Lines.Free;
  end;
end;

procedure TGoverlayGuiTests.NavigateReshadeTab;
begin
  AssertTrue('vkbasaltLabel.OnClick is bound', Assigned(goverlayform.vkbasaltLabel.OnClick));
  goverlayform.vkbasaltLabel.OnClick(goverlayform.vkbasaltLabel);
  goverlayform.goverlayPageControl.ActivePage := goverlayform.reshadeTabSheet;
end;

procedure TGoverlayGuiTests.TestNavigateReshadeTab;
begin
  NavigateReshadeTab;
  AssertTrue('reshade tab is active after navigation',
    goverlayform.goverlayPageControl.ActivePage = goverlayform.reshadeTabSheet);
  AssertTrue('reshade tab is visible',
    goverlayform.reshadeTabSheet.TabVisible);
  AssertFalse('vkbasalt tab is hidden',
    goverlayform.vkbasaltTabSheet.TabVisible);
  AssertTrue('vksumi tab is visible alongside reshade',
    goverlayform.vksumiTabSheet.TabVisible);
end;

procedure TGoverlayGuiTests.TestReShadeTabOrderingAndCardControls;
var
  Helper: TReshadeTabHelper;
begin
  AssertTrue('vkbasaltLabel.OnClick is bound', Assigned(goverlayform.vkbasaltLabel.OnClick));
  goverlayform.vkbasaltLabel.OnClick(goverlayform.vkbasaltLabel);

  AssertTrue('Active page defaults to reshadeTabSheet on Post processing click',
    goverlayform.goverlayPageControl.ActivePage = goverlayform.reshadeTabSheet);
  AssertTrue('reshadeTabSheet is before vkbasaltTabSheet',
    goverlayform.reshadeTabSheet.PageIndex < goverlayform.vkbasaltTabSheet.PageIndex);
  AssertTrue('vkbasaltTabSheet is before vksumiTabSheet',
    goverlayform.vkbasaltTabSheet.PageIndex < goverlayform.vksumiTabSheet.PageIndex);

  AssertTrue('FReshadeHelper is assigned', Assigned(goverlayform.FReshadeHelper));
  Helper := TReshadeTabHelper(goverlayform.FReshadeHelper);
  Helper.AutoConfirmProxyResolution := mrYes;

  // Method Card and controls
  AssertTrue('MethodCard is assigned', Assigned(Helper.MethodCard));
  AssertTrue('NoneRadio is assigned', Assigned(Helper.NoneRadio));
  AssertTrue('ReshadeRadio is assigned', Assigned(Helper.ReshadeRadio));
  AssertTrue('VkBasaltRadio is assigned', Assigned(Helper.VkBasaltRadio));
  AssertTrue('NoneLogoImg is assigned', Assigned(Helper.NoneLogoImg));
  AssertTrue('ReshadeLogoImg is assigned', Assigned(Helper.ReshadeLogoImg));
  AssertTrue('VkBasaltLogoImg is assigned', Assigned(Helper.VkBasaltLogoImg));

  // Verify None method hides effect cards and StatusCard remains hidden
  Helper.SelectMethod(rmNone);
  AssertFalse('ConfigCard is hidden for rmNone', Helper.ConfigCard.Visible);
  AssertFalse('ShadersCard is hidden for rmNone', Helper.ShadersCard.Visible);
  AssertFalse('StatusCard is hidden for rmNone', Helper.StatusCard.Visible);

  // Select ReShade method to test ReShade card controls and ordering
  Helper.SelectMethod(rmReshade);
  AssertTrue('ConfigCard is visible for rmReshade', Helper.ConfigCard.Visible);
  AssertTrue('ShadersCard is visible for rmReshade', Helper.ShadersCard.Visible);
  AssertFalse('StatusCard is hidden for rmReshade', Helper.StatusCard.Visible);

  // Effect cards
  AssertTrue('StatusCard is assigned', Assigned(Helper.StatusCard));
  AssertTrue('ShadersCard is assigned', Assigned(Helper.ShadersCard));
  AssertTrue('ConfigCard is assigned', Assigned(Helper.ConfigCard));
  AssertTrue('MethodCard spans full width', Helper.MethodCard.Width >= goverlayform.reshadeTabSheet.ClientWidth - 20);
  AssertTrue('ConfigCard is positioned below MethodCard', Helper.MethodCard.Top < Helper.ConfigCard.Top);
  AssertTrue('ConfigCard is positioned above ShadersCard', Helper.ConfigCard.Top < Helper.ShadersCard.Top);
  AssertTrue('ShadersCard is positioned above StatusCard', Helper.ShadersCard.Top < Helper.StatusCard.Top);
  AssertTrue('OpenShadersBtn is assigned', Assigned(Helper.OpenShadersBtn));
  AssertTrue('OpenShadersBtn is parented to ShadersCard', Helper.OpenShadersBtn.Parent = Helper.ShadersCard);
  AssertTrue('ProxyComboBox is assigned', Assigned(Helper.ProxyComboBox));
  AssertTrue('HotkeyComboBox is assigned', Assigned(Helper.HotkeyComboBox));
  AssertTrue('ToggleBtn is assigned', Assigned(Helper.ToggleBtn));
  AssertTrue('ToggleBtn parented to ConfigCard', Helper.ToggleBtn.Parent = Helper.ConfigCard);
  AssertEquals('ToggleBtn tag is 7', 7, Helper.ToggleBtn.Tag);

  // Dual software status indicators
  AssertTrue('StatDot is assigned', Assigned(Helper.StatDot));
  AssertTrue('StatDot parented to StatusCard', Helper.StatDot.Parent = Helper.StatusCard);
  AssertTrue('StatNameLbl is assigned', Assigned(Helper.StatNameLbl));
  AssertEquals('StatNameLbl caption is ReShade', 'ReShade', Helper.StatNameLbl.Caption);
  AssertTrue('StatVerLbl is assigned', Assigned(Helper.StatVerLbl));

  AssertTrue('VkStatDot is assigned', Assigned(Helper.VkStatDot));
  AssertTrue('VkStatDot parented to StatusCard', Helper.VkStatDot.Parent = Helper.StatusCard);
  AssertTrue('VkStatNameLbl is assigned', Assigned(Helper.VkStatNameLbl));
  AssertEquals('VkStatNameLbl caption is vkBasalt', 'vkBasalt', Helper.VkStatNameLbl.Caption);
  AssertTrue('VkStatVerLbl is assigned', Assigned(Helper.VkStatVerLbl));

  AssertTrue('UpdateBtn is assigned', Assigned(Helper.UpdateBtn));
  AssertEquals('UpdateBtn caption is Check updates', 'Check updates', Helper.UpdateBtn.Caption);
  AssertEquals('UpdateBtn aligned with ReShade row', 36, Helper.UpdateBtn.Top);
  AssertTrue('UpdateBtn positioned to the right of StatVerLbl', Helper.UpdateBtn.Left >= Helper.StatVerLbl.Left + Helper.StatVerLbl.Width);
  AssertFalse('VersionComboBox is removed', Assigned(Helper.VersionComboBox));
  AssertTrue('VkStatDot is below StatDot', Helper.VkStatDot.Top > Helper.StatDot.Top);

  AssertTrue('OptionsCard is assigned', Assigned(Helper.OptionsCard));

  AssertTrue('dxgi.dll in proxy list', Pos('dxgi.dll', Helper.ProxyComboBox.Items.Text) > 0);
  AssertTrue('d3d11.dll in proxy list', Pos('d3d11.dll', Helper.ProxyComboBox.Items.Text) > 0);
  AssertTrue('d3d12.dll in proxy list', Pos('d3d12.dll', Helper.ProxyComboBox.Items.Text) > 0);
  AssertTrue('d3d9.dll in proxy list', Pos('d3d9.dll', Helper.ProxyComboBox.Items.Text) > 0);
  AssertTrue('opengl32.dll in proxy list', Pos('opengl32.dll', Helper.ProxyComboBox.Items.Text) > 0);

  // Shader packs definition and check files
  AssertEquals('5 shader packs defined', 5, RESHADE_PACK_COUNT);
  AssertEquals('Pack 0 CheckFile is DisplayDepth.fx', 'DisplayDepth.fx', RESHADE_PACKS[0].CheckFile);
  AssertEquals('Pack 1 CheckFile is SweetFX/ASCII.fx', 'SweetFX/ASCII.fx', RESHADE_PACKS[1].CheckFile);
  AssertEquals('Pack 2 CheckFile is qUINT_bloom.fx', 'qUINT_bloom.fx', RESHADE_PACKS[2].CheckFile);
  AssertEquals('Pack 3 CheckFile is Depth_Cues.fx', 'Depth_Cues.fx', RESHADE_PACKS[3].CheckFile);
  AssertEquals('Pack 4 CheckFile is PD80_01B_RT_Correct_Color.fx', 'PD80_01B_RT_Correct_Color.fx', RESHADE_PACKS[4].CheckFile);
  Helper.AutoConfirmProxyResolution := 0;
end;

procedure TGoverlayGuiTests.TestReShadeConfigSaveAndLoad;
var
  Helper: TReshadeTabHelper;
  ReShadeIni, Content, ActualConfPath: string;
  Ini: TIniFile;
begin
  NavigateReshadeTab;
  Helper := TReshadeTabHelper(goverlayform.FReshadeHelper);

  // Configure ReShade via BeginLoad to suppress auto-save triggers
  Helper.BeginLoad;
  Helper.SelectMethod(rmReshade);
  Helper.ProxyComboBox.ItemIndex := 1; // d3d11.dll
  Helper.HotkeyComboBox.ItemIndex := 1; // Shift+F2
  Helper.EndLoad;

  // Save explicitly
  Helper.SaveConfig;

  // Read the actual bgmod.conf path that SaveConfig uses
  ActualConfPath := goverlayform.GetGameConfigDir(goverlayform.FActiveGameName) + 'bgmod.conf';
  AssertTrue('bgmod.conf was created by SaveConfig', FileExists(ActualConfPath));

  Ini := TIniFile.Create(ActualConfPath);
  try
    AssertEquals('GOVERLAY_RESHADE="1" in bgmod.conf', '1', Ini.ReadString('Config', 'GOVERLAY_RESHADE', ''));
    AssertEquals('GOVERLAY_VKBASALT="0" in bgmod.conf', '0', Ini.ReadString('Config', 'GOVERLAY_VKBASALT', ''));
    AssertEquals('RESHADE_DLL="d3d11.dll" in bgmod.conf', 'd3d11.dll', Ini.ReadString('Config', 'RESHADE_DLL', ''));
  finally
    Ini.Free;
  end;

  ReShadeIni := IncludeTrailingPathDelimiter(GetReShadeBasePath) + 'ReShade.ini';
  AssertTrue('ReShade.ini exists in base path', FileExists(ReShadeIni));
  Content := ReadFileText(ReShadeIni);
  AssertTrue('KeyOverlay=113,0,1,0 in ReShade.ini', Pos('113,0,1,0', Content) > 0);

  // Reset controls WITHOUT triggering auto-save, then verify LoadConfig restores saved state
  Helper.BeginLoad;
  Helper.SelectMethod(rmNone);
  Helper.ProxyComboBox.ItemIndex := 0;
  Helper.HotkeyComboBox.ItemIndex := 0;
  Helper.EndLoad;

  Helper.LoadConfig;
  AssertTrue('Method reloaded as ReShade', Helper.SelectedMethod = rmReshade);
  AssertTrue('ReshadeRadio reloaded as checked', Helper.ReshadeRadio.Checked);
  AssertEquals('ProxyComboBox item index restored to 1 (d3d11.dll)', 1, Helper.ProxyComboBox.ItemIndex);
  AssertEquals('HotkeyComboBox item index restored to 1 (Shift+F2)', 1, Helper.HotkeyComboBox.ItemIndex);
  AssertTrue('ToggleBtn caption restored with Shift+F2', Pos('Shift+F2', Helper.ToggleBtn.Caption) > 0);

  // Test capturing key via ApplyCapturedKey
  Helper.ApplyCapturedKey(36, []); // Home
  AssertTrue('ToggleBtn caption updated to Home', Pos('Home', Helper.ToggleBtn.Caption) > 0);
  AssertEquals('HotkeyComboBox synced to index 0 (Home)', 0, Helper.HotkeyComboBox.ItemIndex);

  // Test Proxy DLL change triggers auto-save timer when ReShade is selected
  goverlayform.autoSaveTimer.Enabled := False;
  Helper.ProxyComboBox.ItemIndex := 2; // d3d12.dll
  if Assigned(Helper.ProxyComboBox.OnChange) then
    Helper.ProxyComboBox.OnChange(Helper.ProxyComboBox);
  AssertTrue('autoSaveTimer enabled after ProxyComboBox change', goverlayform.autoSaveTimer.Enabled);
  goverlayform.autoSaveTimer.Enabled := False;

  // Select vkBasalt and verify mutual exclusion
  Helper.SelectMethod(rmVkBasalt);
  Helper.SaveConfig;

  Ini := TIniFile.Create(ActualConfPath);
  try
    AssertEquals('GOVERLAY_RESHADE="0" when vkBasalt active', '0', Ini.ReadString('Config', 'GOVERLAY_RESHADE', ''));
    AssertEquals('GOVERLAY_VKBASALT="1" when vkBasalt active', '1', Ini.ReadString('Config', 'GOVERLAY_VKBASALT', ''));
    AssertEquals('GOVERLAY_VKPOST="0" when vkBasalt active', '0', Ini.ReadString('Config', 'GOVERLAY_VKPOST', ''));
  finally
    Ini.Free;
  end;

  // Select vkPost and verify mutual exclusion + 4th column + redesigned 3-sub-tab UI
  AssertTrue('VkPostRadio exists', Assigned(Helper.VkPostRadio));
  AssertTrue('VkPostLogoImg exists', Assigned(Helper.VkPostLogoImg));
  AssertFalse('VkBasaltSubLbl disables ShowAccelChar', Helper.VkBasaltSubLbl.ShowAccelChar);
  Helper.SelectMethod(rmVkPost);
  Helper.SaveConfig;

  AssertTrue('VkPostHelper exists', Assigned(Helper.VkPostHelper));
  AssertEquals('vkPost has exactly 3 sub-tabs (no Presets tab)', 3, Helper.VkPostHelper.SubTabs.PageCount);
  AssertTrue('Persistent PipelineCard visible on Built-in tab', Helper.VkPostHelper.PipelineCard.Visible);
  Helper.VkPostHelper.SubTabs.ActivePageIndex := 1;
  AssertTrue('Persistent PipelineCard visible on ReShade FX tab', Helper.VkPostHelper.PipelineCard.Visible);
  Helper.VkPostHelper.SubTabs.ActivePageIndex := 2;
  AssertTrue('Persistent PipelineCard visible on Hotkeys tab', Helper.VkPostHelper.PipelineCard.Visible);
  Helper.VkPostHelper.SubTabs.ActivePageIndex := 0;
  AssertEquals('VkPost PipelineCard uses DARK_CARD_BG in dark theme', DARK_CARD_BG, Helper.VkPostHelper.PipelineCard.Color);

  Ini := TIniFile.Create(ActualConfPath);
  try
    AssertEquals('GOVERLAY_RESHADE="0" when vkPost active', '0', Ini.ReadString('Config', 'GOVERLAY_RESHADE', ''));
    AssertEquals('GOVERLAY_VKBASALT="0" when vkPost active', '0', Ini.ReadString('Config', 'GOVERLAY_VKBASALT', ''));
    AssertEquals('GOVERLAY_VKPOST="1" when vkPost active', '1', Ini.ReadString('Config', 'GOVERLAY_VKPOST', ''));
  finally
    Ini.Free;
  end;

  // Toggle to None and verify
  Helper.SelectMethod(rmNone);
  Helper.SaveConfig;

  Ini := TIniFile.Create(ActualConfPath);
  try
    AssertEquals('GOVERLAY_RESHADE="0" after None', '0', Ini.ReadString('Config', 'GOVERLAY_RESHADE', ''));
    AssertEquals('GOVERLAY_VKBASALT="0" after None', '0', Ini.ReadString('Config', 'GOVERLAY_VKBASALT', ''));
    AssertEquals('GOVERLAY_VKPOST="0" after None', '0', Ini.ReadString('Config', 'GOVERLAY_VKPOST', ''));
  finally
    Ini.Free;
  end;
end;

procedure TGoverlayGuiTests.TestReShadeDynamicVersionStatus;
var
  Helper: TReshadeTabHelper;
  BaseDir, BinDir, VerFile: string;
  SL: TStringList;
begin
  NavigateReshadeTab;
  Helper := TReshadeTabHelper(goverlayform.FReshadeHelper);
  AssertTrue('Helper assigned', Assigned(Helper));

  BaseDir := GetReShadeBasePath;
  BinDir := GetReShadeBinPath;
  VerFile := IncludeTrailingPathDelimiter(BaseDir) + 'version.txt';

  // 1. When version.txt contains 6.8.0 and binary exists
  EnsureReShadeDirectories;
  ForceDirectories(GetReShadeShadersPath + '/Shaders');
  SL := TStringList.Create;
  try
    SL.SaveToFile(BinDir + '/ReShade64.dll');
    SL.SaveToFile(BinDir + '/ReShade32.dll');
    SL.Clear;
    SL.Add('6.8.0');
    SL.SaveToFile(VerFile);
  finally
    SL.Free;
  end;

  Helper.RefreshStatus;
  AssertEquals('ReShade tab shows 6.8.0', '6.8.0 (Add-on Edition)', Helper.StatVerLbl.Caption);

  goverlayform.RefreshHomeModuleStatus;
  AssertEquals('Home tab shows 6.8.0', '6.8.0 (Add-on Edition)', goverlayform.FHomeModVerLbls[7].Caption);

  // 2. When version.txt contains 6.4.0
  SL := TStringList.Create;
  try
    SL.Add('6.4.0');
    SL.SaveToFile(VerFile);
  finally
    SL.Free;
  end;

  Helper.RefreshStatus;
  AssertEquals('ReShade tab shows 6.4.0', '6.4.0 (Add-on Edition)', Helper.StatVerLbl.Caption);

  goverlayform.RefreshHomeModuleStatus;
  AssertEquals('Home tab shows 6.4.0', '6.4.0 (Add-on Edition)', goverlayform.FHomeModVerLbls[7].Caption);

  // Cleanup
  if FileExists(VerFile) then DeleteFile(VerFile);
  if FileExists(BinDir + '/ReShade64.dll') then DeleteFile(BinDir + '/ReShade64.dll');
  if FileExists(BinDir + '/ReShade32.dll') then DeleteFile(BinDir + '/ReShade32.dll');
end;

procedure TGoverlayGuiTests.TestReShadeUpdateAvailableUI;
var
  Helper: TReshadeTabHelper;
  BaseDir, BinDir, VerFile: string;
  SL: TStringList;
begin
  NavigateReshadeTab;
  Helper := TReshadeTabHelper(goverlayform.FReshadeHelper);
  AssertTrue('Helper assigned', Assigned(Helper));

  BaseDir := GetReShadeBasePath;
  BinDir := GetReShadeBinPath;
  VerFile := IncludeTrailingPathDelimiter(BaseDir) + 'version.txt';

  EnsureReShadeDirectories;
  ForceDirectories(GetReShadeShadersPath + '/Shaders');
  SL := TStringList.Create;
  try
    SL.SaveToFile(BinDir + '/ReShade64.dll');
    SL.SaveToFile(BinDir + '/ReShade32.dll');
    SL.Clear;
    SL.Add('6.8.0');
    SL.SaveToFile(VerFile);
  finally
    SL.Free;
  end;

  Helper.SetUpdateState(True, '6.9.0');
  AssertTrue('UpdateAvailable flag is True', Helper.UpdateAvailable);
  AssertEquals('ReShade tab shows update arrow', '6.8.0 → 6.9.0 (Add-on Edition)', Helper.StatVerLbl.Caption);
  AssertEquals('ReShade tab label uses CLR_UPDATE', $0044AAFF, Helper.StatVerLbl.Font.Color);
  AssertEquals('UpdateBtn caption changes to Update', 'Update', Helper.UpdateBtn.Caption);
  AssertTrue('UpdateBtn does not overlap StatVerLbl', Helper.UpdateBtn.Left >= Helper.StatVerLbl.Left + Helper.StatVerLbl.Width);
  AssertEquals('Home tab shows update arrow', '6.8.0 → 6.9.0 (Add-on Edition)', goverlayform.FHomeModVerLbls[7].Caption);
  AssertEquals('Home tab label uses CLR_UPDATE', $0044AAFF, goverlayform.FHomeModVerLbls[7].Font.Color);

  // Simulate completing update to 6.9.0
  SL := TStringList.Create;
  try
    SL.Add('6.9.0');
    SL.SaveToFile(VerFile);
  finally
    SL.Free;
  end;

  Helper.RefreshStatus;
  goverlayform.RefreshHomeModuleStatus;
  AssertFalse('UpdateAvailable clears once installed matches remote', Helper.UpdateAvailable);
  AssertEquals('ReShade tab shows 6.9.0', '6.9.0 (Add-on Edition)', Helper.StatVerLbl.Caption);
  AssertEquals('ReShade tab label returns to CYAN_VER', $00F0BE30, Helper.StatVerLbl.Font.Color);
  AssertEquals('UpdateBtn caption returns to Check updates', 'Check updates', Helper.UpdateBtn.Caption);
  AssertEquals('Home tab shows 6.9.0', '6.9.0 (Add-on Edition)', goverlayform.FHomeModVerLbls[7].Caption);

  // Cleanup
  Helper.SetUpdateState(False, '');
  if FileExists(VerFile) then DeleteFile(VerFile);
  if FileExists(BinDir + '/ReShade64.dll') then DeleteFile(BinDir + '/ReShade64.dll');
  if FileExists(BinDir + '/ReShade32.dll') then DeleteFile(BinDir + '/ReShade32.dll');
end;

procedure TGoverlayGuiTests.TestProxyDllMutualExclusionAndResolution;
var
  Helper: TReshadeTabHelper;
  Idx: Integer;
begin
  SeedOptiScalerFiles;
  NavigateReshadeTab;
  Helper := TReshadeTabHelper(goverlayform.FReshadeHelper);
  AssertNotNull('ReShade helper exists', Helper);

  // Setup: ReShade is active and OptiScaler is active
  Helper.SelectMethod(rmReshade);
  goverlayform.FNavToolEnabled[1] := True;
  goverlayform.FNavToolEnabled[2] := True;
  goverlayform.noneUpscalerRadioButton.Checked := False;
  goverlayform.optiscalerRadioButton.Checked := True;

  // Set OptiScaler proxy to dxgi.dll (index 0)
  goverlayform.filenameComboBox.ItemIndex := 0;
  goverlayform.FPreviousFilenameIndex := 0;

  // Set ReShade proxy to d3d11.dll (index 1)
  Helper.ProxyComboBox.ItemIndex := 1;
  Helper.PreviousProxyIndex := 1;

  // --- Scenario 1: ReShade selects dxgi.dll, user declines resolution (mrNo) ---
  Helper.AutoConfirmProxyResolution := mrNo;
  Helper.ProxyComboBox.ItemIndex := 0; // attempt selecting dxgi.dll
  if Assigned(Helper.ProxyComboBox.OnChange) then
    Helper.ProxyComboBox.OnChange(Helper.ProxyComboBox);

  AssertEquals('ReShade ProxyComboBox reverted to previous index 1 (d3d11.dll)', 1, Helper.ProxyComboBox.ItemIndex);
  AssertEquals('OptiScaler remains on dxgi.dll', 0, goverlayform.filenameComboBox.ItemIndex);

  // --- Scenario 2: ReShade selects dxgi.dll, user accepts resolution (mrYes) ---
  Helper.AutoConfirmProxyResolution := mrYes;
  Helper.ProxyComboBox.ItemIndex := 0; // select dxgi.dll
  if Assigned(Helper.ProxyComboBox.OnChange) then
    Helper.ProxyComboBox.OnChange(Helper.ProxyComboBox);

  AssertEquals('ReShade ProxyComboBox accepted index 0 (dxgi.dll)', 0, Helper.ProxyComboBox.ItemIndex);
  AssertEquals('OptiScaler switched to version.dll (index 1)', 1, goverlayform.filenameComboBox.ItemIndex);
  AssertEquals('OptiScaler DLL persisted as version.dll', 'version.dll', ReadBgmodConf('Config', 'DLL'));

  // Reset AutoConfirmProxyResolution
  Helper.AutoConfirmProxyResolution := 0;

  // --- Scenario 3: OptiScaler tries to select dxgi.dll while ReShade is on dxgi.dll ---
  // Currently ReShade has dxgi.dll (index 0). OptiScaler has version.dll (index 1).
  goverlayform.filenameComboBox.ItemIndex := 0; // try dxgi.dll
  if Assigned(goverlayform.filenameComboBox.OnChange) then
    goverlayform.filenameComboBox.OnChange(goverlayform.filenameComboBox);

  AssertEquals('OptiScaler selection blocked and reverted to version.dll', 1, goverlayform.filenameComboBox.ItemIndex);

  // --- Scenario 4: OptiScaler tries to select d3d12.dll while ReShade is on d3d12.dll ---
  Helper.ProxyComboBox.ItemIndex := 2; // d3d12.dll
  Helper.PreviousProxyIndex := 2;
  // OptiScaler has d3d12.dll at index 3 ('d3d12.dll')
  Idx := goverlayform.filenameComboBox.Items.IndexOf('d3d12.dll');
  AssertTrue('OptiScaler has d3d12.dll item', Idx >= 0);
  goverlayform.filenameComboBox.ItemIndex := Idx;
  if Assigned(goverlayform.filenameComboBox.OnChange) then
    goverlayform.filenameComboBox.OnChange(goverlayform.filenameComboBox);

  AssertEquals('OptiScaler selection of d3d12.dll blocked and reverted', 1, goverlayform.filenameComboBox.ItemIndex);

  // --- Scenario 5: ReShade is active on dxgi.dll, user clicks OptiScaler method button ---
  Helper.ProxyComboBox.ItemIndex := 0; // dxgi.dll
  Helper.PreviousProxyIndex := 0;
  // User activates OptiScaler via optiscalerRadioButtonClick
  goverlayform.optiscalerRadioButtonClick(goverlayform.optiscalerRadioButton);
  AssertEquals('OptiScaler defaulted to version.dll when ReShade is on dxgi.dll',
    goverlayform.filenameComboBox.Items.IndexOf('version.dll'), goverlayform.filenameComboBox.ItemIndex);

  // --- Scenario 6: ReShade is None, OptiScaler CAN select dxgi.dll without block ---
  Helper.SelectMethod(rmNone);
  goverlayform.filenameComboBox.ItemIndex := 0; // dxgi.dll
  if Assigned(goverlayform.filenameComboBox.OnChange) then
    goverlayform.filenameComboBox.OnChange(goverlayform.filenameComboBox);
  AssertEquals('OptiScaler allowed to select dxgi.dll when ReShade is None', 0, goverlayform.filenameComboBox.ItemIndex);

  // --- Scenario 7: OptiScaler master toggle is disabled (FNavToolEnabled[2] = False) ---
  // ReShade selects dxgi.dll without triggering conflict dialog or enabling OptiScaler
  Helper.SelectMethod(rmReshade);
  Helper.ProxyComboBox.ItemIndex := 1; // d3d11.dll
  Helper.PreviousProxyIndex := 1;
  goverlayform.SetGameToolEnabled(goverlayform.FActiveGameName, 2, False);
  goverlayform.LoadGameToggleStates;
  goverlayform.filenameComboBox.ItemIndex := 0; // dxgi.dll in combobox
  Helper.AutoConfirmProxyResolution := 0; // No auto-confirm; real prompt would fail or block
  Helper.ProxyComboBox.ItemIndex := 0; // select dxgi.dll
  if Assigned(Helper.ProxyComboBox.OnChange) then
    Helper.ProxyComboBox.OnChange(Helper.ProxyComboBox);
  AssertEquals('ReShade accepts dxgi.dll without conflict prompt when OptiScaler disabled', 0, Helper.ProxyComboBox.ItemIndex);
  AssertFalse('OptiScaler remains inactive', goverlayform.IsOptiScalerActive);

  // --- Scenario 8: Post processing master toggle is disabled (FNavToolEnabled[1] = False) ---
  // OptiScaler / HelixSR selects dxgi.dll without warning toast or being redirected to version.dll
  Helper.ProxyComboBox.ItemIndex := 0; // ReShade configured with dxgi.dll
  Helper.PreviousProxyIndex := 0;
  goverlayform.SetGameToolEnabled(goverlayform.FActiveGameName, 1, False);
  goverlayform.LoadGameToggleStates;
  AssertFalse('IsReshadeActive returns False when Post processing toggle is disabled', goverlayform.IsReshadeActive);

  goverlayform.SetGameToolEnabled(goverlayform.FActiveGameName, 2, True);
  goverlayform.LoadGameToggleStates;
  goverlayform.optiscalerRadioButtonClick(goverlayform.optiscalerRadioButton);
  AssertEquals('OptiScaler defaults to dxgi.dll (not version.dll) when Post processing is OFF',
    goverlayform.filenameComboBox.Items.IndexOf('dxgi.dll'), goverlayform.filenameComboBox.ItemIndex);

  if Assigned(goverlayform.helixsrRadioButton) then
  begin
    goverlayform.helixsrRadioButtonClick(goverlayform.helixsrRadioButton);
    AssertEquals('HelixSR defaults to dxgi.dll (not version.dll) when Post processing is OFF',
      goverlayform.filenameComboBox.Items.IndexOf('dxgi.dll'), goverlayform.filenameComboBox.ItemIndex);
  end;

  // Restore state to avoid leaking active flags into subsequent tests
  goverlayform.SetGameToolEnabled(goverlayform.FActiveGameName, 1, True);
  goverlayform.SetGameToolEnabled(goverlayform.FActiveGameName, 2, True);
  goverlayform.LoadGameToggleStates;
  if Assigned(goverlayform.noneUpscalerRadioButton) then
    goverlayform.noneUpscalerRadioButton.Checked := True;
  if Assigned(goverlayform.optiscalerRadioButton) then
    goverlayform.optiscalerRadioButton.Checked := False;
end;

procedure TGoverlayGuiTests.NavigateVkBasaltTab;
begin
  // Pre-create reshade-shaders so vkbasaltTabSheetShow skips the git clone
  ForceDirectories(IsolatedHome + '/.config/vkBasalt/reshade-shaders');
  AssertTrue('vkbasaltLabel.OnClick is bound', Assigned(goverlayform.vkbasaltLabel.OnClick));
  goverlayform.vkbasaltLabel.OnClick(goverlayform.vkbasaltLabel);
  if Assigned(goverlayform.FReshadeHelper) then
    TReshadeTabHelper(goverlayform.FReshadeHelper).SelectMethod(rmVkBasalt);
end;

procedure TGoverlayGuiTests.NavigateVkSumiTab;
begin
  // vkSumi has no sidebar label; it is a sibling tab next to ReShade.
  // Switching pages fires vkSumiTabSheetShow -> LoadVkSumiConfig.
  NavigateReshadeTab;
  goverlayform.goverlayPageControl.ActivePage := goverlayform.vksumiTabSheet;
  goverlayform.UpdateToolMissingDependencyBanners;
end;

procedure TGoverlayGuiTests.TestNavigateVkBasaltTab;
begin
  NavigateVkBasaltTab;
  AssertTrue('reshade tab is active after navigation',
    goverlayform.goverlayPageControl.ActivePage = goverlayform.reshadeTabSheet);
  AssertTrue('reshade tab is visible',
    goverlayform.reshadeTabSheet.TabVisible);
  AssertFalse('vkbasalt tab is hidden from tab bar',
    goverlayform.vkbasaltTabSheet.TabVisible);
  AssertTrue('vksumi tab becomes visible alongside reshade',
    goverlayform.vksumiTabSheet.TabVisible);
  AssertTrue('FVkToggleCard assigned',
    Assigned(goverlayform.FVkToggleCard));
  AssertFalse('FVkToggleCard is hidden when vkBasalt method selected',
    goverlayform.FVkToggleCard.Visible);
  AssertTrue('MethodCard spans full width',
    TReshadeTabHelper(goverlayform.FReshadeHelper).MethodCard.Width >= goverlayform.reshadeTabSheet.ClientWidth - 20);
  AssertTrue('FVkReshadeCard is below MethodCard',
    goverlayform.FVkReshadeCard.Top >= TReshadeTabHelper(goverlayform.FReshadeHelper).MethodCard.Top + TReshadeTabHelper(goverlayform.FReshadeHelper).MethodCard.Height);
  AssertFalse('FVkReshadeSyncBtn is removed',
    Assigned(goverlayform.FVkReshadeSyncBtn));
end;

procedure TGoverlayGuiTests.TestVkBasaltCasToggleSave;
var
  ConfPath, Content: string;
begin
  NavigateVkBasaltTab;
  ConfPath := IsolatedHome + '/.config/vkBasalt/vkBasalt.conf';

  // CAS off -> save -> conf must not list cas in effects
  goverlayform.casTrackBar.Position := 0;
  goverlayform.saveBitBtn.OnClick(goverlayform.saveBitBtn);
  Content := ReadFileText(ConfPath);
  AssertFalse('cas absent from effects at position 0', Pos('effects = cas', Content) > 0);

  // CAS on -> save -> conf lists cas in effects exactly once, without path mapping
  goverlayform.casTrackBar.Position := 5;
  goverlayform.saveBitBtn.OnClick(goverlayform.saveBitBtn);
  Content := ReadFileText(ConfPath);
  AssertTrue('cas present in effects at position 5', Pos('effects = cas' + LineEnding, Content) > 0);
  AssertFalse('cas not duplicated as cas:cas', Pos('cas:cas', Content) > 0);
  AssertFalse('cas not mapped as reshade shader file', Pos('cas =', Content) > 0);
  AssertEquals('acteffectsListBox not populated with cas', 0, goverlayform.acteffectsListBox.Items.Count);
end;

procedure TGoverlayGuiTests.TestNavigateVkSumiTab;
begin
  NavigateVkSumiTab;
  AssertTrue('vksumi tab is active',
    goverlayform.goverlayPageControl.ActivePage = goverlayform.vksumiTabSheet);
  AssertEquals('vksumi tab sheet caption is Color Grading', 'Color Grading', goverlayform.vksumiTabSheet.Caption);
  AssertTrue('vksumi trackbars were built', Assigned(goverlayform.FVsTrackbars[0]));
  AssertEquals('vksumiTabSheet background matches dark tab color',
    RGBToColor(22, 26, 40), goverlayform.vksumiTabSheet.Color);
  AssertEquals('FVsScrollBox background matches dark tab color',
    RGBToColor(22, 26, 40), goverlayform.FVsScrollBox.Color);
  AssertEquals('FVsBgPanel background matches dark tab color',
    RGBToColor(22, 26, 40), goverlayform.FVsBgPanel.Color);
end;

procedure TGoverlayGuiTests.TestVkSumiContrastSaveAndRestore;
var
  ConfPath, Content: string;
begin
  NavigateVkSumiTab;
  ConfPath := IsolatedHome + '/.config/vkSumi/vkSumi.conf';

  // Enable vkSumi master toggle so the controls are editable and saving marks the tool active
  goverlayform.FLoadingConfig := True;
  try
    goverlayform.FVsMasterToggle.Checked := True;
  finally
    goverlayform.FLoadingConfig := False;
  end;

  // Contrast (index 1) to 150 -> 0.5 -> save via global Save button
  goverlayform.FVsTrackbars[1].Position := 150;
  goverlayform.saveBitBtn.OnClick(goverlayform.saveBitBtn);
  Content := ReadFileText(ConfPath);
  AssertTrue('contrast = 0.5 persisted', Pos('contrast = 0.5', Content) > 0);
  AssertEquals('GOVERLAY_VKSUMI is 1 when contrast is customized', '1', ReadBgmodConf('Config', 'GOVERLAY_VKSUMI'));

  // Restore defaults -> contrast back to 0.0 (falsifiable both directions)
  AssertTrue('restore button bound', Assigned(goverlayform.FVsRestoreBtn));
  AssertTrue('restore button OnClick bound', Assigned(goverlayform.FVsRestoreBtn.OnClick));
  goverlayform.FVsRestoreBtn.OnClick(goverlayform.FVsRestoreBtn);
  goverlayform.saveBitBtn.OnClick(goverlayform.saveBitBtn);
  Content := ReadFileText(ConfPath);
  AssertTrue('contrast = 0.0 after restore', Pos('contrast = 0.0', Content) > 0);
  AssertTrue('enabled = true after restore', Pos('enabled     = true', Content) > 0);
  AssertEquals('GOVERLAY_VKSUMI remains 1 when enabled after restoring defaults', '1', ReadBgmodConf('Config', 'GOVERLAY_VKSUMI'));
end;

// ────────────────────────── OptiScaler tab - full coverage ──────────────────────────

procedure TGoverlayGuiTests.NavigateOptiScalerTab;
begin
  AssertTrue('optiscalerLabel.OnClick is bound', Assigned(goverlayform.optiscalerLabel.OnClick));
  goverlayform.optiscalerLabel.OnClick(goverlayform.optiscalerLabel);
end;

function TGoverlayGuiTests.OptiIniPath: string;
begin
  Result := IsolatedHome + '/.local/share/goverlay/gameconfig/global/OptiScaler.ini';
end;

function TGoverlayGuiTests.FakeIniPath: string;
begin
  Result := IsolatedHome + '/.local/share/goverlay/gameconfig/global/fakenvapi.ini';
end;

function TGoverlayGuiTests.BgmodConfPath: string;
begin
  Result := IsolatedHome + '/.local/share/goverlay/gameconfig/global/bgmod.conf';
end;

procedure TGoverlayGuiTests.SeedOptiScalerFiles;
var
  F: TextFile;
begin
  // SaveOptiScalerConfigCore only updates OptiScaler.ini / fakenvapi.ini when
  // they already exist (TConfigFile.Load gate) - seed realistic fixtures.
  ForceDirectories(ExtractFilePath(OptiIniPath));

  AssignFile(F, OptiIniPath);
  Rewrite(F);
  WriteLn(F, '[Menu]');
  WriteLn(F, 'ShortcutKey=auto');
  WriteLn(F, 'Scale=auto');
  WriteLn(F);
  WriteLn(F, '[Upscalers]');
  WriteLn(F, 'Dx11Upscaler=auto');
  WriteLn(F, 'Dx12Upscaler=auto');
  WriteLn(F, 'VulkanUpscaler=auto');
  WriteLn(F);
  WriteLn(F, '[Spoofing]');
  WriteLn(F, 'Dxgi=auto');
  WriteLn(F, 'OverrideNvapiDll=auto');
  WriteLn(F);
  WriteLn(F, '[Plugins]');
  WriteLn(F, 'LoadAsiPlugins=auto');
  WriteLn(F);
  WriteLn(F, '[FSR]');
  WriteLn(F, 'Fsr4Update=auto');
  WriteLn(F, 'FsrAgilitySDKUpgrade=auto');
  WriteLn(F, 'Fsr4ForceEnableInt8=false');
  CloseFile(F);

  AssignFile(F, FakeIniPath);
  Rewrite(F);
  WriteLn(F, 'force_reflex=0');
  WriteLn(F, 'force_latencyflex=0');
  WriteLn(F, 'latencyflex_mode=0');
  WriteLn(F, 'enable_trace_logs=0');
  CloseFile(F);

  // Also seed pristine cache template in optiscaler-stable
  ForceDirectories(IsolatedHome + '/.local/share/goverlay/optiscaler-stable');
  AssignFile(F, IsolatedHome + '/.local/share/goverlay/optiscaler-stable/OptiScaler.ini');
  Rewrite(F);
  WriteLn(F, '[Menu]');
  WriteLn(F, 'ShortcutKey=auto');
  CloseFile(F);

  AssignFile(F, IsolatedHome + '/.local/share/goverlay/optiscaler-stable/fakenvapi.ini');
  Rewrite(F);
  WriteLn(F, 'force_reflex=0');
  WriteLn(F, 'force_latencyflex=0');
  WriteLn(F, 'latencyflex_mode=0');
  WriteLn(F, 'enable_trace_logs=0');
  CloseFile(F);
end;

function TGoverlayGuiTests.ReadBgmodConf(const ASection, AKey: string): string;
var
  Ini: TIniFile;
begin
  Result := '';
  if not FileExists(BgmodConfPath) then Exit;
  Ini := TIniFile.Create(BgmodConfPath);
  try
    Result := Ini.ReadString(ASection, AKey, '');
  finally
    Ini.Free;
  end;
end;

procedure TGoverlayGuiTests.SaveOpti;
begin
  // No navigation here: switching to the tab reloads config from disk and
  // would clobber the control state just set by the test. Tests navigate
  // once up front, then set controls, then save.
  goverlayform.saveBitBtn.OnClick(goverlayform.saveBitBtn);
end;

procedure TGoverlayGuiTests.TestOptiMenuScaleSave;
var
  Content: string;
begin
  SeedOptiScalerFiles;
  NavigateOptiScalerTab;
  AssertTrue('menuscaleComboBox assigned', Assigned(goverlayform.menuscaleComboBox));
  AssertFalse('menuscaleComboBox should be hidden', goverlayform.menuscaleComboBox.Visible);
  AssertFalse('menuLabel should be hidden', goverlayform.menuLabel.Visible);
  AssertEquals('menuscaleComboBox item 0 is auto', 'auto', goverlayform.menuscaleComboBox.Items[0]);
  AssertEquals('menuscaleComboBox item 1 is 1.0', '1.0', goverlayform.menuscaleComboBox.Items[1]);
  AssertEquals('menuscaleComboBox default is auto (index 0)', 0, goverlayform.menuscaleComboBox.ItemIndex);

  // Set to 1.5 (index 6)
  goverlayform.menuscaleComboBox.ItemIndex := 6;
  SaveOpti;
  Content := ReadFileText(OptiIniPath);
  AssertTrue('Scale=1.5 persisted', Pos('Scale=1.5', Content) > 0);

  // Set to 1.0 (index 1)
  goverlayform.menuscaleComboBox.ItemIndex := 1;
  SaveOpti;
  Content := ReadFileText(OptiIniPath);
  AssertTrue('Scale=1.0 persisted', Pos('Scale=1.0', Content) > 0);

  // Set back to auto (index 0)
  goverlayform.menuscaleComboBox.ItemIndex := 0;
  SaveOpti;
  Content := ReadFileText(OptiIniPath);
  AssertTrue('Scale=auto persisted', Pos('Scale=auto', Content) > 0);
end;

procedure TGoverlayGuiTests.TestOptiShortcutKeySave;
var
  Content: string;
begin
  SeedOptiScalerFiles;
  NavigateOptiScalerTab;
  goverlayform.shortcutkeyComboBox.Text := '0x2d';
  SaveOpti;
  Content := ReadFileText(OptiIniPath);
  AssertTrue('ShortcutKey=0x2d persisted', Pos('ShortcutKey=0x2d', Content) > 0);

  goverlayform.shortcutkeyComboBox.Text := 'auto';
  SaveOpti;
  Content := ReadFileText(OptiIniPath);
  AssertTrue('ShortcutKey=auto persisted', Pos('ShortcutKey=auto', Content) > 0);
end;

procedure TGoverlayGuiTests.TestOptiSpoofToggleSave;
var
  Content: string;
begin
  SeedOptiScalerFiles;
  NavigateOptiScalerTab;
  goverlayform.mesaRadioButton.Checked := True; // spoof only enabled on mesa
  goverlayform.spoofCheckBox.Checked := False;
  SaveOpti;
  Content := ReadFileText(OptiIniPath);
  AssertTrue('Dxgi=false persisted', Pos('Dxgi=false', Content) > 0);

  goverlayform.spoofCheckBox.Checked := True;
  SaveOpti;
  Content := ReadFileText(OptiIniPath);
  AssertTrue('Dxgi=auto persisted', Pos('Dxgi=auto', Content) > 0);
end;

procedure TGoverlayGuiTests.TestOptiOverrideNvapiSave;
var
  Content: string;
begin
  SeedOptiScalerFiles;
  NavigateOptiScalerTab;
  goverlayform.overrideCheckBox.Checked := True;
  SaveOpti;
  Content := ReadFileText(OptiIniPath);
  AssertTrue('OverrideNvapiDll=true persisted', Pos('OverrideNvapiDll=true', Content) > 0);

  goverlayform.overrideCheckBox.Checked := False;
  SaveOpti;
  Content := ReadFileText(OptiIniPath);
  AssertTrue('OverrideNvapiDll=auto persisted', Pos('OverrideNvapiDll=auto', Content) > 0);
end;

procedure TGoverlayGuiTests.TestOptiPatcherToggleSave;
var
  Content: string;
begin
  SeedOptiScalerFiles;
  NavigateOptiScalerTab;
  AssertTrue('optipatcher defaults to checked', goverlayform.optipatcherCheckBox.Checked);

  goverlayform.optipatcherCheckBox.Checked := True;
  SaveOpti;
  Content := ReadFileText(OptiIniPath);
  AssertTrue('LoadAsiPlugins=true persisted', Pos('LoadAsiPlugins=true', Content) > 0);

  goverlayform.optipatcherCheckBox.Checked := False;
  SaveOpti;
  Content := ReadFileText(OptiIniPath);
  AssertTrue('LoadAsiPlugins=false persisted', Pos('LoadAsiPlugins=false', Content) > 0);

  NavigateOptiScalerTab;
  AssertFalse('optipatcher explicit deactivation remembered', goverlayform.optipatcherCheckBox.Checked);
end;

procedure TGoverlayGuiTests.TestOptiLogLevelSelector;
var
  Content: string;
begin
  SeedOptiScalerFiles;
  NavigateOptiScalerTab;

  // 1. Controls existence, visibility, items, and hint
  AssertTrue('loglevelComboBox assigned', Assigned(goverlayform.loglevelComboBox));
  AssertTrue('loglevelLabel assigned', Assigned(goverlayform.loglevelLabel));
  AssertFalse('loglevelComboBox hidden', goverlayform.loglevelComboBox.Visible);
  AssertFalse('loglevelLabel hidden', goverlayform.loglevelLabel.Visible);
  AssertEquals('loglevelComboBox item count is 5', 5, goverlayform.loglevelComboBox.Items.Count);
  AssertEquals('item 0 is 0 - Trace', '0 - Trace', goverlayform.loglevelComboBox.Items[0]);
  AssertEquals('item 1 is 1 - Debug', '1 - Debug', goverlayform.loglevelComboBox.Items[1]);
  AssertEquals('item 2 is 2 - Info (Default)', '2 - Info (Default)', goverlayform.loglevelComboBox.Items[2]);
  AssertEquals('item 3 is 3 - Warning', '3 - Warning', goverlayform.loglevelComboBox.Items[3]);
  AssertEquals('item 4 is 4 - Error', '4 - Error', goverlayform.loglevelComboBox.Items[4]);
  AssertEquals('default item index is 2 (Info)', 2, goverlayform.loglevelComboBox.ItemIndex);
  AssertTrue('tooltip warning present', Pos('Trace', goverlayform.loglevelComboBox.Hint) > 0);

  // 2. Select 1 - Debug (index 1) and test auto-save
  goverlayform.loglevelComboBox.ItemIndex := 1;
  goverlayform.loglevelComboBoxChange(goverlayform.loglevelComboBox);
  AssertTrue('autoSaveTimer enabled after loglevelComboBox change', goverlayform.autoSaveTimer.Enabled);
  goverlayform.autoSaveTimer.Enabled := False;
  goverlayform.TriggerAutoSave;

  Content := ReadFileText(OptiIniPath);
  AssertTrue('LogLevel=1 persisted in OptiScaler.ini', Pos('LogLevel=1', Content) > 0);

  // Reload tab and verify index 1 restored
  NavigateOptiScalerTab;
  AssertEquals('reloaded item index is 1 (Debug)', 1, goverlayform.loglevelComboBox.ItemIndex);

  // 3. Select 4 - Error (index 4) and test auto-save
  goverlayform.loglevelComboBox.ItemIndex := 4;
  goverlayform.loglevelComboBoxChange(goverlayform.loglevelComboBox);
  AssertTrue('autoSaveTimer enabled after selecting 4 - Error', goverlayform.autoSaveTimer.Enabled);
  goverlayform.autoSaveTimer.Enabled := False;
  goverlayform.TriggerAutoSave;

  Content := ReadFileText(OptiIniPath);
  AssertTrue('LogLevel=4 persisted in OptiScaler.ini', Pos('LogLevel=4', Content) > 0);

  // Reload tab and verify index 4 restored
  NavigateOptiScalerTab;
  AssertEquals('reloaded item index is 4 (Error)', 4, goverlayform.loglevelComboBox.ItemIndex);

  // 4. Select 2 - Info (index 2) and Save
  goverlayform.loglevelComboBox.ItemIndex := 2;
  goverlayform.loglevelComboBoxChange(goverlayform.loglevelComboBox);
  goverlayform.autoSaveTimer.Enabled := False;
  goverlayform.TriggerAutoSave;

  Content := ReadFileText(OptiIniPath);
  AssertTrue('LogLevel=2 persisted in OptiScaler.ini', Pos('LogLevel=2', Content) > 0);
end;

procedure TGoverlayGuiTests.TestOptiFsrVersionSelector;
var
  VarsPath, Content, IniContent, FsrBase: string;
  SL: TStringList;
  F: TextFile;
begin
  SeedOptiScalerFiles;

  // Seed the FSR4 cache directories so the combo is populated from disk in a
  // deterministic order (Latest, 4.1.1b, 4.0.2c). Also create an empty 4.1.2
  // directory to verify that empty directories without DLLs are excluded.
  FsrBase := IncludeTrailingPathDelimiter(GetFSR4BasePath);
  ForceDirectories(FsrBase + 'Latest');
  ForceDirectories(FsrBase + '4.1.2');
  ForceDirectories(FsrBase + '4.1.1b');
  AssignFile(F, FsrBase + '4.1.1b' + PathDelim + 'amdvkffx64.dll');
  Rewrite(F); WriteLn(F, 'dummy amdvkffx64'); CloseFile(F);
  AssignFile(F, FsrBase + '4.1.1b' + PathDelim + 'amdxcffx64.dll');
  Rewrite(F); WriteLn(F, 'dummy amdxcffx64'); CloseFile(F);
  ForceDirectories(FsrBase + '4.0.2c');
  AssignFile(F, FsrBase + '4.0.2c' + PathDelim + 'amd_fidelityfx_upscaler_dx12.dll');
  Rewrite(F); WriteLn(F, 'dummy 4.0.2c'); CloseFile(F);

  NavigateOptiScalerTab;

  // 1. Controls existence, visibility, and items
  AssertTrue('fsrversionComboBox assigned', Assigned(goverlayform.fsrversionComboBox));
  AssertTrue('fsrversionLabel assigned', Assigned(goverlayform.fsrversionLabel));
  AssertTrue('fsrversionComboBox visible', goverlayform.fsrversionComboBox.Visible);
  AssertTrue('fsrversionLabel visible', goverlayform.fsrversionLabel.Visible);
  AssertEquals('fsrversionComboBox item count is 3 (empty 4.1.2 excluded)', 3, goverlayform.fsrversionComboBox.Items.Count);
  AssertEquals('item 0 is Latest', 'Latest', goverlayform.fsrversionComboBox.Items[0]);
  AssertEquals('item 1 is 4.1.1b', '4.1.1b', goverlayform.fsrversionComboBox.Items[1]);
  AssertEquals('item 2 is 4.0.2c', '4.0.2c', goverlayform.fsrversionComboBox.Items[2]);
  AssertEquals('empty 4.1.2 not listed', -1, goverlayform.fsrversionComboBox.Items.IndexOf('4.1.2'));
  AssertEquals('default item index is 0 (Latest)', 0, goverlayform.fsrversionComboBox.ItemIndex);

  VarsPath := IsolatedHome + '/.local/share/goverlay/gameconfig/global/goverlay.vars';

  // 2. Select 4.1.1b (index 1) and test auto-save + DLL deployment
  goverlayform.fsrversionComboBox.ItemIndex := 1;
  goverlayform.fsrversionComboBoxChange(goverlayform.fsrversionComboBox);
  AssertTrue('autoSaveTimer enabled after fsrversionComboBox change', goverlayform.autoSaveTimer.Enabled);
  goverlayform.autoSaveTimer.Enabled := False;
  goverlayform.TriggerAutoSave;

  // Trigger channel change handler to verify combobox stays at index 1 and visible
  if Assigned(goverlayform.optversionComboBox.OnChange) then
    goverlayform.optversionComboBox.OnChange(goverlayform.optversionComboBox);
  goverlayform.autoSaveTimer.Enabled := False;
  AssertEquals('item index remains 1 after channel switch', 1, goverlayform.fsrversionComboBox.ItemIndex);
  AssertTrue('fsrversionComboBox remains visible after channel switch', goverlayform.fsrversionComboBox.Visible);

  AssertTrue('goverlay.vars exists after auto-save', FileExists(VarsPath));
  Content := ReadFileText(VarsPath);
  AssertTrue('fsrversion=4.1.1b persisted in goverlay.vars', Pos('fsrversion=4.1.1b', Content) > 0);

  SaveOpti;
  AssertTrue('amdvkffx64.dll copied for 4.1.1b',
    FileExists(IsolatedHome + '/.local/share/goverlay/gameconfig/global/amdvkffx64.dll'));
  AssertTrue('amdxcffx64.dll copied for 4.1.1b',
    FileExists(IsolatedHome + '/.local/share/goverlay/gameconfig/global/amdxcffx64.dll'));
  IniContent := ReadFileText(OptiIniPath);
  AssertTrue('Fsr4Update=auto preserved for driver-DLL 4.1.1b', Pos('Fsr4Update=auto', IniContent) > 0);

  // Reload tab and verify index 1 restored
  NavigateOptiScalerTab;
  AssertEquals('reloaded item index is 1 (4.1.1b)', 1, goverlayform.fsrversionComboBox.ItemIndex);

  // 3. Select 4.0.2c (index 2) and test auto-save
  goverlayform.fsrversionComboBox.ItemIndex := 2;
  goverlayform.fsrversionComboBoxChange(goverlayform.fsrversionComboBox);
  AssertTrue('autoSaveTimer enabled after selecting 4.0.2c', goverlayform.autoSaveTimer.Enabled);
  goverlayform.autoSaveTimer.Enabled := False;
  goverlayform.TriggerAutoSave;
  Content := ReadFileText(VarsPath);
  AssertTrue('fsrversion=4.0.2c persisted in goverlay.vars', Pos('fsrversion=4.0.2c', Content) > 0);
  SaveOpti;
  IniContent := ReadFileText(OptiIniPath);
  AssertTrue('Fsr4Update=false written for pinned SDK 4.0.2c', Pos('Fsr4Update=false', IniContent) > 0);

  // Reload tab and verify index 2 restored
  NavigateOptiScalerTab;
  AssertEquals('reloaded item index is 2 (4.0.2c)', 2, goverlayform.fsrversionComboBox.ItemIndex);

  // 4. Select Latest (index 0) and Save
  goverlayform.fsrversionComboBox.ItemIndex := 0;
  SaveOpti;
  Content := ReadFileText(VarsPath);
  AssertTrue('fsrversion=Latest persisted in goverlay.vars', Pos('fsrversion=Latest', Content) > 0);
  IniContent := ReadFileText(OptiIniPath);
  AssertTrue('FsrAgilitySDKUpgrade=true persisted for Latest', Pos('FsrAgilitySDKUpgrade=true', IniContent) > 0);
  AssertTrue('Fsr4Update=auto persisted for Latest', Pos('Fsr4Update=auto', IniContent) > 0);

  // Reload tab and verify index 0 restored
  NavigateOptiScalerTab;
  AssertEquals('reloaded item index is 0 (Latest)', 0, goverlayform.fsrversionComboBox.ItemIndex);

  // 5. Test backwards compatibility with legacy "4.0.2c INT8"
  SL := TStringList.Create;
  try
    SL.Add('fsrversion=4.0.2c INT8');
    SL.SaveToFile(VarsPath);
  finally
    SL.Free;
  end;
  NavigateOptiScalerTab;
  AssertEquals('legacy 4.0.2c INT8 maps to index 2', 2, goverlayform.fsrversionComboBox.ItemIndex);

  // 6. Per-game profile save must preserve fsrversion=4.0.2c and 4.0.2c DLL
  // even when optiscaler-stable/goverlay.vars carries fsrversion=4.1.1.
  ForceDirectories(IsolatedHome + '/.local/share/goverlay/optiscaler-stable');
  SL := TStringList.Create;
  try
    SL.Add('OptiScalerVersion=stable-0.9.5');
    SL.Add('fsrversion=4.1.1');
    SL.SaveToFile(IsolatedHome + '/.local/share/goverlay/optiscaler-stable/goverlay.vars');
  finally
    SL.Free;
  end;
  ForceDirectories(IsolatedHome + '/.local/share/goverlay/gameconfig/ControlTest');
  goverlayform.FActiveGameName := 'ControlTest';
  try
    goverlayform.fsrversionComboBox.ItemIndex := 2; // 4.0.2c
    SaveOpti;
    VarsPath := IsolatedHome + '/.local/share/goverlay/gameconfig/ControlTest/goverlay.vars';
    Content := ReadFileText(VarsPath);
    AssertTrue('per-game fsrversion=4.0.2c preserved after CopyOptiScalerGameFiles',
      Pos('fsrversion=4.0.2c', Content) > 0);
    AssertTrue('per-game 4.0.2c DLL matches source',
      Pos('dummy 4.0.2c', ReadFileText(IsolatedHome + '/.local/share/goverlay/gameconfig/ControlTest/amd_fidelityfx_upscaler_dx12.dll')) > 0);
  finally
    goverlayform.FActiveGameName := '';
  end;
end;

procedure TGoverlayGuiTests.TestCustomFsrBuildImport;
var
  FsrBase, CustomDll, DummyTxtFile, MultiDir, ErrMsg, VarsPath, Content: string;
  F: TextFile;
begin
  SeedOptiScalerFiles;
  FsrBase := IncludeTrailingPathDelimiter(GetFSR4BasePath);
  ForceDirectories(FsrBase + 'Latest');

  NavigateOptiScalerTab;

  // 1. Verify FsrImportBtn control presence and initial state
  AssertTrue('FsrImportBtn assigned', Assigned(TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).FsrImportBtn));
  AssertTrue('FsrImportBtn visible', TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).FsrImportBtn.Visible);
  AssertEquals('FsrImportBtn caption is +', '+', TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).FsrImportBtn.Caption);
  AssertEquals('FsrImportBtn height matches fsrversionComboBox height',
    goverlayform.fsrversionComboBox.Height,
    TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).FsrImportBtn.Height);
  AssertEquals('FsrImportBtn top matches fsrversionComboBox top',
    goverlayform.fsrversionComboBox.Top,
    TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).FsrImportBtn.Top);

  // 2. Test ImportCustomFsrBuild validation
  CustomDll := IsolatedHome + '/custom_deck_int8.dll';
  AssignFile(F, CustomDll); Rewrite(F); WriteLn(F, 'dummy_deck_dll'); CloseFile(F);

  DummyTxtFile := IsolatedHome + '/not_a_dll.txt';
  AssignFile(F, DummyTxtFile); Rewrite(F); WriteLn(F, 'text'); CloseFile(F);

  // Empty version name rejected
  AssertFalse('Empty version rejected', ImportCustomFsrBuild(CustomDll, '', ErrMsg));
  AssertTrue('ErrMsg mentions empty', Pos('empty', ErrMsg) > 0);

  // Reserved names rejected
  AssertFalse('Reserved Latest rejected', ImportCustomFsrBuild(CustomDll, 'Latest', ErrMsg));
  AssertTrue('ErrMsg mentions reserved', Pos('reserved', ErrMsg) > 0);
  AssertFalse('Reserved FSR4_LATEST rejected', ImportCustomFsrBuild(CustomDll, 'FSR4_LATEST', ErrMsg));

  // Invalid path characters rejected
  AssertFalse('Path separator in name rejected', ImportCustomFsrBuild(CustomDll, 'bad/ver', ErrMsg));
  AssertFalse('Traversal in name rejected', ImportCustomFsrBuild(CustomDll, '..bad', ErrMsg));

  // Non-existent source rejected
  AssertFalse('Non-existent source rejected', ImportCustomFsrBuild(IsolatedHome + '/no_file.dll', 'valid_ver', ErrMsg));

  // Non-dll file rejected
  AssertFalse('Non-dll file rejected', ImportCustomFsrBuild(DummyTxtFile, 'valid_ver', ErrMsg));

  // 3. Test single DLL import with normalization to amd_fidelityfx_upscaler_dx12.dll
  AssertTrue('Single DLL import succeeds', ImportCustomFsrBuild(CustomDll, '4.1.0-deck-int8', ErrMsg));
  AssertTrue('Single DLL normalized to amd_fidelityfx_upscaler_dx12.dll in target folder',
    FileExists(FsrBase + '4.1.0-deck-int8/amd_fidelityfx_upscaler_dx12.dll'));

  // 4. Test multi-DLL directory import
  MultiDir := IsolatedHome + '/multi_fsr_source';
  ForceDirectories(MultiDir);
  AssignFile(F, MultiDir + '/amdvkffx64.dll'); Rewrite(F); WriteLn(F, 'vk'); CloseFile(F);
  AssignFile(F, MultiDir + '/amdxcffx64.dll'); Rewrite(F); WriteLn(F, 'xc'); CloseFile(F);

  AssertTrue('Multi-DLL folder import succeeds', ImportCustomFsrBuild(MultiDir, '4.2.0-custom', ErrMsg));
  AssertTrue('amdvkffx64.dll copied', FileExists(FsrBase + '4.2.0-custom/amdvkffx64.dll'));
  AssertTrue('amdxcffx64.dll copied', FileExists(FsrBase + '4.2.0-custom/amdxcffx64.dll'));

  // 5. Verify dynamic discovery in combobox and persistence
  TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).PopulateFsrVersionComboBox;
  AssertTrue('4.2.0-custom listed in combo', goverlayform.fsrversionComboBox.Items.IndexOf('4.2.0-custom') >= 0);
  AssertTrue('4.1.0-deck-int8 listed in combo', goverlayform.fsrversionComboBox.Items.IndexOf('4.1.0-deck-int8') >= 0);

  // Select custom imported version and trigger change
  goverlayform.fsrversionComboBox.ItemIndex := goverlayform.fsrversionComboBox.Items.IndexOf('4.1.0-deck-int8');
  goverlayform.fsrversionComboBoxChange(goverlayform.fsrversionComboBox);
  goverlayform.autoSaveTimer.Enabled := False;
  goverlayform.TriggerAutoSave;

  VarsPath := IsolatedHome + '/.local/share/goverlay/gameconfig/global/goverlay.vars';
  AssertTrue('goverlay.vars exists', FileExists(VarsPath));
  Content := ReadFileText(VarsPath);
  AssertTrue('fsrversion=4.1.0-deck-int8 persisted', Pos('fsrversion=4.1.0-deck-int8', Content) > 0);
end;

procedure TGoverlayGuiTests.TestOptiPreferredUpscalerSave;
var
  Content: string;
begin
  SeedOptiScalerFiles;
  NavigateOptiScalerTab;
  goverlayform.preferredUpscalerComboBox.ItemIndex := 1; // xess
  SaveOpti;
  Content := ReadFileText(OptiIniPath);
  AssertTrue('Dx11Upscaler=xess persisted', Pos('Dx11Upscaler=xess', Content) > 0);
  AssertTrue('Dx12Upscaler=xess persisted', Pos('Dx12Upscaler=xess', Content) > 0);
  AssertTrue('VulkanUpscaler=xess persisted', Pos('VulkanUpscaler=xess', Content) > 0);

  goverlayform.preferredUpscalerComboBox.ItemIndex := 5; // dlss
  SaveOpti;
  Content := ReadFileText(OptiIniPath);
  AssertTrue('Dx11Upscaler=dlss persisted', Pos('Dx11Upscaler=dlss', Content) > 0);
end;

procedure TGoverlayGuiTests.TestOptiForceFsr4Int8Save;
var
  Content: string;
  Helper: TOptiScalerTabHelper;
begin
  SeedOptiScalerFiles;
  NavigateOptiScalerTab;
  Helper := TOptiScalerTabHelper(goverlayform.FOptiScalerHelper);

  // Stable (v0.9.5): integer Fsr4ForceEnableInt8=1 / 0
  goverlayform.optversionComboBox.ItemIndex := 0;
  goverlayform.forceFsr4Int8CheckBox.Checked := True;
  SaveOpti;
  Content := ReadFileText(OptiIniPath);
  AssertTrue('Fsr4ForceEnableInt8=1 persisted on Stable', Pos('Fsr4ForceEnableInt8=1', Content) > 0);

  goverlayform.forceFsr4Int8CheckBox.Checked := False;
  SaveOpti;
  Content := ReadFileText(OptiIniPath);
  AssertTrue('Fsr4ForceEnableInt8=0 persisted on Stable', Pos('Fsr4ForceEnableInt8=0', Content) > 0);

  // Edge (v10): Fsr4GpuSupport=2 / auto + DisableHUDFix + ForceXeLL + xefg + flipmeter
  goverlayform.optversionComboBox.ItemIndex := 1;
  goverlayform.forceFsr4Int8CheckBox.Checked := True;
  Helper.DisableHudFixCheckBox.Checked := True;
  Helper.ForceXeLLCheckBox.Checked := True;
  goverlayform.fgInputComboBox.ItemIndex := goverlayform.fgInputComboBox.Items.IndexOf('xefg');
  goverlayform.fgOutputComboBox.ItemIndex := goverlayform.fgOutputComboBox.Items.IndexOf('flipmeter');
  SaveOpti;
  Content := ReadFileText(OptiIniPath);
  AssertTrue('Fsr4GpuSupport=2 persisted on Edge', Pos('Fsr4GpuSupport=2', Content) > 0);
  AssertTrue('DisableHUDFix=true persisted', Pos('DisableHUDFix=true', Content) > 0);
  AssertTrue('ForceXeLL=true persisted', Pos('ForceXeLL=true', Content) > 0);
  AssertTrue('FGInput=xefg persisted', Pos('FGInput=xefg', Content) > 0);
  AssertTrue('FGOutput=flipmeter persisted', Pos('FGOutput=flipmeter', Content) > 0);
  AssertTrue('FOsOptionsCard fits within scroll box', goverlayform.FOsOptionsCard.Height <= goverlayform.FOsScrollBox.ClientHeight);

  goverlayform.forceFsr4Int8CheckBox.Checked := False;
  SaveOpti;
  Content := ReadFileText(OptiIniPath);
  AssertTrue('Fsr4GpuSupport=auto persisted on Edge', Pos('Fsr4GpuSupport=auto', Content) > 0);
end;

procedure TGoverlayGuiTests.TestOptiFilenameDllSave;
begin
  SeedOptiScalerFiles;
  NavigateOptiScalerTab;
  goverlayform.filenameComboBox.ItemIndex := 1; // version.dll
  SaveOpti;
  AssertEquals('DLL=version.dll persisted', 'version.dll', ReadBgmodConf('Config', 'DLL'));

  goverlayform.filenameComboBox.ItemIndex := 0; // dxgi.dll
  SaveOpti;
  AssertEquals('DLL=dxgi.dll persisted', 'dxgi.dll', ReadBgmodConf('Config', 'DLL'));
end;

procedure TGoverlayGuiTests.TestOptiChannelSave;
begin
  SeedOptiScalerFiles;
  NavigateOptiScalerTab;
  goverlayform.optversionComboBox.ItemIndex := 1; // bleeding edge
  SaveOpti;
  AssertEquals('OPT_CHANNEL=1 persisted', '1', ReadBgmodConf('Config', 'OPT_CHANNEL'));

  goverlayform.optversionComboBox.ItemIndex := 0; // stable
  SaveOpti;
  AssertEquals('OPT_CHANNEL=0 persisted', '0', ReadBgmodConf('Config', 'OPT_CHANNEL'));
end;

procedure TGoverlayGuiTests.TestUpscalerChannelPersistence;
var
  StableVarsPath, EdgeVarsPath, GameCfgDir, GameConfPath, MarkerPath: string;
  StableVars, EdgeVars: TStringList;
  TestCard: TPanel;
  TestCardImg: TImage;
  Ini: TIniFile;
  OldRuntimeProfile: Boolean;
begin
  OldRuntimeProfile := goverlayform.FRuntimeProfile;
  goverlayform.FRuntimeProfile := False;
  // 1. Seed stable and bleeding-edge goverlay.vars for DLSS Enabler
  StableVarsPath := IsolatedHome + '/.local/share/goverlay/dlssenabler-stable/goverlay.vars';
  EdgeVarsPath   := IsolatedHome + '/.local/share/goverlay/dlssenabler-edge/goverlay.vars';
  ForceDirectories(ExtractFilePath(StableVarsPath));
  ForceDirectories(ExtractFilePath(EdgeVarsPath));

  StableVars := TStringList.Create;
  try
    StableVars.Add('dlssenablerversion=4.9.0');
    StableVars.Add('optiScalerVersion=v0.9.4');
    StableVars.Add('dlssenablertag=4.9.0');
    StableVars.Add('upscalertype=1');
    StableVars.SaveToFile(StableVarsPath);
  finally
    StableVars.Free;
  end;

  EdgeVars := TStringList.Create;
  try
    EdgeVars.Add('dlssenablerversion=4.9.0.7');
    EdgeVars.Add('optiScalerVersion=v0.10.0-edge');
    EdgeVars.Add('dlssenablertag=4.9.0.7');
    EdgeVars.Add('upscalertype=1');
    EdgeVars.SaveToFile(EdgeVarsPath);
  finally
    EdgeVars.Free;
  end;

  // Seed a marker file in dlssenabler-edge to verify asset deployment
  MarkerPath := IsolatedHome + '/.local/share/goverlay/dlssenabler-edge/edge_marker.txt';
  FileClose(FileCreate(MarkerPath));

  SeedOptiScalerFiles;
  NavigateOptiScalerTab;
  goverlayform.dlssenablerRadioButton.Checked := True;
  goverlayform.dlssenablerRadioButtonClick(goverlayform.dlssenablerRadioButton);

  // 2. In Global mode, select Stable (index 0) and verify version display
  goverlayform.optversionComboBox.ItemIndex := 0;
  goverlayform.optversionComboBoxChange(goverlayform.optversionComboBox);
  AssertEquals('Stable DLSS Enabler version displayed', '4.9.0', goverlayform.FOsStatVerLbls[2].Caption);

  // Switch to Bleeding-edge (index 1) and verify immediate version label update and auto-save trigger
  AssertTrue('autoSaveTimer was triggered by optversionComboBoxChange', goverlayform.autoSaveTimer.Enabled);
  goverlayform.autoSaveTimer.Enabled := False;
  goverlayform.TriggerAutoSave;
  AssertEquals('Global OPT_CHANNEL persisted as 0', '0', ReadBgmodConf('Config', 'OPT_CHANNEL'));

  goverlayform.optversionComboBox.ItemIndex := 1;
  goverlayform.optversionComboBoxChange(goverlayform.optversionComboBox);
  AssertEquals('Bleeding-edge DLSS Enabler version displayed immediately', '4.9.0.7', goverlayform.FOsStatVerLbls[2].Caption);
  AssertTrue('autoSaveTimer enabled after changing to bleeding-edge', goverlayform.autoSaveTimer.Enabled);
  goverlayform.autoSaveTimer.Enabled := False;
  goverlayform.TriggerAutoSave;
  AssertEquals('Global OPT_CHANNEL persisted as 1', '1', ReadBgmodConf('Config', 'OPT_CHANNEL'));

  // Reset global back to Stable (0)
  goverlayform.optversionComboBox.ItemIndex := 0;
  goverlayform.optversionComboBoxChange(goverlayform.optversionComboBox);
  goverlayform.autoSaveTimer.Enabled := False;
  goverlayform.TriggerAutoSave;
  AssertEquals('Global OPT_CHANNEL reset to 0', '0', ReadBgmodConf('Config', 'OPT_CHANNEL'));

  // 3. Test Per-Game Channel Persistence:
  GameCfgDir := goverlayform.GetGameConfigDir('ChannelTestGame');
  if DirectoryExists(GameCfgDir) then
    DeleteDirectory(GameCfgDir, False);
  ForceDirectories(GameCfgDir);

  // Write pre-existing bgmod.conf with OPT_CHANNEL=1 for ChannelTestGame
  GameConfPath := GameCfgDir + 'bgmod.conf';
  Ini := TIniFile.Create(GameConfPath);
  try
    Ini.WriteInteger('Config', 'UPSCALER_TYPE', 1); // DLSS Enabler
    Ini.WriteInteger('Config', 'OPT_CHANNEL', 1);   // Bleeding-edge
  finally
    Ini.Free;
  end;

  goverlayform.FGamesLoaded := True;
  if not Assigned(goverlayform.FCardPanels) then
    goverlayform.FCardPanels := TList.Create;

  TestCard := TPanel.Create(goverlayform.FGamesScrollBox);
  TestCard.Hint := '(888888) ChannelTestGame' + LineEnding + '/path/to/channelgame';
  TestCard.Tag := 0;
  TestCardImg := TImage.Create(TestCard);
  TestCardImg.Tag := 9995;
  TestCardImg.Parent := TestCard;
  TestCardImg.Hint := TestCard.Hint;
  goverlayform.FCardPanels.Add(TestCard);

  try
    // Click game card -> loads game profile
    goverlayform.GameCardClick(TestCard);
    AssertEquals('Active game is ChannelTestGame', 'ChannelTestGame', goverlayform.FActiveGameName);

    // Verify InitializeTab restored Bleeding-edge channel (index 1) for this game
    AssertEquals('Game profile restored optversionComboBox to 1 (Bleeding-edge)', 1, goverlayform.optversionComboBox.ItemIndex);
    AssertEquals('In-card DLSS Enabler version displays 4.9.0.7 for game', '4.9.0.7', goverlayform.FOsStatVerLbls[2].Caption);

    // Test asset deployment: CopyOptiScalerGameFiles with OPT_CHANNEL=1 must deploy from dlssenabler-edge
    goverlayform.CopyOptiScalerGameFiles(GameCfgDir);
    AssertTrue('Edge marker deployed to game directory from dlssenabler-edge', FileExists(GameCfgDir + 'edge_marker.txt'));

    // Return to Games tab (Global context)
    goverlayform.gamesLabelClick(nil);
    AssertEquals('Active game cleared after returning to games', '', goverlayform.FActiveGameName);
    AssertEquals('Global restored optversionComboBox to 0 (Stable)', 0, goverlayform.optversionComboBox.ItemIndex);
    AssertEquals('Global DLSS Enabler version displays 4.9.0', '4.9.0', goverlayform.FOsStatVerLbls[2].Caption);

    // Re-enter game card: must restore Bleeding-edge again
    goverlayform.GameCardClick(TestCard);
    AssertEquals('Re-entering game restores optversionComboBox to 1', 1, goverlayform.optversionComboBox.ItemIndex);
    AssertEquals('Re-entering game displays 4.9.0.7', '4.9.0.7', goverlayform.FOsStatVerLbls[2].Caption);

    // Navigate to OptiScaler tab for the game profile
    goverlayform.optiscalerLabelClick(nil);

    // In game context, switch to Stable (0) and verify auto-save updates game's bgmod.conf
    goverlayform.optversionComboBox.ItemIndex := 0;
    goverlayform.optversionComboBoxChange(goverlayform.optversionComboBox);
    AssertTrue('autoSaveTimer enabled when changing game channel', goverlayform.autoSaveTimer.Enabled);
    goverlayform.autoSaveTimer.Enabled := False;
    goverlayform.TriggerAutoSave;

    Ini := TIniFile.Create(GameConfPath);
    try
      AssertEquals('Game bgmod.conf updated with OPT_CHANNEL=0', '0', Ini.ReadString('Config', 'OPT_CHANNEL', ''));
    finally
      Ini.Free;
    end;
    AssertEquals('Game DLSS Enabler version displays 4.9.0 after switch', '4.9.0', goverlayform.FOsStatVerLbls[2].Caption);

  finally
    goverlayform.FRuntimeProfile := OldRuntimeProfile;
    goverlayform.gamesLabelClick(nil);
    goverlayform.FCardPanels.Remove(TestCard);
    TestCard.Free;
    if DirectoryExists(GameCfgDir) then
      DeleteDirectory(GameCfgDir, False);
    if FileExists(MarkerPath) then
      DeleteFile(MarkerPath);
    if FileExists(StableVarsPath) then
      DeleteFile(StableVarsPath);
    if FileExists(EdgeVarsPath) then
      DeleteFile(EdgeVarsPath);

    // Reset global upscaler state back to default OptiScaler stable
    NavigateOptiScalerTab;
    goverlayform.optiscalerRadioButton.Checked := True;
    goverlayform.optiscalerRadioButtonClick(goverlayform.optiscalerRadioButton);
    goverlayform.optversionComboBox.ItemIndex := 0;
    goverlayform.optversionComboBoxChange(goverlayform.optversionComboBox);
    goverlayform.autoSaveTimer.Enabled := False;
    goverlayform.TriggerAutoSave;
  end;
end;

procedure TGoverlayGuiTests.TestCustomOptiScalerBuildSupport;
var
  CustomDir, StableDir, GameCfgDir, GameConfPath: string;
  ErrMsg: string;
  Ini: TIniFile;
  F: TextFile;
  IniContent: string;
  CustomTabHelper: TOptiScalerTabHelper;
begin
  SeedOptiScalerFiles;
  NavigateOptiScalerTab;
  CustomTabHelper := TOptiScalerTabHelper(goverlayform.FOptiScalerHelper);

  // Build bar is shown for the OptiScaler method
  goverlayform.optiscalerRadioButton.Checked := True;
  goverlayform.optiscalerRadioButtonClick(goverlayform.optiscalerRadioButton);

  // 1. Channel selection UI & Toggle visibility
  goverlayform.optversionComboBox.ItemIndex := 2; // Custom Build
  goverlayform.optversionComboBoxChange(goverlayform.optversionComboBox);

  AssertTrue('UnmanagedIniToggle should be visible for Custom Build', Assigned(CustomTabHelper.UnmanagedIniToggle) and CustomTabHelper.UnmanagedIniToggle.Visible);
  AssertTrue('OsCustomInfoLbl should be visible for Custom Build', Assigned(CustomTabHelper.OsCustomInfoLbl) and CustomTabHelper.OsCustomInfoLbl.Visible);
  AssertEquals('checkupdBitBtn caption should be Select Folder...', 'Select Folder...', goverlayform.checkupdBitBtn.Caption);

  // 2. Unmanaged mode serialization & OptiScaler.ini preservation
  goverlayform.unmanagedIniCheckBox.Checked := True;
  CustomTabHelper.UnmanagedIniToggleChange(nil);
  SaveOpti;

  AssertEquals('OPT_CHANNEL=2 persisted', '2', ReadBgmodConf('Config', 'OPT_CHANNEL'));
  AssertEquals('OPT_UNMANAGED_INI=1 persisted', '1', ReadBgmodConf('Config', 'OPT_UNMANAGED_INI'));

  // Append a custom section to OptiScaler.ini
  AssignFile(F, OptiIniPath);
  Append(F);
  WriteLn(F, '[CustomForkSection]');
  WriteLn(F, 'ExperimentalNeuralMode=true');
  CloseFile(F);

  // Save again in unmanaged mode: OptiScaler.ini must NOT overwrite custom settings
  SaveOpti;
  IniContent := ReadFileText(OptiIniPath);
  AssertTrue('Custom section in OptiScaler.ini preserved in unmanaged mode', Pos('ExperimentalNeuralMode=true', IniContent) > 0);

  // Disable unmanaged mode and verify serialization
  goverlayform.unmanagedIniCheckBox.Checked := False;
  CustomTabHelper.UnmanagedIniToggleChange(nil);
  SaveOpti;
  AssertEquals('OPT_UNMANAGED_INI=0 persisted', '0', ReadBgmodConf('Config', 'OPT_UNMANAGED_INI'));

  // 3. Switch back to Stable (0) and verify UI elements hide
  goverlayform.optversionComboBox.ItemIndex := 0;
  goverlayform.optversionComboBoxChange(goverlayform.optversionComboBox);
  AssertFalse('UnmanagedIniToggle hidden for Stable channel', CustomTabHelper.UnmanagedIniToggle.Visible);
  AssertFalse('OsCustomInfoLbl hidden for Stable channel', CustomTabHelper.OsCustomInfoLbl.Visible);
  AssertEquals('checkupdBitBtn caption reverted to Check updates', 'Check updates', goverlayform.checkupdBitBtn.Caption);

  // 4. Test ImportCustomOptiScalerBuild validation & fallback inheritance
  CustomDir := IsolatedHome + '/dummy_custom_build';
  StableDir := IsolatedHome + '/.local/share/goverlay/optiscaler-stable';
  ForceDirectories(CustomDir);
  ForceDirectories(StableDir);

  // Missing OptiScaler.dll should fail validation
  AssertFalse('Import without OptiScaler.dll must fail', ImportCustomOptiScalerBuild(CustomDir, ErrMsg));
  AssertTrue('ErrMsg should mention OptiScaler.dll', Pos('OptiScaler.dll', ErrMsg) > 0);

  // Seed companion files in stable cache
  AssignFile(F, StableDir + '/amd_fidelityfx_dx12.dll'); Rewrite(F); WriteLn(F, 'stable_fsr'); CloseFile(F);
  AssignFile(F, StableDir + '/goverlay.vars'); Rewrite(F); WriteLn(F, 'fsrversion=Latest'); CloseFile(F);

  // Add OptiScaler.dll to custom dir and import
  AssignFile(F, CustomDir + '/OptiScaler.dll'); Rewrite(F); WriteLn(F, 'dummy_custom_optiscaler'); CloseFile(F);
  AssertTrue('Import with OptiScaler.dll must succeed', ImportCustomOptiScalerBuild(CustomDir, ErrMsg));

  // Verify files in optiscaler-custom/
  AssertTrue('Custom OptiScaler.dll copied', FileExists(IsolatedHome + '/.local/share/goverlay/optiscaler-custom/OptiScaler.dll'));
  AssertTrue('Companion amd_fidelityfx_dx12.dll inherited from stable', FileExists(IsolatedHome + '/.local/share/goverlay/optiscaler-custom/amd_fidelityfx_dx12.dll'));
  AssertTrue('goverlay.vars created in optiscaler-custom', FileExists(IsolatedHome + '/.local/share/goverlay/optiscaler-custom/goverlay.vars'));

  // 5. Test CopyOptiScalerGameFiles with OPT_CHANNEL=2
  GameCfgDir := goverlayform.GetGameConfigDir('CustomDeployGame');
  ForceDirectories(GameCfgDir);
  GameConfPath := GameCfgDir + 'bgmod.conf';
  Ini := TIniFile.Create(GameConfPath);
  try
    Ini.WriteInteger('Config', 'UPSCALER_TYPE', 0);
    Ini.WriteInteger('Config', 'OPT_CHANNEL', 2);
  finally
    Ini.Free;
  end;

  AssignFile(F, IsolatedHome + '/.local/share/goverlay/optiscaler-custom/custom_deploy_marker.txt');
  Rewrite(F);
  WriteLn(F, 'marker');
  CloseFile(F);

  goverlayform.CopyOptiScalerGameFiles(GameCfgDir);
  AssertTrue('Custom asset deployed from optiscaler-custom to game config dir', FileExists(GameCfgDir + 'custom_deploy_marker.txt'));

  // Cleanup
  DeleteDirectory(CustomDir, False);
  DeleteDirectory(GameCfgDir, False);
  DeleteDirectory(IsolatedHome + '/.local/share/goverlay/optiscaler-custom', False);
  DeleteDirectory(StableDir, False);

  // Reset to default
  goverlayform.optversionComboBox.ItemIndex := 0;
  goverlayform.optversionComboBoxChange(goverlayform.optversionComboBox);
  SaveOpti;
end;

procedure TGoverlayGuiTests.TestOptiEmuFp8Save;
begin
  SeedOptiScalerFiles;
  NavigateOptiScalerTab;
  goverlayform.emufp8CheckBox.Checked := True;
  SaveOpti;
  AssertEquals('DXIL_SPIRV_CONFIG workaround persisted',
    'wmma_rdna3_workaround', ReadBgmodConf('Env', 'DXIL_SPIRV_CONFIG'));

  goverlayform.emufp8CheckBox.Checked := False;
  SaveOpti;
  AssertEquals('DXIL_SPIRV_CONFIG removed when unchecked',
    '', ReadBgmodConf('Env', 'DXIL_SPIRV_CONFIG'));
end;

procedure TGoverlayGuiTests.TestOptiForceReflexSave;
var
  Content: string;
begin
  SeedOptiScalerFiles;
  NavigateOptiScalerTab;
  goverlayform.mesaRadioButton.Checked := True; // reflex options only enabled on mesa
  goverlayform.forcereflexCheckBox.Checked := True;
  goverlayform.reflexComboBox.ItemIndex := 2;
  SaveOpti;
  Content := ReadFileText(FakeIniPath);
  AssertTrue('force_reflex=2 persisted', Pos('force_reflex=2', Content) > 0);

  goverlayform.LoadOptiScalerConfig;
  AssertTrue('forcereflexCheckBox reloaded', goverlayform.forcereflexCheckBox.Checked);
  AssertEquals('reflexComboBox reloaded', 2, goverlayform.reflexComboBox.ItemIndex);

  goverlayform.forcereflexCheckBox.Checked := False;
  SaveOpti;
  Content := ReadFileText(FakeIniPath);
  AssertTrue('force_reflex key removed when unchecked', Pos('force_reflex', Content) = 0);
end;

procedure TGoverlayGuiTests.TestOptiForceReflexSeededZeroDoesNotCheck;
var
  F: TextFile;
begin
  SeedOptiScalerFiles;
  NavigateOptiScalerTab;
  goverlayform.mesaRadioButton.Checked := True;

  AssignFile(F, FakeIniPath);
  Rewrite(F);
  WriteLn(F, 'force_reflex=0');
  WriteLn(F, 'force_latencyflex=0');
  WriteLn(F, 'latencyflex_mode=0');
  WriteLn(F, 'enable_trace_logs=0');
  CloseFile(F);

  goverlayform.forcereflexCheckBox.Checked := True;
  goverlayform.reflexComboBox.ItemIndex := 2;
  goverlayform.LoadOptiScalerConfig;

  AssertFalse('force_reflex=0 leaves checkbox unchecked', goverlayform.forcereflexCheckBox.Checked);
  AssertEquals('force_reflex=0 leaves reflex item index at 0', 0, goverlayform.reflexComboBox.ItemIndex);
end;

procedure TGoverlayGuiTests.TestOptiForceReflexSaveSeedingWhenMissing;
var
  Content: string;
begin
  SeedOptiScalerFiles;
  if FileExists(FakeIniPath) then
    DeleteFile(FakeIniPath);
  AssertFalse('fakenvapi.ini removed before save', FileExists(FakeIniPath));

  NavigateOptiScalerTab;
  goverlayform.mesaRadioButton.Checked := True;
  goverlayform.forcereflexCheckBox.Checked := True;
  goverlayform.reflexComboBox.ItemIndex := 2;
  SaveOpti;

  AssertTrue('fakenvapi.ini seeded on save', FileExists(FakeIniPath));
  Content := ReadFileText(FakeIniPath);
  AssertTrue('force_reflex=2 persisted in seeded ini', Pos('force_reflex=2', Content) > 0);
end;

procedure TGoverlayGuiTests.TestOptiForceReflexAutoSave;
var
  Content: string;
begin
  SeedOptiScalerFiles;
  NavigateOptiScalerTab;
  goverlayform.mesaRadioButton.Checked := True;
  goverlayform.forcereflexCheckBox.Checked := True;
  goverlayform.reflexComboBox.ItemIndex := 2;
  goverlayform.TriggerAutoSave;

  Content := ReadFileText(FakeIniPath);
  AssertTrue('force_reflex=2 persisted via autosave', Pos('force_reflex=2', Content) > 0);

  goverlayform.forcereflexCheckBox.Checked := False;
  goverlayform.TriggerAutoSave;

  Content := ReadFileText(FakeIniPath);
  AssertTrue('force_reflex removed via autosave when unchecked', Pos('force_reflex', Content) = 0);
end;

procedure TGoverlayGuiTests.TestOptiMethodRadioAutoSave;
begin
  SeedOptiScalerFiles;
  NavigateOptiScalerTab;

  // Select None upscaler method
  goverlayform.noneUpscalerRadioButton.Checked := True;
  goverlayform.noneUpscalerRadioButtonClick(goverlayform.noneUpscalerRadioButton);
  AssertTrue('autoSaveTimer enabled after noneUpscaler click', goverlayform.autoSaveTimer.Enabled);
  goverlayform.autoSaveTimer.Enabled := False;

  // Select DLSS Enabler method
  goverlayform.dlssenablerRadioButton.Checked := True;
  goverlayform.dlssenablerRadioButtonClick(goverlayform.dlssenablerRadioButton);
  AssertTrue('autoSaveTimer enabled after dlssenabler click', goverlayform.autoSaveTimer.Enabled);
  goverlayform.autoSaveTimer.Enabled := False;

  // Select OptiScaler method
  goverlayform.optiscalerRadioButton.Checked := True;
  goverlayform.optiscalerRadioButtonClick(goverlayform.optiscalerRadioButton);
  AssertTrue('autoSaveTimer enabled after optiscaler click', goverlayform.autoSaveTimer.Enabled);
  goverlayform.autoSaveTimer.Enabled := False;
end;

procedure TGoverlayGuiTests.TestMethodAfterNoneEnablesOptions;
begin
  SeedOptiScalerFiles;
  NavigateOptiScalerTab;
  goverlayform.FNavToolEnabled[2] := True;

  goverlayform.noneUpscalerRadioButton.Checked := True;
  goverlayform.noneUpscalerRadioButtonClick(goverlayform.noneUpscalerRadioButton);
  AssertFalse('None disables the Options card', goverlayform.FOsOptionsCard.Enabled);
  goverlayform.optiscalerRadioButton.Checked := True;
  goverlayform.optiscalerRadioButtonClick(goverlayform.optiscalerRadioButton);
  AssertTrue('OptiScaler after None enables the Options card', goverlayform.FOsOptionsCard.Enabled);

  goverlayform.noneUpscalerRadioButton.Checked := True;
  goverlayform.noneUpscalerRadioButtonClick(goverlayform.noneUpscalerRadioButton);
  AssertFalse('None disables the Options card again', goverlayform.FOsOptionsCard.Enabled);
  goverlayform.dlssnrRadioButton.Checked := True;
  goverlayform.dlssnrRadioButtonClick(goverlayform.dlssnrRadioButton);
  AssertTrue('DLSS-NR after None enables the Options card', goverlayform.FOsOptionsCard.Enabled);
  goverlayform.autoSaveTimer.Enabled := False;
end;

procedure TGoverlayGuiTests.TestMangoFilterRadioGroupAutoSave;
begin
  goverlayform.WireAutoSaveEvents;
  goverlayform.autoSaveTimer.Enabled := False;

  // Change filter radio group
  goverlayform.filterRadioGroup.ItemIndex := 1;
  goverlayform.filterRadioGroupClick(goverlayform.filterRadioGroup);
  AssertTrue('autoSaveTimer enabled after filterRadioGroup click', goverlayform.autoSaveTimer.Enabled);
  goverlayform.autoSaveTimer.Enabled := False;

  // Change af trackbar
  goverlayform.afTrackBar.Position := 8;
  goverlayform.afTrackBarChange(goverlayform.afTrackBar);
  AssertTrue('autoSaveTimer enabled after afTrackBar change', goverlayform.autoSaveTimer.Enabled);
  goverlayform.autoSaveTimer.Enabled := False;
end;

procedure TGoverlayGuiTests.TestCustomEditAutoSave;
begin
  goverlayform.WireAutoSaveEvents;
  AssertTrue('hudtitleEdit OnChange wired to autosave', Assigned(goverlayform.hudtitleEdit.OnChange));
  AssertTrue('cpunameEdit OnChange wired to autosave', Assigned(goverlayform.cpunameEdit.OnChange));
  AssertTrue('customenvEdit OnChange wired to autosave', Assigned(goverlayform.customenvEdit.OnChange));
end;

procedure TGoverlayGuiTests.TestToggleSwitchAutoSave;
var
  Helper: TOptiScalerTabHelper;
  Content: string;
begin
  SeedOptiScalerFiles;
  NavigateOptiScalerTab;
  goverlayform.mesaRadioButton.Checked := True;
  goverlayform.WireAutoSaveEvents;

  Helper := TOptiScalerTabHelper(goverlayform.FOptiScalerHelper);
  AssertTrue('OptiScalerHelper assigned', Assigned(Helper));
  AssertTrue('SpoofToggle assigned', Assigned(Helper.SpoofToggle));
  AssertTrue('SpoofToggle OnChange wired to autosave', Assigned(Helper.SpoofToggle.OnChange));

  // Toggle switch to True and verify auto-save wrote to disk
  Helper.SpoofToggle.Checked := True;
  if goverlayform.autoSaveTimer.Enabled then
    goverlayform.TriggerAutoSave;
  Content := ReadFileText(OptiIniPath);
  AssertTrue('Dxgi=auto persisted via toggle autosave', Pos('Dxgi=auto', Content) > 0);

  // Toggle switch to False and verify auto-save wrote to disk
  Helper.SpoofToggle.Checked := False;
  if goverlayform.autoSaveTimer.Enabled then
    goverlayform.TriggerAutoSave;
  Content := ReadFileText(OptiIniPath);
  AssertTrue('Dxgi=false persisted via toggle autosave', Pos('Dxgi=false', Content) > 0);
end;

procedure TGoverlayGuiTests.TestOptiScalerTogglesLoadFromDisk;
var
  Helper: TOptiScalerTabHelper;
  OptiLines, FakeLines, BgLines: TStringList;
begin
  SeedOptiScalerFiles;
  goverlayform.mesaRadioButton.Checked := True;

  // Write all toggles as enabled into config files on disk
  OptiLines := TStringList.Create;
  try
    OptiLines.Add('[Upscalers]');
    OptiLines.Add('Dx12=auto');
    OptiLines.Add('[FSR]');
    OptiLines.Add('Fsr4ForceEnableInt8=true');
    OptiLines.Add('[Plugins]');
    OptiLines.Add('LoadAsiPlugins=true');
    OptiLines.Add('[Spoofing]');
    OptiLines.Add('Dxgi=auto');
    OptiLines.SaveToFile(OptiIniPath);
  finally
    OptiLines.Free;
  end;

  FakeLines := TStringList.Create;
  try
    FakeLines.Add('[fakenvapi]');
    FakeLines.Add('force_reflex=1');
    FakeLines.Add('force_latencyflex=1');
    FakeLines.Add('latencyflex_mode=1');
    FakeLines.SaveToFile(FakeIniPath);
  finally
    FakeLines.Free;
  end;

  BgLines := TStringList.Create;
  try
    BgLines.Add('[Config]');
    BgLines.Add('GOVERLAY_OPTISCALER=1');
    BgLines.Add('DLL=dxgi.dll');
    BgLines.Add('[Env]');
    BgLines.Add('DXIL_SPIRV_CONFIG=wmma_rdna3_workaround');
    BgLines.SaveToFile(BgmodConfPath);
  finally
    BgLines.Free;
  end;

  // Trigger loading of OptiScaler tab and config
  NavigateOptiScalerTab;
  goverlayform.optiscalerTabSheetShow(nil);

  Helper := TOptiScalerTabHelper(goverlayform.FOptiScalerHelper);
  AssertTrue('OptiScalerHelper assigned', Assigned(Helper));

  AssertTrue('optipatcherCheckBox is Checked', goverlayform.optipatcherCheckBox.Checked);
  AssertTrue('FOptiPatcherToggle is Checked', Helper.OptiPatcherToggle.Checked);

  AssertTrue('spoofCheckBox is Checked', goverlayform.spoofCheckBox.Checked);
  AssertTrue('FSpoofToggle is Checked', Helper.SpoofToggle.Checked);

  AssertTrue('forceFsr4Int8CheckBox is Checked', goverlayform.forceFsr4Int8CheckBox.Checked);
  AssertTrue('FForceFsr4Toggle is Checked', Helper.ForceFsr4Toggle.Checked);

  AssertTrue('emufp8CheckBox is Checked', goverlayform.emufp8CheckBox.Checked);
  AssertTrue('FForceMlfgToggle is Checked', Helper.ForceMlfgToggle.Checked);

  AssertTrue('forcereflexCheckBox is Checked', goverlayform.forcereflexCheckBox.Checked);
  AssertTrue('FForceReflexToggle is Checked', Helper.ForceReflexToggle.Checked);

  AssertTrue('forcelatencyflexCheckBox is Checked', goverlayform.forcelatencyflexCheckBox.Checked);
  AssertTrue('FForceLatencyFlexToggle is Checked', Helper.ForceLatencyFlexToggle.Checked);
end;

procedure TGoverlayGuiTests.TestGlobalToolTogglesPersistenceAcrossLaunches;
var
  GlobalConfPath: string;
  Ini: TIniFile;
  i: Integer;
begin
  // Set Global mode
  goverlayform.FActiveGameName := '';
  GlobalConfPath := goverlayform.GetGameConfigDir('') + 'bgmod.conf';

  // 1. Initial State: Toggle all tools OFF via SetGameToolEnabled + LoadGameToggleStates
  for i := 0 to 3 do
    goverlayform.SetGameToolEnabled('', i, False);
  goverlayform.LoadGameToggleStates;

  // Verify all tools are disabled in UI
  for i := 0 to 3 do
    AssertFalse(Format('Nav tool %d disabled in FNavToolEnabled', [i]), goverlayform.FNavToolEnabled[i]);

  // Verify written to disk in bgmod.conf
  AssertTrue('Global bgmod.conf exists', FileExists(GlobalConfPath));
  Ini := TIniFile.Create(GlobalConfPath);
  try
    AssertEquals('GOVERLAY_MANGOHUD is 0', '0', Ini.ReadString('Config', 'GOVERLAY_MANGOHUD', '1'));
    AssertEquals('GOVERLAY_VKBASALT is 0', '0', Ini.ReadString('Config', 'GOVERLAY_VKBASALT', '1'));
    AssertEquals('GOVERLAY_OPTISCALER is 0', '0', Ini.ReadString('Config', 'GOVERLAY_OPTISCALER', '1'));
    AssertEquals('GOVERLAY_TWEAKS is 0', '0', Ini.ReadString('Config', 'GOVERLAY_TWEAKS', '1'));
  finally
    Ini.Free;
  end;

  // 2. Simulate 2nd Launch (startup init and loading)
  InitializeGlobalConfigDirectory;
  goverlayform.LoadGameToggleStates;

  // Verify all tools remain disabled after 2nd launch
  for i := 0 to 3 do
    AssertFalse(Format('Nav tool %d remains disabled on 2nd launch', [i]), goverlayform.FNavToolEnabled[i]);

  // Verify bgmod.conf was not overwritten with defaults
  Ini := TIniFile.Create(GlobalConfPath);
  try
    AssertEquals('GOVERLAY_MANGOHUD is still 0 on 2nd launch', '0', Ini.ReadString('Config', 'GOVERLAY_MANGOHUD', '1'));
    AssertEquals('GOVERLAY_VKBASALT is still 0 on 2nd launch', '0', Ini.ReadString('Config', 'GOVERLAY_VKBASALT', '1'));
    AssertEquals('GOVERLAY_OPTISCALER is still 0 on 2nd launch', '0', Ini.ReadString('Config', 'GOVERLAY_OPTISCALER', '1'));
    AssertEquals('GOVERLAY_TWEAKS is still 0 on 2nd launch', '0', Ini.ReadString('Config', 'GOVERLAY_TWEAKS', '1'));
  finally
    Ini.Free;
  end;

  // 3. Simulate 3rd Launch
  InitializeGlobalConfigDirectory;
  goverlayform.LoadGameToggleStates;

  // Verify all tools remain disabled after 3rd launch
  for i := 0 to 3 do
    AssertFalse(Format('Nav tool %d remains disabled on 3rd launch', [i]), goverlayform.FNavToolEnabled[i]);

  // 4. Navigate to MangoHud tab and verify GOVERLAY_MANGOHUD is NOT reverted to 1
  goverlayform.mangohudLabelClick(nil);

  AssertFalse('MangoHud remains disabled in FNavToolEnabled after navigating to MangoHud tab', goverlayform.FNavToolEnabled[0]);

  Ini := TIniFile.Create(GlobalConfPath);
  try
    AssertEquals('GOVERLAY_MANGOHUD is still 0 after visiting MangoHud tab', '0', Ini.ReadString('Config', 'GOVERLAY_MANGOHUD', '1'));
  finally
    Ini.Free;
  end;

  // 5. Navigate to other tool tabs and verify all flags remain 0
  goverlayform.vkbasaltLabelClick(nil);
  goverlayform.optiscalerLabelClick(nil);
  goverlayform.tweaksLabelClick(nil);

  Ini := TIniFile.Create(GlobalConfPath);
  try
    AssertEquals('GOVERLAY_MANGOHUD is still 0 after visiting all tabs', '0', Ini.ReadString('Config', 'GOVERLAY_MANGOHUD', '1'));
    AssertEquals('GOVERLAY_VKBASALT is still 0 after visiting all tabs', '0', Ini.ReadString('Config', 'GOVERLAY_VKBASALT', '1'));
    AssertEquals('GOVERLAY_OPTISCALER is still 0 after visiting all tabs', '0', Ini.ReadString('Config', 'GOVERLAY_OPTISCALER', '1'));
    AssertEquals('GOVERLAY_TWEAKS is still 0 after visiting all tabs', '0', Ini.ReadString('Config', 'GOVERLAY_TWEAKS', '1'));
  finally
    Ini.Free;
  end;
end;

procedure TGoverlayGuiTests.TestGameCardFallbackCoverGeneration;
var
  CoverPath: string;
  Jpg: TJPEGImage;
begin
  CoverPath := GetTempDir + 'test_cover_fallback_' + IntToStr(GetProcessID) + '.jpg';
  try
    if FileExists(CoverPath) then DeleteFile(CoverPath);
    if FileExists(CoverPath + '.fallback') then DeleteFile(CoverPath + '.fallback');

    GenerateFallbackCover(CoverPath, goverlayform);

    AssertTrue('Fallback cover JPEG was created', FileExists(CoverPath));
    AssertTrue('Fallback marker file was created', FileExists(CoverPath + '.fallback'));
    AssertTrue('Fallback cover file is not empty', FileSize(CoverPath) > 0);

    Jpg := TJPEGImage.Create;
    try
      Jpg.LoadFromFile(CoverPath);
      AssertEquals('Fallback cover width matches CARD_W (150)', 150, Jpg.Width);
      AssertEquals('Fallback cover height matches CARD_H (215)', 215, Jpg.Height);
    finally
      Jpg.Free;
    end;
  finally
    if FileExists(CoverPath) then DeleteFile(CoverPath);
    if FileExists(CoverPath + '.fallback') then DeleteFile(CoverPath + '.fallback');
  end;
end;

procedure TGoverlayGuiTests.TestNonSteamCoverResolutionAndAspectFill;
var
  SquareBmp, WideBmp, TargetBmp: TBitmap;
  CacheDir, CorruptPath, ValidPngPath, GameDir, GameCoverPath: string;
  LutrisDir, LutrisCoverPath: string;
  HeroicRoot, HeroicIconsDir, HeroicCacheDir: string;
  HeroicCoverPath, HeroicJsonPath, ResolvedPath: string;
  Lines: TStringList;

  procedure WritePaddedFile(const APath: string; ASize: Integer);
  var
    Data: string;
    Stream: TFileStream;
  begin
    ForceDirectories(ExtractFilePath(APath));
    Data := StringOfChar('x', ASize);
    Stream := TFileStream.Create(APath, fmCreate);
    try
      Stream.WriteBuffer(Data[1], Length(Data));
    finally
      Stream.Free;
    end;
  end;

  procedure WriteValidPng(const APath: string; AWidth, AHeight: Integer);
  var
    Bmp: TBitmap;
    Png: TPortableNetworkGraphic;
    X, Y: Integer;
  begin
    ForceDirectories(ExtractFilePath(APath));
    Bmp := TBitmap.Create;
    Png := TPortableNetworkGraphic.Create;
    try
      Bmp.SetSize(AWidth, AHeight);
      for Y := 0 to AHeight - 1 do
        for X := 0 to AWidth - 1 do
          Bmp.Canvas.Pixels[X, Y] := RGBToColor(Random(256), Random(256), Random(256));
      Png.Assign(Bmp);
      Png.SaveToFile(APath);
    finally
      Png.Free;
      Bmp.Free;
    end;
  end;

  procedure DeleteCachedCover(const AName: string);
  var
    Exts: array[0..3] of string;
    I: Integer;
    Base: string;
  begin
    Base := CacheDir + SanitizeFileName(AName);
    Exts[0] := '.png';
    Exts[1] := '.jpg';
    Exts[2] := '.jpeg';
    Exts[3] := '.webp';
    for I := Low(Exts) to High(Exts) do
      if FileExists(Base + Exts[I]) then
        DeleteFile(Base + Exts[I]);
    if FileExists(Base + '.jpg.fallback') then
      DeleteFile(Base + '.jpg.fallback');
  end;

begin
  CacheDir := IncludeTrailingPathDelimiter(IsolatedHome) +
    '.cache/goverlay/nonsteam_covers/';

  // Test 1: aspect-fill preserves the target canvas size for square and
  // widescreen sources.
  SquareBmp := TBitmap.Create;
  WideBmp := TBitmap.Create;
  TargetBmp := TBitmap.Create;
  try
    SquareBmp.SetSize(100, 100);
    SquareBmp.Canvas.Brush.Color := clRed;
    SquareBmp.Canvas.FillRect(Rect(0, 0, 100, 100));

    WideBmp.SetSize(200, 100);
    WideBmp.Canvas.Brush.Color := clBlue;
    WideBmp.Canvas.FillRect(Rect(0, 0, 200, 100));

    TargetBmp.SetSize(140, 210);
    DrawCoverAspectFill(TargetBmp, SquareBmp);
    AssertEquals('Square cover keeps target width', 140, TargetBmp.Width);
    AssertEquals('Square cover keeps target height', 210, TargetBmp.Height);

    DrawCoverAspectFill(TargetBmp, WideBmp);
    AssertEquals('Widescreen cover keeps target width', 140, TargetBmp.Width);
    AssertEquals('Widescreen cover keeps target height', 210, TargetBmp.Height);
    AssertTrue('Resampled widescreen cover center pixel is blue (non-blank)',
      Blue(ColorToRGB(TargetBmp.Canvas.Pixels[70, 105])) > 200);
  finally
    TargetBmp.Free;
    WideBmp.Free;
    SquareBmp.Free;
  end;

  // Test 2: corrupt cache file below the 2048-byte threshold is rejected.
  DeleteCachedCover('CorruptGame');
  CorruptPath := CacheDir + 'CorruptGame.jpg';
  WritePaddedFile(CorruptPath, 146);
  try
    AssertTrue('Corrupt cache file is 146 bytes', FileSize(CorruptPath) = 146);
    ResolvedPath := '';
    AssertFalse('ResolveNonSteamLocalCover rejects a 146-byte cache file',
      ResolveNonSteamLocalCover('CorruptGame', '', ResolvedPath));
  finally
    if FileExists(CorruptPath) then DeleteFile(CorruptPath);
  end;

  // Test 3: valid cached PNG is accepted and returned.
  DeleteCachedCover('ValidGame');
  ValidPngPath := CacheDir + 'ValidGame.png';
  WriteValidPng(ValidPngPath, 128, 128);
  try
    AssertTrue('Valid dummy PNG exceeds 2048 bytes', FileSize(ValidPngPath) > 2048);
    ResolvedPath := '';
    AssertTrue('ResolveNonSteamLocalCover finds a cached PNG',
      ResolveNonSteamLocalCover('ValidGame', '', ResolvedPath));
    AssertTrue('Resolved cache path ends with ValidGame.png',
      EndsText('ValidGame.png', ResolvedPath));
  finally
    if FileExists(ValidPngPath) then DeleteFile(ValidPngPath);
  end;

  // Test 4: game folder cover.png takes precedence over remote lookups.
  GameDir := IncludeTrailingPathDelimiter(GetTempDir) + 'test_game_dir';
  GameCoverPath := IncludeTrailingPathDelimiter(GameDir) + 'cover.png';
  DeleteCachedCover('RandomGame');
  if DirectoryExists(GameDir) then DeleteDirectory(GameDir, True);
  WriteValidPng(GameCoverPath, 128, 128);
  try
    AssertTrue('Game folder cover.png exceeds 2048 bytes', FileSize(GameCoverPath) > 2048);
    ResolvedPath := '';
    AssertTrue('ResolveNonSteamLocalCover finds game folder cover.png',
      ResolveNonSteamLocalCover('RandomGame', GameDir, ResolvedPath));
    AssertTrue('Resolved game folder path ends with cover.png',
      EndsText(PathDelim + 'cover.png', ResolvedPath));
  finally
    if FileExists(GameCoverPath) then DeleteFile(GameCoverPath);
    if DirectoryExists(GameDir) then DeleteDirectory(GameDir, False);
  end;

  // Test 5: Lutris coverart slug resolution.
  DeleteCachedCover('Mortal Shell 2');
  LutrisDir := IncludeTrailingPathDelimiter(IsolatedHome) +
    '.local/share/lutris/coverart/';
  LutrisCoverPath := LutrisDir + 'mortal-shell-2.jpg';
  WritePaddedFile(LutrisCoverPath, 4096);
  try
    AssertTrue('Lutris cover exceeds 2048 bytes', FileSize(LutrisCoverPath) > 2048);
    ResolvedPath := '';
    AssertTrue('ResolveNonSteamLocalCover finds Lutris coverart',
      ResolveNonSteamLocalCover('Mortal Shell 2', '', ResolvedPath));
    AssertTrue('Resolved Lutris path ends with mortal-shell-2.jpg',
      EndsText('mortal-shell-2.jpg', ResolvedPath));
  finally
    if FileExists(LutrisCoverPath) then DeleteFile(LutrisCoverPath);
    if DirectoryExists(LutrisDir) then DeleteDirectory(LutrisDir, False);
    if DirectoryExists(IncludeTrailingPathDelimiter(IsolatedHome) + '.local/share/lutris/') then
      DeleteDirectory(IncludeTrailingPathDelimiter(IsolatedHome) + '.local/share/lutris/', False);
  end;

  // Test 6: Heroic resolves the app_name from legendary_library.json before
  // looking up the matching icon.
  DeleteCachedCover('Batman Arkham Knight');
  HeroicRoot := IncludeTrailingPathDelimiter(IsolatedHome) + '.config/heroic/';
  HeroicIconsDir := HeroicRoot + 'icons/';
  HeroicCacheDir := HeroicRoot + 'store_cache/';
  HeroicCoverPath := HeroicIconsDir + 'Cowbird.jpg';
  HeroicJsonPath := HeroicCacheDir + 'legendary_library.json';
  WritePaddedFile(HeroicCoverPath, 4096);
  Lines := TStringList.Create;
  try
    Lines.Add('{"library": [{"title": "Batman Arkham Knight", "app_name": "Cowbird"}]}');
    ForceDirectories(HeroicCacheDir);
    Lines.SaveToFile(HeroicJsonPath);
  finally
    Lines.Free;
  end;
  try
    AssertTrue('Heroic icon exceeds 2048 bytes', FileSize(HeroicCoverPath) > 2048);
    ResolvedPath := '';
    AssertTrue('ResolveNonSteamLocalCover finds Heroic library icon',
      ResolveNonSteamLocalCover('Batman Arkham Knight', '', ResolvedPath));
    AssertTrue('Resolved Heroic path ends with Cowbird.jpg',
      EndsText('Cowbird.jpg', ResolvedPath));
  finally
    if FileExists(HeroicJsonPath) then DeleteFile(HeroicJsonPath);
    if FileExists(HeroicCoverPath) then DeleteFile(HeroicCoverPath);
    if DirectoryExists(HeroicCacheDir) then DeleteDirectory(HeroicCacheDir, False);
    if DirectoryExists(HeroicIconsDir) then DeleteDirectory(HeroicIconsDir, False);
    if DirectoryExists(HeroicRoot) then DeleteDirectory(HeroicRoot, False);
  end;

  // Test 7: Faugus Launcher resolves covers/<gameid>.png via games.json.
  DeleteCachedCover('No One Lives Forever 2');
  HeroicRoot := IncludeTrailingPathDelimiter(IsolatedHome) + '.local/share/faugus-launcher/';
  HeroicIconsDir := HeroicRoot + 'covers/';
  HeroicCoverPath := HeroicIconsDir + 'nolf-2.jpg';
  HeroicJsonPath := HeroicRoot + 'games.json';
  WritePaddedFile(HeroicCoverPath, 4096);
  Lines := TStringList.Create;
  try
    Lines.Add('[{"gameid": "nolf-2", "title": "No One Lives Forever 2", "path": "' +
      IncludeTrailingPathDelimiter(IsolatedHome) + '", "cover": "", "hidden": false}]');
    ForceDirectories(HeroicRoot);
    Lines.SaveToFile(HeroicJsonPath);
  finally
    Lines.Free;
  end;
  try
    ResolvedPath := '';
    AssertTrue('ResolveNonSteamLocalCover finds Faugus cover by gameid',
      ResolveNonSteamLocalCover('No One Lives Forever 2', '', ResolvedPath));
    AssertTrue('Resolved Faugus path ends with nolf-2.jpg',
      EndsText('nolf-2.jpg', ResolvedPath));
  finally
    if FileExists(HeroicJsonPath) then DeleteFile(HeroicJsonPath);
    if FileExists(HeroicCoverPath) then DeleteFile(HeroicCoverPath);
    if DirectoryExists(HeroicIconsDir) then DeleteDirectory(HeroicIconsDir, False);
    if DirectoryExists(HeroicRoot) then DeleteDirectory(HeroicRoot, False);
  end;
end;

procedure TGoverlayGuiTests.TestGameCardCustomCoverMenuItems;
var
  IdxUninstall, IdxSep, IdxSetCover, IdxResetCover: Integer;
begin
  AssertNotNull('FGameCardMenu is initialized', goverlayform.FGameCardMenu);
  AssertNotNull('FSetCoverMenuItem is initialized', goverlayform.FSetCoverMenuItem);
  AssertNotNull('FSetCoverFileMenuItem is initialized', goverlayform.FSetCoverFileMenuItem);
  AssertNotNull('FSetCoverUrlMenuItem is initialized', goverlayform.FSetCoverUrlMenuItem);
  AssertNotNull('FResetCoverMenuItem is initialized', goverlayform.FResetCoverMenuItem);
  AssertNotNull('FUninstallMenuItem is initialized', goverlayform.FUninstallMenuItem);
  AssertNotNull('FUninstallSeparatorMenuItem is initialized', goverlayform.FUninstallSeparatorMenuItem);

  // Set custom cover parent and subitems
  AssertTrue('FSetCoverMenuItem is in FGameCardMenu',
    goverlayform.FGameCardMenu.Items.IndexOf(goverlayform.FSetCoverMenuItem) >= 0);
  AssertEquals('FSetCoverMenuItem caption', 'Set custom cover',
    goverlayform.FSetCoverMenuItem.Caption);
  AssertEquals('FSetCoverMenuItem ImageIndex', 4,
    goverlayform.FSetCoverMenuItem.ImageIndex);

  AssertEquals('FSetCoverMenuItem has 2 subitems', 2,
    goverlayform.FSetCoverMenuItem.Count);
  AssertTrue('FSetCoverFileMenuItem is first subitem',
    goverlayform.FSetCoverMenuItem.Items[0] = goverlayform.FSetCoverFileMenuItem);
  AssertEquals('FSetCoverFileMenuItem caption', 'Select file...',
    goverlayform.FSetCoverFileMenuItem.Caption);
  AssertEquals('FSetCoverFileMenuItem ImageIndex', 5,
    goverlayform.FSetCoverFileMenuItem.ImageIndex);

  AssertTrue('FSetCoverUrlMenuItem is second subitem',
    goverlayform.FSetCoverMenuItem.Items[1] = goverlayform.FSetCoverUrlMenuItem);
  AssertEquals('FSetCoverUrlMenuItem caption', 'Set URL...',
    goverlayform.FSetCoverUrlMenuItem.Caption);
  AssertEquals('FSetCoverUrlMenuItem ImageIndex', 6,
    goverlayform.FSetCoverUrlMenuItem.ImageIndex);

  // Reset cover art
  AssertTrue('FResetCoverMenuItem is in FGameCardMenu',
    goverlayform.FGameCardMenu.Items.IndexOf(goverlayform.FResetCoverMenuItem) >= 0);
  AssertEquals('FResetCoverMenuItem caption', 'Reset cover art',
    goverlayform.FResetCoverMenuItem.Caption);
  AssertEquals('FResetCoverMenuItem ImageIndex', 7,
    goverlayform.FResetCoverMenuItem.ImageIndex);

  // Order assertions: Uninstall changes is the last item
  IdxSetCover := goverlayform.FGameCardMenu.Items.IndexOf(goverlayform.FSetCoverMenuItem);
  IdxResetCover := goverlayform.FGameCardMenu.Items.IndexOf(goverlayform.FResetCoverMenuItem);
  IdxSep := goverlayform.FGameCardMenu.Items.IndexOf(goverlayform.FUninstallSeparatorMenuItem);
  IdxUninstall := goverlayform.FGameCardMenu.Items.IndexOf(goverlayform.FUninstallMenuItem);

  AssertTrue('Set cover is before Reset cover', IdxSetCover < IdxResetCover);
  AssertTrue('Reset cover is before Separator', IdxResetCover < IdxSep);
  AssertTrue('Separator is right before Uninstall changes', IdxSep < IdxUninstall);
  AssertEquals('Uninstall changes is the last item',
    goverlayform.FGameCardMenu.Items.Count - 1, IdxUninstall);
  AssertEquals('FUninstallMenuItem ImageIndex', 2,
    goverlayform.FUninstallMenuItem.ImageIndex);
end;

procedure TGoverlayGuiTests.TestCustomCoverPersistenceAcrossRestart;
var
  HomeDir, CustomDir, NonSteamDir: string;
  FaugusCfgDir, FaugusDataDir, FaugusGamesJson, FaugusBannerFile, StaleNonSteamFile, FaugusMockGameDir: string;
  SteamCustomFile, NonSteamCustomFile, ResolvedPath: string;
  DummyCard: TPanel;
  OutGameName, OutSubPath, OutAppId: string;
  PaddedStream: TFileStream;
  Buffer: array[0..4095] of Byte;
  SL: TStringList;
begin
  HomeDir := IncludeTrailingPathDelimiter(GetUserDir);
  CustomDir := HomeDir + '.cache/goverlay/custom_covers/';
  NonSteamDir := HomeDir + '.cache/goverlay/nonsteam_covers/';
  ForceDirectories(CustomDir);
  ForceDirectories(NonSteamDir);

  FillChar(Buffer, SizeOf(Buffer), $AA);

  // 1. Test Steam game custom cover lookup by AppID
  SteamCustomFile := CustomDir + '999999.png';
  PaddedStream := TFileStream.Create(SteamCustomFile, fmCreate);
  try
    PaddedStream.WriteBuffer(Buffer, SizeOf(Buffer));
  finally
    PaddedStream.Free;
  end;

  ResolvedPath := '';
  AssertTrue('FindCustomCover locates Steam custom cover by AppID',
    FindCustomCover('999999', 'Any Game Name', ResolvedPath));
  AssertEquals('FindCustomCover returns the custom path', SteamCustomFile, ResolvedPath);

  // 2. Test Non-Steam game custom cover lookup by sanitized name
  NonSteamCustomFile := CustomDir + SanitizeFileName('My Custom Game') + '.jpg';
  PaddedStream := TFileStream.Create(NonSteamCustomFile, fmCreate);
  try
    PaddedStream.WriteBuffer(Buffer, SizeOf(Buffer));
  finally
    PaddedStream.Free;
  end;

  ResolvedPath := '';
  AssertTrue('FindCustomCover locates Non-Steam custom cover by sanitized name',
    FindCustomCover('', 'My Custom Game', ResolvedPath));
  AssertEquals('FindCustomCover returns non-steam custom path', NonSteamCustomFile, ResolvedPath);

  // Also verify ResolveNonSteamLocalCover uses FindCustomCover as first priority
  ResolvedPath := '';
  AssertTrue('ResolveNonSteamLocalCover prioritizes custom cover',
    ResolveNonSteamLocalCover('My Custom Game', '', ResolvedPath));
  AssertEquals('ResolveNonSteamLocalCover returns custom cover', NonSteamCustomFile, ResolvedPath);

  // 2b. Verify ResolveNonSteamLocalCover prefers cross-directory Faugus cover over stale nonsteam_covers/ cache,
  //     and FindCustomCover does not return nonsteam_covers/ automatic cache entries
  FaugusCfgDir := HomeDir + '.config/faugus-launcher/';
  FaugusDataDir := HomeDir + '.local/share/faugus-launcher/banners/';
  FaugusMockGameDir := HomeDir + 'mock_faugus_nolf2/';
  ForceDirectories(FaugusCfgDir);
  ForceDirectories(FaugusDataDir);
  ForceDirectories(FaugusMockGameDir);

  StaleNonSteamFile := NonSteamDir + SanitizeFileName('Faugus Cross Game') + '.jpg';
  PaddedStream := TFileStream.Create(StaleNonSteamFile, fmCreate);
  try
    PaddedStream.WriteBuffer(Buffer, SizeOf(Buffer));
  finally
    PaddedStream.Free;
  end;

  FaugusBannerFile := FaugusDataDir + 'faugus-cross-id.png';
  PaddedStream := TFileStream.Create(FaugusBannerFile, fmCreate);
  try
    PaddedStream.WriteBuffer(Buffer, SizeOf(Buffer));
  finally
    PaddedStream.Free;
  end;

  FaugusGamesJson := FaugusCfgDir + 'games.json';
  SL := TStringList.Create;
  try
    SL.Text := '[{"gameid":"faugus-cross-id","title":"Faugus Cross Game","path":"' +
      FaugusMockGameDir + '","cover":"","hidden":false}]';
    SL.SaveToFile(FaugusGamesJson);
  finally
    SL.Free;
  end;

  ResolvedPath := '';
  AssertFalse('FindCustomCover must not match stale nonsteam_covers/ cache',
    FindCustomCover('', 'Faugus Cross Game', ResolvedPath));
  ResolvedPath := '';
  AssertTrue('ResolveNonSteamLocalCover finds cross-directory Faugus banner',
    ResolveNonSteamLocalCover('Faugus Cross Game', FaugusMockGameDir, ResolvedPath));
  AssertEquals('Cross-directory Faugus banner takes precedence over stale nonsteam_covers/ cache',
    FaugusBannerFile, ResolvedPath);

  if FileExists(FaugusGamesJson) then DeleteFile(FaugusGamesJson);
  if FileExists(FaugusBannerFile) then DeleteFile(FaugusBannerFile);
  if FileExists(StaleNonSteamFile) then DeleteFile(StaleNonSteamFile);

  // 3. Test GetCardGameInfo parses AppId from Steam card Hint format: '(AppID) Name'#10'Path'
  DummyCard := TPanel.Create(goverlayform);
  try
    DummyCard.Hint := '(1091500) Cyberpunk 2077' + LineEnding + '/path/to/game';
    AssertTrue('GetCardGameInfo succeeds',
      TGamesTabHelper(goverlayform.FGamesHelper).GetCardGameInfo(DummyCard, OutGameName, OutSubPath, OutAppId));
    AssertEquals('Parsed AppID matches', '1091500', OutAppId);
    AssertEquals('Parsed GameName matches', 'Cyberpunk 2077', OutGameName);
    AssertEquals('Parsed SubPath matches', '/path/to/game', OutSubPath);
  finally
    DummyCard.Free;
  end;

  // Cleanup
  if FileExists(SteamCustomFile) then DeleteFile(SteamCustomFile);
  if FileExists(NonSteamCustomFile) then DeleteFile(NonSteamCustomFile);
end;

procedure TGoverlayGuiTests.TestToolToggleOffPreservesConfigFiles;
var
  GlobalConfDir, GlobalMangoPath, GlobalOptiPath, GlobalBgmodPath: string;
  Lines: TStringList;
  Ini: TIniFile;
  i: Integer;
begin
  goverlayform.FActiveGameName := '';
  GlobalConfDir := goverlayform.GetGameConfigDir('');
  ForceDirectories(GlobalConfDir);
  GlobalMangoPath := GlobalConfDir + 'MangoHud.conf';
  GlobalOptiPath  := GlobalConfDir + 'OptiScaler.ini';
  GlobalBgmodPath := GlobalConfDir + 'bgmod.conf';

  // Seed custom MangoHud config
  Lines := TStringList.Create;
  try
    Lines.Add('fps_limit=144');
    Lines.Add('cpu_temp=1');
    Lines.SaveToFile(GlobalMangoPath);
  finally
    Lines.Free;
  end;

  // Seed custom OptiScaler config
  Lines := TStringList.Create;
  try
    Lines.Add('[Upscalers]');
    Lines.Add('Dx12=xess');
    Lines.SaveToFile(GlobalOptiPath);
  finally
    Lines.Free;
  end;

  // Seed custom bgmod.conf with custom [Env] variable
  Lines := TStringList.Create;
  try
    Lines.Add('[Config]');
    Lines.Add('GOVERLAY_MANGOHUD=1');
    Lines.Add('GOVERLAY_OPTISCALER=1');
    Lines.Add('GOVERLAY_TWEAKS=1');
    Lines.Add('[Env]');
    Lines.Add('CUSTOM_TEST_VAR=special_value');
    Lines.SaveToFile(GlobalBgmodPath);
  finally
    Lines.Free;
  end;

  // Toggle OFF MangoHud, OptiScaler, and Tweaks
  for i := 0 to 3 do
    goverlayform.SetGameToolEnabled('', i, False);
  goverlayform.LoadGameToggleStates;

  // Verify bgmod.conf flags are 0
  Ini := TIniFile.Create(GlobalBgmodPath);
  try
    AssertEquals('GOVERLAY_MANGOHUD is 0', '0', Ini.ReadString('Config', 'GOVERLAY_MANGOHUD', '1'));
    AssertEquals('GOVERLAY_OPTISCALER is 0', '0', Ini.ReadString('Config', 'GOVERLAY_OPTISCALER', '1'));
    AssertEquals('GOVERLAY_TWEAKS is 0', '0', Ini.ReadString('Config', 'GOVERLAY_TWEAKS', '1'));
    // Verify [Env] was NOT wiped
    AssertEquals('CUSTOM_TEST_VAR is preserved', 'special_value', Ini.ReadString('Env', 'CUSTOM_TEST_VAR', ''));
  finally
    Ini.Free;
  end;

  // Verify MangoHud.conf and OptiScaler.ini were NOT deleted
  AssertTrue('MangoHud.conf preserved on toggle off', FileExists(GlobalMangoPath));
  AssertTrue('OptiScaler.ini preserved on toggle off', FileExists(GlobalOptiPath));
  AssertTrue('MangoHud.conf content intact', Pos('fps_limit=144', ReadFileText(GlobalMangoPath)) > 0);
  AssertTrue('OptiScaler.ini content intact', Pos('Dx12=xess', ReadFileText(GlobalOptiPath)) > 0);
end;

procedure TGoverlayGuiTests.TestPerGameLaunchCommandImmediateUpdate;
var
  DummyCard: TPanel;
  GlobalExpected, GameExpected: string;
begin
  goverlayform.FRuntimeProfile := False;
  goverlayform.FActiveGameName := '';
  GlobalExpected := goverlayform.GetLaunchCommand;
  AssertTrue('Global command references global dir', Pos('global', GlobalExpected) > 0);

  // Simulate clicking a game card
  DummyCard := TPanel.Create(goverlayform);
  try
    DummyCard.Parent := goverlayform;
    DummyCard.Hint := '(99999) CyberTestGame' + LineEnding + '/games/CyberTestGame';
    TGamesTabHelper(goverlayform.FGamesHelper).GameCardClick(DummyCard);

    AssertEquals('FActiveGameName set to game', 'CyberTestGame', goverlayform.FActiveGameName);
    GameExpected := goverlayform.GetLaunchCommand;
    AssertTrue('FLaunchCommand updated immediately to CyberTestGame', Pos('CyberTestGame', goverlayform.FLaunchCommand) > 0);
    AssertEquals('FLaunchCommand matches GetLaunchCommand', GameExpected, goverlayform.FLaunchCommand);

    // Simulate clicking empty space on games tab to return to global
    TGamesTabHelper(goverlayform.FGamesHelper).GamesEmptySpaceClick(nil);
    AssertEquals('FActiveGameName cleared to global', '', goverlayform.FActiveGameName);
    AssertTrue('FLaunchCommand reset immediately to global', Pos('global', goverlayform.FLaunchCommand) > 0);
  finally
    DummyCard.Free;
    goverlayform.FRuntimeProfile := True;
  end;
end;

procedure TGoverlayGuiTests.TestOptiLatencyFlexSave;
var
  Content: string;
begin
  SeedOptiScalerFiles;
  NavigateOptiScalerTab;
  goverlayform.forcelatencyflexCheckBox.Checked := True;
  goverlayform.latencyflexComboBox.ItemIndex := 1;
  SaveOpti;
  Content := ReadFileText(FakeIniPath);
  AssertTrue('force_latencyflex=1 persisted', Pos('force_latencyflex=1', Content) > 0);
  AssertTrue('latencyflex_mode=1 persisted', Pos('latencyflex_mode=1', Content) > 0);

  goverlayform.LoadOptiScalerConfig;
  AssertTrue('forcelatencyflexCheckBox reloaded', goverlayform.forcelatencyflexCheckBox.Checked);
  AssertEquals('latencyflexComboBox reloaded', 1, goverlayform.latencyflexComboBox.ItemIndex);

  goverlayform.forcelatencyflexCheckBox.Checked := False;
  SaveOpti;
  Content := ReadFileText(FakeIniPath);
  AssertTrue('force_latencyflex=0 persisted', Pos('force_latencyflex=0', Content) > 0);
  AssertTrue('latencyflex_mode=0 persisted', Pos('latencyflex_mode=0', Content) > 0);
end;

procedure TGoverlayGuiTests.TestOptiTraceLogSave;
var
  Content: string;
begin
  SeedOptiScalerFiles;
  NavigateOptiScalerTab;
  goverlayform.tracelogCheckBox.Checked := True;
  SaveOpti;
  Content := ReadFileText(FakeIniPath);
  AssertTrue('enable_trace_logs=1 persisted', Pos('enable_trace_logs=1', Content) > 0);

  goverlayform.LoadOptiScalerConfig;
  AssertTrue('tracelogCheckBox reloaded', goverlayform.tracelogCheckBox.Checked);

  goverlayform.tracelogCheckBox.Checked := False;
  SaveOpti;
  Content := ReadFileText(FakeIniPath);
  AssertTrue('enable_trace_logs=0 persisted', Pos('enable_trace_logs=0', Content) > 0);
end;

procedure TGoverlayGuiTests.TestOptiUpdateButtonsGuarded;
begin
  // Both buttons are wired, but in GOVERLAY_TEST mode their handlers exit
  // before any network activity - clicking must be a harmless no-op.
  NavigateOptiScalerTab;
  AssertTrue('checkupdBitbtn bound', Assigned(goverlayform.checkupdBitbtn.OnClick));
  goverlayform.checkupdBitbtn.OnClick(goverlayform.checkupdBitbtn);
  AssertTrue('updatebitBtn bound', Assigned(goverlayform.updatebitBtn.OnClick));
  goverlayform.updatebitBtn.OnClick(goverlayform.updatebitBtn);
  AssertFalse('no OptiScaler download appeared',
    FileExists(IsolatedHome + '/.local/share/goverlay/gameconfig/global/OptiScaler.dll'));
end;

procedure TGoverlayGuiTests.TestOptiShortcutCaptureBound;
begin
  // Capture button opens a modal key-capture form; verify wiring only.
  NavigateOptiScalerTab;
  AssertTrue('shortcut capture button exists', Assigned(goverlayform.FOsShortcutCaptureBtn));
  AssertTrue('shortcut capture button bound', Assigned(goverlayform.FOsShortcutCaptureBtn.OnClick));
end;

procedure TGoverlayGuiTests.TestOptiShortcutCapturePersistsAcrossTabSwitch;
var
  Key: Word;
  Content: string;
begin
  SeedOptiScalerFiles;
  NavigateOptiScalerTab;

  // Capture PageUp (VK_PRIOR = $21)
  goverlayform.FCaptureBtn := goverlayform.FOsShortcutCaptureBtn;
  Key := $21;
  goverlayform.CaptureFormKeyDown(nil, Key, []);
  AssertEquals('PageUp stored in shortcutkeyComboBox', '0x21', goverlayform.shortcutkeyComboBox.Text);
  AssertTrue('Button caption shows PageUp immediately',
    Pos('PageUp', goverlayform.FOsShortcutCaptureBtn.Caption) > 0);
  Content := ReadFileText(OptiIniPath);
  AssertTrue('ShortcutKey=0x21 persisted to OptiScaler.ini immediately',
    Pos('ShortcutKey=0x21', Content) > 0);

  // Switch to Frame Interpolation tab and back to OptiScaler tab
  goverlayform.goverlayPageControl.ActivePage := goverlayform.losslessScalingTabSheet;
  goverlayform.losslessScalingTabSheetShow(nil);
  goverlayform.goverlayPageControl.ActivePage := goverlayform.optiscalerTabSheet;
  goverlayform.optiscalerTabSheetShow(nil);

  AssertEquals('shortcutkeyComboBox retains 0x21 after tab switch', '0x21', goverlayform.shortcutkeyComboBox.Text);
  AssertTrue('Button caption retains PageUp after tab switch',
    Pos('PageUp', goverlayform.FOsShortcutCaptureBtn.Caption) > 0);

  // Capture Numpad* (VK_MULTIPLY = $6A) and verify round-trip
  goverlayform.FCaptureBtn := goverlayform.FOsShortcutCaptureBtn;
  Key := $6A;
  goverlayform.CaptureFormKeyDown(nil, Key, []);
  Content := ReadFileText(OptiIniPath);
  AssertTrue('ShortcutKey=0x6a persisted to OptiScaler.ini',
    Pos('shortcutkey=0x6a', LowerCase(Content)) > 0);

  goverlayform.goverlayPageControl.ActivePage := goverlayform.losslessScalingTabSheet;
  goverlayform.losslessScalingTabSheetShow(nil);
  goverlayform.goverlayPageControl.ActivePage := goverlayform.optiscalerTabSheet;
  goverlayform.optiscalerTabSheetShow(nil);

  AssertEquals('shortcutkeyComboBox retains 0x6a after tab switch', '0x6a', LowerCase(goverlayform.shortcutkeyComboBox.Text));
  AssertTrue('Button caption retains Numpad* after tab switch',
    Pos('Numpad*', goverlayform.FOsShortcutCaptureBtn.Caption) > 0);
end;

procedure TGoverlayGuiTests.TestMangoKeybindCapturePersistsAcrossMenuSwitch;
var
  Key: Word;
  Content: string;
begin
  NavigateMangoHud;
  try
    // 1. Capture FPS limit toggle key (F8 = $77) without touching any other control
    goverlayform.goverlayPageControl.ActivePage := goverlayform.performanceTabSheet;
    AssertTrue('FLimitCaptureBtn exists', Assigned(goverlayform.FLimitCaptureBtn));
    goverlayform.FCaptureBtn := goverlayform.FLimitCaptureBtn;
    Key := $77; // VK_F8
    goverlayform.CaptureFormKeyDown(nil, Key, []);

    AssertEquals('fpslimtoggleComboBox updated to F8', 'F8', goverlayform.fpslimtoggleComboBox.Text);
    AssertTrue('FLimitCaptureBtn caption shows F8', Pos('F8', goverlayform.FLimitCaptureBtn.Caption) > 0);
    Content := ReadFileText(MangoConfPath);
    AssertTrue('toggle_fps_limit=F8 persisted to MangoHud.conf immediately',
      Pos('toggle_fps_limit=F8', Content) > 0);

    // 2. Capture HUD toggle key (F9 = $78) and Logging toggle key (F10 = $79)
    goverlayform.goverlayPageControl.ActivePage := goverlayform.visualTabSheet;
    AssertTrue('FVisualCaptureBtn exists', Assigned(goverlayform.FVisualCaptureBtn));
    goverlayform.FCaptureBtn := goverlayform.FVisualCaptureBtn;
    Key := $78; // VK_F9
    goverlayform.CaptureFormKeyDown(nil, Key, []);
    AssertEquals('hudonoffComboBox updated to F9', 'F9', goverlayform.hudonoffComboBox.Text);
    AssertTrue('FVisualCaptureBtn caption shows F9', Pos('F9', goverlayform.FVisualCaptureBtn.Caption) > 0);

    goverlayform.goverlayPageControl.ActivePage := goverlayform.extrasTabSheet;
    AssertTrue('FLoggingCaptureBtn exists', Assigned(goverlayform.FLoggingCaptureBtn));
    goverlayform.FCaptureBtn := goverlayform.FLoggingCaptureBtn;
    Key := $79; // VK_F10
    goverlayform.CaptureFormKeyDown(nil, Key, []);
    AssertEquals('logtoggleComboBox updated to F10', 'F10', goverlayform.logtoggleComboBox.Text);
    AssertTrue('FLoggingCaptureBtn caption shows F10', Pos('F10', goverlayform.FLoggingCaptureBtn.Caption) > 0);

    Content := ReadFileText(MangoConfPath);
    AssertTrue('toggle_hud=F9 persisted to MangoHud.conf immediately',
      Pos('toggle_hud=F9', Content) > 0);
    AssertTrue('toggle_logging=F10 persisted to MangoHud.conf immediately',
      Pos('toggle_logging=F10', Content) > 0);

    // 3. Switch to another sidebar menu and back to MangoHud (triggers LoadMangoHudConfig)
    goverlayform.gamesLabelClick(nil);
    goverlayform.mangohudLabelClick(nil);

    AssertEquals('fpslimtoggleComboBox retains F8 after menu switch', 'F8', goverlayform.fpslimtoggleComboBox.Text);
    AssertTrue('FLimitCaptureBtn caption retains F8 after menu switch', Pos('F8', goverlayform.FLimitCaptureBtn.Caption) > 0);
    AssertEquals('hudonoffComboBox retains F9 after menu switch', 'F9', goverlayform.hudonoffComboBox.Text);
    AssertTrue('FVisualCaptureBtn caption retains F9 after menu switch', Pos('F9', goverlayform.FVisualCaptureBtn.Caption) > 0);
    AssertEquals('logtoggleComboBox retains F10 after menu switch', 'F10', goverlayform.logtoggleComboBox.Text);
    AssertTrue('FLoggingCaptureBtn caption retains F10 after menu switch', Pos('F10', goverlayform.FLoggingCaptureBtn.Caption) > 0);
  finally
    goverlayform.FCaptureBtn := nil;
  end;
end;

procedure TGoverlayGuiTests.TestOptiScalerToggleNvidiaReEnableState;
begin
  SeedOptiScalerFiles;
  NavigateOptiScalerTab;
  goverlayform.nvidiaRadioButton.Checked := True;
  AssertFalse('spoofCheckBox disabled on nvidia', goverlayform.spoofCheckBox.Enabled);
  AssertFalse('forcereflexCheckBox disabled on nvidia', goverlayform.forcereflexCheckBox.Enabled);

  // Ensure tool is currently enabled
  goverlayform.FNavToolEnabled[2] := True;

  // Toggle OptiScaler OFF (tool index 2)
  goverlayform.FNavToolEnabled[2] := False;
  goverlayform.ApplyToolEnabledState(2, False);
  AssertFalse('OptiScaler tool disabled', goverlayform.FNavToolEnabled[2]);

  // Toggle OptiScaler ON
  goverlayform.FNavToolEnabled[2] := True;
  goverlayform.ApplyToolEnabledState(2, True);
  AssertTrue('OptiScaler tool re-enabled', goverlayform.FNavToolEnabled[2]);

  // Verify Nvidia restrictions remain enforced after re-enabling
  AssertFalse('spoofCheckBox stays disabled on nvidia after re-enable', goverlayform.spoofCheckBox.Enabled);
  AssertFalse('forcereflexCheckBox stays disabled on nvidia after re-enable', goverlayform.forcereflexCheckBox.Enabled);
end;

procedure TGoverlayGuiTests.TestGlobalOptiScalerToggleSync;
var
  GlobalDir: string;
begin
  SeedOptiScalerFiles;
  goverlayform.FActiveGameName := '';
  GlobalDir := IsolatedHome + '/.local/share/goverlay/gameconfig/global/';

  // Delete OptiScaler.ini in global profile to test population
  if FileExists(GlobalDir + 'OptiScaler.ini') then
    DeleteFile(GlobalDir + 'OptiScaler.ini');

  goverlayform.FNavToolEnabled[2] := False;

  // Save/enable OptiScaler in global mode
  goverlayform.SaveOptiScalerConfig(True);
  goverlayform.SetGameToolEnabled('', 2, True);
  goverlayform.LoadGameToggleStates;

  // Assert global profile OptiScaler.ini is created immediately
  AssertTrue('OptiScaler.ini created in global profile on save/enable', FileExists(GlobalDir + 'OptiScaler.ini'));
end;

procedure TGoverlayGuiTests.TestPciDevComboChangeStartsAutoSave;
begin
  goverlayform.FLoadingConfig := False;
  goverlayform.autoSaveTimer.Enabled := False;
  if goverlayform.pcidevComboBox.Items.Count = 0 then
    goverlayform.pcidevComboBox.Items.Add('GPU 0: Test GPU');
  goverlayform.pcidevComboBox.ItemIndex := 0;
  AssertTrue('pcidevComboBox has an OnChange handler', Assigned(goverlayform.pcidevComboBox.OnChange));
  goverlayform.pcidevComboBox.OnChange(goverlayform.pcidevComboBox);
  AssertTrue('Changing the active GPU schedules an autosave', goverlayform.autoSaveTimer.Enabled);
  goverlayform.autoSaveTimer.Enabled := False;
end;

procedure TGoverlayGuiTests.TestCommandPanelRightMarginConsistency;
begin
  // Floating action dock and overlays must be instantiated
  AssertTrue('FFADock created', Assigned(goverlayform.FFADock));
  AssertTrue('FFloatingToast created', Assigned(goverlayform.FFloatingToast));
  AssertTrue('FFloatingProgress created', Assigned(goverlayform.FFloatingProgress));

  // Legacy bottom bar is hidden on all tabs
  goverlayform.mangohudLabel.OnClick(goverlayform.mangohudLabel);
  AssertFalse('goverlaybarPanel hidden on MangoHud tab', goverlayform.goverlaybarPanel.Visible);

  goverlayform.optiscalerLabel.OnClick(goverlayform.optiscalerLabel);
  AssertFalse('goverlaybarPanel hidden on OptiScaler tab', goverlayform.goverlaybarPanel.Visible);

  goverlayform.tweaksLabel.OnClick(goverlayform.tweaksLabel);
  AssertFalse('goverlaybarPanel hidden on Tweaks tab', goverlayform.goverlaybarPanel.Visible);

  goverlayform.vkbasaltLabel.OnClick(goverlayform.vkbasaltLabel);
  AssertFalse('goverlaybarPanel hidden on vkBasalt tab', goverlayform.goverlaybarPanel.Visible);

  // Test Auto-Save Floating Toast trigger
  goverlayform.ShowSavedStatus;
  AssertTrue('ShowSavedStatus executes cleanly without error', True);
end;

procedure TGoverlayGuiTests.TestFloatingActionDockAndFinishDialog;
var
  TestPanel: TPanel;
begin
  AssertTrue('FFADock is assigned', Assigned(goverlayform.FFADock));
  AssertEquals('goverlayPageControl BorderSpacing.Bottom is 0', 0, goverlayform.goverlayPageControl.BorderSpacing.Bottom);

  // Switch to MangoHud tab -> dock updated (Preview, Menu, Finish)
  goverlayform.mangohudLabel.OnClick(goverlayform.mangohudLabel);
  AssertFalse('Legacy goverlaybarPanel is not visible on MangoHud', goverlayform.goverlaybarPanel.Visible);
  AssertTrue('Dock is visible on MangoHud', goverlayform.FFADock.Visible);

  // Switch to Tweaks tab -> dock updated (Add, Finish)
  goverlayform.tweaksLabel.OnClick(goverlayform.tweaksLabel);
  AssertFalse('Legacy goverlaybarPanel is not visible on Tweaks', goverlayform.goverlaybarPanel.Visible);
  AssertTrue('Dock is visible on Tweaks', goverlayform.FFADock.Visible);

  // Switch to OptiScaler tab -> dock updated to solo Finish pill
  goverlayform.optiscalerLabel.OnClick(goverlayform.optiscalerLabel);
  AssertFalse('Legacy goverlaybarPanel is not visible on OptiScaler', goverlayform.goverlaybarPanel.Visible);
  AssertTrue('Dock is visible on OptiScaler', goverlayform.FFADock.Visible);

  // Returning from a tool tab via Library opens the Profile Hub (dock hidden there)
  goverlayform.gamesLabelClick(nil);
  AssertFalse('Dock is hidden in Profile Hub', goverlayform.FFADock.Visible);
  // Clicking Library again from the Hub exits to the Games library tab with the dock visible
  goverlayform.gamesLabelClick(nil);
  AssertTrue('Dock is visible on Games library tab', goverlayform.FFADock.Visible);

  // Click a game card -> transitions to MangoHud, dock visible, legacy bar hidden
  TestPanel := TPanel.Create(nil);
  try
    TestPanel.Hint := 'TestGameDock';
    goverlayform.GameCardClick(TestPanel);
    AssertFalse('Legacy goverlaybarPanel is NOT visible after game card click', goverlayform.goverlaybarPanel.Visible);
    AssertFalse('Dock is hidden in Game Hub after game card click', goverlayform.FFADock.Visible);
  finally
    TestPanel.Free;
    goverlayform.gamesLabelClick(nil);
  end;

  // Hover and press state tests for Finish pill
  AssertFalse('Finish button not hovered initially', goverlayform.FFADock.FinishHovered);
  AssertFalse('Finish button not pressed initially', goverlayform.FFADock.FinishPressed);

  goverlayform.FFADock.SimulateFinishHover(True);
  AssertTrue('Finish button is hovered', goverlayform.FFADock.FinishHovered);

  goverlayform.FFADock.SimulateFinishPress(True);
  AssertTrue('Finish button is pressed', goverlayform.FFADock.FinishPressed);

  goverlayform.FFADock.SimulateFinishPress(False);
  AssertFalse('Finish button is no longer pressed', goverlayform.FFADock.FinishPressed);

  goverlayform.FFADock.SimulateFinishHover(False);
  AssertFalse('Finish button is no longer hovered', goverlayform.FFADock.FinishHovered);

  // Hover and press state tests for secondary dock buttons
  AssertFalse('Menu button not hovered initially', goverlayform.FFADock.MenuHovered);
  goverlayform.FFADock.SimulateMenuHover(True);
  AssertTrue('Menu button is hovered', goverlayform.FFADock.MenuHovered);
  goverlayform.FFADock.SimulateMenuPress(True);
  AssertTrue('Menu button is pressed', goverlayform.FFADock.MenuPressed);
  goverlayform.FFADock.SimulateMenuPress(False);
  goverlayform.FFADock.SimulateMenuHover(False);
  AssertFalse('Menu button is no longer hovered', goverlayform.FFADock.MenuHovered);

  AssertFalse('Preview button not hovered initially', goverlayform.FFADock.PreviewHovered);
  goverlayform.FFADock.SimulatePreviewHover(True);
  AssertTrue('Preview button is hovered', goverlayform.FFADock.PreviewHovered);
  goverlayform.FFADock.SimulatePreviewPress(True);
  AssertTrue('Preview button is pressed', goverlayform.FFADock.PreviewPressed);
  goverlayform.FFADock.SimulatePreviewPress(False);
  goverlayform.FFADock.SimulatePreviewHover(False);
  AssertFalse('Preview button is no longer hovered', goverlayform.FFADock.PreviewHovered);

  AssertFalse('Add button not hovered initially', goverlayform.FFADock.AddHovered);
  goverlayform.FFADock.SimulateAddHover(True);
  AssertTrue('Add button is hovered', goverlayform.FFADock.AddHovered);
  goverlayform.FFADock.SimulateAddPress(True);
  AssertTrue('Add button is pressed', goverlayform.FFADock.AddPressed);
  goverlayform.FFADock.SimulateAddPress(False);
  goverlayform.FFADock.SimulateAddHover(False);
  AssertFalse('Add button is no longer hovered', goverlayform.FFADock.AddHovered);

  // Progress overlay test
  goverlayform.FFloatingProgress.ShowProgress('Testing progress...', 50);
  AssertTrue('Progress banner is visible', goverlayform.FFloatingProgress.Visible);
  goverlayform.FFloatingProgress.HideProgress;
  AssertFalse('Progress banner is hidden', goverlayform.FFloatingProgress.Visible);
end;

procedure TGoverlayGuiTests.TestPasCubeAutoLaunchHiddenAndLowercaseUpscalers;
begin
  AssertFalse('Auto launch PasCube menu item hidden in settings menu', goverlayform.FCubeAutoLaunchItem.Visible);
  AssertEquals('preferredUpscalerComboBox item 0 is lowercase auto', 'auto', goverlayform.preferredUpscalerComboBox.Items[0]);
  AssertEquals('preferredUpscalerComboBox item 1 is lowercase xess', 'xess', goverlayform.preferredUpscalerComboBox.Items[1]);
  AssertEquals('preferredUpscalerComboBox item 2 is lowercase fsr21', 'fsr21', goverlayform.preferredUpscalerComboBox.Items[2]);
  AssertEquals('preferredUpscalerComboBox item 3 is lowercase fsr22', 'fsr22', goverlayform.preferredUpscalerComboBox.Items[3]);
  AssertEquals('preferredUpscalerComboBox item 4 is lowercase fsr4', 'fsr4', goverlayform.preferredUpscalerComboBox.Items[4]);
  AssertEquals('preferredUpscalerComboBox item 5 is lowercase dlss', 'dlss', goverlayform.preferredUpscalerComboBox.Items[5]);
end;

procedure TGoverlayGuiTests.TestLaunchSplashSettingsMenuItem;
var
  IdxCreate, IdxSplash: Integer;
  ConfigPath, BgmodPath: string;
  Ini: TIniFile;
begin
  AssertNotNull('Launch splash menu item is assigned', goverlayform.FLaunchSplashItem);
  AssertEquals('Launch splash menu item caption is correct', 'Show launch splash screen', goverlayform.FLaunchSplashItem.Caption);
  AssertTrue('Launch splash menu item AutoCheck is True', goverlayform.FLaunchSplashItem.AutoCheck);
  AssertTrue('Launch splash menu item defaults to Checked', goverlayform.FLaunchSplashItem.Checked);
  AssertTrue('FShowLaunchSplash defaults to True', goverlayform.FShowLaunchSplash);

  // Position: directly beneath FCreateSteamShortcutItem
  IdxCreate := goverlayform.settingsMenu.Items.IndexOf(goverlayform.FCreateSteamShortcutItem);
  IdxSplash := goverlayform.settingsMenu.Items.IndexOf(goverlayform.FLaunchSplashItem);
  AssertTrue('FCreateSteamShortcutItem exists in settingsMenu', IdxCreate >= 0);
  AssertTrue('FLaunchSplashItem exists in settingsMenu', IdxSplash >= 0);
  AssertEquals('FLaunchSplashItem is directly beneath FCreateSteamShortcutItem', IdxCreate + 1, IdxSplash);

  // Test toggle: uncheck
  goverlayform.FLaunchSplashItem.Checked := False;
  goverlayform.LaunchSplashMenuItemClick(goverlayform.FLaunchSplashItem);
  AssertFalse('FShowLaunchSplash updated to False', goverlayform.FShowLaunchSplash);

  // Verify persistence in goverlay.conf
  ConfigPath := GetConfigFilePath;
  AssertTrue('goverlay.conf exists', FileExists(ConfigPath));
  Ini := TIniFile.Create(ConfigPath);
  try
    AssertFalse('ShowLaunchSplash saved as False in goverlay.conf', Ini.ReadBool('General', 'ShowLaunchSplash', True));
  finally
    Ini.Free;
  end;

  // Verify persistence in global bgmod.conf
  BgmodPath := goverlayform.GetGameConfigDir('') + 'bgmod.conf';
  if FileExists(BgmodPath) then
  begin
    Ini := TIniFile.Create(BgmodPath);
    try
      AssertEquals('SHOW_LAUNCH_SPLASH saved as 0 in bgmod.conf', '0', Ini.ReadString('Config', 'SHOW_LAUNCH_SPLASH', '1'));
    finally
      Ini.Free;
    end;
  end;

  // Test toggle: check again
  goverlayform.FLaunchSplashItem.Checked := True;
  goverlayform.LaunchSplashMenuItemClick(goverlayform.FLaunchSplashItem);
  AssertTrue('FShowLaunchSplash restored to True', goverlayform.FShowLaunchSplash);

  Ini := TIniFile.Create(ConfigPath);
  try
    AssertTrue('ShowLaunchSplash restored to True in goverlay.conf', Ini.ReadBool('General', 'ShowLaunchSplash', False));
  finally
    Ini.Free;
  end;

  if FileExists(BgmodPath) then
  begin
    Ini := TIniFile.Create(BgmodPath);
    try
      AssertEquals('SHOW_LAUNCH_SPLASH restored to 1 in bgmod.conf', '1', Ini.ReadString('Config', 'SHOW_LAUNCH_SPLASH', '0'));
    finally
      Ini.Free;
    end;
  end;
end;

procedure TGoverlayGuiTests.TestRuntimeProfileSettingAndStaticShortCommand;
var
  Panel: TPanel;
  ShortBin, GlobalConf: string;
  Ini: TIniFile;
  IdxSplash, IdxRuntime: Integer;
begin
  AssertNotNull('Runtime profile menu item is assigned', goverlayform.FRuntimeProfileItem);
  AssertTrue('Runtime profile menu item AutoCheck is True', goverlayform.FRuntimeProfileItem.AutoCheck);
  AssertTrue('Automatic profile selection defaults to on', goverlayform.FRuntimeProfile);
  AssertTrue('Runtime profile menu item defaults to Checked', goverlayform.FRuntimeProfileItem.Checked);
  IdxSplash := goverlayform.settingsMenu.Items.IndexOf(goverlayform.FLaunchSplashItem);
  IdxRuntime := goverlayform.settingsMenu.Items.IndexOf(goverlayform.FRuntimeProfileItem);
  AssertEquals('Runtime profile item sits directly beneath launch splash', IdxSplash + 1, IdxRuntime);

  goverlayform.gamesLabelClick(nil);
  ShortBin := GetUnifiedBgmodPath;
  ForceDirectories(goverlayform.GetGameConfigDir(''));

  Panel := TPanel.Create(nil);
  try
    // Steam game uses short bgmod/bgmod + %command%, unaffected by gamemode / RE Engine RT
    Panel.Hint := '(424242) Short Cmd Steam' + LineEnding + IsolatedHome + '/short_steam';
    goverlayform.GameCardClick(Panel);
    AssertEquals('Steam game uses short unified command',
      '"' + ShortBin + '" %command%', goverlayform.GetLaunchCommand);

    goverlayform.GetPerformanceCheckBox(0).Checked := True;
    if Assigned(goverlayform.FReEngineRTCheckBox) then
      goverlayform.FReEngineRTCheckBox.Checked := True;
    AssertEquals('Static launch command does not append gamemoderun or WineDetectionEnabled',
      '"' + ShortBin + '" %command%', goverlayform.GetLaunchCommand);
    goverlayform.GetPerformanceCheckBox(0).Checked := False;
    if Assigned(goverlayform.FReEngineRTCheckBox) then
      goverlayform.FReEngineRTCheckBox.Checked := False;

    // Non-Steam game uses short bgmod/bgmod without %command%
    Panel.Hint := 'ShortCmdHeroic' + LineEnding + IsolatedHome + '/short_heroic';
    goverlayform.GameCardClick(Panel);
    AssertEquals('Non-Steam game uses short unified wrapper path',
      ShortBin + ' ', goverlayform.GetLaunchCommand);

    // Opt-out persists to goverlay.conf and global bgmod.conf
    goverlayform.FRuntimeProfileItem.Checked := False;
    goverlayform.RuntimeProfileMenuItemClick(goverlayform.FRuntimeProfileItem);
    AssertFalse('FRuntimeProfile updated to False', goverlayform.FRuntimeProfile);
    Ini := TIniFile.Create(GetConfigFilePath);
    try
      AssertFalse('goverlay.conf stores opt-out',
        Ini.ReadBool('General', GOVERLAY_KEY_RUNTIME_PROFILE, True));
    finally
      Ini.Free;
    end;
    GlobalConf := goverlayform.GetGameConfigDir('') + 'bgmod.conf';
    Ini := TIniFile.Create(GlobalConf);
    try
      AssertEquals('global bgmod.conf stores RUNTIME_PROFILE=0', '0',
        Ini.ReadString('Config', BGMOD_KEY_RUNTIME_PROFILE, ''));
    finally
      Ini.Free;
    end;
    AssertEquals('Opt-out restores per-game wrapper path',
      goverlayform.GetGameConfigDir('ShortCmdHeroic') + 'bgmod ', goverlayform.GetLaunchCommand);

    goverlayform.FRuntimeProfileItem.Checked := True;
    goverlayform.RuntimeProfileMenuItemClick(goverlayform.FRuntimeProfileItem);
  finally
    Panel.Free;
    goverlayform.FRuntimeProfile := True;
    goverlayform.FRuntimeProfileItem.Checked := True;
    goverlayform.gamesLabelClick(nil);
  end;
end;

procedure TGoverlayGuiTests.TestGameCardClickNonPollutionAndAutoPromotion;
var
  Panel: TPanel;
  GameDir, GameCfgDir, GlobalConf, GlobalMangoFile, BackupGlobalMango: string;
  Ini: TIniFile;
  SL: TStringList;
begin
  goverlayform.gamesLabelClick(nil);
  GameDir := IsolatedHome + '/promo_games/AutoPromoGame';
  ForceDirectories(GameDir);
  GameCfgDir := goverlayform.GetGameConfigDir('AutoPromoGame');
  if DirectoryExists(GameCfgDir) then
    DeleteDirectory(GameCfgDir, False);

  // Seed global bgmod.conf with TARGET_EXE/GAME_DIR to verify clone strips them
  GlobalConf := goverlayform.GetGameConfigDir('') + 'bgmod.conf';
  ForceDirectories(ExtractFilePath(GlobalConf));
  Ini := TIniFile.Create(GlobalConf);
  try
    Ini.WriteString('Config', 'TARGET_EXE', 'GlobalDummy.exe');
    Ini.WriteString('Config', 'GAME_DIR', '/global/dummy/dir/');
    Ini.WriteString('Config', 'GOVERLAY_MANGOHUD', '1');
  finally
    Ini.Free;
  end;

  GlobalMangoFile := goverlayform.GetGameConfigDir('') + 'MangoHud.conf';
  BackupGlobalMango := '';
  if FileExists(GlobalMangoFile) then
  begin
    SL := TStringList.Create;
    try
      SL.LoadFromFile(GlobalMangoFile);
      BackupGlobalMango := SL.Text;
    finally
      SL.Free;
    end;
  end;

  SL := TStringList.Create;
  try
    SL.Add('legacy_layout=0');
    SL.Add('ram');
    SL.Add('gpu_temp');
    SL.Add('hud_compact');
    SL.SaveToFile(GlobalMangoFile);
  finally
    SL.Free;
  end;

  Panel := TPanel.Create(nil);
  try
    Panel.Hint := '(778899) AutoPromoGame' + LineEnding + GameDir;
    goverlayform.FCardPanels.Add(Panel);

    // 1. Clicking unconfigured card must NOT create gameconfig/<Game>/ or bgmod.conf,
    //    must load Global settings into the UI, and must point Preview at Global.
    goverlayform.GameCardClick(Panel);
    goverlayform.mangohudLabelClick(nil);
    AssertFalse('Card click does not create gameconfig/<Game> directory', DirectoryExists(GameCfgDir));
    AssertFalse('Card click does not create bgmod.conf', FileExists(GameCfgDir + 'bgmod.conf'));
    AssertFalse('Card click does not enable custom profile', IsGameProfileEnabled(GameCfgDir));
    AssertTrue('Status pill visible', goverlayform.FGameProfilePill.Visible);
    AssertTrue('Status pill shows psGlobal in Global mode', goverlayform.FGameProfilePill.State = psGlobal);
    AssertFalse('IsCustomActive false in Global mode', goverlayform.FGameProfilePill.IsCustomActive);
    AssertEquals('MANGOHUDCFGFILE points to Global while unconfigured', GlobalMangoFile, MANGOHUDCFGFILE);
    AssertTrue('Preview launch env points to Global MangoHud.conf while unconfigured',
      Pos('MANGOHUD_CONFIGFILE="' + GlobalMangoFile + '"', goverlayform.GetMangoHudLaunchEnv) > 0);
    AssertTrue('UI loaded Global ram option for unconfigured game', goverlayform.ramusageCheckBox.Checked);
    AssertTrue('UI loaded Global gpu_temp option for unconfigured game', goverlayform.gputempCheckBox.Checked);

    // 2. Explicit edit/save promotes automatically without overwriting Global
    goverlayform.ramusageCheckBox.Checked := False;
    goverlayform.saveBitBtnClick(nil);
    AssertTrue('Explicit save promotes game to custom profile', IsGameProfileEnabled(GameCfgDir));
    AssertTrue('Promoted profile has bgmod.conf', FileExists(GameCfgDir + 'bgmod.conf'));
    AssertTrue('Status pill shows psCustom after promotion', goverlayform.FGameProfilePill.State = psCustom);
    AssertTrue('IsCustomActive true in Custom Profile mode', goverlayform.FGameProfilePill.IsCustomActive);
    AssertEquals('MANGOHUDCFGFILE points to promoted game after edit', GameCfgDir + 'MangoHud.conf', MANGOHUDCFGFILE);
    AssertTrue('Preview launch env points to custom MangoHud.conf after promotion',
      Pos('MANGOHUD_CONFIGFILE="' + GameCfgDir + 'MangoHud.conf"', goverlayform.GetMangoHudLaunchEnv) > 0);

    SL := TStringList.Create;
    try
      SL.LoadFromFile(GameCfgDir + 'MangoHud.conf');
      AssertEquals('Custom MangoHud.conf reflects edited ram=False', -1, SL.IndexOf('ram'));
      SL.LoadFromFile(GlobalMangoFile);
      AssertTrue('Global MangoHud.conf was NOT overwritten by custom edit', SL.IndexOf('ram') >= 0);
    finally
      SL.Free;
    end;

    Ini := TIniFile.Create(GameCfgDir + 'bgmod.conf');
    try
      AssertEquals('Clone strips global TARGET_EXE', '', Ini.ReadString('Config', 'TARGET_EXE', ''));
      AssertEquals('Clone strips global GAME_DIR', '', Ini.ReadString('Config', 'GAME_DIR', ''));
    finally
      Ini.Free;
    end;

    // 3. Clicking Global on the pill pauses profile (ENABLED=0), keeps custom files,
    //    and reverts UI + PasCube Preview back to Global settings.
    goverlayform.FGameProfilePill.PerformGlobalClick;
    AssertFalse('Use Global sets ENABLED=0', IsGameProfileEnabled(GameCfgDir));
    AssertTrue('Use Global preserves bgmod.conf', FileExists(GameCfgDir + 'bgmod.conf'));
    AssertTrue('Use Global preserves custom MangoHud.conf', FileExists(GameCfgDir + 'MangoHud.conf'));
    AssertTrue('Status pill switches to psPausedCustom', goverlayform.FGameProfilePill.State = psPausedCustom);
    AssertEquals('MANGOHUDCFGFILE reverts to Global on Use Global', GlobalMangoFile, MANGOHUDCFGFILE);
    AssertTrue('Preview launch env reverts to Global MangoHud.conf on Use Global',
      Pos('MANGOHUD_CONFIGFILE="' + GlobalMangoFile + '"', goverlayform.GetMangoHudLaunchEnv) > 0);
    AssertTrue('UI reloads Global ram=True after Use Global', goverlayform.ramusageCheckBox.Checked);
  finally
    goverlayform.FCardPanels.Remove(Panel);
    Panel.Free;
    if DirectoryExists(GameCfgDir) then
      DeleteDirectory(GameCfgDir, False);
    if BackupGlobalMango <> '' then
    begin
      SL := TStringList.Create;
      try
        SL.Text := BackupGlobalMango;
        SL.SaveToFile(GlobalMangoFile);
      finally
        SL.Free;
      end;
    end;
    goverlayform.FActiveGameName := '';
    goverlayform.FActiveGamePath := '';
    goverlayform.FNavActive := 0;
    goverlayform.gamesLabelClick(nil);
  end;
end;

procedure TGoverlayGuiTests.TestGameProfilePillBidirectionalThemeAndVisibility;
var
  Panel, FreshPanel: TPanel;
  GameDir, FreshDir, GameCfgDir, FreshCfgDir: string;
  GlobalConf, GlobalMangoFile, BackupGlobalMango: string;
  Ini: TIniFile;
  SL: TStringList;
  OrigTheme: TThemeMode;
begin
  goverlayform.gamesLabelClick(nil);
  GameDir := IsolatedHome + '/pill_games/PausedResumeGame';
  FreshDir := IsolatedHome + '/pill_games/FreshCustomGame';
  ForceDirectories(GameDir);
  ForceDirectories(FreshDir);
  GameCfgDir := IncludeTrailingPathDelimiter(goverlayform.GetGameConfigDir('PausedResumeGame'));
  FreshCfgDir := IncludeTrailingPathDelimiter(goverlayform.GetGameConfigDir('FreshCustomGame'));
  if DirectoryExists(GameCfgDir) then DeleteDirectory(GameCfgDir, False);
  if DirectoryExists(FreshCfgDir) then DeleteDirectory(FreshCfgDir, False);

  GlobalConf := goverlayform.GetGameConfigDir('') + 'bgmod.conf';
  ForceDirectories(ExtractFilePath(GlobalConf));
  Ini := TIniFile.Create(GlobalConf);
  try
    Ini.WriteString('Config', 'TARGET_EXE', '/tmp/global_target.exe');
    Ini.WriteString('Config', 'GAME_DIR', '/tmp/global_dir');
  finally
    Ini.Free;
  end;

  GlobalMangoFile := goverlayform.GetGameConfigDir('') + 'MangoHud.conf';
  if FileExists(GlobalMangoFile) then
  begin
    SL := TStringList.Create;
    try
      SL.LoadFromFile(GlobalMangoFile);
      BackupGlobalMango := SL.Text;
    finally
      SL.Free;
    end;
  end
  else
    BackupGlobalMango := '';

  SL := TStringList.Create;
  try
    SL.Add('ram');
    SL.Add('gpu_temp');
    SL.SaveToFile(GlobalMangoFile);
  finally
    SL.Free;
  end;

  OrigTheme := CurrentTheme;
  Panel := TPanel.Create(nil);
  FreshPanel := TPanel.Create(nil);
  try
    Panel.Hint := '(889900) PausedResumeGame' + LineEnding + GameDir;
    FreshPanel.Hint := '(889901) FreshCustomGame' + LineEnding + FreshDir;
    goverlayform.FCardPanels.Add(Panel);
    goverlayform.FCardPanels.Add(FreshPanel);

    // (a) Promote, customize ram=False, pause to Global, then resume via PerformCustomClick
    goverlayform.GameCardClick(Panel);
    goverlayform.mangohudLabelClick(nil);
    goverlayform.ramusageCheckBox.Checked := False;
    goverlayform.saveBitBtnClick(nil);
    AssertTrue('Initial promotion sets psCustom', goverlayform.FGameProfilePill.State = psCustom);

    goverlayform.FGameProfilePill.PerformGlobalClick;
    AssertTrue('Pausing sets psPausedCustom', goverlayform.FGameProfilePill.State = psPausedCustom);
    AssertTrue('Global ram=True loaded while paused', goverlayform.ramusageCheckBox.Checked);

    goverlayform.FGameProfilePill.PerformCustomClick;
    AssertTrue('Resuming sets ENABLED=1', IsGameProfileEnabled(GameCfgDir));
    AssertTrue('Pill returns to psCustom on resume', goverlayform.FGameProfilePill.State = psCustom);
    AssertEquals('MANGOHUDCFGFILE points to resumed custom MangoHud.conf', GameCfgDir + 'MangoHud.conf', MANGOHUDCFGFILE);
    AssertTrue('Preview launch env points to resumed custom MangoHud.conf (env=' +
      goverlayform.GetMangoHudLaunchEnv + ' nav0=' +
      BoolToStr(goverlayform.FNavToolEnabled[0], True) + ' engine=' +
      IntToStr(Ord(goverlayform.FMangoHudEngine)) + ' custom=' +
      BoolToStr(goverlayform.IsActiveGameUsingCustomProfile, True) + ')',
      Pos('MANGOHUD_CONFIGFILE="' + GameCfgDir + 'MangoHud.conf"', goverlayform.GetMangoHudLaunchEnv) > 0);
    AssertFalse('Resumed custom profile preserves ram=False without overwriting from Global',
      goverlayform.ramusageCheckBox.Checked);

    // (b) Clicking Custom on an unconfigured game (psGlobal) clones Global and activates psCustom
    goverlayform.gamesLabelClick(nil);
    goverlayform.GameCardClick(FreshPanel);
    goverlayform.mangohudLabelClick(nil);
    AssertTrue('Fresh game starts at psGlobal', goverlayform.FGameProfilePill.State = psGlobal);
    goverlayform.FGameProfilePill.PerformCustomClick;
    AssertTrue('PerformCustomClick on psGlobal enables custom profile', IsGameProfileEnabled(FreshCfgDir));
    AssertTrue('Fresh game pill transitions to psCustom', goverlayform.FGameProfilePill.State = psCustom);
    Ini := TIniFile.Create(FreshCfgDir + 'bgmod.conf');
    try
      AssertEquals('Clone strips global TARGET_EXE on PerformCustomClick', '', Ini.ReadString('Config', 'TARGET_EXE', ''));
      AssertEquals('Clone strips global GAME_DIR on PerformCustomClick', '', Ini.ReadString('Config', 'GAME_DIR', ''));
    finally
      Ini.Free;
    end;

    // (c) Visibility: hidden on gamesTabSheet and FHomeTabSheet, visible on MangoHud tab
    AssertTrue('Pill visible on MangoHud tab', goverlayform.FGameProfilePill.Visible);
    goverlayform.goverlayPageControl.ActivePage := goverlayform.FHomeTabSheet;
    goverlayform.UpdateGameProfileStatusUI;
    AssertFalse('Pill hidden on FHomeTabSheet', goverlayform.FGameProfilePill.Visible);
    goverlayform.goverlayPageControl.ActivePage := goverlayform.gamesTabSheet;
    goverlayform.UpdateGameProfileStatusUI;
    AssertFalse('Pill hidden on gamesTabSheet', goverlayform.FGameProfilePill.Visible);
    goverlayform.goverlayPageControl.ActivePage := goverlayform.presetTabSheet;
    goverlayform.UpdateGameProfileStatusUI;
    AssertTrue('Pill visible again on MangoHud tab', goverlayform.FGameProfilePill.Visible);

    // (d) Live theme switch keeps Tag=9999 and preserves pill visibility/state
    goverlayform.themeMenuItemClick(nil);
    AssertEquals('Pill container keeps Tag=9999 after theme switch', 9999, goverlayform.FGameProfilePill.ContainerPanel.Tag);
    AssertTrue('Pill remains visible after theme switch', goverlayform.FGameProfilePill.Visible);
    AssertTrue('Pill keeps psCustom state after theme switch', goverlayform.FGameProfilePill.State = psCustom);
  finally
    if CurrentTheme <> OrigTheme then
      goverlayform.themeMenuItemClick(nil);
    goverlayform.FCardPanels.Remove(Panel);
    goverlayform.FCardPanels.Remove(FreshPanel);
    Panel.Free;
    FreshPanel.Free;
    if DirectoryExists(GameCfgDir) then DeleteDirectory(GameCfgDir, False);
    if DirectoryExists(FreshCfgDir) then DeleteDirectory(FreshCfgDir, False);
    goverlayform.FActiveGameName := '';
    goverlayform.FActiveGamePath := '';
    goverlayform.FNavActive := 0;
    goverlayform.gamesLabelClick(nil);
    if BackupGlobalMango <> '' then
    begin
      SL := TStringList.Create;
      try
        SL.Text := BackupGlobalMango;
        SL.SaveToFile(GlobalMangoFile);
      finally
        SL.Free;
      end;
    end;
    goverlayform.gamesLabelClick(nil);
  end;
end;

procedure TGoverlayGuiTests.TestFinishDialogShortBgmodQuoting;
var
  Dlg: TFinishDialogForm;
begin
  Dlg := TFinishDialogForm.Create(nil, '"/home/my user/.local/share/goverlay/bgmod/bgmod" %command%', 'SpaceTest', False);
  try
    AssertEquals('BuildHeroicCommand strips quotes and %command%',
      '/home/my user/.local/share/goverlay/bgmod/bgmod', Dlg.BuildHeroicCommand);
    AssertEquals('BuildLutrisCommand quotes full bgmod/bgmod path with spaces',
      '"/home/my user/.local/share/goverlay/bgmod/bgmod"', Dlg.BuildLutrisCommand);
    AssertEquals('BuildBottlesCommand keeps full quoted path + %command%',
      '"/home/my user/.local/share/goverlay/bgmod/bgmod" %command%', Dlg.BuildBottlesCommand);
  finally
    Dlg.Free;
  end;
end;

procedure TGoverlayGuiTests.TestLaunchSplashPropagatesToAllGameConfigs;
var
  GameDirA, GameDirB, OldActiveGame: string;
  OldChecked: Boolean;
  Ini: TIniFile;
begin
  AssertNotNull('Launch splash menu item is assigned', goverlayform.FLaunchSplashItem);
  OldActiveGame := goverlayform.FActiveGameName;
  OldChecked := goverlayform.FLaunchSplashItem.Checked;

  GameDirA := goverlayform.GetGameConfigDir('SplashPropGameA');
  GameDirB := goverlayform.GetGameConfigDir('SplashPropGameB');
  try
    ForceDirectories(GameDirA);
    ForceDirectories(GameDirB);

    Ini := TIniFile.Create(GameDirA + 'bgmod.conf');
    try
      Ini.WriteString('Config', 'GOVERLAY_MANGOHUD', '1');
    finally
      Ini.Free;
    end;

    Ini := TIniFile.Create(GameDirB + 'bgmod.conf');
    try
      Ini.WriteString('Config', 'SHOW_LAUNCH_SPLASH', '1');
    finally
      Ini.Free;
    end;

    // Ensure global profile is active so propagation must reach non-active game dirs
    goverlayform.FActiveGameName := '';
    goverlayform.FLaunchSplashItem.Checked := False;
    goverlayform.LaunchSplashMenuItemClick(goverlayform.FLaunchSplashItem);

    Ini := TIniFile.Create(GameDirA + 'bgmod.conf');
    try
      AssertEquals('GameA SHOW_LAUNCH_SPLASH updated to 0', '0', Ini.ReadString('Config', 'SHOW_LAUNCH_SPLASH', ''));
    finally
      Ini.Free;
    end;

    Ini := TIniFile.Create(GameDirB + 'bgmod.conf');
    try
      AssertEquals('GameB SHOW_LAUNCH_SPLASH updated to 0', '0', Ini.ReadString('Config', 'SHOW_LAUNCH_SPLASH', ''));
    finally
      Ini.Free;
    end;

    // Toggle back to True
    goverlayform.FLaunchSplashItem.Checked := True;
    goverlayform.LaunchSplashMenuItemClick(goverlayform.FLaunchSplashItem);

    Ini := TIniFile.Create(GameDirA + 'bgmod.conf');
    try
      AssertEquals('GameA SHOW_LAUNCH_SPLASH restored to 1', '1', Ini.ReadString('Config', 'SHOW_LAUNCH_SPLASH', ''));
    finally
      Ini.Free;
    end;

    Ini := TIniFile.Create(GameDirB + 'bgmod.conf');
    try
      AssertEquals('GameB SHOW_LAUNCH_SPLASH restored to 1', '1', Ini.ReadString('Config', 'SHOW_LAUNCH_SPLASH', ''));
    finally
      Ini.Free;
    end;
  finally
    if DirectoryExists(GameDirA) then
      DeleteDirectory(GameDirA, False);
    if DirectoryExists(GameDirB) then
      DeleteDirectory(GameDirB, False);
    goverlayform.FActiveGameName := OldActiveGame;
    goverlayform.FLaunchSplashItem.Checked := OldChecked;
    goverlayform.LaunchSplashMenuItemClick(goverlayform.FLaunchSplashItem);
  end;
end;

procedure TGoverlayGuiTests.TestBootSplashFullBrandingLogo;
begin
  goverlayform.ShowBootSplash('Testing startup logo...');
  try
    AssertNotNull('SplashForm should be created', goverlayform.SplashForm);
    AssertNotNull('SplashBrandingImage should be created', goverlayform.SplashBrandingImage);
    AssertNotNull('SplashBrandingImage Graphic should be assigned', goverlayform.SplashBrandingImage.Picture.Graphic);
    AssertTrue('SplashBrandingImage width should be full logo width (>= 200px)', goverlayform.SplashBrandingImage.Picture.Width >= 200);
  finally
    goverlayform.HideBootSplash;
  end;
end;

procedure TGoverlayGuiTests.TestPaletteBadgeCountsDocumentChips;
var
  Baseline, i: Integer;

  procedure PumpPalette;
  var
    j: Integer;
  begin
    // Badge refresh is queued async from the mutation commit.
    for j := 1 to 40 do
    begin
      Application.ProcessMessages;
      Sleep(25);
    end;
  end;

begin
  goverlayform.FMangoHudNextUi.SelectPreset(mnpDefault);
  goverlayform.FMangoHudNextUi.FlushPendingAutosave;
  PumpPalette;

  Baseline := goverlayform.FMangoHudNextUi.PaletteChipCount('gpu_temp');

  goverlayform.FMangoHudNextUi.InsertPaletteChip('gpu_temp');
  goverlayform.FMangoHudNextUi.InsertPaletteChip('gpu_temp');
  PumpPalette;
  AssertEquals('badge counts both inserts',
    Baseline + 2, goverlayform.FMangoHudNextUi.PaletteChipCount('gpu_temp'));

  // Delete removes the selected (just inserted) chip; Ctrl+Z restores it.
  AssertTrue('Delete handled by canvas',
    goverlayform.FMangoHudNextUi.CanvasCtrl.HandleKeyDown(46, []));
  PumpPalette;
  AssertEquals('badge drops after delete',
    Baseline + 1, goverlayform.FMangoHudNextUi.PaletteChipCount('gpu_temp'));

  AssertTrue('Ctrl+Z handled by canvas',
    goverlayform.FMangoHudNextUi.CanvasCtrl.HandleKeyDown(Ord('Z'), [ssCtrl]));
  PumpPalette;
  AssertEquals('badge restored after undo',
    Baseline + 2, goverlayform.FMangoHudNextUi.PaletteChipCount('gpu_temp'));

  // Leave no stray chips behind for later tests.
  for i := 1 to 2 do
    goverlayform.FMangoHudNextUi.CanvasCtrl.HandleKeyDown(46, []);
  goverlayform.FMangoHudNextUi.FlushPendingAutosave;
  PumpPalette;
end;

procedure TGoverlayGuiTests.TestDiscoveredMetricPopupAndSeenLifecycle;
var
  St: TMhDiscoveryState;
  M: TMhDiscoveredMetric;
  Ui: TMangoHudNextUiHelper;
  Baseline: Integer;
  OverridePath: string;
  Popup: TForm;
  LB: TListBox;

  procedure PumpPalette;
  var
    j: Integer;
  begin
    for j := 1 to 40 do
    begin
      Application.ProcessMessages;
      Sleep(25);
    end;
  end;

begin
  Ui := goverlayform.FMangoHudNextUi;
  Ui.SelectPreset(mnpDefault);
  Ui.FlushPendingAutosave;
  PumpPalette;

  // Inject a fake discovered metric as pending-new.
  St := Ui.DiscoveryState;
  M.Id := 'disc:bare:media_synthetic';
  M.BareKey := 'MEDIA_SYNTHETIC';
  M.Section := mdsBare;
  M.SectionName := 'BARE';
  M.Category := 'System & Extras';
  M.Title := 'Media Synthetic';
  M.MetricKey := 'MEDIA_SYNTHETIC';
  M.Color := 'ffffff';
  M.Role := 'text';
  SetLength(St.Items, 1);
  St.Items[0] := M;
  St.PendingIds.Add(M.Id);
  Inc(St.PendingGen);
  St.Loaded := True;
  ApplyDiscoveredItemsToCatalog(St.Items, St.PendingIds);
  SaveDiscoveryState(St);
  Ui.LoadConfig;
  PumpPalette;

  // Pending discoveries are born in their inferred category (flagged);
  // Uncategorized only appears when inference yields no category.
  AssertEquals('no Uncategorized header for categorized pending item',
    0, Ui.PaletteCategoryHeaderCount('Uncategorized'));
  AssertEquals('single GPU header with discovered tail present',
    1, Ui.PaletteCategoryHeaderCount('GPU'));
  AssertEquals('single System & Extras header with discovered item',
    1, Ui.PaletteCategoryHeaderCount('System & Extras'));
  AssertEquals('discovered chip searchable by id in catalog count baseline',
    0, Ui.PaletteChipCount(M.Id));
  AssertTrue('pending discovered chip keeps family dot (slate for bare media)',
    Ui.PaletteDotColorForCatalogId(M.Id) = RGBToColor($94, $A3, $B8));

  // The popup lists every pending item; closing it must not clear pending.
  Popup := Ui.CreateDiscoveryPopup;
  try
    LB := Popup.FindComponent('DiscoveryList') as TListBox;
    AssertTrue('popup list exists', Assigned(LB));
    AssertEquals('popup lists the pending item', 1, LB.Items.Count);
    AssertTrue('popup lists its title', Pos('Media Synthetic', LB.Items[0]) > 0);
  finally
    Popup.Free;
  end;
  AssertTrue('pending survives popup close', St.IsPending(M.Id));

  Baseline := Ui.PaletteChipCount(M.Id);
  Ui.InsertPaletteChip(M.Id);
  PumpPalette;
  AssertEquals('inserted discovered chip counted', Baseline + 1, Ui.PaletteChipCount(M.Id));
  AssertFalse('insertion clears pending', St.IsPending(M.Id));
  AssertTrue('insertion marks seen', St.IsSeen(M.Id));
  AssertEquals('still no Uncategorized group after insertion',
    0, Ui.PaletteCategoryHeaderCount('Uncategorized'));

  // Cleanup: remove the inserted chip and the injected discovery state.
  Ui.CanvasCtrl.HandleKeyDown(46, []);
  Ui.FlushPendingAutosave;
  PumpPalette;

  // File-load path: a persisted pending state must land in its inferred
  // category (single headers everywhere) after a plain LoadConfig.
  OverridePath := IncludeTrailingPathDelimiter(GetTempDir) + 'goverlay-disc-gui-state.json';
  SetLength(St.Items, 1);
  St.Items[0] := M;
  if not St.IsPending(M.Id) then St.PendingIds.Add(M.Id);
  Inc(St.PendingGen);
  AssertTrue('prepared state saves to override path',
    SaveDiscoveryStateToFile(St, OverridePath));
  DiscoveryStatePathOverride := OverridePath;
  try
    Ui.LoadConfig;
    PumpPalette;
    AssertEquals('no Uncategorized header after LoadConfig from file',
      0, Ui.PaletteCategoryHeaderCount('Uncategorized'));
    AssertEquals('single System & Extras header after LoadConfig',
      1, Ui.PaletteCategoryHeaderCount('System & Extras'));
    AssertEquals('single GPU header after LoadConfig',
      1, Ui.PaletteCategoryHeaderCount('GPU'));
  finally
    DiscoveryStatePathOverride := '';
    DeleteFile(OverridePath);
  end;

  SetLength(St.Items, 0);
  St.PendingIds.Clear;
  ClearDiscoveredChipCatalogItems;
  SaveDiscoveryState(St);
  PumpPalette;
end;

procedure TGoverlayGuiTests.TestPaletteCanonicalGroupOrderAndDots;
var
  Ui: TMangoHudNextUiHelper;
  Cats: TStringList;

  procedure PumpPalette;
  var
    j: Integer;
  begin
    for j := 1 to 40 do
    begin
      Application.ProcessMessages;
      Sleep(25);
    end;
  end;

begin
  Ui := goverlayform.FMangoHudNextUi;
  Ui.SelectPreset(mnpDefault);
  Ui.FlushPendingAutosave;
  PumpPalette;

  // No pending discoveries in this test: canonical builtin order.
  Cats := Ui.PaletteCategoryOrder;
  try
    AssertEquals('six builtin groups', 6, Cats.Count);
    AssertEquals('group 0', 'Performance', Cats[0]);
    AssertEquals('group 1', 'GPU', Cats[1]);
    AssertEquals('group 2', 'CPU & RAM', Cats[2]);
    AssertEquals('group 3', 'Engine & Display', Cats[3]);
    AssertEquals('group 4', 'System & Extras', Cats[4]);
    AssertEquals('group 5', 'Widgets & Layout', Cats[5]);
  finally
    Cats.Free;
  end;
  AssertEquals('single Engine & Display header',
    1, Ui.PaletteCategoryHeaderCount('Engine & Display'));

  AssertTrue('fps dot is performance red',
    Ui.PaletteDotColorForCatalogId('fps') = RGBToColor($EB, $5B, $5B));
  AssertTrue('engine dot is amber',
    Ui.PaletteDotColorForCatalogId('engine_name') = RGBToColor($D9, $77, $06));
  AssertTrue('gpu load dot is green',
    Ui.PaletteDotColorForCatalogId('gpu_load') = RGBToColor($2E, $97, $62));
  AssertTrue('vram used dot is memory purple',
    Ui.PaletteDotColorForCatalogId('vram_used') = RGBToColor($AD, $64, $C1));
  AssertTrue('cpu load dot is blue',
    Ui.PaletteDotColorForCatalogId('cpu_load') = RGBToColor($2E, $97, $CB));
  AssertTrue('cpu model dot is blue in CPU & RAM',
    Ui.PaletteDotColorForCatalogId('cpu_name') = RGBToColor($2E, $97, $CB));
  AssertTrue('ram used dot is pink',
    Ui.PaletteDotColorForCatalogId('ram_used') = RGBToColor($C2, $66, $93));
  AssertTrue('os dot is slate',
    Ui.PaletteDotColorForCatalogId('os_name') = RGBToColor($94, $A3, $B8));
  AssertTrue('graph dot is data-widget cyan',
    Ui.PaletteDotColorForCatalogId('graph') = RGBToColor($22, $D3, $EE));
end;

procedure TGoverlayGuiTests.TestDesignerStatusFooterState;
var
  Ui: TMangoHudNextUiHelper;
  CountsBefore, CountsAfter, LiveBefore: string;
  ChipsBefore, ChipsAfter, ModeBefore: Integer;
  K: Word;

  procedure PumpUi;
  var
    j: Integer;
  begin
    for j := 1 to 40 do
    begin
      Application.ProcessMessages;
      Sleep(25);
    end;
  end;

  function ChipsOf(const S: string): Integer;
  var
    Parts: TStringList;
    i: Integer;
  begin
    Result := -1;
    Parts := TStringList.Create;
    try
      Parts.Delimiter := ' ';
      Parts.StrictDelimiter := False;
      Parts.DelimitedText := S;
      for i := 1 to Parts.Count - 1 do
        if Parts[i] = 'chips' then
          Exit(StrToIntDef(Trim(Parts[i - 1]), -1));
    finally
      Parts.Free;
    end;
  end;

begin
  Ui := goverlayform.FMangoHudNextUi;
  Ui.SelectPreset(mnpDefault);
  Ui.FlushPendingAutosave;
  PumpUi;

  CountsBefore := Ui.StatusCountsText;
  ChipsBefore := ChipsOf(CountsBefore);
  AssertTrue('counts show chips total', ChipsBefore >= 0);

  Ui.InsertPaletteChip('fps');
  PumpUi;
  CountsAfter := Ui.StatusCountsText;
  ChipsAfter := ChipsOf(CountsAfter);
  AssertEquals('counts increase by inserted chip', ChipsBefore + 1, ChipsAfter);

  // Delete the inserted chip (it is the current selection).
  Ui.CanvasCtrl.HandleKeyDown(46, []);
  Ui.FlushPendingAutosave;
  PumpUi;
  AssertEquals('counts drop after delete', ChipsBefore, ChipsOf(Ui.StatusCountsText));

  LiveBefore := Ui.StatusLiveText;
  AssertTrue('footer live label shows saved state after autosave',
    Pos('salvo', LiveBefore) > 0);

  // Breadcrumb visibility follows selection depth.
  Ui.CanvasCtrl.Select(0, -1, -1, -1);
  PumpUi;
  AssertEquals('window-only selection shows one segment',
    1, Ui.StatusBreadcrumbVisibleCount);
  Ui.CanvasCtrl.Select(0, 0, 0, 0);
  PumpUi;
  AssertEquals('chip selection shows four segments',
    4, Ui.StatusBreadcrumbVisibleCount);

  // Ctrl+T toggles Labels/Values through the form key hook.
  Ui.DesignerTabSheet.PageControl.ActivePage := Ui.DesignerTabSheet;
  ModeBefore := Ord(Ui.CanvasCtrl.CanvasTextMode);
  K := Ord('T');
  goverlayform.OnKeyDown(goverlayform, K, [ssCtrl]);
  PumpUi;
  AssertEquals('Ctrl+T toggles canvas text mode',
    1 - ModeBefore, Ord(Ui.CanvasCtrl.CanvasTextMode));
  K := Ord('T');
  goverlayform.OnKeyDown(goverlayform, K, [ssCtrl]);
  PumpUi;
  AssertEquals('Ctrl+T toggles back', ModeBefore, Ord(Ui.CanvasCtrl.CanvasTextMode));

  // Custom YAML warning replaces the save-state claim.
  Ui.SetCustomYamlMode(True);
  PumpUi;
  AssertTrue('custom YAML warning in footer',
    Pos('Custom YAML', Ui.StatusLiveText) > 0);
  Ui.SetCustomYamlMode(False);
  Ui.FlushPendingAutosave;
  PumpUi;
end;

procedure TGoverlayGuiTests.TestDlssEnablerTagMatchingNoFalseUpdate;
var
  VarsPath: string;
  VarsList: TStringList;
  UpdateThread: TOptiUpdateThread;
begin
  SeedOptiScalerFiles;
  NavigateOptiScalerTab;
  goverlayform.dlssenablerRadioButton.Checked := True;

  VarsPath := IsolatedHome + '/.local/share/goverlay/dlssenabler-stable/goverlay.vars';
  ForceDirectories(ExtractFilePath(VarsPath));
  VarsList := TStringList.Create;
  try
    VarsList.Add('dlssenablerversion=4.8.10.11');
    VarsList.Add('optiScalerVersion=v0.10.0-pre1_7233fc0c');
    VarsList.Add('dlssenablertag=v0.10.0-pre1_7233fc0c');
    VarsList.SaveToFile(VarsPath);
  finally
    VarsList.Free;
  end;

  UpdateThread := TOptiUpdateThread.Create(goverlayform.FOptiscalerUpdate, True, False);
  try
    UpdateThread.FLatestOptiTag := 'v0.10.0-pre1_7233fc0c';
    UpdateThread.SyncUpdateUI;
  finally
    UpdateThread.Free;
  end;

  AssertFalse('OptiLabel2 hidden when DLSS Enabler tag matches latest remote tag', goverlayform.FOptiscalerUpdate.OptiLabel2.Visible);
end;

procedure TGoverlayGuiTests.TestDlssEnablerUpdateStatusDisplay;
var
  VarsPath: string;
  VarsList: TStringList;
  UpdateThread: TOptiUpdateThread;
begin
  SeedOptiScalerFiles;
  NavigateOptiScalerTab;
  goverlayform.dlssenablerRadioButton.Checked := True;

  VarsPath := IsolatedHome + '/.local/share/goverlay/dlssenabler-stable/goverlay.vars';
  ForceDirectories(ExtractFilePath(VarsPath));
  VarsList := TStringList.Create;
  try
    VarsList.Add('dlssenablerversion=4.8.12');
    VarsList.Add('optiScalerVersion=stable-0.9.4');
    VarsList.Add('dlssenablertag=OptiScaler_v0.10.0-pre1_7233fc0c_4.8.12');
    VarsList.SaveToFile(VarsPath);
  finally
    VarsList.Free;
  end;

  goverlayform.FOptiscalerUpdate.LoadVersionsFromFile;
  goverlayform.RefreshOsStatusDots;

  UpdateThread := TOptiUpdateThread.Create(goverlayform.FOptiscalerUpdate, True, False);
  try
    UpdateThread.FLatestOptiTag := 'OptiScaler_v0.10.0-pre1_7233fc0c_4.8.13.19';
    UpdateThread.SyncUpdateUI;
  finally
    UpdateThread.Free;
  end;

  AssertTrue('OptiLabel2 is visible when update available', goverlayform.FOptiscalerUpdate.OptiLabel2.Visible);
  AssertEquals('OptiScaler status row remains stable version', 'stable-0.9.4', goverlayform.FOsStatVerLbls[0].Caption);
  AssertEquals('DLSS Enabler status row shows update arrow', '4.8.12 → v0.10.0-pre1_7233fc0c', goverlayform.FOsStatVerLbls[2].Caption);
  AssertEquals('DLSS Enabler status row font color is CLR_UPDATE', $0044AAFF, goverlayform.FOsStatVerLbls[2].Font.Color);
end;

procedure TGoverlayGuiTests.TestDlssEnablerChannelUpdateSuppressesDowngrades;
var
  VarsPath: string;
  VarsList: TStringList;
  UpdateThread: TOptiUpdateThread;
begin
  SeedOptiScalerFiles;
  NavigateOptiScalerTab;
  goverlayform.dlssenablerRadioButton.Checked := True;
  goverlayform.optversionComboBox.ItemIndex := 1; // Bleeding-edge

  // 1. Seed installed bleeding-edge version 4.9.0.6
  VarsPath := IsolatedHome + '/.local/share/goverlay/dlssenabler-edge/goverlay.vars';
  ForceDirectories(ExtractFilePath(VarsPath));
  VarsList := TStringList.Create;
  try
    VarsList.Add('dlssenablerversion=4.9.0.6');
    VarsList.Add('dlssenablertag=4.9.0.6');
    VarsList.Add('upscalertype=1');
    VarsList.SaveToFile(VarsPath);
  finally
    VarsList.Free;
  end;

  goverlayform.FOptiscalerUpdate.LoadVersionsFromFile;
  goverlayform.RefreshOsStatusDots;

  // 2. Remote check returns older version 4.8.13.6 (e.g. cross-channel stable / older tag)
  UpdateThread := TOptiUpdateThread.Create(goverlayform.FOptiscalerUpdate, False, False);
  try
    UpdateThread.FLatestOptiTag := '4.8.13.6';
    UpdateThread.SyncUpdateUI;
  finally
    UpdateThread.Free;
  end;

  goverlayform.RefreshOsStatusDots;
  AssertFalse('OptiLabel2 is NOT visible on downgrade (4.8.13.6 < 4.9.0.6)', goverlayform.FOptiscalerUpdate.OptiLabel2.Visible);
  AssertEquals('DLSS Enabler status row shows installed 4.9.0.6 without update arrow', '4.9.0.6', goverlayform.FOsStatVerLbls[2].Caption);
  AssertEquals('DLSS Enabler status row color is CYAN', $00F0BE30, goverlayform.FOsStatVerLbls[2].Font.Color);

  // 3. Remote check returns strictly newer version 4.9.0.7
  UpdateThread := TOptiUpdateThread.Create(goverlayform.FOptiscalerUpdate, False, False);
  try
    UpdateThread.FLatestOptiTag := '4.9.0.7';
    UpdateThread.SyncUpdateUI;
  finally
    UpdateThread.Free;
  end;

  goverlayform.RefreshOsStatusDots;
  AssertTrue('OptiLabel2 is visible when newer version 4.9.0.7 is available', goverlayform.FOptiscalerUpdate.OptiLabel2.Visible);
  AssertEquals('DLSS Enabler status row shows update arrow for 4.9.0.7', '4.9.0.6 → 4.9.0.7', goverlayform.FOsStatVerLbls[2].Caption);
  AssertEquals('DLSS Enabler status row color is CLR_UPDATE', $0044AAFF, goverlayform.FOsStatVerLbls[2].Font.Color);
end;

procedure TGoverlayGuiTests.TestDlssEnablerSyncSupportingFiles;
var
  OptiStableDir, DlssStableDir, DlssEdgeDir: string;
  F: TextFile;
  VerContent: TStringList;
begin
  OptiStableDir := IsolatedHome + '/.local/share/goverlay/optiscaler-stable/';
  DlssStableDir := IsolatedHome + '/.local/share/goverlay/dlssenabler-stable/';
  DlssEdgeDir   := IsolatedHome + '/.local/share/goverlay/dlssenabler-edge/';

  // 1. Seed OptiScaler supporting libraries, scripts, and directories
  ForceDirectories(OptiStableDir + 'D3D12_Optiscaler');
  ForceDirectories(OptiStableDir + 'plugins');

  AssignFile(F, OptiStableDir + 'amd_fidelityfx_upscaler_dx12.dll'); Rewrite(F); WriteLn(F, 'fsr_upscaler'); CloseFile(F);
  AssignFile(F, OptiStableDir + 'amd_fidelityfx_framegeneration_dx12.dll'); Rewrite(F); WriteLn(F, 'fsr_fg'); CloseFile(F);
  AssignFile(F, OptiStableDir + 'libxess.dll'); Rewrite(F); WriteLn(F, 'xess'); CloseFile(F);
  AssignFile(F, OptiStableDir + 'dlssg_to_fsr3_amd_is_better.dll'); Rewrite(F); WriteLn(F, 'nukem_bridge'); CloseFile(F);
  AssignFile(F, OptiStableDir + 'fakenvapi.dll'); Rewrite(F); WriteLn(F, 'fakenvapi'); CloseFile(F);
  AssignFile(F, OptiStableDir + 'D3D12_Optiscaler/sample.dll'); Rewrite(F); WriteLn(F, 'd3d12_sample'); CloseFile(F);
  AssignFile(F, OptiStableDir + 'plugins/OptiPatcher.asi'); Rewrite(F); WriteLn(F, 'patcher'); CloseFile(F);
  AssignFile(F, OptiStableDir + 'bgmod'); Rewrite(F); WriteLn(F, '#!' + FindTestHelperExecutable('sh')); CloseFile(F);

  // 2. Seed DLSS Enabler native files in dlssenabler-stable
  ForceDirectories(DlssStableDir);
  AssignFile(F, DlssStableDir + 'version.dll'); Rewrite(F); WriteLn(F, 'DLSS_ENABLER_VERSION_DLL'); CloseFile(F);
  AssignFile(F, DlssStableDir + 'sl.interposer.dll'); Rewrite(F); WriteLn(F, 'streamline'); CloseFile(F);
  AssignFile(F, DlssStableDir + 'goverlay.vars'); Rewrite(F);
  WriteLn(F, 'dlssenablerversion=4.9.0');
  WriteLn(F, 'upscalertype=1');
  CloseFile(F);

  // 3. Test self-healing sync on existing dlssenabler-stable
  CheckAndInstallDlssEnabler(True, False);

  // Assert supporting files and directories are synchronized
  AssertTrue('FSR upscaler copied to dlssenabler-stable', FileExists(DlssStableDir + 'amd_fidelityfx_upscaler_dx12.dll'));
  AssertTrue('FSR framegen copied to dlssenabler-stable', FileExists(DlssStableDir + 'amd_fidelityfx_framegeneration_dx12.dll'));
  AssertTrue('XeSS copied to dlssenabler-stable', FileExists(DlssStableDir + 'libxess.dll'));
  AssertTrue('Nukem bridge copied to dlssenabler-stable', FileExists(DlssStableDir + 'dlssg_to_fsr3_amd_is_better.dll'));
  AssertTrue('fakenvapi copied to dlssenabler-stable', FileExists(DlssStableDir + 'fakenvapi.dll'));
  AssertTrue('D3D12_Optiscaler directory copied to dlssenabler-stable', FileExists(DlssStableDir + 'D3D12_Optiscaler/sample.dll'));
  AssertTrue('plugins directory copied to dlssenabler-stable', FileExists(DlssStableDir + 'plugins/OptiPatcher.asi'));
  AssertTrue('bgmod copied to dlssenabler-stable', FileExists(DlssStableDir + 'bgmod'));

  // Assert DLSS Enabler native files are strictly preserved
  VerContent := TStringList.Create;
  try
    VerContent.LoadFromFile(DlssStableDir + 'version.dll');
    AssertEquals('version.dll preserved as DLSS Enabler binary', 'DLSS_ENABLER_VERSION_DLL', Trim(VerContent.Text));
    VerContent.LoadFromFile(DlssStableDir + 'goverlay.vars');
    AssertTrue('goverlay.vars preserved', Pos('dlssenablerversion=4.9.0', VerContent.Text) > 0);
  finally
    VerContent.Free;
  end;

  // 4. Test synchronization to dlssenabler-edge with fallback to stable optiscaler
  ForceDirectories(DlssEdgeDir);
  AssignFile(F, DlssEdgeDir + 'version.dll'); Rewrite(F); WriteLn(F, 'EDGE_VERSION_DLL'); CloseFile(F);
  SyncOptiScalerFilesToDlssEnabler(False);

  AssertTrue('FSR upscaler copied to dlssenabler-edge via fallback', FileExists(DlssEdgeDir + 'amd_fidelityfx_upscaler_dx12.dll'));
  AssertTrue('Nukem bridge copied to dlssenabler-edge via fallback', FileExists(DlssEdgeDir + 'dlssg_to_fsr3_amd_is_better.dll'));
  AssertTrue('fakenvapi copied to dlssenabler-edge via fallback', FileExists(DlssEdgeDir + 'fakenvapi.dll'));
  AssertTrue('plugins copied to dlssenabler-edge via fallback', FileExists(DlssEdgeDir + 'plugins/OptiPatcher.asi'));
end;

procedure TGoverlayGuiTests.TestDlssEnablerStreamlineBackupAndCleanup;
var
  GameDir, GameCfgDir, DlssStableDir, BackupsDir, BgmodBin, ExecCmd: string;
  F: TextFile;
  Proc: TProcess;
  FileContent: TStringList;
begin
  GameDir := IsolatedHome + '/games/StreamlineGame/';
  GameCfgDir := IsolatedHome + '/.local/share/goverlay/gameconfig/StreamlineGame/';
  DlssStableDir := IsolatedHome + '/.local/share/goverlay/dlssenabler-stable/';
  BackupsDir := IsolatedHome + '/.local/share/goverlay/backups/StreamlineGame/';

  ForceDirectories(GameDir);
  ForceDirectories(GameCfgDir);
  ForceDirectories(DlssStableDir);

  // 1. Seed native game files in GameDir
  AssignFile(F, GameDir + 'StreamlineGame.exe'); Rewrite(F); WriteLn(F, 'dummy_exe'); CloseFile(F);
  AssignFile(F, GameDir + 'sl.common.dll'); Rewrite(F); WriteLn(F, 'NATIVE_SL_COMMON_2_4'); CloseFile(F);
  AssignFile(F, GameDir + 'sl.pcl.dll'); Rewrite(F); WriteLn(F, 'NATIVE_SL_PCL_2_4'); CloseFile(F);
  AssignFile(F, GameDir + 'sl.interposer.dll'); Rewrite(F); WriteLn(F, 'NATIVE_SL_INTERPOSER_2_4'); CloseFile(F);

  // 2. Seed DLSS Enabler 2.12 files in dlssenabler-stable
  AssignFile(F, DlssStableDir + 'version.dll'); Rewrite(F); WriteLn(F, 'DLSS_ENABLER_VERSION'); CloseFile(F);
  AssignFile(F, DlssStableDir + 'sl.common.dll'); Rewrite(F); WriteLn(F, 'MOD_SL_COMMON_2_12'); CloseFile(F);
  AssignFile(F, DlssStableDir + 'sl.pcl.dll'); Rewrite(F); WriteLn(F, 'MOD_SL_PCL_2_12'); CloseFile(F);
  AssignFile(F, DlssStableDir + 'sl.interposer.dll'); Rewrite(F); WriteLn(F, 'MOD_SL_INTERPOSER_2_12'); CloseFile(F);
  AssignFile(F, DlssStableDir + 'sl.deepdvc.dll'); Rewrite(F); WriteLn(F, 'MOD_SL_DEEPDVC'); CloseFile(F);
  AssignFile(F, DlssStableDir + 'sl.directsr.dll'); Rewrite(F); WriteLn(F, 'MOD_SL_DIRECTSR'); CloseFile(F);
  AssignFile(F, DlssStableDir + 'sl.dlss.dll'); Rewrite(F); WriteLn(F, 'MOD_SL_DLSS'); CloseFile(F);
  AssignFile(F, DlssStableDir + 'sl.dlss_d.dll'); Rewrite(F); WriteLn(F, 'MOD_SL_DLSS_D'); CloseFile(F);
  AssignFile(F, DlssStableDir + 'sl.dlss_g.dll'); Rewrite(F); WriteLn(F, 'MOD_SL_DLSS_G'); CloseFile(F);
  AssignFile(F, DlssStableDir + 'sl.imgui.dll'); Rewrite(F); WriteLn(F, 'MOD_SL_IMGUI'); CloseFile(F);
  AssignFile(F, DlssStableDir + 'sl.nis.dll'); Rewrite(F); WriteLn(F, 'MOD_SL_NIS'); CloseFile(F);
  AssignFile(F, DlssStableDir + 'sl.nvperf.dll'); Rewrite(F); WriteLn(F, 'MOD_SL_NVPERF'); CloseFile(F);
  AssignFile(F, DlssStableDir + 'sl.reflex.dll'); Rewrite(F); WriteLn(F, 'MOD_SL_REFLEX'); CloseFile(F);
  AssignFile(F, DlssStableDir + 'goverlay.vars'); Rewrite(F);
  WriteLn(F, 'dlssenablerversion=4.9.0');
  WriteLn(F, 'upscalertype=1');
  CloseFile(F);

  // Locate bgmod binary
  BgmodBin := GetCurrentDir + '/bgmod';
  if not FileExists(BgmodBin) then
    BgmodBin := ExtractFilePath(ParamStr(0)) + '../../bgmod';
  if not FileExists(BgmodBin) then
    BgmodBin := ExtractFilePath(ParamStr(0)) + 'bgmod';

  AssertTrue('bgmod binary exists for testing', FileExists(BgmodBin));
  CopyFile(BgmodBin, GameCfgDir + 'bgmod');
  fpChmod(GameCfgDir + 'bgmod', &755);
  CopyFile(BgmodBin, DlssStableDir + 'bgmod');
  fpChmod(DlssStableDir + 'bgmod', &755);
  CopyFile(DlssStableDir + 'goverlay.vars', GameCfgDir + 'goverlay.vars');

  // 3. Write bgmod.conf with DLSS Enabler enabled
  AssignFile(F, GameCfgDir + 'bgmod.conf'); Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'GOVERLAY_MANGOHUD=0');
  WriteLn(F, 'GOVERLAY_VKBASALT=0');
  WriteLn(F, 'GOVERLAY_VKSUMI=0');
  WriteLn(F, 'GOVERLAY_OPTISCALER=1');
  WriteLn(F, 'GOVERLAY_TWEAKS=0');
  WriteLn(F, 'GOVERLAY_LOSSLESS=0');
  WriteLn(F, 'UPSCALER_TYPE=1');
  WriteLn(F, 'OPT_CHANNEL=0');
  WriteLn(F, 'DLL=version.dll');
  WriteLn(F, 'PRESERVE_INI=false');
  CloseFile(F);

  // 4. Run bgmod to perform installation
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('sh');
    ExecCmd := 'HOME="' + IsolatedHome + '" XDG_DATA_HOME="' + IsolatedHome + '/.local/share" "' +
      GameCfgDir + 'bgmod" "' + FindTestHelperExecutable('true') + '" "' + GameDir + 'StreamlineGame.exe"';
    Proc.Parameters.Add('-c');
    Proc.Parameters.Add(ExecCmd);
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    AssertEquals('bgmod execution exited cleanly', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  // 5. Verify original Streamline binaries backed up
  AssertTrue('sl.pcl.dll backed up to backups folder', FileExists(BackupsDir + 'sl.pcl.dll'));
  AssertTrue('sl.common.dll backed up to backups folder', FileExists(BackupsDir + 'sl.common.dll'));
  AssertTrue('sl.interposer.dll backed up to backups folder', FileExists(BackupsDir + 'sl.interposer.dll'));

  FileContent := TStringList.Create;
  try
    FileContent.LoadFromFile(BackupsDir + 'sl.pcl.dll');
    AssertEquals('Backup sl.pcl.dll contains native content', 'NATIVE_SL_PCL_2_4', Trim(FileContent.Text));
    FileContent.LoadFromFile(BackupsDir + 'sl.common.dll');
    AssertEquals('Backup sl.common.dll contains native content', 'NATIVE_SL_COMMON_2_4', Trim(FileContent.Text));
    FileContent.LoadFromFile(BackupsDir + 'sl.interposer.dll');
    AssertEquals('Backup sl.interposer.dll contains native content', 'NATIVE_SL_INTERPOSER_2_4', Trim(FileContent.Text));

    // 6. Verify mod versions deployed to GameDir, including sl.pcl.dll and all plugins
    FileContent.LoadFromFile(GameDir + 'sl.pcl.dll');
    AssertEquals('Deployed sl.pcl.dll is updated to 2.12', 'MOD_SL_PCL_2_12', Trim(FileContent.Text));
    FileContent.LoadFromFile(GameDir + 'sl.common.dll');
    AssertEquals('Deployed sl.common.dll is updated to 2.12', 'MOD_SL_COMMON_2_12', Trim(FileContent.Text));

    AssertTrue('sl.deepdvc.dll deployed to GameDir', FileExists(GameDir + 'sl.deepdvc.dll'));
    AssertTrue('sl.directsr.dll deployed to GameDir', FileExists(GameDir + 'sl.directsr.dll'));
    AssertTrue('sl.dlss_d.dll deployed to GameDir', FileExists(GameDir + 'sl.dlss_d.dll'));
    AssertTrue('sl.imgui.dll deployed to GameDir', FileExists(GameDir + 'sl.imgui.dll'));
    AssertTrue('sl.nvperf.dll deployed to GameDir', FileExists(GameDir + 'sl.nvperf.dll'));
    AssertTrue('sl.dlss.dll deployed to GameDir', FileExists(GameDir + 'sl.dlss.dll'));
    AssertTrue('sl.dlss_g.dll deployed to GameDir', FileExists(GameDir + 'sl.dlss_g.dll'));
    AssertTrue('sl.reflex.dll deployed to GameDir', FileExists(GameDir + 'sl.reflex.dll'));
    AssertTrue('sl.nis.dll deployed to GameDir', FileExists(GameDir + 'sl.nis.dll'));
  finally
    FileContent.Free;
  end;

  // 7. Test uninstallation / disable: set GOVERLAY_OPTISCALER=0
  AssignFile(F, GameCfgDir + 'bgmod.conf'); Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'GOVERLAY_MANGOHUD=0');
  WriteLn(F, 'GOVERLAY_VKBASALT=0');
  WriteLn(F, 'GOVERLAY_VKSUMI=0');
  WriteLn(F, 'GOVERLAY_OPTISCALER=0');
  WriteLn(F, 'GOVERLAY_TWEAKS=0');
  WriteLn(F, 'GOVERLAY_LOSSLESS=0');
  WriteLn(F, 'UPSCALER_TYPE=1');
  WriteLn(F, 'OPT_CHANNEL=0');
  WriteLn(F, 'DLL=version.dll');
  WriteLn(F, 'PRESERVE_INI=false');
  CloseFile(F);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('sh');
    Proc.Parameters.Add('-c');
    Proc.Parameters.Add(ExecCmd);
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    AssertEquals('bgmod cleanup execution exited cleanly', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  // 8. Verify original Streamline files were restored and backups consumed
  AssertFalse('Backup sl.pcl.dll was consumed/removed', FileExists(BackupsDir + 'sl.pcl.dll'));
  AssertFalse('Backup sl.common.dll was consumed/removed', FileExists(BackupsDir + 'sl.common.dll'));
  AssertFalse('Backup sl.interposer.dll was consumed/removed', FileExists(BackupsDir + 'sl.interposer.dll'));

  FileContent := TStringList.Create;
  try
    FileContent.LoadFromFile(GameDir + 'sl.pcl.dll');
    AssertEquals('Restored sl.pcl.dll has original native content', 'NATIVE_SL_PCL_2_4', Trim(FileContent.Text));
    FileContent.LoadFromFile(GameDir + 'sl.common.dll');
    AssertEquals('Restored sl.common.dll has original native content', 'NATIVE_SL_COMMON_2_4', Trim(FileContent.Text));
    FileContent.LoadFromFile(GameDir + 'sl.interposer.dll');
    AssertEquals('Restored sl.interposer.dll has original native content', 'NATIVE_SL_INTERPOSER_2_4', Trim(FileContent.Text));
  finally
    FileContent.Free;
  end;

  // 9. Verify non-native Streamline DLLs deployed by mod were cleaned up
  AssertFalse('sl.deepdvc.dll deleted from GameDir on cleanup', FileExists(GameDir + 'sl.deepdvc.dll'));
  AssertFalse('sl.directsr.dll deleted from GameDir on cleanup', FileExists(GameDir + 'sl.directsr.dll'));
  AssertFalse('sl.dlss_d.dll deleted from GameDir on cleanup', FileExists(GameDir + 'sl.dlss_d.dll'));
  AssertFalse('sl.imgui.dll deleted from GameDir on cleanup', FileExists(GameDir + 'sl.imgui.dll'));
  AssertFalse('sl.nvperf.dll deleted from GameDir on cleanup', FileExists(GameDir + 'sl.nvperf.dll'));
  AssertFalse('sl.dlss.dll deleted from GameDir on cleanup', FileExists(GameDir + 'sl.dlss.dll'));
  AssertFalse('sl.dlss_g.dll deleted from GameDir on cleanup', FileExists(GameDir + 'sl.dlss_g.dll'));
  AssertFalse('sl.reflex.dll deleted from GameDir on cleanup', FileExists(GameDir + 'sl.reflex.dll'));
  AssertFalse('sl.nis.dll deleted from GameDir on cleanup', FileExists(GameDir + 'sl.nis.dll'));
end;

procedure TGoverlayGuiTests.TestSafeUninstallChangesRestoresStreamlineBackups;
var
  GameDir, GameCfgDir, BackupsDir, UninstallerBin, ExecCmd: string;
  Proc: TProcess;
  FileContent: TStringList;
  F: TextFile;
begin
  GameDir := IsolatedHome + '/games/SafeUninstallGame/';
  GameCfgDir := IsolatedHome + '/.local/share/goverlay/gameconfig/SafeUninstallGame/';
  BackupsDir := GameCfgDir + 'backups/';
  ForceDirectories(GameDir);
  ForceDirectories(BackupsDir);

  // 1. Write original native game files into BackupsDir
  AssignFile(F, BackupsDir + 'sl.common.dll'); Rewrite(F); WriteLn(F, 'ORIGINAL_NATIVE_SL_COMMON'); CloseFile(F);
  AssignFile(F, BackupsDir + 'sl.interposer.dll'); Rewrite(F); WriteLn(F, 'ORIGINAL_NATIVE_SL_INTERPOSER'); CloseFile(F);
  AssignFile(F, BackupsDir + 'sl.pcl.dll'); Rewrite(F); WriteLn(F, 'ORIGINAL_NATIVE_SL_PCL'); CloseFile(F);

  // 2. Write modified / deployed mod files in GameDir
  AssignFile(F, GameDir + 'sl.common.dll'); Rewrite(F); WriteLn(F, 'MOD_SL_COMMON_REPLACED'); CloseFile(F);
  AssignFile(F, GameDir + 'sl.interposer.dll'); Rewrite(F); WriteLn(F, 'MOD_SL_INTERPOSER_REPLACED'); CloseFile(F);
  AssignFile(F, GameDir + 'sl.pcl.dll'); Rewrite(F); WriteLn(F, 'MOD_SL_PCL_REPLACED'); CloseFile(F);
  AssignFile(F, GameDir + 'sl.deepdvc.dll'); Rewrite(F); WriteLn(F, 'MOD_ONLY_PLUGIN'); CloseFile(F);
  AssignFile(F, GameDir + 'version.dll'); Rewrite(F); WriteLn(F, 'MOD_PROXY'); CloseFile(F);
  AssignFile(F, GameDir + 'goverlay.vars'); Rewrite(F);
  WriteLn(F, 'dlssenablerversion=4.9.0');
  WriteLn(F, 'proxydll=version.dll');
  WriteLn(F, 'installed_dlls=sl.deepdvc.dll,version.dll');
  CloseFile(F);

  // Locate bgmod-uninstaller binary
  UninstallerBin := GetCurrentDir + '/bgmod-uninstaller';
  if not FileExists(UninstallerBin) then
    UninstallerBin := ExtractFilePath(ParamStr(0)) + '../../bgmod-uninstaller';
  if not FileExists(UninstallerBin) then
    UninstallerBin := ExtractFilePath(ParamStr(0)) + 'bgmod-uninstaller';
  AssertTrue('bgmod-uninstaller binary exists for testing', FileExists(UninstallerBin));

  // 3. Execute uninstaller with BGMOD_CONFIG_DIR and BGMOD_BACKUPS_DIR (mirroring GameCardUninstallClick)
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('sh');
    ExecCmd := 'HOME="' + IsolatedHome + '" XDG_DATA_HOME="' + IsolatedHome + '/.local/share" ' +
      'BGMOD_CONFIG_DIR="' + GameCfgDir + '" ' +
      'BGMOD_BACKUPS_DIR="' + BackupsDir + '" ' +
      'STEAM_COMPAT_INSTALL_PATH="' + GameDir + '" "' +
      UninstallerBin + '" -- 2>/dev/null';
    Proc.Parameters.Add('-c');
    Proc.Parameters.Add(ExecCmd);
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    AssertEquals('bgmod-uninstaller execution exited cleanly', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  // 4. Verify native files were restored to GameDir from BackupsDir
  FileContent := TStringList.Create;
  try
    FileContent.LoadFromFile(GameDir + 'sl.common.dll');
    AssertEquals('sl.common.dll restored with native content', 'ORIGINAL_NATIVE_SL_COMMON', Trim(FileContent.Text));
    FileContent.LoadFromFile(GameDir + 'sl.interposer.dll');
    AssertEquals('sl.interposer.dll restored with native content', 'ORIGINAL_NATIVE_SL_INTERPOSER', Trim(FileContent.Text));
    FileContent.LoadFromFile(GameDir + 'sl.pcl.dll');
    AssertEquals('sl.pcl.dll restored with native content', 'ORIGINAL_NATIVE_SL_PCL', Trim(FileContent.Text));
  finally
    FileContent.Free;
  end;

  // 5. Verify mod-only files and proxies were removed
  AssertFalse('sl.deepdvc.dll removed on uninstallation', FileExists(GameDir + 'sl.deepdvc.dll'));
  AssertFalse('version.dll removed on uninstallation', FileExists(GameDir + 'version.dll'));
  AssertFalse('goverlay.vars removed on uninstallation', FileExists(GameDir + 'goverlay.vars'));

  // 6. Verify that deleting GameCfgDir after uninstallation completes cleanly
  if DirectoryExists(GameCfgDir) then
    DeleteDirectory(GameCfgDir, False);
  AssertFalse('GameCfgDir deleted after restore', DirectoryExists(GameCfgDir));

  // 7. Test fallback safety: if no backup exists, native host DLLs are NOT deleted
  AssignFile(F, GameDir + 'sl.common.dll'); Rewrite(F); WriteLn(F, 'NATIVE_WITHOUT_BACKUP'); CloseFile(F);
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('sh');
    ExecCmd := 'HOME="' + IsolatedHome + '" XDG_DATA_HOME="' + IsolatedHome + '/.local/share" ' +
      'STEAM_COMPAT_INSTALL_PATH="' + GameDir + '" "' +
      UninstallerBin + '" -- 2>/dev/null';
    Proc.Parameters.Add('-c');
    Proc.Parameters.Add(ExecCmd);
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    AssertEquals('bgmod-uninstaller fallback execution exited cleanly', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  AssertTrue('sl.common.dll preserved even when backup is absent', FileExists(GameDir + 'sl.common.dll'));
end;

procedure TGoverlayGuiTests.TestThirdPartyProxyDllPreservedDuringLaunchAndUninstall;
var
  GameDir, GameCfgDir, OptiStableDir, BgmodBin, UninstallerBin, ExecCmd: string;
  Proc: TProcess;
  FileContent: TStringList;
  F: TextFile;
begin
  GameDir := IsolatedHome + '/games/ProxyPreserveGame/';
  GameCfgDir := IsolatedHome + '/.local/share/goverlay/gameconfig/ProxyPreserveGame/';
  OptiStableDir := IsolatedHome + '/.local/share/goverlay/optiscaler-stable/';
  ForceDirectories(GameDir);
  ForceDirectories(GameCfgDir);
  ForceDirectories(OptiStableDir);

  // 1. Simulate a pre-existing third-party ReShade dxgi.dll in the game folder
  AssignFile(F, GameDir + 'dxgi.dll'); Rewrite(F);
  WriteLn(F, 'RESHADE_6_3_0_DXGI_PAYLOAD_SIZE_123456789');
  CloseFile(F);

  // 2. Seed OptiScaler stable template files
  AssignFile(F, OptiStableDir + 'OptiScaler.dll'); Rewrite(F);
  WriteLn(F, 'OPTISCALER_DLL_ORIGINAL');
  CloseFile(F);
  AssignFile(F, OptiStableDir + 'OptiScaler.ini'); Rewrite(F);
  WriteLn(F, '[OptiScaler]');
  CloseFile(F);
  AssignFile(F, OptiStableDir + 'goverlay.vars'); Rewrite(F);
  WriteLn(F, 'optiscalerversion=0.7.9');
  CloseFile(F);

  // Locate bgmod binary
  BgmodBin := GetCurrentDir + '/bgmod';
  if not FileExists(BgmodBin) then
    BgmodBin := ExtractFilePath(ParamStr(0)) + '../../bgmod';
  if not FileExists(BgmodBin) then
    BgmodBin := ExtractFilePath(ParamStr(0)) + 'bgmod';
  AssertTrue('bgmod binary exists for testing', FileExists(BgmodBin));

  CopyFile(BgmodBin, GameCfgDir + 'bgmod');
  fpChmod(GameCfgDir + 'bgmod', &755);
  CopyFile(BgmodBin, OptiStableDir + 'bgmod');
  fpChmod(OptiStableDir + 'bgmod', &755);
  CopyFile(OptiStableDir + 'goverlay.vars', GameCfgDir + 'goverlay.vars');

  // Locate bgmod-uninstaller binary
  UninstallerBin := GetCurrentDir + '/bgmod-uninstaller';
  if not FileExists(UninstallerBin) then
    UninstallerBin := ExtractFilePath(ParamStr(0)) + '../../bgmod-uninstaller';
  if not FileExists(UninstallerBin) then
    UninstallerBin := ExtractFilePath(ParamStr(0)) + 'bgmod-uninstaller';
  AssertTrue('bgmod-uninstaller binary exists for testing', FileExists(UninstallerBin));
  CopyFile(UninstallerBin, OptiStableDir + 'bgmod-uninstaller');
  fpChmod(OptiStableDir + 'bgmod-uninstaller', &755);

  // 3. Write bgmod.conf with OptiScaler enabled, using d3d12.dll proxy
  AssignFile(F, GameCfgDir + 'bgmod.conf'); Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'GOVERLAY_MANGOHUD=0');
  WriteLn(F, 'GOVERLAY_VKBASALT=0');
  WriteLn(F, 'GOVERLAY_VKSUMI=0');
  WriteLn(F, 'GOVERLAY_OPTISCALER=1');
  WriteLn(F, 'GOVERLAY_TWEAKS=0');
  WriteLn(F, 'GOVERLAY_LOSSLESS=0');
  WriteLn(F, 'UPSCALER_TYPE=0');
  WriteLn(F, 'OPT_CHANNEL=0');
  WriteLn(F, 'DLL=d3d12.dll');
  WriteLn(F, 'PRESERVE_INI=false');
  CloseFile(F);

  // 4. Run bgmod to perform installation
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('sh');
    ExecCmd := 'HOME="' + IsolatedHome + '" XDG_DATA_HOME="' + IsolatedHome + '/.local/share" "' +
      GameCfgDir + 'bgmod" "' + FindTestHelperExecutable('true') + '" "' + GameDir + 'Game.exe"';
    Proc.Parameters.Add('-c');
    Proc.Parameters.Add(ExecCmd);
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    AssertEquals('bgmod execution exited cleanly', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  // 5. Verify d3d12.dll was deployed and proxydll=d3d12.dll recorded in goverlay.vars
  AssertTrue('d3d12.dll deployed to GameDir', FileExists(GameDir + 'd3d12.dll'));
  AssertTrue('goverlay.vars deployed to GameDir', FileExists(GameDir + 'goverlay.vars'));

  FileContent := TStringList.Create;
  try
    FileContent.LoadFromFile(GameDir + 'goverlay.vars');
    AssertTrue('goverlay.vars contains proxydll=d3d12.dll', Pos('proxydll=d3d12.dll', FileContent.Text) > 0);

    // 6. Verify third-party dxgi.dll was NOT deleted and has its original content
    AssertTrue('Third-party dxgi.dll preserved in GameDir during launch', FileExists(GameDir + 'dxgi.dll'));
    FileContent.LoadFromFile(GameDir + 'dxgi.dll');
    AssertEquals('Third-party dxgi.dll content untouched', 'RESHADE_6_3_0_DXGI_PAYLOAD_SIZE_123456789', Trim(FileContent.Text));
  finally
    FileContent.Free;
  end;

  // 7. Run uninstaller to clean up OptiScaler
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('sh');
    ExecCmd := 'HOME="' + IsolatedHome + '" XDG_DATA_HOME="' + IsolatedHome + '/.local/share" ' +
      'STEAM_COMPAT_INSTALL_PATH="' + GameDir + '" "' +
      UninstallerBin + '" -- 2>/dev/null';
    Proc.Parameters.Add('-c');
    Proc.Parameters.Add(ExecCmd);
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    AssertEquals('bgmod-uninstaller execution exited cleanly', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  // 8. Verify d3d12.dll was removed, but third-party dxgi.dll was preserved
  AssertFalse('d3d12.dll removed on uninstallation', FileExists(GameDir + 'd3d12.dll'));
  AssertTrue('Third-party dxgi.dll preserved after uninstallation', FileExists(GameDir + 'dxgi.dll'));
  FileContent := TStringList.Create;
  try
    FileContent.LoadFromFile(GameDir + 'dxgi.dll');
    AssertEquals('Third-party dxgi.dll content still untouched after uninstallation', 'RESHADE_6_3_0_DXGI_PAYLOAD_SIZE_123456789', Trim(FileContent.Text));
  finally
    FileContent.Free;
  end;
end;

procedure TGoverlayGuiTests.TestOptiscalerAndDlssEnablerToggleKeyDisplay;
begin
  SeedOptiScalerFiles;
  NavigateOptiScalerTab;

  AssertEquals('shortcutkeyLabel caption is Optiscaler toggle', 'Optiscaler toggle', goverlayform.shortcutkeyLabel.Caption);
  AssertEquals('dlssenablerToggleLabel caption is DLSS-Enabler toggle', 'DLSS-Enabler toggle', goverlayform.dlssenablerToggleLabel.Caption);
  AssertEquals('dlssenablerToggleBtn caption is ⌨ `', '⌨ `', goverlayform.dlssenablerToggleBtn.Caption);
  AssertFalse('dlssenablerToggleBtn is disabled', goverlayform.dlssenablerToggleBtn.Enabled);

  // When OptiScaler radio button is checked (default)
  goverlayform.optiscalerRadioButton.Checked := True;
  goverlayform.optiscalerRadioButtonClick(nil);
  AssertFalse('dlssenablerToggleLabel hidden when OptiScaler is active', goverlayform.dlssenablerToggleLabel.Visible);
  AssertFalse('dlssenablerToggleBtn hidden when OptiScaler is active', goverlayform.dlssenablerToggleBtn.Visible);

  // When DLSS Enabler radio button is checked
  goverlayform.dlssenablerRadioButton.Checked := True;
  goverlayform.dlssenablerRadioButtonClick(nil);
  AssertTrue('dlssenablerToggleLabel visible when DLSS Enabler is active', goverlayform.dlssenablerToggleLabel.Visible);
  AssertTrue('dlssenablerToggleBtn visible when DLSS Enabler is active', goverlayform.dlssenablerToggleBtn.Visible);

  // When None radio button is checked
  goverlayform.noneUpscalerRadioButton.Checked := True;
  goverlayform.noneUpscalerRadioButtonClick(nil);
  AssertFalse('OptiScaler unchecked when None is selected', goverlayform.optiscalerRadioButton.Checked);
  AssertFalse('DLSS Enabler unchecked when None is selected', goverlayform.dlssenablerRadioButton.Checked);
  AssertTrue('None is checked', goverlayform.noneUpscalerRadioButton.Checked);
  AssertFalse('optversionComboBox disabled when None is selected', goverlayform.optversionComboBox.Enabled);
end;

procedure TGoverlayGuiTests.TestOptiScalerOptionsCardHeightAndNoScroll;
var
  VarsPath: string;
  F: TextFile;
begin
  SeedOptiScalerFiles;
  VarsPath := IsolatedHome + '/.local/share/goverlay/optiscaler-stable/goverlay.vars';
  ForceDirectories(ExtractFilePath(VarsPath));
  AssignFile(F, VarsPath);
  Rewrite(F);
  WriteLn(F, 'OPTISCALER_VERSION=0.9.5');
  CloseFile(F);
  TConfigManager.SetModuleEnabled(MODULE_OPTISCALER, True);
  try
    NavigateOptiScalerTab;

    // Ensure the OptiScaler method is active so the full options layout is reflowed
    goverlayform.optiscalerRadioButton.Checked := True;
    goverlayform.optiscalerRadioButtonClick(goverlayform.optiscalerRadioButton);
    goverlayform.UpdateToolMissingDependencyBanners;

    // Exercise reflow with current scroll box width
    goverlayform.ReflowOptiScalerTabNew(goverlayform.FOsScrollBox.ClientWidth);

    // Method card should span full content width (matching FOsOptionsCard width)
    AssertEquals('FOsUpscalerCard width matches FOsOptionsCard width',
      goverlayform.FOsOptionsCard.Width, goverlayform.FOsUpscalerCard.Width);
    AssertFalse('FOsGpuCard is hidden', goverlayform.FOsGpuCard.Visible);
    AssertTrue('gpudriverComboBox is visible in Options', goverlayform.gpudriverComboBox.Visible);

    // Options card fills the available area now that the Software Status card is gone
    AssertTrue('FOsOptionsCard fills available area (>= 290)', goverlayform.FOsOptionsCard.Height >= 290);
    AssertTrue('FOsOptionsCard fits within scroll box client height',
      goverlayform.FOsOptionsCard.Height <= goverlayform.FOsScrollBox.ClientHeight);

    // Total background height should not exceed scroll box client height at standard size
    AssertTrue('FOsBgPanel height does not exceed FOsScrollBox client height',
      goverlayform.FOsBgPanel.Height <= goverlayform.FOsScrollBox.ClientHeight);

    // Software status card is removed (versions live on Home tab)
    AssertFalse('FOsStatusCard is hidden', goverlayform.FOsStatusCard.Visible);
  finally
    if FileExists(VarsPath) then
      DeleteFile(VarsPath);
    goverlayform.UpdateToolMissingDependencyBanners;
  end;
end;

procedure TGoverlayGuiTests.TestOptiNoneUpscalerHidesOptionsSections;
var
  Helper: TOptiScalerTabHelper;
begin
  SeedOptiScalerFiles;
  NavigateOptiScalerTab;

  Helper := TOptiScalerTabHelper(goverlayform.FOptiScalerHelper);
  AssertTrue('OptiScalerHelper assigned', Assigned(Helper));
  AssertTrue('Disabled notice label assigned', Assigned(Helper.OsDisabledNoticeLbl));

  // OptiScaler selected: notice hidden, option sections visible
  goverlayform.optiscalerRadioButton.Checked := True;
  goverlayform.optiscalerRadioButtonClick(goverlayform.optiscalerRadioButton);
  AssertFalse('Disabled notice hidden when OptiScaler selected', Helper.OsDisabledNoticeLbl.Visible);
  AssertTrue('Main section visible when OptiScaler selected', goverlayform.FOsMainSec.Visible);
  AssertTrue('Spatial section visible when OptiScaler selected', goverlayform.FOsSpatialSec.Visible);
  AssertTrue('Temporal section visible when OptiScaler selected', goverlayform.FOsTemporalSec.Visible);
  AssertTrue('Fake section visible when OptiScaler selected', goverlayform.FOsFakeSec.Visible);

  // None selected: notice visible, option sections hidden
  goverlayform.noneUpscalerRadioButton.Checked := True;
  goverlayform.noneUpscalerRadioButtonClick(goverlayform.noneUpscalerRadioButton);
  AssertTrue('Disabled notice visible when None selected', Helper.OsDisabledNoticeLbl.Visible);
  AssertFalse('Main section hidden when None selected', goverlayform.FOsMainSec.Visible);
  AssertFalse('Spatial section hidden when None selected', goverlayform.FOsSpatialSec.Visible);
  AssertFalse('Temporal section hidden when None selected', goverlayform.FOsTemporalSec.Visible);
  AssertFalse('Fake section hidden when None selected', goverlayform.FOsFakeSec.Visible);
  AssertFalse('Options image section hidden when None selected', goverlayform.FOsImgSec.Visible);
end;

procedure TGoverlayGuiTests.TestHelixSRMethodSelectionAndPersistence;
var
  HelixDir: string;
  F: TextFile;
begin
  SeedOptiScalerFiles;

  // Seed mock HelixSR directory so IsHelixSRCompiled is True and doesn't trigger compilation during test
  HelixDir := IsolatedHome + '/.local/share/goverlay/optiscaler-helixsr';
  ForceDirectories(HelixDir);
  AssignFile(F, HelixDir + '/helixsr_weights.bin');
  Rewrite(F);
  WriteLn(F, 'dummy_weights');
  CloseFile(F);
  AssignFile(F, HelixDir + '/helixsr_kernels.pak');
  Rewrite(F);
  WriteLn(F, 'dummy_kernels');
  CloseFile(F);

  NavigateOptiScalerTab;
  goverlayform.mesaRadioButton.Checked := True; // spoof only enabled on mesa
  goverlayform.FNavToolEnabled[2] := True;
  goverlayform.ApplyToolEnabledState(2, True);

  // Initial state check
  AssertNotNull('helixsrRadioButton exists', goverlayform.helixsrRadioButton);
  AssertNotNull('helixsrLogoImage exists', goverlayform.helixsrLogoImage);

  // Select HelixSR
  goverlayform.helixsrRadioButton.Checked := True;
  goverlayform.helixsrRadioButtonClick(goverlayform.helixsrRadioButton);

  AssertTrue('HelixSR radio button is checked', goverlayform.helixsrRadioButton.Checked);
  AssertFalse('OptiScaler radio button unchecked', goverlayform.optiscalerRadioButton.Checked);
  AssertFalse('DLSS Enabler radio button unchecked', goverlayform.dlssenablerRadioButton.Checked);
  AssertFalse('None radio button unchecked', goverlayform.noneUpscalerRadioButton.Checked);
  AssertFalse('optversionComboBox disabled when HelixSR is active', goverlayform.optversionComboBox.Enabled);
  AssertEquals('Status row 2 label is HelixSR', 'HelixSR', goverlayform.FOsStatNameLbls[2].Caption);
  AssertEquals('Sub-card 2 title is Upscaler', 'Upscaler', goverlayform.FOsSpatialLbl.Caption);
  AssertEquals('Sub-card 4 title is HelixSR', 'HelixSR', goverlayform.FOsFakeLbl.Caption);

  // Spoof DLSS visibility and enabled state in standard HelixSR mode (in normal Upscaler card)
  AssertTrue('Spoof toggle visible in HelixSR mode', TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).SpoofToggle.Visible);
  AssertEquals('Spoof toggle Top in HelixSR mode is Y0 + 116', 36 + 116, TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).SpoofToggle.Top);
  AssertTrue('Spoof toggle enabled in standard HelixSR mode', TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).SpoofToggle.Enabled);
  AssertTrue('spoofCheckBox enabled in standard HelixSR mode', goverlayform.spoofCheckBox.Enabled);

  // Native DLSS toggle test (in Column 4 HelixSR card)
  AssertNotNull('helixsrNativeDlssCheckBox exists', goverlayform.helixsrNativeDlssCheckBox);
  AssertEquals('helixsrNativeDlssCheckBox caption', 'Native DLSS (Exp.)', goverlayform.helixsrNativeDlssCheckBox.Caption);
  AssertEquals('HelixSrNativeDlssToggle Top position is Y0 + 224', 36 + 224, TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixSrNativeDlssToggle.Top);

  // Sharpener and Sharpness are hidden
  AssertFalse('HelixSrSharpenerComboBox is hidden', TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixSrSharpenerComboBox.Visible);
  AssertFalse('HelixSrSharpnessTrackBar is hidden', TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixSrSharpnessTrackBar.Visible);

  // HelixSR 2.0 options (NetworkResolution, Int8, DLSS FG Preset)
  AssertNotNull('HelixsrNetworkResolutionComboBox exists', TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrNetworkResolutionComboBox);
  AssertTrue('HelixsrNetworkResolutionComboBox is visible', TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrNetworkResolutionComboBox.Visible);
  AssertEquals('HelixsrNetworkResolutionComboBox Top is Y0 + 78', 36 + 78, TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrNetworkResolutionComboBox.Top);

  AssertNotNull('HelixsrInt8ComboBox exists', TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrInt8ComboBox);
  AssertTrue('HelixsrInt8ComboBox is visible', TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrInt8ComboBox.Visible);
  AssertEquals('HelixsrInt8ComboBox Top is Y0 + 134', 36 + 134, TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrInt8ComboBox.Top);

  AssertNotNull('HelixsrFgPresetComboBox exists', TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrFgPresetComboBox);
  AssertTrue('HelixsrFgPresetComboBox is visible', TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrFgPresetComboBox.Visible);
  AssertEquals('HelixsrFgPresetComboBox Top is Y0 + 190', 36 + 190, TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrFgPresetComboBox.Top);

  // Hints on HelixSR comboboxes
  AssertTrue('HelixSrWaveSizeComboBox hint enabled', TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixSrWaveSizeComboBox.ShowHint);
  AssertTrue('HelixSrWaveSizeComboBox has hint', Pos('compute subgroup', TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixSrWaveSizeComboBox.Hint) > 0);
  AssertTrue('HelixsrNetworkResolutionComboBox hint enabled', TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrNetworkResolutionComboBox.ShowHint);
  AssertTrue('HelixsrNetworkResolutionComboBox has hint', Pos('Neural model reconstruction', TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrNetworkResolutionComboBox.Hint) > 0);
  AssertTrue('HelixsrInt8ComboBox hint enabled', TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrInt8ComboBox.ShowHint);
  AssertTrue('HelixsrInt8ComboBox has hint', Pos('INT8 quantization', TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrInt8ComboBox.Hint) > 0);
  AssertTrue('HelixsrFgPresetComboBox hint enabled', TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrFgPresetComboBox.ShowHint);
  AssertTrue('HelixsrFgPresetComboBox has hint', Pos('Frame Generation model preset', TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrFgPresetComboBox.Hint) > 0);

  TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrNetworkResolutionComboBox.ItemIndex := 1;
  TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrInt8ComboBox.ItemIndex := 1;
  TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrFgPresetComboBox.ItemIndex := 1;
  AssertTrue('HelixsrDeepReuseComboBox visible in HelixSR mode',
    TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrDeepReuseComboBox.Visible);
  AssertTrue('HelixsrPauseFgToggle visible in HelixSR mode',
    TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrPauseFgToggle.Visible);
  TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrDeepReuseComboBox.ItemIndex := 2; // 1:2
  TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrPauseFgCheckBox.Checked := True;

  goverlayform.helixsrNativeDlssCheckBox.Checked := True;
  goverlayform.helixsrNativeDlssCheckBoxChange(goverlayform.helixsrNativeDlssCheckBox);

  AssertFalse('Spoof toggle disabled when Native DLSS is active', TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).SpoofToggle.Enabled);
  AssertFalse('spoofCheckBox disabled when Native DLSS is active', goverlayform.spoofCheckBox.Enabled);

  // Save and reload config
  goverlayform.SaveOptiScalerConfig(True);
  AssertEquals('UPSCALER_TYPE in bgmod.conf is 3 for HelixSR', '3', ReadBgmodConf('Config', 'UPSCALER_TYPE'));
  AssertEquals('HELIXSR_NATIVE_DLSS in bgmod.conf is 1', '1', ReadBgmodConf('Config', 'HELIXSR_NATIVE_DLSS'));
  AssertTrue('DeepReuse=1:2 persisted in OptiScaler.ini', Pos('DeepReuse=1:2', ReadFileText(OptiIniPath)) > 0);
  AssertTrue('PauseFGInMenu=true persisted in OptiScaler.ini', Pos('PauseFGInMenu=true', ReadFileText(OptiIniPath)) > 0);

  // Test reload of HelixSR 2.0 / 3.4.1 settings
  TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrDeepReuseComboBox.ItemIndex := 0;
  TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrPauseFgCheckBox.Checked := False;
  goverlayform.LoadOptiScalerConfig;
  AssertEquals('HelixsrNetworkResolutionComboBox item index persisted', 1, TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrNetworkResolutionComboBox.ItemIndex);
  AssertEquals('HelixsrInt8ComboBox item index persisted', 1, TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrInt8ComboBox.ItemIndex);
  AssertEquals('HelixsrFgPresetComboBox item index persisted', 1, TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrFgPresetComboBox.ItemIndex);
  AssertEquals('HelixsrDeepReuseComboBox item index persisted', 2, TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrDeepReuseComboBox.ItemIndex);
  AssertTrue('HelixsrPauseFgCheckBox persisted', TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrPauseFgCheckBox.Checked);

  // Test toggling Native DLSS off
  goverlayform.helixsrNativeDlssCheckBox.Checked := False;
  goverlayform.helixsrNativeDlssCheckBoxChange(goverlayform.helixsrNativeDlssCheckBox);

  AssertTrue('Spoof toggle re-enabled when Native DLSS is unchecked', TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).SpoofToggle.Enabled);
  AssertTrue('spoofCheckBox re-enabled when Native DLSS is unchecked', goverlayform.spoofCheckBox.Enabled);

  goverlayform.SaveOptiScalerConfig(True);
  AssertEquals('HELIXSR_NATIVE_DLSS in bgmod.conf is 0', '0', ReadBgmodConf('Config', 'HELIXSR_NATIVE_DLSS'));

  // Switch to OptiScaler
  goverlayform.optiscalerRadioButton.Checked := True;
  goverlayform.optiscalerRadioButtonClick(goverlayform.optiscalerRadioButton);
  AssertFalse('HelixSR unchecked when OptiScaler selected', goverlayform.helixsrRadioButton.Checked);
  AssertTrue('OptiScaler checked', goverlayform.optiscalerRadioButton.Checked);
  AssertTrue('optversionComboBox re-enabled when OptiScaler selected', goverlayform.optversionComboBox.Enabled);
  AssertEquals('Status row 2 label is DLSS Enabler', 'DLSS Enabler', goverlayform.FOsStatNameLbls[2].Caption);
  AssertFalse('HelixsrNetworkResolutionComboBox hidden when OptiScaler selected', TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrNetworkResolutionComboBox.Visible);
  AssertFalse('HelixsrInt8ComboBox hidden when OptiScaler selected', TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrInt8ComboBox.Visible);
  AssertFalse('HelixsrFgPresetComboBox hidden when OptiScaler selected', TOptiScalerTabHelper(goverlayform.FOptiScalerHelper).HelixsrFgPresetComboBox.Visible);
  goverlayform.SaveOptiScalerConfig(True);
  AssertEquals('UPSCALER_TYPE in bgmod.conf is 0 for OptiScaler', '0', ReadBgmodConf('Config', 'UPSCALER_TYPE'));

  // Switch back to None
  goverlayform.noneUpscalerRadioButton.Checked := True;
  goverlayform.noneUpscalerRadioButtonClick(goverlayform.noneUpscalerRadioButton);
  AssertFalse('HelixSR unchecked when None selected', goverlayform.helixsrRadioButton.Checked);
  AssertTrue('None checked', goverlayform.noneUpscalerRadioButton.Checked);
  AssertFalse('optversionComboBox disabled when None selected', goverlayform.optversionComboBox.Enabled);
  goverlayform.SaveOptiScalerConfig(True);
  AssertEquals('UPSCALER_TYPE in bgmod.conf is 2 for None', '2', ReadBgmodConf('Config', 'UPSCALER_TYPE'));
end;

procedure TGoverlayGuiTests.TestOptiDlssNrHiddenControls;
var
  Helper: TOptiScalerTabHelper;
begin
  SeedOptiScalerFiles;
  NavigateOptiScalerTab;

  Helper := TOptiScalerTabHelper(goverlayform.FOptiScalerHelper);

  // Mock DLSS-NR model as ready so no warning banner is displayed
  goverlayform.FMockDlssNrModelReady := 1;
  try
    // Select DLSS-NR method
    goverlayform.dlssnrRadioButton.Checked := True;
    goverlayform.dlssnrRadioButtonClick(goverlayform.dlssnrRadioButton);

    AssertTrue('DLSS-NR radio button is checked', goverlayform.dlssnrRadioButton.Checked);
    AssertEquals('Sub-card 4 title is DLSS-NR', 'DLSS-NR', goverlayform.FOsFakeLbl.Caption);

    // Visible controls in DLSS-NR method
    AssertNotNull('DlssNrArchComboBox exists', Helper.DlssNrArchComboBox);
    AssertTrue('DlssNrArchComboBox is visible', Helper.DlssNrArchComboBox.Visible);
    AssertNotNull('DlssNrModelVerComboBox exists', Helper.DlssNrModelVerComboBox);
    AssertTrue('DlssNrModelVerComboBox is visible', Helper.DlssNrModelVerComboBox.Visible);
    AssertEquals('DlssNrModelVerComboBox item 1 is CC_SMALL_FP8_OPTIMIZED', 'CC_SMALL_FP8_OPTIMIZED',
      Helper.DlssNrModelVerComboBox.Items[1]);
    AssertNotNull('DlssNrScaleComboBox exists', Helper.DlssNrScaleComboBox);
    AssertTrue('DlssNrScaleComboBox is visible', Helper.DlssNrScaleComboBox.Visible);
    AssertNotNull('DlssNrPassesComboBox exists', Helper.DlssNrPassesComboBox);
    AssertTrue('DlssNrPassesComboBox is visible', Helper.DlssNrPassesComboBox.Visible);
    AssertNotNull('DlssNrFrameReuseToggle exists', Helper.DlssNrFrameReuseToggle);
    AssertTrue('DlssNrFrameReuseToggle is visible', Helper.DlssNrFrameReuseToggle.Visible);
    AssertNotNull('MainDlssNrToggleBtn exists', Helper.MainDlssNrToggleBtn);
    AssertTrue('MainDlssNrToggleBtn is visible in DLSS-NR', Helper.MainDlssNrToggleBtn.Visible);
    AssertFalse('MainDlssNrToggleBtn is disabled by default in DLSS-NR', Helper.MainDlssNrToggleBtn.Enabled);

    Helper.DlssNrFrameReuseCheckBox.Checked := True;
    goverlayform.SaveOptiScalerConfig(True);
    AssertEquals('DLSSNR_FRAME_REUSE=1 persisted in bgmod.conf', '1', ReadBgmodConf('Config', 'DLSSNR_FRAME_REUSE'));
    Helper.DlssNrFrameReuseCheckBox.Checked := False;
    goverlayform.LoadOptiScalerConfig;
    AssertTrue('DlssNrFrameReuseCheckBox persisted across LoadOptiScalerConfig', Helper.DlssNrFrameReuseCheckBox.Checked);

    // Hidden controls in DLSS-NR method (per UX spec)
    if Assigned(Helper.DlssNrInt4Toggle) then
      AssertFalse('Int4 mixed Precision toggle is hidden in DLSS-NR', Helper.DlssNrInt4Toggle.Visible);
    if Assigned(Helper.DlssNrRunBeforeSrToggle) then
      AssertFalse('Run before SR toggle is hidden in DLSS-NR', Helper.DlssNrRunBeforeSrToggle.Visible);
    if Assigned(Helper.DlssNrAdvancedBtn) then
      AssertFalse('Advanced Settings button is hidden in DLSS-NR', Helper.DlssNrAdvancedBtn.Visible);

    // Height and vertical scrolling check in DLSS-NR method
    AssertTrue('FOsOptionsCard fits within FOsScrollBox client height in DLSS-NR',
      goverlayform.FOsOptionsCard.Height <= goverlayform.FOsScrollBox.ClientHeight);
    AssertTrue('FOsBgPanel height does not exceed FOsScrollBox client height in DLSS-NR',
      goverlayform.FOsBgPanel.Height <= goverlayform.FOsScrollBox.ClientHeight);
    AssertFalse('FOsStatusCard is hidden in DLSS-NR', goverlayform.FOsStatusCard.Visible);

    // Re-switch to OptiScaler
    goverlayform.optiscalerRadioButton.Checked := True;
    goverlayform.optiscalerRadioButtonClick(goverlayform.optiscalerRadioButton);
  finally
    goverlayform.FMockDlssNrModelReady := -1;
    goverlayform.UpdateToolMissingDependencyBanners;
  end;
end;

// ────────────────────────── MangoHud tabs - full coverage ──────────────────────────

procedure TGoverlayGuiTests.NavigateMangoHud;
begin
  AssertTrue('mangohudLabel.OnClick is bound', Assigned(goverlayform.mangohudLabel.OnClick));
  goverlayform.mangohudLabel.OnClick(goverlayform.mangohudLabel);
end;

function TGoverlayGuiTests.MangoConfPath: string;
begin
  Result := IsolatedHome + '/.local/share/goverlay/gameconfig/global/MangoHud.conf';
end;

procedure TGoverlayGuiTests.SaveMango;
begin
  // saveBitBtn routes by active page; sub-tab switches (visual/metrics/...)
  // only reflow, they never reload config, so no re-navigation is needed.
  goverlayform.saveBitBtn.OnClick(goverlayform.saveBitBtn);
end;

procedure TGoverlayGuiTests.CycleBtnUntilImage(ABtn: TBitBtn; AImageIndex, AMaxClicks: Integer);
var
  i: Integer;
begin
  for i := 1 to AMaxClicks do
  begin
    if ABtn.ImageIndex = AImageIndex then Exit;
    AssertTrue('button bound: ' + ABtn.Name, Assigned(ABtn.OnClick));
    ABtn.OnClick(ABtn);
  end;
  AssertEquals(Format('button %s reached image index', [ABtn.Name]),
    AImageIndex, ABtn.ImageIndex);
end;

procedure TGoverlayGuiTests.CycleBtnUntilTag(ABtn: TBitBtn; ATag, AMaxClicks: Integer);
var
  i: Integer;
begin
  for i := 1 to AMaxClicks do
  begin
    if ABtn.Tag = ATag then Exit;
    AssertTrue('button bound: ' + ABtn.Name, Assigned(ABtn.OnClick));
    ABtn.OnClick(ABtn);
  end;
  AssertEquals(Format('button %s reached tag', [ABtn.Name]), ATag, ABtn.Tag);
end;

procedure TGoverlayGuiTests.TestMangoNavigateAndPreset;
begin
  NavigateMangoHud;
  AssertTrue('preset tab active after sidebar click',
    goverlayform.goverlayPageControl.ActivePage = goverlayform.presetTabSheet);
  AssertTrue('visual tab visible', goverlayform.visualTabSheet.TabVisible);
  AssertTrue('performance tab visible', goverlayform.performanceTabSheet.TabVisible);
  AssertTrue('metrics tab visible', goverlayform.metricsTabSheet.TabVisible);
  AssertTrue('extras tab visible', goverlayform.extrasTabSheet.TabVisible);

  // Full preset enables a broad set of metrics controls
  AssertTrue('fullBitBtn bound', Assigned(goverlayform.fullBitBtn.OnClick));
  goverlayform.fullBitBtn.OnClick(goverlayform.fullBitBtn);
  AssertTrue('full preset checks fps', goverlayform.fpsCheckBox.Checked);
  AssertTrue('full preset checks gpu load', goverlayform.gpuavgloadCheckBox.Checked);
end;

procedure TGoverlayGuiTests.TestMangoVisualTab;
var
  C: string;
begin
  NavigateMangoHud;
  goverlayform.goverlayPageControl.ActivePage := goverlayform.visualTabSheet;

  goverlayform.hudtitleEdit.Text := 'TestHUD';
  goverlayform.horizontalRadioButton.Checked := True;
  goverlayform.transpTrackBar.Position := 6;
  goverlayform.roundRadioButton.Checked := True;
  goverlayform.hudbackgroundColorButton.ButtonColor := $112233;
  goverlayform.fontsizeTrackBar.Position := 25;
  goverlayform.fontColorButton.ButtonColor := $00FF0000; // R=0,G=0,B=$FF
  goverlayform.toprightRadioButton.Checked := True;
  goverlayform.offsetxSpinEdit.Value := 12;
  goverlayform.offsetySpinEdit.Value := 7;
  goverlayform.hudonoffComboBox.Text := 'Shift_R+F12';
  goverlayform.hidehudCheckBox.Checked := True;
  goverlayform.hudcompactCheckBox.Checked := True;
  goverlayform.horizontalstrechCheckBox.Checked := True;
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('custom_text_center', Pos('custom_text_center=TestHUD', C) > 0);
  AssertTrue('horizontal', Pos('horizontal', C) > 0);
  AssertTrue('background_alpha=0.6', Pos('background_alpha=0.6', C) > 0);
  AssertTrue('round_corners=10', Pos('round_corners=10', C) > 0);
  AssertTrue('background_color hex', Pos('background_color=332211', C) > 0);
  AssertTrue('font_size=25', Pos('font_size=25', C) > 0);
  AssertTrue('text_color hex', Pos('text_color=0000FF', C) > 0);
  AssertTrue('position=top-right', Pos('position=top-right', C) > 0);
  AssertTrue('offset_x=12', Pos('offset_x=12', C) > 0);
  AssertTrue('offset_y=7', Pos('offset_y=7', C) > 0);
  AssertTrue('toggle_hud key', Pos('toggle_hud=Shift_R+F12', C) > 0);
  AssertTrue('no_display', Pos('no_display', C) > 0);
  AssertTrue('hud_compact', Pos('hud_compact', C) > 0);
  AssertTrue('horizontal_stretch=0', Pos('horizontal_stretch=0', C) > 0);
  AssertTrue('table_columns written', Pos('table_columns=', C) > 0);

  // Reload config into UI and assert controls retain state
  goverlayform.LoadMangoHudConfig;
  AssertEquals('hudtitleEdit reloaded', 'TestHUD', goverlayform.hudtitleEdit.Text);
  AssertTrue('horizontalRadioButton reloaded', goverlayform.horizontalRadioButton.Checked);
  AssertEquals('transpTrackBar reloaded', 6, goverlayform.transpTrackBar.Position);
  AssertTrue('roundRadioButton reloaded', goverlayform.roundRadioButton.Checked);
  AssertEquals('hudbackgroundColorButton reloaded', TColor($112233), TColor(goverlayform.hudbackgroundColorButton.ButtonColor));
  AssertEquals('fontsizeTrackBar reloaded', 25, goverlayform.fontsizeTrackBar.Position);
  AssertEquals('fontColorButton reloaded', TColor($00FF0000), TColor(goverlayform.fontColorButton.ButtonColor));
  AssertTrue('toprightRadioButton reloaded', goverlayform.toprightRadioButton.Checked);
  AssertEquals('offsetxSpinEdit reloaded', 12, goverlayform.offsetxSpinEdit.Value);
  AssertEquals('offsetySpinEdit reloaded', 7, goverlayform.offsetySpinEdit.Value);
  AssertEquals('hudonoffComboBox reloaded', 'Shift_R+F12', goverlayform.hudonoffComboBox.Text);
  AssertTrue('hidehudCheckBox reloaded', goverlayform.hidehudCheckBox.Checked);
  AssertTrue('hudcompactCheckBox reloaded', goverlayform.hudcompactCheckBox.Checked);
  AssertTrue('horizontalstrechCheckBox reloaded', goverlayform.horizontalstrechCheckBox.Checked);
  AssertEquals('alphavalueLabel color', TColor(CLR_TEXT_ACCENT), TColor(goverlayform.alphavalueLabel.Font.Color));
  AssertTrue('alphavalueLabel bold', fsBold in goverlayform.alphavalueLabel.Font.Style);
  AssertEquals('fontsizevalueLabel color', TColor(CLR_TEXT_ACCENT), TColor(goverlayform.fontsizevalueLabel.Font.Color));
  AssertTrue('fontsizevalueLabel bold', fsBold in goverlayform.fontsizevalueLabel.Font.Style);

  // Reverse direction
  goverlayform.hudtitleEdit.Text := '';
  goverlayform.verticalRadioButton.Checked := True;
  goverlayform.squareRadioButton.Checked := True; // radio groups uncheck via the sibling
  goverlayform.offsetxSpinEdit.Value := 0;
  goverlayform.hidehudCheckBox.Checked := False;
  goverlayform.bottomleftRadioButton.Checked := True;
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('custom_text_center gone', Pos('custom_text_center=', C) = 0);
  AssertTrue('horizontal gone', Pos(#10'horizontal'#10, C) = 0);
  AssertTrue('round_corners=0', Pos('round_corners=0', C) > 0);
  AssertTrue('offset_x gone', Pos('offset_x=', C) = 0);
  AssertTrue('no_display gone', Pos('no_display', C) = 0);
  AssertTrue('position=bottom-left', Pos('position=bottom-left', C) > 0);
end;

procedure TGoverlayGuiTests.TestMangoMetricsGpuTab;
var
  C: string;
begin
  NavigateMangoHud;
  goverlayform.goverlayPageControl.ActivePage := goverlayform.metricsTabSheet;

  goverlayform.gpunameEdit.Text := 'MyGPU';
  goverlayform.gpuavgloadCheckBox.Checked := True;
  goverlayform.gpuColorButton.ButtonColor := $00112233;
  goverlayform.gpuloadcolorCheckBox.Checked := True;
  goverlayform.vramusageCheckBox.Checked := True;
  goverlayform.vramColorButton.ButtonColor := $00ABCDEF;
  goverlayform.gpufreqCheckBox.Checked := True;
  goverlayform.gpumemfreqCheckBox.Checked := True;
  goverlayform.gputempCheckBox.Checked := True;
  goverlayform.gpumemtempCheckBox.Checked := True;
  goverlayform.gpujunctempCheckBox.Checked := True;
  goverlayform.gpufanCheckBox.Checked := True;
  goverlayform.gpupowerCheckBox.Checked := True;
  goverlayform.gpupowerlimitCheckBox.Checked := True;
  goverlayform.gpuefficiencyCheckBox.Checked := True;
  goverlayform.gpuvoltageCheckBox.Checked := True;
  goverlayform.gputhrottlingCheckBox.Checked := True;
  goverlayform.gputhrottlinggraphCheckBox.Checked := True;
  goverlayform.gpumodelCheckBox.Checked := True;
  goverlayform.vulkandriverCheckBox.Checked := True;
  CycleBtnUntilTag(goverlayform.gpuframesjouleBitBtn, TAG_JOULES_PER_FRAME, 3);
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('gpu_text', Pos('gpu_text=MyGPU', C) > 0);
  AssertTrue('gpu_stats', Pos('gpu_stats', C) > 0);
  AssertTrue('gpu_color hex', Pos('gpu_color=332211', C) > 0);
  AssertTrue('gpu_load_change', Pos('gpu_load_change', C) > 0);
  AssertTrue('gpu_load_color', Pos('gpu_load_color=', C) > 0);
  AssertTrue('vram', Pos('vram', C) > 0);
  AssertTrue('vram_color hex', Pos('vram_color=EFCDAB', C) > 0);
  AssertTrue('gpu_core_clock', Pos('gpu_core_clock', C) > 0);
  AssertTrue('gpu_mem_clock', Pos('gpu_mem_clock', C) > 0);
  AssertTrue('gpu_temp', Pos('gpu_temp', C) > 0);
  AssertTrue('gpu_mem_temp', Pos('gpu_mem_temp', C) > 0);
  AssertTrue('gpu_junction_temp', Pos('gpu_junction_temp', C) > 0);
  AssertTrue('gpu_fan', Pos('gpu_fan', C) > 0);
  AssertTrue('gpu_power', Pos('gpu_power', C) > 0);
  AssertTrue('gpu_power_limit', Pos('gpu_power_limit', C) > 0);
  AssertTrue('gpu_efficiency', Pos('gpu_efficiency', C) > 0);
  AssertTrue('gpu_voltage', Pos('gpu_voltage', C) > 0);
  AssertTrue('throttling_status', Pos('throttling_status', C) > 0);
  AssertTrue('throttling_status_graph', Pos('throttling_status_graph', C) > 0);
  AssertTrue('gpu_name', Pos('gpu_name', C) > 0);
  AssertTrue('vulkan_driver', Pos('vulkan_driver', C) > 0);
  AssertTrue('flip_efficiency (Joules/Frame state)', Pos('flip_efficiency', C) > 0);

  // Reload config into UI and assert controls retain state
  goverlayform.LoadMangoHudConfig;
  AssertEquals('gpunameEdit reloaded', 'MyGPU', goverlayform.gpunameEdit.Text);
  AssertTrue('gpuavgloadCheckBox reloaded', goverlayform.gpuavgloadCheckBox.Checked);
  AssertEquals('gpuColorButton reloaded', TColor($00112233), TColor(goverlayform.gpuColorButton.ButtonColor));
  AssertTrue('gpuloadcolorCheckBox reloaded', goverlayform.gpuloadcolorCheckBox.Checked);
  AssertTrue('vramusageCheckBox reloaded', goverlayform.vramusageCheckBox.Checked);
  AssertEquals('vramColorButton reloaded', TColor($00ABCDEF), TColor(goverlayform.vramColorButton.ButtonColor));
  AssertTrue('gpufreqCheckBox reloaded', goverlayform.gpufreqCheckBox.Checked);
  AssertTrue('gpumemfreqCheckBox reloaded', goverlayform.gpumemfreqCheckBox.Checked);
  AssertTrue('gputempCheckBox reloaded', goverlayform.gputempCheckBox.Checked);
  AssertTrue('gpumemtempCheckBox reloaded', goverlayform.gpumemtempCheckBox.Checked);
  AssertTrue('gpujunctempCheckBox reloaded', goverlayform.gpujunctempCheckBox.Checked);
  AssertTrue('gpufanCheckBox reloaded', goverlayform.gpufanCheckBox.Checked);
  AssertTrue('gpupowerCheckBox reloaded', goverlayform.gpupowerCheckBox.Checked);
  AssertTrue('gpupowerlimitCheckBox reloaded', goverlayform.gpupowerlimitCheckBox.Checked);
  AssertTrue('gpuefficiencyCheckBox reloaded', goverlayform.gpuefficiencyCheckBox.Checked);
  AssertTrue('gpuvoltageCheckBox reloaded', goverlayform.gpuvoltageCheckBox.Checked);
  AssertTrue('gputhrottlingCheckBox reloaded', goverlayform.gputhrottlingCheckBox.Checked);
  AssertTrue('gputhrottlinggraphCheckBox reloaded', goverlayform.gputhrottlinggraphCheckBox.Checked);
  AssertTrue('gpumodelCheckBox reloaded', goverlayform.gpumodelCheckBox.Checked);
  AssertTrue('vulkandriverCheckBox reloaded', goverlayform.vulkandriverCheckBox.Checked);
  AssertEquals('gpuframesjouleBitBtn reloaded', TAG_JOULES_PER_FRAME, goverlayform.gpuframesjouleBitBtn.Tag);

  // Saving straight after the reload must still produce the same option: the
  // control being back in position is only half of it, the writer has to see
  // that position too.
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('flip_efficiency survives reload and save', Pos('flip_efficiency', C) > 0);

  // Reverse
  goverlayform.gpuavgloadCheckBox.Checked := False;
  goverlayform.vramusageCheckBox.Checked := False;
  goverlayform.gputempCheckBox.Checked := False;
  CycleBtnUntilTag(goverlayform.gpuframesjouleBitBtn, TAG_FRAMES_PER_JOULE, 3);
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('gpu_stats gone', Pos('gpu_stats', C) = 0);
  AssertTrue('vram line gone', Pos(#10'vram'#10, C) = 0);
  AssertTrue('vram_color gone', Pos('vram_color', C) = 0);
  AssertTrue('gpu_temp gone', Pos('gpu_temp', C) = 0);
  AssertTrue('flip_efficiency gone', Pos('flip_efficiency', C) = 0);
end;

procedure TGoverlayGuiTests.TestMetricsIconButtonsPaletteAfterToggle;
var
  Expected: TColor;
  Btns: array[0..2] of TBitBtn;
  i: Integer;
begin
  NavigateMangoHud;
  goverlayform.goverlayPageControl.ActivePage := goverlayform.metricsTabSheet;
  Application.ProcessMessages;

  Btns[0] := goverlayform.gpuframesjouleBitBtn;
  Btns[1] := goverlayform.cpuframesjouleBitBtn;
  Btns[2] := goverlayform.coreloadtypeBitBtn;

  // Toggling changes caption/icon; palette text colour must stay in sync with the theme.
  goverlayform.gpuframesjouleBitBtn.OnClick(goverlayform.gpuframesjouleBitBtn);
  goverlayform.coreloadtypeBitBtn.OnClick(goverlayform.coreloadtypeBitBtn);

  if CurrentTheme = tmLight then
    Expected := ColorToRGB(LightTextColor)
  else
    Expected := ColorToRGB(DarkTextColor);

  for i := Low(Btns) to High(Btns) do
    AssertEquals('ButtonText palette synced after toggle: ' + Btns[i].Name,
      Integer(Expected), Integer(GetBitBtnButtonTextColor(Btns[i])));
end;

procedure TGoverlayGuiTests.TestMangoMetricsCpuTab;
var
  C: string;
begin
  NavigateMangoHud;
  goverlayform.goverlayPageControl.ActivePage := goverlayform.metricsTabSheet;

  goverlayform.cpunameEdit.Text := 'MyCPU';
  goverlayform.cpuavgloadCheckBox.Checked := True;
  goverlayform.cpuColorButton.ButtonColor := $000000FF;
  goverlayform.cpuloadcoreCheckBox.Checked := True;
  CycleBtnUntilImage(goverlayform.coreloadtypeBitBtn, IMG_CORELOAD_GRAPH, 4);
  goverlayform.cpuloadcolorCheckBox.Checked := True;
  goverlayform.cpufreqCheckBox.Checked := True;
  goverlayform.cputempCheckBox.Checked := True;
  goverlayform.cpupowerCheckBox.Checked := True;
  goverlayform.cpuefficiencyCheckBox.Checked := True;
  goverlayform.cpucoretypeCheckBox.Checked := True;
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('cpu_text', Pos('cpu_text=MyCPU', C) > 0);
  AssertTrue('cpu_stats', Pos('cpu_stats', C) > 0);
  AssertTrue('cpu_color hex', Pos('cpu_color=FF0000', C) > 0);
  AssertTrue('core_load', Pos('core_load', C) > 0);
  AssertTrue('core_bars (Graph state)', Pos('core_bars', C) > 0);
  AssertTrue('cpu_load_change', Pos('cpu_load_change', C) > 0);
  AssertTrue('cpu_load_color', Pos('cpu_load_color=', C) > 0);
  AssertTrue('cpu_mhz', Pos('cpu_mhz', C) > 0);
  AssertTrue('cpu_temp', Pos('cpu_temp', C) > 0);
  AssertTrue('cpu_power', Pos('cpu_power', C) > 0);
  AssertTrue('cpu_efficiency', Pos('cpu_efficiency', C) > 0);
  AssertTrue('core_type', Pos('core_type', C) > 0);

  // Reload config into UI and assert controls retain state
  goverlayform.LoadMangoHudConfig;
  AssertEquals('cpunameEdit reloaded', 'MyCPU', goverlayform.cpunameEdit.Text);
  AssertTrue('cpuavgloadCheckBox reloaded', goverlayform.cpuavgloadCheckBox.Checked);
  AssertEquals('cpuColorButton reloaded', TColor($000000FF), TColor(goverlayform.cpuColorButton.ButtonColor));
  AssertTrue('cpuloadcoreCheckBox reloaded', goverlayform.cpuloadcoreCheckBox.Checked);
  AssertEquals('coreloadtypeBitBtn reloaded', IMG_CORELOAD_GRAPH, goverlayform.coreloadtypeBitBtn.ImageIndex);
  AssertTrue('cpuloadcolorCheckBox reloaded', goverlayform.cpuloadcolorCheckBox.Checked);
  AssertTrue('cpufreqCheckBox reloaded', goverlayform.cpufreqCheckBox.Checked);
  AssertTrue('cputempCheckBox reloaded', goverlayform.cputempCheckBox.Checked);
  AssertTrue('cpupowerCheckBox reloaded', goverlayform.cpupowerCheckBox.Checked);
  AssertTrue('cpuefficiencyCheckBox reloaded', goverlayform.cpuefficiencyCheckBox.Checked);
  AssertTrue('cpucoretypeCheckBox reloaded', goverlayform.cpucoretypeCheckBox.Checked);

  // Saving straight after the reload must still produce the same option.
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('core_bars survives reload and save', Pos('core_bars', C) > 0);

  // Reverse
  goverlayform.cpuloadcoreCheckBox.Checked := False;
  goverlayform.cpufreqCheckBox.Checked := False;
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('core_load gone', Pos('core_load', C) = 0);
  AssertTrue('cpu_mhz gone', Pos('cpu_mhz', C) = 0);
end;

procedure TGoverlayGuiTests.TestMangoMetricsMemIoTab;
var
  C: string;
begin
  NavigateMangoHud;
  goverlayform.goverlayPageControl.ActivePage := goverlayform.metricsTabSheet;

  goverlayform.diskioCheckBox.Checked := True;
  goverlayform.iordrwColorButton.ButtonColor := $0010FF10;
  goverlayform.swapusageCheckBox.Checked := True;
  goverlayform.ramusageCheckBox.Checked := True;
  goverlayform.ramColorButton.ButtonColor := $00FF10FF;
  goverlayform.ramtempCheckBox.Checked := True;
  goverlayform.procmemCheckBox.Checked := True;
  goverlayform.procvramCheckBox.Checked := True;
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('io_read', Pos('io_read', C) > 0);
  AssertTrue('io_write', Pos('io_write', C) > 0);
  AssertTrue('io_color hex', Pos('io_color=10FF10', C) > 0);
  AssertTrue('swap', Pos('swap', C) > 0);
  AssertTrue('ram', Pos('ram', C) > 0);
  AssertTrue('ram_color hex', Pos('ram_color=FF10FF', C) > 0);
  AssertTrue('ram_temp', Pos('ram_temp', C) > 0);
  AssertTrue('procmem', Pos('procmem', C) > 0);
  AssertTrue('proc_vram', Pos('proc_vram', C) > 0);

  // Reload config into UI and assert controls retain state
  goverlayform.LoadMangoHudConfig;
  AssertTrue('diskioCheckBox reloaded', goverlayform.diskioCheckBox.Checked);
  AssertEquals('iordrwColorButton reloaded', TColor($0010FF10), TColor(goverlayform.iordrwColorButton.ButtonColor));
  AssertTrue('swapusageCheckBox reloaded', goverlayform.swapusageCheckBox.Checked);
  AssertTrue('ramusageCheckBox reloaded', goverlayform.ramusageCheckBox.Checked);
  AssertEquals('ramColorButton reloaded', TColor($00FF10FF), TColor(goverlayform.ramColorButton.ButtonColor));
  AssertTrue('ramtempCheckBox reloaded', goverlayform.ramtempCheckBox.Checked);
  AssertTrue('procmemCheckBox reloaded', goverlayform.procmemCheckBox.Checked);
  AssertTrue('procvramCheckBox reloaded', goverlayform.procvramCheckBox.Checked);

  // Reverse
  goverlayform.diskioCheckBox.Checked := False;
  goverlayform.ramusageCheckBox.Checked := False;
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('io_read gone', Pos('io_read', C) = 0);
  AssertTrue('ram line gone', Pos(#10'ram'#10, C) = 0);
end;

procedure TGoverlayGuiTests.TestMangoMetricsOtherTab;
var
  C: string;
begin
  NavigateMangoHud;
  goverlayform.goverlayPageControl.ActivePage := goverlayform.metricsTabSheet;

  goverlayform.batteryCheckBox.Checked := True;
  goverlayform.batteryColorButton.ButtonColor := $00333333;
  goverlayform.batterywattCheckBox.Checked := True;
  goverlayform.batterytimeCheckBox.Checked := True;
  goverlayform.deviceCheckBox.Checked := True;
  goverlayform.fpsCheckBox.Checked := True;
  goverlayform.fpsavgCheckBox.Checked := True;
  CycleBtnUntilImage(goverlayform.fpsavgBitBtn, IMG_FPSAVG_1PCT_LOW, 4);
  goverlayform.frametimegraphCheckBox.Checked := True;
  goverlayform.frametimegraphColorButton.ButtonColor := $00444444;
  CycleBtnUntilImage(goverlayform.frametimetypeBitBtn, IMG_FRAMETIME_HISTOGRAM, 4);
  goverlayform.framecountCheckBox.Checked := True;
  goverlayform.engineversionCheckBox.Checked := True;
  goverlayform.engineColorButton.ButtonColor := $00555555;
  goverlayform.engineshortCheckBox.Checked := True;
  goverlayform.archCheckBox.Checked := True;
  goverlayform.wineCheckBox.Checked := True;
  goverlayform.wineColorButton.ButtonColor := $00666666;
  goverlayform.winesyncCheckBox.Checked := True;
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('battery', Pos('battery', C) > 0);
  AssertTrue('battery_color hex', Pos('battery_color=333333', C) > 0);
  AssertTrue('battery_watt', Pos('battery_watt', C) > 0);
  AssertTrue('battery_time', Pos('battery_time', C) > 0);
  AssertTrue('device_battery=gamepad', Pos('device_battery=gamepad', C) > 0);
  AssertTrue('device_battery_icon', Pos('device_battery_icon', C) > 0);
  AssertTrue('fps', Pos('fps', C) > 0);
  AssertTrue('fps_metrics 1% low', Pos('fps_metrics=avg,0.01', C) > 0);
  AssertTrue('frame_timing', Pos('frame_timing', C) > 0);
  AssertTrue('frametime_color hex', Pos('frametime_color=444444', C) > 0);
  AssertTrue('histogram', Pos('histogram', C) > 0);
  AssertTrue('frame_count', Pos('frame_count', C) > 0);
  AssertTrue('engine_version', Pos('engine_version', C) > 0);
  AssertTrue('engine_color hex (always written)', Pos('engine_color=555555', C) > 0);
  AssertTrue('engine_short_names', Pos('engine_short_names', C) > 0);
  AssertTrue('arch', Pos('arch', C) > 0);
  AssertTrue('wine', Pos('wine', C) > 0);
  AssertTrue('wine_color hex', Pos('wine_color=666666', C) > 0);
  AssertTrue('winesync', Pos('winesync', C) > 0);

  // Reload config into UI and assert controls retain state
  goverlayform.LoadMangoHudConfig;
  AssertTrue('batteryCheckBox reloaded', goverlayform.batteryCheckBox.Checked);
  AssertEquals('batteryColorButton reloaded', TColor($00333333), TColor(goverlayform.batteryColorButton.ButtonColor));
  AssertTrue('batterywattCheckBox reloaded', goverlayform.batterywattCheckBox.Checked);
  AssertTrue('batterytimeCheckBox reloaded', goverlayform.batterytimeCheckBox.Checked);
  AssertTrue('deviceCheckBox reloaded', goverlayform.deviceCheckBox.Checked);
  AssertTrue('fpsCheckBox reloaded', goverlayform.fpsCheckBox.Checked);
  AssertTrue('fpsavgCheckBox reloaded', goverlayform.fpsavgCheckBox.Checked);
  AssertTrue('frametimegraphCheckBox reloaded', goverlayform.frametimegraphCheckBox.Checked);
  AssertEquals('frametimegraphColorButton reloaded', TColor($00444444), TColor(goverlayform.frametimegraphColorButton.ButtonColor));
  AssertEquals('frametimetypeBitBtn reloaded', IMG_FRAMETIME_HISTOGRAM, goverlayform.frametimetypeBitBtn.ImageIndex);
  AssertTrue('framecountCheckBox reloaded', goverlayform.framecountCheckBox.Checked);
  AssertTrue('engineversionCheckBox reloaded', goverlayform.engineversionCheckBox.Checked);
  AssertEquals('engineColorButton reloaded', TColor($00555555), TColor(goverlayform.engineColorButton.ButtonColor));
  AssertTrue('engineshortCheckBox reloaded', goverlayform.engineshortCheckBox.Checked);
  AssertTrue('archCheckBox reloaded', goverlayform.archCheckBox.Checked);
  AssertTrue('wineCheckBox reloaded', goverlayform.wineCheckBox.Checked);
  AssertEquals('wineColorButton reloaded', TColor($00666666), TColor(goverlayform.wineColorButton.ButtonColor));
  AssertTrue('winesyncCheckBox reloaded', goverlayform.winesyncCheckBox.Checked);

  // Saving straight after the reload must still produce the same options.
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('fps_metrics 1% low survives reload and save', Pos('fps_metrics=avg,0.01', C) > 0);
  AssertTrue('histogram survives reload and save', Pos('histogram', C) > 0);

  // Reverse: 0.1% low variant writes the other fps_metrics form
  CycleBtnUntilImage(goverlayform.fpsavgBitBtn, IMG_FPSAVG_01PCT_LOW, 4);
  goverlayform.fpsCheckBox.Checked := False;
  goverlayform.wineCheckBox.Checked := False;
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('fps_metrics 0.1% low variant', Pos('fps_metrics=avg,0.001', C) > 0);
  AssertTrue('fps line gone', Pos(#10'fps'#10, C) = 0);
  AssertTrue('wine line gone', Pos(#10'wine'#10, C) = 0);
end;

procedure TGoverlayGuiTests.TestMangoPerformanceTab;
var
  C: string;
begin
  NavigateMangoHud;
  goverlayform.goverlayPageControl.ActivePage := goverlayform.performanceTabSheet;

  goverlayform.showfpslimCheckBox.Checked := True;
  goverlayform.fpslimmetComboBox.ItemIndex := 1; // early
  goverlayform.fpslimtoggleComboBox.Text := 'Home';
  goverlayform.FFpsLimitEdit.Text := '120';
  goverlayform.resolutionCheckBox.Checked := True;
  goverlayform.refreshrateCheckBox.Checked := True;
  goverlayform.fcatCheckBox.Checked := True;
  goverlayform.fexstatsCheckBox.Checked := True;
  goverlayform.fsrCheckBox.Checked := True;
  goverlayform.hdrCheckBox.Checked := True;
  goverlayform.vpsCheckBox.Checked := True;
  goverlayform.fahrenheitCheckBox.Checked := True;
  goverlayform.gamemodestatusCheckBox.Checked := True;
  goverlayform.vkbasaltstatusCheckBox.Checked := True;
  goverlayform.vsyncComboBox.ItemIndex := 2;
  goverlayform.glvsyncComboBox.ItemIndex := 2; // literal 'n'
  goverlayform.filterRadioGroup.ItemIndex := 1; // bicubic
  goverlayform.afTrackBar.Position := 4;
  goverlayform.mipmapTrackBar.Position := 2;
  goverlayform.fpscolorCheckBox.Checked := True;
  goverlayform.fpscolor2SpinEdit.Value := 45;
  goverlayform.fpscolor3SpinEdit.Value := 90;
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('show_fps_limit', Pos('show_fps_limit', C) > 0);
  AssertTrue('fps_limit_method=early', Pos('fps_limit_method=early', C) > 0);
  AssertTrue('toggle_fps_limit=Home', Pos('toggle_fps_limit=Home', C) > 0);
  AssertTrue('fps_limit=120', Pos('fps_limit=120', C) > 0);
  AssertTrue('resolution', Pos('resolution', C) > 0);
  AssertTrue('refresh_rate', Pos('refresh_rate', C) > 0);
  AssertTrue('fcat', Pos('fcat', C) > 0);
  AssertTrue('fex_stats', Pos('fex_stats', C) > 0);
  AssertTrue('fsr', Pos('fsr', C) > 0);
  AssertTrue('hdr', Pos('hdr', C) > 0);
  AssertTrue('present_mode', Pos('present_mode', C) > 0);
  AssertTrue('temp_fahrenheit', Pos('temp_fahrenheit', C) > 0);
  AssertTrue('gamemode', Pos('gamemode', C) > 0);
  AssertTrue('vkbasalt', Pos('vkbasalt', C) > 0);
  AssertTrue('vsync=2', Pos('vsync=2', C) > 0);
  AssertTrue('gl_vsync=n literal', Pos('gl_vsync=n', C) > 0);
  AssertTrue('bicubic', Pos('bicubic', C) > 0);
  AssertTrue('af=4', Pos('af=4', C) > 0);
  AssertTrue('picmip=2', Pos('picmip=2', C) > 0);
  AssertTrue('fps_color_change', Pos('fps_color_change', C) > 0);
  // Custom FPS color thresholds are preserved independently from fps limit edit
  AssertTrue('fps_value=45,90', Pos('fps_value=45,90', C) > 0);

  // Reload config into UI and assert controls retain state
  goverlayform.LoadMangoHudConfig;
  AssertTrue('showfpslimCheckBox reloaded', goverlayform.showfpslimCheckBox.Checked);
  AssertEquals('fpslimmetComboBox reloaded', 1, goverlayform.fpslimmetComboBox.ItemIndex);
  AssertEquals('fpslimtoggleComboBox reloaded', 'Home', goverlayform.fpslimtoggleComboBox.Text);
  AssertEquals('FFpsLimitEdit reloaded', '120', goverlayform.FFpsLimitEdit.Text);
  AssertTrue('resolutionCheckBox reloaded', goverlayform.resolutionCheckBox.Checked);
  AssertTrue('refreshrateCheckBox reloaded', goverlayform.refreshrateCheckBox.Checked);
  AssertTrue('fcatCheckBox reloaded', goverlayform.fcatCheckBox.Checked);
  AssertTrue('fexstatsCheckBox reloaded', goverlayform.fexstatsCheckBox.Checked);
  AssertTrue('fsrCheckBox reloaded', goverlayform.fsrCheckBox.Checked);
  AssertTrue('hdrCheckBox reloaded', goverlayform.hdrCheckBox.Checked);
  AssertTrue('vpsCheckBox reloaded', goverlayform.vpsCheckBox.Checked);
  AssertTrue('fahrenheitCheckBox reloaded', goverlayform.fahrenheitCheckBox.Checked);
  AssertTrue('gamemodestatusCheckBox reloaded', goverlayform.gamemodestatusCheckBox.Checked);
  AssertTrue('vkbasaltstatusCheckBox reloaded', goverlayform.vkbasaltstatusCheckBox.Checked);
  AssertEquals('vsyncComboBox reloaded', 2, goverlayform.vsyncComboBox.ItemIndex);
  AssertEquals('glvsyncComboBox reloaded', 2, goverlayform.glvsyncComboBox.ItemIndex);
  AssertTrue('vsyncComboBox hint corrected 0=Adaptive', Pos('0 = Adaptive', goverlayform.vsyncComboBox.Hint) > 0);
  AssertTrue('vsyncComboBox hint corrected 1=Off', Pos('1 = Off', goverlayform.vsyncComboBox.Hint) > 0);
  AssertTrue('vsyncComboBox hint corrected 3=On', Pos('3 = On', goverlayform.vsyncComboBox.Hint) > 0);
  AssertEquals('filterRadioGroup reloaded', 1, goverlayform.filterRadioGroup.ItemIndex);
  AssertEquals('afTrackBar reloaded', 4, goverlayform.afTrackBar.Position);
  AssertEquals('mipmapTrackBar reloaded', 2, goverlayform.mipmapTrackBar.Position);
  AssertTrue('fpscolorCheckBox reloaded', goverlayform.fpscolorCheckBox.Checked);
  AssertEquals('fpscolor2SpinEdit reloaded', 45, goverlayform.fpscolor2SpinEdit.Value);
  AssertEquals('fpscolor3SpinEdit reloaded', 90, goverlayform.fpscolor3SpinEdit.Value);
  AssertEquals('fpscolor2SpinEdit Increment is 1', 1, goverlayform.fpscolor2SpinEdit.Increment);
  AssertEquals('fpscolor3SpinEdit Increment is 1', 1, goverlayform.fpscolor3SpinEdit.Increment);

  // Reverse
  goverlayform.fpslimmetComboBox.ItemIndex := 0; // late
  goverlayform.FFpsLimitEdit.Text := '';
  goverlayform.filterRadioGroup.ItemIndex := 3; // retro
  goverlayform.afTrackBar.Position := 0;
  goverlayform.fsrCheckBox.Checked := False;
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('fps_limit_method=late', Pos('fps_limit_method=late', C) > 0);
  AssertTrue('fps_limit=0 fallback', Pos('fps_limit=0', C) > 0);
  AssertTrue('retro', Pos('retro', C) > 0);
  AssertTrue('bicubic gone', Pos('bicubic', C) = 0);
  AssertTrue('af gone at 0', Pos('af=', C) = 0);
  AssertTrue('fsr line gone', Pos(#10'fsr'#10, C) = 0);
end;

procedure TGoverlayGuiTests.TestMangoExtrasTab;
var
  C: string;
begin
  NavigateMangoHud;
  goverlayform.goverlayPageControl.ActivePage := goverlayform.extrasTabSheet;

  goverlayform.distroinfoCheckBox.Checked := True;
  goverlayform.displayserverCheckBox.Checked := True;
  goverlayform.timeCheckBox.Checked := True;
  goverlayform.hudversionCheckBox.Checked := True;
  goverlayform.mediaCheckBox.Checked := True;
  goverlayform.mediaColorButton.ButtonColor := $00777777;
  goverlayform.networkCheckBox.Checked := True;
  if goverlayform.networkComboBox.Items.Count > 0 then
    goverlayform.networkComboBox.ItemIndex := 0;
  goverlayform.logfolderEdit.Text := '/tmp/testlogs';
  goverlayform.durationTrackBar.Position := 10;
  goverlayform.delayTrackBar.Position := 5;
  goverlayform.intervalTrackBar.Position := 100;
  goverlayform.logtoggleComboBox.Text := 'Shift_L+F10';
  goverlayform.versioningCheckBox.Checked := True;
  goverlayform.autouploadCheckBox.Checked := True;
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('distro custom_text', Pos('custom_text=-', C) > 0);
  AssertTrue('distro exec uname', Pos('exec=uname -r', C) > 0);
  AssertTrue('display_server', Pos('display_server', C) > 0);
  AssertTrue('time', Pos('time', C) > 0);
  AssertTrue('time_no_label', Pos('time_no_label', C) > 0);
  AssertTrue('version# literal', Pos('version#', C) > 0);
  AssertTrue('media_player', Pos('media_player', C) > 0);
  AssertTrue('media_player_color hex', Pos('media_player_color=777777', C) > 0);
  if goverlayform.networkComboBox.Items.Count > 0 then
    AssertTrue('network=<iface>', Pos('network=', C) > 0);
  AssertTrue('output_folder', Pos('output_folder=/tmp/testlogs', C) > 0);
  AssertTrue('log_duration=10', Pos('log_duration=10', C) > 0);
  AssertTrue('autostart_log=5', Pos('autostart_log=5', C) > 0);
  AssertTrue('log_interval=100', Pos('log_interval=100', C) > 0);
  AssertTrue('toggle_logging key', Pos('toggle_logging=Shift_L+F10', C) > 0);
  AssertTrue('log_versioning', Pos('log_versioning', C) > 0);
  AssertTrue('upload_logs', Pos('upload_logs', C) > 0);

  // Reload config into UI and assert controls retain state
  goverlayform.LoadMangoHudConfig;
  AssertTrue('distroinfoCheckBox reloaded', goverlayform.distroinfoCheckBox.Checked);
  AssertTrue('displayserverCheckBox reloaded', goverlayform.displayserverCheckBox.Checked);
  AssertTrue('timeCheckBox reloaded', goverlayform.timeCheckBox.Checked);
  AssertTrue('hudversionCheckBox reloaded', goverlayform.hudversionCheckBox.Checked);
  AssertTrue('mediaCheckBox reloaded', goverlayform.mediaCheckBox.Checked);
  AssertEquals('mediaColorButton reloaded', TColor($00777777), TColor(goverlayform.mediaColorButton.ButtonColor));
  if goverlayform.networkComboBox.Items.Count > 0 then
    AssertTrue('networkCheckBox reloaded', goverlayform.networkCheckBox.Checked);
  AssertEquals('logfolderEdit reloaded', '/tmp/testlogs', goverlayform.logfolderEdit.Text);
  AssertEquals('durationTrackBar reloaded', 10, goverlayform.durationTrackBar.Position);
  AssertEquals('delayTrackBar reloaded', 5, goverlayform.delayTrackBar.Position);
  AssertEquals('intervalTrackBar reloaded', 100, goverlayform.intervalTrackBar.Position);
  AssertEquals('logtoggleComboBox reloaded', 'Shift_L+F10', goverlayform.logtoggleComboBox.Text);
  AssertEquals('logtoggleLabel caption is Logging toggle', 'Logging toggle', goverlayform.logtoggleLabel.Caption);
  AssertEquals('customcommandEdit left is aligned with card margin', 11, goverlayform.customcommandEdit.Left);
  AssertFalse('autouploadCheckBox is hidden', goverlayform.autouploadCheckBox.Visible);
  AssertFalse('versioningCheckBox is hidden', goverlayform.versioningCheckBox.Visible);
  AssertTrue('versioningCheckBox reloaded', goverlayform.versioningCheckBox.Checked);
  AssertTrue('autouploadCheckBox reloaded', goverlayform.autouploadCheckBox.Checked);

  // Reverse
  goverlayform.timeCheckBox.Checked := False;
  goverlayform.mediaCheckBox.Checked := False;
  goverlayform.durationTrackBar.Position := 0;
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('time line gone', Pos(#10'time'#10, C) = 0);
  AssertTrue('media_player gone', Pos('media_player', C) = 0);
  AssertTrue('log_duration gone at 0', Pos('log_duration=', C) = 0);
end;

procedure TGoverlayGuiTests.TestMangoGlobalSideEffects;
var
  C: string;
begin
  NavigateMangoHud;
  SaveMango;
  C := ReadFileText(MangoConfPath);
  // Blacklist line auto-created with defaults when missing
  AssertTrue('blacklist line present', Pos('blacklist=', C) > 0);
  AssertTrue('blacklist contains zenity default', Pos('zenity', C) > 0);
  // bgmod.conf side-effects (same writer)
  AssertEquals('GOVERLAY_MANGOHUD flag', '1', ReadBgmodConf('Config', 'GOVERLAY_MANGOHUD'));
  AssertTrue('MANGOHUD_CONFIGFILE env points at conf',
    Pos('MangoHud.conf', ReadBgmodConf('Env', 'MANGOHUD_CONFIGFILE')) > 0);
end;

procedure TGoverlayGuiTests.TestMangoSettingsPersistence;
var
  C: string;
begin
  NavigateMangoHud;

  // 1. Vulkan & OpenGL VSYNC = Unset (index 4)
  goverlayform.vsyncComboBox.ItemIndex := 4; // Unset
  goverlayform.glvsyncComboBox.ItemIndex := 4; // Unset

  // 2. FPS Colors
  goverlayform.fpscolorCheckBox.Checked := True;
  goverlayform.fpscolor1ColorButton.ButtonColor := $000000FF; // Red
  goverlayform.fpscolor2ColorButton.ButtonColor := $0000FFFF; // Yellow
  goverlayform.fpscolor3ColorButton.ButtonColor := $0000FF00; // Green
  goverlayform.fpscolor2SpinEdit.Value := 50;
  goverlayform.fpscolor3SpinEdit.Value := 100;

  // 3. GPU Load Colors
  goverlayform.gpuloadcolorCheckBox.Checked := True;
  goverlayform.gpuload1ColorButton.ButtonColor := $0000FF00; // Green
  goverlayform.gpuload2ColorButton.ButtonColor := $0000FFFF; // Yellow
  goverlayform.gpuload3ColorButton.ButtonColor := $000000FF; // Red

  // 4. CPU Load Colors
  goverlayform.cpuloadcolorCheckBox.Checked := True;
  goverlayform.cpuload1ColorButton.ButtonColor := $0000FF00; // Green
  goverlayform.cpuload2ColorButton.ButtonColor := $0000FFFF; // Yellow
  goverlayform.cpuload3ColorButton.ButtonColor := $000000FF; // Red

  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertEquals('gl_vsync omitted when Unset', 0, Pos('gl_vsync=', C));
  AssertEquals('vsync omitted when Unset', 0, Pos('vsync=', C));
  AssertTrue('fps_color written', Pos('fps_color=', C) > 0);
  AssertTrue('fps_value written', Pos('fps_value=50,100', C) > 0);
  AssertTrue('gpu_load_color written', Pos('gpu_load_color=', C) > 0);
  AssertTrue('cpu_load_color written', Pos('cpu_load_color=', C) > 0);

  // Reload config into UI and assert values are restored rather than resetting to defaults
  goverlayform.LoadMangoHudConfig;
  AssertEquals('glvsyncComboBox Unset index preserved', 4, goverlayform.glvsyncComboBox.ItemIndex);
  AssertEquals('fpscolor1 restored', TColor($000000FF), TColor(goverlayform.fpscolor1ColorButton.ButtonColor));
  AssertEquals('fpscolor2SpinEdit restored', 50, goverlayform.fpscolor2SpinEdit.Value);
  AssertEquals('fpscolor3SpinEdit restored', 100, goverlayform.fpscolor3SpinEdit.Value);
  AssertEquals('gpuload1 restored', TColor($0000FF00), TColor(goverlayform.gpuload1ColorButton.ButtonColor));
  AssertEquals('cpuload1 restored', TColor($0000FF00), TColor(goverlayform.cpuload1ColorButton.ButtonColor));
end;

procedure TGoverlayGuiTests.TestIssue363MangoHudColorsAndOptionsLoadResilience;
var
  F: TextFile;
begin
  NavigateMangoHud;
  ForceDirectories(ExtractFilePath(MangoConfPath));

  // Write a MangoHud config with '#'-prefixed hex colors, a corrupted line, and subsequent vsync settings
  AssignFile(F, MangoConfPath);
  Rewrite(F);
  WriteLn(F, 'fps_color=#FF0000,#FFFF00,#00FF00');
  WriteLn(F, 'fps_value=45,90');
  WriteLn(F, 'gpu_load_color=#FFFFFF,#FFAA7F,#CC0000');
  WriteLn(F, 'cpu_load_color=#30BEF0,#FFAA7F,#CC0000');
  WriteLn(F, 'corrupted_line_with_no_value_and_invalid_syntax:::');
  WriteLn(F, 'gl_vsync=1');
  WriteLn(F, 'vsync=1');
  WriteLn(F, 'text_color=#FFFFFF');
  CloseFile(F);

  // Reload config
  goverlayform.LoadMangoHudConfig;

  // 1. Assert #-prefixed hex colors are parsed correctly without exception
  AssertEquals('Issue 363: fpscolor1 loaded from #FF0000', TColor(clRed), TColor(goverlayform.fpscolor1ColorButton.ButtonColor));
  AssertEquals('Issue 363: fpscolor2 loaded from #FFFF00', TColor(clYellow), TColor(goverlayform.fpscolor2ColorButton.ButtonColor));
  AssertEquals('Issue 363: fpscolor3 loaded from #00FF00', TColor(clLime), TColor(goverlayform.fpscolor3ColorButton.ButtonColor));

  AssertEquals('Issue 363: fpscolor2SpinEdit threshold loaded', 45, goverlayform.fpscolor2SpinEdit.Value);
  AssertEquals('Issue 363: fpscolor3SpinEdit threshold loaded', 90, goverlayform.fpscolor3SpinEdit.Value);

  AssertEquals('Issue 363: gpuload1 loaded from #FFFFFF', TColor(clWhite), TColor(goverlayform.gpuload1ColorButton.ButtonColor));
  AssertEquals('Issue 363: gpuload2 loaded from #FFAB7F', TColor(8366847), TColor(goverlayform.gpuload2ColorButton.ButtonColor));
  AssertEquals('Issue 363: gpuload3 loaded from #CC0000', TColor(204), TColor(goverlayform.gpuload3ColorButton.ButtonColor));

  AssertEquals('Issue 363: cpuload1 loaded from #30BEF0', TColor($00F0BE30), TColor(goverlayform.cpuload1ColorButton.ButtonColor));

  // 2. Assert malformed line does not abort subsequent key loading (gl_vsync, vsync, text_color)
  AssertEquals('Issue 363: glvsyncComboBox loaded after malformed line', 3, goverlayform.glvsyncComboBox.ItemIndex);
  AssertEquals('Issue 363: vsyncComboBox loaded after malformed line', 1, goverlayform.vsyncComboBox.ItemIndex);
  AssertEquals('Issue 363: fontColorButton loaded after malformed line', TColor(clWhite), TColor(goverlayform.fontColorButton.ButtonColor));
end;

procedure TGoverlayGuiTests.TestTabSwitchingPersistence;
begin
  NavigateMangoHud;

  // Set non-default custom settings in MangoHud
  goverlayform.hudtitleEdit.Text := 'TabSwitchTest';
  goverlayform.glvsyncComboBox.ItemIndex := 4; // Unset
  goverlayform.fpscolorCheckBox.Checked := True;
  goverlayform.fpscolor1ColorButton.ButtonColor := $00112233;
  SaveMango;

  // Navigate away to OptiScaler tab (triggers sidebar tab click)
  NavigateOptiScalerTab;
  AssertTrue('OptiScaler tab active', goverlayform.goverlayPageControl.ActivePage = goverlayform.optiscalerTabSheet);

  // Navigate back to MangoHud tab (triggers sidebar tab click which calls LoadMangoHudConfig)
  NavigateMangoHud;

  // Assert controls retained saved state after tab navigation
  AssertEquals('hudtitleEdit persisted across tab switch', 'TabSwitchTest', goverlayform.hudtitleEdit.Text);
  AssertEquals('glvsyncComboBox persisted across tab switch', 4, goverlayform.glvsyncComboBox.ItemIndex);
  AssertEquals('fpscolor1 persisted across tab switch', TColor($00112233), TColor(goverlayform.fpscolor1ColorButton.ButtonColor));
end;

procedure TGoverlayGuiTests.TestVkBasaltRoundTrip;
var
  ConfPath, Content: string;
begin
  NavigateVkBasaltTab;
  ConfPath := IsolatedHome + '/.config/vkBasalt/vkBasalt.conf';

  goverlayform.casTrackBar.Position := 8;
  goverlayform.fxaaTrackBar.Position := 4;
  goverlayform.smaaTrackBar.Position := 2;
  goverlayform.dlsTrackBar.Position := 6;
  goverlayform.vkbtogglekeyCombobox.Text := 'Home';

  goverlayform.saveBitBtn.OnClick(goverlayform.saveBitBtn);
  Content := ReadFileText(ConfPath);

  // Assert single-instance effects line and absence of bogus path mappings
  AssertTrue('effects line contains all 4 built-in effects exactly once',
    Pos('effects = cas:fxaa:smaa:dls' + LineEnding, Content) > 0);
  AssertFalse('no cas path mapping', Pos('cas =', Content) > 0);
  AssertFalse('no dls path mapping', Pos('dls =', Content) > 0);
  AssertFalse('no fxaa path mapping', Pos('fxaa =', Content) > 0);
  AssertFalse('no smaa path mapping', Pos('smaa =', Content) > 0);

  // Reload config into UI and assert controls retain state
  goverlayform.LoadVkBasaltConfig;
  AssertEquals('casTrackBar reloaded', 8, goverlayform.casTrackBar.Position);
  AssertEquals('dlsTrackBar reloaded', 6, goverlayform.dlsTrackBar.Position);
  AssertEquals('fxaaTrackBar reloaded', 4, goverlayform.fxaaTrackBar.Position);
  AssertEquals('smaaTrackBar reloaded', 2, goverlayform.smaaTrackBar.Position);
  AssertEquals('vkbtogglekeyCombobox reloaded', 'Home', goverlayform.vkbtogglekeyCombobox.Text);
end;

procedure TGoverlayGuiTests.TestVkSumiRoundTrip;
begin
  NavigateVkSumiTab;
  goverlayform.FVsTrackbars[0].Position := 80;
  goverlayform.FVsTrackbars[1].Position := 120;

  goverlayform.saveBitBtn.OnClick(goverlayform.saveBitBtn);

  // Reload config into UI and assert trackbars retain state
  goverlayform.LoadVkSumiConfig;
  AssertEquals('FVsTrackbars[0] brightness reloaded', 80, goverlayform.FVsTrackbars[0].Position);
  AssertEquals('FVsTrackbars[1] contrast reloaded', 120, goverlayform.FVsTrackbars[1].Position);
end;

procedure TGoverlayGuiTests.NavigateTweaksTab;
begin
  AssertTrue('tweaksLabel.OnClick is bound', Assigned(goverlayform.tweaksLabel.OnClick));
  goverlayform.tweaksLabel.OnClick(goverlayform.tweaksLabel);
end;

procedure TGoverlayGuiTests.TestTweaksTabRoundTrip;
begin
  NavigateTweaksTab;
  AssertTrue('tweaks tab active after click', goverlayform.goverlayPageControl.ActivePage = goverlayform.tweakstabsheet);

  goverlayform.simdeckCheckBox.Checked := True;
  goverlayform.enhdrCheckBox.Checked := True;
  goverlayform.obs_vkcaptureCheckBox.Checked := True;

  goverlayform.saveBitBtn.OnClick(goverlayform.saveBitBtn);

  // Reload config into UI and assert controls retain state
  goverlayform.LoadTweaksFromFGMod;
  AssertTrue('simdeckCheckBox reloaded', goverlayform.simdeckCheckBox.Checked);
  AssertTrue('enhdrCheckBox reloaded', goverlayform.enhdrCheckBox.Checked);
  AssertTrue('obs_vkcaptureCheckBox reloaded', goverlayform.obs_vkcaptureCheckBox.Checked);
end;

procedure TGoverlayGuiTests.TestProtonLowLatencyBundlingTweak;
begin
  NavigateTweaksTab;
  AssertTrue('FProtonVkd3dLowLatencyCheckBox created', Assigned(goverlayform.FProtonVkd3dLowLatencyCheckBox));

  goverlayform.FProtonVkd3dLowLatencyCheckBox.Checked := True;
  goverlayform.saveBitBtn.OnClick(goverlayform.saveBitBtn);

  AssertEquals('PROTON_VKD3D_LOWLATENCY persisted in bgmod.conf', '1', ReadBgmodConf('Env', 'PROTON_VKD3D_LOWLATENCY'));
  AssertEquals('PROTON_DXVK_LOWLATENCY persisted in bgmod.conf', '1', ReadBgmodConf('Env', 'PROTON_DXVK_LOWLATENCY'));

  // Reload config from bgmod.conf into UI and assert state is loaded
  goverlayform.LoadTweaksFromFGMod;
  AssertTrue('FProtonVkd3dLowLatencyCheckBox reloaded as true', goverlayform.FProtonVkd3dLowLatencyCheckBox.Checked);

  // Assert neither variable leaked into custom variables
  AssertEquals('PROTON_DXVK_LOWLATENCY not leaked to custom variables', '', ReadBgmodConf('CustomVariables', 'PROTON_DXVK_LOWLATENCY'));
  AssertEquals('PROTON_VKD3D_LOWLATENCY not leaked to custom variables', '', ReadBgmodConf('CustomVariables', 'PROTON_VKD3D_LOWLATENCY'));

  goverlayform.FProtonVkd3dLowLatencyCheckBox.Checked := False;
  goverlayform.saveBitBtn.OnClick(goverlayform.saveBitBtn);
  AssertEquals('PROTON_VKD3D_LOWLATENCY removed when unchecked', '', ReadBgmodConf('Env', 'PROTON_VKD3D_LOWLATENCY'));
  AssertEquals('PROTON_DXVK_LOWLATENCY removed when unchecked', '', ReadBgmodConf('Env', 'PROTON_DXVK_LOWLATENCY'));
end;

procedure TGoverlayGuiTests.TestProtonLocalShaderCacheTweak;
begin
  NavigateTweaksTab;
  AssertTrue('FProtonLocalShaderCacheCheckBox created', Assigned(goverlayform.FProtonLocalShaderCacheCheckBox));

  goverlayform.FProtonLocalShaderCacheCheckBox.Checked := True;
  goverlayform.saveBitBtn.OnClick(goverlayform.saveBitBtn);

  AssertEquals('PROTON_LOCAL_SHADER_CACHE persisted in bgmod.conf', '1', ReadBgmodConf('Env', 'PROTON_LOCAL_SHADER_CACHE'));

  // Reload config from bgmod.conf into UI and assert state is loaded
  goverlayform.LoadTweaksFromFGMod;
  AssertTrue('FProtonLocalShaderCacheCheckBox reloaded as true', goverlayform.FProtonLocalShaderCacheCheckBox.Checked);

  goverlayform.FProtonLocalShaderCacheCheckBox.Checked := False;
  goverlayform.saveBitBtn.OnClick(goverlayform.saveBitBtn);
  AssertEquals('PROTON_LOCAL_SHADER_CACHE removed when unchecked', '', ReadBgmodConf('Env', 'PROTON_LOCAL_SHADER_CACHE'));
end;

procedure TGoverlayGuiTests.TestProtonDiscordBridgeTweak;
begin
  NavigateTweaksTab;
  AssertTrue('FProtonDiscordBridgeCheckBox created', Assigned(goverlayform.FProtonDiscordBridgeCheckBox));

  goverlayform.FProtonDiscordBridgeCheckBox.Checked := True;
  goverlayform.saveBitBtn.OnClick(goverlayform.saveBitBtn);

  AssertEquals('PROTON_DISCORD_BRIDGE persisted in bgmod.conf', '1', ReadBgmodConf('Env', 'PROTON_DISCORD_BRIDGE'));

  // Reload config from bgmod.conf into UI and assert state is loaded
  goverlayform.LoadTweaksFromFGMod;
  AssertTrue('FProtonDiscordBridgeCheckBox reloaded as true', goverlayform.FProtonDiscordBridgeCheckBox.Checked);

  goverlayform.FProtonDiscordBridgeCheckBox.Checked := False;
  goverlayform.saveBitBtn.OnClick(goverlayform.saveBitBtn);
  AssertEquals('PROTON_DISCORD_BRIDGE removed when unchecked', '', ReadBgmodConf('Env', 'PROTON_DISCORD_BRIDGE'));
end;

procedure TGoverlayGuiTests.TestExperimentalTweaksCard;
var
  i, ExpCount: Integer;
begin
  NavigateTweaksTab;
  AssertTrue('FProtonVkd3dHeapCheckBox created', Assigned(goverlayform.FProtonVkd3dHeapCheckBox));
  AssertTrue('FNvidiaDlssRROverrideCheckBox created', Assigned(goverlayform.FNvidiaDlssRROverrideCheckBox));
  AssertTrue('FVkd3dRtasSizeMultCheckBox created', Assigned(goverlayform.FVkd3dRtasSizeMultCheckBox));

  // Verify rows assigned to TWEAK_CAT_EXPERIMENTAL
  ExpCount := 0;
  for i := 0 to TWEAK_ROW_COUNT - 1 do
  begin
    if TWEAK_ROWS[i].Category = TWEAK_CAT_EXPERIMENTAL then
      Inc(ExpCount);
  end;
  AssertEquals('Experimental card has 7 items', 7, ExpCount);

  // Paint triggers without error with 5 cards and warning banner
  goverlayform.TweaksMD3Paint(goverlayform.FTweaksPaintBox);

  // Activate experimental tweaks and verify bundling & persistence
  goverlayform.FProtonVkd3dHeapCheckBox.Checked := True;
  goverlayform.FNvidiaDlssRROverrideCheckBox.Checked := True;
  goverlayform.FVkd3dRtasSizeMultCheckBox.Checked := True;
  goverlayform.saveBitBtn.OnClick(goverlayform.saveBitBtn);

  AssertEquals('VKD3D_CONFIG descriptor_heap persisted', 'descriptor_heap', ReadBgmodConf('Env', 'VKD3D_CONFIG'));
  AssertEquals('PROTON_VKD3D_HEAP not persisted', '', ReadBgmodConf('Env', 'PROTON_VKD3D_HEAP'));
  AssertEquals('NGX_DLSS_RR_OVERRIDE persisted', 'on', ReadBgmodConf('Env', 'NGX_DLSS_RR_OVERRIDE'));
  AssertEquals('VKD3D_RTAS_SIZE_MULT persisted', '8', ReadBgmodConf('Env', 'VKD3D_RTAS_SIZE_MULT'));

  // Ensure no leakage into CustomVariables
  AssertEquals('VKD3D_CONFIG not in CustomVariables', '', ReadBgmodConf('CustomVariables', 'VKD3D_CONFIG'));
  AssertEquals('PROTON_VKD3D_HEAP not in CustomVariables', '', ReadBgmodConf('CustomVariables', 'PROTON_VKD3D_HEAP'));
  AssertEquals('NGX_DLSS_RR_OVERRIDE not in CustomVariables', '', ReadBgmodConf('CustomVariables', 'NGX_DLSS_RR_OVERRIDE'));
  AssertEquals('VKD3D_RTAS_SIZE_MULT not in CustomVariables', '', ReadBgmodConf('CustomVariables', 'VKD3D_RTAS_SIZE_MULT'));

  // Reload config into UI and assert states
  goverlayform.LoadTweaksFromFGMod;
  AssertTrue('FProtonVkd3dHeapCheckBox reloaded as true', goverlayform.FProtonVkd3dHeapCheckBox.Checked);
  AssertTrue('FNvidiaDlssRROverrideCheckBox reloaded as true', goverlayform.FNvidiaDlssRROverrideCheckBox.Checked);
  AssertTrue('FVkd3dRtasSizeMultCheckBox reloaded as true', goverlayform.FVkd3dRtasSizeMultCheckBox.Checked);
  AssertEquals('FVkd3dRtasSizeMultValue restored as 8', '8', goverlayform.FVkd3dRtasSizeMultValue);

  // Test custom multiplier value round-trip
  goverlayform.FVkd3dRtasSizeMultValue := '16';
  goverlayform.saveBitBtn.OnClick(goverlayform.saveBitBtn);
  AssertEquals('VKD3D_RTAS_SIZE_MULT custom value 16 persisted', '16', ReadBgmodConf('Env', 'VKD3D_RTAS_SIZE_MULT'));

  goverlayform.LoadTweaksFromFGMod;
  AssertTrue('FVkd3dRtasSizeMultCheckBox reloaded as true with custom value', goverlayform.FVkd3dRtasSizeMultCheckBox.Checked);
  AssertEquals('FVkd3dRtasSizeMultValue restored as 16', '16', goverlayform.FVkd3dRtasSizeMultValue);

  // Reset / uncheck
  goverlayform.FProtonVkd3dHeapCheckBox.Checked := False;
  goverlayform.FNvidiaDlssRROverrideCheckBox.Checked := False;
  goverlayform.FVkd3dRtasSizeMultCheckBox.Checked := False;
  goverlayform.saveBitBtn.OnClick(goverlayform.saveBitBtn);

  AssertEquals('VKD3D_CONFIG removed when unchecked', '', ReadBgmodConf('Env', 'VKD3D_CONFIG'));
  AssertEquals('PROTON_VKD3D_HEAP removed when unchecked', '', ReadBgmodConf('Env', 'PROTON_VKD3D_HEAP'));
  AssertEquals('NGX_DLSS_RR_OVERRIDE removed when unchecked', '', ReadBgmodConf('Env', 'NGX_DLSS_RR_OVERRIDE'));
  AssertEquals('VKD3D_RTAS_SIZE_MULT removed when unchecked', '', ReadBgmodConf('Env', 'VKD3D_RTAS_SIZE_MULT'));
end;

procedure TGoverlayGuiTests.TestGamePerformanceTweak;
var
  ConfLines, RawWrappers: TStringList;
  FoundLine: Boolean;
  i, GamePerfRow: Integer;
begin
  NavigateTweaksTab;
  goverlayform.FActiveGameName := '';
  goverlayform.LoadTweaksFromFGMod;

  GamePerfRow := -1;
  for i := 1 + TWEAK_ROW_COUNT to goverlayform.FTweaksGrid.RowCount - 1 do
  begin
    if (goverlayform.FTweaksGrid.Cells[1, i] = TweakCategoryName(TWEAK_CAT_WRAPPERS)) and
       SameText(goverlayform.FTweaksGrid.Cells[2, i], 'game-performance') then
    begin
      GamePerfRow := i;
      Break;
    end;
  end;
  AssertTrue('game-performance moved to Wrapper Commands', GamePerfRow >= 0);

  goverlayform.FTweaksGrid.Cells[0, GamePerfRow] := '1';
  goverlayform.saveBitBtn.OnClick(goverlayform.saveBitBtn);

  RawWrappers := TStringList.Create;
  try
    ReadRawConfigSection(BgmodConfPath, 'Wrappers', RawWrappers);
    AssertTrue('game-performance=1 written under [Wrappers]', RawWrappers.IndexOf('game-performance=1') >= 0);
  finally
    RawWrappers.Free;
  end;

  // Reload config from bgmod.conf into UI and assert state is loaded
  goverlayform.LoadTweaksFromFGMod;
  GamePerfRow := -1;
  for i := 1 + TWEAK_ROW_COUNT to goverlayform.FTweaksGrid.RowCount - 1 do
    if (goverlayform.FTweaksGrid.Cells[1, i] = TweakCategoryName(TWEAK_CAT_WRAPPERS)) and
       SameText(goverlayform.FTweaksGrid.Cells[2, i], 'game-performance') then
    begin
      GamePerfRow := i;
      Break;
    end;
  AssertTrue('game-performance present after reload', GamePerfRow >= 0);
  AssertEquals('game-performance reloaded as 1', '1', goverlayform.FTweaksGrid.Cells[0, GamePerfRow]);

  goverlayform.FTweaksGrid.Cells[0, GamePerfRow] := '0';
  goverlayform.saveBitBtn.OnClick(goverlayform.saveBitBtn);

  ConfLines := TStringList.Create;
  try
    ConfLines.LoadFromFile(BgmodConfPath);
    FoundLine := False;
    for i := 0 to ConfLines.Count - 1 do
      if Pos('game-performance', Trim(ConfLines[i])) > 0 then
        FoundLine := True;
    AssertFalse('game-performance removed when unchecked', FoundLine);
  finally
    ConfLines.Free;
  end;

  // Verify legacy [Env] game-performance migrates into Wrapper Commands on load
  ConfLines := TStringList.Create;
  try
    ConfLines.Add('[Config]');
    ConfLines.Add('GOVERLAY_TWEAKS=1');
    ConfLines.Add('[Env]');
    ConfLines.Add('game-performance');
    ConfLines.SaveToFile(BgmodConfPath);
  finally
    ConfLines.Free;
  end;
  goverlayform.LoadTweaksFromFGMod;
  GamePerfRow := -1;
  for i := 1 + TWEAK_ROW_COUNT to goverlayform.FTweaksGrid.RowCount - 1 do
    if (goverlayform.FTweaksGrid.Cells[1, i] = TweakCategoryName(TWEAK_CAT_WRAPPERS)) and
       SameText(goverlayform.FTweaksGrid.Cells[2, i], 'game-performance') then
    begin
      GamePerfRow := i;
      Break;
    end;
  AssertTrue('Legacy [Env] game-performance migrated to Wrapper Commands',
             (GamePerfRow >= 0) and (goverlayform.FTweaksGrid.Cells[0, GamePerfRow] = '1'));
end;

procedure TGoverlayGuiTests.TestTweaksCardLayoutAndClick;
begin
  NavigateTweaksTab;
  if Assigned(goverlayform.FTweaksMasterToggle) then
    goverlayform.FTweaksMasterToggle.Checked := True;
  AssertTrue('FTweaksPaintBox is created', Assigned(goverlayform.FTweaksPaintBox));
  AssertEquals('Sidebar navigation item 4 caption is Tweaks', 'Tweaks', goverlayform.FNavLabels[4].Caption);

  // Verify that toggling via simulated mouse click updates checkbox state
  goverlayform.simdeckCheckBox.Checked := False;
  // Click first item (General card -> Simulate Steam Deck hardware)
  goverlayform.TweaksMD3MouseDown(goverlayform.FTweaksPaintBox, mbLeft, [], 30, 50);
  AssertTrue('simdeckCheckBox is checked after clicking item', goverlayform.simdeckCheckBox.Checked);

  // Click again to toggle off
  goverlayform.TweaksMD3MouseDown(goverlayform.FTweaksPaintBox, mbLeft, [], 30, 50);
  AssertFalse('simdeckCheckBox is unchecked after second click', goverlayform.simdeckCheckBox.Checked);

  // Trigger hover and paint in global mode
  goverlayform.FActiveGameName := '';
  goverlayform.TweaksMD3MouseMove(goverlayform.FTweaksPaintBox, [], 30, 50);
  goverlayform.TweaksMD3Paint(goverlayform.FTweaksPaintBox);

  // Trigger hover and paint in per-game profile mode
  goverlayform.FActiveGameName := 'TestGame';
  goverlayform.TweaksMD3MouseMove(goverlayform.FTweaksPaintBox, [], 30, 50);
  goverlayform.TweaksMD3Paint(goverlayform.FTweaksPaintBox);
  goverlayform.FActiveGameName := '';
end;

procedure TGoverlayGuiTests.TestGlobalCustomVariablesReuseAndInheritance;
var
  GlobalConf, GameConf: string;
  Ini: TIniFile;
  Row, i, CustomRow, LocalRow: Integer;
  CatIdx, ItemCount, BannerH, Rows, CustomItemY: Integer;
  Is2Col, Found: Boolean;
begin
  NavigateTweaksTab;
  goverlayform.FActiveGameName := '';

  // Ensure clean starting state
  goverlayform.LoadTweaksFromFGMod;

  // 1. Add a custom variable in Global mode
  Row := goverlayform.FTweaksGrid.RowCount;
  goverlayform.FTweaksGrid.RowCount := Row + 1;
  goverlayform.FTweaksGrid.Cells[0, Row] := '0'; // Set toggle OFF
  goverlayform.FTweaksGrid.Cells[1, Row] := TweakCategoryName(TWEAK_CAT_CUSTOM);
  goverlayform.FTweaksGrid.Cells[2, Row] := 'TEST_GLOBAL_CUSTOM=world';
  goverlayform.FTweaksGrid.Cells[3, Row] := 'Global';

  // Save global tweaks
  goverlayform.SaveTweaksConfig;

  // Verify global bgmod.conf has [CustomVariables] TEST_GLOBAL_CUSTOM=world, but NOT in [Env]
  GlobalConf := BgmodConfPath;
  Ini := TIniFile.Create(GlobalConf);
  try
    AssertEquals('Custom variable present in [CustomVariables] even when toggled OFF',
                 'world', Ini.ReadString('CustomVariables', 'TEST_GLOBAL_CUSTOM', ''));
    AssertEquals('Custom variable NOT present in [Env] when toggled OFF',
                 '', Ini.ReadString('Env', 'TEST_GLOBAL_CUSTOM', ''));
  finally
    Ini.Free;
  end;

  // Reload in global mode to verify round-trip
  goverlayform.LoadTweaksFromFGMod;
  Found := False;
  for i := 1 + TWEAK_ROW_COUNT to goverlayform.FTweaksGrid.RowCount - 1 do
  begin
    if goverlayform.FTweaksGrid.Cells[2, i] = 'TEST_GLOBAL_CUSTOM=world' then
    begin
      Found := True;
      AssertEquals('Loaded toggle state is 0 in global mode', '0', goverlayform.FTweaksGrid.Cells[0, i]);
      AssertEquals('Loaded origin is Global in global mode', 'Global', goverlayform.FTweaksGrid.Cells[3, i]);
    end;
  end;
  AssertTrue('TEST_GLOBAL_CUSTOM found after global reload', Found);

  // 2. Switch to game profile mode: should inherit global custom variable with toggle OFF
  goverlayform.FActiveGameName := 'TestGameCustomReuse';
  try
    goverlayform.LoadTweaksFromFGMod;

    Found := False;
    CustomRow := -1;
    for i := 1 + TWEAK_ROW_COUNT to goverlayform.FTweaksGrid.RowCount - 1 do
    begin
      if goverlayform.FTweaksGrid.Cells[2, i] = 'TEST_GLOBAL_CUSTOM=world' then
      begin
        Found := True;
        CustomRow := i;
        AssertEquals('Inherited global custom var toggle defaults to 0 in game profile', '0', goverlayform.FTweaksGrid.Cells[0, i]);
        AssertEquals('Inherited global custom var origin is Global in game profile', 'Global', goverlayform.FTweaksGrid.Cells[3, i]);
      end;
    end;
    AssertTrue('TEST_GLOBAL_CUSTOM found in game profile grid', Found);

    // Test Paint with inherited Global item (verifies [Global] badge rendering and no crash)
    goverlayform.TweaksMD3Paint(goverlayform.FTweaksPaintBox);

    // 3. Test deletion guard: Deleting a Global custom var in a game profile must be blocked
    goverlayform.FTweaksGrid.Row := CustomRow;
    goverlayform.CustomEnvRemoveClick(nil);
    AssertEquals('Row preserved against CustomEnvRemoveClick in game profile',
                 'TEST_GLOBAL_CUSTOM=world', goverlayform.FTweaksGrid.Cells[2, CustomRow]);

    // Test MouseDown on the item delete area in MD3 mode - should toggle instead of deleting
    Is2Col := goverlayform.FTweaksPaintBox.Width >= 700;
    CustomItemY := -goverlayform.FTweaksScrollPos + 10;
    for CatIdx := 0 to 4 do
    begin
      ItemCount := 0;
      for i := 0 to TWEAK_ROW_COUNT - 1 do
        if (TWEAK_ROWS[i].Category = CatIdx) and (not TWEAK_ROWS[i].Hidden) then Inc(ItemCount);
      if ItemCount = 0 then Continue;
      BannerH := 0;
      if CatIdx = TWEAK_CAT_EXPERIMENTAL then BannerH := 34 + 8;
      if Is2Col then Rows := (ItemCount + 1) div 2 else Rows := ItemCount;
      Inc(CustomItemY, 32 + BannerH + (Rows * 50) + 8 + 10);
    end;
    Inc(CustomItemY, 34 + 10 + 32 + 25); // Info banner + Custom card header + half item height
    goverlayform.TweaksMD3MouseDown(goverlayform.FTweaksPaintBox, mbLeft, [], 20, CustomItemY);
    AssertTrue('Row not deleted via delete zone in game profile',
               goverlayform.FTweaksGrid.RowCount > CustomRow);

    // 4. Activate the inherited global variable in the game profile
    goverlayform.FTweaksGrid.Cells[0, CustomRow] := '1';

    // Also add a game-specific local custom variable
    Row := goverlayform.FTweaksGrid.RowCount;
    goverlayform.FTweaksGrid.RowCount := Row + 1;
    goverlayform.FTweaksGrid.Cells[0, Row] := '1';
    goverlayform.FTweaksGrid.Cells[1, Row] := TweakCategoryName(TWEAK_CAT_CUSTOM);
    goverlayform.FTweaksGrid.Cells[2, Row] := 'GAME_LOCAL_VAR=123';
    goverlayform.FTweaksGrid.Cells[3, Row] := 'Local';
    LocalRow := Row;

    // Test Paint with both Global and Local items
    goverlayform.TweaksMD3Paint(goverlayform.FTweaksPaintBox);

    // Save in game profile
    goverlayform.SaveTweaksConfig;

    // Check game's bgmod.conf
    GameConf := goverlayform.GetGameConfigDir('TestGameCustomReuse') + 'bgmod.conf';
    AssertTrue('Game bgmod.conf exists', FileExists(GameConf));
    Ini := TIniFile.Create(GameConf);
    try
      AssertEquals('Game [Env] contains active inherited variable', 'world', Ini.ReadString('Env', 'TEST_GLOBAL_CUSTOM', ''));
      AssertEquals('Game [Env] contains active local variable', '123', Ini.ReadString('Env', 'GAME_LOCAL_VAR', ''));
      AssertEquals('Game config does not have [CustomVariables] section', '', Ini.ReadString('CustomVariables', 'TEST_GLOBAL_CUSTOM', ''));
    finally
      Ini.Free;
    end;

    // Verify global config was not corrupted or modified by game profile save
    Ini := TIniFile.Create(GlobalConf);
    try
      AssertEquals('Global [Env] still does NOT have TEST_GLOBAL_CUSTOM', '', Ini.ReadString('Env', 'TEST_GLOBAL_CUSTOM', ''));
      AssertEquals('Global [CustomVariables] still has TEST_GLOBAL_CUSTOM', 'world', Ini.ReadString('CustomVariables', 'TEST_GLOBAL_CUSTOM', ''));
      AssertEquals('Global config does NOT have GAME_LOCAL_VAR', '', Ini.ReadString('Env', 'GAME_LOCAL_VAR', ''));
    finally
      Ini.Free;
    end;

    // 5. Reload in game profile mode and verify state
    goverlayform.LoadTweaksFromFGMod;
    Found := False;
    for i := 1 + TWEAK_ROW_COUNT to goverlayform.FTweaksGrid.RowCount - 1 do
    begin
      if goverlayform.FTweaksGrid.Cells[2, i] = 'TEST_GLOBAL_CUSTOM=world' then
      begin
        Found := True;
        AssertEquals('Active inherited variable reloaded as 1 in game profile', '1', goverlayform.FTweaksGrid.Cells[0, i]);
        AssertEquals('Inherited variable origin reloaded as Global', 'Global', goverlayform.FTweaksGrid.Cells[3, i]);
      end;
    end;
    AssertTrue('TEST_GLOBAL_CUSTOM found active in game profile reload', Found);

    // 6. Test that local variable can be deleted in game profile
    LocalRow := -1;
    for i := 1 + TWEAK_ROW_COUNT to goverlayform.FTweaksGrid.RowCount - 1 do
    begin
      if goverlayform.FTweaksGrid.Cells[2, i] = 'GAME_LOCAL_VAR=123' then
      begin
        LocalRow := i;
        AssertEquals('Local variable origin is Local', 'Local', goverlayform.FTweaksGrid.Cells[3, i]);
        Break;
      end;
    end;
    AssertTrue('GAME_LOCAL_VAR found before deletion', LocalRow > 0);

    goverlayform.FTweaksGrid.Row := LocalRow;
    goverlayform.CustomEnvRemoveClick(nil);

    Found := False;
    for i := 1 + TWEAK_ROW_COUNT to goverlayform.FTweaksGrid.RowCount - 1 do
      if goverlayform.FTweaksGrid.Cells[2, i] = 'GAME_LOCAL_VAR=123' then
        Found := True;
    AssertFalse('Local variable deleted successfully in game profile', Found);

  finally
    // Cleanup: Reset active game name back to global and reload
    goverlayform.FRuntimeProfile := True;
    goverlayform.FActiveGameName := '';
    goverlayform.LoadTweaksFromFGMod;
  end;
end;

procedure TGoverlayGuiTests.TestLaunchArgumentsCardAndInheritance;
var
  GlobalConf, GameConf: string;
  Ini: TIniFile;
  Row, CustomArgRow, LocalArgRow: Integer;
  CustomList: TStringList;

  function FindGridItem(const AKey: string): Integer;
  var
    idx: Integer;
  begin
    Result := -1;
    for idx := 1 + TWEAK_ROW_COUNT to goverlayform.FTweaksGrid.RowCount - 1 do
    begin
      if goverlayform.FTweaksGrid.Cells[2, idx] = AKey then
        Exit(idx);
    end;
  end;

begin
  // 1. Test IsLaunchArgument prefix classification helper
  AssertTrue('IsLaunchArgument detects - prefix', IsLaunchArgument('-novid'));
  AssertTrue('IsLaunchArgument detects -- prefix', IsLaunchArgument('--fullscreen'));
  AssertTrue('IsLaunchArgument detects + prefix', IsLaunchArgument('+fps_max 0'));
  AssertTrue('IsLaunchArgument trims whitespace', IsLaunchArgument('  -dx12  '));
  AssertFalse('IsLaunchArgument rejects normal env var', IsLaunchArgument('MANGOHUD=1'));
  AssertFalse('IsLaunchArgument rejects empty string', IsLaunchArgument(''));
  AssertFalse('IsLaunchArgument rejects plain variable name', IsLaunchArgument('ENABLE_FEATURE'));

  NavigateTweaksTab;
  goverlayform.FActiveGameName := '';

  // Ensure clean starting state
  goverlayform.LoadTweaksFromFGMod;

  // 2. Verify predefined launch arguments are loaded into FTweaksGrid
  AssertTrue('Predefined arg -novid found', FindGridItem('-novid') >= 0);
  AssertTrue('Predefined arg -vulkan found', FindGridItem('-vulkan') >= 0);
  AssertTrue('Predefined arg -dx11 found', FindGridItem('-dx11') >= 0);
  AssertTrue('Predefined arg -dx12 found', FindGridItem('-dx12') >= 0);
  AssertTrue('Predefined arg -nojoy found', FindGridItem('-nojoy') >= 0);

  // Verify predefined argument category name
  Row := FindGridItem('-novid');
  AssertEquals('Predefined arg category is Launch Arguments',
               TweakCategoryName(TWEAK_CAT_ARGS), goverlayform.FTweaksGrid.Cells[1, Row]);

  // 3. Toggle a predefined argument (-novid) to ON and save in Global mode
  goverlayform.FTweaksGrid.Cells[0, Row] := '1';

  // Add a custom launch argument in Global mode (+fps_max 144)
  Row := goverlayform.FTweaksGrid.RowCount;
  goverlayform.FTweaksGrid.RowCount := Row + 1;
  goverlayform.FTweaksGrid.Cells[0, Row] := '1';
  goverlayform.FTweaksGrid.Cells[1, Row] := TweakCategoryName(TWEAK_CAT_ARGS);
  goverlayform.FTweaksGrid.Cells[2, Row] := '+fps_max 144';
  goverlayform.FTweaksGrid.Cells[3, Row] := 'Global';

  // Add a custom launch argument containing an '=' sign in Global mode (-FPS=144)
  Row := goverlayform.FTweaksGrid.RowCount;
  goverlayform.FTweaksGrid.RowCount := Row + 1;
  goverlayform.FTweaksGrid.Cells[0, Row] := '1';
  goverlayform.FTweaksGrid.Cells[1, Row] := TweakCategoryName(TWEAK_CAT_ARGS);
  goverlayform.FTweaksGrid.Cells[2, Row] := '-FPS=144';
  goverlayform.FTweaksGrid.Cells[3, Row] := 'Global';

  // Add an inactive custom launch argument in Global mode (-custom-inactive)
  Row := goverlayform.FTweaksGrid.RowCount;
  goverlayform.FTweaksGrid.RowCount := Row + 1;
  goverlayform.FTweaksGrid.Cells[0, Row] := '0';
  goverlayform.FTweaksGrid.Cells[1, Row] := TweakCategoryName(TWEAK_CAT_ARGS);
  goverlayform.FTweaksGrid.Cells[2, Row] := '-custom-inactive';
  goverlayform.FTweaksGrid.Cells[3, Row] := 'Global';

  // Save global tweaks
  goverlayform.SaveTweaksConfig;

  // 4. Verify global bgmod.conf persistence
  GlobalConf := BgmodConfPath;
  Ini := TIniFile.Create(GlobalConf);
  try
    AssertEquals('Active predefined arg saved in [Args]', '1', Ini.ReadString('Args', '-novid', ''));
    AssertEquals('Active custom arg saved in [Args]', '1', Ini.ReadString('Args', '+fps_max 144', ''));
    AssertEquals('Inactive custom arg NOT saved in [Args]', '', Ini.ReadString('Args', '-custom-inactive', ''));
    AssertEquals('Active custom arg saved in [CustomArguments]', '1', Ini.ReadString('CustomArguments', '+fps_max 144', ''));
    AssertEquals('Inactive custom arg preserved in [CustomArguments]', '1', Ini.ReadString('CustomArguments', '-custom-inactive', ''));
    AssertEquals('Predefined arg NOT stored in [CustomArguments]', '', Ini.ReadString('CustomArguments', '-novid', ''));
  finally
    Ini.Free;
  end;

  // Verify that key-value custom args with '=' (e.g. -FPS=144) are correctly stored as -FPS=144=1
  CustomList := TStringList.Create;
  try
    CustomList.LoadFromFile(GlobalConf);
    AssertTrue('Active custom arg with equals saved in [Args] as -FPS=144=1',
               CustomList.IndexOf('-FPS=144=1') >= 0);
  finally
    CustomList.Free;
  end;

  // Test MD3 Paint in global mode (ensures both Card 5 and Card 6 render cleanly)
  goverlayform.TweaksMD3Paint(goverlayform.FTweaksPaintBox);

  // 5. Reload in global mode to verify round-trip
  goverlayform.LoadTweaksFromFGMod;
  Row := FindGridItem('-novid');
  AssertTrue('-novid found after reload', Row >= 0);
  AssertEquals('-novid is toggled ON', '1', goverlayform.FTweaksGrid.Cells[0, Row]);

  Row := FindGridItem('+fps_max 144');
  AssertTrue('+fps_max 144 found after reload', Row >= 0);
  AssertEquals('+fps_max 144 is toggled ON', '1', goverlayform.FTweaksGrid.Cells[0, Row]);

  Row := FindGridItem('-FPS=144');
  AssertTrue('-FPS=144 found after reload (value not stripped by =)', Row >= 0);
  AssertEquals('-FPS=144 is toggled ON', '1', goverlayform.FTweaksGrid.Cells[0, Row]);

  Row := FindGridItem('-custom-inactive');
  AssertTrue('-custom-inactive found after reload', Row >= 0);
  AssertEquals('-custom-inactive is toggled OFF', '0', goverlayform.FTweaksGrid.Cells[0, Row]);

  // 6. Switch to game profile mode (legacy): should inherit global custom arguments with toggle OFF by default
  goverlayform.FRuntimeProfile := False;
  goverlayform.FActiveGameName := 'TestGameArgsReuse';
  try
    goverlayform.LoadTweaksFromFGMod;

    // Verify predefined arguments are present and default to OFF in new profile
    Row := FindGridItem('-novid');
    AssertTrue('Predefined arg -novid present in game profile', Row >= 0);
    AssertEquals('Predefined arg defaults to OFF in new game profile', '0', goverlayform.FTweaksGrid.Cells[0, Row]);

    // Verify global custom arguments inherited with [Global] badge and toggle OFF
    CustomArgRow := FindGridItem('+fps_max 144');
    AssertTrue('+fps_max 144 found in game profile', CustomArgRow >= 0);
    AssertEquals('Inherited global arg toggle defaults to 0 in game profile', '0', goverlayform.FTweaksGrid.Cells[0, CustomArgRow]);
    AssertEquals('Inherited global arg origin is Global', 'Global', goverlayform.FTweaksGrid.Cells[3, CustomArgRow]);

    // 7. Test deletion guard: Deleting an inherited global argument in game profile must be blocked
    goverlayform.FTweaksGrid.Row := CustomArgRow;
    goverlayform.CustomEnvRemoveClick(nil);
    AssertEquals('Global argument preserved against CustomEnvRemoveClick in game profile',
                 '+fps_max 144', goverlayform.FTweaksGrid.Cells[2, CustomArgRow]);

    // 8. Activate the inherited argument in the game profile
    goverlayform.FTweaksGrid.Cells[0, CustomArgRow] := '1';

    // Add a game-specific local launch argument (-local-game-flag)
    Row := goverlayform.FTweaksGrid.RowCount;
    goverlayform.FTweaksGrid.RowCount := Row + 1;
    goverlayform.FTweaksGrid.Cells[0, Row] := '1';
    goverlayform.FTweaksGrid.Cells[1, Row] := TweakCategoryName(TWEAK_CAT_ARGS);
    goverlayform.FTweaksGrid.Cells[2, Row] := '-local-game-flag';
    goverlayform.FTweaksGrid.Cells[3, Row] := 'Local';
    LocalArgRow := Row;

    // Test Paint with both Global and Local argument chips
    goverlayform.TweaksMD3Paint(goverlayform.FTweaksPaintBox);

    // Save game profile config
    goverlayform.SaveTweaksConfig;

    // Check game profile's bgmod.conf
    GameConf := goverlayform.GetGameConfigDir('TestGameArgsReuse') + 'bgmod.conf';
    AssertTrue('Game bgmod.conf exists', FileExists(GameConf));
    Ini := TIniFile.Create(GameConf);
    try
      AssertEquals('Game [Args] contains active inherited argument', '1', Ini.ReadString('Args', '+fps_max 144', ''));
      AssertEquals('Game [Args] contains active local argument', '1', Ini.ReadString('Args', '-local-game-flag', ''));
      AssertEquals('Game [Args] does NOT contain inactive predefined argument', '', Ini.ReadString('Args', '-novid', ''));
      AssertEquals('Game config does NOT create [CustomArguments]', '', Ini.ReadString('CustomArguments', '+fps_max 144', ''));
    finally
      Ini.Free;
    end;

    // Verify global config was not modified by game profile save
    Ini := TIniFile.Create(GlobalConf);
    try
      AssertEquals('Global [Args] still has -novid', '1', Ini.ReadString('Args', '-novid', ''));
      AssertEquals('Global [CustomArguments] still has +fps_max 144', '1', Ini.ReadString('CustomArguments', '+fps_max 144', ''));
      AssertEquals('Global config does NOT have -local-game-flag', '', Ini.ReadString('Args', '-local-game-flag', ''));
      AssertEquals('Global [CustomArguments] does NOT have -local-game-flag', '', Ini.ReadString('CustomArguments', '-local-game-flag', ''));
    finally
      Ini.Free;
    end;

    // 9. Reload in game profile mode and verify active state restored
    goverlayform.LoadTweaksFromFGMod;
    Row := FindGridItem('+fps_max 144');
    AssertTrue('+fps_max 144 found on reload', Row >= 0);
    AssertEquals('Inherited active argument restored as 1 in game profile', '1', goverlayform.FTweaksGrid.Cells[0, Row]);
    AssertEquals('Inherited argument origin restored as Global', 'Global', goverlayform.FTweaksGrid.Cells[3, Row]);

    Row := FindGridItem('-local-game-flag');
    AssertTrue('-local-game-flag found on reload', Row >= 0);
    AssertEquals('Local argument origin restored as Local', 'Local', goverlayform.FTweaksGrid.Cells[3, Row]);

    // 10. Test that local argument CAN be deleted in game profile
    goverlayform.FTweaksGrid.Row := Row;
    goverlayform.CustomEnvRemoveClick(nil);
    AssertEquals('Local argument deleted from grid', -1, FindGridItem('-local-game-flag'));

  finally
    // Cleanup: Reset active game name back to global and reload
    goverlayform.FRuntimeProfile := True;
    goverlayform.FActiveGameName := '';
    goverlayform.LoadTweaksFromFGMod;
  end;
end;

procedure TGoverlayGuiTests.TestTweaksEnvVarsAndArgumentsSubTabs;
var
  NovidRow: Integer;
begin
  NavigateMangoHud;
  NavigateTweaksTab;
  goverlayform.FActiveGameName := '';

  // 1. Verify Tweaks shows tabs with EnvVars and Arguments, and hides MangoHud tabs
  AssertTrue('goverlayPageControl shows tabs on Tweaks', goverlayform.goverlayPageControl.ShowTabs);
  AssertFalse('presetTabSheet is hidden on Tweaks', goverlayform.presetTabSheet.TabVisible);
  AssertFalse('visualTabSheet is hidden on Tweaks', goverlayform.visualTabSheet.TabVisible);
  AssertFalse('performanceTabSheet is hidden on Tweaks', goverlayform.performanceTabSheet.TabVisible);
  AssertFalse('metricsTabSheet is hidden on Tweaks', goverlayform.metricsTabSheet.TabVisible);
  AssertFalse('extrasTabSheet is hidden on Tweaks', goverlayform.extrasTabSheet.TabVisible);
  AssertEquals('Tweaks tab sheet caption is EnvVars', 'EnvVars', goverlayform.tweaksTabSheet.Caption);
  AssertTrue('tweaksTabSheet is visible', goverlayform.tweaksTabSheet.TabVisible);
  AssertNotNull('launchArgsTabSheet is assigned', goverlayform.launchArgsTabSheet);
  AssertEquals('launchArgsTabSheet caption is Launch options', 'Launch options', goverlayform.launchArgsTabSheet.Caption);
  AssertTrue('launchArgsTabSheet is visible', goverlayform.launchArgsTabSheet.TabVisible);
  AssertTrue('Active sub-tab defaults to tweaksTabSheet (EnvVars)', goverlayform.goverlayPageControl.ActivePage = goverlayform.tweaksTabSheet);

  // 2. Verify PaintBoxes and ScrollBars are created
  AssertNotNull('FTweaksPaintBox is created', goverlayform.FTweaksPaintBox);
  AssertNotNull('FTweaksScrollBar is created', goverlayform.FTweaksScrollBar);
  AssertNotNull('FArgsPaintBox is created', goverlayform.FArgsPaintBox);
  AssertNotNull('FArgsScrollBar is created', goverlayform.FArgsScrollBar);

  // 3. Switch to Arguments tab
  goverlayform.goverlayPageControl.ActivePage := goverlayform.launchArgsTabSheet;
  goverlayform.goverlayPageControlChange(nil);
  AssertTrue('Active page is now launchArgsTabSheet', goverlayform.goverlayPageControl.ActivePage = goverlayform.launchArgsTabSheet);

  // 4. Test rendering of both paintboxes
  goverlayform.TweaksMD3Paint(goverlayform.FTweaksPaintBox);
  goverlayform.ArgsMD3Paint(goverlayform.FArgsPaintBox);

  // 5. Test mouse interaction on Arguments tab (FArgsPaintBox)
  goverlayform.ArgsMD3MouseMove(goverlayform.FArgsPaintBox, [], 30, 50);
  goverlayform.ArgsMD3MouseLeave(goverlayform.FArgsPaintBox);
  AssertEquals('FArgsHoverIdx reset after mouse leave', -1, goverlayform.FArgsHoverIdx);

  // 6. Test toggling predefined argument on Arguments tab
  goverlayform.LoadTweaksFromFGMod;
  NovidRow := -1;
  for NovidRow := 1 + TWEAK_ROW_COUNT to goverlayform.FTweaksGrid.RowCount - 1 do
    if goverlayform.FTweaksGrid.Cells[2, NovidRow] = '-novid' then Break;
  AssertTrue('-novid exists in grid', NovidRow >= 0);

  // Simulate mouse click on the first predefined item in FArgsPaintBox
  goverlayform.ArgsMD3MouseDown(goverlayform.FArgsPaintBox, mbLeft, [], 50, 45);
  // Verify paintbox re-render after interaction
  goverlayform.ArgsMD3Paint(goverlayform.FArgsPaintBox);

  // 7. Verify switching away to another section (e.g. MangoHud) hides both sub-tabs
  goverlayform.mangohudLabelClick(nil);
  AssertFalse('tweaksTabSheet hidden when switching to MangoHud', goverlayform.tweaksTabSheet.TabVisible);
  AssertFalse('launchArgsTabSheet hidden when switching to MangoHud', goverlayform.launchArgsTabSheet.TabVisible);

  // Switch back to Tweaks
  goverlayform.tweaksLabelClick(nil);
  AssertTrue('tweaksTabSheet visible again', goverlayform.tweaksTabSheet.TabVisible);
  AssertTrue('launchArgsTabSheet visible again', goverlayform.launchArgsTabSheet.TabVisible);
end;

procedure TGoverlayGuiTests.TestNonSteamRemoveFoldersMenu;
var
  NonSteamFile, FakeFolder: string;
  Lines: TStringList;
begin
  NonSteamFile := IsolatedHome + '/.config/goverlay/nonsteam_folders.txt';
  FakeFolder := IsolatedHome + '/fake_nonsteam_game_folder';
  ForceDirectories(ExtractFilePath(NonSteamFile));

  // Write initial nonsteam_folders.txt with a fake folder path
  Lines := TStringList.Create;
  try
    Lines.Add(FakeFolder);
    Lines.SaveToFile(NonSteamFile);
  finally
    Lines.Free;
  end;

  // Execute ShowRemoveFoldersMenu multiple times to verify clearing and rebuilding runs without LCL double-free crashes
  goverlayform.ShowRemoveFoldersMenu(goverlayform, 0, 0);
  AssertTrue('FRemoveFoldersMenu created', Assigned(goverlayform.FRemoveFoldersMenu));
  AssertEquals('Top-level menu contains folder item', 1, goverlayform.FRemoveFoldersMenu.Items.Count);
  AssertEquals('MenuItem caption formatted directly', 'Remove: ' + FakeFolder, goverlayform.FRemoveFoldersMenu.Items[0].Caption);

  goverlayform.ShowRemoveFoldersMenu(goverlayform, 0, 0);
  AssertEquals('Second invocation clears and rebuilds without crash', 1, goverlayform.FRemoveFoldersMenu.Items.Count);

  // Test Games tab popup menu
  goverlayform.ShowGamesPopupMenu;
  AssertTrue('FGamesPopupMenu created', Assigned(goverlayform.FGamesPopupMenu));
  AssertTrue('Games popup menu has items', goverlayform.FGamesPopupMenu.Items.Count >= 4);
  AssertEquals('First item is Add game folder...', 'Add game folder...', goverlayform.FGamesPopupMenu.Items[0].Caption);
  AssertEquals('Second item is Remove game folder', 'Remove game folder', goverlayform.FGamesPopupMenu.Items[1].Caption);
  AssertEquals('Remove sub-item has folder', FakeFolder, goverlayform.FGamesPopupMenu.Items[1].Items[0].Caption);
  AssertEquals('Fourth item is Refresh game library', 'Refresh game library', goverlayform.FGamesPopupMenu.Items[3].Caption);
end;

procedure TGoverlayGuiTests.TestHomeTabHidesToggles;
begin
  goverlayform.ShowHomeTab(nil);
  AssertFalse('Dock is NOT visible on Home tab', goverlayform.FFADock.Visible);
end;

procedure TGoverlayGuiTests.TestHomeTabLibraries;
begin
  goverlayform.ShowHomeTab(nil);
  AssertTrue('Home tab is visible', goverlayform.FHomeTabSheet.TabVisible);
  AssertTrue('lsfg-vk status dot assigned', Assigned(goverlayform.FHomeModDots[5]));
  AssertTrue('lsfg-vk version label assigned', Assigned(goverlayform.FHomeModVerLbls[5]));
  AssertTrue('lsfg-vk version label text not empty', goverlayform.FHomeModVerLbls[5].Caption <> '');
  AssertTrue('MAKO status dot assigned', Assigned(goverlayform.FHomeModDots[6]));
  AssertTrue('MAKO version label assigned', Assigned(goverlayform.FHomeModVerLbls[6]));
  AssertTrue('MAKO version label text not empty', goverlayform.FHomeModVerLbls[6].Caption <> '');
  AssertTrue('ReShade status dot assigned', Assigned(goverlayform.FHomeModDots[7]));
  AssertTrue('ReShade version label assigned', Assigned(goverlayform.FHomeModVerLbls[7]));
  AssertTrue('ReShade version label text not empty', goverlayform.FHomeModVerLbls[7].Caption <> '');
  AssertTrue('AFMF status dot assigned', Assigned(goverlayform.FHomeModDots[8]));
  AssertTrue('AFMF version label assigned', Assigned(goverlayform.FHomeModVerLbls[8]));
  AssertTrue('AFMF version label text not empty', goverlayform.FHomeModVerLbls[8].Caption <> '');
  AssertTrue('HelixSR status dot assigned', Assigned(goverlayform.FHomeModDots[9]));
  AssertTrue('HelixSR version label assigned', Assigned(goverlayform.FHomeModVerLbls[9]));
  AssertTrue('HelixSR version label text not empty', goverlayform.FHomeModVerLbls[9].Caption <> '');
  AssertTrue('DLSS-NR status dot assigned', Assigned(goverlayform.FHomeModDots[10]));
  AssertTrue('DLSS-NR version label assigned', Assigned(goverlayform.FHomeModVerLbls[10]));
  AssertTrue('DLSS-NR version label text not empty', goverlayform.FHomeModVerLbls[10].Caption <> '');
  AssertTrue('vkNemu status dot assigned', Assigned(goverlayform.FHomeModDots[11]));
  AssertTrue('vkNemu version label assigned', Assigned(goverlayform.FHomeModVerLbls[11]));
  AssertTrue('vkNemu version label text not empty', goverlayform.FHomeModVerLbls[11].Caption <> '');

  if not Assigned(aboutForm) then
    Application.CreateForm(TaboutForm, aboutForm);
  AssertTrue('creditsLabel mentions lonewolf0622', Pos('lonewolf0622', aboutForm.creditsLabel.Caption) > 0);
  AssertTrue('creditsLabel mentions HelixSR', Pos('HelixSR', aboutForm.creditsLabel.Caption) > 0);
  AssertTrue('creditsLabel mentions saaaaaaaaaaaaaaaaaas', Pos('saaaaaaaaaaaaaaaaaas', aboutForm.creditsLabel.Caption) > 0);
  AssertEquals('About credits has 16 clickable project links', 16, aboutForm.CreditLinkCount);
  AssertEquals('First credit link is MangoHud', 'MangoHud', aboutForm.GetCreditLinkLabel(0).Caption);
  AssertEquals('First credit link URL is MangoHud repo', URL_MANGOHUD_REPO, aboutForm.GetCreditLinkUrl(0));
  AssertEquals('HelixSR credit link is HelixSR', 'HelixSR', aboutForm.GetCreditLinkLabel(5).Caption);
  AssertEquals('HelixSR credit link URL is HelixSR repo', URL_HELIXSR_REPO, aboutForm.GetCreditLinkUrl(5));
  AssertEquals('DLSS-NR (RDNA3) credit link is DLSS-NR (RDNA3)', 'DLSS-NR (RDNA3)', aboutForm.GetCreditLinkLabel(7).Caption);
  AssertEquals('DLSS-NR (RDNA3) credit link URL is saaaaaaaaaaaaaaaaaas repo', URL_DLSSNR_RDNA3_REPO, aboutForm.GetCreditLinkUrl(7));
  AssertEquals('Last credit link is afmf-linux', 'afmf-linux', aboutForm.GetCreditLinkLabel(15).Caption);
  AssertEquals('Last credit link URL is afmf-linux repo', URL_AFMF_REPO, aboutForm.GetCreditLinkUrl(15));
  for i := 0 to aboutForm.CreditLinkCount - 1 do
  begin
    AssertNotNull('Credit link label assigned at ' + IntToStr(i), aboutForm.GetCreditLinkLabel(i));
    AssertEquals('Credit link cursor is crHandPoint at ' + IntToStr(i), Ord(crHandPoint), Ord(aboutForm.GetCreditLinkLabel(i).Cursor));
    AssertTrue('Credit link OnClick assigned at ' + IntToStr(i), Assigned(aboutForm.GetCreditLinkLabel(i).OnClick));
    AssertTrue('Credit link URL non-empty at ' + IntToStr(i), aboutForm.GetCreditLinkUrl(i) <> '');
  end;
end;

procedure TGoverlayGuiTests.TestWindowResizabilityAndGeometry;
var
  ConfigPath: string;
  Ini: TIniFile;
begin
  AssertEquals('BorderStyle is bsSizeable', Ord(bsSizeable), Ord(goverlayform.BorderStyle));
  AssertEquals('Constraints.MinWidth is 1045', 1045, goverlayform.Constraints.MinWidth);
  AssertEquals('Constraints.MinHeight is 683', 683, goverlayform.Constraints.MinHeight);

  goverlayform.Width := 1150;
  goverlayform.Height := 750;
  goverlayform.SaveWindowGeometry;

  ConfigPath := GetConfigFilePath;
  AssertTrue('Config file exists after saving geometry', FileExists(ConfigPath));

  Ini := TIniFile.Create(ConfigPath);
  try
    AssertEquals('Width saved in INI', 1150, Ini.ReadInteger('Window', 'Width', 0));
    AssertEquals('Height saved in INI', 750, Ini.ReadInteger('Window', 'Height', 0));
    AssertFalse('Maximized false in INI', Ini.ReadBool('Window', 'Maximized', True));
  finally
    Ini.Free;
  end;
end;

procedure TGoverlayGuiTests.TestSidebarTabPathResetGlobalMode;
var
  OldRuntimeProfile: Boolean;
begin
  OldRuntimeProfile := goverlayform.FRuntimeProfile;
  goverlayform.FRuntimeProfile := False;
  try
    goverlayform.FActiveGameName := 'TestGame';
    goverlayform.mangohudLabel.OnClick(goverlayform.mangohudLabel);
    AssertTrue('MANGOHUDCFGFILE points to game dir when active', Pos('TestGame', MANGOHUDCFGFILE) > 0);

    goverlayform.FActiveGameName := '';
    goverlayform.mangohudLabel.OnClick(goverlayform.mangohudLabel);
    AssertFalse('MANGOHUDCFGFILE reset to global dir when FActiveGameName empty', Pos('TestGame', MANGOHUDCFGFILE) > 0);

    goverlayform.FActiveGameName := 'TestGame';
    goverlayform.vkbasaltLabel.OnClick(goverlayform.vkbasaltLabel);
    AssertTrue('VKBASALTCFGFILE points to game dir when active', Pos('TestGame', VKBASALTCFGFILE) > 0);

    goverlayform.FActiveGameName := '';
    goverlayform.vkbasaltLabel.OnClick(goverlayform.vkbasaltLabel);
    AssertFalse('VKBASALTCFGFILE reset to global dir when FActiveGameName empty', Pos('TestGame', VKBASALTCFGFILE) > 0);
  finally
    goverlayform.FActiveGameName := '';
    goverlayform.FRuntimeProfile := OldRuntimeProfile;
  end;
end;

procedure TGoverlayGuiTests.TestTweaksResetOnMissingConfig;
begin
  goverlayform.simdeckCheckBox.Checked := True;
  goverlayform.FActiveGameName := 'NonExistentGameProfile123';
  goverlayform.LoadTweaksFromFGMod;
  AssertFalse('simdeckCheckBox reset to false on missing bgmod.conf', goverlayform.simdeckCheckBox.Checked);
  goverlayform.FActiveGameName := '';
end;

procedure TGoverlayGuiTests.TestMangoPresetCardHighlightsResetOnProfileSwitch;
begin
  goverlayform.FActiveLayoutCard := 0;
  goverlayform.FActiveColorCard := 2;

  goverlayform.FActiveGameName := 'SomeNewProfile';
  goverlayform.LoadMangoHudConfig;

  AssertEquals('FActiveLayoutCard reset on profile load', -1, goverlayform.FActiveLayoutCard);
  AssertEquals('FActiveColorCard reset on profile load', -1, goverlayform.FActiveColorCard);
  goverlayform.FActiveGameName := '';
end;

procedure TGoverlayGuiTests.TestMissingConfigResetsControlsAllTabs;
begin
  // Initialize vkBasalt/vkSumi controls
  goverlayform.vkbasaltLabel.OnClick(goverlayform.vkbasaltLabel);

  // 1. MangoHud: Set controls, switch to profile with no MangoHud.conf, verify controls reset
  goverlayform.fpsCheckBox.Checked := True;
  goverlayform.hudtitleEdit.Text := 'CustomTitle';
  goverlayform.FActiveGameName := 'MissingConfigGameProfile999';
  MANGOHUDCFGFILE := goverlayform.GetGameConfigDir('MissingConfigGameProfile999') + 'MangoHud.conf';
  goverlayform.LoadMangoHudConfig;
  AssertFalse('fpsCheckBox reset when MangoHud.conf missing', goverlayform.fpsCheckBox.Checked);
  AssertEquals('hudtitleEdit reset when MangoHud.conf missing', '', goverlayform.hudtitleEdit.Text);

  // 2. vkBasalt: Add active effect and trackbar position, switch to profile with no vkBasalt.conf, verify reset
  goverlayform.acteffectsListBox.Items.Add('cas');
  goverlayform.casTrackBar.Position := 8;
  VKBASALTCFGFILE := goverlayform.GetGameConfigDir('MissingConfigGameProfile999') + 'vkBasalt.conf';
  goverlayform.LoadVkBasaltConfig;
  AssertEquals('acteffectsListBox cleared when vkBasalt.conf missing', 0, goverlayform.acteffectsListBox.Items.Count);
  AssertEquals('casTrackBar position reset to 0 when vkBasalt.conf missing', 0, goverlayform.casTrackBar.Position);

  // 3. vkSumi: Set custom trackbar position, switch to missing config profile, verify default load
  if Assigned(goverlayform.FVsEnabledCB) then goverlayform.FVsEnabledCB.Checked := False;
  VKSUMICFGFILE := goverlayform.GetGameConfigDir('MissingConfigGameProfile999') + 'vkSumi.conf';
  goverlayform.LoadVkSumiConfig;
  if Assigned(goverlayform.FVsEnabledCB) then
    AssertFalse('FVsEnabledCB follows master toggle OFF when vkSumi.conf missing', goverlayform.FVsEnabledCB.Checked);

  goverlayform.FActiveGameName := '';
end;

procedure TGoverlayGuiTests.TestGameCardClickSynchronizesAllToolPaths;
var
  Panel: TPanel;
  ExpectedDir: string;
  OldRuntimeProfile: Boolean;
begin
  OldRuntimeProfile := goverlayform.FRuntimeProfile;
  goverlayform.FRuntimeProfile := False;
  Panel := TPanel.Create(nil);
  try
    Panel.Hint := 'PathSyncGameTest';
    goverlayform.GameCardClick(Panel);

    ExpectedDir := goverlayform.GetGameConfigDir('PathSyncGameTest');
    AssertEquals('MANGOHUDCFGFILE set on game card click', ExpectedDir + 'MangoHud.conf', MANGOHUDCFGFILE);
    AssertEquals('VKBASALTCFGFILE set on game card click', ExpectedDir + 'vkBasalt.conf', VKBASALTCFGFILE);
    AssertEquals('VKSUMICFGFILE set on game card click', ExpectedDir + 'vkSumi.conf', VKSUMICFGFILE);
    AssertFalse('goverlaybarPanel is hidden on game card click', goverlayform.goverlaybarPanel.Visible);
    AssertFalse('FFADock is hidden in Game Hub after game card click', goverlayform.FFADock.Visible);
  finally
    Panel.Free;
    goverlayform.FRuntimeProfile := OldRuntimeProfile;
    goverlayform.gamesLabelClick(nil);
  end;
end;

procedure TGoverlayGuiTests.TestGameCardClickRestoresMangoHudTabVisibility;
var
  Panel: TPanel;
begin
  // 1. Visit OptiScaler, which hides MangoHud tabs
  goverlayform.optiscalerLabelClick(nil);
  AssertFalse('presetTabSheet hidden on OptiScaler', goverlayform.presetTabSheet.TabVisible);
  AssertFalse('visualTabSheet hidden on OptiScaler', goverlayform.visualTabSheet.TabVisible);
  AssertFalse('performanceTabSheet hidden on OptiScaler', goverlayform.performanceTabSheet.TabVisible);
  AssertFalse('metricsTabSheet hidden on OptiScaler', goverlayform.metricsTabSheet.TabVisible);
  AssertFalse('extrasTabSheet hidden on OptiScaler', goverlayform.extrasTabSheet.TabVisible);

  // 2. Return to Games tab
  goverlayform.gamesLabelClick(nil);
  AssertFalse('presetTabSheet remains hidden on Games tab', goverlayform.presetTabSheet.TabVisible);

  // 3. Click a game card: opens the Game Hub in the Games tab
  Panel := TPanel.Create(nil);
  try
    Panel.Hint := 'TabVisGameTest';
    goverlayform.GameCardClick(Panel);
    AssertTrue('Game Hub keeps Games tab visible after game card click', goverlayform.gamesTabSheet.TabVisible);
    AssertTrue('Game Hub is the active page after game card click',
      goverlayform.goverlayPageControl.ActivePage = goverlayform.gamesTabSheet);

    // 4. Entering MangoHud from the Game Hub restores all 5 MangoHud tabs
    goverlayform.mangohudLabelClick(nil);
    AssertTrue('goverlayPageControl.ShowTabs is True after MangoHud click', goverlayform.goverlayPageControl.ShowTabs);
    AssertTrue('presetTabSheet is visible after MangoHud click', goverlayform.presetTabSheet.TabVisible);
    AssertTrue('visualTabSheet is visible after MangoHud click', goverlayform.visualTabSheet.TabVisible);
    AssertTrue('performanceTabSheet is visible after MangoHud click', goverlayform.performanceTabSheet.TabVisible);
    AssertTrue('metricsTabSheet is visible after MangoHud click', goverlayform.metricsTabSheet.TabVisible);
    AssertTrue('extrasTabSheet is visible after MangoHud click', goverlayform.extrasTabSheet.TabVisible);

    // Verify non-MangoHud tabs are hidden
    AssertFalse('gamesTabSheet is hidden after MangoHud click', goverlayform.gamesTabSheet.TabVisible);
    AssertFalse('vkbasaltTabSheet is hidden after MangoHud click', goverlayform.vkbasalttabsheet.TabVisible);
    AssertFalse('vksumiTabSheet is hidden after MangoHud click', goverlayform.vksumiTabSheet.TabVisible);
    AssertFalse('optiscalertabsheet is hidden after MangoHud click', goverlayform.optiscalertabsheet.TabVisible);
    AssertFalse('losslessScalingTabSheet is hidden after MangoHud click', goverlayform.losslessScalingTabSheet.TabVisible);
    AssertFalse('tweakstabsheet is hidden after MangoHud click', goverlayform.tweakstabsheet.TabVisible);
    AssertFalse('FHomeTabSheet is hidden after MangoHud click', goverlayform.FHomeTabSheet.TabVisible);

    // Verify active page is presetTabSheet
    AssertTrue('presetTabSheet is active page after MangoHud click', goverlayform.goverlayPageControl.ActivePage = goverlayform.presetTabSheet);
  finally
    Panel.Free;
    goverlayform.FActiveGameName := '';
    goverlayform.FActiveGamePath := '';
    goverlayform.FNavActive := 0;
    goverlayform.gamesLabelClick(nil);
  end;
end;

procedure TGoverlayGuiTests.TestVkBasaltRestoreDefaults;
begin
  goverlayform.vkbasaltLabel.OnClick(goverlayform.vkbasaltLabel);
  goverlayform.acteffectsListBox.Items.Clear;
  goverlayform.acteffectsListBox.Items.Add('Shaders/ColorMatrix.fx');
  goverlayform.casTrackBar.Position := 8;

  AssertEquals('acteffectsListBox has item before restore', 1, goverlayform.acteffectsListBox.Items.Count);
  AssertEquals('casTrackBar is 8 before restore', 8, goverlayform.casTrackBar.Position);

  goverlayform.VkRestoreBtnClick(goverlayform.FVkRestoreBtn);

  AssertEquals('acteffectsListBox cleared by restore defaults', 0, goverlayform.acteffectsListBox.Items.Count);
  AssertEquals('casTrackBar reset to 0 by restore defaults', 0, goverlayform.casTrackBar.Position);
  AssertEquals('fxaaTrackBar reset to 0 by restore defaults', 0, goverlayform.fxaaTrackBar.Position);
end;

procedure TGoverlayGuiTests.TestVkBasaltPipelineCardVisibleAndBounds;
begin
  NavigateVkBasaltTab;
  AssertTrue('FVkPipelineCard is assigned', Assigned(goverlayform.FVkPipelineCard));
  AssertTrue('FVkPipelineCard is visible', goverlayform.FVkPipelineCard.Visible);
  AssertTrue('FVkPipelinePB is assigned', Assigned(goverlayform.FVkPipelinePB));

  // Assert cards layout for vkBasalt method:
  AssertFalse('ToggleCard is hidden in vkBasalt mode', goverlayform.FVkToggleCard.Visible);
  AssertTrue('MethodCard spans full width',
    TReshadeTabHelper(goverlayform.FReshadeHelper).MethodCard.Width >= goverlayform.reshadeTabSheet.ClientWidth - 20);
  AssertTrue('ReshadeCard is below MethodCard',
    goverlayform.FVkReshadeCard.Top >= TReshadeTabHelper(goverlayform.FReshadeHelper).MethodCard.Top + TReshadeTabHelper(goverlayform.FReshadeHelper).MethodCard.Height);
  // Pipeline card is below Builtin card
  AssertTrue('PipelineCard is below BuiltinCard',
    goverlayform.FVkPipelineCard.Top >= goverlayform.FVkBuiltinCard.Top + goverlayform.FVkBuiltinCard.Height);
  // StatusCard is hidden in vkBasalt mode
  AssertFalse('StatusCard is hidden in vkBasalt mode',
    TReshadeTabHelper(goverlayform.FReshadeHelper).StatusCard.Visible);
  // PipelineCard is at the bottom of the tab view
  AssertTrue('PipelineCard is at the bottom of the tab view',
    goverlayform.FVkPipelineCard.Top + goverlayform.FVkPipelineCard.Height <= goverlayform.FVkPipelineCard.Parent.Height);
  AssertTrue('BuiltinCard is compact (Height >= 148)',
    goverlayform.FVkBuiltinCard.Height >= 148);
  AssertTrue('LUT controls assigned and visible',
    Assigned(goverlayform.FVkLutPathEdit) and Assigned(goverlayform.FVkLutBrowseBtn) and Assigned(goverlayform.FVkLutClearBtn));
  AssertTrue('LUT controls contained within BuiltinCard',
    goverlayform.FVkLutPathEdit.Top + goverlayform.FVkLutPathEdit.Height <= goverlayform.FVkBuiltinCard.Height);
end;

procedure TGoverlayGuiTests.TestVkBasaltPipelineInteractions;
var
  Helper: TVkBasaltTabHelper;
begin
  NavigateVkBasaltTab;
  Helper := TVkBasaltTabHelper(goverlayform.FBasaltHelper);
  AssertTrue('FBasaltHelper assigned', Assigned(Helper));

  // Start fresh
  Helper.VkRestoreBtnClick(goverlayform.FVkRestoreBtn);
  AssertEquals('Pipeline empty after restore', 0, goverlayform.FPipelineEffects.Count);

  // Enable CAS then FXAA then SMAA
  goverlayform.casTrackBar.Position := 5;
  goverlayform.fxaaTrackBar.Position := 7;
  goverlayform.smaaTrackBar.Position := 3;

  AssertEquals('Pipeline has 3 effects', 3, goverlayform.FPipelineEffects.Count);
  AssertEquals('Effect 0 is cas', 'cas', goverlayform.FPipelineEffects[0]);
  AssertEquals('Effect 1 is fxaa', 'fxaa', goverlayform.FPipelineEffects[1]);
  AssertEquals('Effect 2 is smaa', 'smaa', goverlayform.FPipelineEffects[2]);

  // Move smaa to index 0 (execution order: smaa -> cas -> fxaa)
  Helper.MovePipelineEffect(2, 0);
  AssertEquals('Effect 0 moved to smaa', 'smaa', goverlayform.FPipelineEffects[0]);
  AssertEquals('Effect 1 is now cas', 'cas', goverlayform.FPipelineEffects[1]);
  AssertEquals('Effect 2 is now fxaa', 'fxaa', goverlayform.FPipelineEffects[2]);

  // Disable cas via pipeline remove button / DisablePipelineEffect
  Helper.DisablePipelineEffect('cas');
  AssertEquals('Pipeline now has 2 effects', 2, goverlayform.FPipelineEffects.Count);
  AssertEquals('Effect 0 is smaa', 'smaa', goverlayform.FPipelineEffects[0]);
  AssertEquals('Effect 1 is fxaa', 'fxaa', goverlayform.FPipelineEffects[1]);
  AssertEquals('casTrackBar reset to 0 after disable', 0, goverlayform.casTrackBar.Position);

  // Restore defaults
  Helper.VkRestoreBtnClick(goverlayform.FVkRestoreBtn);
  AssertEquals('Pipeline cleared on restore defaults', 0, goverlayform.FPipelineEffects.Count);
end;

procedure TGoverlayGuiTests.TestVkBasaltLutInteractions;
var
  Helper: TVkBasaltTabHelper;
  ConfPath, Content: string;
begin
  NavigateVkBasaltTab;
  Helper := TVkBasaltTabHelper(goverlayform.FBasaltHelper);
  AssertTrue('FBasaltHelper assigned', Assigned(Helper));
  ConfPath := IsolatedHome + '/.config/vkBasalt/vkBasalt.conf';

  // Start fresh
  Helper.VkRestoreBtnClick(goverlayform.FVkRestoreBtn);
  AssertEquals('LUT path is empty after restore', '', goverlayform.FVkLutPathEdit.Text);
  AssertEquals('lut not in pipeline after restore', -1, goverlayform.FPipelineEffects.IndexOf('lut'));

  // Simulate setting a LUT file
  goverlayform.FVkLutPathEdit.Text := '/path/to/my_grade.cube';
  Helper.AddEffectToPipeline('lut');
  AssertTrue('lut is in pipeline', goverlayform.FPipelineEffects.IndexOf('lut') >= 0);

  // Verify pipeline chip painting renders 'LUT' without crashing
  Helper.VkPipelineCardPaint(goverlayform.FVkPipelinePB);

  // Save config and verify lutFile and effects = lut
  goverlayform.saveBitBtn.OnClick(goverlayform.saveBitBtn);
  Content := ReadFileText(ConfPath);
  AssertTrue('vkBasalt.conf contains lutFile', Pos('lutFile = "/path/to/my_grade.cube"', Content) > 0);
  AssertTrue('vkBasalt.conf contains lut effect', Pos('lut', Content) > 0);

  // Disable via pipeline close button
  Helper.DisablePipelineEffect('lut');
  AssertEquals('LUT path cleared after disable', '', goverlayform.FVkLutPathEdit.Text);
  AssertEquals('lut removed from pipeline after disable', -1, goverlayform.FPipelineEffects.IndexOf('lut'));

  // Re-add and test Clear button
  goverlayform.FVkLutPathEdit.Text := '/path/to/test.png';
  Helper.AddEffectToPipeline('lut');
  AssertEquals('lut in pipeline', 0, goverlayform.FPipelineEffects.IndexOf('lut'));
  Helper.VkLutClearBtnClick(goverlayform.FVkLutClearBtn);
  AssertEquals('LUT path cleared after ClearBtnClick', '', goverlayform.FVkLutPathEdit.Text);
  AssertEquals('lut removed from pipeline after ClearBtnClick', -1, goverlayform.FPipelineEffects.IndexOf('lut'));

  // Test Restore Defaults
  goverlayform.FVkLutPathEdit.Text := '/path/to/another.cube';
  Helper.AddEffectToPipeline('lut');
  Helper.VkRestoreBtnClick(goverlayform.FVkRestoreBtn);
  AssertEquals('LUT path cleared on restore defaults', '', goverlayform.FVkLutPathEdit.Text);
  AssertEquals('lut removed from pipeline on restore defaults', -1, goverlayform.FPipelineEffects.IndexOf('lut'));
end;

procedure TGoverlayGuiTests.TestVkBasaltPipelineScrollOnManyEffects;
var
  Helper: TVkBasaltTabHelper;
  i: Integer;
  Handled: Boolean;
begin
  NavigateVkBasaltTab;
  Helper := TVkBasaltTabHelper(goverlayform.FBasaltHelper);
  Helper.VkRestoreBtnClick(goverlayform.FVkRestoreBtn);

  // Add 10 effects so content overflows card width
  for i := 1 to 10 do
    Helper.AddEffectToPipeline('ShaderEffect' + IntToStr(i));

  // Trigger painting to compute dimensions and scrollbar status
  Helper.VkPipelineCardPaint(goverlayform.FVkPipelinePB);

  AssertTrue('FVkPipelineSB is assigned', Assigned(goverlayform.FVkPipelineSB));
  AssertTrue('FVkPipelineSB is visible when many effects overflow', goverlayform.FVkPipelineSB.Visible);
  AssertTrue('FVkPipelineSB.Max > 0', goverlayform.FVkPipelineSB.Max > 0);

  // Test mouse wheel horizontal scrolling
  Handled := False;
  goverlayform.FVkPipelineScrollPos := 0;
  Helper.VkPipelineCardMouseWheel(goverlayform.FVkPipelinePB, [], -120, Point(100, 10), Handled);

  AssertTrue('Wheel scrolling was handled', Handled);
  AssertTrue('Scroll position increased after wheel event', goverlayform.FVkPipelineScrollPos > 0);

  // Small high-resolution deltas must not truncate to zero.
  goverlayform.FVkPipelineScrollPos := 0;
  Handled := False;
  Helper.VkPipelineCardMouseWheel(goverlayform.FVkPipelinePB, [], -4, Point(100, 10), Handled);
  AssertTrue('Small wheel delta handled', Handled);
  AssertEquals('Small wheel delta still advances one pixel', 1, goverlayform.FVkPipelineScrollPos);

  // Restore defaults cleans up scrollbar and list
  Helper.VkRestoreBtnClick(goverlayform.FVkRestoreBtn);
  AssertEquals('Pipeline scroll pos reset to 0', 0, goverlayform.FVkPipelineScrollPos);
  AssertFalse('FVkPipelineSB hidden after restore defaults', goverlayform.FVkPipelineSB.Visible);
end;

procedure TGoverlayGuiTests.TestVkBasaltShadersListDeduplicationAndExclusions;
var
  MockRepo: string;
  LB: TListBox;
  SL: TStringList;
  i, BloomCount, AsciiCount: Integer;
  ItemName: string;
begin
  MockRepo := IsolatedHome + '/mock_reshade_shaders';
  ForceDirectories(MockRepo + '/Shaders');
  ForceDirectories(MockRepo + '/Custom');

  SL := TStringList.Create;
  try
    SL.Text := '// test';
    SL.SaveToFile(MockRepo + '/Shaders/ASCII.fx');
    SL.SaveToFile(MockRepo + '/Shaders/Bloom.fx');
    SL.SaveToFile(MockRepo + '/Shaders/Bloom.fxh');
    SL.SaveToFile(MockRepo + '/Custom/Bloom.fx');
    SL.SaveToFile(MockRepo + '/Shaders/ReShade.fxh');
    SL.SaveToFile(MockRepo + '/Shaders/DrawText.fxh');
    SL.SaveToFile(MockRepo + '/Shaders/FXAA.fx');
    SL.SaveToFile(MockRepo + '/Shaders/FXAA.fxh');
    SL.SaveToFile(MockRepo + '/Shaders/SMAA.fx');
    SL.SaveToFile(MockRepo + '/Shaders/SMAA.fxh');
    SL.SaveToFile(MockRepo + '/Shaders/LUT.fx');
    SL.SaveToFile(MockRepo + '/Shaders/MultiLUT.fx');
  finally
    SL.Free;
  end;

  LB := TListBox.Create(nil);
  try
    ListFilesToListBox(MockRepo, LB, ['.fx', '.glsl']);

    BloomCount := 0;
    AsciiCount := 0;
    for i := 0 to LB.Items.Count - 1 do
    begin
      ItemName := ChangeFileExt(ExtractFileName(LB.Items[i]), '');
      AssertFalse('FXAA must be excluded from ReShade effects list', SameText(ItemName, 'fxaa'));
      AssertFalse('SMAA must be excluded from ReShade effects list', SameText(ItemName, 'smaa'));
      AssertFalse('LUT must be excluded from ReShade effects list', SameText(ItemName, 'lut'));
      AssertFalse('ReShade header must be excluded', SameText(ItemName, 'reshade'));
      AssertFalse('DrawText header must be excluded', SameText(ItemName, 'drawtext'));
      if SameText(ItemName, 'bloom') then Inc(BloomCount);
      if SameText(ItemName, 'ascii') then Inc(AsciiCount);
    end;

    AssertEquals('Bloom appears exactly once', 1, BloomCount);
    AssertEquals('ASCII appears exactly once', 1, AsciiCount);
    AssertTrue('MultiLUT is preserved', LB.Items.IndexOf('Shaders/MultiLUT.fx') >= 0);
  finally
    LB.Free;
  end;
end;

procedure TGoverlayGuiTests.TestMissingDependencyWarningBanners;
begin
  try
    // 1. Test MangoHud missing banner and control deactivation
    goverlayform.FMockMangoHudInstalled := 0; // force missing
    goverlayform.mangohudLabelClick(nil);

    AssertTrue('FMangoHudMissingBanner is assigned when MangoHud is missing',
      Assigned(goverlayform.FMangoHudMissingBanner));
    AssertTrue('FMangoHudMissingBanner is visible when MangoHud is missing',
      goverlayform.FMangoHudMissingBanner.Visible);
    AssertFalse('Save button is disabled when MangoHud is missing',
      goverlayform.saveBitBtn.Enabled);
    AssertFalse('presetTabSheet is disabled when MangoHud is missing',
      goverlayform.presetTabSheet.Enabled);
    AssertTrue('FMangoHudMissingBanner remains enabled',
      goverlayform.FMangoHudMissingBanner.Enabled);

    // 2. Test Re-check restores enabled state when MangoHud is installed
    goverlayform.FMockMangoHudInstalled := 1; // force installed
    goverlayform.RecheckDependenciesClick(nil);

    AssertFalse('FMangoHudMissingBanner is hidden after re-check detects MangoHud',
      goverlayform.FMangoHudMissingBanner.Visible);
    AssertTrue('Save button is re-enabled when MangoHud is installed',
      goverlayform.saveBitBtn.Enabled);
    AssertTrue('presetTabSheet is re-enabled when MangoHud is installed',
      goverlayform.presetTabSheet.Enabled);

    // 3. Test vkBasalt missing banner on Post processing rmVkBasalt method
    goverlayform.FNavToolEnabled[1] := True;
    goverlayform.FMockVkBasaltInstalled := 0; // force missing
    goverlayform.vkbasaltLabelClick(nil);
    TReshadeTabHelper(goverlayform.FReshadeHelper).SelectMethod(rmVkBasalt);

    AssertTrue('FVkBasaltMissingBanner is assigned when vkBasalt is missing',
      Assigned(goverlayform.FVkBasaltMissingBanner));
    AssertTrue('FVkBasaltMissingBanner is visible when vkBasalt method is selected and missing',
      goverlayform.FVkBasaltMissingBanner.Visible);
    AssertTrue('FVkBasaltMissingBanner is positioned above MethodCard at top of tab',
      goverlayform.FVkBasaltMissingBanner.Top < TReshadeTabHelper(goverlayform.FReshadeHelper).MethodCard.Top);
    AssertFalse('Save button is disabled when vkBasalt is missing',
      goverlayform.saveBitBtn.Enabled);
    AssertFalse('FVkReshadeCard is disabled when vkBasalt is missing',
      goverlayform.FVkReshadeCard.Enabled);

    // 4. Test switching away to ReShade method hides vkBasalt banner
    TReshadeTabHelper(goverlayform.FReshadeHelper).SelectMethod(rmReshade);
    AssertFalse('FVkBasaltMissingBanner is hidden when switching to ReShade method',
      goverlayform.FVkBasaltMissingBanner.Visible);
    AssertTrue('Save button is enabled for ReShade method',
      goverlayform.saveBitBtn.Enabled);

    // 5. Test View Status navigation
    goverlayform.ViewStatusClick(nil);
    AssertTrue('ViewStatus navigates to HomeTabSheet',
      goverlayform.goverlayPageControl.ActivePage = goverlayform.FHomeTabSheet);

    // 6. Test vkSumi missing banner on Post processing vkSumi tab
    goverlayform.FMockVkSumiInstalled := 0; // force missing
    NavigateVkSumiTab;

    AssertTrue('FVkSumiMissingBanner is assigned when vkSumi is missing',
      Assigned(goverlayform.FVkSumiMissingBanner));
    AssertTrue('FVkSumiMissingBanner is visible when vkSumi is missing',
      goverlayform.FVkSumiMissingBanner.Visible);
    AssertFalse('Save button is disabled when vkSumi is missing',
      goverlayform.saveBitBtn.Enabled);

    // Recheck restores when vkSumi is installed
    goverlayform.FMockVkSumiInstalled := 1;
    goverlayform.RecheckDependenciesClick(nil);
    AssertFalse('FVkSumiMissingBanner is hidden after re-check detects vkSumi',
      goverlayform.FVkSumiMissingBanner.Visible);
    AssertTrue('Save button is re-enabled when vkSumi is installed',
      goverlayform.saveBitBtn.Enabled);

    // 7. Test Tweaks banner is hidden by default and only shows on hover over missing items
    goverlayform.tweaksLabelClick(nil);

    // Initial state on Tweaks tab: banner is hidden
    if Assigned(goverlayform.FTweaksMissingBanner) then
      AssertFalse('FTweaksMissingBanner is hidden by default when navigating to Tweaks tab',
        goverlayform.FTweaksMissingBanner.Visible);

    // Simulate hovering over GameMode item
    goverlayform.ShowTweaksMissingBanner('GameMode is not installed', 'Test desc');
    AssertTrue('FTweaksMissingBanner is assigned when hover triggers banner',
      Assigned(goverlayform.FTweaksMissingBanner));
    AssertTrue('FTweaksMissingBanner is visible on hover',
      goverlayform.FTweaksMissingBanner.Visible);

    // Mouse leave / moving away hides unpinned banner
    goverlayform.TweaksMD3MouseLeave(nil);
    AssertFalse('FTweaksMissingBanner is hidden on mouse leave',
      goverlayform.FTweaksMissingBanner.Visible);

    // Pinned banner (simulating click on uninstalled GameMode) survives mouse leave
    goverlayform.ShowTweaksMissingBanner('GameMode is not installed', 'Test desc', True);
    AssertTrue('FTweaksBannerPinned is true when pinned', goverlayform.FTweaksBannerPinned);
    AssertTrue('FTweaksMissingBanner is visible when pinned',
      goverlayform.FTweaksMissingBanner.Visible);
    goverlayform.TweaksMD3MouseLeave(nil);
    AssertTrue('Pinned FTweaksMissingBanner remains visible on mouse leave',
      goverlayform.FTweaksMissingBanner.Visible);

    // Re-check clears pinned state and hides Tweaks banner
    goverlayform.RecheckDependenciesClick(nil);
    AssertFalse('FTweaksBannerPinned cleared after re-check', goverlayform.FTweaksBannerPinned);
    AssertFalse('FTweaksMissingBanner hidden after re-check',
      goverlayform.FTweaksMissingBanner.Visible);

    // 8. Test DLSS-NR missing model banner
    goverlayform.optiscalerLabelClick(nil);
    goverlayform.FMockDlssNrModelReady := 0; // force missing
    goverlayform.dlssnrRadioButton.Checked := True;
    goverlayform.dlssnrRadioButtonClick(nil);

    AssertTrue('FDlssNrMissingBanner is assigned when DLSS-NR model is missing',
      Assigned(goverlayform.FDlssNrMissingBanner));
    AssertTrue('FDlssNrMissingBanner is visible when DLSS-NR method is selected and model is missing',
      goverlayform.FDlssNrMissingBanner.Visible);
    AssertTrue('FDlssNrMissingBanner is positioned above FOsUpscalerCard',
      goverlayform.FDlssNrMissingBanner.Top < goverlayform.FOsUpscalerCard.Top);

    // Switching away to OptiScaler hides the DLSS-NR banner
    goverlayform.optiscalerRadioButton.Checked := True;
    goverlayform.optiscalerRadioButtonClick(nil);
    AssertFalse('FDlssNrMissingBanner is hidden when switching to OptiScaler method',
      goverlayform.FDlssNrMissingBanner.Visible);

    // 9. Test Frame Interpolation missing banner
    goverlayform.optiscalerLabelClick(nil);
    goverlayform.goverlayPageControl.ActivePage := goverlayform.losslessScalingTabSheet;
    goverlayform.losslessScalingTabSheetShow(nil);
    TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper).SetInterpolationMethod(imLsfg);
    goverlayform.UpdateToolMissingDependencyBanners;
    AssertTrue('FLosslessMissingBanner is assigned when lsfg-vk is missing',
      Assigned(goverlayform.FLosslessMissingBanner));
    AssertTrue('FLosslessMissingBanner is visible when lsfg-vk is selected and not installed',
      goverlayform.FLosslessMissingBanner.Visible);
    AssertTrue('FLosslessMissingBanner positioned above MethodCard',
      goverlayform.FLosslessMissingBanner.Top < TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper).MethodCard.Top);

    // Switching to None hides the banner
    TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper).SetInterpolationMethod(imNone);
    AssertFalse('FLosslessMissingBanner is hidden when method is None',
      goverlayform.FLosslessMissingBanner.Visible);

    // 10. Test Upscalers missing banner for OptiScaler
    goverlayform.goverlayPageControl.ActivePage := goverlayform.optiscalerTabSheet;
    goverlayform.optiscalerTabSheetShow(nil);
    goverlayform.optiscalerRadioButton.Checked := True;
    goverlayform.optiscalerRadioButtonClick(nil);
    if not goverlayform.IsOptiScalerInstalled then
    begin
      AssertTrue('FOptiMissingBanner is assigned when OptiScaler is missing',
        Assigned(goverlayform.FOptiMissingBanner));
      AssertTrue('FOptiMissingBanner is visible when OptiScaler is selected and not installed',
        goverlayform.FOptiMissingBanner.Visible);
    end;
    goverlayform.noneUpscalerRadioButton.Checked := True;
    goverlayform.noneUpscalerRadioButtonClick(nil);
    AssertFalse('FOptiMissingBanner is hidden when method is None',
      Assigned(goverlayform.FOptiMissingBanner) and goverlayform.FOptiMissingBanner.Visible);
  finally
    goverlayform.FMockMangoHudInstalled := -1;
    goverlayform.FMockVkBasaltInstalled := -1;
    goverlayform.FMockVkSumiInstalled := -1;
    goverlayform.FMockDlssNrModelReady := -1;
    goverlayform.UpdateToolMissingDependencyBanners;
  end;
end;

procedure TGoverlayGuiTests.TestPerformanceFiltersLayoutOnResize;
begin
  goverlayform.mangohudLabel.OnClick(goverlayform.mangohudLabel);
  goverlayform.performanceTabSheet.Show;

  AssertTrue('afTrackBar is horizontal', goverlayform.afTrackBar.Orientation = trHorizontal);
  AssertTrue('mipmapTrackBar is horizontal', goverlayform.mipmapTrackBar.Orientation = trHorizontal);

  // Validate original 2-card 2-row structure
  AssertTrue('FPerfCards[0] (Row 1: Information & VSYNC) is assigned', Assigned(goverlayform.FPerfCards[0]));
  AssertTrue('FPerfCards[1] (Row 2: Limiters & Filters) is assigned', Assigned(goverlayform.FPerfCards[1]));

  // Test at normal width (960x650)
  goverlayform.ReflowPerformanceTab(960, 650);
  AssertEquals('Row 1 Card Top is 4', 4, goverlayform.FPerfCards[0].Top);
  AssertEquals('Row 1 Card Height is 185', 185, goverlayform.FPerfCards[0].Height);
  AssertEquals('Row 2 Card Top is 197', 197, goverlayform.FPerfCards[1].Top);
  AssertEquals('Row 2 Card Height is 170', 170, goverlayform.FPerfCards[1].Height);

  AssertTrue('afTrackBar is above mipmapLabel at normal width',
    goverlayform.afTrackBar.Top + goverlayform.afTrackBar.Height < goverlayform.mipmapLabel.Top);
  AssertEquals('afTrackBar aligns with afLabel at normal width',
    goverlayform.afLabel.Left, goverlayform.afTrackBar.Left);
  AssertEquals('afLabel and mipmapLabel align at normal width',
    goverlayform.afLabel.Left, goverlayform.mipmapLabel.Left);
  AssertEquals('afTrackBar and mipmapTrackBar align at normal width',
    goverlayform.afTrackBar.Left, goverlayform.mipmapTrackBar.Left);
  AssertTrue('afvalueLabel is right of afTrackBar at normal width',
    goverlayform.afvalueLabel.Left >= goverlayform.afTrackBar.Left + goverlayform.afTrackBar.Width);
  AssertTrue('mipmapvalueLabel is right of mipmapTrackBar at normal width',
    goverlayform.mipmapvalueLabel.Left >= goverlayform.mipmapTrackBar.Left + goverlayform.mipmapTrackBar.Width);

  // Test at maximized width (1920x1080)
  goverlayform.ReflowPerformanceTab(1920, 1080);
  AssertTrue('FPerfBgPanel expands in maximized window', goverlayform.FPerfBgPanel.Height >= 1000);
  AssertTrue('afTrackBar is above mipmapLabel at maximized width',
    goverlayform.afTrackBar.Top + goverlayform.afTrackBar.Height < goverlayform.mipmapLabel.Top);
  AssertEquals('afTrackBar aligns with afLabel at maximized width',
    goverlayform.afLabel.Left, goverlayform.afTrackBar.Left);
  AssertEquals('afLabel and mipmapLabel align at maximized width',
    goverlayform.afLabel.Left, goverlayform.mipmapLabel.Left);
  AssertEquals('afTrackBar and mipmapTrackBar align at maximized width',
    goverlayform.afTrackBar.Left, goverlayform.mipmapTrackBar.Left);
  AssertEquals('mipmapTrackBar aligns with mipmapLabel at maximized width',
    goverlayform.mipmapLabel.Left, goverlayform.mipmapTrackBar.Left);
  AssertTrue('afvalueLabel is right of afTrackBar at maximized width',
    goverlayform.afvalueLabel.Left >= goverlayform.afTrackBar.Left + goverlayform.afTrackBar.Width);
  AssertTrue('mipmapvalueLabel is right of mipmapTrackBar at maximized width',
    goverlayform.mipmapvalueLabel.Left >= goverlayform.mipmapTrackBar.Left + goverlayform.mipmapTrackBar.Width);
end;

procedure TGoverlayGuiTests.TestPerformanceVkNemuControlsAndLaunchEnv;
var
  EnvStr: string;
begin
  goverlayform.mangohudLabel.OnClick(goverlayform.mangohudLabel);
  goverlayform.performanceTabSheet.Show;

  // Verify controls exist in FPerfLimitSec
  AssertNotNull('FVkNemuSectionLbl is assigned', goverlayform.FVkNemuSectionLbl);
  AssertNotNull('FVkNemuToggle is assigned', goverlayform.FVkNemuToggle);
  AssertNotNull('FVkNemuIdleFpsSpin is assigned', goverlayform.FVkNemuIdleFpsSpin);
  AssertNotNull('FVkNemuTimeoutSpin is assigned', goverlayform.FVkNemuTimeoutSpin);
  AssertEquals('vkNemu timeout limit', 600, goverlayform.FVkNemuTimeoutSpin.MaxValue);
  AssertNotNull('FVkNemuInputCombo is assigned', goverlayform.FVkNemuInputCombo);
  AssertNotNull('FVkNemuUnfocusedToggle is assigned', goverlayform.FVkNemuUnfocusedToggle);
  AssertNotNull('FVkNemuDelaySpin is assigned', goverlayform.FVkNemuDelaySpin);

  // Both Wake Input (combo) and Delay (spin) must have the exact same height
  AssertEquals('FVkNemuInputCombo and FVkNemuDelaySpin must have matching height',
    goverlayform.FVkNemuDelaySpin.Height, goverlayform.FVkNemuInputCombo.Height);

  // When disabled, GetVkNemuLaunchEnv should suppress layer
  goverlayform.FVkNemuToggle.Checked := False;
  goverlayform.VkNemuToggleChange(nil);
  EnvStr := goverlayform.GetVkNemuLaunchEnv;
  AssertTrue('GetVkNemuLaunchEnv returns disable token when off', Pos('DISABLE_VKNEMU=1', EnvStr) > 0);
  AssertFalse('Child controls disabled when toggle off', goverlayform.FVkNemuIdleFpsSpin.Enabled);

  goverlayform.SetControlTreeEnabled(goverlayform.performanceTabSheet, True);
  AssertFalse('Child controls stay disabled after SetControlTreeEnabled when vkNemu off',
    goverlayform.FVkNemuIdleFpsSpin.Enabled);

  // When enabled, values should be exported
  goverlayform.FVkNemuToggle.Checked := True;
  goverlayform.VkNemuToggleChange(nil);
  AssertTrue('Child controls enabled when toggle on', goverlayform.FVkNemuIdleFpsSpin.Enabled);

  goverlayform.FVkNemuIdleFpsSpin.Value := 45;
  goverlayform.FVkNemuTimeoutSpin.Value := 5;
  goverlayform.FVkNemuDelaySpin.Value := 3;
  goverlayform.FVkNemuInputCombo.ItemIndex := 1; // keyboard

  EnvStr := goverlayform.GetVkNemuLaunchEnv;
  AssertTrue('VKNEMU=1 in launch env', Pos('VKNEMU=1', EnvStr) > 0);
  AssertTrue('VKNEMU_IDLE_FPS=45 in launch env', Pos('VKNEMU_IDLE_FPS=45', EnvStr) > 0);
  AssertTrue('VKNEMU_TIMEOUT=5 in launch env', Pos('VKNEMU_TIMEOUT=5', EnvStr) > 0);
  AssertTrue('VKNEMU_INPUT=keyboard in launch env', Pos('VKNEMU_INPUT=keyboard', EnvStr) > 0);
  AssertTrue('VKNEMU_DELAY=3 in launch env', Pos('VKNEMU_DELAY=3', EnvStr) > 0);

  // Test config persistence round-trip
  goverlayform.SaveVkNemuConfig;
  goverlayform.FLoadingConfig := True;
  goverlayform.FVkNemuIdleFpsSpin.Value := 20;
  goverlayform.FLoadingConfig := False;
  goverlayform.LoadVkNemuConfig;
  AssertEquals('Idle FPS restored from config', 45, goverlayform.FVkNemuIdleFpsSpin.Value);
  AssertEquals('Timeout restored from config', 5, goverlayform.FVkNemuTimeoutSpin.Value);
  AssertEquals('Delay restored from config', 3, goverlayform.FVkNemuDelaySpin.Value);
  AssertTrue('vkNemu remains enabled after load', goverlayform.FVkNemuToggle.Checked);

  // Issue #506 regression 1: MangoHud presets (Full / SetAllCheckBoxesToFalse) must not flip vkNemu
  goverlayform.FVkNemuCheckBox.Checked := False;
  goverlayform.VkNemuToggleChange(nil);
  goverlayform.fullBitBtnClick(nil);
  AssertFalse('Full preset must not enable vkNemu checkbox', goverlayform.FVkNemuCheckBox.Checked);
  AssertFalse('Full preset must not enable vkNemu toggle', goverlayform.FVkNemuToggle.Checked);

  goverlayform.FVkNemuCheckBox.Checked := True;
  goverlayform.VkNemuToggleChange(nil);
  goverlayform.SetAllCheckBoxesToFalse;
  AssertTrue('SetAllCheckBoxesToFalse must not disable vkNemu checkbox', goverlayform.FVkNemuCheckBox.Checked);
  AssertTrue('SetAllCheckBoxesToFalse must not disable vkNemu toggle', goverlayform.FVkNemuToggle.Checked);

  // Issue #506 regression 2 (Option A): disabling an ancestor keeps vkNemu unlocked when MODULE_VKNEMU is enabled
  TConfigManager.SetModuleEnabled(MODULE_VKNEMU, True);
  goverlayform.SetControlTreeEnabled(goverlayform.frameLimiterTabSheet, False);
  AssertTrue('frameLimiterTabSheet stays enabled for vkNemu ancestor chain', goverlayform.frameLimiterTabSheet.Enabled);
  AssertTrue('FVkNemuSec stays enabled when ancestor disabled', goverlayform.FVkNemuSec.Enabled);
  AssertTrue('FVkNemuToggleBtn stays enabled when ancestor disabled', goverlayform.FVkNemuToggleBtn.Enabled);
  goverlayform.SetControlTreeEnabled(goverlayform.frameLimiterTabSheet, True);

  // Issue #506 regression 3: disabling MODULE_VKNEMU locks FVkNemuSec
  TConfigManager.SetModuleEnabled(MODULE_VKNEMU, False);
  goverlayform.SetControlTreeEnabled(goverlayform.FVkNemuSec, True);
  AssertFalse('FVkNemuSec disabled when MODULE_VKNEMU disabled', goverlayform.FVkNemuSec.Enabled);
  AssertFalse('FVkNemuSectionLbl disabled when MODULE_VKNEMU disabled', goverlayform.FVkNemuSectionLbl.Enabled);
  TConfigManager.SetModuleEnabled(MODULE_VKNEMU, True);
  goverlayform.SetControlTreeEnabled(goverlayform.FVkNemuSec, True);

  // Issue #506 regression 4: per-game SaveVkNemuConfig must not leak into global goverlay.conf
  goverlayform.FVkNemuCheckBox.Checked := False;
  goverlayform.VkNemuToggleChange(nil);
  goverlayform.SaveVkNemuConfig;
  EnvStr := goverlayform.FActiveGameName;
  goverlayform.FActiveGameName := 'VkNemuIsolationTestGame';
  try
    goverlayform.FVkNemuCheckBox.Checked := True;
    goverlayform.VkNemuToggleChange(nil);
    goverlayform.SaveVkNemuConfig;
  finally
    goverlayform.FActiveGameName := EnvStr;
    goverlayform.FVkNemuCheckBox.Checked := False;
    goverlayform.VkNemuToggleChange(nil);
    goverlayform.SaveVkNemuConfig;
  end;
end;

procedure TGoverlayGuiTests.TestD3DCompilerOverrideDetection;
var
  Lib, GameDir, PfxDir: string;

  function Detects(const ARegLine: string): Boolean;
  var
    SL: TStringList;
  begin
    SL := TStringList.Create;
    try
      SL.Add('[Software\\Wine\\DllOverrides] 1797000000');
      SL.Add(ARegLine);
      SL.SaveToFile(PfxDir + 'user.reg');
    finally
      SL.Free;
    end;
    Result := IsD3DCompiler47Installed(GameDir, '999999');
  end;

begin
  Lib := IncludeTrailingPathDelimiter(GetTempDir) + 'goverlay_d3dc_' + IntToStr(GetProcessID) + '/steamapps';
  GameDir := Lib + '/common/SomeGame';
  PfxDir := Lib + '/compatdata/999999/pfx/';
  ForceDirectories(GameDir);
  ForceDirectories(PfxDir);
  try
    AssertTrue('plain override', Detects('"d3dcompiler_47"="native"'));
    AssertTrue('override written by protontricks', Detects('"*d3dcompiler_47"="native"'));
    AssertFalse('builtin override', Detects('"*d3dcompiler_47"="builtin"'));
    AssertFalse('other compiler version', Detects('"*d3dcompiler_43"="native"'));
  finally
    DeleteDirectory(ExtractFileDir(Lib), False);
  end;
end;

procedure TGoverlayGuiTests.CloseFinishDialog(Sender: TObject);
var
  i: Integer;
begin
  for i := 0 to Screen.FormCount - 1 do
    if (Screen.Forms[i] is TFinishDialogForm) and Screen.Forms[i].Visible then
      Screen.Forms[i].ModalResult := mrOk;
end;

procedure TGoverlayGuiTests.TestD3DCompilerOfferedOnApply;
var
  Helper: TReshadeTabHelper;
  Lib, GameDir, NativeGameDir, PfxDir, OldName, OldAppId, OldPath: string;
  Closer: TTimer;
  NativeMarker: TStringList;

  procedure SaveProfile(const AReshade, AProxy: string);
  var
    Ini: TIniFile;
  begin
    ForceDirectories(goverlayform.GetEffectiveConfigDir);
    Ini := TIniFile.Create(goverlayform.GetEffectiveConfigDir + 'bgmod.conf');
    try
      Ini.WriteString('Config', 'GOVERLAY_RESHADE', AReshade);
      Ini.WriteString('Config', 'RESHADE_DLL', AProxy);
    finally
      Ini.Free;
    end;
  end;

  // Clicks the dock's Apply button and returns how many offers it made
  function ClickApply(const AAppId: string): Integer;
  var
    Before: Integer;
  begin
    goverlayform.FActiveGameAppId := AAppId;
    Before := Helper.D3DCompilerOfferCount;
    goverlayform.DockFinishClick(nil);
    Result := Helper.D3DCompilerOfferCount - Before;
  end;

  procedure WritePrefix(const AAppId, ARegLine: string);
  var
    SL: TStringList;
  begin
    PfxDir := Lib + '/compatdata/' + AAppId + '/pfx/';
    ForceDirectories(PfxDir);
    SL := TStringList.Create;
    try
      SL.Add('[Software\\Wine\\DllOverrides]');
      SL.Add(ARegLine);
      SL.SaveToFile(PfxDir + 'user.reg');
    finally
      SL.Free;
    end;
  end;

begin
  Helper := TReshadeTabHelper(goverlayform.FReshadeHelper);
  Lib := IncludeTrailingPathDelimiter(GetTempDir) + 'goverlay_d3dapply_' + IntToStr(GetProcessID) + '/steamapps';
  GameDir := Lib + '/common/ApplyGame';
  ForceDirectories(GameDir);

  OldName := goverlayform.FActiveGameName;
  OldAppId := goverlayform.FActiveGameAppId;
  OldPath := goverlayform.FActiveGamePath;
  Closer := TTimer.Create(nil);
  try
    Closer.Interval := 50;
    Closer.OnTimer := @CloseFinishDialog;
    Closer.Enabled := True;

    goverlayform.FActiveGameName := 'ApplyGame';
    goverlayform.FActiveGamePath := GameDir;
    Helper.D3DCompilerAutoAnswer := mrNo;

    // ReShade was already enabled and nothing on its tab is touched
    SaveProfile('1', 'dxgi.dll');
    WritePrefix('999901', '');
    AssertEquals('offers on Apply', 1, ClickApply('999901'));
    AssertEquals('a declined offer is not repeated', 0, ClickApply('999901'));

    // No prefix yet, so the next Apply must check again
    AssertEquals('reports a missing prefix', 1, ClickApply('999902'));
    WritePrefix('999902', '');
    AssertEquals('offers once the prefix exists', 1, ClickApply('999902'));

    // Yes with nothing installed, as after a failed install
    Helper.D3DCompilerAutoAnswer := mrYes;
    WritePrefix('999903', '');
    AssertEquals('offers', 1, ClickApply('999903'));
    AssertEquals('offers again after a failed install', 1, ClickApply('999903'));

    WritePrefix('999904', '"*d3dcompiler_47"="native"');
    AssertEquals('installed compiler', 0, ClickApply('999904'));

    WritePrefix('999905', '');
    SaveProfile('0', 'dxgi.dll');
    AssertEquals('ReShade off', 0, ClickApply('999905'));
    SaveProfile('1', 'opengl32.dll');
    AssertEquals('OpenGL needs no DirectX compiler', 0, ClickApply('999905'));
    SaveProfile('1', 'dxgi.dll');
    AssertEquals('non-Steam game without an AppID', 0, ClickApply(''));

    // Native Linux game without a Proton prefix is skipped
    NativeGameDir := Lib + '/common/NativeGame';
    ForceDirectories(NativeGameDir);
    NativeMarker := TStringList.Create;
    try
      NativeMarker.SaveToFile(NativeGameDir + '/game.x86_64');
    finally
      NativeMarker.Free;
    end;
    goverlayform.FActiveGamePath := NativeGameDir;
    SaveProfile('1', 'dxgi.dll');
    AssertEquals('native Linux game without prefix is skipped', 0, ClickApply('999906'));
  finally
    Closer.Free;
    Helper.D3DCompilerAutoAnswer := 0;
    Helper.ResetD3DCompilerPromptState;
    DeleteFile(goverlayform.GetEffectiveConfigDir + 'bgmod.conf');
    goverlayform.FActiveGameName := OldName;
    goverlayform.FActiveGameAppId := OldAppId;
    goverlayform.FActiveGamePath := OldPath;
    DeleteDirectory(ExtractFileDir(Lib), False);
  end;
end;

procedure TGoverlayGuiTests.TestVkNemuInstallationAndIdempotency;
var
  TargetSoFile, TargetJsonFile: string;
begin
  TargetSoFile := IncludeTrailingPathDelimiter(GetGOverlayDataPath) + 'layers' + PathDelim + 'vknemu' + PathDelim + 'libVkLayer_vknemu.so';
  TargetJsonFile := GetUserVulkanImplicitDir + 'vknemu.json';

  // Perform install
  AssertTrue('CheckAndInstallVkNemu succeeds', CheckAndInstallVkNemu(False));
  AssertTrue('libVkLayer_vknemu.so exists', FileExists(TargetSoFile));
  AssertTrue('libVkLayer_vknemu.so is valid shared library', IsValidSharedLibrary(TargetSoFile, 10000));
  AssertTrue('vknemu.json exists', FileExists(TargetJsonFile));
  AssertTrue('IsVkNemuInstalled returns true', IsVkNemuInstalled);

  // Second run must be idempotent (must not delete the file)
  AssertTrue('Second call to CheckAndInstallVkNemu succeeds', CheckAndInstallVkNemu(False));
  AssertTrue('libVkLayer_vknemu.so still exists and is not deleted', FileExists(TargetSoFile));
  AssertTrue('IsVkNemuInstalled remains true', IsVkNemuInstalled);
end;

procedure TGoverlayGuiTests.TestFinishConfigurationDialogModernSteamUI;
var
  Dlg, Dlg2, Dlg3, DlgNonSteam: TFinishDialogForm;
  Bmp: TBitmap;
begin
  Dlg := TFinishDialogForm.Create(goverlayform, 'MANGOHUD=1 %command%', 'Control Ultimate Edition');
  Bmp := TBitmap.Create;
  try
    AssertTrue('Dialog is borderless (bsNone)', Dlg.BorderStyle = bsNone);
    AssertTrue('Dialog has no native border icons', Dlg.BorderIcons = []);
    AssertTrue('Dialog height is optimized', Dlg.Height <= 500);
    AssertTrue('Dialog KeyPreview is enabled for Escape key', Dlg.KeyPreview);
    AssertTrue('Platform switcher image list is created', Assigned(Dlg.PlatformImages));
    AssertTrue('Platform switcher has 4 icons', Dlg.PlatformImages.Count >= 4);
    AssertTrue('Steam button has icon assigned', (Dlg.SteamBtn.Images <> nil) or (not Dlg.SteamBtn.Glyph.Empty));
    AssertTrue('Heroic button has icon assigned', (Dlg.HeroicBtn.Images <> nil) or (not Dlg.HeroicBtn.Glyph.Empty));
    AssertTrue('Lutris button has icon assigned', (Dlg.LutrisBtn.Images <> nil) or (not Dlg.LutrisBtn.Glyph.Empty));
    AssertTrue('Bottles button has icon assigned', (Dlg.BottlesBtn.Images <> nil) or (not Dlg.BottlesBtn.Glyph.Empty));

    Bmp.SetSize(540, 180);
    // Exercise Steam painting and initial instructions
    Dlg.PaintAnimSteam(Bmp.Canvas, 540, 180);
    AssertTrue('Steam instructions contain Properties > General',
      Pos('Properties › General', Dlg.FStepsLabel.Caption) > 0);
    AssertTrue('Steam platform selected by default for regular games',
      Dlg.FPlatform = fpSteam);

    // Test non-steam game defaults to Heroic platform
    DlgNonSteam := TFinishDialogForm.Create(goverlayform, '/home/user/.local/share/goverlay/bgmod', 'Heroic Game', True);
    try
      AssertTrue('Non-steam game defaults to Heroic platform',
        DlgNonSteam.FPlatform = fpHeroic);
      AssertTrue('Non-steam dialog shows Heroic instructions initially',
        Pos('Settings › Advanced › scroll down to "Wrapper Command"', DlgNonSteam.FStepsLabel.Caption) > 0);
    finally
      DlgNonSteam.Free;
    end;

    // Switch to Heroic and exercise Heroic painting and modern Advanced tab instructions
    Dlg.HeroicBtnClick(nil);
    Dlg.PaintAnimHeroic(Bmp.Canvas, 540, 180);
    AssertTrue('Heroic instructions direct to Advanced tab',
      Pos('Settings › Advanced › scroll down to "Wrapper Command"', Dlg.FStepsLabel.Caption) > 0);
    AssertTrue('Heroic instructions direct to Wrapper field and plus button',
      Pos('Paste into the "Wrapper" field, click "+", and save', Dlg.FStepsLabel.Caption) > 0);

    // Verify BuildHeroicCommand strips quotes and %command%
    AssertEquals('Heroic command strips quotes and %command%',
      'MANGOHUD=1', Dlg.BuildHeroicCommand);

    Dlg2 := TFinishDialogForm.Create(goverlayform, '"/home/user/.local/share/goverlay/gameconfig/God of War/bgmod" %command%', 'God of War');
    try
      AssertEquals('Heroic command for custom game config strips quotes and %command%',
        '/home/user/.local/share/goverlay/gameconfig/God of War/bgmod', Dlg2.BuildHeroicCommand);
      AssertEquals('Lutris command for custom game config preserves quotes and strips %command%',
        '"/home/user/.local/share/goverlay/gameconfig/God of War/bgmod"', Dlg2.BuildLutrisCommand);
      AssertEquals('Bottles command for custom game config preserves quotes and %command%',
        '"/home/user/.local/share/goverlay/gameconfig/God of War/bgmod" %command%', Dlg2.BuildBottlesCommand);
    finally
      Dlg2.Free;
    end;

    Dlg3 := TFinishDialogForm.Create(goverlayform, '/home/user/.local/share/goverlay/gameconfig/Mortal Shell 2/bgmod', 'Mortal Shell 2', True);
    try
      AssertEquals('Lutris command quotes unquoted path containing spaces',
        '"/home/user/.local/share/goverlay/gameconfig/Mortal Shell 2/bgmod"', Dlg3.BuildLutrisCommand);
      AssertEquals('Bottles command quotes unquoted path with spaces and appends %command%',
        '"/home/user/.local/share/goverlay/gameconfig/Mortal Shell 2/bgmod" %command%', Dlg3.BuildBottlesCommand);
    finally
      Dlg3.Free;
    end;

    // Switch to Lutris and exercise Lutris painting and System options instructions
    Dlg.LutrisBtnClick(nil);
    AssertTrue('Lutris platform selected', Dlg.FPlatform = fpLutris);
    Dlg.PaintAnimLutris(Bmp.Canvas, 540, 180);
    AssertTrue('Lutris instructions direct to System options tab',
      Pos('System options', Dlg.FStepsLabel.Caption) > 0);
    AssertTrue('Lutris instructions direct to Command prefix field',
      Pos('Command prefix', Dlg.FStepsLabel.Caption) > 0);

    // Verify BuildLutrisCommand strips quotes and %command%
    AssertEquals('Lutris command strips quotes and %command%',
      'MANGOHUD=1', Dlg.BuildLutrisCommand);

    // Switch to Bottles and exercise Bottles painting and Launch Arguments instructions
    Dlg.BottlesBtnClick(nil);
    AssertTrue('Bottles platform selected', Dlg.FPlatform = fpBottles);
    Dlg.PaintAnimBottles(Bmp.Canvas, 540, 180);
    AssertTrue('Bottles instructions direct to Settings > Launch > Arguments',
      Pos('Settings › Launch › "Arguments"', Dlg.FStepsLabel.Caption) > 0);
    AssertTrue('Bottles instructions direct to Save in both dialogs',
      Pos('Save', Dlg.FStepsLabel.Caption) > 0);
    AssertEquals('Bottles command preserves %command%',
      'MANGOHUD=1 %command%', Dlg.BuildBottlesCommand);

    // Switch back to Steam
    Dlg.SteamBtnClick(nil);
    Dlg.PaintAnimSteam(Bmp.Canvas, 540, 180);
    AssertTrue('Steam instructions restored after switching back',
      Pos('Properties › General', Dlg.FStepsLabel.Caption) > 0);

    AssertTrue('Modern Steam, Heroic, Lutris, and Bottles finish dialogs painted successfully', True);
  finally
    Bmp.Free;
    Dlg.Free;
  end;
end;

procedure TGoverlayGuiTests.TestDockOpenConfigFileAction;
begin
  // 1. Verify openConfigFileMenuItem and openLogFileMenuItem exist and are configured in popsaveMenu
  AssertNotNull('openConfigFileMenuItem exists in goverlayform', goverlayform.openConfigFileMenuItem);
  AssertEquals('openConfigFileMenuItem caption', 'Open config folder', goverlayform.openConfigFileMenuItem.Caption);
  AssertEquals('openConfigFileMenuItem ImageIndex', 24, goverlayform.openConfigFileMenuItem.ImageIndex);
  AssertNotNull('openLogFileMenuItem exists in goverlayform', goverlayform.openLogFileMenuItem);
  AssertEquals('openLogFileMenuItem caption', 'Open log folder', goverlayform.openLogFileMenuItem.Caption);
  AssertEquals('openLogFileMenuItem ImageIndex', 24, goverlayform.openLogFileMenuItem.ImageIndex);

  // Verify order in popsaveMenu: Save options (0), Load config (1), Open config folder (2), Open log folder (3)
  AssertEquals('saveoptionsItem is at index 0', 0, goverlayform.popsaveMenu.Items.IndexOf(goverlayform.saveoptionsItem));
  AssertEquals('loadconfigMenuItem is at index 1', 1, goverlayform.popsaveMenu.Items.IndexOf(goverlayform.loadconfigMenuItem));
  AssertEquals('openConfigFileMenuItem is at index 2', 2, goverlayform.popsaveMenu.Items.IndexOf(goverlayform.openConfigFileMenuItem));
  AssertEquals('openLogFileMenuItem is at index 3', 3, goverlayform.popsaveMenu.Items.IndexOf(goverlayform.openLogFileMenuItem));

  // 2. MangoHud tab: verify floating dock shows Menu and popupBitBtnClick sets menu items Visible
  NavigateMangoHud;
  AssertTrue('FFADock visible on MangoHud tab', Assigned(goverlayform.FFADock) and goverlayform.FFADock.Visible);
  AssertTrue('FFADock menu button visible on MangoHud tab', goverlayform.FFADock.MenuVisible);
  goverlayform.popupBitBtnClick(nil);
  AssertTrue('openConfigFileMenuItem visible on MangoHud', goverlayform.openConfigFileMenuItem.Visible);
  AssertTrue('openLogFileMenuItem visible on MangoHud', goverlayform.openLogFileMenuItem.Visible);

  // 3. vkBasalt tab: verify floating dock shows Menu and popupBitBtnClick sets menu items Visible
  NavigateVkBasaltTab;
  AssertTrue('FFADock visible on vkBasalt tab', Assigned(goverlayform.FFADock) and goverlayform.FFADock.Visible);
  AssertTrue('FFADock menu button visible on vkBasalt tab', goverlayform.FFADock.MenuVisible);
  goverlayform.popupBitBtnClick(nil);
  AssertTrue('openConfigFileMenuItem visible on vkBasalt', goverlayform.openConfigFileMenuItem.Visible);
  AssertTrue('openLogFileMenuItem visible on vkBasalt', goverlayform.openLogFileMenuItem.Visible);

  // 4. OptiScaler tab: verify floating dock shows Menu and popupBitBtnClick sets menu items Visible
  NavigateOptiScalerTab;
  AssertTrue('FFADock visible on OptiScaler tab', Assigned(goverlayform.FFADock) and goverlayform.FFADock.Visible);
  AssertTrue('FFADock menu button visible on OptiScaler tab', goverlayform.FFADock.MenuVisible);
  goverlayform.popupBitBtnClick(nil);
  AssertTrue('openConfigFileMenuItem visible on OptiScaler', goverlayform.openConfigFileMenuItem.Visible);
  AssertTrue('openLogFileMenuItem visible on OptiScaler', goverlayform.openLogFileMenuItem.Visible);

  // 5. Lossless Scaling tab: verify floating dock shows Menu and popupBitBtnClick sets menu items Visible
  goverlayform.optiscalerLabelClick(nil);
  goverlayform.goverlayPageControl.ActivePage := goverlayform.losslessScalingTabSheet;
  goverlayform.losslessScalingTabSheetShow(nil);
  goverlayform.FNavToolEnabled[2] := True;
  AssertTrue('FFADock visible on Lossless Scaling tab', Assigned(goverlayform.FFADock) and goverlayform.FFADock.Visible);
  AssertTrue('FFADock menu button visible on Lossless Scaling tab', goverlayform.FFADock.MenuVisible);
  goverlayform.popupBitBtnClick(nil);
  AssertTrue('openConfigFileMenuItem visible on Lossless Scaling', goverlayform.openConfigFileMenuItem.Visible);
  AssertTrue('openLogFileMenuItem visible on Lossless Scaling', goverlayform.openLogFileMenuItem.Visible);

  // 6. Tweaks tab: verify floating dock shows Menu and popupBitBtnClick sets menu items Visible
  NavigateTweaksTab;
  AssertTrue('FFADock visible on Tweaks tab', Assigned(goverlayform.FFADock) and goverlayform.FFADock.Visible);
  AssertTrue('FFADock menu button visible on Tweaks tab', goverlayform.FFADock.MenuVisible);
  goverlayform.popupBitBtnClick(nil);
  AssertTrue('openConfigFileMenuItem visible on Tweaks', goverlayform.openConfigFileMenuItem.Visible);
  AssertTrue('openLogFileMenuItem visible on Tweaks', goverlayform.openLogFileMenuItem.Visible);
end;

procedure TGoverlayGuiTests.TestDynamicLaunchCommandGeneration;
var
  TestPanel: TPanel;
  GlobalExpected, SteamExpected, NonSteamExpected: string;
begin
  goverlayform.FRuntimeProfile := False;
  // 1. In Global mode, launch command targets gameconfig/global/bgmod with quotes and %command%
  goverlayform.gamesLabelClick(nil);
  goverlayform.GetPerformanceCheckBox(0).Checked := False;
  if Assigned(goverlayform.FReEngineRTCheckBox) then
    goverlayform.FReEngineRTCheckBox.Checked := False;

  GlobalExpected := '"' + goverlayform.GetGameConfigDir('') + 'bgmod" %command%';
  AssertEquals('Global launch command targets gameconfig/global/bgmod',
    GlobalExpected, goverlayform.GetLaunchCommand);

  // 2. Select a Steam game card -> launch command dynamically resolves to game config path without manual save
  TestPanel := TPanel.Create(nil);
  try
    TestPanel.Hint := '(1091500) Cyberpunk 2077' + LineEnding + '/path/to/game';
    goverlayform.GameCardClick(TestPanel);

    AssertFalse('Steam game is not non-steam', goverlayform.FActiveGameIsNonSteam);
    AssertEquals('FActiveGameName matches', 'Cyberpunk 2077', goverlayform.FActiveGameName);

    SteamExpected := '"' + goverlayform.GetGameConfigDir('Cyberpunk 2077') + 'bgmod" %command%';
    AssertEquals('Steam game launch command resolves to game folder path',
      SteamExpected, goverlayform.GetLaunchCommand);

    // 3. Select a Non-Steam/Heroic game card -> launch command resolves to unquoted wrapper path without %command%
    TestPanel.Hint := 'BatmanArkhamKnight' + LineEnding + '/path/to/heroic';
    goverlayform.GameCardClick(TestPanel);

    AssertTrue('Heroic game is non-steam', goverlayform.FActiveGameIsNonSteam);
    AssertEquals('FActiveGameName matches', 'BatmanArkhamKnight', goverlayform.FActiveGameName);

    NonSteamExpected := goverlayform.GetGameConfigDir('BatmanArkhamKnight') + 'bgmod ';
    AssertEquals('Non-Steam game launch command resolves to unquoted wrapper path when no spaces',
      NonSteamExpected, goverlayform.GetLaunchCommand);

    // Non-Steam game with spaces in name must have quoted path
    TestPanel.Hint := 'Mortal Shell 2' + LineEnding + '/path/to/lutris';
    goverlayform.GameCardClick(TestPanel);
    AssertTrue('Mortal Shell 2 is non-steam', goverlayform.FActiveGameIsNonSteam);
    AssertEquals('Non-Steam game launch command quotes wrapper path when name contains spaces',
      '"' + goverlayform.GetGameConfigDir('Mortal Shell 2') + 'bgmod" ', goverlayform.GetLaunchCommand);

    // 4. Test Gamemode integration
    goverlayform.GetPerformanceCheckBox(0).Checked := True;
    AssertTrue('Launch command contains gamemoderun when enabled',
      Pos('gamemoderun', goverlayform.GetLaunchCommand) > 0);
    goverlayform.GetPerformanceCheckBox(0).Checked := False;

    // 5. Returning to global mode restores global launch command
    goverlayform.gamesLabelClick(nil);
    AssertEquals('Returning to global mode restores global launch command',
      GlobalExpected, goverlayform.GetLaunchCommand);

    // 6. Test MangoHud Global Enable does NOT replace launch command with descriptive text
    goverlayform.globalenableMenuItem.Checked := True;
    goverlayform.saveBitBtnClick(nil);
    AssertEquals('Global launch command remains valid bgmod path when globalenableMenuItem is checked',
      GlobalExpected, goverlayform.FLaunchCommand);
    AssertEquals('GetLaunchCommand returns valid bgmod path when globalenableMenuItem is checked',
      GlobalExpected, goverlayform.GetLaunchCommand);
    AssertFalse('FLaunchCommand does not contain descriptive text',
      Pos('will be displayed', goverlayform.FLaunchCommand) > 0);
    goverlayform.globalenableMenuItem.Checked := False;
  finally
    TestPanel.Free;
    goverlayform.FRuntimeProfile := True;
    goverlayform.gamesLabelClick(nil);
  end;
end;

procedure TGoverlayGuiTests.TestMangoHudFrameTimingDetailed;
var
  C: string;
  Helper: TMangoHudUiHelper;
begin
  NavigateMangoHud;
  AssertTrue('frametimedetailedCheckBox assigned', Assigned(goverlayform.frametimedetailedCheckBox));
  AssertEquals('frametimedetailedCheckBox caption', 'Frame Time +', goverlayform.frametimedetailedCheckBox.Caption);

  // 1. Initial state: frametimegraph unchecked -> detailed is disabled & unchecked
  goverlayform.frametimegraphCheckBox.Checked := False;
  if Assigned(goverlayform.frametimegraphCheckBox.OnChange) then
    goverlayform.frametimegraphCheckBox.OnChange(goverlayform.frametimegraphCheckBox);
  AssertFalse('frametimedetailedCheckBox disabled when frametime is unchecked', goverlayform.frametimedetailedCheckBox.Enabled);
  AssertFalse('frametimedetailedCheckBox unchecked when frametime is unchecked', goverlayform.frametimedetailedCheckBox.Checked);

  // 2. Checking frametimegraphCheckBox enables frametimedetailedCheckBox
  goverlayform.frametimegraphCheckBox.Checked := True;
  if Assigned(goverlayform.frametimegraphCheckBox.OnChange) then
    goverlayform.frametimegraphCheckBox.OnChange(goverlayform.frametimegraphCheckBox);
  AssertTrue('frametimedetailedCheckBox enabled when frametime is checked', goverlayform.frametimedetailedCheckBox.Enabled);

  // 3. Check frametimedetailedCheckBox and save config
  goverlayform.frametimedetailedCheckBox.Checked := True;
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('MangoHud.conf contains frame_timing', Pos('frame_timing', C) > 0);
  AssertTrue('MangoHud.conf contains frame_timing_detailed', Pos('frame_timing_detailed', C) > 0);

  // 4. Reload config and verify both remain checked & enabled
  goverlayform.LoadMangoHudConfig;
  AssertTrue('frametimegraphCheckBox reloaded as True', goverlayform.frametimegraphCheckBox.Checked);
  AssertTrue('frametimedetailedCheckBox reloaded as True', goverlayform.frametimedetailedCheckBox.Checked);
  AssertTrue('frametimedetailedCheckBox remains enabled after reload', goverlayform.frametimedetailedCheckBox.Enabled);

  // 5. Unchecking frametimegraph automatically unchecks and disables frametimedetailed
  goverlayform.frametimegraphCheckBox.Checked := False;
  if Assigned(goverlayform.frametimegraphCheckBox.OnChange) then
    goverlayform.frametimegraphCheckBox.OnChange(goverlayform.frametimegraphCheckBox);
  AssertFalse('frametimedetailedCheckBox unchecked on disabling frametime', goverlayform.frametimedetailedCheckBox.Checked);
  AssertFalse('frametimedetailedCheckBox disabled on disabling frametime', goverlayform.frametimedetailedCheckBox.Enabled);

  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertFalse('MangoHud.conf does not contain frame_timing_detailed when unchecked', Pos('frame_timing_detailed', C) > 0);

  // 6. Layout placement verification
  goverlayform.ReflowPerformanceTab(935, 650);
  Helper := TMangoHudUiHelper(goverlayform.FMangoHelper);
  AssertTrue('FframetimegraphToggle is assigned', Assigned(Helper.FframetimegraphToggle));
  AssertTrue('FframetimedetailedToggle is assigned', Assigned(Helper.FframetimedetailedToggle));
  AssertTrue('FframetimedetailedToggle positioned below FframetimegraphToggle',
    Helper.FframetimedetailedToggle.Top > Helper.FframetimegraphToggle.Top);
  AssertTrue('FftraceToggle positioned below FframetimedetailedToggle',
    Helper.FftraceToggle.Top > Helper.FframetimedetailedToggle.Top);
  AssertTrue('FvpsToggle positioned below FftraceToggle',
    Helper.FvpsToggle.Top > Helper.FftraceToggle.Top);
end;

procedure TGoverlayGuiTests.TestMangoHudMetricsCompactToggles;
var
  Helper: TMangoHudUiHelper;
  C: string;
begin
  NavigateMangoHud;
  Helper := TMangoHudUiHelper(goverlayform.FMangoHelper);
  AssertTrue('Helper is assigned', Assigned(Helper));
  AssertTrue('FgpuavgloadToggle is assigned', Assigned(Helper.FgpuavgloadToggle));
  AssertTrue('FcpuavgloadToggle is assigned', Assigned(Helper.FcpuavgloadToggle));

  // 1. Toggling GPU toggle sets underlying CheckBox and persists in config
  Helper.FgpuavgloadToggle.Checked := True;
  AssertTrue('gpuavgloadCheckBox is synced as True', goverlayform.gpuavgloadCheckBox.Checked);
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('MangoHud.conf contains gpu_stats', Pos('gpu_stats', C) > 0);

  // 2. Unchecking GPU toggle sets underlying CheckBox and updates config
  Helper.FgpuavgloadToggle.Checked := False;
  AssertFalse('gpuavgloadCheckBox is synced as False', goverlayform.gpuavgloadCheckBox.Checked);
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertFalse('MangoHud.conf does not contain gpu_stats when unchecked', Pos('gpu_stats', C) > 0);

  // 3. Toggling CPU toggle sets underlying CheckBox and persists
  Helper.FcpuavgloadToggle.Checked := True;
  AssertTrue('cpuavgloadCheckBox is synced as True', goverlayform.cpuavgloadCheckBox.Checked);
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('MangoHud.conf contains cpu_stats', Pos('cpu_stats', C) > 0);

  // 4. Reload config and verify toggles reflect loaded state
  goverlayform.LoadMangoHudConfig;
  AssertTrue('FcpuavgloadToggle remains True after reload', Helper.FcpuavgloadToggle.Checked);
  AssertFalse('FgpuavgloadToggle remains False after reload', Helper.FgpuavgloadToggle.Checked);

  // 5. Reset to defaults resets toggles
  Helper.ResetMangoHudControls;
  AssertFalse('FcpuavgloadToggle is False after reset', Helper.FcpuavgloadToggle.Checked);
  AssertFalse('FgpuavgloadToggle is False after reset', Helper.FgpuavgloadToggle.Checked);

  // 6. Verify Reflow positioning
  goverlayform.ReflowMetricsTab(935);
  AssertTrue('FgpuavgloadToggle is positioned with positive coordinates',
    (Helper.FgpuavgloadToggle.Left > 0) and (Helper.FgpuavgloadToggle.Top > 0));
  AssertTrue('FcpuavgloadToggle is positioned with positive coordinates',
    (Helper.FcpuavgloadToggle.Left > 0) and (Helper.FcpuavgloadToggle.Top > 0));

  // 7. Verify Format Pills toggle and persist in config
  goverlayform.cpuloadcoreCheckBox.Checked := True;
  goverlayform.coreloadtypeBitBtnClick(nil);
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('MangoHud.conf contains core_bars after pill click', Pos('core_bars', C) > 0);

  goverlayform.gpuefficiencyCheckBox.Checked := True;
  goverlayform.gpuframesjouleBitBtnClick(nil);
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('MangoHud.conf contains flip_efficiency after pill click', Pos('flip_efficiency', C) > 0);
end;

procedure TGoverlayGuiTests.TestMangoHudVisualCompactToggles;
var
  Helper: TMangoHudUiHelper;
  C: string;
begin
  Helper := TMangoHudUiHelper(goverlayform.FMangoHelper);
  AssertTrue('Helper is assigned', Assigned(Helper));
  AssertTrue('FhudcompactToggle is assigned', Assigned(Helper.FhudcompactToggle));
  AssertTrue('FhorizontalstrechToggle is assigned', Assigned(Helper.FhorizontalstrechToggle));
  AssertTrue('FhidehudToggle is assigned', Assigned(Helper.FhidehudToggle));
  AssertTrue('FhudnomarginToggle is assigned', Assigned(Helper.FhudnomarginToggle));
  AssertTrue('FroundradiusTrackBar is assigned', Assigned(Helper.FroundradiusTrackBar));

  // 1. Check hudcompactToggle and verify checkbox and config
  Helper.FhudcompactToggle.Checked := True;
  AssertTrue('hudcompactCheckBox synced True', goverlayform.hudcompactCheckBox.Checked);
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('MangoHud.conf contains compact', Pos('compact', C) > 0);

  // 2. Uncheck and verify
  Helper.FhudcompactToggle.Checked := False;
  AssertFalse('hudcompactCheckBox synced False', goverlayform.hudcompactCheckBox.Checked);
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertFalse('MangoHud.conf does not contain compact', Pos('compact', C) > 0);

  // 3. Check hidehudToggle and verify no_display
  Helper.FhidehudToggle.Checked := True;
  AssertTrue('hidehudCheckBox synced True', goverlayform.hidehudCheckBox.Checked);
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('MangoHud.conf contains no_display', Pos('no_display', C) > 0);

  // 3b. Check hudnomarginToggle and verify hud_no_margin
  Helper.FhudnomarginToggle.Checked := True;
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('MangoHud.conf contains hud_no_margin', Pos('hud_no_margin', C) > 0);
  Helper.FhudnomarginToggle.Checked := False;
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertFalse('MangoHud.conf does not contain hud_no_margin', Pos('hud_no_margin', C) > 0);

  // 4. Reload config and verify sync
  goverlayform.LoadMangoHudConfig;
  AssertTrue('FhidehudToggle is True after reload', Helper.FhidehudToggle.Checked);
  AssertFalse('FhudcompactToggle is False after reload', Helper.FhudcompactToggle.Checked);

  // 5. Reset MangoHud controls
  Helper.ResetMangoHudControls;
  AssertFalse('FhidehudToggle is False after reset', Helper.FhidehudToggle.Checked);
  AssertFalse('FhudcompactToggle is False after reset', Helper.FhudcompactToggle.Checked);

  // 6. Reflow positioning & modular layout
  goverlayform.ReflowVisualTab(935, 650);
  AssertTrue('FhudcompactToggle has positive coordinates',
    (Helper.FhudcompactToggle.Left > 0) and (Helper.FhudcompactToggle.Top > 0));
  AssertTrue('FVisTitleSec is assigned', Assigned(Helper.FVisTitleSec));
  AssertTrue('FVisTitleSec parented to visualTabSheet',
    Helper.FVisTitleSec.Parent = goverlayform.visualTabSheet);
  AssertTrue('FVisTitleSec has positive bounds',
    (Helper.FVisTitleSec.Width > 0) and (Helper.FVisTitleSec.Height > 0));

  AssertTrue('FVisTypographySec is assigned', Assigned(Helper.FVisTypographySec));
  AssertTrue('FVisTypographySec parented to visualTabSheet',
    Helper.FVisTypographySec.Parent = goverlayform.visualTabSheet);
  AssertTrue('FVisTypographySec has positive bounds',
    (Helper.FVisTypographySec.Width > 0) and (Helper.FVisTypographySec.Height > 0));

  AssertTrue('FVisCanvasSec is assigned', Assigned(Helper.FVisCanvasSec));
  AssertTrue('FVisCanvasSec parented to visualTabSheet',
    Helper.FVisCanvasSec.Parent = goverlayform.visualTabSheet);
  AssertTrue('FVisCanvasSec has positive bounds',
    (Helper.FVisCanvasSec.Width > 0) and (Helper.FVisCanvasSec.Height > 0));

  AssertTrue('FVisScreenSec is assigned', Assigned(Helper.FVisScreenSec));
  AssertTrue('FVisScreenSec parented to visualTabSheet',
    Helper.FVisScreenSec.Parent = goverlayform.visualTabSheet);
  AssertTrue('FVisScreenSec has positive bounds',
    (Helper.FVisScreenSec.Width > 0) and (Helper.FVisScreenSec.Height > 0));

  AssertTrue('FVisFlowSec is assigned', Assigned(Helper.FVisFlowSec));
  AssertTrue('FVisFlowSec parented to visualTabSheet',
    Helper.FVisFlowSec.Parent = goverlayform.visualTabSheet);
  AssertTrue('FVisFlowSec has positive bounds',
    (Helper.FVisFlowSec.Width > 0) and (Helper.FVisFlowSec.Height > 0));

  AssertTrue('FVisSystemSec is assigned', Assigned(Helper.FVisSystemSec));
  AssertTrue('FVisSystemSec parented to visualTabSheet',
    Helper.FVisSystemSec.Parent = goverlayform.visualTabSheet);
  AssertTrue('FVisSystemSec has positive bounds',
    (Helper.FVisSystemSec.Width > 0) and (Helper.FVisSystemSec.Height > 0));

  AssertTrue('Flow card above System card', Helper.FVisFlowSec.Top < Helper.FVisSystemSec.Top);
  AssertTrue('System card above Screen card', Helper.FVisSystemSec.Top < Helper.FVisScreenSec.Top);
  AssertTrue('Flow card bounds valid',
    (Helper.FVisFlowSec.Left >= 0) and (Helper.FVisFlowSec.Top >= 0) and
    (Helper.FVisFlowSec.Width > 0) and (Helper.FVisFlowSec.Height > 0));
  AssertTrue('System card bounds valid',
    (Helper.FVisSystemSec.Left >= 0) and (Helper.FVisSystemSec.Top >= 0) and
    (Helper.FVisSystemSec.Width > 0) and (Helper.FVisSystemSec.Height > 0));
  AssertTrue('Screen card bounds valid',
    (Helper.FVisScreenSec.Left >= 0) and (Helper.FVisScreenSec.Top >= 0) and
    (Helper.FVisScreenSec.Width > 0) and (Helper.FVisScreenSec.Height > 0));

  AssertTrue('hudtitleEdit parented to title section', goverlayform.hudtitleEdit.Parent = Helper.FVisTitleSec);
  AssertTrue('FVisOrientPillBtn is assigned', Assigned(Helper.FVisOrientPillBtn));
  AssertTrue('FVisBorderPillBtn is assigned', Assigned(Helper.FVisBorderPillBtn));
  AssertTrue('Compact toggle parented to canvas section', Helper.FhudcompactToggle.Parent = Helper.FVisCanvasSec);
  AssertTrue('Hide toggle parented to system section', Helper.FhidehudToggle.Parent = Helper.FVisSystemSec);
  AssertTrue('FhudnomarginToggle parented to canvas section', Helper.FhudnomarginToggle.Parent = Helper.FVisCanvasSec);
  AssertTrue('FroundradiusTrackBar parented to canvas section', Helper.FroundradiusTrackBar.Parent = Helper.FVisCanvasSec);
  AssertTrue('Offset X positive bounds', goverlayform.offsetxSpinEdit.Left > 0);
  AssertTrue('Offset Y positive bounds', goverlayform.offsetySpinEdit.Left > 0);

  // 7. Test segmented pill click toggling and adaptive row visibility
  Helper.VisOrientPillBtnClick(Helper.FVisOrientPillBtn);
  AssertTrue('Horizontal orientation toggled', goverlayform.horizontalRadioButton.Checked);
  AssertFalse('FColumnsMinusBtn hidden in horizontal mode', Helper.FColumnsMinusBtn.Visible);
  AssertFalse('FColumnsPlusBtn hidden in horizontal mode', Helper.FColumnsPlusBtn.Visible);
  AssertFalse('columvalueLabel hidden in horizontal mode', goverlayform.columvalueLabel.Visible);
  AssertTrue('FVisStretchLbl visible in horizontal mode', Helper.FVisStretchLbl.Visible);
  AssertTrue('FhorizontalstrechToggle visible in horizontal mode', Helper.FhorizontalstrechToggle.Visible);

  Helper.VisOrientPillBtnClick(Helper.FVisOrientPillBtn);
  AssertTrue('Vertical orientation toggled back', goverlayform.verticalRadioButton.Checked);
  AssertTrue('FColumnsMinusBtn visible in vertical mode', Helper.FColumnsMinusBtn.Visible);
  AssertTrue('FColumnsPlusBtn visible in vertical mode', Helper.FColumnsPlusBtn.Visible);
  AssertTrue('columvalueLabel visible in vertical mode', goverlayform.columvalueLabel.Visible);
  AssertFalse('FVisStretchLbl hidden in vertical mode', Helper.FVisStretchLbl.Visible);
  AssertFalse('FhorizontalstrechToggle hidden in vertical mode', Helper.FhorizontalstrechToggle.Visible);
  AssertTrue('columvalueLabel is center aligned', goverlayform.columvalueLabel.Alignment = taCenter);
  AssertTrue('columvalueLabel centered between minus and plus',
    (goverlayform.columvalueLabel.Left > Helper.FColumnsMinusBtn.Left) and
    (goverlayform.columvalueLabel.Left < Helper.FColumnsPlusBtn.Left));

  Helper.VisBorderPillBtnClick(Helper.FVisBorderPillBtn);
  AssertTrue('Square border style toggled', goverlayform.squareRadioButton.Checked);
  Helper.VisBorderPillBtnClick(Helper.FVisBorderPillBtn);
  AssertTrue('Round border style toggled back', goverlayform.roundRadioButton.Checked);

  // 8. Test Columns HUD mini-bars indicator and auto-save
  AssertTrue('FVisColumnsPaintBox is assigned', Assigned(Helper.FVisColumnsPaintBox));
  AssertTrue('FVisColumnsPaintBox positive bounds', (Helper.FVisColumnsPaintBox.Left > 100) and (Helper.FVisColumnsPaintBox.Width >= 50));
  goverlayform.plusSpeedButtonClick(nil);
  AssertTrue('Columns value at least 2', StrToIntDef(goverlayform.columvalueLabel.Caption, 0) >= 2);
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('MangoHud.conf contains table_columns', Pos('table_columns=' + goverlayform.columvalueLabel.Caption, C) > 0);
  goverlayform.minusButtonClick(nil);
  AssertTrue('Columns value valid', StrToIntDef(goverlayform.columvalueLabel.Caption, 0) >= 1);
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('MangoHud.conf contains updated table_columns', Pos('table_columns=' + goverlayform.columvalueLabel.Caption, C) > 0);

  // 9. Verify standard "toggle + text" layout and empty pill captions after SyncVisualToggles
  Helper.SyncVisualToggles;
  AssertEquals('FtextoutlineToggle keeps empty pill caption', '', Helper.FtextoutlineToggle.Caption);
  AssertEquals('FhudcompactToggle keeps empty pill caption', '', Helper.FhudcompactToggle.Caption);
  AssertEquals('FhudnomarginToggle keeps empty pill caption', '', Helper.FhudnomarginToggle.Caption);
  AssertEquals('FhorizontalstrechToggle keeps empty pill caption', '', Helper.FhorizontalstrechToggle.Caption);
  AssertEquals('FhidehudToggle keeps empty pill caption', '', Helper.FhidehudToggle.Caption);

  AssertTrue('FtextoutlineToggle left of FVisOutlineLbl',
    Helper.FtextoutlineToggle.Left + Helper.FtextoutlineToggle.Width <= Helper.FVisOutlineLbl.Left);
  AssertTrue('FhudcompactToggle left of FVisCompactLbl',
    Helper.FhudcompactToggle.Left + Helper.FhudcompactToggle.Width <= Helper.FVisCompactLbl.Left);
  AssertTrue('FhudnomarginToggle left of FVisNoMarginLbl',
    Helper.FhudnomarginToggle.Left + Helper.FhudnomarginToggle.Width <= Helper.FVisNoMarginLbl.Left);
  AssertTrue('FhorizontalstrechToggle left of FVisStretchLbl',
    Helper.FhorizontalstrechToggle.Left + Helper.FhorizontalstrechToggle.Width <= Helper.FVisStretchLbl.Left);
  AssertTrue('FhidehudToggle left of FVisHideLbl',
    Helper.FhidehudToggle.Left + Helper.FhidehudToggle.Width <= Helper.FVisHideLbl.Left);

  // Clicking label toggles FhudcompactToggle
  Helper.FhudcompactToggle.Checked := False;
  Helper.VisToggleLabelClick(Helper.FVisCompactLbl);
  AssertTrue('Clicking FVisCompactLbl enables FhudcompactToggle', Helper.FhudcompactToggle.Checked);
  Helper.VisToggleLabelClick(Helper.FVisCompactLbl);
  AssertFalse('Clicking FVisCompactLbl disables FhudcompactToggle', Helper.FhudcompactToggle.Checked);
end;

procedure TGoverlayGuiTests.TestMangoHudPerformanceCompactToggles;
var
  Helper: TMangoHudUiHelper;
  C: string;
begin
  Helper := TMangoHudUiHelper(goverlayform.FMangoHelper);
  AssertTrue('Helper is assigned', Assigned(Helper));
  AssertTrue('FfpsToggle is assigned', Assigned(Helper.FfpsToggle));
  AssertTrue('FframetimegraphToggle is assigned', Assigned(Helper.FframetimegraphToggle));
  AssertTrue('FframetimedetailedToggle is assigned', Assigned(Helper.FframetimedetailedToggle));
  AssertTrue('FfpsavgToggle is assigned', Assigned(Helper.FfpsavgToggle));
  AssertTrue('FframecountToggle is assigned', Assigned(Helper.FframecountToggle));
  AssertTrue('FftraceToggle is assigned', Assigned(Helper.FftraceToggle));
  AssertTrue('FshowfpslimToggle is assigned', Assigned(Helper.FshowfpslimToggle));
  AssertTrue('FvpsToggle is assigned', Assigned(Helper.FvpsToggle));
  AssertTrue('FfpscolorToggle is assigned', Assigned(Helper.FfpscolorToggle));

  // 1. Toggling FfpsToggle sets fpsCheckBox and saves fps to config
  Helper.FfpsToggle.Checked := True;
  AssertTrue('fpsCheckBox synced True', goverlayform.fpsCheckBox.Checked);
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('MangoHud.conf contains fps', Pos('fps', C) > 0);

  // 2. Toggling FframetimegraphToggle enables FframetimedetailedToggle
  Helper.FframetimegraphToggle.Checked := True;
  AssertTrue('frametimedetailedCheckBox enabled', goverlayform.frametimedetailedCheckBox.Enabled);
  AssertTrue('FframetimedetailedToggle enabled', Helper.FframetimedetailedToggle.Enabled);

  Helper.FframetimedetailedToggle.Checked := True;
  AssertTrue('frametimedetailedCheckBox synced True', goverlayform.frametimedetailedCheckBox.Checked);
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('MangoHud.conf contains frame_timing_detailed', Pos('frame_timing_detailed', C) > 0);

  // 3. Disabling FframetimegraphToggle disables and unchecks detailed toggle
  Helper.FframetimegraphToggle.Checked := False;
  AssertFalse('frametimedetailedCheckBox unchecked', goverlayform.frametimedetailedCheckBox.Checked);
  AssertFalse('FframetimedetailedToggle unchecked', Helper.FframetimedetailedToggle.Checked);
  AssertFalse('FframetimedetailedToggle disabled', Helper.FframetimedetailedToggle.Enabled);

  // 4. Test FfpscolorToggle
  Helper.FfpscolorToggle.Checked := True;
  AssertTrue('fpscolorCheckBox synced True', goverlayform.fpscolorCheckBox.Checked);
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('MangoHud.conf contains fps_color_change', Pos('fps_color_change', C) > 0);

  // 5. Reload config and verify
  goverlayform.LoadMangoHudConfig;
  AssertTrue('FfpscolorToggle is True after reload', Helper.FfpscolorToggle.Checked);

  // 6. Reset controls
  Helper.ResetMangoHudControls;
  AssertFalse('FfpscolorToggle is False after reset', Helper.FfpscolorToggle.Checked);

  // 7. Reflow positioning
  goverlayform.ReflowPerformanceTab(935, 650);
  AssertTrue('FfpsToggle has positive coordinates',
    (Helper.FfpsToggle.Left > 0) and (Helper.FfpsToggle.Top > 0));
  AssertTrue('FfpscolorToggle has positive coordinates',
    (Helper.FfpscolorToggle.Left > 0) and (Helper.FfpscolorToggle.Top > 0));

  // 8. Test Performance Format Pills
  goverlayform.frametimegraphCheckBox.Checked := True;
  goverlayform.frametimetypeBitBtnClick(nil);
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('MangoHud.conf contains histogram after pill click', Pos('histogram', C) > 0);

  goverlayform.fpsavgCheckBox.Checked := True;
  goverlayform.fpsavgBitBtnClick(nil);
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('MangoHud.conf contains 0.001 after fpsavg pill click', Pos('fps_metrics=avg,0.001', C) > 0);
end;

procedure TGoverlayGuiTests.TestMangoHudExtrasCompactToggles;
var
  Helper: TMangoHudUiHelper;
  C: string;
begin
  Helper := TMangoHudUiHelper(goverlayform.FMangoHelper);
  AssertTrue('Helper is assigned', Assigned(Helper));
  AssertTrue('FdistroinfoToggle is assigned', Assigned(Helper.FdistroinfoToggle));
  AssertTrue('FwineToggle is assigned', Assigned(Helper.FwineToggle));
  AssertTrue('FhudversionToggle is assigned', Assigned(Helper.FhudversionToggle));
  AssertTrue('FbatteryToggle is assigned', Assigned(Helper.FbatteryToggle));
  AssertTrue('FmediaToggle is assigned', Assigned(Helper.FmediaToggle));

  // 1. Toggling distro info toggle
  Helper.FdistroinfoToggle.Checked := True;
  AssertTrue('distroinfoCheckBox synced True', goverlayform.distroinfoCheckBox.Checked);
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('MangoHud.conf contains distro', Pos('distro', C) > 0);

  // 2. Toggling wine toggle
  Helper.FwineToggle.Checked := True;
  AssertTrue('wineCheckBox synced True', goverlayform.wineCheckBox.Checked);
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('MangoHud.conf contains wine', Pos('wine', C) > 0);

  // 3. Toggling media toggle
  Helper.FmediaToggle.Checked := True;
  AssertTrue('mediaCheckBox synced True', goverlayform.mediaCheckBox.Checked);
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('MangoHud.conf contains media_player', Pos('media_player', C) > 0);

  // 4. Reload config and verify
  goverlayform.LoadMangoHudConfig;
  AssertTrue('FdistroinfoToggle is True after reload', Helper.FdistroinfoToggle.Checked);
  AssertTrue('FwineToggle is True after reload', Helper.FwineToggle.Checked);
  AssertTrue('FmediaToggle is True after reload', Helper.FmediaToggle.Checked);

  // 5. Reset controls
  Helper.ResetMangoHudControls;
  AssertFalse('FdistroinfoToggle is False after reset', Helper.FdistroinfoToggle.Checked);
  AssertFalse('FwineToggle is False after reset', Helper.FwineToggle.Checked);
  AssertFalse('FmediaToggle is False after reset', Helper.FmediaToggle.Checked);

  // 6. Reflow positioning
  goverlayform.ReflowExtrasTab(935);
  AssertTrue('FdistroinfoToggle has positive coordinates',
    (Helper.FdistroinfoToggle.Left > 0) and (Helper.FdistroinfoToggle.Top > 0));
  AssertTrue('FmediaToggle has positive coordinates',
    (Helper.FmediaToggle.Left > 0) and (Helper.FmediaToggle.Top > 0));
end;

procedure TGoverlayGuiTests.TestLosslessScalingCompactToggles;
var
  Helper: TLosslessScalingTabHelper;
begin
  goverlayform.optiscalerLabelClick(nil);
  goverlayform.goverlayPageControl.ActivePage := goverlayform.losslessScalingTabSheet;
  goverlayform.losslessScalingTabSheetShow(nil);
  goverlayform.FNavToolEnabled[2] := True;

  Helper := TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper);
  AssertTrue('Lossless Scaling Helper is assigned', Assigned(Helper));
  AssertTrue('PerfModeToggle is assigned', Assigned(Helper.PerfModeToggle));
  AssertTrue('HdrModeToggle is assigned', Assigned(Helper.HdrModeToggle));
  AssertTrue('NoFp16Toggle is assigned', Assigned(Helper.NoFp16Toggle));

  // 1. When under LSFG method, controls remain enabled even at Multiplier 1
  Helper.SetInterpolationMethod(imLsfg);
  Helper.MultiplierTrackBar.Position := 1;
  Helper.UpdateControlsEnabled;
  AssertTrue('MultiplierTrackBar is enabled when multiplier is 1 under imLsfg', Helper.MultiplierTrackBar.Enabled);
  AssertTrue('FlowScaleTrackBar is enabled when multiplier is 1 under imLsfg', Helper.FlowScaleTrackBar.Enabled);
  AssertTrue('PerfModeToggle is enabled when multiplier is 1 under imLsfg', Helper.PerfModeToggle.Enabled);
  AssertTrue('HdrModeToggle is enabled when multiplier is 1 under imLsfg', Helper.HdrModeToggle.Enabled);
  AssertTrue('NoFp16Toggle is enabled when multiplier is 1 under imLsfg', Helper.NoFp16Toggle.Enabled);

  // 2. When Multiplier > 1 (active frame gen), controls remain enabled
  Helper.MultiplierTrackBar.Position := 2;
  Helper.UpdateControlsEnabled;
  AssertTrue('MultiplierTrackBar is enabled when multiplier is 2', Helper.MultiplierTrackBar.Enabled);
  AssertTrue('FlowScaleTrackBar is enabled when multiplier is 2', Helper.FlowScaleTrackBar.Enabled);
  AssertTrue('PerfModeToggle is enabled when multiplier is 2', Helper.PerfModeToggle.Enabled);
  AssertTrue('HdrModeToggle is enabled when multiplier is 2', Helper.HdrModeToggle.Enabled);
  AssertTrue('NoFp16Toggle is enabled when multiplier is 2', Helper.NoFp16Toggle.Enabled);

  // 3. When method is None, controls are disabled
  Helper.SetInterpolationMethod(imNone);
  Helper.UpdateControlsEnabled;
  AssertFalse('MultiplierTrackBar is disabled under imNone', Helper.MultiplierTrackBar.Enabled);
  AssertFalse('FlowScaleTrackBar is disabled under imNone', Helper.FlowScaleTrackBar.Enabled);
  AssertFalse('PerfModeToggle is disabled under imNone', Helper.PerfModeToggle.Enabled);
  AssertFalse('HdrModeToggle is disabled under imNone', Helper.HdrModeToggle.Enabled);
  AssertFalse('NoFp16Toggle is disabled under imNone', Helper.NoFp16Toggle.Enabled);

  // Restore LSFG for subsequent toggle sync tests
  Helper.SetInterpolationMethod(imLsfg);
  Helper.UpdateControlsEnabled;

  // 3. Toggling PerfModeToggle updates linked CheckBox
  Helper.PerfModeToggle.Checked := True;
  AssertTrue('PerfModeCheckBox is synced as True', Helper.PerfModeCheckBox.Checked);

  Helper.HdrModeToggle.Checked := True;
  AssertTrue('HdrModeCheckBox is synced as True', Helper.HdrModeCheckBox.Checked);

  Helper.NoFp16Toggle.Checked := True;
  AssertTrue('NoFp16CheckBox is synced as True', Helper.NoFp16CheckBox.Checked);

  // 4. Reflow positioning
  Helper.ReflowLosslessScalingTab(935);
  AssertTrue('PerfModeToggle has positive bounds',
    (Helper.PerfModeToggle.Left > 0) and (Helper.PerfModeToggle.Top > 0) and (Helper.PerfModeToggle.Width > 0));
  AssertTrue('HdrModeToggle is to the right of PerfModeToggle',
    Helper.HdrModeToggle.Left > Helper.PerfModeToggle.Left);
  AssertTrue('NoFp16Toggle is to the right of HdrModeToggle',
    Helper.NoFp16Toggle.Left > Helper.HdrModeToggle.Left);
end;

procedure TGoverlayGuiTests.TestLosslessScalingMakoTogglesLayoutAndNoScroll;
var
  Helper: TLosslessScalingTabHelper;
  PrevFgH, PrevSpatialH: Integer;
  DummyLayer: string;
begin
  DummyLayer := IncludeTrailingPathDelimiter(GetUserDir) + '.local/share/vulkan/implicit_layer.d/VkLayer_MAKO_render.json';
  ForceDirectories(ExtractFilePath(DummyLayer));
  if not FileExists(DummyLayer) then
    with TStringList.Create do
    try
      Text := '{}';
      SaveToFile(DummyLayer);
    finally
      Free;
    end;

  goverlayform.optiscalerLabelClick(nil);
  goverlayform.goverlayPageControl.ActivePage := goverlayform.losslessScalingTabSheet;
  goverlayform.losslessScalingTabSheetShow(nil);
  goverlayform.FNavToolEnabled[2] := True;

  Helper := TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper);
  AssertTrue('Lossless Scaling Helper is assigned', Assigned(Helper));

  // Select MAKO method
  Helper.SetInterpolationMethod(imMako);
  Helper.FgModeComboBox.ItemIndex := 0; // Standard / non-adaptive mode
  Helper.ControlStateChange(Helper.FgModeComboBox);
  Helper.ReflowLosslessScalingTab(Helper.ScrollBox.ClientWidth);

  // Assert toggles are visible and placed in single row
  AssertTrue('PerfModeToggle is visible in MAKO', Helper.PerfModeToggle.Visible);
  AssertTrue('UltraPerfToggle is visible in MAKO', Helper.UltraPerfToggle.Visible);
  AssertTrue('AllowFp16Toggle is visible in MAKO', Helper.AllowFp16Toggle.Visible);
  AssertTrue('FgLiveToggle is visible in MAKO', Helper.FgLiveToggle.Visible);

  // Assert all 4 toggles share the same Y position
  AssertEquals('PerfModeToggle and UltraPerfToggle share same Y',
    Helper.PerfModeToggle.Top, Helper.UltraPerfToggle.Top);
  AssertEquals('PerfModeToggle and AllowFp16Toggle share same Y',
    Helper.PerfModeToggle.Top, Helper.AllowFp16Toggle.Top);
  AssertEquals('PerfModeToggle and FgLiveToggle share same Y',
    Helper.PerfModeToggle.Top, Helper.FgLiveToggle.Top);

  // Assert horizontal arrangement from left to right
  AssertTrue('UltraPerf is right of PerfMode',
    Helper.UltraPerfToggle.Left > Helper.PerfModeToggle.Left);
  AssertTrue('AllowFp16 is right of UltraPerf',
    Helper.AllowFp16Toggle.Left > Helper.UltraPerfToggle.Left);
  AssertTrue('FgLiveToggle is right of AllowFp16',
    Helper.FgLiveToggle.Left > Helper.AllowFp16Toggle.Left);

  // FrameGenCard height should be at least 312px for spacious 2-row dropdown + 2-row slider + toggle row
  AssertTrue('FrameGenCard height >= 312 in non-adaptive MAKO',
    Helper.FrameGenCard.Height >= 312);

  // Full-width stacked cards without horizontal crushing or overlap
  AssertFalse('SpatialCard hidden in MAKO (moved to modal)', Helper.SpatialCard.Visible);
  AssertEquals('MakoExtrasCard shares full width with FrameGenCard',
    Helper.FrameGenCard.Width, Helper.MakoExtrasCard.Width);
  AssertFalse('StatusCard hidden in MAKO', Helper.StatusCard.Visible);

  AssertTrue('MakoExtrasCard stacked directly below FrameGenCard',
    Helper.MakoExtrasCard.Top >= Helper.FrameGenCard.Top + Helper.FrameGenCard.Height);

  // Zero vertical collision inside MakoExtrasCard
  AssertTrue('HDR Quality below Row 1 toggles',
    Helper.MakoHdrQualityComboBox.Top > Helper.MakoProvisionedToggle.Top + Helper.MakoProvisionedToggle.Height);
  AssertTrue('MakoExtrasCard compact height <= 140', Helper.MakoExtrasCard.Height <= 140);
  AssertEquals('Overlay toggle caption simplified to Overlay', 'Overlay', Helper.MakoOverlayCheckBox.Caption);
  AssertTrue('MakoOverlayConfigBtn visible in MAKO', Helper.MakoOverlayConfigBtn.Visible);
  AssertTrue('MakoOverlayConfigBtn placed right of MakoOverlayToggle',
    Helper.MakoOverlayConfigBtn.Left >= Helper.MakoOverlayToggle.Left + Helper.MakoOverlayToggle.Width);
  AssertFalse('Inline MakoOverlayStyleComboBox hidden (moved to modal)', Helper.MakoOverlayStyleComboBox.Visible);
  AssertTrue('MakoSpatialConfigBtn visible in MAKO', Helper.MakoSpatialConfigBtn.Visible);
  AssertTrue('MakoSpatialConfigBtn placed right of MakoOverlayConfigBtn without overlap',
    Helper.MakoSpatialConfigBtn.Left >= Helper.MakoOverlayConfigBtn.Left + Helper.MakoOverlayConfigBtn.Width);
  AssertTrue('MakoSpatialConfigBtn fits inside MakoExtrasCard',
    Helper.MakoSpatialConfigBtn.Left + Helper.MakoSpatialConfigBtn.Width <= Helper.MakoExtrasCard.Width);

  // Generous column widths (zero truncation)
  AssertTrue('FgModelComboBox width >= 200', Helper.FgModelComboBox.Width >= 200);
  AssertTrue('GpuComboBox width >= 380', Helper.GpuComboBox.Width >= 380);

  // Bottom clearance for floating action pill
  AssertTrue('BgPanel reserves >= 52px bottom clearance below MakoExtrasCard',
    Helper.BgPanel.Height >= Helper.MakoExtrasCard.Top + Helper.MakoExtrasCard.Height + 52);

  // Restore standard window height
  goverlayform.ClientHeight := 680;
  Helper.ReflowLosslessScalingTab(Helper.ScrollBox.ClientWidth);
end;

procedure TGoverlayGuiTests.TestLosslessScalingMethodSwitching;
var
  Helper: TLosslessScalingTabHelper;
  DummyDll, TargetConfPath: string;
  Ini: TIniFile;
  DummyFile: TFileStream;
begin
  goverlayform.optiscalerLabelClick(nil);
  goverlayform.goverlayPageControl.ActivePage := goverlayform.losslessScalingTabSheet;
  goverlayform.losslessScalingTabSheetShow(nil);
  goverlayform.FNavToolEnabled[2] := True;

  Helper := TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper);
  AssertTrue('Lossless helper is assigned', Assigned(Helper));
  AssertTrue('Method card is assigned', Assigned(Helper.MethodCard));
  AssertTrue('GPU card is assigned', Assigned(Helper.GpuCard));
  AssertFalse('GPU card is hidden', Helper.GpuCard.Visible);
  AssertTrue('Status card is assigned', Assigned(Helper.StatusCard));
  AssertTrue('GpuComboBox parent is FrameGenCard', Helper.GpuComboBox.Parent = Helper.FrameGenCard);

  DummyDll := IsolatedHome + '/.local/share/goverlay/test_method_switching.dll';
  ForceDirectories(ExtractFilePath(DummyDll));
  DummyFile := TFileStream.Create(DummyDll, fmCreate);
  DummyFile.Free;
  try
    Helper.DllPathEdit.Text := DummyDll;

    // 1. None method
    Helper.SetInterpolationMethod(imNone);
    AssertEquals('Method is imNone', Ord(imNone), Ord(Helper.InterpolationMethod));
    AssertTrue('DisabledNoticeLbl is visible for imNone', Helper.DisabledNoticeLbl.Visible);
    AssertFalse('SpatialCard is hidden for imNone', Helper.SpatialCard.Visible);
    AssertFalse('MultiplierTrackBar is hidden for imNone', Helper.MultiplierTrackBar.Visible);
    AssertFalse('GpuComboBox is hidden for imNone', Helper.GpuComboBox.Visible);
    AssertEquals('Multiplier is 1 for imNone', 1, Helper.MultiplierTrackBar.Position);
    AssertEquals('Active env vars empty for imNone', '', Helper.GetActiveEnvVars);

    // Save None and check bgmod.conf
    Helper.SaveLosslessConfig;
    TargetConfPath := goverlayform.GetGameConfigDir(goverlayform.FActiveGameName) + 'bgmod.conf';
    Ini := TIniFile.Create(TargetConfPath);
    try
      AssertEquals('INTERPOLATION_METHOD is none in bgmod.conf', 'none', Ini.ReadString('Config', 'INTERPOLATION_METHOD', ''));
      AssertEquals('GOVERLAY_LOSSLESS is 0 for imNone', '0', Ini.ReadString('Config', 'GOVERLAY_LOSSLESS', '1'));
    finally
      Ini.Free;
    end;

    // 2. LSFG-VK method
    Helper.SetInterpolationMethod(imLsfg);
    AssertEquals('Method is imLsfg', Ord(imLsfg), Ord(Helper.InterpolationMethod));
    AssertFalse('DisabledNoticeLbl is hidden for imLsfg', Helper.DisabledNoticeLbl.Visible);
    AssertTrue('FrameGenCard is visible for imLsfg', Helper.FrameGenCard.Visible);
    AssertFalse('SpatialCard is hidden for imLsfg', Helper.SpatialCard.Visible);
    AssertFalse('HdrModeToggle is hidden for imLsfg', Helper.HdrModeToggle.Visible);
    AssertFalse('NoFp16Toggle is hidden for imLsfg', Helper.NoFp16Toggle.Visible);
    AssertTrue('OverridePresentModeToggle is visible for imLsfg', Helper.OverridePresentModeToggle.Visible);
    AssertTrue('PreserveSwapchainToggle is visible for imLsfg', Helper.PreserveSwapchainToggle.Visible);
    AssertTrue('AllowFp16Toggle is visible for imLsfg', Helper.AllowFp16Toggle.Visible);
    AssertTrue('PacingComboBox is visible for imLsfg', Helper.PacingComboBox.Visible);
    AssertTrue('GpuComboBox is visible for imLsfg', Helper.GpuComboBox.Visible);

    // Verify ControlStateChange preserves lsfg-vk toggle visibility
    Helper.ControlStateChange(nil);
    AssertFalse('HdrModeToggle remains hidden after ControlStateChange', Helper.HdrModeToggle.Visible);
    AssertFalse('NoFp16Toggle remains hidden after ControlStateChange', Helper.NoFp16Toggle.Visible);
    AssertTrue('OverridePresentModeToggle remains visible after ControlStateChange', Helper.OverridePresentModeToggle.Visible);
    AssertTrue('PreserveSwapchainToggle remains visible after ControlStateChange', Helper.PreserveSwapchainToggle.Visible);
    AssertTrue('AllowFp16Toggle remains visible after ControlStateChange', Helper.AllowFp16Toggle.Visible);
    AssertTrue('PacingComboBox remains visible after ControlStateChange', Helper.PacingComboBox.Visible);
    AssertTrue('GpuComboBox remains visible after ControlStateChange', Helper.GpuComboBox.Visible);

    Helper.MultiplierTrackBar.Position := 2;
    AssertTrue('Active env vars contain ENABLE_LSFGVK for imLsfg', Pos('ENABLE_LSFGVK=1', Helper.GetActiveEnvVars) > 0);
    AssertTrue('Active env vars contain LSFG_CONFIG for imLsfg', Pos('LSFG_CONFIG', Helper.GetActiveEnvVars) > 0);
    AssertEquals('Active env vars do not contain ENABLE_MAKO for imLsfg', 0, Pos('ENABLE_MAKO', Helper.GetActiveEnvVars));

    // 3. MAKO method
    Helper.SetInterpolationMethod(imMako);
    goverlayform.FNavToolEnabled[2] := True;
    AssertEquals('Method is imMako', Ord(imMako), Ord(Helper.InterpolationMethod));
    AssertFalse('DisabledNoticeLbl is hidden for imMako', Helper.DisabledNoticeLbl.Visible);
    AssertFalse('SpatialCard remains hidden for imMako (modal-driven)', Helper.SpatialCard.Visible);
    AssertTrue('MakoSpatialConfigBtn visible for imMako', Helper.MakoSpatialConfigBtn.Visible);
    AssertTrue('GpuComboBox is visible for imMako', Helper.GpuComboBox.Visible);
    AssertTrue('Active env vars contain ENABLE_MAKO for imMako', Pos('ENABLE_MAKO=1', Helper.GetActiveEnvVars) > 0);

    // Save MAKO and check bgmod.conf
    Helper.SaveLosslessConfig;
    Ini := TIniFile.Create(TargetConfPath);
    try
      AssertEquals('INTERPOLATION_METHOD is mako in bgmod.conf', 'mako', Ini.ReadString('Config', 'INTERPOLATION_METHOD', ''));
      AssertEquals('GOVERLAY_LOSSLESS is 1 for imMako', '1', Ini.ReadString('Config', 'GOVERLAY_LOSSLESS', '0'));
    finally
      Ini.Free;
    end;

    // 4. Test LoadLosslessConfig restores imMako
    Helper.SetInterpolationMethod(imNone);
    AssertEquals('Method set to imNone before load', Ord(imNone), Ord(Helper.InterpolationMethod));
    Helper.LoadLosslessConfig;
    AssertEquals('LoadLosslessConfig restored imMako', Ord(imMako), Ord(Helper.InterpolationMethod));
    AssertFalse('SpatialCard remains hidden after loading imMako', Helper.SpatialCard.Visible);
    AssertTrue('MakoSpatialConfigBtn restored visible after loading imMako', Helper.MakoSpatialConfigBtn.Visible);

    // 4b. Test AFMF method saving and loading
    Helper.SetInterpolationMethod(imAfmf);
    goverlayform.FNavToolEnabled[2] := True;
    AssertEquals('Method set to imAfmf', Ord(imAfmf), Ord(Helper.InterpolationMethod));
    Helper.SaveLosslessConfig;
    Ini := TIniFile.Create(TargetConfPath);
    try
      AssertEquals('INTERPOLATION_METHOD is afmf in bgmod.conf', 'afmf', Ini.ReadString('Config', 'INTERPOLATION_METHOD', ''));
      AssertEquals('GOVERLAY_LOSSLESS is 1 for imAfmf', '1', Ini.ReadString('Config', 'GOVERLAY_LOSSLESS', '0'));
    finally
      Ini.Free;
    end;
    Helper.SetInterpolationMethod(imNone);
    Helper.LoadLosslessConfig;
    AssertEquals('LoadLosslessConfig restored imAfmf', Ord(imAfmf), Ord(Helper.InterpolationMethod));

    // 5. Test Method selectable card layout (no labels, centered balanced logos)
    AssertTrue('lsfg-vk card is visible', Assigned(Helper.LsfgCard) and Helper.LsfgCard.Visible);
    AssertTrue('mako card is visible', Assigned(Helper.MakoCard) and Helper.MakoCard.Visible);
    AssertTrue('afmf card is visible', Assigned(Helper.AfmfCard) and Helper.AfmfCard.Visible);
    AssertFalse('None radio is hidden', Helper.NoneRadio.Visible);
    AssertFalse('None image is hidden', Helper.NoneImage.Visible);
    AssertFalse('lsfg-vk label is hidden', Helper.MethodLsfgLabel.Visible);
    AssertFalse('mako label is hidden', Helper.MethodMakoLabel.Visible);
    AssertTrue('lsfg-vk image width is at least 30px', Helper.MethodLsfgImage.Width >= 30);
    AssertTrue('lsfg-vk image height is at least 30px', Helper.MethodLsfgImage.Height >= 30);
    AssertTrue('mako image width is at least 30px', Helper.MethodMakoImage.Width >= 30);
    AssertTrue('mako image height is at least 30px', Helper.MethodMakoImage.Height >= 30);

    // 6. Test StatusCard labels formatting and color
    AssertEquals('Row 0 name is Lossless Scaling', 'Lossless Scaling', Helper.StatNameLabel[0].Caption);
    AssertEquals('Row 1 name is MAKO', 'MAKO', Helper.StatNameLabel[1].Caption);
    AssertEquals('Row 2 name is lsfg-vk', 'lsfg-vk', Helper.StatNameLabel[2].Caption);
    AssertEquals('Row 3 name is AFMF', 'AFMF', Helper.StatNameLabel[3].Caption);
    AssertTrue('AFMF status label is assigned', Assigned(Helper.AfmfStatusLabel));

    if (Helper.EngineStatusLabel.Caption <> '') and (Helper.EngineStatusLabel.Caption <> 'Not installed') then
    begin
      if Helper.MakoUpdateAvailable then
        AssertEquals('MAKO status label color is blue ($0044AAFF)', $0044AAFF, Helper.EngineStatusLabel.Font.Color)
      else
        AssertEquals('MAKO status label color is cyan ($00F0BE30)', $00F0BE30, Helper.EngineStatusLabel.Font.Color);
      AssertFalse('MAKO status label does not repeat name', Pos('MAKO Renderer:', Helper.EngineStatusLabel.Caption) > 0);
      AssertFalse('MAKO status label does not contain (Found)', Pos('(Found)', Helper.EngineStatusLabel.Caption) > 0);
      AssertFalse('MAKO status label does not contain (found)', Pos('(found)', Helper.EngineStatusLabel.Caption) > 0);
      if (Helper.EngineStatusLabel.Caption <> 'Installed') and not Helper.MakoUpdateAvailable then
        AssertFalse('MAKO version does not start with v', (Helper.EngineStatusLabel.Caption[1] in ['v', 'V']));
    end;

    Helper.SetInterpolationMethod(imMako);
    AssertTrue('MakoNoteLabel is assigned', Assigned(Helper.MakoNoteLabel));
    AssertEquals('MakoNoteLabel caption is (Wayland envvar is disabled with MAKO)',
      '(Wayland envvar is disabled with MAKO)', Helper.MakoNoteLabel.Caption);
    AssertTrue('MakoNoteLabel is visible under MAKO', Helper.MakoNoteLabel.Visible);
    AssertTrue('MakoNoteLabel parented to FrameGenCard',
      Helper.MakoNoteLabel.Parent = Helper.FrameGenCard);

    if (Helper.LsfgStatusLabel.Caption <> '') and (Helper.LsfgStatusLabel.Caption <> 'Not installed') then
    begin
      if Helper.LsfgUpdateAvailable then
        AssertEquals('lsfg-vk status label color is blue ($0044AAFF)', $0044AAFF, Helper.LsfgStatusLabel.Font.Color)
      else
        AssertEquals('lsfg-vk status label color is cyan ($00F0BE30)', $00F0BE30, Helper.LsfgStatusLabel.Font.Color);
      AssertFalse('lsfg-vk status label does not contain (Found)', Pos('(Found)', Helper.LsfgStatusLabel.Caption) > 0);
      AssertFalse('lsfg-vk status label does not contain (found)', Pos('(found)', Helper.LsfgStatusLabel.Caption) > 0);
      if (Helper.LsfgStatusLabel.Caption <> 'Installed') and not Helper.LsfgUpdateAvailable then
        AssertFalse('lsfg-vk version does not start with v', (Helper.LsfgStatusLabel.Caption[1] in ['v', 'V']));
    end;
  finally
    if FileExists(DummyDll) then
      DeleteFile(DummyDll);
  end;
end;

procedure TGoverlayGuiTests.TestMakoV55FeaturesAndWaylandGuard;
var
  Helper: TLosslessScalingTabHelper;
  TomlPath, EnvStr: string;
  TomlSL: TStringList;
  Cfg: TMakoConfig;
  Dlg: TMakoOverlayDialog;
  SpatialDlg: TMakoSpatialDialog;
begin
  goverlayform.optiscalerLabelClick(nil);
  goverlayform.goverlayPageControl.ActivePage := goverlayform.losslessScalingTabSheet;
  goverlayform.losslessScalingTabSheetShow(nil);
  goverlayform.FNavToolEnabled[2] := True;

  Helper := TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper);
  AssertTrue('Helper assigned', Assigned(Helper));

  // Wayland guard: enable Wayland first, switch to MAKO, verify Wayland disabled while HDR remains enabled
  goverlayform.enwaylandCheckBox.Enabled := True;
  goverlayform.enwaylandCheckBox.Checked := True;
  goverlayform.enhdrCheckBox.Enabled := True;
  goverlayform.enhdrCheckBox.Checked := True;

  Helper.SetInterpolationMethod(imMako);
  AssertFalse('Wayland checkbox disabled under MAKO', goverlayform.enwaylandCheckBox.Enabled);
  AssertFalse('Wayland checkbox unchecked under MAKO', goverlayform.enwaylandCheckBox.Checked);
  AssertTrue('HDR checkbox remains enabled under MAKO', goverlayform.enhdrCheckBox.Enabled);
  AssertTrue('HDR checkbox remains checked under MAKO', goverlayform.enhdrCheckBox.Checked);

  // MAKO FG without Lossless.dll
  AssertEquals('ParseLsfgVkHealthcheckVersion falls back to CLI version when layer prints error',
    '2.1.0',
    ParseLsfgVkHealthcheckVersion(
      'Installed lsfg-vk-cli version:   2.1.0' + LineEnding +
      'Installed lsfg-vk-layer version: (lsfg-vk) [ERROR]: Failed to initialize lsfg-vk:' + LineEnding +
      '(unknown)'));
  AssertEquals('FgModelComboBox includes LSFG 4.0 (4 items)', 4, Helper.FgModelComboBox.Items.Count);
  Helper.DllPathEdit.Text := '';
  Helper.FgModelComboBox.ItemIndex := 0; // MAKO FG (Built-in)
  Helper.MakoFgModeComboBox.ItemIndex := 2; // performance
  Helper.MultiplierTrackBar.Position := 2;
  Helper.MakoHdrExposureCheckBox.Checked := True;
  Helper.MakoHdrQualityComboBox.ItemIndex := 1; // balanced
  Helper.MakoAntiLagCheckBox.Checked := True;
  Helper.MakoMailboxCheckBox.Checked := True;
  Helper.MakoSwapchainCheckBox.Checked := True;
  Helper.MakoOverlayCheckBox.Checked := False;
  Helper.ControlStateChange(nil);
  AssertFalse('Overlay config button disabled when overlay OFF', Helper.MakoOverlayConfigBtn.Enabled);

  Helper.MakoOverlayCheckBox.Checked := True;
  Helper.MakoOverlayStyleComboBox.ItemIndex := 1; // bar
  Helper.MakoOverlayStyleComboBox.OnChange(Helper.MakoOverlayStyleComboBox);
  Helper.MakoOverlayBarPosComboBox.ItemIndex := 1; // bottom
  Helper.MakoOverlaySizeComboBox.ItemIndex := 0; // small
  Helper.MakoOverlayOpacityTrackBar.Position := 80;
  Helper.ControlStateChange(nil);
  AssertTrue('Overlay config button enabled when overlay ON', Helper.MakoOverlayConfigBtn.Enabled);

  Dlg := TMakoOverlayDialog.CreateNew(nil);
  try
    Dlg.StyleComboBox.ItemIndex := 1; // bar
    Dlg.UpdatePositionVisibility;
    AssertTrue('Bar position visible in modal when style=bar', Dlg.BarPosComboBox.Visible);
    AssertFalse('7-point position hidden in modal when style=bar', Dlg.PosComboBox.Visible);
  finally
    Dlg.Free;
  end;

  // Spatial Upscaling modal & dynamic button state
  SpatialDlg := TMakoSpatialDialog.CreateNew(nil);
  try
    SpatialDlg.MethodComboBox.ItemIndex := 0; // Disabled
    SpatialDlg.UpdateControlsState;
    AssertFalse('Spatial FactorTrackBar disabled when method=Disabled', SpatialDlg.FactorTrackBar.Enabled);
    AssertFalse('Spatial SharpnessTrackBar disabled when method=Disabled', SpatialDlg.SharpnessTrackBar.Enabled);
    AssertFalse('Spatial SupersamplingToggle disabled when method=Disabled', SpatialDlg.SupersamplingToggle.Enabled);

    SpatialDlg.MethodComboBox.ItemIndex := 1; // LS1 Quality
    SpatialDlg.UpdateControlsState;
    AssertTrue('Spatial FactorTrackBar enabled when method=LS1 Quality', SpatialDlg.FactorTrackBar.Enabled);
    AssertTrue('Spatial SharpnessTrackBar enabled when method=LS1 Quality', SpatialDlg.SharpnessTrackBar.Enabled);
    AssertTrue('Spatial SupersamplingToggle enabled when method=LS1 Quality', SpatialDlg.SupersamplingToggle.Enabled);

    SpatialDlg.SupersamplingCheckBox.Checked := True;
    SpatialDlg.SupersamplingToggle.SyncFromLinked;
    AssertTrue('Quality Supersampling toggle reflects Checked=True', SpatialDlg.SupersamplingToggle.Checked);
  finally
    SpatialDlg.Free;
  end;

  Helper.ScalingMethodComboBox.ItemIndex := 0;
  Helper.ControlStateChange(Helper.ScalingMethodComboBox);
  AssertEquals('Spatial button caption Off', '⚙ Spatial: Off', Helper.MakoSpatialConfigBtn.Caption);
  Helper.ScalingMethodComboBox.ItemIndex := 1;
  Helper.ControlStateChange(Helper.ScalingMethodComboBox);
  AssertEquals('Spatial button caption LS1 Q', '⚙ Spatial: LS1 Q', Helper.MakoSpatialConfigBtn.Caption);
  Helper.ScalingMethodComboBox.ItemIndex := 2;
  Helper.ControlStateChange(Helper.ScalingMethodComboBox);
  AssertEquals('Spatial button caption LS1 P', '⚙ Spatial: LS1 P', Helper.MakoSpatialConfigBtn.Caption);
  Helper.ScalingMethodComboBox.ItemIndex := 3;
  Helper.ControlStateChange(Helper.ScalingMethodComboBox);
  AssertEquals('Spatial button caption MAKO', '⚙ Spatial: MAKO', Helper.MakoSpatialConfigBtn.Caption);
  Helper.ScalingMethodComboBox.ItemIndex := 4;
  Helper.ControlStateChange(Helper.ScalingMethodComboBox);
  AssertEquals('Spatial button caption Native', '⚙ Spatial: Native', Helper.MakoSpatialConfigBtn.Caption);
  // Restore non-LS1 scaling so Lossless.dll remains optional below
  Helper.ScalingMethodComboBox.ItemIndex := 0;
  Helper.ControlStateChange(Helper.ScalingMethodComboBox);

  EnvStr := Helper.GetActiveEnvVars;
  AssertTrue('MAKO FG works without Lossless.dll (ENABLE_MAKO=1)', Pos('ENABLE_MAKO=1', EnvStr) > 0);
  AssertTrue('HDR exposure exports MAKO_DISABLE_HDR_EXPOSURE=0', Pos('MAKO_DISABLE_HDR_EXPOSURE=0', EnvStr) > 0);
  AssertTrue('HDR exposure exports DXVK_HDR=1', Pos('DXVK_HDR=1', EnvStr) > 0);
  AssertTrue('Anti-Lag exports MAKO_ANTI_LAG=1', Pos('MAKO_ANTI_LAG=1', EnvStr) > 0);
  AssertTrue('Wine child window hack exported', Pos('WINE_DISABLE_VK_CHILD_WINDOW_RENDERING_HACK=1', EnvStr) > 0);

  Helper.SaveLosslessConfig;
  TomlPath := goverlayform.GetGameConfigDir(goverlayform.FActiveGameName) + 'conf.toml';
  AssertTrue('conf.toml written without Lossless.dll', FileExists(TomlPath));

  TomlSL := TStringList.Create;
  try
    TomlSL.LoadFromFile(TomlPath);
    AssertTrue('conf.toml contains [global] header', Pos('[global]', TomlSL.Text) > 0);
    AssertFalse('conf.toml does not emit legacy hdr_mode', Pos('hdr_mode =', TomlSL.Text) > 0);
  finally
    TomlSL.Free;
  end;

  ParseMakoToml(TomlPath, Cfg);
  AssertTrue('FG enabled without Lossless.dll', Cfg.FrameGenEnabled);
  AssertEquals('FG model is mako-fg', 'mako-fg', Cfg.FrameGenModel);
  AssertEquals('MAKO FG mode is performance', 'performance', Cfg.MakoFgMode);
  AssertEquals('HDR quality is balanced', 'balanced', Cfg.HdrQuality);
  AssertTrue('Anti-Lag persisted', Cfg.AntiLag);
  AssertTrue('Mailbox compat persisted', Cfg.MailboxCompat);
  AssertTrue('Swapchain compat persisted', Cfg.SwapchainCompat);
  AssertTrue('Overlay persisted', Cfg.Overlay);
  AssertEquals('Overlay style is bar', 'bar', Cfg.OverlayStyle);
  AssertEquals('Overlay bar pos is bottom', 'bottom', Cfg.OverlayBarPosition);
  AssertEquals('Overlay size is small', 'small', Cfg.OverlaySize);
  AssertEquals('Overlay opacity is 80', 80, Cfg.OverlayOpacity);

  // Switch away from MAKO -> Wayland restored
  Helper.SetInterpolationMethod(imNone);
  AssertTrue('Wayland checkbox re-enabled after leaving MAKO', goverlayform.enwaylandCheckBox.Enabled);
  AssertTrue('Wayland checkbox restored to checked', goverlayform.enwaylandCheckBox.Checked);
end;

procedure TGoverlayGuiTests.TestMakoGpuHeadroomHandheldApuWarning;
var
  Helper: TLosslessScalingTabHelper;
begin
  goverlayform.optiscalerLabelClick(nil);
  goverlayform.goverlayPageControl.ActivePage := goverlayform.losslessScalingTabSheet;
  goverlayform.losslessScalingTabSheetShow(nil);
  Helper := TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper);
  AssertNotNull('LosslessScalingTabHelper assigned', Helper);
  AssertNotNull('GpuHeadroomComboBox assigned', Helper.GpuHeadroomComboBox);
  AssertNotNull('GpuHeadroomWarnLbl assigned', Helper.GpuHeadroomWarnLbl);

  Helper.SetInterpolationMethod(imMako);

  // 1. Default 0% keeps warning hidden even on handheld/APU
  Helper.IsHandheldOrAPU := True;
  Helper.GpuHeadroomComboBox.ItemIndex := 0;
  Helper.ControlStateChange(Helper.GpuHeadroomComboBox);
  AssertFalse('Warning hidden when GPU headroom is Off (0%) on handheld/APU', Helper.GpuHeadroomWarnLbl.Visible);
  AssertEquals('Headroom remains at 0%', 0, Helper.GpuHeadroomComboBox.ItemIndex);

  // 2. Selecting > 0% on handheld/APU shows warning and preserves user selection
  Helper.GpuHeadroomComboBox.ItemIndex := 2; // 10%
  Helper.ControlStateChange(Helper.GpuHeadroomComboBox);
  AssertTrue('Warning shown when GPU headroom > 0% on handheld/APU', Helper.GpuHeadroomWarnLbl.Visible);
  AssertEquals('User headroom selection (10%) preserved without silent override', 2, Helper.GpuHeadroomComboBox.ItemIndex);

  // 3. Discrete GPU hides warning even when headroom > 0%
  Helper.IsHandheldOrAPU := False;
  AssertFalse('Warning hidden on discrete GPU when headroom > 0%', Helper.GpuHeadroomWarnLbl.Visible);
  AssertEquals('Headroom selection preserved on discrete GPU', 2, Helper.GpuHeadroomComboBox.ItemIndex);

  // 4. Switching back to handheld/APU shows warning; switching away from MAKO hides it
  Helper.IsHandheldOrAPU := True;
  AssertTrue('Warning re-shown on handheld/APU when headroom > 0%', Helper.GpuHeadroomWarnLbl.Visible);
  Helper.SetInterpolationMethod(imLsfg);
  AssertFalse('Warning hidden in lsfg-vk mode', Helper.GpuHeadroomWarnLbl.Visible);
  Helper.SetInterpolationMethod(imNone);
  AssertFalse('Warning hidden in none mode', Helper.GpuHeadroomWarnLbl.Visible);

  // 5. Reloading persisted config with > 0% headroom shows warning silently and preserves 10%
  Helper.SetInterpolationMethod(imMako);
  Helper.GpuHeadroomComboBox.ItemIndex := 2;
  Helper.ControlStateChange(Helper.GpuHeadroomComboBox);
  Helper.SaveLosslessConfig;
  Helper.LoadLosslessConfig;
  AssertEquals('Persisted 10% headroom reloaded without silent reset to 0%', 2, Helper.GpuHeadroomComboBox.ItemIndex);
  AssertTrue('Warning shown after loading persisted > 0% headroom on handheld/APU', Helper.GpuHeadroomWarnLbl.Visible);

  // Clean up back to default 0%
  Helper.GpuHeadroomComboBox.ItemIndex := 0;
  Helper.ControlStateChange(Helper.GpuHeadroomComboBox);
  Helper.SaveLosslessConfig;
end;

procedure TGoverlayGuiTests.TestMakoUpdateNotificationPersistenceAndHomeSync;
var
  Helper: TLosslessScalingTabHelper;
  StateDir, StateFile: string;
  SL: TStringList;
begin
  StateDir := IncludeTrailingPathDelimiter(GetUserDir) + '.local/share/mako-render';
  ForceDirectories(StateDir);
  StateFile := StateDir + '/active-renderer.json';
  SL := TStringList.Create;
  try
    SL.Add('{"version": "3.0.0", "prefix": "/home/test"}');
    SL.SaveToFile(StateFile);
  finally
    SL.Free;
  end;

  goverlayform.optiscalerLabel.OnClick(goverlayform.optiscalerLabel);
  goverlayform.goverlayPageControl.ActivePage := goverlayform.losslessScalingTabSheet;
  Helper := TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper);
  AssertNotNull('Helper exists', Helper);

  try
    // Simulate detecting a newer version 3.1.0 (local is 3.0.0)
    Helper.SetMakoUpdateState('3.1.0', True);

    // 1. Check Lossless Scaling tab display
    AssertTrue('MakoUpdateAvailable is True', Helper.MakoUpdateAvailable);
    AssertEquals('MakoRemoteVer is 3.1.0', '3.1.0', Helper.MakoRemoteVer);
    AssertTrue('Engine status shows arrow indicator', Pos('→ 3.1.0', Helper.MakoStatusLabel.Caption) > 0);
    AssertEquals('Engine status has accent update color ($0044AAFF)', $0044AAFF, Helper.MakoStatusLabel.Font.Color);
    AssertTrue('Install update button is visible', Helper.InstallBtn.Visible);
    AssertEquals('Install button caption is Install update', 'Install update', Helper.InstallBtn.Caption);

    // 2. Check Home tab synchronization
    goverlayform.ShowHomeTab;
    goverlayform.RefreshHomeMakoStatus;
    AssertTrue('Home tab module 6 shows arrow indicator', Pos('→ 3.1.0', goverlayform.FHomeModVerLbls[6].Caption) > 0);
    AssertEquals('Home tab module 6 has accent update color ($0044AAFF)', $0044AAFF, goverlayform.FHomeModVerLbls[6].Font.Color);

    // 3. Switch back to Lossless Scaling tab and ensure update state is NOT wiped out
    goverlayform.goverlayPageControl.ActivePage := goverlayform.losslessScalingTabSheet;
    AssertTrue('After switching back, update state persists on label', Pos('→ 3.1.0', Helper.MakoStatusLabel.Caption) > 0);
    AssertTrue('After switching back, install button remains visible', Helper.InstallBtn.Visible);
  finally
    // Reset state
    Helper.SetMakoUpdateState('', False);
    if FileExists(StateFile) then DeleteFile(StateFile);
  end;
end;

procedure TGoverlayGuiTests.TestUniversalRuntimeUpdateDowngradesSuppressed;
var
  Helper: TLosslessScalingTabHelper;
  StateDir, StateFile: string;
  SL: TStringList;
begin
  // Seed the simulated local MAKO runtime version 4.0.0.
  StateDir := IncludeTrailingPathDelimiter(GetUserDir) + '.local/share/mako-render';
  ForceDirectories(StateDir);
  StateFile := StateDir + '/active-renderer.json';
  SL := TStringList.Create;
  try
    SL.Add('{"version": "4.0.0", "prefix": "/home/test"}');
    SL.SaveToFile(StateFile);
  finally
    SL.Free;
  end;

  goverlayform.optiscalerLabel.OnClick(goverlayform.optiscalerLabel);
  goverlayform.goverlayPageControl.ActivePage := goverlayform.losslessScalingTabSheet;
  Helper := TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper);
  AssertNotNull('Lossless helper is assigned', Helper);

  try
    // 1. Older remote version 3.0.0 must be suppressed by the runtime comparison.
    Helper.ApplyMakoUpdateResult('4.0.0', '3.0.0');
    AssertTrue('Downgrade comparison 3.0.0 vs 4.0.0 yields <= 0',
      CompareVersions('3.0.0', '4.0.0') <= 0);
    AssertFalse('FMakoUpdateAvailable remains False on downgrade', Helper.FMakoUpdateAvailable);
    AssertFalse('FLsInstallBtn is not showing an update on downgrade', Helper.InstallBtn.Visible);

    goverlayform.RefreshHomeMakoStatus;
    AssertFalse('Home tab does not show a downgrade arrow',
      Pos('4.0.0 → 3.0.0', goverlayform.FHomeModVerLbls[6].Caption) > 0);

    // 2. Newer remote version 4.5.0 must surface the upgrade affordances.
    Helper.FMakoRemoteVer := '4.5.0';
    Helper.FMakoUpdateAvailable := True;
    goverlayform.RefreshHomeMakoStatus;
    AssertTrue('Home tab displays upgrade arrow when remote is newer',
      Pos('4.0.0 → 4.5.0', goverlayform.FHomeModVerLbls[6].Caption) > 0);
  finally
    // Reset state.
    Helper.SetMakoUpdateState('', False);
    goverlayform.RefreshHomeMakoStatus;
    if FileExists(StateFile) then DeleteFile(StateFile);
  end;
end;

procedure TGoverlayGuiTests.TestLsfgVkUpdateNotificationPersistenceAndHomeSync;
var
  Helper: TLosslessScalingTabHelper;
  LayerDir, LayerFile: string;
  SL: TStringList;
begin
  LayerDir := IncludeTrailingPathDelimiter(GetUserDir) + '.local/share/vulkan/implicit_layer.d';
  ForceDirectories(LayerDir);
  LayerFile := LayerDir + '/VkLayer_LSFGVK_frame_generation.json';
  SL := TStringList.Create;
  try
    SL.Add('{"file_format_version": "1.0.0", "layer": {"name": "VK_LAYER_LSFGVK_frame_generation", "type": "GLOBAL", "library_path": "liblsfg-vk.so", "api_version": "1.3.0", "implementation_version": "1.0.0", "description": "LSFG-VK"}}');
    SL.SaveToFile(LayerFile);
  finally
    SL.Free;
  end;

  goverlayform.optiscalerLabel.OnClick(goverlayform.optiscalerLabel);
  goverlayform.goverlayPageControl.ActivePage := goverlayform.losslessScalingTabSheet;
  Helper := TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper);
  AssertNotNull('Helper exists', Helper);

  try
    // Simulate detecting a newer version 2.0.0 (local is 1.0.0)
    Helper.SetLsfgUpdateState('2.0.0', True);

    // 1. Check Lossless Scaling tab display
    AssertTrue('LsfgUpdateAvailable is True', Helper.LsfgUpdateAvailable);
    AssertEquals('LsfgRemoteVer is 2.0.0', '2.0.0', Helper.LsfgRemoteVer);
    AssertTrue('Lsfg status shows arrow indicator', Pos('→ 2.0.0', Helper.LsfgStatusLabel.Caption) > 0);
    AssertEquals('Lsfg status has accent update color ($0044AAFF)', $0044AAFF, Helper.LsfgStatusLabel.Font.Color);
    AssertTrue('Lsfg install update button is visible', Helper.LsfgInstallBtn.Visible);
    AssertEquals('Lsfg install button caption is Install update', 'Install update', Helper.LsfgInstallBtn.Caption);

    // 2. Check Home tab synchronization
    goverlayform.ShowHomeTab;
    goverlayform.RefreshHomeMakoStatus;
    AssertTrue('Home tab module 5 shows arrow indicator', Pos('→ 2.0.0', goverlayform.FHomeModVerLbls[5].Caption) > 0);
    AssertEquals('Home tab module 5 has accent update color ($0044AAFF)', $0044AAFF, goverlayform.FHomeModVerLbls[5].Font.Color);

    // 3. Switch back to Lossless Scaling tab and ensure update state is NOT wiped out
    goverlayform.goverlayPageControl.ActivePage := goverlayform.losslessScalingTabSheet;
    AssertTrue('After switching back, update state persists on label', Pos('→ 2.0.0', Helper.LsfgStatusLabel.Caption) > 0);
    AssertTrue('After switching back, install button remains visible', Helper.LsfgInstallBtn.Visible);
  finally
    // Reset state
    Helper.SetLsfgUpdateState('', False);
    if FileExists(LayerFile) then DeleteFile(LayerFile);
  end;
end;

procedure TGoverlayGuiTests.TestAfmfUpdateNotificationPersistenceAndHomeSync;
var
  Helper: TLosslessScalingTabHelper;
  LayerDir, LayerFile: string;
  SL: TStringList;
begin
  LayerDir := IncludeTrailingPathDelimiter(GetUserDir) + '.local/share/vulkan/implicit_layer.d';
  ForceDirectories(LayerDir);
  LayerFile := LayerDir + '/afmf-linux.json';
  SL := TStringList.Create;
  try
    SL.Add('{"file_format_version": "1.0.0", "layer": {"name": "VK_LAYER_AFMF_linux", "type": "GLOBAL", "library_path": "libafmf.so", "api_version": "1.3.0", "implementation_version": "1.0.0", "description": "afmf-linux 1.0.0"}}');
    SL.SaveToFile(LayerFile);
  finally
    SL.Free;
  end;

  goverlayform.optiscalerLabel.OnClick(goverlayform.optiscalerLabel);
  goverlayform.goverlayPageControl.ActivePage := goverlayform.losslessScalingTabSheet;
  Helper := TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper);
  AssertNotNull('Helper exists', Helper);

  try
    // Simulate detecting a newer version 1.1.0 (local is 1.0.0)
    Helper.SetAfmfUpdateState('1.1.0', True);

    // 1. Check Lossless Scaling tab display
    AssertTrue('AfmfUpdateAvailable is True', Helper.AfmfUpdateAvailable);
    AssertEquals('AfmfRemoteVer is 1.1.0', '1.1.0', Helper.AfmfRemoteVer);

    // 2. Check Home tab synchronization
    goverlayform.ShowHomeTab;
    goverlayform.RefreshHomeMakoStatus;
    AssertTrue('Home tab module 8 shows arrow indicator', Pos('→ 1.1.0', goverlayform.FHomeModVerLbls[8].Caption) > 0);
    AssertEquals('Home tab module 8 has accent update color ($0044AAFF)', $0044AAFF, goverlayform.FHomeModVerLbls[8].Font.Color);

    // 3. Switch back to Lossless Scaling tab and ensure update state persists
    goverlayform.goverlayPageControl.ActivePage := goverlayform.losslessScalingTabSheet;
    AssertTrue('After switching back, update state persists on label', Pos('→ 1.1.0', Helper.AfmfStatusLabel.Caption) > 0);
    AssertTrue('After switching back, install button remains visible', Helper.AfmfInstallBtn.Visible);
  finally
    // Reset state
    Helper.SetAfmfUpdateState('', False);
    if FileExists(LayerFile) then DeleteFile(LayerFile);
  end;
end;

procedure TGoverlayGuiTests.TestAfmfMultiplierPersistenceAndEnv;
var
  Helper: TLosslessScalingTabHelper;
  EnvVars: string;
begin
  goverlayform.optiscalerLabel.OnClick(goverlayform.optiscalerLabel);
  goverlayform.goverlayPageControl.ActivePage := goverlayform.losslessScalingTabSheet;
  Helper := TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper);
  AssertNotNull('Helper exists', Helper);
  AssertNotNull('AfmfMultiplierComboBox exists', Helper.AfmfMultiplierComboBox);

  Helper.SetInterpolationMethod(imAfmf);
  AssertEquals('Default AFMF multiplier is 2x (index 0)', 0, Helper.AfmfMultiplierComboBox.ItemIndex);

  // Select 3x + Gamescope and verify persistence and env output
  Helper.AfmfMultiplierComboBox.ItemIndex := 1;
  Helper.SaveLosslessConfig;
  AssertEquals('bgmod.conf stores AFMF_MULTIPLIER=3', '3', ReadBgmodConf('Config', AFMF_KEY_MULTIPLIER));
  EnvVars := Helper.GetActiveEnvVars;
  AssertTrue('Env contains AFMF_MULTIPLIER=3', Pos('AFMF_MULTIPLIER=3', EnvVars) > 0);

  // Enable Gamescope via bgmod.conf + reload and verify AFMF_EXTRA_IMAGES scales with multiplier
  with TIniFile.Create(BgmodConfPath) do
  try
    WriteString('Config', 'AFMF_GAMESCOPE', '1');
    WriteInteger('Config', AFMF_KEY_MULTIPLIER, 3);
  finally
    Free;
  end;
  Helper.LoadLosslessConfig;
  AssertEquals('Reloaded AFMF multiplier is 3x (index 1)', 1, Helper.AfmfMultiplierComboBox.ItemIndex);
  EnvVars := Helper.GetActiveEnvVars;
  AssertTrue('Gamescope + 3x exports AFMF_EXTRA_IMAGES=6', Pos('AFMF_EXTRA_IMAGES=6', EnvVars) > 0);

  // Select 4x + Gamescope, save, reload, verify env output
  Helper.AfmfMultiplierComboBox.ItemIndex := 2;
  Helper.SaveLosslessConfig;
  Helper.AfmfMultiplierComboBox.ItemIndex := 0;
  Helper.LoadLosslessConfig;
  AssertEquals('Reloaded AFMF multiplier is 4x (index 2)', 2, Helper.AfmfMultiplierComboBox.ItemIndex);
  EnvVars := Helper.GetActiveEnvVars;
  AssertTrue('Env contains AFMF_MULTIPLIER=4', Pos('AFMF_MULTIPLIER=4', EnvVars) > 0);
  AssertTrue('Gamescope + 4x exports AFMF_EXTRA_IMAGES=7', Pos('AFMF_EXTRA_IMAGES=7', EnvVars) > 0);

  // Switching away from AFMF prunes AFMF_MULTIPLIER
  Helper.SetInterpolationMethod(imNone);
  Helper.SaveLosslessConfig;
  AssertEquals('AFMF_MULTIPLIER pruned when leaving AFMF', '', ReadBgmodConf('Config', AFMF_KEY_MULTIPLIER));
end;

procedure TGoverlayGuiTests.TestDlssNrAdvancedDialogHidesOptimizedLayersOnRdna4;
var
  Dlg: TDlssNrAdvancedDialog;
begin
  Dlg := TDlssNrAdvancedDialog.CreateNew(nil);
  try
    AssertTrue('OptimizedLayers visible by default', Dlg.OptimizedLayersComboBox.Visible);
    AssertEquals('Default dialog height is 430', 430, Dlg.Height);

    Dlg.ConfigureForArch(True);
    AssertFalse('RDNA4 hides OptimizedLayers label', Dlg.OptimizedLayersLabel.Visible);
    AssertFalse('RDNA4 hides OptimizedLayers combo', Dlg.OptimizedLayersComboBox.Visible);
    AssertEquals('RDNA4 shrinks dialog height to 370', 370, Dlg.Height);

    Dlg.ConfigureForArch(False);
    AssertTrue('RDNA3 restores OptimizedLayers label', Dlg.OptimizedLayersLabel.Visible);
    AssertTrue('RDNA3 restores OptimizedLayers combo', Dlg.OptimizedLayersComboBox.Visible);
    AssertEquals('RDNA3 restores dialog height to 430', 430, Dlg.Height);
  finally
    Dlg.Free;
  end;
end;

procedure TGoverlayGuiTests.TestLsfgVkBuildsHtmlParsingIgnoresGitVersion;
var
  SampleHtml, OutUrl, ExtractedVer: string;
begin
  // Upstream builds.lsfg-vk.dev HTML with git autobuild, release candidate, and stable release
  SampleHtml :=
    '<!DOCTYPE html>' + LineEnding +
    '<html><body>' + LineEnding +
    '<table>' + LineEnding +
    '<tr><td><a href="lsfg-vk-2.0.0.r1.g0e7a389.tar.xz">&gt;&gt; Latest git version (2.0.0.r1.g0e7a389) &lt;&lt;</a></td><td>08-Sep-2026 11:05</td></tr>' + LineEnding +
    '<tr><td><a href="lsfg-vk-2.0.0.tar.xz">&gt;&gt; Latest release candidate (2.0.0) &lt;&lt;</a></td><td>05-Sep-2026 16:57</td></tr>' + LineEnding +
    '<tr><td><a href="lsfg-vk-2.0.0.tar.xz">&gt;&gt; Latest release (2.0.0) &lt;&lt;</a></td><td>05-Sep-2026 16:57</td></tr>' + LineEnding +
    '</table>' + LineEnding +
    '</body></html>';

  ExtractedVer := ParseLsfgVkBuildsHtml(SampleHtml, OutUrl);
  AssertEquals('Must extract stable release version and ignore git version and RC', '2.0.0', ExtractedVer);
  AssertEquals('Must extract stable release download URL', 'https://builds.lsfg-vk.dev/lsfg-vk-2.0.0.tar.xz', OutUrl);

  // When only git autobuilds exist (no official release), Result must be empty
  SampleHtml :=
    '<tr><td><a href="lsfg-vk-2.0.0.r1.g0e7a389.tar.xz">&gt;&gt; Latest git version (2.0.0.r1.g0e7a389) &lt;&lt;</a></td></tr>';
  ExtractedVer := ParseLsfgVkBuildsHtml(SampleHtml, OutUrl);
  AssertEquals('Must return empty string when no official release is present', '', ExtractedVer);
  AssertEquals('Url must be empty string when no official release is present', '', OutUrl);
end;

procedure TGoverlayGuiTests.TestMangoHudPresetsToggleSynchronization;
var
  Helper: TMangoHudUiHelper;
begin
  goverlayform.mangohudLabel.OnClick(goverlayform.mangohudLabel);
  Helper := TMangoHudUiHelper(goverlayform.FMangoHelper);
  AssertTrue('MangoHud Helper is assigned', Assigned(Helper));

  // 1. Click "Full" preset (layout card 0)
  Helper.PresetCardClick(goverlayform.FPresetLayoutCards[0]);
  AssertTrue('Full preset: FhudcompactToggle is True', Helper.FhudcompactToggle.Checked);
  AssertTrue('Full preset: FgpuavgloadToggle is True', Helper.FgpuavgloadToggle.Checked);
  AssertTrue('Full preset: FfpsToggle is True', Helper.FfpsToggle.Checked);
  AssertTrue('Full preset: FdistroinfoToggle is True', Helper.FdistroinfoToggle.Checked);
  AssertFalse('Full preset: FhidehudToggle is False (excluded)', Helper.FhidehudToggle.Checked);
  AssertFalse('Full preset: FengineshortToggle is False (excluded)', Helper.FengineshortToggle.Checked);

  // 2. Click "Basic" preset (layout card 1)
  Helper.PresetCardClick(goverlayform.FPresetLayoutCards[1]);
  AssertTrue('Basic preset: FfpsToggle is True', Helper.FfpsToggle.Checked);
  AssertTrue('Basic preset: FframetimegraphToggle is True', Helper.FframetimegraphToggle.Checked);
  AssertTrue('Basic preset: FgpuavgloadToggle is True', Helper.FgpuavgloadToggle.Checked);
  AssertFalse('Basic preset: FhudcompactToggle is False', Helper.FhudcompactToggle.Checked);
  AssertFalse('Basic preset: FdistroinfoToggle is False', Helper.FdistroinfoToggle.Checked);
  AssertFalse('Basic preset: FwineToggle is False', Helper.FwineToggle.Checked);

  // 3. Click "FPS Only" preset (layout card 3)
  Helper.PresetCardClick(goverlayform.FPresetLayoutCards[3]);
  AssertFalse('FPS Only: FfpsToggle is False', Helper.FfpsToggle.Checked);
  AssertFalse('FPS Only: FgpuavgloadToggle is False', Helper.FgpuavgloadToggle.Checked);
  AssertFalse('FPS Only: FdistroinfoToggle is False', Helper.FdistroinfoToggle.Checked);

  // 4. Click "Basic Horizontal" preset (layout card 2)
  Helper.PresetCardClick(goverlayform.FPresetLayoutCards[2]);
  AssertTrue('Basic Horizontal: FfpsToggle is True', Helper.FfpsToggle.Checked);
  AssertTrue('Basic Horizontal: FengineversionToggle is True', Helper.FengineversionToggle.Checked);
  AssertFalse('Basic Horizontal: FdistroinfoToggle is False', Helper.FdistroinfoToggle.Checked);

  // 5. Test sub-tab show synchronization
  goverlayform.visualTabSheet.Show;
  goverlayform.performanceTabSheet.Show;
  goverlayform.metricsTabSheet.Show;
  goverlayform.extrasTabSheet.Show;
  AssertTrue('Toggles remain synced after sub-tab navigation', Helper.FfpsToggle.Checked);
end;

procedure TGoverlayGuiTests.TestMangoHudMetricGraphs;
var
  Helper: TMangoHudUiHelper;
  C: string;
begin
  NavigateMangoHud;
  goverlayform.goverlayPageControl.ActivePage := goverlayform.metricsTabSheet;
  Helper := TMangoHudUiHelper(goverlayform.FMangoHelper);
  AssertTrue('MangoHud Helper assigned', Assigned(Helper));

  // 1. Verify the 8 metric toggles have HasGraphButton = True
  AssertTrue('FgpuavgloadToggle has graph button', Helper.FgpuavgloadToggle.HasGraphButton);
  AssertTrue('FvramusageToggle has graph button', Helper.FvramusageToggle.HasGraphButton);
  AssertTrue('FgpufreqToggle has graph button', Helper.FgpufreqToggle.HasGraphButton);
  AssertTrue('FgpumemfreqToggle has graph button', Helper.FgpumemfreqToggle.HasGraphButton);
  AssertTrue('FgputempToggle has graph button', Helper.FgputempToggle.HasGraphButton);
  AssertTrue('FcpuavgloadToggle has graph button', Helper.FcpuavgloadToggle.HasGraphButton);
  AssertTrue('FcputempToggle has graph button', Helper.FcputempToggle.HasGraphButton);
  AssertTrue('FramusageToggle has graph button', Helper.FramusageToggle.HasGraphButton);

  // 2. Turn on some metrics and activate graphs
  goverlayform.gpuavgloadCheckBox.Checked := True;
  Helper.FgpuavgloadToggle.GraphActive    := True;

  goverlayform.vramusageCheckBox.Checked  := True;
  Helper.FvramusageToggle.GraphActive     := True;

  goverlayform.cputempCheckBox.Checked    := True;
  Helper.FcputempToggle.GraphActive       := True;

  goverlayform.cpuavgloadCheckBox.Checked := True;
  Helper.FcpuavgloadToggle.GraphActive    := False;

  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('graphs= directive written', Pos('graphs=', C) > 0);
  AssertTrue('graphs contains gpu_load', Pos('gpu_load', C) > 0);
  AssertTrue('graphs contains vram', Pos('vram', C) > 0);
  AssertTrue('graphs contains cpu_temp', Pos('cpu_temp', C) > 0);
  AssertFalse('graphs does not contain cpu_load when graph not active', Pos('graphs=cpu_load', C) > 0);

  // 3. Test reload roundtrip
  goverlayform.LoadMangoHudConfig;
  AssertTrue('gpuavgload reloaded checked', goverlayform.gpuavgloadCheckBox.Checked);
  AssertTrue('FgpuavgloadToggle reloaded GraphActive', Helper.FgpuavgloadToggle.GraphActive);
  AssertTrue('vramusage reloaded checked', goverlayform.vramusageCheckBox.Checked);
  AssertTrue('FvramusageToggle reloaded GraphActive', Helper.FvramusageToggle.GraphActive);
  AssertTrue('cputemp reloaded checked', goverlayform.cputempCheckBox.Checked);
  AssertTrue('FcputempToggle reloaded GraphActive', Helper.FcputempToggle.GraphActive);
  AssertFalse('FcpuavgloadToggle reloaded GraphActive is False', Helper.FcpuavgloadToggle.GraphActive);

  // 4. Test disabling a metric disables its graph output
  goverlayform.gpuloadcolorCheckBox.Checked := False;
  goverlayform.gpuavgloadCheckBox.Checked := False;
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('graphs= still present', Pos('graphs=', C) > 0);
  AssertTrue('graphs contains vram,cpu_temp', (Pos('graphs=vram,cpu_temp', C) > 0) or (Pos('graphs=cpu_temp,vram', C) > 0));
  AssertFalse('gpu_load omitted from graphs line', (Pos('graphs=gpu_load', C) > 0) or (Pos(',gpu_load', C) > 0) or (Pos('gpu_load,', C) > 0));

  // 5. Test turning off all graphs removes graphs= line
  Helper.FvramusageToggle.GraphActive := False;
  Helper.FcputempToggle.GraphActive := False;
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertFalse('graphs= omitted when no graphs active', Pos('graphs=', C) > 0);

  // 6. Test preset activation always resets graphs
  goverlayform.gpuavgloadCheckBox.Checked := True;
  Helper.FgpuavgloadToggle.GraphActive := True;
  goverlayform.cputempCheckBox.Checked := True;
  Helper.FcputempToggle.GraphActive := True;
  SaveMango;
  C := ReadFileText(MangoConfPath);
  AssertTrue('graphs active before preset', Pos('graphs=', C) > 0);

  // Click Full preset
  Helper.PresetCardClick(goverlayform.FPresetLayoutCards[0]);
  AssertFalse('Full preset resets FgpuavgloadToggle graph', Helper.FgpuavgloadToggle.GraphActive);
  AssertFalse('Full preset resets FcputempToggle graph', Helper.FcputempToggle.GraphActive);
  C := ReadFileText(MangoConfPath);
  AssertFalse('Full preset writes no graphs=', Pos('graphs=', C) > 0);

  // Click Basic preset
  goverlayform.vramusageCheckBox.Checked := True;
  Helper.FvramusageToggle.GraphActive := True;
  SaveMango;
  Helper.PresetCardClick(goverlayform.FPresetLayoutCards[1]);
  AssertFalse('Basic preset resets FvramusageToggle graph', Helper.FvramusageToggle.GraphActive);
  C := ReadFileText(MangoConfPath);
  AssertFalse('Basic preset writes no graphs=', Pos('graphs=', C) > 0);
end;

procedure TGoverlayGuiTests.TestMangoHudLoadColorPresets;
var
  Helper: TMangoHudUiHelper;
begin
  Helper := TMangoHudUiHelper(goverlayform.FMangoHelper);
  AssertTrue('MangoHud Helper is assigned', Assigned(Helper));

  // Mango preset: low=white, medium=orange, high=red
  goverlayform.mangocolorBitBtnClick(nil);
  AssertEquals('Mango preset: gpuload1 is white', TColor(clWhite), TColor(goverlayform.gpuload1ColorButton.ButtonColor));
  AssertEquals('Mango preset: cpuload1 is white', TColor(clWhite), TColor(goverlayform.cpuload1ColorButton.ButtonColor));
  AssertEquals('Mango preset: gpuload2 is orange', TColor(8366847), TColor(goverlayform.gpuload2ColorButton.ButtonColor));
  AssertEquals('Mango preset: cpuload2 is orange', TColor(8366847), TColor(goverlayform.cpuload2ColorButton.ButtonColor));
  AssertEquals('Mango preset: gpuload3 is red', TColor(204), TColor(goverlayform.gpuload3ColorButton.ButtonColor));
  AssertEquals('Mango preset: cpuload3 is red', TColor(204), TColor(goverlayform.cpuload3ColorButton.ButtonColor));

  // GOverlay preset: low=signature cyan, medium=orange, high=red
  goverlayform.goverlayBitBtnClick(nil);
  AssertEquals('GOverlay preset: gpuload1 is cyan', TColor($00F0BE30), TColor(goverlayform.gpuload1ColorButton.ButtonColor));
  AssertEquals('GOverlay preset: cpuload1 is cyan', TColor($00F0BE30), TColor(goverlayform.cpuload1ColorButton.ButtonColor));
  AssertEquals('GOverlay preset: gpuload2 is orange', TColor(8366847), TColor(goverlayform.gpuload2ColorButton.ButtonColor));
  AssertEquals('GOverlay preset: cpuload2 is orange', TColor(8366847), TColor(goverlayform.cpuload2ColorButton.ButtonColor));
  AssertEquals('GOverlay preset: gpuload3 is red', TColor(204), TColor(goverlayform.gpuload3ColorButton.ButtonColor));
  AssertEquals('GOverlay preset: cpuload3 is red', TColor(204), TColor(goverlayform.cpuload3ColorButton.ButtonColor));

  // White preset: all load colors white
  goverlayform.whitecolorBitBtnClick(nil);
  AssertEquals('White preset: gpuload1 is white', TColor(clWhite), TColor(goverlayform.gpuload1ColorButton.ButtonColor));
  AssertEquals('White preset: gpuload2 is white', TColor(clWhite), TColor(goverlayform.gpuload2ColorButton.ButtonColor));
  AssertEquals('White preset: gpuload3 is white', TColor(clWhite), TColor(goverlayform.gpuload3ColorButton.ButtonColor));
  AssertEquals('White preset: cpuload1 is white', TColor(clWhite), TColor(goverlayform.cpuload1ColorButton.ButtonColor));
  AssertEquals('White preset: cpuload2 is white', TColor(clWhite), TColor(goverlayform.cpuload2ColorButton.ButtonColor));
  AssertEquals('White preset: cpuload3 is white', TColor(clWhite), TColor(goverlayform.cpuload3ColorButton.ButtonColor));

  // Afterburner preset: all load colors fuchsia
  goverlayform.afterburnercolorBitBtn1Click(nil);
  AssertEquals('Afterburner preset: gpuload1 is fuchsia', TColor(clFuchsia), TColor(goverlayform.gpuload1ColorButton.ButtonColor));
  AssertEquals('Afterburner preset: gpuload2 is fuchsia', TColor(clFuchsia), TColor(goverlayform.gpuload2ColorButton.ButtonColor));
  AssertEquals('Afterburner preset: gpuload3 is fuchsia', TColor(clFuchsia), TColor(goverlayform.gpuload3ColorButton.ButtonColor));
  AssertEquals('Afterburner preset: cpuload1 is fuchsia', TColor(clFuchsia), TColor(goverlayform.cpuload1ColorButton.ButtonColor));
  AssertEquals('Afterburner preset: cpuload2 is fuchsia', TColor(clFuchsia), TColor(goverlayform.cpuload2ColorButton.ButtonColor));
  AssertEquals('Afterburner preset: cpuload3 is fuchsia', TColor(clFuchsia), TColor(goverlayform.cpuload3ColorButton.ButtonColor));

  // Reset restores the default load gradient
  Helper.ResetMangoHudControls;
  AssertEquals('Reset: gpuload1 is white', TColor(clWhite), TColor(goverlayform.gpuload1ColorButton.ButtonColor));
  AssertEquals('Reset: gpuload2 is orange', TColor(8366847), TColor(goverlayform.gpuload2ColorButton.ButtonColor));
  AssertEquals('Reset: gpuload3 is red', TColor(204), TColor(goverlayform.gpuload3ColorButton.ButtonColor));
end;

procedure TGoverlayGuiTests.TestPreviewLaunchEnvironmentHonorsToolToggles;
var
  GlobalConfPath: string;
  Ini: TIniFile;
  i: Integer;
begin
  goverlayform.FActiveGameName := '';
  for i := 0 to 14 do
    if Assigned(goverlayform.FVsTrackbars[i]) then
      goverlayform.FVsTrackbars[i].Position := VKSUMI_DEFAULTS[i];
  if Assigned(goverlayform.FVsDaltonizeCombo) then
    goverlayform.FVsDaltonizeCombo.ItemIndex := 0;
  if Assigned(goverlayform.FVsCompareCB) then
    goverlayform.FVsCompareCB.Checked := False;
  GlobalConfPath := goverlayform.GetGameConfigDir('') + 'bgmod.conf';
  ForceDirectories(ExtractFilePath(GlobalConfPath));

  Ini := TIniFile.Create(GlobalConfPath);
  try
    Ini.WriteString('Env', 'CUSTOM_PREVIEW_TEST', 'active_tweak');
    Ini.WriteString('Config', 'GOVERLAY_MANGOHUD', '1');
    Ini.WriteString('Config', 'GOVERLAY_VKBASALT', '1');
    Ini.WriteString('Config', 'GOVERLAY_OPTISCALER', '1');
    Ini.WriteString('Config', 'UPSCALER_TYPE', '0');
    Ini.WriteString('Config', 'GOVERLAY_TWEAKS', '1');
  finally
    Ini.Free;
  end;

  // 1. When all tools are enabled in global mode
  goverlayform.FNavToolEnabled[0] := True;
  goverlayform.FNavToolEnabled[1] := True;
  goverlayform.FNavToolEnabled[2] := True;
  goverlayform.FNavToolEnabled[3] := True;
  if Assigned(goverlayform.FVsMasterToggle) then
  begin
    goverlayform.FLoadingConfig := True;
    try
      goverlayform.FVsMasterToggle.Checked := True;
    finally
      goverlayform.FLoadingConfig := False;
    end;
  end;

  if Assigned(goverlayform.FReshadeHelper) then
  begin
    TReshadeTabHelper(goverlayform.FReshadeHelper).SelectMethod(rmNone);
    AssertTrue('GetVkBasaltLaunchEnv sets ENABLE_VKBASALT=0 when None selected',
      Pos('ENABLE_VKBASALT=0', goverlayform.GetVkBasaltLaunchEnv) > 0);
    AssertTrue('GetVkBasaltLaunchEnv sets DISABLE_VKBASALT=1 when None selected',
      Pos('DISABLE_VKBASALT=1', goverlayform.GetVkBasaltLaunchEnv) > 0);
    AssertEquals('GetVkBasaltLaunchEnv omits ENABLE_VKBASALT=1 when None selected',
      0, Pos('ENABLE_VKBASALT=1', goverlayform.GetVkBasaltLaunchEnv));

    TReshadeTabHelper(goverlayform.FReshadeHelper).SelectMethod(rmReshade);
    AssertTrue('GetVkBasaltLaunchEnv sets ENABLE_VKBASALT=0 when ReShade selected',
      Pos('ENABLE_VKBASALT=0', goverlayform.GetVkBasaltLaunchEnv) > 0);
    AssertTrue('GetVkBasaltLaunchEnv sets DISABLE_VKBASALT=1 when ReShade selected',
      Pos('DISABLE_VKBASALT=1', goverlayform.GetVkBasaltLaunchEnv) > 0);
    AssertEquals('GetVkBasaltLaunchEnv omits ENABLE_VKBASALT=1 when ReShade selected',
      0, Pos('ENABLE_VKBASALT=1', goverlayform.GetVkBasaltLaunchEnv));

    TReshadeTabHelper(goverlayform.FReshadeHelper).SelectMethod(rmVkBasalt);
  end;

  AssertTrue('GetMangoHudLaunchEnv includes MANGOHUD=1 when enabled', Pos('MANGOHUD=1', goverlayform.GetMangoHudLaunchEnv) > 0);
  AssertTrue('GetVkBasaltLaunchEnv includes ENABLE_VKBASALT=1 when vkBasalt enabled', Pos('ENABLE_VKBASALT=1', goverlayform.GetVkBasaltLaunchEnv) > 0);
  AssertTrue('GetVkSumiLaunchEnv disables vkSumi when sliders are at defaults',
    (Pos('ENABLE_VKSUMI=0', goverlayform.GetVkSumiLaunchEnv) > 0) and
    (Pos('DISABLE_VKSUMI=1', goverlayform.GetVkSumiLaunchEnv) > 0) and
    (Pos('ENABLE_VKSUMI=1', goverlayform.GetVkSumiLaunchEnv) = 0));
  if Assigned(goverlayform.FVsTrackbars[0]) then
  begin
    goverlayform.FVsTrackbars[0].Position := 120;
    AssertTrue('IsVkSumiActive is True when slider is customized', goverlayform.IsVkSumiActive);
    AssertTrue('GetVkSumiLaunchEnv includes ENABLE_VKSUMI=1 when vkSumi is customized',
      Pos('ENABLE_VKSUMI=1', goverlayform.GetVkSumiLaunchEnv) > 0);
  end;
  AssertTrue('GetTweaksLaunchEnv includes CUSTOM_PREVIEW_TEST when enabled', Pos('CUSTOM_PREVIEW_TEST="active_tweak"', goverlayform.GetTweaksLaunchEnv) > 0);

  // 2. When tools are disabled in global mode
  goverlayform.FNavToolEnabled[0] := False;
  goverlayform.FNavToolEnabled[1] := False;
  goverlayform.FNavToolEnabled[2] := False;
  goverlayform.FNavToolEnabled[3] := False;

  AssertTrue('GetMangoHudLaunchEnv suppresses MangoHud when disabled globally', Pos('MANGOHUD=0', goverlayform.GetMangoHudLaunchEnv) > 0);
  AssertTrue('GetMangoHudLaunchEnv sets DISABLE_MANGOHUD=1 when disabled globally', Pos('DISABLE_MANGOHUD=1', goverlayform.GetMangoHudLaunchEnv) > 0);
  AssertTrue('GetVkBasaltLaunchEnv sets ENABLE_VKBASALT=0 when disabled globally', Pos('ENABLE_VKBASALT=0', goverlayform.GetVkBasaltLaunchEnv) > 0);
  AssertTrue('GetVkSumiLaunchEnv sets ENABLE_VKSUMI=0 and DISABLE_VKSUMI=1 when disabled globally',
    (Pos('ENABLE_VKSUMI=0', goverlayform.GetVkSumiLaunchEnv) > 0) and
    (Pos('DISABLE_VKSUMI=1', goverlayform.GetVkSumiLaunchEnv) > 0));
  AssertEquals('GetLosslessScalingLaunchEnv is empty when disabled globally', '', goverlayform.GetLosslessScalingLaunchEnv);
  AssertEquals('GetTweaksLaunchEnv is empty when disabled globally', '', goverlayform.GetTweaksLaunchEnv);
  if Assigned(goverlayform.FVsTrackbars[0]) then
    goverlayform.FVsTrackbars[0].Position := 100;

  // 3. When in game-specific mode
  goverlayform.FActiveGameName := 'TestGamePreview';
  goverlayform.FNavToolEnabled[0] := False;
  AssertTrue('GetMangoHudLaunchEnv suppresses MangoHud when disabled for game', Pos('MANGOHUD=0', goverlayform.GetMangoHudLaunchEnv) > 0);

  goverlayform.FNavToolEnabled[0] := True;
  AssertTrue('GetMangoHudLaunchEnv includes MANGOHUD=1 when enabled for game', Pos('MANGOHUD=1', goverlayform.GetMangoHudLaunchEnv) > 0);
  AssertTrue('GetMangoHudLaunchEnv includes config file prefix for game', Pos('MANGOHUD_CONFIGFILE=', goverlayform.GetMangoHudLaunchEnv) > 0);

  // Cleanup
  goverlayform.FActiveGameName := '';
  goverlayform.FNavToolEnabled[0] := True;
  goverlayform.FNavToolEnabled[1] := True;
  goverlayform.FNavToolEnabled[2] := True;
  goverlayform.FNavToolEnabled[3] := True;
  goverlayform.ApplyToolEnabledState(0, True);
  goverlayform.ApplyToolEnabledState(1, True);
  goverlayform.ApplyToolEnabledState(2, True);
  goverlayform.ApplyToolEnabledState(3, True);
  if Assigned(goverlayform.FVsMasterToggle) then
  begin
    goverlayform.FLoadingConfig := True;
    try
      goverlayform.FVsMasterToggle.Checked := False;
    finally
      goverlayform.FLoadingConfig := False;
    end;
  end;
end;

procedure TGoverlayGuiTests.TestFastGamesTabReturnAndInPlaceBadgeUpdate;
var
  TestCard: TPanel;
  TestCardImg: TImage;
  SavedCardRef: TPanel;
  CfgDir, BaseHintText: string;
  i: Integer;
  HasBadge2: Boolean;
begin
  goverlayform.FGamesLoaded := True;
  if not Assigned(goverlayform.FCardPanels) then
    goverlayform.FCardPanels := TList.Create;

  // Create a mock game card
  TestCard := TPanel.Create(goverlayform.FGamesScrollBox);
  BaseHintText := '(777777) FastNavTestGame' + LineEnding + '/path/to/fastnav';
  TestCard.Hint := BaseHintText;
  TestCard.Tag := 0;
  TestCardImg := TImage.Create(TestCard);
  TestCardImg.Tag := 9995;
  TestCardImg.Parent := TestCard;
  TestCardImg.Hint := BaseHintText;

  goverlayform.FCardPanels.Add(TestCard);
  SavedCardRef := TestCard;

  CfgDir := goverlayform.GetGameConfigDir('FastNavTestGame');
  if DirectoryExists(CfgDir) then
    DeleteDirectory(CfgDir, False);

  try
    // 1. Enter game configuration mode for the test game
    goverlayform.GameCardClick(TestCard);
    AssertEquals('Active game is FastNavTestGame', 'FastNavTestGame', goverlayform.FActiveGameName);

    // 2. Configure a tool by creating MangoHud.conf
    ForceDirectories(CfgDir);
    FileClose(FileCreate(CfgDir + 'MangoHud.conf'));

    // 3. Return to Games tab via gamesLabelClick
    goverlayform.gamesLabelClick(nil);

    // Verify mode is reset to global
    AssertEquals('Active game cleared after return', '', goverlayform.FActiveGameName);

    // Verify card panel reference is preserved in memory (instantaneous return, no rebuild)
    AssertTrue('TestCard pointer remains intact in FCardPanels',
      (goverlayform.FCardPanels.IndexOf(SavedCardRef) >= 0) and (SavedCardRef = TestCard));

    // Verify badge bitmask and tooltip
    AssertEquals('Card Tag updated with MangoHud bitmask (1)', 1, TestCard.Tag);
    AssertTrue('Card Hint contains MangoHud enabled line',
      Pos('• MangoHud: Enabled', TestCard.Hint) > 0);

    // Verify badge image (Tag = 2) was added
    HasBadge2 := False;
    for i := 0 to TestCard.ControlCount - 1 do
      if (TestCard.Controls[i] is TImage) and (TestCard.Controls[i].Tag = 2) then
      begin
        HasBadge2 := True;
        AssertTrue('Badge image hint matches panel hint',
          TImage(TestCard.Controls[i]).Hint = TestCard.Hint);
        Break;
      end;
    AssertTrue('Badge image with Tag 2 exists on card', HasBadge2);

    // 4. Update configuration: add OptiScaler
    FileClose(FileCreate(CfgDir + 'OptiScaler.ini'));
    goverlayform.GameCardClick(TestCard);
    goverlayform.gamesLabelClick(nil);

    AssertEquals('Card Tag updated with MangoHud + OptiScaler (1 + 4 = 5)', 5, TestCard.Tag);
    AssertTrue('Card Hint contains OptiScaler enabled line',
      Pos('• OptiScaler: Enabled', TestCard.Hint) > 0);

    // 5. Remove all tools: delete config files
    DeleteFile(CfgDir + 'MangoHud.conf');
    DeleteFile(CfgDir + 'OptiScaler.ini');
    goverlayform.GameCardClick(TestCard);
    goverlayform.gamesLabelClick(nil);

    // Verify badge bitmask is 0 and badge image is removed
    AssertEquals('Card Tag reset to 0', 0, TestCard.Tag);
    HasBadge2 := False;
    for i := 0 to TestCard.ControlCount - 1 do
      if (TestCard.Controls[i] is TImage) and (TestCard.Controls[i].Tag = 2) then
      begin
        HasBadge2 := True;
        Break;
      end;
    AssertFalse('Badge image with Tag 2 removed when no tools enabled', HasBadge2);
    AssertFalse('Badge header removed from hint',
      Pos('Enabled Goverlay Tools:', TestCard.Hint) > 0);
    AssertEquals('Card Hint restored to original base hint', BaseHintText, TestCard.Hint);

  finally
    goverlayform.FCardPanels.Remove(TestCard);
    TestCard.Free;
    if DirectoryExists(CfgDir) then
      DeleteDirectory(CfgDir, False);
    goverlayform.gamesLabelClick(nil);
  end;
end;

procedure TGoverlayGuiTests.TestDownloadProgressNoFloatingBanner;
begin
  goverlayform.FFloatingProgress.HideProgress;
  AssertFalse('FFloatingProgress initially hidden', goverlayform.FFloatingProgress.Visible);

  // 1. OptiScaler / DLSS-Enabler update button does not show floating progress banner
  goverlayform.updateBitBtnClick(nil);
  AssertFalse('FFloatingProgress not visible after updateBitBtnClick', goverlayform.FFloatingProgress.Visible);

  // 2. Navigate to vkBasalt tab to initialize its controls
  goverlayform.vkbasaltLabelClick(nil);

  // Reshade git progress updates in-card bar without showing floating banner
  goverlayform.ReshadeGitProgress('Downloading shaders', 50);
  AssertFalse('FFloatingProgress not visible during ReshadeGitProgress', goverlayform.FFloatingProgress.Visible);
  if Assigned(goverlayform.FReshadeProgressBar) then
    AssertEquals('FReshadeProgressBar updated in-card', 50, goverlayform.FReshadeProgressBar.Position);
end;

procedure TGoverlayGuiTests.TestDownloadProgressSinglePercentage;
var
  ExtractThread: TDlssNrExtractThread;
  CompileThread: THelixSRCompileThread;
  OrigBarVisible, OrigLabelVisible: Boolean;
  OrigBarPosition: Integer;
  OrigCaption: string;
begin
  OrigBarVisible := goverlayform.updateProgressBar.Visible;
  OrigLabelVisible := goverlayform.updatestatusLabel.Visible;
  OrigBarPosition := goverlayform.updateProgressBar.Position;
  OrigCaption := goverlayform.updatestatusLabel.Caption;
  try
    goverlayform.updateProgressBar.Visible := True;
    goverlayform.updatestatusLabel.Visible := True;

    ExtractThread := TDlssNrExtractThread.Create(goverlayform, '');
    try
      ExtractThread.OnExtractProgress(95, 'Downloading DLSS-NR runtime');
      CheckSynchronize;
      AssertEquals('DLSS-NR progress bar position', 95,
        goverlayform.updateProgressBar.Position);
      AssertEquals('DLSS-NR status label has no duplicate percentage',
        'Downloading DLSS-NR runtime', goverlayform.updatestatusLabel.Caption);
    finally
      ExtractThread.Free;
    end;

    CompileThread := THelixSRCompileThread.Create(goverlayform);
    try
      CompileThread.OnCompileProgress(85, 'Compiling Direct3D 12 shaders...');
      CheckSynchronize;
      AssertEquals('HelixSR progress bar position', 85,
        goverlayform.updateProgressBar.Position);
      AssertEquals('HelixSR status label has no duplicate percentage',
        'Compiling Direct3D 12 shaders...', goverlayform.updatestatusLabel.Caption);
    finally
      CompileThread.Free;
    end;
  finally
    goverlayform.updateProgressBar.Position := OrigBarPosition;
    goverlayform.updateProgressBar.Visible := OrigBarVisible;
    goverlayform.updatestatusLabel.Caption := OrigCaption;
    goverlayform.updatestatusLabel.Visible := OrigLabelVisible;
  end;
end;

procedure TGoverlayGuiTests.TestLsfgSteamBetaNoticeDialog;
var
  Helper: TLosslessScalingTabHelper;
  NoticeDlg: TLSFGVkSteamBetaNoticeDialog;
  OriginalVal: Boolean;
begin
  goverlayform.goverlayPageControl.ActivePage := goverlayform.losslessScalingTabSheet;
  goverlayform.losslessScalingTabSheetShow(nil);
  Helper := TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper);
  AssertNotNull('Lossless helper assigned', Helper);

  // 1. Instantiation and component verification
  NoticeDlg := TLSFGVkSteamBetaNoticeDialog.Create(nil, Helper);
  try
    AssertNotNull('Notice dialog created', NoticeDlg);
    AssertNotNull('DoNotShowAgainCheck assigned', NoticeDlg.DoNotShowAgainCheck);
    AssertNotNull('OpenFolderBtn assigned', NoticeDlg.OpenFolderBtn);
    AssertNotNull('MigrationBtn assigned', NoticeDlg.MigrationBtn);
    AssertNotNull('CloseBtn assigned', NoticeDlg.CloseBtn);
    AssertNotNull('SteamImage assigned', NoticeDlg.SteamImage);
  finally
    NoticeDlg.Free;
  end;

  // 2. HideSteamBetaNotice round-trip persistence and suppression check
  OriginalVal := Helper.HideSteamBetaNotice;
  try
    Helper.HideSteamBetaNotice := True;
    AssertTrue('HideSteamBetaNotice is True after setting True', Helper.HideSteamBetaNotice);
    AssertFalse('ShouldShowSteamBetaNotice returns False when notice is suppressed', Helper.ShouldShowSteamBetaNotice);

    Helper.HideSteamBetaNotice := False;
    AssertFalse('HideSteamBetaNotice is False after setting False', Helper.HideSteamBetaNotice);
  finally
    Helper.HideSteamBetaNotice := OriginalVal;
  end;
end;

procedure TGoverlayGuiTests.TestMethodLogoDimming;
var
  Helper: TLosslessScalingTabHelper;
begin
  goverlayform.FNavToolEnabled[2] := True;
  goverlayform.ApplyToolEnabledState(2, True);

  // --- 1. OptiScaler Tab Method Logos ---
  NavigateOptiScalerTab;
  AssertNotNull('FOptiScalerPngLogo initialized', goverlayform.FOptiScalerPngLogo);
  AssertNotNull('FOptiScalerPngLogoDimmed initialized', goverlayform.FOptiScalerPngLogoDimmed);
  AssertNotNull('FDlssEnablerPngLogo initialized', goverlayform.FDlssEnablerPngLogo);
  AssertNotNull('FDlssEnablerPngLogoDimmed initialized', goverlayform.FDlssEnablerPngLogoDimmed);
  AssertNotNull('FNoneUpscalerPngLogo initialized', goverlayform.FNoneUpscalerPngLogo);
  AssertNotNull('FNoneUpscalerPngLogoDimmed initialized', goverlayform.FNoneUpscalerPngLogoDimmed);

  // When OptiScaler is selected:
  goverlayform.optiscalerLogoImageClick(goverlayform.optiscalerLogoImage);
  AssertTrue('OptiScaler radio checked', goverlayform.optiscalerRadioButton.Checked);
  AssertFalse('DLSS Enabler radio unchecked', goverlayform.dlssenablerRadioButton.Checked);
  AssertFalse('None upscaler radio unchecked', goverlayform.noneUpscalerRadioButton.Checked);
  // All images must remain clickable (Enabled := True)
  AssertTrue('optiscalerLogoImage is enabled', goverlayform.optiscalerLogoImage.Enabled);
  AssertTrue('dlssEnablerLogoImage is enabled', goverlayform.dlssEnablerLogoImage.Enabled);
  AssertTrue('noneUpscalerLogoImage is enabled', goverlayform.noneUpscalerLogoImage.Enabled);

  // When DLSS Enabler is clicked:
  goverlayform.dlssEnablerLogoImageClick(goverlayform.dlssEnablerLogoImage);
  AssertFalse('OptiScaler radio unchecked', goverlayform.optiscalerRadioButton.Checked);
  AssertTrue('DLSS Enabler radio checked', goverlayform.dlssenablerRadioButton.Checked);
  AssertFalse('None upscaler radio unchecked', goverlayform.noneUpscalerRadioButton.Checked);
  AssertTrue('optiscalerLogoImage is enabled', goverlayform.optiscalerLogoImage.Enabled);
  AssertTrue('dlssEnablerLogoImage is enabled', goverlayform.dlssEnablerLogoImage.Enabled);
  AssertTrue('noneUpscalerLogoImage is enabled', goverlayform.noneUpscalerLogoImage.Enabled);

  // When None is clicked:
  goverlayform.noneUpscalerLogoImageClick(goverlayform.noneUpscalerLogoImage);
  AssertFalse('OptiScaler radio unchecked', goverlayform.optiscalerRadioButton.Checked);
  AssertFalse('DLSS Enabler radio unchecked', goverlayform.dlssenablerRadioButton.Checked);
  AssertTrue('None upscaler radio checked', goverlayform.noneUpscalerRadioButton.Checked);
  AssertTrue('optiscalerLogoImage is enabled', goverlayform.optiscalerLogoImage.Enabled);
  AssertTrue('dlssEnablerLogoImage is enabled', goverlayform.dlssEnablerLogoImage.Enabled);
  AssertTrue('noneUpscalerLogoImage is enabled', goverlayform.noneUpscalerLogoImage.Enabled);

  // --- 2. Lossless Scaling Tab Method Logos ---
  goverlayform.goverlayPageControl.ActivePage := goverlayform.losslessScalingTabSheet;
  Helper := TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper);
  AssertNotNull('Lossless helper assigned', Helper);
  AssertNotNull('FNonePngLogo initialized', Helper.NonePngLogo);
  AssertNotNull('FNonePngDimmed initialized', Helper.NonePngDimmed);
  AssertNotNull('FLsfgPngLogo initialized', Helper.LsfgPngLogo);
  AssertNotNull('FLsfgPngDimmed initialized', Helper.LsfgPngDimmed);
  AssertNotNull('FMakoPngLogo initialized', Helper.MakoPngLogo);
  AssertNotNull('FMakoPngDimmed initialized', Helper.MakoPngDimmed);
  AssertNotNull('FAfmfPngLogo initialized', Helper.AfmfPngLogo);
  AssertNotNull('FAfmfPngDimmed initialized', Helper.AfmfPngDimmed);

  // Clicking None image
  Helper.NoneImage.OnClick(Helper.NoneImage);
  AssertEquals('InterpolationMethod is imNone', Ord(imNone), Ord(Helper.InterpolationMethod));
  AssertTrue('NoneRadio is checked', Helper.NoneRadio.Checked);
  AssertFalse('LsfgRadio is unchecked', Helper.LsfgRadio.Checked);
  AssertFalse('MakoRadio is unchecked', Helper.MakoRadio.Checked);
  AssertFalse('AfmfRadio is unchecked', Helper.AfmfRadio.Checked);
  AssertTrue('NoneImage is enabled', Helper.NoneImage.Enabled);
  AssertTrue('LsfgImage is enabled', Helper.LsfgImage.Enabled);
  AssertTrue('MakoImage is enabled', Helper.MakoImage.Enabled);
  AssertTrue('AfmfImage is enabled', Helper.AfmfImage.Enabled);

  // Clicking Lsfg image
  Helper.LsfgImage.OnClick(Helper.LsfgImage);
  AssertEquals('InterpolationMethod is imLsfg', Ord(imLsfg), Ord(Helper.InterpolationMethod));
  AssertFalse('NoneRadio is unchecked', Helper.NoneRadio.Checked);
  AssertTrue('LsfgRadio is checked', Helper.LsfgRadio.Checked);
  AssertFalse('MakoRadio is unchecked', Helper.MakoRadio.Checked);
  AssertFalse('AfmfRadio is unchecked', Helper.AfmfRadio.Checked);
  AssertTrue('NoneImage is enabled', Helper.NoneImage.Enabled);
  AssertTrue('LsfgImage is enabled', Helper.LsfgImage.Enabled);
  AssertTrue('MakoImage is enabled', Helper.MakoImage.Enabled);
  AssertTrue('AfmfImage is enabled', Helper.AfmfImage.Enabled);

  // Clicking Mako image
  Helper.MakoImage.OnClick(Helper.MakoImage);
  AssertEquals('InterpolationMethod is imMako', Ord(imMako), Ord(Helper.InterpolationMethod));
  AssertFalse('NoneRadio is unchecked', Helper.NoneRadio.Checked);
  AssertFalse('LsfgRadio is unchecked', Helper.LsfgRadio.Checked);
  AssertTrue('MakoRadio is checked', Helper.MakoRadio.Checked);
  AssertFalse('AfmfRadio is unchecked', Helper.AfmfRadio.Checked);
  AssertTrue('NoneImage is enabled', Helper.NoneImage.Enabled);
  AssertTrue('LsfgImage is enabled', Helper.LsfgImage.Enabled);
  AssertTrue('MakoImage is enabled', Helper.MakoImage.Enabled);
  AssertTrue('AfmfImage is enabled', Helper.AfmfImage.Enabled);

  // Clicking AFMF image
  Helper.AfmfImage.OnClick(Helper.AfmfImage);
  AssertEquals('InterpolationMethod is imAfmf', Ord(imAfmf), Ord(Helper.InterpolationMethod));
  AssertFalse('NoneRadio is unchecked', Helper.NoneRadio.Checked);
  AssertFalse('LsfgRadio is unchecked', Helper.LsfgRadio.Checked);
  AssertFalse('MakoRadio is unchecked', Helper.MakoRadio.Checked);
  AssertTrue('AfmfRadio is checked', Helper.AfmfRadio.Checked);
  AssertTrue('NoneImage is enabled', Helper.NoneImage.Enabled);
  AssertTrue('LsfgImage is enabled', Helper.LsfgImage.Enabled);
  AssertTrue('MakoImage is enabled', Helper.MakoImage.Enabled);
  AssertTrue('AfmfImage is enabled', Helper.AfmfImage.Enabled);
  AssertFalse('GpuComboBox is hidden for imAfmf', Helper.GpuComboBox.Visible);
end;

procedure TGoverlayGuiTests.TestCloneGlobalConfigsToGameCard;
var
  GlobalConfDir, GameConfDir, GlobalMango, GlobalBgmod, BGTemplate: string;
  CardPanel: TPanel;
  Ini: TIniFile;
  Lines: TStringList;
  IdxPrefix, IdxClone: Integer;
begin
  GlobalConfDir := IncludeTrailingPathDelimiter(goverlayform.GetGameConfigDir(''));
  ForceDirectories(GlobalConfDir);

  // 1. Seed global MangoHud.conf and bgmod.conf
  GlobalMango := GlobalConfDir + 'MangoHud.conf';
  Lines := TStringList.Create;
  try
    Lines.Text := 'fps_limit=120' + LineEnding + 'hud_title=GlobalTitleTest';
    Lines.SaveToFile(GlobalMango);

    GlobalBgmod := GlobalConfDir + 'bgmod.conf';
    Lines.Clear;
    Lines.Add('[Config]');
    Lines.Add('GOVERLAY_MANGOHUD=1');
    Lines.Add('GOVERLAY_VKBASALT=0');
    Lines.Add('GOVERLAY_OPTISCALER=0');
    Lines.Add('GOVERLAY_TWEAKS=1');
    Lines.Add('[Env]');
    Lines.Add('MANGOHUD_CONFIGFILE=' + GlobalMango);
    Lines.SaveToFile(GlobalBgmod);

    // Seed bgmod template directory so wrappers can be copied
    BGTemplate := IncludeTrailingPathDelimiter(GetBGModPath);
    ForceDirectories(BGTemplate);
    Lines.Text := '#!' + FindTestHelperExecutable('sh') + LineEnding + 'exit 0';
    Lines.SaveToFile(BGTemplate + 'bgmod');
    Lines.SaveToFile(BGTemplate + 'bgmod-uninstaller');
  finally
    Lines.Free;
  end;

  // 2. Verify FCloneGlobalMenuItem exists in FGameCardMenu and order is below FOpenPrefixMenuItem
  AssertNotNull('FGameCardMenu is initialized', goverlayform.FGameCardMenu);
  AssertNotNull('FCloneGlobalMenuItem is initialized', goverlayform.FCloneGlobalMenuItem);
  AssertNotNull('FOpenPrefixMenuItem is initialized', goverlayform.FOpenPrefixMenuItem);

  IdxPrefix := goverlayform.FGameCardMenu.Items.IndexOf(goverlayform.FOpenPrefixMenuItem);
  IdxClone  := goverlayform.FGameCardMenu.Items.IndexOf(goverlayform.FCloneGlobalMenuItem);
  AssertTrue('FOpenPrefixMenuItem exists in menu', IdxPrefix >= 0);
  AssertTrue('FCloneGlobalMenuItem exists in menu', IdxClone >= 0);
  AssertEquals('FCloneGlobalMenuItem is immediately below FOpenPrefixMenuItem', IdxPrefix + 1, IdxClone);

  // 3. Test Clone to unconfigured game
  GameConfDir := IncludeTrailingPathDelimiter(goverlayform.GetGameConfigDir('CloneCardTestGame'));
  if DirectoryExists(GameConfDir) then
    DeleteDirectory(GameConfDir, False);

  CardPanel := TPanel.Create(nil);
  try
    CardPanel.Hint := '(99999) CloneCardTestGame' + LineEnding + '/fake/game/path';
    goverlayform.FRightClickedCard := CardPanel;

    goverlayform.GameCardCloneGlobalClick(nil);

    // Verify cloned files exist in target game dir
    AssertTrue('MangoHud.conf cloned to game dir', FileExists(GameConfDir + 'MangoHud.conf'));
    AssertTrue('bgmod.conf cloned to game dir', FileExists(GameConfDir + 'bgmod.conf'));
    AssertTrue('bgmod wrapper exists', FileExists(GameConfDir + 'bgmod'));
    AssertTrue('bgmod-uninstaller exists', FileExists(GameConfDir + 'bgmod-uninstaller'));

    // Verify MANGOHUD_CONFIGFILE was rewritten to target game dir
    Ini := TIniFile.Create(GameConfDir + 'bgmod.conf');
    try
      AssertEquals('MANGOHUD_CONFIGFILE rewritten to game dir',
                   GameConfDir + 'MangoHud.conf',
                   Ini.ReadString('Env', 'MANGOHUD_CONFIGFILE', ''));
      AssertEquals('GOVERLAY_MANGOHUD preserved as 1',
                   '1',
                   Ini.ReadString('Config', 'GOVERLAY_MANGOHUD', '0'));
    finally
      Ini.Free;
    end;
  finally
    CardPanel.Free;
    goverlayform.FRightClickedCard := nil;
  end;
end;

procedure TGoverlayGuiTests.TestCloneGlobalConfigsDockMenu;
var
  GlobalConfDir, GameConfDir, GlobalMango: string;
  Lines: TStringList;
begin
  // 1. Verify cloneGlobalDockMenuItem exists in popsaveMenu
  AssertNotNull('cloneGlobalDockMenuItem is created', goverlayform.cloneGlobalDockMenuItem);
  AssertTrue('cloneGlobalDockMenuItem is in popsaveMenu',
             goverlayform.popsaveMenu.Items.IndexOf(goverlayform.cloneGlobalDockMenuItem) >= 0);

  // 2. In global mode (FActiveGameName = ''), verify cloneGlobalDockMenuItem is hidden
  goverlayform.FActiveGameName := '';
  goverlayform.UpdateDockMenuItemsVisibility;
  AssertFalse('cloneGlobalDockMenuItem hidden in global mode',
              goverlayform.cloneGlobalDockMenuItem.Visible);

  // 3. In game mode (FActiveGameName <> ''), verify cloneGlobalDockMenuItem is visible
  goverlayform.FActiveGameName := 'DockCloneGameTest';
  goverlayform.UpdateDockMenuItemsVisibility;
  AssertTrue('cloneGlobalDockMenuItem visible in game mode',
             goverlayform.cloneGlobalDockMenuItem.Visible);

  // 4. Test CloneGlobalConfigToGame directly and UI reloading
  GlobalConfDir := IncludeTrailingPathDelimiter(goverlayform.GetGameConfigDir(''));
  ForceDirectories(GlobalConfDir);
  GlobalMango := GlobalConfDir + 'MangoHud.conf';
  Lines := TStringList.Create;
  try
    Lines.Text := 'custom_text_center=ClonedDockHUD' + LineEnding + 'fps';
    Lines.SaveToFile(GlobalMango);
  finally
    Lines.Free;
  end;

  GameConfDir := IncludeTrailingPathDelimiter(goverlayform.GetGameConfigDir('DockCloneGameTest'));
  if DirectoryExists(GameConfDir) then
    DeleteDirectory(GameConfDir, False);

  AssertTrue('CloneGlobalConfigToGame succeeds',
             goverlayform.CloneGlobalConfigToGame('DockCloneGameTest'));
  AssertTrue('Cloned MangoHud.conf exists in game dir',
             FileExists(GameConfDir + 'MangoHud.conf'));

  // Switch to MangoHud tab and load config
  MANGOHUDCFGFILE := GameConfDir + 'MangoHud.conf';
  goverlayform.LoadMangoHudConfig;
  AssertEquals('hudtitleEdit has cloned title', 'ClonedDockHUD', goverlayform.hudtitleEdit.Text);
  AssertTrue('fpsCheckBox is checked', goverlayform.fpsCheckBox.Checked);

  // Reset state
  goverlayform.FActiveGameName := '';
end;

procedure TGoverlayGuiTests.TestGameCardsAlphabeticalSorting;
var
  SteamAppsDir, NonSteamDir, NonSteamFile, ConfDir: string;
  SteamCacheDir, NonSteamCacheDir: string;
  Lines: TStringList;
  GamesHelper: TGamesTabHelper;

  procedure CreateDummyCover(const APath: string);
  var
    Bmp: TBitmap;
  begin
    ForceDirectories(ExtractFilePath(APath));
    Bmp := TBitmap.Create;
    try
      Bmp.SetSize(16, 16);
      Bmp.Canvas.Brush.Color := clBlack;
      Bmp.Canvas.FillRect(Rect(0, 0, 16, 16));
      Bmp.SaveToFile(APath);
    finally
      Bmp.Free;
    end;
  end;

  function GetCardTitle(APanel: TPanel): string;
  var
    L1: string;
    p: Integer;
  begin
    L1 := APanel.Hint;
    p := Pos(#10, L1);
    if p > 0 then L1 := Copy(L1, 1, p - 1);
    p := Pos(#13, L1);
    if p > 0 then L1 := Copy(L1, 1, p - 1);
    L1 := Trim(L1);
    if (Length(L1) > 0) and (L1[1] = '(') then
    begin
      p := Pos(') ', L1);
      if p > 0 then
        Result := Copy(L1, p + 2, Length(L1))
      else
        Result := L1;
    end
    else
      Result := L1;
  end;

  procedure WriteManifest(const AAppID, AName: string);
  var
    M: TStringList;
  begin
    M := TStringList.Create;
    try
      M.Add('"AppState"');
      M.Add('{');
      M.Add('  "appid" "' + AAppID + '"');
      M.Add('  "name" "' + AName + '"');
      M.Add('  "installdir" "' + AName + '"');
      M.Add('}');
      M.SaveToFile(SteamAppsDir + '/appmanifest_' + AAppID + '.acf');
    finally
      M.Free;
    end;
  end;

begin
  // Set up mock Steam library
  SteamAppsDir := IsolatedHome + '/.local/share/Steam/steamapps';
  ForceDirectories(SteamAppsDir);

  // Set up mock non-Steam games directory
  NonSteamDir := IsolatedHome + '/MockNonSteamGames';
  ForceDirectories(NonSteamDir + '/Zelda');
  FileClose(FileCreate(NonSteamDir + '/Zelda/game.exe'));
  ForceDirectories(NonSteamDir + '/Baldur''s Gate 3');
  FileClose(FileCreate(NonSteamDir + '/Baldur''s Gate 3/game.exe'));
  ForceDirectories(NonSteamDir + '/Ark');
  FileClose(FileCreate(NonSteamDir + '/Ark/game.exe'));

  ConfDir := IncludeTrailingPathDelimiter(TConfigManager.GetGoverlayFolder);
  ForceDirectories(ConfDir);
  NonSteamFile := ConfDir + 'nonsteam_folders.txt';
  Lines := TStringList.Create;
  try
    Lines.Add(NonSteamDir);
    Lines.SaveToFile(NonSteamFile);
  finally
    Lines.Free;
  end;

  // Create Steam manifests with mixed casing, digits, and "The" prefix
  WriteManifest('292030', 'The Witcher 3');
  WriteManifest('620', 'Portal 2');
  WriteManifest('282800', '100% Orange Juice');
  WriteManifest('70', 'half-life');
  WriteManifest('1091500', 'Cyberpunk 2077');

  // Seed dummy cover files so no background download threads run
  SteamCacheDir := IsolatedHome + '/.cache/goverlay/covers/';
  NonSteamCacheDir := IsolatedHome + '/.cache/goverlay/nonsteam_covers/';
  CreateDummyCover(SteamCacheDir + '292030.jpg');
  CreateDummyCover(SteamCacheDir + '620.jpg');
  CreateDummyCover(SteamCacheDir + '282800.jpg');
  CreateDummyCover(SteamCacheDir + '70.jpg');
  CreateDummyCover(SteamCacheDir + '1091500.jpg');

  CreateDummyCover(NonSteamCacheDir + SanitizeFileName('Zelda') + '.jpg');
  CreateDummyCover(NonSteamCacheDir + SanitizeFileName('Baldur''s Gate 3') + '.jpg');
  CreateDummyCover(NonSteamCacheDir + SanitizeFileName('Ark') + '.jpg');

  GamesHelper := TGamesTabHelper(goverlayform.FGamesHelper);
  GamesHelper.RefreshGameCards;

  AssertEquals('8 game cards loaded', 8, goverlayform.FCardPanels.Count);

  // Verify unified alphabetical order:
  // 1: 100% Orange Juice (number first)
  // 2: Ark (A)
  // 3: Baldur's Gate 3 (B)
  // 4: Cyberpunk 2077 (C)
  // 5: half-life (case-insensitive H)
  // 6: Portal 2 (P)
  // 7: The Witcher 3 (T, "The" kept on T)
  // 8: Zelda (Z)
  AssertEquals('Card 0 is 100% Orange Juice', '100% Orange Juice', GetCardTitle(TPanel(goverlayform.FCardPanels[0])));
  AssertEquals('Card 1 is Ark', 'Ark', GetCardTitle(TPanel(goverlayform.FCardPanels[1])));
  AssertEquals('Card 2 is Baldur''s Gate 3', 'Baldur''s Gate 3', GetCardTitle(TPanel(goverlayform.FCardPanels[2])));
  AssertEquals('Card 3 is Cyberpunk 2077', 'Cyberpunk 2077', GetCardTitle(TPanel(goverlayform.FCardPanels[3])));
  AssertEquals('Card 4 is half-life', 'half-life', GetCardTitle(TPanel(goverlayform.FCardPanels[4])));
  AssertEquals('Card 5 is Portal 2', 'Portal 2', GetCardTitle(TPanel(goverlayform.FCardPanels[5])));
  AssertEquals('Card 6 is The Witcher 3', 'The Witcher 3', GetCardTitle(TPanel(goverlayform.FCardPanels[6])));
  AssertEquals('Card 7 is Zelda', 'Zelda', GetCardTitle(TPanel(goverlayform.FCardPanels[7])));

  // Cleanup files created by test
  DeleteFile(NonSteamFile);
  DeleteDirectory(NonSteamDir, False);
  DeleteDirectory(SteamAppsDir, False);
  DeleteDirectory(SteamCacheDir, False);
  DeleteDirectory(NonSteamCacheDir, False);
  GamesHelper.RefreshGameCards;
end;

procedure TGoverlayGuiTests.TestRichChangelogViewerRender;
var
  Dlg: TChangelogForm;
  SampleNotes: string;
  Block0, Block1, Block2, Block3: TChangelogBlock;
begin
  SampleNotes :=
    '### Post-Processing & ReShade Integration' + sLineBreak +
    '- Native ReShade Support.' + sLineBreak +
    '<img width="664" height="542" alt="image" src="https://example.com/asset.png" />' + sLineBreak +
    'Some general notes about the release.';

  Dlg := TChangelogForm.CreateNew(nil);
  try
    Dlg.SetChangelogText('1.9.4', SampleNotes);
    AssertEquals('Changelog dialog width should be 680', 680, Dlg.Width);
    AssertEquals('Changelog dialog height should be 520', 520, Dlg.Height);
    AssertEquals('Changelog dialog uses fsNormal to avoid Wayland stay-on-top focus grab',
      Ord(fsNormal), Ord(Dlg.FormStyle));
    AssertEquals('Changelog dialog uses pmNone to avoid Wayland popup pointer capture',
      Ord(pmNone), Ord(Dlg.PopupMode));
    AssertTrue('Changelog dialog enables KeyPreview for Escape dismissal', Dlg.KeyPreview);
    AssertFalse('Changelog form itself should not bind HeaderMouseDown', Assigned(Dlg.OnMouseDown));
    AssertNotNull('HeaderPanel should be created', Dlg.HeaderPanel);
    AssertFalse('HeaderPanel should not bind OnMouseDown drag', Assigned(Dlg.HeaderPanel.OnMouseDown));
    AssertTrue('HeaderPanel OnPaint handler should be assigned', Assigned(Dlg.HeaderPanel.OnPaint));
    AssertNotNull('CloseButtonPanel should be created as TWinControl', Dlg.CloseButtonPanel);
    AssertTrue('CloseButtonPanel OnClick handler should be assigned', Assigned(Dlg.CloseButtonPanel.OnClick));
    AssertTrue('Close icon OnClick handler should be assigned', Assigned(Dlg.CloseIconLabel.OnClick));
    AssertFalse('Close icon should not bind OnMouseDown', Assigned(Dlg.CloseIconLabel.OnMouseDown));
    AssertFalse('CloseButtonPanel should not bind OnMouseDown', Assigned(Dlg.CloseButtonPanel.OnMouseDown));
    AssertNotNull('ScrollBox should be created', Dlg.ScrollBox);
    AssertTrue('ScrollBox VertScrollBar Tracking should be enabled for live drag scrolling',
      Dlg.ScrollBox.VertScrollBar.Tracking);
    AssertTrue('Blocks should be populated', Dlg.Blocks.Count >= 4);

    Block0 := TChangelogBlock(Dlg.Blocks[0]);
    AssertEquals('First block should be header', Ord(cbtHeader), Ord(Block0.BlockType));
    AssertEquals('Header text matches', 'Post-Processing & ReShade Integration', Block0.TextContent);

    Block1 := TChangelogBlock(Dlg.Blocks[1]);
    AssertEquals('Second block should be bullet', Ord(cbtBullet), Ord(Block1.BlockType));
    AssertEquals('Bullet text matches', 'Native ReShade Support.', Block1.TextContent);

    Block2 := TChangelogBlock(Dlg.Blocks[2]);
    AssertEquals('Third block should be image', Ord(cbtImage), Ord(Block2.BlockType));
    AssertEquals('Image URL matches', 'https://example.com/asset.png', Block2.ImageUrl);

    Block3 := TChangelogBlock(Dlg.Blocks[3]);
    AssertEquals('Fourth block should be paragraph', Ord(cbtParagraph), Ord(Block3.BlockType));
    AssertEquals('Paragraph text matches', 'Some general notes about the release.', Block3.TextContent);

    // Verify long headers, bullets, and paragraphs wrap within the scrollbox width
    AssertFalse('ScrollBox horizontal scrollbar should be hidden', Dlg.ScrollBox.HorzScrollBar.Visible);
    Dlg.SetChangelogText('2.0',
      '### Very Long Section Header That Should Wrap Across Multiple Lines Inside The Changelog Dialog Viewport' + sLineBreak +
      '- Very long bullet item describing a new feature, DPI scaling fix, and font rendering improvement that definitely exceeds 680 pixels in width and must wrap cleanly without clipping.' + sLineBreak +
      'This is a long standalone paragraph with ampersands & special characters that must also wrap cleanly onto multiple lines inside the changelog scrollbox without overflowing horizontally.');

    Block0 := TChangelogBlock(Dlg.Blocks[0]);
    Block1 := TChangelogBlock(Dlg.Blocks[1]);
    Block2 := TChangelogBlock(Dlg.Blocks[2]);

    AssertFalse('Header ShowAccelChar should be disabled', Block0.TitleLbl.ShowAccelChar);
    AssertTrue('Header label width should fit within panel width', Block0.TitleLbl.Width <= Block0.Panel.Width);
    AssertTrue('Long header should wrap to multiple lines', Block0.TitleLbl.Height > 25);
    AssertTrue('Header panel height should contain wrapped label', Block0.Panel.Height >= Block0.TitleLbl.Height);

    AssertFalse('Bullet ShowAccelChar should be disabled', Block1.TextLbl.ShowAccelChar);
    AssertTrue('Bullet label width should fit within panel width', Block1.TextLbl.Width <= Block1.Panel.Width - 20);
    AssertTrue('Long bullet should wrap to multiple lines', Block1.TextLbl.Height > 25);
    AssertTrue('Bullet panel height should contain wrapped label', Block1.Panel.Height >= Block1.TextLbl.Height);

    AssertFalse('Paragraph ShowAccelChar should be disabled', Block2.TextLbl.ShowAccelChar);
    AssertTrue('Paragraph label width should fit within panel width', Block2.TextLbl.Width <= Block2.Panel.Width);
    AssertTrue('Long paragraph should wrap to multiple lines', Block2.TextLbl.Height > 25);
    AssertTrue('Paragraph panel height should contain wrapped label', Block2.Panel.Height >= Block2.TextLbl.Height);
  finally
    Dlg.Free;
  end;
end;

procedure TGoverlayGuiTests.TestStartupHasMissingLibrariesChecksVkBasaltShaders;
var
  Missing: TStringList;
  VkShadersDir: string;
  DummyHandle: THandle;

  procedure Touch(const APath: string);
  var
    H: THandle;
  begin
    ForceDirectories(ExtractFileDir(APath));
    H := FileCreate(APath);
    if H <> THandle(-1) then FileClose(H);
  end;

begin
  VkShadersDir := IncludeTrailingPathDelimiter(TConfigManager.GetSharedReShadeShadersDir);

  // 1. When shaders folder is absent, HasMissingMandatoryLibraries reports it
  if DirectoryExists(VkShadersDir) then
    DeleteDirectory(VkShadersDir, False);

  Missing := nil;
  try
    AssertTrue('HasMissingMandatoryLibraries returns true when shaders missing',
      HasMissingMandatoryLibraries(Missing));
    AssertNotNull('Missing list is created', Missing);
    AssertTrue('Missing list contains Shared ReShade Shaders',
      Missing.IndexOf('Shared ReShade Shaders') >= 0);
  finally
    Missing.Free;
  end;

  // 2. When shared headers and all pack check files are present, HasMissingMandatoryLibraries does not report it
  ForceDirectories(VkShadersDir + 'Shaders');
  Touch(VkShadersDir + 'Shaders/ReShade.fxh');
  Touch(VkShadersDir + 'Shaders/ReShadeUI.fxh');
  Touch(VkShadersDir + 'Shaders/DisplayDepth.fx');
  Touch(VkShadersDir + 'Shaders/SweetFX/ASCII.fx');
  Touch(VkShadersDir + 'Shaders/qUINT_bloom.fx');
  Touch(VkShadersDir + 'Shaders/Depth_Cues.fx');
  Touch(VkShadersDir + 'Shaders/PD80_01B_RT_Correct_Color.fx');
  Missing := nil;
  try
    HasMissingMandatoryLibraries(Missing);
    if Assigned(Missing) then
      AssertTrue('Missing list does NOT contain Shared ReShade Shaders when directory exists',
        Missing.IndexOf('Shared ReShade Shaders') = -1);
  finally
    Missing.Free;
  end;

  // 3. CheckAndInstallVkBasaltShaders returns True immediately if folder already exists
  AssertTrue('CheckAndInstallVkBasaltShaders returns True when directory exists',
    CheckAndInstallVkBasaltShaders(False));

  // 4. Test that reshadeTabSheetShow populates aveffectsListBox if files exist
  DummyHandle := FileCreate(VkShadersDir + '/TestStartupEffect.fx');
  if DummyHandle <> THandle(-1) then
    FileClose(DummyHandle);

  goverlayform.aveffectsListBox.Items.Clear;
  goverlayform.reshadeTabSheetShow(nil);
  AssertTrue('aveffectsListBox populated after reshadeTabSheetShow',
    goverlayform.aveffectsListBox.Items.IndexOf('TestStartupEffect.fx') >= 0);

  // Cleanup dummy shader
  DeleteFile(VkShadersDir + '/TestStartupEffect.fx');
end;

procedure TGoverlayGuiTests.TestIntelCpuPowerFixSuppressedOnConfigLoadAndFlatpak;
begin
  try
    // 1. When FLoadingConfig is True, cpupowerCheckBoxClick exits immediately even on Intel
    goverlayform.FLoadingConfig := True;
    goverlayform.FIntelCpuOverrideForTest := 1;
    AssertTrue('IsIntelCPU is True when overridden', goverlayform.IsIntelCPU);

    goverlayform.cpupowerCheckBox.Checked := True;
    goverlayform.cpupowerCheckBoxClick(nil);
    AssertTrue('cpupowerCheckBox remains checked during loading', goverlayform.cpupowerCheckBox.Checked);
  finally
    goverlayform.FLoadingConfig := False;
    goverlayform.FIntelCpuOverrideForTest := -1;
  end;
end;

procedure TGoverlayGuiTests.TestGameModeWarningSuppressedOnConfigLoad;
begin
  try
    // When FLoadingConfig is True, checking gamemode does not show warning dialog or uncheck
    goverlayform.FLoadingConfig := True;
    goverlayform.gamemodeCheckBox.Checked := True;
    goverlayform.gamemodeCheckBoxClick(nil);
    AssertTrue('gamemodeCheckBox remains checked when FLoadingConfig is True', goverlayform.gamemodeCheckBox.Checked);
  finally
    goverlayform.FLoadingConfig := False;
    goverlayform.gamemodeCheckBox.Checked := False;
  end;
end;

procedure TGoverlayGuiTests.TestStartupHelixSRVerificationAndCompanionSync;
var
  HelixDir, StableDir: string;
  Missing: TStringList;
  F: TextFile;
begin
  HelixDir := IncludeTrailingPathDelimiter(GetBGModOriginalHelixSRPath);
  StableDir := IncludeTrailingPathDelimiter(GetBGModOriginalPath);

  // 1. When amd_fidelityfx_dx12.dll is missing, HasMissingMandatoryLibraries reports HelixSR
  if DirectoryExists(HelixDir) then
    DeleteDirectory(HelixDir, False);

  Missing := nil;
  try
    AssertTrue('HasMissingMandatoryLibraries returns true when HelixSR missing',
      HasMissingMandatoryLibraries(Missing));
    AssertNotNull('Missing list is created', Missing);
    AssertTrue('Missing list contains HelixSR',
      Missing.IndexOf('HelixSR (OptiScaler & DLSS Model E runtime)') >= 0);
  finally
    Missing.Free;
  end;

  // 2. When amd_fidelityfx_dx12.dll exists (even without optiscaler/OptiScaler.dll, like in HelixSR 1.9.0),
  // HasMissingMandatoryLibraries does NOT report HelixSR as missing
  ForceDirectories(HelixDir);
  AssignFile(F, HelixDir + 'amd_fidelityfx_dx12.dll');
  Rewrite(F);
  WriteLn(F, 'dummy_helix_dll_payload');
  CloseFile(F);

  Missing := nil;
  try
    HasMissingMandatoryLibraries(Missing);
    if Assigned(Missing) then
      AssertTrue('Missing list does NOT contain HelixSR when amd_fidelityfx_dx12.dll exists',
        Missing.IndexOf('HelixSR (OptiScaler & DLSS Model E runtime)') = -1);
  finally
    Missing.Free;
  end;

  // 3. HelixSR v2 layout: amd_fidelityfx_dx12.dll can live in HelixSR-fsrfg/
  // and must still satisfy the mandatory library check.
  DeleteFile(HelixDir + 'amd_fidelityfx_dx12.dll');
  ForceDirectories(HelixDir + 'HelixSR-fsrfg');
  AssignFile(F, HelixDir + 'HelixSR-fsrfg' + PathDelim + 'amd_fidelityfx_dx12.dll');
  Rewrite(F);
  WriteLn(F, 'dummy_helix_v2_dll_payload');
  CloseFile(F);

  Missing := nil;
  try
    HasMissingMandatoryLibraries(Missing);
    if Assigned(Missing) then
      AssertTrue('Missing list does NOT contain HelixSR when amd_fidelityfx_dx12.dll exists in HelixSR-fsrfg',
        Missing.IndexOf('HelixSR (OptiScaler & DLSS Model E runtime)') = -1);
  finally
    Missing.Free;
  end;

  // 4. Companion sync: seed OptiScaler.dll in stable cache and test CheckAndInstallHelixSR
  ForceDirectories(StableDir);
  AssignFile(F, StableDir + 'OptiScaler.dll');
  Rewrite(F);
  WriteLn(F, 'stable_optiscaler_dll');
  CloseFile(F);

  // Also seed helixsr-setup.sh
  AssignFile(F, HelixDir + 'helixsr-setup.sh');
  Rewrite(F);
  WriteLn(F, '#!/bin/sh');
  CloseFile(F);

  AssertTrue('CheckAndInstallHelixSR returns True and skips re-download',
    CheckAndInstallHelixSR(False));

  AssertTrue('optiscaler/OptiScaler.dll synchronized from stable cache into optiscaler-helixsr',
    FileExists(HelixDir + 'optiscaler' + PathDelim + 'OptiScaler.dll'));

  AssertTrue('CheckAndInstallHelixSR promotes HelixSR-fsrfg DLL to the HelixSR root',
    FileExists(HelixDir + 'amd_fidelityfx_dx12.dll'));

  // Cleanup
  DeleteDirectory(HelixDir, False);
end;

procedure TGoverlayGuiTests.TestStartupHasMissingLibrariesChecksOptiPatcher;
var
  Missing: TStringList;
  TargetAsi, OrigAsi: string;
  F: TextFile;
begin
  TargetAsi := GetGOverlayDataDir + 'optiscaler' + PathDelim + 'plugins' + PathDelim + 'OptiPatcher.asi';
  OrigAsi := IncludeTrailingPathDelimiter(GetBGModOriginalPath) + 'plugins' + PathDelim + 'OptiPatcher.asi';

  // 1. When the OptiPatcher ASI is absent everywhere, HasMissingMandatoryLibraries reports it
  if FileExists(TargetAsi) then
    DeleteFile(TargetAsi);
  if FileExists(OrigAsi) then
    DeleteFile(OrigAsi);

  Missing := nil;
  try
    AssertTrue('HasMissingMandatoryLibraries returns true when OptiPatcher missing',
      HasMissingMandatoryLibraries(Missing));
    AssertNotNull('Missing list is created', Missing);
    AssertTrue('Missing list contains OptiPatcher',
      Missing.IndexOf('OptiPatcher (OptiScaler ASI plugin)') >= 0);
  finally
    Missing.Free;
  end;

  // 2. When the OptiPatcher ASI is seeded, HasMissingMandatoryLibraries does not report it
  ForceDirectories(ExtractFilePath(TargetAsi));
  AssignFile(F, TargetAsi);
  Rewrite(F);
  WriteLn(F, 'dummy_optipatcher_asi_payload');
  CloseFile(F);

  Missing := nil;
  try
    HasMissingMandatoryLibraries(Missing);
    if Assigned(Missing) then
      AssertTrue('Missing list does NOT contain OptiPatcher when ASI exists',
        Missing.IndexOf('OptiPatcher (OptiScaler ASI plugin)') = -1);
  finally
    Missing.Free;
  end;

  // 3. CheckAndInstallOptiPatcher returns True when a local copy already exists
  AssertTrue('CheckAndInstallOptiPatcher returns True when ASI exists',
    CheckAndInstallOptiPatcher(False));
end;

procedure TGoverlayGuiTests.TestStartupHasMissingLibrariesChecksVkSumi;
var
  Missing: TStringList;
  SoFile, JsonFile, VersionFile: string;
  VarsFile, VarsBackup: string;
  BkSo, BkJson: string;
  SoExisted, JsonExisted, VarsExisted: Boolean;
  DataHome: string;
  FS: TFileStream;
  SL: TStringList;
  Magic: array[0..3] of Byte;
  Zeros: array[0..65535] of Byte;
begin
  SoFile := IncludeTrailingPathDelimiter(GetGOverlayDataPath) + 'layers' + PathDelim + 'vksumi' + PathDelim + 'libVkLayer_vksumi.so';
  VersionFile := IncludeTrailingPathDelimiter(GetGOverlayDataPath) + 'layers' + PathDelim + 'vksumi' + PathDelim + 'version.txt';

  DataHome := GetEnvironmentVariable('XDG_DATA_HOME');
  if DataHome = '' then
    DataHome := IncludeTrailingPathDelimiter(GetUserDir + '.local/share')
  else
    DataHome := IncludeTrailingPathDelimiter(DataHome);
  JsonFile := DataHome + 'vulkan' + PathDelim + 'implicit_layer.d' + PathDelim + 'vksumi.json';

  VarsFile := IncludeTrailingPathDelimiter(GetBGModOriginalPath) + 'goverlay.vars';

  BkSo := IncludeTrailingPathDelimiter(GetTempDir) + 'vksumi_test_so.bak';
  BkJson := IncludeTrailingPathDelimiter(GetTempDir) + 'vksumi_test_json.bak';

  SoExisted := FileExists(SoFile);
  JsonExisted := FileExists(JsonFile);
  VarsExisted := FileExists(VarsFile);
  if SoExisted then CopyFile(SoFile, BkSo);
  if JsonExisted then CopyFile(JsonFile, BkJson);
  if VarsExisted then VarsBackup := ReadFileText(VarsFile) else VarsBackup := '';

  try
    // 1. Missing user-space layer -> HasMissingMandatoryLibraries reports vkSumi
    if FileExists(SoFile) then DeleteFile(SoFile);
    if FileExists(JsonFile) then DeleteFile(JsonFile);
    if FileExists(VersionFile) then DeleteFile(VersionFile);

    Missing := nil;
    try
      AssertTrue('HasMissingMandatoryLibraries returns true when vkSumi missing',
        HasMissingMandatoryLibraries(Missing));
      AssertNotNull('Missing list is created', Missing);
      AssertTrue('Missing list contains vkSumi Vulkan layer',
        Missing.IndexOf('vkSumi Vulkan layer') >= 0);
    finally
      Missing.Free;
    end;

    // 2. Seed a valid user-space layer (ELF .so >= 65536 bytes + manifest)
    ForceDirectories(ExtractFilePath(SoFile));
    FS := TFileStream.Create(SoFile, fmCreate);
    try
      Magic[0] := $7F;
      Magic[1] := Ord('E');
      Magic[2] := Ord('L');
      Magic[3] := Ord('F');
      FillChar(Zeros, SizeOf(Zeros), 0);
      FS.Write(Magic, SizeOf(Magic));
      FS.Write(Zeros, SizeOf(Zeros));
    finally
      FS.Free;
    end;

    ForceDirectories(ExtractFilePath(JsonFile));
    SL := TStringList.Create;
    try
      SL.Add('{}');
      SL.SaveToFile(JsonFile);
    finally
      SL.Free;
    end;

    Missing := nil;
    try
      HasMissingMandatoryLibraries(Missing);
      if Assigned(Missing) then
        AssertTrue('Missing list does NOT contain vkSumi Vulkan layer when installed',
          Missing.IndexOf('vkSumi Vulkan layer') = -1);
    finally
      Missing.Free;
    end;

    // 3. ReadLocalVkSumiVersion returns the version recorded in goverlay.vars
    ForceDirectories(ExtractFilePath(VarsFile));
    SL := TStringList.Create;
    try
      if VarsExisted then
        SL.Text := VarsBackup;
      SL.Values['vksumi'] := 'v0.1.0';
      SL.SaveToFile(VarsFile);
    finally
      SL.Free;
    end;

    AssertEquals('ReadLocalVkSumiVersion reads vksumi= from goverlay.vars',
      'v0.1.0', ReadLocalVkSumiVersion);

    // 4. Verify Home Tab Libraries version displays the local vkSumi version
    AssertEquals('Home Tab GetVkSumiVersion returns local version',
      'v0.1.0', THomeTabHelper(goverlayform.FHomeHelper).GetVkSumiVersion);

    // 5. Verify Color Grading Software Status Card
    goverlayform.ReflowVkSumiTab(800);
    AssertNotNull('FVsStatusCard is created', goverlayform.FVsStatusCard);
    AssertFalse('FVsStatusCard is hidden', goverlayform.FVsStatusCard.Visible);
    AssertEquals('FVsStatusTitleLbl caption is Software Status', 'Software Status', goverlayform.FVsStatusTitleLbl.Caption);
    AssertEquals('FVsStatNameLbl caption is vkSumi', 'vkSumi', goverlayform.FVsStatNameLbl.Caption);
    AssertEquals('FVsStatVerLbl caption matches version', 'v0.1.0', goverlayform.FVsStatVerLbl.Caption);
    AssertEquals('FVsStatDot is green', $0044CC55, goverlayform.FVsStatDot.Brush.Color);
    AssertTrue('FVsStatVerLbl has regular font style', goverlayform.FVsStatVerLbl.Font.Style = []);
    AssertEquals('Options card title is Options', 'Options', goverlayform.FVsToggleTitleLbl.Caption);
    AssertEquals('Split compare toggle is on left corner', 14, goverlayform.FVsCompareToggle.Left);
    AssertTrue('Daltonize combo is in Options card', goverlayform.FVsDaltonizeCombo.Parent = goverlayform.FVsCards[0]);
    AssertTrue('Options card height expanded to fill space', goverlayform.FVsCards[0].Height >= 116);
  finally
    // Restore original user-space layer state
    if SoExisted then
    begin
      ForceDirectories(ExtractFilePath(SoFile));
      CopyFile(BkSo, SoFile);
      DeleteFile(BkSo);
    end
    else if FileExists(SoFile) then
      DeleteFile(SoFile);

    if JsonExisted then
    begin
      ForceDirectories(ExtractFilePath(JsonFile));
      CopyFile(BkJson, JsonFile);
      DeleteFile(BkJson);
    end
    else if FileExists(JsonFile) then
      DeleteFile(JsonFile);

    // Restore goverlay.vars
    if VarsExisted then
    begin
      ForceDirectories(ExtractFilePath(VarsFile));
      SL := TStringList.Create;
      try
        SL.Text := VarsBackup;
        SL.SaveToFile(VarsFile);
      finally
        SL.Free;
      end;
    end
    else if FileExists(VarsFile) then
      DeleteFile(VarsFile);
  end;
end;

procedure TGoverlayGuiTests.TestHelixSRLicenseButtonAndDialog;
var
  Helper: TOptiScalerTabHelper;
  HelixDir, LicensePath, LicenseText: string;
begin
  // 1. License text content
  LicenseText := GetHelixSRLicenseText;
  AssertTrue('License text contains the title', Pos('HelixSR Freeware License', LicenseText) > 0);
  AssertTrue('License text contains the author', Pos('lonewolf0622', LicenseText) > 0);

  SeedOptiScalerFiles;
  NavigateOptiScalerTab;

  Helper := TOptiScalerTabHelper(goverlayform.FOptiScalerHelper);
  AssertTrue('OptiScalerHelper assigned', Assigned(Helper));
  AssertNotNull('HelixSR license button exists', Helper.OsHelixLicenseBtn);
  AssertEquals('HelixSR license button caption', 'View License', Helper.OsHelixLicenseBtn.Caption);

  // 2. HelixSR active -> the License button becomes visible
  goverlayform.helixsrRadioButton.Checked := True;
  goverlayform.RefreshOsStatusDots;
  AssertTrue('License button visible when HelixSR is active', Helper.OsHelixLicenseBtn.Visible);

  // 3. OptiScaler active -> the License button is hidden
  goverlayform.optiscalerRadioButton.Checked := True;
  goverlayform.RefreshOsStatusDots;
  AssertFalse('License button hidden when OptiScaler is active', Helper.OsHelixLicenseBtn.Visible);

  // 4. The license is always redistributed with the runtime files
  HelixDir := IncludeTrailingPathDelimiter(GetBGModOriginalHelixSRPath);
  ForceDirectories(HelixDir);
  LicensePath := HelixDir + 'LICENSE';
  if FileExists(LicensePath) then
    DeleteFile(LicensePath);

  AssertTrue('EnsureHelixSRCompanionLibraries reports success',
    EnsureHelixSRCompanionLibraries(HelixDir));
  AssertTrue('LICENSE is written to the HelixSR target directory',
    FileExists(LicensePath));
  AssertTrue('Written LICENSE contains the license title',
    Pos('HelixSR Freeware License', ReadFileText(LicensePath)) > 0);
end;

procedure TGoverlayGuiTests.TestHelixSRWineValidationAndPrefixCleanup;
var
  DataHome, PrefixDir, DummyDir, ScriptPath, ScriptContent, SanitizedContent: string;
  SL: TStringList;
begin
  // 1. Prefix cleanup
  DataHome := GetEnvironmentVariable('XDG_DATA_HOME');
  if DataHome = '' then
    DataHome := IncludeTrailingPathDelimiter(GetUserDir + '.local/share') + 'HelixSR'
  else
    DataHome := IncludeTrailingPathDelimiter(DataHome) + 'HelixSR';
  PrefixDir := IncludeTrailingPathDelimiter(DataHome) + 'wineprefix';

  ForceDirectories(PrefixDir);
  SL := TStringList.Create;
  try
    SL.Text := 'dummy_wine_file';
    SL.SaveToFile(PrefixDir + PathDelim + 'test.txt');
  finally
    SL.Free;
  end;
  AssertTrue('Stale prefix directory created', DirectoryExists(PrefixDir));

  CleanHelixSRWinePrefix;
  AssertFalse('CleanHelixSRWinePrefix purged stale wineprefix', DirectoryExists(PrefixDir));

  // 2. Wine executable validation
  AssertFalse('IsWineExecutableValid returns false for non-existent path',
    IsWineExecutableValid('/path/to/nonexistent/wine'));

  // 3. Setup script sanitization
  DummyDir := IncludeTrailingPathDelimiter(GetTempDir) + 'test_helixsr_' + IntToStr(Random(100000)) + PathDelim;
  ForceDirectories(DummyDir);
  ScriptPath := DummyDir + 'helixsr-setup.sh';
  try
    ScriptContent :=
      '#!/bin/bash' + LineEnding +
      '# --- shader compiler: Microsoft''s DXC (Windows build) through Proton/Wine ---' + LineEnding +
      'WINE=""' + LineEnding +
      'for p in "$HOME"/.local/share/Steam/steamapps/common/Proton*/files/bin/wine; do' + LineEnding +
      '    if [ -x "$p" ]; then WINE="$p"; break; fi' + LineEnding +
      'done' + LineEnding +
      '[ -n "$WINE" ] || die "no Proton or Wine found"' + LineEnding +
      'WINEPREFIX="$DATA/wineprefix" WINEDEBUG=-all exec "$WINE" "$DATA/dxc-win/bin/x64/dxc.exe" "$@"' + LineEnding;

    SL := TStringList.Create;
    try
      SL.Text := ScriptContent;
      SL.SaveToFile(ScriptPath);
    finally
      SL.Free;
    end;

    SanitizeHelixSRSetupScript(DummyDir);

    SanitizedContent := ReadFileText(ScriptPath);
    AssertTrue('Sanitized script purges wineprefix', Pos('rm -rf "$DATA/wineprefix"', SanitizedContent) > 0);
    AssertTrue('Sanitized script respects HELIXSR_WINE', Pos('HELIXSR_WINE', SanitizedContent) > 0);
    AssertTrue('Sanitized script sets WINEARCH=win64', Pos('WINEARCH=win64', SanitizedContent) > 0);
  finally
    DeleteDirectory(DummyDir, False);
  end;

  // 4. Last compile error accessors
  ClearHelixSRLastCompileError;
  AssertEquals('ClearHelixSRLastCompileError resets error string', '', GetHelixSRLastCompileError);
end;

procedure TGoverlayGuiTests.TestGplotLogDirectoryAndAutoOrganization;
var
  TempBase, LooseRootCsv, LooseRootSummary, LooseLogsCsv, ExpectedDir: string;
  SL: TStringList;
  MovedCount: Integer;
begin
  // 1. Default GetGameLogDir resolution
  AssertTrue('Global GetGameLogDir ends with goverlay/logs/',
    EndsStr('goverlay/logs/', goverlayform.GetGameLogDir('')));
  AssertTrue('Per-game GetGameLogDir ends with goverlay/logs/Cyberpunk 2077/',
    EndsStr('goverlay/logs/Cyberpunk 2077/', goverlayform.GetGameLogDir('Cyberpunk 2077')));

  // 2. Legacy output_folder path upgrade on LoadMangoHudKeyValue
  goverlayform.FActiveGameName := 'TestGameProfile';
  try
    goverlayform.LoadMangoHudKeyValue('output_folder', GetGOverlayDataDir());
    AssertEquals('Legacy root output_folder upgraded to game log dir',
      goverlayform.GetGameLogDir('TestGameProfile'), goverlayform.logfolderEdit.Text);
  finally
    goverlayform.FActiveGameName := '';
  end;

  // 3. Auto-organization of loose CSV and _summary.csv files
  TempBase := IncludeTrailingPathDelimiter(GetTempDir) + 'goverlay_gplot_org_' + IntToStr(Random(100000)) + PathDelim;
  ForceDirectories(TempBase + 'logs');
  try
    LooseRootCsv := TempBase + 'pascube_2026-10-17_14-07-18.csv';
    LooseRootSummary := TempBase + 'pascube_2026-10-17_14-07-18_summary.csv';
    LooseLogsCsv := TempBase + 'logs' + PathDelim + 'Cyberpunk2077_2026-10-17_15-20-00.csv';

    SL := TStringList.Create;
    try
      SL.Text := 'os,cpu,gpu' + LineEnding + 'Linux,Ryzen,Radeon' + LineEnding + 'fps,frametime,elapsed' + LineEnding + '120,8.3,100000000';
      SL.SaveToFile(LooseRootCsv);
      SL.SaveToFile(LooseRootSummary);
      SL.SaveToFile(LooseLogsCsv);
    finally
      SL.Free;
    end;

    MovedCount := OrganizeMangoHudCsvLogs(TempBase);
    AssertEquals('3 loose CSV files organized into game subfolders', 3, MovedCount);

    ExpectedDir := TempBase + 'logs' + PathDelim + 'pascube' + PathDelim;
    AssertTrue('pascube main CSV moved to logs/pascube/',
      FileExists(ExpectedDir + 'pascube_2026-10-17_14-07-18.csv'));
    AssertTrue('pascube summary CSV moved to logs/pascube/',
      FileExists(ExpectedDir + 'pascube_2026-10-17_14-07-18_summary.csv'));
    AssertTrue('Cyberpunk2077 CSV moved to logs/Cyberpunk2077/',
      FileExists(TempBase + 'logs' + PathDelim + 'Cyberpunk2077' + PathDelim + 'Cyberpunk2077_2026-10-17_15-20-00.csv'));
  finally
    DeleteDirectory(TempBase, False);
  end;
end;

procedure TGoverlayGuiTests.TestGplotCsvParserHighFpsAndShortDuration;
var
  TempDir, CsvPath, SummaryPath: string;
  SL: TStringList;
  I: Integer;
  RunData: TGplotRunData;
  ElapsedNs: Int64;
begin
  TempDir := IncludeTrailingPathDelimiter(GetTempDir) + 'goverlay_gplot_parse_' + IntToStr(Random(100000)) + PathDelim;
  ForceDirectories(TempDir);
  try
    CsvPath := TempDir + 'pascube_2026-10-17_14-07-18.csv';
    SummaryPath := TempDir + 'pascube_2026-10-17_14-07-18_summary.csv';

    SL := TStringList.Create;
    try
      SL.Add('os,cpu,gpu,ram,kernel,driver,cpuscheduler');
      SL.Add('CachyOS,AMD Ryzen 7 7800X3D 8-Core Processor,AMD Radeon RX 7900 XTX (RADV NAVI31),32452304,7.2.10-1-cachyos,,powersave');
      SL.Add('fps,frametime,cpu_load,cpu_power,gpu_load,cpu_temp,gpu_temp,gpu_core_clock,gpu_mem_clock,gpu_vram_used,gpu_power,ram_used,swap_used,process_rss,cpu_mhz,elapsed');
      // 600 samples (~60s at 100ms interval) at >9,000 FPS (which mangoplot rejects)
      for I := 0 to 599 do
      begin
        ElapsedNs := 383645225 + Int64(I) * 100000000;
        if I = 10 then
          SL.Add('5200.0,0.192,3.0,25.0,10.0,49,45,220,200,3.35,32,9.5,0,0,4390,' + IntToStr(ElapsedNs))
        else
          SL.Add('9500.0,0.105,2.8,24.0,10.0,49,44,193,204,3.36,32,9.5,0,0,4391,' + IntToStr(ElapsedNs));
      end;
      SL.SaveToFile(CsvPath);
      SL.SaveToFile(SummaryPath);
    finally
      SL.Free;
    end;

    AssertTrue('IsMangoHudSummaryCsv identifies _summary.csv', IsMangoHudSummaryCsv(SummaryPath));
    AssertFalse('ParseMangoHudCsvFile rejects _summary.csv', ParseMangoHudCsvFile(SummaryPath, RunData));

    AssertTrue('ParseMangoHudCsvFile succeeds on 600-sample >9000 FPS CSV', ParseMangoHudCsvFile(CsvPath, RunData));
    AssertEquals('All 600 samples parsed', 600, RunData.SampleCount);
    AssertEquals('Specs.OS parsed', 'CachyOS', RunData.Specs.OS);
    AssertTrue('Specs.CPU parsed', Pos('7800X3D', RunData.Specs.CPU) > 0);
    AssertTrue('Specs.GPU parsed', Pos('7900 XTX', RunData.Specs.GPU) > 0);
    AssertTrue('AvgFps > 9400 FPS (not capped at 1000)', RunData.AvgFps > 9400.0);
    AssertTrue('MinFps is 5200', Abs(RunData.MinFps - 5200.0) < 1.0);
    AssertTrue('Fps1Low computed', RunData.Fps1Low > 5000.0);
    AssertTrue('Fps01Low computed', RunData.Fps01Low > 5000.0);
    AssertTrue('DurationSec is ~59.9s', (RunData.DurationSec > 58.0) and (RunData.DurationSec < 61.0));
  finally
    DeleteDirectory(TempDir, False);
  end;
end;

procedure TGoverlayGuiTests.TestGplotWindowMultiRunComparisonAndPngExport;
var
  TempBase, GameLogsDir, Run1Path, Run2Path, SummaryPath, PngPath: string;
  SL: TStringList;
  I: Integer;
  Dlg: TgplotForm;
begin
  // 1. Verify FGplotBtn placement in FExtLogToolsSec on Extras tab
  NavigateMangoHud;
  goverlayform.goverlayPageControl.ActivePage := goverlayform.extrasTabSheet;
  goverlayform.ReflowExtrasTab(800);
  AssertNotNull('FGplotBtn is created', goverlayform.FGplotBtn);
  AssertNotNull('FExtGplotLabel is created', goverlayform.FExtGplotLabel);
  AssertTrue('FGplotBtn is parented to FExtLogToolsSec', goverlayform.FGplotBtn.Parent = goverlayform.FExtLogToolsSec);
  AssertEquals('FGplotBtn caption is 📊 PasPlot Viewer', '📊 PasPlot Viewer', goverlayform.FGplotBtn.Caption);

  // 1b. Verify PasPlot tab under MangoHud, FGplotBtn navigation, FFADock hiding, and Layout B compact 834px layout
  AssertNotNull('benchmarksTabSheet is created', goverlayform.benchmarksTabSheet);
  AssertEquals('benchmarksTabSheet caption is PasPlot', 'PasPlot', goverlayform.benchmarksTabSheet.Caption);
  AssertTrue('benchmarksTabSheet is visible under MangoHud', goverlayform.benchmarksTabSheet.TabVisible);
  AssertNotNull('FPasPlotPanel is created', goverlayform.FPasPlotPanel);
  AssertTrue('FPasPlotPanel is parented to benchmarksTabSheet', goverlayform.FPasPlotPanel.Parent = goverlayform.benchmarksTabSheet);

  goverlayform.FGplotBtn.OnClick(goverlayform.FGplotBtn);
  AssertTrue('FGplotBtn switches to benchmarksTabSheet', goverlayform.goverlayPageControl.ActivePage = goverlayform.benchmarksTabSheet);
  if Assigned(goverlayform.FFADock) then
    AssertFalse('FFADock is hidden on PasPlot tab', goverlayform.FFADock.Visible);

  goverlayform.FPasPlotPanel.ReflowLayout(834);
  AssertFalse('Option C hides permanent LeftPanel', goverlayform.FPasPlotPanel.LeftPanel.Visible);
  AssertNotNull('Option C creates RunsStripPanel', goverlayform.FPasPlotPanel.RunsStripPanel);
  AssertTrue('RunsStripPanel is visible', goverlayform.FPasPlotPanel.RunsStripPanel.Visible);
  AssertNotNull('TableTabBtn is created', goverlayform.FPasPlotPanel.TableTabBtn);
  AssertTrue('RenameRunBtn and DeleteRunBtn are in RunsStripPanel (Option C)',
    (goverlayform.FPasPlotPanel.RenameRunBtn.Parent <> goverlayform.FPasPlotPanel.TopPanel) and
    (goverlayform.FPasPlotPanel.DeleteRunBtn.Parent <> goverlayform.FPasPlotPanel.TopPanel));
  AssertTrue('ExportPngBtn fits within 834px tab width',
    goverlayform.FPasPlotPanel.ExportPngBtn.Left + goverlayform.FPasPlotPanel.ExportPngBtn.Width <= 834);
  AssertTrue('TableTabBtn fits within 834px tab width',
    goverlayform.FPasPlotPanel.TableTabBtn.Left + goverlayform.FPasPlotPanel.TableTabBtn.Width <= 834);

  goverlayform.goverlayPageControl.ActivePage := goverlayform.extrasTabSheet;
  goverlayform.goverlayPageControlChange(goverlayform.goverlayPageControl);
  if Assigned(goverlayform.FFADock) then
    AssertTrue('FFADock is restored on Extras tab', goverlayform.FFADock.Visible);

  // 2. Seed two benchmark runs + a companion _summary.csv for pascube
  TempBase := IncludeTrailingPathDelimiter(GetTempDir) + 'goverlay_gplot_ui_' + IntToStr(Random(100000)) + PathDelim;
  GameLogsDir := TempBase + 'logs' + PathDelim + 'pascube' + PathDelim;
  ForceDirectories(GameLogsDir);
  try
    Run1Path := GameLogsDir + 'pascube_2026-10-17_14-00-00.csv';
    Run2Path := GameLogsDir + 'pascube_2026-10-17_14-10-00.csv';
    SummaryPath := GameLogsDir + 'pascube_2026-10-17_14-10-00_summary.csv';

    SL := TStringList.Create;
    try
      SL.Add('os,cpu,gpu,ram,kernel,driver,cpuscheduler');
      SL.Add('CachyOS,AMD Ryzen 7 7800X3D,AMD Radeon RX 7900 XTX,32452304,7.2.10,,powersave');
      SL.Add('fps,frametime,cpu_load,cpu_power,gpu_load,cpu_temp,gpu_temp,gpu_vram_used,gpu_power,elapsed');
      for I := 0 to 19 do
        SL.Add(Format('100.0,10.0,25.0,45.0,80.0,60,65,4.5,180,%d', [Int64(I) * 1000000000]));
      SL.SaveToFile(Run1Path);

      SL.Clear;
      SL.Add('os,cpu,gpu,ram,kernel,driver,cpuscheduler');
      SL.Add('CachyOS,AMD Ryzen 7 7800X3D,AMD Radeon RX 7900 XTX,32452304,7.2.10,,powersave');
      SL.Add('fps,frametime,cpu_load,cpu_power,gpu_load,cpu_temp,gpu_temp,gpu_vram_used,gpu_power,elapsed');
      for I := 0 to 19 do
        SL.Add(Format('120.0,8.33,28.0,50.0,85.0,62,68,4.8,195,%d', [Int64(I) * 1000000000]));
      SL.SaveToFile(Run2Path);
      SL.SaveToFile(SummaryPath);
    finally
      SL.Free;
    end;

    Dlg := TgplotForm.Create(nil, 'pascube', TempBase);
    try
      AssertEquals('GameComboBox selected pascube', 'pascube', Dlg.GameComboBox.Text);
      AssertEquals('RunCheckListBox lists 2 runs (excluding _summary.csv)', 2, Dlg.RunCheckListBox.Items.Count);
      AssertEquals('All discovered runs are checked by default', 2, Dlg.SelectedRunCount);

      // Check both runs for comparison
      Dlg.RunCheckListBox.Checked[0] := True;
      Dlg.RunCheckListBox.Checked[1] := True;
      // Trigger reload via OnClickCheck
      Dlg.RunCheckListBox.OnClickCheck(Dlg.RunCheckListBox);
      AssertEquals('Both runs loaded for comparison', 2, Dlg.SelectedRunCount);
      AssertEquals('StatsGrid has header + 2 rows', 3, Dlg.StatsGrid.RowCount);
      AssertEquals('First checked run is Baseline', 'Baseline', Dlg.StatsGrid.Cells[7, 1]);
      AssertTrue('Second checked run shows percentage delta', Pos('%', Dlg.StatsGrid.Cells[7, 2]) > 0);

      // Verify RenameRunBtn and hand cursor
      AssertNotNull('RenameRunBtn exists', Dlg.RenameRunBtn);
      AssertEquals('RunCheckListBox has crHandPoint cursor', crHandPoint, Dlg.RunCheckListBox.Cursor);

      // Verify custom benchmark name via benchmarks.ini
      WriteBenchmarkCustomName(GameLogsDir, 'pascube_2026-10-17_14-10-00.csv', 'Pascube FSR4');
      Dlg.RefreshBtn.OnClick(Dlg.RefreshBtn);
      AssertTrue('Run list item 0 contains custom name', Pos('Pascube FSR4', Dlg.RunCheckListBox.Items[0]) > 0);
      AssertEquals('StatsGrid column 0 reflects custom name', 'Pascube FSR4', Dlg.StatsGrid.Cells[0, 1]);

      // Verify full-card click selection at X = 50 toggles checked state
      Dlg.RunCheckListBox.OnMouseDown(Dlg.RunCheckListBox, mbLeft, [], 50, 10);
      AssertEquals('Run 0 toggled off via click on card body', 1, Dlg.SelectedRunCount);
      Dlg.RunCheckListBox.OnMouseDown(Dlg.RunCheckListBox, mbLeft, [], 50, 10);
      AssertEquals('Run 0 toggled back on via click on card body', 2, Dlg.SelectedRunCount);

      // Verify deleting run removes custom name from benchmarks.ini
      AssertEquals('benchmarks.ini has custom name before delete', 'Pascube FSR4', ReadBenchmarkCustomName(GameLogsDir, 'pascube_2026-10-17_14-10-00.csv'));
      Dlg.DeleteRunBtn.OnClick(Dlg.DeleteRunBtn);
      AssertEquals('benchmarks.ini key removed on delete', '', ReadBenchmarkCustomName(GameLogsDir, 'pascube_2026-10-17_14-10-00.csv'));

      // Cycle view modes and export PNG
      PngPath := TempBase + 'exported_chart.png';
      AssertNotNull('ResumeTabBtn exists', Dlg.ResumeTabBtn);
      AssertTrue('ResumeTabBtn is placed before TimelineTabBtn', Dlg.ResumeTabBtn.Left < Dlg.TimelineTabBtn.Left);
      Dlg.ViewMode := gvmResume;
      AssertTrue('ExportToPngFile succeeds in Resume mode', Dlg.ExportToPngFile(PngPath));
      AssertTrue('Exported Resume PNG exists on disk', FileExists(PngPath));

      DeleteFile(PngPath);
      Dlg.ViewMode := gvmTimeline;
      AssertTrue('ExportToPngFile succeeds in Timeline mode', Dlg.ExportToPngFile(PngPath));
      AssertTrue('Exported PNG exists on disk', FileExists(PngPath));
      AssertTrue('Exported PNG is non-empty', FileSize(PngPath) > 500);

      DeleteFile(PngPath);
      Dlg.ViewMode := gvmSummary;
      AssertTrue('ExportToPngFile succeeds in Summary mode', Dlg.ExportToPngFile(PngPath));
      AssertTrue('Exported Summary PNG exists', FileExists(PngPath));

      DeleteFile(PngPath);
      Dlg.ViewMode := gvmHardware;
      AssertTrue('ExportToPngFile succeeds in Hardware mode', Dlg.ExportToPngFile(PngPath));
      AssertTrue('Exported Hardware PNG exists', FileExists(PngPath));
    finally
      Dlg.Free;
    end;
  finally
    DeleteDirectory(TempBase, False);
  end;
end;

procedure TGoverlayGuiTests.TestFirstRunSetupDialogUI;
var
  Dlg: TFirstRunSetupDialog;
begin
  Dlg := TFirstRunSetupDialog.Create(nil, True);
  try
    AssertTrue('Mango check exists and is checked', Dlg.MangoCheck.Checked);
    AssertFalse('Mango check is disabled/locked', Dlg.MangoCheck.Enabled);
    AssertTrue('vkNemu check exists', Assigned(Dlg.VkNemuCheck));
    AssertTrue('vkBasalt check exists', Assigned(Dlg.VkBasaltCheck));
    AssertTrue('ReShade check exists', Assigned(Dlg.ReShadeCheck));
    AssertTrue('vkSumi check exists', Assigned(Dlg.VkSumiCheck));
    AssertTrue('OptiScaler check exists', Assigned(Dlg.OptiScalerCheck));
    AssertTrue('DLSS Enabler check exists', Assigned(Dlg.DlssEnablerCheck));
    AssertTrue('HelixSR check exists', Assigned(Dlg.HelixSRCheck));
    AssertTrue('lsfg-vk check exists', Assigned(Dlg.LsfgVkCheck));
    AssertTrue('MAKO check exists', Assigned(Dlg.MakoCheck));
    AssertTrue('AFMF check exists', Assigned(Dlg.AfmfCheck));
    AssertTrue('SelectAllBtn exists', Assigned(Dlg.SelectAllBtn));
    AssertTrue('HeaderIconBox exists', Assigned(Dlg.HeaderIconBox));
    AssertTrue('HeaderIconImg exists', Assigned(Dlg.HeaderIconImg));
    AssertTrue('TotalCountLabel exists', Assigned(Dlg.TotalCountLabel));
    AssertEquals('CardCount is 12', 12, Dlg.CardCount);
    AssertTrue('MangoHud toggle switch exists and is checked', Assigned(Dlg.GetCardToggle(0)) and Dlg.GetCardToggle(0).Checked);
    AssertEquals('Toggle switch has empty caption', '', Dlg.GetCardToggle(0).Caption);
    AssertEquals('Toggle switch placed on left side', 16, Dlg.GetCardToggle(0).Left);
    AssertEquals('Toggle switch has compact width without text', 40, Dlg.GetCardToggle(0).Width);
    AssertFalse('Underlying MangoCheck hidden', Dlg.MangoCheck.Visible);
    AssertEquals('ConfirmBtn caption is Save and Continue on first run', 'Save and Continue', Dlg.ConfirmBtn.Caption);
    AssertTrue('SubtitleLabel has WordWrap enabled', Dlg.SubtitleLabel.WordWrap);
    AssertFalse('SubtitleLabel has AutoSize disabled so text wraps inside width', Dlg.SubtitleLabel.AutoSize);
    AssertTrue('SubtitleLabel width fits inside dialog', Dlg.SubtitleLabel.Left + Dlg.SubtitleLabel.Width <= Dlg.Width);
    AssertTrue('HeaderPanel tall enough for wrapped subtitle', Dlg.HeaderPanel.Height >= Dlg.SubtitleLabel.Top + Dlg.SubtitleLabel.Height);

    // Ensure non-all-selected state first, then test Select All -> Deselect All toggle
    Dlg.VkBasaltCheck.Checked := False;
    Dlg.SelectAllBtn.OnClick(Dlg.SelectAllBtn);
    AssertTrue('vkNemu checked after Select All', Dlg.VkNemuCheck.Checked);
    AssertTrue('vkBasalt checked after Select All', Dlg.VkBasaltCheck.Checked);
    AssertTrue('vkBasalt toggle switch synced after Select All', Dlg.GetCardToggle(1).Checked);
    AssertEquals('vkBasalt toggle keeps empty caption after Select All', '', Dlg.GetCardToggle(1).Caption);
    AssertEquals('vkBasalt toggle keeps compact width after Select All', 40, Dlg.GetCardToggle(1).Width);
    AssertTrue('OptiScaler checked after Select All', Dlg.OptiScalerCheck.Checked);
    AssertTrue('MAKO checked after Select All', Dlg.MakoCheck.Checked);
    AssertEquals('SelectAllBtn flips to Deselect All', 'Deselect All', Dlg.SelectAllBtn.Caption);
    AssertEquals('TotalCountLabel shows 12 of 12 active', '12 of 12 active', Dlg.TotalCountLabel.Caption);
    AssertEquals('Post-Processing category summary is 4 / 4 active', '4 / 4 active', Dlg.GetCategorySummaryText(1));

    // Clicking a toggle switch directly syncs underlying checkbox and counters
    Dlg.GetCardToggle(1).Checked := False;
    AssertFalse('vkBasalt checkbox synced when toggle clicked off', Dlg.VkBasaltCheck.Checked);
    AssertEquals('Post-Processing category summary updates to 3 / 4 active', '3 / 4 active', Dlg.GetCategorySummaryText(1));
    AssertEquals('TotalCountLabel updates to 11 of 12 active', '11 of 12 active', Dlg.TotalCountLabel.Caption);
    AssertEquals('SelectAllBtn flips back to Select All', 'Select All', Dlg.SelectAllBtn.Caption);

    // Clicking SelectAllBtn when partially selected selects all again, then clicking again deselects all optional
    Dlg.SelectAllBtn.OnClick(Dlg.SelectAllBtn);
    AssertEquals('All 12 active again', '12 of 12 active', Dlg.TotalCountLabel.Caption);
    Dlg.SelectAllBtn.OnClick(Dlg.SelectAllBtn);
    AssertTrue('MangoHud remains locked checked after Deselect All', Dlg.MangoCheck.Checked);
    AssertFalse('vkNemu unchecked after Deselect All', Dlg.VkNemuCheck.Checked);
    AssertFalse('vkBasalt unchecked after Deselect All', Dlg.VkBasaltCheck.Checked);
    AssertEquals('TotalCountLabel shows 1 of 12 active after Deselect All', '1 of 12 active', Dlg.TotalCountLabel.Caption);
    Dlg.ConfirmBtn.OnClick(Dlg.ConfirmBtn);

    AssertTrue('FirstRunWizardCompleted is true after Save and Continue',
      TConfigManager.IsFirstRunWizardCompleted);
    AssertFalse('vkNemu is disabled when unchecked',
      TConfigManager.IsModuleEnabled(MODULE_VKNEMU));
    AssertFalse('OptiScaler is disabled when unchecked',
      TConfigManager.IsModuleEnabled(MODULE_OPTISCALER));
    AssertFalse('vkBasalt is disabled when unchecked',
      TConfigManager.IsModuleEnabled(MODULE_VKBASALT));
    AssertFalse('MAKO is disabled when unchecked',
      TConfigManager.IsModuleEnabled(MODULE_MAKO));
    AssertFalse('PostProcessing group is disabled when all unchecked',
      TConfigManager.IsModuleEnabled(MODULE_POSTPROCESSING));

    // Test confirm button click with custom individual toggles
    Dlg.VkNemuCheck.Checked := True;
    Dlg.VkBasaltCheck.Checked := False;
    Dlg.ReShadeCheck.Checked := True;
    Dlg.VkSumiCheck.Checked := False;
    Dlg.OptiScalerCheck.Checked := True;
    Dlg.DlssEnablerCheck.Checked := False;
    Dlg.HelixSRCheck.Checked := False;
    Dlg.LsfgVkCheck.Checked := False;
    Dlg.MakoCheck.Checked := True;
    Dlg.AfmfCheck.Checked := False;
    Dlg.ConfirmBtn.OnClick(Dlg.ConfirmBtn);

    AssertTrue('vkNemu is enabled', TConfigManager.IsModuleEnabled(MODULE_VKNEMU));
    AssertFalse('vkBasalt is disabled', TConfigManager.IsModuleEnabled(MODULE_VKBASALT));
    AssertTrue('ReShade is enabled', TConfigManager.IsModuleEnabled(MODULE_RESHADE));
    AssertFalse('vkSumi is disabled', TConfigManager.IsModuleEnabled(MODULE_VKSUMI));
    AssertTrue('PostProcessing group is enabled because ReShade is enabled',
      TConfigManager.IsModuleEnabled(MODULE_POSTPROCESSING));

    AssertTrue('OptiScaler is enabled', TConfigManager.IsModuleEnabled(MODULE_OPTISCALER));
    AssertFalse('DLSS Enabler is disabled', TConfigManager.IsModuleEnabled(MODULE_DLSSENABLER));
    AssertTrue('Upscalers group is enabled', TConfigManager.IsModuleEnabled(MODULE_UPSCALERS));

    AssertFalse('lsfg-vk is disabled', TConfigManager.IsModuleEnabled(MODULE_LSFGVK));
    AssertTrue('MAKO is enabled', TConfigManager.IsModuleEnabled(MODULE_MAKO));
    AssertTrue('FrameGen group is enabled', TConfigManager.IsModuleEnabled(MODULE_FRAMEGENERATION));
  finally
    Dlg.Free;
  end;
end;

procedure TGoverlayGuiTests.TestOnDemandTabPlaceholders;
begin
  // Disable modules
  TConfigManager.SetModuleEnabled(MODULE_UPSCALERS, False);
  TConfigManager.SetModuleEnabled(MODULE_FRAMEGENERATION, False);
  TConfigManager.SetModuleEnabled(MODULE_POSTPROCESSING, False);
  TConfigManager.SetModuleEnabled(MODULE_VKBASALT, False);
  TConfigManager.SetModuleEnabled(MODULE_RESHADE, False);
  TConfigManager.SetModuleEnabled(MODULE_VKSUMI, False);

  goverlayform.UpdateTabModulePlaceholders;

  AssertTrue('OptiScaler placeholder retired and hidden when disabled',
    (not Assigned(goverlayform.FOptiScalerPlaceholder)) or (not goverlayform.FOptiScalerPlaceholder.Visible));
  AssertTrue('Lossless placeholder retired and hidden when disabled',
    (not Assigned(goverlayform.FLosslessPlaceholder)) or (not goverlayform.FLosslessPlaceholder.Visible));
  AssertTrue('vkBasalt placeholder retired and hidden when disabled',
    (not Assigned(goverlayform.FVkBasaltPlaceholder)) or (not goverlayform.FVkBasaltPlaceholder.Visible));
  AssertTrue('ReShade placeholder retired and hidden when disabled',
    (not Assigned(goverlayform.FReshadePlaceholder)) or (not goverlayform.FReshadePlaceholder.Visible));
  AssertTrue('vkSumi placeholder retired and hidden when disabled',
    (not Assigned(goverlayform.FVkSumiPlaceholder)) or (not goverlayform.FVkSumiPlaceholder.Visible));

  // Test enabling modules no longer displays retired placeholders
  goverlayform.EnableUpscalersModuleClick(nil);
  AssertTrue('Upscalers module now enabled', TConfigManager.IsModuleEnabled(MODULE_UPSCALERS));
  AssertTrue('OptiScaler placeholder retired and hidden when enabled',
    (not Assigned(goverlayform.FOptiScalerPlaceholder)) or (not goverlayform.FOptiScalerPlaceholder.Visible));

  goverlayform.EnableVkSumiModuleClick(nil);
  AssertTrue('vkSumi module now enabled', TConfigManager.IsModuleEnabled(MODULE_VKSUMI));
  AssertTrue('vkSumi placeholder retired and hidden when enabled',
    (not Assigned(goverlayform.FVkSumiPlaceholder)) or (not goverlayform.FVkSumiPlaceholder.Visible));

  goverlayform.EnableFrameGenModuleClick(nil);
  AssertTrue('FrameGen module now enabled', TConfigManager.IsModuleEnabled(MODULE_FRAMEGENERATION));
  AssertTrue('Lossless placeholder retired and hidden when enabled',
    (not Assigned(goverlayform.FLosslessPlaceholder)) or (not goverlayform.FLosslessPlaceholder.Visible));

  goverlayform.EnablePostProcessingModuleClick(nil);
  AssertTrue('PostProcessing module now enabled', TConfigManager.IsModuleEnabled(MODULE_POSTPROCESSING));
  AssertTrue('vkBasalt placeholder retired and hidden when enabled',
    (not Assigned(goverlayform.FVkBasaltPlaceholder)) or (not goverlayform.FVkBasaltPlaceholder.Visible));
end;

procedure TGoverlayGuiTests.TestSettingsMenuHasModulesItem;
begin
  AssertTrue('FModulesMenuItem is assigned in settings menu', Assigned(goverlayform.FModulesMenuItem));
  AssertEquals('FModulesMenuItem has correct caption', 'Manage Integrations / Modules', goverlayform.FModulesMenuItem.Caption);
end;

procedure TGoverlayGuiTests.TestOptiscalerToPostProcessingNavigation;
begin
  NavigateOptiScalerTab;
  goverlayform.optiscalerLabelClick(goverlayform.optiscalerLabel);
  Application.ProcessMessages;
  goverlayform.vkbasaltLabelClick(goverlayform.vkbasaltLabel);
  Application.ProcessMessages;
  AssertTrue('reshadeTabSheet is active', goverlayform.goverlayPageControl.ActivePage = goverlayform.reshadeTabSheet);
end;

procedure TGoverlayGuiTests.TestProfileSwitchAfmfToOptiscalerNoConflict;
var
  CleanGameDir: string;
  OldRuntimeProfile: Boolean;
begin
  OldRuntimeProfile := goverlayform.FRuntimeProfile;
  goverlayform.FRuntimeProfile := False;
  // 1. In global mode, activate AFMF
  goverlayform.FActiveGameName := '';
  TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper).SetInterpolationMethod(imAfmf);
  AssertEquals('Global interpolation is AFMF', Ord(imAfmf), Ord(TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper).InterpolationMethod));

  // 2. Set up a clean game profile directory with no AFMF
  CleanGameDir := goverlayform.GetGameConfigDir('TestAfmfSwitchGame');
  ForceDirectories(CleanGameDir);
  try
    // 3. Switch to game profile and navigate to Upscalers tab
    goverlayform.FActiveGameName := 'TestAfmfSwitchGame';
    goverlayform.optiscalerLabelClick(goverlayform.optiscalerLabel);
    Application.ProcessMessages;

    // Lossless helper must have reloaded and detected no AFMF
    AssertEquals('Game interpolation is imNone', Ord(imNone), Ord(TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper).InterpolationMethod));

    // Activating OptiScaler must succeed without AFMF conflict
    goverlayform.optiscalerRadioButton.Checked := True;
    goverlayform.optiscalerRadioButtonClick(goverlayform.optiscalerRadioButton);
    AssertTrue('OptiScaler radio button remains checked without conflict dialog cancellation',
      goverlayform.optiscalerRadioButton.Checked);
  finally
    goverlayform.FActiveGameName := '';
    goverlayform.FRuntimeProfile := OldRuntimeProfile;
    if DirectoryExists(CleanGameDir) then
      DeleteDirectory(CleanGameDir, False);
  end;
end;

procedure TGoverlayGuiTests.TestSidebarToggleMessageNamesSection;
var
  i: Integer;
  OldActiveGameName: string;
  GlobalConf: string;
  Ini: TIniFile;
begin
  OldActiveGameName := goverlayform.FActiveGameName;
  try
    goverlayform.FActiveGameName := '';
    // Upscalers tool toggle is method-backed: seed a non-None upscaler method
    GlobalConf := goverlayform.GetGameConfigDir('') + 'bgmod.conf';
    ForceDirectories(ExtractFilePath(GlobalConf));
    Ini := TIniFile.Create(GlobalConf);
    try
      Ini.WriteInteger('Config', 'UPSCALER_TYPE', 0);
    finally
      Ini.Free;
    end;
    for i := 0 to 3 do
    begin
      goverlayform.SetGameToolEnabled('', i, False);
      goverlayform.LoadGameToggleStates;
      AssertFalse(Format('Tool %d disabled after SetGameToolEnabled(False)', [i]), goverlayform.FNavToolEnabled[i]);

      goverlayform.SetGameToolEnabled('', i, True);
      goverlayform.LoadGameToggleStates;
      AssertTrue(Format('Tool %d enabled after SetGameToolEnabled(True)', [i]), goverlayform.FNavToolEnabled[i]);
    end;
  finally
    goverlayform.FActiveGameName := OldActiveGameName;
    goverlayform.LoadGameToggleStates;
  end;
end;

procedure TGoverlayGuiTests.TestSetGameToolEnabledUpscalerCoherence;
var
  GameDir, ConfPath: string;
  Ini: TIniFile;
begin
  GameDir := goverlayform.GetGameConfigDir('TestToggleCoherenceGame');
  ForceDirectories(GameDir);
  ConfPath := GameDir + 'bgmod.conf';
  try
    // Set UPSCALER_TYPE=2 (None) in bgmod.conf
    Ini := TIniFile.Create(ConfPath);
    try
      Ini.WriteInteger('Config', 'UPSCALER_TYPE', 2);
      Ini.WriteString('Config', 'INTERPOLATION_METHOD', 'none');
    finally
      Ini.Free;
    end;

    // Toggling Upscalers tool ON (Idx=2) when upscaler is None must NOT write GOVERLAY_OPTISCALER=1
    goverlayform.SetGameToolEnabled('TestToggleCoherenceGame', 2, True);

    Ini := TIniFile.Create(ConfPath);
    try
      AssertEquals('GOVERLAY_OPTISCALER remains 0 when UPSCALER_TYPE=2', '0',
        Ini.ReadString('Config', 'GOVERLAY_OPTISCALER', '1'));
      AssertEquals('GOVERLAY_LOSSLESS remains 0 when INTERPOLATION_METHOD=none', '0',
        Ini.ReadString('Config', 'GOVERLAY_LOSSLESS', '1'));
    finally
      Ini.Free;
    end;
  finally
    goverlayform.FActiveGameName := '';
    if DirectoryExists(GameDir) then
      DeleteDirectory(GameDir, False);
  end;
end;

procedure TGoverlayGuiTests.TestSaveLosslessConfigRespectsToolEnabled;
var
  Helper: TLosslessScalingTabHelper;
  GameDir, ConfPath: string;
  Ini: TIniFile;
  PrevActiveGame: string;
  PrevToolEnabled: Boolean;
  PrevMethod: TInterpolationMethod;
begin
  goverlayform.losslessScalingTabSheetShow(nil);
  Helper := TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper);
  AssertNotNull('LosslessScalingHelper initialized', Helper);

  PrevActiveGame := goverlayform.FActiveGameName;
  PrevToolEnabled := goverlayform.FNavToolEnabled[2];
  PrevMethod := Helper.InterpolationMethod;
  GameDir := goverlayform.GetGameConfigDir('TestLosslessToolToggle');
  ConfPath := GameDir + 'bgmod.conf';
  try
    goverlayform.FActiveGameName := 'TestLosslessToolToggle';
    ForceDirectories(GameDir);

    // 1. AFMF with Upscalers tool disabled must keep GOVERLAY_LOSSLESS=0
    goverlayform.FNavToolEnabled[2] := False;
    Helper.SetInterpolationMethod(imAfmf);
    Helper.SaveLosslessConfig;
    Ini := TIniFile.Create(ConfPath);
    try
      AssertEquals('INTERPOLATION_METHOD is afmf', 'afmf',
        Ini.ReadString('Config', 'INTERPOLATION_METHOD', ''));
      AssertEquals('GOVERLAY_LOSSLESS stays 0 for imAfmf when tool is disabled', '0',
        Ini.ReadString('Config', 'GOVERLAY_LOSSLESS', '1'));
    finally
      Ini.Free;
    end;

    // 2. MAKO with Upscalers tool disabled must keep GOVERLAY_LOSSLESS=0
    Helper.SetInterpolationMethod(imMako);
    Helper.MultiplierTrackBar.Position := 2;
    Helper.SaveLosslessConfig;
    Ini := TIniFile.Create(ConfPath);
    try
      AssertEquals('INTERPOLATION_METHOD is mako', 'mako',
        Ini.ReadString('Config', 'INTERPOLATION_METHOD', ''));
      AssertEquals('GOVERLAY_LOSSLESS stays 0 for imMako when tool is disabled', '0',
        Ini.ReadString('Config', 'GOVERLAY_LOSSLESS', '1'));
    finally
      Ini.Free;
    end;

    // 3. Re-enabling tool and saving writes GOVERLAY_LOSSLESS=1
    goverlayform.FNavToolEnabled[2] := True;
    Helper.SaveLosslessConfig;
    Ini := TIniFile.Create(ConfPath);
    try
      AssertEquals('GOVERLAY_LOSSLESS is 1 when tool is enabled', '1',
        Ini.ReadString('Config', 'GOVERLAY_LOSSLESS', '0'));
    finally
      Ini.Free;
    end;
  finally
    Helper.SetInterpolationMethod(PrevMethod);
    goverlayform.FNavToolEnabled[2] := PrevToolEnabled;
    goverlayform.FActiveGameName := PrevActiveGame;
    if DirectoryExists(GameDir) then
      DeleteDirectory(GameDir, False);
  end;
end;

procedure TGoverlayGuiTests.TestCustomConfigCardMenuAndFileFlows;
var
  Helper: TMangoHudUiHelper;
  CustomCardLbl: TLabel;
  i: Integer;
  FoundLabel: Boolean;
  GameDir, SavedFile, SrcFile, SavedText, LoadedText: string;
  SL: TStringList;
  OldRuntimeProfile: Boolean;
begin
  OldRuntimeProfile := goverlayform.FRuntimeProfile;
  goverlayform.FRuntimeProfile := False;
  NavigateMangoHud;
  Helper := TMangoHudUiHelper(goverlayform.FMangoHelper);
  AssertTrue('MangoHud Helper is assigned', Assigned(Helper));

  // 1. Card 4 must carry the "Custom config" title
  FoundLabel := False;
  CustomCardLbl := nil;
  for i := 0 to goverlayform.FPresetLayoutCards[4].ControlCount - 1 do
    if goverlayform.FPresetLayoutCards[4].Controls[i] is TLabel then
    begin
      CustomCardLbl := TLabel(goverlayform.FPresetLayoutCards[4].Controls[i]);
      FoundLabel := True;
      Break;
    end;
  AssertTrue('Custom config card has label', FoundLabel);
  AssertEquals('Custom config card caption', 'Custom config', CustomCardLbl.Caption);

  // 2. Clicking Card 4 builds the 2-option popup menu ("Save config" / "Load config")
  //    without changing the currently selected layout card
  Helper.PresetCardClick(goverlayform.FPresetLayoutCards[1]);
  AssertEquals('Active layout before Custom config click is Basic (1)', 1, goverlayform.FActiveLayoutCard);
  Helper.PresetCardClick(goverlayform.FPresetLayoutCards[4]);
  AssertEquals('Active layout remains Basic (1) when menu opens', 1, goverlayform.FActiveLayoutCard);
  AssertNotNull('FCustomConfigMenu created', Helper.FCustomConfigMenu);
  AssertEquals('FCustomConfigMenu has 2 items', 2, Helper.FCustomConfigMenu.Items.Count);
  AssertEquals('First menu item is Save config', 'Save config', Helper.FCustomConfigMenu.Items[0].Caption);
  AssertEquals('Second menu item is Load config', 'Load config', Helper.FCustomConfigMenu.Items[1].Caption);

  // 3. Dock menu has no "Custom Config" item under Save options, while Save as and Load config remain visible
  for i := 0 to goverlayform.saveoptionsItem.Count - 1 do
    AssertTrue('saveoptionsItem has no Custom Config item',
      goverlayform.saveoptionsItem.Items[i].Caption <> 'Custom Config');
  goverlayform.UpdateDockMenuItemsVisibility;
  AssertTrue('saveasMenuItem visible on MangoHud', goverlayform.saveasMenuItem.Visible);
  AssertTrue('loadconfigMenuItem visible on MangoHud', goverlayform.loadconfigMenuItem.Visible);

  // 4. Context dir resolution: Global vs active game
  goverlayform.FActiveGameName := '';
  AssertEquals('Global context dir resolves to GetMangoHudConfigDir',
    IncludeTrailingPathDelimiter(GetMangoHudConfigDir()),
    goverlayform.GetMangoHudContextDir);

  GameDir := goverlayform.GetGameConfigDir('CustomCfgTestGame');
  ForceDirectories(GameDir);
  SavedFile := GameDir + 'my_custom.conf';
  SrcFile := GameDir + 'external_preset.conf';
  try
    goverlayform.FActiveGameName := 'CustomCfgTestGame';
    AssertEquals('Game context dir resolves to game config dir',
      GameDir, goverlayform.GetMangoHudContextDir);

    // 5. SaveMangoHudConfigToFile exports current settings to arbitrary .conf file
    goverlayform.fpsCheckBox.Checked := True;
    goverlayform.gpuavgloadCheckBox.Checked := True;
    AssertTrue('SaveMangoHudConfigToFile succeeds', goverlayform.SaveMangoHudConfigToFile(SavedFile));
    AssertTrue('Saved custom file exists', FileExists(SavedFile));
    SavedText := ReadFileText(SavedFile);
    AssertTrue('Saved file contains gpu_stats', Pos('gpu_stats', SavedText) > 0);

    // 6. LoadMangoHudConfigFromFile loads selected .conf, activates card 4, and syncs controls
    SL := TStringList.Create;
    try
      SL.Text := 'fps_only' + LineEnding + 'frame_timing=0' + LineEnding + 'arch';
      SL.SaveToFile(SrcFile);
    finally
      SL.Free;
    end;
    AssertTrue('LoadMangoHudConfigFromFile succeeds', goverlayform.LoadMangoHudConfigFromFile(SrcFile));
    AssertEquals('Custom config card (4) becomes active after loading file', 4, goverlayform.FActiveLayoutCard);
    AssertTrue('archCheckBox synced from loaded custom file', goverlayform.archCheckBox.Checked);
    LoadedText := ReadFileText(GameDir + 'MangoHud.conf');
    AssertTrue('Active MangoHud.conf contains arch from loaded file', Pos('arch', LoadedText) > 0);
  finally
    goverlayform.FActiveGameName := '';
    goverlayform.FRuntimeProfile := OldRuntimeProfile;
    if DirectoryExists(GameDir) then
      DeleteDirectory(GameDir, False);
  end;
end;

procedure TGoverlayGuiTests.TestMenuButtonSavePulse;
begin
  goverlayform.mangohudLabelClick(nil);
  goverlayform.FFADock.ResetMenuSavePulse;
  try
    // Trigger save status feedback
    goverlayform.ShowSavedStatus;

    AssertTrue('FFADock.MenuSavePulseActive is True after ShowSavedStatus',
      goverlayform.FFADock.MenuSavePulseActive);

    // Consecutive save restarts pulse cleanly
    goverlayform.ShowSavedStatus;
    AssertTrue('FFADock.MenuSavePulseActive remains True on consecutive save',
      goverlayform.FFADock.MenuSavePulseActive);

    // Reset restores default menu button state
    goverlayform.FFADock.ResetMenuSavePulse;
    AssertFalse('FFADock.MenuSavePulseActive is False after ResetMenuSavePulse',
      goverlayform.FFADock.MenuSavePulseActive);
  finally
    goverlayform.FFADock.ResetMenuSavePulse;
  end;
end;

procedure TGoverlayGuiTests.TestGlobalOptiScalerChannelAndReflexPersistence;
var
  GlobalDir, BgmodPath, FakePath, CacheDir, CacheFakePath, FakeContent: string;
  Ini: TIniFile;
  SL: TStringList;
  CreatedCacheFake: Boolean;
begin
  goverlayform.FActiveGameName := '';
  GlobalDir := IncludeTrailingPathDelimiter(goverlayform.GetGameConfigDir(''));
  BgmodPath := GlobalDir + 'bgmod.conf';
  FakePath := GlobalDir + 'fakenvapi.ini';
  ForceDirectories(GlobalDir);

  CreatedCacheFake := False;
  CacheDir := IncludeTrailingPathDelimiter(GetBGModOriginalPath);
  CacheFakePath := CacheDir + 'fakenvapi.ini';

  try
    // Force optiscalerRadioButton to False first (mirrors FormCreate initial state)
    // before seeding bgmod.conf, since setting Checked := True fires OnClick
    if Assigned(goverlayform.noneUpscalerRadioButton) then
      goverlayform.noneUpscalerRadioButton.Checked := True;
    goverlayform.optversionComboBox.ItemIndex := 0;

    // (a) Global OPT_CHANNEL=1 must survive LoadOptiScalerConfig even when
    //     optiscalerRadioButton transitions from False -> True
    Ini := TIniFile.Create(BgmodPath);
    try
      Ini.WriteInteger('Config', 'UPSCALER_TYPE', 0);
      Ini.WriteInteger('Config', 'OPT_CHANNEL', 1);
    finally
      Ini.Free;
    end;

    goverlayform.LoadOptiScalerConfig;

    AssertTrue('optiscalerRadioButton becomes checked after LoadOptiScalerConfig',
      goverlayform.optiscalerRadioButton.Checked);
    AssertEquals('optversionComboBox restores OPT_CHANNEL=1',
      1, goverlayform.optversionComboBox.ItemIndex);

    Ini := TIniFile.Create(BgmodPath);
    try
      AssertEquals('bgmod.conf OPT_CHANNEL remains 1 after LoadOptiScalerConfig',
        1, Ini.ReadInteger('Config', 'OPT_CHANNEL', -1));
    finally
      Ini.Free;
    end;

    // (b) Enabling Force Reflex from Follow game setting (0) defaults to Force enable (2)
    //     and persists across SaveOptiScalerConfig + LoadOptiScalerConfig
    if not FileExists(FakePath) then
    begin
      SL := TStringList.Create;
      try
        SL.Text := 'force_reflex=0' + LineEnding + 'force_latencyflex=0' + LineEnding + 'latencyflex_mode=0';
        SL.SaveToFile(FakePath);
      finally
        SL.Free;
      end;
    end;

    goverlayform.forcereflexCheckBox.Checked := False;
    goverlayform.reflexComboBox.ItemIndex := 0;
    goverlayform.forcereflexCheckBox.Checked := True;
    goverlayform.forcereflexCheckBoxChange(goverlayform.forcereflexCheckBox);

    AssertEquals('Enabling Force Reflex from index 0 selects Force enable (2)',
      2, goverlayform.reflexComboBox.ItemIndex);

    goverlayform.SaveOptiScalerConfig(True);

    // Reset controls and reload to verify persistence
    goverlayform.forcereflexCheckBox.Checked := False;
    goverlayform.reflexComboBox.ItemIndex := 0;
    goverlayform.LoadOptiScalerConfig;

    AssertTrue('Force Reflex remains checked after reload',
      goverlayform.forcereflexCheckBox.Checked);
    AssertEquals('Reflex mode remains Force enable (2) after reload',
      2, goverlayform.reflexComboBox.ItemIndex);

    // (c) CopyOptiScalerGameFiles must NOT overwrite an existing fakenvapi.ini
    if not FileExists(CacheFakePath) then
    begin
      ForceDirectories(CacheDir);
      SL := TStringList.Create;
      try
        SL.Text := 'force_reflex=0' + LineEnding + 'force_latencyflex=0' + LineEnding + 'latencyflex_mode=0';
        SL.SaveToFile(CacheFakePath);
      finally
        SL.Free;
      end;
      CreatedCacheFake := True;
    end;

    goverlayform.CopyOptiScalerGameFiles(GlobalDir);

    FakeContent := ReadFileText(FakePath);
    AssertTrue('Existing fakenvapi.ini force_reflex=2 preserved after CopyOptiScalerGameFiles',
      Pos('force_reflex=2', FakeContent) > 0);
  finally
    if CreatedCacheFake and FileExists(CacheFakePath) then
      DeleteFile(CacheFakePath);
    goverlayform.FActiveGameName := '';
  end;
end;

procedure TGoverlayGuiTests.TestMangoHudProfileSwitchCancelsAutoSaveAndReloadsGlobal;
var
  Card: TPanel;
  GlobalCfgPath, GlobalLogDir, GlobalContent: string;
  SL: TStringList;
begin
  GlobalLogDir := ExcludeTrailingPathDelimiter(goverlayform.GetGameLogDir(''));
  GlobalCfgPath := goverlayform.GetGameConfigDir('') + 'MangoHud.conf';
  ForceDirectories(ExtractFilePath(GlobalCfgPath));

  SL := TStringList.Create;
  try
    SL.Add('fps');
    SL.Add('output_folder=' + GlobalLogDir);
    SL.SaveToFile(GlobalCfgPath);
  finally
    SL.Free;
  end;

  goverlayform.FActiveGameName := '';
  goverlayform.mangohudLabel.OnClick(goverlayform.mangohudLabel);
  AssertEquals('Global logfolderEdit loaded', GlobalLogDir, ExcludeTrailingPathDelimiter(goverlayform.logfolderEdit.Text));

  Card := TPanel.Create(nil);
  try
    Card.Hint := '(999999) Fatekeeper' + LineEnding + '/tmp/fatekeeper';
    goverlayform.GameCardClick(Card);
    AssertEquals('Active game set to Fatekeeper', 'Fatekeeper', goverlayform.FActiveGameName);
    goverlayform.mangohudLabel.OnClick(goverlayform.mangohudLabel);
    AssertTrue('Game logfolderEdit points to Fatekeeper', Pos('Fatekeeper', goverlayform.logfolderEdit.Text) > 0);

    // 1. Leaving via gamesLabelClick: first returns to Game Hub, second returns to Library
    //    and cancels pending autoSaveTimer while reloading global controls.
    goverlayform.StartAutoSaveTimer;
    AssertTrue('autoSaveTimer armed in game mode', goverlayform.autoSaveTimer.Enabled);

    goverlayform.gamesLabelClick(nil);
    AssertEquals('Game Hub keeps active game context', 'Fatekeeper', goverlayform.FActiveGameName);
    goverlayform.gamesLabelClick(nil);
    AssertFalse('autoSaveTimer cancelled on returning to Library', goverlayform.autoSaveTimer.Enabled);
    AssertEquals('FActiveGameName cleared on returning to Library', '', goverlayform.FActiveGameName);
    AssertEquals('logfolderEdit reloaded to global on returning to Library',
      GlobalLogDir, ExcludeTrailingPathDelimiter(goverlayform.logfolderEdit.Text));

    GlobalContent := ReadFileText(GlobalCfgPath);
    AssertFalse('Global MangoHud.conf not polluted by Fatekeeper', Pos('Fatekeeper', GlobalContent) > 0);

    // 2. Returning via GamesEmptySpaceClick must also cancel pending autoSaveTimer and reload global controls
    goverlayform.GameCardClick(Card);
    goverlayform.mangohudLabel.OnClick(goverlayform.mangohudLabel);
    AssertTrue('Game logfolderEdit points to Fatekeeper again', Pos('Fatekeeper', goverlayform.logfolderEdit.Text) > 0);

    goverlayform.StartAutoSaveTimer;
    AssertTrue('autoSaveTimer armed in game mode before empty space click', goverlayform.autoSaveTimer.Enabled);

    TGamesTabHelper(goverlayform.FGamesHelper).GamesEmptySpaceClick(nil);
    AssertFalse('autoSaveTimer cancelled on GamesEmptySpaceClick', goverlayform.autoSaveTimer.Enabled);
    AssertEquals('FActiveGameName cleared on GamesEmptySpaceClick', '', goverlayform.FActiveGameName);
    AssertEquals('logfolderEdit reloaded to global on GamesEmptySpaceClick',
      GlobalLogDir, ExcludeTrailingPathDelimiter(goverlayform.logfolderEdit.Text));
  finally
    Card.Free;
    goverlayform.autoSaveTimer.Enabled := False;
    goverlayform.FActiveGameName := '';
    goverlayform.mangohudLabel.OnClick(goverlayform.mangohudLabel);
  end;
end;

procedure TGoverlayGuiTests.TestWrappersAndLaunchHooksPersistenceAndInheritance;
var
  GlobalConf, GameConf: string;
  RawSec: TStringList;
  i, Row, PrimeRow, CustomWrapRow, PreRow, PostRow, TitleW, HelpX, HelpY: Integer;

  function FindCatItem(ACategory: Integer; const ACmd: string): Integer;
  var
    r: Integer;
  begin
    Result := -1;
    for r := 1 + TWEAK_ROW_COUNT to goverlayform.FTweaksGrid.RowCount - 1 do
    begin
      if (goverlayform.FTweaksGrid.Cells[1, r] = TweakCategoryName(ACategory)) and
         SameText(goverlayform.FTweaksGrid.Cells[2, r], ACmd) then
        Exit(r);
    end;
  end;

begin
  NavigateTweaksTab;
  goverlayform.FActiveGameName := '';
  GlobalConf := goverlayform.GetGameConfigDir('') + 'bgmod.conf';
  if FileExists(GlobalConf) then DeleteFile(GlobalConf);

  // 1. Load Global mode and verify predefined wrappers (incl. gamemoderun, game-performance) and Digital Vibrance hooks
  goverlayform.LoadTweaksFromFGMod;
  AssertTrue('Predefined gamemoderun present', FindCatItem(TWEAK_CAT_WRAPPERS, 'gamemoderun') >= 0);
  AssertTrue('Predefined game-performance present', FindCatItem(TWEAK_CAT_WRAPPERS, 'game-performance') >= 0);
  AssertTrue('Predefined kde-inhibit present', FindCatItem(TWEAK_CAT_WRAPPERS, 'kde-inhibit --notifications --colorCorrect --screenSaver') >= 0);
  AssertTrue('Predefined systemd-inhibit present', FindCatItem(TWEAK_CAT_WRAPPERS, 'systemd-inhibit --what=idle:sleep') >= 0);
  PrimeRow := FindCatItem(TWEAK_CAT_WRAPPERS, 'prime-run');
  AssertTrue('Predefined prime-run present', PrimeRow >= 0);
  AssertEquals('obs-gamecapture removed from predefined wrappers', -1, FindCatItem(TWEAK_CAT_WRAPPERS, 'obs-gamecapture'));

  PreRow := FindCatItem(TWEAK_CAT_PRELAUNCH, 'nvibrant 0 360');
  PostRow := FindCatItem(TWEAK_CAT_POSTLAUNCH, 'nvibrant 0 0');
  AssertEquals('Predefined nvibrant Pre-Launch removed', -1, PreRow);
  AssertEquals('Predefined nvibrant Post-Launch removed', -1, PostRow);

  // 2. Enable prime-run, add custom wrapper with '=', and move custom wrapper ABOVE prime-run
  goverlayform.FTweaksGrid.Cells[0, PrimeRow] := '1';

  CustomWrapRow := goverlayform.FTweaksGrid.RowCount;
  goverlayform.FTweaksGrid.RowCount := CustomWrapRow + 1;
  goverlayform.FTweaksGrid.Cells[0, CustomWrapRow] := '1';
  goverlayform.FTweaksGrid.Cells[1, CustomWrapRow] := TweakCategoryName(TWEAK_CAT_WRAPPERS);
  goverlayform.FTweaksGrid.Cells[2, CustomWrapRow] := 'custom-wrap --mode=fast';
  goverlayform.FTweaksGrid.Cells[3, CustomWrapRow] := 'Global';

  // Swap custom-wrap all the way above prime-run (simulating up reorder)
  for i := CustomWrapRow - 1 downto PrimeRow do
  begin
    if goverlayform.FTweaksGrid.Cells[1, i] = TweakCategoryName(TWEAK_CAT_WRAPPERS) then
    begin
      // Move up step-by-step
      goverlayform.FTweaksGrid.Cells[0, CustomWrapRow] := goverlayform.FTweaksGrid.Cells[0, i];
      goverlayform.FTweaksGrid.Cells[2, CustomWrapRow] := goverlayform.FTweaksGrid.Cells[2, i];
      goverlayform.FTweaksGrid.Cells[3, CustomWrapRow] := goverlayform.FTweaksGrid.Cells[3, i];
      goverlayform.FTweaksGrid.Cells[0, i] := '1';
      goverlayform.FTweaksGrid.Cells[2, i] := 'custom-wrap --mode=fast';
      goverlayform.FTweaksGrid.Cells[3, i] := 'Global';
      CustomWrapRow := i;
    end;
  end;

  // Add inactive custom wrapper (should stay in [CustomWrappers] but not [Wrappers])
  Row := goverlayform.FTweaksGrid.RowCount;
  goverlayform.FTweaksGrid.RowCount := Row + 1;
  goverlayform.FTweaksGrid.Cells[0, Row] := '0';
  goverlayform.FTweaksGrid.Cells[1, Row] := TweakCategoryName(TWEAK_CAT_WRAPPERS);
  goverlayform.FTweaksGrid.Cells[2, Row] := 'disabled-wrap --flag=1';
  goverlayform.FTweaksGrid.Cells[3, Row] := 'Global';

  // Add custom Pre-Launch and Post-Launch hooks
  Row := goverlayform.FTweaksGrid.RowCount;
  goverlayform.FTweaksGrid.RowCount := Row + 1;
  goverlayform.FTweaksGrid.Cells[0, Row] := '1';
  goverlayform.FTweaksGrid.Cells[1, Row] := TweakCategoryName(TWEAK_CAT_PRELAUNCH);
  goverlayform.FTweaksGrid.Cells[2, Row] := 'echo custom-pre=1';
  goverlayform.FTweaksGrid.Cells[3, Row] := 'Global';

  Row := goverlayform.FTweaksGrid.RowCount;
  goverlayform.FTweaksGrid.RowCount := Row + 1;
  goverlayform.FTweaksGrid.Cells[0, Row] := '1';
  goverlayform.FTweaksGrid.Cells[1, Row] := TweakCategoryName(TWEAK_CAT_POSTLAUNCH);
  goverlayform.FTweaksGrid.Cells[2, Row] := 'echo custom-post=0';
  goverlayform.FTweaksGrid.Cells[3, Row] := 'Global';

  goverlayform.SaveTweaksConfig;

  // 3. Verify raw sections in global bgmod.conf
  RawSec := TStringList.Create;
  try
    ReadRawConfigSection(GlobalConf, 'Wrappers', RawSec);
    AssertEquals('Global [Wrappers] has 2 active entries', 2, RawSec.Count);
    AssertEquals('First wrapper in [Wrappers] is custom-wrap --mode=fast=1', 'custom-wrap --mode=fast=1', RawSec[0]);
    AssertEquals('Second wrapper in [Wrappers] is prime-run=1', 'prime-run=1', RawSec[1]);

    RawSec.Clear;
    ReadRawConfigSection(GlobalConf, 'CustomWrappers', RawSec);
    AssertEquals('Global [CustomWrappers] has 2 custom entries (no predefined)', 2, RawSec.Count);
    AssertEquals('First custom wrapper preserved', 'custom-wrap --mode=fast=1', RawSec[0]);
    AssertEquals('Inactive custom wrapper preserved', 'disabled-wrap --flag=1=1', RawSec[1]);

    RawSec.Clear;
    ReadRawConfigSection(GlobalConf, 'PreLaunch', RawSec);
    AssertEquals('Global [PreLaunch] has 1 active entry', 1, RawSec.Count);
    AssertEquals('Custom pre-launch saved', 'echo custom-pre=1=1', RawSec[0]);

    RawSec.Clear;
    ReadRawConfigSection(GlobalConf, 'CustomPreLaunch', RawSec);
    AssertEquals('Custom pre-launch saved in [CustomPreLaunch]', 'echo custom-pre=1=1', Trim(RawSec.Text));

    RawSec.Clear;
    ReadRawConfigSection(GlobalConf, 'PostLaunch', RawSec);
    AssertEquals('[PostLaunch] saved', 'echo custom-post=0=1', Trim(RawSec.Text));

    RawSec.Clear;
    ReadRawConfigSection(GlobalConf, 'CustomPostLaunch', RawSec);
    AssertEquals('Custom post-launch saved in [CustomPostLaunch]', 'echo custom-post=0=1', Trim(RawSec.Text));
  finally
    RawSec.Free;
  end;

  // 4. Reload in Global mode and verify order + states preserved (and EnvVars tab does not absorb them)
  goverlayform.LoadTweaksFromFGMod;
  CustomWrapRow := FindCatItem(TWEAK_CAT_WRAPPERS, 'custom-wrap --mode=fast');
  PrimeRow := FindCatItem(TWEAK_CAT_WRAPPERS, 'prime-run');
  AssertTrue('custom-wrap reloaded', CustomWrapRow >= 0);
  AssertTrue('prime-run reloaded', PrimeRow >= 0);
  AssertTrue('custom-wrap remains ordered before prime-run after reload', CustomWrapRow < PrimeRow);
  AssertEquals('disabled-wrap reloaded OFF', '0', goverlayform.FTweaksGrid.Cells[0, FindCatItem(TWEAK_CAT_WRAPPERS, 'disabled-wrap --flag=1')]);
  AssertEquals('Custom PreLaunch reloaded ON', '1', goverlayform.FTweaksGrid.Cells[0, FindCatItem(TWEAK_CAT_PRELAUNCH, 'echo custom-pre=1')]);
  AssertEquals('Custom PostLaunch reloaded ON', '1', goverlayform.FTweaksGrid.Cells[0, FindCatItem(TWEAK_CAT_POSTLAUNCH, 'echo custom-post=0')]);

  // Render both paintboxes to ensure 4-card layout and EnvVars card paint cleanly
  goverlayform.goverlayPageControl.ActivePage := goverlayform.launchArgsTabSheet;
  goverlayform.ArgsMD3Paint(goverlayform.FArgsPaintBox);
  goverlayform.TweaksMD3Paint(goverlayform.FTweaksPaintBox);

  // Hovering the '?' icon next to Pre-Launch Commands must show its lifecycle hint
  goverlayform.FArgsPaintBox.Canvas.Font.Name := 'DejaVu Sans';
  goverlayform.FArgsPaintBox.Canvas.Font.Size := 10;
  goverlayform.FArgsPaintBox.Canvas.Font.Style := [fsBold];
  TitleW := goverlayform.FArgsPaintBox.Canvas.TextWidth('Pre-Launch Commands');
  if TitleW <= 0 then TitleW := Length('Pre-Launch Commands') * 8;
  HelpX := 4 + 12 + TitleW + 14;
  HelpY := -goverlayform.FArgsScrollPos + 10 + 34 + 10 + 8 + 8;
  goverlayform.ArgsMD3MouseMove(goverlayform.FArgsPaintBox, [], HelpX, HelpY);
  AssertTrue('Hovering Pre-Launch ? icon enables ShowHint', goverlayform.FArgsPaintBox.ShowHint);
  AssertTrue('Pre-Launch ? icon hint explains /bin/sh pre-launch behavior',
             Pos('/bin/sh', goverlayform.FArgsPaintBox.Hint) > 0);
  goverlayform.ArgsMD3MouseLeave(goverlayform.FArgsPaintBox);

  // 5. Switch to Per-Game profile (legacy) and verify inheritance + deletion guard
  goverlayform.FRuntimeProfile := False;
  goverlayform.FActiveGameName := 'TestGameWrappersHooks';
  try
    goverlayform.LoadTweaksFromFGMod;
    PrimeRow := FindCatItem(TWEAK_CAT_WRAPPERS, 'prime-run');
    CustomWrapRow := FindCatItem(TWEAK_CAT_WRAPPERS, 'custom-wrap --mode=fast');
    PreRow := FindCatItem(TWEAK_CAT_PRELAUNCH, 'echo custom-pre=1');
    PostRow := FindCatItem(TWEAK_CAT_POSTLAUNCH, 'echo custom-post=0');

    AssertTrue('Predefined wrapper present in game profile', PrimeRow >= 0);
    AssertEquals('Predefined wrapper defaults OFF in game profile', '0', goverlayform.FTweaksGrid.Cells[0, PrimeRow]);
    AssertTrue('Global custom wrapper inherited in game profile', CustomWrapRow >= 0);
    AssertEquals('Global custom wrapper defaults OFF in game profile', '0', goverlayform.FTweaksGrid.Cells[0, CustomWrapRow]);
    AssertEquals('Global custom wrapper origin is Global', 'Global', goverlayform.FTweaksGrid.Cells[3, CustomWrapRow]);
    AssertTrue('Global custom PreLaunch inherited OFF', (PreRow >= 0) and (goverlayform.FTweaksGrid.Cells[0, PreRow] = '0') and (goverlayform.FTweaksGrid.Cells[3, PreRow] = 'Global'));
    AssertTrue('Global custom PostLaunch inherited OFF', (PostRow >= 0) and (goverlayform.FTweaksGrid.Cells[0, PostRow] = '0') and (goverlayform.FTweaksGrid.Cells[3, PostRow] = 'Global'));

    // Deletion guard for Global wrapper in game profile
    goverlayform.FTweaksGrid.Row := CustomWrapRow;
    goverlayform.CustomEnvRemoveClick(nil);
    AssertTrue('Inherited global wrapper cannot be deleted from game profile',
               FindCatItem(TWEAK_CAT_WRAPPERS, 'custom-wrap --mode=fast') >= 0);

    // Enable PreLaunch and add game-local wrapper
    goverlayform.FTweaksGrid.Cells[0, PreRow] := '1';
    Row := goverlayform.FTweaksGrid.RowCount;
    goverlayform.FTweaksGrid.RowCount := Row + 1;
    goverlayform.FTweaksGrid.Cells[0, Row] := '1';
    goverlayform.FTweaksGrid.Cells[1, Row] := TweakCategoryName(TWEAK_CAT_WRAPPERS);
    goverlayform.FTweaksGrid.Cells[2, Row] := 'local-wrap --a=b';
    goverlayform.FTweaksGrid.Cells[3, Row] := 'Local';
    goverlayform.ArgsMD3Paint(goverlayform.FArgsPaintBox);

    goverlayform.SaveTweaksConfig;
    GameConf := goverlayform.GetGameConfigDir('TestGameWrappersHooks') + 'bgmod.conf';
    RawSec := TStringList.Create;
    try
      ReadRawConfigSection(GameConf, 'Wrappers', RawSec);
      AssertEquals('Game [Wrappers] has local-wrap', 'local-wrap --a=b=1', Trim(RawSec.Text));
      RawSec.Clear;
      ReadRawConfigSection(GameConf, 'CustomWrappers', RawSec);
      AssertEquals('Game config must NOT create [CustomWrappers]', 0, RawSec.Count);
      RawSec.Clear;
      ReadRawConfigSection(GameConf, 'PreLaunch', RawSec);
      AssertEquals('Game [PreLaunch] has enabled inherited hook', 'echo custom-pre=1=1', Trim(RawSec.Text));
    finally
      RawSec.Free;
    end;
  finally
    goverlayform.FRuntimeProfile := True;
    goverlayform.FActiveGameName := '';
    goverlayform.LoadTweaksFromFGMod;
  end;
end;

procedure TGoverlayGuiTests.TestTweaksInlineEditCopyAndGlobalFork;
var
  GlobalConf, GameConf, ErrMsg: string;
  Helper: TTweaksMD3Helper;
  PreRow1, PreRow2, ArgRow, VarRow, ForkRow, KdeRow, RtasY, VarY: Integer;
  CardLeft, CardRight, InnerLeft, InnerRight, InnerW, ColGap, ColW: Integer;
  YPos, ItemTopY, i, CatIdx, ItemCount, Rows, CardH, BannerH, CatItemCount, Col, RowIdxCalc: Integer;
  Is2Col: Boolean;
  ItemR, CopyR, EditR, UpR, DownR: TRect;
  DummyRight, ClickX, ClickY: Integer;
  RawSec: TStringList;

  procedure EnableTweaksMaster;
  begin
    if Assigned(goverlayform.FTweaksMasterToggle) and (not goverlayform.FTweaksMasterToggle.Checked) then
      goverlayform.FTweaksMasterToggle.Checked := True;
  end;

  function FindCatItem(ACategory: Integer; const ACmd: string): Integer;
  var
    r: Integer;
  begin
    Result := -1;
    for r := 1 + TWEAK_ROW_COUNT to goverlayform.FTweaksGrid.RowCount - 1 do
    begin
      if (goverlayform.FTweaksGrid.Cells[1, r] = TweakCategoryName(ACategory)) and
         SameText(goverlayform.FTweaksGrid.Cells[2, r], ACmd) then
        Exit(r);
    end;
  end;

  function AddGridRow(ACategory: Integer; const AVal, AOrigin, AEnabled: string): Integer;
  begin
    Result := goverlayform.FTweaksGrid.RowCount;
    goverlayform.FTweaksGrid.RowCount := Result + 1;
    goverlayform.FTweaksGrid.Cells[0, Result] := AEnabled;
    goverlayform.FTweaksGrid.Cells[1, Result] := TweakCategoryName(ACategory);
    goverlayform.FTweaksGrid.Cells[2, Result] := AVal;
    goverlayform.FTweaksGrid.Cells[3, Result] := AOrigin;
  end;

begin
  NavigateTweaksTab;
  Helper := TTweaksMD3Helper(goverlayform.FTweaksHelper);
  goverlayform.FActiveGameName := '';
  GlobalConf := goverlayform.GetGameConfigDir('') + 'bgmod.conf';
  if FileExists(GlobalConf) then DeleteFile(GlobalConf);

  try
    goverlayform.LoadTweaksFromFGMod;
    EnableTweaksMaster;
    // 1. Seed Global entries across PreLaunch, Custom Arguments, and Custom Variables
    PreRow1 := AddGridRow(TWEAK_CAT_PRELAUNCH, 'nvibrant 0 360', 'Global', '1');
    PreRow2 := AddGridRow(TWEAK_CAT_PRELAUNCH, 'echo second', 'Global', '0');
    ArgRow  := AddGridRow(TWEAK_CAT_ARGS, '-oldarg', 'Global', '1');
    VarRow  := AddGridRow(TWEAK_CAT_CUSTOM, 'FOO=1', 'Global', '1');
    goverlayform.SaveTweaksConfig;

    // 2. Test validation & no-op guards
    AssertFalse('Empty edit is a no-op', Helper.ApplyEditAtRow(PreRow1, TWEAK_CAT_PRELAUNCH, '   ', ErrMsg));
    AssertEquals('Empty edit produces no error', '', ErrMsg);
    AssertFalse('Unchanged edit is a no-op', Helper.ApplyEditAtRow(PreRow1, TWEAK_CAT_PRELAUNCH, 'nvibrant 0 360', ErrMsg));
    AssertEquals('Unchanged edit produces no error', '', ErrMsg);
    AssertFalse('Invalid arg without -/+ prefix is rejected', Helper.ApplyEditAtRow(ArgRow, TWEAK_CAT_ARGS, 'nodash', ErrMsg));
    AssertTrue('Invalid arg sets error message', ErrMsg <> '');
    AssertFalse('Duplicate PreLaunch entry is rejected', Helper.ApplyEditAtRow(PreRow1, TWEAK_CAT_PRELAUNCH, 'echo second', ErrMsg));
    AssertTrue('Duplicate entry sets error message', ErrMsg <> '');
    AssertFalse('Duplicate against predefined arg is rejected', Helper.ApplyEditAtRow(ArgRow, TWEAK_CAT_ARGS, '-novid', ErrMsg));
    AssertTrue('Predefined duplicate sets error message', ErrMsg <> '');

    // 3. Test in-place edits preserving order & toggle state
    AssertTrue('In-place PreLaunch edit succeeds', Helper.ApplyEditAtRow(PreRow1, TWEAK_CAT_PRELAUNCH, 'nvibrant 0 300', ErrMsg));
    AssertTrue('In-place disabled PreLaunch edit succeeds', Helper.ApplyEditAtRow(PreRow2, TWEAK_CAT_PRELAUNCH, 'echo second-edited', ErrMsg));
    AssertTrue('In-place Custom Arg edit succeeds', Helper.ApplyEditAtRow(ArgRow, TWEAK_CAT_ARGS, '-newarg', ErrMsg));
    goverlayform.SaveTweaksConfig;
    goverlayform.LoadTweaksFromFGMod;
    EnableTweaksMaster;
    PreRow1 := FindCatItem(TWEAK_CAT_PRELAUNCH, 'nvibrant 0 300');
    PreRow2 := FindCatItem(TWEAK_CAT_PRELAUNCH, 'echo second-edited');
    ArgRow  := FindCatItem(TWEAK_CAT_ARGS, '-newarg');
    AssertTrue('Edited PreLaunch 1 reloaded', PreRow1 >= 0);
    AssertTrue('Edited PreLaunch 2 reloaded', PreRow2 >= 0);
    AssertTrue('PreLaunch order preserved after in-place edit', PreRow1 < PreRow2);
    AssertEquals('Edited PreLaunch 1 preserved ON state', '1', goverlayform.FTweaksGrid.Cells[0, PreRow1]);
    AssertEquals('Edited PreLaunch 2 preserved OFF state', '0', goverlayform.FTweaksGrid.Cells[0, PreRow2]);
    AssertTrue('Edited Custom Arg reloaded', ArgRow >= 0);

    // 4. Switch to Per-Game profile and test Global -> Local fork (PreLaunch + same-key Custom Variable)
    goverlayform.FRuntimeProfile := False;
    goverlayform.FActiveGameName := 'TestGameInlineEditFork';
    GameConf := goverlayform.GetGameConfigDir('TestGameInlineEditFork') + 'bgmod.conf';
    if FileExists(GameConf) then DeleteFile(GameConf);

    goverlayform.LoadTweaksFromFGMod;

    EnableTweaksMaster;
    PreRow1 := FindCatItem(TWEAK_CAT_PRELAUNCH, 'nvibrant 0 300');
    VarRow  := FindCatItem(TWEAK_CAT_CUSTOM, 'FOO=1');
    AssertTrue('Global PreLaunch inherited in game profile', PreRow1 >= 0);
    AssertEquals('Global PreLaunch origin is Global', 'Global', goverlayform.FTweaksGrid.Cells[3, PreRow1]);
    AssertTrue('Global Custom Var inherited in game profile', VarRow >= 0);
    AssertEquals('Global Custom Var origin is Global', 'Global', goverlayform.FTweaksGrid.Cells[3, VarRow]);

    // Enable Global entries first, then fork them to verify Global gets disabled ('0') and Local inserted at +1 ('1')
    goverlayform.FTweaksGrid.Cells[0, PreRow1] := '1';
    AssertTrue('Forking Global PreLaunch succeeds', Helper.ApplyEditAtRow(PreRow1, TWEAK_CAT_PRELAUNCH, 'nvibrant 0 240', ErrMsg));
    AssertEquals('Original Global PreLaunch disabled after fork', '0', goverlayform.FTweaksGrid.Cells[0, PreRow1]);
    AssertEquals('Forked Local PreLaunch inserted adjacent at k+1', 'nvibrant 0 240', goverlayform.FTweaksGrid.Cells[2, PreRow1 + 1]);
    AssertEquals('Forked Local PreLaunch enabled', '1', goverlayform.FTweaksGrid.Cells[0, PreRow1 + 1]);
    AssertEquals('Forked Local PreLaunch origin is Local', 'Local', goverlayform.FTweaksGrid.Cells[3, PreRow1 + 1]);

    // Edit the Local entry in-place (must NOT fork again)
    ForkRow := PreRow1 + 1;
    AssertTrue('Editing Local PreLaunch in-place succeeds', Helper.ApplyEditAtRow(ForkRow, TWEAK_CAT_PRELAUNCH, 'nvibrant 0 200', ErrMsg));
    AssertEquals('Local PreLaunch updated in-place', 'nvibrant 0 200', goverlayform.FTweaksGrid.Cells[2, ForkRow]);
    AssertEquals('Local PreLaunch origin remains Local', 'Local', goverlayform.FTweaksGrid.Cells[3, ForkRow]);

    // Fork Global Custom Variable FOO=1 -> FOO=2 (same key, different value)
    VarRow := FindCatItem(TWEAK_CAT_CUSTOM, 'FOO=1');
    goverlayform.FTweaksGrid.Cells[0, VarRow] := '1';
    AssertTrue('Forking Global Custom Var succeeds', Helper.ApplyEditAtRow(VarRow, TWEAK_CAT_CUSTOM, 'FOO=2', ErrMsg));
    goverlayform.SaveTweaksConfig;

    // Verify Global bgmod.conf remained untouched
    RawSec := TStringList.Create;
    try
      ReadRawConfigSection(GlobalConf, 'PreLaunch', RawSec);
      AssertEquals('Global [PreLaunch] still has nvibrant 0 300=1', 'nvibrant 0 300=1', Trim(RawSec.Text));
    finally
      RawSec.Free;
    end;

    // Reload game profile and verify BOTH FOO=1 (Global, OFF) and FOO=2 (Local, ON) survive
    goverlayform.LoadTweaksFromFGMod;
    EnableTweaksMaster;
    AssertTrue('Forked PreLaunch reloaded in game profile', FindCatItem(TWEAK_CAT_PRELAUNCH, 'nvibrant 0 200') >= 0);
    VarRow := FindCatItem(TWEAK_CAT_CUSTOM, 'FOO=1');
    ForkRow := FindCatItem(TWEAK_CAT_CUSTOM, 'FOO=2');
    AssertTrue('Global FOO=1 remains visible in game profile', VarRow >= 0);
    AssertEquals('Global FOO=1 is OFF after override', '0', goverlayform.FTweaksGrid.Cells[0, VarRow]);
    AssertTrue('Forked Local FOO=2 remains visible after reload', ForkRow >= 0);
    AssertEquals('Forked Local FOO=2 is ON after reload', '1', goverlayform.FTweaksGrid.Cells[0, ForkRow]);
    AssertEquals('Forked Local FOO=2 has Local origin', 'Local', goverlayform.FTweaksGrid.Cells[3, ForkRow]);

    // 5. Test inline Copy & Hover alignment on Launch options (custom PreLaunch + predefined Wrapper)
    goverlayform.goverlayPageControl.ActivePage := goverlayform.launchArgsTabSheet;
    goverlayform.FArgsScrollPos := 0;
    goverlayform.ArgsMD3Paint(goverlayform.FArgsPaintBox);

    CardLeft := 4;
    CardRight := goverlayform.FArgsPaintBox.Width - 4;
    InnerLeft := CardLeft + 8;
    InnerRight := CardRight - 8;

    // PreLaunch Card starts after top banner (10 + 34 + 10 = 54) + header (32) = 86.
    // After reload, active entry nvibrant 0 200 (Local, ON) is row 0; inactive catalog nvibrant 0 300 (Global, OFF) is row 1
    YPos := 10 + 34 + 10 + 32;
    ItemR := Rect(InnerLeft, YPos, InnerRight, YPos + 50);
    GetItemActionRects(ItemR, True, True, True, CopyR, EditR, UpR, DownR, DummyRight);
    ClickX := (CopyR.Left + CopyR.Right) div 2;
    ClickY := (CopyR.Top + CopyR.Bottom) div 2;
    Clipbrd.Clipboard.AsText := '';
    goverlayform.ArgsMD3MouseDown(goverlayform.FArgsPaintBox, mbLeft, [], ClickX, ClickY);
    AssertEquals('Copy button copies PreLaunch command', 'nvibrant 0 200', Clipbrd.Clipboard.AsText);
    AssertEquals('Copy does not toggle PreLaunch entry', '1', goverlayform.FTweaksGrid.Cells[0, FindCatItem(TWEAK_CAT_PRELAUNCH, 'nvibrant 0 200')]);
    AssertTrue('Copied feedback state set for Launch options row', (goverlayform.FTweaksCopiedRowIdx >= 0) and goverlayform.FTweaksCopiedIsArgs);

    // Predefined wrapper (kde-inhibit) copy on hover
    KdeRow := FindCatItem(TWEAK_CAT_WRAPPERS, 'kde-inhibit --notifications --colorCorrect --screenSaver');
    AssertTrue('kde-inhibit wrapper present', KdeRow >= 0);
    // Calculate Y of kde-inhibit in Wrapper Commands card (after PreLaunch card: 3 PreLaunch items)
    YPos := 10 + 34 + 10 + (32 + 3 * 50 + 8) + 10 + 32;
    RowIdxCalc := 0;
    for i := 1 + TWEAK_ROW_COUNT to goverlayform.FTweaksGrid.RowCount - 1 do
    begin
      if goverlayform.FTweaksGrid.Cells[1, i] <> TweakCategoryName(TWEAK_CAT_WRAPPERS) then Continue;
      if i = KdeRow then Break;
      Inc(RowIdxCalc);
    end;
    ItemR := Rect(InnerLeft, YPos + RowIdxCalc * 50, InnerRight, YPos + (RowIdxCalc + 1) * 50);
    GetItemActionRects(ItemR, True, True, False, CopyR, EditR, UpR, DownR, DummyRight);
    ClickX := (CopyR.Left + CopyR.Right) div 2;
    ClickY := (CopyR.Top + CopyR.Bottom) div 2;
    goverlayform.ArgsMD3MouseMove(goverlayform.FArgsPaintBox, [], ClickX, ClickY);
    AssertEquals('Hovering predefined wrapper Copy shows tooltip', 'Copy to clipboard', goverlayform.FArgsPaintBox.Hint);
    goverlayform.ArgsMD3MouseDown(goverlayform.FArgsPaintBox, mbLeft, [], ClickX, ClickY);
    AssertEquals('Predefined wrapper copied on click', 'kde-inhibit --notifications --colorCorrect --screenSaver', Clipbrd.Clipboard.AsText);
    AssertEquals('Predefined wrapper toggle unchanged after Copy', '0', goverlayform.FTweaksGrid.Cells[0, KdeRow]);

    // 6. Test EnvVars Custom Variables hover alignment (with PreLaunch/Args rows in FTweaksGrid) + Copy
    goverlayform.goverlayPageControl.ActivePage := goverlayform.tweaksTabSheet;
    goverlayform.FTweaksScrollPos := 0;
    goverlayform.TweaksMD3Paint(goverlayform.FTweaksPaintBox);

    CardLeft := 4;
    CardRight := goverlayform.FTweaksPaintBox.Width - 4;
    InnerLeft := CardLeft + 8;
    InnerRight := CardRight - 8;
    InnerW := InnerRight - InnerLeft;
    ColGap := 8;
    ColW := (InnerW - ColGap) div 2;
    Is2Col := goverlayform.FTweaksPaintBox.Width >= 700;

    YPos := 10;
    for CatIdx := 0 to 5 do
    begin
      ItemCount := 0;
      for i := 0 to TWEAK_ROW_COUNT - 1 do
        if (TWEAK_ROWS[i].Category = CatIdx) and (not TWEAK_ROWS[i].Hidden) then Inc(ItemCount);
      if ItemCount = 0 then Continue;
      BannerH := 0;
      if CatIdx = TWEAK_CAT_EXPERIMENTAL then BannerH := 34 + 8;
      if Is2Col then Rows := (ItemCount + 1) div 2 else Rows := ItemCount;
      CardH := 32 + BannerH + (Rows * 50) + 8;
      Inc(YPos, CardH + 10);
    end;
    Inc(YPos, 34 + 10); // Info banner before Custom Variables

    // Custom Variables row 0 is FOO=1
    if Is2Col then
      ItemR := Rect(InnerLeft, YPos + 32, InnerLeft + ColW, YPos + 32 + 50)
    else
      ItemR := Rect(InnerLeft, YPos + 32, InnerRight, YPos + 32 + 50);
    GetItemActionRects(ItemR, False, True, True, CopyR, EditR, UpR, DownR, DummyRight);
    ClickX := (CopyR.Left + CopyR.Right) div 2;
    ClickY := (CopyR.Top + CopyR.Bottom) div 2;
    goverlayform.TweaksMD3MouseMove(goverlayform.FTweaksPaintBox, [], ClickX, ClickY);
    AssertTrue('Custom Variables hover index aligned despite Launch options rows', goverlayform.FTweaksHoverIdx >= 0);
    AssertEquals('Custom Variables Copy button shows tooltip', 'Copy to clipboard', goverlayform.FTweaksPaintBox.Hint);
    goverlayform.TweaksMD3MouseDown(goverlayform.FTweaksPaintBox, mbLeft, [], ClickX, ClickY);
    AssertEquals('Custom Variable copied to clipboard', 'FOO=1', Clipbrd.Clipboard.AsText);
    AssertEquals('Custom Variable toggle unchanged after Copy', '0', goverlayform.FTweaksGrid.Cells[0, FindCatItem(TWEAK_CAT_CUSTOM, 'FOO=1')]);
  finally
    Helper.ClearCopiedFeedback;
    goverlayform.FRuntimeProfile := True;
    goverlayform.FActiveGameName := '';
    goverlayform.LoadTweaksFromFGMod;
    EnableTweaksMaster;
  end;
end;

procedure TGoverlayGuiTests.TestLsfgAndMakoPerGameExeAutoDetection;
var
  Helper: TLosslessScalingTabHelper;
  DummyDll, DummyLsfgDll, OutDir, ConfPath, TomlPath, LegacyPath: string;
  WinGameDir, UeGameDir, LinuxGameDir, AppImgPath, ElfHeader: string;
  OldGameName, OldGamePath, OldDllText: string;
  OldRuntimeProfile: Boolean;
  OldMethod: TInterpolationMethod;
  OldMult: Integer;
  Ini: TIniFile;
  SL: TStringList;

  procedure WriteFileBytes(const APath, AContent: string; AExec: Boolean = False);
  var
    FS: TFileStream;
  begin
    ForceDirectories(ExtractFileDir(APath));
    FS := TFileStream.Create(APath, fmCreate);
    try
      if Length(AContent) > 0 then
        FS.WriteBuffer(AContent[1], Length(AContent));
    finally
      FS.Free;
    end;
    if AExec then
      fpChmod(APath, &755);
  end;

  function ReadAllText(const APath: string): string;
  begin
    SL.Clear;
    SL.LoadFromFile(APath);
    Result := SL.Text;
  end;

begin
  Helper := TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper);
  AssertTrue('Lossless helper is assigned', Assigned(Helper));

  OldGameName := goverlayform.FActiveGameName;
  OldGamePath := goverlayform.FActiveGamePath;
  OldRuntimeProfile := goverlayform.FRuntimeProfile;
  OldDllText := Helper.DllPathEdit.Text;
  OldMethod := Helper.GetInterpolationMethod;
  OldMult := Helper.MultiplierTrackBar.Position;

  SL := TStringList.Create;
  try
    DummyDll := IsolatedHome + '/.local/share/goverlay/exe_det_Lossless.dll';
    DummyLsfgDll := IsolatedHome + '/.local/share/goverlay/exe_det_lsfg-vk.dll';
    WriteFileBytes(DummyDll, 'MZ');
    WriteFileBytes(DummyLsfgDll, 'MZ');

    Helper.MultiplierTrackBar.Position := 2;
    goverlayform.FRuntimeProfile := False;

    // 1. Windows folder name mismatch (My Cool Game -> real_game.exe, ignoring unins000.exe)
    WinGameDir := IsolatedHome + '/games_det/My Cool Game';
    WriteFileBytes(WinGameDir + '/real_game.exe', 'MZ' + StringOfChar(#0, 512));
    WriteFileBytes(WinGameDir + '/unins000.exe', 'MZ' + StringOfChar(#0, 2048));

    goverlayform.FActiveGameName := 'My Cool Game';
    goverlayform.FActiveGamePath := WinGameDir;
    OutDir := goverlayform.GetGameConfigDir('My Cool Game');
    if DirectoryExists(OutDir) then
    begin
      if FileExists(OutDir + 'bgmod.conf') then DeleteFile(OutDir + 'bgmod.conf');
      if FileExists(OutDir + 'conf.toml') then DeleteFile(OutDir + 'conf.toml');
      if FileExists(OutDir + 'lsfg.toml') then DeleteFile(OutDir + 'lsfg.toml');
    end;

    // 1a. lsfg-vk
    Helper.DllPathEdit.Text := DummyLsfgDll;
    TomlPath := Helper.WriteLsfgTomlConfig(OutDir);
    LegacyPath := OutDir + 'lsfg.toml';
    AssertTrue('lsfg-vk conf.toml created', FileExists(TomlPath));
    AssertTrue('lsfg-vk conf.toml active_in includes real_game.exe',
      Pos('"real_game.exe"', ReadAllText(TomlPath)) > 0);
    AssertTrue('lsfg-vk conf.toml active_in includes wine64-preloader',
      Pos('"wine64-preloader"', ReadAllText(TomlPath)) > 0);
    AssertEquals('lsfg-vk conf.toml does NOT use folder name My Cool Game',
      0, Pos('"My Cool Game"', ReadAllText(TomlPath)));
    AssertTrue('lsfg-vk lsfg.toml uses exe = "real_game.exe"',
      Pos('exe = "real_game.exe"', ReadAllText(LegacyPath)) > 0);

    // GUI detection must NOT write TARGET_EXE to bgmod.conf
    ConfPath := OutDir + 'bgmod.conf';
    if FileExists(ConfPath) then
    begin
      Ini := TIniFile.Create(ConfPath);
      try
        AssertEquals('GUI detection does not write TARGET_EXE to bgmod.conf',
          '', Ini.ReadString('Config', 'TARGET_EXE', ''));
      finally
        Ini.Free;
      end;
    end;

    // 1b. MAKO
    Helper.DllPathEdit.Text := DummyDll;
    TomlPath := Helper.WriteMakoTomlConfig(OutDir);
    AssertTrue('MAKO conf.toml created', FileExists(TomlPath));
    AssertTrue('MAKO conf.toml active_in includes real_game.exe',
      Pos('"real_game.exe"', ReadAllText(TomlPath)) > 0);
    AssertTrue('MAKO lsfg.toml uses exe = "real_game.exe"',
      Pos('exe = "real_game.exe"', ReadAllText(LegacyPath)) > 0);

    // 2. Unreal Engine subfolder (prefers *-Win64-Shipping.exe over root bootstrapper)
    UeGameDir := IsolatedHome + '/games_det/My UE Game';
    ForceDirectories(UeGameDir + '/Engine/Binaries');
    WriteFileBytes(UeGameDir + '/MyProj.exe', 'MZ' + StringOfChar(#0, 512));
    WriteFileBytes(UeGameDir + '/MyProj/Binaries/Win64/MyProj-Win64-Shipping.exe', 'MZ' + StringOfChar(#0, 512));
    goverlayform.FActiveGameName := 'My UE Game';
    goverlayform.FActiveGamePath := UeGameDir;
    OutDir := goverlayform.GetGameConfigDir('My UE Game');
    AssertEquals('Unreal game resolves to MyProj-Win64-Shipping.exe',
      'MyProj-Win64-Shipping.exe', Helper.ResolveActiveGameExeName(OutDir));

    // 3. Cached Windows TARGET_EXE in bgmod.conf must be honored (not discarded by <> '.exe')
    ForceDirectories(OutDir);
    Ini := TIniFile.Create(OutDir + 'bgmod.conf');
    try
      Ini.WriteString('Config', 'TARGET_EXE', 'GameDX12.exe');
    finally
      Ini.Free;
    end;
    Helper.DllPathEdit.Text := DummyLsfgDll;
    TomlPath := Helper.WriteLsfgTomlConfig(OutDir);
    AssertTrue('Cached Windows TARGET_EXE GameDX12.exe preserved in lsfg-vk conf.toml',
      Pos('"GameDX12.exe"', ReadAllText(TomlPath)) > 0);
    AssertTrue('Cached Windows TARGET_EXE GameDX12.exe preserved in lsfg.toml',
      Pos('exe = "GameDX12.exe"', ReadAllText(OutDir + 'lsfg.toml')) > 0);

    // 4. Native Linux ELF, AppImage, and empty-path fallback
    ElfHeader := #127'ELF' + StringOfChar(#0, 32);
    LinuxGameDir := IsolatedHome + '/games_det/Native Folder';
    WriteFileBytes(LinuxGameDir + '/my_native.x86_64', ElfHeader + StringOfChar(#0, 64), True);
    goverlayform.FActiveGameName := 'Native Folder';
    goverlayform.FActiveGamePath := LinuxGameDir;
    OutDir := goverlayform.GetGameConfigDir('Native Folder');
    TomlPath := Helper.WriteLsfgTomlConfig(OutDir);
    AssertTrue('Native ELF active_in includes my_native.x86_64',
      Pos('"my_native.x86_64"', ReadAllText(TomlPath)) > 0);
    AssertEquals('Native ELF active_in omits wine64-preloader',
      0, Pos('"wine64-preloader"', ReadAllText(TomlPath)));

    AppImgPath := IsolatedHome + '/games_det/CoolGame.AppImage';
    WriteFileBytes(AppImgPath, ElfHeader, True);
    goverlayform.FActiveGameName := 'CoolGame';
    goverlayform.FActiveGamePath := AppImgPath;
    OutDir := goverlayform.GetGameConfigDir('CoolGame');
    AssertEquals('AppImage resolves to CoolGame.AppImage',
      'CoolGame.AppImage', Helper.ResolveActiveGameExeName(OutDir));

    goverlayform.FActiveGameName := 'FallbackTitle';
    goverlayform.FActiveGamePath := '';
    OutDir := goverlayform.GetGameConfigDir('FallbackTitle');
    AssertEquals('Empty path with no TARGET_EXE falls back to FActiveGameName',
      'FallbackTitle', Helper.ResolveActiveGameExeName(OutDir));
  finally
    SL.Free;
    goverlayform.FActiveGameName := OldGameName;
    goverlayform.FActiveGamePath := OldGamePath;
    goverlayform.FRuntimeProfile := OldRuntimeProfile;
    Helper.DllPathEdit.Text := OldDllText;
    Helper.MultiplierTrackBar.Position := OldMult;
    Helper.SetInterpolationMethod(OldMethod);
  end;
end;

procedure TGoverlayGuiTests.TestGameCardActionButtonAndRightClick;
var
  SteamAppsDir, NonSteamDir, NonSteamFile, ConfDir: string;
  SteamCacheDir, NonSteamCacheDir: string;
  Lines, M: TStringList;
  GamesHelper: TGamesTabHelper;
  Bmp: TBitmap;
  i: Integer;
  Card, SteamCard, NonSteamCard: TPanel;
  ActionBtn: TControl;

  procedure CreateDummyCover(const APath: string);
  begin
    ForceDirectories(ExtractFilePath(APath));
    Bmp := TBitmap.Create;
    try
      Bmp.SetSize(16, 16);
      Bmp.Canvas.Brush.Color := clBlack;
      Bmp.Canvas.FillRect(Rect(0, 0, 16, 16));
      Bmp.SaveToFile(APath);
    finally
      Bmp.Free;
    end;
  end;

  function FindActionBtn(ACard: TPanel): TControl;
  var
    k: Integer;
  begin
    Result := nil;
    for k := 0 to ACard.ControlCount - 1 do
      if ACard.Controls[k].Tag = 9990 then
      begin
        Result := ACard.Controls[k];
        Exit;
      end;
  end;

begin
  SteamAppsDir := IsolatedHome + '/.local/share/Steam/steamapps';
  NonSteamDir := IsolatedHome + '/MockRightClickNonSteam';
  ConfDir := IncludeTrailingPathDelimiter(TConfigManager.GetGoverlayFolder);
  NonSteamFile := ConfDir + 'nonsteam_folders.txt';
  SteamCacheDir := IsolatedHome + '/.cache/goverlay/covers/';
  NonSteamCacheDir := IsolatedHome + '/.cache/goverlay/nonsteam_covers/';

  ForceDirectories(SteamAppsDir);
  ForceDirectories(NonSteamDir + '/Ark/Content/Paks');
  ForceDirectories(NonSteamDir + '/Ark/Game/Binaries/Win64');
  ForceDirectories(ConfDir);

  Lines := TStringList.Create;
  try
    Lines.Add('dummy');
    Lines.SaveToFile(NonSteamDir + '/Ark/Ark.exe');
    Lines.SaveToFile(NonSteamDir + '/Ark/Content/Paks/dummy.pak');
    Lines.Clear;
    Lines.Add(NonSteamDir);
    Lines.SaveToFile(NonSteamFile);
  finally
    Lines.Free;
  end;

  M := TStringList.Create;
  try
    M.Add('"AppState"');
    M.Add('{');
    M.Add('  "appid" "620"');
    M.Add('  "name" "Portal 2"');
    M.Add('  "installdir" "Portal 2"');
    M.Add('}');
    M.SaveToFile(SteamAppsDir + '/appmanifest_620.acf');
  finally
    M.Free;
  end;

  CreateDummyCover(SteamCacheDir + '620.jpg');
  CreateDummyCover(NonSteamCacheDir + SanitizeFileName('Ark') + '.jpg');

  GamesHelper := TGamesTabHelper(goverlayform.FGamesHelper);
  try
    GamesHelper.RefreshGameCards;

    SteamCard := nil;
    NonSteamCard := nil;
    for i := 0 to goverlayform.FCardPanels.Count - 1 do
    begin
      Card := TPanel(goverlayform.FCardPanels[i]);
      if (Card.Hint <> '') and (Card.Hint[1] = '(') then
        SteamCard := Card
      else if (Card.Hint <> '') and (Card.Hint[1] <> '(') then
        NonSteamCard := Card;
    end;

    AssertNotNull('Steam card was created', SteamCard);
    AssertNotNull('Non-Steam card was created', NonSteamCard);

    ActionBtn := FindActionBtn(SteamCard);
    AssertNotNull('Steam card has three-dot action button (Tag = 9990)', ActionBtn);
    AssertTrue('Steam action button is TImage', ActionBtn is TImage);
    AssertTrue('Steam action button has OnClick handler', Assigned(TImage(ActionBtn).OnClick));
    AssertTrue('Steam action button has OnMouseUp handler', Assigned(TImage(ActionBtn).OnMouseUp));

    ActionBtn := FindActionBtn(NonSteamCard);
    AssertNotNull('Non-Steam card has three-dot action button (Tag = 9990)', ActionBtn);
    AssertTrue('Non-Steam action button is TImage', ActionBtn is TImage);
    AssertTrue('Non-Steam action button has OnClick handler', Assigned(TImage(ActionBtn).OnClick));
    AssertTrue('Non-Steam action button has OnMouseUp handler', Assigned(TImage(ActionBtn).OnMouseUp));

    goverlayform.FRightClickedCard := nil;
    GamesHelper.GameCardMouseUp(SteamCard, mbRight, [], 10, 10);
    AssertSame('Right-click sets FRightClickedCard to Steam card', SteamCard, goverlayform.FRightClickedCard);
    AssertTrue('Open Prefix menu item is visible for Steam card', goverlayform.FOpenPrefixMenuItem.Visible);

    GamesHelper.GameCardMouseUp(NonSteamCard, mbRight, [], 10, 10);
    AssertSame('Right-click sets FRightClickedCard to Non-Steam card', NonSteamCard, goverlayform.FRightClickedCard);
    AssertFalse('Open Prefix menu item is hidden for Non-Steam card', goverlayform.FOpenPrefixMenuItem.Visible);
    AssertFalse('Uninstall menu item is hidden for clean Non-Steam card', goverlayform.FUninstallMenuItem.Visible);

    // Seed nested depth-3 mod marker, invalidate cache, and verify detection
    Lines := TStringList.Create;
    try
      Lines.Add('marker');
      Lines.SaveToFile(NonSteamDir + '/Ark/Game/Binaries/Win64/OptiScaler.dll');
    finally
      Lines.Free;
    end;
    GamesHelper.InvalidateModMarkerCache(NonSteamDir + '/Ark');
    GamesHelper.GameCardMouseUp(NonSteamCard, mbRight, [], 10, 10);
    AssertTrue('Uninstall menu item is visible when depth-3 mod marker exists', goverlayform.FUninstallMenuItem.Visible);

    // Delete marker, invalidate cache, and verify menu updates back to hidden
    DeleteFile(NonSteamDir + '/Ark/Game/Binaries/Win64/OptiScaler.dll');
    GamesHelper.InvalidateModMarkerCache(NonSteamDir + '/Ark');
    GamesHelper.GameCardMouseUp(NonSteamCard, mbRight, [], 10, 10);
    AssertFalse('Uninstall menu item hides again after marker removal and cache invalidation', goverlayform.FUninstallMenuItem.Visible);
  finally
    goverlayform.FRightClickedCard := nil;
    if FileExists(NonSteamFile) then DeleteFile(NonSteamFile);
    if DirectoryExists(NonSteamDir) then DeleteDirectory(NonSteamDir, False);
    if DirectoryExists(SteamAppsDir) then DeleteDirectory(SteamAppsDir, False);
    if DirectoryExists(SteamCacheDir) then DeleteDirectory(SteamCacheDir, False);
    if DirectoryExists(NonSteamCacheDir) then DeleteDirectory(NonSteamCacheDir, False);
    GamesHelper.RefreshGameCards;
  end;
end;

procedure TGoverlayGuiTests.TestSteamNonSteamShortcutsCardAndIndex;
var
  GamesHelper: TGamesTabHelper;
  UserCfgDir, VdfPath, ExeDir, IndexPath: string;
  HeroicDir, HeroicJsonPath: string;
  FS: TFileStream;
  Lines: TStringList;
  FoundCard: Boolean;
  i, CardCount, IndexCount, GameKeyCount: Integer;
  Parts: TStringArray;
  GameKey, EntrySource: string;

  procedure WriteByte(B: Byte);
  begin
    FS.WriteBuffer(B, 1);
  end;

  procedure WriteCStr(const S: string);
  begin
    if Length(S) > 0 then
      FS.WriteBuffer(S[1], Length(S));
    WriteByte(0);
  end;

  procedure WriteU32(V: UInt32);
  var
    Buf: array[0..3] of Byte;
  begin
    Buf[0] := V and $FF;
    Buf[1] := (V shr 8) and $FF;
    Buf[2] := (V shr 16) and $FF;
    Buf[3] := (V shr 24) and $FF;
    FS.WriteBuffer(Buf[0], 4);
  end;
begin
  goverlayform.gamesLabelClick(nil);
  GamesHelper := TGamesTabHelper(goverlayform.FGamesHelper);
  AssertNotNull('GamesHelper initialized', GamesHelper);

  UserCfgDir := IsolatedHome + '/.local/share/Steam/userdata/12345/config';
  ExeDir := IsolatedHome + '/Games/ShortcutTestGame/EXE';
  HeroicDir := IsolatedHome + '/Games/HeroicLinkedGame';
  HeroicJsonPath := IsolatedHome + '/.config/heroic/legendaryConfig/legendary/installed.json';
  VdfPath := UserCfgDir + '/shortcuts.vdf';
  ForceDirectories(UserCfgDir);
  ForceDirectories(ExeDir);
  ForceDirectories(HeroicDir);
  ForceDirectories(ExtractFileDir(HeroicJsonPath));

  Lines := TStringList.Create;
  try
    Lines.Add('{');
    Lines.Add('  "heroic-linked-id": {');
    Lines.Add('    "title": "Heroic Linked Game",');
    Lines.Add('    "install_path": "' + HeroicDir + '",');
    Lines.Add('    "platform": "linux",');
    Lines.Add('    "is_dlc": false');
    Lines.Add('  }');
    Lines.Add('}');
    Lines.SaveToFile(HeroicJsonPath);
  finally
    Lines.Free;
  end;

  FS := TFileStream.Create(VdfPath, fmCreate);
  try
    WriteByte($00); WriteCStr('shortcuts');
      // Entry 0: ordinary non-Steam shortcut (must keep its card)
      WriteByte($00); WriteCStr('0');
        WriteByte($02); WriteCStr('appid'); WriteU32(2624475506);
        WriteByte($01); WriteCStr('AppName'); WriteCStr('ShortcutTestGame');
        WriteByte($01); WriteCStr('Exe'); WriteCStr('"' + ExeDir + '/Game.exe"');
        WriteByte($01); WriteCStr('StartDir'); WriteCStr('"' + ExeDir + '/"');
      WriteByte($08);
      // Entry 1: shortcut for a Heroic game discovered above (card suppressed)
      WriteByte($00); WriteCStr('1');
        WriteByte($02); WriteCStr('appid'); WriteU32(3234567890);
        WriteByte($01); WriteCStr('AppName'); WriteCStr('Heroic Linked Game');
        WriteByte($01); WriteCStr('Exe'); WriteCStr('"/usr/bin/heroic"');
        WriteByte($01); WriteCStr('StartDir'); WriteCStr('"/usr/bin"');
        WriteByte($01); WriteCStr('LaunchOptions');
          WriteCStr('"heroic://launch?appName=heroic-linked-id"');
      WriteByte($08);
      // Entry 2: Heroic shortcut whose game was not discovered (card stays)
      WriteByte($00); WriteCStr('2');
        WriteByte($02); WriteCStr('appid'); WriteU32(3234567891);
        WriteByte($01); WriteCStr('AppName'); WriteCStr('Heroic Missing Game');
        WriteByte($01); WriteCStr('Exe'); WriteCStr('"/usr/bin/heroic"');
        WriteByte($01); WriteCStr('StartDir'); WriteCStr('"/usr/bin"');
        WriteByte($01); WriteCStr('LaunchOptions');
          WriteCStr('"heroic://launch?appName=missing-id"');
      WriteByte($08);
    WriteByte($08);
    WriteByte($08);
  finally
    FS.Free;
  end;

  try
    GamesHelper.RefreshGameCards;

    FoundCard := False;
    for i := 0 to goverlayform.FCardPanels.Count - 1 do
      if Pos('ShortcutTestGame' + LineEnding + ExeDir, TPanel(goverlayform.FCardPanels[i]).Hint) = 1 then
      begin
        FoundCard := True;
        Break;
      end;
    AssertTrue('ShortcutTestGame card was created in Games tab', FoundCard);

    CardCount := 0;
    for i := 0 to goverlayform.FCardPanels.Count - 1 do
      if Pos('Heroic Linked Game' + LineEnding, TPanel(goverlayform.FCardPanels[i]).Hint) = 1 then
        Inc(CardCount);
    AssertEquals('Linked Heroic shortcut shows exactly one card', 1, CardCount);

    FoundCard := False;
    for i := 0 to goverlayform.FCardPanels.Count - 1 do
      if Pos('Heroic Missing Game' + LineEnding, TPanel(goverlayform.FCardPanels[i]).Hint) = 1 then
      begin
        FoundCard := True;
        Break;
      end;
    AssertTrue('Unmatched Heroic shortcut still shown as regular card', FoundCard);

    IndexPath := GetGamesIndexPath;
    AssertTrue('games.index exists', FileExists(IndexPath));
    Lines := TStringList.Create;
    try
      Lines.LoadFromFile(IndexPath);
      AssertTrue('games.index contains plain steam-shortcut entry',
        Pos('steam-shortcut' + #9 + '2624475506', Lines.Text) > 0);

      IndexCount := 0;
      GameKey := '';
      GameKeyCount := 0;
      for i := 0 to Lines.Count - 1 do
      begin
        if (Lines[i] = '') or (Lines[i][1] = '#') then Continue;
        Parts := Lines[i].Split([#9]);
        if Length(Parts) < 4 then Continue;
        if Parts[1] <> 'Heroic Linked Game' then Continue;
        Inc(IndexCount);
        EntrySource := Parts[2];
        if (EntrySource = 'heroic') or (EntrySource = 'steam-shortcut') then
        begin
          if GameKey = '' then GameKey := Parts[0];
          if Parts[0] = GameKey then Inc(GameKeyCount);
        end;
      end;
      AssertEquals('games.index keeps heroic + steam-shortcut entries', 2, IndexCount);
      AssertEquals('Both entries resolve to the same GameKey', 2, GameKeyCount);
      AssertTrue('Heroic entry present', Pos('heroic' + #9 + 'heroic-linked-id', Lines.Text) > 0);
      AssertTrue('Linked shortcut entry keeps AppId', Pos('steam-shortcut' + #9 + '3234567890', Lines.Text) > 0);
    finally
      Lines.Free;
    end;
  finally
    if DirectoryExists(IsolatedHome + '/.local/share/Steam') then
      DeleteDirectory(IsolatedHome + '/.local/share/Steam', False);
    if DirectoryExists(IsolatedHome + '/.config/heroic') then
      DeleteDirectory(IsolatedHome + '/.config/heroic', False);
    if DirectoryExists(IsolatedHome + '/Games/ShortcutTestGame') then
      DeleteDirectory(IsolatedHome + '/Games/ShortcutTestGame', False);
    if DirectoryExists(IsolatedHome + '/Games/HeroicLinkedGame') then
      DeleteDirectory(IsolatedHome + '/Games/HeroicLinkedGame', False);
    GamesHelper.RefreshGameCards;
  end;
end;

procedure TGoverlayGuiTests.TestPostProcessingPlatformClarityAndStatus;
var
  Helper: TReshadeTabHelper;
  NativeDir, DualDir: string;
  FS: TFileStream;
  SL: TStringList;
begin
  goverlayform.vkbasaltLabelClick(goverlayform.vkbasaltLabel);
  AssertTrue('FReshadeHelper is assigned', Assigned(goverlayform.FReshadeHelper));
  Helper := TReshadeTabHelper(goverlayform.FReshadeHelper);

  // 1. Method card subtitles and tooltips
  AssertTrue('NoneSubLbl assigned', Assigned(Helper.NoneSubLbl));
  AssertTrue('ReshadeSubLbl assigned', Assigned(Helper.ReshadeSubLbl));
  AssertTrue('VkBasaltSubLbl assigned', Assigned(Helper.VkBasaltSubLbl));
  AssertEquals('None subtitle', '', Helper.NoneSubLbl.Caption);
  AssertEquals('ReShade subtitle', 'Proton', Helper.ReshadeSubLbl.Caption);
  AssertEquals('vkBasalt subtitle', 'Native / Proton', Helper.VkBasaltSubLbl.Caption);
  AssertTrue('ReShade logo ShowHint enabled', Helper.ReshadeLogoImg.ShowHint);
  AssertTrue('ReShade logo Hint non-empty', Helper.ReshadeLogoImg.Hint <> '');
  AssertTrue('vkBasalt logo ShowHint enabled', Helper.VkBasaltLogoImg.ShowHint);
  AssertTrue('vkBasalt logo Hint non-empty', Helper.VkBasaltLogoImg.Hint <> '');

  // 2. Contextual platform notice visibility across methods
  AssertTrue('PlatformNoticePanel assigned', Assigned(Helper.PlatformNoticePanel));
  AssertTrue('PlatformNoticeLbl assigned', Assigned(Helper.PlatformNoticeLbl));

  Helper.SelectMethod(rmVkBasalt);
  AssertFalse('PlatformNoticePanel hidden for vkBasalt', Helper.PlatformNoticePanel.Visible);

  Helper.SelectMethod(rmNone);
  AssertFalse('PlatformNoticePanel hidden for None', Helper.PlatformNoticePanel.Visible);

  Helper.SelectMethod(rmReshade);
  AssertTrue('PlatformNoticePanel visible for ReShade', Helper.PlatformNoticePanel.Visible);

  // 3. Global profile shows Windows/Proton + PasCube info notice
  goverlayform.FActiveGameName := '';
  goverlayform.FActiveGamePath := '';
  Helper.LoadConfig;
  Helper.SelectMethod(rmReshade);
  AssertFalse('Global profile is not native Linux', Helper.IsNativeLinuxGame);
  AssertTrue('Global ReShade notice mentions Windows/Proton',
    Pos('Windows/Proton', Helper.PlatformNoticeLbl.Caption) > 0);
  AssertTrue('Global ReShade notice mentions PasCube',
    Pos('PasCube', Helper.PlatformNoticeLbl.Caption) > 0);

  // 4. Native Linux vs Dual-platform game folder detection
  NativeDir := IsolatedHome + '/Games/NativeLinuxPostProcTest';
  DualDir   := IsolatedHome + '/Games/DualPlatformPostProcTest';
  ForceDirectories(NativeDir);
  ForceDirectories(DualDir);
  try
    SL := TStringList.Create;
    try
      SL.Add('#!/bin/sh');
      SL.Add('echo "native"');
      SL.SaveToFile(NativeDir + '/launch.sh');
      SL.SaveToFile(DualDir + '/launch.sh');
    finally
      SL.Free;
    end;
    FpChmod(NativeDir + '/launch.sh', &755);
    FpChmod(DualDir + '/launch.sh', &755);

    FS := TFileStream.Create(DualDir + '/Game.exe', fmCreate);
    FS.Free;

    // Native Linux game folder (no .exe) -> warning notice
    goverlayform.FActiveGameName := 'NativeLinuxPostProcTest';
    goverlayform.FActiveGamePath := NativeDir;
    Helper.LoadConfig;
    Helper.SelectMethod(rmReshade);
    AssertTrue('Native Linux folder detected', Helper.IsNativeLinuxGame);
    AssertTrue('Native Linux notice warns and recommends vkBasalt',
      (Pos('Native Linux', Helper.PlatformNoticeLbl.Caption) > 0) and
      (Pos('vkBasalt', Helper.PlatformNoticeLbl.Caption) > 0));

    // Dual-platform game folder (has .sh and .exe) -> no false positive
    goverlayform.FActiveGameName := 'DualPlatformPostProcTest';
    goverlayform.FActiveGamePath := DualDir;
    Helper.LoadConfig;
    Helper.SelectMethod(rmReshade);
    AssertFalse('Dual-platform folder does not trigger native Linux warning', Helper.IsNativeLinuxGame);
    AssertTrue('Dual-platform folder shows standard Windows/Proton notice',
      Pos('PasCube', Helper.PlatformNoticeLbl.Caption) > 0);

    // 5. User-space vkBasalt status dot + Installed fallback
    goverlayform.FMockVkBasaltInstalled := 1;
    Helper.RefreshStatus;
    AssertEquals('VkStatDot is green when vkBasalt installed',
      TColor($0044BB44), TColor(Helper.VkStatDot.Brush.Color));
    AssertTrue('VkStatVerLbl is not em-dash when vkBasalt installed',
      Helper.VkStatVerLbl.Caption <> '—');

    goverlayform.FMockVkBasaltInstalled := 0;
    Helper.RefreshStatus;
    AssertEquals('VkStatDot is gray when vkBasalt missing',
      TColor($00666666), TColor(Helper.VkStatDot.Brush.Color));
    AssertEquals('VkStatVerLbl is em-dash when vkBasalt missing',
      '—', Helper.VkStatVerLbl.Caption);
  finally
    goverlayform.FMockVkBasaltInstalled := -1;
    goverlayform.FActiveGameName := '';
    goverlayform.FActiveGamePath := '';
    Helper.LoadConfig;
    if DirectoryExists(NativeDir) then DeleteDirectory(NativeDir, False);
    if DirectoryExists(DualDir) then DeleteDirectory(DualDir, False);
  end;
end;

procedure TGoverlayGuiTests.TestGamepadNavigationSpatialEditModeAndGuards;
var
  Nav: TGamepadNavManager;
  Helper: TLosslessScalingTabHelper;
  PrevFocus: TControl;
  PrevPos, PrevIdx: Integer;
  PrevChecked: Boolean;
  PrevPage: TTabSheet;
begin
  Nav := goverlayform.FGamepadNav;
  AssertNotNull('FGamepadNav is assigned', Nav);

  try
    // 1. HintBar starts hidden on desktop until gamepad input arrives
    AssertFalse('HintBar hidden before gamepad input', Nav.HintBar.Visible);

    // 2. Active-window guard suppresses input when unfocused
    Nav.ActiveWindowOverride := 0;
    AssertFalse('HandleAction returns False when application is inactive', Nav.HandleAction(gaDown));
    AssertFalse('HintBar stays hidden when inactive', Nav.HintBar.Visible);

    // 3. Activate window and navigate to Lossless/MAKO tab
    Nav.ActiveWindowOverride := 1;
    goverlayform.FNavToolEnabled[2] := True;
    goverlayform.ApplyToolEnabledState(2, True);
    goverlayform.optiscalerLabelClick(nil);
    goverlayform.goverlayPageControl.ActivePage := goverlayform.losslessScalingTabSheet;
    goverlayform.losslessScalingTabSheetShow(nil);
    Helper := TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper);
    Helper.SetInterpolationMethod(imMako);
    Helper.MultiplierTrackBar.Position := 2;
    Helper.MultiplierTrackBar.OnChange(Helper.MultiplierTrackBar);
    Application.ProcessMessages;

    AssertTrue('HandleAction(gaDown) succeeds when active', Nav.HandleAction(gaDown));
    AssertTrue('HintBar becomes visible after gamepad input', Nav.HintBar.Visible);
    AssertNotNull('FocusedControl assigned', Nav.FocusedControl);
    AssertTrue('FocusRing visible in spatial mode', Nav.FocusRing.Visible);
    AssertEquals('FocusRing is cyan in navigation mode', TColor(GAMEPAD_FOCUS_COLOR_NAV), Nav.FocusRing.CurrentColor);

    PrevFocus := Nav.FocusedControl;
    Nav.HandleAction(gaDown);
    AssertTrue('Spatial navigation moves focus or stays valid', Assigned(Nav.FocusedControl));

    // 4. TTrackBar Edit Mode (A enters amber edit mode, Right steps value, B exits)
    Nav.FocusControlExplicit(Helper.FlowScaleTrackBar);
    PrevPos := Helper.FlowScaleTrackBar.Position;
    AssertTrue('gaConfirm enters EditMode on TTrackBar', Nav.HandleAction(gaConfirm));
    AssertTrue('EditMode is True on TTrackBar', Nav.EditMode);
    AssertEquals('FocusRing turns amber in EditMode', TColor(GAMEPAD_FOCUS_COLOR_EDIT), Nav.FocusRing.CurrentColor);
    AssertTrue('gaLeft steps TTrackBar down', Nav.HandleAction(gaLeft));
    AssertTrue('TTrackBar Position decreased', Helper.FlowScaleTrackBar.Position < PrevPos);
    AssertTrue('gaBack exits EditMode', Nav.HandleAction(gaBack));
    AssertFalse('EditMode is False after gaBack', Nav.EditMode);
    AssertEquals('FocusRing returns to cyan', TColor(GAMEPAD_FOCUS_COLOR_NAV), Nav.FocusRing.CurrentColor);

    // 5. TComboBox Edit Mode (A enters, Right cycles ItemIndex, A exits)
    Nav.FocusControlExplicit(Helper.GpuHeadroomComboBox);
    PrevIdx := Helper.GpuHeadroomComboBox.ItemIndex;
    AssertTrue('gaConfirm enters EditMode on TComboBox', Nav.HandleAction(gaConfirm));
    AssertTrue('EditMode is True on TComboBox', Nav.EditMode);
    AssertTrue('gaRight steps TComboBox ItemIndex', Nav.HandleAction(gaRight));
    AssertEquals('TComboBox ItemIndex incremented', PrevIdx + 1, Helper.GpuHeadroomComboBox.ItemIndex);
    AssertTrue('gaConfirm exits EditMode on TComboBox', Nav.HandleAction(gaConfirm));
    AssertFalse('EditMode is False after gaConfirm', Nav.EditMode);

    // 6. TToggleSwitch activation
    Nav.FocusControlExplicit(Helper.PerfModeToggle);
    PrevChecked := Helper.PerfModeToggle.Checked;
    AssertTrue('gaConfirm toggles TToggleSwitch', Nav.HandleAction(gaConfirm));
    AssertEquals('TToggleSwitch Checked toggled', not PrevChecked, Helper.PerfModeToggle.Checked);

    // 7. Right Stick scroll keeps spatial focus active (no virtual mouse mode)
    Nav.HandleRightStick(0, 0.8);
    AssertTrue('FocusRing stays visible during right-stick scroll', Nav.FocusRing.Visible);
    Nav.HandleRightStick(0, 0);
    Nav.HandleAction(gaDown);
    AssertTrue('FocusRing remains visible after right-stick scroll', Nav.FocusRing.Visible);

    // 8. Sub-tab switching on MangoHud tabs (LB/RB)
    goverlayform.mangohudLabelClick(nil);
    Application.ProcessMessages;
    PrevPage := goverlayform.goverlayPageControl.ActivePage;
    AssertTrue('gaNextSubTab switches MangoHud sub-tab', Nav.HandleAction(gaNextSubTab));
    AssertTrue('ActivePage changed after gaNextSubTab', goverlayform.goverlayPageControl.ActivePage <> PrevPage);
    AssertTrue('gaPrevSubTab switches back', Nav.HandleAction(gaPrevSubTab));
    AssertTrue('ActivePage restored after gaPrevSubTab', goverlayform.goverlayPageControl.ActivePage = PrevPage);

    // 9. TEdit SteamOS virtual keyboard trigger (using visible DllPathEdit in imLsfg)
    Nav.SimulatedHandheldForTest := 1;
    goverlayform.optiscalerLabelClick(nil);
    goverlayform.goverlayPageControl.ActivePage := goverlayform.losslessScalingTabSheet;
    goverlayform.losslessScalingTabSheetShow(nil);
    Helper.SetInterpolationMethod(imLsfg);
    Application.ProcessMessages;
    Nav.FocusControlExplicit(Helper.DllPathEdit);
    AssertTrue('gaConfirm on TEdit succeeds', Nav.HandleAction(gaConfirm));
    AssertTrue('SteamOS virtual keyboard triggered on TEdit', Nav.LastVirtualKeyboardTriggered);
  finally
    Nav.SimulatedHandheldForTest := -1;
    Nav.ActiveWindowOverride := -1;
    Nav.NotifyRealMouseMove;
  end;
end;

procedure TGoverlayGuiTests.TestGamepadFocusClearedWhenPopupFreed;
var
  Nav: TGamepadNavManager;
  Popup: TForm;
  Btn: TButton;
begin
  // Issue #512: focus stayed on a control of a freed popup, and the next
  // gamepad input dereferenced it (access violation).
  Nav := goverlayform.FGamepadNav;
  try
    Nav.ActiveWindowOverride := 1;
    Popup := TForm.CreateNew(nil);
    try
      Btn := TButton.Create(Popup);
      Btn.Parent := Popup;
      Nav.FocusControlExplicit(Btn);
      AssertTrue('Popup button is focused', Nav.FocusedControl = Btn);
    finally
      Popup.Free;
    end;
    AssertNull('Focus is cleared when the focused control is freed', Nav.FocusedControl);
    Nav.HandleAction(gaLeft);
  finally
    Nav.ActiveWindowOverride := -1;
    Nav.NotifyRealMouseMove;
  end;
end;

procedure TGoverlayGuiTests.TestGamepadEditModeAndFocusRingClearedWhenPopupFreed;
var
  Nav: TGamepadNavManager;
  Popup: TForm;
  CB: TComboBox;
begin
  Nav := goverlayform.FGamepadNav;
  try
    Nav.ActiveWindowOverride := 1;
    // Activate gamepad visuals
    Nav.HandleAction(gaDown);

    // 1. FocusRing.TargetControl must clear when a popup owning the target is freed
    Popup := TForm.CreateNew(nil);
    try
      Popup.SetBounds(0, 0, 200, 100);
      Popup.Visible := True;
      CB := TComboBox.Create(Popup);
      CB.Parent := Popup;
      CB.SetBounds(10, 10, 100, 24);
      CB.Visible := True;
      Nav.FocusControlExplicit(CB);
      AssertTrue('FocusRing TargetControl tracks popup control', Nav.FocusRing.TargetControl = CB);
    finally
      Popup.Free;
    end;
    AssertNull('FocusedControl cleared when popup freed', Nav.FocusedControl);
    AssertNull('FocusRing TargetControl cleared when popup freed', Nav.FocusRing.TargetControl);

    // 2. EditMode must reset if the edited control is freed before next action
    CB := TComboBox.Create(goverlayform);
    try
      CB.Parent := goverlayform;
      CB.SetBounds(10, 10, 100, 24);
      CB.Visible := True;
      Nav.FocusControlExplicit(CB);
      Nav.HandleAction(gaConfirm);
      AssertTrue('ComboBox entered EditMode', Nav.EditMode);
    finally
      CB.Free;
    end;
    AssertNull('FocusedControl cleared after edited control freed', Nav.FocusedControl);
    AssertNull('FocusRing TargetControl cleared after edited control freed', Nav.FocusRing.TargetControl);
    Nav.HandleAction(gaDown);
    AssertFalse('EditMode resets on next action after focused control is freed', Nav.EditMode);
  finally
    Nav.ActiveWindowOverride := -1;
    Nav.NotifyRealMouseMove;
  end;
end;

procedure TGoverlayGuiTests.TestGamepadJsFallbackRejectsMouse;
begin
  // Issue #512: a virtual absolute mouse with a js node was read as a gamepad
  AssertFalse('Mouse buttons only', HasGamepadButtons([$110, $111, $112, $113, $114]));
  AssertTrue('Gamepad buttons', HasGamepadButtons([$130, $131]));
  // Issue #521: joystick-range-only devices (ASRock LED Controller, $124) are not gamepads
  AssertFalse('Joystick buttons only', HasGamepadButtons([$120]));
  AssertFalse('ASRock LED Controller buttons', HasGamepadButtons([$105, $108, $124, $142, $15A, $15B]));
end;

procedure TGoverlayGuiTests.TestGamepadDisconnectHidesVisuals;
var
  Nav: TGamepadNavManager;
begin
  Nav := goverlayform.FGamepadNav;
  try
    Nav.ActiveWindowOverride := 1;
    Nav.HandleAction(gaDown);
    AssertTrue('HintBar visible after gamepad input', Nav.HintBar.Visible);
    Nav.NotifyDisconnected;
    AssertFalse('HintBar hidden after disconnect', Nav.HintBar.Visible);
    AssertFalse('FocusRing hidden after disconnect', Nav.FocusRing.Visible);
    AssertFalse('Gamepad no longer active', Nav.GamepadActive);
  finally
    Nav.ActiveWindowOverride := -1;
  end;
end;

procedure TGoverlayGuiTests.TestGamepadNavigationSettingsPersistence;
var
  Ini: TIniFile;
  CfgPath: string;
begin
  AssertNotNull('FGamepadNavItem is assigned', goverlayform.FGamepadNavItem);
  AssertTrue('Gamepad navigation defaults to enabled', goverlayform.FGamepadNavEnabled);

  CfgPath := GetConfigFilePath;
  try
    goverlayform.FGamepadNavItem.Checked := False;
    goverlayform.GamepadNavMenuItemClick(goverlayform.FGamepadNavItem);
    AssertFalse('FGamepadNavEnabled updated to False', goverlayform.FGamepadNavEnabled);
    AssertFalse('FGamepadNav.Enabled updated to False', goverlayform.FGamepadNav.Enabled);

    Ini := TIniFile.Create(CfgPath);
    try
      AssertFalse('GamepadNavigation=0 persisted to goverlay.conf',
        Ini.ReadBool('General', GOVERLAY_KEY_GAMEPAD_NAV, True));
    finally
      Ini.Free;
    end;

    goverlayform.FGamepadNavEnabled := True;
    goverlayform.LoadGamepadNavConfig;
    AssertFalse('LoadGamepadNavConfig restores False from goverlay.conf', goverlayform.FGamepadNavEnabled);
  finally
    goverlayform.FGamepadNavItem.Checked := True;
    goverlayform.GamepadNavMenuItemClick(goverlayform.FGamepadNavItem);
  end;
end;

procedure TGoverlayGuiTests.TestGamepadStartupPollIntervals;
var
  OrigInterval: Integer;
begin
  OrigInterval := goverlayform.FGamepadPollTimer.Interval;
  try
    AssertEquals('Initial gamepad poll interval is short',
      GAMEPAD_POLL_INITIAL_MS, goverlayform.FGamepadPollTimer.Interval);
    AssertTrue('Initial interval avoids the 2-second startup delay',
      goverlayform.FGamepadPollTimer.Interval < 2000);

    AssertEquals('Connected and active poll uses 16 ms',
      16, GamepadPollIntervalFor(True, True));
    AssertEquals('Connected and inactive poll uses 500 ms',
      500, GamepadPollIntervalFor(True, False));
    AssertEquals('Disconnected hotplug poll uses 2000 ms',
      2000, GamepadPollIntervalFor(False, True));

    goverlayform.FGamepadPollTimer.Interval := 999;
    goverlayform.GamepadPollTimerTick(nil);
    AssertEquals('Poll tick falls back to hotplug interval when no controller is connected',
      GAMEPAD_POLL_DISCONNECTED_MS, goverlayform.FGamepadPollTimer.Interval);
  finally
    goverlayform.FGamepadPollTimer.Interval := OrigInterval;
  end;
end;

procedure TGoverlayGuiTests.TestGamepadLibraryStartupWithoutActiveForm;
var
  Nav: TGamepadNavManager;
begin
  Nav := goverlayform.FGamepadNav;
  AssertNotNull('FGamepadNav is assigned', Nav);
  try
    Nav.NotifyDisconnected;
    goverlayform.gamesLabelClick(nil);
    Application.ProcessMessages;

    Nav.ActiveWindowOverride := -1;
    Nav.ApplicationActiveOverride := 1;
    Nav.SimulateNoActiveFormForTest := True;

    AssertTrue('Predicate accepts active app with visible main form and no active form',
      IsApplicationWindowActive(True, False, True));
    AssertFalse('Predicate rejects inactive app without active form',
      IsApplicationWindowActive(False, False, True));
    AssertFalse('Predicate rejects hidden main form without active form',
      IsApplicationWindowActive(True, False, False));

    AssertTrue('HandleAction succeeds on startup Library without an active form',
      Nav.HandleAction(gaDown));
    AssertTrue('Hint bar visible after first Library action', Nav.HintBar.Visible);
    AssertNotNull('Focus assigned on startup Library', Nav.FocusedControl);
    AssertTrue('Focus ring visible on startup Library', Nav.FocusRing.Visible);

    Nav.ActiveWindowOverride := 0;
    Nav.ApplicationActiveOverride := -1;
    AssertFalse('Inactive override still suppresses input',
      Nav.HandleAction(gaDown));
  finally
    Nav.ActiveWindowOverride := -1;
    Nav.ApplicationActiveOverride := -1;
    Nav.SimulateNoActiveFormForTest := False;
    Nav.NotifyDisconnected;
    Nav.NotifyRealMouseMove;
    goverlayform.gamesLabelClick(nil);
  end;
end;

procedure TGoverlayGuiTests.TestGamepadVirtualTargetSpatialAndLifecycle;
var
  Nav: TGamepadNavManager;
  Provider: TTestVirtualProvider;
  Anchor: TPaintBox;
  PanelWasVisible: Boolean;
begin
  Nav := goverlayform.FGamepadNav;
  AssertNotNull('FGamepadNav is assigned', Nav);
  PanelWasVisible := goverlayform.goverlayPanel.Visible;
  Anchor := TPaintBox.Create(goverlayform);
  Provider := nil;
  try
    Nav.NotifyDisconnected;
    goverlayform.goverlayPanel.Visible := False;
    Anchor.Parent := goverlayform;
    Anchor.SetBounds(400, 280, 280, 120);
    Anchor.Visible := True;
    Anchor.BringToFront;

    Provider := TTestVirtualProvider.Create(Anchor);
    Provider.Add('left', Rect(10, 20, 110, 60), True);
    Provider.Add('right', Rect(150, 20, 270, 60), True);
    Nav.RegisterFocusProvider(Provider);

    Nav.ActiveWindowOverride := 1;
    AssertTrue('Initial gamepad action activates navigation', Nav.HandleAction(gaDown));

    Nav.FocusVirtualTargetExplicit(Provider, 'left');
    AssertEquals('Virtual target left focused', 'left', Nav.FocusedVirtualTargetKey);
    AssertNull('Native FocusedControl is nil for virtual focus', Nav.FocusedControl);
    AssertTrue('Focus ring visible for virtual target', Nav.FocusRing.Visible);

    AssertTrue('D-Pad right moves from virtual target to neighbor',
      Nav.HandleAction(gaRight));
    AssertEquals('Spatial navigation selected right virtual target',
      'right', Nav.FocusedVirtualTargetKey);

    AssertTrue('Confirm activates focused virtual target',
      Nav.HandleAction(gaConfirm));
    AssertEquals('Activation callback invoked once',
      1, Provider.ActivationCounts[1]);

    Anchor.Visible := False;
    Nav.HandleAction(gaDown);
    AssertEquals('Hiding anchor clears virtual focus',
      '', Nav.FocusedVirtualTargetKey);
    AssertNull('Hiding anchor clears virtual target', Nav.FocusedVirtualTarget);

    Anchor.Visible := True;
    Nav.FocusVirtualTargetExplicit(Provider, 'right');
    AssertEquals('Virtual target refocuses after anchor becomes visible',
      'right', Nav.FocusedVirtualTargetKey);

    Nav.UnregisterFocusProvider(Provider);
    AssertEquals('Unregistering provider clears virtual focus',
      '', Nav.FocusedVirtualTargetKey);
    AssertFalse('Focus ring hides after provider unregister', Nav.FocusRing.Visible);
  finally
    if Assigned(Nav) then
    begin
      if Assigned(Provider) then
        Nav.UnregisterFocusProvider(Provider);
      Nav.ActiveWindowOverride := -1;
      Nav.NotifyDisconnected;
      Nav.NotifyRealMouseMove;
    end;
    Provider.Free;
    Anchor.Free;
    goverlayform.goverlayPanel.Visible := PanelWasVisible;
    goverlayform.gamesLabelClick(nil);
  end;
end;

procedure TGoverlayGuiTests.TestGamepadVirtualTargetFocusRingRectAndClip;
var
  Nav: TGamepadNavManager;
  Provider: TTestVirtualProvider;
  Anchor: TPaintBox;
  ExpTL, ExpBR: TPoint;
  RectBefore, RectAfter: TRect;
begin
  Nav := goverlayform.FGamepadNav;
  AssertNotNull('FGamepadNav is assigned', Nav);
  Anchor := TPaintBox.Create(goverlayform);
  Provider := nil;
  try
    Nav.NotifyDisconnected;
    Anchor.Parent := goverlayform;
    Anchor.SetBounds(360, 300, 240, 100);
    Anchor.Visible := True;
    Anchor.BringToFront;

    Provider := TTestVirtualProvider.Create(Anchor);
    Provider.Add('row', Rect(20, 15, 180, 55), True);
    Nav.RegisterFocusProvider(Provider);

    Nav.ActiveWindowOverride := 1;
    AssertTrue('Initial gamepad action activates navigation', Nav.HandleAction(gaDown));
    Nav.FocusVirtualTargetExplicit(Provider, 'row');
    Application.ProcessMessages;

    AssertTrue('Focus ring visible for anchored virtual target', Nav.FocusRing.Visible);
    ExpTL := goverlayform.ScreenToClient(Anchor.ClientToScreen(Point(20, 15)));
    ExpBR := goverlayform.ScreenToClient(Anchor.ClientToScreen(Point(180, 55)));
    AssertEquals('Ring rect left follows anchor target', ExpTL.X, Nav.FocusRing.TargetRect.Left);
    AssertEquals('Ring rect top follows anchor target', ExpTL.Y, Nav.FocusRing.TargetRect.Top);
    AssertEquals('Ring rect right follows anchor target', ExpBR.X, Nav.FocusRing.TargetRect.Right);
    AssertEquals('Ring rect bottom follows anchor target', ExpBR.Y, Nav.FocusRing.TargetRect.Bottom);
    AssertEquals('EnsureVisible called for focused virtual target',
      1, Provider.EnsureCounts[0]);

    RectBefore := Nav.FocusRing.TargetRect;
    Provider.Rects[0] := Rect(20, 35, 180, 75);
    Nav.NotifyContextChanged;
    RectAfter := Nav.FocusRing.TargetRect;
    AssertEquals('Ring rect follows updated target bounds',
      RectBefore.Top + 20, RectAfter.Top);
    AssertTrue('EnsureVisible called again after context refresh',
      Provider.EnsureCounts[0] >= 2);

    Provider.Rects[0] := Rect(300, 15, 340, 55); // outside anchor viewport
    Nav.NotifyContextChanged;
    AssertFalse('Focus ring hides when target is clipped off viewport',
      Nav.FocusRing.Visible);
    AssertTrue('Clipped ring rect is cleared',
      (Nav.FocusRing.TargetRect.Right <= Nav.FocusRing.TargetRect.Left) or
      (Nav.FocusRing.TargetRect.Bottom <= Nav.FocusRing.TargetRect.Top));

    Provider.Rects[0] := Rect(-30, 15, 40, 55); // partially visible
    Nav.NotifyContextChanged;
    AssertTrue('Partially visible target keeps ring visible', Nav.FocusRing.Visible);
    ExpTL := goverlayform.ScreenToClient(Anchor.ClientToScreen(Point(0, 15)));
    AssertEquals('Partially clipped ring starts at anchor viewport edge',
      ExpTL.X, Nav.FocusRing.TargetRect.Left);
  finally
    if Assigned(Nav) then
    begin
      if Assigned(Provider) then
        Nav.UnregisterFocusProvider(Provider);
      Nav.ActiveWindowOverride := -1;
      Nav.NotifyDisconnected;
      Nav.NotifyRealMouseMove;
    end;
    Provider.Free;
    Anchor.Free;
    goverlayform.gamesLabelClick(nil);
  end;
end;

procedure TGoverlayGuiTests.TestGamepadVirtualTargetTabVisibility;
var
  Nav: TGamepadNavManager;
  Provider: TTestVirtualProvider;
begin
  Nav := goverlayform.FGamepadNav;
  AssertNotNull('FGamepadNav is assigned', Nav);
  Provider := nil;
  try
    Nav.NotifyDisconnected;
    goverlayform.tweaksLabelClick(nil);
    Application.ProcessMessages;

    Provider := TTestVirtualProvider.Create(goverlayform.FTweaksPaintBox);
    Provider.Add('row', Rect(20, 220, 300, 260), True);
    Nav.RegisterFocusProvider(Provider);

    Nav.ActiveWindowOverride := 1;
    AssertTrue('Initial gamepad action activates navigation', Nav.HandleAction(gaDown));
    Nav.FocusVirtualTargetExplicit(Provider, 'row');
    AssertEquals('Virtual target focused on active Tweaks tab',
      'row', Nav.FocusedVirtualTargetKey);
    AssertTrue('Focus ring visible on active Tweaks tab', Nav.FocusRing.Visible);

    goverlayform.mangohudLabelClick(nil);
    Application.ProcessMessages;
    AssertEquals('Leaving owning tab clears virtual focus',
      '', Nav.FocusedVirtualTargetKey);
    AssertNull('Leaving owning tab clears focused virtual target',
      Nav.FocusedVirtualTarget);
    AssertFalse('Focus ring hidden after leaving owning tab', Nav.FocusRing.Visible);

    goverlayform.tweaksLabelClick(nil);
    Application.ProcessMessages;
    Nav.FocusVirtualTargetExplicit(Provider, 'row');
    AssertEquals('Returning to owning tab restores virtual target focus',
      'row', Nav.FocusedVirtualTargetKey);
    AssertTrue('Focus ring visible after returning to owning tab', Nav.FocusRing.Visible);
  finally
    if Assigned(Nav) then
    begin
      if Assigned(Provider) then
        Nav.UnregisterFocusProvider(Provider);
      Nav.ActiveWindowOverride := -1;
      Nav.NotifyDisconnected;
      Nav.NotifyRealMouseMove;
    end;
    Provider.Free;
    goverlayform.gamesLabelClick(nil);
  end;
end;

procedure TGoverlayGuiTests.TestTweaksFocusLayoutGeometryAndScroll;
var
  Helper: TTweaksMD3Helper;
  PB2Col, PB1Col: TPaintBox;
  Layout2Col, Layout1Col: TTweakFocusLayout;
  idx: Integer;
  R: TRect;
  OrigScroll, OrigArgsScroll: Integer;
  OrigChecked: Boolean;
begin
  Helper := TTweaksMD3Helper(goverlayform.FTweaksHelper);
  AssertNotNull('Tweaks helper assigned', Helper);
  NavigateTweaksTab;
  goverlayform.FTweaksMasterToggle.Checked := True;
  goverlayform.LoadTweaksFromFGMod;
  Application.ProcessMessages;

  PB2Col := TPaintBox.Create(goverlayform);
  PB1Col := TPaintBox.Create(goverlayform);
  OrigScroll := goverlayform.FTweaksScrollPos;
  OrigArgsScroll := goverlayform.FArgsScrollPos;
  try
    PB2Col.SetBounds(0, 0, 800, 600);
    PB1Col.SetBounds(0, 0, 500, 600);
    goverlayform.FTweaksScrollPos := 0;

    Layout2Col := Helper.BuildTweaksFocusLayout(PB2Col);
    idx := FindFocusLayoutItem(Layout2Col, 'tweak:0');
    AssertTrue('2-column layout includes first tweak row', idx >= 0);
    R := Layout2Col[idx].Rect;
    AssertEquals('2-column row left matches card inner left', 12, R.Left);
    AssertEquals('2-column row top matches CARD_GAP + card header', 42, R.Top);
    AssertEquals('2-column row right matches first column edge', 396, R.Right);
    AssertEquals('2-column row bottom matches item height', 92, R.Bottom);

    Layout1Col := Helper.BuildTweaksFocusLayout(PB1Col);
    idx := FindFocusLayoutItem(Layout1Col, 'tweak:0');
    AssertTrue('1-column layout includes first tweak row', idx >= 0);
    R := Layout1Col[idx].Rect;
    AssertEquals('1-column row left matches card inner left', 12, R.Left);
    AssertEquals('1-column row top matches CARD_GAP + card header', 42, R.Top);
    AssertEquals('1-column row right matches card inner right', 488, R.Right);
    AssertEquals('1-column row bottom matches item height', 92, R.Bottom);

    try
      goverlayform.FTweaksScrollPos := 30;
      Layout2Col := Helper.BuildTweaksFocusLayout(PB2Col);
      idx := FindFocusLayoutItem(Layout2Col, 'tweak:0');
      AssertTrue('Scrolled layout keeps first tweak row', idx >= 0);
      AssertEquals('Scrolled target top shifts by scroll position', 12,
        Layout2Col[idx].Rect.Top);
    finally
      goverlayform.FTweaksScrollPos := 0;
    end;

    // The mouse hit-test path must use the same geometry: clicking the
    // center of the computed target rect toggles the same row.
    Layout2Col := Helper.BuildTweaksFocusLayout(goverlayform.FTweaksPaintBox);
    idx := FindFocusLayoutItem(Layout2Col, 'tweak:0');
    AssertTrue('Paintbox layout includes first tweak row', idx >= 0);
    R := Layout2Col[idx].Rect;
    OrigChecked := goverlayform.simdeckCheckBox.Checked;
    try
      goverlayform.simdeckCheckBox.Checked := False;
      goverlayform.TweaksMD3MouseDown(goverlayform.FTweaksPaintBox, mbLeft, [],
        R.Left + R.Width div 2, R.Top + R.Height div 2);
      AssertTrue('Mouse click at target rect center toggles row ON',
        goverlayform.simdeckCheckBox.Checked);
      goverlayform.TweaksMD3MouseDown(goverlayform.FTweaksPaintBox, mbLeft, [],
        R.Left + R.Width div 2, R.Top + R.Height div 2);
      AssertFalse('Second mouse click at target rect center toggles row OFF',
        goverlayform.simdeckCheckBox.Checked);
    finally
      goverlayform.simdeckCheckBox.Checked := OrigChecked;
    end;

    // Arguments layout shares the same item-rect helper and follows scroll.
    try
      goverlayform.FArgsScrollPos := 0;
      Layout2Col := Helper.BuildArgsFocusLayout(PB2Col);
      idx := FindFocusLayoutItem(Layout2Col, 'arg:pre:0');
      AssertTrue('Args layout includes first predefined argument', idx >= 0);
      R := Layout2Col[idx].Rect;
      goverlayform.FArgsScrollPos := 25;
      Layout1Col := Helper.BuildArgsFocusLayout(PB2Col);
      idx := FindFocusLayoutItem(Layout1Col, 'arg:pre:0');
      AssertTrue('Scrolled args layout keeps predefined argument', idx >= 0);
      AssertEquals('Args target rect shifts by scroll position',
        R.Top - 25, Layout1Col[idx].Rect.Top);
    finally
      goverlayform.FArgsScrollPos := OrigArgsScroll;
    end;
  finally
    PB2Col.Free;
    PB1Col.Free;
    goverlayform.FTweaksScrollPos := OrigScroll;
    goverlayform.FArgsScrollPos := OrigArgsScroll;
  end;
end;

procedure TGoverlayGuiTests.TestGamepadTweaksVirtualRowsAndMasterState;
var
  Nav: TGamepadNavManager;
  Helper: TTweaksMD3Helper;
  Provider: TGamepadFocusProvider;
  Layout: TTweakFocusLayout;
  idx, i, Row, AddedRow: Integer;
  PrevKey: string;
  MasterToggle: TToggleSwitch;
  OrigScroll: Integer;
begin
  Nav := goverlayform.FGamepadNav;
  Helper := TTweaksMD3Helper(goverlayform.FTweaksHelper);
  AssertNotNull('FGamepadNav assigned', Nav);
  AssertNotNull('Tweaks helper assigned', Helper);
  MasterToggle := goverlayform.FTweaksMasterToggle;
  AddedRow := -1;
  OrigScroll := goverlayform.FTweaksScrollPos;
  try
    Nav.NotifyDisconnected;
    NavigateTweaksTab;
    goverlayform.FTweaksScrollPos := 0;
    MasterToggle.Checked := True;
    goverlayform.LoadTweaksFromFGMod;
    Application.ProcessMessages;

    Provider := Helper.TweaksFocusProvider;
    AssertNotNull('Tweaks focus provider registered', Provider);
    Nav.ActiveWindowOverride := 1;
    AssertTrue('Gamepad action activates tweaks navigation',
      Nav.HandleAction(gaDown));

    Layout := Helper.BuildTweaksFocusLayout(goverlayform.FTweaksPaintBox);
    for i := 0 to TWEAK_ROW_COUNT - 1 do
      if not TWEAK_ROWS[i].Hidden then
      begin
        idx := FindFocusLayoutItem(Layout, 'tweak:' + IntToStr(i));
        AssertTrue('Layout exposes visible tweak row ' + IntToStr(i), idx >= 0);
        AssertTrue('Visible tweak row enabled by default ' + IntToStr(i),
          Layout[idx].Enabled);
      end;

    goverlayform.autoSaveTimer.Enabled := False;
    goverlayform.simdeckCheckBox.Checked := False;
    Nav.FocusVirtualTargetExplicit(Provider, 'tweak:0');
    AssertEquals('First tweak row focused', 'tweak:0', Nav.FocusedVirtualTargetKey);
    AssertTrue('Confirm toggles first tweak row ON',
      Nav.HandleAction(gaConfirm));
    AssertTrue('SteamDeck checkbox toggled ON', goverlayform.simdeckCheckBox.Checked);
    AssertEquals('Toggle auto-saves SteamDeck=1', '1',
      ReadBgmodConf('Env', 'SteamDeck'));
    AssertTrue('Confirm toggles first tweak row OFF',
      Nav.HandleAction(gaConfirm));
    AssertFalse('SteamDeck checkbox toggled OFF', goverlayform.simdeckCheckBox.Checked);
    AssertFalse('Toggle auto-saves SteamDeck removal',
      ReadBgmodConf('Env', 'SteamDeck') = '1');

    PrevKey := Nav.FocusedVirtualTargetKey;
    AssertTrue('D-Pad moves between virtual tweak rows', Nav.HandleAction(gaRight));
    AssertTrue('D-Pad selected another tweak row',
      (Nav.FocusedVirtualTargetKey <> '') and
      (Nav.FocusedVirtualTargetKey <> PrevKey));

    // Custom-variable rows are exposed and toggle their grid cell.
    Row := goverlayform.FTweaksGrid.RowCount;
    goverlayform.FTweaksGrid.RowCount := Row + 1;
    AddedRow := Row;
    goverlayform.FTweaksGrid.Cells[0, Row] := '0';
    goverlayform.FTweaksGrid.Cells[1, Row] := TweakCategoryName(TWEAK_CAT_CUSTOM);
    goverlayform.FTweaksGrid.Cells[2, Row] := 'GAMEPAD_TEST_VAR=1';
    goverlayform.FTweaksGrid.Cells[3, Row] := 'Local';
    Layout := Helper.BuildTweaksFocusLayout(goverlayform.FTweaksPaintBox);
    AssertTrue('Layout exposes custom variable row',
      FindFocusLayoutItem(Layout, 'custom:' + IntToStr(Row)) >= 0);
    Nav.FocusVirtualTargetExplicit(Provider, 'custom:' + IntToStr(Row));
    AssertEquals('Custom variable row focused',
      'custom:' + IntToStr(Row), Nav.FocusedVirtualTargetKey);
    AssertTrue('Confirm toggles custom variable ON',
      Nav.HandleAction(gaConfirm));
    AssertEquals('Custom variable grid cell enabled', '1',
      goverlayform.FTweaksGrid.Cells[0, Row]);
    AssertTrue('Confirm toggles custom variable OFF',
      Nav.HandleAction(gaConfirm));
    AssertEquals('Custom variable grid cell disabled', '0',
      goverlayform.FTweaksGrid.Cells[0, Row]);

    // Mutually exclusive latency options disable conflicting rows.
    goverlayform.FProtonVkd3dLowLatencyCheckBox.Checked := True;
    try
      Layout := Helper.BuildTweaksFocusLayout(goverlayform.FTweaksPaintBox);
      idx := FindFocusLayoutItem(Layout, 'tweak:23');
      AssertTrue('Conflicting low-latency row present in layout', idx >= 0);
      AssertFalse('Conflicting low-latency row is disabled', Layout[idx].Enabled);
      Nav.FocusVirtualTargetExplicit(Provider, 'tweak:23');
      AssertEquals('Disabled conflicting row cannot receive focus', '',
        Nav.FocusedVirtualTargetKey);
    finally
      goverlayform.FProtonVkd3dLowLatencyCheckBox.Checked := False;
    end;

    // Master OFF disables all virtual rows; native master toggle remains usable.
    MasterToggle.Checked := False;
    Layout := Helper.BuildTweaksFocusLayout(goverlayform.FTweaksPaintBox);
    idx := FindFocusLayoutItem(Layout, 'tweak:0');
    AssertTrue('Tweaks row present in layout when master OFF', idx >= 0);
    AssertFalse('Tweaks row disabled when master OFF', Layout[idx].Enabled);
    Nav.FocusVirtualTargetExplicit(Provider, 'tweak:0');
    AssertEquals('Master OFF blocks virtual row focus', '',
      Nav.FocusedVirtualTargetKey);

    Nav.FocusControlExplicit(MasterToggle);
    AssertTrue('Master toggle remains focusable and actionable',
      Nav.HandleAction(gaConfirm));
    AssertTrue('Master toggle turned ON by confirm', MasterToggle.Checked);
    AssertTrue('D-Pad moves from native master toggle into virtual rows',
      Nav.HandleAction(gaDown));
    AssertTrue('Focus reached a virtual tweak row from master toggle',
      Nav.FocusedVirtualTargetKey <> '');
  finally
    goverlayform.autoSaveTimer.Enabled := False;
    if Assigned(Nav) then
    begin
      Nav.ActiveWindowOverride := -1;
      Nav.NotifyDisconnected;
      Nav.NotifyRealMouseMove;
    end;
    goverlayform.FProtonVkd3dLowLatencyCheckBox.Checked := False;
    if AddedRow >= 0 then
    begin
      if goverlayform.FTweaksGrid.RowCount > AddedRow then
        goverlayform.FTweaksGrid.DeleteRow(AddedRow);
    end;
    goverlayform.FTweaksScrollPos := OrigScroll;
    goverlayform.gamesLabelClick(nil);
  end;
end;

procedure TGoverlayGuiTests.TestGamepadLaunchArgsVirtualRows;
var
  Nav: TGamepadNavManager;
  Helper: TTweaksMD3Helper;
  Provider: TGamepadFocusProvider;
  Layout: TTweakFocusLayout;
  idx, ArgRow, CustomArgRow, CmdRow, i: Integer;
  OrigArgCell: string;
  DummyDesc: string;
  PrevKey: string;
  GamemodeRow: Integer;
  OrigArgsScroll: Integer;
begin
  Nav := goverlayform.FGamepadNav;
  Helper := TTweaksMD3Helper(goverlayform.FTweaksHelper);
  AssertNotNull('FGamepadNav assigned', Nav);
  AssertNotNull('Tweaks helper assigned', Helper);
  CustomArgRow := -1;
  CmdRow := -1;
  OrigArgsScroll := goverlayform.FArgsScrollPos;
  try
    Nav.NotifyDisconnected;
    NavigateTweaksTab;
    goverlayform.FTweaksMasterToggle.Checked := True;
    goverlayform.FArgsScrollPos := 0;
    goverlayform.goverlayPageControl.ActivePage := goverlayform.launchArgsTabSheet;
    goverlayform.launchArgsTabSheetShow(nil);
    Application.ProcessMessages;

    Provider := Helper.ArgsFocusProvider;
    AssertNotNull('Args focus provider registered', Provider);
    Nav.ActiveWindowOverride := 1;
    AssertTrue('Gamepad action activates launch args navigation',
      Nav.HandleAction(gaDown));

    ArgRow := -1;
    GamemodeRow := -1;
    for i := 1 + TWEAK_ROW_COUNT to goverlayform.FTweaksGrid.RowCount - 1 do
    begin
      if (goverlayform.FTweaksGrid.Cells[1, i] = TweakCategoryName(TWEAK_CAT_ARGS)) and
         SameText(goverlayform.FTweaksGrid.Cells[2, i], '-novid') then
        ArgRow := i;
      if (goverlayform.FTweaksGrid.Cells[1, i] = TweakCategoryName(TWEAK_CAT_WRAPPERS)) and
         SameText(goverlayform.FTweaksGrid.Cells[2, i], 'gamemoderun') then
        GamemodeRow := i;
    end;
    AssertTrue('Predefined -novid row exists', ArgRow >= 0);
    OrigArgCell := goverlayform.FTweaksGrid.Cells[0, ArgRow];

    Layout := Helper.BuildArgsFocusLayout(goverlayform.FArgsPaintBox);
    for i := 0 to PREDEFINED_ARG_COUNT - 1 do
      AssertTrue('Layout exposes predefined argument ' + IntToStr(i),
        FindFocusLayoutItem(Layout, 'arg:pre:' + IntToStr(i)) >= 0);

    goverlayform.autoSaveTimer.Enabled := False;
    goverlayform.FTweaksGrid.Cells[0, ArgRow] := '0';
    Nav.FocusVirtualTargetExplicit(Provider, 'arg:pre:0');
    AssertEquals('Predefined argument focused', 'arg:pre:0',
      Nav.FocusedVirtualTargetKey);
    AssertTrue('Confirm toggles predefined argument ON',
      Nav.HandleAction(gaConfirm));
    AssertEquals('Predefined -novid grid cell ON', '1',
      goverlayform.FTweaksGrid.Cells[0, ArgRow]);
    AssertEquals('Argument toggle auto-saves -novid=1', '1',
      ReadBgmodConf('Args', '-novid'));
    AssertTrue('Confirm toggles predefined argument OFF',
      Nav.HandleAction(gaConfirm));
    AssertEquals('Predefined -novid grid cell OFF', '0',
      goverlayform.FTweaksGrid.Cells[0, ArgRow]);

    PrevKey := Nav.FocusedVirtualTargetKey;
    AssertTrue('D-Pad moves between launch args rows', Nav.HandleAction(gaRight));
    AssertTrue('D-Pad selected another launch args row',
      (Nav.FocusedVirtualTargetKey <> '') and
      (Nav.FocusedVirtualTargetKey <> PrevKey));

    // Add custom argument row.
    CustomArgRow := goverlayform.FTweaksGrid.RowCount;
    goverlayform.FTweaksGrid.RowCount := CustomArgRow + 1;
    goverlayform.FTweaksGrid.Cells[0, CustomArgRow] := '0';
    goverlayform.FTweaksGrid.Cells[1, CustomArgRow] := TweakCategoryName(TWEAK_CAT_ARGS);
    goverlayform.FTweaksGrid.Cells[2, CustomArgRow] := '+gamepad_test_arg';
    goverlayform.FTweaksGrid.Cells[3, CustomArgRow] := 'Local';

    // Add ordered pre-launch command row.
    CmdRow := CustomArgRow + 1;
    goverlayform.FTweaksGrid.RowCount := CmdRow + 1;
    goverlayform.FTweaksGrid.Cells[0, CmdRow] := '0';
    goverlayform.FTweaksGrid.Cells[1, CmdRow] := TweakCategoryName(TWEAK_CAT_PRELAUNCH);
    goverlayform.FTweaksGrid.Cells[2, CmdRow] := 'echo gamepad_test';
    goverlayform.FTweaksGrid.Cells[3, CmdRow] := 'Local';

    Layout := Helper.BuildArgsFocusLayout(goverlayform.FArgsPaintBox);
    AssertTrue('Layout exposes custom argument row',
      FindFocusLayoutItem(Layout, 'arg:custom:' + IntToStr(CustomArgRow)) >= 0);
    AssertTrue('Layout exposes ordered command row',
      FindFocusLayoutItem(Layout, 'cmd:' + IntToStr(TWEAK_CAT_PRELAUNCH) + ':' +
        IntToStr(CmdRow)) >= 0);

    Nav.FocusVirtualTargetExplicit(Provider,
      'arg:custom:' + IntToStr(CustomArgRow));
    AssertEquals('Custom argument row focused',
      'arg:custom:' + IntToStr(CustomArgRow), Nav.FocusedVirtualTargetKey);
    AssertTrue('Confirm toggles custom argument ON',
      Nav.HandleAction(gaConfirm));
    AssertEquals('Custom argument grid cell ON', '1',
      goverlayform.FTweaksGrid.Cells[0, CustomArgRow]);

    Nav.FocusVirtualTargetExplicit(Provider,
      'cmd:' + IntToStr(TWEAK_CAT_PRELAUNCH) + ':' + IntToStr(CmdRow));
    AssertEquals('Ordered command row focused',
      'cmd:' + IntToStr(TWEAK_CAT_PRELAUNCH) + ':' + IntToStr(CmdRow),
      Nav.FocusedVirtualTargetKey);
    AssertTrue('Confirm toggles ordered command ON',
      Nav.HandleAction(gaConfirm));
    AssertEquals('Ordered command grid cell ON', '1',
      goverlayform.FTweaksGrid.Cells[0, CmdRow]);

    if (GamemodeRow >= 0) and (not goverlayform.IsGamemodeInstalled) then
    begin
      Layout := Helper.BuildArgsFocusLayout(goverlayform.FArgsPaintBox);
      idx := FindFocusLayoutItem(Layout,
        'cmd:' + IntToStr(TWEAK_CAT_WRAPPERS) + ':' + IntToStr(GamemodeRow));
      AssertTrue('Gamemode wrapper row present in layout', idx >= 0);
      AssertFalse('Gamemode wrapper row disabled when not installed',
        Layout[idx].Enabled);
    end;
  finally
    goverlayform.autoSaveTimer.Enabled := False;
    if Assigned(Nav) then
    begin
      Nav.ActiveWindowOverride := -1;
      Nav.NotifyDisconnected;
      Nav.NotifyRealMouseMove;
    end;
    if CmdRow >= 0 then
    begin
      if goverlayform.FTweaksGrid.RowCount > CmdRow then
        goverlayform.FTweaksGrid.DeleteRow(CmdRow);
    end;
    if CustomArgRow >= 0 then
    begin
      if goverlayform.FTweaksGrid.RowCount > CustomArgRow then
        goverlayform.FTweaksGrid.DeleteRow(CustomArgRow);
    end;
    if ArgRow >= 0 then
      goverlayform.FTweaksGrid.Cells[0, ArgRow] := OrigArgCell;
    goverlayform.FArgsScrollPos := OrigArgsScroll;
    goverlayform.gamesLabelClick(nil);
  end;
end;

procedure TGoverlayGuiTests.TestGamepadTweaksEnsureVisibleAndInvalidation;
var
  Nav: TGamepadNavManager;
  Helper: TTweaksMD3Helper;
  Provider: TGamepadFocusProvider;
  Layout: TTweakFocusLayout;
  idx: Integer;
  OrigScroll: Integer;
  R: TRect;
  ExpTL, ExpBR: TPoint;
begin
  Nav := goverlayform.FGamepadNav;
  Helper := TTweaksMD3Helper(goverlayform.FTweaksHelper);
  AssertNotNull('FGamepadNav assigned', Nav);
  AssertNotNull('Tweaks helper assigned', Helper);
  OrigScroll := goverlayform.FTweaksScrollPos;
  try
    Nav.NotifyDisconnected;
    NavigateTweaksTab;
    goverlayform.FTweaksMasterToggle.Checked := True;
    goverlayform.LoadTweaksFromFGMod;
    goverlayform.TweaksMD3Paint(goverlayform.FTweaksPaintBox);
    Application.ProcessMessages;

    Provider := Helper.TweaksFocusProvider;
    AssertNotNull('Tweaks focus provider registered', Provider);
    goverlayform.FTweaksScrollPos := 0;
    goverlayform.FTweaksScrollBar.Position := 0;
    Nav.ActiveWindowOverride := 1;
    AssertTrue('Gamepad action activates tweaks navigation',
      Nav.HandleAction(gaDown));

    Nav.FocusVirtualTargetExplicit(Provider, 'tweak:44');
    AssertEquals('Off-screen bottom row focused', 'tweak:44',
      Nav.FocusedVirtualTargetKey);
    AssertTrue('Focusing off-screen row scrolls Tweaks down',
      goverlayform.FTweaksScrollPos > 0);
    Layout := Helper.BuildTweaksFocusLayout(goverlayform.FTweaksPaintBox);
    idx := FindFocusLayoutItem(Layout, 'tweak:44');
    AssertTrue('Focused bottom row present in layout', idx >= 0);
    R := Layout[idx].Rect;
    AssertTrue('Focused row visible inside paintbox viewport',
      (R.Top >= 0) and (R.Bottom <= goverlayform.FTweaksPaintBox.ClientHeight));

    AssertTrue('Focus ring visible after auto-scroll', Nav.FocusRing.Visible);
    ExpTL := goverlayform.ScreenToClient(
      goverlayform.FTweaksPaintBox.ClientToScreen(R.TopLeft));
    ExpBR := goverlayform.ScreenToClient(
      goverlayform.FTweaksPaintBox.ClientToScreen(R.BottomRight));
    AssertEquals('Focus ring top aligns with scrolled row',
      ExpTL.Y, Nav.FocusRing.TargetRect.Top);
    AssertEquals('Focus ring bottom aligns with scrolled row',
      ExpBR.Y, Nav.FocusRing.TargetRect.Bottom);

    // Turning the master toggle OFF invalidates stale virtual focus.
    goverlayform.autoSaveTimer.Enabled := False;
    goverlayform.FTweaksMasterToggle.Checked := False;
    goverlayform.TweaksMasterToggleChange(goverlayform.FTweaksMasterToggle);
    AssertEquals('Master OFF clears focused virtual row', '',
      Nav.FocusedVirtualTargetKey);
    AssertFalse('Master OFF hides focus ring', Nav.FocusRing.Visible);

    // Re-enable and refocus, then switch tabs to ensure real provider clears.
    goverlayform.FTweaksMasterToggle.Checked := True;
    goverlayform.TweaksMasterToggleChange(goverlayform.FTweaksMasterToggle);
    Nav.FocusVirtualTargetExplicit(Provider, 'tweak:0');
    AssertEquals('Virtual row refocused after master ON', 'tweak:0',
      Nav.FocusedVirtualTargetKey);
    goverlayform.mangohudLabelClick(nil);
    Application.ProcessMessages;
    AssertEquals('Leaving Tweaks tab clears real virtual focus', '',
      Nav.FocusedVirtualTargetKey);
    AssertFalse('Focus ring hidden after leaving Tweaks tab',
      Nav.FocusRing.Visible);
  finally
    goverlayform.autoSaveTimer.Enabled := False;
    if Assigned(Nav) then
    begin
      Nav.ActiveWindowOverride := -1;
      Nav.NotifyDisconnected;
      Nav.NotifyRealMouseMove;
    end;
    goverlayform.FTweaksScrollPos := OrigScroll;
    if Assigned(goverlayform.FTweaksScrollBar) then
      goverlayform.FTweaksScrollBar.Position := OrigScroll;
    goverlayform.FTweaksMasterToggle.Checked := False;
    goverlayform.gamesLabelClick(nil);
  end;
end;

procedure TGoverlayGuiTests.TestMangoHudEnginePillPositionThemeAndTabSwitching;
var
  OrigEngine: TMangoHudEngine;
  OrigTheme: TThemeMode;
  OrigRuntimeProfile: Boolean;
  OrigMockNext: Integer;
  Panel: TPanel;
begin
  OrigEngine := goverlayform.FMangoHudEngine;
  OrigTheme := CurrentTheme;
  OrigRuntimeProfile := goverlayform.FRuntimeProfile;
  OrigMockNext := goverlayform.FMockMangoHudNextInstalled;
  Panel := TPanel.Create(nil);
  try
    goverlayform.FMockMangoHudNextInstalled := 1;
    goverlayform.FRuntimeProfile := True;
    goverlayform.FActiveGameName := 'EnginePillTestGame';
    goverlayform.FActiveGamePath := '/tmp/EnginePillTestGame';
    goverlayform.FActiveGameIsNonSteam := True;
    goverlayform.FActiveGameAppId := '';

    goverlayform.FMangoHudEnginePill.SetEngine(mheClassic, True);
    goverlayform.mangohudLabelClick(nil);
    Application.ProcessMessages;

    AssertTrue('Engine pill visible on MangoHud tab', goverlayform.FMangoHudEnginePill.Visible);
    AssertTrue('Profile pill visible on MangoHud tab', goverlayform.FGameProfilePill.Visible);
    AssertTrue('Engine pill positioned left of profile pill',
      goverlayform.FMangoHudEnginePill.ContainerPanel.Left + goverlayform.FMangoHudEnginePill.ContainerPanel.Width <
      goverlayform.FGameProfilePill.ContainerPanel.Left);
    AssertFalse('Profile pill unlocked in Classic mode', goverlayform.FGameProfilePill.LockedToGlobal);
    AssertTrue('Classic presetTabSheet visible', goverlayform.presetTabSheet.TabVisible);
    AssertTrue('PasPlot tab visible in Classic', goverlayform.benchmarksTabSheet.TabVisible);
    AssertTrue('PasPlot tab positioned right of Extras in Classic',
      goverlayform.benchmarksTabSheet.PageIndex > goverlayform.extrasTabSheet.PageIndex);
    AssertFalse('Next PresetTabSheet hidden in Classic', goverlayform.nextPresetTabSheet.TabVisible);
    AssertFalse('Next DesignerTabSheet hidden in Classic', goverlayform.nextDesignerTabSheet.TabVisible);
    AssertFalse('Next SettingsTabSheet hidden in Classic', goverlayform.nextSettingsTabSheet.TabVisible);

    // Switch to Next via pill
    goverlayform.FMangoHudEnginePill.PerformNextClick;
    Application.ProcessMessages;

    AssertTrue('Engine switched to mheNext', goverlayform.FMangoHudEngine = mheNext);
    AssertTrue('Next PresetTabSheet visible', goverlayform.nextPresetTabSheet.TabVisible);
    AssertTrue('Next DesignerTabSheet visible', goverlayform.nextDesignerTabSheet.TabVisible);
    AssertTrue('Next SettingsTabSheet visible', goverlayform.nextSettingsTabSheet.TabVisible);
    AssertTrue('PasPlot tab visible in Next', goverlayform.benchmarksTabSheet.TabVisible);
    AssertEquals('PasPlot tab caption in Next', 'PasPlot', goverlayform.benchmarksTabSheet.Caption);
    AssertTrue('PasPlot tab positioned right of Options in Next',
      goverlayform.benchmarksTabSheet.PageIndex > goverlayform.nextSettingsTabSheet.PageIndex);
    AssertTrue('Next PresetTabSheet active after switching engine',
      goverlayform.goverlayPageControl.ActivePage = goverlayform.nextPresetTabSheet);

    // Activate PasPlot tab in Next mode and verify dock/pill visibility
    goverlayform.goverlayPageControl.ActivePage := goverlayform.benchmarksTabSheet;
    Application.ProcessMessages;
    if Assigned(goverlayform.FFADock) then
      AssertFalse('FFADock hidden on PasPlot tab in Next', goverlayform.FFADock.Visible);
    AssertTrue('Engine pill remains visible on PasPlot tab in Next', goverlayform.FMangoHudEnginePill.Visible);
    goverlayform.goverlayPageControl.ActivePage := goverlayform.nextPresetTabSheet;
    Application.ProcessMessages;
    AssertFalse('Classic presetTabSheet hidden in Next', goverlayform.presetTabSheet.TabVisible);
    AssertTrue('Profile pill locked to Global in Next mode', goverlayform.FGameProfilePill.LockedToGlobal);
    AssertTrue('GetMangoHudLaunchEnv uses MANGOHUD_NEXT=1 and DISABLE_MANGOHUD=1',
      (Pos('MANGOHUD_NEXT=1', goverlayform.GetMangoHudLaunchEnv) > 0) and
      (Pos('DISABLE_MANGOHUD=1', goverlayform.GetMangoHudLaunchEnv) > 0));

    // Theme refresh keeps Tag=9999 and visibility
    goverlayform.themeMenuItemClick(nil);
    AssertEquals('Engine pill keeps Tag=9999 after theme switch', 9999,
      goverlayform.FMangoHudEnginePill.ContainerPanel.Tag);
    AssertTrue('Engine pill remains visible after theme switch', goverlayform.FMangoHudEnginePill.Visible);

    // Engine pill hidden on MangoHud tab when mangohud-next is not installed
    goverlayform.FMockMangoHudNextInstalled := 0;
    goverlayform.UpdateMangoHudEnginePillUI;
    AssertFalse('Engine pill hidden on MangoHud tab when mangohud-next is not installed',
      goverlayform.FMangoHudEnginePill.Visible);
    goverlayform.FMockMangoHudNextInstalled := 1;
    goverlayform.UpdateMangoHudEnginePillUI;
    AssertTrue('Engine pill visible again when mangohud-next is installed',
      goverlayform.FMangoHudEnginePill.Visible);

    // Leaving MangoHud hides engine pill and unlocks profile pill
    goverlayform.gamesLabelClick(nil);
    Application.ProcessMessages;
    AssertFalse('Engine pill hidden on Games tab', goverlayform.FMangoHudEnginePill.Visible);
    AssertFalse('Profile pill unlocked outside MangoHud', goverlayform.FGameProfilePill.LockedToGlobal);
  finally
    goverlayform.FMockMangoHudNextInstalled := OrigMockNext;
    if CurrentTheme <> OrigTheme then
      goverlayform.themeMenuItemClick(nil);
    goverlayform.FMangoHudEnginePill.SetEngine(OrigEngine, True);
    goverlayform.FRuntimeProfile := OrigRuntimeProfile;
    goverlayform.FActiveGameName := '';
    goverlayform.gamesLabelClick(nil);
    Panel.Free;
  end;
end;

procedure TGoverlayGuiTests.TestMangoHudNextPresetsYamlAndCustomMode;
var
  OrigEngine: TMangoHudEngine;
  YamlPath, StatePath: string;
  SL: TStringList;
begin
  OrigEngine := goverlayform.FMangoHudEngine;
  YamlPath := TConfigManager.GetMangoHudNextYamlPath;
  StatePath := TConfigManager.GetMangoHudNextStatePath;
  SL := TStringList.Create;
  try
    if FileExists(YamlPath) then DeleteFile(YamlPath);
    if FileExists(StatePath) then DeleteFile(StatePath);

    goverlayform.FMangoHudEnginePill.SetEngine(mheNext, True);
    goverlayform.mangohudLabelClick(nil);
    Application.ProcessMessages;

    goverlayform.FMangoHudNextUi.SelectPreset(mnpFpsOnly);
    goverlayform.FMangoHudNextUi.FlushPendingAutosave;
    Application.ProcessMessages;
    AssertTrue('MangoHud.yml created by Next preset', FileExists(YamlPath));
    SL.LoadFromFile(YamlPath);
    AssertTrue('FPS Only preset emits FPS metric', Pos('FPS', SL.Text) > 0);
    AssertFalse('FPS Only preset omits frametime graph', Pos('FRAMETIMES', SL.Text) > 0);

    // Color theme selection updates YAML and repaints cleanly
    goverlayform.FMangoHudNextUi.SelectColorTheme(mncGoverlay);
    goverlayform.FMangoHudNextUi.FlushPendingAutosave;
    Application.ProcessMessages;
    SL.LoadFromFile(YamlPath);
    AssertTrue('Goverlay color theme writes c0c0c0 into MangoHud.yml',
      Pos('c0c0c0', SL.Text) > 0);

    goverlayform.themeMenuItemClick(nil);
    goverlayform.themeMenuItemClick(nil);

    // Custom YAML preservation
    goverlayform.FMangoHudNextUi.SetCustomYamlMode(True);
    SL.Text := '# custom manual yaml' + LineEnding + 'options:' + LineEnding + '  font_size: 30' + LineEnding;
    SL.SaveToFile(YamlPath);
    goverlayform.FMangoHudNextUi.SaveConfig;
    SL.LoadFromFile(YamlPath);
    AssertTrue('Custom YAML preserves manual edits on SaveConfig', Pos('font_size: 30', SL.Text) > 0);
  finally
    goverlayform.FMangoHudNextUi.SetCustomYamlMode(False);
    goverlayform.FMangoHudEnginePill.SetEngine(OrigEngine, True);
    goverlayform.gamesLabelClick(nil);
    SL.Free;
  end;
end;

procedure TGoverlayGuiTests.TestMangoHudNextMissingDependencyBanner;
var
  OrigEngine: TMangoHudEngine;
  OrigMockClassic, OrigMockNext: Integer;
begin
  OrigEngine := goverlayform.FMangoHudEngine;
  OrigMockClassic := goverlayform.FMockMangoHudInstalled;
  OrigMockNext := goverlayform.FMockMangoHudNextInstalled;
  try
    goverlayform.FMockMangoHudInstalled := 1;
    goverlayform.FMockMangoHudNextInstalled := 0;

    goverlayform.FMangoHudEnginePill.SetEngine(mheNext, True);
    goverlayform.mangohudLabelClick(nil);
    Application.ProcessMessages;

    AssertTrue('Next missing banner visible when Next mocked missing',
      Assigned(goverlayform.FMangoHudNextMissingBanner) and goverlayform.FMangoHudNextMissingBanner.Visible);

    // Switching to Classic (mocked installed) hides Next banner
    goverlayform.FMangoHudEnginePill.PerformClassicClick;
    Application.ProcessMessages;
    AssertFalse('Next missing banner hidden in Classic mode',
      Assigned(goverlayform.FMangoHudNextMissingBanner) and goverlayform.FMangoHudNextMissingBanner.Visible);

    // Mock Next installed and switch back
    goverlayform.FMockMangoHudNextInstalled := 1;
    goverlayform.FMangoHudEnginePill.PerformNextClick;
    Application.ProcessMessages;
    AssertFalse('Next missing banner hidden when Next mocked installed',
      Assigned(goverlayform.FMangoHudNextMissingBanner) and goverlayform.FMangoHudNextMissingBanner.Visible);
  finally
    goverlayform.FMockMangoHudInstalled := OrigMockClassic;
    goverlayform.FMockMangoHudNextInstalled := OrigMockNext;
    goverlayform.FMangoHudEnginePill.SetEngine(OrigEngine, True);
    goverlayform.gamesLabelClick(nil);
  end;
end;

procedure TGoverlayGuiTests.TestMangoHudNextChipBorderInspector;
var
  OrigEngine: TMangoHudEngine;
  YamlPath: string;
  SL: TStringList;
  Doc: TMhDesignerDoc;
  W: TMhWindow;
  Sec: TMhSection;
  Row: TMhRow;
  wi, si, ri, ci, FoundW, FoundS, FoundR, FoundC: Integer;
begin
  OrigEngine := goverlayform.FMangoHudEngine;
  YamlPath := TConfigManager.GetMangoHudNextYamlPath;
  SL := TStringList.Create;
  try
    goverlayform.FMangoHudEnginePill.SetEngine(mheNext, True);
    goverlayform.mangohudLabelClick(nil);
    Application.ProcessMessages;

    goverlayform.FMangoHudNextUi.SelectPreset(mnpDefault);
    goverlayform.FMangoHudNextUi.InsertPaletteChip('gpu_temp');
    Application.ProcessMessages;

    // Locate the inserted GPU.TEMP chip and select it on the canvas so the
    // Chip Inspector (with border controls) is synced to it.
    Doc := goverlayform.FMangoHudNextUi.Config.DesignerDoc;
    FoundW := -1; FoundS := -1; FoundR := -1; FoundC := -1;
    for wi := 0 to Doc.WindowCount - 1 do
    begin
      W := Doc.Windows[wi];
      for si := 0 to W.SectionCount - 1 do
      begin
        Sec := W.Sections[si];
        for ri := 0 to Sec.RowCount - 1 do
        begin
          Row := Sec.Rows[ri];
          for ci := 0 to Row.ChipCount - 1 do
            if Row.Chips[ci].MetricKey = 'GPU.TEMP' then
            begin
              FoundW := wi; FoundS := si; FoundR := ri; FoundC := ci;
            end;
        end;
      end;
    end;
    AssertTrue('GPU.TEMP chip present for border editing', FoundC >= 0);
    goverlayform.FMangoHudNextUi.CanvasCtrl.Select(FoundW, FoundS, FoundR, FoundC);
    Application.ProcessMessages;

    AssertTrue('Border top toggle visible in Chip Inspector',
      Assigned(goverlayform.FMangoHudNextUi.GetChipBorderButton(0)) and
      goverlayform.FMangoHudNextUi.GetChipBorderButton(0).Visible);
    AssertTrue('Border color edit visible in Chip Inspector',
      Assigned(goverlayform.FMangoHudNextUi.ChipBorderColorEdit) and
      goverlayform.FMangoHudNextUi.ChipBorderColorEdit.Visible);
    AssertTrue('Border thickness spin visible in Chip Inspector',
      Assigned(goverlayform.FMangoHudNextUi.ChipBorderThickSpin) and
      goverlayform.FMangoHudNextUi.ChipBorderThickSpin.Visible);

    goverlayform.FMangoHudNextUi.ChipBorderColorEdit.Text := 'ff8800';
    goverlayform.FMangoHudNextUi.ChipBorderThickSpin.Value := 3;
    goverlayform.FMangoHudNextUi.GetChipBorderButton(0).Click;
    Application.ProcessMessages;
    goverlayform.FMangoHudNextUi.FlushPendingAutosave;
    Application.ProcessMessages;

    AssertTrue('MangoHud.yml written after border edit', FileExists(YamlPath));
    SL.LoadFromFile(YamlPath);
    AssertTrue('YAML carries scalar border: top', Pos('border: top', SL.Text) > 0);
    AssertTrue('YAML carries border_color', Pos('border_color: "ff8800"', SL.Text) > 0);
    AssertTrue('YAML carries border_thickness 3', Pos('border_thickness: 3', SL.Text) > 0);
  finally
    goverlayform.FMangoHudNextUi.SelectPreset(mnpDefault);
    goverlayform.FMangoHudNextUi.FlushPendingAutosave;
    goverlayform.FMangoHudEnginePill.SetEngine(OrigEngine, True);
    goverlayform.gamesLabelClick(nil);
    SL.Free;
  end;
end;

procedure TGoverlayGuiTests.TestMangoHudNextDesignerKeyboardShortcuts;
var
  OrigEngine: TMangoHudEngine;
  Doc: TMhDesignerDoc;
  W: TMhWindow;
  Sec: TMhSection;
  Row: TMhRow;
  wi, si, ri, ci, CountBefore: Integer;
  HitW, HitS, HitR, HitC, HitX, HitY: Integer;
  Found: Boolean;
  Evt: TKeyEvent;
  K: Word;

  procedure SendKey(AKey: Word; AShift: TShiftState);
  begin
    K := AKey;
    Evt := goverlayform.OnKeyDown;
    Evt(goverlayform, K, AShift);
  end;

  function CountGpuTempChips: Integer;
  var
    a, b, c, d: Integer;
  begin
    Result := 0;
    for a := 0 to Doc.WindowCount - 1 do
      for b := 0 to Doc.Windows[a].SectionCount - 1 do
        for c := 0 to Doc.Windows[a].Sections[b].RowCount - 1 do
          for d := 0 to Doc.Windows[a].Sections[b].Rows[c].ChipCount - 1 do
            if Doc.Windows[a].Sections[b].Rows[c].Chips[d].MetricKey = 'GPU.TEMP' then
              Inc(Result);
  end;

begin
  OrigEngine := goverlayform.FMangoHudEngine;
  try
    goverlayform.FMangoHudEnginePill.SetEngine(mheNext, True);
    goverlayform.mangohudLabelClick(nil);
    Application.ProcessMessages;
    goverlayform.goverlayPageControl.ActivePage :=
      goverlayform.FMangoHudNextUi.DesignerTabSheet;
    Application.ProcessMessages;

    goverlayform.FMangoHudNextUi.SelectPreset(mnpDefault);
    goverlayform.FMangoHudNextUi.InsertPaletteChip('gpu_temp');
    Application.ProcessMessages;
    Doc := goverlayform.FMangoHudNextUi.Config.DesignerDoc;
    CountBefore := CountGpuTempChips;
    AssertTrue('inserted GPU.TEMP chip present for keyboard test', CountBefore >= 1);

    // Select the inserted chip so the inspector shows the border controls
    HitW := -1; HitS := -1; HitR := -1; HitC := -1;
    for wi := 0 to Doc.WindowCount - 1 do
      for si := 0 to Doc.Windows[wi].SectionCount - 1 do
        for ri := 0 to Doc.Windows[wi].Sections[si].RowCount - 1 do
          for ci := 0 to Doc.Windows[wi].Sections[si].Rows[ri].ChipCount - 1 do
            if Doc.Windows[wi].Sections[si].Rows[ri].Chips[ci].MetricKey = 'GPU.TEMP' then
            begin
              HitW := wi; HitS := si; HitR := ri; HitC := ci;
            end;
    AssertTrue('GPU.TEMP chip coordinates resolved for selection', HitC >= 0);
    goverlayform.FMangoHudNextUi.CanvasCtrl.Select(HitW, HitS, HitR, HitC);
    Application.ProcessMessages;

    // Realistic user path: focus sits in a text edit (e.g. palette search
    // or an inspector field), then the user clicks the chip on the canvas.
    goverlayform.FMangoHudNextUi.ChipBorderThickSpin.SetFocus;
    Application.ProcessMessages;

    // Find paint-box coordinates that hit some chip.
    HitX := -1; HitY := -1; Found := False;
    HitY := 0;
    while (HitY <= 600) and (not Found) do
    begin
      HitX := 0;
      while (HitX <= 900) and (not Found) do
      begin
        if goverlayform.FMangoHudNextUi.CanvasCtrl.HitTest(
             HitX, HitY, HitW, HitS, HitR, HitC) and (HitC >= 0) and
           (Doc.Windows[HitW].Sections[HitS].Rows[HitR].Chips[HitC].MetricKey = 'GPU.TEMP') then
          Found := True
        else
          Inc(HitX, 4);
      end;
      if not Found then Inc(HitY, 4);
    end;
    AssertTrue('canvas hit-test finds a chip to click', Found);
    goverlayform.FMangoHudNextUi.CanvasCtrl.PaintBoxMouseDown(
      nil, mbLeft, [], HitX, HitY);
    Application.ProcessMessages;
    AssertTrue('canvas click moves focus off text controls, active=' +
      IfThen(Assigned(Screen.ActiveControl), Screen.ActiveControl.ClassName, '<nil>'),
      not Assigned(Screen.ActiveControl) or
      not ((Screen.ActiveControl is TEdit) or (Screen.ActiveControl is TSpinEdit) or
           (Screen.ActiveControl is TComboBox) or (Screen.ActiveControl is TMemo)));

    // Delete through the real form key path (the AppKeyDownHook chain),
    // not by calling the canvas handler directly.
    SendKey(46, []); // VK_DELETE
    Application.ProcessMessages;
    AssertEquals('Delete key removes the clicked chip',
      CountBefore - 1, CountGpuTempChips);

    // Ctrl+Z through the same path restores it.
    SendKey(Ord('Z'), [ssCtrl]);
    Application.ProcessMessages;
    AssertEquals('Ctrl+Z undoes the delete', CountBefore, CountGpuTempChips);

    // Ctrl+X cuts (removes, undoable) through the same path. The undo
    // above clears the canvas selection, so click the chip again first,
    // exactly as a user would.
    goverlayform.FMangoHudNextUi.CanvasCtrl.PaintBoxMouseDown(
      nil, mbLeft, [], HitX, HitY);
    Application.ProcessMessages;
    SendKey(Ord('X'), [ssCtrl]);
    Application.ProcessMessages;
    AssertEquals('Ctrl+X cuts the selected chip',
      CountBefore - 1, CountGpuTempChips);

    SendKey(Ord('Z'), [ssCtrl]);
    Application.ProcessMessages;
    AssertEquals('Ctrl+Z undoes the cut', CountBefore, CountGpuTempChips);

    // Ctrl+C copies without mutating; Delete removes; Ctrl+V pastes back.
    goverlayform.FMangoHudNextUi.CanvasCtrl.PaintBoxMouseDown(
      nil, mbLeft, [], HitX, HitY);
    Application.ProcessMessages;
    SendKey(Ord('C'), [ssCtrl]);
    Application.ProcessMessages;
    AssertEquals('Ctrl+C does not mutate the document',
      CountBefore, CountGpuTempChips);
    SendKey(46, []); // VK_DELETE
    Application.ProcessMessages;
    AssertEquals('Delete after copy removes the chip',
      CountBefore - 1, CountGpuTempChips);
    SendKey(Ord('V'), [ssCtrl]);
    Application.ProcessMessages;
    AssertEquals('Ctrl+V pastes the copied chip back',
      CountBefore, CountGpuTempChips);
    SendKey(Ord('Z'), [ssCtrl]);
    Application.ProcessMessages;
    AssertEquals('Ctrl+Z undoes the paste',
      CountBefore - 1, CountGpuTempChips);
  finally
    goverlayform.FMangoHudNextUi.SelectPreset(mnpDefault);
    goverlayform.FMangoHudNextUi.FlushPendingAutosave;
    goverlayform.FMangoHudEnginePill.SetEngine(OrigEngine, True);
    goverlayform.gamesLabelClick(nil);
  end;
end;

procedure TGoverlayGuiTests.TestMangoHudNextMuralNavigation;
var
  OrigEngine: TMangoHudEngine;
  Nav: TGamepadNavManager;
  List: TList;
  Evt: TKeyEvent;
  K: Word;
  Handled: Boolean;
  FocusBefore, FocusAfter: string;
  PanelClean, PanelCompact, PanelTelemetry, Panel: TPanel;
  i, RowTop, RowCards: Integer;
  ThemeId: string;

  procedure SendKey(AKey: Word; AShift: TShiftState);
  begin
    K := AKey;
    Evt := goverlayform.OnKeyDown;
    Evt(goverlayform, K, AShift);
  end;

begin
  OrigEngine := goverlayform.FMangoHudEngine;
  Nav := goverlayform.FGamepadNav;
  List := TList.Create;
  try
    goverlayform.FMangoHudEnginePill.SetEngine(mheNext, True);
    goverlayform.mangohudLabelClick(nil);
    Application.ProcessMessages;
    goverlayform.FMangoHudNextUi.ReloadThemes;
    Application.ProcessMessages;

    // Scrollbar: visible with proportional range at default window size.
    AssertTrue('mural vertical scrollbar visible when content exceeds viewport',
      goverlayform.FMangoHudNextUi.MuralScrollBox.VertScrollBar.Visible);
    AssertTrue('scrollbar range exceeds page size',
      goverlayform.FMangoHudNextUi.MuralScrollBox.VertScrollBar.Range >
      goverlayform.FMangoHudNextUi.MuralScrollBox.VertScrollBar.Page);

    // Density: at least three horizontal cards share the first row at default width.
    PanelClean := goverlayform.FMangoHudNextUi.GetMuralCardPanel('horizontal-clean');
    PanelCompact := goverlayform.FMangoHudNextUi.GetMuralCardPanel('horizontal-compact-ribbon');
    PanelTelemetry := goverlayform.FMangoHudNextUi.GetMuralCardPanel('horizontal-telemetry-deck');
    AssertTrue('mural card panels resolve for layout asserts',
      Assigned(PanelClean) and Assigned(PanelCompact) and Assigned(PanelTelemetry));
    RowTop := PanelClean.Top;
    RowCards := 0;
    for i := 0 to goverlayform.FMangoHudNextUi.MuralVisibleCardCount - 1 do
    begin
      ThemeId := goverlayform.FMangoHudNextUi.GetMuralCardThemeId(i);
      Panel := goverlayform.FMangoHudNextUi.GetMuralCardPanel(ThemeId);
      if Assigned(Panel) and (Panel.Top = RowTop) then
        Inc(RowCards);
    end;
    AssertTrue('at least 3 horizontal cards share the first row', RowCards >= 3);

    // Wheel over the mural scrolls via the forwarder.
    goverlayform.FMangoHudNextUi.MuralScrollBox.VertScrollBar.Position := 0;
    goverlayform.FMangoHudNextUi.MuralMouseWheelPublic(nil, [], -120, Point(10, 10), Handled);
    Application.ProcessMessages;
    AssertTrue('wheel delta handled', Handled);
    AssertTrue('wheel moved scrollbar down',
      goverlayform.FMangoHudNextUi.MuralScrollBox.VertScrollBar.Position > 0);
    goverlayform.FMangoHudNextUi.MuralScrollBox.VertScrollBar.Position := 0;

    // Keyboard focus: Home goes to stock-basic, Down moves, Enter applies.
    // Ensure focus is not in a text-entry control (keyboard mural nav is suppressed there).
    goverlayform.FMangoHudNextUi.MuralScrollBox.SetFocus;
    Application.ProcessMessages;
    SendKey(36, []); // VK_HOME
    Application.ProcessMessages;
    AssertTrue('keyboard nav mode active after Home', goverlayform.FMangoHudNextUi.MuralNavActive);
    AssertEquals('Home focuses stock-basic', STOCK_BASIC_THEME_ID,
      goverlayform.FMangoHudNextUi.MuralFocusThemeId);
    SendKey(40, []); // VK_DOWN
    Application.ProcessMessages;
    FocusAfter := goverlayform.FMangoHudNextUi.MuralFocusThemeId;
    AssertTrue('Down moves focus off stock-basic', FocusAfter <> STOCK_BASIC_THEME_ID);
    SendKey(13, []); // VK_RETURN
    Application.ProcessMessages;
    AssertEquals('Enter applies the focused theme',
      FocusAfter, goverlayform.FMangoHudNextUi.Config.ActiveTheme);

    // Mouse click clears keyboard-nav mode and updates active state in-place
    // without freeing the clicked card panel inside its own OnClick handler.
    PanelClean := goverlayform.FMangoHudNextUi.GetMuralCardPanel('horizontal-clean');
    AssertTrue('horizontal-clean panel exists before click', Assigned(PanelClean));
    if Assigned(PanelClean.OnMouseEnter) then
      PanelClean.OnMouseEnter(PanelClean);
    goverlayform.FMangoHudNextUi.MuralClickThemeCard('horizontal-clean');
    Application.ProcessMessages;
    AssertFalse('mouse click clears keyboard nav mode',
      goverlayform.FMangoHudNextUi.MuralNavActive);
    AssertEquals('mouse click applies its theme', 'horizontal-clean',
      goverlayform.FMangoHudNextUi.Config.ActiveTheme);
    AssertTrue('clicked card panel is preserved in-place',
      goverlayform.FMangoHudNextUi.GetMuralCardPanel('horizontal-clean') = PanelClean);

    // Filtering keeps card panels alive across filter changes (instant snap in GOVERLAY_TEST=1).
    goverlayform.FMangoHudNextUi.SetMuralFilter('minimal');
    Application.ProcessMessages;
    AssertTrue('stock-fps-only visible under minimal filter',
      Assigned(goverlayform.FMangoHudNextUi.GetMuralCardPanel('stock-fps-only')) and
      goverlayform.FMangoHudNextUi.GetMuralCardPanel('stock-fps-only').Visible);
    AssertFalse('stock-basic hidden under minimal filter',
      goverlayform.FMangoHudNextUi.GetMuralCardPanel('stock-basic').Visible);
    goverlayform.FMangoHudNextUi.SetMuralFilter('all');
    Application.ProcessMessages;
    AssertTrue('card panel instance reused across filter switches',
      goverlayform.FMangoHudNextUi.GetMuralCardPanel('horizontal-clean') = PanelClean);

    // Gamepad: collector includes card panels but not their graphic
    // children; directional move + confirm applies.
    Nav.ActiveWindowOverride := 1;
    Nav.CollectFocusableControls(goverlayform, List);
    AssertTrue('collector includes stock-basic panel',
      List.IndexOf(goverlayform.FMangoHudNextUi.GetMuralCardPanel(STOCK_BASIC_THEME_ID)) >= 0);
    PanelTelemetry := goverlayform.FMangoHudNextUi.GetMuralCardPanel('horizontal-telemetry-deck');
    AssertTrue('collector includes theme card panel',
      List.IndexOf(PanelTelemetry) >= 0);
    AssertTrue('collector excludes card preview image child',
      List.IndexOf(goverlayform.FMangoHudNextUi.GetMuralCardPanel(STOCK_BASIC_THEME_ID).Controls[0]) < 0);
    Nav.FocusControlExplicit(goverlayform.FMangoHudNextUi.GetMuralCardPanel(STOCK_BASIC_THEME_ID));
    Application.ProcessMessages;
    AssertTrue('gaDown handled from stock-basic panel', Nav.HandleAction(gaDown));
    AssertTrue('gamepad focus moved off stock-basic panel',
      Assigned(Nav.FocusedControl) and
      (Nav.FocusedControl <> goverlayform.FMangoHudNextUi.GetMuralCardPanel(STOCK_BASIC_THEME_ID)));
    Nav.FocusControlExplicit(PanelTelemetry);
    AssertTrue('gaConfirm handled on card panel', Nav.HandleAction(gaConfirm));
    Application.ProcessMessages;
    AssertEquals('gamepad confirm applies the focused card theme',
      'horizontal-telemetry-deck', goverlayform.FMangoHudNextUi.Config.ActiveTheme);
  finally
    if Assigned(Nav) then
    begin
      Nav.ActiveWindowOverride := -1;
      Nav.NotifyRealMouseMove;
    end;
    List.Free;
    goverlayform.FMangoHudNextUi.SetCustomYamlMode(False);
    goverlayform.FMangoHudNextUi.SelectPreset(mnpDefault);
    goverlayform.FMangoHudNextUi.FlushPendingAutosave;
    goverlayform.FMangoHudEnginePill.SetEngine(OrigEngine, True);
    goverlayform.gamesLabelClick(nil);
  end;
end;

procedure TGoverlayGuiTests.TestMangoHudNextThemesWallAndCustomMode;
var
  OrigEngine: TMangoHudEngine;
  OrigFormWidth: Integer;
  OrigFormHeight: Integer;
  SearchBefore: Integer;
  UserThemesDir, YamlPath, StatePath: string;
  SL: TStringList;
  TestSec: TMhSection;
  TestRow: TMhRow;
  TestChip: TMhChip;
  TestWin: TMhWindow;
  TestDoc: TMhDesignerDoc;
  MW, MH: Integer;
begin
  OrigEngine := goverlayform.FMangoHudEngine;
  OrigFormWidth := goverlayform.Width;
  OrigFormHeight := goverlayform.Height;
  UserThemesDir := TConfigManager.GetMangoHudNextUserThemesDir;
  YamlPath := TConfigManager.GetMangoHudNextYamlPath;
  StatePath := TConfigManager.GetMangoHudNextStatePath;
  SL := TStringList.Create;
  try
    if FileExists(YamlPath) then DeleteFile(YamlPath);
    if FileExists(StatePath) then DeleteFile(StatePath);

    goverlayform.FMangoHudEnginePill.SetEngine(mheNext, True);
    goverlayform.mangohudLabelClick(nil);
    Application.ProcessMessages;

    AssertTrue('Next Themes tab active on entering MangoHud Next',
      goverlayform.goverlayPageControl.ActivePage = goverlayform.nextPresetTabSheet);
    AssertTrue('Themes tab visible in Next', goverlayform.nextPresetTabSheet.TabVisible);
    AssertEquals('First Next subtab caption is Themes', 'Themes',
      goverlayform.nextPresetTabSheet.Caption);

    goverlayform.FMangoHudNextUi.ReloadThemes;
    AssertTrue('Bundled horizontal-clean discovered in UI registry',
      Assigned(goverlayform.FMangoHudNextUi.ThemeRegistry.FindById('horizontal-clean')));
    AssertTrue('Bundled horizontal-clean is editable in Designer',
      goverlayform.FMangoHudNextUi.ThemeRegistry.FindById('horizontal-clean').IsEditable);
    // Theme selection lives only on the Themes mural: no Browse All
    // strip/modal, no pickers duplicated in Designer or Settings.
    AssertTrue('Themes mural search visible',
      Assigned(goverlayform.FMangoHudNextUi.MuralSearchEdit) and
      goverlayform.FMangoHudNextUi.MuralSearchEdit.Visible);
    AssertTrue('Themes mural stock-basic card visible',
      Assigned(goverlayform.FMangoHudNextUi.GetMuralCardPanel(STOCK_BASIC_THEME_ID)) and
      goverlayform.FMangoHudNextUi.GetMuralCardPanel(STOCK_BASIC_THEME_ID).Visible);
    AssertEquals('Stock section removed from mural',
      '', goverlayform.FMangoHudNextUi.GetMuralHeaderCaption('stock'));
    AssertEquals('Builder Mode shows stock-basic as selected theme card',
      1, goverlayform.FMangoHudNextUi.VisibleThemeCardCount);
    AssertEquals('Builder Mode defaults to stock-basic theme',
      STOCK_BASIC_THEME_ID, goverlayform.FMangoHudNextUi.GetThemeCardId(0));
    AssertTrue('Bundled themes render as mural cards',
      goverlayform.FMangoHudNextUi.MuralVisibleCardCount >= 12);
    AssertTrue('vertical-racing-telemetry mural card present',
      Assigned(goverlayform.FMangoHudNextUi.GetMuralCardPanel('vertical-racing-telemetry')));
    AssertTrue('vertical-afterburner mural card present',
      Assigned(goverlayform.FMangoHudNextUi.GetMuralCardPanel('vertical-afterburner')));
    AssertTrue('vertical-greenapp mural card present',
      Assigned(goverlayform.FMangoHudNextUi.GetMuralCardPanel('vertical-greenapp')));
    AssertTrue('vertical-redadrenalin mural card present',
      Assigned(goverlayform.FMangoHudNextUi.GetMuralCardPanel('vertical-redadrenalin')));
    AssertTrue('vertical-redmond-bar mural card present',
      Assigned(goverlayform.FMangoHudNextUi.GetMuralCardPanel('vertical-redmond-bar')));

    // Verify RAPL CPU power warning banner visibility & permanent dismiss
    AssertTrue('RAPL power banner created', Assigned(goverlayform.FMangoHudNextUi.RaplPowerBanner));
    goverlayform.FMangoHudNextUi.Config.DismissRaplPowerBanner := False;
    goverlayform.FMangoHudNextUi.MockRaplPowerState := 0;
    goverlayform.FMangoHudNextUi.UpdateRaplPowerBanner;
    AssertTrue('RAPL power banner visible when energy_uj unreadable',
      goverlayform.FMangoHudNextUi.RaplPowerBanner.Visible);
    goverlayform.FMangoHudNextUi.MockRaplPowerState := 1;
    goverlayform.FMangoHudNextUi.UpdateRaplPowerBanner;
    AssertFalse('RAPL power banner hidden when energy_uj readable',
      goverlayform.FMangoHudNextUi.RaplPowerBanner.Visible);
    goverlayform.FMangoHudNextUi.MockRaplPowerState := 0;
    goverlayform.FMangoHudNextUi.UpdateRaplPowerBanner;
    goverlayform.FMangoHudNextUi.RaplDismissBtn.Click;
    AssertTrue('Hide forever sets DismissRaplPowerBanner',
      goverlayform.FMangoHudNextUi.Config.DismissRaplPowerBanner);
    AssertFalse('RAPL power banner hidden after Hide forever',
      goverlayform.FMangoHudNextUi.RaplPowerBanner.Visible);
    goverlayform.FMangoHudNextUi.Config.DismissRaplPowerBanner := False;
    goverlayform.FMangoHudNextUi.MockRaplPowerState := -1;
    goverlayform.FMangoHudNextUi.UpdateRaplPowerBanner;
    AssertTrue('horizontal-clean mural card present',
      goverlayform.FMangoHudNextUi.MuralCardIndexOfTheme('horizontal-clean') >= 0);
    AssertEquals('Vertical section header shows bundled count',
      'Vertical · 10', goverlayform.FMangoHudNextUi.GetMuralHeaderCaption('vertical'));
    AssertEquals('Horizontal section header shows bundled count',
      'Horizontal · 8', goverlayform.FMangoHudNextUi.GetMuralHeaderCaption('horizontal'));
    AssertTrue('Horizontal preview area is shorter than Vertical preview area',
      (goverlayform.FMangoHudNextUi.MuralCardImageHeight('horizontal-clean') >= 0) and
      (goverlayform.FMangoHudNextUi.MuralCardImageHeight('horizontal-clean') <
       goverlayform.FMangoHudNextUi.MuralCardImageHeight('vertical-minimal-stack')));
    AssertTrue('stock-basic appears at or before vertical-minimal-stack in mural',
      goverlayform.FMangoHudNextUi.GetMuralCardPanel(STOCK_BASIC_THEME_ID).Top <=
      goverlayform.FMangoHudNextUi.GetMuralCardPanel('vertical-minimal-stack').Top);
    AssertTrue('Vertical themes appear before Horizontal themes in mural',
      Assigned(goverlayform.FMangoHudNextUi.GetMuralCardPanel('vertical-minimal-stack')) and
      Assigned(goverlayform.FMangoHudNextUi.GetMuralCardPanel('horizontal-clean')) and
      (goverlayform.FMangoHudNextUi.GetMuralCardPanel('vertical-minimal-stack').Top <
       goverlayform.FMangoHudNextUi.GetMuralCardPanel('horizontal-clean').Top));
    SearchBefore := goverlayform.FMangoHudNextUi.MuralSearchEdit.Width;

    // Maximized window: mural expands to full tab width (no centered
    // 920px column) and the wrapper hugs the left pad.
    goverlayform.Width := 2100;
    goverlayform.Height := 1300;
    Application.ProcessMessages;
    goverlayform.FMangoHudNextUi.Reflow(goverlayform.ClientWidth, goverlayform.ClientHeight);
    Application.ProcessMessages;
    AssertEquals('Themes wrapper left pad on wide window',
      20, goverlayform.FMangoHudNextUi.GetMuralCardPanel(STOCK_BASIC_THEME_ID).Parent.Left);
    AssertTrue('Themes wrapper expands on wide window',
      goverlayform.FMangoHudNextUi.GetMuralCardPanel(STOCK_BASIC_THEME_ID).Parent.Width > 1400);
    AssertTrue('Mural search flexes wider at wide window width',
      goverlayform.FMangoHudNextUi.MuralSearchEdit.Width > SearchBefore + 100);
    goverlayform.UpdateDockMenuItemsVisibility;
    AssertTrue('User Themes Folder menu item present in popsaveMenu',
      Assigned(goverlayform.FUserThemesFolderMenuItem));
    AssertTrue('User Themes Folder menu item visible on Next Themes tab',
      goverlayform.FUserThemesFolderMenuItem.Visible);
    goverlayform.Width := OrigFormWidth;
    goverlayform.Height := OrigFormHeight;
    Application.ProcessMessages;

    // Test chip insertion + debounced autosave
    goverlayform.FMangoHudNextUi.SelectPreset(mnpFpsOnly);
    goverlayform.FMangoHudNextUi.InsertPaletteChip('gpu_temp');
    goverlayform.FMangoHudNextUi.FlushPendingAutosave;
    AssertTrue('MangoHud.yml written after FlushPendingAutosave', FileExists(YamlPath));
    SL.LoadFromFile(YamlPath);
    AssertTrue('Inserted gpu_temp compiled to MangoHud.yml', Pos('[GPU, 0, TEMP]', SL.Text) > 0);

    // Designer keyboard editing + zoom (designer-beginner-canvas-first):
    // Delete removes the inserted chip through the canvas key path, Ctrl+Z restores it.
    AssertTrue('Canvas starts in Fit zoom',
      goverlayform.FMangoHudNextUi.CanvasCtrl.ZoomFit);
    goverlayform.FMangoHudNextUi.CanvasCtrl.SetPercentZoom;
    AssertFalse('Percent zoom leaves Fit mode',
      goverlayform.FMangoHudNextUi.CanvasCtrl.ZoomFit);
    goverlayform.FMangoHudNextUi.CanvasCtrl.SetFitZoom;
    AssertTrue('SetFitZoom restores Fit mode',
      goverlayform.FMangoHudNextUi.CanvasCtrl.ZoomFit);
    AssertTrue('Delete key handled by canvas',
      goverlayform.FMangoHudNextUi.CanvasCtrl.HandleKeyDown(46, [])); // VK_DELETE
    AssertTrue('Ctrl+Z key handled by canvas',
      goverlayform.FMangoHudNextUi.CanvasCtrl.HandleKeyDown(Ord('Z'), [ssCtrl]));
    goverlayform.FMangoHudNextUi.FlushPendingAutosave;

    // Canvas Labels/Values text mode + hover (designer-canvas-labels-values)
    AssertTrue('Canvas defaults to Labels text mode',
      goverlayform.FMangoHudNextUi.CanvasCtrl.CanvasTextMode = ctmLabels);
    goverlayform.FMangoHudNextUi.CanvasCtrl.SetCanvasTextMode(ctmValues);
    AssertTrue('SetCanvasTextMode(ctmValues) switches mode',
      goverlayform.FMangoHudNextUi.CanvasCtrl.CanvasTextMode = ctmValues);
    goverlayform.FMangoHudNextUi.CanvasCtrl.SetCanvasTextMode(ctmLabels);
    AssertTrue('SetCanvasTextMode(ctmLabels) restores labels',
      goverlayform.FMangoHudNextUi.CanvasCtrl.CanvasTextMode = ctmLabels);
    AssertFalse('Hover outside canvas reports no chip',
      goverlayform.FMangoHudNextUi.CanvasCtrl.HoverAt(-1000, -1000));
    AssertEquals('Hover chip cleared after outside hover',
      -1, goverlayform.FMangoHudNextUi.CanvasCtrl.HoverChip);

    // Two-column aligned measurement (designer-canvas-table-alignment):
    // text chips at font 16 measure Round(len*16*0.58)+8 px wide.
    // Col maxima come from different rows (long label in row 1, long value
    // in row 2), so the aligned pair width exceeds every flow row width.
    TestSec := TMhSection.Create;
    try
      TestSec.Padding := 10;
      TestSec.ColGap := 10;
      TestSec.RowGap := -2;
      TestRow := TMhRow.Create;
      TestChip := TMhChip.Create;
      TestChip.Kind := mckText; TestChip.Text := 'Medium Name Row'; TestChip.FontSize := 16;
      TestRow.AddChip(TestChip);
      TestSec.AddRow(TestRow);
      TestRow := TMhRow.Create;
      TestChip := TMhChip.Create;
      TestChip.Kind := mckText; TestChip.Text := 'Temp / Power'; TestChip.FontSize := 16;
      TestRow.AddChip(TestChip);
      TestChip := TMhChip.Create;
      TestChip.Kind := mckText; TestChip.Text := 'CPU Load'; TestChip.FontSize := 16;
      TestRow.AddChip(TestChip);
      TestSec.AddRow(TestRow);
      TestRow := TMhRow.Create;
      TestChip := TMhChip.Create;
      TestChip.Kind := mckText; TestChip.Text := 'VRAM'; TestChip.FontSize := 16;
      TestRow.AddChip(TestChip);
      TestChip := TMhChip.Create;
      TestChip.Kind := mckText; TestChip.Text := 'VRAM Used/Total'; TestChip.FontSize := 16;
      TestRow.AddChip(TestChip);
      TestSec.AddRow(TestRow);
      // Table columns: col0=max(147 name row, 119 label, 45)=147 (single
      // span-1 chip inflates its column like the engine), col1=147.
      // Content=147+10+147=304; AW=304+2*10 padding.
      MeasureDesignerSection(TestSec, MW, MH, ctmLabels);
      AssertEquals('Table section width uses column maxima', 324, MW);
      // Negative row gap tightens rows like the engine (3*21 - 2*2 + 2*10):
      AssertEquals('Negative row gap reduces section height', 79, MH);

      // Anchored window over the aligned section still anchors by measured size
      TestDoc := TMhDesignerDoc.Create;
      try
        TestWin := TMhWindow.Create;
        TestWin.Anchor := manTopRight;
        TestWin.MarginX := 32;
        TestWin.MarginY := 24;
        TestWin.AddSection(TestSec);
        TestSec := nil;
        TestDoc.AddWindow(TestWin);
        MeasureDesignerWindow(TestWin, MW, MH, ctmValues);
        RecalculateAnchoredWindows(TestDoc, 1920, 1080);
        AssertEquals('Anchored window hugs right edge after aligned re-measure',
          1920 - MW - 32, TestWin.PosX);
        AssertEquals('Anchored window hugs top edge after aligned re-measure',
          24, TestWin.PosY);
      finally
        TestDoc.Free;
      end;
    finally
      if Assigned(TestSec) then TestSec.Free;
    end;

    // Three-column section under the generalized table model (scope A):
    // col0=max(119,45,45)=119, col1=max(82,147,64)=147, col2=28 (chip
    // minimum width); content=119+10+147+10+28=314, AW=314+2*10.
    TestSec := TMhSection.Create;
    try
      TestSec.Padding := 10;
      TestSec.ColGap := 10;
      TestRow := TMhRow.Create;
      TestChip := TMhChip.Create;
      TestChip.Kind := mckText; TestChip.Text := 'Temp / Power'; TestChip.FontSize := 16;
      TestRow.AddChip(TestChip);
      TestChip := TMhChip.Create;
      TestChip.Kind := mckText; TestChip.Text := 'CPU Load'; TestChip.FontSize := 16;
      TestRow.AddChip(TestChip);
      TestSec.AddRow(TestRow);
      TestRow := TMhRow.Create;
      TestChip := TMhChip.Create;
      TestChip.Kind := mckText; TestChip.Text := 'VRAM'; TestChip.FontSize := 16;
      TestRow.AddChip(TestChip);
      TestChip := TMhChip.Create;
      TestChip.Kind := mckText; TestChip.Text := 'VRAM Used/Total'; TestChip.FontSize := 16;
      TestRow.AddChip(TestChip);
      TestSec.AddRow(TestRow);
      TestRow := TMhRow.Create;
      TestChip := TMhChip.Create;
      TestChip.Kind := mckText; TestChip.Text := 'AAAA'; TestChip.FontSize := 16;
      TestRow.AddChip(TestChip);
      TestChip := TMhChip.Create;
      TestChip.Kind := mckText; TestChip.Text := 'BBBBBB'; TestChip.FontSize := 16;
      TestRow.AddChip(TestChip);
      TestChip := TMhChip.Create;
      TestChip.Kind := mckText; TestChip.Text := 'CC'; TestChip.FontSize := 16;
      TestRow.AddChip(TestChip);
      TestSec.AddRow(TestRow);
      MeasureDesignerSection(TestSec, MW, MH, ctmLabels);
      AssertEquals('3-column section uses table measurement', 334, MW);
    finally
      TestSec.Free;
    end;

    // Labels-mode measurement uses the longer mock value for name chips:
    // CPU_NAME label 'CPU Model' (9) vs mock model string (36) at font 18
    // -> Round(36*18*0.58)+8 = 384, so its column inflates like the engine.
    TestChip := CreateChipFromCatalog('cpu_name');
    try
      MeasureDesignerChip(TestChip, MW, MH, ctmLabels);
      AssertEquals('CPU name chip measures mock name width in Labels mode', 384, MW);
    finally
      TestChip.Free;
    end;

    // Window/Section scale bake-in (designer-resize-scale)
    AssertTrue('Window scale defaults to 1.0',
      Abs(goverlayform.FMangoHudNextUi.Config.DesignerDoc.Windows[0].Scale - 1.0) < 0.001);
    goverlayform.FMangoHudNextUi.Config.DesignerDoc.Windows[0].Scale := 2.0;
    AssertTrue('Window scale 2.0 bakes doubled font_size into YAML',
      Pos('font_size: 48', goverlayform.FMangoHudNextUi.Config.GenerateYaml) > 0);
    goverlayform.FMangoHudNextUi.Config.DesignerDoc.Windows[0].Scale := 1.0;
    goverlayform.FMangoHudNextUi.Config.DesignerDoc.Windows[0].Sections[0].Scale := 1.5;
    AssertTrue('Section scale 1.5 bakes 1.5x font_size into YAML',
      Pos('font_size: 36', goverlayform.FMangoHudNextUi.Config.GenerateYaml) > 0);
    goverlayform.FMangoHudNextUi.Config.DesignerDoc.Windows[0].Sections[0].Scale := 1.0;

    // Test Save as Preset
    AssertTrue('SaveAsUserPreset succeeds',
      goverlayform.FMangoHudNextUi.SaveAsUserPreset('GUI Designer Preset'));
    AssertTrue('Saved preset discovered in registry',
      Assigned(goverlayform.FMangoHudNextUi.ThemeRegistry.FindById('gui-designer-preset')));

    // Add 3 extra user YAML-only themes
    ForceDirectories(UserThemesDir + '/a-user-one');
    SL.Text := '{"name":"A User One","author":"tester","category":"vertical","featured":true}';
    SL.SaveToFile(UserThemesDir + '/a-user-one/theme.json');
    SL.Text := 'hud:' + LineEnding + '  windows: []';
    SL.SaveToFile(UserThemesDir + '/a-user-one/theme.yml');

    ForceDirectories(UserThemesDir + '/b-user-two');
    SL.Text := '{"name":"B User Two","author":"tester","category":"minimal","featured":true}';
    SL.SaveToFile(UserThemesDir + '/b-user-two/theme.json');
    SL.Text := 'hud:' + LineEnding + '  windows: []';
    SL.SaveToFile(UserThemesDir + '/b-user-two/theme.yml');

    ForceDirectories(UserThemesDir + '/z-custom-user-theme');
    SL.Text := '{"name":"Z Custom User Theme","author":"tester","category":"vertical","featured":false}';
    SL.SaveToFile(UserThemesDir + '/z-custom-user-theme/theme.json');
    SL.Text :=
      'options:' + LineEnding +
      '  fps_limit: 25' + LineEnding +
      'hud:' + LineEnding +
      '  windows:' + LineEnding +
      '  - position: [77, 88]' + LineEnding +
      '    background: false';
    SL.SaveToFile(UserThemesDir + '/z-custom-user-theme/theme.yml');

    goverlayform.FMangoHudNextUi.ReloadThemes;
    goverlayform.FMangoHudNextUi.SelectTheme('z-custom-user-theme');
    goverlayform.FMangoHudNextUi.FlushPendingAutosave;
    Application.ProcessMessages;

    AssertEquals('Active Theme bar shows 1 active theme',
      1, goverlayform.FMangoHudNextUi.VisibleThemeCardCount);
    AssertEquals('Active non-featured theme shown in Active Theme bar',
      'z-custom-user-theme', goverlayform.FMangoHudNextUi.GetThemeCardId(0));
    AssertTrue('Mural card present for active user theme (no preview.png placeholder)',
      goverlayform.FMangoHudNextUi.MuralCardIndexOfTheme('z-custom-user-theme') >= 0);
    AssertTrue('Mural card present for a-user-one without preview.png',
      goverlayform.FMangoHudNextUi.MuralCardIndexOfTheme('a-user-one') >= 0);

    SL.LoadFromFile(YamlPath);
    AssertTrue('Composed MangoHud.yml includes theme hud position', Pos('position: [77, 88]', SL.Text) > 0);
    AssertFalse('Composed MangoHud.yml strips theme options:', Pos('fps_limit: 25', SL.Text) > 0);

    // ClearTheme exits YAML-only Theme Mode
    goverlayform.FMangoHudNextUi.ClearTheme;
    goverlayform.FMangoHudNextUi.FlushPendingAutosave;
    Application.ProcessMessages;
    AssertEquals('ClearTheme selects stock-basic', STOCK_BASIC_THEME_ID, goverlayform.FMangoHudNextUi.Config.ActiveTheme);
    AssertEquals('ClearTheme falls back to stock-basic theme card',
      1, goverlayform.FMangoHudNextUi.VisibleThemeCardCount);
    AssertEquals('ClearTheme shows stock-basic as selected theme',
      STOCK_BASIC_THEME_ID, goverlayform.FMangoHudNextUi.GetThemeCardId(0));
    AssertTrue('ClearTheme shows stock-basic mural card',
      goverlayform.FMangoHudNextUi.GetMuralCardPanel(STOCK_BASIC_THEME_ID).Visible);
    SL.LoadFromFile(YamlPath);
    AssertFalse('ClearTheme recompiles YAML without the old theme hud',
      Pos('position: [77, 88]', SL.Text) > 0);

    // Selecting Stock theme shows it as selected in the Themes field and
    // restores Stock's default MangoHud colors (overriding e.g. mncAfterburner).
    goverlayform.FMangoHudNextUi.SelectColorTheme(mncAfterburner);
    goverlayform.FMangoHudNextUi.SelectTheme(STOCK_THEME_ID);
    goverlayform.FMangoHudNextUi.FlushPendingAutosave;
    Application.ProcessMessages;
    AssertEquals('SelectTheme(Stock) shows stock-basic selected in Themes field',
      STOCK_BASIC_THEME_ID, goverlayform.FMangoHudNextUi.GetThemeCardId(0));
    AssertEquals('SelectTheme(Stock) shows 1 theme card',
      1, goverlayform.FMangoHudNextUi.VisibleThemeCardCount);
    AssertTrue('SelectTheme(Stock) restores ActiveColorTheme = mncStock',
      goverlayform.FMangoHudNextUi.Config.ActiveColorTheme = mncStock);
    AssertEquals('SelectTheme(Stock) restores GpuColor', '2e9762',
      goverlayform.FMangoHudNextUi.Config.GpuColor);
    AssertEquals('SelectTheme(Stock) restores CpuColor', '2e97cb',
      goverlayform.FMangoHudNextUi.Config.CpuColor);
    AssertEquals('SelectTheme(Stock) restores VramColor', 'ad64c1',
      goverlayform.FMangoHudNextUi.Config.VramColor);
    AssertEquals('SelectTheme(Stock) restores RamColor', 'c26693',
      goverlayform.FMangoHudNextUi.Config.RamColor);
    AssertEquals('SelectTheme(Stock) restores EngineColor', 'eb5b5b',
      goverlayform.FMangoHudNextUi.Config.EngineColor);
    AssertEquals('SelectTheme(Stock) restores TextColor', 'ffffff',
      goverlayform.FMangoHudNextUi.Config.TextColor);

    // Dynamic Full theme builds complete layout and detaches on Designer edit
    goverlayform.FMangoHudNextUi.SelectTheme('stock-full');
    goverlayform.FMangoHudNextUi.FlushPendingAutosave;
    AssertEquals('SelectTheme(stock-full) activates stock-full',
      'stock-full', goverlayform.FMangoHudNextUi.Config.ActiveTheme);
    SL.LoadFromFile(YamlPath);
    AssertTrue('Dynamic stock-full YAML includes per-core CPU load',
      Pos('[CPU, 0, LOAD]', SL.Text) > 0);
    AssertTrue('Dynamic stock-full YAML includes per-core CPU frequency',
      Pos('[CPU, 0, FREQ]', SL.Text) > 0);
    AssertTrue('Dynamic stock-full YAML includes MEDIA_TITLE',
      Pos('MEDIA_TITLE', SL.Text) > 0);
    goverlayform.FMangoHudNextUi.InsertPaletteChip('fps');
    AssertEquals('Editing stock-full in Designer detaches ActiveTheme',
      '', goverlayform.FMangoHudNextUi.Config.ActiveTheme);

    // SelectPreset exits YAML-only Theme Mode
    goverlayform.FMangoHudNextUi.SelectTheme('z-custom-user-theme');
    goverlayform.FMangoHudNextUi.SelectPreset(mnpDefault);
    goverlayform.FMangoHudNextUi.FlushPendingAutosave;
    Application.ProcessMessages;
    AssertEquals('SelectPreset clears ActiveTheme', '', goverlayform.FMangoHudNextUi.Config.ActiveTheme);
    AssertEquals('SelectPreset shows stock-basic selected in Themes field',
      STOCK_BASIC_THEME_ID, goverlayform.FMangoHudNextUi.GetThemeCardId(0));

    // Editable theme selection compiles its Designer layout into MangoHud.yml
    goverlayform.FMangoHudNextUi.SelectTheme('horizontal-telemetry-deck');
    goverlayform.FMangoHudNextUi.FlushPendingAutosave;
    Application.ProcessMessages;
    SL.LoadFromFile(YamlPath);
    AssertTrue('Editable Telemetry Deck theme compiles progress cell into MangoHud.yml',
      Pos('progress: [GPU, 0, LOAD]', SL.Text) > 0);
    AssertEquals('Telemetry Deck shown active in Themes field',
      'horizontal-telemetry-deck', goverlayform.FMangoHudNextUi.GetThemeCardId(0));
    goverlayform.FMangoHudNextUi.ClearTheme;
    goverlayform.FMangoHudNextUi.FlushPendingAutosave;
    Application.ProcessMessages;
    AssertEquals('ClearTheme after editable theme returns to stock-basic',
      STOCK_BASIC_THEME_ID, goverlayform.FMangoHudNextUi.GetThemeCardId(0));

    // User section appears before Vertical (Stock section is no longer a separate mural header)
    AssertTrue('User section appears above Vertical',
      goverlayform.FMangoHudNextUi.GetMuralCardPanel('z-custom-user-theme').Top <
      goverlayform.FMangoHudNextUi.GetMuralCardPanel('vertical-minimal-stack').Top);

    // Themes mural: search aliases, Stock section, category filtering, click-apply
    goverlayform.FMangoHudNextUi.MuralSearchEdit.Text := 'flightlessmango';
    Application.ProcessMessages;
    AssertTrue('Mural search flightlessmango keeps Stock cards visible',
      goverlayform.FMangoHudNextUi.MuralVisibleCardCount >= 4);
    AssertTrue('stock-basic visible under flightlessmango search',
      goverlayform.FMangoHudNextUi.GetMuralCardPanel(STOCK_BASIC_THEME_ID).Visible);
    goverlayform.FMangoHudNextUi.MuralSearchEdit.Text := '';
    Application.ProcessMessages;
    goverlayform.FMangoHudNextUi.SetMuralFilter('horizontal');
    Application.ProcessMessages;
    AssertTrue('Horizontal filter includes horizontal-clean mural card',
      goverlayform.FMangoHudNextUi.MuralCardIndexOfTheme('horizontal-clean') >= 0);
    goverlayform.FMangoHudNextUi.SetMuralFilter('user');
    Application.ProcessMessages;
    AssertTrue('User filter shows user theme mural cards',
      goverlayform.FMangoHudNextUi.MuralVisibleCardCount >= 3);
    goverlayform.FMangoHudNextUi.SetMuralFilter('all');
    goverlayform.FMangoHudNextUi.MuralSearchEdit.Text := 'Z Custom';
    Application.ProcessMessages;
    AssertEquals('Mural search narrows to Z Custom User Theme', 1,
      goverlayform.FMangoHudNextUi.MuralVisibleCardCount);
    AssertEquals('Mural card 0 is the Z Custom theme',
      'z-custom-user-theme', goverlayform.FMangoHudNextUi.GetMuralCardThemeId(0));
    goverlayform.FMangoHudNextUi.MuralClickThemeCard('z-custom-user-theme');
    Application.ProcessMessages;
    AssertEquals('Mural card click applies the theme immediately',
      'z-custom-user-theme', goverlayform.FMangoHudNextUi.Config.ActiveTheme);
    goverlayform.FMangoHudNextUi.MuralSearchEdit.Text := '';
    Application.ProcessMessages;

    // Designer palette search fills the available row width (no dead gap
    // before the counter/view-mode cluster at the right edge).
    goverlayform.goverlayPageControl.ActivePage :=
      goverlayform.FMangoHudNextUi.DesignerTabSheet;
    Application.ProcessMessages;
    goverlayform.FMangoHudNextUi.Reflow(goverlayform.ClientWidth, goverlayform.ClientHeight);
    Application.ProcessMessages;
    AssertTrue('Palette search expands to available row width (W=' +
      IntToStr(goverlayform.FMangoHudNextUi.PaletteSearchEdit.Width) + ' L=' +
      IntToStr(goverlayform.FMangoHudNextUi.PaletteSearchEdit.Left) + ' P=' +
      IntToStr(goverlayform.FMangoHudNextUi.PaletteSearchEdit.Parent.ClientWidth) +
      ' vis=' + BoolToStr(goverlayform.FMangoHudNextUi.PaletteSearchEdit.Visible, True) + ')',
      Assigned(goverlayform.FMangoHudNextUi.PaletteSearchEdit) and
      (goverlayform.FMangoHudNextUi.PaletteSearchEdit.Width >= 80) and
      (goverlayform.FMangoHudNextUi.PaletteSearchEdit.Left +
       goverlayform.FMangoHudNextUi.PaletteSearchEdit.Width <=
       goverlayform.FMangoHudNextUi.PaletteSearchEdit.Parent.ClientWidth - 100));
    goverlayform.goverlayPageControl.ActivePage := goverlayform.nextPresetTabSheet;
    Application.ProcessMessages;

    // EditThemeInYaml enables CustomYaml and opens standalone YAML editor
    goverlayform.FMangoHudNextUi.EditThemeInYaml(STOCK_THEME_ID);
    Application.ProcessMessages;
    AssertTrue('EditThemeInYaml(STOCK_THEME_ID) enables CustomYaml', goverlayform.FMangoHudNextUi.Config.CustomYaml);
    AssertTrue('EditThemeInYaml(STOCK_THEME_ID) opens standalone YAML editor',
      Assigned(goverlayform.FMangoHudNextUi.YamlEditorForm));
    goverlayform.FMangoHudNextUi.SetCustomYamlMode(False);
    Application.ProcessMessages;
  finally
    goverlayform.Width := OrigFormWidth;
    goverlayform.Height := OrigFormHeight;
    goverlayform.FMangoHudNextUi.SelectPreset(mnpDefault);
    goverlayform.FMangoHudNextUi.FlushPendingAutosave;
    DeleteDirectory(UserThemesDir + '/gui-designer-preset', False);
    DeleteDirectory(UserThemesDir + '/a-user-one', False);
    DeleteDirectory(UserThemesDir + '/b-user-two', False);
    DeleteDirectory(UserThemesDir + '/z-custom-user-theme', False);
    goverlayform.FMangoHudNextUi.MuralSearchEdit.Text := '';
    goverlayform.FMangoHudNextUi.SetMuralFilter('all');
    goverlayform.FMangoHudNextUi.ReloadThemes;
    goverlayform.FMangoHudEnginePill.SetEngine(OrigEngine, True);
    goverlayform.gamesLabelClick(nil);
    SL.Free;
  end;
end;

procedure TGoverlayGuiTests.TestFloatingDockVisibilityAcrossMangoHudNextAndSidebar;
var
  OrigEngine: TMangoHudEngine;
  DockPanel: TPanel;
begin
  OrigEngine := goverlayform.FMangoHudEngine;
  try
    // 1. Start in Classic MangoHud -> switch to Benchmarks (FFADock hidden) -> switch to Next
    goverlayform.FMangoHudEnginePill.SetEngine(mheClassic, True);
    goverlayform.mangohudLabelClick(nil);
    Application.ProcessMessages;
    if Assigned(goverlayform.benchmarksTabSheet) then
    begin
      goverlayform.goverlayPageControl.ActivePage := goverlayform.benchmarksTabSheet;
      goverlayform.goverlayPageControlChange(goverlayform.goverlayPageControl);
      Application.ProcessMessages;
      AssertFalse('FFADock hidden on Classic Benchmarks tab', goverlayform.FFADock.Visible);
    end;

    goverlayform.FMangoHudEnginePill.SetEngine(mheNext, True);
    Application.ProcessMessages;
    AssertTrue('FFADock restored when switching from Classic Benchmarks to Next',
      goverlayform.FFADock.Visible);
    AssertTrue('FFADock Preview button visible in Next mode',
      goverlayform.FFADock.PreviewVisible);

    // 2. Switch across MangoHud Next tabs -> FFADock remains visible and inside goverlayPanel
    goverlayform.goverlayPageControl.ActivePage := goverlayform.FMangoHudNextUi.SettingsTabSheet;
    Application.ProcessMessages;
    AssertTrue('FFADock visible on Next Settings tab', goverlayform.FFADock.Visible);

    goverlayform.goverlayPageControl.ActivePage := goverlayform.FMangoHudNextUi.DesignerTabSheet;
    Application.ProcessMessages;
    AssertTrue('FFADock visible on Next Designer tab', goverlayform.FFADock.Visible);

    // 3. Collapse and expand sidebar -> FFADock stays visible and within goverlayPanel bounds
    goverlayform.ApplyNavWidth(72);
    Application.ProcessMessages;
    DockPanel := goverlayform.FFADock.ContainerPanel;
    AssertTrue('FFADock visible after sidebar collapse', goverlayform.FFADock.Visible);
    AssertTrue('FFADock within goverlayPanel width after collapse',
      DockPanel.Left + DockPanel.Width <= goverlayform.goverlayPanel.ClientWidth);
    AssertTrue('FFADock within goverlayPanel height after collapse',
      DockPanel.Top + DockPanel.Height <= goverlayform.goverlayPanel.ClientHeight);

    goverlayform.ApplyNavWidth(211);
    Application.ProcessMessages;
    AssertTrue('FFADock visible after sidebar expand', goverlayform.FFADock.Visible);
    AssertTrue('FFADock within goverlayPanel width after expand',
      DockPanel.Left + DockPanel.Width <= goverlayform.goverlayPanel.ClientWidth);
    AssertTrue('FFADock within goverlayPanel height after expand',
      DockPanel.Top + DockPanel.Height <= goverlayform.goverlayPanel.ClientHeight);
  finally
    goverlayform.ApplyNavWidth(211);
    goverlayform.FMangoHudEnginePill.SetEngine(OrigEngine, True);
    goverlayform.gamesLabelClick(nil);
  end;
end;

procedure TGoverlayGuiTests.TestCaptureKeyRightModifiers;
const
  VK_F12_KEY = $7B;
var
  OrigText: string;
  OrigBtn: TBitBtn;
  OrigLoading: Boolean;
  TestBtn: TBitBtn;
  Key: Word;
begin
  OrigText := goverlayform.hudonoffComboBox.Text;
  OrigBtn := goverlayform.FCaptureBtn;
  OrigLoading := goverlayform.FLoadingConfig;
  TestBtn := TBitBtn.Create(nil);
  try
    TestBtn.Tag := 1;
    goverlayform.FCaptureBtn := TestBtn;
    goverlayform.FLoadingConfig := True;

    // Shift_R + F12
    goverlayform.ResetCaptureModifierState;
    goverlayform.TrackCaptureNativeKeySym($FFE2, True);
    Key := VK_F12_KEY;
    goverlayform.CaptureFormKeyDown(nil, Key, [ssShift]);
    AssertEquals('Right Shift produces Shift_R+F12', 'Shift_R+F12', goverlayform.hudonoffComboBox.Text);

    // Release Shift_R, press Shift_L + F12
    goverlayform.TrackCaptureNativeKeySym($FFE2, False);
    goverlayform.TrackCaptureNativeKeySym($FFE1, True);
    Key := VK_F12_KEY;
    goverlayform.CaptureFormKeyDown(nil, Key, [ssShift]);
    AssertEquals('Left Shift produces Shift_L+F12', 'Shift_L+F12', goverlayform.hudonoffComboBox.Text);

    // Control_R + F12
    goverlayform.ResetCaptureModifierState;
    goverlayform.TrackCaptureNativeKeySym($FFE4, True);
    Key := VK_F12_KEY;
    goverlayform.CaptureFormKeyDown(nil, Key, [ssCtrl]);
    AssertEquals('Right Control produces Control_R+F12', 'Control_R+F12', goverlayform.hudonoffComboBox.Text);

    // Alt_R ($FFEA) + F12
    goverlayform.ResetCaptureModifierState;
    goverlayform.TrackCaptureNativeKeySym($FFEA, True);
    Key := VK_F12_KEY;
    goverlayform.CaptureFormKeyDown(nil, Key, [ssAlt]);
    AssertEquals('Right Alt ($FFEA) produces Alt_R+F12', 'Alt_R+F12', goverlayform.hudonoffComboBox.Text);

    // Alt_R / ISO_Level3_Shift ($FE03) + F12
    goverlayform.ResetCaptureModifierState;
    goverlayform.TrackCaptureNativeKeySym($FE03, True);
    Key := VK_F12_KEY;
    goverlayform.CaptureFormKeyDown(nil, Key, [ssAlt]);
    AssertEquals('ISO_Level3_Shift ($FE03) produces Alt_R+F12', 'Alt_R+F12', goverlayform.hudonoffComboBox.Text);

    // Super_R + F12
    goverlayform.ResetCaptureModifierState;
    goverlayform.TrackCaptureNativeKeySym($FFEC, True);
    Key := VK_F12_KEY;
    goverlayform.CaptureFormKeyDown(nil, Key, [ssSuper]);
    AssertEquals('Right Super produces Super_R+F12', 'Super_R+F12', goverlayform.hudonoffComboBox.Text);
  finally
    goverlayform.ResetCaptureModifierState;
    goverlayform.hudonoffComboBox.Text := OrigText;
    goverlayform.FCaptureBtn := OrigBtn;
    goverlayform.FLoadingConfig := OrigLoading;
    TestBtn.Free;
  end;
end;

procedure TGoverlayGuiTests.TestMangoHudNextGlobalSettingsAndYamlEditor;
var
  OrigEngine: TMangoHudEngine;
  Ui: TMangoHudNextUiHelper;
  YamlOut: string;
begin
  OrigEngine := goverlayform.FMangoHudEngine;
  Ui := goverlayform.FMangoHudNextUi;
  try
    goverlayform.FMangoHudEnginePill.SetEngine(mheNext, True);
    goverlayform.mangohudLabelClick(nil);
    goverlayform.goverlayPageControl.ActivePage := Ui.SettingsTabSheet;
    Application.ProcessMessages;
    AssertEquals('Options tab caption', 'Options', Ui.SettingsTabSheet.Caption);

    AssertFalse('Engine & Global Options header has ShowAccelChar=False',
      Ui.SettingsEngineHeaderLbl.ShowAccelChar);
    AssertEquals('Settings card header caption', 'Settings',
      Ui.SettingsEngineHeaderLbl.Caption);
    AssertFalse('Blacklist header has ShowAccelChar=False',
      Ui.SettingsHwHeaderLbl.ShowAccelChar);
    AssertEquals('Blacklist card header caption', 'Blacklist',
      Ui.SettingsHwHeaderLbl.Caption);
    AssertTrue('GlobalScaleTrack lives in Designer top toolbar',
      Ui.GlobalScaleTrack.Parent = Ui.DesignerToolbar);

    // Modify Global Scale (on Designer toolbar), FPS Limit (integer), and Active GPU = ACTIVE
    Ui.FpsLimitSpin.Value := 60;
    Ui.GlobalScaleTrack.Position := 150;
    Ui.GpuModeCombo.ItemIndex := 0; // ACTIVE
    Ui.FlushPendingAutosave;
    Application.ProcessMessages;

    AssertEquals('FpsLimit updated to 60', 60, Round(Ui.Config.FpsLimit));
    AssertTrue('FontCombo populated with default first',
      (Ui.FontCombo.Items.Count >= 1) and SameText(Ui.FontCombo.Items[0], 'default'));
    AssertEquals('GlobalScalePercent updated to 150', 150, Ui.Config.GlobalScalePercent);
    AssertTrue('CanvasCtrl GlobalScale synced to 1.5',
      Abs(Ui.CanvasCtrl.GlobalScale - 1.5) < 0.01);
    AssertFalse('OverridePosition remains disabled from Settings', Ui.Config.OverridePosition);
    AssertEquals('GpuMode updated to ACTIVE', 'ACTIVE', Ui.Config.GpuMode);

    YamlOut := Ui.Config.GenerateYaml;
    AssertTrue('Compiled YAML emits integer fps_limit: 60', Pos('fps_limit: 60', YamlOut) > 0);
    AssertFalse('Compiled YAML omits decimal .0 on integer fps_limit', Pos('fps_limit: 60.0', YamlOut) > 0);
    AssertTrue('Compiled YAML uses top-level windows:', Pos(LineEnding + 'windows:', YamlOut) > 0);
    AssertTrue('Compiled YAML uses [GPU, ACTIVE,', Pos('[GPU, ACTIVE,', YamlOut) > 0);

    // Open standalone syntax-highlighted YAML editor (always editable immediately)
    Ui.OpenYamlEditor(False, False);
    Application.ProcessMessages;
    AssertTrue('Standalone YAML editor created', Assigned(Ui.YamlEditorForm));
    AssertTrue('SynEdit has TSynYamlHighlighter attached',
      Ui.YamlEditorForm.Editor.Highlighter is TSynYamlHighlighter);
    AssertFalse('YAML editor is immediately editable without toggle',
      Ui.YamlEditorForm.Editor.ReadOnly);
    AssertTrue('ApplyBtn is immediately enabled',
      Ui.YamlEditorForm.ApplyBtn.Enabled);
    AssertTrue('YAML editor populated with windows:',
      Pos('windows:', Ui.YamlEditorForm.GetContent) > 0);

    // Apply manual YAML, then verify editing a Settings control auto-clears CustomYaml
    Ui.YamlEditorForm.Editor.Lines.Text := 'options:' + LineEnding + '  fps_limit: 99' + LineEnding + 'windows: []';
    Ui.YamlEditorForm.ApplyBtn.Click;
    Application.ProcessMessages;
    AssertTrue('Custom YAML saved via modal ApplyBtn', Ui.Config.CustomYaml);

    Ui.FpsLimitSpin.Value := 75;
    Ui.FlushPendingAutosave;
    Application.ProcessMessages;
    AssertFalse('Editing Settings automatically clears CustomYaml', Ui.Config.CustomYaml);
    AssertTrue('MangoHud.yml updated with new fps_limit: 75',
      Pos('fps_limit: 75', Ui.Config.GenerateYaml) > 0);

    Ui.YamlEditorForm.ResetBtn.Click;
    Application.ProcessMessages;
    AssertFalse('ResetBtn clears CustomYaml', Ui.Config.CustomYaml);
    AssertTrue('ResetBtn restores compiled windows:',
      Pos('windows:', Ui.YamlEditorForm.GetContent) > 0);
  finally
    Ui.SetCustomYamlMode(False);
    Ui.Config.FpsLimit := 0;
    Ui.Config.GlobalScalePercent := 100;
    Ui.CanvasCtrl.SetGlobalScale(100);
    Ui.Config.OverridePosition := False;
    Ui.Config.GpuMode := '0';
    Ui.SelectPreset(mnpDefault);
    Ui.FlushPendingAutosave;
    goverlayform.FMangoHudEnginePill.SetEngine(OrigEngine, True);
    goverlayform.gamesLabelClick(nil);
  end;
end;

procedure TGoverlayGuiTests.TestStartupDefersGamesCardBuild;
begin
  // On startup in test mode, the initial tab is MangoHud and the Games card
  // build is no longer run synchronously on FormShow.
  AssertFalse('Games tab is not loaded eagerly on startup', goverlayform.FGamesLoaded);
end;

procedure TGoverlayGuiTests.TestChunkedGameCardBuildAndCancel;
var
  Helper: TGamesTabHelper;
  Games: TGameDiscoveryArray;
  i, OldCount, SavedGen: Integer;
begin
  Helper := TGamesTabHelper(goverlayform.FGamesHelper);
  AssertTrue('Games helper assigned', Assigned(Helper));

  // Remember and clear any existing cards cleanly.
  Helper.CancelPendingGameLoads;
  if Assigned(goverlayform.FCardPanels) then
  begin
    for i := 0 to goverlayform.FCardPanels.Count - 1 do
      TPanel(goverlayform.FCardPanels[i]).Free;
    goverlayform.FCardPanels.Clear;
  end;
  if Assigned(goverlayform.FOrigCovers) then
  begin
    for i := 0 to goverlayform.FOrigCovers.Count - 1 do
      if goverlayform.FOrigCovers[i] <> nil then
        TObject(goverlayform.FOrigCovers[i]).Free;
    goverlayform.FOrigCovers.Clear;
  end;

  SetLength(Games, 5);
  for i := 0 to High(Games) do
  begin
    Games[i] := Default(TGameDiscoveryItem);
    Games[i].Kind := gkSteam;
    Games[i].Source := gsSteam;
    Games[i].Name := Format('Chunk Test Game %d', [i + 1]);
    Games[i].AppID := IntToStr(999900 + i);
    Games[i].InstallDir := Format('chunk_game_%d', [i + 1]);
    Games[i].LibPath := '/tmp/nonexistent_steamapps';
  end;

  // 1. Start chunked build and pump messages until all 5 cards exist.
  Helper.StartChunkedCardBuild(Games);
  AssertTrue('FGamesLoaded set when chunked build starts', goverlayform.FGamesLoaded);
  for i := 0 to 20 do
  begin
    Application.ProcessMessages;
    if goverlayform.FCardPanels.Count = 5 then
      Break;
  end;
  AssertEquals('Chunked build created all 5 game cards', 5, goverlayform.FCardPanels.Count);

  // 2. Start another chunked build, immediately cancel it, and verify pumping
  //    messages does not append stale cards.
  OldCount := goverlayform.FCardPanels.Count;
  Helper.StartChunkedCardBuild(Games);
  Helper.CancelPendingGameLoads;
  SavedGen := OldCount;
  for i := 0 to 5 do
    Application.ProcessMessages;
  AssertEquals('Cancelled chunked build does not add stale cards', SavedGen, goverlayform.FCardPanels.Count);

  // Clean up test cards so subsequent tests start cleanly.
  if Assigned(goverlayform.FCardPanels) then
  begin
    for i := 0 to goverlayform.FCardPanels.Count - 1 do
      TPanel(goverlayform.FCardPanels[i]).Free;
    goverlayform.FCardPanels.Clear;
  end;
  if Assigned(goverlayform.FOrigCovers) then
    goverlayform.FOrigCovers.Clear;
  goverlayform.FGamesLoaded := False;
end;

procedure TGoverlayGuiTests.TestMethodCardsAndHeaderToggles;
var
  LsHelper: TLosslessScalingTabHelper;
  RsHelper: TReshadeTabHelper;
  OldLoading: Boolean;
begin
  OldLoading := goverlayform.FLoadingConfig;
  goverlayform.FLoadingConfig := False;
  try
    // 1. Frame Interpolation: 3 cards, no None, header toggle OFF/ON + 1-click
    LsHelper := TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper);
    AssertNotNull('LosslessScaling helper initialized', LsHelper);
    AssertNotNull('FLsMethodToggle assigned', LsHelper.MethodToggle);
    AssertTrue('LsfgCard visible', LsHelper.LsfgCard.Visible);
    AssertTrue('MakoCard visible', LsHelper.MakoCard.Visible);
    AssertTrue('AfmfCard visible', LsHelper.AfmfCard.Visible);
    AssertFalse('LS NoneRadio hidden', LsHelper.NoneRadio.Visible);
    AssertFalse('LS NoneImage hidden', LsHelper.NoneImage.Visible);

    LsHelper.MakoCard.OnClick(LsHelper.MakoCard);
    AssertEquals('MAKO selected', Ord(imMako), Ord(LsHelper.InterpolationMethod));
    AssertTrue('FI header toggle ON', LsHelper.MethodToggle.Checked);

    LsHelper.MethodToggle.Checked := False;
    AssertEquals('FI toggle OFF sets imNone', Ord(imNone), Ord(LsHelper.InterpolationMethod));
    AssertFalse('FI header toggle OFF', LsHelper.MethodToggle.Checked);

    LsHelper.MethodToggle.Checked := True;
    AssertEquals('FI toggle ON restores MAKO', Ord(imMako), Ord(LsHelper.InterpolationMethod));

    LsHelper.MethodToggle.Checked := False;
    LsHelper.AfmfCard.OnClick(LsHelper.AfmfCard);
    AssertTrue('FI 1-click turns toggle ON', LsHelper.MethodToggle.Checked);
    AssertEquals('FI 1-click activates AFMF', Ord(imAfmf), Ord(LsHelper.InterpolationMethod));

    // 2. OptiScaler: 4 cards, no None, header toggle OFF/ON + 1-click
    NavigateOptiScalerTab;
    AssertNotNull('FOsMethodToggle assigned', goverlayform.FOsMethodToggle);
    AssertFalse('OS noneUpscalerRadioButton hidden', goverlayform.noneUpscalerRadioButton.Visible);
    AssertFalse('OS noneUpscalerLogoImage hidden', goverlayform.noneUpscalerLogoImage.Visible);

    goverlayform.FOsMethodCards[1].OnClick(goverlayform.FOsMethodCards[1]); // DLSS Enabler
    AssertTrue('DLSS Enabler selected', goverlayform.dlssenablerRadioButton.Checked);
    AssertTrue('OS header toggle ON', goverlayform.FOsMethodToggle.Checked);

    goverlayform.FOsMethodToggle.Checked := False;
    AssertTrue('OS toggle OFF sets noneUpscalerRadioButton', goverlayform.noneUpscalerRadioButton.Checked);

    goverlayform.FOsMethodToggle.Checked := True;
    AssertTrue('OS toggle ON restores DLSS Enabler', goverlayform.dlssenablerRadioButton.Checked);

    goverlayform.FOsMethodToggle.Checked := False;
    goverlayform.FOsMethodCards[2].OnClick(goverlayform.FOsMethodCards[2]); // HelixSR
    AssertTrue('OS 1-click turns toggle ON', goverlayform.FOsMethodToggle.Checked);
    AssertTrue('OS 1-click activates HelixSR', goverlayform.helixsrRadioButton.Checked);

    // 3. ReShade / Post-Processing: 3 cards, no subtitles, platform Hints, notice gating
    RsHelper := TReshadeTabHelper(goverlayform.FReshadeHelper);
    AssertNotNull('Reshade helper initialized', RsHelper);
    AssertNotNull('RS MethodToggle assigned', RsHelper.MethodToggle);
    AssertFalse('RS NoneRadio hidden', RsHelper.NoneRadio.Visible);
    AssertFalse('RS ReshadeSubLbl hidden', RsHelper.ReshadeSubLbl.Visible);
    AssertFalse('RS VkBasaltSubLbl hidden', RsHelper.VkBasaltSubLbl.Visible);
    AssertFalse('RS VkPostSubLbl hidden', RsHelper.VkPostSubLbl.Visible);
    AssertTrue('RS ReShade Hint contains Proton', Pos('Proton', RsHelper.ReshadeCard.Hint) > 0);
    AssertTrue('RS vkBasalt Hint contains Native', Pos('Native', RsHelper.VkBasaltCard.Hint) > 0);
    AssertTrue('RS vkPost Hint contains Native', Pos('Native', RsHelper.VkPostCard.Hint) > 0);

    RsHelper.ReshadeCard.OnClick(RsHelper.ReshadeCard);
    AssertEquals('RS ReShade selected', Ord(rmReshade), Ord(RsHelper.SelectedMethod));
    AssertTrue('RS PlatformNoticePanel visible when ON + ReShade', RsHelper.PlatformNoticePanel.Visible);

    RsHelper.MethodToggle.Checked := False;
    AssertEquals('RS toggle OFF sets rmNone', Ord(rmNone), Ord(RsHelper.SelectedMethod));
    AssertFalse('RS PlatformNoticePanel hidden when OFF', RsHelper.PlatformNoticePanel.Visible);

    RsHelper.MethodToggle.Checked := True;
    AssertEquals('RS toggle ON restores rmReshade', Ord(rmReshade), Ord(RsHelper.SelectedMethod));

    RsHelper.MethodToggle.Checked := False;
    RsHelper.VkBasaltCard.OnClick(RsHelper.VkBasaltCard);
    AssertTrue('RS 1-click turns toggle ON', RsHelper.MethodToggle.Checked);
    AssertEquals('RS 1-click activates vkBasalt', Ord(rmVkBasalt), Ord(RsHelper.SelectedMethod));
    AssertFalse('RS PlatformNoticePanel hidden for vkBasalt', RsHelper.PlatformNoticePanel.Visible);

    // 4. Frame Limiter: header toggle OFF -> -1, 1-click activates preset
    AssertNotNull('FFrameLimiterMasterToggle assigned', goverlayform.FFrameLimiterMasterToggle);
    goverlayform.FFrameLimiterMasterToggle.Checked := False;
    AssertEquals('FL toggle OFF sets FChillActiveProfileIdx = -1', -1, goverlayform.FChillActiveProfileIdx);

    goverlayform.ChillProfileCardClick(goverlayform.FChillProfileCards[0]); // Gaming
    AssertTrue('FL 1-click turns toggle ON', goverlayform.FFrameLimiterMasterToggle.Checked);
    AssertEquals('FL 1-click activates Gaming profile', 0, goverlayform.FChillActiveProfileIdx);
  finally
    goverlayform.FLoadingConfig := OldLoading;
  end;
end;

procedure TGoverlayGuiTests.TestSoftwareStatusCardsRemovedAndControlsRelocated;
var
  LsHelper: TLosslessScalingTabHelper;
  OsHelper: TOptiScalerTabHelper;
  RsHelper: TReshadeTabHelper;
  OldLoading: Boolean;
begin
  OldLoading := goverlayform.FLoadingConfig;
  goverlayform.FLoadingConfig := False;
  try
    // 1. OptiScaler: FOsStatusCard hidden, FOsBuildCard only for OptiScaler,
    //    DLSS-NR browse btn & HelixSR license btn in FOsFakeSec
    NavigateOptiScalerTab;
    OsHelper := TOptiScalerTabHelper(goverlayform.FOptiScalerHelper);
    AssertNotNull('OsHelper assigned', OsHelper);
    AssertNotNull('FOsBuildCard assigned', goverlayform.FOsBuildCard);
    AssertFalse('FOsStatusCard hidden under OptiScaler', goverlayform.FOsStatusCard.Visible);

    goverlayform.FOsMethodCards[0].OnClick(goverlayform.FOsMethodCards[0]); // OptiScaler
    AssertTrue('FOsBuildCard visible under OptiScaler', goverlayform.FOsBuildCard.Visible);
    AssertTrue('optversionComboBox parented to FOsBuildCard', goverlayform.optversionComboBox.Parent = goverlayform.FOsBuildCard);
    AssertFalse('FDlssNrModelDllBrowseBtn hidden under OptiScaler', OsHelper.DlssNrModelDllBrowseBtn.Visible);
    AssertFalse('FOsHelixLicenseBtn hidden under OptiScaler', OsHelper.OsHelixLicenseBtn.Visible);

    goverlayform.FOsMethodCards[2].OnClick(goverlayform.FOsMethodCards[2]); // HelixSR
    AssertFalse('FOsStatusCard hidden under HelixSR', goverlayform.FOsStatusCard.Visible);
    AssertFalse('FOsBuildCard hidden under HelixSR', goverlayform.FOsBuildCard.Visible);
    AssertTrue('FOsHelixLicenseBtn parented to FOsFakeSec', OsHelper.OsHelixLicenseBtn.Parent = goverlayform.FOsFakeSec);
    AssertTrue('FOsHelixLicenseBtn visible under HelixSR', OsHelper.OsHelixLicenseBtn.Visible);

    goverlayform.FOsMethodCards[3].OnClick(goverlayform.FOsMethodCards[3]); // DLSS-NR
    AssertFalse('FOsStatusCard hidden under DLSS-NR', goverlayform.FOsStatusCard.Visible);
    AssertFalse('FOsBuildCard hidden under DLSS-NR', goverlayform.FOsBuildCard.Visible);
    AssertTrue('FDlssNrModelDllBrowseBtn parented to FOsFakeSec', OsHelper.DlssNrModelDllBrowseBtn.Parent = goverlayform.FOsFakeSec);
    AssertTrue('FDlssNrModelDllBrowseBtn visible under DLSS-NR', OsHelper.DlssNrModelDllBrowseBtn.Visible);

    // 2. Frame Interpolation: FLsStatusCard hidden, DLL row inside FrameGenCard
    LsHelper := TLosslessScalingTabHelper(goverlayform.FLosslessScalingHelper);
    AssertNotNull('LsHelper assigned', LsHelper);

    LsHelper.LsfgCard.OnClick(LsHelper.LsfgCard);
    AssertFalse('FLsStatusCard hidden under lsfg-vk', LsHelper.StatusCard.Visible);
    AssertTrue('FLsDllPathEdit parented to FrameGenCard', LsHelper.DllPathEdit.Parent = LsHelper.FrameGenCard);
    AssertTrue('FLsDllPathEdit visible under lsfg-vk', LsHelper.DllPathEdit.Visible);

    LsHelper.MakoCard.OnClick(LsHelper.MakoCard);
    AssertFalse('FLsStatusCard hidden under MAKO', LsHelper.StatusCard.Visible);
    AssertTrue('FLsDllPathEdit visible under MAKO', LsHelper.DllPathEdit.Visible);

    LsHelper.AfmfCard.OnClick(LsHelper.AfmfCard);
    AssertFalse('FLsStatusCard hidden under AFMF', LsHelper.StatusCard.Visible);
    AssertFalse('FLsDllPathEdit hidden under AFMF', LsHelper.DllPathEdit.Visible);

    // 3. ReShade / Post-Processing: FStatusCard hidden across all modes
    RsHelper := TReshadeTabHelper(goverlayform.FReshadeHelper);
    AssertNotNull('RsHelper assigned', RsHelper);
    RsHelper.SelectMethod(rmReshade);
    AssertFalse('RS StatusCard hidden for rmReshade', RsHelper.StatusCard.Visible);
    RsHelper.SelectMethod(rmVkBasalt);
    AssertFalse('RS StatusCard hidden for rmVkBasalt', RsHelper.StatusCard.Visible);
    RsHelper.SelectMethod(rmVkPost);
    AssertFalse('RS StatusCard hidden for rmVkPost', RsHelper.StatusCard.Visible);
    RsHelper.SelectMethod(rmNone);
    AssertFalse('RS StatusCard hidden for rmNone', RsHelper.StatusCard.Visible);
  finally
    goverlayform.FLoadingConfig := OldLoading;
  end;
end;

procedure TGoverlayGuiTests.TestGlobalUpdateBannerDisplayAndDismiss;
var
  Items: TPendingUpdateArray;
  SavedTheme: TThemeMode;
  OldVer: string;
begin
  SavedTheme := CurrentTheme;
  OldVer := TConfigManager.GetDismissedUpdateVersion('dlss-nr-rdna4');
  try
    // 1. Single update
    SetLength(Items, 1);
    Items[0].Kind := pukDlssNrRdna4;
    Items[0].ModuleKey := 'dlss-nr-rdna4';
    Items[0].DisplayName := 'DLSS-NR (RDNA4)';
    Items[0].RemoteVersion := 'v9.9.9';

    goverlayform.ShowGlobalUpdateBanner(Items);
    AssertTrue('Global banner visible for single item', goverlayform.FGlobalUpdateBanner.Visible);
    AssertEquals('Single button caption is Update', 'Update', goverlayform.FGlobalUpdateBtn.Caption);
    AssertTrue('Single title contains DLSS-NR', Pos('DLSS-NR (RDNA4)', goverlayform.FGlobalUpdateTitleLbl.Caption) > 0);
    AssertTrue('PageControl anchored below banner', goverlayform.goverlayPageControl.AnchorSideTop.Control = goverlayform.FGlobalUpdateBanner);

    // 2. Multiple grouped updates
    SetLength(Items, 3);
    Items[1].Kind := pukMako;
    Items[1].ModuleKey := 'mako';
    Items[1].DisplayName := 'MAKO';
    Items[1].RemoteVersion := '9.9.9';
    Items[2].Kind := pukVkPost;
    Items[2].ModuleKey := 'vkpost';
    Items[2].DisplayName := 'vkPost';
    Items[2].RemoteVersion := '9.9.9';

    goverlayform.ShowGlobalUpdateBanner(Items);
    AssertEquals('Multi button caption is Update All', 'Update All', goverlayform.FGlobalUpdateBtn.Caption);
    AssertEquals('Multi title count', '3 updates available', goverlayform.FGlobalUpdateTitleLbl.Caption);

    // 3. Theme update does not crash and switches accent color
    CurrentTheme := tmLight;
    goverlayform.UpdateGlobalUpdateBannerTheme;
    AssertEquals('Light theme banner bg', RGBToColor(224, 242, 254), goverlayform.FGlobalUpdateBanner.Color);
    CurrentTheme := tmDark;
    goverlayform.UpdateGlobalUpdateBannerTheme;
    AssertEquals('Dark theme banner bg', RGBToColor(22, 38, 58), goverlayform.FGlobalUpdateBanner.Color);

    // 4. Dismiss hides banner, restores PageControl anchor, persists dismissed versions
    goverlayform.GlobalUpdateDismissBtnClick(goverlayform.FGlobalUpdateDismissBtn);
    AssertFalse('Banner hidden after dismiss', goverlayform.FGlobalUpdateBanner.Visible);
    AssertTrue('PageControl restored to goverlayPanel', goverlayform.goverlayPageControl.AnchorSideTop.Control = goverlayform.goverlayPanel);
    AssertTrue('Dismissed version persisted for dlss-nr-rdna4', TConfigManager.IsUpdateDismissed('dlss-nr-rdna4', 'v9.9.9'));
    AssertFalse('Newer version not dismissed for dlss-nr-rdna4', TConfigManager.IsUpdateDismissed('dlss-nr-rdna4', 'v10.0.0'));
  finally
    CurrentTheme := SavedTheme;
    goverlayform.UpdateGlobalUpdateBannerTheme;
    TConfigManager.SetDismissedUpdateVersion('dlss-nr-rdna4', OldVer);
  end;
end;

procedure TGoverlayGuiTests.TestMangoHudVkSumiTweaksMasterToggles;
var
  CfgPath, SavedActive: string;
  Ini: TIniFile;
begin
  SavedActive := goverlayform.FActiveGameName;
  goverlayform.FActiveGameName := '';
  CfgPath := goverlayform.GetGameConfigDir('') + 'bgmod.conf';
  try
    AssertNotNull('FMangoHudNextUi.MasterToggle created', goverlayform.FMangoHudNextUi.MasterToggle);
    AssertNotNull('FMhClassicMasterToggle created', goverlayform.FMhClassicMasterToggle);
    AssertNotNull('FVsMasterToggle created', goverlayform.FVsMasterToggle);
    AssertNotNull('FTweaksMasterToggle created', goverlayform.FTweaksMasterToggle);
    AssertNotNull('FTweaksHeaderBar created', goverlayform.FTweaksHeaderBar);

    // MangoHud Next toggle -> writes GOVERLAY_MANGOHUD and syncs Classic
    goverlayform.FMangoHudNextUi.MasterToggle.Checked := True;
    goverlayform.MangoHudMasterToggleChange(goverlayform.FMangoHudNextUi.MasterToggle);
    AssertTrue('Classic toggle synced ON', goverlayform.FMhClassicMasterToggle.Checked);
    Ini := TIniFile.Create(CfgPath);
    try
      AssertEquals('GOVERLAY_MANGOHUD written as 1', '1', Ini.ReadString('Config', 'GOVERLAY_MANGOHUD', '0'));
    finally
      Ini.Free;
    end;

    goverlayform.FMhClassicMasterToggle.Checked := False;
    goverlayform.MangoHudMasterToggleChange(goverlayform.FMhClassicMasterToggle);
    AssertFalse('Next toggle synced OFF', goverlayform.FMangoHudNextUi.MasterToggle.Checked);
    AssertFalse('FNavToolEnabled[0] is False when MangoHud OFF', goverlayform.FNavToolEnabled[0]);
    AssertTrue('FPresetsWrapper stays enabled when MangoHud OFF', goverlayform.FPresetsWrapper.Enabled);
    AssertTrue('FMhClassicMasterToggle stays enabled when MangoHud OFF', goverlayform.FMhClassicMasterToggle.Enabled);
    AssertTrue('visualTabSheet stays enabled when MangoHud OFF', goverlayform.visualTabSheet.Enabled);
    AssertTrue('performanceTabSheet stays enabled when MangoHud OFF', goverlayform.performanceTabSheet.Enabled);
    Ini := TIniFile.Create(CfgPath);
    try
      AssertEquals('GOVERLAY_MANGOHUD written as 0', '0', Ini.ReadString('Config', 'GOVERLAY_MANGOHUD', '1'));
    finally
      Ini.Free;
    end;

    // vkSumi toggle -> writes GOVERLAY_VKSUMI, keeps parent card enabled, disables inner controls, and syncs back
    goverlayform.FVsMasterToggle.Checked := True;
    goverlayform.VkSumiMasterToggleChange(goverlayform.FVsMasterToggle);
    Ini := TIniFile.Create(CfgPath);
    try
      AssertEquals('GOVERLAY_VKSUMI written as 1', '1', Ini.ReadString('Config', 'GOVERLAY_VKSUMI', '0'));
    finally
      Ini.Free;
    end;
    goverlayform.FVsMasterToggle.Checked := False;
    goverlayform.VkSumiMasterToggleChange(goverlayform.FVsMasterToggle);
    AssertFalse('IsVkSumiActive False when FVsMasterToggle OFF', goverlayform.IsVkSumiActive);
    AssertTrue('FVsCards[1] stays enabled when FVsMasterToggle OFF', goverlayform.FVsCards[1].Enabled);
    AssertTrue('FVsCards[2] stays enabled when FVsMasterToggle OFF', goverlayform.FVsCards[2].Enabled);
    if Assigned(goverlayform.FVsTrackbars[0]) then
      AssertFalse('FVsTrackbars[0] disabled when FVsMasterToggle OFF', goverlayform.FVsTrackbars[0].Enabled);
    goverlayform.FVsMasterToggle.Checked := True;
    goverlayform.VkSumiMasterToggleChange(goverlayform.FVsMasterToggle);
    goverlayform.FLoadingConfig := True;
    try
      goverlayform.FVsMasterToggle.Checked := False;
    finally
      goverlayform.FLoadingConfig := False;
    end;
    goverlayform.SyncVkSumiMasterToggle;
    AssertTrue('SyncVkSumiMasterToggle reads ON', goverlayform.FVsMasterToggle.Checked);

    // Tweaks toggle -> writes GOVERLAY_TWEAKS, updates FNavToolEnabled[3], and syncs back
    goverlayform.FTweaksMasterToggle.Checked := True;
    goverlayform.TweaksMasterToggleChange(goverlayform.FTweaksMasterToggle);
    AssertTrue('FNavToolEnabled[3] is True when Tweaks ON', goverlayform.FNavToolEnabled[3]);
    Ini := TIniFile.Create(CfgPath);
    try
      AssertEquals('GOVERLAY_TWEAKS written as 1', '1', Ini.ReadString('Config', 'GOVERLAY_TWEAKS', '0'));
    finally
      Ini.Free;
    end;
    goverlayform.FTweaksMasterToggle.Checked := False;
    goverlayform.TweaksMasterToggleChange(goverlayform.FTweaksMasterToggle);
    AssertFalse('FNavToolEnabled[3] is False when Tweaks OFF', goverlayform.FNavToolEnabled[3]);
    goverlayform.FTweaksMasterToggle.Checked := True;
    goverlayform.TweaksMasterToggleChange(goverlayform.FTweaksMasterToggle);
    goverlayform.FLoadingConfig := True;
    try
      goverlayform.FTweaksMasterToggle.Checked := False;
    finally
      goverlayform.FLoadingConfig := False;
    end;
    goverlayform.SyncTweaksMasterToggle;
    AssertTrue('SyncTweaksMasterToggle reads ON', goverlayform.FTweaksMasterToggle.Checked);
  finally
    goverlayform.FActiveGameName := SavedActive;
  end;
end;

procedure TGoverlayGuiTests.TestResetGuiBaselineStateHelper;
begin
  goverlayform.FLoadingConfig := True;
  goverlayform.FActiveGameName := 'DirtyStateGame';
  goverlayform.FActiveGamePath := '/tmp/dirty';
  goverlayform.FActiveGameIsNonSteam := True;
  goverlayform.FNavActive := 3;
  goverlayform.FRuntimeProfile := False;
  Clipbrd.Clipboard.AsText := 'dirty clipboard';
  ResetGuiBaselineState;
  AssertFalse('FLoadingConfig reset', goverlayform.FLoadingConfig);
  AssertEquals('FActiveGameName cleared', '', goverlayform.FActiveGameName);
  AssertEquals('FActiveGamePath cleared', '', goverlayform.FActiveGamePath);
  AssertFalse('FActiveGameIsNonSteam cleared', goverlayform.FActiveGameIsNonSteam);
  AssertEquals('FNavActive reset', 0, goverlayform.FNavActive);
  AssertTrue('FRuntimeProfile reset', goverlayform.FRuntimeProfile);
  AssertEquals('Clipboard cleared', '', Clipbrd.Clipboard.AsText);
end;

procedure TGoverlayGuiTests.TestHubApplyAccentPersistsAcrossNavigation;
const
  ACCENT_BG     = 'rgb(32,120,180)';
  ACCENT_BORDER = 'rgb(48,190,240)';
var
  Helper: TGameHubHelper;
  C: TControl;
  GameDir: string;
  i: Integer;

  procedure AssertApplyAccent(const AContext: string);
  begin
    C := FindNamedControl(goverlayform, 'hubApplyBitBtn');
    AssertTrue(AContext + ': Apply button exists', C is TBitBtn);
    AssertTrue(AContext + ': Apply button keeps cyan background',
      Pos(ACCENT_BG, ReadNativeWidgetStyleSheet(TBitBtn(C))) > 0);
    AssertTrue(AContext + ': Apply button keeps cyan border',
      Pos(ACCENT_BORDER, ReadNativeWidgetStyleSheet(TBitBtn(C))) > 0);
  end;

begin
  AssertTrue('Game Hub helper exists', Assigned(goverlayform.FGameHubHelper));
  Helper := TGameHubHelper(goverlayform.FGameHubHelper);

  try
    // Enter Game Hub context directly, matching the state after a game card click.
    goverlayform.FActiveGameName := 'HubAccentTestGame';
    goverlayform.FActiveGameAppId := '';
    goverlayform.FActiveGameIsNonSteam := True;
    GameDir := IsolatedHome + '/hub_accent_game';
    ForceDirectories(GameDir);
    goverlayform.FActiveGamePath := GameDir;
    Helper.ShowGameHub(nil);
    AssertApplyAccent('Initial Game Hub');

    // Leave to a sidebar tool tab and return: this hides gamesTabSheet and makes
    // LCL destroy/recreate the native Qt handles for the whole Hub.
    goverlayform.mangohudLabelClick(nil);
    AssertFalse('gamesTabSheet hidden while on MangoHud tab',
      goverlayform.gamesTabSheet.TabVisible);
    goverlayform.gamesLabelClick(nil);
    AssertTrue('Returned to Game Hub visible', Helper.IsHubVisible);
    AssertApplyAccent('Game Hub after return');

    // Switch to Global Hub, then leave and return twice to cover repeated entries.
    goverlayform.GlobalLogoClick(nil);
    AssertApplyAccent('Initial Global Hub');
    for i := 1 to 2 do
    begin
      goverlayform.mangohudLabelClick(nil);
      AssertFalse('gamesTabSheet hidden on Global Hub entry ' + IntToStr(i),
        goverlayform.gamesTabSheet.TabVisible);
      goverlayform.gamesLabelClick(nil);
      AssertTrue('Returned to Global Hub visible on entry ' + IntToStr(i), Helper.IsHubVisible);
      AssertApplyAccent('Global Hub after return ' + IntToStr(i));
    end;
  finally
    goverlayform.FActiveGameName := '';
    goverlayform.FActiveGamePath := '';
    goverlayform.FActiveGameAppId := '';
    goverlayform.FActiveGameIsNonSteam := False;
    goverlayform.FNavActive := 0;
    goverlayform.gamesLabelClick(nil);
  end;
end;

procedure TGoverlayGuiTests.TestPerfLogTelemetryGate;
var
  OldPerf, PerfPath, Content: string;
begin
  OldPerf := GetEnvironmentVariable('GOVERLAY_PERF');
  PerfPath := GetPerfLogPath;
  try
    if FileExists(PerfPath) then DeleteFile(PerfPath);
    TestUnsetEnv('GOVERLAY_PERF');
    PerfLogResetCache;
    PerfLog('unit_test', 7, 'off');
    AssertFalse('disabled telemetry does not create perf.log', FileExists(PerfPath));

    TestSetEnv('GOVERLAY_PERF', '1');
    PerfLogResetCache;
    PerfLog('unit_test', 7, 'on');
    AssertTrue('enabled telemetry writes perf.log', FileExists(PerfPath));
    Content := ReadFileText(PerfPath);
    AssertTrue('perf record has PERF prefix', Pos('[PERF]', Content) > 0);
    AssertTrue('perf record has phase', Pos('phase=unit_test', Content) > 0);
    AssertTrue('perf record has duration', Pos('ms=7', Content) > 0);
    AssertTrue('perf record has detail', Pos('detail=on', Content) > 0);
  finally
    TestRestoreEnv('GOVERLAY_PERF', OldPerf);
    PerfLogResetCache;
    if FileExists(PerfPath) then DeleteFile(PerfPath);
  end;
end;

procedure TGoverlayGuiTests.TestSidebarNavigationTelemetryAndSingleSetup;
var
  OldPerf, PerfPath, Content: string;
begin
  OldPerf := GetEnvironmentVariable('GOVERLAY_PERF');
  PerfPath := GetPerfLogPath;
  try
    TestSetEnv('GOVERLAY_PERF', '1');
    PerfLogResetCache;
    if FileExists(PerfPath) then DeleteFile(PerfPath);

    goverlayform.FActiveGameName := '';
    goverlayform.gamesLabelClick(nil);
    if FileExists(PerfPath) then DeleteFile(PerfPath);

    goverlayform.tweaksLabelClick(nil);
    Application.ProcessMessages;
    Content := ReadFileText(PerfPath);
    AssertTrue('nav telemetry logs state update', Pos('phase=nav_state_update', Content) > 0);
    AssertTrue('nav telemetry logs setup phase', Pos('phase=setup', Content) > 0);
    AssertTrue('nav telemetry logs layout phase', Pos('phase=layout', Content) > 0);
    AssertTrue('nav telemetry logs first idle phase', Pos('phase=nav_first_idle', Content) > 0);
    AssertEquals('tweaks setup runs once per sidebar switch',
      1, TestCountOccurrences('phase=tab_show ms=0 detail=tweaks', Content));

    if FileExists(PerfPath) then DeleteFile(PerfPath);
    goverlayform.goverlayPageControl.ActivePage := goverlayform.launchArgsTabSheet;
    goverlayform.goverlayPageControlChange(nil);
    Application.ProcessMessages;
    Content := ReadFileText(PerfPath);
    AssertEquals('launch args sub-tab setup runs once',
      1, TestCountOccurrences('phase=tab_show ms=0 detail=launch_args', Content));

    if FileExists(PerfPath) then DeleteFile(PerfPath);
    goverlayform.vkbasaltLabelClick(nil);
    Content := ReadFileText(PerfPath);
    AssertEquals('post-processing section setup runs once',
      1, TestCountOccurrences('phase=tab_show ms=0 detail=reshade', Content));

    if FileExists(PerfPath) then DeleteFile(PerfPath);
    goverlayform.optiscalerLabelClick(nil);
    Content := ReadFileText(PerfPath);
    AssertEquals('upscalers section setup runs once',
      1, TestCountOccurrences('phase=tab_show ms=0 detail=optiscaler', Content));

    if FileExists(PerfPath) then DeleteFile(PerfPath);
    goverlayform.FActiveGameName := 'PerfContextGame';
    goverlayform.mangohudLabelClick(nil);
    Content := ReadFileText(PerfPath);
    AssertEquals('game-context section switch prepares once',
      1, TestCountOccurrences('phase=tab_show ms=0 detail=preset', Content));

    if FileExists(PerfPath) then DeleteFile(PerfPath);
    goverlayform.FActiveGameName := '';
    goverlayform.mangohudLabelClick(nil);
    Content := ReadFileText(PerfPath);
    AssertEquals('global-context section switch prepares once',
      1, TestCountOccurrences('phase=tab_show ms=0 detail=preset', Content));

    TestUnsetEnv('GOVERLAY_PERF');
    PerfLogResetCache;
    if FileExists(PerfPath) then DeleteFile(PerfPath);
    goverlayform.tweaksLabelClick(nil);
    AssertFalse('disabled telemetry emits no file during navigation', FileExists(PerfPath));
  finally
    TestRestoreEnv('GOVERLAY_PERF', OldPerf);
    PerfLogResetCache;
    if FileExists(PerfPath) then DeleteFile(PerfPath);
    goverlayform.FActiveGameName := '';
  end;
end;

procedure TGoverlayGuiTests.TestSidebarReflowOnlyActiveAndNoReflowOnSwitch;
var
  PresetLeft, VisualW: Integer;
begin
  goverlayform.FActiveGameName := '';
  goverlayform.FNavCollapsed := False;
  goverlayform.FNavAnimCurrent := NAV_W_EXPANDED * 10;
  goverlayform.FNavAnimTarget := NAV_W_EXPANDED;
  goverlayform.mangohudLabelClick(nil);
  goverlayform.ApplyNavWidth(NAV_W_EXPANDED, True);
  goverlayform.goverlayPageControl.ActivePage := goverlayform.visualTabSheet;
  goverlayform.PrepareActiveTabShow(True);

  AssertTrue('visual tab active for reflow test',
    goverlayform.goverlayPageControl.ActivePage = goverlayform.visualTabSheet);
  PresetLeft := goverlayform.FPresetsWrapper.Left;
  VisualW := goverlayform.FVisualCards[0].Width;

  goverlayform.ApplyNavWidth(NAV_W_COLLAPSED, True);
  AssertEquals('hidden preset tab is not reflowed on width change',
    PresetLeft, goverlayform.FPresetsWrapper.Left);
  AssertTrue('active visual tab is reflowed on width change',
    goverlayform.FVisualCards[0].Width <> VisualW);

  goverlayform.ApplyNavWidth(NAV_W_EXPANDED, True);

  PresetLeft := goverlayform.FPresetsWrapper.Left;
  VisualW := goverlayform.FVisualCards[0].Width;
  goverlayform.SetNavActive(2);
  AssertEquals('SetNavActive does not reflow hidden preset tab',
    PresetLeft, goverlayform.FPresetsWrapper.Left);
  AssertEquals('SetNavActive does not reflow active visual tab',
    VisualW, goverlayform.FVisualCards[0].Width);

  goverlayform.SetNavActive(0);
end;

procedure TGoverlayGuiTests.TestSidebarAnimationElapsedAndSettles;
var
  OldPerf, PerfPath, Content: string;
  PresetLeft, VisualW: Integer;
begin
  OldPerf := GetEnvironmentVariable('GOVERLAY_PERF');
  PerfPath := GetPerfLogPath;
  try
    goverlayform.FActiveGameName := '';
    goverlayform.FNavCollapsed := False;
    goverlayform.FNavAnimCurrent := NAV_W_EXPANDED * 10;
    goverlayform.FNavAnimTarget := NAV_W_EXPANDED;
    goverlayform.mangohudLabelClick(nil);
    goverlayform.ApplyNavWidth(NAV_W_EXPANDED, True);
    goverlayform.goverlayPageControl.ActivePage := goverlayform.visualTabSheet;
    goverlayform.PrepareActiveTabShow(True);
    PresetLeft := goverlayform.FPresetsWrapper.Left;
    VisualW := goverlayform.FVisualCards[0].Width;

    TestSetEnv('GOVERLAY_PERF', '1');
    PerfLogResetCache;
    if FileExists(PerfPath) then DeleteFile(PerfPath);

    goverlayform.NavToggleClick(nil);
    // Simulate a delayed tick arriving well after the 180 ms animation window.
    goverlayform.FNavAnimStartTick := GetTickCount64 - 500;
    goverlayform.FNavAnimLastTick := goverlayform.FNavAnimStartTick;
    goverlayform.NavAnimTick(nil);

    AssertEquals('delayed tick snaps sidebar to target width',
      NAV_W_COLLAPSED, goverlayform.goverlayPaintBox.Width);
    AssertFalse('delayed tick stops sidebar animation timer',
      goverlayform.FNavAnimTimer.Enabled);
    AssertEquals('hidden preset tab remains untouched after collapse settle',
      PresetLeft, goverlayform.FPresetsWrapper.Left);
    AssertTrue('active visual tab reflows at final collapsed width',
      goverlayform.FVisualCards[0].Width <> VisualW);
    if FileExists(PerfPath) then
    begin
      Content := ReadFileText(PerfPath);
      AssertTrue('sidebar animation tick telemetry logged',
        Pos('phase=nav_anim_tick', Content) > 0);
    end;

    goverlayform.FNavCollapsed := False;
    goverlayform.FNavAnimCurrent := NAV_W_EXPANDED * 10;
    goverlayform.FNavAnimTarget := NAV_W_EXPANDED;
    goverlayform.ApplyNavCollapsed;
  finally
    TestRestoreEnv('GOVERLAY_PERF', OldPerf);
    PerfLogResetCache;
    if FileExists(PerfPath) then DeleteFile(PerfPath);
  end;
end;

procedure TGoverlayGuiTests.TestReducedMotionAndGameModeBypass;
var
  OldTest, OldReduce, OldGsDisplay, OldGsStats, OldSession: string;
  Panel: TPanel;
  Anim: TTabEntranceAnimator;
  Top0: Integer;
begin
  OldTest := GetEnvironmentVariable('GOVERLAY_TEST');
  OldReduce := GetEnvironmentVariable('GOVERLAY_REDUCE_MOTION');
  OldGsDisplay := GetEnvironmentVariable('GAMESCOPE_WAYLAND_DISPLAY');
  OldGsStats := GetEnvironmentVariable('GAMESCOPE_STATS');
  OldSession := GetEnvironmentVariable('DESKTOP_SESSION');
  Panel := TPanel.Create(goverlayform);
  Anim := TTabEntranceAnimator.Create;
  try
    Panel.Parent := goverlayform;
    Panel.Align := alNone;
    Panel.SetBounds(0, 0, 40, 40);
    Panel.Visible := True;
    Top0 := Panel.Top;

    TestSetEnv('GOVERLAY_TEST', '0');
    TestUnsetEnv('GOVERLAY_REDUCE_MOTION');
    TestUnsetEnv('GAMESCOPE_WAYLAND_DISPLAY');
    TestUnsetEnv('GAMESCOPE_STATS');
    TestSetEnv('DESKTOP_SESSION', 'plasma');

    TestSetEnv('GOVERLAY_REDUCE_MOTION', '1');
    ResetReducedMotionCache;
    Anim.StartForControls([Panel]);
    AssertFalse('reduced motion bypasses entrance timer', Anim.Active);
    AssertEquals('reduced motion leaves control at resting position', Top0, Panel.Top);
    goverlayform.FLastAnimatedTab := nil;
    goverlayform.TriggerTabEntranceAnimation;
    AssertFalse('reduced motion bypasses form tab trigger',
      goverlayform.FTabAnimator.Active);
    goverlayform.FLastAnimatedTab := goverlayform.goverlayPageControl.ActivePage;

    TestUnsetEnv('GOVERLAY_REDUCE_MOTION');
    TestSetEnv('GAMESCOPE_WAYLAND_DISPLAY', 'gamescope-0');
    ResetReducedMotionCache;
    Anim.StartForControls([Panel]);
    AssertFalse('gamescope display env bypasses entrance timer', Anim.Active);
    AssertEquals('gamescope display env leaves control at rest', Top0, Panel.Top);

    TestUnsetEnv('GAMESCOPE_WAYLAND_DISPLAY');
    TestSetEnv('DESKTOP_SESSION', 'gamescope-wayland');
    ResetReducedMotionCache;
    Anim.StartForControls([Panel]);
    AssertFalse('gamescope session bypasses entrance timer', Anim.Active);

    TestSetEnv('DESKTOP_SESSION', 'plasma');
    ResetReducedMotionCache;
    Anim.StartForControls([Panel]);
    AssertTrue('normal desktop still starts entrance animation', Anim.Active);
    AssertEquals('normal desktop shifts control for entrance',
      Top0 + TAB_ANIM_RISE_PX, Panel.Top);
    Anim.CancelAndSnap;
    AssertFalse('cancel stops animation', Anim.Active);
    AssertEquals('cancel snaps control to resting position', Top0, Panel.Top);
  finally
    Anim.Free;
    Panel.Free;
    TestRestoreEnv('GOVERLAY_TEST', OldTest);
    TestRestoreEnv('GOVERLAY_REDUCE_MOTION', OldReduce);
    TestRestoreEnv('GAMESCOPE_WAYLAND_DISPLAY', OldGsDisplay);
    TestRestoreEnv('GAMESCOPE_STATS', OldGsStats);
    TestRestoreEnv('DESKTOP_SESSION', OldSession);
    ResetReducedMotionCache;
  end;
end;

procedure TGoverlayGuiTests.TestEntranceAnimationTimePacingAndFrameSkip;
var
  OldTest, OldReduce, OldGsDisplay, OldGsStats, OldSession, OldPerf: string;
  PerfPath, Content: string;
  Panel: TPanel;
  Anim: TTabEntranceAnimator;
  Top0, i: Integer;
begin
  OldTest := GetEnvironmentVariable('GOVERLAY_TEST');
  OldReduce := GetEnvironmentVariable('GOVERLAY_REDUCE_MOTION');
  OldGsDisplay := GetEnvironmentVariable('GAMESCOPE_WAYLAND_DISPLAY');
  OldGsStats := GetEnvironmentVariable('GAMESCOPE_STATS');
  OldSession := GetEnvironmentVariable('DESKTOP_SESSION');
  OldPerf := GetEnvironmentVariable('GOVERLAY_PERF');
  PerfPath := GetPerfLogPath;
  Panel := TPanel.Create(goverlayform);
  Anim := TTabEntranceAnimator.Create;
  try
    Panel.Parent := goverlayform;
    Panel.Align := alNone;
    Panel.SetBounds(0, 0, 40, 40);
    Panel.Visible := True;
    Top0 := Panel.Top;

    TestSetEnv('GOVERLAY_TEST', '0');
    TestUnsetEnv('GOVERLAY_REDUCE_MOTION');
    TestUnsetEnv('GAMESCOPE_WAYLAND_DISPLAY');
    TestUnsetEnv('GAMESCOPE_STATS');
    TestSetEnv('DESKTOP_SESSION', 'plasma');
    ResetReducedMotionCache;
    TestSetEnv('GOVERLAY_PERF', '1');
    PerfLogResetCache;
    if FileExists(PerfPath) then DeleteFile(PerfPath);

    Anim.StartForControls([Panel]);
    AssertTrue('animation starts in normal mode', Anim.Active);
    AssertEquals('first frame starts 16px below rest', Top0 + TAB_ANIM_RISE_PX, Panel.Top);

    // Let the first timer tick capture the start timestamp, then simulate a
    // rendering stall longer than the 180 ms animation window.
    for i := 1 to 3 do
    begin
      Sleep(20);
      Application.ProcessMessages;
    end;
    AssertTrue('animation still active before delayed frame', Anim.Active);
    Sleep(250);
    Application.ProcessMessages;

    AssertFalse('delayed tick finishes animation immediately', Anim.Active);
    AssertEquals('delayed tick snaps control to resting position', Top0, Panel.Top);
    AssertTrue('tab animation tick telemetry logged', FileExists(PerfPath));
    if FileExists(PerfPath) then
    begin
      Content := ReadFileText(PerfPath);
      AssertTrue('tab animation tick phase recorded',
        Pos('phase=tab_anim_tick', Content) > 0);
    end;
  finally
    Anim.Free;
    Panel.Free;
    TestRestoreEnv('GOVERLAY_TEST', OldTest);
    TestRestoreEnv('GOVERLAY_REDUCE_MOTION', OldReduce);
    TestRestoreEnv('GAMESCOPE_WAYLAND_DISPLAY', OldGsDisplay);
    TestRestoreEnv('GAMESCOPE_STATS', OldGsStats);
    TestRestoreEnv('DESKTOP_SESSION', OldSession);
    TestRestoreEnv('GOVERLAY_PERF', OldPerf);
    ResetReducedMotionCache;
    PerfLogResetCache;
    if FileExists(PerfPath) then DeleteFile(PerfPath);
  end;
end;

procedure TGoverlayGuiTests.TestSidebarThumbnailPaintCache;
var
  OldCollapsed, OldActive: Integer;
  BeforeBuilds, BeforeHits: Integer;
begin
  OldCollapsed := Ord(goverlayform.FNavCollapsed);
  OldActive := goverlayform.FNavActive;
  goverlayform.FNavActive := 1;
  goverlayform.FActiveGameName := '';
  goverlayform.FNavCollapsed := False;
  goverlayform.LoadGlobalThumb;
  goverlayform.goverlayPaintBoxPaint(nil);

  BeforeBuilds := goverlayform.FSidebarThumbCacheBuilds;
  BeforeHits := goverlayform.FSidebarThumbCacheHits;
  goverlayform.goverlayPaintBoxPaint(nil);
  AssertEquals('repeated sidebar paint reuses cached thumbnail',
    BeforeBuilds, goverlayform.FSidebarThumbCacheBuilds);
  AssertTrue('repeated sidebar paint records cache hit',
    goverlayform.FSidebarThumbCacheHits > BeforeHits);

  goverlayform.InvalidateSidebarThumbCache;
  goverlayform.goverlayPaintBoxPaint(nil);
  AssertEquals('invalidated thumbnail cache rebuilds once',
    BeforeBuilds + 1, goverlayform.FSidebarThumbCacheBuilds);

  BeforeBuilds := goverlayform.FSidebarThumbCacheBuilds;
  goverlayform.FNavCollapsed := True;
  goverlayform.goverlayPaintBoxPaint(nil);
  AssertEquals('collapsed state change invalidates thumbnail cache',
    BeforeBuilds + 1, goverlayform.FSidebarThumbCacheBuilds);

  goverlayform.FNavCollapsed := OldCollapsed <> 0;
  goverlayform.FNavActive := OldActive;
  goverlayform.InvalidateSidebarThumbCache;
end;

procedure TGoverlayGuiTests.TestLibraryHoverTimeBasedAndNoBitmapRebuild;
var
  Card: TPanel;
  Img: TImage;
  Bmp: TBitmap;
  Orig: TLazIntfImage;
  BaseLeft, BaseTop: Integer;
begin
  goverlayform.gamesLabelClick(nil);
  Application.ProcessMessages;
  if Assigned(goverlayform.FGamesPanel) then
    goverlayform.FGamesPanel.Handle;
  Card := TPanel.Create(goverlayform.FGamesPanel);
  Img := TImage.Create(Card);
  Bmp := TBitmap.Create;
  try
    Card.Parent := goverlayform.FGamesPanel;
    Card.Align := alNone;
    Card.SetBounds(300, 300, CARD_W, CARD_H);
    Img.Parent := Card;
    Img.Tag := 9995;
    Img.SetBounds(0, 0, CARD_W, CARD_H);
    Card.Handle;
    Bmp.SetSize(10, 10);
    Img.Picture.Bitmap.Assign(Bmp);
    Orig := TLazIntfImage.Create(4, 4);
    Orig.CreateData;
    goverlayform.FCardPanels.Add(Card);
    goverlayform.FOrigCovers.Add(Orig);

    goverlayform.FHoveredCard := nil;
    if Assigned(goverlayform.FHoverTimer) then
      goverlayform.FHoverTimer.Enabled := False;
    BaseLeft := Card.Left;
    BaseTop := Card.Top;

    TGamesTabHelper(goverlayform.FGamesHelper).GameCardMouseEnter(Img);
    AssertTrue('hover entered on card', goverlayform.FHoveredCard = Card);
    AssertTrue('hover animation timer enabled', goverlayform.FHoverTimer.Enabled);

    Sleep(250);
    goverlayform.HoverTimerTick(nil);
    AssertTrue('hover remains on card at expanded target',
      goverlayform.FHoveredCard = Card);
    AssertFalse('elapsed hover tick finishes immediately',
      goverlayform.FHoverTimer.Enabled);
    AssertEquals('card reaches expanded size', CARD_W + 6, Card.Width);
    AssertEquals('cover image was not rebuilt during hover',
      10, Img.Picture.Bitmap.Width);

    TGamesTabHelper(goverlayform.FGamesHelper).GameCardMouseLeave(Img);
    AssertTrue('hover leave starts animation', goverlayform.FHoverTimer.Enabled);
    Sleep(250);
    goverlayform.HoverTimerTick(nil);
    AssertTrue('hovered card cleared after leave settles',
      goverlayform.FHoveredCard = nil);
    AssertFalse('hover timer stops after leave settles',
      goverlayform.FHoverTimer.Enabled);
    AssertEquals('hover restores original left', BaseLeft, Card.Left);
    AssertEquals('hover restores original top', BaseTop, Card.Top);
    AssertEquals('hover restores original width', CARD_W, Card.Width);
    AssertEquals('hover restores original height', CARD_H, Card.Height);
    AssertEquals('hover restores image width', CARD_W, Img.Width);
    AssertEquals('hover restores image height', CARD_H, Img.Height);
  finally
    if Assigned(goverlayform.FHoverTimer) then
      goverlayform.FHoverTimer.Enabled := False;
    goverlayform.FHoveredCard := nil;
    if Assigned(goverlayform.FCardPanels) then
      goverlayform.FCardPanels.Remove(Card);
    if Assigned(goverlayform.FOrigCovers) then
      goverlayform.FOrigCovers.Remove(Orig);
    Orig.Free;
    Bmp.Free;
    Img.Free;
    Card.Free;
  end;
end;

procedure TGoverlayGuiTests.TestTabThemeApplicationCacheSkipsAndInvalidates;
var
  SavedTheme: TThemeMode;
  Dummy: TPanel;
  RevBefore: Integer;
begin
  SavedTheme := CurrentTheme;
  Dummy := TPanel.Create(nil);
  try
    CurrentTheme := tmDark;

    // Prime all caches for dark theme.
    TMangoHudUiHelper(goverlayform.FMangoHelper).UpdateVisualCardTheme;
    TMangoHudUiHelper(goverlayform.FMangoHelper).UpdatePerfCardTheme;
    TMangoHudUiHelper(goverlayform.FMangoHelper).UpdateMetricsCardTheme;
    TMangoHudUiHelper(goverlayform.FMangoHelper).UpdateExtrasCardTheme;
    TVkBasaltTabHelper(goverlayform.FBasaltHelper).UpdateVkBasaltTheme;
    TReshadeTabHelper(goverlayform.FReshadeHelper).UpdateReShadeTheme;

    goverlayform.pcidevComboBox.Font.Color := clRed;
    goverlayform.FPerfScrollBox.Color := clRed;
    goverlayform.gpunameEdit.Font.Color := clRed;
    goverlayform.networkComboBox.Font.Color := clRed;
    goverlayform.casLabel.Font.Color := clRed;
    goverlayform.reshadeTabSheet.Color := clRed;

    // Same theme + same revision: all theme updaters must skip and leave sentinels.
    TMangoHudUiHelper(goverlayform.FMangoHelper).UpdateVisualCardTheme;
    TMangoHudUiHelper(goverlayform.FMangoHelper).UpdatePerfCardTheme;
    TMangoHudUiHelper(goverlayform.FMangoHelper).UpdateMetricsCardTheme;
    TMangoHudUiHelper(goverlayform.FMangoHelper).UpdateExtrasCardTheme;
    TVkBasaltTabHelper(goverlayform.FBasaltHelper).UpdateVkBasaltTheme;
    TReshadeTabHelper(goverlayform.FReshadeHelper).UpdateReShadeTheme;

    AssertEquals('visual theme cache skips repeated update', clRed,
      goverlayform.pcidevComboBox.Font.Color);
    AssertEquals('performance theme cache skips repeated update', clRed,
      goverlayform.FPerfScrollBox.Color);
    AssertEquals('metrics theme cache skips repeated update', clRed,
      goverlayform.gpunameEdit.Font.Color);
    AssertEquals('extras theme cache skips repeated update', clRed,
      goverlayform.networkComboBox.Font.Color);
    AssertEquals('vkBasalt theme cache skips repeated update', clRed,
      goverlayform.casLabel.Font.Color);
    AssertEquals('ReShade theme cache skips repeated update', clRed,
      goverlayform.reshadeTabSheet.Color);

    // Any ApplyTheme call advances the revision and invalidates cached passes.
    RevBefore := GetThemeRevision;
    ApplyTheme(Dummy, tmDark);
    AssertTrue('ApplyTheme advances theme revision', GetThemeRevision > RevBefore);

    TMangoHudUiHelper(goverlayform.FMangoHelper).UpdateVisualCardTheme;
    TMangoHudUiHelper(goverlayform.FMangoHelper).UpdatePerfCardTheme;
    TMangoHudUiHelper(goverlayform.FMangoHelper).UpdateMetricsCardTheme;
    TMangoHudUiHelper(goverlayform.FMangoHelper).UpdateExtrasCardTheme;
    TVkBasaltTabHelper(goverlayform.FBasaltHelper).UpdateVkBasaltTheme;
    TReshadeTabHelper(goverlayform.FReshadeHelper).UpdateReShadeTheme;

    AssertTrue('visual theme reapplied after revision change',
      goverlayform.pcidevComboBox.Font.Color <> clRed);
    AssertTrue('performance theme reapplied after revision change',
      goverlayform.FPerfScrollBox.Color <> clRed);
    AssertTrue('metrics theme reapplied after revision change',
      goverlayform.gpunameEdit.Font.Color <> clRed);
    AssertTrue('extras theme reapplied after revision change',
      goverlayform.networkComboBox.Font.Color <> clRed);
    AssertTrue('vkBasalt theme reapplied after revision change',
      goverlayform.casLabel.Font.Color <> clRed);
    AssertTrue('ReShade theme reapplied after revision change',
      goverlayform.reshadeTabSheet.Color <> clRed);
  finally
    CurrentTheme := SavedTheme;
    TMangoHudUiHelper(goverlayform.FMangoHelper).UpdateVisualCardTheme;
    TMangoHudUiHelper(goverlayform.FMangoHelper).UpdatePerfCardTheme;
    TMangoHudUiHelper(goverlayform.FMangoHelper).UpdateMetricsCardTheme;
    TMangoHudUiHelper(goverlayform.FMangoHelper).UpdateExtrasCardTheme;
    TVkBasaltTabHelper(goverlayform.FBasaltHelper).UpdateVkBasaltTheme;
    TReshadeTabHelper(goverlayform.FReshadeHelper).UpdateReShadeTheme;
    Dummy.Free;
  end;
end;

procedure TGoverlayGuiTests.TestScrollRouterSyntheticWheel;
{$IFDEF LCLqt6}
var
  Host: TForm;
  SB: TScrollBox;
  Content: TPanel;
  Paint: TPaintBox;
  Custom: TTestWheelScroller;
  Pt: TPoint;
  PosBefore, PosAfter: Integer;
  Hit: TControl;
{$ENDIF}
begin
  {$IFDEF LCLqt6}
  AssertTrue('ScrollRouter installed on Qt application',
    Assigned(ScrollRouter) and ScrollRouter.Installed);

  Host := TForm.CreateNew(nil);
  Custom := TTestWheelScroller.Create;
  try
    Host.Position := poDesigned;
    Host.Left := 40;
    Host.Top := 40;
    Host.Width := 420;
    Host.Height := 320;
    Host.BorderStyle := bsNone;
    Host.Show;

    SB := TScrollBox.Create(Host);
    SB.Parent := Host;
    SB.Align := alClient;
    SB.BorderStyle := bsNone;
    SB.AutoScroll := False;
    SB.HorzScrollBar.Visible := False;
    SB.VertScrollBar.Range := 1400;
    SB.VertScrollBar.Page := 240;

    Content := TPanel.Create(SB);
    Content.Parent := SB;
    Content.BevelOuter := bvNone;
    Content.SetBounds(0, 0, 360, 1400);

    Paint := TPaintBox.Create(Content);
    Paint.Parent := Content;
    Paint.SetBounds(12, 12, 160, 90);

    Application.ProcessMessages;
    SB.UpdateScrollbars;
    Application.ProcessMessages;

    AssertTrue('synthetic scrollbox has vertical range',
      SB.VertScrollBar.Range > SB.VertScrollBar.Page);
    AssertTrue('scrollbox handle allocated', SB.HandleAllocated);
    AssertTrue('paintbox handle allocated', Paint.Parent.HandleAllocated);

    // High-resolution / pixelDelta-only touchpad event over the scrollbox.
    SB.VertScrollBar.Position := 0;
    ScrollRouter.ResetAccumulators;
    Pt := Content.ClientToScreen(Point(40, 40));
    SendSyntheticQtWheel(SB, Pt, 0, -12);
    Application.ProcessMessages;
    AssertEquals('pixelDelta-only wheel scrolls standard scrollbox by 12px',
      12, SB.VertScrollBar.Position);

    // Ordinary wheel notch: one normalized 48px step, no double scroll.
    SB.VertScrollBar.Position := 0;
    ScrollRouter.ResetAccumulators;
    SendSyntheticQtWheel(SB, Pt, -120, 0);
    Application.ProcessMessages;
    AssertEquals('one wheel notch scrolls exactly 48px once',
      48, SB.VertScrollBar.Position);

    // Tiny angle delta accumulates and still scrolls.
    SB.VertScrollBar.Position := 0;
    ScrollRouter.ResetAccumulators;
    PosBefore := SB.VertScrollBar.Position;
    SendSyntheticQtWheel(SB, Pt, -3, 0);
    SendSyntheticQtWheel(SB, Pt, -3, 0);
    Application.ProcessMessages;
    PosAfter := SB.VertScrollBar.Position;
    AssertTrue('small high-resolution angle deltas accumulate into movement',
      PosAfter > PosBefore);

    // Registered custom-painted scroller receives normalized pixel delta.
    ScrollRouter.RegisterCustomScroller(Paint, @Custom.Handle);
    try
      ScrollRouter.ResetAccumulators;
      Pt := Paint.ClientToScreen(Point(20, 20));
      if Assigned(QtWidgetSet) then
        QtWidgetSet.InvalidateWidgetAtCache;
      Hit := FindControlAtPosition(Pt, False);
      AssertTrue('hit-test resolves paintbox graphic control',
        Hit = Paint);
      SendSyntheticQtWheel(SB, Pt, 0, -7);
      AssertEquals('custom scroller called once', 1, Custom.Calls);
      AssertEquals('custom scroller receives vertical pixel delta',
        -7, Custom.LastY);
    finally
      ScrollRouter.UnregisterCustomScroller(Paint);
    end;

    // Unrelated point without a scroll target is not consumed.
    AssertFalse('no scroll target returns unhandled',
      ScrollRouter.RouteWheelToControl(nil, 0, -10));
  finally
    ScrollRouter.ResetAccumulators;
    Custom.Free;
    Host.Free;
  end;
  {$ENDIF}
end;

procedure TGoverlayGuiTests.TestRightStickScrollsFocusedSurface;
var
  Nav: TGamepadNavManager;
  OrigEngine: TMangoHudEngine;
  Card: TPanel;
  SB: TScrollBox;
  PosDown, i: Integer;
begin
  Nav := goverlayform.FGamepadNav;
  OrigEngine := goverlayform.FMangoHudEngine;
  try
    Nav.ActiveWindowOverride := 1;
    goverlayform.FMangoHudEnginePill.SetEngine(mheNext, True);
    goverlayform.mangohudLabelClick(nil);
    Application.ProcessMessages;
    goverlayform.FMangoHudNextUi.ReloadThemes;
    Application.ProcessMessages;

    SB := goverlayform.FMangoHudNextUi.MuralScrollBox;
    Card := goverlayform.FMangoHudNextUi.GetMuralCardPanel('horizontal-clean');
    AssertTrue('Mural card resolves for right-stick scroll test', Assigned(Card));
    AssertTrue('Mural has vertical scroll range',
      SB.VertScrollBar.Range > SB.VertScrollBar.Page);

    SB.VertScrollBar.Position := 0;
    Nav.FocusControlExplicit(Card);
    Nav.HandleRightStick(0, 0);
    for i := 1 to 6 do
      Nav.HandleRightStick(0, 0.8);
    Application.ProcessMessages;
    AssertTrue('Right Stick down scrolls focused scrollable surface',
      SB.VertScrollBar.Position > 0);
    AssertTrue('FocusRing remains in spatial mode while scrolling',
      Nav.FocusRing.Visible);

    PosDown := SB.VertScrollBar.Position;
    for i := 1 to 3 do
      Nav.HandleRightStick(0, -0.8);
    Application.ProcessMessages;
    AssertTrue('Right Stick up scrolls back',
      SB.VertScrollBar.Position < PosDown);
    AssertTrue('Hint bar advertises Right Stick Scroll',
      Pos('Scroll', Nav.HintBar.HintText) > 0);
    AssertFalse('Hint bar no longer advertises virtual mouse',
      Pos('Mouse', Nav.HintBar.HintText) > 0);

    // Fallback: with no focused control (e.g. focus on sidebar), Right Stick
    // scrolls the primary visible scrollable surface of the active tab.
    SB.VertScrollBar.Position := 0;
    Nav.FocusControlExplicit(nil);
    Nav.HandleRightStick(0, 0);
    for i := 1 to 4 do
      Nav.HandleRightStick(0, 0.8);
    Application.ProcessMessages;
    AssertTrue('Right Stick scrolls primary tab surface without focused control',
      SB.VertScrollBar.Position > 0);
  finally
    Nav.HandleRightStick(0, 0);
    Nav.ActiveWindowOverride := -1;
    Nav.NotifyRealMouseMove;
    goverlayform.FMangoHudEnginePill.SetEngine(OrigEngine, True);
    goverlayform.gamesLabelClick(nil);
  end;
end;

procedure TGoverlayGuiTests.TestHintPillFloatingClickThroughAndDockAvoidance;
var
  Nav: TGamepadNavManager;
  Bar: TGamepadHintBar;
  Panel: TPanel;
  Dock: TPanel;
  ClientHBefore: Integer;
  DockTL, DockBR: TPoint;
  DockRect, PillRect: TRect;
  Hit: TControl;
  Pt: TPoint;
  LongText: string;
begin
  Nav := goverlayform.FGamepadNav;
  AssertTrue('FGamepadNav assigned', Assigned(Nav));
  Bar := Nav.HintBar;
  Panel := Bar.Panel;
  try
    Nav.ActiveWindowOverride := 1;
    goverlayform.mangohudLabelClick(nil);
    Application.ProcessMessages;
    Nav.HandleAction(gaDown);
    Application.ProcessMessages;

    AssertTrue('Hint pill visible after gamepad input', Bar.Visible);
    AssertTrue('Hint pill is not aligned in form layout',
      Panel.Align = alNone);
    AssertTrue('Hint pill parent is main form', Panel.Parent = goverlayform);
    AssertTrue('Hint pill parsed icon/label items', Bar.HintItemCount >= 4);
    Panel.Repaint;
    Application.ProcessMessages;

    // Click-through in Qt: panel widget ignores pointer events.
    AssertTrue('Hint pill panel handle allocated', Panel.HandleAllocated);
    AssertTrue('Hint pill panel has Qt transparent-for-mouse attribute',
      QWidget_testAttribute(TQtWidget(Panel.Handle).Widget,
        QtWA_TransparentForMouseEvents));

    Pt := Panel.ClientToScreen(Point(Panel.Width div 2, Panel.Height div 2));
    if Assigned(QtWidgetSet) then
      QtWidgetSet.InvalidateWidgetAtCache;
    Hit := FindControlAtPosition(Pt, False);
    AssertTrue('Hit test over hint pill resolves underlying control',
      Assigned(Hit) and (Hit <> Panel) and (Hit <> Bar.LabelControl));

    // Showing/hiding the pill does not reserve or alter content layout height.
    ClientHBefore := goverlayform.goverlayPanel.ClientHeight;
    Bar.Hide;
    Application.ProcessMessages;
    AssertEquals('Hiding hint pill does not change content height',
      ClientHBefore, goverlayform.goverlayPanel.ClientHeight);
    Bar.ShowHints(
      '[A] Select   [B] Back   [LB/RB] Sub-tabs   [X] Toggle   [Start] Save   [RS] Scroll');
    Application.ProcessMessages;
    AssertEquals('Showing hint pill does not change content height',
      ClientHBefore, goverlayform.goverlayPanel.ClientHeight);

    // Long hint text must still avoid the floating action dock and stay in bounds.
    AssertTrue('Floating dock visible on MangoHud', goverlayform.FFADock.Visible);
    LongText := StringOfChar('W', 240);
    Bar.ShowHints(LongText);
    Application.ProcessMessages;
    Dock := goverlayform.FFADock.ContainerPanel;
    AssertTrue('Dock container assigned', Assigned(Dock));
    DockTL := goverlayform.ScreenToClient(Dock.ClientToScreen(Point(0, 0)));
    DockBR := goverlayform.ScreenToClient(
      Dock.ClientToScreen(Point(Dock.Width, Dock.Height)));
    DockRect := Rect(DockTL.X, DockTL.Y, DockBR.X, DockBR.Y);
    PillRect := Rect(Panel.Left, Panel.Top,
      Panel.Left + Panel.Width, Panel.Top + Panel.Height);
    AssertFalse('Hint pill avoids overlapping floating action dock',
      IntersectRect(PillRect, PillRect, DockRect));
    AssertTrue('Hint pill stays horizontally within form',
      (Panel.Left >= 0) and (Panel.Left + Panel.Width <= goverlayform.ClientWidth));
    AssertTrue('Hint pill stays vertically within form',
      (Panel.Top >= 0) and (Panel.Top + Panel.Height <= goverlayform.ClientHeight));
    AssertTrue('Hint pill stays compact (not full-width bar)',
      Panel.Width < goverlayform.ClientWidth - 16);

    Nav.NotifyContextChanged;
    Application.ProcessMessages;
  finally
    Nav.ActiveWindowOverride := -1;
    Nav.NotifyRealMouseMove;
    Bar.Hide;
  end;
end;

procedure TGoverlayGuiTests.TestSidebarVisibilityBatchesPreserveTabSets;
begin
  goverlayform.FActiveGameName := '';

  goverlayform.gamesLabelClick(nil);
  AssertTrue('Library active after sidebar switch',
    goverlayform.goverlayPageControl.ActivePage = goverlayform.gamesTabSheet);
  AssertTrue('games tab visible', goverlayform.gamesTabSheet.TabVisible);
  AssertFalse('mango preset hidden on Library', goverlayform.presetTabSheet.TabVisible);
  AssertFalse('optiscaler hidden on Library', goverlayform.optiscalerTabSheet.TabVisible);

  goverlayform.mangohudLabelClick(nil);
  AssertTrue('MangoHud active after sidebar switch',
    goverlayform.goverlayPageControl.ActivePage = goverlayform.presetTabSheet);
  AssertTrue('MangoHud preset visible', goverlayform.presetTabSheet.TabVisible);
  AssertTrue('MangoHud visual visible', goverlayform.visualTabSheet.TabVisible);
  AssertTrue('MangoHud performance visible', goverlayform.performanceTabSheet.TabVisible);
  AssertTrue('MangoHud metrics visible', goverlayform.metricsTabSheet.TabVisible);
  AssertTrue('MangoHud extras visible', goverlayform.extrasTabSheet.TabVisible);
  AssertFalse('games hidden on MangoHud', goverlayform.gamesTabSheet.TabVisible);
  AssertFalse('optiscaler hidden on MangoHud', goverlayform.optiscalerTabSheet.TabVisible);

  goverlayform.vkbasaltLabelClick(nil);
  AssertTrue('ReShade active after Post processing switch',
    goverlayform.goverlayPageControl.ActivePage = goverlayform.reshadeTabSheet);
  AssertTrue('ReShade visible on Post processing', goverlayform.reshadeTabSheet.TabVisible);
  AssertTrue('vkSumi visible on Post processing', goverlayform.vksumiTabSheet.TabVisible);
  AssertFalse('MangoHud hidden on Post processing', goverlayform.presetTabSheet.TabVisible);
  AssertFalse('Upscalers hidden on Post processing', goverlayform.optiscalerTabSheet.TabVisible);

  goverlayform.optiscalerLabelClick(nil);
  AssertTrue('OptiScaler active after Upscalers switch',
    goverlayform.goverlayPageControl.ActivePage = goverlayform.optiscalerTabSheet);
  AssertTrue('OptiScaler visible', goverlayform.optiscalerTabSheet.TabVisible);
  AssertTrue('Lossless visible', goverlayform.losslessScalingTabSheet.TabVisible);
  AssertTrue('Frame limiter visible',
    (not Assigned(goverlayform.frameLimiterTabSheet)) or
    goverlayform.frameLimiterTabSheet.TabVisible);
  AssertFalse('post-processing hidden on Upscalers', goverlayform.reshadeTabSheet.TabVisible);
  AssertFalse('MangoHud hidden on Upscalers', goverlayform.presetTabSheet.TabVisible);

  goverlayform.tweaksLabelClick(nil);
  AssertTrue('Tweaks active after Tweaks switch',
    goverlayform.goverlayPageControl.ActivePage = goverlayform.tweaksTabSheet);
  AssertTrue('Tweaks visible', goverlayform.tweaksTabSheet.TabVisible);
  AssertTrue('Launch options visible', goverlayform.launchArgsTabSheet.TabVisible);
  AssertFalse('Upscalers hidden on Tweaks', goverlayform.optiscalerTabSheet.TabVisible);
  AssertFalse('MangoHud hidden on Tweaks', goverlayform.presetTabSheet.TabVisible);
end;

initialization
  RegisterTest(TGoverlayGuiTests);

end.
