unit mangohud_next_ui;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  Buttons, ComCtrls, Spin, Math, LCLIntf, LCLType, Process,
  themeunit, constants, configmanager, toggle_switch, mangohud_next_config,
  mangohud_next_themes, mangohud_next_themes_dialog;

type
  { TMangoHudNextUiHelper }
  TMangoHudNextUiHelper = class(TObject)
  private
    FOwnerForm: TForm;
    FPageControl: TPageControl;
    FConfig: TMangoHudNextConfig;
    FUpdating: Boolean;
    FOnConfigSaved: TNotifyEvent;

    // Tab sheets
    FPresetTab: TTabSheet;
    FVisualTab: TTabSheet;
    FPerfTab: TTabSheet;
    FMetricsTab: TTabSheet;
    FExtrasTab: TTabSheet;
    FYamlTab: TTabSheet;

    // Scroll boxes & card lists for theming
    FScrollBoxes: array[1..5] of TScrollBox;
    FBgPanels: array[1..5] of TPanel;
    FCards: TFPList;
    FSubCards: TFPList;
    FTitles: TFPList;
    FSecTitles: TFPList;
    FSubLabels: TFPList;
    FToggles: TFPList;
    FColorBtns: TFPList;
    FInputs: TFPList;
    FButtons: TFPList;
    FPresetsScrollBox: TScrollBox;
    FPresetsWrapper: TPanel;
    FLayoutsHeaderLbl: TLabel;
    FLayoutsOverrideLbl: TLabel;
    FColorHeaderLbl: TLabel;
    FThemesHeaderLbl: TLabel;
    FBrowseThemesBtn: TBitBtn;
    FClearThemeBtn: TBitBtn;
    FPresetCards: array[0..4] of TPanel;
    FPresetTitles: array[0..4] of TLabel;
    FPresetImages: array[0..4] of TImage;
    FPresetHasIcon: array[0..4] of Boolean;
    FColorCards: array[0..3] of TPanel;
    FColorTitles: array[0..3] of TLabel;
    FColorImages: array[0..3] of TImage;
    FActiveThemeCard: TPanel;
    FActiveThemeTitleLbl: TLabel;
    FActiveThemeMetaLbl: TLabel;
    FActiveThemeDescLbl: TLabel;
    FActiveThemePreview: TPicture;
    FActiveThemeCardId: string;
    FVisibleThemeCardCount: Integer;
    FThemeRegistry: TMangoHudNextThemeRegistry;
    FThemeBanners: array[1..4] of TPanel;
    FThemeBannerLabels: array[1..4] of TLabel;
    FHoveredPresetCard: TPanel;

    // Visual tab cards & controls
    FVisTypoCard, FVisScreenCard, FVisCanvasCard, FVisFlowCard, FVisOutputCard: TPanel;
    FPosXSpin, FPosYSpin: TSpinEdit;
    FBgToggle, FTrimBgToggle, FDebugBoxesToggle, FUseIconsToggle, FNoDisplayToggle: TToggleSwitch;
    FPaddingSpin, FColGapSpin, FRowGapSpin, FFontSizeSpin: TSpinEdit;
    FFontEdit: TEdit;
    FOutputCombo: TComboBox;
    FTextColorBtn: TColorButton;
    FVisFontLbl, FVisFontSizeLbl, FVisTextColLbl, FVisPosXLbl, FVisPosYLbl: TLabel;
    FVisPadLbl, FVisColGapLbl, FVisRowGapLbl, FVisOutputLbl: TLabel;
    FToggleHudBtn: TBitBtn;

    // Performance tab cards & controls
    FPerfCard0, FPerfCard1: TPanel;
    FPerfRateSec, FPerfDispSec, FPerfFpsSec, FPerfTimeSec: TPanel;
    FFpsLimitSpin: TFloatSpinEdit;
    FFpsLimitLbl: TLabel;
    FEngineColorBtn: TColorButton;
    FEngineNameToggle, FVkDriverToggle, FFpsToggle, FFrametimeToggle: TToggleSwitch;
    FFrametimeMinMaxToggle, FFrametimeGraphToggle, FRefreshFpsToggle: TToggleSwitch;
    FAppFpsToggle, FHudFpsToggle, FFrameCountToggle, FHdrToggle, FAntiLagToggle, FResToggle: TToggleSwitch;

    // Metrics tab cards & controls
    FMtGpuCard, FMtCpuCard, FMtMemCard: TPanel;
    FGpuTitleLbl, FCpuTitleLbl, FMemTitleLbl: TLabel;
    FGpuCoreSec, FGpuThermalSec, FGpuPowerSec, FGpuInfoSec: TPanel;
    FCpuCoreSec, FCpuThermalSec, FMemSwapSec: TPanel;
    FGpuColorBtn, FVramColorBtn, FCpuColorBtn, FRamColorBtn: TColorButton;
    FGpuLabelEdit, FCpuLabelEdit: TEdit;
    FGpuIdxLbl, FCpuSensorLbl: TLabel;
    FGpuIdxSpin: TSpinEdit;
    FGpuNameToggle, FGpuLoadToggle, FGpuTempToggle, FGpuJuncToggle: TToggleSwitch;
    FGpuClockToggle, FGpuPowerToggle, FGpuPowerLimToggle, FGpuVoltToggle, FGpuFanToggle: TToggleSwitch;
    FVramUsedToggle, FVramTotalToggle, FGttUsedToggle, FVramClockToggle, FVramTempToggle: TToggleSwitch;
    FProcGpuLoadToggle, FProcVramToggle: TToggleSwitch;
    FCpuLoadToggle, FCpuMaxLoadToggle, FCpuFreqToggle, FCpuTempToggle: TToggleSwitch;
    FCpuPowerToggle, FCpuUncoreToggle, FCpuPerCoreToggle: TToggleSwitch;
    FCpuSensorEdit: TEdit;
    FRamUsedToggle, FRamTotalToggle, FSwapUsedToggle, FRamTempToggle: TToggleSwitch;

    // Extras tab cards & controls
    FExtSysCard, FExtExecCard: TPanel;
    FExtPlatSec, FExtWineSec, FExtGameSec, FExtHwSec, FExtCmdSec, FExtBlSec: TPanel;
    FOsNameToggle, FKernelToggle, FSessionToggle, FArchToggle, FClientExeToggle: TToggleSwitch;
    FCpuNameToggle, FCpuGovToggle, FPowerProfToggle, FWineVerToggle, FWineSyncToggle: TToggleSwitch;
    FGameModeToggle, FVkBasaltToggle, FMediaToggle, FRememberFocusToggle: TToggleSwitch;
    FExecLabelEdit, FExecCmdEdit: TEdit;
    FExecLabelLbl, FExecCmdLbl, FBlLbl: TLabel;
    FBlacklistMemo: TMemo;

    // YAML tab card & controls
    FYamlCard: TPanel;
    FCustomYamlToggle: TToggleSwitch;
    FYamlStatusLabel: TLabel;
    FYamlMemo: TMemo;
    FApplyYamlBtn, FResetYamlBtn, FOpenYamlBtn: TBitBtn;

    function CreateTab(const ACaption: string; AIdx: Integer): TTabSheet;
    function MakeMainCard(AParent: TWinControl; const ATitle: string; out ATitleLbl: TLabel): TPanel;
    function MakeSubSec(AParent: TPanel; const ATitle: string; out ATitleLbl: TLabel): TPanel;
    function CreateToggle(AParent: TWinControl; const ACaption: string; const AHint: string = ''): TToggleSwitch;
    function CreateColorBtn(AParent: TWinControl; const AHint: string; ASize: Integer = 22): TColorButton;
    function CreateLabeledEdit(AParent: TWinControl; const ACaption: string; AWidth: Integer;
      out ALbl: TLabel): TEdit;
    function CreateLabeledSpin(AParent: TWinControl; const ACaption: string; AMin, AMax: Integer;
      out ALbl: TLabel): TSpinEdit;

    procedure BgPanelPaint(Sender: TObject);
    procedure CardSubPaint(Sender: TObject);
    procedure TabScrollBoxResize(Sender: TObject);
    procedure ColorButtonChanged(Sender: TObject);

    procedure ReflowVisualTab(AW, AH: Integer);
    procedure ReflowPerfTab(AW, AH: Integer);
    procedure ReflowMetricsTab(AW, AH: Integer);
    procedure ReflowExtrasTab(AW, AH: Integer);
    procedure ReflowYamlTab(AW, AH: Integer);

    procedure BuildPresetsTab;
    procedure BuildVisualTab;
    procedure BuildPerformanceTab;
    procedure BuildMetricsTab;
    procedure BuildExtrasTab;
    procedure BuildYamlTab;

    procedure PresetCardClick(Sender: TObject);
    procedure PresetCardMouseEnter(Sender: TObject);
    procedure PresetCardMouseLeave(Sender: TObject);
    procedure PresetsScrollBoxResize(Sender: TObject);
    procedure PresetsWrapperPaint(Sender: TObject);
    procedure LayoutCardPaint(Sender: TObject);
    procedure ColorCardPaint(Sender: TObject);
    procedure ActiveThemeCardPaint(Sender: TObject);
    procedure ThemeBannerPaint(Sender: TObject);
    procedure BrowseThemesBtnClick(Sender: TObject);
    procedure ClearThemeBtnClick(Sender: TObject);
    procedure CreateThemeBanners;
    procedure UpdateThemeModeBanners;
    procedure LayoutActiveThemeCard;
    procedure StyleActiveThemeButtons;
    procedure RefreshThemeStrip;
    function GetBuiltInThemesDir: string;
    procedure DrawCardChrome(ACard: TPanel; AIsSelected, AIsHovered: Boolean;
      AShowBottomAccent: Boolean = True; ADimmed: Boolean = False);
    procedure DrawLayoutPreview(ACanvas: TCanvas; ACardIdx: Integer; AIsLight: Boolean);
    procedure ControlChanged(Sender: TObject);
    procedure ToggleHudLiveClick(Sender: TObject);
    procedure CustomYamlToggleChanged(Sender: TObject);
    procedure ApplyYamlBtnClick(Sender: TObject);
    procedure ResetYamlBtnClick(Sender: TObject);
    procedure OpenYamlBtnClick(Sender: TObject);

    procedure SyncControlsFromConfig;
    procedure SyncConfigFromControls;
    procedure UpdatePresetCardStyles;
    procedure UpdateYamlTabState;
  public
    constructor Create(AOwnerForm: TForm; APageControl: TPageControl);
    destructor Destroy; override;

    procedure LoadConfig;
    procedure SaveConfig;
    procedure ApplyTheme;
    procedure Reflow(AContentW, AContentH: Integer);
    procedure RefreshYamlPreview;
    procedure ReloadThemes;
    procedure SelectPreset(APreset: TMangoHudNextPreset);
    procedure SelectColorTheme(ATheme: TMangoHudNextColorTheme);
    procedure SelectTheme(const AThemeId: string);
    procedure ClearTheme;
    procedure EditThemeInYaml(const AThemeId: string);
    procedure SetCustomYamlMode(AEnabled: Boolean);
    function OwnsTabSheet(ATab: TTabSheet): Boolean;
    function GetThemeCardId(AIndex: Integer): string;
    function IsThemeBannerVisible(ATabIdx: Integer): Boolean;

    property PresetTabSheet: TTabSheet read FPresetTab;
    property VisualTabSheet: TTabSheet read FVisualTab;
    property PerformanceTabSheet: TTabSheet read FPerfTab;
    property MetricsTabSheet: TTabSheet read FMetricsTab;
    property ExtrasTabSheet: TTabSheet read FExtrasTab;
    property YamlTabSheet: TTabSheet read FYamlTab;
    property Config: TMangoHudNextConfig read FConfig;
    property ThemeRegistry: TMangoHudNextThemeRegistry read FThemeRegistry;
    property ActiveThemeCard: TPanel read FActiveThemeCard;
    property BrowseThemesBtn: TBitBtn read FBrowseThemesBtn;
    property ClearThemeBtn: TBitBtn read FClearThemeBtn;
    property VisibleThemeCardCount: Integer read FVisibleThemeCardCount;
    property YamlMemo: TMemo read FYamlMemo;
    property CustomYamlToggle: TToggleSwitch read FCustomYamlToggle;
    property OnConfigSaved: TNotifyEvent read FOnConfigSaved write FOnConfigSaved;
  end;

implementation

uses
  {$IFDEF LCLqt6}
  qt6,
  qtobjects,
  {$ELSE}
  qt5,
  {$ENDIF}
  qtwidgets,
  apputils, systemdetector, overlayunit;

const
  PRESET_WRAPPER_W     = 829;
  PRESET_OUTER_PAD     = 20;
  PRESET_CARD_GAP      = 14;
  PRESET_CARD_W        = 134;
  PRESET_CARD_H        = 134;
  ACTIVE_THEME_CARD_H  = 98;
  ACTIVE_THEME_THUMB_W = 152;
  THEME_BANNER_H       = 36;
  PRESET_MIN_GAP   = 8;
  LAYOUT_PRESETS: array[0..4] of TMangoHudNextPreset = (
    mnpDefault, mnpDetailed, mnpMinimalHorizontal, mnpFpsOnly, mnpMultiWindow
  );
  COLOR_THEMES: array[0..3] of TMangoHudNextColorTheme = (
    mncStock, mncGoverlay, mncSimpleWhite, mncAfterburner
  );

function HexToTColor(const AHex: string; AFallback: TColor): TColor;
var
  Clean: string;
  R, G, B: Byte;
begin
  Clean := SanitizeHexColor(AHex, '');
  if Length(Clean) < 6 then Exit(AFallback);
  R := StrToIntDef('$' + Copy(Clean, 1, 2), 255);
  G := StrToIntDef('$' + Copy(Clean, 3, 2), 255);
  B := StrToIntDef('$' + Copy(Clean, 5, 2), 255);
  Result := RGBToColor(R, G, B);
end;

function TColorToHex(AColor: TColor): string;
var
  RGB: Longint;
begin
  RGB := ColorToRGB(AColor);
  Result := LowerCase(Format('%.2x%.2x%.2x', [Red(RGB), Green(RGB), Blue(RGB)]));
end;

{ TMangoHudNextUiHelper }

constructor TMangoHudNextUiHelper.Create(AOwnerForm: TForm; APageControl: TPageControl);
var
  i: Integer;
begin
  inherited Create;
  FOwnerForm := AOwnerForm;
  FPageControl := APageControl;
  FConfig := TMangoHudNextConfig.Create;
  FThemeRegistry := TMangoHudNextThemeRegistry.Create;
  FActiveThemePreview := TPicture.Create;
  FActiveThemeCardId := '';
  FVisibleThemeCardCount := 0;
  FConfig.ThemeBuiltInDir := GetBuiltInThemesDir;
  FConfig.ThemeUserDir := TConfigManager.GetMangoHudNextUserThemesDir;
  FUpdating := False;
  FHoveredPresetCard := nil;
  FCards := TFPList.Create;
  FSubCards := TFPList.Create;
  FTitles := TFPList.Create;
  FSecTitles := TFPList.Create;
  FSubLabels := TFPList.Create;
  FToggles := TFPList.Create;
  FColorBtns := TFPList.Create;
  FInputs := TFPList.Create;
  FButtons := TFPList.Create;

  FPresetTab := TTabSheet.Create(FPageControl);
  FPresetTab.PageControl := FPageControl;
  FPresetTab.Caption := 'Presets';
  FPresetTab.TabVisible := False;

  FVisualTab  := CreateTab('Visual', 1);
  FPerfTab    := CreateTab('Performance', 2);
  FMetricsTab := CreateTab('Metrics', 3);
  FExtrasTab  := CreateTab('Extras', 4);
  FYamlTab    := CreateTab('YAML', 5);

  BuildPresetsTab;
  BuildVisualTab;
  BuildPerformanceTab;
  BuildMetricsTab;
  BuildExtrasTab;
  BuildYamlTab;
  CreateThemeBanners;

  LoadConfig;
  ApplyTheme;
end;

destructor TMangoHudNextUiHelper.Destroy;
begin
  FActiveThemePreview.Free;
  FThemeRegistry.Free;
  FConfig.Free;
  FCards.Free;
  FSubCards.Free;
  FTitles.Free;
  FSecTitles.Free;
  FSubLabels.Free;
  FToggles.Free;
  FColorBtns.Free;
  FInputs.Free;
  FButtons.Free;
  inherited Destroy;
end;

function TMangoHudNextUiHelper.CreateTab(const ACaption: string; AIdx: Integer): TTabSheet;
var
  SB: TScrollBox;
  Bg: TPanel;
begin
  Result := TTabSheet.Create(FPageControl);
  Result.PageControl := FPageControl;
  Result.Caption := ACaption;
  Result.TabVisible := False;

  SB := TScrollBox.Create(Result);
  SB.Parent := Result;
  SB.Align := alClient;
  SB.AutoScroll := True;
  SB.BorderStyle := bsNone;
  SB.HorzScrollBar.Visible := False;
  SB.HorzScrollBar.Range := 0;
  SB.VertScrollBar.Tracking := True;
  SB.ParentColor := False;
  SB.Color := RGBToColor(22, 26, 40);
  SB.Tag := AIdx;
  ApplyModernScrollBarStylesheet(SB);
  SB.OnResize := @TabScrollBoxResize;
  FScrollBoxes[AIdx] := SB;

  Bg := TPanel.Create(SB);
  Bg.Parent := SB;
  Bg.BevelOuter := bvNone;
  Bg.BorderStyle := bsNone;
  Bg.Caption := '';
  Bg.Color := RGBToColor(22, 26, 40);
  Bg.ParentColor := False;
  Bg.SetBounds(0, 0, 760, 620);
  Bg.OnPaint := @BgPanelPaint;
  FBgPanels[AIdx] := Bg;
end;

procedure TMangoHudNextUiHelper.BgPanelPaint(Sender: TObject);
var
  P: TPanel;
begin
  if not (Sender is TPanel) then Exit;
  P := TPanel(Sender);
  if CurrentTheme = tmLight then
    P.Canvas.Brush.Color := RGBToColor(245, 246, 248)
  else
    P.Canvas.Brush.Color := RGBToColor(22, 26, 40);
  P.Canvas.Brush.Style := bsSolid;
  P.Canvas.FillRect(P.ClientRect);
end;

procedure TMangoHudNextUiHelper.CardSubPaint(Sender: TObject);
begin
  if FOwnerForm is Tgoverlayform then
    Tgoverlayform(FOwnerForm).SubCardPaint(Sender);
end;

procedure TMangoHudNextUiHelper.TabScrollBoxResize(Sender: TObject);
var
  SB: TScrollBox;
begin
  if not (Sender is TScrollBox) then Exit;
  SB := TScrollBox(Sender);
  if SB.ClientWidth < 100 then Exit;
  case SB.Tag of
    1: ReflowVisualTab(SB.ClientWidth, SB.ClientHeight);
    2: ReflowPerfTab(SB.ClientWidth, SB.ClientHeight);
    3: ReflowMetricsTab(SB.ClientWidth, SB.ClientHeight);
    4: ReflowExtrasTab(SB.ClientWidth, SB.ClientHeight);
    5: ReflowYamlTab(SB.ClientWidth, SB.ClientHeight);
  end;
end;

procedure TMangoHudNextUiHelper.ColorButtonChanged(Sender: TObject);
begin
  ControlChanged(Sender);
end;

function TMangoHudNextUiHelper.MakeMainCard(AParent: TWinControl; const ATitle: string; out ATitleLbl: TLabel): TPanel;
begin
  Result := TPanel.Create(AParent);
  Result.Parent := AParent;
  Result.Caption := '';
  Result.BevelOuter := bvNone;
  Result.BorderStyle := bsNone;
  Result.ParentColor := False;
  Result.Color := DARK_CARD_BG;
  Result.OnPaint := @CardSubPaint;
  FCards.Add(Result);

  if ATitle <> '' then
  begin
    ATitleLbl := TLabel.Create(Result);
    ATitleLbl.Parent := Result;
    StyleMainCard(Result, ATitleLbl, ATitle);
    ATitleLbl.ShowAccelChar := False;
    FTitles.Add(ATitleLbl);
  end
  else
    ATitleLbl := nil;
end;

function TMangoHudNextUiHelper.MakeSubSec(AParent: TPanel; const ATitle: string; out ATitleLbl: TLabel): TPanel;
begin
  Result := TPanel.Create(AParent);
  Result.Parent := AParent;
  Result.Caption := '';
  Result.BevelOuter := bvNone;
  Result.BorderStyle := bsNone;
  Result.ParentColor := False;
  Result.Color := DARK_CARD_BG;
  Result.OnPaint := @CardSubPaint;
  FSubCards.Add(Result);

  if ATitle <> '' then
  begin
    ATitleLbl := TLabel.Create(Result);
    ATitleLbl.Parent := Result;
    ATitleLbl.Caption := ATitle;
    ATitleLbl.ShowAccelChar := False;
    ATitleLbl.Font.Name := UI_FONT_FAMILY;
    ATitleLbl.Font.Size := 9;
    ATitleLbl.Font.Style := [fsBold];
    ATitleLbl.Font.Color := clWhite;
    ATitleLbl.Transparent := True;
    ATitleLbl.SetBounds(12, 8, 260, 18);
    FSecTitles.Add(ATitleLbl);
  end
  else
    ATitleLbl := nil;
end;

function TMangoHudNextUiHelper.CreateToggle(AParent: TWinControl; const ACaption: string;
  const AHint: string = ''): TToggleSwitch;
begin
  Result := TToggleSwitch.Create(AParent);
  Result.Parent := AParent;
  Result.Size := tssCompact;
  Result.Caption := ACaption;
  Result.Height := 20;
  Result.Font.Size := 9;
  Result.ParentColor := True;
  Result.Width := Result.GetOptimalWidth;
  Result.OnChange := @ControlChanged;
  if AHint <> '' then
  begin
    Result.Hint := AHint;
    Result.ShowHint := True;
  end;
  FToggles.Add(Result);
end;

function TMangoHudNextUiHelper.CreateColorBtn(AParent: TWinControl; const AHint: string;
  ASize: Integer = 22): TColorButton;
begin
  Result := TColorButton.Create(AParent);
  Result.Parent := AParent;
  Result.Flat := True;
  Result.BorderWidth := 3;
  Result.ButtonColorSize := 16;
  Result.SetBounds(0, 0, ASize, ASize);
  Result.Color := DARK_CARD_BG;
  Result.Cursor := crHandPoint;
  Result.ShowHint := True;
  Result.Hint := AHint;
  Result.OnColorChanged := @ColorButtonChanged;
  FColorBtns.Add(Result);
end;

function TMangoHudNextUiHelper.CreateLabeledEdit(AParent: TWinControl; const ACaption: string;
  AWidth: Integer; out ALbl: TLabel): TEdit;
begin
  ALbl := TLabel.Create(AParent);
  ALbl.Parent := AParent;
  ALbl.Caption := ACaption;
  ALbl.ShowAccelChar := False;
  ALbl.Transparent := True;
  ALbl.SetBounds(12, 0, AWidth, 18);
  FSubLabels.Add(ALbl);

  Result := TEdit.Create(AParent);
  Result.Parent := AParent;
  Result.SetBounds(12, 20, AWidth, 26);
  Result.OnEditingDone := @ControlChanged;
  FInputs.Add(Result);
end;

function TMangoHudNextUiHelper.CreateLabeledSpin(AParent: TWinControl; const ACaption: string;
  AMin, AMax: Integer; out ALbl: TLabel): TSpinEdit;
begin
  ALbl := TLabel.Create(AParent);
  ALbl.Parent := AParent;
  ALbl.Caption := ACaption;
  ALbl.ShowAccelChar := False;
  ALbl.Transparent := True;
  ALbl.SetBounds(12, 0, 140, 18);
  FSubLabels.Add(ALbl);

  Result := TSpinEdit.Create(AParent);
  Result.Parent := AParent;
  Result.SetBounds(12, 20, 100, 26);
  Result.MinValue := AMin;
  Result.MaxValue := AMax;
  Result.OnChange := @ControlChanged;
  FInputs.Add(Result);
end;

procedure TMangoHudNextUiHelper.BuildPresetsTab;
const
  LAYOUT_NAMES: array[0..4] of string = (
    'Basic',
    'Detailed',
    'Basic Horizontal',
    'FPS Only',
    'Multi-Window'
  );
  LAYOUT_ICON_FILES: array[0..4] of string = (
    'preset-default.png',
    'preset-detailed.png',
    'preset-horizontal.png',
    'preset-fps.png',
    'preset-multiwindow.png'
  );
  LAYOUT_HINTS: array[0..4] of string = (
    'Matches upstream MangoHud Next default layout (GPU, CPU, VRAM, RAM, FPS & graph)',
    'Full telemetry: GPU sensors, VRAM, CPU, RAM/Swap, HDR, Anti-Lag, Wine & GameMode',
    'Single horizontal bar across the top with GPU, CPU and FPS separated cleanly',
    'Compact overlay showing Engine, FPS and Frametime only',
    'Two independent HUD windows: performance/graph at top and hardware stats below'
  );
  COLOR_NAMES: array[0..3] of string = (
    'Next Stock',
    'Goverlay',
    'Simple White',
    'Old Afterburner'
  );
  COLOR_IMGS: array[0..3] of Integer = (5, 8, 6, 7);
var
  i: Integer;
  Card: TPanel;
  Lbl: TLabel;
  Img: TImage;
  Bmp: TBitmap;
  IconPath: string;
  MainForm: Tgoverlayform;
begin
  FPresetsScrollBox := TScrollBox.Create(FPresetTab);
  FPresetsScrollBox.Parent := FPresetTab;
  FPresetsScrollBox.Align := alClient;
  FPresetsScrollBox.AutoScroll := True;
  FPresetsScrollBox.BorderStyle := bsNone;
  FPresetsScrollBox.HorzScrollBar.Visible := False;
  FPresetsScrollBox.HorzScrollBar.Range := 0;
  FPresetsScrollBox.VertScrollBar.Tracking := True;
  FPresetsScrollBox.ParentColor := False;
  FPresetsScrollBox.Color := RGBToColor(22, 26, 40);
  ApplyModernScrollBarStylesheet(FPresetsScrollBox);
  FPresetsScrollBox.OnResize := @PresetsScrollBoxResize;

  FPresetsWrapper := TPanel.Create(FPresetsScrollBox);
  FPresetsWrapper.Parent := FPresetsScrollBox;
  FPresetsWrapper.BevelOuter := bvNone;
  FPresetsWrapper.BorderStyle := bsNone;
  FPresetsWrapper.Caption := '';
  FPresetsWrapper.Tag := 9999;
  FPresetsWrapper.OnPaint := @PresetsWrapperPaint;
  FPresetsWrapper.SetBounds(0, 0, PRESET_WRAPPER_W, Max(560, FPresetTab.ClientHeight));

  FLayoutsHeaderLbl := TLabel.Create(FPresetsWrapper);
  FLayoutsHeaderLbl.Parent := FPresetsWrapper;
  FLayoutsHeaderLbl.Caption := 'Layouts';
  FLayoutsHeaderLbl.ShowAccelChar := False;
  FLayoutsHeaderLbl.Font.Size := 10;
  FLayoutsHeaderLbl.Font.Style := [fsBold];
  FLayoutsHeaderLbl.Transparent := True;
  FLayoutsHeaderLbl.AutoSize := True;

  FLayoutsOverrideLbl := TLabel.Create(FPresetsWrapper);
  FLayoutsOverrideLbl.Parent := FPresetsWrapper;
  FLayoutsOverrideLbl.Caption := '';
  FLayoutsOverrideLbl.ShowAccelChar := False;
  FLayoutsOverrideLbl.Font.Size := 8;
  FLayoutsOverrideLbl.Transparent := True;
  FLayoutsOverrideLbl.AutoSize := True;
  FLayoutsOverrideLbl.Visible := False;

  MainForm := nil;
  if FOwnerForm is Tgoverlayform then
    MainForm := Tgoverlayform(FOwnerForm);

  for i := 0 to 4 do
  begin
    FPresetHasIcon[i] := False;
    Card := TPanel.Create(FPresetsWrapper);
    Card.Parent := FPresetsWrapper;
    Card.BevelOuter := bvNone;
    Card.BorderStyle := bsNone;
    Card.Caption := '';
    Card.Tag := 100 + i;
    Card.Cursor := crHandPoint;
    Card.ShowHint := True;
    Card.Hint := LAYOUT_HINTS[i];
    Card.SetBounds(0, 0, PRESET_CARD_W, PRESET_CARD_H);
    Card.OnPaint := @LayoutCardPaint;
    Card.OnClick := @PresetCardClick;
    Card.OnMouseEnter := @PresetCardMouseEnter;
    Card.OnMouseLeave := @PresetCardMouseLeave;

    IconPath := '';
    if Assigned(MainForm) then
      IconPath := MainForm.GetAppBaseDir + 'data/icons/mangohud-next/' + LAYOUT_ICON_FILES[i];
    if (IconPath = '') or (not FileExists(IconPath)) then
      IconPath := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) +
        'data/icons/mangohud-next/' + LAYOUT_ICON_FILES[i];

    if FileExists(IconPath) then
    begin
      Img := TImage.Create(Card);
      Img.Parent := Card;
      Img.Stretch := True;
      Img.Proportional := True;
      Img.Center := True;
      Img.Transparent := True;
      Img.SetBounds((PRESET_CARD_W - 70) div 2, 16, 70, 70);
      Img.Tag := 100 + i;
      Img.ShowHint := True;
      Img.Hint := LAYOUT_HINTS[i];
      Img.OnClick := @PresetCardClick;
      Img.OnMouseEnter := @PresetCardMouseEnter;
      Img.OnMouseLeave := @PresetCardMouseLeave;
      try
        Img.Picture.LoadFromFile(IconPath);
        FPresetHasIcon[i] := True;
      except
        FPresetHasIcon[i] := False;
      end;
      FPresetImages[i] := Img;
    end;

    Lbl := TLabel.Create(Card);
    Lbl.Parent := Card;
    Lbl.Caption := LAYOUT_NAMES[i];
    Lbl.ShowAccelChar := False;
    Lbl.AutoSize := False;
    Lbl.Alignment := taCenter;
    Lbl.Transparent := True;
    Lbl.Font.Size := 8;
    Lbl.SetBounds(4, 102, PRESET_CARD_W - 8, 20);
    Lbl.Tag := 100 + i;
    Lbl.ShowHint := True;
    Lbl.Hint := LAYOUT_HINTS[i];
    Lbl.OnClick := @PresetCardClick;
    Lbl.OnMouseEnter := @PresetCardMouseEnter;
    Lbl.OnMouseLeave := @PresetCardMouseLeave;

    FPresetCards[i] := Card;
    FPresetTitles[i] := Lbl;
  end;

  FColorHeaderLbl := TLabel.Create(FPresetsWrapper);
  FColorHeaderLbl.Parent := FPresetsWrapper;
  FColorHeaderLbl.Caption := 'Color Theme';
  FColorHeaderLbl.ShowAccelChar := False;
  FColorHeaderLbl.Font.Size := 10;
  FColorHeaderLbl.Font.Style := [fsBold];
  FColorHeaderLbl.Transparent := True;
  FColorHeaderLbl.AutoSize := True;

  for i := 0 to 3 do
  begin
    Card := TPanel.Create(FPresetsWrapper);
    Card.Parent := FPresetsWrapper;
    Card.BevelOuter := bvNone;
    Card.BorderStyle := bsNone;
    Card.Caption := '';
    Card.Tag := 200 + i;
    Card.Cursor := crHandPoint;
    Card.ShowHint := True;
    Card.Hint := 'Apply ' + COLOR_NAMES[i] + ' palette to MangoHud Next';
    Card.SetBounds(0, 0, PRESET_CARD_W, PRESET_CARD_H);
    Card.OnPaint := @ColorCardPaint;
    Card.OnClick := @PresetCardClick;
    Card.OnMouseEnter := @PresetCardMouseEnter;
    Card.OnMouseLeave := @PresetCardMouseLeave;

    if Assigned(MainForm) and Assigned(MainForm.layoutImageList) then
    begin
      Img := TImage.Create(Card);
      Img.Parent := Card;
      Img.Stretch := True;
      Img.Proportional := True;
      Img.Center := True;
      Img.Transparent := True;
      Img.SetBounds((PRESET_CARD_W - 70) div 2, 16, 70, 70);
      Img.Tag := 200 + i;
      Img.ShowHint := True;
      Img.Hint := Card.Hint;
      Img.OnClick := @PresetCardClick;
      Img.OnMouseEnter := @PresetCardMouseEnter;
      Img.OnMouseLeave := @PresetCardMouseLeave;
      Bmp := TBitmap.Create;
      try
        MainForm.layoutImageList.GetBitmap(COLOR_IMGS[i], Bmp);
        Img.Picture.Assign(Bmp);
      finally
        Bmp.Free;
      end;
      FColorImages[i] := Img;
    end;

    Lbl := TLabel.Create(Card);
    Lbl.Parent := Card;
    Lbl.Caption := COLOR_NAMES[i];
    Lbl.ShowAccelChar := False;
    Lbl.AutoSize := False;
    Lbl.Alignment := taCenter;
    Lbl.Transparent := True;
    Lbl.Font.Size := 8;
    Lbl.SetBounds(4, 96, PRESET_CARD_W - 8, 20);
    Lbl.Tag := 200 + i;
    Lbl.ShowHint := True;
    Lbl.Hint := Card.Hint;
    Lbl.OnClick := @PresetCardClick;
    Lbl.OnMouseEnter := @PresetCardMouseEnter;
    Lbl.OnMouseLeave := @PresetCardMouseLeave;

    FColorCards[i] := Card;
    FColorTitles[i] := Lbl;
  end;

  FThemesHeaderLbl := TLabel.Create(FPresetsWrapper);
  FThemesHeaderLbl.Parent := FPresetsWrapper;
  FThemesHeaderLbl.Caption := 'Themes';
  FThemesHeaderLbl.ShowAccelChar := False;
  FThemesHeaderLbl.Font.Size := 10;
  FThemesHeaderLbl.Font.Style := [fsBold];
  FThemesHeaderLbl.Transparent := True;
  FThemesHeaderLbl.AutoSize := True;

  FActiveThemeCard := TPanel.Create(FPresetsWrapper);
  FActiveThemeCard.Parent := FPresetsWrapper;
  FActiveThemeCard.BevelOuter := bvNone;
  FActiveThemeCard.BorderStyle := bsNone;
  FActiveThemeCard.Caption := '';
  FActiveThemeCard.Tag := 300;
  FActiveThemeCard.Cursor := crHandPoint;
  FActiveThemeCard.ShowHint := True;
  FActiveThemeCard.SetBounds(0, 0, PRESET_WRAPPER_W, ACTIVE_THEME_CARD_H);
  FActiveThemeCard.OnPaint := @ActiveThemeCardPaint;
  FActiveThemeCard.OnClick := @BrowseThemesBtnClick;
  FActiveThemeCard.OnMouseEnter := @PresetCardMouseEnter;
  FActiveThemeCard.OnMouseLeave := @PresetCardMouseLeave;

  FActiveThemeTitleLbl := TLabel.Create(FActiveThemeCard);
  FActiveThemeTitleLbl.Parent := FActiveThemeCard;
  FActiveThemeTitleLbl.Caption := 'No YAML theme active';
  FActiveThemeTitleLbl.ShowAccelChar := False;
  FActiveThemeTitleLbl.AutoSize := False;
  FActiveThemeTitleLbl.Alignment := taLeftJustify;
  FActiveThemeTitleLbl.Transparent := True;
  FActiveThemeTitleLbl.Font.Size := 10;
  FActiveThemeTitleLbl.Font.Style := [fsBold];
  FActiveThemeTitleLbl.Tag := 300;
  FActiveThemeTitleLbl.Cursor := crHandPoint;
  FActiveThemeTitleLbl.OnClick := @BrowseThemesBtnClick;
  FActiveThemeTitleLbl.OnMouseEnter := @PresetCardMouseEnter;
  FActiveThemeTitleLbl.OnMouseLeave := @PresetCardMouseLeave;

  FActiveThemeMetaLbl := TLabel.Create(FActiveThemeCard);
  FActiveThemeMetaLbl.Parent := FActiveThemeCard;
  FActiveThemeMetaLbl.Caption := '';
  FActiveThemeMetaLbl.ShowAccelChar := False;
  FActiveThemeMetaLbl.AutoSize := False;
  FActiveThemeMetaLbl.Alignment := taLeftJustify;
  FActiveThemeMetaLbl.Transparent := True;
  FActiveThemeMetaLbl.Font.Size := 8;
  FActiveThemeMetaLbl.Tag := 300;
  FActiveThemeMetaLbl.Cursor := crHandPoint;
  FActiveThemeMetaLbl.OnClick := @BrowseThemesBtnClick;
  FActiveThemeMetaLbl.OnMouseEnter := @PresetCardMouseEnter;
  FActiveThemeMetaLbl.OnMouseLeave := @PresetCardMouseLeave;

  FActiveThemeDescLbl := TLabel.Create(FActiveThemeCard);
  FActiveThemeDescLbl.Parent := FActiveThemeCard;
  FActiveThemeDescLbl.Caption := '';
  FActiveThemeDescLbl.ShowAccelChar := False;
  FActiveThemeDescLbl.AutoSize := False;
  FActiveThemeDescLbl.WordWrap := True;
  FActiveThemeDescLbl.Alignment := taLeftJustify;
  FActiveThemeDescLbl.Transparent := True;
  FActiveThemeDescLbl.ShowHint := True;
  FActiveThemeDescLbl.Font.Size := 8;
  FActiveThemeDescLbl.Tag := 300;
  FActiveThemeDescLbl.Cursor := crHandPoint;
  FActiveThemeDescLbl.OnClick := @BrowseThemesBtnClick;
  FActiveThemeDescLbl.OnMouseEnter := @PresetCardMouseEnter;
  FActiveThemeDescLbl.OnMouseLeave := @PresetCardMouseLeave;

  FClearThemeBtn := TBitBtn.Create(FActiveThemeCard);
  FClearThemeBtn.Parent := FActiveThemeCard;
  FClearThemeBtn.Caption := 'Clear';
  FClearThemeBtn.Cursor := crHandPoint;
  FClearThemeBtn.Visible := False;
  FClearThemeBtn.Hint := 'Disable active YAML theme and return to Layouts & Color Theme';
  FClearThemeBtn.ShowHint := True;
  FClearThemeBtn.OnClick := @ClearThemeBtnClick;
  FButtons.Add(FClearThemeBtn);

  FBrowseThemesBtn := TBitBtn.Create(FActiveThemeCard);
  FBrowseThemesBtn.Parent := FActiveThemeCard;
  FBrowseThemesBtn.Caption := 'Browse All (0) →';
  FBrowseThemesBtn.Cursor := crHandPoint;
  FBrowseThemesBtn.OnClick := @BrowseThemesBtnClick;
  FButtons.Add(FBrowseThemesBtn);
end;

procedure TMangoHudNextUiHelper.BuildVisualTab;
var
  DummyLbl: TLabel;
begin
  // Row 1: Typography | Screen Placement
  FVisTypoCard := MakeMainCard(FBgPanels[1], 'Typography', DummyLbl);
  FFontEdit := CreateLabeledEdit(FVisTypoCard, 'Font (default or path)', 200, FVisFontLbl);
  FFontEdit.TextHint := 'default';
  FFontSizeSpin := CreateLabeledSpin(FVisTypoCard, 'Font Size', 8, 96, FVisFontSizeLbl);
  FVisTextColLbl := TLabel.Create(FVisTypoCard);
  FVisTextColLbl.Parent := FVisTypoCard;
  FVisTextColLbl.Caption := 'Text Color';
  FVisTextColLbl.ShowAccelChar := False;
  FVisTextColLbl.Transparent := True;
  FSubLabels.Add(FVisTextColLbl);
  FTextColorBtn := CreateColorBtn(FVisTypoCard, 'Default HUD text color', 24);

  FVisScreenCard := MakeMainCard(FBgPanels[1], 'Screen Placement', DummyLbl);
  FPosXSpin := CreateLabeledSpin(FVisScreenCard, 'Position X (px)', 0, 7680, FVisPosXLbl);
  FPosYSpin := CreateLabeledSpin(FVisScreenCard, 'Position Y (px)', 0, 4320, FVisPosYLbl);

  // Row 2: Canvas & Frame | Flow & Grid
  FVisCanvasCard := MakeMainCard(FBgPanels[1], 'Canvas && Frame', DummyLbl);
  FBgToggle := CreateToggle(FVisCanvasCard, 'Window Background');
  FTrimBgToggle := CreateToggle(FVisCanvasCard, 'Trim Row Background');
  FDebugBoxesToggle := CreateToggle(FVisCanvasCard, 'Debug Cell Boxes');
  FUseIconsToggle := CreateToggle(FVisCanvasCard, 'Use Icons for Labels');

  FVisFlowCard := MakeMainCard(FBgPanels[1], 'Flow && Grid', DummyLbl);
  FPaddingSpin := CreateLabeledSpin(FVisFlowCard, 'Cell Padding', 0, 64, FVisPadLbl);
  FColGapSpin := CreateLabeledSpin(FVisFlowCard, 'Column Gap', 0, 64, FVisColGapLbl);
  FRowGapSpin := CreateLabeledSpin(FVisFlowCard, 'Row Gap', -16, 64, FVisRowGapLbl);

  // Row 3: Display & Output
  FVisOutputCard := MakeMainCard(FBgPanels[1], 'Display && Output', DummyLbl);
  FVisOutputLbl := TLabel.Create(FVisOutputCard);
  FVisOutputLbl.Parent := FVisOutputCard;
  FVisOutputLbl.Caption := 'Output Mode';
  FVisOutputLbl.ShowAccelChar := False;
  FVisOutputLbl.Transparent := True;
  FSubLabels.Add(FVisOutputLbl);

  FOutputCombo := TComboBox.Create(FVisOutputCard);
  FOutputCombo.Parent := FVisOutputCard;
  FOutputCombo.Style := csDropDownList;
  FOutputCombo.Items.Add('app');
  FOutputCombo.Items.Add('layer');
  FOutputCombo.Items.Add('inject');
  FOutputCombo.OnChange := @ControlChanged;
  FInputs.Add(FOutputCombo);

  FNoDisplayToggle := CreateToggle(FVisOutputCard, 'Hide HUD on Start (no_display)');

  FToggleHudBtn := TBitBtn.Create(FVisOutputCard);
  FToggleHudBtn.Parent := FVisOutputCard;
  FToggleHudBtn.Caption := 'Toggle HUD Live (D-Bus)';
  FToggleHudBtn.Cursor := crHandPoint;
  FToggleHudBtn.OnClick := @ToggleHudLiveClick;
  FButtons.Add(FToggleHudBtn);
end;

procedure TMangoHudNextUiHelper.BuildPerformanceTab;
var
  DummyLbl: TLabel;
begin
  // Card 0: Rate Control | Display & Sync
  FPerfCard0 := MakeMainCard(FBgPanels[2], '', DummyLbl);
  FPerfRateSec := MakeSubSec(FPerfCard0, 'Rate Control', DummyLbl);
  FPerfDispSec := MakeSubSec(FPerfCard0, 'Display && Sync', DummyLbl);

  FFpsLimitLbl := TLabel.Create(FPerfRateSec);
  FFpsLimitLbl.Parent := FPerfRateSec;
  FFpsLimitLbl.Caption := 'FPS Limit (0 = disabled)';
  FFpsLimitLbl.ShowAccelChar := False;
  FFpsLimitLbl.Transparent := True;
  FSubLabels.Add(FFpsLimitLbl);

  FFpsLimitSpin := TFloatSpinEdit.Create(FPerfRateSec);
  FFpsLimitSpin.Parent := FPerfRateSec;
  FFpsLimitSpin.MinValue := 0;
  FFpsLimitSpin.MaxValue := 1000;
  FFpsLimitSpin.DecimalPlaces := 1;
  FFpsLimitSpin.OnChange := @ControlChanged;
  FInputs.Add(FFpsLimitSpin);

  FHdrToggle := CreateToggle(FPerfDispSec, 'HDR Status');
  FAntiLagToggle := CreateToggle(FPerfDispSec, 'Anti-Lag / Reflex');
  FResToggle := CreateToggle(FPerfDispSec, 'Resolution');

  // Card 1: Frame Rate | Frame Timing
  FPerfCard1 := MakeMainCard(FBgPanels[2], '', DummyLbl);
  FPerfFpsSec := MakeSubSec(FPerfCard1, 'Frame Rate', DummyLbl);
  FPerfTimeSec := MakeSubSec(FPerfCard1, 'Frame Timing', DummyLbl);

  FFpsToggle := CreateToggle(FPerfFpsSec, 'FPS');
  FAppFpsToggle := CreateToggle(FPerfFpsSec, 'App FPS');
  FHudFpsToggle := CreateToggle(FPerfFpsSec, 'HUD FPS');
  FRefreshFpsToggle := CreateToggle(FPerfFpsSec, 'Refresh FPS');
  FFrameCountToggle := CreateToggle(FPerfFpsSec, 'Frame Count');
  FEngineNameToggle := CreateToggle(FPerfFpsSec, 'Engine Name');
  FEngineColorBtn := CreateColorBtn(FPerfFpsSec, 'Engine label color', 20);

  FFrametimeToggle := CreateToggle(FPerfTimeSec, 'Frametime');
  FFrametimeGraphToggle := CreateToggle(FPerfTimeSec, 'Frametime Graph');
  FFrametimeMinMaxToggle := CreateToggle(FPerfTimeSec, 'Min / Max');
end;

procedure TMangoHudNextUiHelper.BuildMetricsTab;
var
  DummyLbl: TLabel;
begin
  // ── Card 0: GPU Metrics ──────────────────────────────────────────────────
  FMtGpuCard := MakeMainCard(FBgPanels[3], 'GPU Metrics', FGpuTitleLbl);
  FGpuColorBtn := CreateColorBtn(FMtGpuCard, 'GPU label color', 22);
  FGpuLabelEdit := TEdit.Create(FMtGpuCard);
  FGpuLabelEdit.Parent := FMtGpuCard;
  FGpuLabelEdit.TextHint := 'Default (GPU)';
  FGpuLabelEdit.ShowHint := True;
  FGpuLabelEdit.Hint := 'Custom GPU label text in HUD';
  FGpuLabelEdit.OnEditingDone := @ControlChanged;
  FInputs.Add(FGpuLabelEdit);

  FGpuIdxLbl := TLabel.Create(FMtGpuCard);
  FGpuIdxLbl.Parent := FMtGpuCard;
  FGpuIdxLbl.Caption := 'GPU Index:';
  FGpuIdxLbl.ShowAccelChar := False;
  FGpuIdxLbl.Transparent := True;
  FSubLabels.Add(FGpuIdxLbl);

  FGpuIdxSpin := TSpinEdit.Create(FMtGpuCard);
  FGpuIdxSpin.Parent := FMtGpuCard;
  FGpuIdxSpin.MinValue := 0;
  FGpuIdxSpin.MaxValue := 7;
  FGpuIdxSpin.OnChange := @ControlChanged;
  FInputs.Add(FGpuIdxSpin);

  FGpuCoreSec := MakeSubSec(FMtGpuCard, 'Core && Telemetry', DummyLbl);
  FGpuThermalSec := MakeSubSec(FMtGpuCard, 'Thermals && Cooling', DummyLbl);
  FGpuPowerSec := MakeSubSec(FMtGpuCard, 'Power && Energy', DummyLbl);
  FGpuInfoSec := MakeSubSec(FMtGpuCard, 'Hardware && Drivers', DummyLbl);

  FGpuLoadToggle := CreateToggle(FGpuCoreSec, 'Load');
  FGpuClockToggle := CreateToggle(FGpuCoreSec, 'Core Freq');
  FVramUsedToggle := CreateToggle(FGpuCoreSec, 'VRAM Used');
  FVramColorBtn := CreateColorBtn(FGpuCoreSec, 'VRAM label color', 20);
  FVramClockToggle := CreateToggle(FGpuCoreSec, 'Mem Freq');
  FVramTotalToggle := CreateToggle(FGpuCoreSec, 'VRAM Total');
  FGttUsedToggle := CreateToggle(FGpuCoreSec, 'GTT Used');
  FProcGpuLoadToggle := CreateToggle(FGpuCoreSec, 'Process GPU');
  FProcVramToggle := CreateToggle(FGpuCoreSec, 'Process VRAM');

  FGpuTempToggle := CreateToggle(FGpuThermalSec, 'GPU Temp');
  FVramTempToggle := CreateToggle(FGpuThermalSec, 'VRAM Temp');
  FGpuJuncToggle := CreateToggle(FGpuThermalSec, 'Junction');
  FGpuFanToggle := CreateToggle(FGpuThermalSec, 'Fans');

  FGpuPowerToggle := CreateToggle(FGpuPowerSec, 'Power');
  FGpuVoltToggle := CreateToggle(FGpuPowerSec, 'Voltage');
  FGpuPowerLimToggle := CreateToggle(FGpuPowerSec, 'Power Limit');

  FGpuNameToggle := CreateToggle(FGpuInfoSec, 'Model');
  FVkDriverToggle := CreateToggle(FGpuInfoSec, 'Vulkan Driver');

  // ── Card 1: CPU Metrics ──────────────────────────────────────────────────
  FMtCpuCard := MakeMainCard(FBgPanels[3], 'CPU Metrics', FCpuTitleLbl);
  FCpuColorBtn := CreateColorBtn(FMtCpuCard, 'CPU label color', 22);
  FCpuLabelEdit := TEdit.Create(FMtCpuCard);
  FCpuLabelEdit.Parent := FMtCpuCard;
  FCpuLabelEdit.TextHint := 'Default (CPU)';
  FCpuLabelEdit.ShowHint := True;
  FCpuLabelEdit.Hint := 'Custom CPU label text in HUD';
  FCpuLabelEdit.OnEditingDone := @ControlChanged;
  FInputs.Add(FCpuLabelEdit);

  FCpuCoreSec := MakeSubSec(FMtCpuCard, 'Processor Core && Freq', DummyLbl);
  FCpuThermalSec := MakeSubSec(FMtCpuCard, 'CPU Thermals && Power', DummyLbl);

  FCpuLoadToggle := CreateToggle(FCpuCoreSec, 'Load');
  FCpuFreqToggle := CreateToggle(FCpuCoreSec, 'Core Freq');
  FCpuMaxLoadToggle := CreateToggle(FCpuCoreSec, 'Max Core');
  FCpuPerCoreToggle := CreateToggle(FCpuCoreSec, 'Per-Core (0..3)');

  FCpuTempToggle := CreateToggle(FCpuThermalSec, 'CPU Temp');
  FCpuPowerToggle := CreateToggle(FCpuThermalSec, 'CPU Power');
  FCpuUncoreToggle := CreateToggle(FCpuThermalSec, 'Uncore Power');

  FCpuSensorLbl := TLabel.Create(FCpuThermalSec);
  FCpuSensorLbl.Parent := FCpuThermalSec;
  FCpuSensorLbl.Caption := 'Sensor:';
  FCpuSensorLbl.ShowAccelChar := False;
  FCpuSensorLbl.Transparent := True;
  FSubLabels.Add(FCpuSensorLbl);

  FCpuSensorEdit := TEdit.Create(FCpuThermalSec);
  FCpuSensorEdit.Parent := FCpuThermalSec;
  FCpuSensorEdit.TextHint := 'e.g. k10temp,temp1_input';
  FCpuSensorEdit.ShowHint := True;
  FCpuSensorEdit.Hint := 'CPU Sensor Override (hwmon name,input file)';
  FCpuSensorEdit.OnEditingDone := @ControlChanged;
  FInputs.Add(FCpuSensorEdit);

  // ── Card 2: Memory metrics ───────────────────────────────────────────────
  FMtMemCard := MakeMainCard(FBgPanels[3], 'Memory metrics', FMemTitleLbl);
  FMemSwapSec := MakeSubSec(FMtMemCard, 'Memory && Swap', DummyLbl);

  FRamUsedToggle := CreateToggle(FMemSwapSec, 'RAM Used');
  FRamColorBtn := CreateColorBtn(FMemSwapSec, 'RAM label color', 20);
  FRamTempToggle := CreateToggle(FMemSwapSec, 'DDR5 RAM Temp');
  FRamTotalToggle := CreateToggle(FMemSwapSec, 'RAM Total');
  FSwapUsedToggle := CreateToggle(FMemSwapSec, 'Swap Used');
end;

procedure TMangoHudNextUiHelper.BuildExtrasTab;
var
  DummyLbl: TLabel;
begin
  FExtSysCard := MakeMainCard(FBgPanels[4], 'System && Environment', DummyLbl);
  FExtPlatSec := MakeSubSec(FExtSysCard, 'Platform && Display', DummyLbl);
  FExtWineSec := MakeSubSec(FExtSysCard, 'Wine && Compatibility', DummyLbl);
  FExtGameSec := MakeSubSec(FExtSysCard, 'Gaming && Integrations', DummyLbl);
  FExtHwSec := MakeSubSec(FExtSysCard, 'Hardware && Media', DummyLbl);

  FOsNameToggle := CreateToggle(FExtPlatSec, 'OS Name');
  FKernelToggle := CreateToggle(FExtPlatSec, 'Kernel');
  FSessionToggle := CreateToggle(FExtPlatSec, 'Session');
  FArchToggle := CreateToggle(FExtPlatSec, 'Arch');
  FClientExeToggle := CreateToggle(FExtPlatSec, 'Client Exe');

  FWineVerToggle := CreateToggle(FExtWineSec, 'Wine / Proton');
  FWineSyncToggle := CreateToggle(FExtWineSec, 'WineSync');

  FGameModeToggle := CreateToggle(FExtGameSec, 'GameMode');
  FVkBasaltToggle := CreateToggle(FExtGameSec, 'vkBasalt');
  FRememberFocusToggle := CreateToggle(FExtGameSec, 'Remember Focus');

  FCpuNameToggle := CreateToggle(FExtHwSec, 'CPU Model');
  FCpuGovToggle := CreateToggle(FExtHwSec, 'CPU Governor');
  FPowerProfToggle := CreateToggle(FExtHwSec, 'Power Profile');
  FMediaToggle := CreateToggle(FExtHwSec, 'Media Title', 'Media Title (playerctl)');

  FExtExecCard := MakeMainCard(FBgPanels[4], 'Custom Exec && Blacklist', DummyLbl);
  FExtCmdSec := MakeSubSec(FExtExecCard, 'Custom Exec Cell', DummyLbl);
  FExtBlSec := MakeSubSec(FExtExecCard, 'Process Blacklist', DummyLbl);

  FExecLabelEdit := CreateLabeledEdit(FExtCmdSec, 'Label', 180, FExecLabelLbl);
  FExecCmdEdit := CreateLabeledEdit(FExtCmdSec, 'Shell Command', 320, FExecCmdLbl);

  FBlLbl := TLabel.Create(FExtBlSec);
  FBlLbl.Parent := FExtBlSec;
  FBlLbl.Caption := 'One executable name per line';
  FBlLbl.ShowAccelChar := False;
  FBlLbl.Transparent := True;
  FSubLabels.Add(FBlLbl);

  FBlacklistMemo := TMemo.Create(FExtBlSec);
  FBlacklistMemo.Parent := FExtBlSec;
  FBlacklistMemo.ScrollBars := ssAutoVertical;
  FBlacklistMemo.OnEditingDone := @ControlChanged;
  FInputs.Add(FBlacklistMemo);
end;

procedure TMangoHudNextUiHelper.BuildYamlTab;
var
  DummyLbl: TLabel;
begin
  FYamlCard := MakeMainCard(FBgPanels[5], 'MangoHud.yml (Live Preview && Manual Override)', DummyLbl);

  FCustomYamlToggle := CreateToggle(FYamlCard, 'Custom YAML (manual edit mode — GOverlay will not overwrite)');
  FCustomYamlToggle.OnChange := @CustomYamlToggleChanged;

  FYamlStatusLabel := TLabel.Create(FYamlCard);
  FYamlStatusLabel.Parent := FYamlCard;
  FYamlStatusLabel.ShowAccelChar := False;
  FYamlStatusLabel.Transparent := True;
  FSubLabels.Add(FYamlStatusLabel);

  FYamlMemo := TMemo.Create(FYamlCard);
  FYamlMemo.Parent := FYamlCard;
  FYamlMemo.Font.Name := 'monospace';
  FYamlMemo.Font.Size := 9;
  FYamlMemo.ScrollBars := ssBoth;
  FYamlMemo.WordWrap := False;
  FInputs.Add(FYamlMemo);

  FApplyYamlBtn := TBitBtn.Create(FYamlCard);
  FApplyYamlBtn.Parent := FYamlCard;
  FApplyYamlBtn.Caption := 'Apply YAML';
  FApplyYamlBtn.Cursor := crHandPoint;
  FApplyYamlBtn.OnClick := @ApplyYamlBtnClick;
  FButtons.Add(FApplyYamlBtn);

  FResetYamlBtn := TBitBtn.Create(FYamlCard);
  FResetYamlBtn.Parent := FYamlCard;
  FResetYamlBtn.Caption := 'Reset to Default';
  FResetYamlBtn.Cursor := crHandPoint;
  FResetYamlBtn.OnClick := @ResetYamlBtnClick;
  FButtons.Add(FResetYamlBtn);

  FOpenYamlBtn := TBitBtn.Create(FYamlCard);
  FOpenYamlBtn.Parent := FYamlCard;
  FOpenYamlBtn.Caption := 'Open File';
  FOpenYamlBtn.Cursor := crHandPoint;
  FOpenYamlBtn.OnClick := @OpenYamlBtnClick;
  FButtons.Add(FOpenYamlBtn);
end;

procedure TMangoHudNextUiHelper.PresetCardClick(Sender: TObject);
var
  SenderTag, Idx: Integer;
begin
  if not (Sender is TControl) then Exit;
  SenderTag := TControl(Sender).Tag;
  if (SenderTag >= 100) and (SenderTag <= 104) then
  begin
    Idx := SenderTag - 100;
    SelectPreset(LAYOUT_PRESETS[Idx]);
  end
  else if (SenderTag >= 200) and (SenderTag <= 203) then
  begin
    Idx := SenderTag - 200;
    SelectColorTheme(COLOR_THEMES[Idx]);
  end;
end;

procedure TMangoHudNextUiHelper.PresetCardMouseEnter(Sender: TObject);
var
  SenderTag, i: Integer;
  NewHover: TPanel;
begin
  if not (Sender is TControl) then Exit;
  SenderTag := TControl(Sender).Tag;
  NewHover := nil;
  for i := 0 to 4 do
    if Assigned(FPresetCards[i]) and (FPresetCards[i].Tag = SenderTag) then
    begin
      NewHover := FPresetCards[i];
      Break;
    end;
  if not Assigned(NewHover) then
    for i := 0 to 3 do
      if Assigned(FColorCards[i]) and (FColorCards[i].Tag = SenderTag) then
      begin
        NewHover := FColorCards[i];
        Break;
      end;
  if (not Assigned(NewHover)) and Assigned(FActiveThemeCard) and (FActiveThemeCard.Tag = SenderTag) then
    NewHover := FActiveThemeCard;

  if NewHover <> FHoveredPresetCard then
  begin
    if Assigned(FHoveredPresetCard) then
      FHoveredPresetCard.Invalidate;
    FHoveredPresetCard := NewHover;
    if Assigned(FHoveredPresetCard) then
      FHoveredPresetCard.Invalidate;
  end;
end;

procedure TMangoHudNextUiHelper.PresetCardMouseLeave(Sender: TObject);
var
  OldHover: TPanel;
begin
  if Assigned(FHoveredPresetCard) then
  begin
    if PtInRect(FHoveredPresetCard.ClientRect,
         FHoveredPresetCard.ScreenToClient(Mouse.CursorPos)) then
      Exit;
    OldHover := FHoveredPresetCard;
    FHoveredPresetCard := nil;
    OldHover.Invalidate;
  end;
end;

procedure TMangoHudNextUiHelper.PresetsScrollBoxResize(Sender: TObject);
begin
  if Assigned(FPresetsScrollBox) and (FPresetsScrollBox.ClientWidth > 100) then
    Reflow(FPresetsScrollBox.ClientWidth, FPresetsScrollBox.ClientHeight);
end;

procedure TMangoHudNextUiHelper.PresetsWrapperPaint(Sender: TObject);
var
  P: TPanel;
begin
  P := TPanel(Sender);
  if CurrentTheme = tmLight then
    P.Canvas.Brush.Color := RGBToColor(245, 246, 248)
  else
    P.Canvas.Brush.Color := RGBToColor(22, 26, 40);
  P.Canvas.FillRect(Rect(0, 0, P.Width, P.Height));
end;

procedure TMangoHudNextUiHelper.DrawCardChrome(ACard: TPanel; AIsSelected, AIsHovered: Boolean;
  AShowBottomAccent: Boolean; ADimmed: Boolean);
const
  CORNER_R = 8;
var
  BgClear, BgColor, BorderColor: TColor;
  PenW: Integer;
begin
  if CurrentTheme = tmLight then
  begin
    BgClear := RGBToColor(245, 246, 248);
    if AIsSelected and AIsHovered then
    begin BgColor := RGBToColor(214, 236, 252); BorderColor := RGBToColor(2, 132, 199); PenW := 2; end
    else if AIsSelected then
    begin BgColor := RGBToColor(224, 242, 254); BorderColor := RGBToColor(14, 165, 233); PenW := 2; end
    else if AIsHovered then
    begin BgColor := RGBToColor(238, 244, 252); BorderColor := RGBToColor(148, 163, 184); PenW := 1; end
    else if ADimmed then
    begin BgColor := RGBToColor(242, 244, 248); BorderColor := RGBToColor(218, 224, 234); PenW := 1; end
    else
    begin BgColor := RGBToColor(248, 250, 252); BorderColor := RGBToColor(203, 213, 225); PenW := 1; end;
  end
  else
  begin
    BgClear := RGBToColor(22, 26, 40);
    if AIsSelected and AIsHovered then
    begin BgColor := RGBToColor(28, 56, 80); BorderColor := RGBToColor(96, 205, 255); PenW := 2; end
    else if AIsSelected then
    begin BgColor := RGBToColor(24, 48, 68); BorderColor := RGBToColor(56, 189, 248); PenW := 2; end
    else if AIsHovered then
    begin BgColor := RGBToColor(40, 48, 72); BorderColor := RGBToColor(88, 114, 160); PenW := 1; end
    else if ADimmed then
    begin BgColor := RGBToColor(25, 30, 46); BorderColor := RGBToColor(40, 48, 68); PenW := 1; end
    else
    begin BgColor := RGBToColor(30, 36, 54); BorderColor := RGBToColor(48, 58, 84); PenW := 1; end;
  end;

  ACard.Canvas.Brush.Color := BgClear;
  ACard.Canvas.Brush.Style := bsSolid;
  ACard.Canvas.Pen.Color := BgClear;
  ACard.Canvas.Pen.Width := 1;
  ACard.Canvas.FillRect(ACard.ClientRect);

  {$IFDEF LCLqt6}
  if ACard.Canvas.Handle <> 0 then
    TQtDeviceContext(ACard.Canvas.Handle).setRenderHint(QPainterAntialiasing, True);
  {$ENDIF}

  ACard.Canvas.Brush.Color := BgColor;
  ACard.Canvas.Brush.Style := bsSolid;
  ACard.Canvas.Pen.Color := BgColor;
  ACard.Canvas.Pen.Width := 1;
  ACard.Canvas.RoundRect(PenW, PenW, ACard.Width - PenW, ACard.Height - PenW, CORNER_R * 2, CORNER_R * 2);

  if AIsSelected and AShowBottomAccent then
  begin
    ACard.Canvas.Brush.Color := BorderColor;
    ACard.Canvas.Brush.Style := bsSolid;
    ACard.Canvas.Pen.Color := BorderColor;
    ACard.Canvas.RoundRect(16, ACard.Height - 7, ACard.Width - 16, ACard.Height - 4, 4, 4);
  end;

  ACard.Canvas.Brush.Style := bsClear;
  ACard.Canvas.Pen.Color := BorderColor;
  ACard.Canvas.Pen.Width := PenW;
  ACard.Canvas.RoundRect(PenW, PenW, ACard.Width - PenW, ACard.Height - PenW, CORNER_R * 2, CORNER_R * 2);
  ACard.Canvas.Pen.Width := 1;
  ACard.Canvas.Brush.Style := bsSolid;
end;

procedure TMangoHudNextUiHelper.DrawLayoutPreview(ACanvas: TCanvas; ACardIdx: Integer; AIsLight: Boolean);
var
  PanelBg, PanelBdr, TrackBg: TColor;
  ColGpu, ColCpu, ColVram, ColCyan, ColEng, ColText: TColor;
  X0, Y0: Integer;
begin
  if AIsLight then
  begin
    PanelBg := RGBToColor(226, 232, 240);
    PanelBdr := RGBToColor(148, 163, 184);
    TrackBg := RGBToColor(203, 213, 225);
    ColText := RGBToColor(15, 23, 42);
  end
  else
  begin
    PanelBg := RGBToColor(15, 20, 34);
    PanelBdr := RGBToColor(58, 72, 108);
    TrackBg := RGBToColor(36, 45, 70);
    ColText := RGBToColor(226, 236, 255);
  end;

  ColGpu  := HexToTColor(FConfig.GpuColor, RGBToColor(46, 151, 98));
  ColCpu  := HexToTColor(FConfig.CpuColor, RGBToColor(46, 151, 203));
  ColVram := HexToTColor(FConfig.VramColor, RGBToColor(173, 100, 193));
  ColEng  := HexToTColor(FConfig.EngineColor, RGBToColor(235, 91, 91));
  ColCyan := RGBToColor(56, 189, 248);

  X0 := 25;
  Y0 := 16;

  case ACardIdx of
    0: // Default: rounded mini-HUD box + 3 metric bars + sparkline
      begin
        ACanvas.Brush.Color := PanelBg;
        ACanvas.Pen.Color := PanelBdr;
        ACanvas.RoundRect(X0, Y0, X0 + 84, Y0 + 70, 10, 10);

        // Metric bars
        ACanvas.Pen.Style := psClear;
        ACanvas.Brush.Color := ColGpu;
        ACanvas.RoundRect(X0 + 10, Y0 + 10, X0 + 62, Y0 + 16, 4, 4);
        ACanvas.Brush.Color := ColCpu;
        ACanvas.RoundRect(X0 + 10, Y0 + 21, X0 + 50, Y0 + 27, 4, 4);
        ACanvas.Brush.Color := ColVram;
        ACanvas.RoundRect(X0 + 10, Y0 + 32, X0 + 56, Y0 + 38, 4, 4);

        // Sparkline
        ACanvas.Pen.Style := psSolid;
        ACanvas.Pen.Width := 2;
        ACanvas.Pen.Color := ColCyan;
        ACanvas.Polyline([
          Point(X0 + 10, Y0 + 56),
          Point(X0 + 24, Y0 + 50),
          Point(X0 + 36, Y0 + 55),
          Point(X0 + 50, Y0 + 45),
          Point(X0 + 62, Y0 + 51),
          Point(X0 + 74, Y0 + 44)
        ]);
        ACanvas.Pen.Width := 1;
      end;

    1: // Detailed: rich multi-row telemetry + graph
      begin
        ACanvas.Brush.Color := PanelBg;
        ACanvas.Pen.Color := PanelBdr;
        ACanvas.RoundRect(X0, Y0, X0 + 84, Y0 + 70, 10, 10);

        ACanvas.Pen.Style := psClear;
        ACanvas.Brush.Color := ColGpu;
        ACanvas.RoundRect(X0 + 8, Y0 + 9, X0 + 40, Y0 + 14, 3, 3);
        ACanvas.Brush.Color := TrackBg;
        ACanvas.RoundRect(X0 + 44, Y0 + 9, X0 + 76, Y0 + 14, 3, 3);

        ACanvas.Brush.Color := ColCpu;
        ACanvas.RoundRect(X0 + 8, Y0 + 18, X0 + 36, Y0 + 23, 3, 3);
        ACanvas.Brush.Color := TrackBg;
        ACanvas.RoundRect(X0 + 44, Y0 + 18, X0 + 72, Y0 + 23, 3, 3);

        ACanvas.Brush.Color := ColVram;
        ACanvas.RoundRect(X0 + 8, Y0 + 27, X0 + 44, Y0 + 32, 3, 3);
        ACanvas.Brush.Color := ColEng;
        ACanvas.RoundRect(X0 + 48, Y0 + 27, X0 + 76, Y0 + 32, 3, 3);

        ACanvas.Brush.Color := TrackBg;
        ACanvas.RoundRect(X0 + 8, Y0 + 37, X0 + 76, Y0 + 42, 3, 3);

        ACanvas.Pen.Style := psSolid;
        ACanvas.Pen.Width := 2;
        ACanvas.Pen.Color := ColCyan;
        ACanvas.Polyline([
          Point(X0 + 9, Y0 + 59),
          Point(X0 + 21, Y0 + 53),
          Point(X0 + 34, Y0 + 57),
          Point(X0 + 47, Y0 + 48),
          Point(X0 + 60, Y0 + 54),
          Point(X0 + 75, Y0 + 47)
        ]);
        ACanvas.Pen.Width := 1;
      end;

    2: // Minimal Horizontal: display frame + sleek top bar
      begin
        ACanvas.Brush.Color := PanelBg;
        ACanvas.Pen.Color := PanelBdr;
        ACanvas.RoundRect(X0 - 6, Y0 + 6, X0 + 90, Y0 + 64, 10, 10);

        ACanvas.Brush.Color := TrackBg;
        ACanvas.Pen.Color := ColCyan;
        ACanvas.RoundRect(X0, Y0 + 12, X0 + 84, Y0 + 26, 8, 8);

        ACanvas.Pen.Style := psClear;
        ACanvas.Brush.Color := ColGpu;
        ACanvas.RoundRect(X0 + 6, Y0 + 16, X0 + 24, Y0 + 22, 4, 4);
        ACanvas.Brush.Color := ColCpu;
        ACanvas.RoundRect(X0 + 30, Y0 + 16, X0 + 48, Y0 + 22, 4, 4);
        ACanvas.Brush.Color := ColEng;
        ACanvas.RoundRect(X0 + 54, Y0 + 16, X0 + 78, Y0 + 22, 4, 4);
        ACanvas.Pen.Style := psSolid;
      end;

    3: // FPS Only: glowing ring + 60
      begin
        ACanvas.Brush.Style := bsClear;
        ACanvas.Pen.Color := TrackBg;
        ACanvas.Pen.Width := 6;
        ACanvas.Ellipse(X0 + 11, Y0 + 4, X0 + 73, Y0 + 66);

        ACanvas.Pen.Color := ColCyan;
        ACanvas.Pen.Width := 4;
        ACanvas.Ellipse(X0 + 13, Y0 + 6, X0 + 71, Y0 + 64);
        ACanvas.Pen.Width := 1;

        ACanvas.Font.Name := 'Noto Sans';
        ACanvas.Font.Size := 13;
        ACanvas.Font.Style := [fsBold];
        ACanvas.Font.Color := ColText;
        ACanvas.TextOut(X0 + 30, Y0 + 23, '60');
      end;

    4: // Multi-Window: two floating independent HUD windows
      begin
        // Top-left window (FPS + graph)
        ACanvas.Brush.Color := PanelBg;
        ACanvas.Pen.Color := ColCyan;
        ACanvas.RoundRect(X0 - 4, Y0 + 2, X0 + 62, Y0 + 36, 8, 8);
        ACanvas.Pen.Style := psClear;
        ACanvas.Brush.Color := ColEng;
        ACanvas.RoundRect(X0 + 3, Y0 + 9, X0 + 26, Y0 + 14, 3, 3);
        ACanvas.Pen.Style := psSolid;
        ACanvas.Pen.Color := ColCyan;
        ACanvas.Pen.Width := 2;
        ACanvas.Polyline([
          Point(X0 + 4, Y0 + 28),
          Point(X0 + 18, Y0 + 22),
          Point(X0 + 32, Y0 + 26),
          Point(X0 + 44, Y0 + 17),
          Point(X0 + 55, Y0 + 21)
        ]);
        ACanvas.Pen.Width := 1;

        // Bottom-right window (hardware bars)
        ACanvas.Brush.Color := PanelBg;
        ACanvas.Pen.Color := PanelBdr;
        ACanvas.RoundRect(X0 + 22, Y0 + 34, X0 + 88, Y0 + 70, 8, 8);
        ACanvas.Pen.Style := psClear;
        ACanvas.Brush.Color := ColGpu;
        ACanvas.RoundRect(X0 + 29, Y0 + 42, X0 + 78, Y0 + 47, 3, 3);
        ACanvas.Brush.Color := ColCpu;
        ACanvas.RoundRect(X0 + 29, Y0 + 51, X0 + 68, Y0 + 56, 3, 3);
        ACanvas.Brush.Color := ColVram;
        ACanvas.RoundRect(X0 + 29, Y0 + 60, X0 + 73, Y0 + 65, 3, 3);
        ACanvas.Pen.Style := psSolid;
      end;
  end;
end;

procedure TMangoHudNextUiHelper.LayoutCardPaint(Sender: TObject);
var
  Card: TPanel;
  Idx: Integer;
  IsSelected, IsHovered, IsOverridden: Boolean;
begin
  Card := TPanel(Sender);
  Idx := Card.Tag - 100;
  if (Idx < 0) or (Idx > 4) then Exit;
  IsOverridden := (FConfig.ActiveTheme <> '') or FConfig.CustomYaml;
  IsSelected := (FConfig.ActivePreset = LAYOUT_PRESETS[Idx]) and (not IsOverridden);
  IsHovered := (Card = FHoveredPresetCard);
  DrawCardChrome(Card, IsSelected, IsHovered, True, IsOverridden);
  if not FPresetHasIcon[Idx] then
    DrawLayoutPreview(Card.Canvas, Idx, CurrentTheme = tmLight);
end;

procedure TMangoHudNextUiHelper.ColorCardPaint(Sender: TObject);
var
  Card: TPanel;
  Idx, CX: Integer;
  IsSelected, IsHovered, IsOverridden: Boolean;
begin
  Card := TPanel(Sender);
  Idx := Card.Tag - 200;
  if (Idx < 0) or (Idx > 3) then Exit;
  IsOverridden := (FConfig.ActiveTheme <> '') or FConfig.CustomYaml;
  IsSelected := (FConfig.ActiveColorTheme = COLOR_THEMES[Idx]) and (not IsOverridden);
  IsHovered := (Card = FHoveredPresetCard);
  DrawCardChrome(Card, IsSelected, IsHovered, True, IsOverridden);
  if CurrentTheme = tmLight then
  begin
    {$IFDEF LCLqt6}
    if Card.Canvas.Handle <> 0 then
      TQtDeviceContext(Card.Canvas.Handle).setRenderHint(QPainterAntialiasing, True);
    {$ENDIF}
    CX := Card.Width div 2;
    Card.Canvas.Brush.Style := bsSolid;
    Card.Canvas.Brush.Color := RGBToColor(30, 41, 59);
    Card.Canvas.Pen.Color := RGBToColor(71, 85, 105);
    Card.Canvas.Pen.Width := 1;
    Card.Canvas.Ellipse(CX - 39, 12, CX + 39, 90);
  end;
end;

procedure TMangoHudNextUiHelper.ActiveThemeCardPaint(Sender: TObject);
const
  BADGE_TEXT = 'Active';
var
  Card: TPanel;
  IsSelected, IsHovered: Boolean;
  TitleX, TitleW, BadgeW, BadgeX, BadgeY, MaxRight: Integer;
  BadgeBg, BadgeBdr, BadgeFg: TColor;
begin
  Card := TPanel(Sender);
  IsSelected := (FConfig.ActiveTheme <> '') and (not FConfig.CustomYaml) and
                (FActiveThemeCardId <> '');
  IsHovered := (Card = FHoveredPresetCard);
  DrawCardChrome(Card, IsSelected, IsHovered, False, False);
  if IsSelected then
  begin
    DrawThemePreviewViewport(Card.Canvas, Rect(10, 10, 10 + ACTIVE_THEME_THUMB_W, Card.Height - 10),
      FActiveThemePreview, 'No preview', CurrentTheme = tmLight, True);

    if Assigned(FActiveThemeTitleLbl) then
    begin
      TitleX := FActiveThemeTitleLbl.Left;
      Card.Canvas.Font.Assign(FActiveThemeTitleLbl.Font);
      TitleW := Card.Canvas.TextWidth(FActiveThemeTitleLbl.Caption);

      Card.Canvas.Font.Size := 8;
      Card.Canvas.Font.Style := [fsBold];
      BadgeW := Card.Canvas.TextWidth(BADGE_TEXT) + 22;
      BadgeX := TitleX + TitleW + 10;
      BadgeY := FActiveThemeTitleLbl.Top + 1;

      if Assigned(FClearThemeBtn) and FClearThemeBtn.Visible then
        MaxRight := FClearThemeBtn.Left - 12
      else if Assigned(FBrowseThemesBtn) then
        MaxRight := FBrowseThemesBtn.Left - 12
      else
        MaxRight := Card.Width - 16;

      if BadgeX + BadgeW <= MaxRight then
      begin
        if CurrentTheme = tmLight then
        begin
          BadgeBg := RGBToColor(209, 250, 229);
          BadgeBdr := RGBToColor(16, 185, 129);
          BadgeFg := RGBToColor(6, 95, 70);
        end
        else
        begin
          BadgeBg := RGBToColor(16, 62, 54);
          BadgeBdr := RGBToColor(52, 211, 153);
          BadgeFg := RGBToColor(110, 231, 183);
        end;

        Card.Canvas.Brush.Style := bsSolid;
        Card.Canvas.Brush.Color := BadgeBg;
        Card.Canvas.Pen.Color := BadgeBdr;
        Card.Canvas.Pen.Width := 1;
        Card.Canvas.RoundRect(BadgeX, BadgeY, BadgeX + BadgeW, BadgeY + 18, 18, 18);

        Card.Canvas.Brush.Color := BadgeBdr;
        Card.Canvas.Ellipse(BadgeX + 7, BadgeY + 6, BadgeX + 13, BadgeY + 12);

        Card.Canvas.Brush.Style := bsClear;
        Card.Canvas.Font.Color := BadgeFg;
        Card.Canvas.TextOut(BadgeX + 16, BadgeY + 2, BADGE_TEXT);
        Card.Canvas.Brush.Style := bsSolid;
      end;
    end;
  end;
end;

procedure TMangoHudNextUiHelper.ThemeBannerPaint(Sender: TObject);
var
  P: TPanel;
  BgCol, BdrCol: TColor;
begin
  if not (Sender is TPanel) then Exit;
  P := TPanel(Sender);
  if CurrentTheme = tmLight then
  begin
    BgCol := RGBToColor(224, 242, 254);
    BdrCol := RGBToColor(14, 165, 233);
  end
  else
  begin
    BgCol := RGBToColor(24, 48, 68);
    BdrCol := RGBToColor(56, 189, 248);
  end;
  {$IFDEF LCLqt6}
  if P.Canvas.Handle <> 0 then
    TQtDeviceContext(P.Canvas.Handle).setRenderHint(QPainterAntialiasing, True);
  {$ENDIF}
  P.Canvas.Brush.Color := P.Parent.Color;
  P.Canvas.FillRect(P.ClientRect);
  P.Canvas.Brush.Color := BgCol;
  P.Canvas.Pen.Color := BdrCol;
  P.Canvas.Pen.Width := 1;
  P.Canvas.RoundRect(0, 0, P.Width, P.Height, 10, 10);
end;

function TMangoHudNextUiHelper.GetBuiltInThemesDir: string;
var
  MainForm: Tgoverlayform;
  RelSub, Cand: string;
begin
  RelSub := 'data' + DirectorySeparator + 'mangohud-next' + DirectorySeparator + 'themes';
  if FOwnerForm is Tgoverlayform then
  begin
    MainForm := Tgoverlayform(FOwnerForm);
    Cand := MainForm.GetAppBaseDir + RelSub;
    if DirectoryExists(Cand) then Exit(Cand);
  end;

  Cand := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + RelSub;
  if DirectoryExists(Cand) then Exit(Cand);

  Cand := IncludeTrailingPathDelimiter(GetCurrentDir) + RelSub;
  if DirectoryExists(Cand) then Exit(Cand);

  Cand := ExpandFileName(IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) +
    '..' + DirectorySeparator + '..' + DirectorySeparator + RelSub);
  if DirectoryExists(Cand) then Exit(Cand);

  Result := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + RelSub;
end;

procedure TMangoHudNextUiHelper.CreateThemeBanners;
var
  i: Integer;
  Banner: TPanel;
  Lbl: TLabel;
begin
  for i := 1 to 4 do
  begin
    Banner := TPanel.Create(FBgPanels[i]);
    Banner.Parent := FBgPanels[i];
    Banner.BevelOuter := bvNone;
    Banner.BorderStyle := bsNone;
    Banner.Caption := '';
    Banner.Visible := False;
    Banner.OnPaint := @ThemeBannerPaint;

    Lbl := TLabel.Create(Banner);
    Lbl.Parent := Banner;
    Lbl.Align := alClient;
    Lbl.Alignment := taLeftJustify;
    Lbl.Layout := tlCenter;
    Lbl.BorderSpacing.Left := 14;
    Lbl.BorderSpacing.Right := 14;
    Lbl.ShowAccelChar := False;
    Lbl.Transparent := True;
    Lbl.Font.Size := 8;
    Lbl.Caption := '';

    FThemeBanners[i] := Banner;
    FThemeBannerLabels[i] := Lbl;
  end;
end;

procedure TMangoHudNextUiHelper.UpdateThemeModeBanners;
var
  i: Integer;
  ShowBanner: Boolean;
  Theme: TMangoHudNextTheme;
  ThemeName, Msg: string;
  TxtCol: TColor;
begin
  ShowBanner := (Trim(FConfig.ActiveTheme) <> '') and (not FConfig.CustomYaml);
  ThemeName := FConfig.ActiveTheme;
  if ShowBanner and Assigned(FThemeRegistry) then
  begin
    Theme := FThemeRegistry.FindById(FConfig.ActiveTheme);
    if Assigned(Theme) then
      ThemeName := Theme.Name;
  end;
  Msg := 'Theme active: ' + ThemeName + ' — HUD layout is controlled by this theme. Options (Font, FPS Limit, Output, Blacklist, CPU Sensor) still apply.';
  if CurrentTheme = tmLight then
    TxtCol := RGBToColor(12, 74, 110)
  else
    TxtCol := RGBToColor(186, 230, 253);

  for i := 1 to 4 do
  begin
    if Assigned(FThemeBanners[i]) then
    begin
      FThemeBanners[i].Visible := ShowBanner;
      if Assigned(FThemeBannerLabels[i]) then
      begin
        FThemeBannerLabels[i].Caption := Msg;
        FThemeBannerLabels[i].Font.Color := TxtCol;
      end;
      FThemeBanners[i].Invalidate;
    end;
  end;

  for i := 1 to 4 do
    if Assigned(FScrollBoxes[i]) then
    begin
      case i of
        1: ReflowVisualTab(Max(520, FScrollBoxes[i].ClientWidth), Max(420, FScrollBoxes[i].ClientHeight));
        2: ReflowPerfTab(Max(520, FScrollBoxes[i].ClientWidth), Max(420, FScrollBoxes[i].ClientHeight));
        3: ReflowMetricsTab(Max(520, FScrollBoxes[i].ClientWidth), Max(420, FScrollBoxes[i].ClientHeight));
        4: ReflowExtrasTab(Max(520, FScrollBoxes[i].ClientWidth), Max(420, FScrollBoxes[i].ClientHeight));
      end;
    end;
end;

function CapitalizeWord(const S: string): string;
var
  T: string;
begin
  T := Trim(S);
  if T = '' then Exit('');
  Result := UpperCase(T[1]) + LowerCase(Copy(T, 2, Length(T) - 1));
end;

procedure TMangoHudNextUiHelper.LayoutActiveThemeCard;
var
  CardW, CardH, RightLimit, TextX, TextW: Integer;
begin
  if not Assigned(FActiveThemeCard) then Exit;
  CardW := Max(320, FActiveThemeCard.Width);
  CardH := Max(60, FActiveThemeCard.Height);

  if Assigned(FBrowseThemesBtn) then
    FBrowseThemesBtn.SetBounds(CardW - 168, (CardH - 34) div 2, 156, 34);
  if Assigned(FClearThemeBtn) then
    FClearThemeBtn.SetBounds(CardW - 252, (CardH - 34) div 2, 76, 34);

  if Assigned(FClearThemeBtn) and FClearThemeBtn.Visible then
    RightLimit := FClearThemeBtn.Left - 14
  else if Assigned(FBrowseThemesBtn) then
    RightLimit := FBrowseThemesBtn.Left - 14
  else
    RightLimit := CardW - 16;

  if FVisibleThemeCardCount = 1 then
  begin
    TextX := 10 + ACTIVE_THEME_THUMB_W + 16;
    TextW := Max(120, RightLimit - TextX);
    if Assigned(FActiveThemeTitleLbl) then
      FActiveThemeTitleLbl.SetBounds(TextX, 11, TextW, 22);
    if Assigned(FActiveThemeMetaLbl) then
      FActiveThemeMetaLbl.SetBounds(TextX, 35, TextW, 18);
    if Assigned(FActiveThemeDescLbl) then
      FActiveThemeDescLbl.SetBounds(TextX, 55, TextW, 34);
  end
  else
  begin
    TextX := 16;
    TextW := Max(120, RightLimit - TextX);
    if Assigned(FActiveThemeTitleLbl) then
      FActiveThemeTitleLbl.SetBounds(TextX, 24, TextW, 22);
    if Assigned(FActiveThemeMetaLbl) then
      FActiveThemeMetaLbl.SetBounds(TextX, 50, TextW, 22);
  end;
end;

procedure TMangoHudNextUiHelper.RefreshThemeStrip;
var
  Theme: TMangoHudNextTheme;
  AuthPart, SrcPart, Meta: string;
begin
  if not Assigned(FThemeRegistry) then Exit;
  if Assigned(FBrowseThemesBtn) then
    FBrowseThemesBtn.Caption := Format('Browse All (%d) →', [FThemeRegistry.Count]);

  FActiveThemePreview.Clear;
  Theme := nil;
  if (Trim(FConfig.ActiveTheme) <> '') and (not FConfig.CustomYaml) then
    Theme := FThemeRegistry.FindById(FConfig.ActiveTheme);

  if Assigned(Theme) then
  begin
    FVisibleThemeCardCount := 1;
    FActiveThemeCardId := Theme.Id;
    if Assigned(FThemesHeaderLbl) then
      FThemesHeaderLbl.Caption := 'Active Theme';
    if Assigned(FActiveThemeTitleLbl) then
      FActiveThemeTitleLbl.Caption := Theme.Name;

    if Theme.Author <> '' then AuthPart := 'by ' + Theme.Author else AuthPart := 'Community / Local';
    if Theme.IsUserTheme then SrcPart := 'User' else SrcPart := 'Built-in';
    Meta := AuthPart + '  ·  ' + CapitalizeWord(Theme.Category) + '  ·  ' + SrcPart;
    if Assigned(FActiveThemeMetaLbl) then
      FActiveThemeMetaLbl.Caption := Meta;

    if Assigned(FActiveThemeDescLbl) then
    begin
      FActiveThemeDescLbl.Caption := Trim(Theme.Description);
      FActiveThemeDescLbl.Hint := Trim(Theme.Description);
      FActiveThemeDescLbl.Visible := Trim(Theme.Description) <> '';
    end;

    if (Theme.PreviewPath <> '') and FileExists(Theme.PreviewPath) then
      try
        FActiveThemePreview.LoadFromFile(Theme.PreviewPath);
      except
        FActiveThemePreview.Clear;
      end;

    if Assigned(FClearThemeBtn) then
      FClearThemeBtn.Visible := True;
    if Assigned(FActiveThemeCard) then
    begin
      FActiveThemeCard.Hint := Theme.Description;
      if FActiveThemeCard.Hint = '' then FActiveThemeCard.Hint := Theme.Name;
    end;
    if Assigned(FLayoutsOverrideLbl) then
    begin
      FLayoutsOverrideLbl.Caption := '·  Overridden by ' + Theme.Name + ' (click a layout to switch back)';
      FLayoutsOverrideLbl.Visible := True;
    end;
  end
  else if FConfig.CustomYaml then
  begin
    FVisibleThemeCardCount := 0;
    FActiveThemeCardId := '';
    if Assigned(FThemesHeaderLbl) then
      FThemesHeaderLbl.Caption := 'Themes';
    if Assigned(FActiveThemeTitleLbl) then
      FActiveThemeTitleLbl.Caption := 'Custom YAML override active';
    if Assigned(FActiveThemeMetaLbl) then
      FActiveThemeMetaLbl.Caption := 'Layouts, Color Theme, and YAML Themes are paused while Custom YAML is enabled.';
    if Assigned(FActiveThemeDescLbl) then
    begin
      FActiveThemeDescLbl.Caption := '';
      FActiveThemeDescLbl.Hint := '';
      FActiveThemeDescLbl.Visible := False;
    end;
    if Assigned(FClearThemeBtn) then
      FClearThemeBtn.Visible := False;
    if Assigned(FActiveThemeCard) then
      FActiveThemeCard.Hint := 'Browse available MangoHud Next YAML themes';
    if Assigned(FLayoutsOverrideLbl) then
    begin
      FLayoutsOverrideLbl.Caption := '·  Paused while Custom YAML is active';
      FLayoutsOverrideLbl.Visible := True;
    end;
  end
  else
  begin
    FVisibleThemeCardCount := 0;
    FActiveThemeCardId := '';
    if Assigned(FThemesHeaderLbl) then
      FThemesHeaderLbl.Caption := 'Themes';
    if Assigned(FActiveThemeTitleLbl) then
      FActiveThemeTitleLbl.Caption := 'No YAML theme active';
    if Assigned(FActiveThemeMetaLbl) then
      FActiveThemeMetaLbl.Caption := Format('Using Layouts & Color Theme above. Explore %d built-in and user themes.', [FThemeRegistry.Count]);
    if Assigned(FActiveThemeDescLbl) then
    begin
      FActiveThemeDescLbl.Caption := '';
      FActiveThemeDescLbl.Hint := '';
      FActiveThemeDescLbl.Visible := False;
    end;
    if Assigned(FClearThemeBtn) then
      FClearThemeBtn.Visible := False;
    if Assigned(FActiveThemeCard) then
      FActiveThemeCard.Hint := 'Browse available MangoHud Next YAML themes';
    if Assigned(FLayoutsOverrideLbl) then
      FLayoutsOverrideLbl.Visible := False;
  end;

  LayoutActiveThemeCard;
  if Assigned(FActiveThemeCard) then
    FActiveThemeCard.Invalidate;
end;

procedure TMangoHudNextUiHelper.ReloadThemes;
begin
  FConfig.ThemeBuiltInDir := GetBuiltInThemesDir;
  FConfig.ThemeUserDir := TConfigManager.GetMangoHudNextUserThemesDir;
  if Assigned(FThemeRegistry) then
    FThemeRegistry.ScanDirectories(FConfig.ThemeBuiltInDir, FConfig.ThemeUserDir);
  RefreshThemeStrip;
  UpdatePresetCardStyles;
  UpdateThemeModeBanners;
end;

function TMangoHudNextUiHelper.GetThemeCardId(AIndex: Integer): string;
begin
  if AIndex = 0 then
    Result := FActiveThemeCardId
  else
    Result := '';
end;

function TMangoHudNextUiHelper.IsThemeBannerVisible(ATabIdx: Integer): Boolean;
begin
  Result := (ATabIdx >= 1) and (ATabIdx <= 4) and Assigned(FThemeBanners[ATabIdx]) and FThemeBanners[ATabIdx].Visible;
end;

procedure TMangoHudNextUiHelper.BrowseThemesBtnClick(Sender: TObject);
var
  Dlg: TMangoHudNextThemesDialog;
  OwnerComp: TComponent;
begin
  ReloadThemes;
  if Assigned(FOwnerForm) then OwnerComp := FOwnerForm else OwnerComp := Application;
  Dlg := TMangoHudNextThemesDialog.CreateWithRegistry(OwnerComp, FThemeRegistry,
    FConfig.ThemeBuiltInDir, FConfig.ThemeUserDir, FConfig.ActiveTheme);
  try
    if Dlg.ShowModal = mrOk then
    begin
      if Dlg.ActionResult = tdaApply then
        SelectTheme(Dlg.SelectedThemeId)
      else if Dlg.ActionResult = tdaEditYaml then
        EditThemeInYaml(Dlg.SelectedThemeId);
    end
    else
    begin
      RefreshThemeStrip;
      UpdatePresetCardStyles;
    end;
  finally
    Dlg.Free;
    if Assigned(FOwnerForm) and (FOwnerForm is Tgoverlayform) and
       Assigned(Tgoverlayform(FOwnerForm).FFADock) and
       Tgoverlayform(FOwnerForm).FFADock.Visible then
      Tgoverlayform(FOwnerForm).FFADock.BringToFront;
  end;
end;

procedure TMangoHudNextUiHelper.SelectPreset(APreset: TMangoHudNextPreset);
begin
  FConfig.CustomYaml := False;
  FConfig.ApplyPreset(APreset);
  SyncControlsFromConfig;
  RefreshThemeStrip;
  UpdatePresetCardStyles;
  UpdateThemeModeBanners;
  UpdateYamlTabState;
  SaveConfig;
end;

procedure TMangoHudNextUiHelper.SelectColorTheme(ATheme: TMangoHudNextColorTheme);
begin
  FConfig.CustomYaml := False;
  FConfig.ApplyColorTheme(ATheme);
  SyncControlsFromConfig;
  RefreshThemeStrip;
  UpdatePresetCardStyles;
  UpdateThemeModeBanners;
  UpdateYamlTabState;
  SaveConfig;
end;

procedure TMangoHudNextUiHelper.SelectTheme(const AThemeId: string);
begin
  if Trim(AThemeId) = '' then Exit;
  FConfig.CustomYaml := False;
  FConfig.ActiveTheme := Trim(AThemeId);
  RefreshThemeStrip;
  UpdatePresetCardStyles;
  UpdateThemeModeBanners;
  UpdateYamlTabState;
  SaveConfig;
end;

procedure TMangoHudNextUiHelper.ClearTheme;
begin
  if (FConfig.ActiveTheme = '') and (not FConfig.CustomYaml) then Exit;
  FConfig.ActiveTheme := '';
  FConfig.CustomYaml := False;
  RefreshThemeStrip;
  UpdatePresetCardStyles;
  UpdateThemeModeBanners;
  UpdateYamlTabState;
  SaveConfig;
end;

procedure TMangoHudNextUiHelper.ClearThemeBtnClick(Sender: TObject);
begin
  ClearTheme;
end;

procedure TMangoHudNextUiHelper.EditThemeInYaml(const AThemeId: string);
begin
  if Trim(AThemeId) = '' then Exit;
  FConfig.CustomYaml := False;
  FConfig.ActiveTheme := Trim(AThemeId);
  FConfig.WriteYamlFile(TConfigManager.GetMangoHudNextYamlPath, True);
  SetCustomYamlMode(True);
  RefreshThemeStrip;
  UpdatePresetCardStyles;
  UpdateThemeModeBanners;
  if Assigned(FPageControl) and Assigned(FYamlTab) then
    FPageControl.ActivePage := FYamlTab;
end;

procedure TMangoHudNextUiHelper.SetCustomYamlMode(AEnabled: Boolean);
begin
  FConfig.CustomYaml := AEnabled;
  FUpdating := True;
  try
    if Assigned(FCustomYamlToggle) then
      FCustomYamlToggle.Checked := AEnabled;
  finally
    FUpdating := False;
  end;
  FConfig.SaveToFile(TConfigManager.GetMangoHudNextStatePath);
  if not AEnabled then
    FConfig.WriteYamlFile(TConfigManager.GetMangoHudNextYamlPath, True);
  UpdatePresetCardStyles;
  UpdateThemeModeBanners;
  UpdateYamlTabState;
  RefreshYamlPreview;
end;

procedure TMangoHudNextUiHelper.ControlChanged(Sender: TObject);
begin
  if FUpdating then Exit;
  SyncConfigFromControls;
  SaveConfig;
end;

procedure TMangoHudNextUiHelper.CustomYamlToggleChanged(Sender: TObject);
begin
  if FUpdating then Exit;
  SetCustomYamlMode(FCustomYamlToggle.Checked);
end;

procedure TMangoHudNextUiHelper.ApplyYamlBtnClick(Sender: TObject);
begin
  if not FConfig.CustomYaml then Exit;
  FConfig.WriteRawYamlFile(TConfigManager.GetMangoHudNextYamlPath, FYamlMemo.Text);
  FConfig.SaveToFile(TConfigManager.GetMangoHudNextStatePath);
  if Assigned(FOnConfigSaved) then
    FOnConfigSaved(Self);
end;

procedure TMangoHudNextUiHelper.ResetYamlBtnClick(Sender: TObject);
begin
  FConfig.SetDefaults;
  SyncControlsFromConfig;
  FConfig.SaveToFile(TConfigManager.GetMangoHudNextStatePath);
  FConfig.WriteYamlFile(TConfigManager.GetMangoHudNextYamlPath, True);
  RefreshThemeStrip;
  UpdatePresetCardStyles;
  UpdateThemeModeBanners;
  UpdateYamlTabState;
  RefreshYamlPreview;
  if Assigned(FOnConfigSaved) then
    FOnConfigSaved(Self);
end;

procedure TMangoHudNextUiHelper.OpenYamlBtnClick(Sender: TObject);
var
  YamlPath: string;
begin
  YamlPath := TConfigManager.GetMangoHudNextYamlPath;
  if not FileExists(YamlPath) then
    FConfig.WriteYamlFile(YamlPath, False);
  OpenDocument(YamlPath);
end;

procedure TMangoHudNextUiHelper.ToggleHudLiveClick(Sender: TObject);
var
  Cmd: string;
begin
  if IsCommandAvailable('mangohud-next') then
    Cmd := 'mangohud-next toggle_hud'
  else
    Cmd := 'busctl --user call io.mangohud.socket /io/mangohud/socket io.mangohud.socket1 toggle_hud';
  ExecuteGUICommand(Cmd + ' >/dev/null 2>&1 &');
end;

procedure TMangoHudNextUiHelper.SyncControlsFromConfig;
var
  Idx: Integer;
begin
  FUpdating := True;
  try
    FPosXSpin.Value := FConfig.PositionX;
    FPosYSpin.Value := FConfig.PositionY;
    FPaddingSpin.Value := FConfig.Padding;
    FColGapSpin.Value := FConfig.ColGap;
    FRowGapSpin.Value := FConfig.RowGap;
    FBgToggle.Checked := FConfig.WindowBackground;
    FTrimBgToggle.Checked := FConfig.TrimBackground;
    FDebugBoxesToggle.Checked := FConfig.DebugCellBoxes;
    FUseIconsToggle.Checked := FConfig.UseIcons;
    FNoDisplayToggle.Checked := FConfig.NoDisplay;
    FFontEdit.Text := FConfig.Font;
    FFontSizeSpin.Value := FConfig.FontSize;
    Idx := FOutputCombo.Items.IndexOf(FConfig.OutputMode);
    if Idx < 0 then Idx := 0;
    FOutputCombo.ItemIndex := Idx;
    FTextColorBtn.ButtonColor := HexToTColor(FConfig.TextColor, clWhite);
    FGpuColorBtn.ButtonColor := HexToTColor(FConfig.GpuColor, RGBToColor(46, 151, 98));
    FCpuColorBtn.ButtonColor := HexToTColor(FConfig.CpuColor, RGBToColor(46, 151, 203));
    FVramColorBtn.ButtonColor := HexToTColor(FConfig.VramColor, RGBToColor(173, 100, 193));
    FRamColorBtn.ButtonColor := HexToTColor(FConfig.RamColor, RGBToColor(194, 102, 147));
    FEngineColorBtn.ButtonColor := HexToTColor(FConfig.EngineColor, RGBToColor(235, 91, 91));
    FGpuLabelEdit.Text := FConfig.GpuLabel;
    FCpuLabelEdit.Text := FConfig.CpuLabel;

    FFpsLimitSpin.Value := FConfig.FpsLimit;
    FFpsToggle.Checked := FConfig.ShowFps;
    FFrametimeToggle.Checked := FConfig.ShowFrametime;
    FFrametimeMinMaxToggle.Checked := FConfig.ShowFrametimeMinMax;
    FFrametimeGraphToggle.Checked := FConfig.ShowFrametimeGraph;
    FEngineNameToggle.Checked := FConfig.ShowEngineName;
    FVkDriverToggle.Checked := FConfig.ShowVulkanDriver;
    FHdrToggle.Checked := FConfig.ShowHdr;
    FAntiLagToggle.Checked := FConfig.ShowAntiLag;
    FResToggle.Checked := FConfig.ShowResolution;
    FRefreshFpsToggle.Checked := FConfig.ShowRefreshFps;
    FAppFpsToggle.Checked := FConfig.ShowAppFps;
    FHudFpsToggle.Checked := FConfig.ShowHudFps;
    FFrameCountToggle.Checked := FConfig.ShowFrameCount;

    FGpuIdxSpin.Value := FConfig.GpuIndex;
    FGpuNameToggle.Checked := FConfig.ShowGpuName;
    FGpuLoadToggle.Checked := FConfig.ShowGpuLoad;
    FGpuTempToggle.Checked := FConfig.ShowGpuTemp;
    FGpuJuncToggle.Checked := FConfig.ShowGpuJunctionTemp;
    FGpuClockToggle.Checked := FConfig.ShowGpuCoreClock;
    FGpuPowerToggle.Checked := FConfig.ShowGpuPower;
    FGpuPowerLimToggle.Checked := FConfig.ShowGpuPowerLimit;
    FGpuVoltToggle.Checked := FConfig.ShowGpuVoltage;
    FGpuFanToggle.Checked := FConfig.ShowGpuFan;
    FVramUsedToggle.Checked := FConfig.ShowVramUsed;
    FVramTotalToggle.Checked := FConfig.ShowVramTotal;
    FGttUsedToggle.Checked := FConfig.ShowGttUsed;
    FVramClockToggle.Checked := FConfig.ShowVramClock;
    FVramTempToggle.Checked := FConfig.ShowVramTemp;
    FProcGpuLoadToggle.Checked := FConfig.ShowProcessGpuLoad;
    FProcVramToggle.Checked := FConfig.ShowProcessVram;

    FCpuLoadToggle.Checked := FConfig.ShowCpuLoad;
    FCpuMaxLoadToggle.Checked := FConfig.ShowCpuMaxLoad;
    FCpuFreqToggle.Checked := FConfig.ShowCpuFreq;
    FCpuTempToggle.Checked := FConfig.ShowCpuTemp;
    FCpuPowerToggle.Checked := FConfig.ShowCpuPower;
    FCpuUncoreToggle.Checked := FConfig.ShowCpuUncorePower;
    FCpuPerCoreToggle.Checked := FConfig.ShowCpuPerCore;
    FCpuSensorEdit.Text := FConfig.CpuSensor;
    FRamUsedToggle.Checked := FConfig.ShowRamUsed;
    FRamTotalToggle.Checked := FConfig.ShowRamTotal;
    FSwapUsedToggle.Checked := FConfig.ShowSwapUsed;
    FRamTempToggle.Checked := FConfig.ShowRamTemp;

    FOsNameToggle.Checked := FConfig.ShowOsName;
    FKernelToggle.Checked := FConfig.ShowKernel;
    FSessionToggle.Checked := FConfig.ShowDesktopSession;
    FArchToggle.Checked := FConfig.ShowArch;
    FClientExeToggle.Checked := FConfig.ShowClientExe;
    FCpuNameToggle.Checked := FConfig.ShowCpuName;
    FCpuGovToggle.Checked := FConfig.ShowCpuGovernor;
    FPowerProfToggle.Checked := FConfig.ShowPowerProfile;
    FWineVerToggle.Checked := FConfig.ShowWineVersion;
    FWineSyncToggle.Checked := FConfig.ShowWineSync;
    FGameModeToggle.Checked := FConfig.ShowGameMode;
    FVkBasaltToggle.Checked := FConfig.ShowVkBasalt;
    FMediaToggle.Checked := FConfig.ShowMedia;
    FRememberFocusToggle.Checked := FConfig.RememberFocus;
    FExecLabelEdit.Text := FConfig.CustomExecLabel;
    FExecCmdEdit.Text := FConfig.CustomExecCommand;
    FBlacklistMemo.Lines.Assign(FConfig.Blacklist);

    FCustomYamlToggle.Checked := FConfig.CustomYaml;
  finally
    FUpdating := False;
  end;

  UpdatePresetCardStyles;
  UpdateYamlTabState;
  RefreshYamlPreview;
end;

procedure TMangoHudNextUiHelper.SyncConfigFromControls;
var
  i: Integer;
  Line: string;
begin
  FConfig.PositionX := FPosXSpin.Value;
  FConfig.PositionY := FPosYSpin.Value;
  FConfig.Padding := FPaddingSpin.Value;
  FConfig.ColGap := FColGapSpin.Value;
  FConfig.RowGap := FRowGapSpin.Value;
  FConfig.WindowBackground := FBgToggle.Checked;
  FConfig.TrimBackground := FTrimBgToggle.Checked;
  FConfig.DebugCellBoxes := FDebugBoxesToggle.Checked;
  FConfig.UseIcons := FUseIconsToggle.Checked;
  FConfig.NoDisplay := FNoDisplayToggle.Checked;
  FConfig.Font := Trim(FFontEdit.Text);
  if FConfig.Font = '' then FConfig.Font := 'default';
  FConfig.FontSize := FFontSizeSpin.Value;
  if FOutputCombo.ItemIndex >= 0 then
    FConfig.OutputMode := FOutputCombo.Items[FOutputCombo.ItemIndex];
  FConfig.TextColor := TColorToHex(FTextColorBtn.ButtonColor);
  FConfig.GpuColor := TColorToHex(FGpuColorBtn.ButtonColor);
  FConfig.CpuColor := TColorToHex(FCpuColorBtn.ButtonColor);
  FConfig.VramColor := TColorToHex(FVramColorBtn.ButtonColor);
  FConfig.RamColor := TColorToHex(FRamColorBtn.ButtonColor);
  FConfig.EngineColor := TColorToHex(FEngineColorBtn.ButtonColor);
  FConfig.GpuLabel := Trim(FGpuLabelEdit.Text);
  FConfig.CpuLabel := Trim(FCpuLabelEdit.Text);

  FConfig.FpsLimit := FFpsLimitSpin.Value;
  FConfig.ShowFps := FFpsToggle.Checked;
  FConfig.ShowFrametime := FFrametimeToggle.Checked;
  FConfig.ShowFrametimeMinMax := FFrametimeMinMaxToggle.Checked;
  FConfig.ShowFrametimeGraph := FFrametimeGraphToggle.Checked;
  FConfig.ShowEngineName := FEngineNameToggle.Checked;
  FConfig.ShowVulkanDriver := FVkDriverToggle.Checked;
  FConfig.ShowHdr := FHdrToggle.Checked;
  FConfig.ShowAntiLag := FAntiLagToggle.Checked;
  FConfig.ShowResolution := FResToggle.Checked;
  FConfig.ShowRefreshFps := FRefreshFpsToggle.Checked;
  FConfig.ShowAppFps := FAppFpsToggle.Checked;
  FConfig.ShowHudFps := FHudFpsToggle.Checked;
  FConfig.ShowFrameCount := FFrameCountToggle.Checked;

  FConfig.GpuIndex := FGpuIdxSpin.Value;
  FConfig.ShowGpuName := FGpuNameToggle.Checked;
  FConfig.ShowGpuLoad := FGpuLoadToggle.Checked;
  FConfig.ShowGpuTemp := FGpuTempToggle.Checked;
  FConfig.ShowGpuJunctionTemp := FGpuJuncToggle.Checked;
  FConfig.ShowGpuCoreClock := FGpuClockToggle.Checked;
  FConfig.ShowGpuPower := FGpuPowerToggle.Checked;
  FConfig.ShowGpuPowerLimit := FGpuPowerLimToggle.Checked;
  FConfig.ShowGpuVoltage := FGpuVoltToggle.Checked;
  FConfig.ShowGpuFan := FGpuFanToggle.Checked;
  FConfig.ShowVramUsed := FVramUsedToggle.Checked;
  FConfig.ShowVramTotal := FVramTotalToggle.Checked;
  FConfig.ShowGttUsed := FGttUsedToggle.Checked;
  FConfig.ShowVramClock := FVramClockToggle.Checked;
  FConfig.ShowVramTemp := FVramTempToggle.Checked;
  FConfig.ShowProcessGpuLoad := FProcGpuLoadToggle.Checked;
  FConfig.ShowProcessVram := FProcVramToggle.Checked;

  FConfig.ShowCpuLoad := FCpuLoadToggle.Checked;
  FConfig.ShowCpuMaxLoad := FCpuMaxLoadToggle.Checked;
  FConfig.ShowCpuFreq := FCpuFreqToggle.Checked;
  FConfig.ShowCpuTemp := FCpuTempToggle.Checked;
  FConfig.ShowCpuPower := FCpuPowerToggle.Checked;
  FConfig.ShowCpuUncorePower := FCpuUncoreToggle.Checked;
  FConfig.ShowCpuPerCore := FCpuPerCoreToggle.Checked;
  FConfig.CpuSensor := Trim(FCpuSensorEdit.Text);
  FConfig.ShowRamUsed := FRamUsedToggle.Checked;
  FConfig.ShowRamTotal := FRamTotalToggle.Checked;
  FConfig.ShowSwapUsed := FSwapUsedToggle.Checked;
  FConfig.ShowRamTemp := FRamTempToggle.Checked;

  FConfig.ShowOsName := FOsNameToggle.Checked;
  FConfig.ShowKernel := FKernelToggle.Checked;
  FConfig.ShowDesktopSession := FSessionToggle.Checked;
  FConfig.ShowArch := FArchToggle.Checked;
  FConfig.ShowClientExe := FClientExeToggle.Checked;
  FConfig.ShowCpuName := FCpuNameToggle.Checked;
  FConfig.ShowCpuGovernor := FCpuGovToggle.Checked;
  FConfig.ShowPowerProfile := FPowerProfToggle.Checked;
  FConfig.ShowWineVersion := FWineVerToggle.Checked;
  FConfig.ShowWineSync := FWineSyncToggle.Checked;
  FConfig.ShowGameMode := FGameModeToggle.Checked;
  FConfig.ShowVkBasalt := FVkBasaltToggle.Checked;
  FConfig.ShowMedia := FMediaToggle.Checked;
  FConfig.RememberFocus := FRememberFocusToggle.Checked;
  FConfig.CustomExecLabel := Trim(FExecLabelEdit.Text);
  FConfig.CustomExecCommand := Trim(FExecCmdEdit.Text);

  FConfig.Blacklist.Clear;
  for i := 0 to FBlacklistMemo.Lines.Count - 1 do
  begin
    Line := Trim(FBlacklistMemo.Lines[i]);
    if Line <> '' then
      FConfig.Blacklist.Add(Line);
  end;
end;

procedure TMangoHudNextUiHelper.LoadConfig;
begin
  FConfig.ThemeBuiltInDir := GetBuiltInThemesDir;
  FConfig.ThemeUserDir := TConfigManager.GetMangoHudNextUserThemesDir;
  FConfig.LoadFromFile(TConfigManager.GetMangoHudNextStatePath, TConfigManager.GetMangoHudNextYamlPath);
  FConfig.ValidateActiveTheme;
  ReloadThemes;
  SyncControlsFromConfig;
  UpdateThemeModeBanners;
end;

procedure TMangoHudNextUiHelper.SaveConfig;
begin
  FConfig.SaveToFile(TConfigManager.GetMangoHudNextStatePath);
  if not FConfig.CustomYaml then
    FConfig.WriteYamlFile(TConfigManager.GetMangoHudNextYamlPath, False);
  RefreshYamlPreview;
  if Assigned(FOnConfigSaved) then
    FOnConfigSaved(Self);
end;

procedure TMangoHudNextUiHelper.RefreshYamlPreview;
var
  YamlPath: string;
begin
  if not Assigned(FYamlMemo) then Exit;
  YamlPath := TConfigManager.GetMangoHudNextYamlPath;
  if FConfig.CustomYaml and FileExists(YamlPath) then
  begin
    try
      FYamlMemo.Lines.LoadFromFile(YamlPath);
    except
      FYamlMemo.Text := FConfig.GenerateYaml;
    end;
  end
  else
    FYamlMemo.Text := FConfig.GenerateYaml;
end;

procedure TMangoHudNextUiHelper.UpdateYamlTabState;
var
  Theme: TMangoHudNextTheme;
  ThemeName: string;
begin
  if not Assigned(FYamlMemo) then Exit;
  FYamlMemo.ReadOnly := not FConfig.CustomYaml;
  if Assigned(FApplyYamlBtn) then
    FApplyYamlBtn.Enabled := FConfig.CustomYaml;
  if Assigned(FYamlStatusLabel) then
  begin
    if FConfig.CustomYaml then
      FYamlStatusLabel.Caption := 'Manual mode active: edit MangoHud.yml below and click Apply YAML.'
    else if Trim(FConfig.ActiveTheme) <> '' then
    begin
      ThemeName := FConfig.ActiveTheme;
      if Assigned(FThemeRegistry) then
      begin
        Theme := FThemeRegistry.FindById(FConfig.ActiveTheme);
        if Assigned(Theme) then ThemeName := Theme.Name;
      end;
      FYamlStatusLabel.Caption := 'Theme active: ' + ThemeName + ' — options managed by GOverlay, hud provided by theme.';
    end
    else
      FYamlStatusLabel.Caption := 'Managed mode: MangoHud.yml is compiled automatically from the UI tabs.';
  end;
end;

procedure TMangoHudNextUiHelper.UpdatePresetCardStyles;
var
  i: Integer;
  TitleCol, DimTitleCol, SubCol: TColor;
  IsOverridden: Boolean;
begin
  if CurrentTheme = tmLight then
  begin
    TitleCol := LightTextColor;
    DimTitleCol := RGBToColor(100, 116, 139);
    SubCol := RGBToColor(71, 85, 105);
  end
  else
  begin
    TitleCol := DarkTextColor;
    DimTitleCol := RGBToColor(148, 163, 184);
    SubCol := RGBToColor(148, 163, 184);
  end;

  IsOverridden := (FConfig.ActiveTheme <> '') or FConfig.CustomYaml;
  if Assigned(FLayoutsHeaderLbl) then FLayoutsHeaderLbl.Font.Color := TitleCol;
  if Assigned(FLayoutsOverrideLbl) then FLayoutsOverrideLbl.Font.Color := SubCol;
  if Assigned(FColorHeaderLbl) then FColorHeaderLbl.Font.Color := TitleCol;
  if Assigned(FThemesHeaderLbl) then FThemesHeaderLbl.Font.Color := TitleCol;

  for i := 0 to 4 do
  begin
    if Assigned(FPresetCards[i]) then FPresetCards[i].Invalidate;
    if Assigned(FPresetTitles[i]) then
      FPresetTitles[i].Font.Color := IfThen(IsOverridden, DimTitleCol, TitleCol);
  end;
  for i := 0 to 3 do
  begin
    if Assigned(FColorCards[i]) then FColorCards[i].Invalidate;
    if Assigned(FColorTitles[i]) then
      FColorTitles[i].Font.Color := IfThen(IsOverridden, DimTitleCol, TitleCol);
  end;
  if Assigned(FActiveThemeCard) then FActiveThemeCard.Invalidate;
  if Assigned(FActiveThemeTitleLbl) then FActiveThemeTitleLbl.Font.Color := TitleCol;
  if Assigned(FActiveThemeMetaLbl) then FActiveThemeMetaLbl.Font.Color := SubCol;
  if Assigned(FActiveThemeDescLbl) then FActiveThemeDescLbl.Font.Color := SubCol;
end;

procedure TMangoHudNextUiHelper.StyleActiveThemeButtons;
var
  IsLight: Boolean;
  PrimarySS, GhostSS: WideString;
begin
  IsLight := (CurrentTheme = tmLight);
  if IsLight then
  begin
    PrimarySS := 'QPushButton { background-color: rgb(224,242,254); color: rgb(2,132,199); border: 1px solid rgb(14,165,233); border-radius: 6px; padding: 2px 10px; font-weight: 600; } ' +
                 'QPushButton:hover { background-color: rgb(186,230,253); border: 1px solid rgb(2,132,199); } ' +
                 'QPushButton:pressed { background-color: rgb(125,211,252); }';
    GhostSS   := 'QPushButton { background-color: rgb(248,250,252); color: rgb(71,85,105); border: 1px solid rgb(203,213,225); border-radius: 6px; padding: 2px 8px; font-weight: 500; } ' +
                 'QPushButton:hover { background-color: rgb(254,242,242); color: rgb(185,28,28); border: 1px solid rgb(248,113,113); } ' +
                 'QPushButton:pressed { background-color: rgb(254,226,226); }';
  end
  else
  begin
    PrimarySS := 'QPushButton { background-color: rgb(24,52,78); color: rgb(125,211,252); border: 1px solid rgb(56,189,248); border-radius: 6px; padding: 2px 10px; font-weight: 600; } ' +
                 'QPushButton:hover { background-color: rgb(32,70,104); color: rgb(224,242,254); border: 1px solid rgb(125,211,252); } ' +
                 'QPushButton:pressed { background-color: rgb(20,42,64); }';
    GhostSS   := 'QPushButton { background-color: rgb(30,36,54); color: rgb(148,163,184); border: 1px solid rgb(58,70,98); border-radius: 6px; padding: 2px 8px; font-weight: 500; } ' +
                 'QPushButton:hover { background-color: rgb(56,34,42); color: rgb(252,165,165); border: 1px solid rgb(248,113,113); } ' +
                 'QPushButton:pressed { background-color: rgb(44,26,32); }';
  end;

  if Assigned(FBrowseThemesBtn) then
  begin
    if IsLight then FBrowseThemesBtn.Font.Color := RGBToColor(2, 132, 199)
    else FBrowseThemesBtn.Font.Color := RGBToColor(125, 211, 252);
    {$IFDEF LCLqt6}
    if FBrowseThemesBtn.HandleAllocated then
      QWidget_setStyleSheet(TQtWidget(FBrowseThemesBtn.Handle).Widget, @PrimarySS);
    {$ENDIF}
  end;

  if Assigned(FClearThemeBtn) then
  begin
    if IsLight then FClearThemeBtn.Font.Color := RGBToColor(71, 85, 105)
    else FClearThemeBtn.Font.Color := RGBToColor(148, 163, 184);
    {$IFDEF LCLqt6}
    if FClearThemeBtn.HandleAllocated then
      QWidget_setStyleSheet(TQtWidget(FClearThemeBtn.Handle).Widget, @GhostSS);
    {$ENDIF}
  end;
end;

procedure TMangoHudNextUiHelper.ApplyTheme;
var
  IsLight: Boolean;
  PageBg, CardBg, TitleCol, SubCol, InputBg, InputFg: TColor;
  i: Integer;
  P: TPanel;
  L: TLabel;
  T: TToggleSwitch;
  CB: TColorButton;
  C: TWinControl;
  Btn: TBitBtn;
  SS: WideString;
begin
  IsLight := (CurrentTheme = tmLight);
  if IsLight then
  begin
    PageBg := RGBToColor(245, 246, 248);
    CardBg := $00F0F0F0;
    TitleCol := LightTextColor;
    SubCol := LightTextColor;
    InputBg := clWhite;
    InputFg := RGBToColor(26, 34, 51);
    SS := 'QLineEdit, QSpinBox, QDoubleSpinBox, QComboBox, QPlainTextEdit { background-color: rgb(255,255,255); color: rgb(26,34,51); border: 1px solid rgb(200,206,218); border-radius: 6px; padding: 2px 6px; }' +
          'QLineEdit:hover, QSpinBox:hover, QDoubleSpinBox:hover, QComboBox:hover { border: 1px solid rgb(140,160,190); }' +
          'QLineEdit:focus, QSpinBox:focus, QDoubleSpinBox:focus, QComboBox:focus, QPlainTextEdit:focus { border: 1px solid rgb(48,120,200); }';
  end
  else
  begin
    PageBg := RGBToColor(22, 26, 40);
    CardBg := DARK_CARD_BG;
    TitleCol := DarkTextColor;
    SubCol := RGBToColor(226, 232, 245);
    InputBg := RGBToColor(38, 46, 72);
    InputFg := clWhite;
    SS := 'QLineEdit, QSpinBox, QDoubleSpinBox, QComboBox, QPlainTextEdit { background-color: rgb(38,46,72); color: rgb(255,255,255); border: 1px solid rgb(55,70,108); border-radius: 6px; padding: 2px 6px; }' +
          'QLineEdit:hover, QSpinBox:hover, QDoubleSpinBox:hover, QComboBox:hover { border: 1px solid rgb(80,110,170); }' +
          'QLineEdit:focus, QSpinBox:focus, QDoubleSpinBox:focus, QComboBox:focus, QPlainTextEdit:focus { border: 1px solid rgb(48,190,240); }';
  end;

  for i := 1 to 5 do
  begin
    if Assigned(FScrollBoxes[i]) then
      FScrollBoxes[i].Color := PageBg;
    if Assigned(FBgPanels[i]) then
    begin
      FBgPanels[i].Color := PageBg;
      FBgPanels[i].Invalidate;
    end;
  end;

  if Assigned(FPresetsScrollBox) then
  begin
    FPresetsScrollBox.Color := PageBg;
    ApplyModernScrollBarStylesheet(FPresetsScrollBox);
  end;
  if Assigned(FPresetsWrapper) then FPresetsWrapper.Invalidate;

  for i := 0 to FCards.Count - 1 do
  begin
    P := TPanel(FCards[i]);
    if Assigned(P) then
    begin
      P.Color := CardBg;
      P.Invalidate;
    end;
  end;
  for i := 0 to FSubCards.Count - 1 do
  begin
    P := TPanel(FSubCards[i]);
    if Assigned(P) then
    begin
      P.Color := CardBg;
      P.Invalidate;
    end;
  end;
  for i := 0 to FTitles.Count - 1 do
  begin
    L := TLabel(FTitles[i]);
    if Assigned(L) then
      L.Font.Color := TitleCol;
  end;
  for i := 0 to FSecTitles.Count - 1 do
  begin
    L := TLabel(FSecTitles[i]);
    if Assigned(L) then
      L.Font.Color := TitleCol;
  end;
  for i := 0 to FSubLabels.Count - 1 do
  begin
    L := TLabel(FSubLabels[i]);
    if Assigned(L) then
      L.Font.Color := SubCol;
  end;
  for i := 0 to FToggles.Count - 1 do
  begin
    T := TToggleSwitch(FToggles[i]);
    if Assigned(T) then
    begin
      T.Color := CardBg;
      T.Font.Color := SubCol;
      T.Width := T.GetOptimalWidth;
      T.Invalidate;
    end;
  end;
  for i := 0 to FColorBtns.Count - 1 do
  begin
    CB := TColorButton(FColorBtns[i]);
    if Assigned(CB) then
      CB.Color := CardBg;
  end;
  for i := 0 to FInputs.Count - 1 do
  begin
    C := TWinControl(FInputs[i]);
    if Assigned(C) then
    begin
      C.Color := InputBg;
      C.Font.Color := InputFg;
      {$IFDEF LCLqt6}
      if C.HandleAllocated then
        QWidget_setStyleSheet(TQtWidget(C.Handle).Widget, @SS);
      {$ENDIF}
    end;
  end;
  for i := 0 to FButtons.Count - 1 do
  begin
    Btn := TBitBtn(FButtons[i]);
    if Assigned(Btn) then
      StyleBitBtnTheme(Btn, TitleCol, CardBg);
  end;

  StyleActiveThemeButtons;
  UpdatePresetCardStyles;
  UpdateThemeModeBanners;
end;

procedure TMangoHudNextUiHelper.ReflowVisualTab(AW, AH: Integer);
const
  MARGIN = 4;
  GAP    = 8;
  ROW1_H = 122;
  ROW2_H = 126;
  ROW3_H = 108;
var
  CW, HalfW, Col1X, Col2X, TopY, Row2Top, Row3Top, TotalH: Integer;
begin
  if not Assigned(FBgPanels[1]) then Exit;
  CW := Max(480, AW - 2 * MARGIN);
  HalfW := (CW - GAP) div 2;
  TopY := MARGIN;
  if Assigned(FThemeBanners[1]) and FThemeBanners[1].Visible then
  begin
    FThemeBanners[1].SetBounds(MARGIN, MARGIN, CW, THEME_BANNER_H);
    TopY := MARGIN + THEME_BANNER_H + GAP;
  end;
  Row2Top := TopY + ROW1_H + GAP;
  Row3Top := Row2Top + ROW2_H + GAP;
  TotalH := Max(AH, Row3Top + ROW3_H + MARGIN);

  FBgPanels[1].SetBounds(0, 0, AW, TotalH);

  // Row 1: Typography | Screen Placement
  FVisTypoCard.SetBounds(MARGIN, TopY, HalfW, ROW1_H);
  FVisFontLbl.SetBounds(12, 38, Max(120, HalfW - 180), 18);
  FFontEdit.SetBounds(12, 58, Max(120, HalfW - 190), 26);
  FVisFontSizeLbl.SetBounds(FFontEdit.Left + FFontEdit.Width + 10, 38, 74, 18);
  FFontSizeSpin.SetBounds(FVisFontSizeLbl.Left, 58, 74, 26);
  FVisTextColLbl.SetBounds(FFontSizeSpin.Left + FFontSizeSpin.Width + 10, 38, 72, 18);
  FTextColorBtn.SetBounds(FVisTextColLbl.Left + 8, 59, 24, 24);

  FVisScreenCard.SetBounds(MARGIN + HalfW + GAP, TopY, CW - HalfW - GAP, ROW1_H);
  FVisPosXLbl.SetBounds(12, 38, 120, 18);
  FPosXSpin.SetBounds(12, 58, 110, 26);
  FVisPosYLbl.SetBounds(146, 38, 120, 18);
  FPosYSpin.SetBounds(146, 58, 110, 26);

  // Row 2: Canvas & Frame | Flow & Grid
  FVisCanvasCard.SetBounds(MARGIN, Row2Top, HalfW, ROW2_H);
  Col1X := 12;
  Col2X := HalfW div 2 + 4;
  FBgToggle.SetBounds(Col1X, 42, FBgToggle.GetOptimalWidth, 20);
  FTrimBgToggle.SetBounds(Col2X, 42, FTrimBgToggle.GetOptimalWidth, 20);
  FDebugBoxesToggle.SetBounds(Col1X, 76, FDebugBoxesToggle.GetOptimalWidth, 20);
  FUseIconsToggle.SetBounds(Col2X, 76, FUseIconsToggle.GetOptimalWidth, 20);

  FVisFlowCard.SetBounds(MARGIN + HalfW + GAP, Row2Top, CW - HalfW - GAP, ROW2_H);
  FVisPadLbl.SetBounds(12, 38, 96, 18);
  FPaddingSpin.SetBounds(12, 58, 90, 26);
  FVisColGapLbl.SetBounds(118, 38, 96, 18);
  FColGapSpin.SetBounds(118, 58, 90, 26);
  FVisRowGapLbl.SetBounds(224, 38, 96, 18);
  FRowGapSpin.SetBounds(224, 58, 90, 26);

  // Row 3: Display & Output
  FVisOutputCard.SetBounds(MARGIN, Row3Top, CW, ROW3_H);
  FVisOutputLbl.SetBounds(12, 38, 130, 18);
  FOutputCombo.SetBounds(12, 58, 140, 26);
  FNoDisplayToggle.SetBounds(178, 61, FNoDisplayToggle.GetOptimalWidth, 20);
  FToggleHudBtn.SetBounds(Max(390, CW - 208), 55, 192, 30);
end;

procedure TMangoHudNextUiHelper.ReflowPerfTab(AW, AH: Integer);
const
  MARGIN  = 4;
  GAP     = 8;
  CARD0_H = 114;
  CARD1_H = 152;
var
  CW, SecW, Sec1Left, Sec2Left, Col1X, Col2X, TopY, TotalH: Integer;
begin
  if not Assigned(FBgPanels[2]) then Exit;
  CW := Max(480, AW - 2 * MARGIN);
  SecW := (CW - 3 * GAP) div 2;
  Sec1Left := GAP;
  Sec2Left := Sec1Left + SecW + GAP;
  Col1X := 12;
  Col2X := SecW div 2 + 6;
  TopY := MARGIN;
  if Assigned(FThemeBanners[2]) and FThemeBanners[2].Visible then
  begin
    FThemeBanners[2].SetBounds(MARGIN, MARGIN, CW, THEME_BANNER_H);
    TopY := MARGIN + THEME_BANNER_H + GAP;
  end;
  TotalH := Max(AH, TopY + CARD0_H + GAP + CARD1_H + MARGIN);

  FBgPanels[2].SetBounds(0, 0, AW, TotalH);

  // Card 0: Rate Control | Display & Sync
  FPerfCard0.SetBounds(MARGIN, TopY, CW, CARD0_H);
  FPerfRateSec.SetBounds(Sec1Left, GAP, SecW, CARD0_H - 2 * GAP);
  FPerfDispSec.SetBounds(Sec2Left, GAP, SecW, CARD0_H - 2 * GAP);

  FFpsLimitLbl.SetBounds(12, 32, 200, 18);
  FFpsLimitSpin.SetBounds(12, 54, 140, 26);

  FHdrToggle.SetBounds(Col1X, 34, FHdrToggle.GetOptimalWidth, 20);
  FAntiLagToggle.SetBounds(Col2X, 34, FAntiLagToggle.GetOptimalWidth, 20);
  FResToggle.SetBounds(Col1X, 64, FResToggle.GetOptimalWidth, 20);

  // Card 1: Frame Rate | Frame Timing
  FPerfCard1.SetBounds(MARGIN, TopY + CARD0_H + GAP, CW, CARD1_H);
  FPerfFpsSec.SetBounds(Sec1Left, GAP, SecW, CARD1_H - 2 * GAP);
  FPerfTimeSec.SetBounds(Sec2Left, GAP, SecW, CARD1_H - 2 * GAP);

  FFpsToggle.SetBounds(Col1X, 34, FFpsToggle.GetOptimalWidth, 20);
  FRefreshFpsToggle.SetBounds(Col2X, 34, FRefreshFpsToggle.GetOptimalWidth, 20);
  FAppFpsToggle.SetBounds(Col1X, 64, FAppFpsToggle.GetOptimalWidth, 20);
  FFrameCountToggle.SetBounds(Col2X, 64, FFrameCountToggle.GetOptimalWidth, 20);
  FHudFpsToggle.SetBounds(Col1X, 94, FHudFpsToggle.GetOptimalWidth, 20);
  FEngineNameToggle.SetBounds(Col2X, 94, FEngineNameToggle.GetOptimalWidth, 20);
  FEngineColorBtn.SetBounds(FEngineNameToggle.Left + FEngineNameToggle.Width + 6, 94, 20, 20);

  FFrametimeToggle.SetBounds(Col1X, 34, FFrametimeToggle.GetOptimalWidth, 20);
  FFrametimeMinMaxToggle.SetBounds(Col2X, 34, FFrametimeMinMaxToggle.GetOptimalWidth, 20);
  FFrametimeGraphToggle.SetBounds(Col1X, 64, FFrametimeGraphToggle.GetOptimalWidth, 20);
end;

procedure TMangoHudNextUiHelper.ReflowMetricsTab(AW, AH: Integer);
const
  MARGIN     = 4;
  GAP        = 8;
  BASE_GPU_H = 296;
  BASE_CPU_H = 196;
  BASE_MEM_H = 142;
  Col1X      = 12;
  R1Y        = 32;
  R2Y        = 60;
  R3Y        = 88;
  R4Y        = 116;
var
  CW, SecW, Sec1Left, Sec2Left, Col2X, TopY: Integer;
  GpuTopH, GpuBotH, Row2Top, TotalH: Integer;
begin
  if not Assigned(FBgPanels[3]) then Exit;
  CW := Max(480, AW - 2 * MARGIN);
  SecW := (CW - 3 * GAP) div 2;
  Sec1Left := GAP;
  Sec2Left := Sec1Left + SecW + GAP;
  Col2X := SecW div 2 + 6;

  TopY := MARGIN;
  if Assigned(FThemeBanners[3]) and FThemeBanners[3].Visible then
  begin
    FThemeBanners[3].SetBounds(MARGIN, MARGIN, CW, THEME_BANNER_H);
    TopY := MARGIN + THEME_BANNER_H + GAP;
  end;
  TotalH := Max(AH, TopY + BASE_GPU_H + GAP + BASE_CPU_H + GAP + BASE_MEM_H + MARGIN);
  FBgPanels[3].SetBounds(0, 0, AW, TotalH);

  // ── GPU Metrics Card ─────────────────────────────────────────────────────
  FMtGpuCard.SetBounds(MARGIN, TopY, CW, BASE_GPU_H);
  FGpuTitleLbl.SetBounds(16, 10, FGpuTitleLbl.Width, 22);
  FGpuColorBtn.SetBounds(FGpuTitleLbl.Left + FGpuTitleLbl.Width + 10, 8, 22, 22);
  FGpuLabelEdit.SetBounds(FGpuColorBtn.Left + FGpuColorBtn.Width + 8, 7, 175, 24);
  FGpuIdxSpin.SetBounds(CW - 76, 7, 62, 24);
  FGpuIdxLbl.SetBounds(FGpuIdxSpin.Left - 74, 10, 70, 18);

  GpuTopH := 146;
  GpuBotH := BASE_GPU_H - 46 - GpuTopH - GAP - 10;
  Row2Top := 46 + GpuTopH + GAP;

  FGpuCoreSec.SetBounds(Sec1Left, 46, SecW, GpuTopH);
  FGpuThermalSec.SetBounds(Sec2Left, 46, SecW, GpuTopH);
  FGpuPowerSec.SetBounds(Sec1Left, Row2Top, SecW, GpuBotH);
  FGpuInfoSec.SetBounds(Sec2Left, Row2Top, SecW, GpuBotH);

  FGpuLoadToggle.SetBounds(Col1X, R1Y, FGpuLoadToggle.GetOptimalWidth, 20);
  FGpuClockToggle.SetBounds(Col2X, R1Y, FGpuClockToggle.GetOptimalWidth, 20);
  FVramUsedToggle.SetBounds(Col1X, R2Y, FVramUsedToggle.GetOptimalWidth, 20);
  FVramColorBtn.SetBounds(Col1X + FVramUsedToggle.Width + 6, R2Y, 20, 20);
  FVramClockToggle.SetBounds(Col2X, R2Y, FVramClockToggle.GetOptimalWidth, 20);
  FVramTotalToggle.SetBounds(Col1X, R3Y, FVramTotalToggle.GetOptimalWidth, 20);
  FGttUsedToggle.SetBounds(Col2X, R3Y, FGttUsedToggle.GetOptimalWidth, 20);
  FProcGpuLoadToggle.SetBounds(Col1X, R4Y, FProcGpuLoadToggle.GetOptimalWidth, 20);
  FProcVramToggle.SetBounds(Col2X, R4Y, FProcVramToggle.GetOptimalWidth, 20);

  FGpuTempToggle.SetBounds(Col1X, R1Y, FGpuTempToggle.GetOptimalWidth, 20);
  FVramTempToggle.SetBounds(Col2X, R1Y, FVramTempToggle.GetOptimalWidth, 20);
  FGpuJuncToggle.SetBounds(Col1X, R2Y, FGpuJuncToggle.GetOptimalWidth, 20);
  FGpuFanToggle.SetBounds(Col2X, R2Y, FGpuFanToggle.GetOptimalWidth, 20);

  FGpuPowerToggle.SetBounds(Col1X, R1Y, FGpuPowerToggle.GetOptimalWidth, 20);
  FGpuVoltToggle.SetBounds(Col2X, R1Y, FGpuVoltToggle.GetOptimalWidth, 20);
  FGpuPowerLimToggle.SetBounds(Col1X, R2Y, FGpuPowerLimToggle.GetOptimalWidth, 20);

  FGpuNameToggle.SetBounds(Col1X, R1Y, FGpuNameToggle.GetOptimalWidth, 20);
  FVkDriverToggle.SetBounds(Col2X, R1Y, FVkDriverToggle.GetOptimalWidth, 20);

  // ── CPU Metrics Card ─────────────────────────────────────────────────────
  FMtCpuCard.SetBounds(MARGIN, TopY + BASE_GPU_H + GAP, CW, BASE_CPU_H);
  FCpuTitleLbl.SetBounds(16, 10, FCpuTitleLbl.Width, 22);
  FCpuColorBtn.SetBounds(FCpuTitleLbl.Left + FCpuTitleLbl.Width + 10, 8, 22, 22);
  FCpuLabelEdit.SetBounds(FCpuColorBtn.Left + FCpuColorBtn.Width + 8, 7, 175, 24);

  FCpuCoreSec.SetBounds(Sec1Left, 46, SecW, BASE_CPU_H - 56);
  FCpuThermalSec.SetBounds(Sec2Left, 46, SecW, BASE_CPU_H - 56);

  FCpuLoadToggle.SetBounds(Col1X, R1Y, FCpuLoadToggle.GetOptimalWidth, 20);
  FCpuFreqToggle.SetBounds(Col2X, R1Y, FCpuFreqToggle.GetOptimalWidth, 20);
  FCpuMaxLoadToggle.SetBounds(Col1X, R2Y, FCpuMaxLoadToggle.GetOptimalWidth, 20);
  FCpuPerCoreToggle.SetBounds(Col2X, R2Y, FCpuPerCoreToggle.GetOptimalWidth, 20);

  FCpuTempToggle.SetBounds(Col1X, R1Y, FCpuTempToggle.GetOptimalWidth, 20);
  FCpuPowerToggle.SetBounds(Col2X, R1Y, FCpuPowerToggle.GetOptimalWidth, 20);
  FCpuUncoreToggle.SetBounds(Col1X, R2Y, FCpuUncoreToggle.GetOptimalWidth, 20);
  FCpuSensorLbl.SetBounds(Col1X, R3Y + 3, 52, 18);
  FCpuSensorEdit.SetBounds(Col1X + 54, R3Y, Max(120, SecW - Col1X - 66), 24);

  // ── Memory metrics Card ──────────────────────────────────────────────────
  FMtMemCard.SetBounds(MARGIN, TopY + BASE_GPU_H + GAP + BASE_CPU_H + GAP, CW, BASE_MEM_H);
  FMemTitleLbl.SetBounds(16, 10, FMemTitleLbl.Width, 22);
  FMemSwapSec.SetBounds(Sec1Left, 42, CW - 2 * GAP, BASE_MEM_H - 52);

  FRamUsedToggle.SetBounds(Col1X, R1Y, FRamUsedToggle.GetOptimalWidth, 20);
  FRamColorBtn.SetBounds(Col1X + FRamUsedToggle.Width + 6, R1Y, 20, 20);
  FRamTempToggle.SetBounds(FMemSwapSec.Width div 2 + 6, R1Y, FRamTempToggle.GetOptimalWidth, 20);
  FRamTotalToggle.SetBounds(Col1X, R2Y, FRamTotalToggle.GetOptimalWidth, 20);
  FSwapUsedToggle.SetBounds(FMemSwapSec.Width div 2 + 6, R2Y, FSwapUsedToggle.GetOptimalWidth, 20);
end;

procedure TMangoHudNextUiHelper.ReflowExtrasTab(AW, AH: Integer);
const
  MARGIN = 4;
  GAP    = 8;
  SYS_H  = 312;
  EXEC_H = 190;
  Col1X  = 12;
  R1Y    = 32;
  R2Y    = 60;
  R3Y    = 88;
var
  CW, SecW, Sec1Left, Sec2Left, Col2X, SubH, Row2Top, TopY, TotalH: Integer;
begin
  if not Assigned(FBgPanels[4]) then Exit;
  CW := Max(480, AW - 2 * MARGIN);
  SecW := (CW - 3 * GAP) div 2;
  Sec1Left := GAP;
  Sec2Left := Sec1Left + SecW + GAP;
  Col2X := SecW div 2 + 6;
  TopY := MARGIN;
  if Assigned(FThemeBanners[4]) and FThemeBanners[4].Visible then
  begin
    FThemeBanners[4].SetBounds(MARGIN, MARGIN, CW, THEME_BANNER_H);
    TopY := MARGIN + THEME_BANNER_H + GAP;
  end;
  TotalH := Max(AH, TopY + SYS_H + GAP + EXEC_H + MARGIN);

  FBgPanels[4].SetBounds(0, 0, AW, TotalH);

  // Card 0: System & Environment
  FExtSysCard.SetBounds(MARGIN, TopY, CW, SYS_H);
  SubH := (SYS_H - 46 - GAP - 10) div 2;
  Row2Top := 46 + SubH + GAP;

  FExtPlatSec.SetBounds(Sec1Left, 46, SecW, SubH);
  FExtWineSec.SetBounds(Sec2Left, 46, SecW, SubH);
  FExtGameSec.SetBounds(Sec1Left, Row2Top, SecW, SubH);
  FExtHwSec.SetBounds(Sec2Left, Row2Top, SecW, SubH);

  FOsNameToggle.SetBounds(Col1X, R1Y, FOsNameToggle.GetOptimalWidth, 20);
  FKernelToggle.SetBounds(Col2X, R1Y, FKernelToggle.GetOptimalWidth, 20);
  FSessionToggle.SetBounds(Col1X, R2Y, FSessionToggle.GetOptimalWidth, 20);
  FArchToggle.SetBounds(Col2X, R2Y, FArchToggle.GetOptimalWidth, 20);
  FClientExeToggle.SetBounds(Col1X, R3Y, FClientExeToggle.GetOptimalWidth, 20);

  FWineVerToggle.SetBounds(Col1X, R1Y, FWineVerToggle.GetOptimalWidth, 20);
  FWineSyncToggle.SetBounds(Col2X, R1Y, FWineSyncToggle.GetOptimalWidth, 20);

  FGameModeToggle.SetBounds(Col1X, R1Y, FGameModeToggle.GetOptimalWidth, 20);
  FVkBasaltToggle.SetBounds(Col2X, R1Y, FVkBasaltToggle.GetOptimalWidth, 20);
  FRememberFocusToggle.SetBounds(Col1X, R2Y, FRememberFocusToggle.GetOptimalWidth, 20);

  FCpuNameToggle.SetBounds(Col1X, R1Y, FCpuNameToggle.GetOptimalWidth, 20);
  FCpuGovToggle.SetBounds(Col2X, R1Y, FCpuGovToggle.GetOptimalWidth, 20);
  FPowerProfToggle.SetBounds(Col1X, R2Y, FPowerProfToggle.GetOptimalWidth, 20);
  FMediaToggle.SetBounds(Col2X, R2Y, FMediaToggle.GetOptimalWidth, 20);

  // Card 1: Custom Exec & Blacklist
  FExtExecCard.SetBounds(MARGIN, TopY + SYS_H + GAP, CW, EXEC_H);
  FExtCmdSec.SetBounds(Sec1Left, 44, SecW, EXEC_H - 54);
  FExtBlSec.SetBounds(Sec2Left, 44, SecW, EXEC_H - 54);

  FExecLabelLbl.SetBounds(12, 30, SecW - 24, 18);
  FExecLabelEdit.SetBounds(12, 48, Min(180, SecW - 24), 26);
  FExecCmdLbl.SetBounds(12, 80, SecW - 24, 18);
  FExecCmdEdit.SetBounds(12, 98, SecW - 24, 26);

  FBlLbl.SetBounds(12, 30, SecW - 24, 18);
  FBlacklistMemo.SetBounds(12, 50, SecW - 24, EXEC_H - 54 - 60);
end;

procedure TMangoHudNextUiHelper.ReflowYamlTab(AW, AH: Integer);
const
  MARGIN = 4;
var
  CW, CardH: Integer;
begin
  if not Assigned(FBgPanels[5]) then Exit;
  CW := Max(480, AW - 2 * MARGIN);
  CardH := Max(420, AH - 2 * MARGIN);
  FBgPanels[5].SetBounds(0, 0, AW, Max(AH, CardH + 2 * MARGIN));

  FYamlCard.SetBounds(MARGIN, MARGIN, CW, CardH);
  FCustomYamlToggle.SetBounds(16, 44, FCustomYamlToggle.GetOptimalWidth, 20);
  FYamlStatusLabel.SetBounds(16, 70, CW - 32, 18);
  FYamlMemo.SetBounds(16, 94, CW - 32, CardH - 144);
  FApplyYamlBtn.SetBounds(16, CardH - 40, 130, 30);
  FResetYamlBtn.SetBounds(156, CardH - 40, 150, 30);
  FOpenYamlBtn.SetBounds(316, CardH - 40, 120, 30);
end;

procedure TMangoHudNextUiHelper.Reflow(AContentW, AContentH: Integer);
const
  HDR_TO_CARD = 28;
  SEC_GAP     = 22;
  CONTENT_H   = HDR_TO_CARD + PRESET_CARD_H + SEC_GAP +
                HDR_TO_CARD + PRESET_CARD_H + SEC_GAP +
                HDR_TO_CARD + ACTIVE_THEME_CARD_H;
  MIN_TOP_PAD = 16;
var
  i, GridW, ViewW, ViewH, CardW5, CardW4, CW, X: Integer;
  TopPad, LayoutTop, ColorHdrTop, ColorTop, ThemeHdrTop, ThemeTop, TotalH: Integer;
  TabW, TabH: Integer;
  MainForm: Tgoverlayform;
begin
  // Presets tab: unified responsive grid inside scrollbox
  if Assigned(FPresetsWrapper) and Assigned(FPresetTab) then
  begin
    if Assigned(FPresetsScrollBox) and (FPresetsScrollBox.ClientWidth > 100) then
    begin
      ViewW := FPresetsScrollBox.ClientWidth;
      ViewH := FPresetsScrollBox.ClientHeight;
    end
    else
    begin
      ViewW := AContentW;
      ViewH := FPresetTab.ClientHeight;
    end;

    GridW := Min(920, Max(680, ViewW - 2 * PRESET_OUTER_PAD));
    TopPad := Min(48, Max(MIN_TOP_PAD, (ViewH - CONTENT_H - 68) div 2));
    if FOwnerForm is Tgoverlayform then
    begin
      MainForm := Tgoverlayform(FOwnerForm);
      if Assigned(MainForm.FMangoHudNextMissingBanner) and
         MainForm.FMangoHudNextMissingBanner.Visible and
         (MainForm.FMangoHudNextMissingBanner.Parent = FPresetTab) then
      begin
        MainForm.FMangoHudNextMissingBanner.SetBounds(16, 12, Max(200, FPresetTab.ClientWidth - 32), 72);
        MainForm.FMangoHudNextMissingBanner.BringToFront;
        TopPad := Max(MainForm.FMangoHudNextMissingBanner.Top + MainForm.FMangoHudNextMissingBanner.Height + 16, TopPad);
      end;
    end;

    if Assigned(FLayoutsHeaderLbl) then
    begin
      FLayoutsHeaderLbl.Left := 0;
      FLayoutsHeaderLbl.Top := TopPad;
    end;
    if Assigned(FLayoutsOverrideLbl) and Assigned(FLayoutsHeaderLbl) then
    begin
      FLayoutsOverrideLbl.Left := FLayoutsHeaderLbl.Left + FLayoutsHeaderLbl.Width + 10;
      FLayoutsOverrideLbl.Top := TopPad + 2;
    end;

    LayoutTop := TopPad + HDR_TO_CARD;
    CardW5 := (GridW - 4 * PRESET_CARD_GAP) div 5;
    for i := 0 to 4 do
      if Assigned(FPresetCards[i]) then
      begin
        X := i * (CardW5 + PRESET_CARD_GAP);
        if i = 4 then CW := GridW - X else CW := CardW5;
        FPresetCards[i].SetBounds(X, LayoutTop, CW, PRESET_CARD_H);
        if Assigned(FPresetImages[i]) then
          FPresetImages[i].SetBounds((CW - 70) div 2, 16, 70, 70);
        if Assigned(FPresetTitles[i]) then
          FPresetTitles[i].SetBounds(4, 96, CW - 8, 20);
      end;

    ColorHdrTop := LayoutTop + PRESET_CARD_H + SEC_GAP;
    if Assigned(FColorHeaderLbl) then
    begin
      FColorHeaderLbl.Left := 0;
      FColorHeaderLbl.Top := ColorHdrTop;
    end;
    ColorTop := ColorHdrTop + HDR_TO_CARD;
    CardW4 := (GridW - 3 * PRESET_CARD_GAP) div 4;
    for i := 0 to 3 do
      if Assigned(FColorCards[i]) then
      begin
        X := i * (CardW4 + PRESET_CARD_GAP);
        if i = 3 then CW := GridW - X else CW := CardW4;
        FColorCards[i].SetBounds(X, ColorTop, CW, PRESET_CARD_H);
        if Assigned(FColorImages[i]) then
          FColorImages[i].SetBounds((CW - 70) div 2, 16, 70, 70);
        if Assigned(FColorTitles[i]) then
          FColorTitles[i].SetBounds(4, 96, CW - 8, 20);
      end;

    ThemeHdrTop := ColorTop + PRESET_CARD_H + SEC_GAP;
    if Assigned(FThemesHeaderLbl) then
    begin
      FThemesHeaderLbl.Left := 0;
      FThemesHeaderLbl.Top := ThemeHdrTop;
    end;

    ThemeTop := ThemeHdrTop + HDR_TO_CARD;
    if Assigned(FActiveThemeCard) then
    begin
      FActiveThemeCard.SetBounds(0, ThemeTop, GridW, ACTIVE_THEME_CARD_H);
      LayoutActiveThemeCard;
    end;

    TotalH := Max(ViewH, ThemeTop + ACTIVE_THEME_CARD_H + 84);
    FPresetsWrapper.SetBounds(Max(0, (ViewW - GridW) div 2), 0, GridW, TotalH);

    UpdatePresetCardStyles;
  end;

  for i := 1 to 5 do
  begin
    if Assigned(FScrollBoxes[i]) and (FScrollBoxes[i].ClientWidth > 100) then
    begin
      TabW := FScrollBoxes[i].ClientWidth;
      TabH := FScrollBoxes[i].ClientHeight;
    end
    else
    begin
      TabW := Max(520, AContentW);
      TabH := Max(420, AContentH);
    end;
    case i of
      1: ReflowVisualTab(TabW, TabH);
      2: ReflowPerfTab(TabW, TabH);
      3: ReflowMetricsTab(TabW, TabH);
      4: ReflowExtrasTab(TabW, TabH);
      5: ReflowYamlTab(TabW, TabH);
    end;
  end;
end;

function TMangoHudNextUiHelper.OwnsTabSheet(ATab: TTabSheet): Boolean;
begin
  Result := Assigned(ATab) and (
    (ATab = FPresetTab) or (ATab = FVisualTab) or (ATab = FPerfTab) or
    (ATab = FMetricsTab) or (ATab = FExtrasTab) or (ATab = FYamlTab)
  );
end;

end.
