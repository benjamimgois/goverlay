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

    // 3 Tab sheets
    FPresetTab: TTabSheet;
    FDesignerTab: TTabSheet;
    FSettingsTab: TTabSheet;

    // Presets tab gallery
    FPresetsScrollBox: TScrollBox;
    FPresetsWrapper: TPanel;
    FLayoutsHeaderLbl: TLabel;
    FLayoutsOverrideLbl: TLabel;
    FColorHeaderLbl: TLabel;
    FThemesHeaderLbl: TLabel;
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
    FPresetBrowseThemesBtn: TBitBtn;
    FClearThemeBtn: TBitBtn;
    FActiveThemePreview: TPicture;
    FActiveThemeCardId: string;
    FVisibleThemeCardCount: Integer;
    FHoveredPresetCard: TPanel;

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
    procedure BuildPresetsTab;
    procedure BuildDesignerTab;
    procedure BuildSettingsTab;
    procedure RebuildPaletteList(const AFilter: string);
    procedure PopulatePresetCombo;
    procedure SyncPresetComboFromConfig;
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

    // Presets tab rendering & events
    procedure PresetCardClick(Sender: TObject);
    procedure PresetCardMouseEnter(Sender: TObject);
    procedure PresetCardMouseLeave(Sender: TObject);
    procedure PresetsScrollBoxResize(Sender: TObject);
    procedure PresetsWrapperPaint(Sender: TObject);
    procedure DrawCardChrome(ACard: TPanel; AIsSelected, AIsHovered: Boolean;
      AShowBottomAccent: Boolean = True; ADimmed: Boolean = False);
    procedure DrawLayoutPreview(ACanvas: TCanvas; ACardIdx: Integer; AIsLight: Boolean);
    procedure LayoutCardPaint(Sender: TObject);
    procedure ColorCardPaint(Sender: TObject);
    procedure ActiveThemeCardPaint(Sender: TObject);
    procedure LayoutActiveThemeCard;
    procedure RefreshThemeStrip;
    procedure UpdatePresetCardStyles;
    procedure StyleActiveThemeButtons;
    procedure ClearThemeBtnClick(Sender: TObject);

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
    procedure ReloadLiveConfig;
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
    function GetThemeCardId(AIndex: Integer): string;

    property PresetTabSheet: TTabSheet read FPresetTab;
    property DesignerTabSheet: TTabSheet read FDesignerTab;
    property SettingsTabSheet: TTabSheet read FSettingsTab;
    property Config: TMangoHudNextConfig read FConfig;
    property ThemeRegistry: TMangoHudNextThemeRegistry read FThemeRegistry;
    property CanvasCtrl: TMhDesignerCanvas read FCanvasCtrl;
    property UndoStack: TMhUndoStack read FUndoStack;
    property BrowseThemesBtn: TBitBtn read FBrowseThemesBtn;
    property PresetBrowseThemesBtn: TBitBtn read FPresetBrowseThemesBtn;
    property ClearThemeBtn: TBitBtn read FClearThemeBtn;
    property ActiveThemeCard: TPanel read FActiveThemeCard;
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
  PRESET_WRAPPER_W     = 829;
  PRESET_OUTER_PAD     = 20;
  PRESET_CARD_GAP      = 14;
  PRESET_CARD_W        = 134;
  PRESET_CARD_H        = 134;
  ACTIVE_THEME_CARD_H  = 98;
  ACTIVE_THEME_THUMB_W = 152;
  PRESET_MIN_GAP       = 8;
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

function CapitalizeWord(const S: string): string;
var
  T: string;
begin
  T := Trim(S);
  if T = '' then Exit('');
  Result := UpperCase(T[1]) + LowerCase(Copy(T, 2, Length(T) - 1));
end;

{ TMangoHudNextUiHelper }

constructor TMangoHudNextUiHelper.Create(AOwnerForm: TForm; APageControl: TPageControl);
begin
  inherited Create;
  FOwnerForm := AOwnerForm;
  FPageControl := APageControl;
  FConfig := TMangoHudNextConfig.Create;
  FThemeRegistry := TMangoHudNextThemeRegistry.Create;
  FUndoStack := TMhUndoStack.Create(50);
  FActiveThemePreview := TPicture.Create;
  FActiveThemeCardId := '';
  FVisibleThemeCardCount := 0;
  FHoveredPresetCard := nil;
  FUpdating := False;
  FHasPendingSave := False;

  FAutosaveTimer := TTimer.Create(nil);
  FAutosaveTimer.Enabled := False;
  FAutosaveTimer.Interval := 280;
  FAutosaveTimer.OnTimer := @AutosaveTimerTick;

  FPresetTab := CreateTab('Presets', 0);
  FDesignerTab := CreateTab('Designer', 1);
  FSettingsTab := CreateTab('Settings', 2);

  BuildPresetsTab;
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
  FActiveThemePreview.Free;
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
  FPresetsScrollBox.Color := RGBToColor(15, 23, 42);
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

  FPresetBrowseThemesBtn := TBitBtn.Create(FActiveThemeCard);
  FPresetBrowseThemesBtn.Parent := FActiveThemeCard;
  FPresetBrowseThemesBtn.Caption := 'Browse All (0) →';
  FPresetBrowseThemesBtn.Cursor := crHandPoint;
  FPresetBrowseThemesBtn.OnClick := @BrowseThemesBtnClick;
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
  finally
    FUpdating := False;
  end;
  SyncPresetComboFromConfig;
end;

procedure TMangoHudNextUiHelper.SyncPresetComboFromConfig;
var
  i, ThemeIdx: Integer;
  T: TMangoHudNextTheme;
begin
  FUpdating := True;
  try
    FPresetCombo.ItemIndex := Ord(FConfig.ActivePreset);
    if Trim(FConfig.ActiveTheme) <> '' then
    begin
      ThemeIdx := 5;
      for i := 0 to FThemeRegistry.Count - 1 do
      begin
        T := FThemeRegistry.GetTheme(i);
        if not T.IsStock then
        begin
          if SameText(T.Id, FConfig.ActiveTheme) then
          begin
            FPresetCombo.ItemIndex := ThemeIdx;
            Break;
          end;
          Inc(ThemeIdx);
        end;
      end;
    end;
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
  SyncPresetComboFromConfig;
  RefreshThemeStrip;
  UpdatePresetCardStyles;
end;

procedure TMangoHudNextUiHelper.SaveConfig;
var
  StateFile, YamlFile: string;
begin
  SyncConfigFromSettings;
  StateFile := TConfigManager.GetMangoHudNextStatePath;
  YamlFile := TConfigManager.GetMangoHudNextYamlPath;
  FConfig.SaveToFile(StateFile);
  if FConfig.WriteYamlFile(YamlFile, False) then
    ReloadLiveConfig;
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
  if Assigned(FPresetsScrollBox) then
  begin
    FPresetsScrollBox.Color := BgCol;
    ApplyModernScrollBarStylesheet(FPresetsScrollBox);
  end;
  if Assigned(FPresetsWrapper) then
    FPresetsWrapper.Invalidate;
  RefreshThemeStrip;
  UpdatePresetCardStyles;
  StyleActiveThemeButtons;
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
  MainForm: Tgoverlayform;
begin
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

    GridW := Max(680, ViewW - 2 * PRESET_OUTER_PAD);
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
        TopPad := Max(MainForm.FMangoHudNextMissingBanner.Top +
          MainForm.FMangoHudNextMissingBanner.Height + 16, TopPad);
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
    FPresetsWrapper.SetBounds(PRESET_OUTER_PAD, 0, GridW, TotalH);

    UpdatePresetCardStyles;
  end;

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
  RefreshThemeStrip;
  UpdatePresetCardStyles;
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
  SyncPresetComboFromConfig;
  RefreshThemeStrip;
  UpdatePresetCardStyles;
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
  FUpdating := True;
  try
    FPaletteCombo.ItemIndex := Ord(FConfig.ActiveColorTheme);
  finally
    FUpdating := False;
  end;
  FCanvasCtrl.Invalidate;
  SyncPresetComboFromConfig;
  RefreshThemeStrip;
  UpdatePresetCardStyles;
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
  SyncPresetComboFromConfig;
  RefreshThemeStrip;
  UpdatePresetCardStyles;
  SyncInspectorFromSelection;
  ScheduleAutosave;
end;

procedure TMangoHudNextUiHelper.ClearTheme;
begin
  FConfig.ActiveTheme := '';
  FConfig.UseDesignerLayout := True;
  UpdateYamlBanner;
  SyncPresetComboFromConfig;
  RefreshThemeStrip;
  UpdatePresetCardStyles;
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
  SyncPresetComboFromConfig;
  RefreshThemeStrip;
  UpdatePresetCardStyles;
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
  Result := Assigned(ATab) and
    ((ATab = FPresetTab) or (ATab = FDesignerTab) or (ATab = FSettingsTab));
end;

function TMangoHudNextUiHelper.GetThemeCardId(AIndex: Integer): string;
begin
  if AIndex = 0 then
    Result := FActiveThemeCardId
  else
    Result := '';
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
    P.Canvas.Brush.Color := RGBToColor(241, 245, 249)
  else
    P.Canvas.Brush.Color := RGBToColor(15, 23, 42);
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
    BgClear := RGBToColor(241, 245, 249);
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
    BgClear := RGBToColor(15, 23, 42);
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
  IsSelected := (FActiveThemeCardId <> '') and (not FConfig.CustomYaml);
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
      else if Assigned(FPresetBrowseThemesBtn) then
        MaxRight := FPresetBrowseThemesBtn.Left - 12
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

procedure TMangoHudNextUiHelper.LayoutActiveThemeCard;
var
  CardW, CardH, RightLimit, TextX, TextW: Integer;
begin
  if not Assigned(FActiveThemeCard) then Exit;
  CardW := Max(320, FActiveThemeCard.Width);
  CardH := Max(60, FActiveThemeCard.Height);

  if Assigned(FPresetBrowseThemesBtn) then
    FPresetBrowseThemesBtn.SetBounds(CardW - 168, (CardH - 34) div 2, 156, 34);
  if Assigned(FClearThemeBtn) then
    FClearThemeBtn.SetBounds(CardW - 252, (CardH - 34) div 2, 76, 34);

  if Assigned(FClearThemeBtn) and FClearThemeBtn.Visible then
    RightLimit := FClearThemeBtn.Left - 14
  else if Assigned(FPresetBrowseThemesBtn) then
    RightLimit := FPresetBrowseThemesBtn.Left - 14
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
  if Assigned(FPresetBrowseThemesBtn) then
    FPresetBrowseThemesBtn.Caption := Format('Browse All (%d) →', [FThemeRegistry.Count]);

  FActiveThemePreview.Clear;
  Theme := nil;
  if not FConfig.CustomYaml then
  begin
    if Trim(FConfig.ActiveTheme) <> '' then
      Theme := FThemeRegistry.FindById(FConfig.ActiveTheme);
    if not Assigned(Theme) then
      Theme := FThemeRegistry.FindById(STOCK_THEME_ID);
  end;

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
      FClearThemeBtn.Visible := not Theme.IsStock;
    if Assigned(FActiveThemeCard) then
    begin
      FActiveThemeCard.Hint := Theme.Description;
      if FActiveThemeCard.Hint = '' then FActiveThemeCard.Hint := Theme.Name;
    end;
    if Assigned(FLayoutsOverrideLbl) then
    begin
      if Theme.IsStock then
      begin
        FLayoutsOverrideLbl.Caption := '';
        FLayoutsOverrideLbl.Visible := False;
      end
      else
      begin
        FLayoutsOverrideLbl.Caption := '·  Overridden by ' + Theme.Name + ' (click a layout to switch back)';
        FLayoutsOverrideLbl.Visible := True;
      end;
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

  if Assigned(FPresetBrowseThemesBtn) then
  begin
    if IsLight then FPresetBrowseThemesBtn.Font.Color := RGBToColor(2, 132, 199)
    else FPresetBrowseThemesBtn.Font.Color := RGBToColor(125, 211, 252);
    {$IFDEF LCLqt6}
    if FPresetBrowseThemesBtn.HandleAllocated then
      QWidget_setStyleSheet(TQtWidget(FPresetBrowseThemesBtn.Handle).Widget, @PrimarySS);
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

procedure TMangoHudNextUiHelper.ClearThemeBtnClick(Sender: TObject);
begin
  ClearTheme;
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

procedure TMangoHudNextUiHelper.ReloadLiveConfig;
var
  Proc: TProcess;
begin
  // Fire-and-forget: no-op when no mangohud-next server/preview is running.
  // Explicit reload makes a running preview pick up newly saved YAML even
  // when its file watch missed the write.
  if GetEnvironmentVariable('GOVERLAY_TEST') = '1' then Exit;
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := 'sh';
    Proc.Parameters.Add('-c');
    Proc.Parameters.Add('mangohudctl set reload_config true 2>/dev/null || true');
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
  if FConfig.WriteRawYamlFile(YamlFile, FYamlMemo.Lines.Text) then
    ReloadLiveConfig;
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
