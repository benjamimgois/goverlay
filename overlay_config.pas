unit overlay_config;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, IniFiles, FileUtil, StrUtils, Graphics, configfile, configmanager, overlay_utils, configkeys, bgmod_resources, systemdetector, apputils, game_discovery;

const
  // GpuFramesJouleCaption, CoreLoadTypeCaption, FrametimeTypeCaption,
  // FpsAvgCaption and PciDevText are matched against these values below.
  // They are the state the UI reports, not the text it shows.
  MANGO_CAPTION_FRAMES_PER_JOULE = 'Frames / Joule';
  MANGO_CAPTION_JOULES_PER_FRAME = 'Joules / Frame';
  MANGO_CAPTION_CORE_PERCENT     = 'Percent';
  MANGO_CAPTION_CORE_GRAPH       = 'Graph';
  MANGO_CAPTION_FRAMETIME_CURVE  = 'Curve';
  MANGO_CAPTION_FRAMETIME_HIST   = 'Histogram';
  MANGO_CAPTION_FPS_1PCT_LOW     = '1% low';
  MANGO_CAPTION_FPS_01PCT_LOW    = '0.1% low';
  MANGO_PCIDEV_BOTH_GPUS         = 'Use both GPUs';

  // FPC marks faSymLink platform-specific. Goverlay only targets Unix, where
  // this is its stable attribute bit, and FindFirst needs it to list symlinks.
  FA_SYMLINK = $00000400;

type
  TVkBasaltSettings = record
    BasaltFolder: string;
    BasaltCfgFile: string;
    Version: string;
    Channel: string;
    ToggleKey: string;
    CasPosition: Integer;
    FxaaPosition: Integer;
    SmaaPosition: Integer;
    DlsPosition: Integer;
    ReshadeEffects: TStrings;
    PipelineEffects: TStrings;
    ActiveGameName: string;
    LutEnabled: Boolean;
    LutFile: string;
  end;

  TVkPostSettings = record
    PostFolder: string;
    PostCfgFile: string;
    Version: string;
    Channel: string;
    ActiveGameName: string;
    // Behavior & Hotkeys
    ToggleKey: string;
    ToggleMode: string; // 'press' or 'hold'
    EnableOnLaunch: Boolean;
    ReloadOnConfigChange: Boolean;
    ReloadOnShaderChange: Boolean;
    ReloadKey: string;
    MenuKey: string;
    SplitKey: string;
    SplitPosition: Double;
    SplitViewOnLaunch: Boolean;
    ScreenshotKey: string;
    ScreenshotDir: string;
    ScreenshotOriginal: Boolean;
    ScreenshotHdr: Boolean;
    ScreenshotHdrFormat: string; // 'avif' or 'png'
    ScreenshotClipboard: Boolean;
    // Controller Buttons
    ToggleButton: string;
    MenuButton: string;
    ScreenshotButton: string;
    SplitButton: string;
    PresetButton: string;
    ReloadButton: string;
    TimingsButton: string;
    // Performance, Latency, Upscaling, Frame Gen, BFI/CRT
    FpsLimit: Integer;
    FpsLimitMethod: string; // 'late' or 'early'
    MaxFrameLatency: Integer; // 0..3
    Upscale: string; // 'off', 'fsr', 'nis', 'temporal', 'sharp', 'integer', 'bilinear'
    RenderScale: Double; // 0.25..1.0
    RenderResolution: string;
    UpscaleSharpness: Double; // 0.0..1.0
    FrameGeneration: string; // 'off', 'on', '3', '4', 'adaptive'
    FrameGenerationMax: Integer; // 2..4
    RefreshRate: Integer; // 0 = auto
    BfiEnabled: Boolean;
    BfiFrames: Integer;
    CrtBeamEnabled: Boolean;
    CrtBeamFrames: Integer;
    CrtBeamGamma: Double;
    // OSD & Bypass & Stability
    OsdEnabled: Boolean;
    OsdDuration: Double;
    OsdPosition: string; // 'top-left', 'top-right', 'bottom-left', 'bottom-right'
    OsdScale: Integer;
    OsdOnLaunch: Boolean;
    ShowTimings: Boolean;
    TimingsKey: string;
    Language: string; // 'auto', 'en', 'es', 'pt', 'fr', 'de', 'it'
    RemoteControl: Boolean;
    ShaderCache: Boolean;
    CrashGuard: Boolean;
    MenuBlocksGame: Boolean;
    BypassApps: string;
    Bypass: Boolean;
    DesktopEffects: string;
    // Upscaling Wayland & Performance Mode (v1.4.0)
    OutputResolution: string;
    PerformanceTarget: Integer;
    PerformanceKeep: string;
    DepthBeforeClear: Boolean;
    // HUD Protection (v1.4.0)
    HudEnabled: Boolean;
    HudDetect: Boolean;
    HudSensitivity: Double;
    HudShow: Boolean;
    HudAreas: string;
    HudExceptAreas: string;
    // Display HDR & Color Profile
    HdrScreenPeak: Integer; // 100..10000
    HdrScreenPaperWhite: Integer; // 80..500
    ScreenProfile: string;
    ScreenProfileCurves: Boolean;
    // CAS
    CasEnabled: Boolean;
    CasSharpness: Double;
    CasAntiHalo: Double;
    CasLumaOnly: Boolean;
    CasDenoise: Double;
    // RCAS
    RcasEnabled: Boolean;
    RcasSharpness: Double;
    RcasDenoise: Boolean;
    // NIS
    NisEnabled: Boolean;
    NisSharpness: Double;
    // DLS
    DlsEnabled: Boolean;
    DlsSharpness: Double;
    DlsDenoise: Double;
    // FXAA
    FxaaEnabled: Boolean;
    FxaaQualitySubpix: Double;
    FxaaQualityEdgeThreshold: Double;
    FxaaQualityEdgeThresholdMin: Double;
    // SMAA
    SmaaEnabled: Boolean;
    SmaaEdgeDetection: string; // 'luma', 'color', 'depth'
    SmaaThreshold: Double;
    SmaaDepthThreshold: Double;
    SmaaMaxSearchSteps: Integer;
    SmaaMaxSearchStepsDiag: Integer;
    SmaaCornerRounding: Integer;
    // CMAA2
    Cmaa2Enabled: Boolean;
    Cmaa2Quality: string; // 'low', 'medium', 'high', 'ultra'
    Cmaa2ExtraSharpness: Boolean;
    // TAA
    TaaEnabled: Boolean;
    TaaBlend: Double;
    TaaMotionEstimation: Boolean;
    TaaSharpen: Double;
    // Depth
    DepthCapture: Boolean;
    DepthCaptureLive: Boolean;
    DepthInputIsUpsideDown: Boolean;
    DepthInputIsReverse: Boolean;
    DepthInputIsLogarithmic: Boolean;
    DepthMultiplier: Double;
    DepthLinearizationFarPlane: Double;
    // Deband
    DebandEnabled: Boolean;
    DebandThreshold: Double;
    DebandWeber: Double;
    DebandAvgdiff: Double;
    DebandMaxdiff: Double;
    DebandMiddiff: Double;
    DebandRange: Double;
    DebandIterations: Integer;
    // Color
    ColorEnabled: Boolean;
    ColorBrightness: Double;
    ColorContrast: Double;
    ColorGamma: Double;
    ColorSaturation: Double;
    ColorVibrance: Double;
    ColorTemperature: Double;
    ColorTint: Double;
    // Colorblind
    ColorblindEnabled: Boolean;
    ColorblindType: string; // 'protanopia', 'deuteranopia', 'tritanopia', 'achromatopsia'
    ColorblindMode: string; // 'correct', 'simulate'
    ColorblindStrength: Double;
    // Auto HDR
    AutoHdrEnabled: Boolean;
    AutoHdrPeakBrightness: Integer;
    AutoHdrPaperWhite: Integer;
    AutoHdrHighlights: Double;
    AutoHdrGamma: Double;
    AutoHdrFormat: string; // 'hdr10', 'scrgb'
    // HDR Tone Mapping
    HdrTonemapEnabled: Boolean;
    HdrPeakBrightness: Integer;
    HdrGamePeak: Integer;
    HdrBlackLevel: Double;
    HdrSaturation: Double;
    HdrBrightness: Double;
    // Grain
    GrainEnabled: Boolean;
    GrainIntensity: Double;
    GrainSize: Double;
    GrainColored: Boolean;
    // Vignette
    VignetteEnabled: Boolean;
    VignetteStrength: Double;
    VignetteRadius: Double;
    VignetteSoftness: Double;
    // LUT
    LutEnabled: Boolean;
    LutFile: string;
    LutInterpolation: string; // 'tetrahedral', 'trilinear'
    LutDither: Boolean;
    LutStrength: Double;
    // ReShade FX, RetroArch & Pipeline & Presets
    ReshadeIncludePath: string;
    ReshadeTexturePath: string;
    ReshadeDefines: string;
    RetroarchShaderPath: string;
    RetroarchLibrary: string;
    ReshadeEffects: TStrings;
    ReshadeUniforms: TStrings;
    PipelineEffects: TStrings;
    PresetKey: string;
    DefaultPreset: string;
    PresetsRaw: TStrings;
  end;

  TVkPostFxUniformKind = (ufkFloat, ufkInt, ufkBool, ufkCombo, ufkFloat2, ufkFloat3);

  TVkPostFxUniform = record
    Key: string;
    ULabel: string;
    Tooltip: string;
    Category: string;
    Kind: TVkPostFxUniformKind;
    MinVal: Double;
    MaxVal: Double;
    StepVal: Double;
    DefaultFloat: Double;
    DefaultBool: Boolean;
    DefaultInt: Integer;
    DefaultVec: array[0..2] of Double;
    ComboItems: TStringArray;
  end;

  TVkPostFxUniformArray = array of TVkPostFxUniform;

  TVkSumiSettings = record
    SumiFolder: string;
    SumiCfgFile: string;
    Version: string;
    Channel: string;
    Enabled: Boolean;
    ToggleKeys: string;
    TrackbarPositions: array[0..14] of Integer;
    Compare: Boolean;
    Daltonize: Integer;
    ActiveGameName: string;
  end;

  TOptiScalerSettings = record
    ActiveGameName: string;
    Version: string;
    Channel: string;
    FilenameItemIndex: Integer;
    EmuFp8Checked: Boolean;
    ShortcutKey: string;
    MenuScalePosition: Integer;
    OverrideChecked: Boolean;
    SpoofChecked: Boolean;
    FsrversionItemIndex: Integer;
    FsrVersionName: string;
    OptipatcherChecked: Boolean;
    OptVersionItemIndex: Integer;
    
    // FakeNvapi options
    ForceReflexChecked: Boolean;
    ReflexItemIndex: Integer;
    ForceLatencyFlexChecked: Boolean;
    LatencyFlexItemIndex: Integer;
    TraceLogChecked: Boolean;
    ForceFsr4Int8Checked: Boolean;
    DisableHudFixChecked: Boolean;
    ForceXeLLChecked: Boolean;
    PreferredUpscalerItemIndex: Integer;
    UpscalerTypeItemIndex: Integer;
    FGInputItemIndex: Integer;
    FGOutputItemIndex: Integer;
    LogLevelItemIndex: Integer;
    UnmanagedIniChecked: Boolean;
    HelixSrNativeDlssChecked: Boolean;
    Fsr4PresetItemIndex: Integer;
    FgNvngxItemIndex: Integer;
    HelixSrSharpenerIndex: Integer;
    HelixSrSharpness: Integer;
    HelixSrWaveSizeIndex: Integer;
    HelixSrInt8Index: Integer;               // 0: Auto, 1: On, 2: Off
    HelixSrNetworkResolutionIndex: Integer; // 0: Fast, 1: Full
    HelixSrFgPresetIndex: Integer;          // 0: Light (c), 1: Full
    HelixSrDeepReuseIndex: Integer;         // 0: Auto, 1: Exact, 2: 1:2, 3: 1:4
    HelixSrPauseFgInMenuChecked: Boolean;

    // DLSS-NR options
    DlssNrArchIndex: Integer;          // 0: Auto, 1: RDNA4, 2: RDNA3
    DlssNrResolvedArch: Integer;       // 1: RDNA4, 2: RDNA3
    DlssNrRouteIndex: Integer;         // Legacy: 0: OptiScaler, 1: ReShade Feeder, 2: ReShade Vulkan, 3: ReShade DX9
    DlssNrModelIndex: Integer;         // 0: CC_SMALL_FP8, 1: CC_SMALL_FP8_EXPERIMENTAL, 2: CC_SILVER_AARDWOLD, 3: CC_SILVER_AARDWOLD_OPTIMIZED
    DlssNrScaleIndex: Integer;         // 0: 100%, 1: 67%, 2: 50%, 3: 33%
    DlssNrInt4Checked: Boolean;
    DlssNrRenoDxChecked: Boolean;
    DlssNrPreprocessChecked: Boolean;
    DlssNrPassesIndex: Integer;        // 0: 1 pass, 1: 2 passes, 2: 3 passes
    DlssNrPassesModeIndex: Integer;    // 0: legacy, 1: fast (Interleaved)
    DlssNrOptimizedLayersIndex: Integer; // 0: Quality, 1: Balanced, 2: Performance, 3: Ultra Performance
    DlssNrRunBeforeSrChecked: Boolean;
    DlssNrFinishedPictureChecked: Boolean;
    DlssNrSkinProtectionChecked: Boolean;
    DlssNrFrameReuseChecked: Boolean;
    DlssNrModelDllPath: string;
  end;

  TMangoHudSettings = record
    MangoHudCfgFile: string;
    Version: string;
    Channel: string;
    ActiveGameName: string;

    // Visual Tab
    HudTitle: string;
    Horizontal: Boolean;
    TranspPosition: Integer;
    RoundCorners: Boolean;
    RoundCornerRadius: Integer;
    HudBackgroundColor: TColor;
    FontText: string;
    FontSize: Integer;
    FontColor: TColor;
    Position: string;
    OffsetX: Integer;
    OffsetY: Integer;
    ToggleHudKey: string;
    HideHud: Boolean;
    HudCompact: Boolean;
    HudNoMargin: Boolean;
    HorizontalStretch: Boolean;
    TextOutline: Boolean;
    PciDevIndex: Integer;
    PciDevCount: Integer;
    PciDevText: string;
    // PCI address (domain:bus:slot.function) of the selected GPU, '' when
    // unknown or for "Use both GPUs"
    PciDevAddr: string;
    TableColumns: string;

    // Metrics Tab - GPU
    GpuText: string;
    GpuAvgLoad: Boolean;
    GpuLoadColorChecked: Boolean;
    GpuLoadColors: array[0..2] of TColor;
    VramUsage: Boolean;
    VramColor: TColor;
    GpuFreq: Boolean;
    GpuMemFreq: Boolean;
    GpuTemp: Boolean;
    GpuMemTemp: Boolean;
    GpuJuncTemp: Boolean;
    GpuFan: Boolean;
    GpuPower: Boolean;
    GpuPowerLimit: Boolean;
    GpuEfficiency: Boolean;
    GpuFramesJouleCaption: string;
    GpuVoltage: Boolean;
    GpuThrottling: Boolean;
    GpuThrottlingGraph: Boolean;
    GpuModel: Boolean;
    VulkanDriver: Boolean;
    GpuColor: TColor;

    // Metrics Tab - CPU
    CpuText: string;
    CpuAvgLoad: Boolean;
    CpuLoadCore: Boolean;
    CoreLoadTypeCaption: string;
    CpuLoadColorChecked: Boolean;
    CpuLoadColors: array[0..2] of TColor;
    CpuFreq: Boolean;
    CpuTemp: Boolean;
    CpuPower: Boolean;
    CpuEfficiency: Boolean;
    CpuCoreType: Boolean;
    CpuColor: TColor;

    // Metrics Tab - Memory/IO
    DiskIo: Boolean;
    IoColor: TColor;
    SwapUsage: Boolean;
    RamUsage: Boolean;
    RamColor: TColor;
    RamTemp: Boolean;
    ProcMem: Boolean;
    ProcVram: Boolean;

    // Metrics Tab - Graphs
    GraphGpuLoad: Boolean;
    GraphVram: Boolean;
    GraphGpuCoreClock: Boolean;
    GraphGpuMemClock: Boolean;
    GraphGpuTemp: Boolean;
    GraphCpuLoad: Boolean;
    GraphCpuTemp: Boolean;
    GraphRam: Boolean;

    // Metrics Tab - Other
    Battery: Boolean;
    BatteryColor: TColor;
    BatteryWatt: Boolean;
    BatteryTime: Boolean;
    Device: Boolean;
    Fps: Boolean;
    FpsAvg: Boolean;
    FpsAvgCaption: string;
    FrametimeGraph: Boolean;
    FrametimeDetailed: Boolean;
    FrametimeGraphColor: TColor;
    FrametimeTypeCaption: string;
    FrameCount: Boolean;
    EngineVersion: Boolean;
    EngineColor: TColor;
    EngineShort: Boolean;
    Arch: Boolean;
    Wine: Boolean;
    WineColor: TColor;
    Winesync: Boolean;
    DxApi: Boolean;

    // Performance Tab
    ShowFpsLim: Boolean;
    FpsLimMetItemIndex: Integer;
    FpsLimToggleText: string;
    FpsLimitText: string;
    Resolution: Boolean;
    RefreshRate: Boolean;
    Fcat: Boolean;
    FexStats: Boolean;
    Fsr: Boolean;
    Hdr: Boolean;
    Vps: Boolean;
    Fahrenheit: Boolean;
    GamemodeStatus: Boolean;
    VkbasaltStatus: Boolean;
    VsyncItemIndex: Integer;
    GlvsyncItemIndex: Integer;
    FilterItemIndex: Integer;
    AfPosition: Integer;
    MipmapPosition: Integer;
    FpsColorChecked: Boolean;
    FpsColors: array[0..2] of TColor;
    FpsColorValues: array[0..1] of Integer;

    // Extras Tab
    DistroInfo: Boolean;
    DisplayServer: Boolean;
    Time: Boolean;
    TimeFormat: string;
    HudVersion: Boolean;
    Media: Boolean;
    MediaColor: TColor;
    Network: Boolean;
    NetworkItemIndex: Integer;
    NetworkInterfaceText: string;
    LogFolder: string;
    Duration: Integer;
    Delay: Integer;
    Interval: Integer;
    LogToggleText: string;
    Versioning: Boolean;
    AutoUpload: Boolean;
    // Preset state — when True the config file contains only the fps_only token
    FpsOnly: Boolean;
  end;

const
  VKSUMI_DEFAULTS: array[0..14] of Integer = (
    100, // Brightness
    100, // Contrast
    300, // Exposure
    100, // Gamma
    100, // Saturation
    100, // Vibrance
    180, // Hue
    100, // Temperature
    100, // Tint
    100, // Red Gain
    100, // Green Gain
    100, // Blue Gain
    100, // Shadows
    100, // Midtones
    100  // Highlights
  );

type
  TGameIndexEntry = record
    GameKey:       string;
    DisplayName:   string;
    Source:        string;
    LauncherId:    string;
    UmuId:         string;
    InstallPath:   string;
    RealPath:      string;
    IsFile:        Boolean;
    CustomEnabled: Boolean;
  end;
  TGameIndexArray = array of TGameIndexEntry;

function SanitizeFileName(const AName: string): string;
function GetGameConfigDir(const AGameName: string): string;
function GetUnifiedBgmodPath: string;
function GetGamesIndexPath: string;
function IsGenericUmuId(const AUmuId: string): Boolean;
function ResolveRealPathSafe(const APath: string): string;
procedure WriteGameProfileIdentity(const AProfileDir, AGameName, AGamePath: string; AEnabled: Boolean;
  const ALauncherId: string = ''; const AUmuId: string = '');
procedure RefreshGameProfileIdentity(const AProfileDir, AGameName, AGamePath: string;
  const ALauncherId: string = ''; const AUmuId: string = '');
function IsGameProfileEnabled(const AProfileDir: string): Boolean;
function IsGameProfileExplicitlyDisabled(const AProfileDir: string): Boolean;
function BuildGamesIndexEntries(const AGames: TGameDiscoveryArray): TGameIndexArray;
function WriteGamesIndex(const AIndexPath: string; const AEntries: TGameIndexArray): Boolean;
function UpsertGamesIndexProfileState(const AGameName, AGamePath, ASource, ALauncherId, AUmuId: string;
  AIsFile, ACustomEnabled: Boolean): Boolean;
function ExtractGpuMarketName(const ARawLspci: string): string;
function IsDirectoryEmpty(const ADir: string): Boolean;
function CleanDirectoryPreservingBackups(const ADir: string): Boolean;
function CleanDirectoryWithPreservedBackups(const ADir: string; APreservedBackupDirs: TStrings): Boolean;
procedure CleanManagedExternalConfigs;
procedure PreserveSteamShortcutAssets(APreservedPaths: TStrings);
procedure ResolveGOverlayCleanupPaths(ADirs: TStrings);

type
  TGameCleanupTarget = record
    GameKey: string;
    GameDir: string;
    ConfigDir: string;
    BackupsDir: string;
    LegacyBackupsDir: string;
  end;
  TGameCleanupTargetArray = array of TGameCleanupTarget;

function CollectModifiedGameTargets(const ADataRoot: string; AKnownGameDirs: TStrings = nil): TGameCleanupTargetArray;
function RestoreGameDirectoryWithUninstaller(const ATarget: TGameCleanupTarget; const AUninstallerBin: string; out AErrorMsg: string): Boolean;

function IsVkSumiAtDefaults(const Positions: array of Integer): Boolean;
function IsVkBasaltBuiltInEffect(const AName: string): Boolean;
function IsVkPostBuiltInEffect(const AName: string): Boolean;
function VkPostFxEffectKey(const ABaseName: string): string;
function VkPostStripFxPrefix(const AName: string): string;
procedure InitDefaultVkPostSettings(out S: TVkPostSettings);
function SaveVkBasaltConfig(const Settings: TVkBasaltSettings; out ErrMsg: string): Boolean;
function BuildSubdirSearchPath(const ARootDir: string): string;
function SaveVkPostConfig(const Settings: TVkPostSettings; out ErrMsg: string): Boolean;
function SaveVkSumiConfig(const Settings: TVkSumiSettings; out ErrMsg: string): Boolean;
function NormalizeFsrVersionName(const AName: string; AItemIndex: Integer): string;
function IsPinnedSdkFsrVersion(const AVersionName: string): Boolean;
function SaveOptiScalerConfigCore(var Settings: TOptiScalerSettings; const EnvGamemodeRun, LaunchCommandSuffix: string; GeneralCheckbox1Checked, ActiveGameIsNonSteam, ActiveGameIsNonSteamLocal: Boolean; out ErrMsg: string; out LaunchCommand: string; ARuntimeProfile: Boolean = False; AToolEnabled: Boolean = True): Boolean;

function LoadVkBasaltConfig(const CfgFile: string; const AvEffectsList, ActEffectsList: TStrings; out Settings: TVkBasaltSettings; const PipelineList: TStrings = nil): Boolean;
function LoadVkPostConfig(const CfgFile: string; var Settings: TVkPostSettings): Boolean;
function ParseReshadeFxUniformsFromText(const ASource: string): TVkPostFxUniformArray;
function ParseReshadeFxUniforms(const AFxPath: string): TVkPostFxUniformArray;
function ParseReshadeFxTechniquesFromText(const ASource: string): TStringArray;
function ParseReshadeFxTechniques(const AFxPath: string): TStringArray;
function LoadVkSumiConfig(const CfgFile: string; out Settings: TVkSumiSettings): Boolean;
function LoadOptiScalerConfig(const ActiveGameName: string; out Settings: TOptiScalerSettings): Boolean;

// Splits an lspci (-D) line into the GPU's PCI address, always with domain
// (e.g. 0000:01:00.0), and its description after the device class.
function ParseLspciGpuLine(const ALine: string; out APciAddr, ADesc: string): Boolean;
// Index of APciAddr in AAddrs (addresses compared normalised), -1 if absent.
function FindGpuIndexByPciAddr(const AAddrs: TStrings; const APciAddr: string): Integer;
function SaveMangoHudConfigCore(const Settings: TMangoHudSettings; const AvFonts: TStrings; out ErrMsg: string): Boolean;
function SyncBlacklistToMangoHud(const ABlacklist: TStrings = nil): Boolean;
procedure EnsureDefaultConfigFiles(const GVersion, GChannel, VkbToggleKeyText: string);

const
  DEFAULT_BLACKLIST: array[0..11] of string = (
    'zenity',
    'protonplus',
    'lsfg-vk-ui',
    'bazzar',
    'gnome-calculator',
    'pamac-manager',
    'lact',
    'ghb',
    'bitwig-studio',
    'ptyxis',
    'yumex',
    'sunshine'
  );

implementation

{$IFDEF UNIX}
uses
  BaseUnix, Process;

function libc_realpath(path: PChar; resolved: PChar): PChar; cdecl; external 'c' name 'realpath';
procedure libc_free(p: Pointer); cdecl; external 'c' name 'free';
{$ELSE}
uses
  Process;
{$ENDIF}

function ExtractGpuMarketName(const ARawLspci: string): string;
var
  S, Vendor, Candidate: string;
  P1, P2, ColonPos: Integer;
  UpperS: string;
begin
  S := Trim(ARawLspci);
  if S = '' then
    Exit('');

  // If input contains "controller:", strip everything up to and including it
  ColonPos := Pos('controller:', LowerCase(S));
  if ColonPos > 0 then
    S := Trim(Copy(S, ColonPos + Length('controller:'), Length(S)))
  else
  begin
    // Check if starts with PCI slot like "03:00.0 VGA compatible:"
    ColonPos := Pos(':', S);
    if (ColonPos > 0) and (ColonPos <= 10) then
    begin
      P1 := PosEx(':', S, ColonPos + 1);
      if P1 > 0 then
        S := Trim(Copy(S, P1 + 1, Length(S)))
      else
        S := Trim(Copy(S, ColonPos + 1, Length(S)));
    end;
  end;

  // Remove (rev ...) tag at end
  P1 := Pos('(rev ', LowerCase(S));
  if P1 > 0 then
    S := Trim(Copy(S, 1, P1 - 1));

  UpperS := UpperCase(S);

  // Identify Vendor
  Vendor := '';
  if (Pos('NVIDIA', UpperS) > 0) or (Pos('GEFORCE', UpperS) > 0) or (Pos('QUADRO', UpperS) > 0) then
    Vendor := 'NVIDIA'
  else if (Pos('INTEL', UpperS) > 0) or (Pos('ARC ', UpperS) > 0) or (Pos('IRIS ', UpperS) > 0) or (Pos('UHD GRAPHICS', UpperS) > 0) then
    Vendor := 'Intel'
  else if (Pos('ADVANCED MICRO DEVICES', UpperS) > 0) or (Pos('AMD', UpperS) > 0) or (Pos('RADEON', UpperS) > 0) or (Pos('[AMD/ATI]', UpperS) > 0) or (Pos(' ATI ', UpperS) > 0) then
    Vendor := 'AMD';

  // Check for innermost brackets [...]
  P2 := RPos(']', S);
  if P2 > 0 then
  begin
    P1 := RPos('[', Copy(S, 1, P2 - 1));
    if P1 > 0 then
    begin
      Candidate := Trim(Copy(S, P1 + 1, P2 - P1 - 1));
      // If the bracketed part is just a vendor string like [AMD/ATI]
      if SameText(Candidate, 'AMD/ATI') or SameText(Candidate, 'AMD') or SameText(Candidate, 'ATI') or
         SameText(Candidate, 'NVIDIA') or SameText(Candidate, 'INTEL') then
      begin
        Candidate := '';
      end;

      if Candidate <> '' then
      begin
        if (Vendor <> '') and (Pos(UpperCase(Vendor), UpperCase(Candidate)) = 0) then
          Exit(Vendor + ' ' + Candidate)
        else
          Exit(Candidate);
      end;
    end;
  end;

  // Fallback: Strip redundant corporate prefixes
  S := StringReplace(S, 'Advanced Micro Devices, Inc.', '', [rfIgnoreCase]);
  S := StringReplace(S, 'NVIDIA Corporation', '', [rfIgnoreCase]);
  S := StringReplace(S, 'Intel Corporation', '', [rfIgnoreCase]);
  S := StringReplace(S, '[AMD/ATI]', '', [rfIgnoreCase]);
  S := Trim(S);

  if (Vendor <> '') and (Pos(UpperCase(Vendor), UpperCase(S)) = 0) then
    S := Vendor + ' ' + S;

  Result := S;
end;

function NormalizePciAddr(const AAddr: string): string;
var
  ColonCount, i: Integer;
begin
  Result := LowerCase(Trim(AAddr));
  if Result = '' then Exit;
  ColonCount := 0;
  for i := 1 to Length(Result) do
    if Result[i] = ':' then
      Inc(ColonCount);
  // lspci without -D omits the PCI domain
  if ColonCount = 1 then
    Result := '0000:' + Result;
end;

function ParseLspciGpuLine(const ALine: string; out APciAddr, ADesc: string): Boolean;
var
  Line, Rest: string;
  SpacePos, ColonPos: Integer;
begin
  Result := False;
  APciAddr := '';
  ADesc := '';
  Line := Trim(ALine);
  SpacePos := Pos(' ', Line);
  if SpacePos <= 1 then Exit;
  APciAddr := Copy(Line, 1, SpacePos - 1);
  // A PCI address always ends in slot.function
  if (Pos(':', APciAddr) = 0) or (Pos('.', APciAddr) = 0) then
  begin
    APciAddr := '';
    Exit;
  end;
  APciAddr := NormalizePciAddr(APciAddr);
  // "VGA compatible controller: <description>"
  Rest := Copy(Line, SpacePos + 1, MaxInt);
  ColonPos := Pos(':', Rest);
  if ColonPos > 0 then
    ADesc := Trim(Copy(Rest, ColonPos + 1, MaxInt))
  else
    ADesc := Trim(Rest);
  Result := True;
end;

function FindGpuIndexByPciAddr(const AAddrs: TStrings; const APciAddr: string): Integer;
var
  Wanted: string;
  i: Integer;
begin
  Result := -1;
  if not Assigned(AAddrs) then Exit;
  Wanted := NormalizePciAddr(APciAddr);
  if Wanted = '' then Exit;
  for i := 0 to AAddrs.Count - 1 do
    if NormalizePciAddr(AAddrs[i]) = Wanted then
      Exit(i);
end;

function SanitizeFileName(const AName: string): string;
var
  i: Integer;
  CharVal: Char;
  LastWasUnderscore: Boolean;
  NewLen: Integer;
begin
  Result := AName;
  for i := 1 to Length(Result) do
    if not (Result[i] in ['a'..'z', 'A'..'Z', '0'..'9', '_', '-', ' ', '.', '+', '(', ')', '[', ']']) then
      Result[i] := '_';

  LastWasUnderscore := False;
  NewLen := 0;
  for i := 1 to Length(Result) do
  begin
    CharVal := Result[i];
    if CharVal = '_' then
    begin
      if not LastWasUnderscore then
      begin
        Inc(NewLen);
        Result[NewLen] := '_';
        LastWasUnderscore := True;
      end;
    end
    else
    begin
      Inc(NewLen);
      Result[NewLen] := CharVal;
      LastWasUnderscore := False;
    end;
  end;
  SetLength(Result, NewLen);
  Result := Trim(Result);
  if Result = '' then
    Result := 'game';
end;

function GetGameConfigDir(const AGameName: string): string;
var
  GameDirName: string;
begin
  if AGameName = '' then
    GameDirName := 'global'
  else
    GameDirName := SanitizeFileName(AGameName);

  Result := IncludeTrailingPathDelimiter(TConfigManager.GetHostDataDir) +
            'goverlay/gameconfig/' + GameDirName + '/';
end;

function GetUnifiedBgmodPath: string;
begin
  Result := IncludeTrailingPathDelimiter(TConfigManager.GetHostDataDir) +
            'goverlay/bgmod/bgmod';
end;

function GetGamesIndexPath: string;
begin
  Result := IncludeTrailingPathDelimiter(TConfigManager.GetHostDataDir) +
            'goverlay/gameconfig/' + GAMES_INDEX_FILE;
end;

function IsGenericUmuId(const AUmuId: string): Boolean;
var
  S: string;
begin
  S := LowerCase(Trim(AUmuId));
  Result := (S = '') or (S = '0') or (S = 'umu-0') or (S = 'umu-default') or (S = 'umu-none');
end;

function ResolveRealPathSafe(const APath: string): string;
var
  P: string;
  {$IFDEF UNIX}
  Buf: PChar;
  {$ENDIF}
begin
  Result := '';
  P := Trim(APath);
  if P = '' then Exit;
  P := ExpandFileName(P);
  if P <> PathDelim then
    P := ExcludeTrailingPathDelimiter(P);
  {$IFDEF UNIX}
  if P <> '' then
  begin
    Buf := libc_realpath(PChar(P), nil);
    if Buf <> nil then
    begin
      P := StrPas(Buf);
      libc_free(Buf);
    end;
  end;
  {$ENDIF}
  if P <> PathDelim then
    Result := ExcludeTrailingPathDelimiter(P)
  else
    Result := P;
end;

function SanitizeIndexField(const AValue: string): string;
begin
  Result := StringReplace(Trim(AValue), #9, ' ', [rfReplaceAll]);
  Result := StringReplace(Result, #10, ' ', [rfReplaceAll]);
  Result := StringReplace(Result, #13, ' ', [rfReplaceAll]);
end;

procedure WriteIdentityValues(const AProfileDir, AGameName, AGamePath, ALauncherId, AUmuId: string;
  AWriteEnabled, AEnabled: Boolean);
var
  Ini: TIniFile;
  GamePath: string;
begin
  GamePath := Trim(AGamePath);
  if (GamePath <> '') and DirectoryExists(GamePath) then
    GamePath := IncludeTrailingPathDelimiter(GamePath);
  try
    ForceDirectories(AProfileDir);
    Ini := TIniFile.Create(IncludeTrailingPathDelimiter(AProfileDir) + GAME_PROFILE_IDENTITY_FILE);
    try
      if AGameName <> '' then
        Ini.WriteString(GAME_PROFILE_SECTION, GAME_PROFILE_KEY_NAME, AGameName);
      if GamePath <> '' then
        Ini.WriteString(GAME_PROFILE_SECTION, GAME_PROFILE_KEY_GAME_PATH, GamePath);
      if Trim(ALauncherId) <> '' then
        Ini.WriteString(GAME_PROFILE_SECTION, GAME_PROFILE_KEY_LAUNCHER_ID, Trim(ALauncherId));
      if not IsGenericUmuId(AUmuId) then
        Ini.WriteString(GAME_PROFILE_SECTION, GAME_PROFILE_KEY_UMU_ID, Trim(AUmuId));
      if AWriteEnabled then
        Ini.WriteString(GAME_PROFILE_SECTION, GAME_PROFILE_KEY_ENABLED, IfThen(AEnabled, '1', '0'));
    finally
      Ini.Free;
    end;
  except
    on E: Exception do
      DbgLog('[WARN] WriteGameProfileIdentity: ' + E.Message);
  end;
end;

procedure WriteGameProfileIdentity(const AProfileDir, AGameName, AGamePath: string; AEnabled: Boolean;
  const ALauncherId: string = ''; const AUmuId: string = '');
begin
  if Trim(AProfileDir) = '' then Exit;
  WriteIdentityValues(AProfileDir, AGameName, AGamePath, ALauncherId, AUmuId, True, AEnabled);
end;

procedure RefreshGameProfileIdentity(const AProfileDir, AGameName, AGamePath: string;
  const ALauncherId: string = ''; const AUmuId: string = '');
begin
  if (Trim(AProfileDir) = '') or
     not FileExists(IncludeTrailingPathDelimiter(AProfileDir) + GAME_PROFILE_IDENTITY_FILE) then Exit;
  WriteIdentityValues(AProfileDir, AGameName, AGamePath, ALauncherId, AUmuId, False, False);
end;

function IsGameProfileEnabled(const AProfileDir: string): Boolean;
var
  Ini: TIniFile;
  Dir: string;
begin
  Result := False;
  if Trim(AProfileDir) = '' then Exit;
  Dir := IncludeTrailingPathDelimiter(AProfileDir);
  try
    if FileExists(Dir + GAME_PROFILE_IDENTITY_FILE) then
    begin
      Ini := TIniFile.Create(Dir + GAME_PROFILE_IDENTITY_FILE);
      try
        Result := Trim(Ini.ReadString(GAME_PROFILE_SECTION, GAME_PROFILE_KEY_ENABLED, '0')) = '1';
      finally
        Ini.Free;
      end;
    end
    else if FileExists(Dir + 'bgmod.conf') then
    begin
      Ini := TIniFile.Create(Dir + 'bgmod.conf');
      try
        Result := Trim(Ini.ReadString('Config', 'GAME_DIR', '')) <> '';
      finally
        Ini.Free;
      end;
    end;
  except
    Result := False;
  end;
end;

function IsGameProfileExplicitlyDisabled(const AProfileDir: string): Boolean;
var
  Ini: TIniFile;
  Dir: string;
begin
  Result := False;
  if Trim(AProfileDir) = '' then Exit;
  Dir := IncludeTrailingPathDelimiter(AProfileDir);
  if not FileExists(Dir + GAME_PROFILE_IDENTITY_FILE) then Exit;
  try
    Ini := TIniFile.Create(Dir + GAME_PROFILE_IDENTITY_FILE);
    try
      Result := Trim(Ini.ReadString(GAME_PROFILE_SECTION, GAME_PROFILE_KEY_ENABLED, '0')) <> '1';
    finally
      Ini.Free;
    end;
  except
    Result := False;
  end;
end;

function GameSourceToString(ASource: TGameSource): string;
begin
  case ASource of
    gsSteam:         Result := 'steam';
    gsSteamShortcut: Result := 'steam-shortcut';
    gsHeroic:        Result := 'heroic';
    gsFaugus:        Result := 'faugus';
  else
    Result := 'local';
  end;
end;

function BuildGamesIndexEntries(const AGames: TGameDiscoveryArray): TGameIndexArray;
var
  i: Integer;
  InstallPath, CfgDir: string;
begin
  SetLength(Result, Length(AGames));
  for i := 0 to High(AGames) do
  begin
    Result[i] := Default(TGameIndexEntry);
    Result[i].DisplayName := AGames[i].Name;
    Result[i].GameKey := SanitizeFileName(AGames[i].Name);
    Result[i].Source := GameSourceToString(AGames[i].Source);

    if AGames[i].Source in [gsSteam, gsSteamShortcut, gsHeroic] then
      Result[i].LauncherId := Trim(AGames[i].AppID)
    else
      Result[i].LauncherId := '';

    if (AGames[i].Source = gsFaugus) and (not IsGenericUmuId(AGames[i].AppID)) then
      Result[i].UmuId := Trim(AGames[i].AppID)
    else
      Result[i].UmuId := '';

    if AGames[i].Kind = gkSteam then
      InstallPath := IncludeTrailingPathDelimiter(AGames[i].LibPath) + 'common/' + AGames[i].InstallDir
    else
      InstallPath := AGames[i].SubPath;

    if (InstallPath <> '') and (InstallPath <> PathDelim) then
      InstallPath := ExcludeTrailingPathDelimiter(InstallPath);
    Result[i].InstallPath := InstallPath;
    Result[i].RealPath := ResolveRealPathSafe(InstallPath);
    Result[i].IsFile := AGames[i].IsAppImage or
      ((InstallPath <> '') and FileExists(InstallPath) and (not DirectoryExists(InstallPath)));

    CfgDir := GetGameConfigDir(AGames[i].Name);
    Result[i].CustomEnabled := IsGameProfileEnabled(CfgDir);
  end;
end;

function WriteGamesIndex(const AIndexPath: string; const AEntries: TGameIndexArray): Boolean;
var
  TmpPath, Line: string;
  Lines: TStringList;
  i: Integer;
begin
  Result := False;
  if Trim(AIndexPath) = '' then Exit;
  TmpPath := AIndexPath + '.tmp';
  Lines := TStringList.Create;
  try
    try
      ForceDirectories(ExtractFilePath(AIndexPath));
      Lines.Add(GAMES_INDEX_HEADER);
      for i := 0 to High(AEntries) do
      begin
        if Trim(AEntries[i].GameKey) = '' then Continue;
        Line :=
          SanitizeIndexField(AEntries[i].GameKey) + #9 +
          SanitizeIndexField(AEntries[i].DisplayName) + #9 +
          SanitizeIndexField(AEntries[i].Source) + #9 +
          SanitizeIndexField(AEntries[i].LauncherId) + #9 +
          SanitizeIndexField(AEntries[i].UmuId) + #9 +
          SanitizeIndexField(AEntries[i].InstallPath) + #9 +
          SanitizeIndexField(AEntries[i].RealPath) + #9 +
          IfThen(AEntries[i].IsFile, '1', '0') + #9 +
          IfThen(AEntries[i].CustomEnabled, '1', '0');
        Lines.Add(Line);
      end;
      Lines.SaveToFile(TmpPath);
      {$IFDEF UNIX}
      if fpRename(PChar(TmpPath), PChar(AIndexPath)) = 0 then
        Result := True
      else
      {$ENDIF}
      begin
        if FileExists(AIndexPath) then
          DeleteFile(AIndexPath);
        Result := RenameFile(TmpPath, AIndexPath);
      end;
    except
      on E: Exception do
      begin
        DbgLog('[WARN] WriteGamesIndex: ' + E.Message);
        Result := False;
      end;
    end;
  finally
    Lines.Free;
  end;
end;

function UpsertGamesIndexProfileState(const AGameName, AGamePath, ASource, ALauncherId, AUmuId: string;
  AIsFile, ACustomEnabled: Boolean): Boolean;
var
  IndexPath, Key, Line, NormPath: string;
  Lines: TStringList;
  Entries: TGameIndexArray;
  Parts: TStringArray;
  i, FoundIdx: Integer;
begin
  Result := False;
  if Trim(AGameName) = '' then Exit;
  IndexPath := GetGamesIndexPath;
  Key := SanitizeFileName(AGameName);
  SetLength(Entries, 0);

  if FileExists(IndexPath) then
  begin
    Lines := TStringList.Create;
    try
      try
        Lines.LoadFromFile(IndexPath);
        for i := 0 to Lines.Count - 1 do
        begin
          Line := Trim(Lines[i]);
          if (Line = '') or (Line[1] = '#') then Continue;
          Parts := Line.Split([#9]);
          if Length(Parts) < 9 then Continue;
          SetLength(Entries, Length(Entries) + 1);
          Entries[High(Entries)].GameKey := Parts[0];
          Entries[High(Entries)].DisplayName := Parts[1];
          Entries[High(Entries)].Source := Parts[2];
          Entries[High(Entries)].LauncherId := Parts[3];
          Entries[High(Entries)].UmuId := Parts[4];
          Entries[High(Entries)].InstallPath := Parts[5];
          Entries[High(Entries)].RealPath := Parts[6];
          Entries[High(Entries)].IsFile := Parts[7] = '1';
          Entries[High(Entries)].CustomEnabled := Parts[8] = '1';
        end;
      except
      end;
    finally
      Lines.Free;
    end;
  end;

  FoundIdx := -1;
  for i := 0 to High(Entries) do
  begin
    if SameText(Entries[i].GameKey, Key) then
    begin
      FoundIdx := i;
      Break;
    end;
  end;

  if FoundIdx < 0 then
  begin
    SetLength(Entries, Length(Entries) + 1);
    FoundIdx := High(Entries);
    Entries[FoundIdx] := Default(TGameIndexEntry);
    Entries[FoundIdx].GameKey := Key;
    Entries[FoundIdx].DisplayName := AGameName;
    Entries[FoundIdx].Source := IfThen(Trim(ASource) <> '', Trim(ASource), 'local');
  end;

  if Trim(ALauncherId) <> '' then
    Entries[FoundIdx].LauncherId := Trim(ALauncherId);
  if not IsGenericUmuId(AUmuId) then
    Entries[FoundIdx].UmuId := Trim(AUmuId);
  NormPath := Trim(AGamePath);
  if (NormPath <> '') and (NormPath <> PathDelim) then
    NormPath := ExcludeTrailingPathDelimiter(NormPath);
  if NormPath <> '' then
  begin
    Entries[FoundIdx].InstallPath := NormPath;
    Entries[FoundIdx].RealPath := ResolveRealPathSafe(NormPath);
  end;
  if AIsFile then
    Entries[FoundIdx].IsFile := True;
  Entries[FoundIdx].CustomEnabled := ACustomEnabled;

  Result := WriteGamesIndex(IndexPath, Entries);
end;

// True when APath is a symbolic link itself (valid, dangling, or pointing to a
// directory). Never follows the link.
function IsSymLinkPath(const APath: string): Boolean;
var
  St: Stat;
begin
  Result := (fpLstat(PChar(APath), St) = 0) and fpS_ISLNK(St.st_mode);
end;

function IsDirectoryEmpty(const ADir: string): Boolean;
var
  SearchRec: TSearchRec;
begin
  Result := True;
  if not DirectoryExists(ADir) then Exit;
  if FindFirst(IncludeTrailingPathDelimiter(ADir) + '*', faAnyFile or FA_SYMLINK, SearchRec) = 0 then
  begin
    try
      repeat
        if (SearchRec.Name <> '.') and (SearchRec.Name <> '..') then
        begin
          Result := False;
          Break;
        end;
      until FindNext(SearchRec) <> 0;
    finally
      FindClose(SearchRec);
    end;
  end;
end;

function CleanDirectoryPreservingBackups(const ADir: string): Boolean;
var
  SearchRec: TSearchRec;
  ItemPath, FolderName: string;
begin
  Result := True;
  if not DirectoryExists(ADir) then Exit;

  // If this directory itself is named 'backups' (case-insensitive):
  // If it is empty, prune it. If not empty, preserve it and everything inside it!
  FolderName := ExtractFileName(ExcludeTrailingPathDelimiter(ADir));
  if SameText(FolderName, 'backups') then
  begin
    if IsDirectoryEmpty(ADir) then
      RemoveDir(ADir);
    Exit;
  end;

  if FindFirst(IncludeTrailingPathDelimiter(ADir) + '*', faAnyFile or FA_SYMLINK, SearchRec) = 0 then
  begin
    try
      repeat
        if (SearchRec.Name = '.') or (SearchRec.Name = '..') then
          Continue;

        ItemPath := IncludeTrailingPathDelimiter(ADir) + SearchRec.Name;

        // Symbolic links (including dangling ones such as fgmod -> bgmod) are
        // unlinked, never followed, whatever their target is.
        if IsSymLinkPath(ItemPath) then
        begin
          if fpUnlink(PChar(ItemPath)) <> 0 then
          begin
            WriteLn('[ClearConfig] Failed to remove: ', ItemPath);
            Result := False;
          end;
        end
        else if (SearchRec.Attr and faDirectory) <> 0 then
        begin
          if SameText(SearchRec.Name, 'backups') then
          begin
            if IsDirectoryEmpty(ItemPath) then
            begin
              if not RemoveDir(ItemPath) then
              begin
                WriteLn('[ClearConfig] Failed to remove: ', ItemPath);
                Result := False;
              end;
            end;
            // If non-empty, do nothing: preserve the backups folder and its contents intact!
          end
          else
          begin
            if not CleanDirectoryPreservingBackups(ItemPath) then
              Result := False;
            if DirectoryExists(ItemPath) and IsDirectoryEmpty(ItemPath) then
            begin
              if not RemoveDir(ItemPath) then
              begin
                WriteLn('[ClearConfig] Failed to remove: ', ItemPath);
                Result := False;
              end;
            end;
          end;
        end
        else
        begin
          // Ordinary file outside a backups folder: delete it
          if not DeleteFile(ItemPath) then
          begin
            WriteLn('[ClearConfig] Failed to remove: ', ItemPath);
            Result := False;
          end;
        end;
      until FindNext(SearchRec) <> 0;
    finally
      FindClose(SearchRec);
    end;
  end;

  // After cleaning all children: if ADir itself is now empty, remove it
  if DirectoryExists(ADir) and IsDirectoryEmpty(ADir) then
  begin
    if not RemoveDir(ADir) then
    begin
      WriteLn('[ClearConfig] Failed to remove: ', ADir);
      Result := False;
    end;
  end;
end;

procedure CleanManagedExternalConfigs;
  procedure RemoveIfExists(const AFilePath: string);
  begin
    if FileExists(AFilePath) then
    begin
      try
        if not DeleteFile(AFilePath) then
          WriteLn('[ClearConfig] Failed to remove external config: ', AFilePath);
      except
        on E: Exception do
          WriteLn('[ClearConfig] ERROR removing external config ', AFilePath, ': ', E.Message);
      end;
    end;
  end;
  procedure RemoveDirIfExists(const ADirPath: string);
  begin
    if DirectoryExists(ADirPath) then
    begin
      try
        if not DeleteDirectory(ADirPath, False) then
          WriteLn('[ClearConfig] Failed to remove external cache dir: ', ADirPath);
      except
        on E: Exception do
          WriteLn('[ClearConfig] ERROR removing external cache dir ', ADirPath, ': ', E.Message);
      end;
    end;
  end;
var
  UserDir, XdgCache: string;
begin
  UserDir := IncludeTrailingPathDelimiter(GetUserDir);
  RemoveIfExists(IncludeTrailingPathDelimiter(GetMangoHudConfigDir) + 'MangoHud.conf');
  RemoveIfExists(IncludeTrailingPathDelimiter(GetMangoHudConfigDir) + 'MangoHud.yml');
  RemoveIfExists(IncludeTrailingPathDelimiter(GetVkBasaltConfigDir) + 'vkBasalt.conf');
  RemoveIfExists(IncludeTrailingPathDelimiter(GetVkPostConfigDir) + 'vkPost.conf');
  RemoveIfExists(IncludeTrailingPathDelimiter(GetVkSumiConfigDir) + 'vkSumi.conf');
  RemoveIfExists(IncludeTrailingPathDelimiter(GetUserConfigDir) + 'lsfg-vk' + PathDelim + 'conf.toml');
  RemoveIfExists(UserDir + '.var/app/com.valvesoftware.Steam/config/MangoHud/MangoHud.conf');
  RemoveIfExists(UserDir + '.var/app/com.valvesoftware.Steam/config/MangoHud/MangoHud.yml');
  RemoveDirIfExists(UserDir + '.cache/vkPost');
  XdgCache := Trim(GetEnvironmentVariable('XDG_CACHE_HOME'));
  if XdgCache <> '' then
    RemoveDirIfExists(IncludeTrailingPathDelimiter(XdgCache) + 'vkPost');
  DisableMangoHudGlobally;
end;

function NormalizeDirForCompare(const APath: string): string;
begin
  Result := ExcludeTrailingPathDelimiter(Trim(APath));
  if Result = '' then Exit;
  Result := ExpandFileName(Result);
end;

function IsPathPreserved(const APath: string; APreservedBackupDirs: TStrings): Boolean;
var
  i: Integer;
  NormPath, NormPreserved: string;
begin
  Result := False;
  if (APreservedBackupDirs = nil) or (APreservedBackupDirs.Count = 0) then Exit;
  NormPath := NormalizeDirForCompare(APath);
  if NormPath = '' then Exit;
  for i := 0 to APreservedBackupDirs.Count - 1 do
  begin
    NormPreserved := NormalizeDirForCompare(APreservedBackupDirs[i]);
    if NormPreserved = '' then Continue;
    if (NormPath = NormPreserved) or
       (Pos(NormPreserved + PathDelim, NormPath) = 1) or
       (Pos(NormPath + PathDelim, NormPreserved) = 1) then
      Exit(True);
  end;
end;

function IsPathExactlyPreserved(const APath: string; APreservedPaths: TStrings): Boolean;
var
  i: Integer;
  NormPath, NormPreserved: string;
begin
  Result := False;
  if (APreservedPaths = nil) or (APreservedPaths.Count = 0) then Exit;
  NormPath := NormalizeDirForCompare(APath);
  if NormPath = '' then Exit;
  for i := 0 to APreservedPaths.Count - 1 do
  begin
    NormPreserved := NormalizeDirForCompare(APreservedPaths[i]);
    if (NormPreserved <> '') and (NormPath = NormPreserved) then
      Exit(True);
  end;
end;

function CleanDirectoryWithPreservedBackups(const ADir: string; APreservedBackupDirs: TStrings): Boolean;
var
  SearchRec: TSearchRec;
  ItemPath: string;
  k: Integer;
begin
  Result := True;
  if not DirectoryExists(ADir) then Exit;

  if IsSymLinkPath(ADir) then
  begin
    if fpUnlink(PChar(ADir)) <> 0 then
    begin
      WriteLn('[ClearConfig] Failed to remove: ', ADir);
      Result := False;
    end;
    Exit;
  end;

  if IsPathPreserved(ADir, APreservedBackupDirs) then
  begin
    // Preserve exact matching backup directory and its descendants untouched;
    // only recurse if ADir is strictly an ancestor of a preserved path.
    if APreservedBackupDirs <> nil then
    begin
      ItemPath := NormalizeDirForCompare(ADir);
      for k := 0 to APreservedBackupDirs.Count - 1 do
      begin
        if NormalizeDirForCompare(APreservedBackupDirs[k]) = ItemPath then
          Exit(True);
      end;
    end;
  end;

  if FindFirst(IncludeTrailingPathDelimiter(ADir) + '*', faAnyFile or FA_SYMLINK, SearchRec) = 0 then
  begin
    try
      repeat
        if (SearchRec.Name = '.') or (SearchRec.Name = '..') then
          Continue;

        ItemPath := IncludeTrailingPathDelimiter(ADir) + SearchRec.Name;

        // Exact preserved files/directories (for example persistent Steam
        // shortcut launch wrapper/icon) must survive cleanup untouched.
        if IsPathExactlyPreserved(ItemPath, APreservedBackupDirs) then
          Continue;

        if IsSymLinkPath(ItemPath) then
        begin
          if fpUnlink(PChar(ItemPath)) <> 0 then
          begin
            WriteLn('[ClearConfig] Failed to remove: ', ItemPath);
            Result := False;
          end;
        end
        else if (SearchRec.Attr and faDirectory) <> 0 then
        begin
          if IsPathPreserved(ItemPath, APreservedBackupDirs) then
          begin
            if not CleanDirectoryWithPreservedBackups(ItemPath, APreservedBackupDirs) then
              Result := False;
          end
          else
          begin
            if not CleanDirectoryWithPreservedBackups(ItemPath, nil) then
              Result := False;
          end;
          if DirectoryExists(ItemPath) and IsDirectoryEmpty(ItemPath) then
          begin
            if not RemoveDir(ItemPath) then
            begin
              WriteLn('[ClearConfig] Failed to remove: ', ItemPath);
              Result := False;
            end;
          end;
        end
        else
        begin
          if not DeleteFile(ItemPath) then
          begin
            WriteLn('[ClearConfig] Failed to remove: ', ItemPath);
            Result := False;
          end;
        end;
      until FindNext(SearchRec) <> 0;
    finally
      FindClose(SearchRec);
    end;
  end;

  if DirectoryExists(ADir) and IsDirectoryEmpty(ADir) then
  begin
    if not RemoveDir(ADir) then
    begin
      WriteLn('[ClearConfig] Failed to remove: ', ADir);
      Result := False;
    end;
  end;
end;

procedure PreserveSteamShortcutAssets(APreservedPaths: TStrings);

  procedure AddIfExists(const APath: string);
  begin
    if (APath <> '') and FileExists(APath) and
       (APreservedPaths.IndexOf(APath) < 0) then
      APreservedPaths.Add(APath);
  end;

var
  DataDirs: array[0..1] of string;
begin
  if APreservedPaths = nil then Exit;
  // Steam non-Steam shortcuts point at a persistent wrapper script and icon
  // installed under ~/.local/share/goverlay. They are integration assets, not
  // user configuration, and clearing configuration must not break the shortcut.
  DataDirs[0] := IncludeTrailingPathDelimiter(GetGOverlayDataDir());
  DataDirs[1] := IncludeTrailingPathDelimiter(GetUserDir) + '.local/share/goverlay/';
  AddIfExists(DataDirs[0] + 'goverlay-steam-launch.sh');
  AddIfExists(DataDirs[0] + 'goverlay.png');
  AddIfExists(DataDirs[1] + 'goverlay-steam-launch.sh');
  AddIfExists(DataDirs[1] + 'goverlay.png');
end;

procedure ResolveGOverlayCleanupPaths(ADirs: TStrings);
  procedure AddUniqueDir(const APath: string);
  var
    Norm: string;
    i: Integer;
  begin
    Norm := ExcludeTrailingPathDelimiter(Trim(APath));
    if Norm = '' then Exit;
    for i := 0 to ADirs.Count - 1 do
      if ExcludeTrailingPathDelimiter(ADirs[i]) = Norm then
        Exit;
    ADirs.Add(Norm);
  end;
var
  UserDir: string;
begin
  if ADirs = nil then Exit;
  ADirs.Clear;
  UserDir := IncludeTrailingPathDelimiter(GetUserDir);

  // Dynamic XDG / HOST_XDG paths
  AddUniqueDir(GetGOverlayDataDir);
  AddUniqueDir(GetGOverlayConfigDir);
  AddUniqueDir(GetGOverlayCacheDir);

  // Native defaults
  AddUniqueDir(UserDir + '.local/share/goverlay');
  AddUniqueDir(UserDir + '.config/goverlay');
  AddUniqueDir(UserDir + '.cache/goverlay');

  // Flatpak paths
  AddUniqueDir(UserDir + '.var/app/io.github.benjamimgois.goverlay/data/goverlay');
  AddUniqueDir(UserDir + '.var/app/io.github.benjamimgois.goverlay/config/goverlay');
  AddUniqueDir(UserDir + '.var/app/io.github.benjamimgois.goverlay/cache/goverlay');
end;

function DirHasGOverlayMarkersShallow(const ADir: string; AMaxDepth: Integer = 2): Boolean;
const
  MARKER_FILES: array[0..6] of string = (
    'goverlay.vars',
    'OptiScaler.dll',
    'OptiScaler.ini',
    'dlssnr-amd-install.txt',
    'bgmod-uninstaller',
    'bgmod-uninstaller.sh',
    'fgmod-uninstaller.sh'
  );
var
  i: Integer;
  Base: string;
  SR: TSearchRec;
begin
  Result := False;
  if (ADir = '') or (not DirectoryExists(ADir)) then Exit;
  Base := IncludeTrailingPathDelimiter(ADir);
  for i := Low(MARKER_FILES) to High(MARKER_FILES) do
    if FileExists(Base + MARKER_FILES[i]) then
      Exit(True);

  if AMaxDepth <= 0 then Exit;
  if FindFirst(Base + '*', faDirectory, SR) = 0 then
  begin
    try
      repeat
        if (SR.Name = '.') or (SR.Name = '..') then Continue;
        if ((SR.Attr and faDirectory) <> 0) and (not IsIgnoredNonGameSubdir(SR.Name)) then
        begin
          if DirHasGOverlayMarkersShallow(Base + SR.Name, AMaxDepth - 1) then
            Exit(True);
        end;
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;
end;

function CollectModifiedGameTargets(const ADataRoot: string; AKnownGameDirs: TStrings = nil): TGameCleanupTargetArray;
var
  Targets: TGameCleanupTargetArray;
  Root, GameCfgRoot, StateRoot, BackupsRoot: string;
  SR: TSearchRec;
  Ini: TIniFile;
  CfgPath, CachePath, Key, DirVal, CandidateBackups, CandidateLegacy: string;
  i, Idx: Integer;

  function FindTarget(const AKey, ADir: string): Integer;
  var
    j: Integer;
    NormDir: string;
  begin
    Result := -1;
    NormDir := NormalizeDirForCompare(ADir);
    for j := 0 to High(Targets) do
    begin
      if (NormDir <> '') and (Targets[j].GameDir <> '') and
         (NormalizeDirForCompare(Targets[j].GameDir) = NormDir) then
        Exit(j);
      if (AKey <> '') and (Targets[j].GameKey <> '') and
         SameText(Targets[j].GameKey, AKey) then
        Exit(j);
    end;
  end;

  procedure UpsertTarget(const AKey, ADir, ACfgDir, ABackupsDir, ALegacyBackupsDir: string);
  var
    n, ExistingIdx: Integer;
  begin
    ExistingIdx := FindTarget(AKey, ADir);
    if ExistingIdx >= 0 then
    begin
      if (Targets[ExistingIdx].GameDir = '') and (ADir <> '') then
        Targets[ExistingIdx].GameDir := ExcludeTrailingPathDelimiter(Trim(ADir));
      if (Targets[ExistingIdx].ConfigDir = '') and (ACfgDir <> '') then
        Targets[ExistingIdx].ConfigDir := ACfgDir;
      if (Targets[ExistingIdx].BackupsDir = '') and (ABackupsDir <> '') then
        Targets[ExistingIdx].BackupsDir := ABackupsDir;
      if (Targets[ExistingIdx].LegacyBackupsDir = '') and (ALegacyBackupsDir <> '') then
        Targets[ExistingIdx].LegacyBackupsDir := ALegacyBackupsDir;
      Exit;
    end;

    n := Length(Targets);
    SetLength(Targets, n + 1);
    Targets[n].GameKey := AKey;
    Targets[n].GameDir := ExcludeTrailingPathDelimiter(Trim(ADir));
    Targets[n].ConfigDir := ACfgDir;
    Targets[n].BackupsDir := ABackupsDir;
    Targets[n].LegacyBackupsDir := ALegacyBackupsDir;
  end;

begin
  Targets := nil;
  Root := IncludeTrailingPathDelimiter(ADataRoot);
  GameCfgRoot := Root + 'gameconfig' + PathDelim;
  StateRoot := Root + 'state' + PathDelim;
  BackupsRoot := Root + 'backups' + PathDelim;

  // 1. gameconfig/*/bgmod.conf (and legacy gameconfig/*/backups)
  if DirectoryExists(GameCfgRoot) and (FindFirst(GameCfgRoot + '*', faDirectory, SR) = 0) then
  begin
    try
      repeat
        if (SR.Name = '.') or (SR.Name = '..') or SameText(SR.Name, 'global') then Continue;
        if (SR.Attr and faDirectory) = 0 then Continue;

        Key := SR.Name;
        CfgPath := GameCfgRoot + Key + PathDelim + 'bgmod.conf';
        CandidateBackups := BackupsRoot + Key;
        CandidateLegacy := GameCfgRoot + Key + PathDelim + 'backups';
        if not DirectoryExists(CandidateBackups) then CandidateBackups := '';
        if not DirectoryExists(CandidateLegacy) then CandidateLegacy := '';
        DirVal := '';

        if FileExists(CfgPath) then
        begin
          Ini := TIniFile.Create(CfgPath);
          try
            DirVal := Trim(Ini.ReadString('Config', 'CUSTOM_GAME_DIR', ''));
            if DirVal = '' then
              DirVal := Trim(Ini.ReadString('Config', 'GAME_DIR', ''));
          finally
            Ini.Free;
          end;
        end;

        if (DirVal <> '') or (CandidateBackups <> '') or (CandidateLegacy <> '') then
          UpsertTarget(Key, DirVal, GameCfgRoot + Key + PathDelim, CandidateBackups, CandidateLegacy);
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;

  // 2. state/*/runtime.cache
  if DirectoryExists(StateRoot) and (FindFirst(StateRoot + '*', faDirectory, SR) = 0) then
  begin
    try
      repeat
        if (SR.Name = '.') or (SR.Name = '..') then Continue;
        if (SR.Attr and faDirectory) = 0 then Continue;

        Key := SR.Name;
        CachePath := StateRoot + Key + PathDelim + 'runtime.cache';
        if FileExists(CachePath) then
        begin
          Ini := TIniFile.Create(CachePath);
          try
            DirVal := Trim(Ini.ReadString('Cache', 'GAME_DIR', ''));
          finally
            Ini.Free;
          end;
          if DirVal <> '' then
          begin
            CandidateBackups := BackupsRoot + Key;
            CandidateLegacy := GameCfgRoot + Key + PathDelim + 'backups';
            if not DirectoryExists(CandidateBackups) then CandidateBackups := '';
            if not DirectoryExists(CandidateLegacy) then CandidateLegacy := '';
            UpsertTarget(Key, DirVal, GameCfgRoot + Key + PathDelim, CandidateBackups, CandidateLegacy);
          end;
        end;
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;

  // 3. backups/* (even when gameconfig/state already missing)
  if DirectoryExists(BackupsRoot) and (FindFirst(BackupsRoot + '*', faDirectory, SR) = 0) then
  begin
    try
      repeat
        if (SR.Name = '.') or (SR.Name = '..') then Continue;
        if (SR.Attr and faDirectory) = 0 then Continue;
        if IsDirectoryEmpty(BackupsRoot + SR.Name) then Continue;

        Key := SR.Name;
        CandidateLegacy := GameCfgRoot + Key + PathDelim + 'backups';
        if not DirectoryExists(CandidateLegacy) then CandidateLegacy := '';
        UpsertTarget(Key, '', GameCfgRoot + Key + PathDelim, BackupsRoot + Key, CandidateLegacy);
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;

  // 4. Discovered Steam / Non-Steam folders carrying GOverlay markers (global-profile games)
  if AKnownGameDirs <> nil then
  begin
    for i := 0 to AKnownGameDirs.Count - 1 do
    begin
      DirVal := ExcludeTrailingPathDelimiter(Trim(AKnownGameDirs[i]));
      if (DirVal = '') or (not DirectoryExists(DirVal)) then Continue;
      Idx := FindTarget('', DirVal);
      if Idx >= 0 then Continue;
      if DirHasGOverlayMarkersShallow(DirVal, 2) then
      begin
        Key := ExtractFileName(DirVal);
        CandidateBackups := BackupsRoot + Key;
        if not DirectoryExists(CandidateBackups) then CandidateBackups := '';
        UpsertTarget(Key, DirVal, GameCfgRoot + 'global' + PathDelim, CandidateBackups, '');
      end;
    end;
  end;

  Result := Targets;
end;

function RestoreGameDirectoryWithUninstaller(const ATarget: TGameCleanupTarget; const AUninstallerBin: string; out AErrorMsg: string): Boolean;
var
  GamePath, CandDir, ManifestPath, OutputStr, Cmd, EffectiveUninst, EffectiveCfg: string;
  TargetDirs, MarkerFiles, Lines: TStringList;
  i, j: Integer;
  Ok: Boolean;

  procedure AddUniqueDir(const ADir: string);
  var
    Norm: string;
    k: Integer;
  begin
    Norm := ExcludeTrailingPathDelimiter(Trim(ADir));
    if (Norm = '') or (not DirectoryExists(Norm)) then Exit;
    for k := 0 to TargetDirs.Count - 1 do
      if ExcludeTrailingPathDelimiter(TargetDirs[k]) = Norm then
        Exit;
    TargetDirs.Add(Norm);
  end;

  procedure ScanMarker(const APattern: string);
  var
    k: Integer;
  begin
    MarkerFiles := FindAllFiles(GamePath, APattern, True);
    try
      for k := 0 to MarkerFiles.Count - 1 do
        AddUniqueDir(ExtractFilePath(MarkerFiles[k]));
    finally
      MarkerFiles.Free;
    end;
  end;

  function RunUninst(const ADir, ABackupsDir: string): Boolean;
  var
    OutTxt: string;
  begin
    Cmd := 'BGMOD_CONFIG_DIR=' + ShellQuote(EffectiveCfg) + ' ' +
           'BGMOD_BACKUPS_DIR=' + ShellQuote(ABackupsDir) + ' ' +
           'STEAM_COMPAT_INSTALL_PATH=' + ShellQuote(ADir) + ' ' +
           ShellQuote(EffectiveUninst) + ' -- 2>/dev/null';
    Result := RunCommand('/bin/sh', ['-c', Cmd], OutTxt, [poNoConsole, poStderrToOutPut]);
  end;

begin
  Result := False;
  AErrorMsg := '';
  GamePath := ExcludeTrailingPathDelimiter(Trim(ATarget.GameDir));
  if (GamePath = '') or (not DirectoryExists(GamePath)) then
  begin
    AErrorMsg := 'Game directory not found or inaccessible';
    Exit;
  end;

  EffectiveCfg := ATarget.ConfigDir;
  if EffectiveCfg = '' then
    EffectiveCfg := IncludeTrailingPathDelimiter(GetGOverlayDataDir) + 'gameconfig/global/';

  EffectiveUninst := Trim(AUninstallerBin);
  if (EffectiveUninst = '') or (not FileExists(EffectiveUninst)) then
  begin
    if FileExists(IncludeTrailingPathDelimiter(EffectiveCfg) + 'bgmod-uninstaller') then
      EffectiveUninst := IncludeTrailingPathDelimiter(EffectiveCfg) + 'bgmod-uninstaller'
    else if FileExists(IncludeTrailingPathDelimiter(GetGOverlayDataDir) + 'gameconfig/global/bgmod-uninstaller') then
      EffectiveUninst := IncludeTrailingPathDelimiter(GetGOverlayDataDir) + 'gameconfig/global/bgmod-uninstaller';
  end;

  TargetDirs := TStringList.Create;
  try
    ScanMarker('goverlay.vars');
    ScanMarker('OptiScaler.dll');
    ScanMarker('OptiScaler.ini');
    ScanMarker('bgmod-uninstaller*');
    ScanMarker('fgmod-uninstaller*');
    ScanMarker('dlssnr-amd-install.txt');
    AddUniqueDir(GamePath);

    Ok := True;
    for j := 0 to TargetDirs.Count - 1 do
    begin
      CandDir := IncludeTrailingPathDelimiter(TargetDirs[j]);

      // Clean up DLSS-NR direct deployed files if install manifest is present
      ManifestPath := CandDir + 'dlssnr-amd-install.txt';
      if FileExists(ManifestPath) then
      begin
        Lines := TStringList.Create;
        try
          Lines.LoadFromFile(ManifestPath);
          for i := 0 to Lines.Count - 1 do
            if (Trim(Lines[i]) <> '') and FileExists(CandDir + Trim(Lines[i])) then
              DeleteFile(CandDir + Trim(Lines[i]));
          DeleteFile(ManifestPath);
        finally
          Lines.Free;
        end;
      end;

      if (EffectiveUninst <> '') and FileExists(EffectiveUninst) then
      begin
        if ATarget.BackupsDir <> '' then
        begin
          if not RunUninst(TargetDirs[j], ATarget.BackupsDir) then
            Ok := False;
        end;
        if (ATarget.LegacyBackupsDir <> '') and (ATarget.LegacyBackupsDir <> ATarget.BackupsDir) then
        begin
          if not RunUninst(TargetDirs[j], ATarget.LegacyBackupsDir) then
            Ok := False;
        end;
        if (ATarget.BackupsDir = '') and (ATarget.LegacyBackupsDir = '') then
        begin
          if not RunUninst(TargetDirs[j], IncludeTrailingPathDelimiter(EffectiveCfg) + 'backups') then
            Ok := False;
        end;
      end;
    end;

    Result := Ok;
    if not Result then
      AErrorMsg := 'Uninstaller returned a non-zero exit status';
  finally
    TargetDirs.Free;
  end;
  OutputStr := '';
end;

function IsVkBasaltBuiltInEffect(const AName: string): Boolean;
begin
  Result := SameText(AName, 'cas') or SameText(AName, 'fxaa') or
            SameText(AName, 'smaa') or SameText(AName, 'dls') or
            SameText(AName, 'lut');
end;

function IsVkPostBuiltInEffect(const AName: string): Boolean;
begin
  Result := SameText(AName, 'cas') or SameText(AName, 'fxaa') or
            SameText(AName, 'smaa') or SameText(AName, 'dls') or
            SameText(AName, 'deband') or SameText(AName, 'color') or
            SameText(AName, 'lut') or SameText(AName, 'none') or
            SameText(AName, 'rcas') or SameText(AName, 'grain') or
            SameText(AName, 'vignette') or SameText(AName, 'nis') or
            SameText(AName, 'cmaa2') or SameText(AName, 'taa') or
            SameText(AName, 'colorblind') or SameText(AName, 'autohdr') or
            SameText(AName, 'hdrtonemap') or SameText(AName, 'screenprofile') or
            SameText(AName, 'hud');
end;

function VkPostFxEffectKey(const ABaseName: string): string;
begin
  Result := Trim(ABaseName);
  if Result = '' then Exit;
  if not StartsText('fx_', Result) then
    Result := 'fx_' + Result;
end;

function VkPostStripFxPrefix(const AName: string): string;
begin
  Result := Trim(AName);
  if StartsText('fx_', Result) then
    Result := Copy(Result, 4, MaxInt);
end;

procedure InitDefaultVkPostSettings(out S: TVkPostSettings);
begin
  S := Default(TVkPostSettings);
  S.ToggleKey := 'Home';
  S.ToggleMode := 'press';
  S.EnableOnLaunch := True;
  S.ReloadOnConfigChange := True;
  S.ReloadOnShaderChange := True;
  S.MenuKey := 'End';
  S.SplitPosition := 0.5;
  S.SplitViewOnLaunch := False;
  S.ScreenshotOriginal := False;
  S.ScreenshotHdr := True;
  S.ScreenshotHdrFormat := 'avif';
  S.ScreenshotClipboard := False;
  // Performance, Upscaling, Frame Gen, BFI/CRT
  S.FpsLimit := 0;
  S.FpsLimitMethod := 'late';
  S.MaxFrameLatency := 0;
  S.Upscale := 'off';
  S.RenderScale := 0.75;
  S.RenderResolution := '';
  S.UpscaleSharpness := 0.8;
  S.FrameGeneration := 'off';
  S.FrameGenerationMax := 4;
  S.RefreshRate := 0;
  S.BfiEnabled := False;
  S.BfiFrames := 1;
  S.CrtBeamEnabled := False;
  S.CrtBeamFrames := 2;
  S.CrtBeamGamma := 2.2;
  // OSD & Bypass & Stability
  S.OsdEnabled := True;
  S.OsdDuration := 2.5;
  S.OsdPosition := 'top-left';
  S.OsdScale := 0;
  S.OsdOnLaunch := False;
  S.ShowTimings := False;
  S.TimingsKey := '';
  S.Language := 'auto';
  S.RemoteControl := True;
  S.ShaderCache := True;
  S.CrashGuard := True;
  S.MenuBlocksGame := True;
  S.OutputResolution := '';
  S.PerformanceTarget := 0;
  S.PerformanceKeep := '';
  S.DepthBeforeClear := True;
  S.HudEnabled := False;
  S.HudDetect := True;
  S.HudSensitivity := 0.5;
  S.HudShow := False;
  S.HudAreas := '';
  S.HudExceptAreas := '';
  S.Bypass := False;
  S.DesktopEffects := '';
  // Display HDR & Color Profile
  S.HdrScreenPeak := 1000;
  S.HdrScreenPaperWhite := 200;
  S.ScreenProfile := '';
  S.ScreenProfileCurves := True;
  // CAS
  S.CasEnabled := True;
  S.CasSharpness := 0.5;
  S.CasAntiHalo := 0.0;
  S.CasLumaOnly := False;
  S.CasDenoise := 0.0;
  // RCAS
  S.RcasEnabled := False;
  S.RcasSharpness := 0.8;
  S.RcasDenoise := False;
  // NIS
  S.NisEnabled := False;
  S.NisSharpness := 0.5;
  // DLS
  S.DlsEnabled := False;
  S.DlsSharpness := 0.5;
  S.DlsDenoise := 0.20;
  // FXAA
  S.FxaaEnabled := False;
  S.FxaaQualitySubpix := 0.75;
  S.FxaaQualityEdgeThreshold := 0.063;
  S.FxaaQualityEdgeThresholdMin := 0.0;
  // SMAA
  S.SmaaEnabled := False;
  S.SmaaEdgeDetection := 'color';
  S.SmaaThreshold := 0.01;
  S.SmaaDepthThreshold := 0.01;
  S.SmaaMaxSearchSteps := 112;
  S.SmaaMaxSearchStepsDiag := 20;
  S.SmaaCornerRounding := 25;
  // CMAA2
  S.Cmaa2Enabled := False;
  S.Cmaa2Quality := 'high';
  S.Cmaa2ExtraSharpness := False;
  // TAA
  S.TaaEnabled := False;
  S.TaaBlend := 0.85;
  S.TaaMotionEstimation := True;
  S.TaaSharpen := 0.25;
  // Depth
  S.DepthCapture := False;
  S.DepthCaptureLive := True;
  S.DepthInputIsUpsideDown := False;
  S.DepthInputIsReverse := False;
  S.DepthInputIsLogarithmic := False;
  S.DepthMultiplier := 1.0;
  S.DepthLinearizationFarPlane := 1000.0;
  // Deband
  S.DebandEnabled := False;
  S.DebandThreshold := 2.0;
  S.DebandWeber := 0.05;
  S.DebandAvgdiff := 3.4;
  S.DebandMaxdiff := 6.8;
  S.DebandMiddiff := 3.3;
  S.DebandRange := 16.0;
  S.DebandIterations := 4;
  // Color
  S.ColorEnabled := False;
  S.ColorBrightness := 0.0;
  S.ColorContrast := 1.0;
  S.ColorGamma := 1.0;
  S.ColorSaturation := 1.0;
  S.ColorVibrance := 0.0;
  S.ColorTemperature := 0.0;
  S.ColorTint := 0.0;
  // Colorblind
  S.ColorblindEnabled := False;
  S.ColorblindType := 'deuteranopia';
  S.ColorblindMode := 'correct';
  S.ColorblindStrength := 1.0;
  // Auto HDR
  S.AutoHdrEnabled := False;
  S.AutoHdrPeakBrightness := 1000;
  S.AutoHdrPaperWhite := 200;
  S.AutoHdrHighlights := 2.75;
  S.AutoHdrGamma := 2.2;
  S.AutoHdrFormat := 'hdr10';
  // HDR Tone Mapping
  S.HdrTonemapEnabled := False;
  S.HdrPeakBrightness := 1000;
  S.HdrGamePeak := 10000;
  S.HdrBlackLevel := 0.0;
  S.HdrSaturation := 1.0;
  S.HdrBrightness := 1.0;
  // Grain
  S.GrainEnabled := False;
  S.GrainIntensity := 0.25;
  S.GrainSize := 1.5;
  S.GrainColored := False;
  // Vignette
  S.VignetteEnabled := False;
  S.VignetteStrength := 0.4;
  S.VignetteRadius := 0.6;
  S.VignetteSoftness := 0.6;
  // LUT
  S.LutEnabled := False;
  S.LutFile := '';
  S.LutInterpolation := 'tetrahedral';
  S.LutDither := True;
  S.LutStrength := 1.0;
  S.ReshadeDefines := '';
  S.RetroarchShaderPath := '';
  S.RetroarchLibrary := '';
end;

function VkPostBoolStr(AValue: Boolean): string;
begin
  if AValue then Result := 'on' else Result := 'off';
end;

function VkPostBoolIntStr(AValue: Boolean): string;
begin
  if AValue then Result := '1' else Result := '0';
end;

function VkPostParseBool(const AVal: string; ADefault: Boolean): Boolean;
var
  L: string;
begin
  L := LowerCase(Trim(AVal));
  if (L = 'true') or (L = 'on') or (L = '1') or (L = 'yes') then
    Result := True
  else if (L = 'false') or (L = 'off') or (L = '0') or (L = 'no') then
    Result := False
  else
    Result := ADefault;
end;

function VkPostUnquote(const AVal: string): string;
begin
  Result := Trim(AVal);
  if (Length(Result) >= 2) and (Result[1] = '"') and (Result[Length(Result)] = '"') then
    Result := Copy(Result, 2, Length(Result) - 2);
end;

function SaveVkPostConfig(const Settings: TVkPostSettings; out ErrMsg: string): Boolean;
var
  Lines: TStringList;
  FS: TFormatSettings;
  EffectsLine, EffectName, RelPath, FullPath, ShadersRoot, IncPath, TexPath: string;
  CfgPath, CfgDir, BgmodPath: string;
  i, EqPos: Integer;
  Ini: TIniFile;
begin
  Result := False;
  ErrMsg := '';

  CfgPath := Trim(Settings.PostCfgFile);
  if CfgPath = '' then
  begin
    if Settings.PostFolder = '' then
    begin
      ErrMsg := 'vkPost directory not found';
      Exit;
    end;
    CfgPath := IncludeTrailingPathDelimiter(Settings.PostFolder) + 'vkPost.conf';
  end;

  FS := DefaultFormatSettings;
  FS.DecimalSeparator := '.';

  ShadersRoot := TConfigManager.GetSharedReShadeShadersDir;
  if Trim(Settings.ReshadeIncludePath) <> '' then
    IncPath := Trim(Settings.ReshadeIncludePath)
  else
    IncPath := IncludeTrailingPathDelimiter(ShadersRoot) + 'Shaders/**';
  if Trim(Settings.ReshadeTexturePath) <> '' then
    TexPath := Trim(Settings.ReshadeTexturePath)
  else
    TexPath := IncludeTrailingPathDelimiter(ShadersRoot) + 'Textures/**';

  Lines := TStringList.Create;
  try
    Lines.Add('################### File Generated by Goverlay ' + Settings.Version + ' ' + Settings.Channel + ' ###################');
    Lines.Add('');

    // Build effects pipeline line
    EffectsLine := '';
    if Assigned(Settings.PipelineEffects) and (Settings.PipelineEffects.Count > 0) then
    begin
      for i := 0 to Settings.PipelineEffects.Count - 1 do
      begin
        EffectName := Trim(Settings.PipelineEffects[i]);
        if EffectName = '' then Continue;
        if EffectsLine <> '' then EffectsLine := EffectsLine + ':';
        EffectsLine := EffectsLine + EffectName;
      end;
    end
    else
    begin
      if Settings.CasEnabled then
      begin
        if EffectsLine <> '' then EffectsLine := EffectsLine + ':';
        EffectsLine := EffectsLine + 'cas';
      end;
      if Settings.RcasEnabled then
      begin
        if EffectsLine <> '' then EffectsLine := EffectsLine + ':';
        EffectsLine := EffectsLine + 'rcas';
      end;
      if Settings.NisEnabled then
      begin
        if EffectsLine <> '' then EffectsLine := EffectsLine + ':';
        EffectsLine := EffectsLine + 'nis';
      end;
      if Settings.DlsEnabled then
      begin
        if EffectsLine <> '' then EffectsLine := EffectsLine + ':';
        EffectsLine := EffectsLine + 'dls';
      end;
      if Settings.FxaaEnabled then
      begin
        if EffectsLine <> '' then EffectsLine := EffectsLine + ':';
        EffectsLine := EffectsLine + 'fxaa';
      end;
      if Settings.SmaaEnabled then
      begin
        if EffectsLine <> '' then EffectsLine := EffectsLine + ':';
        EffectsLine := EffectsLine + 'smaa';
      end;
      if Settings.Cmaa2Enabled then
      begin
        if EffectsLine <> '' then EffectsLine := EffectsLine + ':';
        EffectsLine := EffectsLine + 'cmaa2';
      end;
      if Settings.TaaEnabled then
      begin
        if EffectsLine <> '' then EffectsLine := EffectsLine + ':';
        EffectsLine := EffectsLine + 'taa';
      end;
      if Settings.DebandEnabled then
      begin
        if EffectsLine <> '' then EffectsLine := EffectsLine + ':';
        EffectsLine := EffectsLine + 'deband';
      end;
      if Settings.ColorEnabled then
      begin
        if EffectsLine <> '' then EffectsLine := EffectsLine + ':';
        EffectsLine := EffectsLine + 'color';
      end;
      if Settings.ColorblindEnabled then
      begin
        if EffectsLine <> '' then EffectsLine := EffectsLine + ':';
        EffectsLine := EffectsLine + 'colorblind';
      end;
      if Settings.GrainEnabled then
      begin
        if EffectsLine <> '' then EffectsLine := EffectsLine + ':';
        EffectsLine := EffectsLine + 'grain';
      end;
      if Settings.VignetteEnabled then
      begin
        if EffectsLine <> '' then EffectsLine := EffectsLine + ':';
        EffectsLine := EffectsLine + 'vignette';
      end;
      if Settings.LutEnabled and (Trim(Settings.LutFile) <> '') then
      begin
        if EffectsLine <> '' then EffectsLine := EffectsLine + ':';
        EffectsLine := EffectsLine + 'lut';
      end;
      if Settings.HdrTonemapEnabled then
      begin
        if EffectsLine <> '' then EffectsLine := EffectsLine + ':';
        EffectsLine := EffectsLine + 'hdrtonemap';
      end;
      if Settings.AutoHdrEnabled then
      begin
        if EffectsLine <> '' then EffectsLine := EffectsLine + ':';
        EffectsLine := EffectsLine + 'autohdr';
      end;
      if Settings.HudEnabled then
      begin
        if EffectsLine <> '' then EffectsLine := EffectsLine + ':';
        EffectsLine := EffectsLine + 'hud';
      end;
      if Assigned(Settings.ReshadeEffects) then
      begin
        for i := 0 to Settings.ReshadeEffects.Count - 1 do
        begin
          RelPath := Trim(Settings.ReshadeEffects[i]);
          if RelPath = '' then Continue;
          EqPos := Pos('=', RelPath);
          if EqPos > 0 then
            EffectName := Trim(Copy(RelPath, 1, EqPos - 1))
          else
            EffectName := VkPostFxEffectKey(ChangeFileExt(ExtractFileName(RelPath), ''));
          if EffectName = '' then Continue;
          if EffectsLine <> '' then EffectsLine := EffectsLine + ':';
          EffectsLine := EffectsLine + EffectName;
        end;
      end;
    end;

    if EffectsLine <> '' then
      Lines.Add('effects = ' + EffectsLine)
    else
      Lines.Add('effects = none');
    Lines.Add('');

    // Hotkeys & Behavior
    if Trim(Settings.ToggleKey) <> '' then
      Lines.Add('toggleKey = ' + Trim(Settings.ToggleKey))
    else
      Lines.Add('toggleKey = Home');
    if SameText(Trim(Settings.ToggleMode), 'hold') then
      Lines.Add('toggleMode = hold')
    else
      Lines.Add('toggleMode = press');
    if Settings.EnableOnLaunch then
      Lines.Add('enableOnLaunch = True')
    else
      Lines.Add('enableOnLaunch = False');
    if Settings.ReloadOnConfigChange then
      Lines.Add('reloadOnConfigChange = True')
    else
      Lines.Add('reloadOnConfigChange = False');
    Lines.Add('reloadOnShaderChange = ' + VkPostBoolStr(Settings.ReloadOnShaderChange));
    if Trim(Settings.ReloadKey) <> '' then
      Lines.Add('reloadKey = ' + Trim(Settings.ReloadKey));
    if Trim(Settings.MenuKey) <> '' then
      Lines.Add('menuKey = ' + Trim(Settings.MenuKey));
    if Trim(Settings.PresetKey) <> '' then
      Lines.Add('presetKey = ' + Trim(Settings.PresetKey));
    if Trim(Settings.DefaultPreset) <> '' then
      Lines.Add('preset = ' + Trim(Settings.DefaultPreset));
    if Trim(Settings.SplitKey) <> '' then
      Lines.Add('splitKey = ' + Trim(Settings.SplitKey));
    Lines.Add('splitPosition = ' + FloatToStrF(Settings.SplitPosition, ffFixed, 4, 2, FS));
    Lines.Add('splitViewOnLaunch = ' + VkPostBoolStr(Settings.SplitViewOnLaunch));
    if Trim(Settings.ScreenshotKey) <> '' then
      Lines.Add('screenshotKey = ' + Trim(Settings.ScreenshotKey));
    if Trim(Settings.ScreenshotDir) <> '' then
      Lines.Add('screenshotDir = "' + Trim(Settings.ScreenshotDir) + '"');
    Lines.Add('screenshotOriginal = ' + VkPostBoolStr(Settings.ScreenshotOriginal));
    Lines.Add('screenshotHdr = ' + VkPostBoolStr(Settings.ScreenshotHdr));
    if SameText(Trim(Settings.ScreenshotHdrFormat), 'png') then
      Lines.Add('screenshotHdrFormat = png')
    else
      Lines.Add('screenshotHdrFormat = avif');
    Lines.Add('screenshotClipboard = ' + VkPostBoolStr(Settings.ScreenshotClipboard));
    if Trim(Settings.ToggleButton) <> '' then
      Lines.Add('toggleButton = ' + Trim(Settings.ToggleButton));
    if Trim(Settings.MenuButton) <> '' then
      Lines.Add('menuButton = ' + Trim(Settings.MenuButton));
    if Trim(Settings.ScreenshotButton) <> '' then
      Lines.Add('screenshotButton = ' + Trim(Settings.ScreenshotButton));
    if Trim(Settings.SplitButton) <> '' then
      Lines.Add('splitButton = ' + Trim(Settings.SplitButton));
    if Trim(Settings.PresetButton) <> '' then
      Lines.Add('presetButton = ' + Trim(Settings.PresetButton));
    if Trim(Settings.ReloadButton) <> '' then
      Lines.Add('reloadButton = ' + Trim(Settings.ReloadButton));
    if Trim(Settings.TimingsButton) <> '' then
      Lines.Add('timingsButton = ' + Trim(Settings.TimingsButton));
    Lines.Add('');

    // Performance, Latency, Upscaling, Frame Generation, BFI & CRT Beam
    if Settings.FpsLimit > 0 then
      Lines.Add('fpsLimit = ' + IntToStr(Settings.FpsLimit));
    if SameText(Trim(Settings.FpsLimitMethod), 'early') then
      Lines.Add('fpsLimitMethod = early')
    else if Settings.FpsLimit > 0 then
      Lines.Add('fpsLimitMethod = late');
    if Settings.MaxFrameLatency > 0 then
      Lines.Add('maxFrameLatency = ' + IntToStr(Settings.MaxFrameLatency));
    if (Trim(Settings.Upscale) <> '') and (not SameText(Trim(Settings.Upscale), 'off')) then
    begin
      Lines.Add('upscale = ' + LowerCase(Trim(Settings.Upscale)));
      Lines.Add('renderScale = ' + FloatToStrF(Settings.RenderScale, ffFixed, 4, 2, FS));
      if Trim(Settings.RenderResolution) <> '' then
        Lines.Add('renderResolution = ' + Trim(Settings.RenderResolution));
      if Trim(Settings.OutputResolution) <> '' then
        Lines.Add('outputResolution = ' + Trim(Settings.OutputResolution));
      Lines.Add('upscaleSharpness = ' + FloatToStrF(Settings.UpscaleSharpness, ffFixed, 4, 2, FS));
    end
    else if Trim(Settings.OutputResolution) <> '' then
      Lines.Add('outputResolution = ' + Trim(Settings.OutputResolution));
    if Settings.PerformanceTarget > 0 then
      Lines.Add('performanceTarget = ' + IntToStr(Settings.PerformanceTarget));
    if Trim(Settings.PerformanceKeep) <> '' then
      Lines.Add('performanceKeep = ' + Trim(Settings.PerformanceKeep));
    if (Trim(Settings.FrameGeneration) <> '') and (not SameText(Trim(Settings.FrameGeneration), 'off')) then
    begin
      Lines.Add('frameGeneration = ' + LowerCase(Trim(Settings.FrameGeneration)));
      Lines.Add('frameGenerationMax = ' + IntToStr(Settings.FrameGenerationMax));
      if Settings.RefreshRate > 0 then
        Lines.Add('refreshRate = ' + IntToStr(Settings.RefreshRate));
    end;
    if Settings.BfiEnabled then
    begin
      Lines.Add('bfi = on');
      Lines.Add('bfiFrames = ' + IntToStr(Settings.BfiFrames));
    end;
    if Settings.CrtBeamEnabled then
    begin
      Lines.Add('crtBeam = on');
      Lines.Add('crtBeamFrames = ' + IntToStr(Settings.CrtBeamFrames));
      Lines.Add('crtBeamGamma = ' + FloatToStrF(Settings.CrtBeamGamma, ffFixed, 4, 2, FS));
    end;
    Lines.Add('');

    // OSD, Language, Bypass & Stability
    Lines.Add('osd = ' + VkPostBoolStr(Settings.OsdEnabled));
    Lines.Add('osdDuration = ' + FloatToStrF(Settings.OsdDuration, ffFixed, 4, 1, FS));
    if Trim(Settings.OsdPosition) <> '' then
      Lines.Add('osdPosition = ' + Trim(Settings.OsdPosition))
    else
      Lines.Add('osdPosition = top-left');
    Lines.Add('osdScale = ' + IntToStr(Settings.OsdScale));
    Lines.Add('osdOnLaunch = ' + VkPostBoolStr(Settings.OsdOnLaunch));
    Lines.Add('showTimings = ' + VkPostBoolStr(Settings.ShowTimings));
    if Trim(Settings.TimingsKey) <> '' then
      Lines.Add('timingsKey = ' + Trim(Settings.TimingsKey));
    if (Trim(Settings.Language) <> '') and (not SameText(Trim(Settings.Language), 'auto')) then
      Lines.Add('language = ' + LowerCase(Trim(Settings.Language)));
    Lines.Add('remoteControl = ' + VkPostBoolStr(Settings.RemoteControl));
    Lines.Add('crashGuard = ' + VkPostBoolStr(Settings.CrashGuard));
    if not Settings.MenuBlocksGame then
      Lines.Add('menuBlocksGame = off');
    if Trim(Settings.BypassApps) <> '' then
      Lines.Add('bypassApps = ' + Trim(Settings.BypassApps));
    if Settings.Bypass then
      Lines.Add('bypass = on');
    if Trim(Settings.DesktopEffects) <> '' then
      Lines.Add('desktopEffects = ' + Trim(Settings.DesktopEffects));
    Lines.Add('');

    // Display HDR & Color Profile
    Lines.Add('hdrScreenPeak = ' + IntToStr(Settings.HdrScreenPeak));
    Lines.Add('hdrScreenPaperWhite = ' + IntToStr(Settings.HdrScreenPaperWhite));
    if Trim(Settings.ScreenProfile) <> '' then
    begin
      Lines.Add('screenProfile = "' + Trim(Settings.ScreenProfile) + '"');
      Lines.Add('screenProfileCurves = ' + VkPostBoolStr(Settings.ScreenProfileCurves));
    end;
    Lines.Add('');

    // Depth Capture
    Lines.Add('depthCapture = ' + VkPostBoolStr(Settings.DepthCapture));
    Lines.Add('depthCaptureLive = ' + VkPostBoolStr(Settings.DepthCaptureLive));
    if not Settings.DepthBeforeClear then
      Lines.Add('depthBeforeClear = off');
    Lines.Add('depthInputIsUpsideDown = ' + VkPostBoolIntStr(Settings.DepthInputIsUpsideDown));
    Lines.Add('depthInputIsReverse = ' + VkPostBoolIntStr(Settings.DepthInputIsReverse));
    Lines.Add('depthInputIsLogarithmic = ' + VkPostBoolIntStr(Settings.DepthInputIsLogarithmic));
    Lines.Add('depthMultiplier = ' + FloatToStrF(Settings.DepthMultiplier, ffFixed, 5, 2, FS));
    Lines.Add('depthLinearizationFarPlane = ' + FloatToStrF(Settings.DepthLinearizationFarPlane, ffFixed, 6, 1, FS));
    // HUD Protection (v1.4.0)
    if Settings.HudEnabled or (not Settings.HudDetect) or
       (Abs(Settings.HudSensitivity - 0.5) > 0.005) or Settings.HudShow or
       (Trim(Settings.HudAreas) <> '') or (Trim(Settings.HudExceptAreas) <> '') then
    begin
      Lines.Add('');
      if not Settings.HudDetect then
        Lines.Add('hudDetect = off')
      else if Settings.HudEnabled then
        Lines.Add('hudDetect = on');
      if Settings.HudEnabled or (Abs(Settings.HudSensitivity - 0.5) > 0.005) then
        Lines.Add('hudSensitivity = ' + FloatToStrF(Settings.HudSensitivity, ffFixed, 4, 2, FS));
      if Settings.HudShow then
        Lines.Add('hudShow = on');
      if Trim(Settings.HudAreas) <> '' then
        Lines.Add('hudAreas = ' + Trim(Settings.HudAreas));
      if Trim(Settings.HudExceptAreas) <> '' then
        Lines.Add('hudExceptAreas = ' + Trim(Settings.HudExceptAreas));
    end;
    Lines.Add('');

    // CAS
    Lines.Add('casSharpness = ' + FloatToStrF(Settings.CasSharpness, ffFixed, 4, 2, FS));
    Lines.Add('casAntiHalo = ' + FloatToStrF(Settings.CasAntiHalo, ffFixed, 4, 2, FS));
    Lines.Add('casLumaOnly = ' + VkPostBoolStr(Settings.CasLumaOnly));
    Lines.Add('casDenoise = ' + FloatToStrF(Settings.CasDenoise, ffFixed, 4, 2, FS));
    Lines.Add('');

    // RCAS
    Lines.Add('rcasSharpness = ' + FloatToStrF(Settings.RcasSharpness, ffFixed, 4, 2, FS));
    Lines.Add('rcasDenoise = ' + VkPostBoolStr(Settings.RcasDenoise));
    Lines.Add('');

    // NIS
    Lines.Add('nisSharpness = ' + FloatToStrF(Settings.NisSharpness, ffFixed, 4, 2, FS));
    Lines.Add('');

    // DLS
    Lines.Add('dlsSharpness = ' + FloatToStrF(Settings.DlsSharpness, ffFixed, 4, 2, FS));
    Lines.Add('dlsDenoise = ' + FloatToStrF(Settings.DlsDenoise, ffFixed, 4, 2, FS));
    Lines.Add('');

    // FXAA
    Lines.Add('fxaaQualitySubpix = ' + FloatToStrF(Settings.FxaaQualitySubpix, ffFixed, 4, 2, FS));
    Lines.Add('fxaaQualityEdgeThreshold = ' + FloatToStrF(Settings.FxaaQualityEdgeThreshold, ffFixed, 4, 3, FS));
    Lines.Add('fxaaQualityEdgeThresholdMin = ' + FloatToStrF(Settings.FxaaQualityEdgeThresholdMin, ffFixed, 4, 4, FS));
    Lines.Add('');

    // SMAA
    if Trim(Settings.SmaaEdgeDetection) <> '' then
      Lines.Add('smaaEdgeDetection = ' + LowerCase(Trim(Settings.SmaaEdgeDetection)))
    else
      Lines.Add('smaaEdgeDetection = color');
    Lines.Add('smaaThreshold = ' + FloatToStrF(Settings.SmaaThreshold, ffFixed, 4, 3, FS));
    Lines.Add('smaaDepthThreshold = ' + FloatToStrF(Settings.SmaaDepthThreshold, ffFixed, 4, 3, FS));
    Lines.Add('smaaMaxSearchSteps = ' + IntToStr(Settings.SmaaMaxSearchSteps));
    Lines.Add('smaaMaxSearchStepsDiag = ' + IntToStr(Settings.SmaaMaxSearchStepsDiag));
    Lines.Add('smaaCornerRounding = ' + IntToStr(Settings.SmaaCornerRounding));
    Lines.Add('');

    // CMAA2
    if Trim(Settings.Cmaa2Quality) <> '' then
      Lines.Add('cmaa2Quality = ' + LowerCase(Trim(Settings.Cmaa2Quality)))
    else
      Lines.Add('cmaa2Quality = high');
    Lines.Add('cmaa2ExtraSharpness = ' + VkPostBoolStr(Settings.Cmaa2ExtraSharpness));
    Lines.Add('');

    // TAA
    Lines.Add('taaBlend = ' + FloatToStrF(Settings.TaaBlend, ffFixed, 4, 2, FS));
    Lines.Add('taaMotionEstimation = ' + VkPostBoolStr(Settings.TaaMotionEstimation));
    Lines.Add('taaSharpen = ' + FloatToStrF(Settings.TaaSharpen, ffFixed, 4, 2, FS));
    Lines.Add('');

    // Deband
    Lines.Add('debandThreshold = ' + FloatToStrF(Settings.DebandThreshold, ffFixed, 4, 1, FS));
    Lines.Add('debandWeber = ' + FloatToStrF(Settings.DebandWeber, ffFixed, 4, 2, FS));
    Lines.Add('debandAvgdiff = ' + FloatToStrF(Settings.DebandAvgdiff, ffFixed, 4, 1, FS));
    Lines.Add('debandMaxdiff = ' + FloatToStrF(Settings.DebandMaxdiff, ffFixed, 4, 1, FS));
    Lines.Add('debandMiddiff = ' + FloatToStrF(Settings.DebandMiddiff, ffFixed, 4, 1, FS));
    Lines.Add('debandRange = ' + FloatToStrF(Settings.DebandRange, ffFixed, 5, 1, FS));
    Lines.Add('debandIterations = ' + IntToStr(Settings.DebandIterations));
    Lines.Add('');

    // Color
    Lines.Add('colorBrightness = ' + FloatToStrF(Settings.ColorBrightness, ffFixed, 4, 2, FS));
    Lines.Add('colorContrast = ' + FloatToStrF(Settings.ColorContrast, ffFixed, 4, 2, FS));
    Lines.Add('colorGamma = ' + FloatToStrF(Settings.ColorGamma, ffFixed, 4, 2, FS));
    Lines.Add('colorSaturation = ' + FloatToStrF(Settings.ColorSaturation, ffFixed, 4, 2, FS));
    Lines.Add('colorVibrance = ' + FloatToStrF(Settings.ColorVibrance, ffFixed, 4, 2, FS));
    Lines.Add('colorTemperature = ' + FloatToStrF(Settings.ColorTemperature, ffFixed, 4, 2, FS));
    Lines.Add('colorTint = ' + FloatToStrF(Settings.ColorTint, ffFixed, 4, 2, FS));
    Lines.Add('');

    // Colorblind
    if Trim(Settings.ColorblindType) <> '' then
      Lines.Add('colorblindType = ' + LowerCase(Trim(Settings.ColorblindType)))
    else
      Lines.Add('colorblindType = deuteranopia');
    if SameText(Trim(Settings.ColorblindMode), 'simulate') then
      Lines.Add('colorblindMode = simulate')
    else
      Lines.Add('colorblindMode = correct');
    Lines.Add('colorblindStrength = ' + FloatToStrF(Settings.ColorblindStrength, ffFixed, 4, 2, FS));
    Lines.Add('');

    // Auto HDR
    Lines.Add('autoHdrPeakBrightness = ' + IntToStr(Settings.AutoHdrPeakBrightness));
    Lines.Add('autoHdrPaperWhite = ' + IntToStr(Settings.AutoHdrPaperWhite));
    Lines.Add('autoHdrHighlights = ' + FloatToStrF(Settings.AutoHdrHighlights, ffFixed, 4, 2, FS));
    Lines.Add('autoHdrGamma = ' + FloatToStrF(Settings.AutoHdrGamma, ffFixed, 4, 2, FS));
    if SameText(Trim(Settings.AutoHdrFormat), 'scrgb') then
      Lines.Add('autoHdrFormat = scrgb')
    else
      Lines.Add('autoHdrFormat = hdr10');
    Lines.Add('');

    // HDR Tone Mapping
    Lines.Add('hdrPeakBrightness = ' + IntToStr(Settings.HdrPeakBrightness));
    Lines.Add('hdrGamePeak = ' + IntToStr(Settings.HdrGamePeak));
    Lines.Add('hdrBlackLevel = ' + FloatToStrF(Settings.HdrBlackLevel, ffFixed, 4, 2, FS));
    Lines.Add('hdrSaturation = ' + FloatToStrF(Settings.HdrSaturation, ffFixed, 4, 2, FS));
    Lines.Add('hdrBrightness = ' + FloatToStrF(Settings.HdrBrightness, ffFixed, 4, 2, FS));
    Lines.Add('');

    // Grain
    Lines.Add('grainIntensity = ' + FloatToStrF(Settings.GrainIntensity, ffFixed, 4, 2, FS));
    Lines.Add('grainSize = ' + FloatToStrF(Settings.GrainSize, ffFixed, 4, 2, FS));
    Lines.Add('grainColored = ' + VkPostBoolStr(Settings.GrainColored));
    Lines.Add('');

    // Vignette
    Lines.Add('vignetteStrength = ' + FloatToStrF(Settings.VignetteStrength, ffFixed, 4, 2, FS));
    Lines.Add('vignetteRadius = ' + FloatToStrF(Settings.VignetteRadius, ffFixed, 4, 2, FS));
    Lines.Add('vignetteSoftness = ' + FloatToStrF(Settings.VignetteSoftness, ffFixed, 4, 2, FS));
    Lines.Add('');

    // LUT
    Lines.Add('lutFile = "' + Trim(Settings.LutFile) + '"');
    if SameText(Trim(Settings.LutInterpolation), 'trilinear') then
      Lines.Add('lutInterpolation = trilinear')
    else
      Lines.Add('lutInterpolation = tetrahedral');
    Lines.Add('lutDither = ' + VkPostBoolStr(Settings.LutDither));
    Lines.Add('lutStrength = ' + FloatToStrF(Settings.LutStrength, ffFixed, 4, 2, FS));
    Lines.Add('');

    // ReShade FX & RetroArch search paths and shaders
    Lines.Add('reshadeIncludePath = "' + IncPath + '"');
    Lines.Add('reshadeTexturePath = "' + TexPath + '"');
    if Trim(Settings.ReshadeDefines) <> '' then
      Lines.Add('reshadeDefines = ' + Trim(Settings.ReshadeDefines));
    if Trim(Settings.RetroarchShaderPath) <> '' then
      Lines.Add('retroarchShaderPath = "' + Trim(Settings.RetroarchShaderPath) + '"');
    if Trim(Settings.RetroarchLibrary) <> '' then
      Lines.Add('retroarchLibrary = "' + Trim(Settings.RetroarchLibrary) + '"');
    Lines.Add('shaderCache = ' + VkPostBoolStr(Settings.ShaderCache));
    if Assigned(Settings.ReshadeEffects) then
    begin
      for i := 0 to Settings.ReshadeEffects.Count - 1 do
      begin
        RelPath := Trim(Settings.ReshadeEffects[i]);
        if RelPath = '' then Continue;
        EqPos := Pos('=', RelPath);
        if EqPos > 0 then
        begin
          EffectName := Trim(Copy(RelPath, 1, EqPos - 1));
          FullPath := VkPostUnquote(Copy(RelPath, EqPos + 1, MaxInt));
        end
        else
        begin
          EffectName := VkPostFxEffectKey(ChangeFileExt(ExtractFileName(RelPath), ''));
          if (RelPath[1] = '/') or (Pos(':', RelPath) > 0) then
            FullPath := RelPath
          else
            FullPath := IncludeTrailingPathDelimiter(ShadersRoot) + RelPath;
        end;
        if EffectName = '' then Continue;
        Lines.Add(EffectName + ' = "' + FullPath + '"');
      end;
    end;
    if Assigned(Settings.ReshadeUniforms) then
    begin
      for i := 0 to Settings.ReshadeUniforms.Count - 1 do
      begin
        RelPath := Trim(Settings.ReshadeUniforms[i]);
        if (RelPath <> '') and (Pos('=', RelPath) > 0) then
          Lines.Add(RelPath);
      end;
    end;

    // Presets MUST come last per vkPost.conf spec
    if Assigned(Settings.PresetsRaw) and (Settings.PresetsRaw.Count > 0) then
    begin
      Lines.Add('');
      for i := 0 to Settings.PresetsRaw.Count - 1 do
        Lines.Add(Settings.PresetsRaw[i]);
    end;

    CfgDir := ExtractFileDir(CfgPath);
    if (CfgDir <> '') and not DirectoryExists(CfgDir) then
      ForceDirectories(CfgDir);
    if FileExists(CfgPath) and not FileExists(CfgPath + '.bak') then
    begin
      with TStringList.Create do
      try
        LoadFromFile(CfgPath);
        if Pos('File Generated by Goverlay', Text) = 0 then
          CopyFile(CfgPath, CfgPath + '.bak');
      finally
        Free;
      end;
    end;
    Lines.SaveToFile(CfgPath);

    // Sync bgmod.conf when ActiveGameName context is configured
    if Trim(Settings.ActiveGameName) <> '' then
    begin
      BgmodPath := GetGameConfigDir(Settings.ActiveGameName) + 'bgmod.conf';
      ForceDirectories(ExtractFilePath(BgmodPath));
      Ini := TIniFile.Create(BgmodPath);
      try
        if Ini.ReadString('Config', 'GOVERLAY_VKPOST', '') <> '0' then
          Ini.WriteString('Config', 'GOVERLAY_VKPOST', '1');
      finally
        Ini.Free;
      end;
    end;

    Result := True;
  except
    on E: Exception do
    begin
      ErrMsg := E.Message;
      Result := False;
    end;
  end;
  Lines.Free;
end;

function LoadVkPostConfig(const CfgFile: string; var Settings: TVkPostSettings): Boolean;
var
  Lines: TStringList;
  FS: TFormatSettings;
  Line, Key, Val, ValUnq, LowerKey, Tok, TokTrim: string;
  EffectsList: TStringList;
  EqPos, i: Integer;
  InPresets: Boolean;
  SavedFx, SavedUni, SavedPipe, SavedPresets: TStrings;
begin
  Result := False;
  SavedFx := Settings.ReshadeEffects;
  SavedUni := Settings.ReshadeUniforms;
  SavedPipe := Settings.PipelineEffects;
  SavedPresets := Settings.PresetsRaw;
  InitDefaultVkPostSettings(Settings);
  Settings.ReshadeEffects := SavedFx;
  Settings.ReshadeUniforms := SavedUni;
  Settings.PipelineEffects := SavedPipe;
  Settings.PresetsRaw := SavedPresets;
  Settings.PostCfgFile := CfgFile;
  if not FileExists(CfgFile) then Exit;

  FS := DefaultFormatSettings;
  FS.DecimalSeparator := '.';

  Lines := TStringList.Create;
  EffectsList := TStringList.Create;
  try
    Lines.LoadFromFile(CfgFile);
    InPresets := False;
    // Reset built-in enabled flags so the effects= line dictates them
    Settings.CasEnabled := False;
    Settings.RcasEnabled := False;
    Settings.NisEnabled := False;
    Settings.DlsEnabled := False;
    Settings.FxaaEnabled := False;
    Settings.SmaaEnabled := False;
    Settings.Cmaa2Enabled := False;
    Settings.TaaEnabled := False;
    Settings.DebandEnabled := False;
    Settings.ColorEnabled := False;
    Settings.ColorblindEnabled := False;
    Settings.AutoHdrEnabled := False;
    Settings.HdrTonemapEnabled := False;
    Settings.GrainEnabled := False;
    Settings.VignetteEnabled := False;
    Settings.LutEnabled := False;

    for i := 0 to Lines.Count - 1 do
    begin
      Line := Trim(Lines[i]);
      if (Line = '') or (Line[1] = '#') then
      begin
        if InPresets and Assigned(Settings.PresetsRaw) then
          Settings.PresetsRaw.Add(Lines[i]);
        Continue;
      end;

      if (Line[1] = '[') and (Pos(']', Line) > 1) then
      begin
        InPresets := True;
        if Assigned(Settings.PresetsRaw) then
          Settings.PresetsRaw.Add(Lines[i]);
        Continue;
      end;

      if InPresets then
      begin
        if Assigned(Settings.PresetsRaw) then
          Settings.PresetsRaw.Add(Lines[i]);
        Continue;
      end;

      EqPos := Pos('=', Line);
      if EqPos = 0 then Continue;
      Key := Trim(Copy(Line, 1, EqPos - 1));
      Val := Trim(Copy(Line, EqPos + 1, MaxInt));
      ValUnq := VkPostUnquote(Val);
      LowerKey := LowerCase(Key);

      if LowerKey = 'effects' then
      begin
        EffectsList.Delimiter := ':';
        EffectsList.StrictDelimiter := True;
        EffectsList.DelimitedText := ValUnq;
        if Assigned(Settings.PipelineEffects) then
          Settings.PipelineEffects.Clear;
        for Tok in EffectsList do
        begin
          TokTrim := Trim(Tok);
          if (TokTrim = '') or SameText(TokTrim, 'none') then Continue;
          if Assigned(Settings.PipelineEffects) then
            Settings.PipelineEffects.Add(TokTrim);
          if SameText(TokTrim, 'cas') then Settings.CasEnabled := True
          else if SameText(TokTrim, 'rcas') then Settings.RcasEnabled := True
          else if SameText(TokTrim, 'nis') then Settings.NisEnabled := True
          else if SameText(TokTrim, 'dls') then Settings.DlsEnabled := True
          else if SameText(TokTrim, 'fxaa') then Settings.FxaaEnabled := True
          else if SameText(TokTrim, 'smaa') then Settings.SmaaEnabled := True
          else if SameText(TokTrim, 'cmaa2') then Settings.Cmaa2Enabled := True
          else if SameText(TokTrim, 'taa') then Settings.TaaEnabled := True
          else if SameText(TokTrim, 'deband') then Settings.DebandEnabled := True
          else if SameText(TokTrim, 'color') then Settings.ColorEnabled := True
          else if SameText(TokTrim, 'colorblind') then Settings.ColorblindEnabled := True
          else if SameText(TokTrim, 'autohdr') then Settings.AutoHdrEnabled := True
          else if SameText(TokTrim, 'hdrtonemap') then Settings.HdrTonemapEnabled := True
          else if SameText(TokTrim, 'grain') then Settings.GrainEnabled := True
          else if SameText(TokTrim, 'vignette') then Settings.VignetteEnabled := True
          else if SameText(TokTrim, 'lut') then Settings.LutEnabled := True
          else if SameText(TokTrim, 'hud') then Settings.HudEnabled := True;
        end;
      end
      else if LowerKey = 'togglekey' then Settings.ToggleKey := ValUnq
      else if LowerKey = 'togglemode' then Settings.ToggleMode := LowerCase(ValUnq)
      else if LowerKey = 'enableonlaunch' then Settings.EnableOnLaunch := VkPostParseBool(ValUnq, True)
      else if LowerKey = 'reloadonconfigchange' then Settings.ReloadOnConfigChange := VkPostParseBool(ValUnq, True)
      else if LowerKey = 'reloadonshaderchange' then Settings.ReloadOnShaderChange := VkPostParseBool(ValUnq, True)
      else if LowerKey = 'reloadkey' then Settings.ReloadKey := ValUnq
      else if LowerKey = 'menukey' then Settings.MenuKey := ValUnq
      else if LowerKey = 'presetkey' then Settings.PresetKey := ValUnq
      else if LowerKey = 'preset' then Settings.DefaultPreset := ValUnq
      else if LowerKey = 'splitkey' then Settings.SplitKey := ValUnq
      else if LowerKey = 'splitposition' then Settings.SplitPosition := StrToFloatDef(ValUnq, 0.5, FS)
      else if LowerKey = 'splitviewonlaunch' then Settings.SplitViewOnLaunch := VkPostParseBool(ValUnq, False)
      else if LowerKey = 'screenshotkey' then Settings.ScreenshotKey := ValUnq
      else if LowerKey = 'screenshotdir' then Settings.ScreenshotDir := ValUnq
      else if LowerKey = 'screenshotoriginal' then Settings.ScreenshotOriginal := VkPostParseBool(ValUnq, False)
      else if LowerKey = 'screenshothdr' then Settings.ScreenshotHdr := VkPostParseBool(ValUnq, True)
      else if LowerKey = 'screenshothdrformat' then Settings.ScreenshotHdrFormat := LowerCase(ValUnq)
      else if LowerKey = 'screenshotclipboard' then Settings.ScreenshotClipboard := VkPostParseBool(ValUnq, False)
      else if LowerKey = 'togglebutton' then Settings.ToggleButton := ValUnq
      else if LowerKey = 'menubutton' then Settings.MenuButton := ValUnq
      else if LowerKey = 'screenshotbutton' then Settings.ScreenshotButton := ValUnq
      else if LowerKey = 'splitbutton' then Settings.SplitButton := ValUnq
      else if LowerKey = 'presetbutton' then Settings.PresetButton := ValUnq
      else if LowerKey = 'reloadbutton' then Settings.ReloadButton := ValUnq
      else if LowerKey = 'timingsbutton' then Settings.TimingsButton := ValUnq
      else if LowerKey = 'fpslimit' then Settings.FpsLimit := StrToIntDef(ValUnq, 0)
      else if LowerKey = 'fpslimitmethod' then Settings.FpsLimitMethod := LowerCase(ValUnq)
      else if LowerKey = 'maxframelatency' then Settings.MaxFrameLatency := StrToIntDef(ValUnq, 0)
      else if LowerKey = 'upscale' then Settings.Upscale := LowerCase(ValUnq)
      else if LowerKey = 'renderscale' then Settings.RenderScale := StrToFloatDef(ValUnq, 0.75, FS)
      else if LowerKey = 'renderresolution' then Settings.RenderResolution := ValUnq
      else if LowerKey = 'outputresolution' then Settings.OutputResolution := ValUnq
      else if LowerKey = 'performancetarget' then Settings.PerformanceTarget := StrToIntDef(ValUnq, 0)
      else if LowerKey = 'performancekeep' then Settings.PerformanceKeep := ValUnq
      else if LowerKey = 'upscalesharpness' then Settings.UpscaleSharpness := StrToFloatDef(ValUnq, 0.8, FS)
      else if LowerKey = 'framegeneration' then Settings.FrameGeneration := LowerCase(ValUnq)
      else if LowerKey = 'framegenerationmax' then Settings.FrameGenerationMax := StrToIntDef(ValUnq, 4)
      else if LowerKey = 'refreshrate' then Settings.RefreshRate := StrToIntDef(ValUnq, 0)
      else if LowerKey = 'bfi' then Settings.BfiEnabled := VkPostParseBool(ValUnq, False)
      else if LowerKey = 'bfiframes' then Settings.BfiFrames := StrToIntDef(ValUnq, 1)
      else if LowerKey = 'crtbeam' then Settings.CrtBeamEnabled := VkPostParseBool(ValUnq, False)
      else if LowerKey = 'crtbeamframes' then Settings.CrtBeamFrames := StrToIntDef(ValUnq, 2)
      else if LowerKey = 'crtbeamgamma' then Settings.CrtBeamGamma := StrToFloatDef(ValUnq, 2.2, FS)
      else if LowerKey = 'osd' then Settings.OsdEnabled := VkPostParseBool(ValUnq, True)
      else if LowerKey = 'osdduration' then Settings.OsdDuration := StrToFloatDef(ValUnq, 2.5, FS)
      else if LowerKey = 'osdposition' then Settings.OsdPosition := LowerCase(ValUnq)
      else if LowerKey = 'osdscale' then Settings.OsdScale := StrToIntDef(ValUnq, 0)
      else if LowerKey = 'osdonlaunch' then Settings.OsdOnLaunch := VkPostParseBool(ValUnq, False)
      else if LowerKey = 'showtimings' then Settings.ShowTimings := VkPostParseBool(ValUnq, False)
      else if LowerKey = 'timingskey' then Settings.TimingsKey := ValUnq
      else if LowerKey = 'language' then Settings.Language := LowerCase(ValUnq)
      else if LowerKey = 'remotecontrol' then Settings.RemoteControl := VkPostParseBool(ValUnq, True)
      else if LowerKey = 'shadercache' then Settings.ShaderCache := VkPostParseBool(ValUnq, True)
      else if LowerKey = 'crashguard' then Settings.CrashGuard := VkPostParseBool(ValUnq, True)
      else if LowerKey = 'menublocksgame' then Settings.MenuBlocksGame := VkPostParseBool(ValUnq, True)
      else if LowerKey = 'huddetect' then Settings.HudDetect := VkPostParseBool(ValUnq, True)
      else if LowerKey = 'hudsensitivity' then Settings.HudSensitivity := StrToFloatDef(ValUnq, 0.5, FS)
      else if LowerKey = 'hudshow' then Settings.HudShow := VkPostParseBool(ValUnq, False)
      else if LowerKey = 'hudareas' then Settings.HudAreas := ValUnq
      else if LowerKey = 'hudexceptareas' then Settings.HudExceptAreas := ValUnq
      else if LowerKey = 'bypassapps' then Settings.BypassApps := ValUnq
      else if LowerKey = 'bypass' then Settings.Bypass := VkPostParseBool(ValUnq, False)
      else if LowerKey = 'desktopeffects' then Settings.DesktopEffects := ValUnq
      else if LowerKey = 'hdrscreenpeak' then Settings.HdrScreenPeak := StrToIntDef(ValUnq, 1000)
      else if LowerKey = 'hdrscreenpaperwhite' then Settings.HdrScreenPaperWhite := StrToIntDef(ValUnq, 200)
      else if LowerKey = 'screenprofile' then Settings.ScreenProfile := ValUnq
      else if LowerKey = 'screenprofilecurves' then Settings.ScreenProfileCurves := VkPostParseBool(ValUnq, True)
      else if LowerKey = 'depthcapture' then Settings.DepthCapture := VkPostParseBool(ValUnq, False)
      else if LowerKey = 'depthcapturelive' then Settings.DepthCaptureLive := VkPostParseBool(ValUnq, True)
      else if LowerKey = 'depthbeforeclear' then Settings.DepthBeforeClear := VkPostParseBool(ValUnq, True)
      else if LowerKey = 'depthinputisupsidedown' then Settings.DepthInputIsUpsideDown := VkPostParseBool(ValUnq, False)
      else if LowerKey = 'depthinputisreverse' then Settings.DepthInputIsReverse := VkPostParseBool(ValUnq, False)
      else if LowerKey = 'depthinputislogarithmic' then Settings.DepthInputIsLogarithmic := VkPostParseBool(ValUnq, False)
      else if LowerKey = 'depthmultiplier' then Settings.DepthMultiplier := StrToFloatDef(ValUnq, 1.0, FS)
      else if LowerKey = 'depthlinearizationfarplane' then Settings.DepthLinearizationFarPlane := StrToFloatDef(ValUnq, 1000.0, FS)
      else if LowerKey = 'cassharpness' then Settings.CasSharpness := StrToFloatDef(ValUnq, 0.5, FS)
      else if LowerKey = 'casantihalo' then Settings.CasAntiHalo := StrToFloatDef(ValUnq, 0.0, FS)
      else if LowerKey = 'caslumaonly' then Settings.CasLumaOnly := VkPostParseBool(ValUnq, False)
      else if LowerKey = 'casdenoise' then Settings.CasDenoise := StrToFloatDef(ValUnq, 0.0, FS)
      else if LowerKey = 'rcassharpness' then Settings.RcasSharpness := StrToFloatDef(ValUnq, 0.8, FS)
      else if LowerKey = 'rcasdenoise' then Settings.RcasDenoise := VkPostParseBool(ValUnq, False)
      else if LowerKey = 'nissharpness' then Settings.NisSharpness := StrToFloatDef(ValUnq, 0.5, FS)
      else if LowerKey = 'dlssharpness' then Settings.DlsSharpness := StrToFloatDef(ValUnq, 0.5, FS)
      else if LowerKey = 'dlsdenoise' then Settings.DlsDenoise := StrToFloatDef(ValUnq, 0.20, FS)
      else if LowerKey = 'fxaaqualitysubpix' then Settings.FxaaQualitySubpix := StrToFloatDef(ValUnq, 0.75, FS)
      else if LowerKey = 'fxaaqualityedgethreshold' then Settings.FxaaQualityEdgeThreshold := StrToFloatDef(ValUnq, 0.063, FS)
      else if LowerKey = 'fxaaqualityedgethresholdmin' then Settings.FxaaQualityEdgeThresholdMin := StrToFloatDef(ValUnq, 0.0, FS)
      else if LowerKey = 'smaaedgedetection' then Settings.SmaaEdgeDetection := LowerCase(ValUnq)
      else if LowerKey = 'smaathreshold' then Settings.SmaaThreshold := StrToFloatDef(ValUnq, 0.01, FS)
      else if LowerKey = 'smaadepththreshold' then Settings.SmaaDepthThreshold := StrToFloatDef(ValUnq, 0.01, FS)
      else if LowerKey = 'smaamaxsearchsteps' then Settings.SmaaMaxSearchSteps := StrToIntDef(ValUnq, 112)
      else if LowerKey = 'smaamaxsearchstepsdiag' then Settings.SmaaMaxSearchStepsDiag := StrToIntDef(ValUnq, 20)
      else if LowerKey = 'smaacornerrounding' then Settings.SmaaCornerRounding := StrToIntDef(ValUnq, 25)
      else if LowerKey = 'cmaa2quality' then Settings.Cmaa2Quality := LowerCase(ValUnq)
      else if LowerKey = 'cmaa2extrasharpness' then Settings.Cmaa2ExtraSharpness := VkPostParseBool(ValUnq, False)
      else if LowerKey = 'taablend' then Settings.TaaBlend := StrToFloatDef(ValUnq, 0.85, FS)
      else if LowerKey = 'taamotionestimation' then Settings.TaaMotionEstimation := VkPostParseBool(ValUnq, True)
      else if LowerKey = 'taasharpen' then Settings.TaaSharpen := StrToFloatDef(ValUnq, 0.25, FS)
      else if LowerKey = 'debandthreshold' then Settings.DebandThreshold := StrToFloatDef(ValUnq, 2.0, FS)
      else if LowerKey = 'debandweber' then Settings.DebandWeber := StrToFloatDef(ValUnq, 0.05, FS)
      else if LowerKey = 'debandavgdiff' then Settings.DebandAvgdiff := StrToFloatDef(ValUnq, 3.4, FS)
      else if LowerKey = 'debandmaxdiff' then Settings.DebandMaxdiff := StrToFloatDef(ValUnq, 6.8, FS)
      else if LowerKey = 'debandmiddiff' then Settings.DebandMiddiff := StrToFloatDef(ValUnq, 3.3, FS)
      else if LowerKey = 'debandrange' then Settings.DebandRange := StrToFloatDef(ValUnq, 16.0, FS)
      else if LowerKey = 'debanditerations' then Settings.DebandIterations := StrToIntDef(ValUnq, 4)
      else if LowerKey = 'colorbrightness' then Settings.ColorBrightness := StrToFloatDef(ValUnq, 0.0, FS)
      else if LowerKey = 'colorcontrast' then Settings.ColorContrast := StrToFloatDef(ValUnq, 1.0, FS)
      else if LowerKey = 'colorgamma' then Settings.ColorGamma := StrToFloatDef(ValUnq, 1.0, FS)
      else if LowerKey = 'colorsaturation' then Settings.ColorSaturation := StrToFloatDef(ValUnq, 1.0, FS)
      else if LowerKey = 'colorvibrance' then Settings.ColorVibrance := StrToFloatDef(ValUnq, 0.0, FS)
      else if LowerKey = 'colortemperature' then Settings.ColorTemperature := StrToFloatDef(ValUnq, 0.0, FS)
      else if LowerKey = 'colortint' then Settings.ColorTint := StrToFloatDef(ValUnq, 0.0, FS)
      else if LowerKey = 'colorblindtype' then Settings.ColorblindType := LowerCase(ValUnq)
      else if LowerKey = 'colorblindmode' then Settings.ColorblindMode := LowerCase(ValUnq)
      else if LowerKey = 'colorblindstrength' then Settings.ColorblindStrength := StrToFloatDef(ValUnq, 1.0, FS)
      else if LowerKey = 'autohdrpeakbrightness' then Settings.AutoHdrPeakBrightness := StrToIntDef(ValUnq, 1000)
      else if LowerKey = 'autohdrpaperwhite' then Settings.AutoHdrPaperWhite := StrToIntDef(ValUnq, 200)
      else if LowerKey = 'autohdrhighlights' then Settings.AutoHdrHighlights := StrToFloatDef(ValUnq, 2.75, FS)
      else if LowerKey = 'autohdrgamma' then Settings.AutoHdrGamma := StrToFloatDef(ValUnq, 2.2, FS)
      else if LowerKey = 'autohdrformat' then Settings.AutoHdrFormat := LowerCase(ValUnq)
      else if LowerKey = 'hdrpeakbrightness' then Settings.HdrPeakBrightness := StrToIntDef(ValUnq, 1000)
      else if LowerKey = 'hdrgamepeak' then Settings.HdrGamePeak := StrToIntDef(ValUnq, 10000)
      else if LowerKey = 'hdrblacklevel' then Settings.HdrBlackLevel := StrToFloatDef(ValUnq, 0.0, FS)
      else if LowerKey = 'hdrsaturation' then Settings.HdrSaturation := StrToFloatDef(ValUnq, 1.0, FS)
      else if LowerKey = 'hdrbrightness' then Settings.HdrBrightness := StrToFloatDef(ValUnq, 1.0, FS)
      else if LowerKey = 'grainintensity' then Settings.GrainIntensity := StrToFloatDef(ValUnq, 0.25, FS)
      else if LowerKey = 'grainsize' then Settings.GrainSize := StrToFloatDef(ValUnq, 1.5, FS)
      else if LowerKey = 'graincolored' then Settings.GrainColored := VkPostParseBool(ValUnq, False)
      else if LowerKey = 'vignettestrength' then Settings.VignetteStrength := StrToFloatDef(ValUnq, 0.4, FS)
      else if LowerKey = 'vignetteradius' then Settings.VignetteRadius := StrToFloatDef(ValUnq, 0.6, FS)
      else if LowerKey = 'vignettesoftness' then Settings.VignetteSoftness := StrToFloatDef(ValUnq, 0.6, FS)
      else if LowerKey = 'lutfile' then Settings.LutFile := ValUnq
      else if LowerKey = 'lutinterpolation' then Settings.LutInterpolation := LowerCase(ValUnq)
      else if LowerKey = 'lutdither' then Settings.LutDither := VkPostParseBool(ValUnq, True)
      else if LowerKey = 'lutstrength' then Settings.LutStrength := StrToFloatDef(ValUnq, 1.0, FS)
      else if LowerKey = 'reshadeincludepath' then Settings.ReshadeIncludePath := ValUnq
      else if LowerKey = 'reshadetexturepath' then Settings.ReshadeTexturePath := ValUnq
      else if LowerKey = 'reshadedefines' then Settings.ReshadeDefines := ValUnq
      else if LowerKey = 'retroarchshaderpath' then Settings.RetroarchShaderPath := ValUnq
      else if LowerKey = 'retroarchlibrary' then Settings.RetroarchLibrary := ValUnq
      else
      begin
        // Distinguish .fx shaders / .ini ReShade presets / .slangp RetroArch presets from uniform overrides
        if EndsText('.fx', ValUnq) or EndsText('.ini', ValUnq) or EndsText('.slangp', ValUnq) then
        begin
          if Assigned(Settings.ReshadeEffects) then
            Settings.ReshadeEffects.Add(Key + ' = ' + ValUnq);
        end
        else if Assigned(Settings.ReshadeUniforms) then
          Settings.ReshadeUniforms.Add(Key + ' = ' + ValUnq);
      end;
    end;
    Result := True;
  finally
    EffectsList.Free;
    Lines.Free;
  end;
end;

function ParseReshadeFxUniformsFromText(const ASource: string): TVkPostFxUniformArray;
var
  Len, P, BlockEnd, SemiPos, EqPos, ParenL, ParenR, i, k: Integer;
  TypeTok, KeyTok, MetaBlock, DefExpr, Line, TrimL, AnnotKey, AnnotVal: string;
  Ch: Char;
  FS: TFormatSettings;
  U: TVkPostFxUniform;
  HasSource, IsCombo: Boolean;
  UiType: string;
  RawItems: string;
  ItemsList, VecParts: TStringList;

  procedure SkipWhitespaceAndComments;
  begin
    while P <= Len do
    begin
      if ASource[P] in [' ', #9, #10, #13] then
        Inc(P)
      else if (P < Len) and (ASource[P] = '/') and (ASource[P + 1] = '/') then
      begin
        while (P <= Len) and (ASource[P] <> #10) do Inc(P);
      end
      else if (P < Len) and (ASource[P] = '/') and (ASource[P + 1] = '*') then
      begin
        Inc(P, 2);
        while (P < Len) and not ((ASource[P] = '*') and (ASource[P + 1] = '/')) do Inc(P);
        if P < Len then Inc(P, 2);
      end
      else
        Break;
    end;
  end;

  function ReadIdent: string;
  var
    StartP: Integer;
  begin
    SkipWhitespaceAndComments;
    StartP := P;
    while (P <= Len) and (ASource[P] in ['A'..'Z', 'a'..'z', '0'..'9', '_']) do
      Inc(P);
    Result := Copy(ASource, StartP, P - StartP);
  end;

  function StripFloatSuffix(const S: string): string;
  begin
    Result := Trim(S);
    if (Length(Result) > 1) and (Result[Length(Result)] in ['f', 'F']) then
      Delete(Result, Length(Result), 1);
  end;

  procedure AppendUniform(const AItem: TVkPostFxUniform);
  var
    N: Integer;
  begin
    N := Length(Result);
    SetLength(Result, N + 1);
    Result[N] := AItem;
  end;

  function ParseQuotedString(const S: string): string;
  var
    Q1, Q2: Integer;
  begin
    Result := Trim(S);
    Q1 := Pos('"', Result);
    if Q1 > 0 then
    begin
      Q2 := Length(Result);
      while (Q2 > Q1) and (Result[Q2] <> '"') do Dec(Q2);
      if Q2 > Q1 then
        Result := Copy(Result, Q1 + 1, Q2 - Q1 - 1);
    end;
  end;

begin
  SetLength(Result, 0);
  Len := Length(ASource);
  if Len = 0 then Exit;

  FS := DefaultFormatSettings;
  FS.DecimalSeparator := '.';

  P := 1;
  while P <= Len do
  begin
    SkipWhitespaceAndComments;
    if P > Len then Break;

    Ch := ASource[P];
    if not (Ch in ['A'..'Z', 'a'..'z', '_']) then
    begin
      Inc(P);
      Continue;
    end;

    TypeTok := ReadIdent;
    if TypeTok <> 'uniform' then Continue;

    TypeTok := LowerCase(ReadIdent);
    if (TypeTok <> 'float') and (TypeTok <> 'int') and (TypeTok <> 'bool') and
       (TypeTok <> 'float2') and (TypeTok <> 'float3') then
      Continue;

    KeyTok := ReadIdent;
    if KeyTok = '' then Continue;

    SkipWhitespaceAndComments;
    MetaBlock := '';
    if (P <= Len) and (ASource[P] = '<') then
    begin
      Inc(P);
      BlockEnd := P;
      while (BlockEnd <= Len) and (ASource[BlockEnd] <> '>') do
        Inc(BlockEnd);
      if BlockEnd <= Len then
      begin
        MetaBlock := Copy(ASource, P, BlockEnd - P);
        P := BlockEnd + 1;
      end;
    end;

    SkipWhitespaceAndComments;
    DefExpr := '';
    if (P <= Len) and (ASource[P] = '=') then
    begin
      Inc(P);
      SemiPos := P;
      while (SemiPos <= Len) and (ASource[SemiPos] <> ';') do
        Inc(SemiPos);
      DefExpr := Trim(Copy(ASource, P, SemiPos - P));
      if SemiPos <= Len then P := SemiPos + 1;
    end;

    // Initialize default uniform record
    U := Default(TVkPostFxUniform);
    U.Key := KeyTok;
    U.ULabel := KeyTok;
    U.MinVal := 0.0;
    U.MaxVal := 1.0;
    U.StepVal := 0.01;
    HasSource := False;
    IsCombo := False;
    UiType := '';
    RawItems := '';

    // Parse annotation lines inside < ... >
    if MetaBlock <> '' then
    begin
      ItemsList := TStringList.Create;
      try
        ItemsList.Delimiter := ';';
        ItemsList.StrictDelimiter := True;
        ItemsList.DelimitedText := MetaBlock;
        for i := 0 to ItemsList.Count - 1 do
        begin
          Line := Trim(ItemsList[i]);
          if Line = '' then Continue;
          EqPos := Pos('=', Line);
          if EqPos = 0 then Continue;
          AnnotKey := LowerCase(Trim(Copy(Line, 1, EqPos - 1)));
          AnnotVal := Trim(Copy(Line, EqPos + 1, MaxInt));
          if AnnotKey = 'source' then
            HasSource := True
          else if AnnotKey = 'ui_label' then
            U.ULabel := ParseQuotedString(AnnotVal)
          else if AnnotKey = 'ui_tooltip' then
            U.Tooltip := ParseQuotedString(AnnotVal)
          else if AnnotKey = 'ui_category' then
            U.Category := ParseQuotedString(AnnotVal)
          else if AnnotKey = 'ui_type' then
            UiType := LowerCase(ParseQuotedString(AnnotVal))
          else if AnnotKey = 'ui_min' then
            U.MinVal := StrToFloatDef(StripFloatSuffix(AnnotVal), U.MinVal, FS)
          else if AnnotKey = 'ui_max' then
            U.MaxVal := StrToFloatDef(StripFloatSuffix(AnnotVal), U.MaxVal, FS)
          else if AnnotKey = 'ui_step' then
            U.StepVal := StrToFloatDef(StripFloatSuffix(AnnotVal), U.StepVal, FS)
          else if AnnotKey = 'ui_items' then
            RawItems := ParseQuotedString(AnnotVal);
        end;
      finally
        ItemsList.Free;
      end;
    end;

    // Skip engine-driven uniforms (frametime, framecount, pingpong, etc.)
    if HasSource then Continue;

    // Parse combo items separated by literal "\0"
    if RawItems <> '' then
    begin
      TrimL := StringReplace(RawItems, '\0', #1, [rfReplaceAll]);
      ItemsList := TStringList.Create;
      try
        ItemsList.Delimiter := #1;
        ItemsList.StrictDelimiter := True;
        ItemsList.DelimitedText := TrimL;
        for i := 0 to ItemsList.Count - 1 do
        begin
          Line := Trim(ItemsList[i]);
          if Line <> '' then
          begin
            k := Length(U.ComboItems);
            SetLength(U.ComboItems, k + 1);
            U.ComboItems[k] := Line;
          end;
        end;
      finally
        ItemsList.Free;
      end;
      if Length(U.ComboItems) > 0 then
        IsCombo := True;
    end;

    if (UiType = 'combo') and (Length(U.ComboItems) > 0) then
      IsCombo := True;

    if TypeTok = 'bool' then
    begin
      U.Kind := ufkBool;
      U.DefaultBool := SameText(Trim(DefExpr), 'true') or (Trim(DefExpr) = '1');
    end
    else if (TypeTok = 'int') and IsCombo then
    begin
      U.Kind := ufkCombo;
      U.DefaultInt := StrToIntDef(Trim(DefExpr), 0);
    end
    else if TypeTok = 'int' then
    begin
      U.Kind := ufkInt;
      U.DefaultInt := StrToIntDef(Trim(DefExpr), 0);
      if U.StepVal < 1.0 then U.StepVal := 1.0;
    end
    else if (TypeTok = 'float2') or (TypeTok = 'float3') then
    begin
      if TypeTok = 'float2' then U.Kind := ufkFloat2 else U.Kind := ufkFloat3;
      U.DefaultVec[0] := 1.0;
      U.DefaultVec[1] := 1.0;
      U.DefaultVec[2] := 1.0;
      ParenL := Pos('(', DefExpr);
      ParenR := Pos(')', DefExpr);
      if (ParenL > 0) and (ParenR > ParenL) then
      begin
        VecParts := TStringList.Create;
        try
          VecParts.Delimiter := ',';
          VecParts.StrictDelimiter := True;
          VecParts.DelimitedText := Copy(DefExpr, ParenL + 1, ParenR - ParenL - 1);
          for i := 0 to VecParts.Count - 1 do
          begin
            if i > 2 then Break;
            U.DefaultVec[i] := StrToFloatDef(StripFloatSuffix(VecParts[i]), U.DefaultVec[i], FS);
          end;
        finally
          VecParts.Free;
        end;
      end;
    end
    else
    begin
      U.Kind := ufkFloat;
      U.DefaultFloat := StrToFloatDef(StripFloatSuffix(DefExpr), U.MinVal, FS);
    end;

    if U.ULabel = '' then U.ULabel := U.Key;
    AppendUniform(U);
  end;
end;

function ParseReshadeFxUniforms(const AFxPath: string): TVkPostFxUniformArray;
var
  SL: TStringList;
begin
  SetLength(Result, 0);
  if (AFxPath = '') or (not FileExists(AFxPath)) then Exit;
  SL := TStringList.Create;
  try
    try
      SL.LoadFromFile(AFxPath);
      Result := ParseReshadeFxUniformsFromText(SL.Text);
    except
      SetLength(Result, 0);
    end;
  finally
    SL.Free;
  end;
end;

function ParseReshadeFxTechniquesFromText(const ASource: string): TStringArray;
var
  Len, P, AnnotStart, AnnotEnd, Depth, i, N: Integer;
  Ident, AnnotText, LowerAnnot, NormAnnot: string;
  Ch: Char;
  Found: Boolean;

  function IsIdentStart(C: Char): Boolean;
  begin
    Result := C in ['A'..'Z', 'a'..'z', '_'];
  end;

  function IsIdentChar(C: Char): Boolean;
  begin
    Result := C in ['A'..'Z', 'a'..'z', '0'..'9', '_'];
  end;

  procedure SkipWsAndComments;
  begin
    while P <= Len do
    begin
      if ASource[P] in [' ', #9, #10, #13] then
        Inc(P)
      else if (P < Len) and (ASource[P] = '/') and (ASource[P + 1] = '/') then
      begin
        while (P <= Len) and (ASource[P] <> #10) do Inc(P);
      end
      else if (P < Len) and (ASource[P] = '/') and (ASource[P + 1] = '*') then
      begin
        Inc(P, 2);
        while (P < Len) and not ((ASource[P] = '*') and (ASource[P + 1] = '/')) do Inc(P);
        if P < Len then Inc(P, 2);
      end
      else
        Break;
    end;
  end;

  function ReadIdent: string;
  var
    S: Integer;
  begin
    S := P;
    while (P <= Len) and IsIdentChar(ASource[P]) do Inc(P);
    Result := Copy(ASource, S, P - S);
  end;

  function IsHiddenAnnotation(const AAnnot: string): Boolean;
  var
    HPos: Integer;
    Rest: string;
  begin
    Result := False;
    LowerAnnot := LowerCase(AAnnot);
    // Normalize whitespace around '='
    NormAnnot := StringReplace(LowerAnnot, ' ', '', [rfReplaceAll]);
    NormAnnot := StringReplace(NormAnnot, #9, '', [rfReplaceAll]);
    NormAnnot := StringReplace(NormAnnot, #10, '', [rfReplaceAll]);
    NormAnnot := StringReplace(NormAnnot, #13, '', [rfReplaceAll]);
    HPos := Pos('hidden=', NormAnnot);
    while HPos > 0 do
    begin
      if (HPos = 1) or not IsIdentChar(NormAnnot[HPos - 1]) then
      begin
        Rest := Copy(NormAnnot, HPos + 7, 5);
        if StartsText('true', Rest) then
          Exit(True);
      end;
      HPos := PosEx('hidden=', NormAnnot, HPos + 7);
    end;
  end;

begin
  SetLength(Result, 0);
  Len := Length(ASource);
  P := 1;
  while P <= Len do
  begin
    SkipWsAndComments;
    if P > Len then Break;
    Ch := ASource[P];
    if Ch = '"' then
    begin
      Inc(P);
      while (P <= Len) and (ASource[P] <> '"') do
      begin
        if ASource[P] = '\' then Inc(P);
        Inc(P);
      end;
      if P <= Len then Inc(P);
      Continue;
    end;
    if IsIdentStart(Ch) then
    begin
      Ident := ReadIdent;
      if SameText(Ident, 'technique') then
      begin
        SkipWsAndComments;
        if (P <= Len) and IsIdentStart(ASource[P]) then
        begin
          Ident := ReadIdent;
          SkipWsAndComments;
          AnnotText := '';
          if (P <= Len) and (ASource[P] = '<') then
          begin
            AnnotStart := P + 1;
            Depth := 1;
            Inc(P);
            while (P <= Len) and (Depth > 0) do
            begin
              if ASource[P] = '"' then
              begin
                Inc(P);
                while (P <= Len) and (ASource[P] <> '"') do
                begin
                  if ASource[P] = '\' then Inc(P);
                  Inc(P);
                end;
              end
              else if ASource[P] = '<' then Inc(Depth)
              else if ASource[P] = '>' then Dec(Depth);
              Inc(P);
            end;
            AnnotEnd := P - 2;
            if AnnotEnd >= AnnotStart then
              AnnotText := Copy(ASource, AnnotStart, AnnotEnd - AnnotStart + 1);
          end;
          if not IsHiddenAnnotation(AnnotText) then
          begin
            Found := False;
            for i := 0 to High(Result) do
              if SameText(Result[i], Ident) then
              begin
                Found := True;
                Break;
              end;
            if not Found then
            begin
              N := Length(Result);
              SetLength(Result, N + 1);
              Result[N] := Ident;
            end;
          end;
        end;
      end;
      Continue;
    end;
    Inc(P);
  end;
end;

function ParseReshadeFxTechniques(const AFxPath: string): TStringArray;
var
  SL: TStringList;
begin
  SetLength(Result, 0);
  if (AFxPath = '') or (not FileExists(AFxPath)) then Exit;
  SL := TStringList.Create;
  try
    try
      SL.LoadFromFile(AFxPath);
      Result := ParseReshadeFxTechniquesFromText(SL.Text);
    except
      SetLength(Result, 0);
    end;
  finally
    SL.Free;
  end;
end;

function BuildSubdirSearchPath(const ARootDir: string): string;
var
  RootClean: string;
  Dirs: TStringList;

  procedure CollectSubdirs(const ADir: string);
  var
    SR: TSearchRec;
    SubPath: string;
  begin
    if FindFirst(IncludeTrailingPathDelimiter(ADir) + '*', faDirectory, SR) = 0 then
    try
      repeat
        if ((SR.Attr and faDirectory) <> 0) and (SR.Name <> '.') and (SR.Name <> '..') and
           ((Length(SR.Name) = 0) or (SR.Name[1] <> '.')) then
        begin
          SubPath := IncludeTrailingPathDelimiter(ADir) + SR.Name;
          Dirs.Add(SubPath);
          CollectSubdirs(SubPath);
        end;
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;

var
  i: Integer;
begin
  RootClean := ExcludeTrailingPathDelimiter(Trim(ARootDir));
  if (RootClean = '') or (not DirectoryExists(RootClean)) then
  begin
    Result := RootClean;
    Exit;
  end;
  Dirs := TStringList.Create;
  try
    Dirs.Sorted := True;
    Dirs.Duplicates := dupIgnore;
    CollectSubdirs(RootClean);
    Result := RootClean;
    for i := 0 to Dirs.Count - 1 do
      Result := Result + ':' + Dirs[i];
  finally
    Dirs.Free;
  end;
end;

function SaveVkBasaltConfig(const Settings: TVkBasaltSettings; out ErrMsg: string): Boolean;
var
  RepoDir, RelPath, EffectName, EffectKey, FullPath, EffectsLine: string;
  TexPath, IncPath: string;
  Lines: TStringList;
  Sharp: Double;
  FxaaQuality: Double;
  SmaaCorner: Double;
  DlsSharp: Double;
  FS: TFormatSettings;
  i, j: Integer;
  Ini: TIniFile;
  FGModFilePath: string;
begin
  Result := False;
  ErrMsg := '';

  if Settings.BasaltFolder = '' then
  begin
    ErrMsg := 'vkBasalt directory not found';
    Exit;
  end;

  RepoDir := IncludeTrailingPathDelimiter(Settings.BasaltFolder) + 'reshade-shaders';
  if (not DirectoryExists(RepoDir)) and DirectoryExists(TConfigManager.GetSharedReShadeShadersDir) then
    RepoDir := TConfigManager.GetSharedReShadeShadersDir;
  Lines := TStringList.Create;
  try
    Lines.Add('################### File Generated by Goverlay ' + Settings.Version + ' ' + Settings.Channel + ' ###################');
    Lines.Add('toggleKey = ' + Settings.ToggleKey);
    Lines.Add('enableOnLaunch = True');
    Lines.Add('');
    
    // --- create effects list ---
    EffectsLine := '';
    if Assigned(Settings.PipelineEffects) and (Settings.PipelineEffects.Count > 0) then
    begin
      for i := 0 to Settings.PipelineEffects.Count - 1 do
      begin
        EffectName := Settings.PipelineEffects[i];
        if EffectName = '' then Continue;
        if EffectsLine <> '' then
          EffectsLine := EffectsLine + ':';
        EffectsLine := EffectsLine + EffectName;
      end;
    end
    else
    begin
      // 1) CAS (if active)
      if Settings.CasPosition >= 1 then
        EffectsLine := EffectsLine + 'cas';
      // 2) FXAA (if active)
      if Settings.FxaaPosition >= 1 then
      begin
        if EffectsLine <> '' then
          EffectsLine := EffectsLine + ':';
        EffectsLine := EffectsLine + 'fxaa';
      end;
      // 3) SMAA (if active)
      if Settings.SmaaPosition >= 1 then
      begin
        if EffectsLine <> '' then
          EffectsLine := EffectsLine + ':';
        EffectsLine := EffectsLine + 'smaa';
      end;
      // 4) DLS (if active)
      if Settings.DlsPosition >= 1 then
      begin
        if EffectsLine <> '' then
          EffectsLine := EffectsLine + ':';
        EffectsLine := EffectsLine + 'dls';
      end;
      // 5) LUT (if active)
      if (Trim(Settings.LutFile) <> '') and (Settings.LutEnabled or (Settings.PipelineEffects = nil)) then
      begin
        if EffectsLine <> '' then
          EffectsLine := EffectsLine + ':';
        EffectsLine := EffectsLine + 'lut';
      end;
      // 6) reshade effects on the list
      if Assigned(Settings.ReshadeEffects) then
      begin
        for i := 0 to Settings.ReshadeEffects.Count - 1 do
        begin
          RelPath := Settings.ReshadeEffects[i];
          EffectName := ChangeFileExt(ExtractFileName(RelPath), '');
          if IsVkBasaltBuiltInEffect(EffectName) then
            Continue;
          if EffectsLine <> '' then
            EffectsLine := EffectsLine + ':';
          EffectsLine := EffectsLine + EffectName;
        end;
      end;
    end;
    if EffectsLine <> '' then
      Lines.Add('effects = ' + EffectsLine);
    Lines.Add('');
    
    // --- CAS adjustment if active ---
    if Settings.CasPosition >= 1 then
    begin
      Sharp := Settings.CasPosition / 10.0;
      FS := DefaultFormatSettings;
      FS.DecimalSeparator := '.';
      Lines.Add('casSharpness = ' + FloatToStrF(Sharp, ffFixed, 3, 1, FS));
    end;
    // --- FXAA adjustment if active ---
    if Settings.FxaaPosition >= 1 then
    begin
      FxaaQuality := Settings.FxaaPosition / 10.0;
      FS := DefaultFormatSettings;
      FS.DecimalSeparator := '.';
      Lines.Add('fxaaQualitySubpix = ' + FloatToStrF(FxaaQuality, ffFixed, 3, 1, FS));
    end;
    // --- SMAA adjustment if active ---
    if Settings.SmaaPosition >= 1 then
    begin
      FS := DefaultFormatSettings;
      FS.DecimalSeparator := '.';
      SmaaCorner := 25.0 * (Settings.SmaaPosition - 1) / 9.0;
      Lines.Add('smaaCornerRounding = ' + FloatToStrF(SmaaCorner, ffFixed, 3, 1, FS));
      Lines.Add('smaaThreshold = ' + FloatToStrF(0.1 - 0.05 * (Settings.SmaaPosition - 1) / 9.0, ffFixed, 3, 2, FS));
      Lines.Add('smaaMaxSearchSteps = ' + IntToStr(Round(16 + 16 * (Settings.SmaaPosition - 1) / 9.0)));
      Lines.Add('smaaMaxSearchStepsDiag = ' + IntToStr(Round(8 + 8 * (Settings.SmaaPosition - 1) / 9.0)));
    end;
    // --- DLS adjustment if active ---
    if Settings.DlsPosition >= 1 then
    begin
      DlsSharp := (Settings.DlsPosition - 1) / 9.0;
      FS := DefaultFormatSettings;
      FS.DecimalSeparator := '.';
      Lines.Add('dlsSharpness = ' + FloatToStrF(DlsSharp, ffFixed, 3, 1, FS));
    end;
    // --- LUT file configuration ---
    if Trim(Settings.LutFile) <> '' then
    begin
      Lines.Add('lutFile = "' + Trim(Settings.LutFile) + '"');
    end;
    // --- Map reshade effects ---
    if Assigned(Settings.PipelineEffects) and (Settings.PipelineEffects.Count > 0) then
    begin
      for i := 0 to Settings.PipelineEffects.Count - 1 do
      begin
        EffectName := Settings.PipelineEffects[i];
        if IsVkBasaltBuiltInEffect(EffectName) then
          Continue;
        RelPath := '';
        if Assigned(Settings.ReshadeEffects) then
        begin
          for j := 0 to Settings.ReshadeEffects.Count - 1 do
          begin
            if SameText(ChangeFileExt(ExtractFileName(Settings.ReshadeEffects[j]), ''), EffectName) then
            begin
              RelPath := Settings.ReshadeEffects[j];
              Break;
            end;
          end;
        end;
        if RelPath = '' then
          RelPath := EffectName + '.fx';
        EffectKey := EffectName;
        FullPath := IncludeTrailingPathDelimiter(RepoDir) + RelPath;
        Lines.Add(EffectKey + ' = ' + FullPath);
      end;
    end
    else if Assigned(Settings.ReshadeEffects) then
    begin
      for i := 0 to Settings.ReshadeEffects.Count - 1 do
      begin
        RelPath := Settings.ReshadeEffects[i];
        EffectName := ChangeFileExt(ExtractFileName(RelPath), '');
        if IsVkBasaltBuiltInEffect(EffectName) then
          Continue;
        EffectKey := EffectName;
        FullPath := IncludeTrailingPathDelimiter(RepoDir) + RelPath;
        Lines.Add(EffectKey + ' = ' + FullPath);
      end;
    end;
    Lines.Add('');
    TexPath := BuildSubdirSearchPath(IncludeTrailingPathDelimiter(RepoDir) + 'Textures');
    IncPath := BuildSubdirSearchPath(IncludeTrailingPathDelimiter(RepoDir) + 'Shaders');
    Lines.Add('reshadeTexturePath = ' + TexPath);
    Lines.Add('reshadeIncludePath = ' + IncPath);
    
    // --- Save ---
    if not DirectoryExists(ExtractFileDir(Settings.BasaltCfgFile)) then
      ForceDirectories(ExtractFileDir(Settings.BasaltCfgFile));
    if FileExists(Settings.BasaltCfgFile) then
      DeleteFile(Settings.BasaltCfgFile);
    Lines.SaveToFile(Settings.BasaltCfgFile);

    // Update bgmod.conf with GOVERLAY_VKBASALT=1 (if not explicitly disabled)
    FGModFilePath := GetGameConfigDir(Settings.ActiveGameName) + 'bgmod.conf';

    ForceDirectories(ExtractFilePath(FGModFilePath));
    Ini := TIniFile.Create(FGModFilePath);
    try
      if Ini.ReadString('Config', 'GOVERLAY_VKBASALT', '') <> '0' then
        Ini.WriteString('Config', 'GOVERLAY_VKBASALT', '1');
    finally
      Ini.Free;
    end;

    Result := True;
  finally
    Lines.Free;
  end;
end;

function IsVkSumiAtDefaults(const Positions: array of Integer): Boolean;
var
  i: Integer;
begin
  Result := True;
  for i := 0 to 14 do
  begin
    if (i <= High(Positions)) and (Positions[i] <> VKSUMI_DEFAULTS[i]) then
    begin
      Result := False;
      Exit;
    end;
  end;
end;

function SaveVkSumiConfig(const Settings: TVkSumiSettings; out ErrMsg: string): Boolean;
const
  KEYS: array[0..14] of string = (
    'brightness', 'contrast', 'exposure', 'gamma',
    'saturation', 'vibrance', 'hue_deg', 'temperature', 'tint',
    'red_gain', 'green_gain', 'blue_gain',
    'shadows', 'midtones', 'highlights'
  );
var
  Lines: TStringList;
  FS: TFormatSettings;
  Val: Double;
  i: Integer;
  FGModFilePath: string;
  Ini: TIniFile;
  IsCustomized: Boolean;
begin
  Result := False;
  ErrMsg := '';
  
  FS := DefaultFormatSettings;
  FS.DecimalSeparator := '.';

  // Check if any vkSumi slider is customized (different from neutral default)
  IsCustomized := not IsVkSumiAtDefaults(Settings.TrackbarPositions);

  Lines := TStringList.Create;
  try
    Lines.Add('################### File Generated by Goverlay ' + Settings.Version + ' ' + Settings.Channel + ' ###################');
    Lines.Add('# vkSumi color grading');
    Lines.Add('#');
    Lines.Add('# Lives at:');
    Lines.Add('#   ~/.config/vkSumi/vkSumi.conf              global default');
    Lines.Add('#   ~/.config/vkSumi/games/<exe>.conf         per-game overrides (auto-created)');
    Lines.Add('#');
    Lines.Add('# Per-game files merge on top of the global one, only set what you wanna change.');
    Lines.Add('# Save and the layer reloads via inotify, no game restart needed.');
    Lines.Add('#');
    Lines.Add('# 0 = no change for every knob.');
    Lines.Add('# + = more / brighter.');
    Lines.Add('# - = less / darker.');
    Lines.Add('');
    Lines.Add('PER_GAME_CONFIG_CREATION = false');
    Lines.Add('');
    
    Lines.Add('enabled     = ' + LowerCase(BoolToStr(Settings.Enabled, True)));
    if Settings.ToggleKeys <> '' then
      Lines.Add('toggle_keys = ' + Settings.ToggleKeys + '    # in-game hotkey, X11 + XWayland (Wine/Proton)')
    else
      Lines.Add('toggle_keys = Shift_R+F9    # in-game hotkey, X11 + XWayland (Wine/Proton)');
    Lines.Add('');

    if Settings.Compare then
      Lines.Add('compare     = true')
    else
      Lines.Add('compare     = false');

    case Settings.Daltonize of
      1: Lines.Add('daltonize   = protan');
      2: Lines.Add('daltonize   = deutan');
      3: Lines.Add('daltonize   = tritan');
    else
      Lines.Add('daltonize   = off');
    end;
    Lines.Add('');
    
    Lines.Add('# tone');
    for i := 0 to 3 do
    begin
      if i = 2 then // exposure — -3..3
        Val := (Settings.TrackbarPositions[i] - 300) / 100
      else
        Val := (Settings.TrackbarPositions[i] - 100) / 100;
      Lines.Add(KEYS[i] + ' = ' + FormatFloat('0.0', Val, FS));
    end;
    Lines.Add('');
    
    Lines.Add('# color');
    for i := 4 to 8 do
    begin
      if i = 6 then // hue_deg — -180..180
        Val := Settings.TrackbarPositions[i] - 180
      else
        Val := (Settings.TrackbarPositions[i] - 100) / 100;
      Lines.Add(KEYS[i] + ' = ' + FormatFloat('0.0', Val, FS));
    end;
    Lines.Add('');
    
    Lines.Add('# per-channel gain');
    for i := 9 to 11 do
    begin
      Val := (Settings.TrackbarPositions[i] - 100) / 100;
      Lines.Add(KEYS[i] + ' = ' + FormatFloat('0.0', Val, FS));
    end;
    Lines.Add('');
    
    Lines.Add('# log-grading');
    for i := 12 to 14 do
    begin
      Val := (Settings.TrackbarPositions[i] - 100) / 100;
      Lines.Add(KEYS[i] + ' = ' + FormatFloat('0.0', Val, FS));
    end;
    Lines.Add('');

    Lines.Add('# color-vision');
    if Settings.Compare then
      Lines.Add('compare = true')
    else
      Lines.Add('compare = false');
    case Settings.Daltonize of
      1: Lines.Add('daltonize = protan');
      2: Lines.Add('daltonize = deutan');
      3: Lines.Add('daltonize = tritan');
    else
      Lines.Add('daltonize = off');
    end;

    if not DirectoryExists(ExtractFileDir(Settings.SumiCfgFile)) then
      ForceDirectories(ExtractFileDir(Settings.SumiCfgFile));
    if FileExists(Settings.SumiCfgFile) then
      DeleteFile(Settings.SumiCfgFile);
    Lines.SaveToFile(Settings.SumiCfgFile);

    // Update bgmod.conf with GOVERLAY_VKSUMI setting (0 if all defaults, 1 if customized)
    FGModFilePath := GetGameConfigDir(Settings.ActiveGameName) + 'bgmod.conf';

    ForceDirectories(ExtractFilePath(FGModFilePath));
    Ini := TIniFile.Create(FGModFilePath);
    try
      if Settings.Enabled then
        Ini.WriteString('Config', 'GOVERLAY_VKSUMI', '1')
      else
        Ini.WriteString('Config', 'GOVERLAY_VKSUMI', '0');
    finally
      Ini.Free;
    end;

    Result := True;
  finally
    Lines.Free;
  end;
end;

function NormalizeFsrVersionName(const AName: string; AItemIndex: Integer): string;
begin
  Result := Trim(AName);
  if Result = '' then
  begin
    case AItemIndex of
      1: Result := '4.1.1b';
      2: Result := '4.0.2c';
    else
      Result := 'Latest';
    end;
  end
  else if SameText(Result, '4.0.2c (INT8)') or SameText(Result, '4.0.2c INT8') then
    Result := '4.0.2c'
  else if SameText(Result, 'Latest (FP8)') then
    Result := 'Latest';
end;

function IsPinnedSdkFsrVersion(const AVersionName: string): Boolean;
var
  Ver, FsrDir: string;
begin
  Ver := Trim(AVersionName);
  if (Ver = '') or SameText(Ver, 'Latest') or SameText(Ver, 'Latest (FP8)') then
    Exit(False);
  FsrDir := IncludeTrailingPathDelimiter(GetFSR4BasePath) + Ver + PathDelim;
  Result := (not FileExists(FsrDir + 'amdxcffx64.dll')) and
            (not FileExists(FsrDir + 'amdvkffx64.dll'));
end;

function SaveOptiScalerConfigCore(var Settings: TOptiScalerSettings; const EnvGamemodeRun, LaunchCommandSuffix: string; GeneralCheckbox1Checked, ActiveGameIsNonSteam, ActiveGameIsNonSteamLocal: Boolean; out ErrMsg: string; out LaunchCommand: string; ARuntimeProfile: Boolean = False; AToolEnabled: Boolean = True): Boolean;
var
  ResolvedArch: Integer;
  SelectedDllName, DllNameWithoutExt: string;
  OptiScalerIniPath, HelixSrIniPath: string;
  OptiCfg: TConfigFile;
  SelectedShortcutKey, ScaleValue: string;
  ScaleFloat: Double;
  FS: TFormatSettings;
  OverrideNvapiDllValue: string;
  DxgiValue: string;
  LoadAsiPluginsValue: string;
  LogLevelValue: string;
  Fsr4UpdateValue: string;
  PreferredUpscalerValue, FGInputValue, FGOutputValue: string;
  FakeNvapiIniPath: string;
  FakeCfg: TConfigFile;
  ForceReflexValue: string;
  ForceLatencyFlexValue, LatencyFlexModeValue: string;
  EnableTraceLogsValue: string;
  FGModPath, FGModDestPath: string;
  Ini: TIniFile;
  FGModFilePath: string;
  IsStable: Boolean;
  ConfigConf: string;
  VarsPath, CacheVarsPath, TargetFsrVersion: string;
  FsrSrcDir, FsrSrcVersion, FsrDestDll, FsrFileName: string;
  FsrFiles: TStringList;
  FsrCopied: Boolean;
  VarsList, CacheList: TStringList;
  VarsIdx, SepPos: Integer;
  Key, Value: string;
  Found: Boolean;
  DlssNrIniPath, DlssNrSubDir, DlssNrModelName, DlssNrScaleStr, DlssNrPassesStr: string;
  DlssNrLines: TStringList;


begin
  Result := False;
  ErrMsg := '';
  LaunchCommand := '';

  FS := DefaultFormatSettings;
  FS.DecimalSeparator := '.';

  // Get the bgmod.conf path
  FGModFilePath := GetGameConfigDir(Settings.ActiveGameName) + 'bgmod.conf';

  // Get selected DLL name from index
  case Settings.FilenameItemIndex of
    0: SelectedDllName := OPTI_DLL_DXGI;
    1: SelectedDllName := OPTI_DLL_VERSION;
    2: SelectedDllName := OPTI_DLL_DBGHELP;
    3: SelectedDllName := OPTI_DLL_D3D12;
    4: SelectedDllName := OPTI_DLL_WININET;
    5: SelectedDllName := OPTI_DLL_WINHTTP;
    6: SelectedDllName := OPTI_DLL_WINMM;
    7: SelectedDllName := OPTI_DLL_ASI;
  else
    SelectedDllName := OPTI_DLL_DXGI;
  end;

  DllNameWithoutExt := ChangeFileExt(SelectedDllName, '');

  ForceDirectories(ExtractFilePath(FGModFilePath));
  Ini := TIniFile.Create(FGModFilePath);
  try
    if AToolEnabled and (Settings.UpscalerTypeItemIndex <> 2) then
      Ini.WriteString('Config', 'GOVERLAY_OPTISCALER', '1')
    else
      Ini.WriteString('Config', 'GOVERLAY_OPTISCALER', '0');
    Ini.WriteString('Config', 'DLL', SelectedDllName);
    Ini.WriteString('Config', 'PRESERVE_INI', 'true');
    Ini.WriteInteger('Config', 'OPT_CHANNEL', Settings.OptVersionItemIndex);
    Ini.WriteInteger('Config', 'UPSCALER_TYPE', Settings.UpscalerTypeItemIndex);
    if Settings.HelixSrNativeDlssChecked then
      Ini.WriteInteger('Config', 'HELIXSR_NATIVE_DLSS', 1)
    else
      Ini.WriteInteger('Config', 'HELIXSR_NATIVE_DLSS', 0);
    if Settings.UnmanagedIniChecked then
      Ini.WriteString('Config', 'OPT_UNMANAGED_INI', '1')
    else
      Ini.WriteString('Config', 'OPT_UNMANAGED_INI', '0');

    ResolvedArch := Settings.DlssNrArchIndex;
    if (ResolvedArch <> 1) and (ResolvedArch <> 2) then
    begin
      if DetectRDNAArchitecture = rdna4 then
        ResolvedArch := 1
      else
        ResolvedArch := 2;
    end;
    Settings.DlssNrResolvedArch := ResolvedArch;

    Ini.WriteInteger('Config', DLSSNR_KEY_ARCH, Settings.DlssNrArchIndex);
    ResolvedArch := Settings.DlssNrArchIndex;
    if (ResolvedArch <> 1) and (ResolvedArch <> 2) then
    begin
      if DetectRDNAArchitecture = rdna4 then
        ResolvedArch := 1
      else
        ResolvedArch := 2;
    end;
    Settings.DlssNrResolvedArch := ResolvedArch;
    Ini.WriteInteger('Config', DLSSNR_KEY_RESOLVED_ARCH, ResolvedArch);
    Ini.WriteInteger('Config', DLSSNR_KEY_RESOLVED_ARCH, ResolvedArch);
    Ini.WriteInteger('Config', DLSSNR_KEY_ROUTE, Settings.DlssNrRouteIndex);
    Ini.WriteInteger('Config', DLSSNR_KEY_MODEL, Settings.DlssNrModelIndex);
    Ini.WriteInteger('Config', DLSSNR_KEY_SCALE, Settings.DlssNrScaleIndex);
    Ini.WriteBool('Config', DLSSNR_KEY_INT4, Settings.DlssNrInt4Checked);
    Ini.WriteBool('Config', DLSSNR_KEY_RENODX, Settings.DlssNrRenoDxChecked);
    Ini.WriteBool('Config', DLSSNR_KEY_PREPROCESS, Settings.DlssNrPreprocessChecked);
    Ini.WriteInteger('Config', DLSSNR_KEY_PASSES, Settings.DlssNrPassesIndex);
    Ini.WriteInteger('Config', DLSSNR_KEY_PASSES_MODE, Settings.DlssNrPassesModeIndex);
    Ini.WriteInteger('Config', DLSSNR_KEY_OPTIMIZED_LAYERS, Settings.DlssNrOptimizedLayersIndex);
    Ini.WriteBool('Config', DLSSNR_KEY_RUN_BEFORE_SR, Settings.DlssNrRunBeforeSrChecked);
    Ini.WriteBool('Config', DLSSNR_KEY_FINISHED_PICTURE, Settings.DlssNrFinishedPictureChecked);
    Ini.WriteBool('Config', DLSSNR_KEY_SKIN_PROTECTION, Settings.DlssNrSkinProtectionChecked);
    Ini.WriteBool('Config', DLSSNR_KEY_FRAME_REUSE, Settings.DlssNrFrameReuseChecked);
    Ini.WriteString('Config', DLSSNR_KEY_MODEL_DLL, Settings.DlssNrModelDllPath);

    if Settings.EmuFp8Checked then
      Ini.WriteString('Env', 'DXIL_SPIRV_CONFIG', 'wmma_rdna3_workaround')
    else
      Ini.DeleteKey('Env', 'DXIL_SPIRV_CONFIG');
  finally
    Ini.Free;
  end;



  // Get OptiScaler.ini file path
  OptiScalerIniPath := GetGameConfigDir(Settings.ActiveGameName) + 'OptiScaler.ini';

  // Seed default OptiScaler.ini template from cache if it is missing
  if not FileExists(OptiScalerIniPath) then
  begin
    if Settings.OptVersionItemIndex = 2 then
      FGModPath := GetBGModOriginalCustomPath
    else if Settings.OptVersionItemIndex = 1 then
      FGModPath := GetBGModOriginalEdgePath
    else
      FGModPath := GetBGModOriginalPath;

    if FileExists(IncludeTrailingPathDelimiter(FGModPath) + 'OptiScaler.ini') then
    begin
      ForceDirectories(ExtractFilePath(OptiScalerIniPath));
      try
        CopyFile(IncludeTrailingPathDelimiter(FGModPath) + 'OptiScaler.ini', OptiScalerIniPath);
      except
        on E: Exception do
          WriteLn('[OPTISCALER] Warning: Failed to copy template OptiScaler.ini: ', E.Message);
      end;
    end;
  end;

  SelectedShortcutKey := Trim(Settings.ShortcutKey);
  if SelectedShortcutKey = '' then
    SelectedShortcutKey := 'auto';

  // Calculate Scale value
  if Settings.MenuScalePosition <= 0 then
    ScaleValue := 'auto'
  else
  begin
    ScaleFloat := Settings.MenuScalePosition / 10.0;
    FS := DefaultFormatSettings;
    FS.DecimalSeparator := '.';
    ScaleValue := FloatToStrF(ScaleFloat, ffFixed, 3, 1, FS);
  end;

  if Settings.OverrideChecked then
    OverrideNvapiDllValue := 'true'
  else
    OverrideNvapiDllValue := 'auto';

  if Settings.SpoofChecked then
    DxgiValue := 'auto'
  else
    DxgiValue := 'false';

  TargetFsrVersion := NormalizeFsrVersionName(Settings.FsrVersionName, Settings.FsrversionItemIndex);
  if IsPinnedSdkFsrVersion(TargetFsrVersion) then
    Fsr4UpdateValue := 'false'
  else
    Fsr4UpdateValue := 'auto';

  if Settings.OptipatcherChecked then
    LoadAsiPluginsValue := 'true'
  else
    LoadAsiPluginsValue := 'false';

  case Settings.PreferredUpscalerItemIndex of
    0: PreferredUpscalerValue := 'auto';
    1: PreferredUpscalerValue := 'xess';
    2: PreferredUpscalerValue := 'fsr21';
    3: PreferredUpscalerValue := 'fsr22';
    4: PreferredUpscalerValue := 'fsr31';
    5: PreferredUpscalerValue := 'dlss';
  else
    PreferredUpscalerValue := 'auto';
  end;

  // Update OptiScaler.ini using TConfigFile wrapper (skipped when in unmanaged mode)
  if not Settings.UnmanagedIniChecked then
  begin
    OptiCfg := TConfigFile.Create;
    try
      if OptiCfg.Load(OptiScalerIniPath) then
      begin
        OptiCfg.SetValue(OPTI_KEY_SHORTCUT, SelectedShortcutKey, OPTI_INI_SECTION_MENU);
        OptiCfg.SetValue(OPTI_KEY_SCALE, ScaleValue, OPTI_INI_SECTION_MENU);
        OptiCfg.SetValue('OverlayMenu=', 'true', OPTI_INI_SECTION_MENU);
        OptiCfg.SetValue('ShortcutKeyRequireCtrl=', 'false', OPTI_INI_SECTION_MENU);
        OptiCfg.SetValue('ShortcutKeyRequireAlt=', 'false', OPTI_INI_SECTION_MENU);
        OptiCfg.SetValue(OPTI_KEY_OVERRIDE_NVAPI, OverrideNvapiDllValue);
        OptiCfg.SetValue(OPTI_KEY_DXGI, DxgiValue);
        OptiCfg.SetValue(OPTI_KEY_LOAD_ASI, LoadAsiPluginsValue);

        case Settings.LogLevelItemIndex of
          0: LogLevelValue := '0';
          1: LogLevelValue := '1';
          2: LogLevelValue := '2';
          3: LogLevelValue := '3';
          4: LogLevelValue := '4';
        else
          LogLevelValue := '2';
        end;
        OptiCfg.SetValue(OPTI_KEY_LOG_LEVEL, LogLevelValue, OPTI_INI_SECTION_LOG);

        OptiCfg.SetValue(OPTI_KEY_FSR4_UPDATE, Fsr4UpdateValue);
        OptiCfg.SetValue(OPTI_KEY_DX11_UPSCALER, PreferredUpscalerValue);
        OptiCfg.SetValue(OPTI_KEY_DX12_UPSCALER, PreferredUpscalerValue);
        OptiCfg.SetValue(OPTI_KEY_VULKAN_UPSCALER, PreferredUpscalerValue);
        if Settings.FsrversionItemIndex = 0 then
          OptiCfg.SetValue('FsrAgilitySDKUpgrade=', 'true')
        else
          OptiCfg.SetValue('FsrAgilitySDKUpgrade=', 'auto');

        // Channel-aware FSR4 INT8: v10 (optiscaler-edge) uses Fsr4GpuSupport=2/auto; v0.9.5 uses integer 1/0
        if (Settings.OptVersionItemIndex = 1) or
           SameText(Settings.Channel, 'optiscaler-edge') or
           SameText(Settings.Channel, 'edge') then
        begin
          if Settings.ForceFsr4Int8Checked then
            OptiCfg.SetValue(OPTI_KEY_FSR4_GPU_SUPPORT, '2', OPTI_INI_SECTION_FSR)
          else
            OptiCfg.SetValue(OPTI_KEY_FSR4_GPU_SUPPORT, 'auto', OPTI_INI_SECTION_FSR);
        end
        else
        begin
          if Settings.ForceFsr4Int8Checked then
            OptiCfg.SetValue(OPTI_KEY_FSR4_FORCE_INT8, '1', OPTI_INI_SECTION_FSR)
          else
            OptiCfg.SetValue(OPTI_KEY_FSR4_FORCE_INT8, '0', OPTI_INI_SECTION_FSR);
        end;

        case Settings.Fsr4PresetItemIndex of
          1: OptiCfg.SetValue(OPTI_KEY_FSR4_PRESET, '0');
          2: OptiCfg.SetValue(OPTI_KEY_FSR4_PRESET, '1');
          3: OptiCfg.SetValue(OPTI_KEY_FSR4_PRESET, '2');
          4: OptiCfg.SetValue(OPTI_KEY_FSR4_PRESET, '3');
          5: OptiCfg.SetValue(OPTI_KEY_FSR4_PRESET, '4');
          6: OptiCfg.SetValue(OPTI_KEY_FSR4_PRESET, '5');
        else
          OptiCfg.SetValue(OPTI_KEY_FSR4_PRESET, 'auto');
        end;

        case Settings.FgNvngxItemIndex of
          1: OptiCfg.SetValue(OPTI_KEY_FG_NVNGX, 'none', OPTI_INI_SECTION_FRAMEGEN);
          2: OptiCfg.SetValue(OPTI_KEY_FG_NVNGX, 'nukems', OPTI_INI_SECTION_FRAMEGEN);
          3: OptiCfg.SetValue(OPTI_KEY_FG_NVNGX, 'arturs', OPTI_INI_SECTION_FRAMEGEN);
          4: OptiCfg.SetValue(OPTI_KEY_FG_NVNGX, 'ffx', OPTI_INI_SECTION_FRAMEGEN);
          5: OptiCfg.SetValue(OPTI_KEY_FG_NVNGX, 'combo', OPTI_INI_SECTION_FRAMEGEN);
        else
          OptiCfg.SetValue(OPTI_KEY_FG_NVNGX, 'auto', OPTI_INI_SECTION_FRAMEGEN);
        end;

        case Settings.FGInputItemIndex of
          1: FGInputValue := 'nofg';
          2: FGInputValue := 'dlssg';
          3: begin
               if Settings.UpscalerTypeItemIndex = 1 then
                 FGInputValue := 'nvngxfg'
               else
                 FGInputValue := 'nukems';
             end;
          4: FGInputValue := 'fsrfg';
          5: FGInputValue := 'upscaler';
          6: FGInputValue := 'fsrfg30';
          7: FGInputValue := 'xefg';
        else
          FGInputValue := 'auto';
        end;

        case Settings.FGOutputItemIndex of
          1: FGOutputValue := 'nofg';
          2: FGOutputValue := 'fsrfg';
          3: FGOutputValue := 'xefg';
          4: begin
               if Settings.UpscalerTypeItemIndex = 1 then
                 FGOutputValue := 'nvngxfg'
               else
                 FGOutputValue := 'nukems';
             end;
          5: FGOutputValue := 'dlssg';
          6: FGOutputValue := 'dlssgwithnvngx';
          7: FGOutputValue := 'flipmeter';
        else
          FGOutputValue := 'auto';
        end;

        OptiCfg.SetValue('FGInput=', FGInputValue, OPTI_INI_SECTION_FRAMEGEN);
        OptiCfg.SetValue('FGOutput=', FGOutputValue, OPTI_INI_SECTION_FRAMEGEN);
        if Settings.DisableHudFixChecked then
          OptiCfg.SetValue(OPTI_KEY_DISABLE_HUDFIX, 'true', OPTI_INI_SECTION_FRAMEGEN)
        else
          OptiCfg.SetValue(OPTI_KEY_DISABLE_HUDFIX, 'auto', OPTI_INI_SECTION_FRAMEGEN);

        if Settings.ForceXeLLChecked then
          OptiCfg.SetValue(OPTI_KEY_FORCE_XELL, 'true', OPTI_INI_SECTION_FAKENVAPI)
        else
          OptiCfg.SetValue(OPTI_KEY_FORCE_XELL, 'auto', OPTI_INI_SECTION_FAKENVAPI);

        if Settings.UpscalerTypeItemIndex = 3 then
        begin
          case Settings.HelixSrDeepReuseIndex of
            1: OptiCfg.SetValue(HELIX_KEY_DEEP_REUSE + '=', 'exact', OPTI_INI_SECTION_HELIXSR);
            2: OptiCfg.SetValue(HELIX_KEY_DEEP_REUSE + '=', '1:2', OPTI_INI_SECTION_HELIXSR);
            3: OptiCfg.SetValue(HELIX_KEY_DEEP_REUSE + '=', '1:4', OPTI_INI_SECTION_HELIXSR);
          else
            OptiCfg.SetValue(HELIX_KEY_DEEP_REUSE + '=', 'auto', OPTI_INI_SECTION_HELIXSR);
          end;
          if Settings.HelixSrPauseFgInMenuChecked then
            OptiCfg.SetValue(HELIX_KEY_PAUSE_FG_IN_MENU + '=', 'true', OPTI_INI_SECTION_HELIXSR)
          else
            OptiCfg.SetValue(HELIX_KEY_PAUSE_FG_IN_MENU + '=', 'false', OPTI_INI_SECTION_HELIXSR);
        end;

        if (not SameText(FGInputValue, 'auto')) or (not SameText(FGOutputValue, 'auto')) then
          OptiCfg.SetValue('Enabled=', 'true', OPTI_INI_SECTION_FRAMEGEN)
        else
          OptiCfg.SetValue('Enabled=', 'auto', OPTI_INI_SECTION_FRAMEGEN);

        if Settings.UpscalerTypeItemIndex = 4 then
        begin
          OptiCfg.SetValue('Enabled=', 'true', 'DlssNr');
          OptiCfg.SetValue('WhitePointSource=', '1', 'DlssNr');
          case Settings.DlssNrPassesIndex of
            1: OptiCfg.SetValue('Passes=', '2', 'DlssNr');
            2: OptiCfg.SetValue('Passes=', '3', 'DlssNr');
          else
            OptiCfg.SetValue('Passes=', '1', 'DlssNr');
          end;
          if Settings.DlssNrRunBeforeSrChecked then
            OptiCfg.SetValue('RunBeforeSR=', 'true', 'DlssNr')
          else
            OptiCfg.SetValue('RunBeforeSR=', 'false', 'DlssNr');
          if Settings.DlssNrFinishedPictureChecked then
            OptiCfg.SetValue('FinishedPicture=', 'true', 'DlssNr')
          else
            OptiCfg.SetValue('FinishedPicture=', 'false', 'DlssNr');
          if Settings.DlssNrSkinProtectionChecked then
            OptiCfg.SetValue('SkinProtection=', 'true', 'DlssNr')
          else
            OptiCfg.SetValue('SkinProtection=', 'false', 'DlssNr');
        end;

        try
          OptiCfg.Save;
        except
          on E: Exception do
            WriteLn('[OPTISCALER] Warning: Failed to save OptiScaler.ini: ', E.Message);
        end;
      end;
    finally
      OptiCfg.Free;
    end;
  end;

  // ##### Save helixsr.ini file when HelixSR is selected #####
  if Settings.UpscalerTypeItemIndex = 3 then
  begin
    HelixSrIniPath := GetGameConfigDir(Settings.ActiveGameName) + 'HelixSR' + PathDelim + 'helixsr.ini';
    ForceDirectories(ExtractFilePath(HelixSrIniPath));
    Ini := TIniFile.Create(HelixSrIniPath);
    try
      case Settings.HelixSrInt8Index of
        1: Ini.WriteString('Upscaling', 'Int8', 'on');
        2: Ini.WriteString('Upscaling', 'Int8', 'off');
      else
        Ini.WriteString('Upscaling', 'Int8', 'auto');
      end;

      case Settings.HelixSrNetworkResolutionIndex of
        1: Ini.WriteString('Upscaling', 'NetworkResolution', 'full');
      else
        Ini.WriteString('Upscaling', 'NetworkResolution', 'fast');
      end;

      case Settings.HelixSrDeepReuseIndex of
        1: Ini.WriteString('Upscaling', HELIX_KEY_DEEP_REUSE, 'exact');
        2: Ini.WriteString('Upscaling', HELIX_KEY_DEEP_REUSE, '1:2');
        3: Ini.WriteString('Upscaling', HELIX_KEY_DEEP_REUSE, '1:4');
      else
        Ini.WriteString('Upscaling', HELIX_KEY_DEEP_REUSE, 'auto');
      end;

      case Settings.HelixSrSharpenerIndex of
        1: Ini.WriteString('Sharpening', 'Sharpener', 'nvidia');
        2: Ini.WriteString('Sharpening', 'Sharpener', 'rcas');
      else
        Ini.WriteString('Sharpening', 'Sharpener', 'off');
      end;
      Ini.WriteString('Sharpening', 'Sharpness', FormatFloat('0.00', Settings.HelixSrSharpness / 100.0, FS));

      case Settings.HelixSrFgPresetIndex of
        1: Ini.WriteString('DlssFrameGeneration', 'Preset', 'full');
      else
        Ini.WriteString('DlssFrameGeneration', 'Preset', 'c');
      end;

      case Settings.HelixSrWaveSizeIndex of
        1: Ini.WriteString('Compatibility', 'WaveSize', '32');
        2: Ini.WriteString('Compatibility', 'WaveSize', '64');
      else
        Ini.WriteString('Compatibility', 'WaveSize', 'auto');
      end;
    finally
      Ini.Free;
    end;
    if FileExists(HelixSrIniPath) then
      CopyFile(HelixSrIniPath, GetGameConfigDir(Settings.ActiveGameName) + 'helixsr.ini');
  end;

  // ##### Save dlssnr-amd.ini file when DLSS-NR is selected (0.0.9 schema) #####
  if Settings.UpscalerTypeItemIndex = 4 then
  begin
    case Settings.DlssNrModelIndex of
      0: DlssNrModelName := 'CC_SMALL_FP8';
      1: begin
           if (Settings.DlssNrResolvedArch = 2) and
              (not FileExists(IncludeTrailingPathDelimiter(GetGOverlayBaseDataPath('')) + 'dlss-nr-models' + PathDelim + 'CC_SMALL_FP8_OPTIMIZED.bin')) and
              FileExists(IncludeTrailingPathDelimiter(GetGOverlayBaseDataPath('')) + 'dlss-nr-models' + PathDelim + 'CC_SMALL_FP8_EXPERIMENTAL.bin') then
             DlssNrModelName := 'CC_SMALL_FP8_EXPERIMENTAL'
           else
             DlssNrModelName := 'CC_SMALL_FP8_OPTIMIZED';
         end;
      2: DlssNrModelName := 'CC_SILVER_AARDWOLD';
      3: DlssNrModelName := 'CC_SILVER_AARDWOLD_OPTIMIZED';
    else
      DlssNrModelName := 'CC_SMALL_FP8';
    end;

    case Settings.DlssNrScaleIndex of
      0: DlssNrScaleStr := '1.00';
      1: DlssNrScaleStr := '0.67';
      2: DlssNrScaleStr := '0.50';
      3: DlssNrScaleStr := '0.33';
    else
      DlssNrScaleStr := '1.00';
    end;

    case Settings.DlssNrPassesIndex of
      0: DlssNrPassesStr := '1';
      1: DlssNrPassesStr := '2';
      2: DlssNrPassesStr := '3';
    else
      DlssNrPassesStr := '1';
    end;

    DlssNrLines := TStringList.Create;
    try
      DlssNrLines.Add('[Network]');
      DlssNrLines.Add('Model = ' + DlssNrModelName);
      if (Settings.DlssNrOptimizedLayersIndex >= 0) and (Settings.DlssNrOptimizedLayersIndex <= 3) then
        DlssNrLines.Add('OptimizedLayers = ' + IntToStr(Settings.DlssNrOptimizedLayersIndex))
      else
        DlssNrLines.Add('OptimizedLayers = 3');

      DlssNrLines.Add('[Preprocess]');
      if Settings.DlssNrPreprocessChecked then
        DlssNrLines.Add('Enabled = 1')
      else
        DlssNrLines.Add('Enabled = 0');

      DlssNrLines.Add('[RenoDX]');
      if Settings.DlssNrRenoDxChecked then
        DlssNrLines.Add('Enabled = 1')
      else
        DlssNrLines.Add('Enabled = 0');
      if Settings.DlssNrFinishedPictureChecked then
        DlssNrLines.Add('NRHookPoint = 2')
      else if Settings.DlssNrRunBeforeSrChecked then
        DlssNrLines.Add('NRHookPoint = 1')
      else
        DlssNrLines.Add('NRHookPoint = 0');
      DlssNrLines.Add('NRResolutionScale = ' + DlssNrScaleStr);
      if Settings.DlssNrPassesModeIndex = 1 then
      begin
        DlssNrLines.Add('NRPassesMode = fast');
        DlssNrLines.Add('NRFastMethod = 0');
        if Settings.DlssNrPassesIndex >= 1 then
          DlssNrLines.Add('NRFastInterleavedPasses = ' + DlssNrPassesStr)
        else
          DlssNrLines.Add('NRFastInterleavedPasses = 2');
      end
      else
        DlssNrLines.Add('NRPassesMode = legacy');
      DlssNrLines.Add('NRPasses = ' + DlssNrPassesStr);
      if Settings.DlssNrSkinProtectionChecked then
        DlssNrLines.Add('NRAutoMask = 1')
      else
        DlssNrLines.Add('NRAutoMask = 0');
      if Settings.DlssNrFrameReuseChecked then
        DlssNrLines.Add('NRFrameReuse = 1')
      else
        DlssNrLines.Add('NRFrameReuse = 0');

      DlssNrLines.Add('[wilsjo2]');
      if Settings.DlssNrRunBeforeSrChecked then
        DlssNrLines.Add('RunBeforeSR = true')
      else
        DlssNrLines.Add('RunBeforeSR = false');
      DlssNrLines.Add('Passes = ' + DlssNrPassesStr);
      DlssNrLines.Add('WorkingScale = ' + DlssNrScaleStr);
      if Settings.DlssNrSkinProtectionChecked then
        DlssNrLines.Add('SkinProtection = true')
      else
        DlssNrLines.Add('SkinProtection = false');
      if Settings.DlssNrFrameReuseChecked then
        DlssNrLines.Add('FrameReuse = 1')
      else
        DlssNrLines.Add('FrameReuse = 0');

      DlssNrIniPath := GetGameConfigDir(Settings.ActiveGameName) + 'dlssnr-amd.ini';
      ForceDirectories(ExtractFilePath(DlssNrIniPath));
      DlssNrLines.SaveToFile(DlssNrIniPath);

      // Also write into the dlssnr-amd subfolder when it is present
      DlssNrSubDir := GetGameConfigDir(Settings.ActiveGameName) + 'dlssnr-amd';
      if DirectoryExists(DlssNrSubDir) then
        DlssNrLines.SaveToFile(IncludeTrailingPathDelimiter(DlssNrSubDir) + 'dlssnr-amd.ini');
    finally
      DlssNrLines.Free;
    end;
  end;

  // ##### Now modify fakenvapi.ini file #####
  begin
    FakeNvapiIniPath := GetGameConfigDir(Settings.ActiveGameName) + 'fakenvapi.ini';

    // Seed default fakenvapi.ini template from cache if it is missing
    if not FileExists(FakeNvapiIniPath) then
    begin
      IsStable := True;
      ConfigConf := GetGameConfigDir(Settings.ActiveGameName) + 'bgmod.conf';
      if FileExists(ConfigConf) then
      begin
        Ini := TIniFile.Create(ConfigConf);
        try
          IsStable := Ini.ReadInteger('Config', 'OPT_CHANNEL', 0) <> 1;
        finally
          Ini.Free;
        end;
      end;

      if IsStable then
        FGModPath := GetBGModOriginalPath
      else
        FGModPath := GetBGModOriginalEdgePath;

      if FileExists(IncludeTrailingPathDelimiter(FGModPath) + 'fakenvapi.ini') then
      begin
        ForceDirectories(ExtractFilePath(FakeNvapiIniPath));
        try
          CopyFile(IncludeTrailingPathDelimiter(FGModPath) + 'fakenvapi.ini', FakeNvapiIniPath);
        except
          on E: Exception do
            WriteLn('[FAKENVAPI] Warning: Failed to copy template fakenvapi.ini: ', E.Message);
        end;
      end;
    end;

    if Settings.ForceReflexChecked then
    begin
      case Settings.ReflexItemIndex of
        0: ForceReflexValue := '0';
        1: ForceReflexValue := '1';
        2: ForceReflexValue := '2';
      end;
    end
    else
      ForceReflexValue := '0';

    if Settings.ForceLatencyFlexChecked then
    begin
      ForceLatencyFlexValue := '1';
      case Settings.LatencyFlexItemIndex of
        0: LatencyFlexModeValue := '0';
        1: LatencyFlexModeValue := '1';
        2: LatencyFlexModeValue := '2';
      else
        LatencyFlexModeValue := '0';
      end;
    end
    else
    begin
      ForceLatencyFlexValue := '0';
      LatencyFlexModeValue := '0';
    end;

    if Settings.TraceLogChecked then
      EnableTraceLogsValue := '1'
    else
      EnableTraceLogsValue := '0';

    FakeCfg := TConfigFile.Create;
    try
      if FakeCfg.Load(FakeNvapiIniPath) then
      begin
        if Settings.ForceReflexChecked then
          FakeCfg.SetValue(FAKE_KEY_FORCE_REFLEX, ForceReflexValue)
        else
          FakeCfg.DeleteKey(FAKE_KEY_FORCE_REFLEX);
        FakeCfg.SetValue(FAKE_KEY_FORCE_LATENCY, ForceLatencyFlexValue);
        FakeCfg.SetValue(FAKE_KEY_LATENCY_MODE, LatencyFlexModeValue);
        FakeCfg.SetValue(FAKE_KEY_TRACE_LOGS, EnableTraceLogsValue);
        
        if (not Settings.ForceReflexChecked or FakeCfg.HasKey(FAKE_KEY_FORCE_REFLEX)) and
           (not Settings.ForceLatencyFlexChecked or (FakeCfg.HasKey(FAKE_KEY_FORCE_LATENCY) and FakeCfg.HasKey(FAKE_KEY_LATENCY_MODE))) then
        begin
          try
            FakeCfg.Save;
          except
            on E: Exception do
              WriteLn('[FAKENVAPI] Warning: Failed to save fakenvapi.ini: ', E.Message);
          end;
        end
        else
        begin
          if Settings.ForceReflexChecked and not FakeCfg.HasKey(FAKE_KEY_FORCE_REFLEX) then
            ErrMsg := ErrMsg + 'Warning: Could not find force_reflex line in fakenvapi.ini file' + LineEnding;
          if Settings.ForceLatencyFlexChecked and not FakeCfg.HasKey(FAKE_KEY_FORCE_LATENCY) then
            ErrMsg := ErrMsg + 'Warning: Could not find force_latencyflex line in fakenvapi.ini file' + LineEnding;
          if Settings.ForceLatencyFlexChecked and not FakeCfg.HasKey(FAKE_KEY_LATENCY_MODE) then
            ErrMsg := ErrMsg + 'Warning: Could not find latencyflex_mode line in fakenvapi.ini file' + LineEnding;
        end;
      end;
    finally
      FakeCfg.Free;
    end;


  end;

  // ##### Copy FSR4 DLLs based on fsrversion selection #####
  // Persist by directory name when available; the index is only a legacy fallback.
  TargetFsrVersion := NormalizeFsrVersionName(Settings.FsrVersionName, Settings.FsrversionItemIndex);

  try
    FGModDestPath := ExcludeTrailingPathDelimiter(GetGameConfigDir(Settings.ActiveGameName));

    // Resolve correct cache directory based on OPT_CHANNEL of the game config
    IsStable := True;
    ConfigConf := IncludeTrailingPathDelimiter(FGModDestPath) + 'bgmod.conf';
    if FileExists(ConfigConf) then
    begin
      Ini := TIniFile.Create(ConfigConf);
      try
        IsStable := Ini.ReadInteger('Config', 'OPT_CHANNEL', 0) <> 1;
      finally
        Ini.Free;
      end;
    end;

    if IsStable then
      FGModPath := GetBGModOriginalPath
    else
      FGModPath := GetBGModOriginalEdgePath;

    // Purge previous FSR DLL variants so multi-DLL builds cannot leave orphans.
    DeleteFile(IncludeTrailingPathDelimiter(FGModDestPath) + 'amd_fidelityfx_upscaler_dx12.dll');
    DeleteFile(IncludeTrailingPathDelimiter(FGModDestPath) + 'amdvkffx64.dll');
    DeleteFile(IncludeTrailingPathDelimiter(FGModDestPath) + 'amdxcffx64.dll');

    FsrCopied := False;
    FsrSrcVersion := TargetFsrVersion;
    if SameText(FsrSrcVersion, '4.0.2c (INT8)') or SameText(FsrSrcVersion, '4.0.2c INT8') then
      FsrSrcVersion := '4.0.2c'
    else if SameText(FsrSrcVersion, 'Latest (FP8)') then
      FsrSrcVersion := 'Latest';

    if not SameText(FsrSrcVersion, 'Latest') then
    begin
      FsrSrcDir := IncludeTrailingPathDelimiter(GetFSR4BasePath) + FsrSrcVersion + PathDelim;
      if DirectoryExists(FsrSrcDir) then
      begin
        FsrFiles := FindAllFiles(FsrSrcDir, '*.dll', False);
        try
          for FsrFileName in FsrFiles do
          begin
            FsrDestDll := IncludeTrailingPathDelimiter(FGModDestPath) + ExtractFileName(FsrFileName);
            if CopyFile(FsrFileName, FsrDestDll) then
              FsrCopied := True;
          end;
        finally
          FsrFiles.Free;
        end;
      end;
      if not FsrCopied then
        WriteLn('[OPTISCALER] Warning: FSR ', TargetFsrVersion, ' DLLs not found, falling back to Latest');
    end;

    if not FsrCopied then
    begin
      // Auto-heal Latest if missing from central cache but present in FGModPath
      if not FileExists(IncludeTrailingPathDelimiter(GetFSR4BasePath) + 'Latest' + PathDelim + 'amd_fidelityfx_upscaler_dx12.dll') and
         FileExists(IncludeTrailingPathDelimiter(FGModPath) + 'amd_fidelityfx_upscaler_dx12.dll') then
      begin
        EnsureFSR4Directories;
        CopyFile(IncludeTrailingPathDelimiter(FGModPath) + 'amd_fidelityfx_upscaler_dx12.dll',
                 IncludeTrailingPathDelimiter(GetFSR4BasePath) + 'Latest' + PathDelim + 'amd_fidelityfx_upscaler_dx12.dll');
      end;

      FsrDestDll := IncludeTrailingPathDelimiter(FGModDestPath) + 'amd_fidelityfx_upscaler_dx12.dll';
      if FileExists(IncludeTrailingPathDelimiter(GetFSR4BasePath) + 'Latest' + PathDelim + 'amd_fidelityfx_upscaler_dx12.dll') then
        CopyFile(IncludeTrailingPathDelimiter(GetFSR4BasePath) + 'Latest' + PathDelim + 'amd_fidelityfx_upscaler_dx12.dll',
                 FsrDestDll)
      else if FileExists(IncludeTrailingPathDelimiter(FGModPath) + 'amd_fidelityfx_upscaler_dx12.dll') then
        CopyFile(IncludeTrailingPathDelimiter(FGModPath) + 'amd_fidelityfx_upscaler_dx12.dll',
                 FsrDestDll);
    end;
  except
    on E: Exception do
      ErrMsg := ErrMsg + 'Warning: Could not copy FSR4 DLL: ' + E.Message + LineEnding;
  end;

  // Update fsrversion in goverlay.vars in the game configuration directory
  VarsPath := IncludeTrailingPathDelimiter(FGModDestPath) + 'goverlay.vars';
  VarsList := TStringList.Create;
  try
    // Try to load existing vars; if absent, copy/load from cache path
    if FileExists(VarsPath) then
      VarsList.LoadFromFile(VarsPath)
    else
    begin
      CacheVarsPath := IncludeTrailingPathDelimiter(FGModPath) + 'goverlay.vars';
      if FileExists(CacheVarsPath) then
        VarsList.LoadFromFile(CacheVarsPath);
    end;

    // Persist the FSR folder name so future versions do not shift indices.
    TargetFsrVersion := NormalizeFsrVersionName(Settings.FsrVersionName, Settings.FsrversionItemIndex);

    // Update fsrversion in the list
    Found := False;
    for VarsIdx := 0 to VarsList.Count - 1 do
    begin
      SepPos := Pos('=', VarsList[VarsIdx]);
      if SepPos > 0 then
      begin
        Key := Trim(Copy(VarsList[VarsIdx], 1, SepPos - 1));
        if SameText(Key, 'fsrversion') then
        begin
          VarsList[VarsIdx] := 'fsrversion=' + TargetFsrVersion;
          Found := True;
          Break;
        end;
      end;
    end;

    if not Found then
      VarsList.Add('fsrversion=' + TargetFsrVersion);

    ForceDirectories(FGModDestPath);
    VarsList.SaveToFile(VarsPath);
  finally
    VarsList.Free;
  end;

  // Build launch command
  if ARuntimeProfile then
  begin
    if (Settings.ActiveGameName <> '') and ActiveGameIsNonSteam and (Pos(' ', GetUnifiedBgmodPath) = 0) then
      LaunchCommand := GetUnifiedBgmodPath + ' '
    else
      LaunchCommand := '"' + GetUnifiedBgmodPath + '" ';

    if not ((Settings.ActiveGameName <> '') and ActiveGameIsNonSteamLocal) then
      LaunchCommand := LaunchCommand + LaunchCommandSuffix;
  end
  else
  begin
    if Settings.ActiveGameName <> '' then
    begin
      if ActiveGameIsNonSteam and (Pos(' ', GetGameConfigDir(Settings.ActiveGameName)) = 0) then
        LaunchCommand := GetGameConfigDir(Settings.ActiveGameName) + 'bgmod '
      else
        LaunchCommand := '"' + GetGameConfigDir(Settings.ActiveGameName) + 'bgmod" ';
    end
    else
      LaunchCommand := '"' + GetGameConfigDir('') + 'bgmod" ';

    if GeneralCheckbox1Checked then
      LaunchCommand := LaunchCommand + EnvGamemodeRun + ' ';

    if not ( (Settings.ActiveGameName <> '') and ActiveGameIsNonSteamLocal ) then
      LaunchCommand := LaunchCommand + LaunchCommandSuffix;
  end;

  Result := True;
end;

function LoadVkBasaltConfig(const CfgFile: string; const AvEffectsList, ActEffectsList: TStrings; out Settings: TVkBasaltSettings; const PipelineList: TStrings = nil): Boolean;
var
  Value, EffectsStr, FullEffectPath: string;
  EffectsList: TStringArray;
  j, k: Integer;
  FloatValue: Double;
  FS: TFormatSettings;
  Cfg: TConfigFile;
begin
  Result := False;
  FillChar(Settings, SizeOf(Settings), 0);
  
  if not FileExists(CfgFile) then
    Exit;

  FS := DefaultFormatSettings;
  FS.DecimalSeparator := '.';

  Cfg := TConfigFile.Create;
  try
    if not Cfg.Load(CfgFile) then Exit;

    Settings.BasaltCfgFile := CfgFile;
    ActEffectsList.Clear;
    if Assigned(PipelineList) then
      PipelineList.Clear;
    Settings.PipelineEffects := PipelineList;

    EffectsStr := Cfg.GetValue('effects =', '');
    if EffectsStr <> '' then
    begin
      EffectsList := SplitString(EffectsStr, ':');
      for j := Low(EffectsList) to High(EffectsList) do
      begin
        EffectsList[j] := Trim(EffectsList[j]);
        if EffectsList[j] = '' then Continue;
        if Assigned(PipelineList) then
          PipelineList.Add(EffectsList[j]);
        if SameText(EffectsList[j], 'cas') then
        begin
          if Settings.CasPosition = 0 then
            Settings.CasPosition := 5;
        end
        else if SameText(EffectsList[j], 'fxaa') then
        begin
          if Settings.FxaaPosition = 0 then
            Settings.FxaaPosition := 5;
        end
        else if SameText(EffectsList[j], 'smaa') then
        begin
          if Settings.SmaaPosition = 0 then
            Settings.SmaaPosition := 5;
        end
        else if SameText(EffectsList[j], 'dls') then
        begin
          if Settings.DlsPosition = 0 then
            Settings.DlsPosition := 5;
        end
        else if SameText(EffectsList[j], 'lut') then
        begin
          Settings.LutEnabled := True;
        end
        else if EffectsList[j] <> '' then
        begin
          FullEffectPath := '';
          for k := 0 to AvEffectsList.Count - 1 do
          begin
            if SameText(ChangeFileExt(ExtractFileName(AvEffectsList[k]), ''), EffectsList[j]) then
            begin
              FullEffectPath := AvEffectsList[k];
              Break;
            end;
          end;
          if FullEffectPath = '' then
            FullEffectPath := EffectsList[j];
          if ActEffectsList.IndexOf(FullEffectPath) = -1 then
            ActEffectsList.Add(FullEffectPath);
        end;
      end;
    end;

    Value := Cfg.GetValue('casSharpness =', '');
    if TryStrToFloat(Value, FloatValue, FS) then
      Settings.CasPosition := Round(FloatValue * 10);

    Value := Cfg.GetValue('fxaaQualitySubpix =', '');
    if TryStrToFloat(Value, FloatValue, FS) then
      Settings.FxaaPosition := Round(FloatValue * 10);

    Value := Cfg.GetValue('smaaCornerRounding =', '');
    if TryStrToFloat(Value, FloatValue, FS) then
      Settings.SmaaPosition := Round(FloatValue / 25 * 9) + 1;

    Value := Cfg.GetValue('dlsSharpness =', '');
    if TryStrToFloat(Value, FloatValue, FS) then
      Settings.DlsPosition := Round(FloatValue * 9) + 1;

    Value := Cfg.GetValue('toggleKey =', '');
    if Value <> '' then
      Settings.ToggleKey := Value;

    Value := Cfg.GetValue('lutFile =', '');
    if Value <> '' then
    begin
      Value := Trim(Value);
      if (Length(Value) >= 2) and (Value[1] = '"') and (Value[Length(Value)] = '"') then
        Value := Copy(Value, 2, Length(Value) - 2);
      Settings.LutFile := Value;
      if Value <> '' then
        Settings.LutEnabled := True;
    end;

    Result := True;
  finally
    Cfg.Free;
  end;
end;

function LoadVkSumiConfig(const CfgFile: string; out Settings: TVkSumiSettings): Boolean;
const
  KEYS: array[0..14] of string = (
    'brightness', 'contrast', 'exposure', 'gamma',
    'saturation', 'vibrance', 'hue_deg', 'temperature', 'tint',
    'red_gain', 'green_gain', 'blue_gain',
    'shadows', 'midtones', 'highlights'
  );
  DEFAULTS: array[0..14] of Integer = (
    100, 100, 300, 100,
    100, 100, 180, 100, 100,
    100, 100, 100,
    100, 100, 100
  );
var
  Cfg: TConfigFile;
  i: Integer;
  FS: TFormatSettings;
  ValStr: string;
  Val: Double;
  PosVal: Integer;
begin
  Result := False;
  FillChar(Settings, SizeOf(Settings), 0);
  Settings.SumiCfgFile := CfgFile;
  
  // Set default values first
  Settings.Enabled := True;
  Settings.ToggleKeys := 'Shift_R+F9';
  for i := 0 to 14 do
    Settings.TrackbarPositions[i] := DEFAULTS[i];

  if not FileExists(CfgFile) then
  begin
    Result := True;
    Exit;
  end;

  FS := DefaultFormatSettings;
  FS.DecimalSeparator := '.';

  Cfg := TConfigFile.Create;
  try
    if Cfg.Load(CfgFile) then
    begin
      Settings.Enabled := Cfg.GetBool('enabled =', True);
      
      ValStr := Cfg.GetValue('toggle_keys =', 'Shift_R+F9');
      i := Pos('#', ValStr);
      if i > 0 then ValStr := Copy(ValStr, 1, i - 1);
      i := Pos(';', ValStr);
      if i > 0 then ValStr := Copy(ValStr, 1, i - 1);
      Settings.ToggleKeys := Trim(ValStr);

      ValStr := Cfg.GetValue('compare =', '');
      Settings.Compare := SameText(ValStr, 'true');
      ValStr := Cfg.GetValue('daltonize =', '');
      if SameText(ValStr, 'protan') then
        Settings.Daltonize := 1
      else if SameText(ValStr, 'deutan') then
        Settings.Daltonize := 2
      else if SameText(ValStr, 'tritan') then
        Settings.Daltonize := 3
      else
        Settings.Daltonize := 0;

      for i := 0 to 14 do
      begin
        ValStr := Cfg.GetValue(KEYS[i] + ' =', '');
        if ValStr <> '' then
        begin
          if TryStrToFloat(ValStr, Val, FS) then
          begin
            if i = 2 then
              PosVal := Round(Val * 100) + 300
            else if i = 6 then
              PosVal := Round(Val) + 180
            else
              PosVal := Round(Val * 100) + 100;

            // Clamp to Min/Max
            if i = 2 then // Exposure: 0..600
            begin
              if PosVal < 0 then PosVal := 0;
              if PosVal > 600 then PosVal := 600;
            end
            else if i = 6 then // Hue: 0..360
            begin
              if PosVal < 0 then PosVal := 0;
              if PosVal > 360 then PosVal := 360;
            end
            else // Others: 0..200
            begin
              if PosVal < 0 then PosVal := 0;
              if PosVal > 200 then PosVal := 200;
            end;

            Settings.TrackbarPositions[i] := PosVal;
          end;
        end;
      end;
      Result := True;
    end;
  finally
    Cfg.Free;
  end;
end;

function LoadOptiScalerConfig(const ActiveGameName: string; out Settings: TOptiScalerSettings): Boolean;
var
  OptiCfg, FakeCfg: TConfigFile;
  OptiScalerIniPath, FakeNvapiIniPath, ConfigPath, VarsPath: string;
  Value, DllName, FsrVer, TrimmedLine, Key, ValStr: string;
  FloatValue: Double;
  FS: TFormatSettings;
  Ini: TIniFile;
  i, SepPos: Integer;
  ConfigLines: TStringList;
  IsStable: Boolean;
  OptChannel: Integer;
  CacheDir: string;
begin
  Result := False;
  FillChar(Settings, SizeOf(Settings), 0);
  Settings.ActiveGameName := ActiveGameName;

  // Defaults
  Settings.FilenameItemIndex := 0;
  Settings.UpscalerTypeItemIndex := 2;
  Settings.EmuFp8Checked := False;
  Settings.ShortcutKey := '0x2d';
  Settings.MenuScalePosition := 0;
  Settings.OverrideChecked := False;
  Settings.SpoofChecked := False;
  Settings.FsrversionItemIndex := 0;
  Settings.FsrVersionName := '';
  Settings.OptipatcherChecked := True;
  Settings.ForceReflexChecked := False;
  Settings.ReflexItemIndex := 0;
  Settings.ForceLatencyFlexChecked := False;
  Settings.LatencyFlexItemIndex := 0;
  Settings.TraceLogChecked := False;
  Settings.ForceFsr4Int8Checked := True;
  Settings.LogLevelItemIndex := 2;
  Settings.UnmanagedIniChecked := False;
  Settings.Fsr4PresetItemIndex := 0;
  Settings.FgNvngxItemIndex := 0;

  FS := DefaultFormatSettings;
  FS.DecimalSeparator := '.';

  // 1. Load OptiScaler.ini
  OptiScalerIniPath := GetGameConfigDir(ActiveGameName) + 'OptiScaler.ini';

  // Fallback: If OptiScaler.ini does not exist in target config folder,
  // load settings from the template/default OptiScaler.ini in the cache folder.
  if not FileExists(OptiScalerIniPath) then
  begin
    OptChannel := 0;
    ConfigPath := GetGameConfigDir(ActiveGameName) + 'bgmod.conf';
    if FileExists(ConfigPath) then
    begin
      Ini := TIniFile.Create(ConfigPath);
      try
        OptChannel := Ini.ReadInteger('Config', 'OPT_CHANNEL', 0);
      finally
        Ini.Free;
      end;
    end;

    if OptChannel = 2 then
      CacheDir := GetBGModOriginalCustomPath
    else if OptChannel = 1 then
      CacheDir := GetBGModOriginalEdgePath
    else
      CacheDir := GetBGModOriginalPath;

    if FileExists(IncludeTrailingPathDelimiter(CacheDir) + 'OptiScaler.ini') then
      OptiScalerIniPath := IncludeTrailingPathDelimiter(CacheDir) + 'OptiScaler.ini';
  end;

  if FileExists(OptiScalerIniPath) then
  begin
    OptiCfg := TConfigFile.Create;
    try
      if OptiCfg.Load(OptiScalerIniPath) then
      begin
        Value := OptiCfg.GetValue(OPTI_KEY_SHORTCUT, '', OPTI_INI_SECTION_MENU);
        if SameText(Value, 'auto') or (Value = '') then
          Settings.ShortcutKey := '0x2d'
        else
          Settings.ShortcutKey := Value;

        Value := OptiCfg.GetValue(OPTI_KEY_SCALE, '', OPTI_INI_SECTION_MENU);
        if SameText(Trim(Value), 'auto') or (Trim(Value) = '') then
          Settings.MenuScalePosition := 0
        else if TryStrToFloat(Value, FloatValue, FS) then
          Settings.MenuScalePosition := Round(FloatValue * 10)
        else
          Settings.MenuScalePosition := 0;

        Settings.OverrideChecked := SameText(OptiCfg.GetValue(OPTI_KEY_OVERRIDE_NVAPI, ''), 'true');
        Value := OptiCfg.GetValue(OPTI_KEY_LOAD_ASI, '');
        if SameText(Value, 'false') then
          Settings.OptipatcherChecked := False
        else
          Settings.OptipatcherChecked := True;

        Value := OptiCfg.GetValue(OPTI_KEY_LOG_LEVEL, '', OPTI_INI_SECTION_LOG);
        if (Value = '0') then
          Settings.LogLevelItemIndex := 0
        else if (Value = '1') then
          Settings.LogLevelItemIndex := 1
        else if (Value = '2') then
          Settings.LogLevelItemIndex := 2
        else if (Value = '3') then
          Settings.LogLevelItemIndex := 3
        else if (Value = '4') then
          Settings.LogLevelItemIndex := 4
        else
          Settings.LogLevelItemIndex := 2;

        // Fsr4Update=auto is valid for both Latest and driver-DLL builds; fsrversion is loaded authoritatively from goverlay.vars.
        OptiCfg.GetValue(OPTI_KEY_FSR4_UPDATE, '');

        Settings.SpoofChecked := SameText(OptiCfg.GetValue(OPTI_KEY_DXGI, ''), 'auto');

        Value := OptiCfg.GetValue(OPTI_KEY_DX12_UPSCALER, '');
        if Value = '' then
          Value := OptiCfg.GetValue(OPTI_KEY_DX11_UPSCALER, '');
        if Value = '' then
          Value := OptiCfg.GetValue(OPTI_KEY_VULKAN_UPSCALER, '');

        if SameText(Value, 'auto') or (Value = '') then
          Settings.PreferredUpscalerItemIndex := 0
        else if SameText(Value, 'xess') then
          Settings.PreferredUpscalerItemIndex := 1
        else if SameText(Value, 'fsr21') then
          Settings.PreferredUpscalerItemIndex := 2
        else if SameText(Value, 'fsr22') then
          Settings.PreferredUpscalerItemIndex := 3
        else if SameText(Value, 'fsr31') then
          Settings.PreferredUpscalerItemIndex := 4
        else if SameText(Value, 'dlss') then
          Settings.PreferredUpscalerItemIndex := 5
        else
          Settings.PreferredUpscalerItemIndex := 0;

        Value := OptiCfg.GetValue(OPTI_KEY_FSR4_GPU_SUPPORT, '');
        if (Value = '1') or (Value = '2') or (Value = '3') or (Value = '4') then
          Settings.ForceFsr4Int8Checked := True
        else if (Value = '0') or SameText(Value, 'auto') then
          Settings.ForceFsr4Int8Checked := False
        else
        begin
          Value := OptiCfg.GetValue(OPTI_KEY_FSR4_FORCE_INT8, '');
          if Value <> '' then
            Settings.ForceFsr4Int8Checked := SameText(Value, 'true') or (Value = '1') or (Value = '2') or (Value = '3')
          else
            Settings.ForceFsr4Int8Checked := True;
        end;

        Value := OptiCfg.GetValue(OPTI_KEY_FSR4_PRESET, '');
        if Value = '0' then
          Settings.Fsr4PresetItemIndex := 1
        else if Value = '1' then
          Settings.Fsr4PresetItemIndex := 2
        else if Value = '2' then
          Settings.Fsr4PresetItemIndex := 3
        else if Value = '3' then
          Settings.Fsr4PresetItemIndex := 4
        else if Value = '4' then
          Settings.Fsr4PresetItemIndex := 5
        else if Value = '5' then
          Settings.Fsr4PresetItemIndex := 6
        else
          Settings.Fsr4PresetItemIndex := 0;

        Value := OptiCfg.GetValue(OPTI_KEY_FG_NVNGX, '', OPTI_INI_SECTION_FRAMEGEN);
        if SameText(Value, 'none') then
          Settings.FgNvngxItemIndex := 1
        else if SameText(Value, 'nukems') then
          Settings.FgNvngxItemIndex := 2
        else if SameText(Value, 'arturs') then
          Settings.FgNvngxItemIndex := 3
        else if SameText(Value, 'ffx') then
          Settings.FgNvngxItemIndex := 4
        else if SameText(Value, 'combo') then
          Settings.FgNvngxItemIndex := 5
        else
          Settings.FgNvngxItemIndex := 0;

        Value := OptiCfg.GetValue('FGInput=', '', OPTI_INI_SECTION_FRAMEGEN);
        if SameText(Value, 'nofg') then
          Settings.FGInputItemIndex := 1
        else if SameText(Value, 'dlssg') then
          Settings.FGInputItemIndex := 2
        else if SameText(Value, 'nvngxfg') or SameText(Value, 'nukems') then
          Settings.FGInputItemIndex := 3
        else if SameText(Value, 'fsrfg') then
          Settings.FGInputItemIndex := 4
        else if SameText(Value, 'upscaler') then
          Settings.FGInputItemIndex := 5
        else if SameText(Value, 'fsrfg30') then
          Settings.FGInputItemIndex := 6
        else if SameText(Value, 'xefg') then
          Settings.FGInputItemIndex := 7
        else
          Settings.FGInputItemIndex := 0;

        Value := OptiCfg.GetValue('FGOutput=', '', OPTI_INI_SECTION_FRAMEGEN);
        if SameText(Value, 'nofg') then
          Settings.FGOutputItemIndex := 1
        else if SameText(Value, 'fsrfg') then
          Settings.FGOutputItemIndex := 2
        else if SameText(Value, 'xefg') then
          Settings.FGOutputItemIndex := 3
        else if SameText(Value, 'nvngxfg') or SameText(Value, 'nukems') then
          Settings.FGOutputItemIndex := 4
        else if SameText(Value, 'dlssg') then
          Settings.FGOutputItemIndex := 5
        else if SameText(Value, 'dlssgwithnvngx') or SameText(Value, 'dlsswithnvngx') then
          Settings.FGOutputItemIndex := 6
        else if SameText(Value, 'flipmeter') then
          Settings.FGOutputItemIndex := 7
        else
          Settings.FGOutputItemIndex := 0;

        Settings.DisableHudFixChecked := SameText(OptiCfg.GetValue(OPTI_KEY_DISABLE_HUDFIX, '', OPTI_INI_SECTION_FRAMEGEN), 'true');
        Settings.ForceXeLLChecked := SameText(OptiCfg.GetValue(OPTI_KEY_FORCE_XELL, '', OPTI_INI_SECTION_FAKENVAPI), 'true');

        Value := OptiCfg.GetValue(HELIX_KEY_DEEP_REUSE + '=', '', OPTI_INI_SECTION_HELIXSR);
        if SameText(Value, 'exact') then Settings.HelixSrDeepReuseIndex := 1
        else if SameText(Value, '1:2') then Settings.HelixSrDeepReuseIndex := 2
        else if SameText(Value, '1:4') then Settings.HelixSrDeepReuseIndex := 3
        else Settings.HelixSrDeepReuseIndex := 0;
        Settings.HelixSrPauseFgInMenuChecked := SameText(OptiCfg.GetValue(HELIX_KEY_PAUSE_FG_IN_MENU + '=', '', OPTI_INI_SECTION_HELIXSR), 'true');
      end;
    finally
      OptiCfg.Free;
    end;
  end;

  // 2. Load fakenvapi.ini
  FakeNvapiIniPath := GetGameConfigDir(ActiveGameName) + 'fakenvapi.ini';

  if FileExists(FakeNvapiIniPath) then
  begin
    FakeCfg := TConfigFile.Create;
    try
      if FakeCfg.Load(FakeNvapiIniPath) then
      begin
        Value := FakeCfg.GetValue(FAKE_KEY_FORCE_REFLEX, '0');
        if (Value = '1') or (Value = '2') then
        begin
          Settings.ForceReflexChecked := True;
          case Value of
            '1': Settings.ReflexItemIndex := 1;
            '2': Settings.ReflexItemIndex := 2;
          else
            Settings.ReflexItemIndex := 2;
          end;
        end
        else
        begin
          Settings.ForceReflexChecked := False;
          Settings.ReflexItemIndex := 0;
        end;

        Settings.ForceLatencyFlexChecked := (FakeCfg.GetValue(FAKE_KEY_FORCE_LATENCY, '0') = '1');
        if Settings.ForceLatencyFlexChecked then
        begin
          case FakeCfg.GetValue(FAKE_KEY_LATENCY_MODE, '0') of
            '0': Settings.LatencyFlexItemIndex := 0;
            '1': Settings.LatencyFlexItemIndex := 1;
            '2': Settings.LatencyFlexItemIndex := 2;
          else
            Settings.LatencyFlexItemIndex := 0;
          end;
        end;

        Settings.TraceLogChecked := (FakeCfg.GetValue(FAKE_KEY_TRACE_LOGS, '0') = '1');
      end;
    finally
      FakeCfg.Free;
    end;
  end;

  // 3. Load bgmod.conf and goverlay.vars
  ConfigPath := GetGameConfigDir(ActiveGameName) + 'bgmod.conf';

  if not FileExists(ConfigPath) then
  begin
    Settings.FilenameItemIndex := 0;
    Settings.UpscalerTypeItemIndex := 2;
    Settings.EmuFp8Checked := False;
  end
  else
  begin
    Ini := TIniFile.Create(ConfigPath);
    try
      DllName := Ini.ReadString('Config', 'DLL', 'dxgi.dll');
      if SameText(DllName, 'dxgi.dll') then
        Settings.FilenameItemIndex := 0
      else if SameText(DllName, 'version.dll') then
        Settings.FilenameItemIndex := 1
      else if SameText(DllName, 'dbghelp.dll') then
        Settings.FilenameItemIndex := 2
      else if SameText(DllName, 'd3d12.dll') then
        Settings.FilenameItemIndex := 3
      else if SameText(DllName, 'wininet.dll') then
        Settings.FilenameItemIndex := 4
      else if SameText(DllName, 'winhttp.dll') then
        Settings.FilenameItemIndex := 5
      else if SameText(DllName, 'winmm.dll') then
        Settings.FilenameItemIndex := 6
      else if SameText(DllName, 'OptiScaler.asi') then
        Settings.FilenameItemIndex := 7
      else
        Settings.FilenameItemIndex := 0;

      Settings.EmuFp8Checked := Ini.ReadString('Env', 'DXIL_SPIRV_CONFIG', '') <> '';
      Settings.OptVersionItemIndex := Ini.ReadInteger('Config', 'OPT_CHANNEL', -1);
      Settings.UpscalerTypeItemIndex := Ini.ReadInteger('Config', 'UPSCALER_TYPE', 2);
      Settings.HelixSrNativeDlssChecked := Ini.ReadInteger('Config', 'HELIXSR_NATIVE_DLSS', 0) = 1;
      Settings.UnmanagedIniChecked := Ini.ReadString('Config', 'OPT_UNMANAGED_INI', '0') = '1';
      Settings.DlssNrArchIndex := Ini.ReadInteger('Config', DLSSNR_KEY_ARCH, 0);
      Settings.DlssNrResolvedArch := Ini.ReadInteger('Config', DLSSNR_KEY_RESOLVED_ARCH, 0);
      Settings.DlssNrRouteIndex := Ini.ReadInteger('Config', DLSSNR_KEY_ROUTE, 0);
      Settings.DlssNrModelIndex := Ini.ReadInteger('Config', DLSSNR_KEY_MODEL, 0);
      Settings.DlssNrScaleIndex := Ini.ReadInteger('Config', DLSSNR_KEY_SCALE, 2);
      Settings.DlssNrInt4Checked := Ini.ReadBool('Config', DLSSNR_KEY_INT4, False);
      Settings.DlssNrRenoDxChecked := Ini.ReadBool('Config', DLSSNR_KEY_RENODX, False);
      Settings.DlssNrPreprocessChecked := Ini.ReadBool('Config', DLSSNR_KEY_PREPROCESS, False);
      Settings.DlssNrPassesIndex := Ini.ReadInteger('Config', DLSSNR_KEY_PASSES, 0);
      Settings.DlssNrPassesModeIndex := Ini.ReadInteger('Config', DLSSNR_KEY_PASSES_MODE, 0);
      Settings.DlssNrOptimizedLayersIndex := Ini.ReadInteger('Config', DLSSNR_KEY_OPTIMIZED_LAYERS, 3);
      Settings.DlssNrRunBeforeSrChecked := Ini.ReadBool('Config', DLSSNR_KEY_RUN_BEFORE_SR, False);
      Settings.DlssNrFinishedPictureChecked := Ini.ReadBool('Config', DLSSNR_KEY_FINISHED_PICTURE, False);
      Settings.DlssNrSkinProtectionChecked := Ini.ReadBool('Config', DLSSNR_KEY_SKIN_PROTECTION, False);
      Settings.DlssNrFrameReuseChecked := Ini.ReadBool('Config', DLSSNR_KEY_FRAME_REUSE, False);
      Settings.DlssNrModelDllPath := Ini.ReadString('Config', DLSSNR_KEY_MODEL_DLL, '');
    finally
      Ini.Free;
    end;
  end;

  VarsPath := IncludeTrailingPathDelimiter(GetGameConfigDir(ActiveGameName)) + 'goverlay.vars';

  if FileExists(VarsPath) then
  begin
    ConfigLines := TStringList.Create;
    try
      ConfigLines.LoadFromFile(VarsPath);
      FsrVer := '';
      for i := 0 to ConfigLines.Count - 1 do
      begin
        TrimmedLine := Trim(ConfigLines[i]);
        SepPos := Pos('=', TrimmedLine);
        if SepPos > 0 then
        begin
          Key   := Copy(TrimmedLine, 1, SepPos - 1);
          Value := Copy(TrimmedLine, SepPos + 1, Length(TrimmedLine));
          if SameText(Key, 'fsrversion') then
          begin
            FsrVer := Value;
            Break;
          end;
        end;
      end;
      if SameText(FsrVer, '4.0.2c (INT8)') or SameText(FsrVer, '4.0.2c INT8') then
        FsrVer := '4.0.2c'
      else if SameText(FsrVer, 'Latest (FP8)') then
        FsrVer := 'Latest';

      if FsrVer <> '' then
        Settings.FsrVersionName := FsrVer;

      if SameText(FsrVer, '4.1.1b') then
        Settings.FsrversionItemIndex := 1
      else if SameText(FsrVer, '4.0.2c') then
        Settings.FsrversionItemIndex := 2
      else
        Settings.FsrversionItemIndex := 0;
    finally
      ConfigLines.Free;
    end;
  end;

  // 4. Load helixsr.ini
  ConfigPath := GetGameConfigDir(ActiveGameName) + 'HelixSR' + PathDelim + 'helixsr.ini';
  if not FileExists(ConfigPath) then
    ConfigPath := GetGameConfigDir(ActiveGameName) + 'helixsr.ini';

  if FileExists(ConfigPath) then
  begin
    Ini := TIniFile.Create(ConfigPath);
    try
      Value := Ini.ReadString('Upscaling', 'Int8', 'auto');
      if SameText(Value, 'on') then Settings.HelixSrInt8Index := 1
      else if SameText(Value, 'off') then Settings.HelixSrInt8Index := 2
      else Settings.HelixSrInt8Index := 0;

      Value := Ini.ReadString('Upscaling', 'NetworkResolution', 'fast');
      if SameText(Value, 'full') then Settings.HelixSrNetworkResolutionIndex := 1
      else Settings.HelixSrNetworkResolutionIndex := 0;

      if Settings.HelixSrDeepReuseIndex = 0 then
      begin
        Value := Ini.ReadString('Upscaling', HELIX_KEY_DEEP_REUSE, 'auto');
        if SameText(Value, 'exact') then Settings.HelixSrDeepReuseIndex := 1
        else if SameText(Value, '1:2') then Settings.HelixSrDeepReuseIndex := 2
        else if SameText(Value, '1:4') then Settings.HelixSrDeepReuseIndex := 3;
      end;

      Value := Ini.ReadString('Sharpening', 'Sharpener', 'off');
      if SameText(Value, 'nvidia') then Settings.HelixSrSharpenerIndex := 1
      else if SameText(Value, 'rcas') then Settings.HelixSrSharpenerIndex := 2
      else Settings.HelixSrSharpenerIndex := 0;

      Value := Ini.ReadString('Sharpening', 'Sharpness', '0.10');
      if TryStrToFloat(Value, FloatValue, FS) then
        Settings.HelixSrSharpness := Round(FloatValue * 100)
      else
        Settings.HelixSrSharpness := 10;

      Value := Ini.ReadString('DlssFrameGeneration', 'Preset', 'c');
      if SameText(Value, 'full') then Settings.HelixSrFgPresetIndex := 1
      else Settings.HelixSrFgPresetIndex := 0;

      Value := Ini.ReadString('Compatibility', 'WaveSize', 'auto');
      if Value = '32' then Settings.HelixSrWaveSizeIndex := 1
      else if Value = '64' then Settings.HelixSrWaveSizeIndex := 2
      else Settings.HelixSrWaveSizeIndex := 0;
    finally
      Ini.Free;
    end;
  end
  else
  begin
    Settings.HelixSrInt8Index := 0;
    Settings.HelixSrNetworkResolutionIndex := 0;
    Settings.HelixSrSharpenerIndex := 0;
    Settings.HelixSrSharpness := 10;
    Settings.HelixSrFgPresetIndex := 0;
    Settings.HelixSrWaveSizeIndex := 0;
  end;

  Result := True;
end;

function ColorToHTMLColor(const AColor: TColor): string;
var
  Red, Green, Blue: Byte;
begin
  Red := Byte(AColor); // Red component
  Green := Byte(AColor shr 8); // green component
  Blue := Byte(AColor shr 16); // blue component

  Result := Format('%.2x%.2x%.2x', [Red, Green, Blue]); // Formata a string no formato HTML (#RRGGBB)
end;

function SyncBlacklistToMangoHud(const ABlacklist: TStrings = nil): Boolean;
var
  BlacklistFile, BlacklistVar: string;
  GlobalMangoHudFile, GlobalProfileMangoHudFile, FlatpakSteamConfigDir, FlatpakMangoHudFile: string;
  BlacklistLines: TStringList;
  Source: TStrings;
  i: Integer;

  function ApplyToFile(const AFileName: string): Boolean;
  var
    Cfg: TConfigFile;
  begin
    Cfg := TConfigFile.Create;
    try
      Cfg.Load(AFileName);
      Cfg.DeleteKey('blacklist=');
      if BlacklistVar <> '' then
        Cfg.AddRaw(BlacklistVar);
      if Cfg.Modified then
        Result := Cfg.Save
      else
        Result := True;
    finally
      Cfg.Free;
    end;
  end;

begin
  Result := False;
  BlacklistLines := nil;
  try
    if ABlacklist = nil then
    begin
      BlacklistLines := TStringList.Create;
      BlacklistFile := TConfigManager.GetBlacklistFile;
      if FileExists(BlacklistFile) then
        BlacklistLines.LoadFromFile(BlacklistFile)
      else
      begin
        for i := Low(DEFAULT_BLACKLIST) to High(DEFAULT_BLACKLIST) do
          BlacklistLines.Add(DEFAULT_BLACKLIST[i]);
        CreateHostDirectory(ExtractFilePath(BlacklistFile));
        BlacklistLines.SaveToFile(BlacklistFile);
      end;
      Source := BlacklistLines;
    end
    else
      Source := ABlacklist;

    BlacklistVar := '';
    if Source.Count > 0 then
    begin
      BlacklistVar := 'blacklist=' + Source[0];
      for i := 1 to Source.Count - 1 do
        BlacklistVar := BlacklistVar + ',' + Source[i];
    end;

    GlobalMangoHudFile := IncludeTrailingPathDelimiter(GetMangoHudConfigDir()) + 'MangoHud.conf';
    CreateHostDirectory(ExtractFilePath(GlobalMangoHudFile));
    Result := ApplyToFile(GlobalMangoHudFile);

    GlobalProfileMangoHudFile := GetGameConfigDir('') + 'MangoHud.conf';
    if DirectoryExists(ExtractFilePath(GlobalProfileMangoHudFile)) or FileExists(GlobalProfileMangoHudFile) then
    begin
      CreateHostDirectory(ExtractFilePath(GlobalProfileMangoHudFile));
      ApplyToFile(GlobalProfileMangoHudFile);
    end;

    FlatpakSteamConfigDir := GetUserDir + '.var/app/com.valvesoftware.Steam/config/MangoHud';
    FlatpakMangoHudFile := FlatpakSteamConfigDir + '/MangoHud.conf';
    if DirectoryExists(GetUserDir + '.var') then
      ApplyToFile(FlatpakMangoHudFile);
  finally
    BlacklistLines.Free;
  end;
end;

function SaveMangoHudConfigCore(const Settings: TMangoHudSettings; const AvFonts: TStrings; out ErrMsg: string): Boolean;
var
  ConfigLines: TStringList;
  ConfigDir, FontPath, FontDir: string;
  i: Integer;
  TempFiles, FontDirs: TStringList;
  Ini, Ini2: TIniFile;
  FGModFilePath, FGModConfPath: string;
  BlacklistFile, BlacklistVar: string;
  BlacklistLines: TStringList;
  GlobalMangoHudFile: string;
  GraphsList: TStringList;

  procedure AddIfTrue(ABool: Boolean; const ALine: string);
  begin
    if ABool then
      ConfigLines.Add(ALine);
  end;

  procedure MirrorToSteamFlatpak(const ALines: TStrings; const AContext: string);
  var
    FlatpakDir, FlatpakFile: string;
  begin
    try
      FlatpakDir := GetUserDir + '.var/app/com.valvesoftware.Steam/config/MangoHud';
      FlatpakFile := FlatpakDir + '/MangoHud.conf';
      if DirectoryExists(GetUserDir + '.var') then
      begin
        if not DirectoryExists(FlatpakDir) then
          ForceDirectories(FlatpakDir);
        if DirectoryExists(FlatpakDir) then
        begin
          ALines.SaveToFile(FlatpakFile);
          WriteLn('[DEBUG] SaveMangoHudConfigCore: ', AContext, ' mirrored to Steam Flatpak: ', FlatpakFile);
        end;
      end;
    except
      on E: Exception do
        WriteLn('[WARN] SaveMangoHudConfigCore: Could not mirror ', AContext, ' to Steam Flatpak: ', E.Message);
    end;
  end;

begin
  if Settings.MangoHudCfgFile = '' then
  begin
    Result := True;
    Exit;
  end;

  Result := False;
  ErrMsg := '';

  if Settings.ActiveGameName <> '' then
    ConfigDir := ExtractFilePath(Settings.MangoHudCfgFile)
  else
    ConfigDir := TConfigManager.GetMangoHudFolder();

  // Create directory if it doesn't exist
  if not DirectoryExists(ConfigDir) then
  begin
    if Settings.ActiveGameName <> '' then
      ForceDirectories(ConfigDir)
    else
      CreateHostDirectory(ConfigDir);
  end;

  ConfigLines := TStringList.Create;
  try
    // ── fps_only preset shortcut ─────────────────────────────────────────────
    // When the fps_only token was loaded from the config file (or the user just
    // clicked the "FPS Only" preset), write the single-token file and mirror it
    // to the system-wide locations — identical to what the normal save does —
    // then return immediately without generating a full config from UI state.
    if Settings.FpsOnly then
    begin
      ConfigLines.Add('fps_only');
      ConfigLines.SaveToFile(Settings.MangoHudCfgFile);

      // Update bgmod.conf so MANGOHUD_CONFIGFILE stays in sync
      FGModFilePath := GetGameConfigDir(Settings.ActiveGameName) + 'bgmod.conf';
      ForceDirectories(ExtractFilePath(FGModFilePath));
      Ini := TIniFile.Create(FGModFilePath);
      try
        if Ini.ReadString('Config', 'GOVERLAY_MANGOHUD', '') <> '0' then
          Ini.WriteString('Config', 'GOVERLAY_MANGOHUD', '1');
        if TConfigManager.HasSavedMangoHudEngine and (TConfigManager.GetMangoHudEngine(False) = mheNext) then
          Ini.WriteString('Config', 'GOVERLAY_MANGOHUD_BACKEND', 'next')
        else
          Ini.WriteString('Config', 'GOVERLAY_MANGOHUD_BACKEND', 'classic');
        Ini.WriteString('Env', 'MANGOHUD_CONFIGFILE', Settings.MangoHudCfgFile);
      finally
        Ini.Free;
      end;

      // Mirror to ~/.config/MangoHud/MangoHud.conf and Steam Flatpak in global mode
      if Settings.ActiveGameName = '' then
      begin
        GlobalMangoHudFile := IncludeTrailingPathDelimiter(GetMangoHudConfigDir()) + 'MangoHud.conf';
        CreateHostDirectory(ExtractFilePath(GlobalMangoHudFile));
        ConfigLines.SaveToFile(GlobalMangoHudFile);
        MirrorToSteamFlatpak(ConfigLines, 'fps_only');
      end;

      Result := True;
      Exit; // ← skip full config generation
    end;
    // ── end fps_only shortcut ─────────────────────────────────────────────────

    ConfigLines.Add('################### File Generated by Goverlay ' + Settings.Version + ' ' + Settings.Channel + ' ###################');
    ConfigLines.Add('legacy_layout=0');
    ConfigLines.Add('');

    // ============= VISUAL TAB =============

    // HUD Title
    if Settings.HudTitle <> '' then
      ConfigLines.Add('custom_text_center=' + Settings.HudTitle);

    // Orientation
    if Settings.Horizontal then
      ConfigLines.Add('horizontal');

    // Background alpha
    ConfigLines.Add('background_alpha=' + FormatFloat('0.0', Settings.TranspPosition / 10));

    // Border type (round corners)
    if Settings.RoundCorners then
    begin
      if Settings.RoundCornerRadius > 0 then
        ConfigLines.Add('round_corners=' + IntToStr(Settings.RoundCornerRadius))
      else
        ConfigLines.Add('round_corners=10');
    end
    else
      ConfigLines.Add('round_corners=0');

    // Background color
    ConfigLines.Add('background_color=' + ColorToHTMLColor(Settings.HudBackgroundColor));

    // Font file
    if Settings.FontText <> '' then
    begin
      // Search in all standard font directories (including Flatpak)
      FontDirs := GetStandardFontDirectories;
      try
        for FontDir in FontDirs do
        begin
          if DirectoryExists(FontDir) then
          begin
            TempFiles := FindAllFiles(FontDir, Settings.FontText, True);
            try
              if TempFiles.Count > 0 then
              begin
                FontPath := TempFiles[0];
                ConfigLines.Add('font_file=' + FontPath);
                Break; // Found the font, stop searching
              end;
            finally
              TempFiles.Free;
            end;
          end;
        end;
      finally
        FontDirs.Free;
      end;
    end;

    // Font size
    ConfigLines.Add('font_size=' + IntToStr(Settings.FontSize));

    // Font color
    ConfigLines.Add('text_color=' + ColorToHTMLColor(Settings.FontColor));

    // Position
    if Settings.Position <> '' then
      ConfigLines.Add('position=' + Settings.Position);

    // Offset X / Y
    if Settings.OffsetX <> 0 then
      ConfigLines.Add('offset_x=' + IntToStr(Settings.OffsetX));
    if Settings.OffsetY <> 0 then
      ConfigLines.Add('offset_y=' + IntToStr(Settings.OffsetY));

    if Settings.ToggleHudKey <> '' then
      ConfigLines.Add('toggle_hud=' + Settings.ToggleHudKey);

    // Hide HUD
    AddIfTrue(Settings.HideHud, 'no_display');

    // HUD compact
    AddIfTrue(Settings.HudCompact, 'hud_compact');

    // HUD no outer margins
    AddIfTrue(Settings.HudNoMargin, MANGO_FLAG_HUD_NO_MARGIN);

    // Text outline
    AddIfTrue(Settings.TextOutline, MANGO_FLAG_TEXT_OUTLINE);

    // Horizontal Stretch
    if Settings.HorizontalStretch then
      ConfigLines.Add(MANGO_KEY_HORIZONTAL_STRETCH + '=0');

    // GPU selection. A single GPU is written as its PCI address: gpu_list
    // indexes follow MangoHud's render-node order, which differs from the
    // lspci order shown in GOverlay and changes with driver load order.
    if Settings.PciDevIndex <> -1 then
    begin
      if Settings.PciDevText = MANGO_PCIDEV_BOTH_GPUS then
        ConfigLines.Add(MANGO_KEY_GPU_LIST + '=0,1')
      else if Trim(Settings.PciDevAddr) <> '' then
        ConfigLines.Add(MANGO_KEY_PCI_DEV + '=' + NormalizePciAddr(Settings.PciDevAddr))
      else
        // Address unknown (lspci unavailable): keep the previous behaviour
        ConfigLines.Add(MANGO_KEY_GPU_LIST + '=' + IntToStr(Settings.PciDevIndex));
    end;

    // Table columns
    ConfigLines.Add('table_columns=' + Settings.TableColumns);

    // ============= METRICS TAB - GPU =============

    // GPU text
    if Settings.GpuText <> '' then
      ConfigLines.Add('gpu_text=' + Settings.GpuText);

    // GPU stats
    AddIfTrue(Settings.GpuAvgLoad, 'gpu_stats');

    // GPU load color change
    if Settings.GpuLoadColorChecked then
    begin
      ConfigLines.Add('gpu_load_change');
      ConfigLines.Add('gpu_load_value=50,90');
      ConfigLines.Add('gpu_load_color=' + ColorToHTMLColor(Settings.GpuLoadColors[0]) + ',' +
                      ColorToHTMLColor(Settings.GpuLoadColors[1]) + ',' +
                      ColorToHTMLColor(Settings.GpuLoadColors[2]));
    end;

    // VRAM
    AddIfTrue(Settings.VramUsage, 'vram');
    if Settings.VramUsage then
      ConfigLines.Add('vram_color=' + ColorToHTMLColor(Settings.VramColor));

    // GPU frequency
    AddIfTrue(Settings.GpuFreq, 'gpu_core_clock');

    // GPU memory frequency
    AddIfTrue(Settings.GpuMemFreq, 'gpu_mem_clock');

    // GPU temperatures
    AddIfTrue(Settings.GpuTemp, 'gpu_temp');
    AddIfTrue(Settings.GpuMemTemp, 'gpu_mem_temp');
    AddIfTrue(Settings.GpuJuncTemp, 'gpu_junction_temp');

    // GPU fan
    AddIfTrue(Settings.GpuFan, 'gpu_fan');

    // GPU power
    AddIfTrue(Settings.GpuPower, 'gpu_power');

    // GPU power limit
    AddIfTrue(Settings.GpuPowerLimit, 'gpu_power_limit');

    // GPU efficiency
    AddIfTrue(Settings.GpuEfficiency, 'gpu_efficiency');

    // Flip efficiency (Joules / Frame mode)
    if Settings.GpuFramesJouleCaption = MANGO_CAPTION_JOULES_PER_FRAME then
      ConfigLines.Add('flip_efficiency');

    // GPU voltage
    AddIfTrue(Settings.GpuVoltage, 'gpu_voltage');

    // GPU throttling
    AddIfTrue(Settings.GpuThrottling, 'throttling_status');
    AddIfTrue(Settings.GpuThrottlingGraph, 'throttling_status_graph');

    // GPU model
    AddIfTrue(Settings.GpuModel, 'gpu_name');

    // Vulkan driver
    AddIfTrue(Settings.VulkanDriver, 'vulkan_driver');

    // GPU color
    if Settings.GpuAvgLoad then
      ConfigLines.Add('gpu_color=' + ColorToHTMLColor(Settings.GpuColor));

    // ============= METRICS TAB - CPU =============

    // CPU text
    if Settings.CpuText <> '' then
      ConfigLines.Add('cpu_text=' + Settings.CpuText);

    // CPU stats
    AddIfTrue(Settings.CpuAvgLoad, 'cpu_stats');

    // CPU core load
    AddIfTrue(Settings.CpuLoadCore, 'core_load');

    // Core load type (bars)
    if Settings.CoreLoadTypeCaption = MANGO_CAPTION_CORE_GRAPH then
      ConfigLines.Add('core_bars');

    // CPU load color change
    if Settings.CpuLoadColorChecked then
    begin
      ConfigLines.Add('cpu_load_change');
      ConfigLines.Add('cpu_load_value=50,90');
      ConfigLines.Add('cpu_load_color=' + ColorToHTMLColor(Settings.CpuLoadColors[0]) + ',' +
                      ColorToHTMLColor(Settings.CpuLoadColors[1]) + ',' +
                      ColorToHTMLColor(Settings.CpuLoadColors[2]));
    end;

    // CPU frequency
    AddIfTrue(Settings.CpuFreq, 'cpu_mhz');

    // CPU temperature
    AddIfTrue(Settings.CpuTemp, 'cpu_temp');

    // CPU power
    AddIfTrue(Settings.CpuPower, 'cpu_power');

    // CPU efficiency
    AddIfTrue(Settings.CpuEfficiency, 'cpu_efficiency');

    // CPU core type
    AddIfTrue(Settings.CpuCoreType, 'core_type');

    // CPU color
    if Settings.CpuAvgLoad then
      ConfigLines.Add('cpu_color=' + ColorToHTMLColor(Settings.CpuColor));

    // ============= METRICS TAB - MEMORY/IO =============

    // I/O stats
    if Settings.DiskIo then
    begin
      ConfigLines.Add('io_read');
      ConfigLines.Add('io_write');
      ConfigLines.Add('io_color=' + ColorToHTMLColor(Settings.IoColor));
    end;

    // Swap
    AddIfTrue(Settings.SwapUsage, 'swap');

    // RAM
    if Settings.RamUsage then
    begin
      ConfigLines.Add('ram');
      ConfigLines.Add('ram_color=' + ColorToHTMLColor(Settings.RamColor));
    end;

    // RAM temperature
    AddIfTrue(Settings.RamTemp, 'ram_temp');

    // Process memory
    AddIfTrue(Settings.ProcMem, 'procmem');

    // Process VRAM
    AddIfTrue(Settings.ProcVram, 'proc_vram');

    // ============= METRICS TAB - GRAPHS =============
    GraphsList := TStringList.Create;
    try
      if Settings.GraphGpuLoad and Settings.GpuAvgLoad then
        GraphsList.Add('gpu_load');
      if Settings.GraphCpuLoad and Settings.CpuAvgLoad then
        GraphsList.Add('cpu_load');
      if Settings.GraphGpuTemp and Settings.GpuTemp then
        GraphsList.Add('gpu_temp');
      if Settings.GraphCpuTemp and Settings.CpuTemp then
        GraphsList.Add('cpu_temp');
      if Settings.GraphGpuCoreClock and Settings.GpuFreq then
        GraphsList.Add('gpu_core_clock');
      if Settings.GraphGpuMemClock and Settings.GpuMemFreq then
        GraphsList.Add('gpu_mem_clock');
      if Settings.GraphVram and Settings.VramUsage then
        GraphsList.Add('vram');
      if Settings.GraphRam and Settings.RamUsage then
        GraphsList.Add('ram');

      if GraphsList.Count > 0 then
      begin
        GraphsList.Delimiter := ',';
        GraphsList.StrictDelimiter := True;
        ConfigLines.Add('graphs=' + GraphsList.DelimitedText);
      end;
    finally
      GraphsList.Free;
    end;

    // ============= METRICS TAB - OTHER =============

    // Battery
    if Settings.Battery then
    begin
      ConfigLines.Add('battery');
      ConfigLines.Add('battery_color=' + ColorToHTMLColor(Settings.BatteryColor));
    end;
    AddIfTrue(Settings.BatteryWatt, 'battery_watt');
    AddIfTrue(Settings.BatteryTime, 'battery_time');

    // Device battery
    if Settings.Device then
    begin
      ConfigLines.Add('device_battery=gamepad');
      ConfigLines.Add('device_battery_icon');
    end;

    // FPS
    AddIfTrue(Settings.Fps, 'fps');

    // FPS metrics (avg)
    if Settings.FpsAvg then
    begin
      if Settings.FpsAvgCaption = MANGO_CAPTION_FPS_1PCT_LOW then
        ConfigLines.Add('fps_metrics=avg,0.01')
      else
        ConfigLines.Add('fps_metrics=avg,0.001');
    end;

    // Frame timing
    if Settings.FrametimeGraph then
    begin
      ConfigLines.Add('frame_timing');
      if Settings.FrametimeDetailed then
        ConfigLines.Add('frame_timing_detailed');
      ConfigLines.Add('frametime_color=' + ColorToHTMLColor(Settings.FrametimeGraphColor));
    end;

    // Histogram
    if Settings.FrametimeTypeCaption = MANGO_CAPTION_FRAMETIME_HIST then
      ConfigLines.Add('histogram');

    // Frame count
    AddIfTrue(Settings.FrameCount, 'frame_count');

    // Engine
    if Settings.EngineVersion then
      ConfigLines.Add('engine_version');
    ConfigLines.Add('engine_color=' + ColorToHTMLColor(Settings.EngineColor));
    AddIfTrue(Settings.EngineShort, 'engine_short_names');

    // Arch
    AddIfTrue(Settings.Arch, 'arch');

    // Wine
    if Settings.Wine then
    begin
      ConfigLines.Add('wine');
      ConfigLines.Add('wine_color=' + ColorToHTMLColor(Settings.WineColor));
    end;

    // Winesync
    AddIfTrue(Settings.Winesync, 'winesync');

    // DX API
    AddIfTrue(Settings.DxApi, MANGO_FLAG_DX_API);

    // ============= PERFORMANCE TAB =============

    // Show FPS limit
    AddIfTrue(Settings.ShowFpsLim, 'show_fps_limit');

    // FPS limit method
    case Settings.FpsLimMetItemIndex of
      0: ConfigLines.Add('fps_limit_method=late');
      1: ConfigLines.Add('fps_limit_method=early');
    end;

    if Settings.FpsLimToggleText <> '' then
      ConfigLines.Add('toggle_fps_limit=' + Settings.FpsLimToggleText);

    // FPS limits (from edit field)
    if Settings.FpsLimitText <> '' then
      ConfigLines.Add('fps_limit=' + Settings.FpsLimitText)
    else
      ConfigLines.Add('fps_limit=0');

    // Resolution
    AddIfTrue(Settings.Resolution, 'resolution');

    // Refresh rate
    AddIfTrue(Settings.RefreshRate, 'refresh_rate');

    // FCAT
    AddIfTrue(Settings.Fcat, 'fcat');

    // FEX Stats
    AddIfTrue(Settings.FexStats, 'fex_stats');

    // FSR
    AddIfTrue(Settings.Fsr, 'fsr');

    // HDR
    AddIfTrue(Settings.Hdr, 'hdr');

    // VPS (present mode)
    AddIfTrue(Settings.Vps, 'present_mode');

    // Fahrenheit
    AddIfTrue(Settings.Fahrenheit, 'temp_fahrenheit');

    // Gamemode
    AddIfTrue(Settings.GamemodeStatus, 'gamemode');

    // vkBasalt status
    AddIfTrue(Settings.VkbasaltStatus, 'vkbasalt');

    // VSync
    case Settings.VsyncItemIndex of
      0: ConfigLines.Add('vsync=0');
      1: ConfigLines.Add('vsync=1');
      2: ConfigLines.Add('vsync=2');
      3: ConfigLines.Add('vsync=3');
    end;

    // GL VSync
    case Settings.GlvsyncItemIndex of
      0: ConfigLines.Add('gl_vsync=-1');
      1: ConfigLines.Add('gl_vsync=0');
      2: ConfigLines.Add('gl_vsync=n');
      3: ConfigLines.Add('gl_vsync=1');
    end;

    // Filters
    case Settings.FilterItemIndex of
      1: ConfigLines.Add('bicubic');
      2: ConfigLines.Add('trilinear');
      3: ConfigLines.Add('retro');
    end;

    // AF filter
    if Settings.AfPosition > 0 then
      ConfigLines.Add('af=' + IntToStr(Settings.AfPosition));

    // Mipmap filter
    if Settings.MipmapPosition > 0 then
      ConfigLines.Add('picmip=' + IntToStr(Settings.MipmapPosition));

    // FPS color change
    if Settings.FpsColorChecked then
    begin
      ConfigLines.Add('fps_color_change');
      ConfigLines.Add('fps_color=' + ColorToHTMLColor(Settings.FpsColors[0]) + ',' +
                      ColorToHTMLColor(Settings.FpsColors[1]) + ',' +
                      ColorToHTMLColor(Settings.FpsColors[2]));
      ConfigLines.Add('fps_value=' + IntToStr(Settings.FpsColorValues[0]) + ',' + IntToStr(Settings.FpsColorValues[1]));
    end;

    // ============= EXTRAS TAB =============

    // Distro info
    if Settings.DistroInfo then
    begin
      ConfigLines.Add('custom_text=-');
      ConfigLines.Add('exec=cat ' + TConfigManager.GetDistroFile);
      ConfigLines.Add('custom_text=-');
      ConfigLines.Add('exec=uname -r');
    end;

    // Display server
    AddIfTrue(Settings.DisplayServer, 'display_server');

    // Time
    if Settings.Time then
    begin
      ConfigLines.Add('time');
      ConfigLines.Add('time_no_label');
      if Trim(Settings.TimeFormat) <> '' then
        ConfigLines.Add('time_format=' + Trim(Settings.TimeFormat))
      else
        ConfigLines.Add('time_format=%T');
    end;

    // HUD version
    AddIfTrue(Settings.HudVersion, 'version#');

    // Media player
    if Settings.Media then
    begin
      ConfigLines.Add('media_player');
      ConfigLines.Add('media_player_color=' + ColorToHTMLColor(Settings.MediaColor));
    end;

    // Network
    if Settings.Network and (Settings.NetworkInterfaceText <> '') then
      ConfigLines.Add('network=' + Settings.NetworkInterfaceText);

    // Log folder (XDG-compliant data directory)
    if Settings.LogFolder <> '' then
    begin
      if not DirectoryExists(Settings.LogFolder) then
        try ForceDirectories(Settings.LogFolder); except end;
      ConfigLines.Add('output_folder=' + Settings.LogFolder);
    end;

    // Log duration
    if Settings.Duration > 0 then
      ConfigLines.Add('log_duration=' + IntToStr(Settings.Duration));

    // Log delay (autostart)
    if Settings.Delay > 0 then
      ConfigLines.Add('autostart_log=' + IntToStr(Settings.Delay));

    // Log interval
    if Settings.Interval > 0 then
      ConfigLines.Add('log_interval=' + IntToStr(Settings.Interval));

    if Settings.LogToggleText <> '' then
      ConfigLines.Add('toggle_logging=' + Settings.LogToggleText);

    // Log versioning
    AddIfTrue(Settings.Versioning, 'log_versioning');

    // Auto upload
    AddIfTrue(Settings.AutoUpload, 'upload_logs');

    // Blacklist
    BlacklistFile := TConfigManager.GetBlacklistFile;
    BlacklistLines := TStringList.Create;
    try
      if not FileExists(BlacklistFile) then
      begin
        for i := Low(DEFAULT_BLACKLIST) to High(DEFAULT_BLACKLIST) do
          BlacklistLines.Add(DEFAULT_BLACKLIST[i]);
        ForceDirectories(ExtractFilePath(BlacklistFile));
        BlacklistLines.SaveToFile(BlacklistFile);
      end
      else
        BlacklistLines.LoadFromFile(BlacklistFile);

      if BlacklistLines.Count > 0 then
      begin
        BlacklistVar := 'blacklist=' + BlacklistLines[0];
        for i := 1 to BlacklistLines.Count - 1 do
          BlacklistVar := BlacklistVar + ',' + BlacklistLines[i];
        ConfigLines.Add(BlacklistVar);
      end;
    finally
      BlacklistLines.Free;
    end;

    // Save to active config file (game-specific or global)
    ConfigLines.SaveToFile(Settings.MangoHudCfgFile);

    // Update bgmod.conf: inject MANGOHUD_CONFIGFILE and ensure GOVERLAY_MANGOHUD is set (if not explicitly disabled)
    FGModFilePath := GetGameConfigDir(Settings.ActiveGameName) + 'bgmod.conf';
    ForceDirectories(ExtractFilePath(FGModFilePath));
    Ini := TIniFile.Create(FGModFilePath);
    try
      if Ini.ReadString('Config', 'GOVERLAY_MANGOHUD', '') <> '0' then
        Ini.WriteString('Config', 'GOVERLAY_MANGOHUD', '1');
      if TConfigManager.HasSavedMangoHudEngine and (TConfigManager.GetMangoHudEngine(False) = mheNext) then
        Ini.WriteString('Config', 'GOVERLAY_MANGOHUD_BACKEND', 'next')
      else
        Ini.WriteString('Config', 'GOVERLAY_MANGOHUD_BACKEND', 'classic');
      Ini.WriteString('Env', 'MANGOHUD_CONFIGFILE', Settings.MangoHudCfgFile);
    finally
      Ini.Free;
    end;

    // In global mode: also update system-wide ~/.config/MangoHud/MangoHud.conf and Steam Flatpak
    if Settings.ActiveGameName = '' then
    begin
      GlobalMangoHudFile := IncludeTrailingPathDelimiter(GetMangoHudConfigDir()) + 'MangoHud.conf';
      CreateHostDirectory(ExtractFilePath(GlobalMangoHudFile));
      ConfigLines.SaveToFile(GlobalMangoHudFile);
      MirrorToSteamFlatpak(ConfigLines, 'Configuration');
    end;

    Result := True;
  finally
    ConfigLines.Free;
  end;
end;

procedure EnsureDefaultConfigFiles(const GVersion, GChannel, VkbToggleKeyText: string);
var
  ConfigFilePath, ConfigDir: string;
  BlacklistFile: string;
  VkBasaltCfgFile: string;
  VkSumiFolder, VkSumiCfgFile: string;
  DefaultConfigContent: TStringList;
  FileLines: TStringList;
  i: Integer;
begin
  ConfigFilePath := IncludeTrailingPathDelimiter(GetMangoHudConfigDir()) + 'MangoHud.conf';
  ConfigDir := ExtractFilePath(ConfigFilePath);

  // check if directory exists (use CreateHostDirectory for Flatpak compatibility)
  if not DirectoryExists(ConfigDir) then
    CreateHostDirectory(ConfigDir);

  // check if files exists
  if not FileExists(ConfigFilePath) then
  begin
    // show notification
    SendNotification('Goverlay', 'No configuration files located, creating files and folders.', GetIconFile);

    // Create stock mangohud config
    DefaultConfigContent := TStringList.Create;
    try
      DefaultConfigContent.Text :=
        '################### File Generated by Goverlay ###################' + LineEnding +
        '' + LineEnding +
        'legacy_layout=0' + LineEnding +
        'background_alpha=0.6' + LineEnding +
        'round_corners=0' + LineEnding +
        'background_color=000000' + LineEnding +
        'font_size=24' + LineEnding +
        'text_color=FFFFFF' + LineEnding +
        'position=top-left' + LineEnding +
        'table_columns=3' + LineEnding +
        'gpu_text=GPU' + LineEnding +
        'gpu_stats' + LineEnding +
        'gpu_core_clock' + LineEnding +
        'gpu_mem_clock' + LineEnding +
        'gpu_temp' + LineEnding +
        'gpu_power' + LineEnding +
        'gpu_color=2E9762' + LineEnding +
        'cpu_text=CPU' + LineEnding +
        'cpu_stats' + LineEnding +
        'cpu_mhz' + LineEnding +
        'cpu_temp' + LineEnding +
        'cpu_power' + LineEnding +
        'cpu_color=2E97CB' + LineEnding +
        'vram' + LineEnding +
        'vram_color=AD64C1' + LineEnding +
        'ram' + LineEnding +
        'ram_color=C26693' + LineEnding +
        'battery' + LineEnding +
        'battery_color=00FF00' + LineEnding +
        'fps' + LineEnding +
        'frame_timing' + LineEnding +
        'frametime_color=00FF00' + LineEnding +
        'fps_limit_method=late' + LineEnding +
        'fps_limit=0' + LineEnding +
        'log_duration=30' + LineEnding +
        'autostart_log=0' + LineEnding +
        'log_interval=100';

      // save file content
      DefaultConfigContent.SaveToFile(ConfigFilePath);

      // also save to gameconfig/global/MangoHud.conf if not already present
      ConfigDir := GetGameConfigDir('');
      if not DirectoryExists(ConfigDir) then
        ForceDirectories(ConfigDir);
      if not FileExists(ConfigDir + 'MangoHud.conf') then
        DefaultConfigContent.SaveToFile(ConfigDir + 'MangoHud.conf');
    finally
      DefaultConfigContent.Free;
    end;
  end
  else
  begin
    // Ensure gameconfig/global/MangoHud.conf exists even if ~/.config/MangoHud/MangoHud.conf exists
    ConfigDir := GetGameConfigDir('');
    if not DirectoryExists(ConfigDir) then
      ForceDirectories(ConfigDir);
    if not FileExists(ConfigDir + 'MangoHud.conf') and FileExists(ConfigFilePath) then
      ExecuteShellCommand('cp ' + QuotedStr(ConfigFilePath) + ' ' + QuotedStr(ConfigDir + 'MangoHud.conf'));
  end;

  // Check directory  -  BLACKLIST
  BlacklistFile := TConfigManager.GetBlacklistFile;

  // make sure directory exists -  BLACKLIST
  ForceDirectories(ExtractFilePath(BlacklistFile));

  // Check if file exists and create default - BLACKLIST
  if not FileExists(BlacklistFile) then
  begin
    FileLines := TStringList.Create;
    try
      for i := Low(DEFAULT_BLACKLIST) to High(DEFAULT_BLACKLIST) do
        FileLines.Add(DEFAULT_BLACKLIST[i]);
      FileLines.SaveToFile(BlacklistFile);
    finally
      FileLines.Free;
    end;
  end;

  // Check vkbasalt directory with proper XDG and Flatpak support
  VkBasaltCfgFile := IncludeTrailingPathDelimiter(GetVkBasaltConfigDir()) + 'vkBasalt.conf';

  // make sure directory exists - VKBASALT (use CreateHostDirectory for Flatpak compatibility)
  CreateHostDirectory(ExtractFilePath(VkBasaltCfgFile));

  // Check if file exists and create default - VKBASALT
  if not FileExists(VkBasaltCfgFile) then
  begin
    SendNotification('Goverlay', 'No configuration files located for vkbasalt, creating files and folders.', GetIconFile);
    FileLines := TStringList.Create;
    try
      FileLines.Add('################### File Generated by Goverlay ###################');
      FileLines.Add('toggleKey = ' + VkbToggleKeyText);
      FileLines.Add('enableOnLaunch = True');

      FileLines.SaveToFile(VkBasaltCfgFile);
    finally
      FileLines.Free;
    end;
  end;

  // Check vkSumi directory with proper XDG and Flatpak support
  VkSumiFolder := IncludeTrailingPathDelimiter(GetVkSumiConfigDir());
  VkSumiCfgFile := VkSumiFolder + 'vkSumi.conf';

  // make sure directory exists - VKSUMI
  CreateHostDirectory(VkSumiFolder);

  // Check if file exists and create default - VKSUMI
  if not FileExists(VkSumiCfgFile) then
  begin
    FileLines := TStringList.Create;
    try
      FileLines.Add('################### File Generated by Goverlay ' + GVersion + ' ' + GChannel + ' ###################');
      FileLines.Add('# vkSumi color grading');
      FileLines.Add('#');
      FileLines.Add('enabled     = true');
      FileLines.Add('toggle_keys = Shift_R+F9    # in-game hotkey, X11 + XWayland (Wine/Proton)');
      FileLines.Add('');
      FileLines.Add('PER_GAME_CONFIG_CREATION = false');
      FileLines.Add('');
      FileLines.Add('# tone');
      FileLines.Add('brightness = 0.0');
      FileLines.Add('contrast   = 0.0');
      FileLines.Add('exposure   = 0.0');
      FileLines.Add('gamma      = 0.0');
      FileLines.Add('');
      FileLines.Add('# color');
      FileLines.Add('saturation = 0.0');
      FileLines.Add('vibrance   = 0.0');
      FileLines.Add('hue_deg    = 0.0');
      FileLines.Add('temperature = 0.0');
      FileLines.Add('tint       = 0.0');
      FileLines.Add('');
      FileLines.Add('# per-channel gain');
      FileLines.Add('red_gain   = 0.0');
      FileLines.Add('green_gain = 0.0');
      FileLines.Add('blue_gain  = 0.0');
      FileLines.Add('');
      FileLines.Add('# 3-band');
      FileLines.Add('shadows    = 0.0');
      FileLines.Add('midtones   = 0.0');
      FileLines.Add('highlights = 0.0');
      FileLines.SaveToFile(VkSumiCfgFile);
    finally
      FileLines.Free;
    end;
  end;
end;

end.
