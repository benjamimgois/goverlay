unit lossless_scaling_tab;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls, Buttons, ComCtrls,
  Clipbrd, IniFiles, Math, themeunit, constants, hintsunit, apputils, configkeys, configmanager, systemdetector, toggle_switch;

type
  TMakoConfig = record
    Dll: string;
    AllowFp16: Boolean;
    Multiplier: Integer;
    FlowScale: Double;
    PerformanceMode: Boolean;
    UltraPerformance: Boolean;
    HdrMode: Boolean;
    FrameGenProvisioned: Boolean;
    FrameGenModel: string;
    LsfgModel: string;
    MakoFgMode: string;
    HdrQuality: string;
    AntiLag: Boolean;
    Overlay: Boolean;
    OverlayStyle: string;
    OverlayPosition: string;
    OverlayBarPosition: string;
    OverlaySize: string;
    OverlayOpacity: Integer;
    MailboxCompat: Boolean;
    SwapchainCompat: Boolean;
    FrameGenEnabled: Boolean;
    FrameGenRefreshThreshold: Integer;
    BaseFpsCap: Integer;
    Adaptive: Boolean;
    TargetFps: Integer;
    AdaptiveMaxMultiplier: Integer;
    AdaptiveAutoBaseFpsCap: Boolean;
    ScalingEnabled: Boolean;
    ScalingMethod: string;
    ScalingFactor: Double;
    ScalingSharpness: Double;
    ScalingSupersampling: Boolean;
    Pacing: string;
    OverridePresentMode: Boolean;
    PreserveSwapchainImageCount: Boolean;
    Gpu: string;
    GpuHeadroomPercent: Integer;
  end;

function IndexToGpuHeadroomPercent(AIndex: Integer): Integer;
function GpuHeadroomPercentToIndex(APercent: Integer): Integer;
procedure InitDefaultMakoConfig(out ACfg: TMakoConfig);
procedure ParseMakoToml(const AFilePath: string; out ACfg: TMakoConfig);
procedure ParseLsfgToml(const AFilePath: string; out ADll: string; out AMultiplier: Integer;
  out AFlowScale: Double; out APerfMode, AHdrMode, ANoFp16: Boolean; out APacing: string);
procedure ParseLsfgToml(const AFilePath: string; out ADll: string; out AMultiplier: Integer;
  out AFlowScale: Double; out APerfMode, AHdrMode, ANoFp16: Boolean; out APacing: string;
  out AOverridePresentMode, APreserveSwapchain: Boolean);

type
  TInterpolationMethod = (imNone, imLsfg, imMako, imAfmf);

type
  { TLosslessScalingTabHelper }

  TLosslessScalingTabHelper = class
  private
    FForm: TForm;
    FLsScrollBox: TScrollBox;
    FLsBgPanel: TPanel;
    
    // Cards
    FLsMethodCard: TPanel;
    FLsGpuCard: TPanel;
    FLsFrameGenCard: TPanel;
    FLsSpatialCard: TPanel;
    FLsStatusCard: TPanel;
    FLsGeneralCard: TPanel;
    FAfmfPerfCard: TPanel;
    FAfmfPacingCard: TPanel;
    FAfmfOptCard: TPanel;
    FAfmfDiagCard: TPanel;
    
    // Card 0a: Method
    FLsMethodTitleLbl: TLabel;
    FLsMethodToggle: TToggleSwitch;
    FLsMethodCards: array[0..2] of TPanel;
    FLsLastMethod: TInterpolationMethod;
    FLsLogoMetrics: array[0..2] of TOpticalLogoMetric;
    FSyncingMethodToggle: Boolean;
    FInSetInterpolationMethod: Integer;
    FLsNoneRadio: TRadioButton;
    FLsLsfgRadio: TRadioButton;
    FLsMakoRadio: TRadioButton;
    FLsAfmfRadio: TRadioButton;
    FLsNoneImage: TImage;
    FLsLsfgImage: TImage;
    FLsMakoImage: TImage;
    FLsAfmfImage: TImage;
    FLsNoneLbl: TLabel;
    FLsLsfgLbl: TLabel;
    FLsMakoLbl: TLabel;
    FLsAfmfLbl: TLabel;
    FNonePngLogo: TPortableNetworkGraphic;
    FLsfgPngLogo: TPortableNetworkGraphic;
    FMakoPngLogo: TPortableNetworkGraphic;
    FAfmfPngLogo: TPortableNetworkGraphic;
    FNonePngDimmed: TPortableNetworkGraphic;
    FLsfgPngDimmed: TPortableNetworkGraphic;
    FMakoPngDimmed: TPortableNetworkGraphic;
    FAfmfPngDimmed: TPortableNetworkGraphic;
    FInterpolationMethod: TInterpolationMethod;

    // AFMF Controls
    FAfmfPerfTitleLbl: TLabel;
    FAfmfPerfModeTitleLbl: TLabel;
    FAfmfPerfModeComboBox: TComboBox;
    FAfmfSearchModeTitleLbl: TLabel;
    FAfmfSearchModeComboBox: TComboBox;
    FAfmfFastMotionTitleLbl: TLabel;
    FAfmfFastMotionComboBox: TComboBox;

    FAfmfPacingTitleLbl: TLabel;
    FAfmfPacingCheckBox: TCheckBox;
    FAfmfPacingToggle: TToggleSwitch;
    FAfmfMultiplierTitleLbl: TLabel;
    FAfmfMultiplierComboBox: TComboBox;
    FAfmfPresentModeTitleLbl: TLabel;
    FAfmfPresentModeComboBox: TComboBox;
    FAfmfGovernorCheckBox: TCheckBox;
    FAfmfGovernorToggle: TToggleSwitch;
    FAfmfMinFpsTitleLbl: TLabel;
    FAfmfMinFpsTrackBar: TTrackBar;
    FAfmfMinFpsValueLabel: TLabel;

    FAfmfOptTitleLbl: TLabel;
    FAfmfHudDetectCheckBox: TCheckBox;
    FAfmfHudDetectToggle: TToggleSwitch;
    FAfmfGamescopeCheckBox: TCheckBox;
    FAfmfGamescopeToggle: TToggleSwitch;
    FAfmfDirectIngestCheckBox: TCheckBox;
    FAfmfDirectIngestToggle: TToggleSwitch;
    FAfmfDirectOutputCheckBox: TCheckBox;
    FAfmfDirectOutputToggle: TToggleSwitch;
    FAfmfAsyncCheckBox: TCheckBox;
    FAfmfAsyncToggle: TToggleSwitch;
    FAfmfStaticSadTitleLbl: TLabel;
    FAfmfStaticSadTrackBar: TTrackBar;
    FAfmfStaticSadValueLabel: TLabel;

    FAfmfDiagTitleLbl: TLabel;
    FAfmfLogTitleLbl: TLabel;
    FAfmfLogComboBox: TComboBox;
    FAfmfProfileCheckBox: TCheckBox;
    FAfmfProfileToggle: TToggleSwitch;

    // Card 0b: Target GPU Device
    FLsGpuTitleLbl: TLabel;
    FLsGpuComboBox: TComboBox;

    // Card 3: Software Status (Anchored to Bottom)
    FLsStatusTitleLbl: TLabel;
    FLsDllTitleLbl: TLabel;
    FLsLogoImage: TImage;
    FLsDllPathEdit: TEdit;
    FLsBrowseDllBtn: TBitBtn;
    FLsDllStatusLabel: TLabel;
    
    FLsMakoLogoImage: TImage;
    FLsMakoPathEdit: TEdit;
    FLsEngineStatusLabel: TLabel;
    FLsMakoNoteLabel: TLabel;
    FLsCheckUpdatesBtn: TBitBtn;
    FLsInstallBtn: TBitBtn;
    FLsProgressBar: TProgressBar;
    FLsProgressLabel: TLabel;
    FLsLsfgStatusLabel: TLabel;
    FLsAfmfStatusLabel: TLabel;
    FLsAfmfInstallBtn: TBitBtn;
    FLsStatDots: array[0..3] of TShape;
    FLsStatNameLbls: array[0..3] of TLabel;
    
    // Migration Alert Card
    FLsMigrationAlertCard: TPanel;
    FLsMigrationAlertIconLbl: TLabel;
    FLsMigrationAlertTitleLbl: TLabel;
    FLsMigrationAlertDescLbl: TLabel;
    FLsMigrationAlertBtn: TBitBtn;

    // Card 1: Frame Generation
    FLsDisabledNoticeLbl: TLabel;
    FLsFgTitleLbl: TLabel;
    FLsFgModeTitleLbl: TLabel;
    FLsFgModeComboBox: TComboBox;
    FLsFgModelTitleLbl: TLabel;
    FLsFgModelComboBox: TComboBox;
    FLsMakoFgModeTitleLbl: TLabel;
    FLsMakoFgModeComboBox: TComboBox;
    
    // Mode: Fixed Multiplier
    FLsMultiplierTitleLbl: TLabel;
    FLsMultiplierTrackBar: TTrackBar;
    FLsMultiplierValueLabel: TLabel;
    
    // Mode: Adaptive Multiplier
    FLsTargetFpsTitleLbl: TLabel;
    FLsTargetFpsTrackBar: TTrackBar;
    FLsTargetFpsValueLabel: TLabel;
    FLsAdaptiveMaxMultTitleLbl: TLabel;
    FLsAdaptiveMaxMultComboBox: TComboBox;
    FLsGpuHeadroomTitleLbl: TLabel;
    FLsGpuHeadroomComboBox: TComboBox;
    FLsGpuHeadroomWarnLbl: TLabel;
    FIsHandheldOrAPU: Boolean;
    FLsSteady2xCapCheckBox: TCheckBox;
    FLsSteady2xCapToggle: TToggleSwitch;
    FLsSmoothCadenceCheckBox: TCheckBox;
    FLsSmoothCadenceToggle: TToggleSwitch;
    
    // Mode: Advanced Tuning
    FLsFlowScaleTitleLbl: TLabel;
    FLsFlowScaleTrackBar: TTrackBar;
    FLsFlowScaleValueLabel: TLabel;
    FLsBaseFpsCapTitleLbl: TLabel;
    FLsBaseFpsCapTrackBar: TTrackBar;
    FLsBaseFpsCapValueLabel: TLabel;
    FLsRefreshThresholdTitleLbl: TLabel;
    FLsRefreshThresholdTrackBar: TTrackBar;
    FLsRefreshThresholdValueLabel: TLabel;
    FLsFgLiveCheckBox: TCheckBox;
    FLsFgLiveToggle: TToggleSwitch;
    FLsAllowFp16CheckBox: TCheckBox;
    FLsAllowFp16Toggle: TToggleSwitch;
    FLsOverridePresentModeCheckBox: TCheckBox;
    FLsOverridePresentModeToggle: TToggleSwitch;
    FLsPreserveSwapchainCheckBox: TCheckBox;
    FLsPreserveSwapchainToggle: TToggleSwitch;
    FLsPerfModeCheckBox: TCheckBox;
    FLsPerfModeToggle: TToggleSwitch;
    FLsUltraPerfCheckBox: TCheckBox;
    FLsUltraPerfToggle: TToggleSwitch;
    FLsHdrModeCheckBox: TCheckBox;
    FLsHdrModeToggle: TToggleSwitch;
    FLsNoFp16CheckBox: TCheckBox;
    FLsNoFp16Toggle: TToggleSwitch;
    
    // Card 2: Spatial Scaling
    FLsSpatialTitleLbl: TLabel;
    FLsScalingEnableCheckBox: TCheckBox;
    FLsScalingEnableToggle: TToggleSwitch;
    FLsScalingMethodTitleLbl: TLabel;
    FLsScalingMethodComboBox: TComboBox;
    FLsScalingFactorTitleLbl: TLabel;
    FLsScalingFactorTrackBar: TTrackBar;
    FLsScalingFactorValueLabel: TLabel;
    FLsScalingSharpnessTitleLbl: TLabel;
    FLsScalingSharpnessTrackBar: TTrackBar;
    FLsScalingSharpnessValueLabel: TLabel;
    FLsScalingSupersamplingCheckBox: TCheckBox;
    FLsScalingSupersamplingToggle: TToggleSwitch;

    // Card 2B: MAKO Options & Overlay
    FLsMakoExtrasCard: TPanel;
    FLsMakoExtrasTitleLbl: TLabel;
    FLsMakoProvisionedCheckBox: TCheckBox;
    FLsMakoProvisionedToggle: TToggleSwitch;
    FLsMakoHdrExposureCheckBox: TCheckBox;
    FLsMakoHdrExposureToggle: TToggleSwitch;
    FLsMakoAntiLagCheckBox: TCheckBox;
    FLsMakoAntiLagToggle: TToggleSwitch;
    FLsMakoOverlayCheckBox: TCheckBox;
    FLsMakoOverlayToggle: TToggleSwitch;
    FLsMakoOverlayConfigBtn: TBitBtn;
    FLsMakoSpatialConfigBtn: TBitBtn;
    FLsMakoMailboxCheckBox: TCheckBox;
    FLsMakoMailboxToggle: TToggleSwitch;
    FLsMakoSwapchainCheckBox: TCheckBox;
    FLsMakoSwapchainToggle: TToggleSwitch;
    FLsMakoHdrQualityTitleLbl: TLabel;
    FLsMakoHdrQualityComboBox: TComboBox;
    FLsMakoOverlayStyleTitleLbl: TLabel;
    FLsMakoOverlayStyleComboBox: TComboBox;
    FLsMakoOverlayPosTitleLbl: TLabel;
    FLsMakoOverlayPosComboBox: TComboBox;
    FLsMakoOverlayBarPosComboBox: TComboBox;
    FLsMakoOverlaySizeTitleLbl: TLabel;
    FLsMakoOverlaySizeComboBox: TComboBox;
    FLsMakoOverlayOpacityTitleLbl: TLabel;
    FLsMakoOverlayOpacityTrackBar: TTrackBar;
    FLsMakoOverlayOpacityValueLabel: TLabel;

    FLsLsfgInstallBtn: TBitBtn;
    FLsLsfgAssistantBtn: TBitBtn;
    FSavedWaylandChecked: Boolean;
    FHasSavedWayland: Boolean;
    
    // Controls
    FLsPacingTitleLbl: TLabel;
    FLsPacingComboBox: TComboBox;
    
    FCheckingUpdate: Boolean;
    FUpdateCheckedThisSession: Boolean;
    FLsfgCheckingUpdate: Boolean;
    FLsfgUpdateCheckedThisSession: Boolean;
    FLsfgRemoteVer: string;
    FLsfgUpdateAvailable: Boolean;
    FLsfgVersionCached: string;
    FAfmfRemoteVer: string;
    FAfmfUpdateAvailable: Boolean;
    FAfmfCheckingUpdate: Boolean;
    FAfmfUpdateCheckedThisSession: Boolean;
    FAfmfVersionCached: string;
    FMakoVersionCached: string;
    FDetectedSteamDllCached: string;
    FDetectedSteamLsfgDllCached: string;
    FSteamDllDetectedThisSession: Boolean;
    FSteamLsfgDllDetectedThisSession: Boolean;
    FHideSteamBetaNotice: Boolean;
    FHideSteamBetaNoticeLoaded: Boolean;
    FLastReflowW: Integer;
    FLastDllValid: Integer;
    FLastDllTheme: TThemeMode;
    
    procedure MethodNoneClick(Sender: TObject);
    procedure MethodLsfgClick(Sender: TObject);
    procedure MethodMakoClick(Sender: TObject);
    procedure MethodAfmfClick(Sender: TObject);
    procedure MethodCardPaint(Sender: TObject);
    procedure MethodHeaderToggleChange(Sender: TObject);
    procedure SyncMethodToggleUI;
    procedure AfmfMinFpsTrackBarChange(Sender: TObject);
    procedure AfmfStaticSadTrackBarChange(Sender: TObject);
    procedure AfmfControlChange(Sender: TObject);
    function CheckAfmfLayerInstalled(out APath: string): Boolean;
    procedure UpdateMethodImageOpacity;
    procedure InstallLsfgClick(Sender: TObject);
    procedure InstallAfmfClick(Sender: TObject);
    function CheckLsfgVkLayerInstalled(out APath: string): Boolean;
    procedure MigrationAlertPaint(Sender: TObject);
    procedure MigrationAlertBtnClick(Sender: TObject);
    procedure LsfgAssistantBtnClick(Sender: TObject);
    
    procedure DllPathChange(Sender: TObject);
    procedure BrowseDllClick(Sender: TObject);
    procedure CheckUpdatesClick(Sender: TObject);
    procedure InstallMakoClick(Sender: TObject);
    procedure FgModeChange(Sender: TObject);
    procedure FgModelChange(Sender: TObject);
    procedure MakoOverlayStyleChange(Sender: TObject);
    procedure MakoOverlayOpacityChange(Sender: TObject);
    procedure MakoOverlayConfigBtnClick(Sender: TObject);
    procedure MakoSpatialConfigBtnClick(Sender: TObject);
    procedure UpdateMakoSpatialButtonState;
    procedure MultiplierChange(Sender: TObject);
    procedure TargetFpsChange(Sender: TObject);
    procedure FlowScaleChange(Sender: TObject);
    procedure BaseFpsCapChange(Sender: TObject);
    procedure RefreshThresholdChange(Sender: TObject);
    procedure ScalingFactorChange(Sender: TObject);
    procedure ScalingSharpnessChange(Sender: TObject);
    procedure LsScrollBoxResize(Sender: TObject);
    procedure SetIsHandheldOrAPU(AValue: Boolean);
    procedure UpdateGpuHeadroomWarning(ShowInteractiveToast: Boolean);
    
    procedure PopulateGpuList;
    function GetConfigFile: string;
  public
    // MAKO runtime update state. Kept public so tests can seed a simulated
    // remote version and assert the downgrade-suppression behaviour.
    FMakoRemoteVer: string;
    FMakoUpdateAvailable: Boolean;

    constructor Create(AForm: TForm);
    destructor Destroy; override;
    
    procedure InitLosslessScalingTab;
    procedure ReflowLosslessScalingTab(AContentW: Integer);
    procedure ApplyThemeStyles;
    procedure UpdateDllStatus;
    procedure UpdateStatusCard;
    procedure UpdateEngineStatus;
    procedure UpdateLosslessMissingBanner;
    procedure UpdateControlsEnabled;
    procedure ControlStateChange(Sender: TObject);
    procedure LoadLosslessConfig;
    procedure SaveLosslessConfig;
    procedure SetInterpolationMethod(AMethod: TInterpolationMethod);
    procedure SyncToolEnabledForMethod;
    function GetInterpolationMethod: TInterpolationMethod;
    function GetActiveEnvVars: string;
    function BuildEnvLine: string;
    function ResolveActiveGameExeName(const AOutDir: string): string;
    function GetManualTargetExe: string;
    procedure SetManualTargetExe(const APath: string);
    function GetTargetExeMenuCaption: string;
    function BuildActiveInArray(const AExeName, AProfileName: string): string;
    function WriteMakoTomlConfig(const ATargetDir: string = ''): string;
    function WriteLsfgTomlConfig(const ATargetDir: string = ''): string;
    function WriteDefaultLsfgToml(const ATargetDir: string = ''): string;
    function DetectSteamLosslessDll(ForLsfg: Boolean = False): string;
    function CheckSteamBetaDllHealth(out ADllPath: string): Boolean;
    function CheckLegacySystemLayersHealth(AFoundFiles: TStringList): Boolean;
    function CheckUserConfigHealth(out AConfigPath: string): Boolean;
    function CheckMigrationHazards(out HasBetaIssue, HasLegacyFiles, HasConfigIssue: Boolean): Boolean;
    function ModernizeUserConfig(out ABackupPath: string): Boolean;
    procedure UpdateMigrationAlertState;
    function GetLsfgVkInstalledVersion(const ALayerJsonPath: string): string;
    function GetLsfgVkLibraryPath(const ALayerJsonPath: string): string;
    function GetStatNameLabel(Index: Integer): TLabel;
    function GetStatDot(Index: Integer): TShape;
    procedure SetMakoUpdateState(const ARemoteVer: string; AAvailable: Boolean);
    procedure ApplyMakoUpdateResult(const ALocalVer, ARemoteVer: string);
    procedure SetLsfgUpdateState(const ARemoteVer: string; AAvailable: Boolean);
    procedure SetAfmfUpdateState(const ARemoteVer: string; AAvailable: Boolean);
    function GetHideSteamBetaNotice: Boolean;
    procedure SetHideSteamBetaNotice(AValue: Boolean);
    function ShouldShowSteamBetaNotice: Boolean;
    
    property HideSteamBetaNotice: Boolean read GetHideSteamBetaNotice write SetHideSteamBetaNotice;
    property InterpolationMethod: TInterpolationMethod read GetInterpolationMethod write SetInterpolationMethod;
    property MethodCard: TPanel read FLsMethodCard;
    property MethodToggle: TToggleSwitch read FLsMethodToggle;
    property LsfgCard: TPanel read FLsMethodCards[0];
    property MakoCard: TPanel read FLsMethodCards[1];
    property AfmfCard: TPanel read FLsMethodCards[2];
    property GpuCard: TPanel read FLsGpuCard;
    property FrameGenCard: TPanel read FLsFrameGenCard;
    property StatusCard: TPanel read FLsStatusCard;
    property MigrationAlertCard: TPanel read FLsMigrationAlertCard;
    property ScrollBox: TScrollBox read FLsScrollBox;
    property BgPanel: TPanel read FLsBgPanel;
    property MigrationAlertBtn: TBitBtn read FLsMigrationAlertBtn;
    property MigrationAlertDescLbl: TLabel read FLsMigrationAlertDescLbl;
    property NoneRadio: TRadioButton read FLsNoneRadio;
    property LsfgRadio: TRadioButton read FLsLsfgRadio;
    property MakoRadio: TRadioButton read FLsMakoRadio;
    property AfmfRadio: TRadioButton read FLsAfmfRadio;
    property DisabledNoticeLbl: TLabel read FLsDisabledNoticeLbl;
    property NoneImage: TImage read FLsNoneImage;
    property LsfgImage: TImage read FLsLsfgImage;
    property MakoImage: TImage read FLsMakoImage;
    property AfmfImage: TImage read FLsAfmfImage;
    property NonePngLogo: TPortableNetworkGraphic read FNonePngLogo;
    property NonePngDimmed: TPortableNetworkGraphic read FNonePngDimmed;
    property LsfgPngLogo: TPortableNetworkGraphic read FLsfgPngLogo;
    property LsfgPngDimmed: TPortableNetworkGraphic read FLsfgPngDimmed;
    property MakoPngLogo: TPortableNetworkGraphic read FMakoPngLogo;
    property MakoPngDimmed: TPortableNetworkGraphic read FMakoPngDimmed;
    property AfmfPngLogo: TPortableNetworkGraphic read FAfmfPngLogo;
    property AfmfPngDimmed: TPortableNetworkGraphic read FAfmfPngDimmed;

    property LogoImage: TImage read FLsLogoImage;
    property DllPathEdit: TEdit read FLsDllPathEdit;
    property BrowseDllBtn: TBitBtn read FLsBrowseDllBtn;
    property DllStatusLabel: TLabel read FLsDllStatusLabel;
    property MakoLogoImage: TImage read FLsMakoLogoImage;
    property MakoPathEdit: TEdit read FLsMakoPathEdit;
    property MakoStatusLabel: TLabel read FLsEngineStatusLabel;
    property MakoNoteLabel: TLabel read FLsMakoNoteLabel;
    property MakoRemoteVer: string read FMakoRemoteVer;
    property MakoUpdateAvailable: Boolean read FMakoUpdateAvailable;
    property LsfgRemoteVer: string read FLsfgRemoteVer;
    property LsfgUpdateAvailable: Boolean read FLsfgUpdateAvailable;
    property MultiplierTrackBar: TTrackBar read FLsMultiplierTrackBar;
    property MultiplierValueLabel: TLabel read FLsMultiplierValueLabel;
    property FlowScaleTrackBar: TTrackBar read FLsFlowScaleTrackBar;
    property FlowScaleValueLabel: TLabel read FLsFlowScaleValueLabel;
    property PerfModeCheckBox: TCheckBox read FLsPerfModeCheckBox;
    property HdrModeCheckBox: TCheckBox read FLsHdrModeCheckBox;
    property NoFp16CheckBox: TCheckBox read FLsNoFp16CheckBox;
    property PerfModeToggle: TToggleSwitch read FLsPerfModeToggle;
    property HdrModeToggle: TToggleSwitch read FLsHdrModeToggle;
    property NoFp16Toggle: TToggleSwitch read FLsNoFp16Toggle;
    property PacingComboBox: TComboBox read FLsPacingComboBox;
    property GpuComboBox: TComboBox read FLsGpuComboBox;
    
    property FgModeComboBox: TComboBox read FLsFgModeComboBox;
    property FgModelComboBox: TComboBox read FLsFgModelComboBox;
    property MakoFgModeComboBox: TComboBox read FLsMakoFgModeComboBox;
    property MakoExtrasCard: TPanel read FLsMakoExtrasCard;
    property MakoProvisionedCheckBox: TCheckBox read FLsMakoProvisionedCheckBox;
    property MakoProvisionedToggle: TToggleSwitch read FLsMakoProvisionedToggle;
    property MakoHdrExposureCheckBox: TCheckBox read FLsMakoHdrExposureCheckBox;
    property MakoHdrExposureToggle: TToggleSwitch read FLsMakoHdrExposureToggle;
    property MakoAntiLagCheckBox: TCheckBox read FLsMakoAntiLagCheckBox;
    property MakoAntiLagToggle: TToggleSwitch read FLsMakoAntiLagToggle;
    property MakoOverlayCheckBox: TCheckBox read FLsMakoOverlayCheckBox;
    property MakoOverlayToggle: TToggleSwitch read FLsMakoOverlayToggle;
    property MakoOverlayConfigBtn: TBitBtn read FLsMakoOverlayConfigBtn;
    property MakoSpatialConfigBtn: TBitBtn read FLsMakoSpatialConfigBtn;
    property MakoMailboxCheckBox: TCheckBox read FLsMakoMailboxCheckBox;
    property MakoMailboxToggle: TToggleSwitch read FLsMakoMailboxToggle;
    property MakoSwapchainCheckBox: TCheckBox read FLsMakoSwapchainCheckBox;
    property MakoSwapchainToggle: TToggleSwitch read FLsMakoSwapchainToggle;
    property MakoHdrQualityComboBox: TComboBox read FLsMakoHdrQualityComboBox;
    property MakoOverlayStyleComboBox: TComboBox read FLsMakoOverlayStyleComboBox;
    property MakoOverlayPosComboBox: TComboBox read FLsMakoOverlayPosComboBox;
    property MakoOverlayBarPosComboBox: TComboBox read FLsMakoOverlayBarPosComboBox;
    property MakoOverlaySizeComboBox: TComboBox read FLsMakoOverlaySizeComboBox;
    property MakoOverlayOpacityTrackBar: TTrackBar read FLsMakoOverlayOpacityTrackBar;
    property MakoOverlayOpacityValueLabel: TLabel read FLsMakoOverlayOpacityValueLabel;
    property TargetFpsTrackBar: TTrackBar read FLsTargetFpsTrackBar;
    property TargetFpsValueLabel: TLabel read FLsTargetFpsValueLabel;
    property AdaptiveMaxMultComboBox: TComboBox read FLsAdaptiveMaxMultComboBox;
    property GpuHeadroomTitleLbl: TLabel read FLsGpuHeadroomTitleLbl;
    property GpuHeadroomComboBox: TComboBox read FLsGpuHeadroomComboBox;
    property GpuHeadroomWarnLbl: TLabel read FLsGpuHeadroomWarnLbl;
    property IsHandheldOrAPU: Boolean read FIsHandheldOrAPU write SetIsHandheldOrAPU;
    property Steady2xCapCheckBox: TCheckBox read FLsSteady2xCapCheckBox;
    property Steady2xCapToggle: TToggleSwitch read FLsSteady2xCapToggle;
    property SmoothCadenceCheckBox: TCheckBox read FLsSmoothCadenceCheckBox;
    property SmoothCadenceToggle: TToggleSwitch read FLsSmoothCadenceToggle;
    property BaseFpsCapTrackBar: TTrackBar read FLsBaseFpsCapTrackBar;
    property BaseFpsCapValueLabel: TLabel read FLsBaseFpsCapValueLabel;
    property RefreshThresholdTrackBar: TTrackBar read FLsRefreshThresholdTrackBar;
    property RefreshThresholdValueLabel: TLabel read FLsRefreshThresholdValueLabel;
    property FgLiveCheckBox: TCheckBox read FLsFgLiveCheckBox;
    property FgLiveToggle: TToggleSwitch read FLsFgLiveToggle;
    property AllowFp16CheckBox: TCheckBox read FLsAllowFp16CheckBox;
    property AllowFp16Toggle: TToggleSwitch read FLsAllowFp16Toggle;
    property UltraPerfCheckBox: TCheckBox read FLsUltraPerfCheckBox;
    property UltraPerfToggle: TToggleSwitch read FLsUltraPerfToggle;
    
    property SpatialCard: TPanel read FLsSpatialCard;
    property ScalingEnableCheckBox: TCheckBox read FLsScalingEnableCheckBox;
    property ScalingEnableToggle: TToggleSwitch read FLsScalingEnableToggle;
    property ScalingMethodComboBox: TComboBox read FLsScalingMethodComboBox;
    property ScalingFactorTrackBar: TTrackBar read FLsScalingFactorTrackBar;
    property ScalingFactorValueLabel: TLabel read FLsScalingFactorValueLabel;
    property ScalingSharpnessTrackBar: TTrackBar read FLsScalingSharpnessTrackBar;
    property ScalingSharpnessValueLabel: TLabel read FLsScalingSharpnessValueLabel;
    property ScalingSupersamplingCheckBox: TCheckBox read FLsScalingSupersamplingCheckBox;
    property ScalingSupersamplingToggle: TToggleSwitch read FLsScalingSupersamplingToggle;
    
    property EngineStatusLabel: TLabel read FLsEngineStatusLabel;
    property CheckUpdatesBtn: TBitBtn read FLsCheckUpdatesBtn;
    property InstallBtn: TBitBtn read FLsInstallBtn;
    property LsfgInstallBtn: TBitBtn read FLsLsfgInstallBtn;
    property LsfgAssistantBtn: TBitBtn read FLsLsfgAssistantBtn;
    property OverridePresentModeCheckBox: TCheckBox read FLsOverridePresentModeCheckBox;
    property OverridePresentModeToggle: TToggleSwitch read FLsOverridePresentModeToggle;
    property PreserveSwapchainCheckBox: TCheckBox read FLsPreserveSwapchainCheckBox;
    property PreserveSwapchainToggle: TToggleSwitch read FLsPreserveSwapchainToggle;
    
    property MethodNoneRadio: TRadioButton read FLsNoneRadio;
    property MethodLsfgRadio: TRadioButton read FLsLsfgRadio;
    property MethodMakoRadio: TRadioButton read FLsMakoRadio;
    property MethodAfmfRadio: TRadioButton read FLsAfmfRadio;
    property MethodNoneImage: TImage read FLsNoneImage;
    property MethodLsfgImage: TImage read FLsLsfgImage;
    property MethodMakoImage: TImage read FLsMakoImage;
    property MethodAfmfImage: TImage read FLsAfmfImage;
    property MethodNoneLabel: TLabel read FLsNoneLbl;
    property MethodLsfgLabel: TLabel read FLsLsfgLbl;
    property MethodMakoLabel: TLabel read FLsMakoLbl;
    property MethodAfmfLabel: TLabel read FLsAfmfLbl;
    property AfmfPerfCard: TPanel read FAfmfPerfCard;
    property AfmfPacingCard: TPanel read FAfmfPacingCard;
    property AfmfOptCard: TPanel read FAfmfOptCard;
    property AfmfDiagCard: TPanel read FAfmfDiagCard;
    property AfmfMultiplierComboBox: TComboBox read FAfmfMultiplierComboBox;
    property LsfgStatusLabel: TLabel read FLsLsfgStatusLabel;
    property AfmfStatusLabel: TLabel read FLsAfmfStatusLabel;
    property AfmfInstallBtn: TBitBtn read FLsAfmfInstallBtn;
    property AfmfRemoteVer: string read FAfmfRemoteVer;
    property AfmfUpdateAvailable: Boolean read FAfmfUpdateAvailable;
    property StatNameLabel[Index: Integer]: TLabel read GetStatNameLabel;
    property StatDot[Index: Integer]: TShape read GetStatDot;
  end;

implementation

uses
  {$IFDEF LCLqt6}
  qt6,
  {$ELSE}
  qt5,
  {$ENDIF}
  qtwidgets,
  overlayunit,
  overlay_config,
  optiscaler_update,
  pe_utils,
  game_discovery,
  lsfg_migration_dialog,
  lsfg_steam_beta_dialog,
  mako_overlay_dialog,
  mako_spatial_dialog,
  notificationunit,
  Process;

const
  MARGIN   = 4;   // outer margin inside scroll box (standard across all tabs)
  GAP      = 6;   // gap between cards
  PAD      = 14;  // inner horizontal padding inside cards
  ROW_H    = 28;  // control row height

function IndexToGpuHeadroomPercent(AIndex: Integer): Integer;
begin
  case AIndex of
    1: Result := 5;
    2: Result := 10;
    3: Result := 15;
    4: Result := 20;
  else
    Result := 0;
  end;
end;

function GpuHeadroomPercentToIndex(APercent: Integer): Integer;
begin
  case APercent of
    5: Result := 1;
    10: Result := 2;
    15: Result := 3;
    20: Result := 4;
  else
    Result := 0;
  end;
end;

procedure InitDefaultMakoConfig(out ACfg: TMakoConfig);
begin
  ACfg.Dll := '';
  ACfg.AllowFp16 := True;
  ACfg.Multiplier := 2;
  ACfg.FlowScale := 1.00;
  ACfg.PerformanceMode := False;
  ACfg.UltraPerformance := False;
  ACfg.HdrMode := False;
  ACfg.FrameGenProvisioned := True;
  ACfg.FrameGenModel := 'mako-fg';
  ACfg.LsfgModel := 'lsfg-3.1';
  ACfg.MakoFgMode := 'balanced';
  ACfg.HdrQuality := 'performance';
  ACfg.AntiLag := False;
  ACfg.Overlay := False;
  ACfg.OverlayStyle := 'rectangle';
  ACfg.OverlayPosition := 'top-left';
  ACfg.OverlayBarPosition := 'top';
  ACfg.OverlaySize := 'medium';
  ACfg.OverlayOpacity := 100;
  ACfg.MailboxCompat := False;
  ACfg.SwapchainCompat := False;
  ACfg.FrameGenEnabled := True;
  ACfg.FrameGenRefreshThreshold := 0;
  ACfg.BaseFpsCap := 0;
  ACfg.Adaptive := False;
  ACfg.TargetFps := 90;
  ACfg.AdaptiveMaxMultiplier := 3;
  ACfg.AdaptiveAutoBaseFpsCap := False;
  ACfg.ScalingEnabled := False;
  ACfg.ScalingMethod := 'mako';
  ACfg.ScalingFactor := 1.50;
  ACfg.ScalingSharpness := 0.80;
  ACfg.ScalingSupersampling := False;
  ACfg.Pacing := 'none';
  ACfg.OverridePresentMode := True;
  ACfg.PreserveSwapchainImageCount := False;
  ACfg.Gpu := '';
  ACfg.GpuHeadroomPercent := 0;
end;

procedure ParseMakoToml(const AFilePath: string; out ACfg: TMakoConfig);
var
  Lines: TStringList;
  i, p: Integer;
  Line, Key, Val: string;
  SeenHdrQuality, SeenMailboxCompat, SeenSwapchainCompat: Boolean;
begin
  InitDefaultMakoConfig(ACfg);
  if not FileExists(AFilePath) then Exit;

  SeenHdrQuality := False;
  SeenMailboxCompat := False;
  SeenSwapchainCompat := False;

  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(AFilePath);
    for i := 0 to Lines.Count - 1 do
    begin
      Line := Trim(Lines[i]);
      if (Line = '') or (Line[1] = '#') or (Line[1] = '[') then Continue;
      p := Pos('=', Line);
      if p > 0 then
      begin
        Key := LowerCase(Trim(Copy(Line, 1, p - 1)));
        Val := Trim(Copy(Line, p + 1, MaxInt));
        if (Length(Val) >= 2) and (Val[1] in ['"', '''']) and (Val[Length(Val)] in ['"', '''']) then
          Val := Copy(Val, 2, Length(Val) - 2);

        if Key = 'dll' then
        begin
          if (ACfg.Dll = '') or FileExists(Val) then
            ACfg.Dll := Val;
        end
        else if Key = 'allow_fp16' then
          ACfg.AllowFp16 := (LowerCase(Val) = 'true') or (Val = '1')
        else if (Key = 'no_fp16') or (Key = 'legacy') then
          ACfg.AllowFp16 := not ((LowerCase(Val) = 'true') or (Val = '1'))
        else if Key = 'multiplier' then
          ACfg.Multiplier := StrToIntDef(Val, ACfg.Multiplier)
        else if Key = 'flow_scale' then
          ACfg.FlowScale := StrToFloatDef(StringReplace(Val, '.', DefaultFormatSettings.DecimalSeparator, []), ACfg.FlowScale)
        else if Key = 'performance_mode' then
          ACfg.PerformanceMode := (LowerCase(Val) = 'true') or (Val = '1')
        else if Key = 'ultra_performance' then
          ACfg.UltraPerformance := (LowerCase(Val) = 'true') or (Val = '1')
        else if Key = 'hdr_mode' then
          ACfg.HdrMode := (LowerCase(Val) = 'true') or (Val = '1')
        else if Key = MAKO_KEY_FG_PROVISIONED then
          ACfg.FrameGenProvisioned := (LowerCase(Val) = 'true') or (Val = '1')
        else if Key = MAKO_KEY_FG_MODEL then
          ACfg.FrameGenModel := LowerCase(Val)
        else if Key = MAKO_KEY_LSFG_MODEL then
        begin
          if LowerCase(Val) = 'lsfg-4' then
            ACfg.LsfgModel := 'lsfg-4.0'
          else
            ACfg.LsfgModel := LowerCase(Val);
        end
        else if Key = MAKO_KEY_FG_MODE then
          ACfg.MakoFgMode := LowerCase(Val)
        else if Key = MAKO_KEY_HDR_QUALITY then
        begin
          ACfg.HdrQuality := LowerCase(Val);
          SeenHdrQuality := True;
        end
        else if Key = MAKO_KEY_ANTI_LAG then
          ACfg.AntiLag := (LowerCase(Val) = 'true') or (Val = '1')
        else if Key = MAKO_KEY_OVERLAY then
          ACfg.Overlay := (LowerCase(Val) = 'true') or (Val = '1')
        else if Key = MAKO_KEY_OVERLAY_STYLE then
          ACfg.OverlayStyle := LowerCase(Val)
        else if Key = MAKO_KEY_OVERLAY_POSITION then
          ACfg.OverlayPosition := LowerCase(Val)
        else if Key = MAKO_KEY_OVERLAY_BAR_POSITION then
          ACfg.OverlayBarPosition := LowerCase(Val)
        else if Key = MAKO_KEY_OVERLAY_SIZE then
          ACfg.OverlaySize := LowerCase(Val)
        else if Key = MAKO_KEY_OVERLAY_OPACITY then
        begin
          ACfg.OverlayOpacity := StrToIntDef(Val, ACfg.OverlayOpacity);
          if ACfg.OverlayOpacity < 10 then ACfg.OverlayOpacity := 10;
          if ACfg.OverlayOpacity > 100 then ACfg.OverlayOpacity := 100;
        end
        else if Key = MAKO_KEY_MAILBOX_COMPAT then
        begin
          ACfg.MailboxCompat := (LowerCase(Val) = 'true') or (Val = '1');
          SeenMailboxCompat := True;
        end
        else if Key = MAKO_KEY_SWAPCHAIN_COMPAT then
        begin
          ACfg.SwapchainCompat := (LowerCase(Val) = 'true') or (Val = '1');
          SeenSwapchainCompat := True;
        end
        else if Key = 'frame_generation_enabled' then
          ACfg.FrameGenEnabled := (LowerCase(Val) = 'true') or (Val = '1')
        else if Key = 'frame_generation_refresh_threshold' then
          ACfg.FrameGenRefreshThreshold := StrToIntDef(Val, ACfg.FrameGenRefreshThreshold)
        else if Key = 'base_fps_cap' then
          ACfg.BaseFpsCap := StrToIntDef(Val, ACfg.BaseFpsCap)
        else if Key = 'adaptive' then
          ACfg.Adaptive := (LowerCase(Val) = 'true') or (Val = '1')
        else if Key = 'target_fps' then
          ACfg.TargetFps := StrToIntDef(Val, ACfg.TargetFps)
        else if Key = 'adaptive_max_multiplier' then
          ACfg.AdaptiveMaxMultiplier := StrToIntDef(Val, ACfg.AdaptiveMaxMultiplier)
        else if Key = 'adaptive_auto_base_fps_cap' then
          ACfg.AdaptiveAutoBaseFpsCap := (LowerCase(Val) = 'true') or (Val = '1')
        else if Key = 'gpu_headroom_percent' then
          ACfg.GpuHeadroomPercent := StrToIntDef(Val, ACfg.GpuHeadroomPercent)
        else if Key = 'scaling_enabled' then
          ACfg.ScalingEnabled := (LowerCase(Val) = 'true') or (Val = '1')
        else if Key = 'scaling_method' then
          ACfg.ScalingMethod := LowerCase(Val)
        else if Key = 'scaling_factor' then
          ACfg.ScalingFactor := StrToFloatDef(StringReplace(Val, '.', DefaultFormatSettings.DecimalSeparator, []), ACfg.ScalingFactor)
        else if Key = 'scaling_sharpness' then
          ACfg.ScalingSharpness := StrToFloatDef(StringReplace(Val, '.', DefaultFormatSettings.DecimalSeparator, []), ACfg.ScalingSharpness)
        else if Key = 'scaling_supersampling' then
          ACfg.ScalingSupersampling := (LowerCase(Val) = 'true') or (Val = '1')
        else if (Key = 'pacing') or (Key = 'experimental_present_mode') then
          ACfg.Pacing := LowerCase(Val)
        else if Key = 'override_present_mode' then
          ACfg.OverridePresentMode := (LowerCase(Val) = 'true') or (Val = '1')
        else if Key = 'preserve_swapchain_image_count' then
          ACfg.PreserveSwapchainImageCount := (LowerCase(Val) = 'true') or (Val = '1');
      end;
    end;

    // Legacy migration fallback when reading pre-v5.5.0 MAKO conf.toml
    if (not SeenHdrQuality) and ACfg.HdrMode then
      ACfg.HdrQuality := 'performance';
    if (not SeenMailboxCompat) and (not ACfg.OverridePresentMode) then
      ACfg.MailboxCompat := False;
    if (not SeenSwapchainCompat) and ACfg.PreserveSwapchainImageCount then
      ACfg.SwapchainCompat := True;
  finally
    Lines.Free;
  end;
end;

procedure ParseLsfgToml(const AFilePath: string; out ADll: string; out AMultiplier: Integer;
  out AFlowScale: Double; out APerfMode, AHdrMode, ANoFp16: Boolean; out APacing: string);
var
  IgnoredOverride, IgnoredPreserve: Boolean;
begin
  ParseLsfgToml(AFilePath, ADll, AMultiplier, AFlowScale, APerfMode, AHdrMode, ANoFp16, APacing,
    IgnoredOverride, IgnoredPreserve);
end;

procedure ParseLsfgToml(const AFilePath: string; out ADll: string; out AMultiplier: Integer;
  out AFlowScale: Double; out APerfMode, AHdrMode, ANoFp16: Boolean; out APacing: string;
  out AOverridePresentMode, APreserveSwapchain: Boolean);
var
  Cfg: TMakoConfig;
begin
  ParseMakoToml(AFilePath, Cfg);
  ADll := Cfg.Dll;
  AMultiplier := Cfg.Multiplier;
  AFlowScale := Cfg.FlowScale;
  APerfMode := Cfg.PerformanceMode;
  AHdrMode := Cfg.HdrMode;
  ANoFp16 := not Cfg.AllowFp16;
  APacing := Cfg.Pacing;
  AOverridePresentMode := Cfg.OverridePresentMode;
  APreserveSwapchain := Cfg.PreserveSwapchainImageCount;
end;

type
  TLsfgVkInstallThread = class(TThread)
  private
    FHelper: TLosslessScalingTabHelper;
    FProgressPct: Integer;
    FProgressStatus: string;
    FSuccess: Boolean;
    procedure SyncProgress;
    procedure SyncFinished;
    procedure OnProgress(Percentage: Integer; const Status: string);
  protected
    procedure Execute; override;
  public
    constructor Create(AHelper: TLosslessScalingTabHelper);
  end;

  TMakoInstallThread = class(TThread)
  private
    FHelper: TLosslessScalingTabHelper;
    FProgressPct: Integer;
    FProgressStatus: string;
    FSuccess: Boolean;
    procedure SyncProgress;
    procedure SyncFinished;
    procedure OnProgress(Percentage: Integer; const Status: string);
  protected
    procedure Execute; override;
  public
    constructor Create(AHelper: TLosslessScalingTabHelper);
  end;

  TMakoCheckUpdateThread = class(TThread)
  private
    FHelper: TLosslessScalingTabHelper;
    FRemoteVer: string;
    FLocalVer: string;
    procedure SyncResult;
  protected
    procedure Execute; override;
  public
    constructor Create(AHelper: TLosslessScalingTabHelper);
  end;

  TLsfgVkCheckUpdateThread = class(TThread)
  private
    FHelper: TLosslessScalingTabHelper;
    FRemoteVer: string;
    FLocalVer: string;
    procedure SyncResult;
  protected
    procedure Execute; override;
  public
    constructor Create(AHelper: TLosslessScalingTabHelper);
  end;

  TAfmfInstallThread = class(TThread)
  private
    FHelper: TLosslessScalingTabHelper;
    FProgressPct: Integer;
    FProgressStatus: string;
    procedure OnProgress(Percentage: Integer; const Status: string);
    procedure SyncProgress;
    procedure SyncFinished;
  protected
    procedure Execute; override;
  public
    constructor Create(AHelper: TLosslessScalingTabHelper);
  end;

  TAfmfCheckUpdateThread = class(TThread)
  private
    FHelper: TLosslessScalingTabHelper;
    FRemoteVer: string;
    FLocalVer: string;
    procedure SyncResult;
  protected
    procedure Execute; override;
  public
    constructor Create(AHelper: TLosslessScalingTabHelper);
  end;

constructor TMakoInstallThread.Create(AHelper: TLosslessScalingTabHelper);
begin
  inherited Create(True);
  FHelper := AHelper;
  FreeOnTerminate := True;
end;

procedure TMakoInstallThread.OnProgress(Percentage: Integer; const Status: string);
begin
  FProgressPct := Percentage;
  FProgressStatus := Status;
  Synchronize(@SyncProgress);
end;

procedure TMakoInstallThread.SyncProgress;
begin
  if not Assigned(FHelper) then Exit;
  if Assigned(FHelper.FLsProgressBar) then
  begin
    FHelper.FLsProgressBar.Visible := True;
    FHelper.FLsProgressBar.Position := FProgressPct;
  end;
  if Assigned(FHelper.FLsProgressLabel) then
  begin
    FHelper.FLsProgressLabel.Visible := True;
    FHelper.FLsProgressLabel.Caption := FProgressStatus;
  end;
end;

procedure TMakoInstallThread.SyncFinished;
begin
  if not Assigned(FHelper) then Exit;
  if Assigned(FHelper.FLsProgressBar) then
    FHelper.FLsProgressBar.Visible := False;
  if Assigned(FHelper.FLsProgressLabel) then
    FHelper.FLsProgressLabel.Visible := False;
  if Assigned(FHelper.FLsInstallBtn) then
    FHelper.FLsInstallBtn.Enabled := True;
  if Assigned(FHelper.FLsCheckUpdatesBtn) then
    FHelper.FLsCheckUpdatesBtn.Enabled := True;
  FHelper.FMakoVersionCached := '';
  FHelper.FMakoUpdateAvailable := False;
  FHelper.FMakoRemoteVer := '';
  FHelper.UpdateEngineStatus;
  if Assigned(FHelper.FForm) and (FHelper.FForm is Tgoverlayform) then
    Tgoverlayform(FHelper.FForm).RefreshHomeMakoStatus;
  FHelper.ReflowLosslessScalingTab(FHelper.FLsScrollBox.ClientWidth);
end;

procedure TMakoInstallThread.Execute;
begin
  FSuccess := CheckAndInstallMako(True, @OnProgress);
  Synchronize(@SyncFinished);
end;

constructor TLsfgVkInstallThread.Create(AHelper: TLosslessScalingTabHelper);
begin
  inherited Create(True);
  FHelper := AHelper;
  FreeOnTerminate := True;
end;

procedure TLsfgVkInstallThread.OnProgress(Percentage: Integer; const Status: string);
begin
  FProgressPct := Percentage;
  FProgressStatus := Status;
  Synchronize(@SyncProgress);
end;

procedure TLsfgVkInstallThread.SyncProgress;
begin
  if not Assigned(FHelper) then Exit;
  if Assigned(FHelper.FLsProgressBar) then
  begin
    FHelper.FLsProgressBar.Visible := True;
    FHelper.FLsProgressBar.Position := FProgressPct;
  end;
  if Assigned(FHelper.FLsProgressLabel) then
  begin
    FHelper.FLsProgressLabel.Visible := True;
    FHelper.FLsProgressLabel.Caption := FProgressStatus;
  end;
end;

procedure TLsfgVkInstallThread.SyncFinished;
var
  LocalVer: string;
begin
  if not Assigned(FHelper) then Exit;
  if Assigned(FHelper.FLsProgressBar) then
    FHelper.FLsProgressBar.Visible := False;
  if Assigned(FHelper.FLsProgressLabel) then
    FHelper.FLsProgressLabel.Visible := False;
  if Assigned(FHelper.FLsLsfgInstallBtn) then
    FHelper.FLsLsfgInstallBtn.Enabled := True;
  FHelper.FLsfgVersionCached := '';
  if FSuccess then
  begin
    LocalVer := optiscaler_update.GetLsfgVkInstalledVersion;
    while (LocalVer <> '') and (LocalVer[1] in ['v', 'V']) do
      Delete(LocalVer, 1, 1);
    if (FHelper.FLsfgRemoteVer = '') or (LocalVer = '') or
       (CompareVersions(FHelper.FLsfgRemoteVer, LocalVer) <= 0) then
      FHelper.FLsfgUpdateAvailable := False;
  end;
  FHelper.UpdateStatusCard;
  if Assigned(FHelper.FForm) and (FHelper.FForm is Tgoverlayform) then
  begin
    Tgoverlayform(FHelper.FForm).RefreshHomeMakoStatus;
    Tgoverlayform(FHelper.FForm).RefreshHomeModuleStatus;
  end;
  FHelper.ReflowLosslessScalingTab(FHelper.FLsScrollBox.ClientWidth);
end;

procedure TLsfgVkInstallThread.Execute;
begin
  FSuccess := CheckAndInstallLsfgVk(True, @OnProgress);
  Synchronize(@SyncFinished);
end;

constructor TMakoCheckUpdateThread.Create(AHelper: TLosslessScalingTabHelper);
begin
  inherited Create(True);
  FHelper := AHelper;
  FreeOnTerminate := True;
end;

procedure TMakoCheckUpdateThread.Execute;
var
  DummyUrl: string;
begin
  FLocalVer := GetMakoInstalledVersion;
  FRemoteVer := GetMakoLatestRemoteVersion(DummyUrl);
  Synchronize(@SyncResult);
end;

procedure TMakoCheckUpdateThread.SyncResult;
begin
  if not Assigned(FHelper) then Exit;
  FHelper.FCheckingUpdate := False;
  FHelper.ApplyMakoUpdateResult(FLocalVer, FRemoteVer);
end;

constructor TLsfgVkCheckUpdateThread.Create(AHelper: TLosslessScalingTabHelper);
begin
  inherited Create(True);
  FHelper := AHelper;
  FreeOnTerminate := True;
end;

procedure TLsfgVkCheckUpdateThread.Execute;
var
  DummyUrl: string;
begin
  FLocalVer := GetLsfgVkInstalledVersion;
  FRemoteVer := GetLsfgVkLatestRemoteVersion(DummyUrl);
  Synchronize(@SyncResult);
end;

procedure TLsfgVkCheckUpdateThread.SyncResult;
var
  CleanLocal, CleanRemote: string;
begin
  if not Assigned(FHelper) then Exit;
  FHelper.FLsfgCheckingUpdate := False;

  CleanLocal := FLocalVer;
  CleanRemote := FRemoteVer;
  while (CleanLocal <> '') and (CleanLocal[1] in ['v', 'V']) do
    Delete(CleanLocal, 1, 1);
  while (CleanRemote <> '') and (CleanRemote[1] in ['v', 'V']) do
    Delete(CleanRemote, 1, 1);

  if (CleanRemote <> '') and (CleanLocal <> '') and (CompareVersions(CleanRemote, CleanLocal) > 0) then
  begin
    FHelper.FLsfgRemoteVer := CleanRemote;
    FHelper.FLsfgUpdateAvailable := True;

    if Assigned(FHelper.FLsLsfgStatusLabel) then
    begin
      FHelper.FLsLsfgStatusLabel.Caption := CleanLocal + ' → ' + CleanRemote;
      FHelper.FLsLsfgStatusLabel.Font.Color := $0044AAFF;
    end;
    if Assigned(FHelper.FLsLsfgInstallBtn) then
    begin
      FHelper.FLsLsfgInstallBtn.Caption := 'Install update';
      FHelper.FLsLsfgInstallBtn.Visible := True;
      FHelper.FLsLsfgInstallBtn.Enabled := True;
    end;
    FHelper.UpdateStatusCard;
    if Assigned(FHelper.FForm) and (FHelper.FForm is Tgoverlayform) then
    begin
      Tgoverlayform(FHelper.FForm).RefreshHomeMakoStatus;
      Tgoverlayform(FHelper.FForm).RefreshHomeModuleStatus;
    end;
    FHelper.ReflowLosslessScalingTab(FHelper.FLsScrollBox.ClientWidth);
  end
  else
  begin
    FHelper.FLsfgUpdateAvailable := False;
    FHelper.FLsfgRemoteVer := CleanRemote;
  end;
end;

constructor TAfmfInstallThread.Create(AHelper: TLosslessScalingTabHelper);
begin
  inherited Create(True);
  FHelper := AHelper;
  FreeOnTerminate := True;
end;

procedure TAfmfInstallThread.OnProgress(Percentage: Integer; const Status: string);
begin
  FProgressPct := Percentage;
  FProgressStatus := Status;
  Synchronize(@SyncProgress);
end;

procedure TAfmfInstallThread.SyncProgress;
begin
  if not Assigned(FHelper) then Exit;
  if Assigned(FHelper.FLsProgressBar) then
  begin
    FHelper.FLsProgressBar.Visible := True;
    FHelper.FLsProgressBar.Position := FProgressPct;
  end;
  if Assigned(FHelper.FLsProgressLabel) then
  begin
    FHelper.FLsProgressLabel.Visible := True;
    FHelper.FLsProgressLabel.Caption := FProgressStatus;
  end;
end;

procedure TAfmfInstallThread.SyncFinished;
begin
  if not Assigned(FHelper) then Exit;
  if Assigned(FHelper.FLsProgressBar) then
    FHelper.FLsProgressBar.Visible := False;
  if Assigned(FHelper.FLsProgressLabel) then
    FHelper.FLsProgressLabel.Visible := False;
  if Assigned(FHelper.FLsAfmfInstallBtn) then
    FHelper.FLsAfmfInstallBtn.Enabled := True;
  FHelper.FAfmfVersionCached := '';
  FHelper.UpdateStatusCard;
  if Assigned(FHelper.FForm) and (FHelper.FForm is Tgoverlayform) then
  begin
    Tgoverlayform(FHelper.FForm).RefreshHomeMakoStatus;
    Tgoverlayform(FHelper.FForm).RefreshHomeModuleStatus;
  end;
  FHelper.ReflowLosslessScalingTab(FHelper.FLsScrollBox.ClientWidth);
end;

procedure TAfmfInstallThread.Execute;
begin
  optiscaler_update.CheckAndInstallAfmf(True, @OnProgress);
  Synchronize(@SyncFinished);
end;

constructor TAfmfCheckUpdateThread.Create(AHelper: TLosslessScalingTabHelper);
begin
  inherited Create(True);
  FHelper := AHelper;
  FreeOnTerminate := True;
end;

procedure TAfmfCheckUpdateThread.Execute;
var
  DummyUrl: string;
begin
  FLocalVer := optiscaler_update.GetAfmfInstalledVersion;
  FRemoteVer := optiscaler_update.GetAfmfLatestRemoteVersion(DummyUrl);
  Synchronize(@SyncResult);
end;

procedure TAfmfCheckUpdateThread.SyncResult;
var
  CleanLocal, CleanRemote: string;
begin
  if not Assigned(FHelper) then Exit;
  FHelper.FAfmfCheckingUpdate := False;

  CleanLocal := FLocalVer;
  CleanRemote := FRemoteVer;
  while (CleanLocal <> '') and (CleanLocal[1] in ['v', 'V']) do
    Delete(CleanLocal, 1, 1);
  while (CleanRemote <> '') and (CleanRemote[1] in ['v', 'V']) do
    Delete(CleanRemote, 1, 1);

  if (CleanRemote <> '') and (CleanLocal <> '') and (CompareVersions(CleanRemote, CleanLocal) > 0) then
  begin
    FHelper.FAfmfRemoteVer := CleanRemote;
    FHelper.FAfmfUpdateAvailable := True;

    if Assigned(FHelper.FLsAfmfStatusLabel) then
    begin
      FHelper.FLsAfmfStatusLabel.Caption := CleanLocal + ' → ' + CleanRemote;
      FHelper.FLsAfmfStatusLabel.Font.Color := $0044AAFF;
    end;
    if Assigned(FHelper.FLsAfmfInstallBtn) then
    begin
      FHelper.FLsAfmfInstallBtn.Caption := 'Install update';
      FHelper.FLsAfmfInstallBtn.Visible := True;
      FHelper.FLsAfmfInstallBtn.Enabled := True;
    end;
    FHelper.UpdateStatusCard;
    if Assigned(FHelper.FForm) and (FHelper.FForm is Tgoverlayform) then
    begin
      Tgoverlayform(FHelper.FForm).RefreshHomeMakoStatus;
      Tgoverlayform(FHelper.FForm).RefreshHomeModuleStatus;
    end;
    FHelper.ReflowLosslessScalingTab(FHelper.FLsScrollBox.ClientWidth);
  end
  else
  begin
    FHelper.FAfmfUpdateAvailable := False;
    FHelper.FAfmfRemoteVer := CleanRemote;
  end;
end;

procedure TLosslessScalingTabHelper.InstallAfmfClick(Sender: TObject);
begin
  if Assigned(FLsAfmfInstallBtn) then
    FLsAfmfInstallBtn.Enabled := False;
  TAfmfInstallThread.Create(Self).Start;
end;

function TLosslessScalingTabHelper.GetStatDot(Index: Integer): TShape;
begin
  if (Index >= 0) and (Index <= 3) then
    Result := FLsStatDots[Index]
  else
    Result := nil;
end;

function TLosslessScalingTabHelper.GetStatNameLabel(Index: Integer): TLabel;
begin
  if (Index >= 0) and (Index <= 3) then
    Result := FLsStatNameLbls[Index]
  else
    Result := nil;
end;

procedure TLosslessScalingTabHelper.SetAfmfUpdateState(const ARemoteVer: string; AAvailable: Boolean);
begin
  FAfmfRemoteVer := ARemoteVer;
  FAfmfUpdateAvailable := AAvailable;
  if AAvailable then
  begin
    FLsfgUpdateAvailable := False;
    FMakoUpdateAvailable := False;
    FInterpolationMethod := imAfmf;
  end;
  UpdateStatusCard;
  if Assigned(FForm) and (FForm is Tgoverlayform) then
  begin
    Tgoverlayform(FForm).RefreshHomeMakoStatus;
    Tgoverlayform(FForm).RefreshHomeModuleStatus;
  end;
end;

procedure TLosslessScalingTabHelper.SetMakoUpdateState(const ARemoteVer: string; AAvailable: Boolean);
begin
  FMakoRemoteVer := ARemoteVer;
  FMakoUpdateAvailable := AAvailable;
  if AAvailable then
  begin
    FLsfgUpdateAvailable := False;
    FInterpolationMethod := imMako;
  end;
  UpdateEngineStatus;
  UpdateStatusCard;
  if Assigned(FForm) and (FForm is Tgoverlayform) then
  begin
    Tgoverlayform(FForm).RefreshHomeMakoStatus;
    Tgoverlayform(FForm).RefreshHomeModuleStatus;
  end;
end;

procedure TLosslessScalingTabHelper.SetLsfgUpdateState(const ARemoteVer: string; AAvailable: Boolean);
begin
  FLsfgRemoteVer := ARemoteVer;
  FLsfgUpdateAvailable := AAvailable;
  if AAvailable then
  begin
    FMakoUpdateAvailable := False;
    FInterpolationMethod := imLsfg;
  end;
  UpdateStatusCard;
  if Assigned(FForm) and (FForm is Tgoverlayform) then
  begin
    Tgoverlayform(FForm).RefreshHomeMakoStatus;
    Tgoverlayform(FForm).RefreshHomeModuleStatus;
  end;
end;

// Apply the result of a MAKO runtime update check. The comparison guards the
// runtime downgrade regression: a remote tag that is not strictly newer than
// the installed one must never enable the update affordances.
procedure TLosslessScalingTabHelper.ApplyMakoUpdateResult(const ALocalVer, ARemoteVer: string);
var
  CleanLocal, CleanRemote: string;
begin
  CleanLocal := ALocalVer;
  CleanRemote := ARemoteVer;
  while (CleanLocal <> '') and (CleanLocal[1] in ['v', 'V']) do
    Delete(CleanLocal, 1, 1);
  while (CleanRemote <> '') and (CleanRemote[1] in ['v', 'V']) do
    Delete(CleanRemote, 1, 1);

  if (CleanRemote <> '') and (CleanLocal <> '') and (CompareVersions(CleanRemote, CleanLocal) > 0) then
  begin
    FMakoRemoteVer := CleanRemote;
    FMakoUpdateAvailable := True;

    if Assigned(FLsEngineStatusLabel) then
    begin
      FLsEngineStatusLabel.Caption := CleanLocal + ' → ' + CleanRemote;
      FLsEngineStatusLabel.Font.Color := $0044AAFF;
    end;
    if Assigned(FLsInstallBtn) then
    begin
      FLsInstallBtn.Caption := 'Install update';
      FLsInstallBtn.Visible := True;
      FLsInstallBtn.Enabled := True;
    end;
    UpdateStatusCard;
    if Assigned(FForm) and (FForm is Tgoverlayform) then
      Tgoverlayform(FForm).RefreshHomeMakoStatus;
    if Assigned(FLsScrollBox) then
      ReflowLosslessScalingTab(FLsScrollBox.ClientWidth);
  end
  else
  begin
    FMakoUpdateAvailable := False;
    FMakoRemoteVer := CleanRemote;

    if CleanLocal <> '' then
    begin
      if Assigned(FLsEngineStatusLabel) then
      begin
        FLsEngineStatusLabel.Caption := '● MAKO ' + CleanLocal + ' is up to date';
        FLsEngineStatusLabel.Font.Color := CLR_TEXT_SUCCESS;
      end;
      if Assigned(FLsInstallBtn) then
        FLsInstallBtn.Visible := False;
    end;

    UpdateStatusCard;
    if Assigned(FForm) and (FForm is Tgoverlayform) then
      Tgoverlayform(FForm).RefreshHomeMakoStatus;
  end;
end;

constructor TLosslessScalingTabHelper.Create(AForm: TForm);
begin
  inherited Create;
  FForm := AForm;
  FMakoRemoteVer := '';
  FMakoUpdateAvailable := False;
  FLsfgRemoteVer := '';
  FLsfgUpdateAvailable := False;
  FLsfgCheckingUpdate := False;
  FLsfgUpdateCheckedThisSession := False;
  FHideSteamBetaNotice := False;
  FHideSteamBetaNoticeLoaded := False;
  FLastReflowW := 0;
  FLastDllValid := -1;
  FLastDllTheme := CurrentTheme;
  FIsHandheldOrAPU := systemdetector.IsHandheldOrAPU;
  FLsLastMethod := imLsfg;
  FSyncingMethodToggle := False;
end;

destructor TLosslessScalingTabHelper.Destroy;
begin
  if Assigned(FNonePngLogo) then FNonePngLogo.Free;
  if Assigned(FLsfgPngLogo) then FLsfgPngLogo.Free;
  if Assigned(FMakoPngLogo) then FMakoPngLogo.Free;
  if Assigned(FAfmfPngLogo) then FAfmfPngLogo.Free;
  if Assigned(FNonePngDimmed) then FNonePngDimmed.Free;
  if Assigned(FLsfgPngDimmed) then FLsfgPngDimmed.Free;
  if Assigned(FMakoPngDimmed) then FMakoPngDimmed.Free;
  if Assigned(FAfmfPngDimmed) then FAfmfPngDimmed.Free;
  inherited Destroy;
end;

procedure TLosslessScalingTabHelper.MethodCardPaint(Sender: TObject);
var
  P: TPanel;
  IsActive: Boolean;
begin
  if not (Sender is TPanel) then Exit;
  P := TPanel(Sender);
  case P.Tag of
    0: IsActive := (FInterpolationMethod = imLsfg);
    1: IsActive := (FInterpolationMethod = imMako);
    2: IsActive := (FInterpolationMethod = imAfmf);
  else
    IsActive := False;
  end;
  PaintSelectableCard(P, IsActive);
end;

procedure TLosslessScalingTabHelper.SyncMethodToggleUI;
var
  i: Integer;
begin
  if FInterpolationMethod <> imNone then
    FLsLastMethod := FInterpolationMethod;
  if Assigned(FLsMethodToggle) then
  begin
    FSyncingMethodToggle := True;
    try
      FLsMethodToggle.Checked := (FInterpolationMethod <> imNone);
    finally
      FSyncingMethodToggle := False;
    end;
    FLsMethodToggle.Invalidate;
  end;
  for i := 0 to 2 do
    if Assigned(FLsMethodCards[i]) then
      FLsMethodCards[i].Invalidate;
end;

procedure TLosslessScalingTabHelper.MethodHeaderToggleChange(Sender: TObject);
var
  Target: TInterpolationMethod;
begin
  if FSyncingMethodToggle then Exit;
  if Assigned(FForm) and (FForm is Tgoverlayform) and Tgoverlayform(FForm).FLoadingConfig then Exit;
  if not Assigned(FLsMethodToggle) then Exit;

  if not FLsMethodToggle.Checked then
  begin
    if FInterpolationMethod <> imNone then
      FLsLastMethod := FInterpolationMethod;
    MethodNoneClick(Sender);
  end
  else
  begin
    Target := FLsLastMethod;
    if Target = imNone then
      Target := imLsfg;
    case Target of
      imLsfg: MethodLsfgClick(Sender);
      imMako: MethodMakoClick(Sender);
      imAfmf: MethodAfmfClick(Sender);
    else
      MethodLsfgClick(Sender);
    end;
  end;
end;

procedure TLosslessScalingTabHelper.SyncToolEnabledForMethod;
begin
  if FInSetInterpolationMethod > 0 then Exit;
  if not (Assigned(FForm) and (FForm is Tgoverlayform)) then Exit;
  if Tgoverlayform(FForm).FLoadingConfig then Exit;
  Tgoverlayform(FForm).FNavToolEnabled[2] := (FInterpolationMethod <> imNone);
  Tgoverlayform(FForm).ApplyToolEnabledState(2, Tgoverlayform(FForm).FNavToolEnabled[2]);
end;

procedure TLosslessScalingTabHelper.MethodNoneClick(Sender: TObject);
var
  PrevMethod: TInterpolationMethod;
begin
  PrevMethod := FInterpolationMethod;
  SetInterpolationMethod(imNone);
  ControlStateChange(Sender);
  SyncToolEnabledForMethod;
  if (PrevMethod <> imNone) and Assigned(FForm) and (FForm is Tgoverlayform) and
     (not Tgoverlayform(FForm).FLoadingConfig) then
    Tgoverlayform(FForm).AnimateTabMethodChange(Tgoverlayform(FForm).losslessScalingTabSheet, FLsMethodCard);
end;

procedure TLosslessScalingTabHelper.MethodLsfgClick(Sender: TObject);
var
  PrevMethod: TInterpolationMethod;
begin
  PrevMethod := FInterpolationMethod;
  SetInterpolationMethod(imLsfg);
  SyncToolEnabledForMethod;
  if Assigned(FLsMultiplierTrackBar) and (FLsMultiplierTrackBar.Position <= 1) then
  begin
    FLsMultiplierTrackBar.Position := 2;
    if Assigned(FLsMultiplierValueLabel) then
      FLsMultiplierValueLabel.Caption := '2x';
  end;
  ControlStateChange(Sender);
  if (PrevMethod <> imLsfg) and Assigned(FForm) and (FForm is Tgoverlayform) and
     (not Tgoverlayform(FForm).FLoadingConfig) then
    Tgoverlayform(FForm).AnimateTabMethodChange(Tgoverlayform(FForm).losslessScalingTabSheet, FLsMethodCard);

  if not (Assigned(FForm) and (FForm is Tgoverlayform) and Tgoverlayform(FForm).FLoadingConfig) then
  begin
    if ShouldShowSteamBetaNotice then
      ShowLsfgSteamBetaNoticeDialog(FForm, Self);
  end;
end;

procedure TLosslessScalingTabHelper.MethodMakoClick(Sender: TObject);
var
  PrevMethod: TInterpolationMethod;
begin
  PrevMethod := FInterpolationMethod;
  SetInterpolationMethod(imMako);
  ControlStateChange(Sender);
  SyncToolEnabledForMethod;
  if (PrevMethod <> imMako) and Assigned(FForm) and (FForm is Tgoverlayform) and
     (not Tgoverlayform(FForm).FLoadingConfig) then
    Tgoverlayform(FForm).AnimateTabMethodChange(Tgoverlayform(FForm).losslessScalingTabSheet, FLsMethodCard);
end;

procedure TLosslessScalingTabHelper.MethodAfmfClick(Sender: TObject);
var
  OptiActive: Boolean;
  PrevMethod: TInterpolationMethod;
begin
  PrevMethod := FInterpolationMethod;
  OptiActive := False;
  if Assigned(FForm) and (FForm is Tgoverlayform) then
  begin
    if (Assigned(Tgoverlayform(FForm).optiscalerRadioButton) and Tgoverlayform(FForm).optiscalerRadioButton.Checked) or
       (Assigned(Tgoverlayform(FForm).dlssenablerRadioButton) and Tgoverlayform(FForm).dlssenablerRadioButton.Checked) then
      OptiActive := True;
  end;

  if OptiActive and not (Assigned(FForm) and (FForm is Tgoverlayform) and Tgoverlayform(FForm).FLoadingConfig) then
  begin
    if (Application.Title = 'goverlay-gui-tests') or
       (MessageDlg('Frame Interpolation Conflict',
         'OptiScaler / DLSS Enabler is currently active. AFMF is incompatible with concurrent upscaling or frame generation layers.' + LineEnding + LineEnding +
         'Do you want to disable OptiScaler and activate AFMF?',
         mtConfirmation, [mbYes, mbNo], 0) = mrYes) then
    begin
      if Assigned(FForm) and (FForm is Tgoverlayform) then
      begin
        if Assigned(Tgoverlayform(FForm).noneUpscalerRadioButton) then
          Tgoverlayform(FForm).noneUpscalerRadioButton.Checked := True;
        if Assigned(Tgoverlayform(FForm).optiscalerRadioButton) then
          Tgoverlayform(FForm).optiscalerRadioButton.Checked := False;
        if Assigned(Tgoverlayform(FForm).dlssenablerRadioButton) then
          Tgoverlayform(FForm).dlssenablerRadioButton.Checked := False;
        Tgoverlayform(FForm).noneUpscalerRadioButtonClick(Tgoverlayform(FForm).noneUpscalerRadioButton);
        Tgoverlayform(FForm).SaveOptiScalerConfig(True);
      end;
    end
    else
    begin
      SetInterpolationMethod(PrevMethod);
      SyncMethodToggleUI;
      Exit;
    end;
  end;

  SetInterpolationMethod(imAfmf);
  ControlStateChange(Sender);
  SyncToolEnabledForMethod;
  if GetEnvironmentVariable('GOVERLAY_TEST') = '1' then
    SaveLosslessConfig;
  if (PrevMethod <> imAfmf) and Assigned(FForm) and (FForm is Tgoverlayform) and
     (not Tgoverlayform(FForm).FLoadingConfig) then
    Tgoverlayform(FForm).AnimateTabMethodChange(Tgoverlayform(FForm).losslessScalingTabSheet, FLsMethodCard);
end;

procedure TLosslessScalingTabHelper.AfmfMinFpsTrackBarChange(Sender: TObject);
begin
  if Assigned(FAfmfMinFpsValueLabel) and Assigned(FAfmfMinFpsTrackBar) then
    FAfmfMinFpsValueLabel.Caption := IntToStr(FAfmfMinFpsTrackBar.Position) + ' FPS';
  ControlStateChange(Sender);
end;

procedure TLosslessScalingTabHelper.AfmfStaticSadTrackBarChange(Sender: TObject);
begin
  if Assigned(FAfmfStaticSadValueLabel) and Assigned(FAfmfStaticSadTrackBar) then
    FAfmfStaticSadValueLabel.Caption := IntToStr(FAfmfStaticSadTrackBar.Position);
  ControlStateChange(Sender);
end;

procedure TLosslessScalingTabHelper.AfmfControlChange(Sender: TObject);
begin
  ControlStateChange(Sender);
end;

function TLosslessScalingTabHelper.CheckAfmfLayerInstalled(out APath: string): Boolean;
var
  HomeDir, UserLayerDir: string;
begin
  APath := '';
  HomeDir := GetUserDir;
  UserLayerDir := IncludeTrailingPathDelimiter(HomeDir) + '.local/share/vulkan/implicit_layer.d/';

  if FileExists(UserLayerDir + 'afmf-linux.json') then
    APath := UserLayerDir + 'afmf-linux.json'
  else if FileExists('/usr/local/share/vulkan/implicit_layer.d/afmf-linux.json') then
    APath := '/usr/local/share/vulkan/implicit_layer.d/afmf-linux.json'
  else if FileExists('/usr/share/vulkan/implicit_layer.d/afmf-linux.json') then
    APath := '/usr/share/vulkan/implicit_layer.d/afmf-linux.json'
  else if FileExists('/etc/vulkan/implicit_layer.d/afmf-linux.json') then
    APath := '/etc/vulkan/implicit_layer.d/afmf-linux.json'
  else if FileExists('/app/share/vulkan/implicit_layer.d/afmf-linux.json') then
    APath := '/app/share/vulkan/implicit_layer.d/afmf-linux.json';

  Result := APath <> '';
end;

procedure TLosslessScalingTabHelper.UpdateLosslessMissingBanner;
var
  NeedsBanner: Boolean;
  ToolName: string;
  j: Integer;
  Lbl: TLabel;
begin
  if not Assigned(FForm) or not (FForm is Tgoverlayform) then Exit;

  NeedsBanner := False;
  ToolName := '';

  case FInterpolationMethod of
    imLsfg:
      begin
        NeedsBanner := (not TConfigManager.IsModuleEnabled(MODULE_LSFGVK)) or
                       (not optiscaler_update.IsLsfgVkInstalled);
        ToolName := 'lsfg-vk';
      end;
    imMako:
      begin
        NeedsBanner := (not TConfigManager.IsModuleEnabled(MODULE_MAKO)) or
                       (not optiscaler_update.IsMakoInstalled);
        ToolName := 'MAKO';
      end;
    imAfmf:
      begin
        NeedsBanner := (not TConfigManager.IsModuleEnabled(MODULE_AFMF)) or
                       (not optiscaler_update.IsAfmfInstalled);
        ToolName := 'AFMF';
      end;
  else
    NeedsBanner := False;
  end;

  if NeedsBanner then
  begin
    if not Assigned(Tgoverlayform(FForm).FLosslessMissingBanner) then
      Tgoverlayform(FForm).FLosslessMissingBanner := Tgoverlayform(FForm).CreateDependencyWarningBanner(
        FLsBgPanel,
        ToolName,
        '',
        '',
        @Tgoverlayform(FForm).RecheckDependenciesClick,
        @Tgoverlayform(FForm).ViewStatusClick
      );

    for j := 0 to Tgoverlayform(FForm).FLosslessMissingBanner.ControlCount - 1 do
    begin
      if Tgoverlayform(FForm).FLosslessMissingBanner.Controls[j] is TLabel then
      begin
        Lbl := TLabel(Tgoverlayform(FForm).FLosslessMissingBanner.Controls[j]);
        if Lbl.Font.Bold then
          Lbl.Caption := ToolName + ' is not installed'
        else if Lbl.Caption <> '⚠️' then
          Lbl.Caption := ToolName + ' runtime is not installed or enabled.';
      end;
    end;
    Tgoverlayform(FForm).FLosslessMissingBanner.Parent := FLsBgPanel;
    Tgoverlayform(FForm).FLosslessMissingBanner.Visible := True;
    Tgoverlayform(FForm).FLosslessMissingBanner.BringToFront;
  end
  else
  begin
    if Assigned(Tgoverlayform(FForm).FLosslessMissingBanner) then
      Tgoverlayform(FForm).FLosslessMissingBanner.Visible := False;
  end;

  if Assigned(FLsScrollBox) then
    ReflowLosslessScalingTab(FLsScrollBox.ClientWidth);
end;

procedure TLosslessScalingTabHelper.SetInterpolationMethod(AMethod: TInterpolationMethod);
var
  CurDll: string;
  PrevMethod: TInterpolationMethod;
  IsLoading, IsGuiTest: Boolean;
begin
  PrevMethod := FInterpolationMethod;
  FInterpolationMethod := AMethod;
  IsLoading := Assigned(FForm) and (FForm is Tgoverlayform) and Tgoverlayform(FForm).FLoadingConfig;
  IsGuiTest := (Application.Title = 'goverlay-gui-tests');

  if Assigned(FForm) and (FForm is Tgoverlayform) and Assigned(Tgoverlayform(FForm).enwaylandCheckBox) then
  begin
    if (AMethod = imMako) and (PrevMethod <> imMako) then
    begin
      FSavedWaylandChecked := Tgoverlayform(FForm).enwaylandCheckBox.Checked;
      FHasSavedWayland := True;
      if Tgoverlayform(FForm).enwaylandCheckBox.Checked then
        Tgoverlayform(FForm).enwaylandCheckBox.Checked := False;
      Tgoverlayform(FForm).enwaylandCheckBox.Enabled := False;
      if (not IsLoading) and (not IsGuiTest) then
        ShowToast(ntWarning, 'Wayland disabled: incompatible with MAKO renderer', 3500);
    end
    else if (AMethod <> imMako) and (PrevMethod = imMako) then
    begin
      Tgoverlayform(FForm).enwaylandCheckBox.Enabled := True;
      if FHasSavedWayland then
      begin
        Tgoverlayform(FForm).enwaylandCheckBox.Checked := FSavedWaylandChecked;
        FHasSavedWayland := False;
      end;
    end;
    if (AMethod = imLsfg) and (not IsLoading) then
      Tgoverlayform(FForm).WarnIfVkSumiLsfgConflict;
  end;
  Inc(FInSetInterpolationMethod);
  try
    if Assigned(FLsNoneRadio) then FLsNoneRadio.Checked := (AMethod = imNone);
    if Assigned(FLsLsfgRadio) then FLsLsfgRadio.Checked := (AMethod = imLsfg);
    if Assigned(FLsMakoRadio) then FLsMakoRadio.Checked := (AMethod = imMako);
    if Assigned(FLsAfmfRadio) then FLsAfmfRadio.Checked := (AMethod = imAfmf);
  finally
    Dec(FInSetInterpolationMethod);
  end;

  if Assigned(FLsDllPathEdit) then
  begin
    CurDll := Trim(FLsDllPathEdit.Text);
    if AMethod = imLsfg then
    begin
      if CurDll <> '' then
      begin
        if SameText(ExtractFileName(CurDll), 'Lossless.dll') then
          FLsDllPathEdit.Text := ExtractFilePath(CurDll) + 'lsfg-vk.dll';
      end
      else
        FLsDllPathEdit.Text := DetectSteamLosslessDll(True);
      FLsDllPathEdit.TextHint := 'Path to lsfg-vk.dll (e.g. ~/.local/share/Steam/steamapps/common/Lossless Scaling/lsfg-vk.dll)';
      if Assigned(FLsBrowseDllBtn) then
      begin
        FLsBrowseDllBtn.Hint := 'Browse for lsfg-vk.dll';
        FLsBrowseDllBtn.ShowHint := True;
      end;
    end
    else if AMethod = imMako then
    begin
      if CurDll <> '' then
      begin
        if SameText(ExtractFileName(CurDll), 'lsfg-vk.dll') then
          FLsDllPathEdit.Text := ExtractFilePath(CurDll) + 'Lossless.dll';
      end
      else
        FLsDllPathEdit.Text := DetectSteamLosslessDll(False);
      FLsDllPathEdit.TextHint := 'Path to Lossless.dll (e.g. ~/.local/share/Steam/steamapps/common/Lossless Scaling/Lossless.dll)';
      if Assigned(FLsBrowseDllBtn) then
      begin
        FLsBrowseDllBtn.Hint := 'Browse for Lossless.dll';
        FLsBrowseDllBtn.ShowHint := True;
      end;
    end;
  end;

  if not (Assigned(FForm) and (FForm is Tgoverlayform) and Tgoverlayform(FForm).FLoadingConfig) then
  begin
    if (AMethod in [imLsfg, imMako]) and Assigned(FLsMultiplierTrackBar) and (FLsMultiplierTrackBar.Position < 1) then
    begin
      FLsMultiplierTrackBar.Position := 2;
      if Assigned(FLsMultiplierValueLabel) then
        FLsMultiplierValueLabel.Caption := '2x';
    end
    else if (AMethod in [imNone, imAfmf]) and Assigned(FLsMultiplierTrackBar) then
    begin
      FLsMultiplierTrackBar.Position := 1;
      if Assigned(FLsMultiplierValueLabel) then
        FLsMultiplierValueLabel.Caption := '1x (Disabled)';
    end;
  end;

  if Assigned(FLsMultiplierTrackBar) and Assigned(FLsMultiplierValueLabel) then
  begin
    if (FLsMultiplierTrackBar.Position <= 1) and (AMethod = imLsfg) then
      FLsMultiplierValueLabel.Caption := '1x (Bypass)'
    else if (FLsMultiplierTrackBar.Position <= 1) then
      FLsMultiplierValueLabel.Caption := '1x (Disabled)'
    else
      FLsMultiplierValueLabel.Caption := IntToStr(FLsMultiplierTrackBar.Position) + 'x FPS';
  end;

  UpdateMethodImageOpacity;
  UpdateControlsEnabled;
  if Assigned(FLsDllPathEdit) and FLsDllPathEdit.HandleAllocated then
    UpdateDllStatus
  else
    UpdateStatusCard;
  UpdateMigrationAlertState;
  UpdateLosslessMissingBanner;
  if Assigned(FLsScrollBox) then
    ReflowLosslessScalingTab(FLsScrollBox.ClientWidth);
end;

function TLosslessScalingTabHelper.GetInterpolationMethod: TInterpolationMethod;
begin
  Result := FInterpolationMethod;
end;

procedure TLosslessScalingTabHelper.UpdateMethodImageOpacity;
begin
  if Assigned(FLsNoneImage) and Assigned(FLsNoneRadio) then
  begin
    FLsNoneImage.Enabled := True;
    if FLsNoneRadio.Checked then
    begin
      if Assigned(FNonePngLogo) then
        FLsNoneImage.Picture.Assign(FNonePngLogo);
    end
    else
    begin
      if Assigned(FNonePngDimmed) then
        FLsNoneImage.Picture.Assign(FNonePngDimmed);
    end;
  end;

  if Assigned(FLsLsfgImage) and Assigned(FLsLsfgRadio) then
  begin
    FLsLsfgImage.Enabled := True;
    if FLsLsfgRadio.Checked then
    begin
      if Assigned(FLsfgPngLogo) then
        FLsLsfgImage.Picture.Assign(FLsfgPngLogo);
    end
    else
    begin
      if Assigned(FLsfgPngDimmed) then
        FLsLsfgImage.Picture.Assign(FLsfgPngDimmed);
    end;
  end;

  if Assigned(FLsMakoImage) and Assigned(FLsMakoRadio) then
  begin
    FLsMakoImage.Enabled := True;
    if FLsMakoRadio.Checked then
    begin
      if Assigned(FMakoPngLogo) then
        FLsMakoImage.Picture.Assign(FMakoPngLogo);
    end
    else
    begin
      if Assigned(FMakoPngDimmed) then
        FLsMakoImage.Picture.Assign(FMakoPngDimmed);
    end;
  end;

  if Assigned(FLsAfmfImage) and Assigned(FLsAfmfRadio) then
  begin
    FLsAfmfImage.Enabled := True;
    if FLsAfmfRadio.Checked then
    begin
      if Assigned(FAfmfPngLogo) then
        FLsAfmfImage.Picture.Assign(FAfmfPngLogo);
    end
    else
    begin
      if Assigned(FAfmfPngDimmed) then
        FLsAfmfImage.Picture.Assign(FAfmfPngDimmed);
    end;
  end;

  SyncMethodToggleUI;
end;

function TLosslessScalingTabHelper.CheckLsfgVkLayerInstalled(out APath: string): Boolean;
var
  HomeDir, UserLayerDir, XdgLayerDir, LibPath: string;
begin
  APath := '';
  optiscaler_update.EnsureUserLsfgVkManifestsPatched;
  HomeDir := GetUserDir;
  UserLayerDir := IncludeTrailingPathDelimiter(HomeDir) + '.local/share/vulkan/implicit_layer.d/';
  XdgLayerDir := optiscaler_update.GetUserVulkanImplicitDir;

  if FileExists(XdgLayerDir + 'VkLayer_LSFGVK_frame_generation.json') then
    APath := XdgLayerDir + 'VkLayer_LSFGVK_frame_generation.json'
  else if FileExists(UserLayerDir + 'VkLayer_LSFGVK_frame_generation.json') then
    APath := UserLayerDir + 'VkLayer_LSFGVK_frame_generation.json'
  else if FileExists('/usr/share/vulkan/implicit_layer.d/VkLayer_LSFGVK_frame_generation.json') then
    APath := '/usr/share/vulkan/implicit_layer.d/VkLayer_LSFGVK_frame_generation.json'
  else if FileExists('/etc/vulkan/implicit_layer.d/VkLayer_LSFGVK_frame_generation.json') then
    APath := '/etc/vulkan/implicit_layer.d/VkLayer_LSFGVK_frame_generation.json'
  else if FileExists('/usr/local/share/vulkan/implicit_layer.d/VkLayer_LSFGVK_frame_generation.json') then
    APath := '/usr/local/share/vulkan/implicit_layer.d/VkLayer_LSFGVK_frame_generation.json'
  else if FileExists('/app/lib/extensions/vulkan/lsfgvk/share/vulkan/implicit_layer.d/VkLayer_LSFGVK_frame_generation.json') then
    APath := '/app/lib/extensions/vulkan/lsfgvk/share/vulkan/implicit_layer.d/VkLayer_LSFGVK_frame_generation.json'
  else if FileExists('/usr/lib/extensions/vulkan/lsfgvk/share/vulkan/implicit_layer.d/VkLayer_LSFGVK_frame_generation.json') then
    APath := '/usr/lib/extensions/vulkan/lsfgvk/share/vulkan/implicit_layer.d/VkLayer_LSFGVK_frame_generation.json'
  else if FileExists(XdgLayerDir + 'VkLayer_LS_frame_generation.json') then
    APath := XdgLayerDir + 'VkLayer_LS_frame_generation.json'
  else if FileExists(XdgLayerDir + 'VkLayer_LSFGVK.json') then
    APath := XdgLayerDir + 'VkLayer_LSFGVK.json'
  else if FileExists(UserLayerDir + 'VkLayer_LS_frame_generation.json') then
    APath := UserLayerDir + 'VkLayer_LS_frame_generation.json'
  else if FileExists(UserLayerDir + 'VkLayer_LSFGVK.json') then
    APath := UserLayerDir + 'VkLayer_LSFGVK.json'
  else if FileExists('/usr/share/vulkan/implicit_layer.d/VkLayer_LS_frame_generation.json') then
    APath := '/usr/share/vulkan/implicit_layer.d/VkLayer_LS_frame_generation.json'
  else if FileExists('/usr/share/vulkan/implicit_layer.d/VkLayer_LSFGVK.json') then
    APath := '/usr/share/vulkan/implicit_layer.d/VkLayer_LSFGVK.json'
  else if FileExists('/etc/vulkan/implicit_layer.d/VkLayer_LS_frame_generation.json') then
    APath := '/etc/vulkan/implicit_layer.d/VkLayer_LS_frame_generation.json'
  else if FileExists('/etc/vulkan/implicit_layer.d/VkLayer_LSFGVK.json') then
    APath := '/etc/vulkan/implicit_layer.d/VkLayer_LSFGVK.json'
  else
  begin
    LibPath := optiscaler_update.GetLsfgVkLibraryPath;
    if (LibPath <> '') and FileExists(LibPath) then
      APath := LibPath;
  end;

  Result := APath <> '';
end;

function TLosslessScalingTabHelper.GetLsfgVkInstalledVersion(const ALayerJsonPath: string): string;
var
  RawVer: string;
begin
  if FLsfgVersionCached <> '' then
    Exit(FLsfgVersionCached);

  RawVer := optiscaler_update.GetLsfgVkInstalledVersion;
  if RawVer <> '' then
  begin
    FLsfgVersionCached := RawVer;
    Exit(RawVer);
  end;

  FLsfgVersionCached := 'Installed';
  Result := 'Installed';
end;

function TLosslessScalingTabHelper.GetLsfgVkLibraryPath(const ALayerJsonPath: string): string;
var
  Candidate: string;
begin
  Candidate := optiscaler_update.GetLsfgVkLibraryPath;
  if Candidate <> '' then Exit(Candidate);
  Result := ALayerJsonPath;
end;

procedure TLosslessScalingTabHelper.UpdateStatusCard;
var
  DllP, MakoVer, MakoLib, LsfgPath, LsfgVer, LsfgLib, AfmfPath, AfmfVer, AfmfLib: string;
  HasLsfg, HasAfmf: Boolean;
  i: Integer;
const
  CLR_OK   = $0044BB44;
  CLR_NONE = $00666666;
  CYAN_VER = $00F0BE30;
begin
  if not Assigned(FLsStatDots[0]) then Exit;

  // Ensure all 4 software status rows remain visible at all times
  for i := 0 to 3 do
  begin
    if Assigned(FLsStatDots[i]) then FLsStatDots[i].Visible := True;
    if Assigned(FLsStatNameLbls[i]) then FLsStatNameLbls[i].Visible := True;
  end;
  if Assigned(FLsDllPathEdit) then FLsDllPathEdit.Visible := True;
  if Assigned(FLsBrowseDllBtn) then FLsBrowseDllBtn.Visible := True;
  if Assigned(FLsEngineStatusLabel) then FLsEngineStatusLabel.Visible := True;
  if Assigned(FLsLsfgStatusLabel) then FLsLsfgStatusLabel.Visible := True;
  if Assigned(FLsAfmfStatusLabel) then FLsAfmfStatusLabel.Visible := True;
  if Assigned(FLsDllStatusLabel) then FLsDllStatusLabel.Visible := False;

  // 0: Lossless Scaling library
  if Assigned(FLsDllPathEdit) then
    DllP := Trim(FLsDllPathEdit.Text)
  else
    DllP := '';

  if (DllP <> '') and FileExists(DllP) then
    FLsStatDots[0].Brush.Color := CLR_OK
  else if (FInterpolationMethod = imMako) and
          ((not Assigned(FLsFgModelComboBox)) or (FLsFgModelComboBox.ItemIndex = 0)) and
          ((not Assigned(FLsScalingMethodComboBox)) or not (FLsScalingMethodComboBox.ItemIndex in [1, 2])) then
  begin
    FLsStatDots[0].Brush.Color := CLR_OK;
    if Assigned(FLsDllPathEdit) then
      FLsDllPathEdit.TextHint := 'Optional (Lossless.dll) — only required for LSFG models or LS1 scaling';
  end
  else
  begin
    FLsStatDots[0].Brush.Color := CLR_NONE;
    if Assigned(FLsDllPathEdit) and (FInterpolationMethod = imMako) then
      FLsDllPathEdit.TextHint := 'Required for LSFG / LS1 — select Lossless.dll';
  end;

  if Assigned(FLsStatNameLbls[0]) then
    FLsStatNameLbls[0].Caption := 'Lossless Scaling';

  // 1: MAKO
  if FMakoVersionCached <> '' then
    MakoVer := FMakoVersionCached
  else
  begin
    MakoVer := GetMakoInstalledVersion;
    while (MakoVer <> '') and (MakoVer[1] in ['v', 'V']) do
      Delete(MakoVer, 1, 1);
    FMakoVersionCached := MakoVer;
  end;
  MakoLib := GetMakoLibraryPath;

  if Assigned(FLsStatNameLbls[1]) then
    FLsStatNameLbls[1].Caption := 'MAKO';

  if MakoVer <> '' then
  begin
    FLsStatDots[1].Brush.Color := CLR_OK;
    if Assigned(FLsEngineStatusLabel) then
    begin
      if FMakoUpdateAvailable and (FMakoRemoteVer <> '') and (FMakoRemoteVer <> MakoVer) then
      begin
        FLsEngineStatusLabel.Caption := MakoVer + ' → ' + FMakoRemoteVer;
        FLsEngineStatusLabel.Font.Color := $0044AAFF;
      end
      else
      begin
        FLsEngineStatusLabel.Caption := MakoVer;
        FLsEngineStatusLabel.Font.Color := CYAN_VER;
      end;
      FLsEngineStatusLabel.Hint := MakoLib;
      FLsEngineStatusLabel.ShowHint := (MakoLib <> '');
    end;
  end
  else if IsMakoInstalled then
  begin
    FLsStatDots[1].Brush.Color := CLR_OK;
    if Assigned(FLsEngineStatusLabel) then
    begin
      FLsEngineStatusLabel.Caption := 'Installed';
      FLsEngineStatusLabel.Font.Color := CYAN_VER;
      FLsEngineStatusLabel.Hint := MakoLib;
      FLsEngineStatusLabel.ShowHint := (MakoLib <> '');
    end;
  end
  else
  begin
    FLsStatDots[1].Brush.Color := CLR_NONE;
    if Assigned(FLsEngineStatusLabel) then
    begin
      FLsEngineStatusLabel.Caption := 'Not installed';
      FLsEngineStatusLabel.Font.Color := RGBToColor(255, 90, 95);
      FLsEngineStatusLabel.Hint := '';
      FLsEngineStatusLabel.ShowHint := False;
    end;
  end;

  if Assigned(FLsEngineStatusLabel) and Assigned(FLsMakoNoteLabel) then
  begin
    FLsEngineStatusLabel.AdjustSize;
    FLsMakoNoteLabel.AdjustSize;
    FLsMakoNoteLabel.Left := FLsEngineStatusLabel.Left + FLsEngineStatusLabel.Width + 8;
    FLsMakoNoteLabel.Top := FLsEngineStatusLabel.Top;
  end;

  // 2: lsfg-vk layer
  if Assigned(FLsStatNameLbls[2]) then
    FLsStatNameLbls[2].Caption := 'lsfg-vk';

  HasLsfg := CheckLsfgVkLayerInstalled(LsfgPath);
  if HasLsfg then
  begin
    if FLsfgVersionCached <> '' then
      LsfgVer := FLsfgVersionCached
    else
    begin
      LsfgVer := GetLsfgVkInstalledVersion(LsfgPath);
      while (LsfgVer <> '') and (LsfgVer[1] in ['v', 'V']) do
        Delete(LsfgVer, 1, 1);
      FLsfgVersionCached := LsfgVer;
    end;
    LsfgLib := GetLsfgVkLibraryPath(LsfgPath);
    FLsStatDots[2].Brush.Color := CLR_OK;
    if Assigned(FLsLsfgStatusLabel) then
    begin
      if FLsfgUpdateAvailable and (FLsfgRemoteVer <> '') and (FLsfgRemoteVer <> LsfgVer) then
      begin
        FLsLsfgStatusLabel.Caption := LsfgVer + ' → ' + FLsfgRemoteVer;
        FLsLsfgStatusLabel.Font.Color := $0044AAFF;
      end
      else
      begin
        if LsfgVer <> '' then
          FLsLsfgStatusLabel.Caption := LsfgVer
        else
          FLsLsfgStatusLabel.Caption := 'Installed';
        FLsLsfgStatusLabel.Font.Color := CYAN_VER;
      end;
      FLsLsfgStatusLabel.Hint := LsfgLib;
      FLsLsfgStatusLabel.ShowHint := (LsfgLib <> '');
    end;

    if FLsfgUpdateAvailable and (FLsfgRemoteVer <> '') and (FLsfgRemoteVer <> LsfgVer) then
    begin
      if Assigned(FLsLsfgInstallBtn) then
      begin
        FLsLsfgInstallBtn.Caption := 'Install update';
        FLsLsfgInstallBtn.Visible := True;
        FLsLsfgInstallBtn.Enabled := True;
      end;
    end
    else
    begin
      if Assigned(FLsLsfgInstallBtn) then
        FLsLsfgInstallBtn.Visible := False;
    end;
  end
  else
  begin
    FLsStatDots[2].Brush.Color := CLR_NONE;
    if Assigned(FLsLsfgStatusLabel) then
    begin
      FLsLsfgStatusLabel.Caption := 'Not installed';
      FLsLsfgStatusLabel.Font.Color := RGBToColor(255, 90, 95);
      FLsLsfgStatusLabel.Hint := '';
      FLsLsfgStatusLabel.ShowHint := False;
    end;
    if Assigned(FLsLsfgInstallBtn) then
    begin
      FLsLsfgInstallBtn.Caption := 'Install runtime';
      FLsLsfgInstallBtn.Visible := True;
      FLsLsfgInstallBtn.Enabled := True;
    end;
  end;

  // 3: AFMF
  if Assigned(FLsStatNameLbls[3]) then
    FLsStatNameLbls[3].Caption := 'AFMF';

  HasAfmf := CheckAfmfLayerInstalled(AfmfPath);
  if HasAfmf then
  begin
    if FAfmfVersionCached <> '' then
      AfmfVer := FAfmfVersionCached
    else
    begin
      AfmfVer := optiscaler_update.GetAfmfInstalledVersion;
      while (AfmfVer <> '') and (AfmfVer[1] in ['v', 'V']) do
        Delete(AfmfVer, 1, 1);
      FAfmfVersionCached := AfmfVer;
    end;
    AfmfLib := optiscaler_update.GetAfmfLibraryPath;
    if AfmfLib = '' then AfmfLib := AfmfPath;
    FLsStatDots[3].Brush.Color := CLR_OK;
    if Assigned(FLsAfmfStatusLabel) then
    begin
      if FAfmfUpdateAvailable and (FAfmfRemoteVer <> '') and (FAfmfRemoteVer <> AfmfVer) then
      begin
        FLsAfmfStatusLabel.Caption := AfmfVer + ' → ' + FAfmfRemoteVer;
        FLsAfmfStatusLabel.Font.Color := $0044AAFF;
      end
      else
      begin
        if AfmfVer <> '' then
          FLsAfmfStatusLabel.Caption := AfmfVer
        else
          FLsAfmfStatusLabel.Caption := 'Installed';
        FLsAfmfStatusLabel.Font.Color := CYAN_VER;
      end;
      FLsAfmfStatusLabel.Hint := AfmfLib;
      FLsAfmfStatusLabel.ShowHint := (AfmfLib <> '');
    end;

    if FAfmfUpdateAvailable and (FAfmfRemoteVer <> '') and (FAfmfRemoteVer <> AfmfVer) then
    begin
      if Assigned(FLsAfmfInstallBtn) then
      begin
        FLsAfmfInstallBtn.Caption := 'Install update';
        FLsAfmfInstallBtn.Visible := True;
        FLsAfmfInstallBtn.Enabled := True;
      end;
    end
    else
    begin
      if Assigned(FLsAfmfInstallBtn) then
        FLsAfmfInstallBtn.Visible := False;
    end;
  end
  else
  begin
    FLsStatDots[3].Brush.Color := CLR_NONE;
    if Assigned(FLsAfmfStatusLabel) then
    begin
      FLsAfmfStatusLabel.Caption := 'Not installed';
      FLsAfmfStatusLabel.Font.Color := RGBToColor(255, 90, 95);
      FLsAfmfStatusLabel.Hint := '';
      FLsAfmfStatusLabel.ShowHint := False;
    end;
    if Assigned(FLsAfmfInstallBtn) then
    begin
      FLsAfmfInstallBtn.Caption := 'Install runtime';
      FLsAfmfInstallBtn.Visible := True;
      FLsAfmfInstallBtn.Enabled := True;
    end;
  end;
end;

function TLosslessScalingTabHelper.GetConfigFile: string;
begin
  if Assigned(FForm) and (FForm is Tgoverlayform) then
    Result := Tgoverlayform(FForm).GetEffectiveConfigDir + 'bgmod.conf'
  else
    Result := GetGameConfigDir('') + 'bgmod.conf';
end;

function TLosslessScalingTabHelper.DetectSteamLosslessDll(ForLsfg: Boolean): string;
const
  RelDllMako = 'common/Lossless Scaling/Lossless.dll';
  RelDllLsfg = 'common/Lossless Scaling/lsfg-vk.dll';
var
  Libs: TStringList;
  i: Integer;
  CandidateMako, CandidateLsfg, FallbackDir: string;
begin
  if ForLsfg and FSteamLsfgDllDetectedThisSession then
    Exit(FDetectedSteamLsfgDllCached);
  if (not ForLsfg) and FSteamDllDetectedThisSession then
    Exit(FDetectedSteamDllCached);

  Result := '';
  FallbackDir := '';
  Libs := TStringList.Create;
  try
    Tgoverlayform(FForm).GetSteamLibraries(Libs);
    for i := 0 to Libs.Count - 1 do
    begin
      CandidateMako := IncludeTrailingPathDelimiter(Libs[i]) + RelDllMako;
      CandidateLsfg := IncludeTrailingPathDelimiter(Libs[i]) + RelDllLsfg;
      if FileExists(CandidateLsfg) and ForLsfg then
      begin
        FDetectedSteamLsfgDllCached := CandidateLsfg;
        FSteamLsfgDllDetectedThisSession := True;
        Exit(CandidateLsfg);
      end;
      if FileExists(CandidateMako) then
      begin
        if FallbackDir = '' then FallbackDir := ExtractFilePath(CandidateMako);
        if not ForLsfg then
        begin
          FDetectedSteamDllCached := CandidateMako;
          FSteamDllDetectedThisSession := True;
          Exit(CandidateMako);
        end;
      end;
    end;
  finally
    Libs.Free;
  end;
  
  // Direct fallback checks
  CandidateMako := IncludeTrailingPathDelimiter(GetUserDir) + '.local/share/Steam/steamapps/' + RelDllMako;
  CandidateLsfg := IncludeTrailingPathDelimiter(GetUserDir) + '.local/share/Steam/steamapps/' + RelDllLsfg;
  if FileExists(CandidateLsfg) and ForLsfg then
  begin
    FDetectedSteamLsfgDllCached := CandidateLsfg;
    FSteamLsfgDllDetectedThisSession := True;
    Exit(CandidateLsfg);
  end;
  if FileExists(CandidateMako) then
  begin
    if FallbackDir = '' then FallbackDir := ExtractFilePath(CandidateMako);
    if not ForLsfg then
    begin
      FDetectedSteamDllCached := CandidateMako;
      FSteamDllDetectedThisSession := True;
      Exit(CandidateMako);
    end;
  end;
  
  CandidateMako := IncludeTrailingPathDelimiter(GetUserDir) + '.steam/steam/steamapps/' + RelDllMako;
  CandidateLsfg := IncludeTrailingPathDelimiter(GetUserDir) + '.steam/steam/steamapps/' + RelDllLsfg;
  if FileExists(CandidateLsfg) and ForLsfg then
  begin
    FDetectedSteamLsfgDllCached := CandidateLsfg;
    FSteamLsfgDllDetectedThisSession := True;
    Exit(CandidateLsfg);
  end;
  if FileExists(CandidateMako) then
  begin
    if FallbackDir = '' then FallbackDir := ExtractFilePath(CandidateMako);
    if not ForLsfg then
    begin
      FDetectedSteamDllCached := CandidateMako;
      FSteamDllDetectedThisSession := True;
      Exit(CandidateMako);
    end;
  end;
  
  CandidateMako := IncludeTrailingPathDelimiter(GetUserDir) + '.var/app/com.valvesoftware.Steam/.local/share/Steam/steamapps/' + RelDllMako;
  CandidateLsfg := IncludeTrailingPathDelimiter(GetUserDir) + '.var/app/com.valvesoftware.Steam/.local/share/Steam/steamapps/' + RelDllLsfg;
  if FileExists(CandidateLsfg) and ForLsfg then
  begin
    FDetectedSteamLsfgDllCached := CandidateLsfg;
    FSteamLsfgDllDetectedThisSession := True;
    Exit(CandidateLsfg);
  end;
  if FileExists(CandidateMako) then
  begin
    if FallbackDir = '' then FallbackDir := ExtractFilePath(CandidateMako);
    if not ForLsfg then
    begin
      FDetectedSteamDllCached := CandidateMako;
      FSteamDllDetectedThisSession := True;
      Exit(CandidateMako);
    end;
  end;

  if ForLsfg then
  begin
    if FallbackDir <> '' then
      Result := FallbackDir + 'lsfg-vk.dll'
    else
      Result := '';
    FDetectedSteamLsfgDllCached := Result;
    FSteamLsfgDllDetectedThisSession := True;
  end
  else
  begin
    if FallbackDir <> '' then
      Result := FallbackDir + 'Lossless.dll'
    else
      Result := '';
    FDetectedSteamDllCached := Result;
    FSteamDllDetectedThisSession := True;
  end;
end;

function TLosslessScalingTabHelper.CheckSteamBetaDllHealth(out ADllPath: string): Boolean;
var
  TargetDll, AltDll, BaseDir: string;
begin
  Result := False;
  ADllPath := '';
  TargetDll := Trim(FLsDllPathEdit.Text);
  if (TargetDll <> '') and SameText(ExtractFileName(TargetDll), 'lsfg-vk.dll') then
    BaseDir := ExtractFilePath(TargetDll)
  else
  begin
    AltDll := DetectSteamLosslessDll(False);
    if AltDll <> '' then
      BaseDir := ExtractFilePath(AltDll)
    else
      BaseDir := '';
  end;

  if BaseDir <> '' then
  begin
    ADllPath := BaseDir + 'lsfg-vk.dll';
    if FileExists(BaseDir + 'Lossless.dll') and not FileExists(ADllPath) then
      Result := True;
  end;
end;

function TLosslessScalingTabHelper.GetHideSteamBetaNotice: Boolean;
var
  Ini: TIniFile;
  ConfigPath: string;
begin
  if FHideSteamBetaNoticeLoaded then
    Exit(FHideSteamBetaNotice);

  Result := False;
  try
    ConfigPath := IncludeTrailingPathDelimiter(TConfigManager.GetGoverlayFolder) + 'goverlay.conf';
    if FileExists(ConfigPath) then
    begin
      Ini := TIniFile.Create(ConfigPath);
      try
        Result := Ini.ReadBool('LosslessScaling', 'HideSteamBetaNotice', False);
      finally
        Ini.Free;
      end;
    end;
  except
  end;
  FHideSteamBetaNotice := Result;
  FHideSteamBetaNoticeLoaded := True;
end;

procedure TLosslessScalingTabHelper.SetHideSteamBetaNotice(AValue: Boolean);
var
  Ini: TIniFile;
  ConfigPath, ConfigDir: string;
begin
  FHideSteamBetaNotice := AValue;
  FHideSteamBetaNoticeLoaded := True;
  try
    ConfigPath := IncludeTrailingPathDelimiter(TConfigManager.GetGoverlayFolder) + 'goverlay.conf';
    ConfigDir := ExtractFilePath(ConfigPath);
    if not DirectoryExists(ConfigDir) then
      ForceDirectories(ConfigDir);
    Ini := TIniFile.Create(ConfigPath);
    try
      Ini.WriteBool('LosslessScaling', 'HideSteamBetaNotice', AValue);
    finally
      Ini.Free;
    end;
  except
  end;
end;

function TLosslessScalingTabHelper.ShouldShowSteamBetaNotice: Boolean;
var
  BetaDll: string;
begin
  Result := False;
  if GetHideSteamBetaNotice then Exit;
  Result := CheckSteamBetaDllHealth(BetaDll);
end;

function TLosslessScalingTabHelper.CheckLegacySystemLayersHealth(AFoundFiles: TStringList): Boolean;
var
  CandidatePaths: array[0..5] of string;
  i: Integer;
  P: string;
begin
  Result := False;
  AFoundFiles.Clear;  // callers own and create the list
  CandidatePaths[0] := '/etc/vulkan/implicit_layer.d/VkLayer_LS_frame_generation.json';
  CandidatePaths[1] := '/usr/lib/liblsfg-vk.so';
  CandidatePaths[2] := '/usr/lib64/liblsfg-vk.so';
  CandidatePaths[3] := '/usr/bin/lsfg-vk-ui';
  CandidatePaths[4] := '/usr/share/applications/lsfg-vk-ui.desktop';
  CandidatePaths[5] := IncludeTrailingPathDelimiter(GetUserDir) + '.local/share/vulkan/implicit_layer.d/VkLayer_LS_frame_generation.json';

  for i := 0 to High(CandidatePaths) do
  begin
    P := CandidatePaths[i];
    if FileExists(P) then
    begin
      AFoundFiles.Add(P);
      Result := True;
    end;
  end;
end;

function TLosslessScalingTabHelper.CheckUserConfigHealth(out AConfigPath: string): Boolean;
var
  UserCfg: string;
  Lines: TStringList;
  Content: string;
begin
  Result := False;
  UserCfg := IncludeTrailingPathDelimiter(GetUserDir) + '.config/lsfg-vk/conf.toml';
  AConfigPath := UserCfg;
  if not FileExists(UserCfg) then Exit;

  Lines := TStringList.Create;
  try
    try
      Lines.LoadFromFile(UserCfg);
      Content := Lines.Text;
      if (Pos('version = 1', Content) > 0) or (Pos('[[game]]', Content) > 0) then
        Result := True
      else if (Pos('version = 2', Content) = 0) and (Pos('[[profile]]', Content) = 0) then
        Result := True;
    except
      Result := False;
    end;
  finally
    Lines.Free;
  end;
end;

function TLosslessScalingTabHelper.CheckMigrationHazards(out HasBetaIssue, HasLegacyFiles, HasConfigIssue: Boolean): Boolean;
var
  DllP, CfgP: string;
  FoundList: TStringList;
begin
  FoundList := TStringList.Create;
  try
    HasBetaIssue := CheckSteamBetaDllHealth(DllP);
    HasLegacyFiles := CheckLegacySystemLayersHealth(FoundList);
    HasConfigIssue := CheckUserConfigHealth(CfgP);
    Result := HasBetaIssue or HasLegacyFiles or HasConfigIssue;
  finally
    FoundList.Free;
  end;
end;

function TLosslessScalingTabHelper.ModernizeUserConfig(out ABackupPath: string): Boolean;
var
  UserCfg, BackupFile, DllP, CfgDir: string;
  Lines: TStringList;
begin
  Result := False;
  ABackupPath := '';
  CfgDir := IncludeTrailingPathDelimiter(GetUserDir) + '.config/lsfg-vk';
  if not DirectoryExists(CfgDir) then
    ForceDirectories(CfgDir);
  UserCfg := CfgDir + PathDelim + 'conf.toml';

  if FileExists(UserCfg) then
  begin
    BackupFile := UserCfg + '.v1.bak';
    if FileExists(BackupFile) then
      DeleteFile(BackupFile);
    if not RenameFile(UserCfg, BackupFile) then
    begin
      Lines := TStringList.Create;
      try
        Lines.LoadFromFile(UserCfg);
        Lines.SaveToFile(BackupFile);
        DeleteFile(UserCfg);
      finally
        Lines.Free;
      end;
    end;
    ABackupPath := BackupFile;
  end;

  DllP := Trim(FLsDllPathEdit.Text);
  if SameText(ExtractFileName(DllP), 'Lossless.dll') then
    DllP := ExtractFilePath(DllP) + 'lsfg-vk.dll';
  if (DllP = '') or not FileExists(DllP) then
    DllP := DetectSteamLosslessDll(True);

  Lines := TStringList.Create;
  try
    Lines.Add('version = 2');
    Lines.Add('');
    Lines.Add('[global]');
    if (DllP <> '') and FileExists(DllP) then
      Lines.Add('dll = "' + DllP + '"')
    else
      Lines.Add('# dll = "/path/to/lsfg-vk.dll"');
    Lines.Add('allow_fp16 = true');
    Lines.Add('');
    Lines.Add('[[profile]]');
    Lines.Add('name = "pascube"');
    Lines.Add('active_in = ["pascube"]');
    Lines.Add('multiplier = 2');
    Lines.Add('flow_scale = 1.00');
    Lines.Add('performance_mode = false');
    Lines.Add('pacing = "vsync"');
    Lines.Add('override_present_mode = true');
    Lines.Add('preserve_swapchain_image_count = false');
    Lines.Add('');
    Lines.Add('[[profile]]');
    Lines.Add('name = "vkcube"');
    Lines.Add('active_in = ["vkcube"]');
    Lines.Add('multiplier = 2');
    Lines.Add('flow_scale = 1.00');
    Lines.Add('performance_mode = false');
    Lines.Add('pacing = "vsync"');
    Lines.Add('override_present_mode = true');
    Lines.Add('preserve_swapchain_image_count = false');
    Lines.SaveToFile(UserCfg);
    Result := True;
  finally
    Lines.Free;
  end;
end;

procedure TLosslessScalingTabHelper.UpdateMigrationAlertState;
var
  HasBeta, HasLegacy, HasCfg, AnyHazard: Boolean;
  Reasons: string;
begin
  if not Assigned(FLsMigrationAlertCard) then Exit;

  if FInterpolationMethod <> imLsfg then
  begin
    if FLsMigrationAlertCard.Visible then
    begin
      FLsMigrationAlertCard.Visible := False;
      if Assigned(FLsScrollBox) then
        ReflowLosslessScalingTab(FLsScrollBox.ClientWidth);
    end;
    Exit;
  end;

  AnyHazard := CheckMigrationHazards(HasBeta, HasLegacy, HasCfg);
  if FLsMigrationAlertCard.Visible <> AnyHazard then
  begin
    FLsMigrationAlertCard.Visible := AnyHazard;
    if Assigned(FLsScrollBox) then
      ReflowLosslessScalingTab(FLsScrollBox.ClientWidth);
  end;

  if AnyHazard then
  begin
    Reasons := '';
    if HasBeta then
      Reasons := Reasons + 'Steam beta branch missing (lsfg-vk.dll). ';
    if HasLegacy then
      Reasons := Reasons + 'Conflicting 1.x layers detected. ';
    if HasCfg then
      Reasons := Reasons + 'Legacy user config detected.';

    if Assigned(FLsMigrationAlertDescLbl) then
      FLsMigrationAlertDescLbl.Caption := Trim(Reasons);
  end;
end;

procedure TLosslessScalingTabHelper.MigrationAlertPaint(Sender: TObject);
var
  P: TPanel;
begin
  if not (Sender is TPanel) then Exit;
  P := TPanel(Sender);
  P.Canvas.Brush.Color := P.Color;
  P.Canvas.Pen.Color := RGBToColor(245, 158, 11);
  P.Canvas.Pen.Width := 1;
  P.Canvas.RoundRect(0, 0, P.Width - 1, P.Height - 1, 8, 8);
end;

procedure TLosslessScalingTabHelper.MigrationAlertBtnClick(Sender: TObject);
begin
  ShowLsfgMigrationDialog(FForm, Self);
end;

procedure TLosslessScalingTabHelper.LsfgAssistantBtnClick(Sender: TObject);
begin
  ShowLsfgMigrationDialog(FForm, Self);
end;

procedure TLosslessScalingTabHelper.PopulateGpuList;
var
  SR: TSearchRec;
  DrmPath, VendorPath, DevicePath: string;
  VendorId, DeviceId, DevName, GlxModel: string;
  SL: TStringList;
  GpuCount: Integer;
begin
  FLsGpuComboBox.Items.Clear;
  FLsGpuComboBox.Items.Add('Auto (Primary Display GPU)');
  
  GlxModel := GetSysGPUModel;
  GpuCount := 0;
  
  SL := TStringList.Create;
  try
    if FindFirst('/sys/class/drm/card*', faAnyFile, SR) = 0 then
    begin
      repeat
        if (SR.Name <> '.') and (SR.Name <> '..') and (Pos('-', SR.Name) = 0) then
        begin
          DrmPath := '/sys/class/drm/' + SR.Name + '/device/';
          if DirectoryExists(DrmPath) then
          begin
            VendorPath := DrmPath + 'vendor';
            DevicePath := DrmPath + 'device';
            VendorId := '';
            DeviceId := '';
            
            if FileExists(VendorPath) then
            begin
              try
                SL.LoadFromFile(VendorPath);
                if SL.Count > 0 then VendorId := LowerCase(Trim(SL[0]));
              except end;
            end;
            
            if FileExists(DevicePath) then
            begin
              try
                SL.LoadFromFile(DevicePath);
                if SL.Count > 0 then DeviceId := LowerCase(Trim(SL[0]));
              except end;
            end;
            
            if VendorId <> '' then
            begin
              if (Pos('1002', VendorId) > 0) or (Pos('0x1002', VendorId) > 0) then
                DevName := 'AMD GPU'
              else if (Pos('10de', VendorId) > 0) or (Pos('0x10de', VendorId) > 0) then
                DevName := 'NVIDIA GPU'
              else if (Pos('8086', VendorId) > 0) or (Pos('0x8086', VendorId) > 0) then
                DevName := 'Intel GPU'
              else
                DevName := 'GPU (' + VendorId + ':' + DeviceId + ')';
              
              if (GpuCount = 0) and (GlxModel <> 'Unknown GPU') and (GlxModel <> '') then
                DevName := GlxModel;
                
              FLsGpuComboBox.Items.Add(Format('GPU %d: %s (%s)', [GpuCount, DevName, SR.Name]));
              Inc(GpuCount);
            end;
          end;
        end;
      until FindNext(SR) <> 0;
      FindClose(SR);
    end;
  finally
    SL.Free;
  end;
  
  if FLsGpuComboBox.Items.Count = 1 then
  begin
    if (GlxModel <> 'Unknown GPU') and (GlxModel <> '') then
      FLsGpuComboBox.Items.Add('GPU 0: ' + GlxModel)
    else
      FLsGpuComboBox.Items.Add('GPU 0: Default Vulkan Device');
  end;
  
  FLsGpuComboBox.ItemIndex := 0;
end;

procedure TLosslessScalingTabHelper.ApplyThemeStyles;
var
  SS, GbSS: WideString;
  IsDark: Boolean;
  TextColor, HintColor, AccentColor: TColor;
  BtnBg: TColor;
begin
  IsDark := (CurrentTheme = tmDark);
  if IsDark then
  begin
    TextColor   := clWhite;
    HintColor   := CLR_TEXT_MUTED;
    AccentColor := CLR_TEXT_ACCENT;
    BtnBg       := RGBToColor(38, 46, 72);
  end
  else
  begin
    TextColor   := LightTextColor;
    HintColor   := RGBToColor(100, 100, 110);
    AccentColor := RGBToColor(0, 120, 215);
    BtnBg       := RGBToColor(240, 240, 240);
  end;

  if Assigned(FLsScrollBox) then
  begin
    if IsDark then
      FLsScrollBox.Color := RGBToColor(22, 26, 40)
    else
      FLsScrollBox.Color := LightBackgroundColor;
  end;

  if Assigned(FLsBgPanel) then
  begin
    if IsDark then
      FLsBgPanel.Color := RGBToColor(22, 26, 40)
    else
      FLsBgPanel.Color := LightBackgroundColor;
    FLsBgPanel.OnPaint := @Tgoverlayform(FForm).PresetsWrapperPaint;
    FLsBgPanel.Invalidate;
  end;

  // Cards
  if Assigned(FLsMethodCard) then
    Tgoverlayform(FForm).UpdateGenericCardTheme(FLsMethodCard);
  if Assigned(FLsGpuCard) then
    Tgoverlayform(FForm).UpdateGenericCardTheme(FLsGpuCard);
  if Assigned(FLsStatusCard) then
    Tgoverlayform(FForm).UpdateGenericCardTheme(FLsStatusCard);
  if Assigned(FLsGeneralCard) and (FLsGeneralCard <> FLsStatusCard) then
    Tgoverlayform(FForm).UpdateGenericCardTheme(FLsGeneralCard);
  if Assigned(FLsFrameGenCard) then
    Tgoverlayform(FForm).UpdateGenericCardTheme(FLsFrameGenCard);
  if Assigned(FLsSpatialCard) then
    Tgoverlayform(FForm).UpdateGenericCardTheme(FLsSpatialCard);
  if Assigned(FLsMakoExtrasCard) then
    Tgoverlayform(FForm).UpdateGenericCardTheme(FLsMakoExtrasCard);
  if Assigned(FAfmfPerfCard) then
    Tgoverlayform(FForm).UpdateGenericCardTheme(FAfmfPerfCard);
  if Assigned(FAfmfPacingCard) then
    Tgoverlayform(FForm).UpdateGenericCardTheme(FAfmfPacingCard);
  if Assigned(FAfmfOptCard) then
    Tgoverlayform(FForm).UpdateGenericCardTheme(FAfmfOptCard);
  if Assigned(FAfmfDiagCard) then
    Tgoverlayform(FForm).UpdateGenericCardTheme(FAfmfDiagCard);

  if Assigned(FLsMethodCard) and FLsMethodCard.HandleAllocated then
  begin
    GbSS := '';
    QWidget_setStyleSheet(TQtWidget(FLsMethodCard.Handle).Widget, @GbSS);
  end;

  UpdateMethodImageOpacity;

  // QComboBoxes
  SS := WideString(GetComboBoxStyleSheet(IsDark));
  if Assigned(FLsFgModeComboBox) and FLsFgModeComboBox.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FLsFgModeComboBox.Handle).Widget, @SS);
  if Assigned(FLsFgModelComboBox) and FLsFgModelComboBox.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FLsFgModelComboBox.Handle).Widget, @SS);
  if Assigned(FLsMakoFgModeComboBox) and FLsMakoFgModeComboBox.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FLsMakoFgModeComboBox.Handle).Widget, @SS);
  if Assigned(FLsMakoHdrQualityComboBox) and FLsMakoHdrQualityComboBox.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FLsMakoHdrQualityComboBox.Handle).Widget, @SS);
  if Assigned(FLsMakoOverlayStyleComboBox) and FLsMakoOverlayStyleComboBox.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FLsMakoOverlayStyleComboBox.Handle).Widget, @SS);
  if Assigned(FLsMakoOverlayPosComboBox) and FLsMakoOverlayPosComboBox.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FLsMakoOverlayPosComboBox.Handle).Widget, @SS);
  if Assigned(FLsMakoOverlayBarPosComboBox) and FLsMakoOverlayBarPosComboBox.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FLsMakoOverlayBarPosComboBox.Handle).Widget, @SS);
  if Assigned(FLsMakoOverlaySizeComboBox) and FLsMakoOverlaySizeComboBox.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FLsMakoOverlaySizeComboBox.Handle).Widget, @SS);
  if Assigned(FLsAdaptiveMaxMultComboBox) and FLsAdaptiveMaxMultComboBox.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FLsAdaptiveMaxMultComboBox.Handle).Widget, @SS);
  if Assigned(FLsPacingComboBox) and FLsPacingComboBox.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FLsPacingComboBox.Handle).Widget, @SS);
  if Assigned(FLsGpuComboBox) and FLsGpuComboBox.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FLsGpuComboBox.Handle).Widget, @SS);
  if Assigned(FLsScalingMethodComboBox) and FLsScalingMethodComboBox.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FLsScalingMethodComboBox.Handle).Widget, @SS);
  if Assigned(FAfmfPerfModeComboBox) and FAfmfPerfModeComboBox.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FAfmfPerfModeComboBox.Handle).Widget, @SS);
  if Assigned(FAfmfSearchModeComboBox) and FAfmfSearchModeComboBox.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FAfmfSearchModeComboBox.Handle).Widget, @SS);
  if Assigned(FAfmfFastMotionComboBox) and FAfmfFastMotionComboBox.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FAfmfFastMotionComboBox.Handle).Widget, @SS);
  if Assigned(FAfmfMultiplierComboBox) and FAfmfMultiplierComboBox.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FAfmfMultiplierComboBox.Handle).Widget, @SS);
  if Assigned(FAfmfPresentModeComboBox) and FAfmfPresentModeComboBox.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FAfmfPresentModeComboBox.Handle).Widget, @SS);
  if Assigned(FAfmfLogComboBox) and FAfmfLogComboBox.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FAfmfLogComboBox.Handle).Widget, @SS);

  // Labels color update
  if Assigned(FLsFgModeTitleLbl) then FLsFgModeTitleLbl.Font.Color := TextColor;
  if Assigned(FLsFgModelTitleLbl) then FLsFgModelTitleLbl.Font.Color := TextColor;
  if Assigned(FLsMakoFgModeTitleLbl) then FLsMakoFgModeTitleLbl.Font.Color := TextColor;
  if Assigned(FLsMakoHdrQualityTitleLbl) then FLsMakoHdrQualityTitleLbl.Font.Color := TextColor;
  if Assigned(FLsMakoOverlayStyleTitleLbl) then FLsMakoOverlayStyleTitleLbl.Font.Color := TextColor;
  if Assigned(FLsMakoOverlayPosTitleLbl) then FLsMakoOverlayPosTitleLbl.Font.Color := TextColor;
  if Assigned(FLsMakoOverlaySizeTitleLbl) then FLsMakoOverlaySizeTitleLbl.Font.Color := TextColor;
  if Assigned(FLsMakoOverlayOpacityTitleLbl) then FLsMakoOverlayOpacityTitleLbl.Font.Color := TextColor;
  if Assigned(FLsMakoOverlayOpacityValueLabel) then FLsMakoOverlayOpacityValueLabel.Font.Color := AccentColor;
  if Assigned(FLsMultiplierTitleLbl) then FLsMultiplierTitleLbl.Font.Color := TextColor;
  if Assigned(FLsTargetFpsTitleLbl) then FLsTargetFpsTitleLbl.Font.Color := TextColor;
  if Assigned(FLsAdaptiveMaxMultTitleLbl) then FLsAdaptiveMaxMultTitleLbl.Font.Color := TextColor;
  if Assigned(FLsFlowScaleTitleLbl) then FLsFlowScaleTitleLbl.Font.Color := TextColor;
  if Assigned(FLsBaseFpsCapTitleLbl) then FLsBaseFpsCapTitleLbl.Font.Color := TextColor;
  if Assigned(FLsRefreshThresholdTitleLbl) then FLsRefreshThresholdTitleLbl.Font.Color := TextColor;
  if Assigned(FLsPacingTitleLbl) then FLsPacingTitleLbl.Font.Color := TextColor;
  if Assigned(FLsGpuTitleLbl) then FLsGpuTitleLbl.Font.Color := TextColor;
  if Assigned(FLsGpuHeadroomTitleLbl) then FLsGpuHeadroomTitleLbl.Font.Color := TextColor;
  if Assigned(FLsGpuHeadroomWarnLbl) then
  begin
    if IsDark then
      FLsGpuHeadroomWarnLbl.Font.Color := RGBToColor(245, 166, 35)
    else
      FLsGpuHeadroomWarnLbl.Font.Color := RGBToColor(180, 95, 0);
  end;
  if Assigned(FLsScalingMethodTitleLbl) then FLsScalingMethodTitleLbl.Font.Color := TextColor;
  if Assigned(FLsScalingFactorTitleLbl) then FLsScalingFactorTitleLbl.Font.Color := TextColor;
  if Assigned(FLsScalingSharpnessTitleLbl) then FLsScalingSharpnessTitleLbl.Font.Color := TextColor;
  if Assigned(FAfmfPerfModeTitleLbl) then FAfmfPerfModeTitleLbl.Font.Color := TextColor;
  if Assigned(FAfmfSearchModeTitleLbl) then FAfmfSearchModeTitleLbl.Font.Color := TextColor;
  if Assigned(FAfmfFastMotionTitleLbl) then FAfmfFastMotionTitleLbl.Font.Color := TextColor;
  if Assigned(FAfmfMultiplierTitleLbl) then FAfmfMultiplierTitleLbl.Font.Color := TextColor;
  if Assigned(FAfmfPresentModeTitleLbl) then FAfmfPresentModeTitleLbl.Font.Color := TextColor;
  if Assigned(FAfmfMinFpsTitleLbl) then FAfmfMinFpsTitleLbl.Font.Color := TextColor;
  if Assigned(FAfmfStaticSadTitleLbl) then FAfmfStaticSadTitleLbl.Font.Color := TextColor;
  if Assigned(FAfmfLogTitleLbl) then FAfmfLogTitleLbl.Font.Color := TextColor;

  if Assigned(FLsMultiplierValueLabel) then FLsMultiplierValueLabel.Font.Color := AccentColor;
  if Assigned(FLsTargetFpsValueLabel) then FLsTargetFpsValueLabel.Font.Color := AccentColor;
  if Assigned(FLsFlowScaleValueLabel) then FLsFlowScaleValueLabel.Font.Color := AccentColor;
  if Assigned(FLsBaseFpsCapValueLabel) then FLsBaseFpsCapValueLabel.Font.Color := AccentColor;
  if Assigned(FLsRefreshThresholdValueLabel) then FLsRefreshThresholdValueLabel.Font.Color := AccentColor;
  if Assigned(FLsScalingFactorValueLabel) then FLsScalingFactorValueLabel.Font.Color := AccentColor;
  if Assigned(FLsScalingSharpnessValueLabel) then FLsScalingSharpnessValueLabel.Font.Color := AccentColor;
  if Assigned(FAfmfMinFpsValueLabel) then FAfmfMinFpsValueLabel.Font.Color := AccentColor;
  if Assigned(FAfmfStaticSadValueLabel) then FAfmfStaticSadValueLabel.Font.Color := AccentColor;
  if Assigned(FLsMakoNoteLabel) then FLsMakoNoteLabel.Font.Color := HintColor;

  // Sliders (QSlider)
  if IsDark then
    SS := 'QSlider::groove:horizontal { height: 6px; background: rgb(38,46,72); border-radius: 3px; } ' +
          'QSlider::sub-page:horizontal { background: rgb(48,190,240); border-radius: 3px; } ' +
          'QSlider::handle:horizontal { background: rgb(220,225,240); border: 1px solid rgb(48,190,240); width: 14px; margin-top: -4px; margin-bottom: -4px; border-radius: 7px; } ' +
          'QSlider::handle:horizontal:hover { background: rgb(255,255,255); }'
  else
    SS := 'QSlider::groove:horizontal { height: 6px; background: rgb(220,220,220); border-radius: 3px; } ' +
          'QSlider::sub-page:horizontal { background: rgb(0,120,215); border-radius: 3px; } ' +
          'QSlider::handle:horizontal { background: rgb(255,255,255); border: 1px solid rgb(180,180,180); width: 14px; margin-top: -4px; margin-bottom: -4px; border-radius: 7px; }';

  if Assigned(FLsMultiplierTrackBar) and FLsMultiplierTrackBar.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FLsMultiplierTrackBar.Handle).Widget, @SS);
  if Assigned(FLsTargetFpsTrackBar) and FLsTargetFpsTrackBar.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FLsTargetFpsTrackBar.Handle).Widget, @SS);
  if Assigned(FLsFlowScaleTrackBar) and FLsFlowScaleTrackBar.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FLsFlowScaleTrackBar.Handle).Widget, @SS);
  if Assigned(FLsBaseFpsCapTrackBar) and FLsBaseFpsCapTrackBar.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FLsBaseFpsCapTrackBar.Handle).Widget, @SS);
  if Assigned(FLsRefreshThresholdTrackBar) and FLsRefreshThresholdTrackBar.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FLsRefreshThresholdTrackBar.Handle).Widget, @SS);
  if Assigned(FLsScalingFactorTrackBar) and FLsScalingFactorTrackBar.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FLsScalingFactorTrackBar.Handle).Widget, @SS);
  if Assigned(FLsScalingSharpnessTrackBar) and FLsScalingSharpnessTrackBar.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FLsScalingSharpnessTrackBar.Handle).Widget, @SS);
  if Assigned(FLsMakoOverlayOpacityTrackBar) and FLsMakoOverlayOpacityTrackBar.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FLsMakoOverlayOpacityTrackBar.Handle).Widget, @SS);

  // Action Buttons
  if Assigned(FLsBrowseDllBtn) and FLsBrowseDllBtn.HandleAllocated then
    StyleBitBtnTheme(FLsBrowseDllBtn, TextColor, BtnBg);
  if Assigned(FLsCheckUpdatesBtn) and FLsCheckUpdatesBtn.HandleAllocated then
    StyleBitBtnTheme(FLsCheckUpdatesBtn, TextColor, BtnBg);
  if Assigned(FLsInstallBtn) and FLsInstallBtn.HandleAllocated then
    StyleBitBtnTheme(FLsInstallBtn, TextColor, BtnBg);
  if Assigned(FLsLsfgAssistantBtn) and FLsLsfgAssistantBtn.HandleAllocated then
    StyleBitBtnTheme(FLsLsfgAssistantBtn, TextColor, BtnBg);
  if Assigned(FLsMakoOverlayConfigBtn) and FLsMakoOverlayConfigBtn.HandleAllocated then
    StyleBitBtnTheme(FLsMakoOverlayConfigBtn, TextColor, BtnBg);
  if Assigned(FLsMakoSpatialConfigBtn) and FLsMakoSpatialConfigBtn.HandleAllocated then
    StyleBitBtnTheme(FLsMakoSpatialConfigBtn, TextColor, BtnBg);
  if Assigned(FLsLsfgInstallBtn) and FLsLsfgInstallBtn.HandleAllocated then
    StyleBitBtnTheme(FLsLsfgInstallBtn, TextColor, BtnBg);
  if Assigned(FLsAfmfInstallBtn) and FLsAfmfInstallBtn.HandleAllocated then
    StyleBitBtnTheme(FLsAfmfInstallBtn, TextColor, BtnBg);
end;

procedure TLosslessScalingTabHelper.InitLosslessScalingTab;
var
  Tab: TTabSheet;
  IconPath: string;
  i: Integer;
  Dot: TShape;
  NLbl: TLabel;
begin
  Tab := Tgoverlayform(FForm).losslessScalingTabSheet;
  if not Assigned(Tab) then Exit;
  
  Tab.Color := RGBToColor(22, 26, 40);
  
  // ── ScrollBox ─────────────────────────────────────────────────────────────
  FLsScrollBox := TScrollBox.Create(FForm);
  FLsScrollBox.Parent := Tab;
  FLsScrollBox.Align := alClient;
  FLsScrollBox.AutoScroll := True;
  FLsScrollBox.BorderStyle := bsNone;
  FLsScrollBox.HorzScrollBar.Visible := False;
  FLsScrollBox.Color := RGBToColor(22, 26, 40);
  FLsScrollBox.ParentColor := False;
  FLsScrollBox.OnResize := @LsScrollBoxResize;
  ApplyModernScrollBarStylesheet(FLsScrollBox);
  
  // ── Background Panel ──────────────────────────────────────────────────────
  FLsBgPanel := TPanel.Create(FForm);
  FLsBgPanel.Parent := FLsScrollBox;
  FLsBgPanel.BevelOuter := bvNone;
  FLsBgPanel.Color := RGBToColor(22, 26, 40);
  FLsBgPanel.Caption := '';
  FLsBgPanel.OnPaint := @Tgoverlayform(FForm).PresetsWrapperPaint;
  FLsBgPanel.Left := 0;
  FLsBgPanel.Top := 0;
  FLsBgPanel.Width := FLsScrollBox.ClientWidth;
  FLsBgPanel.Height := 620;
  
  // ── Migration Alert Banner Card ──────────────────────────────────────────
  FLsMigrationAlertCard := TPanel.Create(FForm);
  FLsMigrationAlertCard.Parent := FLsBgPanel;
  FLsMigrationAlertCard.Caption := '';
  FLsMigrationAlertCard.BevelOuter := bvNone;
  FLsMigrationAlertCard.Color := RGBToColor(42, 28, 14);
  FLsMigrationAlertCard.Visible := False;
  FLsMigrationAlertCard.OnPaint := @MigrationAlertPaint;

  FLsMigrationAlertIconLbl := TLabel.Create(FLsMigrationAlertCard);
  FLsMigrationAlertIconLbl.Parent := FLsMigrationAlertCard;
  FLsMigrationAlertIconLbl.Caption := '⚠';
  FLsMigrationAlertIconLbl.Font.Size := 14;
  FLsMigrationAlertIconLbl.Font.Style := [fsBold];
  FLsMigrationAlertIconLbl.Font.Color := RGBToColor(245, 158, 11);
  FLsMigrationAlertIconLbl.AutoSize := True;

  FLsMigrationAlertTitleLbl := TLabel.Create(FLsMigrationAlertCard);
  FLsMigrationAlertTitleLbl.Parent := FLsMigrationAlertCard;
  FLsMigrationAlertTitleLbl.Caption := 'lsfg-vk 2.0 Migration Hazards Detected';
  FLsMigrationAlertTitleLbl.Font.Size := 9;
  FLsMigrationAlertTitleLbl.Font.Style := [fsBold];
  FLsMigrationAlertTitleLbl.Font.Color := clWhite;
  FLsMigrationAlertTitleLbl.AutoSize := True;

  FLsMigrationAlertDescLbl := TLabel.Create(FLsMigrationAlertCard);
  FLsMigrationAlertDescLbl.Parent := FLsMigrationAlertCard;
  FLsMigrationAlertDescLbl.Caption := 'Steam beta branch missing (lsfg-vk.dll) or legacy 1.x files found.';
  FLsMigrationAlertDescLbl.Font.Size := 8;
  FLsMigrationAlertDescLbl.Font.Color := RGBToColor(220, 205, 190);
  FLsMigrationAlertDescLbl.AutoSize := True;

  FLsMigrationAlertBtn := TBitBtn.Create(FLsMigrationAlertCard);
  FLsMigrationAlertBtn.Parent := FLsMigrationAlertCard;
  FLsMigrationAlertBtn.Caption := 'Migration Assistant';
  FLsMigrationAlertBtn.Cursor := crHandPoint;
  FLsMigrationAlertBtn.OnClick := @MigrationAlertBtnClick;
  StyleActionButton(FLsMigrationAlertBtn);

  // ── Card 0a: Method (Top Left 50%) ────────────────────────────────────────
  FLsMethodCard := TPanel.Create(FForm);
  FLsMethodCard.Parent := FLsBgPanel;
  FLsMethodCard.Caption := '';
  FLsMethodCard.OnPaint := @Tgoverlayform(FForm).SubCardPaint;
  FLsMethodTitleLbl := TLabel.Create(FLsMethodCard);
  FLsMethodTitleLbl.Parent := FLsMethodCard;
  FLsMethodTitleLbl.ShowAccelChar := False;
  StyleMainCard(FLsMethodCard, FLsMethodTitleLbl, 'Method');

  // Method header ON/OFF toggle
  FLsMethodToggle := TToggleSwitch.Create(FForm);
  FLsMethodToggle.Parent := FLsMethodCard;
  FLsMethodToggle.Size := tssNormal;
  FLsMethodToggle.Checked := False;
  FLsMethodToggle.Hint := 'Enable or disable Frame Interpolation';
  FLsMethodToggle.ShowHint := True;
  FLsMethodToggle.OnChange := @MethodHeaderToggleChange;

  // 3 selectable method cards (LSFG-VK, MAKO, AFMF)
  FLsMethodCards[0] := TPanel.Create(FForm);
  FLsMethodCards[0].Parent := FLsMethodCard;
  FLsMethodCards[0].BevelOuter := bvNone;
  FLsMethodCards[0].Caption := '';
  FLsMethodCards[0].Tag := 0;
  FLsMethodCards[0].Cursor := crHandPoint;
  FLsMethodCards[0].OnPaint := @MethodCardPaint;
  FLsMethodCards[0].OnClick := @MethodLsfgClick;
  FLsMethodCards[0].Hint := 'Open-source Vulkan layer for Lossless Scaling Frame Generation (LSFG) with wide game compatibility';
  FLsMethodCards[0].ShowHint := True;

  FLsMethodCards[1] := TPanel.Create(FForm);
  FLsMethodCards[1].Parent := FLsMethodCard;
  FLsMethodCards[1].BevelOuter := bvNone;
  FLsMethodCards[1].Caption := '';
  FLsMethodCards[1].Tag := 1;
  FLsMethodCards[1].Cursor := crHandPoint;
  FLsMethodCards[1].OnPaint := @MethodCardPaint;
  FLsMethodCards[1].OnClick := @MethodMakoClick;
  FLsMethodCards[1].Hint := 'High-performance frame generation and spatial upscaling engine with adaptive framerate modes';
  FLsMethodCards[1].ShowHint := True;

  FLsMethodCards[2] := TPanel.Create(FForm);
  FLsMethodCards[2].Parent := FLsMethodCard;
  FLsMethodCards[2].BevelOuter := bvNone;
  FLsMethodCards[2].Caption := '';
  FLsMethodCards[2].Tag := 2;
  FLsMethodCards[2].Cursor := crHandPoint;
  FLsMethodCards[2].OnPaint := @MethodCardPaint;
  FLsMethodCards[2].OnClick := @MethodAfmfClick;
  FLsMethodCards[2].Hint := 'AMD Fluid Motion Frames driver-level optical flow frame interpolation for Vulkan applications';
  FLsMethodCards[2].ShowHint := True;

  // Method Option 1: None (hidden compatibility radio)
  FLsNoneRadio := TRadioButton.Create(FForm);
  FLsNoneRadio.Parent := FLsMethodCard;
  FLsNoneRadio.Caption := '';
  FLsNoneRadio.Checked := False;
  FLsNoneRadio.Visible := False;
  FLsNoneRadio.OnClick := @MethodNoneClick;
  FLsNoneRadio.Hint := 'Disable frame generation and interpolation';
  FLsNoneRadio.ShowHint := True;
  StyleToggleControl(FLsNoneRadio);

  FLsNoneImage := TImage.Create(FForm);
  FLsNoneImage.Parent := FLsMethodCard;
  FLsNoneImage.Visible := False;
  FLsNoneImage.AntialiasingMode := amOn;
  FLsNoneImage.StretchInEnabled := True;
  FLsNoneImage.StretchOutEnabled := True;
  FLsNoneImage.Transparent := True;
  FLsNoneImage.Center := True;
  FLsNoneImage.Proportional := True;
  FLsNoneImage.Stretch := True;
  FLsNoneImage.Cursor := crHandPoint;
  FLsNoneImage.OnClick := @MethodNoneClick;
  FLsNoneImage.Hint := 'Disable frame generation and interpolation';
  FLsNoneImage.ShowHint := True;

  FLsNoneLbl := TLabel.Create(FForm);
  FLsNoneLbl.Parent := FLsMethodCard;
  FLsNoneLbl.Caption := 'None';
  FLsNoneLbl.Font.Style := [fsBold];
  FLsNoneLbl.Font.Size := 9;
  FLsNoneLbl.Cursor := crHandPoint;
  FLsNoneLbl.OnClick := @MethodNoneClick;
  FLsNoneLbl.Hint := 'Disable frame generation and interpolation';
  FLsNoneLbl.ShowHint := True;
  FLsNoneLbl.Visible := False;

  // Method Option 2: lsfg-vk
  FLsLsfgRadio := TRadioButton.Create(FForm);
  FLsLsfgRadio.Parent := FLsMethodCard;
  FLsLsfgRadio.Caption := '';
  FLsLsfgRadio.Checked := False;
  FLsLsfgRadio.Visible := False;
  FLsLsfgRadio.OnClick := @MethodLsfgClick;
  FLsLsfgRadio.Hint := 'Open-source Vulkan layer for Lossless Scaling Frame Generation (LSFG) with wide game compatibility';
  FLsLsfgRadio.ShowHint := True;
  StyleToggleControl(FLsLsfgRadio);

  FLsLsfgImage := TImage.Create(FForm);
  FLsLsfgImage.Parent := FLsMethodCards[0];
  FLsLsfgImage.AntialiasingMode := amOn;
  FLsLsfgImage.StretchInEnabled := True;
  FLsLsfgImage.StretchOutEnabled := True;
  FLsLsfgImage.Transparent := True;
  FLsLsfgImage.Center := True;
  FLsLsfgImage.Proportional := True;
  FLsLsfgImage.Stretch := True;
  FLsLsfgImage.Cursor := crHandPoint;
  FLsLsfgImage.OnClick := @MethodLsfgClick;
  FLsLsfgImage.Hint := 'Open-source Vulkan layer for Lossless Scaling Frame Generation (LSFG) with wide game compatibility';
  FLsLsfgImage.ShowHint := True;

  FLsLsfgLbl := TLabel.Create(FForm);
  FLsLsfgLbl.Parent := FLsMethodCard;
  FLsLsfgLbl.Caption := 'lsfg-vk';
  FLsLsfgLbl.Font.Style := [fsBold];
  FLsLsfgLbl.Font.Size := 9;
  FLsLsfgLbl.Alignment := taLeftJustify;
  FLsLsfgLbl.AutoSize := True;
  FLsLsfgLbl.Cursor := crHandPoint;
  FLsLsfgLbl.OnClick := @MethodLsfgClick;
  FLsLsfgLbl.Hint := 'Open-source Vulkan layer for Lossless Scaling Frame Generation (LSFG) with wide game compatibility';
  FLsLsfgLbl.ShowHint := True;
  FLsLsfgLbl.Visible := False;

  // Method Option 3: MAKO
  FLsMakoRadio := TRadioButton.Create(FForm);
  FLsMakoRadio.Parent := FLsMethodCard;
  FLsMakoRadio.Caption := '';
  FLsMakoRadio.Checked := False;
  FLsMakoRadio.Visible := False;
  FLsMakoRadio.OnClick := @MethodMakoClick;
  FLsMakoRadio.Hint := 'High-performance frame generation and spatial upscaling engine with adaptive framerate modes';
  FLsMakoRadio.ShowHint := True;
  StyleToggleControl(FLsMakoRadio);

  FLsMakoImage := TImage.Create(FForm);
  FLsMakoImage.Parent := FLsMethodCards[1];
  FLsMakoImage.AntialiasingMode := amOn;
  FLsMakoImage.StretchInEnabled := True;
  FLsMakoImage.StretchOutEnabled := True;
  FLsMakoImage.Transparent := True;
  FLsMakoImage.Center := True;
  FLsMakoImage.Proportional := True;
  FLsMakoImage.Stretch := True;
  FLsMakoImage.Cursor := crHandPoint;
  FLsMakoImage.OnClick := @MethodMakoClick;
  FLsMakoImage.Hint := 'High-performance frame generation and spatial upscaling engine with adaptive framerate modes';
  FLsMakoImage.ShowHint := True;

  FLsMakoLbl := TLabel.Create(FForm);
  FLsMakoLbl.Parent := FLsMethodCard;
  FLsMakoLbl.Caption := 'MAKO';
  FLsMakoLbl.Font.Style := [fsBold];
  FLsMakoLbl.Font.Size := 9;
  FLsMakoLbl.Alignment := taLeftJustify;
  FLsMakoLbl.AutoSize := True;
  FLsMakoLbl.Cursor := crHandPoint;
  FLsMakoLbl.OnClick := @MethodMakoClick;
  FLsMakoLbl.Hint := 'High-performance frame generation and spatial upscaling engine with adaptive framerate modes';
  FLsMakoLbl.ShowHint := True;
  FLsMakoLbl.Visible := False;

  // Method Option 4: AFMF
  FLsAfmfRadio := TRadioButton.Create(FForm);
  FLsAfmfRadio.Parent := FLsMethodCard;
  FLsAfmfRadio.Caption := '';
  FLsAfmfRadio.Checked := False;
  FLsAfmfRadio.Visible := False;
  FLsAfmfRadio.OnClick := @MethodAfmfClick;
  FLsAfmfRadio.Hint := 'AMD Fluid Motion Frames driver-level optical flow frame interpolation for Vulkan applications';
  FLsAfmfRadio.ShowHint := True;
  StyleToggleControl(FLsAfmfRadio);

  FLsAfmfImage := TImage.Create(FForm);
  FLsAfmfImage.Parent := FLsMethodCards[2];
  FLsAfmfImage.AntialiasingMode := amOn;
  FLsAfmfImage.StretchInEnabled := True;
  FLsAfmfImage.StretchOutEnabled := True;
  FLsAfmfImage.Transparent := True;
  FLsAfmfImage.Center := True;
  FLsAfmfImage.Proportional := True;
  FLsAfmfImage.Stretch := True;
  FLsAfmfImage.Cursor := crHandPoint;
  FLsAfmfImage.OnClick := @MethodAfmfClick;
  FLsAfmfImage.Hint := 'AMD Fluid Motion Frames driver-level optical flow frame interpolation for Vulkan applications';
  FLsAfmfImage.ShowHint := True;

  FLsAfmfLbl := TLabel.Create(FForm);
  FLsAfmfLbl.Parent := FLsMethodCard;
  FLsAfmfLbl.Caption := 'AFMF';
  FLsAfmfLbl.Font.Style := [fsBold];
  FLsAfmfLbl.Font.Size := 9;
  FLsAfmfLbl.Alignment := taLeftJustify;
  FLsAfmfLbl.AutoSize := True;
  FLsAfmfLbl.Cursor := crHandPoint;
  FLsAfmfLbl.OnClick := @MethodAfmfClick;
  FLsAfmfLbl.Hint := 'AMD Fluid Motion Frames driver-level optical flow frame interpolation for Vulkan applications';
  FLsAfmfLbl.ShowHint := True;
  FLsAfmfLbl.Visible := False;

  FNonePngLogo := TPortableNetworkGraphic.Create;
  FLsfgPngLogo := TPortableNetworkGraphic.Create;
  FMakoPngLogo := TPortableNetworkGraphic.Create;
  FAfmfPngLogo := TPortableNetworkGraphic.Create;

  IconPath := Tgoverlayform(FForm).GetAppBaseDir + 'assets/icons/upscaler_none.png';
  if not FileExists(IconPath) then IconPath := 'assets/icons/upscaler_none.png';
  if FileExists(IconPath) then FNonePngLogo.LoadFromFile(IconPath);

  IconPath := Tgoverlayform(FForm).GetAppBaseDir + 'assets/icons/method_lsfg.png';
  if not FileExists(IconPath) then IconPath := 'assets/icons/method_lsfg.png';
  if not FileExists(IconPath) then IconPath := Tgoverlayform(FForm).GetAppBaseDir + 'assets/icons/lossless_scaling.png';
  if not FileExists(IconPath) then IconPath := 'assets/icons/lossless_scaling.png';
  if FileExists(IconPath) then FLsfgPngLogo.LoadFromFile(IconPath);

  IconPath := Tgoverlayform(FForm).GetAppBaseDir + 'assets/icons/method_mako.png';
  if not FileExists(IconPath) then IconPath := 'assets/icons/method_mako.png';
  if not FileExists(IconPath) then IconPath := Tgoverlayform(FForm).GetAppBaseDir + 'assets/icons/mako_renderer.png';
  if not FileExists(IconPath) then IconPath := 'assets/icons/mako_renderer.png';
  if FileExists(IconPath) then FMakoPngLogo.LoadFromFile(IconPath);

  IconPath := Tgoverlayform(FForm).GetAppBaseDir + 'assets/icons/method_afmf.png';
  if not FileExists(IconPath) then IconPath := 'assets/icons/method_afmf.png';
  if FileExists(IconPath) then FAfmfPngLogo.LoadFromFile(IconPath);

  FNonePngDimmed := CreateDimmedPng(FNonePngLogo, 50);
  FLsfgPngDimmed := CreateDimmedPng(FLsfgPngLogo, 50);
  FMakoPngDimmed := CreateDimmedPng(FMakoPngLogo, 50);
  FAfmfPngDimmed := CreateDimmedPng(FAfmfPngLogo, 50);

  FLsLogoMetrics[0].ImgW := FLsfgPngLogo.Width;
  FLsLogoMetrics[0].ImgH := FLsfgPngLogo.Height;
  MeasurePngOpaqueSize(FLsfgPngLogo, FLsLogoMetrics[0].ContentW, FLsLogoMetrics[0].ContentH);

  FLsLogoMetrics[1].ImgW := FMakoPngLogo.Width;
  FLsLogoMetrics[1].ImgH := FMakoPngLogo.Height;
  MeasurePngOpaqueSize(FMakoPngLogo, FLsLogoMetrics[1].ContentW, FLsLogoMetrics[1].ContentH);

  FLsLogoMetrics[2].ImgW := FAfmfPngLogo.Width;
  FLsLogoMetrics[2].ImgH := FAfmfPngLogo.Height;
  MeasurePngOpaqueSize(FAfmfPngLogo, FLsLogoMetrics[2].ContentW, FLsLogoMetrics[2].ContentH);

  FLsNoneImage.Picture.Assign(FNonePngLogo);
  FLsLsfgImage.Picture.Assign(FLsfgPngLogo);
  FLsMakoImage.Picture.Assign(FMakoPngLogo);
  FLsAfmfImage.Picture.Assign(FAfmfPngLogo);
  UpdateMethodImageOpacity;

  FLsLogoImage := FLsLsfgImage;
  FLsMakoLogoImage := FLsMakoImage;

  // ── Card 0b: Target GPU Device (Deprecated standalone, kept allocated for compatibility) ──
  FLsGpuCard := TPanel.Create(FForm);
  FLsGpuCard.Parent := FLsBgPanel;
  FLsGpuCard.Caption := '';
  FLsGpuCard.Visible := False;

  // ── Card 1: Frame Generation ──────────────────────────────────────────────
  FLsFrameGenCard := TPanel.Create(FForm);
  FLsFrameGenCard.Parent := FLsBgPanel;
  FLsFrameGenCard.Caption := '';
  FLsFrameGenCard.OnPaint := @Tgoverlayform(FForm).SubCardPaint;
  FLsFgTitleLbl := TLabel.Create(FLsFrameGenCard);
  FLsFgTitleLbl.Parent := FLsFrameGenCard;
  FLsFgTitleLbl.ShowAccelChar := False;
  StyleMainCard(FLsFrameGenCard, FLsFgTitleLbl, 'Frame Generation');

  // Target GPU Device (integrated inside Frame Generation card)
  FLsGpuTitleLbl := TLabel.Create(FLsFrameGenCard);
  FLsGpuTitleLbl.Parent := FLsFrameGenCard;
  FLsGpuTitleLbl.Caption := 'Target GPU Device';
  FLsGpuTitleLbl.Hint := 'Target GPU device to use for frame generation and upscaling';
  FLsGpuTitleLbl.ShowHint := True;
  FLsGpuTitleLbl.ShowAccelChar := False;
  FLsGpuTitleLbl.Visible := False;
  StyleLabel(FLsGpuTitleLbl, lrControlLabel);

  FLsGpuComboBox := TComboBox.Create(FLsFrameGenCard);
  FLsGpuComboBox.Parent := FLsFrameGenCard;
  FLsGpuComboBox.Style := csDropDownList;
  FLsGpuComboBox.Hint := 'Target GPU device to use for frame generation and upscaling';
  FLsGpuComboBox.ShowHint := True;
  FLsGpuComboBox.OnChange := @ControlStateChange;
  FLsGpuComboBox.Visible := False;
  StyleInputControl(FLsGpuComboBox);
  PopulateGpuList;

  // FG Model (MAKO v5.5.0)
  FLsFgModelTitleLbl := TLabel.Create(FLsFrameGenCard);
  FLsFgModelTitleLbl.Parent := FLsFrameGenCard;
  FLsFgModelTitleLbl.Caption := 'FG Model';
  FLsFgModelTitleLbl.Hint := HINT_MAKO_FG_MODEL;
  FLsFgModelTitleLbl.ShowHint := True;
  FLsFgModelTitleLbl.ShowAccelChar := False;
  FLsFgModelTitleLbl.Visible := False;
  StyleLabel(FLsFgModelTitleLbl, lrControlLabel);

  FLsFgModelComboBox := TComboBox.Create(FLsFrameGenCard);
  FLsFgModelComboBox.Parent := FLsFrameGenCard;
  FLsFgModelComboBox.Style := csDropDownList;
  FLsFgModelComboBox.Items.Add('MAKO FG (Built-in)');
  FLsFgModelComboBox.Items.Add('LSFG 4.0 (DLL)');
  FLsFgModelComboBox.Items.Add('LSFG 3.1 Quality (DLL)');
  FLsFgModelComboBox.Items.Add('LSFG 3.1 Performance (DLL)');
  FLsFgModelComboBox.ItemIndex := 0;
  FLsFgModelComboBox.Hint := HINT_MAKO_FG_MODEL;
  FLsFgModelComboBox.ShowHint := True;
  FLsFgModelComboBox.OnChange := @FgModelChange;
  FLsFgModelComboBox.Visible := False;
  StyleInputControl(FLsFgModelComboBox);

  // MAKO FG Mode (MAKO v5.5.0)
  FLsMakoFgModeTitleLbl := TLabel.Create(FLsFrameGenCard);
  FLsMakoFgModeTitleLbl.Parent := FLsFrameGenCard;
  FLsMakoFgModeTitleLbl.Caption := 'MAKO FG Mode';
  FLsMakoFgModeTitleLbl.Hint := HINT_MAKO_FG_MODE;
  FLsMakoFgModeTitleLbl.ShowHint := True;
  FLsMakoFgModeTitleLbl.ShowAccelChar := False;
  FLsMakoFgModeTitleLbl.Visible := False;
  StyleLabel(FLsMakoFgModeTitleLbl, lrControlLabel);

  FLsMakoFgModeComboBox := TComboBox.Create(FLsFrameGenCard);
  FLsMakoFgModeComboBox.Parent := FLsFrameGenCard;
  FLsMakoFgModeComboBox.Style := csDropDownList;
  FLsMakoFgModeComboBox.Items.Add('Quality');
  FLsMakoFgModeComboBox.Items.Add('Balanced (Default)');
  FLsMakoFgModeComboBox.Items.Add('Performance');
  FLsMakoFgModeComboBox.Items.Add('Extra Performance');
  FLsMakoFgModeComboBox.ItemIndex := 1;
  FLsMakoFgModeComboBox.Hint := HINT_MAKO_FG_MODE;
  FLsMakoFgModeComboBox.ShowHint := True;
  FLsMakoFgModeComboBox.OnChange := @ControlStateChange;
  FLsMakoFgModeComboBox.Visible := False;
  StyleInputControl(FLsMakoFgModeComboBox);

  FLsDisabledNoticeLbl := TLabel.Create(FLsFrameGenCard);
  FLsDisabledNoticeLbl.Parent := FLsFrameGenCard;
  FLsDisabledNoticeLbl.Caption := 'Frame generation is disabled. Select an interpolation engine above (lsfg-vk or MAKO) to enable and configure settings.';
  FLsDisabledNoticeLbl.Font.Color := CLR_TEXT_MUTED;
  FLsDisabledNoticeLbl.Font.Size := 9;
  FLsDisabledNoticeLbl.Visible := False;

  // Mode Selection
  FLsFgModeTitleLbl := TLabel.Create(FLsFrameGenCard);
  FLsFgModeTitleLbl.Parent := FLsFrameGenCard;
  FLsFgModeTitleLbl.Caption := 'Frame Generation Mode';
  FLsFgModeTitleLbl.Hint := 'Choose between Fixed Multiplier (2x-5x) or Adaptive Frame Generation';
  FLsFgModeTitleLbl.ShowHint := True;
  FLsFgModeTitleLbl.Visible := False;
  StyleLabel(FLsFgModeTitleLbl, lrControlLabel);

  FLsFgModeComboBox := TComboBox.Create(FLsFrameGenCard);
  FLsFgModeComboBox.Parent := FLsFrameGenCard;
  FLsFgModeComboBox.Style := csDropDownList;
  FLsFgModeComboBox.Items.Add('Fixed Multiplier');
  FLsFgModeComboBox.Items.Add('Adaptive (Target FPS)');
  FLsFgModeComboBox.ItemIndex := 0;
  FLsFgModeComboBox.OnChange := @FgModeChange;
  FLsFgModeComboBox.Visible := False;
  StyleInputControl(FLsFgModeComboBox);
  
  // Fixed Multiplier Sliders
  FLsMultiplierTitleLbl := TLabel.Create(FLsFrameGenCard);
  FLsMultiplierTitleLbl.Parent := FLsFrameGenCard;
  FLsMultiplierTitleLbl.Caption := 'Multiplier';
  FLsMultiplierTitleLbl.Hint := 'Frame generation multiplier: 1x (disabled), 2x, 3x, 4x, 5x';
  FLsMultiplierTitleLbl.ShowHint := True;
  FLsMultiplierTitleLbl.Visible := False;
  StyleLabel(FLsMultiplierTitleLbl, lrControlLabel);
  
  FLsMultiplierTrackBar := TTrackBar.Create(FLsFrameGenCard);
  FLsMultiplierTrackBar.Parent := FLsFrameGenCard;
  FLsMultiplierTrackBar.Min := 1;
  FLsMultiplierTrackBar.Max := 5;
  FLsMultiplierTrackBar.Position := 1;
  FLsMultiplierTrackBar.TickStyle := tsNone;
  FLsMultiplierTrackBar.Hint := 'Frame generation multiplier: 1x (disabled), 2x, 3x, 4x, 5x';
  FLsMultiplierTrackBar.ShowHint := True;
  FLsMultiplierTrackBar.Visible := False;
  FLsMultiplierTrackBar.OnChange := @MultiplierChange;
  
  FLsMultiplierValueLabel := TLabel.Create(FLsFrameGenCard);
  FLsMultiplierValueLabel.Parent := FLsFrameGenCard;
  FLsMultiplierValueLabel.Caption := '1x (Disabled)';
  FLsMultiplierValueLabel.Font.Color := CLR_TEXT_ACCENT;
  FLsMultiplierValueLabel.Font.Style := [fsBold];
  FLsMultiplierValueLabel.Visible := False;

  // Adaptive Controls
  FLsTargetFpsTitleLbl := TLabel.Create(FLsFrameGenCard);
  FLsTargetFpsTitleLbl.Parent := FLsFrameGenCard;
  FLsTargetFpsTitleLbl.Caption := 'Target FPS';
  FLsTargetFpsTitleLbl.Hint := 'Dynamic multiplier targets this framerate based on input FPS (30 - 240 FPS)';
  FLsTargetFpsTitleLbl.ShowHint := True;
  FLsTargetFpsTitleLbl.Visible := False;
  StyleLabel(FLsTargetFpsTitleLbl, lrControlLabel);

  FLsTargetFpsTrackBar := TTrackBar.Create(FLsFrameGenCard);
  FLsTargetFpsTrackBar.Parent := FLsFrameGenCard;
  FLsTargetFpsTrackBar.Min := 30;
  FLsTargetFpsTrackBar.Max := 240;
  FLsTargetFpsTrackBar.Position := 90;
  FLsTargetFpsTrackBar.TickStyle := tsNone;
  FLsTargetFpsTrackBar.Hint := 'Dynamic multiplier targets this framerate based on input FPS';
  FLsTargetFpsTrackBar.ShowHint := True;
  FLsTargetFpsTrackBar.Visible := False;
  FLsTargetFpsTrackBar.OnChange := @TargetFpsChange;

  FLsTargetFpsValueLabel := TLabel.Create(FLsFrameGenCard);
  FLsTargetFpsValueLabel.Parent := FLsFrameGenCard;
  FLsTargetFpsValueLabel.Caption := '90 FPS';
  FLsTargetFpsValueLabel.Font.Color := CLR_TEXT_ACCENT;
  FLsTargetFpsValueLabel.Font.Style := [fsBold];
  FLsTargetFpsValueLabel.Visible := False;

  FLsAdaptiveMaxMultTitleLbl := TLabel.Create(FLsFrameGenCard);
  FLsAdaptiveMaxMultTitleLbl.Parent := FLsFrameGenCard;
  FLsAdaptiveMaxMultTitleLbl.Caption := 'Max Multiplier Ceiling';
  FLsAdaptiveMaxMultTitleLbl.Hint := 'Maximum multiplier allowed in adaptive mode';
  FLsAdaptiveMaxMultTitleLbl.ShowHint := True;
  FLsAdaptiveMaxMultTitleLbl.Visible := False;
  StyleLabel(FLsAdaptiveMaxMultTitleLbl, lrControlLabel);

  FLsAdaptiveMaxMultComboBox := TComboBox.Create(FLsFrameGenCard);
  FLsAdaptiveMaxMultComboBox.Parent := FLsFrameGenCard;
  FLsAdaptiveMaxMultComboBox.Style := csDropDownList;
  FLsAdaptiveMaxMultComboBox.Items.Add('2x Max');
  FLsAdaptiveMaxMultComboBox.Items.Add('3x Max (Balanced)');
  FLsAdaptiveMaxMultComboBox.Items.Add('4x Max');
  FLsAdaptiveMaxMultComboBox.Items.Add('5x Max');
  FLsAdaptiveMaxMultComboBox.ItemIndex := 1;
  FLsAdaptiveMaxMultComboBox.OnChange := @ControlStateChange;
  FLsAdaptiveMaxMultComboBox.Visible := False;
  StyleInputControl(FLsAdaptiveMaxMultComboBox);

  FLsSteady2xCapCheckBox := TCheckBox.Create(FLsFrameGenCard);
  FLsSteady2xCapCheckBox.Parent := FLsFrameGenCard;
  FLsSteady2xCapCheckBox.ParentColor := True;
  FLsSteady2xCapCheckBox.Caption := 'Steady 2x Base FPS Cap';
  FLsSteady2xCapCheckBox.Hint := 'Prevents multiplier churning between 1x and 2x by enforcing target/2 base cap';
  FLsSteady2xCapCheckBox.ShowHint := True;
  FLsSteady2xCapCheckBox.OnChange := @ControlStateChange;
  FLsSteady2xCapCheckBox.Visible := False;

  FLsSteady2xCapToggle := TToggleSwitch.Create(FForm);
  FLsSteady2xCapToggle.Parent := FLsFrameGenCard;
  FLsSteady2xCapToggle.LinkToCheckBox(FLsSteady2xCapCheckBox);
  FLsSteady2xCapToggle.Height := 20;
  FLsSteady2xCapToggle.Width := FLsSteady2xCapToggle.GetOptimalWidth;
  FLsSteady2xCapToggle.Visible := False;

  FLsSmoothCadenceCheckBox := TCheckBox.Create(FLsFrameGenCard);
  FLsSmoothCadenceCheckBox.Parent := FLsFrameGenCard;
  FLsSmoothCadenceCheckBox.ParentColor := True;
  FLsSmoothCadenceCheckBox.Caption := 'Smooth Cadence';
  FLsSmoothCadenceCheckBox.Hint := 'Smooth transitions during multiplier switching';
  FLsSmoothCadenceCheckBox.ShowHint := True;
  FLsSmoothCadenceCheckBox.OnChange := @ControlStateChange;
  FLsSmoothCadenceCheckBox.Visible := False;

  FLsSmoothCadenceToggle := TToggleSwitch.Create(FForm);
  FLsSmoothCadenceToggle.Parent := FLsFrameGenCard;
  FLsSmoothCadenceToggle.LinkToCheckBox(FLsSmoothCadenceCheckBox);
  FLsSmoothCadenceToggle.Height := 20;
  FLsSmoothCadenceToggle.Width := FLsSmoothCadenceToggle.GetOptimalWidth;
  FLsSmoothCadenceToggle.Visible := False;
  
  // Flow Scale
  FLsFlowScaleTitleLbl := TLabel.Create(FLsFrameGenCard);
  FLsFlowScaleTitleLbl.Parent := FLsFrameGenCard;
  FLsFlowScaleTitleLbl.Caption := 'Flow Scale';
  FLsFlowScaleTitleLbl.Hint := 'Motion estimation resolution scale (default 90% recommended by MAKO)';
  FLsFlowScaleTitleLbl.ShowHint := True;
  FLsFlowScaleTitleLbl.Visible := False;
  StyleLabel(FLsFlowScaleTitleLbl, lrControlLabel);
  
  FLsFlowScaleTrackBar := TTrackBar.Create(FLsFrameGenCard);
  FLsFlowScaleTrackBar.Parent := FLsFrameGenCard;
  FLsFlowScaleTrackBar.Min := 25;
  FLsFlowScaleTrackBar.Max := 100;
  FLsFlowScaleTrackBar.Position := 100;
  FLsFlowScaleTrackBar.TickStyle := tsNone;
  FLsFlowScaleTrackBar.Hint := 'Motion estimation resolution scale';
  FLsFlowScaleTrackBar.ShowHint := True;
  FLsFlowScaleTrackBar.Visible := False;
  FLsFlowScaleTrackBar.OnChange := @FlowScaleChange;
  
  FLsFlowScaleValueLabel := TLabel.Create(FLsFrameGenCard);
  FLsFlowScaleValueLabel.Parent := FLsFrameGenCard;
  FLsFlowScaleValueLabel.Caption := '100%';
  FLsFlowScaleValueLabel.Font.Color := CLR_TEXT_ACCENT;
  FLsFlowScaleValueLabel.Font.Style := [fsBold];
  FLsFlowScaleValueLabel.Visible := False;

  // Base FPS Cap
  FLsBaseFpsCapTitleLbl := TLabel.Create(FLsFrameGenCard);
  FLsBaseFpsCapTitleLbl.Parent := FLsFrameGenCard;
  FLsBaseFpsCapTitleLbl.Caption := 'Base FPS Cap';
  FLsBaseFpsCapTitleLbl.Hint := 'Limits the game''s native base framerate before interpolation to maintain steady pacing and GPU headroom (0 = Disabled / Uncapped)';
  FLsBaseFpsCapTitleLbl.ShowHint := True;
  FLsBaseFpsCapTitleLbl.Visible := False;
  StyleLabel(FLsBaseFpsCapTitleLbl, lrControlLabel);

  FLsBaseFpsCapTrackBar := TTrackBar.Create(FLsFrameGenCard);
  FLsBaseFpsCapTrackBar.Parent := FLsFrameGenCard;
  FLsBaseFpsCapTrackBar.Min := 0;
  FLsBaseFpsCapTrackBar.Max := 240;
  FLsBaseFpsCapTrackBar.Position := 0;
  FLsBaseFpsCapTrackBar.TickStyle := tsNone;
  FLsBaseFpsCapTrackBar.Hint := 'Limits the game''s native base framerate before interpolation to maintain steady pacing and GPU headroom (0 = Disabled / Uncapped)';
  FLsBaseFpsCapTrackBar.ShowHint := True;
  FLsBaseFpsCapTrackBar.Visible := False;
  FLsBaseFpsCapTrackBar.OnChange := @BaseFpsCapChange;

  FLsBaseFpsCapValueLabel := TLabel.Create(FLsFrameGenCard);
  FLsBaseFpsCapValueLabel.Parent := FLsFrameGenCard;
  FLsBaseFpsCapValueLabel.Caption := 'Disabled';
  FLsBaseFpsCapValueLabel.Font.Color := CLR_TEXT_ACCENT;
  FLsBaseFpsCapValueLabel.Font.Style := [fsBold];
  FLsBaseFpsCapValueLabel.Visible := False;

  // Refresh Threshold
  FLsRefreshThresholdTitleLbl := TLabel.Create(FLsFrameGenCard);
  FLsRefreshThresholdTitleLbl.Parent := FLsFrameGenCard;
  FLsRefreshThresholdTitleLbl.Caption := 'Refresh Threshold';
  FLsRefreshThresholdTitleLbl.Hint := 'Minimum display refresh rate (Hz) required to engage frame generation. Automatically bypasses frame generation if your monitor refresh rate is below this threshold (0 = Disabled / Always active)';
  FLsRefreshThresholdTitleLbl.ShowHint := True;
  FLsRefreshThresholdTitleLbl.Visible := False;
  StyleLabel(FLsRefreshThresholdTitleLbl, lrControlLabel);

  FLsRefreshThresholdTrackBar := TTrackBar.Create(FLsFrameGenCard);
  FLsRefreshThresholdTrackBar.Parent := FLsFrameGenCard;
  FLsRefreshThresholdTrackBar.Min := 0;
  FLsRefreshThresholdTrackBar.Max := 240;
  FLsRefreshThresholdTrackBar.Position := 0;
  FLsRefreshThresholdTrackBar.TickStyle := tsNone;
  FLsRefreshThresholdTrackBar.Hint := 'Minimum display refresh rate (Hz) required to engage frame generation. Automatically bypasses frame generation if your monitor refresh rate is below this threshold (0 = Disabled / Always active)';
  FLsRefreshThresholdTrackBar.ShowHint := True;
  FLsRefreshThresholdTrackBar.Visible := False;
  FLsRefreshThresholdTrackBar.OnChange := @RefreshThresholdChange;

  FLsRefreshThresholdValueLabel := TLabel.Create(FLsFrameGenCard);
  FLsRefreshThresholdValueLabel.Parent := FLsFrameGenCard;
  FLsRefreshThresholdValueLabel.Caption := 'Disabled';
  FLsRefreshThresholdValueLabel.Font.Color := CLR_TEXT_ACCENT;
  FLsRefreshThresholdValueLabel.Font.Style := [fsBold];
  FLsRefreshThresholdValueLabel.Visible := False;
  
  // Toggles
  FLsFgLiveCheckBox := TCheckBox.Create(FLsFrameGenCard);
  FLsFgLiveCheckBox.Parent := FLsFrameGenCard;
  FLsFgLiveCheckBox.ParentColor := True;
  FLsFgLiveCheckBox.Caption := 'Live FG Switch';
  FLsFgLiveCheckBox.Hint := 'Toggle frame generation runtime activation';
  FLsFgLiveCheckBox.ShowHint := True;
  FLsFgLiveCheckBox.OnChange := @ControlStateChange;
  FLsFgLiveCheckBox.Visible := False;

  FLsFgLiveToggle := TToggleSwitch.Create(FForm);
  FLsFgLiveToggle.Parent := FLsFrameGenCard;
  FLsFgLiveToggle.LinkToCheckBox(FLsFgLiveCheckBox);
  FLsFgLiveToggle.Height := 20;
  FLsFgLiveToggle.Width := FLsFgLiveToggle.GetOptimalWidth;
  FLsFgLiveToggle.Visible := False;

  FLsAllowFp16CheckBox := TCheckBox.Create(FLsFrameGenCard);
  FLsAllowFp16CheckBox.Parent := FLsFrameGenCard;
  FLsAllowFp16CheckBox.ParentColor := True;
  FLsAllowFp16CheckBox.Caption := 'FP16 Acceleration';
  FLsAllowFp16CheckBox.Hint := 'Uses 16-bit half-precision math for frame generation. Recommended ON for AMD GPUs (significant performance uplift), but recommended OFF for NVIDIA GPUs.';
  FLsAllowFp16CheckBox.ShowHint := True;
  FLsAllowFp16CheckBox.OnChange := @ControlStateChange;
  FLsAllowFp16CheckBox.Visible := False;

  FLsAllowFp16Toggle := TToggleSwitch.Create(FForm);
  FLsAllowFp16Toggle.Parent := FLsFrameGenCard;
  FLsAllowFp16Toggle.LinkToCheckBox(FLsAllowFp16CheckBox);
  FLsAllowFp16Toggle.Height := 20;
  FLsAllowFp16Toggle.Width := FLsAllowFp16Toggle.GetOptimalWidth;
  FLsAllowFp16Toggle.Visible := False;

  FLsPerfModeCheckBox := TCheckBox.Create(FLsFrameGenCard);
  FLsPerfModeCheckBox.Parent := FLsFrameGenCard;
  FLsPerfModeCheckBox.ParentColor := True;
  FLsPerfModeCheckBox.Caption := 'Performance Mode';
  FLsPerfModeCheckBox.Hint := 'Switches to the lighter LSFG neural network model, reducing GPU render time by 30-40% with minimal image quality loss. Recommended if the game is GPU-bound.';
  FLsPerfModeCheckBox.ShowHint := True;
  FLsPerfModeCheckBox.OnChange := @ControlStateChange;
  FLsPerfModeCheckBox.Visible := False;
  
  FLsPerfModeToggle := TToggleSwitch.Create(FForm);
  FLsPerfModeToggle.Parent := FLsFrameGenCard;
  FLsPerfModeToggle.LinkToCheckBox(FLsPerfModeCheckBox);
  FLsPerfModeToggle.Height := 20;
  FLsPerfModeToggle.Width  := FLsPerfModeToggle.GetOptimalWidth;
  FLsPerfModeToggle.Visible := False;

  FLsUltraPerfCheckBox := TCheckBox.Create(FLsFrameGenCard);
  FLsUltraPerfCheckBox.Parent := FLsFrameGenCard;
  FLsUltraPerfCheckBox.ParentColor := True;
  FLsUltraPerfCheckBox.Caption := 'Ultra Performance';
  FLsUltraPerfCheckBox.Hint := 'Aggressive Vulkan compute optimizations (downsamples optical flow vectors and skips high-precision passes). Maximizes FPS on low-end GPUs or handhelds, but may introduce visual artifacts.';
  FLsUltraPerfCheckBox.ShowHint := True;
  FLsUltraPerfCheckBox.OnChange := @ControlStateChange;
  FLsUltraPerfCheckBox.Visible := False;

  FLsUltraPerfToggle := TToggleSwitch.Create(FForm);
  FLsUltraPerfToggle.Parent := FLsFrameGenCard;
  FLsUltraPerfToggle.LinkToCheckBox(FLsUltraPerfCheckBox);
  FLsUltraPerfToggle.Height := 20;
  FLsUltraPerfToggle.Width := FLsUltraPerfToggle.GetOptimalWidth;
  FLsUltraPerfToggle.Visible := False;

  // Compatibility Toggles for Tests
  FLsHdrModeCheckBox := TCheckBox.Create(FLsFrameGenCard);
  FLsHdrModeCheckBox.Parent := FLsFrameGenCard;
  FLsHdrModeCheckBox.Caption := 'HDR Mode';
  FLsHdrModeCheckBox.Visible := False;
  FLsHdrModeToggle := TToggleSwitch.Create(FForm);
  FLsHdrModeToggle.Parent := FLsFrameGenCard;
  FLsHdrModeToggle.LinkToCheckBox(FLsHdrModeCheckBox);
  FLsHdrModeToggle.Visible := False;

  FLsNoFp16CheckBox := TCheckBox.Create(FLsFrameGenCard);
  FLsNoFp16CheckBox.Parent := FLsFrameGenCard;
  FLsNoFp16CheckBox.Caption := 'Disable FP16 / Half-Precision';
  FLsNoFp16CheckBox.Hint := 'Has a giant performance uplift on AMD GPUs.';
  FLsNoFp16CheckBox.OnChange := @ControlStateChange;
  FLsNoFp16CheckBox.Visible := False;
  FLsNoFp16Toggle := TToggleSwitch.Create(FForm);
  FLsNoFp16Toggle.Parent := FLsFrameGenCard;
  FLsNoFp16Toggle.LinkToCheckBox(FLsNoFp16CheckBox);
  FLsNoFp16Toggle.Visible := False;

  // Quirks for lsfg-vk 2.0
  FLsOverridePresentModeCheckBox := TCheckBox.Create(FLsFrameGenCard);
  FLsOverridePresentModeCheckBox.Parent := FLsFrameGenCard;
  FLsOverridePresentModeCheckBox.ParentColor := True;
  FLsOverridePresentModeCheckBox.Caption := 'Override Present Mode';
  FLsOverridePresentModeCheckBox.Hint := 'Forces the presentation engine to use the selected pacing mode. Recommended: On (upstream default).';
  FLsOverridePresentModeCheckBox.ShowHint := True;
  FLsOverridePresentModeCheckBox.Checked := True;
  FLsOverridePresentModeCheckBox.OnChange := @ControlStateChange;
  FLsOverridePresentModeCheckBox.Visible := False;

  FLsOverridePresentModeToggle := TToggleSwitch.Create(FForm);
  FLsOverridePresentModeToggle.Parent := FLsFrameGenCard;
  FLsOverridePresentModeToggle.LinkToCheckBox(FLsOverridePresentModeCheckBox);
  FLsOverridePresentModeToggle.Height := 20;
  FLsOverridePresentModeToggle.Width := FLsOverridePresentModeToggle.GetOptimalWidth;
  FLsOverridePresentModeToggle.Visible := False;

  FLsPreserveSwapchainCheckBox := TCheckBox.Create(FLsFrameGenCard);
  FLsPreserveSwapchainCheckBox.Parent := FLsFrameGenCard;
  FLsPreserveSwapchainCheckBox.ParentColor := True;
  FLsPreserveSwapchainCheckBox.Caption := 'Preserve Swapchain Count';
  FLsPreserveSwapchainCheckBox.Hint := 'Preserves the application swapchain image count. May resolve issues with games sensitive to swapchain resizing. Recommended: Off (upstream default).';
  FLsPreserveSwapchainCheckBox.ShowHint := True;
  FLsPreserveSwapchainCheckBox.Checked := False;
  FLsPreserveSwapchainCheckBox.OnChange := @ControlStateChange;
  FLsPreserveSwapchainCheckBox.Visible := False;

  FLsPreserveSwapchainToggle := TToggleSwitch.Create(FForm);
  FLsPreserveSwapchainToggle.Parent := FLsFrameGenCard;
  FLsPreserveSwapchainToggle.LinkToCheckBox(FLsPreserveSwapchainCheckBox);
  FLsPreserveSwapchainToggle.Height := 20;
  FLsPreserveSwapchainToggle.Width := FLsPreserveSwapchainToggle.GetOptimalWidth;
  FLsPreserveSwapchainToggle.Visible := False;

  // Dropdowns (Pacing)
  FLsPacingTitleLbl := TLabel.Create(FLsFrameGenCard);
  FLsPacingTitleLbl.Parent := FLsFrameGenCard;
  FLsPacingTitleLbl.Caption := 'Pacing Mode';
  FLsPacingTitleLbl.Hint := 'Frame pacing mode to use';
  FLsPacingTitleLbl.ShowHint := True;
  FLsPacingTitleLbl.Visible := False;
  StyleLabel(FLsPacingTitleLbl, lrControlLabel);
  
  FLsPacingComboBox := TComboBox.Create(FLsFrameGenCard);
  FLsPacingComboBox.Parent := FLsFrameGenCard;
  FLsPacingComboBox.Style := csDropDownList;
  FLsPacingComboBox.Items.Add('vsync (Default / Recommended)');
  FLsPacingComboBox.Items.Add('none (No Frame Pacing)');
  FLsPacingComboBox.ItemIndex := 0;
  FLsPacingComboBox.Hint := 'Frame pacing synchronization mode (vsync or none)';
  FLsPacingComboBox.ShowHint := True;
  FLsPacingComboBox.OnChange := @ControlStateChange;
  FLsPacingComboBox.Visible := False;
  StyleInputControl(FLsPacingComboBox);

  FLsGpuHeadroomTitleLbl := TLabel.Create(FLsFrameGenCard);
  FLsGpuHeadroomTitleLbl.Parent := FLsFrameGenCard;
  FLsGpuHeadroomTitleLbl.Caption := 'GPU Headroom';
  FLsGpuHeadroomTitleLbl.Hint := 'Reserves 5% to 20% GPU capacity to stabilize frame pacing and prevent 100% saturation spikes on AMD RADV devices.';
  FLsGpuHeadroomTitleLbl.ShowHint := True;
  FLsGpuHeadroomTitleLbl.Visible := False;
  StyleLabel(FLsGpuHeadroomTitleLbl, lrControlLabel);

  FLsGpuHeadroomComboBox := TComboBox.Create(FLsFrameGenCard);
  FLsGpuHeadroomComboBox.Parent := FLsFrameGenCard;
  FLsGpuHeadroomComboBox.Style := csDropDownList;
  FLsGpuHeadroomComboBox.Items.Add('Off (0%)');
  FLsGpuHeadroomComboBox.Items.Add('5%');
  FLsGpuHeadroomComboBox.Items.Add('10%');
  FLsGpuHeadroomComboBox.Items.Add('15%');
  FLsGpuHeadroomComboBox.Items.Add('20%');
  FLsGpuHeadroomComboBox.ItemIndex := 0;
  FLsGpuHeadroomComboBox.Hint := 'Reserves 5% to 20% GPU capacity to stabilize frame pacing and prevent 100% saturation spikes on AMD RADV devices.';
  FLsGpuHeadroomComboBox.ShowHint := True;
  FLsGpuHeadroomComboBox.OnChange := @ControlStateChange;
  FLsGpuHeadroomComboBox.Visible := False;
  StyleInputControl(FLsGpuHeadroomComboBox);

  FLsGpuHeadroomWarnLbl := TLabel.Create(FLsFrameGenCard);
  FLsGpuHeadroomWarnLbl.Parent := FLsFrameGenCard;
  FLsGpuHeadroomWarnLbl.Caption := 'Handheld/APU detected: GPU Headroom above 0% may cause freezes or instability on shared-memory APUs. Recommended: Off (0%).';
  FLsGpuHeadroomWarnLbl.WordWrap := True;
  FLsGpuHeadroomWarnLbl.AutoSize := False;
  FLsGpuHeadroomWarnLbl.Font.Name := UI_FONT_FAMILY;
  FLsGpuHeadroomWarnLbl.Font.Size := FONT_SZ_HINT;
  FLsGpuHeadroomWarnLbl.Font.Style := [fsBold];
  FLsGpuHeadroomWarnLbl.Visible := False;

  // ── Card 2: Spatial Scaling ───────────────────────────────────────────────
  FLsSpatialCard := TPanel.Create(FForm);
  FLsSpatialCard.Parent := FLsBgPanel;
  FLsSpatialCard.Caption := '';
  FLsSpatialCard.OnPaint := @Tgoverlayform(FForm).SubCardPaint;
  FLsSpatialTitleLbl := TLabel.Create(FLsSpatialCard);
  FLsSpatialTitleLbl.Parent := FLsSpatialCard;
  FLsSpatialTitleLbl.ShowAccelChar := False;
  StyleMainCard(FLsSpatialCard, FLsSpatialTitleLbl, 'Spatial Scaling');

  FLsScalingEnableCheckBox := TCheckBox.Create(FLsSpatialCard);
  FLsScalingEnableCheckBox.Parent := FLsSpatialCard;
  FLsScalingEnableCheckBox.ParentColor := True;
  FLsScalingEnableCheckBox.Caption := 'Enable Spatial Scaling';
  FLsScalingEnableCheckBox.Hint := 'Upscale the game resolution before frame generation';
  FLsScalingEnableCheckBox.ShowHint := True;
  FLsScalingEnableCheckBox.OnChange := @ControlStateChange;
  FLsScalingEnableCheckBox.Visible := False;

  FLsScalingEnableToggle := TToggleSwitch.Create(FForm);
  FLsScalingEnableToggle.Parent := FLsSpatialCard;
  FLsScalingEnableToggle.LinkToCheckBox(FLsScalingEnableCheckBox);
  FLsScalingEnableToggle.Height := 20;
  FLsScalingEnableToggle.Width := FLsScalingEnableToggle.GetOptimalWidth;
  FLsScalingEnableToggle.Visible := False;

  FLsScalingMethodTitleLbl := TLabel.Create(FLsSpatialCard);
  FLsScalingMethodTitleLbl.Parent := FLsSpatialCard;
  FLsScalingMethodTitleLbl.Caption := 'Scaling Method';
  FLsScalingMethodTitleLbl.Hint := 'Upscaling algorithm (LS1 requires Lossless.dll)';
  FLsScalingMethodTitleLbl.ShowHint := True;
  StyleLabel(FLsScalingMethodTitleLbl, lrControlLabel);

  FLsScalingMethodComboBox := TComboBox.Create(FLsSpatialCard);
  FLsScalingMethodComboBox.Parent := FLsSpatialCard;
  FLsScalingMethodComboBox.Style := csDropDownList;
  FLsScalingMethodComboBox.Items.Add('Disabled (No Upscaling)');
  FLsScalingMethodComboBox.Items.Add('LS1 Quality (AI)');
  FLsScalingMethodComboBox.Items.Add('LS1 Performance (AI)');
  FLsScalingMethodComboBox.Items.Add('MAKO Scaler (Fast)');
  FLsScalingMethodComboBox.Items.Add('Native (Pass-through)');
  FLsScalingMethodComboBox.ItemIndex := 0;
  FLsScalingMethodComboBox.OnChange := @ControlStateChange;
  StyleInputControl(FLsScalingMethodComboBox);

  FLsScalingFactorTitleLbl := TLabel.Create(FLsSpatialCard);
  FLsScalingFactorTitleLbl.Parent := FLsSpatialCard;
  FLsScalingFactorTitleLbl.Caption := 'Scaling Factor';
  FLsScalingFactorTitleLbl.Hint := 'Resolution scale factor: 1.00x to 2.00x';
  FLsScalingFactorTitleLbl.ShowHint := True;
  StyleLabel(FLsScalingFactorTitleLbl, lrControlLabel);

  FLsScalingFactorTrackBar := TTrackBar.Create(FLsSpatialCard);
  FLsScalingFactorTrackBar.Parent := FLsSpatialCard;
  FLsScalingFactorTrackBar.Min := 100;
  FLsScalingFactorTrackBar.Max := 200;
  FLsScalingFactorTrackBar.Position := 150;
  FLsScalingFactorTrackBar.TickStyle := tsNone;
  FLsScalingFactorTrackBar.Hint := 'Scale factor: 1.00x to 2.00x';
  FLsScalingFactorTrackBar.ShowHint := True;
  FLsScalingFactorTrackBar.OnChange := @ScalingFactorChange;

  FLsScalingFactorValueLabel := TLabel.Create(FLsSpatialCard);
  FLsScalingFactorValueLabel.Parent := FLsSpatialCard;
  FLsScalingFactorValueLabel.Caption := '1.50x';
  FLsScalingFactorValueLabel.Font.Color := CLR_TEXT_ACCENT;
  FLsScalingFactorValueLabel.Font.Style := [fsBold];

  FLsScalingSharpnessTitleLbl := TLabel.Create(FLsSpatialCard);
  FLsScalingSharpnessTitleLbl.Parent := FLsSpatialCard;
  FLsScalingSharpnessTitleLbl.Caption := 'Sharpness';
  FLsScalingSharpnessTitleLbl.Hint := 'Post-upscale sharpening amount (0.00 to 1.00)';
  FLsScalingSharpnessTitleLbl.ShowHint := True;
  StyleLabel(FLsScalingSharpnessTitleLbl, lrControlLabel);

  FLsScalingSharpnessTrackBar := TTrackBar.Create(FLsSpatialCard);
  FLsScalingSharpnessTrackBar.Parent := FLsSpatialCard;
  FLsScalingSharpnessTrackBar.Min := 0;
  FLsScalingSharpnessTrackBar.Max := 100;
  FLsScalingSharpnessTrackBar.Position := 80;
  FLsScalingSharpnessTrackBar.TickStyle := tsNone;
  FLsScalingSharpnessTrackBar.Hint := 'Sharpness amount';
  FLsScalingSharpnessTrackBar.ShowHint := True;
  FLsScalingSharpnessTrackBar.OnChange := @ScalingSharpnessChange;

  FLsScalingSharpnessValueLabel := TLabel.Create(FLsSpatialCard);
  FLsScalingSharpnessValueLabel.Parent := FLsSpatialCard;
  FLsScalingSharpnessValueLabel.Caption := '0.80';
  FLsScalingSharpnessValueLabel.Font.Color := CLR_TEXT_ACCENT;
  FLsScalingSharpnessValueLabel.Font.Style := [fsBold];

  FLsScalingSupersamplingCheckBox := TCheckBox.Create(FLsSpatialCard);
  FLsScalingSupersamplingCheckBox.Parent := FLsSpatialCard;
  FLsScalingSupersamplingCheckBox.ParentColor := True;
  FLsScalingSupersamplingCheckBox.Caption := 'Quality Supersampling';
  FLsScalingSupersamplingCheckBox.Hint := 'Enhance edge anti-aliasing during upscaling';
  FLsScalingSupersamplingCheckBox.ShowHint := True;
  FLsScalingSupersamplingCheckBox.OnChange := @ControlStateChange;
  FLsScalingSupersamplingCheckBox.Visible := False;

  FLsScalingSupersamplingToggle := TToggleSwitch.Create(FForm);
  FLsScalingSupersamplingToggle.Parent := FLsSpatialCard;
  FLsScalingSupersamplingToggle.LinkToCheckBox(FLsScalingSupersamplingCheckBox);
  FLsScalingSupersamplingToggle.Height := 20;
  FLsScalingSupersamplingToggle.Width := FLsScalingSupersamplingToggle.GetOptimalWidth;
  FLsScalingSupersamplingToggle.Visible := False;

  // ── Card 2B: MAKO Options (v5.5.0) ───────────────────────────────────────
  FLsMakoExtrasCard := TPanel.Create(FForm);
  FLsMakoExtrasCard.Parent := FLsBgPanel;
  FLsMakoExtrasCard.Caption := '';
  FLsMakoExtrasCard.OnPaint := @Tgoverlayform(FForm).SubCardPaint;
  FLsMakoExtrasCard.Visible := False;
  FLsMakoExtrasTitleLbl := TLabel.Create(FLsMakoExtrasCard);
  FLsMakoExtrasTitleLbl.Parent := FLsMakoExtrasCard;
  FLsMakoExtrasTitleLbl.ShowAccelChar := False;
  StyleMainCard(FLsMakoExtrasCard, FLsMakoExtrasTitleLbl, 'Options');

  FLsMakoProvisionedCheckBox := TCheckBox.Create(FLsMakoExtrasCard);
  FLsMakoProvisionedCheckBox.Parent := FLsMakoExtrasCard;
  FLsMakoProvisionedCheckBox.ParentColor := True;
  FLsMakoProvisionedCheckBox.Caption := 'Provision FG';
  FLsMakoProvisionedCheckBox.Hint := HINT_MAKO_FG_PROVISIONED;
  FLsMakoProvisionedCheckBox.ShowHint := True;
  FLsMakoProvisionedCheckBox.Checked := True;
  FLsMakoProvisionedCheckBox.OnChange := @ControlStateChange;
  FLsMakoProvisionedCheckBox.Visible := False;
  FLsMakoProvisionedToggle := TToggleSwitch.Create(FForm);
  FLsMakoProvisionedToggle.Parent := FLsMakoExtrasCard;
  FLsMakoProvisionedToggle.LinkToCheckBox(FLsMakoProvisionedCheckBox);
  FLsMakoProvisionedToggle.Height := 20;
  FLsMakoProvisionedToggle.Width := FLsMakoProvisionedToggle.GetOptimalWidth;

  FLsMakoHdrExposureCheckBox := TCheckBox.Create(FLsMakoExtrasCard);
  FLsMakoHdrExposureCheckBox.Parent := FLsMakoExtrasCard;
  FLsMakoHdrExposureCheckBox.ParentColor := True;
  FLsMakoHdrExposureCheckBox.Caption := 'HDR Exposure';
  FLsMakoHdrExposureCheckBox.Hint := HINT_MAKO_HDR_EXPOSURE;
  FLsMakoHdrExposureCheckBox.ShowHint := True;
  FLsMakoHdrExposureCheckBox.Checked := False;
  FLsMakoHdrExposureCheckBox.OnChange := @ControlStateChange;
  FLsMakoHdrExposureCheckBox.Visible := False;
  FLsMakoHdrExposureToggle := TToggleSwitch.Create(FForm);
  FLsMakoHdrExposureToggle.Parent := FLsMakoExtrasCard;
  FLsMakoHdrExposureToggle.LinkToCheckBox(FLsMakoHdrExposureCheckBox);
  FLsMakoHdrExposureToggle.Height := 20;
  FLsMakoHdrExposureToggle.Width := FLsMakoHdrExposureToggle.GetOptimalWidth;

  FLsMakoAntiLagCheckBox := TCheckBox.Create(FLsMakoExtrasCard);
  FLsMakoAntiLagCheckBox.Parent := FLsMakoExtrasCard;
  FLsMakoAntiLagCheckBox.ParentColor := True;
  FLsMakoAntiLagCheckBox.Caption := 'Anti-Lag';
  FLsMakoAntiLagCheckBox.Hint := HINT_MAKO_ANTI_LAG;
  FLsMakoAntiLagCheckBox.ShowHint := True;
  FLsMakoAntiLagCheckBox.Checked := False;
  FLsMakoAntiLagCheckBox.OnChange := @ControlStateChange;
  FLsMakoAntiLagCheckBox.Visible := False;
  FLsMakoAntiLagToggle := TToggleSwitch.Create(FForm);
  FLsMakoAntiLagToggle.Parent := FLsMakoExtrasCard;
  FLsMakoAntiLagToggle.LinkToCheckBox(FLsMakoAntiLagCheckBox);
  FLsMakoAntiLagToggle.Height := 20;
  FLsMakoAntiLagToggle.Width := FLsMakoAntiLagToggle.GetOptimalWidth;

  FLsMakoOverlayCheckBox := TCheckBox.Create(FLsMakoExtrasCard);
  FLsMakoOverlayCheckBox.Parent := FLsMakoExtrasCard;
  FLsMakoOverlayCheckBox.ParentColor := True;
  FLsMakoOverlayCheckBox.Caption := 'Overlay';
  FLsMakoOverlayCheckBox.Hint := HINT_MAKO_OVERLAY;
  FLsMakoOverlayCheckBox.ShowHint := True;
  FLsMakoOverlayCheckBox.Checked := False;
  FLsMakoOverlayCheckBox.OnChange := @MakoOverlayStyleChange;
  FLsMakoOverlayCheckBox.Visible := False;
  FLsMakoOverlayToggle := TToggleSwitch.Create(FForm);
  FLsMakoOverlayToggle.Parent := FLsMakoExtrasCard;
  FLsMakoOverlayToggle.LinkToCheckBox(FLsMakoOverlayCheckBox);
  FLsMakoOverlayToggle.Height := 20;
  FLsMakoOverlayToggle.Width := FLsMakoOverlayToggle.GetOptimalWidth;

  FLsMakoOverlayConfigBtn := TBitBtn.Create(FLsMakoExtrasCard);
  FLsMakoOverlayConfigBtn.Parent := FLsMakoExtrasCard;
  FLsMakoOverlayConfigBtn.Caption := '⚙';
  FLsMakoOverlayConfigBtn.Hint := 'Configure MAKO Overlay (style, position, size, opacity)';
  FLsMakoOverlayConfigBtn.ShowHint := True;
  FLsMakoOverlayConfigBtn.Cursor := crHandPoint;
  FLsMakoOverlayConfigBtn.OnClick := @MakoOverlayConfigBtnClick;
  FLsMakoOverlayConfigBtn.Enabled := False;
  StyleActionButton(FLsMakoOverlayConfigBtn);

  FLsMakoSpatialConfigBtn := TBitBtn.Create(FLsMakoExtrasCard);
  FLsMakoSpatialConfigBtn.Parent := FLsMakoExtrasCard;
  FLsMakoSpatialConfigBtn.Caption := '⚙ Spatial: Off';
  FLsMakoSpatialConfigBtn.Hint := 'Spatial Upscaling: Disabled — click to configure';
  FLsMakoSpatialConfigBtn.ShowHint := True;
  FLsMakoSpatialConfigBtn.Cursor := crHandPoint;
  FLsMakoSpatialConfigBtn.OnClick := @MakoSpatialConfigBtnClick;
  StyleActionButton(FLsMakoSpatialConfigBtn);

  FLsMakoMailboxCheckBox := TCheckBox.Create(FLsMakoExtrasCard);
  FLsMakoMailboxCheckBox.Parent := FLsMakoExtrasCard;
  FLsMakoMailboxCheckBox.ParentColor := True;
  FLsMakoMailboxCheckBox.Caption := 'Mailbox Compat';
  FLsMakoMailboxCheckBox.Hint := HINT_MAKO_MAILBOX_COMPAT;
  FLsMakoMailboxCheckBox.ShowHint := True;
  FLsMakoMailboxCheckBox.Checked := False;
  FLsMakoMailboxCheckBox.OnChange := @ControlStateChange;
  FLsMakoMailboxCheckBox.Visible := False;
  FLsMakoMailboxToggle := TToggleSwitch.Create(FForm);
  FLsMakoMailboxToggle.Parent := FLsMakoExtrasCard;
  FLsMakoMailboxToggle.LinkToCheckBox(FLsMakoMailboxCheckBox);
  FLsMakoMailboxToggle.Height := 20;
  FLsMakoMailboxToggle.Width := FLsMakoMailboxToggle.GetOptimalWidth;

  FLsMakoSwapchainCheckBox := TCheckBox.Create(FLsMakoExtrasCard);
  FLsMakoSwapchainCheckBox.Parent := FLsMakoExtrasCard;
  FLsMakoSwapchainCheckBox.ParentColor := True;
  FLsMakoSwapchainCheckBox.Caption := 'Swapchain Compat';
  FLsMakoSwapchainCheckBox.Hint := HINT_MAKO_SWAPCHAIN_COMPAT;
  FLsMakoSwapchainCheckBox.ShowHint := True;
  FLsMakoSwapchainCheckBox.Checked := False;
  FLsMakoSwapchainCheckBox.OnChange := @ControlStateChange;
  FLsMakoSwapchainCheckBox.Visible := False;
  FLsMakoSwapchainToggle := TToggleSwitch.Create(FForm);
  FLsMakoSwapchainToggle.Parent := FLsMakoExtrasCard;
  FLsMakoSwapchainToggle.LinkToCheckBox(FLsMakoSwapchainCheckBox);
  FLsMakoSwapchainToggle.Height := 20;
  FLsMakoSwapchainToggle.Width := FLsMakoSwapchainToggle.GetOptimalWidth;

  FLsMakoHdrQualityTitleLbl := TLabel.Create(FLsMakoExtrasCard);
  FLsMakoHdrQualityTitleLbl.Parent := FLsMakoExtrasCard;
  FLsMakoHdrQualityTitleLbl.Caption := 'HDR Quality';
  FLsMakoHdrQualityTitleLbl.Hint := HINT_MAKO_HDR_QUALITY;
  FLsMakoHdrQualityTitleLbl.ShowHint := True;
  StyleLabel(FLsMakoHdrQualityTitleLbl, lrControlLabel);

  FLsMakoHdrQualityComboBox := TComboBox.Create(FLsMakoExtrasCard);
  FLsMakoHdrQualityComboBox.Parent := FLsMakoExtrasCard;
  FLsMakoHdrQualityComboBox.Style := csDropDownList;
  FLsMakoHdrQualityComboBox.Items.Add('Performance');
  FLsMakoHdrQualityComboBox.Items.Add('Balanced');
  FLsMakoHdrQualityComboBox.Items.Add('Quality');
  FLsMakoHdrQualityComboBox.ItemIndex := 0;
  FLsMakoHdrQualityComboBox.Hint := HINT_MAKO_HDR_QUALITY;
  FLsMakoHdrQualityComboBox.ShowHint := True;
  FLsMakoHdrQualityComboBox.OnChange := @ControlStateChange;
  StyleInputControl(FLsMakoHdrQualityComboBox);

  FLsMakoOverlayStyleTitleLbl := TLabel.Create(FLsMakoExtrasCard);
  FLsMakoOverlayStyleTitleLbl.Parent := FLsMakoExtrasCard;
  FLsMakoOverlayStyleTitleLbl.Caption := 'Style';
  FLsMakoOverlayStyleTitleLbl.Hint := HINT_MAKO_OVERLAY_STYLE;
  FLsMakoOverlayStyleTitleLbl.ShowHint := True;
  StyleLabel(FLsMakoOverlayStyleTitleLbl, lrControlLabel);

  FLsMakoOverlayStyleComboBox := TComboBox.Create(FLsMakoExtrasCard);
  FLsMakoOverlayStyleComboBox.Parent := FLsMakoExtrasCard;
  FLsMakoOverlayStyleComboBox.Style := csDropDownList;
  FLsMakoOverlayStyleComboBox.Items.Add('Rectangle');
  FLsMakoOverlayStyleComboBox.Items.Add('Horizontal Bar');
  FLsMakoOverlayStyleComboBox.Items.Add('FPS Only');
  FLsMakoOverlayStyleComboBox.ItemIndex := 0;
  FLsMakoOverlayStyleComboBox.Hint := HINT_MAKO_OVERLAY_STYLE;
  FLsMakoOverlayStyleComboBox.ShowHint := True;
  FLsMakoOverlayStyleComboBox.OnChange := @MakoOverlayStyleChange;
  StyleInputControl(FLsMakoOverlayStyleComboBox);

  FLsMakoOverlayPosTitleLbl := TLabel.Create(FLsMakoExtrasCard);
  FLsMakoOverlayPosTitleLbl.Parent := FLsMakoExtrasCard;
  FLsMakoOverlayPosTitleLbl.Caption := 'Position';
  FLsMakoOverlayPosTitleLbl.Hint := HINT_MAKO_OVERLAY_POS;
  FLsMakoOverlayPosTitleLbl.ShowHint := True;
  StyleLabel(FLsMakoOverlayPosTitleLbl, lrControlLabel);

  FLsMakoOverlayPosComboBox := TComboBox.Create(FLsMakoExtrasCard);
  FLsMakoOverlayPosComboBox.Parent := FLsMakoExtrasCard;
  FLsMakoOverlayPosComboBox.Style := csDropDownList;
  FLsMakoOverlayPosComboBox.Items.Add('top-left');
  FLsMakoOverlayPosComboBox.Items.Add('top-center');
  FLsMakoOverlayPosComboBox.Items.Add('top-right');
  FLsMakoOverlayPosComboBox.Items.Add('center');
  FLsMakoOverlayPosComboBox.Items.Add('bottom-left');
  FLsMakoOverlayPosComboBox.Items.Add('bottom-center');
  FLsMakoOverlayPosComboBox.Items.Add('bottom-right');
  FLsMakoOverlayPosComboBox.ItemIndex := 0;
  FLsMakoOverlayPosComboBox.Hint := HINT_MAKO_OVERLAY_POS;
  FLsMakoOverlayPosComboBox.ShowHint := True;
  FLsMakoOverlayPosComboBox.OnChange := @ControlStateChange;
  StyleInputControl(FLsMakoOverlayPosComboBox);

  FLsMakoOverlayBarPosComboBox := TComboBox.Create(FLsMakoExtrasCard);
  FLsMakoOverlayBarPosComboBox.Parent := FLsMakoExtrasCard;
  FLsMakoOverlayBarPosComboBox.Style := csDropDownList;
  FLsMakoOverlayBarPosComboBox.Items.Add('top');
  FLsMakoOverlayBarPosComboBox.Items.Add('bottom');
  FLsMakoOverlayBarPosComboBox.ItemIndex := 0;
  FLsMakoOverlayBarPosComboBox.Hint := HINT_MAKO_OVERLAY_POS;
  FLsMakoOverlayBarPosComboBox.ShowHint := True;
  FLsMakoOverlayBarPosComboBox.OnChange := @ControlStateChange;
  FLsMakoOverlayBarPosComboBox.Visible := False;
  StyleInputControl(FLsMakoOverlayBarPosComboBox);

  FLsMakoOverlaySizeTitleLbl := TLabel.Create(FLsMakoExtrasCard);
  FLsMakoOverlaySizeTitleLbl.Parent := FLsMakoExtrasCard;
  FLsMakoOverlaySizeTitleLbl.Caption := 'Size';
  FLsMakoOverlaySizeTitleLbl.Hint := HINT_MAKO_OVERLAY_SIZE;
  FLsMakoOverlaySizeTitleLbl.ShowHint := True;
  StyleLabel(FLsMakoOverlaySizeTitleLbl, lrControlLabel);

  FLsMakoOverlaySizeComboBox := TComboBox.Create(FLsMakoExtrasCard);
  FLsMakoOverlaySizeComboBox.Parent := FLsMakoExtrasCard;
  FLsMakoOverlaySizeComboBox.Style := csDropDownList;
  FLsMakoOverlaySizeComboBox.Items.Add('Small');
  FLsMakoOverlaySizeComboBox.Items.Add('Medium');
  FLsMakoOverlaySizeComboBox.Items.Add('Large');
  FLsMakoOverlaySizeComboBox.ItemIndex := 1;
  FLsMakoOverlaySizeComboBox.Hint := HINT_MAKO_OVERLAY_SIZE;
  FLsMakoOverlaySizeComboBox.ShowHint := True;
  FLsMakoOverlaySizeComboBox.OnChange := @ControlStateChange;
  StyleInputControl(FLsMakoOverlaySizeComboBox);

  FLsMakoOverlayOpacityTitleLbl := TLabel.Create(FLsMakoExtrasCard);
  FLsMakoOverlayOpacityTitleLbl.Parent := FLsMakoExtrasCard;
  FLsMakoOverlayOpacityTitleLbl.Caption := 'Opacity';
  FLsMakoOverlayOpacityTitleLbl.Hint := HINT_MAKO_OVERLAY_OPACITY;
  FLsMakoOverlayOpacityTitleLbl.ShowHint := True;
  StyleLabel(FLsMakoOverlayOpacityTitleLbl, lrControlLabel);

  FLsMakoOverlayOpacityTrackBar := TTrackBar.Create(FLsMakoExtrasCard);
  FLsMakoOverlayOpacityTrackBar.Parent := FLsMakoExtrasCard;
  FLsMakoOverlayOpacityTrackBar.Min := 10;
  FLsMakoOverlayOpacityTrackBar.Max := 100;
  FLsMakoOverlayOpacityTrackBar.Position := 100;
  FLsMakoOverlayOpacityTrackBar.TickStyle := tsNone;
  FLsMakoOverlayOpacityTrackBar.Hint := HINT_MAKO_OVERLAY_OPACITY;
  FLsMakoOverlayOpacityTrackBar.ShowHint := True;
  FLsMakoOverlayOpacityTrackBar.OnChange := @MakoOverlayOpacityChange;

  FLsMakoOverlayOpacityValueLabel := TLabel.Create(FLsMakoExtrasCard);
  FLsMakoOverlayOpacityValueLabel.Parent := FLsMakoExtrasCard;
  FLsMakoOverlayOpacityValueLabel.Caption := '100%';
  FLsMakoOverlayOpacityValueLabel.Font.Color := CLR_TEXT_ACCENT;
  FLsMakoOverlayOpacityValueLabel.Font.Style := [fsBold];

  // Overlay controls moved to TMakoOverlayDialog; keep hidden as backing state
  FLsMakoOverlayStyleTitleLbl.Visible := False;
  FLsMakoOverlayStyleComboBox.Visible := False;
  FLsMakoOverlayPosTitleLbl.Visible := False;
  FLsMakoOverlayPosComboBox.Visible := False;
  FLsMakoOverlayBarPosComboBox.Visible := False;
  FLsMakoOverlaySizeTitleLbl.Visible := False;
  FLsMakoOverlaySizeComboBox.Visible := False;
  FLsMakoOverlayOpacityTitleLbl.Visible := False;
  FLsMakoOverlayOpacityTrackBar.Visible := False;
  FLsMakoOverlayOpacityValueLabel.Visible := False;

  // ── AFMF Card 1: Performance & Search Mode ────────────────────────────────
  FAfmfPerfCard := TPanel.Create(FForm);
  FAfmfPerfCard.Parent := FLsBgPanel;
  FAfmfPerfCard.Caption := '';
  FAfmfPerfCard.OnPaint := @Tgoverlayform(FForm).SubCardPaint;
  FAfmfPerfCard.Visible := False;
  FAfmfPerfCard.Color := DARK_CARD_BG;
  FAfmfPerfTitleLbl := TLabel.Create(FAfmfPerfCard);
  FAfmfPerfTitleLbl.Parent := FAfmfPerfCard;
  FAfmfPerfTitleLbl.ShowAccelChar := False;
  StyleMainCard(FAfmfPerfCard, FAfmfPerfTitleLbl, 'Performance & Motion');

  FAfmfPerfModeTitleLbl := TLabel.Create(FAfmfPerfCard);
  FAfmfPerfModeTitleLbl.Parent := FAfmfPerfCard;
  FAfmfPerfModeTitleLbl.Caption := 'Performance Mode';
  FAfmfPerfModeTitleLbl.Hint := 'Toggles optical flow performance and quality balance (AFMF_PERFORMANCE_MODE)';
  FAfmfPerfModeTitleLbl.ShowHint := True;
  StyleLabel(FAfmfPerfModeTitleLbl, lrControlLabel);

  FAfmfPerfModeComboBox := TComboBox.Create(FAfmfPerfCard);
  FAfmfPerfModeComboBox.Parent := FAfmfPerfCard;
  FAfmfPerfModeComboBox.Style := csDropDownList;
  FAfmfPerfModeComboBox.Items.Add('Auto (Recommended)');
  FAfmfPerfModeComboBox.Items.Add('Quality');
  FAfmfPerfModeComboBox.Items.Add('Performance');
  FAfmfPerfModeComboBox.ItemIndex := 0;
  FAfmfPerfModeComboBox.Hint := 'Optical flow trade-off between speed and visual fidelity';
  FAfmfPerfModeComboBox.ShowHint := True;
  FAfmfPerfModeComboBox.OnChange := @AfmfControlChange;
  StyleInputControl(FAfmfPerfModeComboBox);

  FAfmfSearchModeTitleLbl := TLabel.Create(FAfmfPerfCard);
  FAfmfSearchModeTitleLbl.Parent := FAfmfPerfCard;
  FAfmfSearchModeTitleLbl.Caption := 'Search Mode';
  FAfmfSearchModeTitleLbl.Hint := 'Search radius for motion vectors (AFMF_SEARCH_MODE)';
  FAfmfSearchModeTitleLbl.ShowHint := True;
  StyleLabel(FAfmfSearchModeTitleLbl, lrControlLabel);

  FAfmfSearchModeComboBox := TComboBox.Create(FAfmfPerfCard);
  FAfmfSearchModeComboBox.Parent := FAfmfPerfCard;
  FAfmfSearchModeComboBox.Style := csDropDownList;
  FAfmfSearchModeComboBox.Items.Add('Auto (Default)');
  FAfmfSearchModeComboBox.Items.Add('Standard');
  FAfmfSearchModeComboBox.Items.Add('High');
  FAfmfSearchModeComboBox.ItemIndex := 0;
  FAfmfSearchModeComboBox.Hint := 'Motion vector search radius';
  FAfmfSearchModeComboBox.ShowHint := True;
  FAfmfSearchModeComboBox.OnChange := @AfmfControlChange;
  StyleInputControl(FAfmfSearchModeComboBox);

  FAfmfFastMotionTitleLbl := TLabel.Create(FAfmfPerfCard);
  FAfmfFastMotionTitleLbl.Parent := FAfmfPerfCard;
  FAfmfFastMotionTitleLbl.Caption := 'Fast Motion Fallback';
  FAfmfFastMotionTitleLbl.Hint := 'Behavior during fast camera pans (AFMF_FAST_MOTION_RESPONSE)';
  FAfmfFastMotionTitleLbl.ShowHint := True;
  StyleLabel(FAfmfFastMotionTitleLbl, lrControlLabel);

  FAfmfFastMotionComboBox := TComboBox.Create(FAfmfPerfCard);
  FAfmfFastMotionComboBox.Parent := FAfmfPerfCard;
  FAfmfFastMotionComboBox.Style := csDropDownList;
  FAfmfFastMotionComboBox.Items.Add('Blend (Smoother)');
  FAfmfFastMotionComboBox.Items.Add('Repeat (Crisper)');
  FAfmfFastMotionComboBox.ItemIndex := 0;
  FAfmfFastMotionComboBox.Hint := 'Fallback strategy when motion is too rapid for vector calculation';
  FAfmfFastMotionComboBox.ShowHint := True;
  FAfmfFastMotionComboBox.OnChange := @AfmfControlChange;
  StyleInputControl(FAfmfFastMotionComboBox);

  // ── AFMF Card 2: Cadence & Pacing ─────────────────────────────────────────
  FAfmfPacingCard := TPanel.Create(FForm);
  FAfmfPacingCard.Parent := FLsBgPanel;
  FAfmfPacingCard.Caption := '';
  FAfmfPacingCard.OnPaint := @Tgoverlayform(FForm).SubCardPaint;
  FAfmfPacingCard.Visible := False;
  FAfmfPacingCard.Color := DARK_CARD_BG;
  FAfmfPacingTitleLbl := TLabel.Create(FAfmfPacingCard);
  FAfmfPacingTitleLbl.Parent := FAfmfPacingCard;
  FAfmfPacingTitleLbl.ShowAccelChar := False;
  StyleMainCard(FAfmfPacingCard, FAfmfPacingTitleLbl, 'Cadence & Pacing');

  FAfmfPacingCheckBox := TCheckBox.Create(FAfmfPacingCard);
  FAfmfPacingCheckBox.Parent := FAfmfPacingCard;
  FAfmfPacingCheckBox.ParentColor := True;
  FAfmfPacingCheckBox.Caption := 'Frame Pacing';
  FAfmfPacingCheckBox.Hint := 'Smooths frame presentation timing (AFMF_PACING)';
  FAfmfPacingCheckBox.ShowHint := True;
  FAfmfPacingCheckBox.Checked := True;
  FAfmfPacingCheckBox.OnChange := @AfmfControlChange;
  FAfmfPacingCheckBox.Visible := False;

  FAfmfPacingToggle := TToggleSwitch.Create(FForm);
  FAfmfPacingToggle.Parent := FAfmfPacingCard;
  FAfmfPacingToggle.LinkToCheckBox(FAfmfPacingCheckBox);
  FAfmfPacingToggle.ParentColor := True;
  FAfmfPacingToggle.Color := DARK_CARD_BG;
  FAfmfPacingToggle.Height := 20;
  FAfmfPacingToggle.Width := FAfmfPacingToggle.GetOptimalWidth;

  FAfmfGovernorCheckBox := TCheckBox.Create(FAfmfPacingCard);
  FAfmfGovernorCheckBox.Parent := FAfmfPacingCard;
  FAfmfGovernorCheckBox.ParentColor := True;
  FAfmfGovernorCheckBox.Caption := 'GPU Governor';
  FAfmfGovernorCheckBox.Hint := 'Allows GPU clock governor to throttle for power efficiency (AFMF_GOVERNOR)';
  FAfmfGovernorCheckBox.ShowHint := True;
  FAfmfGovernorCheckBox.Checked := False;
  FAfmfGovernorCheckBox.OnChange := @AfmfControlChange;
  FAfmfGovernorCheckBox.Visible := False;

  FAfmfGovernorToggle := TToggleSwitch.Create(FForm);
  FAfmfGovernorToggle.Parent := FAfmfPacingCard;
  FAfmfGovernorToggle.LinkToCheckBox(FAfmfGovernorCheckBox);
  FAfmfGovernorToggle.ParentColor := True;
  FAfmfGovernorToggle.Color := DARK_CARD_BG;
  FAfmfGovernorToggle.Height := 20;
  FAfmfGovernorToggle.Width := FAfmfGovernorToggle.GetOptimalWidth;

  FAfmfMultiplierTitleLbl := TLabel.Create(FAfmfPacingCard);
  FAfmfMultiplierTitleLbl.Parent := FAfmfPacingCard;
  FAfmfMultiplierTitleLbl.Caption := 'Frame Multiplier';
  FAfmfMultiplierTitleLbl.Hint := HINT_AFMF_MULTIPLIER;
  FAfmfMultiplierTitleLbl.ShowHint := True;
  StyleLabel(FAfmfMultiplierTitleLbl, lrControlLabel);

  FAfmfMultiplierComboBox := TComboBox.Create(FAfmfPacingCard);
  FAfmfMultiplierComboBox.Parent := FAfmfPacingCard;
  FAfmfMultiplierComboBox.Style := csDropDownList;
  FAfmfMultiplierComboBox.Items.Add('2x (Default)');
  FAfmfMultiplierComboBox.Items.Add('3x');
  FAfmfMultiplierComboBox.Items.Add('4x');
  FAfmfMultiplierComboBox.ItemIndex := 0;
  FAfmfMultiplierComboBox.Hint := HINT_AFMF_MULTIPLIER;
  FAfmfMultiplierComboBox.ShowHint := True;
  FAfmfMultiplierComboBox.OnChange := @AfmfControlChange;
  StyleInputControl(FAfmfMultiplierComboBox);

  FAfmfPresentModeTitleLbl := TLabel.Create(FAfmfPacingCard);
  FAfmfPresentModeTitleLbl.Parent := FAfmfPacingCard;
  FAfmfPresentModeTitleLbl.Caption := 'Present Mode';
  FAfmfPresentModeTitleLbl.Hint := 'Swapchain presentation mode (AFMF_PRESENT_MODE)';
  FAfmfPresentModeTitleLbl.ShowHint := True;
  StyleLabel(FAfmfPresentModeTitleLbl, lrControlLabel);

  FAfmfPresentModeComboBox := TComboBox.Create(FAfmfPacingCard);
  FAfmfPresentModeComboBox.Parent := FAfmfPacingCard;
  FAfmfPresentModeComboBox.Style := csDropDownList;
  FAfmfPresentModeComboBox.Items.Add('Auto (Recommended)');
  FAfmfPresentModeComboBox.Items.Add('Keep Swapchain Mode');
  FAfmfPresentModeComboBox.ItemIndex := 0;
  FAfmfPresentModeComboBox.Hint := 'Controls whether presentation mode is automatically adjusted';
  FAfmfPresentModeComboBox.ShowHint := True;
  FAfmfPresentModeComboBox.OnChange := @AfmfControlChange;
  StyleInputControl(FAfmfPresentModeComboBox);

  FAfmfMinFpsTitleLbl := TLabel.Create(FAfmfPacingCard);
  FAfmfMinFpsTitleLbl.Parent := FAfmfPacingCard;
  FAfmfMinFpsTitleLbl.Caption := 'Minimum FPS Floor';
  FAfmfMinFpsTitleLbl.Hint := 'Bypasses frame interpolation if game FPS drops below this floor (AFMF_MIN_FPS)';
  FAfmfMinFpsTitleLbl.ShowHint := True;
  StyleLabel(FAfmfMinFpsTitleLbl, lrControlLabel);

  FAfmfMinFpsTrackBar := TTrackBar.Create(FAfmfPacingCard);
  FAfmfMinFpsTrackBar.Parent := FAfmfPacingCard;
  FAfmfMinFpsTrackBar.Min := 0;
  FAfmfMinFpsTrackBar.Max := 120;
  FAfmfMinFpsTrackBar.Position := 30;
  FAfmfMinFpsTrackBar.TickStyle := tsNone;
  FAfmfMinFpsTrackBar.Hint := 'Minimum base framerate required for AFMF interpolation (0 = Uncapped)';
  FAfmfMinFpsTrackBar.ShowHint := True;
  FAfmfMinFpsTrackBar.OnChange := @AfmfMinFpsTrackBarChange;

  FAfmfMinFpsValueLabel := TLabel.Create(FAfmfPacingCard);
  FAfmfMinFpsValueLabel.Parent := FAfmfPacingCard;
  FAfmfMinFpsValueLabel.Caption := '30 FPS';
  FAfmfMinFpsValueLabel.Font.Color := CLR_TEXT_ACCENT;
  FAfmfMinFpsValueLabel.Font.Style := [fsBold];

  // ── AFMF Card 3: Optimizations & Gamescope ────────────────────────────────
  FAfmfOptCard := TPanel.Create(FForm);
  FAfmfOptCard.Parent := FLsBgPanel;
  FAfmfOptCard.Caption := '';
  FAfmfOptCard.OnPaint := @Tgoverlayform(FForm).SubCardPaint;
  FAfmfOptCard.Visible := False;
  FAfmfOptCard.Color := DARK_CARD_BG;
  FAfmfOptTitleLbl := TLabel.Create(FAfmfOptCard);
  FAfmfOptTitleLbl.Parent := FAfmfOptCard;
  FAfmfOptTitleLbl.ShowAccelChar := False;
  StyleMainCard(FAfmfOptCard, FAfmfOptTitleLbl, 'Optimizations & Pipeline');

  FAfmfHudDetectCheckBox := TCheckBox.Create(FAfmfOptCard);
  FAfmfHudDetectCheckBox.Parent := FAfmfOptCard;
  FAfmfHudDetectCheckBox.ParentColor := True;
  FAfmfHudDetectCheckBox.Caption := 'HUD Detection';
  FAfmfHudDetectCheckBox.Hint := 'Excludes static user interface and text elements from motion estimation (AFMF_HUD_DETECT)';
  FAfmfHudDetectCheckBox.ShowHint := True;
  FAfmfHudDetectCheckBox.Checked := True;
  FAfmfHudDetectCheckBox.OnChange := @AfmfControlChange;
  FAfmfHudDetectCheckBox.Visible := False;

  FAfmfHudDetectToggle := TToggleSwitch.Create(FForm);
  FAfmfHudDetectToggle.Parent := FAfmfOptCard;
  FAfmfHudDetectToggle.LinkToCheckBox(FAfmfHudDetectCheckBox);
  FAfmfHudDetectToggle.ParentColor := True;
  FAfmfHudDetectToggle.Color := DARK_CARD_BG;
  FAfmfHudDetectToggle.Height := 20;
  FAfmfHudDetectToggle.Width := FAfmfHudDetectToggle.GetOptimalWidth;

  FAfmfGamescopeCheckBox := TCheckBox.Create(FAfmfOptCard);
  FAfmfGamescopeCheckBox.Parent := FAfmfOptCard;
  FAfmfGamescopeCheckBox.ParentColor := True;
  FAfmfGamescopeCheckBox.Caption := 'Gamescope Compatibility';
  FAfmfGamescopeCheckBox.Hint := 'Allocates extra swapchain images for Gamescope compositors (AFMF_GAMESCOPE)';
  FAfmfGamescopeCheckBox.ShowHint := True;
  FAfmfGamescopeCheckBox.Checked := False;
  FAfmfGamescopeCheckBox.OnChange := @AfmfControlChange;
  FAfmfGamescopeCheckBox.Visible := False;

  FAfmfGamescopeToggle := TToggleSwitch.Create(FForm);
  FAfmfGamescopeToggle.Parent := FAfmfOptCard;
  FAfmfGamescopeToggle.LinkToCheckBox(FAfmfGamescopeCheckBox);
  FAfmfGamescopeToggle.ParentColor := True;
  FAfmfGamescopeToggle.Color := DARK_CARD_BG;
  FAfmfGamescopeToggle.Height := 20;
  FAfmfGamescopeToggle.Width := FAfmfGamescopeToggle.GetOptimalWidth;

  FAfmfDirectIngestCheckBox := TCheckBox.Create(FAfmfOptCard);
  FAfmfDirectIngestCheckBox.Parent := FAfmfOptCard;
  FAfmfDirectIngestCheckBox.ParentColor := True;
  FAfmfDirectIngestCheckBox.Caption := 'Direct Ingest';
  FAfmfDirectIngestCheckBox.Hint := 'Bypasses intermediate color copies during optical flow ingest (AFMF_DIRECT_INGEST)';
  FAfmfDirectIngestCheckBox.ShowHint := True;
  FAfmfDirectIngestCheckBox.Checked := False;
  FAfmfDirectIngestCheckBox.OnChange := @AfmfControlChange;
  FAfmfDirectIngestCheckBox.Visible := False;

  FAfmfDirectIngestToggle := TToggleSwitch.Create(FForm);
  FAfmfDirectIngestToggle.Parent := FAfmfOptCard;
  FAfmfDirectIngestToggle.LinkToCheckBox(FAfmfDirectIngestCheckBox);
  FAfmfDirectIngestToggle.ParentColor := True;
  FAfmfDirectIngestToggle.Color := DARK_CARD_BG;
  FAfmfDirectIngestToggle.Height := 20;
  FAfmfDirectIngestToggle.Width := FAfmfDirectIngestToggle.GetOptimalWidth;

  FAfmfDirectOutputCheckBox := TCheckBox.Create(FAfmfOptCard);
  FAfmfDirectOutputCheckBox.Parent := FAfmfOptCard;
  FAfmfDirectOutputCheckBox.ParentColor := True;
  FAfmfDirectOutputCheckBox.Caption := 'Direct Output';
  FAfmfDirectOutputCheckBox.Hint := 'Writes generated frames directly to swapchain render targets (AFMF_DIRECT_OUTPUT)';
  FAfmfDirectOutputCheckBox.ShowHint := True;
  FAfmfDirectOutputCheckBox.Checked := False;
  FAfmfDirectOutputCheckBox.OnChange := @AfmfControlChange;
  FAfmfDirectOutputCheckBox.Visible := False;

  FAfmfDirectOutputToggle := TToggleSwitch.Create(FForm);
  FAfmfDirectOutputToggle.Parent := FAfmfOptCard;
  FAfmfDirectOutputToggle.LinkToCheckBox(FAfmfDirectOutputCheckBox);
  FAfmfDirectOutputToggle.ParentColor := True;
  FAfmfDirectOutputToggle.Color := DARK_CARD_BG;
  FAfmfDirectOutputToggle.Height := 20;
  FAfmfDirectOutputToggle.Width := FAfmfDirectOutputToggle.GetOptimalWidth;

  FAfmfAsyncCheckBox := TCheckBox.Create(FAfmfOptCard);
  FAfmfAsyncCheckBox.Parent := FAfmfOptCard;
  FAfmfAsyncCheckBox.ParentColor := True;
  FAfmfAsyncCheckBox.Caption := 'Async Compute Queue';
  FAfmfAsyncCheckBox.Hint := 'Executes optical flow shaders on asynchronous compute queue (AFMF_ASYNC)';
  FAfmfAsyncCheckBox.ShowHint := True;
  FAfmfAsyncCheckBox.Checked := False;
  FAfmfAsyncCheckBox.OnChange := @AfmfControlChange;
  FAfmfAsyncCheckBox.Visible := False;

  FAfmfAsyncToggle := TToggleSwitch.Create(FForm);
  FAfmfAsyncToggle.Parent := FAfmfOptCard;
  FAfmfAsyncToggle.LinkToCheckBox(FAfmfAsyncCheckBox);
  FAfmfAsyncToggle.ParentColor := True;
  FAfmfAsyncToggle.Color := DARK_CARD_BG;
  FAfmfAsyncToggle.Height := 20;
  FAfmfAsyncToggle.Width := FAfmfAsyncToggle.GetOptimalWidth;

  FAfmfStaticSadTitleLbl := TLabel.Create(FAfmfOptCard);
  FAfmfStaticSadTitleLbl.Parent := FAfmfOptCard;
  FAfmfStaticSadTitleLbl.Caption := 'Static Block SAD Threshold';
  FAfmfStaticSadTitleLbl.Hint := 'Sum of Absolute Differences threshold for stationary blocks (AFMF_STATIC_BLOCK_SAD)';
  FAfmfStaticSadTitleLbl.ShowHint := True;
  StyleLabel(FAfmfStaticSadTitleLbl, lrControlLabel);

  FAfmfStaticSadTrackBar := TTrackBar.Create(FAfmfOptCard);
  FAfmfStaticSadTrackBar.Parent := FAfmfOptCard;
  FAfmfStaticSadTrackBar.Min := 0;
  FAfmfStaticSadTrackBar.Max := 100;
  FAfmfStaticSadTrackBar.Position := 0;
  FAfmfStaticSadTrackBar.TickStyle := tsNone;
  FAfmfStaticSadTrackBar.Hint := 'Sensitivity for detecting stationary blocks (0 = Auto/Disabled)';
  FAfmfStaticSadTrackBar.ShowHint := True;
  FAfmfStaticSadTrackBar.OnChange := @AfmfStaticSadTrackBarChange;

  FAfmfStaticSadValueLabel := TLabel.Create(FAfmfOptCard);
  FAfmfStaticSadValueLabel.Parent := FAfmfOptCard;
  FAfmfStaticSadValueLabel.Caption := 'Auto';
  FAfmfStaticSadValueLabel.Font.Color := CLR_TEXT_ACCENT;
  FAfmfStaticSadValueLabel.Font.Style := [fsBold];

  // ── AFMF Card 4: Diagnostics ──────────────────────────────────────────────
  FAfmfDiagCard := TPanel.Create(FForm);
  FAfmfDiagCard.Parent := FLsBgPanel;
  FAfmfDiagCard.Caption := '';
  FAfmfDiagCard.OnPaint := @Tgoverlayform(FForm).SubCardPaint;
  FAfmfDiagCard.Visible := False;
  FAfmfDiagCard.Color := DARK_CARD_BG;
  FAfmfDiagTitleLbl := TLabel.Create(FAfmfDiagCard);
  FAfmfDiagTitleLbl.Parent := FAfmfDiagCard;
  FAfmfDiagTitleLbl.ShowAccelChar := False;
  StyleMainCard(FAfmfDiagCard, FAfmfDiagTitleLbl, 'Diagnostics');

  FAfmfLogTitleLbl := TLabel.Create(FAfmfDiagCard);
  FAfmfLogTitleLbl.Parent := FAfmfDiagCard;
  FAfmfLogTitleLbl.Caption := 'Logging Verbosity';
  FAfmfLogTitleLbl.Hint := 'Controls AFMF layer stdout/stderr debug output (AFMF_LOG)';
  FAfmfLogTitleLbl.ShowHint := True;
  StyleLabel(FAfmfLogTitleLbl, lrControlLabel);

  FAfmfLogComboBox := TComboBox.Create(FAfmfDiagCard);
  FAfmfLogComboBox.Parent := FAfmfDiagCard;
  FAfmfLogComboBox.Style := csDropDownList;
  FAfmfLogComboBox.Items.Add('None (Default)');
  FAfmfLogComboBox.Items.Add('Info');
  FAfmfLogComboBox.Items.Add('Debug');
  FAfmfLogComboBox.ItemIndex := 0;
  FAfmfLogComboBox.Hint := 'Diagnostic log level';
  FAfmfLogComboBox.ShowHint := True;
  FAfmfLogComboBox.OnChange := @AfmfControlChange;
  StyleInputControl(FAfmfLogComboBox);

  FAfmfProfileCheckBox := TCheckBox.Create(FAfmfDiagCard);
  FAfmfProfileCheckBox.Parent := FAfmfDiagCard;
  FAfmfProfileCheckBox.ParentColor := True;
  FAfmfProfileCheckBox.Caption := 'Profiling Timers';
  FAfmfProfileCheckBox.Hint := 'Measures optical flow shader execution times (AFMF_PROFILE)';
  FAfmfProfileCheckBox.ShowHint := True;
  FAfmfProfileCheckBox.Checked := False;
  FAfmfProfileCheckBox.OnChange := @AfmfControlChange;
  FAfmfProfileCheckBox.Visible := False;

  FAfmfProfileToggle := TToggleSwitch.Create(FForm);
  FAfmfProfileToggle.Parent := FAfmfDiagCard;
  FAfmfProfileToggle.LinkToCheckBox(FAfmfProfileCheckBox);
  FAfmfProfileToggle.ParentColor := True;
  FAfmfProfileToggle.Color := DARK_CARD_BG;
  FAfmfProfileToggle.Height := 20;
  FAfmfProfileToggle.Width := FAfmfProfileToggle.GetOptimalWidth;

  // ── Card 3: Software Status (Anchored to Bottom) ─────────────────────────
  FLsStatusCard := TPanel.Create(FForm);
  FLsStatusCard.Parent := FLsBgPanel;
  FLsStatusCard.Caption := '';
  FLsStatusCard.OnPaint := @Tgoverlayform(FForm).SubCardPaint;
  FLsStatusTitleLbl := TLabel.Create(FLsStatusCard);
  FLsStatusTitleLbl.Parent := FLsStatusCard;
  FLsStatusTitleLbl.ShowAccelChar := False;
  StyleMainCard(FLsStatusCard, FLsStatusTitleLbl, 'Software Status');
  FLsStatusCard.Visible := False;
  FLsGeneralCard := FLsStatusCard;

  FLsDllTitleLbl := TLabel.Create(FLsFrameGenCard);
  FLsDllTitleLbl.Parent := FLsFrameGenCard;
  FLsDllTitleLbl.Caption := 'Lossless DLL';
  FLsDllTitleLbl.Font.Name := UI_FONT_FAMILY;
  FLsDllTitleLbl.Font.Size := 9;
  FLsDllTitleLbl.Font.Style := [fsBold];
  FLsDllTitleLbl.Font.Color := IfThen(CurrentTheme = tmLight, LightTextColor, clWhite);
  FLsDllTitleLbl.AutoSize := True;
  FLsDllTitleLbl.Transparent := True;
  FLsDllTitleLbl.Visible := False;

  for i := 0 to 3 do
  begin
    Dot := TShape.Create(FForm);
    Dot.Parent := FLsStatusCard;
    Dot.Shape := stEllipse;
    Dot.Brush.Color := $00888888;
    Dot.Pen.Style := psClear;
    FLsStatDots[i] := Dot;

    NLbl := TLabel.Create(FForm);
    NLbl.Parent := FLsStatusCard;
    case i of
      0: NLbl.Caption := 'Lossless Scaling';
      1: NLbl.Caption := 'MAKO';
      2: NLbl.Caption := 'lsfg-vk';
      3: NLbl.Caption := 'AFMF';
    end;
    NLbl.Font.Name := UI_FONT_FAMILY;
    NLbl.Font.Color := IfThen(CurrentTheme = tmLight, LightTextColor, clWhite);
    NLbl.Font.Style := [fsBold];
    NLbl.Font.Size := 9;
    NLbl.AutoSize := True;
    FLsStatNameLbls[i] := NLbl;
  end;

  // Row 0: Lossless.dll (reparented into Frame Generation card for LSFG-VK / MAKO)
  FLsDllPathEdit := TEdit.Create(FLsFrameGenCard);
  FLsDllPathEdit.Parent := FLsFrameGenCard;
  FLsDllPathEdit.Font.Name := 'DejaVu Sans Mono';
  FLsDllPathEdit.Font.Height := -13;
  FLsDllPathEdit.Font.Quality := fqAntialiased;
  FLsDllPathEdit.ReadOnly := True;
  FLsDllPathEdit.AutoSelect := False;
  FLsDllPathEdit.TabStop := False;
  FLsDllPathEdit.TextHint := 'Path to Lossless.dll (e.g. ~/.local/share/Steam/steamapps/common/Lossless Scaling/Lossless.dll)';
  FLsDllPathEdit.OnChange := @DllPathChange;
  StyleInputControl(FLsDllPathEdit);

  FLsBrowseDllBtn := TBitBtn.Create(FLsFrameGenCard);
  FLsBrowseDllBtn.Parent := FLsFrameGenCard;
  FLsBrowseDllBtn.Caption := '';
  FLsBrowseDllBtn.Images := Tgoverlayform(FForm).iconsImageList;
  FLsBrowseDllBtn.ImageIndex := 24;
  FLsBrowseDllBtn.Cursor := crHandPoint;
  FLsBrowseDllBtn.OnClick := @BrowseDllClick;
  FLsBrowseDllBtn.Hint := 'Browse for Lossless.dll';
  FLsBrowseDllBtn.ShowHint := True;
  StyleActionButton(FLsBrowseDllBtn);

  FLsDllStatusLabel := TLabel.Create(FLsFrameGenCard);
  FLsDllStatusLabel.Parent := FLsFrameGenCard;
  FLsDllStatusLabel.Caption := '● DLL file located';
  FLsDllStatusLabel.Font.Style := [fsBold];
  FLsDllStatusLabel.Font.Size := 9;
  FLsDllStatusLabel.Font.Color := CLR_TEXT_SUCCESS;
  FLsDllStatusLabel.Visible := False;

  // Row 1: MAKO
  FLsMakoPathEdit := TEdit.Create(FLsStatusCard);
  FLsMakoPathEdit.Parent := FLsStatusCard;
  FLsMakoPathEdit.Font.Name := 'DejaVu Sans Mono';
  FLsMakoPathEdit.Font.Height := -13;
  FLsMakoPathEdit.Font.Quality := fqAntialiased;
  FLsMakoPathEdit.ReadOnly := True;
  FLsMakoPathEdit.AutoSelect := False;
  FLsMakoPathEdit.TabStop := False;
  FLsMakoPathEdit.Visible := False;

  FLsEngineStatusLabel := TLabel.Create(FLsStatusCard);
  FLsEngineStatusLabel.Parent := FLsStatusCard;
  FLsEngineStatusLabel.Caption := '● Checking MAKO...';
  FLsEngineStatusLabel.Font.Name := UI_FONT_FAMILY;
  FLsEngineStatusLabel.Font.Style := [];
  FLsEngineStatusLabel.Font.Size := 9;
  FLsEngineStatusLabel.Font.Color := CLR_TEXT_ACCENT;

  FLsMakoNoteLabel := TLabel.Create(FLsFrameGenCard);
  FLsMakoNoteLabel.Parent := FLsFrameGenCard;
  FLsMakoNoteLabel.Caption := '(Wayland envvar is disabled with MAKO)';
  FLsMakoNoteLabel.Font.Name := UI_FONT_FAMILY;
  FLsMakoNoteLabel.Font.Style := [];
  FLsMakoNoteLabel.Font.Size := 8;
  FLsMakoNoteLabel.Font.Color := CLR_TEXT_MUTED;
  FLsMakoNoteLabel.ShowAccelChar := False;
  FLsMakoNoteLabel.AutoSize := True;
  FLsMakoNoteLabel.Visible := False;

  FLsCheckUpdatesBtn := TBitBtn.Create(FLsStatusCard);
  FLsCheckUpdatesBtn.Parent := FLsStatusCard;
  FLsCheckUpdatesBtn.Caption := 'Check Updates';
  FLsCheckUpdatesBtn.Cursor := crHandPoint;
  FLsCheckUpdatesBtn.OnClick := @CheckUpdatesClick;
  FLsCheckUpdatesBtn.Visible := False;
  StyleActionButton(FLsCheckUpdatesBtn);

  FLsInstallBtn := TBitBtn.Create(FLsStatusCard);
  FLsInstallBtn.Parent := FLsStatusCard;
  FLsInstallBtn.Caption := 'Install MAKO';
  FLsInstallBtn.Cursor := crHandPoint;
  FLsInstallBtn.OnClick := @InstallMakoClick;
  FLsInstallBtn.Visible := False;
  StyleActionButton(FLsInstallBtn);

  // Row 2: lsfg-vk
  FLsLsfgStatusLabel := TLabel.Create(FLsStatusCard);
  FLsLsfgStatusLabel.Parent := FLsStatusCard;
  FLsLsfgStatusLabel.Caption := '● Checking lsfg-vk layer...';
  FLsLsfgStatusLabel.Font.Name := UI_FONT_FAMILY;
  FLsLsfgStatusLabel.Font.Style := [];
  FLsLsfgStatusLabel.Font.Size := 9;
  FLsLsfgStatusLabel.Font.Color := CLR_TEXT_ACCENT;

  FLsLsfgInstallBtn := TBitBtn.Create(FLsStatusCard);
  FLsLsfgInstallBtn.Parent := FLsStatusCard;
  FLsLsfgInstallBtn.Caption := 'Install runtime';
  FLsLsfgInstallBtn.Cursor := crHandPoint;
  FLsLsfgInstallBtn.OnClick := @InstallLsfgClick;
  FLsLsfgInstallBtn.Visible := False;
  StyleActionButton(FLsLsfgInstallBtn);

  FLsLsfgAssistantBtn := TBitBtn.Create(FLsStatusCard);
  FLsLsfgAssistantBtn.Parent := FLsStatusCard;
  FLsLsfgAssistantBtn.Caption := 'lsfg-vk Assistant';
  FLsLsfgAssistantBtn.Cursor := crHandPoint;
  FLsLsfgAssistantBtn.Hint := 'Open the lsfg-vk assistant and troubleshooting dialog';
  FLsLsfgAssistantBtn.ShowHint := True;
  FLsLsfgAssistantBtn.OnClick := @LsfgAssistantBtnClick;
  FLsLsfgAssistantBtn.Visible := True;
  StyleActionButton(FLsLsfgAssistantBtn);

  // Row 3: AFMF
  FLsAfmfStatusLabel := TLabel.Create(FLsStatusCard);
  FLsAfmfStatusLabel.Parent := FLsStatusCard;
  FLsAfmfStatusLabel.Caption := '● Checking AFMF layer...';
  FLsAfmfStatusLabel.Font.Name := UI_FONT_FAMILY;
  FLsAfmfStatusLabel.Font.Style := [];
  FLsAfmfStatusLabel.Font.Size := 9;
  FLsAfmfStatusLabel.Font.Color := CLR_TEXT_ACCENT;

  FLsAfmfInstallBtn := TBitBtn.Create(FLsStatusCard);
  FLsAfmfInstallBtn.Parent := FLsStatusCard;
  FLsAfmfInstallBtn.Caption := 'Install runtime';
  FLsAfmfInstallBtn.Cursor := crHandPoint;
  FLsAfmfInstallBtn.OnClick := @InstallAfmfClick;
  FLsAfmfInstallBtn.Visible := False;
  StyleActionButton(FLsAfmfInstallBtn);

  // Progress Bar for installation
  FLsProgressBar := TProgressBar.Create(FLsStatusCard);
  FLsProgressBar.Parent := FLsStatusCard;
  FLsProgressBar.Min := 0;
  FLsProgressBar.Max := 100;
  FLsProgressBar.Position := 0;
  FLsProgressBar.Visible := False;

  FLsProgressLabel := TLabel.Create(FLsStatusCard);
  FLsProgressLabel.Parent := FLsStatusCard;
  FLsProgressLabel.Caption := '';
  FLsProgressLabel.Font.Size := 9;
  FLsProgressLabel.Font.Color := CLR_TEXT_MUTED;
  FLsProgressLabel.Visible := False;
  
  // Load configuration
  LoadLosslessConfig;
  ApplyThemeStyles;
end;

procedure TLosslessScalingTabHelper.LsScrollBoxResize(Sender: TObject);
begin
  if GSuppressLayoutReflow then Exit;
  if Assigned(FForm) and (FForm is Tgoverlayform) and
     Assigned(Tgoverlayform(FForm).FTabAnimator) and Tgoverlayform(FForm).FTabAnimator.Active then
  begin
    if Assigned(FLsScrollBox) and (Abs(FLsScrollBox.ClientWidth - FLastReflowW) <= 24) then
      Exit;
    Tgoverlayform(FForm).FTabAnimator.CancelAndSnap;
  end;
  if Assigned(FLsScrollBox) then
    ReflowLosslessScalingTab(FLsScrollBox.ClientWidth);
end;

procedure TLosslessScalingTabHelper.ReflowLosslessScalingTab(AContentW: Integer);
var
  W, CW, CurY, Col2W, RightColX, Col3W, Col4W: Integer;
  SlotW, InnerW, HDR, GPU_H, GPU_GH: Integer;
  LogoW_None, LogoW_Lsfg, LogoW_Mako, LogoW_Afmf: Integer;
  GroupW_None, GroupW_Lsfg, GroupW_Mako, GroupW_Afmf, TotalGroupW, GapBetween: Integer;
  X1, X2, X3, X4: Integer;
  EditLeft, EditW, BrowseW, BtnLeft: Integer;
  Y0, Y1, Y2, Y3, Y4, StatusCardH: Integer;
  TotalH, CardTop, TopCardsBottom, AvailMiddleH: Integer;
  MinFgH, FgH, MinSpatialH, SpatialH, MinMiddleH: Integer;
  ExtraH, ExtraFg, ExtraSpatial, SpatialTop: Integer;
  HalfW, SpatialColW, SpatialRightX, Col5W, ExtrasCol3W, ExtrasCol4W, ExtrasTop: Integer;
  CardInnerW, MethodW, SliderW, ExtrasH: Integer;
  OverlayToggleW, OverlayCol3X, SpatialCol4X: Integer;
  AfmfRow1H, AfmfRow2H, AfmfGridW, AfmfColW, AfmfCol2X, AfmfHalfW: Integer;
  IsAdaptive, IsBarStyle, ShowHeadroomWarn: Boolean;
  WarnOffsetY: Integer;
begin
  if not Assigned(FLsScrollBox) or not Assigned(FLsMethodCard) then Exit;
  
  W := FLsScrollBox.ClientWidth;
  if AContentW > 100 then
    W := AContentW
  else if W < 500 then
    W := 500;
  FLastReflowW := W;

  if Assigned(FLsBgPanel) then
  begin
    FLsBgPanel.DisableAutoSizing;
    {$IFDEF LCLqt6}
    if FLsBgPanel.HandleAllocated then
      QWidget_setUpdatesEnabled(TQtWidget(FLsBgPanel.Handle).Widget, False);
    {$ENDIF}
  end;
  try

  CW := W - (MARGIN * 2);
  CurY := MARGIN;

  TotalH := FLsScrollBox.ClientHeight;
  if Assigned(FForm) and (FForm.ClientHeight > 150) and (FForm.ClientHeight - 35 > TotalH) then
    TotalH := FForm.ClientHeight - 35;
  if TotalH < 400 then
    TotalH := 648;
  
  Col2W := (CW - (PAD * 2) - 20) div 2;
  RightColX := PAD + Col2W + 20;
  Col3W := (CW - (PAD * 2) - 24) div 3;
  Col4W := (CW - (PAD * 2) - 36) div 4;

  GPU_H := 132;
  HDR := 28;
  GPU_GH := GPU_H - HDR;

  if Assigned(FForm) and (FForm is Tgoverlayform) and
     Assigned(Tgoverlayform(FForm).FLosslessMissingBanner) and
     Tgoverlayform(FForm).FLosslessMissingBanner.Visible then
  begin
    Tgoverlayform(FForm).FLosslessMissingBanner.SetBounds(MARGIN, CurY, CW, 72);
    Tgoverlayform(FForm).FLosslessMissingBanner.BringToFront;
    CurY := CurY + 72 + GAP;
  end;

  // ── Card 0: Method (Full Width, 3 Selectable Cards + Header Toggle) ─────
  FLsMethodCard.SetBounds(MARGIN, CurY, CW, GPU_H);
  if Assigned(FLsGpuCard) then
    FLsGpuCard.Visible := False;

  if Assigned(FLsMethodToggle) then
  begin
    InnerW := FLsMethodToggle.GetOptimalWidth;
    if InnerW < 40 then InnerW := 44;
    FLsMethodToggle.SetBounds(CW - 16 - InnerW, 8, InnerW, 22);
  end;

  SlotW := Max(72, (CW - 32 - 10 * 2) div 3);
  for X1 := 0 to 2 do
  begin
    if Assigned(FLsMethodCards[X1]) then
      FLsMethodCards[X1].SetBounds(16 + X1 * (SlotW + 10), 36, SlotW, 82);
  end;

  if Assigned(FLsLsfgImage) then
  begin
    CalcOpticalLogoSize(FLsLogoMetrics[0].ImgW, FLsLogoMetrics[0].ImgH,
      FLsLogoMetrics[0].ContentW, FLsLogoMetrics[0].ContentH,
      Max(32, SlotW - 16), 52, LogoW_Lsfg, GroupW_Lsfg);
    FLsLsfgImage.SetBounds((SlotW - LogoW_Lsfg) div 2, (82 - GroupW_Lsfg) div 2, LogoW_Lsfg, GroupW_Lsfg);
  end;

  if Assigned(FLsMakoImage) then
  begin
    CalcOpticalLogoSize(FLsLogoMetrics[1].ImgW, FLsLogoMetrics[1].ImgH,
      FLsLogoMetrics[1].ContentW, FLsLogoMetrics[1].ContentH,
      Max(32, SlotW - 16), 52, LogoW_Mako, GroupW_Mako);
    FLsMakoImage.SetBounds((SlotW - LogoW_Mako) div 2, (82 - GroupW_Mako) div 2, LogoW_Mako, GroupW_Mako);
  end;

  if Assigned(FLsAfmfImage) then
  begin
    CalcOpticalLogoSize(FLsLogoMetrics[2].ImgW, FLsLogoMetrics[2].ImgH,
      FLsLogoMetrics[2].ContentW, FLsLogoMetrics[2].ContentH,
      Max(32, SlotW - 16), 52, LogoW_Afmf, GroupW_Afmf);
    FLsAfmfImage.SetBounds((SlotW - LogoW_Afmf) div 2, (82 - GroupW_Afmf) div 2, LogoW_Afmf, GroupW_Afmf);
  end;

  for X1 := 0 to 2 do
    if Assigned(FLsMethodCards[X1]) then
      FLsMethodCards[X1].Invalidate;

  CurY := CurY + GPU_H + GAP;

  // ── Migration Alert Card (if visible) ───────────────────────────────────
  if Assigned(FLsMigrationAlertCard) and FLsMigrationAlertCard.Visible then
  begin
    FLsMigrationAlertCard.SetBounds(MARGIN, CurY, CW, 50);
    if Assigned(FLsMigrationAlertIconLbl) then
      FLsMigrationAlertIconLbl.SetBounds(PAD, 14, 20, 20);
    if Assigned(FLsMigrationAlertBtn) then
      FLsMigrationAlertBtn.SetBounds(CW - PAD - 160, (50 - 28) div 2, 160, 28);
    if Assigned(FLsMigrationAlertTitleLbl) then
      FLsMigrationAlertTitleLbl.SetBounds(PAD + 28, 8, CW - 2 * PAD - 200, 16);
    if Assigned(FLsMigrationAlertDescLbl) then
      FLsMigrationAlertDescLbl.SetBounds(PAD + 28, 26, CW - 2 * PAD - 200, 16);

    CurY := CurY + 50 + GAP;
  end;

  TopCardsBottom := CurY;

  Y0 := 34;
  Y1 := Y0 + ROW_H + 6;
  Y2 := Y1 + ROW_H + 6;
  Y3 := Y2 + ROW_H + 6;
  Y4 := Y3 + ROW_H + 6;
  // Software Status card hidden across all modes; versions live on Home tab.
  StatusCardH := 0;
  if Assigned(FLsStatusCard) then
    FLsStatusCard.Visible := False;

  CardTop := TotalH - MARGIN;
  AvailMiddleH := CardTop - TopCardsBottom;

  // ── Middle Area: Dynamic Configuration Cards ─────────────────────────────
  if FInterpolationMethod = imNone then
  begin
    FLsFrameGenCard.Visible := True;
    FLsSpatialCard.Visible := False;
    if Assigned(FLsMakoExtrasCard) then FLsMakoExtrasCard.Visible := False;
    if Assigned(FLsDllTitleLbl) then FLsDllTitleLbl.Visible := False;
    if Assigned(FLsDllPathEdit) then FLsDllPathEdit.Visible := False;
    if Assigned(FLsBrowseDllBtn) then FLsBrowseDllBtn.Visible := False;
    if Assigned(FLsDllStatusLabel) then FLsDllStatusLabel.Visible := False;
    if Assigned(FLsLsfgAssistantBtn) then FLsLsfgAssistantBtn.Visible := False;
    if Assigned(FLsMakoNoteLabel) then FLsMakoNoteLabel.Visible := False;

    // Hide other Frame Gen controls
    if Assigned(FLsGpuTitleLbl) then FLsGpuTitleLbl.Visible := False;
    if Assigned(FLsGpuComboBox) then FLsGpuComboBox.Visible := False;
    if Assigned(FLsGpuHeadroomWarnLbl) then FLsGpuHeadroomWarnLbl.Visible := False;
    FLsFgModeTitleLbl.Visible := False;
    FLsFgModeComboBox.Visible := False;
    if Assigned(FLsFgModelTitleLbl) then FLsFgModelTitleLbl.Visible := False;
    if Assigned(FLsFgModelComboBox) then FLsFgModelComboBox.Visible := False;
    if Assigned(FLsMakoFgModeTitleLbl) then FLsMakoFgModeTitleLbl.Visible := False;
    if Assigned(FLsMakoFgModeComboBox) then FLsMakoFgModeComboBox.Visible := False;
    FLsMultiplierTitleLbl.Visible := False;
    FLsMultiplierTrackBar.Visible := False;
    FLsMultiplierValueLabel.Visible := False;
    FLsTargetFpsTitleLbl.Visible := False;
    FLsTargetFpsTrackBar.Visible := False;
    FLsTargetFpsValueLabel.Visible := False;
    FLsAdaptiveMaxMultTitleLbl.Visible := False;
    FLsAdaptiveMaxMultComboBox.Visible := False;
    FLsSteady2xCapToggle.Visible := False;
    FLsSmoothCadenceToggle.Visible := False;
    FLsFlowScaleTitleLbl.Visible := False;
    FLsFlowScaleTrackBar.Visible := False;
    FLsFlowScaleValueLabel.Visible := False;
    FLsBaseFpsCapTitleLbl.Visible := False;
    FLsBaseFpsCapTrackBar.Visible := False;
    FLsBaseFpsCapValueLabel.Visible := False;
    FLsRefreshThresholdTitleLbl.Visible := False;
    FLsRefreshThresholdTrackBar.Visible := False;
    FLsRefreshThresholdValueLabel.Visible := False;
    FLsFgLiveToggle.Visible := False;
    FLsAllowFp16Toggle.Visible := False;
    FLsOverridePresentModeToggle.Visible := False;
    FLsPreserveSwapchainToggle.Visible := False;
    FLsPerfModeToggle.Visible := False;
    FLsUltraPerfToggle.Visible := False;
    FLsHdrModeToggle.Visible := False;
    FLsNoFp16Toggle.Visible := False;
    FLsPacingTitleLbl.Visible := False;
    FLsPacingComboBox.Visible := False;
    if Assigned(FLsGpuHeadroomTitleLbl) then FLsGpuHeadroomTitleLbl.Visible := False;
    if Assigned(FLsGpuHeadroomComboBox) then FLsGpuHeadroomComboBox.Visible := False;
    if Assigned(FLsGpuHeadroomWarnLbl) then FLsGpuHeadroomWarnLbl.Visible := False;

    if Assigned(FLsPerfModeToggle) then FLsPerfModeToggle.SetBounds(PAD, 106, Col3W, 24);
    if Assigned(FLsHdrModeToggle) then FLsHdrModeToggle.SetBounds(PAD + Col3W + 12, 106, Col3W, 24);
    if Assigned(FLsNoFp16Toggle) then FLsNoFp16Toggle.SetBounds(PAD + (Col3W + 12) * 2, 106, Col3W, 24);

    FLsDisabledNoticeLbl.Visible := True;
    FLsDisabledNoticeLbl.SetBounds(PAD, HDR + 14, CW - 2 * PAD, 20);

    MinFgH := 84;
    if AvailMiddleH < MinFgH then
    begin
      FgH := MinFgH;
      CardTop := TopCardsBottom + FgH + GAP;
      TotalH := CardTop + StatusCardH + MARGIN;
    end
    else
      FgH := AvailMiddleH;

    FLsFrameGenCard.SetBounds(MARGIN, TopCardsBottom, CW, FgH);
  end
  else if FInterpolationMethod = imLsfg then
  begin
    FLsDisabledNoticeLbl.Visible := False;
    FLsSpatialCard.Visible := False;
    if Assigned(FLsMakoExtrasCard) then FLsMakoExtrasCard.Visible := False;
    FLsFrameGenCard.Visible := True;

    // Hide MAKO-only controls
    FLsFgModeTitleLbl.Visible := False;
    FLsFgModeComboBox.Visible := False;
    if Assigned(FLsFgModelTitleLbl) then FLsFgModelTitleLbl.Visible := False;
    if Assigned(FLsFgModelComboBox) then FLsFgModelComboBox.Visible := False;
    if Assigned(FLsMakoFgModeTitleLbl) then FLsMakoFgModeTitleLbl.Visible := False;
    if Assigned(FLsMakoFgModeComboBox) then FLsMakoFgModeComboBox.Visible := False;
    FLsTargetFpsTitleLbl.Visible := False;
    FLsTargetFpsTrackBar.Visible := False;
    FLsTargetFpsValueLabel.Visible := False;
    FLsAdaptiveMaxMultTitleLbl.Visible := False;
    FLsAdaptiveMaxMultComboBox.Visible := False;
    FLsSteady2xCapToggle.Visible := False;
    FLsSmoothCadenceToggle.Visible := False;
    FLsBaseFpsCapTitleLbl.Visible := False;
    FLsBaseFpsCapTrackBar.Visible := False;
    FLsBaseFpsCapValueLabel.Visible := False;
    FLsRefreshThresholdTitleLbl.Visible := False;
    FLsRefreshThresholdTrackBar.Visible := False;
    FLsRefreshThresholdValueLabel.Visible := False;
    FLsFgLiveToggle.Visible := False;
    FLsUltraPerfToggle.Visible := False;
    if Assigned(FLsGpuHeadroomTitleLbl) then FLsGpuHeadroomTitleLbl.Visible := False;
    if Assigned(FLsGpuHeadroomComboBox) then FLsGpuHeadroomComboBox.Visible := False;
    if Assigned(FLsGpuHeadroomWarnLbl) then FLsGpuHeadroomWarnLbl.Visible := False;

    // Row 0: Inline Lossless DLL + Browse + lsfg-vk Assistant
    BrowseW := 32;
    if Assigned(FLsDllTitleLbl) then
    begin
      FLsDllTitleLbl.Parent := FLsFrameGenCard;
      FLsDllTitleLbl.Visible := True;
      FLsDllTitleLbl.SetBounds(PAD, 42, 90, 18);
    end;
    if Assigned(FLsLsfgAssistantBtn) then
    begin
      FLsLsfgAssistantBtn.Parent := FLsFrameGenCard;
      FLsLsfgAssistantBtn.Visible := True;
      EditW := Max(100, CW - 2 * PAD - 94 - BrowseW - 6 - 140 - 8);
      FLsLsfgAssistantBtn.SetBounds(CW - PAD - 140, 38, 140, ROW_H);
    end
    else
      EditW := Max(100, CW - 2 * PAD - 94 - BrowseW - 6);
    if Assigned(FLsDllPathEdit) then
    begin
      FLsDllPathEdit.Parent := FLsFrameGenCard;
      FLsDllPathEdit.Visible := True;
      FLsDllPathEdit.SetBounds(PAD + 94, 38, EditW, ROW_H);
    end;
    if Assigned(FLsBrowseDllBtn) then
    begin
      FLsBrowseDllBtn.Parent := FLsFrameGenCard;
      FLsBrowseDllBtn.Visible := True;
      FLsBrowseDllBtn.SetBounds(PAD + 94 + EditW + 6, 38, BrowseW, ROW_H);
    end;
    if Assigned(FLsMakoNoteLabel) then FLsMakoNoteLabel.Visible := False;

    // Row 1: Sliders
    FLsMultiplierTitleLbl.Visible := True;
    FLsMultiplierTitleLbl.SetBounds(PAD, 76, Col2W, 18);
    FLsMultiplierTrackBar.Visible := True;
    FLsMultiplierTrackBar.SetBounds(PAD, 96, Col2W - 85, ROW_H);
    FLsMultiplierValueLabel.Visible := True;
    FLsMultiplierValueLabel.SetBounds(PAD + Col2W - 80, 100, 80, 20);

    FLsFlowScaleTitleLbl.Visible := True;
    FLsFlowScaleTitleLbl.SetBounds(RightColX, 76, Col2W, 18);
    FLsFlowScaleTrackBar.Visible := True;
    FLsFlowScaleTrackBar.SetBounds(RightColX, 96, Col2W - 55, ROW_H);
    FLsFlowScaleValueLabel.Visible := True;
    FLsFlowScaleValueLabel.SetBounds(RightColX + Col2W - 50, 100, 50, 20);

    // Row 2: Frame Gen Toggles (2 columns)
    if Assigned(FLsPerfModeToggle) then
    begin
      FLsPerfModeToggle.Visible := True;
      FLsPerfModeToggle.SetBounds(PAD, 140, Col2W, 24);
    end;
    if Assigned(FLsAllowFp16Toggle) then
    begin
      FLsAllowFp16Toggle.Visible := True;
      FLsAllowFp16Toggle.SetBounds(RightColX, 140, Col2W, 24);
    end;

    // Row 3: Quirks Toggles (2 columns)
    if Assigned(FLsOverridePresentModeToggle) then
    begin
      FLsOverridePresentModeToggle.Visible := True;
      FLsOverridePresentModeToggle.SetBounds(PAD, 174, Col2W, 24);
    end;
    if Assigned(FLsPreserveSwapchainToggle) then
    begin
      FLsPreserveSwapchainToggle.Visible := True;
      FLsPreserveSwapchainToggle.SetBounds(RightColX, 174, Col2W, 24);
    end;

    if Assigned(FLsHdrModeToggle) then FLsHdrModeToggle.Visible := False;
    if Assigned(FLsNoFp16Toggle) then FLsNoFp16Toggle.Visible := False;

    // Row 4: Pacing dropdown (left) and Target GPU Device (right)
    FLsPacingTitleLbl.Visible := True;
    FLsPacingTitleLbl.SetBounds(PAD, 210, Col2W, 18);
    FLsPacingComboBox.Visible := True;
    FLsPacingComboBox.SetBounds(PAD, 230, Col2W, ROW_H);

    if Assigned(FLsGpuTitleLbl) then
    begin
      FLsGpuTitleLbl.Visible := True;
      FLsGpuTitleLbl.SetBounds(RightColX, 210, Col2W, 18);
    end;
    if Assigned(FLsGpuComboBox) then
    begin
      FLsGpuComboBox.Visible := True;
      FLsGpuComboBox.SetBounds(RightColX, 230, Col2W, ROW_H);
    end;

    MinFgH := 280;
    if AvailMiddleH < MinFgH then
    begin
      FgH := MinFgH;
      CardTop := TopCardsBottom + FgH + GAP;
      TotalH := CardTop + MARGIN;
    end
    else
      FgH := AvailMiddleH;

    FLsFrameGenCard.SetBounds(MARGIN, TopCardsBottom, CW, FgH);
  end
  else if FInterpolationMethod = imMako then
  begin
    FLsDisabledNoticeLbl.Visible := False;
    FLsSpatialCard.Visible := False;
    if Assigned(FLsMakoExtrasCard) then FLsMakoExtrasCard.Visible := True;
    FLsFrameGenCard.Visible := True;

    IsAdaptive := Assigned(FLsFgModeComboBox) and (FLsFgModeComboBox.ItemIndex = 1);
    IsBarStyle := Assigned(FLsMakoOverlayStyleComboBox) and (FLsMakoOverlayStyleComboBox.ItemIndex = 1);
    CardInnerW := CW - (PAD * 2);

    // ── Card 1: Frame Generation (Full Width) ───────────────────────────────
    // Row 0: Inline Lossless DLL + Browse + Wayland note (no lsfg-vk Assistant)
    BrowseW := 32;
    EditW := Max(100, CardInnerW - 94 - BrowseW - 6);
    if Assigned(FLsDllTitleLbl) then
    begin
      FLsDllTitleLbl.Parent := FLsFrameGenCard;
      FLsDllTitleLbl.Visible := True;
      FLsDllTitleLbl.SetBounds(PAD, 42, 90, 18);
    end;
    if Assigned(FLsDllPathEdit) then
    begin
      FLsDllPathEdit.Parent := FLsFrameGenCard;
      FLsDllPathEdit.Visible := True;
      FLsDllPathEdit.SetBounds(PAD + 94, 38, EditW, ROW_H);
    end;
    if Assigned(FLsBrowseDllBtn) then
    begin
      FLsBrowseDllBtn.Parent := FLsFrameGenCard;
      FLsBrowseDllBtn.Visible := True;
      FLsBrowseDllBtn.SetBounds(PAD + 94 + EditW + 6, 38, BrowseW, ROW_H);
    end;
    if Assigned(FLsLsfgAssistantBtn) then FLsLsfgAssistantBtn.Visible := False;
    if Assigned(FLsMakoNoteLabel) then
    begin
      FLsMakoNoteLabel.Parent := FLsFrameGenCard;
      FLsMakoNoteLabel.Visible := True;
      FLsMakoNoteLabel.SetBounds(PAD + 94, 68, CardInnerW - 94, 16);
    end;

    // Row 1: 3 Dropdowns (FG Mode, FG Model, MAKO FG Mode) — shifted down by 56px
    FLsFgModeTitleLbl.Visible := True;
    FLsFgModeTitleLbl.SetBounds(PAD, 94, Col3W, 18);
    FLsFgModeComboBox.Visible := True;
    FLsFgModeComboBox.SetBounds(PAD, 114, Col3W, ROW_H);

    if Assigned(FLsFgModelTitleLbl) then
    begin
      FLsFgModelTitleLbl.Visible := True;
      FLsFgModelTitleLbl.SetBounds(PAD + Col3W + 12, 94, Col3W, 18);
    end;
    if Assigned(FLsFgModelComboBox) then
    begin
      FLsFgModelComboBox.Visible := True;
      FLsFgModelComboBox.SetBounds(PAD + Col3W + 12, 114, Col3W, ROW_H);
    end;

    if Assigned(FLsMakoFgModeTitleLbl) then
    begin
      FLsMakoFgModeTitleLbl.Visible := True;
      FLsMakoFgModeTitleLbl.SetBounds(PAD + (Col3W + 12) * 2, 94, Col3W, 18);
    end;
    if Assigned(FLsMakoFgModeComboBox) then
    begin
      FLsMakoFgModeComboBox.Visible := True;
      FLsMakoFgModeComboBox.SetBounds(PAD + (Col3W + 12) * 2, 114, Col3W, ROW_H);
    end;

    // Row 2: 2 Dropdowns (1/3 GPU Headroom + 2/3 Target GPU Device)
    if Assigned(FLsGpuHeadroomTitleLbl) then
    begin
      FLsGpuHeadroomTitleLbl.Visible := True;
      FLsGpuHeadroomTitleLbl.SetBounds(PAD, 152, Col3W, 18);
    end;
    if Assigned(FLsGpuHeadroomComboBox) then
    begin
      FLsGpuHeadroomComboBox.Visible := True;
      FLsGpuHeadroomComboBox.SetBounds(PAD, 172, Col3W, ROW_H);
    end;

    if Assigned(FLsGpuTitleLbl) then
    begin
      FLsGpuTitleLbl.Visible := True;
      FLsGpuTitleLbl.SetBounds(PAD + Col3W + 12, 152, CardInnerW - Col3W - 12, 18);
    end;
    if Assigned(FLsGpuComboBox) then
    begin
      FLsGpuComboBox.Visible := True;
      FLsGpuComboBox.SetBounds(PAD + Col3W + 12, 172, CardInnerW - Col3W - 12, ROW_H);
    end;

    ShowHeadroomWarn := FIsHandheldOrAPU and Assigned(FLsGpuHeadroomComboBox) and
      (IndexToGpuHeadroomPercent(FLsGpuHeadroomComboBox.ItemIndex) > 0);
    if Assigned(FLsGpuHeadroomWarnLbl) then
    begin
      FLsGpuHeadroomWarnLbl.Visible := ShowHeadroomWarn;
      if ShowHeadroomWarn then
        FLsGpuHeadroomWarnLbl.SetBounds(PAD, 202, CardInnerW, 30);
    end;
    if ShowHeadroomWarn then
      WarnOffsetY := 90
    else
      WarnOffsetY := 56;

    // Row 3: Multiplier (if fixed) or Target FPS (if adaptive) on left, Flow Scale on right
    FLsMultiplierTitleLbl.Visible := not IsAdaptive;
    FLsMultiplierTrackBar.Visible := not IsAdaptive;
    FLsMultiplierValueLabel.Visible := not IsAdaptive;
    FLsMultiplierTitleLbl.SetBounds(PAD, 154 + WarnOffsetY, Col2W, 18);
    FLsMultiplierTrackBar.SetBounds(PAD, 174 + WarnOffsetY, Col2W - 88, ROW_H);
    FLsMultiplierValueLabel.SetBounds(PAD + Col2W - 82, 178 + WarnOffsetY, 82, 20);
    if not IsAdaptive then FLsMultiplierTrackBar.BringToFront;

    FLsTargetFpsTitleLbl.Visible := IsAdaptive;
    FLsTargetFpsTrackBar.Visible := IsAdaptive;
    FLsTargetFpsValueLabel.Visible := IsAdaptive;
    FLsTargetFpsTitleLbl.SetBounds(PAD, 154 + WarnOffsetY, Col2W, 18);
    FLsTargetFpsTrackBar.SetBounds(PAD, 174 + WarnOffsetY, Col2W - 88, ROW_H);
    FLsTargetFpsValueLabel.SetBounds(PAD + Col2W - 82, 178 + WarnOffsetY, 82, 20);
    if IsAdaptive then FLsTargetFpsTrackBar.BringToFront;

    FLsFlowScaleTitleLbl.Visible := True;
    FLsFlowScaleTitleLbl.SetBounds(RightColX, 154 + WarnOffsetY, Col2W, 18);
    FLsFlowScaleTrackBar.Visible := True;
    FLsFlowScaleTrackBar.SetBounds(RightColX, 174 + WarnOffsetY, Col2W - 60, ROW_H);
    FLsFlowScaleValueLabel.Visible := True;
    FLsFlowScaleValueLabel.SetBounds(RightColX + Col2W - 54, 178 + WarnOffsetY, 54, 20);

    // Row 4: Base FPS Cap (left) and Refresh Threshold (right)
    FLsBaseFpsCapTitleLbl.Visible := True;
    FLsBaseFpsCapTitleLbl.SetBounds(PAD, 212 + WarnOffsetY, Col2W, 18);
    FLsBaseFpsCapTrackBar.Visible := True;
    FLsBaseFpsCapTrackBar.SetBounds(PAD, 232 + WarnOffsetY, Col2W - 88, ROW_H);
    FLsBaseFpsCapValueLabel.Visible := True;
    FLsBaseFpsCapValueLabel.SetBounds(PAD + Col2W - 82, 236 + WarnOffsetY, 82, 20);

    FLsRefreshThresholdTitleLbl.Visible := True;
    FLsRefreshThresholdTitleLbl.SetBounds(RightColX, 212 + WarnOffsetY, Col2W, 18);
    FLsRefreshThresholdTrackBar.Visible := True;
    FLsRefreshThresholdTrackBar.SetBounds(RightColX, 232 + WarnOffsetY, Col2W - 88, ROW_H);
    FLsRefreshThresholdValueLabel.Visible := True;
    FLsRefreshThresholdValueLabel.SetBounds(RightColX + Col2W - 82, 236 + WarnOffsetY, 82, 20);

    // Row 5: 4 toggles across the width
    if Assigned(FLsPerfModeToggle) then
    begin
      FLsPerfModeToggle.Visible := True;
      FLsPerfModeToggle.SetBounds(PAD, 272 + WarnOffsetY, Col4W, 24);
    end;
    if Assigned(FLsUltraPerfToggle) then
    begin
      FLsUltraPerfToggle.Visible := True;
      FLsUltraPerfToggle.SetBounds(PAD + Col4W + 12, 272 + WarnOffsetY, Col4W, 24);
    end;
    if Assigned(FLsAllowFp16Toggle) then
    begin
      FLsAllowFp16Toggle.Visible := True;
      FLsAllowFp16Toggle.SetBounds(PAD + (Col4W + 12) * 2, 272 + WarnOffsetY, Col4W, 24);
    end;
    if Assigned(FLsFgLiveToggle) then
    begin
      FLsFgLiveToggle.Visible := True;
      FLsFgLiveToggle.SetBounds(PAD + (Col4W + 12) * 3, 272 + WarnOffsetY, Col4W, 24);
    end;

    // Keep hidden compatibility toggles valid for test assertion compatibility
    if Assigned(FLsHdrModeToggle) then
    begin
      FLsHdrModeToggle.SetBounds(PAD + Col4W + 12, 272 + WarnOffsetY, Col4W, 24);
      FLsHdrModeToggle.Visible := False;
    end;
    if Assigned(FLsNoFp16Toggle) then
    begin
      FLsNoFp16Toggle.SetBounds(PAD + (Col4W + 12) * 2, 272 + WarnOffsetY, Col4W, 24);
      FLsNoFp16Toggle.Visible := False;
    end;

    // Row 6 (Adaptive only): Max Multiplier on left, Steady 2x Cap & Smooth Cadence on right
    FLsAdaptiveMaxMultTitleLbl.Visible := IsAdaptive;
    FLsAdaptiveMaxMultComboBox.Visible := IsAdaptive;
    if IsAdaptive then
    begin
      FLsAdaptiveMaxMultTitleLbl.SetBounds(PAD, 308 + WarnOffsetY, Col2W, 18);
      FLsAdaptiveMaxMultComboBox.SetBounds(PAD, 328 + WarnOffsetY, Col2W, ROW_H);
    end;

    FLsSteady2xCapToggle.Visible := IsAdaptive;
    if IsAdaptive then
      FLsSteady2xCapToggle.SetBounds(RightColX, 308 + WarnOffsetY, Col2W, 24);
    FLsSmoothCadenceToggle.Visible := IsAdaptive;
    if IsAdaptive then
      FLsSmoothCadenceToggle.SetBounds(RightColX, 338 + WarnOffsetY, Col2W, 24);

    if Assigned(FLsOverridePresentModeToggle) then FLsOverridePresentModeToggle.Visible := False;
    if Assigned(FLsPreserveSwapchainToggle) then FLsPreserveSwapchainToggle.Visible := False;
    if Assigned(FLsPacingTitleLbl) then FLsPacingTitleLbl.Visible := False;
    if Assigned(FLsPacingComboBox) then FLsPacingComboBox.Visible := False;

    if IsAdaptive then
      FgH := 374 + WarnOffsetY
    else
      FgH := 312 + WarnOffsetY;

    FLsFrameGenCard.SetBounds(MARGIN, TopCardsBottom, CW, FgH);

    // Backing spatial scaling controls remain hidden (edited via TMakoSpatialDialog)
    if Assigned(FLsScalingEnableToggle) then FLsScalingEnableToggle.Visible := False;
    if Assigned(FLsScalingSupersamplingToggle) then FLsScalingSupersamplingToggle.Visible := False;

    // ── Card 2: Options (Full Width, 2 Rows x 4 Columns) ────────────────────
    ExtrasH := 134;
    ExtrasTop := TopCardsBottom + FgH + 8;
    if Assigned(FLsMakoExtrasCard) then
    begin
      FLsMakoExtrasCard.SetBounds(MARGIN, ExtrasTop, CW, ExtrasH);

      // Row 1: 4 Pipeline & Compatibility Toggles
      if Assigned(FLsMakoProvisionedToggle) then
        FLsMakoProvisionedToggle.SetBounds(PAD, 38, Col4W, 24);
      if Assigned(FLsMakoAntiLagToggle) then
        FLsMakoAntiLagToggle.SetBounds(PAD + Col4W + 12, 38, Col4W, 24);
      if Assigned(FLsMakoMailboxToggle) then
        FLsMakoMailboxToggle.SetBounds(PAD + (Col4W + 12) * 2, 38, Col4W, 24);
      if Assigned(FLsMakoSwapchainToggle) then
        FLsMakoSwapchainToggle.SetBounds(PAD + (Col4W + 12) * 3, 38, Col4W, 24);

      // Row 2: HDR Exposure | HDR Quality | Overlay + Config | Spatial Upscaling Button
      if Assigned(FLsMakoHdrExposureToggle) then
        FLsMakoHdrExposureToggle.SetBounds(PAD, 96, Col4W, 24);
      if Assigned(FLsMakoHdrQualityTitleLbl) then
        FLsMakoHdrQualityTitleLbl.SetBounds(PAD + Col4W + 12, 74, Col4W, 18);
      if Assigned(FLsMakoHdrQualityComboBox) then
        FLsMakoHdrQualityComboBox.SetBounds(PAD + Col4W + 12, 94, Col4W, ROW_H);

      OverlayCol3X := PAD + (Col4W + 12) * 2;
      if Assigned(FLsMakoOverlayToggle) then
      begin
        OverlayToggleW := FLsMakoOverlayToggle.GetOptimalWidth;
        if OverlayToggleW > Col4W - 40 then
          OverlayToggleW := Col4W - 40;
        FLsMakoOverlayToggle.SetBounds(OverlayCol3X, 96, OverlayToggleW, 24);
        if Assigned(FLsMakoOverlayConfigBtn) then
          FLsMakoOverlayConfigBtn.SetBounds(OverlayCol3X + OverlayToggleW + 8, 94, 32, 26);
      end
      else if Assigned(FLsMakoOverlayConfigBtn) then
        FLsMakoOverlayConfigBtn.SetBounds(OverlayCol3X, 94, 32, 26);

      SpatialCol4X := PAD + (Col4W + 12) * 3;
      if Assigned(FLsMakoSpatialConfigBtn) then
        FLsMakoSpatialConfigBtn.SetBounds(SpatialCol4X, 94, Col4W, ROW_H);

      // Backing overlay controls remain hidden (edited via TMakoOverlayDialog)
      if Assigned(FLsMakoOverlayStyleTitleLbl) then FLsMakoOverlayStyleTitleLbl.Visible := False;
      if Assigned(FLsMakoOverlayStyleComboBox) then FLsMakoOverlayStyleComboBox.Visible := False;
      if Assigned(FLsMakoOverlayPosTitleLbl) then FLsMakoOverlayPosTitleLbl.Visible := False;
      if Assigned(FLsMakoOverlayPosComboBox) then FLsMakoOverlayPosComboBox.Visible := False;
      if Assigned(FLsMakoOverlayBarPosComboBox) then FLsMakoOverlayBarPosComboBox.Visible := False;
      if Assigned(FLsMakoOverlaySizeTitleLbl) then FLsMakoOverlaySizeTitleLbl.Visible := False;
      if Assigned(FLsMakoOverlaySizeComboBox) then FLsMakoOverlaySizeComboBox.Visible := False;
      if Assigned(FLsMakoOverlayOpacityTitleLbl) then FLsMakoOverlayOpacityTitleLbl.Visible := False;
      if Assigned(FLsMakoOverlayOpacityTrackBar) then FLsMakoOverlayOpacityTrackBar.Visible := False;
      if Assigned(FLsMakoOverlayOpacityValueLabel) then FLsMakoOverlayOpacityValueLabel.Visible := False;
    end;

    CardTop := ExtrasTop + ExtrasH + 8;
    TotalH := CardTop + StatusCardH + 52 + MARGIN;
  end
  else if FInterpolationMethod = imAfmf then
  begin
    FLsDisabledNoticeLbl.Visible := False;
    FLsFrameGenCard.Visible := False;
    FLsSpatialCard.Visible := False;
    if Assigned(FLsMakoExtrasCard) then FLsMakoExtrasCard.Visible := False;

    if Assigned(FLsGpuTitleLbl) then FLsGpuTitleLbl.Visible := False;
    if Assigned(FLsGpuComboBox) then FLsGpuComboBox.Visible := False;
    if Assigned(FLsGpuHeadroomWarnLbl) then FLsGpuHeadroomWarnLbl.Visible := False;

    FAfmfPerfCard.Visible := True;
    FAfmfPacingCard.Visible := True;
    FAfmfOptCard.Visible := True;
    FAfmfDiagCard.Visible := True;

    AfmfGridW := CW;
    AfmfColW := (AfmfGridW - GAP) div 2;
    AfmfCol2X := MARGIN + AfmfColW + GAP;

    AfmfRow1H := 186;
    AfmfRow2H := 194;

    MinMiddleH := AfmfRow1H + GAP + AfmfRow2H;
    if AvailMiddleH < MinMiddleH then
    begin
      CardTop := TopCardsBottom + MinMiddleH + GAP;
      TotalH := CardTop + StatusCardH + MARGIN;
    end
    else
    begin
      ExtraH := AvailMiddleH - MinMiddleH;
      AfmfRow1H := AfmfRow1H + (ExtraH div 2);
      AfmfRow2H := AfmfRow2H + (ExtraH - (ExtraH div 2));
    end;

    // Row 1: Left = Performance, Right = Cadence & Pacing
    FAfmfPerfCard.SetBounds(MARGIN, TopCardsBottom, AfmfColW, AfmfRow1H);
    FAfmfPacingCard.SetBounds(AfmfCol2X, TopCardsBottom, AfmfColW, AfmfRow1H);

    // Row 2: Left = Optimizations & Pipeline, Right = Diagnostics
    FAfmfOptCard.SetBounds(MARGIN, TopCardsBottom + AfmfRow1H + GAP, AfmfColW, AfmfRow2H);
    FAfmfDiagCard.SetBounds(AfmfCol2X, TopCardsBottom + AfmfRow1H + GAP, AfmfColW, AfmfRow2H);

    // ── Position FAfmfPerfCard Controls ─────────────────────────────────────
    FAfmfPerfModeTitleLbl.SetBounds(PAD, 34, AfmfColW - 2 * PAD, 16);
    FAfmfPerfModeComboBox.SetBounds(PAD, 52, AfmfColW - 2 * PAD, ROW_H);

    FAfmfSearchModeTitleLbl.SetBounds(PAD, 84, AfmfColW - 2 * PAD, 16);
    FAfmfSearchModeComboBox.SetBounds(PAD, 102, AfmfColW - 2 * PAD, ROW_H);

    FAfmfFastMotionTitleLbl.SetBounds(PAD, 134, AfmfColW - 2 * PAD, 16);
    FAfmfFastMotionComboBox.SetBounds(PAD, 152, AfmfColW - 2 * PAD, ROW_H);

    // ── Position FAfmfPacingCard Controls ───────────────────────────────────
    FAfmfPacingToggle.SetBounds(PAD, 36, (AfmfColW - 2 * PAD) div 2 - 6, 24);
    FAfmfGovernorToggle.SetBounds(PAD + (AfmfColW - 2 * PAD) div 2 + 6, 36, (AfmfColW - 2 * PAD) div 2 - 6, 24);

    AfmfHalfW := (AfmfColW - 2 * PAD - 12) div 2;
    FAfmfMultiplierTitleLbl.SetBounds(PAD, 72, AfmfHalfW, 16);
    FAfmfMultiplierComboBox.SetBounds(PAD, 90, AfmfHalfW, ROW_H);

    FAfmfPresentModeTitleLbl.SetBounds(PAD + AfmfHalfW + 12, 72, AfmfColW - 2 * PAD - AfmfHalfW - 12, 16);
    FAfmfPresentModeComboBox.SetBounds(PAD + AfmfHalfW + 12, 90, AfmfColW - 2 * PAD - AfmfHalfW - 12, ROW_H);

    FAfmfMinFpsTitleLbl.SetBounds(PAD, 126, AfmfColW - 2 * PAD, 16);
    FAfmfMinFpsTrackBar.SetBounds(PAD, 146, AfmfColW - 2 * PAD - 75, ROW_H);
    FAfmfMinFpsValueLabel.SetBounds(AfmfColW - PAD - 70, 150, 70, 20);

    // ── Position FAfmfOptCard Controls ──────────────────────────────────────
    FAfmfHudDetectToggle.SetBounds(PAD, 34, (AfmfColW - 2 * PAD) div 2 - 6, 24);
    FAfmfGamescopeToggle.SetBounds(PAD + (AfmfColW - 2 * PAD) div 2 + 6, 34, (AfmfColW - 2 * PAD) div 2 - 6, 24);

    FAfmfDirectIngestToggle.SetBounds(PAD, 66, (AfmfColW - 2 * PAD) div 2 - 6, 24);
    FAfmfDirectOutputToggle.SetBounds(PAD + (AfmfColW - 2 * PAD) div 2 + 6, 66, (AfmfColW - 2 * PAD) div 2 - 6, 24);

    FAfmfAsyncToggle.SetBounds(PAD, 98, AfmfColW - 2 * PAD, 24);

    FAfmfStaticSadTitleLbl.SetBounds(PAD, 132, AfmfColW - 2 * PAD, 16);
    FAfmfStaticSadTrackBar.SetBounds(PAD, 152, AfmfColW - 2 * PAD - 75, ROW_H);
    FAfmfStaticSadValueLabel.SetBounds(AfmfColW - PAD - 70, 156, 70, 20);

    // ── Position FAfmfDiagCard Controls ─────────────────────────────────────
    FAfmfLogTitleLbl.SetBounds(PAD, 34, AfmfColW - 2 * PAD, 16);
    FAfmfLogComboBox.SetBounds(PAD, 52, AfmfColW - 2 * PAD, ROW_H);

    FAfmfProfileToggle.SetBounds(PAD, 96, AfmfColW - 2 * PAD, 24);
  end;

  if FInterpolationMethod <> imAfmf then
  begin
    if Assigned(FAfmfPerfCard) then FAfmfPerfCard.Visible := False;
    if Assigned(FAfmfPacingCard) then FAfmfPacingCard.Visible := False;
    if Assigned(FAfmfOptCard) then FAfmfOptCard.Visible := False;
    if Assigned(FAfmfDiagCard) then FAfmfDiagCard.Visible := False;
  end
  else
  begin
    // AFMF hides all Lossless DLL / Assistant / MAKO note controls
    if Assigned(FLsDllTitleLbl) then FLsDllTitleLbl.Visible := False;
    if Assigned(FLsDllPathEdit) then FLsDllPathEdit.Visible := False;
    if Assigned(FLsBrowseDllBtn) then FLsBrowseDllBtn.Visible := False;
    if Assigned(FLsDllStatusLabel) then FLsDllStatusLabel.Visible := False;
    if Assigned(FLsLsfgAssistantBtn) then FLsLsfgAssistantBtn.Visible := False;
    if Assigned(FLsMakoNoteLabel) then FLsMakoNoteLabel.Visible := False;
  end;

  // ── Card 3: Software Status (Hidden; versions live on Home tab) ──────────
  if Assigned(FLsStatusCard) then
    FLsStatusCard.Visible := False;

  FLsBgPanel.SetBounds(0, 0, W, Max(FLsScrollBox.ClientHeight, TotalH));
  finally
    if Assigned(FLsBgPanel) then
    begin
      {$IFDEF LCLqt6}
      if FLsBgPanel.HandleAllocated then
        QWidget_setUpdatesEnabled(TQtWidget(FLsBgPanel.Handle).Widget, True);
      {$ENDIF}
      FLsBgPanel.EnableAutoSizing;
    end;
  end;
end;

procedure TLosslessScalingTabHelper.UpdateDllStatus;
var
  P: string;
  SS: WideString;
  IsValid: Boolean;
  IsDark: Boolean;
  Details: string;
begin
  if not Assigned(FLsDllPathEdit) then Exit;
  P := Trim(FLsDllPathEdit.Text);
  IsValid := (P <> '') and FileExists(P);
  IsDark := (CurrentTheme = tmDark);
  
  if IsValid then
  begin
    if IsDark then
      SS := 'QLineEdit { background-color: rgb(20, 36, 30); color: rgb(240, 250, 242); border: 1px solid rgb(42, 105, 66); border-radius: 4px; padding: 2px 6px; font-family: "DejaVu Sans Mono", monospace; font-size: 13px; selection-background-color: rgb(48, 190, 240); selection-color: rgb(0, 0, 0); } ' +
            'QLineEdit:focus { border: 1px solid rgb(55, 140, 88); }'
    else
      SS := 'QLineEdit { background-color: rgb(240, 248, 242); color: rgb(0, 80, 20); border: 1px solid rgb(80, 150, 100); border-radius: 4px; padding: 2px 6px; font-family: "DejaVu Sans Mono", monospace; font-size: 13px; }';
      
    if Assigned(FLsDllStatusLabel) then
    begin
      FLsDllStatusLabel.Caption := '● DLL file located';
      FLsDllStatusLabel.Font.Color := CLR_TEXT_SUCCESS;
      FLsDllStatusLabel.Visible := False;
    end;
  end
  else
  begin
    if IsDark then
      SS := 'QLineEdit { background-color: rgb(48, 20, 24); color: rgb(255, 210, 210); border: 1px solid rgb(160, 45, 55); border-radius: 4px; padding: 2px 6px; font-family: "DejaVu Sans Mono", monospace; font-size: 13px; selection-background-color: rgb(48, 190, 240); selection-color: rgb(0, 0, 0); } ' +
            'QLineEdit:focus { border: 1px solid rgb(220, 60, 70); }'
    else
      SS := 'QLineEdit { background-color: rgb(255, 235, 235); color: rgb(180, 20, 20); border: 1px solid rgb(200, 60, 60); border-radius: 4px; padding: 2px 6px; font-family: "DejaVu Sans Mono", monospace; font-size: 13px; }';
      
    if Assigned(FLsDllStatusLabel) then
    begin
      if FInterpolationMethod = imLsfg then
        FLsDllStatusLabel.Caption := '● Switch Lossless Scaling to lsfg-vk beta branch in Steam'
      else
        FLsDllStatusLabel.Caption := '● Install Lossless scaling on steam or point the correct file path';
      FLsDllStatusLabel.Font.Color := RGBToColor(255, 90, 95);
      FLsDllStatusLabel.Visible := False;
    end;
  end;
  if FLsDllPathEdit.HandleAllocated then
  begin
    if (FLastDllValid <> Ord(IsValid)) or (FLastDllTheme <> CurrentTheme) then
    begin
      QWidget_setStyleSheet(TQtWidget(FLsDllPathEdit.Handle).Widget, @SS);
      FLastDllValid := Ord(IsValid);
      FLastDllTheme := CurrentTheme;
    end;
    FLsDllPathEdit.SelStart := 0;
    FLsDllPathEdit.SelLength := 0;
  end;
  UpdateStatusCard;
end;

procedure TLosslessScalingTabHelper.UpdateEngineStatus;
var
  InstalledVer, MakoLib, SS: string;
  HasLib, IsDark: Boolean;
begin
  if not Assigned(FLsEngineStatusLabel) then Exit;
  if Assigned(FLsCheckUpdatesBtn) then FLsCheckUpdatesBtn.Visible := False;

  MakoLib := GetMakoLibraryPath;
  HasLib := (MakoLib <> '') and FileExists(MakoLib);
  IsDark := (CurrentTheme = tmDark);

  if Assigned(FLsMakoPathEdit) then
  begin
    if HasLib then
      FLsMakoPathEdit.Text := MakoLib
    else
      FLsMakoPathEdit.Text := '';
    if FLsMakoPathEdit.HandleAllocated then
    begin
      if IsDark then
        SS := 'QLineEdit { background-color: rgb(35, 30, 42); color: rgb(240, 240, 240); border: 1px solid rgb(60, 52, 75); border-radius: 4px; padding: 2px 6px; font-family: "DejaVu Sans Mono", monospace; font-size: 13px; }'
      else
        SS := 'QLineEdit { background-color: rgb(255, 235, 235); color: rgb(180, 20, 20); border: 1px solid rgb(200, 60, 60); border-radius: 4px; padding: 2px 6px; font-family: "DejaVu Sans Mono", monospace; font-size: 13px; }';
      QWidget_setStyleSheet(TQtWidget(FLsMakoPathEdit.Handle).Widget, @SS);
      FLsMakoPathEdit.SelStart := 0;
      FLsMakoPathEdit.SelLength := 0;
    end;
  end;

  InstalledVer := GetMakoInstalledVersion;
  while (InstalledVer <> '') and (InstalledVer[1] in ['v', 'V']) do
    Delete(InstalledVer, 1, 1);

  if InstalledVer <> '' then
  begin
    if FMakoUpdateAvailable and (FMakoRemoteVer <> '') and (FMakoRemoteVer <> InstalledVer) then
    begin
      FLsEngineStatusLabel.Caption := InstalledVer + ' → ' + FMakoRemoteVer;
      FLsEngineStatusLabel.Font.Color := $0044AAFF;
      FLsEngineStatusLabel.Hint := MakoLib;
      FLsEngineStatusLabel.ShowHint := (MakoLib <> '');
      if Assigned(FLsInstallBtn) then
      begin
        FLsInstallBtn.Caption := 'Install update';
        FLsInstallBtn.Visible := True;
        FLsInstallBtn.Enabled := True;
      end;
    end
    else
    begin
      if FMakoUpdateAvailable and (FMakoRemoteVer = InstalledVer) then
        FMakoUpdateAvailable := False;
      FLsEngineStatusLabel.Caption := InstalledVer;
      FLsEngineStatusLabel.Font.Color := $00F0BE30;
      FLsEngineStatusLabel.Hint := MakoLib;
      FLsEngineStatusLabel.ShowHint := (MakoLib <> '');
      if Assigned(FLsInstallBtn) then FLsInstallBtn.Visible := False;
    end;

    // Check in background if an update is available so 'Install update' can appear
    if not FCheckingUpdate and not FUpdateCheckedThisSession then
    begin
      FCheckingUpdate := True;
      FUpdateCheckedThisSession := True;
      TMakoCheckUpdateThread.Create(Self).Start;
    end;
  end
  else if IsMakoInstalled then
  begin
    FLsEngineStatusLabel.Caption := 'Installed';
    FLsEngineStatusLabel.Font.Color := $00F0BE30;
    FLsEngineStatusLabel.Hint := MakoLib;
    FLsEngineStatusLabel.ShowHint := (MakoLib <> '');
    if Assigned(FLsInstallBtn) then FLsInstallBtn.Visible := False;
  end
  else
  begin
    FLsEngineStatusLabel.Caption := 'Not installed';
    FLsEngineStatusLabel.Font.Color := RGBToColor(255, 90, 95);
    FLsEngineStatusLabel.Hint := '';
    FLsEngineStatusLabel.ShowHint := False;
    if Assigned(FLsInstallBtn) then
    begin
      FLsInstallBtn.Caption := 'Install MAKO';
      FLsInstallBtn.Visible := True;
      FLsInstallBtn.Enabled := True;
    end;
  end;

  if not FLsfgCheckingUpdate and not FLsfgUpdateCheckedThisSession then
  begin
    FLsfgCheckingUpdate := True;
    FLsfgUpdateCheckedThisSession := True;
    TLsfgVkCheckUpdateThread.Create(Self).Start;
  end;

  if not FAfmfCheckingUpdate and not FAfmfUpdateCheckedThisSession then
  begin
    FAfmfCheckingUpdate := True;
    FAfmfUpdateCheckedThisSession := True;
    TAfmfCheckUpdateThread.Create(Self).Start;
  end;

  UpdateStatusCard;
end;

procedure TLosslessScalingTabHelper.CheckUpdatesClick(Sender: TObject);
var
  LocalVer, RemoteVer, DownloadUrl: string;
begin
  LocalVer := GetMakoInstalledVersion;
  RemoteVer := GetMakoLatestRemoteVersion(DownloadUrl);

  if RemoteVer = '' then
  begin
    FLsEngineStatusLabel.Caption := '● Could not check for updates (GitHub offline/rate-limited)';
    FLsEngineStatusLabel.Font.Color := CLR_TEXT_MUTED;
    Exit;
  end;

  while (LocalVer <> '') and (LocalVer[1] in ['v', 'V']) do
    Delete(LocalVer, 1, 1);
  while (RemoteVer <> '') and (RemoteVer[1] in ['v', 'V']) do
    Delete(RemoteVer, 1, 1);

  if (LocalVer <> '') and (RemoteVer <> '') and (CompareVersions(RemoteVer, LocalVer) <= 0) then
  begin
    FMakoUpdateAvailable := False;
    FMakoRemoteVer := RemoteVer;
    FLsEngineStatusLabel.Caption := '● MAKO ' + LocalVer + ' is up to date';
    FLsEngineStatusLabel.Font.Color := CLR_TEXT_SUCCESS;
    if Assigned(FLsInstallBtn) then FLsInstallBtn.Visible := False;
    UpdateStatusCard;
    if Assigned(FForm) and (FForm is Tgoverlayform) then
      Tgoverlayform(FForm).RefreshHomeMakoStatus;
  end
  else if (LocalVer <> '') and (RemoteVer <> '') and (CompareVersions(RemoteVer, LocalVer) > 0) then
  begin
    FMakoUpdateAvailable := True;
    FMakoRemoteVer := RemoteVer;
    FLsEngineStatusLabel.Caption := LocalVer + ' → ' + RemoteVer;
    FLsEngineStatusLabel.Font.Color := $0044AAFF;
    if Assigned(FLsInstallBtn) then
    begin
      FLsInstallBtn.Caption := 'Install update';
      FLsInstallBtn.Visible := True;
      FLsInstallBtn.Enabled := True;
    end;
    UpdateStatusCard;
    if Assigned(FForm) and (FForm is Tgoverlayform) then
      Tgoverlayform(FForm).RefreshHomeMakoStatus;
    ReflowLosslessScalingTab(FLsScrollBox.ClientWidth);
  end
  else if (LocalVer = '') and (RemoteVer <> '') then
  begin
    FLsEngineStatusLabel.Caption := '● Latest release is ' + RemoteVer + ' (Click Install)';
    FLsEngineStatusLabel.Font.Color := CLR_TEXT_ACCENT;
    if Assigned(FLsInstallBtn) then
    begin
      FLsInstallBtn.Caption := 'Install MAKO';
      FLsInstallBtn.Visible := True;
      FLsInstallBtn.Enabled := True;
    end;
    UpdateStatusCard;
    ReflowLosslessScalingTab(FLsScrollBox.ClientWidth);
  end
  else
  begin
    FLsEngineStatusLabel.Caption := '● MAKO ' + LocalVer;
    FLsEngineStatusLabel.Font.Color := CLR_TEXT_SUCCESS;
    if Assigned(FLsInstallBtn) then FLsInstallBtn.Visible := False;
    UpdateStatusCard;
  end;
end;

procedure TLosslessScalingTabHelper.InstallMakoClick(Sender: TObject);
begin
  FLsInstallBtn.Enabled := False;
  FLsCheckUpdatesBtn.Enabled := False;
  FLsProgressBar.Position := 0;
  FLsProgressBar.Visible := True;
  FLsProgressLabel.Caption := 'Starting MAKO installation...';
  FLsProgressLabel.Visible := True;
  ReflowLosslessScalingTab(FLsScrollBox.ClientWidth);
  TMakoInstallThread.Create(Self).Start;
end;

procedure TLosslessScalingTabHelper.InstallLsfgClick(Sender: TObject);
begin
  if Assigned(FLsLsfgInstallBtn) then
    FLsLsfgInstallBtn.Enabled := False;
  if Assigned(FLsProgressBar) then
  begin
    FLsProgressBar.Position := 0;
    FLsProgressBar.Visible := True;
  end;
  if Assigned(FLsProgressLabel) then
  begin
    FLsProgressLabel.Caption := 'Starting lsfg-vk installation...';
    FLsProgressLabel.Visible := True;
  end;
  ReflowLosslessScalingTab(FLsScrollBox.ClientWidth);
  TLsfgVkInstallThread.Create(Self).Start;
end;

procedure TLosslessScalingTabHelper.FgModeChange(Sender: TObject);
begin
  UpdateControlsEnabled;
  ReflowLosslessScalingTab(FLsScrollBox.ClientWidth);
  ControlStateChange(Sender);
end;

procedure TLosslessScalingTabHelper.FgModelChange(Sender: TObject);
begin
  if Assigned(FLsFgModelComboBox) and Assigned(FLsPerfModeCheckBox) then
  begin
    if FLsFgModelComboBox.ItemIndex = 2 then
      FLsPerfModeCheckBox.Checked := False
    else if FLsFgModelComboBox.ItemIndex = 3 then
      FLsPerfModeCheckBox.Checked := True;
  end;
  UpdateControlsEnabled;
  UpdateStatusCard;
  ControlStateChange(Sender);
end;

procedure TLosslessScalingTabHelper.MakoOverlayStyleChange(Sender: TObject);
begin
  UpdateControlsEnabled;
  if Assigned(FLsScrollBox) then
    ReflowLosslessScalingTab(FLsScrollBox.ClientWidth);
  ControlStateChange(Sender);
end;

procedure TLosslessScalingTabHelper.MakoOverlayOpacityChange(Sender: TObject);
begin
  if Assigned(FLsMakoOverlayOpacityValueLabel) and Assigned(FLsMakoOverlayOpacityTrackBar) then
    FLsMakoOverlayOpacityValueLabel.Caption := IntToStr(FLsMakoOverlayOpacityTrackBar.Position) + '%';
  ControlStateChange(Sender);
end;

procedure TLosslessScalingTabHelper.MakoOverlayConfigBtnClick(Sender: TObject);
var
  Settings: TMakoOverlaySettings;
begin
  if Assigned(FLsMakoOverlayStyleComboBox) then
    Settings.StyleIndex := FLsMakoOverlayStyleComboBox.ItemIndex
  else
    Settings.StyleIndex := 0;

  if Assigned(FLsMakoOverlayPosComboBox) then
    Settings.PosIndex := FLsMakoOverlayPosComboBox.ItemIndex
  else
    Settings.PosIndex := 0;

  if Assigned(FLsMakoOverlayBarPosComboBox) then
    Settings.BarPosIndex := FLsMakoOverlayBarPosComboBox.ItemIndex
  else
    Settings.BarPosIndex := 0;

  if Assigned(FLsMakoOverlaySizeComboBox) then
    Settings.SizeIndex := FLsMakoOverlaySizeComboBox.ItemIndex
  else
    Settings.SizeIndex := 1;

  if Assigned(FLsMakoOverlayOpacityTrackBar) then
    Settings.Opacity := FLsMakoOverlayOpacityTrackBar.Position
  else
    Settings.Opacity := 100;

  if ShowMakoOverlayDialog(FForm, Settings) then
  begin
    if Assigned(FLsMakoOverlayStyleComboBox) and
       (Settings.StyleIndex >= 0) and (Settings.StyleIndex < FLsMakoOverlayStyleComboBox.Items.Count) then
      FLsMakoOverlayStyleComboBox.ItemIndex := Settings.StyleIndex;

    if Assigned(FLsMakoOverlayPosComboBox) and
       (Settings.PosIndex >= 0) and (Settings.PosIndex < FLsMakoOverlayPosComboBox.Items.Count) then
      FLsMakoOverlayPosComboBox.ItemIndex := Settings.PosIndex;

    if Assigned(FLsMakoOverlayBarPosComboBox) and
       (Settings.BarPosIndex >= 0) and (Settings.BarPosIndex < FLsMakoOverlayBarPosComboBox.Items.Count) then
      FLsMakoOverlayBarPosComboBox.ItemIndex := Settings.BarPosIndex;

    if Assigned(FLsMakoOverlaySizeComboBox) and
       (Settings.SizeIndex >= 0) and (Settings.SizeIndex < FLsMakoOverlaySizeComboBox.Items.Count) then
      FLsMakoOverlaySizeComboBox.ItemIndex := Settings.SizeIndex;

    if Assigned(FLsMakoOverlayOpacityTrackBar) then
      FLsMakoOverlayOpacityTrackBar.Position := Settings.Opacity;
    if Assigned(FLsMakoOverlayOpacityValueLabel) then
      FLsMakoOverlayOpacityValueLabel.Caption := IntToStr(Settings.Opacity) + '%';

    UpdateControlsEnabled;
    ControlStateChange(Sender);
  end;
end;

procedure TLosslessScalingTabHelper.UpdateMakoSpatialButtonState;
var
  Idx: Integer;
  ScalingName, FactorStr, SharpStr, SsStr: string;
begin
  if not Assigned(FLsMakoSpatialConfigBtn) then Exit;

  if Assigned(FLsScalingMethodComboBox) then
    Idx := FLsScalingMethodComboBox.ItemIndex
  else
    Idx := 0;

  case Idx of
    1: begin
         FLsMakoSpatialConfigBtn.Caption := '⚙ Spatial: LS1 Q';
         ScalingName := 'LS1 Quality (AI)';
       end;
    2: begin
         FLsMakoSpatialConfigBtn.Caption := '⚙ Spatial: LS1 P';
         ScalingName := 'LS1 Performance (AI)';
       end;
    3: begin
         FLsMakoSpatialConfigBtn.Caption := '⚙ Spatial: MAKO';
         ScalingName := 'MAKO Scaler (Fast)';
       end;
    4: begin
         FLsMakoSpatialConfigBtn.Caption := '⚙ Spatial: Native';
         ScalingName := 'Native (Pass-through)';
       end;
  else
    begin
      FLsMakoSpatialConfigBtn.Caption := '⚙ Spatial: Off';
      ScalingName := '';
    end;
  end;

  if Idx <= 0 then
    FLsMakoSpatialConfigBtn.Hint := 'Spatial Upscaling: Disabled — click to configure'
  else
  begin
    if Assigned(FLsScalingFactorTrackBar) then
      FactorStr := StringReplace(FormatFloat('0.00', FLsScalingFactorTrackBar.Position / 100.0), ',', '.', [rfReplaceAll]) + 'x'
    else
      FactorStr := '1.50x';
    if Assigned(FLsScalingSharpnessTrackBar) then
      SharpStr := StringReplace(FormatFloat('0.00', FLsScalingSharpnessTrackBar.Position / 100.0), ',', '.', [rfReplaceAll])
    else
      SharpStr := '0.80';
    if Assigned(FLsScalingSupersamplingCheckBox) and FLsScalingSupersamplingCheckBox.Checked then
      SsStr := 'On'
    else
      SsStr := 'Off';
    FLsMakoSpatialConfigBtn.Hint := Format('Spatial Upscaling: %s | Factor: %s | Sharpness: %s | Quality Supersampling: %s',
      [ScalingName, FactorStr, SharpStr, SsStr]);
  end;
end;

procedure TLosslessScalingTabHelper.MakoSpatialConfigBtnClick(Sender: TObject);
var
  Settings: TMakoSpatialSettings;
begin
  if Assigned(FLsScalingMethodComboBox) then
    Settings.MethodIndex := FLsScalingMethodComboBox.ItemIndex
  else
    Settings.MethodIndex := 0;

  if Assigned(FLsScalingFactorTrackBar) then
    Settings.FactorPos := FLsScalingFactorTrackBar.Position
  else
    Settings.FactorPos := 150;

  if Assigned(FLsScalingSharpnessTrackBar) then
    Settings.SharpnessPos := FLsScalingSharpnessTrackBar.Position
  else
    Settings.SharpnessPos := 80;

  if Assigned(FLsScalingSupersamplingCheckBox) then
    Settings.Supersampling := FLsScalingSupersamplingCheckBox.Checked
  else
    Settings.Supersampling := False;

  if ShowMakoSpatialDialog(FForm, Settings) then
  begin
    if Assigned(FLsScalingMethodComboBox) and
       (Settings.MethodIndex >= 0) and (Settings.MethodIndex < FLsScalingMethodComboBox.Items.Count) then
      FLsScalingMethodComboBox.ItemIndex := Settings.MethodIndex;

    if Assigned(FLsScalingEnableCheckBox) then
      FLsScalingEnableCheckBox.Checked := (Settings.MethodIndex > 0);
    if Assigned(FLsScalingEnableToggle) then
      FLsScalingEnableToggle.Checked := (Settings.MethodIndex > 0);

    if Assigned(FLsScalingFactorTrackBar) then
      FLsScalingFactorTrackBar.Position := Settings.FactorPos;
    if Assigned(FLsScalingFactorValueLabel) then
      FLsScalingFactorValueLabel.Caption := StringReplace(FormatFloat('0.00', Settings.FactorPos / 100.0), ',', '.', [rfReplaceAll]) + 'x';

    if Assigned(FLsScalingSharpnessTrackBar) then
      FLsScalingSharpnessTrackBar.Position := Settings.SharpnessPos;
    if Assigned(FLsScalingSharpnessValueLabel) then
      FLsScalingSharpnessValueLabel.Caption := StringReplace(FormatFloat('0.00', Settings.SharpnessPos / 100.0), ',', '.', [rfReplaceAll]);

    if Assigned(FLsScalingSupersamplingCheckBox) then
      FLsScalingSupersamplingCheckBox.Checked := Settings.Supersampling;
    if Assigned(FLsScalingSupersamplingToggle) then
      FLsScalingSupersamplingToggle.SyncFromLinked;

    UpdateMakoSpatialButtonState;
    UpdateStatusCard;
    UpdateControlsEnabled;
    ControlStateChange(FLsScalingMethodComboBox);
  end;
end;

procedure TLosslessScalingTabHelper.TargetFpsChange(Sender: TObject);
begin
  if Assigned(FLsTargetFpsValueLabel) and Assigned(FLsTargetFpsTrackBar) then
    FLsTargetFpsValueLabel.Caption := IntToStr(FLsTargetFpsTrackBar.Position) + ' FPS';
  ControlStateChange(Sender);
end;

procedure TLosslessScalingTabHelper.BaseFpsCapChange(Sender: TObject);
begin
  if Assigned(FLsBaseFpsCapValueLabel) and Assigned(FLsBaseFpsCapTrackBar) then
  begin
    if FLsBaseFpsCapTrackBar.Position = 0 then
      FLsBaseFpsCapValueLabel.Caption := 'Disabled'
    else
      FLsBaseFpsCapValueLabel.Caption := IntToStr(FLsBaseFpsCapTrackBar.Position) + ' FPS';
  end;
  ControlStateChange(Sender);
end;

procedure TLosslessScalingTabHelper.RefreshThresholdChange(Sender: TObject);
begin
  if Assigned(FLsRefreshThresholdValueLabel) and Assigned(FLsRefreshThresholdTrackBar) then
  begin
    if FLsRefreshThresholdTrackBar.Position = 0 then
      FLsRefreshThresholdValueLabel.Caption := 'Disabled'
    else
      FLsRefreshThresholdValueLabel.Caption := IntToStr(FLsRefreshThresholdTrackBar.Position) + ' Hz';
  end;
  ControlStateChange(Sender);
end;

procedure TLosslessScalingTabHelper.ScalingFactorChange(Sender: TObject);
begin
  if Assigned(FLsScalingFactorValueLabel) and Assigned(FLsScalingFactorTrackBar) then
    FLsScalingFactorValueLabel.Caption := FormatFloat('0.00', FLsScalingFactorTrackBar.Position / 100.0) + 'x';
  ControlStateChange(Sender);
end;

procedure TLosslessScalingTabHelper.ScalingSharpnessChange(Sender: TObject);
begin
  if Assigned(FLsScalingSharpnessValueLabel) and Assigned(FLsScalingSharpnessTrackBar) then
    FLsScalingSharpnessValueLabel.Caption := FormatFloat('0.00', FLsScalingSharpnessTrackBar.Position / 100.0);
  ControlStateChange(Sender);
end;

procedure TLosslessScalingTabHelper.UpdateControlsEnabled;
var
  FgActive, ScalingActive, AdaptiveActive, MakoFgSelected, OverlayOn, IsBarStyle: Boolean;
begin
  AdaptiveActive := (FInterpolationMethod = imMako) and Assigned(FLsFgModeComboBox) and (FLsFgModeComboBox.ItemIndex = 1);
  FgActive := (FInterpolationMethod in [imLsfg, imMako]);
  MakoFgSelected := (FInterpolationMethod = imMako) and ((not Assigned(FLsFgModelComboBox)) or (FLsFgModelComboBox.ItemIndex = 0));
  OverlayOn := (FInterpolationMethod = imMako) and Assigned(FLsMakoOverlayCheckBox) and FLsMakoOverlayCheckBox.Checked;
  IsBarStyle := Assigned(FLsMakoOverlayStyleComboBox) and (FLsMakoOverlayStyleComboBox.ItemIndex = 1);
  ScalingActive := Assigned(FLsScalingMethodComboBox) and (FLsScalingMethodComboBox.ItemIndex > 0);
  if Assigned(FLsScalingEnableCheckBox) then
    FLsScalingEnableCheckBox.Checked := ScalingActive;
  if Assigned(FLsScalingEnableToggle) then
    FLsScalingEnableToggle.Checked := ScalingActive;

  // Frame Gen Mode (MAKO only)
  if Assigned(FLsFgModeTitleLbl) then
  begin
    FLsFgModeTitleLbl.Enabled := FgActive;
    FLsFgModeTitleLbl.Visible := (FInterpolationMethod = imMako);
  end;
  if Assigned(FLsFgModeComboBox) then
  begin
    FLsFgModeComboBox.Enabled := FgActive;
    FLsFgModeComboBox.Visible := (FInterpolationMethod = imMako);
  end;

  if Assigned(FLsFgModelTitleLbl) then
  begin
    FLsFgModelTitleLbl.Enabled := FgActive;
    FLsFgModelTitleLbl.Visible := (FInterpolationMethod = imMako);
  end;
  if Assigned(FLsFgModelComboBox) then
  begin
    FLsFgModelComboBox.Enabled := FgActive;
    FLsFgModelComboBox.Visible := (FInterpolationMethod = imMako);
  end;
  if Assigned(FLsMakoFgModeTitleLbl) then
  begin
    FLsMakoFgModeTitleLbl.Enabled := MakoFgSelected;
    FLsMakoFgModeTitleLbl.Visible := (FInterpolationMethod = imMako);
  end;
  if Assigned(FLsMakoFgModeComboBox) then
  begin
    FLsMakoFgModeComboBox.Enabled := MakoFgSelected;
    FLsMakoFgModeComboBox.Visible := (FInterpolationMethod = imMako);
  end;

  if Assigned(FLsMakoExtrasCard) then
    FLsMakoExtrasCard.Visible := (FInterpolationMethod = imMako);
  if Assigned(FLsMakoProvisionedToggle) then
  begin
    FLsMakoProvisionedToggle.Enabled := (FInterpolationMethod = imMako);
    FLsMakoProvisionedToggle.SyncFromLinked;
  end;
  if Assigned(FLsMakoHdrExposureToggle) then
  begin
    FLsMakoHdrExposureToggle.Enabled := (FInterpolationMethod = imMako);
    FLsMakoHdrExposureToggle.SyncFromLinked;
  end;
  if Assigned(FLsMakoAntiLagToggle) then
  begin
    FLsMakoAntiLagToggle.Enabled := (FInterpolationMethod = imMako);
    FLsMakoAntiLagToggle.SyncFromLinked;
  end;
  if Assigned(FLsMakoOverlayToggle) then
  begin
    FLsMakoOverlayToggle.Enabled := (FInterpolationMethod = imMako);
    FLsMakoOverlayToggle.SyncFromLinked;
  end;
  if Assigned(FLsMakoOverlayConfigBtn) then
  begin
    FLsMakoOverlayConfigBtn.Visible := (FInterpolationMethod = imMako);
    FLsMakoOverlayConfigBtn.Enabled := OverlayOn;
  end;
  if Assigned(FLsMakoSpatialConfigBtn) then
  begin
    FLsMakoSpatialConfigBtn.Visible := (FInterpolationMethod = imMako);
    FLsMakoSpatialConfigBtn.Enabled := (FInterpolationMethod = imMako);
  end;
  if Assigned(FLsMakoMailboxToggle) then
  begin
    FLsMakoMailboxToggle.Enabled := (FInterpolationMethod = imMako);
    FLsMakoMailboxToggle.SyncFromLinked;
  end;
  if Assigned(FLsMakoSwapchainToggle) then
  begin
    FLsMakoSwapchainToggle.Enabled := (FInterpolationMethod = imMako);
    FLsMakoSwapchainToggle.SyncFromLinked;
  end;
  if Assigned(FLsMakoHdrQualityTitleLbl) then FLsMakoHdrQualityTitleLbl.Enabled := (FInterpolationMethod = imMako);
  if Assigned(FLsMakoHdrQualityComboBox) then FLsMakoHdrQualityComboBox.Enabled := (FInterpolationMethod = imMako);
  // Backing overlay controls stay hidden (configured via TMakoOverlayDialog)
  if Assigned(FLsMakoOverlayStyleTitleLbl) then FLsMakoOverlayStyleTitleLbl.Visible := False;
  if Assigned(FLsMakoOverlayStyleComboBox) then FLsMakoOverlayStyleComboBox.Visible := False;
  if Assigned(FLsMakoOverlayPosTitleLbl) then FLsMakoOverlayPosTitleLbl.Visible := False;
  if Assigned(FLsMakoOverlayPosComboBox) then FLsMakoOverlayPosComboBox.Visible := False;
  if Assigned(FLsMakoOverlayBarPosComboBox) then FLsMakoOverlayBarPosComboBox.Visible := False;
  if Assigned(FLsMakoOverlaySizeTitleLbl) then FLsMakoOverlaySizeTitleLbl.Visible := False;
  if Assigned(FLsMakoOverlaySizeComboBox) then FLsMakoOverlaySizeComboBox.Visible := False;
  if Assigned(FLsMakoOverlayOpacityTitleLbl) then FLsMakoOverlayOpacityTitleLbl.Visible := False;
  if Assigned(FLsMakoOverlayOpacityTrackBar) then FLsMakoOverlayOpacityTrackBar.Visible := False;
  if Assigned(FLsMakoOverlayOpacityValueLabel) then FLsMakoOverlayOpacityValueLabel.Visible := False;

  // Multiplier vs Target FPS
  if Assigned(FLsMultiplierTitleLbl) then
  begin
    FLsMultiplierTitleLbl.Enabled := FgActive and not AdaptiveActive;
    FLsMultiplierTitleLbl.Visible := (FInterpolationMethod = imLsfg) or ((FInterpolationMethod = imMako) and not AdaptiveActive);
  end;
  if Assigned(FLsMultiplierTrackBar) then
  begin
    FLsMultiplierTrackBar.Enabled := FgActive and not AdaptiveActive;
    FLsMultiplierTrackBar.Visible := (FInterpolationMethod = imLsfg) or ((FInterpolationMethod = imMako) and not AdaptiveActive);
    if FgActive and not AdaptiveActive then
      FLsMultiplierTrackBar.BringToFront;
  end;
  if Assigned(FLsMultiplierValueLabel) then
  begin
    FLsMultiplierValueLabel.Enabled := FgActive and not AdaptiveActive;
    FLsMultiplierValueLabel.Visible := (FInterpolationMethod = imLsfg) or ((FInterpolationMethod = imMako) and not AdaptiveActive);
  end;

  if Assigned(FLsTargetFpsTitleLbl) then
  begin
    FLsTargetFpsTitleLbl.Enabled := AdaptiveActive;
    FLsTargetFpsTitleLbl.Visible := (FInterpolationMethod = imMako) and AdaptiveActive;
  end;
  if Assigned(FLsTargetFpsTrackBar) then
  begin
    FLsTargetFpsTrackBar.Enabled := AdaptiveActive;
    FLsTargetFpsTrackBar.Visible := (FInterpolationMethod = imMako) and AdaptiveActive;
    if AdaptiveActive then
      FLsTargetFpsTrackBar.BringToFront;
  end;
  if Assigned(FLsTargetFpsValueLabel) then
  begin
    FLsTargetFpsValueLabel.Enabled := AdaptiveActive;
    FLsTargetFpsValueLabel.Visible := (FInterpolationMethod = imMako) and AdaptiveActive;
  end;
  if Assigned(FLsAdaptiveMaxMultTitleLbl) then
  begin
    FLsAdaptiveMaxMultTitleLbl.Enabled := AdaptiveActive;
    FLsAdaptiveMaxMultTitleLbl.Visible := (FInterpolationMethod = imMako) and AdaptiveActive;
  end;
  if Assigned(FLsAdaptiveMaxMultComboBox) then
  begin
    FLsAdaptiveMaxMultComboBox.Enabled := AdaptiveActive;
    FLsAdaptiveMaxMultComboBox.Visible := (FInterpolationMethod = imMako) and AdaptiveActive;
  end;
  if Assigned(FLsSteady2xCapCheckBox) then
  begin
    FLsSteady2xCapCheckBox.Enabled := AdaptiveActive;
    FLsSteady2xCapCheckBox.Visible := False;
  end;
  if Assigned(FLsSteady2xCapToggle) then
  begin
    FLsSteady2xCapToggle.Enabled := AdaptiveActive;
    FLsSteady2xCapToggle.Visible := (FInterpolationMethod = imMako) and AdaptiveActive;
    FLsSteady2xCapToggle.SyncFromLinked;
  end;
  if Assigned(FLsSmoothCadenceCheckBox) then
  begin
    FLsSmoothCadenceCheckBox.Enabled := AdaptiveActive;
    FLsSmoothCadenceCheckBox.Visible := False;
  end;
  if Assigned(FLsSmoothCadenceToggle) then
  begin
    FLsSmoothCadenceToggle.Enabled := AdaptiveActive;
    FLsSmoothCadenceToggle.Visible := (FInterpolationMethod = imMako) and AdaptiveActive;
    FLsSmoothCadenceToggle.SyncFromLinked;
  end;

  // Shared FG Controls
  if Assigned(FLsFlowScaleTitleLbl) then
  begin
    FLsFlowScaleTitleLbl.Enabled := FgActive;
    FLsFlowScaleTitleLbl.Visible := (FInterpolationMethod in [imLsfg, imMako]);
  end;
  if Assigned(FLsFlowScaleTrackBar) then
  begin
    FLsFlowScaleTrackBar.Enabled := FgActive;
    FLsFlowScaleTrackBar.Visible := (FInterpolationMethod in [imLsfg, imMako]);
  end;
  if Assigned(FLsFlowScaleValueLabel) then
  begin
    FLsFlowScaleValueLabel.Enabled := FgActive;
    FLsFlowScaleValueLabel.Visible := (FInterpolationMethod in [imLsfg, imMako]);
  end;

  // MAKO-only FG Controls
  if Assigned(FLsBaseFpsCapTitleLbl) then
  begin
    FLsBaseFpsCapTitleLbl.Enabled := FgActive;
    FLsBaseFpsCapTitleLbl.Visible := (FInterpolationMethod = imMako);
  end;
  if Assigned(FLsBaseFpsCapTrackBar) then
  begin
    FLsBaseFpsCapTrackBar.Enabled := FgActive;
    FLsBaseFpsCapTrackBar.Visible := (FInterpolationMethod = imMako);
  end;
  if Assigned(FLsBaseFpsCapValueLabel) then
  begin
    FLsBaseFpsCapValueLabel.Enabled := FgActive;
    FLsBaseFpsCapValueLabel.Visible := (FInterpolationMethod = imMako);
  end;
  if Assigned(FLsRefreshThresholdTitleLbl) then
  begin
    FLsRefreshThresholdTitleLbl.Enabled := FgActive;
    FLsRefreshThresholdTitleLbl.Visible := (FInterpolationMethod = imMako);
  end;
  if Assigned(FLsRefreshThresholdTrackBar) then
  begin
    FLsRefreshThresholdTrackBar.Enabled := FgActive;
    FLsRefreshThresholdTrackBar.Visible := (FInterpolationMethod = imMako);
  end;
  if Assigned(FLsRefreshThresholdValueLabel) then
  begin
    FLsRefreshThresholdValueLabel.Enabled := FgActive;
    FLsRefreshThresholdValueLabel.Visible := (FInterpolationMethod = imMako);
  end;

  if Assigned(FLsFgLiveCheckBox) then FLsFgLiveCheckBox.Enabled := FgActive;
  if Assigned(FLsFgLiveToggle) then
  begin
    FLsFgLiveToggle.Enabled := FgActive;
    FLsFgLiveToggle.Visible := (FInterpolationMethod = imMako);
    FLsFgLiveToggle.SyncFromLinked;
  end;
  if Assigned(FLsAllowFp16CheckBox) then FLsAllowFp16CheckBox.Enabled := FgActive;
  if Assigned(FLsAllowFp16Toggle) then
  begin
    FLsAllowFp16Toggle.Enabled := FgActive;
    FLsAllowFp16Toggle.Visible := (FInterpolationMethod in [imLsfg, imMako]);
    FLsAllowFp16Toggle.SyncFromLinked;
  end;
  if Assigned(FLsPerfModeCheckBox) then FLsPerfModeCheckBox.Enabled := FgActive;
  if Assigned(FLsPerfModeToggle) then
  begin
    FLsPerfModeToggle.Enabled := FgActive;
    FLsPerfModeToggle.Visible := (FInterpolationMethod in [imLsfg, imMako]);
    FLsPerfModeToggle.SyncFromLinked;
  end;
  if Assigned(FLsUltraPerfCheckBox) then FLsUltraPerfCheckBox.Enabled := FgActive;
  if Assigned(FLsUltraPerfToggle) then
  begin
    FLsUltraPerfToggle.Enabled := FgActive;
    FLsUltraPerfToggle.Visible := (FInterpolationMethod = imMako);
    FLsUltraPerfToggle.SyncFromLinked;
  end;

  // lsfg-vk Quirks
  if Assigned(FLsOverridePresentModeCheckBox) then FLsOverridePresentModeCheckBox.Enabled := FgActive;
  if Assigned(FLsOverridePresentModeToggle) then
  begin
    FLsOverridePresentModeToggle.Enabled := FgActive;
    FLsOverridePresentModeToggle.Visible := (FInterpolationMethod = imLsfg);
    FLsOverridePresentModeToggle.SyncFromLinked;
  end;
  if Assigned(FLsPreserveSwapchainCheckBox) then FLsPreserveSwapchainCheckBox.Enabled := FgActive;
  if Assigned(FLsPreserveSwapchainToggle) then
  begin
    FLsPreserveSwapchainToggle.Enabled := FgActive;
    FLsPreserveSwapchainToggle.Visible := (FInterpolationMethod = imLsfg);
    FLsPreserveSwapchainToggle.SyncFromLinked;
  end;

  // Deprecated lsfg-vk controls (hidden in 2.0, state kept synced for compatibility)
  if Assigned(FLsHdrModeCheckBox) then FLsHdrModeCheckBox.Enabled := FgActive;
  if Assigned(FLsHdrModeToggle) then
  begin
    FLsHdrModeToggle.Enabled := FgActive;
    FLsHdrModeToggle.Visible := False;
    FLsHdrModeToggle.SyncFromLinked;
  end;
  if Assigned(FLsNoFp16CheckBox) then FLsNoFp16CheckBox.Enabled := FgActive;
  if Assigned(FLsNoFp16Toggle) then
  begin
    FLsNoFp16Toggle.Enabled := FgActive;
    FLsNoFp16Toggle.Visible := False;
    FLsNoFp16Toggle.SyncFromLinked;
  end;

  if Assigned(FLsPacingTitleLbl) then
  begin
    FLsPacingTitleLbl.Enabled := FgActive;
    FLsPacingTitleLbl.Visible := (FInterpolationMethod = imLsfg);
  end;
  if Assigned(FLsPacingComboBox) then
  begin
    FLsPacingComboBox.Enabled := FgActive;
    FLsPacingComboBox.Visible := (FInterpolationMethod = imLsfg);
  end;

  if Assigned(FLsGpuTitleLbl) then
  begin
    FLsGpuTitleLbl.Enabled := FgActive;
    FLsGpuTitleLbl.Visible := (FInterpolationMethod in [imLsfg, imMako]) and FgActive;
  end;
  if Assigned(FLsGpuComboBox) then
  begin
    FLsGpuComboBox.Enabled := FgActive;
    FLsGpuComboBox.Visible := (FInterpolationMethod in [imLsfg, imMako]) and FgActive;
  end;

  // None notice
  if Assigned(FLsDisabledNoticeLbl) then
    FLsDisabledNoticeLbl.Visible := (FInterpolationMethod = imNone);

  // Spatial Scaling Controls (MAKO only — hidden backing controls for TMakoSpatialDialog)
  if Assigned(FLsSpatialCard) then
    FLsSpatialCard.Visible := False;
  UpdateMakoSpatialButtonState;
  if Assigned(FLsScalingEnableCheckBox) then FLsScalingEnableCheckBox.Enabled := (FInterpolationMethod = imMako);
  if Assigned(FLsScalingMethodTitleLbl) then FLsScalingMethodTitleLbl.Enabled := (FInterpolationMethod = imMako);
  if Assigned(FLsScalingMethodComboBox) then FLsScalingMethodComboBox.Enabled := (FInterpolationMethod = imMako);
  if Assigned(FLsScalingFactorTitleLbl) then FLsScalingFactorTitleLbl.Enabled := (FInterpolationMethod = imMako) and ScalingActive;
  if Assigned(FLsScalingFactorTrackBar) then FLsScalingFactorTrackBar.Enabled := (FInterpolationMethod = imMako) and ScalingActive;
  if Assigned(FLsScalingFactorValueLabel) then FLsScalingFactorValueLabel.Enabled := (FInterpolationMethod = imMako) and ScalingActive;
  if Assigned(FLsScalingSharpnessTitleLbl) then FLsScalingSharpnessTitleLbl.Enabled := (FInterpolationMethod = imMako) and ScalingActive;
  if Assigned(FLsScalingSharpnessTrackBar) then FLsScalingSharpnessTrackBar.Enabled := (FInterpolationMethod = imMako) and ScalingActive;
  if Assigned(FLsScalingSharpnessValueLabel) then FLsScalingSharpnessValueLabel.Enabled := (FInterpolationMethod = imMako) and ScalingActive;
  if Assigned(FLsScalingSupersamplingCheckBox) then FLsScalingSupersamplingCheckBox.Enabled := (FInterpolationMethod = imMako) and ScalingActive;
  if Assigned(FLsScalingSupersamplingToggle) then
  begin
    FLsScalingSupersamplingToggle.Enabled := (FInterpolationMethod = imMako) and ScalingActive;
    FLsScalingSupersamplingToggle.SyncFromLinked;
  end;

  // AFMF Controls state sync
  if Assigned(FAfmfPacingToggle) then FAfmfPacingToggle.SyncFromLinked;
  if Assigned(FAfmfGovernorToggle) then FAfmfGovernorToggle.SyncFromLinked;
  if Assigned(FAfmfHudDetectToggle) then FAfmfHudDetectToggle.SyncFromLinked;
  if Assigned(FAfmfGamescopeToggle) then FAfmfGamescopeToggle.SyncFromLinked;
  if Assigned(FAfmfDirectIngestToggle) then FAfmfDirectIngestToggle.SyncFromLinked;
  if Assigned(FAfmfDirectOutputToggle) then FAfmfDirectOutputToggle.SyncFromLinked;
  if Assigned(FAfmfAsyncToggle) then FAfmfAsyncToggle.SyncFromLinked;
  if Assigned(FAfmfProfileToggle) then FAfmfProfileToggle.SyncFromLinked;
end;

procedure TLosslessScalingTabHelper.MultiplierChange(Sender: TObject);
var
  PosVal: Integer;
begin
  if not Assigned(FLsMultiplierTrackBar) then Exit;
  PosVal := FLsMultiplierTrackBar.Position;
  if Assigned(FLsMultiplierValueLabel) then
  begin
    if (PosVal <= 1) and (FInterpolationMethod = imLsfg) then
      FLsMultiplierValueLabel.Caption := '1x (Bypass)'
    else if PosVal <= 1 then
      FLsMultiplierValueLabel.Caption := '1x (Disabled)'
    else
      FLsMultiplierValueLabel.Caption := IntToStr(PosVal) + 'x FPS';
  end;
  if (PosVal > 1) and (FInterpolationMethod = imNone) then
    SetInterpolationMethod(imLsfg);
  ControlStateChange(Sender);
end;

procedure TLosslessScalingTabHelper.DllPathChange(Sender: TObject);
begin
  UpdateDllStatus;
  UpdateMigrationAlertState;
  if Assigned(FForm) and (FForm is Tgoverlayform) and Tgoverlayform(FForm).FLoadingConfig then Exit;
  if Assigned(FForm) and (FForm is Tgoverlayform) then
    Tgoverlayform(FForm).StartAutoSaveTimer
  else
    SaveLosslessConfig;
end;

procedure TLosslessScalingTabHelper.BrowseDllClick(Sender: TObject);
var
  OD: TOpenDialog;
begin
  OD := TOpenDialog.Create(FForm);
  try
    if FInterpolationMethod = imLsfg then
    begin
      OD.Title := 'Select lsfg-vk.dll';
      OD.Filter := 'Lossless Scaling Vulkan DLL (lsfg-vk.dll)|lsfg-vk.dll|Dynamic Libraries (*.dll)|*.dll|All Files (*)|*';
    end
    else
    begin
      OD.Title := 'Select Lossless.dll';
      OD.Filter := 'Lossless Scaling DLL (Lossless.dll)|Lossless.dll|Dynamic Libraries (*.dll)|*.dll|All Files (*)|*';
    end;
    if Trim(FLsDllPathEdit.Text) <> '' then
      OD.InitialDir := ExtractFilePath(FLsDllPathEdit.Text)
    else
      OD.InitialDir := IncludeTrailingPathDelimiter(GetUserDir) + '.local/share/Steam/steamapps/common/Lossless Scaling';
      
    if OD.Execute then
    begin
      FLsDllPathEdit.Text := OD.FileName;
    end;
  finally
    OD.Free;
  end;
end;

procedure TLosslessScalingTabHelper.FlowScaleChange(Sender: TObject);
begin
  if Assigned(FLsFlowScaleValueLabel) and Assigned(FLsFlowScaleTrackBar) then
    FLsFlowScaleValueLabel.Caption := IntToStr(FLsFlowScaleTrackBar.Position) + '%';
  if Assigned(FForm) and (FForm is Tgoverlayform) and Tgoverlayform(FForm).FLoadingConfig then Exit;
  if Assigned(FForm) and (FForm is Tgoverlayform) then
    Tgoverlayform(FForm).StartAutoSaveTimer
  else
    SaveLosslessConfig;
end;

procedure TLosslessScalingTabHelper.SetIsHandheldOrAPU(AValue: Boolean);
begin
  FIsHandheldOrAPU := AValue;
  UpdateGpuHeadroomWarning(False);
end;

procedure TLosslessScalingTabHelper.UpdateGpuHeadroomWarning(ShowInteractiveToast: Boolean);
var
  ShouldWarn, WasVisible: Boolean;
begin
  ShouldWarn := (FInterpolationMethod = imMako) and FIsHandheldOrAPU and
    Assigned(FLsGpuHeadroomComboBox) and
    (IndexToGpuHeadroomPercent(FLsGpuHeadroomComboBox.ItemIndex) > 0);
  WasVisible := Assigned(FLsGpuHeadroomWarnLbl) and FLsGpuHeadroomWarnLbl.Visible;
  if Assigned(FLsGpuHeadroomWarnLbl) then
    FLsGpuHeadroomWarnLbl.Visible := ShouldWarn;
  if ShouldWarn <> WasVisible then
    ReflowLosslessScalingTab(FLsScrollBox.ClientWidth);
  if ShouldWarn and ShowInteractiveToast and (Application.Title <> 'goverlay-gui-tests') then
    ShowToast(ntWarning, 'Handheld/APU detected: GPU Headroom above 0% may cause instability on APUs. Recommended: Off (0%).', 4500);
end;

procedure TLosslessScalingTabHelper.ControlStateChange(Sender: TObject);
begin
  if (FInterpolationMethod = imMako) and
     ((Sender = FLsPerfModeCheckBox) or (Sender = FLsPerfModeToggle)) and
     Assigned(FLsFgModelComboBox) and (FLsFgModelComboBox.ItemIndex in [2, 3]) then
  begin
    if FLsPerfModeCheckBox.Checked then
      FLsFgModelComboBox.ItemIndex := 3
    else
      FLsFgModelComboBox.ItemIndex := 2;
  end;
  if (Sender = FLsScalingMethodComboBox) then
    UpdateStatusCard;

  // Sync NoFp16 and AllowFp16 compatibility
  if (Sender = FLsNoFp16CheckBox) or (Sender = FLsNoFp16Toggle) then
  begin
    if Assigned(FLsAllowFp16CheckBox) then
      FLsAllowFp16CheckBox.Checked := not FLsNoFp16CheckBox.Checked;
    if Assigned(FLsAllowFp16Toggle) then
      FLsAllowFp16Toggle.Checked := not FLsNoFp16CheckBox.Checked;
  end
  else if (Sender = FLsAllowFp16CheckBox) or (Sender = FLsAllowFp16Toggle) then
  begin
    if Assigned(FLsNoFp16CheckBox) then
      FLsNoFp16CheckBox.Checked := not FLsAllowFp16CheckBox.Checked;
    if Assigned(FLsNoFp16Toggle) then
      FLsNoFp16Toggle.Checked := not FLsAllowFp16CheckBox.Checked;
  end;

  if (Sender = FLsScalingMethodComboBox) then
  begin
    if Assigned(FLsScalingEnableCheckBox) then
      FLsScalingEnableCheckBox.Checked := (FLsScalingMethodComboBox.ItemIndex > 0);
    if Assigned(FLsScalingEnableToggle) then
      FLsScalingEnableToggle.Checked := (FLsScalingMethodComboBox.ItemIndex > 0);
  end;

  UpdateControlsEnabled;
  if Assigned(FForm) and (FForm is Tgoverlayform) and Tgoverlayform(FForm).FLoadingConfig then Exit;
  if Sender = FLsGpuHeadroomComboBox then
    UpdateGpuHeadroomWarning(True);
  if Assigned(FForm) and (FForm is Tgoverlayform) then
    Tgoverlayform(FForm).StartAutoSaveTimer
  else
    SaveLosslessConfig;
end;

function TLosslessScalingTabHelper.BuildEnvLine: string;
begin
  Result := GetActiveEnvVars;
end;

function TLosslessScalingTabHelper.ResolveActiveGameExeName(const AOutDir: string): string;
var
  ConfFile, ManualTargetExe, CachedTargetExe, GamePath, Detected: string;
  ConfIni: TIniFile;
begin
  Result := '';
  if not (Assigned(FForm) and (FForm is Tgoverlayform)) then Exit;

  // 1. Honor explicit user override MANUAL_TARGET_EXE and runtime-observed TARGET_EXE from bgmod.conf
  ManualTargetExe := '';
  CachedTargetExe := '';
  if AOutDir <> '' then
  begin
    ConfFile := IncludeTrailingPathDelimiter(AOutDir) + 'bgmod.conf';
    if FileExists(ConfFile) then
    begin
      ConfIni := TIniFile.Create(ConfFile);
      try
        ManualTargetExe := Trim(ConfIni.ReadString('Config', 'MANUAL_TARGET_EXE', ''));
        CachedTargetExe := Trim(ConfIni.ReadString('Config', 'TARGET_EXE', ''));
      finally
        ConfIni.Free;
      end;
    end;
  end;
  if ManualTargetExe <> '' then
    Exit(ExtractFileName(ManualTargetExe));
  if CachedTargetExe <> '' then
    Exit(ExtractFileName(CachedTargetExe));

  // 2. Auto-detect from FActiveGamePath (AppImage / file, Windows PE / UE Shipping, or Linux ELF)
  GamePath := Trim(Tgoverlayform(FForm).FActiveGamePath);
  if GamePath <> '' then
  begin
    if FileExists(GamePath) and (not DirectoryExists(GamePath)) then
      Exit(ExtractFileName(GamePath));

    if DirectoryExists(GamePath) then
    begin
      Detected := FindMainGameExecutable(GamePath);
      if Detected <> '' then
        Exit(ExtractFileName(Detected));

      Detected := FindMainLinuxExecutable(GamePath, 2);
      if Detected <> '' then
        Exit(ExtractFileName(Detected));
    end;
  end;

  // 3. Fallback to display/folder name when no executable can be resolved
  Result := Tgoverlayform(FForm).FActiveGameName;
end;

function TLosslessScalingTabHelper.GetManualTargetExe: string;
var
  CfgDir, ConfFile: string;
  ConfIni: TIniFile;
begin
  Result := '';
  if not (Assigned(FForm) and (FForm is Tgoverlayform)) then Exit;
  if Tgoverlayform(FForm).FActiveGameName = '' then Exit;

  CfgDir := Tgoverlayform(FForm).GetEffectiveConfigDir;
  ConfFile := IncludeTrailingPathDelimiter(CfgDir) + 'bgmod.conf';
  if not FileExists(ConfFile) then Exit;

  ConfIni := TIniFile.Create(ConfFile);
  try
    Result := Trim(ConfIni.ReadString('Config', 'MANUAL_TARGET_EXE', ''));
  finally
    ConfIni.Free;
  end;
end;

procedure TLosslessScalingTabHelper.SetManualTargetExe(const APath: string);
var
  CfgDir, ConfFile, CleanPath: string;
  ConfIni: TIniFile;
begin
  if not (Assigned(FForm) and (FForm is Tgoverlayform)) then Exit;
  if Tgoverlayform(FForm).FActiveGameName = '' then Exit;

  CfgDir := Tgoverlayform(FForm).GetEffectiveConfigDir;
  if not DirectoryExists(CfgDir) then
    ForceDirectories(CfgDir);
  ConfFile := IncludeTrailingPathDelimiter(CfgDir) + 'bgmod.conf';
  CleanPath := Trim(APath);

  ConfIni := TIniFile.Create(ConfFile);
  try
    if CleanPath <> '' then
      ConfIni.WriteString('Config', 'MANUAL_TARGET_EXE', CleanPath)
    else
      ConfIni.DeleteKey('Config', 'MANUAL_TARGET_EXE');
    ConfIni.UpdateFile;
  finally
    ConfIni.Free;
  end;

  // Re-sync conf.toml immediately so active_in reflects the new target executable
  if FInterpolationMethod = imMako then
    WriteMakoTomlConfig(CfgDir)
  else if FInterpolationMethod = imLsfg then
    WriteLsfgTomlConfig(CfgDir);
end;

function TLosslessScalingTabHelper.GetTargetExeMenuCaption: string;
var
  CfgDir, ManualPath, ExeName: string;
begin
  Result := 'Target executable (auto)';
  if not (Assigned(FForm) and (FForm is Tgoverlayform)) then Exit;
  if Tgoverlayform(FForm).FActiveGameName = '' then Exit;

  CfgDir := Tgoverlayform(FForm).GetEffectiveConfigDir;
  ManualPath := GetManualTargetExe;
  if ManualPath <> '' then
  begin
    ExeName := ExtractFileName(ManualPath);
    if ExeName = '' then ExeName := ManualPath;
    Result := 'Target executable: ' + ExeName + ' (manual)';
  end
  else
  begin
    ExeName := ResolveActiveGameExeName(CfgDir);
    if ExeName <> '' then
      Result := 'Target executable: ' + ExeName + ' (auto)'
    else
      Result := 'Target executable (auto)';
  end;
end;

function TLosslessScalingTabHelper.BuildActiveInArray(const AExeName, AProfileName: string): string;
var
  Items: TStringList;
  i: Integer;

  procedure AddUnique(const S: string);
  var
    k: Integer;
  begin
    if S = '' then Exit;
    for k := 0 to Items.Count - 1 do
      if Items[k] = S then Exit;
    Items.Add(S);
  end;

begin
  Items := TStringList.Create;
  try
    if LowerCase(ExtractFileExt(AExeName)) <> '.exe' then
    begin
      AddUnique(AExeName);
      AddUnique(AProfileName);
      AddUnique(LowerCase(AProfileName));
    end
    else
    begin
      AddUnique(AExeName);
      AddUnique(AProfileName);
      AddUnique(AProfileName + '.exe');
      AddUnique(AProfileName + '_dx12.exe');
      AddUnique(AProfileName + '_dx11.exe');
      AddUnique(LowerCase(AProfileName) + '_dx12.exe');
      AddUnique(LowerCase(AProfileName) + '_dx11.exe');
      AddUnique('wine64-preloader');
      AddUnique('wine-preloader');
    end;

    Result := '[';
    for i := 0 to Items.Count - 1 do
    begin
      if i > 0 then Result := Result + ', ';
      Result := Result + '"' + Items[i] + '"';
    end;
    Result := Result + ']';
  finally
    Items.Free;
  end;
end;

function TLosslessScalingTabHelper.WriteMakoTomlConfig(const ATargetDir: string): string;
var
  Lines, LegacyLines: TStringList;
  OutDir, OutPath, LegacyOutPath, PacingStr, DllP, ExeName, ProfileName: string;
  ScalingMethodStr, FactorStr, SharpnessStr, FlowStr: string;
  FgModelStr, LsfgModelStr, MakoFgModeStr, HdrQualityStr: string;
  OverlayStyleStr, OverlayPosStr, OverlayBarPosStr, OverlaySizeStr: string;
  MultVal, TargetFpsVal, MaxMultVal, RefreshVal, BaseCapVal, HeadroomVal, OverlayOpacityVal: Integer;
  IsAdaptive, ScalingEn, ScalingSs, AllowFp16Val, PerfVal, UltraPerfVal, FgLiveVal, HdrVal: Boolean;
  HasLosslessDll, CanRunFg, AutoBaseCapVal, FgProvisionedVal, AntiLagVal, OverlayVal: Boolean;
  MailboxCompatVal, SwapchainCompatVal: Boolean;

  function BoolStr(B: Boolean): string;
  begin
    if B then Result := 'true' else Result := 'false';
  end;

  procedure AppendMakoProfileFields;
  begin
    if ScalingEn then
    begin
      Lines.Add('scaling_enabled = true');
      Lines.Add('scaling_method = "' + ScalingMethodStr + '"');
      Lines.Add('scaling_factor = ' + FactorStr);
      Lines.Add('scaling_supersampling = ' + BoolStr(ScalingSs));
      Lines.Add('scaling_sharpness = ' + SharpnessStr);
    end
    else
      Lines.Add('scaling_enabled = false');

    Lines.Add(MAKO_KEY_FG_PROVISIONED + ' = ' + BoolStr(FgProvisionedVal));
    Lines.Add(MAKO_KEY_FG_MODEL + ' = "' + FgModelStr + '"');
    Lines.Add(MAKO_KEY_LSFG_MODEL + ' = "' + LsfgModelStr + '"');
    Lines.Add(MAKO_KEY_FG_MODE + ' = "' + MakoFgModeStr + '"');

    if IsAdaptive then
    begin
      Lines.Add('frame_generation_enabled = ' + BoolStr(CanRunFg));
      Lines.Add('adaptive = true');
      Lines.Add('target_fps = ' + IntToStr(TargetFpsVal));
      Lines.Add('adaptive_max_multiplier = ' + IntToStr(MaxMultVal));
      Lines.Add('adaptive_auto_base_fps_cap = ' + BoolStr(AutoBaseCapVal));
    end
    else if MultVal >= 2 then
    begin
      Lines.Add('multiplier = ' + IntToStr(MultVal));
      Lines.Add('frame_generation_enabled = ' + BoolStr(CanRunFg and FgLiveVal));
      Lines.Add('adaptive = false');
    end
    else
    begin
      Lines.Add('frame_generation_enabled = false');
      Lines.Add('adaptive = false');
    end;

    Lines.Add('frame_generation_refresh_threshold = ' + IntToStr(RefreshVal));
    Lines.Add('base_fps_cap = ' + IntToStr(BaseCapVal));
    Lines.Add(MAKO_KEY_GPU_HEADROOM_PERCENT + ' = ' + IntToStr(HeadroomVal));
    Lines.Add('performance_mode = ' + BoolStr(PerfVal));
    Lines.Add('ultra_performance = ' + BoolStr(UltraPerfVal));
    Lines.Add(MAKO_KEY_HDR_QUALITY + ' = "' + HdrQualityStr + '"');
    Lines.Add(MAKO_KEY_ANTI_LAG + ' = ' + BoolStr(AntiLagVal));
    Lines.Add(MAKO_KEY_MAILBOX_COMPAT + ' = ' + BoolStr(MailboxCompatVal));
    Lines.Add(MAKO_KEY_SWAPCHAIN_COMPAT + ' = ' + BoolStr(SwapchainCompatVal));
    Lines.Add(MAKO_KEY_OVERLAY + ' = ' + BoolStr(OverlayVal));
    Lines.Add(MAKO_KEY_OVERLAY_STYLE + ' = "' + OverlayStyleStr + '"');
    Lines.Add(MAKO_KEY_OVERLAY_POSITION + ' = "' + OverlayPosStr + '"');
    Lines.Add(MAKO_KEY_OVERLAY_BAR_POSITION + ' = "' + OverlayBarPosStr + '"');
    Lines.Add(MAKO_KEY_OVERLAY_SIZE + ' = "' + OverlaySizeStr + '"');
    Lines.Add(MAKO_KEY_OVERLAY_OPACITY + ' = ' + IntToStr(OverlayOpacityVal));
    Lines.Add('flow_scale = ' + FlowStr);
    Lines.Add('pacing = "none"');
  end;
begin
  Result := '';

  // Determine scaling and FG model settings before validating Lossless.dll:
  // MAKO v5.5.0 built-in MAKO FG and mako/native scaling do not require Lossless.dll.
  ScalingEn := Assigned(FLsScalingMethodComboBox) and (FLsScalingMethodComboBox.ItemIndex > 0);
  case FLsScalingMethodComboBox.ItemIndex of
    1: ScalingMethodStr := 'ls1';
    2: ScalingMethodStr := 'ls1-performance';
    3: ScalingMethodStr := 'mako';
    4: ScalingMethodStr := 'native';
  else
    ScalingMethodStr := 'none';
  end;

  if Assigned(FLsFgModelComboBox) and (FLsFgModelComboBox.ItemIndex in [1, 2, 3]) then
    FgModelStr := 'lossless-scaling'
  else
    FgModelStr := 'mako-fg';
  if Assigned(FLsFgModelComboBox) and (FLsFgModelComboBox.ItemIndex = 1) then
    LsfgModelStr := 'lsfg-4.0'
  else
    LsfgModelStr := 'lsfg-3.1';

  DllP := Trim(FLsDllPathEdit.Text);
  if SameText(ExtractFileName(DllP), 'lsfg-vk.dll') then
    DllP := ExtractFilePath(DllP) + 'Lossless.dll';
  HasLosslessDll := (DllP <> '') and FileExists(DllP);
  CanRunFg := (FgModelStr = 'mako-fg') or HasLosslessDll;

  if (not CanRunFg) and not (ScalingEn and ((ScalingMethodStr = 'mako') or (ScalingMethodStr = 'native'))) then Exit;

  if ATargetDir <> '' then
    OutDir := ATargetDir
  else if Assigned(FForm) and (FForm is Tgoverlayform) then
    OutDir := Tgoverlayform(FForm).GetEffectiveConfigDir
  else
    OutDir := TConfigManager.GetGoverlayFolder;

  if not DirectoryExists(OutDir) then
    ForceDirectories(OutDir);

  OutPath := IncludeTrailingPathDelimiter(OutDir) + 'conf.toml';
  LegacyOutPath := IncludeTrailingPathDelimiter(OutDir) + 'lsfg.toml';

  IsAdaptive := Assigned(FLsFgModeComboBox) and (FLsFgModeComboBox.ItemIndex = 1);
  MultVal := FLsMultiplierTrackBar.Position;
  if IsAdaptive then
    TargetFpsVal := FLsTargetFpsTrackBar.Position
  else
    TargetFpsVal := 90;

  if Assigned(FLsAdaptiveMaxMultComboBox) then
    MaxMultVal := FLsAdaptiveMaxMultComboBox.ItemIndex + 2
  else
    MaxMultVal := 3;

  HeadroomVal := 0;
  if Assigned(FLsGpuHeadroomComboBox) then
    HeadroomVal := IndexToGpuHeadroomPercent(FLsGpuHeadroomComboBox.ItemIndex);

  AutoBaseCapVal := Assigned(FLsSteady2xCapCheckBox) and FLsSteady2xCapCheckBox.Checked;
  RefreshVal := FLsRefreshThresholdTrackBar.Position;
  BaseCapVal := FLsBaseFpsCapTrackBar.Position;
  FlowStr := StringReplace(FormatFloat('0.00', FLsFlowScaleTrackBar.Position / 100.0), ',', '.', [rfReplaceAll]);

  FactorStr := StringReplace(FormatFloat('0.00', FLsScalingFactorTrackBar.Position / 100.0), ',', '.', [rfReplaceAll]);
  SharpnessStr := StringReplace(FormatFloat('0.00', FLsScalingSharpnessTrackBar.Position / 100.0), ',', '.', [rfReplaceAll]);
  ScalingSs := Assigned(FLsScalingSupersamplingCheckBox) and FLsScalingSupersamplingCheckBox.Checked;

  if Assigned(FLsNoFp16CheckBox) and FLsNoFp16CheckBox.Checked then
    AllowFp16Val := False
  else if Assigned(FLsAllowFp16CheckBox) then
    AllowFp16Val := FLsAllowFp16CheckBox.Checked
  else
    AllowFp16Val := True;

  HdrVal := Assigned(FLsHdrModeCheckBox) and FLsHdrModeCheckBox.Checked;
  PerfVal := (Assigned(FLsPerfModeCheckBox) and FLsPerfModeCheckBox.Checked) or
             (Assigned(FLsFgModelComboBox) and (FLsFgModelComboBox.ItemIndex = 3));
  UltraPerfVal := Assigned(FLsUltraPerfCheckBox) and FLsUltraPerfCheckBox.Checked;
  FgLiveVal := Assigned(FLsFgLiveCheckBox) and FLsFgLiveCheckBox.Checked;
  FgProvisionedVal := (not Assigned(FLsMakoProvisionedCheckBox)) or FLsMakoProvisionedCheckBox.Checked;
  AntiLagVal := Assigned(FLsMakoAntiLagCheckBox) and FLsMakoAntiLagCheckBox.Checked;
  MailboxCompatVal := Assigned(FLsMakoMailboxCheckBox) and FLsMakoMailboxCheckBox.Checked;
  SwapchainCompatVal := Assigned(FLsMakoSwapchainCheckBox) and FLsMakoSwapchainCheckBox.Checked;
  OverlayVal := Assigned(FLsMakoOverlayCheckBox) and FLsMakoOverlayCheckBox.Checked;

  if Assigned(FLsMakoFgModeComboBox) then
  begin
    case FLsMakoFgModeComboBox.ItemIndex of
      0: MakoFgModeStr := 'quality';
      2: MakoFgModeStr := 'performance';
      3: MakoFgModeStr := 'extra-performance';
    else
      MakoFgModeStr := 'balanced';
    end;
  end
  else
    MakoFgModeStr := 'balanced';

  if Assigned(FLsMakoHdrQualityComboBox) then
  begin
    case FLsMakoHdrQualityComboBox.ItemIndex of
      1: HdrQualityStr := 'balanced';
      2: HdrQualityStr := 'quality';
    else
      HdrQualityStr := 'performance';
    end;
  end
  else
    HdrQualityStr := 'performance';

  if Assigned(FLsMakoOverlayStyleComboBox) then
  begin
    case FLsMakoOverlayStyleComboBox.ItemIndex of
      1: OverlayStyleStr := 'bar';
      2: OverlayStyleStr := 'fps-only';
    else
      OverlayStyleStr := 'rectangle';
    end;
  end
  else
    OverlayStyleStr := 'rectangle';

  if Assigned(FLsMakoOverlayPosComboBox) and (FLsMakoOverlayPosComboBox.ItemIndex >= 0) then
    OverlayPosStr := FLsMakoOverlayPosComboBox.Items[FLsMakoOverlayPosComboBox.ItemIndex]
  else
    OverlayPosStr := 'top-left';

  if Assigned(FLsMakoOverlayBarPosComboBox) and (FLsMakoOverlayBarPosComboBox.ItemIndex = 1) then
    OverlayBarPosStr := 'bottom'
  else
    OverlayBarPosStr := 'top';

  if Assigned(FLsMakoOverlaySizeComboBox) then
  begin
    case FLsMakoOverlaySizeComboBox.ItemIndex of
      0: OverlaySizeStr := 'small';
      2: OverlaySizeStr := 'large';
    else
      OverlaySizeStr := 'medium';
    end;
  end
  else
    OverlaySizeStr := 'medium';

  if Assigned(FLsMakoOverlayOpacityTrackBar) then
    OverlayOpacityVal := FLsMakoOverlayOpacityTrackBar.Position
  else
    OverlayOpacityVal := 100;
  if OverlayOpacityVal < 10 then OverlayOpacityVal := 10;
  if OverlayOpacityVal > 100 then OverlayOpacityVal := 100;

  case FLsPacingComboBox.ItemIndex of
    1: PacingStr := 'none';
  else
    PacingStr := 'vsync';
  end;

  Lines := TStringList.Create;
  try
    Lines.Add('version = 2');
    Lines.Add('');
    Lines.Add('[global]');
    if HasLosslessDll then
      Lines.Add('dll = "' + DllP + '"');
    Lines.Add('allow_fp16 = ' + BoolStr(AllowFp16Val));
    Lines.Add('');

    // Profile: pascube
    Lines.Add('[[profile]]');
    Lines.Add('name = "pascube"');
    Lines.Add('active_in = ["pascube"]');
    AppendMakoProfileFields;
    Lines.Add('');

    // Profile: vkcube
    Lines.Add('[[profile]]');
    Lines.Add('name = "vkcube"');
    Lines.Add('active_in = ["vkcube"]');
    AppendMakoProfileFields;

    if Assigned(FForm) and (FForm is Tgoverlayform) and (Tgoverlayform(FForm).FActiveGameName <> '') then
    begin
      ExeName := ResolveActiveGameExeName(OutDir);
      ProfileName := ChangeFileExt(ExtractFileName(ExeName), '');
      if ProfileName = '' then ProfileName := ExeName;
      Lines.Add('');
      Lines.Add('[[profile]]');
      Lines.Add('name = "' + ProfileName + '"');
      Lines.Add('active_in = ' + BuildActiveInArray(ExeName, ProfileName));
      AppendMakoProfileFields;
    end;

    Lines.SaveToFile(OutPath);

    // Write mirror to lsfg.toml with legacy v1 schema for backward compatibility with tools and tests
    LegacyLines := TStringList.Create;
    try
      LegacyLines.Add('version = 1');
      LegacyLines.Add('');
      LegacyLines.Add('[global]');
      if HasLosslessDll then LegacyLines.Add('dll = "' + DllP + '"');
      LegacyLines.Add('');
      LegacyLines.Add('[[game]]');
      LegacyLines.Add('exe = "pascube"');
      if HasLosslessDll then LegacyLines.Add('dll = "' + DllP + '"');
      LegacyLines.Add('multiplier = ' + IntToStr(MultVal));
      LegacyLines.Add('flow_scale = ' + FlowStr);
      if PerfVal then LegacyLines.Add('performance_mode = true') else LegacyLines.Add('performance_mode = false');
      if HdrVal then LegacyLines.Add('hdr_mode = true') else LegacyLines.Add('hdr_mode = false');
      if AllowFp16Val then LegacyLines.Add('legacy = false') else LegacyLines.Add('legacy = true');
      LegacyLines.Add('experimental_present_mode = "' + PacingStr + '"');
      LegacyLines.Add('');
      LegacyLines.Add('[[game]]');
      LegacyLines.Add('exe = "vkcube"');
      if HasLosslessDll then LegacyLines.Add('dll = "' + DllP + '"');
      LegacyLines.Add('multiplier = ' + IntToStr(MultVal));
      LegacyLines.Add('flow_scale = ' + FlowStr);
      if PerfVal then LegacyLines.Add('performance_mode = true') else LegacyLines.Add('performance_mode = false');
      if HdrVal then LegacyLines.Add('hdr_mode = true') else LegacyLines.Add('hdr_mode = false');
      if AllowFp16Val then LegacyLines.Add('legacy = false') else LegacyLines.Add('legacy = true');
      LegacyLines.Add('experimental_present_mode = "' + PacingStr + '"');

      if Assigned(FForm) and (FForm is Tgoverlayform) and (Tgoverlayform(FForm).FActiveGameName <> '') then
      begin
        LegacyLines.Add('');
        LegacyLines.Add('[[game]]');
        LegacyLines.Add('exe = "' + ExeName + '"');
        if HasLosslessDll then LegacyLines.Add('dll = "' + DllP + '"');
        LegacyLines.Add('multiplier = ' + IntToStr(MultVal));
        LegacyLines.Add('flow_scale = ' + FlowStr);
        if PerfVal then LegacyLines.Add('performance_mode = true') else LegacyLines.Add('performance_mode = false');
        if HdrVal then LegacyLines.Add('hdr_mode = true') else LegacyLines.Add('hdr_mode = false');
        if AllowFp16Val then LegacyLines.Add('legacy = false') else LegacyLines.Add('legacy = true');
        LegacyLines.Add('experimental_present_mode = "' + PacingStr + '"');
      end;
      LegacyLines.SaveToFile(LegacyOutPath);
    finally
      LegacyLines.Free;
    end;

    Result := OutPath;
  finally
    Lines.Free;
  end;
end;

function TLosslessScalingTabHelper.WriteLsfgTomlConfig(const ATargetDir: string): string;
var
  Lines, LegacyLines: TStringList;
  OutDir, OutPath, LegacyOutPath, PacingStr, DllP, ExeName, ProfileName: string;
  MultVal: Integer;
  FlowStr, PerfStr, HdrStr, AllowFp16Str, OverridePresentStr, PreserveSwapchainStr: string;
begin
  Result := '';
  if FLsMultiplierTrackBar.Position <= 1 then Exit;
  
  DllP := Trim(FLsDllPathEdit.Text);
  if SameText(ExtractFileName(DllP), 'Lossless.dll') then
    DllP := ExtractFilePath(DllP) + 'lsfg-vk.dll';
  if (DllP = '') or not FileExists(DllP) then Exit;
  
  if ATargetDir <> '' then
    OutDir := ATargetDir
  else if Assigned(FForm) and (FForm is Tgoverlayform) then
    OutDir := Tgoverlayform(FForm).GetEffectiveConfigDir
  else
    OutDir := TConfigManager.GetGoverlayFolder;
    
  if not DirectoryExists(OutDir) then
    ForceDirectories(OutDir);
    
  OutPath := IncludeTrailingPathDelimiter(OutDir) + 'conf.toml';
  LegacyOutPath := IncludeTrailingPathDelimiter(OutDir) + 'lsfg.toml';
  
  MultVal := FLsMultiplierTrackBar.Position;
  FlowStr := StringReplace(FormatFloat('0.00', FLsFlowScaleTrackBar.Position / 100.0), ',', '.', [rfReplaceAll]);
  if FLsPerfModeCheckBox.Checked then PerfStr := 'true' else PerfStr := 'false';
  if FLsHdrModeCheckBox.Checked then HdrStr := 'true' else HdrStr := 'false';
  if Assigned(FLsAllowFp16CheckBox) and FLsAllowFp16CheckBox.Checked then AllowFp16Str := 'true' else AllowFp16Str := 'false';
  if Assigned(FLsOverridePresentModeCheckBox) and FLsOverridePresentModeCheckBox.Checked then OverridePresentStr := 'true' else OverridePresentStr := 'false';
  if Assigned(FLsPreserveSwapchainCheckBox) and FLsPreserveSwapchainCheckBox.Checked then PreserveSwapchainStr := 'true' else PreserveSwapchainStr := 'false';

  case FLsPacingComboBox.ItemIndex of
    1: PacingStr := 'none';
  else
    PacingStr := 'vsync';
  end;
  
  // 1. Write canonical conf.toml adhering strictly to lsfg-vk 2.0 schema
  Lines := TStringList.Create;
  try
    Lines.Add('version = 2');
    Lines.Add('');
    Lines.Add('[global]');
    Lines.Add('dll = "' + DllP + '"');
    Lines.Add('allow_fp16 = ' + AllowFp16Str);
    Lines.Add('');
    Lines.Add('[[profile]]');
    Lines.Add('name = "pascube"');
    Lines.Add('active_in = ["pascube"]');
    Lines.Add('multiplier = ' + IntToStr(MultVal));
    Lines.Add('flow_scale = ' + FlowStr);
    Lines.Add('performance_mode = ' + PerfStr);
    Lines.Add('pacing = "' + PacingStr + '"');
    Lines.Add('override_present_mode = ' + OverridePresentStr);
    Lines.Add('preserve_swapchain_image_count = ' + PreserveSwapchainStr);
    Lines.Add('');
    Lines.Add('[[profile]]');
    Lines.Add('name = "vkcube"');
    Lines.Add('active_in = ["vkcube"]');
    Lines.Add('multiplier = ' + IntToStr(MultVal));
    Lines.Add('flow_scale = ' + FlowStr);
    Lines.Add('performance_mode = ' + PerfStr);
    Lines.Add('pacing = "' + PacingStr + '"');
    Lines.Add('override_present_mode = ' + OverridePresentStr);
    Lines.Add('preserve_swapchain_image_count = ' + PreserveSwapchainStr);
    
    if Assigned(FForm) and (FForm is Tgoverlayform) and (Tgoverlayform(FForm).FActiveGameName <> '') then
    begin
      ExeName := ResolveActiveGameExeName(OutDir);
      ProfileName := ChangeFileExt(ExtractFileName(ExeName), '');
      if ProfileName = '' then ProfileName := ExeName;
      Lines.Add('');
      Lines.Add('[[profile]]');
      Lines.Add('name = "' + ProfileName + '"');
      Lines.Add('active_in = ' + BuildActiveInArray(ExeName, ProfileName));
      Lines.Add('multiplier = ' + IntToStr(MultVal));
      Lines.Add('flow_scale = ' + FlowStr);
      Lines.Add('performance_mode = ' + PerfStr);
      Lines.Add('pacing = "' + PacingStr + '"');
      Lines.Add('override_present_mode = ' + OverridePresentStr);
      Lines.Add('preserve_swapchain_image_count = ' + PreserveSwapchainStr);
    end;
    
    Lines.SaveToFile(OutPath);
    Result := OutPath;
  finally
    Lines.Free;
  end;

  // 2. Write mirror to lsfg.toml with legacy v1 schema for backward compatibility with tools and tests
  LegacyLines := TStringList.Create;
  try
    LegacyLines.Add('version = 1');
    LegacyLines.Add('');
    LegacyLines.Add('[global]');
    LegacyLines.Add('dll = "' + DllP + '"');
    LegacyLines.Add('');
    LegacyLines.Add('[[game]]');
    LegacyLines.Add('exe = "pascube"');
    LegacyLines.Add('dll = "' + DllP + '"');
    LegacyLines.Add('multiplier = ' + IntToStr(MultVal));
    LegacyLines.Add('flow_scale = ' + FlowStr);
    LegacyLines.Add('performance_mode = ' + PerfStr);
    LegacyLines.Add('hdr_mode = ' + HdrStr);
    if AllowFp16Str = 'true' then
      LegacyLines.Add('legacy = false')
    else
      LegacyLines.Add('legacy = true');
    LegacyLines.Add('experimental_present_mode = "' + PacingStr + '"');
    LegacyLines.Add('');
    LegacyLines.Add('[[game]]');
    LegacyLines.Add('exe = "vkcube"');
    LegacyLines.Add('dll = "' + DllP + '"');
    LegacyLines.Add('multiplier = ' + IntToStr(MultVal));
    LegacyLines.Add('flow_scale = ' + FlowStr);
    LegacyLines.Add('performance_mode = ' + PerfStr);
    LegacyLines.Add('hdr_mode = ' + HdrStr);
    if AllowFp16Str = 'true' then
      LegacyLines.Add('legacy = false')
    else
      LegacyLines.Add('legacy = true');
    LegacyLines.Add('experimental_present_mode = "' + PacingStr + '"');
    
    if Assigned(FForm) and (FForm is Tgoverlayform) and (Tgoverlayform(FForm).FActiveGameName <> '') then
    begin
      ExeName := ResolveActiveGameExeName(OutDir);
      LegacyLines.Add('');
      LegacyLines.Add('[[game]]');
      LegacyLines.Add('exe = "' + ExeName + '"');
      LegacyLines.Add('dll = "' + DllP + '"');
      LegacyLines.Add('multiplier = ' + IntToStr(MultVal));
      LegacyLines.Add('flow_scale = ' + FlowStr);
      LegacyLines.Add('performance_mode = ' + PerfStr);
      LegacyLines.Add('hdr_mode = ' + HdrStr);
      if AllowFp16Str = 'true' then
        LegacyLines.Add('legacy = false')
      else
        LegacyLines.Add('legacy = true');
      LegacyLines.Add('experimental_present_mode = "' + PacingStr + '"');
    end;
    
    LegacyLines.SaveToFile(LegacyOutPath);
  finally
    LegacyLines.Free;
  end;
end;

function TLosslessScalingTabHelper.WriteDefaultLsfgToml(const ATargetDir: string): string;
var
  Lines, LegacyLines: TStringList;
  OutDir, OutPath, LegacyOutPath, DllP, ExeName: string;
begin
  Result := '';
  if ATargetDir <> '' then
    OutDir := ATargetDir
  else if Assigned(FForm) and (FForm is Tgoverlayform) then
    OutDir := Tgoverlayform(FForm).GetEffectiveConfigDir
  else
    OutDir := TConfigManager.GetGoverlayFolder;

  if not DirectoryExists(OutDir) then
    ForceDirectories(OutDir);

  OutPath := IncludeTrailingPathDelimiter(OutDir) + 'conf.toml';
  LegacyOutPath := IncludeTrailingPathDelimiter(OutDir) + 'lsfg.toml';

  DllP := Trim(FLsDllPathEdit.Text);
  if DllP = '' then
    DllP := DetectSteamLosslessDll;

  // 1. Write canonical conf.toml
  Lines := TStringList.Create;
  try
    Lines.Add('version = 2');
    Lines.Add('');
    if (DllP <> '') and FileExists(DllP) then
      Lines.Add('dll = "' + DllP + '"')
    else
      Lines.Add('# dll = "/path/to/Lossless.dll"');
    Lines.Add('allow_fp16 = true');
    Lines.Add('');
    Lines.Add('[[profile]]');
    Lines.Add('name = "pascube"');
    Lines.Add('active_in = ["pascube"]');
    Lines.Add('multiplier = 2');
    Lines.Add('flow_scale = 1.00');
    Lines.Add('performance_mode = false');
    Lines.Add('pacing = "vsync"');
    Lines.Add('override_present_mode = true');
    Lines.Add('preserve_swapchain_image_count = false');
    Lines.Add('');
    Lines.Add('[[profile]]');
    Lines.Add('name = "vkcube"');
    Lines.Add('active_in = ["vkcube"]');
    Lines.Add('multiplier = 2');
    Lines.Add('flow_scale = 1.00');
    Lines.Add('performance_mode = false');
    Lines.Add('pacing = "vsync"');
    Lines.Add('override_present_mode = true');
    Lines.Add('preserve_swapchain_image_count = false');
    Lines.SaveToFile(OutPath);
  finally
    Lines.Free;
  end;

  // 2. Write legacy lsfg.toml
  LegacyLines := TStringList.Create;
  try
    LegacyLines.Add('version = 1');
    LegacyLines.Add('');
    LegacyLines.Add('[global]');
    if (DllP <> '') and FileExists(DllP) then
      LegacyLines.Add('dll = "' + DllP + '"')
    else
      LegacyLines.Add('# dll = "/path/to/Lossless.dll"');
    LegacyLines.Add('');
    LegacyLines.Add('[[game]]');
    LegacyLines.Add('exe = "pascube"');
    if (DllP <> '') and FileExists(DllP) then
      LegacyLines.Add('dll = "' + DllP + '"');
    LegacyLines.Add('multiplier = 2');
    LegacyLines.Add('flow_scale = 1.00');
    LegacyLines.Add('performance_mode = false');
    LegacyLines.Add('hdr_mode = false');
    LegacyLines.Add('legacy = false');
    LegacyLines.Add('experimental_present_mode = "none"');
    LegacyLines.Add('');
    LegacyLines.Add('[[game]]');
    LegacyLines.Add('exe = "vkcube"');
    if (DllP <> '') and FileExists(DllP) then
      LegacyLines.Add('dll = "' + DllP + '"');
    LegacyLines.Add('multiplier = 2');
    LegacyLines.Add('flow_scale = 1.00');
    LegacyLines.Add('performance_mode = false');
    LegacyLines.Add('hdr_mode = false');
    LegacyLines.Add('legacy = false');
    LegacyLines.Add('experimental_present_mode = "none"');

    if Assigned(FForm) and (FForm is Tgoverlayform) and (Tgoverlayform(FForm).FActiveGameName <> '') then
    begin
      ExeName := ResolveActiveGameExeName(OutDir);
      LegacyLines.Add('');
      LegacyLines.Add('[[game]]');
      LegacyLines.Add('exe = "' + ExeName + '"');
      if (DllP <> '') and FileExists(DllP) then
        LegacyLines.Add('dll = "' + DllP + '"');
      LegacyLines.Add('multiplier = 2');
      LegacyLines.Add('flow_scale = 1.00');
      LegacyLines.Add('performance_mode = false');
      LegacyLines.Add('hdr_mode = false');
      LegacyLines.Add('legacy = false');
      LegacyLines.Add('experimental_present_mode = "none"');
    end;

    LegacyLines.SaveToFile(LegacyOutPath);
    Result := LegacyOutPath;
  finally
    LegacyLines.Free;
  end;
end;

function TLosslessScalingTabHelper.GetActiveEnvVars: string;
var
  TomlP, DllP: string;
  EffectiveMethod: TInterpolationMethod;
  AfmfMult: Integer;
begin
  Result := '';
  EffectiveMethod := FInterpolationMethod;
  if EffectiveMethod = imNone then
  begin
    if FLsMultiplierTrackBar.Position > 1 then
      EffectiveMethod := imLsfg
    else
      Exit('');
  end;

  if EffectiveMethod = imAfmf then
  begin
    AfmfMult := 2;
    if Assigned(FAfmfMultiplierComboBox) then
    begin
      case FAfmfMultiplierComboBox.ItemIndex of
        1: AfmfMult := 3;
        2: AfmfMult := 4;
      end;
    end;
    Result := 'AFMF_ENABLE=1 DISABLE_LSFGVK=1 AFMF_MULTIPLIER=' + IntToStr(AfmfMult);
    
    // Performance Mode
    if Assigned(FAfmfPerfModeComboBox) then
    begin
      case FAfmfPerfModeComboBox.ItemIndex of
        1: Result := Result + ' AFMF_PERFORMANCE_MODE=quality';
        2: Result := Result + ' AFMF_PERFORMANCE_MODE=performance';
        else Result := Result + ' AFMF_PERFORMANCE_MODE=auto';
      end;
    end;

    // Search Mode
    if Assigned(FAfmfSearchModeComboBox) then
    begin
      case FAfmfSearchModeComboBox.ItemIndex of
        1: Result := Result + ' AFMF_SEARCH_MODE=standard';
        2: Result := Result + ' AFMF_SEARCH_MODE=high';
        else Result := Result + ' AFMF_SEARCH_MODE=auto';
      end;
    end;

    // Fast Motion Response
    if Assigned(FAfmfFastMotionComboBox) then
    begin
      case FAfmfFastMotionComboBox.ItemIndex of
        1: Result := Result + ' AFMF_FAST_MOTION_RESPONSE=repeat';
        else Result := Result + ' AFMF_FAST_MOTION_RESPONSE=blend';
      end;
    end;

    // Pacing
    if Assigned(FAfmfPacingCheckBox) and not FAfmfPacingCheckBox.Checked then
      Result := Result + ' AFMF_PACING=0'
    else
      Result := Result + ' AFMF_PACING=1';

    // Governor
    if Assigned(FAfmfGovernorCheckBox) and FAfmfGovernorCheckBox.Checked then
      Result := Result + ' AFMF_GOVERNOR=1'
    else
      Result := Result + ' AFMF_GOVERNOR=0';

    // Present Mode
    if Assigned(FAfmfPresentModeComboBox) and (FAfmfPresentModeComboBox.ItemIndex = 1) then
      Result := Result + ' AFMF_PRESENT_MODE=keep'
    else
      Result := Result + ' AFMF_PRESENT_MODE=auto';

    // Min FPS
    if Assigned(FAfmfMinFpsTrackBar) and (FAfmfMinFpsTrackBar.Position > 0) then
      Result := Result + ' AFMF_MIN_FPS=' + IntToStr(FAfmfMinFpsTrackBar.Position);

    // HUD Detect
    if Assigned(FAfmfHudDetectCheckBox) and not FAfmfHudDetectCheckBox.Checked then
      Result := Result + ' AFMF_HUD_DETECT=0'
    else
      Result := Result + ' AFMF_HUD_DETECT=1';

    // Gamescope
    if Assigned(FAfmfGamescopeCheckBox) and FAfmfGamescopeCheckBox.Checked then
      Result := Result + ' AFMF_GAMESCOPE=1 AFMF_EXTRA_IMAGES=' + IntToStr(5 + (AfmfMult - 2));

    // Direct Ingest
    if Assigned(FAfmfDirectIngestCheckBox) and FAfmfDirectIngestCheckBox.Checked then
      Result := Result + ' AFMF_DIRECT_INGEST=1';

    // Direct Output
    if Assigned(FAfmfDirectOutputCheckBox) and FAfmfDirectOutputCheckBox.Checked then
      Result := Result + ' AFMF_DIRECT_OUTPUT=1';

    // Async
    if Assigned(FAfmfAsyncCheckBox) and FAfmfAsyncCheckBox.Checked then
      Result := Result + ' AFMF_ASYNC=1';

    // Static SAD
    if Assigned(FAfmfStaticSadTrackBar) and (FAfmfStaticSadTrackBar.Position > 0) then
      Result := Result + ' AFMF_STATIC_BLOCK_SAD=' + IntToStr(FAfmfStaticSadTrackBar.Position);

    // Log
    if Assigned(FAfmfLogComboBox) then
    begin
      case FAfmfLogComboBox.ItemIndex of
        1: Result := Result + ' AFMF_LOG=2';
        2: Result := Result + ' AFMF_LOG=3';
      end;
    end;

    // Profile
    if Assigned(FAfmfProfileCheckBox) and FAfmfProfileCheckBox.Checked then
      Result := Result + ' AFMF_PROFILE=1';

    Exit;
  end;

  DllP := Trim(FLsDllPathEdit.Text);
  if EffectiveMethod = imLsfg then
  begin
    if SameText(ExtractFileName(DllP), 'Lossless.dll') then
      DllP := ExtractFilePath(DllP) + 'lsfg-vk.dll';
    if (DllP = '') or not FileExists(DllP) then
      Exit('');
  end
  else if EffectiveMethod = imMako then
  begin
    if SameText(ExtractFileName(DllP), 'lsfg-vk.dll') then
      DllP := ExtractFilePath(DllP) + 'Lossless.dll';
    if ((Assigned(FLsFgModelComboBox) and (FLsFgModelComboBox.ItemIndex in [1, 2, 3])) or
        (Assigned(FLsScalingMethodComboBox) and (FLsScalingMethodComboBox.ItemIndex in [1, 2]))) and
       ((DllP = '') or not FileExists(DllP)) then
      Exit('');
  end;

  if EffectiveMethod = imLsfg then
  begin
    if FLsMultiplierTrackBar.Position <= 1 then
      Exit('');
    TomlP := WriteLsfgTomlConfig;
    if (TomlP <> '') and FileExists(TomlP) then
      Result := 'ENABLE_LSFGVK=1 LSFGVK_CONFIG="' + TomlP + '" LSFG_CONFIG="' + TomlP + '"'
    else
      Result := '';
  end
  else if EffectiveMethod = imMako then
  begin
    if (FLsMultiplierTrackBar.Position <= 1) and
       (not Assigned(FLsFgModeComboBox) or (FLsFgModeComboBox.ItemIndex <> 1)) and
       (not Assigned(FLsScalingMethodComboBox) or (FLsScalingMethodComboBox.ItemIndex <= 0)) then
      Exit('');

    TomlP := WriteMakoTomlConfig;
    if (TomlP <> '') and FileExists(TomlP) then
    begin
      Result := 'ENABLE_MAKO=1 MAKO_CONFIG="' + TomlP + '"';
      if Assigned(FLsMakoHdrExposureCheckBox) and FLsMakoHdrExposureCheckBox.Checked then
        Result := Result + ' MAKO_DISABLE_HDR_EXPOSURE=0 DXVK_HDR=1'
      else
        Result := Result + ' MAKO_DISABLE_HDR_EXPOSURE=1';
      Result := Result + ' DISABLE_GAMESCOPE_WSI=1 WINE_DISABLE_VK_CHILD_WINDOW_RENDERING_HACK=1 DISABLE_LSFG=1 DISABLE_LSFGVK=1 LSFG_CONFIG="' + TomlP + '"';
      if Assigned(FForm) and (FForm is Tgoverlayform) and (Tgoverlayform(FForm).FActiveGameName <> '') then
        Result := Result + ' MAKO_PROFILE="' + ChangeFileExt(ExtractFileName(Tgoverlayform(FForm).FActiveGameName), '') + '"';
      if Assigned(FLsScalingMethodComboBox) and (FLsScalingMethodComboBox.ItemIndex > 0) then
        Result := Result + ' ENABLE_MAKO_SPATIAL_SCALING=1';
      if Assigned(FLsGpuHeadroomComboBox) and (FLsGpuHeadroomComboBox.ItemIndex > 0) then
        Result := Result + ' MAKO_GPU_HEADROOM_PERCENT=' + IntToStr(IndexToGpuHeadroomPercent(FLsGpuHeadroomComboBox.ItemIndex));
      if Assigned(FLsMakoAntiLagCheckBox) and FLsMakoAntiLagCheckBox.Checked then
        Result := Result + ' MAKO_ANTI_LAG=1 VKD3D_SWAPCHAIN_LATENCY_FRAMES=1 DXVK_CONFIG="dxgi.maxFrameLatency = 1; d3d9.maxFrameLatency = 1; dxvk.latencySleep = True; dxvk.disableNvLowLatency2 = True; dxvk.enableNvLowLatency2 = False"';
    end;
  end;
end;

procedure TLosslessScalingTabHelper.LoadLosslessConfig;
var
  Ini: TIniFile;
  CfgPath, CfgDir, TomlPath, LegacyTomlPath, DllVal, PacingVal, GpuVal, FlowVal, MultVal, MethodStr: string;
  FlowInt, MultInt, GpuIdx: Integer;
  IsLosslessOn, TomlFound: Boolean;
  LoadedMethod: TInterpolationMethod;
  MakoCfg, LegacyCfg: TMakoConfig;
begin
  if Assigned(FForm) and (FForm is Tgoverlayform) then
    Tgoverlayform(FForm).FLoadingConfig := True;
  try
    CfgPath := GetConfigFile;
    CfgDir := ExtractFilePath(CfgPath);
    TomlPath := IncludeTrailingPathDelimiter(CfgDir) + 'conf.toml';
    LegacyTomlPath := IncludeTrailingPathDelimiter(CfgDir) + 'lsfg.toml';
    
    // Set defaults
    FLsDllPathEdit.Text := '';
    FLsFgModeComboBox.ItemIndex := 0;
    FLsMultiplierTrackBar.Position := 1;
    if Assigned(FLsMultiplierValueLabel) then
      FLsMultiplierValueLabel.Caption := '1x (Disabled)';
    FLsTargetFpsTrackBar.Position := 90;
    if Assigned(FLsTargetFpsValueLabel) then
      FLsTargetFpsValueLabel.Caption := '90 FPS';
    FLsAdaptiveMaxMultComboBox.ItemIndex := 1;
    if Assigned(FLsGpuHeadroomComboBox) then
      FLsGpuHeadroomComboBox.ItemIndex := 0;
    UpdateGpuHeadroomWarning(False);
    FLsSteady2xCapCheckBox.Checked := False;
    FLsSmoothCadenceCheckBox.Checked := False;

    FLsFlowScaleTrackBar.Position := 100;
    if Assigned(FLsFlowScaleValueLabel) then
      FLsFlowScaleValueLabel.Caption := '100%';
    FLsBaseFpsCapTrackBar.Position := 0;
    if Assigned(FLsBaseFpsCapValueLabel) then
      FLsBaseFpsCapValueLabel.Caption := 'Disabled';
    FLsRefreshThresholdTrackBar.Position := 0;
    if Assigned(FLsRefreshThresholdValueLabel) then
      FLsRefreshThresholdValueLabel.Caption := 'Disabled';

    FLsFgLiveCheckBox.Checked := True;
    FLsAllowFp16CheckBox.Checked := True;
    FLsPerfModeCheckBox.Checked := False;
    FLsUltraPerfCheckBox.Checked := False;
    FLsHdrModeCheckBox.Checked := False;
    FLsNoFp16CheckBox.Checked := False;
    if Assigned(FLsOverridePresentModeCheckBox) then
      FLsOverridePresentModeCheckBox.Checked := True;
    if Assigned(FLsPreserveSwapchainCheckBox) then
      FLsPreserveSwapchainCheckBox.Checked := False;

    FLsScalingEnableCheckBox.Checked := False;
    FLsScalingMethodComboBox.ItemIndex := 0;
    FLsScalingFactorTrackBar.Position := 150;
    if Assigned(FLsScalingFactorValueLabel) then
      FLsScalingFactorValueLabel.Caption := '1.50x';
    FLsScalingSharpnessTrackBar.Position := 80;
    if Assigned(FLsScalingSharpnessValueLabel) then
      FLsScalingSharpnessValueLabel.Caption := '0.80';
    FLsScalingSupersamplingCheckBox.Checked := False;

    FLsPacingComboBox.ItemIndex := 0;
    FLsGpuComboBox.ItemIndex := 0;

    // Check if GOVERLAY_LOSSLESS and INTERPOLATION_METHOD are enabled in bgmod.conf
    IsLosslessOn := False;
    MethodStr := '';
    if FileExists(CfgPath) then
    begin
      Ini := TIniFile.Create(CfgPath);
      try
        IsLosslessOn := Ini.ReadString('Config', 'GOVERLAY_LOSSLESS', '0') = '1';
        MethodStr := LowerCase(Trim(Ini.ReadString('Config', 'INTERPOLATION_METHOD', '')));
        GpuVal := Trim(Ini.ReadString('Config', 'LS_GPU', Ini.ReadString('Env', 'LSFG_GPU', Ini.ReadString('Env', 'LSFGVK_GPU', ''))));
        if GpuVal <> '' then
        begin
          GpuIdx := StrToIntDef(GpuVal, -1) + 1;
          if (GpuIdx >= 0) and (GpuIdx < FLsGpuComboBox.Items.Count) then
            FLsGpuComboBox.ItemIndex := GpuIdx;
        end;
      finally
        Ini.Free;
      end;
    end;

    if MethodStr = 'afmf' then
      LoadedMethod := imAfmf
    else if MethodStr = 'lsfg' then
      LoadedMethod := imLsfg
    else if MethodStr = 'mako' then
      LoadedMethod := imMako
    else if MethodStr = 'none' then
      LoadedMethod := imNone
    else
    begin
      if IsLosslessOn then
      begin
        if FileExists(TomlPath) then
          LoadedMethod := imMako
        else if FileExists(LegacyTomlPath) then
          LoadedMethod := imLsfg
        else
          LoadedMethod := imMako;
      end
      else
        LoadedMethod := imNone;
    end;

    // Load AFMF settings from bgmod.conf
    if FileExists(CfgPath) then
    begin
      Ini := TIniFile.Create(CfgPath);
      try
        // Performance Mode
        MethodStr := LowerCase(Trim(Ini.ReadString('Config', 'AFMF_PERFORMANCE_MODE', 'auto')));
        if MethodStr = 'quality' then FAfmfPerfModeComboBox.ItemIndex := 1
        else if MethodStr = 'performance' then FAfmfPerfModeComboBox.ItemIndex := 2
        else FAfmfPerfModeComboBox.ItemIndex := 0;

        // Search Mode
        MethodStr := LowerCase(Trim(Ini.ReadString('Config', 'AFMF_SEARCH_MODE', 'auto')));
        if MethodStr = 'standard' then FAfmfSearchModeComboBox.ItemIndex := 1
        else if MethodStr = 'high' then FAfmfSearchModeComboBox.ItemIndex := 2
        else FAfmfSearchModeComboBox.ItemIndex := 0;

        // Fast Motion Response
        MethodStr := LowerCase(Trim(Ini.ReadString('Config', 'AFMF_FAST_MOTION_RESPONSE', 'blend')));
        if MethodStr = 'repeat' then FAfmfFastMotionComboBox.ItemIndex := 1
        else FAfmfFastMotionComboBox.ItemIndex := 0;

        // Pacing & Governor
        FAfmfPacingCheckBox.Checked := (Ini.ReadString('Config', 'AFMF_PACING', '1') = '1');
        FAfmfGovernorCheckBox.Checked := (Ini.ReadString('Config', 'AFMF_GOVERNOR', '0') = '1');

        // Frame Multiplier
        case Ini.ReadInteger('Config', AFMF_KEY_MULTIPLIER, 2) of
          3: FAfmfMultiplierComboBox.ItemIndex := 1;
          4: FAfmfMultiplierComboBox.ItemIndex := 2;
        else
          FAfmfMultiplierComboBox.ItemIndex := 0;
        end;

        // Present Mode
        MethodStr := LowerCase(Trim(Ini.ReadString('Config', 'AFMF_PRESENT_MODE', 'auto')));
        if MethodStr = 'keep' then FAfmfPresentModeComboBox.ItemIndex := 1
        else FAfmfPresentModeComboBox.ItemIndex := 0;

        // Min FPS
        FAfmfMinFpsTrackBar.Position := Ini.ReadInteger('Config', 'AFMF_MIN_FPS', 30);
        AfmfMinFpsTrackBarChange(nil);

        // Optimizations
        FAfmfHudDetectCheckBox.Checked := (Ini.ReadString('Config', 'AFMF_HUD_DETECT', '1') = '1');
        FAfmfGamescopeCheckBox.Checked := (Ini.ReadString('Config', 'AFMF_GAMESCOPE', '0') = '1');
        FAfmfDirectIngestCheckBox.Checked := (Ini.ReadString('Config', 'AFMF_DIRECT_INGEST', '0') = '1');
        FAfmfDirectOutputCheckBox.Checked := (Ini.ReadString('Config', 'AFMF_DIRECT_OUTPUT', '0') = '1');
        FAfmfAsyncCheckBox.Checked := (Ini.ReadString('Config', 'AFMF_ASYNC', '0') = '1');

        // Static SAD
        if Ini.ValueExists('Config', 'AFMF_STATIC_BLOCK_SAD') then
          FAfmfStaticSadTrackBar.Position := Ini.ReadInteger('Config', 'AFMF_STATIC_BLOCK_SAD', 0)
        else
          FAfmfStaticSadTrackBar.Position := Ini.ReadInteger('Config', 'AFMF_STATIC_SAD', 0);
        AfmfStaticSadTrackBarChange(nil);

        // Diagnostics
        MethodStr := LowerCase(Trim(Ini.ReadString('Config', 'AFMF_LOG', '0')));
        if (MethodStr = '2') or (MethodStr = 'info') then FAfmfLogComboBox.ItemIndex := 1
        else if (MethodStr = '3') or (MethodStr = 'debug') then FAfmfLogComboBox.ItemIndex := 2
        else FAfmfLogComboBox.ItemIndex := 0;

        FAfmfProfileCheckBox.Checked := (Ini.ReadString('Config', 'AFMF_PROFILE', '0') = '1');
        if Assigned(FLsMakoHdrExposureCheckBox) then
          FLsMakoHdrExposureCheckBox.Checked := (Ini.ReadString('Config', 'MAKO_HDR_EXPOSURE', '0') = '1');
      finally
        Ini.Free;
      end;
    end;

    TomlFound := False;
    if FileExists(TomlPath) then
    begin
      ParseMakoToml(TomlPath, MakoCfg);
      TomlFound := True;
      if FileExists(LegacyTomlPath) then
      begin
        ParseMakoToml(LegacyTomlPath, LegacyCfg);
        if (LegacyCfg.Pacing <> '') and (LegacyCfg.Pacing <> 'none') then
          MakoCfg.Pacing := LegacyCfg.Pacing;
        if LoadedMethod in [imLsfg, imNone] then
          MakoCfg.HdrMode := LegacyCfg.HdrMode;
      end;
    end
    else if FileExists(LegacyTomlPath) then
    begin
      ParseMakoToml(LegacyTomlPath, MakoCfg);
      TomlFound := True;
    end;

    if TomlFound then
    begin
      if MakoCfg.Dll <> '' then
        FLsDllPathEdit.Text := MakoCfg.Dll;

      if MakoCfg.Adaptive then
        FLsFgModeComboBox.ItemIndex := 1
      else
        FLsFgModeComboBox.ItemIndex := 0;
        
      if IsLosslessOn or (MakoCfg.Multiplier >= 2) or MakoCfg.Adaptive then
      begin
        MultInt := MakoCfg.Multiplier;
        if MultInt < 1 then MultInt := 1;
        if MultInt > 5 then MultInt := 5;
        FLsMultiplierTrackBar.Position := MultInt;
        MultiplierChange(nil);
      end
      else
      begin
        FLsMultiplierTrackBar.Position := 1;
        MultiplierChange(nil);
      end;

      FLsTargetFpsTrackBar.Position := MakoCfg.TargetFps;
      if Assigned(FLsTargetFpsValueLabel) then
        FLsTargetFpsValueLabel.Caption := IntToStr(MakoCfg.TargetFps) + ' FPS';

      if (MakoCfg.AdaptiveMaxMultiplier >= 2) and (MakoCfg.AdaptiveMaxMultiplier <= 5) then
        FLsAdaptiveMaxMultComboBox.ItemIndex := MakoCfg.AdaptiveMaxMultiplier - 2;

      if Assigned(FLsGpuHeadroomComboBox) then
        FLsGpuHeadroomComboBox.ItemIndex := GpuHeadroomPercentToIndex(MakoCfg.GpuHeadroomPercent);

      FLsSteady2xCapCheckBox.Checked := MakoCfg.AdaptiveAutoBaseFpsCap;
        
      FlowInt := Round(MakoCfg.FlowScale * 100);
      if FlowInt < 25 then FlowInt := 25;
      if FlowInt > 100 then FlowInt := 100;
      FLsFlowScaleTrackBar.Position := FlowInt;
      if Assigned(FLsFlowScaleValueLabel) then
        FLsFlowScaleValueLabel.Caption := IntToStr(FlowInt) + '%';

      FLsBaseFpsCapTrackBar.Position := MakoCfg.BaseFpsCap;
      BaseFpsCapChange(nil);

      FLsRefreshThresholdTrackBar.Position := MakoCfg.FrameGenRefreshThreshold;
      RefreshThresholdChange(nil);
        
      FLsFgLiveCheckBox.Checked := MakoCfg.FrameGenEnabled;
      FLsAllowFp16CheckBox.Checked := MakoCfg.AllowFp16;
      FLsNoFp16CheckBox.Checked := not MakoCfg.AllowFp16;
      FLsPerfModeCheckBox.Checked := MakoCfg.PerformanceMode;
      FLsUltraPerfCheckBox.Checked := MakoCfg.UltraPerformance;
      FLsHdrModeCheckBox.Checked := MakoCfg.HdrMode;
      if Assigned(FLsMakoProvisionedCheckBox) then
        FLsMakoProvisionedCheckBox.Checked := MakoCfg.FrameGenProvisioned;
      if Assigned(FLsFgModelComboBox) then
      begin
        if MakoCfg.FrameGenModel = 'lossless-scaling' then
        begin
          if (MakoCfg.LsfgModel = 'lsfg-4.0') or (MakoCfg.LsfgModel = 'lsfg-4') then
            FLsFgModelComboBox.ItemIndex := 1
          else if MakoCfg.PerformanceMode then
            FLsFgModelComboBox.ItemIndex := 3
          else
            FLsFgModelComboBox.ItemIndex := 2;
        end
        else
          FLsFgModelComboBox.ItemIndex := 0;
      end;
      if Assigned(FLsMakoFgModeComboBox) then
      begin
        if MakoCfg.MakoFgMode = 'quality' then FLsMakoFgModeComboBox.ItemIndex := 0
        else if MakoCfg.MakoFgMode = 'performance' then FLsMakoFgModeComboBox.ItemIndex := 2
        else if MakoCfg.MakoFgMode = 'extra-performance' then FLsMakoFgModeComboBox.ItemIndex := 3
        else FLsMakoFgModeComboBox.ItemIndex := 1;
      end;
      if Assigned(FLsMakoHdrQualityComboBox) then
      begin
        if MakoCfg.HdrQuality = 'balanced' then FLsMakoHdrQualityComboBox.ItemIndex := 1
        else if MakoCfg.HdrQuality = 'quality' then FLsMakoHdrQualityComboBox.ItemIndex := 2
        else FLsMakoHdrQualityComboBox.ItemIndex := 0;
      end;
      if Assigned(FLsMakoAntiLagCheckBox) then
        FLsMakoAntiLagCheckBox.Checked := MakoCfg.AntiLag;
      if Assigned(FLsMakoMailboxCheckBox) then
        FLsMakoMailboxCheckBox.Checked := MakoCfg.MailboxCompat;
      if Assigned(FLsMakoSwapchainCheckBox) then
        FLsMakoSwapchainCheckBox.Checked := MakoCfg.SwapchainCompat;
      if Assigned(FLsMakoOverlayCheckBox) then
        FLsMakoOverlayCheckBox.Checked := MakoCfg.Overlay;
      if Assigned(FLsMakoOverlayStyleComboBox) then
      begin
        if MakoCfg.OverlayStyle = 'bar' then FLsMakoOverlayStyleComboBox.ItemIndex := 1
        else if MakoCfg.OverlayStyle = 'fps-only' then FLsMakoOverlayStyleComboBox.ItemIndex := 2
        else FLsMakoOverlayStyleComboBox.ItemIndex := 0;
      end;
      if Assigned(FLsMakoOverlayPosComboBox) then
      begin
        if FLsMakoOverlayPosComboBox.Items.IndexOf(MakoCfg.OverlayPosition) >= 0 then
          FLsMakoOverlayPosComboBox.ItemIndex := FLsMakoOverlayPosComboBox.Items.IndexOf(MakoCfg.OverlayPosition)
        else
          FLsMakoOverlayPosComboBox.ItemIndex := 0;
      end;
      if Assigned(FLsMakoOverlayBarPosComboBox) then
      begin
        if MakoCfg.OverlayBarPosition = 'bottom' then FLsMakoOverlayBarPosComboBox.ItemIndex := 1
        else FLsMakoOverlayBarPosComboBox.ItemIndex := 0;
      end;
      if Assigned(FLsMakoOverlaySizeComboBox) then
      begin
        if MakoCfg.OverlaySize = 'small' then FLsMakoOverlaySizeComboBox.ItemIndex := 0
        else if MakoCfg.OverlaySize = 'large' then FLsMakoOverlaySizeComboBox.ItemIndex := 2
        else FLsMakoOverlaySizeComboBox.ItemIndex := 1;
      end;
      if Assigned(FLsMakoOverlayOpacityTrackBar) then
      begin
        FLsMakoOverlayOpacityTrackBar.Position := MakoCfg.OverlayOpacity;
        if Assigned(FLsMakoOverlayOpacityValueLabel) then
          FLsMakoOverlayOpacityValueLabel.Caption := IntToStr(FLsMakoOverlayOpacityTrackBar.Position) + '%';
      end;
      if Assigned(FLsOverridePresentModeCheckBox) then
        FLsOverridePresentModeCheckBox.Checked := MakoCfg.OverridePresentMode;
      if Assigned(FLsPreserveSwapchainCheckBox) then
        FLsPreserveSwapchainCheckBox.Checked := MakoCfg.PreserveSwapchainImageCount;

      if not MakoCfg.ScalingEnabled then
        FLsScalingMethodComboBox.ItemIndex := 0
      else if MakoCfg.ScalingMethod = 'ls1-performance' then
        FLsScalingMethodComboBox.ItemIndex := 2
      else if MakoCfg.ScalingMethod = 'mako' then
        FLsScalingMethodComboBox.ItemIndex := 3
      else if MakoCfg.ScalingMethod = 'native' then
        FLsScalingMethodComboBox.ItemIndex := 4
      else
        FLsScalingMethodComboBox.ItemIndex := 1;

      FLsScalingEnableCheckBox.Checked := (FLsScalingMethodComboBox.ItemIndex > 0);
      FLsScalingEnableToggle.Checked := (FLsScalingMethodComboBox.ItemIndex > 0);

      FLsScalingFactorTrackBar.Position := Round(MakoCfg.ScalingFactor * 100);
      ScalingFactorChange(nil);

      FLsScalingSharpnessTrackBar.Position := Round(MakoCfg.ScalingSharpness * 100);
      ScalingSharpnessChange(nil);

      FLsScalingSupersamplingCheckBox.Checked := MakoCfg.ScalingSupersampling;
      
      PacingVal := LowerCase(Trim(MakoCfg.Pacing));
      if PacingVal = 'none' then FLsPacingComboBox.ItemIndex := 1
      else FLsPacingComboBox.ItemIndex := 0;
    end;

    // Fallback migration: if toml not found, check legacy bgmod.conf keys
    if not TomlFound and FileExists(CfgPath) then
    begin
      Ini := TIniFile.Create(CfgPath);
      try
        DllVal := Ini.ReadString('Config', 'LS_DLL_PATH', Ini.ReadString('Env', 'LSFG_DLL_PATH', Ini.ReadString('Env', 'LSFGVK_DLL_PATH', '')));
        if DllVal <> '' then
          FLsDllPathEdit.Text := DllVal;
          
        MultVal := Ini.ReadString('Config', 'LS_MULTIPLIER', Ini.ReadString('Env', 'LSFG_MULTIPLIER', Ini.ReadString('Env', 'LSFGVK_MULTIPLIER', '0')));
        MultInt := StrToIntDef(MultVal, 0);
        if IsLosslessOn and (MultInt >= 2) then
        begin
          if MultInt < 1 then MultInt := 1;
          if MultInt > 5 then MultInt := 5;
          FLsMultiplierTrackBar.Position := MultInt;
          MultiplierChange(nil);
        end
        else
        begin
          FLsMultiplierTrackBar.Position := 1;
          MultiplierChange(nil);
        end;
          
        FlowVal := Ini.ReadString('Config', 'LS_FLOW_SCALE', Ini.ReadString('Env', 'LSFG_FLOW_SCALE', Ini.ReadString('Env', 'LSFGVK_FLOW_SCALE', '')));
        if FlowVal <> '' then
        begin
          if Pos('.', FlowVal) > 0 then
            FlowInt := Round(StrToFloatDef(StringReplace(FlowVal, '.', DefaultFormatSettings.DecimalSeparator, []), 0.90) * 100)
          else
            FlowInt := StrToIntDef(FlowVal, 90);
          if FlowInt < 25 then FlowInt := 25;
          if FlowInt > 100 then FlowInt := 100;
          FLsFlowScaleTrackBar.Position := FlowInt;
          if Assigned(FLsFlowScaleValueLabel) then
            FLsFlowScaleValueLabel.Caption := IntToStr(FlowInt) + '%';
        end;
        
        FLsPerfModeCheckBox.Checked := (Ini.ReadString('Config', 'LS_PERFORMANCE_MODE', Ini.ReadString('Env', 'LSFG_PERFORMANCE_MODE', Ini.ReadString('Env', 'LSFGVK_PERFORMANCE_MODE', '0'))) = '1');
        FLsHdrModeCheckBox.Checked := (Ini.ReadString('Config', 'LS_HDR_MODE', Ini.ReadString('Env', 'LSFG_HDR_MODE', Ini.ReadString('Env', 'LSFGVK_HDR_MODE', '0'))) = '1');
        FLsNoFp16CheckBox.Checked := (Ini.ReadString('Config', 'LS_NO_FP16', Ini.ReadString('Env', 'LSFG_LEGACY', Ini.ReadString('Env', 'LSFGVK_NO_FP16', '0'))) = '1');
        FLsAllowFp16CheckBox.Checked := not FLsNoFp16CheckBox.Checked;
        if Assigned(FLsOverridePresentModeCheckBox) then
          FLsOverridePresentModeCheckBox.Checked := (Ini.ReadString('Config', 'LS_OVERRIDE_PRESENT_MODE', Ini.ReadString('Env', 'LS_OVERRIDE_PRESENT_MODE', '1')) = '1');
        if Assigned(FLsPreserveSwapchainCheckBox) then
          FLsPreserveSwapchainCheckBox.Checked := (Ini.ReadString('Config', 'LS_PRESERVE_SWAPCHAIN_IMAGE_COUNT', Ini.ReadString('Env', 'LS_PRESERVE_SWAPCHAIN_IMAGE_COUNT', '0')) = '1');
        
        PacingVal := LowerCase(Trim(Ini.ReadString('Config', 'LS_PACING', Ini.ReadString('Env', 'LSFG_EXPERIMENTAL_PRESENT_MODE', Ini.ReadString('Env', 'LSFGVK_PACING', 'vsync')))));
        if PacingVal = 'none' then FLsPacingComboBox.ItemIndex := 1
        else FLsPacingComboBox.ItemIndex := 0;

        if Assigned(FLsGpuHeadroomComboBox) then
          FLsGpuHeadroomComboBox.ItemIndex :=
            GpuHeadroomPercentToIndex(Ini.ReadInteger('Config', 'MAKO_GPU_HEADROOM_PERCENT', 0));
      finally
        Ini.Free;
      end;
    end;

    // Fallback: detect DLL from Steam if not already configured
    if Trim(FLsDllPathEdit.Text) = '' then
      FLsDllPathEdit.Text := DetectSteamLosslessDll(LoadedMethod = imLsfg)
    else
    begin
      if (LoadedMethod = imLsfg) and SameText(ExtractFileName(FLsDllPathEdit.Text), 'Lossless.dll') then
        FLsDllPathEdit.Text := ExtractFilePath(FLsDllPathEdit.Text) + 'lsfg-vk.dll'
      else if (LoadedMethod = imMako) and SameText(ExtractFileName(FLsDllPathEdit.Text), 'lsfg-vk.dll') then
        FLsDllPathEdit.Text := ExtractFilePath(FLsDllPathEdit.Text) + 'Lossless.dll';
    end;

    SetInterpolationMethod(LoadedMethod);
  finally
    if Assigned(FForm) and (FForm is Tgoverlayform) then
      Tgoverlayform(FForm).FLoadingConfig := False;
  end;
  
  UpdateControlsEnabled;
  UpdateDllStatus;
  UpdateEngineStatus;
  UpdateMigrationAlertState;
  UpdateGpuHeadroomWarning(False);
  if Assigned(FLsDllPathEdit) then
  begin
    FLsDllPathEdit.SelStart := 0;
    FLsDllPathEdit.SelLength := 0;
  end;
  ReflowLosslessScalingTab(FLsScrollBox.ClientWidth);
end;

procedure TLosslessScalingTabHelper.SaveLosslessConfig;
var
  Ini: TIniFile;
  CfgPath, CfgDir, DllPath, MethodStr: string;
  IsEnabled, ToolEnabled: Boolean;
  AfmfMult: Integer;
begin
  ToolEnabled := (FInterpolationMethod <> imNone);
  if Assigned(FForm) and (FForm is Tgoverlayform) then
  begin
    Tgoverlayform(FForm).EnsureActiveGameProfilePromoted;
    ToolEnabled := ToolEnabled and Tgoverlayform(FForm).FNavToolEnabled[2];
  end;
  UpdateControlsEnabled;
  CfgPath := GetConfigFile;
  CfgDir := ExtractFilePath(CfgPath);
  if not DirectoryExists(CfgDir) then
    ForceDirectories(CfgDir);
    
  DllPath := Trim(FLsDllPathEdit.Text);
  if FInterpolationMethod = imAfmf then
    IsEnabled := True
  else if FInterpolationMethod = imMako then
    IsEnabled := ((not ((Assigned(FLsFgModelComboBox) and (FLsFgModelComboBox.ItemIndex in [1, 2, 3])) or
                        (Assigned(FLsScalingMethodComboBox) and (FLsScalingMethodComboBox.ItemIndex in [1, 2])))) or
                  ((DllPath <> '') and FileExists(DllPath))) and
                 ((FLsMultiplierTrackBar.Position > 1) or
                  (Assigned(FLsFgModeComboBox) and (FLsFgModeComboBox.ItemIndex = 1)) or
                  (Assigned(FLsScalingMethodComboBox) and (FLsScalingMethodComboBox.ItemIndex > 0)))
  else
    IsEnabled := (FInterpolationMethod <> imNone) and (DllPath <> '') and FileExists(DllPath) and
                 ((FLsMultiplierTrackBar.Position > 1) or
                  (Assigned(FLsFgModeComboBox) and (FLsFgModeComboBox.ItemIndex = 1)) or
                  (Assigned(FLsScalingMethodComboBox) and (FLsScalingMethodComboBox.ItemIndex > 0)));
  
  Ini := TIniFile.Create(CfgPath);
  try
    case FInterpolationMethod of
      imAfmf: MethodStr := 'afmf';
      imLsfg: MethodStr := 'lsfg';
      imMako: MethodStr := 'mako';
    else
      MethodStr := 'none';
    end;
    Ini.WriteString('Config', 'INTERPOLATION_METHOD', MethodStr);

    if Assigned(FLsGpuComboBox) and (FLsGpuComboBox.ItemIndex > 0) then
      Ini.WriteString('Config', 'LS_GPU', IntToStr(FLsGpuComboBox.ItemIndex - 1))
    else
      Ini.DeleteKey('Config', 'LS_GPU');

    if Assigned(FLsGpuHeadroomComboBox) then
      Ini.WriteInteger('Config', 'MAKO_GPU_HEADROOM_PERCENT',
        IndexToGpuHeadroomPercent(FLsGpuHeadroomComboBox.ItemIndex))
    else
      Ini.WriteInteger('Config', 'MAKO_GPU_HEADROOM_PERCENT', 0);

    if FInterpolationMethod = imAfmf then
    begin
      if ToolEnabled then
        Ini.WriteString('Config', 'GOVERLAY_LOSSLESS', '1')
      else
        Ini.WriteString('Config', 'GOVERLAY_LOSSLESS', '0');

      // Performance Mode
      case FAfmfPerfModeComboBox.ItemIndex of
        1: Ini.WriteString('Config', 'AFMF_PERFORMANCE_MODE', 'quality');
        2: Ini.WriteString('Config', 'AFMF_PERFORMANCE_MODE', 'performance');
        else Ini.WriteString('Config', 'AFMF_PERFORMANCE_MODE', 'auto');
      end;

      // Search Mode
      case FAfmfSearchModeComboBox.ItemIndex of
        1: Ini.WriteString('Config', 'AFMF_SEARCH_MODE', 'standard');
        2: Ini.WriteString('Config', 'AFMF_SEARCH_MODE', 'high');
        else Ini.WriteString('Config', 'AFMF_SEARCH_MODE', 'auto');
      end;

      // Fast Motion Response
      case FAfmfFastMotionComboBox.ItemIndex of
        1: Ini.WriteString('Config', 'AFMF_FAST_MOTION_RESPONSE', 'repeat');
        else Ini.WriteString('Config', 'AFMF_FAST_MOTION_RESPONSE', 'blend');
      end;

      // Pacing & Governor
      if FAfmfPacingCheckBox.Checked then
        Ini.WriteString('Config', 'AFMF_PACING', '1')
      else
        Ini.WriteString('Config', 'AFMF_PACING', '0');

      if FAfmfGovernorCheckBox.Checked then
        Ini.WriteString('Config', 'AFMF_GOVERNOR', '1')
      else
        Ini.WriteString('Config', 'AFMF_GOVERNOR', '0');

      // Frame Multiplier
      case FAfmfMultiplierComboBox.ItemIndex of
        1: AfmfMult := 3;
        2: AfmfMult := 4;
      else
        AfmfMult := 2;
      end;
      Ini.WriteInteger('Config', AFMF_KEY_MULTIPLIER, AfmfMult);

      // Present Mode
      if FAfmfPresentModeComboBox.ItemIndex = 1 then
        Ini.WriteString('Config', 'AFMF_PRESENT_MODE', 'keep')
      else
        Ini.WriteString('Config', 'AFMF_PRESENT_MODE', 'auto');

      // Min FPS
      Ini.WriteInteger('Config', 'AFMF_MIN_FPS', FAfmfMinFpsTrackBar.Position);

      // Optimizations
      if FAfmfHudDetectCheckBox.Checked then
        Ini.WriteString('Config', 'AFMF_HUD_DETECT', '1')
      else
        Ini.WriteString('Config', 'AFMF_HUD_DETECT', '0');

      if FAfmfGamescopeCheckBox.Checked then
        Ini.WriteString('Config', 'AFMF_GAMESCOPE', '1')
      else
        Ini.WriteString('Config', 'AFMF_GAMESCOPE', '0');

      if FAfmfDirectIngestCheckBox.Checked then
        Ini.WriteString('Config', 'AFMF_DIRECT_INGEST', '1')
      else
        Ini.WriteString('Config', 'AFMF_DIRECT_INGEST', '0');

      if FAfmfDirectOutputCheckBox.Checked then
        Ini.WriteString('Config', 'AFMF_DIRECT_OUTPUT', '1')
      else
        Ini.WriteString('Config', 'AFMF_DIRECT_OUTPUT', '0');

      if FAfmfAsyncCheckBox.Checked then
        Ini.WriteString('Config', 'AFMF_ASYNC', '1')
      else
        Ini.WriteString('Config', 'AFMF_ASYNC', '0');

      Ini.WriteInteger('Config', 'AFMF_STATIC_BLOCK_SAD', FAfmfStaticSadTrackBar.Position);

      // Diagnostics
      case FAfmfLogComboBox.ItemIndex of
        1: Ini.WriteString('Config', 'AFMF_LOG', '2');
        2: Ini.WriteString('Config', 'AFMF_LOG', '3');
        else Ini.WriteString('Config', 'AFMF_LOG', '0');
      end;

      if FAfmfProfileCheckBox.Checked then
        Ini.WriteString('Config', 'AFMF_PROFILE', '1')
      else
        Ini.WriteString('Config', 'AFMF_PROFILE', '0');
    end
    else
    begin
      // If not AFMF, prune AFMF keys from [Config]
      Ini.DeleteKey('Config', 'AFMF_PERFORMANCE_MODE');
      Ini.DeleteKey('Config', 'AFMF_SEARCH_MODE');
      Ini.DeleteKey('Config', 'AFMF_FAST_MOTION_RESPONSE');
      Ini.DeleteKey('Config', 'AFMF_PACING');
      Ini.DeleteKey('Config', 'AFMF_GOVERNOR');
      Ini.DeleteKey('Config', AFMF_KEY_MULTIPLIER);
      Ini.DeleteKey('Config', 'AFMF_PRESENT_MODE');
      Ini.DeleteKey('Config', 'AFMF_MIN_FPS');
      Ini.DeleteKey('Config', 'AFMF_HUD_DETECT');
      Ini.DeleteKey('Config', 'AFMF_GAMESCOPE');
      Ini.DeleteKey('Config', 'AFMF_DIRECT_INGEST');
      Ini.DeleteKey('Config', 'AFMF_DIRECT_OUTPUT');
      Ini.DeleteKey('Config', 'AFMF_ASYNC');
      Ini.DeleteKey('Config', 'AFMF_STATIC_BLOCK_SAD');
      Ini.DeleteKey('Config', 'AFMF_STATIC_SAD');
      Ini.DeleteKey('Config', 'AFMF_LOG');
      Ini.DeleteKey('Config', 'AFMF_PROFILE');
    end;

    if IsEnabled and (FInterpolationMethod <> imAfmf) then
    begin
      if ToolEnabled then
        Ini.WriteString('Config', 'GOVERLAY_LOSSLESS', '1')
      else
        Ini.WriteString('Config', 'GOVERLAY_LOSSLESS', '0');

      // Prune redundant LS_* keys from [Config]
      Ini.DeleteKey('Config', 'LS_DLL_PATH');
      Ini.DeleteKey('Config', 'LS_MULTIPLIER');
      Ini.DeleteKey('Config', 'LS_FLOW_SCALE');
      Ini.DeleteKey('Config', 'LS_PERFORMANCE_MODE');
      Ini.DeleteKey('Config', 'LS_HDR_MODE');
      Ini.DeleteKey('Config', 'LS_NO_FP16');
      Ini.DeleteKey('Config', 'LS_PACING');
      Ini.DeleteKey('Config', 'LS_OVERRIDE_PRESENT_MODE');
      Ini.DeleteKey('Config', 'LS_PRESERVE_SWAPCHAIN_IMAGE_COUNT');

      // Prune legacy keys from [Env]
      Ini.DeleteKey('Env', 'LSFG_DLL_PATH');
      Ini.DeleteKey('Env', 'LSFG_MULTIPLIER');
      Ini.DeleteKey('Env', 'LSFG_FLOW_SCALE');
      Ini.DeleteKey('Env', 'LSFG_PERFORMANCE_MODE');
      Ini.DeleteKey('Env', 'LSFG_HDR_MODE');
      Ini.DeleteKey('Env', 'LSFG_LEGACY');
      Ini.DeleteKey('Env', 'LSFG_EXPERIMENTAL_PRESENT_MODE');
      Ini.DeleteKey('Env', 'LSFG_GPU');
      Ini.DeleteKey('Env', 'LSFGVK_ENV');
      Ini.DeleteKey('Env', 'LSFGVK_DLL_PATH');
      Ini.DeleteKey('Env', 'LSFGVK_MULTIPLIER');
      Ini.DeleteKey('Env', 'LSFGVK_FLOW_SCALE');
      Ini.DeleteKey('Env', 'LSFGVK_PERFORMANCE_MODE');
      Ini.DeleteKey('Env', 'LSFGVK_HDR_MODE');
      Ini.DeleteKey('Env', 'LSFGVK_NO_FP16');
      Ini.DeleteKey('Env', 'LSFGVK_PACING');
      Ini.DeleteKey('Env', 'LSFGVK_GPU');
      Ini.DeleteKey('Env', 'LS_OVERRIDE_PRESENT_MODE');
      Ini.DeleteKey('Env', 'LS_PRESERVE_SWAPCHAIN_IMAGE_COUNT');

      if FInterpolationMethod = imLsfg then
      begin
        WriteLsfgTomlConfig(CfgDir);
      end
      else if FInterpolationMethod = imMako then
      begin
        if Assigned(FLsMakoHdrExposureCheckBox) and FLsMakoHdrExposureCheckBox.Checked then
          Ini.WriteString('Config', 'MAKO_HDR_EXPOSURE', '1')
        else
          Ini.WriteString('Config', 'MAKO_HDR_EXPOSURE', '0');
        Ini.DeleteKey('Env', 'PROTON_ENABLE_WAYLAND');
        WriteMakoTomlConfig(CfgDir);
      end;
    end
    else if not IsEnabled then
    begin
      Ini.WriteString('Config', 'GOVERLAY_LOSSLESS', '0');
      Ini.DeleteKey('Config', 'LS_DLL_PATH');
      Ini.DeleteKey('Config', 'LS_MULTIPLIER');
      Ini.DeleteKey('Config', 'LS_FLOW_SCALE');
      Ini.DeleteKey('Config', 'LS_PERFORMANCE_MODE');
      Ini.DeleteKey('Config', 'LS_HDR_MODE');
      Ini.DeleteKey('Config', 'LS_NO_FP16');
      Ini.DeleteKey('Config', 'LS_PACING');
      Ini.DeleteKey('Config', 'LS_OVERRIDE_PRESENT_MODE');
      Ini.DeleteKey('Config', 'LS_PRESERVE_SWAPCHAIN_IMAGE_COUNT');

      Ini.DeleteKey('Env', 'LSFG_DLL_PATH');
      Ini.DeleteKey('Env', 'LSFG_MULTIPLIER');
      Ini.DeleteKey('Env', 'LSFG_FLOW_SCALE');
      Ini.DeleteKey('Env', 'LSFG_PERFORMANCE_MODE');
      Ini.DeleteKey('Env', 'LSFG_HDR_MODE');
      Ini.DeleteKey('Env', 'LSFG_LEGACY');
      Ini.DeleteKey('Env', 'LSFG_EXPERIMENTAL_PRESENT_MODE');
      Ini.DeleteKey('Env', 'LSFG_GPU');
      Ini.DeleteKey('Env', 'LSFGVK_ENV');
      Ini.DeleteKey('Env', 'LSFGVK_DLL_PATH');
      Ini.DeleteKey('Env', 'LSFGVK_MULTIPLIER');
      Ini.DeleteKey('Env', 'LSFGVK_FLOW_SCALE');
      Ini.DeleteKey('Env', 'LSFGVK_PERFORMANCE_MODE');
      Ini.DeleteKey('Env', 'LSFGVK_HDR_MODE');
      Ini.DeleteKey('Env', 'LSFGVK_NO_FP16');
      Ini.DeleteKey('Env', 'LSFGVK_PACING');
      Ini.DeleteKey('Env', 'LSFGVK_GPU');
      Ini.DeleteKey('Env', 'LS_OVERRIDE_PRESENT_MODE');
      Ini.DeleteKey('Env', 'LS_PRESERVE_SWAPCHAIN_IMAGE_COUNT');

      if FileExists(IncludeTrailingPathDelimiter(CfgDir) + 'conf.toml') then
        DeleteFile(IncludeTrailingPathDelimiter(CfgDir) + 'conf.toml');
      if FileExists(IncludeTrailingPathDelimiter(CfgDir) + 'lsfg.toml') then
        DeleteFile(IncludeTrailingPathDelimiter(CfgDir) + 'lsfg.toml');
    end;
  finally
    Ini.Free;
  end;
  if Assigned(FForm) and (FForm is Tgoverlayform) and (not Tgoverlayform(FForm).FLoadingConfig) then
    Tgoverlayform(FForm).LoadGameToggleStates;
end;

end.
