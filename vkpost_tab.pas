unit vkpost_tab;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, StrUtils, FileUtil, Forms, Controls, Graphics, Dialogs,
  ExtCtrls, StdCtrls, Buttons, ComCtrls, Spin, Math, Types,
  themeunit, overlay_config, overlay_utils, configmanager, toggle_switch, tab_anim;

type
  TVkPostGetCfgPathProc = function: string of object;

  TVkPostChipHit = record
    Rect: TRect;
    LeftBtnRect: TRect;
    RightBtnRect: TRect;
    CloseBtnRect: TRect;
  end;

  TVkPostHoverBtn = (vphNone, vphLeft, vphRight, vphClose, vphChip);

  TBuiltinRow = record
    Panel: TPanel;
    AdvPanel: TPanel;
    AdvBtn: TBitBtn;
    Toggle: TToggleSwitch;
    TitleLbl: TLabel;
    DescLbl: TLabel;
    Category: Integer; // 0:Sharpening 1:Anti-Aliasing 2:Color & Tone 3:Film & Engine
    AdvExpanded: Boolean;
    BaseH: Integer;
    AdvH: Integer;
  end;

  { TVkPostTabHelper }

  TVkPostTabHelper = class
  private
    FOwnerForm: TForm;
    FParentPanel: TPanel;
    FLoading: Boolean;
    FRebuildingUniforms: Boolean;
    FGetCfgPath: TVkPostGetCfgPathProc;
    FOnCaptureKeyClick: TNotifyEvent;
    FVersion: string;
    FChannel: string;
    FActiveGameName: string;

    // Top-level layout
    FSubTabs: TPageControl;
    FSubTabAnimator: TTabEntranceAnimator;
    FBuiltinsSheet: TTabSheet;
    FReshadeSheet: TTabSheet;
    FHotkeysSheet: TTabSheet;
    FPipelineCard: TPanel;
    FPipelineTitleLbl: TLabel;
    FPipelineHintLbl: TLabel;
    FPipelineSyncBtn: TBitBtn;
    FPipelinePB: TPaintBox;
    FPipelineSB: TScrollBar;
    FChipHits: array of TVkPostChipHit;
    FDragIdx: Integer;
    FDragStartX: Integer;
    FDragCurrentX: Integer;
    FHoverChipIdx: Integer;
    FHoverBtn: TVkPostHoverBtn;
    FPipelineScrollPos: Integer;

    // Silent data preservation
    FPresetsRaw: TStringList;
    FPipelineEffects: TStringList;
    FEnabledFxRelPaths: TStringList;
    FCustomFxDefinitions: TStringList;
    FSelectedFxTechniques: TStringList;
    FAllFxRelPaths: TStringList;
    FUniformOverrides: TStringList;
    FSelectedFxRelPath: string;
    FCurrentUniforms: TVkPostFxUniformArray;
    FFxUniformCachePaths: TStringList;
    FFxUniformCacheData: array of TVkPostFxUniformArray;

    // Sub-tab 1: Built-in Effects
    FBuiltinsScroll: TScrollBox;
    FCategoryHeaders: array[0..3] of TLabel;
    FBuiltinRows: array[0..10] of TBuiltinRow; // 0:CAS 1:RCAS 2:DLS 3:FXAA 4:SMAA 5:Deband 6:Color 7:Grain 8:Vignette 9:LUT 10:Depth

    FCasSwitch: TToggleSwitch;
    FCasSharpBar: TTrackBar;
    FCasSharpVal: TLabel;
    FCasHaloBar: TTrackBar;
    FCasHaloVal: TLabel;
    FCasDenBar: TTrackBar;
    FCasDenVal: TLabel;
    FCasLumaSwitch: TToggleSwitch;

    FRcasSwitch: TToggleSwitch;
    FRcasSharpBar: TTrackBar;
    FRcasSharpVal: TLabel;
    FRcasDenoiseSwitch: TToggleSwitch;

    FDlsSwitch: TToggleSwitch;
    FDlsSharpBar: TTrackBar;
    FDlsSharpVal: TLabel;
    FDlsDenLbl: TLabel;
    FDlsDenBar: TTrackBar;
    FDlsDenVal: TLabel;

    FFxaaSwitch: TToggleSwitch;
    FFxaaSubpixBar: TTrackBar;
    FFxaaSubpixVal: TLabel;
    FFxaaEdgeEdit: TFloatSpinEdit;
    FFxaaEdgeMinEdit: TFloatSpinEdit;

    FSmaaSwitch: TToggleSwitch;
    FSmaaEdgeCombo: TComboBox;
    FSmaaThreshBar: TTrackBar;
    FSmaaThreshVal: TLabel;
    FSmaaDepthThreshEdit: TFloatSpinEdit;
    FSmaaStepsSpin: TSpinEdit;
    FSmaaDiagSpin: TSpinEdit;
    FSmaaCornerSpin: TSpinEdit;

    FDebandSwitch: TToggleSwitch;
    FDebandRangeBar: TTrackBar;
    FDebandRangeVal: TLabel;
    FDebandIterLbl: TLabel;
    FDebandIterSpin: TSpinEdit;
    FDebandAvgEdit: TFloatSpinEdit;
    FDebandMaxEdit: TFloatSpinEdit;
    FDebandMidEdit: TFloatSpinEdit;

    FColorSwitch: TToggleSwitch;
    FColorBriLbl: TLabel;
    FColorBriBar: TTrackBar;
    FColorBriVal: TLabel;
    FColorConLbl: TLabel;
    FColorConBar: TTrackBar;
    FColorConVal: TLabel;
    FColorGamLbl: TLabel;
    FColorGamBar: TTrackBar;
    FColorGamVal: TLabel;
    FColorSatLbl: TLabel;
    FColorSatBar: TTrackBar;
    FColorSatVal: TLabel;
    FColorVibLbl: TLabel;
    FColorVibBar: TTrackBar;
    FColorVibVal: TLabel;
    FColorTmpLbl: TLabel;
    FColorTmpBar: TTrackBar;
    FColorTmpVal: TLabel;

    FGrainSwitch: TToggleSwitch;
    FGrainIntBar: TTrackBar;
    FGrainIntVal: TLabel;
    FGrainSizeBar: TTrackBar;
    FGrainSizeVal: TLabel;
    FGrainColoredSwitch: TToggleSwitch;

    FVignetteSwitch: TToggleSwitch;
    FVignetteStrBar: TTrackBar;
    FVignetteStrVal: TLabel;
    FVignetteRadBar: TTrackBar;
    FVignetteRadVal: TLabel;
    FVignetteSoftBar: TTrackBar;
    FVignetteSoftVal: TLabel;

    FLutSwitch: TToggleSwitch;
    FLutFileEdit: TEdit;
    FLutBrowseBtn: TBitBtn;
    FLutClearBtn: TBitBtn;

    FDepthSwitch: TToggleSwitch;
    FDepthFlipSwitch: TToggleSwitch;
    FDepthRevSwitch: TToggleSwitch;
    FDepthLogSwitch: TToggleSwitch;
    FDepthMultEdit: TFloatSpinEdit;
    FDepthFarEdit: TFloatSpinEdit;

    // Sub-tab 2: ReShade FX
    FReshadeTopPanel: TPanel;
    FPathsExpanded: Boolean;
    FPathsToggleBtn: TBitBtn;
    FPathsHintLbl: TLabel;
    FPathsDrawerPanel: TPanel;
    FIncPathLbl: TLabel;
    FIncPathEdit: TEdit;
    FTexPathLbl: TLabel;
    FTexPathEdit: TEdit;
    FReshadeDefinesLbl: TLabel;
    FReshadeDefinesEdit: TEdit;
    FFxLeftHeaderLbl: TLabel;
    FFxFilterEdit: TEdit;
    FAddPresetBtn: TBitBtn;
    FFxListScroll: TScrollBox;
    FFxRightHeaderLbl: TLabel;
    FFxResetBtn: TBitBtn;
    FShaderUniformsBox: TScrollBox;
    FTechniqueCombo: TComboBox;
    FUniformPreviewLbl: TLabel;

    // Sub-tab 3: Hotkeys, OSD & Bypass
    FHotkeysScroll: TScrollBox;
    FHotkeysCard: TPanel;
    FOsdCard: TPanel;
    FBypassCard: TPanel;
    FToggleKeyBtn: TBitBtn;
    FToggleKeyVal: string;
    FToggleModeCombo: TComboBox;
    FEnableOnLaunchSwitch: TToggleSwitch;
    FReloadOnChangeSwitch: TToggleSwitch;
    FRemoteControlSwitch: TToggleSwitch;
    FShaderCacheSwitch: TToggleSwitch;
    FReloadKeyBtn: TBitBtn;
    FReloadKeyVal: string;
    FSplitKeyBtn: TBitBtn;
    FSplitKeyVal: string;
    FSplitPosBar: TTrackBar;
    FSplitPosVal: TLabel;
    FSplitOnLaunchSwitch: TToggleSwitch;
    FScreenshotKeyBtn: TBitBtn;
    FScreenshotKeyVal: string;
    FScreenshotDirEdit: TEdit;
    FScreenshotDirBtn: TBitBtn;
    FScreenshotOrigSwitch: TToggleSwitch;
    FPresetKeyEdit: TEdit;
    FDefaultPresetEdit: TEdit;

    FOsdSwitch: TToggleSwitch;
    FOsdOnLaunchSwitch: TToggleSwitch;
    FOsdTimingsSwitch: TToggleSwitch;
    FTimingsKeyBtn: TBitBtn;
    FTimingsKeyVal: string;
    FOsdPosCombo: TComboBox;
    FOsdDurationEdit: TFloatSpinEdit;
    FOsdScaleSpin: TSpinEdit;

    FBypassSwitch: TToggleSwitch;
    FBypassAppsEdit: TEdit;

    // Tracked bounds state
    FLastCardW: Integer;
    FLastBuiltinsW: Integer;
    FLastUniformPaneW: Integer;

    procedure CardPaint(Sender: TObject);
    procedure BuiltinRowPaint(Sender: TObject);
    procedure SyncRowExpandedState(AIdx: Integer);
    procedure SyncAllRowsExpandedState;
    function MkCard(AParent: TWinControl; const ATitle: string; AHeight: Integer): TPanel;
    function MkLbl(AParent: TWinControl; const ACaption: string; X, Y: Integer; AMuted: Boolean = False; ABold: Boolean = False): TLabel;
    function MkAccentVal(AParent: TWinControl; const ACaption: string; X, Y, W: Integer): TLabel;
    function MkEdit(AParent: TWinControl; X, Y, W: Integer; const AText: string = ''): TEdit;
    function MkBtn(AParent: TWinControl; const ACaption: string; X, Y, W, H: Integer): TBitBtn;
    procedure SyncHotkeyButton(ABtn: TBitBtn; const AVal: string);
    function MkSwitch(AParent: TWinControl; X, Y: Integer; AChecked: Boolean; ATag: PtrInt = 0): TToggleSwitch;
    function MkSlider(AParent: TWinControl; X, Y, W, AMin, AMax, APos: Integer; ATag: PtrInt = 0): TTrackBar;
    function MkFloatSpin(AParent: TWinControl; X, Y, W: Integer; AMin, AMax, AInc, AVal: Double; ADec: Integer = 2): TFloatSpinEdit;
    function MkIntSpin(AParent: TWinControl; X, Y, W: Integer; AMin, AMax, AVal: Integer): TSpinEdit;

    function GetEffectiveCfgFile: string;
    function GetShadersRootDir: string;
    function GetCachedFxUniforms(const ARelPath: string): TVkPostFxUniformArray;
    procedure ClearFxUniformCache;
    function IsBuiltinEffectOn(const AName: string): Boolean;
    procedure SetBuiltinEffectSwitch(const AName: string; AOn: Boolean);
    function IsFxShaderOn(const ABaseName: string): Boolean;
    procedure SetFxShaderByBaseName(const ABaseName: string; AOn: Boolean);
    procedure AddToPipeline(const AName: string);
    procedure RemoveFromPipeline(const AName: string);
    procedure MovePipelineEffect(AFromIdx, AToIdx: Integer);
    procedure DisablePipelineEffect(const AEff: string);
    procedure RebuildPipelineChips;
    procedure UpdateReshadeTabBadge;

    procedure BuildBuiltinsTab;
    procedure BuildReshadeTab;
    procedure BuildHotkeysTab;
    procedure BuildPipelineCard;
    procedure ReflowBuiltins(AAvailW: Integer = 0);
    procedure ReflowReshade(AW, AH: Integer);
    procedure ReflowUniformControls(APaneW: Integer);
    procedure ReflowHotkeys(AW: Integer);
    procedure PopulateAvailableShaders;
    procedure RebuildFxShaderList;
    procedure UpdateFxRowSelectionVisuals;
    procedure RebuildUniformControls;
    procedure UpdateBuiltinReadouts;
    procedure SyncPipelineFromToggles;
    procedure ThemeControlTree(AControl: TControl);

    // Events
    procedure OnAnyChange(Sender: TObject);
    procedure OnBuiltinSwitchChange(Sender: TObject);
    procedure OnDepthSwitchChange(Sender: TObject);
    procedure OnAdvToggleClick(Sender: TObject);
    procedure OnBrowseLutClick(Sender: TObject);
    procedure OnClearLutClick(Sender: TObject);
    procedure OnBrowseScreenshotDirClick(Sender: TObject);
    procedure OnPipeSyncClick(Sender: TObject);
    procedure PipelinePBPaint(Sender: TObject);
    procedure PipelinePBMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure PipelinePBMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure PipelinePBMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure PipelinePBMouseLeave(Sender: TObject);
    procedure PipelinePBMouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
    procedure PipelineSBScroll(Sender: TObject; ScrollCode: TScrollCode; var ScrollPos: Integer);
    procedure OnFxFilterChange(Sender: TObject);
    procedure OnPathsToggleClick(Sender: TObject);
    procedure OnAddPresetClick(Sender: TObject);
    procedure OnTechniqueComboChange(Sender: TObject);
    procedure OnFxSwitchChange(Sender: TObject);
    procedure OnFxRowClick(Sender: TObject);
    procedure OnFxResetClick(Sender: TObject);
    procedure OnDynamicUniformChange(Sender: TObject);
    procedure OnSubTabChange(Sender: TObject);
  public
    constructor Create(AOwnerForm: TForm; AParentPanel: TPanel);
    destructor Destroy; override;

    procedure BuildCards;
    procedure SetVisible(AVisible: Boolean);
    function ReflowLayout(AMargin, ACardW, ATopY: Integer; AAvailableH: Integer = 0): Integer;
    procedure LoadConfig;
    procedure SaveConfig;
    procedure UpdateTheme;
    procedure ApplyCapturedKey(ATag: PtrInt; const AKeyStr: string);

    property OnGetCfgPath: TVkPostGetCfgPathProc read FGetCfgPath write FGetCfgPath;
    property OnCaptureKeyClick: TNotifyEvent read FOnCaptureKeyClick write FOnCaptureKeyClick;
    property Version: string read FVersion write FVersion;
    property Channel: string read FChannel write FChannel;
    property ActiveGameName: string read FActiveGameName write FActiveGameName;

    property SubTabs: TPageControl read FSubTabs;
    property BuiltinsSheet: TTabSheet read FBuiltinsSheet;
    property ReshadeSheet: TTabSheet read FReshadeSheet;
    property HotkeysSheet: TTabSheet read FHotkeysSheet;
    property PipelineCard: TPanel read FPipelineCard;
    property ShaderUniformsBox: TScrollBox read FShaderUniformsBox;
    property HotkeysCard: TPanel read FHotkeysCard;
    property OsdCard: TPanel read FOsdCard;
    property BypassCard: TPanel read FBypassCard;
    property ToggleKeyBtn: TBitBtn read FToggleKeyBtn;
    property ReloadKeyBtn: TBitBtn read FReloadKeyBtn;
    property SplitKeyBtn: TBitBtn read FSplitKeyBtn;
    property ScreenshotKeyBtn: TBitBtn read FScreenshotKeyBtn;
  end;

implementation

uses
  {$IFDEF LCLqt6}
  qt6,
  qtobjects,
  {$ELSE}
  qt5,
  {$ENDIF}
  qtwidgets;

const
  CARD_PAD = 12;
  ROW_GAP = 6;
  PIPELINE_H = 80;

function ThemeCardBg: TColor;
begin
  if CurrentTheme = tmLight then Result := LightBackgroundColor else Result := DARK_CARD_BG;
end;

function ThemeDrawerBg: TColor;
begin
  if CurrentTheme = tmLight then Result := RGBToColor(245, 246, 250) else Result := RGBToColor(21, 25, 39);
end;

function ThemeBorderClr: TColor;
begin
  if CurrentTheme = tmLight then Result := LightBorderColor else Result := DARK_CARD_BORDER;
end;

function ThemeInputBorderClr: TColor;
begin
  if CurrentTheme = tmLight then Result := RGBToColor(190, 196, 210) else Result := DARK_INPUT_BORDER;
end;

function ThemeTabBg: TColor;
begin
  if CurrentTheme = tmLight then Result := $00F0F0F0 else Result := DARK_TAB_BG;
end;

function ThemeTextPrimary: TColor;
begin
  if CurrentTheme = tmLight then Result := LightTextColor else Result := CLR_TEXT_PRIMARY;
end;

function ThemeTextMuted: TColor;
begin
  if CurrentTheme = tmLight then Result := clGray else Result := CLR_TEXT_MUTED;
end;

function ThemeAccent: TColor;
begin
  if CurrentTheme = tmLight then Result := RGBToColor(2, 132, 199) else Result := CLR_TEXT_ACCENT;
end;

constructor TVkPostTabHelper.Create(AOwnerForm: TForm; AParentPanel: TPanel);
begin
  inherited Create;
  FOwnerForm := AOwnerForm;
  FParentPanel := AParentPanel;
  FLoading := False;
  FRebuildingUniforms := False;
  FVersion := '';
  FChannel := '';
  FActiveGameName := '';
  FLastCardW := 760;
  FLastBuiltinsW := 740;
  FLastUniformPaneW := 340;
  FDragIdx := -1;
  FDragStartX := 0;
  FDragCurrentX := 0;
  FHoverChipIdx := -1;
  FHoverBtn := vphNone;
  FPipelineScrollPos := 0;
  FPresetsRaw := TStringList.Create;
  FPipelineEffects := TStringList.Create;
  FEnabledFxRelPaths := TStringList.Create;
  FCustomFxDefinitions := TStringList.Create;
  FSelectedFxTechniques := TStringList.Create;
  FSelectedFxTechniques.NameValueSeparator := '=';
  FAllFxRelPaths := TStringList.Create;
  FUniformOverrides := TStringList.Create;
  FUniformOverrides.NameValueSeparator := '=';
  FFxUniformCachePaths := TStringList.Create;
  FSelectedFxRelPath := '';
  FSubTabAnimator := TTabEntranceAnimator.Create;
end;

destructor TVkPostTabHelper.Destroy;
begin
  FreeAndNil(FSubTabAnimator);
  FFxUniformCachePaths.Free;
  FPresetsRaw.Free;
  FPipelineEffects.Free;
  FEnabledFxRelPaths.Free;
  FCustomFxDefinitions.Free;
  FSelectedFxTechniques.Free;
  FAllFxRelPaths.Free;
  FUniformOverrides.Free;
  inherited Destroy;
end;

procedure TVkPostTabHelper.CardPaint(Sender: TObject);
var
  P: TPanel;
begin
  if not (Sender is TPanel) then Exit;
  P := TPanel(Sender);
  P.Canvas.Brush.Color := P.Color;
  P.Canvas.Pen.Color := ThemeBorderClr;
  P.Canvas.Pen.Width := 1;
  P.Canvas.RoundRect(0, 0, P.Width, P.Height, 8, 8);
end;

procedure TVkPostTabHelper.BuiltinRowPaint(Sender: TObject);
var
  P: TPanel;
  Idx: Integer;
  CatColor: TColor;
begin
  if not (Sender is TPanel) then Exit;
  CardPaint(Sender);
  P := TPanel(Sender);
  Idx := P.Tag;
  if (Idx < 0) or (Idx > High(FBuiltinRows)) then Exit;
  if not (Assigned(FBuiltinRows[Idx].Toggle) and FBuiltinRows[Idx].Toggle.Checked) then Exit;
  case FBuiltinRows[Idx].Category of
    0: CatColor := RGBToColor(6, 182, 212);   // Sharpening (cyan)
    1: CatColor := RGBToColor(16, 185, 129);  // Anti-Aliasing (emerald)
    2: CatColor := RGBToColor(245, 158, 11);  // Color & Tone (amber)
    3: CatColor := RGBToColor(168, 85, 247);  // Film & Engine (violet)
  else
    CatColor := RGBToColor(6, 182, 212);
  end;
  P.Canvas.Brush.Color := CatColor;
  P.Canvas.Pen.Style := psClear;
  P.Canvas.FillRect(1, 5, 4, P.Height - 5);
  P.Canvas.Pen.Style := psSolid;
end;

procedure TVkPostTabHelper.SyncRowExpandedState(AIdx: Integer);
var
  i: Integer;
  IsOn, KeepDesc: Boolean;
  P: TPanel;
  C: TControl;
begin
  if (AIdx < 0) or (AIdx > High(FBuiltinRows)) then Exit;
  P := FBuiltinRows[AIdx].Panel;
  if not Assigned(P) then Exit;
  IsOn := Assigned(FBuiltinRows[AIdx].Toggle) and FBuiltinRows[AIdx].Toggle.Checked;
  KeepDesc := (AIdx = 6) or (AIdx = 10);

  for i := 0 to P.ControlCount - 1 do
  begin
    C := P.Controls[i];
    if C = FBuiltinRows[AIdx].Toggle then
    begin
      C.Visible := True;
      C.Top := IfThen(IsOn, 12, 9);
    end
    else if C = FBuiltinRows[AIdx].TitleLbl then
    begin
      C.Visible := True;
      C.Top := IfThen(IsOn, 13, 10);
    end
    else if C = FBuiltinRows[AIdx].DescLbl then
    begin
      C.Visible := (not IsOn) or KeepDesc;
      C.Top := IfThen(IsOn, 13, 10);
    end
    else if C = FBuiltinRows[AIdx].AdvPanel then
    begin
      // Visibility controlled by ReflowBuiltins using IsOn and AdvExpanded
    end
    else if C = FBuiltinRows[AIdx].AdvBtn then
      C.Visible := IsOn and (AIdx <> 10)
    else
      C.Visible := IsOn;
  end;

  if AIdx = 6 then
  begin
    if not IsOn then
      FBuiltinRows[6].AdvExpanded := False;
    if Assigned(FBuiltinRows[6].AdvBtn) then
      FBuiltinRows[6].AdvBtn.Caption := IfThen(FBuiltinRows[6].AdvExpanded, 'Hide sliders ▴', 'Show sliders ▾');
  end
  else if AIdx = 10 then
    FBuiltinRows[10].AdvExpanded := IsOn;

  P.Invalidate;
end;

procedure TVkPostTabHelper.SyncAllRowsExpandedState;
var
  i: Integer;
begin
  for i := 0 to High(FBuiltinRows) do
    SyncRowExpandedState(i);
end;

function TVkPostTabHelper.MkCard(AParent: TWinControl; const ATitle: string; AHeight: Integer): TPanel;
var
  TitleLbl: TLabel;
begin
  Result := TPanel.Create(AParent);
  Result.Parent := AParent;
  Result.Height := AHeight;
  Result.BevelOuter := bvNone;
  Result.Color := ThemeCardBg;
  Result.Caption := '';
  Result.OnPaint := @CardPaint;
  TitleLbl := TLabel.Create(Result);
  TitleLbl.Parent := Result;
  TitleLbl.ShowAccelChar := False;
  StyleMainCard(Result, TitleLbl, ATitle);
end;

function TVkPostTabHelper.MkLbl(AParent: TWinControl; const ACaption: string; X, Y: Integer; AMuted, ABold: Boolean): TLabel;
begin
  Result := TLabel.Create(AParent);
  Result.Parent := AParent;
  Result.Caption := ACaption;
  Result.ShowAccelChar := False;
  Result.Left := X;
  Result.Top := Y;
  Result.AutoSize := True;
  Result.Transparent := True;
  Result.Font.Name := UI_FONT_FAMILY;
  Result.Font.Size := FONT_SZ_CONTROL;
  if ABold then Result.Font.Style := [fsBold];
  if AMuted then Result.Font.Color := ThemeTextMuted
  else Result.Font.Color := ThemeTextPrimary;
end;

function TVkPostTabHelper.MkAccentVal(AParent: TWinControl; const ACaption: string; X, Y, W: Integer): TLabel;
begin
  Result := TLabel.Create(AParent);
  Result.Parent := AParent;
  Result.Caption := ACaption;
  Result.ShowAccelChar := False;
  Result.AutoSize := False;
  Result.Alignment := taRightJustify;
  Result.SetBounds(X, Y, W, 18);
  Result.Transparent := True;
  Result.Font.Name := 'Monospace';
  Result.Font.Size := FONT_SZ_CONTROL;
  Result.Font.Style := [fsBold];
  Result.Font.Color := ThemeAccent;
end;

function TVkPostTabHelper.MkEdit(AParent: TWinControl; X, Y, W: Integer; const AText: string): TEdit;
begin
  Result := TEdit.Create(AParent);
  Result.Parent := AParent;
  Result.SetBounds(X, Y, W, LAYOUT_ROW_HEIGHT);
  Result.Text := AText;
  StyleInputControl(Result);
  Result.OnChange := @OnAnyChange;
end;

function TVkPostTabHelper.MkBtn(AParent: TWinControl; const ACaption: string; X, Y, W, H: Integer): TBitBtn;
begin
  Result := TBitBtn.Create(AParent);
  Result.Parent := AParent;
  Result.Caption := ACaption;
  Result.SetBounds(X, Y, W, H);
  Result.Cursor := crHandPoint;
  StyleActionButton(Result);
end;

procedure TVkPostTabHelper.SyncHotkeyButton(ABtn: TBitBtn; const AVal: string);
var
  S: string;
begin
  if not Assigned(ABtn) then Exit;
  S := Trim(AVal);
  if S = '' then
    ABtn.Caption := '⌨ None'
  else
    ABtn.Caption := '⌨ ' + S;
end;

procedure TVkPostTabHelper.ApplyCapturedKey(ATag: PtrInt; const AKeyStr: string);
var
  CleanVal: string;
begin
  CleanVal := Trim(AKeyStr);
  case ATag of
    8:
      begin
        FToggleKeyVal := CleanVal;
        SyncHotkeyButton(FToggleKeyBtn, FToggleKeyVal);
      end;
    9:
      begin
        FReloadKeyVal := CleanVal;
        SyncHotkeyButton(FReloadKeyBtn, FReloadKeyVal);
      end;
    10:
      begin
        FSplitKeyVal := CleanVal;
        SyncHotkeyButton(FSplitKeyBtn, FSplitKeyVal);
      end;
    11:
      begin
        FScreenshotKeyVal := CleanVal;
        SyncHotkeyButton(FScreenshotKeyBtn, FScreenshotKeyVal);
      end;
    12:
      begin
        FTimingsKeyVal := CleanVal;
        SyncHotkeyButton(FTimingsKeyBtn, FTimingsKeyVal);
      end;
  else
    Exit;
  end;
  if not FLoading then
    SaveConfig;
end;

function TVkPostTabHelper.MkSwitch(AParent: TWinControl; X, Y: Integer; AChecked: Boolean; ATag: PtrInt): TToggleSwitch;
begin
  Result := TToggleSwitch.Create(AParent);
  Result.Parent := AParent;
  Result.Size := tssCompact;
  Result.Caption := '';
  Result.SetBounds(X, Y, 32, 20);
  Result.Checked := AChecked;
  Result.Tag := ATag;
  Result.Cursor := crHandPoint;
end;

function TVkPostTabHelper.MkSlider(AParent: TWinControl; X, Y, W, AMin, AMax, APos: Integer; ATag: PtrInt): TTrackBar;
begin
  Result := TTrackBar.Create(AParent);
  Result.Parent := AParent;
  Result.SetBounds(X, Y, W, 24);
  Result.Min := AMin;
  Result.Max := AMax;
  Result.Position := APos;
  Result.TickStyle := tsNone;
  Result.ShowSelRange := False;
  Result.Tag := ATag;
  Result.OnChange := @OnAnyChange;
end;

function TVkPostTabHelper.MkFloatSpin(AParent: TWinControl; X, Y, W: Integer; AMin, AMax, AInc, AVal: Double; ADec: Integer): TFloatSpinEdit;
begin
  Result := TFloatSpinEdit.Create(AParent);
  Result.Parent := AParent;
  Result.SetBounds(X, Y, W, LAYOUT_ROW_HEIGHT);
  Result.MinValue := AMin;
  Result.MaxValue := AMax;
  Result.Increment := AInc;
  Result.DecimalPlaces := ADec;
  Result.Value := AVal;
  StyleInputControl(Result);
  Result.OnChange := @OnAnyChange;
end;

function TVkPostTabHelper.MkIntSpin(AParent: TWinControl; X, Y, W: Integer; AMin, AMax, AVal: Integer): TSpinEdit;
begin
  Result := TSpinEdit.Create(AParent);
  Result.Parent := AParent;
  Result.SetBounds(X, Y, W, LAYOUT_ROW_HEIGHT);
  Result.MinValue := AMin;
  Result.MaxValue := AMax;
  Result.Value := AVal;
  StyleInputControl(Result);
  Result.OnChange := @OnAnyChange;
end;

procedure TVkPostTabHelper.BuildCards;
begin
  FSubTabs := TPageControl.Create(FParentPanel);
  FSubTabs.Parent := FParentPanel;
  FSubTabs.Visible := False;
  FSubTabs.OnChange := @OnSubTabChange;

  FBuiltinsSheet := TTabSheet.Create(FSubTabs);
  FBuiltinsSheet.PageControl := FSubTabs;
  FBuiltinsSheet.Caption := 'Built-in Effects';

  FReshadeSheet := TTabSheet.Create(FSubTabs);
  FReshadeSheet.PageControl := FSubTabs;
  FReshadeSheet.Caption := 'ReShade FX';

  FHotkeysSheet := TTabSheet.Create(FSubTabs);
  FHotkeysSheet.PageControl := FSubTabs;
  FHotkeysSheet.Caption := 'Hotkeys, OSD && Bypass';

  ApplyTabBarStyleSheet(FSubTabs, CurrentTheme = tmDark);

  BuildBuiltinsTab;
  BuildReshadeTab;
  BuildHotkeysTab;
  BuildPipelineCard;

  PopulateAvailableShaders;
  UpdateTheme;
  UpdateBuiltinReadouts;
end;

procedure TVkPostTabHelper.BuildBuiltinsTab;
var
  i: Integer;

  function InitRow(AIdx, ACat, ABaseH, AAdvH: Integer; const ATitle, ADesc: string): TPanel;
  begin
    Result := TPanel.Create(FBuiltinsScroll);
    Result.Parent := FBuiltinsScroll;
    Result.BevelOuter := bvNone;
    Result.Color := ThemeDrawerBg;
    Result.Caption := '';
    Result.Tag := AIdx;
    Result.OnPaint := @BuiltinRowPaint;
    FBuiltinRows[AIdx].Panel := Result;
    FBuiltinRows[AIdx].Category := ACat;
    FBuiltinRows[AIdx].BaseH := ABaseH;
    FBuiltinRows[AIdx].AdvH := AAdvH;
    FBuiltinRows[AIdx].AdvExpanded := False;
    FBuiltinRows[AIdx].AdvPanel := nil;
    FBuiltinRows[AIdx].AdvBtn := nil;
    FBuiltinRows[AIdx].TitleLbl := MkLbl(Result, ATitle, 58, 13, False, True);
    FBuiltinRows[AIdx].DescLbl := MkLbl(Result, '— ' + ADesc, 166, 13, True);
    if AAdvH > 0 then
    begin
      FBuiltinRows[AIdx].AdvPanel := TPanel.Create(Result);
      FBuiltinRows[AIdx].AdvPanel.Parent := Result;
      FBuiltinRows[AIdx].AdvPanel.BevelOuter := bvNone;
      FBuiltinRows[AIdx].AdvPanel.Color := ThemeDrawerBg;
      FBuiltinRows[AIdx].AdvPanel.Visible := False;
      FBuiltinRows[AIdx].AdvBtn := MkBtn(Result, 'Advanced ▾', 600, 9, 116, 26);
      FBuiltinRows[AIdx].AdvBtn.Tag := AIdx;
      FBuiltinRows[AIdx].AdvBtn.OnClick := @OnAdvToggleClick;
    end;
  end;

const
  CAT_NAMES: array[0..3] of string = ('SHARPENING', 'ANTI-ALIASING', 'COLOR && TONE', 'FILM && ENGINE');
var
  R, Adv: TPanel;
begin
  FBuiltinsScroll := TScrollBox.Create(FBuiltinsSheet);
  FBuiltinsScroll.Parent := FBuiltinsSheet;
  FBuiltinsScroll.Align := alClient;
  FBuiltinsScroll.BorderStyle := bsNone;
  FBuiltinsScroll.Color := ThemeCardBg;
  ApplyModernScrollBarStylesheet(FBuiltinsScroll);

  for i := 0 to 3 do
  begin
    FCategoryHeaders[i] := MkLbl(FBuiltinsScroll, CAT_NAMES[i], 12, 8, True, True);
    FCategoryHeaders[i].Font.Size := 8;
    FCategoryHeaders[i].ShowAccelChar := False;
    FCategoryHeaders[i].Caption := StringReplace(CAT_NAMES[i], '&&', '&', [rfReplaceAll]);
  end;

  for i := 0 to 10 do
    FillChar(FBuiltinRows[i], SizeOf(TBuiltinRow), 0);

  // 0: CAS
  R := InitRow(0, 0, 44, 44, 'CAS', 'AMD Contrast Adaptive Sharpening');
  FCasSwitch := MkSwitch(R, 12, 12, True, 0);
  FCasSwitch.OnChange := @OnBuiltinSwitchChange;
  FBuiltinRows[0].Toggle := FCasSwitch;
  MkLbl(R, 'Sharpness', 142, 13, True);
  FCasSharpBar := MkSlider(R, 212, 10, 220, -100, 300, 50);
  FCasSharpVal := MkAccentVal(R, '0.50', 440, 13, 46);
  Adv := FBuiltinRows[0].AdvPanel;
  MkLbl(Adv, 'Anti-Halo', 14, 12, True);
  FCasHaloBar := MkSlider(Adv, 80, 9, 130, 0, 100, 0);
  FCasHaloVal := MkAccentVal(Adv, '0.00', 216, 12, 42);
  MkLbl(Adv, 'Denoise', 278, 12, True);
  FCasDenBar := MkSlider(Adv, 334, 9, 130, 0, 100, 0);
  FCasDenVal := MkAccentVal(Adv, '0.00', 470, 12, 42);
  FCasLumaSwitch := MkSwitch(Adv, 534, 11, False);
  FCasLumaSwitch.OnChange := @OnAnyChange;
  MkLbl(Adv, 'Luma Only', 580, 12, True);

  // 1: RCAS (AMD FSR 1 sharpening)
  R := InitRow(1, 0, 44, 44, 'RCAS', 'AMD FSR 1 adaptive sharpening (no upscaling)');
  FRcasSwitch := MkSwitch(R, 12, 12, False, 1);
  FRcasSwitch.OnChange := @OnBuiltinSwitchChange;
  FBuiltinRows[1].Toggle := FRcasSwitch;
  MkLbl(R, 'Sharpness', 142, 13, True);
  FRcasSharpBar := MkSlider(R, 212, 10, 220, 0, 100, 80);
  FRcasSharpVal := MkAccentVal(R, '0.80', 440, 13, 46);
  Adv := FBuiltinRows[1].AdvPanel;
  FRcasDenoiseSwitch := MkSwitch(Adv, 14, 11, False);
  FRcasDenoiseSwitch.OnChange := @OnAnyChange;
  MkLbl(Adv, 'Denoise (less sharpening on noise / film grain)', 58, 12, True);

  // 2: DLS
  R := InitRow(2, 0, 44, 0, 'DLS', 'Denoised luma sharpening');
  FDlsSwitch := MkSwitch(R, 12, 12, False, 2);
  FDlsSwitch.OnChange := @OnBuiltinSwitchChange;
  FBuiltinRows[2].Toggle := FDlsSwitch;
  MkLbl(R, 'Sharpness', 142, 13, True);
  FDlsSharpBar := MkSlider(R, 212, 10, 170, 0, 100, 50);
  FDlsSharpVal := MkAccentVal(R, '0.50', 388, 13, 42);
  FDlsDenLbl := MkLbl(R, 'Denoise', 448, 13, True);
  FDlsDenBar := MkSlider(R, 504, 10, 150, 0, 100, 20);
  FDlsDenVal := MkAccentVal(R, '0.20', 660, 13, 42);

  // 3: FXAA
  R := InitRow(3, 1, 44, 44, 'FXAA', 'Fast approximate anti-aliasing');
  FFxaaSwitch := MkSwitch(R, 12, 12, False, 3);
  FFxaaSwitch.OnChange := @OnBuiltinSwitchChange;
  FBuiltinRows[3].Toggle := FFxaaSwitch;
  MkLbl(R, 'Subpix', 142, 13, True);
  FFxaaSubpixBar := MkSlider(R, 212, 10, 220, 0, 100, 75);
  FFxaaSubpixVal := MkAccentVal(R, '0.75', 440, 13, 46);
  Adv := FBuiltinRows[3].AdvPanel;
  MkLbl(Adv, 'Edge Threshold', 14, 12, True);
  FFxaaEdgeEdit := MkFloatSpin(Adv, 114, 9, 92, 0.0, 1.0, 0.01, 0.063, 3);
  MkLbl(Adv, 'Edge Min', 236, 12, True);
  FFxaaEdgeMinEdit := MkFloatSpin(Adv, 302, 9, 96, 0.0, 0.5, 0.005, 0.0, 4);

  // 4: SMAA
  R := InitRow(4, 1, 44, 48, 'SMAA', 'Morphological subpixel anti-aliasing');
  FSmaaSwitch := MkSwitch(R, 12, 12, False, 4);
  FSmaaSwitch.OnChange := @OnBuiltinSwitchChange;
  FBuiltinRows[4].Toggle := FSmaaSwitch;
  MkLbl(R, 'Edge', 142, 13, True);
  FSmaaEdgeCombo := TComboBox.Create(R);
  FSmaaEdgeCombo.Parent := R;
  FSmaaEdgeCombo.Style := csDropDownList;
  FSmaaEdgeCombo.Items.Add('luma');
  FSmaaEdgeCombo.Items.Add('color');
  FSmaaEdgeCombo.Items.Add('depth');
  FSmaaEdgeCombo.ItemIndex := 1;
  FSmaaEdgeCombo.SetBounds(180, 9, 115, LAYOUT_COMBO_HEIGHT);
  StyleInputControl(FSmaaEdgeCombo);
  FSmaaEdgeCombo.OnChange := @OnAnyChange;
  MkLbl(R, 'Threshold', 312, 13, True);
  FSmaaThreshBar := MkSlider(R, 378, 10, 140, 0, 50, 1);
  FSmaaThreshVal := MkAccentVal(R, '0.01', 524, 13, 42);
  Adv := FBuiltinRows[4].AdvPanel;
  MkLbl(Adv, 'Depth Thresh', 14, 12, True);
  FSmaaDepthThreshEdit := MkFloatSpin(Adv, 102, 9, 86, 0.0, 0.1, 0.005, 0.01, 3);
  MkLbl(Adv, 'Max Steps', 206, 12, True);
  FSmaaStepsSpin := MkIntSpin(Adv, 276, 9, 72, 0, 112, 112);
  MkLbl(Adv, 'Diag Steps', 366, 12, True);
  FSmaaDiagSpin := MkIntSpin(Adv, 440, 9, 68, 0, 20, 20);
  MkLbl(Adv, 'Corner Round', 526, 12, True);
  FSmaaCornerSpin := MkIntSpin(Adv, 616, 9, 70, 0, 100, 25);

  // 5: Deband (Iterations moved into AdvPanel to avoid colliding with Advanced button)
  R := InitRow(5, 2, 44, 76, 'Deband', 'Removes color banding in gradients & skies');
  FDebandSwitch := MkSwitch(R, 12, 12, False, 5);
  FDebandSwitch.OnChange := @OnBuiltinSwitchChange;
  FBuiltinRows[5].Toggle := FDebandSwitch;
  MkLbl(R, 'Range', 142, 13, True);
  FDebandRangeBar := MkSlider(R, 212, 10, 220, 1, 64, 16);
  FDebandRangeVal := MkAccentVal(R, '16.0', 440, 13, 46);
  Adv := FBuiltinRows[5].AdvPanel;
  MkLbl(Adv, 'Avg Diff', 14, 12, True);
  FDebandAvgEdit := MkFloatSpin(Adv, 72, 9, 84, 0.0, 64.0, 0.2, 3.4, 1);
  MkLbl(Adv, 'Max Diff', 180, 12, True);
  FDebandMaxEdit := MkFloatSpin(Adv, 240, 9, 84, 0.0, 64.0, 0.2, 6.8, 1);
  MkLbl(Adv, 'Mid Diff', 348, 12, True);
  FDebandMidEdit := MkFloatSpin(Adv, 406, 9, 84, 0.0, 64.0, 0.2, 3.3, 1);
  FDebandIterLbl := MkLbl(Adv, 'Iterations', 14, 44, True);
  FDebandIterSpin := MkIntSpin(Adv, 84, 41, 76, 1, 16, 4);

  // 6: Color Grading (collapsed when OFF, auto-expands 2x3 slider grid when ON)
  R := InitRow(6, 2, 44, 80, 'Color Grading', 'Brightness, contrast, gamma, saturation, vibrance & temp');
  FColorSwitch := MkSwitch(R, 12, 12, False, 6);
  FColorSwitch.OnChange := @OnBuiltinSwitchChange;
  FBuiltinRows[6].Toggle := FColorSwitch;
  FBuiltinRows[6].AdvExpanded := False;
  FBuiltinRows[6].AdvBtn.Caption := 'Show sliders ▾';
  Adv := FBuiltinRows[6].AdvPanel;
  Adv.Visible := False;
  // Row 1
  FColorBriLbl := MkLbl(Adv, 'Brightness', 14, 12, True);
  FColorBriBar := MkSlider(Adv, 100, 9, 100, -100, 100, 0);
  FColorBriVal := MkAccentVal(Adv, '0.00', 204, 12, 40);
  FColorConLbl := MkLbl(Adv, 'Contrast', 258, 12, True);
  FColorConBar := MkSlider(Adv, 344, 9, 100, 0, 200, 100);
  FColorConVal := MkAccentVal(Adv, '1.00', 448, 12, 40);
  FColorGamLbl := MkLbl(Adv, 'Gamma', 502, 12, True);
  FColorGamBar := MkSlider(Adv, 588, 9, 100, 10, 400, 100);
  FColorGamVal := MkAccentVal(Adv, '1.00', 692, 12, 40);
  // Row 2
  FColorSatLbl := MkLbl(Adv, 'Saturation', 14, 46, True);
  FColorSatBar := MkSlider(Adv, 100, 43, 100, 0, 200, 100);
  FColorSatVal := MkAccentVal(Adv, '1.00', 204, 46, 40);
  FColorVibLbl := MkLbl(Adv, 'Vibrance', 258, 46, True);
  FColorVibBar := MkSlider(Adv, 344, 43, 100, -100, 100, 0);
  FColorVibVal := MkAccentVal(Adv, '0.00', 448, 46, 40);
  FColorTmpLbl := MkLbl(Adv, 'Temperature', 502, 46, True);
  FColorTmpBar := MkSlider(Adv, 588, 43, 100, -100, 100, 0);
  FColorTmpVal := MkAccentVal(Adv, '0.00', 692, 46, 40);

  // 7: Film Grain
  R := InitRow(7, 3, 44, 44, 'Film Grain', 'Dynamic per-frame film grain');
  FGrainSwitch := MkSwitch(R, 12, 12, False, 7);
  FGrainSwitch.OnChange := @OnBuiltinSwitchChange;
  FBuiltinRows[7].Toggle := FGrainSwitch;
  MkLbl(R, 'Intensity', 142, 13, True);
  FGrainIntBar := MkSlider(R, 212, 10, 220, 0, 100, 25);
  FGrainIntVal := MkAccentVal(R, '0.25', 440, 13, 46);
  Adv := FBuiltinRows[7].AdvPanel;
  MkLbl(Adv, 'Size (px)', 14, 12, True);
  FGrainSizeBar := MkSlider(Adv, 76, 9, 180, 10, 40, 15);
  FGrainSizeVal := MkAccentVal(Adv, '1.50', 262, 12, 46);
  FGrainColoredSwitch := MkSwitch(Adv, 330, 11, False);
  FGrainColoredSwitch.OnChange := @OnAnyChange;
  MkLbl(Adv, 'Colored grain', 376, 12, True);

  // 8: Vignette
  R := InitRow(8, 3, 44, 44, 'Vignette', 'Aspect-ratio aware darkened corners');
  FVignetteSwitch := MkSwitch(R, 12, 12, False, 8);
  FVignetteSwitch.OnChange := @OnBuiltinSwitchChange;
  FBuiltinRows[8].Toggle := FVignetteSwitch;
  MkLbl(R, 'Strength', 142, 13, True);
  FVignetteStrBar := MkSlider(R, 212, 10, 220, 0, 100, 40);
  FVignetteStrVal := MkAccentVal(R, '0.40', 440, 13, 46);
  Adv := FBuiltinRows[8].AdvPanel;
  MkLbl(Adv, 'Radius', 14, 12, True);
  FVignetteRadBar := MkSlider(Adv, 64, 9, 160, 0, 100, 60);
  FVignetteRadVal := MkAccentVal(Adv, '0.60', 230, 12, 46);
  MkLbl(Adv, 'Softness', 298, 12, True);
  FVignetteSoftBar := MkSlider(Adv, 360, 9, 160, 1, 200, 60);
  FVignetteSoftVal := MkAccentVal(Adv, '0.60', 526, 12, 46);

  // 9: LUT
  R := InitRow(9, 2, 44, 0, 'Color LUT', '3D .cube or .png color lookup table');
  FLutSwitch := MkSwitch(R, 12, 12, False, 9);
  FLutSwitch.OnChange := @OnBuiltinSwitchChange;
  FBuiltinRows[9].Toggle := FLutSwitch;
  FLutFileEdit := MkEdit(R, 142, 9, 390, '');
  FLutFileEdit.TextHint := '/path/to/look.cube or .png';
  FLutBrowseBtn := MkBtn(R, 'Browse...', 540, 9, 88, 26);
  FLutBrowseBtn.OnClick := @OnBrowseLutClick;
  FLutClearBtn := MkBtn(R, '✕', 634, 9, 30, 26);
  FLutClearBtn.OnClick := @OnClearLutClick;

  // 10: Depth Capture
  R := InitRow(10, 3, 44, 46, 'Depth Capture', 'Depth buffer for SMAA depth & ReShade (restart game)');
  FDepthSwitch := MkSwitch(R, 12, 12, False, 10);
  FDepthSwitch.OnChange := @OnDepthSwitchChange;
  FBuiltinRows[10].Toggle := FDepthSwitch;
  FBuiltinRows[10].AdvBtn.Visible := False;
  Adv := FBuiltinRows[10].AdvPanel;
  FDepthFlipSwitch := MkSwitch(Adv, 14, 12, False);
  FDepthFlipSwitch.OnChange := @OnAnyChange;
  MkLbl(Adv, 'Flip Y', 58, 13, True);
  FDepthRevSwitch := MkSwitch(Adv, 114, 12, False);
  FDepthRevSwitch.OnChange := @OnAnyChange;
  MkLbl(Adv, 'Reverse', 158, 13, True);
  FDepthLogSwitch := MkSwitch(Adv, 224, 12, False);
  FDepthLogSwitch.OnChange := @OnAnyChange;
  MkLbl(Adv, 'Logarithmic', 268, 13, True);
  MkLbl(Adv, 'Multiplier', 360, 13, True);
  FDepthMultEdit := MkFloatSpin(Adv, 424, 9, 82, 0.01, 100.0, 0.1, 1.0, 2);
  MkLbl(Adv, 'Far Plane', 524, 13, True);
  FDepthFarEdit := MkFloatSpin(Adv, 588, 9, 96, 1.0, 100000.0, 10.0, 1000.0, 1);

  SyncAllRowsExpandedState;
end;

procedure TVkPostTabHelper.BuildReshadeTab;
begin
  FPathsExpanded := False;

  FReshadeTopPanel := TPanel.Create(FReshadeSheet);
  FReshadeTopPanel.Parent := FReshadeSheet;
  FReshadeTopPanel.BevelOuter := bvNone;
  FReshadeTopPanel.Color := ThemeCardBg;
  FReshadeTopPanel.SetBounds(12, 4, 716, 30);

  FPathsToggleBtn := MkBtn(FReshadeTopPanel, 'Paths && Defines ▾', 0, 2, 146, 26);
  FPathsToggleBtn.OnClick := @OnPathsToggleClick;
  FPathsHintLbl := MkLbl(FReshadeTopPanel, 'Include, Texture & global reshadeDefines', 156, 7, True);

  FPathsDrawerPanel := TPanel.Create(FReshadeSheet);
  FPathsDrawerPanel.Parent := FReshadeSheet;
  FPathsDrawerPanel.BevelOuter := bvNone;
  FPathsDrawerPanel.Color := ThemeDrawerBg;
  FPathsDrawerPanel.OnPaint := @CardPaint;
  FPathsDrawerPanel.SetBounds(12, 38, 716, 104);
  FPathsDrawerPanel.Visible := False;

  FIncPathLbl := MkLbl(FPathsDrawerPanel, 'Include Path', 12, 11, True);
  FIncPathEdit := MkEdit(FPathsDrawerPanel, 104, 7, 600, '');
  FIncPathEdit.Hint := 'Colon-separated paths, ending in /** to include subfolders.';
  FIncPathEdit.ShowHint := True;

  FTexPathLbl := MkLbl(FPathsDrawerPanel, 'Texture Path', 12, 43, True);
  FTexPathEdit := MkEdit(FPathsDrawerPanel, 104, 39, 600, '');

  FReshadeDefinesLbl := MkLbl(FPathsDrawerPanel, 'Defines', 12, 75, True);
  FReshadeDefinesEdit := MkEdit(FPathsDrawerPanel, 104, 71, 600, '');
  FReshadeDefinesEdit.TextHint := 'RESHADE_DEPTH_INPUT_IS_REVERSED=0,...';
  FReshadeDefinesEdit.Hint := 'Global comma-separated preprocessor definitions for all ReShade shaders.';
  FReshadeDefinesEdit.ShowHint := True;

  // Left pane 2-line header + filter + add preset + toggle list
  FFxLeftHeaderLbl := MkLbl(FReshadeSheet, 'Available .fx Shaders', 12, 44, False, True);
  FFxLeftHeaderLbl.AutoSize := False;
  FAddPresetBtn := MkBtn(FReshadeSheet, '+ Preset (.ini)', 200, 40, 108, LAYOUT_ROW_HEIGHT);
  FAddPresetBtn.Hint := 'Add a ReShadePreset.ini file as a pipeline effect.';
  FAddPresetBtn.ShowHint := True;
  FAddPresetBtn.OnClick := @OnAddPresetClick;
  FFxFilterEdit := TEdit.Create(FReshadeSheet);
  FFxFilterEdit.Parent := FReshadeSheet;
  FFxFilterEdit.SetBounds(12, 70, 300, LAYOUT_ROW_HEIGHT);
  FFxFilterEdit.TextHint := 'Filter shaders...';
  StyleInputControl(FFxFilterEdit);
  FFxFilterEdit.OnChange := @OnFxFilterChange;

  FFxListScroll := TScrollBox.Create(FReshadeSheet);
  FFxListScroll.Parent := FReshadeSheet;
  FFxListScroll.BorderStyle := bsNone;
  FFxListScroll.Color := ThemeDrawerBg;
  ApplyModernScrollBarStylesheet(FFxListScroll);

  // Right pane header + Reset + dynamic uniform controls
  FFxRightHeaderLbl := MkLbl(FReshadeSheet, 'Shader Settings', 380, 44, False, True);
  FFxRightHeaderLbl.AutoSize := False;
  FFxRightHeaderLbl.ShowHint := True;
  FFxResetBtn := MkBtn(FReshadeSheet, '↻ Reset', 620, 40, 84, 26);
  FFxResetBtn.OnClick := @OnFxResetClick;

  FShaderUniformsBox := TScrollBox.Create(FReshadeSheet);
  FShaderUniformsBox.Parent := FReshadeSheet;
  FShaderUniformsBox.BorderStyle := bsNone;
  FShaderUniformsBox.Color := ThemeDrawerBg;
  ApplyModernScrollBarStylesheet(FShaderUniformsBox);

  FUniformPreviewLbl := MkLbl(FReshadeSheet, 'vkPost.conf: (select a shader to tune uniforms)', 380, 320, True);
  FUniformPreviewLbl.Font.Name := 'Monospace';
  FUniformPreviewLbl.Font.Size := FONT_SZ_HINT;
end;

procedure TVkPostTabHelper.BuildHotkeysTab;
begin
  FHotkeysScroll := TScrollBox.Create(FHotkeysSheet);
  FHotkeysScroll.Parent := FHotkeysSheet;
  FHotkeysScroll.Align := alClient;
  FHotkeysScroll.BorderStyle := bsNone;
  FHotkeysScroll.Color := ThemeCardBg;
  ApplyModernScrollBarStylesheet(FHotkeysScroll);

  // Hotkeys & Behavior
  FHotkeysCard := MkCard(FHotkeysScroll, 'Hotkeys & Behavior', 248);
  FToggleKeyVal := 'Home';
  FReloadKeyVal := '';
  FSplitKeyVal := '';
  FScreenshotKeyVal := '';
  FTimingsKeyVal := '';

  MkLbl(FHotkeysCard, 'Toggle Key', CARD_PAD, 40, True);
  FToggleKeyBtn := MkBtn(FHotkeysCard, '⌨ Home', 108, 36, 150, 28);
  FToggleKeyBtn.Tag := 8;
  FToggleKeyBtn.OnClick := FOnCaptureKeyClick;
  FToggleKeyBtn.Hint := 'Click to capture a key or combo (e.g. Control_L+F12). Press Backspace in the dialog to clear.';
  FToggleKeyBtn.ShowHint := True;

  MkLbl(FHotkeysCard, 'Mode', 278, 40, True);
  FToggleModeCombo := TComboBox.Create(FHotkeysCard);
  FToggleModeCombo.Parent := FHotkeysCard;
  FToggleModeCombo.Style := csDropDownList;
  FToggleModeCombo.Items.Add('press');
  FToggleModeCombo.Items.Add('hold');
  FToggleModeCombo.ItemIndex := 0;
  FToggleModeCombo.SetBounds(322, 36, 120, LAYOUT_COMBO_HEIGHT);
  StyleInputControl(FToggleModeCombo);
  FToggleModeCombo.OnChange := @OnAnyChange;

  MkLbl(FHotkeysCard, 'Reload Key', CARD_PAD, 76, True);
  FReloadKeyBtn := MkBtn(FHotkeysCard, '⌨ None', 108, 72, 150, 28);
  FReloadKeyBtn.Tag := 9;
  FReloadKeyBtn.OnClick := FOnCaptureKeyClick;
  FReloadKeyBtn.Hint := 'Click to capture Reload hotkey (Backspace to clear).';
  FReloadKeyBtn.ShowHint := True;
  MkLbl(FHotkeysCard, 'Split Key', 278, 76, True);
  FSplitKeyBtn := MkBtn(FHotkeysCard, '⌨ None', 342, 72, 126, 28);
  FSplitKeyBtn.Tag := 10;
  FSplitKeyBtn.OnClick := FOnCaptureKeyClick;
  FSplitKeyBtn.Hint := 'Click to capture Split View hotkey (Backspace to clear).';
  FSplitKeyBtn.ShowHint := True;
  MkLbl(FHotkeysCard, 'Split Pos', 478, 76, True);
  FSplitPosBar := MkSlider(FHotkeysCard, 540, 72, 100, 0, 100, 50);
  FSplitPosVal := MkAccentVal(FHotkeysCard, '0.50', 644, 76, 40);

  FSplitOnLaunchSwitch := MkSwitch(FHotkeysCard, CARD_PAD, 111, False);
  FSplitOnLaunchSwitch.OnChange := @OnAnyChange;
  MkLbl(FHotkeysCard, 'Split View on Launch', 56, 112, True);

  MkLbl(FHotkeysCard, 'Shot Key', 220, 112, True);
  FScreenshotKeyBtn := MkBtn(FHotkeysCard, '⌨ None', 286, 108, 150, 28);
  FScreenshotKeyBtn.Tag := 11;
  FScreenshotKeyBtn.OnClick := FOnCaptureKeyClick;
  FScreenshotKeyBtn.Hint := 'Click to capture Screenshot hotkey (Backspace to clear).';
  FScreenshotKeyBtn.ShowHint := True;

  FScreenshotOrigSwitch := MkSwitch(FHotkeysCard, 456, 111, False);
  FScreenshotOrigSwitch.OnChange := @OnAnyChange;
  MkLbl(FHotkeysCard, 'Save Original PNG', 500, 112, True);

  MkLbl(FHotkeysCard, 'Shot Dir', CARD_PAD, 146, True);
  FScreenshotDirEdit := MkEdit(FHotkeysCard, 108, 142, 340, '');
  FScreenshotDirEdit.TextHint := '~/Pictures/vkPost';
  FScreenshotDirBtn := MkBtn(FHotkeysCard, 'Browse...', 456, 142, 88, 26);
  FScreenshotDirBtn.OnClick := @OnBrowseScreenshotDirClick;

  // Clean 2x2 behavior toggle grid
  FEnableOnLaunchSwitch := MkSwitch(FHotkeysCard, CARD_PAD, 181, True);
  FEnableOnLaunchSwitch.OnChange := @OnAnyChange;
  MkLbl(FHotkeysCard, 'Enable on Launch', 56, 182, True);

  FReloadOnChangeSwitch := MkSwitch(FHotkeysCard, 310, 181, True);
  FReloadOnChangeSwitch.OnChange := @OnAnyChange;
  MkLbl(FHotkeysCard, 'Live Reload on config save', 354, 182, True);

  FRemoteControlSwitch := MkSwitch(FHotkeysCard, CARD_PAD, 213, True);
  FRemoteControlSwitch.OnChange := @OnAnyChange;
  MkLbl(FHotkeysCard, 'Remote Control (vkpost CLI / Decky)', 56, 214, True);

  FShaderCacheSwitch := MkSwitch(FHotkeysCard, 310, 213, True);
  FShaderCacheSwitch.OnChange := @OnAnyChange;
  MkLbl(FHotkeysCard, 'Shader Cache (~/.cache/vkPost)', 354, 214, True);

  // Hidden internal preset key / default preset edits (preserved without a raw Presets tab)
  FPresetKeyEdit := TEdit.Create(FHotkeysCard);
  FPresetKeyEdit.Parent := FHotkeysCard;
  FPresetKeyEdit.Visible := False;
  FDefaultPresetEdit := TEdit.Create(FHotkeysCard);
  FDefaultPresetEdit.Parent := FHotkeysCard;
  FDefaultPresetEdit.Visible := False;

  // OSD
  FOsdCard := MkCard(FHotkeysScroll, 'On-Screen Display (OSD)', 148);
  FOsdSwitch := MkSwitch(FOsdCard, CARD_PAD, 39, True);
  FOsdSwitch.OnChange := @OnAnyChange;
  MkLbl(FOsdCard, 'On-Screen Messages', 56, 40, True);
  FOsdOnLaunchSwitch := MkSwitch(FOsdCard, 212, 39, False);
  FOsdOnLaunchSwitch.OnChange := @OnAnyChange;
  MkLbl(FOsdCard, 'Show on Launch', 256, 40, True);

  MkLbl(FOsdCard, 'Position', CARD_PAD, 76, True);
  FOsdPosCombo := TComboBox.Create(FOsdCard);
  FOsdPosCombo.Parent := FOsdCard;
  FOsdPosCombo.Style := csDropDownList;
  FOsdPosCombo.Items.Add('top-left');
  FOsdPosCombo.Items.Add('top-right');
  FOsdPosCombo.Items.Add('bottom-left');
  FOsdPosCombo.Items.Add('bottom-right');
  FOsdPosCombo.ItemIndex := 0;
  FOsdPosCombo.SetBounds(72, 72, 135, LAYOUT_COMBO_HEIGHT);
  StyleInputControl(FOsdPosCombo);
  FOsdPosCombo.OnChange := @OnAnyChange;

  MkLbl(FOsdCard, 'Duration (s)', 228, 76, True);
  FOsdDurationEdit := MkFloatSpin(FOsdCard, 312, 72, 85, 0.5, 15.0, 0.5, 2.5, 1);
  MkLbl(FOsdCard, 'Scale (0 = Auto)', 418, 76, True);
  FOsdScaleSpin := MkIntSpin(FOsdCard, 526, 72, 76, 0, 8, 0);

  FOsdTimingsSwitch := MkSwitch(FOsdCard, CARD_PAD, 111, False);
  FOsdTimingsSwitch.OnChange := @OnAnyChange;
  MkLbl(FOsdCard, 'Show GPU Timings', 56, 112, True);
  MkLbl(FOsdCard, 'Timings Key', 212, 112, True);
  FTimingsKeyBtn := MkBtn(FOsdCard, '⌨ None', 300, 108, 150, 28);
  FTimingsKeyBtn.Tag := 12;
  FTimingsKeyBtn.OnClick := FOnCaptureKeyClick;
  FTimingsKeyBtn.Hint := 'Click to capture GPU Timings hotkey (Backspace to clear).';
  FTimingsKeyBtn.ShowHint := True;

  // Bypass
  FBypassCard := MkCard(FHotkeysScroll, 'Bypass', 108);
  FBypassSwitch := MkSwitch(FBypassCard, CARD_PAD, 39, False);
  FBypassSwitch.OnChange := @OnAnyChange;
  MkLbl(FBypassCard, 'Bypass This Game (per-game override)', 56, 40, True);

  MkLbl(FBypassCard, 'Bypass Apps', CARD_PAD, 74, True);
  FBypassAppsEdit := MkEdit(FBypassCard, 108, 70, 400, '');
  FBypassAppsEdit.TextHint := 'steamwebhelper:obs';
end;

procedure TVkPostTabHelper.BuildPipelineCard;
begin
  FPipelineCard := TPanel.Create(FParentPanel);
  FPipelineCard.Parent := FParentPanel;
  FPipelineCard.BevelOuter := bvNone;
  FPipelineCard.Color := ThemeCardBg;
  FPipelineCard.Height := PIPELINE_H;
  FPipelineCard.Caption := '';
  FPipelineCard.OnPaint := @CardPaint;
  FPipelineCard.Visible := False;

  FPipelineTitleLbl := MkLbl(FPipelineCard, 'Effect Pipeline', CARD_PAD, 7, False, True);
  FPipelineTitleLbl.Font.Size := 9;
  FPipelineHintLbl := MkLbl(FPipelineCard, 'Always visible • drag or use arrows to reorder', 118, 8, True);
  FPipelineHintLbl.Font.Size := FONT_SZ_HINT;

  FPipelineSyncBtn := MkBtn(FPipelineCard, '↻ Sync', 640, 4, 72, 22);
  FPipelineSyncBtn.Hint := 'Rebuild pipeline order from active built-in and .fx toggles.';
  FPipelineSyncBtn.ShowHint := True;
  FPipelineSyncBtn.OnClick := @OnPipeSyncClick;

  FPipelinePB := TPaintBox.Create(FPipelineCard);
  FPipelinePB.Parent := FPipelineCard;
  FPipelinePB.SetBounds(8, 28, 720, 36);
  FPipelinePB.OnPaint := @PipelinePBPaint;
  FPipelinePB.OnMouseDown := @PipelinePBMouseDown;
  FPipelinePB.OnMouseMove := @PipelinePBMouseMove;
  FPipelinePB.OnMouseUp := @PipelinePBMouseUp;
  FPipelinePB.OnMouseLeave := @PipelinePBMouseLeave;
  FPipelinePB.OnMouseWheel := @PipelinePBMouseWheel;

  FPipelineSB := TScrollBar.Create(FPipelineCard);
  FPipelineSB.Parent := FPipelineCard;
  FPipelineSB.Kind := sbHorizontal;
  FPipelineSB.SetBounds(8, 64, 720, 12);
  FPipelineSB.Visible := False;
  FPipelineSB.OnScroll := @PipelineSBScroll;
end;

procedure TVkPostTabHelper.SetVisible(AVisible: Boolean);
begin
  if Assigned(FSubTabAnimator) then FSubTabAnimator.CancelAndSnap;
  if Assigned(FSubTabs) then FSubTabs.Visible := AVisible;
  if Assigned(FPipelineCard) then FPipelineCard.Visible := AVisible;
end;

procedure TVkPostTabHelper.OnSubTabChange(Sender: TObject);
var
  Items: array of TControl;
  ViewTop, ViewBottom: Integer;

  procedure CollectChildren(AContainer: TWinControl; AFilterViewport: Boolean;
    AViewTop, AViewBottom: Integer);
  var
    i, Count: Integer;
    C: TControl;
  begin
    if not Assigned(AContainer) then Exit;
    Count := Length(Items);
    for i := 0 to AContainer.ControlCount - 1 do
    begin
      C := AContainer.Controls[i];
      if (not Assigned(C)) or (not C.Visible) or (C.Align <> alNone) then Continue;
      if AFilterViewport and ((C.Top + C.Height < AViewTop) or (C.Top > AViewBottom)) then
        Continue;
      SetLength(Items, Count + 1);
      Items[Count] := C;
      Inc(Count);
    end;
  end;

begin
  if FLoading or (not Assigned(FSubTabAnimator)) or (not Assigned(FSubTabs)) or
     (not FSubTabs.Visible) or (not FSubTabs.Showing) then
    Exit;

  Items := nil;
  if FSubTabs.ActivePage = FBuiltinsSheet then
  begin
    if Assigned(FBuiltinsScroll) then
    begin
      ViewTop := FBuiltinsScroll.VertScrollBar.Position;
      ViewBottom := ViewTop + FBuiltinsScroll.ClientHeight;
      CollectChildren(FBuiltinsScroll, FBuiltinsScroll.ClientHeight > 0, ViewTop, ViewBottom);
    end;
  end
  else if FSubTabs.ActivePage = FReshadeSheet then
    CollectChildren(FReshadeSheet, False, 0, 0)
  else if FSubTabs.ActivePage = FHotkeysSheet then
  begin
    if Assigned(FHotkeysScroll) then
    begin
      ViewTop := FHotkeysScroll.VertScrollBar.Position;
      ViewBottom := ViewTop + FHotkeysScroll.ClientHeight;
      CollectChildren(FHotkeysScroll, FHotkeysScroll.ClientHeight > 0, ViewTop, ViewBottom);
    end;
  end;

  if Length(Items) > 0 then
    FSubTabAnimator.StartForControls(Items);
end;

procedure TVkPostTabHelper.ReflowBuiltins(AAvailW: Integer);
const
  ROW_ORDER: array[0..10] of Integer = (0, 1, 2, 3, 4, 6, 5, 9, 7, 8, 10);
var
  k, RowIdx, Cat, LastCat, Y, W, AdvRight, BarW, HalfW, ColW, ColX, LblW, CurX: Integer;
  IsOn: Boolean;
  Adv: TPanel;
begin
  if Assigned(FSubTabAnimator) then FSubTabAnimator.CancelAndSnap;
  if not Assigned(FBuiltinsScroll) then Exit;
  if AAvailW > 0 then
    FLastBuiltinsW := AAvailW
  else if FBuiltinsScroll.ClientWidth > 200 then
    FLastBuiltinsW := FBuiltinsScroll.ClientWidth;

  W := Max(360, FLastBuiltinsW - 26);
  Y := 8;
  LastCat := -1;
  for k := 0 to High(ROW_ORDER) do
  begin
    RowIdx := ROW_ORDER[k];
    if not Assigned(FBuiltinRows[RowIdx].Panel) then Continue;
    Cat := FBuiltinRows[RowIdx].Category;
    if (Cat <> LastCat) and (Cat >= 0) and (Cat <= High(FCategoryHeaders)) and Assigned(FCategoryHeaders[Cat]) then
    begin
      if LastCat >= 0 then
        Inc(Y, 8);
      FCategoryHeaders[Cat].Left := 12;
      FCategoryHeaders[Cat].Top := Y;
      Inc(Y, 20);
      LastCat := Cat;
    end;

    IsOn := Assigned(FBuiltinRows[RowIdx].Toggle) and FBuiltinRows[RowIdx].Toggle.Checked;
    FBuiltinRows[RowIdx].Panel.Left := 8;
    FBuiltinRows[RowIdx].Panel.Top := Y;
    FBuiltinRows[RowIdx].Panel.Width := W;
    if Assigned(FBuiltinRows[RowIdx].AdvBtn) then
      FBuiltinRows[RowIdx].AdvBtn.Left := W - FBuiltinRows[RowIdx].AdvBtn.Width - 12;
    if IsOn and FBuiltinRows[RowIdx].AdvExpanded and Assigned(FBuiltinRows[RowIdx].AdvPanel) then
    begin
      FBuiltinRows[RowIdx].Panel.Height := FBuiltinRows[RowIdx].BaseH + FBuiltinRows[RowIdx].AdvH;
      FBuiltinRows[RowIdx].AdvPanel.SetBounds(1, FBuiltinRows[RowIdx].BaseH, W - 2, FBuiltinRows[RowIdx].AdvH - 1);
      FBuiltinRows[RowIdx].AdvPanel.Visible := True;
    end
    else
    begin
      if IsOn then
        FBuiltinRows[RowIdx].Panel.Height := FBuiltinRows[RowIdx].BaseH
      else
        FBuiltinRows[RowIdx].Panel.Height := 36;
      if Assigned(FBuiltinRows[RowIdx].AdvPanel) then
        FBuiltinRows[RowIdx].AdvPanel.Visible := False;
    end;
    Inc(Y, FBuiltinRows[RowIdx].Panel.Height + ROW_GAP);
  end;

  // Row 0: CAS
  if Assigned(FCasSharpBar) and Assigned(FBuiltinRows[0].AdvBtn) then
  begin
    AdvRight := FBuiltinRows[0].AdvBtn.Left;
    BarW := Max(60, AdvRight - 212 - 64);
    FCasSharpBar.SetBounds(212, 10, BarW, 24);
    FCasSharpVal.Left := FCasSharpBar.Left + FCasSharpBar.Width + 6;
  end;

  // Row 1: RCAS
  if Assigned(FRcasSharpBar) and Assigned(FBuiltinRows[1].AdvBtn) then
  begin
    AdvRight := FBuiltinRows[1].AdvBtn.Left;
    BarW := Max(60, AdvRight - 212 - 64);
    FRcasSharpBar.SetBounds(212, 10, BarW, 24);
    FRcasSharpVal.Left := FRcasSharpBar.Left + FRcasSharpBar.Width + 6;
  end;

  // Row 2: DLS (split remaining space evenly between Sharpness and Denoise)
  if Assigned(FDlsSharpBar) and Assigned(FDlsDenBar) and Assigned(FDlsDenLbl) then
  begin
    HalfW := Max(120, (W - 212 - 24) div 2);
    BarW := Max(48, HalfW - 56);
    FDlsSharpBar.SetBounds(212, 10, BarW, 24);
    FDlsSharpVal.Left := FDlsSharpBar.Left + FDlsSharpBar.Width + 6;
    CurX := FDlsSharpVal.Left + FDlsSharpVal.Width + 18;
    FDlsDenLbl.Left := CurX;
    Inc(CurX, 54);
    BarW := Max(48, W - CurX - 60);
    FDlsDenBar.SetBounds(CurX, 10, BarW, 24);
    FDlsDenVal.Left := FDlsDenBar.Left + FDlsDenBar.Width + 6;
  end;

  // Row 3: FXAA
  if Assigned(FFxaaSubpixBar) and Assigned(FBuiltinRows[3].AdvBtn) then
  begin
    AdvRight := FBuiltinRows[3].AdvBtn.Left;
    BarW := Max(60, AdvRight - 212 - 64);
    FFxaaSubpixBar.SetBounds(212, 10, BarW, 24);
    FFxaaSubpixVal.Left := FFxaaSubpixBar.Left + FFxaaSubpixBar.Width + 6;
  end;

  // Row 4: SMAA
  if Assigned(FSmaaThreshBar) and Assigned(FBuiltinRows[4].AdvBtn) then
  begin
    AdvRight := FBuiltinRows[4].AdvBtn.Left;
    BarW := Max(48, AdvRight - 378 - 64);
    FSmaaThreshBar.SetBounds(378, 10, BarW, 24);
    FSmaaThreshVal.Left := FSmaaThreshBar.Left + FSmaaThreshBar.Width + 6;
  end;

  // Row 5: Deband
  if Assigned(FDebandRangeBar) and Assigned(FBuiltinRows[5].AdvBtn) then
  begin
    AdvRight := FBuiltinRows[5].AdvBtn.Left;
    BarW := Max(60, AdvRight - 212 - 64);
    FDebandRangeBar.SetBounds(212, 10, BarW, 24);
    FDebandRangeVal.Left := FDebandRangeBar.Left + FDebandRangeBar.Width + 6;
  end;

  // Row 6: Color Grading (3 equal columns across AdvPanel, LblW=86 fits "Temperature")
  Adv := FBuiltinRows[6].AdvPanel;
  if Assigned(Adv) and Assigned(FColorBriBar) and Assigned(FColorTmpBar) then
  begin
    ColW := Max(130, (W - 24 - 24) div 3);
    LblW := 86;

    // Col 1
    ColX := 12;
    FColorBriLbl.Left := ColX;
    BarW := Max(36, ColW - LblW - 46);
    FColorBriBar.SetBounds(ColX + LblW, 9, BarW, 24);
    FColorBriVal.Left := FColorBriBar.Left + FColorBriBar.Width + 4;
    FColorSatLbl.Left := ColX;
    FColorSatBar.SetBounds(ColX + LblW, 43, BarW, 24);
    FColorSatVal.Left := FColorSatBar.Left + FColorSatBar.Width + 4;

    // Col 2
    ColX := 12 + ColW + 12;
    FColorConLbl.Left := ColX;
    FColorConBar.SetBounds(ColX + LblW, 9, BarW, 24);
    FColorConVal.Left := FColorConBar.Left + FColorConBar.Width + 4;
    FColorVibLbl.Left := ColX;
    FColorVibBar.SetBounds(ColX + LblW, 43, BarW, 24);
    FColorVibVal.Left := FColorVibBar.Left + FColorVibBar.Width + 4;

    // Col 3
    ColX := 12 + (ColW + 12) * 2;
    FColorGamLbl.Left := ColX;
    FColorGamBar.SetBounds(ColX + LblW, 9, BarW, 24);
    FColorGamVal.Left := FColorGamBar.Left + FColorGamBar.Width + 4;
    FColorTmpLbl.Left := ColX;
    FColorTmpBar.SetBounds(ColX + LblW, 43, BarW, 24);
    FColorTmpVal.Left := FColorTmpBar.Left + FColorTmpBar.Width + 4;
  end;

  // Row 7: Film Grain
  if Assigned(FGrainIntBar) and Assigned(FBuiltinRows[7].AdvBtn) then
  begin
    AdvRight := FBuiltinRows[7].AdvBtn.Left;
    BarW := Max(60, AdvRight - 212 - 64);
    FGrainIntBar.SetBounds(212, 10, BarW, 24);
    FGrainIntVal.Left := FGrainIntBar.Left + FGrainIntBar.Width + 6;
  end;

  // Row 8: Vignette
  if Assigned(FVignetteStrBar) and Assigned(FBuiltinRows[8].AdvBtn) then
  begin
    AdvRight := FBuiltinRows[8].AdvBtn.Left;
    BarW := Max(60, AdvRight - 212 - 64);
    FVignetteStrBar.SetBounds(212, 10, BarW, 24);
    FVignetteStrVal.Left := FVignetteStrBar.Left + FVignetteStrBar.Width + 6;
  end;

  // Row 9: LUT
  if Assigned(FLutFileEdit) then
  begin
    FLutFileEdit.Width := Max(120, W - 142 - 134);
    FLutBrowseBtn.Left := FLutFileEdit.Left + FLutFileEdit.Width + 6;
    FLutClearBtn.Left := FLutBrowseBtn.Left + FLutBrowseBtn.Width + 6;
  end;
end;

procedure TVkPostTabHelper.ReflowUniformControls(APaneW: Integer);
var
  i: Integer;
  C: TControl;
  Bar: TTrackBar;
  ValLbl: TLabel;
begin
  if not Assigned(FShaderUniformsBox) then Exit;
  if APaneW < 140 then APaneW := 140;
  FShaderUniformsBox.DisableAutoSizing;
  try
    for i := 0 to FShaderUniformsBox.ControlCount - 1 do
    begin
      C := FShaderUniformsBox.Controls[i];
      if C is TToggleSwitch then
        C.Left := Max(120, APaneW - 40)
      else if C is TComboBox then
        C.Left := Max(110, APaneW - C.Width - 6)
      else if C is TTrackBar then
      begin
        Bar := TTrackBar(C);
        if (Bar.Tag mod 10) = 0 then
        begin
          Bar.Width := Max(100, APaneW - 14);
          if Bar.HelpContext <> 0 then
          begin
            ValLbl := TLabel(Pointer(Bar.HelpContext));
            ValLbl.Left := Max(80, APaneW - 54);
          end;
        end
        else
        begin
          Bar.Width := Max(80, APaneW - 92);
          if Bar.HelpContext <> 0 then
          begin
            ValLbl := TLabel(Pointer(Bar.HelpContext));
            ValLbl.Left := Max(120, APaneW - 52);
          end;
        end;
      end;
    end;
  finally
    FShaderUniformsBox.EnableAutoSizing;
  end;
end;

procedure TVkPostTabHelper.ReflowReshade(AW, AH: Integer);
var
  Pad, TopY, FullW, HalfW, ListHLeft, ListHRight, i, RowW: Integer;
begin
  if Assigned(FSubTabAnimator) then FSubTabAnimator.CancelAndSnap;
  Pad := 12;
  TopY := 4;
  FullW := Max(320, AW - Pad * 2);

  if Assigned(FReshadeTopPanel) then
    FReshadeTopPanel.SetBounds(Pad, TopY, FullW, 30);
  Inc(TopY, 34);

  if Assigned(FPathsDrawerPanel) then
  begin
    if FPathsExpanded then
    begin
      FPathsDrawerPanel.SetBounds(Pad, TopY, FullW, 104);
      FPathsDrawerPanel.Visible := True;
      if Assigned(FIncPathEdit) then FIncPathEdit.Width := Max(140, FullW - 116);
      if Assigned(FTexPathEdit) then FTexPathEdit.Width := Max(140, FullW - 116);
      if Assigned(FReshadeDefinesEdit) then FReshadeDefinesEdit.Width := Max(140, FullW - 116);
      Inc(TopY, 110);
    end
    else
      FPathsDrawerPanel.Visible := False;
  end;

  HalfW := Max(170, (AW - Pad * 3) div 2);

  // Left pane 2-line header: Line 1 (Title + Preset button), Line 2 (Full-width filter)
  if Assigned(FFxLeftHeaderLbl) then FFxLeftHeaderLbl.SetBounds(Pad, TopY + 4, Max(80, HalfW - 114), 18);
  if Assigned(FAddPresetBtn) then FAddPresetBtn.SetBounds(Pad + HalfW - 108, TopY, 108, LAYOUT_ROW_HEIGHT);
  if Assigned(FFxFilterEdit) then FFxFilterEdit.SetBounds(Pad, TopY + 30, HalfW, LAYOUT_ROW_HEIGHT);

  ListHLeft := Max(120, AH - (TopY + 62) - 12);
  if Assigned(FFxListScroll) then
  begin
    FFxListScroll.SetBounds(Pad, TopY + 62, HalfW, ListHLeft);
    RowW := Max(140, HalfW - 20);
    for i := 0 to FFxListScroll.ControlCount - 1 do
      if FFxListScroll.Controls[i] is TPanel then
        FFxListScroll.Controls[i].Width := RowW;
  end;

  // Right pane header + Reset + uniform controls
  if Assigned(FFxRightHeaderLbl) then FFxRightHeaderLbl.SetBounds(Pad * 2 + HalfW, TopY + 4, Max(80, HalfW - 92), 18);
  if Assigned(FFxResetBtn) then FFxResetBtn.SetBounds(Pad * 2 + HalfW + HalfW - 84, TopY, 84, LAYOUT_ROW_HEIGHT);

  ListHRight := Max(120, AH - (TopY + 32) - 30);
  if Assigned(FShaderUniformsBox) then
  begin
    FShaderUniformsBox.SetBounds(Pad * 2 + HalfW, TopY + 32, HalfW, ListHRight);
    FLastUniformPaneW := Max(140, HalfW - 22);
    ReflowUniformControls(FLastUniformPaneW);
  end;
  if Assigned(FUniformPreviewLbl) then FUniformPreviewLbl.SetBounds(Pad * 2 + HalfW, TopY + 32 + ListHRight + 6, HalfW, 18);
end;

procedure TVkPostTabHelper.ReflowHotkeys(AW: Integer);
var
  CardW, Y: Integer;
begin
  if Assigned(FSubTabAnimator) then FSubTabAnimator.CancelAndSnap;
  CardW := Max(360, AW - 20);
  Y := 8;
  if Assigned(FHotkeysCard) then
  begin
    FHotkeysCard.SetBounds(8, Y, CardW, FHotkeysCard.Height);
    if Assigned(FScreenshotDirEdit) then
    begin
      FScreenshotDirEdit.Width := Max(140, CardW - 220);
      FScreenshotDirBtn.Left := FScreenshotDirEdit.Left + FScreenshotDirEdit.Width + 8;
    end;
    Inc(Y, FHotkeysCard.Height + 8);
  end;
  if Assigned(FOsdCard) then
  begin
    FOsdCard.SetBounds(8, Y, CardW, FOsdCard.Height);
    Inc(Y, FOsdCard.Height + 8);
  end;
  if Assigned(FBypassCard) then
  begin
    FBypassCard.SetBounds(8, Y, CardW, FBypassCard.Height);
    if Assigned(FBypassAppsEdit) then
      FBypassAppsEdit.Width := Max(140, CardW - 124);
  end;
end;

function TVkPostTabHelper.ReflowLayout(AMargin, ACardW, ATopY: Integer; AAvailableH: Integer): Integer;
var
  TabsH: Integer;
begin
  if Assigned(FSubTabAnimator) then FSubTabAnimator.CancelAndSnap;
  FLastCardW := ACardW;
  if AAvailableH > 0 then
    TabsH := Max(280, AAvailableH - 8 - PIPELINE_H)
  else
    TabsH := 470;
  if Assigned(FSubTabs) then
  begin
    FSubTabs.SetBounds(AMargin, ATopY, ACardW, TabsH);
    ReflowBuiltins(Max(360, ACardW - 12));
    ReflowReshade(Max(360, ACardW - 12), TabsH - 42);
    ReflowHotkeys(Max(360, ACardW - 12));
  end;
  if Assigned(FPipelineCard) then
  begin
    FPipelineCard.SetBounds(AMargin, ATopY + TabsH + 8, ACardW, PIPELINE_H);
    if Assigned(FPipelineSyncBtn) then
      FPipelineSyncBtn.Left := ACardW - FPipelineSyncBtn.Width - 12;
    if Assigned(FPipelinePB) then
      FPipelinePB.SetBounds(8, 28, Max(120, ACardW - 16), 36);
    if Assigned(FPipelineSB) then
      FPipelineSB.SetBounds(8, 64, Max(120, ACardW - 16), 12);
    if Assigned(FPipelinePB) then
      FPipelinePB.Invalidate;
  end;
  Result := ATopY + TabsH + 8 + PIPELINE_H + 8;
end;

function TVkPostTabHelper.GetEffectiveCfgFile: string;
begin
  if Assigned(FGetCfgPath) then Result := FGetCfgPath()
  else Result := TConfigManager.GetVkPostConfigFile;
end;

function TVkPostTabHelper.GetShadersRootDir: string;
begin
  Result := TConfigManager.GetSharedReShadeShadersDir;
end;

procedure TVkPostTabHelper.ClearFxUniformCache;
begin
  FFxUniformCachePaths.Clear;
  SetLength(FFxUniformCacheData, 0);
end;

function TVkPostTabHelper.GetCachedFxUniforms(const ARelPath: string): TVkPostFxUniformArray;
var
  Idx: Integer;
  FullPath: string;
begin
  Idx := FFxUniformCachePaths.IndexOf(ARelPath);
  if (Idx >= 0) and (Idx <= High(FFxUniformCacheData)) then
  begin
    Result := FFxUniformCacheData[Idx];
    Exit;
  end;
  FullPath := IncludeTrailingPathDelimiter(GetShadersRootDir) + ARelPath;
  Result := ParseReshadeFxUniforms(FullPath);
  Idx := Length(FFxUniformCacheData);
  SetLength(FFxUniformCacheData, Idx + 1);
  FFxUniformCacheData[Idx] := Result;
  FFxUniformCachePaths.Add(ARelPath);
end;

function TVkPostTabHelper.IsBuiltinEffectOn(const AName: string): Boolean;
begin
  if SameText(AName, 'cas') then Result := FCasSwitch.Checked
  else if SameText(AName, 'rcas') then Result := FRcasSwitch.Checked
  else if SameText(AName, 'dls') then Result := FDlsSwitch.Checked
  else if SameText(AName, 'fxaa') then Result := FFxaaSwitch.Checked
  else if SameText(AName, 'smaa') then Result := FSmaaSwitch.Checked
  else if SameText(AName, 'deband') then Result := FDebandSwitch.Checked
  else if SameText(AName, 'color') then Result := FColorSwitch.Checked
  else if SameText(AName, 'grain') then Result := FGrainSwitch.Checked
  else if SameText(AName, 'vignette') then Result := FVignetteSwitch.Checked
  else if SameText(AName, 'lut') then Result := FLutSwitch.Checked
  else Result := False;
end;

procedure TVkPostTabHelper.SetBuiltinEffectSwitch(const AName: string; AOn: Boolean);
begin
  if SameText(AName, 'cas') then FCasSwitch.Checked := AOn
  else if SameText(AName, 'rcas') then FRcasSwitch.Checked := AOn
  else if SameText(AName, 'dls') then FDlsSwitch.Checked := AOn
  else if SameText(AName, 'fxaa') then FFxaaSwitch.Checked := AOn
  else if SameText(AName, 'smaa') then FSmaaSwitch.Checked := AOn
  else if SameText(AName, 'deband') then FDebandSwitch.Checked := AOn
  else if SameText(AName, 'color') then FColorSwitch.Checked := AOn
  else if SameText(AName, 'grain') then FGrainSwitch.Checked := AOn
  else if SameText(AName, 'vignette') then FVignetteSwitch.Checked := AOn
  else if SameText(AName, 'lut') then FLutSwitch.Checked := AOn;
end;

function TVkPostTabHelper.IsFxShaderOn(const ABaseName: string): Boolean;
var
  i: Integer;
  BaseKey: string;
begin
  Result := False;
  BaseKey := VkPostStripFxPrefix(ABaseName);
  for i := 0 to FEnabledFxRelPaths.Count - 1 do
    if SameText(ChangeFileExt(ExtractFileName(FEnabledFxRelPaths[i]), ''), BaseKey) then
      Exit(True);
end;

procedure TVkPostTabHelper.SetFxShaderByBaseName(const ABaseName: string; AOn: Boolean);
var
  i: Integer;
  BaseKey: string;
begin
  BaseKey := VkPostStripFxPrefix(ABaseName);
  for i := FEnabledFxRelPaths.Count - 1 downto 0 do
    if SameText(ChangeFileExt(ExtractFileName(FEnabledFxRelPaths[i]), ''), BaseKey) then
      FEnabledFxRelPaths.Delete(i);
  if AOn then
  begin
    for i := 0 to FAllFxRelPaths.Count - 1 do
      if SameText(ChangeFileExt(ExtractFileName(FAllFxRelPaths[i]), ''), BaseKey) then
      begin
        FEnabledFxRelPaths.Add(FAllFxRelPaths[i]);
        Break;
      end;
  end;
  UpdateReshadeTabBadge;
end;

procedure TVkPostTabHelper.AddToPipeline(const AName: string);
var
  i: Integer;
begin
  if Trim(AName) = '' then Exit;
  for i := 0 to FPipelineEffects.Count - 1 do
    if SameText(FPipelineEffects[i], AName) then Exit;
  FPipelineEffects.Add(AName);
end;

procedure TVkPostTabHelper.RemoveFromPipeline(const AName: string);
var
  i: Integer;
begin
  for i := FPipelineEffects.Count - 1 downto 0 do
    if SameText(FPipelineEffects[i], AName) then
      FPipelineEffects.Delete(i);
end;

procedure TVkPostTabHelper.UpdateReshadeTabBadge;
var
  N: Integer;
begin
  if not Assigned(FReshadeSheet) then Exit;
  N := FEnabledFxRelPaths.Count;
  if N > 0 then
    FReshadeSheet.Caption := Format('ReShade FX (%d)', [N])
  else
    FReshadeSheet.Caption := 'ReShade FX';
end;

procedure TVkPostTabHelper.MovePipelineEffect(AFromIdx, AToIdx: Integer);
begin
  if (AFromIdx < 0) or (AFromIdx >= FPipelineEffects.Count) then Exit;
  if (AToIdx < 0) or (AToIdx >= FPipelineEffects.Count) then Exit;
  if AFromIdx = AToIdx then Exit;
  FPipelineEffects.Move(AFromIdx, AToIdx);
  RebuildPipelineChips;
  SaveConfig;
end;

procedure TVkPostTabHelper.DisablePipelineEffect(const AEff: string);
var
  i, EqPos: Integer;
  CustomKey: string;
begin
  for i := FPipelineEffects.Count - 1 downto 0 do
    if SameText(FPipelineEffects[i], AEff) then
      FPipelineEffects.Delete(i);
  FLoading := True;
  try
    if IsVkPostBuiltInEffect(AEff) then
      SetBuiltinEffectSwitch(AEff, False)
    else
    begin
      SetFxShaderByBaseName(AEff, False);
      for i := FCustomFxDefinitions.Count - 1 downto 0 do
      begin
        EqPos := Pos('=', FCustomFxDefinitions[i]);
        if EqPos > 0 then
          CustomKey := Trim(Copy(FCustomFxDefinitions[i], 1, EqPos - 1))
        else
          CustomKey := ChangeFileExt(ExtractFileName(FCustomFxDefinitions[i]), '');
        if SameText(CustomKey, AEff) then
          FCustomFxDefinitions.Delete(i);
      end;
    end;
  finally
    FLoading := False;
  end;
  UpdateFxRowSelectionVisuals;
  UpdateReshadeTabBadge;
  SyncAllRowsExpandedState;
  ReflowBuiltins;
  RebuildPipelineChips;
  SaveConfig;
end;

procedure TVkPostTabHelper.RebuildPipelineChips;
begin
  if Assigned(FPipelinePB) then
    FPipelinePB.Invalidate;
end;

procedure TVkPostTabHelper.PipelinePBPaint(Sender: TObject);
var
  PB: TPaintBox;
  i, CurX, ChipW, ChipH, TotalChips, TotalW: Integer;
  LeftPad, TextW, TextH: Integer;
  EffName, DispName: string;
  ChipBg, ChipBorder, DotColor, TextClr, ArrowClr, CloseClr: TColor;
  R: TRect;
  HasLeft, HasRight, IsLight: Boolean;
  BtnW: Integer;
begin
  PB := Sender as TPaintBox;
  if not Assigned(FPipelineEffects) then Exit;

  IsLight := (CurrentTheme = tmLight);
  PB.Canvas.Brush.Color := ThemeCardBg;
  PB.Canvas.FillRect(0, 0, PB.Width, PB.Height);

  {$IFDEF LCLqt6}
  if PB.Canvas.Handle <> 0 then
  begin
    TQtDeviceContext(PB.Canvas.Handle).setRenderHint(QPainterAntialiasing, True);
    TQtDeviceContext(PB.Canvas.Handle).setRenderHint(QPainterSmoothPixmapTransform, True);
    TQtDeviceContext(PB.Canvas.Handle).setRenderHint(QPainterTextAntialiasing, True);
  end;
  {$ENDIF}

  TotalChips := FPipelineEffects.Count;
  if TotalChips = 0 then
  begin
    PB.Canvas.Font.Name := UI_FONT_FAMILY;
    PB.Canvas.Font.Size := 9;
    PB.Canvas.Font.Style := [fsItalic];
    PB.Canvas.Font.Color := IfThen(IsLight, clGray, RGBToColor(110, 115, 130));
    PB.Canvas.Brush.Style := bsClear;
    PB.Canvas.TextOut(6, (PB.Height - PB.Canvas.TextHeight('A')) div 2,
      'No active effects. Toggle built-in effects or ReShade .fx shaders above to build the pipeline.');
    SetLength(FChipHits, 0);
    if Assigned(FPipelineSB) then
    begin
      FPipelineSB.Visible := False;
      FPipelineScrollPos := 0;
    end;
    Exit;
  end;

  SetLength(FChipHits, TotalChips);
  ChipH := 26;
  BtnW := 14;

  // Calculate total required width
  TotalW := 4;
  for i := 0 to TotalChips - 1 do
  begin
    EffName := FPipelineEffects[i];
    if SameText(EffName, 'smaa') or SameText(EffName, 'fxaa') or SameText(EffName, 'cas') or SameText(EffName, 'rcas') or SameText(EffName, 'dls') or SameText(EffName, 'lut') then
      DispName := UpperCase(EffName)
    else if SameText(EffName, 'color') then
      DispName := 'Color'
    else if SameText(EffName, 'deband') then
      DispName := 'Deband'
    else if SameText(EffName, 'grain') then
      DispName := 'Grain'
    else if SameText(EffName, 'vignette') then
      DispName := 'Vignette'
    else
    begin
      DispName := VkPostStripFxPrefix(EffName);
      if StartsText('fx_', EffName) and IsVkPostBuiltInEffect(DispName) then
        DispName := UpperCase(DispName) + ' (FX)';
    end;

    PB.Canvas.Font.Name := UI_FONT_FAMILY;
    PB.Canvas.Font.Size := 9;
    PB.Canvas.Font.Style := [fsBold];
    TextW := PB.Canvas.TextWidth(DispName);

    ChipW := 6 + 8 + 5 + TextW + 6 + BtnW + 6;
    if i > 0 then Inc(ChipW, BtnW + 2);
    if i < TotalChips - 1 then Inc(ChipW, BtnW + 2);

    Inc(TotalW, ChipW + 6);
    if i < TotalChips - 1 then
      Inc(TotalW, 22);
  end;

  // Update horizontal scrollbar
  if Assigned(FPipelineSB) then
  begin
    if TotalW > PB.Width then
    begin
      FPipelineSB.Max := TotalW - PB.Width + 10;
      FPipelineSB.PageSize := 1;
      FPipelineSB.Visible := True;
      if FPipelineScrollPos > FPipelineSB.Max then
        FPipelineScrollPos := FPipelineSB.Max;
    end
    else
    begin
      FPipelineSB.Visible := False;
      FPipelineScrollPos := 0;
    end;
    if FPipelineScrollPos < 0 then
      FPipelineScrollPos := 0;
    FPipelineSB.Position := FPipelineScrollPos;
  end;

  CurX := 4 - FPipelineScrollPos;

  for i := 0 to TotalChips - 1 do
  begin
    EffName := FPipelineEffects[i];
    HasLeft := (i > 0);
    HasRight := (i < TotalChips - 1);

    // Distinct category colors matching vkBasalt
    if SameText(EffName, 'smaa') or SameText(EffName, 'fxaa') then
    begin
      if IsLight then
      begin
        ChipBg     := RGBToColor(220, 252, 231);
        ChipBorder := RGBToColor(16, 185, 129);
      end
      else
      begin
        ChipBg     := RGBToColor(18, 42, 32);
        ChipBorder := RGBToColor(25, 120, 85);
      end;
      DotColor := RGBToColor(16, 185, 129); // emerald green
      DispName := UpperCase(EffName);
    end
    else if SameText(EffName, 'cas') or SameText(EffName, 'rcas') or SameText(EffName, 'dls') then
    begin
      if IsLight then
      begin
        ChipBg     := RGBToColor(207, 250, 254);
        ChipBorder := RGBToColor(6, 182, 212);
      end
      else
      begin
        ChipBg     := RGBToColor(16, 36, 48);
        ChipBorder := RGBToColor(14, 110, 135);
      end;
      DotColor := RGBToColor(6, 182, 212); // cyan/teal
      DispName := UpperCase(EffName);
    end
    else if SameText(EffName, 'color') or SameText(EffName, 'deband') or SameText(EffName, 'grain') or SameText(EffName, 'vignette') or SameText(EffName, 'lut') then
    begin
      if IsLight then
      begin
        ChipBg     := RGBToColor(254, 243, 199);
        ChipBorder := RGBToColor(245, 158, 11);
      end
      else
      begin
        ChipBg     := RGBToColor(48, 36, 16);
        ChipBorder := RGBToColor(165, 115, 25);
      end;
      DotColor := RGBToColor(245, 158, 11); // amber/gold
      if SameText(EffName, 'lut') then DispName := 'LUT'
      else if SameText(EffName, 'color') then DispName := 'Color'
      else if SameText(EffName, 'grain') then DispName := 'Grain'
      else if SameText(EffName, 'vignette') then DispName := 'Vignette'
      else DispName := 'Deband';
    end
    else
    begin
      if IsLight then
      begin
        ChipBg     := RGBToColor(243, 232, 255);
        ChipBorder := RGBToColor(168, 85, 247);
      end
      else
      begin
        ChipBg     := RGBToColor(36, 20, 48);
        ChipBorder := RGBToColor(115, 55, 165);
      end;
      DotColor := RGBToColor(168, 85, 247); // purple
      DispName := VkPostStripFxPrefix(EffName);
      if StartsText('fx_', EffName) and IsVkPostBuiltInEffect(DispName) then
        DispName := UpperCase(DispName) + ' (FX)';
    end;

    TextClr := IfThen(IsLight, LightTextColor, clWhite);
    ArrowClr := IfThen(IsLight, RGBToColor(90, 100, 120), RGBToColor(140, 150, 170));
    CloseClr := IfThen(IsLight, RGBToColor(185, 28, 28), RGBToColor(200, 90, 90));

    PB.Canvas.Font.Name := UI_FONT_FAMILY;
    PB.Canvas.Font.Size := 9;
    PB.Canvas.Font.Style := [fsBold];
    TextW := PB.Canvas.TextWidth(DispName);
    TextH := PB.Canvas.TextHeight(DispName);

    ChipW := 6 + 8 + 5 + TextW + 6 + BtnW + 6;
    if HasLeft then Inc(ChipW, BtnW + 2);
    if HasRight then Inc(ChipW, BtnW + 2);

    R := Rect(CurX, (PB.Height - ChipH) div 2, CurX + ChipW, (PB.Height - ChipH) div 2 + ChipH);
    FChipHits[i].Rect := R;

    // Chip background & rounded outline
    PB.Canvas.Brush.Color := ChipBg;
    PB.Canvas.Pen.Color := ChipBorder;
    PB.Canvas.Pen.Width := 1;
    PB.Canvas.RoundRect(R.Left, R.Top, R.Right, R.Bottom, 8, 8);

    LeftPad := R.Left + 6;

    // Left move button
    if HasLeft then
    begin
      FChipHits[i].LeftBtnRect := Rect(LeftPad, R.Top + 3, LeftPad + BtnW, R.Bottom - 3);
      PB.Canvas.Font.Size := 6;
      PB.Canvas.Font.Style := [fsBold];
      if (FHoverChipIdx = i) and (FHoverBtn = vphLeft) then
        PB.Canvas.Font.Color := TextClr
      else
        PB.Canvas.Font.Color := ArrowClr;
      PB.Canvas.Brush.Style := bsClear;
      PB.Canvas.TextOut(LeftPad + 2, R.Top + (ChipH - PB.Canvas.TextHeight('❮')) div 2, '❮');
      Inc(LeftPad, BtnW + 2);
    end
    else
      FChipHits[i].LeftBtnRect := Rect(0, 0, 0, 0);

    // Category dot
    PB.Canvas.Brush.Color := DotColor;
    PB.Canvas.Pen.Color := DotColor;
    PB.Canvas.Ellipse(LeftPad, R.Top + (ChipH - 6) div 2, LeftPad + 6, R.Top + (ChipH - 6) div 2 + 6);
    Inc(LeftPad, 6 + 5);

    // Name
    PB.Canvas.Font.Size := 9;
    PB.Canvas.Font.Style := [fsBold];
    PB.Canvas.Font.Color := TextClr;
    PB.Canvas.Brush.Style := bsClear;
    PB.Canvas.TextOut(LeftPad, R.Top + (ChipH - TextH) div 2, DispName);
    Inc(LeftPad, TextW + 6);

    // Right move button
    if HasRight then
    begin
      FChipHits[i].RightBtnRect := Rect(LeftPad, R.Top + 3, LeftPad + BtnW, R.Bottom - 3);
      PB.Canvas.Font.Size := 6;
      PB.Canvas.Font.Style := [fsBold];
      if (FHoverChipIdx = i) and (FHoverBtn = vphRight) then
        PB.Canvas.Font.Color := TextClr
      else
        PB.Canvas.Font.Color := ArrowClr;
      PB.Canvas.Brush.Style := bsClear;
      PB.Canvas.TextOut(LeftPad + 2, R.Top + (ChipH - PB.Canvas.TextHeight('❯')) div 2, '❯');
      Inc(LeftPad, BtnW + 2);
    end
    else
      FChipHits[i].RightBtnRect := Rect(0, 0, 0, 0);

    // Close button (✕)
    FChipHits[i].CloseBtnRect := Rect(LeftPad, R.Top + 3, LeftPad + BtnW, R.Bottom - 3);
    PB.Canvas.Font.Size := 8;
    PB.Canvas.Font.Style := [fsBold];
    if (FHoverChipIdx = i) and (FHoverBtn = vphClose) then
      PB.Canvas.Font.Color := RGBToColor(255, 80, 80)
    else
      PB.Canvas.Font.Color := CloseClr;
    PB.Canvas.Brush.Style := bsClear;
    PB.Canvas.TextOut(LeftPad + 2, R.Top + (ChipH - PB.Canvas.TextHeight('✕')) div 2, '✕');

    // Advance X
    CurX := R.Right + 6;

    // Connector arrow to next chip
    if i < TotalChips - 1 then
    begin
      PB.Canvas.Font.Size := 13;
      PB.Canvas.Font.Style := [fsBold];
      PB.Canvas.Font.Color := IfThen(IsLight, RGBToColor(110, 120, 140), RGBToColor(130, 145, 175));
      PB.Canvas.Brush.Style := bsClear;
      PB.Canvas.TextOut(CurX + 2, R.Top + (ChipH - PB.Canvas.TextHeight('→')) div 2, '→');
      Inc(CurX, 22);
    end;
  end;

  // Insertion indicator line while dragging
  if (FDragIdx >= 0) and (FDragIdx < Length(FChipHits)) then
  begin
    PB.Canvas.Pen.Color := RGBToColor(59, 130, 246);
    PB.Canvas.Pen.Width := 2;
    PB.Canvas.Line(FDragCurrentX, (PB.Height - ChipH) div 2 - 2, FDragCurrentX, (PB.Height - ChipH) div 2 + ChipH + 2);
  end;
end;

procedure TVkPostTabHelper.PipelinePBMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  i: Integer;
begin
  if Button <> mbLeft then Exit;
  for i := 0 to High(FChipHits) do
  begin
    if PtInRect(FChipHits[i].CloseBtnRect, Point(X, Y)) then
    begin
      DisablePipelineEffect(FPipelineEffects[i]);
      Exit;
    end;
    if PtInRect(FChipHits[i].LeftBtnRect, Point(X, Y)) then
    begin
      MovePipelineEffect(i, i - 1);
      Exit;
    end;
    if PtInRect(FChipHits[i].RightBtnRect, Point(X, Y)) then
    begin
      MovePipelineEffect(i, i + 1);
      Exit;
    end;
    if PtInRect(FChipHits[i].Rect, Point(X, Y)) then
    begin
      FDragIdx := i;
      FDragStartX := X;
      FDragCurrentX := X;
      Exit;
    end;
  end;
end;

procedure TVkPostTabHelper.PipelinePBMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  PB: TPaintBox;
  i, OldHoverIdx, NewHoverIdx: Integer;
  OldHoverBtn, NewHoverBtn: TVkPostHoverBtn;
begin
  PB := Sender as TPaintBox;

  if FDragIdx >= 0 then
  begin
    FDragCurrentX := X;
    if Assigned(FPipelineSB) and FPipelineSB.Visible then
    begin
      if (X < 30) and (FPipelineScrollPos > 0) then
      begin
        Dec(FPipelineScrollPos, 15);
        if FPipelineScrollPos < 0 then FPipelineScrollPos := 0;
        FPipelineSB.Position := FPipelineScrollPos;
      end
      else if (X > PB.Width - 30) and (FPipelineScrollPos < FPipelineSB.Max) then
      begin
        Inc(FPipelineScrollPos, 15);
        if FPipelineScrollPos > FPipelineSB.Max then FPipelineScrollPos := FPipelineSB.Max;
        FPipelineSB.Position := FPipelineScrollPos;
      end;
    end;
    PB.Cursor := crSizeWE;
    PB.Invalidate;
    Exit;
  end;

  OldHoverIdx := FHoverChipIdx;
  OldHoverBtn := FHoverBtn;
  NewHoverIdx := -1;
  NewHoverBtn := vphNone;

  for i := 0 to High(FChipHits) do
  begin
    if PtInRect(FChipHits[i].CloseBtnRect, Point(X, Y)) then
    begin
      NewHoverIdx := i;
      NewHoverBtn := vphClose;
      Break;
    end
    else if PtInRect(FChipHits[i].LeftBtnRect, Point(X, Y)) then
    begin
      NewHoverIdx := i;
      NewHoverBtn := vphLeft;
      Break;
    end
    else if PtInRect(FChipHits[i].RightBtnRect, Point(X, Y)) then
    begin
      NewHoverIdx := i;
      NewHoverBtn := vphRight;
      Break;
    end
    else if PtInRect(FChipHits[i].Rect, Point(X, Y)) then
    begin
      NewHoverIdx := i;
      NewHoverBtn := vphChip;
      Break;
    end;
  end;

  if (NewHoverIdx <> OldHoverIdx) or (NewHoverBtn <> OldHoverBtn) then
  begin
    FHoverChipIdx := NewHoverIdx;
    FHoverBtn := NewHoverBtn;
    if NewHoverBtn in [vphLeft, vphRight, vphClose] then
      PB.Cursor := crHandPoint
    else
      PB.Cursor := crDefault;
    PB.Invalidate;
  end;
end;

procedure TVkPostTabHelper.PipelinePBMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  PB: TPaintBox;
  i, TargetIdx, MidX: Integer;
begin
  if Button <> mbLeft then Exit;
  PB := Sender as TPaintBox;

  if FDragIdx >= 0 then
  begin
    TargetIdx := FDragIdx;
    for i := 0 to High(FChipHits) do
    begin
      MidX := (FChipHits[i].Rect.Left + FChipHits[i].Rect.Right) div 2;
      if (i < FDragIdx) and (X < MidX) then
      begin
        TargetIdx := i;
        Break;
      end
      else if (i > FDragIdx) and (X > MidX) then
        TargetIdx := i;
    end;

    if (TargetIdx >= 0) and (TargetIdx < FPipelineEffects.Count) and (TargetIdx <> FDragIdx) then
      MovePipelineEffect(FDragIdx, TargetIdx);

    FDragIdx := -1;
    PB.Cursor := crDefault;
    PB.Invalidate;
  end;
end;

procedure TVkPostTabHelper.PipelinePBMouseLeave(Sender: TObject);
begin
  if (FHoverChipIdx <> -1) or (FHoverBtn <> vphNone) then
  begin
    FHoverChipIdx := -1;
    FHoverBtn := vphNone;
    if Assigned(FPipelinePB) then
      FPipelinePB.Invalidate;
  end;
end;

procedure TVkPostTabHelper.PipelinePBMouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
var
  MaxScroll: Integer;
begin
  if not Assigned(FPipelineSB) or not FPipelineSB.Visible then Exit;
  MaxScroll := FPipelineSB.Max;
  if WheelDelta > 0 then
    Dec(FPipelineScrollPos, 32)
  else
    Inc(FPipelineScrollPos, 32);
  if FPipelineScrollPos < 0 then FPipelineScrollPos := 0;
  if FPipelineScrollPos > MaxScroll then FPipelineScrollPos := MaxScroll;
  FPipelineSB.Position := FPipelineScrollPos;
  if Assigned(FPipelinePB) then
    FPipelinePB.Invalidate;
  Handled := True;
end;

procedure TVkPostTabHelper.PipelineSBScroll(Sender: TObject; ScrollCode: TScrollCode; var ScrollPos: Integer);
begin
  FPipelineScrollPos := ScrollPos;
  if Assigned(FPipelinePB) then
    FPipelinePB.Invalidate;
end;

procedure TVkPostTabHelper.PopulateAvailableShaders;
var
  ShadersDir: string;
  Files: TStringList;
  i: Integer;
begin
  ClearFxUniformCache;
  FAllFxRelPaths.Clear;
  ShadersDir := GetShadersRootDir;
  if DirectoryExists(ShadersDir) then
  begin
    Files := FindAllFiles(ShadersDir, '*.fx', True);
    try
      Files.Sort;
      for i := 0 to Files.Count - 1 do
        FAllFxRelPaths.Add(ExtractRelativePath(IncludeTrailingPathDelimiter(ShadersDir), Files[i]));
    finally
      Files.Free;
    end;
  end;
  if (FSelectedFxRelPath = '') and (FAllFxRelPaths.Count > 0) then
    FSelectedFxRelPath := FAllFxRelPaths[0];
  RebuildFxShaderList;
  RebuildUniformControls;
end;

procedure TVkPostTabHelper.RebuildFxShaderList;
var
  i, Y, RowW: Integer;
  FilterTxt, Rel, BaseName: string;
  Row: TPanel;
  Sw: TToggleSwitch;
  Lbl: TLabel;
  IsSel, IsOn: Boolean;
begin
  if not Assigned(FFxListScroll) then Exit;
  FFxListScroll.DisableAutoSizing;
  try
    while FFxListScroll.ControlCount > 0 do
      FFxListScroll.Controls[0].Free;

    FilterTxt := LowerCase(Trim(FFxFilterEdit.Text));
    RowW := Max(140, FFxListScroll.Width - 20);
    Y := 4;
    for i := 0 to FAllFxRelPaths.Count - 1 do
    begin
      Rel := FAllFxRelPaths[i];
      if (FilterTxt <> '') and (Pos(FilterTxt, LowerCase(Rel)) = 0) then Continue;
      BaseName := ChangeFileExt(ExtractFileName(Rel), '');
      IsOn := IsFxShaderOn(BaseName);
      IsSel := SameText(Rel, FSelectedFxRelPath);

      Row := TPanel.Create(FFxListScroll);
      Row.Parent := FFxListScroll;
      Row.SetBounds(4, Y, RowW, 30);
      Row.BevelOuter := bvNone;
      Row.Caption := '';
      Row.Tag := i;
      Row.Cursor := crHandPoint;
      if IsSel then
        Row.Color := IfThen(CurrentTheme = tmLight, RGBToColor(224, 242, 254), RGBToColor(26, 48, 68))
      else
        Row.Color := ThemeDrawerBg;
      Row.OnClick := @OnFxRowClick;

      Sw := MkSwitch(Row, 6, 5, IsOn, i);
      Sw.OnChange := @OnFxSwitchChange;

      Lbl := MkLbl(Row, Rel, 46, 7, not (IsSel or IsOn), IsSel);
      Lbl.Tag := i;
      Lbl.Cursor := crHandPoint;
      Lbl.OnClick := @OnFxRowClick;

      Inc(Y, 32);
    end;
  finally
    FFxListScroll.EnableAutoSizing;
  end;
  UpdateReshadeTabBadge;
end;

procedure TVkPostTabHelper.UpdateFxRowSelectionVisuals;
var
  i, j, Idx: Integer;
  Row: TPanel;
  C: TControl;
  Rel, BaseName: string;
  IsSel, IsOn: Boolean;
  PrevLoading: Boolean;
begin
  if not Assigned(FFxListScroll) then Exit;
  PrevLoading := FLoading;
  FLoading := True;
  try
    for i := 0 to FFxListScroll.ControlCount - 1 do
    begin
      if not (FFxListScroll.Controls[i] is TPanel) then Continue;
      Row := TPanel(FFxListScroll.Controls[i]);
      Idx := Row.Tag;
      if (Idx < 0) or (Idx >= FAllFxRelPaths.Count) then Continue;
      Rel := FAllFxRelPaths[Idx];
      BaseName := ChangeFileExt(ExtractFileName(Rel), '');
      IsOn := IsFxShaderOn(BaseName);
      IsSel := SameText(Rel, FSelectedFxRelPath);

      if IsSel then
        Row.Color := IfThen(CurrentTheme = tmLight, RGBToColor(224, 242, 254), RGBToColor(26, 48, 68))
      else
        Row.Color := ThemeDrawerBg;

      for j := 0 to Row.ControlCount - 1 do
      begin
        C := Row.Controls[j];
        if C is TToggleSwitch then
          TToggleSwitch(C).Checked := IsOn
        else if C is TLabel then
        begin
          if IsSel or IsOn then
            TLabel(C).Font.Color := ThemeTextPrimary
          else
            TLabel(C).Font.Color := ThemeTextMuted;
          if IsSel then
            TLabel(C).Font.Style := [fsBold]
          else
            TLabel(C).Font.Style := [];
        end;
      end;
    end;
  finally
    FLoading := PrevLoading;
  end;
end;

procedure TVkPostTabHelper.RebuildUniformControls;
var
  i, ch, Y, PaneW, ScaleInt: Integer;
  CurStr, BaseName, FullFxPath, SavedTech: string;
  FS: TFormatSettings;
  U: TVkPostFxUniform;
  Techs: TStringArray;
  ValFloat: Double;
  ValBool: Boolean;
  ValInt: Integer;
  VecParts: TStringList;
  Sw: TToggleSwitch;
  Bar: TTrackBar;
  Cmb: TComboBox;
  ValLbl: TLabel;
begin
  if not Assigned(FShaderUniformsBox) then Exit;
  FRebuildingUniforms := True;
  FTechniqueCombo := nil;
  FShaderUniformsBox.DisableAutoSizing;
  try
    while FShaderUniformsBox.ControlCount > 0 do
      FShaderUniformsBox.Controls[0].Free;

    SetLength(FCurrentUniforms, 0);
    if FSelectedFxRelPath = '' then
    begin
      FFxRightHeaderLbl.Caption := 'Shader Settings';
      MkLbl(FShaderUniformsBox, 'Select a .fx shader on the left to tune its parameters.', 10, 12, True);
      Exit;
    end;

    BaseName := ExtractFileName(FSelectedFxRelPath);
    FFxRightHeaderLbl.Caption := 'Shader Settings: ' + BaseName;
    FFxRightHeaderLbl.Hint := FFxRightHeaderLbl.Caption;
    FullFxPath := IncludeTrailingPathDelimiter(GetShadersRootDir) + FSelectedFxRelPath;
    Techs := ParseReshadeFxTechniques(FullFxPath);
    FCurrentUniforms := GetCachedFxUniforms(FSelectedFxRelPath);

    FS := DefaultFormatSettings;
    FS.DecimalSeparator := '.';
    if FShaderUniformsBox.Width > 160 then
      FLastUniformPaneW := FShaderUniformsBox.Width - 22;
    PaneW := Max(140, FLastUniformPaneW);
    Y := 8;

    if Length(Techs) > 1 then
    begin
      MkLbl(FShaderUniformsBox, 'Technique', 10, Y + 4, False, True);
      FTechniqueCombo := TComboBox.Create(FShaderUniformsBox);
      FTechniqueCombo.Parent := FShaderUniformsBox;
      FTechniqueCombo.Style := csDropDownList;
      FTechniqueCombo.Items.Add('(Default / First)');
      for i := 0 to High(Techs) do
        FTechniqueCombo.Items.Add(Techs[i]);
      SavedTech := Trim(FSelectedFxTechniques.Values[FSelectedFxRelPath]);
      if SavedTech <> '' then
      begin
        i := FTechniqueCombo.Items.IndexOf(SavedTech);
        FTechniqueCombo.ItemIndex := IfThen(i > 0, i, 0);
      end
      else
        FTechniqueCombo.ItemIndex := 0;
      FTechniqueCombo.SetBounds(Max(110, PaneW - 190), Y, Min(184, Max(110, PaneW - 106)), LAYOUT_COMBO_HEIGHT);
      StyleInputControl(FTechniqueCombo);
      FTechniqueCombo.OnChange := @OnTechniqueComboChange;
      Inc(Y, 34);
    end;

    if Length(FCurrentUniforms) = 0 then
    begin
      MkLbl(FShaderUniformsBox, 'No configurable uniforms declared in this shader.', 10, Y + 4, True);
      FUniformPreviewLbl.Caption := 'vkPost.conf: (no editable uniforms)';
      Exit;
    end;

    for i := 0 to High(FCurrentUniforms) do
    begin
      U := FCurrentUniforms[i];
      CurStr := Trim(FUniformOverrides.Values[U.Key]);

      case U.Kind of
        ufkBool:
        begin
          if CurStr <> '' then
            ValBool := SameText(CurStr, 'true') or (CurStr = '1')
          else
            ValBool := U.DefaultBool;
          MkLbl(FShaderUniformsBox, U.ULabel, 10, Y + 2, False);
          Sw := MkSwitch(FShaderUniformsBox, Max(120, PaneW - 40), Y, ValBool, i);
          Sw.Hint := U.Tooltip; Sw.ShowHint := (U.Tooltip <> '');
          Sw.OnChange := @OnDynamicUniformChange;
          Inc(Y, 30);
        end;

        ufkCombo:
        begin
          if CurStr <> '' then ValInt := StrToIntDef(CurStr, U.DefaultInt)
          else ValInt := U.DefaultInt;
          MkLbl(FShaderUniformsBox, U.ULabel, 10, Y + 4, False);
          Cmb := TComboBox.Create(FShaderUniformsBox);
          Cmb.Parent := FShaderUniformsBox;
          Cmb.Style := csDropDownList;
          for ch := 0 to High(U.ComboItems) do Cmb.Items.Add(U.ComboItems[ch]);
          if (ValInt >= 0) and (ValInt < Cmb.Items.Count) then Cmb.ItemIndex := ValInt;
          Cmb.SetBounds(Max(110, PaneW - 150), Y, Min(146, Max(90, PaneW - 116)), LAYOUT_COMBO_HEIGHT);
          Cmb.Tag := i;
          Cmb.Hint := U.Tooltip; Cmb.ShowHint := (U.Tooltip <> '');
          StyleInputControl(Cmb);
          Cmb.OnChange := @OnDynamicUniformChange;
          Inc(Y, 34);
        end;

        ufkFloat, ufkInt:
        begin
          if U.Kind = ufkInt then
          begin
            if CurStr <> '' then ValFloat := StrToIntDef(CurStr, U.DefaultInt)
            else ValFloat := U.DefaultInt;
            ScaleInt := 1;
          end
          else
          begin
            if CurStr <> '' then ValFloat := StrToFloatDef(CurStr, U.DefaultFloat, FS)
            else ValFloat := U.DefaultFloat;
            if U.StepVal < 0.01 then ScaleInt := 1000 else ScaleInt := 100;
          end;
          MkLbl(FShaderUniformsBox, U.ULabel, 10, Y, False);
          if U.Kind = ufkInt then
            ValLbl := MkAccentVal(FShaderUniformsBox, IntToStr(Round(ValFloat)), Max(80, PaneW - 54), Y, 50)
          else if ScaleInt = 1000 then
            ValLbl := MkAccentVal(FShaderUniformsBox, FloatToStrF(ValFloat, ffFixed, 4, 3, FS), Max(80, PaneW - 54), Y, 50)
          else
            ValLbl := MkAccentVal(FShaderUniformsBox, FloatToStrF(ValFloat, ffFixed, 4, 2, FS), Max(80, PaneW - 54), Y, 50);
          Bar := MkSlider(FShaderUniformsBox, 8, Y + 18, Max(100, PaneW - 14),
            Round(U.MinVal * ScaleInt), Round(U.MaxVal * ScaleInt), Round(ValFloat * ScaleInt), i * 10);
          Bar.Hint := U.Tooltip; Bar.ShowHint := (U.Tooltip <> '');
          Bar.OnChange := @OnDynamicUniformChange;
          Bar.HelpContext := PtrInt(ValLbl);
          Inc(Y, 48);
        end;

        ufkFloat2, ufkFloat3:
        begin
          MkLbl(FShaderUniformsBox, U.ULabel, 10, Y, False);
          Inc(Y, 20);
          VecParts := TStringList.Create;
          try
            VecParts.Delimiter := ',';
            VecParts.StrictDelimiter := True;
            VecParts.DelimitedText := CurStr;
            for ch := 0 to IfThen(U.Kind = ufkFloat2, 1, 2) do
            begin
              if ch < VecParts.Count then
                ValFloat := StrToFloatDef(Trim(VecParts[ch]), U.DefaultVec[ch], FS)
              else
                ValFloat := U.DefaultVec[ch];
              MkLbl(FShaderUniformsBox, Copy('RGB', ch + 1, 1), 16, Y + 2, False, True);
              Bar := MkSlider(FShaderUniformsBox, 36, Y, Max(80, PaneW - 92), Round(U.MinVal * 100), Round(U.MaxVal * 100), Round(ValFloat * 100), i * 10 + ch + 1);
              ValLbl := MkAccentVal(FShaderUniformsBox, FloatToStrF(ValFloat, ffFixed, 4, 2, FS), Max(120, PaneW - 52), Y + 2, 48);
              Bar.HelpContext := PtrInt(ValLbl);
              Bar.OnChange := @OnDynamicUniformChange;
              Inc(Y, 26);
            end;
          finally
            VecParts.Free;
          end;
          Inc(Y, 6);
        end;
      end;
    end;
    FUniformPreviewLbl.Caption := Format('vkPost.conf: %d configurable uniform(s)', [Length(FCurrentUniforms)]);
  finally
    FShaderUniformsBox.EnableAutoSizing;
    FRebuildingUniforms := False;
  end;
end;

procedure TVkPostTabHelper.UpdateBuiltinReadouts;
var
  FS: TFormatSettings;
begin
  FS := DefaultFormatSettings;
  FS.DecimalSeparator := '.';
  if Assigned(FCasSharpVal) then FCasSharpVal.Caption := FloatToStrF(FCasSharpBar.Position / 100.0, ffFixed, 4, 2, FS);
  if Assigned(FCasHaloVal) then FCasHaloVal.Caption := FloatToStrF(FCasHaloBar.Position / 100.0, ffFixed, 4, 2, FS);
  if Assigned(FCasDenVal) then FCasDenVal.Caption := FloatToStrF(FCasDenBar.Position / 100.0, ffFixed, 4, 2, FS);
  if Assigned(FRcasSharpVal) then FRcasSharpVal.Caption := FloatToStrF(FRcasSharpBar.Position / 100.0, ffFixed, 4, 2, FS);
  if Assigned(FDlsSharpVal) then FDlsSharpVal.Caption := FloatToStrF(FDlsSharpBar.Position / 100.0, ffFixed, 4, 2, FS);
  if Assigned(FDlsDenVal) then FDlsDenVal.Caption := FloatToStrF(FDlsDenBar.Position / 100.0, ffFixed, 4, 2, FS);
  if Assigned(FFxaaSubpixVal) then FFxaaSubpixVal.Caption := FloatToStrF(FFxaaSubpixBar.Position / 100.0, ffFixed, 4, 2, FS);
  if Assigned(FSmaaThreshVal) then FSmaaThreshVal.Caption := FloatToStrF(FSmaaThreshBar.Position / 100.0, ffFixed, 4, 2, FS);
  if Assigned(FDebandRangeVal) then FDebandRangeVal.Caption := FloatToStrF(FDebandRangeBar.Position * 1.0, ffFixed, 4, 1, FS);
  if Assigned(FColorBriVal) then FColorBriVal.Caption := FloatToStrF(FColorBriBar.Position / 100.0, ffFixed, 4, 2, FS);
  if Assigned(FColorConVal) then FColorConVal.Caption := FloatToStrF(FColorConBar.Position / 100.0, ffFixed, 4, 2, FS);
  if Assigned(FColorGamVal) then FColorGamVal.Caption := FloatToStrF(FColorGamBar.Position / 100.0, ffFixed, 4, 2, FS);
  if Assigned(FColorSatVal) then FColorSatVal.Caption := FloatToStrF(FColorSatBar.Position / 100.0, ffFixed, 4, 2, FS);
  if Assigned(FColorVibVal) then FColorVibVal.Caption := FloatToStrF(FColorVibBar.Position / 100.0, ffFixed, 4, 2, FS);
  if Assigned(FColorTmpVal) then FColorTmpVal.Caption := FloatToStrF(FColorTmpBar.Position / 100.0, ffFixed, 4, 2, FS);
  if Assigned(FGrainIntVal) then FGrainIntVal.Caption := FloatToStrF(FGrainIntBar.Position / 100.0, ffFixed, 4, 2, FS);
  if Assigned(FGrainSizeVal) then FGrainSizeVal.Caption := FloatToStrF(FGrainSizeBar.Position / 10.0, ffFixed, 4, 2, FS);
  if Assigned(FVignetteStrVal) then FVignetteStrVal.Caption := FloatToStrF(FVignetteStrBar.Position / 100.0, ffFixed, 4, 2, FS);
  if Assigned(FVignetteRadVal) then FVignetteRadVal.Caption := FloatToStrF(FVignetteRadBar.Position / 100.0, ffFixed, 4, 2, FS);
  if Assigned(FVignetteSoftVal) then FVignetteSoftVal.Caption := FloatToStrF(FVignetteSoftBar.Position / 100.0, ffFixed, 4, 2, FS);
  if Assigned(FSplitPosVal) then FSplitPosVal.Caption := FloatToStrF(FSplitPosBar.Position / 100.0, ffFixed, 4, 2, FS);
end;

procedure TVkPostTabHelper.SyncPipelineFromToggles;
var
  i, EqPos: Integer;
  CustomKey: string;
begin
  FPipelineEffects.Clear;
  if FCasSwitch.Checked then FPipelineEffects.Add('cas');
  if FRcasSwitch.Checked then FPipelineEffects.Add('rcas');
  if FDlsSwitch.Checked then FPipelineEffects.Add('dls');
  if FFxaaSwitch.Checked then FPipelineEffects.Add('fxaa');
  if FSmaaSwitch.Checked then FPipelineEffects.Add('smaa');
  if FDebandSwitch.Checked then FPipelineEffects.Add('deband');
  if FColorSwitch.Checked then FPipelineEffects.Add('color');
  if FGrainSwitch.Checked then FPipelineEffects.Add('grain');
  if FVignetteSwitch.Checked then FPipelineEffects.Add('vignette');
  if FLutSwitch.Checked and (Trim(FLutFileEdit.Text) <> '') then FPipelineEffects.Add('lut');
  for i := 0 to FEnabledFxRelPaths.Count - 1 do
    FPipelineEffects.Add(VkPostFxEffectKey(ChangeFileExt(ExtractFileName(FEnabledFxRelPaths[i]), '')));
  for i := 0 to FCustomFxDefinitions.Count - 1 do
  begin
    EqPos := Pos('=', FCustomFxDefinitions[i]);
    if EqPos > 0 then
      CustomKey := Trim(Copy(FCustomFxDefinitions[i], 1, EqPos - 1))
    else
      CustomKey := ChangeFileExt(ExtractFileName(FCustomFxDefinitions[i]), '');
    if CustomKey <> '' then
      FPipelineEffects.Add(CustomKey);
  end;
  RebuildPipelineChips;
end;

procedure TVkPostTabHelper.LoadConfig;
var
  S: TVkPostSettings;
  CfgFile, FxEntry, FxName, FxVal, TechName, PathPart: string;
  i, j, EqPos, AtPos, SlashPos: Integer;
  SavedFx, SavedUni, SavedPipe, SavedPresets: TStrings;
begin
  if not Assigned(FSubTabs) then Exit;
  FLoading := True;
  SavedFx := TStringList.Create;
  SavedUni := TStringList.Create;
  SavedPipe := TStringList.Create;
  SavedPresets := TStringList.Create;
  try
    InitDefaultVkPostSettings(S);
    S.ReshadeEffects := SavedFx;
    S.ReshadeUniforms := SavedUni;
    S.PipelineEffects := SavedPipe;
    S.PresetsRaw := SavedPresets;
    CfgFile := GetEffectiveCfgFile;
    if FileExists(CfgFile) then
      LoadVkPostConfig(CfgFile, S);

    FToggleKeyVal := S.ToggleKey;
    SyncHotkeyButton(FToggleKeyBtn, FToggleKeyVal);
    FToggleModeCombo.ItemIndex := IfThen(SameText(S.ToggleMode, 'hold'), 1, 0);
    FEnableOnLaunchSwitch.Checked := S.EnableOnLaunch;
    FReloadOnChangeSwitch.Checked := S.ReloadOnConfigChange;
    FRemoteControlSwitch.Checked := S.RemoteControl;
    FShaderCacheSwitch.Checked := S.ShaderCache;
    FReloadKeyVal := S.ReloadKey;
    SyncHotkeyButton(FReloadKeyBtn, FReloadKeyVal);
    FSplitKeyVal := S.SplitKey;
    SyncHotkeyButton(FSplitKeyBtn, FSplitKeyVal);
    FSplitPosBar.Position := EnsureRange(Round(S.SplitPosition * 100), 0, 100);
    FSplitOnLaunchSwitch.Checked := S.SplitViewOnLaunch;
    FScreenshotKeyVal := S.ScreenshotKey;
    SyncHotkeyButton(FScreenshotKeyBtn, FScreenshotKeyVal);
    FScreenshotDirEdit.Text := S.ScreenshotDir;
    FScreenshotOrigSwitch.Checked := S.ScreenshotOriginal;
    FPresetKeyEdit.Text := S.PresetKey;
    FDefaultPresetEdit.Text := S.DefaultPreset;

    FOsdSwitch.Checked := S.OsdEnabled;
    FOsdOnLaunchSwitch.Checked := S.OsdOnLaunch;
    FOsdTimingsSwitch.Checked := S.ShowTimings;
    FTimingsKeyVal := S.TimingsKey;
    SyncHotkeyButton(FTimingsKeyBtn, FTimingsKeyVal);
    i := FOsdPosCombo.Items.IndexOf(S.OsdPosition);
    FOsdPosCombo.ItemIndex := IfThen(i >= 0, i, 0);
    FOsdDurationEdit.Value := S.OsdDuration;
    FOsdScaleSpin.Value := S.OsdScale;
    FBypassSwitch.Checked := S.Bypass;
    FBypassAppsEdit.Text := S.BypassApps;

    FCasSwitch.Checked := S.CasEnabled;
    FCasSharpBar.Position := EnsureRange(Round(S.CasSharpness * 100), -100, 300);
    FCasHaloBar.Position := EnsureRange(Round(S.CasAntiHalo * 100), 0, 100);
    FCasDenBar.Position := EnsureRange(Round(S.CasDenoise * 100), 0, 100);
    FCasLumaSwitch.Checked := S.CasLumaOnly;

    FRcasSwitch.Checked := S.RcasEnabled;
    FRcasSharpBar.Position := EnsureRange(Round(S.RcasSharpness * 100), 0, 100);
    FRcasDenoiseSwitch.Checked := S.RcasDenoise;

    FDlsSwitch.Checked := S.DlsEnabled;
    FDlsSharpBar.Position := EnsureRange(Round(S.DlsSharpness * 100), 0, 100);
    FDlsDenBar.Position := EnsureRange(Round(S.DlsDenoise * 100), 0, 100);

    FFxaaSwitch.Checked := S.FxaaEnabled;
    FFxaaSubpixBar.Position := EnsureRange(Round(S.FxaaQualitySubpix * 100), 0, 100);
    FFxaaEdgeEdit.Value := S.FxaaQualityEdgeThreshold;
    FFxaaEdgeMinEdit.Value := S.FxaaQualityEdgeThresholdMin;

    FSmaaSwitch.Checked := S.SmaaEnabled;
    i := FSmaaEdgeCombo.Items.IndexOf(S.SmaaEdgeDetection);
    FSmaaEdgeCombo.ItemIndex := IfThen(i >= 0, i, 1);
    FSmaaThreshBar.Position := EnsureRange(Round(S.SmaaThreshold * 100), 0, 50);
    FSmaaDepthThreshEdit.Value := S.SmaaDepthThreshold;
    FSmaaStepsSpin.Value := S.SmaaMaxSearchSteps;
    FSmaaDiagSpin.Value := S.SmaaMaxSearchStepsDiag;
    FSmaaCornerSpin.Value := S.SmaaCornerRounding;

    FDebandSwitch.Checked := S.DebandEnabled;
    FDebandRangeBar.Position := EnsureRange(Round(S.DebandRange), 1, 64);
    FDebandIterSpin.Value := S.DebandIterations;
    FDebandAvgEdit.Value := S.DebandAvgdiff;
    FDebandMaxEdit.Value := S.DebandMaxdiff;
    FDebandMidEdit.Value := S.DebandMiddiff;

    FColorSwitch.Checked := S.ColorEnabled;
    FColorBriBar.Position := EnsureRange(Round(S.ColorBrightness * 100), -100, 100);
    FColorConBar.Position := EnsureRange(Round(S.ColorContrast * 100), 0, 200);
    FColorGamBar.Position := EnsureRange(Round(S.ColorGamma * 100), 10, 400);
    FColorSatBar.Position := EnsureRange(Round(S.ColorSaturation * 100), 0, 200);
    FColorVibBar.Position := EnsureRange(Round(S.ColorVibrance * 100), -100, 100);
    FColorTmpBar.Position := EnsureRange(Round(S.ColorTemperature * 100), -100, 100);

    FGrainSwitch.Checked := S.GrainEnabled;
    FGrainIntBar.Position := EnsureRange(Round(S.GrainIntensity * 100), 0, 100);
    FGrainSizeBar.Position := EnsureRange(Round(S.GrainSize * 10), 10, 40);
    FGrainColoredSwitch.Checked := S.GrainColored;

    FVignetteSwitch.Checked := S.VignetteEnabled;
    FVignetteStrBar.Position := EnsureRange(Round(S.VignetteStrength * 100), 0, 100);
    FVignetteRadBar.Position := EnsureRange(Round(S.VignetteRadius * 100), 0, 100);
    FVignetteSoftBar.Position := EnsureRange(Round(S.VignetteSoftness * 100), 1, 200);

    FLutSwitch.Checked := S.LutEnabled;
    FLutFileEdit.Text := S.LutFile;

    FDepthSwitch.Checked := S.DepthCapture;
    FDepthFlipSwitch.Checked := S.DepthInputIsUpsideDown;
    FDepthRevSwitch.Checked := S.DepthInputIsReverse;
    FDepthLogSwitch.Checked := S.DepthInputIsLogarithmic;
    FDepthMultEdit.Value := S.DepthMultiplier;
    FDepthFarEdit.Value := S.DepthLinearizationFarPlane;
    FBuiltinRows[10].AdvExpanded := S.DepthCapture;

    FIncPathEdit.Text := S.ReshadeIncludePath;
    FTexPathEdit.Text := S.ReshadeTexturePath;
    FReshadeDefinesEdit.Text := S.ReshadeDefines;

    FPresetsRaw.Assign(SavedPresets);
    FUniformOverrides.Clear;
    for i := 0 to SavedUni.Count - 1 do
    begin
      EqPos := Pos('=', SavedUni[i]);
      if EqPos > 0 then
        FUniformOverrides.Values[Trim(Copy(SavedUni[i], 1, EqPos - 1))] :=
          Trim(Copy(SavedUni[i], EqPos + 1, MaxInt));
    end;

    FPipelineEffects.Assign(SavedPipe);
    FEnabledFxRelPaths.Clear;
    FCustomFxDefinitions.Clear;
    FSelectedFxTechniques.Clear;
    for i := 0 to SavedFx.Count - 1 do
    begin
      FxEntry := SavedFx[i];
      j := Pos('=', FxEntry);
      if j > 0 then
      begin
        FxName := Trim(Copy(FxEntry, 1, j - 1));
        FxVal := Trim(Copy(FxEntry, j + 1, MaxInt));
        if (Length(FxVal) >= 2) and (FxVal[1] = '"') and (FxVal[Length(FxVal)] = '"') then
          FxVal := Copy(FxVal, 2, Length(FxVal) - 2);
      end
      else
      begin
        FxName := ChangeFileExt(ExtractFileName(FxEntry), '');
        FxVal := Trim(FxEntry);
      end;
      TechName := '';
      PathPart := FxVal;
      AtPos := Pos('@', FxVal);
      SlashPos := Pos('/', FxVal);
      if (AtPos > 1) and ((SlashPos = 0) or (AtPos < SlashPos)) then
      begin
        TechName := Trim(Copy(FxVal, 1, AtPos - 1));
        PathPart := Trim(Copy(FxVal, AtPos + 1, MaxInt));
      end;
      SetFxShaderByBaseName(VkPostStripFxPrefix(FxName), True);
      if IsFxShaderOn(VkPostStripFxPrefix(FxName)) then
      begin
        if not StartsText('fx_', FxName) then
        begin
          for j := 0 to FPipelineEffects.Count - 1 do
            if SameText(FPipelineEffects[j], FxName) then
              FPipelineEffects[j] := VkPostFxEffectKey(VkPostStripFxPrefix(FxName));
        end;
        if TechName <> '' then
        begin
          for j := 0 to FEnabledFxRelPaths.Count - 1 do
            if SameText(ChangeFileExt(ExtractFileName(FEnabledFxRelPaths[j]), ''), VkPostStripFxPrefix(FxName)) or
               SameText(ExtractFileName(FEnabledFxRelPaths[j]), ExtractFileName(PathPart)) then
            begin
              FSelectedFxTechniques.Values[FEnabledFxRelPaths[j]] := TechName;
              Break;
            end;
        end;
      end
      else
        FCustomFxDefinitions.Add(FxEntry);
    end;

    if FPipelineEffects.Count = 0 then SyncPipelineFromToggles
    else RebuildPipelineChips;

    UpdateBuiltinReadouts;
    RebuildFxShaderList;
    RebuildUniformControls;
    SyncAllRowsExpandedState;
    ReflowBuiltins;
  finally
    SavedFx.Free;
    SavedUni.Free;
    SavedPipe.Free;
    SavedPresets.Free;
    FLoading := False;
  end;
end;

procedure TVkPostTabHelper.SaveConfig;
var
  S: TVkPostSettings;
  ErrMsg, RelPath, BaseName, TechName, FullFxPath: string;
  i: Integer;
begin
  if FLoading or not Assigned(FSubTabs) then Exit;
  InitDefaultVkPostSettings(S);
  S.PostCfgFile := GetEffectiveCfgFile;
  S.PostFolder := ExtractFileDir(S.PostCfgFile);
  S.Version := FVersion;
  S.Channel := FChannel;
  S.ActiveGameName := FActiveGameName;

  S.ToggleKey := Trim(FToggleKeyVal);
  S.ToggleMode := IfThen(FToggleModeCombo.ItemIndex = 1, 'hold', 'press');
  S.EnableOnLaunch := FEnableOnLaunchSwitch.Checked;
  S.ReloadOnConfigChange := FReloadOnChangeSwitch.Checked;
  S.RemoteControl := FRemoteControlSwitch.Checked;
  S.ShaderCache := FShaderCacheSwitch.Checked;
  S.ReloadKey := Trim(FReloadKeyVal);
  S.SplitKey := Trim(FSplitKeyVal);
  S.SplitPosition := FSplitPosBar.Position / 100.0;
  S.SplitViewOnLaunch := FSplitOnLaunchSwitch.Checked;
  S.ScreenshotKey := Trim(FScreenshotKeyVal);
  S.ScreenshotDir := Trim(FScreenshotDirEdit.Text);
  S.ScreenshotOriginal := FScreenshotOrigSwitch.Checked;
  S.PresetKey := Trim(FPresetKeyEdit.Text);
  S.DefaultPreset := Trim(FDefaultPresetEdit.Text);

  S.OsdEnabled := FOsdSwitch.Checked;
  S.OsdOnLaunch := FOsdOnLaunchSwitch.Checked;
  S.ShowTimings := FOsdTimingsSwitch.Checked;
  S.TimingsKey := Trim(FTimingsKeyVal);
  S.OsdPosition := FOsdPosCombo.Text;
  S.OsdDuration := FOsdDurationEdit.Value;
  S.OsdScale := FOsdScaleSpin.Value;
  S.Bypass := FBypassSwitch.Checked;
  S.BypassApps := Trim(FBypassAppsEdit.Text);

  S.CasEnabled := FCasSwitch.Checked;
  S.CasSharpness := FCasSharpBar.Position / 100.0;
  S.CasAntiHalo := FCasHaloBar.Position / 100.0;
  S.CasDenoise := FCasDenBar.Position / 100.0;
  S.CasLumaOnly := FCasLumaSwitch.Checked;

  S.RcasEnabled := FRcasSwitch.Checked;
  S.RcasSharpness := FRcasSharpBar.Position / 100.0;
  S.RcasDenoise := FRcasDenoiseSwitch.Checked;

  S.DlsEnabled := FDlsSwitch.Checked;
  S.DlsSharpness := FDlsSharpBar.Position / 100.0;
  S.DlsDenoise := FDlsDenBar.Position / 100.0;

  S.FxaaEnabled := FFxaaSwitch.Checked;
  S.FxaaQualitySubpix := FFxaaSubpixBar.Position / 100.0;
  S.FxaaQualityEdgeThreshold := FFxaaEdgeEdit.Value;
  S.FxaaQualityEdgeThresholdMin := FFxaaEdgeMinEdit.Value;

  S.SmaaEnabled := FSmaaSwitch.Checked;
  S.SmaaEdgeDetection := FSmaaEdgeCombo.Text;
  S.SmaaThreshold := FSmaaThreshBar.Position / 100.0;
  S.SmaaDepthThreshold := FSmaaDepthThreshEdit.Value;
  S.SmaaMaxSearchSteps := FSmaaStepsSpin.Value;
  S.SmaaMaxSearchStepsDiag := FSmaaDiagSpin.Value;
  S.SmaaCornerRounding := FSmaaCornerSpin.Value;

  S.DebandEnabled := FDebandSwitch.Checked;
  S.DebandRange := FDebandRangeBar.Position;
  S.DebandIterations := FDebandIterSpin.Value;
  S.DebandAvgdiff := FDebandAvgEdit.Value;
  S.DebandMaxdiff := FDebandMaxEdit.Value;
  S.DebandMiddiff := FDebandMidEdit.Value;

  S.ColorEnabled := FColorSwitch.Checked;
  S.ColorBrightness := FColorBriBar.Position / 100.0;
  S.ColorContrast := FColorConBar.Position / 100.0;
  S.ColorGamma := FColorGamBar.Position / 100.0;
  S.ColorSaturation := FColorSatBar.Position / 100.0;
  S.ColorVibrance := FColorVibBar.Position / 100.0;
  S.ColorTemperature := FColorTmpBar.Position / 100.0;

  S.GrainEnabled := FGrainSwitch.Checked;
  S.GrainIntensity := FGrainIntBar.Position / 100.0;
  S.GrainSize := FGrainSizeBar.Position / 10.0;
  S.GrainColored := FGrainColoredSwitch.Checked;

  S.VignetteEnabled := FVignetteSwitch.Checked;
  S.VignetteStrength := FVignetteStrBar.Position / 100.0;
  S.VignetteRadius := FVignetteRadBar.Position / 100.0;
  S.VignetteSoftness := FVignetteSoftBar.Position / 100.0;

  S.LutEnabled := FLutSwitch.Checked;
  S.LutFile := Trim(FLutFileEdit.Text);

  S.DepthCapture := FDepthSwitch.Checked;
  S.DepthInputIsUpsideDown := FDepthFlipSwitch.Checked;
  S.DepthInputIsReverse := FDepthRevSwitch.Checked;
  S.DepthInputIsLogarithmic := FDepthLogSwitch.Checked;
  S.DepthMultiplier := FDepthMultEdit.Value;
  S.DepthLinearizationFarPlane := FDepthFarEdit.Value;

  S.ReshadeIncludePath := Trim(FIncPathEdit.Text);
  S.ReshadeTexturePath := Trim(FTexPathEdit.Text);
  S.ReshadeDefines := Trim(FReshadeDefinesEdit.Text);

  S.ReshadeEffects := TStringList.Create;
  S.ReshadeUniforms := TStringList.Create;
  S.PipelineEffects := TStringList.Create;
  S.PresetsRaw := TStringList.Create;
  try
    for i := 0 to FEnabledFxRelPaths.Count - 1 do
    begin
      RelPath := FEnabledFxRelPaths[i];
      TechName := Trim(FSelectedFxTechniques.Values[RelPath]);
      if TechName <> '' then
      begin
        BaseName := ChangeFileExt(ExtractFileName(RelPath), '');
        FullFxPath := IncludeTrailingPathDelimiter(GetShadersRootDir) + RelPath;
        S.ReshadeEffects.Add(VkPostFxEffectKey(BaseName) + ' = ' + TechName + '@' + FullFxPath);
      end
      else
        S.ReshadeEffects.Add(RelPath);
    end;
    for i := 0 to FCustomFxDefinitions.Count - 1 do
      S.ReshadeEffects.Add(FCustomFxDefinitions[i]);
    for i := 0 to FUniformOverrides.Count - 1 do
      if Trim(FUniformOverrides.ValueFromIndex[i]) <> '' then
        S.ReshadeUniforms.Add(FUniformOverrides.Names[i] + ' = ' + FUniformOverrides.ValueFromIndex[i]);
    S.PipelineEffects.Assign(FPipelineEffects);
    S.PresetsRaw.Assign(FPresetsRaw);
    SaveVkPostConfig(S, ErrMsg);
  finally
    S.ReshadeEffects.Free;
    S.ReshadeUniforms.Free;
    S.PipelineEffects.Free;
    S.PresetsRaw.Free;
  end;
end;

procedure TVkPostTabHelper.OnAnyChange(Sender: TObject);
begin
  if FLoading then Exit;
  UpdateBuiltinReadouts;
  SaveConfig;
end;

procedure TVkPostTabHelper.OnBuiltinSwitchChange(Sender: TObject);
const
  NAMES: array[0..9] of string = ('cas', 'rcas', 'dls', 'fxaa', 'smaa', 'deband', 'color', 'grain', 'vignette', 'lut');
var
  Sw: TToggleSwitch;
begin
  if FLoading or not (Sender is TToggleSwitch) then Exit;
  Sw := TToggleSwitch(Sender);
  if (Sw.Tag >= 0) and (Sw.Tag <= 9) then
  begin
    if Sw.Tag = 6 then
      FBuiltinRows[6].AdvExpanded := Sw.Checked;
    SyncRowExpandedState(Sw.Tag);
    ReflowBuiltins;
    if Sw.Checked then AddToPipeline(NAMES[Sw.Tag])
    else RemoveFromPipeline(NAMES[Sw.Tag]);
    RebuildPipelineChips;
  end;
  SaveConfig;
end;

procedure TVkPostTabHelper.OnDepthSwitchChange(Sender: TObject);
begin
  if FLoading then Exit;
  FBuiltinRows[10].AdvExpanded := FDepthSwitch.Checked;
  SyncRowExpandedState(10);
  ReflowBuiltins;
  SaveConfig;
end;

procedure TVkPostTabHelper.OnAdvToggleClick(Sender: TObject);
var
  Idx: Integer;
begin
  if not (Sender is TBitBtn) then Exit;
  Idx := TBitBtn(Sender).Tag;
  if (Idx < 0) or (Idx > 10) then Exit;
  FBuiltinRows[Idx].AdvExpanded := not FBuiltinRows[Idx].AdvExpanded;
  if Idx = 6 then
    FBuiltinRows[Idx].AdvBtn.Caption := IfThen(FBuiltinRows[Idx].AdvExpanded, 'Hide sliders ▴', 'Show sliders ▾')
  else
    FBuiltinRows[Idx].AdvBtn.Caption := IfThen(FBuiltinRows[Idx].AdvExpanded, 'Advanced ▴', 'Advanced ▾');
  ReflowBuiltins;
end;

procedure TVkPostTabHelper.OnPathsToggleClick(Sender: TObject);
begin
  FPathsExpanded := not FPathsExpanded;
  if Assigned(FPathsToggleBtn) then
    FPathsToggleBtn.Caption := IfThen(FPathsExpanded, 'Paths && Defines ▴', 'Paths && Defines ▾');
  if Assigned(FReshadeSheet) then
    ReflowReshade(FReshadeSheet.ClientWidth, FReshadeSheet.ClientHeight);
end;

procedure TVkPostTabHelper.OnAddPresetClick(Sender: TObject);
var
  Dlg: TOpenDialog;
  PresetKey, ExistingKey: string;
  i, EqPos: Integer;
begin
  Dlg := TOpenDialog.Create(FOwnerForm);
  try
    Dlg.Title := 'Select ReShade Preset (.ini)';
    Dlg.Filter := 'ReShade Presets (*.ini)|*.ini|All Files (*.*)|*.*';
    if Dlg.Execute then
    begin
      PresetKey := 'preset_' + StringReplace(ChangeFileExt(ExtractFileName(Dlg.FileName), ''), ' ', '_', [rfReplaceAll]);
      for i := FCustomFxDefinitions.Count - 1 downto 0 do
      begin
        EqPos := Pos('=', FCustomFxDefinitions[i]);
        if EqPos > 0 then
          ExistingKey := Trim(Copy(FCustomFxDefinitions[i], 1, EqPos - 1))
        else
          ExistingKey := ChangeFileExt(ExtractFileName(FCustomFxDefinitions[i]), '');
        if SameText(ExistingKey, PresetKey) then
          FCustomFxDefinitions.Delete(i);
      end;
      FCustomFxDefinitions.Add(PresetKey + ' = ' + Dlg.FileName);
      AddToPipeline(PresetKey);
      RebuildPipelineChips;
      SaveConfig;
    end;
  finally
    Dlg.Free;
  end;
end;

procedure TVkPostTabHelper.OnTechniqueComboChange(Sender: TObject);
begin
  if FLoading or FRebuildingUniforms or not Assigned(FTechniqueCombo) or (FSelectedFxRelPath = '') then Exit;
  if FTechniqueCombo.ItemIndex <= 0 then
    FSelectedFxTechniques.Values[FSelectedFxRelPath] := ''
  else
    FSelectedFxTechniques.Values[FSelectedFxRelPath] := FTechniqueCombo.Text;
  SaveConfig;
end;

procedure TVkPostTabHelper.OnBrowseLutClick(Sender: TObject);
var
  Dlg: TOpenDialog;
begin
  Dlg := TOpenDialog.Create(FOwnerForm);
  try
    Dlg.Title := 'Select LUT File (.cube / .png)';
    Dlg.Filter := 'LUT Files (*.cube;*.png)|*.cube;*.png|All Files (*.*)|*.*';
    if Dlg.Execute then
    begin
      FLutFileEdit.Text := Dlg.FileName;
      FLutSwitch.Checked := True;
      AddToPipeline('lut');
      RebuildPipelineChips;
      SaveConfig;
    end;
  finally
    Dlg.Free;
  end;
end;

procedure TVkPostTabHelper.OnClearLutClick(Sender: TObject);
begin
  FLutFileEdit.Text := '';
  FLutSwitch.Checked := False;
  RemoveFromPipeline('lut');
  RebuildPipelineChips;
  SaveConfig;
end;

procedure TVkPostTabHelper.OnBrowseScreenshotDirClick(Sender: TObject);
var
  Dlg: TSelectDirectoryDialog;
begin
  Dlg := TSelectDirectoryDialog.Create(FOwnerForm);
  try
    Dlg.Title := 'Select Screenshot Directory';
    if Dlg.Execute then
    begin
      FScreenshotDirEdit.Text := Dlg.FileName;
      SaveConfig;
    end;
  finally
    Dlg.Free;
  end;
end;

procedure TVkPostTabHelper.OnPipeSyncClick(Sender: TObject);
begin
  SyncPipelineFromToggles;
  SaveConfig;
end;

procedure TVkPostTabHelper.OnFxFilterChange(Sender: TObject);
begin
  RebuildFxShaderList;
end;

procedure TVkPostTabHelper.OnFxSwitchChange(Sender: TObject);
var
  Idx: Integer;
  Rel, BaseName, KeyName: string;
  Sw: TToggleSwitch;
  SelChanged: Boolean;
begin
  if FLoading or not (Sender is TToggleSwitch) then Exit;
  Sw := TToggleSwitch(Sender);
  Idx := Sw.Tag;
  if (Idx < 0) or (Idx >= FAllFxRelPaths.Count) then Exit;
  Rel := FAllFxRelPaths[Idx];
  BaseName := ChangeFileExt(ExtractFileName(Rel), '');
  KeyName := VkPostFxEffectKey(BaseName);
  SetFxShaderByBaseName(BaseName, Sw.Checked);
  if Sw.Checked then AddToPipeline(KeyName)
  else RemoveFromPipeline(KeyName);
  SelChanged := not SameText(FSelectedFxRelPath, Rel);
  FSelectedFxRelPath := Rel;
  RebuildPipelineChips;
  UpdateReshadeTabBadge;
  UpdateFxRowSelectionVisuals;
  if SelChanged then
    RebuildUniformControls;
  SaveConfig;
end;

procedure TVkPostTabHelper.OnFxRowClick(Sender: TObject);
var
  Idx: Integer;
begin
  Idx := TComponent(Sender).Tag;
  if (Idx < 0) or (Idx >= FAllFxRelPaths.Count) then Exit;
  if SameText(FSelectedFxRelPath, FAllFxRelPaths[Idx]) then Exit;
  FSelectedFxRelPath := FAllFxRelPaths[Idx];
  UpdateFxRowSelectionVisuals;
  RebuildUniformControls;
end;

procedure TVkPostTabHelper.OnFxResetClick(Sender: TObject);
var
  i: Integer;
begin
  if Length(FCurrentUniforms) = 0 then Exit;
  for i := 0 to High(FCurrentUniforms) do
    FUniformOverrides.Values[FCurrentUniforms[i].Key] := '';
  RebuildUniformControls;
  FUniformPreviewLbl.Caption := 'vkPost.conf: uniforms reset to shader defaults';
  SaveConfig;
end;

procedure TVkPostTabHelper.OnDynamicUniformChange(Sender: TObject);
var
  FS: TFormatSettings;
  UIdx, Ch, i, ScaleInt: Integer;
  U: TVkPostFxUniform;
  Bar: TTrackBar;
  ValLbl: TLabel;
  ValStr: string;
  Parts: array[0..2] of Double;
  Existing: TStringList;
begin
  if FLoading or FRebuildingUniforms then Exit;
  FS := DefaultFormatSettings;
  FS.DecimalSeparator := '.';

  if Sender is TToggleSwitch then
  begin
    UIdx := TToggleSwitch(Sender).Tag;
    if (UIdx < 0) or (UIdx > High(FCurrentUniforms)) then Exit;
    U := FCurrentUniforms[UIdx];
    ValStr := IfThen(TToggleSwitch(Sender).Checked, 'true', 'false');
    FUniformOverrides.Values[U.Key] := ValStr;
    FUniformPreviewLbl.Caption := 'vkPost.conf: ' + U.Key + ' = ' + ValStr;
    SaveConfig;
  end
  else if Sender is TComboBox then
  begin
    UIdx := TComboBox(Sender).Tag;
    if (UIdx < 0) or (UIdx > High(FCurrentUniforms)) then Exit;
    U := FCurrentUniforms[UIdx];
    ValStr := IntToStr(TComboBox(Sender).ItemIndex);
    FUniformOverrides.Values[U.Key] := ValStr;
    FUniformPreviewLbl.Caption := 'vkPost.conf: ' + U.Key + ' = ' + ValStr;
    SaveConfig;
  end
  else if Sender is TTrackBar then
  begin
    Bar := TTrackBar(Sender);
    UIdx := Bar.Tag div 10;
    Ch := Bar.Tag mod 10;
    if (UIdx < 0) or (UIdx > High(FCurrentUniforms)) then Exit;
    U := FCurrentUniforms[UIdx];

    if Ch = 0 then
    begin
      if U.Kind = ufkInt then
        ValStr := IntToStr(Bar.Position)
      else
      begin
        ScaleInt := IfThen(U.StepVal < 0.01, 1000, 100);
        ValStr := FloatToStrF(Bar.Position / ScaleInt, ffFixed, 4, IfThen(ScaleInt = 1000, 3, 2), FS);
      end;
      if Bar.HelpContext <> 0 then
      begin
        ValLbl := TLabel(Pointer(Bar.HelpContext));
        ValLbl.Caption := ValStr;
      end;
      FUniformOverrides.Values[U.Key] := ValStr;
      FUniformPreviewLbl.Caption := 'vkPost.conf: ' + U.Key + ' = ' + ValStr;
      SaveConfig;
    end
    else
    begin
      // Vector channel (float2/float3): Ch = 1..3
      for i := 0 to 2 do Parts[i] := U.DefaultVec[i];
      Existing := TStringList.Create;
      try
        Existing.Delimiter := ',';
        Existing.StrictDelimiter := True;
        Existing.DelimitedText := Trim(FUniformOverrides.Values[U.Key]);
        for i := 0 to Min(2, Existing.Count - 1) do
          Parts[i] := StrToFloatDef(Trim(Existing[i]), Parts[i], FS);
      finally
        Existing.Free;
      end;
      if (Ch >= 1) and (Ch <= 3) then
        Parts[Ch - 1] := Bar.Position / 100.0;
      if Bar.HelpContext <> 0 then
      begin
        ValLbl := TLabel(Pointer(Bar.HelpContext));
        ValLbl.Caption := FloatToStrF(Bar.Position / 100.0, ffFixed, 4, 2, FS);
      end;
      if U.Kind = ufkFloat2 then
        ValStr := FloatToStrF(Parts[0], ffFixed, 4, 2, FS) + ',' + FloatToStrF(Parts[1], ffFixed, 4, 2, FS)
      else
        ValStr := FloatToStrF(Parts[0], ffFixed, 4, 2, FS) + ',' + FloatToStrF(Parts[1], ffFixed, 4, 2, FS) + ',' + FloatToStrF(Parts[2], ffFixed, 4, 2, FS);
      FUniformOverrides.Values[U.Key] := ValStr;
      FUniformPreviewLbl.Caption := 'vkPost.conf: ' + U.Key + ' = ' + ValStr;
      SaveConfig;
    end;
  end;
end;

procedure TVkPostTabHelper.ThemeControlTree(AControl: TControl);
var
  i: Integer;
begin
  if not Assigned(AControl) then Exit;
  if (AControl is TEdit) or (AControl is TComboBox) or (AControl is TSpinEdit) or (AControl is TFloatSpinEdit) then
    StyleInputControl(AControl)
  else if AControl is TBitBtn then
    StyleActionButton(AControl)
  else if AControl is TScrollBox then
    ApplyModernScrollBarStylesheet(TWinControl(AControl));

  if AControl is TWinControl then
    for i := 0 to TWinControl(AControl).ControlCount - 1 do
      ThemeControlTree(TWinControl(AControl).Controls[i]);
end;

procedure TVkPostTabHelper.UpdateTheme;
var
  i: Integer;
  CardBg, DrawerBg: TColor;
begin
  CardBg := ThemeCardBg;
  DrawerBg := ThemeDrawerBg;

  if Assigned(FSubTabs) then
    ApplyTabBarStyleSheet(FSubTabs, CurrentTheme = tmDark);
  if Assigned(FBuiltinsSheet) then FBuiltinsSheet.Color := CardBg;
  if Assigned(FReshadeSheet) then FReshadeSheet.Color := CardBg;
  if Assigned(FHotkeysSheet) then FHotkeysSheet.Color := CardBg;
  if Assigned(FBuiltinsScroll) then FBuiltinsScroll.Color := CardBg;
  if Assigned(FReshadeTopPanel) then FReshadeTopPanel.Color := CardBg;
  if Assigned(FPathsDrawerPanel) then FPathsDrawerPanel.Color := DrawerBg;
  if Assigned(FPathsHintLbl) then FPathsHintLbl.Font.Color := ThemeTextMuted;
  if Assigned(FFxListScroll) then FFxListScroll.Color := DrawerBg;
  if Assigned(FShaderUniformsBox) then FShaderUniformsBox.Color := DrawerBg;
  if Assigned(FHotkeysScroll) then FHotkeysScroll.Color := ThemeTabBg;
  if Assigned(FHotkeysCard) then FHotkeysCard.Color := CardBg;
  if Assigned(FOsdCard) then FOsdCard.Color := CardBg;
  if Assigned(FBypassCard) then FBypassCard.Color := CardBg;
  if Assigned(FPipelineCard) then FPipelineCard.Color := CardBg;

  for i := 0 to High(FCategoryHeaders) do
    if Assigned(FCategoryHeaders[i]) then
      FCategoryHeaders[i].Font.Color := ThemeTextMuted;

  for i := 0 to High(FBuiltinRows) do
  begin
    if Assigned(FBuiltinRows[i].Panel) then
    begin
      FBuiltinRows[i].Panel.Color := DrawerBg;
      FBuiltinRows[i].Panel.Invalidate;
    end;
    if Assigned(FBuiltinRows[i].AdvPanel) then
      FBuiltinRows[i].AdvPanel.Color := DrawerBg;
  end;

  ThemeControlTree(FSubTabs);
  ThemeControlTree(FPipelineCard);
  RebuildPipelineChips;
  UpdateFxRowSelectionVisuals;
  RebuildUniformControls;
end;

end.
