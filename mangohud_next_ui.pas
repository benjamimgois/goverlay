unit mangohud_next_ui;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, StrUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  Buttons, ComCtrls, Spin, Math, LCLIntf, LCLType, Process,
  themeunit, constants, configmanager, toggle_switch,
  mangohud_next_config, mangohud_next_themes, mangohud_next_themes_dialog,
  mangohud_next_designer_model, mangohud_next_designer_canvas;

type
  { TMangoHudNextUiHelper }
  TMangoHudNextUiHelper = class(TObject)
  private
    FOwnerForm: TForm;
    FPageControl: TPageControl;
    FConfig: TMangoHudNextConfig;
    FUpdating: Boolean;
    FOnConfigSaved: TNotifyEvent;

    // 2 Tab sheets
    FDesignerTab: TTabSheet;
    FSettingsTab: TTabSheet;

    // Debounced autosave
    FAutosaveTimer: TTimer;
    FHasPendingSave: Boolean;

    // Theme registry
    FThemeRegistry: TMangoHudNextThemeRegistry;

    // Designer tab containers & toolbar
    FDesignerBg: TPanel;
    FToolbarPanel: TPanel;
    FPresetCombo: TComboBox;
    FBrowseThemesBtn: TBitBtn;
    FPaletteCombo: TComboBox;
    FSavePresetBtn: TBitBtn;
    FUndoBtn: TBitBtn;
    FRedoBtn: TBitBtn;
    FResCombo: TComboBox;
    FToggleHudBtn: TBitBtn;
    FPaletteToggleBtn: TBitBtn;
    FInspectorToggleBtn: TBitBtn;

    FYamlThemeBanner: TPanel;
    FYamlThemeBannerLbl: TLabel;
    FYamlThemeClearBtn: TBitBtn;

    FDesignerBody: TPanel;
    FPalettePanel: TPanel;
    FPaletteSearchEdit: TEdit;
    FPaletteScroll: TScrollBox;
    FPaletteListPanel: TPanel;
    FCanvasPanel: TPanel;
    FCanvasPaintBox: TPaintBox;
    FCanvasCtrl: TMhDesignerCanvas;
    FUndoStack: TMhUndoStack;

    // Inspector pane
    FInspectorPanel: TPanel;
    FInspectorScroll: TScrollBox;
    FInspectorInner: TPanel;
    FBreadcrumbLbl: TLabel;
    FAddWinBtn, FAddSecBtn, FAddRowBtn: TBitBtn;
    FMoveUpBtn, FMoveDownBtn, FMoveLeftBtn, FMoveRightBtn, FDeleteElemBtn: TBitBtn;

    // Window inspector controls
    FWinGroup: TPanel;
    FAnchorBtns: array[0..8] of TBitBtn;
    FWinPosXSpin, FWinPosYSpin, FWinGapSpin: TSpinEdit;
    FWinBgToggle: TToggleSwitch;
    FWinDirCombo: TComboBox;

    // Section inspector controls
    FSecGroup: TPanel;
    FSecBgEdit: TEdit;
    FSecPadSpin, FSecColGapSpin, FSecRowGapSpin: TSpinEdit;
    FSecAccentCombo: TComboBox;
    FSecAccentColorEdit: TEdit;
    FSecSepToggle: TToggleSwitch;

    // Chip inspector controls
    FChipGroup: TPanel;
    FChipTextEdit, FChipFormatEdit, FChipColorEdit, FChipBgEdit, FChipExecEdit: TEdit;
    FChipColorBtn: TColorButton;
    FChipFontSizeSpin, FChipPrecisionSpin, FChipColSpanSpin: TSpinEdit;
    FChipUnitCombo, FChipAlignCombo, FChipSepRightCombo: TComboBox;

    // Settings tab controls
    FSettingsScroll: TScrollBox;
    FSettingsBg: TPanel;
    FSetEngineCard, FSetHwCard, FSetYamlCard: TPanel;
    FOutputCombo: TComboBox;
    FFpsLimitSpin: TFloatSpinEdit;
    FFontEdit: TEdit;
    FFontSizeSpin: TSpinEdit;
    FNoDisplayToggle, FRememberFocusToggle: TToggleSwitch;
    FGpuIdxSpin: TSpinEdit;
    FCpuSensorEdit: TEdit;
    FBlacklistMemo: TMemo;

    // Custom YAML inside Settings
    FCustomYamlToggle: TToggleSwitch;
    FYamlStatusLabel: TLabel;
    FYamlMemo: TMemo;
    FApplyYamlBtn, FResetYamlBtn, FOpenYamlBtn: TBitBtn;

    function CreateTab(const ACaption: string; AIdx: Integer): TTabSheet;
    function GetBuiltInThemesDir: string;
    procedure BuildDesignerTab;
    procedure BuildSettingsTab;
    procedure RebuildPaletteList(const AFilter: string);
    procedure PopulatePresetCombo;
    procedure PopulateResCombo;
    procedure SyncInspectorFromSelection;
    procedure SyncSettingsFromConfig;
    procedure SyncConfigFromSettings;
    procedure UpdateYamlBanner;
    procedure UpdateUndoRedoButtons;
    procedure UpdateYamlEditorState;
    procedure ScheduleAutosave;
    procedure AutosaveTimerTick(Sender: TObject);
    procedure CommitDesignerMutation;

    // Events
    procedure PaletteSearchChange(Sender: TObject);
    procedure PaletteChipClick(Sender: TObject);
    procedure PaletteChipDblClick(Sender: TObject);
    procedure PaletteChipMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure CanvasSelectionChanged(Sender: TObject);
    procedure CanvasMutated(Sender: TObject);
    procedure PresetComboChange(Sender: TObject);
    procedure PaletteComboChange(Sender: TObject);
    procedure BrowseThemesBtnClick(Sender: TObject);
    procedure SavePresetBtnClick(Sender: TObject);
    procedure UndoBtnClick(Sender: TObject);
    procedure RedoBtnClick(Sender: TObject);
    procedure ResComboChange(Sender: TObject);
    procedure ToggleHudLiveClick(Sender: TObject);
    procedure PaletteToggleBtnClick(Sender: TObject);
    procedure InspectorToggleBtnClick(Sender: TObject);
    procedure YamlThemeClearBtnClick(Sender: TObject);

    procedure AnchorBtnClick(Sender: TObject);
    procedure AddWinBtnClick(Sender: TObject);
    procedure AddSecBtnClick(Sender: TObject);
    procedure AddRowBtnClick(Sender: TObject);
    procedure MoveElemBtnClick(Sender: TObject);
    procedure DeleteElemBtnClick(Sender: TObject);
    procedure InspectorControlChanged(Sender: TObject);
    procedure ChipColorBtnChanged(Sender: TObject);

    procedure SettingsControlChanged(Sender: TObject);
    procedure CustomYamlToggleChanged(Sender: TObject);
    procedure ApplyYamlBtnClick(Sender: TObject);
    procedure ResetYamlBtnClick(Sender: TObject);
    procedure OpenYamlBtnClick(Sender: TObject);
    procedure SettingsScrollResize(Sender: TObject);
    procedure ReflowSettingsTab(AW: Integer);
  public
    constructor Create(AOwnerForm: TForm; APageControl: TPageControl);
    destructor Destroy; override;

    procedure LoadConfig;
    procedure SaveConfig;
    procedure FlushPendingAutosave;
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
    procedure InsertPaletteChip(const ACatalogId: string);
    function SaveAsUserPreset(const AName: string): Boolean;
    function OwnsTabSheet(ATab: TTabSheet): Boolean;

    property DesignerTabSheet: TTabSheet read FDesignerTab;
    property SettingsTabSheet: TTabSheet read FSettingsTab;
    property Config: TMangoHudNextConfig read FConfig;
    property ThemeRegistry: TMangoHudNextThemeRegistry read FThemeRegistry;
    property CanvasCtrl: TMhDesignerCanvas read FCanvasCtrl;
    property UndoStack: TMhUndoStack read FUndoStack;
    property BrowseThemesBtn: TBitBtn read FBrowseThemesBtn;
    property YamlMemo: TMemo read FYamlMemo;
    property CustomYamlToggle: TToggleSwitch read FCustomYamlToggle;
    property OnConfigSaved: TNotifyEvent read FOnConfigSaved write FOnConfigSaved;
  end;

implementation

uses
  overlayunit;

const
  ANCHOR_VALUES: array[0..8] of TMhAnchor = (
    manTopLeft, manTopCenter, manTopRight,
    manMidLeft, manCenter, manMidRight,
    manBotLeft, manBotCenter, manBotRight
  );
  ANCHOR_GLYPHS: array[0..8] of string = (
    '↖', '↑', '↗',
    '←', '·', '→',
    '↙', '↓', '↘'
  );

{ TMangoHudNextUiHelper }

constructor TMangoHudNextUiHelper.Create(AOwnerForm: TForm; APageControl: TPageControl);
begin
  inherited Create;
  FOwnerForm := AOwnerForm;
  FPageControl := APageControl;
  FConfig := TMangoHudNextConfig.Create;
  FThemeRegistry := TMangoHudNextThemeRegistry.Create;
  FUndoStack := TMhUndoStack.Create(50);
  FUpdating := False;
  FHasPendingSave := False;

  FAutosaveTimer := TTimer.Create(nil);
  FAutosaveTimer.Enabled := False;
  FAutosaveTimer.Interval := 280;
  FAutosaveTimer.OnTimer := @AutosaveTimerTick;

  FDesignerTab := CreateTab('Designer', 0);
  FSettingsTab := CreateTab('Settings', 1);

  BuildDesignerTab;
  BuildSettingsTab;

  ReloadThemes;
  ApplyTheme;
end;

destructor TMangoHudNextUiHelper.Destroy;
begin
  FAutosaveTimer.Enabled := False;
  FAutosaveTimer.Free;
  FCanvasCtrl.Free;
  FUndoStack.Free;
  FThemeRegistry.Free;
  FConfig.Free;
  inherited Destroy;
end;

function TMangoHudNextUiHelper.CreateTab(const ACaption: string; AIdx: Integer): TTabSheet;
begin
  Result := TTabSheet.Create(FPageControl);
  Result.PageControl := FPageControl;
  Result.Caption := ACaption;
  Result.Tag := 900 + AIdx;
  Result.TabVisible := False;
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

procedure TMangoHudNextUiHelper.BuildDesignerTab;
var
  i, Col, Row: Integer;
  Lbl: TLabel;
begin
  FDesignerBg := TPanel.Create(FDesignerTab);
  FDesignerBg.Parent := FDesignerTab;
  FDesignerBg.Align := alClient;
  FDesignerBg.BevelOuter := bvNone;

  // Top Toolbar
  FToolbarPanel := TPanel.Create(FDesignerBg);
  FToolbarPanel.Parent := FDesignerBg;
  FToolbarPanel.Align := alTop;
  FToolbarPanel.Height := 42;
  FToolbarPanel.BevelOuter := bvNone;

  FPresetCombo := TComboBox.Create(FToolbarPanel);
  FPresetCombo.Parent := FToolbarPanel;
  FPresetCombo.Style := csDropDownList;
  FPresetCombo.SetBounds(8, 8, 175, 26);
  FPresetCombo.OnChange := @PresetComboChange;

  FBrowseThemesBtn := TBitBtn.Create(FToolbarPanel);
  FBrowseThemesBtn.Parent := FToolbarPanel;
  FBrowseThemesBtn.Caption := 'Browse All';
  FBrowseThemesBtn.SetBounds(189, 8, 88, 26);
  FBrowseThemesBtn.OnClick := @BrowseThemesBtnClick;

  FPaletteCombo := TComboBox.Create(FToolbarPanel);
  FPaletteCombo.Parent := FToolbarPanel;
  FPaletteCombo.Style := csDropDownList;
  FPaletteCombo.Items.Add('Stock Colors');
  FPaletteCombo.Items.Add('Goverlay Colors');
  FPaletteCombo.Items.Add('Simple White');
  FPaletteCombo.Items.Add('Afterburner');
  FPaletteCombo.ItemIndex := 0;
  FPaletteCombo.SetBounds(283, 8, 128, 26);
  FPaletteCombo.OnChange := @PaletteComboChange;

  FSavePresetBtn := TBitBtn.Create(FToolbarPanel);
  FSavePresetBtn.Parent := FToolbarPanel;
  FSavePresetBtn.Caption := 'Save Preset';
  FSavePresetBtn.SetBounds(417, 8, 92, 26);
  FSavePresetBtn.OnClick := @SavePresetBtnClick;

  FUndoBtn := TBitBtn.Create(FToolbarPanel);
  FUndoBtn.Parent := FToolbarPanel;
  FUndoBtn.Caption := '↶';
  FUndoBtn.Hint := 'Undo';
  FUndoBtn.ShowHint := True;
  FUndoBtn.SetBounds(515, 8, 30, 26);
  FUndoBtn.OnClick := @UndoBtnClick;

  FRedoBtn := TBitBtn.Create(FToolbarPanel);
  FRedoBtn.Parent := FToolbarPanel;
  FRedoBtn.Caption := '↷';
  FRedoBtn.Hint := 'Redo';
  FRedoBtn.ShowHint := True;
  FRedoBtn.SetBounds(549, 8, 30, 26);
  FRedoBtn.OnClick := @RedoBtnClick;

  FResCombo := TComboBox.Create(FToolbarPanel);
  FResCombo.Parent := FToolbarPanel;
  FResCombo.Style := csDropDownList;
  FResCombo.SetBounds(585, 8, 138, 26);
  PopulateResCombo;
  FResCombo.OnChange := @ResComboChange;

  FToggleHudBtn := TBitBtn.Create(FToolbarPanel);
  FToggleHudBtn.Parent := FToolbarPanel;
  FToggleHudBtn.Caption := 'Toggle HUD';
  FToggleHudBtn.SetBounds(729, 8, 90, 26);
  FToggleHudBtn.OnClick := @ToggleHudLiveClick;

  FPaletteToggleBtn := TBitBtn.Create(FToolbarPanel);
  FPaletteToggleBtn.Parent := FToolbarPanel;
  FPaletteToggleBtn.Caption := 'Chips';
  FPaletteToggleBtn.SetBounds(825, 8, 56, 26);
  FPaletteToggleBtn.OnClick := @PaletteToggleBtnClick;

  FInspectorToggleBtn := TBitBtn.Create(FToolbarPanel);
  FInspectorToggleBtn.Parent := FToolbarPanel;
  FInspectorToggleBtn.Caption := 'Props';
  FInspectorToggleBtn.SetBounds(885, 8, 56, 26);
  FInspectorToggleBtn.OnClick := @InspectorToggleBtnClick;

  // Main 3-Pane Body
  FDesignerBody := TPanel.Create(FDesignerBg);
  FDesignerBody.Parent := FDesignerBg;
  FDesignerBody.Align := alClient;
  FDesignerBody.BevelOuter := bvNone;

  // Left: Atomic Chip Palette
  FPalettePanel := TPanel.Create(FDesignerBody);
  FPalettePanel.Parent := FDesignerBody;
  FPalettePanel.Align := alLeft;
  FPalettePanel.Width := 215;
  FPalettePanel.BevelOuter := bvNone;

  FPaletteSearchEdit := TEdit.Create(FPalettePanel);
  FPaletteSearchEdit.Parent := FPalettePanel;
  FPaletteSearchEdit.Align := alTop;
  FPaletteSearchEdit.TextHint := 'Search chips (FPS, GPU...)';
  FPaletteSearchEdit.OnChange := @PaletteSearchChange;

  FPaletteScroll := TScrollBox.Create(FPalettePanel);
  FPaletteScroll.Parent := FPalettePanel;
  FPaletteScroll.Align := alClient;
  FPaletteScroll.BorderStyle := bsNone;
  FPaletteScroll.VertScrollBar.Tracking := True;

  FPaletteListPanel := TPanel.Create(FPaletteScroll);
  FPaletteListPanel.Parent := FPaletteScroll;
  FPaletteListPanel.Align := alTop;
  FPaletteListPanel.AutoSize := True;
  FPaletteListPanel.BevelOuter := bvNone;

  // Right: Contextual Inspector
  FInspectorPanel := TPanel.Create(FDesignerBody);
  FInspectorPanel.Parent := FDesignerBody;
  FInspectorPanel.Align := alRight;
  FInspectorPanel.Width := 255;
  FInspectorPanel.BevelOuter := bvNone;

  FBreadcrumbLbl := TLabel.Create(FInspectorPanel);
  FBreadcrumbLbl.Parent := FInspectorPanel;
  FBreadcrumbLbl.Align := alTop;
  FBreadcrumbLbl.Caption := ' Window › Section › Chip';
  FBreadcrumbLbl.Font.Style := [fsBold];
  FBreadcrumbLbl.Layout := tlCenter;
  FBreadcrumbLbl.AutoSize := False;
  FBreadcrumbLbl.Height := 26;

  // Quick action bar inside Inspector
  FWinGroup := TPanel.Create(FInspectorPanel);
  FWinGroup.Parent := FInspectorPanel;
  FWinGroup.Align := alTop;
  FWinGroup.Height := 58;
  FWinGroup.BevelOuter := bvNone;

  FAddWinBtn := TBitBtn.Create(FWinGroup);
  FAddWinBtn.Parent := FWinGroup;
  FAddWinBtn.Caption := '+Win';
  FAddWinBtn.SetBounds(4, 2, 54, 24);
  FAddWinBtn.OnClick := @AddWinBtnClick;

  FAddSecBtn := TBitBtn.Create(FWinGroup);
  FAddSecBtn.Parent := FWinGroup;
  FAddSecBtn.Caption := '+Sec';
  FAddSecBtn.SetBounds(62, 2, 54, 24);
  FAddSecBtn.OnClick := @AddSecBtnClick;

  FAddRowBtn := TBitBtn.Create(FWinGroup);
  FAddRowBtn.Parent := FWinGroup;
  FAddRowBtn.Caption := '+Row';
  FAddRowBtn.SetBounds(120, 2, 54, 24);
  FAddRowBtn.OnClick := @AddRowBtnClick;

  FDeleteElemBtn := TBitBtn.Create(FWinGroup);
  FDeleteElemBtn.Parent := FWinGroup;
  FDeleteElemBtn.Caption := 'Del';
  FDeleteElemBtn.SetBounds(178, 2, 68, 24);
  FDeleteElemBtn.OnClick := @DeleteElemBtnClick;

  FMoveUpBtn := TBitBtn.Create(FWinGroup);
  FMoveUpBtn.Parent := FWinGroup;
  FMoveUpBtn.Caption := '↑';
  FMoveUpBtn.Tag := 0;
  FMoveUpBtn.SetBounds(4, 30, 56, 24);
  FMoveUpBtn.OnClick := @MoveElemBtnClick;

  FMoveDownBtn := TBitBtn.Create(FWinGroup);
  FMoveDownBtn.Parent := FWinGroup;
  FMoveDownBtn.Caption := '↓';
  FMoveDownBtn.Tag := 1;
  FMoveDownBtn.SetBounds(64, 30, 56, 24);
  FMoveDownBtn.OnClick := @MoveElemBtnClick;

  FMoveLeftBtn := TBitBtn.Create(FWinGroup);
  FMoveLeftBtn.Parent := FWinGroup;
  FMoveLeftBtn.Caption := '←';
  FMoveLeftBtn.Tag := 2;
  FMoveLeftBtn.SetBounds(124, 30, 56, 24);
  FMoveLeftBtn.OnClick := @MoveElemBtnClick;

  FMoveRightBtn := TBitBtn.Create(FWinGroup);
  FMoveRightBtn.Parent := FWinGroup;
  FMoveRightBtn.Caption := '→';
  FMoveRightBtn.Tag := 3;
  FMoveRightBtn.SetBounds(184, 30, 62, 24);
  FMoveRightBtn.OnClick := @MoveElemBtnClick;

  FInspectorScroll := TScrollBox.Create(FInspectorPanel);
  FInspectorScroll.Parent := FInspectorPanel;
  FInspectorScroll.Align := alClient;
  FInspectorScroll.BorderStyle := bsNone;
  FInspectorScroll.VertScrollBar.Tracking := True;

  FInspectorInner := TPanel.Create(FInspectorScroll);
  FInspectorInner.Parent := FInspectorScroll;
  FInspectorInner.Align := alTop;
  FInspectorInner.Height := 520;
  FInspectorInner.BevelOuter := bvNone;

  // Window properties section in Inspector
  Lbl := TLabel.Create(FInspectorInner);
  Lbl.Parent := FInspectorInner;
  Lbl.Caption := 'Window & Quick Anchors';
  Lbl.Font.Style := [fsBold];
  Lbl.SetBounds(6, 4, 230, 18);

  for i := 0 to 8 do
  begin
    Col := i mod 3;
    Row := i div 3;
    FAnchorBtns[i] := TBitBtn.Create(FInspectorInner);
    FAnchorBtns[i].Parent := FInspectorInner;
    FAnchorBtns[i].Caption := ANCHOR_GLYPHS[i];
    FAnchorBtns[i].Tag := i;
    FAnchorBtns[i].SetBounds(6 + Col * 28, 24 + Row * 26, 26, 24);
    FAnchorBtns[i].OnClick := @AnchorBtnClick;
  end;

  FWinPosXSpin := TSpinEdit.Create(FInspectorInner);
  FWinPosXSpin.Parent := FInspectorInner;
  FWinPosXSpin.MinValue := 0; FWinPosXSpin.MaxValue := 7680;
  FWinPosXSpin.SetBounds(98, 24, 68, 24);
  FWinPosXSpin.Hint := 'Window X';
  FWinPosXSpin.OnChange := @InspectorControlChanged;

  FWinPosYSpin := TSpinEdit.Create(FInspectorInner);
  FWinPosYSpin.Parent := FInspectorInner;
  FWinPosYSpin.MinValue := 0; FWinPosYSpin.MaxValue := 4320;
  FWinPosYSpin.SetBounds(172, 24, 68, 24);
  FWinPosYSpin.Hint := 'Window Y';
  FWinPosYSpin.OnChange := @InspectorControlChanged;

  FWinDirCombo := TComboBox.Create(FInspectorInner);
  FWinDirCombo.Parent := FInspectorInner;
  FWinDirCombo.Style := csDropDownList;
  FWinDirCombo.Items.Add('Vertical');
  FWinDirCombo.Items.Add('Horizontal');
  FWinDirCombo.SetBounds(98, 52, 86, 24);
  FWinDirCombo.OnChange := @InspectorControlChanged;

  FWinGapSpin := TSpinEdit.Create(FInspectorInner);
  FWinGapSpin.Parent := FInspectorInner;
  FWinGapSpin.MinValue := 0; FWinGapSpin.MaxValue := 64;
  FWinGapSpin.SetBounds(188, 52, 52, 24);
  FWinGapSpin.Hint := 'Section Gap';
  FWinGapSpin.OnChange := @InspectorControlChanged;

  FWinBgToggle := TToggleSwitch.Create(FInspectorInner);
  FWinBgToggle.Parent := FInspectorInner;
  FWinBgToggle.Caption := 'Win BG';
  FWinBgToggle.SetBounds(98, 80, 140, 22);
  FWinBgToggle.OnChange := @InspectorControlChanged;

  // Section properties
  FSecGroup := TPanel.Create(FInspectorInner);
  FSecGroup.Parent := FInspectorInner;
  FSecGroup.SetBounds(0, 108, 246, 130);
  FSecGroup.BevelOuter := bvNone;

  Lbl := TLabel.Create(FSecGroup);
  Lbl.Parent := FSecGroup;
  Lbl.Caption := 'Section Style';
  Lbl.Font.Style := [fsBold];
  Lbl.SetBounds(6, 2, 230, 18);

  FSecBgEdit := TEdit.Create(FSecGroup);
  FSecBgEdit.Parent := FSecGroup;
  FSecBgEdit.TextHint := 'BG RGBA (e.g. 1a1d21e6)';
  FSecBgEdit.SetBounds(6, 22, 114, 24);
  FSecBgEdit.OnChange := @InspectorControlChanged;

  FSecPadSpin := TSpinEdit.Create(FSecGroup);
  FSecPadSpin.Parent := FSecGroup;
  FSecPadSpin.MinValue := 0; FSecPadSpin.MaxValue := 32;
  FSecPadSpin.Hint := 'Padding';
  FSecPadSpin.SetBounds(126, 22, 54, 24);
  FSecPadSpin.OnChange := @InspectorControlChanged;

  FSecColGapSpin := TSpinEdit.Create(FSecGroup);
  FSecColGapSpin.Parent := FSecGroup;
  FSecColGapSpin.MinValue := 0; FSecColGapSpin.MaxValue := 48;
  FSecColGapSpin.Hint := 'Col Gap';
  FSecColGapSpin.SetBounds(184, 22, 56, 24);
  FSecColGapSpin.OnChange := @InspectorControlChanged;

  FSecRowGapSpin := TSpinEdit.Create(FSecGroup);
  FSecRowGapSpin.Parent := FSecGroup;
  FSecRowGapSpin.MinValue := -4; FSecRowGapSpin.MaxValue := 32;
  FSecRowGapSpin.Hint := 'Row Gap';
  FSecRowGapSpin.SetBounds(6, 50, 56, 24);
  FSecRowGapSpin.OnChange := @InspectorControlChanged;

  FSecAccentCombo := TComboBox.Create(FSecGroup);
  FSecAccentCombo.Parent := FSecGroup;
  FSecAccentCombo.Style := csDropDownList;
  FSecAccentCombo.Items.Add('No Accent');
  FSecAccentCombo.Items.Add('Top Bar');
  FSecAccentCombo.Items.Add('Left Bar');
  FSecAccentCombo.Items.Add('Right Bar');
  FSecAccentCombo.Items.Add('Left+Right');
  FSecAccentCombo.SetBounds(66, 50, 96, 24);
  FSecAccentCombo.OnChange := @InspectorControlChanged;

  FSecAccentColorEdit := TEdit.Create(FSecGroup);
  FSecAccentColorEdit.Parent := FSecGroup;
  FSecAccentColorEdit.TextHint := 'Accent hex';
  FSecAccentColorEdit.SetBounds(166, 50, 74, 24);
  FSecAccentColorEdit.OnChange := @InspectorControlChanged;

  FSecSepToggle := TToggleSwitch.Create(FSecGroup);
  FSecSepToggle.Parent := FSecGroup;
  FSecSepToggle.Caption := 'Separator After';
  FSecSepToggle.SetBounds(6, 80, 220, 22);
  FSecSepToggle.OnChange := @InspectorControlChanged;

  // Chip properties
  FChipGroup := TPanel.Create(FInspectorInner);
  FChipGroup.Parent := FInspectorInner;
  FChipGroup.SetBounds(0, 240, 246, 260);
  FChipGroup.BevelOuter := bvNone;

  Lbl := TLabel.Create(FChipGroup);
  Lbl.Parent := FChipGroup;
  Lbl.Caption := 'Selected Chip';
  Lbl.Font.Style := [fsBold];
  Lbl.SetBounds(6, 2, 230, 18);

  FChipTextEdit := TEdit.Create(FChipGroup);
  FChipTextEdit.Parent := FChipGroup;
  FChipTextEdit.TextHint := 'Text / Label';
  FChipTextEdit.SetBounds(6, 22, 114, 24);
  FChipTextEdit.OnChange := @InspectorControlChanged;

  FChipFormatEdit := TEdit.Create(FChipGroup);
  FChipFormatEdit.Parent := FChipGroup;
  FChipFormatEdit.TextHint := 'Format (e.g. GPU %d%%)';
  FChipFormatEdit.SetBounds(124, 22, 116, 24);
  FChipFormatEdit.OnChange := @InspectorControlChanged;

  FChipColorBtn := TColorButton.Create(FChipGroup);
  FChipColorBtn.Parent := FChipGroup;
  FChipColorBtn.SetBounds(6, 52, 26, 24);
  FChipColorBtn.OnColorChanged := @ChipColorBtnChanged;

  FChipColorEdit := TEdit.Create(FChipGroup);
  FChipColorEdit.Parent := FChipGroup;
  FChipColorEdit.TextHint := 'Color hex';
  FChipColorEdit.SetBounds(36, 52, 84, 24);
  FChipColorEdit.OnChange := @InspectorControlChanged;

  FChipBgEdit := TEdit.Create(FChipGroup);
  FChipBgEdit.Parent := FChipGroup;
  FChipBgEdit.TextHint := 'Chip BG hex';
  FChipBgEdit.SetBounds(124, 52, 116, 24);
  FChipBgEdit.OnChange := @InspectorControlChanged;

  FChipFontSizeSpin := TSpinEdit.Create(FChipGroup);
  FChipFontSizeSpin.Parent := FChipGroup;
  FChipFontSizeSpin.MinValue := 0; FChipFontSizeSpin.MaxValue := 96;
  FChipFontSizeSpin.Hint := 'Font size (0 = inherit)';
  FChipFontSizeSpin.SetBounds(6, 82, 74, 24);
  FChipFontSizeSpin.OnChange := @InspectorControlChanged;

  FChipPrecisionSpin := TSpinEdit.Create(FChipGroup);
  FChipPrecisionSpin.Parent := FChipGroup;
  FChipPrecisionSpin.MinValue := -1; FChipPrecisionSpin.MaxValue := 4;
  FChipPrecisionSpin.Hint := 'Precision (-1 = auto)';
  FChipPrecisionSpin.SetBounds(84, 82, 74, 24);
  FChipPrecisionSpin.OnChange := @InspectorControlChanged;

  FChipColSpanSpin := TSpinEdit.Create(FChipGroup);
  FChipColSpanSpin.Parent := FChipGroup;
  FChipColSpanSpin.MinValue := 1; FChipColSpanSpin.MaxValue := 12;
  FChipColSpanSpin.Hint := 'ColSpan';
  FChipColSpanSpin.SetBounds(162, 82, 78, 24);
  FChipColSpanSpin.OnChange := @InspectorControlChanged;

  FChipUnitCombo := TComboBox.Create(FChipGroup);
  FChipUnitCombo.Parent := FChipGroup;
  FChipUnitCombo.Style := csDropDownList;
  FChipUnitCombo.Items.Add('Unit: Auto');
  FChipUnitCombo.Items.Add('Unit: None');
  FChipUnitCombo.Items.Add('Unit: Custom');
  FChipUnitCombo.SetBounds(6, 112, 114, 24);
  FChipUnitCombo.OnChange := @InspectorControlChanged;

  FChipAlignCombo := TComboBox.Create(FChipGroup);
  FChipAlignCombo.Parent := FChipGroup;
  FChipAlignCombo.Style := csDropDownList;
  FChipAlignCombo.Items.Add('Align: Left');
  FChipAlignCombo.Items.Add('Align: Center');
  FChipAlignCombo.Items.Add('Align: Right');
  FChipAlignCombo.SetBounds(124, 112, 116, 24);
  FChipAlignCombo.OnChange := @InspectorControlChanged;

  FChipSepRightCombo := TComboBox.Create(FChipGroup);
  FChipSepRightCombo.Parent := FChipGroup;
  FChipSepRightCombo.Style := csDropDownList;
  FChipSepRightCombo.Items.Add('Sep: None');
  FChipSepRightCombo.Items.Add('Sep: |');
  FChipSepRightCombo.Items.Add('Sep: Line');
  FChipSepRightCombo.SetBounds(6, 142, 114, 24);
  FChipSepRightCombo.OnChange := @InspectorControlChanged;

  FChipExecEdit := TEdit.Create(FChipGroup);
  FChipExecEdit.Parent := FChipGroup;
  FChipExecEdit.TextHint := 'Exec command';
  FChipExecEdit.SetBounds(6, 172, 234, 24);
  FChipExecEdit.OnChange := @InspectorControlChanged;

  // Center: WYSIWYG Canvas
  FCanvasPanel := TPanel.Create(FDesignerBody);
  FCanvasPanel.Parent := FDesignerBody;
  FCanvasPanel.Align := alClient;
  FCanvasPanel.BevelOuter := bvNone;

  FYamlThemeBanner := TPanel.Create(FCanvasPanel);
  FYamlThemeBanner.Parent := FCanvasPanel;
  FYamlThemeBanner.Align := alTop;
  FYamlThemeBanner.Height := 34;
  FYamlThemeBanner.BevelOuter := bvNone;
  FYamlThemeBanner.Visible := False;

  FYamlThemeBannerLbl := TLabel.Create(FYamlThemeBanner);
  FYamlThemeBannerLbl.Parent := FYamlThemeBanner;
  FYamlThemeBannerLbl.Align := alClient;
  FYamlThemeBannerLbl.Layout := tlCenter;
  FYamlThemeBannerLbl.Caption := '  External YAML-only theme active (HUD layout controlled by theme.yml).';

  FYamlThemeClearBtn := TBitBtn.Create(FYamlThemeBanner);
  FYamlThemeClearBtn.Parent := FYamlThemeBanner;
  FYamlThemeClearBtn.Align := alRight;
  FYamlThemeClearBtn.Width := 150;
  FYamlThemeClearBtn.Caption := 'Switch to Designer';
  FYamlThemeClearBtn.OnClick := @YamlThemeClearBtnClick;

  FCanvasPaintBox := TPaintBox.Create(FCanvasPanel);
  FCanvasPaintBox.Parent := FCanvasPanel;
  FCanvasPaintBox.Align := alClient;

  FCanvasCtrl := TMhDesignerCanvas.Create(FCanvasPaintBox);
  FCanvasCtrl.OnSelectionChanged := @CanvasSelectionChanged;
  FCanvasCtrl.OnMutated := @CanvasMutated;

  RebuildPaletteList('');
end;

procedure TMangoHudNextUiHelper.BuildSettingsTab;
var
  Lbl: TLabel;
begin
  FSettingsScroll := TScrollBox.Create(FSettingsTab);
  FSettingsScroll.Parent := FSettingsTab;
  FSettingsScroll.Align := alClient;
  FSettingsScroll.BorderStyle := bsNone;
  FSettingsScroll.VertScrollBar.Tracking := True;
  FSettingsScroll.OnResize := @SettingsScrollResize;

  FSettingsBg := TPanel.Create(FSettingsScroll);
  FSettingsBg.Parent := FSettingsScroll;
  FSettingsBg.SetBounds(0, 0, 800, 760);
  FSettingsBg.BevelOuter := bvNone;

  // Card 1: Engine & Global Options
  FSetEngineCard := TPanel.Create(FSettingsBg);
  FSetEngineCard.Parent := FSettingsBg;
  FSetEngineCard.BevelOuter := bvNone;

  Lbl := TLabel.Create(FSetEngineCard);
  Lbl.Parent := FSetEngineCard;
  Lbl.Caption := 'Engine & Global Options';
  Lbl.Font.Style := [fsBold];
  Lbl.Font.Size := 11;
  Lbl.SetBounds(14, 12, 260, 22);

  Lbl := TLabel.Create(FSetEngineCard);
  Lbl.Parent := FSetEngineCard;
  Lbl.Caption := 'Output Mode';
  Lbl.SetBounds(14, 44, 100, 20);
  FOutputCombo := TComboBox.Create(FSetEngineCard);
  FOutputCombo.Parent := FSetEngineCard;
  FOutputCombo.Style := csDropDownList;
  FOutputCombo.Items.Add('app');
  FOutputCombo.Items.Add('layer');
  FOutputCombo.Items.Add('inject');
  FOutputCombo.SetBounds(120, 40, 120, 26);
  FOutputCombo.OnChange := @SettingsControlChanged;

  Lbl := TLabel.Create(FSetEngineCard);
  Lbl.Parent := FSetEngineCard;
  Lbl.Caption := 'FPS Limit';
  Lbl.SetBounds(260, 44, 80, 20);
  FFpsLimitSpin := TFloatSpinEdit.Create(FSetEngineCard);
  FFpsLimitSpin.Parent := FSetEngineCard;
  FFpsLimitSpin.MinValue := 0; FFpsLimitSpin.MaxValue := 1000;
  FFpsLimitSpin.DecimalPlaces := 1;
  FFpsLimitSpin.SetBounds(340, 40, 90, 26);
  FFpsLimitSpin.OnChange := @SettingsControlChanged;

  Lbl := TLabel.Create(FSetEngineCard);
  Lbl.Parent := FSetEngineCard;
  Lbl.Caption := 'Font';
  Lbl.SetBounds(14, 78, 100, 20);
  FFontEdit := TEdit.Create(FSetEngineCard);
  FFontEdit.Parent := FSetEngineCard;
  FFontEdit.SetBounds(120, 74, 160, 26);
  FFontEdit.OnChange := @SettingsControlChanged;

  Lbl := TLabel.Create(FSetEngineCard);
  Lbl.Parent := FSetEngineCard;
  Lbl.Caption := 'Font Size';
  Lbl.SetBounds(295, 78, 70, 20);
  FFontSizeSpin := TSpinEdit.Create(FSetEngineCard);
  FFontSizeSpin.Parent := FSetEngineCard;
  FFontSizeSpin.MinValue := 8; FFontSizeSpin.MaxValue := 72;
  FFontSizeSpin.SetBounds(370, 74, 70, 26);
  FFontSizeSpin.OnChange := @SettingsControlChanged;

  FNoDisplayToggle := TToggleSwitch.Create(FSetEngineCard);
  FNoDisplayToggle.Parent := FSetEngineCard;
  FNoDisplayToggle.Caption := 'Start Hidden (no_display)';
  FNoDisplayToggle.SetBounds(14, 112, 220, 24);
  FNoDisplayToggle.OnChange := @SettingsControlChanged;

  FRememberFocusToggle := TToggleSwitch.Create(FSetEngineCard);
  FRememberFocusToggle.Parent := FSetEngineCard;
  FRememberFocusToggle.Caption := 'Remember Focus';
  FRememberFocusToggle.SetBounds(260, 112, 200, 24);
  FRememberFocusToggle.OnChange := @SettingsControlChanged;

  // Card 2: Hardware & Blacklist
  FSetHwCard := TPanel.Create(FSettingsBg);
  FSetHwCard.Parent := FSettingsBg;
  FSetHwCard.BevelOuter := bvNone;

  Lbl := TLabel.Create(FSetHwCard);
  Lbl.Parent := FSetHwCard;
  Lbl.Caption := 'Hardware & Blacklist';
  Lbl.Font.Style := [fsBold];
  Lbl.Font.Size := 11;
  Lbl.SetBounds(14, 12, 260, 22);

  Lbl := TLabel.Create(FSetHwCard);
  Lbl.Parent := FSetHwCard;
  Lbl.Caption := 'GPU Index';
  Lbl.SetBounds(14, 44, 80, 20);
  FGpuIdxSpin := TSpinEdit.Create(FSetHwCard);
  FGpuIdxSpin.Parent := FSetHwCard;
  FGpuIdxSpin.MinValue := 0; FGpuIdxSpin.MaxValue := 8;
  FGpuIdxSpin.SetBounds(100, 40, 70, 26);
  FGpuIdxSpin.OnChange := @SettingsControlChanged;

  Lbl := TLabel.Create(FSetHwCard);
  Lbl.Parent := FSetHwCard;
  Lbl.Caption := 'CPU Sensor';
  Lbl.SetBounds(190, 44, 85, 20);
  FCpuSensorEdit := TEdit.Create(FSetHwCard);
  FCpuSensorEdit.Parent := FSetHwCard;
  FCpuSensorEdit.SetBounds(280, 40, 160, 26);
  FCpuSensorEdit.OnChange := @SettingsControlChanged;

  Lbl := TLabel.Create(FSetHwCard);
  Lbl.Parent := FSetHwCard;
  Lbl.Caption := 'Blacklist (one executable per line)';
  Lbl.SetBounds(14, 76, 260, 20);
  FBlacklistMemo := TMemo.Create(FSetHwCard);
  FBlacklistMemo.Parent := FSetHwCard;
  FBlacklistMemo.SetBounds(14, 98, 426, 70);
  FBlacklistMemo.OnChange := @SettingsControlChanged;

  // Card 3: Advanced Custom YAML
  FSetYamlCard := TPanel.Create(FSettingsBg);
  FSetYamlCard.Parent := FSettingsBg;
  FSetYamlCard.BevelOuter := bvNone;

  Lbl := TLabel.Create(FSetYamlCard);
  Lbl.Parent := FSetYamlCard;
  Lbl.Caption := 'Advanced YAML (Opt-in Override)';
  Lbl.Font.Style := [fsBold];
  Lbl.Font.Size := 11;
  Lbl.SetBounds(14, 12, 280, 22);

  FCustomYamlToggle := TToggleSwitch.Create(FSetYamlCard);
  FCustomYamlToggle.Parent := FSetYamlCard;
  FCustomYamlToggle.Caption := 'Custom YAML Mode (manual edit)';
  FCustomYamlToggle.SetBounds(14, 40, 260, 24);
  FCustomYamlToggle.OnChange := @CustomYamlToggleChanged;

  FYamlStatusLabel := TLabel.Create(FSetYamlCard);
  FYamlStatusLabel.Parent := FSetYamlCard;
  FYamlStatusLabel.SetBounds(284, 44, 340, 20);

  FYamlMemo := TMemo.Create(FSetYamlCard);
  FYamlMemo.Parent := FSetYamlCard;
  FYamlMemo.ScrollBars := ssAutoBoth;
  FYamlMemo.WordWrap := False;
  FYamlMemo.Font.Name := 'Monospace';
  FYamlMemo.Font.Size := 9;
  FYamlMemo.SetBounds(14, 72, 600, 220);

  FApplyYamlBtn := TBitBtn.Create(FSetYamlCard);
  FApplyYamlBtn.Parent := FSetYamlCard;
  FApplyYamlBtn.Caption := 'Apply YAML';
  FApplyYamlBtn.SetBounds(14, 300, 110, 28);
  FApplyYamlBtn.OnClick := @ApplyYamlBtnClick;

  FResetYamlBtn := TBitBtn.Create(FSetYamlCard);
  FResetYamlBtn.Parent := FSetYamlCard;
  FResetYamlBtn.Caption := 'Reset to Default';
  FResetYamlBtn.SetBounds(132, 300, 130, 28);
  FResetYamlBtn.OnClick := @ResetYamlBtnClick;

  FOpenYamlBtn := TBitBtn.Create(FSetYamlCard);
  FOpenYamlBtn.Parent := FSetYamlCard;
  FOpenYamlBtn.Caption := 'Open File';
  FOpenYamlBtn.SetBounds(270, 300, 100, 28);
  FOpenYamlBtn.OnClick := @OpenYamlBtnClick;
end;

procedure TMangoHudNextUiHelper.RebuildPaletteList(const AFilter: string);
var
  i: Integer;
  Q, LastCat: string;
  Item: TMhChipCatalogItem;
  CatLbl: TLabel;
  Btn: TBitBtn;
  IsLight: Boolean;
begin
  while FPaletteListPanel.ControlCount > 0 do
    FPaletteListPanel.Controls[0].Free;

  IsLight := CurrentTheme = tmLight;
  Q := LowerCase(Trim(AFilter));
  LastCat := '';

  for i := 0 to GetChipCatalogCount - 1 do
  begin
    Item := GetChipCatalogItem(i);
    if (Q <> '') and
       (Pos(Q, LowerCase(Item.Title)) = 0) and
       (Pos(Q, LowerCase(Item.Category)) = 0) and
       (Pos(Q, LowerCase(Item.MetricKey)) = 0) then
      Continue;

    if Item.Category <> LastCat then
    begin
      LastCat := Item.Category;
      CatLbl := TLabel.Create(FPaletteListPanel);
      CatLbl.Parent := FPaletteListPanel;
      CatLbl.Align := alTop;
      CatLbl.Caption := '  ' + LastCat;
      CatLbl.Font.Style := [fsBold];
      CatLbl.Font.Size := 8;
      CatLbl.AutoSize := False;
      CatLbl.Height := 22;
      CatLbl.Layout := tlBottom;
      if IsLight then CatLbl.Font.Color := RGBToColor(71, 85, 105)
      else CatLbl.Font.Color := RGBToColor(148, 163, 184);
      CatLbl.Top := 10000;
    end;

    Btn := TBitBtn.Create(FPaletteListPanel);
    Btn.Parent := FPaletteListPanel;
    Btn.Align := alTop;
    Btn.Height := 26;
    Btn.Caption := '+ ' + Item.Title;
    Btn.Hint := Item.Description + ' (click or drag to canvas)';
    Btn.ShowHint := True;
    Btn.Tag := i;
    Btn.Top := 10000;
    Btn.OnClick := @PaletteChipClick;
    Btn.OnMouseDown := @PaletteChipMouseDown;
  end;
end;

procedure TMangoHudNextUiHelper.PopulatePresetCombo;
var
  i: Integer;
  T: TMangoHudNextTheme;
begin
  FUpdating := True;
  try
    FPresetCombo.Items.Clear;
    FPresetCombo.Items.Add('Preset: Default');
    FPresetCombo.Items.Add('Preset: FPS Only');
    FPresetCombo.Items.Add('Preset: Minimal Horizontal');
    FPresetCombo.Items.Add('Preset: Detailed');
    FPresetCombo.Items.Add('Preset: Multi-Window');
    for i := 0 to FThemeRegistry.Count - 1 do
    begin
      T := FThemeRegistry.GetTheme(i);
      if not T.IsStock then
        FPresetCombo.Items.Add('Theme: ' + T.Name);
    end;
    FPresetCombo.ItemIndex := Ord(FConfig.ActivePreset);
  finally
    FUpdating := False;
  end;
end;

procedure TMangoHudNextUiHelper.PopulateResCombo;
begin
  FResCombo.Items.Clear;
  FResCombo.Items.Add('Auto');
  FResCombo.Items.Add('1280x800 (Deck)');
  FResCombo.Items.Add('1920x1080');
  FResCombo.Items.Add('2560x1440');
  FResCombo.Items.Add('3840x2160');
  FResCombo.Items.Add('2560x1080');
  FResCombo.Items.Add('Custom...');
  FResCombo.ItemIndex := 0;
end;

procedure TMangoHudNextUiHelper.SyncInspectorFromSelection;
var
  W: TMhWindow;
  S: TMhSection;
  C: TMhChip;
  wi, si, ri, ci, i: Integer;
  Col: TColor;
  Alpha: Byte;
begin
  FUpdating := True;
  try
    wi := FCanvasCtrl.SelWin;
    si := FCanvasCtrl.SelSec;
    ri := FCanvasCtrl.SelRow;
    ci := FCanvasCtrl.SelChip;

    if (wi < 0) or (wi >= FConfig.DesignerDoc.WindowCount) then
    begin
      FBreadcrumbLbl.Caption := ' No selection';
      FSecGroup.Visible := False;
      FChipGroup.Visible := False;
      Exit;
    end;

    W := FConfig.DesignerDoc.Windows[wi];
    FBreadcrumbLbl.Caption := ' ' + W.Title;

    FWinPosXSpin.Value := W.PosX;
    FWinPosYSpin.Value := W.PosY;
    FWinGapSpin.Value := W.SectionGap;
    FWinBgToggle.Checked := W.Background;
    if W.SectionDirection = msdHorizontal then FWinDirCombo.ItemIndex := 1 else FWinDirCombo.ItemIndex := 0;

    for i := 0 to 8 do
      if W.Anchor = ANCHOR_VALUES[i] then
        FAnchorBtns[i].Font.Style := [fsBold]
      else
        FAnchorBtns[i].Font.Style := [];

    if (si >= 0) and (si < W.SectionCount) then
    begin
      S := W.Sections[si];
      FBreadcrumbLbl.Caption := FBreadcrumbLbl.Caption + ' › ' + IfThen(S.Title <> '', S.Title, 'Sec');
      FSecGroup.Visible := True;
      FSecBgEdit.Text := S.BgColor;
      FSecPadSpin.Value := S.Padding;
      FSecColGapSpin.Value := S.ColGap;
      FSecRowGapSpin.Value := S.RowGap;
      FSecAccentCombo.ItemIndex := Ord(S.AccentEdge);
      FSecAccentColorEdit.Text := S.AccentColor;
      FSecSepToggle.Checked := S.SeparatorAfter;
    end
    else
    begin
      S := nil;
      FSecGroup.Visible := False;
    end;

    if Assigned(S) and (ri >= 0) and (ri < S.RowCount) and
       (ci >= 0) and (ci < S.Rows[ri].ChipCount) then
    begin
      C := S.Rows[ri].Chips[ci];
      FBreadcrumbLbl.Caption := FBreadcrumbLbl.Caption + ' › ' + C.DisplayLabel;
      FChipGroup.Visible := True;
      FChipTextEdit.Text := C.Text;
      FChipFormatEdit.Text := C.FormatStr;
      FChipColorEdit.Text := C.Color;
      Col := ParseHexToTColor(C.Color, clWhite, Alpha);
      FChipColorBtn.ButtonColor := Col;
      FChipBgEdit.Text := C.BgColor;
      FChipFontSizeSpin.Value := C.FontSize;
      FChipPrecisionSpin.Value := C.Precision;
      FChipColSpanSpin.Value := C.ColSpan;
      FChipUnitCombo.ItemIndex := Ord(C.UnitMode);
      FChipAlignCombo.ItemIndex := Ord(C.Align);
      FChipSepRightCombo.ItemIndex := Ord(C.SeparatorRight);
      FChipExecEdit.Text := C.ExecCommand;
      FChipExecEdit.Visible := (C.Kind = mckExec);
    end
    else
      FChipGroup.Visible := False;
  finally
    FUpdating := False;
  end;
end;

procedure TMangoHudNextUiHelper.SyncSettingsFromConfig;
var
  i: Integer;
begin
  FUpdating := True;
  try
    i := FOutputCombo.Items.IndexOf(FConfig.OutputMode);
    if i < 0 then i := 0;
    FOutputCombo.ItemIndex := i;
    FFpsLimitSpin.Value := FConfig.FpsLimit;
    FFontEdit.Text := FConfig.Font;
    FFontSizeSpin.Value := FConfig.FontSize;
    FNoDisplayToggle.Checked := FConfig.NoDisplay;
    FRememberFocusToggle.Checked := FConfig.RememberFocus;
    FGpuIdxSpin.Value := FConfig.GpuIndex;
    FCpuSensorEdit.Text := FConfig.CpuSensor;
    FBlacklistMemo.Lines.Assign(FConfig.Blacklist);
    FCustomYamlToggle.Checked := FConfig.CustomYaml;
    UpdateYamlEditorState;
  finally
    FUpdating := False;
  end;
end;

procedure TMangoHudNextUiHelper.SyncConfigFromSettings;
var
  i: Integer;
  Line: string;
begin
  if FOutputCombo.ItemIndex >= 0 then
    FConfig.OutputMode := FOutputCombo.Items[FOutputCombo.ItemIndex];
  FConfig.FpsLimit := FFpsLimitSpin.Value;
  FConfig.Font := Trim(FFontEdit.Text);
  if FConfig.Font = '' then FConfig.Font := 'default';
  FConfig.FontSize := FFontSizeSpin.Value;
  FConfig.NoDisplay := FNoDisplayToggle.Checked;
  FConfig.RememberFocus := FRememberFocusToggle.Checked;
  FConfig.GpuIndex := FGpuIdxSpin.Value;
  FConfig.CpuSensor := Trim(FCpuSensorEdit.Text);
  FConfig.Blacklist.Clear;
  for i := 0 to FBlacklistMemo.Lines.Count - 1 do
  begin
    Line := Trim(FBlacklistMemo.Lines[i]);
    if Line <> '' then
      FConfig.Blacklist.Add(Line);
  end;
end;

procedure TMangoHudNextUiHelper.UpdateYamlBanner;
var
  IsYamlOnly: Boolean;
begin
  IsYamlOnly := (Trim(FConfig.ActiveTheme) <> '') and
                (not SameText(Trim(FConfig.ActiveTheme), STOCK_THEME_ID)) and
                (not FConfig.ActiveThemeIsEditable);
  FYamlThemeBanner.Visible := IsYamlOnly;
end;

procedure TMangoHudNextUiHelper.UpdateUndoRedoButtons;
begin
  FUndoBtn.Enabled := FUndoStack.CanUndo;
  FRedoBtn.Enabled := FUndoStack.CanRedo;
end;

procedure TMangoHudNextUiHelper.UpdateYamlEditorState;
begin
  FYamlMemo.ReadOnly := not FConfig.CustomYaml;
  FApplyYamlBtn.Enabled := FConfig.CustomYaml;
  if FConfig.CustomYaml then
    FYamlStatusLabel.Caption := 'Custom YAML active — Designer autosave paused'
  else
    FYamlStatusLabel.Caption := 'Auto-compiled from Designer & Settings';
  RefreshYamlPreview;
end;

procedure TMangoHudNextUiHelper.ScheduleAutosave;
begin
  FHasPendingSave := True;
  FAutosaveTimer.Enabled := False;
  FAutosaveTimer.Enabled := True;
end;

procedure TMangoHudNextUiHelper.AutosaveTimerTick(Sender: TObject);
begin
  FAutosaveTimer.Enabled := False;
  if FHasPendingSave then
  begin
    FHasPendingSave := False;
    SaveConfig;
  end;
end;

procedure TMangoHudNextUiHelper.FlushPendingAutosave;
begin
  if FAutosaveTimer.Enabled or FHasPendingSave then
  begin
    FAutosaveTimer.Enabled := False;
    FHasPendingSave := False;
    SaveConfig;
  end;
end;

procedure TMangoHudNextUiHelper.CommitDesignerMutation;
begin
  if (Trim(FConfig.ActiveTheme) <> '') and (not FConfig.ActiveThemeIsEditable) then
    FConfig.ActiveTheme := '';
  FConfig.UseDesignerLayout := True;
  FUndoStack.Push(FConfig.DesignerDoc);
  UpdateUndoRedoButtons;
  UpdateYamlBanner;
  FCanvasCtrl.Invalidate;
  SyncInspectorFromSelection;
  ScheduleAutosave;
end;

procedure TMangoHudNextUiHelper.LoadConfig;
var
  StateFile, YamlFile: string;
  i: Integer;
begin
  StateFile := TConfigManager.GetMangoHudNextStatePath;
  YamlFile := TConfigManager.GetMangoHudNextYamlPath;
  FConfig.ThemeBuiltInDir := GetBuiltInThemesDir;
  FConfig.ThemeUserDir := TConfigManager.GetMangoHudNextUserThemesDir;
  FConfig.LoadFromFile(StateFile, YamlFile);
  FConfig.ValidateActiveTheme;
  if not FConfig.UseDesignerLayout then
  begin
    FConfig.SyncDesignerFromLegacy;
    FConfig.UseDesignerLayout := True;
  end;

  FUndoStack.Reset(FConfig.DesignerDoc);
  FCanvasCtrl.SetDocument(FConfig.DesignerDoc);
  FCanvasCtrl.SetResolutionMode(FConfig.CanvasResMode);

  FUpdating := True;
  try
    i := FResCombo.Items.IndexOf(FConfig.CanvasResMode);
    if i >= 0 then FResCombo.ItemIndex := i else FResCombo.ItemIndex := 0;
    FPaletteCombo.ItemIndex := Ord(FConfig.ActiveColorTheme);
  finally
    FUpdating := False;
  end;

  SyncSettingsFromConfig;
  SyncInspectorFromSelection;
  UpdateUndoRedoButtons;
  UpdateYamlBanner;
end;

procedure TMangoHudNextUiHelper.SaveConfig;
var
  StateFile, YamlFile: string;
begin
  SyncConfigFromSettings;
  StateFile := TConfigManager.GetMangoHudNextStatePath;
  YamlFile := TConfigManager.GetMangoHudNextYamlPath;
  FConfig.SaveToFile(StateFile);
  FConfig.WriteYamlFile(YamlFile, False);
  RefreshYamlPreview;
  if Assigned(FOnConfigSaved) then
    FOnConfigSaved(Self);
end;

procedure TMangoHudNextUiHelper.ApplyTheme;
var
  IsLight: Boolean;
  BgCol, CardCol, TxtCol: TColor;
begin
  IsLight := CurrentTheme = tmLight;
  if IsLight then
  begin
    BgCol := RGBToColor(241, 245, 249);
    CardCol := RGBToColor(255, 255, 255);
    TxtCol := RGBToColor(30, 41, 59);
  end
  else
  begin
    BgCol := RGBToColor(15, 23, 42);
    CardCol := RGBToColor(24, 34, 56);
    TxtCol := RGBToColor(226, 232, 240);
  end;

  FDesignerBg.Color := BgCol;
  FToolbarPanel.Color := CardCol;
  FPalettePanel.Color := CardCol;
  FInspectorPanel.Color := CardCol;
  FCanvasPanel.Color := BgCol;
  FBreadcrumbLbl.Font.Color := TxtCol;
  FSettingsBg.Color := BgCol;
  FSetEngineCard.Color := CardCol;
  FSetHwCard.Color := CardCol;
  FSetYamlCard.Color := CardCol;

  if IsLight then
  begin
    FYamlThemeBanner.Color := RGBToColor(219, 234, 254);
    FYamlThemeBannerLbl.Font.Color := RGBToColor(30, 58, 138);
  end
  else
  begin
    FYamlThemeBanner.Color := RGBToColor(30, 58, 138);
    FYamlThemeBannerLbl.Font.Color := RGBToColor(219, 234, 254);
  end;

  FCanvasCtrl.SetTheme(IsLight);
  RebuildPaletteList(FPaletteSearchEdit.Text);
end;

procedure TMangoHudNextUiHelper.ReflowSettingsTab(AW: Integer);
var
  W, Pad: Integer;
begin
  Pad := 16;
  W := Max(480, AW - Pad * 2);
  FSettingsBg.Width := Max(AW, 520);
  FSetEngineCard.SetBounds(Pad, 12, W, 150);
  FSetHwCard.SetBounds(Pad, 174, W, 180);
  FSetYamlCard.SetBounds(Pad, 366, W, 344);
  FYamlMemo.Width := Max(280, W - 28);
  FBlacklistMemo.Width := Max(280, W - 28);
end;

procedure TMangoHudNextUiHelper.SettingsScrollResize(Sender: TObject);
begin
  ReflowSettingsTab(FSettingsScroll.ClientWidth);
end;

procedure TMangoHudNextUiHelper.Reflow(AContentW, AContentH: Integer);
begin
  if AContentW < 1100 then
  begin
    FPalettePanel.Width := 185;
    FInspectorPanel.Width := 230;
  end
  else
  begin
    FPalettePanel.Width := 215;
    FInspectorPanel.Width := 255;
  end;
  FCanvasCtrl.Invalidate;
  ReflowSettingsTab(FSettingsScroll.ClientWidth);
end;

procedure TMangoHudNextUiHelper.RefreshYamlPreview;
var
  YamlFile: string;
  SL: TStringList;
begin
  if FConfig.CustomYaml then
  begin
    YamlFile := TConfigManager.GetMangoHudNextYamlPath;
    if FileExists(YamlFile) then
    begin
      SL := TStringList.Create;
      try
        SL.LoadFromFile(YamlFile);
        FYamlMemo.Lines.Text := SL.Text;
      finally
        SL.Free;
      end;
      Exit;
    end;
  end;
  FYamlMemo.Lines.Text := FConfig.GenerateYaml;
end;

procedure TMangoHudNextUiHelper.ReloadThemes;
begin
  FThemeRegistry.ScanDirectories(GetBuiltInThemesDir, TConfigManager.GetMangoHudNextUserThemesDir);
  PopulatePresetCombo;
end;

procedure TMangoHudNextUiHelper.SelectPreset(APreset: TMangoHudNextPreset);
begin
  FConfig.ActiveTheme := '';
  FConfig.ApplyPreset(APreset);
  FConfig.UseDesignerLayout := True;
  RecalculateAnchoredWindows(FConfig.DesignerDoc, FCanvasCtrl.RefWidth, FCanvasCtrl.RefHeight);
  FUndoStack.Push(FConfig.DesignerDoc);
  FCanvasCtrl.SetDocument(FConfig.DesignerDoc);
  UpdateUndoRedoButtons;
  UpdateYamlBanner;
  SyncInspectorFromSelection;
  ScheduleAutosave;
end;

procedure TMangoHudNextUiHelper.SelectColorTheme(ATheme: TMangoHudNextColorTheme);
begin
  FConfig.ApplyColorTheme(ATheme);
  FConfig.DesignerDoc.ApplyColorPalette(
    FConfig.GpuColor, FConfig.CpuColor, FConfig.VramColor,
    FConfig.RamColor, FConfig.EngineColor, FConfig.TextColor
  );
  FUndoStack.Push(FConfig.DesignerDoc);
  UpdateUndoRedoButtons;
  FCanvasCtrl.Invalidate;
  SyncInspectorFromSelection;
  ScheduleAutosave;
end;

procedure TMangoHudNextUiHelper.SelectTheme(const AThemeId: string);
var
  Theme: TMangoHudNextTheme;
begin
  if SameText(Trim(AThemeId), STOCK_THEME_ID) then
  begin
    SelectPreset(mnpDefault);
    Exit;
  end;
  Theme := FThemeRegistry.FindById(AThemeId);
  if not Assigned(Theme) then Exit;

  FConfig.ActiveTheme := Theme.Id;
  if Theme.IsEditable and FConfig.DesignerDoc.LoadFromFile(Theme.LayoutPath) then
  begin
    FConfig.UseDesignerLayout := True;
    RecalculateAnchoredWindows(FConfig.DesignerDoc, FCanvasCtrl.RefWidth, FCanvasCtrl.RefHeight);
    FUndoStack.Push(FConfig.DesignerDoc);
    FCanvasCtrl.SetDocument(FConfig.DesignerDoc);
  end;
  UpdateUndoRedoButtons;
  UpdateYamlBanner;
  SyncInspectorFromSelection;
  ScheduleAutosave;
end;

procedure TMangoHudNextUiHelper.ClearTheme;
begin
  FConfig.ActiveTheme := '';
  FConfig.UseDesignerLayout := True;
  UpdateYamlBanner;
  ScheduleAutosave;
end;

procedure TMangoHudNextUiHelper.EditThemeInYaml(const AThemeId: string);
var
  YamlFile: string;
begin
  SelectTheme(AThemeId);
  FlushPendingAutosave;
  YamlFile := TConfigManager.GetMangoHudNextYamlPath;
  FConfig.WriteYamlFile(YamlFile, True);
  SetCustomYamlMode(True);
  FPageControl.ActivePage := FSettingsTab;
end;

procedure TMangoHudNextUiHelper.SetCustomYamlMode(AEnabled: Boolean);
begin
  FConfig.CustomYaml := AEnabled;
  FUpdating := True;
  try
    FCustomYamlToggle.Checked := AEnabled;
  finally
    FUpdating := False;
  end;
  UpdateYamlEditorState;
  SaveConfig;
end;

procedure TMangoHudNextUiHelper.InsertPaletteChip(const ACatalogId: string);
begin
  FCanvasCtrl.InsertChipFromCatalog(ACatalogId);
end;

function TMangoHudNextUiHelper.SaveAsUserPreset(const AName: string): Boolean;
var
  PngStream: TMemoryStream;
  Slug: string;
begin
  Result := False;
  if Trim(AName) = '' then Exit;
  PngStream := TMemoryStream.Create;
  try
    FCanvasCtrl.RenderPreviewPng(PngStream, 480, 270);
    Slug := SaveUserPreset(TConfigManager.GetMangoHudNextUserThemesDir, AName, FConfig.DesignerDoc, PngStream);
  finally
    PngStream.Free;
  end;
  if Slug <> '' then
  begin
    FConfig.ActiveTheme := Slug;
    ReloadThemes;
    Result := True;
  end;
end;

function TMangoHudNextUiHelper.OwnsTabSheet(ATab: TTabSheet): Boolean;
begin
  Result := Assigned(ATab) and ((ATab = FDesignerTab) or (ATab = FSettingsTab));
end;

{ Event Handlers }

procedure TMangoHudNextUiHelper.PaletteSearchChange(Sender: TObject);
begin
  RebuildPaletteList(FPaletteSearchEdit.Text);
end;

procedure TMangoHudNextUiHelper.PaletteChipClick(Sender: TObject);
var
  Item: TMhChipCatalogItem;
begin
  if not (Sender is TComponent) then Exit;
  Item := GetChipCatalogItem(TComponent(Sender).Tag);
  FCanvasCtrl.InsertChipFromCatalog(Item.Id);
end;

procedure TMangoHudNextUiHelper.PaletteChipDblClick(Sender: TObject);
begin
  PaletteChipClick(Sender);
end;

procedure TMangoHudNextUiHelper.PaletteChipMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  Item: TMhChipCatalogItem;
begin
  if (Button = mbLeft) and (Sender is TControl) then
  begin
    Item := GetChipCatalogItem(TControl(Sender).Tag);
    FCanvasCtrl.BeginExternalDrag(Item.Id);
    TControl(Sender).BeginDrag(False, 6);
  end;
end;

procedure TMangoHudNextUiHelper.CanvasSelectionChanged(Sender: TObject);
begin
  SyncInspectorFromSelection;
end;

procedure TMangoHudNextUiHelper.CanvasMutated(Sender: TObject);
begin
  CommitDesignerMutation;
end;

procedure TMangoHudNextUiHelper.PresetComboChange(Sender: TObject);
var
  Idx, ThemeIdx: Integer;
  T: TMangoHudNextTheme;
begin
  if FUpdating then Exit;
  Idx := FPresetCombo.ItemIndex;
  if (Idx >= 0) and (Idx <= 4) then
    SelectPreset(TMangoHudNextPreset(Idx))
  else if Idx >= 5 then
  begin
    ThemeIdx := Idx - 5;
    if (ThemeIdx >= 0) and (ThemeIdx < FThemeRegistry.Count) then
    begin
      // Skip Stock entry if present when indexing non-stock items
      T := nil;
      for Idx := 0 to FThemeRegistry.Count - 1 do
      begin
        if not FThemeRegistry.GetTheme(Idx).IsStock then
        begin
          if ThemeIdx = 0 then
          begin
            T := FThemeRegistry.GetTheme(Idx);
            Break;
          end;
          Dec(ThemeIdx);
        end;
      end;
      if Assigned(T) then
        SelectTheme(T.Id);
    end;
  end;
end;

procedure TMangoHudNextUiHelper.PaletteComboChange(Sender: TObject);
begin
  if FUpdating then Exit;
  if (FPaletteCombo.ItemIndex >= 0) and (FPaletteCombo.ItemIndex <= Ord(High(TMangoHudNextColorTheme))) then
    SelectColorTheme(TMangoHudNextColorTheme(FPaletteCombo.ItemIndex));
end;

procedure TMangoHudNextUiHelper.BrowseThemesBtnClick(Sender: TObject);
var
  Dlg: TMangoHudNextThemesDialog;
begin
  Dlg := TMangoHudNextThemesDialog.CreateWithRegistry(
    FOwnerForm, FThemeRegistry, GetBuiltInThemesDir,
    TConfigManager.GetMangoHudNextUserThemesDir, FConfig.ActiveTheme
  );
  try
    Dlg.ShowModal;
    if Dlg.ActionResult = tdaApply then
      SelectTheme(Dlg.SelectedThemeId)
    else if Dlg.ActionResult = tdaEditYaml then
      EditThemeInYaml(Dlg.SelectedThemeId);
  finally
    Dlg.Free;
  end;
end;

procedure TMangoHudNextUiHelper.SavePresetBtnClick(Sender: TObject);
var
  PresetName: string;
begin
  PresetName := 'My Custom HUD';
  if InputQuery('Save as Preset', 'Enter a name for your HUD preset:', PresetName) then
    if Trim(PresetName) <> '' then
      SaveAsUserPreset(Trim(PresetName));
end;

procedure TMangoHudNextUiHelper.UndoBtnClick(Sender: TObject);
begin
  if FUndoStack.Undo(FConfig.DesignerDoc) then
  begin
    FCanvasCtrl.SetDocument(FConfig.DesignerDoc);
    UpdateUndoRedoButtons;
    SyncInspectorFromSelection;
    ScheduleAutosave;
  end;
end;

procedure TMangoHudNextUiHelper.RedoBtnClick(Sender: TObject);
begin
  if FUndoStack.Redo(FConfig.DesignerDoc) then
  begin
    FCanvasCtrl.SetDocument(FConfig.DesignerDoc);
    UpdateUndoRedoButtons;
    SyncInspectorFromSelection;
    ScheduleAutosave;
  end;
end;

procedure TMangoHudNextUiHelper.ResComboChange(Sender: TObject);
var
  Sel, CustomStr: string;
begin
  if FUpdating then Exit;
  Sel := FResCombo.Text;
  if Sel = 'Auto' then
    FConfig.CanvasResMode := 'auto'
  else if Pos('1280x800', Sel) = 1 then
    FConfig.CanvasResMode := '1280x800'
  else if Sel = 'Custom...' then
  begin
    CustomStr := Format('%dx%d', [FCanvasCtrl.RefWidth, FCanvasCtrl.RefHeight]);
    if InputQuery('Canvas Resolution', 'Enter WxH (e.g. 3440x1440):', CustomStr) then
      FConfig.CanvasResMode := Trim(CustomStr)
    else
      Exit;
  end
  else
    FConfig.CanvasResMode := Sel;

  FCanvasCtrl.SetResolutionMode(FConfig.CanvasResMode);
  SyncInspectorFromSelection;
  ScheduleAutosave;
end;

procedure TMangoHudNextUiHelper.ToggleHudLiveClick(Sender: TObject);
var
  Proc: TProcess;
begin
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := 'sh';
    Proc.Parameters.Add('-c');
    Proc.Parameters.Add('mangohud-next toggle_hud 2>/dev/null || busctl --user call io.mangohud.socket /io/mangohud/socket io.mangohud.socket1 toggle_hud 2>/dev/null || true');
    Proc.Options := [poNoConsole];
    Proc.Execute;
  finally
    Proc.Free;
  end;
end;

procedure TMangoHudNextUiHelper.PaletteToggleBtnClick(Sender: TObject);
begin
  FPalettePanel.Visible := not FPalettePanel.Visible;
  FCanvasCtrl.Invalidate;
end;

procedure TMangoHudNextUiHelper.InspectorToggleBtnClick(Sender: TObject);
begin
  FInspectorPanel.Visible := not FInspectorPanel.Visible;
  FCanvasCtrl.Invalidate;
end;

procedure TMangoHudNextUiHelper.YamlThemeClearBtnClick(Sender: TObject);
begin
  ClearTheme;
end;

procedure TMangoHudNextUiHelper.AnchorBtnClick(Sender: TObject);
var
  wi, Idx: Integer;
  W: TMhWindow;
begin
  wi := FCanvasCtrl.SelWin;
  if (wi < 0) or (wi >= FConfig.DesignerDoc.WindowCount) then Exit;
  Idx := TComponent(Sender).Tag;
  if (Idx < 0) or (Idx > 8) then Exit;
  W := FConfig.DesignerDoc.Windows[wi];
  W.Anchor := ANCHOR_VALUES[Idx];
  ApplyAnchorToWindow(W, FCanvasCtrl.RefWidth, FCanvasCtrl.RefHeight);
  CommitDesignerMutation;
end;

procedure TMangoHudNextUiHelper.AddWinBtnClick(Sender: TObject);
var
  W: TMhWindow;
  S: TMhSection;
  R: TMhRow;
begin
  W := TMhWindow.Create;
  W.Title := 'Window ' + IntToStr(FConfig.DesignerDoc.WindowCount + 1);
  W.PosX := 32 + FConfig.DesignerDoc.WindowCount * 40;
  W.PosY := 32 + FConfig.DesignerDoc.WindowCount * 40;
  W.Background := True;
  S := TMhSection.Create;
  S.Title := 'Main';
  R := TMhRow.Create;
  R.AddChip(CreateChipFromCatalog('fps'));
  S.AddRow(R);
  W.AddSection(S);
  FConfig.DesignerDoc.AddWindow(W);
  FCanvasCtrl.Select(FConfig.DesignerDoc.WindowCount - 1, 0, 0, 0);
  CommitDesignerMutation;
end;

procedure TMangoHudNextUiHelper.AddSecBtnClick(Sender: TObject);
var
  wi: Integer;
  W: TMhWindow;
  S: TMhSection;
  R: TMhRow;
begin
  FConfig.DesignerDoc.EnsureNonEmpty;
  wi := Max(0, FCanvasCtrl.SelWin);
  W := FConfig.DesignerDoc.Windows[wi];
  S := TMhSection.Create;
  S.Title := 'Section ' + IntToStr(W.SectionCount + 1);
  R := TMhRow.Create;
  R.AddChip(CreateChipFromCatalog('gpu_load'));
  S.AddRow(R);
  W.AddSection(S);
  FCanvasCtrl.Select(wi, W.SectionCount - 1, 0, 0);
  CommitDesignerMutation;
end;

procedure TMangoHudNextUiHelper.AddRowBtnClick(Sender: TObject);
var
  wi, si: Integer;
  S: TMhSection;
  R: TMhRow;
begin
  FConfig.DesignerDoc.EnsureNonEmpty;
  wi := Max(0, FCanvasCtrl.SelWin);
  if FConfig.DesignerDoc.Windows[wi].SectionCount = 0 then
    FConfig.DesignerDoc.Windows[wi].AddSection(TMhSection.Create);
  si := Max(0, FCanvasCtrl.SelSec);
  S := FConfig.DesignerDoc.Windows[wi].Sections[si];
  R := TMhRow.Create;
  R.AddChip(CreateChipFromCatalog('text'));
  S.AddRow(R);
  FCanvasCtrl.Select(wi, si, S.RowCount - 1, 0);
  CommitDesignerMutation;
end;

procedure TMangoHudNextUiHelper.MoveElemBtnClick(Sender: TObject);
var
  wi, si, ri, ci, Dir: Integer;
  S: TMhSection;
  R: TMhRow;
begin
  wi := FCanvasCtrl.SelWin;
  si := FCanvasCtrl.SelSec;
  ri := FCanvasCtrl.SelRow;
  ci := FCanvasCtrl.SelChip;
  if (wi < 0) or (si < 0) then Exit;
  Dir := TComponent(Sender).Tag; // 0=Up, 1=Down, 2=Left, 3=Right
  S := FConfig.DesignerDoc.Windows[wi].Sections[si];

  if (ri >= 0) and (ri < S.RowCount) and (ci >= 0) and (ci < S.Rows[ri].ChipCount) then
  begin
    R := S.Rows[ri];
    if (Dir = 2) and (ci > 0) then
    begin
      R.MoveChip(ci, ci - 1);
      FCanvasCtrl.Select(wi, si, ri, ci - 1);
      CommitDesignerMutation;
    end
    else if (Dir = 3) and (ci < R.ChipCount - 1) then
    begin
      R.MoveChip(ci, ci + 1);
      FCanvasCtrl.Select(wi, si, ri, ci + 1);
      CommitDesignerMutation;
    end
    else if (Dir = 0) and (ri > 0) then
    begin
      S.MoveRow(ri, ri - 1);
      FCanvasCtrl.Select(wi, si, ri - 1, ci);
      CommitDesignerMutation;
    end
    else if (Dir = 1) and (ri < S.RowCount - 1) then
    begin
      S.MoveRow(ri, ri + 1);
      FCanvasCtrl.Select(wi, si, ri + 1, ci);
      CommitDesignerMutation;
    end;
  end;
end;

procedure TMangoHudNextUiHelper.DeleteElemBtnClick(Sender: TObject);
var
  wi, si, ri, ci: Integer;
  W: TMhWindow;
  S: TMhSection;
begin
  wi := FCanvasCtrl.SelWin;
  si := FCanvasCtrl.SelSec;
  ri := FCanvasCtrl.SelRow;
  ci := FCanvasCtrl.SelChip;
  if (wi < 0) or (wi >= FConfig.DesignerDoc.WindowCount) then Exit;
  W := FConfig.DesignerDoc.Windows[wi];

  if (si >= 0) and (si < W.SectionCount) then
  begin
    S := W.Sections[si];
    if (ri >= 0) and (ri < S.RowCount) and (ci >= 0) and (ci < S.Rows[ri].ChipCount) then
    begin
      S.Rows[ri].DeleteChip(ci);
      if S.Rows[ri].ChipCount = 0 then
        S.DeleteRow(ri);
    end
    else if (ri >= 0) and (ri < S.RowCount) then
      S.DeleteRow(ri)
    else
      W.DeleteSection(si);
  end
  else
    FConfig.DesignerDoc.DeleteWindow(wi);

  FConfig.DesignerDoc.EnsureNonEmpty;
  FCanvasCtrl.ClampSelection;
  CommitDesignerMutation;
end;

procedure TMangoHudNextUiHelper.InspectorControlChanged(Sender: TObject);
var
  wi, si, ri, ci: Integer;
  W: TMhWindow;
  S: TMhSection;
  C: TMhChip;
begin
  if FUpdating then Exit;
  wi := FCanvasCtrl.SelWin;
  si := FCanvasCtrl.SelSec;
  ri := FCanvasCtrl.SelRow;
  ci := FCanvasCtrl.SelChip;
  if (wi < 0) or (wi >= FConfig.DesignerDoc.WindowCount) then Exit;

  W := FConfig.DesignerDoc.Windows[wi];
  W.PosX := FWinPosXSpin.Value;
  W.PosY := FWinPosYSpin.Value;
  W.SectionGap := FWinGapSpin.Value;
  W.Background := FWinBgToggle.Checked;
  if FWinDirCombo.ItemIndex = 1 then W.SectionDirection := msdHorizontal else W.SectionDirection := msdVertical;

  if (si >= 0) and (si < W.SectionCount) then
  begin
    S := W.Sections[si];
    S.BgColor := Trim(FSecBgEdit.Text);
    S.Padding := FSecPadSpin.Value;
    S.ColGap := FSecColGapSpin.Value;
    S.RowGap := FSecRowGapSpin.Value;
    if FSecAccentCombo.ItemIndex >= 0 then
      S.AccentEdge := TMhAccentEdge(FSecAccentCombo.ItemIndex);
    S.AccentColor := Trim(FSecAccentColorEdit.Text);
    S.SeparatorAfter := FSecSepToggle.Checked;

    if (ri >= 0) and (ri < S.RowCount) and (ci >= 0) and (ci < S.Rows[ri].ChipCount) then
    begin
      C := S.Rows[ri].Chips[ci];
      C.Text := FChipTextEdit.Text;
      C.FormatStr := FChipFormatEdit.Text;
      C.Color := Trim(FChipColorEdit.Text);
      C.BgColor := Trim(FChipBgEdit.Text);
      C.FontSize := FChipFontSizeSpin.Value;
      C.Precision := FChipPrecisionSpin.Value;
      C.ColSpan := FChipColSpanSpin.Value;
      if FChipUnitCombo.ItemIndex >= 0 then C.UnitMode := TMhUnitMode(FChipUnitCombo.ItemIndex);
      if FChipAlignCombo.ItemIndex >= 0 then C.Align := TMhAlign(FChipAlignCombo.ItemIndex);
      if FChipSepRightCombo.ItemIndex >= 0 then C.SeparatorRight := TMhSepRight(FChipSepRightCombo.ItemIndex);
      C.ExecCommand := FChipExecEdit.Text;
    end;
  end;

  CommitDesignerMutation;
end;

procedure TMangoHudNextUiHelper.ChipColorBtnChanged(Sender: TObject);
var
  C: TColor;
begin
  if FUpdating then Exit;
  C := ColorToRGB(FChipColorBtn.ButtonColor);
  FChipColorEdit.Text := LowerCase(Format('%.2x%.2x%.2x', [Red(C), Green(C), Blue(C)]));
end;

procedure TMangoHudNextUiHelper.SettingsControlChanged(Sender: TObject);
begin
  if FUpdating then Exit;
  ScheduleAutosave;
end;

procedure TMangoHudNextUiHelper.CustomYamlToggleChanged(Sender: TObject);
begin
  if FUpdating then Exit;
  SetCustomYamlMode(FCustomYamlToggle.Checked);
end;

procedure TMangoHudNextUiHelper.ApplyYamlBtnClick(Sender: TObject);
var
  YamlFile: string;
begin
  YamlFile := TConfigManager.GetMangoHudNextYamlPath;
  FConfig.CustomYaml := True;
  FConfig.WriteRawYamlFile(YamlFile, FYamlMemo.Lines.Text);
  FConfig.SaveToFile(TConfigManager.GetMangoHudNextStatePath);
  if Assigned(FOnConfigSaved) then
    FOnConfigSaved(Self);
end;

procedure TMangoHudNextUiHelper.ResetYamlBtnClick(Sender: TObject);
begin
  FConfig.CustomYaml := False;
  FConfig.ApplyPreset(mnpDefault);
  FConfig.UseDesignerLayout := True;
  FUndoStack.Reset(FConfig.DesignerDoc);
  FCanvasCtrl.SetDocument(FConfig.DesignerDoc);
  SyncSettingsFromConfig;
  SyncInspectorFromSelection;
  SaveConfig;
end;

procedure TMangoHudNextUiHelper.OpenYamlBtnClick(Sender: TObject);
var
  YamlFile: string;
begin
  YamlFile := TConfigManager.GetMangoHudNextYamlPath;
  if not FileExists(YamlFile) then
    FConfig.WriteYamlFile(YamlFile, True);
  OpenDocument(YamlFile);
end;

end.
