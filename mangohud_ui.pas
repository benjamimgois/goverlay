unit mangohud_ui;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, process, Forms, Controls, Graphics, Dialogs, ExtCtrls, Math,
  StdCtrls, Buttons, Menus, LCLtype, Types, Grids, Spin, CheckLst,
  themeunit, constants, hintsunit, apputils, overlayunit, overlay_config, systemdetector, ComCtrls, overlay_utils,
  {$IFDEF LCLqt6}
  qt6,
  qtobjects,
  {$ELSE}
  qt5,
  {$ENDIF}
  qtwidgets, configkeys, toggle_switch;

type
  TTimeFormatApplyEvent = procedure(const AFormat: string) of object;

  { TMangoHudTimeFormatDialog }
  TMangoHudTimeFormatDialog = class(TForm)
  private
    FFormatEdit: TEdit;
    FPresetCombo: TComboBox;
    FPreviewLabel: TLabel;
    FUpdating: Boolean;
    FOnApply: TTimeFormatApplyEvent;
    procedure PresetComboChange(Sender: TObject);
    procedure FormatEditChange(Sender: TObject);
    procedure FormatEditEditingDone(Sender: TObject);
    procedure FormatEditKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure UpdatePreview;
    procedure DoApply;
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  public
    constructor Create(AOwner: TComponent; const AInitialFormat: string; AOnApply: TTimeFormatApplyEvent = nil); reintroduce;
    function GetFormatString: string;
  end;

  TSensorDialogEntry = record
    RawSelection: string;
    Id: string;
    CustomLabel: string;
    OptionsStr: string;
    DefaultLabel: string;
    SensorUnit: string;
    StatusText: string;
    ValueText: string;
    AlarmText: string;
    KindText: string;
    GroupName: string;
    StatusCode: string;
    RawValue: string;
    SourcePath: string;
    ErrnoStr: string;
    Checked: Boolean;
    WasSaved: Boolean;
    InCatalog: Boolean;
  end;

  THardwareSensorDialog = class(TForm)
  private
    FItems: array of TSensorDialogEntry;
    FVisibleIndices: array of Integer;
    FCatalogAvailable: Boolean;
    FStatusLabel: TLabel;
    FSearchEdit: TEdit;
    FCategoryCombo: TComboBox;
    FStatusCombo: TComboBox;
    FPresetCombo: TComboBox;
    FGrid: TStringGrid;
    FCurCheck, FMinCheck, FMaxCheck, FAvgCheck: TCheckBox;
    FAvgWindowCombo: TComboBox;
    FShowLimitsCheck, FShowAlarmsCheck, FShowUnavailCheck, FShowUnverifiedCheck, FDiagnosticsCheck: TCheckBox;
    FLayoutCombo: TComboBox;
    FColumnsSpin, FRowsSpin: TSpinEdit;
    FFpsEdit, FResetKeyEdit: TEdit;
    procedure ParseRawSelection(const ARaw: string; out AId, ALabel, AOptions: string);
    function BuildRawSelection(const AId, ALabel, AOptions: string): string;
    function ResolveSensorListExe: string;
    procedure LoadCatalogAndMerge(ASensorLines: TStrings; APreserveCurrent: Boolean);
    procedure PopulateCategoryCombo;
    function MatchesFilters(const Entry: TSensorDialogEntry): Boolean;
    procedure RebuildGrid(const ASelectId: string = '');
    procedure UpdateSummaryLabel;
    function SelectedMasterIndex: Integer;
    procedure SearchOrFilterChange(Sender: TObject);
    procedure RefreshClick(Sender: TObject);
    procedure PresetClick(Sender: TObject);
    procedure SelectVisibleClick(Sender: TObject);
    procedure GridMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure GridDblClick(Sender: TObject);
    procedure MoveClick(Sender: TObject);
    procedure RenameClick(Sender: TObject);
    procedure FormatClick(Sender: TObject);
    procedure FormResizeHandler(Sender: TObject);
  public
    constructor CreateDialog(AOwner: TComponent; ASensorLines: TStrings;
      ADiagnostics: Boolean; AMaxRows: Integer; const ALayout: string; AColumns: Integer;
      AShowCur, AShowMin, AShowMax, AShowAvg: Boolean; AAvgWindowMs: Integer;
      AShowLimits, AShowAlarms, AShowUnavail, AShowUnverified: Boolean;
      const AResetKey, AFpsOptions: string);
    procedure ExportTo(ASensorLines: TStrings; out ADiagnostics: Boolean;
      out AMaxRows: Integer; out ALayout: string; out AColumns: Integer;
      out AShowCur, AShowMin, AShowMax, AShowAvg: Boolean; out AAvgWindowMs: Integer;
      out AShowLimits, AShowAlarms, AShowUnavail, AShowUnverified: Boolean;
      out AResetKey, AFpsOptions: string);
    function ItemCount: Integer;
    function FindItemIndex(const AId: string): Integer;
    procedure SetItemChecked(AIndex: Integer; AChecked: Boolean);
    procedure ApplyPresetIndex(AIndex: Integer);
    property CatalogAvailable: Boolean read FCatalogAvailable;
  end;

  TMangoHudUiHelper = class
  private
    FForm: Tgoverlayform;
    FVisualToggles: TFPList;
    FPerfToggles: TFPList;
    FMetricsToggles: TFPList;
    FSensorLines: TStringList;
    FSensorDiagnostics: Boolean;
    FSensorMaxRows: Integer;
    FSensorLayout: string;
    FSensorColumns: Integer;
    FSensorShowCurrent: Boolean;
    FSensorShowMin: Boolean;
    FSensorShowMax: Boolean;
    FSensorShowAvg: Boolean;
    FSensorAvgWindowMs: Integer;
    FSensorShowLimits: Boolean;
    FSensorShowAlarms: Boolean;
    FSensorShowUnavailable: Boolean;
    FSensorShowUnverified: Boolean;
    FSensorShowTable: Boolean;
    FResetSensorMetricsKey: string;
    FResetFpsMetricsKey: string;
    FFpsMetricOptions: string;
    FSensorButton: TButton;
    FExtrasToggles: TFPList;
    FVisMonitorPaintBox: TPaintBox;
    FVisHoverAnchor: Integer;
    FframetimetypeLbl: TLabel;
    FFpsPresetLbl: TLabel;
    // When True, the active MangoHud config is the fps_only preset.
    // Any user control interaction (GenericControlChange/Click) clears this.
    FFpsOnly: Boolean;
    FBgAlphaPct: Integer;
    FLastNonZeroBgAlphaPct: Integer;
    FSyncingAlphaControls: Boolean;
    FTextAlphaPct: Integer;
    FSensorBgAlphaEnabled: Boolean;
    FSensorBgAlphaPct: Integer;
    FSyncingPosition: Boolean;
    FSyncingPreset: Boolean;
    FSyncingSectionControls: Boolean;
    FSyncingQuickStats: Boolean;
    FSyncingColors: Boolean;
    FSyncingPerfAdv: Boolean;
    // MangoHud-next state fields
    FSensorHeaderMode: string;
    FSensorUnitMode: string;
    FFpsDisplayMode: string;
    FFontScale: Double;
    FFontSizeSecondary: Integer;
    FHudDpiScale: Boolean;
    FSensorGroupFontSize: Integer;
    FSensorHeaderFontSize: Integer;
    FGraphFontSize: Integer;
    FBottomInfoVisible: Boolean;
    FSessionDuration: Boolean;
    FStatsPaused: Boolean;
    FResetStatsKey: string;
    FToggleStatsPauseKey: string;
    FToggleHudPositionKey: string;
    FResetNotification: Boolean;
    FFrametimeWidth: Integer;
    FFrametimeHeight: Integer;
    FFrametimeLineWidth: Double;
    FFrametimeBgAlphaPct: Integer;
    FFrametimeAxis: Boolean;
    FFrametimeAxisConfigured: Boolean;
    FFrametimeScaleMin: Double;
    FFrametimeScaleMax: Double;
    FFrametimeSamples: Integer;
    FHasSensorGroupColor, FHasSensorLabelColor, FHasSensorHeaderColor: Boolean;
    FHasSensorCurColor, FHasSensorMinColor, FHasSensorMaxColor, FHasSensorAvgColor: Boolean;
    FHasFpsValueColor, FHasFrametimeValueColor: Boolean;
    FStatusColorConfigured, FTextShadowColorConfigured: Boolean;
    procedure SetBgAlphaPercent(APct: Integer; AFromTrackBar: Boolean);
    procedure BgAlphaSpinChange(Sender: TObject);
    procedure TransparentBgToggleChange(Sender: TObject);
    procedure SepSensorBgToggleChange(Sender: TObject);
    procedure SensorBgAlphaSpinChange(Sender: TObject);
    procedure TextAlphaSpinChange(Sender: TObject);
    procedure PositionComboChange(Sender: TObject);
    procedure SyncPositionCombo;
    procedure LayoutPresetComboChange(Sender: TObject);
    procedure SensorStyleSpinChange(Sender: TObject);
    procedure HudCompactToggleChange(Sender: TObject);
    procedure SyncLayoutPresetCombo;
    procedure ColorPresetComboChange(Sender: TObject);
    procedure SyncColorPresetCombo;
    procedure ApplyUniformColorToSwatches(BaseTxt: TColor);
    procedure FontColorButtonChanged(Sender: TObject);
    procedure ColorSwatchChanged(Sender: TObject);
    procedure OpenColorPaletteDialog(Sender: TObject);
    procedure SensorHeaderModeComboChange(Sender: TObject);
    procedure SensorUnitModeComboChange(Sender: TObject);
    procedure FpsDisplayModeComboChange(Sender: TObject);
    procedure FpsMetricCheckChange(Sender: TObject);
    procedure SyncFpsMetricChecks;
    procedure FrametimeAdvControlChange(Sender: TObject);
    procedure StatsCtrlChange(Sender: TObject);
    procedure SensorDiagToggleChange(Sender: TObject);
    procedure SessionTimerToggleChange(Sender: TObject);
    procedure ShowSensorsToggleChange(Sender: TObject);
    procedure SensorQuickStatCheckChange(Sender: TObject);
    procedure ResetSensorEditChange(Sender: TObject);
    procedure ResetFpsEditChange(Sender: TObject);
    procedure SyncSensorQuickControls;
    procedure HudSectionToggleChange(Sender: TObject);
    procedure SyncHudSectionToggles;
    procedure ResetSensorState;
    procedure EditHardwareSensors(Sender: TObject);
    procedure ApplyTimeFormat(const AFormat: string);
    function GetActiveScreenAnchor: Integer;
    procedure SetActiveScreenAnchor(AAnchor: Integer);
    procedure UpdateMonitorVisuals;
    procedure VisMonitorPaintBoxPaint(Sender: TObject);
    procedure VisMonitorPaintBoxMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure VisMonitorPaintBoxMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure VisMonitorPaintBoxMouseLeave(Sender: TObject);
  public
    // Visual Tab Toggles
    FhudcompactToggle, FhorizontalstrechToggle, FhidehudToggle: TToggleSwitch;
    FtextoutlineToggle: TToggleSwitch;
    FtextshadowToggle, FTransparentBgToggle, FSepSensorBgToggle: TToggleSwitch;
    textoutlineCheckBox: TCheckBox;

    // Visual Tab Modular Layout (two columns)
    FVisAppearanceCard, FVisLayoutCard: TPanel;
    FVisTitleSec: TPanel;
    FVisTypographySec, FVisCanvasSec: TPanel;
    FVisScreenSec, FVisFlowSec, FVisSystemSec: TPanel;
    FVisTitleSubLbl: TLabel;
    FVisTypoSubLbl, FVisCanvasSubLbl: TLabel;
    FVisScreenSubLbl, FVisFlowSubLbl, FVisSystemSubLbl: TLabel;
    FVisHudTitleLbl, FVisFontFamilyLbl, FVisFontColorLbl, FVisFontSizeLbl: TLabel;
    FVisTextAlphaLbl, FVisTextAlphaPctLbl: TLabel;
    FVisTextShadowLbl, FVisOutlineStyleLbl, FVisOutlineThickLbl: TLabel;
    FVisSensorFontLbl, FSensorFontHintLbl: TLabel;
    FOutlineColorButton: TColorButton;
    FOutlineThickSpin: TFloatSpinEdit;
    FTextAlphaSpin, FSensorFontSizeSpin: TSpinEdit;
    FVisBgColorLbl, FVisBorderPillLbl, FVisAlphaLbl: TLabel;
    FVisTransparentBgLbl, FVisSepSensorBgLbl, FVisSensorBgPctLbl: TLabel;
    FBgAlphaSpin, FSensorBgAlphaSpin: TSpinEdit;
    FVisRadiusLbl, FVisNoMarginLbl: TLabel;
    FroundradiusvalueLabel: TLabel;
    FroundradiusTrackBar: TTrackBar;
    FhudnomarginToggle: TToggleSwitch;
    FVisOffsetXSubLbl, FVisOffsetYSubLbl: TLabel;
    FVisOrientPillLbl, FVisColumnsSubLbl: TLabel;
    FVisSensorSpacingLbl, FVisRowSpLbl, FVisColSpLbl, FVisGrpSpLbl: TLabel;
    FSensorRowSpSpin, FSensorColSpSpin, FSensorGrpSpSpin: TSpinEdit;
    FVisGpuBarLbl, FVisShortcutLbl: TLabel;
    FVisOrientPillBtn, FVisBorderPillBtn: TBitBtn;
    FVisPresetLbl, FVisPosLbl: TLabel;
    FLayoutPresetCombo, FPositionCombo: TComboBox;
    FColumnsMinusBtn, FColumnsPlusBtn: TBitBtn;
    FVisColumnsPaintBox: TPaintBox;
    FVisOutlineLbl, FVisStretchLbl, FVisCompactLbl, FVisHideLbl: TLabel;
    // Visual Tab MangoHud-next controls (granular fonts, DPI, header mode, pos key, colors)
    FVisColorPresetLbl: TLabel;
    FColorPresetCombo: TComboBox;
    FColorPaletteBtn: TBitBtn;
    FHudDpiScaleLbl: TLabel;
    FHudDpiScaleToggle: TToggleSwitch;
    FTextShadowColorBtn: TColorButton;
    FFontScaleLbl, FFontSizeSecLbl, FGraphFontLbl, FSensorGrpFontLbl, FSensorHdrFontLbl: TLabel;
    FFontScaleSpin: TFloatSpinEdit;
    FFontSizeSecSpin, FGraphFontSizeSpin, FSensorGrpFontSizeSpin, FSensorHdrFontSizeSpin: TSpinEdit;
    FVisHdrModeLbl, FVisUnitModeLbl: TLabel;
    FSensorHeaderModeCombo, FSensorUnitModeCombo: TComboBox;
    FVisPosToggleLbl: TLabel;
    FPosToggleCaptureBtn: TBitBtn;
    FSensorGroupColorLbl, FSensorHeaderColorLbl, FSensorLabelColorLbl: TLabel;
    FSensorCurColorLbl, FSensorMinColorLbl, FSensorMaxColorLbl, FSensorAvgColorLbl: TLabel;
    FFpsValueColorLbl, FFrametimeValueColorLbl, FStatusColorLbl: TLabel;
    FSensorGroupColorBtn, FSensorHeaderColorBtn, FSensorLabelColorBtn: TColorButton;
    FSensorCurColorBtn, FSensorMinColorBtn, FSensorMaxColorBtn, FSensorAvgColorBtn: TColorButton;
    FFpsValueColorBtn, FFrametimeValueColorBtn, FStatusColorBtn: TColorButton;

    // Performance Tab Toggles & Reset
    FfpsToggle, FfpsavgToggle, FshowfpslimToggle: TToggleSwitch;
    FframetimegraphToggle, FframetimedetailedToggle: TToggleSwitch;
    FvpsToggle, FftraceToggle, FframecountToggle, FfpscolorToggle: TToggleSwitch;
    FResetFpsLbl: TLabel;
    FResetFpsEdit: TEdit;
    FResetFpsCaptureBtn: TBitBtn;
    FFpsDisplayModeLbl: TLabel;
    FFpsDisplayModeCombo: TComboBox;
    FFpsMetricChecks: array[0..7] of TCheckBox;
    // Card 3: Frametime Graph Settings & Live Statistics Control
    FFtWidthLbl, FFtHeightLbl, FFtSamplesLbl, FFtLineWidthLbl, FFtBgAlphaLbl: TLabel;
    FFtScaleMinLbl, FFtScaleMaxLbl, FFtAxisLbl: TLabel;
    FFtWidthSpin, FFtHeightSpin, FFtSamplesSpin, FFtBgAlphaSpin: TSpinEdit;
    FFtLineWidthSpin, FFtScaleMinSpin, FFtScaleMaxSpin: TFloatSpinEdit;
    FFtAxisCheck: TCheckBox;
    FFtAxisToggle: TToggleSwitch;
    FResetStatsLbl, FToggleStatsPauseLbl: TLabel;
    FResetStatsEdit, FToggleStatsPauseEdit: TEdit;
    FResetStatsCaptureBtn, FToggleStatsPauseCaptureBtn: TBitBtn;
    FStatsPausedCheck, FResetNotifCheck: TCheckBox;
    FStatsPausedToggle, FResetNotifToggle: TToggleSwitch;

    // Metrics Tab Sub-Cards & Sensor Controls
    FGpuCoreSec, FGpuThermalSec, FGpuPowerSec, FGpuInfoSec: TPanel;
    FCpuCoreSec, FCpuThermalSec, FCpuMemSec: TPanel;
    FCpuStorageSec, FSensorControlSec: TPanel;
    FStorageLabel, FSensorControlTitleLbl: TLabel;
    FGpuTitleLbl, FCpuTitleLbl, FMemTitleLbl: TLabel;
    FShowSensorsCheck: TCheckBox;
    FShowSensorsToggle: TToggleSwitch;
    FSensorDiagCheck: TCheckBox;
    FSensorDiagToggle: TToggleSwitch;
    FSensorCurQuickCheck, FSensorMinQuickCheck, FSensorMaxQuickCheck, FSensorAvgQuickCheck: TCheckBox;
    FResetSensorLbl: TLabel;
    FResetSensorEdit: TEdit;
    FResetSensorCaptureBtn: TBitBtn;

    // Extras Tab Sub-Cards & HUD Section Bar
    FExtHudSectionsSec: TPanel;
    FExtHudSectionsLbl: TLabel;
    FSectionClassicCheck, FSectionSensorsCheck, FSectionFpsCheck, FSectionFrametimeCheck, FSectionBottomInfoCheck: TCheckBox;
    FSectionClassicToggle, FSectionSensorsToggle, FSectionFpsToggle, FSectionFrametimeToggle, FSectionBottomInfoToggle: TToggleSwitch;
    FSessionTimerCheck: TCheckBox;
    FSessionTimerToggle: TToggleSwitch;
    FExtPlatformSec, FExtWineSec, FExtGamingSec, FExtSessionSec: TPanel;
    FExtLogTimingsSec, FExtLogToolsSec: TPanel;
    FExtSysTitleLbl, FExtLogTitleLbl: TLabel;
    FExtPlatformLbl, FExtWineLbl, FExtGamingLbl, FExtSessionLbl: TLabel;
    FExtLogTimingsLbl, FExtLogToolsLbl: TLabel;
    FExtCustomCommandLbl, FExtTempUnitLbl: TLabel;
    FExtLogDurationSubLbl, FExtLogDelaySubLbl, FExtLogIntervalSubLbl: TLabel;
    FExtTempPillBtn: TBitBtn;

    // GPU Metric Toggles
    FgpuavgloadToggle, FgpuloadcolorToggle, FvramusageToggle, FgpufreqToggle, FgpumemfreqToggle: TToggleSwitch;
    FgputempToggle, FgpumemtempToggle, FgpujunctempToggle, FgpufanToggle: TToggleSwitch;
    FgpupowerToggle, FgpuvoltageToggle, FgputhrottlingToggle, FgputhrottlinggraphToggle, FgpuefficiencyToggle, FgpupowerlimitToggle: TToggleSwitch;
    FgpumodelToggle, FvulkandriverToggle, FprocvramToggle: TToggleSwitch;

    // CPU Metric Toggles
    FcpuavgloadToggle, FcpuloadcolorToggle, FcpuloadcoreToggle, FcpufreqToggle, FcpucoretypeToggle: TToggleSwitch;
    FcputempToggle, FcpupowerToggle, FcpuefficiencyToggle, FramtempToggle: TToggleSwitch;
    FramusageToggle, FdiskioToggle, FprocmemToggle, FswapusageToggle: TToggleSwitch;

    // Extras Tab Toggles
    FdistroinfoToggle, FrefreshrateToggle, FresolutionToggle, FdisplayserverToggle, FtimeToggle, FarchToggle: TToggleSwitch;
    FwineToggle, FengineversionToggle, FengineshortToggle, FwinesyncToggle, FdxapiToggle, FfexstatsToggle: TToggleSwitch;
    FhudversionToggle, FgamemodestatusToggle, FvkbasaltstatusToggle, FfcatToggle, FfsrToggle, FhdrToggle: TToggleSwitch;
    FbatteryToggle, FbatterywattToggle, FbatterytimeToggle, FdeviceToggle: TToggleSwitch;
    FmediaToggle, FnetworkToggle, FfahrenheitToggle: TToggleSwitch;
    FTimeFormat: string;
    FTimeConfigBtn: TBitBtn;
    FCustomConfigMenu: TPopupMenu;
    FCustomSaveItem: TMenuItem;
    FCustomLoadItem: TMenuItem;

    procedure TimeToggleChanged(Sender: TObject);
    procedure NetworkToggleChanged(Sender: TObject);
    procedure TimeConfigBtnClick(Sender: TObject);
    procedure ExtTempPillBtnClick(Sender: TObject);
    procedure CustomSaveMenuItemClick(Sender: TObject);
    procedure CustomLoadMenuItemClick(Sender: TObject);

    // fps_only preset flag accessor
    procedure SetFpsOnly(AValue: Boolean);

    constructor Create(AForm: Tgoverlayform);
    destructor Destroy; override;
    procedure BuildPresetsWrapper;
    procedure ShowCustomConfigMenu;
    function  FindPresetCard(ASender: TObject): TPanel;
    procedure UpdatePresetCardVisuals;
    procedure PresetCardPaint(Sender: TObject);
    procedure LimitSubCardPaint(Sender: TObject);
    procedure VkNemuFlowCardPaint(Sender: TObject);
    procedure PresetCardClick(Sender: TObject);
    procedure PresetCardMouseEnter(Sender: TObject);
    procedure PresetCardMouseLeave(Sender: TObject);
    procedure InitVisualTab;
    procedure ReflowVisualTab(AContentW, AContentH: Integer);
    procedure SyncVisualToggles;
    procedure HandleBgTrackBarChange;
    procedure VisToggleLabelClick(Sender: TObject);
    procedure VisOrientPillBtnClick(Sender: TObject);
    procedure VisBorderPillBtnClick(Sender: TObject);
    procedure RoundRadiusTrackBarChange(Sender: TObject);
    procedure SyncVisualPills;
    procedure SyncFlowGridVisibility;
    procedure VisColumnsPaintBoxPaint(Sender: TObject);
    procedure UpdateColumnsIndicator;
    procedure UpdateVisualCardTheme;
    procedure BuildFpsLimitEdit;
    procedure InitPerformanceTab;
    procedure ReflowPerformanceTab(AContentW, AContentH: Integer);
    procedure PerfScrollBoxResize(Sender: TObject);
    procedure SyncPerformanceToggles;
    procedure FrametimegraphCheckBoxChange(Sender: TObject);
    procedure UpdatePerfCardTheme;
    procedure InitMetricsTab;
    procedure ReflowMetricsTab(AContentW: Integer);
    procedure MtScrollBoxResize(Sender: TObject);
    procedure SyncMetricsToggles;
    procedure UpdateMetricsCardTheme;
    procedure RefreshFormatPills;
    procedure InitExtrasTab;
    procedure ReflowExtrasTab(AContentW: Integer);
    procedure ExtScrollBoxResize(Sender: TObject);
    procedure SyncExtrasToggles;
    procedure SyncAllToggles;
    procedure UpdateExtrasCardTheme;
    procedure LoadMangoHudConfig;
    procedure ResetMangoHudControls;
    procedure ResetMetricGraphs;
    procedure LoadMangoHudBoolFlag(const ATrimmedLine: string);
    procedure LoadMangoHudKeyValue(const AKey, AValue: string);
    procedure SaveMangoHudConfig;
    procedure MetricGraphClick(Sender: TObject);
    procedure ApplyCapturedResetKey(ATag: Integer; const AKeyStr: string);
    procedure SyncFpsMetricChecksFromQuickPill;
  end;

function HexToColor(const HexValue: string): TColor;

implementation

type
  Ptm = Pointer;

function c_time(tloc: Pointer): Int64; cdecl; external 'c' name 'time';
function c_localtime(const timer: PInt64): Ptm; cdecl; external 'c' name 'localtime';
function c_strftime(s: PChar; max: SizeUInt; const format: PChar; const tm: Ptm): SizeUInt; cdecl; external 'c' name 'strftime';

function FormatTimePreview(const AFormat: string): string;
var
  t: Int64;
  tmPtr: Ptm;
  buf: array[0..255] of Char;
  len: SizeUInt;
begin
  if Trim(AFormat) = '' then
    Exit('');
  t := c_time(nil);
  tmPtr := c_localtime(@t);
  if tmPtr = nil then
    Exit('');
  buf[0] := #0;
  len := c_strftime(buf, SizeOf(buf), PChar(AFormat), tmPtr);
  if len > 0 then
    SetString(Result, buf, len)
  else
    Result := '(invalid or unsupported format)';
end;

{ TMangoHudTimeFormatDialog }

constructor TMangoHudTimeFormatDialog.Create(AOwner: TComponent; const AInitialFormat: string; AOnApply: TTimeFormatApplyEvent = nil);
var
  IsLight: Boolean;
  HeaderPanel, PrevPanel: TPanel;
  TitleLabel, SubLabel, PresetLabel, FormatLabel, PrevTitle, HintLbl: TLabel;
begin
  inherited CreateNew(AOwner);
  FOnApply := AOnApply;
  IsLight := CurrentTheme = tmLight;
  Position := poMainFormCenter;
  Width := 460;
  Height := 240;
  BorderStyle := bsDialog;
  BorderIcons := [biSystemMenu];
  Caption := 'MangoHud - Time Format';
  Color := IfThen(IsLight, clWhite, RGBToColor(22, 26, 40));
  KeyPreview := True;
  OnKeyDown := @FormKeyDown;

  HeaderPanel := TPanel.Create(Self);
  HeaderPanel.Parent := Self;
  HeaderPanel.Align := alTop;
  HeaderPanel.Height := 52;
  HeaderPanel.BevelOuter := bvNone;
  HeaderPanel.Color := IfThen(IsLight, $00F2F2F2, RGBToColor(28, 34, 52));

  TitleLabel := TLabel.Create(HeaderPanel);
  TitleLabel.Parent := HeaderPanel;
  TitleLabel.Caption := 'Time Format Configuration';
  TitleLabel.Font.Style := [fsBold];
  TitleLabel.Font.Size := 11;
  TitleLabel.Font.Color := IfThen(IsLight, clBlack, clWhite);
  TitleLabel.Left := 16;
  TitleLabel.Top := 8;

  SubLabel := TLabel.Create(HeaderPanel);
  SubLabel.Parent := HeaderPanel;
  SubLabel.Caption := 'Select a preset or customize the std::put_time / strftime format string.';
  SubLabel.Font.Size := 8;
  SubLabel.Font.Color := IfThen(IsLight, $00606060, $00A0A0A0);
  SubLabel.Left := 16;
  SubLabel.Top := 30;

  PresetLabel := TLabel.Create(Self);
  PresetLabel.Parent := Self;
  PresetLabel.Caption := 'Preset:';
  PresetLabel.Font.Size := 9;
  PresetLabel.Font.Color := IfThen(IsLight, clBlack, clWhite);
  PresetLabel.Left := 16;
  PresetLabel.Top := 62;

  FPresetCombo := TComboBox.Create(Self);
  FPresetCombo.Parent := Self;
  FPresetCombo.Style := csDropDownList;
  FPresetCombo.Left := 16;
  FPresetCombo.Top := 80;
  FPresetCombo.Width := 428;
  FPresetCombo.Color := IfThen(IsLight, clWhite, RGBToColor(22, 26, 40));
  FPresetCombo.Font.Color := IfThen(IsLight, clBlack, clWhite);
  FPresetCombo.Items.Add('24-hour with seconds (%T) — Default');
  FPresetCombo.Items.Add('24-hour without seconds (%R)');
  FPresetCombo.Items.Add('12-hour AM/PM with seconds (%r)');
  FPresetCombo.Items.Add('12-hour AM/PM without seconds (%I:%M %p)');
  FPresetCombo.Items.Add('Date and 24-hour time (%d/%m/%Y %H:%M)');
  FPresetCombo.Items.Add('ISO 8601 date and time (%Y-%m-%d %H:%M:%S)');
  FPresetCombo.Items.Add('Custom format...');
  FPresetCombo.OnChange := @PresetComboChange;

  FormatLabel := TLabel.Create(Self);
  FormatLabel.Parent := Self;
  FormatLabel.Caption := 'Format string:';
  FormatLabel.Font.Size := 9;
  FormatLabel.Font.Color := IfThen(IsLight, clBlack, clWhite);
  FormatLabel.Left := 16;
  FormatLabel.Top := 112;

  FFormatEdit := TEdit.Create(Self);
  FFormatEdit.Parent := Self;
  FFormatEdit.Font.Name := 'DejaVu Sans Mono';
  FFormatEdit.Font.Size := 9;
  FFormatEdit.Left := 16;
  FFormatEdit.Top := 130;
  FFormatEdit.Width := 428;
  FFormatEdit.Color := IfThen(IsLight, clWhite, RGBToColor(22, 26, 40));
  FFormatEdit.Font.Color := IfThen(IsLight, clBlack, clWhite);
  FFormatEdit.Text := AInitialFormat;
  FFormatEdit.OnChange := @FormatEditChange;
  FFormatEdit.OnEditingDone := @FormatEditEditingDone;
  FFormatEdit.OnKeyDown := @FormatEditKeyDown;

  PrevPanel := TPanel.Create(Self);
  PrevPanel.Parent := Self;
  PrevPanel.BevelOuter := bvNone;
  PrevPanel.Left := 16;
  PrevPanel.Top := 164;
  PrevPanel.Width := 428;
  PrevPanel.Height := 34;
  PrevPanel.Color := IfThen(IsLight, $00E8E8E8, RGBToColor(16, 18, 28));

  PrevTitle := TLabel.Create(PrevPanel);
  PrevTitle.Parent := PrevPanel;
  PrevTitle.Caption := 'Preview:';
  PrevTitle.Font.Style := [fsBold];
  PrevTitle.Font.Size := 9;
  PrevTitle.Font.Color := IfThen(IsLight, clBlack, clWhite);
  PrevTitle.Left := 12;
  PrevTitle.Top := 9;

  FPreviewLabel := TLabel.Create(PrevPanel);
  FPreviewLabel.Parent := PrevPanel;
  FPreviewLabel.Font.Name := 'DejaVu Sans Mono';
  FPreviewLabel.Font.Style := [fsBold];
  FPreviewLabel.Font.Size := 10;
  FPreviewLabel.Font.Color := IfThen(IsLight, $00007A00, clLime);
  FPreviewLabel.Left := 75;
  FPreviewLabel.Top := 8;

  HintLbl := TLabel.Create(Self);
  HintLbl.Parent := Self;
  HintLbl.Caption := 'std::put_time reference: %T (HH:MM:SS), %R (HH:MM), %p (AM/PM), %d (day), %m (month), %Y (year)';
  HintLbl.Font.Size := 7;
  HintLbl.Font.Color := IfThen(IsLight, $00707070, $008E9CA8);
  HintLbl.Left := 16;
  HintLbl.Top := 204;

  FormatEditChange(FFormatEdit);
end;

procedure TMangoHudTimeFormatDialog.DoApply;
begin
  if Assigned(FOnApply) then
    FOnApply(GetFormatString);
end;

procedure TMangoHudTimeFormatDialog.FormatEditEditingDone(Sender: TObject);
begin
  if not FUpdating then
    DoApply;
end;

procedure TMangoHudTimeFormatDialog.FormatEditKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    DoApply;
    Key := 0;
  end;
end;

procedure TMangoHudTimeFormatDialog.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    ModalResult := mrCancel;
end;

procedure TMangoHudTimeFormatDialog.PresetComboChange(Sender: TObject);
begin
  if FUpdating then Exit;
  FUpdating := True;
  try
    case FPresetCombo.ItemIndex of
      0: FFormatEdit.Text := '%T';
      1: FFormatEdit.Text := '%R';
      2: FFormatEdit.Text := '%r';
      3: FFormatEdit.Text := '%I:%M %p';
      4: FFormatEdit.Text := '%d/%m/%Y %H:%M';
      5: FFormatEdit.Text := '%Y-%m-%d %H:%M:%S';
    end;
    UpdatePreview;
  finally
    FUpdating := False;
  end;
  if FPresetCombo.ItemIndex in [0..5] then
    DoApply;
end;

procedure TMangoHudTimeFormatDialog.FormatEditChange(Sender: TObject);
var
  Txt: string;
begin
  if FUpdating then Exit;
  FUpdating := True;
  try
    Txt := Trim(FFormatEdit.Text);
    if Txt = '%T' then
      FPresetCombo.ItemIndex := 0
    else if Txt = '%R' then
      FPresetCombo.ItemIndex := 1
    else if Txt = '%r' then
      FPresetCombo.ItemIndex := 2
    else if Txt = '%I:%M %p' then
      FPresetCombo.ItemIndex := 3
    else if Txt = '%d/%m/%Y %H:%M' then
      FPresetCombo.ItemIndex := 4
    else if Txt = '%Y-%m-%d %H:%M:%S' then
      FPresetCombo.ItemIndex := 5
    else
      FPresetCombo.ItemIndex := 6; // Custom format...
    UpdatePreview;
  finally
    FUpdating := False;
  end;
end;

procedure TMangoHudTimeFormatDialog.UpdatePreview;
var
  S: string;
begin
  S := FormatTimePreview(FFormatEdit.Text);
  if S <> '' then
    FPreviewLabel.Caption := S
  else
    FPreviewLabel.Caption := '(empty)';
end;

function TMangoHudTimeFormatDialog.GetFormatString: string;
begin
  Result := Trim(FFormatEdit.Text);
  if Result = '' then
    Result := '%T';
end;

constructor TMangoHudUiHelper.Create(AForm: Tgoverlayform);
begin
  FForm := AForm;
  FVisualToggles  := TFPList.Create;
  FPerfToggles    := TFPList.Create;
  FMetricsToggles := TFPList.Create;
  FSensorLines := TStringList.Create;
  FExtrasToggles  := TFPList.Create;
  FTimeFormat     := '%T';
  FBgAlphaPct     := 60;
  FLastNonZeroBgAlphaPct := 60;
  FSyncingAlphaControls := False;
  FTextAlphaPct   := 100;
  FSensorBgAlphaEnabled := False;
  FSensorBgAlphaPct := 50;
  FSyncingPosition := False;
  FSyncingPreset := False;
  FSyncingSectionControls := False;
  FSyncingQuickStats := False;
  FSyncingColors := False;
  FSyncingPerfAdv := False;
  ResetSensorState;
end;

procedure TMangoHudUiHelper.SetBgAlphaPercent(APct: Integer; AFromTrackBar: Boolean);
var
  FS: TFormatSettings;
begin
  if FSyncingAlphaControls then Exit;
  FSyncingAlphaControls := True;
  try
    APct := EnsureRange(APct, 0, 100);
    FBgAlphaPct := APct;
    if APct > 0 then
      FLastNonZeroBgAlphaPct := APct;
    FS := DefaultFormatSettings;
    FS.DecimalSeparator := '.';
    with FForm do
    begin
      if not AFromTrackBar then
        transpTrackBar.Position := EnsureRange(Round(APct / 10.0), 0, 10);
      if (APct mod 10) = 0 then
        alphavalueLabel.Caption := FormatFloat('0.0', APct / 100.0, FS)
      else
        alphavalueLabel.Caption := FormatFloat('0.00', APct / 100.0, FS);
    end;
    if Assigned(FBgAlphaSpin) and (FBgAlphaSpin.Value <> APct) then
      FBgAlphaSpin.Value := APct;
    if Assigned(FTransparentBgToggle) and (FTransparentBgToggle.Checked <> (APct = 0)) then
      FTransparentBgToggle.Checked := (APct = 0);
  finally
    FSyncingAlphaControls := False;
  end;
end;

procedure TMangoHudUiHelper.HandleBgTrackBarChange;
begin
  if FSyncingAlphaControls then Exit;
  SetBgAlphaPercent(FForm.transpTrackBar.Position * 10, True);
end;

procedure TMangoHudUiHelper.BgAlphaSpinChange(Sender: TObject);
begin
  if FSyncingAlphaControls or not Assigned(FBgAlphaSpin) then Exit;
  SetBgAlphaPercent(FBgAlphaSpin.Value, False);
  if not FForm.FLoadingConfig then
    FForm.GenericControlChange(Sender);
end;

procedure TMangoHudUiHelper.TransparentBgToggleChange(Sender: TObject);
begin
  if FSyncingAlphaControls or not Assigned(FTransparentBgToggle) then Exit;
  if FTransparentBgToggle.Checked then
    SetBgAlphaPercent(0, False)
  else if FLastNonZeroBgAlphaPct > 0 then
    SetBgAlphaPercent(FLastNonZeroBgAlphaPct, False)
  else
    SetBgAlphaPercent(60, False);
  if not FForm.FLoadingConfig then
    FForm.GenericControlChange(Sender);
end;

procedure TMangoHudUiHelper.SepSensorBgToggleChange(Sender: TObject);
begin
  if not Assigned(FSepSensorBgToggle) then Exit;
  FSensorBgAlphaEnabled := FSepSensorBgToggle.Checked;
  if Assigned(FSensorBgAlphaSpin) then
    FSensorBgAlphaSpin.Enabled := FSensorBgAlphaEnabled;
  if not FForm.FLoadingConfig then
    FForm.GenericControlChange(Sender);
end;

procedure TMangoHudUiHelper.SensorBgAlphaSpinChange(Sender: TObject);
begin
  if not Assigned(FSensorBgAlphaSpin) then Exit;
  FSensorBgAlphaPct := EnsureRange(FSensorBgAlphaSpin.Value, 0, 100);
  if not FForm.FLoadingConfig then
    FForm.GenericControlChange(Sender);
end;

procedure TMangoHudUiHelper.TextAlphaSpinChange(Sender: TObject);
begin
  if not Assigned(FTextAlphaSpin) then Exit;
  FTextAlphaPct := EnsureRange(FTextAlphaSpin.Value, 0, 100);
  if not FForm.FLoadingConfig then
    FForm.GenericControlChange(Sender);
end;

procedure TMangoHudUiHelper.SyncPositionCombo;
begin
  if FSyncingPosition or not Assigned(FPositionCombo) then Exit;
  FSyncingPosition := True;
  try
    FPositionCombo.ItemIndex := EnsureRange(GetActiveScreenAnchor, 0, FPositionCombo.Items.Count - 1);
  finally
    FSyncingPosition := False;
  end;
end;

procedure TMangoHudUiHelper.PositionComboChange(Sender: TObject);
begin
  if FSyncingPosition or not Assigned(FPositionCombo) then Exit;
  if FPositionCombo.ItemIndex >= 0 then
    SetActiveScreenAnchor(FPositionCombo.ItemIndex);
end;

procedure TMangoHudUiHelper.SyncLayoutPresetCombo;
var
  FontVal, HudFontVal, RowVal, ColVal, GrpVal: Integer;
  ScaleVal: Double;
  IsCompact: Boolean;
begin
  if FSyncingPreset or not Assigned(FLayoutPresetCombo) then Exit;
  if not (Assigned(FSensorFontSizeSpin) and Assigned(FSensorRowSpSpin) and
          Assigned(FSensorColSpSpin) and Assigned(FSensorGrpSpSpin)) then Exit;
  FSyncingPreset := True;
  try
    HudFontVal := FForm.fontsizeTrackBar.Position;
    FontVal := FSensorFontSizeSpin.Value;
    RowVal  := FSensorRowSpSpin.Value;
    ColVal  := FSensorColSpSpin.Value;
    GrpVal  := FSensorGrpSpSpin.Value;
    IsCompact := FForm.hudcompactCheckBox.Checked;
    ScaleVal := FFontScale;
    if (HudFontVal = 12) and (FontVal = 9) and (Abs(ScaleVal - 0.90) < 0.03) and
       (RowVal = 0) and (ColVal = 6) and (GrpVal = 2) and IsCompact and
       SameText(FSensorHeaderMode, 'block') and (not FBottomInfoVisible) then
      FLayoutPresetCombo.ItemIndex := 1 // Very Compact
    else if (HudFontVal = 13) and ((FontVal = 10) or (FontVal = 11)) and (RowVal <= 1) and
            (ColVal <= 8) and (GrpVal <= 4) and IsCompact then
      FLayoutPresetCombo.ItemIndex := 2 // Compact
    else if (HudFontVal = 24) and (FontVal = 13) and (RowVal = 2) and (ColVal = 12) and
            (GrpVal = 6) and (not IsCompact) then
      FLayoutPresetCombo.ItemIndex := 3 // Normal
    else if (HudFontVal >= 26) and (FontVal = 16) and (RowVal = 4) and (ColVal = 18) and
            (GrpVal = 10) and (not IsCompact) then
      FLayoutPresetCombo.ItemIndex := 4 // Large
    else
      FLayoutPresetCombo.ItemIndex := 0; // Custom
  finally
    FSyncingPreset := False;
  end;
end;

procedure TMangoHudUiHelper.LayoutPresetComboChange(Sender: TObject);
begin
  if FSyncingPreset or FForm.FLoadingConfig or FForm.FClosing or not Assigned(FLayoutPresetCombo) then Exit;
  FSyncingPreset := True;
  try
    case FLayoutPresetCombo.ItemIndex of
      1: // Very Compact
        begin
          FForm.fontsizeTrackBar.Position := 12;
          FForm.fontsizevalueLabel.Caption := '12px';
          FFontScale := 0.90;
          if Assigned(FFontScaleSpin) then FFontScaleSpin.Value := 0.90;
          if Assigned(FSensorFontSizeSpin) then FSensorFontSizeSpin.Value := 9;
          if Assigned(FSensorGrpFontSizeSpin) then FSensorGrpFontSizeSpin.Value := 0;
          if Assigned(FSensorHdrFontSizeSpin) then FSensorHdrFontSizeSpin.Value := 0;
          if Assigned(FGraphFontSizeSpin) then FGraphFontSizeSpin.Value := 0;
          FSensorGroupFontSize := 0; FSensorHeaderFontSize := 0; FGraphFontSize := 0;
          if Assigned(FSensorRowSpSpin) then FSensorRowSpSpin.Value := 0;
          if Assigned(FSensorColSpSpin) then FSensorColSpSpin.Value := 6;
          if Assigned(FSensorGrpSpSpin) then FSensorGrpSpSpin.Value := 2;
          FForm.hudcompactCheckBox.Checked := True;
          if Assigned(FhudcompactToggle) then FhudcompactToggle.SyncFromLinked;
          FSensorHeaderMode := 'block';
          if Assigned(FSensorHeaderModeCombo) then FSensorHeaderModeCombo.ItemIndex := 1;
          FSensorUnitMode := 'label';
          if Assigned(FSensorUnitModeCombo) then FSensorUnitModeCombo.ItemIndex := 0;
          FBottomInfoVisible := False;
          SyncHudSectionToggles;
        end;
      2: // Compact
        begin
          FForm.fontsizeTrackBar.Position := 13;
          FForm.fontsizevalueLabel.Caption := '13px';
          FFontScale := 0.95;
          if Assigned(FFontScaleSpin) then FFontScaleSpin.Value := 0.95;
          if Assigned(FSensorFontSizeSpin) then FSensorFontSizeSpin.Value := 10;
          if Assigned(FSensorGrpFontSizeSpin) then FSensorGrpFontSizeSpin.Value := 0;
          if Assigned(FSensorHdrFontSizeSpin) then FSensorHdrFontSizeSpin.Value := 0;
          if Assigned(FGraphFontSizeSpin) then FGraphFontSizeSpin.Value := 0;
          FSensorGroupFontSize := 0; FSensorHeaderFontSize := 0; FGraphFontSize := 0;
          if Assigned(FSensorRowSpSpin) then FSensorRowSpSpin.Value := 1;
          if Assigned(FSensorColSpSpin) then FSensorColSpSpin.Value := 8;
          if Assigned(FSensorGrpSpSpin) then FSensorGrpSpSpin.Value := 3;
          FForm.hudcompactCheckBox.Checked := True;
          if Assigned(FhudcompactToggle) then FhudcompactToggle.SyncFromLinked;
          FSensorHeaderMode := 'block';
          if Assigned(FSensorHeaderModeCombo) then FSensorHeaderModeCombo.ItemIndex := 1;
          FSensorUnitMode := 'label';
          if Assigned(FSensorUnitModeCombo) then FSensorUnitModeCombo.ItemIndex := 0;
          FBottomInfoVisible := False;
          SyncHudSectionToggles;
        end;
      3: // Normal
        begin
          FForm.fontsizeTrackBar.Position := 24;
          FForm.fontsizevalueLabel.Caption := '24px';
          FFontScale := 1.0;
          if Assigned(FFontScaleSpin) then FFontScaleSpin.Value := 1.0;
          if Assigned(FSensorFontSizeSpin) then FSensorFontSizeSpin.Value := 13;
          if Assigned(FSensorGrpFontSizeSpin) then FSensorGrpFontSizeSpin.Value := 0;
          if Assigned(FSensorHdrFontSizeSpin) then FSensorHdrFontSizeSpin.Value := 0;
          if Assigned(FGraphFontSizeSpin) then FGraphFontSizeSpin.Value := 0;
          FSensorGroupFontSize := 0; FSensorHeaderFontSize := 0; FGraphFontSize := 0;
          if Assigned(FSensorRowSpSpin) then FSensorRowSpSpin.Value := 2;
          if Assigned(FSensorColSpSpin) then FSensorColSpSpin.Value := 12;
          if Assigned(FSensorGrpSpSpin) then FSensorGrpSpSpin.Value := 6;
          FForm.hudcompactCheckBox.Checked := False;
          if Assigned(FhudcompactToggle) then FhudcompactToggle.SyncFromLinked;
          FSensorHeaderMode := 'group';
          if Assigned(FSensorHeaderModeCombo) then FSensorHeaderModeCombo.ItemIndex := 0;
          FBottomInfoVisible := True;
          SyncHudSectionToggles;
        end;
      4: // Large
        begin
          FForm.fontsizeTrackBar.Position := 28;
          FForm.fontsizevalueLabel.Caption := '28px';
          FFontScale := 1.15;
          if Assigned(FFontScaleSpin) then FFontScaleSpin.Value := 1.15;
          if Assigned(FSensorFontSizeSpin) then FSensorFontSizeSpin.Value := 16;
          if Assigned(FSensorGrpFontSizeSpin) then FSensorGrpFontSizeSpin.Value := 0;
          if Assigned(FSensorHdrFontSizeSpin) then FSensorHdrFontSizeSpin.Value := 0;
          if Assigned(FGraphFontSizeSpin) then FGraphFontSizeSpin.Value := 0;
          FSensorGroupFontSize := 0; FSensorHeaderFontSize := 0; FGraphFontSize := 0;
          if Assigned(FSensorRowSpSpin) then FSensorRowSpSpin.Value := 4;
          if Assigned(FSensorColSpSpin) then FSensorColSpSpin.Value := 18;
          if Assigned(FSensorGrpSpSpin) then FSensorGrpSpSpin.Value := 10;
          FForm.hudcompactCheckBox.Checked := False;
          if Assigned(FhudcompactToggle) then FhudcompactToggle.SyncFromLinked;
          FSensorHeaderMode := 'group';
          if Assigned(FSensorHeaderModeCombo) then FSensorHeaderModeCombo.ItemIndex := 0;
          FBottomInfoVisible := True;
          SyncHudSectionToggles;
        end;
    else
      Exit;
    end;
  finally
    FSyncingPreset := False;
  end;
  FForm.GenericControlChange(Sender);
end;

procedure TMangoHudUiHelper.SensorStyleSpinChange(Sender: TObject);
begin
  if FSyncingPreset then Exit;
  if Assigned(FFontScaleSpin) then FFontScale := EnsureRange(FFontScaleSpin.Value, 0.5, 3.0);
  if Assigned(FFontSizeSecSpin) then FFontSizeSecondary := FFontSizeSecSpin.Value;
  if Assigned(FSensorGrpFontSizeSpin) then FSensorGroupFontSize := FSensorGrpFontSizeSpin.Value;
  if Assigned(FSensorHdrFontSizeSpin) then FSensorHeaderFontSize := FSensorHdrFontSizeSpin.Value;
  if Assigned(FGraphFontSizeSpin) then FGraphFontSize := FGraphFontSizeSpin.Value;
  if Assigned(FHudDpiScaleToggle) then FHudDpiScale := FHudDpiScaleToggle.Checked;
  SyncLayoutPresetCombo;
  if not (FForm.FLoadingConfig or FForm.FClosing) then
    FForm.GenericControlChange(Sender);
end;

procedure TMangoHudUiHelper.HudCompactToggleChange(Sender: TObject);
begin
  if FSyncingPreset then Exit;
  SyncLayoutPresetCombo;
  if not (FForm.FLoadingConfig or FForm.FClosing) then
    FForm.GenericControlChange(Sender);
end;

procedure TMangoHudUiHelper.SyncColorPresetCombo;
var
  AnyOverride, AllCoded: Boolean;
begin
  if FSyncingColors or not Assigned(FColorPresetCombo) then Exit;
  FSyncingColors := True;
  try
    AnyOverride := FHasSensorGroupColor or FHasSensorHeaderColor or FHasSensorLabelColor or
      FHasSensorCurColor or FHasSensorMinColor or FHasSensorMaxColor or FHasSensorAvgColor or
      FHasFpsValueColor or FHasFrametimeValueColor;
    AllCoded := FHasSensorGroupColor and FHasSensorHeaderColor and FHasSensorLabelColor and
      FHasSensorCurColor and FHasSensorMinColor and FHasSensorMaxColor and FHasSensorAvgColor and
      FHasFpsValueColor and FHasFrametimeValueColor and
      Assigned(FSensorCurColorBtn) and Assigned(FSensorMinColorBtn) and Assigned(FSensorMaxColorBtn) and
      (FSensorCurColorBtn.ButtonColor = TColor($00FFFFFF)) and
      (FSensorMinColorBtn.ButtonColor = TColor($00E6E15C)) and
      (FSensorMaxColorBtn.ButtonColor = TColor($00727BFF));
    if not AnyOverride then
      FColorPresetCombo.ItemIndex := 2 // Uniform (Inherit)
    else if AllCoded then
      FColorPresetCombo.ItemIndex := 1 // Color-Coded Stats
    else
      FColorPresetCombo.ItemIndex := 0; // Custom
  finally
    FSyncingColors := False;
  end;
end;

procedure TMangoHudUiHelper.ApplyUniformColorToSwatches(BaseTxt: TColor);
begin
  if Assigned(FSensorGroupColorBtn) then FSensorGroupColorBtn.ButtonColor := BaseTxt;
  if Assigned(FSensorHeaderColorBtn) then FSensorHeaderColorBtn.ButtonColor := BaseTxt;
  if Assigned(FSensorLabelColorBtn) then FSensorLabelColorBtn.ButtonColor := BaseTxt;
  if Assigned(FSensorCurColorBtn) then FSensorCurColorBtn.ButtonColor := BaseTxt;
  if Assigned(FSensorMinColorBtn) then FSensorMinColorBtn.ButtonColor := BaseTxt;
  if Assigned(FSensorMaxColorBtn) then FSensorMaxColorBtn.ButtonColor := BaseTxt;
  if Assigned(FSensorAvgColorBtn) then FSensorAvgColorBtn.ButtonColor := BaseTxt;
  if Assigned(FFpsValueColorBtn) then FFpsValueColorBtn.ButtonColor := BaseTxt;
  if Assigned(FFrametimeValueColorBtn) then FFrametimeValueColorBtn.ButtonColor := BaseTxt;
  if Assigned(FForm.gpuColorButton) then FForm.gpuColorButton.ButtonColor := BaseTxt;
  if Assigned(FForm.cpuColorButton) then FForm.cpuColorButton.ButtonColor := BaseTxt;
  if Assigned(FForm.vramColorButton) then FForm.vramColorButton.ButtonColor := BaseTxt;
  if Assigned(FForm.ramColorButton) then FForm.ramColorButton.ButtonColor := BaseTxt;
  if Assigned(FForm.iordrwColorButton) then FForm.iordrwColorButton.ButtonColor := BaseTxt;
  if Assigned(FForm.wineColorButton) then FForm.wineColorButton.ButtonColor := BaseTxt;
  if Assigned(FForm.engineColorButton) then FForm.engineColorButton.ButtonColor := BaseTxt;
  if Assigned(FForm.batteryColorButton) then FForm.batteryColorButton.ButtonColor := BaseTxt;
  if Assigned(FForm.mediaColorButton) then FForm.mediaColorButton.ButtonColor := BaseTxt;
end;

procedure TMangoHudUiHelper.FontColorButtonChanged(Sender: TObject);
begin
  if FSyncingColors or FForm.FLoadingConfig or FForm.FClosing then Exit;
  if Assigned(FColorPresetCombo) and (FColorPresetCombo.ItemIndex = 2) then
  begin
    FSyncingColors := True;
    try
      ApplyUniformColorToSwatches(FForm.fontColorButton.ButtonColor);
    finally
      FSyncingColors := False;
    end;
  end;
  FForm.GenericControlClick(Sender);
end;

procedure TMangoHudUiHelper.ColorPresetComboChange(Sender: TObject);
begin
  if FSyncingColors or FForm.FLoadingConfig or FForm.FClosing or not Assigned(FColorPresetCombo) then Exit;
  FSyncingColors := True;
  try
    case FColorPresetCombo.ItemIndex of
      1: // Color-Coded Stats
        begin
          FHasSensorGroupColor := True;
          FHasSensorHeaderColor := True;
          FHasSensorLabelColor := True;
          FHasSensorCurColor := True;
          FHasSensorMinColor := True;
          FHasSensorMaxColor := True;
          FHasSensorAvgColor := True;
          FHasFpsValueColor := True;
          FHasFrametimeValueColor := True;
          FStatusColorConfigured := True;
          FTextShadowColorConfigured := True;
          if Assigned(FSensorGroupColorBtn) then FSensorGroupColorBtn.ButtonColor := $0044AAFF; // #FFAA44
          if Assigned(FSensorHeaderColorBtn) then FSensorHeaderColorBtn.ButtonColor := $00B8A89A; // #9AA8B8
          if Assigned(FSensorLabelColorBtn) then FSensorLabelColorBtn.ButtonColor := $00EDE6E0; // #E0E6ED
          if Assigned(FSensorCurColorBtn) then FSensorCurColorBtn.ButtonColor := $00FFFFFF; // #FFFFFF
          if Assigned(FSensorMinColorBtn) then FSensorMinColorBtn.ButtonColor := $00E6E15C; // #5CE1E6
          if Assigned(FSensorMaxColorBtn) then FSensorMaxColorBtn.ButtonColor := $00727BFF; // #FF7B72
          if Assigned(FSensorAvgColorBtn) then FSensorAvgColorBtn.ButtonColor := $0060CCF2; // #F2CC60
          if Assigned(FFpsValueColorBtn) then FFpsValueColorBtn.ButtonColor := $008CE87C; // #7CE88C
          if Assigned(FFrametimeValueColorBtn) then FFrametimeValueColorBtn.ButtonColor := $00FFD264; // #64D2FF
          if Assigned(FStatusColorBtn) then FStatusColorBtn.ButtonColor := $008CE87C; // #7CE88C
          if Assigned(FTextShadowColorBtn) then FTextShadowColorBtn.ButtonColor := clBlack;
        end;
      2: // Uniform (Inherit)
        begin
          FHasSensorGroupColor := False;
          FHasSensorHeaderColor := False;
          FHasSensorLabelColor := False;
          FHasSensorCurColor := False;
          FHasSensorMinColor := False;
          FHasSensorMaxColor := False;
          FHasSensorAvgColor := False;
          FHasFpsValueColor := False;
          FHasFrametimeValueColor := False;
          FStatusColorConfigured := False;
          FTextShadowColorConfigured := False;
          ApplyUniformColorToSwatches(FForm.fontColorButton.ButtonColor);
          if Assigned(FStatusColorBtn) then FStatusColorBtn.ButtonColor := $008CE87C;
          if Assigned(FTextShadowColorBtn) then FTextShadowColorBtn.ButtonColor := clBlack;
        end;
    else
      Exit;
    end;
  finally
    FSyncingColors := False;
  end;
  FForm.GenericControlClick(Sender);
end;

procedure TMangoHudUiHelper.ColorSwatchChanged(Sender: TObject);
begin
  if FSyncingColors or FForm.FLoadingConfig or FForm.FClosing then Exit;
  if Sender = FSensorGroupColorBtn then FHasSensorGroupColor := True
  else if Sender = FSensorHeaderColorBtn then FHasSensorHeaderColor := True
  else if Sender = FSensorLabelColorBtn then FHasSensorLabelColor := True
  else if Sender = FSensorCurColorBtn then FHasSensorCurColor := True
  else if Sender = FSensorMinColorBtn then FHasSensorMinColor := True
  else if Sender = FSensorMaxColorBtn then FHasSensorMaxColor := True
  else if Sender = FSensorAvgColorBtn then FHasSensorAvgColor := True
  else if Sender = FFpsValueColorBtn then FHasFpsValueColor := True
  else if Sender = FFrametimeValueColorBtn then FHasFrametimeValueColor := True
  else if Sender = FStatusColorBtn then FStatusColorConfigured := True
  else if Sender = FTextShadowColorBtn then FTextShadowColorConfigured := True;
  SyncColorPresetCombo;
  FForm.GenericControlClick(Sender);
end;

procedure TMangoHudUiHelper.OpenColorPaletteDialog(Sender: TObject);
var
  Dlg: TForm;
  IsLight: Boolean;
  Checks: array[0..14] of TCheckBox;
  Swatches: array[0..14] of TColorButton;
  Labels: array[0..14] of string;
  CodedBtn, UniformBtn, OkBtn: TButton;
  i, RowY: Integer;
begin
  Labels[0]  := 'Base HUD Text Color (text_color)';
  Labels[1]  := 'Text Outline (text_outline_color)';
  Labels[2]  := 'Frametime Graph Line (frametime_color)';
  Labels[3]  := 'Engine / API Label (engine_color)';
  Labels[4]  := 'Sensor Group Titles (sensor_group_color)';
  Labels[5]  := 'Sensor Table Headers (sensor_header_color)';
  Labels[6]  := 'Sensor Labels (sensor_label_color)';
  Labels[7]  := 'Current Values (sensor_cur_color)';
  Labels[8]  := 'Minimum Values (sensor_min_color)';
  Labels[9]  := 'Maximum Values (sensor_max_color)';
  Labels[10] := 'Average Values (sensor_avg_color)';
  Labels[11] := 'FPS Value (fps_value_color)';
  Labels[12] := 'Frametime Value (frametime_value_color)';
  Labels[13] := 'Status / Reset Toast (status_color)';
  Labels[14] := 'Text Shadow (text_shadow_color)';

  IsLight := CurrentTheme = tmLight;
  Dlg := TForm.CreateNew(FForm);
  try
    Dlg.Position := poMainFormCenter;
    Dlg.Width := 470;
    Dlg.Height := 488;
    Dlg.BorderStyle := bsDialog;
    Dlg.Caption := 'MangoHud Colors & Granular Overrides';
    Dlg.Color := IfThen(IsLight, clWhite, RGBToColor(22, 26, 40));

    for i := 0 to 14 do
    begin
      RowY := 12 + i * 28;
      Checks[i] := TCheckBox.Create(Dlg);
      Checks[i].Parent := Dlg;
      Checks[i].Left := 14;
      Checks[i].Top := RowY + 2;
      Checks[i].Width := 375;
      Checks[i].Caption := Labels[i];
      Checks[i].Font.Color := IfThen(IsLight, clBlack, clWhite);
      Swatches[i] := TColorButton.Create(Dlg);
      Swatches[i].Parent := Dlg;
      Swatches[i].SetBounds(410, RowY, 36, 22);
      Swatches[i].BorderWidth := 2;
      Swatches[i].ButtonColorSize := 16;
    end;

    Checks[0].Checked := True;
    Checks[0].Enabled := False;
    Swatches[0].ButtonColor := FForm.fontColorButton.ButtonColor;
    Checks[1].Checked := Assigned(textoutlineCheckBox) and textoutlineCheckBox.Checked;
    if Assigned(FOutlineColorButton) then Swatches[1].ButtonColor := FOutlineColorButton.ButtonColor;
    Checks[2].Checked := True;
    Checks[2].Enabled := False;
    Swatches[2].ButtonColor := FForm.frametimegraphColorButton.ButtonColor;
    Checks[3].Checked := True;
    Checks[3].Enabled := False;
    Swatches[3].ButtonColor := FForm.engineColorButton.ButtonColor;

    Checks[4].Checked := FHasSensorGroupColor;
    if Assigned(FSensorGroupColorBtn) then Swatches[4].ButtonColor := FSensorGroupColorBtn.ButtonColor;
    Checks[5].Checked := FHasSensorHeaderColor;
    if Assigned(FSensorHeaderColorBtn) then Swatches[5].ButtonColor := FSensorHeaderColorBtn.ButtonColor;
    Checks[6].Checked := FHasSensorLabelColor;
    if Assigned(FSensorLabelColorBtn) then Swatches[6].ButtonColor := FSensorLabelColorBtn.ButtonColor;
    Checks[7].Checked := FHasSensorCurColor;
    if Assigned(FSensorCurColorBtn) then Swatches[7].ButtonColor := FSensorCurColorBtn.ButtonColor;
    Checks[8].Checked := FHasSensorMinColor;
    if Assigned(FSensorMinColorBtn) then Swatches[8].ButtonColor := FSensorMinColorBtn.ButtonColor;
    Checks[9].Checked := FHasSensorMaxColor;
    if Assigned(FSensorMaxColorBtn) then Swatches[9].ButtonColor := FSensorMaxColorBtn.ButtonColor;
    Checks[10].Checked := FHasSensorAvgColor;
    if Assigned(FSensorAvgColorBtn) then Swatches[10].ButtonColor := FSensorAvgColorBtn.ButtonColor;
    Checks[11].Checked := FHasFpsValueColor;
    if Assigned(FFpsValueColorBtn) then Swatches[11].ButtonColor := FFpsValueColorBtn.ButtonColor;
    Checks[12].Checked := FHasFrametimeValueColor;
    if Assigned(FFrametimeValueColorBtn) then Swatches[12].ButtonColor := FFrametimeValueColorBtn.ButtonColor;
    Checks[13].Checked := FStatusColorConfigured;
    if Assigned(FStatusColorBtn) then Swatches[13].ButtonColor := FStatusColorBtn.ButtonColor;
    Checks[14].Checked := FTextShadowColorConfigured;
    if Assigned(FTextShadowColorBtn) then Swatches[14].ButtonColor := FTextShadowColorBtn.ButtonColor;

    CodedBtn := TButton.Create(Dlg);
    CodedBtn.Parent := Dlg;
    CodedBtn.Caption := 'Color-Coded';
    CodedBtn.SetBounds(14, 442, 110, 30);
    CodedBtn.ModalResult := mrYes;

    UniformBtn := TButton.Create(Dlg);
    UniformBtn.Parent := Dlg;
    UniformBtn.Caption := 'Uniform (Inherit)';
    UniformBtn.SetBounds(132, 442, 130, 30);
    UniformBtn.ModalResult := mrNo;

    OkBtn := TButton.Create(Dlg);
    OkBtn.Parent := Dlg;
    OkBtn.Caption := 'Apply';
    OkBtn.Default := True;
    OkBtn.SetBounds(356, 442, 90, 30);
    OkBtn.ModalResult := mrOK;

    case Dlg.ShowModal of
      mrYes:
        begin
          FForm.fontColorButton.ButtonColor := Swatches[0].ButtonColor;
          if Assigned(FColorPresetCombo) then
          begin
            FColorPresetCombo.ItemIndex := 1;
            ColorPresetComboChange(FColorPresetCombo);
          end;
        end;
      mrNo:
        begin
          FForm.fontColorButton.ButtonColor := Swatches[0].ButtonColor;
          if Assigned(FColorPresetCombo) then
          begin
            FColorPresetCombo.ItemIndex := 2;
            ColorPresetComboChange(FColorPresetCombo);
          end;
        end;
      mrOK:
        begin
          FSyncingColors := True;
          try
            FForm.fontColorButton.ButtonColor := Swatches[0].ButtonColor;
            if Assigned(textoutlineCheckBox) then textoutlineCheckBox.Checked := Checks[1].Checked;
            if Assigned(FOutlineColorButton) then FOutlineColorButton.ButtonColor := Swatches[1].ButtonColor;
            FForm.frametimegraphColorButton.ButtonColor := Swatches[2].ButtonColor;
            FForm.engineColorButton.ButtonColor := Swatches[3].ButtonColor;
            FHasSensorGroupColor := Checks[4].Checked;
            if Assigned(FSensorGroupColorBtn) then FSensorGroupColorBtn.ButtonColor := Swatches[4].ButtonColor;
            FHasSensorHeaderColor := Checks[5].Checked;
            if Assigned(FSensorHeaderColorBtn) then FSensorHeaderColorBtn.ButtonColor := Swatches[5].ButtonColor;
            FHasSensorLabelColor := Checks[6].Checked;
            if Assigned(FSensorLabelColorBtn) then FSensorLabelColorBtn.ButtonColor := Swatches[6].ButtonColor;
            FHasSensorCurColor := Checks[7].Checked;
            if Assigned(FSensorCurColorBtn) then FSensorCurColorBtn.ButtonColor := Swatches[7].ButtonColor;
            FHasSensorMinColor := Checks[8].Checked;
            if Assigned(FSensorMinColorBtn) then FSensorMinColorBtn.ButtonColor := Swatches[8].ButtonColor;
            FHasSensorMaxColor := Checks[9].Checked;
            if Assigned(FSensorMaxColorBtn) then FSensorMaxColorBtn.ButtonColor := Swatches[9].ButtonColor;
            FHasSensorAvgColor := Checks[10].Checked;
            if Assigned(FSensorAvgColorBtn) then FSensorAvgColorBtn.ButtonColor := Swatches[10].ButtonColor;
            FHasFpsValueColor := Checks[11].Checked;
            if Assigned(FFpsValueColorBtn) then FFpsValueColorBtn.ButtonColor := Swatches[11].ButtonColor;
            FHasFrametimeValueColor := Checks[12].Checked;
            if Assigned(FFrametimeValueColorBtn) then FFrametimeValueColorBtn.ButtonColor := Swatches[12].ButtonColor;
            FStatusColorConfigured := Checks[13].Checked;
            if Assigned(FStatusColorBtn) then FStatusColorBtn.ButtonColor := Swatches[13].ButtonColor;
            FTextShadowColorConfigured := Checks[14].Checked;
            if Assigned(FTextShadowColorBtn) then FTextShadowColorBtn.ButtonColor := Swatches[14].ButtonColor;
          finally
            FSyncingColors := False;
          end;
          SyncColorPresetCombo;
          FForm.GenericControlClick(Sender);
        end;
    end;
  finally
    Dlg.Free;
  end;
end;

procedure TMangoHudUiHelper.SensorHeaderModeComboChange(Sender: TObject);
begin
  if FSyncingPreset or FForm.FLoadingConfig or FForm.FClosing or not Assigned(FSensorHeaderModeCombo) then Exit;
  case FSensorHeaderModeCombo.ItemIndex of
    1: FSensorHeaderMode := 'block';
    2: FSensorHeaderMode := 'none';
  else
    FSensorHeaderMode := 'group';
  end;
  SyncLayoutPresetCombo;
  FForm.GenericControlChange(Sender);
end;

procedure TMangoHudUiHelper.SensorUnitModeComboChange(Sender: TObject);
begin
  if FSyncingPreset or FForm.FLoadingConfig or FForm.FClosing or not Assigned(FSensorUnitModeCombo) then Exit;
  case FSensorUnitModeCombo.ItemIndex of
    1: FSensorUnitMode := 'column';
    2: FSensorUnitMode := 'value';
  else
    FSensorUnitMode := 'label';
  end;
  FForm.GenericControlChange(Sender);
end;

procedure TMangoHudUiHelper.FpsDisplayModeComboChange(Sender: TObject);
begin
  if FSyncingPerfAdv or FForm.FLoadingConfig or FForm.FClosing or not Assigned(FFpsDisplayModeCombo) then Exit;
  case FFpsDisplayModeCombo.ItemIndex of
    1: FFpsDisplayMode := 'table';
    2: FFpsDisplayMode := 'both';
  else
    FFpsDisplayMode := 'classic';
  end;
  FForm.GenericControlChange(Sender);
end;

procedure TMangoHudUiHelper.SyncFpsMetricChecks;
const
  Tokens: array[0..7] of string = ('AVG', 'MIN', 'MAX', '0.01', '0.001', 'FT_MIN', 'FT_MAX', 'FT_AVG');
var
  SL: TStringList;
  i, j: Integer;
  Src, Tok: string;
begin
  if FSyncingPerfAdv then Exit;
  FSyncingPerfAdv := True;
  try
    for i := 0 to 7 do
      if Assigned(FFpsMetricChecks[i]) then
        FFpsMetricChecks[i].Checked := False;
    Src := Trim(FFpsMetricOptions);
    if (Src = '') and FForm.fpsavgCheckBox.Checked then
    begin
      if FForm.fpsavgBitBtn.ImageIndex = 10 then
        Src := 'avg,0.001'
      else
        Src := 'avg,0.01';
    end;
    if Src <> '' then
    begin
      SL := TStringList.Create;
      try
        SL.Delimiter := ',';
        SL.StrictDelimiter := True;
        SL.DelimitedText := Src;
        for j := 0 to SL.Count - 1 do
        begin
          Tok := UpperCase(Trim(SL[j]));
          if Tok = 'FRAMETIME_AVG' then Tok := 'FT_AVG';
          for i := 0 to 7 do
            if (Tok = Tokens[i]) and Assigned(FFpsMetricChecks[i]) then
              FFpsMetricChecks[i].Checked := True;
        end;
      finally
        SL.Free;
      end;
    end;
  finally
    FSyncingPerfAdv := False;
  end;
end;

procedure TMangoHudUiHelper.SyncFpsMetricChecksFromQuickPill;
begin
  FFpsMetricOptions := '';
  SyncFpsMetricChecks;
end;

procedure TMangoHudUiHelper.FpsMetricCheckChange(Sender: TObject);
const
  Tokens: array[0..7] of string = ('avg', 'min', 'max', '0.01', '0.001', 'ft_min', 'ft_max', 'ft_avg');
var
  SL: TStringList;
  i: Integer;
begin
  if FSyncingPerfAdv or FForm.FLoadingConfig or FForm.FClosing then Exit;
  SL := TStringList.Create;
  try
    SL.Delimiter := ',';
    SL.StrictDelimiter := True;
    for i := 0 to 7 do
      if Assigned(FFpsMetricChecks[i]) and FFpsMetricChecks[i].Checked then
        SL.Add(Tokens[i]);
    if SL.Count > 0 then
    begin
      FFpsMetricOptions := SL.DelimitedText;
      FForm.fpsavgCheckBox.Checked := True;
      if Assigned(FfpsavgToggle) then FfpsavgToggle.SyncFromLinked;
    end
    else
    begin
      FFpsMetricOptions := '';
      FForm.fpsavgCheckBox.Checked := False;
      if Assigned(FfpsavgToggle) then FfpsavgToggle.SyncFromLinked;
    end;
  finally
    SL.Free;
  end;
  FForm.GenericControlChange(Sender);
end;

procedure TMangoHudUiHelper.FrametimeAdvControlChange(Sender: TObject);
begin
  if FSyncingPerfAdv then Exit;
  if Assigned(FFtWidthSpin) then FFrametimeWidth := FFtWidthSpin.Value;
  if Assigned(FFtHeightSpin) then FFrametimeHeight := FFtHeightSpin.Value;
  if Assigned(FFtSamplesSpin) then FFrametimeSamples := FFtSamplesSpin.Value;
  if Assigned(FFtLineWidthSpin) then FFrametimeLineWidth := FFtLineWidthSpin.Value;
  if Assigned(FFtBgAlphaSpin) then FFrametimeBgAlphaPct := FFtBgAlphaSpin.Value;
  if Assigned(FFtScaleMinSpin) then FFrametimeScaleMin := FFtScaleMinSpin.Value;
  if Assigned(FFtScaleMaxSpin) then FFrametimeScaleMax := FFtScaleMaxSpin.Value;
  if Sender = FFtAxisToggle then
  begin
    FFrametimeAxisConfigured := True;
    FFrametimeAxis := FFtAxisToggle.Checked;
  end;
  if not (FForm.FLoadingConfig or FForm.FClosing) then
    FForm.GenericControlChange(Sender);
end;

procedure TMangoHudUiHelper.StatsCtrlChange(Sender: TObject);
begin
  if FSyncingPerfAdv then Exit;
  if Assigned(FResetStatsEdit) then
  begin
    FResetStatsKey := Trim(FResetStatsEdit.Text);
    if Assigned(FResetStatsCaptureBtn) then
    begin
      if FResetStatsKey <> '' then
        FResetStatsCaptureBtn.Caption := '⌨ ' + FResetStatsKey
      else
        FResetStatsCaptureBtn.Caption := '⌨ Default';
    end;
  end;
  if Assigned(FToggleStatsPauseEdit) then
  begin
    FToggleStatsPauseKey := Trim(FToggleStatsPauseEdit.Text);
    if Assigned(FToggleStatsPauseCaptureBtn) then
    begin
      if FToggleStatsPauseKey <> '' then
        FToggleStatsPauseCaptureBtn.Caption := '⌨ ' + FToggleStatsPauseKey
      else
        FToggleStatsPauseCaptureBtn.Caption := '⌨ None';
    end;
  end;
  if Assigned(FStatsPausedToggle) then FStatsPaused := FStatsPausedToggle.Checked;
  if Assigned(FResetNotifToggle) then FResetNotification := FResetNotifToggle.Checked;
  if not (FForm.FLoadingConfig or FForm.FClosing) then
    FForm.GenericControlChange(Sender);
end;

procedure TMangoHudUiHelper.SensorDiagToggleChange(Sender: TObject);
begin
  if FSyncingQuickStats then Exit;
  if Assigned(FSensorDiagToggle) then
    FSensorDiagnostics := FSensorDiagToggle.Checked;
  if not (FForm.FLoadingConfig or FForm.FClosing) then
    FForm.GenericControlChange(Sender);
end;

procedure TMangoHudUiHelper.SessionTimerToggleChange(Sender: TObject);
begin
  if FSyncingSectionControls then Exit;
  if Assigned(FSessionTimerToggle) then
    FSessionDuration := FSessionTimerToggle.Checked;
  if not (FForm.FLoadingConfig or FForm.FClosing) then
    FForm.GenericControlChange(Sender);
end;

procedure TMangoHudUiHelper.SyncSensorQuickControls;
begin
  if FSyncingQuickStats then Exit;
  FSyncingQuickStats := True;
  try
    if Assigned(FShowSensorsCheck) then
      FShowSensorsCheck.Checked := FSensorShowTable;
    if Assigned(FShowSensorsToggle) then
      FShowSensorsToggle.SyncFromLinked;
    if Assigned(FSensorDiagCheck) then
      FSensorDiagCheck.Checked := FSensorDiagnostics;
    if Assigned(FSensorDiagToggle) then
      FSensorDiagToggle.SyncFromLinked;
    if Assigned(FSensorCurQuickCheck) then
      FSensorCurQuickCheck.Checked := FSensorShowCurrent;
    if Assigned(FSensorMinQuickCheck) then
      FSensorMinQuickCheck.Checked := FSensorShowMin;
    if Assigned(FSensorMaxQuickCheck) then
      FSensorMaxQuickCheck.Checked := FSensorShowMax;
    if Assigned(FSensorAvgQuickCheck) then
      FSensorAvgQuickCheck.Checked := FSensorShowAvg;
    if Assigned(FResetSensorEdit) and (FResetSensorEdit.Text <> FResetSensorMetricsKey) then
      FResetSensorEdit.Text := FResetSensorMetricsKey;
    if Assigned(FResetSensorCaptureBtn) then
    begin
      if Trim(FResetSensorMetricsKey) <> '' then
        FResetSensorCaptureBtn.Caption := '⌨ ' + Trim(FResetSensorMetricsKey)
      else
        FResetSensorCaptureBtn.Caption := '⌨ None';
    end;
    if Assigned(FResetFpsEdit) and (FResetFpsEdit.Text <> FResetFpsMetricsKey) then
      FResetFpsEdit.Text := FResetFpsMetricsKey;
    if Assigned(FResetFpsCaptureBtn) then
    begin
      if Trim(FResetFpsMetricsKey) <> '' then
        FResetFpsCaptureBtn.Caption := '⌨ ' + Trim(FResetFpsMetricsKey)
      else
        FResetFpsCaptureBtn.Caption := '⌨ None';
    end;
  finally
    FSyncingQuickStats := False;
  end;
end;

procedure TMangoHudUiHelper.ShowSensorsToggleChange(Sender: TObject);
begin
  if FSyncingQuickStats then Exit;
  if Assigned(FShowSensorsToggle) then
    FSensorShowTable := FShowSensorsToggle.Checked;
  SyncHudSectionToggles;
  if not (FForm.FLoadingConfig or FForm.FClosing) then
    FForm.GenericControlChange(Sender);
end;

procedure TMangoHudUiHelper.SensorQuickStatCheckChange(Sender: TObject);
begin
  if FSyncingQuickStats then Exit;
  if Assigned(FSensorCurQuickCheck) then FSensorShowCurrent := FSensorCurQuickCheck.Checked;
  if Assigned(FSensorMinQuickCheck) then FSensorShowMin := FSensorMinQuickCheck.Checked;
  if Assigned(FSensorMaxQuickCheck) then FSensorShowMax := FSensorMaxQuickCheck.Checked;
  if Assigned(FSensorAvgQuickCheck) then FSensorShowAvg := FSensorAvgQuickCheck.Checked;
  if not (FForm.FLoadingConfig or FForm.FClosing) then
    FForm.GenericControlChange(Sender);
end;

procedure TMangoHudUiHelper.ResetSensorEditChange(Sender: TObject);
begin
  if FSyncingQuickStats or not Assigned(FResetSensorEdit) then Exit;
  FResetSensorMetricsKey := Trim(FResetSensorEdit.Text);
  if Assigned(FResetSensorCaptureBtn) then
  begin
    if FResetSensorMetricsKey <> '' then
      FResetSensorCaptureBtn.Caption := '⌨ ' + FResetSensorMetricsKey
    else
      FResetSensorCaptureBtn.Caption := '⌨ None';
  end;
  if not (FForm.FLoadingConfig or FForm.FClosing) then
    FForm.GenericControlChange(Sender);
end;

procedure TMangoHudUiHelper.ResetFpsEditChange(Sender: TObject);
begin
  if FSyncingQuickStats or not Assigned(FResetFpsEdit) then Exit;
  FResetFpsMetricsKey := Trim(FResetFpsEdit.Text);
  if Assigned(FResetFpsCaptureBtn) then
  begin
    if FResetFpsMetricsKey <> '' then
      FResetFpsCaptureBtn.Caption := '⌨ ' + FResetFpsMetricsKey
    else
      FResetFpsCaptureBtn.Caption := '⌨ None';
  end;
  if not (FForm.FLoadingConfig or FForm.FClosing) then
    FForm.GenericControlChange(Sender);
end;

procedure TMangoHudUiHelper.ApplyCapturedResetKey(ATag: Integer; const AKeyStr: string);
var
  KeyVal: string;
begin
  KeyVal := Trim(AKeyStr);
  FSyncingQuickStats := True;
  FSyncingPerfAdv := True;
  try
    if ATag = 8 then
    begin
      FResetSensorMetricsKey := KeyVal;
      if Assigned(FResetSensorEdit) then
        FResetSensorEdit.Text := KeyVal;
      if Assigned(FResetSensorCaptureBtn) then
        FResetSensorCaptureBtn.Caption := '⌨ ' + KeyVal;
    end
    else if ATag = 9 then
    begin
      FResetFpsMetricsKey := KeyVal;
      if Assigned(FResetFpsEdit) then
        FResetFpsEdit.Text := KeyVal;
      if Assigned(FResetFpsCaptureBtn) then
        FResetFpsCaptureBtn.Caption := '⌨ ' + KeyVal;
    end
    else if ATag = 10 then
    begin
      FResetStatsKey := KeyVal;
      if Assigned(FResetStatsEdit) then
        FResetStatsEdit.Text := KeyVal;
      if Assigned(FResetStatsCaptureBtn) then
        FResetStatsCaptureBtn.Caption := '⌨ ' + KeyVal;
    end
    else if ATag = 11 then
    begin
      FToggleStatsPauseKey := KeyVal;
      if Assigned(FToggleStatsPauseEdit) then
        FToggleStatsPauseEdit.Text := KeyVal;
      if Assigned(FToggleStatsPauseCaptureBtn) then
        FToggleStatsPauseCaptureBtn.Caption := '⌨ ' + KeyVal;
    end
    else if ATag = 12 then
    begin
      FToggleHudPositionKey := KeyVal;
      if Assigned(FPosToggleCaptureBtn) then
        FPosToggleCaptureBtn.Caption := '⌨ ' + KeyVal;
    end;
  finally
    FSyncingQuickStats := False;
    FSyncingPerfAdv := False;
  end;
end;

procedure TMangoHudUiHelper.SyncHudSectionToggles;
var
  HasClassic: Boolean;
begin
  if FSyncingSectionControls then Exit;
  FSyncingSectionControls := True;
  try
    with FForm do
    begin
      HasClassic := gpuavgloadCheckBox.Checked or vramusageCheckBox.Checked or
        gpufreqCheckBox.Checked or gpumemfreqCheckBox.Checked or gputempCheckBox.Checked or
        gpumemtempCheckBox.Checked or gpujunctempCheckBox.Checked or gpufanCheckBox.Checked or
        gpupowerCheckBox.Checked or gpupowerlimitCheckBox.Checked or gpuefficiencyCheckBox.Checked or
        gpuvoltageCheckBox.Checked or gputhrottlingCheckBox.Checked or gputhrottlinggraphCheckBox.Checked or
        gpumodelCheckBox.Checked or vulkandriverCheckBox.Checked or procvramCheckBox.Checked or
        cpuavgloadCheckBox.Checked or cpuloadcoreCheckBox.Checked or cpufreqCheckBox.Checked or
        cpucoretypeCheckBox.Checked or cputempCheckBox.Checked or cpupowerCheckBox.Checked or
        cpuefficiencyCheckBox.Checked or ramtempCheckBox.Checked or ramusageCheckBox.Checked or
        diskioCheckBox.Checked or procmemCheckBox.Checked or swapusageCheckBox.Checked;

      if Assigned(FSectionClassicCheck) then FSectionClassicCheck.Checked := HasClassic;
      if Assigned(FSectionSensorsCheck) then FSectionSensorsCheck.Checked := FSensorShowTable;
      if Assigned(FSectionFpsCheck) then FSectionFpsCheck.Checked := fpsCheckBox.Checked;
      if Assigned(FSectionFrametimeCheck) then FSectionFrametimeCheck.Checked := frametimegraphCheckBox.Checked;
      if Assigned(FSectionBottomInfoCheck) then FSectionBottomInfoCheck.Checked := FBottomInfoVisible;

      if Assigned(FSectionClassicToggle) then FSectionClassicToggle.SyncFromLinked;
      if Assigned(FSectionSensorsToggle) then FSectionSensorsToggle.SyncFromLinked;
      if Assigned(FSectionFpsToggle) then FSectionFpsToggle.SyncFromLinked;
      if Assigned(FSectionFrametimeToggle) then FSectionFrametimeToggle.SyncFromLinked;
      if Assigned(FSectionBottomInfoToggle) then FSectionBottomInfoToggle.SyncFromLinked;
    end;
  finally
    FSyncingSectionControls := False;
  end;
end;

procedure TMangoHudUiHelper.HudSectionToggleChange(Sender: TObject);
var
  EnableState: Boolean;
begin
  if FSyncingSectionControls or FForm.FLoadingConfig or FForm.FClosing then Exit;
  FSyncingSectionControls := True;
  try
    with FForm do
    begin
      if Sender = FSectionClassicToggle then
      begin
        EnableState := FSectionClassicToggle.Checked;
        if not EnableState then
        begin
          gpuavgloadCheckBox.Checked := False;
          gpuloadcolorCheckBox.Checked := False;
          vramusageCheckBox.Checked := False;
          gpufreqCheckBox.Checked := False;
          gpumemfreqCheckBox.Checked := False;
          gputempCheckBox.Checked := False;
          gpumemtempCheckBox.Checked := False;
          gpujunctempCheckBox.Checked := False;
          gpufanCheckBox.Checked := False;
          gpupowerCheckBox.Checked := False;
          gpupowerlimitCheckBox.Checked := False;
          gpuefficiencyCheckBox.Checked := False;
          gpuvoltageCheckBox.Checked := False;
          gputhrottlingCheckBox.Checked := False;
          gputhrottlinggraphCheckBox.Checked := False;
          gpumodelCheckBox.Checked := False;
          vulkandriverCheckBox.Checked := False;
          procvramCheckBox.Checked := False;
          cpuavgloadCheckBox.Checked := False;
          cpuloadcolorCheckBox.Checked := False;
          cpuloadcoreCheckBox.Checked := False;
          cpufreqCheckBox.Checked := False;
          cpucoretypeCheckBox.Checked := False;
          cputempCheckBox.Checked := False;
          cpupowerCheckBox.Checked := False;
          cpuefficiencyCheckBox.Checked := False;
          ramtempCheckBox.Checked := False;
          ramusageCheckBox.Checked := False;
          diskioCheckBox.Checked := False;
          procmemCheckBox.Checked := False;
          swapusageCheckBox.Checked := False;
        end
        else
        begin
          gpumodelCheckBox.Checked := True;
          vulkandriverCheckBox.Checked := True;
          cpuavgloadCheckBox.Checked := True;
          cpuloadcoreCheckBox.Checked := True;
          diskioCheckBox.Checked := True;
          procmemCheckBox.Checked := True;
          procvramCheckBox.Checked := True;
        end;
        SyncMetricsToggles;
      end
      else if Sender = FSectionSensorsToggle then
      begin
        FSensorShowTable := FSectionSensorsToggle.Checked;
        SyncSensorQuickControls;
      end
      else if Sender = FSectionFpsToggle then
      begin
        fpsCheckBox.Checked := FSectionFpsToggle.Checked;
        if Assigned(FfpsToggle) then FfpsToggle.SyncFromLinked;
      end
      else if Sender = FSectionFrametimeToggle then
      begin
        frametimegraphCheckBox.Checked := FSectionFrametimeToggle.Checked;
        if Assigned(FframetimegraphToggle) then FframetimegraphToggle.SyncFromLinked;
      end
      else if Sender = FSectionBottomInfoToggle then
      begin
        // Non-destructive bottom_info_visible toggle (preserves child checkboxes)
        FBottomInfoVisible := FSectionBottomInfoToggle.Checked;
        SyncLayoutPresetCombo;
      end;
    end;
  finally
    FSyncingSectionControls := False;
  end;
  FForm.GenericControlChange(Sender);
end;

procedure TMangoHudUiHelper.ResetSensorState;
begin
  FSensorDiagnostics := False;
  FSensorMaxRows := 16;
  FSensorLayout := 'list';
  FSensorColumns := 1;
  FSensorShowCurrent := True;
  FSensorShowMin := False;
  FSensorShowMax := False;
  FSensorShowAvg := False;
  FSensorAvgWindowMs := 0;
  FSensorShowLimits := False;
  FSensorShowAlarms := False;
  FSensorShowUnavailable := False;
  FSensorShowUnverified := False;
  FSensorShowTable := True;
  FResetSensorMetricsKey := '';
  FResetFpsMetricsKey := '';
  FSensorHeaderMode := 'group';
  FSensorUnitMode := 'label';
  FFpsDisplayMode := 'classic';
  FFontScale := 1.0;
  FFontSizeSecondary := 0;
  FHudDpiScale := False;
  FSensorGroupFontSize := 0;
  FSensorHeaderFontSize := 0;
  FGraphFontSize := 0;
  FBottomInfoVisible := True;
  FSessionDuration := False;
  FStatsPaused := False;
  FResetStatsKey := '';
  FToggleStatsPauseKey := '';
  FToggleHudPositionKey := '';
  FResetNotification := False;
  FFrametimeWidth := 0;
  FFrametimeHeight := 0;
  FFrametimeLineWidth := 1.5;
  FFrametimeBgAlphaPct := -1;
  FFrametimeAxis := False;
  FFrametimeAxisConfigured := False;
  FFrametimeScaleMin := -1.0;
  FFrametimeScaleMax := -1.0;
  FFrametimeSamples := 200;
  FHasSensorGroupColor := False;
  FHasSensorLabelColor := False;
  FHasSensorHeaderColor := False;
  FHasSensorCurColor := False;
  FHasSensorMinColor := False;
  FHasSensorMaxColor := False;
  FHasSensorAvgColor := False;
  FHasFpsValueColor := False;
  FHasFrametimeValueColor := False;
  FStatusColorConfigured := False;
  FTextShadowColorConfigured := False;
end;

procedure TMangoHudUiHelper.TimeToggleChanged(Sender: TObject);
begin
  if Assigned(FTimeConfigBtn) and Assigned(FForm.timeCheckBox) then
    FTimeConfigBtn.Enabled := FForm.timeCheckBox.Checked;
end;

procedure TMangoHudUiHelper.NetworkToggleChanged(Sender: TObject);
begin
  if Assigned(FForm.networkComboBox) and Assigned(FForm.networkCheckBox) then
    FForm.networkComboBox.Enabled := FForm.networkCheckBox.Checked;
end;

procedure TMangoHudUiHelper.ApplyTimeFormat(const AFormat: string);
var
  WasRunning: Boolean;
  NewFmt: string;
begin
  NewFmt := Trim(AFormat);
  if NewFmt = '' then
    NewFmt := '%T';
  if FTimeFormat = NewFmt then
    Exit;

  FTimeFormat := NewFmt;
  SaveMangoHudConfig;

  WasRunning := IsProcessRunningPure('pascube');
  if WasRunning then
  begin
    ExecuteGUICommand('killall pascube 2>/dev/null; true');
    Sleep(100);
    FForm.PreviewBtnClick(nil);
  end;

  if Assigned(FForm.FFloatingToast) then
    FForm.FFloatingToast.ShowToast('Time format applied');
end;

procedure TMangoHudUiHelper.TimeConfigBtnClick(Sender: TObject);
var
  Dlg: TMangoHudTimeFormatDialog;
begin
  Dlg := TMangoHudTimeFormatDialog.Create(FForm, FTimeFormat, @ApplyTimeFormat);
  try
    Dlg.ShowModal;
  finally
    Dlg.Free;
  end;
end;

procedure TMangoHudUiHelper.ExtTempPillBtnClick(Sender: TObject);
begin
  with FForm do
  begin
    fahrenheitCheckBox.Checked := not fahrenheitCheckBox.Checked;
    GenericControlChange(fahrenheitCheckBox);
  end;
  RefreshFormatPills;
end;

destructor TMangoHudUiHelper.Destroy;
begin
  FreeAndNil(FVisualToggles);
  FreeAndNil(FPerfToggles);
  FreeAndNil(FMetricsToggles);
  FreeAndNil(FSensorLines);
  FreeAndNil(FExtrasToggles);
  inherited Destroy;
end;

procedure TMangoHudUiHelper.SetFpsOnly(AValue: Boolean);
begin
  FFpsOnly := AValue;
end;

procedure TMangoHudUiHelper.BuildPresetsWrapper;
const
  WRAPPER_W  = 829;
  PC_W       = 130;   // card outer width
  PC_H       = 140;   // card outer height (18 top + 70 img + 8 gap + 18 label + 23 bottom + 3 sel)
  PC_IMG_SZ  = 70;    // native layoutImageList size — no scaling, no quality loss
  PC_IMG_T   = 18;    // image top padding inside card
  PC_SEL_H   = 3;     // selection indicator bar height
const
  LAYOUT_TITLES: array[0..4] of string = (
    'Full', 'Basic', 'Basic Horizontal', 'FPS only', 'Custom config');
  LAYOUT_IMG: array[0..4] of Integer = (0, 1, 2, 3, 4);
  COLOR_TITLES: array[0..3] of string = (
    'MangoHud Stock', 'Goverlay', 'Simple White', 'Old Afterburner');
  COLOR_IMG: array[0..3] of Integer = (5, 8, 6, 7);
var
  i: Integer;
  Bmp: TBitmap;
  CardImg: TImage;
  CardLbl: TLabel;
  CtrlsToMove: array of TControl;

  procedure MakeCard(var ACard: TPanel; var ASelBar: TPanel;
                     ImgIdx: Integer; const Title: string; ATag: Integer);
  begin
    with FForm do
    begin
      ACard := TPanel.Create(FForm);
      ACard.Parent       := FPresetsWrapper;
      ACard.BevelOuter   := bvNone;
      ACard.Caption      := '';
      ACard.Tag          := ATag;
      ACard.Cursor       := crHandPoint;
      ACard.OnPaint      := @PresetCardPaint;
      ACard.OnClick      := @PresetCardClick;
      ACard.OnMouseEnter := @PresetCardMouseEnter;
      ACard.OnMouseLeave := @PresetCardMouseLeave;
      ACard.SetBounds(0, 0, PC_W, PC_H);

      // Image centred horizontally at native 70×70 — no stretch, pixel-perfect
      CardImg := TImage.Create(ACard);
      CardImg.Parent       := ACard;
      CardImg.Stretch      := False;
      CardImg.Proportional := False;
      CardImg.Center       := False;
      CardImg.Transparent  := True;
      CardImg.SetBounds((PC_W - PC_IMG_SZ) div 2, PC_IMG_T, PC_IMG_SZ, PC_IMG_SZ);
      CardImg.Tag          := ATag;
      CardImg.OnClick      := @PresetCardClick;
      CardImg.OnMouseEnter := @PresetCardMouseEnter;
      CardImg.OnMouseLeave := @PresetCardMouseLeave;
      Bmp := TBitmap.Create;
      try
        layoutImageList.GetBitmap(ImgIdx, Bmp);
        CardImg.Picture.Assign(Bmp);
      finally Bmp.Free; end;

      // Title label centred in card width
      CardLbl := TLabel.Create(ACard);
      CardLbl.Parent      := ACard;
      CardLbl.Caption     := Title;
      CardLbl.AutoSize    := False;
      CardLbl.Alignment   := taCenter;
      CardLbl.Width       := PC_W;
      CardLbl.Left        := 0;
      CardLbl.Top         := PC_IMG_T + PC_IMG_SZ + 8;
      CardLbl.Height      := 18;
      CardLbl.Font.Size   := 8;
      CardLbl.Transparent := True;
      CardLbl.Tag         := ATag;
      CardLbl.OnClick     := @PresetCardClick;
      CardLbl.OnMouseEnter := @PresetCardMouseEnter;
      CardLbl.OnMouseLeave := @PresetCardMouseLeave;

      // Selection indicator bar (bottom edge, hidden until active)
      ASelBar := TPanel.Create(ACard);
      ASelBar.Parent     := ACard;
      ASelBar.BevelOuter := bvNone;
      ASelBar.Caption    := '';
      ASelBar.Color      := clHighlight;
      ASelBar.SetBounds(0, PC_H - PC_SEL_H, PC_W, PC_SEL_H);
      ASelBar.Visible    := False;
    end;
  end;

begin
  with FForm do
  begin
  FActiveLayoutCard  := -1;
  FActiveColorCard   := -1;
  FHoveredPresetCard := nil;

  // Move all existing .lfm children into the wrapper so they share the
  // coordinate space; we then hide the legacy BitBtn/Label controls.
  SetLength(CtrlsToMove, presetTabSheet.ControlCount);
  for i := 0 to presetTabSheet.ControlCount - 1 do
    CtrlsToMove[i] := presetTabSheet.Controls[i];

  // TPaintBox as background — drawn first (lowest z-order), fills the entire tab
  FPresetsBgBox := TPaintBox.Create(FForm);
  FPresetsBgBox.Parent  := presetTabSheet;
  FPresetsBgBox.Align   := alClient;
  FPresetsBgBox.OnPaint := @FForm.PresetsBgBoxPaint;

  // Wrapper: child of tabsheet, sits above the paintbox
  // OnPaint fills with the same navy — Qt6 ignores Color on TPanel without it
  FPresetsWrapper := TPanel.Create(FForm);
  FPresetsWrapper.Parent      := presetTabSheet;
  FPresetsWrapper.BevelOuter  := bvNone;
  FPresetsWrapper.BorderStyle := bsNone;
  FPresetsWrapper.Caption     := '';
  FPresetsWrapper.OnPaint     := @FForm.PresetsWrapperPaint;
  FPresetsWrapper.Top         := 0;
  FPresetsWrapper.Left        := 0;
  FPresetsWrapper.Width       := WRAPPER_W;
  FPresetsWrapper.Anchors     := [akTop, akBottom];
  FPresetsWrapper.Height      := presetTabSheet.ClientHeight;

  for i := 0 to High(CtrlsToMove) do
    CtrlsToMove[i].Parent := FPresetsWrapper;

  // Hide all legacy .lfm BitBtn controls and their labels
  fullBitBtn.Visible              := False;
  basicBitBtn.Visible             := False;
  basichorizontalBitBtn.Visible   := False;
  fpsonlyBitBtn.Visible           := False;
  usercustomBitBtn.Visible        := False;
  mangocolorBitBtn.Visible        := False;
  goverlayBitBtn.Visible          := False;
  whitecolorBitBtn.Visible        := False;
  afterburnercolorBitBtn1.Visible := False;
  fullLabel.Visible               := False;
  basicLabel.Visible              := False;
  basichorizontalLabel.Visible    := False;
  fpsonlyLabel.Visible            := False;
  customLabel.Visible             := False;
  mangocolorLabel.Visible         := False;
  customolorLabel.Visible         := False;
  whitecolorLabel.Visible         := False;
  afterburnercolorLabel.Visible   := False;

  // Style the section header labels (already inside FPresetsWrapper)
  layoutsLabel.Font.Size   := 10;
  layoutsLabel.Font.Style  := [fsBold];
  layoutsLabel.Transparent := True;
  layoutsLabel.AutoSize    := True;

  colorthemeLabel.Font.Size   := 10;
  colorthemeLabel.Font.Style  := [fsBold];
  colorthemeLabel.Transparent := True;
  colorthemeLabel.AutoSize    := True;

  // Build layout preset cards — Tags 100-104
  for i := 0 to 4 do
    MakeCard(FPresetLayoutCards[i], FPresetLayoutSelBars[i],
             LAYOUT_IMG[i], LAYOUT_TITLES[i], 100 + i);

  // Build color preset cards — Tags 200-203
  for i := 0 to 3 do
    MakeCard(FPresetColorCards[i], FPresetColorSelBars[i],
             COLOR_IMG[i], COLOR_TITLES[i], 200 + i);
  end;
end;

// ---------------------------------------------------------------------------
// Preset card helpers
// ---------------------------------------------------------------------------


function TMangoHudUiHelper.FindPresetCard(ASender: TObject): TPanel;
var
  SenderTag: PtrInt;
  i: Integer;
begin
  with FForm do
  begin
  Result := nil;
  if not (ASender is TControl) then Exit;
  SenderTag := TControl(ASender).Tag;
  for i := 0 to 4 do
    if Assigned(FPresetLayoutCards[i]) and (FPresetLayoutCards[i].Tag = SenderTag) then
    begin Result := FPresetLayoutCards[i]; Exit; end;
  for i := 0 to 3 do
    if Assigned(FPresetColorCards[i]) and (FPresetColorCards[i].Tag = SenderTag) then
    begin Result := FPresetColorCards[i]; Exit; end;
  end;
end;


procedure TMangoHudUiHelper.UpdatePresetCardVisuals;
var
  i, j: Integer;
  LblColor: TColor;
begin
  with FForm do
  begin
  // Card label text colour depends on the painted background — always light on
  // dark cards, always dark on light cards, regardless of the global theme.
  if CurrentTheme = tmLight then
    LblColor := LightTextColor
  else
    LblColor := DarkTextColor;

  for i := 0 to 4 do
  begin
    FPresetLayoutCards[i].Invalidate;
    for j := 0 to FPresetLayoutCards[i].ControlCount - 1 do
    begin
      if FPresetLayoutCards[i].Controls[j] is TLabel then
        TLabel(FPresetLayoutCards[i].Controls[j]).Font.Color := LblColor
      else if FPresetLayoutCards[i].Controls[j] is TImage then
        TImage(FPresetLayoutCards[i].Controls[j]).Enabled := True;
    end;
  end;
  for i := 0 to 3 do
  begin
    FPresetColorCards[i].Invalidate;
    for j := 0 to FPresetColorCards[i].ControlCount - 1 do
      if FPresetColorCards[i].Controls[j] is TLabel then
        TLabel(FPresetColorCards[i].Controls[j]).Font.Color := LblColor;
  end;
  end;
end;


procedure TMangoHudUiHelper.PresetCardPaint(Sender: TObject);
const
  CORNER_R = 6;   // corners' rounding radius (px) — matches the modern card style
var
  Card: TPanel;
  BgClear, BgColor, BorderColor: TColor;
  PenW: Integer;
  IsHovered, IsSelected: Boolean;
  i: Integer;
begin
  with FForm do
  begin
  Card      := TPanel(Sender);
  IsHovered := Card = FHoveredPresetCard;
  IsSelected := False;
  for i := 0 to 4 do
    if (Card = FPresetLayoutCards[i]) and (i = FActiveLayoutCard) then
    begin IsSelected := True; Break; end;
  if not IsSelected then
    for i := 0 to 3 do
      if (Card = FPresetColorCards[i]) and (i = FActiveColorCard) then
      begin IsSelected := True; Break; end;

  // State palette — selected = elevated + glowing accent border (2px),
  // hovered = subtly lighter + soft border, normal = flat + faint border.
  if CurrentTheme = tmLight then
  begin
    BgClear := LighterBackgroundColor;
    if IsSelected then
    begin BgColor := RGBToColor(220, 232, 255); BorderColor := RGBToColor(46, 138, 216); PenW := 2; end
    else if IsHovered then
    begin BgColor := RGBToColor(228, 228, 238); BorderColor := RGBToColor(144, 144, 160); PenW := 1; end
    else
    begin BgColor := RGBToColor(242, 242, 242); BorderColor := RGBToColor(192, 192, 200); PenW := 1; end;
  end
  else
  begin
    BgClear := RGBToColor(22, 26, 40);   // wrapper navy — lets rounded corners blend
    if IsSelected then
    begin BgColor := RGBToColor(32, 44, 68); BorderColor := RGBToColor(56, 189, 248); PenW := 2; end
    else if IsHovered then
    begin BgColor := RGBToColor(48, 54, 76); BorderColor := RGBToColor(90, 110, 150); PenW := 1; end
    else
    begin BgColor := RGBToColor(32, 38, 56); BorderColor := RGBToColor(46, 56, 80); PenW := 1; end;
  end;

  // 1. Wipe the client area with the wrapper background so the pixels outside
  //    the rounded shape don't keep stale square corners.
  Card.Canvas.Brush.Color := BgClear;
  Card.Canvas.Brush.Style := bsSolid;
  Card.Canvas.Pen.Color   := BgClear;
  Card.Canvas.Pen.Width   := 1;
  Card.Canvas.FillRect(Card.ClientRect);

  {$IFDEF LCLqt6}
  if Card.Canvas.Handle <> 0 then
    TQtDeviceContext(Card.Canvas.Handle).setRenderHint(QPainterAntialiasing, True);
  {$ENDIF}

  // 2. Rounded background fill — child controls paint on top afterwards, so
  //    neither the fill nor the stroke ever clips the card's content.
  Card.Canvas.Brush.Color := BgColor;
  Card.Canvas.Brush.Style := bsSolid;
  Card.Canvas.Pen.Color   := BgColor;
  Card.Canvas.Pen.Width   := 1;
  Card.Canvas.RoundRect(0, 0, Card.Width, Card.Height, CORNER_R * 2, CORNER_R * 2);

  // 3. Selection accent — a slim rounded bar hugging the bottom edge.
  if IsSelected then
  begin
    Card.Canvas.Brush.Color := BorderColor;
    Card.Canvas.Brush.Style := bsSolid;
    Card.Canvas.Pen.Color   := BorderColor;
    Card.Canvas.Pen.Width   := 1;
    Card.Canvas.RoundRect(CORNER_R, Card.Height - 7,
                          Card.Width - CORNER_R, Card.Height - 4,
                          CORNER_R, CORNER_R);
  end;

  // 4. Rounded border stroke on top of everything (inset by half the pen so
  //    the 2px glow stays fully inside the client area).
  Card.Canvas.Brush.Style := bsClear;
  Card.Canvas.Pen.Color   := BorderColor;
  Card.Canvas.Pen.Width   := PenW;
  Card.Canvas.RoundRect(PenW, PenW, Card.Width - PenW, Card.Height - PenW,
                        CORNER_R * 2, CORNER_R * 2);

  // Restore defaults for any subsequent painting on this canvas.
  Card.Canvas.Pen.Width   := 1;
  Card.Canvas.Brush.Style := bsSolid;
  end;
end;


procedure TMangoHudUiHelper.LimitSubCardPaint(Sender: TObject);
const
  DARK_BG     = $003C2822;  // rgb(34, 40, 60) — distinct elevated card surface
  DARK_BRD    = $00644638;  // rgb(56, 70, 100) — crisp, defined card border
  LIGHT_BG    = $00FCF8F6;  // rgb(246, 248, 252) — distinct light surface
  LIGHT_BRD   = $00D8C8BE;  // rgb(190, 200, 216) — crisp light border
  CORNER_R    = 8;
var
  Card: TPanel;
  BgClear, BgColor, BorderColor: TColor;
begin
  if not (Sender is TPanel) then Exit;
  Card := TPanel(Sender);

  if CurrentTheme = tmLight then
  begin
    BgClear     := $00F0F0F0;
    BgColor     := LIGHT_BG;
    BorderColor := LIGHT_BRD;
  end
  else
  begin
    BgClear     := $002E1E1A;  // Parent Card background rgb(26, 30, 46)
    BgColor     := DARK_BG;
    BorderColor := DARK_BRD;
  end;

  if Card.Parent is TWinControl then
    BgClear := TWinControl(Card.Parent).Color;

  // 1. Wipe client area with parent background for antialiasing
  Card.Canvas.Brush.Color := BgClear;
  Card.Canvas.Brush.Style := bsSolid;
  Card.Canvas.Pen.Color   := BgClear;
  Card.Canvas.Pen.Width   := 1;
  Card.Canvas.FillRect(Card.ClientRect);

  {$IFDEF LCLqt6}
  if Card.Canvas.Handle <> 0 then
    TQtDeviceContext(Card.Canvas.Handle).setRenderHint(QPainterAntialiasing, True);
  {$ENDIF}

  // 2. Rounded background fill
  Card.Canvas.Brush.Color := BgColor;
  Card.Canvas.Brush.Style := bsSolid;
  Card.Canvas.Pen.Color   := BgColor;
  Card.Canvas.Pen.Width   := 1;
  Card.Canvas.RoundRect(0, 0, Card.Width, Card.Height, CORNER_R * 2, CORNER_R * 2);

  // 3. Rounded border stroke
  Card.Canvas.Brush.Style := bsClear;
  Card.Canvas.Pen.Color   := BorderColor;
  Card.Canvas.Pen.Width   := 1;
  Card.Canvas.RoundRect(1, 1, Card.Width - 1, Card.Height - 1, CORNER_R * 2, CORNER_R * 2);

  Card.Canvas.Pen.Width   := 1;
  Card.Canvas.Brush.Style := bsSolid;
end;


procedure TMangoHudUiHelper.VkNemuFlowCardPaint(Sender: TObject);
const
  DARK_BG      = $00241A14;  // rgb(20, 26, 36)
  DARK_BRD     = $003C3026;  // rgb(38, 48, 60)
  LIGHT_BG     = $00F0F5F2;  // rgb(242, 245, 240)
  LIGHT_BRD    = $00D0D5E0;
  CLR_EMERALD  = $006EE744;  // rgb(68, 231, 110)
  CLR_SLATE    = $00949AA8;  // rgb(168, 154, 148)
  CLR_ARROW    = $00808898;  // rgb(152, 136, 128)
  CLR_AMBER    = $0038C8F8;  // rgb(248, 200, 56)
  CORNER_R     = 8;
var
  Card: TPanel;
  BgClear, BgColor, BorderColor: TColor;
  Node1Color, Node2Color, SubColor, ArrowColor: TColor;
  IsEnabled: Boolean;
  W, H, X1, X2, X3, Arrow1X, Arrow2X: Integer;
  TitleY, SubY, ArrowY: Integer;
  IdleFps, TimeoutVal, DelayVal: Integer;
  InputModeStr: string;

  procedure DrawCentered(ACenterX, AY: Integer; const AText: string;
                         ASize: Integer; AStyle: TFontStyles; AColor: TColor);
  begin
    Card.Canvas.Font.Name    := 'Noto Sans';
    Card.Canvas.Font.Size    := ASize;
    Card.Canvas.Font.Style   := AStyle;
    Card.Canvas.Font.Color   := AColor;
    Card.Canvas.Font.Quality := fqAntialiased;
    Card.Canvas.Brush.Style  := bsClear;
    Card.Canvas.TextOut(ACenterX - (Card.Canvas.TextWidth(AText) div 2), AY, AText);
  end;

begin
  if not (Sender is TPanel) then Exit;
  Card := TPanel(Sender);

  if CurrentTheme = tmLight then
  begin
    BgClear     := $00F0F0F0;
    BgColor     := LIGHT_BG;
    BorderColor := LIGHT_BRD;
  end
  else
  begin
    BgClear     := $002E1E1A;
    BgColor     := DARK_BG;
    BorderColor := DARK_BRD;
  end;

  IsEnabled := Assigned(FForm.FVkNemuCheckBox) and FForm.FVkNemuCheckBox.Checked;
  if not IsEnabled then
  begin
    if CurrentTheme = tmLight then
    begin
      BgColor     := $00E6E8EB;
      BorderColor := $00C0C6D0;
    end
    else
    begin
      BgColor     := $001A1410;
      BorderColor := $002E241C;
    end;
  end;

  if IsEnabled then
  begin
    Node1Color := CLR_EMERALD;
    Node2Color := CLR_AMBER;
    SubColor   := CLR_SLATE;
    ArrowColor := CLR_ARROW;
  end
  else
  begin
    Node1Color := $00646E82;
    Node2Color := $00646E82;
    SubColor   := $004A5260;
    ArrowColor := $00424A56;
  end;

  if Card.Parent is TWinControl then
    BgClear := TWinControl(Card.Parent).Color;

  W := Card.ClientWidth;
  H := Card.ClientHeight;

  // Clear the client area so rounded corners blend with the parent surface.
  Card.Canvas.Brush.Color := BgClear;
  Card.Canvas.Brush.Style := bsSolid;
  Card.Canvas.Pen.Color   := BgClear;
  Card.Canvas.Pen.Width   := 1;
  Card.Canvas.FillRect(Card.ClientRect);

  {$IFDEF LCLqt6}
  if Card.Canvas.Handle <> 0 then
    TQtDeviceContext(Card.Canvas.Handle).setRenderHint(QPainterAntialiasing, True);
  {$ENDIF}

  // Rounded surface fill.
  Card.Canvas.Brush.Color := BgColor;
  Card.Canvas.Brush.Style := bsSolid;
  Card.Canvas.Pen.Color   := BgColor;
  Card.Canvas.Pen.Width   := 1;
  Card.Canvas.RoundRect(0, 0, W, H, CORNER_R, CORNER_R);

  // Rounded border stroke.
  Card.Canvas.Brush.Style := bsClear;
  Card.Canvas.Pen.Color   := BorderColor;
  Card.Canvas.Pen.Width   := 1;
  Card.Canvas.RoundRect(1, 1, W - 1, H - 1, CORNER_R, CORNER_R);

  // Live values
  if Assigned(FForm.FVkNemuIdleFpsSpin) then
    IdleFps := FForm.FVkNemuIdleFpsSpin.Value
  else
    IdleFps := 30;
  if Assigned(FForm.FVkNemuTimeoutSpin) then
    TimeoutVal := FForm.FVkNemuTimeoutSpin.Value
  else
    TimeoutVal := 2;
  if Assigned(FForm.FVkNemuDelaySpin) then
    DelayVal := FForm.FVkNemuDelaySpin.Value
  else
    DelayVal := 0;
  if Assigned(FForm.FVkNemuInputCombo) and (Trim(FForm.FVkNemuInputCombo.Text) <> '') then
    InputModeStr := LowerCase(Trim(FForm.FVkNemuInputCombo.Text))
  else
    InputModeStr := 'all';

  // Flow geometry
  X2       := W div 2;
  X1       := 56;
  X3       := W - 56;
  Arrow1X  := (X1 + X2) div 2;
  Arrow2X  := (X2 + X3) div 2;
  TitleY   := 9;
  SubY     := 30;
  ArrowY   := 19;

  // Node 1: Active Game
  DrawCentered(X1, TitleY, 'Active Game', 9, [fsBold], Node1Color);
  DrawCentered(X1, SubY, 'Max FPS', 8, [], SubColor);

  // Arrow 1: idle timeout
  DrawCentered(Arrow1X, ArrowY, Format('-[ %ds ]->', [TimeoutVal]), 8, [], ArrowColor);

  // Node 2: Standby
  DrawCentered(X2, TitleY, 'Standby', 9, [fsBold], Node2Color);
  DrawCentered(X2, SubY, Format('%d FPS', [IdleFps]), 8, [fsBold], SubColor);

  // Arrow 2: wake input mode
  DrawCentered(Arrow2X, ArrowY, Format('-[ %s ]->', [InputModeStr]), 8, [], ArrowColor);

  // Node 3: Resume
  DrawCentered(X3, TitleY, 'Resume', 9, [fsBold], Node1Color);
  DrawCentered(X3, SubY, Format('%ds delay', [DelayVal]), 8, [], SubColor);

  Card.Canvas.Pen.Width   := 1;
  Card.Canvas.Brush.Style := bsSolid;
end;


procedure TMangoHudUiHelper.CustomSaveMenuItemClick(Sender: TObject);
begin
  FForm.SaveMangoHudConfigDialog;
end;

procedure TMangoHudUiHelper.CustomLoadMenuItemClick(Sender: TObject);
begin
  FForm.LoadMangoHudConfigDialog;
end;

procedure TMangoHudUiHelper.ShowCustomConfigMenu;
var
  Pt: TPoint;
begin
  if not Assigned(FCustomConfigMenu) then
  begin
    FCustomConfigMenu := TPopupMenu.Create(FForm);

    FCustomSaveItem := TMenuItem.Create(FCustomConfigMenu);
    FCustomSaveItem.Caption := 'Save config';
    FCustomSaveItem.OnClick := @CustomSaveMenuItemClick;
    FCustomConfigMenu.Items.Add(FCustomSaveItem);

    FCustomLoadItem := TMenuItem.Create(FCustomConfigMenu);
    FCustomLoadItem.Caption := 'Load config';
    FCustomLoadItem.OnClick := @CustomLoadMenuItemClick;
    FCustomConfigMenu.Items.Add(FCustomLoadItem);
  end;

  if Assigned(FForm.FPresetLayoutCards[4]) then
  begin
    Pt := FForm.FPresetLayoutCards[4].ClientToScreen(
            Point(0, FForm.FPresetLayoutCards[4].Height + 4));
    if GetEnvironmentVariable('GOVERLAY_TEST_SANDBOX_DIR') = '' then
      FCustomConfigMenu.PopUp(Pt.X, Pt.Y);
  end;
end;

procedure TMangoHudUiHelper.PresetCardClick(Sender: TObject);
var
  Card: TPanel;
  i: Integer;
begin
  with FForm do
  begin
  Card := FindPresetCard(Sender);
  if Card = nil then Exit;
  for i := 0 to 4 do
    if Card = FPresetLayoutCards[i] then
    begin
      if i = 4 then
      begin
        ShowCustomConfigMenu;
        Exit;
      end;
      FActiveLayoutCard := i;
      UpdatePresetCardVisuals;
      ResetMetricGraphs;
      case i of
        0: fullBitBtnClick(fullBitBtn);
        1: basicBitBtnClick(basicBitBtn);
        2: basichorizontalBitBtnClick(basichorizontalBitBtn);
        3: fpsonlyBitBtnClick(fpsonlyBitBtn);
      end;
      SyncAllToggles;
      Exit;
    end;
  for i := 0 to 3 do
    if Card = FPresetColorCards[i] then
    begin
      FActiveColorCard := i;
      UpdatePresetCardVisuals;
      case i of
        0: mangocolorBitBtnClick(mangocolorBitBtn);
        1: goverlayBitBtnClick(goverlayBitBtn);
        2: whitecolorBitBtnClick(whitecolorBitBtn);
        3: afterburnercolorBitBtn1Click(afterburnercolorBitBtn1);
      end;
      Exit;
    end;
  end;
end;


procedure TMangoHudUiHelper.PresetCardMouseEnter(Sender: TObject);
var
  Card, Prev: TPanel;
begin
  with FForm do
  begin
  Card := FindPresetCard(Sender);
  if (Card = nil) or (Card = FHoveredPresetCard) then Exit;
  Prev := FHoveredPresetCard;
  FHoveredPresetCard := Card;
  if Assigned(Prev) then Prev.Invalidate;
  Card.Invalidate;
  end;
end;


procedure TMangoHudUiHelper.PresetCardMouseLeave(Sender: TObject);
var
  Card: TPanel;
  Pos: TPoint;
begin
  with FForm do
  begin
  Card := FindPresetCard(Sender);
  if (Card = nil) or (FHoveredPresetCard <> Card) then Exit;
  // Guard: only clear hover when cursor truly leaves the card bounding box.
  // This prevents spurious clears when moving between child controls
  // (TImage → TLabel within the same card).
  Pos := Card.ScreenToClient(Mouse.CursorPos);
  if not PtInRect(Rect(0, 0, Card.Width, Card.Height), Pos) then
  begin
    FHoveredPresetCard := nil;
    Card.Invalidate;
  end;
  end;
end;

// NAV RAIL — modern sidebar navigation
// ============================================================================


procedure TMangoHudUiHelper.InitVisualTab;
const
  ACCENT_H = 3;
  TITLE_T  = 6;
  TITLE_H  = 22;
  HDR      = ACCENT_H + TITLE_T + TITLE_H + 3;  // = 34

  // Reparent a control directly onto a card, clearing all anchor dependencies.
  procedure Place(C: TControl; Card: TPanel; ALeft, ATop: Integer);
  begin
    C.AnchorSideLeft.Control   := nil;
    C.AnchorSideTop.Control    := nil;
    C.AnchorSideRight.Control  := nil;
    C.AnchorSideBottom.Control := nil;
    C.Anchors := [akLeft, akTop];
    C.Parent  := Card;
    C.Left    := ALeft;
    C.Top     := ATop;
  end;

var
  IsLight: Boolean;
  BarBg, TextColor: TColor;
  SS: WideString;
  BgBox: TPaintBox;
begin
  FVisHoverAnchor := -1;
  with FForm do
  begin
  BgBox := TPaintBox.Create(FForm);
  BgBox.Parent  := visualTabSheet;
  BgBox.Align   := alClient;
  BgBox.OnPaint := @FForm.PresetsBgBoxPaint;

  IsLight   := CurrentTheme = tmLight;
  BarBg     := IfThen(IsLight, $00F2F2F2, $00362E2E);
  TextColor := IfThen(IsLight, LightTextColor, DarkTextColor);

  FVisualHudBar := nil;
  FVisualGpuBar := nil;
  FVisualHudSep := nil;

  // ── Six independent cards, direct children of visualTabSheet ─────────────
  FVisTitleSec := TPanel.Create(FForm);
  FVisTitleSec.Parent  := visualTabSheet;
  FVisTitleSec.Caption := '';
  FVisTitleSec.OnPaint := @FForm.SubCardPaint;
  FVisTitleSubLbl := TLabel.Create(FVisTitleSec);
  FVisTitleSubLbl.Parent := FVisTitleSec;
  StyleMainCard(FVisTitleSec, FVisTitleSubLbl, 'HUD Header && Title');

  FVisTypographySec := TPanel.Create(FForm);
  FVisTypographySec.Parent  := visualTabSheet;
  FVisTypographySec.Caption := '';
  FVisTypographySec.OnPaint := @FForm.SubCardPaint;
  FVisTypoSubLbl := TLabel.Create(FVisTypographySec);
  FVisTypoSubLbl.Parent := FVisTypographySec;
  StyleMainCard(FVisTypographySec, FVisTypoSubLbl, 'Typography');

  FVisCanvasSec := TPanel.Create(FForm);
  FVisCanvasSec.Parent  := visualTabSheet;
  FVisCanvasSec.Caption := '';
  FVisCanvasSec.OnPaint := @FForm.SubCardPaint;
  FVisCanvasSubLbl := TLabel.Create(FVisCanvasSec);
  FVisCanvasSubLbl.Parent := FVisCanvasSec;
  StyleMainCard(FVisCanvasSec, FVisCanvasSubLbl, 'Canvas && Frame');

  FVisScreenSec := TPanel.Create(FForm);
  FVisScreenSec.Parent  := visualTabSheet;
  FVisScreenSec.Caption := '';
  FVisScreenSec.OnPaint := @FForm.SubCardPaint;
  FVisScreenSubLbl := TLabel.Create(FVisScreenSec);
  FVisScreenSubLbl.Parent := FVisScreenSec;
  StyleMainCard(FVisScreenSec, FVisScreenSubLbl, 'Screen Placement');

  FVisFlowSec := TPanel.Create(FForm);
  FVisFlowSec.Parent  := visualTabSheet;
  FVisFlowSec.Caption := '';
  FVisFlowSec.OnPaint := @FForm.SubCardPaint;
  FVisFlowSubLbl := TLabel.Create(FVisFlowSec);
  FVisFlowSubLbl.Parent := FVisFlowSec;
  StyleMainCard(FVisFlowSec, FVisFlowSubLbl, 'Flow && Grid');

  FVisSystemSec := TPanel.Create(FForm);
  FVisSystemSec.Parent  := visualTabSheet;
  FVisSystemSec.Caption := '';
  FVisSystemSec.OnPaint := @FForm.SubCardPaint;
  FVisSystemSubLbl := TLabel.Create(FVisSystemSec);
  FVisSystemSubLbl.Parent := FVisSystemSec;
  StyleMainCard(FVisSystemSec, FVisSystemSubLbl, 'Display && System');

  FVisualCards[0] := FVisTitleSec;
  FVisualCards[1] := FVisTypographySec;
  FVisualCards[2] := FVisCanvasSec;
  FVisualCards[3] := FVisScreenSec;
  FVisualCards[4] := FVisFlowSec;
  FVisualCards[5] := FVisSystemSec;
  FVisAppearanceCard := FVisTitleSec;
  FVisLayoutCard := FVisScreenSec;

  Place(verticalRadioButton, FVisFlowSec, -100, -100);
  Place(horizontalRadioButton, FVisFlowSec, -100, -100);
  Place(squareRadioButton, FVisCanvasSec, -100, -100);
  Place(roundRadioButton, FVisCanvasSec, -100, -100);
  verticalRadioButton.Visible := False;
  horizontalRadioButton.Visible := False;
  squareRadioButton.Visible   := False;
  roundRadioButton.Visible    := False;
  pcidevComboBox.Visible := True;
  pcidevComboBox.Parent  := FVisSystemSec;
  hudonoffComboBox.Visible    := False;

  // ── Controls: Appearance Card ────────────────────────────────────────────
  // HUD Title & Color Palette Preset
  FVisHudTitleLbl := TLabel.Create(FVisTitleSec);
  FVisHudTitleLbl.Parent      := FVisTitleSec;
  FVisHudTitleLbl.Caption     := 'HUD Title:';
  FVisHudTitleLbl.Font.Color  := TextColor;
  FVisHudTitleLbl.Transparent := True;
  Place(hudtitleEdit, FVisTitleSec, 12, 30);
  hudtitleEdit.Parent      := FVisTitleSec;
  hudtitleEdit.Color       := BarBg;
  hudtitleEdit.Font.Color  := TextColor;
  hudtitleEdit.BorderStyle := bsSingle;
  hudtitleEdit.Height      := 26;

  FVisColorPresetLbl := TLabel.Create(FVisTitleSec);
  FVisColorPresetLbl.Parent      := FVisTitleSec;
  FVisColorPresetLbl.Caption     := 'Palette:';
  FVisColorPresetLbl.Font.Color  := TextColor;
  FVisColorPresetLbl.Transparent := True;

  FColorPresetCombo := TComboBox.Create(FVisTitleSec);
  FColorPresetCombo.Parent   := FVisTitleSec;
  FColorPresetCombo.Style    := csDropDownList;
  FColorPresetCombo.Height   := 26;
  FColorPresetCombo.Width    := 138;
  FColorPresetCombo.Items.Add('Custom');
  FColorPresetCombo.Items.Add('Color-Coded Stats');
  FColorPresetCombo.Items.Add('Uniform (Inherit)');
  FColorPresetCombo.ItemIndex := 2;
  FColorPresetCombo.ShowHint := True;
  FColorPresetCombo.Hint     := 'Color scheme for native sensor table and FPS/frametime values';
  FColorPresetCombo.OnChange := @ColorPresetComboChange;
  SS := GetComboBoxStyleSheet(CurrentTheme = tmDark);
  if FColorPresetCombo.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FColorPresetCombo.Handle).Widget, @SS);

  // Typography Sub-Panel controls
  FVisFontFamilyLbl := TLabel.Create(FVisTypographySec);
  FVisFontFamilyLbl.Parent      := FVisTypographySec;
  FVisFontFamilyLbl.Caption     := 'Font family:';
  FVisFontFamilyLbl.Font.Color  := TextColor;
  FVisFontFamilyLbl.Transparent := True;
  Place(fontComboBox, FVisTypographySec, 10, 36);
  fontComboBox.Height := 28;

  FVisFontColorLbl := TLabel.Create(FVisTypographySec);
  FVisFontColorLbl.Parent      := FVisTypographySec;
  FVisFontColorLbl.Caption     := 'Color:';
  FVisFontColorLbl.Font.Color  := TextColor;
  FVisFontColorLbl.Transparent := True;
  Place(FontcolorButton, FVisTypographySec, 50, 72);
  FontcolorButton.Color := BarBg;
  FontcolorButton.SetBounds(50, 72, 28, 24);
  FontcolorButton.OnColorChanged := @FontColorButtonChanged;
  fontcolorLabel.Visible := False;

  FVisTextAlphaLbl := TLabel.Create(FVisTypographySec);
  FVisTextAlphaLbl.Parent      := FVisTypographySec;
  FVisTextAlphaLbl.Caption     := 'Alpha:';
  FVisTextAlphaLbl.Font.Color  := TextColor;
  FVisTextAlphaLbl.Transparent := True;

  FTextAlphaSpin := TSpinEdit.Create(FVisTypographySec);
  FTextAlphaSpin.Parent   := FVisTypographySec;
  FTextAlphaSpin.MinValue := 0;
  FTextAlphaSpin.MaxValue := 100;
  FTextAlphaSpin.Value    := 100;
  FTextAlphaSpin.Width    := 52;
  FTextAlphaSpin.Height   := 24;
  FTextAlphaSpin.ShowHint := True;
  FTextAlphaSpin.Hint     := 'Text and gauge opacity (0 to 100%)';
  FTextAlphaSpin.OnChange := @TextAlphaSpinChange;

  FVisTextAlphaPctLbl := TLabel.Create(FVisTypographySec);
  FVisTextAlphaPctLbl.Parent      := FVisTypographySec;
  FVisTextAlphaPctLbl.Caption     := '%';
  FVisTextAlphaPctLbl.Font.Color  := TextColor;
  FVisTextAlphaPctLbl.Transparent := True;

  FHudDpiScaleToggle := TToggleSwitch.Create(FForm);
  FHudDpiScaleToggle.Parent   := FVisTypographySec;
  FHudDpiScaleToggle.Caption  := '';
  FHudDpiScaleToggle.Height   := 20;
  FHudDpiScaleToggle.Width    := FHudDpiScaleToggle.GetOptimalWidth;
  FHudDpiScaleToggle.ShowHint := True;
  FHudDpiScaleToggle.Hint     := 'Scale HUD automatically with display DPI (hud_dpi_scale)';
  FHudDpiScaleToggle.OnChange := @SensorStyleSpinChange;
  FVisualToggles.Add(FHudDpiScaleToggle);

  FHudDpiScaleLbl := TLabel.Create(FVisTypographySec);
  FHudDpiScaleLbl.Parent      := FVisTypographySec;
  FHudDpiScaleLbl.Caption     := 'DPI';
  FHudDpiScaleLbl.Font.Color  := TextColor;
  FHudDpiScaleLbl.Transparent := True;
  FHudDpiScaleLbl.Cursor      := crHandPoint;
  FHudDpiScaleLbl.OnClick     := @VisToggleLabelClick;

  FVisTextShadowLbl := TLabel.Create(FVisTypographySec);
  FVisTextShadowLbl.Parent      := FVisTypographySec;
  FVisTextShadowLbl.Caption     := 'Shadow';
  FVisTextShadowLbl.Font.Color  := TextColor;
  FVisTextShadowLbl.Transparent := True;
  FVisTextShadowLbl.Cursor      := crHandPoint;
  FVisTextShadowLbl.OnClick     := @VisToggleLabelClick;

  FtextshadowToggle := TToggleSwitch.Create(FForm);
  FtextshadowToggle.Parent   := FVisTypographySec;
  FtextshadowToggle.Caption  := '';
  FtextshadowToggle.Height   := 20;
  FtextshadowToggle.Width    := FtextshadowToggle.GetOptimalWidth;
  FtextshadowToggle.ShowHint := True;
  FtextshadowToggle.Hint     := 'Subtle drop shadow under HUD text for contrast on transparent backgrounds';
  FtextshadowToggle.OnChange := @FForm.GenericControlChange;
  FVisualToggles.Add(FtextshadowToggle);

  FTextShadowColorBtn := TColorButton.Create(FVisTypographySec);
  FTextShadowColorBtn.Parent          := FVisTypographySec;
  FTextShadowColorBtn.BorderWidth     := 2;
  FTextShadowColorBtn.ButtonColorSize := 16;
  FTextShadowColorBtn.ButtonColor     := clBlack;
  FTextShadowColorBtn.Color           := clDefault;
  FTextShadowColorBtn.Flat            := True;
  FTextShadowColorBtn.SetBounds(90, 90, 24, 24);
  FTextShadowColorBtn.ShowHint        := True;
  FTextShadowColorBtn.Hint            := 'Text shadow color (text_shadow_color)';
  FTextShadowColorBtn.OnColorChanged  := @ColorSwatchChanged;

  FVisOutlineLbl := TLabel.Create(FVisTypographySec);
  FVisOutlineLbl.Parent      := FVisTypographySec;
  FVisOutlineLbl.Caption     := 'Outline';
  FVisOutlineLbl.Font.Color  := TextColor;
  FVisOutlineLbl.Transparent := True;
  FVisOutlineLbl.Cursor      := crHandPoint;
  FVisOutlineLbl.OnClick     := @VisToggleLabelClick;

  if not Assigned(textoutlineCheckBox) then
  begin
    textoutlineCheckBox := TCheckBox.Create(FVisTypographySec);
    textoutlineCheckBox.Name := 'textoutlineCheckBox';
    textoutlineCheckBox.Parent := FVisTypographySec;
    textoutlineCheckBox.Caption := 'Text outline';
    textoutlineCheckBox.Visible := False;
  end;
  textoutlineCheckBox.Checked := True;
  textoutlineCheckBox.Hint := 'Text outline' + LineEnding + 'Renders high-contrast outline around text';
  textoutlineCheckBox.ShowHint := True;
  FtextoutlineToggle := TToggleSwitch.Create(FForm);
  FtextoutlineToggle.Parent := FVisTypographySec;
  FtextoutlineToggle.LinkToCheckBox(textoutlineCheckBox);
  FtextoutlineToggle.Caption := '';
  FtextoutlineToggle.Height := 20;
  FtextoutlineToggle.Width  := FtextoutlineToggle.GetOptimalWidth;
  FVisualToggles.Add(FtextoutlineToggle);

  FVisOutlineStyleLbl := TLabel.Create(FVisTypographySec);
  FVisOutlineStyleLbl.Parent      := FVisTypographySec;
  FVisOutlineStyleLbl.Caption     := 'Outline:';
  FVisOutlineStyleLbl.Visible     := False;

  FOutlineColorButton := TColorButton.Create(FVisTypographySec);
  FOutlineColorButton.Parent          := FVisTypographySec;
  FOutlineColorButton.BorderWidth     := 2;
  FOutlineColorButton.ButtonColorSize := 16;
  FOutlineColorButton.ButtonColor     := clBlack;
  FOutlineColorButton.Color           := clDefault;
  FOutlineColorButton.Flat            := True;
  FOutlineColorButton.SetBounds(70, 90, 24, 24);
  FOutlineColorButton.ShowHint        := True;
  FOutlineColorButton.Hint            := 'Text outline color';
  FOutlineColorButton.OnColorChanged  := @FForm.GenericControlClick;

  FVisOutlineThickLbl := TLabel.Create(FVisTypographySec);
  FVisOutlineThickLbl.Parent      := FVisTypographySec;
  FVisOutlineThickLbl.Caption     := 'Width:';
  FVisOutlineThickLbl.Visible     := False;

  FOutlineThickSpin := TFloatSpinEdit.Create(FVisTypographySec);
  FOutlineThickSpin.Parent        := FVisTypographySec;
  FOutlineThickSpin.MinValue      := 0.5;
  FOutlineThickSpin.MaxValue      := 5.0;
  FOutlineThickSpin.Increment     := 0.5;
  FOutlineThickSpin.DecimalPlaces := 1;
  FOutlineThickSpin.Value         := 1.5;
  FOutlineThickSpin.Width         := 52;
  FOutlineThickSpin.Height        := 24;
  FOutlineThickSpin.ShowHint      := True;
  FOutlineThickSpin.Hint          := 'Text outline thickness (px)';
  FOutlineThickSpin.OnChange      := @FForm.GenericControlChange;

  FVisFontSizeLbl := TLabel.Create(FVisTypographySec);
  FVisFontSizeLbl.Parent      := FVisTypographySec;
  FVisFontSizeLbl.Caption     := 'Size:';
  FVisFontSizeLbl.Font.Color  := TextColor;
  FVisFontSizeLbl.Transparent := True;
  fontLabel.Visible := False;

  Place(fontsizeTrackBar, FVisTypographySec, 50, 117);
  fontsizeTrackBar.Color := BarBg;
  fontsizeTrackBar.ParentColor := False;
  fontsizeTrackBar.TickStyle := tsNone;

  Place(fontsizevalueLabel, FVisTypographySec, 200, 119);
  fontsizevalueLabel.Font.Color   := CLR_TEXT_ACCENT;
  fontsizevalueLabel.Font.Style   := [fsBold];
  fontsizevalueLabel.Transparent := True;

  FFontScaleLbl := TLabel.Create(FVisTypographySec);
  FFontScaleLbl.Parent      := FVisTypographySec;
  FFontScaleLbl.Caption     := 'Scale:';
  FFontScaleLbl.Font.Color  := TextColor;
  FFontScaleLbl.Transparent := True;

  FFontScaleSpin := TFloatSpinEdit.Create(FVisTypographySec);
  FFontScaleSpin.Parent        := FVisTypographySec;
  FFontScaleSpin.MinValue      := 0.50;
  FFontScaleSpin.MaxValue      := 2.50;
  FFontScaleSpin.Increment     := 0.05;
  FFontScaleSpin.DecimalPlaces := 2;
  FFontScaleSpin.Value         := 1.00;
  FFontScaleSpin.Width         := 60;
  FFontScaleSpin.Height        := 24;
  FFontScaleSpin.ShowHint      := True;
  FFontScaleSpin.Hint          := 'Global HUD font scale multiplier (font_scale)';
  FFontScaleSpin.OnChange      := @SensorStyleSpinChange;

  FFontSizeSecLbl := TLabel.Create(FVisTypographySec);
  FFontSizeSecLbl.Parent      := FVisTypographySec;
  FFontSizeSecLbl.Caption     := 'Sec:';
  FFontSizeSecLbl.Font.Color  := TextColor;
  FFontSizeSecLbl.Transparent := True;

  FFontSizeSecSpin := TSpinEdit.Create(FVisTypographySec);
  FFontSizeSecSpin.Parent   := FVisTypographySec;
  FFontSizeSecSpin.MinValue := 0;
  FFontSizeSecSpin.MaxValue := 96;
  FFontSizeSecSpin.Value    := 0;
  FFontSizeSecSpin.Width    := 52;
  FFontSizeSecSpin.Height   := 24;
  FFontSizeSecSpin.ShowHint := True;
  FFontSizeSecSpin.Hint     := 'Secondary HUD font size (font_size_secondary, 0 = Auto)';
  FFontSizeSecSpin.OnChange := @SensorStyleSpinChange;

  FVisSensorFontLbl := TLabel.Create(FVisTypographySec);
  FVisSensorFontLbl.Parent      := FVisTypographySec;
  FVisSensorFontLbl.Caption     := 'Sensor:';
  FVisSensorFontLbl.Font.Color  := TextColor;
  FVisSensorFontLbl.Transparent := True;

  FSensorFontSizeSpin := TSpinEdit.Create(FVisTypographySec);
  FSensorFontSizeSpin.Parent   := FVisTypographySec;
  FSensorFontSizeSpin.MinValue := 0;
  FSensorFontSizeSpin.MaxValue := 96;
  FSensorFontSizeSpin.Value    := 0;
  FSensorFontSizeSpin.Width    := 52;
  FSensorFontSizeSpin.Height   := 24;
  FSensorFontSizeSpin.ShowHint := True;
  FSensorFontSizeSpin.Hint     := 'Independent font size for the sensor table (0 = Auto)';
  FSensorFontSizeSpin.OnChange := @SensorStyleSpinChange;

  FSensorFontHintLbl := TLabel.Create(FVisTypographySec);
  FSensorFontHintLbl.Parent      := FVisTypographySec;
  FSensorFontHintLbl.Caption     := 'px (0 = Auto)';
  FSensorFontHintLbl.Visible     := False;

  FGraphFontLbl := TLabel.Create(FVisTypographySec);
  FGraphFontLbl.Parent      := FVisTypographySec;
  FGraphFontLbl.Caption     := 'Graph:';
  FGraphFontLbl.Font.Color  := TextColor;
  FGraphFontLbl.Transparent := True;

  FGraphFontSizeSpin := TSpinEdit.Create(FVisTypographySec);
  FGraphFontSizeSpin.Parent   := FVisTypographySec;
  FGraphFontSizeSpin.MinValue := 0;
  FGraphFontSizeSpin.MaxValue := 96;
  FGraphFontSizeSpin.Value    := 0;
  FGraphFontSizeSpin.Width    := 52;
  FGraphFontSizeSpin.Height   := 24;
  FGraphFontSizeSpin.ShowHint := True;
  FGraphFontSizeSpin.Hint     := 'Font size for frametime axis and graph labels (graph_font_size, 0 = Auto)';
  FGraphFontSizeSpin.OnChange := @SensorStyleSpinChange;

  FSensorGrpFontLbl := TLabel.Create(FVisTypographySec);
  FSensorGrpFontLbl.Parent      := FVisTypographySec;
  FSensorGrpFontLbl.Caption     := 'Grp font:';
  FSensorGrpFontLbl.Font.Color  := TextColor;
  FSensorGrpFontLbl.Transparent := True;

  FSensorGrpFontSizeSpin := TSpinEdit.Create(FVisTypographySec);
  FSensorGrpFontSizeSpin.Parent   := FVisTypographySec;
  FSensorGrpFontSizeSpin.MinValue := 0;
  FSensorGrpFontSizeSpin.MaxValue := 96;
  FSensorGrpFontSizeSpin.Value    := 0;
  FSensorGrpFontSizeSpin.Width    := 52;
  FSensorGrpFontSizeSpin.Height   := 24;
  FSensorGrpFontSizeSpin.ShowHint := True;
  FSensorGrpFontSizeSpin.Hint     := 'Sensor group heading font size (sensor_group_font_size, 0 = Auto)';
  FSensorGrpFontSizeSpin.OnChange := @SensorStyleSpinChange;

  FSensorHdrFontLbl := TLabel.Create(FVisTypographySec);
  FSensorHdrFontLbl.Parent      := FVisTypographySec;
  FSensorHdrFontLbl.Caption     := 'Hdr font:';
  FSensorHdrFontLbl.Font.Color  := TextColor;
  FSensorHdrFontLbl.Transparent := True;

  FSensorHdrFontSizeSpin := TSpinEdit.Create(FVisTypographySec);
  FSensorHdrFontSizeSpin.Parent   := FVisTypographySec;
  FSensorHdrFontSizeSpin.MinValue := 0;
  FSensorHdrFontSizeSpin.MaxValue := 96;
  FSensorHdrFontSizeSpin.Value    := 0;
  FSensorHdrFontSizeSpin.Width    := 52;
  FSensorHdrFontSizeSpin.Height   := 24;
  FSensorHdrFontSizeSpin.ShowHint := True;
  FSensorHdrFontSizeSpin.Hint     := 'Sensor column header font size (sensor_header_font_size, 0 = Auto)';
  FSensorHdrFontSizeSpin.OnChange := @SensorStyleSpinChange;

  // Compact granular color swatches inside Typography card
  FSensorGroupColorLbl := TLabel.Create(FVisTypographySec);
  FSensorGroupColorLbl.Parent := FVisTypographySec; FSensorGroupColorLbl.Caption := 'Grp:'; FSensorGroupColorLbl.Font.Color := TextColor; FSensorGroupColorLbl.Transparent := True; FSensorGroupColorLbl.AutoSize := False;
  FSensorGroupColorBtn := TColorButton.Create(FVisTypographySec);
  FSensorGroupColorBtn.Parent := FVisTypographySec; FSensorGroupColorBtn.BorderWidth := 2; FSensorGroupColorBtn.ButtonColorSize := 14; FSensorGroupColorBtn.ButtonColor := $0044AAFF; FSensorGroupColorBtn.Flat := True; FSensorGroupColorBtn.ShowHint := True; FSensorGroupColorBtn.Hint := 'Sensor Group Color (sensor_group_color)'; FSensorGroupColorBtn.OnColorChanged := @ColorSwatchChanged;

  FSensorHeaderColorLbl := TLabel.Create(FVisTypographySec);
  FSensorHeaderColorLbl.Parent := FVisTypographySec; FSensorHeaderColorLbl.Caption := 'Hdr:'; FSensorHeaderColorLbl.Font.Color := TextColor; FSensorHeaderColorLbl.Transparent := True; FSensorHeaderColorLbl.AutoSize := False;
  FSensorHeaderColorBtn := TColorButton.Create(FVisTypographySec);
  FSensorHeaderColorBtn.Parent := FVisTypographySec; FSensorHeaderColorBtn.BorderWidth := 2; FSensorHeaderColorBtn.ButtonColorSize := 14; FSensorHeaderColorBtn.ButtonColor := $00B8A89A; FSensorHeaderColorBtn.Flat := True; FSensorHeaderColorBtn.ShowHint := True; FSensorHeaderColorBtn.Hint := 'Sensor Table Header Color (sensor_header_color)'; FSensorHeaderColorBtn.OnColorChanged := @ColorSwatchChanged;

  FSensorLabelColorLbl := TLabel.Create(FVisTypographySec);
  FSensorLabelColorLbl.Parent := FVisTypographySec; FSensorLabelColorLbl.Caption := 'Lbl:'; FSensorLabelColorLbl.Font.Color := TextColor; FSensorLabelColorLbl.Transparent := True; FSensorLabelColorLbl.AutoSize := False;
  FSensorLabelColorBtn := TColorButton.Create(FVisTypographySec);
  FSensorLabelColorBtn.Parent := FVisTypographySec; FSensorLabelColorBtn.BorderWidth := 2; FSensorLabelColorBtn.ButtonColorSize := 14; FSensorLabelColorBtn.ButtonColor := $00EDE6E0; FSensorLabelColorBtn.Flat := True; FSensorLabelColorBtn.ShowHint := True; FSensorLabelColorBtn.Hint := 'Sensor Label Color (sensor_label_color)'; FSensorLabelColorBtn.OnColorChanged := @ColorSwatchChanged;

  FSensorCurColorLbl := TLabel.Create(FVisTypographySec);
  FSensorCurColorLbl.Parent := FVisTypographySec; FSensorCurColorLbl.Caption := 'Cur:'; FSensorCurColorLbl.Font.Color := TextColor; FSensorCurColorLbl.Transparent := True; FSensorCurColorLbl.AutoSize := False;
  FSensorCurColorBtn := TColorButton.Create(FVisTypographySec);
  FSensorCurColorBtn.Parent := FVisTypographySec; FSensorCurColorBtn.BorderWidth := 2; FSensorCurColorBtn.ButtonColorSize := 14; FSensorCurColorBtn.ButtonColor := $00FFFFFF; FSensorCurColorBtn.Flat := True; FSensorCurColorBtn.ShowHint := True; FSensorCurColorBtn.Hint := 'Current Value Color (sensor_cur_color)'; FSensorCurColorBtn.OnColorChanged := @ColorSwatchChanged;

  FSensorMinColorLbl := TLabel.Create(FVisTypographySec);
  FSensorMinColorLbl.Parent := FVisTypographySec; FSensorMinColorLbl.Caption := 'Min:'; FSensorMinColorLbl.Font.Color := TextColor; FSensorMinColorLbl.Transparent := True; FSensorMinColorLbl.AutoSize := False;
  FSensorMinColorBtn := TColorButton.Create(FVisTypographySec);
  FSensorMinColorBtn.Parent := FVisTypographySec; FSensorMinColorBtn.BorderWidth := 2; FSensorMinColorBtn.ButtonColorSize := 14; FSensorMinColorBtn.ButtonColor := $00E6E15C; FSensorMinColorBtn.Flat := True; FSensorMinColorBtn.ShowHint := True; FSensorMinColorBtn.Hint := 'Min Value Color (sensor_min_color)'; FSensorMinColorBtn.OnColorChanged := @ColorSwatchChanged;

  FSensorMaxColorLbl := TLabel.Create(FVisTypographySec);
  FSensorMaxColorLbl.Parent := FVisTypographySec; FSensorMaxColorLbl.Caption := 'Max:'; FSensorMaxColorLbl.Font.Color := TextColor; FSensorMaxColorLbl.Transparent := True; FSensorMaxColorLbl.AutoSize := False;
  FSensorMaxColorBtn := TColorButton.Create(FVisTypographySec);
  FSensorMaxColorBtn.Parent := FVisTypographySec; FSensorMaxColorBtn.BorderWidth := 2; FSensorMaxColorBtn.ButtonColorSize := 14; FSensorMaxColorBtn.ButtonColor := $00727BFF; FSensorMaxColorBtn.Flat := True; FSensorMaxColorBtn.ShowHint := True; FSensorMaxColorBtn.Hint := 'Max Value Color (sensor_max_color)'; FSensorMaxColorBtn.OnColorChanged := @ColorSwatchChanged;

  FSensorAvgColorLbl := TLabel.Create(FVisTypographySec);
  FSensorAvgColorLbl.Parent := FVisTypographySec; FSensorAvgColorLbl.Caption := 'Avg:'; FSensorAvgColorLbl.Font.Color := TextColor; FSensorAvgColorLbl.Transparent := True; FSensorAvgColorLbl.AutoSize := False;
  FSensorAvgColorBtn := TColorButton.Create(FVisTypographySec);
  FSensorAvgColorBtn.Parent := FVisTypographySec; FSensorAvgColorBtn.BorderWidth := 2; FSensorAvgColorBtn.ButtonColorSize := 14; FSensorAvgColorBtn.ButtonColor := $0060CCF2; FSensorAvgColorBtn.Flat := True; FSensorAvgColorBtn.ShowHint := True; FSensorAvgColorBtn.Hint := 'Avg Value Color (sensor_avg_color)'; FSensorAvgColorBtn.OnColorChanged := @ColorSwatchChanged;

  FFpsValueColorLbl := TLabel.Create(FVisTypographySec);
  FFpsValueColorLbl.Parent := FVisTypographySec; FFpsValueColorLbl.Caption := 'FPS:'; FFpsValueColorLbl.Font.Color := TextColor; FFpsValueColorLbl.Transparent := True; FFpsValueColorLbl.AutoSize := False;
  FFpsValueColorBtn := TColorButton.Create(FVisTypographySec);
  FFpsValueColorBtn.Parent := FVisTypographySec; FFpsValueColorBtn.BorderWidth := 2; FFpsValueColorBtn.ButtonColorSize := 14; FFpsValueColorBtn.ButtonColor := $008CE87C; FFpsValueColorBtn.Flat := True; FFpsValueColorBtn.ShowHint := True; FFpsValueColorBtn.Hint := 'FPS Value Color (fps_value_color)'; FFpsValueColorBtn.OnColorChanged := @ColorSwatchChanged;

  FFrametimeValueColorLbl := TLabel.Create(FVisTypographySec);
  FFrametimeValueColorLbl.Parent := FVisTypographySec; FFrametimeValueColorLbl.Caption := 'FT:'; FFrametimeValueColorLbl.Font.Color := TextColor; FFrametimeValueColorLbl.Transparent := True; FFrametimeValueColorLbl.AutoSize := False;
  FFrametimeValueColorBtn := TColorButton.Create(FVisTypographySec);
  FFrametimeValueColorBtn.Parent := FVisTypographySec; FFrametimeValueColorBtn.BorderWidth := 2; FFrametimeValueColorBtn.ButtonColorSize := 14; FFrametimeValueColorBtn.ButtonColor := $00FFD264; FFrametimeValueColorBtn.Flat := True; FFrametimeValueColorBtn.ShowHint := True; FFrametimeValueColorBtn.Hint := 'Frametime Value Color (frametime_value_color)'; FFrametimeValueColorBtn.OnColorChanged := @ColorSwatchChanged;

  FStatusColorLbl := TLabel.Create(FVisTypographySec);
  FStatusColorLbl.Parent := FVisTypographySec; FStatusColorLbl.Caption := 'Sts:'; FStatusColorLbl.Font.Color := TextColor; FStatusColorLbl.Transparent := True; FStatusColorLbl.AutoSize := False;
  FStatusColorBtn := TColorButton.Create(FVisTypographySec);
  FStatusColorBtn.Parent := FVisTypographySec; FStatusColorBtn.BorderWidth := 2; FStatusColorBtn.ButtonColorSize := 14; FStatusColorBtn.ButtonColor := $008CE87C; FStatusColorBtn.Flat := True; FStatusColorBtn.ShowHint := True; FStatusColorBtn.Hint := 'Status / Reset Toast Color (status_color)'; FStatusColorBtn.OnColorChanged := @ColorSwatchChanged;

  FColorPaletteBtn := TBitBtn.Create(FVisTypographySec);
  FColorPaletteBtn.Parent := FVisTypographySec;
  FColorPaletteBtn.Caption := 'All Colors...';
  FColorPaletteBtn.Cursor := crHandPoint;
  FColorPaletteBtn.ShowHint := True;
  FColorPaletteBtn.Hint := 'Configure base text, outline, frametime, engine, sensor, FPS and shadow colors';
  FColorPaletteBtn.OnClick := @OpenColorPaletteDialog;
  StyleBitBtnTheme(FColorPaletteBtn, TextColor, BarBg);

  // Canvas & Frame Sub-Panel controls
  FVisBgColorLbl := TLabel.Create(FVisCanvasSec);
  FVisBgColorLbl.Parent      := FVisCanvasSec;
  FVisBgColorLbl.Caption     := 'Background color:';
  FVisBgColorLbl.Font.Color  := TextColor;
  FVisBgColorLbl.Transparent := True;
  backgroundLabel.Visible := False;
  Place(hudbackgroundColorButton, FVisCanvasSec, 130, 100);
  hudbackgroundColorButton.Color := BarBg;
  hudbackgroundColorButton.SetBounds(130, 100, 28, 24);

  FVisTransparentBgLbl := TLabel.Create(FVisCanvasSec);
  FVisTransparentBgLbl.Parent      := FVisCanvasSec;
  FVisTransparentBgLbl.Caption     := '0% Transparent';
  FVisTransparentBgLbl.Font.Color  := TextColor;
  FVisTransparentBgLbl.Transparent := True;
  FVisTransparentBgLbl.Cursor      := crHandPoint;
  FVisTransparentBgLbl.OnClick     := @VisToggleLabelClick;

  FTransparentBgToggle := TToggleSwitch.Create(FForm);
  FTransparentBgToggle.Parent   := FVisCanvasSec;
  FTransparentBgToggle.Caption  := '';
  FTransparentBgToggle.Height   := 20;
  FTransparentBgToggle.Width    := FTransparentBgToggle.GetOptimalWidth;
  FTransparentBgToggle.ShowHint := True;
  FTransparentBgToggle.Hint     := 'Completely transparent overlay background (0% opacity across all HUD panels and plots)';
  FTransparentBgToggle.OnChange := @TransparentBgToggleChange;
  FVisualToggles.Add(FTransparentBgToggle);

  FVisBorderPillLbl := TLabel.Create(FVisCanvasSec);
  FVisBorderPillLbl.Parent      := FVisCanvasSec;
  FVisBorderPillLbl.Caption     := 'Corners:';
  FVisBorderPillLbl.Font.Color  := TextColor;
  FVisBorderPillLbl.Transparent := True;

  FVisBorderPillBtn := TBitBtn.Create(FVisCanvasSec);
  FVisBorderPillBtn.Parent  := FVisCanvasSec;
  FVisBorderPillBtn.Cursor  := crHandPoint;
  FVisBorderPillBtn.OnClick := @VisBorderPillBtnClick;

  FVisAlphaLbl := TLabel.Create(FVisCanvasSec);
  FVisAlphaLbl.Parent      := FVisCanvasSec;
  FVisAlphaLbl.Caption     := 'Opacity:';
  FVisAlphaLbl.Font.Color  := TextColor;
  FVisAlphaLbl.Transparent := True;
  transparencyLabel.Visible := False;

  Place(transpTrackBar, FVisCanvasSec, 66, 134);
  transpTrackBar.Color := BarBg;
  transpTrackBar.ParentColor := False;
  transpTrackBar.TickStyle := tsNone;

  FBgAlphaSpin := TSpinEdit.Create(FVisCanvasSec);
  FBgAlphaSpin.Parent   := FVisCanvasSec;
  FBgAlphaSpin.MinValue := 0;
  FBgAlphaSpin.MaxValue := 100;
  FBgAlphaSpin.Value    := 60;
  FBgAlphaSpin.Width    := 56;
  FBgAlphaSpin.Height   := 24;
  FBgAlphaSpin.ShowHint := True;
  FBgAlphaSpin.Hint     := 'Background opacity percentage (0 to 100%)';
  FBgAlphaSpin.OnChange := @BgAlphaSpinChange;

  Place(alphavalueLabel, FVisCanvasSec, 200, 136);
  alphavalueLabel.Font.Color   := CLR_TEXT_ACCENT;
  alphavalueLabel.Font.Style   := [fsBold];
  alphavalueLabel.Transparent := True;

  FVisSepSensorBgLbl := TLabel.Create(FVisCanvasSec);
  FVisSepSensorBgLbl.Parent      := FVisCanvasSec;
  FVisSepSensorBgLbl.Caption     := 'Sensor table bg:';
  FVisSepSensorBgLbl.Font.Color  := TextColor;
  FVisSepSensorBgLbl.Transparent := True;
  FVisSepSensorBgLbl.Cursor      := crHandPoint;
  FVisSepSensorBgLbl.OnClick     := @VisToggleLabelClick;

  FSepSensorBgToggle := TToggleSwitch.Create(FForm);
  FSepSensorBgToggle.Parent   := FVisCanvasSec;
  FSepSensorBgToggle.Caption  := '';
  FSepSensorBgToggle.Height   := 20;
  FSepSensorBgToggle.Width    := FSepSensorBgToggle.GetOptimalWidth;
  FSepSensorBgToggle.ShowHint := True;
  FSepSensorBgToggle.Hint     := 'Override background opacity separately for the native sensor table';
  FSepSensorBgToggle.OnChange := @SepSensorBgToggleChange;
  FVisualToggles.Add(FSepSensorBgToggle);

  FSensorBgAlphaSpin := TSpinEdit.Create(FVisCanvasSec);
  FSensorBgAlphaSpin.Parent   := FVisCanvasSec;
  FSensorBgAlphaSpin.MinValue := 0;
  FSensorBgAlphaSpin.MaxValue := 100;
  FSensorBgAlphaSpin.Value    := 50;
  FSensorBgAlphaSpin.Enabled  := False;
  FSensorBgAlphaSpin.Width    := 56;
  FSensorBgAlphaSpin.Height   := 24;
  FSensorBgAlphaSpin.ShowHint := True;
  FSensorBgAlphaSpin.Hint     := 'Separate sensor table background opacity (0 to 100%)';
  FSensorBgAlphaSpin.OnChange := @SensorBgAlphaSpinChange;

  FVisSensorBgPctLbl := TLabel.Create(FVisCanvasSec);
  FVisSensorBgPctLbl.Parent      := FVisCanvasSec;
  FVisSensorBgPctLbl.Caption     := '%';
  FVisSensorBgPctLbl.Font.Color  := TextColor;
  FVisSensorBgPctLbl.Transparent := True;

  FVisRadiusLbl := TLabel.Create(FVisCanvasSec);
  FVisRadiusLbl.Parent      := FVisCanvasSec;
  FVisRadiusLbl.Caption     := 'Corner radius:';
  FVisRadiusLbl.Font.Color  := TextColor;
  FVisRadiusLbl.Transparent := True;

  FroundradiusTrackBar := TTrackBar.Create(FVisCanvasSec);
  FroundradiusTrackBar.Parent     := FVisCanvasSec;
  FroundradiusTrackBar.Min        := 0;
  FroundradiusTrackBar.Max        := 25;
  FroundradiusTrackBar.Position   := 10;
  FroundradiusTrackBar.TickStyle  := tsNone;
  FroundradiusTrackBar.Color      := BarBg;
  FroundradiusTrackBar.ParentColor := False;
  FroundradiusTrackBar.OnChange   := @RoundRadiusTrackBarChange;

  FroundradiusvalueLabel := TLabel.Create(FVisCanvasSec);
  FroundradiusvalueLabel.Parent      := FVisCanvasSec;
  FroundradiusvalueLabel.Caption     := '10px';
  FroundradiusvalueLabel.Font.Color  := CLR_TEXT_ACCENT;
  FroundradiusvalueLabel.Font.Style  := [fsBold];
  FroundradiusvalueLabel.Transparent := True;

  // ── Controls: Layout Card ────────────────────────────────────────────────
  // Screen Placement Sub-Panel controls
  Place(topleftRadioButton,      FVisScreenSec, 10, 30);
  Place(topcenterRadioButton,    FVisScreenSec, 50, 30);
  Place(toprightRadioButton,     FVisScreenSec, 90, 30);
  Place(middleleftRadioButton,   FVisScreenSec, 10, 80);
  Place(middlerightRadioButton,  FVisScreenSec, 90, 80);
  Place(bottomleftRadioButton,   FVisScreenSec, 10, 130);
  Place(bottomcenterRadioButton, FVisScreenSec, 50, 130);
  Place(bottomrightRadioButton,  FVisScreenSec, 90, 130);

  topleftRadioButton.Visible      := False;
  topcenterRadioButton.Visible    := False;
  toprightRadioButton.Visible     := False;
  middleleftRadioButton.Visible   := False;
  middlerightRadioButton.Visible  := False;
  bottomleftRadioButton.Visible   := False;
  bottomcenterRadioButton.Visible := False;
  bottomrightRadioButton.Visible  := False;

  FVisMonitorPaintBox := TPaintBox.Create(FVisScreenSec);
  FVisMonitorPaintBox.Parent      := FVisScreenSec;
  FVisMonitorPaintBox.OnPaint     := @VisMonitorPaintBoxPaint;
  FVisMonitorPaintBox.OnMouseMove := @VisMonitorPaintBoxMouseMove;
  FVisMonitorPaintBox.OnMouseDown := @VisMonitorPaintBoxMouseDown;
  FVisMonitorPaintBox.OnMouseLeave := @VisMonitorPaintBoxMouseLeave;

  // Dedicated, uncluttered offset inputs placed below monitor
  FVisOffsetXSubLbl := TLabel.Create(FVisScreenSec);
  FVisOffsetXSubLbl.Parent      := FVisScreenSec;
  FVisOffsetXSubLbl.Caption     := 'Offset X:';
  FVisOffsetXSubLbl.Font.Color  := TextColor;
  FVisOffsetXSubLbl.Transparent := True;
  offsetxSpinEdit.Parent := FVisScreenSec;
  offsetxSpinEdit.AnchorSideLeft.Control := nil; offsetxSpinEdit.AnchorSideTop.Control := nil;
  offsetxSpinEdit.Anchors     := [akLeft, akTop];
  offsetxSpinEdit.Font.Name   := 'Noto Sans';
  offsetxSpinEdit.Font.Size   := 8;
  offsetxSpinEdit.Font.Height := 0;
  offsetxSpinEdit.Font.Style  := [fsBold];
  offsetxSpinEdit.Font.Color  := clWhite;
  offsetxSpinEdit.Width       := 60;
  offsetxSpinEdit.Height      := 22;

  FVisOffsetYSubLbl := TLabel.Create(FVisScreenSec);
  FVisOffsetYSubLbl.Parent      := FVisScreenSec;
  FVisOffsetYSubLbl.Caption     := 'Offset Y:';
  FVisOffsetYSubLbl.Font.Color  := TextColor;
  FVisOffsetYSubLbl.Transparent := True;
  offsetySpinEdit.Parent := FVisScreenSec;
  offsetySpinEdit.AnchorSideLeft.Control := nil; offsetySpinEdit.AnchorSideTop.Control := nil;
  offsetySpinEdit.Anchors     := [akLeft, akTop];
  offsetySpinEdit.Font.Name   := 'Noto Sans';
  offsetySpinEdit.Font.Size   := 8;
  offsetySpinEdit.Font.Height := 0;
  offsetySpinEdit.Font.Style  := [fsBold];
  offsetySpinEdit.Font.Color  := clWhite;
  offsetySpinEdit.Width       := 60;
  offsetySpinEdit.Height      := 22;

  // Flow & Grid Sub-Panel controls
  FVisOrientPillLbl := TLabel.Create(FVisFlowSec);
  FVisOrientPillLbl.Parent      := FVisFlowSec;
  FVisOrientPillLbl.Caption     := 'Orientation:';
  FVisOrientPillLbl.Font.Color  := TextColor;
  FVisOrientPillLbl.Transparent := True;

  FVisOrientPillBtn := TBitBtn.Create(FVisFlowSec);
  FVisOrientPillBtn.Parent  := FVisFlowSec;
  FVisOrientPillBtn.Cursor  := crHandPoint;
  FVisOrientPillBtn.OnClick := @VisOrientPillBtnClick;

  FVisPresetLbl := TLabel.Create(FVisFlowSec);
  FVisPresetLbl.Parent      := FVisFlowSec;
  FVisPresetLbl.Caption     := 'Preset:';
  FVisPresetLbl.Font.Color  := TextColor;
  FVisPresetLbl.Transparent := True;

  FLayoutPresetCombo := TComboBox.Create(FVisFlowSec);
  FLayoutPresetCombo.Parent  := FVisFlowSec;
  FLayoutPresetCombo.Style   := csDropDownList;
  FLayoutPresetCombo.Height  := 26;
  FLayoutPresetCombo.Width   := 118;
  FLayoutPresetCombo.Items.Add('Custom');
  FLayoutPresetCombo.Items.Add('Very Compact');
  FLayoutPresetCombo.Items.Add('Compact');
  FLayoutPresetCombo.Items.Add('Normal');
  FLayoutPresetCombo.Items.Add('Large');
  FLayoutPresetCombo.ItemIndex := 0;
  FLayoutPresetCombo.ShowHint := True;
  FLayoutPresetCombo.Hint := 'Sensor layout preset (Very Compact / Compact / Normal / Large / Custom)';
  FLayoutPresetCombo.OnChange := @LayoutPresetComboChange;
  SS := GetComboBoxStyleSheet(CurrentTheme = tmDark);
  if FLayoutPresetCombo.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FLayoutPresetCombo.Handle).Widget, @SS);

  FVisHdrModeLbl := TLabel.Create(FVisFlowSec);
  FVisHdrModeLbl.Parent      := FVisFlowSec;
  FVisHdrModeLbl.Caption     := 'Headers:';
  FVisHdrModeLbl.Font.Color  := TextColor;
  FVisHdrModeLbl.Transparent := True;

  FSensorHeaderModeCombo := TComboBox.Create(FVisFlowSec);
  FSensorHeaderModeCombo.Parent   := FVisFlowSec;
  FSensorHeaderModeCombo.Style    := csDropDownList;
  FSensorHeaderModeCombo.Height   := 26;
  FSensorHeaderModeCombo.Width    := 174;
  FSensorHeaderModeCombo.Items.Add('Per Group (group)');
  FSensorHeaderModeCombo.Items.Add('Once per Block (block)');
  FSensorHeaderModeCombo.Items.Add('Hidden (none)');
  FSensorHeaderModeCombo.ItemIndex := 0;
  FSensorHeaderModeCombo.ShowHint := True;
  FSensorHeaderModeCombo.Hint     := 'Sensor table Cur/Min/Max/Avg column header display mode (sensor_header_mode)';
  FSensorHeaderModeCombo.OnChange := @SensorHeaderModeComboChange;
  if FSensorHeaderModeCombo.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FSensorHeaderModeCombo.Handle).Widget, @SS);

  FVisUnitModeLbl := TLabel.Create(FVisFlowSec);
  FVisUnitModeLbl.Parent      := FVisFlowSec;
  FVisUnitModeLbl.Caption     := 'Units:';
  FVisUnitModeLbl.Font.Color  := TextColor;
  FVisUnitModeLbl.Transparent := True;

  FSensorUnitModeCombo := TComboBox.Create(FVisFlowSec);
  FSensorUnitModeCombo.Parent   := FVisFlowSec;
  FSensorUnitModeCombo.Style    := csDropDownList;
  FSensorUnitModeCombo.Height   := 26;
  FSensorUnitModeCombo.Width    := 140;
  FSensorUnitModeCombo.Items.Add('Row Label (label)');
  FSensorUnitModeCombo.Items.Add('Column (column)');
  FSensorUnitModeCombo.Items.Add('Inline Value (value)');
  FSensorUnitModeCombo.ItemIndex := 0;
  FSensorUnitModeCombo.ShowHint := True;
  FSensorUnitModeCombo.Hint     := 'Sensor unit presentation: once in row label, dedicated column, or inline value (sensor_unit_mode)';
  FSensorUnitModeCombo.OnChange := @SensorUnitModeComboChange;
  if FSensorUnitModeCombo.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FSensorUnitModeCombo.Handle).Widget, @SS);

  FVisColumnsSubLbl := TLabel.Create(FVisFlowSec);
  FVisColumnsSubLbl.Parent      := FVisFlowSec;
  FVisColumnsSubLbl.Caption     := 'Columns:';
  FVisColumnsSubLbl.Font.Color  := TextColor;
  FVisColumnsSubLbl.Transparent := True;

  minusButton.Visible := False;
  plusSpeedButton.Visible := False;

  Self.FColumnsMinusBtn := TBitBtn.Create(FVisFlowSec);
  FForm.FColumnsMinusBtn := Self.FColumnsMinusBtn;
  Self.FColumnsMinusBtn.Parent := FVisFlowSec;
  Self.FColumnsMinusBtn.Caption := '-';
  Self.FColumnsMinusBtn.Font.Size := 13;
  Self.FColumnsMinusBtn.Font.Style := [fsBold];
  Self.FColumnsMinusBtn.Font.Color := TextColor;
  Self.FColumnsMinusBtn.OnClick := @FForm.minusButtonClick;
  Self.FColumnsMinusBtn.Cursor := crHandPoint;
  Self.FColumnsMinusBtn.SetBounds(74, 68, 24, 24);

  Place(columvalueLabel, FVisFlowSec, 100, 70);
  columvalueLabel.AutoSize := False;
  columvalueLabel.Alignment := taCenter;
  columvalueLabel.SetBounds(100, 68, 32, 24);
  columvalueLabel.Font.Color := TextColor;
  columvalueLabel.Transparent := True;

  Self.FColumnsPlusBtn := TBitBtn.Create(FVisFlowSec);
  FForm.FColumnsPlusBtn := Self.FColumnsPlusBtn;
  Self.FColumnsPlusBtn.Parent := FVisFlowSec;
  Self.FColumnsPlusBtn.Caption := '+';
  Self.FColumnsPlusBtn.Font.Size := 13;
  Self.FColumnsPlusBtn.Font.Style := [fsBold];
  Self.FColumnsPlusBtn.Font.Color := TextColor;
  Self.FColumnsPlusBtn.OnClick := @FForm.plusSpeedButtonClick;
  Self.FColumnsPlusBtn.Cursor := crHandPoint;
  Self.FColumnsPlusBtn.SetBounds(134, 68, 24, 24);

  StyleBitBtnTheme(Self.FColumnsMinusBtn, TextColor, BarBg);
  StyleBitBtnTheme(Self.FColumnsPlusBtn, TextColor, BarBg);

  FVisColumnsPaintBox := TPaintBox.Create(FVisFlowSec);
  FVisColumnsPaintBox.Parent  := FVisFlowSec;
  FVisColumnsPaintBox.OnPaint := @VisColumnsPaintBoxPaint;
  FVisColumnsPaintBox.SetBounds(166, 70, 72, 20);
  FVisColumnsPaintBox.ShowHint := True;
  FVisColumnsPaintBox.Hint := 'Active HUD columns (1 to 6)';

  FVisStretchLbl := TLabel.Create(FVisFlowSec);
  FVisStretchLbl.Parent      := FVisFlowSec;
  FVisStretchLbl.Caption     := 'Horizontal stretch';
  FVisStretchLbl.Font.Color  := TextColor;
  FVisStretchLbl.Transparent := True;
  FVisStretchLbl.Cursor      := crHandPoint;
  FVisStretchLbl.OnClick     := @VisToggleLabelClick;

  if not Assigned(horizontalstrechCheckBox) then
  begin
    horizontalstrechCheckBox := TCheckBox.Create(FVisFlowSec);
    horizontalstrechCheckBox.Parent := FVisFlowSec;
    horizontalstrechCheckBox.Caption := 'Horizontal Strech';
    horizontalstrechCheckBox.Visible := False;
  end;
  FhorizontalstrechToggle := TToggleSwitch.Create(FForm);
  FhorizontalstrechToggle.Parent := FVisFlowSec;
  FhorizontalstrechToggle.LinkToCheckBox(horizontalstrechCheckBox);
  FhorizontalstrechToggle.Caption := '';
  FhorizontalstrechToggle.Height := 20;
  FhorizontalstrechToggle.Width  := FhorizontalstrechToggle.GetOptimalWidth;
  FVisualToggles.Add(FhorizontalstrechToggle);

  FVisSensorSpacingLbl := TLabel.Create(FVisFlowSec);
  FVisSensorSpacingLbl.Parent      := FVisFlowSec;
  FVisSensorSpacingLbl.Caption     := 'Sensor gap:';
  FVisSensorSpacingLbl.Font.Color  := TextColor;
  FVisSensorSpacingLbl.Transparent := True;

  FVisRowSpLbl := TLabel.Create(FVisFlowSec);
  FVisRowSpLbl.Parent      := FVisFlowSec;
  FVisRowSpLbl.Caption     := 'R:';
  FVisRowSpLbl.Font.Color  := TextColor;
  FVisRowSpLbl.Transparent := True;

  FSensorRowSpSpin := TSpinEdit.Create(FVisFlowSec);
  FSensorRowSpSpin.Parent   := FVisFlowSec;
  FSensorRowSpSpin.MinValue := 0;
  FSensorRowSpSpin.MaxValue := 32;
  FSensorRowSpSpin.Value    := 2;
  FSensorRowSpSpin.Width    := 52;
  FSensorRowSpSpin.Height   := 24;
  FSensorRowSpSpin.ShowHint := True;
  FSensorRowSpSpin.Hint     := 'Sensor table vertical row spacing (0 to 32 px)';
  FSensorRowSpSpin.OnChange := @SensorStyleSpinChange;

  FVisColSpLbl := TLabel.Create(FVisFlowSec);
  FVisColSpLbl.Parent      := FVisFlowSec;
  FVisColSpLbl.Caption     := 'C:';
  FVisColSpLbl.Font.Color  := TextColor;
  FVisColSpLbl.Transparent := True;

  FSensorColSpSpin := TSpinEdit.Create(FVisFlowSec);
  FSensorColSpSpin.Parent   := FVisFlowSec;
  FSensorColSpSpin.MinValue := 2;
  FSensorColSpSpin.MaxValue := 64;
  FSensorColSpSpin.Value    := 12;
  FSensorColSpSpin.Width    := 52;
  FSensorColSpSpin.Height   := 24;
  FSensorColSpSpin.ShowHint := True;
  FSensorColSpSpin.Hint     := 'Sensor table horizontal column spacing (2 to 64 px)';
  FSensorColSpSpin.OnChange := @SensorStyleSpinChange;

  FVisGrpSpLbl := TLabel.Create(FVisFlowSec);
  FVisGrpSpLbl.Parent      := FVisFlowSec;
  FVisGrpSpLbl.Caption     := 'G:';
  FVisGrpSpLbl.Font.Color  := TextColor;
  FVisGrpSpLbl.Transparent := True;

  FSensorGrpSpSpin := TSpinEdit.Create(FVisFlowSec);
  FSensorGrpSpSpin.Parent   := FVisFlowSec;
  FSensorGrpSpSpin.MinValue := 0;
  FSensorGrpSpSpin.MaxValue := 48;
  FSensorGrpSpSpin.Value    := 6;
  FSensorGrpSpSpin.Width    := 52;
  FSensorGrpSpSpin.Height   := 24;
  FSensorGrpSpSpin.ShowHint := True;
  FSensorGrpSpSpin.Hint     := 'Spacing between sensor groups (0 to 48 px)';
  FSensorGrpSpSpin.OnChange := @SensorStyleSpinChange;

  // ── Controls: System & Hotkey Sub-Card ───────────────────────────────────
  FVisShortcutLbl := TLabel.Create(FVisSystemSec);
  FVisShortcutLbl.Parent      := FVisSystemSec;
  FVisShortcutLbl.Caption     := 'HUD Toggle:';
  FVisShortcutLbl.Font.Color  := TextColor;
  FVisShortcutLbl.Transparent := True;

  FVisualCaptureBtn := TBitBtn.Create(FVisSystemSec);
  FVisualCaptureBtn.Parent  := FVisSystemSec;
  FVisualCaptureBtn.Tag     := 1; // Visual Tab
  FVisualCaptureBtn.SetBounds(90, 64, 126, 28);
  FVisualCaptureBtn.OnClick := @FForm.CaptureBtnClick;
  FVisualCaptureBtn.Cursor  := crHandPoint;
  FVisualCaptureBtn.Font.Color := TextColor;
  if Trim(hudonoffComboBox.Text) <> '' then
    FVisualCaptureBtn.Caption := '⌨ ' + hudonoffComboBox.Text
  else
    FVisualCaptureBtn.Caption := '⌨ Capture';
  StyleBitBtnTheme(FVisualCaptureBtn, TextColor, BarBg);

  FVisPosToggleLbl := TLabel.Create(FVisSystemSec);
  FVisPosToggleLbl.Parent      := FVisSystemSec;
  FVisPosToggleLbl.Caption     := 'Pos Key:';
  FVisPosToggleLbl.Font.Color  := TextColor;
  FVisPosToggleLbl.Transparent := True;

  FPosToggleCaptureBtn := TBitBtn.Create(FVisSystemSec);
  FPosToggleCaptureBtn.Parent  := FVisSystemSec;
  FPosToggleCaptureBtn.Tag     := 12;
  FPosToggleCaptureBtn.SetBounds(280, 64, 120, 26);
  FPosToggleCaptureBtn.OnClick := @FForm.CaptureBtnClick;
  FPosToggleCaptureBtn.Cursor  := crHandPoint;
  FPosToggleCaptureBtn.Font.Color := TextColor;
  FPosToggleCaptureBtn.Caption := '⌨ Default';
  FPosToggleCaptureBtn.ShowHint := True;
  FPosToggleCaptureBtn.Hint    := 'Hotkey to cycle HUD screen corners at runtime (toggle_hud_position)';
  StyleBitBtnTheme(FPosToggleCaptureBtn, TextColor, BarBg);

  FVisCompactLbl := TLabel.Create(FVisCanvasSec);
  FVisCompactLbl.Parent      := FVisCanvasSec;
  FVisCompactLbl.Caption     := 'Compact';
  FVisCompactLbl.Font.Color  := TextColor;
  FVisCompactLbl.Transparent := True;
  FVisCompactLbl.Cursor      := crHandPoint;
  FVisCompactLbl.OnClick     := @VisToggleLabelClick;

  FVisNoMarginLbl := TLabel.Create(FVisCanvasSec);
  FVisNoMarginLbl.Parent      := FVisCanvasSec;
  FVisNoMarginLbl.Caption     := 'No outer margins';
  FVisNoMarginLbl.Font.Color  := TextColor;
  FVisNoMarginLbl.Transparent := True;
  FVisNoMarginLbl.Cursor      := crHandPoint;
  FVisNoMarginLbl.OnClick     := @VisToggleLabelClick;

  FhudcompactToggle := TToggleSwitch.Create(FForm);
  FhudcompactToggle.Parent := FVisCanvasSec;
  FhudcompactToggle.LinkToCheckBox(hudcompactCheckBox);
  FhudcompactToggle.Caption := '';
  FhudcompactToggle.Height := 20;
  FhudcompactToggle.Width  := FhudcompactToggle.GetOptimalWidth;
  FhudcompactToggle.OnChange := @HudCompactToggleChange;
  FVisualToggles.Add(FhudcompactToggle);

  FhudnomarginToggle := TToggleSwitch.Create(FForm);
  FhudnomarginToggle.Parent := FVisCanvasSec;
  FhudnomarginToggle.Caption := '';
  FhudnomarginToggle.Height := 20;
  FhudnomarginToggle.Width  := FhudnomarginToggle.GetOptimalWidth;
  FhudnomarginToggle.OnChange := @FForm.GenericControlChange;
  FVisualToggles.Add(FhudnomarginToggle);

  FVisPosLbl := TLabel.Create(FVisScreenSec);
  FVisPosLbl.Parent      := FVisScreenSec;
  FVisPosLbl.Caption     := 'Position:';
  FVisPosLbl.Font.Color  := TextColor;
  FVisPosLbl.Transparent := True;

  FPositionCombo := TComboBox.Create(FVisScreenSec);
  FPositionCombo.Parent := FVisScreenSec;
  FPositionCombo.Style := csDropDownList;
  FPositionCombo.Height := 24;
  FPositionCombo.Width := 140;
  FPositionCombo.Items.Add(MANGO_POS_TOP_LEFT);
  FPositionCombo.Items.Add(MANGO_POS_TOP_CENTER);
  FPositionCombo.Items.Add(MANGO_POS_TOP_RIGHT);
  FPositionCombo.Items.Add(MANGO_POS_MIDDLE_LEFT);
  FPositionCombo.Items.Add(MANGO_POS_MIDDLE_RIGHT);
  FPositionCombo.Items.Add(MANGO_POS_BOTTOM_LEFT);
  FPositionCombo.Items.Add(MANGO_POS_BOTTOM_CENTER);
  FPositionCombo.Items.Add(MANGO_POS_BOTTOM_RIGHT);
  FPositionCombo.ItemIndex := 0;
  FPositionCombo.ShowHint := True;
  FPositionCombo.Hint := 'HUD screen corner / anchor position';
  FPositionCombo.OnChange := @PositionComboChange;
  SS := GetComboBoxStyleSheet(CurrentTheme = tmDark);
  if FPositionCombo.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FPositionCombo.Handle).Widget, @SS);

  FVisHideLbl := TLabel.Create(FVisSystemSec);
  FVisHideLbl.Parent      := FVisSystemSec;
  FVisHideLbl.Caption     := 'Hide by default';
  FVisHideLbl.Font.Color  := TextColor;
  FVisHideLbl.Transparent := True;
  FVisHideLbl.Cursor      := crHandPoint;
  FVisHideLbl.OnClick     := @VisToggleLabelClick;

  FhidehudToggle := TToggleSwitch.Create(FForm);
  FhidehudToggle.Parent := FVisSystemSec;
  FhidehudToggle.LinkToCheckBox(hidehudCheckBox);
  FhidehudToggle.Caption := '';
  FhidehudToggle.Height := 20;
  FhidehudToggle.Width  := FhidehudToggle.GetOptimalWidth;
  FVisualToggles.Add(FhidehudToggle);

  FVisGpuBarLbl := TLabel.Create(FVisSystemSec);
  FVisGpuBarLbl.Parent      := FVisSystemSec;
  FVisGpuBarLbl.Caption     := 'Active GPU:';
  FVisGpuBarLbl.Font.Color  := TextColor;
  FVisGpuBarLbl.Transparent := True;

  pcidevComboBox.Parent := FVisSystemSec;
  pcidevComboBox.AnchorSideLeft.Control  := nil;
  pcidevComboBox.AnchorSideTop.Control   := nil;
  pcidevComboBox.AnchorSideRight.Control := nil;
  pcidevComboBox.Anchors := [akLeft, akTop];
  pcidevComboBox.Height  := 28;
  pcidevComboBox.Color       := BarBg;
  pcidevComboBox.Font.Color  := TextColor;
  SS := GetComboBoxStyleSheet(CurrentTheme = tmDark);
  QWidget_setStyleSheet(TQtWidget(pcidevComboBox.Handle).Widget, @SS);

  SyncVisualPills;
  SyncFlowGridVisibility;
  end;
end;


procedure TMangoHudUiHelper.ReflowVisualTab(AContentW, AContentH: Integer);
const
  MARGIN     = 4;
  GAP        = 8;
  TABBAR_H   = 35;
var
  W, ColW, RightColW, TabH, ActiveCardsH, InnerW: Integer;
  LeftTop3, LeftH3, RightTop3, RightH3: Integer;
  CY, StartLeft, MonH: Integer;
  LblW, LblW2, CtrlX, ValW, ToggleW, RightX, LblXW, LblYW, SpinW, PairW: Integer;
begin
  with FForm do
  begin
  if not Assigned(FVisTitleSec) then Exit;

  W := AContentW - 2 * MARGIN;
  if W < 100 then Exit;

  TabH := Max(600, AContentH - TABBAR_H);
  ActiveCardsH := Max(520, TabH - 2 * MARGIN);
  ColW := (W - GAP) div 2;
  RightColW := W - ColW - GAP;
  LeftTop3 := MARGIN + 64 + GAP + 282 + GAP;
  LeftH3 := Max(232, ActiveCardsH - LeftTop3 + MARGIN);
  RightTop3 := MARGIN + 164 + GAP + 142 + GAP;
  RightH3 := Max(220, ActiveCardsH - RightTop3 + MARGIN);

  // ── Left column: Title, Typography, Canvas ──────────────────────────────
  if Assigned(FVisTitleSec) then
    FVisTitleSec.SetBounds(MARGIN, MARGIN, ColW, 64);
  if Assigned(FVisTypographySec) then
    FVisTypographySec.SetBounds(MARGIN, MARGIN + 64 + GAP, ColW, 282);
  if Assigned(FVisCanvasSec) then
    FVisCanvasSec.SetBounds(MARGIN, LeftTop3, ColW, LeftH3);

  // ── Right column: Flow, System, Screen ──────────────────────────────────
  if Assigned(FVisFlowSec) then
    FVisFlowSec.SetBounds(MARGIN + ColW + GAP, MARGIN, RightColW, 164);
  if Assigned(FVisSystemSec) then
    FVisSystemSec.SetBounds(MARGIN + ColW + GAP, MARGIN + 164 + GAP, RightColW, 142);
  if Assigned(FVisScreenSec) then
    FVisScreenSec.SetBounds(MARGIN + ColW + GAP, RightTop3, RightColW, RightH3);

  // ── Card 1: HUD Header & Title ──────────────────────────────────────────
  InnerW := ColW - 16;
  if Assigned(FVisTitleSec) then
  begin
    LblW := MeasureLabelWidth(FVisHudTitleLbl, 66);
    if Assigned(FVisHudTitleLbl) then FVisHudTitleLbl.SetBounds(12, 33, LblW, 20);
    LblW2 := MeasureLabelWidth(FVisColorPresetLbl, 46);
    SpinW := 138;
    RightX := ColW - 10 - (LblW2 + 6 + SpinW);
    if Assigned(FVisColorPresetLbl) then FVisColorPresetLbl.SetBounds(RightX, 33, LblW2, 20);
    if Assigned(FColorPresetCombo) then FColorPresetCombo.SetBounds(RightX + LblW2 + 6, 30, SpinW, 26);
    CtrlX := 12 + LblW + 6;
    hudtitleEdit.SetBounds(CtrlX, 30, Max(70, RightX - 8 - CtrlX), 26);
  end;

  // ── Card 2: Typography ──────────────────────────────────────────────────
  if Assigned(FVisTypographySec) then
  begin
    // Row 1: Font family
    LblW := MeasureLabelWidth(FVisFontFamilyLbl, 70);
    if Assigned(FVisFontFamilyLbl) then FVisFontFamilyLbl.SetBounds(10, 34, LblW, 20);
    CtrlX := 10 + LblW + 6;
    fontComboBox.SetBounds(CtrlX, 31, Max(60, ColW - 10 - CtrlX), 26);

    // Row 2: Text color | Alpha % | DPI scale
    LblW := MeasureLabelWidth(FVisFontColorLbl, 40);
    if Assigned(FVisFontColorLbl) then FVisFontColorLbl.SetBounds(10, 63, LblW, 20);
    FontcolorButton.SetBounds(10 + LblW + 6, 61, 26, 24);

    ToggleW := 30;
    LblW2 := MeasureLabelWidth(FHudDpiScaleLbl, 24);
    RightX := ColW - 10 - (ToggleW + 4 + LblW2);
    if Assigned(FHudDpiScaleToggle) then FHudDpiScaleToggle.SetBounds(RightX, 63, ToggleW, 20);
    if Assigned(FHudDpiScaleLbl) then FHudDpiScaleLbl.SetBounds(RightX + ToggleW + 4, 63, LblW2, 20);

    LblW2 := MeasureLabelWidth(FVisTextAlphaLbl, 42);
    ValW := MeasureLabelWidth(FVisTextAlphaPctLbl, 14, 2);
    SpinW := 52;
    CtrlX := FontcolorButton.Left + FontcolorButton.Width + 10;
    if CtrlX + LblW2 + 4 + SpinW + 4 + ValW < RightX - 8 then
      CtrlX := (CtrlX + RightX - 8 - (LblW2 + 4 + SpinW + 4 + ValW)) div 2 + CtrlX - CtrlX div 2;
    CtrlX := Max(FontcolorButton.Left + FontcolorButton.Width + 10, RightX - 10 - (LblW2 + 4 + SpinW + 4 + ValW));
    if Assigned(FVisTextAlphaLbl) then FVisTextAlphaLbl.SetBounds(CtrlX, 63, LblW2, 20);
    if Assigned(FTextAlphaSpin) then FTextAlphaSpin.SetBounds(CtrlX + LblW2 + 4, 61, SpinW, 24);
    if Assigned(FVisTextAlphaPctLbl) then FVisTextAlphaPctLbl.SetBounds(CtrlX + LblW2 + 4 + SpinW + 4, 63, ValW, 20);

    // Row 3: Shadow toggle + color | Outline toggle + color + width
    if Assigned(FtextshadowToggle) then FtextshadowToggle.SetBounds(10, 91, ToggleW, 20);
    LblW := MeasureLabelWidth(FVisTextShadowLbl, 50);
    if Assigned(FVisTextShadowLbl) then FVisTextShadowLbl.SetBounds(10 + ToggleW + 5, 91, LblW, 20);
    if Assigned(FTextShadowColorBtn) then FTextShadowColorBtn.SetBounds(10 + ToggleW + 5 + LblW + 4, 89, 24, 24);

    LblW2 := MeasureLabelWidth(FVisOutlineLbl, 46);
    SpinW := 52;
    RightX := Max(10 + ToggleW + 5 + LblW + 4 + 24 + 10, ColW - 10 - (ToggleW + 5 + LblW2 + 4 + 24 + 4 + SpinW));
    if Assigned(FtextoutlineToggle) then FtextoutlineToggle.SetBounds(RightX, 91, ToggleW, 20);
    if Assigned(FVisOutlineLbl) then FVisOutlineLbl.SetBounds(RightX + ToggleW + 5, 91, LblW2, 20);
    if Assigned(FOutlineColorButton) then FOutlineColorButton.SetBounds(RightX + ToggleW + 5 + LblW2 + 4, 89, 24, 24);
    if Assigned(FOutlineThickSpin) then FOutlineThickSpin.SetBounds(RightX + ToggleW + 5 + LblW2 + 4 + 24 + 4, 89, SpinW, 24);

    // Row 4: Classic HUD font size slider + Global Font Scale spin
    LblW := MeasureLabelWidth(FVisFontSizeLbl, 34);
    if Assigned(FVisFontSizeLbl) then FVisFontSizeLbl.SetBounds(10, 119, LblW, 20);
    ValW := MeasureLabelWidth(fontsizevalueLabel, 36, 4);
    LblW2 := MeasureLabelWidth(FFontScaleLbl, 38);
    SpinW := 60;
    RightX := ColW - 10 - SpinW;
    if Assigned(FFontScaleSpin) then FFontScaleSpin.SetBounds(RightX, 117, SpinW, 24);
    if Assigned(FFontScaleLbl) then FFontScaleLbl.SetBounds(RightX - 4 - LblW2, 119, LblW2, 20);
    RightX := RightX - 4 - LblW2 - 8 - ValW;
    CtrlX := 10 + LblW + 6;
    fontsizeTrackBar.SetBounds(CtrlX, 117, Max(30, RightX - 6 - CtrlX), 24);
    fontsizevalueLabel.SetBounds(RightX, 119, ValW, 20);

    // Row 5: Sec font size | Sensor font size | Graph font size
    SpinW := 52;
    CtrlX := 10;
    LblW := MeasureLabelWidth(FFontSizeSecLbl, 28);
    if Assigned(FFontSizeSecLbl) then FFontSizeSecLbl.SetBounds(CtrlX, 148, LblW, 20);
    if Assigned(FFontSizeSecSpin) then FFontSizeSecSpin.SetBounds(CtrlX + LblW + 4, 146, SpinW, 24);

    LblW2 := MeasureLabelWidth(FVisSensorFontLbl, 46);
    RightX := Max(CtrlX + LblW + 4 + SpinW + 10, (ColW - (LblW2 + 4 + SpinW)) div 2);
    if Assigned(FVisSensorFontLbl) then FVisSensorFontLbl.SetBounds(RightX, 148, LblW2, 20);
    if Assigned(FSensorFontSizeSpin) then FSensorFontSizeSpin.SetBounds(RightX + LblW2 + 4, 146, SpinW, 24);

    LblW2 := MeasureLabelWidth(FGraphFontLbl, 42);
    RightX := ColW - 10 - (LblW2 + 4 + SpinW);
    if Assigned(FGraphFontLbl) then FGraphFontLbl.SetBounds(RightX, 148, LblW2, 20);
    if Assigned(FGraphFontSizeSpin) then FGraphFontSizeSpin.SetBounds(RightX + LblW2 + 4, 146, SpinW, 24);

    // Row 6: Sensor group font size | Sensor header font size
    LblW := MeasureLabelWidth(FSensorGrpFontLbl, 56);
    if Assigned(FSensorGrpFontLbl) then FSensorGrpFontLbl.SetBounds(10, 177, LblW, 20);
    if Assigned(FSensorGrpFontSizeSpin) then FSensorGrpFontSizeSpin.SetBounds(10 + LblW + 4, 175, SpinW, 24);

    LblW2 := MeasureLabelWidth(FSensorHdrFontLbl, 56);
    RightX := Max(10 + LblW + 4 + SpinW + 14, ColW - 10 - (LblW2 + 4 + SpinW));
    if Assigned(FSensorHdrFontLbl) then FSensorHdrFontLbl.SetBounds(RightX, 177, LblW2, 20);
    if Assigned(FSensorHdrFontSizeSpin) then FSensorHdrFontSizeSpin.SetBounds(RightX + LblW2 + 4, 175, SpinW, 24);

    // Row 7: 6 granular color swatches (Grp, Hdr, Lbl, Cur, Min, Max)
    SpinW := Max(58, (ColW - 20) div 6);
    if Assigned(FSensorGroupColorLbl) then FSensorGroupColorLbl.SetBounds(10 + 0 * SpinW, 208, 28, 18);
    if Assigned(FSensorGroupColorBtn) then FSensorGroupColorBtn.SetBounds(10 + 0 * SpinW + 30, 206, 22, 22);
    if Assigned(FSensorHeaderColorLbl) then FSensorHeaderColorLbl.SetBounds(10 + 1 * SpinW, 208, 28, 18);
    if Assigned(FSensorHeaderColorBtn) then FSensorHeaderColorBtn.SetBounds(10 + 1 * SpinW + 30, 206, 22, 22);
    if Assigned(FSensorLabelColorLbl) then FSensorLabelColorLbl.SetBounds(10 + 2 * SpinW, 208, 28, 18);
    if Assigned(FSensorLabelColorBtn) then FSensorLabelColorBtn.SetBounds(10 + 2 * SpinW + 30, 206, 22, 22);
    if Assigned(FSensorCurColorLbl) then FSensorCurColorLbl.SetBounds(10 + 3 * SpinW, 208, 28, 18);
    if Assigned(FSensorCurColorBtn) then FSensorCurColorBtn.SetBounds(10 + 3 * SpinW + 30, 206, 22, 22);
    if Assigned(FSensorMinColorLbl) then FSensorMinColorLbl.SetBounds(10 + 4 * SpinW, 208, 28, 18);
    if Assigned(FSensorMinColorBtn) then FSensorMinColorBtn.SetBounds(10 + 4 * SpinW + 30, 206, 22, 22);
    if Assigned(FSensorMaxColorLbl) then FSensorMaxColorLbl.SetBounds(10 + 5 * SpinW, 208, 28, 18);
    if Assigned(FSensorMaxColorBtn) then FSensorMaxColorBtn.SetBounds(10 + 5 * SpinW + 30, 206, 22, 22);

    // Row 8: 4 granular color swatches (Avg, FPS, FT, Sts) + All Colors dialog button
    if Assigned(FSensorAvgColorLbl) then FSensorAvgColorLbl.SetBounds(10 + 0 * SpinW, 236, 28, 18);
    if Assigned(FSensorAvgColorBtn) then FSensorAvgColorBtn.SetBounds(10 + 0 * SpinW + 30, 234, 22, 22);
    if Assigned(FFpsValueColorLbl) then FFpsValueColorLbl.SetBounds(10 + 1 * SpinW, 236, 28, 18);
    if Assigned(FFpsValueColorBtn) then FFpsValueColorBtn.SetBounds(10 + 1 * SpinW + 30, 234, 22, 22);
    if Assigned(FFrametimeValueColorLbl) then FFrametimeValueColorLbl.SetBounds(10 + 2 * SpinW, 236, 28, 18);
    if Assigned(FFrametimeValueColorBtn) then FFrametimeValueColorBtn.SetBounds(10 + 2 * SpinW + 30, 234, 22, 22);
    if Assigned(FStatusColorLbl) then FStatusColorLbl.SetBounds(10 + 3 * SpinW, 236, 28, 18);
    if Assigned(FStatusColorBtn) then FStatusColorBtn.SetBounds(10 + 3 * SpinW + 30, 234, 22, 22);
    if Assigned(FColorPaletteBtn) then FColorPaletteBtn.SetBounds(ColW - 10 - 94, 234, 94, 24);
  end;

  // ── Card 3: Canvas & Frame ──────────────────────────────────────────────
  if Assigned(FVisCanvasSec) then
  begin
    // Row 1: corners (border style)
    LblW := MeasureLabelWidth(FVisBorderPillLbl, 56);
    if Assigned(FVisBorderPillLbl) then FVisBorderPillLbl.SetBounds(10, 34, LblW, 20);
    if Assigned(FVisBorderPillBtn) then
      FVisBorderPillBtn.SetBounds(10 + LblW + 8, 30, FVisBorderPillBtn.Width, 26);

    // Row 2: corner radius
    LblW := MeasureLabelWidth(FVisRadiusLbl, 80);
    if Assigned(FVisRadiusLbl) then FVisRadiusLbl.SetBounds(10, 68, LblW, 20);
    ValW := MeasureLabelWidth(FroundradiusvalueLabel, 38, 4);
    RightX := ColW - 10 - ValW;
    CtrlX := 10 + LblW + 6;
    if Assigned(FroundradiusTrackBar) then
      FroundradiusTrackBar.SetBounds(CtrlX, 66, Max(30, RightX - 6 - CtrlX), 24);
    if Assigned(FroundradiusvalueLabel) then
      FroundradiusvalueLabel.SetBounds(RightX, 68, ValW, 20);

    // Row 3: background color | 0% Transparent toggle
    LblW := MeasureLabelWidth(FVisBgColorLbl, 100);
    if Assigned(FVisBgColorLbl) then FVisBgColorLbl.SetBounds(10, 102, LblW, 20);
    hudbackgroundColorButton.SetBounds(10 + LblW + 8, 100, 28, 24);

    ToggleW := 30;
    LblW2 := MeasureLabelWidth(FVisTransparentBgLbl, 90);
    RightX := Max(hudbackgroundColorButton.Left + hudbackgroundColorButton.Width + 10, ColW - 10 - (ToggleW + 6 + LblW2));
    if Assigned(FTransparentBgToggle) then
      FTransparentBgToggle.SetBounds(RightX, 102, ToggleW, 20);
    if Assigned(FVisTransparentBgLbl) then
      FVisTransparentBgLbl.SetBounds(RightX + ToggleW + 6, 102, LblW2, 20);

    // Row 4: background opacity (slider + 0..100% spin + normalized 0.00 label)
    LblW := MeasureLabelWidth(FVisAlphaLbl, 50);
    if Assigned(FVisAlphaLbl) then FVisAlphaLbl.SetBounds(10, 136, LblW, 20);
    ValW := Max(38, MeasureLabelWidth(alphavalueLabel, 38, 4));
    SpinW := 56;
    RightX := ColW - 10 - ValW;
    if Assigned(FBgAlphaSpin) then
      FBgAlphaSpin.SetBounds(RightX - 6 - SpinW, 134, SpinW, 24);
    CtrlX := 10 + LblW + 6;
    if Assigned(FBgAlphaSpin) then
      transpTrackBar.SetBounds(CtrlX, 134, Max(30, FBgAlphaSpin.Left - 6 - CtrlX), 24)
    else
      transpTrackBar.SetBounds(CtrlX, 134, Max(30, RightX - 6 - CtrlX), 24);
    alphavalueLabel.SetBounds(RightX, 136, ValW, 20);

    // Row 5: optional separate sensor table background opacity
    if Assigned(FSepSensorBgToggle) then
      FSepSensorBgToggle.SetBounds(10, 170, ToggleW, 20);
    LblW := MeasureLabelWidth(FVisSepSensorBgLbl, 96);
    if Assigned(FVisSepSensorBgLbl) then
      FVisSepSensorBgLbl.SetBounds(10 + ToggleW + 6, 170, LblW, 20);
    CtrlX := 10 + ToggleW + 6 + LblW + 8;
    if Assigned(FSensorBgAlphaSpin) then
      FSensorBgAlphaSpin.SetBounds(CtrlX, 168, 56, 24);
    if Assigned(FVisSensorBgPctLbl) then
      FVisSensorBgPctLbl.SetBounds(CtrlX + 60, 170, 16, 20);

    // Row 6: compact & no outer margins (toggle + text)
    if Assigned(FhudcompactToggle) then FhudcompactToggle.SetBounds(10, 204, ToggleW, 20);
    LblW := MeasureLabelWidth(FVisCompactLbl, 54);
    if Assigned(FVisCompactLbl) then FVisCompactLbl.SetBounds(10 + ToggleW + 6, 206, LblW, 20);
    CtrlX := 10 + ToggleW + 6 + LblW;

    LblW := MeasureLabelWidth(FVisNoMarginLbl, 96);
    RightX := Max(CtrlX + 12, ColW - 10 - (ToggleW + 6 + LblW));
    if Assigned(FhudnomarginToggle) then
      FhudnomarginToggle.SetBounds(RightX, 204, ToggleW, 20);
    if Assigned(FVisNoMarginLbl) then
      FVisNoMarginLbl.SetBounds(RightX + ToggleW + 6, 206, LblW, 20);
  end;

  // ── Card 4: Flow & Grid ─────────────────────────────────────────────────
  InnerW := RightColW - 16;
  if Assigned(FVisFlowSec) then
  begin
    if Assigned(FVisFlowSubLbl) then FVisFlowSubLbl.SetBounds(12, 8, 200, 22);
    LblW := MeasureLabelWidth(FVisOrientPillLbl, 74);
    if Assigned(FVisOrientPillLbl) then FVisOrientPillLbl.SetBounds(12, 34, LblW, 20);
    if Assigned(FVisOrientPillBtn) then FVisOrientPillBtn.SetBounds(12 + LblW + 6, 30, FVisOrientPillBtn.Width, 26);

    LblW2 := MeasureLabelWidth(FVisPresetLbl, 42);
    SpinW := 118;
    RightX := RightColW - 12 - (LblW2 + 6 + SpinW);
    if Assigned(FVisOrientPillBtn) then
      RightX := Max(FVisOrientPillBtn.Left + FVisOrientPillBtn.Width + 10, RightX);
    if Assigned(FVisPresetLbl) then FVisPresetLbl.SetBounds(RightX, 34, LblW2, 20);
    if Assigned(FLayoutPresetCombo) then FLayoutPresetCombo.SetBounds(RightX + LblW2 + 6, 30, SpinW, 26);

    LblW := MeasureLabelWidth(FVisColumnsSubLbl, 54);
    if Assigned(FVisColumnsSubLbl) then FVisColumnsSubLbl.SetBounds(12, 64, LblW, 20);
    CtrlX := 12 + LblW + 6;
    if Assigned(FColumnsMinusBtn) then FColumnsMinusBtn.SetBounds(CtrlX, 61, 24, 24);
    if Assigned(FForm.FColumnsMinusBtn) then FForm.FColumnsMinusBtn.SetBounds(CtrlX, 61, 24, 24);
    columvalueLabel.AutoSize := False;
    columvalueLabel.Alignment := taCenter;
    columvalueLabel.SetBounds(CtrlX + 26, 63, 28, 20);
    if Assigned(FColumnsPlusBtn) then FColumnsPlusBtn.SetBounds(CtrlX + 56, 61, 24, 24);
    if Assigned(FForm.FColumnsPlusBtn) then FForm.FColumnsPlusBtn.SetBounds(CtrlX + 56, 61, 24, 24);
    if Assigned(FVisColumnsPaintBox) then FVisColumnsPaintBox.SetBounds(CtrlX + 88, 63, 50, 20);

    ToggleW := 30;
    if Assigned(FhorizontalstrechToggle) then FhorizontalstrechToggle.SetBounds(12, 62, ToggleW, 20);
    LblW := MeasureLabelWidth(FVisStretchLbl, 108);
    if Assigned(FVisStretchLbl) then FVisStretchLbl.SetBounds(12 + ToggleW + 6, 64, LblW, 20);

    // Row 3: Sensor table spacing (Row, Column, Group)
    LblW := MeasureLabelWidth(FVisSensorSpacingLbl, 72);
    if Assigned(FVisSensorSpacingLbl) then FVisSensorSpacingLbl.SetBounds(12, 94, LblW, 20);
    CtrlX := 12 + LblW + 8;
    SpinW := 52;

    LblW2 := MeasureLabelWidth(FVisRowSpLbl, 14, 2);
    if Assigned(FVisRowSpLbl) then FVisRowSpLbl.SetBounds(CtrlX, 94, LblW2, 20);
    if Assigned(FSensorRowSpSpin) then FSensorRowSpSpin.SetBounds(CtrlX + LblW2 + 2, 92, SpinW, 24);
    CtrlX := CtrlX + LblW2 + 2 + SpinW + 8;

    LblW2 := MeasureLabelWidth(FVisColSpLbl, 14, 2);
    if Assigned(FVisColSpLbl) then FVisColSpLbl.SetBounds(CtrlX, 94, LblW2, 20);
    if Assigned(FSensorColSpSpin) then FSensorColSpSpin.SetBounds(CtrlX + LblW2 + 2, 92, SpinW, 24);
    CtrlX := CtrlX + LblW2 + 2 + SpinW + 8;

    LblW2 := MeasureLabelWidth(FVisGrpSpLbl, 14, 2);
    if Assigned(FVisGrpSpLbl) then FVisGrpSpLbl.SetBounds(CtrlX, 94, LblW2, 20);
    if Assigned(FSensorGrpSpSpin) then FSensorGrpSpSpin.SetBounds(CtrlX + LblW2 + 2, 92, SpinW, 24);

    // Row 4: Sensor Header Mode & Unit Mode
    LblW := MeasureLabelWidth(FVisHdrModeLbl, 56);
    LblW2 := MeasureLabelWidth(FVisUnitModeLbl, 38);
    if Assigned(FVisHdrModeLbl) then FVisHdrModeLbl.SetBounds(12, 127, LblW, 20);
    if Assigned(FSensorHeaderModeCombo) and Assigned(FVisUnitModeLbl) and Assigned(FSensorUnitModeCombo) then
    begin
      SpinW := Max(115, (RightColW - 24 - LblW - 6 - 10 - LblW2 - 6) div 2);
      FSensorHeaderModeCombo.SetBounds(12 + LblW + 6, 124, SpinW, 26);
      RightX := FSensorHeaderModeCombo.Left + FSensorHeaderModeCombo.Width + 10;
      FVisUnitModeLbl.SetBounds(RightX, 127, LblW2, 20);
      FSensorUnitModeCombo.SetBounds(RightX + LblW2 + 6, 124, Max(110, RightColW - 12 - (RightX + LblW2 + 6)), 26);
    end
    else if Assigned(FSensorHeaderModeCombo) then
      FSensorHeaderModeCombo.SetBounds(12 + LblW + 6, 124, Max(140, RightColW - 24 - LblW - 6), 26);

    SyncFlowGridVisibility;
  end;

  // ── Card 5: Display & System ────────────────────────────────────────────
  if Assigned(FVisSystemSec) then
  begin
    if Assigned(FVisSystemSubLbl) then FVisSystemSubLbl.SetBounds(12, 8, 200, 22);
    LblW := MeasureLabelWidth(FVisGpuBarLbl, 70);
    if Assigned(FVisGpuBarLbl) then FVisGpuBarLbl.SetBounds(12, 34, LblW, 20);
    CtrlX := 12 + LblW + 6;
    pcidevComboBox.SetBounds(CtrlX, 30, Max(80, RightColW - 12 - CtrlX), 26);
    pcidevComboBox.Visible := True;

    LblW := MeasureLabelWidth(FVisShortcutLbl, 70);
    if Assigned(FVisShortcutLbl) then FVisShortcutLbl.SetBounds(12, 66, LblW, 20);
    FVisualCaptureBtn.SetBounds(12 + LblW + 6, 62, 114, 26);

    LblW2 := MeasureLabelWidth(FVisPosToggleLbl, 52);
    RightX := Max(12 + LblW + 6 + 114 + 10, RightColW - 12 - (LblW2 + 6 + 114));
    if Assigned(FVisPosToggleLbl) then FVisPosToggleLbl.SetBounds(RightX, 66, LblW2, 20);
    if Assigned(FPosToggleCaptureBtn) then FPosToggleCaptureBtn.SetBounds(RightX + LblW2 + 6, 62, 114, 26);

    ToggleW := 30;
    if Assigned(FhidehudToggle) then FhidehudToggle.SetBounds(12, 100, ToggleW, 20);
    LblW := MeasureLabelWidth(FVisHideLbl, 96);
    if Assigned(FVisHideLbl) then FVisHideLbl.SetBounds(12 + ToggleW + 6, 102, LblW, 20);
  end;

  // ── Card 6: Screen Placement ────────────────────────────────────────────
  if Assigned(FVisScreenSec) then
  begin
    if Assigned(FVisScreenSubLbl) then FVisScreenSubLbl.SetBounds(12, 8, 200, 22);
    MonH := Min(184, Max(118, RightH3 - 108));
    if Assigned(FVisMonitorPaintBox) then
      FVisMonitorPaintBox.SetBounds(8, 31, RightColW - 16, MonH);

    CY := 31 + MonH + 6;
    LblW := MeasureLabelWidth(FVisPosLbl, 52);
    SpinW := 142;
    StartLeft := Max(10, (RightColW - (LblW + 6 + SpinW)) div 2);
    if Assigned(FVisPosLbl) then FVisPosLbl.SetBounds(StartLeft, CY + 2, LblW, 20);
    if Assigned(FPositionCombo) then FPositionCombo.SetBounds(StartLeft + LblW + 6, CY, SpinW, 24);

    if Assigned(FPositionCombo) then
      CY := FPositionCombo.Top + Max(24, FPositionCombo.Height) + 6
    else
      CY := CY + 30;
    LblXW := MeasureLabelWidth(FVisOffsetXSubLbl, 50);
    LblYW := MeasureLabelWidth(FVisOffsetYSubLbl, 50);
    SpinW := 65;
    PairW := LblXW + 4 + SpinW + 14 + LblYW + 4 + SpinW;
    StartLeft := Max(10, (RightColW - PairW) div 2);
    if Assigned(FVisOffsetXSubLbl) then FVisOffsetXSubLbl.SetBounds(StartLeft, CY + 2, LblXW, 20);
    offsetxSpinEdit.SetBounds(StartLeft + LblXW + 4, CY, SpinW, 22);

    if Assigned(FVisOffsetYSubLbl) then FVisOffsetYSubLbl.SetBounds(StartLeft + LblXW + 4 + SpinW + 14, CY + 2, LblYW, 20);
    offsetySpinEdit.SetBounds(StartLeft + LblXW + 4 + SpinW + 14 + LblYW + 4, CY, SpinW, 22);
  end;
  end;
end;

procedure TMangoHudUiHelper.SyncVisualToggles;
var
  i: Integer;
  Tgl: TToggleSwitch;
begin
  if Assigned(FVisualToggles) then
    for i := 0 to FVisualToggles.Count - 1 do
    begin
      Tgl := TToggleSwitch(FVisualToggles[i]);
      Tgl.SyncFromLinked;
      if Tgl.Caption <> '' then
      begin
        Tgl.Caption := '';
        Tgl.Width := Tgl.GetOptimalWidth;
      end;
    end;
  SyncLayoutPresetCombo;
  SyncPositionCombo;
end;

procedure TMangoHudUiHelper.VisToggleLabelClick(Sender: TObject);
var
  Tgl: TToggleSwitch;
begin
  Tgl := nil;
  if Sender = FVisOutlineLbl then Tgl := FtextoutlineToggle
  else if Sender = FVisTextShadowLbl then Tgl := FtextshadowToggle
  else if Sender = FHudDpiScaleLbl then Tgl := FHudDpiScaleToggle
  else if Sender = FVisTransparentBgLbl then Tgl := FTransparentBgToggle
  else if Sender = FVisSepSensorBgLbl then Tgl := FSepSensorBgToggle
  else if Sender = FVisCompactLbl then Tgl := FhudcompactToggle
  else if Sender = FVisNoMarginLbl then Tgl := FhudnomarginToggle
  else if Sender = FVisStretchLbl then Tgl := FhorizontalstrechToggle
  else if Sender = FVisHideLbl then Tgl := FhidehudToggle;
  if Assigned(Tgl) and Tgl.Enabled then
    Tgl.Checked := not Tgl.Checked;
end;

procedure TMangoHudUiHelper.VisOrientPillBtnClick(Sender: TObject);
begin
  with FForm do
  begin
    if horizontalRadioButton.Checked then
    begin
      verticalRadioButton.Checked := True;
      horizontalRadioButton.Checked := False;
      GenericControlChange(verticalRadioButton);
    end
    else
    begin
      horizontalRadioButton.Checked := True;
      verticalRadioButton.Checked := False;
      GenericControlChange(horizontalRadioButton);
    end;
  end;
  SyncVisualPills;
end;

procedure TMangoHudUiHelper.VisBorderPillBtnClick(Sender: TObject);
begin
  with FForm do
  begin
    if roundRadioButton.Checked then
    begin
      squareRadioButton.Checked := True;
      roundRadioButton.Checked := False;
      if Assigned(FroundradiusTrackBar) then
        FroundradiusTrackBar.Position := 0;
      GenericControlChange(squareRadioButton);
    end
    else
    begin
      roundRadioButton.Checked := True;
      squareRadioButton.Checked := False;
      if Assigned(FroundradiusTrackBar) and (FroundradiusTrackBar.Position = 0) then
        FroundradiusTrackBar.Position := 10;
      GenericControlChange(roundRadioButton);
    end;
  end;
  SyncVisualPills;
end;

procedure TMangoHudUiHelper.RoundRadiusTrackBarChange(Sender: TObject);
begin
  if not Assigned(FroundradiusTrackBar) then Exit;

  if Assigned(FroundradiusvalueLabel) then
    FroundradiusvalueLabel.Caption := IntToStr(FroundradiusTrackBar.Position) + 'px';

  with FForm do
  begin
    if FroundradiusTrackBar.Position = 0 then
    begin
      squareRadioButton.Checked := True;
      roundRadioButton.Checked := False;
    end
    else
    begin
      roundRadioButton.Checked := True;
      squareRadioButton.Checked := False;
    end;
    GenericControlChange(Sender);
  end;
  SyncVisualPills;
end;

procedure TMangoHudUiHelper.UpdateColumnsIndicator;
begin
  if Assigned(FVisColumnsPaintBox) then FVisColumnsPaintBox.Invalidate;
end;

procedure TMangoHudUiHelper.VisColumnsPaintBoxPaint(Sender: TObject);
var
  PB: TPaintBox;
  Cols, BarW, BarH, Gap, R, Y, StartX, i, X: Integer;
  ActiveClr, InactiveClr, DivClr: TColor;
begin
  if not (Sender is TPaintBox) then Exit;
  PB := TPaintBox(Sender);

  with FForm do
    Cols := StrToIntDef(columvalueLabel.Caption, 3);
  if Cols < 1 then Cols := 1;
  if Cols > 6 then Cols := 6;

  BarW := 6;
  BarH := 18;
  Gap := 4;
  R := 2;
  Y := (PB.Height - BarH) div 2;
  StartX := 10;

  if CurrentTheme = tmLight then
  begin
    ActiveClr := $00C06000;
    InactiveClr := $00D0D0D0;
    DivClr := $00B8B8B8;
  end
  else
  begin
    ActiveClr := CLR_TEXT_ACCENT;
    InactiveClr := $00554133;
    DivClr := $004D3123;
  end;

  PB.Canvas.Pen.Color := DivClr;
  PB.Canvas.Pen.Style := psSolid;
  PB.Canvas.Pen.Width := 1;
  PB.Canvas.Line(3, Y + 1, 3, Y + BarH - 1);

  PB.Canvas.Pen.Style := psClear;
  for i := 0 to 5 do
  begin
    X := StartX + i * (BarW + Gap);
    if i < Cols then
      PB.Canvas.Brush.Color := ActiveClr
    else
      PB.Canvas.Brush.Color := InactiveClr;
    PB.Canvas.RoundRect(X, Y, X + BarW, Y + BarH, R, R);
  end;
end;

function TMangoHudUiHelper.GetActiveScreenAnchor: Integer;
begin
  Result := 0;
  with FForm do
  begin
    if topcenterRadioButton.Checked then
      Result := 1
    else if toprightRadioButton.Checked then
      Result := 2
    else if middleleftRadioButton.Checked then
      Result := 3
    else if middlerightRadioButton.Checked then
      Result := 4
    else if bottomleftRadioButton.Checked then
      Result := 5
    else if bottomcenterRadioButton.Checked then
      Result := 6
    else if bottomrightRadioButton.Checked then
      Result := 7;
  end;
end;

procedure TMangoHudUiHelper.SetActiveScreenAnchor(AAnchor: Integer);
begin
  with FForm do
  begin
    case AAnchor of
      1: topcenterRadioButton.Checked    := True;
      2: toprightRadioButton.Checked     := True;
      3: middleleftRadioButton.Checked   := True;
      4: middlerightRadioButton.Checked  := True;
      5: bottomleftRadioButton.Checked   := True;
      6: bottomcenterRadioButton.Checked := True;
      7: bottomrightRadioButton.Checked  := True;
    else
      topleftRadioButton.Checked := True;
    end;
    if Assigned(FVisMonitorPaintBox) then
      GenericControlChange(FVisMonitorPaintBox);
  end;
  UpdateMonitorVisuals;
end;

procedure TMangoHudUiHelper.UpdateMonitorVisuals;
begin
  SyncPositionCombo;
  if Assigned(FVisMonitorPaintBox) then
    FVisMonitorPaintBox.Invalidate;
end;

procedure TMangoHudUiHelper.VisMonitorPaintBoxPaint(Sender: TObject);
const
  AnchorCol: array[0..7] of Integer = (0, 1, 2, 0, 2, 0, 1, 2);
  AnchorRow: array[0..7] of Integer = (0, 0, 0, 1, 1, 2, 2, 2);
  StandH    = 18;
  ChipW     = 46;
  ChipH     = 18;
var
  PB: TPaintBox;
  IsLight: Boolean;
  BzW, BzH, BzL, BzT, BzR, BzB: Integer;
  ScrnL, ScrnT, ScrnR, ScrnB: Integer;
  CellW, CellH, PX, PY, i: Integer;
  NeckW, FootW, NeckH, FootH, NeckL, FootL, StandTop: Integer;
  Active, ChipL, ChipT, TH: Integer;
  BezelClr, BezelBorder, ScreenClr, ScreenBorder: TColor;
  AccentClr, ChipBg, ChipText, PinClr: TColor;
begin
  if not (Sender is TPaintBox) then Exit;
  PB := TPaintBox(Sender);

  IsLight := CurrentTheme = tmLight;
  if IsLight then
  begin
    BezelClr     := $00DCE2E8;
    BezelBorder  := $00B5C0CC;
    ScreenClr    := $00FFFFFF;
    ScreenBorder := $00CBD5E1;
    AccentClr    := $00C06000;
    ChipBg       := $00FFFFFF;
    ChipText     := $002A170F;
  end
  else
  begin
    BezelClr     := $0023190E;
    BezelBorder  := $003D2817;
    ScreenClr    := $00120B07;
    ScreenBorder := $00332214;
    AccentClr    := $38BDF8;
    ChipBg       := $002A170F;
    ChipText     := clWhite;
  end;

  // Clear the paint box with the card background.
  PB.Canvas.Brush.Color := IfThen(IsLight, $00F0F0F0, $002E1E1A);
  PB.Canvas.Brush.Style := bsSolid;
  PB.Canvas.Pen.Color   := PB.Canvas.Brush.Color;
  PB.Canvas.FillRect(PB.ClientRect);

  BzW := Min(PB.Width - 12, 330);
  if BzW < 40 then BzW := Max(40, PB.Width - 4);
  BzH := Min(PB.Height - StandH - 4, Max(110, Round(BzW * 9 / 16)));
  if BzH < 36 then BzH := Max(36, PB.Height - 4);
  BzL := (PB.Width - BzW) div 2;
  BzT := 2;
  BzR := BzL + BzW;
  BzB := BzT + BzH;

  // Monitor stand (neck + foot), drawn behind the bezel.
  NeckW := Min(28, Max(12, BzW div 8));
  FootW := Min(72, Max(28, BzW div 3));
  NeckH := 10;
  FootH := 5;
  NeckL := (PB.Width - NeckW) div 2;
  FootL := (PB.Width - FootW) div 2;
  StandTop := BzB;
  PB.Canvas.Brush.Color := BezelClr;
  PB.Canvas.Pen.Color   := BezelBorder;
  PB.Canvas.Pen.Width   := 1;
  PB.Canvas.RoundRect(NeckL, StandTop, NeckL + NeckW, StandTop + NeckH, 3, 3);
  PB.Canvas.RoundRect(FootL, StandTop + NeckH, FootL + FootW, StandTop + NeckH + FootH, 3, 3);

  // Outer bezel.
  PB.Canvas.Brush.Color := BezelClr;
  PB.Canvas.Pen.Color   := BezelBorder;
  PB.Canvas.RoundRect(BzL, BzT, BzR, BzB, 6, 6);

  // Inner screen.
  ScrnL := BzL + 5;
  ScrnT := BzT + 5;
  ScrnR := BzR - 5;
  ScrnB := BzB - 5;
  if (ScrnR <= ScrnL) or (ScrnB <= ScrnT) then Exit;

  PB.Canvas.Brush.Color := ScreenClr;
  PB.Canvas.Pen.Color   := ScreenBorder;
  PB.Canvas.RoundRect(ScrnL, ScrnT, ScrnR, ScrnB, 4, 4);

  // Anchor pins at each grid-cell centre (the centre cell has no pin).
  CellW := ScrnR - ScrnL;
  CellH := ScrnB - ScrnT;
  Active := GetActiveScreenAnchor;
  PB.Canvas.Pen.Style := psClear;
  for i := 0 to 7 do
  begin
    PX := ScrnL + (CellW * (2 * AnchorCol[i] + 1)) div 6;
    PY := ScrnT + (CellH * (2 * AnchorRow[i] + 1)) div 6;
    if i = Active then
      PinClr := AccentClr
    else if i = FVisHoverAnchor then
      PinClr := AccentClr
    else
      PinClr := IfThen(IsLight, $008A9AAB, $00574333);
    PB.Canvas.Brush.Color := PinClr;
    PB.Canvas.Ellipse(PX - 3, PY - 3, PX + 3, PY + 3);
  end;

  // Live mini-HUD preview chip at the active anchor.
  if (CellW > ChipW + 8) and (CellH > ChipH + 6) then
  begin
    case AnchorCol[Active] of
      0: ChipL := ScrnL + 3;
      1: ChipL := (ScrnL + ScrnR - ChipW) div 2;
    else
      ChipL := ScrnR - ChipW - 3;
    end;
    case AnchorRow[Active] of
      0: ChipT := ScrnT + 3;
      1: ChipT := (ScrnT + ScrnB - ChipH) div 2;
    else
      ChipT := ScrnB - ChipH - 3;
    end;

    PB.Canvas.Brush.Color := ChipBg;
    PB.Canvas.Pen.Color   := AccentClr;
    PB.Canvas.Pen.Style   := psSolid;
    PB.Canvas.Pen.Width   := 1;
    PB.Canvas.RoundRect(ChipL, ChipT, ChipL + ChipW, ChipT + ChipH, 3, 3);

    // Green status dot.
    PB.Canvas.Pen.Style   := psClear;
    PB.Canvas.Brush.Color := $0000C000;
    PB.Canvas.Ellipse(ChipL + 4, ChipT + ChipH div 2 - 2,
      ChipL + 8, ChipT + ChipH div 2 + 2);

    // 'HUD' label.
    PB.Canvas.Font.Name  := 'Noto Sans';
    PB.Canvas.Font.Size  := 7;
    PB.Canvas.Font.Style := [fsBold];
    PB.Canvas.Font.Color := ChipText;
    TH := PB.Canvas.TextHeight('HUD');
    PB.Canvas.Brush.Style := bsClear;
    PB.Canvas.TextOut(ChipL + 11, ChipT + (ChipH - TH) div 2, 'HUD');
    PB.Canvas.Brush.Style := bsSolid;
  end;
end;

procedure TMangoHudUiHelper.VisMonitorPaintBoxMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
const
  StandH = 18;
var
  PB: TPaintBox;
  BzW, BzH, BzL, BzT, BzR, BzB: Integer;
  ScrnL, ScrnT, ScrnR, ScrnB: Integer;
  Col, Row, Anchor: Integer;
begin
  if not (Sender is TPaintBox) then Exit;
  PB := TPaintBox(Sender);

  BzW := Min(PB.Width - 12, 330);
  if BzW < 40 then BzW := Max(40, PB.Width - 4);
  BzH := Min(PB.Height - StandH - 4, Max(110, Round(BzW * 9 / 16)));
  if BzH < 36 then BzH := Max(36, PB.Height - 4);
  BzL := (PB.Width - BzW) div 2;
  BzT := 2;
  BzR := BzL + BzW;
  BzB := BzT + BzH;

  ScrnL := BzL + 5;
  ScrnT := BzT + 5;
  ScrnR := BzR - 5;
  ScrnB := BzB - 5;

  Anchor := -1;
  if (ScrnR > ScrnL) and (ScrnB > ScrnT) and
     (X >= ScrnL) and (X < ScrnR) and (Y >= ScrnT) and (Y < ScrnB) then
  begin
    Col := ((X - ScrnL) * 3) div (ScrnR - ScrnL);
    Row := ((Y - ScrnT) * 3) div (ScrnB - ScrnT);
    if Col > 2 then Col := 2;
    if Row > 2 then Row := 2;

    case Row of
      0: case Col of
           0: Anchor := 0;
           1: Anchor := 1;
           2: Anchor := 2;
         end;
      1: case Col of
           0: Anchor := 3;
           1: Anchor := -1;
           2: Anchor := 4;
         end;
      2: case Col of
           0: Anchor := 5;
           1: Anchor := 6;
           2: Anchor := 7;
         end;
    end;
  end;

  if Anchor <> FVisHoverAnchor then
  begin
    FVisHoverAnchor := Anchor;
    if FVisHoverAnchor >= 0 then
      PB.Cursor := crHandPoint
    else
      PB.Cursor := crDefault;
    PB.Invalidate;
  end;
end;

procedure TMangoHudUiHelper.VisMonitorPaintBoxMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (Button = mbLeft) and (FVisHoverAnchor >= 0) and (FVisHoverAnchor <= 7) then
    SetActiveScreenAnchor(FVisHoverAnchor);
end;

procedure TMangoHudUiHelper.VisMonitorPaintBoxMouseLeave(Sender: TObject);
begin
  FVisHoverAnchor := -1;
  if Assigned(FVisMonitorPaintBox) then
  begin
    FVisMonitorPaintBox.Cursor := crDefault;
    FVisMonitorPaintBox.Invalidate;
  end;
end;

procedure TMangoHudUiHelper.SyncVisualPills;
begin
  with FForm do
  begin
    if Assigned(FVisOrientPillBtn) then
    begin
      SetSegmentedPillGlyph(FVisOrientPillBtn, 'Vertical', 'Horizontal', IfThen(horizontalRadioButton.Checked, 1, 0));
      StyleSegmentedFormatBtn(FVisOrientPillBtn);
      FVisOrientPillBtn.Width  := FVisOrientPillBtn.Glyph.Width + 24;
      FVisOrientPillBtn.Height := 24;
      FVisOrientPillBtn.ShowHint := True;
      FVisOrientPillBtn.Hint := 'HUD orientation: Vertical or Horizontal layout';
    end;
    if Assigned(FVisBorderPillBtn) then
    begin
      SetSegmentedPillGlyph(FVisBorderPillBtn, 'Square', 'Round', IfThen(roundRadioButton.Checked, 1, 0));
      StyleSegmentedFormatBtn(FVisBorderPillBtn);
      FVisBorderPillBtn.Width  := FVisBorderPillBtn.Glyph.Width + 24;
      FVisBorderPillBtn.Height := 24;
      FVisBorderPillBtn.ShowHint := True;
      FVisBorderPillBtn.Hint := 'HUD border style: Square or Round corners';
    end;
  end;
  UpdateColumnsIndicator;
  SyncFlowGridVisibility;
end;

procedure TMangoHudUiHelper.SyncFlowGridVisibility;
var
  IsHoriz: Boolean;
begin
  with FForm do
    IsHoriz := horizontalRadioButton.Checked;

  // In Vertical mode: show Columns controls, hide Horizontal Stretch
  if Assigned(FVisColumnsSubLbl) then FVisColumnsSubLbl.Visible := not IsHoriz;
  if Assigned(FColumnsMinusBtn) then FColumnsMinusBtn.Visible := not IsHoriz;
  if Assigned(FForm.FColumnsMinusBtn) then FForm.FColumnsMinusBtn.Visible := not IsHoriz;
  if Assigned(FForm.columvalueLabel) then FForm.columvalueLabel.Visible := not IsHoriz;
  if Assigned(FColumnsPlusBtn) then FColumnsPlusBtn.Visible := not IsHoriz;
  if Assigned(FForm.FColumnsPlusBtn) then FForm.FColumnsPlusBtn.Visible := not IsHoriz;
  if Assigned(FVisColumnsPaintBox) then FVisColumnsPaintBox.Visible := not IsHoriz;

  // In Horizontal mode: show Horizontal Stretch, hide Columns controls
  if Assigned(FVisStretchLbl) then FVisStretchLbl.Visible := IsHoriz;
  if Assigned(FhorizontalstrechToggle) then FhorizontalstrechToggle.Visible := IsHoriz;

  if Assigned(FVisFlowSec) then FVisFlowSec.Invalidate;
end;

// ============================================================================
// FPS LIMIT CHIPS — visual tag-style chip grid
// ============================================================================


procedure TMangoHudUiHelper.UpdateVisualCardTheme;
const
  DARK_BG   = $002E1E1A;  // matches PerfCardPaint / SubCardPaint dark fill
  LIGHT_BG  = $00F0F0F0;  // matches PerfCardPaint / SubCardPaint light fill
var
  i: Integer;
  CardBg, TextColor: TColor;
  Card: TPanel;
  j: Integer;
  SS: WideString;
begin
  with FForm do
  begin
  if not Assigned(FVisAppearanceCard) then Exit;

  if CurrentTheme = tmLight then
  begin
    CardBg    := LIGHT_BG;
    TextColor := LightTextColor;
  end
  else
  begin
    CardBg    := DARK_BG;
    TextColor := DarkTextColor;
  end;

  for i := 0 to 5 do
  begin
    Card := FVisualCards[i];
    if not Assigned(Card) then Continue;
    Card.Color := CardBg;
    Card.Invalidate;
    for j := 0 to Card.ControlCount - 1 do
    begin
      if Card.Controls[j] is TLabel then
      begin
        if (Card.Controls[j] <> alphavalueLabel) and
           (Card.Controls[j] <> fontsizevalueLabel) and
           (Card.Controls[j] <> FroundradiusvalueLabel) and
           (Card.Controls[j] <> columvalueLabel) then
          TLabel(Card.Controls[j]).Font.Color := TextColor;
        TLabel(Card.Controls[j]).Transparent := True;
      end;
    end;
    UpdateGenericCardTheme(Card);
  end;

  if Assigned(FVisRadiusLbl) then
    FVisRadiusLbl.Font.Color := TextColor;
  if Assigned(FVisNoMarginLbl) then
    FVisNoMarginLbl.Font.Color := TextColor;
  if Assigned(FroundradiusvalueLabel) then
    FroundradiusvalueLabel.Font.Color := CLR_TEXT_ACCENT;

  pcidevComboBox.Color      := CardBg;
  pcidevComboBox.Font.Color := TextColor;
  SS := GetComboBoxStyleSheet(CurrentTheme = tmDark);
  QWidget_setStyleSheet(TQtWidget(pcidevComboBox.Handle).Widget, @SS);

  hudtitleEdit.Color      := CardBg;
  hudtitleEdit.Font.Color := TextColor;
  if CurrentTheme = tmLight then
    SS := 'QLineEdit { background-color: rgb(242,242,242); color: rgb(0,0,0); border: 1px solid rgb(210,210,210); border-radius: 4px; padding: 2px; }'
  else
    SS := 'QLineEdit { background-color: rgb(38,46,72); color: rgb(255,255,255); border: 1px solid rgb(55,70,108); border-radius: 4px; padding: 2px; }' +
          'QLineEdit:hover { border: 1px solid rgb(80,110,170); }' +
          'QLineEdit:focus { border: 1px solid rgb(48,190,240); }';
  QWidget_setStyleSheet(TQtWidget(hudtitleEdit.Handle).Widget, @SS);

  if Assigned(FColumnsMinusBtn) then
    StyleBitBtnTheme(FColumnsMinusBtn, TextColor, CardBg);
  if Assigned(FColumnsPlusBtn) then
    StyleBitBtnTheme(FColumnsPlusBtn, TextColor, CardBg);

  if Assigned(FVisualCaptureBtn) then
    StyleBitBtnTheme(FVisualCaptureBtn, TextColor, CardBg);
  if Assigned(FPosToggleCaptureBtn) then
    StyleBitBtnTheme(FPosToggleCaptureBtn, TextColor, CardBg);
  if Assigned(FColorPaletteBtn) then
    StyleBitBtnTheme(FColorPaletteBtn, TextColor, CardBg);

  SS := GetComboBoxStyleSheet(CurrentTheme = tmDark);
  if Assigned(FColorPresetCombo) and FColorPresetCombo.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FColorPresetCombo.Handle).Widget, @SS);
  if Assigned(FLayoutPresetCombo) and FLayoutPresetCombo.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FLayoutPresetCombo.Handle).Widget, @SS);
  if Assigned(FSensorHeaderModeCombo) and FSensorHeaderModeCombo.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FSensorHeaderModeCombo.Handle).Widget, @SS);
  if Assigned(FSensorUnitModeCombo) and FSensorUnitModeCombo.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FSensorUnitModeCombo.Handle).Widget, @SS);
  if Assigned(FPositionCombo) and FPositionCombo.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FPositionCombo.Handle).Widget, @SS);

  if Assigned(offsetxSpinEdit) and offsetxSpinEdit.HandleAllocated then
  begin
    offsetxSpinEdit.Font.Size   := 8;
    offsetxSpinEdit.Font.Height := 0;
    offsetxSpinEdit.Font.Style  := [fsBold];
    offsetxSpinEdit.Font.Color  := clWhite;
    offsetxSpinEdit.Width       := 60;
    offsetxSpinEdit.Height      := 22;
    if CurrentTheme = tmLight then
      SS := 'QSpinBox { background-color: rgb(240, 240, 240); color: rgb(0, 0, 0); border: 1px solid rgb(200, 200, 200); border-radius: 4px; padding-left: 2px; padding-right: 15px; font-size: 8px; font-weight: bold; } ' +
            'QSpinBox QLineEdit { background: transparent; color: rgb(0, 0, 0); font-size: 8px; font-weight: bold; padding: 0px; margin: 0px; border: none; } ' +
            'QSpinBox::up-button { subcontrol-origin: border; subcontrol-position: top right; width: 13px; background-color: rgb(225, 225, 225); border-left: 1px solid rgb(200, 200, 200); border-bottom: 1px solid rgb(200, 200, 200); } ' +
            'QSpinBox::down-button { subcontrol-origin: border; subcontrol-position: bottom right; width: 13px; background-color: rgb(225, 225, 225); border-left: 1px solid rgb(200, 200, 200); }'
    else
      SS := 'QSpinBox { background-color: rgb(34, 42, 64); color: rgb(255, 255, 255); border: 1px solid rgb(64, 82, 126); border-radius: 4px; padding-left: 2px; padding-right: 15px; font-size: 8px; font-weight: bold; } ' +
            'QSpinBox QLineEdit { background: transparent; color: rgb(255, 255, 255); font-size: 8px; font-weight: bold; padding: 0px; margin: 0px; border: none; } ' +
            'QSpinBox::up-button { subcontrol-origin: border; subcontrol-position: top right; width: 13px; background-color: rgb(44, 54, 82); border-left: 1px solid rgb(64, 82, 126); border-bottom: 1px solid rgb(64, 82, 126); } ' +
            'QSpinBox::up-button:hover { background-color: rgb(64, 78, 116); } ' +
            'QSpinBox::down-button { subcontrol-origin: border; subcontrol-position: bottom right; width: 13px; background-color: rgb(44, 54, 82); border-left: 1px solid rgb(64, 82, 126); } ' +
            'QSpinBox::down-button:hover { background-color: rgb(64, 78, 116); }';
    QWidget_setStyleSheet(TQtWidget(offsetxSpinEdit.Handle).Widget, @SS);
  end;

  if Assigned(offsetySpinEdit) and offsetySpinEdit.HandleAllocated then
  begin
    offsetySpinEdit.Font.Size   := 8;
    offsetySpinEdit.Font.Height := 0;
    offsetySpinEdit.Font.Style  := [fsBold];
    offsetySpinEdit.Font.Color  := clWhite;
    offsetySpinEdit.Width       := 60;
    offsetySpinEdit.Height      := 22;
    if CurrentTheme = tmLight then
      SS := 'QSpinBox { background-color: rgb(240, 240, 240); color: rgb(0, 0, 0); border: 1px solid rgb(200, 200, 200); border-radius: 4px; padding-left: 2px; padding-right: 15px; font-size: 8px; font-weight: bold; } ' +
            'QSpinBox QLineEdit { background: transparent; color: rgb(0, 0, 0); font-size: 8px; font-weight: bold; padding: 0px; margin: 0px; border: none; } ' +
            'QSpinBox::up-button { subcontrol-origin: border; subcontrol-position: top right; width: 13px; background-color: rgb(225, 225, 225); border-left: 1px solid rgb(200, 200, 200); border-bottom: 1px solid rgb(200, 200, 200); } ' +
            'QSpinBox::down-button { subcontrol-origin: border; subcontrol-position: bottom right; width: 13px; background-color: rgb(225, 225, 225); border-left: 1px solid rgb(200, 200, 200); }'
    else
      SS := 'QSpinBox { background-color: rgb(34, 42, 64); color: rgb(255, 255, 255); border: 1px solid rgb(64, 82, 126); border-radius: 4px; padding-left: 2px; padding-right: 15px; font-size: 8px; font-weight: bold; } ' +
            'QSpinBox QLineEdit { background: transparent; color: rgb(255, 255, 255); font-size: 8px; font-weight: bold; padding: 0px; margin: 0px; border: none; } ' +
            'QSpinBox::up-button { subcontrol-origin: border; subcontrol-position: top right; width: 13px; background-color: rgb(44, 54, 82); border-left: 1px solid rgb(64, 82, 126); border-bottom: 1px solid rgb(64, 82, 126); } ' +
            'QSpinBox::up-button:hover { background-color: rgb(64, 78, 116); } ' +
            'QSpinBox::down-button { subcontrol-origin: border; subcontrol-position: bottom right; width: 13px; background-color: rgb(44, 54, 82); border-left: 1px solid rgb(64, 82, 126); } ' +
            'QSpinBox::down-button:hover { background-color: rgb(64, 78, 116); }';
    QWidget_setStyleSheet(TQtWidget(offsetySpinEdit.Handle).Widget, @SS);
  end;

  alphavalueLabel.Font.Color    := CLR_TEXT_ACCENT;
  alphavalueLabel.Font.Style    := [fsBold];
  alphavalueLabel.Transparent   := True;
  fontsizevalueLabel.Font.Color := CLR_TEXT_ACCENT;
  fontsizevalueLabel.Font.Style := [fsBold];
  fontsizevalueLabel.Transparent := True;
  columvalueLabel.Font.Color    := CLR_TEXT_ACCENT;
  columvalueLabel.Font.Style    := [fsBold];
  columvalueLabel.Transparent   := True;
  columvalueLabel.Alignment     := taCenter;
  if Assigned(FSensorFontHintLbl) then
    FSensorFontHintLbl.Font.Color := IfThen(CurrentTheme = tmLight, $00606875, $00B8A89E);

  SS := GetSpinBoxStyleSheet(CurrentTheme = tmDark);
  if Assigned(FTextAlphaSpin) and FTextAlphaSpin.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FTextAlphaSpin.Handle).Widget, @SS);
  if Assigned(FOutlineThickSpin) and FOutlineThickSpin.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FOutlineThickSpin.Handle).Widget, @SS);
  if Assigned(FFontScaleSpin) and FFontScaleSpin.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FFontScaleSpin.Handle).Widget, @SS);
  if Assigned(FFontSizeSecSpin) and FFontSizeSecSpin.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FFontSizeSecSpin.Handle).Widget, @SS);
  if Assigned(FSensorFontSizeSpin) and FSensorFontSizeSpin.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FSensorFontSizeSpin.Handle).Widget, @SS);
  if Assigned(FGraphFontSizeSpin) and FGraphFontSizeSpin.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FGraphFontSizeSpin.Handle).Widget, @SS);
  if Assigned(FSensorGrpFontSizeSpin) and FSensorGrpFontSizeSpin.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FSensorGrpFontSizeSpin.Handle).Widget, @SS);
  if Assigned(FSensorHdrFontSizeSpin) and FSensorHdrFontSizeSpin.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FSensorHdrFontSizeSpin.Handle).Widget, @SS);
  if Assigned(FBgAlphaSpin) and FBgAlphaSpin.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FBgAlphaSpin.Handle).Widget, @SS);
  if Assigned(FSensorBgAlphaSpin) and FSensorBgAlphaSpin.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FSensorBgAlphaSpin.Handle).Widget, @SS);
  if Assigned(FSensorRowSpSpin) and FSensorRowSpSpin.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FSensorRowSpSpin.Handle).Widget, @SS);
  if Assigned(FSensorColSpSpin) and FSensorColSpSpin.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FSensorColSpSpin.Handle).Widget, @SS);
  if Assigned(FSensorGrpSpSpin) and FSensorGrpSpSpin.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FSensorGrpSpSpin.Handle).Widget, @SS);

  UpdateColumnsIndicator;
  SyncVisualPills;
  end;
end;


procedure TMangoHudUiHelper.BuildFpsLimitEdit;
var
  IsLight: Boolean;
  Bg, TextColor, EditBg: TColor;
  Lbl: TLabel;
  ContL, ContT, ContW, ContH: Integer;
  SS: WideString;
begin
  with FForm do
  begin
  IsLight   := CurrentTheme = tmLight;
  Bg        := IfThen(IsLight, clWhite, RGBToColor(26, 30, 46));
  TextColor := IfThen(IsLight, LightTextColor, DarkTextColor);
  EditBg    := IfThen(IsLight, $00F5F5F5, $002E2E2E);

  // ── Free anchors that pointed to fpslimCheckGroup ─────────────────────────
  fpscolorCheckBox.AnchorSideLeft.Control   := nil;
  fpscolorCheckBox.AnchorSideTop.Control    := nil;
  fpscolorCheckBox.AnchorSideBottom.Control := nil;
  fpscolorCheckBox.Anchors := [akLeft, akTop];

  fpscolor1ColorButton.AnchorSideLeft.Control   := nil;
  fpscolor1ColorButton.AnchorSideTop.Control    := nil;
  fpscolor1ColorButton.AnchorSideBottom.Control := nil;
  fpscolor1ColorButton.Anchors := [akLeft, akTop];

  fpscolor2ColorButton.AnchorSideLeft.Control   := nil;
  fpscolor2ColorButton.AnchorSideTop.Control    := nil;
  fpscolor2ColorButton.AnchorSideBottom.Control := nil;
  fpscolor2ColorButton.Anchors := [akLeft, akTop];

  fpscolor3ColorButton.AnchorSideLeft.Control   := nil;
  fpscolor3ColorButton.AnchorSideRight.Control  := nil;
  fpscolor3ColorButton.AnchorSideTop.Control    := nil;
  fpscolor3ColorButton.AnchorSideBottom.Control := nil;
  fpscolor3ColorButton.Anchors := [akLeft, akTop];

  fpscolor2SpinEdit.AnchorSideLeft.Control   := nil;
  fpscolor2SpinEdit.AnchorSideTop.Control    := nil;
  fpscolor2SpinEdit.AnchorSideBottom.Control := nil;
  fpscolor2SpinEdit.Anchors := [akLeft, akTop];

  fpscolor3SpinEdit.AnchorSideLeft.Control   := nil;
  fpscolor3SpinEdit.AnchorSideTop.Control    := nil;
  fpscolor3SpinEdit.AnchorSideRight.Control  := nil;
  fpscolor3SpinEdit.AnchorSideBottom.Control := nil;
  fpscolor3SpinEdit.Anchors := [akLeft, akTop];

  methodLabel.AnchorSideLeft.Control   := nil;
  methodLabel.AnchorSideTop.Control    := nil;
  methodLabel.AnchorSideBottom.Control := nil;
  methodLabel.Anchors := [akLeft, akTop];

  fpslimmetComboBox.AnchorSideLeft.Control   := nil;
  fpslimmetComboBox.AnchorSideTop.Control    := nil;
  fpslimmetComboBox.AnchorSideBottom.Control := nil;
  fpslimmetComboBox.Anchors := [akLeft, akTop];

  limtoggleLabel.AnchorSideLeft.Control   := nil;
  limtoggleLabel.AnchorSideTop.Control    := nil;
  limtoggleLabel.AnchorSideRight.Control  := nil;
  limtoggleLabel.AnchorSideBottom.Control := nil;
  limtoggleLabel.Anchors := [akLeft, akTop];

  // Reparent controls to FPerfLimitSec
  fpscolorCheckBox.Parent          := FPerfLimitSec;
  fpscolor1ColorButton.Parent      := FPerfLimitSec;
  fpscolor2ColorButton.Parent      := FPerfLimitSec;
  fpscolor3ColorButton.Parent      := FPerfLimitSec;
  fpscolor2SpinEdit.Parent         := FPerfLimitSec;
  fpscolor3SpinEdit.Parent         := FPerfLimitSec;
  methodLabel.Parent               := FPerfLimitSec;
  fpslimmetComboBox.Parent         := FPerfLimitSec;

  fpscolor1ColorButton.BorderWidth := 0;
  fpscolor1ColorButton.ButtonColorSize := 80;
  fpscolor2ColorButton.BorderWidth := 0;
  fpscolor2ColorButton.ButtonColorSize := 80;
  fpscolor3ColorButton.BorderWidth := 0;
  fpscolor3ColorButton.ButtonColorSize := 80;

  ContL := 12;
  ContT := 32;
  ContW := FPerfLimitSec.Width - 24;
  ContH := FPerfLimitSec.Height - ContT;

  // Title label with lightning icon
  FFpsLimitTitleLbl := TLabel.Create(FForm);
  FFpsLimitTitleLbl.Parent := FPerfLimitSec;
  FFpsLimitTitleLbl.Caption := 'FPS Limit';
  FFpsLimitTitleLbl.Font.Name := 'Noto Sans';
  FFpsLimitTitleLbl.Font.Color := TextColor;
  FFpsLimitTitleLbl.Font.Style := [];
  FFpsLimitTitleLbl.Font.Size := 9;
  FFpsLimitTitleLbl.Transparent := True;
  FFpsLimitTitleLbl.Alignment := taLeftJustify;
  FFpsLimitTitleLbl.AutoSize := False;
  FFpsLimitTitleLbl.SetBounds(ContL + 6, ContT + 8, 140, 20);
  FFpsLimitTitleLbl.Anchors := [akLeft, akTop];

  // Create the edit — compact, proportionate font
  FFpsLimitEdit := TEdit.Create(FForm);
  FFpsLimitEdit.Parent := FPerfLimitSec;
  FFpsLimitEdit.SetBounds(ContL + 6, ContT + 30, 105, 28);
  FFpsLimitEdit.AutoSize := False;
  FFpsLimitEdit.Constraints.MinWidth := 80;
  FFpsLimitEdit.Constraints.MaxWidth := 220;
  FFpsLimitEdit.Anchors := [akLeft, akTop];
  FFpsLimitEdit.Font.Name := 'Noto Sans';
  FFpsLimitEdit.Font.Size := 10;
  FFpsLimitEdit.Font.Color := TextColor;
  FFpsLimitEdit.Color := EditBg;
  FFpsLimitEdit.BorderStyle := bsNone;
  FFpsLimitEdit.Alignment := taCenter;
  FFpsLimitEdit.Text := '0';
  FFpsLimitEdit.Hint := 'e.g. 30,60,120,0 — 0 to unlimited' + LineEnding + 'Separate values with commas to cycle limits using the toggle key';
  FFpsLimitEdit.ShowHint := True;
  // Force QLineEdit stylesheet — KDE/Breeze ignores LCL Color/Font.Color
  if CurrentTheme = tmLight then
    SS := 'QLineEdit { background-color: rgb(245,245,245); color: rgb(0,0,0); border: 1px solid rgb(210,215,225); border-radius: 4px; padding: 2px 4px; }' +
          'QLineEdit:hover { border: 1px solid rgb(160,175,200); }' +
          'QLineEdit:focus { border: 1px solid rgb(48,120,200); }'
  else
    SS := 'QLineEdit { background-color: rgb(38,46,72); color: rgb(255,255,255); border: 1px solid rgb(55,70,108); border-radius: 4px; padding: 2px 4px; }' +
          'QLineEdit:hover { border: 1px solid rgb(80,110,170); }' +
          'QLineEdit:focus { border: 1px solid rgb(48,190,240); }';
  QWidget_setStyleSheet(TQtWidget(FFpsLimitEdit.Handle).Widget, @SS);

  // Small hint label below the edit
  FFpsLimitHintLbl := TLabel.Create(FForm);
  FFpsLimitHintLbl.Parent := FPerfLimitSec;
  FFpsLimitHintLbl.Caption := 'e.g. 30,60,120,0 — 0 to unlimited';
  FFpsLimitHintLbl.Font.Name := 'Noto Sans';
  FFpsLimitHintLbl.Font.Color := IfThen(IsLight, $00777777, $009E9E9E);
  FFpsLimitHintLbl.Font.Size := 8;
  FFpsLimitHintLbl.Transparent := True;
  FFpsLimitHintLbl.Alignment := taCenter;
  FFpsLimitHintLbl.AutoSize := False;
  FFpsLimitHintLbl.SetBounds(ContL + 6, ContT + 84, ContW - 12, 18);
  FFpsLimitHintLbl.Anchors := [akLeft, akTop];
  FFpsLimitHintLbl.Visible := False;

  // ── Spread controls vertically: edit top, colours middle, method bottom ───
  fpscolorCheckBox.SetBounds(ContL + (ContW - 150) div 2, ContT + 115, 150, 21);
  fpscolorCheckBox.Font.Color := TextColor;

  fpscolor1ColorButton.SetBounds(ContL + 6,        ContT + 140, 80, 18);
  fpscolor2ColorButton.SetBounds(ContL + ContW div 2 - 40, ContT + 140, 80, 18);
  fpscolor3ColorButton.SetBounds(ContL + ContW - 86,      ContT + 140, 80, 18);

  fpscolor2SpinEdit.SetBounds(ContL + ContW div 2 - 35, ContT + 165, 70, 26);
  fpscolor3SpinEdit.SetBounds(ContL + ContW - 81,      ContT + 165, 70, 26);

  // ── Method / Limit toggle key pinned above the vkNemu section ─────────────
  methodLabel.SetBounds(ContL + 6, 185, 60, 18);
  methodLabel.Font.Color := TextColor;

  fpslimmetComboBox.SetBounds(ContL + 6, 203, 110, 32);

  limtoggleLabel.SetBounds(ContL + 140, 185, 120, 18);
  if Assigned(FLimitCaptureBtn) then
    FLimitCaptureBtn.SetBounds(ContL + 140, 203, 160, 28);
  end;
end;


procedure TMangoHudUiHelper.InitPerformanceTab;
const
  GB_OFFSET = 24;
  CARD_BG   = $002E1E1A;  // rgb(26, 30, 46)
  IMARGIN   = 6;
  IGAP      = 8;

  // Vertical layout: 4 stacked master cards
  CARD0_TOP = 4;
  CARD0_H   = 185;
  CARD1_TOP = CARD0_TOP + CARD0_H + 8;
  CARD1_H   = 236;
  CARD2_TOP = CARD1_TOP + CARD1_H + 8;
  CARD2_H   = 250;
  CARD3_TOP = CARD2_TOP + CARD2_H + 8;
  CARD3_H   = 188;

  procedure MakePerfCard(AIndex, ATop, AHeight: Integer;
                         const ATitle1, ATitle2: string;
                         out Sec1, Sec2: TPanel);
  var
    Card: TPanel;
    Lbl1, Lbl2: TLabel;
    IsLight: Boolean;
    BgColor, TextColor: TColor;
    HalfW: Integer;
  begin
    with FForm do
    begin
      IsLight   := CurrentTheme = tmLight;
      BgColor   := IfThen(IsLight, clWhite, RGBToColor(26, 30, 46));
      TextColor := IfThen(IsLight, LightTextColor, DarkTextColor);

      Card := TPanel.Create(FForm);
      Card.Parent      := FPerfBgPanel;
      Card.BevelOuter  := bvNone;
      Card.BorderStyle := bsNone;
      Card.Caption     := '';
      Card.Color       := BgColor;
      Card.ParentColor := False;
      Card.OnPaint     := @FForm.SubCardPaint;
      Card.SetBounds(4, ATop, 800, AHeight);  // provisional; corrected by Reflow
      FPerfCards[AIndex] := Card;

      HalfW := Card.Width div 2;

      // Create the two sub-panels
      Sec1 := TPanel.Create(FForm);
      Sec1.Parent      := Card;
      Sec1.BevelOuter  := bvNone;
      Sec1.BorderStyle := bsNone;
      Sec1.Caption     := '';
      Sec1.Color       := BgColor;
      Sec1.OnPaint     := @FForm.SubCardPaint;
      Sec1.SetBounds(IMARGIN, GB_OFFSET, HalfW - 10, AHeight - GB_OFFSET - IMARGIN);

      Sec2 := TPanel.Create(FForm);
      Sec2.Parent      := Card;
      Sec2.BevelOuter  := bvNone;
      Sec2.BorderStyle := bsNone;
      Sec2.Caption     := '';
      Sec2.Color       := BgColor;
      Sec2.OnPaint     := @FForm.SubCardPaint;
      Sec2.SetBounds(HalfW + 4, GB_OFFSET, HalfW - 10, AHeight - GB_OFFSET - IMARGIN);

      // Left section title
      Lbl1 := TLabel.Create(Card);
      Lbl1.Parent      := Card;
      StyleLabel(Lbl1, lrSectionTitle);
      Lbl1.Caption     := ATitle1;
      Lbl1.SetBounds(IMARGIN + 12, 5, 200, 18);
      FPerfLeftLbl[AIndex] := Lbl1;

      // Right section title
      Lbl2 := TLabel.Create(Card);
      Lbl2.Parent      := Card;
      StyleLabel(Lbl2, lrSectionTitle);
      Lbl2.Caption     := ATitle2;
      Lbl2.ShowAccelChar := False;
      Lbl2.SetBounds(HalfW + 16, 5, 200, 18);
      FPerfRightLbl[AIndex] := Lbl2;
    end;
  end;

  procedure MakeVsyncRow(AIndex: Integer; ARow, AHeight: Integer;
                         Logo: TImage; Combo: TComboBox);
  var
    Row: TPanel;
  begin
    with FForm do
    begin
      Row := TPanel.Create(FPerfVsyncSec);
      Row.Parent      := FPerfVsyncSec;
      Row.BevelOuter  := bvNone;
      Row.Caption     := '';
      Row.ParentColor := True;
      Row.SetBounds(8, ARow, FPerfVsyncSec.ClientWidth - 16, AHeight);
      Row.Anchors     := [akLeft, akTop, akRight];
      FVsyncRows[AIndex] := Row;

      Logo.Parent      := Row;
      Logo.Transparent := True;
      Logo.AnchorSideLeft.Control  := nil;
      Logo.AnchorSideTop.Control   := nil;
      Logo.AnchorSideRight.Control := nil;
      Logo.Anchors := [akLeft, akTop];
      Logo.Left    := 8;
      Logo.Top     := (AHeight - Logo.Height) div 2;

      Combo.Parent := Row;
      Combo.Width  := 140;
      Combo.AnchorSideLeft.Control   := nil;
      Combo.AnchorSideTop.Control    := nil;
      Combo.AnchorSideRight.Control  := nil;
      Combo.AnchorSideBottom.Control := nil;
      Combo.Anchors := [akLeft, akTop];
      Combo.Top     := (AHeight - Combo.Height) div 2;
      Combo.Left    := Logo.Left + Logo.Width + 8;
    end;
  end;

  function PlacePerfToggle(ACheckBox: TCheckBox; AParent: TWinControl): TToggleSwitch;
  begin
    Result := TToggleSwitch.Create(FForm);
    Result.Parent := AParent;
    Result.LinkToCheckBox(ACheckBox);
    Result.Height := 20;
    Result.Width  := Result.GetOptimalWidth;
    FPerfToggles.Add(Result);
  end;

var
  SS: WideString;
  TextColor: TColor;
  i: Integer;
  PresetCaptions: array[0..3] of string;
  PresetValues: array[0..3] of Integer;
begin
  with FForm do
  begin
  TextColor := IfThen(CurrentTheme = tmLight, LightTextColor, DarkTextColor);

  // ── Scroll container fills the tab ──────────────────────────────────────
  FPerfScrollBox := TScrollBox.Create(FForm);
  FPerfScrollBox.Parent      := performanceTabSheet;
  FPerfScrollBox.Align       := alClient;
  FPerfScrollBox.AutoScroll  := True;
  FPerfScrollBox.BorderStyle := bsNone;
  FPerfScrollBox.HorzScrollBar.Visible := False;
  FPerfScrollBox.Color       := RGBToColor(22, 26, 40);
  FPerfScrollBox.ParentColor := False;
  ApplyModernScrollBarStylesheet(FPerfScrollBox);
  FPerfScrollBox.OnResize := @PerfScrollBoxResize;

  FPerfBgPanel := TPanel.Create(FForm);
  FPerfBgPanel.Parent     := FPerfScrollBox;
  FPerfBgPanel.BevelOuter := bvNone;
  FPerfBgPanel.Color      := RGBToColor(22, 26, 40);
  FPerfBgPanel.OnPaint    := @FForm.PresetsWrapperPaint;
  FPerfBgPanel.Caption    := '';
  FPerfBgPanel.Left       := 0;
  FPerfBgPanel.Top        := 0;
  FPerfBgPanel.Width      := FPerfScrollBox.ClientWidth;
  FPerfBgPanel.Height     := 700;

  // Four master cards: Rate Control & Sync, Telemetry, Energy & Visual, Frametime & Stats Control.
  MakePerfCard(0, CARD0_TOP, CARD0_H, 'Rate Control', 'VSYNC', FPerfLimitSec, FPerfVsyncSec);
  MakePerfCard(1, CARD1_TOP, CARD1_H, 'Frame Rate', 'Frame Timing', FPerfInfoSec, FPerfFrametimeSec);
  MakePerfCard(2, CARD2_TOP, CARD2_H, 'Idle Limiter (vkNemu)', 'Filters & LOD', FVkNemuSec, FPerfFiltersSec);
  MakePerfCard(3, CARD3_TOP, CARD3_H, 'Frametime Graph Settings', 'Statistics && Session Control', FFrametimeAdvSec, FStatsCtrlSec);
  FForm.FFrametimeAdvSec := FFrametimeAdvSec;
  FForm.FStatsCtrlSec := FStatsCtrlSec;

  // ── Card 0: FPS Limiter toggle-key capture button ───────────────────────
  fpslimtoggleComboBox.Visible := False;

  limtoggleLabel.AnchorSideLeft.Control   := nil;
  limtoggleLabel.AnchorSideTop.Control    := nil;
  limtoggleLabel.AnchorSideRight.Control  := nil;
  limtoggleLabel.AnchorSideBottom.Control := nil;
  limtoggleLabel.Anchors := [akLeft, akTop];
  limtoggleLabel.Parent  := FPerfLimitSec;
  limtoggleLabel.Font.Color := TextColor;
  limtoggleLabel.ParentColor := True;

  FLimitCaptureBtn := TBitBtn.Create(FPerfLimitSec);
  FLimitCaptureBtn.Parent  := FPerfLimitSec;
  FLimitCaptureBtn.Tag     := 2;
  FLimitCaptureBtn.OnClick := @FForm.CaptureBtnClick;
  FLimitCaptureBtn.Cursor  := crHandPoint;
  FLimitCaptureBtn.Font.Color := TextColor;
  if Trim(fpslimtoggleComboBox.Text) <> '' then
    FLimitCaptureBtn.Caption := '⌨ ' + fpslimtoggleComboBox.Text
  else
    FLimitCaptureBtn.Caption := '⌨ Capture';

  StyleBitBtnTheme(FLimitCaptureBtn, TextColor, CARD_BG);

  // ── Card 1 left: Frame Rate telemetry ───────────────────────────────────
  fpsCheckBox.Parent                := FPerfInfoSec;
  fpsavgCheckBox.Parent             := FPerfInfoSec;
  fpsavgBitBtn.Parent               := FPerfInfoSec;
  showfpslimCheckBox.Parent         := FPerfInfoSec;
  framecountCheckBox.Parent         := FPerfInfoSec;
  vpsCheckBox.Parent                := FPerfFrametimeSec;

  // ── Card 1 right: Frame Timing & plots ──────────────────────────────────
  frametimegraphCheckBox.Parent     := FPerfFrametimeSec;
  if not Assigned(frametimedetailedCheckBox) then
  begin
    frametimedetailedCheckBox := TCheckBox.Create(FForm);
    frametimedetailedCheckBox.Name := 'frametimedetailedCheckBox';
    frametimedetailedCheckBox.Caption := 'Frame Time +';
    frametimedetailedCheckBox.Hint := 'Show detailed frame timing breakdown';
    frametimedetailedCheckBox.ShowHint := True;
  end;
  frametimedetailedCheckBox.Parent  := FPerfFrametimeSec;
  frametimegraphColorButton.Parent  := FPerfFrametimeSec;
  frametimetypeBitBtn.Parent        := FPerfFrametimeSec;
  ftraceCheckBox.Parent             := FPerfFrametimeSec;

  FframetimetypeLbl := TLabel.Create(FForm);
  FframetimetypeLbl.Parent := FPerfFrametimeSec;
  StyleLabel(FframetimetypeLbl, lrControlLabel);
  FframetimetypeLbl.Caption := 'Plot style:';
  FframetimetypeLbl.Visible := False;

  RefreshFormatPills;

  // Create and link Performance toggles
  FfpsToggle               := PlacePerfToggle(fpsCheckBox, FPerfInfoSec);

  FFpsDisplayModeLbl := TLabel.Create(FForm);
  FFpsDisplayModeLbl.Parent := FPerfInfoSec;
  StyleLabel(FFpsDisplayModeLbl, lrControlLabel);
  FFpsDisplayModeLbl.Caption := 'FPS Mode:';
  FFpsDisplayModeLbl.AutoSize := False;

  FFpsDisplayModeCombo := TComboBox.Create(FForm);
  FFpsDisplayModeCombo.Parent := FPerfInfoSec;
  FFpsDisplayModeCombo.Style := csDropDownList;
  FFpsDisplayModeCombo.Height := 24;
  FFpsDisplayModeCombo.Width := 94;
  FFpsDisplayModeCombo.Items.Add('Classic');
  FFpsDisplayModeCombo.Items.Add('Table');
  FFpsDisplayModeCombo.Items.Add('Both');
  FFpsDisplayModeCombo.ItemIndex := 0;
  FFpsDisplayModeCombo.ShowHint := True;
  FFpsDisplayModeCombo.Hint := 'Where to show FPS & Frametime values (fps_display_mode: classic / table / both)';
  FFpsDisplayModeCombo.OnChange := @FpsDisplayModeComboChange;
  SS := GetComboBoxStyleSheet(CurrentTheme = tmDark);
  if FFpsDisplayModeCombo.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FFpsDisplayModeCombo.Handle).Widget, @SS);

  FfpsavgToggle            := PlacePerfToggle(fpsavgCheckBox, FPerfInfoSec);
  FshowfpslimToggle        := PlacePerfToggle(showfpslimCheckBox, FPerfInfoSec);
  FframecountToggle        := PlacePerfToggle(framecountCheckBox, FPerfInfoSec);

  for i := 0 to 7 do
  begin
    FFpsMetricChecks[i] := TCheckBox.Create(FForm);
    FFpsMetricChecks[i].Parent := FPerfInfoSec;
    FFpsMetricChecks[i].Tag := 99;
    FFpsMetricChecks[i].Font.Color := TextColor;
    FFpsMetricChecks[i].ParentColor := True;
    FFpsMetricChecks[i].ShowHint := True;
    FFpsMetricChecks[i].OnChange := @FpsMetricCheckChange;
    case i of
      0: begin FFpsMetricChecks[i].Caption := 'AVG'; FFpsMetricChecks[i].Hint := 'Average FPS (avg)'; end;
      1: begin FFpsMetricChecks[i].Caption := 'MIN'; FFpsMetricChecks[i].Hint := 'Minimum FPS (min)'; end;
      2: begin FFpsMetricChecks[i].Caption := 'MAX'; FFpsMetricChecks[i].Hint := 'Maximum FPS (max)'; end;
      3: begin FFpsMetricChecks[i].Caption := '0.01'; FFpsMetricChecks[i].Hint := '1% Low FPS (0.01)'; end;
      4: begin FFpsMetricChecks[i].Caption := '0.001'; FFpsMetricChecks[i].Hint := '0.1% Low FPS (0.001)'; end;
      5: begin FFpsMetricChecks[i].Caption := 'FT Min'; FFpsMetricChecks[i].Hint := 'Minimum Frametime ms (ft_min)'; end;
      6: begin FFpsMetricChecks[i].Caption := 'FT Max'; FFpsMetricChecks[i].Hint := 'Maximum Frametime ms (ft_max)'; end;
      7: begin FFpsMetricChecks[i].Caption := 'FT Avg'; FFpsMetricChecks[i].Hint := 'Average Frametime ms (ft_avg)'; end;
    end;
  end;

  FResetFpsLbl := TLabel.Create(FForm);
  FResetFpsLbl.Parent := FPerfInfoSec;
  StyleLabel(FResetFpsLbl, lrControlLabel);
  FResetFpsLbl.Caption := 'Reset FPS:';
  FResetFpsLbl.AutoSize := False;
  FResetFpsLbl.ShowAccelChar := False;

  FResetFpsEdit := TEdit.Create(FForm);
  FResetFpsEdit.Parent := FPerfInfoSec;
  FResetFpsEdit.TextHint := 'Shift_R+F9';
  FResetFpsEdit.Hint := 'MangoHud keybind to reset FPS/frametime statistics (reset_fps_metrics)';
  FResetFpsEdit.ShowHint := True;
  FResetFpsEdit.OnChange := @ResetFpsEditChange;

  FResetFpsCaptureBtn := TBitBtn.Create(FForm);
  FResetFpsCaptureBtn.Parent := FPerfInfoSec;
  FResetFpsCaptureBtn.Tag := 9;
  FResetFpsCaptureBtn.OnClick := @FForm.CaptureBtnClick;
  FResetFpsCaptureBtn.Cursor := crHandPoint;
  FResetFpsCaptureBtn.Caption := '⌨ None';
  FResetFpsCaptureBtn.Hint := 'Capture keybind to reset FPS/frametime stats';
  FResetFpsCaptureBtn.ShowHint := True;
  StyleBitBtnTheme(FResetFpsCaptureBtn, TextColor, CARD_BG);

  FvpsToggle               := PlacePerfToggle(vpsCheckBox, FPerfFrametimeSec);
  FframetimegraphToggle    := PlacePerfToggle(frametimegraphCheckBox, FPerfFrametimeSec);
  FframetimedetailedToggle := PlacePerfToggle(frametimedetailedCheckBox, FPerfFrametimeSec);
  FftraceToggle            := PlacePerfToggle(ftraceCheckBox, FPerfFrametimeSec);

  // ── Card 3 left: Frametime Graph Advanced Settings ─────────────────────
  FFtWidthLbl := TLabel.Create(FForm); FFtWidthLbl.Parent := FFrametimeAdvSec; StyleLabel(FFtWidthLbl, lrControlLabel); FFtWidthLbl.Caption := 'Width:'; FFtWidthLbl.AutoSize := False;
  FFtWidthSpin := TSpinEdit.Create(FForm); FFtWidthSpin.Parent := FFrametimeAdvSec; FFtWidthSpin.MinValue := 0; FFtWidthSpin.MaxValue := 2048; FFtWidthSpin.Value := 0; FFtWidthSpin.ShowHint := True; FFtWidthSpin.Hint := 'Frametime graph width px (0 = Auto, frametime_width)'; FFtWidthSpin.OnChange := @FrametimeAdvControlChange;

  FFtHeightLbl := TLabel.Create(FForm); FFtHeightLbl.Parent := FFrametimeAdvSec; StyleLabel(FFtHeightLbl, lrControlLabel); FFtHeightLbl.Caption := 'Height:'; FFtHeightLbl.AutoSize := False;
  FFtHeightSpin := TSpinEdit.Create(FForm); FFtHeightSpin.Parent := FFrametimeAdvSec; FFtHeightSpin.MinValue := 0; FFtHeightSpin.MaxValue := 600; FFtHeightSpin.Value := 0; FFtHeightSpin.ShowHint := True; FFtHeightSpin.Hint := 'Frametime graph height px (0 = Auto, frametime_height)'; FFtHeightSpin.OnChange := @FrametimeAdvControlChange;

  FFtSamplesLbl := TLabel.Create(FForm); FFtSamplesLbl.Parent := FFrametimeAdvSec; StyleLabel(FFtSamplesLbl, lrControlLabel); FFtSamplesLbl.Caption := 'Samples:'; FFtSamplesLbl.AutoSize := False;
  FFtSamplesSpin := TSpinEdit.Create(FForm); FFtSamplesSpin.Parent := FFrametimeAdvSec; FFtSamplesSpin.MinValue := 20; FFtSamplesSpin.MaxValue := 200; FFtSamplesSpin.Value := 200; FFtSamplesSpin.ShowHint := True; FFtSamplesSpin.Hint := 'Visible frametime samples (20..200, frametime_samples)'; FFtSamplesSpin.OnChange := @FrametimeAdvControlChange;

  FFtLineWidthLbl := TLabel.Create(FForm); FFtLineWidthLbl.Parent := FFrametimeAdvSec; StyleLabel(FFtLineWidthLbl, lrControlLabel); FFtLineWidthLbl.Caption := 'Line px:'; FFtLineWidthLbl.AutoSize := False;
  FFtLineWidthSpin := TFloatSpinEdit.Create(FForm); FFtLineWidthSpin.Parent := FFrametimeAdvSec; FFtLineWidthSpin.MinValue := 0.5; FFtLineWidthSpin.MaxValue := 6.0; FFtLineWidthSpin.Increment := 0.1; FFtLineWidthSpin.DecimalPlaces := 1; FFtLineWidthSpin.Value := 1.5; FFtLineWidthSpin.ShowHint := True; FFtLineWidthSpin.Hint := 'Frametime curve line width (frametime_line_width)'; FFtLineWidthSpin.OnChange := @FrametimeAdvControlChange;

  FFtBgAlphaLbl := TLabel.Create(FForm); FFtBgAlphaLbl.Parent := FFrametimeAdvSec; StyleLabel(FFtBgAlphaLbl, lrControlLabel); FFtBgAlphaLbl.Caption := 'Bg %:'; FFtBgAlphaLbl.AutoSize := False;
  FFtBgAlphaSpin := TSpinEdit.Create(FForm); FFtBgAlphaSpin.Parent := FFrametimeAdvSec; FFtBgAlphaSpin.MinValue := -1; FFtBgAlphaSpin.MaxValue := 100; FFtBgAlphaSpin.Value := -1; FFtBgAlphaSpin.ShowHint := True; FFtBgAlphaSpin.Hint := 'Frametime graph background % (-1 = Inherit HUD bg, frametime_bg_alpha)'; FFtBgAlphaSpin.OnChange := @FrametimeAdvControlChange;

  FFtAxisCheck := TCheckBox.Create(FForm);
  FFtAxisCheck.Parent := FFrametimeAdvSec;
  FFtAxisCheck.Tag := 99;
  FFtAxisCheck.Caption := 'Show Axis';
  FFtAxisCheck.Hint := 'Show frametime min/max/avg axis labels (frametime_axis)';
  FFtAxisCheck.ShowHint := True;
  FFtAxisToggle := PlacePerfToggle(FFtAxisCheck, FFrametimeAdvSec);
  FFtAxisToggle.OnChange := @FrametimeAdvControlChange;

  FFtScaleMinLbl := TLabel.Create(FForm); FFtScaleMinLbl.Parent := FFrametimeAdvSec; StyleLabel(FFtScaleMinLbl, lrControlLabel); FFtScaleMinLbl.Caption := 'Min ms:'; FFtScaleMinLbl.AutoSize := False;
  FFtScaleMinSpin := TFloatSpinEdit.Create(FForm); FFtScaleMinSpin.Parent := FFrametimeAdvSec; FFtScaleMinSpin.MinValue := -1.0; FFtScaleMinSpin.MaxValue := 1000.0; FFtScaleMinSpin.Increment := 1.0; FFtScaleMinSpin.DecimalPlaces := 1; FFtScaleMinSpin.Value := -1.0; FFtScaleMinSpin.ShowHint := True; FFtScaleMinSpin.Hint := 'Frametime scale minimum ms (-1 = Auto, frametime_scale_min)'; FFtScaleMinSpin.OnChange := @FrametimeAdvControlChange;

  FFtScaleMaxLbl := TLabel.Create(FForm); FFtScaleMaxLbl.Parent := FFrametimeAdvSec; StyleLabel(FFtScaleMaxLbl, lrControlLabel); FFtScaleMaxLbl.Caption := 'Max ms:'; FFtScaleMaxLbl.AutoSize := False;
  FFtScaleMaxSpin := TFloatSpinEdit.Create(FForm); FFtScaleMaxSpin.Parent := FFrametimeAdvSec; FFtScaleMaxSpin.MinValue := -1.0; FFtScaleMaxSpin.MaxValue := 1000.0; FFtScaleMaxSpin.Increment := 1.0; FFtScaleMaxSpin.DecimalPlaces := 1; FFtScaleMaxSpin.Value := -1.0; FFtScaleMaxSpin.ShowHint := True; FFtScaleMaxSpin.Hint := 'Frametime scale maximum ms (-1 = Auto, frametime_scale_max)'; FFtScaleMaxSpin.OnChange := @FrametimeAdvControlChange;

  // ── Card 3 right: Statistics & Session Control ─────────────────────────
  FResetStatsLbl := TLabel.Create(FForm); FResetStatsLbl.Parent := FStatsCtrlSec; StyleLabel(FResetStatsLbl, lrControlLabel); FResetStatsLbl.Caption := 'Reset All:'; FResetStatsLbl.AutoSize := False;
  FResetStatsEdit := TEdit.Create(FForm); FResetStatsEdit.Parent := FStatsCtrlSec; FResetStatsEdit.TextHint := 'Control_L+Shift_L+F12'; FResetStatsEdit.Hint := 'Unified hotkey to reset sensor + FPS + frametime stats (reset_stats)'; FResetStatsEdit.ShowHint := True; FResetStatsEdit.OnChange := @StatsCtrlChange;
  FResetStatsCaptureBtn := TBitBtn.Create(FForm); FResetStatsCaptureBtn.Parent := FStatsCtrlSec; FResetStatsCaptureBtn.Tag := 10; FResetStatsCaptureBtn.OnClick := @FForm.CaptureBtnClick; FResetStatsCaptureBtn.Cursor := crHandPoint; FResetStatsCaptureBtn.Caption := '⌨ Default'; FResetStatsCaptureBtn.Hint := 'Capture unified stats reset hotkey (reset_stats)'; FResetStatsCaptureBtn.ShowHint := True;
  StyleBitBtnTheme(FResetStatsCaptureBtn, TextColor, CARD_BG);

  FToggleStatsPauseLbl := TLabel.Create(FForm); FToggleStatsPauseLbl.Parent := FStatsCtrlSec; StyleLabel(FToggleStatsPauseLbl, lrControlLabel); FToggleStatsPauseLbl.Caption := 'Pause Key:'; FToggleStatsPauseLbl.AutoSize := False;
  FToggleStatsPauseEdit := TEdit.Create(FForm); FToggleStatsPauseEdit.Parent := FStatsCtrlSec; FToggleStatsPauseEdit.TextHint := 'Shift_R+F7'; FToggleStatsPauseEdit.Hint := 'Hotkey to pause/resume Min/Max/Avg collection (toggle_stats_pause)'; FToggleStatsPauseEdit.ShowHint := True; FToggleStatsPauseEdit.OnChange := @StatsCtrlChange;
  FToggleStatsPauseCaptureBtn := TBitBtn.Create(FForm); FToggleStatsPauseCaptureBtn.Parent := FStatsCtrlSec; FToggleStatsPauseCaptureBtn.Tag := 11; FToggleStatsPauseCaptureBtn.OnClick := @FForm.CaptureBtnClick; FToggleStatsPauseCaptureBtn.Cursor := crHandPoint; FToggleStatsPauseCaptureBtn.Caption := '⌨ None'; FToggleStatsPauseCaptureBtn.Hint := 'Capture stats pause/resume hotkey'; FToggleStatsPauseCaptureBtn.ShowHint := True;
  StyleBitBtnTheme(FToggleStatsPauseCaptureBtn, TextColor, CARD_BG);

  FStatsPausedCheck := TCheckBox.Create(FForm);
  FStatsPausedCheck.Parent := FStatsCtrlSec;
  FStatsPausedCheck.Tag := 99;
  FStatsPausedCheck.Caption := 'Start with stats paused';
  FStatsPausedCheck.Hint := 'Start session with Min/Max/Avg stats collection paused (stats_paused)';
  FStatsPausedCheck.ShowHint := True;
  FStatsPausedToggle := PlacePerfToggle(FStatsPausedCheck, FStatsCtrlSec);
  FStatsPausedToggle.OnChange := @StatsCtrlChange;

  FResetNotifCheck := TCheckBox.Create(FForm);
  FResetNotifCheck.Parent := FStatsCtrlSec;
  FResetNotifCheck.Tag := 99;
  FResetNotifCheck.Caption := 'Show reset notification';
  FResetNotifCheck.Hint := 'Show on-screen toast notification when resetting statistics (reset_notification)';
  FResetNotifCheck.ShowHint := True;
  FResetNotifToggle := PlacePerfToggle(FResetNotifCheck, FStatsCtrlSec);
  FResetNotifToggle.OnChange := @StatsCtrlChange;

  // Free all Information grid controls from anchor chains — Reflow will center them
  frametimegraphColorButton.AnchorSideLeft.Control := nil; frametimegraphColorButton.AnchorSideTop.Control := nil; frametimegraphColorButton.AnchorSideRight.Control := nil; frametimegraphColorButton.AnchorSideBottom.Control := nil; frametimegraphColorButton.Anchors := [akLeft, akTop];
  frametimetypeBitBtn.AnchorSideLeft.Control    := nil; frametimetypeBitBtn.AnchorSideTop.Control    := nil; frametimetypeBitBtn.AnchorSideRight.Control    := nil; frametimetypeBitBtn.AnchorSideBottom.Control    := nil; frametimetypeBitBtn.Anchors    := [akLeft, akTop];
  fpsavgBitBtn.AnchorSideLeft.Control           := nil; fpsavgBitBtn.AnchorSideTop.Control           := nil; fpsavgBitBtn.AnchorSideRight.Control           := nil; fpsavgBitBtn.AnchorSideBottom.Control           := nil; fpsavgBitBtn.Anchors           := [akLeft, akTop];

  frametimedetailedCheckBox.Enabled := frametimegraphCheckBox.Checked;
  FframetimedetailedToggle.Enabled  := frametimegraphCheckBox.Checked;
  frametimegraphCheckBox.OnChange   := @FrametimegraphCheckBoxChange;

  // Reparent Filters controls to FPerfFiltersSec and clear LCL anchors
  filterRadioGroup.Parent   := FPerfFiltersSec;
  afLabel.Parent            := FPerfFiltersSec;
  afTrackBar.Parent         := FPerfFiltersSec;
  afvalueLabel.Parent       := FPerfFiltersSec;
  mipmapLabel.Parent        := FPerfFiltersSec;
  mipmapTrackBar.Parent     := FPerfFiltersSec;
  mipmapvalueLabel.Parent   := FPerfFiltersSec;

  filterRadioGroup.AnchorSideLeft.Control := nil; filterRadioGroup.AnchorSideTop.Control := nil; filterRadioGroup.AnchorSideRight.Control := nil; filterRadioGroup.AnchorSideBottom.Control := nil; filterRadioGroup.Anchors := [akLeft, akTop];
  afLabel.AnchorSideLeft.Control := nil; afLabel.AnchorSideTop.Control := nil; afLabel.AnchorSideRight.Control := nil; afLabel.AnchorSideBottom.Control := nil; afLabel.Anchors := [akLeft, akTop];
  afTrackBar.AnchorSideLeft.Control := nil; afTrackBar.AnchorSideTop.Control := nil; afTrackBar.AnchorSideRight.Control := nil; afTrackBar.AnchorSideBottom.Control := nil; afTrackBar.Anchors := [akLeft, akTop];
  afvalueLabel.AnchorSideLeft.Control := nil; afvalueLabel.AnchorSideTop.Control := nil; afvalueLabel.AnchorSideRight.Control := nil; afvalueLabel.AnchorSideBottom.Control := nil; afvalueLabel.Anchors := [akLeft, akTop];
  mipmapLabel.AnchorSideLeft.Control := nil; mipmapLabel.AnchorSideTop.Control := nil; mipmapLabel.AnchorSideRight.Control := nil; mipmapLabel.AnchorSideBottom.Control := nil; mipmapLabel.Anchors := [akLeft, akTop];
  mipmapTrackBar.AnchorSideLeft.Control := nil; mipmapTrackBar.AnchorSideTop.Control := nil; mipmapTrackBar.AnchorSideRight.Control := nil; mipmapTrackBar.AnchorSideBottom.Control := nil; mipmapTrackBar.Anchors := [akLeft, akTop];
  mipmapvalueLabel.AnchorSideLeft.Control := nil; mipmapvalueLabel.AnchorSideTop.Control := nil; mipmapvalueLabel.AnchorSideRight.Control := nil; mipmapvalueLabel.AnchorSideBottom.Control := nil; mipmapvalueLabel.Anchors := [akLeft, akTop];

  afTrackBar.Orientation := trHorizontal;
  afTrackBar.Reversed    := False;
  afTrackBar.TickStyle   := tsNone;
  afTrackBar.Height      := 24;
  mipmapTrackBar.Orientation := trHorizontal;
  mipmapTrackBar.Reversed    := False;
  mipmapTrackBar.TickStyle   := tsNone;
  mipmapTrackBar.Height      := 24;
  afvalueLabel.Font.Color := CLR_TEXT_ACCENT;
  afvalueLabel.Font.Style := [fsBold];
  afvalueLabel.Transparent := True;
  mipmapvalueLabel.Font.Color := CLR_TEXT_ACCENT;
  mipmapvalueLabel.Font.Style := [fsBold];
  mipmapvalueLabel.Transparent := True;

  filterRadioGroup.Font.Color := TextColor;
  if CurrentTheme = tmLight then
    SS := 'QGroupBox { border: none; } QRadioButton { color: rgb(0,0,0); background-color: transparent; }'
  else
    SS := 'QGroupBox { border: none; } QRadioButton { color: rgb(255,255,255); background-color: transparent; }';
  QWidget_setStyleSheet(TQtWidget(filterRadioGroup.Handle).Widget, @SS);
  filterRadioGroup.OnClick := @FForm.filterRadioGroupClick;
  filterRadioGroup.OnSelectionChanged := @FForm.filterRadioGroupClick;

  // VSYNC card — Vulkan in top half, OpenGL in bottom half
  MakeVsyncRow(0, 4, 44, vulkanImage, vsyncComboBox);
  MakeVsyncRow(1, 50, 44, openglImage, glvsyncComboBox);

  // FPS Limit — single comma-separated input field
  BuildFpsLimitEdit;

  // FPS color gradient controls belong to the Rate Control section
  fpscolorCheckBox.Parent      := FPerfLimitSec;
  fpscolor1ColorButton.Parent  := FPerfLimitSec;
  fpscolor2ColorButton.Parent  := FPerfLimitSec;
  fpscolor3ColorButton.Parent  := FPerfLimitSec;
  fpscolor2spinedit.Parent     := FPerfLimitSec;
  fpscolor3spinedit.Parent     := FPerfLimitSec;
  FfpscolorToggle := PlacePerfToggle(fpscolorCheckBox, FPerfLimitSec);

  FFpsPresetLbl := TLabel.Create(FForm);
  FFpsPresetLbl.Parent := FPerfLimitSec;
  StyleLabel(FFpsPresetLbl, lrControlLabel);
  FFpsPresetLbl.Caption := 'Presets:';
  FFpsPresetLbl.Font.Size := 8;
  FFpsPresetLbl.Visible := False;

  // Quick FPS preset chips (60 / 120 / 144 / Off)
  PresetCaptions[0] := '60';  PresetValues[0] := 60;
  PresetCaptions[1] := '120'; PresetValues[1] := 120;
  PresetCaptions[2] := '144'; PresetValues[2] := 144;
  PresetCaptions[3] := 'Off'; PresetValues[3] := 0;
  for i := 0 to 3 do
  begin
    FFpsPresetChips[i] := TBitBtn.Create(FForm);
    FFpsPresetChips[i].Parent   := FPerfLimitSec;
    FFpsPresetChips[i].Caption  := PresetCaptions[i];
    FFpsPresetChips[i].Tag      := PresetValues[i];
    FFpsPresetChips[i].OnClick  := @FForm.FpsPresetChipClick;
    FFpsPresetChips[i].Cursor   := crHandPoint;
    FFpsPresetChips[i].ShowHint := False;
    FFpsPresetChips[i].Hint     := IntToStr(PresetValues[i]);
    FFpsPresetChips[i].Font.Size := 8;
    StyleBitBtnTheme(FFpsPresetChips[i], TextColor, CARD_BG);
    FFpsPresetChips[i].Visible := False;
  end;

  // vkNemu is now a dedicated sub-card with full breathing room
  FVkNemuDivider := TPanel.Create(FForm);
  FVkNemuDivider.Parent := FVkNemuSec;
  FVkNemuDivider.BevelOuter := bvNone;
  FVkNemuDivider.Caption := '';
  FVkNemuDivider.Color := IfThen(CurrentTheme = tmLight, $00D0D5E0, $003C3026);
  FVkNemuDivider.Height := 1;
  FVkNemuDivider.Visible := False;

  FVkNemuSectionLbl := TLabel.Create(FForm);
  FVkNemuSectionLbl.Parent := FVkNemuSec;
  StyleLabel(FVkNemuSectionLbl, lrSectionTitle);
  FVkNemuSectionLbl.Caption := '🌙 Idle Limiter (vkNemu)';
  FVkNemuSectionLbl.AutoSize := False;

  FVkNemuFlowCard := TPanel.Create(FForm);
  FVkNemuFlowCard.Parent := FVkNemuSec;
  FVkNemuFlowCard.BevelOuter := bvNone;
  FVkNemuFlowCard.OnPaint := @VkNemuFlowCardPaint;
  FVkNemuFlowCard.ParentColor := False;
  FVkNemuFlowCard.DoubleBuffered := True;

  FVkNemuCheckBox := TCheckBox.Create(FForm);
  FVkNemuCheckBox.Parent := FVkNemuSec;
  FVkNemuCheckBox.Caption := '';
  FVkNemuCheckBox.Visible := False;
  FVkNemuToggle := PlacePerfToggle(FVkNemuCheckBox, FVkNemuSec);
  FVkNemuToggle.OnClick := @FForm.VkNemuToggleChange;
  FVkNemuToggle.Visible := False;

  FVkNemuToggleBtn := TSpeedButton.Create(FForm);
  FVkNemuToggleBtn.Parent := FVkNemuSec;
  FVkNemuToggleBtn.Flat := True;
  FVkNemuToggleBtn.Images := FForm.globalbuttonImageList;
  FVkNemuToggleBtn.ImageIndex := 0;
  FVkNemuToggleBtn.Cursor := crHandPoint;
  FVkNemuToggleBtn.OnClick := @FForm.VkNemuToggleClick;

  FVkNemuIdleFpsLbl := TLabel.Create(FForm);
  FVkNemuIdleFpsLbl.Parent := FVkNemuSec;
  StyleLabel(FVkNemuIdleFpsLbl, lrControlLabel);
  FVkNemuIdleFpsLbl.Caption := 'Idle FPS';
  FVkNemuIdleFpsLbl.AutoSize := False;

  FVkNemuIdleFpsSpin := TSpinEdit.Create(FForm);
  FVkNemuIdleFpsSpin.Parent := FVkNemuSec;
  FVkNemuIdleFpsSpin.AutoSize := False;
  FVkNemuIdleFpsSpin.MinValue := 10;
  FVkNemuIdleFpsSpin.MaxValue := 360;
  FVkNemuIdleFpsSpin.Value := 30;
  FVkNemuIdleFpsSpin.OnChange := @FForm.VkNemuControlChange;

  FVkNemuTimeoutLbl := TLabel.Create(FForm);
  FVkNemuTimeoutLbl.Parent := FVkNemuSec;
  StyleLabel(FVkNemuTimeoutLbl, lrControlLabel);
  FVkNemuTimeoutLbl.Caption := 'Timeout (seconds)';
  FVkNemuTimeoutLbl.AutoSize := False;

  FVkNemuTimeoutSpin := TSpinEdit.Create(FForm);
  FVkNemuTimeoutSpin.Parent := FVkNemuSec;
  FVkNemuTimeoutSpin.AutoSize := False;
  FVkNemuTimeoutSpin.MinValue := 1;
  FVkNemuTimeoutSpin.MaxValue := 60;
  FVkNemuTimeoutSpin.Value := 2;
  FVkNemuTimeoutSpin.OnChange := @FForm.VkNemuControlChange;

  FVkNemuInputLbl := TLabel.Create(FForm);
  FVkNemuInputLbl.Parent := FVkNemuSec;
  StyleLabel(FVkNemuInputLbl, lrControlLabel);
  FVkNemuInputLbl.Caption := 'Wake Input Trigger';
  FVkNemuInputLbl.AutoSize := False;

  FVkNemuInputCombo := TComboBox.Create(FForm);
  FVkNemuInputCombo.Parent := FVkNemuSec;
  FVkNemuInputCombo.Style := csDropDownList;
  FVkNemuInputCombo.Constraints.MinHeight := 28;
  FVkNemuInputCombo.Items.Add('all');
  FVkNemuInputCombo.Items.Add('keyboard');
  FVkNemuInputCombo.Items.Add('gamepad');
  FVkNemuInputCombo.Items.Add('none');
  FVkNemuInputCombo.ItemIndex := 0;
  FVkNemuInputCombo.OnChange := @FForm.VkNemuControlChange;

  FVkNemuUnfocusedCheckBox := TCheckBox.Create(FForm);
  FVkNemuUnfocusedCheckBox.Parent := FVkNemuSec;
  FVkNemuUnfocusedCheckBox.Caption := 'Cap on window unfocus (Alt+Tab)';
  FVkNemuUnfocusedCheckBox.Visible := False;
  FVkNemuUnfocusedToggle := PlacePerfToggle(FVkNemuUnfocusedCheckBox, FVkNemuSec);
  FVkNemuUnfocusedToggle.OnClick := @FForm.VkNemuControlChange;

  FVkNemuDelayLbl := TLabel.Create(FForm);
  FVkNemuDelayLbl.Parent := FVkNemuSec;
  StyleLabel(FVkNemuDelayLbl, lrControlLabel);
  FVkNemuDelayLbl.Caption := 'Resume Delay (seconds)';
  FVkNemuDelayLbl.AutoSize := False;

  FVkNemuDelaySpin := TSpinEdit.Create(FForm);
  FVkNemuDelaySpin.Parent := FVkNemuSec;
  FVkNemuDelaySpin.AutoSize := False;
  FVkNemuDelaySpin.MinValue := 0;
  FVkNemuDelaySpin.MaxValue := 60;
  FVkNemuDelaySpin.Value := 0;
  FVkNemuDelaySpin.OnChange := @FForm.VkNemuControlChange;

  FForm.UpdateVkNemuFlowDiagram;
  FVkNemuIdleFpsSpin.Enabled := False;
  FVkNemuTimeoutSpin.Enabled := False;
  FVkNemuInputCombo.Enabled := False;
  FVkNemuDelaySpin.Enabled := False;
  FVkNemuUnfocusedToggle.Enabled := False;
  FVkNemuIdleFpsLbl.Enabled := False;
  FVkNemuTimeoutLbl.Enabled := False;
  FVkNemuInputLbl.Enabled := False;
  FVkNemuDelayLbl.Enabled := False;
  FVkNemuIdleFpsLbl.Font.Color := IfThen(CurrentTheme = tmLight, $00A0A0A0, RGBToColor(100, 110, 130));
  FVkNemuTimeoutLbl.Font.Color := IfThen(CurrentTheme = tmLight, $00A0A0A0, RGBToColor(100, 110, 130));
  FVkNemuInputLbl.Font.Color := IfThen(CurrentTheme = tmLight, $00A0A0A0, RGBToColor(100, 110, 130));
  FVkNemuDelayLbl.Font.Color := IfThen(CurrentTheme = tmLight, $00A0A0A0, RGBToColor(100, 110, 130));
  if Assigned(FVkNemuToggleBtn) then
    FVkNemuToggleBtn.ImageIndex := 0;
  end;
end;

procedure TMangoHudUiHelper.PerfScrollBoxResize(Sender: TObject);
begin
  if Assigned(FForm.FPerfScrollBox) then
    ReflowPerformanceTab(FForm.FPerfScrollBox.ClientWidth, FForm.FPerfScrollBox.ClientHeight);
end;

procedure TMangoHudUiHelper.ReflowPerformanceTab(AContentW, AContentH: Integer);
const
  MARGIN     = 4;
  GAP        = 8;
  GB_OFF     = 24;
  IMARGIN    = 6;
  IGAP       = 8;
  CARD0_H    = 185;
  CARD1_H    = 236;
  CARD2_H    = 250;
  CARD3_H    = 188;
var
  CardW, SecW, ContW, ContH, i, TotalH: Integer;
  Col1X, Col2X, Col1Left, Col2Left, ColGap, Col3W: Integer;
  ColorStart, ColW: Integer;
  PillW: Integer;
  LimitW, MethodW, ToggleW, RowGap, TotalRowW, RowStart: Integer;
  Row1LblTop, Row1CtrlTop, Row1CtrlH: Integer;
  FilterSecH: Integer;
  FilterGroupW, FilterLeft, FilterValW, FilterGapW, FilterTrackW: Integer;
  ControlH, LabelW, CtrlW, StepX: Integer;
  NemuCtrlH: Integer;
begin
  with FForm do
  begin
  if Assigned(FPerfScrollBox) and (FPerfScrollBox.ClientWidth > 100) then
    AContentW := FPerfScrollBox.ClientWidth;
  CardW := AContentW - 2 * MARGIN;
  if CardW < 100 then Exit;

  if Assigned(FPerfScrollBox) then
    FPerfScrollBox.HorzScrollBar.Range := 0;

  TotalH := MARGIN + CARD0_H + GAP + CARD1_H + GAP + CARD2_H + GAP + CARD3_H + MARGIN + 40;
  if AContentH > TotalH then
    TotalH := AContentH;
  if Assigned(FPerfBgPanel) then
    FPerfBgPanel.SetBounds(0, 0, CardW + MARGIN * 2, TotalH);
  if Assigned(FPerfScrollBox) then
  begin
    FPerfScrollBox.VertScrollBar.Range   := TotalH;
    FPerfScrollBox.VertScrollBar.Visible := True;
  end;

  if Assigned(FPerfCards[0]) then
  begin
    FPerfCards[0].SetBounds(MARGIN, MARGIN, CardW, CARD0_H);
    FPerfCards[1].SetBounds(MARGIN, MARGIN + CARD0_H + GAP, CardW, CARD1_H);
    FPerfCards[2].SetBounds(MARGIN, MARGIN + CARD0_H + GAP + CARD1_H + GAP, CardW, CARD2_H);
    if Assigned(FPerfCards[3]) then
      FPerfCards[3].SetBounds(MARGIN, MARGIN + CARD0_H + GAP + CARD1_H + GAP + CARD2_H + GAP, CardW, CARD3_H);

    SecW := (CardW - 2 * IMARGIN - IGAP) div 2;

    // Position sub-section panels for the four cards
    if Assigned(FPerfLimitSec) then
      FPerfLimitSec.SetBounds(IMARGIN, GB_OFF, SecW, CARD0_H - GB_OFF - IMARGIN);
    if Assigned(FPerfVsyncSec) then
      FPerfVsyncSec.SetBounds(IMARGIN + SecW + IGAP, GB_OFF, SecW, CARD0_H - GB_OFF - IMARGIN);

    if Assigned(FPerfInfoSec) then
      FPerfInfoSec.SetBounds(IMARGIN, GB_OFF, SecW, CARD1_H - GB_OFF - IMARGIN);
    if Assigned(FPerfFrametimeSec) then
      FPerfFrametimeSec.SetBounds(IMARGIN + SecW + IGAP, GB_OFF, SecW, CARD1_H - GB_OFF - IMARGIN);

    if Assigned(FVkNemuSec) then
      FVkNemuSec.SetBounds(IMARGIN, GB_OFF, SecW, CARD2_H - GB_OFF - IMARGIN);

    if Assigned(FFrametimeAdvSec) then
      FFrametimeAdvSec.SetBounds(IMARGIN, GB_OFF, SecW, CARD3_H - GB_OFF - IMARGIN);
    if Assigned(FStatsCtrlSec) then
      FStatsCtrlSec.SetBounds(IMARGIN + SecW + IGAP, GB_OFF, SecW, CARD3_H - GB_OFF - IMARGIN);

    // Reposition Filter controls within FPerfFiltersSec
    if Assigned(FPerfFiltersSec) then
    begin
      FilterSecH := CARD2_H - GB_OFF - IMARGIN;
      FPerfFiltersSec.SetBounds(IMARGIN + SecW + IGAP, GB_OFF, SecW, FilterSecH);

      filterRadioGroup.Left   := (FPerfFiltersSec.ClientWidth - filterRadioGroup.Width) div 2;
      filterRadioGroup.Top    := 10;
      filterRadioGroup.Height := 36;

      FilterValW   := 35;
      FilterGapW   := 8;
      FilterGroupW := Min(460, FPerfFiltersSec.ClientWidth - 40);
      if FilterGroupW < 260 then FilterGroupW := 260;
      FilterLeft   := (FPerfFiltersSec.ClientWidth - FilterGroupW) div 2;
      FilterTrackW := FilterGroupW - FilterGapW - FilterValW;
      if FilterTrackW < 80 then FilterTrackW := 80;

      afLabel.Left          := FilterLeft;
      afLabel.Top           := 50;
      afTrackBar.Left       := FilterLeft;
      afTrackBar.Top        := 68;
      afTrackBar.Width      := FilterTrackW;
      afTrackBar.Height     := 24;

      afvalueLabel.Left     := afTrackBar.Left + afTrackBar.Width + FilterGapW;
      afvalueLabel.Top      := 68;

      mipmapLabel.Left      := FilterLeft;
      mipmapLabel.Top       := 98;
      mipmapTrackBar.Left   := FilterLeft;
      mipmapTrackBar.Top    := 116;
      mipmapTrackBar.Width  := FilterTrackW;
      mipmapTrackBar.Height := 24;

      mipmapvalueLabel.Left := mipmapTrackBar.Left + mipmapTrackBar.Width + FilterGapW;
      mipmapvalueLabel.Top  := 116;
    end;

    // Position section title labels
    for i := 0 to 3 do
    begin
      if Assigned(FPerfLeftLbl[i]) then
        FPerfLeftLbl[i].Left := IMARGIN + 12;
      if Assigned(FPerfRightLbl[i]) then
        FPerfRightLbl[i].Left := IMARGIN + SecW + IGAP + 12;
    end;

    // Frame Rate section — 6 clean rows inside 206px inner height
    if Assigned(FPerfInfoSec) then
    begin
      // Row 1 (Y=10): Show FPS + FPS Display Mode dropdown
      if Assigned(FfpsToggle) then begin FfpsToggle.Left := 14; FfpsToggle.Top := 10; end;
      if Assigned(FFpsDisplayModeLbl) then
        FFpsDisplayModeLbl.SetBounds(Max(140, FPerfInfoSec.ClientWidth - 180), 12, 68, 18);
      if Assigned(FFpsDisplayModeCombo) then
        FFpsDisplayModeCombo.SetBounds(FPerfInfoSec.ClientWidth - 108, 8, 94, 24);

      // Row 2 (Y=40): FPS Average + 1% low / 0.1% low pill right-aligned
      if Assigned(FfpsavgToggle) then begin FfpsavgToggle.Left := 14; FfpsavgToggle.Top := 40; end;
      PillW := Max(128, fpsavgBitBtn.Width);
      fpsavgBitBtn.SetBounds(FPerfInfoSec.ClientWidth - PillW - 14, 38, PillW, 22);

      // Row 3 & Row 4 (Y=68, Y=92): 8 granular fps_metrics checkboxes
      StepX := Max(68, (FPerfInfoSec.ClientWidth - 28) div 4);
      for i := 0 to 3 do
        if Assigned(FFpsMetricChecks[i]) then
          FFpsMetricChecks[i].SetBounds(14 + i * StepX, 68, StepX - 4, 20);
      for i := 4 to 7 do
        if Assigned(FFpsMetricChecks[i]) then
          FFpsMetricChecks[i].SetBounds(14 + (i - 4) * StepX, 92, StepX - 4, 20);

      // Row 5 (Y=122): Show FPS Limit | Count frames side by side
      if Assigned(FshowfpslimToggle) then begin FshowfpslimToggle.Left := 14; FshowfpslimToggle.Top := 122; end;
      if Assigned(FframecountToggle) then begin FframecountToggle.Left := FPerfInfoSec.ClientWidth div 2; FframecountToggle.Top := 122; end;

      // Row 6 (Y=154): FPS/frametime reset hotkey
      if Assigned(FResetFpsLbl) then
        FResetFpsLbl.SetBounds(14, 158, 72, 18);
      if Assigned(FResetFpsEdit) then
        FResetFpsEdit.SetBounds(90, 154, Max(80, FPerfInfoSec.ClientWidth - 216), 26);
      if Assigned(FResetFpsCaptureBtn) then
        FResetFpsCaptureBtn.SetBounds(FPerfInfoSec.ClientWidth - 120, 154, 106, 26);
    end;

    // Card 3 Left: Frametime Graph Settings
    if Assigned(FFrametimeAdvSec) then
    begin
      Col3W := Max(115, (FFrametimeAdvSec.ClientWidth - 28) div 3);
      if Assigned(FFtWidthLbl) then FFtWidthLbl.SetBounds(14 + 0 * Col3W, 14, 52, 18);
      if Assigned(FFtWidthSpin) then FFtWidthSpin.SetBounds(14 + 0 * Col3W + 54, 10, Col3W - 60, 24);
      if Assigned(FFtHeightLbl) then FFtHeightLbl.SetBounds(14 + 1 * Col3W, 14, 52, 18);
      if Assigned(FFtHeightSpin) then FFtHeightSpin.SetBounds(14 + 1 * Col3W + 54, 10, Col3W - 60, 24);
      if Assigned(FFtSamplesLbl) then FFtSamplesLbl.SetBounds(14 + 2 * Col3W, 14, 56, 18);
      if Assigned(FFtSamplesSpin) then FFtSamplesSpin.SetBounds(14 + 2 * Col3W + 58, 10, Col3W - 64, 24);

      if Assigned(FFtLineWidthLbl) then FFtLineWidthLbl.SetBounds(14 + 0 * Col3W, 50, 52, 18);
      if Assigned(FFtLineWidthSpin) then FFtLineWidthSpin.SetBounds(14 + 0 * Col3W + 54, 46, Col3W - 60, 24);
      if Assigned(FFtBgAlphaLbl) then FFtBgAlphaLbl.SetBounds(14 + 1 * Col3W, 50, 52, 18);
      if Assigned(FFtBgAlphaSpin) then FFtBgAlphaSpin.SetBounds(14 + 1 * Col3W + 54, 46, Col3W - 60, 24);
      if Assigned(FFtAxisToggle) then
      begin
        FFtAxisToggle.Left := 14 + 2 * Col3W;
        FFtAxisToggle.Top := 48;
      end;

      if Assigned(FFtScaleMinLbl) then FFtScaleMinLbl.SetBounds(14 + 0 * Col3W, 86, 52, 18);
      if Assigned(FFtScaleMinSpin) then FFtScaleMinSpin.SetBounds(14 + 0 * Col3W + 54, 82, Col3W - 60, 24);
      if Assigned(FFtScaleMaxLbl) then FFtScaleMaxLbl.SetBounds(14 + 1 * Col3W, 86, 52, 18);
      if Assigned(FFtScaleMaxSpin) then FFtScaleMaxSpin.SetBounds(14 + 1 * Col3W + 54, 82, Col3W - 60, 24);
    end;

    // Card 3 Right: Statistics & Session Control
    if Assigned(FStatsCtrlSec) then
    begin
      if Assigned(FResetStatsLbl) then FResetStatsLbl.SetBounds(14, 14, 72, 18);
      if Assigned(FResetStatsEdit) then FResetStatsEdit.SetBounds(90, 10, Max(80, FStatsCtrlSec.ClientWidth - 220), 26);
      if Assigned(FResetStatsCaptureBtn) then FResetStatsCaptureBtn.SetBounds(FStatsCtrlSec.ClientWidth - 122, 10, 108, 26);

      if Assigned(FToggleStatsPauseLbl) then FToggleStatsPauseLbl.SetBounds(14, 50, 72, 18);
      if Assigned(FToggleStatsPauseEdit) then FToggleStatsPauseEdit.SetBounds(90, 46, Max(80, FStatsCtrlSec.ClientWidth - 220), 26);
      if Assigned(FToggleStatsPauseCaptureBtn) then FToggleStatsPauseCaptureBtn.SetBounds(FStatsCtrlSec.ClientWidth - 122, 46, 108, 26);

      if Assigned(FStatsPausedToggle) then begin FStatsPausedToggle.Left := 14; FStatsPausedToggle.Top := 84; end;
      if Assigned(FResetNotifToggle) then begin FResetNotifToggle.Left := 14; FResetNotifToggle.Top := 116; end;
    end;

    // Frame Timing section — 4 symmetrical rows
    if Assigned(FPerfFrametimeSec) then
    begin
      // Row 1 (Y=12): Frame Time + square swatch + Curve | Histogram pill right-aligned
      if Assigned(FframetimegraphToggle) then
      begin
        FframetimegraphToggle.Left  := 16;
        FframetimegraphToggle.Top   := 12;
        FframetimegraphToggle.Width := FframetimegraphToggle.GetOptimalWidth;
      end;
      frametimegraphColorButton.SetBounds(FframetimegraphToggle.Left + FframetimegraphToggle.Width + 10, 11, 22, 22);
      frametimegraphColorButton.ButtonColorSize := 22;
      PillW := Max(128, frametimetypeBitBtn.Width);
      frametimetypeBitBtn.SetBounds(FPerfFrametimeSec.ClientWidth - PillW - 16, 10, PillW, 24);

      // Row 2 (Y=44): Frame Time +
      if Assigned(FframetimedetailedToggle) then begin FframetimedetailedToggle.Left := 16; FframetimedetailedToggle.Top := 44; end;

      // Row 3 (Y=76): ftrace debug
      if Assigned(FftraceToggle) then begin FftraceToggle.Left := 16; FftraceToggle.Top := 76; end;

      // Row 4 (Y=108): Vulkan Pacing (VPS)
      if Assigned(FvpsToggle) then begin FvpsToggle.Left := 16; FvpsToggle.Top := 108; end;

      if Assigned(FframetimetypeLbl) then FframetimetypeLbl.Visible := False;
    end;

    // Center logo+combo block within each VSYNC row
    if Assigned(FPerfVsyncSec) then
    begin
      if Assigned(FVsyncRows[0]) then
      begin
        FVsyncRows[0].Top    := 20;
        FVsyncRows[0].Height := 48;
        FVsyncRows[0].Width  := FPerfVsyncSec.ClientWidth - 16;
        vulkanImage.Top      := (FVsyncRows[0].Height - vulkanImage.Height) div 2;
        vsyncComboBox.Top    := (FVsyncRows[0].Height - vsyncComboBox.Height) div 2;
        vulkanImage.Left     := (FVsyncRows[0].Width - (vulkanImage.Width + 8 + vsyncComboBox.Width)) div 2;
        vsyncComboBox.Left   := vulkanImage.Left + vulkanImage.Width + 8;
      end;
      if Assigned(FVsyncRows[1]) then
      begin
        FVsyncRows[1].Top    := 80;
        FVsyncRows[1].Height := 48;
        FVsyncRows[1].Width  := FPerfVsyncSec.ClientWidth - 16;
        openglImage.Top      := (FVsyncRows[1].Height - openglImage.Height) div 2;
        glvsyncComboBox.Top  := (FVsyncRows[1].Height - glvsyncComboBox.Height) div 2;
        openglImage.Left     := (FVsyncRows[1].Width - (openglImage.Width + 8 + glvsyncComboBox.Width)) div 2;
        glvsyncComboBox.Left := openglImage.Left + openglImage.Width + 8;
      end;
    end;

    // Reposition controls in the MangoHud Limit sub-card
    if Assigned(FPerfLimitSec) then
    begin
      // Quick preset chips (60 / 120 / 144 / Off) — hidden along with presets label
      if Assigned(FFpsPresetLbl) then
        FFpsPresetLbl.Visible := False;
      for i := 0 to 3 do
        if Assigned(FFpsPresetChips[i]) then
          FFpsPresetChips[i].Visible := False;

      // Place the 3 controls in 3 homogeneous columns
      LimitW  := 105;
      MethodW := 105;
      ToggleW := 105;
      RowGap  := 8;
      TotalRowW := LimitW + RowGap + MethodW + RowGap + ToggleW;
      RowStart  := (FPerfLimitSec.ClientWidth - TotalRowW) div 2;
      if RowStart < 12 then RowStart := 12;
      Row1LblTop  := 22;
      Row1CtrlTop := 42;
      Row1CtrlH   := 32;
      if Assigned(fpslimmetComboBox) and (fpslimmetComboBox.Height > 24) then
        Row1CtrlH := fpslimmetComboBox.Height;

      // Column 1: FPS Limit
      if Assigned(FFpsLimitTitleLbl) then
      begin
        FFpsLimitTitleLbl.Caption := 'FPS Limit';
        FFpsLimitTitleLbl.SetBounds(RowStart, Row1LblTop, LimitW, 16);
        FFpsLimitTitleLbl.Alignment := taLeftJustify;
        FFpsLimitTitleLbl.Visible := True;
      end;
      if Assigned(FFpsLimitEdit) then
      begin
        FFpsLimitEdit.AutoSize := False;
        FFpsLimitEdit.Constraints.MinHeight := Row1CtrlH;
        FFpsLimitEdit.Constraints.MaxHeight := Row1CtrlH;
        FFpsLimitEdit.SetBounds(RowStart, Row1CtrlTop, LimitW, Row1CtrlH);
      end;

      // Column 2: Method
      methodLabel.SetBounds(RowStart + LimitW + RowGap, Row1LblTop, MethodW, 16);
      methodLabel.Alignment := taLeftJustify;
      fpslimmetComboBox.SetBounds(RowStart + LimitW + RowGap, Row1CtrlTop, MethodW, Row1CtrlH);

      // Column 3: Toggle key
      limtoggleLabel.SetBounds(RowStart + LimitW + RowGap + MethodW + RowGap, Row1LblTop, ToggleW, 16);
      limtoggleLabel.Alignment := taLeftJustify;
      if Assigned(FLimitCaptureBtn) then
        FLimitCaptureBtn.SetBounds(RowStart + LimitW + RowGap + MethodW + RowGap, Row1CtrlTop, ToggleW, Row1CtrlH);

      // Hide FFpsLimitHintLbl on the panel
      if Assigned(FFpsLimitHintLbl) then
        FFpsLimitHintLbl.Visible := False;

      // Change FPS colors toggle below Row 1
      if Assigned(FfpscolorToggle) then
      begin
        FfpscolorToggle.Left := (FPerfLimitSec.ClientWidth - FfpscolorToggle.Width) div 2;
        FfpscolorToggle.Top  := 88;
      end;

      // Color swatches & spin edits below toggle
      ColorStart := (FPerfLimitSec.ClientWidth - 250) div 2;
      if ColorStart < 12 then ColorStart := 12;
      fpscolor1ColorButton.SetBounds(ColorStart, 118, 34, 22);
      fpscolor2ColorButton.SetBounds(ColorStart + 48, 118, 34, 22);
      fpscolor2SpinEdit.SetBounds(ColorStart + 90, 116, 52, 24);
      fpscolor3ColorButton.SetBounds(ColorStart + 154, 118, 34, 22);
      fpscolor3SpinEdit.SetBounds(ColorStart + 196, 116, 52, 24);
    end;

    // Idle Limiter (vkNemu) section
    if Assigned(FVkNemuSec) then
    begin
      if Assigned(FVkNemuDivider) then
        FVkNemuDivider.Visible := False;
      if Assigned(FVkNemuToggleBtn) then
        FVkNemuToggleBtn.SetBounds(FVkNemuSec.ClientWidth - 44 - 14, 5, 44, 24);
      if Assigned(FVkNemuSectionLbl) then
      begin
        FVkNemuSectionLbl.Visible := True;
        FVkNemuSectionLbl.SetBounds(14, 8, FVkNemuSec.ClientWidth - 44 - 28, 18);
      end;

      if Assigned(FVkNemuFlowCard) then
        FVkNemuFlowCard.SetBounds(14, 28, FVkNemuSec.ClientWidth - 28, 44);

      ColW := (FVkNemuSec.ClientWidth - 28 - 14) div 2;
      Col1Left := 14;
      Col2Left := 14 + ColW + 14;

      NemuCtrlH := 32;
      if Assigned(FVkNemuInputCombo) and (FVkNemuInputCombo.Height > 24) then
        NemuCtrlH := FVkNemuInputCombo.Height;

      // Row 1: Idle FPS | Timeout
      if Assigned(FVkNemuIdleFpsLbl) then
      begin
        FVkNemuIdleFpsLbl.Caption := 'Idle FPS:';
        FVkNemuIdleFpsLbl.SetBounds(Col1Left, 78, ColW, 16);
      end;
      if Assigned(FVkNemuIdleFpsSpin) then
      begin
        FVkNemuIdleFpsSpin.AutoSize := False;
        FVkNemuIdleFpsSpin.Constraints.MinHeight := NemuCtrlH;
        FVkNemuIdleFpsSpin.Constraints.MaxHeight := NemuCtrlH;
        FVkNemuIdleFpsSpin.SetBounds(Col1Left, 96, ColW, NemuCtrlH);
      end;

      if Assigned(FVkNemuTimeoutLbl) then
      begin
        FVkNemuTimeoutLbl.Caption := 'Timeout (sec):';
        FVkNemuTimeoutLbl.SetBounds(Col2Left, 78, ColW, 16);
      end;
      if Assigned(FVkNemuTimeoutSpin) then
      begin
        FVkNemuTimeoutSpin.AutoSize := False;
        FVkNemuTimeoutSpin.Constraints.MinHeight := NemuCtrlH;
        FVkNemuTimeoutSpin.Constraints.MaxHeight := NemuCtrlH;
        FVkNemuTimeoutSpin.SetBounds(Col2Left, 96, ColW, NemuCtrlH);
      end;

      // Row 2: Wake | Delay
      if Assigned(FVkNemuInputLbl) then
      begin
        FVkNemuInputLbl.Caption := 'Wake:';
        FVkNemuInputLbl.SetBounds(Col1Left, 134, ColW, 16);
      end;
      if Assigned(FVkNemuInputCombo) then
      begin
        FVkNemuInputCombo.Constraints.MinHeight := NemuCtrlH;
        FVkNemuInputCombo.Constraints.MaxHeight := NemuCtrlH;
        FVkNemuInputCombo.SetBounds(Col1Left, 152, ColW, NemuCtrlH);
      end;

      if Assigned(FVkNemuDelayLbl) then
      begin
        FVkNemuDelayLbl.Caption := 'Delay (sec):';
        FVkNemuDelayLbl.SetBounds(Col2Left, 134, ColW, 16);
      end;
      if Assigned(FVkNemuDelaySpin) then
      begin
        FVkNemuDelaySpin.AutoSize := False;
        FVkNemuDelaySpin.Constraints.MinHeight := NemuCtrlH;
        FVkNemuDelaySpin.Constraints.MaxHeight := NemuCtrlH;
        FVkNemuDelaySpin.SetBounds(Col2Left, 152, ColW, NemuCtrlH);
      end;

      // Row 3: Cap on window unfocus
      if Assigned(FVkNemuUnfocusedToggle) then
      begin
        FVkNemuUnfocusedToggle.Left   := 14;
        FVkNemuUnfocusedToggle.Top    := 192;
        FVkNemuUnfocusedToggle.Width  := FVkNemuUnfocusedToggle.GetOptimalWidth;
      end;
    end;
  end;
  end;
end;

procedure TMangoHudUiHelper.SyncPerformanceToggles;
var
  i: Integer;
begin
  if Assigned(FPerfToggles) then
    for i := 0 to FPerfToggles.Count - 1 do
      TToggleSwitch(FPerfToggles[i]).SyncFromLinked;
  if Assigned(FframetimedetailedToggle) and Assigned(FForm.frametimegraphCheckBox) then
    FframetimedetailedToggle.Enabled := FForm.frametimegraphCheckBox.Checked;
  if Assigned(FForm) then
    FForm.VkNemuToggleChange(nil);
end;

procedure TMangoHudUiHelper.FrametimegraphCheckBoxChange(Sender: TObject);
begin
  if Assigned(FForm.frametimedetailedCheckBox) then
  begin
    FForm.frametimedetailedCheckBox.Enabled := FForm.frametimegraphCheckBox.Checked;
    if not FForm.frametimegraphCheckBox.Checked then
      FForm.frametimedetailedCheckBox.Checked := False;
  end;
  if Assigned(FframetimedetailedToggle) then
  begin
    FframetimedetailedToggle.Enabled := FForm.frametimegraphCheckBox.Checked;
    FframetimedetailedToggle.SyncFromLinked;
  end;
end;


procedure TMangoHudUiHelper.UpdatePerfCardTheme;
const
  DARK_BG  = $002E1E1A;  // rgb(28, 33, 52) — Option B
  LIGHT_BG = $00FFFFFF;
var
  i, j: Integer;
  CardBg, TextColor: TColor;
  Card: TPanel;
  SS: WideString;
begin
  with FForm do
  begin
  if not Assigned(FPerfCards[0]) then Exit;

  if CurrentTheme = tmLight then
  begin
    CardBg    := LIGHT_BG;
    TextColor := LightTextColor;
  end
  else
  begin
    CardBg    := DARK_BG;
    TextColor := DarkTextColor;
  end;

  for i := 0 to 3 do
  begin
    Card := FPerfCards[i];
    if not Assigned(Card) then Continue;
    Card.Color := CardBg;
    Card.Invalidate;
    for j := 0 to Card.ControlCount - 1 do
    begin
      if Card.Controls[j] is TLabel then
      begin
        TLabel(Card.Controls[j]).Font.Color := TextColor;
        TLabel(Card.Controls[j]).Color      := CardBg;
      end;
      if Card.Controls[j] is TPanel then
      begin
        TPanel(Card.Controls[j]).Color := CardBg;
        TPanel(Card.Controls[j]).Invalidate;
      end;
    end;
  end;

  UpdateGenericCardTheme(FPerfInfoSec);
  UpdateGenericCardTheme(FFrametimeAdvSec);
  UpdateGenericCardTheme(FStatsCtrlSec);

  if Assigned(FVkNemuDivider) then
    FVkNemuDivider.Color := IfThen(CurrentTheme = tmLight, $00E0E0E0, $00342620);

  // VSYNC row labels: update font color for theme change
  if Assigned(FVsyncRows[0]) or Assigned(FVsyncRows[1]) then
  begin
    for i := 0 to 1 do
    begin
      if not Assigned(FVsyncRows[i]) then Continue;
      for j := 0 to FVsyncRows[i].ControlCount - 1 do
        if FVsyncRows[i].Controls[j] is TLabel then
          TLabel(FVsyncRows[i].Controls[j]).Font.Color := TextColor;
    end;
  end;

  // Anti-aliasing / mipmap value labels: keep accent styling across themes
  if Assigned(afvalueLabel) then
  begin
    afvalueLabel.Font.Color  := CLR_TEXT_ACCENT;
    afvalueLabel.Font.Style  := [fsBold];
    afvalueLabel.Transparent := True;
  end;
  if Assigned(mipmapvalueLabel) then
  begin
    mipmapvalueLabel.Font.Color  := CLR_TEXT_ACCENT;
    mipmapvalueLabel.Font.Style  := [fsBold];
    mipmapvalueLabel.Transparent := True;
  end;

  if Assigned(FFpsLimitTitleLbl) then
    FFpsLimitTitleLbl.Font.Color := TextColor;

  // FPS Limit edit: update colors for theme
  if Assigned(FFpsLimitEdit) then
  begin
    FFpsLimitEdit.Font.Color := TextColor;
    FFpsLimitEdit.Color := IfThen(CurrentTheme = tmLight, clWhite, RGBToColor(38, 46, 72));
    if CurrentTheme = tmLight then
      SS := 'QLineEdit { background-color: rgb(245,245,245); color: rgb(0,0,0); border: 1px solid rgb(210,215,225); border-radius: 4px; padding: 2px; }' +
            'QLineEdit:hover { border: 1px solid rgb(160,175,200); }' +
            'QLineEdit:focus { border: 1px solid rgb(48,120,200); }'
    else
      SS := 'QLineEdit { background-color: rgb(38,46,72); color: rgb(255,255,255); border: 1px solid rgb(55,70,108); border-radius: 4px; padding: 2px; }' +
            'QLineEdit:hover { border: 1px solid rgb(80,110,170); }' +
            'QLineEdit:focus { border: 1px solid rgb(48,190,240); }';
    QWidget_setStyleSheet(TQtWidget(FFpsLimitEdit.Handle).Widget, @SS);
  end;

  // SpinEdits: update background, text color, borders, and buttons
  if Assigned(fpscolor2SpinEdit) then
  begin
    fpscolor2SpinEdit.Font.Color := TextColor;
    fpscolor2SpinEdit.Color := IfThen(CurrentTheme = tmLight, $00F5F5F5, RGBToColor(38, 46, 72));
    SS := GetSpinBoxStyleSheet(CurrentTheme = tmDark);
    QWidget_setStyleSheet(TQtWidget(fpscolor2SpinEdit.Handle).Widget, @SS);
  end;

  if Assigned(fpscolor3SpinEdit) then
  begin
    fpscolor3SpinEdit.Font.Color := TextColor;
    fpscolor3SpinEdit.Color := IfThen(CurrentTheme = tmLight, $00F5F5F5, RGBToColor(38, 46, 72));
    SS := GetSpinBoxStyleSheet(CurrentTheme = tmDark);
    QWidget_setStyleSheet(TQtWidget(fpscolor3SpinEdit.Handle).Widget, @SS);
  end;

  // Filter radio buttons: update colors for theme
  if Assigned(filterRadioGroup) then
  begin
    filterRadioGroup.Font.Color := TextColor;
    if CurrentTheme = tmLight then
      SS := 'QGroupBox { border: none; } QRadioButton { color: rgb(0,0,0); background-color: transparent; }'
    else
      SS := 'QGroupBox { border: none; } QRadioButton { color: rgb(255,255,255); background-color: transparent; }';
    QWidget_setStyleSheet(TQtWidget(filterRadioGroup.Handle).Widget, @SS);
  end;

  // Limit toggle capture button & labels
  if Assigned(methodLabel) then
    methodLabel.Font.Color := TextColor;
  if Assigned(limtoggleLabel) then
    limtoggleLabel.Font.Color := TextColor;

  RefreshFormatPills;
  if Assigned(FLimitCaptureBtn) then
    StyleBitBtnTheme(FLimitCaptureBtn, TextColor, CardBg);
  if Assigned(FResetFpsLbl) then
    FResetFpsLbl.Font.Color := TextColor;
  if Assigned(FResetFpsEdit) then
  begin
    FResetFpsEdit.Font.Color := TextColor;
    FResetFpsEdit.Color := IfThen(CurrentTheme = tmLight, clWhite, RGBToColor(38, 46, 72));
    if CurrentTheme = tmLight then
      SS := 'QLineEdit { background-color: rgb(245,245,245); color: rgb(0,0,0); border: 1px solid rgb(210,215,225); border-radius: 4px; padding: 2px 6px; }' +
            'QLineEdit:hover { border: 1px solid rgb(160,175,200); }' +
            'QLineEdit:focus { border: 1px solid rgb(48,120,200); }'
    else
      SS := 'QLineEdit { background-color: rgb(38,46,72); color: rgb(255,255,255); border: 1px solid rgb(55,70,108); border-radius: 4px; padding: 2px 6px; }' +
            'QLineEdit:hover { border: 1px solid rgb(80,110,170); }' +
            'QLineEdit:focus { border: 1px solid rgb(48,190,240); }';
    if FResetFpsEdit.HandleAllocated then
      QWidget_setStyleSheet(TQtWidget(FResetFpsEdit.Handle).Widget, @SS);
  end;
  if Assigned(FResetFpsCaptureBtn) then
    StyleBitBtnTheme(FResetFpsCaptureBtn, TextColor, CardBg);
  if Assigned(FResetStatsCaptureBtn) then
    StyleBitBtnTheme(FResetStatsCaptureBtn, TextColor, CardBg);
  if Assigned(FToggleStatsPauseCaptureBtn) then
    StyleBitBtnTheme(FToggleStatsPauseCaptureBtn, TextColor, CardBg);

  if Assigned(FFpsDisplayModeLbl) then FFpsDisplayModeLbl.Font.Color := TextColor;
  for i := 0 to 7 do
    if Assigned(FFpsMetricChecks[i]) then
      FFpsMetricChecks[i].Font.Color := TextColor;

  SS := GetComboBoxStyleSheet(CurrentTheme = tmDark);
  if Assigned(FFpsDisplayModeCombo) and FFpsDisplayModeCombo.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FFpsDisplayModeCombo.Handle).Widget, @SS);

  SS := GetSpinBoxStyleSheet(CurrentTheme = tmDark);
  if Assigned(FFtWidthSpin) and FFtWidthSpin.HandleAllocated then QWidget_setStyleSheet(TQtWidget(FFtWidthSpin.Handle).Widget, @SS);
  if Assigned(FFtHeightSpin) and FFtHeightSpin.HandleAllocated then QWidget_setStyleSheet(TQtWidget(FFtHeightSpin.Handle).Widget, @SS);
  if Assigned(FFtSamplesSpin) and FFtSamplesSpin.HandleAllocated then QWidget_setStyleSheet(TQtWidget(FFtSamplesSpin.Handle).Widget, @SS);
  if Assigned(FFtLineWidthSpin) and FFtLineWidthSpin.HandleAllocated then QWidget_setStyleSheet(TQtWidget(FFtLineWidthSpin.Handle).Widget, @SS);
  if Assigned(FFtBgAlphaSpin) and FFtBgAlphaSpin.HandleAllocated then QWidget_setStyleSheet(TQtWidget(FFtBgAlphaSpin.Handle).Widget, @SS);
  if Assigned(FFtScaleMinSpin) and FFtScaleMinSpin.HandleAllocated then QWidget_setStyleSheet(TQtWidget(FFtScaleMinSpin.Handle).Widget, @SS);
  if Assigned(FFtScaleMaxSpin) and FFtScaleMaxSpin.HandleAllocated then QWidget_setStyleSheet(TQtWidget(FFtScaleMaxSpin.Handle).Widget, @SS);

  if CurrentTheme = tmLight then
    SS := 'QLineEdit { background-color: rgb(245,245,245); color: rgb(0,0,0); border: 1px solid rgb(210,215,225); border-radius: 4px; padding: 2px 6px; }' +
          'QLineEdit:hover { border: 1px solid rgb(160,175,200); }' +
          'QLineEdit:focus { border: 1px solid rgb(48,120,200); }'
  else
    SS := 'QLineEdit { background-color: rgb(38,46,72); color: rgb(255,255,255); border: 1px solid rgb(55,70,108); border-radius: 4px; padding: 2px 6px; }' +
          'QLineEdit:hover { border: 1px solid rgb(80,110,170); }' +
          'QLineEdit:focus { border: 1px solid rgb(48,190,240); }';
  if Assigned(FResetStatsEdit) and FResetStatsEdit.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FResetStatsEdit.Handle).Widget, @SS);
  if Assigned(FToggleStatsPauseEdit) and FToggleStatsPauseEdit.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FToggleStatsPauseEdit.Handle).Widget, @SS);

  for i := 0 to 3 do
    if Assigned(FFpsPresetChips[i]) then
      StyleBitBtnTheme(FFpsPresetChips[i], TextColor, CardBg);

  if Assigned(FPerfScrollBox) then
    FPerfScrollBox.Color := IfThen(CurrentTheme = tmLight, RGBToColor(240, 243, 248), RGBToColor(22, 26, 40));
  if Assigned(FPerfBgPanel) then
    FPerfBgPanel.Color := IfThen(CurrentTheme = tmLight, RGBToColor(240, 243, 248), RGBToColor(22, 26, 40));
  end;
end;


{ THardwareSensorDialog }

procedure THardwareSensorDialog.ParseRawSelection(const ARaw: string; out AId, ALabel, AOptions: string);
var
  OptionsPos, SepPos: Integer;
  BasePart: string;
begin
  OptionsPos := Pos('|@', ARaw);
  if OptionsPos > 0 then
  begin
    AOptions := Copy(ARaw, OptionsPos + 2, MaxInt);
    BasePart := Copy(ARaw, 1, OptionsPos - 1);
  end
  else
  begin
    AOptions := '';
    BasePart := ARaw;
  end;

  SepPos := Pos('|', BasePart);
  if SepPos > 0 then
  begin
    AId := Copy(BasePart, 1, SepPos - 1);
    ALabel := Copy(BasePart, SepPos + 1, MaxInt);
  end
  else
  begin
    AId := BasePart;
    ALabel := '';
  end;
end;

function THardwareSensorDialog.BuildRawSelection(const AId, ALabel, AOptions: string): string;
begin
  Result := Trim(AId);
  if Trim(ALabel) <> '' then
    Result := Result + '|' + Trim(ALabel);
  if Trim(AOptions) <> '' then
    Result := Result + '|@' + Trim(AOptions);
end;

function THardwareSensorDialog.ResolveSensorListExe: string;
var
  Sibling: string;
begin
  Sibling := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + 'mangohud-sensor-list';
  if FileExists(Sibling) then
    Exit(Sibling);
  Result := FindDefaultExecutablePath('mangohud-sensor-list');
end;

procedure THardwareSensorDialog.LoadCatalogAndMerge(ASensorLines: TStrings; APreserveCurrent: Boolean);
var
  Exe, Output, Raw, Id, CustomLabel, Opts: string;
  Catalog, Cols: TStringList;
  I, J, ExistingIdx: Integer;
  SensorChecked: Boolean;
  Ok: Boolean;

  function FindItemById(const AId: string): Integer;
  var
    K: Integer;
  begin
    for K := 0 to High(FItems) do
      if FItems[K].Id = AId then
        Exit(K);
    Result := -1;
  end;

  function FindCatalogRow(const AId: string): Integer;
  var
    K: Integer;
  begin
    for K := 1 to Catalog.Count - 1 do
      if Copy(Catalog[K], 1, Length(AId) + 1) = AId + #9 then
        Exit(K);
    Result := -1;
  end;

  procedure ApplyCatalogCols(var Entry: TSensorDialogEntry; RowIdx: Integer);
  begin
    if RowIdx < 0 then
    begin
      Entry.InCatalog := False;
      if Entry.DefaultLabel = '' then
        Entry.DefaultLabel := Entry.Id;
      if Entry.StatusText = '' then
        Entry.StatusText := 'not detected';
      if Entry.GroupName = '' then
        Entry.GroupName := 'Mainboard and other';
      Exit;
    end;
    Cols.DelimitedText := Catalog[RowIdx];
    if Cols.Count < 5 then
      Exit;
    Entry.InCatalog := True;
    Entry.DefaultLabel := Cols[1];
    Entry.SensorUnit := Cols[2];
    Entry.StatusText := Cols[3];
    Entry.ValueText := Cols[4];
    if Cols.Count >= 6 then Entry.AlarmText := Cols[5] else Entry.AlarmText := '';
    if Cols.Count >= 7 then Entry.KindText := Cols[6] else Entry.KindText := 'sensor';
    if Cols.Count >= 8 then Entry.GroupName := Cols[7] else Entry.GroupName := 'Mainboard and other';
    if Cols.Count >= 9 then Entry.StatusCode := Cols[8] else Entry.StatusCode := '';
    if Cols.Count >= 10 then Entry.RawValue := Cols[9] else Entry.RawValue := '';
    if Cols.Count >= 11 then Entry.SourcePath := Cols[10] else Entry.SourcePath := '';
    if Cols.Count >= 12 then Entry.ErrnoStr := Cols[11] else Entry.ErrnoStr := '0';
  end;

begin
  Exe := ResolveSensorListExe;
  Output := '';
  Ok := False;
  if Exe <> '' then
  begin
    try
      Ok := Process.RunCommand(Exe, ['--details', '--sample-ms=120'], Output);
      if (not Ok) or (Trim(Output) = '') then
        Ok := Process.RunCommand(Exe, ['--details'], Output);
    except
      on E: Exception do
      begin
        Output := '';
        Ok := False;
      end;
    end;
  end;

  Catalog := TStringList.Create;
  Cols := TStringList.Create;
  try
    Catalog.Text := Output;
    FCatalogAvailable := Ok and (Catalog.Count > 0) and
      ((Catalog[0] = 'mangohud-sensors' + #9 + '1') or
       (Catalog[0] = 'mangohud-sensors' + #9 + '2'));
    if not FCatalogAvailable then
      Catalog.Clear;

    Cols.StrictDelimiter := True;
    Cols.Delimiter := #9;
    Cols.QuoteChar := #0;

    if not APreserveCurrent then
    begin
      SetLength(FItems, 0);
      if Assigned(ASensorLines) then
      begin
        for I := 0 to ASensorLines.Count - 1 do
        begin
          Raw := Trim(ASensorLines[I]);
          SensorChecked := Pos('sensor=', Raw) = 1;
          Delete(Raw, 1, Pos('=', Raw));
          Raw := Trim(Raw);
          ParseRawSelection(Raw, Id, CustomLabel, Opts);
          if (Id = '') or (FindItemById(Id) >= 0) then Continue;
          J := Length(FItems);
          SetLength(FItems, J + 1);
          FItems[J].RawSelection := BuildRawSelection(Id, CustomLabel, Opts);
          FItems[J].Id := Id;
          FItems[J].CustomLabel := CustomLabel;
          FItems[J].OptionsStr := Opts;
          FItems[J].Checked := SensorChecked;
          FItems[J].WasSaved := True;
          ApplyCatalogCols(FItems[J], FindCatalogRow(Id));
        end;
      end;
    end
    else
    begin
      for I := 0 to High(FItems) do
        ApplyCatalogCols(FItems[I], FindCatalogRow(FItems[I].Id));
    end;

    for I := 1 to Catalog.Count - 1 do
    begin
      Cols.DelimitedText := Catalog[I];
      if Cols.Count < 5 then Continue;
      Id := Cols[0];
      if Id = '' then Continue;
      ExistingIdx := FindItemById(Id);
      if ExistingIdx >= 0 then
        Continue;
      J := Length(FItems);
      SetLength(FItems, J + 1);
      FItems[J].Id := Id;
      FItems[J].CustomLabel := '';
      FItems[J].OptionsStr := '';
      FItems[J].RawSelection := Id;
      FItems[J].Checked := False;
      FItems[J].WasSaved := False;
      ApplyCatalogCols(FItems[J], I);
    end;
  finally
    Cols.Free;
    Catalog.Free;
  end;
end;

procedure THardwareSensorDialog.PopulateCategoryCombo;
var
  PrevText: string;
  Cats: TStringList;
  I: Integer;
begin
  PrevText := '';
  if FCategoryCombo.ItemIndex >= 0 then
    PrevText := FCategoryCombo.Items[FCategoryCombo.ItemIndex];

  Cats := TStringList.Create;
  try
    Cats.Sorted := True;
    Cats.Duplicates := dupIgnore;
    for I := 0 to High(FItems) do
      if Trim(FItems[I].GroupName) <> '' then
        Cats.Add(FItems[I].GroupName);

    FCategoryCombo.Items.BeginUpdate;
    try
      FCategoryCombo.Items.Clear;
      FCategoryCombo.Items.Add('All categories');
      for I := 0 to Cats.Count - 1 do
        FCategoryCombo.Items.Add(Cats[I]);
      I := FCategoryCombo.Items.IndexOf(PrevText);
      if I >= 0 then
        FCategoryCombo.ItemIndex := I
      else
        FCategoryCombo.ItemIndex := 0;
    finally
      FCategoryCombo.Items.EndUpdate;
    end;
  finally
    Cats.Free;
  end;
end;

function THardwareSensorDialog.MatchesFilters(const Entry: TSensorDialogEntry): Boolean;
var
  Query, Cat, Haystack: string;
begin
  if FCategoryCombo.ItemIndex > 0 then
  begin
    Cat := FCategoryCombo.Items[FCategoryCombo.ItemIndex];
    if not SameText(Entry.GroupName, Cat) then
      Exit(False);
  end;

  case FStatusCombo.ItemIndex of
    1: if not Entry.Checked then Exit(False);
    2: if not (SameText(Entry.StatusCode, 'VALID') or SameText(Entry.StatusText, 'available')) then Exit(False);
    3: if not ((Entry.KindText = 'sensor') or (Entry.KindText = 'control') or (Entry.KindText = '')) then Exit(False);
    4: if not ((Pos('limit', Entry.KindText) > 0) or (Entry.KindText = 'alarm') or (Entry.AlarmText = 'alarm')) then Exit(False);
    5: if SameText(Entry.StatusCode, 'VALID') and (Entry.AlarmText = '') and (Pos('limit', Entry.KindText) = 0) then Exit(False);
  end;

  Query := LowerCase(Trim(FSearchEdit.Text));
  if Query <> '' then
  begin
    Haystack := LowerCase(Entry.Id + ' ' + Entry.DefaultLabel + ' ' + Entry.CustomLabel + ' ' +
      Entry.GroupName + ' ' + Entry.SourcePath + ' ' + Entry.StatusCode + ' ' + Entry.StatusText);
    if Pos(Query, Haystack) = 0 then
      Exit(False);
  end;
  Result := True;
end;

procedure THardwareSensorDialog.RebuildGrid(const ASelectId: string = '');
var
  I, RowIdx, TargetRow: Integer;
  NameDisp, ValDisp, StatusDisp, IdSrcDisp: string;
begin
  SetLength(FVisibleIndices, 0);
  for I := 0 to High(FItems) do
    if MatchesFilters(FItems[I]) then
    begin
      RowIdx := Length(FVisibleIndices);
      SetLength(FVisibleIndices, RowIdx + 1);
      FVisibleIndices[RowIdx] := I;
    end;

  FGrid.BeginUpdate;
  try
    FGrid.RowCount := 1 + Length(FVisibleIndices);
    TargetRow := 1;
    for I := 0 to High(FVisibleIndices) do
    begin
      RowIdx := FVisibleIndices[I];
      with FItems[RowIdx] do
      begin
        if Checked then
          FGrid.Cells[0, I + 1] := '[✓]'
        else
          FGrid.Cells[0, I + 1] := '[ ]';

        FGrid.Cells[1, I + 1] := GroupName;

        if CustomLabel <> '' then
          NameDisp := CustomLabel + ' (' + DefaultLabel + ')'
        else
          NameDisp := DefaultLabel;
        FGrid.Cells[2, I + 1] := NameDisp;

        if (StatusText = 'available') and (ValueText <> '') then
        begin
          ValDisp := ValueText;
          if SensorUnit <> '' then
            ValDisp := ValDisp + ' ' + SensorUnit;
        end
        else
          ValDisp := '-';
        FGrid.Cells[3, I + 1] := ValDisp;

        StatusDisp := StatusText;
        if (StatusCode <> '') and (not SameText(StatusCode, 'VALID')) then
          StatusDisp := StatusCode
        else if KindText = 'limit' then
          StatusDisp := 'limit'
        else if KindText = 'critical limit' then
          StatusDisp := 'crit limit'
        else if KindText = 'emergency limit' then
          StatusDisp := 'emerg limit';
        if AlarmText = 'alarm' then
          StatusDisp := StatusDisp + ' [ALARM]';
        FGrid.Cells[4, I + 1] := StatusDisp;

        if OptionsStr <> '' then
          FGrid.Cells[5, I + 1] := '@' + OptionsStr
        else
          FGrid.Cells[5, I + 1] := 'default';

        IdSrcDisp := Id;
        if SourcePath <> '' then
          IdSrcDisp := IdSrcDisp + '  (' + SourcePath + ')';
        FGrid.Cells[6, I + 1] := IdSrcDisp;

        if (ASelectId <> '') and (Id = ASelectId) then
          TargetRow := I + 1;
      end;
    end;
    if FGrid.RowCount > 1 then
      FGrid.Row := EnsureRange(TargetRow, 1, FGrid.RowCount - 1);
  finally
    FGrid.EndUpdate;
  end;
  UpdateSummaryLabel;
end;

procedure THardwareSensorDialog.UpdateSummaryLabel;
var
  I, SelCount: Integer;
begin
  SelCount := 0;
  for I := 0 to High(FItems) do
    if FItems[I].Checked then
      Inc(SelCount);

  if FCatalogAvailable then
    FStatusLabel.Caption := Format('Catalog: %d sensors (%d shown, %d selected) — live snapshot (--sample-ms=120).',
      [Length(FItems), Length(FVisibleIndices), SelCount])
  else
    FStatusLabel.Caption := Format('MangoHud sensor catalog unavailable (%d saved entries, %d selected). Saved selections can still be edited.',
      [Length(FItems), SelCount]);
end;

function THardwareSensorDialog.SelectedMasterIndex: Integer;
begin
  if (FGrid.Row >= 1) and (FGrid.Row - 1 <= High(FVisibleIndices)) then
    Result := FVisibleIndices[FGrid.Row - 1]
  else
    Result := -1;
end;

procedure THardwareSensorDialog.SearchOrFilterChange(Sender: TObject);
var
  PrevIdx: Integer;
  PrevId: string;
begin
  PrevIdx := SelectedMasterIndex;
  if PrevIdx >= 0 then PrevId := FItems[PrevIdx].Id else PrevId := '';
  RebuildGrid(PrevId);
end;

procedure THardwareSensorDialog.RefreshClick(Sender: TObject);
var
  PrevIdx: Integer;
  PrevId: string;
begin
  PrevIdx := SelectedMasterIndex;
  if PrevIdx >= 0 then PrevId := FItems[PrevIdx].Id else PrevId := '';
  LoadCatalogAndMerge(nil, True);
  PopulateCategoryCombo;
  RebuildGrid(PrevId);
end;

procedure THardwareSensorDialog.SelectVisibleClick(Sender: TObject);
var
  I, RowIdx: Integer;
  State: Boolean;
begin
  State := TButton(Sender).Tag = 1;
  for I := 0 to High(FVisibleIndices) do
  begin
    RowIdx := FVisibleIndices[I];
    FItems[RowIdx].Checked := State;
    if State then
      FGrid.Cells[0, I + 1] := '[✓]'
    else
      FGrid.Cells[0, I + 1] := '[ ]';
  end;
  UpdateSummaryLabel;
end;

procedure THardwareSensorDialog.GridMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  ACol, ARow, MasterIdx: Integer;
begin
  if Button <> mbLeft then Exit;
  FGrid.MouseToCell(X, Y, ACol, ARow);
  if (ARow >= 1) and (ARow - 1 <= High(FVisibleIndices)) then
  begin
    FGrid.Row := ARow;
    if ACol = 0 then
    begin
      MasterIdx := FVisibleIndices[ARow - 1];
      FItems[MasterIdx].Checked := not FItems[MasterIdx].Checked;
      if FItems[MasterIdx].Checked then
        FGrid.Cells[0, ARow] := '[✓]'
      else
        FGrid.Cells[0, ARow] := '[ ]';
      UpdateSummaryLabel;
    end;
  end;
end;

procedure THardwareSensorDialog.GridDblClick(Sender: TObject);
var
  MasterIdx: Integer;
begin
  MasterIdx := SelectedMasterIndex;
  if MasterIdx < 0 then Exit;
  FItems[MasterIdx].Checked := not FItems[MasterIdx].Checked;
  if FItems[MasterIdx].Checked then
    FGrid.Cells[0, FGrid.Row] := '[✓]'
  else
    FGrid.Cells[0, FGrid.Row] := '[ ]';
  UpdateSummaryLabel;
end;

procedure THardwareSensorDialog.MoveClick(Sender: TObject);
var
  Current, Dest: Integer;
  Tmp: TSensorDialogEntry;
  SelId: string;
begin
  Current := SelectedMasterIndex;
  if Current < 0 then Exit;
  Dest := Current + TButton(Sender).Tag;
  if (Dest < 0) or (Dest > High(FItems)) then Exit;
  SelId := FItems[Current].Id;
  Tmp := FItems[Current];
  FItems[Current] := FItems[Dest];
  FItems[Dest] := Tmp;
  RebuildGrid(SelId);
end;

procedure THardwareSensorDialog.RenameClick(Sender: TObject);
var
  Idx: Integer;
  IsLight: Boolean;
  Dlg: TForm;
  Lbl, HintLbl: TLabel;
  EditBox: TEdit;
  Btn: TButton;
  FanPresets: array[0..4] of string = (
    'CPU Fan',
    'Case Fan',
    'GPU Cooling Fan 1',
    'GPU Cooling Fan 2',
    'Unassigned Fan'
  );
  I, XPos, YPos: Integer;
  NewLabel: string;

begin
  Idx := SelectedMasterIndex;
  if Idx < 0 then Exit;

  IsLight := CurrentTheme = tmLight;
  Dlg := TForm.CreateNew(Self);
  try
    Dlg.Caption := 'Rename sensor';
    Dlg.Position := poOwnerFormCenter;
    Dlg.Width := 480;
    Dlg.Height := IfThen(Pos('/fan', FItems[Idx].Id) > 0, 235, 165);
    Dlg.BorderStyle := bsDialog;
    Dlg.Color := IfThen(IsLight, clWhite, RGBToColor(24, 28, 42));

    Lbl := TLabel.Create(Dlg);
    Lbl.Parent := Dlg;
    Lbl.Left := 14;
    Lbl.Top := 12;
    Lbl.Font.Color := IfThen(IsLight, clBlack, clWhite);
    Lbl.Caption := 'Display name for ' + FItems[Idx].Id + ' (empty restores default):';

    EditBox := TEdit.Create(Dlg);
    EditBox.Parent := Dlg;
    EditBox.Left := 14;
    EditBox.Top := 36;
    EditBox.Width := 452;
    EditBox.Text := FItems[Idx].CustomLabel;
    EditBox.TextHint := FItems[Idx].DefaultLabel;

    YPos := 72;
    if Pos('/fan', FItems[Idx].Id) > 0 then
    begin
      HintLbl := TLabel.Create(Dlg);
      HintLbl.Parent := Dlg;
      HintLbl.Left := 14;
      HintLbl.Top := YPos;
      HintLbl.Font.Size := 8;
      HintLbl.Font.Color := IfThen(IsLight, $00505050, $00B0B8C8);
      HintLbl.Caption := 'Optional manual fan labels (applied only when you confirm):';

      XPos := 14;
      YPos := 92;
      for I := 0 to High(FanPresets) do
      begin
        Btn := TButton.Create(Dlg);
        Btn.Parent := Dlg;
        Btn.Caption := FanPresets[I];
        Btn.Width := IfThen(Length(FanPresets[I]) > 14, 145, 108);
        Btn.Height := 26;
        if XPos + Btn.Width > 466 then
        begin
          XPos := 14;
          YPos := YPos + 32;
        end;
        Btn.Left := XPos;
        Btn.Top := YPos;
        Btn.Tag := I;
        // Reuse ModalResult=mrNone; set text via Tag? Wait: OnClick requires method; use simple TEdit lookup or ModalResult=mrYes+I!
        Btn.ModalResult := 100 + I;
        XPos := XPos + Btn.Width + 6;
      end;
      YPos := YPos + 42;
    end;

    Btn := TButton.Create(Dlg);
    Btn.Parent := Dlg;
    Btn.Caption := 'Clear';
    Btn.SetBounds(14, YPos, 86, 30);
    Btn.ModalResult := 200;

    Btn := TButton.Create(Dlg);
    Btn.Parent := Dlg;
    Btn.Caption := 'Cancel';
    Btn.SetBounds(286, YPos, 86, 30);
    Btn.Cancel := True;
    Btn.ModalResult := mrCancel;

    Btn := TButton.Create(Dlg);
    Btn.Parent := Dlg;
    Btn.Caption := 'OK';
    Btn.SetBounds(380, YPos, 86, 30);
    Btn.Default := True;
    Btn.ModalResult := mrOK;

    repeat
      I := Dlg.ShowModal;
      if (I >= 100) and (I <= 104) then
      begin
        EditBox.Text := FanPresets[I - 100];
        Continue;
      end;
      if I = 200 then
      begin
        EditBox.Text := '';
        Continue;
      end;
      Break;
    until False;

    if I <> mrOK then Exit;
    NewLabel := Trim(EditBox.Text);
    if (Pos('#', NewLabel) > 0) or (Pos('|@', NewLabel) > 0) or
       (Pos(#10, NewLabel) > 0) or (Pos(#13, NewLabel) > 0) then
    begin
      MessageDlg('The name cannot contain # or a line break.', mtWarning, [mbOK], 0);
      Exit;
    end;

    FItems[Idx].CustomLabel := NewLabel;
    FItems[Idx].RawSelection := BuildRawSelection(FItems[Idx].Id, FItems[Idx].CustomLabel, FItems[Idx].OptionsStr);
    RebuildGrid(FItems[Idx].Id);
  finally
    Dlg.Free;
  end;
end;

procedure THardwareSensorDialog.FormatClick(Sender: TObject);
var
  Idx, I, Sep: Integer;
  IsLight: Boolean;
  Dlg: TForm;
  CurCombo, MinCombo, MaxCombo, AvgCombo, UnitCombo: TComboBox;
  WinSpin, PrecSpin, PollSpin, DispSpin: TSpinEdit;
  GroupEdit, OrderEdit, ColorEdit: TEdit;
  GraphCheck, RangeCheck: TCheckBox;
  Tokens, ExtraTokens: TStringList;
  Tok, Key, Val, NewOpts: string;
  Btn: TButton;

  function MakeLbl(const ACaption: string; ALeft, ATop: Integer): TLabel;
  begin
    Result := TLabel.Create(Dlg);
    Result.Parent := Dlg;
    Result.Left := ALeft;
    Result.Top := ATop;
    Result.Font.Color := IfThen(IsLight, clBlack, clWhite);
    Result.Caption := ACaption;
  end;

  function MakeTriCombo(ALeft, ATop: Integer): TComboBox;
  begin
    Result := TComboBox.Create(Dlg);
    Result.Parent := Dlg;
    Result.Style := csDropDownList;
    Result.SetBounds(ALeft, ATop, 118, 28);
    Result.Items.Add('Default');
    Result.Items.Add('Show (1)');
    Result.Items.Add('Hide (0)');
    Result.ItemIndex := 0;
  end;

  procedure AppendTri(var Opts: string; const AKey: string; idx: Integer);
  begin
    if idx = 1 then Opts := Opts + AKey + '=1;'
    else if idx = 2 then Opts := Opts + AKey + '=0;';
  end;

begin
  Idx := SelectedMasterIndex;
  if Idx < 0 then Exit;

  IsLight := CurrentTheme = tmLight;
  Dlg := TForm.CreateNew(Self);
  Tokens := TStringList.Create;
  ExtraTokens := TStringList.Create;
  try
    Dlg.Caption := 'Sensor Format & Statistics — ' + FItems[Idx].Id;
    Dlg.Position := poOwnerFormCenter;
    Dlg.Width := 540;
    Dlg.Height := 370;
    Dlg.BorderStyle := bsDialog;
    Dlg.Color := IfThen(IsLight, clWhite, RGBToColor(24, 28, 42));

    MakeLbl('Current', 16, 14);     CurCombo := MakeTriCombo(16, 34);
    MakeLbl('Minimum', 144, 14);    MinCombo := MakeTriCombo(144, 34);
    MakeLbl('Maximum', 272, 14);    MaxCombo := MakeTriCombo(272, 34);
    MakeLbl('Average', 400, 14);    AvgCombo := MakeTriCombo(400, 34);

    MakeLbl('Avg window (ms, 0=global)', 16, 76);
    WinSpin := TSpinEdit.Create(Dlg);
    WinSpin.Parent := Dlg;
    WinSpin.SetBounds(16, 96, 160, 28);
    WinSpin.MinValue := 0;
    WinSpin.MaxValue := 3600000;
    WinSpin.Value := 0;

    MakeLbl('Precision (-1=default)', 196, 76);
    PrecSpin := TSpinEdit.Create(Dlg);
    PrecSpin.Parent := Dlg;
    PrecSpin.SetBounds(196, 96, 140, 28);
    PrecSpin.MinValue := -1;
    PrecSpin.MaxValue := 6;
    PrecSpin.Value := -1;

    MakeLbl('Unit (empty=default)', 356, 76);
    UnitCombo := TComboBox.Create(Dlg);
    UnitCombo.Parent := Dlg;
    UnitCombo.SetBounds(356, 96, 162, 28);
    UnitCombo.Items.Add('');
    UnitCombo.Items.Add('C');
    UnitCombo.Items.Add('F');
    UnitCombo.Items.Add('MHz');
    UnitCombo.Items.Add('W');
    UnitCombo.Items.Add('RPM');
    UnitCombo.Items.Add('%');
    UnitCombo.Items.Add('GiB');
    UnitCombo.Items.Add('MiB');
    UnitCombo.Items.Add('KB/s');
    UnitCombo.Items.Add('V');
    UnitCombo.Text := '';

    MakeLbl('Poll ms (0=default, min 250)', 16, 138);
    PollSpin := TSpinEdit.Create(Dlg);
    PollSpin.Parent := Dlg;
    PollSpin.SetBounds(16, 158, 160, 28);
    PollSpin.MinValue := 0;
    PollSpin.MaxValue := 30000;
    PollSpin.Value := 0;

    MakeLbl('Display ms (0=default)', 196, 138);
    DispSpin := TSpinEdit.Create(Dlg);
    DispSpin.Parent := Dlg;
    DispSpin.SetBounds(196, 158, 140, 28);
    DispSpin.MinValue := 0;
    DispSpin.MaxValue := 30000;
    DispSpin.Value := 0;

    MakeLbl('Color hex (e.g. FFAA00)', 356, 138);
    ColorEdit := TEdit.Create(Dlg);
    ColorEdit.Parent := Dlg;
    ColorEdit.SetBounds(356, 158, 162, 28);
    ColorEdit.TextHint := 'RRGGBB';

    MakeLbl('Group override', 16, 200);
    GroupEdit := TEdit.Create(Dlg);
    GroupEdit.Parent := Dlg;
    GroupEdit.SetBounds(16, 220, 240, 28);
    GroupEdit.TextHint := 'CPU, GPU, Fans, Power...';

    MakeLbl('Order (integer, empty=auto)', 276, 200);
    OrderEdit := TEdit.Create(Dlg);
    OrderEdit.Parent := Dlg;
    OrderEdit.SetBounds(276, 220, 242, 28);

    GraphCheck := TCheckBox.Create(Dlg);
    GraphCheck.Parent := Dlg;
    GraphCheck.SetBounds(16, 264, 210, 26);
    GraphCheck.Font.Color := IfThen(IsLight, clBlack, clWhite);
    GraphCheck.Caption := 'Show inline sparkline (graph=1)';

    RangeCheck := TCheckBox.Create(Dlg);
    RangeCheck.Parent := Dlg;
    RangeCheck.SetBounds(240, 264, 260, 26);
    RangeCheck.Font.Color := IfThen(IsLight, clBlack, clWhite);
    RangeCheck.Caption := 'Show session range suffix (range=1)';

    // Parse existing options
    Tokens.Delimiter := ';';
    Tokens.StrictDelimiter := True;
    Tokens.DelimitedText := FItems[Idx].OptionsStr;
    for I := 0 to Tokens.Count - 1 do
    begin
      Tok := Trim(Tokens[I]);
      if Tok = '' then Continue;
      Sep := Pos('=', Tok);
      if Sep <= 0 then
      begin
        ExtraTokens.Add(Tok);
        Continue;
      end;
      Key := LowerCase(Trim(Copy(Tok, 1, Sep - 1)));
      Val := Trim(Copy(Tok, Sep + 1, MaxInt));
      if Key = 'cur' then CurCombo.ItemIndex := IfThen(Val = '1', 1, IfThen(Val = '0', 2, 0))
      else if Key = 'min' then MinCombo.ItemIndex := IfThen(Val = '1', 1, IfThen(Val = '0', 2, 0))
      else if Key = 'max' then MaxCombo.ItemIndex := IfThen(Val = '1', 1, IfThen(Val = '0', 2, 0))
      else if Key = 'avg' then AvgCombo.ItemIndex := IfThen(Val = '1', 1, IfThen(Val = '0', 2, 0))
      else if Key = 'window' then WinSpin.Value := EnsureRange(StrToIntDef(Val, 0), 0, 3600000)
      else if Key = 'precision' then PrecSpin.Value := EnsureRange(StrToIntDef(Val, -1), -1, 6)
      else if Key = 'unit' then UnitCombo.Text := Val
      else if Key = 'poll' then PollSpin.Value := EnsureRange(StrToIntDef(Val, 0), 0, 30000)
      else if Key = 'display' then DispSpin.Value := EnsureRange(StrToIntDef(Val, 0), 0, 30000)
      else if Key = 'color' then ColorEdit.Text := Val
      else if Key = 'group' then GroupEdit.Text := Val
      else if Key = 'order' then OrderEdit.Text := Val
      else if Key = 'graph' then GraphCheck.Checked := Val = '1'
      else if Key = 'range' then RangeCheck.Checked := Val = '1'
      else ExtraTokens.Add(Tok);
    end;

    Btn := TButton.Create(Dlg);
    Btn.Parent := Dlg;
    Btn.Caption := 'Clear all';
    Btn.SetBounds(16, 316, 95, 32);
    Btn.ModalResult := 200;

    Btn := TButton.Create(Dlg);
    Btn.Parent := Dlg;
    Btn.Caption := 'Cancel';
    Btn.SetBounds(324, 316, 92, 32);
    Btn.Cancel := True;
    Btn.ModalResult := mrCancel;

    Btn := TButton.Create(Dlg);
    Btn.Parent := Dlg;
    Btn.Caption := 'OK';
    Btn.SetBounds(426, 316, 92, 32);
    Btn.Default := True;
    Btn.ModalResult := mrOK;

    I := Dlg.ShowModal;
    if I = 200 then
    begin
      FItems[Idx].OptionsStr := '';
      FItems[Idx].RawSelection := BuildRawSelection(FItems[Idx].Id, FItems[Idx].CustomLabel, '');
      RebuildGrid(FItems[Idx].Id);
      Exit;
    end;
    if I <> mrOK then Exit;

    NewOpts := '';
    AppendTri(NewOpts, 'cur', CurCombo.ItemIndex);
    AppendTri(NewOpts, 'min', MinCombo.ItemIndex);
    AppendTri(NewOpts, 'max', MaxCombo.ItemIndex);
    AppendTri(NewOpts, 'avg', AvgCombo.ItemIndex);
    if WinSpin.Value > 0 then NewOpts := NewOpts + 'window=' + IntToStr(WinSpin.Value) + ';';
    if PrecSpin.Value >= 0 then NewOpts := NewOpts + 'precision=' + IntToStr(PrecSpin.Value) + ';';
    if Trim(UnitCombo.Text) <> '' then NewOpts := NewOpts + 'unit=' + Trim(UnitCombo.Text) + ';';
    if PollSpin.Value > 0 then NewOpts := NewOpts + 'poll=' + IntToStr(EnsureRange(PollSpin.Value, 250, 30000)) + ';';
    if DispSpin.Value > 0 then NewOpts := NewOpts + 'display=' + IntToStr(DispSpin.Value) + ';';
    if Trim(ColorEdit.Text) <> '' then NewOpts := NewOpts + 'color=' + Trim(ColorEdit.Text) + ';';
    if Trim(GroupEdit.Text) <> '' then NewOpts := NewOpts + 'group=' + Trim(GroupEdit.Text) + ';';
    if Trim(OrderEdit.Text) <> '' then NewOpts := NewOpts + 'order=' + IntToStr(StrToIntDef(Trim(OrderEdit.Text), 0)) + ';';
    if GraphCheck.Checked then NewOpts := NewOpts + 'graph=1;';
    if RangeCheck.Checked then NewOpts := NewOpts + 'range=1;';
    for I := 0 to ExtraTokens.Count - 1 do
      NewOpts := NewOpts + ExtraTokens[I] + ';';
    if (Length(NewOpts) > 0) and (NewOpts[Length(NewOpts)] = ';') then
      Delete(NewOpts, Length(NewOpts), 1);

    if (Pos('#', NewOpts) > 0) or (Pos('|', NewOpts) > 0) or
       (Pos(#10, NewOpts) > 0) or (Pos(#13, NewOpts) > 0) then
    begin
      MessageDlg('The options cannot contain #, | or a line break.', mtWarning, [mbOK], 0);
      Exit;
    end;

    FItems[Idx].OptionsStr := NewOpts;
    FItems[Idx].RawSelection := BuildRawSelection(FItems[Idx].Id, FItems[Idx].CustomLabel, FItems[Idx].OptionsStr);
    RebuildGrid(FItems[Idx].Id);
  finally
    ExtraTokens.Free;
    Tokens.Free;
    Dlg.Free;
  end;
end;

procedure THardwareSensorDialog.PresetClick(Sender: TObject);
var
  I: Integer;
  GpuPicked, AnyChecked: Boolean;
begin
  case FPresetCombo.ItemIndex of
    0: // Compact
    begin
      GpuPicked := False;
      for I := 0 to High(FItems) do
      begin
        FItems[I].Checked := False;
        if (FItems[I].Id = 'cpu/total/load') or
           (FItems[I].Id = 'cpu/avg/frequency') or
           (FItems[I].Id = 'cpu/package/temp') or
           (FItems[I].Id = 'thermal/x86_pkg_temp/temp') or
           (FItems[I].Id = 'ram/used') or
           (FItems[I].Id = 'ram/total') then
          FItems[I].Checked := True
        else if (not GpuPicked) and (FItems[I].GroupName = 'GPU') and
                (Pos('/temp', FItems[I].Id) > 0) and (FItems[I].StatusCode = 'VALID') then
        begin
          FItems[I].Checked := True;
          GpuPicked := True;
        end;
      end;
      FLayoutCombo.ItemIndex := 1; // compact
      FColumnsSpin.Value := 1;
      FCurCheck.Checked := True;
      FMinCheck.Checked := False;
      FMaxCheck.Checked := False;
      FAvgCheck.Checked := False;
      FShowLimitsCheck.Checked := False;
      FShowAlarmsCheck.Checked := False;
      FShowUnavailCheck.Checked := False;
      FShowUnverifiedCheck.Checked := False;
      FDiagnosticsCheck.Checked := False;
    end;
    1: // Gaming Standard
    begin
      for I := 0 to High(FItems) do
      begin
        FItems[I].Checked := False;
        if (FItems[I].StatusCode = 'VALID') and ((FItems[I].KindText = 'sensor') or (FItems[I].KindText = '')) then
        begin
          if (FItems[I].Id = 'cpu/total/load') or
             (FItems[I].Id = 'cpu/avg/frequency') or
             (FItems[I].Id = 'cpu/package/temp') or
             (FItems[I].Id = 'thermal/x86_pkg_temp/temp') or
             (Pos('powercap/', FItems[I].Id) = 1) or
             (Pos('/vram', FItems[I].Id) > 0) or
             ((FItems[I].GroupName = 'GPU') and ((Pos('/temp', FItems[I].Id) > 0) or (Pos('/power', FItems[I].Id) > 0) or (Pos('/freq', FItems[I].Id) > 0))) or
             ((FItems[I].GroupName = 'Fans') and (FItems[I].ValueText <> '') and (FItems[I].ValueText <> '0')) or
             ((FItems[I].GroupName = 'Storage') and (Pos('Composite', FItems[I].DefaultLabel) > 0)) or
             (FItems[I].Id = 'ram/used') or (FItems[I].Id = 'ram/total') then
            FItems[I].Checked := True;
        end;
      end;
      FLayoutCombo.ItemIndex := 0; // list
      FColumnsSpin.Value := 1;
      FCurCheck.Checked := True;
      FMinCheck.Checked := False;
      FMaxCheck.Checked := False;
      FAvgCheck.Checked := True;
      FAvgWindowCombo.ItemIndex := 2; // 5000 ms
      FShowLimitsCheck.Checked := False;
      FShowAlarmsCheck.Checked := False;
      FShowUnavailCheck.Checked := False;
      FShowUnverifiedCheck.Checked := False;
      FDiagnosticsCheck.Checked := False;
    end;
    2: // Full Analysis
    begin
      for I := 0 to High(FItems) do
        FItems[I].Checked := (FItems[I].StatusCode = 'VALID') and
          ((FItems[I].KindText = 'sensor') or (FItems[I].KindText = 'control'));
      FLayoutCombo.ItemIndex := 2; // table
      FColumnsSpin.Value := 2;
      FRowsSpin.Value := EnsureRange(FRowsSpin.Value, 64, 4096);
      FCurCheck.Checked := True;
      FMinCheck.Checked := True;
      FMaxCheck.Checked := True;
      FAvgCheck.Checked := True;
      FShowLimitsCheck.Checked := False;
      FShowAlarmsCheck.Checked := False;
      FShowUnavailCheck.Checked := False;
      FShowUnverifiedCheck.Checked := False;
      FDiagnosticsCheck.Checked := False;
      if Trim(FFpsEdit.Text) = '' then
        FFpsEdit.Text := 'avg,min,max,0.01,0.001,ft_min,ft_max,ft_avg';
    end;
    3: // Diagnostics Only
    begin
      AnyChecked := False;
      for I := 0 to High(FItems) do
        if FItems[I].Checked then AnyChecked := True;
      if not AnyChecked then
        for I := 0 to High(FItems) do
          FItems[I].Checked := FItems[I].StatusCode <> 'MISSING';
      FLayoutCombo.ItemIndex := 2; // table
      FColumnsSpin.Value := 1;
      FRowsSpin.Value := EnsureRange(FRowsSpin.Value, 256, 4096);
      FDiagnosticsCheck.Checked := True;
      FShowLimitsCheck.Checked := True;
      FShowAlarmsCheck.Checked := True;
      FShowUnavailCheck.Checked := True;
      FShowUnverifiedCheck.Checked := True;
    end;
  end;
  RebuildGrid;
end;

function THardwareSensorDialog.ItemCount: Integer;
begin
  Result := Length(FItems);
end;

function THardwareSensorDialog.FindItemIndex(const AId: string): Integer;
var
  I: Integer;
begin
  for I := 0 to High(FItems) do
    if SameText(FItems[I].Id, AId) then
      Exit(I);
  Result := -1;
end;

procedure THardwareSensorDialog.SetItemChecked(AIndex: Integer; AChecked: Boolean);
begin
  if (AIndex >= 0) and (AIndex <= High(FItems)) then
  begin
    FItems[AIndex].Checked := AChecked;
    RebuildGrid;
  end;
end;

procedure THardwareSensorDialog.ApplyPresetIndex(AIndex: Integer);
begin
  if Assigned(FPresetCombo) and (AIndex >= 0) and (AIndex < FPresetCombo.Items.Count) then
  begin
    FPresetCombo.ItemIndex := AIndex;
    PresetClick(nil);
  end;
end;

procedure THardwareSensorDialog.FormResizeHandler(Sender: TObject);
var
  AvailW, FixedW: Integer;
begin
  if not Assigned(FGrid) then Exit;
  FixedW := 46 + 115 + 225 + 110 + 125 + 130;
  AvailW := FGrid.ClientWidth - FixedW - 22;
  if AvailW < 180 then AvailW := 180;
  FGrid.ColWidths[0] := 46;
  FGrid.ColWidths[1] := 115;
  FGrid.ColWidths[2] := 225;
  FGrid.ColWidths[3] := 110;
  FGrid.ColWidths[4] := 125;
  FGrid.ColWidths[5] := 130;
  FGrid.ColWidths[6] := AvailW;
end;

constructor THardwareSensorDialog.CreateDialog(AOwner: TComponent; ASensorLines: TStrings;
  ADiagnostics: Boolean; AMaxRows: Integer; const ALayout: string; AColumns: Integer;
  AShowCur, AShowMin, AShowMax, AShowAvg: Boolean; AAvgWindowMs: Integer;
  AShowLimits, AShowAlarms, AShowUnavail, AShowUnverified: Boolean;
  const AResetKey, AFpsOptions: string);
var
  IsLight: Boolean;
  HeaderPanel, FilterPanel, FooterPanel: TPanel;
  TitleLbl, Lbl: TLabel;
  Btn: TButton;
  WinStr: string;
begin
  inherited CreateNew(AOwner);
  IsLight := CurrentTheme = tmLight;
  Caption := 'Hardware Sensors & Telemetry Configuration';
  Position := poOwnerFormCenter;
  Width := 1040;
  Height := 700;
  Constraints.MinWidth := 840;
  Constraints.MinHeight := 540;
  Color := IfThen(IsLight, clWhite, RGBToColor(22, 26, 40));
  OnResize := @FormResizeHandler;

  // Header
  HeaderPanel := TPanel.Create(Self);
  HeaderPanel.Parent := Self;
  HeaderPanel.Align := alTop;
  HeaderPanel.Height := 54;
  HeaderPanel.BevelOuter := bvNone;
  HeaderPanel.Color := IfThen(IsLight, $00F2F2F2, RGBToColor(28, 34, 52));

  TitleLbl := TLabel.Create(HeaderPanel);
  TitleLbl.Parent := HeaderPanel;
  TitleLbl.Left := 14;
  TitleLbl.Top := 6;
  TitleLbl.Font.Style := [fsBold];
  TitleLbl.Font.Size := 11;
  TitleLbl.Font.Color := IfThen(IsLight, clBlack, clWhite);
  TitleLbl.Caption := 'Hardware Sensors & Overlay Statistics';

  FStatusLabel := TLabel.Create(HeaderPanel);
  FStatusLabel.Parent := HeaderPanel;
  FStatusLabel.Left := 14;
  FStatusLabel.Top := 30;
  FStatusLabel.Font.Size := 8;
  FStatusLabel.Font.Color := IfThen(IsLight, $00606060, $00B0BAC8);

  // Filter / Search / Preset bar
  FilterPanel := TPanel.Create(Self);
  FilterPanel.Parent := Self;
  FilterPanel.Align := alTop;
  FilterPanel.Height := 82;
  FilterPanel.BevelOuter := bvNone;
  FilterPanel.Color := IfThen(IsLight, $00F8F8F8, RGBToColor(26, 31, 46));

  Lbl := TLabel.Create(FilterPanel);
  Lbl.Parent := FilterPanel; Lbl.SetBounds(14, 12, 46, 20);
  Lbl.Font.Color := IfThen(IsLight, clBlack, clWhite); Lbl.Caption := 'Search:';
  FSearchEdit := TEdit.Create(FilterPanel);
  FSearchEdit.Parent := FilterPanel;
  FSearchEdit.SetBounds(64, 7, 230, 28);
  FSearchEdit.TextHint := 'Name, ID, source, status...';
  FSearchEdit.OnChange := @SearchOrFilterChange;

  Lbl := TLabel.Create(FilterPanel);
  Lbl.Parent := FilterPanel; Lbl.SetBounds(306, 12, 60, 20);
  Lbl.Font.Color := IfThen(IsLight, clBlack, clWhite); Lbl.Caption := 'Category:';
  FCategoryCombo := TComboBox.Create(FilterPanel);
  FCategoryCombo.Parent := FilterPanel;
  FCategoryCombo.Style := csDropDownList;
  FCategoryCombo.SetBounds(370, 7, 175, 28);
  FCategoryCombo.OnChange := @SearchOrFilterChange;

  Lbl := TLabel.Create(FilterPanel);
  Lbl.Parent := FilterPanel; Lbl.SetBounds(557, 12, 40, 20);
  Lbl.Font.Color := IfThen(IsLight, clBlack, clWhite); Lbl.Caption := 'Show:';
  FStatusCombo := TComboBox.Create(FilterPanel);
  FStatusCombo.Parent := FilterPanel;
  FStatusCombo.Style := csDropDownList;
  FStatusCombo.SetBounds(600, 7, 165, 28);
  FStatusCombo.Items.Add('All entries');
  FStatusCombo.Items.Add('Selected only');
  FStatusCombo.Items.Add('Valid (available) only');
  FStatusCombo.Items.Add('Sensors & controls');
  FStatusCombo.Items.Add('Limits & alarms');
  FStatusCombo.Items.Add('Issues / unverified');
  FStatusCombo.ItemIndex := 0;
  FStatusCombo.OnChange := @SearchOrFilterChange;

  Btn := TButton.Create(FilterPanel);
  Btn.Parent := FilterPanel;
  Btn.SetBounds(777, 6, 105, 30);
  Btn.Caption := 'Refresh live';
  Btn.OnClick := @RefreshClick;

  Lbl := TLabel.Create(FilterPanel);
  Lbl.Parent := FilterPanel; Lbl.SetBounds(14, 48, 46, 20);
  Lbl.Font.Color := IfThen(IsLight, clBlack, clWhite); Lbl.Caption := 'Preset:';
  FPresetCombo := TComboBox.Create(FilterPanel);
  FPresetCombo.Parent := FilterPanel;
  FPresetCombo.Style := csDropDownList;
  FPresetCombo.SetBounds(64, 43, 195, 28);
  FPresetCombo.Items.Add('Compact');
  FPresetCombo.Items.Add('Gaming Standard');
  FPresetCombo.Items.Add('Full Analysis');
  FPresetCombo.Items.Add('Diagnostics Only');
  FPresetCombo.ItemIndex := 1;

  Btn := TButton.Create(FilterPanel);
  Btn.Parent := FilterPanel;
  Btn.SetBounds(266, 42, 110, 30);
  Btn.Caption := 'Apply preset';
  Btn.OnClick := @PresetClick;

  Btn := TButton.Create(FilterPanel);
  Btn.Parent := FilterPanel;
  Btn.SetBounds(390, 42, 120, 30);
  Btn.Caption := 'Enable visible';
  Btn.Tag := 1;
  Btn.OnClick := @SelectVisibleClick;

  Btn := TButton.Create(FilterPanel);
  Btn.Parent := FilterPanel;
  Btn.SetBounds(518, 42, 125, 30);
  Btn.Caption := 'Disable visible';
  Btn.Tag := 0;
  Btn.OnClick := @SelectVisibleClick;

  // Footer: Toolbar + Stats + Diagnostics + Layout + Buttons
  FooterPanel := TPanel.Create(Self);
  FooterPanel.Parent := Self;
  FooterPanel.Align := alBottom;
  FooterPanel.Height := 162;
  FooterPanel.BevelOuter := bvNone;
  FooterPanel.Color := IfThen(IsLight, $00F2F2F2, RGBToColor(28, 34, 52));

  // Row 1: Action toolbar
  Btn := TButton.Create(FooterPanel); Btn.Parent := FooterPanel;
  Btn.SetBounds(14, 8, 92, 30); Btn.Caption := 'Move up'; Btn.Tag := -1; Btn.OnClick := @MoveClick;
  Btn := TButton.Create(FooterPanel); Btn.Parent := FooterPanel;
  Btn.SetBounds(112, 8, 96, 30); Btn.Caption := 'Move down'; Btn.Tag := 1; Btn.OnClick := @MoveClick;
  Btn := TButton.Create(FooterPanel); Btn.Parent := FooterPanel;
  Btn.SetBounds(214, 8, 92, 30); Btn.Caption := 'Rename...'; Btn.OnClick := @RenameClick;
  Btn := TButton.Create(FooterPanel); Btn.Parent := FooterPanel;
  Btn.SetBounds(312, 8, 125, 30); Btn.Caption := 'Format / stats...'; Btn.OnClick := @FormatClick;

  Lbl := TLabel.Create(FooterPanel);
  Lbl.Parent := FooterPanel; Lbl.SetBounds(450, 14, 560, 20);
  Lbl.Font.Size := 8; Lbl.Font.Color := IfThen(IsLight, $00606060, $009EA8B8);
  Lbl.Caption := 'Tip: Click [ ] / [✓] in column 1 or double-click a row to toggle selection.';

  // Row 2: Stats + Avg Window + Technical Limits
  FCurCheck := TCheckBox.Create(FooterPanel); FCurCheck.Parent := FooterPanel;
  FCurCheck.SetBounds(14, 46, 56, 26); FCurCheck.Caption := 'Cur';
  FCurCheck.Font.Color := IfThen(IsLight, clBlack, clWhite); FCurCheck.Checked := AShowCur;

  FMinCheck := TCheckBox.Create(FooterPanel); FMinCheck.Parent := FooterPanel;
  FMinCheck.SetBounds(74, 46, 56, 26); FMinCheck.Caption := 'Min';
  FMinCheck.Font.Color := IfThen(IsLight, clBlack, clWhite); FMinCheck.Checked := AShowMin;

  FMaxCheck := TCheckBox.Create(FooterPanel); FMaxCheck.Parent := FooterPanel;
  FMaxCheck.SetBounds(134, 46, 58, 26); FMaxCheck.Caption := 'Max';
  FMaxCheck.Font.Color := IfThen(IsLight, clBlack, clWhite); FMaxCheck.Checked := AShowMax;

  FAvgCheck := TCheckBox.Create(FooterPanel); FAvgCheck.Parent := FooterPanel;
  FAvgCheck.SetBounds(196, 46, 56, 26); FAvgCheck.Caption := 'Avg';
  FAvgCheck.Font.Color := IfThen(IsLight, clBlack, clWhite); FAvgCheck.Checked := AShowAvg;

  Lbl := TLabel.Create(FooterPanel); Lbl.Parent := FooterPanel; Lbl.SetBounds(264, 51, 80, 20);
  Lbl.Font.Color := IfThen(IsLight, clBlack, clWhite); Lbl.Caption := 'Avg window:';
  FAvgWindowCombo := TComboBox.Create(FooterPanel); FAvgWindowCombo.Parent := FooterPanel;
  FAvgWindowCombo.SetBounds(346, 45, 130, 28);
  FAvgWindowCombo.Items.Add('0');
  FAvgWindowCombo.Items.Add('1000');
  FAvgWindowCombo.Items.Add('5000');
  FAvgWindowCombo.Items.Add('10000');
  FAvgWindowCombo.Items.Add('30000');
  FAvgWindowCombo.Items.Add('60000');
  WinStr := IntToStr(EnsureRange(AAvgWindowMs, 0, 3600000));
  if FAvgWindowCombo.Items.IndexOf(WinStr) < 0 then
    FAvgWindowCombo.Items.Add(WinStr);
  FAvgWindowCombo.Text := WinStr;

  FShowLimitsCheck := TCheckBox.Create(FooterPanel); FShowLimitsCheck.Parent := FooterPanel;
  FShowLimitsCheck.SetBounds(492, 46, 360, 26);
  FShowLimitsCheck.Font.Color := IfThen(IsLight, clBlack, clWhite);
  FShowLimitsCheck.Caption := 'Show technical sensor limits (off by default)';
  FShowLimitsCheck.Checked := AShowLimits;

  // Row 3: Alarms / Unavailable / Unverified / Diagnostics
  FShowAlarmsCheck := TCheckBox.Create(FooterPanel); FShowAlarmsCheck.Parent := FooterPanel;
  FShowAlarmsCheck.SetBounds(14, 78, 120, 26);
  FShowAlarmsCheck.Font.Color := IfThen(IsLight, clBlack, clWhite);
  FShowAlarmsCheck.Caption := 'Show alarms';
  FShowAlarmsCheck.Checked := AShowAlarms;

  FShowUnavailCheck := TCheckBox.Create(FooterPanel); FShowUnavailCheck.Parent := FooterPanel;
  FShowUnavailCheck.SetBounds(146, 78, 150, 26);
  FShowUnavailCheck.Font.Color := IfThen(IsLight, clBlack, clWhite);
  FShowUnavailCheck.Caption := 'Show unavailable';
  FShowUnavailCheck.Checked := AShowUnavail;

  FShowUnverifiedCheck := TCheckBox.Create(FooterPanel); FShowUnverifiedCheck.Parent := FooterPanel;
  FShowUnverifiedCheck.SetBounds(306, 78, 150, 26);
  FShowUnverifiedCheck.Font.Color := IfThen(IsLight, clBlack, clWhite);
  FShowUnverifiedCheck.Caption := 'Show unverified';
  FShowUnverifiedCheck.Checked := AShowUnverified;

  FDiagnosticsCheck := TCheckBox.Create(FooterPanel); FDiagnosticsCheck.Parent := FooterPanel;
  FDiagnosticsCheck.SetBounds(492, 78, 380, 26);
  FDiagnosticsCheck.Font.Color := IfThen(IsLight, clBlack, clWhite);
  FDiagnosticsCheck.Caption := 'Diagnostics mode (thresholds, raw/errno & status codes)';
  FDiagnosticsCheck.Checked := ADiagnostics;

  // Row 4: Layout / Cols / Max rows / FPS metrics / Reset hotkey / Cancel / Apply
  Lbl := TLabel.Create(FooterPanel); Lbl.Parent := FooterPanel; Lbl.SetBounds(14, 121, 50, 20);
  Lbl.Font.Color := IfThen(IsLight, clBlack, clWhite); Lbl.Caption := 'Layout:';
  FLayoutCombo := TComboBox.Create(FooterPanel); FLayoutCombo.Parent := FooterPanel;
  FLayoutCombo.Style := csDropDownList;
  FLayoutCombo.SetBounds(66, 115, 96, 28);
  FLayoutCombo.Items.Add('list');
  FLayoutCombo.Items.Add('compact');
  FLayoutCombo.Items.Add('table');
  if SameText(ALayout, 'compact') then FLayoutCombo.ItemIndex := 1
  else if SameText(ALayout, 'table') then FLayoutCombo.ItemIndex := 2
  else FLayoutCombo.ItemIndex := 0;

  Lbl := TLabel.Create(FooterPanel); Lbl.Parent := FooterPanel; Lbl.SetBounds(172, 121, 38, 20);
  Lbl.Font.Color := IfThen(IsLight, clBlack, clWhite); Lbl.Caption := 'Cols:';
  FColumnsSpin := TSpinEdit.Create(FooterPanel); FColumnsSpin.Parent := FooterPanel;
  FColumnsSpin.SetBounds(212, 115, 52, 28);
  FColumnsSpin.MinValue := 1; FColumnsSpin.MaxValue := 4;
  FColumnsSpin.Value := EnsureRange(AColumns, 1, 4);

  Lbl := TLabel.Create(FooterPanel); Lbl.Parent := FooterPanel; Lbl.SetBounds(274, 121, 66, 20);
  Lbl.Font.Color := IfThen(IsLight, clBlack, clWhite); Lbl.Caption := 'Max rows:';
  FRowsSpin := TSpinEdit.Create(FooterPanel); FRowsSpin.Parent := FooterPanel;
  FRowsSpin.SetBounds(342, 115, 72, 28);
  FRowsSpin.MinValue := 0; FRowsSpin.MaxValue := 4096;
  FRowsSpin.Value := EnsureRange(AMaxRows, 0, 4096);
  FRowsSpin.Hint := '0 means unlimited (up to 4096)';
  FRowsSpin.ShowHint := True;

  Lbl := TLabel.Create(FooterPanel); Lbl.Parent := FooterPanel; Lbl.SetBounds(424, 121, 74, 20);
  Lbl.Font.Color := IfThen(IsLight, clBlack, clWhite); Lbl.Caption := 'FPS metrics:';
  FFpsEdit := TEdit.Create(FooterPanel); FFpsEdit.Parent := FooterPanel;
  FFpsEdit.SetBounds(500, 115, 180, 28);
  FFpsEdit.TextHint := 'avg,min,max,0.01,0.001,ft_min,ft_max';
  FFpsEdit.Text := AFpsOptions;

  Lbl := TLabel.Create(FooterPanel); Lbl.Parent := FooterPanel; Lbl.SetBounds(688, 121, 64, 20);
  Lbl.Font.Color := IfThen(IsLight, clBlack, clWhite); Lbl.Caption := 'Reset key:';
  FResetKeyEdit := TEdit.Create(FooterPanel); FResetKeyEdit.Parent := FooterPanel;
  FResetKeyEdit.SetBounds(754, 115, 92, 28);
  FResetKeyEdit.TextHint := 'Shift_R+F8';
  FResetKeyEdit.Text := AResetKey;

  Btn := TButton.Create(FooterPanel);
  Btn.Parent := FooterPanel;
  Btn.SetBounds(FooterPanel.ClientWidth - 196, 114, 88, 32);
  Btn.Anchors := [akRight, akBottom];
  Btn.Caption := 'Cancel';
  Btn.Cancel := True;
  Btn.ModalResult := mrCancel;

  Btn := TButton.Create(FooterPanel);
  Btn.Parent := FooterPanel;
  Btn.SetBounds(FooterPanel.ClientWidth - 100, 114, 88, 32);
  Btn.Anchors := [akRight, akBottom];
  Btn.Caption := 'Apply';
  Btn.Default := True;
  Btn.ModalResult := mrOK;

  // Grid
  FGrid := TStringGrid.Create(Self);
  FGrid.Parent := Self;
  FGrid.Align := alClient;
  FGrid.BorderSpacing.Around := 8;
  FGrid.ColCount := 7;
  FGrid.FixedCols := 0;
  FGrid.FixedRows := 1;
  FGrid.RowCount := 1;
  FGrid.DefaultRowHeight := 24;
  FGrid.Options := [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRowSelect, goColSizing, goThumbTracking];
  FGrid.Cells[0, 0] := 'Use';
  FGrid.Cells[1, 0] := 'Group';
  FGrid.Cells[2, 0] := 'Sensor / Label';
  FGrid.Cells[3, 0] := 'Value';
  FGrid.Cells[4, 0] := 'Status';
  FGrid.Cells[5, 0] := 'Format';
  FGrid.Cells[6, 0] := 'ID / Source';
  FGrid.OnMouseDown := @GridMouseDown;
  FGrid.OnDblClick := @GridDblClick;

  LoadCatalogAndMerge(ASensorLines, False);
  PopulateCategoryCombo;
  RebuildGrid;
  FormResizeHandler(Self);
end;

procedure THardwareSensorDialog.ExportTo(ASensorLines: TStrings; out ADiagnostics: Boolean;
  out AMaxRows: Integer; out ALayout: string; out AColumns: Integer;
  out AShowCur, AShowMin, AShowMax, AShowAvg: Boolean; out AAvgWindowMs: Integer;
  out AShowLimits, AShowAlarms, AShowUnavail, AShowUnverified: Boolean;
  out AResetKey, AFpsOptions: string);
var
  I: Integer;
begin
  ASensorLines.Clear;
  for I := 0 to High(FItems) do
  begin
    FItems[I].RawSelection := BuildRawSelection(FItems[I].Id, FItems[I].CustomLabel, FItems[I].OptionsStr);
    if FItems[I].Checked then
      ASensorLines.Add('sensor=' + FItems[I].RawSelection)
    else if FItems[I].WasSaved or (FItems[I].CustomLabel <> '') or (FItems[I].OptionsStr <> '') then
      ASensorLines.Add('# sensor=' + FItems[I].RawSelection);
  end;

  ADiagnostics := FDiagnosticsCheck.Checked;
  AMaxRows := FRowsSpin.Value;
  case FLayoutCombo.ItemIndex of
    1: ALayout := 'compact';
    2: ALayout := 'table';
  else
    ALayout := 'list';
  end;
  AColumns := FColumnsSpin.Value;
  AShowCur := FCurCheck.Checked;
  AShowMin := FMinCheck.Checked;
  AShowMax := FMaxCheck.Checked;
  AShowAvg := FAvgCheck.Checked;
  AAvgWindowMs := EnsureRange(StrToIntDef(Trim(FAvgWindowCombo.Text), 0), 0, 3600000);
  AShowLimits := FShowLimitsCheck.Checked;
  AShowAlarms := FShowAlarmsCheck.Checked;
  AShowUnavail := FShowUnavailCheck.Checked;
  AShowUnverified := FShowUnverifiedCheck.Checked;
  AResetKey := Trim(FResetKeyEdit.Text);
  AFpsOptions := Trim(FFpsEdit.Text);
end;

procedure TMangoHudUiHelper.EditHardwareSensors(Sender: TObject);
var
  Dialog: THardwareSensorDialog;
begin
  Dialog := THardwareSensorDialog.CreateDialog(
    FForm, FSensorLines, FSensorDiagnostics, FSensorMaxRows, FSensorLayout, FSensorColumns,
    FSensorShowCurrent, FSensorShowMin, FSensorShowMax, FSensorShowAvg, FSensorAvgWindowMs,
    FSensorShowLimits, FSensorShowAlarms, FSensorShowUnavailable, FSensorShowUnverified,
    FResetSensorMetricsKey, FFpsMetricOptions);
  try
    if Dialog.ShowModal = mrOK then
    begin
      Dialog.ExportTo(
        FSensorLines, FSensorDiagnostics, FSensorMaxRows, FSensorLayout, FSensorColumns,
        FSensorShowCurrent, FSensorShowMin, FSensorShowMax, FSensorShowAvg, FSensorAvgWindowMs,
        FSensorShowLimits, FSensorShowAlarms, FSensorShowUnavailable, FSensorShowUnverified,
        FResetSensorMetricsKey, FFpsMetricOptions);
      if FFpsMetricOptions <> '' then
        FForm.fpsavgCheckBox.Checked := True;
      FFpsOnly := False;
      SyncSensorQuickControls;
      SyncHudSectionToggles;
      SaveMangoHudConfig;
    end;
  finally
    Dialog.Free;
  end;
end;

procedure TMangoHudUiHelper.InitMetricsTab;
// Fully code-driven layout: every control is reparented directly to its card
// TPanel (no TGroupBox involved).  The card's PerfCardPaint reliably fills
// CARD_BG everywhere, solving the Qt6 GroupBox background rendering issue.
const
  CARD_BG  = $002E1E1A;  // rgb(28, 33, 52) — Option B blue-gray
  OUTER_BG = $00281A16;  // navy bg
  WHITE    = clWhite;
  HDR      = 34;   // accent bar (3px) + title label area

  procedure MakeCard(out Card: TPanel; out TitleLbl: TLabel; const ATitle: string);
  var
    Lbl: TLabel;
  begin
    with FForm do
    begin
      Card := TPanel.Create(FForm);
      Card.Parent  := FMtBgPanel;
      Card.Caption := '';
      Card.OnPaint := @SubCardPaint;
      Lbl := TLabel.Create(Card);
      Lbl.Parent   := Card;
      StyleMainCard(Card, Lbl, ATitle);
      TitleLbl := Lbl;
    end;
  end;

  procedure MakeSubSec(out Sec: TPanel; AParent: TPanel);
  begin
    Sec := TPanel.Create(FForm);
    Sec.Parent      := AParent;
    Sec.Caption     := '';
    Sec.BevelOuter  := bvNone;
    Sec.ParentColor := False;
    Sec.Color       := CARD_BG;
    Sec.OnPaint     := @FForm.SubCardPaint;
  end;

  // Reparent a control directly to a card, clearing all anchor dependencies and
  // placing it at (ALeft, ATop) relative to the card.  All controls land directly
  // on the TPanel — no GroupBox in the hierarchy.
  procedure Place(C: TControl; Card: TPanel; ALeft, ATop: Integer);
  begin
    C.AnchorSideLeft.Control   := nil;
    C.AnchorSideTop.Control    := nil;
    C.AnchorSideRight.Control  := nil;
    C.AnchorSideBottom.Control := nil;
    C.Anchors  := [akLeft, akTop];
    C.Parent   := Card;
    C.Left     := ALeft;
    C.Top      := ATop;
  end;

  function PlaceToggle(ACheckBox: TCheckBox; Card: TPanel; ALeft, ATop: Integer): TToggleSwitch;
  begin
    Result := TToggleSwitch.Create(FForm);
    Result.Parent := Card;
    Result.LinkToCheckBox(ACheckBox);
    Result.Left   := ALeft;
    Result.Top    := ATop;
    Result.Height := 20;
    Result.Width  := Result.GetOptimalWidth;
    FMetricsToggles.Add(Result);
  end;

  procedure DarkCheck(C: TCheckBox);
  begin
    C.ParentColor := True;
    C.Font.Color  := WHITE;
    C.Font.Size   := 9;
  end;

  procedure DarkSectLbl(L: TLabel);
  begin
    L.Font.Color  := clWhite;
    L.Font.Size   := 9;
    L.Font.Style  := [fsBold];
    L.Transparent := True;
  end;

begin
  with FForm do
  begin
  // ── Scroll container fills the tab ──────────────────────────────────────
  FMtScrollBox := TScrollBox.Create(FForm);
  FMtScrollBox.Parent      := metricsTabSheet;
  FMtScrollBox.Align       := alClient;
  FMtScrollBox.AutoScroll  := False;
  FMtScrollBox.BorderStyle := bsNone;
  FMtScrollBox.HorzScrollBar.Visible := False;
  FMtScrollBox.HorzScrollBar.Range   := 0;
  FMtScrollBox.VertScrollBar.Visible := False;
  FMtScrollBox.VertScrollBar.Range   := 0;
  FMtScrollBox.Color       := RGBToColor(22, 26, 40);
  FMtScrollBox.ParentColor := False;
  ApplyModernScrollBarStylesheet(FMtScrollBox);
  FMtScrollBox.OnResize := @MtScrollBoxResize;

  FMtBgPanel := TPanel.Create(FForm);
  FMtBgPanel.Parent     := FMtScrollBox;
  FMtBgPanel.BevelOuter := bvNone;
  FMtBgPanel.Color      := RGBToColor(22, 26, 40);
  FMtBgPanel.OnPaint    := @FForm.PresetsWrapperPaint;
  FMtBgPanel.Caption    := '';
  FMtBgPanel.Left       := 0;
  FMtBgPanel.Top        := 0;
  FMtBgPanel.Width      := FMtScrollBox.ClientWidth;
  FMtBgPanel.Height     := 600;

  // ── Card 0: GPU Metrics ─────────────────────────────────────────────────
  // All Y values = LFM position + HDR (34) to offset below the card header.
  MakeCard(FMtGpuCard, FGpuTitleLbl, 'GPU Metrics');

  // Thematic sub-cards
  MakeSubSec(FGpuCoreSec,    FMtGpuCard);
  MakeSubSec(FGpuThermalSec, FMtGpuCard);
  MakeSubSec(FGpuPowerSec,   FMtGpuCard);
  MakeSubSec(FGpuInfoSec,    FMtGpuCard);

  mainmetricLabel.Caption := 'Core & Telemetry';
  gputempLabel.Caption    := 'Thermals & Cooling';
  gpupowerLabel.Caption   := 'Power & Energy';
  gpuinfoLabel.Caption    := 'Hardware & Drivers';
  mainmetricLabel.ShowAccelChar := False;
  gputempLabel.ShowAccelChar    := False;
  gpupowerLabel.ShowAccelChar   := False;
  gpuinfoLabel.ShowAccelChar    := False;

  // GPU HUD name controls in the card header
  Place(gpuColorButton, FMtGpuCard, 0, 0);
  gpuColorButton.Color    := CARD_BG;
  gpuColorButton.ShowHint := True;

  Place(gpunameEdit, FMtGpuCard, 0, 0);
  gpunameEdit.Color      := CARD_BG;
  gpunameEdit.Font.Color := WHITE;
  gpunameEdit.Font.Size  := 9;
  gpunameEdit.TextHint   := 'Default (GPU)';
  gpunameEdit.ShowHint   := True;

  // Section: Main metrics (label Top=56, controls Top=77/99)
  Place(mainmetricLabel,     FMtGpuCard, 11,  56 + HDR);
  FgpuavgloadToggle   := PlaceToggle(gpuavgloadCheckBox, FMtGpuCard, 11, 77 + HDR);
  FgpuavgloadToggle.HasGraphButton := True;
  FgpuavgloadToggle.OnGraphClick   := @MetricGraphClick;
  FgpuloadcolorToggle := PlaceToggle(gpuloadcolorCheckBox, FMtGpuCard, 120, 77 + HDR);
  Place(gpuload1ColorButton, FMtGpuCard, 120, 99 + HDR);
  Place(gpuload2ColorButton, FMtGpuCard, 150, 99 + HDR);
  Place(gpuload3ColorButton, FMtGpuCard, 181, 99 + HDR);
  FvramusageToggle    := PlaceToggle(vramusageCheckBox, FMtGpuCard, 266, 77 + HDR);
  FvramusageToggle.HasGraphButton := True;
  FvramusageToggle.OnGraphClick   := @MetricGraphClick;
  Place(vramColorButton,     FMtGpuCard, 264, 99 + HDR);
  FgpufreqToggle      := PlaceToggle(gpufreqCheckBox, FMtGpuCard, 381, 77 + HDR);
  FgpufreqToggle.HasGraphButton := True;
  FgpufreqToggle.OnGraphClick   := @MetricGraphClick;
  FgpumemfreqToggle   := PlaceToggle(gpumemfreqCheckBox, FMtGpuCard, 519, 77 + HDR);
  FgpumemfreqToggle.HasGraphButton := True;
  FgpumemfreqToggle.OnGraphClick   := @MetricGraphClick;
  DarkSectLbl(mainmetricLabel);
  gpuload1ColorButton.Color := CARD_BG;
  gpuload2ColorButton.Color := CARD_BG;
  gpuload3ColorButton.Color := CARD_BG;
  vramColorButton.Color := CARD_BG;
  gpuload1ColorButton.ShowHint := True;
  gpuload2ColorButton.ShowHint := True;
  gpuload3ColorButton.ShowHint := True;
  vramColorButton.ShowHint := True;

  // Section: Temperature (label Top=113, controls Top=134)
  Place(gputempLabel,        FMtGpuCard, 11,  113 + HDR);
  FgputempToggle     := PlaceToggle(gputempCheckBox, FMtGpuCard, 11, 134 + HDR);
  FgputempToggle.HasGraphButton := True;
  FgputempToggle.OnGraphClick   := @MetricGraphClick;
  FgpumemtempToggle  := PlaceToggle(gpumemtempCheckBox, FMtGpuCard, 120, 134 + HDR);
  FgpujunctempToggle := PlaceToggle(gpujunctempCheckBox, FMtGpuCard, 266, 134 + HDR);
  FgpufanToggle      := PlaceToggle(gpufanCheckBox, FMtGpuCard, 381, 134 + HDR);
  DarkSectLbl(gputempLabel);

  // Section: Power (label Top=170, controls Top=191/213)
  Place(gpupowerLabel,           FMtGpuCard, 11,  170 + HDR);
  FgpupowerToggle           := PlaceToggle(gpupowerCheckBox, FMtGpuCard, 11, 191 + HDR);
  FgpuvoltageToggle         := PlaceToggle(gpuvoltageCheckBox, FMtGpuCard, 120, 191 + HDR);
  FgputhrottlingToggle      := PlaceToggle(gputhrottlingCheckBox, FMtGpuCard, 266, 191 + HDR);
  FgputhrottlinggraphToggle := PlaceToggle(gputhrottlinggraphCheckBox, FMtGpuCard, 381, 191 + HDR);
  FgpuefficiencyToggle      := PlaceToggle(gpuefficiencyCheckBox, FMtGpuCard, 519, 191 + HDR);
  FgpupowerlimitToggle      := PlaceToggle(gpupowerlimitCheckBox, FMtGpuCard, 611, 191 + HDR);
  Place(gpuframesjouleBitBtn,    FMtGpuCard, 516, 213 + HDR);
  gpuframesjouleBitBtn.ShowHint := True;
  DarkSectLbl(gpupowerLabel);

  // Section: Information (label Top=227, controls Top=248)
  Place(gpuinfoLabel,      FMtGpuCard, 11,  227 + HDR);
  FgpumodelToggle     := PlaceToggle(gpumodelCheckBox, FMtGpuCard, 11, 248 + HDR);
  FvulkandriverToggle := PlaceToggle(vulkandriverCheckBox, FMtGpuCard, 120, 248 + HDR);
  FprocvramToggle     := PlaceToggle(procvramCheckBox, FMtGpuCard, 266, 248 + HDR);
  DarkSectLbl(gpuinfoLabel);

  // ── Card 1: CPU Metrics ─────────────────────────────────────────────────
  MakeCard(FMtCpuCard, FCpuTitleLbl, 'CPU Metrics');

  // Thematic sub-cards
  MakeSubSec(FCpuCoreSec,    FMtCpuCard);
  MakeSubSec(FCpuThermalSec, FMtCpuCard);

  // ── Card 2: Memory Metrics ──────────────────────────────────────────────
  MakeCard(FMtMemCard, FMemTitleLbl, 'Memory metrics');
  FSensorButton := TButton.Create(FMtMemCard);
  FSensorButton.Parent := FMtMemCard;
  FSensorButton.Caption := 'Hardware sensors…';
  FSensorButton.OnClick := @EditHardwareSensors;

  // Thematic sub-cards
  MakeSubSec(FCpuMemSec,     FMtMemCard);
  MakeSubSec(FCpuStorageSec, FMtMemCard);
  MakeSubSec(FSensorControlSec, FMtMemCard);

  FSensorControlTitleLbl := TLabel.Create(FSensorControlSec);
  FSensorControlTitleLbl.Parent := FSensorControlSec;
  FSensorControlTitleLbl.Caption := 'Sensor Table & Live Statistics';
  FSensorControlTitleLbl.ShowAccelChar := False;
  DarkSectLbl(FSensorControlTitleLbl);

  FShowSensorsCheck := TCheckBox.Create(FForm);
  FShowSensorsCheck.Name := 'showsensorsCheckBox';
  FShowSensorsCheck.Parent := FSensorControlSec;
  FShowSensorsCheck.Caption := 'Show Sensor Table';
  FShowSensorsCheck.Checked := True;
  FShowSensorsToggle := PlaceToggle(FShowSensorsCheck, FSensorControlSec, 12, 34);
  FShowSensorsToggle.OnChange := @ShowSensorsToggleChange;

  FSensorCurQuickCheck := TCheckBox.Create(FSensorControlSec);
  FSensorCurQuickCheck.Parent := FSensorControlSec;
  FSensorCurQuickCheck.Caption := 'Cur';
  FSensorCurQuickCheck.Checked := FSensorShowCurrent;
  FSensorCurQuickCheck.Hint := 'Show Current column in native sensor table';
  FSensorCurQuickCheck.ShowHint := True;
  FSensorCurQuickCheck.OnClick := @SensorQuickStatCheckChange;
  FSensorCurQuickCheck.OnChange := @SensorQuickStatCheckChange;
  DarkCheck(FSensorCurQuickCheck);

  FSensorMinQuickCheck := TCheckBox.Create(FSensorControlSec);
  FSensorMinQuickCheck.Parent := FSensorControlSec;
  FSensorMinQuickCheck.Caption := 'Min';
  FSensorMinQuickCheck.Checked := FSensorShowMin;
  FSensorMinQuickCheck.Hint := 'Show Minimum column in native sensor table';
  FSensorMinQuickCheck.ShowHint := True;
  FSensorMinQuickCheck.OnClick := @SensorQuickStatCheckChange;
  FSensorMinQuickCheck.OnChange := @SensorQuickStatCheckChange;
  DarkCheck(FSensorMinQuickCheck);

  FSensorMaxQuickCheck := TCheckBox.Create(FSensorControlSec);
  FSensorMaxQuickCheck.Parent := FSensorControlSec;
  FSensorMaxQuickCheck.Caption := 'Max';
  FSensorMaxQuickCheck.Checked := FSensorShowMax;
  FSensorMaxQuickCheck.Hint := 'Show Maximum column in native sensor table';
  FSensorMaxQuickCheck.ShowHint := True;
  FSensorMaxQuickCheck.OnClick := @SensorQuickStatCheckChange;
  FSensorMaxQuickCheck.OnChange := @SensorQuickStatCheckChange;
  DarkCheck(FSensorMaxQuickCheck);

  FSensorAvgQuickCheck := TCheckBox.Create(FSensorControlSec);
  FSensorAvgQuickCheck.Parent := FSensorControlSec;
  FSensorAvgQuickCheck.Caption := 'Avg';
  FSensorAvgQuickCheck.Checked := FSensorShowAvg;
  FSensorAvgQuickCheck.Hint := 'Show Average column in native sensor table';
  FSensorAvgQuickCheck.ShowHint := True;
  FSensorAvgQuickCheck.OnClick := @SensorQuickStatCheckChange;
  FSensorAvgQuickCheck.OnChange := @SensorQuickStatCheckChange;
  DarkCheck(FSensorAvgQuickCheck);

  FSensorDiagCheck := TCheckBox.Create(FForm);
  FSensorDiagCheck.Name := 'sensordiagCheckBox';
  FSensorDiagCheck.Parent := FSensorControlSec;
  FSensorDiagCheck.Tag := 99;
  FSensorDiagCheck.Caption := 'Diagnostics';
  FSensorDiagCheck.Checked := FSensorDiagnostics;
  FSensorDiagCheck.Hint := 'Include raw sensor status/alarm diagnostics (sensor_diagnostics)';
  FSensorDiagCheck.ShowHint := True;
  FSensorDiagToggle := PlaceToggle(FSensorDiagCheck, FSensorControlSec, 400, 34);
  FSensorDiagToggle.OnChange := @SensorDiagToggleChange;

  FResetSensorLbl := TLabel.Create(FSensorControlSec);
  FResetSensorLbl.Parent := FSensorControlSec;
  FResetSensorLbl.Caption := 'Reset:';
  FResetSensorLbl.ShowAccelChar := False;
  DarkSectLbl(FResetSensorLbl);

  FResetSensorEdit := TEdit.Create(FSensorControlSec);
  FResetSensorEdit.Parent := FSensorControlSec;
  FResetSensorEdit.TextHint := 'Shift_R+F8';
  FResetSensorEdit.Hint := 'Hotkey to reset sensor Min/Max/Avg & session metrics (reset_sensor_metrics)';
  FResetSensorEdit.ShowHint := True;
  FResetSensorEdit.OnChange := @ResetSensorEditChange;

  FResetSensorCaptureBtn := TBitBtn.Create(FSensorControlSec);
  FResetSensorCaptureBtn.Parent := FSensorControlSec;
  FResetSensorCaptureBtn.Tag := 8;
  FResetSensorCaptureBtn.Cursor := crHandPoint;
  FResetSensorCaptureBtn.Caption := '⌨ None';
  FResetSensorCaptureBtn.Hint := 'Capture keybind to reset sensor Min/Max/Avg stats';
  FResetSensorCaptureBtn.ShowHint := True;
  FResetSensorCaptureBtn.OnClick := @FForm.CaptureBtnClick;

  cpumainmetricsLabel.Caption := 'Processor Core & Freq';
  cputempLabel.Caption        := 'CPU Thermals & Power';
  memLabel.Caption            := 'Memory & Swap';
  FStorageLabel := TLabel.Create(FCpuStorageSec);
  FStorageLabel.Parent := FCpuStorageSec;
  FStorageLabel.Caption := 'Storage & Disk IO';
  DarkSectLbl(FStorageLabel);
  cpumainmetricsLabel.ShowAccelChar := False;
  cputempLabel.ShowAccelChar        := False;
  memLabel.ShowAccelChar            := False;
  FStorageLabel.ShowAccelChar       := False;

  // CPU HUD name controls in the card header
  Place(cpuColorButton, FMtCpuCard, 0, 0);
  cpuColorButton.Color    := CARD_BG;
  cpuColorButton.ShowHint := True;

  Place(cpunameEdit, FMtCpuCard, 0, 0);
  cpunameEdit.Color      := CARD_BG;
  cpunameEdit.Font.Color := WHITE;
  cpunameEdit.Font.Size  := 9;
  cpunameEdit.TextHint   := 'Default (CPU)';
  cpunameEdit.ShowHint   := True;

  // Section: Main metrics (label Top=45, controls Top=66/88)
  Place(cpumainmetricsLabel, FMtCpuCard, 11,  45 + HDR);
  FcpuavgloadToggle   := PlaceToggle(cpuavgloadCheckBox, FMtCpuCard, 11, 66 + HDR);
  FcpuavgloadToggle.HasGraphButton := True;
  FcpuavgloadToggle.OnGraphClick   := @MetricGraphClick;
  FcpuloadcolorToggle := PlaceToggle(cpuloadcolorCheckBox, FMtCpuCard, 120, 66 + HDR);
  Place(cpuload1ColorButton, FMtCpuCard, 120, 88 + HDR);
  Place(cpuload2ColorButton, FMtCpuCard, 150, 88 + HDR);
  Place(cpuload3ColorButton, FMtCpuCard, 181, 88 + HDR);
  FcpuloadcoreToggle  := PlaceToggle(cpuloadcoreCheckBox, FMtCpuCard, 266, 66 + HDR);
  Place(coreloadtypeBitBtn,  FMtCpuCard, 264, 88 + HDR);
  coreloadtypeBitBtn.Images   := nil;
  coreloadtypeBitBtn.ShowHint := True;
  FcpufreqToggle      := PlaceToggle(cpufreqCheckBox, FMtCpuCard, 382, 66 + HDR);
  FcpucoretypeToggle  := PlaceToggle(cpucoretypeCheckBox, FMtCpuCard, 516, 66 + HDR);
  DarkSectLbl(cpumainmetricsLabel);
  cpuload1ColorButton.Color := CARD_BG;
  cpuload2ColorButton.Color := CARD_BG;
  cpuload3ColorButton.Color := CARD_BG;
  cpuload1ColorButton.ShowHint := True;
  cpuload2ColorButton.ShowHint := True;
  cpuload3ColorButton.ShowHint := True;
  coreloadtypeBitBtn.Font.Color := WHITE;

  // Section: Temperature / Power (label Top=113, controls Top=134/156)
  Place(cputempLabel,      FMtCpuCard, 11,  113 + HDR);
  FcputempToggle      := PlaceToggle(cputempCheckBox, FMtCpuCard, 11, 134 + HDR);
  FcputempToggle.HasGraphButton := True;
  FcputempToggle.OnGraphClick   := @MetricGraphClick;
  FcpupowerToggle     := PlaceToggle(cpupowerCheckBox, FMtCpuCard, 120, 134 + HDR);
  Place(intelpowerfixBitBtn,FMtCpuCard,213, 135 + HDR);
  FcpuefficiencyToggle:= PlaceToggle(cpuefficiencyCheckBox, FMtCpuCard, 266, 134 + HDR);
  FramtempToggle      := PlaceToggle(ramtempCheckBox, FMtCpuCard, 382, 134 + HDR);
  Place(cpuframesjouleBitBtn,FMtCpuCard,263,156 + HDR);
  cpuframesjouleBitBtn.ShowHint := True;
  DarkSectLbl(cputempLabel);
  intelpowerfixBitBtn.Font.Color  := WHITE;

  // Section: Memory / IO (label Top=181, controls Top=202/224)
  Place(memLabel,          FMtCpuCard, 11,  181 + HDR);
  FramusageToggle  := PlaceToggle(ramusageCheckBox, FMtCpuCard, 11, 202 + HDR);
  FramusageToggle.HasGraphButton := True;
  FramusageToggle.OnGraphClick   := @MetricGraphClick;
  FdiskioToggle    := PlaceToggle(diskioCheckBox, FMtCpuCard, 120, 202 + HDR);
  FprocmemToggle   := PlaceToggle(procmemCheckBox, FMtCpuCard, 266, 202 + HDR);
  FswapusageToggle := PlaceToggle(swapusageCheckBox, FMtCpuCard, 382, 202 + HDR);
  Place(ramColorButton,    FMtCpuCard, 5,   224 + HDR);
  Place(iordrwColorButton, FMtCpuCard, 114, 224 + HDR);
  DarkSectLbl(memLabel);
  ramColorButton.Color    := CARD_BG;
  iordrwColorButton.Color := CARD_BG;
  ramColorButton.ShowHint    := True;
  iordrwColorButton.ShowHint := True;

  // ── Reparent controls into their thematic sub-cards ─────────────────────
  mainmetricLabel.Parent       := FGpuCoreSec;
  FgpuavgloadToggle.Parent     := FGpuCoreSec;
  FgpuloadcolorToggle.Parent   := FGpuCoreSec;
  gpuload1ColorButton.Parent   := FGpuCoreSec;
  gpuload2ColorButton.Parent   := FGpuCoreSec;
  gpuload3ColorButton.Parent   := FGpuCoreSec;
  FvramusageToggle.Parent      := FGpuCoreSec;
  vramColorButton.Parent       := FGpuCoreSec;
  FgpufreqToggle.Parent        := FGpuCoreSec;
  FgpumemfreqToggle.Parent     := FGpuCoreSec;
  FprocvramToggle.Parent       := FGpuCoreSec;

  gputempLabel.Parent          := FGpuThermalSec;
  FgputempToggle.Parent        := FGpuThermalSec;
  FgpumemtempToggle.Parent     := FGpuThermalSec;
  FgpujunctempToggle.Parent    := FGpuThermalSec;
  FgpufanToggle.Parent         := FGpuThermalSec;
  FgputhrottlingToggle.Parent  := FGpuThermalSec;
  FgputhrottlinggraphToggle.Parent := FGpuThermalSec;

  gpupowerLabel.Parent         := FGpuPowerSec;
  FgpupowerToggle.Parent       := FGpuPowerSec;
  FgpuvoltageToggle.Parent     := FGpuPowerSec;
  FgpuefficiencyToggle.Parent  := FGpuPowerSec;
  gpuframesjouleBitBtn.Parent  := FGpuPowerSec;
  FgpupowerlimitToggle.Parent  := FGpuPowerSec;

  gpuinfoLabel.Parent          := FGpuInfoSec;
  FgpumodelToggle.Parent       := FGpuInfoSec;
  FvulkandriverToggle.Parent   := FGpuInfoSec;

  cpumainmetricsLabel.Parent   := FCpuCoreSec;
  FcpuavgloadToggle.Parent     := FCpuCoreSec;
  FcpuloadcolorToggle.Parent   := FCpuCoreSec;
  cpuload1ColorButton.Parent   := FCpuCoreSec;
  cpuload2ColorButton.Parent   := FCpuCoreSec;
  cpuload3ColorButton.Parent   := FCpuCoreSec;
  FcpuloadcoreToggle.Parent    := FCpuCoreSec;
  coreloadtypeBitBtn.Parent    := FCpuCoreSec;
  FcpufreqToggle.Parent        := FCpuCoreSec;
  FcpucoretypeToggle.Parent    := FCpuCoreSec;

  cputempLabel.Parent          := FCpuThermalSec;
  FcputempToggle.Parent        := FCpuThermalSec;
  FcpupowerToggle.Parent       := FCpuThermalSec;
  intelpowerfixBitBtn.Parent   := FCpuThermalSec;
  FcpuefficiencyToggle.Parent  := FCpuThermalSec;
  cpuframesjouleBitBtn.Parent  := FCpuThermalSec;

  memLabel.Parent              := FCpuMemSec;
  FramusageToggle.Parent       := FCpuMemSec;
  ramColorButton.Parent        := FCpuMemSec;
  FramtempToggle.Parent        := FCpuMemSec;
  FprocmemToggle.Parent        := FCpuMemSec;
  FswapusageToggle.Parent      := FCpuMemSec;

  FdiskioToggle.Parent         := FCpuStorageSec;
  iordrwColorButton.Parent     := FCpuStorageSec;
  end;

  // Apply the initial theme so the tab is styled from the first paint
  UpdateMetricsCardTheme;
end;


procedure TMangoHudUiHelper.RefreshFormatPills;
begin
  with FForm do
  begin
    if Assigned(coreloadtypeBitBtn) then
    begin
      SetSegmentedPillGlyph(coreloadtypeBitBtn, '%', 'Bars', IfThen(coreloadtypeBitBtn.ImageIndex = 7, 1, 0));
      StyleSegmentedFormatBtn(coreloadtypeBitBtn);
    end;
    if Assigned(gpuframesjouleBitBtn) then
    begin
      SetSegmentedPillGlyph(gpuframesjouleBitBtn, 'F/J', 'J/F', IfThen(gpuframesjouleBitBtn.Tag = 1, 1, 0));
      StyleSegmentedFormatBtn(gpuframesjouleBitBtn);
    end;
    if Assigned(cpuframesjouleBitBtn) then
    begin
      SetSegmentedPillGlyph(cpuframesjouleBitBtn, 'F/J', 'J/F', IfThen(cpuframesjouleBitBtn.Tag = 1, 1, 0));
      StyleSegmentedFormatBtn(cpuframesjouleBitBtn);
    end;
    if Assigned(fpsavgBitBtn) then
    begin
      SetSegmentedPillGlyph(fpsavgBitBtn, '1% low', '0.1% low', IfThen(fpsavgBitBtn.ImageIndex = 10, 1, 0));
      StyleSegmentedFormatBtn(fpsavgBitBtn);
      fpsavgBitBtn.Width  := fpsavgBitBtn.Glyph.Width + 24;
      fpsavgBitBtn.Height := 22;
      fpsavgBitBtn.ShowHint := True;
    end;
    if Assigned(frametimetypeBitBtn) then
    begin
      SetSegmentedPillGlyph(frametimetypeBitBtn, 'Curve', 'Histogram', IfThen(frametimetypeBitBtn.ImageIndex = 7, 1, 0));
      StyleSegmentedFormatBtn(frametimetypeBitBtn);
      frametimetypeBitBtn.Width  := frametimetypeBitBtn.Glyph.Width + 24;
      frametimetypeBitBtn.Height := 22;
      frametimetypeBitBtn.ShowHint := True;
    end;
    if Assigned(FExtTempPillBtn) then
    begin
      SetSegmentedPillGlyph(FExtTempPillBtn, '°C', '°F', IfThen(fahrenheitCheckBox.Checked, 1, 0));
      StyleSegmentedFormatBtn(FExtTempPillBtn);
      FExtTempPillBtn.Width  := FExtTempPillBtn.Glyph.Width + 24;
      FExtTempPillBtn.Height := 22;
      FExtTempPillBtn.ShowHint := True;
      FExtTempPillBtn.Hint := 'Temperature display unit (°C / °F)';
    end;
  end;
end;

procedure TMangoHudUiHelper.UpdateMetricsCardTheme;
var
  TextColor, TitleColor: TColor;
  SS: WideString;

  procedure ApplySectLabel(L: TLabel; AColor: TColor);
  begin
    if not Assigned(L) then Exit;
    L.Font.Color  := AColor;
    L.Font.Style  := [fsBold];
    L.Transparent := True;
  end;

  procedure ApplyNameEdit(E: TEdit);
  begin
    if not Assigned(E) then Exit;
    E.Font.Color := TextColor;
    if CurrentTheme = tmLight then
      E.Color := clWhite
    else
      E.Color := RGBToColor(38, 46, 72);
    if E.HandleAllocated then
      QWidget_setStyleSheet(TQtWidget(E.Handle).Widget, @SS);
  end;

begin
  with FForm do
  begin
  if not Assigned(FMtGpuCard) and not Assigned(FMtCpuCard) and not Assigned(FMtMemCard) then Exit;

  if CurrentTheme = tmLight then
  begin
    TextColor  := LightTextColor;
    TitleColor := LightTextColor;
  end
  else
  begin
    TextColor  := DarkTextColor;
    TitleColor := clWhite;
  end;

  // Card backgrounds / generic control colors first
  UpdateGenericCardTheme(FMtGpuCard);
  UpdateGenericCardTheme(FMtCpuCard);
  UpdateGenericCardTheme(FMtMemCard);

  // Thematic sub-cards and their child labels / controls
  UpdateGenericCardTheme(FGpuCoreSec);
  UpdateGenericCardTheme(FGpuThermalSec);
  UpdateGenericCardTheme(FGpuPowerSec);
  UpdateGenericCardTheme(FGpuInfoSec);
  UpdateGenericCardTheme(FCpuCoreSec);
  UpdateGenericCardTheme(FCpuThermalSec);
  UpdateGenericCardTheme(FCpuMemSec);
  UpdateGenericCardTheme(FCpuStorageSec);
  UpdateGenericCardTheme(FSensorControlSec);

  // Force QLineEdit stylesheet — KDE/Breeze ignores LCL Color/Font.Color
  if CurrentTheme = tmLight then
    SS := 'QLineEdit { background-color: rgb(245,245,245); color: rgb(0,0,0); border: 1px solid rgb(210,215,225); border-radius: 6px; padding: 2px 6px; }' +
          'QLineEdit:hover { border: 1px solid rgb(160,175,200); }' +
          'QLineEdit:focus { border: 1px solid rgb(48,120,200); }'
  else
    SS := 'QLineEdit { background-color: rgb(38,46,72); color: rgb(255,255,255); border: 1px solid rgb(55,70,108); border-radius: 6px; padding: 2px 6px; }' +
          'QLineEdit:hover { border: 1px solid rgb(80,110,170); }' +
          'QLineEdit:focus { border: 1px solid rgb(48,190,240); }';
  ApplyNameEdit(gpunameEdit);
  ApplyNameEdit(cpunameEdit);

  // Section titles: white in dark theme, dark in light theme
  ApplySectLabel(mainmetricLabel,     TitleColor);
  ApplySectLabel(gputempLabel,        TitleColor);
  ApplySectLabel(gpupowerLabel,       TitleColor);
  ApplySectLabel(gpuinfoLabel,        TitleColor);
  ApplySectLabel(cpumainmetricsLabel, TitleColor);
  ApplySectLabel(cputempLabel,        TitleColor);
  ApplySectLabel(memLabel,            TitleColor);
  ApplySectLabel(FStorageLabel,       TitleColor);
  ApplySectLabel(FSensorControlTitleLbl, TitleColor);
  if Assigned(FSensorCurQuickCheck) then FSensorCurQuickCheck.Font.Color := TextColor;
  if Assigned(FSensorMinQuickCheck) then FSensorMinQuickCheck.Font.Color := TextColor;
  if Assigned(FSensorMaxQuickCheck) then FSensorMaxQuickCheck.Font.Color := TextColor;
  if Assigned(FSensorAvgQuickCheck) then FSensorAvgQuickCheck.Font.Color := TextColor;
  if Assigned(FResetSensorEdit) then
  begin
    FResetSensorEdit.Font.Color := TextColor;
    FResetSensorEdit.Color := IfThen(CurrentTheme = tmLight, clWhite, RGBToColor(38, 46, 72));
    if FResetSensorEdit.HandleAllocated then
      QWidget_setStyleSheet(TQtWidget(FResetSensorEdit.Handle).Widget, @SS);
  end;
  if Assigned(FResetSensorCaptureBtn) then
    StyleBitBtnTheme(FResetSensorCaptureBtn, TextColor, IfThen(CurrentTheme = tmLight, $00FFFFFF, $002E1E1A));

  // Segmented dual-pill format buttons
  RefreshFormatPills;
  end;
end;


procedure TMangoHudUiHelper.ReflowMetricsTab(AContentW: Integer);
const
  MARGIN       = 4;
  GAP          = 8;
  BASE_GPU_H   = 302;
  BASE_CPU_H   = 180;
  BASE_MEM_H   = 248;
  BASE_TOTAL_H = BASE_GPU_H + BASE_CPU_H + BASE_MEM_H; // = 730
  Col1X        = 12;
  R1Y          = 28;
  R2Y          = 56;
  R3Y          = 84;
var
  CW, SecW, Sec1Left, Sec2Left: Integer;
  Row1Top, Row2Top, ActiveGpuH, Sec1H_GPU, Sec2H_GPU: Integer;
  CpuRow1Top, ActiveCpuH, SecH_CPU: Integer;
  MemRow1Top, ActiveMemH, SecH_Mem: Integer;
  Col2X, TotalH, AvailH, ExtraH, AvailGpuSub: Integer;
  CtrlX, EditW, CapBtnW, SecCtrlW: Integer;
begin
  with FForm do
  begin
  if not Assigned(FMtScrollBox) then Exit;
  CW := FMtScrollBox.ClientWidth - 2 * MARGIN;
  if CW < 100 then Exit;

  FMtScrollBox.HorzScrollBar.Range := 0;

  // ── Sub-card grid metrics ───────────────────────────────────────────────
  SecW := (CW - 3 * GAP) div 2;
  Sec1Left := GAP;
  Sec2Left := Sec1Left + SecW + GAP;

  Row1Top    := 56;
  CpuRow1Top := 56;
  MemRow1Top := 46;

  // Dynamically expand card heights to fill the available window height
  AvailH := FMtScrollBox.ClientHeight - 2 * MARGIN - 2 * GAP;
  if AvailH > BASE_TOTAL_H then
  begin
    ExtraH := AvailH - BASE_TOTAL_H;
    ActiveGpuH := BASE_GPU_H + Round(ExtraH * 0.48);
    ActiveCpuH := BASE_CPU_H + Round(ExtraH * 0.28);
    ActiveMemH := AvailH - ActiveGpuH - ActiveCpuH;
  end
  else
  begin
    ActiveGpuH := BASE_GPU_H;
    ActiveCpuH := BASE_CPU_H;
    ActiveMemH := BASE_MEM_H;
  end;

  // Dynamically calculate sub-card heights
  AvailGpuSub := ActiveGpuH - Row1Top - GAP - 10;
  Sec1H_GPU   := AvailGpuSub div 2;
  Sec2H_GPU   := AvailGpuSub - Sec1H_GPU;
  Row2Top     := Row1Top + Sec1H_GPU + GAP;

  SecH_CPU := ActiveCpuH - CpuRow1Top - 10;
  SecH_Mem := Max(90, ActiveMemH - MemRow1Top - 108);

  TotalH := MARGIN + ActiveGpuH + GAP + ActiveCpuH + GAP + ActiveMemH + MARGIN;
  if FMtScrollBox.ClientHeight > TotalH then
    TotalH := FMtScrollBox.ClientHeight;
  FMtBgPanel.SetBounds(0, 0, FMtScrollBox.ClientWidth, TotalH);
  FMtScrollBox.VertScrollBar.Range := TotalH;
  FMtScrollBox.VertScrollBar.Visible := TotalH > FMtScrollBox.ClientHeight;

  // GPU, CPU and Memory cards
  FMtGpuCard.SetBounds(MARGIN, MARGIN, CW, ActiveGpuH);
  FMtCpuCard.SetBounds(MARGIN, MARGIN + ActiveGpuH + GAP, CW, ActiveCpuH);
  FMtMemCard.SetBounds(MARGIN, MARGIN + ActiveGpuH + GAP + ActiveCpuH + GAP, CW, ActiveMemH);

  FGpuTitleLbl.Left := 16;
  FGpuTitleLbl.Top  := 10;
  gpuColorButton.SetBounds(FGpuTitleLbl.Left + FGpuTitleLbl.Width + 10, 8, 22, 22);
  gpunameEdit.SetBounds(gpuColorButton.Left + gpuColorButton.Width + 8, 7, 185, 24);

  FCpuTitleLbl.Left := 16;
  FCpuTitleLbl.Top  := 10;
  cpuColorButton.SetBounds(FCpuTitleLbl.Left + FCpuTitleLbl.Width + 10, 8, 22, 22);
  cpunameEdit.SetBounds(cpuColorButton.Left + cpuColorButton.Width + 8, 7, 185, 24);

  FMemTitleLbl.Left := 16;
  FMemTitleLbl.Top  := 10;
  FSensorButton.SetBounds(FMemTitleLbl.Left + FMemTitleLbl.Width + 12, 6, 175, 30);

  // Position GPU sub-cards
  FGpuCoreSec.SetBounds(Sec1Left, Row1Top, SecW, Sec1H_GPU);
  FGpuThermalSec.SetBounds(Sec2Left, Row1Top, SecW, Sec1H_GPU);
  FGpuPowerSec.SetBounds(Sec1Left, Row2Top, SecW, Sec2H_GPU);
  FGpuInfoSec.SetBounds(Sec2Left, Row2Top, SecW, Sec2H_GPU);

  // Position CPU sub-cards
  FCpuCoreSec.SetBounds(Sec1Left, CpuRow1Top, SecW, SecH_CPU);
  FCpuThermalSec.SetBounds(Sec2Left, CpuRow1Top, SecW, SecH_CPU);

  // Position Memory sub-cards
  FCpuMemSec.SetBounds(Sec1Left, MemRow1Top, SecW, SecH_Mem);
  FCpuStorageSec.SetBounds(Sec2Left, MemRow1Top, SecW, SecH_Mem);
  if Assigned(FSensorControlSec) then
  begin
    FSensorControlSec.SetBounds(GAP, MemRow1Top + SecH_Mem + GAP, CW - 2 * GAP, 94);
    SecCtrlW := FSensorControlSec.ClientWidth;
    if Assigned(FSensorControlTitleLbl) then
      FSensorControlTitleLbl.SetBounds(12, 8, SecCtrlW - 24, 18);
    CtrlX := 12;
    if Assigned(FShowSensorsToggle) then
    begin
      FShowSensorsToggle.Width := FShowSensorsToggle.GetOptimalWidth;
      FShowSensorsToggle.SetBounds(CtrlX, 32, FShowSensorsToggle.Width, 20);
      CtrlX := CtrlX + FShowSensorsToggle.Width + 12;
    end;
    if Assigned(FSensorCurQuickCheck) then
    begin
      FSensorCurQuickCheck.SetBounds(CtrlX, 31, 48, 22);
      CtrlX := CtrlX + 52;
    end;
    if Assigned(FSensorMinQuickCheck) then
    begin
      FSensorMinQuickCheck.SetBounds(CtrlX, 31, 48, 22);
      CtrlX := CtrlX + 52;
    end;
    if Assigned(FSensorMaxQuickCheck) then
    begin
      FSensorMaxQuickCheck.SetBounds(CtrlX, 31, 50, 22);
      CtrlX := CtrlX + 54;
    end;
    if Assigned(FSensorAvgQuickCheck) then
    begin
      FSensorAvgQuickCheck.SetBounds(CtrlX, 31, 48, 22);
      CtrlX := CtrlX + 58;
    end;
    if Assigned(FSensorDiagToggle) then
    begin
      FSensorDiagToggle.Width := FSensorDiagToggle.GetOptimalWidth;
      FSensorDiagToggle.SetBounds(CtrlX, 32, FSensorDiagToggle.Width, 20);
    end;

    CapBtnW := 120;
    if Assigned(FResetSensorLbl) then
      FResetSensorLbl.SetBounds(12, 64, 48, 18);
    EditW := Max(120, Min(240, SecCtrlW - 12 - 48 - 6 - CapBtnW - 18));
    if Assigned(FResetSensorEdit) then
      FResetSensorEdit.SetBounds(64, 60, EditW, 26);
    if Assigned(FResetSensorCaptureBtn) then
      FResetSensorCaptureBtn.SetBounds(64 + EditW + 6, 60, CapBtnW, 26);
  end;

  // ── Controls inside sub-cards (inline secondary controls) ───────────────
  Col2X := SecW div 2 + 6;

  // FGpuCoreSec
  mainmetricLabel.SetBounds(12, 8, SecW - 24, 18);
  FgpuavgloadToggle.Left := Col1X; FgpuavgloadToggle.Top := R1Y;
  FgpufreqToggle.Left := Col2X; FgpufreqToggle.Top := R1Y;
  FgpuloadcolorToggle.Left := Col1X; FgpuloadcolorToggle.Top := R2Y;
  gpuload1ColorButton.SetBounds(Col1X + FgpuloadcolorToggle.Width + 6, R2Y, 20, 20);
  gpuload2ColorButton.SetBounds(gpuload1ColorButton.Left + 24, R2Y, 20, 20);
  gpuload3ColorButton.SetBounds(gpuload2ColorButton.Left + 24, R2Y, 20, 20);
  FgpumemfreqToggle.Left := Col2X; FgpumemfreqToggle.Top := R2Y;
  FvramusageToggle.Left := Col1X; FvramusageToggle.Top := R3Y;
  vramColorButton.SetBounds(Col1X + FvramusageToggle.Width + 6, R3Y, 20, 20);
  FprocvramToggle.Left := Col2X; FprocvramToggle.Top := R3Y;

  // FGpuThermalSec
  gputempLabel.SetBounds(12, 8, SecW - 24, 18);
  FgputempToggle.Left := Col1X; FgputempToggle.Top := R1Y;
  FgpumemtempToggle.Left := Col2X; FgpumemtempToggle.Top := R1Y;
  FgpujunctempToggle.Left := Col1X; FgpujunctempToggle.Top := R2Y;
  FgpufanToggle.Left := Col2X; FgpufanToggle.Top := R2Y;
  FgputhrottlingToggle.Left := Col1X; FgputhrottlingToggle.Top := R3Y;
  FgputhrottlinggraphToggle.Left := Col2X; FgputhrottlinggraphToggle.Top := R3Y;

  // FGpuPowerSec
  gpupowerLabel.SetBounds(12, 8, SecW - 24, 18);
  FgpupowerToggle.Left := Col1X; FgpupowerToggle.Top := R1Y;
  FgpuvoltageToggle.Left := Col2X; FgpuvoltageToggle.Top := R1Y;
  FgpupowerlimitToggle.Left := Col1X; FgpupowerlimitToggle.Top := R2Y;
  FgpuefficiencyToggle.Left := Col1X; FgpuefficiencyToggle.Top := R3Y;
  gpuframesjouleBitBtn.SetBounds(Col1X + FgpuefficiencyToggle.Width + 6, R3Y, 88, 22);

  // FGpuInfoSec
  gpuinfoLabel.SetBounds(12, 8, SecW - 24, 18);
  FgpumodelToggle.Left := Col1X; FgpumodelToggle.Top := R1Y;
  FvulkandriverToggle.Left := Col2X; FvulkandriverToggle.Top := R1Y;

  // FCpuCoreSec
  cpumainmetricsLabel.SetBounds(12, 8, SecW - 24, 18);
  FcpuavgloadToggle.Left := Col1X; FcpuavgloadToggle.Top := R1Y;
  FcpufreqToggle.Left := Col2X; FcpufreqToggle.Top := R1Y;
  FcpuloadcolorToggle.Left := Col1X; FcpuloadcolorToggle.Top := R2Y;
  cpuload1ColorButton.SetBounds(Col1X + FcpuloadcolorToggle.Width + 6, R2Y, 20, 20);
  cpuload2ColorButton.SetBounds(cpuload1ColorButton.Left + 24, R2Y, 20, 20);
  cpuload3ColorButton.SetBounds(cpuload2ColorButton.Left + 24, R2Y, 20, 20);
  FcpucoretypeToggle.Left := Col2X; FcpucoretypeToggle.Top := R2Y;
  FcpuloadcoreToggle.Left := Col1X; FcpuloadcoreToggle.Top := R3Y;
  coreloadtypeBitBtn.SetBounds(Col1X + FcpuloadcoreToggle.Width + 4, R3Y, 84, 22);

  // FCpuThermalSec
  cputempLabel.SetBounds(12, 8, SecW - 24, 18);
  FcputempToggle.Left := Col1X; FcputempToggle.Top := R1Y;
  FcpupowerToggle.Left := Col1X; FcpupowerToggle.Top := R2Y;
  intelpowerfixBitBtn.SetBounds(Col1X + FcpupowerToggle.Width + 4, R2Y, 105, 22);
  FcpuefficiencyToggle.Left := Col1X; FcpuefficiencyToggle.Top := R3Y;
  cpuframesjouleBitBtn.SetBounds(Col1X + FcpuefficiencyToggle.Width + 6, R3Y, 88, 22);

  // FCpuMemSec
  memLabel.SetBounds(12, 8, SecW - 24, 18);
  FramusageToggle.Left := Col1X; FramusageToggle.Top := R1Y;
  ramColorButton.SetBounds(Col1X + FramusageToggle.Width + 6, R1Y, 20, 20);
  FramtempToggle.Left := Col2X; FramtempToggle.Top := R1Y;
  FprocmemToggle.Left := Col1X; FprocmemToggle.Top := R2Y;
  FswapusageToggle.Left := Col2X; FswapusageToggle.Top := R2Y;

  // FCpuStorageSec
  if Assigned(FStorageLabel) then
    FStorageLabel.SetBounds(12, 8, SecW - 24, 18);
  FdiskioToggle.Left := Col1X; FdiskioToggle.Top := R1Y;
  iordrwColorButton.SetBounds(Col1X + FdiskioToggle.Width + 6, R1Y, 20, 20);
  end;
end;

procedure TMangoHudUiHelper.MtScrollBoxResize(Sender: TObject);
begin
  if Assigned(FForm.FMtScrollBox) then
    ReflowMetricsTab(FForm.FMtScrollBox.ClientWidth);
end;

procedure TMangoHudUiHelper.SyncMetricsToggles;
var
  i: Integer;
begin
  if Assigned(FMetricsToggles) then
    for i := 0 to FMetricsToggles.Count - 1 do
      TToggleSwitch(FMetricsToggles[i]).SyncFromLinked;
  SyncSensorQuickControls;
end;

procedure TMangoHudUiHelper.MetricGraphClick(Sender: TObject);
begin
  SaveMangoHudConfig;
  if Assigned(FForm.FFloatingToast) then
    FForm.FFloatingToast.ShowToast('Settings saved');
end;

procedure TMangoHudUiHelper.InitExtrasTab;
// Fully code-driven layout matching the Metrics tab pattern.
const
  CARD_BG  = $002E1E1A;  // rgb(28, 33, 52) — Option B
  OUTER_BG = $00281A16;
  WHITE    = clWhite;
  HDR      = 34;

var
  TextColor: TColor;
  SS: WideString;

  procedure MakeCard(out Card: TPanel; out TitleLbl: TLabel; const ATitle: string);
  var
    Lbl: TLabel;
  begin
    with FForm do
    begin
      Card := TPanel.Create(FForm);
      Card.Parent  := FExtBgPanel;
      Card.Caption := '';
      Card.OnPaint := @SubCardPaint;
      Lbl := TLabel.Create(Card);
      Lbl.Parent   := Card;
      StyleMainCard(Card, Lbl, ATitle);
      TitleLbl := Lbl;
    end;
  end;

  procedure MakeSubSec(out Sec: TPanel; AParent: TPanel);
  begin
    Sec := TPanel.Create(FForm);
    Sec.Parent      := AParent;
    Sec.Caption     := '';
    Sec.BevelOuter  := bvNone;
    Sec.ParentColor := False;
    Sec.Color       := CARD_BG;
    Sec.OnPaint     := @FForm.SubCardPaint;
  end;

  procedure Place(C: TControl; Card: TPanel; ALeft, ATop: Integer);
  begin
    C.AnchorSideLeft.Control   := nil;
    C.AnchorSideTop.Control    := nil;
    C.AnchorSideRight.Control  := nil;
    C.AnchorSideBottom.Control := nil;
    C.Anchors := [akLeft, akTop];
    C.Parent  := Card;
    C.Left    := ALeft;
    C.Top     := ATop;
  end;

  function PlaceExtToggle(ACheckBox: TCheckBox; Card: TPanel; ALeft, ATop: Integer): TToggleSwitch;
  begin
    Result := TToggleSwitch.Create(FForm);
    Result.Parent := Card;
    Result.LinkToCheckBox(ACheckBox);
    Result.Left   := ALeft;
    Result.Top    := ATop;
    Result.Height := 20;
    Result.Width  := Result.GetOptimalWidth;
    FExtrasToggles.Add(Result);
  end;

  procedure DarkCheck(C: TCheckBox);
  begin
    C.ParentColor := True;
    C.Font.Color  := WHITE;
    C.Font.Size   := 9;
  end;

  procedure DarkLabel(L: TLabel);
  begin
    if L = nil then Exit;
    L.Font.Color  := IfThen(CurrentTheme = tmLight, LightTextColor, clWhite);
    L.Font.Style  := [fsBold];
    L.Transparent := True;
  end;

begin
  with FForm do
  begin
  TextColor := IfThen(CurrentTheme = tmLight, LightTextColor, DarkTextColor);
  FExtScrollBox := TScrollBox.Create(FForm);
  FExtScrollBox.Parent      := extrasTabSheet;
  FExtScrollBox.Align       := alClient;
  FExtScrollBox.AutoScroll  := False;
  FExtScrollBox.BorderStyle := bsNone;
  FExtScrollBox.HorzScrollBar.Visible := False;
  FExtScrollBox.HorzScrollBar.Range   := 0;
  FExtScrollBox.VertScrollBar.Visible := False;
  FExtScrollBox.VertScrollBar.Range   := 0;
  FExtScrollBox.Color       := RGBToColor(22, 26, 40);
  FExtScrollBox.ParentColor := False;
  ApplyModernScrollBarStylesheet(FExtScrollBox);
  FExtScrollBox.OnResize    := @ExtScrollBoxResize;

  FExtBgPanel := TPanel.Create(FForm);
  FExtBgPanel.Parent      := FExtScrollBox;
  FExtBgPanel.BevelOuter  := bvNone;
  FExtBgPanel.BorderStyle := bsNone;
  FExtBgPanel.Color       := RGBToColor(22, 26, 40);
  FExtBgPanel.OnPaint     := @FForm.PresetsWrapperPaint;
  FExtBgPanel.Caption     := '';

  // ── Card 1: System & Environment ───────────────────────────────────────
  MakeCard(FExtSysCard, FExtSysTitleLbl, 'System & Environment');
  FExtSysTitleLbl.ShowAccelChar := False;

  MakeSubSec(FExtHudSectionsSec, FExtSysCard);
  FExtHudSectionsLbl := TLabel.Create(FExtHudSectionsSec);
  FExtHudSectionsLbl.Parent := FExtHudSectionsSec;
  FExtHudSectionsLbl.Caption := 'HUD Visibility & Bottom Info Block';
  FExtHudSectionsLbl.ShowAccelChar := False;
  DarkLabel(FExtHudSectionsLbl);

  FSectionClassicCheck := TCheckBox.Create(FForm);
  FSectionClassicCheck.Parent := FExtHudSectionsSec;
  FSectionClassicCheck.Tag := 99;
  FSectionClassicCheck.Caption := 'Classic HUD';
  FSectionClassicToggle := PlaceExtToggle(FSectionClassicCheck, FExtHudSectionsSec, 12, 30);
  FSectionClassicToggle.OnChange := @HudSectionToggleChange;

  FSectionSensorsCheck := TCheckBox.Create(FForm);
  FSectionSensorsCheck.Parent := FExtHudSectionsSec;
  FSectionSensorsCheck.Tag := 99;
  FSectionSensorsCheck.Caption := 'Sensor Table';
  FSectionSensorsToggle := PlaceExtToggle(FSectionSensorsCheck, FExtHudSectionsSec, 140, 30);
  FSectionSensorsToggle.OnChange := @HudSectionToggleChange;

  FSectionFpsCheck := TCheckBox.Create(FForm);
  FSectionFpsCheck.Parent := FExtHudSectionsSec;
  FSectionFpsCheck.Tag := 99;
  FSectionFpsCheck.Caption := 'FPS';
  FSectionFpsToggle := PlaceExtToggle(FSectionFpsCheck, FExtHudSectionsSec, 270, 30);
  FSectionFpsToggle.OnChange := @HudSectionToggleChange;

  FSectionFrametimeCheck := TCheckBox.Create(FForm);
  FSectionFrametimeCheck.Parent := FExtHudSectionsSec;
  FSectionFrametimeCheck.Tag := 99;
  FSectionFrametimeCheck.Caption := 'Frametime Graph';
  FSectionFrametimeToggle := PlaceExtToggle(FSectionFrametimeCheck, FExtHudSectionsSec, 360, 30);
  FSectionFrametimeToggle.OnChange := @HudSectionToggleChange;

  FSectionBottomInfoCheck := TCheckBox.Create(FForm);
  FSectionBottomInfoCheck.Parent := FExtHudSectionsSec;
  FSectionBottomInfoCheck.Tag := 99;
  FSectionBottomInfoCheck.Caption := 'Bottom Info Block';
  FSectionBottomInfoToggle := PlaceExtToggle(FSectionBottomInfoCheck, FExtHudSectionsSec, 510, 30);
  FSectionBottomInfoToggle.OnChange := @HudSectionToggleChange;

  MakeSubSec(FExtPlatformSec, FExtSysCard);
  MakeSubSec(FExtWineSec, FExtSysCard);
  MakeSubSec(FExtGamingSec, FExtSysCard);
  MakeSubSec(FExtSessionSec, FExtSysCard);
  Self.FExtPlatformSec := FExtPlatformSec;
  Self.FExtWineSec := FExtWineSec;
  Self.FExtGamingSec := FExtGamingSec;
  Self.FExtSessionSec := FExtSessionSec;

  // Platform & Display
  systemLabel.Caption := 'Platform & Display';
  Place(systemLabel, FExtPlatformSec, 12, 8);
  systemLabel.ShowAccelChar := False;
  DarkLabel(systemLabel);
  FdistroinfoToggle    := PlaceExtToggle(distroinfoCheckBox,    FExtPlatformSec, 12,  34);
  FdisplayserverToggle := PlaceExtToggle(displayserverCheckBox, FExtPlatformSec, 160, 34);
  FarchToggle          := PlaceExtToggle(archCheckBox,          FExtPlatformSec, 12,  64);
  FresolutionToggle    := PlaceExtToggle(resolutionCheckBox,    FExtPlatformSec, 160, 64);
  FrefreshrateToggle   := PlaceExtToggle(refreshrateCheckBox,   FExtPlatformSec, 12,  94);
  FtimeToggle          := PlaceExtToggle(timeCheckBox,          FExtPlatformSec, 160, 94);
  FtimeToggle.OnChange := @TimeToggleChanged;

  FSessionTimerCheck := TCheckBox.Create(FForm);
  FSessionTimerCheck.Name := 'sessiontimerCheckBox';
  FSessionTimerCheck.Parent := FExtPlatformSec;
  FSessionTimerCheck.Tag := 99;
  FSessionTimerCheck.Caption := 'Session Timer';
  FSessionTimerCheck.Hint := 'Show elapsed HUD session timer (duration)';
  FSessionTimerCheck.ShowHint := True;
  FSessionTimerToggle := PlaceExtToggle(FSessionTimerCheck, FExtPlatformSec, 12, 118);
  FSessionTimerToggle.OnChange := @SessionTimerToggleChange;

  FTimeConfigBtn := TBitBtn.Create(FExtPlatformSec);
  FTimeConfigBtn.Parent := FExtPlatformSec;
  FTimeConfigBtn.Caption := '⚙';
  FTimeConfigBtn.Font.Name := 'DejaVu Sans';
  FTimeConfigBtn.Font.Size := 9;
  FTimeConfigBtn.Cursor := crHandPoint;
  FTimeConfigBtn.SetBounds(FtimeToggle.Left + FtimeToggle.Width + 4, FtimeToggle.Top, 22, 20);
  FTimeConfigBtn.Hint := 'Configure time format';
  FTimeConfigBtn.ShowHint := True;
  FTimeConfigBtn.Enabled := timeCheckBox.Checked;
  FTimeConfigBtn.OnClick := @TimeConfigBtnClick;
  StyleBitBtnTheme(FTimeConfigBtn, TextColor, CARD_BG);

  // Wine & Compatibility
  wineLabel.Caption := 'Wine & Compatibility';
  Place(wineLabel, FExtWineSec, 12, 8);
  wineLabel.ShowAccelChar := False;
  DarkLabel(wineLabel);
  FwineToggle          := PlaceExtToggle(wineCheckBox,          FExtWineSec, 12,  34);
  FengineversionToggle := PlaceExtToggle(engineversionCheckBox, FExtWineSec, 160, 34);
  FengineshortToggle   := PlaceExtToggle(engineshortCheckBox,   FExtWineSec, 12,  64);
  FwinesyncToggle      := PlaceExtToggle(winesyncCheckBox,      FExtWineSec, 160, 64);
  FdxapiToggle         := PlaceExtToggle(dxapiCheckBox,         FExtWineSec, 12,  94);
  FfexstatsToggle      := PlaceExtToggle(fexstatsCheckBox,      FExtWineSec, 160, 94);
  Place(wineColorButton, FExtWineSec, 0, 34);
  wineColorButton.Color := CARD_BG;
  wineColorButton.ShowHint := True;
  wineColorButton.Hint := 'Wine label color';
  Place(engineColorButton, FExtWineSec, 0, 34);
  engineColorButton.Color := CARD_BG;
  engineColorButton.ShowHint := True;
  engineColorButton.Hint := 'Engine label color';

  // Gaming & Integrations
  optionsLabel.Caption := 'Gaming & Integrations';
  Place(optionsLabel, FExtGamingSec, 12, 8);
  optionsLabel.ShowAccelChar := False;
  DarkLabel(optionsLabel);
  FhudversionToggle     := PlaceExtToggle(hudversionCheckBox,     FExtGamingSec, 12,  34);
  FgamemodestatusToggle := PlaceExtToggle(gamemodestatusCheckBox, FExtGamingSec, 160, 34);
  FvkbasaltstatusToggle := PlaceExtToggle(vkbasaltstatusCheckBox, FExtGamingSec, 12,  64);
  FfcatToggle           := PlaceExtToggle(fcatCheckBox,           FExtGamingSec, 160, 64);
  FfsrToggle            := PlaceExtToggle(fsrCheckBox,            FExtGamingSec, 12,  94);
  FhdrToggle            := PlaceExtToggle(hdrCheckBox,            FExtGamingSec, 160, 94);

  // Hardware & Session
  batteryLabel.Caption := 'Hardware & Session';
  Place(batteryLabel, FExtSessionSec, 12, 8);
  batteryLabel.ShowAccelChar := False;
  DarkLabel(batteryLabel);
  batteryCheckBox.Caption     := 'Battery %';
  batterywattCheckBox.Caption := 'Battery Wattage';
  batterytimeCheckBox.Caption := 'Battery Time';
  deviceCheckBox.Caption      := 'Battery Devices';
  FbatteryToggle     := PlaceExtToggle(batteryCheckBox,     FExtSessionSec, 12,  30);
  FbatterywattToggle := PlaceExtToggle(batterywattCheckBox, FExtSessionSec, 12,  58);
  FbatterytimeToggle := PlaceExtToggle(batterytimeCheckBox, FExtSessionSec, 12,  86);
  FdeviceToggle      := PlaceExtToggle(deviceCheckBox,      FExtSessionSec, 12,  114);
  Place(batteryColorButton, FExtSessionSec, 0, 30);
  batteryColorButton.Color := CARD_BG;
  batteryColorButton.ShowHint := True;
  batteryColorButton.Hint := 'Battery label color';

  FmediaToggle := PlaceExtToggle(mediaCheckBox, FExtSessionSec, 160, 30);
  Place(mediaColorButton, FExtSessionSec, 0, 30);
  mediaColorButton.Color := CARD_BG;
  mediaColorButton.ShowHint := True;
  mediaColorButton.Hint := 'Media info color';

  FnetworkToggle := PlaceExtToggle(networkCheckBox, FExtSessionSec, 160, 58);
  FnetworkToggle.OnChange := @NetworkToggleChanged;
  Place(networkComboBox, FExtSessionSec, 0, 58);
  networkComboBox.Color      := OUTER_BG;
  networkComboBox.Font.Color := WHITE;
  networkComboBox.Enabled    := networkCheckBox.Checked;
  if networkComboBox.HandleAllocated then
  begin
    SS := GetComboBoxStyleSheet(CurrentTheme = tmDark);
    QWidget_setStyleSheet(TQtWidget(networkComboBox.Handle).Widget, @SS);
  end;

  fahrenheitCheckBox.Visible := False;
  FExtTempPillBtn := TBitBtn.Create(FExtSessionSec);
  FExtTempPillBtn.Parent := FExtSessionSec;
  FExtTempPillBtn.Cursor := crHandPoint;
  FExtTempPillBtn.OnClick := @ExtTempPillBtnClick;
  FForm.FExtTempPillBtn := FExtTempPillBtn;

  FExtTempUnitLbl := TLabel.Create(FExtSessionSec);
  FExtTempUnitLbl.Parent := FExtSessionSec;
  FExtTempUnitLbl.Caption := 'Temp unit:';
  FExtTempUnitLbl.ShowAccelChar := False;
  DarkLabel(FExtTempUnitLbl);

  FExtCustomCommandLbl := TLabel.Create(FExtSessionSec);
  FExtCustomCommandLbl.Parent := FExtSessionSec;
  FExtCustomCommandLbl.Caption := 'Custom text / exec:';
  FExtCustomCommandLbl.ShowAccelChar := False;
  DarkLabel(FExtCustomCommandLbl);
  Place(customcommandEdit, FExtSessionSec, 11, 180);
  customcommandEdit.TextHint := 'custom_text=... or exec=...';
  customcommandEdit.Font.Name := 'DejaVu Sans Mono';

  othersLabel.Visible := False;

  // ── Card 2: Benchmarks & Logging ────────────────────────────────────────
  MakeCard(FExtLogCard, FExtLogTitleLbl, 'Benchmarks & Logging');
  FExtLogTitleLbl.ShowAccelChar := False;

  MakeSubSec(FExtLogTimingsSec, FExtLogCard);
  MakeSubSec(FExtLogToolsSec, FExtLogCard);
  Self.FExtLogTimingsSec := FExtLogTimingsSec;
  Self.FExtLogToolsSec := FExtLogToolsSec;

  // Session Timings
  logdurationLabel.Caption := 'Session Timings';
  Place(logdurationLabel, FExtLogTimingsSec, 12, 8);
  logdurationLabel.ShowAccelChar := False;
  DarkLabel(logdurationLabel);

  FExtLogDurationSubLbl := TLabel.Create(FExtLogTimingsSec);
  FExtLogDurationSubLbl.Parent := FExtLogTimingsSec;
  FExtLogDurationSubLbl.Caption := 'Duration (s)';
  FExtLogDurationSubLbl.ShowAccelChar := False;
  DarkLabel(FExtLogDurationSubLbl);
  FExtLogDelaySubLbl := TLabel.Create(FExtLogTimingsSec);
  FExtLogDelaySubLbl.Parent := FExtLogTimingsSec;
  FExtLogDelaySubLbl.Caption := 'Delay (s)';
  FExtLogDelaySubLbl.ShowAccelChar := False;
  DarkLabel(FExtLogDelaySubLbl);
  FExtLogIntervalSubLbl := TLabel.Create(FExtLogTimingsSec);
  FExtLogIntervalSubLbl.Parent := FExtLogTimingsSec;
  FExtLogIntervalSubLbl.Caption := 'Interval (ms)';
  FExtLogIntervalSubLbl.ShowAccelChar := False;
  DarkLabel(FExtLogIntervalSubLbl);

  Place(logdelayLabel, FExtLogTimingsSec, 12, 8);
  logdelayLabel.Visible := False;
  Place(logintervalLabel, FExtLogTimingsSec, 12, 8);
  logintervalLabel.Visible := False;

  Place(durationTrackBar,   FExtLogTimingsSec, 12, 40);
  Place(delayTrackBar,      FExtLogTimingsSec, 12, 40);
  Place(intervalTrackBar,   FExtLogTimingsSec, 12, 40);
  Place(durationvalueLabel, FExtLogTimingsSec, 12, 70);
  Place(delayvalueLabel,    FExtLogTimingsSec, 12, 70);
  Place(intervalvalueLabel, FExtLogTimingsSec, 12, 70);

  durationTrackBar.Orientation := trHorizontal;
  durationTrackBar.Reversed    := False;
  durationTrackBar.TickStyle   := tsNone;
  durationTrackBar.Height      := 24;

  delayTrackBar.Orientation    := trHorizontal;
  delayTrackBar.Reversed       := False;
  delayTrackBar.TickStyle      := tsNone;
  delayTrackBar.Height         := 24;

  intervalTrackBar.Orientation := trHorizontal;
  intervalTrackBar.Reversed    := False;
  intervalTrackBar.TickStyle   := tsNone;
  intervalTrackBar.Height      := 24;
  durationvalueLabel.Font.Color := CLR_TEXT_ACCENT; durationvalueLabel.Font.Style := [fsBold]; durationvalueLabel.Transparent := True;
  delayvalueLabel.Font.Color := CLR_TEXT_ACCENT; delayvalueLabel.Font.Style := [fsBold]; delayvalueLabel.Transparent := True;
  intervalvalueLabel.Font.Color := CLR_TEXT_ACCENT; intervalvalueLabel.Font.Style := [fsBold]; intervalvalueLabel.Transparent := True;

  // Storage & Tools
  logfolderLabel.Caption := 'Storage & Tools';
  Place(logfolderLabel, FExtLogToolsSec, 12, 8);
  logfolderLabel.ShowAccelChar := False;
  DarkLabel(logfolderLabel);
  Place(logfolderEdit, FExtLogToolsSec, 12, 34);
  logfolderEdit.Color      := OUTER_BG;
  logfolderEdit.Font.Color := WHITE;
  logfolderEdit.Font.Name  := 'DejaVu Sans Mono';
  if CurrentTheme = tmLight then
    SS := 'QLineEdit { background-color: rgb(245,245,245); color: rgb(0,0,0); border: 1px solid rgb(210,215,225); border-radius: 6px; padding: 2px 6px; }' +
          'QLineEdit:hover { border: 1px solid rgb(160,175,200); }' +
          'QLineEdit:focus { border: 1px solid rgb(48,120,200); }'
  else
    SS := 'QLineEdit { background-color: rgb(38,46,72); color: rgb(255,255,255); border: 1px solid rgb(55,70,108); border-radius: 6px; padding: 2px 6px; }' +
          'QLineEdit:hover { border: 1px solid rgb(80,110,170); }' +
          'QLineEdit:focus { border: 1px solid rgb(48,190,240); }';
  if logfolderEdit.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(logfolderEdit.Handle).Widget, @SS);
  Place(logfolderBitBtn, FExtLogToolsSec, 0, 34);
  StyleBitBtnTheme(logfolderBitBtn, TextColor, CARD_BG);

  Place(logtoggleLabel, FExtLogToolsSec, 12, 68);
  logtoggleLabel.Visible     := False;
  logtoggleLabel.Caption     := 'Logging toggle';
  logtoggleLabel.ShowAccelChar := False;
  logtoggleLabel.Font.Color  := IfThen(CurrentTheme = tmLight, LightTextColor, clWhite);
  logtoggleLabel.Font.Style  := [fsBold];
  logtoggleLabel.Transparent := True;

  Place(logtoggleComboBox, FExtLogToolsSec, 12, 90);
  logtoggleComboBox.Visible := False;

  FLoggingCaptureBtn := TBitBtn.Create(FExtLogToolsSec);
  FLoggingCaptureBtn.Parent  := FExtLogToolsSec;
  FLoggingCaptureBtn.Tag     := 3;
  FLoggingCaptureBtn.SetBounds(0, 0, 140, 28);
  FLoggingCaptureBtn.OnClick := @FForm.CaptureBtnClick;
  FLoggingCaptureBtn.Cursor  := crHandPoint;
  FLoggingCaptureBtn.Font.Color := WHITE;
  FLoggingCaptureBtn.Hint := 'Shortcut key to toggle benchmark logging';
  FLoggingCaptureBtn.ShowHint := True;
  if Trim(logtoggleComboBox.Text) <> '' then
    FLoggingCaptureBtn.Caption := '⌨ ' + logtoggleComboBox.Text
  else
    FLoggingCaptureBtn.Caption := '⌨ Capture';
  StyleBitBtnTheme(FLoggingCaptureBtn, TextColor, CARD_BG);

  FExtGplotLabel := TLabel.Create(FExtLogToolsSec);
  FExtGplotLabel.Parent      := FExtLogToolsSec;
  FExtGplotLabel.Visible     := False;
  FExtGplotLabel.Left        := 0;
  FExtGplotLabel.Top         := 0;
  FExtGplotLabel.Caption     := 'Benchmark viewer';
  FExtGplotLabel.ShowAccelChar := False;
  FExtGplotLabel.Font.Color  := IfThen(CurrentTheme = tmLight, LightTextColor, clWhite);
  FExtGplotLabel.Font.Style  := [fsBold];
  FExtGplotLabel.Transparent := True;

  FGplotBtn := TBitBtn.Create(FExtLogToolsSec);
  FGplotBtn.Parent      := FExtLogToolsSec;
  FGplotBtn.SetBounds(0, 0, 140, 28);
  FGplotBtn.Caption     := '📊 PasPlot Viewer';
  FGplotBtn.OnClick     := @FForm.GplotBtnClick;
  FGplotBtn.Cursor      := crHandPoint;
  FGplotBtn.Font.Color  := WHITE;
  FGplotBtn.Hint        := 'Open PasPlot Benchmark Viewer';
  FGplotBtn.ShowHint    := True;
  StyleBitBtnTheme(FGplotBtn, TextColor, CARD_BG);

  Place(autouploadCheckBox, FExtLogToolsSec, 0, 0); DarkCheck(autouploadCheckBox);
  autouploadCheckBox.Visible := False;
  Place(versioningCheckBox, FExtLogToolsSec, 0, 0); DarkCheck(versioningCheckBox);
  versioningCheckBox.Visible := False;
  end;

  // Apply the initial theme so the tab is styled from the first paint
  UpdateExtrasCardTheme;
end;

procedure TMangoHudUiHelper.ExtScrollBoxResize(Sender: TObject);
begin
  if Assigned(FForm.FExtScrollBox) then
    ReflowExtrasTab(FForm.FExtScrollBox.ClientWidth);
end;

procedure TMangoHudUiHelper.ReflowExtrasTab(AContentW: Integer);
const
  MARGIN  = 4;
  GAP     = 6;
  SEC_PAD = 8;
  SEC_GAP = 6;
  HDR     = 42;
  SEC_H0  = 58;
  SEC_H1  = 150;
  SEC_H2  = 226;
var
  CW, TotalH, ActiveSysH, ActiveLogH, AvailH, SEC_LOG: Integer;
  SecW, Sec1Left, Sec2Left: Integer;
  Row1Top, Row2Top: Integer;
  Col1X, Col2X, R1Y, R2Y, R3Y, R4Y, BtnW: Integer;
  LblW, ValW, TrackW, RowGap, Row1Y, Row2Y, Row3Y, ActionY: Integer;
  SecFullW, SumOptW, SecGapX, CurX: Integer;
begin
  with FForm do
  begin
  if not Assigned(FExtScrollBox) then Exit;
  CW := AContentW - 2 * MARGIN;
  if CW < 100 then Exit;

  FExtScrollBox.HorzScrollBar.Range := 0;

  ActiveSysH := HDR + SEC_H0 + SEC_GAP + SEC_H1 + SEC_GAP + SEC_H2 + SEC_PAD;
  AvailH := FExtScrollBox.ClientHeight - 2 * MARGIN - GAP;
  if AvailH > ActiveSysH + 185 then
    ActiveLogH := AvailH - ActiveSysH
  else
    ActiveLogH := 185;

  TotalH := MARGIN + ActiveSysH + GAP + ActiveLogH + MARGIN;
  if FExtScrollBox.ClientHeight > TotalH then
    TotalH := FExtScrollBox.ClientHeight;
  FExtBgPanel.SetBounds(0, 0, AContentW, TotalH);
  FExtScrollBox.VertScrollBar.Range := TotalH;
  FExtScrollBox.VertScrollBar.Visible := TotalH > FExtScrollBox.ClientHeight;

  FExtSysCard.SetBounds(MARGIN, MARGIN, CW, ActiveSysH);
  FExtLogCard.SetBounds(MARGIN, MARGIN + ActiveSysH + GAP, CW, ActiveLogH);

  if Assigned(FExtSysTitleLbl) then
  begin
    FExtSysTitleLbl.Left := 16;
    FExtSysTitleLbl.Top  := 10;
  end;
  if Assigned(FExtLogTitleLbl) then
  begin
    FExtLogTitleLbl.Left := 16;
    FExtLogTitleLbl.Top  := 10;
  end;

  SecW := (CW - 2 * SEC_PAD - SEC_GAP) div 2;
  Sec1Left := SEC_PAD;
  Sec2Left := SEC_PAD + SecW + SEC_GAP;
  Row1Top := HDR + SEC_H0 + SEC_GAP;
  Row2Top := Row1Top + SEC_H1 + SEC_GAP;

  if Assigned(FExtHudSectionsSec) then
  begin
    SecFullW := CW - 2 * SEC_PAD;
    FExtHudSectionsSec.SetBounds(SEC_PAD, HDR, SecFullW, SEC_H0);
    if Assigned(FExtHudSectionsLbl) then
      FExtHudSectionsLbl.SetBounds(12, 8, SecFullW - 24, 18);
    if Assigned(FSectionClassicToggle) and Assigned(FSectionSensorsToggle) and
       Assigned(FSectionFpsToggle) and Assigned(FSectionFrametimeToggle) and
       Assigned(FSectionBottomInfoToggle) then
    begin
      FSectionClassicToggle.Width := FSectionClassicToggle.GetOptimalWidth;
      FSectionSensorsToggle.Width := FSectionSensorsToggle.GetOptimalWidth;
      FSectionFpsToggle.Width := FSectionFpsToggle.GetOptimalWidth;
      FSectionFrametimeToggle.Width := FSectionFrametimeToggle.GetOptimalWidth;
      FSectionBottomInfoToggle.Width := FSectionBottomInfoToggle.GetOptimalWidth;
      SumOptW := FSectionClassicToggle.Width + FSectionSensorsToggle.Width +
                 FSectionFpsToggle.Width + FSectionFrametimeToggle.Width +
                 FSectionBottomInfoToggle.Width;
      SecGapX := EnsureRange((SecFullW - 24 - SumOptW) div 4, 8, 28);
      CurX := 12;
      FSectionClassicToggle.SetBounds(CurX, 30, FSectionClassicToggle.Width, 20);
      CurX := CurX + FSectionClassicToggle.Width + SecGapX;
      FSectionSensorsToggle.SetBounds(CurX, 30, FSectionSensorsToggle.Width, 20);
      CurX := CurX + FSectionSensorsToggle.Width + SecGapX;
      FSectionFpsToggle.SetBounds(CurX, 30, FSectionFpsToggle.Width, 20);
      CurX := CurX + FSectionFpsToggle.Width + SecGapX;
      FSectionFrametimeToggle.SetBounds(CurX, 30, FSectionFrametimeToggle.Width, 20);
      CurX := CurX + FSectionFrametimeToggle.Width + SecGapX;
      FSectionBottomInfoToggle.SetBounds(CurX, 30, FSectionBottomInfoToggle.Width, 20);
    end;
  end;

  // Position sub-cards in FExtSysCard
  if Assigned(FExtPlatformSec) then FExtPlatformSec.SetBounds(Sec1Left, Row1Top, SecW, SEC_H1);
  if Assigned(FExtWineSec)     then FExtWineSec.SetBounds(Sec2Left, Row1Top, SecW, SEC_H1);
  if Assigned(FExtGamingSec)   then FExtGamingSec.SetBounds(Sec1Left, Row2Top, SecW, SEC_H2);
  if Assigned(FExtSessionSec)  then FExtSessionSec.SetBounds(Sec2Left, Row2Top, SecW, SEC_H2);

  // Position sub-cards in FExtLogCard
  SEC_LOG := ActiveLogH - HDR - SEC_PAD;
  if Assigned(FExtLogTimingsSec) then FExtLogTimingsSec.SetBounds(Sec1Left, HDR, SecW, SEC_LOG);
  if Assigned(FExtLogToolsSec)   then FExtLogToolsSec.SetBounds(Sec2Left, HDR, SecW, SEC_LOG);

  Col1X := 12;
  Col2X := SecW div 2 + 6;
  R1Y   := 32;
  R2Y   := 60;
  R3Y   := 88;
  R4Y   := 114;

  // Inside FExtPlatformSec
  if Assigned(systemLabel) then systemLabel.SetBounds(12, 8, SecW - 24, 18);
  if Assigned(FdistroinfoToggle) then begin FdistroinfoToggle.Left := Col1X; FdistroinfoToggle.Top := R1Y; end;
  if Assigned(FresolutionToggle) then begin FresolutionToggle.Left := Col2X; FresolutionToggle.Top := R1Y; end;
  if Assigned(FdisplayserverToggle) then begin FdisplayserverToggle.Left := Col1X; FdisplayserverToggle.Top := R2Y; end;
  if Assigned(FrefreshrateToggle) then begin FrefreshrateToggle.Left := Col2X; FrefreshrateToggle.Top := R2Y; end;
  if Assigned(FarchToggle) then begin FarchToggle.Left := Col1X; FarchToggle.Top := R3Y; end;
  if Assigned(FtimeToggle) then
  begin
    FtimeToggle.Left := Col2X;
    FtimeToggle.Top  := R3Y;
    if Assigned(FTimeConfigBtn) then
      FTimeConfigBtn.SetBounds(FtimeToggle.Left + FtimeToggle.Width + 4, R3Y, 22, 20);
  end;
  if Assigned(FSessionTimerToggle) then begin FSessionTimerToggle.Left := Col1X; FSessionTimerToggle.Top := 118; end;

  // Inside FExtWineSec
  if Assigned(wineLabel) then wineLabel.SetBounds(12, 8, SecW - 24, 18);
  if Assigned(FwineToggle) then
  begin
    FwineToggle.Left := Col1X;
    FwineToggle.Top  := R1Y;
    wineColorButton.SetBounds(Col1X + FwineToggle.Width + 6, R1Y, 20, 20);
  end;
  if Assigned(FengineversionToggle) then
  begin
    FengineversionToggle.Left := Col2X;
    FengineversionToggle.Top  := R1Y;
    engineColorButton.SetBounds(Col2X + FengineversionToggle.Width + 6, R1Y, 20, 20);
  end;
  if Assigned(FengineshortToggle) then begin FengineshortToggle.Left := Col1X; FengineshortToggle.Top := R2Y; end;
  if Assigned(FwinesyncToggle) then begin FwinesyncToggle.Left := Col2X; FwinesyncToggle.Top := R2Y; end;
  if Assigned(FdxapiToggle) then begin FdxapiToggle.Left := Col1X; FdxapiToggle.Top := R3Y; end;
  if Assigned(FfexstatsToggle) then begin FfexstatsToggle.Left := Col2X; FfexstatsToggle.Top := R3Y; end;

  // Inside FExtGamingSec
  if Assigned(optionsLabel) then optionsLabel.SetBounds(12, 8, SecW - 24, 18);
  if Assigned(FhudversionToggle) then begin FhudversionToggle.Left := Col1X; FhudversionToggle.Top := R1Y; end;
  if Assigned(FfcatToggle) then begin FfcatToggle.Left := Col2X; FfcatToggle.Top := R1Y; end;
  if Assigned(FgamemodestatusToggle) then begin FgamemodestatusToggle.Left := Col1X; FgamemodestatusToggle.Top := R2Y; end;
  if Assigned(FfsrToggle) then begin FfsrToggle.Left := Col2X; FfsrToggle.Top := R2Y; end;
  if Assigned(FvkbasaltstatusToggle) then begin FvkbasaltstatusToggle.Left := Col1X; FvkbasaltstatusToggle.Top := R3Y; end;
  if Assigned(FhdrToggle) then begin FhdrToggle.Left := Col2X; FhdrToggle.Top := R3Y; end;

  // Inside FExtSessionSec
  if Assigned(batteryLabel) then batteryLabel.SetBounds(12, 8, SecW - 24, 18);
  // Col 1 (Battery):
  if Assigned(FbatteryToggle) then
  begin
    FbatteryToggle.Left := Col1X;
    FbatteryToggle.Top  := 30;
    batteryColorButton.SetBounds(Col1X + FbatteryToggle.Width + 6, 30, 20, 20);
  end;
  if Assigned(FbatterywattToggle) then begin FbatterywattToggle.Left := Col1X; FbatterywattToggle.Top := 58; end;
  if Assigned(FbatterytimeToggle) then begin FbatterytimeToggle.Left := Col1X; FbatterytimeToggle.Top := 86; end;
  if Assigned(FdeviceToggle)      then begin FdeviceToggle.Left := Col1X;      FdeviceToggle.Top := 114; end;

  // Col 2 (Media, Network, Temp Unit):
  if Assigned(FmediaToggle) then
  begin
    FmediaToggle.Left := Col2X;
    FmediaToggle.Top  := 30;
    mediaColorButton.SetBounds(Col2X + FmediaToggle.Width + 6, 30, 20, 20);
  end;
  if Assigned(FnetworkToggle) then
  begin
    FnetworkToggle.Left := Col2X;
    FnetworkToggle.Top  := 56;
  end;
  if Assigned(networkComboBox) then
  begin
    networkComboBox.SetBounds(Col2X, 80, SecW - Col2X - 12, 26);
  end;
  if Assigned(FExtTempUnitLbl) then
  begin
    LblW := MeasureLabelWidth(FExtTempUnitLbl, 68);
    FExtTempUnitLbl.SetBounds(Col2X, 122, LblW, 18);
  end
  else
    LblW := 72;
  if Assigned(FExtTempPillBtn) then
  begin
    FExtTempPillBtn.SetBounds(Col2X + LblW + 6, 120, FExtTempPillBtn.Width, 22);
  end;

  // Custom Command at bottom:
  if Assigned(FExtCustomCommandLbl) then
    FExtCustomCommandLbl.SetBounds(11, 158, SecW - 22, 18);
  customcommandEdit.SetBounds(11, 180, Max(120, SecW - 22), 24);

  // Inside FExtLogTimingsSec
  if Assigned(logdurationLabel) then logdurationLabel.SetBounds(12, 8, SecW - 24, 18);
  RowGap := EnsureRange((SEC_LOG - 34) div 3, 30, 42);
  Row1Y := 34;
  Row2Y := Row1Y + RowGap;
  Row3Y := Row2Y + RowGap;

  LblW := Max(95, Max(MeasureLabelWidth(FExtLogDurationSubLbl, 0),
                      Max(MeasureLabelWidth(FExtLogDelaySubLbl, 0),
                          MeasureLabelWidth(FExtLogIntervalSubLbl, 0))));
  ValW := 52;
  TrackW := Max(100, SecW - 14 - LblW - 6 - ValW - 14);

  if Assigned(FExtLogDurationSubLbl) then
  begin
    FExtLogDurationSubLbl.Visible := True;
    FExtLogDurationSubLbl.SetBounds(14, Row1Y + 4, LblW, 18);
  end;
  durationTrackBar.SetBounds(14 + LblW + 6, Row1Y, TrackW, 26);
  durationvalueLabel.SetBounds(14 + LblW + 6 + TrackW + 6, Row1Y + 4, ValW, 18);

  if Assigned(FExtLogDelaySubLbl) then
  begin
    FExtLogDelaySubLbl.Visible := True;
    FExtLogDelaySubLbl.SetBounds(14, Row2Y + 4, LblW, 18);
  end;
  delayTrackBar.SetBounds(14 + LblW + 6, Row2Y, TrackW, 26);
  delayvalueLabel.SetBounds(14 + LblW + 6 + TrackW + 6, Row2Y + 4, ValW, 18);

  if Assigned(FExtLogIntervalSubLbl) then
  begin
    FExtLogIntervalSubLbl.Visible := True;
    FExtLogIntervalSubLbl.SetBounds(14, Row3Y + 4, LblW, 18);
  end;
  intervalTrackBar.SetBounds(14 + LblW + 6, Row3Y, TrackW, 26);
  intervalvalueLabel.SetBounds(14 + LblW + 6 + TrackW + 6, Row3Y + 4, ValW, 18);

  // Inside FExtLogToolsSec
  if Assigned(logfolderLabel) then logfolderLabel.SetBounds(12, 8, SecW - 24, 18);
  logfolderEdit.SetBounds(12, Row1Y, SecW - 56, 26);
  logfolderBitBtn.SetBounds(SecW - 40, Row1Y, 28, 26);

  LblW := 125;

  logtoggleLabel.SetBounds(12, Row2Y + 5, LblW, 18);
  logtoggleLabel.Visible := False;
  if Assigned(FExtGplotLabel) then
  begin
    FExtGplotLabel.SetBounds(12, Row3Y + 5, LblW, 18);
    FExtGplotLabel.Visible := False;
  end;

  BtnW := (SecW - 24 - 8) div 2;
  if Assigned(FLoggingCaptureBtn) then
    FLoggingCaptureBtn.SetBounds(12, Row2Y, BtnW, 28);
  if Assigned(FGplotBtn) then
    FGplotBtn.SetBounds(12 + BtnW + 8, Row2Y, BtnW, 28);

  autouploadCheckBox.Visible := False;
  versioningCheckBox.Visible := False;
  end;
end;

procedure TMangoHudUiHelper.SyncExtrasToggles;
var
  i: Integer;
begin
  if Assigned(FExtrasToggles) then
    for i := 0 to FExtrasToggles.Count - 1 do
      TToggleSwitch(FExtrasToggles[i]).SyncFromLinked;
  SyncHudSectionToggles;
  if Assigned(FTimeConfigBtn) and Assigned(FForm.timeCheckBox) then
    FTimeConfigBtn.Enabled := FForm.timeCheckBox.Checked;
  if Assigned(FForm.networkComboBox) and Assigned(FForm.networkCheckBox) then
    FForm.networkComboBox.Enabled := FForm.networkCheckBox.Checked;
end;

procedure TMangoHudUiHelper.SyncAllToggles;
begin
  SyncVisualToggles;
  SyncPerformanceToggles;
  SyncMetricsToggles;
  SyncExtrasToggles;
end;

// ============================================================================
// VKBASALT TAB — modern redesign
// ============================================================================


procedure TMangoHudUiHelper.UpdateExtrasCardTheme;
const
  DARK_BG   = $00362E2E;
  LIGHT_BG  = $00FFFFFF;
var
  CardBg, TextColor: TColor;
  SS: WideString;
begin
  with FForm do
  begin
  if CurrentTheme = tmLight then
  begin
    CardBg    := LIGHT_BG;
    TextColor := LightTextColor;
  end
  else
  begin
    CardBg    := DARK_BG;
    TextColor := DarkTextColor;
  end;

  UpdateGenericCardTheme(FExtSysCard);
  UpdateGenericCardTheme(FExtLogCard);
  UpdateGenericCardTheme(FExtHudSectionsSec);
  if Assigned(FExtHudSectionsLbl) then
  begin
    FExtHudSectionsLbl.Font.Color := IfThen(CurrentTheme = tmLight, LightTextColor, clWhite);
    FExtHudSectionsLbl.Font.Style := [fsBold];
  end;
  UpdateGenericCardTheme(FExtPlatformSec);
  UpdateGenericCardTheme(FExtWineSec);
  UpdateGenericCardTheme(FExtGamingSec);
  UpdateGenericCardTheme(FExtSessionSec);
  UpdateGenericCardTheme(FExtLogTimingsSec);
  UpdateGenericCardTheme(FExtLogToolsSec);
  RefreshFormatPills;

  if Assigned(FTimeConfigBtn) then
    StyleBitBtnTheme(FTimeConfigBtn, TextColor, CardBg);

  if Assigned(logtoggleLabel) then
    logtoggleLabel.Font.Color := TextColor;
  if Assigned(FExtGplotLabel) then
    FExtGplotLabel.Font.Color := TextColor;

  if Assigned(FLoggingCaptureBtn) then
    StyleBitBtnTheme(FLoggingCaptureBtn, TextColor, CardBg);
  if Assigned(FGplotBtn) then
    StyleBitBtnTheme(FGplotBtn, TextColor, CardBg);
  if Assigned(logfolderBitBtn) then
    StyleBitBtnTheme(logfolderBitBtn, TextColor, CardBg);
    
  if Assigned(logfolderEdit) then
  begin
    logfolderEdit.Font.Color := TextColor;
    if CurrentTheme = tmLight then
      logfolderEdit.Color := LighterBackgroundColor
    else
      logfolderEdit.Color := RGBToColor(22, 26, 40); // OUTER_BG default
  end;

  if Assigned(networkComboBox) then
  begin
    networkComboBox.Font.Color := TextColor;
    if CurrentTheme = tmLight then
      networkComboBox.Color := LighterBackgroundColor
    else
      networkComboBox.Color := RGBToColor(22, 26, 40); // OUTER_BG default
    if networkComboBox.HandleAllocated then
    begin
      SS := GetComboBoxStyleSheet(CurrentTheme = tmDark);
      QWidget_setStyleSheet(TQtWidget(networkComboBox.Handle).Widget, @SS);
    end;
  end;
  end;
end;

function HexToColor(const HexValue: string): TColor;
var
  CleanHex: string;
  R, G, B: Integer;
begin
  CleanHex := Trim(HexValue);
  if (CleanHex <> '') and (CleanHex[1] = '#') then
    CleanHex := Copy(CleanHex, 2, Length(CleanHex));
  CleanHex := Trim(CleanHex);

  if Length(CleanHex) = 3 then
    CleanHex := CleanHex[1] + CleanHex[1] + CleanHex[2] + CleanHex[2] + CleanHex[3] + CleanHex[3];

  if (Length(CleanHex) >= 6) and
     TryStrToInt('$' + Copy(CleanHex, 1, 2), R) and
     TryStrToInt('$' + Copy(CleanHex, 3, 2), G) and
     TryStrToInt('$' + Copy(CleanHex, 5, 2), B) then
  begin
    Result := RGBToColor(R, G, B);
  end
  else
    Result := clWhite;
end;

procedure TMangoHudUiHelper.ResetMetricGraphs;
begin
  if Assigned(FgpuavgloadToggle) then FgpuavgloadToggle.GraphActive := False;
  if Assigned(FvramusageToggle) then FvramusageToggle.GraphActive := False;
  if Assigned(FgpufreqToggle) then FgpufreqToggle.GraphActive := False;
  if Assigned(FgpumemfreqToggle) then FgpumemfreqToggle.GraphActive := False;
  if Assigned(FgputempToggle) then FgputempToggle.GraphActive := False;
  if Assigned(FcpuavgloadToggle) then FcpuavgloadToggle.GraphActive := False;
  if Assigned(FcputempToggle) then FcputempToggle.GraphActive := False;
  if Assigned(FramusageToggle) then FramusageToggle.GraphActive := False;
end;

procedure TMangoHudUiHelper.ResetMangoHudControls;
var
  i: Integer;
  ParentControl: TWinControl;
  WasLoading: Boolean;
  TextColor, CardBg: TColor;
begin
  WasLoading := FForm.FLoadingConfig;
  FForm.FLoadingConfig := True;
  try
    // Reset fps_only state — will be re-set by LoadMangoHudBoolFlag if present
    FFpsOnly := False;
    with FForm do
    begin
      FActiveLayoutCard := -1;
    FActiveColorCard  := -1;

    // 1. Reset all checkboxes inside MangoHud tabs to False
    for i := 0 to ComponentCount - 1 do
    begin
      if Components[i] is TCheckBox then
      begin
        ParentControl := (Components[i] as TCheckBox).Parent;
        while Assigned(ParentControl) do
        begin
          if (ParentControl = presetTabSheet) or
             (ParentControl = visualTabSheet) or
             (ParentControl = performanceTabSheet) or
             (ParentControl = metricsTabSheet) or
             (ParentControl = extrasTabSheet) then
          begin
            (Components[i] as TCheckBox).Checked := False;
            Break;
          end;
          ParentControl := ParentControl.Parent;
        end;
      end;
    end;

    if Assigned(frametimedetailedCheckBox) then
    begin
      frametimedetailedCheckBox.Checked := False;
      frametimedetailedCheckBox.Enabled := False;
    end;

    // Reset metric graph toggles
    ResetMetricGraphs;

    // 2. Reset other specific MangoHud controls
    hudtitleEdit.Text := '';
    gpunameEdit.Text := '';
    cpunameEdit.Text := '';
    logfolderEdit.Text := FForm.GetGameLogDir(FForm.FActiveGameName);
    if Assigned(FFpsLimitEdit) then
      FFpsLimitEdit.Text := '0';

    // ComboBoxes
    fontComboBox.ItemIndex := 0;
    hudonoffComboBox.ItemIndex := 0;
    if hudonoffComboBox.Items.Count > 0 then
      hudonoffComboBox.Text := hudonoffComboBox.Items[0];
    if Assigned(FVisualCaptureBtn) then
      FVisualCaptureBtn.Caption := '⌨ ' + hudonoffComboBox.Text;
    fpslimmetComboBox.ItemIndex := 0;
    fpslimtoggleComboBox.Text := '';
    if Assigned(FLimitCaptureBtn) then
      FLimitCaptureBtn.Caption := '⌨ None';
    vsyncComboBox.ItemIndex := 4;
    glvsyncComboBox.ItemIndex := 4;
    logtoggleComboBox.ItemIndex := 0;
    if logtoggleComboBox.Items.Count > 0 then
      logtoggleComboBox.Text := logtoggleComboBox.Items[0];
    if Assigned(FLoggingCaptureBtn) then
      FLoggingCaptureBtn.Caption := '⌨ ' + logtoggleComboBox.Text;
    networkComboBox.ItemIndex := 0;
    FTimeFormat := '%T';
    if Assigned(FTimeConfigBtn) and Assigned(timeCheckBox) then
      FTimeConfigBtn.Enabled := timeCheckBox.Checked;

    // RadioButtons
    verticalRadioButton.Checked := True;
    horizontalRadioButton.Checked := False;
    squareRadioButton.Checked := False;
    roundRadioButton.Checked := True;
    topleftRadioButton.Checked := True;
    topcenterRadioButton.Checked := False;
    toprightRadioButton.Checked := False;
    middleleftRadioButton.Checked := False;
    middlerightRadioButton.Checked := False;
    bottomleftRadioButton.Checked := False;
    bottomcenterRadioButton.Checked := False;
    bottomrightRadioButton.Checked := False;

    // Trackbars and their labels
    if Assigned(textoutlineCheckBox) then
      textoutlineCheckBox.Checked := True;
    if Assigned(FtextshadowToggle) then
      FtextshadowToggle.Checked := False;
    if Assigned(FOutlineColorButton) then
      FOutlineColorButton.ButtonColor := clBlack;
    if Assigned(FOutlineThickSpin) then
      FOutlineThickSpin.Value := 1.5;

    FTextAlphaPct := 100;
    if Assigned(FTextAlphaSpin) then
      FTextAlphaSpin.Value := 100;

    FLastNonZeroBgAlphaPct := 60;
    SetBgAlphaPercent(60, False);

    FSensorBgAlphaEnabled := False;
    FSensorBgAlphaPct := 50;
    if Assigned(FSepSensorBgToggle) then
      FSepSensorBgToggle.Checked := False;
    if Assigned(FSensorBgAlphaSpin) then
    begin
      FSensorBgAlphaSpin.Enabled := False;
      FSensorBgAlphaSpin.Value := 50;
    end;

    fontsizeTrackBar.Position := 24;
    fontsizevalueLabel.Caption := '24px';
    if Assigned(FSensorFontSizeSpin) then
      FSensorFontSizeSpin.Value := 0;
    if Assigned(FSensorRowSpSpin) then
      FSensorRowSpSpin.Value := 2;
    if Assigned(FSensorColSpSpin) then
      FSensorColSpSpin.Value := 12;
    if Assigned(FSensorGrpSpSpin) then
      FSensorGrpSpSpin.Value := 6;

    if Assigned(FroundradiusTrackBar) then
    begin
      FroundradiusTrackBar.Position := 10;
      if Assigned(FroundradiusvalueLabel) then
        FroundradiusvalueLabel.Caption := '10px';
    end;
    if Assigned(FhudnomarginToggle) then
      FhudnomarginToggle.Checked := False;
    
    afTrackBar.Position := 0;
    afvalueLabel.Caption := '0 (Off)';
    
    mipmapTrackBar.Position := 0;
    mipmapvalueLabel.Caption := IntToStr(mipmapTrackBar.Position);
    
    durationTrackBar.Position := 0;
    durationvalueLabel.Caption := '0s';
    
    delayTrackBar.Position := 0;
    delayvalueLabel.Caption := '0s';
    
    intervalTrackBar.Position := 100;
    intervalvalueLabel.Caption := '100ms';

    COLUMNS := 3;
    columvalueLabel.Caption := '3';
    UpdateColumnsIndicator;

    // Reset default colors to stock / standard GOverlay colors
    hudbackgroundColorButton.ButtonColor := clBlack;
    fontColorButton.ButtonColor := clWhite;
    gpuColorButton.ButtonColor := clWhite;
    cpuColorButton.ButtonColor := clWhite;
    vramColorButton.ButtonColor := clWhite;
    ramColorButton.ButtonColor := clWhite;
    iordrwColorButton.ButtonColor := clWhite;
    wineColorButton.ButtonColor := clWhite;
    engineColorButton.ButtonColor := clWhite;
    batteryColorButton.ButtonColor := clWhite;
    mediaColorButton.ButtonColor := clWhite;
    frametimegraphColorButton.ButtonColor := clLime;

    fpscolor1ColorButton.ButtonColor := clRed;
    fpscolor2ColorButton.ButtonColor := clYellow;
    fpscolor3ColorButton.ButtonColor := clLime;
    fpscolor2spinedit.Value := 30;
    fpscolor3spinedit.Value := 60;

    gpuload1ColorButton.ButtonColor := COLOR_LOAD_LOW;
    gpuload2ColorButton.ButtonColor := COLOR_LOAD_MED;
    gpuload3ColorButton.ButtonColor := COLOR_LOAD_HIGH;
    cpuload1ColorButton.ButtonColor := COLOR_LOAD_LOW;
    cpuload2ColorButton.ButtonColor := COLOR_LOAD_MED;
    cpuload3ColorButton.ButtonColor := COLOR_LOAD_HIGH;

    // BitBtns
    frametimetypeBitBtn.ImageIndex := 8;
    coreloadtypeBitBtn.ImageIndex := 6;
    coreloadtypeBitBtn.Hint    := 'Core load format: Percentage (%) · Click to switch to vertical bars (Bars)';
    gpuframesjouleBitBtn.Tag := 0;
    cpuframesjouleBitBtn.Tag := 0;
    gpuframesjouleBitBtn.Hint    := 'Efficiency format: Frames per Joule (F/J) · Click to switch to Joules per Frame (J/F)';
    cpuframesjouleBitBtn.Hint    := 'Efficiency format: Frames per Joule (F/J) · Click to switch to Joules per Frame (J/F)';
    fpsavgBitBtn.ImageIndex := 9;

    // Re-style after caption/icon changes so the palette text colour sticks
    // on icon-bearing TBitBtns (see StyleBitBtnTheme).
    TextColor := IfThen(CurrentTheme = tmLight, LightTextColor, DarkTextColor);
    CardBg := IfThen(CurrentTheme = tmLight, $00F0F0F0, $002E1E1A);
    RefreshFormatPills;

    // RadioGroups
    filterRadioGroup.ItemIndex := 0;

    // SpinEdits
    offsetxSpinEdit.Value := 0;
    offsetySpinEdit.Value := 0;
    end;

    if Assigned(FSensorLines) then
      FSensorLines.Clear;
    ResetSensorState;
    FFpsMetricOptions := '';

    if Assigned(FFontScaleSpin) then FFontScaleSpin.Value := 1.00;
    if Assigned(FFontSizeSecSpin) then FFontSizeSecSpin.Value := 0;
    if Assigned(FSensorGrpFontSizeSpin) then FSensorGrpFontSizeSpin.Value := 0;
    if Assigned(FSensorHdrFontSizeSpin) then FSensorHdrFontSizeSpin.Value := 0;
    if Assigned(FGraphFontSizeSpin) then FGraphFontSizeSpin.Value := 0;
    if Assigned(FHudDpiScaleToggle) then FHudDpiScaleToggle.Checked := False;
    if Assigned(FSensorHeaderModeCombo) then FSensorHeaderModeCombo.ItemIndex := 0;
    if Assigned(FSensorUnitModeCombo) then FSensorUnitModeCombo.ItemIndex := 0;
    if Assigned(FFpsDisplayModeCombo) then FFpsDisplayModeCombo.ItemIndex := 0;
    if Assigned(FPosToggleCaptureBtn) then FPosToggleCaptureBtn.Caption := '⌨ Default';
    if Assigned(FSensorGroupColorBtn) then FSensorGroupColorBtn.ButtonColor := $0044AAFF;
    if Assigned(FSensorHeaderColorBtn) then FSensorHeaderColorBtn.ButtonColor := $00B8A89A;
    if Assigned(FSensorLabelColorBtn) then FSensorLabelColorBtn.ButtonColor := $00EDE6E0;
    if Assigned(FSensorCurColorBtn) then FSensorCurColorBtn.ButtonColor := $00FFFFFF;
    if Assigned(FSensorMinColorBtn) then FSensorMinColorBtn.ButtonColor := $00E6E15C;
    if Assigned(FSensorMaxColorBtn) then FSensorMaxColorBtn.ButtonColor := $00727BFF;
    if Assigned(FSensorAvgColorBtn) then FSensorAvgColorBtn.ButtonColor := $0060CCF2;
    if Assigned(FFpsValueColorBtn) then FFpsValueColorBtn.ButtonColor := $008CE87C;
    if Assigned(FFrametimeValueColorBtn) then FFrametimeValueColorBtn.ButtonColor := $00FFD264;
    if Assigned(FStatusColorBtn) then FStatusColorBtn.ButtonColor := $008CE87C;
    if Assigned(FTextShadowColorBtn) then FTextShadowColorBtn.ButtonColor := clBlack;
    for i := 0 to 7 do
      if Assigned(FFpsMetricChecks[i]) then FFpsMetricChecks[i].Checked := False;
    if Assigned(FFtWidthSpin) then FFtWidthSpin.Value := 0;
    if Assigned(FFtHeightSpin) then FFtHeightSpin.Value := 0;
    if Assigned(FFtSamplesSpin) then FFtSamplesSpin.Value := 200;
    if Assigned(FFtLineWidthSpin) then FFtLineWidthSpin.Value := 1.5;
    if Assigned(FFtBgAlphaSpin) then FFtBgAlphaSpin.Value := -1;
    if Assigned(FFtScaleMinSpin) then FFtScaleMinSpin.Value := -1.0;
    if Assigned(FFtScaleMaxSpin) then FFtScaleMaxSpin.Value := -1.0;
    if Assigned(FFtAxisCheck) then FFtAxisCheck.Checked := False;
    if Assigned(FResetStatsEdit) then FResetStatsEdit.Text := '';
    if Assigned(FResetStatsCaptureBtn) then FResetStatsCaptureBtn.Caption := '⌨ Default';
    if Assigned(FToggleStatsPauseEdit) then FToggleStatsPauseEdit.Text := '';
    if Assigned(FToggleStatsPauseCaptureBtn) then FToggleStatsPauseCaptureBtn.Caption := '⌨ None';
    if Assigned(FStatsPausedCheck) then FStatsPausedCheck.Checked := False;
    if Assigned(FResetNotifCheck) then FResetNotifCheck.Checked := False;
    if Assigned(FSensorDiagCheck) then FSensorDiagCheck.Checked := False;
    if Assigned(FSessionTimerCheck) then FSessionTimerCheck.Checked := False;

    SyncAllToggles;
    UpdateMonitorVisuals;
    SyncSensorQuickControls;
    SyncFpsMetricChecks;
    SyncColorPresetCombo;
    SyncLayoutPresetCombo;
    SyncPositionCombo;
    SyncHudSectionToggles;
  finally
    FForm.FLoadingConfig := WasLoading;
  end;
end;

procedure TMangoHudUiHelper.LoadMangoHudConfig;
var
  ConfigLines: TStringList;
  Line, TrimmedLine, Key, Value: string;
  i, ColonPos: Integer;
  IntValue: Integer;
begin
  FForm.FLoadingConfig := True;
  try
    ResetMangoHudControls;
    FSensorLines.Clear;
    ResetSensorState;
    FFpsMetricOptions := '';

    if not FileExists(MANGOHUDCFGFILE) then
      Exit;

    ConfigLines := TStringList.Create;
    try
      ConfigLines.LoadFromFile(MANGOHUDCFGFILE);

      for i := 0 to ConfigLines.Count - 1 do
      begin
        Line := ConfigLines[i];
        TrimmedLine := Trim(Line);

        // Ignore empty lines
        if TrimmedLine = '' then
          Continue;

        if (Pos('sensor=', TrimmedLine) = 1) or
           (Pos('# sensor=', TrimmedLine) = 1) then
        begin
          FSensorLines.Add(TrimmedLine);
          Continue;
        end;

        // Ignore comments
        if TrimmedLine[1] = '#' then
          Continue;

        ColonPos := Pos('=', TrimmedLine);

        // Keys without value (boolean flags)
        if ColonPos = 0 then
        begin
          try
            LoadMangoHudBoolFlag(TrimmedLine);
          except
            on E: Exception do
              WriteLn('[MANGOHUD] Warning parsing flag "', TrimmedLine, '": ', E.Message);
          end;
          Continue;
        end;

        // Keys with value
        Key := Trim(Copy(TrimmedLine, 1, ColonPos - 1));
        Value := Trim(Copy(TrimmedLine, ColonPos + 1, Length(TrimmedLine)));
        if Key = MANGO_KEY_SENSOR_MAX_ROWS then
        begin
          FSensorMaxRows := EnsureRange(StrToIntDef(Value, 16), 0, 4096);
          Continue;
        end;
        if Key = MANGO_FLAG_SENSOR_DIAGNOSTICS then
        begin
          FSensorDiagnostics := Value <> '0';
          Continue;
        end;
        if Key = MANGO_FLAG_SENSOR_TABLE then
        begin
          if Value <> '0' then FSensorLayout := 'table';
          Continue;
        end;
        if Key = MANGO_KEY_SENSOR_LAYOUT then
        begin
          Value := LowerCase(Trim(Value));
          if (Value = 'compact') or (Value = 'table') then
            FSensorLayout := Value
          else
            FSensorLayout := 'list';
          Continue;
        end;
        if Key = MANGO_KEY_SENSOR_COLUMNS then
        begin
          FSensorColumns := EnsureRange(StrToIntDef(Value, 1), 1, 4);
          Continue;
        end;
        if Key = MANGO_FLAG_SENSOR_SHOW_CURRENT then
        begin
          FSensorShowCurrent := Value <> '0';
          Continue;
        end;
        if Key = MANGO_FLAG_SENSOR_SHOW_MIN then
        begin
          FSensorShowMin := Value <> '0';
          Continue;
        end;
        if Key = MANGO_FLAG_SENSOR_SHOW_MAX then
        begin
          FSensorShowMax := Value <> '0';
          Continue;
        end;
        if Key = MANGO_FLAG_SENSOR_SHOW_AVG then
        begin
          FSensorShowAvg := Value <> '0';
          Continue;
        end;
        if Key = MANGO_KEY_SENSOR_AVG_WINDOW then
        begin
          FSensorAvgWindowMs := EnsureRange(StrToIntDef(Value, 0), 0, 3600000);
          Continue;
        end;
        if Key = MANGO_FLAG_SENSOR_SHOW_LIMITS then
        begin
          FSensorShowLimits := Value <> '0';
          Continue;
        end;
        if Key = MANGO_FLAG_SENSOR_SHOW_ALARMS then
        begin
          FSensorShowAlarms := Value <> '0';
          Continue;
        end;
        if Key = MANGO_FLAG_SENSOR_SHOW_UNAVAILABLE then
        begin
          FSensorShowUnavailable := Value <> '0';
          Continue;
        end;
        if Key = MANGO_FLAG_SENSOR_SHOW_UNVERIFIED then
        begin
          FSensorShowUnverified := Value <> '0';
          Continue;
        end;
        if Key = MANGO_FLAG_SHOW_SENSORS then
        begin
          FSensorShowTable := (Trim(Value) <> '0') and not SameText(Trim(Value), 'false');
          Continue;
        end;
        if Key = MANGO_KEY_RESET_SENSOR_METRICS then
        begin
          FResetSensorMetricsKey := Trim(Value);
          Continue;
        end;
        if Key = MANGO_KEY_RESET_FPS_METRICS then
        begin
          FResetFpsMetricsKey := Trim(Value);
          Continue;
        end;
        if Key = 'sensor' then
        begin
          FSensorLines.Add('sensor=' + Value);
          Continue;
        end;

        // Remove quotes if present
        if (Length(Value) > 0) and (Value[1] = '"') then
          Value := StringReplace(Value, '"', '', [rfReplaceAll]);

        try
          LoadMangoHudKeyValue(Key, Value);
        except
          on E: Exception do
            WriteLn('[MANGOHUD] Warning parsing key "', Key, '": ', E.Message);
        end;
      end;

    finally
      ConfigLines.Free;
    end;

    if Assigned(FForm.frametimedetailedCheckBox) then
    begin
      FForm.frametimedetailedCheckBox.Enabled := FForm.frametimegraphCheckBox.Checked;
      if not FForm.frametimegraphCheckBox.Checked then
        FForm.frametimedetailedCheckBox.Checked := False;
    end;
    if Assigned(FForm.frametimegraphCheckBox) and Assigned(FForm.frametimedetailedCheckBox) and
       FForm.frametimegraphCheckBox.Checked and FForm.frametimedetailedCheckBox.Checked and
       (not FFrametimeAxisConfigured) then
      FFrametimeAxis := True;

    if Assigned(FSensorDiagCheck) then FSensorDiagCheck.Checked := FSensorDiagnostics;
    if Assigned(FSessionTimerCheck) then FSessionTimerCheck.Checked := FSessionDuration;
    if Assigned(FStatsPausedCheck) then FStatsPausedCheck.Checked := FStatsPaused;
    if Assigned(FResetNotifCheck) then FResetNotifCheck.Checked := FResetNotification;
    if Assigned(FFtAxisCheck) then FFtAxisCheck.Checked := FFrametimeAxis;
    if Assigned(FHudDpiScaleToggle) then FHudDpiScaleToggle.Checked := FHudDpiScale;

    // Sync un-overridden granular swatches to loaded base text_color, then sync presets
    if not FHasSensorGroupColor and Assigned(FSensorGroupColorBtn) then
      FSensorGroupColorBtn.ButtonColor := FForm.fontColorButton.ButtonColor;
    if not FHasSensorHeaderColor and Assigned(FSensorHeaderColorBtn) then
      FSensorHeaderColorBtn.ButtonColor := FForm.fontColorButton.ButtonColor;
    if not FHasSensorLabelColor and Assigned(FSensorLabelColorBtn) then
      FSensorLabelColorBtn.ButtonColor := FForm.fontColorButton.ButtonColor;
    if not FHasSensorCurColor and Assigned(FSensorCurColorBtn) then
      FSensorCurColorBtn.ButtonColor := FForm.fontColorButton.ButtonColor;
    if not FHasSensorMinColor and Assigned(FSensorMinColorBtn) then
      FSensorMinColorBtn.ButtonColor := FForm.fontColorButton.ButtonColor;
    if not FHasSensorMaxColor and Assigned(FSensorMaxColorBtn) then
      FSensorMaxColorBtn.ButtonColor := FForm.fontColorButton.ButtonColor;
    if not FHasSensorAvgColor and Assigned(FSensorAvgColorBtn) then
      FSensorAvgColorBtn.ButtonColor := FForm.fontColorButton.ButtonColor;
    if not FHasFpsValueColor and Assigned(FFpsValueColorBtn) then
      FFpsValueColorBtn.ButtonColor := FForm.fontColorButton.ButtonColor;
    if not FHasFrametimeValueColor and Assigned(FFrametimeValueColorBtn) then
      FFrametimeValueColorBtn.ButtonColor := FForm.fontColorButton.ButtonColor;

    // Sync all toggles, FPS chip visuals, and preset card selection
    SyncAllToggles;
    SyncFpsMetricChecks;
    SyncColorPresetCombo;
    SyncLayoutPresetCombo;
    SyncPositionCombo;
    SyncHudSectionToggles;
    UpdatePerfCardTheme;
    UpdatePresetCardVisuals;
    RefreshFormatPills;
    UpdateMonitorVisuals;
  finally
    FForm.FLoadingConfig := False;
  end;
end;

procedure TMangoHudUiHelper.LoadMangoHudBoolFlag(const ATrimmedLine: string);
var
  TextColor, CardBg: TColor;
begin
  TextColor := IfThen(CurrentTheme = tmLight, LightTextColor, DarkTextColor);
  CardBg := IfThen(CurrentTheme = tmLight, $00F0F0F0, $002E1E1A);
  with FForm do
  begin
    if SameText(ATrimmedLine, MANGO_FLAG_HORIZONTAL) then
      horizontalRadioButton.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_NO_DISPLAY) then
      hidehudCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_HUD_COMPACT) then
      hudcompactCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_HUD_NO_MARGIN) then
    begin
      if Assigned(FhudnomarginToggle) then
        FhudnomarginToggle.Checked := True;
    end
    else if SameText(ATrimmedLine, MANGO_FLAG_TEXT_OUTLINE) then
    begin
      if Assigned(textoutlineCheckBox) then
        textoutlineCheckBox.Checked := True;
    end
    else if SameText(ATrimmedLine, MANGO_FLAG_TEXT_SHADOW) then
    begin
      if Assigned(FtextshadowToggle) then
        FtextshadowToggle.Checked := True;
    end
    else if SameText(ATrimmedLine, MANGO_FLAG_FPS) then
      fpsCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_FRAME_TIMING) then
      frametimegraphCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_FRAME_TIMING_DETAILED) then
    begin
      if Assigned(frametimedetailedCheckBox) then
        frametimedetailedCheckBox.Checked := True;
    end
    else if SameText(ATrimmedLine, MANGO_FLAG_SHOW_FPS_LIMIT) then
      showfpslimCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_FRAME_COUNT) then
      framecountCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_HISTOGRAM) then
    begin
      frametimetypeBitBtn.ImageIndex := 7;
    end
    else if SameText(ATrimmedLine, MANGO_FLAG_GPU_STATS) then
      gpuavgloadCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_GPU_LOAD_CHANGE) then
      gpuloadcolorCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_VRAM) then
      vramusageCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_GPU_CORE_CLOCK) then
      gpufreqCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_GPU_MEM_CLOCK) then
      gpumemfreqCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_GPU_TEMP) then
      gputempCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_GPU_MEM_TEMP) then
      gpumemtempCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_GPU_JUNCTION_TEMP) then
      gpujunctempCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_GPU_FAN) then
      gpufanCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_GPU_POWER) then
      gpupowerCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_GPU_POWER_LIMIT) then
      gpupowerlimitCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_GPU_EFFICIENCY) then
      gpuefficiencyCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_FLIP_EFFICIENCY) then
    begin
      gpuframesjouleBitBtn.Tag := 1;
      cpuframesjouleBitBtn.Tag := 1;
      gpuframesjouleBitBtn.Hint    := 'Efficiency format: Joules per Frame (J/F) · Click to switch to Frames per Joule (F/J)';
      cpuframesjouleBitBtn.Hint    := 'Efficiency format: Joules per Frame (J/F) · Click to switch to Frames per Joule (F/J)';
    end
    else if SameText(ATrimmedLine, MANGO_FLAG_GPU_VOLTAGE) then
      gpuvoltageCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_THROTTLING) then
      gputhrottlingCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_THROTTLING_GRAPH) then
      gputhrottlinggraphCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_GPU_NAME) then
      gpumodelCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_VULKAN_DRIVER) then
      vulkandriverCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_CPU_STATS) then
      cpuavgloadCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_CPU_LOAD_CHANGE) then
      cpuloadcolorCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_CORE_LOAD) then
      cpuloadcoreCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_CORE_BARS) then
    begin
      coreloadtypeBitBtn.ImageIndex := 7;
      coreloadtypeBitBtn.Hint       := 'Core load format: Vertical bars (Bars) · Click to switch to percentage (%)';
    end
    else if SameText(ATrimmedLine, MANGO_FLAG_CPU_MHZ) then
      cpufreqCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_CPU_TEMP) then
      cputempCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_CPU_POWER) then
      cpupowerCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_CPU_EFFICIENCY) then
      cpuefficiencyCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_CORE_TYPE) then
      cpucoretypeCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_RAM) then
      ramusageCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_IO_READ) then
      diskioCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_IO_WRITE) then
      diskioCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_PROCMEM) then
      procmemCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_PROC_VRAM) then
      procvramCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_SWAP) then
      swapusageCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_RAM_TEMP) then
      ramtempCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_ARCH) then
      archCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_RESOLUTION) then
      resolutionCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_WINE) then
      wineCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_ENGINE_VERSION) then
      engineversionCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_ENGINE_SHORT) then
      engineshortCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_GAMEMODE) then
      gamemodestatusCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_VKBASALT) then
      vkbasaltstatusCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_FCAT) then
      fcatCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_FEX_STATS) then
      fexstatsCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_FSR) then
      fsrCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_HDR) then
      hdrCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_REFRESH_RATE) then
      refreshrateCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_BATTERY) then
      batteryCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_BATTERY_WATT) then
      batterywattCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_BATTERY_TIME) then
      batterytimeCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_MEDIA_PLAYER) then
      mediaCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_TEMP_FAHRENHEIT) then
      fahrenheitCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_WINESYNC) then
      winesyncCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_DX_API) then
      dxapiCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_PRESENT_MODE) then
      vpsCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_LOG_VERSIONING) then
      versioningCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_UPLOAD_LOGS) then
      autouploadCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_FPS_COLOR_CHANGE) then
      fpscolorCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_BICUBIC) then
      filterRadioGroup.ItemIndex := 1
    else if SameText(ATrimmedLine, MANGO_FLAG_TRILINEAR) then
      filterRadioGroup.ItemIndex := 2
    else if SameText(ATrimmedLine, MANGO_FLAG_RETRO) then
      filterRadioGroup.ItemIndex := 3
    else if SameText(ATrimmedLine, MANGO_FLAG_DISPLAY_SERVER) then
      displayserverCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_TIME) then
      timeCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_TIME + '#') then
      timeCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_VERSION + '#') then
      hudversionCheckBox.Checked := True
    else if SameText(ATrimmedLine, MANGO_FLAG_SENSOR_DIAGNOSTICS) then
      FSensorDiagnostics := True
    else if SameText(ATrimmedLine, MANGO_FLAG_SENSOR_TABLE) then
      FSensorLayout := 'table'
    else if SameText(ATrimmedLine, MANGO_FLAG_SENSOR_SHOW_CURRENT) then
      FSensorShowCurrent := True
    else if SameText(ATrimmedLine, MANGO_FLAG_SENSOR_SHOW_MIN) then
      FSensorShowMin := True
    else if SameText(ATrimmedLine, MANGO_FLAG_SENSOR_SHOW_MAX) then
      FSensorShowMax := True
    else if SameText(ATrimmedLine, MANGO_FLAG_SENSOR_SHOW_AVG) then
      FSensorShowAvg := True
    else if SameText(ATrimmedLine, MANGO_FLAG_SENSOR_SHOW_LIMITS) then
      FSensorShowLimits := True
    else if SameText(ATrimmedLine, MANGO_FLAG_SENSOR_SHOW_ALARMS) then
      FSensorShowAlarms := True
    else if SameText(ATrimmedLine, MANGO_FLAG_SENSOR_SHOW_UNAVAILABLE) then
      FSensorShowUnavailable := True
    else if SameText(ATrimmedLine, MANGO_FLAG_SENSOR_SHOW_UNVERIFIED) then
      FSensorShowUnverified := True
    else if SameText(ATrimmedLine, MANGO_FLAG_SHOW_SENSORS) then
      FSensorShowTable := True
    else if SameText(ATrimmedLine, MANGO_FLAG_HUD_DPI_SCALE) then
      FHudDpiScale := True
    else if SameText(ATrimmedLine, MANGO_FLAG_FRAMETIME_AXIS) then
    begin
      FFrametimeAxisConfigured := True;
      FFrametimeAxis := True;
    end
    else if SameText(ATrimmedLine, MANGO_FLAG_BOTTOM_INFO_VISIBLE) then
      FBottomInfoVisible := True
    else if SameText(ATrimmedLine, MANGO_FLAG_DURATION) then
      FSessionDuration := True
    else if SameText(ATrimmedLine, MANGO_FLAG_STATS_PAUSED) then
      FStatsPaused := True
    else if SameText(ATrimmedLine, MANGO_FLAG_RESET_NOTIFICATION) then
      FResetNotification := True
    else if SameText(ATrimmedLine, 'fps_only') then
      // fps_only is a MangoHud preset token with no direct checkbox counterpart.
      // Record the state so SaveMangoHudConfig can write it back verbatim
      // instead of overwriting it with a full config built from (empty) UI state.
      FFpsOnly := True;
  end;
end;

procedure TMangoHudUiHelper.LoadMangoHudKeyValue(const AKey, AValue: string);
var
  IntValue, Pct: Integer;
  FloatValue: Double;
  j: Integer;
  ColorList: TStringList;
  GraphTokens: TStringList;
  Token: string;
  FS: TFormatSettings;
begin
  FS := DefaultFormatSettings;
  FS.DecimalSeparator := '.';
  with FForm do
  begin
    // ============= VISUAL TAB =============
    if SameText(AKey, MANGO_KEY_CUSTOM_TEXT) then
      hudtitleEdit.Text := AValue
    else if SameText(AKey, MANGO_KEY_BG_ALPHA) then
    begin
      if TryStrToFloat(StringReplace(Trim(AValue), ',', '.', [rfReplaceAll]), FloatValue, FS) then
      begin
        Pct := EnsureRange(Round(FloatValue * 100.0), 0, 100);
        SetBgAlphaPercent(Pct, False);
      end;
    end
    else if SameText(AKey, MANGO_KEY_SENSOR_BG_ALPHA) then
    begin
      if TryStrToFloat(StringReplace(Trim(AValue), ',', '.', [rfReplaceAll]), FloatValue, FS) then
      begin
        if FloatValue < 0.0 then
        begin
          FSensorBgAlphaEnabled := False;
          if Assigned(FSepSensorBgToggle) then FSepSensorBgToggle.Checked := False;
          if Assigned(FSensorBgAlphaSpin) then FSensorBgAlphaSpin.Enabled := False;
        end
        else
        begin
          FSensorBgAlphaEnabled := True;
          FSensorBgAlphaPct := EnsureRange(Round(FloatValue * 100.0), 0, 100);
          if Assigned(FSepSensorBgToggle) then FSepSensorBgToggle.Checked := True;
          if Assigned(FSensorBgAlphaSpin) then
          begin
            FSensorBgAlphaSpin.Enabled := True;
            FSensorBgAlphaSpin.Value := FSensorBgAlphaPct;
          end;
        end;
      end;
    end
    else if SameText(AKey, MANGO_KEY_ALPHA) then
    begin
      if TryStrToFloat(StringReplace(Trim(AValue), ',', '.', [rfReplaceAll]), FloatValue, FS) then
      begin
        FTextAlphaPct := EnsureRange(Round(FloatValue * 100.0), 0, 100);
        if Assigned(FTextAlphaSpin) then
          FTextAlphaSpin.Value := FTextAlphaPct;
      end;
    end
    else if SameText(AKey, MANGO_FLAG_TEXT_SHADOW) then
    begin
      if Assigned(FtextshadowToggle) then
        FtextshadowToggle.Checked := (Trim(AValue) <> '0') and not SameText(Trim(AValue), 'false');
    end
    else if SameText(AKey, MANGO_KEY_TEXT_SHADOW_COLOR) then
    begin
      FTextShadowColorConfigured := True;
      if Assigned(FTextShadowColorBtn) then
        FTextShadowColorBtn.ButtonColor := HexToColor(AValue);
    end
    else if SameText(AKey, MANGO_FLAG_HUD_DPI_SCALE) then
    begin
      FHudDpiScale := (Trim(AValue) <> '0') and not SameText(Trim(AValue), 'false');
      if Assigned(FHudDpiScaleToggle) then
        FHudDpiScaleToggle.Checked := FHudDpiScale;
    end
    else if SameText(AKey, MANGO_KEY_FONT_SCALE) then
    begin
      if TryStrToFloat(StringReplace(Trim(AValue), ',', '.', [rfReplaceAll]), FloatValue, FS) then
      begin
        FFontScale := EnsureRange(FloatValue, 0.50, 2.50);
        if Assigned(FFontScaleSpin) then
          FFontScaleSpin.Value := FFontScale;
      end;
    end
    else if SameText(AKey, MANGO_KEY_FONT_SIZE_SECONDARY) then
    begin
      if TryStrToFloat(StringReplace(Trim(AValue), ',', '.', [rfReplaceAll]), FloatValue, FS) then
      begin
        if FloatValue <= 0.0 then IntValue := 0 else IntValue := EnsureRange(Round(FloatValue), 6, 96);
        FFontSizeSecondary := IntValue;
        if Assigned(FFontSizeSecSpin) then
          FFontSizeSecSpin.Value := IntValue;
      end;
    end
    else if SameText(AKey, MANGO_KEY_SENSOR_GROUP_FONT_SIZE) then
    begin
      if TryStrToFloat(StringReplace(Trim(AValue), ',', '.', [rfReplaceAll]), FloatValue, FS) then
      begin
        if FloatValue <= 0.0 then IntValue := 0 else IntValue := EnsureRange(Round(FloatValue), 6, 96);
        FSensorGroupFontSize := IntValue;
        if Assigned(FSensorGrpFontSizeSpin) then
          FSensorGrpFontSizeSpin.Value := IntValue;
      end;
    end
    else if SameText(AKey, MANGO_KEY_SENSOR_HEADER_FONT_SIZE) then
    begin
      if TryStrToFloat(StringReplace(Trim(AValue), ',', '.', [rfReplaceAll]), FloatValue, FS) then
      begin
        if FloatValue <= 0.0 then IntValue := 0 else IntValue := EnsureRange(Round(FloatValue), 6, 96);
        FSensorHeaderFontSize := IntValue;
        if Assigned(FSensorHdrFontSizeSpin) then
          FSensorHdrFontSizeSpin.Value := IntValue;
      end;
    end
    else if SameText(AKey, MANGO_KEY_GRAPH_FONT_SIZE) then
    begin
      if TryStrToFloat(StringReplace(Trim(AValue), ',', '.', [rfReplaceAll]), FloatValue, FS) then
      begin
        if FloatValue <= 0.0 then IntValue := 0 else IntValue := EnsureRange(Round(FloatValue), 6, 96);
        FGraphFontSize := IntValue;
        if Assigned(FGraphFontSizeSpin) then
          FGraphFontSizeSpin.Value := IntValue;
      end;
    end
    else if SameText(AKey, MANGO_KEY_SENSOR_HEADER_MODE) then
    begin
      Token := LowerCase(Trim(AValue));
      if Token = 'block' then
      begin
        FSensorHeaderMode := 'block';
        if Assigned(FSensorHeaderModeCombo) then FSensorHeaderModeCombo.ItemIndex := 1;
      end
      else if Token = 'none' then
      begin
        FSensorHeaderMode := 'none';
        if Assigned(FSensorHeaderModeCombo) then FSensorHeaderModeCombo.ItemIndex := 2;
      end
      else
      begin
        FSensorHeaderMode := 'group';
        if Assigned(FSensorHeaderModeCombo) then FSensorHeaderModeCombo.ItemIndex := 0;
      end;
    end
    else if SameText(AKey, MANGO_KEY_SENSOR_UNIT_MODE) then
    begin
      Token := LowerCase(Trim(AValue));
      if Token = 'column' then
      begin
        FSensorUnitMode := 'column';
        if Assigned(FSensorUnitModeCombo) then FSensorUnitModeCombo.ItemIndex := 1;
      end
      else if Token = 'value' then
      begin
        FSensorUnitMode := 'value';
        if Assigned(FSensorUnitModeCombo) then FSensorUnitModeCombo.ItemIndex := 2;
      end
      else
      begin
        FSensorUnitMode := 'label';
        if Assigned(FSensorUnitModeCombo) then FSensorUnitModeCombo.ItemIndex := 0;
      end;
    end
    else if SameText(AKey, MANGO_KEY_FPS_DISPLAY_MODE) then
    begin
      Token := LowerCase(Trim(AValue));
      if Token = 'table' then
      begin
        FFpsDisplayMode := 'table';
        if Assigned(FFpsDisplayModeCombo) then FFpsDisplayModeCombo.ItemIndex := 1;
      end
      else if Token = 'both' then
      begin
        FFpsDisplayMode := 'both';
        if Assigned(FFpsDisplayModeCombo) then FFpsDisplayModeCombo.ItemIndex := 2;
      end
      else
      begin
        FFpsDisplayMode := 'classic';
        if Assigned(FFpsDisplayModeCombo) then FFpsDisplayModeCombo.ItemIndex := 0;
      end;
    end
    else if SameText(AKey, MANGO_KEY_SENSOR_GROUP_COLOR) then
    begin
      FHasSensorGroupColor := True;
      if Assigned(FSensorGroupColorBtn) then FSensorGroupColorBtn.ButtonColor := HexToColor(AValue);
    end
    else if SameText(AKey, MANGO_KEY_SENSOR_HEADER_COLOR) then
    begin
      FHasSensorHeaderColor := True;
      if Assigned(FSensorHeaderColorBtn) then FSensorHeaderColorBtn.ButtonColor := HexToColor(AValue);
    end
    else if SameText(AKey, MANGO_KEY_SENSOR_LABEL_COLOR) then
    begin
      FHasSensorLabelColor := True;
      if Assigned(FSensorLabelColorBtn) then FSensorLabelColorBtn.ButtonColor := HexToColor(AValue);
    end
    else if SameText(AKey, MANGO_KEY_SENSOR_CUR_COLOR) then
    begin
      FHasSensorCurColor := True;
      if Assigned(FSensorCurColorBtn) then FSensorCurColorBtn.ButtonColor := HexToColor(AValue);
    end
    else if SameText(AKey, MANGO_KEY_SENSOR_MIN_COLOR) then
    begin
      FHasSensorMinColor := True;
      if Assigned(FSensorMinColorBtn) then FSensorMinColorBtn.ButtonColor := HexToColor(AValue);
    end
    else if SameText(AKey, MANGO_KEY_SENSOR_MAX_COLOR) then
    begin
      FHasSensorMaxColor := True;
      if Assigned(FSensorMaxColorBtn) then FSensorMaxColorBtn.ButtonColor := HexToColor(AValue);
    end
    else if SameText(AKey, MANGO_KEY_SENSOR_AVG_COLOR) then
    begin
      FHasSensorAvgColor := True;
      if Assigned(FSensorAvgColorBtn) then FSensorAvgColorBtn.ButtonColor := HexToColor(AValue);
    end
    else if SameText(AKey, MANGO_KEY_FPS_VALUE_COLOR) then
    begin
      FHasFpsValueColor := True;
      if Assigned(FFpsValueColorBtn) then FFpsValueColorBtn.ButtonColor := HexToColor(AValue);
    end
    else if SameText(AKey, MANGO_KEY_FRAMETIME_VALUE_COLOR) then
    begin
      FHasFrametimeValueColor := True;
      if Assigned(FFrametimeValueColorBtn) then FFrametimeValueColorBtn.ButtonColor := HexToColor(AValue);
    end
    else if SameText(AKey, MANGO_KEY_STATUS_COLOR) then
    begin
      FStatusColorConfigured := True;
      if Assigned(FStatusColorBtn) then FStatusColorBtn.ButtonColor := HexToColor(AValue);
    end
    else if SameText(AKey, MANGO_KEY_TOGGLE_HUD_POSITION) then
    begin
      FToggleHudPositionKey := Trim(AValue);
      if Assigned(FPosToggleCaptureBtn) then
      begin
        if FToggleHudPositionKey <> '' then
          FPosToggleCaptureBtn.Caption := '⌨ ' + FToggleHudPositionKey
        else
          FPosToggleCaptureBtn.Caption := '⌨ Default';
      end;
    end
    else if SameText(AKey, MANGO_FLAG_BOTTOM_INFO_VISIBLE) then
      FBottomInfoVisible := (Trim(AValue) <> '0') and not SameText(Trim(AValue), 'false')
    else if SameText(AKey, MANGO_FLAG_DURATION) then
      FSessionDuration := (Trim(AValue) <> '0') and not SameText(Trim(AValue), 'false')
    else if SameText(AKey, MANGO_FLAG_STATS_PAUSED) then
      FStatsPaused := (Trim(AValue) <> '0') and not SameText(Trim(AValue), 'false')
    else if SameText(AKey, MANGO_FLAG_RESET_NOTIFICATION) then
      FResetNotification := (Trim(AValue) <> '0') and not SameText(Trim(AValue), 'false')
    else if SameText(AKey, MANGO_KEY_RESET_STATS) then
    begin
      FResetStatsKey := Trim(AValue);
      if Assigned(FResetStatsEdit) then FResetStatsEdit.Text := FResetStatsKey;
      if Assigned(FResetStatsCaptureBtn) then
      begin
        if FResetStatsKey <> '' then FResetStatsCaptureBtn.Caption := '⌨ ' + FResetStatsKey
        else FResetStatsCaptureBtn.Caption := '⌨ Default';
      end;
    end
    else if SameText(AKey, MANGO_KEY_TOGGLE_STATS_PAUSE) then
    begin
      FToggleStatsPauseKey := Trim(AValue);
      if Assigned(FToggleStatsPauseEdit) then FToggleStatsPauseEdit.Text := FToggleStatsPauseKey;
      if Assigned(FToggleStatsPauseCaptureBtn) then
      begin
        if FToggleStatsPauseKey <> '' then FToggleStatsPauseCaptureBtn.Caption := '⌨ ' + FToggleStatsPauseKey
        else FToggleStatsPauseCaptureBtn.Caption := '⌨ None';
      end;
    end
    else if SameText(AKey, MANGO_FLAG_FRAME_TIMING_DETAILED) then
    begin
      if Assigned(frametimedetailedCheckBox) then
        frametimedetailedCheckBox.Checked := (Trim(AValue) <> '0') and not SameText(Trim(AValue), 'false');
    end
    else if SameText(AKey, MANGO_KEY_FRAMETIME_WIDTH) then
    begin
      FFrametimeWidth := EnsureRange(StrToIntDef(Trim(AValue), 0), 0, 2048);
      if Assigned(FFtWidthSpin) then FFtWidthSpin.Value := FFrametimeWidth;
    end
    else if SameText(AKey, MANGO_KEY_FRAMETIME_HEIGHT) then
    begin
      FFrametimeHeight := EnsureRange(StrToIntDef(Trim(AValue), 0), 0, 600);
      if Assigned(FFtHeightSpin) then FFtHeightSpin.Value := FFrametimeHeight;
    end
    else if SameText(AKey, MANGO_KEY_FRAMETIME_SAMPLES) then
    begin
      FFrametimeSamples := EnsureRange(StrToIntDef(Trim(AValue), 200), 20, 200);
      if Assigned(FFtSamplesSpin) then FFtSamplesSpin.Value := FFrametimeSamples;
    end
    else if SameText(AKey, MANGO_KEY_FRAMETIME_LINE_WIDTH) then
    begin
      if TryStrToFloat(StringReplace(Trim(AValue), ',', '.', [rfReplaceAll]), FloatValue, FS) then
      begin
        FFrametimeLineWidth := EnsureRange(FloatValue, 0.5, 6.0);
        if Assigned(FFtLineWidthSpin) then FFtLineWidthSpin.Value := FFrametimeLineWidth;
      end;
    end
    else if SameText(AKey, MANGO_KEY_FRAMETIME_BG_ALPHA) then
    begin
      if TryStrToFloat(StringReplace(Trim(AValue), ',', '.', [rfReplaceAll]), FloatValue, FS) then
      begin
        if FloatValue < 0.0 then
          FFrametimeBgAlphaPct := -1
        else
          FFrametimeBgAlphaPct := EnsureRange(Round(FloatValue * 100.0), 0, 100);
        if Assigned(FFtBgAlphaSpin) then FFtBgAlphaSpin.Value := FFrametimeBgAlphaPct;
      end;
    end
    else if SameText(AKey, MANGO_FLAG_FRAMETIME_AXIS) then
    begin
      FFrametimeAxisConfigured := True;
      FFrametimeAxis := (Trim(AValue) <> '0') and not SameText(Trim(AValue), 'false');
    end
    else if SameText(AKey, MANGO_KEY_FRAMETIME_SCALE_MIN) then
    begin
      if TryStrToFloat(StringReplace(Trim(AValue), ',', '.', [rfReplaceAll]), FloatValue, FS) then
      begin
        if FloatValue < 0.0 then FFrametimeScaleMin := -1.0
        else FFrametimeScaleMin := EnsureRange(FloatValue, 0.0, 1000.0);
        if Assigned(FFtScaleMinSpin) then FFtScaleMinSpin.Value := FFrametimeScaleMin;
      end;
    end
    else if SameText(AKey, MANGO_KEY_FRAMETIME_SCALE_MAX) then
    begin
      if TryStrToFloat(StringReplace(Trim(AValue), ',', '.', [rfReplaceAll]), FloatValue, FS) then
      begin
        if FloatValue <= 0.0 then FFrametimeScaleMax := -1.0
        else FFrametimeScaleMax := EnsureRange(FloatValue, 0.0, 1000.0);
        if Assigned(FFtScaleMaxSpin) then FFtScaleMaxSpin.Value := FFrametimeScaleMax;
      end;
    end
    else if SameText(AKey, MANGO_FLAG_TEXT_OUTLINE) then
    begin
      if Assigned(textoutlineCheckBox) then
        textoutlineCheckBox.Checked := (Trim(AValue) <> '0') and not SameText(Trim(AValue), 'false');
    end
    else if SameText(AKey, MANGO_KEY_TEXT_OUTLINE_COLOR) then
    begin
      if Assigned(FOutlineColorButton) then
        FOutlineColorButton.ButtonColor := HexToColor(AValue);
    end
    else if SameText(AKey, MANGO_KEY_TEXT_OUTLINE_THICK) then
    begin
      if TryStrToFloat(StringReplace(Trim(AValue), ',', '.', [rfReplaceAll]), FloatValue, FS) then
        if Assigned(FOutlineThickSpin) then
          FOutlineThickSpin.Value := EnsureRange(FloatValue, 0.5, 5.0);
    end
    else if SameText(AKey, MANGO_KEY_ROUND_CORNERS) then
    begin
      if TryStrToInt(AValue, IntValue) then
      begin
        if IntValue = 0 then
        begin
          squareRadioButton.Checked := True;
          roundRadioButton.Checked := False;
        end
        else
        begin
          roundRadioButton.Checked := True;
          squareRadioButton.Checked := False;
        end;
        if Assigned(FroundradiusTrackBar) then
          FroundradiusTrackBar.Position := IntValue;
      end;
    end
    else if SameText(AKey, MANGO_KEY_BG_COLOR) then
      hudbackgroundColorButton.ButtonColor := HexToColor(AValue)
    else if SameText(AKey, MANGO_KEY_FONT_SIZE) then
    begin
      if TryStrToInt(AValue, IntValue) then
      begin
        fontsizeTrackBar.Position := IntValue;
        fontsizevalueLabel.Caption := IntToStr(IntValue) + 'px';
      end;
    end
    else if SameText(AKey, MANGO_KEY_SENSOR_FONT_SIZE) then
    begin
      if TryStrToFloat(StringReplace(Trim(AValue), ',', '.', [rfReplaceAll]), FloatValue, FS) then
      begin
        if FloatValue <= 0.0 then
          IntValue := 0
        else
          IntValue := EnsureRange(Round(FloatValue), 6, 96);
        if Assigned(FSensorFontSizeSpin) then
          FSensorFontSizeSpin.Value := IntValue;
      end;
    end
    else if SameText(AKey, MANGO_KEY_SENSOR_ROW_SPACING) then
    begin
      if TryStrToFloat(StringReplace(Trim(AValue), ',', '.', [rfReplaceAll]), FloatValue, FS) then
        if Assigned(FSensorRowSpSpin) then
          FSensorRowSpSpin.Value := EnsureRange(Round(FloatValue), 0, 32);
    end
    else if SameText(AKey, MANGO_KEY_SENSOR_COL_SPACING) then
    begin
      if TryStrToFloat(StringReplace(Trim(AValue), ',', '.', [rfReplaceAll]), FloatValue, FS) then
        if Assigned(FSensorColSpSpin) then
          FSensorColSpSpin.Value := EnsureRange(Round(FloatValue), 2, 64);
    end
    else if SameText(AKey, MANGO_KEY_SENSOR_GRP_SPACING) then
    begin
      if TryStrToFloat(StringReplace(Trim(AValue), ',', '.', [rfReplaceAll]), FloatValue, FS) then
        if Assigned(FSensorGrpSpSpin) then
          FSensorGrpSpSpin.Value := EnsureRange(Round(FloatValue), 0, 48);
    end
    else if SameText(AKey, MANGO_KEY_TEXT_COLOR) then
      fontColorButton.ButtonColor := HexToColor(AValue)
    else if SameText(AKey, MANGO_KEY_FONT_FILE) then
      fontComboBox.Text := ExtractFileName(AValue)
    else if SameText(AKey, MANGO_KEY_POSITION) then
    begin
      if SameText(AValue, MANGO_POS_TOP_LEFT) then
        topleftRadioButton.Checked := True
      else if SameText(AValue, MANGO_POS_TOP_CENTER) then
        topcenterRadioButton.Checked := True
      else if SameText(AValue, MANGO_POS_TOP_RIGHT) then
        toprightRadioButton.Checked := True
      else if SameText(AValue, MANGO_POS_MIDDLE_LEFT) then
        middleleftRadioButton.Checked := True
      else if SameText(AValue, MANGO_POS_MIDDLE_RIGHT) then
        middlerightRadioButton.Checked := True
      else if SameText(AValue, MANGO_POS_BOTTOM_LEFT) then
        bottomleftRadioButton.Checked := True
      else if SameText(AValue, MANGO_POS_BOTTOM_CENTER) then
        bottomcenterRadioButton.Checked := True
      else if SameText(AValue, MANGO_POS_BOTTOM_RIGHT) then
        bottomrightRadioButton.Checked := True;
    end
    else if SameText(AKey, MANGO_KEY_OFFSET_X) then
    begin
      if TryStrToInt(AValue, IntValue) then
        offsetxSpinEdit.Value := IntValue;
    end
    else if SameText(AKey, MANGO_KEY_OFFSET_Y) then
    begin
      if TryStrToInt(AValue, IntValue) then
        offsetySpinEdit.Value := IntValue;
    end
    else if SameText(AKey, MANGO_KEY_HORIZONTAL_STRETCH) then
      horizontalstrechCheckBox.Checked := True
    else if SameText(AKey, MANGO_KEY_TOGGLE_HUD) then
    begin
      hudonoffComboBox.Text := AValue;
      if Assigned(FVisualCaptureBtn) and (Trim(AValue) <> '') then
        FVisualCaptureBtn.Caption := '⌨ ' + AValue;
    end
    else if SameText(AKey, MANGO_KEY_TABLE_COLS) then
    begin
      if TryStrToInt(AValue, IntValue) then
      begin
        COLUMNS := IntValue;
        columvalueLabel.Caption := AValue;
        UpdateColumnsIndicator;
      end;
    end
    // ============= METRICS TAB =============
    else if SameText(AKey, MANGO_KEY_GPU_TEXT) then
      gpunameEdit.Text := AValue
    else if SameText(AKey, MANGO_KEY_GPU_COLOR) then
      gpuColorButton.ButtonColor := HexToColor(AValue)
    else if SameText(AKey, MANGO_KEY_CPU_TEXT) then
      cpunameEdit.Text := AValue
    else if SameText(AKey, MANGO_KEY_CPU_COLOR) then
      cpuColorButton.ButtonColor := HexToColor(AValue)
    else if SameText(AKey, MANGO_KEY_VRAM_COLOR) then
      vramColorButton.ButtonColor := HexToColor(AValue)
    else if SameText(AKey, MANGO_KEY_RAM_COLOR) then
      ramColorButton.ButtonColor := HexToColor(AValue)
    else if SameText(AKey, MANGO_KEY_IO_COLOR) then
      iordrwColorButton.ButtonColor := HexToColor(AValue)
    else if SameText(AKey, MANGO_KEY_FRAMETIME_COLOR) then
      frametimegraphColorButton.ButtonColor := HexToColor(AValue)
    // ============= PERFORMANCE TAB =============
    else if SameText(AKey, MANGO_KEY_FPS_LIMIT_METHOD) then
    begin
      if SameText(AValue, MANGO_FPS_LATE) then
        fpslimmetComboBox.ItemIndex := 0
      else if SameText(AValue, MANGO_FPS_EARLY) then
        fpslimmetComboBox.ItemIndex := 1;
    end
    else if SameText(AKey, MANGO_KEY_TOGGLE_FPS_LIMIT) then
    begin
      fpslimtoggleComboBox.Text := AValue;
      if Assigned(FLimitCaptureBtn) and (Trim(AValue) <> '') then
        FLimitCaptureBtn.Caption := '⌨ ' + AValue;
    end
    else if SameText(AKey, MANGO_KEY_FPS_LIMIT) then
    begin
      if Assigned(FFpsLimitEdit) then
        FFpsLimitEdit.Text := AValue;
    end
    else if SameText(AKey, MANGO_KEY_VSYNC) then
    begin
      if TryStrToInt(AValue, IntValue) then
        vsyncComboBox.ItemIndex := IntValue;
    end
    else if SameText(AKey, MANGO_KEY_PCI_DEV) then
    begin
      // Written by GOverlay since issue #499: select the GPU by PCI address
      IntValue := FindGpuIndexByPciAddr(GPUPCIADDR, AValue);
      if (IntValue >= 0) and (IntValue < pcidevComboBox.Items.Count) then
        pcidevComboBox.ItemIndex := IntValue;
    end
    else if SameText(AKey, MANGO_KEY_GPU_LIST) then
    begin
      if SameText(AValue, '0,1') then
      begin
        // Tag holds the 1-based position of the combined-GPU entry, 0 when
        // the machine has a single GPU and the entry was never added.
        if pcidevComboBox.Tag > 0 then
          pcidevComboBox.ItemIndex := pcidevComboBox.Tag - 1;
      end
      else if TryStrToInt(AValue, IntValue) then
      begin
        // Older GOverlay versions wrote the combobox index here; keep that
        // selection, the next save turns it into pci_dev
        if (IntValue >= 0) and (IntValue < pcidevComboBox.Items.Count) then
          pcidevComboBox.ItemIndex := IntValue;
      end;
    end
    else if SameText(AKey, MANGO_KEY_GPU_LOAD_COLOR) then
    begin
      ColorList := TStringList.Create;
      try
        ColorList.Delimiter := ',';
        ColorList.StrictDelimiter := True;
        ColorList.DelimitedText := AValue;
        if ColorList.Count >= 3 then
        begin
          gpuload1ColorButton.ButtonColor := HexToColor(ColorList[0]);
          gpuload2ColorButton.ButtonColor := HexToColor(ColorList[1]);
          gpuload3ColorButton.ButtonColor := HexToColor(ColorList[2]);
        end;
      finally
        ColorList.Free;
      end;
    end
    else if SameText(AKey, MANGO_KEY_CPU_LOAD_COLOR) then
    begin
      ColorList := TStringList.Create;
      try
        ColorList.Delimiter := ',';
        ColorList.StrictDelimiter := True;
        ColorList.DelimitedText := AValue;
        if ColorList.Count >= 3 then
        begin
          cpuload1ColorButton.ButtonColor := HexToColor(ColorList[0]);
          cpuload2ColorButton.ButtonColor := HexToColor(ColorList[1]);
          cpuload3ColorButton.ButtonColor := HexToColor(ColorList[2]);
        end;
      finally
        ColorList.Free;
      end;
    end
    else if SameText(AKey, MANGO_KEY_FPS_COLOR) then
    begin
      ColorList := TStringList.Create;
      try
        ColorList.Delimiter := ',';
        ColorList.StrictDelimiter := True;
        ColorList.DelimitedText := AValue;
        if ColorList.Count >= 3 then
        begin
          fpscolor1ColorButton.ButtonColor := HexToColor(ColorList[0]);
          fpscolor2ColorButton.ButtonColor := HexToColor(ColorList[1]);
          fpscolor3ColorButton.ButtonColor := HexToColor(ColorList[2]);
        end;
      finally
        ColorList.Free;
      end;
    end
    else if SameText(AKey, MANGO_KEY_FPS_VALUE) then
    begin
      ColorList := TStringList.Create;
      try
        ColorList.Delimiter := ',';
        ColorList.StrictDelimiter := True;
        ColorList.DelimitedText := AValue;
        if ColorList.Count >= 2 then
        begin
          fpscolor2SpinEdit.Value := StrToIntDef(ColorList[0], fpscolor2SpinEdit.Value);
          fpscolor3SpinEdit.Value := StrToIntDef(ColorList[1], fpscolor3SpinEdit.Value);
        end;
      finally
        ColorList.Free;
      end;
    end
    else if SameText(AKey, MANGO_KEY_GL_VSYNC) then
    begin
      if SameText(AValue, MANGO_GL_VSYNC_MINUS1) then
        glvsyncComboBox.ItemIndex := 0
      else if SameText(AValue, MANGO_GL_VSYNC_0) then
        glvsyncComboBox.ItemIndex := 1
      else if SameText(AValue, MANGO_GL_VSYNC_N) then
        glvsyncComboBox.ItemIndex := 2
      else if SameText(AValue, MANGO_GL_VSYNC_1) then
        glvsyncComboBox.ItemIndex := 3
      else if SameText(AValue, MANGO_GL_VSYNC_4) then
        glvsyncComboBox.ItemIndex := 4;
    end
    else if SameText(AKey, MANGO_KEY_AF) then
    begin
      if TryStrToInt(AValue, IntValue) then
      begin
        afTrackBar.Position := IntValue;
        if afTrackBar.Position = 0 then
          afvalueLabel.Caption := '0 (Off)'
        else
          afvalueLabel.Caption := IntToStr(afTrackBar.Position) + 'x';
      end;
    end
    else if SameText(AKey, MANGO_KEY_PICMIP) then
    begin
      if TryStrToInt(AValue, IntValue) then
      begin
        mipmapTrackBar.Position := IntValue;
        mipmapvalueLabel.Caption := IntToStr(mipmapTrackBar.Position);
      end;
    end
    // ============= EXTRAS TAB =============
    else if SameText(AKey, MANGO_KEY_WINE_COLOR) then
      wineColorButton.ButtonColor := HexToColor(AValue)
    else if SameText(AKey, MANGO_KEY_ENGINE_COLOR) then
      engineColorButton.ButtonColor := HexToColor(AValue)
    else if SameText(AKey, MANGO_KEY_BATTERY_COLOR) then
      batteryColorButton.ButtonColor := HexToColor(AValue)
    else if SameText(AKey, MANGO_KEY_MEDIA_COLOR) then
      mediaColorButton.ButtonColor := HexToColor(AValue)
    else if SameText(AKey, MANGO_KEY_DEVICE_BATTERY) then
      deviceCheckBox.Checked := True
    else if SameText(AKey, MANGO_KEY_OUTPUT_FOLDER) then
    begin
      if (AValue = '') or
         SameText(ExcludeTrailingPathDelimiter(AValue),
                  ExcludeTrailingPathDelimiter(GetGOverlayDataDir())) or
         ((FForm.FActiveGameName <> '') and
          ((SameText(ExcludeTrailingPathDelimiter(AValue),
                     ExcludeTrailingPathDelimiter(FForm.GetGameLogDir('')))) or
           (SameText(ExcludeTrailingPathDelimiter(AValue),
                     ExcludeTrailingPathDelimiter(GetGOverlayDataDir()) + '/logs/global')))) then
        logfolderEdit.Text := FForm.GetGameLogDir(FForm.FActiveGameName)
      else
        logfolderEdit.Text := AValue;
      if (logfolderEdit.Text <> '') and not DirectoryExists(logfolderEdit.Text) then
        try ForceDirectories(logfolderEdit.Text); except end;
    end
    else if SameText(AKey, MANGO_KEY_LOG_DURATION) then
    begin
      if TryStrToInt(AValue, IntValue) then
      begin
        durationTrackBar.Position := IntValue;
        durationvalueLabel.Caption := IntToStr(IntValue) + 's';
      end;
    end
    else if SameText(AKey, MANGO_KEY_AUTOSTART_LOG) then
    begin
      if TryStrToInt(AValue, IntValue) then
      begin
        delayTrackBar.Position := IntValue;
        delayvalueLabel.Caption := IntToStr(IntValue) + 's';
      end;
    end
    else if SameText(AKey, MANGO_KEY_LOG_INTERVAL) then
    begin
      if TryStrToInt(AValue, IntValue) then
      begin
        intervalTrackBar.Position := IntValue;
        intervalvalueLabel.Caption := IntToStr(IntValue) + 'ms';
      end;
    end
    else if SameText(AKey, MANGO_KEY_TOGGLE_LOGGING) then
    begin
      logtoggleComboBox.Text := AValue;
      if Assigned(FLoggingCaptureBtn) and (Trim(AValue) <> '') then
        FLoggingCaptureBtn.Caption := '⌨ ' + AValue;
    end
    else if SameText(AKey, MANGO_KEY_FPS_METRICS) then
    begin
      if (AValue <> 'avg,0.01') and (AValue <> 'avg,0.001') then
        FFpsMetricOptions := AValue
      else
        FFpsMetricOptions := '';
      fpsavgCheckBox.Checked := AValue <> '';
      if Pos(MANGO_FPS_METRICS_1PCT, AValue) > 0 then
      begin
        fpsavgCheckBox.Checked := True;
        fpsavgBitBtn.ImageIndex := 9;
      end
      else if Pos(MANGO_FPS_METRICS_01PCT, AValue) > 0 then
      begin
        fpsavgCheckBox.Checked := True;
        fpsavgBitBtn.ImageIndex := 10;
      end;
    end
    else if SameText(AKey, MANGO_KEY_NETWORK) then
    begin
      networkCheckBox.Checked := True;
      if AValue <> '' then
      begin
        networkComboBox.ItemIndex := -1;
        for j := 0 to networkComboBox.Items.Count - 1 do
        begin
          if SameText(networkComboBox.Items[j], AValue) then
          begin
            networkComboBox.ItemIndex := j;
            Break;
          end;
        end;
        if networkComboBox.ItemIndex = -1 then
        begin
          networkComboBox.Items.Add(AValue);
          networkComboBox.ItemIndex := networkComboBox.Items.Count - 1;
        end;
      end;
    end
    else if SameText(AKey, MANGO_KEY_TIME_FORMAT) then
    begin
      if AValue <> '' then
        FTimeFormat := AValue;
    end
    else if SameText(AKey, MANGO_KEY_EXEC) then
    begin
      if (Pos('uname -r', AValue) > 0) or (Pos('goverlay/distro', AValue) > 0) then
        distroinfoCheckBox.Checked := True;
    end
    else if SameText(AKey, MANGO_KEY_GRAPHS) then
    begin
      GraphTokens := TStringList.Create;
      try
        GraphTokens.Delimiter := ',';
        GraphTokens.StrictDelimiter := True;
        GraphTokens.DelimitedText := AValue;
        for j := 0 to GraphTokens.Count - 1 do
        begin
          Token := Trim(GraphTokens[j]);
          if SameText(Token, 'gpu_load') and Assigned(FgpuavgloadToggle) then
            FgpuavgloadToggle.GraphActive := True
          else if SameText(Token, 'vram') and Assigned(FvramusageToggle) then
            FvramusageToggle.GraphActive := True
          else if SameText(Token, 'gpu_core_clock') and Assigned(FgpufreqToggle) then
            FgpufreqToggle.GraphActive := True
          else if SameText(Token, 'gpu_mem_clock') and Assigned(FgpumemfreqToggle) then
            FgpumemfreqToggle.GraphActive := True
          else if SameText(Token, 'gpu_temp') and Assigned(FgputempToggle) then
            FgputempToggle.GraphActive := True
          else if SameText(Token, 'cpu_load') and Assigned(FcpuavgloadToggle) then
            FcpuavgloadToggle.GraphActive := True
          else if SameText(Token, 'cpu_temp') and Assigned(FcputempToggle) then
            FcputempToggle.GraphActive := True
          else if SameText(Token, 'ram') and Assigned(FramusageToggle) then
            FramusageToggle.GraphActive := True;
        end;
      finally
        GraphTokens.Free;
      end;
    end;
  end;
end;

procedure TMangoHudUiHelper.SaveMangoHudConfig;
var
  Settings: TMangoHudSettings;
  ErrMsg: string;
begin
  if MANGOHUDCFGFILE = '' then Exit;

  with FForm do
  begin
    EnsureActiveGameProfilePromoted;
    // Initialize TMangoHudSettings record
    FillChar(Settings, SizeOf(Settings), 0);
    Settings.MangoHudCfgFile := MANGOHUDCFGFILE;
    Settings.Version := GVERSION;
    Settings.Channel := GCHANNEL;
    Settings.ActiveGameName := FActiveGameName;
    // Propagate fps_only preset state — when True, SaveMangoHudConfigCore writes
    // only the fps_only token and skips the full config generation below.
    Settings.FpsOnly := FFpsOnly;
    Settings.HardwareSensorLines := FSensorLines;
    Settings.SensorDiagnostics := FSensorDiagnostics;
    Settings.SensorMaxRows := FSensorMaxRows;
    Settings.SensorMaxRowsConfigured := True;
    Settings.SensorLayout := FSensorLayout;
    Settings.SensorColumns := FSensorColumns;
    Settings.SensorShowCurrentConfigured := True;
    Settings.SensorShowCurrent := FSensorShowCurrent;
    Settings.SensorShowMin := FSensorShowMin;
    Settings.SensorShowMax := FSensorShowMax;
    Settings.SensorShowAvg := FSensorShowAvg;
    Settings.SensorAvgWindowMs := FSensorAvgWindowMs;
    Settings.SensorShowLimits := FSensorShowLimits;
    Settings.SensorShowAlarms := FSensorShowAlarms;
    Settings.SensorShowUnavailable := FSensorShowUnavailable;
    Settings.SensorShowUnverified := FSensorShowUnverified;
    Settings.ShowSensorsConfigured := True;
    Settings.ShowSensors := FSensorShowTable;
    Settings.ResetSensorMetricsKey := FResetSensorMetricsKey;
    Settings.ResetFpsMetricsKey := FResetFpsMetricsKey;
    Settings.FpsMetricOptions := FFpsMetricOptions;

    // MangoHud-next typography, colors, header/fps display modes, frametime styling, section visibility & stats control
    Settings.FontScaleConfigured := Assigned(FFontScaleSpin);
    Settings.FontScale := FFontScale;
    Settings.FontSizeSecondary := FFontSizeSecondary;
    Settings.HudDpiScale := FHudDpiScale;
    Settings.SensorGroupFontSize := FSensorGroupFontSize;
    Settings.SensorHeaderFontSize := FSensorHeaderFontSize;
    Settings.GraphFontSize := FGraphFontSize;
    Settings.SensorHeaderMode := FSensorHeaderMode;
    Settings.SensorUnitMode := FSensorUnitMode;
    Settings.FpsDisplayMode := FFpsDisplayMode;
    Settings.FrametimeWidth := FFrametimeWidth;
    Settings.FrametimeHeight := FFrametimeHeight;
    Settings.FrametimeLineWidthConfigured := True;
    Settings.FrametimeLineWidth := FFrametimeLineWidth;
    Settings.FrametimeBgAlphaConfigured := FFrametimeBgAlphaPct >= 0;
    Settings.FrametimeBgAlphaPercent := FFrametimeBgAlphaPct;
    Settings.FrametimeAxisConfigured := FFrametimeAxisConfigured;
    Settings.FrametimeAxis := FFrametimeAxis;
    Settings.FrametimeScaleMinConfigured := FFrametimeScaleMin >= 0.0;
    Settings.FrametimeScaleMin := FFrametimeScaleMin;
    Settings.FrametimeScaleMaxConfigured := FFrametimeScaleMax > 0.0;
    Settings.FrametimeScaleMax := FFrametimeScaleMax;
    Settings.FrametimeSamplesConfigured := True;
    Settings.FrametimeSamples := FFrametimeSamples;
    Settings.BottomInfoVisibleConfigured := True;
    Settings.BottomInfoVisible := FBottomInfoVisible;
    Settings.SessionDuration := FSessionDuration;
    Settings.StatsPaused := FStatsPaused;
    Settings.ResetStatsKey := FResetStatsKey;
    Settings.ToggleStatsPauseKey := FToggleStatsPauseKey;
    Settings.ResetNotification := FResetNotification;
    Settings.ToggleHudPositionKey := FToggleHudPositionKey;
    Settings.HasSensorGroupColor := FHasSensorGroupColor;
    if Assigned(FSensorGroupColorBtn) then Settings.SensorGroupColor := FSensorGroupColorBtn.ButtonColor;
    Settings.HasSensorHeaderColor := FHasSensorHeaderColor;
    if Assigned(FSensorHeaderColorBtn) then Settings.SensorHeaderColor := FSensorHeaderColorBtn.ButtonColor;
    Settings.HasSensorLabelColor := FHasSensorLabelColor;
    if Assigned(FSensorLabelColorBtn) then Settings.SensorLabelColor := FSensorLabelColorBtn.ButtonColor;
    Settings.HasSensorCurColor := FHasSensorCurColor;
    if Assigned(FSensorCurColorBtn) then Settings.SensorCurColor := FSensorCurColorBtn.ButtonColor;
    Settings.HasSensorMinColor := FHasSensorMinColor;
    if Assigned(FSensorMinColorBtn) then Settings.SensorMinColor := FSensorMinColorBtn.ButtonColor;
    Settings.HasSensorMaxColor := FHasSensorMaxColor;
    if Assigned(FSensorMaxColorBtn) then Settings.SensorMaxColor := FSensorMaxColorBtn.ButtonColor;
    Settings.HasSensorAvgColor := FHasSensorAvgColor;
    if Assigned(FSensorAvgColorBtn) then Settings.SensorAvgColor := FSensorAvgColorBtn.ButtonColor;
    Settings.HasFpsValueColor := FHasFpsValueColor;
    if Assigned(FFpsValueColorBtn) then Settings.FpsValueColor := FFpsValueColorBtn.ButtonColor;
    Settings.HasFrametimeValueColor := FHasFrametimeValueColor;
    if Assigned(FFrametimeValueColorBtn) then Settings.FrametimeValueColor := FFrametimeValueColorBtn.ButtonColor;
    Settings.StatusColorConfigured := FStatusColorConfigured;
    if Assigned(FStatusColorBtn) then Settings.StatusColor := FStatusColorBtn.ButtonColor;
    Settings.TextShadowColorConfigured := FTextShadowColorConfigured;
    if Assigned(FTextShadowColorBtn) then Settings.TextShadowColor := FTextShadowColorBtn.ButtonColor;

    // Visual Tab
    Settings.HudTitle := hudtitleEdit.Text;
    Settings.Horizontal := horizontalRadioButton.Checked;
    Settings.TranspPosition := transpTrackBar.Position;
    Settings.TranspPercent := FBgAlphaPct;
    Settings.TranspPercentConfigured := True;
    Settings.SensorBgAlphaEnabled := FSensorBgAlphaEnabled;
    Settings.SensorBgAlphaPercent := FSensorBgAlphaPct;
    Settings.RoundCorners := roundRadioButton.Checked;
    Settings.HudBackgroundColor := hudbackgroundColorButton.ButtonColor;
    if fontComboBox.ItemIndex > 0 then
      Settings.FontText := fontComboBox.Text
    else
      Settings.FontText := '';
    Settings.FontSize := fontsizeTrackBar.Position;
    if Assigned(FSensorFontSizeSpin) then
      Settings.SensorFontSize := FSensorFontSizeSpin.Value
    else
      Settings.SensorFontSize := 0;
    Settings.FontColor := fontColorButton.ButtonColor;
    Settings.TextAlphaPercent := FTextAlphaPct;
    Settings.TextAlphaConfigured := True;

    if topleftRadioButton.Checked then
      Settings.Position := 'top-left'
    else if topcenterRadioButton.Checked then
      Settings.Position := 'top-center'
    else if toprightRadioButton.Checked then
      Settings.Position := 'top-right'
    else if middleleftRadioButton.Checked then
      Settings.Position := 'middle-left'
    else if middlerightRadioButton.Checked then
      Settings.Position := 'middle-right'
    else if bottomleftRadioButton.Checked then
      Settings.Position := 'bottom-left'
    else if bottomcenterRadioButton.Checked then
      Settings.Position := 'bottom-center'
    else if bottomrightRadioButton.Checked then
      Settings.Position := 'bottom-right';

    Settings.OffsetX := offsetxSpinEdit.Value;
    Settings.OffsetY := offsetySpinEdit.Value;
    Settings.ToggleHudKey := Trim(hudonoffComboBox.Text);
    Settings.HideHud := hidehudCheckBox.Checked;
    Settings.HudCompact := hudcompactCheckBox.Checked;
    Settings.HudNoMargin := Assigned(FhudnomarginToggle) and FhudnomarginToggle.Checked;
    if Assigned(FroundradiusTrackBar) then
      Settings.RoundCornerRadius := FroundradiusTrackBar.Position;
    Settings.HorizontalStretch := horizontalstrechCheckBox.Checked;
    Settings.TextShadow := Assigned(FtextshadowToggle) and FtextshadowToggle.Checked;
    Settings.TextOutlineConfigured := True;
    if Assigned(textoutlineCheckBox) then
      Settings.TextOutline := textoutlineCheckBox.Checked
    else
      Settings.TextOutline := True;
    if Assigned(FOutlineColorButton) then
    begin
      Settings.TextOutlineColor := FOutlineColorButton.ButtonColor;
      Settings.TextOutlineColorConfigured := True;
    end;
    if Assigned(FOutlineThickSpin) then
    begin
      Settings.TextOutlineThickness := FOutlineThickSpin.Value;
      Settings.TextOutlineThicknessConfigured := True;
    end;
    if Assigned(FSensorRowSpSpin) and Assigned(FSensorColSpSpin) and Assigned(FSensorGrpSpSpin) then
    begin
      Settings.SensorSpacingConfigured := True;
      Settings.SensorRowSpacing := FSensorRowSpSpin.Value;
      Settings.SensorColSpacing := FSensorColSpSpin.Value;
      Settings.SensorGroupSpacing := FSensorGrpSpSpin.Value;
    end;

    Settings.PciDevIndex := pcidevComboBox.ItemIndex;
    Settings.PciDevCount := pcidevComboBox.Items.Count;
    if (pcidevComboBox.Tag > 0) and (pcidevComboBox.ItemIndex = pcidevComboBox.Tag - 1) then
      Settings.PciDevText := MANGO_PCIDEV_BOTH_GPUS
    else if pcidevComboBox.ItemIndex <> -1 then
      Settings.PciDevText := pcidevComboBox.Items[pcidevComboBox.ItemIndex]
    else
      Settings.PciDevText := '';
    Settings.PciDevAddr := '';
    if Assigned(GPUPCIADDR) and (pcidevComboBox.ItemIndex >= 0) and
       (pcidevComboBox.ItemIndex < GPUPCIADDR.Count) then
      Settings.PciDevAddr := GPUPCIADDR[pcidevComboBox.ItemIndex];

    Settings.TableColumns := columvalueLabel.Caption;

    // Metrics Tab - GPU
    Settings.GpuText := gpunameEdit.Text;
    Settings.GpuAvgLoad := gpuavgloadCheckBox.Checked;
    Settings.GpuLoadColorChecked := gpuloadcolorCheckBox.Checked;
    Settings.GpuLoadColors[0] := gpuload1ColorButton.ButtonColor;
    Settings.GpuLoadColors[1] := gpuload2ColorButton.ButtonColor;
    Settings.GpuLoadColors[2] := gpuload3ColorButton.ButtonColor;
    Settings.VramUsage := vramusageCheckBox.Checked;
    Settings.VramColor := vramColorButton.ButtonColor;
    Settings.GpuFreq := gpufreqCheckBox.Checked;
    Settings.GpuMemFreq := gpumemfreqCheckBox.Checked;
    Settings.GpuTemp := gputempCheckBox.Checked;
    Settings.GpuMemTemp := gpumemtempCheckBox.Checked;
    Settings.GpuJuncTemp := gpujunctempCheckBox.Checked;
    Settings.GpuFan := gpufanCheckBox.Checked;
    Settings.GpuPower := gpupowerCheckBox.Checked;
    Settings.GpuPowerLimit := gpupowerlimitCheckBox.Checked;
    Settings.GpuEfficiency := gpuefficiencyCheckBox.Checked;
    if gpuframesjouleBitBtn.Tag = 1 then
      Settings.GpuFramesJouleCaption := MANGO_CAPTION_JOULES_PER_FRAME
    else
      Settings.GpuFramesJouleCaption := MANGO_CAPTION_FRAMES_PER_JOULE;
    Settings.GpuVoltage := gpuvoltageCheckBox.Checked;
    Settings.GpuThrottling := gputhrottlingCheckBox.Checked;
    Settings.GpuThrottlingGraph := gputhrottlinggraphCheckBox.Checked;
    Settings.GpuModel := gpumodelCheckBox.Checked;
    Settings.VulkanDriver := vulkandriverCheckBox.Checked;
    Settings.GpuColor := gpuColorButton.ButtonColor;

    // Metrics Tab - CPU
    Settings.CpuText := cpunameEdit.Text;
    Settings.CpuAvgLoad := cpuavgloadCheckBox.Checked;
    Settings.CpuLoadCore := cpuloadcoreCheckBox.Checked;
    if coreloadtypeBitBtn.ImageIndex = 7 then
      Settings.CoreLoadTypeCaption := MANGO_CAPTION_CORE_GRAPH
    else
      Settings.CoreLoadTypeCaption := MANGO_CAPTION_CORE_PERCENT;
    Settings.CpuLoadColorChecked := cpuloadcolorCheckBox.Checked;
    Settings.CpuLoadColors[0] := cpuload1ColorButton.ButtonColor;
    Settings.CpuLoadColors[1] := cpuload2ColorButton.ButtonColor;
    Settings.CpuLoadColors[2] := cpuload3ColorButton.ButtonColor;
    Settings.CpuFreq := cpufreqCheckBox.Checked;
    Settings.CpuTemp := cputempCheckBox.Checked;
    Settings.CpuPower := cpupowerCheckBox.Checked;
    Settings.CpuEfficiency := cpuefficiencyCheckBox.Checked;
    Settings.CpuCoreType := cpucoretypeCheckBox.Checked;
    Settings.CpuColor := cpuColorButton.ButtonColor;

    // Metrics Tab - Memory/IO
    Settings.DiskIo := diskioCheckBox.Checked;
    Settings.IoColor := iordrwColorButton.ButtonColor;
    Settings.SwapUsage := swapusageCheckBox.Checked;
    Settings.RamUsage := ramusageCheckBox.Checked;
    Settings.RamColor := ramColorButton.ButtonColor;
    Settings.RamTemp := ramtempCheckBox.Checked;
    Settings.ProcMem := procmemCheckBox.Checked;
    Settings.ProcVram := procvramCheckBox.Checked;

    // Metrics Tab - Graphs
    if Assigned(FgpuavgloadToggle) then
      Settings.GraphGpuLoad := FgpuavgloadToggle.GraphActive;
    if Assigned(FvramusageToggle) then
      Settings.GraphVram := FvramusageToggle.GraphActive;
    if Assigned(FgpufreqToggle) then
      Settings.GraphGpuCoreClock := FgpufreqToggle.GraphActive;
    if Assigned(FgpumemfreqToggle) then
      Settings.GraphGpuMemClock := FgpumemfreqToggle.GraphActive;
    if Assigned(FgputempToggle) then
      Settings.GraphGpuTemp := FgputempToggle.GraphActive;
    if Assigned(FcpuavgloadToggle) then
      Settings.GraphCpuLoad := FcpuavgloadToggle.GraphActive;
    if Assigned(FcputempToggle) then
      Settings.GraphCpuTemp := FcputempToggle.GraphActive;
    if Assigned(FramusageToggle) then
      Settings.GraphRam := FramusageToggle.GraphActive;

    // Metrics Tab - Other
    Settings.Battery := batteryCheckBox.Checked;
    Settings.BatteryColor := batteryColorButton.ButtonColor;
    Settings.BatteryWatt := batterywattCheckBox.Checked;
    Settings.BatteryTime := batterytimeCheckBox.Checked;
    Settings.Device := deviceCheckBox.Checked;
    Settings.Fps := fpsCheckBox.Checked;
    Settings.FpsAvg := fpsavgCheckBox.Checked;
    if fpsavgBitBtn.ImageIndex = 9 then
      Settings.FpsAvgCaption := MANGO_CAPTION_FPS_1PCT_LOW
    else
      Settings.FpsAvgCaption := MANGO_CAPTION_FPS_01PCT_LOW;
    Settings.FrametimeGraph := frametimegraphCheckBox.Checked;
    if Assigned(frametimedetailedCheckBox) then
      Settings.FrametimeDetailed := frametimedetailedCheckBox.Checked and frametimegraphCheckBox.Checked
    else
      Settings.FrametimeDetailed := False;
    Settings.FrametimeGraphColor := frametimegraphColorButton.ButtonColor;
    if frametimetypeBitBtn.ImageIndex = 7 then
      Settings.FrametimeTypeCaption := MANGO_CAPTION_FRAMETIME_HIST
    else
      Settings.FrametimeTypeCaption := MANGO_CAPTION_FRAMETIME_CURVE;
    Settings.FrameCount := framecountCheckBox.Checked;
    Settings.EngineVersion := engineversionCheckBox.Checked;
    Settings.EngineColor := engineColorButton.ButtonColor;
    Settings.EngineShort := engineshortCheckBox.Checked;
    Settings.Arch := archCheckBox.Checked;
    Settings.Wine := wineCheckBox.Checked;
    Settings.WineColor := wineColorButton.ButtonColor;
    Settings.Winesync := winesyncCheckBox.Checked;
    Settings.DxApi := dxapiCheckBox.Checked;

    // Performance Tab
    Settings.ShowFpsLim := showfpslimCheckBox.Checked;
    Settings.FpsLimMetItemIndex := fpslimmetComboBox.ItemIndex;
    Settings.FpsLimToggleText := fpslimtoggleComboBox.Text;
    if Assigned(FFpsLimitEdit) then
      Settings.FpsLimitText := FFpsLimitEdit.Text
    else
      Settings.FpsLimitText := '';
    Settings.Resolution := resolutionCheckBox.Checked;
    Settings.RefreshRate := refreshrateCheckBox.Checked;
    Settings.Fcat := fcatCheckBox.Checked;
    Settings.FexStats := fexstatsCheckBox.Checked;
    Settings.Fsr := fsrCheckBox.Checked;
    Settings.Hdr := hdrCheckBox.Checked;
    Settings.Vps := vpsCheckBox.Checked;
    Settings.Fahrenheit := fahrenheitCheckBox.Checked;
    Settings.GamemodeStatus := gamemodestatusCheckBox.Checked;
    Settings.VkbasaltStatus := vkbasaltstatusCheckBox.Checked;
    Settings.VsyncItemIndex := vsyncComboBox.ItemIndex;
    Settings.GlvsyncItemIndex := glvsyncComboBox.ItemIndex;
    Settings.FilterItemIndex := filterRadioGroup.ItemIndex;
    Settings.AfPosition := afTrackBar.Position;
    Settings.MipmapPosition := mipmapTrackBar.Position;
    Settings.FpsColorChecked := fpscolorCheckBox.Checked;
    Settings.FpsColors[0] := fpscolor1ColorButton.ButtonColor;
    Settings.FpsColors[1] := fpscolor2ColorButton.ButtonColor;
    Settings.FpsColors[2] := fpscolor3ColorButton.ButtonColor;
    Settings.FpsColorValues[0] := fpscolor2SpinEdit.Value;
    Settings.FpsColorValues[1] := fpscolor3SpinEdit.Value;

    // Extras Tab
    Settings.DistroInfo := distroinfoCheckBox.Checked;
    Settings.DisplayServer := displayserverCheckBox.Checked;
    Settings.Time := timeCheckBox.Checked;
    Settings.TimeFormat := FTimeFormat;
    Settings.HudVersion := hudversionCheckBox.Checked;
    Settings.Media := mediaCheckBox.Checked;
    Settings.MediaColor := mediaColorButton.ButtonColor;
    Settings.Network := networkCheckBox.Checked;
    Settings.NetworkItemIndex := networkComboBox.ItemIndex;
    if networkComboBox.ItemIndex <> -1 then
      Settings.NetworkInterfaceText := networkComboBox.Items[networkComboBox.ItemIndex]
    else
      Settings.NetworkInterfaceText := '';
    Settings.LogFolder := logfolderEdit.Text;
    Settings.Duration := durationTrackBar.Position;
    Settings.Delay := delayTrackBar.Position;
    Settings.Interval := intervalTrackBar.Position;
    Settings.LogToggleText := logtoggleComboBox.Text;
    Settings.Versioning := versioningCheckBox.Checked;
    Settings.AutoUpload := autouploadCheckBox.Checked;

    if not overlay_config.SaveMangoHudConfigCore(Settings, fontComboBox.Items, ErrMsg) then
    begin
      if ErrMsg <> '' then
        FForm.ShowStatusMessage('Error saving MangoHud config: ' + ErrMsg);
    end;
  end;
end;

end.