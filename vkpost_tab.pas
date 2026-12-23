unit vkpost_tab;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, StrUtils, FileUtil, Forms, Controls, Graphics, Dialogs,
  ExtCtrls, StdCtrls, Buttons, ComCtrls, CheckLst, Spin, Math,
  themeunit, constants, overlay_config, overlay_utils, configmanager;

type
  TVkPostGetCfgPathProc = function: string of object;

  { TVkPostTabHelper }

  TVkPostTabHelper = class
  private
    FOwnerForm: TForm;
    FParentPanel: TPanel;
    FLoading: Boolean;
    FGetCfgPath: TVkPostGetCfgPathProc;
    FVersion: string;
    FChannel: string;
    FActiveGameName: string;

    // 5 full-width cards
    FHotkeysCard: TPanel;
    FOsdCard: TPanel;
    FBuiltinCard: TPanel;
    FShadersCard: TPanel;
    FPipelineCard: TPanel;

    // Card 1: Hotkeys & Behavior
    FToggleKeyEdit: TEdit;
    FToggleModeCombo: TComboBox;
    FEnableOnLaunchCheck: TCheckBox;
    FReloadOnChangeCheck: TCheckBox;
    FReloadKeyEdit: TEdit;
    FSplitKeyEdit: TEdit;
    FSplitPosEdit: TFloatSpinEdit;
    FSplitOnLaunchCheck: TCheckBox;
    FScreenshotKeyEdit: TEdit;
    FScreenshotDirEdit: TEdit;
    FScreenshotDirBtn: TBitBtn;
    FScreenshotOrigCheck: TCheckBox;

    // Card 2: OSD & Bypass
    FOsdCheck: TCheckBox;
    FOsdPosCombo: TComboBox;
    FOsdDurationEdit: TFloatSpinEdit;
    FOsdScaleSpin: TSpinEdit;
    FOsdOnLaunchCheck: TCheckBox;
    FBypassAppsEdit: TEdit;
    FBypassCheck: TCheckBox;

    // Card 3: Built-in Effects
    FCasCheck: TCheckBox;
    FCasSharpEdit: TFloatSpinEdit;
    FCasAntiHaloEdit: TFloatSpinEdit;
    FCasLumaOnlyCheck: TCheckBox;
    FCasDenoiseEdit: TFloatSpinEdit;

    FDlsCheck: TCheckBox;
    FDlsSharpEdit: TFloatSpinEdit;
    FDlsDenoiseEdit: TFloatSpinEdit;

    FFxaaCheck: TCheckBox;
    FFxaaSubpixEdit: TFloatSpinEdit;
    FFxaaEdgeEdit: TFloatSpinEdit;
    FFxaaEdgeMinEdit: TFloatSpinEdit;

    FSmaaCheck: TCheckBox;
    FSmaaEdgeCombo: TComboBox;
    FSmaaThreshEdit: TFloatSpinEdit;
    FSmaaDepthThreshEdit: TFloatSpinEdit;
    FSmaaStepsSpin: TSpinEdit;
    FSmaaDiagSpin: TSpinEdit;
    FSmaaCornerSpin: TSpinEdit;

    FDepthCaptureCheck: TCheckBox;
    FDepthFlipCheck: TCheckBox;
    FDepthRevCheck: TCheckBox;
    FDepthLogCheck: TCheckBox;
    FDepthMultEdit: TFloatSpinEdit;
    FDepthFarEdit: TFloatSpinEdit;

    FDebandCheck: TCheckBox;
    FDebandAvgEdit: TFloatSpinEdit;
    FDebandMaxEdit: TFloatSpinEdit;
    FDebandMidEdit: TFloatSpinEdit;
    FDebandRangeEdit: TFloatSpinEdit;
    FDebandIterSpin: TSpinEdit;

    FColorCheck: TCheckBox;
    FColorBrightEdit: TFloatSpinEdit;
    FColorContrastEdit: TFloatSpinEdit;
    FColorGammaEdit: TFloatSpinEdit;
    FColorSatEdit: TFloatSpinEdit;
    FColorVibEdit: TFloatSpinEdit;
    FColorTempEdit: TFloatSpinEdit;

    FLutCheck: TCheckBox;
    FLutFileEdit: TEdit;
    FLutBrowseBtn: TBitBtn;

    // Card 4: ReShade FX Shaders
    FIncPathEdit: TEdit;
    FTexPathEdit: TEdit;
    FFxCheckList: TCheckListBox;
    FUniformsMemo: TMemo;

    // Card 5: Effect Pipeline & Presets
    FPipelineList: TListBox;
    FPipeUpBtn: TBitBtn;
    FPipeDownBtn: TBitBtn;
    FPipeSyncBtn: TBitBtn;
    FPresetKeyEdit: TEdit;
    FDefaultPresetEdit: TEdit;
    FPresetsMemo: TMemo;

    function MkCard(const ATitle: string; AHeight: Integer): TPanel;
    function MkLbl(AParent: TWinControl; const ACaption: string; X, Y: Integer): TLabel;
    function MkEdit(AParent: TWinControl; X, Y, W: Integer; const AText: string = ''): TEdit;
    function MkCheck(AParent: TWinControl; const ACaption: string; X, Y: Integer; AChecked: Boolean = False): TCheckBox;
    function MkFloatSpin(AParent: TWinControl; X, Y, W: Integer; AMin, AMax, AInc, AVal: Double; ADec: Integer = 2): TFloatSpinEdit;
    function MkIntSpin(AParent: TWinControl; X, Y, W: Integer; AMin, AMax, AVal: Integer): TSpinEdit;
    procedure OnAnyChange(Sender: TObject);
    procedure OnBrowseLutClick(Sender: TObject);
    procedure OnBrowseScreenshotDirClick(Sender: TObject);
    procedure OnPipeUpClick(Sender: TObject);
    procedure OnPipeDownClick(Sender: TObject);
    procedure OnPipeSyncClick(Sender: TObject);
    procedure PopulateAvailableShaders;
    procedure SyncPipelineFromToggles;
    function GetEffectiveCfgFile: string;
  public
    constructor Create(AOwnerForm: TForm; AParentPanel: TPanel);
    destructor Destroy; override;

    procedure BuildCards;
    procedure SetVisible(AVisible: Boolean);
    function ReflowLayout(AMargin, ACardW, ATopY: Integer): Integer;
    procedure LoadConfig;
    procedure SaveConfig;
    procedure UpdateTheme;

    property OnGetCfgPath: TVkPostGetCfgPathProc read FGetCfgPath write FGetCfgPath;
    property Version: string read FVersion write FVersion;
    property Channel: string read FChannel write FChannel;
    property ActiveGameName: string read FActiveGameName write FActiveGameName;

    property HotkeysCard: TPanel read FHotkeysCard;
    property OsdCard: TPanel read FOsdCard;
    property BuiltinCard: TPanel read FBuiltinCard;
    property ShadersCard: TPanel read FShadersCard;
    property PipelineCard: TPanel read FPipelineCard;
  end;

implementation

const
  CARD_PAD = 14;

constructor TVkPostTabHelper.Create(AOwnerForm: TForm; AParentPanel: TPanel);
begin
  inherited Create;
  FOwnerForm := AOwnerForm;
  FParentPanel := AParentPanel;
  FLoading := False;
  FVersion := '';
  FChannel := '';
  FActiveGameName := '';
end;

destructor TVkPostTabHelper.Destroy;
begin
  inherited Destroy;
end;

function TVkPostTabHelper.MkCard(const ATitle: string; AHeight: Integer): TPanel;
var
  TitleLbl: TLabel;
begin
  Result := TPanel.Create(FParentPanel);
  Result.Parent := FParentPanel;
  Result.Height := AHeight;
  Result.BevelOuter := bvNone;
  Result.Visible := False;
  TitleLbl := TLabel.Create(Result);
  TitleLbl.Parent := Result;
  StyleMainCard(Result, TitleLbl, ATitle);
end;

function TVkPostTabHelper.MkLbl(AParent: TWinControl; const ACaption: string; X, Y: Integer): TLabel;
begin
  Result := TLabel.Create(AParent);
  Result.Parent := AParent;
  Result.Caption := ACaption;
  Result.Left := X;
  Result.Top := Y + 4;
  Result.AutoSize := True;
  Result.Transparent := True;
  Result.Font.Name := UI_FONT_FAMILY;
  Result.Font.Size := 9;
  Result.Font.Color := IfThen(CurrentTheme = tmLight, clBlack, clWhite);
end;

function TVkPostTabHelper.MkEdit(AParent: TWinControl; X, Y, W: Integer; const AText: string): TEdit;
begin
  Result := TEdit.Create(AParent);
  Result.Parent := AParent;
  Result.Left := X;
  Result.Top := Y;
  Result.Width := W;
  Result.Height := 26;
  Result.Text := AText;
  Result.OnChange := @OnAnyChange;
end;

function TVkPostTabHelper.MkCheck(AParent: TWinControl; const ACaption: string; X, Y: Integer; AChecked: Boolean): TCheckBox;
begin
  Result := TCheckBox.Create(AParent);
  Result.Parent := AParent;
  Result.Caption := ACaption;
  Result.Left := X;
  Result.Top := Y + 2;
  Result.Checked := AChecked;
  StyleToggleControl(Result);
  Result.OnChange := @OnAnyChange;
end;

function TVkPostTabHelper.MkFloatSpin(AParent: TWinControl; X, Y, W: Integer; AMin, AMax, AInc, AVal: Double; ADec: Integer): TFloatSpinEdit;
begin
  Result := TFloatSpinEdit.Create(AParent);
  Result.Parent := AParent;
  Result.Left := X;
  Result.Top := Y;
  Result.Width := W;
  Result.Height := 26;
  Result.MinValue := AMin;
  Result.MaxValue := AMax;
  Result.Increment := AInc;
  Result.DecimalPlaces := ADec;
  Result.Value := AVal;
  Result.OnChange := @OnAnyChange;
end;

function TVkPostTabHelper.MkIntSpin(AParent: TWinControl; X, Y, W: Integer; AMin, AMax, AVal: Integer): TSpinEdit;
begin
  Result := TSpinEdit.Create(AParent);
  Result.Parent := AParent;
  Result.Left := X;
  Result.Top := Y;
  Result.Width := W;
  Result.Height := 26;
  Result.MinValue := AMin;
  Result.MaxValue := AMax;
  Result.Value := AVal;
  Result.OnChange := @OnAnyChange;
end;

procedure TVkPostTabHelper.BuildCards;
begin
  // Card 1: Hotkeys & Behavior
  FHotkeysCard := MkCard('Hotkeys & Behavior', 176);
  MkLbl(FHotkeysCard, 'Toggle Key:', CARD_PAD, 36);
  FToggleKeyEdit := MkEdit(FHotkeysCard, 100, 36, 130, 'Home');
  FToggleKeyEdit.Hint := 'Single key or combo (e.g. Control_L+F12). Works on X11 and native Wayland.';
  FToggleKeyEdit.ShowHint := True;

  MkLbl(FHotkeysCard, 'Mode:', 245, 36);
  FToggleModeCombo := TComboBox.Create(FHotkeysCard);
  FToggleModeCombo.Parent := FHotkeysCard;
  FToggleModeCombo.Style := csDropDownList;
  FToggleModeCombo.Items.Add('press');
  FToggleModeCombo.Items.Add('hold');
  FToggleModeCombo.ItemIndex := 0;
  FToggleModeCombo.SetBounds(290, 36, 85, 26);
  FToggleModeCombo.OnChange := @OnAnyChange;

  FEnableOnLaunchCheck := MkCheck(FHotkeysCard, 'Enable on Launch', 392, 36, True);
  FReloadOnChangeCheck := MkCheck(FHotkeysCard, 'Live Reload', 540, 36, True);

  MkLbl(FHotkeysCard, 'Reload Key:', CARD_PAD, 70);
  FReloadKeyEdit := MkEdit(FHotkeysCard, 100, 70, 130, '');
  MkLbl(FHotkeysCard, 'Split Key:', 245, 70);
  FSplitKeyEdit := MkEdit(FHotkeysCard, 315, 70, 105, '');
  MkLbl(FHotkeysCard, 'Split Pos:', 435, 70);
  FSplitPosEdit := MkFloatSpin(FHotkeysCard, 500, 70, 70, 0.0, 1.0, 0.05, 0.5, 2);
  FSplitOnLaunchCheck := MkCheck(FHotkeysCard, 'Split on Launch', 585, 70, False);

  MkLbl(FHotkeysCard, 'Shot Key:', CARD_PAD, 104);
  FScreenshotKeyEdit := MkEdit(FHotkeysCard, 100, 104, 130, '');
  MkLbl(FHotkeysCard, 'Shot Dir:', 245, 104);
  FScreenshotDirEdit := MkEdit(FHotkeysCard, 315, 104, 240, '');
  FScreenshotDirBtn := TBitBtn.Create(FHotkeysCard);
  FScreenshotDirBtn.Parent := FHotkeysCard;
  FScreenshotDirBtn.Caption := '...';
  FScreenshotDirBtn.SetBounds(560, 104, 34, 26);
  FScreenshotDirBtn.OnClick := @OnBrowseScreenshotDirClick;
  FScreenshotOrigCheck := MkCheck(FHotkeysCard, 'Save Original PNG', 605, 104, False);

  MkLbl(FHotkeysCard, 'Preset Key:', CARD_PAD, 138);
  FPresetKeyEdit := MkEdit(FHotkeysCard, 100, 138, 130, '');
  MkLbl(FHotkeysCard, 'Start Preset:', 245, 138);
  FDefaultPresetEdit := MkEdit(FHotkeysCard, 330, 138, 140, '');

  // Card 2: OSD & Bypass
  FOsdCard := MkCard('OSD & Bypass', 108);
  FOsdCheck := MkCheck(FOsdCard, 'On-Screen Messages', CARD_PAD, 36, True);
  MkLbl(FOsdCard, 'Position:', 185, 36);
  FOsdPosCombo := TComboBox.Create(FOsdCard);
  FOsdPosCombo.Parent := FOsdCard;
  FOsdPosCombo.Style := csDropDownList;
  FOsdPosCombo.Items.Add('top-left');
  FOsdPosCombo.Items.Add('top-right');
  FOsdPosCombo.Items.Add('bottom-left');
  FOsdPosCombo.Items.Add('bottom-right');
  FOsdPosCombo.ItemIndex := 0;
  FOsdPosCombo.SetBounds(245, 36, 120, 26);
  FOsdPosCombo.OnChange := @OnAnyChange;
  MkLbl(FOsdCard, 'Duration (s):', 380, 36);
  FOsdDurationEdit := MkFloatSpin(FOsdCard, 465, 36, 65, 0.5, 15.0, 0.5, 2.5, 1);
  MkLbl(FOsdCard, 'Scale:', 545, 36);
  FOsdScaleSpin := MkIntSpin(FOsdCard, 590, 36, 55, 0, 8, 0);
  FOsdOnLaunchCheck := MkCheck(FOsdCard, 'Show on Launch', 660, 36, False);

  MkLbl(FOsdCard, 'Bypass Apps:', CARD_PAD, 70);
  FBypassAppsEdit := MkEdit(FOsdCard, 105, 70, 340, '');
  FBypassAppsEdit.Hint := 'Colon-separated executable names to skip (e.g. steamwebhelper:obs).';
  FBypassAppsEdit.ShowHint := True;
  FBypassCheck := MkCheck(FOsdCard, 'Bypass This Game (per-game)', 460, 70, False);

  // Card 3: Built-in Effects
  FBuiltinCard := MkCard('Built-in Effects', 316);

  // CAS
  FCasCheck := MkCheck(FBuiltinCard, 'CAS', CARD_PAD, 36, True);
  MkLbl(FBuiltinCard, 'Sharp:', 80, 36);
  FCasSharpEdit := MkFloatSpin(FBuiltinCard, 126, 36, 68, -1.0, 3.0, 0.05, 0.5, 2);
  MkLbl(FBuiltinCard, 'Anti-Halo:', 206, 36);
  FCasAntiHaloEdit := MkFloatSpin(FBuiltinCard, 272, 36, 68, 0.0, 1.0, 0.05, 0.0, 2);
  MkLbl(FBuiltinCard, 'Denoise:', 352, 36);
  FCasDenoiseEdit := MkFloatSpin(FBuiltinCard, 412, 36, 68, 0.0, 1.0, 0.05, 0.0, 2);
  FCasLumaOnlyCheck := MkCheck(FBuiltinCard, 'Luma Only', 494, 36, False);

  // DLS
  FDlsCheck := MkCheck(FBuiltinCard, 'DLS', CARD_PAD, 70, False);
  MkLbl(FBuiltinCard, 'Sharp:', 80, 70);
  FDlsSharpEdit := MkFloatSpin(FBuiltinCard, 126, 70, 68, 0.0, 1.0, 0.05, 0.5, 2);
  MkLbl(FBuiltinCard, 'Denoise:', 206, 70);
  FDlsDenoiseEdit := MkFloatSpin(FBuiltinCard, 266, 70, 68, 0.0, 1.0, 0.05, 0.2, 2);

  // FXAA
  FFxaaCheck := MkCheck(FBuiltinCard, 'FXAA', CARD_PAD, 104, False);
  MkLbl(FBuiltinCard, 'Subpix:', 80, 104);
  FFxaaSubpixEdit := MkFloatSpin(FBuiltinCard, 132, 104, 68, 0.0, 1.0, 0.05, 0.75, 2);
  MkLbl(FBuiltinCard, 'Edge:', 212, 104);
  FFxaaEdgeEdit := MkFloatSpin(FBuiltinCard, 252, 104, 72, 0.0, 1.0, 0.01, 0.063, 3);
  MkLbl(FBuiltinCard, 'EdgeMin:', 336, 104);
  FFxaaEdgeMinEdit := MkFloatSpin(FBuiltinCard, 398, 104, 78, 0.0, 0.5, 0.005, 0.0, 4);

  // SMAA + Depth
  FSmaaCheck := MkCheck(FBuiltinCard, 'SMAA', CARD_PAD, 138, False);
  MkLbl(FBuiltinCard, 'Edge:', 80, 138);
  FSmaaEdgeCombo := TComboBox.Create(FBuiltinCard);
  FSmaaEdgeCombo.Parent := FBuiltinCard;
  FSmaaEdgeCombo.Style := csDropDownList;
  FSmaaEdgeCombo.Items.Add('luma');
  FSmaaEdgeCombo.Items.Add('color');
  FSmaaEdgeCombo.Items.Add('depth');
  FSmaaEdgeCombo.ItemIndex := 1;
  FSmaaEdgeCombo.SetBounds(120, 138, 76, 26);
  FSmaaEdgeCombo.OnChange := @OnAnyChange;
  MkLbl(FBuiltinCard, 'Thresh:', 206, 138);
  FSmaaThreshEdit := MkFloatSpin(FBuiltinCard, 256, 138, 68, 0.0, 0.5, 0.01, 0.01, 3);
  MkLbl(FBuiltinCard, 'DepthTh:', 334, 138);
  FSmaaDepthThreshEdit := MkFloatSpin(FBuiltinCard, 392, 138, 68, 0.0, 0.1, 0.005, 0.01, 3);
  MkLbl(FBuiltinCard, 'Steps:', 468, 138);
  FSmaaStepsSpin := MkIntSpin(FBuiltinCard, 512, 138, 56, 0, 112, 112);
  MkLbl(FBuiltinCard, 'Diag:', 576, 138);
  FSmaaDiagSpin := MkIntSpin(FBuiltinCard, 612, 138, 50, 0, 20, 20);
  MkLbl(FBuiltinCard, 'Round:', 668, 138);
  FSmaaCornerSpin := MkIntSpin(FBuiltinCard, 712, 138, 52, 0, 100, 25);

  FDepthCaptureCheck := MkCheck(FBuiltinCard, 'Depth Capture', CARD_PAD, 172, False);
  FDepthFlipCheck := MkCheck(FBuiltinCard, 'Flip Y', 142, 172, False);
  FDepthRevCheck := MkCheck(FBuiltinCard, 'Reverse', 214, 172, False);
  FDepthLogCheck := MkCheck(FBuiltinCard, 'Log', 298, 172, False);
  MkLbl(FBuiltinCard, 'Mult:', 356, 172);
  FDepthMultEdit := MkFloatSpin(FBuiltinCard, 394, 172, 66, 0.01, 100.0, 0.1, 1.0, 2);
  MkLbl(FBuiltinCard, 'Far:', 472, 172);
  FDepthFarEdit := MkFloatSpin(FBuiltinCard, 502, 172, 78, 1.0, 100000.0, 10.0, 1000.0, 1);

  // Deband
  FDebandCheck := MkCheck(FBuiltinCard, 'Deband', CARD_PAD, 206, False);
  MkLbl(FBuiltinCard, 'Avg:', 94, 206);
  FDebandAvgEdit := MkFloatSpin(FBuiltinCard, 128, 206, 64, 0.0, 64.0, 0.2, 3.4, 1);
  MkLbl(FBuiltinCard, 'Max:', 202, 206);
  FDebandMaxEdit := MkFloatSpin(FBuiltinCard, 238, 206, 64, 0.0, 64.0, 0.2, 6.8, 1);
  MkLbl(FBuiltinCard, 'Mid:', 312, 206);
  FDebandMidEdit := MkFloatSpin(FBuiltinCard, 346, 206, 64, 0.0, 64.0, 0.2, 3.3, 1);
  MkLbl(FBuiltinCard, 'Range:', 420, 206);
  FDebandRangeEdit := MkFloatSpin(FBuiltinCard, 466, 206, 64, 1.0, 64.0, 1.0, 16.0, 1);
  MkLbl(FBuiltinCard, 'Iter:', 540, 206);
  FDebandIterSpin := MkIntSpin(FBuiltinCard, 574, 206, 52, 1, 16, 4);

  // Color
  FColorCheck := MkCheck(FBuiltinCard, 'Color', CARD_PAD, 240, False);
  MkLbl(FBuiltinCard, 'Bri:', 80, 240);
  FColorBrightEdit := MkFloatSpin(FBuiltinCard, 108, 240, 62, -1.0, 1.0, 0.05, 0.0, 2);
  MkLbl(FBuiltinCard, 'Con:', 180, 240);
  FColorContrastEdit := MkFloatSpin(FBuiltinCard, 214, 240, 62, 0.0, 2.0, 0.05, 1.0, 2);
  MkLbl(FBuiltinCard, 'Gam:', 286, 240);
  FColorGammaEdit := MkFloatSpin(FBuiltinCard, 322, 240, 62, 0.1, 10.0, 0.05, 1.0, 2);
  MkLbl(FBuiltinCard, 'Sat:', 394, 240);
  FColorSatEdit := MkFloatSpin(FBuiltinCard, 424, 240, 62, 0.0, 2.0, 0.05, 1.0, 2);
  MkLbl(FBuiltinCard, 'Vib:', 496, 240);
  FColorVibEdit := MkFloatSpin(FBuiltinCard, 526, 240, 62, -1.0, 1.0, 0.05, 0.0, 2);
  MkLbl(FBuiltinCard, 'Tmp:', 598, 240);
  FColorTempEdit := MkFloatSpin(FBuiltinCard, 632, 240, 62, -1.0, 1.0, 0.05, 0.0, 2);

  // LUT
  FLutCheck := MkCheck(FBuiltinCard, 'LUT', CARD_PAD, 274, False);
  FLutFileEdit := MkEdit(FBuiltinCard, 80, 274, 480, '');
  FLutBrowseBtn := TBitBtn.Create(FBuiltinCard);
  FLutBrowseBtn.Parent := FBuiltinCard;
  FLutBrowseBtn.Caption := 'Browse...';
  FLutBrowseBtn.SetBounds(568, 274, 86, 26);
  FLutBrowseBtn.OnClick := @OnBrowseLutClick;

  // Card 4: ReShade FX Shaders
  FShadersCard := MkCard('ReShade FX Shaders (6.9.1)', 250);
  MkLbl(FShadersCard, 'Include Path:', CARD_PAD, 36);
  FIncPathEdit := MkEdit(FShadersCard, 105, 36, 560, '');
  FIncPathEdit.Hint := 'Colon-separated paths, ending in /** to include subfolders.';
  FIncPathEdit.ShowHint := True;

  MkLbl(FShadersCard, 'Texture Path:', CARD_PAD, 70);
  FTexPathEdit := MkEdit(FShadersCard, 105, 70, 560, '');

  MkLbl(FShadersCard, 'Available .fx Shaders:', CARD_PAD, 104);
  FFxCheckList := TCheckListBox.Create(FShadersCard);
  FFxCheckList.Parent := FShadersCard;
  FFxCheckList.SetBounds(CARD_PAD, 126, 360, 110);
  FFxCheckList.OnClickCheck := @OnAnyChange;

  MkLbl(FShadersCard, 'Uniform Overrides (Key = Value):', 392, 104);
  FUniformsMemo := TMemo.Create(FShadersCard);
  FUniformsMemo.Parent := FShadersCard;
  FUniformsMemo.SetBounds(392, 126, 300, 110);
  FUniformsMemo.ScrollBars := ssAutoBoth;
  FUniformsMemo.OnChange := @OnAnyChange;

  // Card 5: Effect Pipeline & Presets
  FPipelineCard := MkCard('Effect Pipeline & Presets', 196);
  MkLbl(FPipelineCard, 'Active Pipeline Order:', CARD_PAD, 34);
  FPipelineList := TListBox.Create(FPipelineCard);
  FPipelineList.Parent := FPipelineCard;
  FPipelineList.SetBounds(CARD_PAD, 56, 240, 126);

  FPipeUpBtn := TBitBtn.Create(FPipelineCard);
  FPipeUpBtn.Parent := FPipelineCard;
  FPipeUpBtn.Caption := 'Up';
  FPipeUpBtn.SetBounds(262, 56, 68, 28);
  FPipeUpBtn.OnClick := @OnPipeUpClick;

  FPipeDownBtn := TBitBtn.Create(FPipelineCard);
  FPipeDownBtn.Parent := FPipelineCard;
  FPipeDownBtn.Caption := 'Down';
  FPipeDownBtn.SetBounds(262, 90, 68, 28);
  FPipeDownBtn.OnClick := @OnPipeDownClick;

  FPipeSyncBtn := TBitBtn.Create(FPipelineCard);
  FPipeSyncBtn.Parent := FPipelineCard;
  FPipeSyncBtn.Caption := 'Sync';
  FPipeSyncBtn.SetBounds(262, 124, 68, 28);
  FPipeSyncBtn.Hint := 'Rebuild pipeline order from checked built-in and .fx effects.';
  FPipeSyncBtn.ShowHint := True;
  FPipeSyncBtn.OnClick := @OnPipeSyncClick;

  MkLbl(FPipelineCard, 'Presets ([section] blocks):', 350, 34);
  FPresetsMemo := TMemo.Create(FPipelineCard);
  FPresetsMemo.Parent := FPipelineCard;
  FPresetsMemo.SetBounds(350, 56, 340, 126);
  FPresetsMemo.ScrollBars := ssAutoBoth;
  FPresetsMemo.OnChange := @OnAnyChange;

  PopulateAvailableShaders;
  UpdateTheme;
end;

procedure TVkPostTabHelper.PopulateAvailableShaders;
var
  ShadersDir: string;
  Files: TStringList;
  i: Integer;
  Rel: string;
begin
  if not Assigned(FFxCheckList) then Exit;
  FFxCheckList.Items.BeginUpdate;
  try
    FFxCheckList.Items.Clear;
    ShadersDir := IncludeTrailingPathDelimiter(GetUserDir) + '.local/share/goverlay/reshade/shaders';
    if not DirectoryExists(ShadersDir) then Exit;
    Files := FindAllFiles(ShadersDir, '*.fx', True);
    try
      Files.Sort;
      for i := 0 to Files.Count - 1 do
      begin
        Rel := ExtractRelativePath(IncludeTrailingPathDelimiter(ShadersDir), Files[i]);
        FFxCheckList.Items.Add(Rel);
      end;
    finally
      Files.Free;
    end;
  finally
    FFxCheckList.Items.EndUpdate;
  end;
end;

procedure TVkPostTabHelper.SetVisible(AVisible: Boolean);
begin
  if Assigned(FHotkeysCard) then FHotkeysCard.Visible := AVisible;
  if Assigned(FOsdCard) then FOsdCard.Visible := AVisible;
  if Assigned(FBuiltinCard) then FBuiltinCard.Visible := AVisible;
  if Assigned(FShadersCard) then FShadersCard.Visible := AVisible;
  if Assigned(FPipelineCard) then FPipelineCard.Visible := AVisible;
end;

function TVkPostTabHelper.ReflowLayout(AMargin, ACardW, ATopY: Integer): Integer;
const
  GAP = 8;
var
  CurY, HalfW: Integer;
begin
  CurY := ATopY;
  if Assigned(FHotkeysCard) then
  begin
    FHotkeysCard.SetBounds(AMargin, CurY, ACardW, FHotkeysCard.Height);
    CurY := CurY + FHotkeysCard.Height + GAP;
  end;
  if Assigned(FOsdCard) then
  begin
    FOsdCard.SetBounds(AMargin, CurY, ACardW, FOsdCard.Height);
    CurY := CurY + FOsdCard.Height + GAP;
  end;
  if Assigned(FBuiltinCard) then
  begin
    FBuiltinCard.SetBounds(AMargin, CurY, ACardW, FBuiltinCard.Height);
    CurY := CurY + FBuiltinCard.Height + GAP;
  end;
  if Assigned(FShadersCard) then
  begin
    FShadersCard.SetBounds(AMargin, CurY, ACardW, FShadersCard.Height);
    if Assigned(FIncPathEdit) then FIncPathEdit.Width := Max(200, ACardW - 125);
    if Assigned(FTexPathEdit) then FTexPathEdit.Width := Max(200, ACardW - 125);
    HalfW := Max(180, (ACardW - CARD_PAD * 3) div 2);
    if Assigned(FFxCheckList) then FFxCheckList.SetBounds(CARD_PAD, 126, HalfW, 110);
    if Assigned(FUniformsMemo) then FUniformsMemo.SetBounds(CARD_PAD * 2 + HalfW, 126, HalfW, 110);
    CurY := CurY + FShadersCard.Height + GAP;
  end;
  if Assigned(FPipelineCard) then
  begin
    FPipelineCard.SetBounds(AMargin, CurY, ACardW, FPipelineCard.Height);
    if Assigned(FPresetsMemo) then
      FPresetsMemo.Width := Max(200, ACardW - 350 - CARD_PAD);
    CurY := CurY + FPipelineCard.Height + GAP;
  end;
  Result := CurY;
end;

function TVkPostTabHelper.GetEffectiveCfgFile: string;
begin
  if Assigned(FGetCfgPath) then
    Result := FGetCfgPath()
  else
    Result := TConfigManager.GetVkPostConfigFile;
end;

procedure TVkPostTabHelper.LoadConfig;
var
  S: TVkPostSettings;
  CfgFile: string;
  i, j: Integer;
  FxName, FxEntry: string;
  SavedFx, SavedUni, SavedPipe, SavedPresets: TStrings;
begin
  if not Assigned(FHotkeysCard) then Exit;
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

    FToggleKeyEdit.Text := S.ToggleKey;
    if SameText(S.ToggleMode, 'hold') then FToggleModeCombo.ItemIndex := 1
    else FToggleModeCombo.ItemIndex := 0;
    FEnableOnLaunchCheck.Checked := S.EnableOnLaunch;
    FReloadOnChangeCheck.Checked := S.ReloadOnConfigChange;
    FReloadKeyEdit.Text := S.ReloadKey;
    FSplitKeyEdit.Text := S.SplitKey;
    FSplitPosEdit.Value := S.SplitPosition;
    FSplitOnLaunchCheck.Checked := S.SplitViewOnLaunch;
    FScreenshotKeyEdit.Text := S.ScreenshotKey;
    FScreenshotDirEdit.Text := S.ScreenshotDir;
    FScreenshotOrigCheck.Checked := S.ScreenshotOriginal;
    FPresetKeyEdit.Text := S.PresetKey;
    FDefaultPresetEdit.Text := S.DefaultPreset;

    FOsdCheck.Checked := S.OsdEnabled;
    i := FOsdPosCombo.Items.IndexOf(S.OsdPosition);
    if i >= 0 then FOsdPosCombo.ItemIndex := i else FOsdPosCombo.ItemIndex := 0;
    FOsdDurationEdit.Value := S.OsdDuration;
    FOsdScaleSpin.Value := S.OsdScale;
    FOsdOnLaunchCheck.Checked := S.OsdOnLaunch;
    FBypassAppsEdit.Text := S.BypassApps;
    FBypassCheck.Checked := S.Bypass;

    FCasCheck.Checked := S.CasEnabled;
    FCasSharpEdit.Value := S.CasSharpness;
    FCasAntiHaloEdit.Value := S.CasAntiHalo;
    FCasLumaOnlyCheck.Checked := S.CasLumaOnly;
    FCasDenoiseEdit.Value := S.CasDenoise;

    FDlsCheck.Checked := S.DlsEnabled;
    FDlsSharpEdit.Value := S.DlsSharpness;
    FDlsDenoiseEdit.Value := S.DlsDenoise;

    FFxaaCheck.Checked := S.FxaaEnabled;
    FFxaaSubpixEdit.Value := S.FxaaQualitySubpix;
    FFxaaEdgeEdit.Value := S.FxaaQualityEdgeThreshold;
    FFxaaEdgeMinEdit.Value := S.FxaaQualityEdgeThresholdMin;

    FSmaaCheck.Checked := S.SmaaEnabled;
    i := FSmaaEdgeCombo.Items.IndexOf(S.SmaaEdgeDetection);
    if i >= 0 then FSmaaEdgeCombo.ItemIndex := i else FSmaaEdgeCombo.ItemIndex := 1;
    FSmaaThreshEdit.Value := S.SmaaThreshold;
    FSmaaDepthThreshEdit.Value := S.SmaaDepthThreshold;
    FSmaaStepsSpin.Value := S.SmaaMaxSearchSteps;
    FSmaaDiagSpin.Value := S.SmaaMaxSearchStepsDiag;
    FSmaaCornerSpin.Value := S.SmaaCornerRounding;

    FDepthCaptureCheck.Checked := S.DepthCapture;
    FDepthFlipCheck.Checked := S.DepthInputIsUpsideDown;
    FDepthRevCheck.Checked := S.DepthInputIsReverse;
    FDepthLogCheck.Checked := S.DepthInputIsLogarithmic;
    FDepthMultEdit.Value := S.DepthMultiplier;
    FDepthFarEdit.Value := S.DepthLinearizationFarPlane;

    FDebandCheck.Checked := S.DebandEnabled;
    FDebandAvgEdit.Value := S.DebandAvgdiff;
    FDebandMaxEdit.Value := S.DebandMaxdiff;
    FDebandMidEdit.Value := S.DebandMiddiff;
    FDebandRangeEdit.Value := S.DebandRange;
    FDebandIterSpin.Value := S.DebandIterations;

    FColorCheck.Checked := S.ColorEnabled;
    FColorBrightEdit.Value := S.ColorBrightness;
    FColorContrastEdit.Value := S.ColorContrast;
    FColorGammaEdit.Value := S.ColorGamma;
    FColorSatEdit.Value := S.ColorSaturation;
    FColorVibEdit.Value := S.ColorVibrance;
    FColorTempEdit.Value := S.ColorTemperature;

    FLutCheck.Checked := S.LutEnabled;
    FLutFileEdit.Text := S.LutFile;

    FIncPathEdit.Text := S.ReshadeIncludePath;
    FTexPathEdit.Text := S.ReshadeTexturePath;
    FUniformsMemo.Lines.Assign(S.ReshadeUniforms);
    FPresetsMemo.Lines.Assign(S.PresetsRaw);

    for j := 0 to FFxCheckList.Items.Count - 1 do
      FFxCheckList.Checked[j] := False;
    for i := 0 to S.ReshadeEffects.Count - 1 do
    begin
      FxEntry := S.ReshadeEffects[i];
      j := Pos('=', FxEntry);
      if j > 0 then FxName := Trim(Copy(FxEntry, 1, j - 1))
      else FxName := ChangeFileExt(ExtractFileName(FxEntry), '');
      for j := 0 to FFxCheckList.Items.Count - 1 do
      begin
        if SameText(ChangeFileExt(ExtractFileName(FFxCheckList.Items[j]), ''), FxName) then
        begin
          FFxCheckList.Checked[j] := True;
          Break;
        end;
      end;
    end;

    FPipelineList.Items.Assign(S.PipelineEffects);
    if FPipelineList.Items.Count = 0 then
      SyncPipelineFromToggles;
  finally
    SavedFx.Free;
    SavedUni.Free;
    SavedPipe.Free;
    SavedPresets.Free;
    FLoading := False;
  end;
end;

procedure TVkPostTabHelper.SyncPipelineFromToggles;
var
  i: Integer;
begin
  if not Assigned(FPipelineList) then Exit;
  FPipelineList.Items.BeginUpdate;
  try
    FPipelineList.Items.Clear;
    if FCasCheck.Checked then FPipelineList.Items.Add('cas');
    if FDlsCheck.Checked then FPipelineList.Items.Add('dls');
    if FFxaaCheck.Checked then FPipelineList.Items.Add('fxaa');
    if FSmaaCheck.Checked then FPipelineList.Items.Add('smaa');
    if FDebandCheck.Checked then FPipelineList.Items.Add('deband');
    if FColorCheck.Checked then FPipelineList.Items.Add('color');
    if FLutCheck.Checked and (Trim(FLutFileEdit.Text) <> '') then FPipelineList.Items.Add('lut');
    for i := 0 to FFxCheckList.Items.Count - 1 do
      if FFxCheckList.Checked[i] then
        FPipelineList.Items.Add(ChangeFileExt(ExtractFileName(FFxCheckList.Items[i]), ''));
  finally
    FPipelineList.Items.EndUpdate;
  end;
end;

procedure TVkPostTabHelper.SaveConfig;
var
  S: TVkPostSettings;
  ErrMsg: string;
  i: Integer;
begin
  if FLoading or not Assigned(FHotkeysCard) then Exit;
  InitDefaultVkPostSettings(S);
  S.PostCfgFile := GetEffectiveCfgFile;
  S.PostFolder := ExtractFileDir(S.PostCfgFile);
  S.Version := FVersion;
  S.Channel := FChannel;
  S.ActiveGameName := FActiveGameName;

  S.ToggleKey := Trim(FToggleKeyEdit.Text);
  if FToggleModeCombo.ItemIndex = 1 then S.ToggleMode := 'hold' else S.ToggleMode := 'press';
  S.EnableOnLaunch := FEnableOnLaunchCheck.Checked;
  S.ReloadOnConfigChange := FReloadOnChangeCheck.Checked;
  S.ReloadKey := Trim(FReloadKeyEdit.Text);
  S.SplitKey := Trim(FSplitKeyEdit.Text);
  S.SplitPosition := FSplitPosEdit.Value;
  S.SplitViewOnLaunch := FSplitOnLaunchCheck.Checked;
  S.ScreenshotKey := Trim(FScreenshotKeyEdit.Text);
  S.ScreenshotDir := Trim(FScreenshotDirEdit.Text);
  S.ScreenshotOriginal := FScreenshotOrigCheck.Checked;
  S.PresetKey := Trim(FPresetKeyEdit.Text);
  S.DefaultPreset := Trim(FDefaultPresetEdit.Text);

  S.OsdEnabled := FOsdCheck.Checked;
  S.OsdPosition := FOsdPosCombo.Text;
  S.OsdDuration := FOsdDurationEdit.Value;
  S.OsdScale := FOsdScaleSpin.Value;
  S.OsdOnLaunch := FOsdOnLaunchCheck.Checked;
  S.BypassApps := Trim(FBypassAppsEdit.Text);
  S.Bypass := FBypassCheck.Checked;

  S.CasEnabled := FCasCheck.Checked;
  S.CasSharpness := FCasSharpEdit.Value;
  S.CasAntiHalo := FCasAntiHaloEdit.Value;
  S.CasLumaOnly := FCasLumaOnlyCheck.Checked;
  S.CasDenoise := FCasDenoiseEdit.Value;

  S.DlsEnabled := FDlsCheck.Checked;
  S.DlsSharpness := FDlsSharpEdit.Value;
  S.DlsDenoise := FDlsDenoiseEdit.Value;

  S.FxaaEnabled := FFxaaCheck.Checked;
  S.FxaaQualitySubpix := FFxaaSubpixEdit.Value;
  S.FxaaQualityEdgeThreshold := FFxaaEdgeEdit.Value;
  S.FxaaQualityEdgeThresholdMin := FFxaaEdgeMinEdit.Value;

  S.SmaaEnabled := FSmaaCheck.Checked;
  S.SmaaEdgeDetection := FSmaaEdgeCombo.Text;
  S.SmaaThreshold := FSmaaThreshEdit.Value;
  S.SmaaDepthThreshold := FSmaaDepthThreshEdit.Value;
  S.SmaaMaxSearchSteps := FSmaaStepsSpin.Value;
  S.SmaaMaxSearchStepsDiag := FSmaaDiagSpin.Value;
  S.SmaaCornerRounding := FSmaaCornerSpin.Value;

  S.DepthCapture := FDepthCaptureCheck.Checked;
  S.DepthInputIsUpsideDown := FDepthFlipCheck.Checked;
  S.DepthInputIsReverse := FDepthRevCheck.Checked;
  S.DepthInputIsLogarithmic := FDepthLogCheck.Checked;
  S.DepthMultiplier := FDepthMultEdit.Value;
  S.DepthLinearizationFarPlane := FDepthFarEdit.Value;

  S.DebandEnabled := FDebandCheck.Checked;
  S.DebandAvgdiff := FDebandAvgEdit.Value;
  S.DebandMaxdiff := FDebandMaxEdit.Value;
  S.DebandMiddiff := FDebandMidEdit.Value;
  S.DebandRange := FDebandRangeEdit.Value;
  S.DebandIterations := FDebandIterSpin.Value;

  S.ColorEnabled := FColorCheck.Checked;
  S.ColorBrightness := FColorBrightEdit.Value;
  S.ColorContrast := FColorContrastEdit.Value;
  S.ColorGamma := FColorGammaEdit.Value;
  S.ColorSaturation := FColorSatEdit.Value;
  S.ColorVibrance := FColorVibEdit.Value;
  S.ColorTemperature := FColorTempEdit.Value;

  S.LutEnabled := FLutCheck.Checked;
  S.LutFile := Trim(FLutFileEdit.Text);

  S.ReshadeIncludePath := Trim(FIncPathEdit.Text);
  S.ReshadeTexturePath := Trim(FTexPathEdit.Text);

  S.ReshadeEffects := TStringList.Create;
  S.ReshadeUniforms := TStringList.Create;
  S.PipelineEffects := TStringList.Create;
  S.PresetsRaw := TStringList.Create;
  try
    for i := 0 to FFxCheckList.Items.Count - 1 do
      if FFxCheckList.Checked[i] then
        S.ReshadeEffects.Add(FFxCheckList.Items[i]);
    S.ReshadeUniforms.Assign(FUniformsMemo.Lines);
    S.PipelineEffects.Assign(FPipelineList.Items);
    S.PresetsRaw.Assign(FPresetsMemo.Lines);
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
  if (Sender = FCasCheck) or (Sender = FDlsCheck) or (Sender = FFxaaCheck) or
     (Sender = FSmaaCheck) or (Sender = FDebandCheck) or (Sender = FColorCheck) or
     (Sender = FLutCheck) or (Sender = FFxCheckList) then
    SyncPipelineFromToggles;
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
      FLutCheck.Checked := True;
      SaveConfig;
    end;
  finally
    Dlg.Free;
  end;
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

procedure TVkPostTabHelper.OnPipeUpClick(Sender: TObject);
var
  Idx: Integer;
begin
  Idx := FPipelineList.ItemIndex;
  if Idx > 0 then
  begin
    FPipelineList.Items.Exchange(Idx, Idx - 1);
    FPipelineList.ItemIndex := Idx - 1;
    SaveConfig;
  end;
end;

procedure TVkPostTabHelper.OnPipeDownClick(Sender: TObject);
var
  Idx: Integer;
begin
  Idx := FPipelineList.ItemIndex;
  if (Idx >= 0) and (Idx < FPipelineList.Items.Count - 1) then
  begin
    FPipelineList.Items.Exchange(Idx, Idx + 1);
    FPipelineList.ItemIndex := Idx + 1;
    SaveConfig;
  end;
end;

procedure TVkPostTabHelper.OnPipeSyncClick(Sender: TObject);
begin
  SyncPipelineFromToggles;
  SaveConfig;
end;

procedure TVkPostTabHelper.UpdateTheme;
var
  IsLight: Boolean;
  CardBG: TColor;
begin
  IsLight := CurrentTheme = tmLight;
  if IsLight then CardBG := clWhite else CardBG := RGBToColor(32, 34, 42);
  if Assigned(FHotkeysCard) then FHotkeysCard.Color := CardBG;
  if Assigned(FOsdCard) then FOsdCard.Color := CardBG;
  if Assigned(FBuiltinCard) then FBuiltinCard.Color := CardBG;
  if Assigned(FShadersCard) then FShadersCard.Color := CardBG;
  if Assigned(FPipelineCard) then FPipelineCard.Color := CardBG;
end;

end.
