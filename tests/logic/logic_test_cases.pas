unit logic_test_cases;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, pe_utils, mangohud_next_designer_model, mangohud_next_designer_canvas;

type
  TAppImageManagerTests = class(TTestCase)
  published
    procedure TestParseSha256Text;
    procedure TestParseAppImageReleaseJsonSidecar;
    procedure TestParseAppImageReleaseJsonDigest;
    procedure TestParseAppImageReleaseJsonMissingArch;
    procedure TestVerifyAppImageFileCases;
    procedure TestApplyAppImageUpdateAtomicSwap;
    procedure TestIntegrationPromptEligibility;
    procedure TestInstallDesktopIntegration;
  end;

  TDriverPreferenceTests = class(TTestCase)
  published
    procedure TestRoundTrip;
    procedure TestLowercasesValue;
  end;

  TScrollInputTests = class(TTestCase)
  published
    procedure TestNormalizePixelAndAngleDeltas;
    procedure TestAccumulatorFractionsAndSignChange;
    procedure TestWheelDeltaPixelConversion;
    procedure TestScrollPositionClamping;
  end;

  TOptiScalerIniTests = class(TTestCase)
  published
    procedure TestIniRoundTrip;
    procedure TestSectionBracketFlexibility;
    procedure TestDlssNrConfigRoundTrip;
    procedure TestDlssNrResolvedArchPersistence;
    procedure TestDlssNrIniGeneration;
    procedure TestDlssNrDirectFileDeploymentAndManifestCleanup;
    procedure TestDlssNr009CacheAndManifestLayout;
    procedure TestIsDlssNrInstalledFallbackArchitecture;
    procedure TestDlssNrArchitecturePathResolution;
    procedure TestParseDlssNr32Release;
    procedure TestParseDlssNrLatestRelease;
    procedure TestIsDlssNrUpdateAvailable;
    procedure TestExtractDlssNrModelTargetsRequestedArch;
    procedure TestMakeDlssNrDerivedNetworks;
    procedure TestMakeDlssNrDerivedNetworks010Hotfix;
    procedure TestHelixSrConfigRoundTrip;
    procedure TestHelixSrIniGeneration;
    procedure TestParseOptiScalerManifestDlssEnabler;
    procedure TestSaveOptiScalerConfigRespectsToolEnabled;
    procedure TestFsr4UpdatePolicyAndLoadConsistency;
    procedure TestBgmodFsr4MultiDllAndEnvIsolation;
  end;

  TSandboxIsolationTests = class(TTestCase)
  published
    procedure TestIsSafeSandboxDirValid;
    procedure TestIsSafeSandboxDirRejectsUnsafePaths;
    procedure TestIsSafeSandboxDirRejectsTraversal;
    procedure TestIsSafeSandboxDirAcceptsDottedNames;
  end;

  TSubprocessCaptureTests = class(TTestCase)
  published
    procedure TestCaptureExceedsPipeCapacity;
    procedure TestCaptureEmptyAndFailure;
    procedure TestCaptureLargeReleaseJsonParses;
  end;

  TVkSumiLogicTests = class(TTestCase)
  published
    procedure TestIsVkSumiAtDefaults;
    procedure TestSaveVkSumiConfigDefaultsFlag;
    procedure TestSaveVkSumiConfigCustomizedFlag;
  end;

  TVkBasaltLogicTests = class(TTestCase)
  published
    procedure TestPipelineEffectsSerializationOrder;
    procedure TestPipelineEffectsLoadOrder;
    procedure TestFallbackWhenPipelineEffectsNil;
    procedure TestLutSerializationAndLoad;
    procedure TestVkBasaltManifestOptInStructure;
    procedure TestVkBasaltSanitizationCleansCorruptManifest;
    procedure TestVkPostConfigRoundTrip;
    procedure TestVkPostIssue529Fixes;
    procedure TestVkPost091Features;
    procedure TestVkPost131Features;
    procedure TestVkPost140Features;
    procedure TestSharedReShadeShadersAndVkBasaltSubdirs;
    procedure TestParseReshadeFxUniforms;
  end;

  TGpuNameExtractionTests = class(TTestCase)
  published
    procedure TestAmdGpuExtraction;
    procedure TestNvidiaGpuExtraction;
    procedure TestIntelGpuExtraction;
    procedure TestIntelArcExtraction;
    procedure TestSteamDeckCustomGpuExtraction;
    procedure TestFullLspciPrefixHandling;
  end;

  TMangoHudGpuListTests = class(TTestCase)
  published
    procedure TestGpuListSinglePrimary;
    procedure TestGpuListSingleSecondary;
    procedure TestGpuListBothGpus;
    procedure TestPciDevWrittenForSelectedGpu;
    procedure TestBothGpusIgnoresPciDev;
    procedure TestParseLspciGpuLine;
    procedure TestFindGpuIndexByPciAddr;
  end;

  TMangoHudFlatpakIsolationTests = class(TTestCase)
  published
    procedure TestPerGameSaveDoesNotOverwriteSteamFlatpak;
    procedure TestPerGameFpsOnlyDoesNotOverwriteSteamFlatpak;
    procedure TestGlobalSaveMirrorsToSteamFlatpak;
  end;

  TMangoHudColorParsingTests = class(TTestCase)
  published
    procedure TestHexToColorParsing;
    procedure TestOptiForceReflexLoadingLogic;
  end;

  TClearConfigTests = class(TTestCase)
  published
    procedure TestPreserveNonEmptyBackups;
    procedure TestPruneEmptyBackupsAndDirectories;
    procedure TestMultipleGamesMixed;
    procedure TestRemovesDanglingSymlink;
    procedure TestRemovesValidAndDirectorySymlinks;
    procedure TestSymlinkDoesNotTouchTargetOrBackups;
    procedure TestDefaultBgmodConfStartsClean;
    procedure TestCleanManagedExternalConfigs;
    procedure TestUninstallRegistryCoversAllModules;
    procedure TestCollectModifiedGameTargetsAllSources;
    procedure TestConditionalBackupPreservationAndDesktopIntact;
    procedure TestClearConfigPreservesSteamShortcutAssets;
    procedure TestResolveGOverlayCleanupPathsIncludesXdgAndCache;
  end;

  TMakoLogicTests = class(TTestCase)
  published
    procedure TestMakoInstalledCheck;
    procedure TestMakoVersionParsing;
    procedure TestMakoLibraryPathDetection;
    procedure TestMakoV5LayoutAndSanitizerPreservation;
    procedure TestMakoV55DefaultsAndTomlRoundTrip;
    procedure TestMakoRemoteVersionUrlResolution;
  end;

  TLsfgVkManifestTests = class(TTestCase)
  published
    procedure TestPatchLsfgVkManifest;
    procedure TestPatchLsfgVkManifestResolvesRelativeLibraryPath;
    procedure TestGetLsfgVkInstalledVersionPassesEnableEnv;
    procedure TestLsfgVkUserMirrorInstalledAndLibraryPath;
    procedure TestGetLsfgVkInstalledVersionMirroredCliAndXdgJsonFallback;
  end;

  TBgmodSupervisorTests = class(TTestCase)
  public
    procedure EnsureBgmodBinary;
    procedure RunReShadeArchCase(const ACaseName, AExeKind, AExpectedDll, AUnexpectedDll: string);
  published
    procedure TestSupervisorExitCodeTrue;
    procedure TestSupervisorExitCodeFalse;
    procedure TestSupervisorStderrClosure;
    procedure TestBgmodLaunchSplashGameTitleAndReShade;
    procedure TestBgmodLaunchSplashFrameInterpolationLabels;
    procedure TestBgmodLaunchSplashGlobalFallbackAndPerGameOverride;
    procedure TestBgmodInjectsLaunchArguments;
    procedure TestBgmodProtonArgsInjection;
    procedure TestBgmodNativeLinuxResolution;
    procedure TestBgmodMakoV55RoundTripAndLaunchEnv;
    procedure TestBgmodMakoGlobalPreviewOnlyProfilesPreserved;
    procedure TestBgmodMakoStandaloneLayerAndSteamOverlayIsolation;
    procedure TestBgmodMakoCoexistenceWithMangoHudPreservesImplicitLayers;
    procedure TestBgmodMakoDisableSteamOverlayOptOut;
    procedure TestBgmodCentralToolLoggingSync;
    procedure TestBgmodOptiScalerCentralLogRedirect;
    procedure TestBgmodDlssNrDeployment;
    procedure TestBgmodDlssNr011NrControlProbeDeployment;
    procedure TestBgmodDlssNrResolvedArchDeployment;
    procedure TestBgmodVkNemuEnvironmentExport;
    procedure TestBgmodReShadeOnlyDoesNotDeleteVendorDlls;
    procedure TestBgmodReShadeProxyMatchesExeArchitecture;
    procedure TestDetectPEGraphicsApi;
    procedure TestDetectLegacyDirect3DApi;
    procedure TestBgmodDlssNr32BitDx8ReShadeRoute;
    procedure TestBgmodDlssNr32BitDx9ReplacesEarlierInstalls;
    procedure TestBgmodDlssNr32BitDerivedNetworks;
    procedure TestBgmodDlssNr010HotfixAndHelixSrCustomDeploy;
    procedure TestBgmodDlssNr32BitDx8FindsDxvkD3D8;
    procedure TestResolveRealGameExecutableHeuristics;
    procedure TestResolveRealGameExecutableNteAndGuards;
    procedure TestBgmodReShadeD3D9ExportsD3DCompilerOverride;
    procedure TestBgmodReShadeProxyChangeRemovesOldProxy;
    procedure TestBgmodDisabledOptiscalerWithLeftoversPreservesGenuineDlls;
    procedure TestBgmodDisabledOptiscalerWithReshadePreservesIdenticalSizeDlssAndStopsRetrigger;
    procedure TestBgmodDisabledOptiscalerDeletesOnlyManifestTrackedDlls;
    procedure TestBgmodInstallTracksNewlyAddedDllsAndPreservesPreExistingAfterReshade;
    procedure TestBgmodLauncherRuleSpacelessGameName;
    procedure TestBgmodLauncherRuleCaseInsensitive;
    procedure TestBgmodSmartLauncherResolutionAndCustomRulesMerge;
    procedure TestBgmodSensitiveArgRedaction;
    procedure TestBgmodWineDllOverridesSemicolonDelimiter;
    procedure TestBgmodDisabledOptiscalerPurgesHelixSRLeftovers;
    procedure TestBgmodFlatpakPathsAndLayerExport;
    procedure TestBgmodFlatpakLaunchSplashViaFlatpakRun;
    procedure TestBgmodDeepUnrealWebView2Launcher;
    procedure TestBgmodAndUninstallerCustomGameDirOverride;
    procedure TestBgmodManualTargetExeOverride;
    procedure TestBgmodWrappersOrderAndValidation;
    procedure TestBgmodPreAndPostLaunchHooks;
    procedure TestBgmodHookMultiLineOutput;
  end;

  TReShadeLogicTests = class(TTestCase)
  published
    procedure TestUnixPathToWinePath;
    procedure TestGetGOverlayBaseDataPath;
    procedure TestReShadeDirectoryLayout;
    procedure TestReShadeIniPathFormatting;
    procedure TestReShadeInstalledVersionFallbackAndMetadata;
    procedure TestParseReShadeMeHtml;
    procedure TestReShadeCoreHeadersCheck;
    procedure TestIsReShadeUpdateAvailable;
  end;

  TSyncGameWrapperBinariesTests = class(TTestCase)
  published
    procedure TestSyncOutdatedWrappersPreservingConfigs;
    procedure TestSyncPreservesMultipleGameDirectories;
  end;

  TTzGuardTests = class(TTestCase)
  published
    procedure TestResolveTzAbsolute;
    procedure TestResolveTzRelative;
    procedure TestResolveIgnoresNonColonTz;
    procedure TestResolveEtcTimezoneName;
    procedure TestResolveEtcTimezoneAbsolutePath;
    procedure TestResolveSkipsEtcTimezoneDirectory;
    procedure TestResolveLocaltimeSymlink;
    procedure TestValidateAcceptsValidMsk;
    procedure TestValidateAcceptsValidUtc;
    procedure TestValidateRejectsBadMagic;
    procedure TestValidateRejectsTruncated;
    procedure TestValidateRejectsIsdst2;
    procedure TestValidateRejectsIsdst200;
    procedure TestValidateRejectsDirectory;
    procedure TestFallbackPrefersValidCandidate;
    procedure TestFallbackWritesEmbeddedUtc;
    procedure TestFallbackSafeSkipWhenUnwritable;
  end;

  TBgmodSelfUpdateTests = class(TTestCase)
  published
    procedure TestFindMasterBGModDir;
    procedure TestCheckBGModNeedsUpdate;
    procedure TestPerformAtomicBinaryUpdate;
    procedure TestPerformWrapperSelfUpdate;
    procedure TestBgmodExecutableSelfUpdate;
    procedure TestBgmodExecutableSelfUpdatePreservesMultiArgs;
  end;

  TRuntimeUpdateDowngradeTests = class(TTestCase)
  published
    procedure TestExtractReleaseTagFromAtomXmlLinkHref;
    procedure TestExtractReleaseTagFromAtomXmlIdTag;
    procedure TestExtractReleaseTagFromAtomXmlEmpty;
    procedure TestSemverComparisonSemantics;
    procedure TestDowngradeSuppressionLogic;
  end;

  TShellQuoteTests = class(TTestCase)
  published
    procedure TestEmptyString;
    procedure TestPlainPath;
    procedure TestPathWithSpaces;
    procedure TestPathWithApostrophe;
    procedure TestPathWithMultipleApostrophes;
    procedure TestSpecialShellCharacters;
  end;

  TRDNAArchitectureTests = class(TTestCase)
  published
    procedure TestDetectRDNAArchitectureActiveGpu;
    procedure TestDetectRDNAArchitectureFromTextRDNA4;
    procedure TestDetectRDNAArchitectureFromTextRDNA3;
    procedure TestDetectRDNAArchitectureFromTextUnsupported;
    procedure TestRDNAArchitectureToString;
    procedure TestGetBGModDlssNrPathArch;
    procedure TestIsHandheldOrAPUFromSignals;
  end;

  TMangoHudBlacklistSyncTests = class(TTestCase)
  published
    procedure TestBlacklistSyncCreatesDefaultAndSyncs;
    procedure TestBlacklistSyncExplicitList;
    procedure TestBlacklistSyncEmptyList;
  end;

  TGoverlayLogicTests = class(TTestCase)
  published
    procedure TestModuleConfigReadWrite;
    procedure TestModuleMigrationExistingAndFresh;
    procedure TestSidebarCollapsedFirstRunDefaults;
    procedure TestSidebarCollapsedPersistedUserChoice;
    procedure TestScopedHasMissingMandatoryLibraries;
    procedure TestUninstallUserModulesAndLayers;
    procedure TestCleanProfileDefaultsUpscalerToNone;
    procedure TestFlatpakLayerAndExtensionDetection;
    procedure TestVirtualKeyToX11KeySymName;
  end;

  TOptiScalerNightlyUpdateTests = class(TTestCase)
  published
    procedure TestNormalizeOptiScalerTagPrefixes;
    procedure TestNightlyUpdateComparison;
  end;

  TNonSteamDiscoveryTests = class(TTestCase)
  published
    procedure TestSingleGameFolderAvoidsSubfolderTiles;
    procedure TestLibraryRootFiltersNonExecutableSubfoldersAndDetectsLinux;
    procedure TestHeroicJsonDiscoveryAndFiltering;
    procedure TestFaugusJsonDiscoveryAndCorruptFallback;
    procedure TestFaugusCoversAndBannersFallback;
    procedure TestSteamSearchMatchScoring;
    procedure TestCrossSourceDeduplicationPrefersLauncher;
    procedure TestFindMainLinuxExecutable;
    procedure TestNonSteamHubHeroResolution;
  end;

  TGamesIndexAndIdentityTests = class(TTestCase)
  published
    procedure TestIsGenericUmuId;
    procedure TestIdentityEnabledAndDisabledOverridesCachedGameDir;
    procedure TestWriteGamesIndexAtomicAndUpsert;
    procedure TestBuildGamesIndexEntriesMultiLauncher;
    procedure TestParseSteamShortcutsVdfAndIndex;
  end;

  TBgmodUnifiedLauncherTests = class(TTestCase)
  private
    function DataRoot: string;
    function GameConfigRoot: string;
    procedure WriteTextFile(const APath: string; const ALines: array of string);
    procedure PrepareUnifiedBgmod(const ARuntimeProfile: string; const AGlobalMangoConf: array of string);
    procedure PrepareCustomProfile(const AName, AGamePath, ACachedGameDir: string; AWithConf: Boolean);
    function CreateGameScript(const AGameDir, AOutFile: string): string;
    function RunBgmodAt(const ABgmodExe, AGameScript, AOutFile: string; const AExtraEnv: array of string): string;
  published
    procedure TestSteamAppIdMatchAndBufferedLogs;
    procedure TestHeroicAppNameOverridesGenericUmuZero;
    procedure TestValidUmuGameIdMatch;
    procedure TestGenericUmuIdsFallBackToPathWithoutCollision;
    procedure TestLongestPathAndAppImageExactMatch;
    procedure TestUnknownGameFallbackLogsToGameDirUnderGlobalConfig;
    procedure TestGlobalModeRedirectsDefaultMangoHudOutputFolderAndPreservesCustom;
    procedure TestGlobalModeCreatesIsolatedBackups;
    procedure TestRuntimeProfileZeroOptOutAndLegacyExplicitPath;
    procedure TestConfigAppliedWrappersAndArgs;
    procedure TestSteamShortcutAppIdAndExeSubdirFallback;
    procedure TestShortcutAppIdOverridesSteamAppIdEnv;
    procedure TestSystemFolderCandidatesIgnoredInPathMatch;
  end;

  TGamepadInputTests = class(TTestCase)
  published
    procedure TestNormalizeStickAxisDeadzoneAndClamp;
    procedure TestUpdateDirectionRepeatTiming;
    procedure TestApplyJsEventToState;
    procedure TestJsRestPositionAtRail;
    procedure TestEvdevLooksLikeGamepad;
    procedure TestApplyEvdevEventToState;
    procedure TestMissingSDL2GracefulFallback;
  end;

  TMangoHudNextLogicTests = class(TTestCase)
  published
    procedure TestGetMangoHudNextYamlPathRespectsXdgAndFallback;
    procedure TestGetMangoHudEngineAutoDetectAndPersistence;
    procedure TestNextConfigStateRoundTripAndYamlGeneration;
    procedure TestNextConfigPresetsAndCustomYamlPreservation;
    procedure TestNextYamlWritePreservesInode;
    procedure TestBgmodNextBackendExportsEnvAndLdPreload;
    procedure TestNextThemesDiscoveryAndOverride;
    procedure TestNextThemeHudExtractionAndComposition;
    procedure TestOrphanYamlRecoversActiveTheme;
    procedure TestNextColorThemesClassicParityAndTextColorYaml;
    procedure TestGlobalSettingsPersistenceAndTransforms;
    procedure TestDiscoverCpuHwmonSensors;
  end;

  TMangoHudNextDesignerModelTests = class(TTestCase)
  published
    procedure TestDocJsonRoundTripAndUndoRedo;
    procedure TestCatalogCoversAllCategoriesAndCompiles;
    procedure TestPresetBuildersAndYamlCompilation;
    procedure TestBundledThemesLayoutJsonAndSaveUserPreset;
    procedure TestConfigLayoutPersistenceAndLegacyMigration;
    procedure TestCanvasAnchorsResolutionAndPngExport;
    procedure TestChipAlignDefaultVsLeft;
    procedure TestCatalogGroupTaxonomy;
    procedure TestChipBorderJsonRoundTrip;
    procedure TestChipBorderYamlEmission;
    procedure TestCoreFreqYamlRef;
    procedure TestMockSampleDiscoveredUnitFallback;
    procedure TestMinimalStackNoChipBgDividers;
  end;

  TMangoHudNextDiscoveryTests = class(TTestCase)
  published
    procedure TestServerBinaryResolutionInTempDirs;
    procedure TestFingerprintStableAndSensitive;
    procedure TestPrintableTokenExtractionFixture;
    procedure TestAnchoredScanSyntheticTokens;
    procedure TestAnchoredScanRealServerBinary;
    procedure TestCategoryInferenceAndTitle;
    procedure TestScanSilentFailure;
    procedure TestDiscoveryStateRoundTrip;
    procedure TestDiscoverySeedingAndGating;
    procedure TestCatalogDiscoveredTail;
    procedure TestDowngradeReconciliation;
    procedure TestDiscoveredCategoryAssignment;
    procedure TestGetMetricsParserFixture;
    procedure TestGetMetricsParserRejectsGarbage;
    procedure TestGetMetricsRunnerStub;
    procedure TestGetMetricsDiscoveryAndFallback;
    procedure TestDiscoveredCatalogTypeUnitGraph;
    procedure TestOptionDiscoveryScanAndDenylist;
    procedure TestOptionDiscoveryStateRoundTripAndReconcile;
    procedure TestGetOptionsJsonParsing;
    procedure TestExtraOptionsYamlEmissionAndPersistence;
    procedure TestInventoryImplementedAndPending;
    procedure TestDynamicFullThemeCoverageAndAutoAppend;
  end;

  TWeightedProgressMapperTests = class(TTestCase)
  published
    procedure TestWeightedSliceBoundariesAndMultiStep;
    procedure TestSingleStepScaling;
    procedure TestStrictMonotonicityOnBackwardRawDrop;
    procedure TestClampingOutsideBoundsAndStatusFormatting;
  end;

  TDismissedUpdatesTests = class(TTestCase)
  published
    procedure TestDismissedUpdateVersionPersistence;
  end;

implementation

uses
  themeunit, configfile, configkeys, test_isolation, overlay_config, overlay_utils, configmanager, IniFiles, optiscaler_update, apputils, bgmod_resources, Process, BaseUnix, systemdetector, mangohud_ui, mangohud_next_config, mangohud_next_themes, mangohud_next_discovery, lossless_scaling_tab, Graphics, LCLType, FileUtil, constants, game_discovery, tzguard, gamepad_input, fpjson, appimage_manager, scroll_input;

function libc_setenv(AName, AValue: PChar; AOverwrite: LongInt): LongInt; cdecl; external 'c' name 'setenv';

procedure TDriverPreferenceTests.TestRoundTrip;
begin
  SaveOptiScalerDriverPreference('mesa');
  AssertEquals('mesa round-trip', 'mesa', LoadOptiScalerDriverPreference);
  SaveOptiScalerDriverPreference('nvidia');
  AssertEquals('nvidia round-trip', 'nvidia', LoadOptiScalerDriverPreference);
end;

procedure TDriverPreferenceTests.TestLowercasesValue;
begin
  SaveOptiScalerDriverPreference('MESA');
  AssertEquals('stored value is lowercased', 'mesa', LoadOptiScalerDriverPreference);
end;

procedure TScrollInputTests.TestNormalizePixelAndAngleDeltas;
begin
  AssertEquals('pixel delta wins over angle delta', -12,
    NormalizeWheelDelta(120, -12));
  AssertEquals('pixel delta only', 7, NormalizeWheelDelta(0, 7));
  AssertEquals('angle notch maps to 48 px', 48, NormalizeWheelDelta(120, 0));
  AssertEquals('negative angle notch maps to -48 px', -48,
    NormalizeWheelDelta(-120, 0));
  AssertEquals('no delta produces zero', 0, NormalizeWheelDelta(0, 0));
end;

procedure TScrollInputTests.TestAccumulatorFractionsAndSignChange;
var
  Acc: TWheelDeltaAccumulator;
begin
  Acc.Reset;
  AssertEquals('angle fraction 1/3 px yields 0', 0, Acc.Feed(1, 0));
  AssertEquals('angle fraction 2/3 px yields 0', 0, Acc.Feed(1, 0));
  AssertEquals('angle fraction reaches 1 px', 1, Acc.Feed(1, 0));
  AssertEquals('fraction 0.2 px remains', 0, Acc.Feed(0, 0));
  AssertEquals('sign change discards positive residue', 0, Acc.Feed(-1, 0));
  AssertEquals('negative accumulation continues', -1, Acc.Feed(-2, 0));
  AssertEquals('one-pixel pixelDelta yields immediate movement', 1,
    Acc.Feed(0, 1));
  AssertEquals('negative pixelDelta yields immediate movement', -1,
    Acc.Feed(0, -1));
end;

procedure TScrollInputTests.TestWheelDeltaPixelConversion;
begin
  AssertEquals('120 delta -> 48 px', 48, WheelDeltaToPixels(120));
  AssertEquals('-120 delta -> -48 px', -48, WheelDeltaToPixels(-120));
  AssertEquals('tiny positive delta keeps minimum step', 1,
    WheelDeltaToPixels(1));
  AssertEquals('tiny negative delta keeps minimum step', -1,
    WheelDeltaToPixels(-1));
  AssertEquals('zero stays zero', 0, WheelDeltaToPixels(0));
  AssertEquals('48 px -> 120 delta', 120, WheelPixelsToDelta(48));
  AssertTrue('tiny pixels keep positive delta', WheelPixelsToDelta(1) > 0);
  AssertTrue('negative tiny pixels keep sign', WheelPixelsToDelta(-1) < 0);
end;

procedure TScrollInputTests.TestScrollPositionClamping;
begin
  AssertEquals('negative pixel delta scrolls down', 48,
    ScrollPositionAfterWheel(0, -48, 100));
  AssertEquals('positive pixel delta scrolls up', 0,
    ScrollPositionAfterWheel(0, 48, 100));
  AssertEquals('upper bound clamped', 100,
    ScrollPositionAfterWheel(90, -48, 100));
  AssertEquals('negative max treated as zero', 0,
    ScrollPositionAfterWheel(10, -5, -1));
end;

procedure TOptiScalerIniTests.TestIniRoundTrip;
var
  IniPath: string;
  Cfg: TConfigFile;
  F: TextFile;
begin
  // Seed an OptiScaler.ini-style file inside the isolated HOME
  IniPath := IsolatedHome + '/OptiScaler.ini';
  AssignFile(F, IniPath);
  Rewrite(F);
  WriteLn(F, '[Upscale]');
  WriteLn(F, 'ForceReflex=false');
  WriteLn(F, 'SpoofDLSS=false');
  CloseFile(F);

  Cfg := TConfigFile.Create;
  try
    AssertTrue('ini loads', Cfg.Load(IniPath));
    AssertFalse('ForceReflex reads false', Cfg.GetBool('ForceReflex=', True));

    // TConfigFile contract (see configkeys.pas): key prefixes include '=',
    // section names include brackets.
    Cfg.SetBool('ForceReflex=', True, '[Upscale]');
    AssertTrue('ini saves', Cfg.Save);
  finally
    Cfg.Free;
  end;

  // Reload from disk and assert persistence
  Cfg := TConfigFile.Create;
  try
    AssertTrue('ini reloads', Cfg.Load(IniPath));
    AssertTrue('ForceReflex persisted true', Cfg.GetBool('ForceReflex=', False));
    AssertFalse('SpoofDLSS untouched', Cfg.GetBool('SpoofDLSS=', True));
  finally
    Cfg.Free;
  end;
end;

procedure TOptiScalerIniTests.TestSectionBracketFlexibility;
var
  IniPath, TextContent: string;
  Cfg: TConfigFile;
  F: TextFile;
begin
  IniPath := IsolatedHome + '/OptiScaler_SectionTest.ini';
  AssignFile(F, IniPath);
  Rewrite(F);
  WriteLn(F, '[FrameGen]');
  WriteLn(F, 'Enabled=auto');
  CloseFile(F);

  Cfg := TConfigFile.Create;
  try
    AssertTrue('ini loads', Cfg.Load(IniPath));
    // Test section matching without brackets
    Cfg.SetValue('FGInput=', 'fsrfg', 'FrameGen');
    // Test section matching with brackets
    Cfg.SetValue('FGOutput=', 'xefg', '[FrameGen]');
    // Test creating missing section without brackets
    Cfg.SetValue('NewKey=', 'val', 'NewSec');
    AssertTrue('ini saves', Cfg.Save);
  finally
    Cfg.Free;
  end;

  // Verify file content structure
  AssignFile(F, IniPath);
  Reset(F);
  TextContent := '';
  while not EOF(F) do
  begin
    ReadLn(F, IniPath); // reuse string var for line reading
    TextContent := TextContent + IniPath + #10;
  end;
  CloseFile(F);

  AssertTrue('FGInput in FrameGen', Pos('FGInput=fsrfg', TextContent) > 0);
  AssertTrue('FGOutput in FrameGen', Pos('FGOutput=xefg', TextContent) > 0);
  AssertTrue('NewSec section created with brackets', Pos('[newsec]', TextContent) > 0);
  AssertFalse('Unbracketed FrameGen section not created', Pos(#10'FrameGen'#10, TextContent) > 0);
end;

procedure TOptiScalerIniTests.TestDlssNrConfigRoundTrip;
var
  Settings, LoadedSettings: TOptiScalerSettings;
  ErrMsg, LaunchCommand: string;
begin
  Settings.ActiveGameName := 'TestDlssNrGame';
  Settings.Version := '1.0';
  Settings.Channel := 'stable';
  Settings.UpscalerTypeItemIndex := 4; // DLSS-NR
  Settings.DlssNrArchIndex := 2; // RDNA3
  Settings.DlssNrRouteIndex := 1; // ReShade Feeder
  Settings.DlssNrModelIndex := 1; // Old model
  Settings.DlssNrScaleIndex := 2; // 50%
  Settings.DlssNrInt4Checked := True;
  Settings.DlssNrRenoDxChecked := True;
  Settings.DlssNrPreprocessChecked := True;
  Settings.DlssNrPassesIndex := 1; // 2 passes
  Settings.DlssNrRunBeforeSrChecked := True;
  Settings.DlssNrFinishedPictureChecked := True;
  Settings.DlssNrSkinProtectionChecked := True;
  Settings.DlssNrModelDllPath := '/tmp/nvngx_dlssnr.dll';

  AssertTrue('SaveOptiScalerConfig succeeds',
    SaveOptiScalerConfigCore(Settings, '', '', False, False, False, ErrMsg, LaunchCommand));

  AssertTrue('LoadOptiScalerConfig succeeds', LoadOptiScalerConfig('TestDlssNrGame', LoadedSettings));
  AssertEquals('UpscalerTypeItemIndex = 4', 4, LoadedSettings.UpscalerTypeItemIndex);
  AssertEquals('DlssNrArchIndex = 2', 2, LoadedSettings.DlssNrArchIndex);
  AssertEquals('DlssNrResolvedArch = 2', 2, LoadedSettings.DlssNrResolvedArch);
  AssertEquals('DlssNrRouteIndex = 1', 1, LoadedSettings.DlssNrRouteIndex);
  AssertEquals('DlssNrModelIndex = 1', 1, LoadedSettings.DlssNrModelIndex);
  AssertEquals('DlssNrScaleIndex = 2', 2, LoadedSettings.DlssNrScaleIndex);
  AssertTrue('DlssNrInt4Checked is true', LoadedSettings.DlssNrInt4Checked);
  AssertTrue('DlssNrRenoDxChecked is true', LoadedSettings.DlssNrRenoDxChecked);
  AssertTrue('DlssNrPreprocessChecked is true', LoadedSettings.DlssNrPreprocessChecked);
  AssertEquals('DlssNrPassesIndex = 1', 1, LoadedSettings.DlssNrPassesIndex);
  AssertTrue('DlssNrRunBeforeSrChecked is true', LoadedSettings.DlssNrRunBeforeSrChecked);
  AssertTrue('DlssNrFinishedPictureChecked is true', LoadedSettings.DlssNrFinishedPictureChecked);
  AssertTrue('DlssNrSkinProtectionChecked is true', LoadedSettings.DlssNrSkinProtectionChecked);
  AssertEquals('DlssNrModelDllPath matches', '/tmp/nvngx_dlssnr.dll', LoadedSettings.DlssNrModelDllPath);
end;

procedure TOptiScalerIniTests.TestDlssNrResolvedArchPersistence;
var
  Settings, LoadedSettings: TOptiScalerSettings;
  ErrMsg, LaunchCommand, ConfPath: string;
  Ini: TIniFile;
  ResolvedArch: Integer;
begin
  Settings := Default(TOptiScalerSettings);
  Settings.ActiveGameName := 'TestDlssNrResolvedArch';
  Settings.Version := '1.0';
  Settings.Channel := 'stable';
  Settings.UpscalerTypeItemIndex := 4;
  ConfPath := GetGameConfigDir(Settings.ActiveGameName) + 'bgmod.conf';

  Settings.DlssNrArchIndex := 1;
  AssertTrue('Save RDNA4 override succeeds',
    SaveOptiScalerConfigCore(Settings, '', '', False, False, False, ErrMsg, LaunchCommand));
  AssertEquals('Resolved field is RDNA4', 1, Settings.DlssNrResolvedArch);
  Ini := TIniFile.Create(ConfPath);
  try
    AssertEquals('DLSSNR_RESOLVED_ARCH written as 1', 1,
      Ini.ReadInteger('Config', DLSSNR_KEY_RESOLVED_ARCH, 0));
  finally
    Ini.Free;
  end;
  AssertTrue('Load RDNA4 override succeeds', LoadOptiScalerConfig(Settings.ActiveGameName, LoadedSettings));
  AssertEquals('DLSSNR_RESOLVED_ARCH loaded as 1', 1, LoadedSettings.DlssNrResolvedArch);

  Settings.DlssNrArchIndex := 2;
  AssertTrue('Save RDNA3 override succeeds',
    SaveOptiScalerConfigCore(Settings, '', '', False, False, False, ErrMsg, LaunchCommand));
  AssertEquals('Resolved field is RDNA3', 2, Settings.DlssNrResolvedArch);
  Ini := TIniFile.Create(ConfPath);
  try
    AssertEquals('DLSSNR_RESOLVED_ARCH written as 2', 2,
      Ini.ReadInteger('Config', DLSSNR_KEY_RESOLVED_ARCH, 0));
  finally
    Ini.Free;
  end;
  AssertTrue('Load RDNA3 override succeeds', LoadOptiScalerConfig(Settings.ActiveGameName, LoadedSettings));
  AssertEquals('DLSSNR_RESOLVED_ARCH loaded as 2', 2, LoadedSettings.DlssNrResolvedArch);

  Settings.DlssNrArchIndex := 0;
  AssertTrue('Save auto detection succeeds',
    SaveOptiScalerConfigCore(Settings, '', '', False, False, False, ErrMsg, LaunchCommand));
  Ini := TIniFile.Create(ConfPath);
  try
    ResolvedArch := Ini.ReadInteger('Config', DLSSNR_KEY_RESOLVED_ARCH, 0);
  finally
    Ini.Free;
  end;
  AssertTrue('Auto detection writes a concrete architecture', (ResolvedArch = 1) or (ResolvedArch = 2));
  AssertEquals('Resolved field matches written auto value', ResolvedArch, Settings.DlssNrResolvedArch);
  AssertTrue('Load auto detection succeeds', LoadOptiScalerConfig(Settings.ActiveGameName, LoadedSettings));
  AssertEquals('DLSSNR_RESOLVED_ARCH loaded auto value', ResolvedArch, LoadedSettings.DlssNrResolvedArch);
end;

procedure TOptiScalerIniTests.TestDlssNrIniGeneration;
var
  Settings: TOptiScalerSettings;
  ErrMsg, IniPath, LaunchCommand: string;
  Lines: TStringList;
begin
  Settings.ActiveGameName := 'TestDlssNrIni';
  Settings.Version := '1.0';
  Settings.Channel := 'stable';
  Settings.UpscalerTypeItemIndex := 4; // DLSS-NR
  Settings.DlssNrArchIndex := 1; // RDNA4
  Settings.DlssNrRouteIndex := 0; // OptiScaler
  Settings.DlssNrModelIndex := 0; // New model
  Settings.DlssNrScaleIndex := 0; // 100%
  Settings.DlssNrInt4Checked := False;
  Settings.DlssNrRenoDxChecked := False;
  Settings.DlssNrPreprocessChecked := True;
  Settings.DlssNrPassesIndex := 2; // 3 passes
  Settings.DlssNrPassesModeIndex := 1; // fast (Interleaved)
  Settings.DlssNrOptimizedLayersIndex := 2; // Performance
  Settings.DlssNrRunBeforeSrChecked := True;
  Settings.DlssNrFinishedPictureChecked := False;
  Settings.DlssNrSkinProtectionChecked := True;
  Settings.DlssNrFrameReuseChecked := True;

  AssertTrue('SaveOptiScalerConfig succeeds',
    SaveOptiScalerConfigCore(Settings, '', '', False, False, False, ErrMsg, LaunchCommand));

  IniPath := GetGameConfigDir('TestDlssNrIni') + 'dlssnr-amd.ini';
  AssertTrue('dlssnr-amd.ini was generated', FileExists(IniPath));

  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(IniPath);
    AssertTrue('Model = CC_SMALL_FP8 present', Pos('Model = CC_SMALL_FP8', Lines.Text) > 0);
    AssertTrue('NRFrameReuse = 1 present', Pos('NRFrameReuse = 1', Lines.Text) > 0);
    AssertTrue('FrameReuse = 1 present', Pos('FrameReuse = 1', Lines.Text) > 0);
    AssertTrue('OptimizedLayers = 2 present', Pos('OptimizedLayers = 2', Lines.Text) > 0);
    AssertTrue('NRResolutionScale = 1.00 present', Pos('NRResolutionScale = 1.00', Lines.Text) > 0);
    AssertTrue('Preprocess Enabled = 1 present', Pos('Enabled = 1', Lines.Text) > 0);
    AssertTrue('NRPasses = 3 present', Pos('NRPasses = 3', Lines.Text) > 0);
    AssertTrue('NRPassesMode = fast present', Pos('NRPassesMode = fast', Lines.Text) > 0);
    AssertTrue('NRHookPoint = 1 present', Pos('NRHookPoint = 1', Lines.Text) > 0);
    AssertTrue('NRAutoMask = 1 present', Pos('NRAutoMask = 1', Lines.Text) > 0);
    AssertTrue('RunBeforeSR = true present', Pos('RunBeforeSR = true', Lines.Text) > 0);
    AssertTrue('SkinProtection = true present', Pos('SkinProtection = true', Lines.Text) > 0);
  finally
    Lines.Free;
  end;
end;

procedure TOptiScalerIniTests.TestSaveOptiScalerConfigRespectsToolEnabled;
var
  Settings: TOptiScalerSettings;
  ErrMsg, LaunchCommand, ConfPath: string;
  Ini: TIniFile;
begin
  Settings := Default(TOptiScalerSettings);
  Settings.ActiveGameName := 'TestOptiToolToggle';
  Settings.Version := '1.0';
  Settings.Channel := 'stable';
  Settings.UpscalerTypeItemIndex := 0; // OptiScaler (not None)
  ConfPath := GetGameConfigDir(Settings.ActiveGameName) + 'bgmod.conf';

  AssertTrue('Save with AToolEnabled=False succeeds',
    SaveOptiScalerConfigCore(Settings, '', '', False, False, False, ErrMsg, LaunchCommand, False, False));
  Ini := TIniFile.Create(ConfPath);
  try
    AssertEquals('GOVERLAY_OPTISCALER stays 0 when tool is disabled', '0',
      Ini.ReadString('Config', 'GOVERLAY_OPTISCALER', '1'));
    AssertEquals('UPSCALER_TYPE is still persisted', 0,
      Ini.ReadInteger('Config', 'UPSCALER_TYPE', -1));
  finally
    Ini.Free;
  end;

  AssertTrue('Save with AToolEnabled=True succeeds',
    SaveOptiScalerConfigCore(Settings, '', '', False, False, False, ErrMsg, LaunchCommand, False, True));
  Ini := TIniFile.Create(ConfPath);
  try
    AssertEquals('GOVERLAY_OPTISCALER is 1 when tool is enabled', '1',
      Ini.ReadString('Config', 'GOVERLAY_OPTISCALER', '0'));
  finally
    Ini.Free;
  end;
end;

procedure TOptiScalerIniTests.TestFsr4UpdatePolicyAndLoadConsistency;
var
  GameName, CfgDir, FsrBase, IniPath, ErrMsg, LaunchCommand, IniText: string;
  Settings, Loaded: TOptiScalerSettings;
  F: TextFile;

  procedure SeedMinimalIni(const APath: string);
  var
    TF: TextFile;
  begin
    ForceDirectories(ExtractFileDir(APath));
    AssignFile(TF, APath);
    Rewrite(TF);
    WriteLn(TF, '[FSR]');
    WriteLn(TF, 'Fsr4Update=auto');
    WriteLn(TF, 'FsrAgilitySDKUpgrade=auto');
    WriteLn(TF, '[Menu]');
    WriteLn(TF, 'ShortcutKey=auto');
    WriteLn(TF, 'Scale=auto');
    WriteLn(TF, '[Log]');
    WriteLn(TF, 'LogLevel=2');
    CloseFile(TF);
  end;

  procedure WriteDummyFile(const APath, ABody: string);
  var
    TF: TextFile;
  begin
    ForceDirectories(ExtractFileDir(APath));
    AssignFile(TF, APath);
    Rewrite(TF);
    WriteLn(TF, ABody);
    CloseFile(TF);
  end;

begin
  GameName := 'TestFsr4UpdatePolicy';
  CfgDir := IncludeTrailingPathDelimiter(GetGameConfigDir(GameName));
  FsrBase := IncludeTrailingPathDelimiter(GetFSR4BasePath);
  IniPath := CfgDir + 'OptiScaler.ini';

  WriteDummyFile(FsrBase + 'Latest' + PathDelim + 'amd_fidelityfx_upscaler_dx12.dll', 'latest');
  WriteDummyFile(FsrBase + '4.0.2c' + PathDelim + 'amd_fidelityfx_upscaler_dx12.dll', '4.0.2c');
  WriteDummyFile(FsrBase + '4.1.1b' + PathDelim + 'amd_fidelityfx_upscaler_dx12.dll', '4.1.1b');
  WriteDummyFile(FsrBase + '4.1.2-drv' + PathDelim + 'amdxcffx64.dll', 'drv-xc');
  WriteDummyFile(FsrBase + '4.1.2-drv' + PathDelim + 'amdvkffx64.dll', 'drv-vk');

  // 1. Pinned SDK build 4.0.2c -> Fsr4Update=false
  SeedMinimalIni(IniPath);
  Settings := Default(TOptiScalerSettings);
  Settings.ActiveGameName := GameName;
  Settings.UpscalerTypeItemIndex := 0;
  Settings.FsrVersionName := '4.0.2c';
  Settings.FsrversionItemIndex := 2;
  AssertTrue('Save 4.0.2c succeeds',
    SaveOptiScalerConfigCore(Settings, '', '', False, False, False, ErrMsg, LaunchCommand));
  IniText := '';
  AssignFile(F, IniPath);
  Reset(F);
  try
    while not EOF(F) do
    begin
      ReadLn(F, ErrMsg);
      IniText := IniText + ErrMsg + LineEnding;
    end;
  finally
    CloseFile(F);
  end;
  AssertTrue('4.0.2c sets Fsr4Update=false', Pos('Fsr4Update=false', IniText) > 0);
  AssertTrue('Load 4.0.2c succeeds', LoadOptiScalerConfig(GameName, Loaded));
  AssertEquals('Loaded FsrVersionName is 4.0.2c', '4.0.2c', Loaded.FsrVersionName);
  AssertEquals('Loaded FsrversionItemIndex is 2', 2, Loaded.FsrversionItemIndex);

  // 2. Pinned SDK build 4.1.1b -> Fsr4Update=false
  SeedMinimalIni(IniPath);
  Settings.FsrVersionName := '4.1.1b';
  Settings.FsrversionItemIndex := 1;
  AssertTrue('Save 4.1.1b succeeds',
    SaveOptiScalerConfigCore(Settings, '', '', False, False, False, ErrMsg, LaunchCommand));
  IniText := '';
  AssignFile(F, IniPath);
  Reset(F);
  try
    while not EOF(F) do
    begin
      ReadLn(F, ErrMsg);
      IniText := IniText + ErrMsg + LineEnding;
    end;
  finally
    CloseFile(F);
  end;
  AssertTrue('4.1.1b sets Fsr4Update=false', Pos('Fsr4Update=false', IniText) > 0);

  // 3. Driver-DLL build 4.1.2-drv -> Fsr4Update=auto and reloads cleanly
  SeedMinimalIni(IniPath);
  Settings.FsrVersionName := '4.1.2-drv';
  Settings.FsrversionItemIndex := 3;
  AssertTrue('Save 4.1.2-drv succeeds',
    SaveOptiScalerConfigCore(Settings, '', '', False, False, False, ErrMsg, LaunchCommand));
  IniText := '';
  AssignFile(F, IniPath);
  Reset(F);
  try
    while not EOF(F) do
    begin
      ReadLn(F, ErrMsg);
      IniText := IniText + ErrMsg + LineEnding;
    end;
  finally
    CloseFile(F);
  end;
  AssertTrue('4.1.2-drv keeps Fsr4Update=auto', Pos('Fsr4Update=auto', IniText) > 0);
  AssertTrue('Load 4.1.2-drv succeeds', LoadOptiScalerConfig(GameName, Loaded));
  AssertEquals('Loaded FsrVersionName is 4.1.2-drv', '4.1.2-drv', Loaded.FsrVersionName);

  // 4. Latest -> Fsr4Update=auto
  SeedMinimalIni(IniPath);
  Settings.FsrVersionName := 'Latest';
  Settings.FsrversionItemIndex := 0;
  AssertTrue('Save Latest succeeds',
    SaveOptiScalerConfigCore(Settings, '', '', False, False, False, ErrMsg, LaunchCommand));
  IniText := '';
  AssignFile(F, IniPath);
  Reset(F);
  try
    while not EOF(F) do
    begin
      ReadLn(F, ErrMsg);
      IniText := IniText + ErrMsg + LineEnding;
    end;
  finally
    CloseFile(F);
  end;
  AssertTrue('Latest keeps Fsr4Update=auto', Pos('Fsr4Update=auto', IniText) > 0);
end;

procedure TOptiScalerIniTests.TestBgmodFsr4MultiDllAndEnvIsolation;
var
  BgmodBin, TmpRoot, DataDir, StableDir, ProfileDir, GameDir, EnvOut, FakeExe, Content: string;
  Proc: TProcess;

  procedure WriteFileText(const APath, ABody: string);
  var
    TF: TextFile;
  begin
    ForceDirectories(ExtractFileDir(APath));
    AssignFile(TF, APath);
    Rewrite(TF);
    Write(TF, ABody);
    CloseFile(TF);
  end;

  function ReadFileTextLocal(const APath: string): string;
  var
    SL: TStringList;
  begin
    Result := '';
    if not FileExists(APath) then Exit;
    SL := TStringList.Create;
    try
      SL.LoadFromFile(APath);
      Result := SL.Text;
    finally
      SL.Free;
    end;
  end;

  procedure RunBgmod(const AExtraOverrides: string);
  var
    Buf: array[0..4095] of Byte;
    N: LongInt;
  begin
    if FileExists(EnvOut) then DeleteFile(EnvOut);
    Proc := TProcess.Create(nil);
    try
      Proc.Executable := ProfileDir + '/bgmod';
      Proc.Parameters.Add(FakeExe);
      Proc.Parameters.Add(GameDir + '/game.exe');
      Proc.Parameters.Add(EnvOut);
      Proc.Options := [poUsePipes, poStderrToOutPut];
      Proc.Environment.Add('HOME=' + TmpRoot);
      Proc.Environment.Add('XDG_DATA_HOME=' + TmpRoot + '/.local/share');
      Proc.Environment.Add('XDG_CONFIG_HOME=' + TmpRoot + '/.config');
      Proc.Environment.Add('XDG_CACHE_HOME=' + TmpRoot + '/.cache');
      Proc.Environment.Add('PROTON_FSR4_UPGRADE=1');
      Proc.Environment.Add('PROTON_FSR4_RDNA3_UPGRADE=1');
      if AExtraOverrides <> '' then
        Proc.Environment.Add('WINEDLLOVERRIDES=' + AExtraOverrides);
      Proc.Environment.Add('PATH=' + GetEnvironmentVariable('PATH'));
      Proc.Execute;
      while Proc.Running do
      begin
        if Proc.Output.NumBytesAvailable > 0 then
        begin
          N := Proc.Output.Read(Buf[0], SizeOf(Buf));
          if N <= 0 then Break;
        end
        else
          Sleep(10);
      end;
      Proc.WaitOnExit;
    finally
      Proc.Free;
    end;
  end;

begin
  BgmodBin := '';
  if FileExists('./bgmod') then
    BgmodBin := ExpandFileName('./bgmod')
  else if FileExists('../../bgmod') then
    BgmodBin := ExpandFileName('../../bgmod')
  else if FileExists('data/bgmod/bgmod') then
    BgmodBin := ExpandFileName('data/bgmod/bgmod')
  else if FileExists('../../data/bgmod/bgmod') then
    BgmodBin := ExpandFileName('../../data/bgmod/bgmod');
  AssertTrue('bgmod binary available', (BgmodBin <> '') and FileExists(BgmodBin));

  TmpRoot := GetTempDir(False) + 'goverlay_bgmod_fsr4_' + IntToStr(GetTickCount64);
  DataDir := TmpRoot + '/.local/share/goverlay';
  StableDir := DataDir + '/optiscaler-stable';
  ProfileDir := DataDir + '/gameconfig/Fsr4TestGame';
  GameDir := TmpRoot + '/game';
  EnvOut := TmpRoot + '/env_out.txt';
  FakeExe := TmpRoot + '/run_game.sh';

  try
    ForceDirectories(StableDir);
    ForceDirectories(ProfileDir);
    ForceDirectories(GameDir);
    WriteFileText(GameDir + '/game.exe', 'MZ' + StringOfChar(#0, 64));

    // Seed fake launcher script that dumps env vars
    WriteFileText(FakeExe,
      '#!/bin/sh' + LineEnding +
      'env > "$2"' + LineEnding);
    fpChmod(PChar(FakeExe), &755);

    // Copy bgmod into ProfileDir so it resolves the isolated data dir and profile
    CopyFile(BgmodBin, ProfileDir + '/bgmod');
    fpChmod(PChar(ProfileDir + '/bgmod'), &755);

    // Seed source OptiScaler cache (Latest)
    WriteFileText(StableDir + '/OptiScaler.dll', 'opti');
    WriteFileText(StableDir + '/OptiScaler.ini', '[FSR]' + LineEnding + 'Fsr4Update=auto' + LineEnding);
    WriteFileText(StableDir + '/amd_fidelityfx_upscaler_dx12.dll', 'LATEST_DLL');
    WriteFileText(StableDir + '/goverlay.vars',
      'OptiScalerVersion=stable-0.9.5' + LineEnding +
      'fsrversion=Latest' + LineEnding);

    // Seed profile config: pinned SDK 4.0.2c
    WriteFileText(ProfileDir + '/bgmod.conf',
      '[Config]' + LineEnding +
      'GOVERLAY_OPTISCALER=1' + LineEnding +
      'OPT_CHANNEL=0' + LineEnding +
      'OPT_PRESERVE_INI=0' + LineEnding +
      'OPT_UNMANAGED_INI=0' + LineEnding);
    WriteFileText(ProfileDir + '/OptiScaler.ini', '[FSR]' + LineEnding + 'Fsr4Update=false' + LineEnding);
    WriteFileText(ProfileDir + '/amd_fidelityfx_upscaler_dx12.dll', 'SDK_402C');
    WriteFileText(ProfileDir + '/goverlay.vars',
      'OptiScalerVersion=stable-0.9.5' + LineEnding +
      'fsrversion=4.0.2c' + LineEnding +
      'proxydll=dxgi.dll' + LineEnding);

    // Pre-populate stale driver DLLs in GameDir to verify orphan purge
    WriteFileText(GameDir + '/amdxcffx64.dll', 'STALE_XC');
    WriteFileText(GameDir + '/amdvkffx64.dll', 'STALE_VK');

    // Scenario 1: Pinned SDK 4.0.2c -> copies SDK DLL, purges driver DLLs, strips PROTON_FSR4_*, adds amdxcffx64=
    RunBgmod('');
    AssertTrue('GameDir got 4.0.2c SDK DLL', FileExists(GameDir + '/amd_fidelityfx_upscaler_dx12.dll'));
    AssertEquals('GameDir SDK DLL matches 4.0.2c', 'SDK_402C', Trim(ReadFileTextLocal(GameDir + '/amd_fidelityfx_upscaler_dx12.dll')));
    AssertFalse('Stale amdxcffx64.dll purged from GameDir', FileExists(GameDir + '/amdxcffx64.dll'));
    AssertFalse('Stale amdvkffx64.dll purged from GameDir', FileExists(GameDir + '/amdvkffx64.dll'));

    Content := ReadFileTextLocal(EnvOut);
    AssertEquals('PROTON_FSR4_UPGRADE removed for pinned SDK', 0, Pos('PROTON_FSR4_UPGRADE=', Content));
    AssertEquals('PROTON_FSR4_RDNA3_UPGRADE removed for pinned SDK', 0, Pos('PROTON_FSR4_RDNA3_UPGRADE=', Content));
    AssertTrue('amdxcffx64= added to WINEDLLOVERRIDES for pinned SDK', Pos('amdxcffx64=', Content) > 0);

    // Scenario 2: Pinned SDK with explicit user amdxcffx64=n,b -> preserves explicit override without duplicate
    RunBgmod('amdxcffx64=n,b');
    Content := ReadFileTextLocal(EnvOut);
    AssertTrue('Explicit amdxcffx64=n,b preserved', Pos('amdxcffx64=n,b', Content) > 0);
    AssertEquals('No duplicate amdxcffx64= appended', 0, Pos(';amdxcffx64=;', Content + ';'));

    // Scenario 3: Switch to driver-DLL build -> copies amdxcffx64.dll + amdvkffx64.dll, removes SDK DLL, preserves env
    DeleteFile(ProfileDir + '/amd_fidelityfx_upscaler_dx12.dll');
    WriteFileText(ProfileDir + '/amdxcffx64.dll', 'DRV_XC');
    WriteFileText(ProfileDir + '/amdvkffx64.dll', 'DRV_VK');
    WriteFileText(ProfileDir + '/goverlay.vars',
      'OptiScalerVersion=stable-0.9.5' + LineEnding +
      'fsrversion=4.1.2-drv' + LineEnding +
      'proxydll=dxgi.dll' + LineEnding);
    RunBgmod('');
    AssertFalse('Old SDK DLL purged on switch to driver build', FileExists(GameDir + '/amd_fidelityfx_upscaler_dx12.dll'));
    AssertTrue('amdxcffx64.dll deployed to GameDir', FileExists(GameDir + '/amdxcffx64.dll'));
    AssertTrue('amdvkffx64.dll deployed to GameDir', FileExists(GameDir + '/amdvkffx64.dll'));
    Content := ReadFileTextLocal(EnvOut);
    AssertTrue('PROTON_FSR4_UPGRADE preserved for driver build', Pos('PROTON_FSR4_UPGRADE=1', Content) > 0);
    AssertEquals('amdxcffx64= not added for driver build', 0, Pos('amdxcffx64=', Content));

    // Scenario 4: NeedsLocalUpdate sync must preserve fsrversion=4.0.2c instead of
    // letting SourceDir/goverlay.vars (fsrversion=4.1.1) clobber it.
    WriteFileText(DataDir + '/FSR4/4.0.2c/amd_fidelityfx_upscaler_dx12.dll', 'SDK_402C');
    WriteFileText(DataDir + '/FSR4/Latest/amd_fidelityfx_upscaler_dx12.dll', 'LATEST_DLL');
    WriteFileText(StableDir + '/goverlay.vars',
      'OptiScalerVersion=stable-0.9.6' + LineEnding +
      'fsrversion=4.1.1' + LineEnding);
    DeleteFile(ProfileDir + '/amdxcffx64.dll');
    DeleteFile(ProfileDir + '/amdvkffx64.dll');
    WriteFileText(ProfileDir + '/amd_fidelityfx_upscaler_dx12.dll', 'SDK_402C');
    WriteFileText(ProfileDir + '/goverlay.vars',
      'OptiScalerVersion=stable-0.9.5' + LineEnding +
      'fsrversion=4.0.2c' + LineEnding +
      'proxydll=dxgi.dll' + LineEnding);
    RunBgmod('');
    AssertTrue('ProfileDir goverlay.vars preserved fsrversion=4.0.2c after sync',
      Pos('fsrversion=4.0.2c', ReadFileTextLocal(ProfileDir + '/goverlay.vars')) > 0);
    AssertEquals('GameDir got 4.0.2c SDK DLL after sync (not Latest)',
      'SDK_402C', Trim(ReadFileTextLocal(GameDir + '/amd_fidelityfx_upscaler_dx12.dll')));
  finally
    if DirectoryExists(TmpRoot) then
      ExecuteShellCommand('rm -rf ' + QuotedStr(TmpRoot));
  end;
end;

procedure TOptiScalerIniTests.TestDlssNrDirectFileDeploymentAndManifestCleanup;
var
  GameDir, ManifestPath, FName: string;
  Manifest, DummyContent: TStringList;
  i: Integer;
begin
  GameDir := IncludeTrailingPathDelimiter(IsolatedHome) + 'mock_dlssnr_game' + PathDelim;
  ForceDirectories(GameDir);

  DummyContent := TStringList.Create;
  try
    DummyContent.Text := 'dummy binary payload';
    DummyContent.SaveToFile(GameDir + 'game.exe');
    DummyContent.SaveToFile(GameDir + 'dxgi.dll');
    DummyContent.SaveToFile(GameDir + 'dlssnr_amd.dll');
    DummyContent.SaveToFile(GameDir + 'dlssnr-small.bin');
    DummyContent.SaveToFile(GameDir + 'dlssnr-amd.ini');
  finally
    DummyContent.Free;
  end;

  Manifest := TStringList.Create;
  try
    Manifest.Add('dxgi.dll');
    Manifest.Add('dlssnr_amd.dll');
    Manifest.Add('dlssnr-small.bin');
    Manifest.Add('dlssnr-amd.ini');
    ManifestPath := GameDir + 'dlssnr-amd-install.txt';
    Manifest.SaveToFile(ManifestPath);
  finally
    Manifest.Free;
  end;

  AssertTrue('Game exe exists', FileExists(GameDir + 'game.exe'));
  AssertTrue('Proxy dll exists', FileExists(GameDir + 'dxgi.dll'));
  AssertTrue('DLSS-NR backend dll exists', FileExists(GameDir + 'dlssnr_amd.dll'));
  AssertTrue('DLSS-NR model exists', FileExists(GameDir + 'dlssnr-small.bin'));
  AssertTrue('DLSS-NR ini exists', FileExists(GameDir + 'dlssnr-amd.ini'));
  AssertTrue('Manifest exists', FileExists(ManifestPath));

  // Perform uninstallation cleanup reading manifest
  Manifest := TStringList.Create;
  try
    Manifest.LoadFromFile(ManifestPath);
    for i := 0 to Manifest.Count - 1 do
    begin
      FName := Trim(Manifest[i]);
      if (FName <> '') and FileExists(GameDir + FName) then
        DeleteFile(GameDir + FName);
    end;
    DeleteFile(ManifestPath);
  finally
    Manifest.Free;
  end;

  // Verify tracked files and manifest are removed
  AssertFalse('Proxy dll removed', FileExists(GameDir + 'dxgi.dll'));
  AssertFalse('DLSS-NR backend dll removed', FileExists(GameDir + 'dlssnr_amd.dll'));
  AssertFalse('DLSS-NR model removed', FileExists(GameDir + 'dlssnr-small.bin'));
  AssertFalse('DLSS-NR ini removed', FileExists(GameDir + 'dlssnr-amd.ini'));
  AssertFalse('Manifest removed', FileExists(ManifestPath));
  // Verify native game file is preserved untouched
  AssertTrue('Game exe preserved', FileExists(GameDir + 'game.exe'));
end;

procedure TOptiScalerIniTests.TestDlssNr009CacheAndManifestLayout;
var
  Rdna3Dir, GameDir, ManifestPath, FName: string;
  DummyContent, Manifest: TStringList;
  i: Integer;
begin
  // 1. Verify CheckAndInstallDlssNr recognizes 0.0.9 cache paths (optiscaler/release/OptiScaler.dll & optiscaler/asi/dlssnr-amd.asi)
  Rdna3Dir := IncludeTrailingPathDelimiter(GetBGModDlssNrPath('rdna3'));
  ForceDirectories(Rdna3Dir + 'optiscaler' + PathDelim + 'release');
  DummyContent := TStringList.Create;
  try
    DummyContent.Text := 'dummy';
    DummyContent.SaveToFile(Rdna3Dir + 'optiscaler' + PathDelim + 'release' + PathDelim + 'OptiScaler.dll');
    AssertTrue('CheckAndInstallDlssNr recognizes optiscaler/release/OptiScaler.dll',
      CheckAndInstallDlssNr('rdna3', False));
    DeleteFile(Rdna3Dir + 'optiscaler' + PathDelim + 'release' + PathDelim + 'OptiScaler.dll');

    ForceDirectories(Rdna3Dir + 'optiscaler' + PathDelim + 'asi');
    DummyContent.SaveToFile(Rdna3Dir + 'optiscaler' + PathDelim + 'asi' + PathDelim + 'dlssnr-amd.asi');
    AssertTrue('CheckAndInstallDlssNr recognizes optiscaler/asi/dlssnr-amd.asi',
      CheckAndInstallDlssNr('rdna3', False));
  finally
    DummyContent.Free;
    DeleteFile(Rdna3Dir + 'optiscaler' + PathDelim + 'asi' + PathDelim + 'dlssnr-amd.asi');
    RemoveDir(Rdna3Dir + 'optiscaler' + PathDelim + 'asi');
    RemoveDir(Rdna3Dir + 'optiscaler' + PathDelim + 'release');
    RemoveDir(Rdna3Dir + 'optiscaler');
    RemoveDir(ExcludeTrailingPathDelimiter(Rdna3Dir));
  end;

  // 2. Verify manifest cleanup removes nested 0.0.9 ASI plugin path
  GameDir := IncludeTrailingPathDelimiter(GetTempDir) + 'test_dlssnr_009_' + IntToStr(Random(100000)) + PathDelim;
  ForceDirectories(GameDir + 'OptiScaler' + PathDelim + 'plugins');
  DummyContent := TStringList.Create;
  try
    DummyContent.Text := 'dummy';
    DummyContent.SaveToFile(GameDir + 'OptiScaler.dll');
    DummyContent.SaveToFile(GameDir + 'OptiScaler' + PathDelim + 'plugins' + PathDelim + 'dlssnr-amd.asi');
  finally
    DummyContent.Free;
  end;

  Manifest := TStringList.Create;
  try
    Manifest.Add('OptiScaler.dll');
    Manifest.Add('OptiScaler/plugins/dlssnr-amd.asi');
    ManifestPath := GameDir + 'dlssnr-amd-install.txt';
    Manifest.SaveToFile(ManifestPath);
  finally
    Manifest.Free;
  end;

  Manifest := TStringList.Create;
  try
    Manifest.LoadFromFile(ManifestPath);
    for i := 0 to Manifest.Count - 1 do
    begin
      FName := Trim(Manifest[i]);
      if (FName <> '') and FileExists(GameDir + FName) then
        DeleteFile(GameDir + FName);
    end;
    DeleteFile(ManifestPath);
  finally
    Manifest.Free;
  end;

  AssertFalse('OptiScaler.dll removed', FileExists(GameDir + 'OptiScaler.dll'));
  AssertFalse('0.0.9 dlssnr-amd.asi removed', FileExists(GameDir + 'OptiScaler' + PathDelim + 'plugins' + PathDelim + 'dlssnr-amd.asi'));
  AssertFalse('Manifest removed', FileExists(ManifestPath));
  RemoveDir(GameDir + 'OptiScaler' + PathDelim + 'plugins');
  RemoveDir(GameDir + 'OptiScaler');
  RemoveDir(ExcludeTrailingPathDelimiter(GameDir));
end;

procedure TOptiScalerIniTests.TestIsDlssNrInstalledFallbackArchitecture;
var
  DlssNrDir: string;
  Vars: TStringList;
begin
  DlssNrDir := IncludeTrailingPathDelimiter(IsolatedHome) + '.local/share/goverlay/dlss-nr-rdna3' + PathDelim;
  ForceDirectories(DlssNrDir);

  Vars := TStringList.Create;
  try
    Vars.Add('OPTISCALER_DLSSNR_VERSION=1.0');
    Vars.SaveToFile(DlssNrDir + 'goverlay.vars');

    AssertTrue('default arch detects rdna3 installation', IsDlssNrInstalled(''));
    AssertTrue('explicit rdna3 detects installation', IsDlssNrInstalled('rdna3'));
  finally
    Vars.Free;
    if FileExists(DlssNrDir + 'goverlay.vars') then
      DeleteFile(DlssNrDir + 'goverlay.vars');
    if DirectoryExists(DlssNrDir) then
      RemoveDir(DlssNrDir);
  end;
end;

procedure TOptiScalerIniTests.TestParseDlssNr32Release;
const
  // Newest first, as the GitHub API lists them: a 64-bit-only release, then
  // the release with the 64-bit, i686 and checksum assets.
  GitHubJson =
    '[{"tag_name":"z1e.3","assets":[' +
    '{"browser_download_url":"https://github.com/o/r/releases/download/z1e.3/DLSSNR-AMD-Vulkan-Linux-z1e.3-x86_64-rdna3.tar.gz"}]},' +
    '{"tag_name":"v0.0.9-linux-rdna3","assets":[' +
    '{"browser_download_url":"https://github.com/o/r/releases/download/v0.0.9-linux-rdna3/DLSSNR-AMD-Vulkan-Linux-0.0.9-linux-rdna3-x86_64-rdna3.tar.gz"},' +
    '{"browser_download_url":"https://github.com/o/r/releases/download/v0.0.9-linux-rdna3/DLSSNR-AMD-Vulkan-Linux-0.0.9-linux-rdna3-i686-rdna3.tar.gz.sha256"},' +
    '{"browser_download_url":"https://github.com/o/r/releases/download/v0.0.9-linux-rdna3/DLSSNR-AMD-Vulkan-Linux-0.0.9-linux-rdna3-i686-rdna3.tar.gz"}]}]';
  GitLabJson =
    '[{"name":"0.0.9","tag_name":"v0.0.9","assets":{"sources":[{"format":"tar.gz","url":"https://gitlab.com/o/r/-/archive/v0.0.9/r-v0.0.9.tar.gz"}],"links":[' +
    '{"name":"x86_64","direct_asset_url":"https://gitlab.com/o/r/-/releases/v0.0.9/downloads/DLSSNR-AMD-Vulkan-Linux-0.0.9-x86_64.tar.gz"},' +
    '{"name":"i686","direct_asset_url":"https://gitlab.com/o/r/-/releases/v0.0.9/downloads/DLSSNR-AMD-Vulkan-Linux-0.0.9-i686.tar.gz"}]}}]';
var
  Tag, Url: string;
begin
  AssertTrue('RDNA3: an i686 package is found', ParseDlssNr32Release(GitHubJson, 'rdna3', Tag, Url));
  AssertEquals('RDNA3: the i686-rdna3 archive, not its checksum or the 64-bit one',
    'https://github.com/o/r/releases/download/v0.0.9-linux-rdna3/DLSSNR-AMD-Vulkan-Linux-0.0.9-linux-rdna3-i686-rdna3.tar.gz', Url);
  AssertEquals('RDNA3: tag of the release the archive belongs to', 'v0.0.9-linux-rdna3', Tag);

  AssertTrue('RDNA4: an i686 package is found', ParseDlssNr32Release(GitLabJson, 'rdna4', Tag, Url));
  AssertEquals('RDNA4: the i686 link',
    'https://gitlab.com/o/r/-/releases/v0.0.9/downloads/DLSSNR-AMD-Vulkan-Linux-0.0.9-i686.tar.gz', Url);
  AssertEquals('RDNA4: tag', 'v0.0.9', Tag);

  AssertFalse('RDNA4 does not take the RDNA3 port''s package', ParseDlssNr32Release(
    StringReplace(GitHubJson, 'browser_download_url', 'direct_asset_url', [rfReplaceAll]), 'rdna4', Tag, Url));
  AssertFalse('No i686 package: nothing', ParseDlssNr32Release(
    '[{"tag_name":"z1e.3","assets":[{"browser_download_url":"https://x/y-x86_64-rdna3.tar.gz"}]}]', 'rdna3', Tag, Url));
  AssertEquals('No i686 package: empty URL', '', Url);
end;

procedure TOptiScalerIniTests.TestParseDlssNrLatestRelease;
const
  // .tar.gz.sha256 appears before the actual .tar.gz archive, and the filename
  // uses hyphenated RDNA-3 (v0.1.1-z1e.6 format).
  GitHubRdna3Json =
    '{"tag_name":"v0.1.1-z1e.6","assets":[' +
    '{"browser_download_url":"https://github.com/saaaaaaaaaaaaaaaaaas/DLSSNR-RDNA3/releases/download/v0.1.1-z1e.6/DLSS-NR-AMD-Vulcan-Linux-0.1.1-alpha-hotfix-z1e.6-RDNA-3.tar.gz.sha256"},' +
    '{"browser_download_url":"https://github.com/saaaaaaaaaaaaaaaaaas/DLSSNR-RDNA3/releases/download/v0.1.1-z1e.6/DLSS-NR-AMD-Vulcan-Linux-0.1.1-alpha-hotfix-z1e.6-RDNA-3.tar.gz"}]}';
  GitHubRdna3_012Json =
    '{"tag_name":"v0.1.2-z1e.1.2","assets":[' +
    '{"browser_download_url":"https://github.com/saaaaaaaaaaaaaaaaaas/DLSSNR-RDNA3/releases/download/v0.1.2-z1e.1.2/DLSS-NR-AMD-Vulcan-Linux-0.1.2-alpha-hotfix-z1e.1.2-RDNA-3.tar.gz.sha256"},' +
    '{"browser_download_url":"https://github.com/saaaaaaaaaaaaaaaaaas/DLSSNR-RDNA3/releases/download/v0.1.2-z1e.1.2/DLSS-NR-AMD-Vulcan-Linux-0.1.2-alpha-hotfix-z1e.1.2-RDNA-3.tar.gz"}]}';
  // Release with i686 listed before x86_64: must skip i686 and pick x86_64.
  GitHubRdna3MixedJson =
    '[{"tag_name":"v0.0.9-linux-rdna3","assets":[' +
    '{"browser_download_url":"https://github.com/o/r/releases/download/v0.0.9-linux-rdna3/DLSSNR-AMD-Vulkan-Linux-0.0.9-linux-rdna3-i686-rdna3.tar.gz"},' +
    '{"browser_download_url":"https://github.com/o/r/releases/download/v0.0.9-linux-rdna3/DLSSNR-AMD-Vulkan-Linux-0.0.9-linux-rdna3-x86_64-rdna3.tar.gz"}]}]';
  GitLabRdna4Json =
    '{"tag_name":"v0.1.1-alpha-hotfix","assets":{"sources":[{"format":"tar.gz","url":"https://gitlab.com/mochizuki0323/DLSSNR-AMD/-/archive/v0.1.1-alpha-hotfix/DLSSNR-AMD-v0.1.1-alpha-hotfix.tar.gz"}],"links":[' +
    '{"name":"lang-CJK","direct_asset_url":"https://gitlab.com/mochizuki0323/DLSSNR-AMD/-/releases/v0.1.1-alpha-hotfix/downloads/DLSSNR-AMD-lang-CJK-0.1.1-alpha-hotfix.zip"},' +
    '{"name":"i686","direct_asset_url":"https://gitlab.com/mochizuki0323/DLSSNR-AMD/-/releases/v0.1.1-alpha-hotfix/downloads/DLSSNR-AMD-Vulkan-Linux-0.1.1-alpha-hotfix-i686.tar.gz"},' +
    '{"name":"x86_64","direct_asset_url":"https://gitlab.com/mochizuki0323/DLSSNR-AMD/-/releases/v0.1.1-alpha-hotfix/downloads/DLSSNR-AMD-Vulkan-Linux-0.1.1-alpha-hotfix-x86_64.tar.gz"}]}}';
  GitLabRdna4_012Json =
    '{"tag_name":"v0.1.2-alpha-hotfix","assets":{"sources":[{"format":"tar.gz","url":"https://gitlab.com/mochizuki0323/DLSSNR-AMD/-/archive/v0.1.2-alpha-hotfix/DLSSNR-AMD-v0.1.2-alpha-hotfix.tar.gz"}],"links":[' +
    '{"name":"lang-CJK","direct_asset_url":"https://gitlab.com/mochizuki0323/DLSSNR-AMD/-/releases/v0.1.2-alpha-hotfix/downloads/DLSSNR-AMD-lang-CJK-0.1.2-alpha-hotfix.zip"},' +
    '{"name":"i686","direct_asset_url":"https://gitlab.com/mochizuki0323/DLSSNR-AMD/-/releases/v0.1.2-alpha-hotfix/downloads/DLSSNR-AMD-Vulkan-Linux-0.1.2-alpha-hotfix-i686.tar.gz"},' +
    '{"name":"x86_64","direct_asset_url":"https://gitlab.com/mochizuki0323/DLSSNR-AMD/-/releases/v0.1.2-alpha-hotfix/downloads/DLSSNR-AMD-Vulkan-Linux-0.1.2-alpha-hotfix-x86_64.tar.gz"}]}}';
var
  Tag, Url: string;
begin
  AssertTrue('RDNA3 v0.1.1-z1e.6: finds .tar.gz and skips .sha256',
    ParseDlssNrLatestRelease(GitHubRdna3Json, 'rdna3', Tag, Url));
  AssertEquals('RDNA3 v0.1.1-z1e.6: exact archive URL',
    'https://github.com/saaaaaaaaaaaaaaaaaas/DLSSNR-RDNA3/releases/download/v0.1.1-z1e.6/DLSS-NR-AMD-Vulcan-Linux-0.1.1-alpha-hotfix-z1e.6-RDNA-3.tar.gz', Url);
  AssertEquals('RDNA3 v0.1.1-z1e.6: tag', 'v0.1.1-z1e.6', Tag);

  AssertTrue('RDNA3 v0.1.2-z1e.1.2: finds .tar.gz and skips .sha256',
    ParseDlssNrLatestRelease(GitHubRdna3_012Json, 'rdna3', Tag, Url));
  AssertEquals('RDNA3 v0.1.2-z1e.1.2: exact archive URL',
    'https://github.com/saaaaaaaaaaaaaaaaaas/DLSSNR-RDNA3/releases/download/v0.1.2-z1e.1.2/DLSS-NR-AMD-Vulcan-Linux-0.1.2-alpha-hotfix-z1e.1.2-RDNA-3.tar.gz', Url);
  AssertEquals('RDNA3 v0.1.2-z1e.1.2: tag', 'v0.1.2-z1e.1.2', Tag);

  AssertTrue('RDNA3 mixed: skips i686 and picks x86_64',
    ParseDlssNrLatestRelease(GitHubRdna3MixedJson, 'rdna3', Tag, Url));
  AssertEquals('RDNA3 mixed: x86_64 archive URL',
    'https://github.com/o/r/releases/download/v0.0.9-linux-rdna3/DLSSNR-AMD-Vulkan-Linux-0.0.9-linux-rdna3-x86_64-rdna3.tar.gz', Url);

  AssertTrue('RDNA4 v0.1.1-alpha-hotfix: finds x86_64.tar.gz',
    ParseDlssNrLatestRelease(GitLabRdna4Json, 'rdna4', Tag, Url));
  AssertEquals('RDNA4 v0.1.1-alpha-hotfix: exact archive URL',
    'https://gitlab.com/mochizuki0323/DLSSNR-AMD/-/releases/v0.1.1-alpha-hotfix/downloads/DLSSNR-AMD-Vulkan-Linux-0.1.1-alpha-hotfix-x86_64.tar.gz', Url);
  AssertEquals('RDNA4 v0.1.1-alpha-hotfix: tag', 'v0.1.1-alpha-hotfix', Tag);

  AssertTrue('RDNA4 v0.1.2-alpha-hotfix: finds x86_64.tar.gz',
    ParseDlssNrLatestRelease(GitLabRdna4_012Json, 'rdna4', Tag, Url));
  AssertEquals('RDNA4 v0.1.2-alpha-hotfix: exact archive URL',
    'https://gitlab.com/mochizuki0323/DLSSNR-AMD/-/releases/v0.1.2-alpha-hotfix/downloads/DLSSNR-AMD-Vulkan-Linux-0.1.2-alpha-hotfix-x86_64.tar.gz', Url);
  AssertEquals('RDNA4 v0.1.2-alpha-hotfix: tag', 'v0.1.2-alpha-hotfix', Tag);

  AssertFalse('RDNA4 rejects RDNA-3 package',
    ParseDlssNrLatestRelease(StringReplace(GitHubRdna3Json, 'browser_download_url', 'direct_asset_url', [rfReplaceAll]), 'rdna4', Tag, Url));
  AssertFalse('RDNA4 rejects rdna3 package',
    ParseDlssNrLatestRelease(StringReplace(GitHubRdna3MixedJson, 'browser_download_url', 'direct_asset_url', [rfReplaceAll]), 'rdna4', Tag, Url));

  // Verify expanded_assets HTML fallback parsing skips .sha256 and i686 links
  AssertTrue('RDNA3 expanded_assets HTML: finds 64-bit tar.gz',
    ParseDlssNrExpandedAssetsHtml(
      '<a href="/saaaaaaaaaaaaaaaaaas/DLSSNR-RDNA3/releases/download/v0.1.2-z1e.1.3/DLSS-NR-AMD-Vulcan-Linux-0.1.2-z1e.1.2-3-g31ea13b-Z1E-Turbo-Temporal-RDNA-3.tar.gz.sha256">sha</a>' +
      '<a href="/saaaaaaaaaaaaaaaaaas/DLSSNR-RDNA3/releases/download/v0.1.2-z1e.1.3/DLSS-NR-AMD-Vulcan-Linux-0.1.2-i686-rdna3.tar.gz">i686</a>' +
      '<a href="/saaaaaaaaaaaaaaaaaas/DLSSNR-RDNA3/releases/download/v0.1.2-z1e.1.3/DLSS-NR-AMD-Vulcan-Linux-0.1.2-z1e.1.2-3-g31ea13b-Z1E-Turbo-Temporal-RDNA-3.tar.gz">x64</a>',
      Url));
  AssertEquals('RDNA3 expanded_assets HTML: full GitHub URL',
    'https://github.com/saaaaaaaaaaaaaaaaaas/DLSSNR-RDNA3/releases/download/v0.1.2-z1e.1.3/DLSS-NR-AMD-Vulcan-Linux-0.1.2-z1e.1.2-3-g31ea13b-Z1E-Turbo-Temporal-RDNA-3.tar.gz',
    Url);

  // Verify updated fallback baseline constants
  AssertEquals('FALLBACK_DLSSNR_RDNA3_VERSION updated', '0.1.2-z1e.1.2', FALLBACK_DLSSNR_RDNA3_VERSION);
  AssertEquals('FALLBACK_DLSSNR_RDNA4_VERSION updated', '0.1.2-alpha-hotfix', FALLBACK_DLSSNR_RDNA4_VERSION);
  AssertTrue('URL_AFMF_TARBALL points to v2.1.0', Pos('v2.1.0', URL_AFMF_TARBALL) > 0);
end;

procedure TOptiScalerIniTests.TestIsDlssNrUpdateAvailable;
begin
  AssertTrue('RDNA3 0.0.9 -> 0.1.1-z1e.6 is an update',
    IsDlssNrUpdateAvailable('v0.1.1-z1e.6', 'v0.0.9-linux-rdna3'));
  AssertTrue('RDNA3 0.1.1-z1e.5 -> 0.1.1-z1e.6 is an update',
    IsDlssNrUpdateAvailable('v0.1.1-z1e.6', 'v0.1.1-z1e.5'));
  AssertTrue('RDNA4 0.1.0-hotfix -> 0.1.1-alpha-hotfix is an update',
    IsDlssNrUpdateAvailable('v0.1.1-alpha-hotfix', 'v0.1.0-hotfix'));
  AssertTrue('alpha -> alpha-hotfix is an update',
    IsDlssNrUpdateAvailable('v0.1.1-alpha-hotfix', 'v0.1.1-alpha'));
  AssertTrue('alpha-hotfix -> stable release is an update',
    IsDlssNrUpdateAvailable('v0.1.1', 'v0.1.1-alpha-hotfix'));

  AssertFalse('Same RDNA3 tag is not an update',
    IsDlssNrUpdateAvailable('v0.1.1-z1e.6', '0.1.1-z1e.6'));
  AssertFalse('Downgrade RDNA3 is not an update',
    IsDlssNrUpdateAvailable('v0.0.9-linux-rdna3', 'v0.1.1-z1e.6'));
  AssertFalse('Downgrade alpha-hotfix -> alpha is not an update',
    IsDlssNrUpdateAvailable('v0.1.1-alpha', 'v0.1.1-alpha-hotfix'));

  AssertTrue('Empty current version triggers update',
    IsDlssNrUpdateAvailable('v0.1.1-z1e.6', ''));
  AssertTrue('Dash current version triggers update',
    IsDlssNrUpdateAvailable('v0.1.1-z1e.6', '—'));
  AssertFalse('Empty latest tag never triggers update',
    IsDlssNrUpdateAvailable('', 'v0.0.9-linux-rdna3'));
end;

procedure TOptiScalerIniTests.TestDlssNrArchitecturePathResolution;
var
  Rdna3Path, Rdna4Path: string;
begin
  Rdna3Path := ExcludeTrailingPathDelimiter(GetBGModDlssNrPath('rdna3'));
  Rdna4Path := ExcludeTrailingPathDelimiter(GetBGModDlssNrPath('rdna4'));

  AssertEquals('RDNA3 path suffix', 'dlss-nr-rdna3',
    Copy(Rdna3Path, Length(Rdna3Path) - Length('dlss-nr-rdna3') + 1, MaxInt));
  AssertEquals('RDNA4 path suffix', 'dlss-nr-rdna4',
    Copy(Rdna4Path, Length(Rdna4Path) - Length('dlss-nr-rdna4') + 1, MaxInt));
end;

procedure TOptiScalerIniTests.TestExtractDlssNrModelTargetsRequestedArch;
var
  DataRoot, Rdna3Dir, Rdna4Dir, ModelsDir: string;
  DllPath, ErrorMsg, UsedScript: string;
  ScriptLines, MarkerLines: TStringList;
  MarkerPath, Runtime32Dir: string;

  procedure WriteExtractScript(const AToolsDir: string);
  begin
    ForceDirectories(AToolsDir);
    ScriptLines := TStringList.Create;
    try
      ScriptLines.Add('#!/usr/bin/env bash');
      ScriptLines.Add('echo "$0" > "$2/used-script.txt"');
      ScriptLines.Add('printf ''fake model weights'' > "$2/dlssnr.bin"');
      ScriptLines.SaveToFile(AToolsDir + 'extract_model.sh');
    finally
      ScriptLines.Free;
    end;
  end;

begin
  DataRoot := IncludeTrailingPathDelimiter(IsolatedHome) + '.local/share/goverlay' + PathDelim;
  Rdna3Dir := IncludeTrailingPathDelimiter(DataRoot + 'dlss-nr-rdna3');
  Rdna4Dir := IncludeTrailingPathDelimiter(DataRoot + 'dlss-nr-rdna4');
  ModelsDir := IncludeTrailingPathDelimiter(DataRoot + 'dlss-nr-models');
  DllPath := IsolatedHome + PathDelim + 'nvngx_dlssnr_test.dll';
  MarkerPath := ModelsDir + 'used-script.txt';

  WriteExtractScript(Rdna3Dir + 'model-tools' + PathDelim);
  WriteExtractScript(Rdna4Dir + 'model-tools' + PathDelim);

  ScriptLines := TStringList.Create;
  try
    ScriptLines.Add('dummy dlss-nr model dll');
    ScriptLines.SaveToFile(DllPath);
  finally
    ScriptLines.Free;
  end;

  // ExtractDlssNrModel ends by downloading the 32-bit runtime when it is
  // missing: a stub keeps the test off the network and out of later tests' way
  Runtime32Dir := IncludeTrailingPathDelimiter(DataRoot + 'dlss-nr-rdna4-i686');
  ForceDirectories(Runtime32Dir + 'reshade');
  ScriptLines := TStringList.Create;
  try
    ScriptLines.Add('stub');
    ScriptLines.SaveToFile(Runtime32Dir + 'reshade' + PathDelim + 'dlssnr_amd.addon32');
  finally
    ScriptLines.Free;
  end;

  try
    AssertTrue('RDNA4 extraction succeeds', ExtractDlssNrModel(DllPath, ErrorMsg, nil, 'rdna4'));
    AssertEquals('No extraction error', '', ErrorMsg);
    AssertTrue('Model output created', FileExists(ModelsDir + 'dlssnr.bin'));

    UsedScript := '';
    if FileExists(MarkerPath) then
    begin
      MarkerLines := TStringList.Create;
      try
        MarkerLines.LoadFromFile(MarkerPath);
        UsedScript := Trim(MarkerLines.Text);
      finally
        MarkerLines.Free;
      end;
    end;
    AssertTrue('RDNA4 extractor script used', Pos('dlss-nr-rdna4', UsedScript) > 0);
  finally
    if FileExists(DllPath) then DeleteFile(DllPath);
    if FileExists(ModelsDir + 'dlssnr.bin') then DeleteFile(ModelsDir + 'dlssnr.bin');
    if FileExists(MarkerPath) then DeleteFile(MarkerPath);
    if FileExists(Rdna3Dir + 'model-tools' + PathDelim + 'extract_model.sh') then
      DeleteFile(Rdna3Dir + 'model-tools' + PathDelim + 'extract_model.sh');
    if FileExists(Rdna4Dir + 'model-tools' + PathDelim + 'extract_model.sh') then
      DeleteFile(Rdna4Dir + 'model-tools' + PathDelim + 'extract_model.sh');
    if DirectoryExists(Rdna3Dir + 'model-tools' + PathDelim) then RemoveDir(Rdna3Dir + 'model-tools' + PathDelim);
    if DirectoryExists(Rdna4Dir + 'model-tools' + PathDelim) then RemoveDir(Rdna4Dir + 'model-tools' + PathDelim);
    if DirectoryExists(Rdna3Dir) then RemoveDir(Rdna3Dir);
    if DirectoryExists(Rdna4Dir) then RemoveDir(Rdna4Dir);
    if DirectoryExists(ModelsDir) then RemoveDir(ModelsDir);
    DeleteFile(Runtime32Dir + 'reshade' + PathDelim + 'dlssnr_amd.addon32');
    RemoveDir(Runtime32Dir + 'reshade');
    RemoveDir(Runtime32Dir);
  end;
end;

procedure TOptiScalerIniTests.TestHelixSrConfigRoundTrip;
var
  Settings, LoadedSettings: TOptiScalerSettings;
  ErrMsg, LaunchCommand, OptiPath: string;
  Seed: TStringList;
begin
  OptiPath := GetGameConfigDir('TestHelixSrGame') + 'OptiScaler.ini';
  ForceDirectories(ExtractFilePath(OptiPath));
  Seed := TStringList.Create;
  try
    Seed.Text := '[Menu]' + LineEnding + 'ShortcutKey=auto';
    Seed.SaveToFile(OptiPath);
  finally
    Seed.Free;
  end;

  Settings := Default(TOptiScalerSettings);
  Settings.ActiveGameName := 'TestHelixSrGame';
  Settings.Version := '1.0';
  Settings.Channel := 'stable';
  Settings.UpscalerTypeItemIndex := 3; // HelixSR
  Settings.HelixSrNativeDlssChecked := True;
  Settings.HelixSrSharpenerIndex := 1; // FSR
  Settings.HelixSrSharpness := 45;
  Settings.HelixSrWaveSizeIndex := 2; // Wave64
  Settings.HelixSrNetworkResolutionIndex := 1; // 1440p
  Settings.HelixSrInt8Index := 1; // Enabled
  Settings.HelixSrFgPresetIndex := 1; // Full (DLSS FG 310.3)
  Settings.HelixSrDeepReuseIndex := 2; // 1:2
  Settings.HelixSrPauseFgInMenuChecked := True;

  AssertTrue('SaveOptiScalerConfig succeeds',
    SaveOptiScalerConfigCore(Settings, '', '', False, False, False, ErrMsg, LaunchCommand));

  AssertTrue('LoadOptiScalerConfig succeeds', LoadOptiScalerConfig('TestHelixSrGame', LoadedSettings));
  AssertEquals('UpscalerTypeItemIndex = 3', 3, LoadedSettings.UpscalerTypeItemIndex);
  AssertTrue('HelixSrNativeDlssChecked is true', LoadedSettings.HelixSrNativeDlssChecked);
  AssertEquals('HelixSrSharpenerIndex = 1', 1, LoadedSettings.HelixSrSharpenerIndex);
  AssertEquals('HelixSrSharpness = 45', 45, LoadedSettings.HelixSrSharpness);
  AssertEquals('HelixSrWaveSizeIndex = 2', 2, LoadedSettings.HelixSrWaveSizeIndex);
  AssertEquals('HelixSrNetworkResolutionIndex = 1', 1, LoadedSettings.HelixSrNetworkResolutionIndex);
  AssertEquals('HelixSrInt8Index = 1', 1, LoadedSettings.HelixSrInt8Index);
  AssertEquals('HelixSrFgPresetIndex = 1', 1, LoadedSettings.HelixSrFgPresetIndex);
  AssertEquals('HelixSrDeepReuseIndex = 2', 2, LoadedSettings.HelixSrDeepReuseIndex);
  AssertTrue('HelixSrPauseFgInMenuChecked is true', LoadedSettings.HelixSrPauseFgInMenuChecked);
end;

procedure TOptiScalerIniTests.TestHelixSrIniGeneration;
var
  Settings: TOptiScalerSettings;
  ErrMsg, IniPath, OptiPath, LaunchCommand: string;
  Lines, Seed: TStringList;
begin
  OptiPath := GetGameConfigDir('TestHelixSrIni') + 'OptiScaler.ini';
  ForceDirectories(ExtractFilePath(OptiPath));
  Seed := TStringList.Create;
  try
    Seed.Text := '[Menu]' + LineEnding + 'ShortcutKey=auto';
    Seed.SaveToFile(OptiPath);
  finally
    Seed.Free;
  end;

  Settings := Default(TOptiScalerSettings);
  Settings.ActiveGameName := 'TestHelixSrIni';
  Settings.Version := '1.0';
  Settings.Channel := 'stable';
  Settings.UpscalerTypeItemIndex := 3; // HelixSR
  Settings.HelixSrNativeDlssChecked := True;
  Settings.HelixSrSharpenerIndex := 1; // NVIDIA
  Settings.HelixSrSharpness := 45;
  Settings.HelixSrWaveSizeIndex := 2; // Wave64
  Settings.HelixSrNetworkResolutionIndex := 1; // Full
  Settings.HelixSrInt8Index := 1; // On
  Settings.HelixSrFgPresetIndex := 1; // Full
  Settings.HelixSrDeepReuseIndex := 2; // 1:2
  Settings.HelixSrPauseFgInMenuChecked := True;

  AssertTrue('SaveOptiScalerConfig succeeds',
    SaveOptiScalerConfigCore(Settings, '', '', False, False, False, ErrMsg, LaunchCommand));

  IniPath := GetGameConfigDir('TestHelixSrIni') + 'helixsr.ini';
  AssertTrue('helixsr.ini was generated', FileExists(IniPath));

  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(IniPath);
    AssertTrue('Sharpener=nvidia present', Pos('Sharpener=nvidia', Lines.Text) > 0);
    AssertTrue('Sharpness=0.45 present', Pos('Sharpness=0.45', Lines.Text) > 0);
    AssertTrue('WaveSize=64 present', Pos('WaveSize=64', Lines.Text) > 0);
    AssertTrue('NetworkResolution=full present', Pos('NetworkResolution=full', Lines.Text) > 0);
    AssertTrue('Int8=on present', Pos('Int8=on', Lines.Text) > 0);
    AssertTrue('Preset=full present', Pos('Preset=full', Lines.Text) > 0);
    AssertTrue('DeepReuse=1:2 present in helixsr.ini', Pos('DeepReuse=1:2', Lines.Text) > 0);

    OptiPath := GetGameConfigDir('TestHelixSrIni') + 'OptiScaler.ini';
    AssertTrue('OptiScaler.ini was generated', FileExists(OptiPath));
    Lines.LoadFromFile(OptiPath);
    AssertTrue('DeepReuse=1:2 present in OptiScaler.ini', Pos('DeepReuse=1:2', Lines.Text) > 0);
    AssertTrue('PauseFGInMenu=true present in OptiScaler.ini', Pos('PauseFGInMenu=true', Lines.Text) > 0);
  finally
    Lines.Free;
  end;
end;

procedure TOptiScalerIniTests.TestParseOptiScalerManifestDlssEnabler;
const
  SampleJson =
    '{' +
    '  "stable": {"version": "stable-0.9.5", "url": "https://example.com/opti-stable.7z"},' +
    '  "edge": {"version": "edge-2026.11.30-3323e847", "url": "https://example.com/opti-edge.7z"},' +
    '  "dlssenabler_stable": {"version": "4.9.0", "url": "https://github.com/benjamimgois/OptiScaler-builds/releases/download/dlssenabler-stable-4.9.0/DLSS-Enabler-4.9.0-STABLE.zip"},' +
    '  "dlssenabler_edge": {"version": "4.10.0", "url": "https://github.com/benjamimgois/OptiScaler-builds/releases/download/dlssenabler-edge-4.10.0/DLSS-Enabler-4.10.0-EDGE.zip"}' +
    '}';
var
  StableVer, StableUrl, EdgeVer, EdgeUrl: string;
  DlssStableVer, DlssStableUrl, DlssEdgeVer, DlssEdgeUrl: string;
begin
  AssertTrue('ParseOptiScalerManifestJson succeeds',
    ParseOptiScalerManifestJson(
      SampleJson,
      StableVer, StableUrl, EdgeVer, EdgeUrl,
      DlssStableVer, DlssStableUrl, DlssEdgeVer, DlssEdgeUrl
    ));
  AssertEquals('OptiScaler stable preserved', 'stable-0.9.5', StableVer);
  AssertEquals('OptiScaler edge preserved', 'edge-2026.11.30-3323e847', EdgeVer);
  AssertEquals('dlssenabler_stable version', '4.9.0', DlssStableVer);
  AssertEquals('dlssenabler_stable URL',
    'https://github.com/benjamimgois/OptiScaler-builds/releases/download/dlssenabler-stable-4.9.0/DLSS-Enabler-4.9.0-STABLE.zip',
    DlssStableUrl);
  AssertEquals('dlssenabler_edge version', '4.10.0', DlssEdgeVer);
  AssertEquals('dlssenabler_edge URL',
    'https://github.com/benjamimgois/OptiScaler-builds/releases/download/dlssenabler-edge-4.10.0/DLSS-Enabler-4.10.0-EDGE.zip',
    DlssEdgeUrl);

  // Verify CompareVersions ordering for normalized DLSS Enabler versions
  AssertTrue('4.10.0 > 4.9.0', CompareVersions('4.10.0', '4.9.0') > 0);
  AssertTrue('4.10.0.2 > 4.10.0.1', CompareVersions('4.10.0.2', '4.10.0.1') > 0);
  AssertTrue('4.10.0.1 > 4.10.0', CompareVersions('4.10.0.1', '4.10.0') > 0);
  AssertEquals('4.9.0 = 4.9.0', 0, CompareVersions('4.9.0', '4.9.0'));
end;

procedure TSandboxIsolationTests.TestIsSafeSandboxDirValid;
var
  ValidSandbox: string;
begin
  ValidSandbox := IncludeTrailingPathDelimiter(GetTempDir(False)) + 'goverlay_test_12345678';
  AssertTrue('Valid sandbox path accepted', IsSafeSandboxDir(ValidSandbox));
end;

procedure TSandboxIsolationTests.TestIsSafeSandboxDirRejectsUnsafePaths;
begin
  AssertFalse('Empty path rejected', IsSafeSandboxDir(''));
  AssertFalse('Root path rejected', IsSafeSandboxDir('/'));
  AssertFalse('Home path rejected', IsSafeSandboxDir('/home/testuser'));
  AssertFalse('Root home rejected', IsSafeSandboxDir('/root'));
  AssertFalse('Base temp directory rejected', IsSafeSandboxDir(GetTempDir(False)));
  AssertFalse('Temp prefix alone rejected', IsSafeSandboxDir(IncludeTrailingPathDelimiter(GetTempDir(False)) + 'goverlay_test_'));
  AssertFalse('Arbitrary temp folder rejected', IsSafeSandboxDir(IncludeTrailingPathDelimiter(GetTempDir(False)) + 'other_folder'));
end;

// The paths below all start with the sandbox prefix, so a string comparison
// accepts every one of them - while the kernel resolves them outside the
// sandbox, which is where DeleteDirectory would then do its work.
procedure TSandboxIsolationTests.TestIsSafeSandboxDirRejectsTraversal;
var
  Prefix: string;
begin
  Prefix := IncludeTrailingPathDelimiter(GetTempDir(False)) + 'goverlay_test_x';

  AssertFalse('Escape to a home directory rejected',
    IsSafeSandboxDir(Prefix + '/../../home/testuser'));
  AssertFalse('Escape to filesystem root rejected',
    IsSafeSandboxDir(Prefix + '/../..'));
  AssertFalse('Escape to the temp root rejected',
    IsSafeSandboxDir(Prefix + '/..'));
  AssertFalse('Trailing traversal rejected',
    IsSafeSandboxDir(Prefix + '/subdir/../../'));
  AssertFalse('Traversal in the middle of a longer path rejected',
    IsSafeSandboxDir(Prefix + '/a/../../../etc/skel'));
  AssertFalse('Traversal that also leaves the temp root rejected',
    IsSafeSandboxDir(Prefix + '/../../../root'));

  // Landing back inside the sandbox is still refused: a directory about to be
  // deleted recursively is not the place to trust a path that needs resolving.
  AssertFalse('Traversal that resolves back inside is still rejected',
    IsSafeSandboxDir(Prefix + '/subdir/..'));
end;

procedure TSandboxIsolationTests.TestIsSafeSandboxDirAcceptsDottedNames;
var
  Prefix: string;
begin
  // Dots are only dangerous as a whole path component; they are legal in names.
  Prefix := IncludeTrailingPathDelimiter(GetTempDir(False)) + 'goverlay_test_';
  AssertTrue('Name containing dots accepted', IsSafeSandboxDir(Prefix + '12345..678'));
  AssertTrue('Name ending in dots accepted', IsSafeSandboxDir(Prefix + '12345678..'));
  AssertTrue('Trailing slash accepted', IsSafeSandboxDir(Prefix + '12345678/'));
end;

procedure TVkSumiLogicTests.TestIsVkSumiAtDefaults;
var
  DefaultPositions, ModifiedPositions: array[0..14] of Integer;
  i: Integer;
begin
  for i := 0 to 14 do
    DefaultPositions[i] := VKSUMI_DEFAULTS[i];
  AssertTrue('Exact default positions return True', IsVkSumiAtDefaults(DefaultPositions));

  // Change exposure from 300 to 250
  for i := 0 to 14 do
    ModifiedPositions[i] := VKSUMI_DEFAULTS[i];
  ModifiedPositions[2] := 250;
  AssertFalse('Modified exposure returns False', IsVkSumiAtDefaults(ModifiedPositions));

  // Change brightness from 100 to 105
  for i := 0 to 14 do
    ModifiedPositions[i] := VKSUMI_DEFAULTS[i];
  ModifiedPositions[0] := 105;
  AssertFalse('Modified brightness returns False', IsVkSumiAtDefaults(ModifiedPositions));
end;

procedure TVkSumiLogicTests.TestSaveVkSumiConfigDefaultsFlag;
var
  Settings: TVkSumiSettings;
  ErrMsg, BgmodConfPath, SumiConfPath: string;
  Ini: TIniFile;
  Lines: TStringList;
  i: Integer;
begin
  Settings.SumiFolder := IsolatedHome + '/.config/vkSumi';
  Settings.SumiCfgFile := Settings.SumiFolder + '/vkSumi.conf';
  Settings.Version := '1.2.3';
  Settings.Channel := 'stable';
  Settings.Enabled := True;
  Settings.ToggleKeys := 'Shift_R+F9';
  for i := 0 to 14 do
    Settings.TrackbarPositions[i] := VKSUMI_DEFAULTS[i];
  Settings.ActiveGameName := 'TestGame';

  BgmodConfPath := GetGameConfigDir('TestGame') + 'bgmod.conf';
  ForceDirectories(ExtractFilePath(BgmodConfPath));

  // Seed bgmod.conf with GOVERLAY_VKBASALT=1
  Ini := TIniFile.Create(BgmodConfPath);
  try
    Ini.WriteString('Config', 'GOVERLAY_VKBASALT', '1');
  finally
    Ini.Free;
  end;

  AssertTrue('SaveVkSumiConfig succeeds', SaveVkSumiConfig(Settings, ErrMsg));

  // Assert GOVERLAY_VKSUMI is 1 when enabled (even if sliders at defaults) and GOVERLAY_VKBASALT is preserved as 1
  Ini := TIniFile.Create(BgmodConfPath);
  try
    AssertEquals('GOVERLAY_VKSUMI is 1 when enabled even if sliders at default', '1', Ini.ReadString('Config', 'GOVERLAY_VKSUMI', ''));
    AssertEquals('GOVERLAY_VKBASALT remains untouched as 1', '1', Ini.ReadString('Config', 'GOVERLAY_VKBASALT', ''));
  finally
    Ini.Free;
  end;

  // Assert vkSumi.conf has enabled = true
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(Settings.SumiCfgFile);
    AssertTrue('enabled = true in vkSumi.conf when module enabled', Pos('enabled     = true', Lines.Text) > 0);
  finally
    Lines.Free;
  end;

  // Test when module is disabled
  Settings.Enabled := False;
  AssertTrue('SaveVkSumiConfig succeeds when disabled', SaveVkSumiConfig(Settings, ErrMsg));

  Ini := TIniFile.Create(BgmodConfPath);
  try
    AssertEquals('GOVERLAY_VKSUMI is 0 when disabled', '0', Ini.ReadString('Config', 'GOVERLAY_VKSUMI', ''));
  finally
    Ini.Free;
  end;

  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(Settings.SumiCfgFile);
    AssertTrue('enabled = false in vkSumi.conf when module disabled', Pos('enabled     = false', Lines.Text) > 0);
  finally
    Lines.Free;
  end;
end;

procedure TVkSumiLogicTests.TestSaveVkSumiConfigCustomizedFlag;
var
  Settings: TVkSumiSettings;
  ErrMsg, BgmodConfPath: string;
  Ini: TIniFile;
  Lines: TStringList;
  i: Integer;
begin
  Settings.SumiFolder := IsolatedHome + '/.config/vkSumi';
  Settings.SumiCfgFile := Settings.SumiFolder + '/vkSumi.conf';
  Settings.Version := '1.2.3';
  Settings.Channel := 'stable';
  Settings.Enabled := True;
  Settings.ToggleKeys := 'Shift_R+F9';
  for i := 0 to 14 do
    Settings.TrackbarPositions[i] := VKSUMI_DEFAULTS[i];
  // Customize contrast
  Settings.TrackbarPositions[1] := 130;
  Settings.ActiveGameName := 'TestGameCustom';

  BgmodConfPath := GetGameConfigDir('TestGameCustom') + 'bgmod.conf';
  AssertTrue('SaveVkSumiConfig succeeds', SaveVkSumiConfig(Settings, ErrMsg));

  // Assert GOVERLAY_VKSUMI is 1
  Ini := TIniFile.Create(BgmodConfPath);
  try
    AssertEquals('GOVERLAY_VKSUMI is 1 when customized', '1', Ini.ReadString('Config', 'GOVERLAY_VKSUMI', ''));
  finally
    Ini.Free;
  end;

  // Assert vkSumi.conf has enabled = true
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(Settings.SumiCfgFile);
    AssertTrue('enabled = true in vkSumi.conf when customized', Pos('enabled     = true', Lines.Text) > 0);
  finally
    Lines.Free;
  end;
end;

procedure TVkBasaltLogicTests.TestPipelineEffectsSerializationOrder;
var
  Settings: TVkBasaltSettings;
  ErrMsg: string;
  Lines: TStringList;
  EffectsLine: string;
  i: Integer;
begin
  Settings.BasaltFolder := IsolatedHome + '/.config/vkBasalt';
  Settings.BasaltCfgFile := Settings.BasaltFolder + '/vkBasalt.conf';
  Settings.Version := '1.2.3';
  Settings.Channel := 'stable';
  Settings.ToggleKey := 'Home';
  Settings.CasPosition := 5;
  Settings.FxaaPosition := 0;
  Settings.SmaaPosition := 4;
  Settings.DlsPosition := 0;
  Settings.ReshadeEffects := TStringList.Create;
  Settings.ReshadeEffects.Add('Shaders/Bloom.fx');

  Settings.PipelineEffects := TStringList.Create;
  try
    // User configured order: SMAA -> Bloom -> CAS
    Settings.PipelineEffects.Add('smaa');
    Settings.PipelineEffects.Add('Bloom');
    Settings.PipelineEffects.Add('cas');

    AssertTrue('SaveVkBasaltConfig succeeds', SaveVkBasaltConfig(Settings, ErrMsg));

    Lines := TStringList.Create;
    try
      Lines.LoadFromFile(Settings.BasaltCfgFile);
      EffectsLine := '';
      for i := 0 to Lines.Count - 1 do
      begin
        if Pos('effects =', Lines[i]) = 1 then
        begin
          EffectsLine := Lines[i];
          Break;
        end;
      end;
      AssertEquals('effects line serialized in exact pipeline order', 'effects = smaa:Bloom:cas', EffectsLine);
      AssertTrue('Bloom path mapped', Pos('Bloom = ' + Settings.BasaltFolder + '/reshade-shaders/Shaders/Bloom.fx', Lines.Text) > 0);
    finally
      Lines.Free;
    end;
  finally
    Settings.PipelineEffects.Free;
    Settings.ReshadeEffects.Free;
  end;
end;

procedure TVkBasaltLogicTests.TestPipelineEffectsLoadOrder;
var
  CfgFile: string;
  Lines, AvEffects, ActEffects, PipelineList: TStringList;
  Settings: TVkBasaltSettings;
begin
  CfgFile := IsolatedHome + '/.config/vkBasalt/custom_load.conf';
  ForceDirectories(ExtractFileDir(CfgFile));

  Lines := TStringList.Create;
  try
    Lines.Add('effects = dls:Colourfulness:smaa:cas');
    Lines.Add('casSharpness = 0.8');
    Lines.Add('smaaCornerRounding = 25.0');
    Lines.SaveToFile(CfgFile);
  finally
    Lines.Free;
  end;

  AvEffects := TStringList.Create;
  ActEffects := TStringList.Create;
  PipelineList := TStringList.Create;
  try
    AvEffects.Add('Shaders/Colourfulness.fx');
    AssertTrue('LoadVkBasaltConfig succeeds', LoadVkBasaltConfig(CfgFile, AvEffects, ActEffects, Settings, PipelineList));

    AssertEquals('Pipeline has 4 effects', 4, PipelineList.Count);
    AssertEquals('Effect 0 is dls', 'dls', PipelineList[0]);
    AssertEquals('Effect 1 is Colourfulness', 'Colourfulness', PipelineList[1]);
    AssertEquals('Effect 2 is smaa', 'smaa', PipelineList[2]);
    AssertEquals('Effect 3 is cas', 'cas', PipelineList[3]);

    AssertEquals('ActEffects contains Colourfulness.fx', 1, ActEffects.Count);
    AssertEquals('CasPosition is 8', 8, Settings.CasPosition);
    AssertEquals('SmaaPosition is 10', 10, Settings.SmaaPosition);
  finally
    AvEffects.Free;
    ActEffects.Free;
    PipelineList.Free;
  end;
end;

procedure TVkBasaltLogicTests.TestFallbackWhenPipelineEffectsNil;
var
  Settings: TVkBasaltSettings;
  ErrMsg: string;
  Lines: TStringList;
  EffectsLine: string;
  i: Integer;
begin
  Settings.BasaltFolder := IsolatedHome + '/.config/vkBasalt';
  Settings.BasaltCfgFile := Settings.BasaltFolder + '/vkBasalt_fallback.conf';
  Settings.Version := '1.2.3';
  Settings.Channel := 'stable';
  Settings.ToggleKey := 'Home';
  Settings.CasPosition := 5;
  Settings.FxaaPosition := 0;
  Settings.SmaaPosition := 4;
  Settings.DlsPosition := 6;
  Settings.ReshadeEffects := nil;
  Settings.PipelineEffects := nil; // nil to test fallback

  AssertTrue('SaveVkBasaltConfig succeeds with nil pipeline', SaveVkBasaltConfig(Settings, ErrMsg));

  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(Settings.BasaltCfgFile);
    EffectsLine := '';
    for i := 0 to Lines.Count - 1 do
    begin
      if Pos('effects =', Lines[i]) = 1 then
      begin
        EffectsLine := Lines[i];
        Break;
      end;
    end;
    AssertEquals('Fallback serializes in default order cas:smaa:dls', 'effects = cas:smaa:dls', EffectsLine);
  finally
    Lines.Free;
  end;
end;

procedure TVkBasaltLogicTests.TestLutSerializationAndLoad;
var
  Settings: TVkBasaltSettings;
  LoadedSettings: TVkBasaltSettings;
  ErrMsg: string;
  Lines, AvEffects, ActEffects, PipelineList: TStringList;
  EffectsLine, LutFileLine: string;
  i: Integer;
begin
  Settings.BasaltFolder := IsolatedHome + '/.config/vkBasalt';
  Settings.BasaltCfgFile := Settings.BasaltFolder + '/vkBasalt_lut.conf';
  Settings.Version := '1.2.3';
  Settings.Channel := 'stable';
  Settings.ToggleKey := 'Home';
  Settings.CasPosition := 4;
  Settings.FxaaPosition := 0;
  Settings.SmaaPosition := 0;
  Settings.DlsPosition := 0;
  Settings.LutEnabled := True;
  Settings.LutFile := '/path/to/my custom lut.cube';
  Settings.ReshadeEffects := nil;
  Settings.PipelineEffects := TStringList.Create;
  try
    Settings.PipelineEffects.Add('cas');
    Settings.PipelineEffects.Add('lut');

    AssertTrue('SaveVkBasaltConfig succeeds with lut', SaveVkBasaltConfig(Settings, ErrMsg));

    Lines := TStringList.Create;
    try
      Lines.LoadFromFile(Settings.BasaltCfgFile);
      EffectsLine := '';
      LutFileLine := '';
      for i := 0 to Lines.Count - 1 do
      begin
        if Pos('effects =', Lines[i]) = 1 then
          EffectsLine := Lines[i]
        else if Pos('lutFile =', Lines[i]) = 1 then
          LutFileLine := Lines[i];
      end;
      AssertEquals('effects line includes lut', 'effects = cas:lut', EffectsLine);
      AssertEquals('lutFile line has quotes', 'lutFile = "/path/to/my custom lut.cube"', LutFileLine);
      AssertFalse('lut is not treated as a reshade shader file', Pos('lut = ', Lines.Text) > 0);
    finally
      Lines.Free;
    end;

    // Test loading
    AvEffects := TStringList.Create;
    ActEffects := TStringList.Create;
    PipelineList := TStringList.Create;
    try
      AssertTrue('LoadVkBasaltConfig succeeds', LoadVkBasaltConfig(Settings.BasaltCfgFile, AvEffects, ActEffects, LoadedSettings, PipelineList));
      AssertTrue('LutEnabled is true', LoadedSettings.LutEnabled);
      AssertEquals('LutFile unquoted path loaded correctly', '/path/to/my custom lut.cube', LoadedSettings.LutFile);
      AssertEquals('Pipeline has 2 effects', 2, PipelineList.Count);
      AssertEquals('Effect 0 is cas', 'cas', PipelineList[0]);
      AssertEquals('Effect 1 is lut', 'lut', PipelineList[1]);
      AssertEquals('ActEffects does not contain lut', 0, ActEffects.Count);
    finally
      AvEffects.Free;
      ActEffects.Free;
      PipelineList.Free;
    end;
  finally
    Settings.PipelineEffects.Free;
  end;
end;

procedure TVkBasaltLogicTests.TestVkBasaltManifestOptInStructure;
var
  LayerDir, JsonPath64, JsonPath32, Content: string;
  Lines: TStringList;
begin
  LayerDir := IncludeTrailingPathDelimiter(IsolatedHome) + '.local/share/vulkan/implicit_layer.d/';
  ForceDirectories(LayerDir);
  JsonPath64 := LayerDir + 'vkBasalt.json';
  JsonPath32 := LayerDir + 'vkBasalt.x86.json';

  Lines := TStringList.Create;
  try
    Lines.Add('{');
    Lines.Add('  "file_format_version": "1.0.0",');
    Lines.Add('  "layer": {');
    Lines.Add('    "name": "VK_LAYER_VKBASALT_post_processing",');
    Lines.Add('    "type": "GLOBAL",');
    Lines.Add('    "library_path": "/home/user/.local/lib/vkbasalt/libvkbasalt.so",');
    Lines.Add('    "functions": {');
    Lines.Add('      "vkGetInstanceProcAddr": "vkBasalt_GetInstanceProcAddr",');
    Lines.Add('      "vkGetDeviceProcAddr": "vkBasalt_GetDeviceProcAddr"');
    Lines.Add('    },');
    Lines.Add('    "enable_environment": {');
    Lines.Add('      "ENABLE_VKBASALT": "1"');
    Lines.Add('    },');
    Lines.Add('    "disable_environment": {');
    Lines.Add('      "DISABLE_VKBASALT": "1"');
    Lines.Add('    }');
    Lines.Add('  }');
    Lines.Add('}');
    Lines.SaveToFile(JsonPath64);

    Lines.Clear;
    Lines.Add('{');
    Lines.Add('  "file_format_version": "1.0.0",');
    Lines.Add('  "layer": {');
    Lines.Add('    "name": "VK_LAYER_VKBASALT_post_processing",');
    Lines.Add('    "type": "GLOBAL",');
    Lines.Add('    "library_path": "/home/user/.local/lib32/vkbasalt/libvkbasalt.so",');
    Lines.Add('    "functions": {');
    Lines.Add('      "vkGetInstanceProcAddr": "vkBasalt_GetInstanceProcAddr",');
    Lines.Add('      "vkGetDeviceProcAddr": "vkBasalt_GetDeviceProcAddr"');
    Lines.Add('    },');
    Lines.Add('    "enable_environment": {');
    Lines.Add('      "ENABLE_VKBASALT": "1"');
    Lines.Add('    },');
    Lines.Add('    "disable_environment": {');
    Lines.Add('      "DISABLE_VKBASALT": "1"');
    Lines.Add('    }');
    Lines.Add('  }');
    Lines.Add('}');
    Lines.SaveToFile(JsonPath32);
  finally
    Lines.Free;
  end;

  try
    Lines := TStringList.Create;
    try
      Lines.LoadFromFile(JsonPath64);
      Content := Lines.Text;
      AssertTrue('64-bit manifest contains functions', Pos('"vkGetInstanceProcAddr": "vkBasalt_GetInstanceProcAddr"', Content) > 0);
      AssertTrue('64-bit manifest contains enable_environment', Pos('"enable_environment"', Content) > 0);
      AssertTrue('64-bit manifest contains ENABLE_VKBASALT', Pos('"ENABLE_VKBASALT": "1"', Content) > 0);

      Lines.LoadFromFile(JsonPath32);
      Content := Lines.Text;
      AssertTrue('32-bit manifest contains functions', Pos('"vkGetInstanceProcAddr": "vkBasalt_GetInstanceProcAddr"', Content) > 0);
      AssertTrue('32-bit manifest contains enable_environment', Pos('"enable_environment"', Content) > 0);
      AssertTrue('32-bit manifest contains ENABLE_VKBASALT', Pos('"ENABLE_VKBASALT": "1"', Content) > 0);
    finally
      Lines.Free;
    end;
  finally
    if FileExists(JsonPath64) then DeleteFile(JsonPath64);
    if FileExists(JsonPath32) then DeleteFile(JsonPath32);
  end;
end;

procedure TVkBasaltLogicTests.TestVkBasaltSanitizationCleansCorruptManifest;
var
  LayerDir, CorruptJson: string;
  Lines: TStringList;
begin
  LayerDir := IncludeTrailingPathDelimiter(IsolatedHome) + '.local/share/vulkan/implicit_layer.d/';
  ForceDirectories(LayerDir);
  CorruptJson := LayerDir + 'vkBasalt.json';

  Lines := TStringList.Create;
  try
    Lines.Add('{');
    Lines.Add('  "file_format_version": "1.0.0",');
    Lines.Add('  "layer": {');
    Lines.Add('    "name": "VK_LAYER_VKBASALT_post_processing",');
    Lines.Add('    "library_path": "/nonexistent/corrupt/libvkbasalt.so"');
    Lines.Add('  }');
    Lines.Add('}');
    Lines.SaveToFile(CorruptJson);
  finally
    Lines.Free;
  end;

  AssertTrue('corrupt manifest exists before sanitization', FileExists(CorruptJson));
  SanitizeImplicitVulkanLayers;
  AssertFalse('corrupt manifest removed after sanitization', FileExists(CorruptJson));
end;

procedure TVkBasaltLogicTests.TestVkPostConfigRoundTrip;
var
  CfgFile, ErrMsg: string;
  OutSet, InSet: TVkPostSettings;
  Raw: TStringList;
begin
  CfgFile := IncludeTrailingPathDelimiter(GetTempDir) + 'test_vkpost_roundtrip.conf';
  if FileExists(CfgFile) then DeleteFile(CfgFile);

  InitDefaultVkPostSettings(OutSet);
  OutSet.PostCfgFile := CfgFile;
  OutSet.Version := '1.9';
  OutSet.Channel := 'Test';
  OutSet.ToggleKey := 'Control_L+F12';
  OutSet.ToggleMode := 'hold';
  OutSet.ReloadOnConfigChange := True;
  OutSet.ReloadKey := 'Control_L+F10';
  OutSet.SplitKey := 'Insert';
  OutSet.SplitPosition := 0.35;
  OutSet.SplitViewOnLaunch := True;
  OutSet.ScreenshotKey := 'F11';
  OutSet.ScreenshotDir := '/tmp/vkpost-shots';
  OutSet.ScreenshotOriginal := True;
  OutSet.OsdEnabled := True;
  OutSet.OsdDuration := 3.5;
  OutSet.OsdPosition := 'bottom-right';
  OutSet.OsdScale := 2;
  OutSet.OsdOnLaunch := True;
  OutSet.BypassApps := 'steamwebhelper:obs';
  OutSet.Bypass := True;
  OutSet.CasEnabled := True;
  OutSet.CasSharpness := 1.85;
  OutSet.CasAntiHalo := 0.45;
  OutSet.CasLumaOnly := True;
  OutSet.CasDenoise := 0.25;
  OutSet.DlsEnabled := True;
  OutSet.DlsSharpness := 0.65;
  OutSet.DlsDenoise := 0.30;
  OutSet.SmaaEnabled := True;
  OutSet.SmaaEdgeDetection := 'depth';
  OutSet.DepthCapture := True;
  OutSet.DebandEnabled := True;
  OutSet.DebandAvgdiff := 4.2;
  OutSet.DebandIterations := 6;
  OutSet.ColorEnabled := True;
  OutSet.ColorBrightness := 0.15;
  OutSet.ColorContrast := 1.15;
  OutSet.ColorGamma := 1.25;
  OutSet.ColorSaturation := 1.10;
  OutSet.ColorVibrance := 0.20;
  OutSet.ColorTemperature := -0.10;
  OutSet.LutEnabled := True;
  OutSet.LutFile := '/tmp/test.cube';
  OutSet.PresetKey := 'End';
  OutSet.DefaultPreset := 'sharp';

  OutSet.ReshadeEffects := TStringList.Create;
  OutSet.ReshadeUniforms := TStringList.Create;
  OutSet.PipelineEffects := TStringList.Create;
  OutSet.PresetsRaw := TStringList.Create;
  try
    OutSet.ReshadeIncludePath := '/opt/reshade/Shaders:/opt/SweetFX/Shaders/**';
    OutSet.ReshadeTexturePath := '/opt/reshade/Textures/**';
    OutSet.ReshadeEffects.Add('Vibrance = /opt/reshade/Shaders/Vibrance.fx');
    OutSet.ReshadeUniforms.Add('Vibrance = 0.30');
    OutSet.PipelineEffects.Add('smaa');
    OutSet.PipelineEffects.Add('cas');
    OutSet.PipelineEffects.Add('deband');
    OutSet.PipelineEffects.Add('color');
    OutSet.PipelineEffects.Add('Vibrance');
    OutSet.PresetsRaw.Add('[sharp]');
    OutSet.PresetsRaw.Add('effects = smaa:cas');
    OutSet.PresetsRaw.Add('casSharpness = 1.5');

    AssertTrue('SaveVkPostConfig succeeds', SaveVkPostConfig(OutSet, ErrMsg));
    AssertTrue('vkPost.conf created', FileExists(CfgFile));

    Raw := TStringList.Create;
    try
      Raw.LoadFromFile(CfgFile);
      AssertTrue('effects line written', Pos('effects = smaa:cas:deband:color:Vibrance', Raw.Text) > 0);
      AssertTrue('preset section written last', Pos('[sharp]', Raw.Text) > Pos('Vibrance = 0.30', Raw.Text));
    finally
      Raw.Free;
    end;

    InitDefaultVkPostSettings(InSet);
    InSet.ReshadeEffects := TStringList.Create;
    InSet.ReshadeUniforms := TStringList.Create;
    InSet.PipelineEffects := TStringList.Create;
    InSet.PresetsRaw := TStringList.Create;
    try
      AssertTrue('LoadVkPostConfig succeeds', LoadVkPostConfig(CfgFile, InSet));
      AssertEquals('ToggleKey', 'Control_L+F12', InSet.ToggleKey);
      AssertEquals('ToggleMode', 'hold', InSet.ToggleMode);
      AssertTrue('ReloadOnConfigChange', InSet.ReloadOnConfigChange);
      AssertEquals('SplitKey', 'Insert', InSet.SplitKey);
      AssertTrue('SplitViewOnLaunch', InSet.SplitViewOnLaunch);
      AssertEquals('OsdPosition', 'bottom-right', InSet.OsdPosition);
      AssertEquals('OsdScale', 2, InSet.OsdScale);
      AssertEquals('BypassApps', 'steamwebhelper:obs', InSet.BypassApps);
      AssertTrue('Bypass', InSet.Bypass);
      AssertTrue('CasLumaOnly', InSet.CasLumaOnly);
      AssertTrue('CasSharpness > 1.8', Abs(InSet.CasSharpness - 1.85) < 0.02);
      AssertEquals('SmaaEdgeDetection', 'depth', InSet.SmaaEdgeDetection);
      AssertTrue('DepthCapture', InSet.DepthCapture);
      AssertTrue('DebandEnabled', InSet.DebandEnabled);
      AssertEquals('DebandIterations', 6, InSet.DebandIterations);
      AssertTrue('ColorEnabled', InSet.ColorEnabled);
      AssertTrue('ColorContrast', Abs(InSet.ColorContrast - 1.15) < 0.02);
      AssertEquals('LutFile', '/tmp/test.cube', InSet.LutFile);
      AssertEquals('PresetKey', 'End', InSet.PresetKey);
      AssertEquals('DefaultPreset', 'sharp', InSet.DefaultPreset);
      AssertEquals('ReshadeIncludePath', '/opt/reshade/Shaders:/opt/SweetFX/Shaders/**', InSet.ReshadeIncludePath);
    finally
      InSet.ReshadeEffects.Free;
      InSet.ReshadeUniforms.Free;
      InSet.PipelineEffects.Free;
      InSet.PresetsRaw.Free;
    end;
  finally
    OutSet.ReshadeEffects.Free;
    OutSet.ReshadeUniforms.Free;
    OutSet.PipelineEffects.Free;
    OutSet.PresetsRaw.Free;
    if FileExists(CfgFile) then DeleteFile(CfgFile);
  end;
end;

procedure TVkBasaltLogicTests.TestVkPostIssue529Fixes;
const
  SAMPLE_RELEASE_JSON =
    '{' +
    '  "tag_name": "v0.9.1",' +
    '  "assets": [' +
    '    {"name": "vkPost-0.9.1-Linux-ARM64.tar.gz", "browser_download_url": "https://example.invalid/vkPost-0.9.1-Linux-ARM64.tar.gz"},' +
    '    {"name": "vkPost-0.9.1-SteamDeck-Linux.tar.gz", "browser_download_url": "https://example.invalid/vkPost-0.9.1-SteamDeck-Linux.tar.gz"}' +
    '  ]' +
    '}';
var
  CfgFile, BakFile, ErrMsg, Tag, Url: string;
  S: TVkPostSettings;
  Raw, Bak: TStringList;
begin
  // 1. Built-in list includes rcas, grain, vignette; fx_ helpers behave properly
  AssertTrue('rcas is built-in', IsVkPostBuiltInEffect('rcas'));
  AssertTrue('grain is built-in', IsVkPostBuiltInEffect('grain'));
  AssertTrue('vignette is built-in', IsVkPostBuiltInEffect('vignette'));
  AssertFalse('fx_Vibrance is not built-in', IsVkPostBuiltInEffect('fx_Vibrance'));
  AssertFalse('fx_CAS is not built-in', IsVkPostBuiltInEffect('fx_CAS'));
  AssertEquals('VkPostFxEffectKey adds fx_', 'fx_Vibrance', VkPostFxEffectKey('Vibrance'));
  AssertEquals('VkPostFxEffectKey idempotent', 'fx_Vibrance', VkPostFxEffectKey('fx_Vibrance'));
  AssertEquals('VkPostStripFxPrefix strips fx_', 'Vibrance', VkPostStripFxPrefix('fx_Vibrance'));
  AssertEquals('VkPostStripFxPrefix leaves bare name', 'Vibrance', VkPostStripFxPrefix('Vibrance'));

  CfgFile := IncludeTrailingPathDelimiter(GetTempDir) + 'test_vkpost_529.conf';
  BakFile := CfgFile + '.bak';
  if FileExists(CfgFile) then DeleteFile(CfgFile);
  if FileExists(BakFile) then DeleteFile(BakFile);

  // Seed a hand-authored user vkPost.conf without Goverlay header
  Raw := TStringList.Create;
  try
    Raw.Add('# user custom config');
    Raw.Add('effects = cas');
    Raw.SaveToFile(CfgFile);
  finally
    Raw.Free;
  end;

  InitDefaultVkPostSettings(S);
  S.PostCfgFile := CfgFile;
  S.Version := '2.1';
  S.Channel := 'Test';
  S.CasEnabled := False;
  S.ReshadeEffects := TStringList.Create;
  S.ReshadeUniforms := TStringList.Create;
  try
    // 2. Unkeyed Vibrance.fx + uniform Vibrance = 0.40 -> no collision
    S.ReshadeEffects.Add('SweetFX/Vibrance.fx');
    // 3. Built-in-named .fx shaders are emitted with fx_ prefix
    S.ReshadeEffects.Add('SweetFX/CAS.fx');
    S.ReshadeEffects.Add('SweetFX/FXAA.fx');
    S.ReshadeEffects.Add('ReShade/Deband.fx');
    S.ReshadeEffects.Add('ReShade/LUT.fx');
    // 4. Explicit custom entry preserved verbatim
    S.ReshadeEffects.Add('sharp = /custom/LumaSharpen.fx');
    S.ReshadeUniforms.Add('Vibrance = 0.40');

    AssertTrue('SaveVkPostConfig (1st) succeeds', SaveVkPostConfig(S, ErrMsg));

    // Verify .bak created from original user config
    AssertTrue('One-time backup created', FileExists(BakFile));
    Bak := TStringList.Create;
    try
      Bak.LoadFromFile(BakFile);
      AssertTrue('Backup has original comment', Pos('# user custom config', Bak.Text) > 0);
    finally
      Bak.Free;
    end;

    // Verify generated config contents
    Raw := TStringList.Create;
    try
      Raw.LoadFromFile(CfgFile);
      AssertTrue('effects line uses fx_ keys and preserves sharp',
        Pos('effects = fx_Vibrance:fx_CAS:fx_FXAA:fx_Deband:fx_LUT:sharp', Raw.Text) > 0);
      AssertTrue('fx_Vibrance path preserved', Pos('fx_Vibrance = "', Raw.Text) > 0);
      AssertTrue('Vibrance uniform written separately', Pos('Vibrance = 0.40', Raw.Text) > 0);
      AssertTrue('fx_CAS written', Pos('fx_CAS = "', Raw.Text) > 0);
      AssertTrue('fx_FXAA written', Pos('fx_FXAA = "', Raw.Text) > 0);
      AssertTrue('fx_Deband written', Pos('fx_Deband = "', Raw.Text) > 0);
      AssertTrue('fx_LUT written', Pos('fx_LUT = "', Raw.Text) > 0);
      AssertTrue('custom sharp preserved verbatim', Pos('sharp = "/custom/LumaSharpen.fx"', Raw.Text) > 0);
    finally
      Raw.Free;
    end;

    // 5. Second save must NOT overwrite existing .bak
    AssertTrue('SaveVkPostConfig (2nd) succeeds', SaveVkPostConfig(S, ErrMsg));
    Bak := TStringList.Create;
    try
      Bak.LoadFromFile(BakFile);
      AssertTrue('Backup still has original comment after 2nd save',
        Pos('# user custom config', Bak.Text) > 0);
      AssertTrue('Backup not overwritten by Goverlay header',
        Pos('File Generated by Goverlay', Bak.Text) = 0);
    finally
      Bak.Free;
    end;
  finally
    S.ReshadeEffects.Free;
    S.ReshadeUniforms.Free;
    if FileExists(CfgFile) then DeleteFile(CfgFile);
    if FileExists(BakFile) then DeleteFile(BakFile);
  end;

  // 6. Release JSON asset selection matches target CPU architecture
  AssertTrue('ParseVkPostReleaseJson succeeds', ParseVkPostReleaseJson(SAMPLE_RELEASE_JSON, Tag, Url));
  AssertEquals('Release tag parsed', 'v0.9.1', Tag);
  {$IFDEF CPUAARCH64}
  AssertEquals('ARM64 tarball selected', 'https://example.invalid/vkPost-0.9.1-Linux-ARM64.tar.gz', Url);
  {$ELSE}
  AssertEquals('x86_64 tarball selected', 'https://example.invalid/vkPost-0.9.1-SteamDeck-Linux.tar.gz', Url);
  {$ENDIF}
end;

procedure TVkBasaltLogicTests.TestVkPost091Features;
const
  SAMPLE_TECH_FX =
    '// technique IgnoredComment { }' + LineEnding +
    '/* technique IgnoredBlock { } */' + LineEnding +
    'technique InitLUT < hidden = true; enabled = true; > { pass { } }' + LineEnding +
    'technique UIMask_Top < ui_tooltip = "Top mask"; > { pass { } }' + LineEnding +
    'technique UIMask_Bottom { pass { } }' + LineEnding;
var
  CfgFile, ErrMsg: string;
  OutSet, InSet: TVkPostSettings;
  Techs: TStringArray;
  Raw: TStringList;
begin
  // 1. Technique parser skips comments and hidden=true techniques
  Techs := ParseReshadeFxTechniquesFromText(SAMPLE_TECH_FX);
  AssertEquals('Parses 2 visible techniques', 2, Length(Techs));
  AssertEquals('First visible technique', 'UIMask_Top', Techs[0]);
  AssertEquals('Second visible technique', 'UIMask_Bottom', Techs[1]);

  // 2. Round-trip all vkPost 0.9.1 settings, .ini preset, and Technique@File.fx
  CfgFile := IncludeTrailingPathDelimiter(GetTempDir) + 'test_vkpost_091.conf';
  if FileExists(CfgFile) then DeleteFile(CfgFile);

  InitDefaultVkPostSettings(OutSet);
  OutSet.PostCfgFile := CfgFile;
  OutSet.Version := '2.1';
  OutSet.Channel := 'Test';
  OutSet.RcasEnabled := True;
  OutSet.RcasSharpness := 0.65;
  OutSet.RcasDenoise := True;
  OutSet.GrainEnabled := True;
  OutSet.GrainIntensity := 0.35;
  OutSet.GrainSize := 2.20;
  OutSet.GrainColored := True;
  OutSet.VignetteEnabled := True;
  OutSet.VignetteStrength := 0.55;
  OutSet.VignetteRadius := 0.70;
  OutSet.VignetteSoftness := 0.85;
  OutSet.ShowTimings := True;
  OutSet.TimingsKey := 'Control_L+F11';
  OutSet.RemoteControl := False;
  OutSet.ShaderCache := False;
  OutSet.ReshadeDefines := 'RESHADE_DEPTH_INPUT_IS_REVERSED=0';

  OutSet.ReshadeEffects := TStringList.Create;
  OutSet.ReshadeUniforms := TStringList.Create;
  OutSet.PipelineEffects := TStringList.Create;
  try
    OutSet.ReshadeEffects.Add('preset_MyPreset = /tmp/MyPreset.ini');
    OutSet.ReshadeEffects.Add('fx_UIMask = UIMask_Bottom@/opt/reshade/Shaders/UIMask.fx');
    OutSet.PipelineEffects.Add('rcas');
    OutSet.PipelineEffects.Add('grain');
    OutSet.PipelineEffects.Add('vignette');
    OutSet.PipelineEffects.Add('preset_MyPreset');
    OutSet.PipelineEffects.Add('fx_UIMask');

    AssertTrue('SaveVkPostConfig v0.9.1 succeeds', SaveVkPostConfig(OutSet, ErrMsg));

    Raw := TStringList.Create;
    try
      Raw.LoadFromFile(CfgFile);
      AssertTrue('effects has new built-ins and preset/tech',
        Pos('effects = rcas:grain:vignette:preset_MyPreset:fx_UIMask', Raw.Text) > 0);
      AssertTrue('reshadeDefines written', Pos('reshadeDefines = RESHADE_DEPTH_INPUT_IS_REVERSED=0', Raw.Text) > 0);
      AssertTrue('showTimings = on written', Pos('showTimings = on', Raw.Text) > 0);
      AssertTrue('timingsKey written', Pos('timingsKey = Control_L+F11', Raw.Text) > 0);
      AssertTrue('remoteControl = off written', Pos('remoteControl = off', Raw.Text) > 0);
      AssertTrue('shaderCache = off written', Pos('shaderCache = off', Raw.Text) > 0);
    finally
      Raw.Free;
    end;

    InitDefaultVkPostSettings(InSet);
    InSet.ReshadeEffects := TStringList.Create;
    InSet.ReshadeUniforms := TStringList.Create;
    InSet.PipelineEffects := TStringList.Create;
    try
      AssertTrue('LoadVkPostConfig v0.9.1 succeeds', LoadVkPostConfig(CfgFile, InSet));
      AssertTrue('RcasEnabled', InSet.RcasEnabled);
      AssertTrue('RcasSharpness', Abs(InSet.RcasSharpness - 0.65) < 0.02);
      AssertTrue('RcasDenoise', InSet.RcasDenoise);
      AssertTrue('GrainEnabled', InSet.GrainEnabled);
      AssertTrue('GrainIntensity', Abs(InSet.GrainIntensity - 0.35) < 0.02);
      AssertTrue('GrainSize', Abs(InSet.GrainSize - 2.20) < 0.02);
      AssertTrue('GrainColored', InSet.GrainColored);
      AssertTrue('VignetteEnabled', InSet.VignetteEnabled);
      AssertTrue('VignetteStrength', Abs(InSet.VignetteStrength - 0.55) < 0.02);
      AssertTrue('VignetteRadius', Abs(InSet.VignetteRadius - 0.70) < 0.02);
      AssertTrue('VignetteSoftness', Abs(InSet.VignetteSoftness - 0.85) < 0.02);
      AssertTrue('ShowTimings', InSet.ShowTimings);
      AssertEquals('TimingsKey', 'Control_L+F11', InSet.TimingsKey);
      AssertFalse('RemoteControl', InSet.RemoteControl);
      AssertFalse('ShaderCache', InSet.ShaderCache);
      AssertEquals('ReshadeDefines', 'RESHADE_DEPTH_INPUT_IS_REVERSED=0', InSet.ReshadeDefines);
      AssertEquals('Loaded 2 ReshadeEffects (.ini + .fx)', 2, InSet.ReshadeEffects.Count);
      AssertEquals('Preset entry loaded', 'preset_MyPreset = /tmp/MyPreset.ini', InSet.ReshadeEffects[0]);
      AssertEquals('Technique@File.fx loaded', 'fx_UIMask = UIMask_Bottom@/opt/reshade/Shaders/UIMask.fx', InSet.ReshadeEffects[1]);
    finally
      InSet.ReshadeEffects.Free;
      InSet.ReshadeUniforms.Free;
      InSet.PipelineEffects.Free;
    end;
  finally
    OutSet.ReshadeEffects.Free;
    OutSet.ReshadeUniforms.Free;
    OutSet.PipelineEffects.Free;
    if FileExists(CfgFile) then DeleteFile(CfgFile);
  end;
end;

procedure TVkBasaltLogicTests.TestVkPost140Features;
var
  TmpDir, CfgFile, ErrMsg: string;
  S, Loaded: TVkPostSettings;
  SavedPipe, LoadedPipe: TStringList;
begin
  AssertTrue('hud is recognized as vkPost built-in effect', IsVkPostBuiltInEffect('hud'));

  InitDefaultVkPostSettings(S);
  AssertTrue('MenuBlocksGame defaults True', S.MenuBlocksGame);
  AssertTrue('DepthBeforeClear defaults True', S.DepthBeforeClear);
  AssertEquals('PerformanceTarget defaults 0', 0, S.PerformanceTarget);
  AssertTrue('HudDetect defaults True', S.HudDetect);
  AssertTrue('HudSensitivity defaults 0.5', Abs(S.HudSensitivity - 0.5) < 0.001);
  AssertFalse('HudShow defaults False', S.HudShow);

  TmpDir := IncludeTrailingPathDelimiter(GetTempDir(False)) + 'vkpost140_test_' + IntToStr(Random(1000000));
  ForceDirectories(TmpDir);
  CfgFile := TmpDir + '/vkPost.conf';
  SavedPipe := TStringList.Create;
  LoadedPipe := TStringList.Create;
  try
    S.PostFolder := TmpDir;
    S.PostCfgFile := CfgFile;
    S.PipelineEffects := SavedPipe;
    SavedPipe.Add('cas');
    SavedPipe.Add('hud');
    S.MenuBlocksGame := False;
    S.OutputResolution := '2560x1440';
    S.PerformanceTarget := 60;
    S.PerformanceKeep := 'cas:smaa';
    S.DepthBeforeClear := False;
    S.HudEnabled := True;
    S.HudDetect := False;
    S.HudSensitivity := 0.72;
    S.HudShow := True;
    S.HudAreas := '0,0,100,10:0,85,100,15';
    S.HudExceptAreas := '20,20,60,60';

    AssertTrue('SaveVkPostConfig v1.4.0 succeeds', SaveVkPostConfig(S, ErrMsg));

    InitDefaultVkPostSettings(Loaded);
    Loaded.PipelineEffects := LoadedPipe;
    AssertTrue('LoadVkPostConfig v1.4.0 succeeds', LoadVkPostConfig(CfgFile, Loaded));

    AssertFalse('MenuBlocksGame round-trip False', Loaded.MenuBlocksGame);
    AssertEquals('OutputResolution round-trip', '2560x1440', Loaded.OutputResolution);
    AssertEquals('PerformanceTarget round-trip', 60, Loaded.PerformanceTarget);
    AssertEquals('PerformanceKeep round-trip', 'cas:smaa', Loaded.PerformanceKeep);
    AssertFalse('DepthBeforeClear round-trip False', Loaded.DepthBeforeClear);
    AssertTrue('HudEnabled round-trip True', Loaded.HudEnabled);
    AssertFalse('HudDetect round-trip False', Loaded.HudDetect);
    AssertTrue('HudSensitivity round-trip 0.72', Abs(Loaded.HudSensitivity - 0.72) < 0.01);
    AssertTrue('HudShow round-trip True', Loaded.HudShow);
    AssertEquals('HudAreas round-trip', '0,0,100,10:0,85,100,15', Loaded.HudAreas);
    AssertEquals('HudExceptAreas round-trip', '20,20,60,60', Loaded.HudExceptAreas);
  finally
    LoadedPipe.Free;
    SavedPipe.Free;
    DeleteDirectory(TmpDir, False);
  end;
end;

procedure TVkBasaltLogicTests.TestVkPost131Features;
var
  CfgFile, ErrMsg: string;
  OutSet, InSet: TVkPostSettings;
  Raw: TStringList;
begin
  // 1. All new v1.0.0-v1.3.1 built-in effects are recognized
  AssertTrue('nis is built-in', IsVkPostBuiltInEffect('nis'));
  AssertTrue('cmaa2 is built-in', IsVkPostBuiltInEffect('cmaa2'));
  AssertTrue('taa is built-in', IsVkPostBuiltInEffect('taa'));
  AssertTrue('colorblind is built-in', IsVkPostBuiltInEffect('colorblind'));
  AssertTrue('autohdr is built-in', IsVkPostBuiltInEffect('autohdr'));
  AssertTrue('hdrtonemap is built-in', IsVkPostBuiltInEffect('hdrtonemap'));
  AssertTrue('screenprofile is built-in', IsVkPostBuiltInEffect('screenprofile'));

  // 2. Round-trip all vkPost v1.3.1 options + RetroArch .slangp preset
  CfgFile := IncludeTrailingPathDelimiter(GetTempDir) + 'test_vkpost_131.conf';
  if FileExists(CfgFile) then DeleteFile(CfgFile);

  InitDefaultVkPostSettings(OutSet);
  OutSet.PostCfgFile := CfgFile;
  OutSet.Version := '2.1';
  OutSet.Channel := 'Test';
  OutSet.ReloadOnShaderChange := False;
  OutSet.MenuKey := 'F10';
  OutSet.ScreenshotHdr := False;
  OutSet.ScreenshotHdrFormat := 'png';
  OutSet.ScreenshotClipboard := True;
  OutSet.ToggleButton := 'Back+RB';
  OutSet.MenuButton := 'Back+LB';
  OutSet.ScreenshotButton := 'Back+X';
  OutSet.SplitButton := 'Back+Y';
  OutSet.PresetButton := 'Back+A';
  OutSet.ReloadButton := 'Back+Start';
  OutSet.TimingsButton := 'Back+RS';
  OutSet.FpsLimit := 60;
  OutSet.FpsLimitMethod := 'early';
  OutSet.MaxFrameLatency := 1;
  OutSet.Upscale := 'fsr';
  OutSet.RenderScale := 0.67;
  OutSet.RenderResolution := '1280x720';
  OutSet.UpscaleSharpness := 0.65;
  OutSet.FrameGeneration := 'adaptive';
  OutSet.FrameGenerationMax := 3;
  OutSet.RefreshRate := 144;
  OutSet.BfiEnabled := True;
  OutSet.BfiFrames := 2;
  OutSet.CrtBeamEnabled := True;
  OutSet.CrtBeamFrames := 3;
  OutSet.CrtBeamGamma := 2.4;
  OutSet.Language := 'pt';
  OutSet.CrashGuard := False;
  OutSet.DesktopEffects := 'color:colorblind';
  OutSet.HdrScreenPeak := 1200;
  OutSet.HdrScreenPaperWhite := 250;
  OutSet.ScreenProfile := '/tmp/monitor.icc';
  OutSet.ScreenProfileCurves := False;
  OutSet.DepthCaptureLive := False;
  OutSet.NisEnabled := True;
  OutSet.NisSharpness := 0.72;
  OutSet.Cmaa2Enabled := True;
  OutSet.Cmaa2Quality := 'ultra';
  OutSet.Cmaa2ExtraSharpness := True;
  OutSet.TaaEnabled := True;
  OutSet.TaaBlend := 0.78;
  OutSet.TaaMotionEstimation := False;
  OutSet.TaaSharpen := 0.40;
  OutSet.DebandThreshold := 3.5;
  OutSet.DebandWeber := 0.12;
  OutSet.ColorTint := -0.25;
  OutSet.ColorblindEnabled := True;
  OutSet.ColorblindType := 'tritanopia';
  OutSet.ColorblindMode := 'simulate';
  OutSet.ColorblindStrength := 0.60;
  OutSet.AutoHdrEnabled := True;
  OutSet.AutoHdrPeakBrightness := 1200;
  OutSet.AutoHdrPaperWhite := 250;
  OutSet.AutoHdrHighlights := 3.50;
  OutSet.AutoHdrGamma := 2.4;
  OutSet.AutoHdrFormat := 'scrgb';
  OutSet.HdrTonemapEnabled := True;
  OutSet.HdrPeakBrightness := 1200;
  OutSet.HdrGamePeak := 4000;
  OutSet.HdrBlackLevel := 0.50;
  OutSet.HdrSaturation := 1.15;
  OutSet.HdrBrightness := 1.10;
  OutSet.LutInterpolation := 'trilinear';
  OutSet.LutDither := False;
  OutSet.LutStrength := 0.75;
  OutSet.RetroarchShaderPath := '/opt/slang-shaders';
  OutSet.RetroarchLibrary := '/usr/lib/librashader.so';

  OutSet.ReshadeEffects := TStringList.Create;
  OutSet.ReshadeUniforms := TStringList.Create;
  OutSet.PipelineEffects := TStringList.Create;
  try
    OutSet.ReshadeEffects.Add('preset_crt = /opt/slang-shaders/crt/crt-royale.slangp');
    OutSet.PipelineEffects.Add('nis');
    OutSet.PipelineEffects.Add('cmaa2');
    OutSet.PipelineEffects.Add('taa');
    OutSet.PipelineEffects.Add('colorblind');
    OutSet.PipelineEffects.Add('hdrtonemap');
    OutSet.PipelineEffects.Add('autohdr');
    OutSet.PipelineEffects.Add('preset_crt');

    AssertTrue('SaveVkPostConfig v1.3.1 succeeds', SaveVkPostConfig(OutSet, ErrMsg));

    Raw := TStringList.Create;
    try
      Raw.LoadFromFile(CfgFile);
      AssertTrue('effects line includes new built-ins + slangp',
        Pos('effects = nis:cmaa2:taa:colorblind:hdrtonemap:autohdr:preset_crt', Raw.Text) > 0);
      AssertTrue('menuKey written', Pos('menuKey = F10', Raw.Text) > 0);
      AssertTrue('crashGuard = off written', Pos('crashGuard = off', Raw.Text) > 0);
      AssertTrue('fpsLimit written', Pos('fpsLimit = 60', Raw.Text) > 0);
      AssertTrue('fpsLimitMethod written', Pos('fpsLimitMethod = early', Raw.Text) > 0);
      AssertTrue('upscale = fsr written', Pos('upscale = fsr', Raw.Text) > 0);
      AssertTrue('frameGeneration = adaptive written', Pos('frameGeneration = adaptive', Raw.Text) > 0);
      AssertTrue('autoHdrFormat = scrgb written', Pos('autoHdrFormat = scrgb', Raw.Text) > 0);
      AssertTrue('retroarchShaderPath written', Pos('retroarchShaderPath = "/opt/slang-shaders"', Raw.Text) > 0);
    finally
      Raw.Free;
    end;

    InitDefaultVkPostSettings(InSet);
    InSet.ReshadeEffects := TStringList.Create;
    InSet.ReshadeUniforms := TStringList.Create;
    InSet.PipelineEffects := TStringList.Create;
    try
      AssertTrue('LoadVkPostConfig v1.3.1 succeeds', LoadVkPostConfig(CfgFile, InSet));
      AssertFalse('ReloadOnShaderChange', InSet.ReloadOnShaderChange);
      AssertEquals('MenuKey', 'F10', InSet.MenuKey);
      AssertFalse('ScreenshotHdr', InSet.ScreenshotHdr);
      AssertEquals('ScreenshotHdrFormat', 'png', InSet.ScreenshotHdrFormat);
      AssertTrue('ScreenshotClipboard', InSet.ScreenshotClipboard);
      AssertEquals('ToggleButton', 'Back+RB', InSet.ToggleButton);
      AssertEquals('MenuButton', 'Back+LB', InSet.MenuButton);
      AssertEquals('TimingsButton', 'Back+RS', InSet.TimingsButton);
      AssertEquals('FpsLimit', 60, InSet.FpsLimit);
      AssertEquals('FpsLimitMethod', 'early', InSet.FpsLimitMethod);
      AssertEquals('MaxFrameLatency', 1, InSet.MaxFrameLatency);
      AssertEquals('Upscale', 'fsr', InSet.Upscale);
      AssertTrue('RenderScale', Abs(InSet.RenderScale - 0.67) < 0.02);
      AssertEquals('RenderResolution', '1280x720', InSet.RenderResolution);
      AssertTrue('UpscaleSharpness', Abs(InSet.UpscaleSharpness - 0.65) < 0.02);
      AssertEquals('FrameGeneration', 'adaptive', InSet.FrameGeneration);
      AssertEquals('FrameGenerationMax', 3, InSet.FrameGenerationMax);
      AssertEquals('RefreshRate', 144, InSet.RefreshRate);
      AssertTrue('BfiEnabled', InSet.BfiEnabled);
      AssertEquals('BfiFrames', 2, InSet.BfiFrames);
      AssertTrue('CrtBeamEnabled', InSet.CrtBeamEnabled);
      AssertEquals('CrtBeamFrames', 3, InSet.CrtBeamFrames);
      AssertTrue('CrtBeamGamma', Abs(InSet.CrtBeamGamma - 2.4) < 0.05);
      AssertEquals('Language', 'pt', InSet.Language);
      AssertFalse('CrashGuard', InSet.CrashGuard);
      AssertEquals('DesktopEffects', 'color:colorblind', InSet.DesktopEffects);
      AssertEquals('HdrScreenPeak', 1200, InSet.HdrScreenPeak);
      AssertEquals('HdrScreenPaperWhite', 250, InSet.HdrScreenPaperWhite);
      AssertEquals('ScreenProfile', '/tmp/monitor.icc', InSet.ScreenProfile);
      AssertFalse('ScreenProfileCurves', InSet.ScreenProfileCurves);
      AssertFalse('DepthCaptureLive', InSet.DepthCaptureLive);
      AssertTrue('NisEnabled', InSet.NisEnabled);
      AssertTrue('NisSharpness', Abs(InSet.NisSharpness - 0.72) < 0.02);
      AssertTrue('Cmaa2Enabled', InSet.Cmaa2Enabled);
      AssertEquals('Cmaa2Quality', 'ultra', InSet.Cmaa2Quality);
      AssertTrue('Cmaa2ExtraSharpness', InSet.Cmaa2ExtraSharpness);
      AssertTrue('TaaEnabled', InSet.TaaEnabled);
      AssertTrue('TaaBlend', Abs(InSet.TaaBlend - 0.78) < 0.02);
      AssertFalse('TaaMotionEstimation', InSet.TaaMotionEstimation);
      AssertTrue('TaaSharpen', Abs(InSet.TaaSharpen - 0.40) < 0.02);
      AssertTrue('DebandThreshold', Abs(InSet.DebandThreshold - 3.5) < 0.05);
      AssertTrue('DebandWeber', Abs(InSet.DebandWeber - 0.12) < 0.02);
      AssertTrue('ColorTint', Abs(InSet.ColorTint - (-0.25)) < 0.02);
      AssertTrue('ColorblindEnabled', InSet.ColorblindEnabled);
      AssertEquals('ColorblindType', 'tritanopia', InSet.ColorblindType);
      AssertEquals('ColorblindMode', 'simulate', InSet.ColorblindMode);
      AssertTrue('ColorblindStrength', Abs(InSet.ColorblindStrength - 0.60) < 0.02);
      AssertTrue('AutoHdrEnabled', InSet.AutoHdrEnabled);
      AssertEquals('AutoHdrPeakBrightness', 1200, InSet.AutoHdrPeakBrightness);
      AssertEquals('AutoHdrPaperWhite', 250, InSet.AutoHdrPaperWhite);
      AssertTrue('AutoHdrHighlights', Abs(InSet.AutoHdrHighlights - 3.50) < 0.05);
      AssertTrue('AutoHdrGamma', Abs(InSet.AutoHdrGamma - 2.4) < 0.05);
      AssertEquals('AutoHdrFormat', 'scrgb', InSet.AutoHdrFormat);
      AssertTrue('HdrTonemapEnabled', InSet.HdrTonemapEnabled);
      AssertEquals('HdrPeakBrightness', 1200, InSet.HdrPeakBrightness);
      AssertEquals('HdrGamePeak', 4000, InSet.HdrGamePeak);
      AssertTrue('HdrBlackLevel', Abs(InSet.HdrBlackLevel - 0.50) < 0.02);
      AssertTrue('HdrSaturation', Abs(InSet.HdrSaturation - 1.15) < 0.02);
      AssertTrue('HdrBrightness', Abs(InSet.HdrBrightness - 1.10) < 0.02);
      AssertEquals('LutInterpolation', 'trilinear', InSet.LutInterpolation);
      AssertFalse('LutDither', InSet.LutDither);
      AssertTrue('LutStrength', Abs(InSet.LutStrength - 0.75) < 0.02);
      AssertEquals('RetroarchShaderPath', '/opt/slang-shaders', InSet.RetroarchShaderPath);
      AssertEquals('RetroarchLibrary', '/usr/lib/librashader.so', InSet.RetroarchLibrary);
      AssertEquals('Loaded 1 .slangp preset', 1, InSet.ReshadeEffects.Count);
      AssertEquals('slangp preset entry', 'preset_crt = /opt/slang-shaders/crt/crt-royale.slangp', InSet.ReshadeEffects[0]);
    finally
      InSet.ReshadeEffects.Free;
      InSet.ReshadeUniforms.Free;
      InSet.PipelineEffects.Free;
    end;
  finally
    OutSet.ReshadeEffects.Free;
    OutSet.ReshadeUniforms.Free;
    OutSet.PipelineEffects.Free;
    if FileExists(CfgFile) then DeleteFile(CfgFile);
  end;
end;

procedure TVkBasaltLogicTests.TestSharedReShadeShadersAndVkBasaltSubdirs;
var
  TempRoot, SharedDir, ErrMsg, IncSearch, TexSearch: string;
  S: TVkBasaltSettings;
  Lines: TStringList;

  procedure Touch(const APath: string);
  var
    SL: TStringList;
  begin
    ForceDirectories(ExtractFileDir(APath));
    SL := TStringList.Create;
    try
      SL.Text := '// test';
      SL.SaveToFile(APath);
    finally
      SL.Free;
    end;
  end;

begin
  TempRoot := IncludeTrailingPathDelimiter(GetTempDir) + 'test_shared_shaders_vkbasalt';
  if DirectoryExists(TempRoot) then DeleteDirectory(TempRoot, False);
  try
    // 1. Subdirectory expansion in SaveVkBasaltConfig (no ** globs)
    Touch(TempRoot + '/reshade-shaders/Shaders/ReShade.fxh');
    Touch(TempRoot + '/reshade-shaders/Shaders/SweetFX/Vibrance.fx');
    Touch(TempRoot + '/reshade-shaders/Textures/LUTs/test.png');

    S := Default(TVkBasaltSettings);
    S.BasaltFolder := TempRoot;
    S.BasaltCfgFile := TempRoot + '/vkBasalt.conf';
    S.Version := '2.1';
    S.Channel := 'Test';
    S.ToggleKey := 'Home';
    S.CasPosition := 1;
    AssertTrue('SaveVkBasaltConfig succeeds', SaveVkBasaltConfig(S, ErrMsg));

    Lines := TStringList.Create;
    try
      Lines.LoadFromFile(S.BasaltCfgFile);
      IncSearch := BuildSubdirSearchPath(TempRoot + '/reshade-shaders/Shaders');
      TexSearch := BuildSubdirSearchPath(TempRoot + '/reshade-shaders/Textures');
      AssertTrue('Include path lists root Shaders', Pos(TempRoot + '/reshade-shaders/Shaders', IncSearch) > 0);
      AssertTrue('Include path lists SweetFX subdir', Pos(':' + TempRoot + '/reshade-shaders/Shaders/SweetFX', IncSearch) > 0);
      AssertTrue('Include path omits ** glob', Pos('**', IncSearch) = 0);
      AssertTrue('Texture path lists LUTs subdir', Pos(':' + TempRoot + '/reshade-shaders/Textures/LUTs', TexSearch) > 0);
      AssertTrue('vkBasalt.conf writes expanded reshadeIncludePath', Pos('reshadeIncludePath = ' + IncSearch, Lines.Text) > 0);
      AssertTrue('vkBasalt.conf writes expanded reshadeTexturePath', Pos('reshadeTexturePath = ' + TexSearch, Lines.Text) > 0);
    finally
      Lines.Free;
    end;

    // 2. AreSharedReShadeShadersInstalled checks all 5 packs + core headers
    SharedDir := IncludeTrailingPathDelimiter(GetReShadeShadersPath);
    if DirectoryExists(SharedDir) then DeleteDirectory(SharedDir, False);
    Touch(SharedDir + 'Shaders/ReShade.fxh');
    Touch(SharedDir + 'Shaders/ReShadeUI.fxh');
    AssertFalse('Not installed when only core headers exist', AreSharedReShadeShadersInstalled);

    Touch(SharedDir + 'Shaders/DisplayDepth.fx');
    Touch(SharedDir + 'Shaders/SweetFX/ASCII.fx');
    Touch(SharedDir + 'Shaders/qUINT_bloom.fx');
    Touch(SharedDir + 'Shaders/Depth_Cues.fx');
    Touch(SharedDir + 'Shaders/PD80_01B_RT_Correct_Color.fx');
    AssertTrue('Installed once all 5 pack check files exist', AreSharedReShadeShadersInstalled);
  finally
    if DirectoryExists(TempRoot) then DeleteDirectory(TempRoot, False);
    if (SharedDir <> '') and DirectoryExists(SharedDir) then DeleteDirectory(SharedDir, False);
  end;
end;

procedure TVkBasaltLogicTests.TestParseReshadeFxUniforms;
const
  SAMPLE_FX =
    'uniform float FrameTime < source = "frametime"; >;' + LineEnding +
    'uniform bool enable_weber <' + LineEnding +
    '  ui_label = "Weber ratio";' + LineEnding +
    '  ui_tooltip = "Weber analysis";' + LineEnding +
    '> = true;' + LineEnding +
    'uniform float t1 <' + LineEnding +
    '  ui_label = "Std dev threshold";' + LineEnding +
    '  ui_min = 0.0; ui_max = 0.5; ui_step = 0.001;' + LineEnding +
    '  ui_type = "slider";' + LineEnding +
    '> = 0.007;' + LineEnding +
    'uniform float3 VibranceRGBBalance <' + LineEnding +
    '  ui_label = "RGB Balance";' + LineEnding +
    '  ui_min = 0.0; ui_max = 10.0;' + LineEnding +
    '> = float3(1.0, 0.5, 2.0);' + LineEnding +
    'uniform int Mode <' + LineEnding +
    '  ui_type = "combo";' + LineEnding +
    '  ui_items = "Luma\0Chroma\0Both\0";' + LineEnding +
    '> = 1;' + LineEnding;
var
  Arr: TVkPostFxUniformArray;
begin
  Arr := ParseReshadeFxUniformsFromText(SAMPLE_FX);
  AssertEquals('Skips source=frametime, parses 4 editable uniforms', 4, Length(Arr));

  AssertEquals('bool key', 'enable_weber', Arr[0].Key);
  AssertTrue('bool kind', Arr[0].Kind = ufkBool);
  AssertEquals('bool label', 'Weber ratio', Arr[0].ULabel);
  AssertTrue('bool default true', Arr[0].DefaultBool);

  AssertEquals('float key', 't1', Arr[1].Key);
  AssertTrue('float kind', Arr[1].Kind = ufkFloat);
  AssertTrue('float max 0.5', Abs(Arr[1].MaxVal - 0.5) < 0.001);
  AssertTrue('float step 0.001', Abs(Arr[1].StepVal - 0.001) < 0.0001);
  AssertTrue('float def 0.007', Abs(Arr[1].DefaultFloat - 0.007) < 0.0001);

  AssertEquals('float3 key', 'VibranceRGBBalance', Arr[2].Key);
  AssertTrue('float3 kind', Arr[2].Kind = ufkFloat3);
  AssertTrue('float3 g=0.5', Abs(Arr[2].DefaultVec[1] - 0.5) < 0.001);
  AssertTrue('float3 b=2.0', Abs(Arr[2].DefaultVec[2] - 2.0) < 0.001);

  AssertEquals('combo key', 'Mode', Arr[3].Key);
  AssertTrue('combo kind', Arr[3].Kind = ufkCombo);
  AssertEquals('combo items count', 3, Length(Arr[3].ComboItems));
  AssertEquals('combo item 1', 'Chroma', Arr[3].ComboItems[1]);
  AssertEquals('combo default 1', 1, Arr[3].DefaultInt);

  Arr := ParseReshadeFxUniformsFromText('// no uniforms here');
  AssertEquals('Empty result when no uniforms', 0, Length(Arr));
end;

procedure TGpuNameExtractionTests.TestAmdGpuExtraction;
var
  InputStr: string;
begin
  InputStr := 'Advanced Micro Devices, Inc. [AMD/ATI] Navi 31 [Radeon RX 7900 XT/7900 XTX/7900 GRE/7900M] (rev c8)';
  AssertEquals('Extract AMD 7900', 'AMD Radeon RX 7900 XT/7900 XTX/7900 GRE/7900M', ExtractGpuMarketName(InputStr));

  InputStr := 'Advanced Micro Devices, Inc. [AMD/ATI] Cezanne [Radeon Vega Series / Radeon Vega Mobile Series] (rev c5)';
  AssertEquals('Extract AMD Vega', 'AMD Radeon Vega Series / Radeon Vega Mobile Series', ExtractGpuMarketName(InputStr));
end;

procedure TGpuNameExtractionTests.TestNvidiaGpuExtraction;
var
  InputStr: string;
begin
  InputStr := 'NVIDIA Corporation AD104 [GeForce RTX 4070] (rev a1)';
  AssertEquals('Extract NVIDIA RTX 4070', 'NVIDIA GeForce RTX 4070', ExtractGpuMarketName(InputStr));

  InputStr := 'NVIDIA Corporation GA106 [GeForce RTX 3060 Lite Hash Rate] (rev a1)';
  AssertEquals('Extract NVIDIA RTX 3060', 'NVIDIA GeForce RTX 3060 Lite Hash Rate', ExtractGpuMarketName(InputStr));
end;

procedure TGpuNameExtractionTests.TestIntelGpuExtraction;
var
  InputStr: string;
begin
  InputStr := 'Intel Corporation Raptor Lake-S GT1 [UHD Graphics 770] (rev 04)';
  AssertEquals('Extract Intel UHD 770', 'Intel UHD Graphics 770', ExtractGpuMarketName(InputStr));

  InputStr := 'Intel Corporation Iris Plus Graphics G7 (rev 07)';
  AssertEquals('Extract Intel Iris', 'Intel Iris Plus Graphics G7', ExtractGpuMarketName(InputStr));
end;

procedure TGpuNameExtractionTests.TestIntelArcExtraction;
var
  InputStr: string;
begin
  InputStr := 'Intel Corporation DG2 [Arc A770] (rev 08)';
  AssertEquals('Extract Intel Arc A770', 'Intel Arc A770', ExtractGpuMarketName(InputStr));
end;

procedure TGpuNameExtractionTests.TestSteamDeckCustomGpuExtraction;
var
  InputStr: string;
begin
  InputStr := 'Advanced Micro Devices, Inc. [AMD/ATI] VanGogh [AMD Custom GPU 0405] (rev c1)';
  AssertEquals('Extract Steam Deck APU', 'AMD Custom GPU 0405', ExtractGpuMarketName(InputStr));
end;

procedure TGpuNameExtractionTests.TestFullLspciPrefixHandling;
var
  InputStr: string;
begin
  InputStr := '03:00.0 VGA compatible controller: Advanced Micro Devices, Inc. [AMD/ATI] Navi 31 [Radeon RX 7900 XT/7900 XTX/7900 GRE/7900M] (rev c8)';
  AssertEquals('Handle full lspci line', 'AMD Radeon RX 7900 XT/7900 XTX/7900 GRE/7900M', ExtractGpuMarketName(InputStr));
end;

procedure TMangoHudGpuListTests.TestGpuListSinglePrimary;
var
  Settings: TMangoHudSettings;
  ErrMsg: string;
  Lines: TStringList;
  CfgPath: string;
begin
  FillChar(Settings, SizeOf(Settings), 0);
  Settings.Version := 'TEST';
  Settings.Channel := 'stable';
  Settings.PciDevIndex := 0;
  Settings.PciDevText := 'GPU 0: AMD Radeon RX 7900 XTX';
  CfgPath := IsolatedHome + '/.config/MangoHud/MangoHud_test0.conf';
  Settings.MangoHudCfgFile := CfgPath;

  AssertTrue('Save succeeds', SaveMangoHudConfigCore(Settings, nil, ErrMsg));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(CfgPath);
    AssertTrue('gpu_list=0 present', Lines.IndexOf('gpu_list=0') >= 0);
  finally
    Lines.Free;
  end;
end;

procedure TMangoHudGpuListTests.TestGpuListSingleSecondary;
var
  Settings: TMangoHudSettings;
  ErrMsg: string;
  Lines: TStringList;
  CfgPath: string;
begin
  FillChar(Settings, SizeOf(Settings), 0);
  Settings.Version := 'TEST';
  Settings.Channel := 'stable';
  Settings.PciDevIndex := 1;
  Settings.PciDevText := 'GPU 1: Intel UHD Graphics 770';
  CfgPath := IsolatedHome + '/.config/MangoHud/MangoHud_test1.conf';
  Settings.MangoHudCfgFile := CfgPath;

  AssertTrue('Save succeeds', SaveMangoHudConfigCore(Settings, nil, ErrMsg));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(CfgPath);
    AssertTrue('gpu_list=1 present', Lines.IndexOf('gpu_list=1') >= 0);
  finally
    Lines.Free;
  end;
end;

procedure TMangoHudGpuListTests.TestGpuListBothGpus;
var
  Settings: TMangoHudSettings;
  ErrMsg: string;
  Lines: TStringList;
  CfgPath: string;
begin
  FillChar(Settings, SizeOf(Settings), 0);
  Settings.Version := 'TEST';
  Settings.Channel := 'stable';
  Settings.PciDevIndex := 2;
  Settings.PciDevText := MANGO_PCIDEV_BOTH_GPUS;
  CfgPath := IsolatedHome + '/.config/MangoHud/MangoHud_testboth.conf';
  Settings.MangoHudCfgFile := CfgPath;

  AssertTrue('Save succeeds', SaveMangoHudConfigCore(Settings, nil, ErrMsg));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(CfgPath);
    AssertTrue('gpu_list=0,1 present', Lines.IndexOf('gpu_list=0,1') >= 0);
  finally
    Lines.Free;
  end;
end;

// Issue #499: the GPU picked in GOverlay must be written as its PCI address.
// gpu_list indexes follow MangoHud's render-node order, not lspci order.
procedure TMangoHudGpuListTests.TestPciDevWrittenForSelectedGpu;
var
  Settings: TMangoHudSettings;
  ErrMsg: string;
  Lines: TStringList;
  CfgPath: string;
  i: Integer;
begin
  FillChar(Settings, SizeOf(Settings), 0);
  Settings.Version := 'TEST';
  Settings.Channel := 'stable';
  Settings.PciDevIndex := 0;
  Settings.PciDevText := 'GPU 0: NVIDIA GeForce RTX 5060 Ti';
  Settings.PciDevAddr := '0000:01:00.0';
  CfgPath := IsolatedHome + '/.config/MangoHud/MangoHud_testpcidev.conf';
  Settings.MangoHudCfgFile := CfgPath;

  AssertTrue('Save succeeds', SaveMangoHudConfigCore(Settings, nil, ErrMsg));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(CfgPath);
    AssertTrue('pci_dev=0000:01:00.0 present', Lines.IndexOf('pci_dev=0000:01:00.0') >= 0);
    for i := 0 to Lines.Count - 1 do
      AssertFalse('no gpu_list index when the PCI address is known: ' + Lines[i],
        Pos('gpu_list=', Lines[i]) = 1);
  finally
    Lines.Free;
  end;
end;

procedure TMangoHudGpuListTests.TestBothGpusIgnoresPciDev;
var
  Settings: TMangoHudSettings;
  ErrMsg: string;
  Lines: TStringList;
  CfgPath: string;
  i: Integer;
begin
  FillChar(Settings, SizeOf(Settings), 0);
  Settings.Version := 'TEST';
  Settings.Channel := 'stable';
  Settings.PciDevIndex := 2;
  Settings.PciDevText := MANGO_PCIDEV_BOTH_GPUS;
  Settings.PciDevAddr := '';
  CfgPath := IsolatedHome + '/.config/MangoHud/MangoHud_testboth_pcidev.conf';
  Settings.MangoHudCfgFile := CfgPath;

  AssertTrue('Save succeeds', SaveMangoHudConfigCore(Settings, nil, ErrMsg));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(CfgPath);
    AssertTrue('gpu_list=0,1 present', Lines.IndexOf('gpu_list=0,1') >= 0);
    for i := 0 to Lines.Count - 1 do
      AssertFalse('no pci_dev with both GPUs: ' + Lines[i], Pos('pci_dev=', Lines[i]) = 1);
  finally
    Lines.Free;
  end;
end;

procedure TMangoHudGpuListTests.TestParseLspciGpuLine;
var
  Addr, Desc: string;
begin
  AssertTrue('lspci -D VGA line parsed', ParseLspciGpuLine(
    '0000:01:00.0 VGA compatible controller: NVIDIA Corporation GB206 [GeForce RTX 5060 Ti] (rev a1)', Addr, Desc));
  AssertEquals('address with domain', '0000:01:00.0', Addr);
  AssertEquals('description after the device class', 'NVIDIA Corporation GB206 [GeForce RTX 5060 Ti] (rev a1)', Desc);

  AssertTrue('line without domain parsed', ParseLspciGpuLine(
    '79:00.0 Display controller: Advanced Micro Devices, Inc. [AMD/ATI] Granite Ridge [Radeon 610M] (rev cb)', Addr, Desc));
  AssertEquals('domain 0000 added', '0000:79:00.0', Addr);
  AssertEquals('description of display controller', 'Advanced Micro Devices, Inc. [AMD/ATI] Granite Ridge [Radeon 610M] (rev cb)', Desc);

  AssertTrue('3D controller parsed', ParseLspciGpuLine('0001:c1:00.0 3D controller: NVIDIA Corporation GA107M', Addr, Desc));
  AssertEquals('non-zero domain kept', '0001:c1:00.0', Addr);

  AssertFalse('empty line rejected', ParseLspciGpuLine('', Addr, Desc));
  AssertFalse('line without address rejected', ParseLspciGpuLine('garbage', Addr, Desc));
end;

procedure TMangoHudGpuListTests.TestFindGpuIndexByPciAddr;
var
  Addrs: TStringList;
begin
  Addrs := TStringList.Create;
  try
    Addrs.Add('0000:01:00.0');
    Addrs.Add('0000:79:00.0');
    Addrs.Add('');  // "Use both GPUs" has no address
    AssertEquals('first GPU', 0, FindGpuIndexByPciAddr(Addrs, '0000:01:00.0'));
    AssertEquals('second GPU', 1, FindGpuIndexByPciAddr(Addrs, '0000:79:00.0'));
    AssertEquals('case-insensitive hex', 0, FindGpuIndexByPciAddr(Addrs, '0000:01:00.0 '));
    AssertEquals('address without domain', 1, FindGpuIndexByPciAddr(Addrs, '79:00.0'));
    AssertEquals('unknown address', -1, FindGpuIndexByPciAddr(Addrs, '0000:02:00.0'));
    AssertEquals('empty address', -1, FindGpuIndexByPciAddr(Addrs, ''));
    AssertEquals('nil list', -1, FindGpuIndexByPciAddr(nil, '0000:01:00.0'));
  finally
    Addrs.Free;
  end;
end;

procedure TClearConfigTests.TestPreserveNonEmptyBackups;
var
  BaseDir, GameDir, BackupDir: string;
  F: TextFile;
begin
  BaseDir := IsolatedHome + '/.local/share/goverlay_test_preserve';
  GameDir := BaseDir + '/gameconfig/Cyberpunk2077';
  BackupDir := GameDir + '/backups';

  ForceDirectories(BackupDir);
  ForceDirectories(BaseDir + '/bgmod');
  ForceDirectories(BaseDir + '/logs');

  // Create backup dll file
  AssignFile(F, BackupDir + '/amd_fidelityfx_dx12.dll');
  Rewrite(F);
  WriteLn(F, 'ORIGINAL_DLL_CONTENT');
  CloseFile(F);

  // Create config files inside game dir
  AssignFile(F, GameDir + '/MangoHud.conf');
  Rewrite(F);
  WriteLn(F, 'fps=1');
  CloseFile(F);

  AssignFile(F, GameDir + '/bgmod.conf');
  Rewrite(F);
  WriteLn(F, 'mod=1');
  CloseFile(F);

  // Create other root files
  AssignFile(F, BaseDir + '/bgmod/bgmod');
  Rewrite(F);
  WriteLn(F, 'BINARY');
  CloseFile(F);

  AssignFile(F, BaseDir + '/logs/app.log');
  Rewrite(F);
  WriteLn(F, 'LOG');
  CloseFile(F);

  AssertTrue('CleanDirectoryPreservingBackups succeeds', CleanDirectoryPreservingBackups(BaseDir));

  // Backup DLL and its path must still exist
  AssertTrue('Backup DLL preserved', FileExists(BackupDir + '/amd_fidelityfx_dx12.dll'));
  AssertTrue('Game directory preserved', DirectoryExists(GameDir));
  AssertTrue('Base directory preserved', DirectoryExists(BaseDir));

  // Config files and other non-backup folders must be deleted
  AssertFalse('MangoHud.conf deleted', FileExists(GameDir + '/MangoHud.conf'));
  AssertFalse('bgmod.conf deleted', FileExists(GameDir + '/bgmod.conf'));
  AssertFalse('bgmod dir removed', DirectoryExists(BaseDir + '/bgmod'));
  AssertFalse('logs dir removed', DirectoryExists(BaseDir + '/logs'));
end;

procedure TClearConfigTests.TestPruneEmptyBackupsAndDirectories;
var
  BaseDir, GameDir, BackupDir: string;
  F: TextFile;
begin
  BaseDir := IsolatedHome + '/.local/share/goverlay_test_empty';
  GameDir := BaseDir + '/gameconfig/DoomEternal';
  BackupDir := GameDir + '/backups';

  ForceDirectories(BackupDir); // Empty backups folder

  AssignFile(F, GameDir + '/MangoHud.conf');
  Rewrite(F);
  WriteLn(F, 'fps=1');
  CloseFile(F);

  AssertTrue('CleanDirectoryPreservingBackups succeeds', CleanDirectoryPreservingBackups(BaseDir));

  // Everything should be pruned since there are no non-empty backups
  AssertFalse('Empty backups folder removed', DirectoryExists(BackupDir));
  AssertFalse('Game folder removed', DirectoryExists(GameDir));
  AssertFalse('Base folder removed', DirectoryExists(BaseDir));
end;

procedure TClearConfigTests.TestRemovesDanglingSymlink;
var
  BaseDir, BgmodDir: string;
  F: TextFile;
begin
  BaseDir := IsolatedHome + '/.local/share/goverlay_test_dangling';
  BgmodDir := BaseDir + '/bgmod';
  ForceDirectories(BgmodDir);

  AssignFile(F, BgmodDir + '/bgmod');
  Rewrite(F);
  WriteLn(F, 'x');
  CloseFile(F);
  AssertEquals('fgmod symlink created', 0, fpSymlink(PChar('bgmod'), PChar(BgmodDir + '/fgmod')));

  AssertTrue('CleanDirectoryPreservingBackups succeeds with fgmod -> bgmod', CleanDirectoryPreservingBackups(BaseDir));
  AssertFalse('bgmod dir removed', DirectoryExists(BgmodDir));
  AssertFalse('base dir removed', DirectoryExists(BaseDir));
end;

procedure TClearConfigTests.TestRemovesValidAndDirectorySymlinks;
var
  BaseDir, RealDir, LinkDir: string;
  F: TextFile;
begin
  BaseDir := IsolatedHome + '/.local/share/goverlay_test_symlinks';
  LinkDir := BaseDir + '/cfg';
  RealDir := IsolatedHome + '/.local/share/goverlay_test_symlink_target';
  ForceDirectories(LinkDir);
  ForceDirectories(RealDir);

  AssignFile(F, RealDir + '/keep.txt');
  Rewrite(F);
  WriteLn(F, 'keep');
  CloseFile(F);

  AssertEquals('dir symlink created', 0, fpSymlink(PChar(RealDir), PChar(LinkDir + '/dirlink')));
  AssertEquals('file symlink created', 0, fpSymlink(PChar(RealDir + '/keep.txt'), PChar(LinkDir + '/filelink')));

  try
    AssertTrue('Clean succeeds with valid symlinks', CleanDirectoryPreservingBackups(BaseDir));
    AssertFalse('Base dir removed', DirectoryExists(BaseDir));
    AssertTrue('Symlink target dir untouched', DirectoryExists(RealDir));
    AssertTrue('Symlink target file untouched', FileExists(RealDir + '/keep.txt'));
  finally
    DeleteFile(RealDir + '/keep.txt');
    RemoveDir(RealDir);
  end;
end;

procedure TClearConfigTests.TestSymlinkDoesNotTouchTargetOrBackups;
var
  BaseDir, GameDir: string;
  F: TextFile;
begin
  BaseDir := IsolatedHome + '/.local/share/goverlay_test_symlink_backups';
  GameDir := BaseDir + '/gameconfig/Game';
  ForceDirectories(GameDir + '/backups');

  AssignFile(F, GameDir + '/backups/orig.dll');
  Rewrite(F);
  WriteLn(F, 'dll');
  CloseFile(F);
  AssertEquals('dangling symlink created', 0, fpSymlink(PChar('missing-target'), PChar(GameDir + '/fgmod')));

  AssertTrue('Clean succeeds', CleanDirectoryPreservingBackups(BaseDir));
  AssertTrue('Non-empty backups preserved', FileExists(GameDir + '/backups/orig.dll'));
  AssertEquals('dangling symlink removed', '', fpReadLink(GameDir + '/fgmod'));

  DeleteFile(GameDir + '/backups/orig.dll');
  CleanDirectoryPreservingBackups(BaseDir);
end;

procedure TClearConfigTests.TestMultipleGamesMixed;
var
  BaseDir, GameWithBackup, GameEmptyBackup, GameNoBackup: string;
  F: TextFile;
begin
  BaseDir := IsolatedHome + '/.local/share/goverlay_test_mixed';
  GameWithBackup := BaseDir + '/gameconfig/Game1';
  GameEmptyBackup := BaseDir + '/gameconfig/Game2';
  GameNoBackup := BaseDir + '/gameconfig/Game3';

  ForceDirectories(GameWithBackup + '/backups');
  ForceDirectories(GameEmptyBackup + '/backups');
  ForceDirectories(GameNoBackup);

  AssignFile(F, GameWithBackup + '/backups/nvngx.dll');
  Rewrite(F);
  WriteLn(F, 'DLL');
  CloseFile(F);

  AssignFile(F, GameWithBackup + '/bgmod.conf');
  Rewrite(F);
  WriteLn(F, 'CFG');
  CloseFile(F);

  AssignFile(F, GameEmptyBackup + '/bgmod.conf');
  Rewrite(F);
  WriteLn(F, 'CFG');
  CloseFile(F);

  AssignFile(F, GameNoBackup + '/bgmod.conf');
  Rewrite(F);
  WriteLn(F, 'CFG');
  CloseFile(F);

  AssertTrue('CleanDirectoryPreservingBackups succeeds', CleanDirectoryPreservingBackups(BaseDir));

  // Game1 backup is preserved, its config is deleted
  AssertTrue('Game1 backup DLL preserved', FileExists(GameWithBackup + '/backups/nvngx.dll'));
  AssertFalse('Game1 config deleted', FileExists(GameWithBackup + '/bgmod.conf'));

  // Game2 and Game3 are completely removed
  AssertFalse('Game2 removed', DirectoryExists(GameEmptyBackup));
  AssertFalse('Game3 removed', DirectoryExists(GameNoBackup));
end;

procedure TClearConfigTests.TestDefaultBgmodConfStartsClean;
var
  ConfPath: string;
  Ini: TIniFile;
  EnvKeys: TStringList;
begin
  ConfPath := 'bgmod.conf';
  if not FileExists(ConfPath) then
    ConfPath := '../../bgmod.conf';
  AssertTrue('bgmod.conf exists', FileExists(ConfPath));

  Ini := TIniFile.Create(ConfPath);
  EnvKeys := TStringList.Create;
  try
    AssertEquals('GOVERLAY_MANGOHUD defaults to 0', '0', Ini.ReadString('Config', 'GOVERLAY_MANGOHUD', '1'));
    AssertEquals('GOVERLAY_TWEAKS defaults to 0', '0', Ini.ReadString('Config', 'GOVERLAY_TWEAKS', '1'));
    Ini.ReadSection('Env', EnvKeys);
    AssertEquals('[Env] section is empty by default', 0, EnvKeys.Count);
  finally
    EnvKeys.Free;
    Ini.Free;
  end;
end;

procedure TClearConfigTests.TestCleanManagedExternalConfigs;
var
  CfgDir, MangoDir, BasaltDir, PostDir, SumiDir, LsfgDir, EnvDir: string;
  KeepFile: string;

  procedure Touch(const APath: string);
  var
    F: TextFile;
  begin
    ForceDirectories(ExtractFilePath(APath));
    AssignFile(F, APath);
    Rewrite(F);
    WriteLn(F, 'dummy');
    CloseFile(F);
  end;

begin
  CfgDir := IncludeTrailingPathDelimiter(IsolatedHome) + '.config';
  MangoDir := CfgDir + '/MangoHud';
  BasaltDir := CfgDir + '/vkBasalt';
  PostDir := CfgDir + '/vkPost';
  SumiDir := CfgDir + '/vkSumi';
  LsfgDir := CfgDir + '/lsfg-vk';
  EnvDir := CfgDir + '/environment.d';
  KeepFile := MangoDir + '/custom_keep.txt';

  Touch(MangoDir + '/MangoHud.conf');
  Touch(MangoDir + '/MangoHud.yml');
  Touch(KeepFile);
  Touch(BasaltDir + '/vkBasalt.conf');
  Touch(PostDir + '/vkPost.conf');
  Touch(SumiDir + '/vkSumi.conf');
  Touch(LsfgDir + '/conf.toml');
  Touch(EnvDir + '/mangohud.conf');

  CleanManagedExternalConfigs;

  AssertFalse('MangoHud.conf removed', FileExists(MangoDir + '/MangoHud.conf'));
  AssertFalse('MangoHud.yml removed', FileExists(MangoDir + '/MangoHud.yml'));
  AssertFalse('vkBasalt.conf removed', FileExists(BasaltDir + '/vkBasalt.conf'));
  AssertFalse('vkPost.conf removed', FileExists(PostDir + '/vkPost.conf'));
  AssertFalse('vkSumi.conf removed', FileExists(SumiDir + '/vkSumi.conf'));
  AssertFalse('lsfg-vk/conf.toml removed', FileExists(LsfgDir + '/conf.toml'));
  AssertFalse('environment.d/mangohud.conf removed', FileExists(EnvDir + '/mangohud.conf'));
  AssertTrue('Unrelated user file preserved', FileExists(KeepFile));
end;

procedure TClearConfigTests.TestUninstallRegistryCoversAllModules;
const
  EXPECTED: array[0..11] of string = (
    MODULE_MANGOHUD,
    MODULE_VKNEMU,
    MODULE_VKBASALT,
    MODULE_VKPOST,
    MODULE_RESHADE,
    MODULE_VKSUMI,
    MODULE_OPTISCALER,
    MODULE_DLSSENABLER,
    MODULE_HELIXSR,
    MODULE_LSFGVK,
    MODULE_MAKO,
    MODULE_AFMF
  );
var
  SL: TStringList;
  i: Integer;
begin
  SL := TStringList.Create;
  try
    GetRegisteredUninstallModules(SL);
    for i := Low(EXPECTED) to High(EXPECTED) do
      AssertTrue('Uninstall registry must include ' + EXPECTED[i], SL.IndexOf(EXPECTED[i]) >= 0);
  finally
    SL.Free;
  end;
end;

procedure TClearConfigTests.TestCollectModifiedGameTargetsAllSources;
var
  DataRoot, GameADir, GameBDir, GameDDir: string;
  KnownDirs: TStringList;
  Targets: TGameCleanupTargetArray;
  FoundA, FoundB, FoundC, FoundD: Boolean;
  i: Integer;

  procedure WriteTextFile(const APath, AContent: string);
  var
    F: TextFile;
  begin
    ForceDirectories(ExtractFilePath(APath));
    AssignFile(F, APath);
    Rewrite(F);
    Write(F, AContent);
    CloseFile(F);
  end;

begin
  DataRoot := IsolatedHome + '/.local/share/goverlay_discover_test';
  GameADir := IsolatedHome + '/games/GameA';
  GameBDir := IsolatedHome + '/games/GameB';
  GameDDir := IsolatedHome + '/games/GameD';
  ForceDirectories(GameADir);
  ForceDirectories(GameBDir);
  ForceDirectories(GameDDir);

  // Source 1: gameconfig/GameA/bgmod.conf
  WriteTextFile(DataRoot + '/gameconfig/GameA/bgmod.conf',
    '[Config]' + LineEnding + 'GAME_DIR=' + GameADir + LineEnding);
  // Source 2: state/GameB/runtime.cache
  WriteTextFile(DataRoot + '/state/GameB/runtime.cache',
    '[Cache]' + LineEnding + 'GAME_DIR=' + GameBDir + LineEnding);
  // Source 3: backups/GameC/orig.dll (no bgmod.conf or state)
  WriteTextFile(DataRoot + '/backups/GameC/orig.dll', 'DLL');
  // Source 4: global-profile known dir with OptiScaler.dll marker
  WriteTextFile(GameDDir + '/OptiScaler.dll', 'MZ');

  KnownDirs := TStringList.Create;
  try
    KnownDirs.Add(GameADir); // already known from source 1 (must deduplicate)
    KnownDirs.Add(GameDDir);
    Targets := CollectModifiedGameTargets(DataRoot, KnownDirs);

    AssertEquals('4 unique targets discovered', 4, Length(Targets));
    FoundA := False; FoundB := False; FoundC := False; FoundD := False;
    for i := 0 to High(Targets) do
    begin
      if SameText(Targets[i].GameKey, 'GameA') and (Targets[i].GameDir = GameADir) then FoundA := True;
      if SameText(Targets[i].GameKey, 'GameB') and (Targets[i].GameDir = GameBDir) then FoundB := True;
      if SameText(Targets[i].GameKey, 'GameC') and (Targets[i].BackupsDir <> '') then FoundC := True;
      if SameText(Targets[i].GameDir, GameDDir) then FoundD := True;
    end;
    AssertTrue('GameA discovered from bgmod.conf', FoundA);
    AssertTrue('GameB discovered from runtime.cache', FoundB);
    AssertTrue('GameC discovered from backups', FoundC);
    AssertTrue('GameD discovered from marker scan', FoundD);
  finally
    KnownDirs.Free;
  end;
end;

procedure TClearConfigTests.TestConditionalBackupPreservationAndDesktopIntact;
var
  BaseDir, KeepBackupDir, DropBackupDir, GOverlayDesktop, LsfgDesktop, VkPostCache: string;
  Preserved: TStringList;

  procedure Touch(const APath: string);
  var
    F: TextFile;
  begin
    ForceDirectories(ExtractFilePath(APath));
    AssignFile(F, APath);
    Rewrite(F);
    WriteLn(F, 'x');
    CloseFile(F);
  end;

begin
  BaseDir := IsolatedHome + '/.local/share/goverlay_cond_test';
  KeepBackupDir := BaseDir + '/backups/UnmountedGame';
  DropBackupDir := BaseDir + '/backups/RestoredGame';
  Touch(KeepBackupDir + '/orig.dll');
  Touch(DropBackupDir + '/orig.dll');
  Touch(BaseDir + '/goverlay.conf');

  Preserved := TStringList.Create;
  try
    Preserved.Add(KeepBackupDir);
    AssertTrue('CleanDirectoryWithPreservedBackups succeeds',
      CleanDirectoryWithPreservedBackups(BaseDir, Preserved));
  finally
    Preserved.Free;
  end;

  AssertTrue('Preserved backup intact', FileExists(KeepBackupDir + '/orig.dll'));
  AssertFalse('Resolved backup removed', DirectoryExists(DropBackupDir));
  AssertFalse('Config file removed', FileExists(BaseDir + '/goverlay.conf'));

  // Verify GOverlay's own .desktop stays intact while unsolicited tool desktop/cache are removed
  GOverlayDesktop := IsolatedHome + '/.local/share/applications/io.github.benjamimgois.goverlay.desktop';
  LsfgDesktop := IsolatedHome + '/.local/share/applications/lsfg-vk-ui.desktop';
  VkPostCache := IsolatedHome + '/.cache/vkPost/shader.bin';
  Touch(GOverlayDesktop);
  Touch(LsfgDesktop);
  Touch(VkPostCache);

  UninstallAllUserModules;
  CleanManagedExternalConfigs;

  AssertTrue('GOverlay desktop shortcut remains intact', FileExists(GOverlayDesktop));
  AssertFalse('lsfg-vk-ui.desktop removed', FileExists(LsfgDesktop));
  AssertFalse('~/.cache/vkPost removed', DirectoryExists(IsolatedHome + '/.cache/vkPost'));
end;

procedure TClearConfigTests.TestClearConfigPreservesSteamShortcutAssets;
var
  DataDir, WrapperPath, IconPath, ConfPath, NestedPath: string;
  Preserved: TStringList;

  procedure Touch(const APath: string);
  var
    F: TextFile;
  begin
    ForceDirectories(ExtractFilePath(APath));
    AssignFile(F, APath);
    Rewrite(F);
    WriteLn(F, 'x');
    CloseFile(F);
  end;

begin
  DataDir := IncludeTrailingPathDelimiter(IsolatedHome) + '.local/share/goverlay';
  WrapperPath := DataDir + '/goverlay-steam-launch.sh';
  IconPath := DataDir + '/goverlay.png';
  ConfPath := DataDir + '/goverlay.conf';
  NestedPath := DataDir + '/bgmod/bgmod';
  Touch(WrapperPath);
  Touch(IconPath);
  Touch(ConfPath);
  Touch(NestedPath);

  Preserved := TStringList.Create;
  try
    PreserveSteamShortcutAssets(Preserved);
    AssertTrue('Steam launch wrapper collected for preservation',
      Preserved.IndexOf(WrapperPath) >= 0);
    AssertTrue('Steam shortcut icon collected for preservation',
      Preserved.IndexOf(IconPath) >= 0);

    AssertTrue('Cleanup succeeds with preserved Steam assets',
      CleanDirectoryWithPreservedBackups(DataDir, Preserved));
    AssertTrue('Steam launch wrapper survives Clear Configuration',
      FileExists(WrapperPath));
    AssertTrue('Steam shortcut icon survives Clear Configuration',
      FileExists(IconPath));
    AssertFalse('goverlay.conf removed', FileExists(ConfPath));
    AssertFalse('bgmod payload removed', FileExists(NestedPath));
  finally
    if FileExists(WrapperPath) then DeleteFile(WrapperPath);
    if FileExists(IconPath) then DeleteFile(IconPath);
    if DirectoryExists(DataDir) then DeleteDirectory(DataDir, False);
    Preserved.Free;
  end;
end;

procedure TClearConfigTests.TestResolveGOverlayCleanupPathsIncludesXdgAndCache;
var
  SL: TStringList;
  OldCfg, OldData, OldCache: string;
  XdgCfg, XdgData, XdgCache: string;
begin
  OldCfg := GetEnvironmentVariable('XDG_CONFIG_HOME');
  OldData := GetEnvironmentVariable('XDG_DATA_HOME');
  OldCache := GetEnvironmentVariable('XDG_CACHE_HOME');
  XdgCfg := IsolatedHome + '/xdg_cfg';
  XdgData := IsolatedHome + '/xdg_data';
  XdgCache := IsolatedHome + '/xdg_cache';
  libc_setenv('XDG_CONFIG_HOME', PChar(XdgCfg), 1);
  libc_setenv('XDG_DATA_HOME', PChar(XdgData), 1);
  libc_setenv('XDG_CACHE_HOME', PChar(XdgCache), 1);

  SL := TStringList.Create;
  try
    ResolveGOverlayCleanupPaths(SL);
    AssertTrue('Contains XDG config dir', SL.IndexOf(XdgCfg + '/goverlay') >= 0);
    AssertTrue('Contains XDG data dir', SL.IndexOf(XdgData + '/goverlay') >= 0);
    AssertTrue('Contains XDG cache dir', SL.IndexOf(XdgCache + '/goverlay') >= 0);
    AssertTrue('Contains native cache dir', SL.IndexOf(IsolatedHome + '/.cache/goverlay') >= 0);
    AssertTrue('Contains Flatpak cache dir',
      SL.IndexOf(IsolatedHome + '/.var/app/io.github.benjamimgois.goverlay/cache/goverlay') >= 0);
  finally
    SL.Free;
    libc_setenv('XDG_CONFIG_HOME', PChar(OldCfg), 1);
    libc_setenv('XDG_DATA_HOME', PChar(OldData), 1);
    libc_setenv('XDG_CACHE_HOME', PChar(OldCache), 1);
  end;
end;

procedure TMakoLogicTests.TestMakoInstalledCheck;
var
  LayerDir, LayerFile: string;
begin
  LayerDir := IsolatedHome + '/.local/share/vulkan/implicit_layer.d';
  ForceDirectories(LayerDir);
  LayerFile := LayerDir + '/VkLayer_MAKO_render.json';
  FileClose(FileCreate(LayerFile));
  AssertTrue('IsMakoInstalled returns True when layer JSON exists', IsMakoInstalled);
  DeleteFile(LayerFile);
end;

procedure TMakoLogicTests.TestMakoVersionParsing;
var
  StateDir, StateFile: string;
  SL: TStringList;
begin
  StateDir := IsolatedHome + '/.local/share/mako-render';
  ForceDirectories(StateDir);
  StateFile := StateDir + '/active-renderer.json';
  SL := TStringList.Create;
  try
    SL.Add('{"version": "3.0.0", "prefix": "/home/test"}');
    SL.SaveToFile(StateFile);
  finally
    SL.Free;
  end;

  AssertEquals('Parsed version includes leading v', 'v3.0.0', GetMakoInstalledVersion);
  DeleteFile(StateFile);
end;

procedure TMakoLogicTests.TestMakoLibraryPathDetection;
var
  LibDir, LibFile: string;
begin
  LibDir := IsolatedHome + '/.local/lib';
  ForceDirectories(LibDir);
  LibFile := LibDir + '/libmako-render.so';
  FileClose(FileCreate(LibFile));
  AssertEquals('Detects user-space libmako-render.so', LibFile, GetMakoLibraryPath);
  DeleteFile(LibFile);
end;

procedure TMakoLogicTests.TestMakoV5LayoutAndSanitizerPreservation;
var
  V5LibDir, V5LibFile, LayerDir, LayerFile: string;
begin
  V5LibDir := IsolatedHome + '/.local/share/mako-render/lib';
  LayerDir := IsolatedHome + '/.local/share/vulkan/implicit_layer.d';
  ForceDirectories(V5LibDir);
  ForceDirectories(LayerDir);

  V5LibFile := V5LibDir + '/libmako-render.so';
  LayerFile := LayerDir + '/VkLayer_MAKO_render.json';
  FileClose(FileCreate(V5LibFile));
  FileClose(FileCreate(LayerFile));
  try
    AssertTrue('IsMakoInstalled detects v5 layout', IsMakoInstalled);
    AssertEquals('GetMakoLibraryPath detects ~/.local/share/mako-render/lib/libmako-render.so',
      V5LibFile, GetMakoLibraryPath);
    SanitizeImplicitVulkanLayers;
    AssertTrue('SanitizeImplicitVulkanLayers preserves VkLayer_MAKO_render.json for v5 layout',
      FileExists(LayerFile));
  finally
    if FileExists(LayerFile) then DeleteFile(LayerFile);
    if FileExists(V5LibFile) then DeleteFile(V5LibFile);
  end;
end;

procedure TMakoLogicTests.TestMakoV55DefaultsAndTomlRoundTrip;
var
  Cfg: TMakoConfig;
  TomlFile: string;
  SL: TStringList;
begin
  InitDefaultMakoConfig(Cfg);
  AssertEquals('Default scaling_method is mako', 'mako', Cfg.ScalingMethod);
  AssertEquals('Default frame_generation_model is mako-fg', 'mako-fg', Cfg.FrameGenModel);
  AssertEquals('Default lsfg_model is lsfg-3.1', 'lsfg-3.1', Cfg.LsfgModel);
  AssertEquals('Default mako_fg_mode is balanced', 'balanced', Cfg.MakoFgMode);
  AssertTrue('Default frame_generation_provisioned is True', Cfg.FrameGenProvisioned);
  AssertEquals('Default hdr_quality is performance', 'performance', Cfg.HdrQuality);
  AssertFalse('Default anti_lag is False', Cfg.AntiLag);
  AssertFalse('Default overlay is False', Cfg.Overlay);
  AssertEquals('Default overlay_opacity is 100', 100, Cfg.OverlayOpacity);

  TomlFile := IsolatedHome + '/mako_v55_roundtrip.toml';
  SL := TStringList.Create;
  try
    SL.Add('version = 2');
    SL.Add('[global]');
    SL.Add('allow_fp16 = false');
    SL.Add('[[profile]]');
    SL.Add('name = "Test"');
    SL.Add('frame_generation_provisioned = false');
    SL.Add('frame_generation_model = "lossless-scaling"');
    SL.Add('lsfg_model = "lsfg-4.0"');
    SL.Add('mako_fg_mode = "extra-performance"');
    SL.Add('hdr_quality = "quality"');
    SL.Add('anti_lag = true');
    SL.Add('mailbox_presentation_compatibility = true');
    SL.Add('swapchain_image_count_compatibility = true');
    SL.Add('overlay = true');
    SL.Add('overlay_style = "fps-only"');
    SL.Add('overlay_position = "bottom-right"');
    SL.Add('overlay_size = "large"');
    SL.Add('overlay_opacity = 5'); // should clamp to 10
    SL.SaveToFile(TomlFile);

    ParseMakoToml(TomlFile, Cfg);
    AssertFalse('allow_fp16 parsed from [global]', Cfg.AllowFp16);
    AssertFalse('frame_generation_provisioned parsed', Cfg.FrameGenProvisioned);
    AssertEquals('frame_generation_model parsed', 'lossless-scaling', Cfg.FrameGenModel);
    AssertEquals('lsfg_model parsed', 'lsfg-4.0', Cfg.LsfgModel);
    AssertEquals('mako_fg_mode parsed', 'extra-performance', Cfg.MakoFgMode);
    AssertEquals('hdr_quality parsed', 'quality', Cfg.HdrQuality);
    AssertTrue('anti_lag parsed', Cfg.AntiLag);
    AssertTrue('mailbox_presentation_compatibility parsed', Cfg.MailboxCompat);
    AssertTrue('swapchain_image_count_compatibility parsed', Cfg.SwapchainCompat);
    AssertTrue('overlay parsed', Cfg.Overlay);
    AssertEquals('overlay_style parsed', 'fps-only', Cfg.OverlayStyle);
    AssertEquals('overlay_position parsed', 'bottom-right', Cfg.OverlayPosition);
    AssertEquals('overlay_size parsed', 'large', Cfg.OverlaySize);
    AssertEquals('overlay_opacity clamped to 10', 10, Cfg.OverlayOpacity);
  finally
    SL.Free;
    if FileExists(TomlFile) then DeleteFile(TomlFile);
  end;
end;

procedure TMakoLogicTests.TestMakoRemoteVersionUrlResolution;
var
  Url, Ver: string;
begin
  Url := '';
  Ver := GetMakoLatestRemoteVersion(Url);
  if Ver <> '' then
  begin
    AssertTrue('Remote version is v3.x or higher', (Pos('3.', Ver) > 0) or (Pos('4.', Ver) > 0) or (Pos('5.', Ver) > 0));
    AssertTrue('Download URL targets native linux archive', Pos('-linux.tar.xz', Url) > 0);
    AssertFalse('Download URL strictly excludes flatpaks', Pos('flatpak', LowerCase(Url)) > 0);
  end;
end;

procedure TLsfgVkManifestTests.TestPatchLsfgVkManifest;
var
  DummyPath, Content: string;
  Lines: TStringList;
begin
  DummyPath := IncludeTrailingPathDelimiter(IsolatedHome) + 'lsfgvk_manifest_test.json';
  ForceDirectories(ExtractFileDir(DummyPath));

  Lines := TStringList.Create;
  try
    Lines.Add('{');
    Lines.Add('  "file_format_version": "1.0.0",');
    Lines.Add('  "layer": {');
    Lines.Add('    "name": "VK_LAYER_LSFGVK_frame_generation",');
    Lines.Add('    "disable_environment": {');
    Lines.Add('      "DISABLE_LSFGVK": "1"');
    Lines.Add('    }');
    Lines.Add('  }');
    Lines.Add('}');
    Lines.SaveToFile(DummyPath);
  finally
    Lines.Free;
  end;

  try
    AssertTrue('first patch modifies manifest', PatchLsfgVkManifest(DummyPath));

    Lines := TStringList.Create;
    try
      Lines.LoadFromFile(DummyPath);
      Content := Lines.Text;
    finally
      Lines.Free;
    end;

    AssertTrue('manifest contains enable_environment', Pos('"enable_environment"', Content) > 0);
    AssertTrue('manifest contains ENABLE_LSFGVK', Pos('"ENABLE_LSFGVK"', Content) > 0);
    AssertFalse('second patch is idempotent', PatchLsfgVkManifest(DummyPath));
  finally
    if FileExists(DummyPath) then DeleteFile(DummyPath);
  end;
end;

procedure TLsfgVkManifestTests.TestPatchLsfgVkManifestResolvesRelativeLibraryPath;
var
  DummyPath, LibDir, LibPath, Content: string;
  Lines: TStringList;
  FS: TFileStream;
begin
  LibDir := IncludeTrailingPathDelimiter(GetGOverlayDataPath) + 'layers/lsfgvk/';
  LibPath := LibDir + 'liblsfg-vk-layer.so';
  ForceDirectories(LibDir);
  FS := TFileStream.Create(LibPath, fmCreate);
  FS.Free;

  DummyPath := IncludeTrailingPathDelimiter(IsolatedHome) + 'lsfgvk_rel_manifest_test.json';
  Lines := TStringList.Create;
  try
    // Case 1: unpatched manifest with relative library_path
    Lines.Add('{');
    Lines.Add('  "file_format_version": "1.1.0",');
    Lines.Add('  "layer": {');
    Lines.Add('    "name": "VK_LAYER_LSFGVK_frame_generation",');
    Lines.Add('    "library_path": "../../../lib/liblsfg-vk-layer.so",');
    Lines.Add('    "disable_environment": {');
    Lines.Add('      "DISABLE_LSFGVK": "1"');
    Lines.Add('    }');
    Lines.Add('  }');
    Lines.Add('}');
    Lines.SaveToFile(DummyPath);

    AssertTrue('first patch resolves library_path and injects enable_environment', PatchLsfgVkManifest(DummyPath));
    Lines.LoadFromFile(DummyPath);
    Content := Lines.Text;
    AssertTrue('manifest contains enable_environment', Pos('"enable_environment"', Content) > 0);
    AssertTrue('manifest rewrites library_path to absolute mirrored .so',
      Pos('"library_path": "' + LibPath + '"', Content) > 0);
    AssertFalse('second patch is idempotent', PatchLsfgVkManifest(DummyPath));

    // Case 2: already-opt-in manifest with legacy relative library_path gets upgraded
    Lines.Clear;
    Lines.Add('{');
    Lines.Add('  "layer": {');
    Lines.Add('    "library_path": "../../../lib/liblsfg-vk-layer.so",');
    Lines.Add('    "enable_environment": { "ENABLE_LSFGVK": "1" },');
    Lines.Add('    "disable_environment": { "DISABLE_LSFGVK": "1" }');
    Lines.Add('  }');
    Lines.Add('}');
    Lines.SaveToFile(DummyPath);

    AssertTrue('upgrades relative library_path even when enable_environment already present',
      PatchLsfgVkManifest(DummyPath));
    Lines.LoadFromFile(DummyPath);
    AssertTrue('upgraded manifest contains absolute library_path',
      Pos('"library_path": "' + LibPath + '"', Lines.Text) > 0);
    AssertFalse('second upgrade pass is idempotent', PatchLsfgVkManifest(DummyPath));
  finally
    Lines.Free;
    if FileExists(DummyPath) then DeleteFile(DummyPath);
    if FileExists(LibPath) then DeleteFile(LibPath);
  end;
end;

procedure TLsfgVkManifestTests.TestGetLsfgVkInstalledVersionPassesEnableEnv;
var
  BinDir, CliPath, BackupPath, Ver: string;
  Script: TStringList;
begin
  BinDir := IncludeTrailingPathDelimiter(GetUserDir) + '.local/bin/';
  CliPath := BinDir + 'lsfg-vk-cli';
  BackupPath := CliPath + '.testbak';
  ForceDirectories(BinDir);
  if FileExists(CliPath) then
    RenameFile(CliPath, BackupPath);

  Script := TStringList.Create;
  try
    Script.Add('#!/bin/sh');
    Script.Add('echo "Installed lsfg-vk-cli version:   2.0.0"');
    Script.Add('if [ "$ENABLE_LSFGVK" = "1" ]; then');
    Script.Add('  echo "Installed lsfg-vk-layer version: 2.0.1"');
    Script.Add('else');
    Script.Add('  echo "Installed lsfg-vk-layer version: (unknown)"');
    Script.Add('fi');
    Script.SaveToFile(CliPath);
    fpChmod(CliPath, &755);

    Ver := GetLsfgVkInstalledVersion;
    AssertEquals('GetLsfgVkInstalledVersion passes ENABLE_LSFGVK=1 and reads layer version', '2.0.1', Ver);
  finally
    Script.Free;
    if FileExists(CliPath) then DeleteFile(CliPath);
    if FileExists(BackupPath) then RenameFile(BackupPath, CliPath);
  end;
end;

procedure TLsfgVkManifestTests.TestLsfgVkUserMirrorInstalledAndLibraryPath;
var
  LibDir, LibPath, XdgDir, JsonPath: string;
  FS: TFileStream;
  Lines: TStringList;
begin
  LibDir := IncludeTrailingPathDelimiter(GetGOverlayDataPath) + 'layers/lsfgvk/';
  LibPath := LibDir + 'liblsfg-vk-layer.so';
  XdgDir := GetUserVulkanImplicitDir;
  JsonPath := XdgDir + 'VkLayer_LSFGVK_frame_generation.json';

  if FileExists(LibPath) then DeleteFile(LibPath);
  if FileExists(JsonPath) then DeleteFile(JsonPath);

  try
    AssertFalse('mirror is not installed when files are absent', IsLsfgVkUserMirrorInstalled);

    ForceDirectories(LibDir);
    FS := TFileStream.Create(LibPath, fmCreate);
    FS.Free;
    AssertFalse('mirror requires both .so and manifest json', IsLsfgVkUserMirrorInstalled);

    ForceDirectories(XdgDir);
    Lines := TStringList.Create;
    try
      Lines.Add('{');
      Lines.Add('  "layer": {');
      Lines.Add('    "name": "VK_LAYER_LSFGVK_frame_generation",');
      Lines.Add('    "library_path": "' + LibPath + '",');
      Lines.Add('    "enable_environment": { "ENABLE_LSFGVK": "1" },');
      Lines.Add('    "disable_environment": { "DISABLE_LSFGVK": "1" }');
      Lines.Add('  }');
      Lines.Add('}');
      Lines.SaveToFile(JsonPath);
    finally
      Lines.Free;
    end;

    AssertTrue('mirror is installed when both .so and XDG manifest exist', IsLsfgVkUserMirrorInstalled);
    AssertTrue('IsLsfgVkInstalled returns true for XDG mirror', IsLsfgVkInstalled);
    AssertEquals('GetLsfgVkLibraryPath prefers mirrored library', LibPath, GetLsfgVkLibraryPath);
  finally
    if FileExists(JsonPath) then DeleteFile(JsonPath);
    if FileExists(LibPath) then DeleteFile(LibPath);
  end;
end;

procedure TLsfgVkManifestTests.TestGetLsfgVkInstalledVersionMirroredCliAndXdgJsonFallback;
var
  CliDir, CliPath, XdgDir, JsonPath, Ver: string;
  Script, JsonLines: TStringList;
begin
  CliDir := IncludeTrailingPathDelimiter(GetGOverlayDataPath) + 'layers/lsfgvk/';
  CliPath := CliDir + 'lsfg-vk-cli';
  XdgDir := GetUserVulkanImplicitDir;
  JsonPath := XdgDir + 'VkLayer_LSFGVK_frame_generation.json';

  ForceDirectories(CliDir);
  ForceDirectories(XdgDir);

  Script := TStringList.Create;
  JsonLines := TStringList.Create;
  try
    // 1. Mirrored lsfg-vk-cli in layers/lsfgvk/ is used first
    Script.Add('#!/bin/sh');
    Script.Add('if [ "$ENABLE_LSFGVK" = "1" ]; then');
    Script.Add('  echo "Installed lsfg-vk-layer version: 2.0.5"');
    Script.Add('fi');
    Script.SaveToFile(CliPath);
    fpChmod(CliPath, &755);

    Ver := GetLsfgVkInstalledVersion;
    AssertEquals('reads version from mirrored lsfg-vk-cli', '2.0.5', Ver);

    // 2. When CLI yields nothing, falls back to XDG_DATA_HOME manifest implementation_version
    Script.Clear;
    Script.Add('#!/bin/sh');
    Script.Add('exit 0');
    Script.SaveToFile(CliPath);
    fpChmod(CliPath, &755);

    JsonLines.Add('{');
    JsonLines.Add('  "layer": {');
    JsonLines.Add('    "implementation_version": "2",');
    JsonLines.Add('    "enable_environment": { "ENABLE_LSFGVK": "1" },');
    JsonLines.Add('    "disable_environment": { "DISABLE_LSFGVK": "1" }');
    JsonLines.Add('  }');
    JsonLines.Add('}');
    JsonLines.SaveToFile(JsonPath);

    Ver := GetLsfgVkInstalledVersion;
    AssertEquals('falls back to XDG manifest implementation_version', '2.0.0', Ver);
  finally
    Script.Free;
    JsonLines.Free;
    if FileExists(CliPath) then DeleteFile(CliPath);
    if FileExists(JsonPath) then DeleteFile(JsonPath);
  end;
end;

function GetBgmodBinaryPath: string;
var
  Proc: TProcess;
  SourceDir, CompileTarget: string;

  function ExistingBinaryPath: string;
  begin
    if FileExists('./bgmod') then
      Result := './bgmod'
    else if FileExists('../../bgmod') then
      Result := '../../bgmod'
    else if FileExists('data/bgmod/bgmod') then
      Result := 'data/bgmod/bgmod'
    else if FileExists('../../data/bgmod/bgmod') then
      Result := '../../data/bgmod/bgmod'
    else
      Result := '';
  end;
begin
  Result := ExistingBinaryPath;
  if Result <> '' then
    Exit;

  if FileExists('bgmod.lpr') then
  begin
    SourceDir := '.';
    CompileTarget := 'bgmod.lpr';
  end
  else if FileExists('../../bgmod.lpr') then
  begin
    SourceDir := '../..';
    CompileTarget := 'bgmod.lpr';
  end
  else
  begin
    SourceDir := '';
    CompileTarget := '';
  end;

  if SourceDir <> '' then
  begin
    Proc := TProcess.Create(nil);
    try
      Proc.Executable := FindTestHelperExecutable('fpc');
      Proc.CurrentDirectory := SourceDir;
      Proc.Parameters.Add('-O3');
      Proc.Parameters.Add(CompileTarget);
      Proc.Options := [poWaitOnExit];
      Proc.Execute;
    finally
      Proc.Free;
    end;

    Result := ExistingBinaryPath;
    if Result <> '' then
      Exit;
  end;

  Result := FindTestHelperExecutable('bgmod');
end;

procedure TBgmodSupervisorTests.EnsureBgmodBinary;
var
  BinPath: string;
begin
  BinPath := GetBgmodBinaryPath;
  if not FileExists(BinPath) then
    Fail('bgmod binary not found at "' + BinPath + '". Please compile with "fpc -O3 bgmod.lpr" or run "make test-logic".');
end;

procedure TBgmodSupervisorTests.TestSupervisorExitCodeTrue;
var
  Proc: TProcess;
begin
  EnsureBgmodBinary;
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := GetBgmodBinaryPath;
    Proc.Parameters.Add(FindTestHelperExecutable('true'));
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    AssertEquals('bgmod true should return exit code 0', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;
end;

procedure TBgmodSupervisorTests.TestSupervisorExitCodeFalse;
var
  Proc: TProcess;
begin
  EnsureBgmodBinary;
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := GetBgmodBinaryPath;
    Proc.Parameters.Add(FindTestHelperExecutable('false'));
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    AssertEquals('bgmod false should return exit code 1', 1, Proc.ExitStatus);
  finally
    Proc.Free;
  end;
end;

procedure TBgmodSupervisorTests.TestSupervisorStderrClosure;
var
  Proc: TProcess;
begin
  EnsureBgmodBinary;
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := GetBgmodBinaryPath;
    Proc.Parameters.Add(FindTestHelperExecutable('sh'));
    Proc.Parameters.Add('-c');
    Proc.Parameters.Add('echo "testing stderr output" >&2; exit 0');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    AssertEquals('bgmod running command with stderr output should return exit code 0 without hanging', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;
end;

function setenv(name: PChar; value: PChar; overwrite: Integer): Integer; cdecl; external 'c' name 'setenv';

procedure TBgmodSupervisorTests.TestBgmodLaunchSplashGameTitleAndReShade;
var
  Proc: TProcess;
  TestGameDir, MockSplashFile, OutFile: string;
  F: TextFile;
  Lines: TStringList;
  Content: string;
  WaitCount, EnvIndex: Integer;
begin
  EnsureBgmodBinary;
  TestGameDir := IsolatedHome + '/.local/share/goverlay/gameconfig/Control Ultimate Edition';
  ForceDirectories(TestGameDir);

  // Copy bgmod binary to TestGameDir
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  // Create mock bgmod-splash in TestGameDir that writes its arguments to a file
  MockSplashFile := TestGameDir + '/bgmod-splash';
  OutFile := TestGameDir + '/splash_args.txt';
  if FileExists(OutFile) then DeleteFile(OutFile);

  AssignFile(F, MockSplashFile);
  Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'echo "$*" > "' + OutFile + '"');
  CloseFile(F);
  fpChmod(PChar(MockSplashFile), &755);

  // Write bgmod.conf with ReShade enabled and envvars including VKSUMI_CONFIG_FILE
  AssignFile(F, TestGameDir + '/bgmod.conf');
  Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'GOVERLAY_RESHADE=1');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=1');
  WriteLn(F, '[Env]');
  WriteLn(F, 'MANGOHUD_CONFIGFILE=' + TestGameDir + '/MangoHud.conf');
  WriteLn(F, 'VKSUMI_CONFIG_FILE=' + TestGameDir + '/vkSumi.conf');
  CloseFile(F);

  // Run bgmod true
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameDir + '/bgmod';
    Proc.Parameters.Add(FindTestHelperExecutable('true'));
    Proc.Options := [poWaitOnExit];
    for EnvIndex := 1 to GetEnvironmentVariableCount do
      Proc.Environment.Add(GetEnvironmentString(EnvIndex));
    // Ensure DISPLAY is set so SpawnLaunchSplashAsync does not exit early
    if (GetEnvironmentVariable('DISPLAY') = '') and (GetEnvironmentVariable('WAYLAND_DISPLAY') = '') then
      Proc.Environment.Add('DISPLAY=:99');
    Proc.Execute;
    AssertEquals('bgmod should return 0', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  // Wait for background grandchild to write args file (up to 3 seconds)
  WaitCount := 0;
  while not FileExists(OutFile) and (WaitCount < 30) do
  begin
    Sleep(100);
    Inc(WaitCount);
  end;

  AssertTrue('Mock splash args file should exist', FileExists(OutFile));

  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(OutFile);
    Content := Lines.Text;

    AssertTrue('Splash args must include game title Control Ultimate Edition',
      Pos('--game=Control Ultimate Edition', Content) > 0);
    AssertFalse('Splash args must not be corrupted by VKSUMI_CONFIG_FILE',
      Pos('--game=VKSUMI_CONFIG_FILE', Content) > 0);
    AssertTrue('Splash args must include ReShade item',
      Pos('--item=ReShade', Content) > 0);
  finally
    Lines.Free;
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodLaunchSplashFrameInterpolationLabels;
const
  METHODS: array[0..2] of string = ('mako', 'lsfg', 'afmf');
  LABELS: array[0..2] of string = (
    'Frame interpolation (Mako)',
    'Frame interpolation (lsfg-vk)',
    'Frame interpolation (AFMF)'
  );
var
  Proc: TProcess;
  TestGameDir, MockSplashFile, OutFile, Content: string;
  F: TextFile;
  Lines: TStringList;
  i, WaitCount, EnvIndex: Integer;
begin
  EnsureBgmodBinary;
  TestGameDir := IsolatedHome + '/.local/share/goverlay/gameconfig/Frame Interp Splash';
  ForceDirectories(TestGameDir);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  MockSplashFile := TestGameDir + '/bgmod-splash';
  OutFile := TestGameDir + '/splash_args.txt';
  AssignFile(F, MockSplashFile);
  Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'echo "$*" > "' + OutFile + '"');
  CloseFile(F);
  fpChmod(PChar(MockSplashFile), &755);

  for i := Low(METHODS) to High(METHODS) do
  begin
    AssignFile(F, TestGameDir + '/bgmod.conf');
    Rewrite(F);
    WriteLn(F, '[Config]');
    WriteLn(F, 'GOVERLAY_LOSSLESS=1');
    WriteLn(F, 'INTERPOLATION_METHOD=' + METHODS[i]);
    WriteLn(F, 'SHOW_LAUNCH_SPLASH=1');
    CloseFile(F);

    if FileExists(OutFile) then DeleteFile(OutFile);
    Proc := TProcess.Create(nil);
    try
      Proc.Executable := TestGameDir + '/bgmod';
      Proc.Parameters.Add(FindTestHelperExecutable('true'));
      Proc.Options := [poWaitOnExit];
      for EnvIndex := 1 to GetEnvironmentVariableCount do
        Proc.Environment.Add(GetEnvironmentString(EnvIndex));
      if (GetEnvironmentVariable('DISPLAY') = '') and (GetEnvironmentVariable('WAYLAND_DISPLAY') = '') then
        Proc.Environment.Add('DISPLAY=:99');
      Proc.Execute;
      AssertEquals('bgmod should return 0 for ' + METHODS[i], 0, Proc.ExitStatus);
    finally
      Proc.Free;
    end;

    WaitCount := 0;
    while not FileExists(OutFile) and (WaitCount < 30) do
    begin
      Sleep(100);
      Inc(WaitCount);
    end;
    AssertTrue('Mock splash args file should exist for ' + METHODS[i], FileExists(OutFile));

    Lines := TStringList.Create;
    try
      Lines.LoadFromFile(OutFile);
      Content := Lines.Text;
      AssertTrue('Splash must show ' + LABELS[i],
        Pos('--item=' + LABELS[i], Content) > 0);
      AssertFalse('Splash must not show the Lossless Scaling name for ' + METHODS[i],
        Pos('--item=Lossless Scaling', Content) > 0);
    finally
      Lines.Free;
    end;
  end;
end;


procedure TBgmodSupervisorTests.TestBgmodLaunchSplashGlobalFallbackAndPerGameOverride;
var
  BaseDir, TestGameDir, GlobalDir, MockSplashFile, OutFile: string;
  F: TextFile;

  procedure WriteIni(const APath, AContent: string);
  var
    TF: TextFile;
  begin
    AssignFile(TF, APath);
    Rewrite(TF);
    Write(TF, AContent);
    CloseFile(TF);
  end;

  procedure RunBgmodOnce;
  var
    Proc: TProcess;
    EnvIndex: Integer;
  begin
    Proc := TProcess.Create(nil);
    try
      Proc.Executable := TestGameDir + '/bgmod';
      Proc.Parameters.Add(FindTestHelperExecutable('true'));
      Proc.Options := [poWaitOnExit];
      for EnvIndex := 1 to GetEnvironmentVariableCount do
        Proc.Environment.Add(GetEnvironmentString(EnvIndex));
      if (GetEnvironmentVariable('DISPLAY') = '') and (GetEnvironmentVariable('WAYLAND_DISPLAY') = '') then
        Proc.Environment.Add('DISPLAY=:99');
      Proc.Execute;
      AssertEquals('bgmod should return 0', 0, Proc.ExitStatus);
    finally
      Proc.Free;
    end;
  end;

var
  Proc: TProcess;
  WaitCount: Integer;
begin
  EnsureBgmodBinary;
  BaseDir := IsolatedHome + '/splash_fallback_test';
  TestGameDir := BaseDir + '/gameconfig/FallbackGame';
  GlobalDir := BaseDir + '/gameconfig/global';
  ForceDirectories(TestGameDir);
  ForceDirectories(GlobalDir);

  try
    // Copy bgmod binary to TestGameDir
    Proc := TProcess.Create(nil);
    try
      Proc.Executable := FindTestHelperExecutable('cp');
      Proc.Parameters.Add('-f');
      Proc.Parameters.Add(GetBgmodBinaryPath);
      Proc.Parameters.Add(TestGameDir + '/bgmod');
      Proc.Options := [poWaitOnExit];
      Proc.Execute;
      fpChmod(PChar(TestGameDir + '/bgmod'), &755);
    finally
      Proc.Free;
    end;

    // Create mock bgmod-splash in TestGameDir that writes a marker file
    MockSplashFile := TestGameDir + '/bgmod-splash';
    OutFile := TestGameDir + '/splash_spawned.txt';
    AssignFile(F, MockSplashFile);
    Rewrite(F);
    WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
    WriteLn(F, 'echo "spawned" > "' + OutFile + '"');
    CloseFile(F);
    fpChmod(PChar(MockSplashFile), &755);

    // Case 1: Global has SHOW_LAUNCH_SPLASH=0, per-game omits SHOW_LAUNCH_SPLASH -> fallback to 0 (no splash)
    if FileExists(OutFile) then DeleteFile(OutFile);
    WriteIni(GlobalDir + '/bgmod.conf',
      '[Config]' + LineEnding +
      'SHOW_LAUNCH_SPLASH=0' + LineEnding);
    WriteIni(TestGameDir + '/bgmod.conf',
      '[Config]' + LineEnding +
      'GOVERLAY_MANGOHUD=1' + LineEnding);
    RunBgmodOnce;
    Sleep(500);
    AssertFalse('Splash must not spawn when per-game omits SHOW_LAUNCH_SPLASH and global is 0', FileExists(OutFile));

    // Case 2: Global has SHOW_LAUNCH_SPLASH=0, per-game explicitly sets SHOW_LAUNCH_SPLASH=1 -> override honored
    if FileExists(OutFile) then DeleteFile(OutFile);
    WriteIni(TestGameDir + '/bgmod.conf',
      '[Config]' + LineEnding +
      'GOVERLAY_MANGOHUD=1' + LineEnding +
      'SHOW_LAUNCH_SPLASH=1' + LineEnding);
    RunBgmodOnce;
    WaitCount := 0;
    while not FileExists(OutFile) and (WaitCount < 30) do
    begin
      Sleep(100);
      Inc(WaitCount);
    end;
    AssertTrue('Splash must spawn when per-game explicitly overrides SHOW_LAUNCH_SPLASH=1', FileExists(OutFile));

    // Case 3: Global has SHOW_LAUNCH_SPLASH=1, per-game explicitly sets SHOW_LAUNCH_SPLASH=0 -> override honored
    if FileExists(OutFile) then DeleteFile(OutFile);
    WriteIni(GlobalDir + '/bgmod.conf',
      '[Config]' + LineEnding +
      'SHOW_LAUNCH_SPLASH=1' + LineEnding);
    WriteIni(TestGameDir + '/bgmod.conf',
      '[Config]' + LineEnding +
      'GOVERLAY_MANGOHUD=1' + LineEnding +
      'SHOW_LAUNCH_SPLASH=0' + LineEnding);
    RunBgmodOnce;
    Sleep(500);
    AssertFalse('Splash must not spawn when per-game explicitly overrides SHOW_LAUNCH_SPLASH=0', FileExists(OutFile));
  finally
    if DirectoryExists(BaseDir) then
      DeleteDirectory(BaseDir, False);
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodInjectsLaunchArguments;
var
  Proc: TProcess;
  TestGameDir, MockGameFile, OutFile: string;
  F: TextFile;
  Lines: TStringList;
  Content: string;
begin
  EnsureBgmodBinary;
  TestGameDir := IsolatedHome + '/.local/share/goverlay/gameconfig/ArgsTestGame';
  ForceDirectories(TestGameDir);

  // Copy bgmod binary to TestGameDir
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  // Create mock game runner script in TestGameDir that writes each received argument on a new line
  MockGameFile := TestGameDir + '/mockgame.sh';
  OutFile := TestGameDir + '/received_args.txt';
  if FileExists(OutFile) then DeleteFile(OutFile);

  AssignFile(F, MockGameFile);
  Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'for arg in "$@"; do echo "$arg" >> "' + OutFile + '"; done');
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(MockGameFile), &755);

  // Write bgmod.conf with [Args] containing active, multi-word, and disabled arguments
  AssignFile(F, TestGameDir + '/bgmod.conf');
  Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
  WriteLn(F, '[Args]');
  WriteLn(F, '-novid=1');
  WriteLn(F, '+fps_max 0=1');
  WriteLn(F, '-dx12=1');
  WriteLn(F, '-disabled_arg=0');
  CloseFile(F);

  // Run bgmod with MockGameFile and an existing command-line argument
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameDir + '/bgmod';
    Proc.Parameters.Add(MockGameFile);
    Proc.Parameters.Add('--existing-steam-flag');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    AssertEquals('bgmod should return exit status 0', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  // Verify that arguments were properly injected and tokenized
  AssertTrue('received_args.txt should be created', FileExists(OutFile));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(OutFile);
    Content := Lines.Text;

    AssertTrue('Should contain -novid', Pos('-novid', Content) > 0);
    AssertTrue('Should contain +fps_max token', Pos('+fps_max', Content) > 0);
    AssertTrue('Should contain 0 token from +fps_max 0', Pos(#10'0'#10, #10 + Content) > 0);
    AssertTrue('Should contain -dx12', Pos('-dx12', Content) > 0);
    AssertTrue('Should contain --existing-steam-flag', Pos('--existing-steam-flag', Content) > 0);
    AssertFalse('Should not contain disabled argument', Pos('-disabled_arg', Content) > 0);

    // Verify ordering: injected arguments appear before --existing-steam-flag
    AssertTrue('Injected arguments appear before existing parameter',
               Pos('-novid', Content) < Pos('--existing-steam-flag', Content));
  finally
    Lines.Free;
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodProtonArgsInjection;
var
  Proc: TProcess;
  TestGameDir, MockRunner, MockExe, OutFile: string;
  F: TextFile;
  Lines: TStringList;
  Content: string;
begin
  EnsureBgmodBinary;
  TestGameDir := IsolatedHome + '/.local/share/goverlay/gameconfig/ProtonArgsTestGame';
  ForceDirectories(TestGameDir);

  // Copy bgmod binary to TestGameDir
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  // Create mock runner script (simulating umu-run or proton wrapper)
  MockRunner := TestGameDir + '/mock_runner.sh';
  OutFile := TestGameDir + '/received_args.txt';
  if FileExists(OutFile) then DeleteFile(OutFile);

  AssignFile(F, MockRunner);
  Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'for arg in "$@"; do echo "$arg" >> "' + OutFile + '"; done');
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(MockRunner), &755);

  MockExe := TestGameDir + '/game.exe';

  // Write bgmod.conf with [Args] containing custom launch arguments (including key-value with '=')
  AssignFile(F, TestGameDir + '/bgmod.conf');
  Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
  WriteLn(F, '[Args]');
  WriteLn(F, '-NoLauncher=1');
  WriteLn(F, '-FPS=144=1');
  CloseFile(F);

  // Run bgmod with:
  // 1. MockRunner (the wrapper, e.g. umu-run)
  // 2. --runner-opt=dummy.exe (flag starting with '-' ending in .exe: must NOT be treated as executable)
  // 3. MockExe (game.exe: actual target executable)
  // 4. -epicapp=Dodo (trailing game argument)
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameDir + '/bgmod';
    Proc.Parameters.Add(MockRunner);
    Proc.Parameters.Add('--runner-opt=dummy.exe');
    Proc.Parameters.Add(MockExe);
    Proc.Parameters.Add('-epicapp=Dodo');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    AssertEquals('bgmod should return exit status 0', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  // Verify that arguments were injected after game.exe and before game options
  AssertTrue('received_args.txt should be created', FileExists(OutFile));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(OutFile);
    Content := Lines.Text;

    AssertTrue('Runner should receive --runner-opt=dummy.exe', Pos('--runner-opt=dummy.exe', Content) > 0);
    AssertTrue('Runner should receive MockExe', Pos(MockExe, Content) > 0);
    AssertTrue('Runner should receive injected -NoLauncher', Pos('-NoLauncher', Content) > 0);
    AssertTrue('Runner should receive injected -FPS=144', Pos('-FPS=144', Content) > 0);
    AssertTrue('Runner should receive trailing -epicapp=Dodo', Pos('-epicapp=Dodo', Content) > 0);

    // Verify ordering: runner opt < game.exe < injected args < trailing game args
    AssertTrue('Runner opt comes before game.exe',
               Pos('--runner-opt=dummy.exe', Content) < Pos(MockExe, Content));
    AssertTrue('Injected arguments appear AFTER game.exe',
               Pos(MockExe, Content) < Pos('-NoLauncher', Content));
    AssertTrue('Injected arguments appear BEFORE trailing game argument',
               Pos('-FPS=144', Content) < Pos('-epicapp=Dodo', Content));
  finally
    Lines.Free;
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodNativeLinuxResolution;
var
  Proc: TProcess;
  TestGameDir, MockBinDir, MockExe, ConfFile, TomlFile, LogFile, Content, DummySrc: string;
  F: TextFile;
  Lines: TStringList;
  Ini: TIniFile;
begin
  EnsureBgmodBinary;
  TestGameDir := IsolatedHome + '/.local/share/goverlay/gameconfig/EuroTruckNativeTest';
  MockBinDir := IsolatedHome + '/games/ets2/bin/linux_x64';
  ForceDirectories(TestGameDir);
  ForceDirectories(MockBinDir);

  // Copy bgmod binary to TestGameDir
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  // Create mock native Linux executable with a valid ELF binary (compile a dummy)
  MockExe := MockBinDir + '/eurotrucks2';
  DummySrc := IsolatedHome + '/dummy_game.pas';
  AssignFile(F, DummySrc);
  Rewrite(F);
  WriteLn(F, 'program DummyGame; begin Halt(0); end.');
  CloseFile(F);
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('fpc');
    Proc.Parameters.Add(DummySrc);
    Proc.Parameters.Add('-O3');
    Proc.Parameters.Add('-o' + MockExe);
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    AssertEquals('fpc should compile mock native executable', 0, Proc.ExitStatus);
    fpChmod(PChar(MockExe), &755);
  finally
    Proc.Free;
  end;

  // Create mock container runtime entry point
  ForceDirectories(IsolatedHome + '/runtime');
  AssignFile(F, IsolatedHome + '/runtime/_v2-entry-point');
  Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'shift 1'); // skip --verb
  WriteLn(F, 'shift 1'); // skip --
  WriteLn(F, '"$@"');    // execute remaining args
  CloseFile(F);
  fpChmod(PChar(IsolatedHome + '/runtime/_v2-entry-point'), &755);

  // Setup bgmod.conf enabling OptiScaler and Lossless Scaling (lsfg)
  ConfFile := TestGameDir + '/bgmod.conf';
  AssignFile(F, ConfFile);
  Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
  WriteLn(F, 'GOVERLAY_OPTISCALER=1');
  WriteLn(F, 'GOVERLAY_RESHADE=1');
  WriteLn(F, 'GOVERLAY_LOSSLESS=1');
  WriteLn(F, 'INTERPOLATION_METHOD=lsfg');
  WriteLn(F, 'LS_MULTIPLIER=2');
  CloseFile(F);

  // Launch bgmod simulating Steam Linux Runtime container:
  // bgmod .../_v2-entry-point --verb=waitforexitandrun -- /path/to/MockExe -rdevice vk
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameDir + '/bgmod';
    Proc.Parameters.Add(IsolatedHome + '/runtime/_v2-entry-point');
    Proc.Parameters.Add('--verb=waitforexitandrun');
    Proc.Parameters.Add('--');
    Proc.Parameters.Add(MockExe);
    Proc.Parameters.Add('-rdevice');
    Proc.Parameters.Add('vk');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    AssertEquals('bgmod should exit 0 running mock native binary', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  // 1. Verify bgmod.conf cached TARGET_EXE and GAME_DIR
  Ini := TIniFile.Create(ConfFile);
  try
    AssertEquals('Cached TARGET_EXE should be eurotrucks2', 'eurotrucks2', Ini.ReadString('Config', 'TARGET_EXE', ''));
    AssertEquals('Cached GAME_DIR should match mock game dir', MockBinDir, ExcludeTrailingPathDelimiter(Ini.ReadString('Config', 'GAME_DIR', '')));
  finally
    Ini.Free;
  end;

  // 2. Verify conf.toml contains eurotrucks2 in active_in
  TomlFile := TestGameDir + '/conf.toml';
  AssertTrue('conf.toml should be generated for lsfg', FileExists(TomlFile));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(TomlFile);
    Content := Lines.Text;
    AssertTrue('conf.toml active_in must include eurotrucks2', Pos('"eurotrucks2"', Content) > 0);
    AssertFalse('conf.toml should not include wine64-preloader for native games', Pos('wine64-preloader', Content) > 0);
  finally
    Lines.Free;
  end;

  // 3. Verify log recorded native detection and Windows DLL bypass
  LogFile := IsolatedHome + '/.local/share/goverlay/logs/EuroTruckNativeTest/bgmod.log';
  AssertTrue('bgmod.log should exist in central logs', FileExists(LogFile));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(LogFile);
    Content := Lines.Text;
    AssertTrue('Log must record native Linux executable detection',
      Pos('Native Linux executable detected (eurotrucks2). Skipping OptiScaler Windows DLL deployment.', Content) > 0);
    AssertTrue('Log must record ReShade Windows DLL skip',
      Pos('Native Linux executable detected (eurotrucks2). Skipping ReShade Windows DLL deployment.', Content) > 0);
  finally
    Lines.Free;
  end;

  // 4. Verify no Windows DLLs were copied to MockBinDir
  AssertFalse('dxgi.dll should NOT be copied to native game dir', FileExists(MockBinDir + '/dxgi.dll'));
  AssertFalse('OptiScaler.dll should NOT be copied to native game dir', FileExists(MockBinDir + '/OptiScaler.dll'));
  AssertFalse('ReShade64.dll should NOT be copied to native game dir', FileExists(MockBinDir + '/ReShade64.dll'));
end;

procedure TBgmodSupervisorTests.TestBgmodMakoV55RoundTripAndLaunchEnv;
var
  Proc: TProcess;
  TestGameDir, ConfFile, TomlFile, EnvDumpFile, RunnerScript, Content: string;
  F: TextFile;
  Lines: TStringList;
  Cfg: TMakoConfig;
begin
  EnsureBgmodBinary;
  TestGameDir := IsolatedHome + '/.local/share/goverlay/gameconfig/MakoV55TestGame';
  ForceDirectories(TestGameDir);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  EnvDumpFile := IsolatedHome + '/mako_v55_env.txt';
  RunnerScript := IsolatedHome + '/mako_v55_runner.sh';
  AssignFile(F, RunnerScript);
  Rewrite(F);
  WriteLn(F, '#!/bin/sh');
  WriteLn(F, 'env > "' + EnvDumpFile + '"');
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(RunnerScript), &755);

  ConfFile := TestGameDir + '/bgmod.conf';
  AssignFile(F, ConfFile);
  Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'GOVERLAY_LOSSLESS=1');
  WriteLn(F, 'INTERPOLATION_METHOD=mako');
  WriteLn(F, 'MAKO_HDR_EXPOSURE=1');
  WriteLn(F, 'GOVERLAY_SPLASH=0');
  WriteLn(F, '[Env]');
  WriteLn(F, 'PROTON_ENABLE_WAYLAND=1');
  CloseFile(F);

  TomlFile := TestGameDir + '/conf.toml';
  AssignFile(F, TomlFile);
  Rewrite(F);
  WriteLn(F, 'version = 2');
  WriteLn(F, '[global]');
  WriteLn(F, 'allow_fp16 = true');
  WriteLn(F, '[[profile]]');
  WriteLn(F, 'name = "Test"');
  WriteLn(F, 'frame_generation_provisioned = true');
  WriteLn(F, 'frame_generation_model = "mako-fg"');
  WriteLn(F, 'mako_fg_mode = "performance"');
  WriteLn(F, 'gpu_headroom_percent = 10');
  WriteLn(F, 'hdr_quality = "balanced"');
  WriteLn(F, 'anti_lag = true');
  WriteLn(F, 'overlay = true');
  WriteLn(F, 'overlay_style = "bar"');
  WriteLn(F, 'overlay_bar_position = "bottom"');
  WriteLn(F, 'overlay_size = "small"');
  WriteLn(F, 'overlay_opacity = 85');
  WriteLn(F, 'mailbox_presentation_compatibility = true');
  WriteLn(F, 'swapchain_image_count_compatibility = true');
  CloseFile(F);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameDir + '/bgmod';
    Proc.Parameters.Add(RunnerScript);
    Proc.Environment.Add('HOME=' + IsolatedHome);
    Proc.Environment.Add('PATH=' + GetEnvironmentVariable('PATH'));
    Proc.Environment.Add('DXVK_CONFIG=dxgi.maxFrameLatency = 2');
    Proc.Environment.Add('WINE_DISABLE_VK_CHILD_WINDOW_RENDERING_HACK=0');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    AssertEquals('bgmod exits 0 for MAKO v5.5.0 test', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(TomlFile);
    Content := Lines.Text;
    AssertTrue('Regenerated conf.toml has [global]', Pos('[global]', Content) > 0);
  finally
    Lines.Free;
  end;

  ParseMakoToml(TomlFile, Cfg);
  AssertEquals('gpu_headroom_percent preserved across bgmod', 10, Cfg.GpuHeadroomPercent);
  AssertEquals('frame_generation_model preserved', 'mako-fg', Cfg.FrameGenModel);
  AssertEquals('mako_fg_mode preserved', 'performance', Cfg.MakoFgMode);
  AssertEquals('hdr_quality preserved', 'balanced', Cfg.HdrQuality);
  AssertTrue('anti_lag preserved', Cfg.AntiLag);
  AssertTrue('overlay preserved', Cfg.Overlay);
  AssertEquals('overlay_style preserved', 'bar', Cfg.OverlayStyle);
  AssertEquals('overlay_bar_position preserved', 'bottom', Cfg.OverlayBarPosition);
  AssertEquals('overlay_size preserved', 'small', Cfg.OverlaySize);
  AssertEquals('overlay_opacity preserved', 85, Cfg.OverlayOpacity);
  AssertTrue('mailbox_presentation_compatibility preserved', Cfg.MailboxCompat);
  AssertTrue('swapchain_image_count_compatibility preserved', Cfg.SwapchainCompat);

  AssertTrue('Env dump created', FileExists(EnvDumpFile));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(EnvDumpFile);
    Content := Lines.Text;
    AssertTrue('MAKO_DISABLE_HDR_EXPOSURE=0 exported', Pos('MAKO_DISABLE_HDR_EXPOSURE=0', Content) > 0);
    AssertTrue('DXVK_HDR=1 exported', Pos('DXVK_HDR=1', Content) > 0);
    AssertTrue('MAKO_ANTI_LAG=1 exported', Pos('MAKO_ANTI_LAG=1', Content) > 0);
    AssertTrue('VKD3D_SWAPCHAIN_LATENCY_FRAMES=1 exported', Pos('VKD3D_SWAPCHAIN_LATENCY_FRAMES=1', Content) > 0);
    AssertTrue('DXVK_CONFIG preserves caller override at end', Pos('dxgi.maxFrameLatency = 2', Content) > Pos('dxvk.latencySleep = True', Content));
    AssertTrue('WINE_DISABLE_VK_CHILD_WINDOW_RENDERING_HACK=0 caller override preserved',
      Pos('WINE_DISABLE_VK_CHILD_WINDOW_RENDERING_HACK=0', Content) > 0);
    AssertEquals('PROTON_ENABLE_WAYLAND excluded', 0, Pos('PROTON_ENABLE_WAYLAND=', Content));
  finally
    Lines.Free;
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodMakoStandaloneLayerAndSteamOverlayIsolation;
var
  Proc: TProcess;
  TestGameDir, ConfFile, TomlFile, EnvDumpFile, RunnerScript, PrivateLayerDir, SpatialLayerDir, Content: string;
  F: TextFile;
  Lines: TStringList;
begin
  EnsureBgmodBinary;
  TestGameDir := IsolatedHome + '/.local/share/goverlay/gameconfig/MakoStandaloneIsoGame';
  ForceDirectories(TestGameDir);
  PrivateLayerDir := IsolatedHome + '/.local/share/mako-render/vulkan/implicit_layer.d';
  SpatialLayerDir := IsolatedHome + '/.local/share/mako-render/vulkan/spatial_scaling.d';
  ForceDirectories(PrivateLayerDir);
  ForceDirectories(SpatialLayerDir);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  EnvDumpFile := IsolatedHome + '/mako_standalone_iso_env.txt';
  RunnerScript := IsolatedHome + '/mako_standalone_iso_runner.sh';
  AssignFile(F, RunnerScript);
  Rewrite(F);
  WriteLn(F, '#!/bin/sh');
  WriteLn(F, 'env > "' + EnvDumpFile + '"');
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(RunnerScript), &755);

  ConfFile := TestGameDir + '/bgmod.conf';
  AssignFile(F, ConfFile);
  Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'GOVERLAY_LOSSLESS=1');
  WriteLn(F, 'INTERPOLATION_METHOD=mako');
  WriteLn(F, 'MAKO_SCALING_ENABLED=true');
  WriteLn(F, 'GOVERLAY_SPLASH=0');
  CloseFile(F);

  TomlFile := TestGameDir + '/conf.toml';
  AssignFile(F, TomlFile);
  Rewrite(F);
  WriteLn(F, 'version = 2');
  WriteLn(F, '[global]');
  WriteLn(F, '[[profile]]');
  WriteLn(F, 'name = "Default"');
  WriteLn(F, 'scaling_enabled = true');
  CloseFile(F);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameDir + '/bgmod';
    Proc.Parameters.Add(RunnerScript);
    Proc.Environment.Add('HOME=' + IsolatedHome);
    Proc.Environment.Add('PATH=' + GetEnvironmentVariable('PATH'));
    Proc.Environment.Add('ENABLE_GAMESCOPE_WSI=1');
    Proc.Environment.Add('ENABLE_VK_LAYER_VALVE_steam_overlay_1=1');
    Proc.Environment.Add('VK_INSTANCE_LAYERS=VK_LAYER_VALVE_steam_overlay_64:VK_LAYER_CUSTOM_TEST:VK_LAYER_VALVE_steam_overlay_32');
    Proc.Environment.Add('LD_PRELOAD=/usr/lib/libkeep1.so:/home/deck/.local/share/Steam/ubuntu12_64/gameoverlayrenderer.so /usr/lib/libkeep2.so /home/deck/.local/share/Steam/ubuntu12_32/gameoverlayrenderer.so');
    Proc.Environment.Add('VK_ADD_IMPLICIT_LAYER_PATH=/tmp/extra-layers');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    AssertEquals('bgmod exits 0 for standalone MAKO isolation test', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  AssertTrue('Env dump created for standalone isolation', FileExists(EnvDumpFile));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(EnvDumpFile);
    Content := Lines.Text;
    AssertTrue('DISABLE_GAMESCOPE_WSI=1 exported', Pos('DISABLE_GAMESCOPE_WSI=1', Content) > 0);
    AssertEquals('ENABLE_GAMESCOPE_WSI unset', 0, Pos('ENABLE_GAMESCOPE_WSI=', Content));
    AssertTrue('DISABLE_AFMF=1 exported', Pos('DISABLE_AFMF=1', Content) > 0);
    AssertTrue('DISABLE_VK_LAYER_VALVE_steam_overlay_1=1 exported', Pos('DISABLE_VK_LAYER_VALVE_steam_overlay_1=1', Content) > 0);
    AssertEquals('ENABLE_VK_LAYER_VALVE_steam_overlay_1 unset', 0, Pos('ENABLE_VK_LAYER_VALVE_steam_overlay_1=', Content));
    AssertTrue('VK_INSTANCE_LAYERS keeps custom layer only', Pos('VK_INSTANCE_LAYERS=VK_LAYER_CUSTOM_TEST', Content) > 0);
    AssertEquals('VK_LAYER_VALVE_steam_overlay_64 stripped', 0, Pos('VK_LAYER_VALVE_steam_overlay_64', Content));
    AssertEquals('VK_LAYER_VALVE_steam_overlay_32 stripped', 0, Pos('VK_LAYER_VALVE_steam_overlay_32', Content));
    AssertTrue('LD_PRELOAD keeps non-overlay libs', Pos('LD_PRELOAD=/usr/lib/libkeep1.so:/usr/lib/libkeep2.so', Content) > 0);
    AssertEquals('gameoverlayrenderer.so stripped', 0, Pos('gameoverlayrenderer.so', Content));
    AssertTrue('VK_IMPLICIT_LAYER_PATH restricted to private MAKO + spatial dirs',
      Pos('VK_IMPLICIT_LAYER_PATH=' + PrivateLayerDir + ':' + SpatialLayerDir, Content) > 0);
    AssertEquals('VK_ADD_IMPLICIT_LAYER_PATH unset in standalone mode', 0, Pos('VK_ADD_IMPLICIT_LAYER_PATH=', Content));
  finally
    Lines.Free;
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodMakoCoexistenceWithMangoHudPreservesImplicitLayers;
var
  Proc: TProcess;
  TestGameDir, ConfFile, TomlFile, EnvDumpFile, RunnerScript, PrivateLayerDir, Content: string;
  F: TextFile;
  Lines: TStringList;
begin
  EnsureBgmodBinary;
  TestGameDir := IsolatedHome + '/.local/share/goverlay/gameconfig/MakoCoexistIsoGame';
  ForceDirectories(TestGameDir);
  PrivateLayerDir := IsolatedHome + '/.local/share/mako-render/vulkan/implicit_layer.d';
  ForceDirectories(PrivateLayerDir);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  EnvDumpFile := IsolatedHome + '/mako_coexist_iso_env.txt';
  RunnerScript := IsolatedHome + '/mako_coexist_iso_runner.sh';
  AssignFile(F, RunnerScript);
  Rewrite(F);
  WriteLn(F, '#!/bin/sh');
  WriteLn(F, 'env > "' + EnvDumpFile + '"');
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(RunnerScript), &755);

  ConfFile := TestGameDir + '/bgmod.conf';
  AssignFile(F, ConfFile);
  Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'GOVERLAY_MANGOHUD=1');
  WriteLn(F, 'GOVERLAY_LOSSLESS=1');
  WriteLn(F, 'INTERPOLATION_METHOD=mako');
  WriteLn(F, 'GOVERLAY_SPLASH=0');
  CloseFile(F);

  TomlFile := TestGameDir + '/conf.toml';
  AssignFile(F, TomlFile);
  Rewrite(F);
  WriteLn(F, 'version = 2');
  WriteLn(F, '[global]');
  WriteLn(F, '[[profile]]');
  WriteLn(F, 'name = "Default"');
  CloseFile(F);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameDir + '/bgmod';
    Proc.Parameters.Add(RunnerScript);
    Proc.Environment.Add('HOME=' + IsolatedHome);
    Proc.Environment.Add('PATH=' + GetEnvironmentVariable('PATH'));
    Proc.Environment.Add('ENABLE_GAMESCOPE_WSI=1');
    Proc.Environment.Add('VK_ADD_IMPLICIT_LAYER_PATH=/tmp/extra-layers');
    Proc.Environment.Add('LD_PRELOAD=/home/deck/.local/share/Steam/ubuntu12_64/gameoverlayrenderer.so');
    Proc.Environment.Add('VK_INSTANCE_LAYERS=VK_LAYER_VALVE_steam_overlay_64');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    AssertEquals('bgmod exits 0 for MAKO coexistence test', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  AssertTrue('Env dump created for coexistence test', FileExists(EnvDumpFile));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(EnvDumpFile);
    Content := Lines.Text;
    AssertEquals('VK_IMPLICIT_LAYER_PATH not restricted to private MAKO dir', 0,
      Pos('VK_IMPLICIT_LAYER_PATH=' + PrivateLayerDir, Content));
    AssertTrue('VK_ADD_IMPLICIT_LAYER_PATH preserved', Pos('VK_ADD_IMPLICIT_LAYER_PATH=/tmp/extra-layers', Content) > 0);
    AssertTrue('DISABLE_VK_LAYER_VALVE_steam_fossilize_1=1 exported', Pos('DISABLE_VK_LAYER_VALVE_steam_fossilize_1=1', Content) > 0);
    AssertTrue('DISABLE_GAMESCOPE_WSI=1 still exported', Pos('DISABLE_GAMESCOPE_WSI=1', Content) > 0);
    AssertTrue('DISABLE_VK_LAYER_VALVE_steam_overlay_1=1 still exported', Pos('DISABLE_VK_LAYER_VALVE_steam_overlay_1=1', Content) > 0);
    AssertEquals('LD_PRELOAD removed when only gameoverlayrenderer.so present', 0, Pos('LD_PRELOAD=', Content));
    AssertEquals('VK_INSTANCE_LAYERS removed when only steam overlay present', 0, Pos('VK_INSTANCE_LAYERS=', Content));
  finally
    Lines.Free;
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodMakoDisableSteamOverlayOptOut;
var
  Proc: TProcess;
  TestGameDir, ConfFile, TomlFile, EnvDumpFile, RunnerScript, Content: string;
  F: TextFile;
  Lines: TStringList;
begin
  EnsureBgmodBinary;
  TestGameDir := IsolatedHome + '/.local/share/goverlay/gameconfig/MakoOptOutGame';
  ForceDirectories(TestGameDir);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  EnvDumpFile := IsolatedHome + '/mako_optout_env.txt';
  RunnerScript := IsolatedHome + '/mako_optout_runner.sh';
  AssignFile(F, RunnerScript);
  Rewrite(F);
  WriteLn(F, '#!/bin/sh');
  WriteLn(F, 'env > "' + EnvDumpFile + '"');
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(RunnerScript), &755);

  ConfFile := TestGameDir + '/bgmod.conf';
  AssignFile(F, ConfFile);
  Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'GOVERLAY_LOSSLESS=1');
  WriteLn(F, 'INTERPOLATION_METHOD=mako');
  WriteLn(F, 'GOVERLAY_SPLASH=0');
  CloseFile(F);

  TomlFile := TestGameDir + '/conf.toml';
  AssignFile(F, TomlFile);
  Rewrite(F);
  WriteLn(F, 'version = 2');
  WriteLn(F, '[global]');
  WriteLn(F, '[[profile]]');
  WriteLn(F, 'name = "Default"');
  CloseFile(F);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameDir + '/bgmod';
    Proc.Parameters.Add(RunnerScript);
    Proc.Environment.Add('HOME=' + IsolatedHome);
    Proc.Environment.Add('PATH=' + GetEnvironmentVariable('PATH'));
    Proc.Environment.Add('MAKO_DISABLE_STEAM_OVERLAY=0');
    Proc.Environment.Add('LD_PRELOAD=/path/gameoverlayrenderer.so');
    Proc.Environment.Add('VK_INSTANCE_LAYERS=VK_LAYER_VALVE_steam_overlay_64');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    AssertEquals('bgmod exits 0 for MAKO opt-out test', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  AssertTrue('Env dump created for opt-out test', FileExists(EnvDumpFile));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(EnvDumpFile);
    Content := Lines.Text;
    AssertEquals('DISABLE_VK_LAYER_VALVE_steam_overlay_1 not exported on opt-out', 0,
      Pos('DISABLE_VK_LAYER_VALVE_steam_overlay_1=', Content));
    AssertTrue('LD_PRELOAD keeps gameoverlayrenderer.so on opt-out',
      Pos('LD_PRELOAD=/path/gameoverlayrenderer.so', Content) > 0);
    AssertTrue('VK_INSTANCE_LAYERS keeps steam overlay on opt-out',
      Pos('VK_INSTANCE_LAYERS=VK_LAYER_VALVE_steam_overlay_64', Content) > 0);
  finally
    Lines.Free;
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodMakoGlobalPreviewOnlyProfilesPreserved;
var
  Proc: TProcess;
  TestGameDir, ConfFile, TomlFile, EnvDumpFile, RunnerScript, Content: string;
  F: TextFile;
  Lines: TStringList;
  Cfg: TMakoConfig;

  procedure WritePreviewProfile(const AName: string);
  begin
    WriteLn(F, '[[profile]]');
    WriteLn(F, 'name = "' + AName + '"');
    WriteLn(F, 'active_in = ["' + AName + '"]');
    WriteLn(F, 'multiplier = 3');
    WriteLn(F, 'mako_fg_mode = "quality"');
    WriteLn(F, 'hdr_quality = "quality"');
    WriteLn(F, 'anti_lag = true');
    WriteLn(F, 'overlay = true');
    WriteLn(F, 'overlay_style = "bar"');
    WriteLn(F, 'overlay_position = "bottom-right"');
    WriteLn(F, 'overlay_bar_position = "bottom"');
    WriteLn(F, 'overlay_size = "large"');
    WriteLn(F, 'overlay_opacity = 75');
    WriteLn(F, 'scaling_enabled = true');
    WriteLn(F, 'scaling_method = "mako"');
    WriteLn(F, 'scaling_factor = 1.75');
    WriteLn(F, 'scaling_sharpness = 0.65');
    WriteLn(F, 'scaling_supersampling = true');
  end;
begin
  EnsureBgmodBinary;
  TestGameDir := IsolatedHome + '/.local/share/goverlay/gameconfig/MakoGlobalOnlyTest';
  ForceDirectories(TestGameDir);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  EnvDumpFile := IsolatedHome + '/mako_global_only_env.txt';
  RunnerScript := IsolatedHome + '/chiaki-ng';
  AssignFile(F, RunnerScript);
  Rewrite(F);
  WriteLn(F, '#!/bin/sh');
  WriteLn(F, 'env > "' + EnvDumpFile + '"');
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(RunnerScript), &755);

  ConfFile := TestGameDir + '/bgmod.conf';
  AssignFile(F, ConfFile);
  Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'GOVERLAY_LOSSLESS=1');
  WriteLn(F, 'INTERPOLATION_METHOD=mako');
  WriteLn(F, 'GOVERLAY_SPLASH=0');
  CloseFile(F);

  TomlFile := TestGameDir + '/conf.toml';
  AssignFile(F, TomlFile);
  Rewrite(F);
  WriteLn(F, 'version = 2');
  WriteLn(F, '');
  WriteLn(F, '[global]');
  WriteLn(F, 'allow_fp16 = true');
  WriteLn(F, '');
  WritePreviewProfile('pascube');
  WriteLn(F, '');
  WritePreviewProfile('vkcube');
  CloseFile(F);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameDir + '/bgmod';
    Proc.Parameters.Add(RunnerScript);
    Proc.Environment.Add('HOME=' + IsolatedHome);
    Proc.Environment.Add('PATH=' + GetEnvironmentVariable('PATH'));
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    AssertEquals('bgmod exits 0 for MAKO global preview-only conf.toml', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(TomlFile);
    Content := Lines.Text;
    AssertTrue('Regenerated conf.toml adds chiaki-ng profile', Pos('name = "chiaki-ng"', Content) > 0);
  finally
    Lines.Free;
  end;

  ParseMakoToml(TomlFile, Cfg);
  AssertEquals('multiplier preserved', 3, Cfg.Multiplier);
  AssertEquals('mako_fg_mode preserved', 'quality', Cfg.MakoFgMode);
  AssertEquals('hdr_quality preserved', 'quality', Cfg.HdrQuality);
  AssertTrue('anti_lag preserved', Cfg.AntiLag);
  AssertTrue('overlay preserved', Cfg.Overlay);
  AssertEquals('overlay_style preserved', 'bar', Cfg.OverlayStyle);
  AssertEquals('overlay_position preserved', 'bottom-right', Cfg.OverlayPosition);
  AssertEquals('overlay_bar_position preserved', 'bottom', Cfg.OverlayBarPosition);
  AssertEquals('overlay_size preserved', 'large', Cfg.OverlaySize);
  AssertEquals('overlay_opacity preserved', 75, Cfg.OverlayOpacity);
  AssertTrue('scaling_enabled preserved', Cfg.ScalingEnabled);
  AssertEquals('scaling_method preserved', 'mako', Cfg.ScalingMethod);
  AssertTrue('scaling_supersampling preserved', Cfg.ScalingSupersampling);

  AssertTrue('Env dump created', FileExists(EnvDumpFile));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(EnvDumpFile);
    Content := Lines.Text;
    AssertTrue('ENABLE_MAKO_SPATIAL_SCALING=1 exported', Pos('ENABLE_MAKO_SPATIAL_SCALING=1', Content) > 0);
    AssertTrue('MAKO_ANTI_LAG=1 exported', Pos('MAKO_ANTI_LAG=1', Content) > 0);
  finally
    Lines.Free;
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodCentralToolLoggingSync;
var
  Proc: TProcess;
  TestGameDir, MockGameDir, CentralLogDir: string;
  F: TextFile;
  EnvIndex: Integer;
begin
  EnsureBgmodBinary;
  TestGameDir := IsolatedHome + '/.local/share/goverlay/gameconfig/LoggingTestGame';
  ForceDirectories(TestGameDir);
  MockGameDir := IsolatedHome + '/.local/share/goverlay/mock_game_logging';
  ForceDirectories(MockGameDir);
  ForceDirectories(MockGameDir + '/HelixSR');
  ForceDirectories(MockGameDir + '/HelixSR/helixsr-fg');

  // Copy bgmod binary to TestGameDir
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  // Write dummy log files in the root game dir and HelixSR subfolders
  AssignFile(F, MockGameDir + '/afmf.log');
  Rewrite(F);
  WriteLn(F, 'afmf log');
  CloseFile(F);

  AssignFile(F, MockGameDir + '/reshade.log');
  Rewrite(F);
  WriteLn(F, 'reshade log');
  CloseFile(F);

  AssignFile(F, MockGameDir + '/HelixSR/helixsr.log');
  Rewrite(F);
  WriteLn(F, 'helixsr log');
  CloseFile(F);

  AssignFile(F, MockGameDir + '/HelixSR/helixsr_loader.log');
  Rewrite(F);
  WriteLn(F, 'helixsr loader log');
  CloseFile(F);

  AssignFile(F, MockGameDir + '/HelixSR/helixsr-fg/nvexec.log');
  Rewrite(F);
  WriteLn(F, 'nvexec log');
  CloseFile(F);

  // Write dummy mock runner script
  AssignFile(F, MockGameDir + '/mockgame.sh');
  Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(MockGameDir + '/mockgame.sh'), &755);

  // Write bgmod.conf with splash disabled
  AssignFile(F, TestGameDir + '/bgmod.conf');
  Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
  CloseFile(F);

  // Execute bgmod with STEAM_COMPAT_INSTALL_PATH=MockGameDir
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameDir + '/bgmod';
    Proc.Parameters.Add(MockGameDir + '/mockgame.sh');
    Proc.Options := [poWaitOnExit];
    for EnvIndex := 1 to GetEnvironmentVariableCount do
      Proc.Environment.Add(GetEnvironmentString(EnvIndex));
    Proc.Environment.Add('STEAM_COMPAT_INSTALL_PATH=' + MockGameDir);
    Proc.Execute;
    AssertEquals('bgmod should return exit status 0', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  // Verify all 5 files were synchronized into the central log directory
  CentralLogDir := IsolatedHome + '/.local/share/goverlay/logs/LoggingTestGame';
  AssertTrue('afmf.log synced to central log dir', FileExists(CentralLogDir + '/afmf.log'));
  AssertTrue('reshade.log synced to central log dir', FileExists(CentralLogDir + '/reshade.log'));
  AssertTrue('helixsr.log synced from HelixSR subdir', FileExists(CentralLogDir + '/helixsr.log'));
  AssertTrue('helixsr_loader.log synced from HelixSR subdir', FileExists(CentralLogDir + '/helixsr_loader.log'));
  AssertTrue('nvexec.log synced from HelixSR/helixsr-fg subdir', FileExists(CentralLogDir + '/nvexec.log'));
end;

procedure TBgmodSupervisorTests.TestBgmodOptiScalerCentralLogRedirect;
var
  Proc: TProcess;
  TestGameDir, MockGameDir, CacheDir, CentralLogDir, ExpectedWineLogPath, GameIniPath: string;
  F: TextFile;
  EnvIndex: Integer;
  Ini: TIniFile;

  procedure RunBgmodOnce;
  var
    EnvIndex: Integer;
  begin
    Proc := TProcess.Create(nil);
    try
      Proc.Executable := TestGameDir + '/bgmod';
      Proc.Parameters.Add(MockGameDir + '/mockgame.exe');
      Proc.Options := [poWaitOnExit];
      for EnvIndex := 1 to GetEnvironmentVariableCount do
        Proc.Environment.Add(GetEnvironmentString(EnvIndex));
      Proc.Environment.Add('STEAM_COMPAT_INSTALL_PATH=' + MockGameDir);
      Proc.Execute;
      AssertEquals('bgmod should return exit status 0', 0, Proc.ExitStatus);
    finally
      Proc.Free;
    end;
  end;

begin
  EnsureBgmodBinary;
  TestGameDir := IsolatedHome + '/.local/share/goverlay/gameconfig/OptiLogRedirectGame';
  ForceDirectories(TestGameDir);
  MockGameDir := IsolatedHome + '/.local/share/goverlay/mock_game_optilog';
  ForceDirectories(MockGameDir);
  CacheDir := IsolatedHome + '/.local/share/goverlay/optiscaler-stable';
  ForceDirectories(CacheDir);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  AssignFile(F, CacheDir + '/OptiScaler.dll');
  Rewrite(F);
  WriteLn(F, 'mock optiscaler dll');
  CloseFile(F);

  AssignFile(F, MockGameDir + '/mockgame.exe');
  Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(MockGameDir + '/mockgame.exe'), &755);

  AssignFile(F, TestGameDir + '/bgmod.conf');
  Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'GOVERLAY_OPTISCALER=1');
  WriteLn(F, 'PRESERVE_INI=false');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
  CloseFile(F);

  // Case 1: Legacy LogToFile=false + LogFileName=auto heals to central log path
  AssignFile(F, TestGameDir + '/OptiScaler.ini');
  Rewrite(F);
  WriteLn(F, '[Log]');
  WriteLn(F, 'LogToFile=false');
  WriteLn(F, 'LogFileName=auto');
  WriteLn(F, 'LogLevel=2');
  CloseFile(F);

  RunBgmodOnce;

  CentralLogDir := IsolatedHome + '/.local/share/goverlay/logs/OptiLogRedirectGame';
  ExpectedWineLogPath := 'Z:' + StringReplace(CentralLogDir + '/optiscaler.log', '/', '\', [rfReplaceAll]);
  GameIniPath := MockGameDir + '/OptiScaler.ini';
  AssertTrue('GameDir OptiScaler.ini exists', FileExists(GameIniPath));
  AssertFalse('No OptiScaler.log created in GameDir', FileExists(MockGameDir + '/OptiScaler.log'));

  Ini := TIniFile.Create(GameIniPath);
  try
    AssertEquals('LogToFile healed to true', 'true', Ini.ReadString('Log', 'LogToFile', ''));
    AssertEquals('LogFileName redirected to central Wine path', ExpectedWineLogPath,
      Ini.ReadString('Log', 'LogFileName', ''));
  finally
    Ini.Free;
  end;

  // Case 2: User-configured custom absolute LogFileName is preserved
  Ini := TIniFile.Create(TestGameDir + '/OptiScaler.ini');
  try
    Ini.WriteString('Log', 'LogToFile', 'true');
    Ini.WriteString('Log', 'LogFileName', 'C:\custom\my_opti.log');
  finally
    Ini.Free;
  end;

  RunBgmodOnce;

  Ini := TIniFile.Create(GameIniPath);
  try
    AssertEquals('LogToFile remains true for custom path', 'true', Ini.ReadString('Log', 'LogToFile', ''));
    AssertEquals('Custom absolute LogFileName is preserved', 'C:\custom\my_opti.log',
      Ini.ReadString('Log', 'LogFileName', ''));
  finally
    Ini.Free;
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodDlssNrDeployment;
var
  Proc: TProcess;
  TestGameDir, MockGameDir, RuntimeDir, ModelsDir, OptiIniPath, MockExe, MockRunner: string;
  F: TextFile;
  EnvIndex: Integer;
  Ini: TIniFile;

  procedure WriteMockFile(const APath: string);
  begin
    AssignFile(F, APath);
    Rewrite(F);
    WriteLn(F, 'mock ', ExtractFileName(APath));
    CloseFile(F);
  end;

begin
  EnsureBgmodBinary;
  TestGameDir := IsolatedHome + '/.local/share/goverlay/gameconfig/DlssNrTestGame';
  ForceDirectories(TestGameDir);
  MockGameDir := IsolatedHome + '/.local/share/goverlay/mock_game_dlssnr';
  ForceDirectories(MockGameDir);
  RuntimeDir := IsolatedHome + '/.local/share/goverlay/dlss-nr-rdna3';
  ForceDirectories(RuntimeDir + '/optiscaler');
  ForceDirectories(RuntimeDir + '/optiscaler/control/layer');
  ForceDirectories(RuntimeDir + '/dlssnr-amd/shaders');
  ForceDirectories(RuntimeDir + '/ini');
  ModelsDir := IsolatedHome + '/.local/share/goverlay/dlss-nr-models';
  ForceDirectories(ModelsDir);

  // Create mock runtime binaries
  AssignFile(F, RuntimeDir + '/optiscaler/OptiScaler.dll');
  Rewrite(F);
  WriteLn(F, 'mock optiscaler-nr dll');
  CloseFile(F);

  AssignFile(F, RuntimeDir + '/optiscaler/OptiScaler.ini');
  Rewrite(F);
  WriteLn(F, '[General]');
  WriteLn(F, 'Logging=true');
  CloseFile(F);

  AssignFile(F, RuntimeDir + '/optiscaler/dlssnr_core.dll');
  Rewrite(F);
  WriteLn(F, 'mock dlssnr core dll');
  CloseFile(F);

  AssignFile(F, RuntimeDir + '/optiscaler/nvngx.dll_dlssnr.dll');
  Rewrite(F);
  WriteLn(F, 'mock nvngx shim');
  CloseFile(F);

  AssignFile(F, RuntimeDir + '/optiscaler/control/layer/libVkLayer_dlssnr_control.so');
  Rewrite(F);
  WriteLn(F, 'mock control layer so');
  CloseFile(F);

  AssignFile(F, RuntimeDir + '/dlssnr-amd/shaders/test.spv');
  Rewrite(F);
  WriteLn(F, 'mock shader');
  CloseFile(F);

  AssignFile(F, RuntimeDir + '/ini/dlssnr-amd-optiscaler.ini');
  Rewrite(F);
  WriteLn(F, '[General]');
  WriteLn(F, 'Enabled=1');
  CloseFile(F);

  AssignFile(F, ModelsDir + '/dlssnr.bin');
  Rewrite(F);
  WriteLn(F, 'mock model bin');
  CloseFile(F);

  // Networks GOverlay made from the models, and the runtime's int4 layers
  ForceDirectories(RuntimeDir + '/int4/dlssnr-amd/int4/swin');
  WriteMockFile(ModelsDir + '/CC_SMALL_FP8_EXPERIMENTAL.bin');
  WriteMockFile(ModelsDir + '/CC_SILVER_AARDWOLD_OPTIMIZED_INT4.bin');
  WriteMockFile(RuntimeDir + '/int4/dlssnr-amd/int4/settings.txt');
  WriteMockFile(RuntimeDir + '/int4/dlssnr-amd/int4/swin/q.fix.bin');

  // Copy bgmod binary to TestGameDir
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  // Write mock runner and mock game executable
  MockExe := MockGameDir + '/game.exe';
  AssignFile(F, MockExe);
  Rewrite(F);
  WriteLn(F, 'mock windows pe binary');
  CloseFile(F);

  MockRunner := TestGameDir + '/mock_runner.sh';
  AssignFile(F, MockRunner);
  Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(MockRunner), &755);

  // Write bgmod.conf with UPSCALER_TYPE=4 (DLSS-NR)
  AssignFile(F, TestGameDir + '/bgmod.conf');
  Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'GOVERLAY_OPTISCALER=1');
  WriteLn(F, 'UPSCALER_TYPE=4');
  WriteLn(F, 'DLSSNR_ARCH=0');
  WriteLn(F, 'DLL=dxgi.dll');
  WriteLn(F, 'PRESERVE_INI=true');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
  WriteLn(F, 'TARGET_EXE=game.exe');
  CloseFile(F);

  // Execute bgmod
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameDir + '/bgmod';
    Proc.Parameters.Add(MockRunner);
    Proc.Parameters.Add(MockExe);
    Proc.Options := [poWaitOnExit];
    for EnvIndex := 1 to GetEnvironmentVariableCount do
      Proc.Environment.Add(GetEnvironmentString(EnvIndex));
    Proc.Environment.Add('STEAM_COMPAT_INSTALL_PATH=' + MockGameDir);
    Proc.Execute;
    AssertEquals('bgmod should return exit status 0', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  // Verify DLSS-NR files were correctly deployed to MockGameDir
  AssertTrue('dxgi.dll (OptiScaler-NR) deployed to game dir', FileExists(MockGameDir + '/dxgi.dll'));
  AssertTrue('OptiScaler.dll deployed to game dir', FileExists(MockGameDir + '/OptiScaler.dll'));
  AssertTrue('dlssnr_core.dll deployed to game dir', FileExists(MockGameDir + '/dlssnr_core.dll'));
  AssertTrue('nvngx.dll_dlssnr.dll deployed to game dir', FileExists(MockGameDir + '/nvngx.dll_dlssnr.dll'));
  AssertTrue('dlssnr-amd folder deployed', DirectoryExists(MockGameDir + '/dlssnr-amd'));
  AssertTrue('dlssnr-amd/shaders/test.spv deployed', FileExists(MockGameDir + '/dlssnr-amd/shaders/test.spv'));
  AssertTrue('dlssnr.bin model deployed into dlssnr-amd/', FileExists(MockGameDir + '/dlssnr-amd/dlssnr.bin'));
  AssertTrue('dlssnr-amd.ini deployed', FileExists(MockGameDir + '/dlssnr-amd.ini'));
  AssertTrue('control layer deployed', FileExists(MockGameDir + '/dlssnr-amd/control/layer/libVkLayer_dlssnr_control.so'));
  AssertTrue('Derived network deployed', FileExists(MockGameDir + '/dlssnr-amd/CC_SMALL_FP8_EXPERIMENTAL.bin'));
  AssertTrue('int4 weights deployed', FileExists(MockGameDir + '/dlssnr-amd/CC_SILVER_AARDWOLD_OPTIMIZED_INT4.bin'));
  AssertTrue('int4 level deployed', FileExists(MockGameDir + '/dlssnr-amd/int4/settings.txt'));
  AssertFalse('int4 restore tables stay in the runtime', FileExists(MockGameDir + '/dlssnr-amd/int4/swin/q.fix.bin'));
  // Shared test HOME: later tests start without them
  DeleteFile(ModelsDir + '/CC_SMALL_FP8_EXPERIMENTAL.bin');
  DeleteFile(ModelsDir + '/CC_SILVER_AARDWOLD_OPTIMIZED_INT4.bin');
  DeleteDirectory(RuntimeDir + '/int4', False);

  // Verify OptiScaler.ini was generated/patched with DLSS-NR configuration
  OptiIniPath := MockGameDir + '/OptiScaler.ini';
  AssertTrue('OptiScaler.ini exists', FileExists(OptiIniPath));
  Ini := TIniFile.Create(OptiIniPath);
  try
    AssertEquals('[DlssNr] Enabled=true', 'true', Ini.ReadString('DlssNr', 'Enabled', ''));
    AssertEquals('[DlssNr] WhitePointSource=1', '1', Ini.ReadString('DlssNr', 'WhitePointSource', ''));
    AssertTrue('[Libraries] NvngxPath configured', Pos('dlssnr_core.dll', Ini.ReadString('Libraries', 'NvngxPath', '')) > 0);
  finally
    Ini.Free;
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodDlssNrResolvedArchDeployment;
var
  Proc: TProcess;
  TestGameDir, MockGameDir, Runtime4Dir, Runtime3Dir, ModelsDir, MockExe, MockRunner: string;
  F: TextFile;
  EnvIndex: Integer;
  Lines: TStringList;
  DeployedContent: string;

  procedure WriteMockRuntime(const RuntimeDir, Marker: string);
  begin
    ForceDirectories(RuntimeDir + '/optiscaler/control/layer');
    ForceDirectories(RuntimeDir + '/dlssnr-amd/shaders');
    ForceDirectories(RuntimeDir + '/ini');

    AssignFile(F, RuntimeDir + '/optiscaler/OptiScaler.dll');
    Rewrite(F);
    WriteLn(F, Marker);
    CloseFile(F);

    AssignFile(F, RuntimeDir + '/optiscaler/OptiScaler.ini');
    Rewrite(F);
    WriteLn(F, '[General]');
    WriteLn(F, 'Logging=true');
    CloseFile(F);

    AssignFile(F, RuntimeDir + '/optiscaler/dlssnr_core.dll');
    Rewrite(F);
    WriteLn(F, Marker);
    CloseFile(F);

    AssignFile(F, RuntimeDir + '/optiscaler/nvngx.dll_dlssnr.dll');
    Rewrite(F);
    WriteLn(F, Marker);
    CloseFile(F);

    AssignFile(F, RuntimeDir + '/optiscaler/control/layer/libVkLayer_dlssnr_control.so');
    Rewrite(F);
    WriteLn(F, Marker);
    CloseFile(F);

    AssignFile(F, RuntimeDir + '/dlssnr-amd/shaders/test.spv');
    Rewrite(F);
    WriteLn(F, Marker);
    CloseFile(F);

    AssignFile(F, RuntimeDir + '/ini/dlssnr-amd-optiscaler.ini');
    Rewrite(F);
    WriteLn(F, '[General]');
    WriteLn(F, 'Enabled=1');
    CloseFile(F);
  end;

begin
  EnsureBgmodBinary;
  TestGameDir := IsolatedHome + '/.local/share/goverlay/gameconfig/DlssNrResolvedArchTestGame';
  ForceDirectories(TestGameDir);
  MockGameDir := IsolatedHome + '/.local/share/goverlay/mock_game_dlssnr_resolved';
  ForceDirectories(MockGameDir);
  Runtime4Dir := IsolatedHome + '/.local/share/goverlay/dlss-nr-rdna4';
  Runtime3Dir := IsolatedHome + '/.local/share/goverlay/dlss-nr-rdna3';
  ModelsDir := IsolatedHome + '/.local/share/goverlay/dlss-nr-models';

  WriteMockRuntime(Runtime4Dir, 'rdna4-runtime');
  ForceDirectories(Runtime3Dir);
  ForceDirectories(ModelsDir);

  AssignFile(F, ModelsDir + '/dlssnr.bin');
  Rewrite(F);
  WriteLn(F, 'mock model bin');
  CloseFile(F);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  MockExe := MockGameDir + '/game.exe';
  AssignFile(F, MockExe);
  Rewrite(F);
  WriteLn(F, 'mock windows pe binary');
  CloseFile(F);

  MockRunner := TestGameDir + '/mock_runner.sh';
  AssignFile(F, MockRunner);
  Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(MockRunner), &755);

  AssignFile(F, TestGameDir + '/bgmod.conf');
  Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'GOVERLAY_OPTISCALER=1');
  WriteLn(F, 'UPSCALER_TYPE=4');
  WriteLn(F, 'DLSSNR_ARCH=0');
  WriteLn(F, 'DLSSNR_RESOLVED_ARCH=1');
  WriteLn(F, 'DLL=dxgi.dll');
  WriteLn(F, 'PRESERVE_INI=true');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
  WriteLn(F, 'TARGET_EXE=game.exe');
  CloseFile(F);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameDir + '/bgmod';
    Proc.Parameters.Add(MockRunner);
    Proc.Parameters.Add(MockExe);
    Proc.Options := [poWaitOnExit];
    for EnvIndex := 1 to GetEnvironmentVariableCount do
      Proc.Environment.Add(GetEnvironmentString(EnvIndex));
    Proc.Environment.Add('STEAM_COMPAT_INSTALL_PATH=' + MockGameDir);
    Proc.Execute;
    AssertEquals('bgmod should return exit status 0', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  DeployedContent := '';
  if FileExists(MockGameDir + '/OptiScaler.dll') then
  begin
    Lines := TStringList.Create;
    try
      Lines.LoadFromFile(MockGameDir + '/OptiScaler.dll');
      DeployedContent := Lines.Text;
    finally
      Lines.Free;
    end;
  end;

  AssertTrue('RDNA4 runtime OptiScaler.dll deployed', FileExists(MockGameDir + '/OptiScaler.dll'));
  AssertTrue('DLSSNR_RESOLVED_ARCH=1 selected dlss-nr-rdna4', Pos('rdna4-runtime', DeployedContent) > 0);
  AssertFalse('RDNA3 runtime was not selected', Pos('rdna3-runtime', DeployedContent) > 0);
end;

procedure TBgmodSupervisorTests.TestBgmodVkNemuEnvironmentExport;
var
  Proc: TProcess;
  TestGameDir, MockGameFile, OutFile: string;
  F: TextFile;
  Lines: TStringList;
  Content: string;
begin
  EnsureBgmodBinary;
  TestGameDir := IsolatedHome + '/.local/share/goverlay/gameconfig/VkNemuTestGame';
  ForceDirectories(TestGameDir);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  MockGameFile := TestGameDir + '/mockgame.sh';
  OutFile := TestGameDir + '/env_output.txt';
  if FileExists(OutFile) then DeleteFile(OutFile);

  AssignFile(F, MockGameFile);
  Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'env > env_output.txt');
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(MockGameFile), &755);

  AssignFile(F, TestGameDir + '/bgmod.conf');
  Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
  WriteLn(F, 'GOVERLAY_VKNEMU=1');
  WriteLn(F, 'VKNEMU_IDLE_FPS=42');
  WriteLn(F, 'VKNEMU_TIMEOUT=7');
  WriteLn(F, 'VKNEMU_UNFOCUSED=1');
  WriteLn(F, 'VKNEMU_INPUT=keyboard');
  WriteLn(F, 'VKNEMU_DELAY=4');
  CloseFile(F);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameDir + '/bgmod';
    Proc.Parameters.Add(MockGameFile);
    Proc.Options := [poWaitOnExit];
    Proc.CurrentDirectory := TestGameDir;
    Proc.Execute;
    AssertEquals('bgmod should return exit status 0', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  AssertTrue('env_output.txt should be created', FileExists(OutFile));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(OutFile);
    Content := Lines.Text;

    AssertTrue('Should export VKNEMU=1', Pos('VKNEMU=1', Content) > 0);
    AssertTrue('Should export VKNEMU_IDLE_FPS=42', Pos('VKNEMU_IDLE_FPS=42', Content) > 0);
    AssertTrue('Should export VKNEMU_TIMEOUT=7', Pos('VKNEMU_TIMEOUT=7', Content) > 0);
    AssertTrue('Should export VKNEMU_UNFOCUSED=1', Pos('VKNEMU_UNFOCUSED=1', Content) > 0);
    AssertTrue('Should export VKNEMU_INPUT=keyboard', Pos('VKNEMU_INPUT=keyboard', Content) > 0);
    AssertTrue('Should export VKNEMU_DELAY=4', Pos('VKNEMU_DELAY=4', Content) > 0);
  finally
    Lines.Free;
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodReShadeOnlyDoesNotDeleteVendorDlls;
var
  Proc: TProcess;
  TestGameCfgDir, MockGameDir, MockExe, VortexDir: string;
  F: TextFile;
  Lines: TStringList;
begin
  EnsureBgmodBinary;
  MockGameDir := IsolatedHome + '/games/Cyberpunk2077/bin/x64';
  TestGameCfgDir := IsolatedHome + '/.local/share/goverlay/gameconfig/Cyberpunk 2077';
  ForceDirectories(MockGameDir);
  ForceDirectories(TestGameCfgDir);

  // Copy bgmod binary to TestGameCfgDir
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameCfgDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameCfgDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  // Mock game executable (script with .exe name that runs true)
  MockExe := MockGameDir + '/Cyberpunk2077.exe';
  AssignFile(F, MockExe);
  Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(MockExe), &755);

  // Create genuine native game files and third-party mod files
  AssignFile(F, MockGameDir + '/nvngx_dlss.dll'); Rewrite(F); WriteLn(F, 'ORIGINAL_NATIVE_DLSS'); CloseFile(F);
  AssignFile(F, MockGameDir + '/sl.dlss.dll'); Rewrite(F); WriteLn(F, 'ORIGINAL_NATIVE_STREAMLINE'); CloseFile(F);
  AssignFile(F, MockGameDir + '/version.dll'); Rewrite(F); WriteLn(F, 'CET_CYBER_ENGINE_TWEAKS_THIRD_PARTY'); CloseFile(F);

  // Create OptiScaler folder managed by Vortex
  VortexDir := MockGameDir + '/OptiScaler';
  ForceDirectories(VortexDir);
  AssignFile(F, VortexDir + '/__folder_managed_by_vortex'); Rewrite(F); WriteLn(F, 'VORTEX_MARKER'); CloseFile(F);

  // goverlay.vars in GameDir created by a previous ReShade run (contains ONLY reshadeproxy)
  AssignFile(F, MockGameDir + '/goverlay.vars'); Rewrite(F);
  WriteLn(F, 'reshadeproxy=dxgi.dll');
  CloseFile(F);

  // Configure bgmod.conf with ReShade enabled, OptiScaler disabled, DLL=version.dll (conflict dialog saved), RESHADE_DLL=dxgi.dll
  AssignFile(F, TestGameCfgDir + '/bgmod.conf'); Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
  WriteLn(F, 'GOVERLAY_RESHADE=1');
  WriteLn(F, 'GOVERLAY_OPTISCALER=0');
  WriteLn(F, 'DLL=version.dll');
  WriteLn(F, 'RESHADE_DLL=dxgi.dll');
  CloseFile(F);

  // Seed ReShade data dir so ReShade deployment succeeds without error
  ForceDirectories(IsolatedHome + '/.local/share/goverlay/reshade/bin');
  AssignFile(F, IsolatedHome + '/.local/share/goverlay/reshade/bin/ReShade64.dll'); Rewrite(F);
  WriteLn(F, 'MOCK_RESHADE_64_PAYLOAD');
  CloseFile(F);

  // Run bgmod launching MockExe
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameCfgDir + '/bgmod';
    Proc.Parameters.Add(MockExe);
    Proc.Options := [poWaitOnExit];
    Proc.CurrentDirectory := MockGameDir;
    Proc.Execute;
    AssertEquals('bgmod should exit cleanly with 0', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  // Verify that vendor DLLs, CET version.dll, and Vortex OptiScaler directory are PRESERVED!
  AssertTrue('nvngx_dlss.dll must not be deleted', FileExists(MockGameDir + '/nvngx_dlss.dll'));
  AssertTrue('sl.dlss.dll must not be deleted', FileExists(MockGameDir + '/sl.dlss.dll'));
  AssertTrue('version.dll must not be deleted', FileExists(MockGameDir + '/version.dll'));
  AssertTrue('OptiScaler directory must not be deleted', DirectoryExists(VortexDir));
  AssertTrue('Vortex marker must not be deleted', FileExists(VortexDir + '/__folder_managed_by_vortex'));

  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(MockGameDir + '/version.dll');
    AssertEquals('version.dll content must be untouched CET', 'CET_CYBER_ENGINE_TWEAKS_THIRD_PARTY', Trim(Lines.Text));
    Lines.LoadFromFile(MockGameDir + '/nvngx_dlss.dll');
    AssertEquals('nvngx_dlss.dll content must be untouched native', 'ORIGINAL_NATIVE_DLSS', Trim(Lines.Text));
  finally
    Lines.Free;
  end;
end;

// Writes a stub that is both a runnable "#!" script (so bgmod can launch it
// and exit 0) and carries a PE header after the script body: e_lfanew at
// 0x3C points to "PE\0\0" followed by the Machine field.
procedure WritePEStub(const APath: string; AMachine: Word; AWithSignature: Boolean);
var
  Hdr: array[0..$5F] of Byte;
  Script: string;
  Stream: TFileStream;
begin
  FillChar(Hdr, SizeOf(Hdr), 0);
  Script := '#!' + FindTestHelperExecutable('sh') + #10 + 'exit 0' + #10;
  if (Length(Script) >= $38) and FileExists('/bin/sh') then
    Script := '#!/bin/sh' + #10 + 'exit 0' + #10;
  if Length(Script) >= $38 then
    raise Exception.Create('test shell path too long for PE stub');
  Move(Script[1], Hdr[0], Length(Script));
  Hdr[$3C] := $40;
  if AWithSignature then
  begin
    Hdr[$40] := $50; // 'P'
    Hdr[$41] := $45; // 'E'
  end;
  Hdr[$44] := Lo(AMachine);
  Hdr[$45] := Hi(AMachine);
  Stream := TFileStream.Create(APath, fmCreate);
  try
    Stream.WriteBuffer(Hdr, SizeOf(Hdr));
  finally
    Stream.Free;
  end;
  fpChmod(PChar(APath), &755);
end;

procedure TBgmodSupervisorTests.RunReShadeArchCase(const ACaseName, AExeKind,
  AExpectedDll, AUnexpectedDll: string);
var
  Proc: TProcess;
  CfgDir, GameDir, MockExe, LogFile, Content: string;
  F: TextFile;
  Lines: TStringList;
begin
  GameDir := IsolatedHome + '/games/' + ACaseName + '/System';
  CfgDir := IsolatedHome + '/.local/share/goverlay/gameconfig/' + ACaseName;
  ForceDirectories(GameDir);
  ForceDirectories(CfgDir);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(CfgDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(CfgDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  MockExe := GameDir + '/Game.exe';
  if AExeKind = 'i386' then
    WritePEStub(MockExe, $014C, True)
  else if AExeKind = 'amd64' then
    WritePEStub(MockExe, $8664, True)
  else if AExeKind = 'invalid' then
    WritePEStub(MockExe, $014C, False); // no PE signature: must not be trusted
  // AExeKind = 'missing': the exe is intentionally not created

  AssignFile(F, CfgDir + '/bgmod.conf'); Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
  WriteLn(F, 'GOVERLAY_RESHADE=1');
  WriteLn(F, 'GOVERLAY_OPTISCALER=0');
  WriteLn(F, 'RESHADE_DLL=d3d9.dll');
  CloseFile(F);

  // Distinct payloads (different sizes) for each architecture
  ForceDirectories(IsolatedHome + '/.local/share/goverlay/reshade/bin');
  AssignFile(F, IsolatedHome + '/.local/share/goverlay/reshade/bin/ReShade64.dll'); Rewrite(F);
  WriteLn(F, 'MOCK_RESHADE_64_PAYLOAD');
  CloseFile(F);
  AssignFile(F, IsolatedHome + '/.local/share/goverlay/reshade/bin/ReShade32.dll'); Rewrite(F);
  WriteLn(F, 'MOCK_RESHADE_32_PAYLOAD_WITH_A_DIFFERENT_SIZE');
  CloseFile(F);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := CfgDir + '/bgmod';
    Proc.Parameters.Add(MockExe);
    Proc.Options := [poWaitOnExit];
    Proc.CurrentDirectory := GameDir;
    Proc.Execute;
  finally
    Proc.Free;
  end;

  AssertTrue(ACaseName + ': proxy d3d9.dll must be deployed', FileExists(GameDir + '/d3d9.dll'));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(GameDir + '/d3d9.dll');
    AssertEquals(ACaseName + ': deployed ReShade payload', AExpectedDll, Trim(Lines.Text));

    LogFile := IsolatedHome + '/.local/share/goverlay/logs/' + ACaseName + '/bgmod.log';
    AssertTrue(ACaseName + ': bgmod.log should exist', FileExists(LogFile));
    Lines.LoadFromFile(LogFile);
    Content := Lines.Text;
    if AExeKind = 'i386' then
      AssertTrue(ACaseName + ': log records 32-bit detection',
        Pos('Detected 32-bit (i386) game executable', Content) > 0)
    else if AExeKind = 'amd64' then
      AssertTrue(ACaseName + ': log records 64-bit detection',
        Pos('Detected 64-bit (x86-64) game executable', Content) > 0)
    else
      AssertTrue(ACaseName + ': log warns about undetermined architecture',
        Pos('Warning: Could not determine game executable architecture', Content) > 0);
    AssertTrue(ACaseName + ': log must not select the other architecture DLL',
      Pos('Using ' + AUnexpectedDll, Content) = 0);
  finally
    Lines.Free;
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodReShadeProxyMatchesExeArchitecture;
var
  BinDir: string;
begin
  EnsureBgmodBinary;
  BinDir := IsolatedHome + '/.local/share/goverlay/reshade/bin';
  try
    // Regression for #455: a 32-bit game needs the 32-bit ReShade runtime
    RunReShadeArchCase('ReShadeArch32', 'i386', 'MOCK_RESHADE_32_PAYLOAD_WITH_A_DIFFERENT_SIZE', 'ReShade64.dll');
    RunReShadeArchCase('ReShadeArch64', 'amd64', 'MOCK_RESHADE_64_PAYLOAD', 'ReShade32.dll');
    // Unreadable or invalid executables keep the previous ReShade64.dll behaviour
    RunReShadeArchCase('ReShadeArchMissing', 'missing', 'MOCK_RESHADE_64_PAYLOAD', 'ReShade32.dll');
    RunReShadeArchCase('ReShadeArchInvalid', 'invalid', 'MOCK_RESHADE_64_PAYLOAD', 'ReShade32.dll');
  finally
    // The mock HOME is shared by the whole suite: do not leave payloads that
    // would make later "ReShade not installed" checks see a runtime.
    if FileExists(BinDir + '/ReShade32.dll') then DeleteFile(BinDir + '/ReShade32.dll');
    if FileExists(BinDir + '/ReShade64.dll') then DeleteFile(BinDir + '/ReShade64.dll');
  end;
end;

procedure WritePEImportTestStub(const APath: string; AIs64Bit: Boolean; const AImportDll: string);
var
  Buf: array[0..$2FF] of Byte;
  PeOff, OptOff, DataDirOff, SecOff, ImpOff, NameOff: Integer;
  OptSize: Word;
  ImportRVA, NameRVA, SecRVA, SecSize, SecRaw: LongWord;
  Stream: TFileStream;
begin
  FillChar(Buf, SizeOf(Buf), 0);
  PeOff := $40;
  Buf[$3C] := Lo(PeOff);
  Buf[$40] := $50; // 'P'
  Buf[$41] := $45; // 'E'
  // Machine
  if AIs64Bit then
  begin
    Buf[PeOff + 4] := $64;
    Buf[PeOff + 5] := $86;
    OptSize := 240;
  end
  else
  begin
    Buf[PeOff + 4] := $4C;
    Buf[PeOff + 5] := $01;
    OptSize := 224;
  end;
  // NumberOfSections = 1
  Buf[PeOff + 6] := 1;
  // SizeOfOptionalHeader
  Buf[PeOff + 20] := Lo(OptSize);
  Buf[PeOff + 21] := Hi(OptSize);

  OptOff := PeOff + 24;
  if AIs64Bit then
  begin
    Buf[OptOff] := $0B;
    Buf[OptOff + 1] := $02; // PE32+
    DataDirOff := OptOff + 112;
  end
  else
  begin
    Buf[OptOff] := $0B;
    Buf[OptOff + 1] := $01; // PE32
    DataDirOff := OptOff + 96;
  end;

  SecOff := OptOff + OptSize;
  SecRVA := $1000;
  SecRaw := $200;
  SecSize := $100;
  ImportRVA := SecRVA;
  NameRVA := SecRVA + 40;

  // DataDirectory[1].VirtualAddress = ImportRVA
  Move(ImportRVA, Buf[DataDirOff + 8], 4);

  // Section[0]: VirtualSize, VirtualAddress, SizeOfRawData, PointerToRawData
  Move(SecSize, Buf[SecOff + 8], 4);
  Move(SecRVA, Buf[SecOff + 12], 4);
  Move(SecSize, Buf[SecOff + 16], 4);
  Move(SecRaw, Buf[SecOff + 20], 4);

  // Import descriptor at SecRaw ($200): NameRVA at +12
  ImpOff := SecRaw;
  Move(NameRVA, Buf[ImpOff + 12], 4);

  // DLL name string at SecRaw + 40
  NameOff := SecRaw + 40;
  if Length(AImportDll) > 0 then
    Move(AImportDll[1], Buf[NameOff], Length(AImportDll));

  Stream := TFileStream.Create(APath, fmCreate);
  try
    Stream.WriteBuffer(Buf, SizeOf(Buf));
  finally
    Stream.Free;
  end;
end;

procedure TBgmodSupervisorTests.TestDetectPEGraphicsApi;
var
  Dir, ExePath: string;
begin
  Dir := IsolatedHome + '/pe_api_test';
  ForceDirectories(Dir);

  ExePath := Dir + '/dx9_32.exe';
  WritePEImportTestStub(ExePath, False, 'd3d9.dll');
  AssertEquals('PE32 importing d3d9.dll -> gapiDX9', Ord(gapiDX9), Ord(DetectPEGraphicsApi(ExePath)));
  AssertEquals('DX9 recommended proxy', 'd3d9.dll', RecommendedProxyForApi(gapiDX9));

  ExePath := Dir + '/dx11_64.exe';
  WritePEImportTestStub(ExePath, True, 'd3d11.dll');
  AssertEquals('PE32+ importing d3d11.dll -> gapiDX11', Ord(gapiDX11), Ord(DetectPEGraphicsApi(ExePath)));
  AssertEquals('DX11 recommended proxy', 'dxgi.dll', RecommendedProxyForApi(gapiDX11));

  ExePath := Dir + '/gl_32.exe';
  WritePEImportTestStub(ExePath, False, 'opengl32.dll');
  AssertEquals('PE32 importing opengl32.dll -> gapiOpenGL', Ord(gapiOpenGL), Ord(DetectPEGraphicsApi(ExePath)));
  AssertEquals('OpenGL recommended proxy', 'opengl32.dll', RecommendedProxyForApi(gapiOpenGL));

  AssertEquals('Missing exe -> gapiUnknown', Ord(gapiUnknown), Ord(DetectPEGraphicsApi(Dir + '/nonexistent.exe')));
end;

procedure TBgmodSupervisorTests.TestDetectLegacyDirect3DApi;
var
  Dir: string;

  procedure Fresh(const AName: string);
  begin
    Dir := IsolatedHome + '/legacy_d3d/' + AName;
    ForceDirectories(Dir);
  end;

  // Strings a module carries without importing them (LoadLibrary/GetProcAddress)
  procedure AppendStrings(const APath: string; const AData: AnsiString);
  var
    Stream: TFileStream;
  begin
    Stream := TFileStream.Create(APath, fmOpenReadWrite);
    try
      Stream.Seek(0, soEnd);
      Stream.WriteBuffer(AData[1], Length(AData));
    finally
      Stream.Free;
    end;
  end;

  function Utf16(const AText: AnsiString): AnsiString;
  var
    i: Integer;
  begin
    SetLength(Result, Length(AText) * 2);
    for i := 1 to Length(AText) do
    begin
      Result[2 * i - 1] := AText[i];
      Result[2 * i] := #0;
    end;
  end;

begin
  Fresh('dx8_import');
  WritePEImportTestStub(Dir + '/game.exe', False, 'd3d8.dll');
  AssertEquals('PE32 importing d3d8.dll -> gapiDX8', Ord(gapiDX8), Ord(DetectPEGraphicsApi(Dir + '/game.exe')));
  AssertEquals('DX8 display name', 'DirectX 8', GraphicsApiDisplayName(gapiDX8));
  AssertEquals('Exe importing d3d8.dll', Ord(gapiDX8), Ord(DetectLegacyDirect3DApi(Dir + '/game.exe')));

  Fresh('dx9_import');
  WritePEImportTestStub(Dir + '/game.exe', False, 'd3d9.dll');
  AssertEquals('Exe importing d3d9.dll', Ord(gapiDX9), Ord(DetectLegacyDirect3DApi(Dir + '/game.exe')));

  // Max Payne: neither the exe nor its renderer module imports Direct3D; the
  // module loads D3D8.DLL and Direct3DCreate8 at run time
  Fresh('dx8_runtime_loaded_module');
  WritePEImportTestStub(Dir + '/maxpayne.exe', False, 'kernel32.dll');
  ForceDirectories(Dir + '/e2driver');
  WritePEImportTestStub(Dir + '/e2driver/e2_d3d8_driver_mfc.dll', False, 'kernel32.dll');
  AppendStrings(Dir + '/e2driver/e2_d3d8_driver_mfc.dll', 'D3D8.DLL'#0'Direct3DCreate8'#0'd3d8.dll'#0);
  AssertEquals('d3d8.dll loaded at run time by a module one folder down', Ord(gapiDX8),
    Ord(DetectLegacyDirect3DApi(Dir + '/maxpayne.exe')));

  Fresh('dx9_runtime_loaded_utf16');
  WritePEImportTestStub(Dir + '/game.exe', False, 'kernel32.dll');
  WritePEImportTestStub(Dir + '/render.dll', False, 'kernel32.dll');
  AppendStrings(Dir + '/render.dll', Utf16('d3d9.dll') + #0#0'Direct3DCreate9'#0);
  AssertEquals('d3d9.dll loaded through LoadLibraryW', Ord(gapiDX9),
    Ord(DetectLegacyDirect3DApi(Dir + '/game.exe')));

  // Hooking tools (DxWnd in Command & Conquer Red Alert II) name every runtime
  Fresh('hook_tool_module');
  WritePEImportTestStub(Dir + '/game.exe', False, 'kernel32.dll');
  WritePEImportTestStub(Dir + '/dxwnd.dll', False, 'kernel32.dll');
  AppendStrings(Dir + '/dxwnd.dll', 'd3d8.dll'#0'Direct3DCreate8'#0'd3d9.dll'#0'Direct3DCreate9'#0 +
    'ddraw.dll'#0'opengl32.dll'#0'd3d11.dll'#0);
  AssertEquals('A module naming several graphics runtimes is not a renderer', Ord(gapiUnknown),
    Ord(DetectLegacyDirect3DApi(Dir + '/game.exe')));

  // DXVK's d3d8.dll (copied by the D3D8 route) imports d3d9.dll
  Fresh('dxvk_d3d8_copy');
  WritePEImportTestStub(Dir + '/game.exe', False, 'kernel32.dll');
  WritePEImportTestStub(Dir + '/d3d8.dll', False, 'd3d9.dll');
  AssertEquals('A Direct3D runtime in the game folder is not the renderer', Ord(gapiUnknown),
    Ord(DetectLegacyDirect3DApi(Dir + '/game.exe')));

  Fresh('dx8_renderer_module');
  WritePEImportTestStub(Dir + '/maxpayne.exe', False, 'kernel32.dll');
  ForceDirectories(Dir + '/e2driver');
  WritePEImportTestStub(Dir + '/e2driver/e2_d3d8_driver_mfc.dll', False, 'd3d8.dll');
  WritePEImportTestStub(Dir + '/sound.dll', False, 'dsound.dll');
  AssertEquals('d3d8.dll imported by a module one folder down', Ord(gapiDX8),
    Ord(DetectLegacyDirect3DApi(Dir + '/maxpayne.exe')));

  Fresh('dx9_module_next_to_exe');
  WritePEImportTestStub(Dir + '/game.exe', False, 'kernel32.dll');
  WritePEImportTestStub(Dir + '/renderer.dll', False, 'd3d9.dll');
  AssertEquals('d3d9.dll imported by a module next to the exe', Ord(gapiDX9),
    Ord(DetectLegacyDirect3DApi(Dir + '/game.exe')));

  Fresh('dx11_exe');
  WritePEImportTestStub(Dir + '/game.exe', False, 'd3d11.dll');
  WritePEImportTestStub(Dir + '/legacy.dll', False, 'd3d9.dll');
  AssertEquals('An exe importing a newer API is not a legacy Direct3D game', Ord(gapiUnknown),
    Ord(DetectLegacyDirect3DApi(Dir + '/game.exe')));

  // Modules GOverlay and DLSS-NR install are not the game's renderer
  Fresh('own_modules');
  WritePEImportTestStub(Dir + '/game.exe', False, 'kernel32.dll');
  WritePEImportTestStub(Dir + '/ReShade32.dll', False, 'd3d9.dll');
  ForceDirectories(Dir + '/dlssnr-amd');
  WritePEImportTestStub(Dir + '/dlssnr-amd/helper.dll', False, 'd3d9.dll');
  AssertEquals('ReShade32.dll and dlssnr-amd/ are not scanned', Ord(gapiUnknown),
    Ord(DetectLegacyDirect3DApi(Dir + '/game.exe')));

  Fresh('deep_module');
  WritePEImportTestStub(Dir + '/game.exe', False, 'kernel32.dll');
  ForceDirectories(Dir + '/a/b');
  WritePEImportTestStub(Dir + '/a/b/deep.dll', False, 'd3d9.dll');
  AssertEquals('Only one folder level is scanned', Ord(gapiUnknown),
    Ord(DetectLegacyDirect3DApi(Dir + '/game.exe')));

  AssertEquals('Missing exe', Ord(gapiUnknown), Ord(DetectLegacyDirect3DApi(IsolatedHome + '/legacy_d3d/none.exe')));
end;

procedure WriteDlssNr32TestText(const APath, AText: string);
var
  SL: TStringList;
begin
  ForceDirectories(ExtractFileDir(APath));
  SL := TStringList.Create;
  try
    SL.Text := AText;
    SL.SaveToFile(APath);
  finally
    SL.Free;
  end;
end;

function ReadDlssNr32TestText(const APath: string): string;
var
  SL: TStringList;
begin
  Result := '';
  if not FileExists(APath) then Exit;
  SL := TStringList.Create;
  try
    SL.LoadFromFile(APath);
    Result := Trim(SL.Text);
  finally
    SL.Free;
  end;
end;

// A minimal DLSSNR-AMD i686 package (dlss-nr-rdna3-i686) and extracted models
procedure SetupDlssNr32TestRuntime;
var
  Base, Rt: string;
begin
  Base := IsolatedHome + '/.local/share/goverlay/';
  Rt := Base + 'dlss-nr-rdna3-i686/';
  WriteDlssNr32TestText(Rt + 'goverlay.vars', 'OPTISCALER_DLSSNR_VERSION=v0.0.9-linux-rdna3');
  WriteDlssNr32TestText(Rt + 'reshade/ReShade.ini', '[GENERAL]' + LineEnding + 'EffectSearchPaths=.\reshade-shaders\Shaders');
  WriteDlssNr32TestText(Rt + 'reshade/ReShadePreset.ini', 'GENERIC_PRESET');
  WriteDlssNr32TestText(Rt + 'reshade/ReShade-LICENSE.md', 'license');
  WriteDlssNr32TestText(Rt + 'reshade/dlssnr_amd.addon32', 'ADDON32_FP');
  WriteDlssNr32TestText(Rt + 'reshade/dxgi.dll', 'RESHADE_FEEDER_DXGI');
  WriteDlssNr32TestText(Rt + 'reshade/reshade-shaders/Shaders/test.fx', 'shader');
  WriteDlssNr32TestText(Rt + 'vulkan/ReShade32.dll', 'RESHADE32_LAYER');
  WriteDlssNr32TestText(Rt + 'vulkan/vulkan-1.dll', 'VULKAN_LOADER');
  WriteDlssNr32TestText(Rt + 'vulkan/winevulkan.dll', 'WINEVULKAN');
  WriteDlssNr32TestText(Rt + 'vulkan/ReShadePreset-d3d9.ini', 'D3D9_PRESET');
  WriteDlssNr32TestText(Rt + 'vulkan/vk-override/implicit_layer/ReShade32.json', '{}');
  WriteDlssNr32TestText(Rt + 'int4/reshade/dlssnr_amd.addon32', 'ADDON32_INT4');
  WriteDlssNr32TestText(Rt + 'dlssnr-amd/shaders/nr.spv', 'spirv');
  WriteDlssNr32TestText(Rt + 'ini/dlssnr-amd-addon.ini',
    '; add-on settings' + LineEnding +
    '[DlssNr]' + LineEnding +
    'Enabled=true' + LineEnding +
    'Passes=1' + LineEnding +
    'WorkingScale=1.000' + LineEnding +
    'SkinProtection=false' + LineEnding +
    '' + LineEnding +
    '[Network]' + LineEnding +
    '; which network NR runs' + LineEnding +
    'Model = CC_SMALL_FP8' + LineEnding +
    'OptimizedLayers = 3' + LineEnding +
    '' + LineEnding +
    '[Preprocess]' + LineEnding +
    'Enabled = 0' + LineEnding +
    '' + LineEnding +
    '[RenoDX]' + LineEnding +
    'Enabled = 0' + LineEnding +
    'NRHookPoint = 2' + LineEnding +
    'NRPasses = 1');
  WriteDlssNr32TestText(Base + 'dlss-nr-models/CC_SILVER_AARDWOLD.bin', 'SILVER_WEIGHTS');
  WriteDlssNr32TestText(Base + 'dlss-nr-models/CC_SMALL_FP8.bin', 'SMALL_WEIGHTS');
end;

function SameDlssNr32TestFile(const AFirst, ASecond: string): Boolean;
var
  A, B: TMemoryStream;
begin
  Result := False;
  if not (FileExists(AFirst) and FileExists(ASecond)) then Exit;
  A := TMemoryStream.Create;
  B := TMemoryStream.Create;
  try
    A.LoadFromFile(AFirst);
    B.LoadFromFile(ASecond);
    Result := (A.Size = B.Size) and CompareMem(A.Memory, B.Memory, A.Size);
  finally
    B.Free;
    A.Free;
  end;
end;

// A 32-bit PE standing in for a DXVK d3d8.dll; ATag makes builds tell apart
procedure WriteDxvkD3D8TestStub(const APath, ATag: string; AIs64Bit: Boolean = False);
begin
  ForceDirectories(ExtractFileDir(APath));
  WritePEImportTestStub(APath, AIs64Bit, ATag + '.dll');
end;

procedure CopyBgmodForDlssNr32Test(const ACfgDir: string);
var
  Proc: TProcess;
begin
  ForceDirectories(ACfgDir);
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(ACfgDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(ACfgDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;
  WriteDlssNr32TestText(ACfgDir + '/mock_runner.sh',
    '#!' + FindTestHelperExecutable('sh') + LineEnding +
    'env > "' + ACfgDir + '/env.txt"' + LineEnding +
    'exit 0');
  fpChmod(PChar(ACfgDir + '/mock_runner.sh'), &755);
end;

// Runs bgmod as Steam would (runner, then its arguments) without inherited
// Wine overrides; AExtraEnv entries are added to the environment.
function RunBgmodForDlssNr32Test(const ACfgDir, AGameDir: string;
  const AArgs: array of string; const AExtraEnv: array of string): Integer;
var
  Proc: TProcess;
  EnvStr: string;
  i: Integer;
begin
  if FileExists(ACfgDir + '/env.txt') then
    DeleteFile(ACfgDir + '/env.txt');
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := ACfgDir + '/bgmod';
    Proc.Parameters.Add(ACfgDir + '/mock_runner.sh');
    for i := 0 to High(AArgs) do
      Proc.Parameters.Add(AArgs[i]);
    Proc.Options := [poWaitOnExit];
    Proc.CurrentDirectory := AGameDir;
    for i := 1 to GetEnvironmentVariableCount do
    begin
      EnvStr := GetEnvironmentString(i);
      // Wine settings and Proton/DXVK lookups come only from the test itself
      if (Pos('WINEDLLOVERRIDES=', UpperCase(EnvStr)) <> 1) and
         (Pos('WINE_D3D_CONFIG=', UpperCase(EnvStr)) <> 1) and
         (Pos('PROTONPATH=', UpperCase(EnvStr)) <> 1) and
         (Pos('STEAM_COMPAT_TOOL_PATHS=', UpperCase(EnvStr)) <> 1) and
         (Pos('PROTON_USE_WINED3D=', UpperCase(EnvStr)) <> 1) and
         (Pos('XDG_DATA_HOME=', UpperCase(EnvStr)) <> 1) then
        Proc.Environment.Add(EnvStr);
    end;
    Proc.Environment.Add('STEAM_COMPAT_INSTALL_PATH=' + AGameDir);
    for i := 0 to High(AExtraEnv) do
      Proc.Environment.Add(AExtraEnv[i]);
    Proc.Execute;
    Result := Proc.ExitStatus;
  finally
    Proc.Free;
  end;
end;

function DlssNr32TestEnvValue(const ACfgDir, AKey: string): string;
var
  SL: TStringList;
  i: Integer;
begin
  Result := '';
  if not FileExists(ACfgDir + '/env.txt') then Exit;
  SL := TStringList.Create;
  try
    SL.LoadFromFile(ACfgDir + '/env.txt');
    for i := 0 to SL.Count - 1 do
      if Pos(AKey + '=', SL[i]) = 1 then
        Exit(Copy(SL[i], Length(AKey) + 2, MaxInt));
  finally
    SL.Free;
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodDlssNr32BitDx8ReShadeRoute;
const
  RouteFiles: array[0..12] of string = ('ReShade32.dll', 'vulkan-1.dll', 'winevulkan.dll',
    'vk-override', 'reshade-shaders', 'ReShade.ini', 'ReShadePreset.ini', 'ReShade-LICENSE.md',
    'dlssnr_amd.addon32', 'dlssnr-amd', 'dlssnr-amd.ini', 'd3d8.dll', 'dlssnr-amd-install.txt');
var
  CfgDir, GameDir, ProtonDir, Exe, VarsFile, LogFile, Overrides: string;
  Ini: TIniFile;
  i: Integer;
begin
  EnsureBgmodBinary;
  SetupDlssNr32TestRuntime;
  CfgDir := IsolatedHome + '/.local/share/goverlay/gameconfig/DlssNr32Dx8Game';
  GameDir := IsolatedHome + '/games/Max Payne';
  CopyBgmodForDlssNr32Test(CfgDir);

  // Max Payne layout: Direct3D 8 comes from the renderer module in e2driver/
  Exe := GameDir + '/maxpayne.exe';
  ForceDirectories(GameDir + '/e2driver');
  WritePEImportTestStub(Exe, False, 'kernel32.dll');
  WritePEImportTestStub(GameDir + '/e2driver/e2_d3d8_driver_mfc.dll', False, 'd3d8.dll');
  WriteDlssNr32TestText(GameDir + '/savegame.txt', 'user data');

  // The Proton build launching the game, with DXVK's 32-bit d3d8.dll
  ProtonDir := IsolatedHome + '/compatibilitytools.d/proton-cachyos';
  WriteDlssNr32TestText(ProtonDir + '/proton', '#!/bin/sh');
  WriteDxvkD3D8TestStub(ProtonDir + '/files/lib/wine/dxvk/i386-windows/d3d8.dll', 'dxvk_launch');

  WriteDlssNr32TestText(CfgDir + '/bgmod.conf',
    '[Config]' + LineEnding +
    'SHOW_LAUNCH_SPLASH=0' + LineEnding +
    'GOVERLAY_OPTISCALER=1' + LineEnding +
    'UPSCALER_TYPE=4' + LineEnding +
    'DLSSNR_ARCH=2' + LineEnding +
    'DLL=dxgi.dll' + LineEnding +
    'TARGET_EXE=maxpayne.exe');
  // DLSS-NR settings saved in GOverlay
  WriteDlssNr32TestText(CfgDir + '/dlssnr-amd.ini',
    '[Network]' + LineEnding + 'Model = CC_SILVER_AARDWOLD' + LineEnding + 'OptimizedLayers = 3' + LineEnding +
    '[Preprocess]' + LineEnding + 'Enabled = 1' + LineEnding +
    '[RenoDX]' + LineEnding + 'Enabled = 1' + LineEnding + 'NRHookPoint = 0' + LineEnding +
    'NRResolutionScale = 0.75' + LineEnding + 'NRPasses = 2' + LineEnding +
    '[wilsjo2]' + LineEnding + 'RunBeforeSR = false' + LineEnding + 'Passes = 2' + LineEnding +
    'WorkingScale = 0.75' + LineEnding + 'SkinProtection = true');

  // 1. Install
  AssertEquals('bgmod exits cleanly', 0,
    RunBgmodForDlssNr32Test(CfgDir, GameDir, [ProtonDir + '/proton', 'waitforexitandrun', Exe], []));

  AssertEquals('ReShade32.dll from vulkan/', 'RESHADE32_LAYER', ReadDlssNr32TestText(GameDir + '/ReShade32.dll'));
  AssertEquals('Vulkan loader', 'VULKAN_LOADER', ReadDlssNr32TestText(GameDir + '/vulkan-1.dll'));
  AssertEquals('winevulkan', 'WINEVULKAN', ReadDlssNr32TestText(GameDir + '/winevulkan.dll'));
  AssertTrue('ReShade layer manifest', FileExists(GameDir + '/vk-override/implicit_layer/ReShade32.json'));
  AssertTrue('ReShade shaders', FileExists(GameDir + '/reshade-shaders/Shaders/test.fx'));
  AssertEquals('The D3D9 preset is the ReShadePreset.ini', 'D3D9_PRESET', ReadDlssNr32TestText(GameDir + '/ReShadePreset.ini'));
  AssertFalse('ReShadePreset-d3d9.ini is not copied as itself', FileExists(GameDir + '/ReShadePreset-d3d9.ini'));
  AssertEquals('The int4 add-on replaces the default one', 'ADDON32_INT4', ReadDlssNr32TestText(GameDir + '/dlssnr_amd.addon32'));
  AssertFalse('The reshade-feeder dxgi.dll is not part of this route', FileExists(GameDir + '/dxgi.dll'));
  AssertFalse('No OptiScaler in a 32-bit game', FileExists(GameDir + '/OptiScaler.dll'));
  AssertTrue('Runtime folder', FileExists(GameDir + '/dlssnr-amd/shaders/nr.spv'));
  AssertEquals('Models copied', 'SILVER_WEIGHTS', ReadDlssNr32TestText(GameDir + '/dlssnr-amd/CC_SILVER_AARDWOLD.bin'));
  AssertTrue('DXVK d3d8.dll from the launching Proton',
    SameDlssNr32TestFile(ProtonDir + '/files/lib/wine/dxvk/i386-windows/d3d8.dll', GameDir + '/d3d8.dll'));
  AssertTrue('Default ini copy for NR', FileExists(GameDir + '/dlssnr-amd/dlssnr-amd.default.ini'));

  Overrides := ReadDlssNr32TestText(GameDir + '/dlssnr-amd-install.txt');
  AssertTrue('Manifest lists files', Pos('ReShade32.dll', Overrides) > 0);
  AssertTrue('Manifest lists folders with /', Pos('vk-override/', Overrides) > 0);
  AssertTrue('Manifest lists d3d8.dll', Pos('d3d8.dll', Overrides) > 0);
  AssertTrue('Manifest lists the ReShade log', Pos('ReShade.log', Overrides) > 0);

  VarsFile := GameDir + '/goverlay.vars';
  Ini := TIniFile.Create(GameDir + '/dlssnr-amd.ini');
  try
    AssertEquals('Model from GOverlay', 'CC_SILVER_AARDWOLD', Ini.ReadString('Network', 'Model', ''));
    AssertEquals('Preprocess from GOverlay', '1', Ini.ReadString('Preprocess', 'Enabled', ''));
    AssertEquals('RenoDX from GOverlay', '1', Ini.ReadString('RenoDX', 'Enabled', ''));
    AssertEquals('NRPasses from GOverlay', '2', Ini.ReadString('RenoDX', 'NRPasses', ''));
    AssertEquals('New key added to its section', '0.75', Ini.ReadString('RenoDX', 'NRResolutionScale', ''));
    AssertEquals('NRHookPoint is OptiScaler-only: the add-on keeps its own', '2', Ini.ReadString('RenoDX', 'NRHookPoint', ''));
    AssertEquals('[wilsjo2] Passes -> [DlssNr]', '2', Ini.ReadString('DlssNr', 'Passes', ''));
    AssertEquals('[wilsjo2] WorkingScale -> [DlssNr]', '0.75', Ini.ReadString('DlssNr', 'WorkingScale', ''));
    AssertEquals('[wilsjo2] SkinProtection -> [DlssNr]', 'true', Ini.ReadString('DlssNr', 'SkinProtection', ''));
    AssertEquals('RunBeforeSR has no ReShade-route key', '', Ini.ReadString('DlssNr', 'RunBeforeSR', ''));
  finally
    Ini.Free;
  end;
  AssertTrue('Add-on ini comments kept', Pos('; which network NR runs', ReadDlssNr32TestText(GameDir + '/dlssnr-amd.ini')) > 0);

  Overrides := ReadDlssNr32TestText(VarsFile);
  AssertTrue('Route recorded', Pos('dlssnrroute=reshade-dx9', Overrides) > 0);
  AssertTrue('Runtime version recorded', Pos('dlssnrruntime=v0.0.9-linux-rdna3', Overrides) > 0);
  AssertTrue('Direct3D version recorded', Pos('dlssnrapi=DirectX 8', Overrides) > 0);
  AssertTrue('Upscaler type recorded', Pos('upscalertype=4', Overrides) > 0);

  Overrides := DlssNr32TestEnvValue(CfgDir, 'WINEDLLOVERRIDES');
  AssertTrue('winevulkan override', Pos('winevulkan=n,b', Overrides) > 0);
  AssertTrue('vulkan-1 override', Pos('vulkan-1=n,b', Overrides) > 0);
  AssertTrue('d3d8 override for DXVK''s d3d8.dll', Pos('d3d8=n,b', Overrides) > 0);
  AssertTrue('No OptiScaler proxy override', Pos('dxgi=', Overrides) = 0);
  AssertEquals('wined3d without 3D', 'renderer=gdi', DlssNr32TestEnvValue(CfgDir, 'WINE_D3D_CONFIG'));
  AssertEquals('No int4 Vulkan layer without the int4 weights', 0,
    Pos('VK_LAYER_DLSSNR_int4', DlssNr32TestEnvValue(CfgDir, 'VK_INSTANCE_LAYERS')));

  // 2. Up to date: nothing is copied again, changes made in game are kept
  WriteDlssNr32TestText(GameDir + '/ReShade.ini', 'CHANGED_IN_GAME');
  Ini := TIniFile.Create(GameDir + '/dlssnr-amd.ini');
  try
    Ini.WriteString('DlssNr', 'Intensity', '0.500');
  finally
    Ini.Free;
  end;
  FileSetDate(CfgDir + '/dlssnr-amd.ini', DateTimeToFileDate(Now - 1));
  // Proton updated: its DXVK d3d8.dll changed
  WriteDxvkD3D8TestStub(ProtonDir + '/files/lib/wine/dxvk/i386-windows/d3d8.dll', 'dxvk_launch_updated_build');
  AssertEquals('second run exits cleanly', 0,
    RunBgmodForDlssNr32Test(CfgDir, GameDir, [ProtonDir + '/proton', 'waitforexitandrun', Exe], []));
  LogFile := IsolatedHome + '/.local/share/goverlay/logs/DlssNr32Dx8Game/bgmod.log';
  AssertTrue('Log says the route is up to date',
    Pos('DLSS-NR ReShade route in game directory is already up to date', ReadDlssNr32TestText(LogFile)) > 0);
  AssertEquals('Files are not copied again', 'CHANGED_IN_GAME', ReadDlssNr32TestText(GameDir + '/ReShade.ini'));
  AssertTrue('d3d8.dll follows the updated Proton build',
    SameDlssNr32TestFile(ProtonDir + '/files/lib/wine/dxvk/i386-windows/d3d8.dll', GameDir + '/d3d8.dll'));
  AssertTrue('Overrides still exported', Pos('vulkan-1=n,b', DlssNr32TestEnvValue(CfgDir, 'WINEDLLOVERRIDES')) > 0);

  // 3. Settings saved in GOverlay after that are applied, in-game changes kept
  WriteDlssNr32TestText(CfgDir + '/dlssnr-amd.ini',
    '[Network]' + LineEnding + 'Model = CC_SMALL_FP8' + LineEnding +
    '[wilsjo2]' + LineEnding + 'Passes = 3');
  FileSetDate(CfgDir + '/dlssnr-amd.ini', DateTimeToFileDate(Now + 1));
  AssertEquals('third run exits cleanly', 0,
    RunBgmodForDlssNr32Test(CfgDir, GameDir, [ProtonDir + '/proton', 'waitforexitandrun', Exe], []));
  Ini := TIniFile.Create(GameDir + '/dlssnr-amd.ini');
  try
    AssertEquals('Newer GOverlay model applied', 'CC_SMALL_FP8', Ini.ReadString('Network', 'Model', ''));
    AssertEquals('Newer GOverlay passes applied', '3', Ini.ReadString('DlssNr', 'Passes', ''));
    AssertEquals('In-game change kept', '0.500', Ini.ReadString('DlssNr', 'Intensity', ''));
  finally
    Ini.Free;
  end;

  // 4. DLSS-NR turned off in GOverlay: the route is removed, the game is not touched
  WriteDlssNr32TestText(CfgDir + '/bgmod.conf',
    '[Config]' + LineEnding +
    'SHOW_LAUNCH_SPLASH=0' + LineEnding +
    'GOVERLAY_OPTISCALER=0' + LineEnding +
    'UPSCALER_TYPE=4' + LineEnding +
    'TARGET_EXE=maxpayne.exe');
  AssertEquals('fourth run exits cleanly', 0,
    RunBgmodForDlssNr32Test(CfgDir, GameDir, [ProtonDir + '/proton', 'waitforexitandrun', Exe], []));
  for i := 0 to High(RouteFiles) do
    AssertFalse('Removed: ' + RouteFiles[i],
      FileExists(GameDir + '/' + RouteFiles[i]) or DirectoryExists(GameDir + '/' + RouteFiles[i]));
  AssertTrue('Game exe kept', FileExists(Exe));
  AssertTrue('Renderer module kept', FileExists(GameDir + '/e2driver/e2_d3d8_driver_mfc.dll'));
  AssertTrue('User files kept', FileExists(GameDir + '/savegame.txt'));
  AssertFalse('Route marker removed', Pos('dlssnrroute', ReadDlssNr32TestText(VarsFile)) > 0);
  AssertEquals('No overrides once removed', '', DlssNr32TestEnvValue(CfgDir, 'WINEDLLOVERRIDES'));
  AssertEquals('No wined3d setting once removed', '', DlssNr32TestEnvValue(CfgDir, 'WINE_D3D_CONFIG'));
end;

// Raw bytes, without the line ending TStringList adds (checksum fixtures)
procedure WriteDerivedNetworkTestBytes(const APath: string; const AData: AnsiString);
var
  Stream: TFileStream;
begin
  ForceDirectories(ExtractFileDir(APath));
  Stream := TFileStream.Create(APath, fmCreate);
  try
    if AData <> '' then
      Stream.WriteBuffer(AData[1], Length(AData));
  finally
    Stream.Free;
  end;
end;

function ReadDerivedNetworkTestBytes(const APath: string): AnsiString;
var
  Stream: TFileStream;
begin
  Result := '';
  if not FileExists(APath) then Exit;
  Stream := TFileStream.Create(APath, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Result, Stream.Size);
    if Stream.Size > 0 then
      Stream.ReadBuffer(Result[1], Stream.Size);
  finally
    Stream.Free;
  end;
end;

procedure TOptiScalerIniTests.TestMakeDlssNrDerivedNetworks;
const
  SHA_EXP = 'f4f1e1400d3ed6cf5041275a0e48d274374b4bd410a74c7304e16ca023a207e7';   // 'SMALL+EXP'
  SHA_OPT = '700dda2c388780d57d16df0aea9793a639493a3f1a3e8b7939d4079a6ec29404';   // 'SILVER+OPT'
  SHA_INT4 = '7d8b105d5c3861f4e4d073748adc894fe28b91c33e0bc96ce3d899f8f7d286b9';  // 'SILVER+OPT+INT4'
  // experimental_weights.py "apply PACK DELTA OUT", reduced to OUT = PACK + '+' + DELTA
  APPLY_STUB = 'import sys' + LineEnding +
    '_, mode, pack, delta, out = sys.argv' + LineEnding +
    'open(out, "wb").write(open(pack, "rb").read() + b"+" + open(delta, "rb").read())';
var
  Base, Models, Rt, Marker: string;
begin
  Base := IsolatedHome + '/derived_networks/';
  Models := Base + 'models/';
  Rt := Base + 'runtime/';
  WriteDerivedNetworkTestBytes(Models + 'CC_SMALL_FP8.bin', 'SMALL');
  WriteDerivedNetworkTestBytes(Models + 'CC_SILVER_AARDWOLD.bin', 'SILVER');
  WriteDlssNr32TestText(Rt + 'experimental/experimental_weights.py', APPLY_STUB);
  WriteDerivedNetworkTestBytes(Rt + 'experimental/dlssnr-small-experimental.delta', 'EXP');
  WriteDlssNr32TestText(Rt + 'experimental/CC_SMALL_FP8_EXPERIMENTAL.bin.sha256',
    SHA_EXP + '  CC_SMALL_FP8_EXPERIMENTAL.bin');
  WriteDlssNr32TestText(Rt + 'optimized/experimental_weights.py', APPLY_STUB);
  WriteDerivedNetworkTestBytes(Rt + 'optimized/dlssnr-optimized.delta', 'OPT');
  WriteDlssNr32TestText(Rt + 'optimized/CC_SILVER_AARDWOLD_OPTIMIZED.bin.sha256',
    SHA_OPT + '  CC_SILVER_AARDWOLD_OPTIMIZED.bin');
  // dlssnr-int4-weights OPTIMIZED TABLES OUT, reduced to OUT = OPTIMIZED + '+INT4'
  WriteDlssNr32TestText(Rt + 'int4/dlssnr-int4-weights',
    '#!' + FindTestHelperExecutable('sh') + LineEnding + 'cat "$1" > "$3" && printf "+INT4" >> "$3"');
  fpChmod(PChar(Rt + 'int4/dlssnr-int4-weights'), &755);
  WriteDerivedNetworkTestBytes(Rt + 'int4/dlssnr-amd/int4-ultra/table.fix.bin', 'T');
  WriteDlssNr32TestText(Rt + 'int4/CC_SILVER_AARDWOLD_OPTIMIZED_INT4.bin.sha256',
    SHA_INT4 + '  CC_SILVER_AARDWOLD_OPTIMIZED_INT4.bin');

  // A runtime without the package files is passed over
  AssertTrue('Every network is made', MakeDlssNrDerivedNetworks(Models, [Base + 'no-runtime', Rt]));
  AssertEquals('CC_SMALL_FP8_EXPERIMENTAL from CC_SMALL_FP8', 'SMALL+EXP',
    ReadDerivedNetworkTestBytes(Models + 'CC_SMALL_FP8_EXPERIMENTAL.bin'));
  AssertEquals('CC_SILVER_AARDWOLD_OPTIMIZED from CC_SILVER_AARDWOLD', 'SILVER+OPT',
    ReadDerivedNetworkTestBytes(Models + 'CC_SILVER_AARDWOLD_OPTIMIZED.bin'));
  AssertEquals('The int4 weights from CC_SILVER_AARDWOLD_OPTIMIZED', 'SILVER+OPT+INT4',
    ReadDerivedNetworkTestBytes(Models + 'CC_SILVER_AARDWOLD_OPTIMIZED_INT4.bin'));
  AssertFalse('No part file left', FileExists(Models + 'CC_SMALL_FP8_EXPERIMENTAL.bin.part'));
  Marker := ReadDlssNr32TestText(Models + 'derived-networks.vars');
  AssertTrue('Checksums recorded', (Pos('CC_SMALL_FP8_EXPERIMENTAL=' + SHA_EXP, Marker) > 0) and
    (Pos('CC_SILVER_AARDWOLD_OPTIMIZED_INT4=' + SHA_INT4, Marker) > 0));

  // Made once: a later call does not run the tools again
  WriteDlssNr32TestText(Rt + 'experimental/experimental_weights.py', 'import sys' + LineEnding + 'sys.exit(1)');
  WriteDlssNr32TestText(Rt + 'int4/dlssnr-int4-weights', '#!' + FindTestHelperExecutable('sh') + LineEnding + 'exit 1');
  AssertTrue('Networks made before are kept', MakeDlssNrDerivedNetworks(Models, [Rt]));
  AssertEquals('Experimental network kept', 'SMALL+EXP',
    ReadDerivedNetworkTestBytes(Models + 'CC_SMALL_FP8_EXPERIMENTAL.bin'));
  AssertEquals('Int4 weights kept', 'SILVER+OPT+INT4',
    ReadDerivedNetworkTestBytes(Models + 'CC_SILVER_AARDWOLD_OPTIMIZED_INT4.bin'));

  // A newer package names another checksum: made again, and removed when the
  // result does not match, so the game greys it out instead of running it
  WriteDlssNr32TestText(Rt + 'experimental/experimental_weights.py', APPLY_STUB);
  WriteDlssNr32TestText(Rt + 'experimental/CC_SMALL_FP8_EXPERIMENTAL.bin.sha256',
    StringOfChar('0', 64) + '  CC_SMALL_FP8_EXPERIMENTAL.bin');
  AssertFalse('A network with the wrong checksum is reported', MakeDlssNrDerivedNetworks(Models, [Rt]));
  AssertFalse('A network with the wrong checksum is not kept', FileExists(Models + 'CC_SMALL_FP8_EXPERIMENTAL.bin'));
  AssertEquals('Its record goes with it', 0,
    Pos('CC_SMALL_FP8_EXPERIMENTAL=', ReadDlssNr32TestText(Models + 'derived-networks.vars')));
  AssertTrue('The other networks stay', FileExists(Models + 'CC_SILVER_AARDWOLD_OPTIMIZED_INT4.bin'));

  // CC_SILVER_AARDWOLD_OPTIMIZED cannot be made for a newer package: its int4
  // weights, made from it, go too
  WriteDlssNr32TestText(Rt + 'optimized/CC_SILVER_AARDWOLD_OPTIMIZED.bin.sha256',
    StringOfChar('1', 64) + '  CC_SILVER_AARDWOLD_OPTIMIZED.bin');
  MakeDlssNrDerivedNetworks(Models, [Rt]);
  AssertFalse('Optimized network removed', FileExists(Models + 'CC_SILVER_AARDWOLD_OPTIMIZED.bin'));
  AssertFalse('Its int4 weights removed', FileExists(Models + 'CC_SILVER_AARDWOLD_OPTIMIZED_INT4.bin'));

  // Without CC_SMALL_FP8 (the 310.8.0 DLL has only CC_SILVER_AARDWOLD) there
  // is nothing to make CC_SMALL_FP8_EXPERIMENTAL from, which is no failure
  DeleteFile(Models + 'CC_SMALL_FP8.bin');
  DeleteFile(Models + 'CC_SILVER_AARDWOLD.bin');
  AssertTrue('Nothing to make without the models', MakeDlssNrDerivedNetworks(Models, [Rt]));
  AssertFalse('No experimental network without CC_SMALL_FP8', FileExists(Models + 'CC_SMALL_FP8_EXPERIMENTAL.bin'));
end;

procedure TOptiScalerIniTests.TestMakeDlssNrDerivedNetworks010Hotfix;
const
  APPLY_STUB =
    'import sys' + LineEnding +
    'assert sys.argv[1] == "apply"' + LineEnding +
    'data = open(sys.argv[2], "rb").read() + b"+" + open(sys.argv[3], "rb").read()' + LineEnding +
    'open(sys.argv[4], "wb").write(data)' + LineEnding;
  // sha256("SMALL+OPT"), sha256("SMALL+OPT+INT4"), sha256("SMALL+OPT+SINK")
  SHA_SMALL_OPT  = '8f769e13b028aa117be0d529214d97da7a8edbbc997cf12553ac64dc27b0f5bf';
  SHA_SMALL_INT4 = '54bd6460b2895db84ba94fc8f38d9d6ce839bc0d8e94c61afd061e0fd2c4dab7';
  SHA_SMALL_SINK = '45a8d94f9132ad9381e8fb3c4f2ecc80749ab6266d9922ce040ced2685e62e61';
  // sha256("SILVER+OPT"), sha256("SILVER+OPT+INT4")
  SHA_SILVER_OPT  = '700dda2c388780d57d16df0aea9793a639493a3f1a3e8b7939d4079a6ec29404';
  SHA_SILVER_INT4 = '7d8b105d5c3861f4e4d073748adc894fe28b91c33e0bc96ce3d899f8f7d286b9';
var
  Base, Models, Rt: string;
begin
  Base := IsolatedHome + '/derived_010/';
  Models := Base + 'models/';
  Rt := Base + 'runtime/';
  WriteDerivedNetworkTestBytes(Models + 'CC_SMALL_FP8.bin', 'SMALL');
  WriteDerivedNetworkTestBytes(Models + 'CC_SILVER_AARDWOLD.bin', 'SILVER');

  WriteDlssNr32TestText(Rt + 'CC_SMALL_FP8_OPTIMIZED/delta_weights.py', APPLY_STUB);
  WriteDerivedNetworkTestBytes(Rt + 'CC_SMALL_FP8_OPTIMIZED/CC_SMALL_FP8_OPTIMIZED.delta', 'OPT');
  WriteDlssNr32TestText(Rt + 'CC_SMALL_FP8_OPTIMIZED/CC_SMALL_FP8_OPTIMIZED.bin.sha256',
    SHA_SMALL_OPT + '  CC_SMALL_FP8_OPTIMIZED.bin');

  WriteDlssNr32TestText(Rt + 'CC_SILVER_AARDWOLD_OPTIMIZED/delta_weights.py', APPLY_STUB);
  WriteDerivedNetworkTestBytes(Rt + 'CC_SILVER_AARDWOLD_OPTIMIZED/CC_SILVER_AARDWOLD_OPTIMIZED.delta', 'OPT');
  WriteDlssNr32TestText(Rt + 'CC_SILVER_AARDWOLD_OPTIMIZED/CC_SILVER_AARDWOLD_OPTIMIZED.bin.sha256',
    SHA_SILVER_OPT + '  CC_SILVER_AARDWOLD_OPTIMIZED.bin');

  // dlssnr-int4-weights --network <NET> [--sink] <IN> <TABLES> <OUT>
  WriteDlssNr32TestText(Rt + 'int4/dlssnr-int4-weights',
    '#!' + FindTestHelperExecutable('sh') + LineEnding +
    'if [ "$3" = "--sink" ]; then' + LineEnding +
    '  cat "$4" > "$6" && printf "+SINK" >> "$6"' + LineEnding +
    'else' + LineEnding +
    '  cat "$3" > "$5" && printf "+INT4" >> "$5"' + LineEnding +
    'fi');
  fpChmod(PChar(Rt + 'int4/dlssnr-int4-weights'), &755);
  WriteDerivedNetworkTestBytes(Rt + 'int4/dlssnr-amd/CC_SMALL_FP8_OPTIMIZED-ultra/table.fix.bin', 'T');
  WriteDerivedNetworkTestBytes(Rt + 'int4/dlssnr-amd/CC_SILVER_AARDWOLD_OPTIMIZED-ultra/table.fix.bin', 'T');
  WriteDlssNr32TestText(Rt + 'int4/CC_SMALL_FP8_OPTIMIZED_INT4.bin.sha256',
    SHA_SMALL_INT4 + '  CC_SMALL_FP8_OPTIMIZED_INT4.bin');
  WriteDlssNr32TestText(Rt + 'int4/CC_SMALL_FP8_OPTIMIZED_INT4_SINK.bin.sha256',
    SHA_SMALL_SINK + '  CC_SMALL_FP8_OPTIMIZED_INT4_SINK.bin');
  WriteDlssNr32TestText(Rt + 'int4/CC_SILVER_AARDWOLD_OPTIMIZED_INT4.bin.sha256',
    SHA_SILVER_INT4 + '  CC_SILVER_AARDWOLD_OPTIMIZED_INT4.bin');

  AssertTrue('0.1.0-hotfix derived networks succeed', MakeDlssNrDerivedNetworks(Models, [Rt]));
  AssertEquals('CC_SMALL_FP8_OPTIMIZED made', 'SMALL+OPT',
    ReadDerivedNetworkTestBytes(Models + 'CC_SMALL_FP8_OPTIMIZED.bin'));
  AssertEquals('CC_SMALL_FP8_OPTIMIZED_INT4 made', 'SMALL+OPT+INT4',
    ReadDerivedNetworkTestBytes(Models + 'CC_SMALL_FP8_OPTIMIZED_INT4.bin'));
  AssertEquals('CC_SMALL_FP8_OPTIMIZED_INT4_SINK made', 'SMALL+OPT+SINK',
    ReadDerivedNetworkTestBytes(Models + 'CC_SMALL_FP8_OPTIMIZED_INT4_SINK.bin'));
  AssertEquals('CC_SILVER_AARDWOLD_OPTIMIZED made', 'SILVER+OPT',
    ReadDerivedNetworkTestBytes(Models + 'CC_SILVER_AARDWOLD_OPTIMIZED.bin'));
  AssertEquals('CC_SILVER_AARDWOLD_OPTIMIZED_INT4 made', 'SILVER+OPT+INT4',
    ReadDerivedNetworkTestBytes(Models + 'CC_SILVER_AARDWOLD_OPTIMIZED_INT4.bin'));
end;

procedure TBgmodSupervisorTests.TestBgmodDlssNr32BitDerivedNetworks;
const
  Derived: array[0..2] of string = ('CC_SMALL_FP8_EXPERIMENTAL.bin', 'CC_SILVER_AARDWOLD_OPTIMIZED.bin',
    'CC_SILVER_AARDWOLD_OPTIMIZED_INT4.bin');
var
  Base, Rt, CfgDir, GameDir, Exe: string;
  Ini: TIniFile;
  d: Integer;
begin
  EnsureBgmodBinary;
  SetupDlssNr32TestRuntime;
  Base := IsolatedHome + '/.local/share/goverlay/';
  Rt := Base + 'dlss-nr-rdna3-i686/';
  CfgDir := Base + 'gameconfig/DlssNr32Derived';
  GameDir := IsolatedHome + '/games/Derived Networks';
  CopyBgmodForDlssNr32Test(CfgDir);
  Exe := GameDir + '/game.exe';
  ForceDirectories(GameDir);
  WritePEImportTestStub(Exe, False, 'd3d9.dll');
  WriteDlssNr32TestText(CfgDir + '/bgmod.conf',
    '[Config]' + LineEnding +
    'SHOW_LAUNCH_SPLASH=0' + LineEnding +
    'GOVERLAY_OPTISCALER=1' + LineEnding +
    'UPSCALER_TYPE=4' + LineEnding +
    'DLSSNR_ARCH=2' + LineEnding +
    'DLL=dxgi.dll' + LineEnding +
    'TARGET_EXE=game.exe');
  WriteDlssNr32TestText(CfgDir + '/dlssnr-amd.ini', '[Network]' + LineEnding + 'Model = CC_SILVER_AARDWOLD_OPTIMIZED');

  try
    // Networks GOverlay made, and the runtime's int4 layers
    for d := 0 to High(Derived) do
      WriteDlssNr32TestText(Base + 'dlss-nr-models/' + Derived[d], 'MADE_' + Derived[d]);
    WriteDlssNr32TestText(Rt + 'int4/dlssnr-amd/int4/layer/VkLayer_dlssnr_int4_32.json', '{}');
    WriteDlssNr32TestText(Rt + 'int4/dlssnr-amd/int4/settings.txt', 'balanced');
    WriteDlssNr32TestText(Rt + 'int4/dlssnr-amd/int4/swin/q.fix.bin', 'restore table');
    WriteDlssNr32TestText(Rt + 'int4/dlssnr-amd/int4-performance/settings.txt', 'performance');
    WriteDlssNr32TestText(Rt + 'int4/dlssnr-amd/int4-ultra/settings.txt', 'ultra performance');
    WriteDlssNr32TestText(Rt + 'int4/dlssnr-amd/int4-ultra/vit/m.mu.bin', 'restore table');

    AssertEquals('bgmod exits cleanly', 0,
      RunBgmodForDlssNr32Test(CfgDir, GameDir, [Exe], ['VK_INSTANCE_LAYERS=VK_LAYER_user']));
    for d := 0 to High(Derived) do
      AssertEquals(Derived[d] + ' installed', 'MADE_' + Derived[d],
        ReadDlssNr32TestText(GameDir + '/dlssnr-amd/' + Derived[d]));
    AssertEquals('Balanced int4 level', 'balanced', ReadDlssNr32TestText(GameDir + '/dlssnr-amd/int4/settings.txt'));
    AssertEquals('Performance int4 level', 'performance',
      ReadDlssNr32TestText(GameDir + '/dlssnr-amd/int4-performance/settings.txt'));
    AssertEquals('Ultra Performance int4 level', 'ultra performance',
      ReadDlssNr32TestText(GameDir + '/dlssnr-amd/int4-ultra/settings.txt'));
    AssertTrue('int4 Vulkan layer', FileExists(GameDir + '/dlssnr-amd/int4/layer/VkLayer_dlssnr_int4_32.json'));
    AssertFalse('Restore tables stay in the package',
      FileExists(GameDir + '/dlssnr-amd/int4/swin/q.fix.bin') or FileExists(GameDir + '/dlssnr-amd/int4-ultra/vit/m.mu.bin'));
    Ini := TIniFile.Create(GameDir + '/dlssnr-amd.ini');
    try
      AssertEquals('The chosen derived network is kept', 'CC_SILVER_AARDWOLD_OPTIMIZED',
        Ini.ReadString('Network', 'Model', ''));
    finally
      Ini.Free;
    end;
    AssertTrue('int4 layer folder on the layer path',
      Pos(GameDir + '/dlssnr-amd/int4/layer', DlssNr32TestEnvValue(CfgDir, 'VK_ADD_LAYER_PATH')) > 0);
    AssertEquals('int4 layer added to the user''s layers', 'VK_LAYER_user:VK_LAYER_DLSSNR_int4',
      DlssNr32TestEnvValue(CfgDir, 'VK_INSTANCE_LAYERS'));

    // A network GOverlay makes later reaches the installed route at the next launch
    DeleteFile(GameDir + '/dlssnr-amd/CC_SMALL_FP8_EXPERIMENTAL.bin');
    AssertEquals('bgmod exits cleanly again', 0, RunBgmodForDlssNr32Test(CfgDir, GameDir, [Exe], []));
    AssertTrue('The route is not reinstalled',
      Pos('already up to date', ReadDlssNr32TestText(Base + 'logs/DlssNr32Derived/bgmod.log')) > 0);
    AssertEquals('The network is copied in', 'MADE_CC_SMALL_FP8_EXPERIMENTAL.bin',
      ReadDlssNr32TestText(GameDir + '/dlssnr-amd/CC_SMALL_FP8_EXPERIMENTAL.bin'));
  finally
    for d := 0 to High(Derived) do
      DeleteFile(Base + 'dlss-nr-models/' + Derived[d]);
    DeleteDirectory(Rt + 'int4/dlssnr-amd', False);
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodDlssNr010HotfixAndHelixSrCustomDeploy;
const
  HotfixDerived: array[0..2] of string = (
    'CC_SMALL_FP8_OPTIMIZED.bin',
    'CC_SMALL_FP8_OPTIMIZED_INT4.bin',
    'CC_SMALL_FP8_OPTIMIZED_INT4_SINK.bin'
  );
var
  Base, Rt, CfgDir, GameDir, Exe: string;
  HelixDir, HelixCfgDir, HelixGameDir, HelixExe: string;
  Ini: TIniFile;
  d: Integer;
begin
  EnsureBgmodBinary;
  SetupDlssNr32TestRuntime;
  Base := IsolatedHome + '/.local/share/goverlay/';
  Rt := Base + 'dlss-nr-rdna3-i686/';
  CfgDir := Base + 'gameconfig/DlssNr010Hotfix';
  GameDir := IsolatedHome + '/games/DlssNr010Hotfix';
  CopyBgmodForDlssNr32Test(CfgDir);
  Exe := GameDir + '/game.exe';
  ForceDirectories(GameDir);
  WritePEImportTestStub(Exe, False, 'd3d9.dll');
  WriteDlssNr32TestText(CfgDir + '/bgmod.conf',
    '[Config]' + LineEnding +
    'SHOW_LAUNCH_SPLASH=0' + LineEnding +
    'GOVERLAY_OPTISCALER=1' + LineEnding +
    'UPSCALER_TYPE=4' + LineEnding +
    'DLSSNR_ARCH=2' + LineEnding +
    'DLL=dxgi.dll' + LineEnding +
    'TARGET_EXE=game.exe');
  WriteDlssNr32TestText(CfgDir + '/dlssnr-amd.ini',
    '[Network]' + LineEnding +
    'Model = CC_SMALL_FP8_OPTIMIZED' + LineEnding +
    '[wilsjo2]' + LineEnding +
    'FrameReuse = 1');

  try
    for d := 0 to High(HotfixDerived) do
      WriteDlssNr32TestText(Base + 'dlss-nr-models/' + HotfixDerived[d], 'MADE_' + HotfixDerived[d]);
    WriteDlssNr32TestText(Rt + 'int4/dlssnr-amd/int4/layer/VkLayer_dlssnr_int4_32.json', '{}');
    WriteDlssNr32TestText(Rt + 'int4/dlssnr-amd/CC_SMALL_FP8_OPTIMIZED-ultra/settings.txt', 'small-ultra');
    WriteDlssNr32TestText(Rt + 'int4/dlssnr-amd/CC_SILVER_AARDWOLD_OPTIMIZED-balanced/settings.txt', 'silver-balanced');

    AssertEquals('bgmod 0.1.0-hotfix exits cleanly', 0,
      RunBgmodForDlssNr32Test(CfgDir, GameDir, [Exe], []));
    for d := 0 to High(HotfixDerived) do
      AssertEquals(HotfixDerived[d] + ' installed', 'MADE_' + HotfixDerived[d],
        ReadDlssNr32TestText(GameDir + '/dlssnr-amd/' + HotfixDerived[d]));
    AssertEquals('CC_SMALL_FP8_OPTIMIZED-ultra settings copied', 'small-ultra',
      ReadDlssNr32TestText(GameDir + '/dlssnr-amd/CC_SMALL_FP8_OPTIMIZED-ultra/settings.txt'));
    AssertEquals('CC_SILVER_AARDWOLD_OPTIMIZED-balanced settings copied', 'silver-balanced',
      ReadDlssNr32TestText(GameDir + '/dlssnr-amd/CC_SILVER_AARDWOLD_OPTIMIZED-balanced/settings.txt'));
    AssertTrue('CC_SMALL_FP8_OPTIMIZED_INT4 activates VK_LAYER_DLSSNR_int4',
      Pos('VK_LAYER_DLSSNR_int4', DlssNr32TestEnvValue(CfgDir, 'VK_INSTANCE_LAYERS')) > 0);

    // Non-destructive OptiScaler/plugins check: stage openrr-amd.asi after initial install
    // and verify a subsequent bgmod launch preserves it while keeping dlssnr-amd up-to-date.
    WriteDlssNr32TestText(GameDir + '/OptiScaler/plugins/openrr-amd.asi', 'user_openrr');
    AssertEquals('bgmod 0.1.0-hotfix second launch exits cleanly', 0,
      RunBgmodForDlssNr32Test(CfgDir, GameDir, [Exe], []));
    AssertEquals('openrr-amd.asi preserved in OptiScaler/plugins', 'user_openrr',
      ReadDlssNr32TestText(GameDir + '/OptiScaler/plugins/openrr-amd.asi'));

    Ini := TIniFile.Create(GameDir + '/dlssnr-amd.ini');
    try
      AssertEquals('Model CC_SMALL_FP8_OPTIMIZED preserved', 'CC_SMALL_FP8_OPTIMIZED',
        Ini.ReadString('Network', 'Model', ''));
      AssertEquals('FrameReuse = 1 preserved in [DlssNr]', '1',
        Ini.ReadString('DlssNr', 'FrameReuse', ''));
    finally
      Ini.Free;
    end;
  finally
    for d := 0 to High(HotfixDerived) do
      DeleteFile(Base + 'dlss-nr-models/' + HotfixDerived[d]);
    DeleteDirectory(Rt + 'int4/dlssnr-amd', False);
  end;

  // Part B: HelixSR v3.4.1 OptiScaler/custom/HelixSR-FG and HLX FSR 4/ffx_vk deployment
  HelixDir := Base + 'optiscaler-helixsr/';
  HelixCfgDir := Base + 'gameconfig/HelixSrCustomDeploy';
  HelixGameDir := IsolatedHome + '/games/HelixSrCustomDeploy';
  CopyBgmodForDlssNr32Test(HelixCfgDir);
  HelixExe := HelixGameDir + '/game.exe';
  ForceDirectories(HelixGameDir);
  WritePEImportTestStub(HelixExe, True, 'd3d12.dll');
  WriteDlssNr32TestText(HelixDir + 'helixsr-scaler/OptiScaler.dll', 'HELIX_OPTISCALER');
  WriteDlssNr32TestText(HelixDir + 'helixsr-scaler/OptiScaler/custom/HelixSR-FG/helixsr_fg.dll', 'HELIX_FG_DLL');
  WriteDlssNr32TestText(HelixDir + 'helixsr-scaler/OptiScaler/custom/HLX FSR 4/ffx_vk/dummy.bin', 'HLX_FSR4_FFX');
  WriteDlssNr32TestText(HelixDir + 'HelixSR/helixsr.dll', 'HELIXSR_DLL');
  WriteDlssNr32TestText(HelixCfgDir + '/bgmod.conf',
    '[Config]' + LineEnding +
    'SHOW_LAUNCH_SPLASH=0' + LineEnding +
    'GOVERLAY_OPTISCALER=1' + LineEnding +
    'UPSCALER_TYPE=3' + LineEnding +
    'DLL=dxgi.dll' + LineEnding +
    'TARGET_EXE=game.exe');

  try
    AssertEquals('bgmod HelixSR exits cleanly', 0,
      RunBgmodForDlssNr32Test(HelixCfgDir, HelixGameDir, [HelixExe], []));
    AssertEquals('OptiScaler/custom/HelixSR-FG/helixsr_fg.dll deployed', 'HELIX_FG_DLL',
      ReadDlssNr32TestText(HelixGameDir + '/OptiScaler/custom/HelixSR-FG/helixsr_fg.dll'));
    AssertEquals('OptiScaler/custom/HLX FSR 4/ffx_vk/dummy.bin deployed', 'HLX_FSR4_FFX',
      ReadDlssNr32TestText(HelixGameDir + '/OptiScaler/custom/HLX FSR 4/ffx_vk/dummy.bin'));
  finally
    DeleteDirectory(HelixDir, False);
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodDlssNr32BitDx8FindsDxvkD3D8;
var
  Base, Steam, CfgDir, LogText, Chosen, Lib: string;
  SR: TSearchRec;
  SystemHasOne: Boolean;

  // A fresh Max Payne-like game; returns its folder
  function NewDx8Game(const AName: string): string;
  begin
    Result := IsolatedHome + '/games/dx8-' + AName;
    ForceDirectories(Result + '/e2driver');
    WritePEImportTestStub(Result + '/maxpayne.exe', False, 'kernel32.dll');
    WritePEImportTestStub(Result + '/e2driver/e2_d3d8_driver_mfc.dll', False, 'd3d8.dll');
  end;

  procedure Launch(const AGame: string; const AArgs: array of string; const AEnv: array of string);
  begin
    AssertEquals('bgmod exits cleanly', 0, RunBgmodForDlssNr32Test(CfgDir, AGame, AArgs, AEnv));
    LogText := ReadDlssNr32TestText(Base + 'logs/DlssNr32Dx8Lookup/bgmod.log');
  end;

  procedure SetAge(const APath: string; ADaysAgo: Double);
  begin
    FileSetDate(APath, DateTimeToFileDate(Now - ADaysAgo));
  end;

var
  Game: string;
begin
  EnsureBgmodBinary;
  SetupDlssNr32TestRuntime;
  Base := IsolatedHome + '/.local/share/goverlay/';
  Steam := IsolatedHome + '/.local/share/Steam/';
  CfgDir := Base + 'gameconfig/DlssNr32Dx8Lookup';
  CopyBgmodForDlssNr32Test(CfgDir);
  WriteDlssNr32TestText(CfgDir + '/bgmod.conf',
    '[Config]' + LineEnding +
    'SHOW_LAUNCH_SPLASH=0' + LineEnding +
    'GOVERLAY_OPTISCALER=1' + LineEnding +
    'UPSCALER_TYPE=4' + LineEnding +
    'DLSSNR_ARCH=2' + LineEnding +
    'DLL=dxgi.dll' + LineEnding +
    'TARGET_EXE=maxpayne.exe');

  // 1. No DXVK d3d8.dll anywhere: nothing installed, the game keeps Wine's own
  //    Direct3D 8 (renderer=gdi without DXVK would leave it without 3D). A
  //    system-wide Proton (a distribution package) would be found, so this
  //    part only runs without one.
  SystemHasOne := False;
  if FindFirst('/usr/share/steam/compatibilitytools.d/*', faDirectory, SR) = 0 then
  begin
    repeat
      if (SR.Name <> '.') and (SR.Name <> '..') and
         FileExists('/usr/share/steam/compatibilitytools.d/' + SR.Name + '/files/lib/wine/dxvk/i386-windows/d3d8.dll') then
        SystemHasOne := True;
    until FindNext(SR) <> 0;
    FindClose(SR);
  end;
  if not SystemHasOne then
  begin
    Game := NewDx8Game('nodxvk');
    Launch(Game, [Game + '/maxpayne.exe'], []);
    AssertFalse('No route without DXVK''s d3d8.dll', FileExists(Game + '/ReShade32.dll'));
    AssertFalse('No d3d8.dll', FileExists(Game + '/d3d8.dll'));
    AssertEquals('No wined3d setting', '', DlssNr32TestEnvValue(CfgDir, 'WINE_D3D_CONFIG'));
    AssertEquals('No overrides', '', DlssNr32TestEnvValue(CfgDir, 'WINEDLLOVERRIDES'));
    AssertTrue('Log says why', Pos('no DXVK d3d8.dll found', LogText) > 0);
  end;

  // 2. PROTONPATH (umu-launcher: Heroic, Lutris)
  WriteDxvkD3D8TestStub(IsolatedHome + '/umu/GE-Proton-umu/files/lib/wine/dxvk/i386-windows/d3d8.dll', 'dxvk_umu');
  Game := NewDx8Game('protonpath');
  Launch(Game, [Game + '/maxpayne.exe'], ['PROTONPATH=' + IsolatedHome + '/umu/GE-Proton-umu']);
  AssertTrue('d3d8.dll from PROTONPATH',
    SameDlssNr32TestFile(IsolatedHome + '/umu/GE-Proton-umu/files/lib/wine/dxvk/i386-windows/d3d8.dll', Game + '/d3d8.dll'));
  AssertTrue('Route installed', FileExists(Game + '/ReShade32.dll'));
  AssertTrue('Log names the source', Pos('(PROTONPATH)', LogText) > 0);

  // 3. Nothing in the launch: the newest installed build. Valve's Proton in a
  //    second Steam library is the newest; a newer d3d8.dll in a game folder,
  //    an older GE-Proton and a 64-bit DXVK build are not taken.
  Lib := IsolatedHome + '/library2';
  WriteDlssNr32TestText(Steam + 'steamapps/libraryfolders.vdf',
    '"libraryfolders"' + LineEnding + '{' + LineEnding +
    '  "0"' + LineEnding + '  {' + LineEnding + '    "path"    "' + IsolatedHome + '/.local/share/Steam"' + LineEnding + '  }' + LineEnding +
    '  "1"' + LineEnding + '  {' + LineEnding + '    "path"    "' + Lib + '"' + LineEnding + '  }' + LineEnding + '}');
  WriteDxvkD3D8TestStub(Steam + 'compatibilitytools.d/GE-Proton9-1/files/lib/wine/dxvk/i386-windows/d3d8.dll', 'dxvk_ge9');
  SetAge(Steam + 'compatibilitytools.d/GE-Proton9-1/files/lib/wine/dxvk/i386-windows/d3d8.dll', 30);
  WriteDxvkD3D8TestStub(Lib + '/steamapps/common/Proton - Experimental/files/lib/wine/dxvk/i386-windows/d3d8.dll', 'dxvk_experimental');
  SetAge(Lib + '/steamapps/common/Proton - Experimental/files/lib/wine/dxvk/i386-windows/d3d8.dll', 2);
  WriteDxvkD3D8TestStub(Lib + '/steamapps/common/Some Game/files/lib/wine/dxvk/i386-windows/d3d8.dll', 'not_proton');
  SetAge(Lib + '/steamapps/common/Some Game/files/lib/wine/dxvk/i386-windows/d3d8.dll', 0);
  WriteDxvkD3D8TestStub(IsolatedHome + '/.local/share/lutris/runtime/dxvk/dxvk-2.5/x32/d3d8.dll', 'dxvk_lutris_x64', True);
  SetAge(IsolatedHome + '/.local/share/lutris/runtime/dxvk/dxvk-2.5/x32/d3d8.dll', 0);
  Game := NewDx8Game('installed');
  Launch(Game, [Game + '/maxpayne.exe'], []);
  Chosen := Lib + '/steamapps/common/Proton - Experimental/files/lib/wine/dxvk/i386-windows/d3d8.dll';
  AssertTrue('Newest installed Proton''s d3d8.dll', SameDlssNr32TestFile(Chosen, Game + '/d3d8.dll'));
  AssertTrue('Log names the source', Pos('(the newest installed DXVK)', LogText) > 0);
  AssertTrue('d3d8 override', Pos('d3d8=n,b', DlssNr32TestEnvValue(CfgDir, 'WINEDLLOVERRIDES')) > 0);

  // A newer DXVK build in Lutris becomes the newest
  WriteDxvkD3D8TestStub(IsolatedHome + '/.local/share/lutris/runtime/dxvk/dxvk-2.6/x32/d3d8.dll', 'dxvk_lutris_26');
  Game := NewDx8Game('lutris');
  Launch(Game, [Game + '/maxpayne.exe'], []);
  AssertTrue('Newest DXVK release from Lutris',
    SameDlssNr32TestFile(IsolatedHome + '/.local/share/lutris/runtime/dxvk/dxvk-2.6/x32/d3d8.dll', Game + '/d3d8.dll'));

  // 4. PROTON_USE_WINED3D=1: the game never reaches Vulkan, nothing installed,
  //    and an earlier install is removed
  Launch(Game, [Game + '/maxpayne.exe'], ['PROTON_USE_WINED3D=1']);
  AssertFalse('Route removed under PROTON_USE_WINED3D', FileExists(Game + '/ReShade32.dll'));
  AssertFalse('Its d3d8.dll removed too', FileExists(Game + '/d3d8.dll'));
  AssertEquals('No wined3d setting', '', DlssNr32TestEnvValue(CfgDir, 'WINE_D3D_CONFIG'));
  AssertTrue('Log says why', Pos('PROTON_USE_WINED3D=1', LogText) > 0);
end;

procedure TBgmodSupervisorTests.TestBgmodDlssNr32BitDx9ReplacesEarlierInstalls;
var
  CfgDir, GameDir, Exe, Base, VarsText, Uninstaller: string;
  Proc: TProcess;
  EnvIndex: Integer;
begin
  EnsureBgmodBinary;
  SetupDlssNr32TestRuntime;
  Base := IsolatedHome + '/.local/share/goverlay/';
  CfgDir := Base + 'gameconfig/DlssNr32Dx9Game';
  GameDir := IsolatedHome + '/games/Space Marine';
  CopyBgmodForDlssNr32Test(CfgDir);
  Exe := GameDir + '/SpaceMarine.exe';
  ForceDirectories(GameDir);
  WritePEImportTestStub(Exe, False, 'd3d9.dll');

  WriteDlssNr32TestText(CfgDir + '/bgmod.conf',
    '[Config]' + LineEnding +
    'SHOW_LAUNCH_SPLASH=0' + LineEnding +
    'GOVERLAY_OPTISCALER=1' + LineEnding +
    'GOVERLAY_RESHADE=1' + LineEnding +
    'RESHADE_DLL=d3d9.dll' + LineEnding +
    'UPSCALER_TYPE=4' + LineEnding +
    'DLSSNR_ARCH=2' + LineEnding +
    'DLL=dxgi.dll' + LineEnding +
    'TARGET_EXE=SpaceMarine.exe');

  // Without the 32-bit runtime nothing is installed, not even the 64-bit
  // OptiScaler route (it cannot load into a 32-bit game)
  // bgmod falls back to the other architecture's runtime: hide both
  RenameFile(Base + 'dlss-nr-rdna3-i686', Base + 'dlss-nr-rdna3-i686.hidden');
  RenameFile(Base + 'dlss-nr-rdna4-i686', Base + 'dlss-nr-rdna4-i686.hidden');
  try
    WriteDlssNr32TestText(Base + 'dlss-nr-rdna3/optiscaler/OptiScaler.dll', 'OPTISCALER_NR_64');
    AssertEquals('run without runtime exits cleanly', 0, RunBgmodForDlssNr32Test(CfgDir, GameDir, [Exe], []));
    AssertFalse('No route without its runtime', FileExists(GameDir + '/ReShade32.dll'));
    AssertFalse('No 64-bit OptiScaler route either', FileExists(GameDir + '/OptiScaler.dll'));
    AssertTrue('Log names the missing runtime', Pos('32-bit DLSS-NR runtime',
      ReadDlssNr32TestText(Base + 'logs/DlssNr32Dx9Game/bgmod.log')) > 0);
  finally
    RenameFile(Base + 'dlss-nr-rdna3-i686.hidden', Base + 'dlss-nr-rdna3-i686');
    RenameFile(Base + 'dlss-nr-rdna4-i686.hidden', Base + 'dlss-nr-rdna4-i686');
  end;

  // Earlier installs: DLSSNR-AMD's own installer, GOverlay's 64-bit OptiScaler
  // route (from before GOverlay knew the game is 32-bit), GOverlay's ReShade
  WriteDlssNr32TestText(GameDir + '/dlssnr-amd-install.txt',
    'dlssnr-amd-install.txt' + LineEnding + 'ReShade32.dll' + LineEnding +
    'installer-only.txt' + LineEnding + 'dlssnr-amd/' + LineEnding + '../outside.txt' + LineEnding +
    'linked-shaders/');
  WriteDlssNr32TestText(GameDir + '/ReShade32.dll', 'FROM_INSTALLER');
  WriteDlssNr32TestText(GameDir + '/installer-only.txt', 'x');
  WriteDlssNr32TestText(GameDir + '/dlssnr-amd/old.bin', 'x');
  WriteDlssNr32TestText(IsolatedHome + '/games/outside.txt', 'must survive');
  // A folder in the manifest that the user turned into a link to shared files
  WriteDlssNr32TestText(IsolatedHome + '/shared-shaders/Shaders/keep.fx', 'shared');
  fpSymlink(PChar(IsolatedHome + '/shared-shaders'), PChar(GameDir + '/linked-shaders'));
  WriteDlssNr32TestText(GameDir + '/goverlay.vars',
    'upscalertype=4' + LineEnding + 'proxydll=dxgi.dll' + LineEnding + 'reshadeproxy=d3d9.dll');
  WriteDlssNr32TestText(GameDir + '/dxgi.dll', 'OPTISCALER_PROXY');
  WriteDlssNr32TestText(GameDir + '/OptiScaler.dll', 'x');
  WriteDlssNr32TestText(GameDir + '/OptiScaler.ini', 'x');
  WriteDlssNr32TestText(GameDir + '/d3d9.dll', 'GOVERLAY_RESHADE_PROXY');

  AssertEquals('bgmod exits cleanly', 0,
    RunBgmodForDlssNr32Test(CfgDir, GameDir, [Exe], ['WINE_D3D_CONFIG=csmt=0x1']));

  AssertFalse('Installer files removed by its manifest', FileExists(GameDir + '/installer-only.txt'));
  AssertFalse('Installer runtime folder replaced', FileExists(GameDir + '/dlssnr-amd/old.bin'));
  AssertTrue('Manifest entries outside the game folder are ignored', FileExists(IsolatedHome + '/games/outside.txt'));
  AssertFalse('A linked folder in the manifest is unlinked', FileExists(GameDir + '/linked-shaders/Shaders/keep.fx'));
  AssertTrue('What the link pointed to is kept', FileExists(IsolatedHome + '/shared-shaders/Shaders/keep.fx'));
  AssertFalse('OptiScaler route purged', FileExists(GameDir + '/OptiScaler.dll') or FileExists(GameDir + '/OptiScaler.ini'));
  AssertFalse('OptiScaler proxy purged', FileExists(GameDir + '/dxgi.dll'));
  AssertFalse('GOverlay ReShade proxy removed (the route has its own ReShade)', FileExists(GameDir + '/d3d9.dll'));
  AssertEquals('Route installed', 'RESHADE32_LAYER', ReadDlssNr32TestText(GameDir + '/ReShade32.dll'));
  AssertFalse('No d3d8.dll for a Direct3D 9 game', FileExists(GameDir + '/d3d8.dll'));
  VarsText := ReadDlssNr32TestText(GameDir + '/goverlay.vars');
  AssertTrue('Direct3D 9 recorded', Pos('dlssnrapi=DirectX 9', VarsText) > 0);
  AssertTrue('ReShade proxy marker removed', Pos('reshadeproxy', VarsText) = 0);
  AssertTrue('OptiScaler proxy marker removed', Pos('proxydll', VarsText) = 0);

  AssertEquals('Only the route''s overrides', 'winevulkan=n,b;vulkan-1=n,b',
    DlssNr32TestEnvValue(CfgDir, 'WINEDLLOVERRIDES'));
  AssertEquals('The user''s wined3d settings are kept', 'csmt=0x1;renderer=gdi',
    DlssNr32TestEnvValue(CfgDir, 'WINE_D3D_CONFIG'));

  // bgmod-uninstaller removes the route by its manifest
  Uninstaller := ExpandFileName(ExtractFilePath(GetBgmodBinaryPath) + 'bgmod-uninstaller');
  if FileExists(Uninstaller) then
  begin
    Proc := TProcess.Create(nil);
    try
      Proc.Executable := Uninstaller;
      // Launched like bgmod: it removes the mods, then runs the game
      Proc.Parameters.Add(CfgDir + '/mock_runner.sh');
      Proc.Parameters.Add(Exe);
      Proc.Options := [poWaitOnExit];
      Proc.CurrentDirectory := GameDir;
      for EnvIndex := 1 to GetEnvironmentVariableCount do
        Proc.Environment.Add(GetEnvironmentString(EnvIndex));
      Proc.Environment.Add('STEAM_COMPAT_INSTALL_PATH=' + GameDir);
      Proc.Execute;
      AssertEquals('bgmod-uninstaller exits cleanly', 0, Proc.ExitStatus);
    finally
      Proc.Free;
    end;
    AssertFalse('Uninstaller removed ReShade32.dll', FileExists(GameDir + '/ReShade32.dll'));
    AssertFalse('Uninstaller removed the Vulkan loader', FileExists(GameDir + '/vulkan-1.dll'));
    AssertFalse('Uninstaller removed vk-override/', DirectoryExists(GameDir + '/vk-override'));
    AssertFalse('Uninstaller removed the manifest', FileExists(GameDir + '/dlssnr-amd-install.txt'));
    AssertTrue('Uninstaller kept the game', FileExists(Exe));
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodDlssNr011NrControlProbeDeployment;
var
  Proc: TProcess;
  TestGameDir, MockGameDir, RuntimeDir, OptiIniPath, MockExe, MockRunner: string;
  Ini: TIniFile;

  procedure RunBgmod;
  var
    EnvIndex: Integer;
  begin
    Proc := TProcess.Create(nil);
    try
      Proc.Executable := TestGameDir + '/bgmod';
      Proc.Parameters.Add(MockRunner);
      Proc.Parameters.Add(MockExe);
      Proc.Options := [poWaitOnExit];
      for EnvIndex := 1 to GetEnvironmentVariableCount do
        Proc.Environment.Add(GetEnvironmentString(EnvIndex));
      Proc.Environment.Add('STEAM_COMPAT_INSTALL_PATH=' + MockGameDir);
      Proc.Execute;
      AssertEquals('bgmod should return exit status 0', 0, Proc.ExitStatus);
    finally
      Proc.Free;
    end;
  end;

begin
  EnsureBgmodBinary;
  TestGameDir := IsolatedHome + '/.local/share/goverlay/gameconfig/DlssNr011TestGame';
  ForceDirectories(TestGameDir);
  MockGameDir := IsolatedHome + '/.local/share/goverlay/mock_game_dlssnr_011';
  ForceDirectories(MockGameDir);
  RuntimeDir := IsolatedHome + '/.local/share/goverlay/dlss-nr-rdna3';
  if DirectoryExists(RuntimeDir) then
    DeleteDirectory(RuntimeDir, False);
  ForceDirectories(RuntimeDir + '/optiscaler/release');
  ForceDirectories(RuntimeDir + '/optiscaler/asi');
  ForceDirectories(RuntimeDir + '/dlssnr-amd/shaders');
  ForceDirectories(RuntimeDir + '/ini');

  try
    WriteDlssNr32TestText(RuntimeDir + '/goverlay.vars', 'OPTISCALER_DLSSNR_VERSION=v0.1.1-z1e.6');
    WriteDlssNr32TestText(RuntimeDir + '/optiscaler/release/OptiScaler.dll', 'OPTISCALER_011_DLL');
    WriteDlssNr32TestText(RuntimeDir + '/optiscaler/release/OptiScaler.ini',
      '[General]' + LineEnding +
      'Logging=true' + LineEnding +
      '[Menu]' + LineEnding +
      'FGShortcutKey=auto' + LineEnding);
    WriteDlssNr32TestText(RuntimeDir + '/optiscaler/asi/dlssnr-amd.asi', 'DLSSNR_ASI_011');
    WriteDlssNr32TestText(RuntimeDir + '/optiscaler/asi/nr_present_probe.exe', 'NR_PRESENT_PROBE_011');
    WriteDlssNr32TestText(RuntimeDir + '/dlssnr-amd/shaders/test.spv', 'SHADER_SPV');
    WriteDlssNr32TestText(RuntimeDir + '/ini/dlssnr-amd-optiscaler.ini', '[General]' + LineEnding + 'Enabled=1');

    CopyBgmodForDlssNr32Test(TestGameDir);

    MockExe := MockGameDir + '/game.exe';
    WritePEImportTestStub(MockExe, True, 'd3d12.dll');

    MockRunner := TestGameDir + '/mock_runner.sh';
    WriteDlssNr32TestText(MockRunner, '#!' + FindTestHelperExecutable('sh') + LineEnding + 'exit 0');
    fpChmod(PChar(MockRunner), &755);

    WriteDlssNr32TestText(TestGameDir + '/bgmod.conf',
      '[Config]' + LineEnding +
      'GOVERLAY_OPTISCALER=1' + LineEnding +
      'UPSCALER_TYPE=4' + LineEnding +
      'DLSSNR_ARCH=0' + LineEnding +
      'DLL=dxgi.dll' + LineEnding +
      'PRESERVE_INI=true' + LineEnding +
      'SHOW_LAUNCH_SPLASH=0' + LineEnding +
      'TARGET_EXE=game.exe');

    RunBgmod;

    AssertTrue('OptiScaler/plugins/dlssnr-amd.asi deployed',
      FileExists(MockGameDir + '/OptiScaler/plugins/dlssnr-amd.asi'));
    AssertEquals('dlssnr-amd.asi content matches', 'DLSSNR_ASI_011',
      ReadDlssNr32TestText(MockGameDir + '/OptiScaler/plugins/dlssnr-amd.asi'));
    AssertTrue('dlssnr-amd/nr_present_probe.exe deployed',
      FileExists(MockGameDir + '/dlssnr-amd/nr_present_probe.exe'));
    AssertEquals('nr_present_probe.exe content matches', 'NR_PRESENT_PROBE_011',
      ReadDlssNr32TestText(MockGameDir + '/dlssnr-amd/nr_present_probe.exe'));
    AssertTrue('dlssnr-amd/dlssnr-amd.default.ini deployed',
      FileExists(MockGameDir + '/dlssnr-amd/dlssnr-amd.default.ini'));

    OptiIniPath := MockGameDir + '/OptiScaler.ini';
    AssertTrue('OptiScaler.ini exists', FileExists(OptiIniPath));
    Ini := TIniFile.Create(OptiIniPath);
    try
      AssertEquals('[Plugins] LoadAsiPlugins=true', 'true', Ini.ReadString('Plugins', 'LoadAsiPlugins', ''));
      AssertEquals('[Menu] FGShortcutKey=-1', '-1', Ini.ReadString('Menu', 'FGShortcutKey', ''));
    finally
      Ini.Free;
    end;

    // Delete nr_present_probe.exe while keeping matching goverlay.vars and verify NeedsGameDirUpdate re-deploys it
    AssertTrue('Delete nr_present_probe.exe succeeds',
      DeleteFile(MockGameDir + '/dlssnr-amd/nr_present_probe.exe'));
    AssertFalse('nr_present_probe.exe deleted before rerun',
      FileExists(MockGameDir + '/dlssnr-amd/nr_present_probe.exe'));

    RunBgmod;

    AssertTrue('nr_present_probe.exe re-deployed after deletion',
      FileExists(MockGameDir + '/dlssnr-amd/nr_present_probe.exe'));
    AssertEquals('Re-deployed nr_present_probe.exe content matches', 'NR_PRESENT_PROBE_011',
      ReadDlssNr32TestText(MockGameDir + '/dlssnr-amd/nr_present_probe.exe'));
  finally
    if DirectoryExists(RuntimeDir) then
      DeleteDirectory(RuntimeDir, False);
  end;
end;

procedure TBgmodSupervisorTests.TestResolveRealGameExecutableHeuristics;
var
  BaseDir, GameRoot, LauncherExe, RealExe, ExternalLauncher: string;
  F: TextFile;
begin
  BaseDir := IsolatedHome + '/smart_exe_heuristics';

  // 1. Unity + Paradox Launcher (Cities: Skylines II layout)
  GameRoot := BaseDir + '/Cities Skylines II';
  ForceDirectories(GameRoot + '/Launcher');
  ForceDirectories(GameRoot + '/Cities2_Data');
  LauncherExe := GameRoot + '/Launcher/dowser.exe';
  RealExe := GameRoot + '/Cities2.exe';
  WritePEStub(LauncherExe, $8664, True);
  WritePEStub(RealExe, $8664, True);
  AssignFile(F, GameRoot + '/UnityPlayer.dll'); Rewrite(F); WriteLn(F, 'UNITY'); CloseFile(F);
  AssignFile(F, GameRoot + '/Launcher/libcef.dll'); Rewrite(F); WriteLn(F, 'CEF'); CloseFile(F);

  AssertEquals('Unity game with Launcher/dowser.exe resolves to Cities2.exe',
    RealExe, ResolveRealGameExecutable(LauncherExe, ''));
  AssertEquals('FindMainGameExecutable on Unity game root resolves to Cities2.exe',
    RealExe, FindMainGameExecutable(GameRoot));

  // External Paradox Launcher inside Proton prefix with STEAM_COMPAT_INSTALL_PATH
  ForceDirectories(BaseDir + '/pfx/Paradox Interactive/launcher');
  ExternalLauncher := BaseDir + '/pfx/Paradox Interactive/launcher/Paradox Launcher.exe';
  WritePEStub(ExternalLauncher, $8664, True);
  AssertEquals('External Paradox Launcher with STEAM_COMPAT_INSTALL_PATH resolves to Cities2.exe',
    RealExe, ResolveRealGameExecutable(ExternalLauncher, GameRoot));

  // 2. Unreal Engine game with Launcher/ subdirectory
  GameRoot := BaseDir + '/UnrealWithLauncher';
  ForceDirectories(GameRoot + '/Launcher');
  ForceDirectories(GameRoot + '/Engine/Binaries');
  ForceDirectories(GameRoot + '/MyProject/Binaries/Win64');
  LauncherExe := GameRoot + '/Launcher/StudioLauncher.exe';
  RealExe := GameRoot + '/MyProject/Binaries/Win64/MyProject-Win64-Shipping.exe';
  WritePEStub(LauncherExe, $8664, True);
  WritePEImportTestStub(RealExe, True, 'd3d12.dll');

  AssertEquals('Unreal Engine game launched from Launcher/ resolves to Binaries/Win64 shipping exe',
    RealExe, ResolveRealGameExecutable(LauncherExe, ''));

  // 3. CEF/Qt root wrapper vs 3D PE executable with native upscaler DLL
  GameRoot := BaseDir + '/CefRootWrapperGame';
  ForceDirectories(GameRoot + '/bin/x64');
  LauncherExe := GameRoot + '/PlayGame.exe';
  RealExe := GameRoot + '/bin/x64/ActualGame.exe';
  WritePEStub(LauncherExe, $8664, True);
  AssignFile(F, GameRoot + '/libcef.dll'); Rewrite(F); WriteLn(F, 'CEF'); CloseFile(F);
  WritePEImportTestStub(RealExe, True, 'd3d12.dll');
  AssignFile(F, GameRoot + '/bin/x64/nvngx_dlss.dll'); Rewrite(F); WriteLn(F, 'DLSS'); CloseFile(F);

  AssertTrue('CEF root wrapper receives negative score',
    ScoreGameExecutableCandidate(LauncherExe, GameRoot) < 0);
  AssertTrue('3D PE executable with nvngx_dlss.dll receives high positive score',
    ScoreGameExecutableCandidate(RealExe, GameRoot) >= 150);
  AssertEquals('CEF root wrapper resolves to bin/x64/ActualGame.exe',
    RealExe, ResolveRealGameExecutable(LauncherExe, GameRoot));

  // 4. Direct game executable without launcher remains unchanged
  GameRoot := BaseDir + '/DirectGame';
  ForceDirectories(GameRoot);
  RealExe := GameRoot + '/DirectGame.exe';
  WritePEImportTestStub(RealExe, True, 'd3d11.dll');
  AssertEquals('Direct game executable is preserved unchanged',
    RealExe, ResolveRealGameExecutable(RealExe, GameRoot));

  // 5. Depth-5 Unreal Engine tree with root WebView2 executable without "launcher" in filename
  GameRoot := BaseDir + '/NestedUnrealWebView2';
  ForceDirectories(GameRoot + '/Game/Client/HT/Binaries/Win64');
  LauncherExe := GameRoot + '/NTE.exe';
  RealExe := GameRoot + '/Game/Client/HT/Binaries/Win64/HT-Win64-Shipping.exe';
  WritePEStub(LauncherExe, $8664, True);
  AssignFile(F, GameRoot + '/WebView2Loader.dll'); Rewrite(F); WriteLn(F, 'WV2'); CloseFile(F);
  WritePEImportTestStub(RealExe, True, 'd3d12.dll');

  AssertTrue('WebView2 root wrapper receives negative score',
    ScoreGameExecutableCandidate(LauncherExe, GameRoot) < 0);
  AssertEquals('Depth-5 UE game resolves from WebView2 root exe to Binaries/Win64 shipping exe',
    RealExe, ResolveRealGameExecutable(LauncherExe, GameRoot));
  AssertEquals('FindMainGameExecutable finds depth-5 UE shipping exe',
    RealExe, FindMainGameExecutable(GameRoot));

  // 6. Launcher inside nested Client/ subfolder climbs to GameRoot and finds depth-5 UE exe
  ForceDirectories(GameRoot + '/Client');
  LauncherExe := GameRoot + '/Client/Start.exe';
  WritePEStub(LauncherExe, $8664, True);
  AssignFile(F, GameRoot + '/Client/WebView2Loader.dll'); Rewrite(F); WriteLn(F, 'WV2'); CloseFile(F);
  AssertEquals('Launcher in Client/ subfolder climbs to GameRoot and resolves depth-5 UE exe',
    RealExe, ResolveRealGameExecutable(LauncherExe, ''));
end;

procedure TBgmodSupervisorTests.TestResolveRealGameExecutableNteAndGuards;
var
  SteamNteRoot, NteLauncher, NteGameExe, TranslExe, EpicWebHelper, EngineTool,
  AceService, CrashReporter, CrashCapture, RealHtExe, TinyHelper,
  NonSteamRoot, NonSteamLauncher, NonSteamRealExe,
  SoloRoot, SoloLauncher, SiblingExe,
  TinyRoot, TinyLauncher, TinyUtil,
  OutRoot: string;
  InitialScore, BestScore: Integer;
  F: TextFile;

  procedure PadFileToBytes(const APath: string; ATargetBytes: Integer);
  var
    Stream: TFileStream;
    ZeroBuf: array[0..4095] of Byte;
    Remaining, Chunk: Integer;
  begin
    FillChar(ZeroBuf, SizeOf(ZeroBuf), 0);
    Stream := TFileStream.Create(APath, fmOpenReadWrite);
    try
      Stream.Seek(0, soEnd);
      Remaining := ATargetBytes - Stream.Size;
      while Remaining > 0 do
      begin
        Chunk := Remaining;
        if Chunk > SizeOf(ZeroBuf) then Chunk := SizeOf(ZeroBuf);
        Stream.WriteBuffer(ZeroBuf, Chunk);
        Dec(Remaining, Chunk);
      end;
    finally
      Stream.Free;
    end;
  end;

begin
  // 1. Exact Neverness to Everness Steam layout without STEAM_COMPAT_INSTALL_PATH
  SteamNteRoot := IsolatedHome + '/.local/share/Steam/steamapps/common/Neverness To Everness';
  ForceDirectories(SteamNteRoot + '/NTEGlobal/i18n');
  ForceDirectories(SteamNteRoot + '/NTEGlobal/helper');
  ForceDirectories(SteamNteRoot + '/Client/WindowsNoEditor/Engine/Binaries/Win64');
  ForceDirectories(SteamNteRoot + '/Client/WindowsNoEditor/HT/Binaries/Win64/AntiCheatExpert');

  NteLauncher := SteamNteRoot + '/NTEGlobal/NTEGlobalLauncher.exe';
  NteGameExe := SteamNteRoot + '/NTEGlobal/NTEGlobalGame.exe';
  TranslExe := SteamNteRoot + '/NTEGlobal/i18n/PerfectWorldTransl.exe';
  TinyHelper := SteamNteRoot + '/NTEGlobal/helper/TinyHelper.exe';
  EpicWebHelper := SteamNteRoot + '/Client/WindowsNoEditor/Engine/Binaries/Win64/EpicWebHelper.exe';
  EngineTool := SteamNteRoot + '/Client/WindowsNoEditor/Engine/Binaries/Win64/SomeEngineTool.exe';
  AceService := SteamNteRoot + '/Client/WindowsNoEditor/HT/Binaries/Win64/AntiCheatExpert/ACE-Service64.exe';
  CrashReporter := SteamNteRoot + '/Client/WindowsNoEditor/HT/Binaries/Win64/CrashClientReporter.exe';
  CrashCapture := SteamNteRoot + '/Client/WindowsNoEditor/HT/Binaries/Win64/CrashCapture.exe';
  RealHtExe := SteamNteRoot + '/Client/WindowsNoEditor/HT/Binaries/Win64/HTGame.exe';

  WritePEStub(NteLauncher, $8664, True);
  WritePEStub(NteGameExe, $8664, True);
  AssignFile(F, SteamNteRoot + '/NTEGlobal/libcef.dll'); Rewrite(F); WriteLn(F, 'CEF'); CloseFile(F);

  // Self-poisoned i18n/ and non-pruned helper/ with goverlay.vars + upscaler DLLs
  WritePEStub(TranslExe, $8664, True);
  PadFileToBytes(TranslExe, 41 * 1024);
  AssignFile(F, SteamNteRoot + '/NTEGlobal/i18n/goverlay.vars'); Rewrite(F); WriteLn(F, 'upscalertype=0'); CloseFile(F);
  AssignFile(F, SteamNteRoot + '/NTEGlobal/i18n/nvngx_dlss.dll'); Rewrite(F); WriteLn(F, 'DLSS'); CloseFile(F);
  AssignFile(F, SteamNteRoot + '/NTEGlobal/i18n/libxess.dll'); Rewrite(F); WriteLn(F, 'XESS'); CloseFile(F);
  AssignFile(F, SteamNteRoot + '/NTEGlobal/i18n/amd_fidelityfx_upscaler_dx12.dll'); Rewrite(F); WriteLn(F, 'FSR'); CloseFile(F);

  WritePEStub(TinyHelper, $8664, True);
  PadFileToBytes(TinyHelper, 41 * 1024);
  AssignFile(F, SteamNteRoot + '/NTEGlobal/helper/goverlay.vars'); Rewrite(F); WriteLn(F, 'upscalertype=0'); CloseFile(F);
  AssignFile(F, SteamNteRoot + '/NTEGlobal/helper/nvngx_dlss.dll'); Rewrite(F); WriteLn(F, 'DLSS'); CloseFile(F);
  AssignFile(F, SteamNteRoot + '/NTEGlobal/helper/amd_fidelityfx_upscaler_dx12.dll'); Rewrite(F); WriteLn(F, 'FSR'); CloseFile(F);

  WritePEImportTestStub(EpicWebHelper, True, 'd3d11.dll');
  WritePEImportTestStub(EngineTool, True, 'd3d11.dll');
  WritePEImportTestStub(AceService, True, 'd3d11.dll');
  WritePEImportTestStub(CrashReporter, True, 'd3d11.dll');
  WritePEImportTestStub(CrashCapture, True, 'd3d11.dll');
  WritePEImportTestStub(RealHtExe, True, 'd3d12.dll');
  AssignFile(F, SteamNteRoot + '/Client/WindowsNoEditor/HT/Binaries/Win64/amd_fidelityfx_dx12.dll'); Rewrite(F); WriteLn(F, 'FFX'); CloseFile(F);

  AssertEquals('Steam path anchors install root even without STEAM_COMPAT_INSTALL_PATH',
    SteamNteRoot, InferGameInstallRoot(NteLauncher, ''));
  AssertEquals('Steam NTE layout resolves directly to Client/WindowsNoEditor/HT/Binaries/Win64/HTGame.exe',
    RealHtExe, ResolveRealGameExecutableEx(NteLauncher, '', OutRoot, InitialScore, BestScore));
  AssertEquals('Diagnostic OutRoot matches SteamNteRoot', SteamNteRoot, OutRoot);
  AssertTrue('Diagnostic InitialScore is negative for CEF launcher', InitialScore < 0);
  AssertTrue('Diagnostic BestScore is high positive for HTGame.exe', BestScore >= 150);

  AssertTrue('EpicWebHelper is ignored helper',
    ScoreGameExecutableCandidate(EpicWebHelper, SteamNteRoot) < 0);
  AssertTrue('Non-shipping Engine/Binaries tool is penalized rather than boosted',
    ScoreGameExecutableCandidate(EngineTool, SteamNteRoot) < ScoreGameExecutableCandidate(RealHtExe, SteamNteRoot));
  AssertTrue('Self-poisoned directory with goverlay.vars withholds +120 bonus for tiny non-3D exe',
    ScoreGameExecutableCandidate(TinyHelper, SteamNteRoot) < 25);
  AssertEquals('FindBestExeInSingleDir picks HTGame.exe inside Win64 dir',
    RealHtExe, FindBestExeInSingleDir(SteamNteRoot + '/Client/WindowsNoEditor/HT/Binaries/Win64'));

  // 2. Non-Steam NTE layout (custom launcher subdir climbs 1 level to game root)
  NonSteamRoot := IsolatedHome + '/Games/NteStandalone';
  ForceDirectories(NonSteamRoot + '/NTEGlobal');
  ForceDirectories(NonSteamRoot + '/Client/WindowsNoEditor/HT/Binaries/Win64');
  NonSteamLauncher := NonSteamRoot + '/NTEGlobal/NTEGlobalLauncher.exe';
  NonSteamRealExe := NonSteamRoot + '/Client/WindowsNoEditor/HT/Binaries/Win64/HTGame.exe';
  WritePEStub(NonSteamLauncher, $8664, True);
  AssignFile(F, NonSteamRoot + '/NTEGlobal/libcef.dll'); Rewrite(F); WriteLn(F, 'CEF'); CloseFile(F);
  WritePEImportTestStub(NonSteamRealExe, True, 'd3d12.dll');

  AssertEquals('Non-Steam launcher subdir climbs 1 level to NteStandalone root',
    NonSteamRoot, InferGameInstallRoot(NonSteamLauncher, ''));
  AssertEquals('Non-Steam NTE layout resolves to HTGame.exe',
    NonSteamRealExe, ResolveRealGameExecutable(NonSteamLauncher, ''));

  // 3. Generic library container safety guard: never climb into Games/
  SoloRoot := IsolatedHome + '/Games/SoloGame';
  ForceDirectories(SoloRoot);
  ForceDirectories(IsolatedHome + '/Games/OtherGame/bin/x64');
  SoloLauncher := SoloRoot + '/Launcher.exe';
  SiblingExe := IsolatedHome + '/Games/OtherGame/bin/x64/OtherGame.exe';
  WritePEStub(SoloLauncher, $8664, True);
  AssignFile(F, SoloRoot + '/libcef.dll'); Rewrite(F); WriteLn(F, 'CEF'); CloseFile(F);
  WritePEImportTestStub(SiblingExe, True, 'd3d12.dll');
  AssignFile(F, IsolatedHome + '/Games/OtherGame/bin/x64/nvngx_dlss.dll'); Rewrite(F); WriteLn(F, 'DLSS'); CloseFile(F);

  AssertEquals('Container guard keeps root at SoloGame and does not climb into Games/',
    SoloRoot, InferGameInstallRoot(SoloLauncher, ''));
  AssertEquals('Container guard prevents redirecting into sibling OtherGame',
    SoloLauncher, ResolveRealGameExecutable(SoloLauncher, ''));

  // 4. Tiny non-3D exe cannot reach 25-point confidence threshold
  TinyRoot := IsolatedHome + '/Games/TinyThresholdGame';
  ForceDirectories(TinyRoot + '/tools');
  TinyLauncher := TinyRoot + '/Play.exe';
  TinyUtil := TinyRoot + '/tools/Util.exe';
  WritePEStub(TinyLauncher, $8664, True);
  AssignFile(F, TinyRoot + '/libcef.dll'); Rewrite(F); WriteLn(F, 'CEF'); CloseFile(F);
  WritePEStub(TinyUtil, $8664, True);
  AssertTrue('Tiny non-3D exe scores below 25 threshold',
    ScoreGameExecutableCandidate(TinyUtil, TinyRoot) < 25);
  AssertEquals('Tiny non-3D exe does not trigger redirect',
    TinyLauncher, ResolveRealGameExecutable(TinyLauncher, ''));
end;

procedure TBgmodSupervisorTests.TestBgmodReShadeProxyChangeRemovesOldProxy;
var
  CfgDir, GameDir, MockExe, BinDir, OptiDll, Backup: string;
  HadOptiDll: Boolean;

  procedure WriteText(const APath, AText: string);
  var
    F: TextFile;
  begin
    AssignFile(F, APath); Rewrite(F);
    WriteLn(F, AText);
    CloseFile(F);
  end;

  function ReadText(const APath: string): string;
  var
    SL: TStringList;
  begin
    Result := '';
    if not FileExists(APath) then Exit;
    SL := TStringList.Create;
    try
      SL.LoadFromFile(APath);
      Result := Trim(SL.Text);
    finally
      SL.Free;
    end;
  end;

  procedure Launch(const AReShade, AProxy, AOptiScaler, AOptiProxy: string);
  var
    Proc: TProcess;
  begin
    WriteText(CfgDir + '/bgmod.conf', '[Config]' + LineEnding +
      'SHOW_LAUNCH_SPLASH=0' + LineEnding +
      'GOVERLAY_RESHADE=' + AReShade + LineEnding +
      'RESHADE_DLL=' + AProxy + LineEnding +
      'GOVERLAY_OPTISCALER=' + AOptiScaler + LineEnding +
      'DLL=' + AOptiProxy);
    Proc := TProcess.Create(nil);
    try
      Proc.Executable := CfgDir + '/bgmod';
      Proc.Parameters.Add(MockExe);
      Proc.Options := [poWaitOnExit];
      Proc.CurrentDirectory := GameDir;
      Proc.Execute;
    finally
      Proc.Free;
    end;
  end;

  procedure Setup(const AName: string);
  var
    Proc: TProcess;
  begin
    GameDir := IsolatedHome + '/games/' + AName;
    CfgDir := IsolatedHome + '/.local/share/goverlay/gameconfig/' + AName;
    ForceDirectories(GameDir);
    ForceDirectories(CfgDir);
    Proc := TProcess.Create(nil);
    try
      Proc.Executable := FindTestHelperExecutable('cp');
      Proc.Parameters.Add('-f');
      Proc.Parameters.Add(GetBgmodBinaryPath);
      Proc.Parameters.Add(CfgDir + '/bgmod');
      Proc.Options := [poWaitOnExit];
      Proc.Execute;
      fpChmod(PChar(CfgDir + '/bgmod'), &755);
    finally
      Proc.Free;
    end;
    MockExe := GameDir + '/Game.exe';
    WritePEStub(MockExe, $8664, False);
  end;

begin
  EnsureBgmodBinary;
  BinDir := IsolatedHome + '/.local/share/goverlay/reshade/bin';
  ForceDirectories(BinDir);
  // bgmod installs OptiScaler from the shared channel folder
  OptiDll := IsolatedHome + '/.local/share/goverlay/optiscaler-stable/OptiScaler.dll';
  ForceDirectories(ExtractFileDir(OptiDll));
  HadOptiDll := FileExists(OptiDll);
  try
    WriteText(BinDir + '/ReShade64.dll', 'MOCK_RESHADE_64');

    // Changing the proxy removes the old one, then disabling removes the new one
    Setup('ProxySwitch');
    Launch('1', 'd3d9.dll', '0', 'dxgi.dll');
    AssertTrue('d3d9.dll deployed', FileExists(GameDir + '/d3d9.dll'));
    Launch('1', 'dxgi.dll', '0', 'dxgi.dll');
    AssertTrue('dxgi.dll deployed', FileExists(GameDir + '/dxgi.dll'));
    AssertFalse('old d3d9.dll removed', FileExists(GameDir + '/d3d9.dll'));
    Launch('0', 'dxgi.dll', '0', 'dxgi.dll');
    AssertFalse('dxgi.dll removed on disable', FileExists(GameDir + '/dxgi.dll'));

    // A DLL the game shipped under the old name comes back
    Setup('ProxySwitchRestore');
    WriteText(GameDir + '/d3d9.dll', 'GAME_OWN_D3D9');
    Launch('1', 'd3d9.dll', '0', 'dxgi.dll');
    AssertEquals('ReShade replaced d3d9.dll', 'MOCK_RESHADE_64', ReadText(GameDir + '/d3d9.dll'));
    Launch('1', 'dxgi.dll', '0', 'dxgi.dll');
    AssertEquals('original d3d9.dll restored', 'GAME_OWN_D3D9', ReadText(GameDir + '/d3d9.dll'));

    // OptiScaler taking over the old name keeps its own proxy, and the chained
    // ReShade64.dll goes away again once ReShade returns to a proxy of its own
    Setup('ProxyToOptiScaler');
    WriteText(OptiDll, 'MOCK_OPTISCALER');
    WriteText(CfgDir + '/goverlay.vars', 'optiscalerversion=stable-test');
    Launch('1', 'dxgi.dll', '0', 'dxgi.dll');
    Launch('1', 'dxgi.dll', '1', 'dxgi.dll');
    AssertEquals('OptiScaler keeps dxgi.dll', 'MOCK_OPTISCALER', ReadText(GameDir + '/dxgi.dll'));
    AssertTrue('ReShade chained as ReShade64.dll', FileExists(GameDir + '/ReShade64.dll'));
    Launch('1', 'd3d9.dll', '0', 'dxgi.dll');
    AssertTrue('d3d9.dll deployed', FileExists(GameDir + '/d3d9.dll'));
    AssertFalse('chained ReShade64.dll removed', FileExists(GameDir + '/ReShade64.dll'));

    // An installed OptiScaler moves to the name ReShade holds, and ReShade moves on
    Setup('ProxyNameSwap');
    WriteText(OptiDll, 'MOCK_OPTISCALER');
    // matching version keys are what make bgmod skip a reinstall
    WriteText(CfgDir + '/goverlay.vars', 'optiscalerversion=stable-test' + LineEnding + 'upscalertype=0');
    Launch('0', 'dxgi.dll', '1', 'winmm.dll');
    Launch('1', 'dxgi.dll', '1', 'winmm.dll');
    AssertEquals('ReShade holds dxgi.dll', 'MOCK_RESHADE_64', ReadText(GameDir + '/dxgi.dll'));
    Launch('1', 'd3d9.dll', '1', 'dxgi.dll');
    AssertEquals('OptiScaler takes dxgi.dll', 'MOCK_OPTISCALER', ReadText(GameDir + '/dxgi.dll'));
    AssertEquals('ReShade on d3d9.dll', 'MOCK_RESHADE_64', ReadText(GameDir + '/d3d9.dll'));

    // Both on the same name: OptiScaler takes it and loads ReShade itself
    Setup('ProxySameName');
    WriteText(CfgDir + '/goverlay.vars', 'optiscalerversion=stable-test' + LineEnding + 'upscalertype=0');
    Launch('0', 'dxgi.dll', '1', 'winmm.dll');
    Launch('1', 'dxgi.dll', '1', 'winmm.dll');
    WriteText(GameDir + '/OptiScaler.ini', '[ReShade]');
    Launch('1', 'dxgi.dll', '1', 'dxgi.dll');
    AssertEquals('OptiScaler is dxgi.dll', 'MOCK_OPTISCALER', ReadText(GameDir + '/dxgi.dll'));
    AssertEquals('ReShade is chained', 'MOCK_RESHADE_64', ReadText(GameDir + '/ReShade64.dll'));
    AssertTrue('OptiScaler told to load ReShade',
      Pos('Enabled=true', ReadText(GameDir + '/OptiScaler.ini')) > 0);

    // A DLL already under the new name is backed up and comes back
    Setup('ProxyNewNameBackup');
    WriteText(GameDir + '/dxgi.dll', 'GAME_OWN_DXGI');
    Launch('1', 'd3d9.dll', '0', 'dxgi.dll');
    Launch('1', 'dxgi.dll', '0', 'dxgi.dll');
    AssertEquals('ReShade on dxgi.dll', 'MOCK_RESHADE_64', ReadText(GameDir + '/dxgi.dll'));
    Launch('0', 'dxgi.dll', '0', 'dxgi.dll');
    AssertEquals('game dxgi.dll restored', 'GAME_OWN_DXGI', ReadText(GameDir + '/dxgi.dll'));

    // An older ReShade left without a record is not the game's file
    Setup('ProxyOldReShade');
    WriteText(GameDir + '/goverlay.vars', 'note=earlier-install');
    WriteText(GameDir + '/d3d9.dll', 'OLDER ReShadeRegisterAddon');
    Launch('1', 'd3d9.dll', '0', 'dxgi.dll');
    Launch('0', 'd3d9.dll', '0', 'dxgi.dll');
    AssertFalse('old ReShade not restored', FileExists(GameDir + '/d3d9.dll'));

    // OptiScaler turned off while ReShade takes over its name: its DLL is
    // not the game's file and must not come back
    Setup('ProxyOptiOff');
    WriteText(CfgDir + '/goverlay.vars', 'optiscalerversion=stable-test' + LineEnding + 'upscalertype=0');
    Launch('0', 'dxgi.dll', '1', 'dxgi.dll');
    Launch('1', 'dxgi.dll', '1', 'dxgi.dll');
    Launch('1', 'dxgi.dll', '0', 'dxgi.dll');
    AssertEquals('ReShade took dxgi.dll', 'MOCK_RESHADE_64', ReadText(GameDir + '/dxgi.dll'));
    Launch('0', 'dxgi.dll', '0', 'dxgi.dll');
    AssertEquals('OptiScaler does not come back', '', ReadText(GameDir + '/dxgi.dll'));

    // The game's own DLL under that name stays backed up
    Setup('ProxyNameSwapBackup');
    WriteText(CfgDir + '/goverlay.vars', 'optiscalerversion=stable-test' + LineEnding + 'upscalertype=0');
    WriteText(GameDir + '/dxgi.dll', 'GAME_OWN_DXGI');
    Backup := IsolatedHome + '/.local/share/goverlay/backups/ProxyNameSwapBackup/dxgi.dll';
    Launch('1', 'dxgi.dll', '0', 'dxgi.dll');
    AssertEquals('original backed up', 'GAME_OWN_DXGI', ReadText(Backup));
    Launch('1', 'd3d9.dll', '1', 'dxgi.dll');
    AssertEquals('OptiScaler installed over ReShade', 'MOCK_OPTISCALER', ReadText(GameDir + '/dxgi.dll'));
    AssertEquals('original still backed up', 'GAME_OWN_DXGI', ReadText(Backup));
  finally
    DeleteFile(BinDir + '/ReShade64.dll');
    if not HadOptiDll then DeleteFile(OptiDll);
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodReShadeD3D9ExportsD3DCompilerOverride;
var
  Proc: TProcess;
  CfgDir, GameDir, MockExe, LogFile, Content, BinDir: string;
  F: TextFile;
  Lines: TStringList;
begin
  EnsureBgmodBinary;
  BinDir := IsolatedHome + '/.local/share/goverlay/reshade/bin';
  ForceDirectories(BinDir);
  try
    AssignFile(F, BinDir + '/ReShade32.dll'); Rewrite(F);
    WriteLn(F, 'MOCK_RESHADE_32');
    CloseFile(F);
    AssignFile(F, BinDir + '/ReShade64.dll'); Rewrite(F);
    WriteLn(F, 'MOCK_RESHADE_64');
    CloseFile(F);

    // Case 1: d3d9.dll proxy must append d3dcompiler_47=n,b
    GameDir := IsolatedHome + '/games/ReShadeD3D9Override';
    CfgDir := IsolatedHome + '/.local/share/goverlay/gameconfig/ReShadeD3D9Override';
    ForceDirectories(GameDir);
    ForceDirectories(CfgDir);

    Proc := TProcess.Create(nil);
    try
      Proc.Executable := FindTestHelperExecutable('cp');
      Proc.Parameters.Add('-f');
      Proc.Parameters.Add(GetBgmodBinaryPath);
      Proc.Parameters.Add(CfgDir + '/bgmod');
      Proc.Options := [poWaitOnExit];
      Proc.Execute;
      fpChmod(PChar(CfgDir + '/bgmod'), &755);
    finally
      Proc.Free;
    end;

    MockExe := GameDir + '/Game.exe';
    WritePEStub(MockExe, $014C, True);

    AssignFile(F, CfgDir + '/bgmod.conf'); Rewrite(F);
    WriteLn(F, '[Config]');
    WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
    WriteLn(F, 'GOVERLAY_RESHADE=1');
    WriteLn(F, 'GOVERLAY_OPTISCALER=0');
    WriteLn(F, 'RESHADE_DLL=d3d9.dll');
    CloseFile(F);

    Proc := TProcess.Create(nil);
    try
      Proc.Executable := CfgDir + '/bgmod';
      Proc.Parameters.Add(MockExe);
      Proc.Options := [poWaitOnExit];
      Proc.CurrentDirectory := GameDir;
      Proc.Execute;
    finally
      Proc.Free;
    end;

    LogFile := IsolatedHome + '/.local/share/goverlay/logs/ReShadeD3D9Override/bgmod.log';
    AssertTrue('bgmod.log should exist', FileExists(LogFile));
    Lines := TStringList.Create;
    try
      Lines.LoadFromFile(LogFile);
      Content := Lines.Text;
      AssertTrue('d3d9.dll ReShade must export d3dcompiler_47=n,b',
        Pos('Export WINEDLLOVERRIDES=d3d9=n,b;d3dcompiler_47=n,b', Content) > 0);
    finally
      Lines.Free;
    end;
  finally
    if FileExists(BinDir + '/ReShade32.dll') then DeleteFile(BinDir + '/ReShade32.dll');
    if FileExists(BinDir + '/ReShade64.dll') then DeleteFile(BinDir + '/ReShade64.dll');
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodDisabledOptiscalerWithLeftoversPreservesGenuineDlls;
var
  Proc: TProcess;
  TestGameCfgDir, MockGameDir, MockExe, CacheDir: string;
  F: TextFile;
  Lines: TStringList;
begin
  EnsureBgmodBinary;
  MockGameDir := IsolatedHome + '/games/Cyberpunk2077/bin/x64';
  TestGameCfgDir := IsolatedHome + '/.local/share/goverlay/gameconfig/Cyberpunk 2077';
  ForceDirectories(MockGameDir);
  ForceDirectories(TestGameCfgDir);

  // Copy bgmod binary to TestGameCfgDir
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameCfgDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameCfgDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  // Mock game executable (script with .exe name that runs true)
  MockExe := MockGameDir + '/Cyberpunk2077.exe';
  AssignFile(F, MockExe);
  Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(MockExe), &755);

  // Genuine game files that must survive cleanup
  AssignFile(F, MockGameDir + '/nvngx_dlss.dll'); Rewrite(F); WriteLn(F, 'ORIGINAL_NATIVE_DLSS'); CloseFile(F);
  AssignFile(F, MockGameDir + '/sl.dlss.dll'); Rewrite(F); WriteLn(F, 'ORIGINAL_NATIVE_STREAMLINE'); CloseFile(F);
  AssignFile(F, MockGameDir + '/version.dll'); Rewrite(F); WriteLn(F, 'CET_CYBER_ENGINE_TWEAKS_THIRD_PARTY'); CloseFile(F);

  // Seed the standard central cache with GOverlay payloads
  CacheDir := IsolatedHome + '/.local/share/goverlay/optiscaler-stable';
  ForceDirectories(CacheDir);
  AssignFile(F, CacheDir + '/nvngx_dlss.dll'); Rewrite(F); WriteLn(F, 'DIFFERENT_GOverlay_OPTISCALER_DLSS_PAYLOAD_SIZE'); CloseFile(F);
  AssignFile(F, CacheDir + '/fakenvapi.dll'); Rewrite(F); WriteLn(F, 'MOCK_FAKENVAPI_PAYLOAD'); CloseFile(F);

  // Actual leftovers from a previous OptiScaler install
  AssignFile(F, MockGameDir + '/OptiScaler.ini'); Rewrite(F); WriteLn(F, '[Config]'); CloseFile(F);
  AssignFile(F, MockGameDir + '/fakenvapi.dll'); Rewrite(F); WriteLn(F, 'MOCK_FAKENVAPI_PAYLOAD'); CloseFile(F);
  AssignFile(F, MockGameDir + '/goverlay.vars'); Rewrite(F); WriteLn(F, 'optiscalerversion=0.7.2'); CloseFile(F);

  // Configure bgmod.conf with OptiScaler disabled
  AssignFile(F, TestGameCfgDir + '/bgmod.conf'); Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
  WriteLn(F, 'GOVERLAY_OPTISCALER=0');
  WriteLn(F, 'DLL=version.dll');
  CloseFile(F);

  // Run bgmod launching MockExe
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameCfgDir + '/bgmod';
    Proc.Parameters.Add(MockExe);
    Proc.Options := [poWaitOnExit];
    Proc.CurrentDirectory := MockGameDir;
    Proc.Execute;
    AssertEquals('bgmod should exit cleanly with 0', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  // GOverlay leftovers must be removed, genuine game DLLs must be preserved
  AssertFalse('OptiScaler.ini must be deleted', FileExists(MockGameDir + '/OptiScaler.ini'));
  AssertFalse('fakenvapi.dll must be deleted', FileExists(MockGameDir + '/fakenvapi.dll'));
  AssertTrue('nvngx_dlss.dll must not be deleted', FileExists(MockGameDir + '/nvngx_dlss.dll'));
  AssertTrue('sl.dlss.dll must not be deleted', FileExists(MockGameDir + '/sl.dlss.dll'));
  AssertTrue('version.dll must not be deleted', FileExists(MockGameDir + '/version.dll'));

  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(MockGameDir + '/nvngx_dlss.dll');
    AssertEquals('nvngx_dlss.dll content must be untouched native', 'ORIGINAL_NATIVE_DLSS', Trim(Lines.Text));
    Lines.LoadFromFile(MockGameDir + '/version.dll');
    AssertEquals('version.dll content must be untouched CET', 'CET_CYBER_ENGINE_TWEAKS_THIRD_PARTY', Trim(Lines.Text));
  finally
    Lines.Free;
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodDisabledOptiscalerWithReshadePreservesIdenticalSizeDlssAndStopsRetrigger;
var
  Proc: TProcess;
  TestGameCfgDir, MockGameDir, MockExe, CacheDir, LogFile: string;
  F: TextFile;
  Lines: TStringList;
begin
  EnsureBgmodBinary;
  MockGameDir := IsolatedHome + '/games/CyberpunkIdentical/bin/x64';
  TestGameCfgDir := IsolatedHome + '/.local/share/goverlay/gameconfig/CyberpunkIdentical';
  ForceDirectories(MockGameDir);
  ForceDirectories(TestGameCfgDir);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameCfgDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameCfgDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  MockExe := MockGameDir + '/Cyberpunk2077.exe';
  AssignFile(F, MockExe); Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(MockExe), &755);

  // Genuine game DLSS DLLs with the EXACT SAME bytes/size as optiscaler-stable cache
  AssignFile(F, MockGameDir + '/nvngx_dlss.dll'); Rewrite(F); WriteLn(F, 'OFFICIAL_NVIDIA_DLSS_V3_7_PAYLOAD'); CloseFile(F);
  AssignFile(F, MockGameDir + '/nvngx_dlssd.dll'); Rewrite(F); WriteLn(F, 'OFFICIAL_NVIDIA_DLSSD_V3_7_PAYLOAD'); CloseFile(F);

  CacheDir := IsolatedHome + '/.local/share/goverlay/optiscaler-stable';
  ForceDirectories(CacheDir);
  AssignFile(F, CacheDir + '/nvngx_dlss.dll'); Rewrite(F); WriteLn(F, 'OFFICIAL_NVIDIA_DLSS_V3_7_PAYLOAD'); CloseFile(F);
  AssignFile(F, CacheDir + '/nvngx_dlssd.dll'); Rewrite(F); WriteLn(F, 'OFFICIAL_NVIDIA_DLSSD_V3_7_PAYLOAD'); CloseFile(F);

  // Seed ReShade payload
  ForceDirectories(IsolatedHome + '/.local/share/goverlay/reshade/bin');
  AssignFile(F, IsolatedHome + '/.local/share/goverlay/reshade/bin/ReShade64.dll'); Rewrite(F);
  WriteLn(F, 'MOCK_RESHADE_64_PAYLOAD');
  CloseFile(F);

  // goverlay.vars has legacy OptiScaler keys plus ReShade marker
  AssignFile(F, MockGameDir + '/goverlay.vars'); Rewrite(F);
  WriteLn(F, 'optiscalerversion=0.7.2');
  WriteLn(F, 'fsrversion=3.1');
  WriteLn(F, 'dlssenablerversion=3.0');
  WriteLn(F, 'proxydll=dxgi.dll');
  WriteLn(F, 'upscalertype=0');
  WriteLn(F, 'reshadeproxy=dxgi.dll');
  CloseFile(F);

  AssignFile(F, TestGameCfgDir + '/bgmod.conf'); Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
  WriteLn(F, 'GOVERLAY_OPTISCALER=0');
  WriteLn(F, 'GOVERLAY_RESHADE=1');
  WriteLn(F, 'RESHADE_DLL=dxgi.dll');
  CloseFile(F);

  // Launch 1: cleans OptiScaler vars while preserving identical-size native DLSS DLLs and reshadeproxy
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameCfgDir + '/bgmod';
    Proc.Parameters.Add(MockExe);
    Proc.Options := [poWaitOnExit];
    Proc.CurrentDirectory := MockGameDir;
    Proc.Execute;
    AssertEquals('Launch 1 should exit 0', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  AssertTrue('nvngx_dlss.dll must survive Launch 1', FileExists(MockGameDir + '/nvngx_dlss.dll'));
  AssertTrue('nvngx_dlssd.dll must survive Launch 1', FileExists(MockGameDir + '/nvngx_dlssd.dll'));
  AssertTrue('goverlay.vars must still exist for ReShade', FileExists(MockGameDir + '/goverlay.vars'));

  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(MockGameDir + '/goverlay.vars');
    AssertTrue('reshadeproxy must remain in goverlay.vars', Pos('reshadeproxy=dxgi.dll', Lines.Text) > 0);
    AssertEquals('optiscalerversion must be removed', 0, Pos('optiscalerversion=', Lines.Text));
    AssertEquals('fsrversion must be removed', 0, Pos('fsrversion=', Lines.Text));
    AssertEquals('dlssenablerversion must be removed', 0, Pos('dlssenablerversion=', Lines.Text));
    AssertEquals('proxydll must be removed', 0, Pos('proxydll=', Lines.Text));
    AssertEquals('upscalertype must be removed', 0, Pos('upscalertype=', Lines.Text));
  finally
    Lines.Free;
  end;

  LogFile := IsolatedHome + '/.local/share/goverlay/logs/CyberpunkIdentical/bgmod.log';
  if FileExists(LogFile) then DeleteFile(LogFile);

  // Launch 2: must NOT re-trigger OptiScaler leftovers cleanup
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameCfgDir + '/bgmod';
    Proc.Parameters.Add(MockExe);
    Proc.Options := [poWaitOnExit];
    Proc.CurrentDirectory := MockGameDir;
    Proc.Execute;
    AssertEquals('Launch 2 should exit 0', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  AssertTrue('nvngx_dlss.dll must survive Launch 2', FileExists(MockGameDir + '/nvngx_dlss.dll'));
  AssertTrue('nvngx_dlssd.dll must survive Launch 2', FileExists(MockGameDir + '/nvngx_dlssd.dll'));
  AssertTrue('Central bgmod.log must exist after Launch 2', FileExists(LogFile));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(LogFile);
    AssertTrue('Launch 2 must report no leftovers found', Pos('OptiScaler is disabled, no leftovers found.', Lines.Text) > 0);
    AssertEquals('Launch 2 must not re-trigger OptiScaler leftovers cleanup', 0, Pos('OptiScaler leftovers detected', Lines.Text));
  finally
    Lines.Free;
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodDisabledOptiscalerDeletesOnlyManifestTrackedDlls;
var
  Proc: TProcess;
  TestGameCfgDir, MockGameDir, MockExe, CacheDir: string;
  F: TextFile;
begin
  EnsureBgmodBinary;
  MockGameDir := IsolatedHome + '/games/ManifestTest/bin/x64';
  TestGameCfgDir := IsolatedHome + '/.local/share/goverlay/gameconfig/ManifestTest';
  ForceDirectories(MockGameDir);
  ForceDirectories(TestGameCfgDir);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameCfgDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameCfgDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  MockExe := MockGameDir + '/Game.exe';
  AssignFile(F, MockExe); Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(MockExe), &755);

  // Both DLLs have identical size to optiscaler-stable cache, but only nvngx_dlssd.dll is in installed_dlls
  AssignFile(F, MockGameDir + '/nvngx_dlss.dll'); Rewrite(F); WriteLn(F, 'OFFICIAL_NVIDIA_DLSS_V3_7_PAYLOAD'); CloseFile(F);
  AssignFile(F, MockGameDir + '/nvngx_dlssd.dll'); Rewrite(F); WriteLn(F, 'OFFICIAL_NVIDIA_DLSSD_V3_7_PAYLOAD'); CloseFile(F);

  CacheDir := IsolatedHome + '/.local/share/goverlay/optiscaler-stable';
  ForceDirectories(CacheDir);
  AssignFile(F, CacheDir + '/nvngx_dlss.dll'); Rewrite(F); WriteLn(F, 'OFFICIAL_NVIDIA_DLSS_V3_7_PAYLOAD'); CloseFile(F);
  AssignFile(F, CacheDir + '/nvngx_dlssd.dll'); Rewrite(F); WriteLn(F, 'OFFICIAL_NVIDIA_DLSSD_V3_7_PAYLOAD'); CloseFile(F);

  AssignFile(F, MockGameDir + '/goverlay.vars'); Rewrite(F);
  WriteLn(F, 'optiscalerversion=0.7.2');
  WriteLn(F, 'installed_dlls=nvngx_dlssd.dll');
  CloseFile(F);

  AssignFile(F, TestGameCfgDir + '/bgmod.conf'); Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
  WriteLn(F, 'GOVERLAY_OPTISCALER=0');
  CloseFile(F);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameCfgDir + '/bgmod';
    Proc.Parameters.Add(MockExe);
    Proc.Options := [poWaitOnExit];
    Proc.CurrentDirectory := MockGameDir;
    Proc.Execute;
    AssertEquals('bgmod should exit cleanly with 0', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  AssertFalse('Manifest-tracked nvngx_dlssd.dll must be deleted', FileExists(MockGameDir + '/nvngx_dlssd.dll'));
  AssertTrue('Untracked nvngx_dlss.dll must be preserved despite identical cache size', FileExists(MockGameDir + '/nvngx_dlss.dll'));
end;

procedure TBgmodSupervisorTests.TestBgmodInstallTracksNewlyAddedDllsAndPreservesPreExistingAfterReshade;
var
  Proc: TProcess;
  TestGameCfgDir, MockGameDir, MockExe, CacheDir: string;
  F: TextFile;
  Lines: TStringList;
  InstalledVal: string;
begin
  EnsureBgmodBinary;
  MockGameDir := IsolatedHome + '/games/InstallTrackTest/bin/x64';
  TestGameCfgDir := IsolatedHome + '/.local/share/goverlay/gameconfig/InstallTrackTest';
  ForceDirectories(MockGameDir);
  ForceDirectories(TestGameCfgDir);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameCfgDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameCfgDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  MockExe := MockGameDir + '/Game.exe';
  AssignFile(F, MockExe); Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(MockExe), &755);

  // Pre-existing native nvngx_dlss.dll (same size as SourceDir) + ReShade-only goverlay.vars
  AssignFile(F, MockGameDir + '/nvngx_dlss.dll'); Rewrite(F); WriteLn(F, 'OFFICIAL_NVIDIA_DLSS_V3_7_PAYLOAD'); CloseFile(F);
  AssignFile(F, MockGameDir + '/goverlay.vars'); Rewrite(F); WriteLn(F, 'reshadeproxy=dxgi.dll'); CloseFile(F);

  // Seed optiscaler-stable SourceDir with OptiScaler.dll, nvngx_dlss.dll, and nvngx_dlssd.dll
  CacheDir := IsolatedHome + '/.local/share/goverlay/optiscaler-stable';
  ForceDirectories(CacheDir);
  AssignFile(F, CacheDir + '/OptiScaler.dll'); Rewrite(F); WriteLn(F, 'MOCK_OPTISCALER_PROXY'); CloseFile(F);
  AssignFile(F, CacheDir + '/OptiScaler.ini'); Rewrite(F); WriteLn(F, '[Config]'); CloseFile(F);
  AssignFile(F, CacheDir + '/nvngx_dlss.dll'); Rewrite(F); WriteLn(F, 'OFFICIAL_NVIDIA_DLSS_V3_7_PAYLOAD'); CloseFile(F);
  AssignFile(F, CacheDir + '/nvngx_dlssd.dll'); Rewrite(F); WriteLn(F, 'OFFICIAL_NVIDIA_DLSSD_V3_7_PAYLOAD'); CloseFile(F);
  AssignFile(F, CacheDir + '/goverlay.vars'); Rewrite(F); WriteLn(F, 'optiscalerversion=0.7.2'); CloseFile(F);

  // Launch 1: enable OptiScaler (using winmm.dll so it doesn't collide with dxgi.dll)
  AssignFile(F, TestGameCfgDir + '/bgmod.conf'); Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
  WriteLn(F, 'GOVERLAY_OPTISCALER=1');
  WriteLn(F, 'DLL=winmm.dll');
  CloseFile(F);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameCfgDir + '/bgmod';
    Proc.Parameters.Add(MockExe);
    Proc.Options := [poWaitOnExit];
    Proc.CurrentDirectory := MockGameDir;
    Proc.Execute;
    AssertEquals('Launch 1 (install) should exit 0', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  AssertTrue('nvngx_dlssd.dll must be installed', FileExists(MockGameDir + '/nvngx_dlssd.dll'));
  AssertTrue('goverlay.vars must exist', FileExists(MockGameDir + '/goverlay.vars'));

  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(MockGameDir + '/goverlay.vars');
    InstalledVal := Lines.Values['installed_dlls'];
    AssertTrue('installed_dlls must include newly added nvngx_dlssd.dll', Pos('nvngx_dlssd.dll', InstalledVal) > 0);
    AssertEquals('installed_dlls must NOT include pre-existing nvngx_dlss.dll', 0, Pos('nvngx_dlss.dll', InstalledVal));
  finally
    Lines.Free;
  end;

  // Launch 2: disable OptiScaler -> pre-existing nvngx_dlss.dll restored/preserved, newly added nvngx_dlssd.dll removed
  AssignFile(F, TestGameCfgDir + '/bgmod.conf'); Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
  WriteLn(F, 'GOVERLAY_OPTISCALER=0');
  WriteLn(F, 'DLL=winmm.dll');
  CloseFile(F);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameCfgDir + '/bgmod';
    Proc.Parameters.Add(MockExe);
    Proc.Options := [poWaitOnExit];
    Proc.CurrentDirectory := MockGameDir;
    Proc.Execute;
    AssertEquals('Launch 2 (cleanup) should exit 0', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  AssertTrue('Pre-existing nvngx_dlss.dll must be preserved after OptiScaler disable', FileExists(MockGameDir + '/nvngx_dlss.dll'));
  AssertFalse('Newly added nvngx_dlssd.dll must be removed after OptiScaler disable', FileExists(MockGameDir + '/nvngx_dlssd.dll'));
end;

procedure TBgmodSupervisorTests.TestBgmodDisabledOptiscalerPurgesHelixSRLeftovers;
var
  Proc: TProcess;
  TestGameCfgDir, MockGameDir, MockExe: string;
  F: TextFile;
begin
  EnsureBgmodBinary;
  MockGameDir := IsolatedHome + '/games/HelixSRGame/bin';
  TestGameCfgDir := IsolatedHome + '/.local/share/goverlay/gameconfig/HelixSRGame';
  ForceDirectories(MockGameDir);
  ForceDirectories(TestGameCfgDir);

  // Copy bgmod binary to TestGameCfgDir
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameCfgDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameCfgDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  // Mock game executable (script with .exe name that runs true)
  MockExe := MockGameDir + '/Game.exe';
  AssignFile(F, MockExe);
  Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(MockExe), &755);

  // Seed HelixSR leftovers
  ForceDirectories(MockGameDir + '/HelixSR');
  AssignFile(F, MockGameDir + '/HelixSR/helixsr.dll'); Rewrite(F); WriteLn(F, 'HELIXSR_MOCK_DLL'); CloseFile(F);
  ForceDirectories(MockGameDir + '/helixsr-fg');
  AssignFile(F, MockGameDir + '/helixsr-fg/dummy.txt'); Rewrite(F); WriteLn(F, 'FG_DUMMY'); CloseFile(F);
  AssignFile(F, MockGameDir + '/helixsr.ini'); Rewrite(F); WriteLn(F, '[Upscaling]'); CloseFile(F);

  // Configure bgmod.conf with OptiScaler disabled (GOVERLAY_OPTISCALER=0)
  AssignFile(F, TestGameCfgDir + '/bgmod.conf'); Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
  WriteLn(F, 'GOVERLAY_OPTISCALER=0');
  WriteLn(F, 'DLL=dxgi.dll');
  CloseFile(F);

  // Run bgmod launching MockExe
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameCfgDir + '/bgmod';
    Proc.Parameters.Add(MockExe);
    Proc.Options := [poWaitOnExit];
    Proc.CurrentDirectory := MockGameDir;
    Proc.Execute;
    AssertEquals('bgmod should exit cleanly with 0', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  // HelixSR leftovers must be purged
  AssertFalse('HelixSR directory must be deleted', DirectoryExists(MockGameDir + '/HelixSR'));
  AssertFalse('helixsr-fg directory must be deleted', DirectoryExists(MockGameDir + '/helixsr-fg'));
  AssertFalse('helixsr.ini must be deleted', FileExists(MockGameDir + '/helixsr.ini'));
end;

procedure TBgmodSupervisorTests.TestBgmodFlatpakPathsAndLayerExport;
var
  Proc: TProcess;
  FlatpakBase, TestGameDir, MockGameDir, MockRunner, MockExe, OutFile: string;
  FlatpakVulkanDir, FlatpakReshadeDir: string;
  F: TextFile;
  Lines: TStringList;
  Content: string;
  EnvIndex: Integer;
begin
  EnsureBgmodBinary;
  FlatpakBase := IsolatedHome + '/.var/app/io.github.benjamimgois.goverlay';
  TestGameDir := FlatpakBase + '/data/goverlay/gameconfig/FlatpakTestGame';
  ForceDirectories(TestGameDir);

  MockGameDir := IsolatedHome + '/mock_flatpak_game';
  ForceDirectories(MockGameDir);

  // Set up mock Flatpak Vulkan implicit layers
  FlatpakVulkanDir := FlatpakBase + '/data/vulkan/implicit_layer.d';
  ForceDirectories(FlatpakVulkanDir);
  AssignFile(F, FlatpakVulkanDir + '/vksumi.json');
  Rewrite(F);
  WriteLn(F, '{"file_format_version": "1.0.0"}');
  CloseFile(F);

  // Set up mock Flatpak ReShade binaries and shaders
  FlatpakReshadeDir := FlatpakBase + '/data/goverlay/reshade';
  ForceDirectories(FlatpakReshadeDir + '/bin');
  ForceDirectories(FlatpakReshadeDir + '/shaders/Shaders');
  ForceDirectories(FlatpakReshadeDir + '/shaders/Textures');
  AssignFile(F, FlatpakReshadeDir + '/bin/ReShade64.dll');
  Rewrite(F);
  WriteLn(F, 'mock flatpak reshade64 dll');
  CloseFile(F);
  AssignFile(F, FlatpakReshadeDir + '/shaders/Shaders/mock_shader.fx');
  Rewrite(F);
  WriteLn(F, '// mock fx');
  CloseFile(F);

  // Copy bgmod binary to Flatpak gameconfig
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  MockExe := MockGameDir + '/game.exe';
  AssignFile(F, MockExe);
  Rewrite(F);
  WriteLn(F, 'mock windows pe binary');
  CloseFile(F);

  OutFile := MockGameDir + '/env_output.txt';
  if FileExists(OutFile) then DeleteFile(OutFile);

  MockRunner := TestGameDir + '/mock_runner.sh';
  AssignFile(F, MockRunner);
  Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'env > "' + OutFile + '"');
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(MockRunner), &755);

  AssignFile(F, TestGameDir + '/bgmod.conf');
  Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
  WriteLn(F, 'GOVERLAY_RESHADE=1');
  WriteLn(F, 'RESHADE_DLL=dxgi.dll');
  WriteLn(F, 'TARGET_EXE=game.exe');
  CloseFile(F);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameDir + '/bgmod';
    Proc.Parameters.Add(MockRunner);
    Proc.Parameters.Add(MockExe);
    Proc.Options := [poWaitOnExit];
    Proc.CurrentDirectory := TestGameDir;
    for EnvIndex := 1 to GetEnvironmentVariableCount do
      Proc.Environment.Add(GetEnvironmentString(EnvIndex));
    Proc.Environment.Add('STEAM_COMPAT_INSTALL_PATH=' + MockGameDir);
    Proc.Execute;
    AssertEquals('bgmod in Flatpak path should return exit status 0', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  // 1. Verify ReShade DLL deployed from Flatpak data dir
  AssertTrue('dxgi.dll should be deployed from Flatpak reshade bin', FileExists(MockGameDir + '/dxgi.dll'));

  // 2. Verify ReShade.ini generated with Flatpak Wine paths
  AssertTrue('ReShade.ini should be generated in game dir', FileExists(MockGameDir + '/ReShade.ini'));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(MockGameDir + '/ReShade.ini');
    Content := Lines.Text;
    AssertTrue('EffectSearchPaths should point to Flatpak reshade shaders',
      Pos('io.github.benjamimgois.goverlay\data\goverlay\reshade\shaders\Shaders', Content) > 0);
  finally
    Lines.Free;
  end;

  // 3. Verify VK_ADD_IMPLICIT_LAYER_PATH exported in runner environment with Flatpak vulkan implicit layers
  AssertTrue('env_output.txt should be created', FileExists(OutFile));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(OutFile);
    Content := Lines.Text;
    AssertTrue('VK_ADD_IMPLICIT_LAYER_PATH should include Flatpak implicit layer path',
      Pos('VK_ADD_IMPLICIT_LAYER_PATH=' + FlatpakVulkanDir, Content) > 0);
  finally
    Lines.Free;
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodFlatpakLaunchSplashViaFlatpakRun;
var
  Proc: TProcess;
  FlatpakBase, TestGameDir, MockBinDir, MockFlatpak, OutArgsFile, OutEnvFile: string;
  F: TextFile;
  Lines: TStringList;
  Content, OldPath, EnvLine: string;
  EnvIndex, WaitCount: Integer;
begin
  EnsureBgmodBinary;
  FlatpakBase := IsolatedHome + '/.var/app/io.github.benjamimgois.goverlay';
  TestGameDir := FlatpakBase + '/data/goverlay/gameconfig/FlatpakSplashGame';
  ForceDirectories(TestGameDir);

  MockBinDir := IsolatedHome + '/mock_flatpak_bin';
  ForceDirectories(MockBinDir);
  OutArgsFile := TestGameDir + '/flatpak_splash_args.txt';
  OutEnvFile := TestGameDir + '/flatpak_splash_env.txt';
  if FileExists(OutArgsFile) then DeleteFile(OutArgsFile);
  if FileExists(OutEnvFile) then DeleteFile(OutEnvFile);

  MockFlatpak := MockBinDir + '/flatpak';
  AssignFile(F, MockFlatpak);
  Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'echo "$*" > "' + OutArgsFile + '"');
  WriteLn(F, 'env > "' + OutEnvFile + '"');
  CloseFile(F);
  fpChmod(PChar(MockFlatpak), &755);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  AssignFile(F, TestGameDir + '/bgmod.conf');
  Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=1');
  WriteLn(F, 'GOVERLAY_MANGOHUD=1');
  CloseFile(F);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameDir + '/bgmod';
    Proc.Parameters.Add(FindTestHelperExecutable('true'));
    Proc.Options := [poWaitOnExit];
    OldPath := GetEnvironmentVariable('PATH');
    for EnvIndex := 1 to GetEnvironmentVariableCount do
    begin
      EnvLine := GetEnvironmentString(EnvIndex);
      if (Pos('PATH=', EnvLine) <> 1) and (Pos('LD_LIBRARY_PATH=', EnvLine) <> 1) then
        Proc.Environment.Add(EnvLine);
    end;
    Proc.Environment.Add('PATH=' + MockBinDir + ':' + OldPath);
    Proc.Environment.Add('LD_LIBRARY_PATH=/fake/steam/runtime/lib');
    if (GetEnvironmentVariable('DISPLAY') = '') and (GetEnvironmentVariable('WAYLAND_DISPLAY') = '') then
      Proc.Environment.Add('DISPLAY=:99');
    Proc.Execute;
    AssertEquals('bgmod should return 0', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  WaitCount := 0;
  while (not FileExists(OutArgsFile)) and (WaitCount < 30) do
  begin
    Sleep(100);
    Inc(WaitCount);
  end;

  AssertTrue('Mock flatpak splash args file should exist', FileExists(OutArgsFile));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(OutArgsFile);
    Content := Lines.Text;
    AssertTrue('Should invoke flatpak run --command=sh io.github.benjamimgois.goverlay',
      Pos('run --command=sh io.github.benjamimgois.goverlay', Content) > 0);
    AssertTrue('Should search /app/bin, /app/libexec, and fallback path for bgmod-splash',
      Pos('/app/libexec/bgmod-splash', Content) > 0);
    AssertTrue('Should pass --game=FlatpakSplashGame',
      Pos('--game=FlatpakSplashGame', Content) > 0);
    AssertTrue('Should pass --item=MangoHud',
      Pos('--item=MangoHud', Content) > 0);
  finally
    Lines.Free;
  end;

  AssertTrue('Mock flatpak splash env file should exist', FileExists(OutEnvFile));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(OutEnvFile);
    Content := Lines.Text;
    AssertFalse('LD_LIBRARY_PATH must be stripped when spawning Flatpak splash',
      Pos('LD_LIBRARY_PATH=/fake/steam/runtime/lib', Content) > 0);
  finally
    Lines.Free;
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodLauncherRuleSpacelessGameName;
var
  Proc: TProcess;
  TestGameCfgDir, MockGameDir, MockPrelauncher, MockRealExe, LogFile: string;
  F: TextFile;
  Lines: TStringList;
begin
  EnsureBgmodBinary;
  // Heroic/GOG uses "Cyberpunk2077" without a space
  MockGameDir := IsolatedHome + '/games/Cyberpunk2077';
  ForceDirectories(MockGameDir + '/bin/x64');
  TestGameCfgDir := IsolatedHome + '/.local/share/goverlay/gameconfig/Cyberpunk 2077';
  ForceDirectories(TestGameCfgDir);

  // Copy bgmod binary to TestGameCfgDir
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameCfgDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameCfgDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  MockPrelauncher := MockGameDir + '/REDprelauncher.exe';
  AssignFile(F, MockPrelauncher); Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(MockPrelauncher), &755);

  MockRealExe := MockGameDir + '/bin/x64/Cyberpunk2077.exe';
  AssignFile(F, MockRealExe); Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(MockRealExe), &755);

  AssignFile(F, TestGameCfgDir + '/bgmod.conf'); Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
  WriteLn(F, 'CENTRAL_LOGS=1');
  CloseFile(F);

  // Run bgmod passing the launcher executable
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameCfgDir + '/bgmod';
    Proc.Parameters.Add(MockPrelauncher);
    Proc.Options := [poWaitOnExit];
    Proc.CurrentDirectory := MockGameDir;
    Proc.Execute;
    AssertEquals('bgmod should exit cleanly', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  // Check central bgmod.log to verify GameDir was resolved to bin/x64/
  LogFile := IsolatedHome + '/.local/share/goverlay/logs/Cyberpunk 2077/bgmod.log';
  AssertTrue('bgmod.log should exist', FileExists(LogFile));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(LogFile);
    AssertTrue('Resolved GameDir should point to bin/x64/', Pos('bin/x64', Lines.Text) > 0);
    AssertTrue('Resolved TargetExeName should be Cyberpunk2077.exe', Pos('exe: Cyberpunk2077.exe', Lines.Text) > 0);
  finally
    Lines.Free;
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodLauncherRuleCaseInsensitive;
var
  Proc: TProcess;
  TestGameCfgDir, MockGameDir, MockPrelauncher, MockRealExe, LogFile: string;
  F: TextFile;
  Lines: TStringList;
begin
  EnsureBgmodBinary;
  MockGameDir := IsolatedHome + '/games/Cyberpunk2077CaseInsensitive';
  ForceDirectories(MockGameDir + '/bin/x64');
  TestGameCfgDir := IsolatedHome + '/.local/share/goverlay/gameconfig/Cyberpunk 2077 CaseInsensitive';
  ForceDirectories(TestGameCfgDir);

  // Copy bgmod binary to TestGameCfgDir
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameCfgDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameCfgDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  // Use a lowercase launcher name to exercise case-insensitive rule matching
  MockPrelauncher := MockGameDir + '/redprelauncher.exe';
  AssignFile(F, MockPrelauncher); Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(MockPrelauncher), &755);

  MockRealExe := MockGameDir + '/bin/x64/Cyberpunk2077.exe';
  AssignFile(F, MockRealExe); Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(MockRealExe), &755);

  AssignFile(F, TestGameCfgDir + '/bgmod.conf'); Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
  WriteLn(F, 'CENTRAL_LOGS=1');
  CloseFile(F);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameCfgDir + '/bgmod';
    Proc.Parameters.Add(MockPrelauncher);
    Proc.Options := [poWaitOnExit];
    Proc.CurrentDirectory := MockGameDir;
    Proc.Execute;
    AssertEquals('bgmod should exit cleanly', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  LogFile := IsolatedHome + '/.local/share/goverlay/logs/Cyberpunk 2077 CaseInsensitive/bgmod.log';
  AssertTrue('bgmod.log should exist', FileExists(LogFile));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(LogFile);
    AssertTrue('Resolved GameDir should point to bin/x64/', Pos('bin/x64', Lines.Text) > 0);
    AssertTrue('Lowercase launcher should resolve to Cyberpunk2077.exe',
      Pos('exe: Cyberpunk2077.exe', Lines.Text) > 0);
  finally
    Lines.Free;
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodSmartLauncherResolutionAndCustomRulesMerge;
var
  Proc: TProcess;
  TestGameCfgDir, MockGameDir, MockLauncher, MockRealExe, LogFile, UninstallerSrc: string;
  F: TextFile;
  Lines: TStringList;
  Ini: TIniFile;
begin
  EnsureBgmodBinary;

  // Part 1: Cities: Skylines II unlisted launcher resolved heuristically by bgmod & bgmod-uninstaller
  MockGameDir := IsolatedHome + '/games/Cities Skylines II';
  ForceDirectories(MockGameDir + '/Launcher');
  ForceDirectories(MockGameDir + '/Cities2_Data');
  TestGameCfgDir := IsolatedHome + '/.local/share/goverlay/gameconfig/Cities Skylines II';
  ForceDirectories(TestGameCfgDir);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameCfgDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameCfgDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  MockLauncher := MockGameDir + '/Launcher/dowser.exe';
  AssignFile(F, MockLauncher); Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(MockLauncher), &755);

  MockRealExe := MockGameDir + '/Cities2.exe';
  WritePEImportTestStub(MockRealExe, True, 'd3d11.dll');
  AssignFile(F, MockGameDir + '/UnityPlayer.dll'); Rewrite(F);
  WriteLn(F, 'UNITY_PLAYER');
  CloseFile(F);

  // Also include a custom [Launchers] entry in bgmod.conf to verify custom + default + heuristic coexistence
  AssignFile(F, TestGameCfgDir + '/bgmod.conf'); Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
  WriteLn(F, 'CENTRAL_LOGS=1');
  WriteLn(F, '[Launchers]');
  WriteLn(F, 'SomeOtherGame = CustomLauncher.exe|bin/OtherGame.exe');
  CloseFile(F);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameCfgDir + '/bgmod';
    Proc.Parameters.Add(MockLauncher);
    Proc.Options := [poWaitOnExit];
    Proc.CurrentDirectory := MockGameDir;
    Proc.Execute;
    AssertEquals('bgmod should exit cleanly for Cities Skylines II launcher', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  LogFile := IsolatedHome + '/.local/share/goverlay/logs/Cities Skylines II/bgmod.log';
  AssertTrue('Cities Skylines II bgmod.log should exist', FileExists(LogFile));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(LogFile);
    AssertTrue('Heuristic redirection logged',
      Pos('Heuristic executable detector redirected launcher', Lines.Text) > 0);
    AssertTrue('Resolved TargetExeName is Cities2.exe',
      Pos('exe: Cities2.exe', Lines.Text) > 0);
    AssertFalse('GameDir must not remain in Launcher subfolder',
      Pos('Game directory: ' + MockGameDir + '/Launcher', Lines.Text) > 0);
  finally
    Lines.Free;
  end;

  Ini := TIniFile.Create(TestGameCfgDir + '/bgmod.conf');
  try
    AssertEquals('Cached TARGET_EXE in bgmod.conf is Cities2.exe',
      'Cities2.exe', Ini.ReadString('Config', 'TARGET_EXE', ''));
  finally
    Ini.Free;
  end;

  // Verify bgmod-uninstaller also resolves Launcher/dowser.exe to MockGameDir (not Launcher/)
  UninstallerSrc := ExpandFileName(ExtractFilePath(GetBgmodBinaryPath) + 'bgmod-uninstaller');
  if FileExists(UninstallerSrc) then
  begin
    AssignFile(F, MockGameDir + '/goverlay.vars'); Rewrite(F);
    WriteLn(F, 'GOVERLAY_OPTISCALER=1');
    CloseFile(F);

    Proc := TProcess.Create(nil);
    try
      Proc.Executable := UninstallerSrc;
      Proc.Parameters.Add(MockLauncher);
      Proc.Options := [poWaitOnExit];
      Proc.CurrentDirectory := MockGameDir;
      Proc.Execute;
      AssertEquals('bgmod-uninstaller should exit cleanly', 0, Proc.ExitStatus);
    finally
      Proc.Free;
    end;
    AssertFalse('bgmod-uninstaller cleaned goverlay.vars from real game root',
      FileExists(MockGameDir + '/goverlay.vars'));
  end;

  // Part 2: Verify built-in [Launchers] rule still works when bgmod.conf has a custom [Launchers] entry
  MockGameDir := IsolatedHome + '/games/Cyberpunk2077MergedRules';
  ForceDirectories(MockGameDir + '/bin/x64');
  MockLauncher := MockGameDir + '/REDprelauncher.exe';
  AssignFile(F, MockLauncher); Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(MockLauncher), &755);

  MockRealExe := MockGameDir + '/bin/x64/Cyberpunk2077.exe';
  AssignFile(F, MockRealExe); Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(MockRealExe), &755);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameCfgDir + '/bgmod';
    Proc.Parameters.Add(MockLauncher);
    Proc.Options := [poWaitOnExit];
    Proc.CurrentDirectory := MockGameDir;
    Proc.Execute;
    AssertEquals('bgmod should exit cleanly for built-in rule with custom [Launchers] present', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(LogFile);
    AssertTrue('Built-in Cyberpunk2077 rule still matched alongside custom [Launchers] rule',
      Pos('exe: Cyberpunk2077.exe', Lines.Text) > 0);
  finally
    Lines.Free;
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodDeepUnrealWebView2Launcher;
var
  Proc: TProcess;
  TestGameCfgDir, MockGameDir, MockLauncher, MockRealExe: string;
  F: TextFile;
  Ini: TIniFile;
begin
  EnsureBgmodBinary;

  MockGameDir := IsolatedHome + '/games/NevernessToEverness';
  ForceDirectories(MockGameDir + '/Game/Client/HT/Binaries/Win64');
  TestGameCfgDir := IsolatedHome + '/.local/share/goverlay/gameconfig/NevernessToEverness';
  ForceDirectories(TestGameCfgDir);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameCfgDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameCfgDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  MockLauncher := MockGameDir + '/NTE.exe';
  AssignFile(F, MockLauncher); Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(MockLauncher), &755);
  AssignFile(F, MockGameDir + '/WebView2Loader.dll'); Rewrite(F); WriteLn(F, 'WV2'); CloseFile(F);

  MockRealExe := MockGameDir + '/Game/Client/HT/Binaries/Win64/HT-Win64-Shipping.exe';
  WritePEImportTestStub(MockRealExe, True, 'd3d12.dll');

  AssignFile(F, TestGameCfgDir + '/bgmod.conf'); Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
  WriteLn(F, 'CENTRAL_LOGS=1');
  CloseFile(F);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameCfgDir + '/bgmod';
    Proc.Parameters.Add(MockLauncher);
    Proc.Options := [poWaitOnExit];
    Proc.CurrentDirectory := MockGameDir;
    Proc.Execute;
    AssertEquals('bgmod should exit cleanly for depth-5 UE game launched via WebView2 exe', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  Ini := TIniFile.Create(TestGameCfgDir + '/bgmod.conf');
  try
    AssertEquals('Cached TARGET_EXE in bgmod.conf is HT-Win64-Shipping.exe',
      'HT-Win64-Shipping.exe', Ini.ReadString('Config', 'TARGET_EXE', ''));
    AssertEquals('Cached GAME_DIR in bgmod.conf is depth-5 Binaries/Win64 directory',
      MockGameDir + '/Game/Client/HT/Binaries/Win64',
      ExcludeTrailingPathDelimiter(Ini.ReadString('Config', 'GAME_DIR', '')));
  finally
    Ini.Free;
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodAndUninstallerCustomGameDirOverride;
var
  Proc: TProcess;
  TestGameCfgDir, MockGameDir, MockLauncher, AutoBinDir, AutoExe, CustomBinDir, ManualExe,
  UninstallerSrc, LogFile, CustomRelPath: string;
  F: TextFile;
  Ini: TIniFile;
  Lines: TStringList;
  EnvIdx: Integer;
begin
  EnsureBgmodBinary;

  MockGameDir := IsolatedHome + '/games/CustomOverrideGame';
  AutoBinDir := MockGameDir + '/bin/x64';
  CustomBinDir := MockGameDir + '/CustomBin';
  ForceDirectories(MockGameDir + '/Launcher');
  ForceDirectories(AutoBinDir);
  ForceDirectories(CustomBinDir + '/Engine'); // Presence of Engine/ proves Step 4 FindUEShippingExe is skipped
  ForceDirectories(CustomBinDir + '/DummySub/Binaries/Win64');

  TestGameCfgDir := IsolatedHome + '/.local/share/goverlay/gameconfig/CustomOverrideGame';
  ForceDirectories(TestGameCfgDir);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameCfgDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameCfgDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  MockLauncher := MockGameDir + '/Launcher/Start.exe';
  AssignFile(F, MockLauncher); Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(MockLauncher), &755);

  AutoExe := AutoBinDir + '/AutoGame.exe';
  WritePEImportTestStub(AutoExe, True, 'd3d12.dll');
  ManualExe := CustomBinDir + '/ManualGame.exe';
  WritePEImportTestStub(ManualExe, True, 'd3d12.dll');
  WritePEImportTestStub(CustomBinDir + '/DummySub/Binaries/Win64/WrongUe.exe', True, 'd3d12.dll');

  // 1. Valid CUSTOM_GAME_DIR using ~/ expansion
  CustomRelPath := '~/games/CustomOverrideGame/CustomBin';
  AssignFile(F, TestGameCfgDir + '/bgmod.conf'); Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
  WriteLn(F, 'CENTRAL_LOGS=1');
  WriteLn(F, 'CUSTOM_GAME_DIR=' + CustomRelPath);
  CloseFile(F);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameCfgDir + '/bgmod';
    Proc.Parameters.Add(MockLauncher);
    Proc.Options := [poWaitOnExit];
    Proc.CurrentDirectory := MockGameDir;
    Proc.Execute;
    AssertEquals('bgmod exits cleanly with CUSTOM_GAME_DIR override', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  Ini := TIniFile.Create(TestGameCfgDir + '/bgmod.conf');
  try
    AssertEquals('CUSTOM_GAME_DIR is preserved untouched in bgmod.conf',
      CustomRelPath, Ini.ReadString('Config', 'CUSTOM_GAME_DIR', ''));
    AssertEquals('GAME_DIR uses expanded CUSTOM_GAME_DIR instead of auto-detected bin/x64 or UE subdir',
      CustomBinDir, ExcludeTrailingPathDelimiter(Ini.ReadString('Config', 'GAME_DIR', '')));
    AssertEquals('TARGET_EXE resolves from CUSTOM_GAME_DIR',
      'ManualGame.exe', Ini.ReadString('Config', 'TARGET_EXE', ''));
  finally
    Ini.Free;
  end;

  // 2. bgmod-uninstaller parity for CUSTOM_GAME_DIR
  UninstallerSrc := ExpandFileName(ExtractFilePath(GetBgmodBinaryPath) + 'bgmod-uninstaller');
  AssertTrue('bgmod-uninstaller binary must exist alongside bgmod', FileExists(UninstallerSrc));
  AssignFile(F, CustomBinDir + '/OptiScaler.ini'); Rewrite(F); WriteLn(F, 'custom'); CloseFile(F);
  AssignFile(F, CustomBinDir + '/goverlay.vars'); Rewrite(F); WriteLn(F, 'upscalertype=0'); CloseFile(F);
  AssignFile(F, AutoBinDir + '/OptiScaler.ini'); Rewrite(F); WriteLn(F, 'auto'); CloseFile(F);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := UninstallerSrc;
    Proc.Parameters.Add(MockLauncher);
    Proc.Options := [poWaitOnExit];
    Proc.CurrentDirectory := MockGameDir;
    for EnvIdx := 1 to GetEnvironmentVariableCount do
      Proc.Environment.Add(GetEnvironmentString(EnvIdx));
    Proc.Environment.Add('BGMOD_CONFIG_DIR=' + TestGameCfgDir);
    Proc.Execute;
    AssertEquals('bgmod-uninstaller exits cleanly with CUSTOM_GAME_DIR override', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  AssertFalse('bgmod-uninstaller cleaned OptiScaler.ini in CUSTOM_GAME_DIR',
    FileExists(CustomBinDir + '/OptiScaler.ini'));
  AssertFalse('bgmod-uninstaller cleaned goverlay.vars in CUSTOM_GAME_DIR',
    FileExists(CustomBinDir + '/goverlay.vars'));
  AssertTrue('bgmod-uninstaller left AutoBinDir OptiScaler.ini untouched',
    FileExists(AutoBinDir + '/OptiScaler.ini'));

  // 3. Missing CUSTOM_GAME_DIR warns, leaves key untouched, and falls back to auto detection + diagnostic log
  // Remove WrongUe.exe so fallback heuristic resolves to AutoBinDir/AutoGame.exe
  DeleteFile(CustomBinDir + '/DummySub/Binaries/Win64/WrongUe.exe');
  AssignFile(F, TestGameCfgDir + '/bgmod.conf'); Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
  WriteLn(F, 'CENTRAL_LOGS=1');
  WriteLn(F, 'CUSTOM_GAME_DIR=/nonexistent/custom/game/dir');
  CloseFile(F);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameCfgDir + '/bgmod';
    Proc.Parameters.Add(MockLauncher);
    Proc.Options := [poWaitOnExit];
    Proc.CurrentDirectory := MockGameDir;
    Proc.Execute;
    AssertEquals('bgmod exits cleanly when CUSTOM_GAME_DIR falls back', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  Ini := TIniFile.Create(TestGameCfgDir + '/bgmod.conf');
  try
    AssertEquals('Missing CUSTOM_GAME_DIR value stays untouched in bgmod.conf',
      '/nonexistent/custom/game/dir', Ini.ReadString('Config', 'CUSTOM_GAME_DIR', ''));
    AssertEquals('Fallback GAME_DIR resolves to AutoBinDir',
      AutoBinDir, ExcludeTrailingPathDelimiter(Ini.ReadString('Config', 'GAME_DIR', '')));
    AssertEquals('Fallback TARGET_EXE resolves to AutoGame.exe',
      'AutoGame.exe', Ini.ReadString('Config', 'TARGET_EXE', ''));
  finally
    Ini.Free;
  end;

  LogFile := IsolatedHome + '/.local/share/goverlay/logs/CustomOverrideGame/bgmod.log';
  AssertTrue('CustomOverrideGame bgmod.log should exist', FileExists(LogFile));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(LogFile);
    AssertTrue('Missing CUSTOM_GAME_DIR warning logged',
      Pos('CUSTOM_GAME_DIR directory does not exist', Lines.Text) > 0);
    AssertTrue('Diagnostic redirect log includes score= and root=',
      (Pos('score=', Lines.Text) > 0) and (Pos('root=', Lines.Text) > 0));
  finally
    Lines.Free;
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodManualTargetExeOverride;
var
  Proc: TProcess;
  TestGameCfgDir, MockGameDir, AutoBinDir, CustomSubDir, MockLauncher, AutoExe, ChosenExe, ManualRelPath, TomlPath: string;
  F: TextFile;
  Ini: TIniFile;
  TomlLines: TStringList;
begin
  EnsureBgmodBinary;
  TestGameCfgDir := IsolatedHome + '/.local/share/goverlay/gameconfig/ManualExeTestGame';
  MockGameDir := IsolatedHome + '/games/ManualExeTestGame';
  AutoBinDir := MockGameDir + '/bin/x64';
  CustomSubDir := MockGameDir + '/CustomSub';
  ForceDirectories(TestGameCfgDir);
  ForceDirectories(MockGameDir + '/Launcher');
  ForceDirectories(AutoBinDir);
  ForceDirectories(CustomSubDir);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameCfgDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameCfgDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  MockLauncher := MockGameDir + '/Launcher/Start.exe';
  AssignFile(F, MockLauncher); Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(MockLauncher), &755);

  AutoExe := AutoBinDir + '/AutoGame.exe';
  WritePEImportTestStub(AutoExe, True, 'd3d12.dll');
  ChosenExe := CustomSubDir + '/ChosenExe.exe';
  WritePEImportTestStub(ChosenExe, True, 'd3d12.dll');

  ManualRelPath := '~/games/ManualExeTestGame/CustomSub/ChosenExe.exe';
  AssignFile(F, TestGameCfgDir + '/bgmod.conf'); Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
  WriteLn(F, 'CENTRAL_LOGS=1');
  WriteLn(F, 'GOVERLAY_LOSSLESS=1');
  WriteLn(F, 'INTERPOLATION_METHOD=mako');
  WriteLn(F, 'TARGET_EXE=AutoGame.exe');
  WriteLn(F, 'MANUAL_TARGET_EXE=' + ManualRelPath);
  CloseFile(F);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameCfgDir + '/bgmod';
    Proc.Parameters.Add(MockLauncher);
    Proc.Options := [poWaitOnExit];
    Proc.CurrentDirectory := MockGameDir;
    Proc.Execute;
    AssertEquals('bgmod exits cleanly with MANUAL_TARGET_EXE override', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  Ini := TIniFile.Create(TestGameCfgDir + '/bgmod.conf');
  try
    AssertEquals('MANUAL_TARGET_EXE is preserved untouched in bgmod.conf',
      ManualRelPath, Ini.ReadString('Config', 'MANUAL_TARGET_EXE', ''));
    AssertEquals('TARGET_EXE resolves to MANUAL_TARGET_EXE basename',
      'ChosenExe.exe', Ini.ReadString('Config', 'TARGET_EXE', ''));
    AssertEquals('GAME_DIR uses MANUAL_TARGET_EXE parent directory',
      CustomSubDir, ExcludeTrailingPathDelimiter(Ini.ReadString('Config', 'GAME_DIR', '')));
  finally
    Ini.Free;
  end;

  TomlPath := TestGameCfgDir + '/conf.toml';
  AssertTrue('conf.toml generated', FileExists(TomlPath));
  TomlLines := TStringList.Create;
  try
    TomlLines.LoadFromFile(TomlPath);
    AssertTrue('conf.toml active_in contains manual ChosenExe.exe',
      Pos('active_in = ["ChosenExe.exe"', TomlLines.Text) > 0);
  finally
    TomlLines.Free;
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodWrappersOrderAndValidation;
var
  Proc: TProcess;
  TestGameDir, Wrap1File, Wrap2File, MockGameFile, TraceFile, LogFile, TraceContent, LogContent: string;
  F: TextFile;
  Lines: TStringList;
begin
  EnsureBgmodBinary;
  TestGameDir := IsolatedHome + '/.local/share/goverlay/gameconfig/WrappersTestGame';
  ForceDirectories(TestGameDir);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  TraceFile := TestGameDir + '/trace.txt';
  if FileExists(TraceFile) then DeleteFile(TraceFile);

  Wrap1File := TestGameDir + '/wrap1.sh';
  AssignFile(F, Wrap1File); Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'echo "W1:$1|$2" >> "' + TraceFile + '"');
  WriteLn(F, 'shift 2');
  WriteLn(F, 'exec "$@"');
  CloseFile(F);
  fpChmod(PChar(Wrap1File), &755);

  Wrap2File := TestGameDir + '/wrap2.sh';
  AssignFile(F, Wrap2File); Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'echo "W2:$1" >> "' + TraceFile + '"');
  WriteLn(F, 'exec "$@"');
  CloseFile(F);
  fpChmod(PChar(Wrap2File), &755);

  MockGameFile := TestGameDir + '/mockgame.sh';
  AssignFile(F, MockGameFile); Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'echo "GAME:$*" >> "' + TraceFile + '"');
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(MockGameFile), &755);

  AssignFile(F, TestGameDir + '/bgmod.conf'); Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
  WriteLn(F, '[Wrappers]');
  WriteLn(F, Wrap1File + ' --what=idle:sleep "quoted arg"=1');
  WriteLn(F, 'nonexistent-wrapper-bin-xyz=1');
  WriteLn(F, Wrap2File);
  WriteLn(F, 'disabled-wrapper-xyz=0');
  CloseFile(F);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameDir + '/bgmod';
    Proc.Parameters.Add(MockGameFile);
    Proc.Parameters.Add('--game-flag');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    AssertEquals('bgmod should succeed when missing wrapper is skipped', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  AssertTrue('trace.txt should be created', FileExists(TraceFile));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(TraceFile);
    TraceContent := Lines.Text;
    AssertTrue('W1 received embedded = flag and unquoted arg', Pos('W1:--what=idle:sleep|quoted arg', TraceContent) > 0);
    AssertTrue('W2 received mockgame path as first arg', Pos('W2:' + MockGameFile, TraceContent) > 0);
    AssertTrue('GAME received --game-flag', Pos('GAME:--game-flag', TraceContent) > 0);
    AssertTrue('W1 executed before W2', Pos('W1:', TraceContent) < Pos('W2:', TraceContent));
    AssertTrue('W2 executed before GAME', Pos('W2:', TraceContent) < Pos('GAME:', TraceContent));
  finally
    Lines.Free;
  end;

  LogFile := IsolatedHome + '/.local/share/goverlay/logs/WrappersTestGame/bgmod.log';
  AssertTrue('bgmod.log should exist', FileExists(LogFile));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(LogFile);
    LogContent := Lines.Text;
    AssertTrue('Missing wrapper warning logged', Pos('Skipping wrapper "nonexistent-wrapper-bin-xyz"', LogContent) > 0);
    AssertFalse('Disabled wrapper not logged as used', Pos('Using wrapper: disabled-wrapper-xyz', LogContent) > 0);
  finally
    Lines.Free;
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodPreAndPostLaunchHooks;
var
  Proc: TProcess;
  TestGameDir, MockGameFile, TraceFile, LogFile, TraceContent, LogContent: string;
  F: TextFile;
  Lines: TStringList;
  EnvIdx: Integer;
begin
  EnsureBgmodBinary;
  TestGameDir := IsolatedHome + '/.local/share/goverlay/gameconfig/HooksTestGame';
  ForceDirectories(TestGameDir);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  TraceFile := TestGameDir + '/hooks_trace.txt';
  if FileExists(TraceFile) then DeleteFile(TraceFile);

  MockGameFile := TestGameDir + '/mockgame.sh';
  AssignFile(F, MockGameFile); Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'echo "GAME:$MANGOHUD" >> "' + TraceFile + '"');
  WriteLn(F, 'exit 42');
  CloseFile(F);
  fpChmod(PChar(MockGameFile), &755);

  AssignFile(F, TestGameDir + '/bgmod.conf'); Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
  WriteLn(F, 'GOVERLAY_MANGOHUD=1');
  WriteLn(F, '[PreLaunch]');
  WriteLn(F, 'echo "PRE:$MANGOHUD" >> "' + TraceFile + '"=1');
  WriteLn(F, 'false=1');
  WriteLn(F, 'sleep 10=1');
  WriteLn(F, '[PostLaunch]');
  WriteLn(F, 'echo "POST:$MANGOHUD" >> "' + TraceFile + '"=1');
  CloseFile(F);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameDir + '/bgmod';
    Proc.Parameters.Add(MockGameFile);
    for EnvIdx := 1 to GetEnvironmentVariableCount do
      Proc.Environment.Add(GetEnvironmentString(EnvIdx));
    Proc.Environment.Add('BGMOD_HOOK_TIMEOUT=1');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    AssertEquals('bgmod must preserve game exit code 42 even with hooks', 42, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  AssertTrue('hooks_trace.txt should exist', FileExists(TraceFile));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(TraceFile);
    TraceContent := Lines.Text;
    AssertTrue('PreLaunch ran with clean env (MANGOHUD empty)', Pos('PRE:' + LineEnding, TraceContent) > 0);
    AssertTrue('Game ran with MANGOHUD=1', Pos('GAME:1', TraceContent) > 0);
    AssertTrue('PostLaunch ran after non-zero exit with clean env', Pos('POST:' + LineEnding, TraceContent) > 0);
    AssertTrue('PreLaunch ran before Game', Pos('PRE:', TraceContent) < Pos('GAME:1', TraceContent));
    AssertTrue('Game ran before PostLaunch', Pos('GAME:1', TraceContent) < Pos('POST:', TraceContent));
  finally
    Lines.Free;
  end;

  LogFile := IsolatedHome + '/.local/share/goverlay/logs/HooksTestGame/bgmod.log';
  AssertTrue('bgmod.log should exist', FileExists(LogFile));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(LogFile);
    LogContent := Lines.Text;
    AssertTrue('PreLaunch failing exit code logged', Pos('[PreLaunch] Warning: Exited with code 1: false', LogContent) > 0);
    AssertTrue('PreLaunch timeout warning logged', Pos('[PreLaunch] Warning: Command timed out after 1s', LogContent) > 0);
  finally
    Lines.Free;
  end;
end;

// Regression: a hook whose output arrives as several lines in one read
// (like nvibrant) crashed bgmod with an access violation, because the line
// flusher overwrote the string it was still iterating over.
procedure TBgmodSupervisorTests.TestBgmodHookMultiLineOutput;
var
  Proc: TProcess;
  TestGameDir, MockGameFile, HookScript, LogFile, LogContent: string;
  F: TextFile;
  Lines: TStringList;
  EnvIdx, i: Integer;
begin
  EnsureBgmodBinary;
  TestGameDir := IsolatedHome + '/.local/share/goverlay/gameconfig/HookOutputTestGame';
  ForceDirectories(TestGameDir);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  MockGameFile := TestGameDir + '/mockgame.sh';
  AssignFile(F, MockGameFile); Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'exit 42');
  CloseFile(F);
  fpChmod(PChar(MockGameFile), &755);

  // Emits all lines with a single write. The short first line makes the
  // freed read buffer get reused by the next log string, which reliably
  // garbled the following lines before the fix. The second printf mimics
  // nvibrant's output, which crashed bgmod for THE FINALS.
  HookScript := TestGameDir + '/multiline_hook.sh';
  AssignFile(F, HookScript); Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'printf ''AAAA\nline-one-x\nline-two-y\nline-thr-z\n''');
  WriteLn(F, 'sleep 0.2');
  Write(F, 'printf ''Driver version: (620.73.04)\n\nDisplay 0:\n');
  for i := 0 to 39 do
    Write(F, '- (' + IntToStr(i) + ', DP  ) - Set vibrance (  360) - line ' + IntToStr(i) + ' of hook output\n');
  WriteLn(F, '''');
  CloseFile(F);
  fpChmod(PChar(HookScript), &755);

  AssignFile(F, TestGameDir + '/bgmod.conf'); Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
  WriteLn(F, '[PreLaunch]');
  WriteLn(F, HookScript + '=1');
  WriteLn(F, '[PostLaunch]');
  WriteLn(F, HookScript + '=1');
  CloseFile(F);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameDir + '/bgmod';
    Proc.Parameters.Add(MockGameFile);
    for EnvIdx := 1 to GetEnvironmentVariableCount do
      Proc.Environment.Add(GetEnvironmentString(EnvIdx));
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    AssertEquals('bgmod must survive multi-line hook output and keep exit code 42', 42, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  LogFile := IsolatedHome + '/.local/share/goverlay/logs/HookOutputTestGame/bgmod.log';
  AssertTrue('bgmod.log should exist', FileExists(LogFile));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(LogFile);
    LogContent := Lines.Text;
    AssertTrue('PreLaunch short line logged', Pos('[PreLaunch] AAAA', LogContent) > 0);
    AssertTrue('PreLaunch line-one-x logged', Pos('[PreLaunch] line-one-x', LogContent) > 0);
    AssertTrue('PreLaunch line-two-y logged', Pos('[PreLaunch] line-two-y', LogContent) > 0);
    AssertTrue('PreLaunch line-thr-z logged', Pos('[PreLaunch] line-thr-z', LogContent) > 0);
    AssertTrue('PostLaunch line-thr-z logged', Pos('[PostLaunch] line-thr-z', LogContent) > 0);
    AssertTrue('PreLaunch first line logged', Pos('[PreLaunch] Driver version: (620.73.04)', LogContent) > 0);
    AssertTrue('PreLaunch last line logged', Pos('[PreLaunch] - (39, DP  ) - Set vibrance (  360) - line 39 of hook output', LogContent) > 0);
    AssertTrue('PreLaunch completed', Pos('[PreLaunch] Completed (exit code 0)', LogContent) > 0);
    AssertTrue('PostLaunch last line logged', Pos('[PostLaunch] - (39, DP  ) - Set vibrance (  360) - line 39 of hook output', LogContent) > 0);
    AssertTrue('PostLaunch completed', Pos('[PostLaunch] Completed (exit code 0)', LogContent) > 0);
  finally
    Lines.Free;
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodSensitiveArgRedaction;
var
  Proc: TProcess;
  TestGameCfgDir, MockGameDir, MockExe, LogFile, Content: string;
  SecretPassword, SecretUser, SecretToken: string;
  F: TextFile;
  Lines: TStringList;
  i: Integer;
  LoginTokenRedacted: Boolean;
begin
  EnsureBgmodBinary;
  TestGameCfgDir := IsolatedHome + '/.local/share/goverlay/gameconfig/RedactionTestGame';
  MockGameDir := IsolatedHome + '/.local/share/goverlay/mock_game_redaction';
  ForceDirectories(TestGameCfgDir);
  ForceDirectories(MockGameDir);

  // Copy bgmod binary to TestGameCfgDir
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameCfgDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameCfgDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  MockExe := MockGameDir + '/game.exe';
  AssignFile(F, MockExe); Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(MockExe), &755);

  AssignFile(F, TestGameCfgDir + '/bgmod.conf'); Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
  CloseFile(F);

  SecretPassword := 'PasswordSecretValue123';
  SecretUser := 'EpicUserSecretValue456';
  SecretToken := 'AuthLoginTokenSecret789';

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameCfgDir + '/bgmod';
    Proc.Parameters.Add(MockExe);
    Proc.Parameters.Add('-AUTH_PASSWORD=' + SecretPassword);
    Proc.Parameters.Add('-epicuserid=' + SecretUser);
    Proc.Parameters.Add('-AUTH_LOGIN');
    Proc.Parameters.Add(SecretToken);
    Proc.Options := [poWaitOnExit];
    Proc.CurrentDirectory := MockGameDir;
    Proc.Execute;
    AssertEquals('bgmod should exit cleanly', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  LogFile := IsolatedHome + '/.local/share/goverlay/logs/RedactionTestGame/bgmod.log';
  AssertTrue('bgmod.log should exist', FileExists(LogFile));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(LogFile);
    Content := Lines.Text;

    AssertTrue('AUTH_PASSWORD value must be redacted',
      Pos('-AUTH_PASSWORD=[REDACTED]', Content) > 0);
    AssertTrue('epicuserid value must be redacted',
      Pos('-epicuserid=[REDACTED]', Content) > 0);
    LoginTokenRedacted := False;
    for i := 0 to Lines.Count - 2 do
      if (Pos('-AUTH_LOGIN', Lines[i]) > 0) and
         (Pos('[REDACTED]', Lines[i + 1]) > 0) then
        LoginTokenRedacted := True;
    AssertTrue('AUTH_LOGIN token must be redacted as the next log value', LoginTokenRedacted);
    AssertFalse('Password secret must not leak into bgmod.log',
      Pos(SecretPassword, Content) > 0);
    AssertFalse('Epic user id secret must not leak into bgmod.log',
      Pos(SecretUser, Content) > 0);
    AssertFalse('Auth login token secret must not leak into bgmod.log',
      Pos(SecretToken, Content) > 0);
  finally
    Lines.Free;
  end;
end;

procedure TBgmodSupervisorTests.TestBgmodWineDllOverridesSemicolonDelimiter;
var
  Proc: TProcess;
  TestGameCfgDir, MockGameDir, MockExe, LogFile, Content, EnvStr: string;
  F: TextFile;
  Lines: TStringList;
  EnvIndex: Integer;
begin
  EnsureBgmodBinary;
  TestGameCfgDir := IsolatedHome + '/.local/share/goverlay/gameconfig/WineDllOverridesTestGame';
  MockGameDir := IsolatedHome + '/.local/share/goverlay/mock_game_winedlloverrides';
  ForceDirectories(TestGameCfgDir);
  ForceDirectories(MockGameDir);
  ForceDirectories(IsolatedHome + '/.local/share/goverlay/optiscaler-stable');
  ForceDirectories(IsolatedHome + '/.local/share/goverlay/reshade/bin');

  // Copy bgmod binary to TestGameCfgDir
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(TestGameCfgDir + '/bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(TestGameCfgDir + '/bgmod'), &755);
  finally
    Proc.Free;
  end;

  MockExe := MockGameDir + '/game.exe';
  AssignFile(F, MockExe); Rewrite(F);
  WriteLn(F, '#!' + FindTestHelperExecutable('sh'));
  WriteLn(F, 'exit 0');
  CloseFile(F);
  fpChmod(PChar(MockExe), &755);

  // Seed OptiScaler and ReShade payloads so both proxies are deployed
  AssignFile(F, IsolatedHome + '/.local/share/goverlay/optiscaler-stable/OptiScaler.dll');
  Rewrite(F);
  WriteLn(F, 'MOCK_OPTISCALER_DLL');
  CloseFile(F);

  AssignFile(F, IsolatedHome + '/.local/share/goverlay/reshade/bin/ReShade64.dll');
  Rewrite(F);
  WriteLn(F, 'MOCK_RESHADE_64_PAYLOAD');
  CloseFile(F);

  AssignFile(F, TestGameCfgDir + '/bgmod.conf'); Rewrite(F);
  WriteLn(F, '[Config]');
  WriteLn(F, 'SHOW_LAUNCH_SPLASH=0');
  WriteLn(F, 'GOVERLAY_OPTISCALER=1');
  WriteLn(F, 'GOVERLAY_RESHADE=1');
  WriteLn(F, 'DLL=version.dll');
  WriteLn(F, 'RESHADE_DLL=dxgi.dll');
  CloseFile(F);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := TestGameCfgDir + '/bgmod';
    Proc.Parameters.Add(MockExe);
    Proc.Options := [poWaitOnExit];
    Proc.CurrentDirectory := MockGameDir;
    // Preserve the environment but drop any inherited override list so the
    // expected value starts empty.
    for EnvIndex := 1 to GetEnvironmentVariableCount do
    begin
      EnvStr := GetEnvironmentString(EnvIndex);
      if Pos('WINEDLLOVERRIDES=', UpperCase(EnvStr)) <> 1 then
        Proc.Environment.Add(EnvStr);
    end;
    Proc.Execute;
    AssertEquals('bgmod should exit cleanly', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  LogFile := IsolatedHome + '/.local/share/goverlay/logs/WineDllOverridesTestGame/bgmod.log';
  AssertTrue('bgmod.log should exist', FileExists(LogFile));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(LogFile);
    Content := Lines.Text;
    AssertTrue('WINEDLLOVERRIDES should join OptiScaler and ReShade with a semicolon',
      Pos('Export WINEDLLOVERRIDES=version=n,b;dxgi=n,b', Content) > 0);
  finally
    Lines.Free;
  end;
end;

procedure TReShadeLogicTests.TestUnixPathToWinePath;
begin
  AssertEquals('Empty path', '', UnixPathToWinePath(''));
  AssertEquals('Root path', 'Z:\', UnixPathToWinePath('/'));
  AssertEquals('Standard path', 'Z:\home\user\.local\share\goverlay\reshade\Shaders',
    UnixPathToWinePath('/home/user/.local/share/goverlay/reshade/Shaders'));
  AssertEquals('Trailing slash preserved as backslash', 'Z:\opt\games\',
    UnixPathToWinePath('/opt/games/'));
end;

procedure TReShadeLogicTests.TestGetGOverlayBaseDataPath;
var
  FlatpakSample, NativeSample, Resolved: string;
begin
  FlatpakSample := '/var/home/bazzite/.var/app/io.github.benjamimgois.goverlay/data/goverlay/gameconfig/Control Ultimate Edition/bgmod';
  Resolved := GetGOverlayBaseDataPath(FlatpakSample);
  AssertEquals('Flatpak base data path correctly extracted',
    '/var/home/bazzite/.var/app/io.github.benjamimgois.goverlay/data/goverlay/', Resolved);

  NativeSample := '/home/benjamim/.local/share/goverlay/gameconfig/Control/bgmod';
  Resolved := GetGOverlayBaseDataPath(NativeSample);
  AssertTrue('Native base data path ends with goverlay/',
    Pos('goverlay/', Resolved) > 0);
end;

procedure TReShadeLogicTests.TestReShadeDirectoryLayout;
var
  BaseDir, BinDir, ShadersDir, PresetsDir: string;
begin
  BaseDir := GetReShadeBasePath;
  BinDir := GetReShadeBinPath;
  ShadersDir := GetReShadeShadersPath;
  PresetsDir := GetReShadePresetsPath;

  AssertTrue('BaseDir contains reshade', Pos('reshade', BaseDir) > 0);
  AssertTrue('BinDir is under BaseDir', Pos(BaseDir, BinDir) = 1);
  AssertTrue('ShadersDir is under BaseDir', Pos(BaseDir, ShadersDir) = 1);
  AssertTrue('PresetsDir is under BaseDir', Pos(BaseDir, PresetsDir) = 1);

  EnsureReShadeDirectories;
  AssertTrue('BaseDir exists after ensure', DirectoryExists(BaseDir));
  AssertTrue('BinDir exists after ensure', DirectoryExists(BinDir));
  AssertTrue('ShadersDir exists after ensure', DirectoryExists(ShadersDir));
  AssertTrue('PresetsDir exists after ensure', DirectoryExists(PresetsDir));
end;

procedure TReShadeLogicTests.TestReShadeIniPathFormatting;
var
  ShadersDir, WineShaders, EffectPaths, TexturePaths, FlatpakShaders, DualSearchPaths: string;
begin
  ShadersDir := '/home/user/.local/share/goverlay/reshade/Shaders';
  WineShaders := UnixPathToWinePath(ShadersDir);
  EffectPaths := '.\,' + WineShaders + '\**';
  TexturePaths := '.\,' + WineShaders + '\**';

  AssertEquals('EffectSearchPaths format', '.\,Z:\home\user\.local\share\goverlay\reshade\Shaders\**', EffectPaths);
  AssertEquals('TextureSearchPaths format', '.\,Z:\home\user\.local\share\goverlay\reshade\Shaders\**', TexturePaths);

  // Test dual-path search path builder with Flatpak /var/home path
  FlatpakShaders := '/var/home/bazzite/.var/app/io.github.benjamimgois.goverlay/data/goverlay/reshade/shaders/Shaders';
  DualSearchPaths := BuildReShadeSearchPath(FlatpakShaders);

  AssertTrue('Dual path includes primary Z:\var\home path',
    Pos('Z:\var\home\bazzite\.var\app\io.github.benjamimgois.goverlay\data\goverlay\reshade\shaders\Shaders', DualSearchPaths) > 0);
  AssertTrue('Dual path includes primary recursive path',
    Pos('Z:\var\home\bazzite\.var\app\io.github.benjamimgois.goverlay\data\goverlay\reshade\shaders\Shaders\**', DualSearchPaths) > 0);
  AssertTrue('Dual path includes alternate Z:\home path',
    Pos('Z:\home\bazzite\.var\app\io.github.benjamimgois.goverlay\data\goverlay\reshade\shaders\Shaders', DualSearchPaths) > 0);
  AssertTrue('Dual path includes alternate recursive path',
    Pos('Z:\home\bazzite\.var\app\io.github.benjamimgois.goverlay\data\goverlay\reshade\shaders\Shaders\**', DualSearchPaths) > 0);
end;

procedure TReShadeLogicTests.TestReShadeInstalledVersionFallbackAndMetadata;
var
  BaseDir, BinDir, VerFile: string;
  SL: TStringList;
begin
  BaseDir := GetReShadeBasePath;
  BinDir := GetReShadeBinPath;
  VerFile := IncludeTrailingPathDelimiter(BaseDir) + 'version.txt';

  // 1. Initially nothing exists -> empty string
  if FileExists(VerFile) then DeleteFile(VerFile);
  if FileExists(BinDir + '/ReShade64.dll') then DeleteFile(BinDir + '/ReShade64.dll');
  AssertEquals('Not installed returns empty', '', GetReShadeInstalledVersion);

  // 2. DLL exists but no version.txt -> fallback to 6.4.0
  EnsureReShadeDirectories;
  SL := TStringList.Create;
  try
    SL.SaveToFile(BinDir + '/ReShade64.dll');
  finally
    SL.Free;
  end;
  AssertEquals('Fallback to 6.4.0 when DLL present without version.txt', '6.4.0', GetReShadeInstalledVersion);

  // 3. version.txt exists -> returns version.txt content
  SL := TStringList.Create;
  try
    SL.Add('6.8.0');
    SL.SaveToFile(VerFile);
  finally
    SL.Free;
  end;
  AssertEquals('Returns version from version.txt', '6.8.0', GetReShadeInstalledVersion);

  // 4. version.txt with leading v -> stripped
  SL := TStringList.Create;
  try
    SL.Add('v6.8.0');
    SL.SaveToFile(VerFile);
  finally
    SL.Free;
  end;
  AssertEquals('Leading v stripped from version.txt', '6.8.0', GetReShadeInstalledVersion);

  // Cleanup
  if FileExists(VerFile) then DeleteFile(VerFile);
  if FileExists(BinDir + '/ReShade64.dll') then DeleteFile(BinDir + '/ReShade64.dll');
end;

procedure TReShadeLogicTests.TestParseReShadeMeHtml;
var
  Html, Url, Ver: string;
begin
  // Valid link in HTML
  Html := '<p><a href="/downloads/ReShade_Setup_6.8.0_Addon.exe" class="button">Download ReShade 6.8.0</a></p>';
  Ver := ParseReShadeMeHtml(Html, Url);
  AssertEquals('Parsed version', '6.8.0', Ver);
  AssertEquals('Generated Addon URL', 'https://reshade.me/downloads/ReShade_Setup_6.8.0_Addon.exe', Url);

  // reshade.me lists the plain installer before the add-on one
  Html := '<p><a href="/downloads/ReShade_Setup_6.9.0.exe" class="button">Download ReShade 6.9.0</a></p>' + LineEnding +
          '<p><a href="/downloads/ReShade_Setup_6.9.0_Addon.exe" class="button">Download</a></p>';
  Ver := ParseReShadeMeHtml(Html, Url);
  AssertEquals('Version from the add-on link only', '6.9.0', Ver);
  AssertEquals('URL from the add-on link', 'https://reshade.me/downloads/ReShade_Setup_6.9.0_Addon.exe', Url);

  // No match
  Html := '<html><body>No downloads here</body></html>';
  Ver := ParseReShadeMeHtml(Html, Url);
  AssertEquals('Empty on no match', '', Ver);
  AssertEquals('Empty URL on no match', '', Url);
end;

procedure TReShadeLogicTests.TestReShadeCoreHeadersCheck;
var
  ShadersDir: string;
  F: TextFile;
begin
  ShadersDir := IsolatedHome + '/.local/share/goverlay/reshade/shaders';
  ForceDirectories(ShadersDir + '/Shaders/SweetFX');

  // Shaders/ exists from an optional pack, but ReShade.fxh and ReShadeUI.fxh are missing
  AssertFalse('AreReShadeCoreHeadersPresent must be False when headers are missing',
    AreReShadeCoreHeadersPresent(ShadersDir));

  // Only ReShade.fxh present -> still False
  AssignFile(F, ShadersDir + '/Shaders/ReShade.fxh');
  Rewrite(F); WriteLn(F, '// header'); CloseFile(F);
  AssertFalse('AreReShadeCoreHeadersPresent must be False when ReShadeUI.fxh is missing',
    AreReShadeCoreHeadersPresent(ShadersDir));

  // Both ReShade.fxh and ReShadeUI.fxh present -> True
  AssignFile(F, ShadersDir + '/Shaders/ReShadeUI.fxh');
  Rewrite(F); WriteLn(F, '// ui header'); CloseFile(F);
  AssertTrue('AreReShadeCoreHeadersPresent must be True when both headers exist',
    AreReShadeCoreHeadersPresent(ShadersDir));
end;

procedure TReShadeLogicTests.TestIsReShadeUpdateAvailable;
begin
  AssertTrue('6.8.0 -> 6.9.0 is update', IsReShadeUpdateAvailable('6.8.0', '6.9.0'));
  AssertTrue('6.8.0 -> v6.9.0 strips leading v', IsReShadeUpdateAvailable('6.8.0', 'v6.9.0'));
  AssertFalse('6.9.0 -> 6.9.0 is not update', IsReShadeUpdateAvailable('6.9.0', '6.9.0'));
  AssertFalse('6.9.0 -> 6.8.0 downgrade is not update', IsReShadeUpdateAvailable('6.9.0', '6.8.0'));
  AssertFalse('Empty installed version returns False', IsReShadeUpdateAvailable('', '6.9.0'));
  AssertFalse('Empty remote version returns False', IsReShadeUpdateAvailable('6.8.0', ''));
end;

procedure TSyncGameWrapperBinariesTests.TestSyncOutdatedWrappersPreservingConfigs;
var
  BaseDir, BgmodTemplateDir, GameDir: string;
  F: TextFile;
  Lines: TStringList;
begin
  BaseDir := IsolatedHome + '/.local/share/goverlay';
  BgmodTemplateDir := BaseDir + '/bgmod';
  GameDir := BaseDir + '/gameconfig/DyingLight2';

  ForceDirectories(BgmodTemplateDir);
  ForceDirectories(GameDir);

  // 1. Create fresh template files
  AssignFile(F, BgmodTemplateDir + '/bgmod'); Rewrite(F); WriteLn(F, 'NEW_BGMOD_BINARY_CONTENT'); CloseFile(F);
  AssignFile(F, BgmodTemplateDir + '/bgmod-uninstaller'); Rewrite(F); WriteLn(F, 'NEW_UNINSTALLER_CONTENT'); CloseFile(F);
  AssignFile(F, BgmodTemplateDir + '/bgmod-splash'); Rewrite(F); WriteLn(F, 'NEW_SPLASH_CONTENT'); CloseFile(F);

  // 2. Create outdated wrapper in game folder, alongside user configs
  AssignFile(F, GameDir + '/bgmod'); Rewrite(F); WriteLn(F, 'OLD_OUTDATED_BGMOD'); CloseFile(F);
  AssignFile(F, GameDir + '/bgmod.conf'); Rewrite(F); WriteLn(F, 'USER_CUSTOM_CONFIG=1'); CloseFile(F);
  AssignFile(F, GameDir + '/MangoHud.conf'); Rewrite(F); WriteLn(F, 'fps_limit=60'); CloseFile(F);

  // Run the sync
  SyncAllGameConfigBinaries;

  // 3. Verify bgmod, uninstaller and splash were updated to the new content
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(GameDir + '/bgmod');
    AssertEquals('bgmod should be updated to match template', 'NEW_BGMOD_BINARY_CONTENT', Trim(Lines.Text));

    Lines.LoadFromFile(GameDir + '/bgmod-uninstaller');
    AssertEquals('bgmod-uninstaller should be updated to match template', 'NEW_UNINSTALLER_CONTENT', Trim(Lines.Text));

    Lines.LoadFromFile(GameDir + '/bgmod-splash');
    AssertEquals('bgmod-splash should be copied from template', 'NEW_SPLASH_CONTENT', Trim(Lines.Text));

    // 4. Verify user configs are preserved
    Lines.LoadFromFile(GameDir + '/bgmod.conf');
    AssertEquals('bgmod.conf user config must be preserved', 'USER_CUSTOM_CONFIG=1', Trim(Lines.Text));

    Lines.LoadFromFile(GameDir + '/MangoHud.conf');
    AssertEquals('MangoHud.conf user config must be preserved', 'fps_limit=60', Trim(Lines.Text));

    // 5. Verify fgmod symlink exists
    AssertTrue('fgmod symlink must exist', FileExists(GameDir + '/fgmod'));
  finally
    Lines.Free;
  end;
end;

procedure TSyncGameWrapperBinariesTests.TestSyncPreservesMultipleGameDirectories;
var
  BaseDir, BgmodTemplateDir, GameA, GameB: string;
  F: TextFile;
  Lines: TStringList;
begin
  BaseDir := IsolatedHome + '/.local/share/goverlay';
  BgmodTemplateDir := BaseDir + '/bgmod';
  GameA := BaseDir + '/gameconfig/GameA';
  GameB := BaseDir + '/gameconfig/GameB';

  ForceDirectories(BgmodTemplateDir);
  ForceDirectories(GameA);
  ForceDirectories(GameB);

  // 1. Create fresh template files
  AssignFile(F, BgmodTemplateDir + '/bgmod'); Rewrite(F); WriteLn(F, 'MASTER_BGMOD'); CloseFile(F);
  AssignFile(F, BgmodTemplateDir + '/bgmod-uninstaller'); Rewrite(F); WriteLn(F, 'MASTER_UNINSTALLER'); CloseFile(F);

  // 2. Set up two existing games with stale binaries
  AssignFile(F, GameA + '/bgmod'); Rewrite(F); WriteLn(F, 'STALE_A'); CloseFile(F);
  AssignFile(F, GameA + '/bgmod.conf'); Rewrite(F); WriteLn(F, 'GAME_A_CONFIG=1'); CloseFile(F);

  AssignFile(F, GameB + '/bgmod'); Rewrite(F); WriteLn(F, 'STALE_B'); CloseFile(F);
  AssignFile(F, GameB + '/bgmod.conf'); Rewrite(F); WriteLn(F, 'GAME_B_CONFIG=2'); CloseFile(F);

  SyncAllGameConfigBinaries;

  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(GameA + '/bgmod');
    AssertEquals('GameA bgmod must be updated', 'MASTER_BGMOD', Trim(Lines.Text));
    Lines.LoadFromFile(GameA + '/bgmod.conf');
    AssertEquals('GameA config must be preserved', 'GAME_A_CONFIG=1', Trim(Lines.Text));

    Lines.LoadFromFile(GameB + '/bgmod');
    AssertEquals('GameB bgmod must be updated', 'MASTER_BGMOD', Trim(Lines.Text));
    Lines.LoadFromFile(GameB + '/bgmod.conf');
    AssertEquals('GameB config must be preserved', 'GAME_B_CONFIG=2', Trim(Lines.Text));
  finally
    Lines.Free;
  end;
end;

procedure TBgmodSelfUpdateTests.TestFindMasterBGModDir;
var
  BaseDir, BgmodTemplateDir, GameDir, FoundMaster: string;
  F: TextFile;
begin
  BaseDir := IsolatedHome + '/.local/share/goverlay';
  BgmodTemplateDir := BaseDir + '/bgmod';
  GameDir := BaseDir + '/gameconfig/GameTest';
  ForceDirectories(BgmodTemplateDir);
  ForceDirectories(GameDir);

  AssignFile(F, BgmodTemplateDir + '/bgmod'); Rewrite(F); WriteLn(F, 'MASTER_BIN'); CloseFile(F);

  FoundMaster := FindMasterBGModDir(GameDir);
  AssertTrue('Master directory should be found', FoundMaster <> '');
  AssertEquals('Master directory should match template dir',
    IncludeTrailingPathDelimiter(ExpandFileName(BgmodTemplateDir)),
    IncludeTrailingPathDelimiter(ExpandFileName(FoundMaster)));

  // If running dir IS the master dir, it should not pick itself
  FoundMaster := FindMasterBGModDir(BgmodTemplateDir);
  AssertFalse('Master resolution should not pick running dir itself',
    IncludeTrailingPathDelimiter(ExpandFileName(FoundMaster)) =
    IncludeTrailingPathDelimiter(ExpandFileName(BgmodTemplateDir)));
end;

procedure TBgmodSelfUpdateTests.TestCheckBGModNeedsUpdate;
var
  FileA, FileB: string;
  F: TextFile;
begin
  FileA := IsolatedHome + '/test_bgmod_running';
  FileB := IsolatedHome + '/test_bgmod_master';

  // 1. Different sizes
  AssignFile(F, FileA); Rewrite(F); WriteLn(F, 'SHORT'); CloseFile(F);
  AssignFile(F, FileB); Rewrite(F); WriteLn(F, 'MUCH_LONGER_CONTENT_IN_MASTER'); CloseFile(F);
  AssertTrue('Different file sizes must require update', CheckBGModNeedsUpdate(FileA, FileB));

  // 2. Same content and size
  AssignFile(F, FileA); Rewrite(F); WriteLn(F, 'IDENTICAL_CONTENT'); CloseFile(F);
  AssignFile(F, FileB); Rewrite(F); WriteLn(F, 'IDENTICAL_CONTENT'); CloseFile(F);
  AssertFalse('Identical content and stat should not require update', CheckBGModNeedsUpdate(FileA, FileB));

  // 3. Same path
  AssertFalse('Same file path should not require update', CheckBGModNeedsUpdate(FileA, FileA));
end;

procedure TBgmodSelfUpdateTests.TestPerformAtomicBinaryUpdate;
var
  SrcFile, DstFile: string;
  F: TextFile;
  Lines: TStringList;
begin
  SrcFile := IsolatedHome + '/test_src_binary';
  DstFile := IsolatedHome + '/test_dst_binary';

  AssignFile(F, SrcFile); Rewrite(F); WriteLn(F, 'NEW_BINARY_CONTENT'); CloseFile(F);
  AssignFile(F, DstFile); Rewrite(F); WriteLn(F, 'OLD_BINARY_CONTENT'); CloseFile(F);

  AssertTrue('PerformAtomicBinaryUpdate should succeed', PerformAtomicBinaryUpdate(SrcFile, DstFile));

  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(DstFile);
    AssertEquals('Destination binary must have updated content', 'NEW_BINARY_CONTENT', Trim(Lines.Text));
  finally
    Lines.Free;
  end;
end;

procedure TBgmodSelfUpdateTests.TestPerformWrapperSelfUpdate;
var
  BaseDir, MasterDir, GameDir: string;
  F: TextFile;
  Lines: TStringList;
begin
  BaseDir := IsolatedHome + '/.local/share/goverlay';
  MasterDir := BaseDir + '/bgmod';
  GameDir := BaseDir + '/gameconfig/SelfUpdateGame';

  ForceDirectories(MasterDir);
  ForceDirectories(GameDir);

  // 1. Create master binaries
  AssignFile(F, MasterDir + '/bgmod'); Rewrite(F); WriteLn(F, 'MASTER_BGMOD_BIN'); CloseFile(F);
  AssignFile(F, MasterDir + '/bgmod-uninstaller'); Rewrite(F); WriteLn(F, 'MASTER_UNINSTALLER_BIN'); CloseFile(F);
  AssignFile(F, MasterDir + '/bgmod-splash'); Rewrite(F); WriteLn(F, 'MASTER_SPLASH_BIN'); CloseFile(F);

  // 2. Create old game binaries and user config
  AssignFile(F, GameDir + '/bgmod'); Rewrite(F); WriteLn(F, 'OLD_BGMOD'); CloseFile(F);
  AssignFile(F, GameDir + '/bgmod-uninstaller'); Rewrite(F); WriteLn(F, 'OLD_UNINSTALLER'); CloseFile(F);
  AssignFile(F, GameDir + '/bgmod-splash'); Rewrite(F); WriteLn(F, 'OLD_SPLASH'); CloseFile(F);
  AssignFile(F, GameDir + '/bgmod.conf'); Rewrite(F); WriteLn(F, 'KEEP_MY_CONFIG=1'); CloseFile(F);

  AssertTrue('PerformWrapperSelfUpdate should succeed', PerformWrapperSelfUpdate(GameDir, MasterDir));

  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(GameDir + '/bgmod');
    AssertEquals('Game bgmod must be updated', 'MASTER_BGMOD_BIN', Trim(Lines.Text));

    Lines.LoadFromFile(GameDir + '/bgmod-uninstaller');
    AssertEquals('Game bgmod-uninstaller must be updated', 'MASTER_UNINSTALLER_BIN', Trim(Lines.Text));

    Lines.LoadFromFile(GameDir + '/bgmod-splash');
    AssertEquals('Game bgmod-splash must be updated', 'MASTER_SPLASH_BIN', Trim(Lines.Text));

    Lines.LoadFromFile(GameDir + '/bgmod.conf');
    AssertEquals('Game bgmod.conf must be preserved', 'KEEP_MY_CONFIG=1', Trim(Lines.Text));

    AssertTrue('fgmod symlink must exist and point to bgmod', FileExists(GameDir + '/fgmod'));
  finally
    Lines.Free;
  end;
end;

procedure TBgmodSelfUpdateTests.TestBgmodExecutableSelfUpdate;
var
  BaseDir, MasterDir, GameDir, RepoBgmod, LogFile: string;
  Proc: TProcess;
  Lines: TStringList;
begin
  RepoBgmod := ExpandFileName('bgmod');
  if not FileExists(RepoBgmod) then Exit;

  BaseDir := IsolatedHome + '/.local/share/goverlay';
  MasterDir := BaseDir + '/bgmod';
  GameDir := BaseDir + '/gameconfig/SelfUpdateExecGame';

  ForceDirectories(MasterDir);
  ForceDirectories(GameDir);

  // 1. Copy repo bgmod to master directory
  PerformAtomicBinaryUpdate(RepoBgmod, MasterDir + '/bgmod');

  // 2. Copy to game directory, but modify size/stat
  PerformAtomicBinaryUpdate(RepoBgmod, GameDir + '/bgmod');
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := 'sh';
    Proc.Parameters.Add('-c');
    Proc.Parameters.Add('echo "X" >> ' + QuotedStr(GameDir + '/bgmod'));
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
  finally
    Proc.Free;
  end;

  // 3. Execute the game wrapper with true
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := GameDir + '/bgmod';
    Proc.Parameters.Add(FindTestHelperExecutable('true'));
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    AssertEquals('Self-updating bgmod process should exit with code 0', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;

  // 4. Verify the log recorded self-update
  LogFile := BaseDir + '/logs/SelfUpdateExecGame/bgmod.log';
  AssertTrue('Central bgmod log should exist', FileExists(LogFile));

  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(LogFile);
    AssertTrue('Log must record self-update trigger', Pos('Performing atomic self-update', Lines.Text) > 0);
    AssertTrue('Log must record successful re-exec', Pos('BGMod active after wrapper self-update', Lines.Text) > 0);
  finally
    Lines.Free;
  end;
end;

procedure TBgmodSelfUpdateTests.TestBgmodExecutableSelfUpdatePreservesMultiArgs;
var
  BaseDir, MasterDir, GameDir, RepoBgmod, LogFile, OutStr: string;
  Proc: TProcess;
  Lines, OutLines: TStringList;
begin
  RepoBgmod := ExpandFileName('bgmod');
  if not FileExists(RepoBgmod) then Exit;

  BaseDir := IsolatedHome + '/.local/share/goverlay';
  MasterDir := BaseDir + '/bgmod';
  GameDir := BaseDir + '/gameconfig/SelfUpdateMultiArgGame';

  ForceDirectories(MasterDir);
  ForceDirectories(GameDir);

  PerformAtomicBinaryUpdate(RepoBgmod, MasterDir + '/bgmod');
  PerformAtomicBinaryUpdate(RepoBgmod, GameDir + '/bgmod');

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := 'sh';
    Proc.Parameters.Add('-c');
    Proc.Parameters.Add('echo "X" >> ' + QuotedStr(GameDir + '/bgmod'));
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
  finally
    Proc.Free;
  end;

  Proc := TProcess.Create(nil);
  OutLines := TStringList.Create;
  try
    Proc.Executable := GameDir + '/bgmod';
    Proc.Parameters.Add('echo');
    Proc.Parameters.Add('first_arg');
    Proc.Parameters.Add('second_arg');
    Proc.Parameters.Add('Game.exe');
    Proc.Options := [poWaitOnExit, poUsePipes];
    Proc.Execute;
    OutLines.LoadFromStream(Proc.Output);
    OutStr := Trim(OutLines.Text);
    AssertEquals('Self-updating bgmod with echo should exit 0', 0, Proc.ExitStatus);
    AssertTrue('echo subprocess should receive all arguments intact', Pos('first_arg second_arg Game.exe', OutStr) > 0);
  finally
    OutLines.Free;
    Proc.Free;
  end;

  LogFile := BaseDir + '/logs/SelfUpdateMultiArgGame/bgmod.log';
  AssertTrue('Central bgmod log should exist', FileExists(LogFile));

  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(LogFile);
    AssertTrue('Log must record BGMod active after self-update', Pos('BGMod active after wrapper self-update', Lines.Text) > 0);
    AssertTrue('Log must preserve Arg 0: echo', Pos('Arg 0: echo', Lines.Text) > 0);
    AssertTrue('Log must preserve Arg 1: first_arg', Pos('Arg 1: first_arg', Lines.Text) > 0);
    AssertTrue('Log must preserve Arg 2: second_arg', Pos('Arg 2: second_arg', Lines.Text) > 0);
    AssertTrue('Log must preserve Arg 3: Game.exe', Pos('Arg 3: Game.exe', Lines.Text) > 0);
    AssertTrue('Log must launch echo, not Game.exe', Pos('Launching subprocess: echo', Lines.Text) > 0);
  finally
    Lines.Free;
  end;
end;

procedure TRuntimeUpdateDowngradeTests.TestExtractReleaseTagFromAtomXmlLinkHref;
var
  Xml: string;
begin
  Xml := '<entry><link rel="alternate" type="text/html" href="https://github.com/eugeniosegala/MAKO/releases/tag/render-v4.5.0"/><title>MAKO v4.5.0</title></entry>';
  AssertEquals('Extract release tag from link href', 'render-v4.5.0', ExtractReleaseTagFromAtomXml(Xml));
end;

procedure TRuntimeUpdateDowngradeTests.TestExtractReleaseTagFromAtomXmlIdTag;
var
  Xml: string;
begin
  Xml := '<entry><id>tag:github.com,2008:Repository/1405556861/v1.9.0</id><title>v1.9.0</title></entry>';
  AssertEquals('Extract release tag from id tag fallback', 'v1.9.0', ExtractReleaseTagFromAtomXml(Xml));
end;

procedure TRuntimeUpdateDowngradeTests.TestExtractReleaseTagFromAtomXmlEmpty;
begin
  AssertEquals('Empty Atom XML yields empty tag', '', ExtractReleaseTagFromAtomXml(''));
  AssertEquals('Feed without entries yields empty tag', '',
    ExtractReleaseTagFromAtomXml('<feed><title>No entries</title></feed>'));
end;

procedure TRuntimeUpdateDowngradeTests.TestSemverComparisonSemantics;
begin
  AssertTrue('4.5.0 > 4.0.0', CompareVersions('4.5.0', '4.0.0') > 0);
  AssertTrue('4.0.0 = 4.0.0', CompareVersions('4.0.0', '4.0.0') = 0);
  AssertTrue('3.0.0 < 4.0.0', CompareVersions('3.0.0', '4.0.0') < 0);
  AssertTrue('1.9.0 > 1.8.1', CompareVersions('1.9.0', '1.8.1') > 0);
  AssertTrue('1.3.1 = 1.3.1', CompareVersions('1.3.1', '1.3.1') = 0);
end;

procedure TRuntimeUpdateDowngradeTests.TestDowngradeSuppressionLogic;
begin
  AssertFalse('Downgrade 3.0.0 over 4.0.0 must not trigger update condition',
    CompareVersions('3.0.0', '4.0.0') > 0);
  AssertTrue('Upgrade 4.5.0 over 4.0.0 triggers update condition',
    CompareVersions('4.5.0', '4.0.0') > 0);
end;

procedure TShellQuoteTests.TestEmptyString;
begin
  AssertEquals('Empty string quoted', '''''', ShellQuote(''));
end;

procedure TShellQuoteTests.TestPlainPath;
begin
  AssertEquals('Plain path wrapped', '''/usr/bin/game''', ShellQuote('/usr/bin/game'));
end;

procedure TShellQuoteTests.TestPathWithSpaces;
begin
  AssertEquals('Path with spaces', '''/home/user/My Games/Foo''', ShellQuote('/home/user/My Games/Foo'));
end;

procedure TShellQuoteTests.TestPathWithApostrophe;
begin
  AssertEquals('Path with single apostrophe escaped', '''/home/user/No Man''\''''s Sky''', ShellQuote('/home/user/No Man''s Sky'));
end;

procedure TShellQuoteTests.TestPathWithMultipleApostrophes;
begin
  AssertEquals('Path with multiple apostrophes', '''''\''''''\''''''\''''''', ShellQuote(''''''''));
end;

procedure TShellQuoteTests.TestSpecialShellCharacters;
begin
  AssertEquals('Special characters preserved', '''$HOME/`evil`/foo*bar"baz''', ShellQuote('$HOME/`evil`/foo*bar"baz'));
end;

procedure TRDNAArchitectureTests.TestDetectRDNAArchitectureActiveGpu;
var
  Arch: TRDNAArchitecture;
begin
  Arch := DetectRDNAArchitecture;
  // If run on an AMD RDNA3 host (like RX 7900 XTX)
  if DetectGPUVendor = gpuAMD then
  begin
    // Check that it detects RDNA3 or RDNA4, or unsupported
    AssertTrue('DetectRDNAArchitecture returns a valid enum', Arch in [rdnaUnsupported, rdna3, rdna4]);
    if Pos('7900', GetSysGPUModel) > 0 then
      AssertEquals('RX 7900 detected as RDNA3', Ord(rdna3), Ord(Arch));
  end
  else
    AssertEquals('Non-AMD GPU returns rdnaUnsupported', Ord(rdnaUnsupported), Ord(Arch));
end;

procedure TRDNAArchitectureTests.TestDetectRDNAArchitectureFromTextRDNA4;
begin
  AssertEquals('Navi 44 PCI id', Ord(rdna4), Ord(DetectRDNAArchitectureFromText('1002:7590')));
  AssertEquals('Navi 44 sysfs id', Ord(rdna4), Ord(DetectRDNAArchitectureFromText('0x7590')));
  AssertEquals('RX 9060 XT', Ord(rdna4), Ord(DetectRDNAArchitectureFromText('AMD Radeon RX 9060 XT')));
  AssertEquals('Navi 48 PCI id', Ord(rdna4), Ord(DetectRDNAArchitectureFromText('1002:7500')));
  AssertEquals('Navi 48 name', Ord(rdna4), Ord(DetectRDNAArchitectureFromText('Navi 48')));
  AssertEquals('gfx1200', Ord(rdna4), Ord(DetectRDNAArchitectureFromText('gfx1200')));
  AssertEquals('RX 9070', Ord(rdna4), Ord(DetectRDNAArchitectureFromText('rx 9070')));
end;

procedure TRDNAArchitectureTests.TestDetectRDNAArchitectureFromTextRDNA3;
begin
  AssertEquals('RX 7900', Ord(rdna3), Ord(DetectRDNAArchitectureFromText('AMD Radeon RX 7900 XTX')));
  AssertEquals('gfx1100', Ord(rdna3), Ord(DetectRDNAArchitectureFromText('gfx1100')));
  AssertEquals('RX 7800', Ord(rdna3), Ord(DetectRDNAArchitectureFromText('RX 7800 XT')));
  AssertEquals('Radeon 780M', Ord(rdna3), Ord(DetectRDNAArchitectureFromText('Radeon 780M')));
  AssertEquals('Phoenix', Ord(rdna3), Ord(DetectRDNAArchitectureFromText('Phoenix APU')));
  AssertEquals('Strix', Ord(rdna3), Ord(DetectRDNAArchitectureFromText('Strix Point')));
end;

procedure TRDNAArchitectureTests.TestDetectRDNAArchitectureFromTextUnsupported;
begin
  AssertEquals('RX 6800', Ord(rdnaUnsupported), Ord(DetectRDNAArchitectureFromText('AMD Radeon RX 6800 XT')));
  AssertEquals('gfx1030', Ord(rdnaUnsupported), Ord(DetectRDNAArchitectureFromText('gfx1030')));
  AssertEquals('Navi 21 PCI id', Ord(rdnaUnsupported), Ord(DetectRDNAArchitectureFromText('1002:73bf')));
  AssertEquals('Empty string', Ord(rdnaUnsupported), Ord(DetectRDNAArchitectureFromText('')));
end;

procedure TRDNAArchitectureTests.TestRDNAArchitectureToString;
begin
  AssertEquals('RDNA4 string', 'RDNA4', RDNAArchitectureToString(rdna4));
  AssertEquals('RDNA3 string', 'RDNA3', RDNAArchitectureToString(rdna3));
  AssertEquals('Unsupported string', 'Unsupported', RDNAArchitectureToString(rdnaUnsupported));
end;

procedure TRDNAArchitectureTests.TestGetBGModDlssNrPathArch;
begin
  AssertTrue('RDNA4 path ends with dlss-nr-rdna4', Pos('dlss-nr-rdna4', GetBGModDlssNrPath('rdna4')) > 0);
  AssertTrue('RDNA3 path ends with dlss-nr-rdna3', Pos('dlss-nr-rdna3', GetBGModDlssNrPath('rdna3')) > 0);
  AssertTrue('Default path ends with dlss-nr', Pos('dlss-nr', GetBGModDlssNrPath('')) > 0);
  AssertEquals('RDNA3 32-bit runtime sits next to the 64-bit one',
    GetBGModDlssNrPath('rdna3') + '-i686', GetBGModDlssNr32Path('rdna3'));
  AssertEquals('RDNA4 32-bit runtime sits next to the 64-bit one',
    GetBGModDlssNrPath('rdna4') + '-i686', GetBGModDlssNr32Path('rdna4'));
end;

procedure TRDNAArchitectureTests.TestIsHandheldOrAPUFromSignals;
begin
  AssertTrue('Steam Deck VANGOGH/0405 detected as handheld/APU',
    IsHandheldOrAPUFromSignals('AMD Custom GPU 0405 (RADV VANGOGH)', 'AMD Custom APU 0405', 'SteamOS', '', '', '', ''));
  AssertTrue('ROG Ally 780M/Z1 detected as handheld/APU',
    IsHandheldOrAPUFromSignals('AMD Radeon 780M', 'AMD Ryzen Z1 Extreme', 'Bazzite', '', '', '', ''));
  AssertTrue('Gamescope session detected as handheld/APU',
    IsHandheldOrAPUFromSignals('AMD Radeon Graphics', 'AMD Ryzen 7 7840U', 'Fedora', '', '', 'gamescope-0', ''));
  AssertTrue('SteamDeck=1 env detected as handheld/APU',
    IsHandheldOrAPUFromSignals('Unknown GPU', 'Unknown CPU', 'Linux', '1', '', '', ''));
  AssertFalse('Desktop RX 7900 XTX + Ryzen 7 7800X3D not misclassified as APU',
    IsHandheldOrAPUFromSignals('AMD Radeon RX 7900 XTX', 'AMD Ryzen 7 7800X3D', 'Ubuntu 24.04', '', '', '', 'KDE'));
  AssertFalse('Desktop RTX 4090 + Ryzen 9 7950X not misclassified as APU',
    IsHandheldOrAPUFromSignals('NVIDIA GeForce RTX 4090', 'AMD Ryzen 9 7950X', 'Arch Linux', '', '', '', 'GNOME'));
end;

procedure TMangoHudBlacklistSyncTests.TestBlacklistSyncCreatesDefaultAndSyncs;
var
  BlacklistFile, MangoHudFile, GlobalProfileFile: string;
  Lines: TStringList;
begin
  BlacklistFile := TConfigManager.GetBlacklistFile;
  if FileExists(BlacklistFile) then
    DeleteFile(BlacklistFile);

  MangoHudFile := IncludeTrailingPathDelimiter(GetMangoHudConfigDir()) + 'MangoHud.conf';
  if FileExists(MangoHudFile) then
    DeleteFile(MangoHudFile);

  GlobalProfileFile := GetGameConfigDir('') + 'MangoHud.conf';
  ForceDirectories(ExtractFilePath(GlobalProfileFile));
  if FileExists(GlobalProfileFile) then
    DeleteFile(GlobalProfileFile);

  AssertTrue('SyncBlacklistToMangoHud succeeds', SyncBlacklistToMangoHud);
  AssertTrue('BlacklistFile created', FileExists(BlacklistFile));
  AssertTrue('MangoHudFile created', FileExists(MangoHudFile));
  AssertTrue('Global profile MangoHudFile created', FileExists(GlobalProfileFile));

  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(MangoHudFile);
    AssertTrue('blacklist line present in MangoHud.conf', Pos('blacklist=', Lines.Text) > 0);
    AssertTrue('zenity present in blacklist', Pos('zenity', Lines.Text) > 0);
    AssertTrue('lsfg-vk-ui present in blacklist', Pos('lsfg-vk-ui', Lines.Text) > 0);
    AssertTrue('sunshine present in blacklist', Pos('sunshine', Lines.Text) > 0);

    Lines.LoadFromFile(GlobalProfileFile);
    AssertTrue('blacklist line present in global profile MangoHud.conf', Pos('blacklist=', Lines.Text) > 0);
  finally
    Lines.Free;
  end;
end;

procedure TMangoHudBlacklistSyncTests.TestBlacklistSyncExplicitList;
var
  CustomList, Lines: TStringList;
  MangoHudFile: string;
begin
  MangoHudFile := IncludeTrailingPathDelimiter(GetMangoHudConfigDir()) + 'MangoHud.conf';
  CustomList := TStringList.Create;
  Lines := TStringList.Create;
  try
    CustomList.Add('custom-game-bin');
    CustomList.Add('discord');
    AssertTrue('Sync succeeds with custom list', SyncBlacklistToMangoHud(CustomList));

    Lines.LoadFromFile(MangoHudFile);
    AssertTrue('Custom blacklist line present', Pos('blacklist=custom-game-bin,discord', Lines.Text) > 0);
  finally
    CustomList.Free;
    Lines.Free;
  end;
end;

procedure TMangoHudBlacklistSyncTests.TestBlacklistSyncEmptyList;
var
  EmptyList, Lines: TStringList;
  MangoHudFile: string;
begin
  MangoHudFile := IncludeTrailingPathDelimiter(GetMangoHudConfigDir()) + 'MangoHud.conf';
  EmptyList := TStringList.Create;
  Lines := TStringList.Create;
  try
    AssertTrue('Sync succeeds with empty list', SyncBlacklistToMangoHud(EmptyList));

    if FileExists(MangoHudFile) then
    begin
      Lines.LoadFromFile(MangoHudFile);
      AssertFalse('blacklist= should be deleted when list is empty', Pos('blacklist=', Lines.Text) > 0);
    end;
  finally
    EmptyList.Free;
    Lines.Free;
  end;
end;

procedure TMangoHudColorParsingTests.TestHexToColorParsing;
begin
  AssertEquals('Red with hash', clRed, HexToColor('#FF0000'));
  AssertEquals('Lime with hash', clLime, HexToColor('#00FF00'));
  AssertEquals('Blue with hash', clBlue, HexToColor('#0000FF'));
  AssertEquals('Hex without hash', clLime, HexToColor('00FF00'));
  AssertEquals('Short 3-character hex', clLime, HexToColor('#0F0'));
  AssertEquals('Hex with spaces', clLime, HexToColor('  #00FF00  '));
  AssertEquals('Empty hex fallback', clWhite, HexToColor(''));
  AssertEquals('Invalid string fallback', clWhite, HexToColor('not_a_color'));
end;

procedure TMangoHudColorParsingTests.TestOptiForceReflexLoadingLogic;
var
  GameName, IniPath: string;
  Settings: TOptiScalerSettings;

  procedure WriteFakeIni(const AContent: string);
  var
    F: TextFile;
  begin
    AssignFile(F, IniPath);
    Rewrite(F);
    if AContent <> '' then
      WriteLn(F, AContent);
    CloseFile(F);
  end;

begin
  GameName := 'TestForceReflexLoadingLogic';
  IniPath := GetGameConfigDir(GameName) + 'fakenvapi.ini';
  ForceDirectories(ExtractFilePath(IniPath));
  try
    WriteFakeIni('force_reflex=0');
    AssertTrue('LoadOptiScalerConfig succeeds with force_reflex=0',
      LoadOptiScalerConfig(GameName, Settings));
    AssertFalse('force_reflex=0 is unchecked', Settings.ForceReflexChecked);
    AssertEquals('force_reflex=0 sets item index 0', 0, Settings.ReflexItemIndex);

    WriteFakeIni('force_reflex=1');
    AssertTrue('LoadOptiScalerConfig succeeds with force_reflex=1',
      LoadOptiScalerConfig(GameName, Settings));
    AssertTrue('force_reflex=1 is checked', Settings.ForceReflexChecked);
    AssertEquals('force_reflex=1 sets item index 1', 1, Settings.ReflexItemIndex);

    WriteFakeIni('force_reflex=2');
    AssertTrue('LoadOptiScalerConfig succeeds with force_reflex=2',
      LoadOptiScalerConfig(GameName, Settings));
    AssertTrue('force_reflex=2 is checked', Settings.ForceReflexChecked);
    AssertEquals('force_reflex=2 sets item index 2', 2, Settings.ReflexItemIndex);

    WriteFakeIni('force_latencyflex=0');
    AssertTrue('LoadOptiScalerConfig succeeds without force_reflex',
      LoadOptiScalerConfig(GameName, Settings));
    AssertFalse('Missing force_reflex is unchecked', Settings.ForceReflexChecked);
    AssertEquals('Missing force_reflex sets item index 0', 0, Settings.ReflexItemIndex);
  finally
    DeleteFile(IniPath);
  end;
end;

procedure TGoverlayLogicTests.TestModuleConfigReadWrite;
var
  ConfigPath: string;
  Ini: TIniFile;
begin
  ConfigPath := TConfigManager.GetConfigFilePath;
  AssertTrue('config path is inside isolated HOME',
    Pos(IncludeTrailingPathDelimiter(IsolatedHome), ConfigPath) = 1);

  if FileExists(ConfigPath) then
    AssertTrue('old goverlay.conf removed', DeleteFile(ConfigPath));
  ForceDirectories(ExtractFileDir(ConfigPath));
  AssertFalse('goverlay.conf starts absent', FileExists(ConfigPath));

  TConfigManager.SetFirstRunWizardCompleted(False);
  AssertFalse('FirstRunWizardCompleted false round-trip',
    TConfigManager.IsFirstRunWizardCompleted);

  TConfigManager.SetModuleEnabled(MODULE_POSTPROCESSING, False);
  TConfigManager.SetModuleEnabled(MODULE_UPSCALERS, False);
  TConfigManager.SetModuleEnabled(MODULE_FRAMEGENERATION, False);
  AssertFalse('PostProcessing false round-trip',
    TConfigManager.IsModuleEnabled(MODULE_POSTPROCESSING));
  AssertFalse('Upscalers false round-trip',
    TConfigManager.IsModuleEnabled(MODULE_UPSCALERS));
  AssertFalse('FrameGeneration false round-trip',
    TConfigManager.IsModuleEnabled(MODULE_FRAMEGENERATION));

  AssertTrue('goverlay.conf created', FileExists(ConfigPath));
  Ini := TIniFile.Create(ConfigPath);
  try
    AssertTrue('General section has FirstRunWizardCompleted',
      Ini.ValueExists('General', KEY_FIRST_RUN_WIZARD));
    AssertEquals('FirstRunWizardCompleted persisted false', '0',
      Ini.ReadString('General', KEY_FIRST_RUN_WIZARD, ''));
    AssertEquals('PostProcessing persisted false', '0',
      Ini.ReadString(SECTION_MODULES, MODULE_POSTPROCESSING, ''));
    AssertEquals('Upscalers persisted false', '0',
      Ini.ReadString(SECTION_MODULES, MODULE_UPSCALERS, ''));
    AssertEquals('FrameGeneration persisted false', '0',
      Ini.ReadString(SECTION_MODULES, MODULE_FRAMEGENERATION, ''));
  finally
    Ini.Free;
  end;

  TConfigManager.SetFirstRunWizardCompleted(True);
  AssertTrue('FirstRunWizardCompleted true round-trip',
    TConfigManager.IsFirstRunWizardCompleted);

  TConfigManager.SetModuleEnabled(MODULE_POSTPROCESSING, True);
  TConfigManager.SetModuleEnabled(MODULE_UPSCALERS, True);
  TConfigManager.SetModuleEnabled(MODULE_FRAMEGENERATION, True);
  AssertTrue('PostProcessing true round-trip',
    TConfigManager.IsModuleEnabled(MODULE_POSTPROCESSING));
  AssertTrue('Upscalers true round-trip',
    TConfigManager.IsModuleEnabled(MODULE_UPSCALERS));
  AssertTrue('FrameGeneration true round-trip',
    TConfigManager.IsModuleEnabled(MODULE_FRAMEGENERATION));

  Ini := TIniFile.Create(ConfigPath);
  try
    AssertEquals('FirstRunWizardCompleted persisted true', '1',
      Ini.ReadString('General', KEY_FIRST_RUN_WIZARD, ''));
    AssertEquals('PostProcessing persisted true', '1',
      Ini.ReadString(SECTION_MODULES, MODULE_POSTPROCESSING, ''));
    AssertEquals('Upscalers persisted true', '1',
      Ini.ReadString(SECTION_MODULES, MODULE_UPSCALERS, ''));
    AssertEquals('FrameGeneration persisted true', '1',
      Ini.ReadString(SECTION_MODULES, MODULE_FRAMEGENERATION, ''));
  finally
    Ini.Free;
  end;
end;

procedure TGoverlayLogicTests.TestModuleMigrationExistingAndFresh;
var
  ConfigPath, DataDir, TempIniPath: string;
  Ini: TIniFile;

  procedure RemoveSandboxDir(const APath: string);
  begin
    if APath = '' then Exit;
    if Pos(IncludeTrailingPathDelimiter(IsolatedHome),
      IncludeTrailingPathDelimiter(ExpandFileName(APath))) <> 1 then Exit;
    if DirectoryExists(APath) then
      DeleteDirectory(APath, False);
  end;

begin
  ConfigPath := TConfigManager.GetConfigFilePath;
  AssertTrue('config path is inside isolated HOME',
    Pos(IncludeTrailingPathDelimiter(IsolatedHome), ConfigPath) = 1);

  DataDir := IncludeTrailingPathDelimiter(TConfigManager.GetHostDataDir) +
    GOVERLAY_FOLDER_NAME + PathDelim;

  // Fresh install: no config file and no leftover module artifacts.
  if FileExists(ConfigPath) then
    AssertTrue('old goverlay.conf removed', DeleteFile(ConfigPath));
  if FileExists(TConfigManager.GetOptiScalerIniFile) then
    AssertTrue('old OptiScaler.ini removed',
      DeleteFile(TConfigManager.GetOptiScalerIniFile));
  RemoveSandboxDir(TConfigManager.GetFgmodFolder);
  RemoveSandboxDir(TConfigManager.GetReshadeFolder);
  RemoveSandboxDir(IncludeTrailingPathDelimiter(
    TConfigManager.GetGoverlayFolder) + FGMOD_FOLDER_NAME);
  RemoveSandboxDir(DataDir + FGMOD_FOLDER_NAME);
  RemoveSandboxDir(DataDir + 'optiscaler');
  RemoveSandboxDir(DataDir + 'optiscaler-stable');
  RemoveSandboxDir(DataDir + 'optiscaler-edge');
  RemoveSandboxDir(DataDir + 'optiscaler-helixsr');
  RemoveSandboxDir(DataDir + 'reshade');
  RemoveSandboxDir(DataDir + 'lsfg-vk');
  RemoveSandboxDir(DataDir + 'mako');
  RemoveSandboxDir(DataDir + 'afmf');
  AssertFalse('fresh scenario has no goverlay.conf', FileExists(ConfigPath));

  Ini := TIniFile.Create(ConfigPath);
  try
    TConfigManager.MigrateExistingInstallation(Ini);
    AssertFalse('fresh migration leaves wizard incomplete',
      Ini.ReadBool('General', KEY_FIRST_RUN_WIZARD, True));
    AssertFalse('fresh migration disables vkNemu',
      Ini.ReadBool(SECTION_MODULES, MODULE_VKNEMU, True));
    AssertFalse('fresh migration disables PostProcessing',
      Ini.ReadBool(SECTION_MODULES, MODULE_POSTPROCESSING, True));
    AssertFalse('fresh migration disables Upscalers',
      Ini.ReadBool(SECTION_MODULES, MODULE_UPSCALERS, True));
    AssertFalse('fresh migration disables FrameGeneration',
      Ini.ReadBool(SECTION_MODULES, MODULE_FRAMEGENERATION, True));
  finally
    Ini.Free;
  end;

  // Template bgmod folder alone must not be treated as an existing install.
  TempIniPath := IsolatedHome + PathDelim + 'migration_bgmod_only.conf';
  if FileExists(TempIniPath) then DeleteFile(TempIniPath);
  ForceDirectories(DataDir + FGMOD_FOLDER_NAME);
  Ini := TIniFile.Create(TempIniPath);
  try
    TConfigManager.MigrateExistingInstallation(Ini);
    AssertFalse('bgmod template alone leaves wizard incomplete',
      Ini.ReadBool('General', KEY_FIRST_RUN_WIZARD, True));
    AssertFalse('bgmod template alone disables PostProcessing',
      Ini.ReadBool(SECTION_MODULES, MODULE_POSTPROCESSING, True));
    AssertFalse('bgmod template alone disables Upscalers',
      Ini.ReadBool(SECTION_MODULES, MODULE_UPSCALERS, True));
    AssertFalse('bgmod template alone disables FrameGeneration',
      Ini.ReadBool(SECTION_MODULES, MODULE_FRAMEGENERATION, True));
  finally
    Ini.Free;
    if FileExists(TempIniPath) then DeleteFile(TempIniPath);
    RemoveSandboxDir(DataDir + FGMOD_FOLDER_NAME);
  end;

  // Existing installation: previous Version present, no wizard key yet.
  TempIniPath := IsolatedHome + PathDelim + 'migration_existing.conf';
  if FileExists(TempIniPath) then DeleteFile(TempIniPath);
  Ini := TIniFile.Create(TempIniPath);
  try
    Ini.WriteString('General', 'Version', '1.8.9');
    Ini.UpdateFile;
    TConfigManager.MigrateExistingInstallation(Ini);
    AssertTrue('existing migration marks wizard complete',
      Ini.ReadBool('General', KEY_FIRST_RUN_WIZARD, False));
    AssertTrue('existing migration enables vkNemu',
      Ini.ReadBool(SECTION_MODULES, MODULE_VKNEMU, False));
    AssertTrue('existing migration enables PostProcessing',
      Ini.ReadBool(SECTION_MODULES, MODULE_POSTPROCESSING, False));
    AssertTrue('existing migration enables Upscalers',
      Ini.ReadBool(SECTION_MODULES, MODULE_UPSCALERS, False));
    AssertTrue('existing migration enables FrameGeneration',
      Ini.ReadBool(SECTION_MODULES, MODULE_FRAMEGENERATION, False));
  finally
    Ini.Free;
    if FileExists(TempIniPath) then DeleteFile(TempIniPath);
  end;
end;

procedure TGoverlayLogicTests.TestSidebarCollapsedFirstRunDefaults;
var
  StateFile: string;
  CubeAutoLaunch: Boolean;
begin
  StateFile := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'goverlay_ui_state_missing_' + IntToStr(GetTickCount64) + '.txt';
  if FileExists(StateFile) then DeleteFile(StateFile);

  AssertTrue('Handheld first run starts with sidebar collapsed',
    TConfigManager.LoadSidebarCollapsedState(StateFile, True, CubeAutoLaunch));
  AssertFalse('Cube auto launch defaults off on first run', CubeAutoLaunch);

  AssertFalse('Desktop first run keeps sidebar expanded',
    TConfigManager.LoadSidebarCollapsedState(StateFile, False, CubeAutoLaunch));
  AssertFalse('Cube auto launch stays off on desktop first run', CubeAutoLaunch);
end;

procedure TGoverlayLogicTests.TestSidebarCollapsedPersistedUserChoice;
var
  StateFile: string;
  CubeAutoLaunch: Boolean;
  SL: TStringList;
begin
  StateFile := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'goverlay_ui_state_pref_' + IntToStr(GetTickCount64) + '.txt';
  if FileExists(StateFile) then DeleteFile(StateFile);
  SL := TStringList.Create;
  try
    // A handheld user who expands the sidebar must keep it expanded.
    SL.Clear;
    SL.Add('0');
    SL.Add('0');
    SL.SaveToFile(StateFile);
    AssertFalse('Saved expanded choice overrides handheld collapsed default',
      TConfigManager.LoadSidebarCollapsedState(StateFile, True, CubeAutoLaunch));
    AssertFalse('Saved cube auto launch false is preserved', CubeAutoLaunch);

    // A desktop user who collapses the sidebar must keep it collapsed.
    SL.Clear;
    SL.Add('1');
    SL.Add('1');
    SL.SaveToFile(StateFile);
    AssertTrue('Saved collapsed choice overrides desktop expanded default',
      TConfigManager.LoadSidebarCollapsedState(StateFile, False, CubeAutoLaunch));
    AssertTrue('Saved cube auto launch true is preserved', CubeAutoLaunch);

  finally
    SL.Free;
    if FileExists(StateFile) then DeleteFile(StateFile);
  end;

  // Save helper round-trips an explicit user choice through the real path.
  StateFile := TConfigManager.GetUIStateFilePath;
  if FileExists(StateFile) then DeleteFile(StateFile);
  try
    TConfigManager.SaveSidebarState(False, True);
    AssertFalse('Saved expanded sidebar choice persists',
      TConfigManager.LoadSidebarCollapsedState(StateFile, True, CubeAutoLaunch));
    AssertTrue('Saved cube auto launch preference persists', CubeAutoLaunch);
  finally
    if FileExists(StateFile) then DeleteFile(StateFile);
  end;
end;

procedure TGoverlayLogicTests.TestScopedHasMissingMandatoryLibraries;
var
  Missing: TStringList;
begin
  // 1. When all optional modules/libraries are disabled, HasMissingMandatoryLibraries returns False
  TConfigManager.SetModuleEnabled(MODULE_VKNEMU, False);
  TConfigManager.SetModuleEnabled(MODULE_VKBASALT, False);
  TConfigManager.SetModuleEnabled(MODULE_VKPOST, False);
  TConfigManager.SetModuleEnabled(MODULE_RESHADE, False);
  TConfigManager.SetModuleEnabled(MODULE_VKSUMI, False);
  TConfigManager.SetModuleEnabled(MODULE_OPTISCALER, False);
  TConfigManager.SetModuleEnabled(MODULE_DLSSENABLER, False);
  TConfigManager.SetModuleEnabled(MODULE_HELIXSR, False);
  TConfigManager.SetModuleEnabled(MODULE_LSFGVK, False);
  TConfigManager.SetModuleEnabled(MODULE_MAKO, False);
  TConfigManager.SetModuleEnabled(MODULE_AFMF, False);
  TConfigManager.SetModuleEnabled(MODULE_UPSCALERS, False);
  TConfigManager.SetModuleEnabled(MODULE_POSTPROCESSING, False);
  TConfigManager.SetModuleEnabled(MODULE_FRAMEGENERATION, False);

  Missing := nil;
  try
    AssertFalse('HasMissingMandatoryLibraries returns False when modules disabled',
      HasMissingMandatoryLibraries(Missing));
    AssertEquals('No missing libraries when modules disabled', 0, Missing.Count);
  finally
    Missing.Free;
  end;

  // 2. When only OptiScaler is enabled (files missing), HasMissingMandatoryLibraries returns True and reports OptiScaler
  TConfigManager.SetModuleEnabled(MODULE_OPTISCALER, True);
  Missing := nil;
  try
    AssertTrue('HasMissingMandatoryLibraries returns True when OptiScaler enabled and files missing',
      HasMissingMandatoryLibraries(Missing));
    AssertTrue('OptiScaler missing reported', Missing.IndexOf('OptiScaler.dll') >= 0);
    AssertFalse('ReShade not reported when ReShade disabled', Missing.IndexOf('ReShade64.dll') >= 0);
    AssertFalse('Optional DLSS-NR not reported as mandatory missing library', Missing.IndexOf('DLSS-NR models') >= 0);
  finally
    Missing.Free;
  end;

  // 3. When only vkBasalt is enabled, vkBasalt shaders are reported but OptiScaler is not
  TConfigManager.SetModuleEnabled(MODULE_OPTISCALER, False);
  TConfigManager.SetModuleEnabled(MODULE_VKBASALT, True);
  Missing := nil;
  try
    AssertTrue('HasMissingMandatoryLibraries returns True when vkBasalt enabled',
      HasMissingMandatoryLibraries(Missing));
    AssertTrue('vkBasalt shaders reported', Missing.IndexOf('Shared ReShade Shaders') >= 0);
    AssertFalse('OptiScaler not reported', Missing.IndexOf('OptiScaler.dll') >= 0);
  finally
    Missing.Free;
  end;

  // 3b. When only vkNemu is enabled (layer missing), vkNemu Vulkan layer is reported
  TConfigManager.SetModuleEnabled(MODULE_VKBASALT, False);
  TConfigManager.SetModuleEnabled(MODULE_VKNEMU, True);
  Missing := nil;
  try
    AssertTrue('HasMissingMandatoryLibraries returns True when vkNemu enabled',
      HasMissingMandatoryLibraries(Missing));
    AssertTrue('vkNemu layer reported', Missing.IndexOf('vkNemu Vulkan layer') >= 0);
  finally
    Missing.Free;
  end;

  // 4. Reset module states for test isolation
  TConfigManager.SetModuleEnabled(MODULE_VKNEMU, True);
  TConfigManager.SetModuleEnabled(MODULE_VKBASALT, True);
  TConfigManager.SetModuleEnabled(MODULE_VKPOST, True);
  TConfigManager.SetModuleEnabled(MODULE_RESHADE, True);
  TConfigManager.SetModuleEnabled(MODULE_VKSUMI, True);
  TConfigManager.SetModuleEnabled(MODULE_OPTISCALER, True);
  TConfigManager.SetModuleEnabled(MODULE_DLSSENABLER, True);
  TConfigManager.SetModuleEnabled(MODULE_HELIXSR, True);
  TConfigManager.SetModuleEnabled(MODULE_LSFGVK, True);
  TConfigManager.SetModuleEnabled(MODULE_MAKO, True);
  TConfigManager.SetModuleEnabled(MODULE_AFMF, True);
  TConfigManager.SetModuleEnabled(MODULE_UPSCALERS, True);
  TConfigManager.SetModuleEnabled(MODULE_POSTPROCESSING, True);
  TConfigManager.SetModuleEnabled(MODULE_FRAMEGENERATION, True);
end;

procedure TGoverlayLogicTests.TestUninstallUserModulesAndLayers;
var
  HomeDir, LayerDir, LibDir, ShareDir: string;

  procedure CreateDummyFile(const APath: string);
  var
    F: TextFile;
  begin
    ForceDirectories(ExtractFileDir(APath));
    AssignFile(F, APath);
    Rewrite(F);
    WriteLn(F, '{"dummy": 1}');
    CloseFile(F);
  end;

begin
  HomeDir := IncludeTrailingPathDelimiter(IsolatedHome);
  LayerDir := HomeDir + '.local/share/vulkan/implicit_layer.d/';
  LibDir := HomeDir + '.local/lib/';
  ShareDir := HomeDir + '.local/share/goverlay/';

  // 1. Create mock user layer manifests and binaries
  CreateDummyFile(LayerDir + 'vksumi.json');
  CreateDummyFile(LayerDir + 'afmf-linux.json');
  CreateDummyFile(LayerDir + 'VkLayer_LSFGVK_frame_generation.json');
  CreateDummyFile(LayerDir + 'VkLayer_MAKO_render.json');
  CreateDummyFile(LayerDir + 'vknemu.json');
  CreateDummyFile(LayerDir + 'vkBasalt.json');
  CreateDummyFile(LayerDir + 'vkBasalt.x86.json');
  CreateDummyFile(LibDir + 'liblsfg-vk-layer.so');
  CreateDummyFile(LibDir + 'libmako-render.so');
  CreateDummyFile(LibDir + 'vkbasalt/libvkbasalt.so');
  CreateDummyFile(HomeDir + '.local/lib32/vkbasalt/libvkbasalt.so');
  CreateDummyFile(LibDir + 'afmf-linux/libafmf-linux.so');
  CreateDummyFile(ShareDir + 'optiscaler/version.txt');
  CreateDummyFile(ShareDir + 'reshade/ReShade64.dll');

  AssertTrue('vksumi layer created', FileExists(LayerDir + 'vksumi.json'));
  AssertTrue('afmf layer created', FileExists(LayerDir + 'afmf-linux.json'));
  AssertTrue('optiscaler created', FileExists(ShareDir + 'optiscaler/version.txt'));
  AssertTrue('vkBasalt.x86 created', FileExists(LayerDir + 'vkBasalt.x86.json'));
  AssertTrue('vkbasalt 64-bit lib created', FileExists(LibDir + 'vkbasalt/libvkbasalt.so'));
  AssertTrue('vkbasalt 32-bit lib created', FileExists(HomeDir + '.local/lib32/vkbasalt/libvkbasalt.so'));

  // 2. Test selective module uninstall (vkSumi)
  UninstallUserModule(MODULE_VKSUMI);
  AssertFalse('vksumi.json deleted after UninstallUserModule', FileExists(LayerDir + 'vksumi.json'));
  AssertTrue('afmf-linux.json still intact', FileExists(LayerDir + 'afmf-linux.json'));
  AssertTrue('optiscaler still intact', FileExists(ShareDir + 'optiscaler/version.txt'));

  // 3. Test uninstall all user modules
  UninstallAllUserModules;
  AssertFalse('afmf-linux.json deleted', FileExists(LayerDir + 'afmf-linux.json'));
  AssertFalse('VkLayer_LSFGVK deleted', FileExists(LayerDir + 'VkLayer_LSFGVK_frame_generation.json'));
  AssertFalse('VkLayer_MAKO deleted', FileExists(LayerDir + 'VkLayer_MAKO_render.json'));
  AssertFalse('vknemu.json deleted', FileExists(LayerDir + 'vknemu.json'));
  AssertFalse('vkBasalt.json deleted', FileExists(LayerDir + 'vkBasalt.json'));
  AssertFalse('vkBasalt.x86.json deleted', FileExists(LayerDir + 'vkBasalt.x86.json'));
  AssertFalse('liblsfg-vk-layer.so deleted', FileExists(LibDir + 'liblsfg-vk-layer.so'));
  AssertFalse('libmako-render.so deleted', FileExists(LibDir + 'libmako-render.so'));
  AssertFalse('vkbasalt lib dir deleted', DirectoryExists(LibDir + 'vkbasalt'));
  AssertFalse('vkbasalt lib32 dir deleted', DirectoryExists(HomeDir + '.local/lib32/vkbasalt'));
  AssertFalse('afmf-linux dir deleted', DirectoryExists(LibDir + 'afmf-linux'));
  AssertFalse('optiscaler dir deleted', DirectoryExists(ShareDir + 'optiscaler'));
  AssertFalse('reshade dir deleted', DirectoryExists(ShareDir + 'reshade'));
end;

procedure TGoverlayLogicTests.TestCleanProfileDefaultsUpscalerToNone;
var
  Settings: TOptiScalerSettings;
begin
  AssertTrue('LoadOptiScalerConfig succeeds for nonexistent profile',
    LoadOptiScalerConfig('NonExistentCleanProfile999', Settings));
  AssertEquals('Clean profile defaults to None (UpscalerTypeItemIndex = 2)',
    2, Settings.UpscalerTypeItemIndex);
end;

procedure TGoverlayLogicTests.TestFlatpakLayerAndExtensionDetection;
var
  DataPath, LayerDir, SoFile, JsonFile: string;
  F: TextFile;
begin
  DataPath := IncludeTrailingPathDelimiter(GetGOverlayDataPath);
  LayerDir := GetUserVulkanImplicitDir;

  // 1. Verify sandboxed vkSumi detection
  ForceDirectories(DataPath + 'layers' + PathDelim + 'vksumi');
  ForceDirectories(LayerDir);
  SoFile := DataPath + 'layers' + PathDelim + 'vksumi' + PathDelim + 'libVkLayer_vksumi.so';
  JsonFile := LayerDir + 'vksumi.json';

  AssignFile(F, SoFile);
  Rewrite(F);
  // Write minimal ELF magic and pad past minimum size (65536 bytes) so IsValidSharedLibrary passes
  Write(F, #$7F + 'ELF' + StringOfChar(#0, 65540));
  CloseFile(F);

  AssignFile(F, JsonFile);
  Rewrite(F);
  WriteLn(F, '{"file_format_version": "1.0.0"}');
  CloseFile(F);

  AssertTrue('vkSumi detected via sandboxed data path', IsVkSumiInstalled);

  // 2. Verify sandboxed MAKO detection
  ForceDirectories(DataPath + 'layers' + PathDelim + 'mako');
  SoFile := DataPath + 'layers' + PathDelim + 'mako' + PathDelim + 'libmako-render.so';
  AssignFile(F, SoFile);
  Rewrite(F);
  Write(F, #$7F + 'ELF');
  CloseFile(F);

  AssertTrue('MAKO detected via sandboxed data path', IsMakoInstalled);

  // 3. Verify sandboxed AFMF detection
  ForceDirectories(DataPath + 'layers' + PathDelim + 'afmf');
  SoFile := DataPath + 'layers' + PathDelim + 'afmf' + PathDelim + 'libafmf-linux.so';
  AssignFile(F, SoFile);
  Rewrite(F);
  Write(F, #$7F + 'ELF');
  CloseFile(F);

  AssertTrue('AFMF detected via sandboxed data path', IsAfmfInstalled);

  // Clean up
  DeleteFile(SoFile);
  DeleteFile(JsonFile);
end;

procedure TMangoHudFlatpakIsolationTests.TestPerGameSaveDoesNotOverwriteSteamFlatpak;
var
  Settings: TMangoHudSettings;
  ErrMsg, FlatpakDir, FlatpakFile, GameCfgFile: string;
  Lines: TStringList;
begin
  FlatpakDir := IncludeTrailingPathDelimiter(GetUserDir) + '.var/app/com.valvesoftware.Steam/config/MangoHud';
  ForceDirectories(FlatpakDir);
  FlatpakFile := FlatpakDir + '/MangoHud.conf';

  Lines := TStringList.Create;
  try
    Lines.Add('fps');
    Lines.Add('output_folder=/tmp/global_logs_sentinel');
    Lines.SaveToFile(FlatpakFile);

    FillChar(Settings, SizeOf(Settings), 0);
    Settings.Version := 'TEST';
    Settings.Channel := 'stable';
    Settings.ActiveGameName := 'Fatekeeper';
    Settings.LogFolder := IsolatedHome + '/.local/share/goverlay/logs/Fatekeeper';
    GameCfgFile := GetGameConfigDir('Fatekeeper') + 'MangoHud.conf';
    ForceDirectories(ExtractFilePath(GameCfgFile));
    Settings.MangoHudCfgFile := GameCfgFile;

    AssertTrue('Per-game save succeeds', SaveMangoHudConfigCore(Settings, nil, ErrMsg));

    Lines.LoadFromFile(GameCfgFile);
    AssertTrue('Game config has game output_folder', Pos('/logs/Fatekeeper', Lines.Text) > 0);

    Lines.LoadFromFile(FlatpakFile);
    AssertTrue('Steam Flatpak global config preserved', Pos('output_folder=/tmp/global_logs_sentinel', Lines.Text) > 0);
    AssertFalse('Steam Flatpak global config not polluted by game log path', Pos('Fatekeeper', Lines.Text) > 0);
  finally
    Lines.Free;
  end;
end;

procedure TMangoHudFlatpakIsolationTests.TestPerGameFpsOnlyDoesNotOverwriteSteamFlatpak;
var
  Settings: TMangoHudSettings;
  ErrMsg, FlatpakDir, FlatpakFile, GameCfgFile: string;
  Lines: TStringList;
begin
  FlatpakDir := IncludeTrailingPathDelimiter(GetUserDir) + '.var/app/com.valvesoftware.Steam/config/MangoHud';
  ForceDirectories(FlatpakDir);
  FlatpakFile := FlatpakDir + '/MangoHud.conf';

  Lines := TStringList.Create;
  try
    Lines.Add('fps_limit=144');
    Lines.SaveToFile(FlatpakFile);

    FillChar(Settings, SizeOf(Settings), 0);
    Settings.Version := 'TEST';
    Settings.Channel := 'stable';
    Settings.ActiveGameName := 'Fatekeeper';
    Settings.FpsOnly := True;
    GameCfgFile := GetGameConfigDir('Fatekeeper') + 'MangoHud.conf';
    ForceDirectories(ExtractFilePath(GameCfgFile));
    Settings.MangoHudCfgFile := GameCfgFile;

    AssertTrue('Per-game fps_only save succeeds', SaveMangoHudConfigCore(Settings, nil, ErrMsg));

    Lines.LoadFromFile(GameCfgFile);
    AssertTrue('Game config has fps_only', Lines.IndexOf('fps_only') >= 0);

    Lines.LoadFromFile(FlatpakFile);
    AssertTrue('Steam Flatpak global config preserved', Lines.IndexOf('fps_limit=144') >= 0);
    AssertFalse('Steam Flatpak global config not overwritten with fps_only', Lines.IndexOf('fps_only') >= 0);
  finally
    Lines.Free;
  end;
end;

procedure TMangoHudFlatpakIsolationTests.TestGlobalSaveMirrorsToSteamFlatpak;
var
  Settings: TMangoHudSettings;
  ErrMsg, FlatpakDir, FlatpakFile, GlobalCfgFile: string;
  Lines: TStringList;
begin
  FlatpakDir := IncludeTrailingPathDelimiter(GetUserDir) + '.var/app/com.valvesoftware.Steam/config/MangoHud';
  ForceDirectories(FlatpakDir);
  FlatpakFile := FlatpakDir + '/MangoHud.conf';

  Lines := TStringList.Create;
  try
    FillChar(Settings, SizeOf(Settings), 0);
    Settings.Version := 'TEST';
    Settings.Channel := 'stable';
    Settings.ActiveGameName := '';
    Settings.LogFolder := IsolatedHome + '/.local/share/goverlay/logs/global';
    GlobalCfgFile := GetGameConfigDir('') + 'MangoHud.conf';
    ForceDirectories(ExtractFilePath(GlobalCfgFile));
    Settings.MangoHudCfgFile := GlobalCfgFile;

    AssertTrue('Global save succeeds', SaveMangoHudConfigCore(Settings, nil, ErrMsg));

    Lines.LoadFromFile(FlatpakFile);
    AssertTrue('Steam Flatpak global config updated with global output_folder',
      Pos('output_folder=' + Settings.LogFolder, Lines.Text) > 0);
  finally
    Lines.Free;
  end;
end;

procedure TGoverlayLogicTests.TestVirtualKeyToX11KeySymName;
begin
  // Issue #533 reported keys
  AssertEquals('VK_OEM_3 maps to grave', 'grave', VirtualKeyToX11KeySymName(VK_OEM_3));
  AssertEquals('VK_OEM_2 maps to slash', 'slash', VirtualKeyToX11KeySymName(VK_OEM_2));
  AssertEquals('VK_OEM_5 maps to backslash', 'backslash', VirtualKeyToX11KeySymName(VK_OEM_5));
  AssertEquals('VK_PAUSE maps to Pause', 'Pause', VirtualKeyToX11KeySymName(VK_PAUSE));
  AssertEquals('VK_OEM_MINUS maps to minus', 'minus', VirtualKeyToX11KeySymName(VK_OEM_MINUS));
  AssertEquals('VK_OEM_PLUS maps to equal', 'equal', VirtualKeyToX11KeySymName(VK_OEM_PLUS));
  AssertEquals('VK_OEM_4 maps to bracketleft', 'bracketleft', VirtualKeyToX11KeySymName(VK_OEM_4));
  AssertEquals('VK_OEM_6 maps to bracketright', 'bracketright', VirtualKeyToX11KeySymName(VK_OEM_6));
  AssertEquals('VK_BACK maps to BackSpace', 'BackSpace', VirtualKeyToX11KeySymName(VK_BACK));
  AssertEquals('VK_OEM_7 maps to apostrophe', 'apostrophe', VirtualKeyToX11KeySymName(VK_OEM_7));

  // Numpad operators and special keys
  AssertEquals('VK_ADD maps to KP_Add', 'KP_Add', VirtualKeyToX11KeySymName(VK_ADD));
  AssertEquals('VK_SUBTRACT maps to KP_Subtract', 'KP_Subtract', VirtualKeyToX11KeySymName(VK_SUBTRACT));
  AssertEquals('VK_MULTIPLY maps to KP_Multiply', 'KP_Multiply', VirtualKeyToX11KeySymName(VK_MULTIPLY));
  AssertEquals('VK_DIVIDE maps to KP_Divide', 'KP_Divide', VirtualKeyToX11KeySymName(VK_DIVIDE));
  AssertEquals('VK_DECIMAL maps to KP_Decimal', 'KP_Decimal', VirtualKeyToX11KeySymName(VK_DECIMAL));
  AssertEquals('VK_SNAPSHOT maps to Print', 'Print', VirtualKeyToX11KeySymName(VK_SNAPSHOT));
  AssertEquals('VK_SCROLL maps to Scroll_Lock', 'Scroll_Lock', VirtualKeyToX11KeySymName(VK_SCROLL));

  // Existing core keys
  AssertEquals('VK_A maps to A', 'A', VirtualKeyToX11KeySymName(VK_A));
  AssertEquals('VK_0 maps to 0', '0', VirtualKeyToX11KeySymName(VK_0));
  AssertEquals('VK_F12 maps to F12', 'F12', VirtualKeyToX11KeySymName(VK_F12));
  AssertEquals('VK_NUMPAD5 maps to KP_5', 'KP_5', VirtualKeyToX11KeySymName(VK_NUMPAD5));
  AssertEquals('VK_SPACE maps to space', 'space', VirtualKeyToX11KeySymName(VK_SPACE));
  AssertEquals('VK_OEM_1 maps to semicolon', 'semicolon', VirtualKeyToX11KeySymName(VK_OEM_1));
  AssertEquals('VK_OEM_COMMA maps to comma', 'comma', VirtualKeyToX11KeySymName(VK_OEM_COMMA));
  AssertEquals('VK_OEM_PERIOD maps to period', 'period', VirtualKeyToX11KeySymName(VK_OEM_PERIOD));

  // Modifiers and unknown keys return empty string
  AssertEquals('VK_SHIFT returns empty', '', VirtualKeyToX11KeySymName(VK_SHIFT));
  AssertEquals('Unknown key 0 returns empty', '', VirtualKeyToX11KeySymName(0));

  // Native keysym priority & collision handling (issue #533 follow-up)
  AssertEquals('slash wins over VK_DIVIDE', 'slash', ResolveCapturedKeySym('slash', VK_DIVIDE));
  AssertEquals('KP_Divide remains KP_Divide', 'KP_Divide', ResolveCapturedKeySym('KP_Divide', VK_DIVIDE));
  AssertEquals('bar wins over VK_F13 collision', 'bar', ResolveCapturedKeySym('bar', VK_F13));
  AssertEquals('F13 remains F13', 'F13', ResolveCapturedKeySym('F13', VK_F13));
  AssertEquals('underscore wins over VK_OEM_MINUS', 'underscore', ResolveCapturedKeySym('underscore', VK_OEM_MINUS));
  AssertEquals('Empty native keysym falls back to VK', 'grave', ResolveCapturedKeySym('', VK_OEM_3));
  AssertEquals('NoSymbol falls back to VK', 'grave', ResolveCapturedKeySym('NoSymbol', VK_OEM_3));
  AssertEquals('Escape returns empty', '', ResolveCapturedKeySym('Escape', VK_ESCAPE));

  // Caps Lock normalization for ASCII letters during capture
  AssertEquals('Shift+letter with Caps Lock ON normalizes to uppercase', 'A', ResolveCapturedKeySym('a', VK_A, True));
  AssertEquals('Shift+letter with Caps Lock OFF stays uppercase', 'A', ResolveCapturedKeySym('A', VK_A, True));
  AssertEquals('Bare letter with Caps Lock ON normalizes to lowercase', 'a', ResolveCapturedKeySym('A', VK_A, False));
  AssertEquals('Bare letter with Caps Lock OFF stays lowercase', 'a', ResolveCapturedKeySym('a', VK_A, False));
end;

procedure TOptiScalerNightlyUpdateTests.TestNormalizeOptiScalerTagPrefixes;
begin
  AssertEquals('nightly- prefix stripped', '20261126',
    NormalizeOptiScalerTagForCompare('nightly-20261126'));
  AssertEquals('edge- prefix stripped', '2026.11.24.a1e0e193',
    NormalizeOptiScalerTagForCompare('edge-2026.11.24-a1e0e193'));
  AssertEquals('stable- prefix stripped', '0.9.5',
    NormalizeOptiScalerTagForCompare('stable-0.9.5'));
end;

procedure TOptiScalerNightlyUpdateTests.TestNightlyUpdateComparison;
begin
  // Newer nightly over older nightly on bleeding-edge
  AssertTrue('nightly-20261126 > nightly-20261124',
    IsOptiScalerUpdateAvailable('nightly-20261126', 'nightly-20261124', False));

  // Identical nightly on bleeding-edge -> no update
  AssertFalse('nightly-20261126 = nightly-20261126',
    IsOptiScalerUpdateAvailable('nightly-20261126', 'nightly-20261126', False));

  // Transition from legacy edge-YYYY.MM.DD-* to nightly-YYYYMMDD
  AssertTrue('nightly-20261126 > edge-2026.11.24-a1e0e193',
    IsOptiScalerUpdateAvailable('nightly-20261126', 'edge-2026.11.24-a1e0e193', False));

  // Legacy edge tag must not trigger a false update over newer nightly
  AssertFalse('edge-2026.11.24-a1e0e193 < nightly-20261126',
    IsOptiScalerUpdateAvailable('edge-2026.11.24-a1e0e193', 'nightly-20261126', False));

  // Cross-channel switches always report update available
  AssertTrue('stable over installed nightly on stable channel',
    IsOptiScalerUpdateAvailable('stable-0.9.5', 'nightly-20261126', True));
  AssertTrue('nightly over installed stable on bleeding-edge channel',
    IsOptiScalerUpdateAvailable('nightly-20261126', 'stable-0.9.5', False));
end;

procedure WriteDiscoveryDummyFile(const APath, AContent: string; AExecutable: Boolean = False);
var
  FS: TFileStream;
begin
  ForceDirectories(ExtractFilePath(APath));
  FS := TFileStream.Create(APath, fmCreate);
  try
    if Length(AContent) > 0 then
      FS.WriteBuffer(AContent[1], Length(AContent));
  finally
    FS.Free;
  end;
  if AExecutable then
    fpChmod(APath, &755);
end;

procedure TNonSteamDiscoveryTests.TestSingleGameFolderAvoidsSubfolderTiles;
var
  RootDir: string;
  Games: TGameDiscoveryArray;
begin
  RootDir := IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME')) + 'discovery_single/No One Lives Forever';
  ForceDirectories(RootDir + '/EReg');
  ForceDirectories(RootDir + '/Movies');
  ForceDirectories(RootDir + '/Save');
  ForceDirectories(RootDir + '/widescreen_patch');
  WriteDiscoveryDummyFile(RootDir + '/NOLF.exe', 'MZ');
  WriteDiscoveryDummyFile(RootDir + '/EReg/ereg.exe', 'MZ');
  WriteDiscoveryDummyFile(RootDir + '/Save/slot0.sav', 'save');

  SetLength(Games, 0);
  DiscoverNonSteamFolder(RootDir, Games);

  AssertEquals('Single game folder yields exactly 1 card', 1, Length(Games));
  AssertEquals('Card name matches folder name', 'No One Lives Forever', Games[0].Name);
  AssertEquals('Source is gsLocal', Ord(gsLocal), Ord(Games[0].Source));
  AssertFalse('Windows .exe game is not native Linux', Games[0].IsNativeLinux);
end;

procedure TNonSteamDiscoveryTests.TestLibraryRootFiltersNonExecutableSubfoldersAndDetectsLinux;
var
  LibDir: string;
  Games: TGameDiscoveryArray;
  ElfHeader: string;
  i: Integer;
  FoundWin, FoundLinux, FoundAppImg: Boolean;
begin
  LibDir := IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME')) + 'discovery_lib';
  WriteDiscoveryDummyFile(LibDir + '/GameWin/game.exe', 'MZ');
  ElfHeader := #127'ELF' + StringOfChar(#0, 16);
  WriteDiscoveryDummyFile(LibDir + '/GameLinux/game_bin', ElfHeader, True);
  WriteDiscoveryDummyFile(LibDir + '/BrutalLegend.AppImage', ElfHeader, True);
  // Non-game subfolders that must be ignored
  WriteDiscoveryDummyFile(LibDir + '/Save/slot1.sav', 'data');
  WriteDiscoveryDummyFile(LibDir + '/Patches/readme.txt', 'notes');
  WriteDiscoveryDummyFile(LibDir + '/RedistOnly/vcredist_x64.exe', 'MZ');

  SetLength(Games, 0);
  DiscoverNonSteamFolder(LibDir, Games);

  AssertEquals('Library root discovers 3 valid games', 3, Length(Games));
  FoundWin := False;
  FoundLinux := False;
  FoundAppImg := False;
  for i := 0 to High(Games) do
  begin
    if Games[i].Name = 'GameWin' then
    begin
      FoundWin := True;
      AssertFalse('GameWin is Windows', Games[i].IsNativeLinux);
    end
    else if Games[i].Name = 'GameLinux' then
    begin
      FoundLinux := True;
      AssertTrue('GameLinux is Native Linux', Games[i].IsNativeLinux);
    end
    else if Games[i].Name = 'BrutalLegend' then
    begin
      FoundAppImg := True;
      AssertTrue('BrutalLegend AppImage flag', Games[i].IsAppImage);
      AssertTrue('BrutalLegend AppImage is Native Linux', Games[i].IsNativeLinux);
    end;
  end;
  AssertTrue('Found GameWin', FoundWin);
  AssertTrue('Found GameLinux', FoundLinux);
  AssertTrue('Found BrutalLegend AppImage', FoundAppImg);
end;

procedure TNonSteamDiscoveryTests.TestHeroicJsonDiscoveryAndFiltering;
var
  BaseDir, HeroicDir, EpicDir, GogDir, SideDir, MissingDir: string;
  Games: TGameDiscoveryArray;
  i: Integer;
  FoundEpic, FoundGog, FoundSide: Boolean;
begin
  BaseDir := IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME')) + 'heroic_test';
  HeroicDir := BaseDir + '/heroic_cfg';
  EpicDir := BaseDir + '/drive2/EpicGame';
  GogDir := BaseDir + '/drive2/GogNative';
  SideDir := BaseDir + '/drive2/SideloadGame';
  MissingDir := BaseDir + '/drive2/DoesNotExist';

  ForceDirectories(EpicDir);
  ForceDirectories(GogDir);
  ForceDirectories(SideDir);

  WriteDiscoveryDummyFile(HeroicDir + '/legendaryConfig/legendary/installed.json',
    '{"app1":{"app_name":"app1","title":"Epic Title","install_path":"' + EpicDir + '","is_dlc":false,"platform":"Windows"},' +
    '"dlc1":{"app_name":"dlc1","title":"Epic DLC","install_path":"' + EpicDir + '","is_dlc":true,"platform":"Windows"},' +
    '"miss1":{"app_name":"miss1","title":"Missing","install_path":"' + MissingDir + '","is_dlc":false,"platform":"Windows"}}');

  WriteDiscoveryDummyFile(HeroicDir + '/store_cache/gog_library.json',
    '{"games":[{"app_name":"12345","title":"GOG Native Title"}]}');
  WriteDiscoveryDummyFile(HeroicDir + '/gog_store/installed.json',
    '{"installed":[{"appName":"12345","install_path":"' + GogDir + '","is_dlc":false,"platform":"linux"}]}');

  WriteDiscoveryDummyFile(HeroicDir + '/sideload_apps/library.json',
    '{"games":[{"app_name":"side1","title":"Sideload Title","folder_name":"' + SideDir + '","is_installed":true,"install":{"platform":"Windows","is_dlc":false}},' +
    '{"app_name":"side2","title":"Uninstalled Side","folder_name":"' + SideDir + '","is_installed":false}]}');

  SetLength(Games, 0);
  DiscoverHeroicGamesInDir(HeroicDir, Games);

  AssertEquals('Heroic discovers 3 installed non-DLC games', 3, Length(Games));
  FoundEpic := False;
  FoundGog := False;
  FoundSide := False;
  for i := 0 to High(Games) do
  begin
    AssertEquals('Heroic source assigned', Ord(gsHeroic), Ord(Games[i].Source));
    if Games[i].Name = 'Epic Title' then
    begin
      FoundEpic := True;
      AssertFalse('Epic Windows platform', Games[i].IsNativeLinux);
    end
    else if Games[i].Name = 'GOG Native Title' then
    begin
      FoundGog := True;
      AssertTrue('GOG Linux platform', Games[i].IsNativeLinux);
    end
    else if Games[i].Name = 'Sideload Title' then
      FoundSide := True;
  end;
  AssertTrue('Found Epic game', FoundEpic);
  AssertTrue('Found GOG game', FoundGog);
  AssertTrue('Found Sideload game', FoundSide);
end;

procedure TNonSteamDiscoveryTests.TestFaugusJsonDiscoveryAndCorruptFallback;
var
  BaseDir, GameDir, CoverFile, GamesJson, CorruptJson: string;
  Games: TGameDiscoveryArray;
begin
  BaseDir := IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME')) + 'faugus_test';
  GameDir := BaseDir + '/games/Deadpool';
  CoverFile := BaseDir + '/covers/deadpool.png';
  GamesJson := BaseDir + '/games.json';
  CorruptJson := BaseDir + '/corrupt.json';

  WriteDiscoveryDummyFile(GameDir + '/DP.exe', 'MZ');
  WriteDiscoveryDummyFile(CoverFile, 'PNGDATA');
  WriteDiscoveryDummyFile(GamesJson,
    '[{"gameid":"dp1","title":"Deadpool","path":"' + GameDir + '/DP.exe","cover":"' + CoverFile + '","hidden":false},' +
    '{"gameid":"hid1","title":"Hidden Game","path":"' + GameDir + '/DP.exe","hidden":true},' +
    '{"gameid":"mis1","title":"Missing Game","path":"' + BaseDir + '/missing/x.exe","hidden":false}]');
  WriteDiscoveryDummyFile(CorruptJson, '{broken json');

  SetLength(Games, 0);
  ParseFaugusGamesJson(GamesJson, Games);
  ParseFaugusGamesJson(CorruptJson, Games);

  AssertEquals('Faugus discovers 1 visible existing game and ignores corrupt JSON', 1, Length(Games));
  AssertEquals('Faugus title', 'Deadpool', Games[0].Name);
  AssertEquals('Faugus source', Ord(gsFaugus), Ord(Games[0].Source));
  AssertEquals('Faugus cover path preserved', CoverFile, Games[0].CoverPath);
  AssertEquals('Faugus SubPath resolved to game dir', GameDir, Games[0].SubPath);
end;



procedure TNonSteamDiscoveryTests.TestNonSteamHubHeroResolution;
var
  TmpHome, OldHome, HeroicCacheDir, HeroicJsonDir, HeroCacheDir: string;
  FaugusBanners, LutrisBanners, SteamGridDir, GameDir, IndieDir: string;
  BgUrl, CoverUrl, BgHash, CoverHash: string;
  LocalPath, RemoteUrl: string;
  SL: TStringList;

  procedure WriteFakeImage(const APath: string);
  var
    FS: TFileStream;
    Buf: array[0..255] of Byte;
  begin
    ForceDirectories(ExtractFileDir(APath));
    FillChar(Buf, SizeOf(Buf), $AA);
    Buf[0] := $FF; Buf[1] := $D8; Buf[2] := $FF; Buf[3] := $E0; // JPEG magic
    FS := TFileStream.Create(APath, fmCreate);
    try
      FS.Write(Buf, SizeOf(Buf));
    finally
      FS.Free;
    end;
  end;

begin
  // Standard SHA-256 test vectors
  AssertEquals('SHA-256 empty string',
    'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
    ComputeSha256Hex(''));
  AssertEquals('SHA-256 abc',
    'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
    ComputeSha256Hex('abc'));

  OldHome := GetEnvironmentVariable('HOME');
  TmpHome := IncludeTrailingPathDelimiter(GetTempDir(False)) + 'goverlay_hero_test_' + IntToStr(Random(1000000));
  ForceDirectories(TmpHome);
  libc_setenv('HOME', PChar(TmpHome), 1);
  try
    HeroicJsonDir := TmpHome + '/.config/heroic/store_cache/';
    HeroicCacheDir := TmpHome + '/.config/heroic/images-cache/';
    HeroCacheDir := TmpHome + '/.cache/goverlay/heroes/';
    FaugusBanners := TmpHome + '/.local/share/faugus-launcher/banners/';
    LutrisBanners := TmpHome + '/.local/share/lutris/banners/';
    SteamGridDir := TmpHome + '/.local/share/Steam/userdata/12345/config/grid/';
    GameDir := TmpHome + '/Games/Brotato/';
    IndieDir := TmpHome + '/Games/IndieGame/';
    ForceDirectories(HeroicJsonDir);
    ForceDirectories(HeroicCacheDir);
    ForceDirectories(HeroCacheDir);
    ForceDirectories(FaugusBanners);
    ForceDirectories(LutrisBanners);
    ForceDirectories(SteamGridDir);
    ForceDirectories(GameDir);
    ForceDirectories(IndieDir);

    BgUrl := 'https://cdn1.epicgames.com/test/brotato-hero.jpg';
    CoverUrl := 'https://cdn1.epicgames.com/test/brotato-cover.jpg';
    BgHash := ComputeSha256Hex(BgUrl);
    CoverHash := ComputeSha256Hex(CoverUrl);

    SL := TStringList.Create;
    try
      SL.Text := '{"library":[{"title":"Brotato","folder_name":"Brotato",' +
                 '"art_background":"' + BgUrl + '",' +
                 '"art_cover":"' + CoverUrl + '"}]}';
      SL.SaveToFile(HeroicJsonDir + 'legendary_library.json');
    finally
      SL.Free;
    end;

    // 1. Neither Heroic image cached -> returns remote art_background URL, no local path
    AssertTrue('FindHeroicHeroInfo returns True with remote URL',
      FindHeroicHeroInfo('Brotato', GameDir, LocalPath, RemoteUrl));
    AssertEquals('Empty local path when uncached', '', LocalPath);
    AssertEquals('Prefers art_background remote URL', BgUrl, RemoteUrl);

    // 2. Only art_cover cached -> uses art_cover
    WriteFakeImage(HeroicCacheDir + CoverHash);
    AssertTrue('FindHeroicHeroInfo finds cached art_cover',
      FindHeroicHeroInfo('Brotato', GameDir, LocalPath, RemoteUrl));
    AssertEquals('Matches art_cover cache file', HeroicCacheDir + CoverHash, LocalPath);

    // 3. Both cached -> prefers art_background
    WriteFakeImage(HeroicCacheDir + BgHash);
    AssertTrue('FindHeroicHeroInfo finds cached art_background',
      FindHeroicHeroInfo('Brotato', GameDir, LocalPath, RemoteUrl));
    AssertEquals('Prefers art_background cache file', HeroicCacheDir + BgHash, LocalPath);

    // 4. ResolveNonSteamLocalHero priority cascade
    WriteFakeImage(IndieDir + 'hero.jpg');
    AssertTrue('Finds game-folder hero',
      ResolveNonSteamLocalHero('Indie Game', IndieDir, HeroCacheDir, LocalPath, RemoteUrl));
    AssertEquals('Game-folder hero path', IndieDir + 'hero.jpg', LocalPath);

    WriteFakeImage(SteamGridDir + '999999_hero.png');
    AssertTrue('Finds Steam shortcut hero',
      ResolveNonSteamLocalHero('Indie Game', IndieDir, HeroCacheDir, LocalPath, RemoteUrl, '999999'));
    AssertEquals('Shortcut hero overrides folder', SteamGridDir + '999999_hero.png', LocalPath);

    WriteFakeImage(LutrisBanners + 'indie-game.jpg');
    AssertTrue('Finds Lutris banner',
      ResolveNonSteamLocalHero('Indie Game', IndieDir, HeroCacheDir, LocalPath, RemoteUrl, '999999'));
    AssertEquals('Lutris banner overrides shortcut', LutrisBanners + 'indie-game.jpg', LocalPath);

    WriteFakeImage(FaugusBanners + 'indie-game.png');
    AssertTrue('Finds Faugus banner',
      ResolveNonSteamLocalHero('Indie Game', IndieDir, HeroCacheDir, LocalPath, RemoteUrl, '999999'));
    AssertEquals('Faugus banner overrides Lutris', FaugusBanners + 'indie-game.png', LocalPath);

    AssertTrue('ResolveNonSteamLocalHero finds Heroic images-cache hero',
      ResolveNonSteamLocalHero('Brotato', GameDir, HeroCacheDir, LocalPath, RemoteUrl));
    AssertEquals('Heroic hero path', HeroicCacheDir + BgHash, LocalPath);

    WriteFakeImage(HeroCacheDir + 'Brotato.jpg');
    AssertTrue('Goverlay cache overrides Heroic',
      ResolveNonSteamLocalHero('Brotato', GameDir, HeroCacheDir, LocalPath, RemoteUrl));
    AssertEquals('Goverlay hero cache path', HeroCacheDir + 'Brotato.jpg', LocalPath);
  finally
    libc_setenv('HOME', PChar(OldHome), 1);
    DeleteDirectory(TmpHome, False);
  end;
end;

procedure TNonSteamDiscoveryTests.TestFaugusCoversAndBannersFallback;
var
  BaseDir, GameDir1, GameDir2, CoverFile, BannerFile, GamesJson: string;
  HomeDir, CrossCfgDir, CrossDataBannersDir, CrossBannerFile, CrossGamesJson, CrossGameDir: string;
  Games: TGameDiscoveryArray;
begin
  BaseDir := IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME')) + 'faugus_covers_test';
  GameDir1 := BaseDir + '/games/Prototype';
  GameDir2 := BaseDir + '/games/Deadpool';
  CoverFile := BaseDir + '/covers/prototype.png';
  BannerFile := BaseDir + '/banners/deadpool.jpg';
  GamesJson := BaseDir + '/games.json';

  WriteDiscoveryDummyFile(GameDir1 + '/prototypef.exe', 'MZ');
  WriteDiscoveryDummyFile(GameDir2 + '/DP.exe', 'MZ');
  WriteDiscoveryDummyFile(CoverFile, 'PNGDATA');
  WriteDiscoveryDummyFile(BannerFile, 'JPGDATA');
  WriteDiscoveryDummyFile(GamesJson,
    '[{"gameid":"prototype","title":"Prototype","path":"' + GameDir1 + '/prototypef.exe","cover":"","hidden":false},' +
    '{"gameid":"deadpool","title":"Deadpool","path":"' + GameDir2 + '/DP.exe","cover":"","hidden":false}]');

  SetLength(Games, 0);
  ParseFaugusGamesJson(GamesJson, Games);

  AssertEquals('Faugus discovers 2 games', 2, Length(Games));
  AssertEquals('Empty cover falls back to covers/<gameid>.png', CoverFile, Games[0].CoverPath);
  AssertEquals('Empty cover falls back to banners/<gameid>.jpg when covers/ missing', BannerFile, Games[1].CoverPath);

  // Cross-directory: games.json in ~/.config/faugus-launcher/ finds banner in ~/.local/share/faugus-launcher/banners/
  HomeDir := IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME'));
  CrossCfgDir := HomeDir + '.config/faugus-launcher/';
  CrossDataBannersDir := HomeDir + '.local/share/faugus-launcher/banners/';
  CrossGameDir := BaseDir + '/games/NOLF2';
  CrossBannerFile := CrossDataBannersDir + 'nolf2-id.png';
  CrossGamesJson := CrossCfgDir + 'games.json';

  WriteDiscoveryDummyFile(CrossGameDir + '/NOLF2.exe', 'MZ');
  WriteDiscoveryDummyFile(CrossBannerFile, 'PNGDATA');
  WriteDiscoveryDummyFile(CrossGamesJson,
    '[{"gameid":"nolf2-id","title":"No One Lives Forever 2","path":"' + CrossGameDir + '/NOLF2.exe","cover":"","hidden":false}]');

  SetLength(Games, 0);
  ParseFaugusGamesJson(CrossGamesJson, Games);
  AssertEquals('Cross-directory Faugus discovers 1 game', 1, Length(Games));
  AssertEquals('Cross-directory Faugus resolves banner in sibling data dir', CrossBannerFile, Games[0].CoverPath);
end;

procedure TNonSteamDiscoveryTests.TestSteamSearchMatchScoring;
begin
  // Exact match
  AssertTrue('Exact title match scores >= 500',
    ScoreSteamSearchMatch('Deadpool', 'Deadpool') >= 500);
  AssertTrue('Case-insensitive exact match scores >= 500',
    ScoreSteamSearchMatch('Prototype', 'PROTOTYPE') >= 500);

  // Sequel mismatches must be rejected
  AssertTrue('Max Payne 2 must reject Max Payne 3',
    ScoreSteamSearchMatch('Max Payne 2', 'Max Payne 3') < 500);
  AssertTrue('Max Payne must reject Max Payne 3',
    ScoreSteamSearchMatch('Max Payne', 'Max Payne 3') < 500);
  AssertTrue('Prototype must reject Prototype 2',
    ScoreSteamSearchMatch('Prototype', 'Prototype 2') < 500);

  // Unrequested edition / bundle / VR / soundtrack must be rejected
  AssertTrue('BloodRayne must reject BloodRayne 1 & 2 Terminal Cut',
    ScoreSteamSearchMatch('BloodRayne', 'BloodRayne 1 & 2 Terminal Cut') < 500);
  AssertTrue('BloodRayne must reject BloodRayne: Terminal Cut',
    ScoreSteamSearchMatch('BloodRayne', 'BloodRayne: Terminal Cut') < 500);
  AssertTrue('Deadpool must reject Marvel''s Deadpool VR',
    ScoreSteamSearchMatch('Deadpool', 'Marvel''s Deadpool VR') < 500);
  AssertTrue('Prototype must reject Prototype Soundtrack',
    ScoreSteamSearchMatch('Prototype', 'Prototype Soundtrack') < 500);

  // Subtitle on matching sequel is accepted
  AssertTrue('No One Lives Forever 2 matches subtitled edition',
    ScoreSteamSearchMatch('No One Lives Forever 2', 'No One Lives Forever 2: A Spy in H.A.R.M.''s Way') >= 500);
end;

procedure TNonSteamDiscoveryTests.TestCrossSourceDeduplicationPrefersLauncher;
var
  BaseDir, HeroicDir, HeroicLib, GameDir: string;
  Games: TGameDiscoveryArray;
begin
  BaseDir := IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME')) + 'dedup_test';
  HeroicDir := BaseDir + '/heroic_cfg';
  HeroicLib := BaseDir + '/HeroicGames';
  GameDir := HeroicLib + '/GhostwireTokyo';

  WriteDiscoveryDummyFile(GameDir + '/GWT.exe', 'MZ');
  WriteDiscoveryDummyFile(HeroicDir + '/legendaryConfig/legendary/installed.json',
    '{"gwt":{"app_name":"gwt","title":"Ghostwire Tokyo","install_path":"' + GameDir + '","is_dlc":false,"platform":"Windows"}}');

  SetLength(Games, 0);
  DiscoverHeroicGamesInDir(HeroicDir, Games);
  DiscoverNonSteamFolder(HeroicLib, Games);

  AssertEquals('Deduplicated game appears only once', 1, Length(Games));
  AssertEquals('Heroic launcher attribution preserved', Ord(gsHeroic), Ord(Games[0].Source));
end;

procedure TNonSteamDiscoveryTests.TestFindMainLinuxExecutable;
var
  BaseDir, SubOnlyDir, ElfHeader: string;
begin
  ElfHeader := #127'ELF' + StringOfChar(#0, 32);
  BaseDir := IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME')) + 'linux_main_exe_test/GameA';
  WriteDiscoveryDummyFile(BaseDir + '/libfoo.so', ElfHeader + StringOfChar(#0, 512), True);
  WriteDiscoveryDummyFile(BaseDir + '/libbar.so.1', ElfHeader + StringOfChar(#0, 512), True);
  WriteDiscoveryDummyFile(BaseDir + '/start.sh', '#!/bin/sh', True);
  WriteDiscoveryDummyFile(BaseDir + '/crashhandler', ElfHeader + StringOfChar(#0, 512), True);
  WriteDiscoveryDummyFile(BaseDir + '/bin/sub_bin', ElfHeader + StringOfChar(#0, 1024), True);
  WriteDiscoveryDummyFile(BaseDir + '/my_game.x86_64', ElfHeader + StringOfChar(#0, 64), True);

  AssertEquals('Prefers root ELF executable over subdir, .so, .sh, and helpers',
    BaseDir + '/my_game.x86_64', FindMainLinuxExecutable(BaseDir));

  SubOnlyDir := IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME')) + 'linux_main_exe_test/GameB';
  WriteDiscoveryDummyFile(SubOnlyDir + '/bgmod', ElfHeader + StringOfChar(#0, 128), True);
  WriteDiscoveryDummyFile(SubOnlyDir + '/bin/real_game_bin', ElfHeader + StringOfChar(#0, 64), True);
  AssertEquals('Ignores bgmod at root and finds subdir ELF executable',
    SubOnlyDir + '/bin/real_game_bin', FindMainLinuxExecutable(SubOnlyDir));

  AssertEquals('Non-existent directory returns empty', '',
    FindMainLinuxExecutable(BaseDir + '_does_not_exist'));
end;

{ TGamesIndexAndIdentityTests }

procedure TGamesIndexAndIdentityTests.TestIsGenericUmuId;
begin
  AssertTrue('Empty string is generic', IsGenericUmuId(''));
  AssertTrue('0 is generic', IsGenericUmuId('0'));
  AssertTrue('umu-0 is generic', IsGenericUmuId('umu-0'));
  AssertTrue('UMU-0 uppercase is generic', IsGenericUmuId('UMU-0'));
  AssertTrue('umu-default is generic', IsGenericUmuId('umu-default'));
  AssertTrue('umu-none is generic', IsGenericUmuId('umu-none'));
  AssertFalse('umu-1091500 is valid specific ID', IsGenericUmuId('umu-1091500'));
  AssertFalse('umu-starcitizen is valid specific ID', IsGenericUmuId('umu-starcitizen'));
end;

procedure TGamesIndexAndIdentityTests.TestIdentityEnabledAndDisabledOverridesCachedGameDir;
var
  ProfDir, ConfPath, IdPath: string;
  SL: TStringList;
  Ini: TIniFile;
begin
  ProfDir := IncludeTrailingPathDelimiter(GetGameConfigDir('IdentityTestGame'));
  ForceDirectories(ProfDir);
  ConfPath := ProfDir + 'bgmod.conf';
  IdPath := ProfDir + GAME_PROFILE_IDENTITY_FILE;
  if FileExists(IdPath) then DeleteFile(IdPath);
  SL := TStringList.Create;
  try
    SL.Add('[Config]');
    SL.Add('GAME_DIR=/games/IdentityTestGame/');
    SL.SaveToFile(ConfPath);

    AssertTrue('Legacy profile with cached GAME_DIR is treated as enabled',
      IsGameProfileEnabled(ProfDir));
    AssertFalse('Legacy profile without identity file is not explicitly disabled',
      IsGameProfileExplicitlyDisabled(ProfDir));

    WriteGameProfileIdentity(ProfDir, 'IdentityTestGame', '/games/IdentityTestGame', False, '12345', 'umu-12345');
    AssertFalse('ENABLED=0 overrides cached GAME_DIR', IsGameProfileEnabled(ProfDir));
    AssertTrue('Explicitly disabled reports True', IsGameProfileExplicitlyDisabled(ProfDir));

    RefreshGameProfileIdentity(ProfDir, 'IdentityTestGame', '/games/IdentityTestGameNew');
    AssertFalse('Refresh preserves ENABLED=0', IsGameProfileEnabled(ProfDir));

    Ini := TIniFile.Create(IdPath);
    try
      AssertEquals('Refreshed path written', '/games/IdentityTestGameNew',
        Ini.ReadString(GAME_PROFILE_SECTION, GAME_PROFILE_KEY_GAME_PATH, ''));
      AssertEquals('Launcher ID preserved', '12345',
        Ini.ReadString(GAME_PROFILE_SECTION, GAME_PROFILE_KEY_LAUNCHER_ID, ''));
    finally
      Ini.Free;
    end;

    WriteGameProfileIdentity(ProfDir, 'IdentityTestGame', '/games/IdentityTestGameNew', True);
    AssertTrue('ENABLED=1 re-enables profile', IsGameProfileEnabled(ProfDir));
  finally
    SL.Free;
    DeleteDirectory(ProfDir, False);
  end;
end;

procedure TGamesIndexAndIdentityTests.TestWriteGamesIndexAtomicAndUpsert;
var
  IdxPath: string;
  Entries: TGameIndexArray;
  Lines: TStringList;
begin
  IdxPath := GetGamesIndexPath;
  SetLength(Entries, 1);
  Entries[0].GameKey := 'IndexGameA';
  Entries[0].DisplayName := 'IndexGameA';
  Entries[0].Source := 'steam';
  Entries[0].LauncherId := '77777';
  Entries[0].UmuId := '';
  Entries[0].InstallPath := '/games/IndexGameA';
  Entries[0].RealPath := '/games/IndexGameA';
  Entries[0].IsFile := False;
  Entries[0].CustomEnabled := False;

  AssertTrue('WriteGamesIndex succeeds', WriteGamesIndex(IdxPath, Entries));
  AssertTrue('games.index created', FileExists(IdxPath));
  AssertFalse('temp file removed after atomic rename', FileExists(IdxPath + '.tmp'));

  AssertTrue('UpsertGamesIndexProfileState updates existing entry',
    UpsertGamesIndexProfileState('IndexGameA', '/games/IndexGameA', 'steam', '77777', '', False, True));
  AssertTrue('UpsertGamesIndexProfileState inserts new entry',
    UpsertGamesIndexProfileState('IndexGameB', '/games/IndexGameB.AppImage', 'local', '', '', True, True));

  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(IdxPath);
    AssertEquals('Header + 2 entries', 3, Lines.Count);
    AssertEquals('Header matches', GAMES_INDEX_HEADER, Lines[0]);
    AssertTrue('GameA updated to enabled=1', Pos('IndexGameA'#9'IndexGameA'#9'steam'#9'77777'#9#9'/games/IndexGameA'#9'/games/IndexGameA'#9'0'#9'1', Lines[1]) = 1);
    AssertTrue('GameB inserted with is_file=1', Pos('IndexGameB'#9'IndexGameB'#9'local'#9#9#9'/games/IndexGameB.AppImage', Lines[2]) = 1);
  finally
    Lines.Free;
  end;
end;

procedure TGamesIndexAndIdentityTests.TestBuildGamesIndexEntriesMultiLauncher;
var
  Games: TGameDiscoveryArray;
  Entries: TGameIndexArray;
  AppImgPath: string;
begin
  AppImgPath := IsolatedHome + '/games/MyGame.AppImage';
  ForceDirectories(ExtractFilePath(AppImgPath));
  WriteDiscoveryDummyFile(AppImgPath, 'appimage', True);

  SetLength(Games, 4);
  Games[0] := Default(TGameDiscoveryItem);
  Games[0].Kind := gkSteam;
  Games[0].Source := gsSteam;
  Games[0].Name := 'Steam Test';
  Games[0].AppID := '1091500';
  Games[0].LibPath := IsolatedHome + '/steamlib';
  Games[0].InstallDir := 'SteamTest';

  Games[1] := Default(TGameDiscoveryItem);
  Games[1].Kind := gkNonSteam;
  Games[1].Source := gsHeroic;
  Games[1].Name := 'Heroic Test';
  Games[1].AppID := 'eso_app_id';
  Games[1].SubPath := IsolatedHome + '/heroic/ESO';

  Games[2] := Default(TGameDiscoveryItem);
  Games[2].Kind := gkNonSteam;
  Games[2].Source := gsFaugus;
  Games[2].Name := 'Faugus Generic';
  Games[2].AppID := 'umu-0';
  Games[2].SubPath := IsolatedHome + '/faugus/Generic';

  Games[3] := Default(TGameDiscoveryItem);
  Games[3].Kind := gkNonSteam;
  Games[3].Source := gsLocal;
  Games[3].Name := 'Local AppImage';
  Games[3].SubPath := AppImgPath;
  Games[3].IsAppImage := True;

  Entries := BuildGamesIndexEntries(Games);
  AssertEquals('4 index entries built', 4, Length(Entries));
  AssertEquals('Steam launcher_id', '1091500', Entries[0].LauncherId);
  AssertEquals('Steam install_path', IsolatedHome + '/steamlib/common/SteamTest', Entries[0].InstallPath);
  AssertEquals('Heroic launcher_id', 'eso_app_id', Entries[1].LauncherId);
  AssertEquals('Faugus generic umu-0 stripped', '', Entries[2].UmuId);
  AssertTrue('AppImage marked is_file=True', Entries[3].IsFile);
end;

procedure TGamesIndexAndIdentityTests.TestParseSteamShortcutsVdfAndIndex;
var
  VdfPath, StartDirPath: string;
  FS: TFileStream;
  Games: TGameDiscoveryArray;
  Entries: TGameIndexArray;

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
  StartDirPath := IsolatedHome + '/Games/Freelancer HD Edition/EXE';
  ForceDirectories(StartDirPath);
  VdfPath := IsolatedHome + '/shortcuts.vdf';
  FS := TFileStream.Create(VdfPath, fmCreate);
  try
    WriteByte($00); WriteCStr('shortcuts');
      // Entry 0: Freelancer HD (with nested tags map)
      WriteByte($00); WriteCStr('0');
        WriteByte($02); WriteCStr('appid'); WriteU32(2624475506);
        WriteByte($01); WriteCStr('AppName'); WriteCStr('Freelancer HD');
        WriteByte($01); WriteCStr('Exe'); WriteCStr('"' + StartDirPath + '/Freelancer.exe"');
        WriteByte($01); WriteCStr('StartDir'); WriteCStr('"' + StartDirPath + '/"');
        WriteByte($00); WriteCStr('tags');
          WriteByte($01); WriteCStr('0'); WriteCStr('Space');
        WriteByte($08);
      WriteByte($08);
      // Entry 1: Goverlay own shortcut (must be excluded)
      WriteByte($00); WriteCStr('1');
        WriteByte($02); WriteCStr('appid'); WriteU32($80000001);
        WriteByte($01); WriteCStr('AppName'); WriteCStr('Goverlay');
        WriteByte($01); WriteCStr('Exe'); WriteCStr('"/usr/bin/goverlay"');
        WriteByte($01); WriteCStr('StartDir'); WriteCStr('"/usr/bin"');
      WriteByte($08);
      // Entry 2: Heroic-created shortcut. Its launcher Exe must not become an
      // install path, and LaunchOptions must expose the Heroic appName.
      WriteByte($00); WriteCStr('2');
        WriteByte($02); WriteCStr('appid'); WriteU32(3234567890);
        WriteByte($01); WriteCStr('AppName'); WriteCStr('Heroic Linked Game');
        WriteByte($01); WriteCStr('Exe'); WriteCStr('"/usr/bin/heroic"');
        WriteByte($01); WriteCStr('StartDir'); WriteCStr('"/usr/bin"');
        WriteByte($01); WriteCStr('LaunchOptions');
          WriteCStr('"heroic://launch?appName=abc123&arg=1"');
      WriteByte($08);
    WriteByte($08);
    WriteByte($08);
  finally
    FS.Free;
  end;

  SetLength(Games, 0);
  ParseSteamShortcutsVdf(VdfPath, Games);
  AssertEquals('2 non-Goverlay shortcuts parsed', 2, Length(Games));
  AssertEquals('Shortcut source is gsSteamShortcut', Ord(gsSteamShortcut), Ord(Games[0].Source));
  AssertEquals('Shortcut AppName matches', 'Freelancer HD', Games[0].Name);
  AssertEquals('Shortcut uint32 appid matches', '2624475506', Games[0].AppID);
  AssertEquals('Shortcut SubPath stripped quotes/slash', StartDirPath, Games[0].SubPath);
  AssertEquals('Plain shortcut keeps no Heroic appName', '', Games[0].HeroicAppName);

  AssertEquals('Heroic shortcut AppName matches', 'Heroic Linked Game', Games[1].Name);
  AssertEquals('Heroic shortcut appid matches', '3234567890', Games[1].AppID);
  AssertEquals('Heroic appName extracted from LaunchOptions', 'abc123', Games[1].HeroicAppName);
  AssertEquals('Launcher Exe leaves SubPath empty', '', Games[1].SubPath);
  AssertTrue('heroic binary is a known launcher', IsLauncherExecutablePath('/usr/bin/heroic'));
  AssertFalse('regular game exe is not a launcher', IsLauncherExecutablePath('/opt/MyGame/game'));

  Entries := BuildGamesIndexEntries(Games);
  AssertEquals('2 index entries built', 2, Length(Entries));
  AssertEquals('Index source is steam-shortcut', 'steam-shortcut', Entries[0].Source);
  AssertEquals('Index LauncherId is 2624475506', '2624475506', Entries[0].LauncherId);
  AssertEquals('Linked shortcut index source is steam-shortcut', 'steam-shortcut', Entries[1].Source);
  AssertEquals('Linked shortcut LauncherId preserved', '3234567890', Entries[1].LauncherId);
  AssertEquals('Linked shortcut has no install path', '', Entries[1].InstallPath);
end;

{ TBgmodUnifiedLauncherTests }

const
  UL_GLOBAL_MARKER = 'unified-global-marker';
  UL_GAME_MARKER_PREFIX = 'unified-game-marker:';

function TBgmodUnifiedLauncherTests.DataRoot: string;
begin
  Result := IsolatedHome + '/.local/share/goverlay/';
end;

function TBgmodUnifiedLauncherTests.GameConfigRoot: string;
begin
  Result := DataRoot + 'gameconfig/';
end;

procedure TBgmodUnifiedLauncherTests.WriteTextFile(const APath: string; const ALines: array of string);
var
  F: TextFile;
  i: Integer;
begin
  ForceDirectories(ExtractFilePath(APath));
  AssignFile(F, APath);
  Rewrite(F);
  for i := Low(ALines) to High(ALines) do
    WriteLn(F, ALines[i]);
  CloseFile(F);
end;

procedure TBgmodUnifiedLauncherTests.PrepareUnifiedBgmod(const ARuntimeProfile: string;
  const AGlobalMangoConf: array of string);
var
  BinDir, GlobalDir: string;
  Proc: TProcess;
begin
  if not FileExists(GetBgmodBinaryPath) then
    Fail('bgmod binary not found at "' + GetBgmodBinaryPath + '". Run "make test-logic".');
  BinDir := DataRoot + 'bgmod/';
  GlobalDir := GameConfigRoot + 'global/';
  ForceDirectories(BinDir);
  ForceDirectories(GlobalDir);

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(BinDir + 'bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(BinDir + 'bgmod'), &755);
  finally
    Proc.Free;
  end;

  if ARuntimeProfile = '' then
    WriteTextFile(GlobalDir + 'bgmod.conf', ['[Config]', 'SHOW_LAUNCH_SPLASH=0',
      'GOVERLAY_MANGOHUD=1', '[Env]', 'MANGOHUD_CONFIGFILE=' + UL_GLOBAL_MARKER])
  else
    WriteTextFile(GlobalDir + 'bgmod.conf', ['[Config]', 'SHOW_LAUNCH_SPLASH=0',
      'GOVERLAY_MANGOHUD=1', 'RUNTIME_PROFILE=' + ARuntimeProfile,
      '[Env]', 'MANGOHUD_CONFIGFILE=' + UL_GLOBAL_MARKER]);

  if Length(AGlobalMangoConf) > 0 then
    WriteTextFile(GlobalDir + 'MangoHud.conf', AGlobalMangoConf)
  else
    WriteTextFile(GlobalDir + 'MangoHud.conf', ['fps', 'output_folder=' + DataRoot + 'logs/global']);
end;

procedure TBgmodUnifiedLauncherTests.PrepareCustomProfile(const AName, AGamePath, ACachedGameDir: string; AWithConf: Boolean);
var
  ProfileDir: string;
begin
  ProfileDir := GameConfigRoot + AName + '/';
  ForceDirectories(ProfileDir);
  if AWithConf then
  begin
    if ACachedGameDir <> '' then
      WriteTextFile(ProfileDir + 'bgmod.conf', ['[Config]', 'SHOW_LAUNCH_SPLASH=0',
        'GAME_DIR=' + ACachedGameDir,
        '[Env]', 'MANGOHUD_CONFIGFILE=' + UL_GAME_MARKER_PREFIX + AName])
    else
      WriteTextFile(ProfileDir + 'bgmod.conf', ['[Config]', 'SHOW_LAUNCH_SPLASH=0',
        '[Env]', 'MANGOHUD_CONFIGFILE=' + UL_GAME_MARKER_PREFIX + AName]);
  end;
  if AGamePath <> '' then
    WriteGameProfileIdentity(ProfileDir, AName, AGamePath, True);
end;

function TBgmodUnifiedLauncherTests.CreateGameScript(const AGameDir, AOutFile: string): string;
begin
  ForceDirectories(AGameDir);
  Result := IncludeTrailingPathDelimiter(AGameDir) + 'game.sh';
  WriteTextFile(Result, ['#!' + FindTestHelperExecutable('sh'),
    'printf "%s|%s" "$MANGOHUD_CONFIGFILE" "$*" > "' + AOutFile + '"']);
  fpChmod(PChar(Result), &755);
end;

function TBgmodUnifiedLauncherTests.RunBgmodAt(const ABgmodExe, AGameScript, AOutFile: string;
  const AExtraEnv: array of string): string;
var
  Proc: TProcess;
  EnvIndex, i: Integer;
  EnvEntry: string;
  Lines: TStringList;
begin
  Result := '';
  if FileExists(AOutFile) then DeleteFile(AOutFile);
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := ABgmodExe;
    Proc.Parameters.Add(AGameScript);
    Proc.Options := [poWaitOnExit];
    for EnvIndex := 1 to GetEnvironmentVariableCount do
    begin
      EnvEntry := GetEnvironmentString(EnvIndex);
      if (Pos('STEAM_COMPAT_INSTALL_PATH=', EnvEntry) = 1) or
         (Pos('SteamAppId=', EnvEntry) = 1) or
         (Pos('STEAM_COMPAT_APP_ID=', EnvEntry) = 1) or
         (Pos('SteamGameId=', EnvEntry) = 1) or
         (Pos('HEROIC_APP_NAME=', EnvEntry) = 1) or
         (Pos('GAMEID=', EnvEntry) = 1) then
        Continue;
      Proc.Environment.Add(EnvEntry);
    end;
    for i := Low(AExtraEnv) to High(AExtraEnv) do
      Proc.Environment.Add(AExtraEnv[i]);
    Proc.Execute;
    AssertEquals('bgmod should exit 0', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;
  AssertTrue('game script should write output file', FileExists(AOutFile));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(AOutFile);
    Result := Trim(Lines.Text);
  finally
    Lines.Free;
  end;
end;

procedure TBgmodUnifiedLauncherTests.TestSteamAppIdMatchAndBufferedLogs;
var
  Entries: TGameIndexArray;
  GameDir, OutFile, Script, GlobalLog, GameLog, OutText: string;
  LogLines: TStringList;
begin
  PrepareUnifiedBgmod('', []);
  GlobalLog := DataRoot + 'logs/global/bgmod.log';
  if FileExists(GlobalLog) then DeleteFile(GlobalLog);

  GameDir := IsolatedHome + '/ul_games/steam_container_mount';
  OutFile := IsolatedHome + '/ul_steam_out.txt';
  Script := CreateGameScript(GameDir, OutFile);

  // Index records a different host path (simulating Flatpak/Nix), but matches via SteamAppId=1091500
  SetLength(Entries, 1);
  Entries[0] := Default(TGameIndexEntry);
  Entries[0].GameKey := 'UL Steam Game';
  Entries[0].DisplayName := 'UL Steam Game';
  Entries[0].Source := 'steam';
  Entries[0].LauncherId := '1091500';
  Entries[0].InstallPath := '/other/host/path/SteamGame';
  Entries[0].RealPath := '/other/host/path/SteamGame';
  Entries[0].CustomEnabled := True;
  AssertTrue(WriteGamesIndex(GetGamesIndexPath, Entries));

  PrepareCustomProfile('UL Steam Game', '/other/host/path/SteamGame', '', True);
  OutText := RunBgmodAt(DataRoot + 'bgmod/bgmod', Script, OutFile, ['SteamAppId=1091500']);
  AssertTrue('Steam AppID selected custom profile', Pos(UL_GAME_MARKER_PREFIX + 'UL Steam Game', OutText) = 1);

  AssertFalse('Startup logs must NOT split into logs/global/bgmod.log', FileExists(GlobalLog));
  GameLog := DataRoot + 'logs/UL Steam Game/bgmod.log';
  AssertTrue('Game log exists', FileExists(GameLog));
  LogLines := TStringList.Create;
  try
    LogLines.LoadFromFile(GameLog);
    AssertTrue('Buffered startup Executing line present in game log', Pos('Executing bgmod', LogLines.Text) > 0);
    AssertTrue('Profile decision logged', Pos('Profile: UL Steam Game ->', LogLines.Text) > 0);
  finally
    LogLines.Free;
  end;
end;

procedure TBgmodUnifiedLauncherTests.TestHeroicAppNameOverridesGenericUmuZero;
var
  Entries: TGameIndexArray;
  GameDir, OutFile, Script, OutText: string;
begin
  PrepareUnifiedBgmod('', []);
  GameDir := IsolatedHome + '/ul_games/heroic_eso';
  OutFile := IsolatedHome + '/ul_heroic_out.txt';
  Script := CreateGameScript(GameDir, OutFile);

  SetLength(Entries, 1);
  Entries[0] := Default(TGameIndexEntry);
  Entries[0].GameKey := 'UL Heroic Game';
  Entries[0].DisplayName := 'UL Heroic Game';
  Entries[0].Source := 'heroic';
  Entries[0].LauncherId := 'eso_heroic_id';
  Entries[0].InstallPath := '/nonexistent/path';
  Entries[0].RealPath := '/nonexistent/path';
  Entries[0].CustomEnabled := True;
  AssertTrue(WriteGamesIndex(GetGamesIndexPath, Entries));
  PrepareCustomProfile('UL Heroic Game', '/nonexistent/path', '', True);

  OutText := RunBgmodAt(DataRoot + 'bgmod/bgmod', Script, OutFile,
    ['HEROIC_APP_NAME=eso_heroic_id', 'GAMEID=umu-0']);
  AssertTrue('HEROIC_APP_NAME matched despite GAMEID=umu-0',
    Pos(UL_GAME_MARKER_PREFIX + 'UL Heroic Game', OutText) = 1);
end;

procedure TBgmodUnifiedLauncherTests.TestValidUmuGameIdMatch;
var
  Entries: TGameIndexArray;
  GameDir, OutFile, Script, OutText: string;
begin
  PrepareUnifiedBgmod('', []);
  GameDir := IsolatedHome + '/ul_games/umu_faugus';
  OutFile := IsolatedHome + '/ul_umu_out.txt';
  Script := CreateGameScript(GameDir, OutFile);

  SetLength(Entries, 1);
  Entries[0] := Default(TGameIndexEntry);
  Entries[0].GameKey := 'UL Faugus Game';
  Entries[0].DisplayName := 'UL Faugus Game';
  Entries[0].Source := 'faugus';
  Entries[0].UmuId := 'umu-1086940';
  Entries[0].InstallPath := '/other/faugus';
  Entries[0].RealPath := '/other/faugus';
  Entries[0].CustomEnabled := True;
  AssertTrue(WriteGamesIndex(GetGamesIndexPath, Entries));
  PrepareCustomProfile('UL Faugus Game', '/other/faugus', '', True);

  OutText := RunBgmodAt(DataRoot + 'bgmod/bgmod', Script, OutFile, ['GAMEID=umu-1086940']);
  AssertTrue('Valid non-generic GAMEID matched',
    Pos(UL_GAME_MARKER_PREFIX + 'UL Faugus Game', OutText) = 1);
end;

procedure TBgmodUnifiedLauncherTests.TestGenericUmuIdsFallBackToPathWithoutCollision;
var
  Entries: TGameIndexArray;
  DirA, DirB, OutA, OutB, ScriptA, ScriptB, OutTextA, OutTextB: string;
begin
  PrepareUnifiedBgmod('', []);
  DirA := IsolatedHome + '/ul_games/umu0_a';
  DirB := IsolatedHome + '/ul_games/umu0_b';
  OutA := IsolatedHome + '/ul_umu0_a.txt';
  OutB := IsolatedHome + '/ul_umu0_b.txt';
  ScriptA := CreateGameScript(DirA, OutA);
  ScriptB := CreateGameScript(DirB, OutB);

  SetLength(Entries, 2);
  Entries[0] := Default(TGameIndexEntry);
  Entries[0].GameKey := 'UL UmuZero A';
  Entries[0].DisplayName := 'UL UmuZero A';
  Entries[0].Source := 'faugus';
  Entries[0].UmuId := 'umu-0'; // even if poisoned, must be ignored
  Entries[0].InstallPath := DirA;
  Entries[0].RealPath := ResolveRealPathSafe(DirA);
  Entries[0].CustomEnabled := True;

  Entries[1] := Default(TGameIndexEntry);
  Entries[1].GameKey := 'UL UmuZero B';
  Entries[1].DisplayName := 'UL UmuZero B';
  Entries[1].Source := 'faugus';
  Entries[1].UmuId := '';
  Entries[1].InstallPath := DirB;
  Entries[1].RealPath := ResolveRealPathSafe(DirB);
  Entries[1].CustomEnabled := True;

  AssertTrue(WriteGamesIndex(GetGamesIndexPath, Entries));
  PrepareCustomProfile('UL UmuZero A', DirA, '', True);
  PrepareCustomProfile('UL UmuZero B', DirB, '', True);

  OutTextA := RunBgmodAt(DataRoot + 'bgmod/bgmod', ScriptA, OutA, ['GAMEID=umu-0']);
  OutTextB := RunBgmodAt(DataRoot + 'bgmod/bgmod', ScriptB, OutB, ['GAMEID=umu-default']);
  AssertTrue('Game A matched by path without colliding on umu-0',
    Pos(UL_GAME_MARKER_PREFIX + 'UL UmuZero A', OutTextA) = 1);
  AssertTrue('Game B matched by path without colliding on umu-default',
    Pos(UL_GAME_MARKER_PREFIX + 'UL UmuZero B', OutTextB) = 1);
end;

procedure TBgmodUnifiedLauncherTests.TestLongestPathAndAppImageExactMatch;
var
  Entries: TGameIndexArray;
  OuterDir, InnerDir, AppDir, OutLongest, OutApp, ScriptLongest, ScriptApp, OutText: string;
begin
  PrepareUnifiedBgmod('', []);
  OuterDir := IsolatedHome + '/ul_games/longest';
  InnerDir := OuterDir + '/sub';
  AppDir := IsolatedHome + '/ul_games/appimages';
  OutLongest := IsolatedHome + '/ul_longest.txt';
  OutApp := IsolatedHome + '/ul_appimg.txt';
  ScriptLongest := CreateGameScript(InnerDir + '/bin', OutLongest);
  ScriptApp := CreateGameScript(AppDir, OutApp);

  SetLength(Entries, 3);
  Entries[0] := Default(TGameIndexEntry);
  Entries[0].GameKey := 'UL Outer';
  Entries[0].DisplayName := 'UL Outer';
  Entries[0].Source := 'local';
  Entries[0].InstallPath := OuterDir;
  Entries[0].RealPath := ResolveRealPathSafe(OuterDir);
  Entries[0].CustomEnabled := True;

  Entries[1] := Default(TGameIndexEntry);
  Entries[1].GameKey := 'UL Inner';
  Entries[1].DisplayName := 'UL Inner';
  Entries[1].Source := 'local';
  Entries[1].InstallPath := InnerDir;
  Entries[1].RealPath := ResolveRealPathSafe(InnerDir);
  Entries[1].CustomEnabled := True;

  Entries[2] := Default(TGameIndexEntry);
  Entries[2].GameKey := 'UL OtherApp';
  Entries[2].DisplayName := 'UL OtherApp';
  Entries[2].Source := 'local';
  Entries[2].InstallPath := AppDir + '/Other.AppImage';
  Entries[2].RealPath := ResolveRealPathSafe(AppDir + '/Other.AppImage');
  Entries[2].IsFile := True;
  Entries[2].CustomEnabled := True;

  AssertTrue(WriteGamesIndex(GetGamesIndexPath, Entries));
  PrepareCustomProfile('UL Outer', OuterDir, '', True);
  PrepareCustomProfile('UL Inner', InnerDir, '', True);
  PrepareCustomProfile('UL OtherApp', AppDir + '/Other.AppImage', '', True);

  OutText := RunBgmodAt(DataRoot + 'bgmod/bgmod', ScriptLongest, OutLongest, []);
  AssertTrue('Longest directory prefix wins', Pos(UL_GAME_MARKER_PREFIX + 'UL Inner', OutText) = 1);

  // Running ScriptApp (game.sh) in AppDir must NOT match Other.AppImage -> falls back to global
  OutText := RunBgmodAt(DataRoot + 'bgmod/bgmod', ScriptApp, OutApp, []);
  AssertTrue('Different file in AppImage directory uses global',
    Pos(AppDir + '/MangoHud.conf', OutText) = 1);
  AssertTrue('Log routed to fallback game dir', FileExists(DataRoot + 'logs/appimages/bgmod.log'));
end;

procedure TBgmodUnifiedLauncherTests.TestUnknownGameFallbackLogsToGameDirUnderGlobalConfig;
var
  GameDir, OutFile, Script, LogFile: string;
begin
  PrepareUnifiedBgmod('', []);
  if FileExists(GetGamesIndexPath) then DeleteFile(GetGamesIndexPath);
  GameDir := IsolatedHome + '/ul_games/UnscannedRPG/bin/x64';
  OutFile := IsolatedHome + '/ul_unknown_out.txt';
  Script := CreateGameScript(GameDir, OutFile);

  RunBgmodAt(DataRoot + 'bgmod/bgmod', Script, OutFile, []);
  LogFile := DataRoot + 'logs/UnscannedRPG/bgmod.log';
  AssertTrue('Unknown game derives root folder name and logs to logs/UnscannedRPG/', FileExists(LogFile));
end;

procedure TBgmodUnifiedLauncherTests.TestGlobalModeRedirectsDefaultMangoHudOutputFolderAndPreservesCustom;
var
  Entries: TGameIndexArray;
  GameDir, OutFile, Script, DeployedMango: string;
  Lines: TStringList;
begin
  GameDir := IsolatedHome + '/ul_games/MangoRedirectGame';
  OutFile := IsolatedHome + '/ul_mango_out.txt';
  Script := CreateGameScript(GameDir, OutFile);

  SetLength(Entries, 1);
  Entries[0] := Default(TGameIndexEntry);
  Entries[0].GameKey := 'MangoRedirectGame';
  Entries[0].DisplayName := 'MangoRedirectGame';
  Entries[0].Source := 'local';
  Entries[0].InstallPath := GameDir;
  Entries[0].RealPath := ResolveRealPathSafe(GameDir);
  Entries[0].CustomEnabled := False;
  AssertTrue(WriteGamesIndex(GetGamesIndexPath, Entries));

  // 1. Default global output_folder -> redirected to logs/MangoRedirectGame
  PrepareUnifiedBgmod('', ['fps', 'output_folder=' + DataRoot + 'logs/global']);
  RunBgmodAt(DataRoot + 'bgmod/bgmod', Script, OutFile, []);
  DeployedMango := GameDir + '/MangoHud.conf';
  AssertTrue('MangoHud.conf deployed to GameDir', FileExists(DeployedMango));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(DeployedMango);
    AssertTrue('output_folder redirected to game log dir',
      Pos('output_folder=' + DataRoot + 'logs/MangoRedirectGame', Lines.Text) > 0);
  finally
    Lines.Free;
  end;

  // 2. Custom user output_folder -> preserved verbatim
  PrepareUnifiedBgmod('', ['fps', 'output_folder=/tmp/my_custom_mango_logs']);
  RunBgmodAt(DataRoot + 'bgmod/bgmod', Script, OutFile, []);
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(DeployedMango);
    AssertTrue('Custom output_folder preserved',
      Pos('output_folder=/tmp/my_custom_mango_logs', Lines.Text) > 0);
  finally
    Lines.Free;
  end;
end;

procedure TBgmodUnifiedLauncherTests.TestGlobalModeCreatesIsolatedBackups;
var
  Entries: TGameIndexArray;
  GameDir, OutFile, Script, GlobalConf, BackupFile: string;
  Proc: TProcess;
begin
  PrepareUnifiedBgmod('', []);
  GameDir := IsolatedHome + '/ul_games/BackupGlobalGame';
  OutFile := IsolatedHome + '/ul_backup_out.txt';
  Script := CreateGameScript(GameDir, OutFile);

  // Create a Windows .exe marker and a native dxgi.dll in GameDir; enable OptiScaler in global bgmod.conf
  WriteTextFile(GameDir + '/game.exe', ['dummy-exe']);
  WriteTextFile(GameDir + '/dxgi.dll', ['native-dxgi-content']);
  GlobalConf := GameConfigRoot + 'global/bgmod.conf';
  WriteTextFile(GlobalConf, [
    '[Config]',
    'SHOW_LAUNCH_SPLASH=0',
    'GOVERLAY_OPTISCALER=1',
    'DLL=dxgi.dll'
  ]);
  WriteTextFile(DataRoot + 'optiscaler-stable/OptiScaler.dll', ['optiscaler-proxy']);

  SetLength(Entries, 1);
  Entries[0] := Default(TGameIndexEntry);
  Entries[0].GameKey := 'BackupGlobalGame';
  Entries[0].DisplayName := 'BackupGlobalGame';
  Entries[0].Source := 'local';
  Entries[0].InstallPath := GameDir;
  Entries[0].RealPath := ResolveRealPathSafe(GameDir);
  Entries[0].CustomEnabled := False;
  AssertTrue(WriteGamesIndex(GetGamesIndexPath, Entries));

  // Pass game.exe as second arg so bgmod treats it as a Windows game while executing game.sh
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := DataRoot + 'bgmod/bgmod';
    Proc.Parameters.Add(Script);
    Proc.Parameters.Add(GameDir + '/game.exe');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    AssertEquals('bgmod exits 0', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;
  BackupFile := DataRoot + 'backups/BackupGlobalGame/dxgi.dll';
  AssertTrue('Original DLL backed up to isolated backups/<GameKey>/ even in Global mode',
    FileExists(BackupFile));
end;

procedure TBgmodUnifiedLauncherTests.TestRuntimeProfileZeroOptOutAndLegacyExplicitPath;
var
  Entries: TGameIndexArray;
  GameDir, OutFile, Script, OutText, LegacyDir: string;
  Proc: TProcess;
begin
  PrepareUnifiedBgmod('0', []);
  GameDir := IsolatedHome + '/ul_games/OptOutGame';
  OutFile := IsolatedHome + '/ul_optout_out.txt';
  Script := CreateGameScript(GameDir, OutFile);

  SetLength(Entries, 1);
  Entries[0] := Default(TGameIndexEntry);
  Entries[0].GameKey := 'UL OptOut Game';
  Entries[0].DisplayName := 'UL OptOut Game';
  Entries[0].Source := 'local';
  Entries[0].InstallPath := GameDir;
  Entries[0].RealPath := ResolveRealPathSafe(GameDir);
  Entries[0].CustomEnabled := True;
  AssertTrue(WriteGamesIndex(GetGamesIndexPath, Entries));
  PrepareCustomProfile('UL OptOut Game', GameDir, '', True);

  // 1. RUNTIME_PROFILE=0 keeps global config
  OutText := RunBgmodAt(DataRoot + 'bgmod/bgmod', Script, OutFile, []);
  AssertTrue('RUNTIME_PROFILE=0 keeps global config', Pos(GameDir + '/MangoHud.conf', OutText) = 1);

  // 2. Explicit legacy per-game bgmod copy still uses its own profile
  LegacyDir := GameConfigRoot + 'UL OptOut Game/';
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindTestHelperExecutable('cp');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add(GetBgmodBinaryPath);
    Proc.Parameters.Add(LegacyDir + 'bgmod');
    Proc.Options := [poWaitOnExit];
    Proc.Execute;
    fpChmod(PChar(LegacyDir + 'bgmod'), &755);
  finally
    Proc.Free;
  end;
  OutText := RunBgmodAt(LegacyDir + 'bgmod', Script, OutFile, []);
  AssertTrue('Legacy per-game bgmod copy uses its own profile',
    Pos(UL_GAME_MARKER_PREFIX + 'UL OptOut Game', OutText) = 1);
end;

procedure TBgmodUnifiedLauncherTests.TestConfigAppliedWrappersAndArgs;
var
  GameDir, OutFile, Script, OutText, GlobalConf: string;
begin
  PrepareUnifiedBgmod('', []);
  GameDir := IsolatedHome + '/ul_games/ArgsWrapperGame';
  OutFile := IsolatedHome + '/ul_args_out.txt';
  Script := CreateGameScript(GameDir, OutFile);

  GlobalConf := GameConfigRoot + 'global/bgmod.conf';
  WriteTextFile(GlobalConf, [
    '[Config]',
    'SHOW_LAUNCH_SPLASH=0',
    'winedetectionenable=0'
  ]);

  OutText := RunBgmodAt(DataRoot + 'bgmod/bgmod', Script, OutFile, []);
  AssertTrue('winedetectionenable=0 injects /WineDetectionEnabled:False without CLI suffix',
    Pos('/WineDetectionEnabled:False', OutText) > 0);
end;

procedure TBgmodUnifiedLauncherTests.TestSteamShortcutAppIdAndExeSubdirFallback;
var
  ExeDir, UnscannedDir, OutFile, Script, UnscannedScript, OutText, LogPath: string;
  Entries: TGameIndexArray;
  Proc: TProcess;
  GameId64: QWord;
  Lines: TStringList;
begin
  PrepareUnifiedBgmod('', []);
  ExeDir := IsolatedHome + '/Games/Freelancer HD Edition/EXE';
  OutFile := IsolatedHome + '/ul_shortcut_out.txt';
  Script := CreateGameScript(ExeDir, OutFile);

  SetLength(Entries, 1);
  Entries[0] := Default(TGameIndexEntry);
  Entries[0].GameKey := 'Freelancer HD';
  Entries[0].DisplayName := 'Freelancer HD';
  Entries[0].Source := 'steam-shortcut';
  Entries[0].LauncherId := '2624475506';
  Entries[0].InstallPath := ExeDir;
  Entries[0].RealPath := ResolveRealPathSafe(ExeDir);
  AssertTrue(WriteGamesIndex(GetGamesIndexPath, Entries));

  // 1. Match via AppId=2624475506 CLI arg even when SteamAppId=0
  if FileExists(OutFile) then DeleteFile(OutFile);
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := DataRoot + 'bgmod/bgmod';
    Proc.Parameters.Add('SteamLaunch');
    Proc.Parameters.Add('AppId=2624475506');
    Proc.Parameters.Add('--');
    Proc.Parameters.Add(Script);
    Proc.Options := [poWaitOnExit];
    Proc.Environment.Add('HOME=' + IsolatedHome);
    Proc.Environment.Add('XDG_DATA_HOME=' + IsolatedHome + '/.local/share');
    Proc.Environment.Add('XDG_CONFIG_HOME=' + IsolatedHome + '/.config');
    Proc.Environment.Add('SteamAppId=0');
    Proc.Execute;
  finally
    Proc.Free;
  end;
  LogPath := DataRoot + 'logs/Freelancer HD/bgmod.log';
  AssertTrue('Shortcut AppId= arg resolves to Freelancer HD log', FileExists(LogPath));
  DeleteFile(LogPath);

  // 2. Match via 64-bit SteamGameId encoding 2624475506
  GameId64 := (QWord(2624475506) shl 32) or QWord($02000000);
  OutText := RunBgmodAt(DataRoot + 'bgmod/bgmod', Script, OutFile,
    ['SteamAppId=0', 'SteamGameId=' + UIntToStr(GameId64)]);
  AssertTrue('64-bit SteamGameId resolves to Freelancer HD log', FileExists(LogPath));

  // 3. Unscanned game inside .../EXE/ falls back to parent game folder, not EXE
  UnscannedDir := IsolatedHome + '/Games/Other Old Game/EXE';
  UnscannedScript := CreateGameScript(UnscannedDir, OutFile);
  RunBgmodAt(DataRoot + 'bgmod/bgmod', UnscannedScript, OutFile, []);
  AssertTrue('Unscanned .../EXE/ resolves to Other Old Game log',
    FileExists(DataRoot + 'logs/Other Old Game/bgmod.log'));
  AssertFalse('Unscanned .../EXE/ does not create logs/EXE/bgmod.log',
    FileExists(DataRoot + 'logs/EXE/bgmod.log'));
end;

procedure TBgmodUnifiedLauncherTests.TestShortcutAppIdOverridesSteamAppIdEnv;
var
  ExeDir, OutFile, Script, ReaperScript, ShortcutLogPath, BaseLogPath, OutText: string;
  Entries: TGameIndexArray;
  Proc: TProcess;
  GameId64: QWord;
  Lines: TStringList;
begin
  PrepareUnifiedBgmod('', []);
  ExeDir := IsolatedHome + '/Games/Renegade Redux';
  OutFile := IsolatedHome + '/ul_shortcut_override_out.txt';
  Script := CreateGameScript(ExeDir, OutFile);
  ReaperScript := IsolatedHome + '/fake_reaper.sh';
  WriteTextFile(ReaperScript, ['#!' + FindTestHelperExecutable('sh'),
    'while [ "$#" -gt 0 ] && [ "$1" != "--" ]; do shift; done',
    'if [ "$1" = "--" ]; then shift; fi',
    'exec "$@"']);
  fpChmod(PChar(ReaperScript), &755);

  PrepareCustomProfile('Shortcut Mod', ExeDir, '', True);

  SetLength(Entries, 2);
  Entries[0] := Default(TGameIndexEntry);
  Entries[0].GameKey := 'Base Steam Game';
  Entries[0].DisplayName := 'Base Steam Game';
  Entries[0].Source := 'steam';
  Entries[0].LauncherId := '2229890';
  Entries[0].InstallPath := IsolatedHome + '/Steam/steamapps/common/BaseGame';
  Entries[0].RealPath := Entries[0].InstallPath;

  Entries[1] := Default(TGameIndexEntry);
  Entries[1].GameKey := 'Shortcut Mod';
  Entries[1].DisplayName := 'Shortcut Mod';
  Entries[1].Source := 'steam-shortcut';
  Entries[1].LauncherId := '3434833610';
  Entries[1].InstallPath := ExeDir;
  Entries[1].RealPath := ResolveRealPathSafe(ExeDir);
  AssertTrue(WriteGamesIndex(GetGamesIndexPath, Entries));

  ShortcutLogPath := DataRoot + 'logs/Shortcut Mod/bgmod.log';
  BaseLogPath := DataRoot + 'logs/Base Steam Game/bgmod.log';

  // 1. CLI reaper SteamLaunch AppId= beats SteamAppId and STEAM_COMPAT_APP_ID env vars
  if FileExists(OutFile) then DeleteFile(OutFile);
  if FileExists(ShortcutLogPath) then DeleteFile(ShortcutLogPath);
  if FileExists(BaseLogPath) then DeleteFile(BaseLogPath);
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := DataRoot + 'bgmod/bgmod';
    Proc.Parameters.Add(ReaperScript);
    Proc.Parameters.Add('SteamLaunch');
    Proc.Parameters.Add('AppId=3434833610');
    Proc.Parameters.Add('--');
    Proc.Parameters.Add(Script);
    Proc.Options := [poWaitOnExit];
    Proc.Environment.Add('HOME=' + IsolatedHome);
    Proc.Environment.Add('XDG_DATA_HOME=' + IsolatedHome + '/.local/share');
    Proc.Environment.Add('XDG_CONFIG_HOME=' + IsolatedHome + '/.config');
    Proc.Environment.Add('SteamAppId=2229890');
    Proc.Environment.Add('STEAM_COMPAT_APP_ID=2229890');
    Proc.Execute;
    AssertEquals('bgmod should exit 0 for shortcut AppId= override', 0, Proc.ExitStatus);
  finally
    Proc.Free;
  end;
  AssertTrue('game script should write output file', FileExists(OutFile));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(OutFile);
    OutText := Trim(Lines.Text);
    AssertTrue('Custom shortcut profile env should be applied via AppId= arg',
      Pos(UL_GAME_MARKER_PREFIX + 'Shortcut Mod', OutText) = 1);
    AssertTrue('AppId= arg resolves to Shortcut Mod log', FileExists(ShortcutLogPath));
    AssertFalse('Base Steam Game log must not be created when AppId= identifies shortcut',
      FileExists(BaseLogPath));
    Lines.LoadFromFile(ShortcutLogPath);
    AssertTrue('Log records AppId=3434833610 as match source',
      Pos('AppId=3434833610', Lines.Text) > 0);
    AssertTrue('Log records raw Steam identity candidates',
      Pos('Steam identity candidates:', Lines.Text) > 0);
  finally
    Lines.Free;
  end;

  // 2. 64-bit shortcut SteamGameId beats SteamAppId and STEAM_COMPAT_APP_ID when AppId= arg is absent
  if FileExists(ShortcutLogPath) then DeleteFile(ShortcutLogPath);
  if FileExists(BaseLogPath) then DeleteFile(BaseLogPath);
  GameId64 := (QWord(3434833610) shl 32) or QWord($02000000);
  OutText := RunBgmodAt(DataRoot + 'bgmod/bgmod', Script, OutFile,
    ['SteamAppId=2229890', 'STEAM_COMPAT_APP_ID=2229890', 'SteamGameId=' + UIntToStr(GameId64)]);
  AssertTrue('Custom shortcut profile env should be applied via 64-bit SteamGameId',
    Pos(UL_GAME_MARKER_PREFIX + 'Shortcut Mod', OutText) = 1);
  AssertTrue('64-bit SteamGameId resolves to Shortcut Mod log', FileExists(ShortcutLogPath));
  AssertFalse('Base Steam Game log must not be created when shortcut SteamGameId is present',
    FileExists(BaseLogPath));

  // 3. Regular Steam game still resolves via SteamAppId when no shortcut ID is present
  if FileExists(ShortcutLogPath) then DeleteFile(ShortcutLogPath);
  if FileExists(BaseLogPath) then DeleteFile(BaseLogPath);
  OutText := RunBgmodAt(DataRoot + 'bgmod/bgmod', Script, OutFile,
    ['SteamAppId=2229890']);
  AssertTrue('Base Steam Game log should be created when only SteamAppId is set',
    FileExists(BaseLogPath));
  AssertEquals('Shortcut custom profile env should not be applied for base Steam game',
    0, Pos(UL_GAME_MARKER_PREFIX + 'Shortcut Mod', OutText));
end;

procedure TBgmodUnifiedLauncherTests.TestSystemFolderCandidatesIgnoredInPathMatch;
var
  Entries: TGameIndexArray;
  GameDir, OutFile, Script, OutText: string;
begin
  PrepareUnifiedBgmod('', []);
  GameDir := IsolatedHome + '/ul_games/SystemFolderPathGame';
  OutFile := IsolatedHome + '/ul_sysfolder_out.txt';
  Script := CreateGameScript(GameDir, OutFile);

  // A stale launcher shortcut indexed /tmp as the install path. Even though
  // the game lives below /tmp, that entry must not claim it.
  SetLength(Entries, 1);
  Entries[0] := Default(TGameIndexEntry);
  Entries[0].GameKey := 'UL System Root';
  Entries[0].DisplayName := 'UL System Root';
  Entries[0].Source := 'local';
  Entries[0].InstallPath := '/tmp';
  Entries[0].RealPath := ResolveRealPathSafe('/tmp');
  Entries[0].CustomEnabled := True;
  AssertTrue(WriteGamesIndex(GetGamesIndexPath, Entries));

  OutText := RunBgmodAt(DataRoot + 'bgmod/bgmod', Script, OutFile, []);
  AssertFalse('System-folder entry must not select a profile',
    Pos(UL_GAME_MARKER_PREFIX + 'UL System Root', OutText) = 1);
  AssertTrue('Unmatched path falls back to the game folder name',
    FileExists(DataRoot + 'logs/SystemFolderPathGame/bgmod.log'));
  AssertFalse('System-folder entry did not claim the game',
    FileExists(DataRoot + 'logs/UL System Root/bgmod.log'));

  // A normal directory entry for the same launch still matches.
  SetLength(Entries, 2);
  Entries[0] := Default(TGameIndexEntry);
  Entries[0].GameKey := 'UL System Root';
  Entries[0].DisplayName := 'UL System Root';
  Entries[0].Source := 'local';
  Entries[0].InstallPath := '/tmp';
  Entries[0].RealPath := ResolveRealPathSafe('/tmp');
  Entries[0].CustomEnabled := True;

  Entries[1] := Default(TGameIndexEntry);
  Entries[1].GameKey := 'UL SystemPathGame';
  Entries[1].DisplayName := 'UL SystemPathGame';
  Entries[1].Source := 'local';
  Entries[1].InstallPath := GameDir;
  Entries[1].RealPath := ResolveRealPathSafe(GameDir);
  Entries[1].CustomEnabled := True;
  AssertTrue(WriteGamesIndex(GetGamesIndexPath, Entries));
  PrepareCustomProfile('UL SystemPathGame', GameDir, '', True);

  OutText := RunBgmodAt(DataRoot + 'bgmod/bgmod', Script, OutFile, []);
  AssertTrue('Normal directory entry still matched',
    Pos(UL_GAME_MARKER_PREFIX + 'UL SystemPathGame', OutText) = 1);
end;

function TzFixtureDir: string;
var
  Candidates: array[0..2] of string;
  Index: Integer;
begin
  Candidates[0] := IncludeTrailingPathDelimiter(GetCurrentDir) + 'tests/logic/fixtures/tz/';
  Candidates[1] := IncludeTrailingPathDelimiter(ExtractFileDir(ExpandFileName(ParamStr(0)))) + 'fixtures/tz/';
  Candidates[2] := IncludeTrailingPathDelimiter(GetCurrentDir) + 'fixtures/tz/';
  for Index := 0 to High(Candidates) do
    if DirectoryExists(Candidates[Index]) then
      Exit(Candidates[Index]);
  raise Exception.Create('tzguard fixtures directory not found');
end;

function TzFixture(const AName: string): string;
begin
  Result := TzFixtureDir + AName;
end;

function TzTestDir: string;
begin
  Result := IncludeTrailingPathDelimiter(IsolatedHome) + 'tzguard_tests/';
  ForceDirectories(Result);
end;

procedure TzWriteText(const APath, AText: string);
var
  Output: TextFile;
begin
  AssignFile(Output, APath);
  Rewrite(Output);
  Write(Output, AText);
  CloseFile(Output);
end;

procedure TTzGuardTests.TestResolveTzAbsolute;
var
  Env: TTzProbeEnv;
  Path, Origin: string;
begin
  Env := TzDefaultProbeEnv;
  Env.HasTz := True;
  Env.TzValue := ':/tmp/tzguard-zone';
  AssertTrue('absolute TZ path resolves', TzResolveSource(Env, Path, Origin));
  AssertEquals('/tmp/tzguard-zone', Path);
  AssertEquals('TZ', Origin);
end;

procedure TTzGuardTests.TestResolveTzRelative;
var
  Env: TTzProbeEnv;
  Path, Origin: string;
begin
  Env := TzDefaultProbeEnv;
  Env.HasTz := True;
  Env.TzValue := ':Europe/Moscow';
  Env.ZoneInfoDir := '/usr/share/zoneinfo';
  AssertTrue('relative TZ name resolves', TzResolveSource(Env, Path, Origin));
  AssertEquals('/usr/share/zoneinfo/Europe/Moscow', Path);
  AssertEquals('TZ', Origin);
end;

procedure TTzGuardTests.TestResolveIgnoresNonColonTz;
var
  Env: TTzProbeEnv;
  Path, Origin: string;
  Dir, ZoneFile: string;
begin
  Dir := TzTestDir;
  ZoneFile := Dir + 'timezone';
  TzWriteText(ZoneFile, 'Europe/Moscow' + #10);

  Env := TzDefaultProbeEnv;
  Env.HasTz := True;
  Env.TzValue := 'UTC0';                 // POSIX rule string, not a file name
  Env.EtcTimezonePath := ZoneFile;
  Env.EtcLocaltimePath := '';
  Env.AltLocaltimePath := '';
  Env.ZoneInfoDir := '/usr/share/zoneinfo';

  AssertTrue('non-colon TZ is ignored', TzResolveSource(Env, Path, Origin));
  AssertEquals('/usr/share/zoneinfo/Europe/Moscow', Path);
  AssertEquals(ZoneFile, Origin);
end;

procedure TTzGuardTests.TestResolveEtcTimezoneName;
var
  Env: TTzProbeEnv;
  Path, Origin, ZoneFile: string;
begin
  ZoneFile := TzTestDir + 'timezone-name';
  TzWriteText(ZoneFile, 'America/New_York' + #10);

  Env := TzDefaultProbeEnv;
  Env.EtcTimezonePath := ZoneFile;
  Env.EtcLocaltimePath := '';
  Env.AltLocaltimePath := '';
  Env.ZoneInfoDir := '/usr/share/zoneinfo';

  AssertTrue('zone name from /etc/timezone resolves', TzResolveSource(Env, Path, Origin));
  AssertEquals('/usr/share/zoneinfo/America/New_York', Path);
  AssertEquals(ZoneFile, Origin);
end;

procedure TTzGuardTests.TestResolveEtcTimezoneAbsolutePath;
var
  Env: TTzProbeEnv;
  Path, Origin, ZoneFile: string;
begin
  ZoneFile := TzTestDir + 'timezone-absolute';
  TzWriteText(ZoneFile, '/tmp/custom-zone' + #10);

  Env := TzDefaultProbeEnv;
  Env.EtcTimezonePath := ZoneFile;
  Env.EtcLocaltimePath := '';
  Env.AltLocaltimePath := '';

  AssertTrue('absolute zone path resolves', TzResolveSource(Env, Path, Origin));
  AssertEquals('/tmp/custom-zone', Path);
end;

procedure TTzGuardTests.TestResolveSkipsEtcTimezoneDirectory;
var
  Env: TTzProbeEnv;
  Path, Origin, Dir, Target, Link: string;
  LinkOk: Boolean;
begin
  Dir := TzTestDir;
  Target := Dir + 'localtime-target';
  Link := Dir + 'localtime-link';
  ForceDirectories(Dir + 'timezone-dir');
  TzWriteText(Target, 'not used');
  if FileExists(Link) then
    DeleteFile(Link);
  LinkOk := fpSymlink(PChar(Target), PChar(Link)) = 0;
  AssertTrue('symlink created', LinkOk);

  Env := TzDefaultProbeEnv;
  Env.EtcTimezonePath := Dir + 'timezone-dir';   // directory, as on some distros
  Env.EtcLocaltimePath := Link;
  Env.AltLocaltimePath := '';

  AssertTrue('/etc/timezone directory falls through', TzResolveSource(Env, Path, Origin));
  AssertEquals(Target, Path);
  AssertEquals(Link, Origin);
end;

procedure TTzGuardTests.TestResolveLocaltimeSymlink;
var
  Env: TTzProbeEnv;
  Path, Origin, Dir, Target, Link: string;
  LinkOk: Boolean;
begin
  Dir := TzTestDir;
  Target := Dir + 'zone-target';
  Link := Dir + 'localtime-only-link';
  ForceDirectories(Dir);
  TzWriteText(Target, 'not used');
  if FileExists(Link) then
    DeleteFile(Link);
  LinkOk := fpSymlink(PChar(Target), PChar(Link)) = 0;
  AssertTrue('symlink created', LinkOk);

  Env := TzDefaultProbeEnv;
  Env.EtcTimezonePath := '';
  Env.EtcLocaltimePath := Link;
  Env.AltLocaltimePath := '';

  AssertTrue('/etc/localtime resolves', TzResolveSource(Env, Path, Origin));
  AssertEquals(Target, Path);
  AssertEquals(Link, Origin);
end;

procedure TTzGuardTests.TestValidateAcceptsValidMsk;
var
  Reason: string;
  Ok: Boolean;
begin
  Ok := TzValidateFile(TzFixture('valid_msk.tzif'), Reason);
  AssertTrue('valid Europe/Moscow-style TZif accepted: ' + Reason, Ok);
end;

procedure TTzGuardTests.TestValidateAcceptsValidUtc;
var
  Reason: string;
  Ok: Boolean;
begin
  Ok := TzValidateFile(TzFixture('valid_utc.tzif'), Reason);
  AssertTrue('valid UTC TZif accepted: ' + Reason, Ok);
end;

procedure TTzGuardTests.TestValidateRejectsBadMagic;
var
  Reason: string;
begin
  AssertFalse('bad magic rejected', TzValidateFile(TzFixture('bad_magic.txt'), Reason));
  AssertTrue('reason mentions magic: ' + Reason, Pos('magic', Reason) > 0);
end;

procedure TTzGuardTests.TestValidateRejectsTruncated;
var
  Reason: string;
begin
  AssertFalse('truncated block rejected', TzValidateFile(TzFixture('truncated.tzif'), Reason));
  AssertTrue('reason mentions truncation: ' + Reason, Pos('truncated', Reason) > 0);
end;

procedure TTzGuardTests.TestValidateRejectsIsdst2;
var
  Reason: string;
begin
  AssertFalse('isdst 2 rejected', TzValidateFile(TzFixture('isdst_2.tzif'), Reason));
  AssertTrue('reason mentions isdst: ' + Reason, Pos('isdst', Reason) > 0);
end;

procedure TTzGuardTests.TestValidateRejectsIsdst200;
var
  Reason: string;
begin
  AssertFalse('isdst 200 rejected', TzValidateFile(TzFixture('isdst_200.tzif'), Reason));
  AssertTrue('reason mentions isdst: ' + Reason, Pos('isdst', Reason) > 0);
end;

procedure TTzGuardTests.TestValidateRejectsDirectory;
var
  Reason: string;
  Dir: string;
begin
  Dir := TzTestDir + 'validate-dir';
  ForceDirectories(Dir);
  AssertFalse('directory rejected', TzValidateFile(Dir, Reason));
  AssertTrue('reason mentions regular file: ' + Reason, Pos('regular file', Reason) > 0);
end;

procedure TTzGuardTests.TestFallbackPrefersValidCandidate;
var
  Candidates: TTzStringArray;
  Path, Reason: string;
begin
  SetLength(Candidates, 2);
  Candidates[0] := '/nonexistent/tzguard-utc';
  Candidates[1] := TzFixture('valid_msk.tzif');
  AssertTrue('fallback finds a valid candidate',
    TzSelectFallback(Candidates, TzTestDir + 'unused.tzif', Path, Reason));
  AssertEquals(TzFixture('valid_msk.tzif'), Path);
end;

procedure TTzGuardTests.TestFallbackWritesEmbeddedUtc;
var
  Candidates: TTzStringArray;
  Path, Reason, TempPath: string;
begin
  SetLength(Candidates, 1);
  Candidates[0] := '/nonexistent/tzguard-utc';
  TempPath := TzTestDir + 'embedded-utc.tzif';
  if FileExists(TempPath) then
    DeleteFile(TempPath);

  AssertTrue('fallback writes the embedded UTC file',
    TzSelectFallback(Candidates, TempPath, Path, Reason));
  AssertEquals(TempPath, Path);
  AssertTrue('embedded fallback validates', TzValidateFile(Path, Reason));
  AssertTrue('embedded TZif is 51 bytes: ' + IntToStr(FileSize(TempPath)),
    FileSize(TempPath) = 51);
end;

procedure TTzGuardTests.TestFallbackSafeSkipWhenUnwritable;
var
  Candidates: TTzStringArray;
  Path, Reason: string;
begin
  SetLength(Candidates, 1);
  Candidates[0] := '/nonexistent/tzguard-utc';
  AssertTrue('fallback still succeeds',
    TzSelectFallback(Candidates, '/nonexistent-tzguard-dir/embedded.tzif', Path, Reason));
  AssertEquals(TzSafeSkipPath, Path);
  AssertTrue('reason mentions safe skip: ' + Reason, Pos('safe skip', Reason) > 0);
end;

procedure TGamepadInputTests.TestNormalizeStickAxisDeadzoneAndClamp;
begin
  AssertEquals('Center is 0', 0.0, NormalizeStickAxis(0), 0.001);
  AssertEquals('Inside deadzone is 0', 0.0, NormalizeStickAxis(8000), 0.001);
  AssertEquals('Negative deadzone is 0', 0.0, NormalizeStickAxis(-7999), 0.001);
  AssertEquals('Max positive is 1.0', 1.0, NormalizeStickAxis(32767), 0.001);
  AssertEquals('Max negative is -1.0', -1.0, NormalizeStickAxis(-32768), 0.001);
  AssertTrue('Mid-range positive > 0 and < 1', (NormalizeStickAxis(20383) > 0.4) and (NormalizeStickAxis(20383) < 0.6));
end;

procedure TGamepadInputTests.TestUpdateDirectionRepeatTiming;
var
  HeldDir: TGamepadAction;
  HeldSince, LastRepeat: QWord;
begin
  HeldDir := gaNone;
  HeldSince := 0;
  LastRepeat := 0;

  AssertEquals('Initial press fires immediately', Ord(gaDown),
    Ord(UpdateDirectionRepeat(gaDown, 1000, HeldDir, HeldSince, LastRepeat)));
  AssertEquals('Held before initial delay suppressed', Ord(gaNone),
    Ord(UpdateDirectionRepeat(gaDown, 1200, HeldDir, HeldSince, LastRepeat)));
  AssertEquals('Repeat fires at 350ms', Ord(gaDown),
    Ord(UpdateDirectionRepeat(gaDown, 1350, HeldDir, HeldSince, LastRepeat)));
  AssertEquals('Suppressed before 110ms interval', Ord(gaNone),
    Ord(UpdateDirectionRepeat(gaDown, 1410, HeldDir, HeldSince, LastRepeat)));
  AssertEquals('Repeat fires at +110ms', Ord(gaDown),
    Ord(UpdateDirectionRepeat(gaDown, 1460, HeldDir, HeldSince, LastRepeat)));
  AssertEquals('Direction change fires immediately', Ord(gaRight),
    Ord(UpdateDirectionRepeat(gaRight, 1470, HeldDir, HeldSince, LastRepeat)));
  AssertEquals('Release resets held dir', Ord(gaNone),
    Ord(UpdateDirectionRepeat(gaNone, 1480, HeldDir, HeldSince, LastRepeat)));
  AssertEquals('HeldDir reset to gaNone', Ord(gaNone), Ord(HeldDir));
end;

procedure TGamepadInputTests.TestApplyJsEventToState;
var
  Ev: TJsEvent;
  St: TGamepadState;
begin
  FillChar(St, SizeOf(St), 0);
  Ev.Time := 1;
  Ev.EventType := $81; // init + button
  Ev.Number := 0; // A
  Ev.Value := 1;
  ApplyJsEventToState(Ev, St);
  AssertTrue('gbA pressed with init flag', gbA in St.Buttons);

  Ev.EventType := 1;
  Ev.Number := 4; // LB
  Ev.Value := 1;
  ApplyJsEventToState(Ev, St);
  AssertTrue('gbLB pressed', gbLB in St.Buttons);

  Ev.EventType := 2; // axis
  Ev.Number := 6; // D-pad X
  Ev.Value := -32767;
  ApplyJsEventToState(Ev, St);
  AssertTrue('gbDpadLeft pressed', gbDpadLeft in St.Buttons);

  Ev.Value := 0;
  ApplyJsEventToState(Ev, St);
  AssertFalse('gbDpadLeft released', gbDpadLeft in St.Buttons);
end;

procedure TGamepadInputTests.TestJsRestPositionAtRail;
var
  St: TGamepadState;
begin
  FillChar(St, SizeOf(St), 0);
  AssertFalse('Centered sticks accepted', JsRestPositionAtRail(St));

  // Issue #521: ASRock LED Controller rests every axis at -32767
  St.RightX := -32767;
  AssertTrue('RightX at negative rail rejected', JsRestPositionAtRail(St));
  St.RightX := 0;

  St.LeftY := 32767;
  AssertTrue('LeftY at positive rail rejected', JsRestPositionAtRail(St));
  St.LeftY := 0;

  St.LeftX := 30000;
  AssertTrue('LeftX at threshold rejected', JsRestPositionAtRail(St));
  St.LeftX := 29999;
  AssertFalse('LeftX below threshold accepted', JsRestPositionAtRail(St));
  St.LeftX := 0;

  St.RightY := 12000;
  AssertFalse('Mild drift accepted', JsRestPositionAtRail(St));
  St.RightY := 0;

  // Triggers are not consumed as sticks and may rest at extremes on real pads
  St.LeftTrigger := -32768;
  St.RightTrigger := 32767;
  AssertFalse('Trigger extremes alone accepted', JsRestPositionAtRail(St));
end;

procedure TGamepadInputTests.TestEvdevLooksLikeGamepad;
var
  KeyBits: array[0..95] of Byte;
  AbsBits: array[0..7] of Byte;
  i: Integer;
begin
  // Real pad via evdev: BTN_SOUTH ($130 -> byte 38 bit 0) + ABS_X/ABS_Y
  FillChar(KeyBits, SizeOf(KeyBits), 0);
  FillChar(AbsBits, SizeOf(AbsBits), 0);
  KeyBits[38] := 1;
  AbsBits[0] := 1 or 2;
  AssertTrue('Pad with BTN_SOUTH and ABS_X/Y accepted', EvdevLooksLikeGamepad(KeyBits, AbsBits));

  // D-pad/hat-only pad: BTN_SOUTH + ABS_HAT0X ($10) / ABS_HAT0Y ($11)
  FillChar(AbsBits, SizeOf(AbsBits), 0);
  AbsBits[2] := 1 or 2;
  AssertTrue('Hat-only pad accepted', EvdevLooksLikeGamepad(KeyBits, AbsBits));

  // No BTN_SOUTH: sticks alone do not qualify
  FillChar(KeyBits, SizeOf(KeyBits), 0);
  FillChar(AbsBits, SizeOf(AbsBits), 0);
  AbsBits[0] := 1 or 2;
  AssertFalse('Sticks without BTN_SOUTH rejected', EvdevLooksLikeGamepad(KeyBits, AbsBits));

  // Half a stick pair does not qualify
  KeyBits[38] := 1;
  FillChar(AbsBits, SizeOf(AbsBits), 0);
  AbsBits[0] := 1;
  AssertFalse('ABS_X alone rejected', EvdevLooksLikeGamepad(KeyBits, AbsBits));

  // #521 follow-up: RustDesk-style virtual keyboard advertises nearly every
  // key code (including BTN_SOUTH) but has no ABS axes
  FillChar(KeyBits, SizeOf(KeyBits), 0);
  FillChar(AbsBits, SizeOf(AbsBits), 0);
  for i := 0 to 11 do KeyBits[i] := $FF;
  KeyBits[38] := 1;
  AssertFalse('Virtual keyboard with BTN_SOUTH rejected', EvdevLooksLikeGamepad(KeyBits, AbsBits));

  // Same keyboard spoofing ABS axes: keyboard-key flood still rejects it
  AbsBits[0] := 1 or 2;
  AssertFalse('Keyboard flood with spoofed axes rejected', EvdevLooksLikeGamepad(KeyBits, AbsBits));

  // A few stray keyboard codes on a real pad stay below the limit
  // (KEY_ESC=1, KEY_Q=16, KEY_ENTER=28)
  FillChar(KeyBits, SizeOf(KeyBits), 0);
  KeyBits[38] := 1;
  KeyBits[0] := KeyBits[0] or 2;
  KeyBits[2] := KeyBits[2] or 1;
  KeyBits[3] := KeyBits[3] or 16;
  AssertTrue('Pad with few keyboard codes accepted', EvdevLooksLikeGamepad(KeyBits, AbsBits));

  // At the limit (codes 1..8) the device reads as a keyboard
  FillChar(KeyBits, SizeOf(KeyBits), 0);
  KeyBits[38] := 1;
  KeyBits[0] := $FE;
  KeyBits[1] := 1;
  AssertFalse('Keyboard codes at limit rejected', EvdevLooksLikeGamepad(KeyBits, AbsBits));
end;

procedure TGamepadInputTests.TestApplyEvdevEventToState;
var
  Ev: TEvdevInputEvent;
  St: TGamepadState;
begin
  FillChar(St, SizeOf(St), 0);
  Ev.TvSec := 0;
  Ev.TvUsec := 0;
  Ev.EvType := 1; // EV_KEY
  Ev.EvCode := $131; // BTN_EAST (B)
  Ev.EvValue := 1;
  ApplyEvdevEventToState(Ev, St);
  AssertTrue('BTN_EAST sets gbB', gbB in St.Buttons);

  Ev.EvType := 3; // EV_ABS
  Ev.EvCode := $11; // ABS_HAT0Y
  Ev.EvValue := 1;
  ApplyEvdevEventToState(Ev, St);
  AssertTrue('ABS_HAT0Y=1 sets gbDpadDown', gbDpadDown in St.Buttons);

  Ev.EvCode := $02; // ABS_Z (0..255 trigger)
  Ev.EvValue := 255;
  ApplyEvdevEventToState(Ev, St);
  AssertEquals('ABS_Z 255 scaled to 32767', 32767, St.LeftTrigger);
end;

procedure TGamepadInputTests.TestMissingSDL2GracefulFallback;
var
  Inp: TGamepadInput;
  Actions: TGamepadActionArray;
  RX, RY: Single;
begin
  Inp := TGamepadInput.Create(False);
  try
    AssertFalse('Missing SDL2 library returns False cleanly', Inp.LoadSDL2('libSDL2_nonexistent_test_999.so'));
    AssertEquals('BackendKind remains gbkNone', Ord(gbkNone), Ord(Inp.BackendKind));
    AssertFalse('Poll with probing disabled returns False cleanly', Inp.Poll(1000, Actions, RX, RY));
    AssertEquals('No actions emitted', 0, Length(Actions));
  finally
    Inp.Free;
  end;
end;

procedure TMangoHudNextLogicTests.TestGetMangoHudNextYamlPathRespectsXdgAndFallback;
begin
  AssertEquals('Uses XDG_CONFIG_HOME when set',
    '/tmp/custom-xdg-cfg/MangoHud/MangoHud.yml',
    TConfigManager.ResolveMangoHudNextYamlPath('/tmp/custom-xdg-cfg', '/home/tester'));

  AssertEquals('Falls back to ~/.config/MangoHud/MangoHud.yml when XDG_CONFIG_HOME empty',
    '/home/tester/.config/MangoHud/MangoHud.yml',
    TConfigManager.ResolveMangoHudNextYamlPath('', '/home/tester'));

  AssertTrue('GetMangoHudNextYamlPath ends with /MangoHud/MangoHud.yml',
    Pos('/MangoHud/MangoHud.yml', TConfigManager.GetMangoHudNextYamlPath) > 0);
end;

procedure TMangoHudNextLogicTests.TestGetMangoHudEngineAutoDetectAndPersistence;
var
  TmpDir, CfgA, CfgB: string;
begin
  TmpDir := IncludeTrailingPathDelimiter(GetTempDir(False)) + 'mhnext_engine_' + IntToStr(Random(100000));
  ForceDirectories(TmpDir);
  try
    CfgA := IncludeTrailingPathDelimiter(TmpDir) + 'goverlay_a.conf';
    CfgB := IncludeTrailingPathDelimiter(TmpDir) + 'goverlay_b.conf';

    AssertFalse('Fresh config has no saved engine', TConfigManager.HasSavedMangoHudEngine(CfgA));
    AssertTrue('First run with Next available auto-detects mheNext',
      TConfigManager.GetMangoHudEngine(True, CfgA) = mheNext);
    AssertTrue('Auto-detected Next is persisted', TConfigManager.HasSavedMangoHudEngine(CfgA));
    AssertTrue('Persisted mheNext overrides ANextAvailable=False',
      TConfigManager.GetMangoHudEngine(False, CfgA) = mheNext);

    TConfigManager.SetMangoHudEngine(mheClassic, CfgA);
    AssertTrue('Explicitly saved mheClassic overrides ANextAvailable=True',
      TConfigManager.GetMangoHudEngine(True, CfgA) = mheClassic);

    AssertTrue('First run without Next available auto-detects mheClassic',
      TConfigManager.GetMangoHudEngine(False, CfgB) = mheClassic);
    AssertTrue('Auto-detected Classic is persisted', TConfigManager.HasSavedMangoHudEngine(CfgB));
  finally
    DeleteDirectory(TmpDir, False);
  end;
end;

procedure TMangoHudNextLogicTests.TestNextConfigStateRoundTripAndYamlGeneration;
var
  TmpDir, StateFile, YamlFile, YamlOut: string;
  Cfg, Loaded: TMangoHudNextConfig;
begin
  TmpDir := IncludeTrailingPathDelimiter(GetTempDir(False)) + 'mhnext_cfg_' + IntToStr(Random(100000));
  ForceDirectories(TmpDir);
  try
    StateFile := IncludeTrailingPathDelimiter(TmpDir) + 'mangohud-next.conf';
    YamlFile := IncludeTrailingPathDelimiter(TmpDir) + 'MangoHud.yml';

    Cfg := TMangoHudNextConfig.Create;
    Loaded := TMangoHudNextConfig.Create;
    try
      Cfg.FontSize := 28;
      Cfg.FpsLimit := 144.5;
      Cfg.OutputMode := 'layer';
      Cfg.CpuSensor := 'k10temp,temp1_input';
      Cfg.RememberFocus := True;
      Cfg.Blacklist.Clear;
      Cfg.BlacklistCustomized := True;
      Cfg.Blacklist.Add('vkcube');
      Cfg.Blacklist.Add('game.exe');
      Cfg.ShowRamUsed := True;
      Cfg.ShowRamTotal := True;
      Cfg.TrimBackground := True;
      Cfg.GpuLabel := 'RX 9070 XT';
      Cfg.CpuLabel := 'Ryzen 9';

      Cfg.SaveToFile(StateFile);
      Loaded.LoadFromFile(StateFile, YamlFile);

      AssertEquals('FontSize round-trip', 28, Loaded.FontSize);
      AssertEquals('OutputMode round-trip', 'layer', Loaded.OutputMode);
      AssertEquals('CpuSensor round-trip', 'k10temp,temp1_input', Loaded.CpuSensor);
      AssertTrue('RememberFocus round-trip', Loaded.RememberFocus);
      AssertEquals('Blacklist count round-trip', 2, Loaded.Blacklist.Count);
      AssertTrue('ShowRamTotal round-trip', Loaded.ShowRamTotal);
      AssertEquals('GpuLabel round-trip', 'RX 9070 XT', Loaded.GpuLabel);
      AssertEquals('CpuLabel round-trip', 'Ryzen 9', Loaded.CpuLabel);

      YamlOut := Loaded.GenerateYaml;
      AssertTrue('Contains options block', Pos('options:', YamlOut) > 0);
      AssertTrue('Uses dot decimal separator for fps_limit', Pos('fps_limit: 144.5', YamlOut) > 0);
      AssertTrue('Contains output: layer', Pos('output: layer', YamlOut) > 0);
      AssertTrue('Contains blacklist sequence', Pos('  blacklist:', YamlOut) > 0);
      AssertTrue('Contains formatted RAM cell', Pos('values: [[RAM, USED], [RAM, TOTAL]]', YamlOut) > 0);
      AssertTrue('Contains trim_background: true', Pos('trim_background: true', YamlOut) > 0);
      AssertTrue('Contains custom GpuLabel in YAML', Pos('RX 9070 XT', YamlOut) > 0);
      AssertTrue('Contains custom CpuLabel in YAML', Pos('Ryzen 9', YamlOut) > 0);

      AssertTrue('WriteYamlFile succeeds when CustomYaml=False', Loaded.WriteYamlFile(YamlFile));
      AssertTrue('MangoHud.yml exists', FileExists(YamlFile));
    finally
      Cfg.Free;
      Loaded.Free;
    end;
  finally
    DeleteDirectory(TmpDir, False);
  end;
end;

procedure TMangoHudNextLogicTests.TestNextConfigPresetsAndCustomYamlPreservation;
var
  TmpDir, StateFile, YamlFile, YamlOut, ManualText: string;
  Cfg: TMangoHudNextConfig;
  SL: TStringList;
begin
  TmpDir := IncludeTrailingPathDelimiter(GetTempDir(False)) + 'mhnext_presets_' + IntToStr(Random(100000));
  ForceDirectories(TmpDir);
  try
    StateFile := IncludeTrailingPathDelimiter(TmpDir) + 'mangohud-next.conf';
    YamlFile := IncludeTrailingPathDelimiter(TmpDir) + 'MangoHud.yml';

    Cfg := TMangoHudNextConfig.Create;
    SL := TStringList.Create;
    try
      // Pre-existing MangoHud.yml without state file sets CustomYaml=True
      ManualText := 'options:' + LineEnding + '  font_size: 32' + LineEnding;
      SL.Text := ManualText;
      SL.SaveToFile(YamlFile);

      Cfg.LoadFromFile(StateFile, YamlFile);
      AssertTrue('Existing MangoHud.yml without state enables CustomYaml', Cfg.CustomYaml);
      AssertFalse('DismissRaplPowerBanner defaults to False', Cfg.DismissRaplPowerBanner);
      Cfg.DismissRaplPowerBanner := True;
      Cfg.SaveToFile(StateFile);
      Cfg.DismissRaplPowerBanner := False;
      Cfg.LoadFromFile(StateFile, YamlFile);
      AssertTrue('DismissRaplPowerBanner round-trips True', Cfg.DismissRaplPowerBanner);
      Cfg.DismissRaplPowerBanner := False;
      AssertFalse('WriteYamlFile skips overwriting when CustomYaml=True', Cfg.WriteYamlFile(YamlFile));

      SL.LoadFromFile(YamlFile);
      AssertTrue('Manual YAML content preserved', Pos('font_size: 32', SL.Text) > 0);

      // Multi-window preset preserves active ColorTheme
      Cfg.CustomYaml := False;
      Cfg.ApplyColorTheme(mncGoverlay);
      AssertEquals('Goverlay color theme sets Silver EngineColor', 'c0c0c0', Cfg.EngineColor);
      AssertEquals('Goverlay color theme sets Silver TextColor', 'c0c0c0', Cfg.TextColor);
      Cfg.ApplyPreset(mnpMultiWindow);
      AssertTrue('ApplyPreset preserves ActiveColorTheme', Cfg.ActiveColorTheme = mncGoverlay);
      AssertEquals('ApplyPreset preserves EngineColor from theme', 'c0c0c0', Cfg.EngineColor);

      Cfg.ApplyColorTheme(mncAfterburner);
      Cfg.SaveToFile(StateFile);
      Cfg.LoadFromFile(StateFile, YamlFile);
      AssertTrue('ColorTheme round-trip restores mncAfterburner', Cfg.ActiveColorTheme = mncAfterburner);
      AssertEquals('Afterburner EngineColor restored', 'ff00ff', Cfg.EngineColor);
      AssertEquals('Afterburner TextColor restored', 'ff00ff', Cfg.TextColor);

      YamlOut := Cfg.GenerateYaml;
      AssertTrue('MultiWindow emits second window position', Pos('position: [10, 160]', YamlOut) > 0);

      // All metrics disabled still emits valid non-empty rows fallback
      Cfg.ApplyPreset(mnpFpsOnly);
      Cfg.ShowEngineName := False;
      Cfg.ShowFps := False;
      Cfg.ShowFrametime := False;
      YamlOut := Cfg.GenerateYaml;
      AssertTrue('Empty metrics fallback row emitted', Pos('{text: "MangoHud Next"}', YamlOut) > 0);
    finally
      SL.Free;
      Cfg.Free;
    end;
  finally
    DeleteDirectory(TmpDir, False);
  end;
end;

procedure TMangoHudNextLogicTests.TestNextYamlWritePreservesInode;
var
  TmpDir, YamlFile: string;
  Cfg: TMangoHudNextConfig;
  Stat1, Stat2: stat;
  SL: TStringList;
begin
  TmpDir := IncludeTrailingPathDelimiter(GetTempDir(False)) + 'mhnext_inode_' + IntToStr(Random(100000));
  ForceDirectories(TmpDir);
  try
    YamlFile := IncludeTrailingPathDelimiter(TmpDir) + 'MangoHud.yml';
    Cfg := TMangoHudNextConfig.Create;
    SL := TStringList.Create;
    try
      AssertTrue('First YAML write succeeds', Cfg.WriteRawYamlFile(YamlFile, 'options:' + LineEnding + '  font_size: 24' + LineEnding));
      AssertEquals('fpstat first write', 0, fpstat(YamlFile, Stat1));
      AssertTrue('Second YAML write succeeds', Cfg.WriteRawYamlFile(YamlFile, 'options:' + LineEnding + '  font_size: 42' + LineEnding));
      AssertEquals('fpstat second write', 0, fpstat(YamlFile, Stat2));
      AssertEquals('YAML rewrite preserves inode for mangohud-next file watch',
        Int64(Stat1.st_ino), Int64(Stat2.st_ino));
      AssertFalse('No tmp file left by YAML write', FileExists(YamlFile + '.tmp'));
      SL.LoadFromFile(YamlFile);
      AssertTrue('Second YAML content written', Pos('font_size: 42', SL.Text) > 0);
    finally
      SL.Free;
      Cfg.Free;
    end;
  finally
    DeleteDirectory(TmpDir, False);
  end;
end;

procedure TMangoHudNextLogicTests.TestBgmodNextBackendExportsEnvAndLdPreload;
var
  TmpDir, BgmodDir, GlobalDir, GameDir, GameScript, DumpFile, BgmodSrc: string;
  SL: TStringList;
  Proc: TProcess;
begin
  BgmodSrc := ExpandFileName(ExtractFilePath(ParamStr(0)) + '../../data/bgmod/bgmod');
  if not FileExists(BgmodSrc) then
    BgmodSrc := ExpandFileName(ExtractFilePath(ParamStr(0)) + '../../bgmod');
  AssertTrue('bgmod binary exists for Next backend test', FileExists(BgmodSrc));

  TmpDir := IncludeTrailingPathDelimiter(GetTempDir(False)) + 'mhnext_bgmod_' + IntToStr(Random(100000));
  BgmodDir := IncludeTrailingPathDelimiter(TmpDir) + '.local/share/goverlay/bgmod/';
  GlobalDir := IncludeTrailingPathDelimiter(TmpDir) + '.local/share/goverlay/gameconfig/global/';
  GameDir := IncludeTrailingPathDelimiter(TmpDir) + 'NextTestGame/';
  ForceDirectories(BgmodDir);
  ForceDirectories(GlobalDir);
  ForceDirectories(GameDir);
  try
    CopyFile(BgmodSrc, BgmodDir + 'bgmod');
    fpChmod(BgmodDir + 'bgmod', &755);

    SL := TStringList.Create;
    try
      SL.Add('[Config]');
      SL.Add('SHOW_LAUNCH_SPLASH=0');
      SL.Add('GOVERLAY_MANGOHUD=1');
      SL.Add('GOVERLAY_MANGOHUD_BACKEND=next');
      SL.Add('GOVERLAY_VKBASALT=0');
      SL.Add('GOVERLAY_VKSUMI=0');
      SL.Add('GOVERLAY_VKNEMU=0');
      SL.Add('GOVERLAY_OPTISCALER=0');
      SL.Add('GOVERLAY_RESHADE=0');
      SL.Add('GOVERLAY_TWEAKS=0');
      SL.Add('GOVERLAY_LOSSLESS=0');
      SL.Add('[Env]');
      SL.Add('MANGOHUD_CONFIGFILE=' + GlobalDir + 'MangoHud.conf');
      SL.SaveToFile(GlobalDir + 'bgmod.conf');

      DumpFile := GameDir + 'env.out';
      GameScript := GameDir + 'game.sh';
      SL.Clear;
      SL.Add('#!/bin/sh');
      SL.Add('printf "MANGOHUD_NEXT=%s\nDISABLE_MANGOHUD=%s\nMANGOHUD=%s\nMANGOHUD_CONFIGFILE=%s\nLD_PRELOAD=%s\n" ' +
        '"$MANGOHUD_NEXT" "$DISABLE_MANGOHUD" "$MANGOHUD" "$MANGOHUD_CONFIGFILE" "$LD_PRELOAD" > ' + DumpFile);
      SL.SaveToFile(GameScript);
      fpChmod(GameScript, &755);

      Proc := TProcess.Create(nil);
      try
        Proc.Executable := BgmodDir + 'bgmod';
        Proc.Parameters.Add(GameScript);
        Proc.Options := [poWaitOnExit];
        Proc.Environment.Add('HOME=' + TmpDir);
        Proc.Environment.Add('XDG_DATA_HOME=' + IncludeTrailingPathDelimiter(TmpDir) + '.local/share');
        Proc.Environment.Add('XDG_CONFIG_HOME=' + IncludeTrailingPathDelimiter(TmpDir) + '.config');
        Proc.Environment.Add('PATH=' + GetEnvironmentVariable('PATH'));
        Proc.Execute;
        AssertEquals('bgmod Next launch exits 0', 0, Proc.ExitStatus);
      finally
        Proc.Free;
      end;

      AssertTrue('env.out created by mock game', FileExists(DumpFile));
      SL.LoadFromFile(DumpFile);
      AssertEquals('MANGOHUD_NEXT=1 exported', 'MANGOHUD_NEXT=1', SL[0]);
      AssertEquals('DISABLE_MANGOHUD=1 exported', 'DISABLE_MANGOHUD=1', SL[1]);
      AssertEquals('MANGOHUD omitted in Next mode', 'MANGOHUD=', SL[2]);
      AssertEquals('MANGOHUD_CONFIGFILE omitted in Next mode', 'MANGOHUD_CONFIGFILE=', SL[3]);
      AssertTrue('LD_PRELOAD includes libMangoHud-next.so', Pos('libMangoHud-next.so', SL[4]) > 0);
    finally
      SL.Free;
    end;
  finally
    DeleteDirectory(TmpDir, False);
  end;
end;

procedure TMangoHudNextLogicTests.TestNextThemesDiscoveryAndOverride;
var
  TmpDir, BuiltInDir, UserDir, RepoThemeDir, RawYaml, HudYaml: string;
  Reg: TMangoHudNextThemeRegistry;
  SL: TStringList;
  Theme: TMangoHudNextTheme;
  Strip: TFPList;
  i, HorizCount, VertCount, MinCount: Integer;
const
  BundledIds: array[0..15] of string = (
    'stock-basic',
    'stock-full',
    'stock-horizontal',
    'stock-fps-only',
    'horizontal-clean',
    'horizontal-trio-cards',
    'horizontal-compact-ribbon',
    'horizontal-telemetry-deck',
    'vertical-next-telemetry',
    'vertical-neon-rail',
    'vertical-minimal-stack',
    'vertical-racing-telemetry',
    'vertical-afterburner',
    'vertical-greenapp',
    'vertical-redadrenalin',
    'vertical-redmond-bar'
  );
begin
  TmpDir := IncludeTrailingPathDelimiter(GetTempDir(False)) + 'mhnext_themes_' + IntToStr(Random(100000));
  BuiltInDir := IncludeTrailingPathDelimiter(TmpDir) + 'builtin';
  UserDir := IncludeTrailingPathDelimiter(TmpDir) + 'user';
  ForceDirectories(BuiltInDir);
  ForceDirectories(UserDir);
  SL := TStringList.Create;
  Reg := TMangoHudNextThemeRegistry.Create;
  try
    // Built-in theme 1 (featured)
    ForceDirectories(BuiltInDir + '/alpha-hud');
    SL.Text := '{"name":"Alpha HUD","author":"dev1","category":"horizontal","featured":true,"tags":["compact"]}';
    SL.SaveToFile(BuiltInDir + '/alpha-hud/theme.json');
    SL.Text := 'hud:' + LineEnding + '  windows:' + LineEnding + '  - background: true';
    SL.SaveToFile(BuiltInDir + '/alpha-hud/theme.yml');
    SL.Text := 'dummy';
    SL.SaveToFile(BuiltInDir + '/alpha-hud/preview.png');

    // Built-in theme 2 & 3
    ForceDirectories(BuiltInDir + '/beta-hud');
    SL.Text := '{"name":"Beta HUD","author":"dev2","category":"vertical","featured":true}';
    SL.SaveToFile(BuiltInDir + '/beta-hud/theme.json');
    SL.Text := 'hud:' + LineEnding + '  windows: []';
    SL.SaveToFile(BuiltInDir + '/beta-hud/theme.yml');

    ForceDirectories(BuiltInDir + '/gamma-hud');
    SL.Text := '{"name":"Gamma HUD","author":"dev3","category":"minimal","featured":true}';
    SL.SaveToFile(BuiltInDir + '/gamma-hud/theme.json');
    SL.Text := 'hud:' + LineEnding + '  windows: []';
    SL.SaveToFile(BuiltInDir + '/gamma-hud/theme.yml');

    // User override of alpha-hud
    ForceDirectories(UserDir + '/alpha-hud');
    SL.Text := '{"name":"Alpha User Override","author":"me","category":"horizontal","featured":false}';
    SL.SaveToFile(UserDir + '/alpha-hud/theme.json');
    SL.Text := 'hud:' + LineEnding + '  windows:' + LineEnding + '  - background: false';
    SL.SaveToFile(UserDir + '/alpha-hud/theme.yml');

    // User-only theme without theme.json (fallback to folder ID)
    ForceDirectories(UserDir + '/zebra-raw');
    SL.Text := 'hud:' + LineEnding + '  windows: []';
    SL.SaveToFile(UserDir + '/zebra-raw/theme.yml');

    // Invalid folder without YAML (must be skipped)
    ForceDirectories(UserDir + '/broken-dir');
    SL.Text := '{"name":"Broken"}';
    SL.SaveToFile(UserDir + '/broken-dir/theme.json');

    Reg.ScanDirectories(BuiltInDir, UserDir);
    AssertEquals('Discovered 4 valid themes without virtual Stock', 4, Reg.Count);

    Theme := Reg.FindById('alpha-hud');
    AssertTrue('alpha-hud found', Assigned(Theme));
    AssertTrue('alpha-hud overridden by user theme', Theme.IsUserTheme);
    AssertEquals('Override name updated', 'Alpha User Override', Theme.Name);

    Theme := Reg.FindById('zebra-raw');
    AssertTrue('zebra-raw fallback loaded', Assigned(Theme));
    AssertEquals('Fallback name equals folder id', 'zebra-raw', Theme.Name);
    AssertEquals('Missing preview yields empty PreviewPath', '', Theme.PreviewPath);

    AssertTrue('MatchesQuery matches author', Reg.FindById('beta-hud').MatchesQuery('dev2', 'all'));
    AssertTrue('MatchesQuery filters user category', Reg.FindById('zebra-raw').MatchesQuery('', 'user'));
    AssertFalse('MatchesQuery excludes builtin from user filter', Reg.FindById('beta-hud').MatchesQuery('', 'user'));

    // Non-featured active theme promoted to slot 0
    Strip := Reg.GetFeaturedForStrip('zebra-raw', 3);
    try
      AssertEquals('Strip returns 3 items', 3, Strip.Count);
      AssertEquals('Active non-featured theme promoted to slot 0', 'zebra-raw', TMangoHudNextTheme(Strip[0]).Id);
    finally
      Strip.Free;
    end;

    // Verify all 12 bundled themes (4 Stock + 8 stylized) in repo
    RepoThemeDir := ExpandFileName(ExtractFilePath(ParamStr(0)) + '../../data/mangohud-next/themes');
    Reg.ScanDirectories(RepoThemeDir, '');
    AssertEquals('All 18 bundled themes (4 Stock + 14 stylized) discovered', 18, Reg.Count);
    AssertTrue('stock-basic is pinned at index 0', Reg.GetTheme(0).IsStock);
    AssertEquals('stock-basic id at index 0', STOCK_BASIC_THEME_ID, Reg.GetTheme(0).Id);
    AssertTrue('stock-basic is editable in Designer', Reg.GetTheme(0).IsEditable);
    AssertTrue('stock-basic preview exists', FileExists(Reg.GetTheme(0).PreviewPath));
    AssertTrue('Empty id resolves to stock-basic', Reg.FindById('') = Reg.GetTheme(0));
    AssertTrue('Legacy STOCK_THEME_ID resolves to stock-basic', Reg.FindById(STOCK_THEME_ID) = Reg.GetTheme(0));
    AssertTrue('stock-basic matches stock query', Reg.GetTheme(0).MatchesQuery('stock', 'all'));
    AssertTrue('stock-basic matches flightlessmango query', Reg.GetTheme(0).MatchesQuery('flightlessmango', 'all'));
    AssertFalse('stock-basic excluded from user filter', Reg.GetTheme(0).MatchesQuery('', 'user'));

    for i := 0 to High(BundledIds) do
    begin
      Theme := Reg.FindById(BundledIds[i]);
      AssertTrue('Bundled theme discovered: ' + BundledIds[i], Assigned(Theme));
      AssertTrue('Bundled theme has non-empty Name: ' + BundledIds[i], Trim(Theme.Name) <> '');
      AssertTrue('Bundled preview exists: ' + BundledIds[i], FileExists(Theme.PreviewPath));
      HudYaml := LoadThemeHudYaml(Theme.YamlPath);
      AssertTrue('Bundled hud yaml non-empty: ' + BundledIds[i], Trim(HudYaml) <> '');
      SL.LoadFromFile(Theme.YamlPath);
      RawYaml := SL.Text;
      AssertTrue('Bundled theme.yml must not declare options: ' + BundledIds[i],
        (Pos('options:', RawYaml) <> 1) and (Pos(LineEnding + 'options:', RawYaml) = 0));
    end;

    Theme := Reg.FindById('horizontal-clean');
    AssertEquals('Bundled name', 'Horizontal Clean', Theme.Name);
    AssertTrue('Bundled yaml uses dynamic [GPU, 0, NAME]', Pos('- NAME', LoadThemeHudYaml(Theme.YamlPath)) > 0);
    Theme := Reg.FindById('vertical-next-telemetry');
    AssertTrue('vertical-next-telemetry uses dynamic [GPU, 0, NAME]', Pos('- NAME', LoadThemeHudYaml(Theme.YamlPath)) > 0);
    AssertEquals('vertical-next-telemetry theme.yml omits MANGOHUD NEXT', 0, Pos('MANGOHUD NEXT', LoadThemeHudYaml(Theme.YamlPath)));

    Strip := Reg.GetFeaturedForStrip('', 3);
    try
      AssertEquals('Featured strip returns 3 bundled themes', 3, Strip.Count);
    finally
      Strip.Free;
    end;

    HorizCount := 0;
    VertCount := 0;
    MinCount := 0;
    for i := 0 to Reg.Count - 1 do
    begin
      Theme := Reg.GetTheme(i);
      if Theme.MatchesQuery('', 'horizontal') then Inc(HorizCount);
      if Theme.MatchesQuery('', 'vertical') then Inc(VertCount);
      if Theme.MatchesQuery('', 'minimal') then Inc(MinCount);
    end;
    AssertEquals('Horizontal category/tag matches 8 themes', 8, HorizCount);
    AssertEquals('Vertical category matches 10 themes', 10, VertCount);
    AssertTrue('Minimal tag/category matches at least 4 themes', MinCount >= 4);
  finally
    Reg.Free;
    SL.Free;
    DeleteDirectory(TmpDir, False);
  end;
end;

procedure TMangoHudNextLogicTests.TestNextThemeHudExtractionAndComposition;
var
  TmpDir, BuiltInDir, UserDir, StateFile, YamlOut, Extracted: string;
  Cfg: TMangoHudNextConfig;
  SL: TStringList;
begin
  Extracted := ExtractMangoHudNextHudSection(
    '# comment' + LineEnding +
    'options:' + LineEnding +
    '  fps_limit: 999' + LineEnding +
    'hud:' + LineEnding +
    '  windows:' + LineEnding +
    '  - position: [100, 20]' + LineEnding +
    'extra_top_key:' + LineEnding +
    '  foo: bar');
  AssertTrue('Extracted hud section starts with hud:', Copy(Extracted, 1, 4) = 'hud:');
  AssertFalse('Extracted hud strips options:', Pos('fps_limit: 999', Extracted) > 0);
  AssertFalse('Extracted hud stops before subsequent top-level key', Pos('extra_top_key', Extracted) > 0);

  TmpDir := IncludeTrailingPathDelimiter(GetTempDir(False)) + 'mhnext_tcomp_' + IntToStr(Random(100000));
  BuiltInDir := IncludeTrailingPathDelimiter(TmpDir) + 'builtin';
  UserDir := IncludeTrailingPathDelimiter(TmpDir) + 'user';
  StateFile := IncludeTrailingPathDelimiter(TmpDir) + 'mangohud-next.conf';
  ForceDirectories(BuiltInDir + '/sample-theme');
  ForceDirectories(UserDir);
  SL := TStringList.Create;
  Cfg := TMangoHudNextConfig.Create;
  try
    SL.Text :=
      'options:' + LineEnding +
      '  fps_limit: 30' + LineEnding +
      'hud:' + LineEnding +
      '  windows:' + LineEnding +
      '  - position: [480, 36]' + LineEnding +
      '    background: false';
    SL.SaveToFile(BuiltInDir + '/sample-theme/theme.yml');

    Cfg.ThemeBuiltInDir := BuiltInDir;
    Cfg.ThemeUserDir := UserDir;
    Cfg.FpsLimit := 144.0;
    Cfg.OutputMode := 'layer';
    Cfg.Font := 'JetBrains Mono';
    Cfg.Blacklist.Add('vkcube');
    Cfg.ActiveTheme := 'sample-theme';

    Cfg.SaveToFile(StateFile);
    Cfg.LoadFromFile(StateFile, '');
    AssertEquals('ActiveTheme persisted across Save/Load', 'sample-theme', Cfg.ActiveTheme);

    YamlOut := Cfg.GenerateYaml;
    AssertTrue('Composed YAML preserves user fps_limit', Pos('fps_limit: 144', YamlOut) > 0);
    AssertFalse('Composed YAML ignores theme fps_limit', Pos('fps_limit: 30', YamlOut) > 0);
    AssertTrue('Composed YAML preserves user output mode', Pos('output: layer', YamlOut) > 0);
    AssertTrue('Composed YAML preserves user blacklist', Pos('vkcube', YamlOut) > 0);
    AssertTrue('Composed YAML includes theme hud position', Pos('position: [480, 36]', YamlOut) > 0);

    // ApplyColorTheme and ApplyPreset clear ActiveTheme
    Cfg.ApplyColorTheme(mncGoverlay);
    AssertEquals('ApplyColorTheme clears ActiveTheme', '', Cfg.ActiveTheme);
    Cfg.ActiveTheme := 'sample-theme';
    Cfg.ApplyPreset(mnpFpsOnly);
    AssertEquals('ApplyPreset clears ActiveTheme', '', Cfg.ActiveTheme);

    // Missing theme folder falls back cleanly to Builder Mode
    Cfg.ActiveTheme := 'deleted-theme';
    YamlOut := Cfg.GenerateYaml;
    AssertEquals('Missing theme clears ActiveTheme', '', Cfg.ActiveTheme);
    AssertTrue('Fallback emits Builder Mode windows:', Pos('windows:', YamlOut) > 0);
    AssertFalse('Fallback omits deprecated hud:', Pos(LineEnding + 'hud:', YamlOut) > 0);
  finally
    Cfg.Free;
    SL.Free;
    DeleteDirectory(TmpDir, False);
  end;
end;

procedure TMangoHudNextLogicTests.TestOrphanYamlRecoversActiveTheme;
var
  TmpDir, BuiltInDir, UserDir, StateFile, ActiveYaml, ManualYaml: string;
  SL: TStringList;
  Cfg: TMangoHudNextConfig;
begin
  // Clear Configuration wipes the state file but not the mangohud-next
  // YAML: an orphaned YAML that is verbatim a known theme's hud section
  // must recover that theme, not be misreported as a manual custom-YAML
  // edit (which left Presets unselected and the Designer on Default
  // while the Preview showed the real theme).
  TmpDir := IncludeTrailingPathDelimiter(GetTempDir(False)) + 'mhnext_torphan_' + IntToStr(Random(100000));
  BuiltInDir := IncludeTrailingPathDelimiter(TmpDir) + 'builtin';
  UserDir := IncludeTrailingPathDelimiter(TmpDir) + 'user';
  StateFile := IncludeTrailingPathDelimiter(TmpDir) + 'mangohud-next.conf';
  ActiveYaml := IncludeTrailingPathDelimiter(TmpDir) + 'active.yaml';
  ManualYaml := IncludeTrailingPathDelimiter(TmpDir) + 'manual.yaml';
  ForceDirectories(BuiltInDir + '/sample-theme');
  ForceDirectories(UserDir);
  SL := TStringList.Create;
  Cfg := TMangoHudNextConfig.Create;
  try
    SL.Text :=
      'hud:' + LineEnding +
      '  windows:' + LineEnding +
      '  - position: [480, 36]' + LineEnding +
      '    background: false';
    SL.SaveToFile(BuiltInDir + '/sample-theme/theme.yml');

    SL.Text :=
      'options:' + LineEnding +
      '  fps_limit: 144' + LineEnding +
      'hud:' + LineEnding +
      '  windows:' + LineEnding +
      '  - position: [480, 36]' + LineEnding +
      '    background: false';
    SL.SaveToFile(ActiveYaml);

    SL.Text :=
      'hud:' + LineEnding +
      '  windows:' + LineEnding +
      '  - position: [10, 10]' + LineEnding +
      '    background: false';
    SL.SaveToFile(ManualYaml);

    Cfg.ThemeBuiltInDir := BuiltInDir;
    Cfg.ThemeUserDir := UserDir;

    Cfg.LoadFromFile(StateFile, ActiveYaml);
    AssertEquals('orphaned theme YAML recovers ActiveTheme', 'sample-theme', Cfg.ActiveTheme);
    AssertFalse('recovered theme is not a manual custom YAML', Cfg.CustomYaml);

    Cfg.LoadFromFile(StateFile, ManualYaml);
    AssertEquals('unknown orphan YAML keeps no theme', '', Cfg.ActiveTheme);
    AssertTrue('unknown orphan YAML stays custom YAML', Cfg.CustomYaml);
  finally
    Cfg.Free;
    SL.Free;
    DeleteDirectory(TmpDir, False);
  end;
end;

procedure TMangoHudNextLogicTests.TestNextColorThemesClassicParityAndTextColorYaml;
var
  Cfg: TMangoHudNextConfig;
  YamlOut: string;
begin
  Cfg := TMangoHudNextConfig.Create;
  try
    // Next Stock
    Cfg.ApplyColorTheme(mncStock);
    AssertEquals('Stock GpuColor', '2e9762', Cfg.GpuColor);
    AssertEquals('Stock CpuColor', '2e97cb', Cfg.CpuColor);
    AssertEquals('Stock VramColor', 'ad64c1', Cfg.VramColor);
    AssertEquals('Stock RamColor', 'c26693', Cfg.RamColor);
    AssertEquals('Stock EngineColor', 'eb5b5b', Cfg.EngineColor);
    AssertEquals('Stock TextColor', 'ffffff', Cfg.TextColor);

    // Simple White
    Cfg.ApplyColorTheme(mncSimpleWhite);
    AssertEquals('SimpleWhite GpuColor', 'ffffff', Cfg.GpuColor);
    AssertEquals('SimpleWhite CpuColor', 'ffffff', Cfg.CpuColor);
    AssertEquals('SimpleWhite VramColor', 'ffffff', Cfg.VramColor);
    AssertEquals('SimpleWhite RamColor', 'ffffff', Cfg.RamColor);
    AssertEquals('SimpleWhite EngineColor', 'ffffff', Cfg.EngineColor);
    AssertEquals('SimpleWhite TextColor', 'ffffff', Cfg.TextColor);

    // Old Afterburner
    Cfg.ApplyColorTheme(mncAfterburner);
    AssertEquals('Afterburner GpuColor', 'ff00ff', Cfg.GpuColor);
    AssertEquals('Afterburner CpuColor', 'ff00ff', Cfg.CpuColor);
    AssertEquals('Afterburner VramColor', 'ff00ff', Cfg.VramColor);
    AssertEquals('Afterburner RamColor', 'ff00ff', Cfg.RamColor);
    AssertEquals('Afterburner EngineColor', 'ff00ff', Cfg.EngineColor);
    AssertEquals('Afterburner TextColor', 'ff00ff', Cfg.TextColor);

    // Goverlay vendor combinations
    Cfg.ApplyGoverlayColors(gpuAMD, 'AuthenticAMD');
    AssertEquals('Goverlay AMD GPU', 'f1003b', Cfg.GpuColor);
    AssertEquals('Goverlay AMD VRAM', 'f1003b', Cfg.VramColor);
    AssertEquals('Goverlay AMD CPU', 'fa8000', Cfg.CpuColor);
    AssertEquals('Goverlay AMD RAM', 'fa8000', Cfg.RamColor);
    AssertEquals('Goverlay Engine Silver', 'c0c0c0', Cfg.EngineColor);
    AssertEquals('Goverlay Text Silver', 'c0c0c0', Cfg.TextColor);

    Cfg.ApplyGoverlayColors(gpuNVIDIA, 'GenuineIntel');
    AssertEquals('Goverlay NVIDIA GPU', '75b800', Cfg.GpuColor);
    AssertEquals('Goverlay Intel CPU', '0055ff', Cfg.CpuColor);

    Cfg.ApplyGoverlayColors(gpuIntel, 'GenuineIntel');
    AssertEquals('Goverlay Intel GPU cyan', '01c6fe', Cfg.GpuColor);
    AssertEquals('Goverlay Intel VRAM cyan', '01c6fe', Cfg.VramColor);

    Cfg.ApplyGoverlayColors(gpuUnknown, '');
    AssertEquals('Goverlay unknown GPU fallback', '30bef0', Cfg.GpuColor);
    AssertEquals('Goverlay unknown CPU fallback', '30bef0', Cfg.CpuColor);

    // TextColor propagation in GenerateYaml (vertical, horizontal, multi-window)
    Cfg.ApplyPreset(mnpDefault);
    Cfg.ApplyColorTheme(mncAfterburner);
    Cfg.ShowVramTotal := True;
    Cfg.CustomExecCommand := 'echo hi';
    YamlOut := Cfg.GenerateYaml;
    AssertTrue('Vertical value cell gets color: "ff00ff"',
      Pos('{value: [GPU, 0, LOAD], color: "ff00ff"}', YamlOut) > 0);
    AssertTrue('Format VRAM cell gets color: "ff00ff"',
      Pos('VRAM_TOTAL]], color: "ff00ff"}', YamlOut) > 0);
    AssertTrue('Exec cell gets color: "ff00ff"',
      Pos('{exec: "echo hi", colspan: 2, color: "ff00ff"}', YamlOut) > 0);
    AssertTrue('Graph cell omits unsupported color',
      Pos('{graph: FRAMETIMES, colspan: 3}', YamlOut) > 0);
    AssertFalse('Graph cell has no color key',
      Pos('graph: FRAMETIMES, colspan: 3, color:', YamlOut) > 0);

    Cfg.ApplyPreset(mnpMinimalHorizontal);
    Cfg.ApplyColorTheme(mncGoverlay);
    YamlOut := Cfg.GenerateYaml;
    AssertTrue('Horizontal FPS cell gets color: "c0c0c0"',
      Pos('{value: FPS, color: "c0c0c0"}', YamlOut) > 0);

    Cfg.ApplyPreset(mnpMultiWindow);
    Cfg.ApplyColorTheme(mncAfterburner);
    YamlOut := Cfg.GenerateYaml;
    AssertTrue('Multi-window FPS cell gets color: "ff00ff"',
      Pos('{value: FPS, color: "ff00ff"}', YamlOut) > 0);
  finally
    Cfg.Free;
  end;
end;

procedure TMangoHudNextLogicTests.TestGlobalSettingsPersistenceAndTransforms;
var
  TmpDir, BuiltInDir, UserDir, StateFile, YamlOut, NormOut: string;
  Cfg: TMangoHudNextConfig;
  SL: TStringList;
begin
  TmpDir := IncludeTrailingPathDelimiter(GetTempDir(False)) + 'mhnext_gset_' + IntToStr(Random(100000));
  BuiltInDir := IncludeTrailingPathDelimiter(TmpDir) + 'builtin';
  UserDir := IncludeTrailingPathDelimiter(TmpDir) + 'user';
  StateFile := IncludeTrailingPathDelimiter(TmpDir) + 'mangohud-next.conf';
  ForceDirectories(BuiltInDir + '/sample-yaml-theme');
  ForceDirectories(UserDir);
  SL := TStringList.Create;
  Cfg := TMangoHudNextConfig.Create;
  try
    // 1. Round-trip persistence and clamping + default classic blacklist
    AssertTrue('Default Next blacklist includes zenity', Cfg.Blacklist.IndexOf('zenity') >= 0);
    AssertTrue('Default Next blacklist includes protonplus', Cfg.Blacklist.IndexOf('protonplus') >= 0);
    AssertTrue('Default Next blacklist includes sunshine', Cfg.Blacklist.IndexOf('sunshine') >= 0);
    AssertTrue('Default Next blacklist includes lact', Cfg.Blacklist.IndexOf('lact') >= 0);
    Cfg.ThemeBuiltInDir := BuiltInDir;
    Cfg.ThemeUserDir := UserDir;
    Cfg.GlobalScalePercent := 150;
    Cfg.OverridePosition := True;
    Cfg.GlobalPosX := 120;
    Cfg.GlobalPosY := 48;
    Cfg.GpuMode := 'ACTIVE';
    Cfg.SaveToFile(StateFile);

    Cfg.SetDefaults;
    Cfg.LoadFromFile(StateFile, '');
    AssertEquals('GlobalScalePercent persisted', 150, Cfg.GlobalScalePercent);
    AssertTrue('OverridePosition persisted', Cfg.OverridePosition);
    AssertEquals('GlobalPosX persisted', 120, Cfg.GlobalPosX);
    AssertEquals('GlobalPosY persisted', 48, Cfg.GlobalPosY);
    AssertEquals('GpuMode ACTIVE persisted', 'ACTIVE', Cfg.GpuMode);

    // 2. Normalization + Scale + Multi-window Position + GPU ACTIVE transforms
    NormOut := NormalizeHudYamlToTopLevelWindows(
      'hud:' + LineEnding +
      '  windows:' + LineEnding +
      '  - position: [10, 10]' + LineEnding +
      '    table:' + LineEnding +
      '      padding: 8' + LineEnding +
      '      row_gap: -2' + LineEnding +
      '      rows:' + LineEnding +
      '      - [ {value: [GPU, 0, LOAD], font_size: 20}, {graph: FRAMETIMES, width: 100, height: 30} ]' + LineEnding +
      '  - position:' + LineEnding +
      '      - 10' + LineEnding +
      '      - 160' + LineEnding +
      '    table:' + LineEnding +
      '      rows: []');
    AssertTrue('Normalized starts with windows:', Pos('windows:', NormOut) = 1);
    AssertFalse('Normalized removes hud:', Pos('hud:', NormOut) > 0);

    YamlOut := ApplyGlobalScaleToHudYaml(NormOut, 150);
    AssertTrue('Scaled font_size 20 -> 30', Pos('font_size: 30', YamlOut) > 0);
    AssertTrue('Scaled padding 8 -> 12', Pos('padding: 12', YamlOut) > 0);
    AssertTrue('Scaled row_gap -2 -> -3', Pos('row_gap: -3', YamlOut) > 0);
    AssertTrue('Scaled width 100 -> 150', Pos('width: 150', YamlOut) > 0);
    AssertTrue('Scaled height 30 -> 45', Pos('height: 45', YamlOut) > 0);

    YamlOut := ApplyGlobalPositionToHudYaml(YamlOut, 120, 48);
    AssertTrue('Window 0 shifted to [120, 48]', Pos('position: [120, 48]', YamlOut) > 0);
    AssertTrue('Window 1 X preserved offset (120)', Pos('- 120', YamlOut) > 0);
    AssertTrue('Window 1 Y preserved offset (48 + 150 = 198)', Pos('- 198', YamlOut) > 0);

    YamlOut := ApplyGpuModeToHudYaml(YamlOut, 'ACTIVE');
    AssertTrue('GPU 0 rewritten to ACTIVE', Pos('[GPU, ACTIVE, LOAD]', YamlOut) > 0);
    AssertFalse('No [GPU, 0, remains', Pos('[GPU, 0,', YamlOut) > 0);

    // 3. YAML-only theme receives global Scale, Position, ACTIVE GPU without mutating disk file
    SL.Text :=
      'hud:' + LineEnding +
      '  windows:' + LineEnding +
      '  - position: [10, 10]' + LineEnding +
      '    table:' + LineEnding +
      '      padding: 10' + LineEnding +
      '      rows:' + LineEnding +
      '      - [ {value: [GPU, 0, TEMP], font_size: 20} ]';
    SL.SaveToFile(BuiltInDir + '/sample-yaml-theme/theme.yml');
    Cfg.ActiveTheme := 'sample-yaml-theme';
    Cfg.FontSize := 24;
    Cfg.GlobalScalePercent := 150;
    Cfg.OverridePosition := True;
    Cfg.GlobalPosX := 200;
    Cfg.GlobalPosY := 80;
    Cfg.GpuMode := 'ACTIVE';

    YamlOut := Cfg.GenerateYaml;
    AssertTrue('Theme compiled with top-level windows:', Pos(LineEnding + 'windows:', YamlOut) > 0);
    AssertFalse('Theme compiled without deprecated hud:', Pos(LineEnding + 'hud:', YamlOut) > 0);
    AssertTrue('Options font_size scaled 24 -> 36', Pos('font_size: 36', YamlOut) > 0);
    AssertTrue('Theme cell font_size scaled 20 -> 30', Pos('font_size: 30', YamlOut) > 0);
    AssertTrue('Theme position overridden to [200, 80]', Pos('position: [200, 80]', YamlOut) > 0);
    AssertTrue('Theme GPU rewritten to ACTIVE', Pos('[GPU, ACTIVE, TEMP]', YamlOut) > 0);

    // Source theme file remains untouched on disk
    SL.LoadFromFile(BuiltInDir + '/sample-yaml-theme/theme.yml');
    AssertTrue('Source theme.yml untouched on disk', Pos('position: [10, 10]', SL.Text) > 0);
  finally
    Cfg.Free;
    SL.Free;
    DeleteDirectory(TmpDir, False);
  end;
end;

procedure TMangoHudNextLogicTests.TestDiscoverCpuHwmonSensors;
var
  TmpDir: string;
  SL, Sensors: TStringList;
begin
  TmpDir := IncludeTrailingPathDelimiter(GetTempDir(False)) + 'mhnext_hwmon_' + IntToStr(Random(100000));
  ForceDirectories(TmpDir + '/hwmon0');
  ForceDirectories(TmpDir + '/hwmon1');
  SL := TStringList.Create;
  Sensors := TStringList.Create;
  try
    SL.Text := 'k10temp';
    SL.SaveToFile(TmpDir + '/hwmon0/name');
    SL.Text := '45000';
    SL.SaveToFile(TmpDir + '/hwmon0/temp1_input');
    SL.SaveToFile(TmpDir + '/hwmon0/temp3_input');

    SL.Text := 'amdgpu';
    SL.SaveToFile(TmpDir + '/hwmon1/name');
    SL.Text := '38000';
    SL.SaveToFile(TmpDir + '/hwmon1/temp1_input');

    DiscoverCpuHwmonSensors(Sensors, TmpDir);
    AssertEquals('Discovered 3 hwmon temp entries', 3, Sensors.Count);
    AssertTrue('Contains k10temp,temp1_input', Sensors.IndexOf('k10temp,temp1_input') >= 0);
    AssertTrue('Contains k10temp,temp3_input', Sensors.IndexOf('k10temp,temp3_input') >= 0);
    AssertTrue('Contains amdgpu,temp1_input', Sensors.IndexOf('amdgpu,temp1_input') >= 0);
  finally
    Sensors.Free;
    SL.Free;
    DeleteDirectory(TmpDir, False);
  end;
end;

{ TMangoHudNextDesignerModelTests }

procedure TMangoHudNextDesignerModelTests.TestChipBorderJsonRoundTrip;
var
  C, D: TMhChip;
  J: TJSONObject;
begin
  C := TMhChip.Create;
  try
    C.Kind := mckMetric;
    C.MetricKey := 'GPU.TEMP';
    C.BorderTop := True;
    C.BorderLeft := True;
    C.BorderColor := 'ff8800';
    C.BorderThickness := 3;
    J := C.ToJson;
    try
      D := TMhChip.Create;
      try
        D.FromJson(J);
        AssertTrue('top border round-trips', D.BorderTop);
        AssertFalse('bottom border stays off', D.BorderBottom);
        AssertTrue('left border round-trips', D.BorderLeft);
        AssertFalse('right border stays off', D.BorderRight);
        AssertEquals('border color round-trips', 'ff8800', D.BorderColor);
        AssertEquals('border thickness round-trips', 3, D.BorderThickness);
      finally
        D.Free;
      end;
    finally
      J.Free;
    end;
    // Legacy layout JSON without border keys loads borderless.
    J := TJSONObject.Create;
    try
      J.Add('kind', 'metric');
      J.Add('metric_key', 'GPU.TEMP');
      D := TMhChip.Create;
      try
        D.FromJson(J);
        AssertFalse('legacy chip has no borders',
          D.BorderTop or D.BorderBottom or D.BorderLeft or D.BorderRight);
        AssertEquals('legacy border thickness default', 1, D.BorderThickness);
      finally
        D.Free;
      end;
    finally
      J.Free;
    end;
  finally
    C.Free;
  end;
end;

procedure TMangoHudNextDesignerModelTests.TestChipBorderYamlEmission;
var
  Doc: TMhDesignerDoc;
  Chip: TMhChip;
  Yaml: string;

  function FirstChip: TMhChip;
  begin
    Result := Doc.Windows[0].Sections[0].Rows[0].Chips[0];
  end;

begin
  Doc := TMhDesignerDoc.Create;
  try
    BuildPresetDoc(Doc, mpkDefault);
    Chip := FirstChip;
    // No borders: YAML must not mention border at all.
    Yaml := Doc.CompileHudYaml(0, 'ffffff');
    AssertEquals('borderless layout emits no border keys', 0, Pos('border:', Yaml));

    // Single edge: scalar form, no color/thickness at defaults.
    Chip.BorderTop := True;
    Yaml := Doc.CompileHudYaml(0, 'ffffff');
    AssertTrue('single edge emits scalar border', Pos('border: top', Yaml) > 0);
    AssertEquals('single edge is not a list', 0, Pos('border: [', Yaml));
    AssertEquals('default thickness omitted', 0, Pos('border_thickness', Yaml));

    // Multiple edges: list form + color + scaled thickness (1.5x section).
    Chip.BorderBottom := True;
    Chip.BorderColor := 'ff8800';
    Chip.BorderThickness := 2;
    Doc.Windows[0].Sections[0].Scale := 1.5;
    Yaml := Doc.CompileHudYaml(0, 'ffffff');
    AssertTrue('multi edge emits list', Pos('border: [top, bottom]', Yaml) > 0);
    AssertTrue('border color emitted', Pos('border_color: "ff8800"', Yaml) > 0);
    AssertTrue('border thickness scaled 2*1.5=3',
      Pos('border_thickness: 3', Yaml) > 0);
    Doc.Windows[0].Sections[0].Scale := 1.0;

    // Border coexists with the char separator.
    Chip.SeparatorRight := msrChar;
    Chip.SeparatorChar := '|';
    Chip.BorderRight := True;
    Yaml := Doc.CompileHudYaml(0, 'ffffff');
    AssertTrue('separator still emitted alongside border',
      Pos('separator: "|"', Yaml) > 0);
    AssertTrue('right border edge emitted alongside separator',
      Pos('right]', Yaml) > 0);
  finally
    Doc.Free;
  end;
end;

procedure TMangoHudNextDesignerModelTests.TestCoreFreqYamlRef;
begin
  AssertEquals('CORE_LOAD indexed ref', '[CPU, 2, LOAD]',
    MetricKeyToYamlValue('CPU.CORE_LOAD', 0, 2));
  AssertEquals('CORE_FREQ indexed ref', '[CPU, 2, FREQ]',
    MetricKeyToYamlValue('CPU.CORE_FREQ', 0, 2));
  AssertEquals('plain CPU ref unchanged', '[CPU, LOAD]',
    MetricKeyToYamlValue('CPU.LOAD', 0, 2));
end;

procedure TMangoHudNextDesignerModelTests.TestMockSampleDiscoveredUnitFallback;
var
  Chip: TMhChip;
  Sample: string;
begin
  Chip := TMhChip.Create;
  try
    Chip.Kind := mckMetric;
    Chip.MetricKey := 'GPU.SYNTHETIC_UNIT';
    Chip.UnitMode := mumCustom;
    Chip.CustomUnit := 'GiB';
    Chip.Precision := 1;
    Sample := MockSampleTextForChip(Chip);
    AssertTrue('discovered GiB sample uses unit-aware fallback: ' + Sample,
      Pos('8.0 GiB', Sample) > 0);
    Chip.CustomUnit := 'FOOBAR';
    Sample := MockSampleTextForChip(Chip);
    AssertTrue('discovered float sample uses generic unit: ' + Sample,
      Pos('12.4 FOOBAR', Sample) > 0);
    Chip.Precision := 0;
    Sample := MockSampleTextForChip(Chip);
    AssertTrue('discovered int sample uses generic unit: ' + Sample,
      Pos('42 FOOBAR', Sample) > 0);
  finally
    Chip.Free;
  end;
end;

procedure TMangoHudNextDesignerModelTests.TestDocJsonRoundTripAndUndoRedo;
var
  Doc, Doc2: TMhDesignerDoc;
  Undo: TMhUndoStack;
  W: TMhWindow;
  S: TMhSection;
  R: TMhRow;
  C: TMhChip;
  JsonStr: string;
begin
  Doc := TMhDesignerDoc.Create;
  Doc2 := TMhDesignerDoc.Create;
  Undo := TMhUndoStack.Create(10);
  try
    Doc.CanvasWidth := 2560;
    Doc.CanvasHeight := 1440;
    W := TMhWindow.Create;
    W.Title := 'MainWin';
    W.PosX := 120;
    W.PosY := 40;
    W.Anchor := manTopRight;
    W.SectionDirection := msdHorizontal;
    W.SectionGap := 16;
    S := TMhSection.Create;
    S.Title := 'GPU';
    S.BgColor := '1a1d21e6';
    S.AccentEdge := maeTop;
    S.AccentColor := '4adeb0ff';
    R := TMhRow.Create;
    C := CreateChipFromCatalog('gpu_load');
    C.FormatStr := 'GPU %d%%';
    R.AddChip(C);
    S.AddRow(R);
    W.AddSection(S);
    Doc.AddWindow(W);

    Undo.Reset(Doc);
    AssertFalse('Initial state cannot undo', Undo.CanUndo);

    JsonStr := Doc.SaveToJson;
    AssertTrue('LoadFromJson succeeds', Doc2.LoadFromJson(JsonStr));
    AssertEquals('CanvasWidth preserved', 2560, Doc2.CanvasWidth);
    AssertEquals('WindowCount preserved', 1, Doc2.WindowCount);
    AssertEquals('Anchor preserved', Ord(manTopRight), Ord(Doc2.Windows[0].Anchor));
    AssertEquals('AccentEdge preserved', Ord(maeTop), Ord(Doc2.Windows[0].Sections[0].AccentEdge));
    AssertEquals('Chip format preserved', 'GPU %d%%', Doc2.Windows[0].Sections[0].Rows[0].Chips[0].FormatStr);

    // Mutate and test Undo/Redo
    Doc.Windows[0].Sections[0].Rows[0].AddChip(CreateChipFromCatalog('fps'));
    Undo.Push(Doc);
    AssertTrue('CanUndo after edit', Undo.CanUndo);
    AssertEquals('2 chips before undo', 2, Doc.Windows[0].Sections[0].Rows[0].ChipCount);
    AssertTrue('Undo succeeds', Undo.Undo(Doc));
    AssertEquals('1 chip after undo', 1, Doc.Windows[0].Sections[0].Rows[0].ChipCount);
    AssertTrue('CanRedo after undo', Undo.CanRedo);
    AssertTrue('Redo succeeds', Undo.Redo(Doc));
    AssertEquals('2 chips after redo', 2, Doc.Windows[0].Sections[0].Rows[0].ChipCount);
  finally
    Undo.Free;
    Doc2.Free;
    Doc.Free;
  end;
end;

procedure TMangoHudNextDesignerModelTests.TestCatalogCoversAllCategoriesAndCompiles;
var
  Doc: TMhDesignerDoc;
  W: TMhWindow;
  S: TMhSection;
  R: TMhRow;
  i: Integer;
  Item: TMhChipCatalogItem;
  Chip: TMhChip;
  YamlOut: string;
begin
  AssertTrue('Catalog has > 40 chips', GetChipCatalogCount > 40);
  Doc := TMhDesignerDoc.Create;
  try
    W := TMhWindow.Create;
    S := TMhSection.Create;
    for i := 0 to GetChipCatalogCount - 1 do
    begin
      Item := GetChipCatalogItem(i);
      Chip := CreateChipFromCatalog(Item.Id);
      if Chip.Kind = mckExec then Chip.ExecCommand := 'echo test';
      R := TMhRow.Create;
      R.AddChip(Chip);
      S.AddRow(R);
    end;
    W.AddSection(S);
    Doc.AddWindow(W);
    YamlOut := Doc.CompileHudYaml(0, 'ffffff');
    AssertTrue('Compiled YAML has hud: windows:', Pos('windows:', YamlOut) > 0);
    AssertTrue('Compiled YAML has FPS', Pos('{value: FPS', YamlOut) > 0);
    AssertTrue('Compiled YAML has GPU LOAD', Pos('[GPU, 0, LOAD]', YamlOut) > 0);
    AssertTrue('Compiled YAML has progress', Pos('progress: [GPU, 0, LOAD]', YamlOut) > 0);
    AssertTrue('Compiled YAML has graph', Pos('graph: FRAMETIMES', YamlOut) > 0);
    AssertTrue('Compiled YAML has exec', Pos('exec: "echo test"', YamlOut) > 0);
  finally
    Doc.Free;
  end;
end;

procedure TMangoHudNextDesignerModelTests.TestPresetBuildersAndYamlCompilation;
var
  Doc: TMhDesignerDoc;
  YamlOut: string;
begin
  Doc := TMhDesignerDoc.Create;
  try
    BuildPresetDoc(Doc, mpkDefault);
    YamlOut := Doc.CompileHudYaml(0, 'ffffff');
    AssertTrue('Default has GPU LOAD', Pos('[GPU, 0, LOAD]', YamlOut) > 0);
    AssertTrue('Default has FRAMETIMES', Pos('graph: FRAMETIMES', YamlOut) > 0);

    BuildPresetDoc(Doc, mpkMultiWindow);
    AssertEquals('MultiWindow has 2 windows', 2, Doc.WindowCount);
    YamlOut := Doc.CompileHudYaml(0, 'ffffff');
    AssertTrue('MultiWindow has second position', Pos('position: [10, 160]', YamlOut) > 0);

    Doc.ApplyColorPalette('f1003b', 'fa8000', 'f1003b', 'fa8000', 'c0c0c0', 'c0c0c0');
    YamlOut := Doc.CompileHudYaml(0, 'c0c0c0');
    AssertTrue('Palette recolors engine', Pos('color: "c0c0c0"', YamlOut) > 0);

    // Scale bake-in: scale 1.0 identical, scale 2.0 doubles emitted font sizes
    YamlOut := Doc.CompileHudYaml(0, 'ffffff', 24);
    Doc.Windows[0].Scale := 2.0;
    AssertTrue('Scale 2.0 bakes doubled font_size',
      Pos('font_size: 48', Doc.CompileHudYaml(0, 'ffffff', 24)) > 0);
    Doc.Windows[0].Scale := 1.0;
    AssertEquals('Scale back to 1.0 restores identical YAML',
      YamlOut, Doc.CompileHudYaml(0, 'ffffff', 24));
  finally
    Doc.Free;
  end;
end;

procedure TMangoHudNextDesignerModelTests.TestBundledThemesLayoutJsonAndSaveUserPreset;
const
  BUNDLED: array[0..13] of string = (
    'horizontal-clean',
    'horizontal-compact-ribbon',
    'horizontal-horizon-strip',
    'horizontal-pulse-pills',
    'horizontal-telemetry-deck',
    'horizontal-trio-cards',
    'vertical-minimal-stack',
    'vertical-neon-rail',
    'vertical-next-telemetry',
    'vertical-racing-telemetry',
    'vertical-afterburner',
    'vertical-greenapp',
    'vertical-redadrenalin',
    'vertical-redmond-bar'
  );
var
  Doc: TMhDesignerDoc;
  Reg: TMangoHudNextThemeRegistry;
  i, j, KeyCol, NextIndent: Integer;
  BaseDir, TmpUserDir, Slug, YamlOut, Line: string;
  Theme: TMangoHudNextTheme;
  DummyPng: TMemoryStream;
  SL2: TStringList;
begin
  BaseDir := ExtractFilePath(ParamStr(0)) + '..' + DirectorySeparator + '..' + DirectorySeparator +
    'data' + DirectorySeparator + 'mangohud-next' + DirectorySeparator + 'themes' + DirectorySeparator;
  Doc := TMhDesignerDoc.Create;
  Reg := TMangoHudNextThemeRegistry.Create;
  SL2 := TStringList.Create;
  TmpUserDir := GetTempDir(False) + 'goverlay_preset_test_' + IntToStr(GetProcessID);
  try
    for i := 0 to High(BUNDLED) do
    begin
      AssertTrue('Bundled layout.json exists: ' + BUNDLED[i],
        FileExists(BaseDir + BUNDLED[i] + DirectorySeparator + 'layout.json'));
      AssertTrue('Bundled layout.json loads: ' + BUNDLED[i],
        Doc.LoadFromFile(BaseDir + BUNDLED[i] + DirectorySeparator + 'layout.json'));
      YamlOut := Doc.CompileHudYaml(0, 'ffffff');
      AssertTrue('Bundled layout compiles hud: ' + BUNDLED[i], Pos('windows:', YamlOut) > 0);
      // Every bare `table:` key must own a nested map (next line indented
      // past the key). A null table (section props flattened into the cell
      // map) is rejected by mangohud-next, which then shows its default HUD.
      SL2.Text := YamlOut;
      for j := 0 to SL2.Count - 2 do
      begin
        Line := SL2[j];
        KeyCol := Pos('table:', Line);
        if (KeyCol > 0) and (Copy(Trim(Line), Length(Trim(Line)) - 5, 6) = 'table:') then
        begin
          NextIndent := 0;
          while (NextIndent < Length(SL2[j + 1])) and (SL2[j + 1][NextIndent + 1] = ' ') do
            Inc(NextIndent);
          AssertTrue('table: has nested content: ' + BUNDLED[i] + ' line ' + IntToStr(j + 1),
            NextIndent >= KeyCol);
        end;
      end;
    end;

    // SaveUserPreset test
    BuildPresetDoc(Doc, mpkFpsOnly);
    DummyPng := TMemoryStream.Create;
    try
      DummyPng.WriteAnsiString('PNG_PLACEHOLDER');
      Slug := SaveUserPreset(TmpUserDir, 'My Custom HUD', Doc, DummyPng);
    finally
      DummyPng.Free;
    end;
    AssertEquals('Slugified id', 'my-custom-hud', Slug);
    AssertTrue('User layout.json created', FileExists(TmpUserDir + DirectorySeparator + Slug + DirectorySeparator + 'layout.json'));
    AssertTrue('User theme.yml created', FileExists(TmpUserDir + DirectorySeparator + Slug + DirectorySeparator + 'theme.yml'));
    AssertTrue('User theme.json created', FileExists(TmpUserDir + DirectorySeparator + Slug + DirectorySeparator + 'theme.json'));
    AssertTrue('User preview.png created', FileExists(TmpUserDir + DirectorySeparator + Slug + DirectorySeparator + 'preview.png'));

    Reg.ScanDirectories(BaseDir, TmpUserDir);
    Theme := Reg.FindById(Slug);
    AssertNotNull('User preset discovered', Theme);
    AssertTrue('User preset IsUserTheme', Theme.IsUserTheme);
    AssertTrue('User preset IsEditable', Theme.IsEditable);

    Theme := Reg.FindById('horizontal-trio-cards');
    AssertNotNull('Bundled theme discovered', Theme);
    AssertTrue('Bundled theme IsEditable', Theme.IsEditable);
  finally
    Reg.Free;
    Doc.Free;
    SL2.Free;
  end;
end;

procedure TMangoHudNextDesignerModelTests.TestConfigLayoutPersistenceAndLegacyMigration;
var
  Cfg, Cfg2: TMangoHudNextConfig;
  TmpDir, StateFile, LayoutFile, YamlOut: string;
begin
  TmpDir := GetTempDir(False) + 'goverlay_cfg_mig_' + IntToStr(GetProcessID);
  ForceDirectories(TmpDir);
  StateFile := TmpDir + DirectorySeparator + 'mangohud-next.conf';
  LayoutFile := TmpDir + DirectorySeparator + 'mangohud-next-layout.json';

  Cfg := TMangoHudNextConfig.Create;
  Cfg2 := TMangoHudNextConfig.Create;
  try
    // Simulate legacy config save without layout.json
    Cfg.ApplyPreset(mnpFpsOnly);
    Cfg.CanvasResMode := '2560x1440';
    Cfg.SaveToFile(StateFile);
    if FileExists(LayoutFile) then DeleteFile(LayoutFile);

    // Loading without layout.json must synthesize DesignerDoc cleanly
    Cfg2.LoadFromFile(StateFile);
    Cfg2.UseDesignerLayout := True;
    AssertTrue('Migrated UseDesignerLayout', Cfg2.UseDesignerLayout);
    AssertEquals('CanvasResMode restored', '2560x1440', Cfg2.CanvasResMode);
    AssertEquals('Migrated FPS Only has 1 window', 1, Cfg2.DesignerDoc.WindowCount);
    YamlOut := Cfg2.GenerateYaml;
    AssertTrue('Migrated YAML has FPS', Pos('{value: FPS', YamlOut) > 0);

    // Mutate DesignerDoc and save -> persists mangohud-next-layout.json
    Cfg2.DesignerDoc.Windows[0].PosX := 333;
    Cfg2.SaveToFile(StateFile);
    AssertTrue('Layout file written', FileExists(LayoutFile));

    Cfg.LoadFromFile(StateFile);
    AssertTrue('Loaded layout sets UseDesignerLayout', Cfg.UseDesignerLayout);
    AssertEquals('Reloaded DesignerDoc PosX', 333, Cfg.DesignerDoc.Windows[0].PosX);
  finally
    Cfg2.Free;
    Cfg.Free;
  end;
end;

procedure TMangoHudNextDesignerModelTests.TestCanvasAnchorsResolutionAndPngExport;
var
  Doc: TMhDesignerDoc;
  W: TMhWindow;
  RW, RH, X1080, X1440, i, wi, WinW, WinH, SecW1, SecH1, SecW2, SecH2: Integer;
  RepoThemeDir, LayoutFile: string;
  LayoutSL: TStringList;
const
  BundledIds: array[0..15] of string = (
    'stock-basic',
    'stock-full',
    'stock-horizontal',
    'stock-fps-only',
    'horizontal-clean',
    'horizontal-trio-cards',
    'horizontal-compact-ribbon',
    'horizontal-telemetry-deck',
    'vertical-next-telemetry',
    'vertical-neon-rail',
    'vertical-minimal-stack',
    'vertical-racing-telemetry',
    'vertical-afterburner',
    'vertical-greenapp',
    'vertical-redadrenalin',
    'vertical-redmond-bar'
  );
begin
  ParseResolutionMode('1920x1080', RW, RH);
  AssertEquals('Parse 1920', 1920, RW);
  AssertEquals('Parse 1080', 1080, RH);

  Doc := TMhDesignerDoc.Create;
  try
    BuildPresetDoc(Doc, mpkFpsOnly);
    W := Doc.Windows[0];
    W.Anchor := manTopRight;
    W.MarginX := 32;
    W.MarginY := 32;
    RecalculateAnchoredWindows(Doc, 1920, 1080);
    X1080 := W.PosX;
    AssertEquals('TopRight PosY = MarginY', 32, W.PosY);

    RecalculateAnchoredWindows(Doc, 2560, 1440);
    X1440 := W.PosX;
    AssertTrue('TopRight PosX shifts right on 1440p', X1440 - X1080 = 640);

    // All bundled themes must stay anchored top_left and within PasCube's 1920x1080
    // preview window even when the host canvas is 4K (3840x2160).
    RepoThemeDir := ExpandFileName(ExtractFilePath(ParamStr(0)) + '../../data/mangohud-next/themes');
    for i := 0 to High(BundledIds) do
    begin
      LayoutFile := IncludeTrailingPathDelimiter(RepoThemeDir) + BundledIds[i] + '/layout.json';
      AssertTrue('Bundled layout exists: ' + BundledIds[i], FileExists(LayoutFile));
      AssertTrue('Bundled layout loads: ' + BundledIds[i], Doc.LoadFromFile(LayoutFile));
      RecalculateAnchoredWindows(Doc, 3840, 2160);
      for wi := 0 to Doc.WindowCount - 1 do
      begin
        W := Doc.Windows[wi];
        MeasureDesignerWindow(W, WinW, WinH);
        AssertTrue(BundledIds[i] + ' anchor is top_left', W.Anchor = manTopLeft);
        AssertTrue(BundledIds[i] + ' PosX in [0..64]', (W.PosX >= 0) and (W.PosX <= 64));
        AssertTrue(BundledIds[i] + ' PosY in [0..64]', (W.PosY >= 0) and (W.PosY <= 64));
        AssertTrue(BundledIds[i] + ' fits inside 1920px preview width', W.PosX + WinW <= 1920);
      end;
    end;

    // Verify vertical-next-telemetry layout.json omits MANGOHUD NEXT and section height scales with AWinScale
    LayoutFile := IncludeTrailingPathDelimiter(RepoThemeDir) + 'vertical-next-telemetry/layout.json';
    LayoutSL := TStringList.Create;
    try
      LayoutSL.LoadFromFile(LayoutFile);
      AssertEquals('vertical-next-telemetry layout.json omits MANGOHUD NEXT', 0, Pos('MANGOHUD NEXT', LayoutSL.Text));
    finally
      LayoutSL.Free;
    end;
    AssertTrue('vertical-next-telemetry loads for scale check', Doc.LoadFromFile(LayoutFile));
    MeasureDesignerSection(Doc.Windows[0].Sections[0], SecW1, SecH1, ctmValues, 1.0);
    MeasureDesignerSection(Doc.Windows[0].Sections[0], SecW2, SecH2, ctmValues, 2.0);
    AssertTrue('Scaled section height doubles proportionally (including divider rows)',
      SecH2 >= SecH1 * 2 - 8);
  finally
    Doc.Free;
  end;
end;

procedure TMangoHudNextDesignerModelTests.TestCatalogGroupTaxonomy;
var
  Item: TMhChipCatalogItem;

  procedure CheckCat(const AId, AExpected: string);
  begin
    AssertTrue('catalog has ' + AId, FindChipCatalogItem(AId, Item));
    AssertEquals(AId + ' category', AExpected, Item.Category);
  end;

begin
  CheckCat('engine_name', 'Engine & Display');
  CheckCat('vulkan_driver', 'Engine & Display');
  CheckCat('refresh_fps', 'Engine & Display');
  CheckCat('hdr', 'Engine & Display');
  CheckCat('anti_lag', 'Engine & Display');
  CheckCat('resolution', 'Engine & Display');
  CheckCat('cpu_name', 'CPU & RAM');
  CheckCat('cpu_governor', 'CPU & RAM');
  CheckCat('fps', 'Performance');
  CheckCat('frametime', 'Performance');
  CheckCat('app_fps', 'Performance');
  CheckCat('hud_fps', 'Performance');
  CheckCat('frame_count', 'Performance');
  CheckCat('gpu_name', 'GPU');
  CheckCat('gpu_load', 'GPU');
  CheckCat('media', 'System & Extras');
  CheckCat('power_profile', 'System & Extras');
  CheckCat('graph', 'Widgets & Layout');
end;

procedure TMangoHudNextDesignerModelTests.TestChipAlignDefaultVsLeft;
var
  Doc, Doc2: TMhDesignerDoc;
  W: TMhWindow;
  S: TMhSection;
  R: TMhRow;
  C: TMhChip;
  YamlOut, JsonStr: string;
begin
  // Engine distinguishes Default (absent align) from explicit Left:
  // Default resolves to Left in column 0 and Right in later columns.
  AssertEquals('New chip defaults to maDefault', Ord(maDefault), Ord(TMhChip.Create.Align));
  AssertEquals('StrToAlign empty is default', Ord(maDefault), Ord(StrToAlign('')));
  AssertEquals('StrToAlign left is explicit', Ord(maLeft), Ord(StrToAlign('left')));
  AssertEquals('AlignToStr default', 'default', AlignToStr(maDefault));

  Doc := TMhDesignerDoc.Create;
  Doc2 := TMhDesignerDoc.Create;
  try
    W := TMhWindow.Create;
    S := TMhSection.Create;
    R := TMhRow.Create;
    C := TMhChip.Create;
    C.Kind := mckText; C.Text := 'L'; C.Align := maLeft;
    R.AddChip(C);
    C := TMhChip.Create;
    C.Kind := mckText; C.Text := 'D';
    R.AddChip(C);
    C := TMhChip.Create;
    C.Kind := mckText; C.Text := 'C'; C.Align := maCenter;
    R.AddChip(C);
    S.AddRow(R);
    W.AddSection(S);
    Doc.AddWindow(W);

    YamlOut := Doc.CompileHudYaml(0, 'ffffff');
    AssertTrue('Explicit left emitted to YAML', Pos('align: left', YamlOut) > 0);
    AssertTrue('Center emitted to YAML', Pos('align: center', YamlOut) > 0);
    AssertFalse('Default omitted from YAML', Pos('align: default', YamlOut) > 0);

    JsonStr := Doc.SaveToJson;
    AssertTrue('LoadFromJson succeeds', Doc2.LoadFromJson(JsonStr));
    AssertEquals('Left survives JSON round-trip', Ord(maLeft),
      Ord(Doc2.Windows[0].Sections[0].Rows[0].Chips[0].Align));
    AssertEquals('Default survives JSON round-trip', Ord(maDefault),
      Ord(Doc2.Windows[0].Sections[0].Rows[0].Chips[1].Align));
    AssertEquals('Center survives JSON round-trip', Ord(maCenter),
      Ord(Doc2.Windows[0].Sections[0].Rows[0].Chips[2].Align));
  finally
    Doc.Free;
    Doc2.Free;
  end;
end;

procedure TSubprocessCaptureTests.TestCaptureExceedsPipeCapacity;
var
  Output, ErrorOutput: string;
  Script: string;
begin
  // Regression for #522: read-after-exit capture deadlocks once the child
  // writes past the pipe buffer. Emit far more than any pipe (stdout and
  // stderr interleaved) and require the complete capture back.
  Script :=
    'i=0; while [ $i -lt 40 ]; do ' +
    'head -c 5000 /dev/zero | tr ''\0'' ''x''; ' +
    'head -c 4000 /dev/zero | tr ''\0'' ''e'' >&2; ' +
    'i=$((i+1)); done';
  AssertTrue('capture succeeds',
    CaptureCommandOutput('/bin/sh', ['-c', Script], Output, ErrorOutput));
  AssertEquals('full stdout captured', 200000, Length(Output));
  AssertEquals('full stderr captured', 160000, Length(ErrorOutput));
end;

procedure TSubprocessCaptureTests.TestCaptureLargeReleaseJsonParses;
var
  Output, ErrorOutput: string;
  Script: string;
  T0: QWord;
begin
  // Same capture the Is*UpdateAvailable checks use, against a release
  // body far beyond pipe capacity with the tag buried up front. The
  // leading sleep models a slow network: on the startup worker thread
  // this wait is what used to freeze the main window (#522).
  Script :=
    'sleep 2; printf ''{"tag_name":"v9.9.9","pad":"''; ' +
    'head -c 200000 /dev/zero | tr ''\0'' ''x''; printf ''"}''';
  T0 := GetTickCount64;
  AssertTrue('capture succeeds',
    CaptureCommandOutput('/bin/sh', ['-c', Script], Output, ErrorOutput));
  AssertTrue('slow child waited out', GetTickCount64 - T0 >= 1900);
  AssertTrue('body beyond pipe capacity', Length(Output) > 100000);
  AssertEquals('tag parsed from oversized body', 'v9.9.9',
    ParseVkSumiReleaseTag(Output));
end;

procedure TSubprocessCaptureTests.TestCaptureEmptyAndFailure;
var
  Output, ErrorOutput: string;
begin
  AssertFalse('missing executable fails',
    CaptureCommandOutput('/nonexistent/goverlay-no-such-cmd', [], Output, ErrorOutput));
  AssertFalse('non-zero exit fails',
    CaptureCommandOutput('/bin/sh', ['-c', 'exit 3'], Output, ErrorOutput));
  AssertTrue('empty success captured',
    CaptureCommandOutput('/bin/sh', ['-c', 'true'], Output, ErrorOutput));
  AssertEquals('empty output', '', Output);
end;

procedure TMangoHudNextDiscoveryTests.TestServerBinaryResolutionInTempDirs;
var
  Dir, FakeBin: string;
  SL: TStringList;
begin
  Dir := IncludeTrailingPathDelimiter(GetTempDir) + 'goverlay-disc-resolve-test';
  ForceDirectories(Dir);
  try
    FakeBin := Dir + 'mangohud-server';
    SL := TStringList.Create;
    try
      SL.Text := 'fake server';
      SL.SaveToFile(FakeBin);
    finally
      SL.Free;
    end;
    AssertEquals('first existing candidate wins', FakeBin,
      ResolveMangoHudNextServerBinaryIn([Dir + 'nope/mangohud-server', FakeBin]));
    AssertEquals('all missing resolves empty', '',
      ResolveMangoHudNextServerBinaryIn([Dir + 'nope/a', Dir + 'nope/b']));
    AssertEquals('empty input resolves empty', '',
      ResolveMangoHudNextServerBinaryIn([]));
  finally
    DeleteFile(FakeBin);
    RemoveDir(Dir);
  end;
end;

procedure TMangoHudNextDiscoveryTests.TestFingerprintStableAndSensitive;
var
  Dir, P: string;
  FS: TFileStream;
  B: Byte;
  FP1, FP2, Content: string;
begin
  Dir := IncludeTrailingPathDelimiter(GetTempDir) + 'goverlay-disc-fp-test';
  ForceDirectories(Dir);
  P := Dir + 'fake-server.bin';
  try
    FS := TFileStream.Create(P, fmCreate);
    try
      Content := 'hello mangohud-server world';
      FS.WriteBuffer(Content[1], Length(Content));
    finally
      FS.Free;
    end;
    FP1 := FingerprintFile(P);
    FP2 := FingerprintFile(P);
    AssertTrue('fingerprint non-empty', FP1 <> '');
    AssertEquals('same file same fingerprint', FP1, FP2);
    FS := TFileStream.Create(P, fmOpenReadWrite);
    try
      FS.Seek(3, soFromBeginning);
      B := Byte('X');
      FS.WriteBuffer(B, 1);
    finally
      FS.Free;
    end;
    AssertTrue('flipped byte changes fingerprint', FingerprintFile(P) <> FP1);
    AssertEquals('missing file fingerprint empty', '', FingerprintFile(P + '.absent'));
  finally
    DeleteFile(P);
    RemoveDir(Dir);
  end;
end;

procedure TMangoHudNextDiscoveryTests.TestPrintableTokenExtractionFixture;
var
  Dir, P: string;
  FS: TFileStream;
  Toks: TStringList;
  procedure W(const S: string);
  begin
    FS.WriteBuffer(S[1], Length(S));
  end;
  procedure W0;
  var
    Z: Byte;
  begin
    Z := 0;
    FS.WriteBuffer(Z, 1);
  end;
begin
  Dir := IncludeTrailingPathDelimiter(GetTempDir) + 'goverlay-disc-tokens-test';
  ForceDirectories(Dir);
  P := Dir + 'fixture.bin';
  Toks := TStringList.Create;
  try
    FS := TFileStream.Create(P, fmCreate);
    try
      W0; W('VRAM_USED'); W0; W('MEDIA_ALBUM'); W0; W('hello world'); W0;
    finally
      FS.Free;
    end;
    AssertTrue('extraction succeeds', ExtractPrintableTokens(P, Toks));
    // Only standalone identifier runs count; the 'hello world' sentence
    // run must not leak tokens.
    AssertEquals('planted token count', 2, Toks.Count);
    AssertEquals('token 0', 'VRAM_USED', Toks[0]);
    AssertEquals('token 1', 'MEDIA_ALBUM', Toks[1]);
  finally
    Toks.Free;
    DeleteFile(P);
    RemoveDir(Dir);
  end;
end;

procedure TMangoHudNextDiscoveryTests.TestAnchoredScanSyntheticTokens;
var
  Toks: TStringList;
  Found: array of TMhDiscoveredMetric;
  i: Integer;
  HasGPU, HasMedia, HasDeny: Boolean;
begin
  Toks := TStringList.Create;
  try
    Toks.Add('VRAM_USED');
    Toks.Add('NEW_GPU_METRIC_X');
    Toks.Add('DXVK');
    Toks.Add('MEDIA_TITLE');
    Toks.Add('MEDIA_SYNTHETIC');
    Toks.Add('something');
    Found := ScanTokensForMetrics(Toks);
    HasGPU := False; HasMedia := False; HasDeny := False;
    for i := 0 to High(Found) do
    begin
      if Found[i].BareKey = 'NEW_GPU_METRIC_X' then HasGPU := True;
      if Found[i].BareKey = 'MEDIA_SYNTHETIC' then HasMedia := True;
      if Found[i].BareKey = 'DXVK' then HasDeny := True;
    end;
    AssertTrue('GPU neighbour candidate found', HasGPU);
    AssertTrue('MEDIA_SYNTHETIC found', HasMedia);
    AssertFalse('denylisted DXVK not reported', HasDeny);
  finally
    Toks.Free;
  end;
end;

procedure TMangoHudNextDiscoveryTests.TestAnchoredScanRealServerBinary;
var
  Found: array of TMhDiscoveredMetric;
  i: Integer;
  HasDeny, HasPromotedDuplicate: Boolean;
begin
  if not FileExists('/usr/bin/mangohud-server') then
    Exit; // corpus only on installs shipping the real server binary
  Found := ScanBinaryFileForMetrics('/usr/bin/mangohud-server');
  HasDeny := False;
  HasPromotedDuplicate := False;
  for i := 0 to High(Found) do
  begin
    if Found[i].BareKey = 'DXVK' then HasDeny := True;
    if (Found[i].BareKey = 'MEDIA_ALBUM') or (Found[i].BareKey = 'MEDIA_ARTIST') or
       (Found[i].BareKey = 'REFRESH_FRAMETIME_MIN') then
      HasPromotedDuplicate := True;
  end;
  AssertFalse('DXVK not a discovered metric', HasDeny);
  AssertFalse('promoted built-in metrics not re-offered by binary scan', HasPromotedDuplicate);
end;

procedure TMangoHudNextDiscoveryTests.TestCategoryInferenceAndTitle;
var
  Toks: TStringList;
  Found: array of TMhDiscoveredMetric;
  i: Integer;
  M: TMhDiscoveredMetric;
  SeenGPU, SeenMedia: Boolean;
begin
  Toks := TStringList.Create;
  try
    Toks.Add('VRAM_USED');
    Toks.Add('NEW_GPU_METRIC_X');
    Toks.Add('MEDIA_TITLE');
    Toks.Add('MEDIA_SYNTHETIC');
    Found := ScanTokensForMetrics(Toks);
    SeenGPU := False; SeenMedia := False;
    for i := 0 to High(Found) do
    begin
      M := Found[i];
      if M.BareKey = 'NEW_GPU_METRIC_X' then
      begin
        SeenGPU := True;
        AssertEquals('GPU reference form', 'GPU.NEW_GPU_METRIC_X', M.MetricKey);
        AssertEquals('GPU category', 'GPU', M.Category);
      end;
      if M.BareKey = 'MEDIA_SYNTHETIC' then
      begin
        SeenMedia := True;
        AssertEquals('bare reference form', 'MEDIA_SYNTHETIC', M.MetricKey);
        AssertEquals('human title', 'Media Synthetic', M.Title);
      end;
    end;
    AssertTrue('GPU candidate present', SeenGPU);
    AssertTrue('MEDIA candidate present', SeenMedia);
    AssertEquals('humanize frametime min', 'Refresh Frametime Min',
      HumanizeMetricToken('REFRESH_FRAMETIME_MIN'));
    AssertEquals('section-aware RAM Total', 'RAM Total',
      HumanizeSectionMetricTitle('RAM', 'TOTAL'));
    AssertEquals('section-aware CPU Core Freq', 'CPU Core Freq',
      HumanizeSectionMetricTitle('CPU_CORE', 'FREQ'));
  finally
    Toks.Free;
  end;
end;

procedure TMangoHudNextDiscoveryTests.TestScanSilentFailure;
var
  Found: array of TMhDiscoveredMetric;
  St: TMhDiscoveryState;
  Dir, P: string;
  FS: TFileStream;
  i: Integer;
  B: Byte;
begin
  AssertEquals('empty path scans empty', 0, Length(ScanBinaryFileForMetrics('')));
  AssertEquals('missing file scans empty', 0,
    Length(ScanBinaryFileForMetrics('/nonexistent/mangohud-server')));
  Dir := IncludeTrailingPathDelimiter(GetTempDir) + 'goverlay-disc-garbage-test';
  ForceDirectories(Dir);
  P := Dir + 'garbage.bin';
  try
    FS := TFileStream.Create(P, fmCreate);
    try
      for i := 0 to 4095 do
      begin
        B := Byte((i * 37 + 11) mod 251);
        FS.WriteBuffer(B, 1);
      end;
    finally
      FS.Free;
    end;
    Found := ScanBinaryFileForMetrics(P);
    AssertEquals('garbage without anchors scans empty', 0, Length(Found));
    St := TMhDiscoveryState.Create;
    try
      St.Fingerprint := 'keep-me';
      St.Loaded := True;
      AssertFalse('scan of missing binary is a no-op',
        RunDiscoveryScan(St, '/nonexistent/mangohud-server'));
      AssertEquals('fingerprint untouched on failure', 'keep-me', St.Fingerprint);
    finally
      St.Free;
    end;
  finally
    DeleteFile(P);
    RemoveDir(Dir);
  end;
end;

procedure TMangoHudNextDiscoveryTests.TestDiscoveryStateRoundTrip;
var
  Dir, P: string;
  A, B: TMhDiscoveryState;
  M: TMhDiscoveredMetric;
  SL: TStringList;
begin
  Dir := IncludeTrailingPathDelimiter(GetTempDir) + 'goverlay-disc-state-test';
  ForceDirectories(Dir);
  P := Dir + 'state.json';
  A := TMhDiscoveryState.Create;
  B := TMhDiscoveryState.Create;
  try
    A.Fingerprint := '123:456:abcdef';
    A.PendingGen := 3;
    A.BannerDismissedGen := 1;
    A.SeenIds.Add('fps');
    A.PendingIds.Add('disc:bare:media_album');
    SetLength(A.Items, 1);
    M.Id := 'disc:bare:media_album';
    M.BareKey := 'MEDIA_ALBUM';
    M.Section := mdsBare;
    M.SectionName := 'BARE';
    M.Category := 'System & Extras';
    M.Title := 'Media Album';
    M.MetricKey := 'MEDIA_ALBUM';
    M.Color := 'ffffff';
    M.Role := 'text';
    A.Items[0] := M;
    A.Loaded := True;
    AssertTrue('state saves', SaveDiscoveryStateToFile(A, P));
    LoadDiscoveryStateFromFile(B, P);
    AssertTrue('state loads as loaded', B.Loaded);
    AssertEquals('fingerprint round-trips', '123:456:abcdef', B.Fingerprint);
    AssertEquals('pendingGen round-trips', 3, B.PendingGen);
    AssertEquals('seen contains fps', 0, B.SeenIds.IndexOf('fps'));
    AssertTrue('pending round-trips', B.IsPending('disc:bare:media_album'));
    AssertEquals('one item round-trips', 1, Length(B.Items));
    if Length(B.Items) = 1 then
      AssertEquals('item bare key round-trips', 'MEDIA_ALBUM', B.Items[0].BareKey);
    // Corrupt file loads as first-run defaults.
    SL := TStringList.Create;
    try
      SL.Text := '{not json!!';
      SL.SaveToFile(P);
    finally
      SL.Free;
    end;
    B.Clear;
    LoadDiscoveryStateFromFile(B, P);
    AssertFalse('corrupt state not loaded', B.Loaded);
    AssertEquals('corrupt state fingerprint empty', '', B.Fingerprint);
    LoadDiscoveryStateFromFile(B, P + '.absent');
    AssertFalse('absent state not loaded', B.Loaded);
  finally
    A.Free;
    B.Free;
    DeleteFile(P);
    RemoveDir(Dir);
  end;
end;

procedure TMangoHudNextDiscoveryTests.TestDiscoverySeedingAndGating;
var
  Dir, Bin, StatePath: string;
  FS: TFileStream;
  St: TMhDiscoveryState;
  Chip: TMhChip;
  procedure W(const S: string);
  begin
    FS.WriteBuffer(S[1], Length(S));
  end;
  procedure W0;
  var
    Z: Byte;
  begin
    Z := 0;
    FS.WriteBuffer(Z, 1);
  end;
begin
  Dir := IncludeTrailingPathDelimiter(GetTempDir) + 'goverlay-disc-gate-test';
  ForceDirectories(Dir);
  Bin := Dir + 'mangohud-server';
  StatePath := Dir + 'discovery-state.json';
  DiscoveryStatePathOverride := StatePath;
  St := TMhDiscoveryState.Create;
  try
    FS := TFileStream.Create(Bin, fmCreate);
    try
      W0; W('VRAM_USED'); W0; W('NEW_GPU_METRIC_X'); W0; W('MEDIA_TITLE'); W0; W('MEDIA_SYNTHETIC'); W0;
    finally
      FS.Free;
    end;
    // First run: seeds built-ins, finds new candidates as pending.
    AssertTrue('first scan runs', RunDiscoveryScan(St, Bin));
    AssertTrue('built-in fps seeded seen', St.IsSeen('fps'));
    AssertTrue('gpu candidate pending', St.IsPending('disc:gpu:new_gpu_metric_x'));
    AssertTrue('media candidate pending', St.IsPending('disc:bare:media_synthetic'));
    AssertTrue('gate fingerprint recorded', St.Fingerprint <> '');
    // Second run, unchanged binary: gated, no-op.
    AssertFalse('unchanged fingerprint skips scan', RunDiscoveryScan(St, Bin));
    AssertEquals('pending unchanged after gated run', 2, St.PendingCount);
    // Discovered item compiles to a working chip via the catalog builder.
    AssertEquals('two items recorded', 2, Length(St.Items));
    if Length(St.Items) > 0 then
    begin
      ApplyDiscoveredItemsToCatalog(St.Items);
      try
        Chip := CreateChipFromCatalog('disc:bare:media_synthetic');
        try
          AssertTrue('chip created', Assigned(Chip));
          AssertEquals('chip kind metric', Ord(mckMetric), Ord(Chip.Kind));
          AssertEquals('chip metric key', 'MEDIA_SYNTHETIC', Chip.MetricKey);
        finally
          Chip.Free;
        end;
      finally
        ClearDiscoveredChipCatalogItems;
      end;
    end;
  finally
    DiscoveryStatePathOverride := '';
    St.Free;
    DeleteFile(Bin);
    DeleteFile(StatePath);
    RemoveDir(Dir);
  end;
end;

procedure TMangoHudNextDiscoveryTests.TestGetMetricsParserFixture;
var
  Path: string;
  SL: TStringList;
  Items: TMhDiscoveredMetricArray;
  i: Integer;
  FoundCoreFreq, FoundVramTotal, FoundMedia, FoundSeries, FoundHudFtMin: Boolean;

  function FindByKey(const AKey: string): Integer;
  var
    j: Integer;
  begin
    Result := -1;
    for j := 0 to High(Items) do
      if Items[j].MetricKey = AKey then
      begin
        Result := j;
        Break;
      end;
  end;

begin
  Path := ExtractFilePath(ParamStr(0)) + 'fixtures' + DirectorySeparator +
    'get_metrics_sample.json';
  if not FileExists(Path) then
    Path := 'tests/logic/fixtures/get_metrics_sample.json';
  AssertTrue('get_metrics fixture exists: ' + Path, FileExists(Path));
  SL := TStringList.Create;
  try
    SL.LoadFromFile(Path);
    AssertTrue('reference get_metrics output parses',
      ParseGetMetricsJson(SL.Text, Items));
  finally
    SL.Free;
  end;
  AssertEquals('11 fixture leaves are discovered (remaining non-built-in after promotion)',
    11, Length(Items));

  FoundCoreFreq := False;
  FoundVramTotal := False;
  FoundMedia := False;
  FoundSeries := False;
  FoundHudFtMin := False;
  for i := 0 to High(Items) do
  begin
    if Items[i].MetricKey = 'CPU.CORE_SYNTHETIC_FREQ' then
    begin
      FoundCoreFreq := True;
      AssertEquals('per-core freq category', 'CPU & RAM', Items[i].Category);
      AssertEquals('per-core freq type', 'int', Items[i].MetricType);
      AssertEquals('per-core freq unit', 'MHz', Items[i].MetricUnit);
      AssertEquals('per-core freq id', 'disc:cpu_core:synthetic_freq', Items[i].Id);
      AssertEquals('per-core freq title', 'CPU Core Synthetic Freq', Items[i].Title);
    end;
    if Items[i].MetricKey = 'GPU.VRAM_SYNTHETIC_TOTAL' then
    begin
      FoundVramTotal := True;
      AssertEquals('vram total type', 'float', Items[i].MetricType);
      AssertEquals('vram total unit', 'GiB', Items[i].MetricUnit);
      AssertEquals('vram total category', 'GPU', Items[i].Category);
    end;
    if Items[i].MetricKey = 'MEDIA_SYNTHETIC' then
    begin
      FoundMedia := True;
      AssertEquals('system global category', 'System & Extras', Items[i].Category);
      AssertEquals('global id uses bare section', 'disc:bare:media_synthetic', Items[i].Id);
    end;
    if Items[i].MetricKey = 'SYNTHETIC_FRAMETIMES' then
    begin
      FoundSeries := True;
      AssertEquals('series type', 'float[]', Items[i].MetricType);
    end;
    if Items[i].MetricKey = 'HUD_SYNTHETIC_MIN' then
    begin
      FoundHudFtMin := True;
      AssertEquals('client numeric global category', 'Performance', Items[i].Category);
    end;
    AssertTrue('built-in GPU.TEMP not re-offered', Items[i].MetricKey <> 'GPU.TEMP');
    AssertTrue('built-in FPS not re-offered', Items[i].MetricKey <> 'FPS');
    AssertTrue('promoted MEDIA_ALBUM not re-offered', Items[i].MetricKey <> 'MEDIA_ALBUM');
    AssertTrue('promoted CPU.CORE_FREQ not re-offered', Items[i].MetricKey <> 'CPU.CORE_FREQ');
  end;
  AssertTrue('CPU.CORE_SYNTHETIC_FREQ discovered', FoundCoreFreq);
  AssertTrue('GPU.VRAM_SYNTHETIC_TOTAL discovered', FoundVramTotal);
  AssertTrue('MEDIA_SYNTHETIC discovered', FoundMedia);
  AssertTrue('SYNTHETIC_FRAMETIMES discovered', FoundSeries);
  AssertTrue('HUD_SYNTHETIC_MIN discovered', FoundHudFtMin);
  AssertEquals('FindByKey helper sanity', -1, FindByKey('GPU.TEMP'));
end;

procedure TMangoHudNextDiscoveryTests.TestGetMetricsParserRejectsGarbage;
var
  Items: TMhDiscoveredMetricArray;
begin
  AssertFalse('empty input rejected', ParseGetMetricsJson('', Items));
  AssertEquals('empty input yields no items', 0, Length(Items));
  AssertFalse('non-json rejected', ParseGetMetricsJson('not json!!', Items));
  AssertFalse('empty object rejected', ParseGetMetricsJson('{}', Items));
  AssertFalse('empty sections rejected', ParseGetMetricsJson('{"system":{}}', Items));
  AssertEquals('rejections yield no items', 0, Length(Items));
end;

procedure TMangoHudNextDiscoveryTests.TestGetMetricsRunnerStub;
var
  Dir, StubOk, StubFail, Text: string;
begin
  Dir := IncludeTrailingPathDelimiter(GetTempDir) + 'goverlay-gm-runner-test';
  ForceDirectories(Dir);
  StubOk := Dir + 'mangohud-next';
  StubFail := Dir + 'mangohud-next-fail';
  try
    WriteDiscoveryDummyFile(StubOk,
      '#!/bin/sh' + LineEnding +
      'echo ''{"system":{"GPU":{"NEW_X":{"type":"float","unit":"W"}}}}''' + LineEnding,
      True);
    WriteDiscoveryDummyFile(StubFail,
      '#!/bin/sh' + LineEnding + 'exit 1' + LineEnding, True);
    AssertTrue('stub success returns output', RunGetMetricsText(StubOk, Text));
    AssertTrue('stub output contains leaf', Pos('NEW_X', Text) > 0);
    AssertFalse('non-zero exit is failure', RunGetMetricsText(StubFail, Text));
    AssertFalse('missing executable is failure',
      RunGetMetricsText(Dir + 'does-not-exist', Text));
  finally
    DeleteFile(StubOk);
    DeleteFile(StubFail);
    RemoveDir(Dir);
  end;
end;

procedure TMangoHudNextDiscoveryTests.TestGetMetricsDiscoveryAndFallback;
var
  Dir, StubOk, StubFail, Bin, StatePath: string;
  FS: TFileStream;
  St: TMhDiscoveryState;
  GenBefore: Integer;

  procedure W(const S: string);
  begin
    FS.WriteBuffer(S[1], Length(S));
  end;
  procedure W0;
  var
    Z: Byte;
  begin
    Z := 0;
    FS.WriteBuffer(Z, 1);
  end;

begin
  Dir := IncludeTrailingPathDelimiter(GetTempDir) + 'goverlay-gm-discovery-test';
  ForceDirectories(Dir);
  StubOk := Dir + 'mangohud-next';
  StubFail := Dir + 'mangohud-next-fail';
  Bin := Dir + 'mangohud-server';
  StatePath := Dir + 'discovery-state.json';
  DiscoveryStatePathOverride := StatePath;
  St := TMhDiscoveryState.Create;
  try
    WriteDiscoveryDummyFile(StubOk,
      '#!/bin/sh' + LineEnding +
      'echo ''{"system":{"GPU":{"NEW_X":{"type":"float","unit":"W"}},"GLOBAL":{"MEDIA_SYNTHETIC":{"type":"string"}}}}''' + LineEnding,
      True);
    WriteDiscoveryDummyFile(StubFail,
      '#!/bin/sh' + LineEnding + 'exit 1' + LineEnding, True);
    FS := TFileStream.Create(Bin, fmCreate);
    try
      W0; W('VRAM_USED'); W0; W('NEW_GPU_METRIC_X'); W0; W('MEDIA_TITLE'); W0; W('MEDIA_SYNTHETIC'); W0;
    finally
      FS.Free;
    end;

    // Primary source: get_metrics answers, both metrics pending, gm: fingerprint.
    AssertTrue('get_metrics discovery handled', RunGetMetricsDiscovery(St, StubOk));
    AssertTrue('gm fingerprint recorded', Pos('gm:', St.Fingerprint) = 1);
    AssertTrue('new_x pending', St.IsPending('disc:gpu:new_x'));
    AssertTrue('media_synthetic pending', St.IsPending('disc:bare:media_synthetic'));
    AssertEquals('two items from stub', 2, Length(St.Items));

    // Unchanged response: handled no-op, generation frozen.
    GenBefore := St.PendingGen;
    AssertTrue('unchanged get_metrics still handled (no fallback)',
      RunGetMetricsDiscovery(St, StubOk));
    AssertEquals('pending gen frozen on unchanged fingerprint',
      GenBefore, St.PendingGen);

    // Seen survives a later binary-scan run (cross-source, stable ids):
    // mark media_album seen by insertion-equivalent, then fall back.
    St.MarkSeen('disc:bare:media_album');
    AssertFalse('failing runner reports unhandled',
      RunGetMetricsDiscovery(St, StubFail));
    AssertTrue('binary scan runs after get_metrics failure',
      RunDiscoveryScan(St, Bin));
    AssertTrue('scan fingerprint recorded with bin: prefix',
      Pos('bin:', St.Fingerprint) = 1);
    AssertTrue('media_album seen state preserved across sources',
      St.IsSeen('disc:bare:media_album'));
    AssertFalse('media_album not re-pended after source switch',
      St.IsPending('disc:bare:media_album'));
    AssertTrue('scan still finds its own pending candidate',
      St.IsPending('disc:gpu:new_gpu_metric_x'));
  finally
    DiscoveryStatePathOverride := '';
    St.Free;
    DeleteFile(StubOk);
    DeleteFile(StubFail);
    DeleteFile(Bin);
    DeleteFile(StatePath);
    RemoveDir(Dir);
  end;
end;

procedure TMangoHudNextDiscoveryTests.TestDiscoveredCatalogTypeUnitGraph;
var
  M: TMhDiscoveredMetric;
  Item: TMhChipCatalogItem;
begin
  FillChar(M, SizeOf(M), 0);
  M.Id := 'disc:gpu:power_limit_x';
  M.BareKey := 'POWER_LIMIT_X';
  M.MetricKey := 'GPU.POWER_LIMIT_X';
  M.Category := 'GPU';
  M.Title := 'Power Limit X';
  M.MetricType := 'float';
  M.MetricUnit := 'W';
  Item := DiscoveredMetricToCatalogItem(M);
  AssertEquals('metric kind', Ord(mckMetric), Ord(Item.Kind));
  AssertEquals('float precision', 1, Item.DefaultPrecision);
  AssertEquals('unit mode custom', Ord(mumCustom), Ord(Item.DefaultUnitMode));
  AssertEquals('custom unit carried', 'W', Item.DefaultCustomUnit);

  M.MetricType := 'int';
  M.MetricUnit := 'MHz';
  Item := DiscoveredMetricToCatalogItem(M);
  AssertEquals('int precision', 0, Item.DefaultPrecision);
  AssertEquals('int unit carried', 'MHz', Item.DefaultCustomUnit);

  M.MetricType := 'float[]';
  M.MetricUnit := '';
  Item := DiscoveredMetricToCatalogItem(M);
  AssertEquals('series becomes graph kind', Ord(mckGraph), Ord(Item.Kind));

  M.MetricType := 'string';
  Item := DiscoveredMetricToCatalogItem(M);
  AssertEquals('string precision auto', -1, Item.DefaultPrecision);
  AssertEquals('string unit auto', Ord(mumAuto), Ord(Item.DefaultUnitMode));

  M.MetricType := '';
  M.MetricUnit := '';
  Item := DiscoveredMetricToCatalogItem(M);
  AssertEquals('scan-era metric keeps legacy defaults', -1, Item.DefaultPrecision);
  AssertEquals('scan-era metric unit auto', Ord(mumAuto), Ord(Item.DefaultUnitMode));
end;

procedure TMangoHudNextDiscoveryTests.TestCatalogDiscoveredTail;
const
  PromotedIds: array[0..19] of string = (
    'app_frametime', 'app_frametime_min', 'app_frametime_max', 'app_frametimes',
    'hud_frametime', 'hud_frametime_min', 'hud_frametime_max', 'hud_frametimes',
    'refresh_frametime', 'refresh_frametime_min', 'refresh_frametime_max', 'refresh_frametimes',
    'focused', 'focused_seats', 'vram_total', 'proc_gtt',
    'cpu_core_freq', 'ram_total', 'media_album', 'media_artist'
  );
var
  Before, i, pi: Integer;
  Cat: array[0..0] of TMhChipCatalogItem;
  Found, PItem, DItem: TMhChipCatalogItem;
  Chip, DChip: TMhChip;
  PSample: string;
  DM: TMhDiscoveredMetric;
begin
  Before := GetBuiltInChipCatalogCount;
  AssertEquals('no tail initially', Before, GetChipCatalogCount);
  FillChar(Cat[0], SizeOf(Cat[0]), 0);
  Cat[0].Id := 'disc:gpu:power_sparkle';
  Cat[0].Title := 'Power Sparkle';
  Cat[0].Category := 'GPU';
  Cat[0].Description := 'test';
  Cat[0].Kind := mckMetric;
  Cat[0].MetricKey := 'GPU.POWER_SPARKLE';
  Cat[0].DefaultColor := '2e9762';
  Cat[0].DefaultRole := 'gpu';
  Cat[0].DefaultPrecision := -1;
  Cat[0].DefaultUnitMode := mumAuto;
  SetDiscoveredChipCatalogItems(Cat);
  try
    AssertEquals('tail extends count', Before + 1, GetChipCatalogCount);
    AssertEquals('built-in head unchanged', 'fps', GetChipCatalogItem(0).Id);
    AssertEquals('tail item resolves', 'disc:gpu:power_sparkle', GetChipCatalogItem(Before).Id);
    AssertTrue('tail item findable', FindChipCatalogItem('disc:gpu:power_sparkle', Found));
    AssertEquals('found metric key', 'GPU.POWER_SPARKLE', Found.MetricKey);
    Chip := CreateChipFromCatalog('disc:gpu:power_sparkle');
    try
      AssertEquals('chip metric key', 'GPU.POWER_SPARKLE', Chip.MetricKey);
      AssertEquals('chip kind metric', Ord(mckMetric), Ord(Chip.Kind));
    finally
      Chip.Free;
    end;
    i := Before; // keep index referenced for clarity
    AssertEquals('tail index sane', Before, i);
  finally
    ClearDiscoveredChipCatalogItems;
  end;
  AssertEquals('tail cleared', Before, GetChipCatalogCount);

  // Verify all 20 promoted upstream metrics have curated descriptions and samples
  // (none falling back to generic "Discovered in installed..." or echoing Title).
  for pi := 0 to High(PromotedIds) do
    begin
      AssertTrue('promoted catalog item exists: ' + PromotedIds[pi],
        FindChipCatalogItem(PromotedIds[pi], PItem));
      AssertTrue('promoted description non-generic: ' + PromotedIds[pi],
        (Trim(PItem.Description) <> '') and
        (Pos('Discovered in installed', PItem.Description) = 0));
      PSample := MockSampleTextForCatalogItem(PItem);
      AssertTrue('promoted sample non-empty: ' + PromotedIds[pi], Trim(PSample) <> '');
      if PItem.Kind <> mckGraph then
        AssertTrue('promoted sample differs from title: ' + PromotedIds[pi],
          not SameText(PSample, PItem.Title));
    end;

    // Fallback synthesis for future unknown discovered metrics:
    // informative description + unit/type-aware sample.
    FillChar(DM, SizeOf(DM), 0);
    DM.Id := 'disc:gpu:new_watt';
    DM.BareKey := 'NEW_WATT';
    DM.Section := mdsGPU;
    DM.SectionName := 'GPU';
    DM.Category := 'GPU';
    DM.Title := HumanizeSectionMetricTitle('GPU', 'NEW_WATT');
    DM.MetricKey := 'GPU.NEW_WATT';
    DM.MetricType := 'float';
    DM.MetricUnit := 'W';
    DItem := DiscoveredMetricToCatalogItem(DM);
    AssertTrue('fallback desc includes key', Pos('GPU.NEW_WATT', DItem.Description) > 0);
    AssertTrue('fallback desc includes type and unit', Pos('float in W', DItem.Description) > 0);
    DChip := TMhChip.Create;
    try
      DChip.Kind := mckMetric;
      DChip.MetricKey := DM.MetricKey;
      DChip.Precision := 1;
      DChip.UnitMode := mumCustom;
      DChip.CustomUnit := 'W';
      AssertEquals('unit-aware W sample', '125 W', MockSampleTextForChip(DChip));

      DChip.MetricKey := 'SYNTHETIC_STR';
      DChip.Precision := -1;
      DChip.UnitMode := mumAuto;
      DChip.CustomUnit := '';
      AssertEquals('unitless string sample', 'sample', MockSampleTextForChip(DChip));
  finally
    DChip.Free;
  end;
end;

procedure TMangoHudNextDiscoveryTests.TestDowngradeReconciliation;
var
  Dir, Bin, StatePath: string;
  FS: TFileStream;
  St: TMhDiscoveryState;
  Chip: TMhChip;
  M: TMhDiscoveredMetric;
  procedure W(const S: string);
  begin
    FS.WriteBuffer(S[1], Length(S));
  end;
  procedure W0;
  var
    Z: Byte;
  begin
    Z := 0;
    FS.WriteBuffer(Z, 1);
  end;
begin
  Dir := IncludeTrailingPathDelimiter(GetTempDir) + 'goverlay-disc-downgrade-test';
  ForceDirectories(Dir);
  Bin := Dir + 'mangohud-server';
  StatePath := Dir + 'discovery-state.json';
  DiscoveryStatePathOverride := StatePath;
  St := TMhDiscoveryState.Create;
  Chip := nil;
  try
    // A chip already placed in a user layout, built from the old catalog.
    M.Id := 'disc:gpu:removed_metric_x';
    M.BareKey := 'REMOVED_METRIC_X';
    M.Section := mdsGPU;
    M.SectionName := 'GPU';
    M.Category := 'GPU';
    M.Title := 'Removed Metric X';
    M.MetricKey := 'GPU.REMOVED_METRIC_X';
    M.Color := '2e9762';
    M.Role := 'gpu';
    SetLength(St.Items, 1);
    St.Items[0] := M;
    St.PendingIds.Add(M.Id);
    St.Fingerprint := 'old-fingerprint';
    St.Loaded := True;
    Chip := TMhChip.Create;
    Chip.Kind := mckMetric;
    Chip.MetricKey := M.MetricKey;
    // Downgraded server binary: known anchors only, candidate gone.
    FS := TFileStream.Create(Bin, fmCreate);
    try
      W0; W('VRAM_USED'); W0; W('MEDIA_TITLE'); W0;
    finally
      FS.Free;
    end;
    RunDiscoveryScan(St, Bin);
    AssertEquals('items reconciled away', 0, Length(St.Items));
    AssertEquals('pending pruned', 0, St.PendingCount);
    AssertEquals('placed chip metric key untouched', 'GPU.REMOVED_METRIC_X', Chip.MetricKey);
  finally
    Chip.Free;
    DiscoveryStatePathOverride := '';
    St.Free;
    DeleteFile(Bin);
    DeleteFile(StatePath);
    RemoveDir(Dir);
  end;
end;

procedure TMangoHudNextDiscoveryTests.TestDiscoveredCategoryAssignment;
var
  Arr: TMhDiscoveredMetricArray;
  Pending: TStringList;
  Idx: Integer;
begin
  SetLength(Arr, 2);
  Arr[0].Id := 'disc:gpu:vram_total';
  Arr[0].BareKey := 'VRAM_TOTAL';
  Arr[0].Section := mdsGPU;
  Arr[0].SectionName := 'GPU';
  Arr[0].Category := 'GPU';
  Arr[0].Title := 'VRAM Total';
  Arr[0].MetricKey := 'GPU.VRAM_TOTAL';
  Arr[0].Color := 'ad64c1';
  Arr[0].Role := 'text';
  Arr[1].Id := 'disc:bare: mystery_metric';
  Arr[1].BareKey := 'MYSTERY_METRIC';
  Arr[1].Section := mdsBare;
  Arr[1].SectionName := 'BARE';
  Arr[1].Category := '';
  Arr[1].Title := 'Mystery Metric';
  Arr[1].MetricKey := 'MYSTERY_METRIC';
  Arr[1].Color := 'ffffff';
  Arr[1].Role := 'text';
  Pending := TStringList.Create;
  try
    Pending.Add(Arr[0].Id);
    Pending.Add(Arr[1].Id);
    ApplyDiscoveredItemsToCatalog(Arr, Pending);
    try
      Idx := GetChipCatalogCount - 2;
      AssertEquals('pending item born in inferred category', 'GPU',
        GetChipCatalogItem(Idx).Category);
      AssertEquals('uncategorized item lands in Uncategorized', 'Uncategorized',
        GetChipCatalogItem(Idx + 1).Category);
    finally
      ClearDiscoveredChipCatalogItems;
    end;
  finally
    Pending.Free;
  end;
end;

procedure TMangoHudNextDiscoveryTests.TestOptionDiscoveryScanAndDenylist;
var
  Toks: TStringList;
  Offsets: array of Int64;
  Found: TMhDiscoveredOptionArray;
  RealFound: TMhDiscoveredOptionArray;
  i: Integer;
  HasFpsMethod, HasVsync: Boolean;
begin
  Toks := TStringList.Create;
  try
    Toks.Add('zwlr_layer_surface_v1');
    Toks.Add('cpu_sensor');
    Toks.Add('font');
    Toks.Add('font_size');
    Toks.Add('fps_limit');
    Toks.Add('fps_limit_method');
    Toks.Add('vsync');
    Toks.Add('no_display');
    Toks.Add('remember_focus');
    Toks.Add('validate_table');
    Toks.Add('padding');
    Toks.Add('trim_background');
    Toks.Add('cols');
    SetLength(Offsets, Toks.Count);
    for i := 0 to Toks.Count - 1 do
      Offsets[i] := 1000 + i * 16;

    Found := ScanTokensForOptionsAtOffsets(Toks, Offsets);
    HasFpsMethod := False;
    HasVsync := False;
    for i := 0 to High(Found) do
    begin
      if Found[i].Key = 'fps_limit_method' then HasFpsMethod := True;
      if Found[i].Key = 'vsync' then HasVsync := True;
      AssertFalse('built-in option must not be discovered: ' + Found[i].Key,
        IsBuiltInMangoHudNextOption(Found[i].Key));
      AssertTrue('unexpected false positive: ' + Found[i].Key,
        (Found[i].Key = 'fps_limit_method') or (Found[i].Key = 'vsync'));
    end;
    AssertEquals('exact option count from synthetic scan', 2, Length(Found));
    AssertTrue('fps_limit_method discovered', HasFpsMethod);
    AssertTrue('vsync discovered', HasVsync);
  finally
    Toks.Free;
  end;

  if FileExists('/usr/bin/mangohud-server') then
  begin
    RealFound := ScanBinaryFileForOptions('/usr/bin/mangohud-server');
    AssertEquals('no false positives on installed /usr/bin/mangohud-server',
      0, Length(RealFound));
  end;
end;

procedure TMangoHudNextDiscoveryTests.TestOptionDiscoveryStateRoundTripAndReconcile;
var
  Dir, StateFile, OldOverride: string;
  St, St2: TMhDiscoveryState;
  Found1, Found2: TMhDiscoveredOptionArray;
  Added: Boolean;
  LegacySL: TStringList;
begin
  Dir := IncludeTrailingPathDelimiter(GetTempDir) + 'mh_opt_disc_' + IntToStr(Random(999999));
  ForceDirectories(Dir);
  StateFile := IncludeTrailingPathDelimiter(Dir) + 'discovery.json';
  OldOverride := DiscoveryStatePathOverride;
  DiscoveryStatePathOverride := StateFile;
  St := TMhDiscoveryState.Create;
  St2 := TMhDiscoveryState.Create;
  LegacySL := TStringList.Create;
  try
    // Legacy JSON without option fields loads cleanly
    LegacySL.Text := '{"fingerprint":"gm:1234","pendingGen":1,"bannerDismissedGen":0,"seen":["fps"],"pending":[],"announced":[],"items":[]}';
    LegacySL.SaveToFile(StateFile);
    LoadDiscoveryState(St);
    AssertTrue('legacy file loaded', St.Loaded);
    AssertEquals('legacy optionFingerprint empty', '', St.OptionFingerprint);
    AssertEquals('legacy optionItems empty', 0, Length(St.OptionItems));

    SeedOptionDiscoveryState(St);
    AssertTrue('font seeded as seen', St.IsOptionSeen('opt:font'));
    AssertTrue('blacklist seeded as seen', St.IsOptionSeen('opt:blacklist'));

    SetLength(Found1, 2);
    Found1[0].Id := 'opt:fps_limit_method';
    Found1[0].Key := 'fps_limit_method';
    Found1[0].Title := 'FPS Limit Method';
    Found1[0].OptionType := 'string';
    Found1[0].DefaultVal := 'early';
    Found1[0].Description := 'Method used to limit FPS';
    Found1[1].Id := 'opt:vsync';
    Found1[1].Key := 'vsync';
    Found1[1].Title := 'Vsync';
    Found1[1].Description := 'Discovered option (vsync)';

    ReconcileDiscoveredOptions(St, Found1, 'opt:bin:abc', Added);
    AssertTrue('new options added as pending', Added);
    AssertEquals('two pending options', 2, St.PendingOptionCount);
    AssertTrue('has unannounced pending options', St.HasUnannouncedPendingOptions);
    AssertTrue('banner visible for pending options', St.BannerVisible);

    St.MarkOptionAnnounced('opt:fps_limit_method');
    St.MarkOptionSeen('opt:vsync');
    AssertTrue('fps_limit_method announced', St.IsOptionAnnounced('opt:fps_limit_method'));
    AssertTrue('vsync seen', St.IsOptionSeen('opt:vsync'));
    AssertFalse('vsync no longer pending', St.IsOptionPending('opt:vsync'));
    AssertTrue('save succeeded', SaveDiscoveryStateToFile(St, StateFile));

    LoadDiscoveryStateFromFile(St2, StateFile);
    AssertEquals('optionFingerprint round-trip', 'opt:bin:abc', St2.OptionFingerprint);
    AssertEquals('optionItems count round-trip', 2, Length(St2.OptionItems));
    AssertEquals('default value round-trip', 'early', St2.OptionItems[0].DefaultVal);
    AssertTrue('pending preserved', St2.IsOptionPending('opt:fps_limit_method'));
    AssertTrue('announced preserved', St2.IsOptionAnnounced('opt:fps_limit_method'));
    AssertTrue('seen preserved', St2.IsOptionSeen('opt:vsync'));

    // Downgrade prunes removed pending option
    SetLength(Found2, 0);
    ReconcileDiscoveredOptions(St2, Found2, 'opt:bin:def', Added);
    AssertFalse('no options added on downgrade', Added);
    AssertEquals('pending pruned on downgrade', 0, St2.PendingOptionCount);
  finally
    LegacySL.Free;
    St2.Free;
    St.Free;
    DiscoveryStatePathOverride := OldOverride;
    DeleteDirectory(Dir, False);
  end;
end;

procedure TMangoHudNextDiscoveryTests.TestGetOptionsJsonParsing;
var
  Opts: TMhDiscoveredOptionArray;
  Ok: Boolean;
begin
  Ok := ParseGetOptionsJson(
    '{"font":{"type":"string","default":"default"},' +
    '"fps_limit_method":{"type":"string","default":"early","description":"Timing mode"},' +
    '"show_frame_id":{"type":"bool","default":false}}',
    Opts);
  AssertTrue('direct object parsed', Ok);
  AssertEquals('deduped built-in font leaving 2', 2, Length(Opts));
  AssertEquals('first key', 'fps_limit_method', Opts[0].Key);
  AssertEquals('first default', 'early', Opts[0].DefaultVal);
  AssertEquals('first desc', 'Timing mode', Opts[0].Description);
  AssertEquals('second key', 'show_frame_id', Opts[1].Key);
  AssertEquals('second default bool', 'false', Opts[1].DefaultVal);

  Ok := ParseGetOptionsJson(
    '{"options":{"fps_limit":{"type":"float","default":0},' +
    '"alpha":{"type":"float","default":0.8}}}',
    Opts);
  AssertTrue('wrapped options object parsed', Ok);
  AssertEquals('deduped built-in fps_limit leaving 1', 1, Length(Opts));
  AssertEquals('wrapped key', 'alpha', Opts[0].Key);
  AssertEquals('wrapped type', 'float', Opts[0].OptionType);
  AssertEquals('wrapped default', '0.8', Opts[0].DefaultVal);

  AssertFalse('garbage rejected', ParseGetOptionsJson('not json', Opts));
  AssertEquals('garbage yields empty array', 0, Length(Opts));
end;

procedure TMangoHudNextDiscoveryTests.TestExtraOptionsYamlEmissionAndPersistence;
var
  Dir, StateFile: string;
  Cfg, Cfg2: TMangoHudNextConfig;
  Yaml: string;
begin
  Dir := IncludeTrailingPathDelimiter(GetTempDir) + 'mh_extra_opts_' + IntToStr(Random(999999));
  ForceDirectories(Dir);
  StateFile := IncludeTrailingPathDelimiter(Dir) + 'mangohud-next.conf';
  Cfg := TMangoHudNextConfig.Create;
  Cfg2 := TMangoHudNextConfig.Create;
  try
    Cfg.ExtraOptions.Values['vsync_mode'] := 'mailbox';
    Cfg.ExtraOptions.Values['enable_hdr'] := 'true';
    Cfg.ExtraOptions.Values['poll_interval'] := '0.5';
    Cfg.ExtraOptions.Values['empty_opt'] := '';
    Cfg.ExtraOptions.Values['font'] := 'should_skip_builtin';

    Yaml := Cfg.GenerateYaml;
    AssertTrue('string extra option quoted', Pos('  vsync_mode: "mailbox"', Yaml) > 0);
    AssertTrue('bool extra option unquoted', Pos('  enable_hdr: true', Yaml) > 0);
    AssertTrue('float extra option unquoted', Pos('  poll_interval: 0.5', Yaml) > 0);
    AssertTrue('empty extra option skipped', Pos('empty_opt:', Yaml) = 0);
    AssertTrue('built-in override skipped', Pos('should_skip_builtin', Yaml) = 0);

    Cfg.SaveToFile(StateFile);
    Cfg2.LoadFromFile(StateFile);
    AssertEquals('vsync_mode persisted', 'mailbox', Cfg2.ExtraOptions.Values['vsync_mode']);
    AssertEquals('enable_hdr persisted', 'true', Cfg2.ExtraOptions.Values['enable_hdr']);
    AssertEquals('poll_interval persisted', '0.5', Cfg2.ExtraOptions.Values['poll_interval']);
    AssertEquals('empty_opt not persisted', '', Cfg2.ExtraOptions.Values['empty_opt']);
  finally
    Cfg2.Free;
    Cfg.Free;
    DeleteDirectory(Dir, False);
  end;
end;

procedure TMangoHudNextDiscoveryTests.TestInventoryImplementedAndPending;
var
  Inv: TMhInventoryArray;
begin
  Inv := BuildMangoHudNextInventoryFromJson(
    '{"system":{"GPU":{"TEMP":{"type":"int","unit":"C"},"HOTSPOT_POWER":{"type":"float","unit":"W"}}},"client":{}}',
    '{"fps_limit":{"type":"float","default":0},"fps_limit_method":{"type":"string","default":"early"}}',
    '');
  AssertEquals('inventory total count', 4, Length(Inv));

  AssertFalse('first item not implemented', Inv[0].Implemented);
  AssertEquals('first item kind is chip', 'chip', Inv[0].Kind);
  AssertEquals('first item key', 'GPU.HOTSPOT_POWER', Inv[0].Key);

  AssertFalse('second item not implemented', Inv[1].Implemented);
  AssertEquals('second item kind is option', 'option', Inv[1].Kind);
  AssertEquals('second item key', 'fps_limit_method', Inv[1].Key);

  AssertTrue('third item implemented', Inv[2].Implemented);
  AssertEquals('third item kind is chip', 'chip', Inv[2].Kind);
  AssertEquals('third item key', 'GPU.TEMP', Inv[2].Key);

  AssertTrue('fourth item implemented', Inv[3].Implemented);
  AssertEquals('fourth item kind is option', 'option', Inv[3].Kind);
  AssertEquals('fourth item key', 'fps_limit', Inv[3].Key);
end;

procedure TMangoHudNextDesignerModelTests.TestMinimalStackNoChipBgDividers;
var
  Doc: TMhDesignerDoc;
  LayoutPath, YamlOut: string;
begin
  LayoutPath := ExtractFilePath(ParamStr(0)) + '..' + DirectorySeparator + '..' +
    DirectorySeparator + 'data' + DirectorySeparator + 'mangohud-next' +
    DirectorySeparator + 'themes' + DirectorySeparator + 'vertical-minimal-stack' +
    DirectorySeparator + 'layout.json';
  AssertTrue('vertical-minimal-stack layout.json exists', FileExists(LayoutPath));
  Doc := TMhDesignerDoc.Create;
  try
    AssertTrue('vertical-minimal-stack layout loads', Doc.LoadFromFile(LayoutPath));
    YamlOut := Doc.CompileHudYaml(0, 'ffffff', 24);
    AssertTrue('section bg emitted on outer cell',
      Pos('            background_color: "11141ae0"', YamlOut) > 0);
    AssertFalse('individual GPU chip does not stamp section bg',
      Pos('{text: "GPU", color: "34d399", background_color: "11141ae0"', YamlOut) > 0);
  finally
    Doc.Free;
  end;
end;

procedure TMangoHudNextDiscoveryTests.TestDynamicFullThemeCoverageAndAutoAppend;
var
  Doc: TMhDesignerDoc;
  DiscItems: array[0..0] of TMhChipCatalogItem;
  FoundKeys: TStringList;
  wi, si, ri, ci, i, CoreLoadCount, CoreFreqCount: Integer;
  C: TMhChip;
  Item: TMhChipCatalogItem;
  MK, Yaml: string;
begin
  FillChar(DiscItems[0], SizeOf(DiscItems[0]), 0);
  DiscItems[0].Id := 'disc:gpu:hotspot_power';
  DiscItems[0].Title := 'GPU Hotspot Power';
  DiscItems[0].Category := 'GPU';
  DiscItems[0].Kind := mckMetric;
  DiscItems[0].MetricKey := 'GPU.HOTSPOT_POWER';
  DiscItems[0].DefaultColor := 'ffffff';
  DiscItems[0].DefaultRole := 'gpu';
  DiscItems[0].DefaultPrecision := 1;
  DiscItems[0].DefaultUnitMode := mumCustom;
  DiscItems[0].DefaultCustomUnit := 'W';

  Doc := TMhDesignerDoc.Create;
  FoundKeys := TStringList.Create;
  try
    FoundKeys.Sorted := True;
    FoundKeys.Duplicates := dupIgnore;
    SetDiscoveredChipCatalogItems(DiscItems);
    BuildFullDesignerDoc(Doc, 4);

    CoreLoadCount := 0;
    CoreFreqCount := 0;
    for wi := 0 to Doc.WindowCount - 1 do
      for si := 0 to Doc.Windows[wi].SectionCount - 1 do
        for ri := 0 to Doc.Windows[wi].Sections[si].RowCount - 1 do
          for ci := 0 to Doc.Windows[wi].Sections[si].Rows[ri].ChipCount - 1 do
          begin
            C := Doc.Windows[wi].Sections[si].Rows[ri].Chips[ci];
            MK := UpperCase(Trim(C.MetricKey));
            if MK <> '' then
              FoundKeys.Add(MK);
            if MK = 'CPU.CORE_LOAD' then Inc(CoreLoadCount);
            if MK = 'CPU.CORE_FREQ' then Inc(CoreFreqCount);
          end;

    // Every non-redundant built-in metric is covered
    for i := 0 to GetBuiltInChipCatalogCount - 1 do
    begin
      Item := GetBuiltInChipCatalogItem(i);
      MK := UpperCase(Trim(Item.MetricKey));
      if MK = '' then Continue;
      if Item.Kind in [mckText, mckIcon, mckDivider, mckSpacer, mckExec] then Continue;
      if SameText(Item.Category, 'Widgets & Layout') then Continue;
      if (MK = 'APP_FRAMETIMES') or (MK = 'HUD_FRAMETIMES') or (MK = 'REFRESH_FRAMETIMES') or
         (MK = 'GPU.NAME') or (MK = 'CPU_NAME') then
      begin
        AssertTrue('excluded from dynamic Full: ' + MK, FoundKeys.IndexOf(MK) < 0);
        Continue;
      end;
      if (MK = 'GPU.VRAM_USED') or (MK = 'GPU.VRAM_TOTAL') then
      begin
        AssertTrue('VRAM used/total covered by VRAM_USED_TOTAL', FoundKeys.IndexOf('GPU.VRAM_USED_TOTAL') >= 0);
        Continue;
      end;
      if (MK = 'RAM.USED') or (MK = 'RAM.TOTAL') then
      begin
        AssertTrue('RAM used/total covered by RAM_USED_TOTAL', FoundKeys.IndexOf('RAM.USED_TOTAL') >= 0);
        Continue;
      end;
      AssertTrue('built-in metric covered in dynamic Full: ' + MK, FoundKeys.IndexOf(MK) >= 0);
    end;

    AssertEquals('4 per-core CPU load chips', 4, CoreLoadCount);
    AssertEquals('4 per-core CPU freq chips', 4, CoreFreqCount);
    AssertTrue('runtime-discovered chip auto-appended', FoundKeys.IndexOf('GPU.HOTSPOT_POWER') >= 0);

    Yaml := Doc.CompileHudYaml(0, 'ffffff', 24);
    AssertTrue('compiled YAML contains discovered metric', Pos('HOTSPOT_POWER', Yaml) > 0);
    AssertTrue('compiled YAML contains per-core index 3', Pos('[CPU, 3, LOAD]', Yaml) > 0);
  finally
    ClearDiscoveredChipCatalogItems;
    FoundKeys.Free;
    Doc.Free;
  end;
end;

procedure TAppImageManagerTests.TestParseSha256Text;
const
  ValidHash = '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';
begin
  AssertEquals('bare hex', ValidHash, ParseSha256Text(ValidHash));
  AssertEquals('sidecar format', ValidHash, ParseSha256Text(UpperCase(ValidHash) + '  goverlay-2.0-x86_64.AppImage' + LineEnding));
  AssertEquals('digest prefix', ValidHash, ParseSha256Text('sha256:' + UpperCase(ValidHash)));
  AssertEquals('invalid short string', '', ParseSha256Text('abcdef1234'));
  AssertEquals('empty string', '', ParseSha256Text(''));
end;

procedure TAppImageManagerTests.TestParseAppImageReleaseJsonSidecar;
var
  JsonStr: string;
  Asset: TAppImageReleaseAsset;
begin
  JsonStr := '{' +
    '"assets": [' +
    '  {"name": "goverlay-2.0.0-x86_64.AppImage", "browser_download_url": "https://example.com/goverlay-2.0.0-x86_64.AppImage", "size": 12345678},' +
    '  {"name": "goverlay-2.0.0-x86_64.AppImage.zsync", "browser_download_url": "https://example.com/goverlay-2.0.0-x86_64.AppImage.zsync", "size": 1000},' +
    '  {"name": "goverlay-2.0.0-x86_64.AppImage.sha256", "browser_download_url": "https://example.com/goverlay-2.0.0-x86_64.AppImage.sha256", "size": 96}' +
    ']' +
    '}';
  AssertTrue('parsed sidecar release json', ParseAppImageReleaseJson(JsonStr, 'x86_64', Asset));
  AssertEquals('asset name', 'goverlay-2.0.0-x86_64.AppImage', Asset.AssetName);
  AssertEquals('download url', 'https://example.com/goverlay-2.0.0-x86_64.AppImage', Asset.DownloadUrl);
  AssertEquals('sha256 url', 'https://example.com/goverlay-2.0.0-x86_64.AppImage.sha256', Asset.Sha256Url);
  AssertEquals('asset size', Int64(12345678), Asset.AssetSize);
  AssertEquals('no inline digest', '', Asset.ExpectedSha256);
end;

procedure TAppImageManagerTests.TestParseAppImageReleaseJsonDigest;
const
  Hash = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
var
  JsonStr: string;
  Asset: TAppImageReleaseAsset;
begin
  JsonStr := '{' +
    '"assets": [' +
    '  {"name": "goverlay-2.0.0-aarch64.AppImage", "browser_download_url": "https://example.com/goverlay-2.0.0-aarch64.AppImage", "size": 99999, "digest": "sha256:' + Hash + '"}' +
    ']' +
    '}';
  AssertTrue('parsed digest release json', ParseAppImageReleaseJson(JsonStr, 'aarch64', Asset));
  AssertEquals('asset name', 'goverlay-2.0.0-aarch64.AppImage', Asset.AssetName);
  AssertEquals('inline digest parsed', Hash, Asset.ExpectedSha256);
end;

procedure TAppImageManagerTests.TestParseAppImageReleaseJsonMissingArch;
var
  JsonStr: string;
  Asset: TAppImageReleaseAsset;
begin
  JsonStr := '{' +
    '"assets": [' +
    '  {"name": "goverlay-2.0.0-x86_64.AppImage", "browser_download_url": "https://example.com/goverlay-2.0.0-x86_64.AppImage", "size": 100}' +
    ']' +
    '}';
  AssertFalse('missing arch fails', ParseAppImageReleaseJson(JsonStr, 'aarch64', Asset));
  AssertTrue('error message populated', Asset.ErrorMessage <> '');
end;

procedure TAppImageManagerTests.TestVerifyAppImageFileCases;
var
  TmpDir, ElfPath, BadElfPath, EmptyPath, RealHash, ErrMsg: string;
  FS: TFileStream;
  ElfData: array[0..7] of Byte = ($7F, Ord('E'), Ord('L'), Ord('F'), 2, 1, 1, 0);
  BadData: array[0..7] of Byte = (Ord('P'), Ord('K'), 3, 4, 0, 0, 0, 0);
begin
  TmpDir := IncludeTrailingPathDelimiter(GetTempDir) + 'goverlay_ai_verify_' + IntToStr(GetProcessID) + '/';
  ForceDirectories(TmpDir);
  try
    ElfPath := TmpDir + 'valid.AppImage';
    FS := TFileStream.Create(ElfPath, fmCreate);
    try
      FS.WriteBuffer(ElfData, SizeOf(ElfData));
    finally
      FS.Free;
    end;
    RealHash := ComputeFileSha256(ElfPath);
    AssertTrue('computed sha256 non-empty', Length(RealHash) = 64);
    AssertTrue('valid elf + uppercase sha256 passes', VerifyAppImageFile(ElfPath, UpperCase(RealHash), ErrMsg));
    AssertFalse('wrong sha256 fails', VerifyAppImageFile(ElfPath, StringOfChar('0', 64), ErrMsg));

    BadElfPath := TmpDir + 'bad.AppImage';
    FS := TFileStream.Create(BadElfPath, fmCreate);
    try
      FS.WriteBuffer(BadData, SizeOf(BadData));
    finally
      FS.Free;
    end;
    AssertFalse('non-elf fails', VerifyAppImageFile(BadElfPath, ComputeFileSha256(BadElfPath), ErrMsg));

    EmptyPath := TmpDir + 'empty.AppImage';
    FS := TFileStream.Create(EmptyPath, fmCreate);
    FS.Free;
    AssertFalse('empty file fails', VerifyAppImageFile(EmptyPath, StringOfChar('0', 64), ErrMsg));
  finally
    DeleteDirectory(TmpDir, False);
  end;
end;

procedure TAppImageManagerTests.TestApplyAppImageUpdateAtomicSwap;
var
  TmpDir, StagedPath, TargetPath, ErrMsg: string;
  SL: TStringList;
  St: Stat;
begin
  TmpDir := IncludeTrailingPathDelimiter(GetTempDir) + 'goverlay_ai_swap_' + IntToStr(GetProcessID) + '/';
  ForceDirectories(TmpDir);
  try
    TargetPath := TmpDir + 'Goverlay.AppImage';
    StagedPath := TargetPath + '.new';
    SL := TStringList.Create;
    try
      SL.Text := 'old-binary';
      SL.SaveToFile(TargetPath);
      SL.Text := 'new-binary';
      SL.SaveToFile(StagedPath);
    finally
      SL.Free;
    end;

    AssertTrue('atomic swap succeeds', ApplyAppImageUpdate(StagedPath, TargetPath, ErrMsg));
    AssertFalse('staged file moved away', FileExists(StagedPath));
    AssertTrue('target exists', FileExists(TargetPath));
    AssertTrue('target is executable', (fpStat(PChar(TargetPath), St) = 0) and ((St.st_mode and $49) <> 0));

    SL := TStringList.Create;
    try
      SL.LoadFromFile(TargetPath);
      AssertEquals('target contains new content', 'new-binary', Trim(SL.Text));
    finally
      SL.Free;
    end;
  finally
    DeleteDirectory(TmpDir, False);
  end;
end;

procedure TAppImageManagerTests.TestIntegrationPromptEligibility;
var
  TmpHome, DownloadsPath, StablePath, AppsDir, CfgPath, DesktopFile: string;
  SL: TStringList;
begin
  TmpHome := IncludeTrailingPathDelimiter(GetTempDir) + 'goverlay_ai_elig_' + IntToStr(GetProcessID) + '/';
  AppsDir := TmpHome + '.local/share/applications/';
  ForceDirectories(TmpHome + 'Downloads');
  ForceDirectories(TmpHome + 'Applications');
  ForceDirectories(AppsDir);
  CfgPath := TmpHome + 'goverlay.conf';
  try
    DownloadsPath := TmpHome + 'Downloads/goverlay-2.0.0-x86_64.AppImage';
    StablePath := GetStableAppImagePath(TmpHome);
    SL := TStringList.Create;
    try
      SL.Text := 'dummy';
      SL.SaveToFile(DownloadsPath);
      SL.SaveToFile(StablePath);
    finally
      SL.Free;
    end;

    AssertTrue('fresh download is eligible', ShouldShowIntegrationPrompt(DownloadsPath, TmpHome, CfgPath));
    AssertFalse('already at stable path skipped', ShouldShowIntegrationPrompt(StablePath, TmpHome, CfgPath));

    SetIntegrationPromptDismissed(True, CfgPath);
    AssertTrue('dismissed flag persisted', IsIntegrationPromptDismissed(CfgPath));
    AssertFalse('dismissed prompt skipped', ShouldShowIntegrationPrompt(DownloadsPath, TmpHome, CfgPath));

    SetIntegrationPromptDismissed(False, CfgPath);
    DesktopFile := AppsDir + 'goverlay-gearlever.desktop';
    SL := TStringList.Create;
    try
      SL.Add('[Desktop Entry]');
      SL.Add('Exec="' + DownloadsPath + '"');
      SL.SaveToFile(DesktopFile);
    finally
      SL.Free;
    end;
    AssertTrue('existing desktop entry detected', HasExistingDesktopIntegration(DownloadsPath, AppsDir));
    AssertFalse('existing desktop entry skips prompt', ShouldShowIntegrationPrompt(DownloadsPath, TmpHome, CfgPath));
  finally
    DeleteDirectory(TmpHome, False);
  end;
end;

procedure TAppImageManagerTests.TestInstallDesktopIntegration;
var
  TmpHome, SrcAppImage, StablePath, DesktopPath, ErrMsg: string;
  SL: TStringList;
  St: Stat;
begin
  TmpHome := IncludeTrailingPathDelimiter(GetTempDir) + 'goverlay_ai_inst_' + IntToStr(GetProcessID) + '/';
  ForceDirectories(TmpHome + 'Downloads');
  try
    SrcAppImage := TmpHome + 'Downloads/goverlay-2.0.0-x86_64.AppImage';
    SL := TStringList.Create;
    try
      SL.Text := 'mock-appimage';
      SL.SaveToFile(SrcAppImage);
    finally
      SL.Free;
    end;

    AssertTrue('desktop integration succeeds',
      InstallDesktopIntegration(SrcAppImage, TmpHome, StablePath, ErrMsg, TmpHome));
    AssertEquals('stable path matches', GetStableAppImagePath(TmpHome), StablePath);
    AssertTrue('source file kept intact', FileExists(SrcAppImage));
    AssertTrue('stable copy exists', FileExists(StablePath));
    AssertTrue('stable copy executable', (fpStat(PChar(StablePath), St) = 0) and ((St.st_mode and $49) <> 0));

    DesktopPath := TmpHome + APPIMAGE_DESKTOP_RELPATH;
    AssertTrue('desktop entry exists', FileExists(DesktopPath));
    SL := TStringList.Create;
    try
      SL.LoadFromFile(DesktopPath);
      AssertTrue('desktop Exec references stable path', Pos(StablePath, SL.Text) > 0);
    finally
      SL.Free;
    end;
  finally
    DeleteDirectory(TmpHome, False);
  end;
end;

{ TWeightedProgressMapperTests }

procedure TWeightedProgressMapperTests.TestWeightedSliceBoundariesAndMultiStep;
var
  M: TWeightedProgressMapper;
  P0, P1, P2: Integer;
begin
  M := TWeightedProgressMapper.Create;
  try
    M.Init([20, 10, 10], 98);
    AssertEquals('StepCount', 3, M.StepCount);
    AssertTrue('Active', M.Active);
    AssertEquals('SliceStart[0]', 0, M.SliceStart[0]);
    AssertEquals('SliceEnd[0]', 49, M.SliceEnd[0]);
    AssertEquals('SliceStart[1]', 49, M.SliceStart[1]);
    AssertEquals('SliceEnd[1]', 74, M.SliceEnd[1]);
    AssertEquals('SliceStart[2]', 74, M.SliceStart[2]);
    AssertEquals('SliceEnd[2]', 98, M.SliceEnd[2]);

    M.BeginStep(0);
    P0 := M.MapProgress(50);
    AssertTrue('Step 0 midpoint inside slice', (P0 >= 24) and (P0 <= 25));
    P0 := M.CompleteStep;
    AssertEquals('Step 0 complete reaches SliceEnd[0]', 49, P0);

    M.BeginStep(1);
    P1 := M.MapProgress(50);
    AssertTrue('Step 1 midpoint inside slice', (P1 >= 61) and (P1 <= 62));
    P1 := M.CompleteStep;
    AssertEquals('Step 1 complete reaches SliceEnd[1]', 74, P1);

    M.BeginStep(2);
    P2 := M.MapProgress(100);
    AssertEquals('Step 2 100% reaches MaxPercent', 98, P2);
    P2 := M.CompleteStep;
    AssertEquals('Step 2 complete stays at MaxPercent', 98, P2);
  finally
    M.Free;
  end;
end;

procedure TWeightedProgressMapperTests.TestSingleStepScaling;
var
  M: TWeightedProgressMapper;
begin
  M := TWeightedProgressMapper.Create;
  try
    M.Init([10], 98);
    AssertEquals('StepCount', 1, M.StepCount);
    AssertEquals('SliceStart[0]', 0, M.SliceStart[0]);
    AssertEquals('SliceEnd[0]', 98, M.SliceEnd[0]);

    M.BeginStep(0);
    AssertEquals('0% raw -> 0%', 0, M.MapProgress(0));
    AssertEquals('50% raw -> 49%', 49, M.MapProgress(50));
    AssertEquals('100% raw -> 98%', 98, M.MapProgress(100));
    AssertEquals('Status prefix (1/1)', '(1/1) Downloading...', M.FormatStatus('Downloading...'));
  finally
    M.Free;
  end;
end;

procedure TWeightedProgressMapperTests.TestStrictMonotonicityOnBackwardRawDrop;
var
  M: TWeightedProgressMapper;
  Prev, Curr: Integer;

  procedure CheckRaw(ARaw: Integer; const ALabel: string);
  begin
    Curr := M.MapProgress(ARaw);
    AssertTrue(ALabel + ' must not decrease (' + IntToStr(Prev) + ' -> ' + IntToStr(Curr) + ')', Curr >= Prev);
    Prev := Curr;
  end;

begin
  M := TWeightedProgressMapper.Create;
  try
    M.Init([20, 6, 5], 98);
    Prev := 0;

    // Simulate OptiScaler calling FSR4 internally (raw drops 40 -> 30)
    M.BeginStep(0);
    CheckRaw(0, 'Opti 0');
    CheckRaw(40, 'Opti 40');
    CheckRaw(30, 'Opti 30 (drop)');
    CheckRaw(35, 'Opti 35');
    CheckRaw(40, 'Opti 40');
    Curr := M.CompleteStep;
    AssertTrue('CompleteStep 0 monotonic', Curr >= Prev);
    Prev := Curr;

    // Simulate ReShade emitting 90..95
    M.BeginStep(1);
    CheckRaw(90, 'ReShade 90');
    CheckRaw(95, 'ReShade 95');
    Curr := M.CompleteStep;
    AssertTrue('CompleteStep 1 monotonic', Curr >= Prev);
    Prev := Curr;

    // Simulate vkPost restarting at 10 -> 50 -> 95
    M.BeginStep(2);
    CheckRaw(10, 'vkPost 10');
    CheckRaw(50, 'vkPost 50');
    CheckRaw(95, 'vkPost 95');
    Curr := M.CompleteStep;
    AssertEquals('Final slice ends at 98', 98, Curr);
  finally
    M.Free;
  end;
end;

procedure TWeightedProgressMapperTests.TestClampingOutsideBoundsAndStatusFormatting;
var
  M: TWeightedProgressMapper;
begin
  M := TWeightedProgressMapper.Create;
  try
    M.Init([10, 10], 98);
    M.BeginStep(0);
    AssertEquals('Negative raw clamped to 0', 0, M.MapProgress(-15));
    AssertEquals('Status step 1', '(1/2) Fetching', M.FormatStatus('Fetching'));
    AssertEquals('Over-100 raw clamped to slice end', 49, M.MapProgress(150));

    M.BeginStep(1);
    AssertEquals('Status step 2', '(2/2) Extracting', M.FormatStatus('Extracting'));
    AssertEquals('Over-100 raw clamped to 98', 98, M.MapProgress(250));
    AssertEquals('Negative raw after 98 stays at 98', 98, M.MapProgress(-5));

    M.Deactivate;
    AssertFalse('Deactivated', M.Active);
    AssertEquals('Status without prefix after deactivate', 'Finishing setup...', M.FormatStatus('Finishing setup...'));
  finally
    M.Free;
  end;
end;

procedure TDismissedUpdatesTests.TestDismissedUpdateVersionPersistence;
var
  TmpCfg: string;
begin
  TmpCfg := IncludeTrailingPathDelimiter(GetTempDir) + 'goverlay_dismiss_test_' + IntToStr(GetTickCount64) + '.conf';
  try
    AssertFalse('Not dismissed by default', TConfigManager.IsUpdateDismissed('dlss-nr-rdna4', 'v0.1.2-z1e.1.3', TmpCfg));
    TConfigManager.SetDismissedUpdateVersion('dlss-nr-rdna4', 'v0.1.2-z1e.1.3', TmpCfg);
    AssertEquals('Saved version matches', 'v0.1.2-z1e.1.3', TConfigManager.GetDismissedUpdateVersion('dlss-nr-rdna4', TmpCfg));
    AssertTrue('Exact version suppressed', TConfigManager.IsUpdateDismissed('dlss-nr-rdna4', 'v0.1.2-z1e.1.3', TmpCfg));
    AssertTrue('Older version suppressed', TConfigManager.IsUpdateDismissed('dlss-nr-rdna4', 'v0.1.1', TmpCfg));
    AssertFalse('Newer patch version reappears', TConfigManager.IsUpdateDismissed('dlss-nr-rdna4', 'v0.1.3-z1e.1.4', TmpCfg));
    AssertFalse('Newer minor version reappears', TConfigManager.IsUpdateDismissed('dlss-nr-rdna4', 'v0.2.0', TmpCfg));
    AssertFalse('Other module unaffected', TConfigManager.IsUpdateDismissed('mako', '5.9.1', TmpCfg));
  finally
    if FileExists(TmpCfg) then DeleteFile(TmpCfg);
  end;
end;

initialization
  RegisterTest(TAppImageManagerTests);
  RegisterTest(TSubprocessCaptureTests);
  RegisterTest(TDriverPreferenceTests);
  RegisterTest(TScrollInputTests);
  RegisterTest(TOptiScalerIniTests);
  RegisterTest(TSandboxIsolationTests);
  RegisterTest(TVkSumiLogicTests);
  RegisterTest(TVkBasaltLogicTests);
  RegisterTest(TGpuNameExtractionTests);
  RegisterTest(TMangoHudGpuListTests);
  RegisterTest(TMangoHudFlatpakIsolationTests);
  RegisterTest(TMangoHudColorParsingTests);
  RegisterTest(TClearConfigTests);
  RegisterTest(TMakoLogicTests);
  RegisterTest(TLsfgVkManifestTests);
  RegisterTest(TBgmodSupervisorTests);
  RegisterTest(TReShadeLogicTests);
  RegisterTest(TSyncGameWrapperBinariesTests);
  RegisterTest(TBgmodSelfUpdateTests);
  RegisterTest(TRuntimeUpdateDowngradeTests);
  RegisterTest(TShellQuoteTests);
  RegisterTest(TRDNAArchitectureTests);
  RegisterTest(TMangoHudBlacklistSyncTests);
  RegisterTest(TGoverlayLogicTests);
  RegisterTest(TOptiScalerNightlyUpdateTests);
  RegisterTest(TNonSteamDiscoveryTests);
  RegisterTest(TGamesIndexAndIdentityTests);
  RegisterTest(TBgmodUnifiedLauncherTests);
  RegisterTest(TTzGuardTests);
  RegisterTest(TGamepadInputTests);
  RegisterTest(TMangoHudNextLogicTests);
  RegisterTest(TMangoHudNextDesignerModelTests);
  RegisterTest(TMangoHudNextDiscoveryTests);
  RegisterTest(TWeightedProgressMapperTests);
  RegisterTest(TDismissedUpdatesTests);

end.
