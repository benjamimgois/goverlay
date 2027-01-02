unit mangohud_next_ui;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, StrUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls, Menus,
  Buttons, ComCtrls, Spin, Math, LCLIntf, LCLType, Process,
  themeunit, constants, configmanager, toggle_switch,
  mangohud_next_config, mangohud_next_themes, goverlay_strings,
  mangohud_next_designer_model, mangohud_next_designer_canvas,
  mangohud_next_designer_tokens, mangohud_next_discovery,
  mangohud_next_yaml_editor, systemdetector;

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

    // Themes mural (first subtab; replaces the old Presets gallery strip)
    FMuralToolbar: TPanel;
    FMuralSearchEdit: TEdit;
    FMuralChips: array[0..3] of TBitBtn;
    FMasterToggle: TToggleSwitch;
    FOnMasterToggleChange: TNotifyEvent;
    FMuralHintPanel: TPanel;
    FMuralFocusThemeId: string;
    FMuralNavActive: Boolean;
    FMuralFilter: string;
    FMuralEmptyLbl: TLabel;
    FMuralVisibleCount: Integer;
    FMuralAnimTimer: TTimer;
    FMuralAnimStart: QWord;
    FMuralCards: array of record
      Theme: TMangoHudNextTheme;
      Section: string;
      Panel: TPanel;
      Img: TImage;
      NameLbl: TLabel;
      MetaLbl: TLabel;
      ScaleDownBtn: TBitBtn;
      ScaleUpBtn: TBitBtn;
      ScaleLbl: TLabel;
      IsMatched: Boolean;
      WasVisible: Boolean;
      FromLeft: Integer;
      FromTop: Integer;
      ToLeft: Integer;
      ToTop: Integer;
      ToW: Integer;
      ToH: Integer;
      StaggerIdx: Integer;
    end;
    FMuralHeaders: array of record
      Section: string;
      BaseCaption: string;
      Lbl: TLabel;
    end;


    // Debounced autosave
    FAutosaveTimer: TTimer;
    FHasPendingSave: Boolean;

    // Theme registry
    FThemeRegistry: TMangoHudNextThemeRegistry;

    // Designer tab containers & toolbar
    FDesignerBg: TPanel;
    FToolbarPanel: TPanel;
    FSavePresetBtn: TBitBtn;
    FUndoBtn: TBitBtn;
    FRedoBtn: TBitBtn;
    FResCombo: TComboBox;
    FCanvasResLbl: TLabel;
    FSaveStateLbl: TLabel;
    FZoomOutBtn: TBitBtn;
    FZoomFitBtn: TBitBtn;
    FZoomPctBtn: TBitBtn;
    FZoomInBtn: TBitBtn;
    FPaletteArrowBtn: TBitBtn;
    FInspectorArrowBtn: TBitBtn;
    FPanelAnimTimer: TTimer;
    FAnimPanel: TPanel;
    FAnimFromW, FAnimToW, FAnimStep: Integer;
    FPaletteTargetW, FInspectorTargetW: Integer;
    FPaletteCollapsed: TStringList;
    FPaletteLastW: Integer;
    FPaletteEntries: array of record
      Ctrl: TControl;
      Cat: string;
      CatCount: Integer;
      IsHeader: Boolean;
      ExpTop: Integer;
    end;
    FPaletteCounts: array of Integer;
    FPaletteSearchRow: TPanel;
    FPaletteSearchGlyph: TLabel;
    FPaletteClearLbl: TLabel;
    FPaletteCountLbl: TLabel;
    FHoveredPaletteCard: TPanel;
    FPaletteGridMode: Boolean;
    FPaletteListBtn: TBitBtn;
    FPaletteGridBtn: TBitBtn;
    FPaletteVisible: array of Integer;
    FPaletteFocusIdx: Integer;
    FPaletteFocusCard: TPanel;
    FPaletteAnimTimer: TTimer;
    FPaletteRefreshTimer: TTimer;
    FPaletteGroups: array of record
      Cat: string;
      Panel: TPanel;
      ExpH: Integer; // fully-expanded panel height (incl. trailing gap)
    end;
    FPaletteAnimFromTop, FPaletteAnimToTop: array of Integer;
    FPaletteAnimFromGH, FPaletteAnimToGH: array of Integer;
    FPaletteAnimFromH, FPaletteAnimToH: Integer;
    FPaletteAnimStart: QWord;
    FInspectorLevel: Integer; // -1 = follow canvas selection; 0..3 = explicit segment
    FCoalesceCtrl: TObject;
    FPrevAppKeyDown: TKeyEvent;
    FAppKeyHookInstalled: Boolean;

    FYamlThemeBanner: TPanel;
    FYamlThemeBannerLbl: TLabel;
    FYamlThemeClearBtn: TBitBtn;

    FRaplPowerBanner: TPanel;
    FRaplAccentBar: TShape;
    FRaplIconLbl, FRaplTitleLbl, FRaplDescLbl: TLabel;
    FRaplEnableBtn, FRaplDismissBtn: TBitBtn;
    FMockRaplPowerState: Integer;

    // Runtime metric discovery (see mangohud_next_discovery)
    FDiscoveryState: TMhDiscoveryState;
    FDiscoveryThread: TMhDiscoveryThread;
    FDiscoveryPopupShown: Boolean;

    FDesignerBody: TPanel;
    FPalettePanel: TPanel;
    FPaletteSearchEdit: TEdit;
    FPaletteScroll: TScrollBox;
    FPaletteListPanel: TPanel;
    FCanvasPanel: TPanel;
    FCanvasPaintBox: TPaintBox;
    FCanvasCtrl: TMhDesignerCanvas;
    FCanvasMenu: TPopupMenu;
    FMenuMoveUp, FMenuMoveDown, FMenuMoveLeft, FMenuMoveRight: TMenuItem;
    FMenuMoveSecUp, FMenuMoveSecDown: TMenuItem;
    FMenuAddWindow, FMenuAddSection, FMenuAddRow: TMenuItem;
    FMenuSelect: TMenuItem;
    FMenuSelectWindow, FMenuSelectSection, FMenuSelectRow, FMenuSelectChip: TMenuItem;
    FMenuDelete: TMenuItem;
    FMenuSep1, FMenuSep2, FMenuSep3: TMenuItem;
    FUndoStack: TMhUndoStack;
    // Internal canvas clipboard for Ctrl+C/X/V (owned clones)
    FClipKind: TMhSelectionLevel;
    FClipWindow: TMhWindow;
    FClipSection: TMhSection;
    FClipRow: TMhRow;
    FClipChip: TMhChip;

    // Inspector pane
    FInspectorPanel: TPanel;
    FInspectorScroll: TScrollBox;
    FInspectorInner: TPanel;
    FBreadcrumbLbl: TLabel;
    FSegButtons: array[0..3] of TBitBtn; // Window, Section, Row, Chip
    FAddWinBtn, FAddSecBtn, FAddRowBtn: TBitBtn;
    FMoveUpBtn, FMoveDownBtn, FMoveLeftBtn, FMoveRightBtn, FDeleteElemBtn: TBitBtn;

    // Status footer in canvas panel (clickable breadcrumb + live indicator)
    FStatusPanel: TPanel;
    FStatusSegLbls: array[0..3] of TLabel;
    FStatusLiveLbl: TLabel;
    FStatusCountsLbl: TLabel;
    FStatusModeLbl: TLabel;
    FSaveStateText: string;
    FSaveStateSaved: Boolean;
    FModeLabelsBtn: TBitBtn;
    FModeValuesBtn: TBitBtn;
    FRestoreThemeBtn: TBitBtn;

    // Window inspector controls
    FWinGroup: TPanel;
    FWinPropsGroup: TPanel;
    FWinAdvancedPanel: TPanel;
    FWinAdvToggle: TBitBtn;
    FWinAdvExpanded: Boolean;
    FSecAdvancedPanel: TPanel;
    FSecAdvToggle: TBitBtn;
    FSecAdvExpanded: Boolean;
    FChipAdvancedPanel: TPanel;
    FChipAdvToggle: TBitBtn;
    FChipAdvExpanded: Boolean;
    FAdvAnimTimer: TTimer;
    FAdvAnimPanel, FAdvAnimGroup: TPanel;
    FAdvAnimFromH, FAdvAnimToH, FAdvAnimFromGH, FAdvAnimToGH, FAdvAnimFullH, FAdvAnimStep: Integer;
    FAdvAnimExpand: Boolean;
    FSecBgBtn: TColorButton;
    FSecAccentBtn: TColorButton;
    FChipBgBtn: TColorButton;
    FRowGroup: TPanel;
    FAnchorBtns: array[0..8] of TBitBtn;
    FWinPosXSpin, FWinPosYSpin, FWinGapSpin, FWinScaleSpin: TSpinEdit;
    FSecScaleSpin: TSpinEdit;
    FWinBgToggle: TToggleSwitch;
    FWinDirBtns: array[0..1] of TBitBtn;
    FWinDirSel: Integer;
    FWinScaleBar: TTrackBar;
    FSecScaleBar: TTrackBar;
    FSecAccentBtns: array[0..4] of TBitBtn;
    FSecAccentSel: Integer;
    FChipAlignBtns: array[0..3] of TBitBtn;
    FChipAlignSel: Integer;
    FChipSepBtns: array[0..2] of TBitBtn;
    FChipSepSel: Integer;
    FChipBorderBtns: array[0..3] of TBitBtn;
    FChipBorderMask: Integer;
    FChipBorderColorEdit: TEdit;
    FChipBorderColorBtn: TColorButton;
    FChipBorderAlphaSpin: TSpinEdit;
    FChipBorderThickSpin: TSpinEdit;
    FRowBgEdit: TEdit;
    FRowBgBtn: TColorButton;
    FRowBgAlphaSpin, FSecBgAlphaSpin, FSecAccentAlphaSpin: TSpinEdit;
    FChipColorAlphaSpin, FChipBgAlphaSpin: TSpinEdit;
    FRowPadSpin, FRowColGapSpin: TSpinEdit;
    FRowPadLbl, FRowColGapLbl: TLabel;
    FChipCustomUnitEdit: TEdit;
    FChipCustomUnitLbl: TLabel;
    FEmptyLbl: TLabel;
    FInspTabCounter: Integer;
    FChipGroupCollapsedH, FChipAdvFullH: Integer;

    // Section inspector controls
    FSecGroup: TPanel;
    FSecBgEdit: TEdit;
    FSecPadSpin, FSecColGapSpin, FSecRowGapSpin: TSpinEdit;
    FSecAccentColorEdit: TEdit;
    FSecSepToggle: TToggleSwitch;

    // Chip inspector controls
    FChipGroup: TPanel;
    FChipTextEdit, FChipFormatEdit, FChipColorEdit, FChipBgEdit, FChipExecEdit: TEdit;
    FChipColorBtn: TColorButton;
    FChipFontSizeSpin, FChipPrecisionSpin, FChipColSpanSpin: TSpinEdit;
    FChipUnitCombo: TComboBox;

    // Settings tab controls
    FSettingsScroll: TScrollBox;
    FSettingsBg: TPanel;
    FSetEngineCard, FSetHwCard, FSetYamlCard: TPanel;
    FSetEngineHeaderLbl, FSetHwHeaderLbl, FSetYamlHeaderLbl: TLabel;
    FSetOutLbl, FSetFpsLbl, FSetFontLbl, FSetFontSizeLbl, FSetScaleLbl: TLabel;
    FSetLiveLbl: TLabel;
    FSetGpuLbl, FSetCpuSensorLbl, FSetBlacklistLbl: TLabel;
    FOutputCombo: TComboBox;
    FFpsLimitSpin: TSpinEdit;
    FFpsHintLbl: TLabel;
    FFontCombo: TComboBox;
    FFontPaths: TStringList;
    FFontSizeSpin: TSpinEdit;
    FGlobalScaleTrack: TTrackBar;
    FGlobalScaleValLbl: TLabel;
    FNoDisplayToggle, FRememberFocusToggle: TToggleSwitch;
    FLiveToggleBtn, FLiveShowBtn, FLiveHideBtn: TBitBtn;
    FDiscoveredItemsBtn: TBitBtn;
    FGpuModeCombo: TComboBox;
    FCpuSensorCombo: TComboBox;
    FBlacklistMemo: TMemo;
    FBlacklistResetBtn: TBitBtn;

    // Discovered Options card (runtime-detected options from mangohud-server)
    FSetDiscOptCard: TPanel;
    FSetDiscOptHeaderLbl, FSetDiscOptHintLbl: TLabel;
    FSetDiscOptMarkSeenBtn: TBitBtn;
    FDiscOptRows: array of record
      Key: string;
      Id: string;
      Lbl: TLabel;
      Edit: TEdit;
    end;

    // Advanced YAML summary + standalone modal editor
    FYamlStatusLabel: TLabel;
    FOpenYamlEditorBtn, FOpenYamlBtn: TBitBtn;
    FYamlEditorForm: TMangoHudNextYamlEditorForm;

    function CreateTab(const ACaption: string; AIdx: Integer): TTabSheet;
    function GetBuiltInThemesDir: string;
    function IsRaplEnergyMissingPermission: Boolean;
    procedure RaplEnableBtnClick(Sender: TObject);
    procedure RaplDismissBtnClick(Sender: TObject);
    procedure StyleRaplPowerBanner;
    procedure BuildPresetsTab;
    procedure BuildDesignerTab;
    procedure BuildSettingsTab;
    procedure RebuildPaletteList(const AFilter: string);
    procedure PopulateResCombo;
    procedure LayoutDesignerToolbar;
    procedure FlushUndoCoalesce;
    procedure CommitDesignerMutationPushless;
    procedure UpdateStatusFooter;
    procedure SelectInspectorLevel(ALevel: Integer);
    procedure ApplyAdvancedVisibility;
    procedure AppKeyDownHook(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure SyncInspectorFromSelection;
    procedure SyncSettingsFromConfig;
    procedure SyncConfigFromSettings;
    procedure UpdateYamlBanner;
    procedure LayoutStatusBar;
    procedure UpdateStatusLiveLabel;
    procedure StatusPanelPaint(Sender: TObject);
    function IsDiscoveryPending(const ACatalogId: string): Boolean;
    procedure MarkCatalogChipUsed(const ACatalogId: string);
    procedure MaybeShowDiscoveryPopup;
    procedure DiscoveryScanDone(Sender: TObject);
    procedure RebuildDiscoveredOptionsCard;
    procedure DiscOptEditChanged(Sender: TObject);
    procedure DiscOptMarkAllSeenClick(Sender: TObject);
    procedure DiscoveredItemsBtnClick(Sender: TObject);
    procedure ShowDiscoveredItemsDialog;
    function BuildPaletteCategoryOrder: TStringList;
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
    // Themes mural (first subtab)
    procedure RebuildMural;
    procedure ApplyMuralFilter(AAnimate: Boolean);
    procedure MuralAnimTick(Sender: TObject);
    procedure LayoutMural(AGridW, ATopPad: Integer);
    procedure ClearMuralCards;
    procedure UpdateMuralActiveState;
    procedure MuralMouseWheel(Sender: TObject; Shift: TShiftState;
      WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
    function HandleCustomWheel(AControl: TControl; ADeltaX, ADeltaY: Integer): Boolean;
    procedure MuralCardPaint(Sender: TObject);
    procedure DrawMuralMatte(P: TPanel; const R: TRect);
    procedure MuralSearchChange(Sender: TObject);
    procedure MuralChipClick(Sender: TObject);
    procedure MuralScaleBtnClick(Sender: TObject);
    procedure UpdateMuralScaleLabels;
    procedure MuralOpenFolderClick(Sender: TObject);
    procedure UpdateMuralChips;
    procedure PaletteSearchRowResize(Sender: TObject);
    function MuralSectionOf(ATheme: TMangoHudNextTheme): string;
    function MuralIsActive(ATheme: TMangoHudNextTheme): Boolean;
    function HandleMuralNavKey(AKey: Word): Boolean;
    procedure MoveMuralFocus(ADir: Integer);
    procedure ApplyMuralFocus;
    procedure ScrollMuralToRect(const ARect: TRect);
    procedure InvalidateMuralCards;
    procedure UpdateMuralHintVis;
    procedure ClearMuralNavMode;
    function MuralFocusIsVisible: Boolean;

    // Events
    procedure PaletteSearchChange(Sender: TObject);
    procedure PaletteCardPaint(Sender: TObject);
    procedure PaletteTilePaint(Sender: TObject);
    procedure PaletteModeBtnClick(Sender: TObject);
    procedure PaletteSearchKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure UpdatePaletteModeUI;
    function PaletteHexColor(const AHex: string; AFallback: TColor): TColor;
    function PaletteDotColorOf(const AItem: TMhChipCatalogItem; AFallback: TColor): TColor;
    procedure PaletteCardFillColors(AIsUsed, AIsHovered: Boolean; out AFill, ABorder: TColor);
    function RebuildPaletteGrid(const AQ: string; const ATok: TMhDesignerTokens; AIsLight: Boolean): Integer;
    procedure SchedulePaletteRebuild;
    procedure PaletteRefreshTimerTick(Sender: TObject);
    procedure PaletteHeaderPaint(Sender: TObject);
    procedure PaletteSearchRowPaint(Sender: TObject);
    procedure PaletteCardMouseEnter(Sender: TObject);
    procedure PaletteCardMouseLeave(Sender: TObject);
    procedure PaletteClearSearchClick(Sender: TObject);
    function PaletteHeaderCaption(const ACat: string; ACount: Integer; ACollapsed: Boolean): string;
    function CountCatalogChipsInDoc(const AItem: TMhChipCatalogItem): Integer;
    procedure PaletteChipClick(Sender: TObject);
    procedure PaletteChipDblClick(Sender: TObject);
    procedure PaletteChipMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure CanvasSelectionChanged(Sender: TObject);
    procedure CanvasMutated(Sender: TObject);
    procedure CanvasZoomChanged(Sender: TObject);
    procedure CanvasTextModeChanged(Sender: TObject);
    procedure TextModeBtnClick(Sender: TObject);
    procedure CanvasContextRequest(Sender: TObject);
    procedure CanvasMenuPopup(Sender: TObject);
    procedure CanvasMenuMoveClick(Sender: TObject);
    procedure CanvasMenuSelectClick(Sender: TObject);
    procedure CanvasMenuMoveSecClick(Sender: TObject);
    procedure StyleDesignerControls;
    procedure StylePanelArrows;
    procedure UpdateSegmentStates;
    procedure CanvasUndoRequest(Sender: TObject);
    procedure CanvasRedoRequest(Sender: TObject);
    procedure CanvasDeleteRequest(Sender: TObject);
    procedure CanvasCopyRequest(Sender: TObject);
    procedure CanvasCutRequest(Sender: TObject);
    procedure CanvasPasteRequest(Sender: TObject);
    procedure ClearCanvasClipboard;
    procedure StoreSelectionClone;
    procedure CanvasMoveRequest(Sender: TObject; ADir: Integer);
    procedure MuralCardClick(Sender: TObject);
    procedure ZoomFitBtnClick(Sender: TObject);
    procedure ZoomPctBtnClick(Sender: TObject);
    procedure ZoomStepBtnClick(Sender: TObject);
    procedure ToolbarPaint(Sender: TObject);
    procedure ShowSaveState(const ACaption: string; ASaved: Boolean);
    procedure SegmentBtnClick(Sender: TObject);
    procedure StatusSegClick(Sender: TObject);
    procedure RestoreThemeBtnClick(Sender: TObject);
    procedure PaletteCategoryClick(Sender: TObject);
    procedure PaletteRebuildAsync(Data: PtrInt);
    procedure PaletteAnimTick(Sender: TObject);
    procedure StartPaletteCategoryAnim;
    procedure InspectorControlExit(Sender: TObject);
    procedure AdvancedToggleChanged(Sender: TObject);
    procedure AdvAnimTick(Sender: TObject);
    procedure SavePresetBtnClick(Sender: TObject);
    procedure UndoBtnClick(Sender: TObject);
    procedure RedoBtnClick(Sender: TObject);
    procedure ResComboChange(Sender: TObject);
    procedure ReloadLiveConfig;
    procedure PaletteArrowClick(Sender: TObject);
    procedure InspectorArrowClick(Sender: TObject);
    procedure PanelAnimTick(Sender: TObject);
    procedure TogglePanelAnimation(APanel: TPanel; AShow: Boolean);
    procedure UpdatePanelArrows;
    procedure LayoutPanelArrows;
    procedure YamlThemeClearBtnClick(Sender: TObject);

    procedure AnchorBtnClick(Sender: TObject);
    procedure AddWinBtnClick(Sender: TObject);
    procedure AddSecBtnClick(Sender: TObject);
    procedure AddRowBtnClick(Sender: TObject);
    procedure MoveElemBtnClick(Sender: TObject);
    procedure DeleteElemBtnClick(Sender: TObject);
    procedure InspectorControlChanged(Sender: TObject);
    procedure ChipColorBtnChanged(Sender: TObject);
    procedure ChipBorderColorBtnChanged(Sender: TObject);
    procedure BorderEdgeClick(Sender: TObject);
    procedure UpdateBorderButtons;
    procedure SecBgBtnChanged(Sender: TObject);
    procedure SecAccentBtnChanged(Sender: TObject);
    procedure ChipBgBtnChanged(Sender: TObject);
    procedure RowBgBtnChanged(Sender: TObject);
    procedure ColorAlphaChanged(Sender: TObject);
    procedure ScaleBarChanged(Sender: TObject);
    procedure SegmentOptionClick(Sender: TObject);
    procedure RefreshSegmentOptions;
    procedure ApplyPickedColor(ABtn: TColorButton; AEdit: TEdit; AAlphaSpin: TSpinEdit);
    procedure ApplyAlphaToEdit(AEdit: TEdit; ASpin: TSpinEdit);
    procedure MarkHexEdit(AEdit: TEdit);
    function InspMakeLabel(AParent: TWinControl; const ACap: string;
      AX, AY, AW: Integer; ABold: Boolean = False): TLabel;
    function InspMakeSpin(AParent: TWinControl; ALabel: TLabel;
      AX, AY, AW, AMin, AMax: Integer; const AHInt: string): TSpinEdit;
    function InspMakeEdit(AParent: TWinControl; ALabel: TLabel;
      AX, AY, AW: Integer; const AHInt: string = ''): TEdit;
    function InspMakeCard(AParent: TPanel; const ACap: string; AY: Integer): TPanel;
    procedure InspMakeColorRow(AParent: TWinControl; const ACap, AHInt: string;
      AY: Integer; out AEdit: TEdit; out ABtn: TColorButton;
      out AAlphaSpin: TSpinEdit; AOnPick: TNotifyEvent);
    procedure ApplyInspectorLabelTheme(AParent: TWinControl; ACol, AAccentCol: TColor);

    procedure SettingsControlChanged(Sender: TObject);
    procedure SettingsCardPaint(Sender: TObject);
    procedure BlacklistResetBtnClick(Sender: TObject);
    procedure GlobalScaleTrackChanged(Sender: TObject);
    procedure LiveHudControlClick(Sender: TObject);
    procedure OpenYamlEditorBtnClick(Sender: TObject);
    procedure MasterToggleChanged(Sender: TObject);
    procedure ModalApplyYaml(Sender: TObject);
    procedure ModalResetYaml(Sender: TObject);
    procedure OpenYamlBtnClick(Sender: TObject);
    procedure RunMangoHudNextDbusCommand(const ASubCmd: string);
    procedure PopulateSettingsHardwareCombos;
    procedure PopulateSettingsFontCombo;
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
    procedure OpenYamlEditor(AEnableCustomYaml: Boolean = False; AShowModal: Boolean = True);
    procedure SetCustomYamlMode(AEnabled: Boolean);
    procedure InsertPaletteChip(const ACatalogId: string);
    function PaletteChipCount(const ACatalogId: string): Integer;
    function SaveAsUserPreset(const AName: string): Boolean;
    function OwnsTabSheet(ATab: TTabSheet): Boolean;
    function GetThemeCardId(AIndex: Integer): string;
    procedure SetMasterToggleChecked(AChecked: Boolean);
    procedure SetContentEnabled(AEnabled: Boolean);

    property PresetTabSheet: TTabSheet read FPresetTab;
    property DesignerTabSheet: TTabSheet read FDesignerTab;
    property SettingsTabSheet: TTabSheet read FSettingsTab;
    property Config: TMangoHudNextConfig read FConfig;
    property ThemeRegistry: TMangoHudNextThemeRegistry read FThemeRegistry;
    property CanvasCtrl: TMhDesignerCanvas read FCanvasCtrl;
    property UndoStack: TMhUndoStack read FUndoStack;
    property PresetBrowseThemesBtn: TBitBtn read FPresetBrowseThemesBtn;
    property MasterToggle: TToggleSwitch read FMasterToggle;
    property OnMasterToggleChange: TNotifyEvent read FOnMasterToggleChange write FOnMasterToggleChange;
    property MuralSearchEdit: TEdit read FMuralSearchEdit;
    property PaletteSearchEdit: TEdit read FPaletteSearchEdit;
    property MuralVisibleCardCount: Integer read FMuralVisibleCount;
    property MuralCardPanelCount: Integer read FMuralVisibleCount;
    property MuralFilter: string read FMuralFilter;
    function GetMuralCardThemeId(AIndex: Integer): string;
    function GetMuralHeaderCaption(const ASection: string): string;
    function MuralCardImageHeight(const AThemeId: string): Integer;
    procedure OpenUserThemesFolder;
    property MuralScrollBox: TScrollBox read FPresetsScrollBox;
    property MuralFocusThemeId: string read FMuralFocusThemeId;
    property MuralNavActive: Boolean read FMuralNavActive;
    function IsMuralAnimating: Boolean;
    procedure CancelMuralAnim;
    procedure PlayMuralEntrance;
    procedure UpdateRaplPowerBanner;
    property RaplPowerBanner: TPanel read FRaplPowerBanner;
    property RaplDismissBtn: TBitBtn read FRaplDismissBtn;
    property MockRaplPowerState: Integer read FMockRaplPowerState write FMockRaplPowerState;
    function GetMuralCardPanel(const AThemeId: string): TPanel;
    procedure MuralMouseWheelPublic(Sender: TObject; Shift: TShiftState;
      WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
    function GetChipBorderButton(AEdge: Integer): TBitBtn;
    property ChipBorderColorEdit: TEdit read FChipBorderColorEdit;
    property ChipBorderThickSpin: TSpinEdit read FChipBorderThickSpin;
    function MuralCardIndexOfTheme(const AThemeId: string): Integer;
    procedure SetMuralFilter(const AKey: string);
    procedure MuralClickThemeCard(const AThemeId: string);
    property ClearThemeBtn: TBitBtn read FClearThemeBtn;
    property ActiveThemeCard: TPanel read FActiveThemeCard;
    property VisibleThemeCardCount: Integer read FVisibleThemeCardCount;
    property YamlEditorForm: TMangoHudNextYamlEditorForm read FYamlEditorForm;
    property GlobalScaleTrack: TTrackBar read FGlobalScaleTrack;
    property DesignerToolbar: TPanel read FToolbarPanel;
    property GpuModeCombo: TComboBox read FGpuModeCombo;
    property CpuSensorCombo: TComboBox read FCpuSensorCombo;
    property SettingsEngineHeaderLbl: TLabel read FSetEngineHeaderLbl;
    property SettingsHwHeaderLbl: TLabel read FSetHwHeaderLbl;
    property FpsLimitSpin: TSpinEdit read FFpsLimitSpin;
    property FontCombo: TComboBox read FFontCombo;
    property OnConfigSaved: TNotifyEvent read FOnConfigSaved write FOnConfigSaved;
    property DiscoveryState: TMhDiscoveryState read FDiscoveryState;
    function PaletteCategoryHeaderCount(const ACategory: string): Integer;
    function PaletteCategoryOrder: TStringList;
    function PaletteDotColorForCatalogId(const ACatalogId: string): TColor;
    function StatusLiveText: string;
    function StatusCountsText: string;
    function StatusBreadcrumbVisibleCount: Integer;
    function CreateDiscoveryPopup: TForm;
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
  overlayunit,
  overlay_utils,
  apputils,
  scroll_input, scroll_router,
  FileUtil;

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
  // Inspector grid metrics (single control height, uniform row rhythm).
  INSP_PANEL_W   = 272;
  INSP_GROUP_W   = 248;
  INSP_CARD_W    = 236;
  INSP_X1        = 8;    // first column, inside a card
  INSP_X2        = 112;  // second column (112 + 100 = 212, inside the 236 card;
                         // Qt may stretch spins a few px past the request)
  INSP_COL_W     = 100;
  INSP_LBL_H     = 18;
  INSP_CTRL_H    = 28;
  INSP_ROW_STEP  = 56;   // label(18) + gap(2) + control(28) + breathing(8)
  INSP_CARD_GAP  = 10;
  INSP_CARD_HDR  = 30;   // header label 18 + top/bottom padding
  INSP_CAT_TAG   = 901;  // Tag marking category header labels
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

function IsHexDigitCh(C: Char): Boolean;
begin
  Result := ((C >= '0') and (C <= '9')) or ((C >= 'a') and (C <= 'f')) or
    ((C >= 'A') and (C <= 'F'));
end;

function IsValidHexColorText(const S: string): Boolean;
var
  T: string;
  i: Integer;
begin
  T := Trim(S);
  Result := False;
  if (Length(T) <> 6) and (Length(T) <> 8) then Exit;
  for i := 1 to Length(T) do
    if not IsHexDigitCh(T[i]) then Exit;
  Result := True;
end;

function HexAlphaByte(const S: string): Byte;
var
  T: string;
begin
  T := Trim(S);
  Result := 255;
  if IsValidHexColorText(T) and (Length(T) = 8) then
    Result := StrToIntDef('$' + Copy(T, 7, 2), 255);
end;

function FormatRGBA(C: TColor; A: Byte): string;
var
  R: Longint;
begin
  R := ColorToRGB(C);
  Result := LowerCase(Format('%.2x%.2x%.2x%.2x', [Red(R), Green(R), Blue(R), A]));
end;

{ TMangoHudNextUiHelper }

constructor TMangoHudNextUiHelper.Create(AOwnerForm: TForm; APageControl: TPageControl);
begin
  inherited Create;
  FOwnerForm := AOwnerForm;
  FPageControl := APageControl;
  FConfig := TMangoHudNextConfig.Create;
  FFontPaths := TStringList.Create;
  FDiscoveryState := TMhDiscoveryState.Create;
  FDiscoveryThread := nil;
  FDiscoveryPopupShown := False;
  FSaveStateText := '● Autosave';
  FSaveStateSaved := False;
  FThemeRegistry := TMangoHudNextThemeRegistry.Create;
  FUndoStack := TMhUndoStack.Create(50);
  FClipKind := mslNone;
  FClipWindow := nil;
  FClipSection := nil;
  FClipRow := nil;
  FClipChip := nil;
  FActiveThemePreview := TPicture.Create;
  FActiveThemeCardId := '';
  FVisibleThemeCardCount := 0;
  FHoveredPresetCard := nil;
  FMuralFilter := 'all';
  FMuralVisibleCount := 0;
  FMockRaplPowerState := -1;
  FUpdating := False;
  FHasPendingSave := False;
  FPaletteTargetW := 280;
  FPaletteGridMode := True; // P3 grid is the default palette view
  FInspectorTargetW := INSP_PANEL_W;
  FWinDirSel := 0;
  FSecAccentSel := 0;
  FChipAlignSel := 0;
  FChipSepSel := 0;
  FInspTabCounter := 0;
  FChipGroupCollapsedH := 0;
  FChipAdvFullH := 60;
  FAnimPanel := nil;
  FAnimFromW := 0; FAnimToW := 0; FAnimStep := 0;
  FPanelAnimTimer := TTimer.Create(nil);
  FPanelAnimTimer.Enabled := False;
  FPanelAnimTimer.Interval := 16;
  FPanelAnimTimer.OnTimer := @PanelAnimTick;
  FPaletteAnimTimer := TTimer.Create(nil);
  FPaletteAnimTimer.Enabled := False;
  FPaletteAnimTimer.Interval := 16;
  FPaletteAnimTimer.OnTimer := @PaletteAnimTick;
  // Deferred palette rebuilds (badges) ride a timer owned by this helper:
  // unlike QueueAsyncCall it cannot fire into a freed helper on shutdown.
  FPaletteRefreshTimer := TTimer.Create(nil);
  FPaletteRefreshTimer.Enabled := False;
  FPaletteRefreshTimer.Interval := 30;
  FPaletteRefreshTimer.OnTimer := @PaletteRefreshTimerTick;
  FAdvAnimTimer := TTimer.Create(nil);
  FAdvAnimTimer.Enabled := False;
  FAdvAnimTimer.Interval := 16;
  FAdvAnimTimer.OnTimer := @AdvAnimTick;
  FMuralAnimTimer := TTimer.Create(nil);
  FMuralAnimTimer.Enabled := False;
  FMuralAnimTimer.Interval := 16;
  FMuralAnimTimer.OnTimer := @MuralAnimTick;
  FPaletteCollapsed := TStringList.Create;
  FPaletteCollapsed.Sorted := True;
  // Default view: only Performance expanded; the rest collapsed so the
  // palette opens uncluttered (both list and grid modes share this state).
  FPaletteCollapsed.Add('CPU & RAM');
  FPaletteCollapsed.Add('GPU');
  FPaletteCollapsed.Add('Engine & Display');
  FPaletteCollapsed.Add('System & Extras');
  FPaletteCollapsed.Add('Widgets & Layout');
  FPaletteCollapsed.Add('Uncategorized');
  FCoalesceCtrl := nil;
  FInspectorLevel := -1;
  FPrevAppKeyDown := nil;
  FAppKeyHookInstalled := False;

  FAutosaveTimer := TTimer.Create(nil);
  FAutosaveTimer.Enabled := False;
  FAutosaveTimer.Interval := 280;
  FAutosaveTimer.OnTimer := @AutosaveTimerTick;

  FPresetTab := CreateTab(rsMhNextThemesTab, 0);
  FDesignerTab := CreateTab('Designer', 1);
  FSettingsTab := CreateTab('Options', 2);

  BuildPresetsTab;
  BuildDesignerTab;
  BuildSettingsTab;

  // Canvas keyboard shortcuts (PaintBox cannot take focus in LCL):
  // chain onto the owner form's OnKeyDown (KeyPreview on the main form).
  if Assigned(FOwnerForm) then
  begin
    FPrevAppKeyDown := FOwnerForm.OnKeyDown;
    FOwnerForm.OnKeyDown := @AppKeyDownHook;
    FAppKeyHookInstalled := True;
  end;

  ReloadThemes;
  ApplyTheme;
end;

destructor TMangoHudNextUiHelper.Destroy;
begin
  if Assigned(FPresetsScrollBox) then
    ScrollRouter.UnregisterCustomScroller(FPresetsScrollBox);
  if Assigned(FDiscoveryThread) then
    FDiscoveryThread.CancelCallback;
  FDiscoveryState.Free;
  ClearDiscoveredChipCatalogItems;
  ClearCanvasClipboard;
  FAutosaveTimer.Enabled := False;
  FAutosaveTimer.Free;
  if FAppKeyHookInstalled and Assigned(FOwnerForm) then
  begin
    FOwnerForm.OnKeyDown := FPrevAppKeyDown;
    FAppKeyHookInstalled := False;
  end;
  FPanelAnimTimer.Enabled := False;
  FPanelAnimTimer.Free;
  FPaletteAnimTimer.Enabled := False;
  FPaletteAnimTimer.Free;
  FPaletteRefreshTimer.Enabled := False;
  FPaletteRefreshTimer.Free;
  if Assigned(FCanvasMenu) then
    FCanvasMenu.Free;
  FAdvAnimTimer.Enabled := False;
  FAdvAnimTimer.Free;
  if Assigned(FMuralAnimTimer) then
  begin
    FMuralAnimTimer.Enabled := False;
    FMuralAnimTimer.Free;
  end;
  FPaletteCollapsed.Free;
  FFontPaths.Free;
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
var
  i: Integer;
  ChipCaps: array[0..3] of string;
  Lbl: TLabel;
begin
  ChipCaps[0] := rsMhThemesCatAll;
  ChipCaps[1] := rsMhThemesCatVertical;
  ChipCaps[2] := rsMhThemesCatHorizontal;
  ChipCaps[3] := rsMhThemesCatUser;

  // RAPL CPU power permission warning banner (shown only when unreadable and not dismissed).
  FRaplPowerBanner := TPanel.Create(FPresetTab);
  FRaplPowerBanner.Parent := FPresetTab;
  FRaplPowerBanner.Align := alTop;
  FRaplPowerBanner.Top := 0;
  FRaplPowerBanner.Height := 72;
  FRaplPowerBanner.BevelOuter := bvNone;
  FRaplPowerBanner.BorderStyle := bsNone;
  FRaplPowerBanner.Caption := '';
  FRaplPowerBanner.BorderSpacing.Left := 12;
  FRaplPowerBanner.BorderSpacing.Right := 12;
  FRaplPowerBanner.BorderSpacing.Top := 10;
  FRaplPowerBanner.BorderSpacing.Bottom := 2;
  FRaplPowerBanner.Visible := False;

  FRaplAccentBar := TShape.Create(FRaplPowerBanner);
  FRaplAccentBar.Parent := FRaplPowerBanner;
  FRaplAccentBar.Shape := stRectangle;
  FRaplAccentBar.Brush.Color := $0000A5FF;
  FRaplAccentBar.Pen.Style := psClear;
  FRaplAccentBar.SetBounds(0, 0, 4, FRaplPowerBanner.Height);
  FRaplAccentBar.Anchors := [akLeft, akTop, akBottom];

  FRaplIconLbl := TLabel.Create(FRaplPowerBanner);
  FRaplIconLbl.Parent := FRaplPowerBanner;
  FRaplIconLbl.Caption := '⚠️';
  FRaplIconLbl.Font.Size := 16;
  FRaplIconLbl.Transparent := True;
  FRaplIconLbl.SetBounds(14, 22, 24, 24);

  FRaplDismissBtn := TBitBtn.Create(FRaplPowerBanner);
  FRaplDismissBtn.Parent := FRaplPowerBanner;
  FRaplDismissBtn.Caption := rsMhNextRaplDismissBtn;
  FRaplDismissBtn.Cursor := crHandPoint;
  FRaplDismissBtn.Width := 108;
  FRaplDismissBtn.Height := 28;
  FRaplDismissBtn.Top := 22;
  FRaplDismissBtn.AnchorSideRight.Control := FRaplPowerBanner;
  FRaplDismissBtn.AnchorSideRight.Side := asrRight;
  FRaplDismissBtn.BorderSpacing.Right := 12;
  FRaplDismissBtn.Anchors := [akTop, akRight];
  FRaplDismissBtn.OnClick := @RaplDismissBtnClick;

  FRaplEnableBtn := TBitBtn.Create(FRaplPowerBanner);
  FRaplEnableBtn.Parent := FRaplPowerBanner;
  FRaplEnableBtn.Caption := rsMhNextRaplEnableBtn;
  FRaplEnableBtn.Cursor := crHandPoint;
  FRaplEnableBtn.Width := 96;
  FRaplEnableBtn.Height := 28;
  FRaplEnableBtn.Top := 22;
  FRaplEnableBtn.AnchorSideRight.Control := FRaplDismissBtn;
  FRaplEnableBtn.AnchorSideRight.Side := asrLeft;
  FRaplEnableBtn.BorderSpacing.Right := 8;
  FRaplEnableBtn.Anchors := [akTop, akRight];
  FRaplEnableBtn.OnClick := @RaplEnableBtnClick;

  FRaplTitleLbl := TLabel.Create(FRaplPowerBanner);
  FRaplTitleLbl.Parent := FRaplPowerBanner;
  FRaplTitleLbl.Caption := rsMhNextRaplBannerTitle;
  FRaplTitleLbl.Font.Bold := True;
  FRaplTitleLbl.Font.Size := 10;
  FRaplTitleLbl.Transparent := True;
  FRaplTitleLbl.AutoSize := False;
  FRaplTitleLbl.SetBounds(46, 14, 520, 20);
  FRaplTitleLbl.AnchorSideRight.Control := FRaplEnableBtn;
  FRaplTitleLbl.AnchorSideRight.Side := asrLeft;
  FRaplTitleLbl.BorderSpacing.Right := 12;
  FRaplTitleLbl.Anchors := [akLeft, akTop, akRight];

  FRaplDescLbl := TLabel.Create(FRaplPowerBanner);
  FRaplDescLbl.Parent := FRaplPowerBanner;
  FRaplDescLbl.Caption := rsMhNextRaplBannerDesc;
  FRaplDescLbl.Font.Size := 9;
  FRaplDescLbl.Transparent := True;
  FRaplDescLbl.AutoSize := False;
  FRaplDescLbl.SetBounds(46, 38, 560, 20);
  FRaplDescLbl.AnchorSideRight.Control := FRaplEnableBtn;
  FRaplDescLbl.AnchorSideRight.Side := asrLeft;
  FRaplDescLbl.BorderSpacing.Right := 12;
  FRaplDescLbl.Anchors := [akLeft, akTop, akRight];
  StyleRaplPowerBanner;

  // Fixed toolbar: search + category chips.
  FMuralToolbar := TPanel.Create(FPresetTab);
  FMuralToolbar.Parent := FPresetTab;
  FMuralToolbar.Align := alTop;
  FMuralToolbar.Height := 46;
  FMuralToolbar.BevelOuter := bvNone;
  FMuralToolbar.BorderStyle := bsNone;
  FMuralToolbar.Caption := '';

  FMuralSearchEdit := TEdit.Create(FMuralToolbar);
  FMuralSearchEdit.Parent := FMuralToolbar;
  FMuralSearchEdit.TextHint := rsMhThemesSearchHint;
  FMuralSearchEdit.SetBounds(12, 9, 250, 28);
  FMuralSearchEdit.OnChange := @MuralSearchChange;

  for i := 0 to 3 do
  begin
    FMuralChips[i] := TBitBtn.Create(FMuralToolbar);
    FMuralChips[i].Parent := FMuralToolbar;
    FMuralChips[i].Caption := ChipCaps[i];
    FMuralChips[i].Tag := i;
    FMuralChips[i].Cursor := crHandPoint;
    FMuralChips[i].SetBounds(270 + i * 84, 9, 78, 28);
    FMuralChips[i].OnClick := @MuralChipClick;
  end;

  FMasterToggle := TToggleSwitch.Create(FMuralToolbar);
  FMasterToggle.Parent := FMuralToolbar;
  FMasterToggle.Caption := '';
  FMasterToggle.Hint := 'Enable or disable MangoHud overlay';
  FMasterToggle.ShowHint := True;
  FMasterToggle.SetBounds(FMuralToolbar.ClientWidth - 56, 12, 44, 22);
  FMasterToggle.OnChange := @MasterToggleChanged;

  // Keyboard/gamepad navigation hint bar (shown only in nav mode).
  FMuralHintPanel := TPanel.Create(FPresetTab);
  FMuralHintPanel.Parent := FPresetTab;
  FMuralHintPanel.Align := alBottom;
  FMuralHintPanel.Height := 30;
  FMuralHintPanel.BevelOuter := bvNone;
  FMuralHintPanel.BorderStyle := bsNone;
  FMuralHintPanel.Caption := '';
  FMuralHintPanel.Visible := False;
  with TLabel.Create(FMuralHintPanel) do
  begin
    Parent := FMuralHintPanel;
    Caption := rsMhThemesNavHint;
    ShowAccelChar := False;
    Transparent := True;
    SetBounds(12, 7, 640, 16);
  end;

  FPresetsScrollBox := TScrollBox.Create(FPresetTab);
  FPresetsScrollBox.Parent := FPresetTab;
  FPresetsScrollBox.Align := alClient;
  FPresetsScrollBox.AutoScroll := True;
  FPresetsScrollBox.BorderStyle := bsNone;
  FPresetsScrollBox.HorzScrollBar.Visible := False;
  FPresetsScrollBox.HorzScrollBar.Range := 0;
  FPresetsScrollBox.VertScrollBar.Tracking := True;
  FPresetsScrollBox.ParentColor := False;
  FPresetsScrollBox.Color := DesignerTokens(CurrentTheme = tmLight).Bg;
  ApplyModernScrollBarStylesheet(FPresetsScrollBox);
  FPresetsScrollBox.OnResize := @PresetsScrollBoxResize;
  ScrollRouter.RegisterCustomScroller(FPresetsScrollBox, @HandleCustomWheel);

  FPresetsWrapper := TPanel.Create(FPresetsScrollBox);
  FPresetsWrapper.Parent := FPresetsScrollBox;
  FPresetsWrapper.BevelOuter := bvNone;
  FPresetsWrapper.BorderStyle := bsNone;
  FPresetsWrapper.Caption := '';
  FPresetsWrapper.Tag := 9999;
  FPresetsWrapper.OnPaint := @PresetsWrapperPaint;
  FPresetsWrapper.OnMouseWheel := @MuralMouseWheel;
  FPresetsWrapper.SetBounds(0, 0, PRESET_WRAPPER_W, Max(560, FPresetTab.ClientHeight));

  Lbl := FMuralEmptyLbl;
  FMuralEmptyLbl := TLabel.Create(FPresetsWrapper);
  FMuralEmptyLbl.Parent := FPresetsWrapper;
  FMuralEmptyLbl.Caption := rsMhThemesNoResults;
  FMuralEmptyLbl.ShowAccelChar := False;
  FMuralEmptyLbl.AutoSize := False;
  FMuralEmptyLbl.Font.Size := 11;
  FMuralEmptyLbl.Transparent := True;
  FMuralEmptyLbl.Visible := False;
  FreeAndNil(Lbl);

  UpdateMuralChips;
end;

procedure TMangoHudNextUiHelper.BuildDesignerTab;
var
  i, Col, Row: Integer;
  Lbl: TLabel;
  SegPanel: TPanel;
  Y, CY, CatY: Integer;
  Cat: TPanel;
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

  // Slim toolbar: document/history (left), canvas reference + zoom
  // (centered over the canvas by LayoutDesignerToolbar), autosave status
  // (right). Preset and color-theme selection lives on the Presets tab
  // (no duplication here). Palette view mode lives in the palette search
  // row (contextual split), not here.
  FToolbarPanel.OnPaint := @ToolbarPaint;

  FSavePresetBtn := TBitBtn.Create(FToolbarPanel);
  FSavePresetBtn.Parent := FToolbarPanel;
  FSavePresetBtn.Caption := 'Save Preset';
  FSavePresetBtn.Hint := 'Save current layout as a user preset';
  FSavePresetBtn.ShowHint := True;
  FSavePresetBtn.SetBounds(8, 8, 92, 26);
  FSavePresetBtn.OnClick := @SavePresetBtnClick;

  FUndoBtn := TBitBtn.Create(FToolbarPanel);
  FUndoBtn.Parent := FToolbarPanel;
  FUndoBtn.Caption := '↶';
  FUndoBtn.Hint := 'Undo (Ctrl+Z)';
  FUndoBtn.ShowHint := True;
  FUndoBtn.SetBounds(106, 8, 34, 26);
  FUndoBtn.OnClick := @UndoBtnClick;

  FRedoBtn := TBitBtn.Create(FToolbarPanel);
  FRedoBtn.Parent := FToolbarPanel;
  FRedoBtn.Caption := '↷';
  FRedoBtn.Hint := 'Redo (Ctrl+Y)';
  FRedoBtn.ShowHint := True;
  FRedoBtn.SetBounds(146, 8, 34, 26);
  FRedoBtn.OnClick := @RedoBtnClick;

  FCanvasResLbl := TLabel.Create(FToolbarPanel);
  FCanvasResLbl.Parent := FToolbarPanel;
  FCanvasResLbl.Caption := 'Canvas:';
  FCanvasResLbl.AutoSize := False;
  FCanvasResLbl.Layout := tlCenter;
  FCanvasResLbl.Transparent := True;
  FCanvasResLbl.SetBounds(186, 8, 44, 26);

  FResCombo := TComboBox.Create(FToolbarPanel);
  FResCombo.Parent := FToolbarPanel;
  FResCombo.Style := csDropDownList;
  FResCombo.Hint := 'Canvas reference resolution';
  FResCombo.ShowHint := True;
  FResCombo.SetBounds(236, 8, 138, 26);
  PopulateResCombo;
  FResCombo.OnChange := @ResComboChange;

  FZoomOutBtn := TBitBtn.Create(FToolbarPanel);
  FZoomOutBtn.Parent := FToolbarPanel;
  FZoomOutBtn.Caption := '−';
  FZoomOutBtn.Tag := -1;
  FZoomOutBtn.Hint := 'Zoom out';
  FZoomOutBtn.ShowHint := True;
  FZoomOutBtn.SetBounds(380, 8, 26, 26);
  FZoomOutBtn.OnClick := @ZoomStepBtnClick;

  FZoomFitBtn := TBitBtn.Create(FToolbarPanel);
  FZoomFitBtn.Parent := FToolbarPanel;
  FZoomFitBtn.Caption := 'Fit';
  FZoomFitBtn.Font.Style := [fsBold];
  FZoomFitBtn.Hint := 'Fit whole canvas to screen';
  FZoomFitBtn.ShowHint := True;
  FZoomFitBtn.SetBounds(412, 8, 44, 26);
  FZoomFitBtn.OnClick := @ZoomFitBtnClick;

  // Single percent segment: shows the real zoom; clicking it jumps to
  // actual pixels (100%). No separate 100% segment (two % values read as
  // duplicate readouts).
  FZoomPctBtn := TBitBtn.Create(FToolbarPanel);
  FZoomPctBtn.Parent := FToolbarPanel;
  FZoomPctBtn.Caption := '100%';
  FZoomPctBtn.Hint := 'Actual pixels — 100% (mouse wheel zooms, drag empty canvas to pan)';
  FZoomPctBtn.ShowHint := True;
  FZoomPctBtn.SetBounds(456, 8, 52, 26);
  FZoomPctBtn.OnClick := @ZoomPctBtnClick;

  FZoomInBtn := TBitBtn.Create(FToolbarPanel);
  FZoomInBtn.Parent := FToolbarPanel;
  FZoomInBtn.Caption := '+';
  FZoomInBtn.Tag := 1;
  FZoomInBtn.Hint := 'Zoom in';
  FZoomInBtn.ShowHint := True;
  FZoomInBtn.SetBounds(562, 8, 26, 26);
  FZoomInBtn.OnClick := @ZoomStepBtnClick;

  FSaveStateLbl := TLabel.Create(FToolbarPanel);
  FSaveStateLbl.Parent := FToolbarPanel;
  FSaveStateLbl.Caption := '';
  FSaveStateLbl.AutoSize := False;
  FSaveStateLbl.Alignment := taRightJustify;
  FSaveStateLbl.Layout := tlCenter;
  FSaveStateLbl.Transparent := True;
  FSaveStateLbl.SetBounds(0, 11, 150, 20);
  FSaveStateLbl.Visible := False; // superseded by the status footer indicator

  FSetScaleLbl := TLabel.Create(FToolbarPanel);
  FSetScaleLbl.Parent := FToolbarPanel;
  FSetScaleLbl.Caption := 'Scale:';
  FSetScaleLbl.AutoSize := False;
  FSetScaleLbl.Layout := tlCenter;
  FSetScaleLbl.Transparent := True;
  FSetScaleLbl.ShowAccelChar := False;
  FSetScaleLbl.SetBounds(0, 8, 42, 26);

  FGlobalScaleTrack := TTrackBar.Create(FToolbarPanel);
  FGlobalScaleTrack.Parent := FToolbarPanel;
  FGlobalScaleTrack.Min := 50;
  FGlobalScaleTrack.Max := 200;
  FGlobalScaleTrack.Position := 100;
  FGlobalScaleTrack.Frequency := 10;
  FGlobalScaleTrack.TickStyle := tsNone;
  FGlobalScaleTrack.ShowSelRange := False;
  FGlobalScaleTrack.ShowHint := True;
  FGlobalScaleTrack.Hint := 'Global HUD scale (50%–200%)';
  FGlobalScaleTrack.OnChange := @GlobalScaleTrackChanged;
  FGlobalScaleTrack.SetBounds(0, 7, 112, 28);

  FGlobalScaleValLbl := TLabel.Create(FToolbarPanel);
  FGlobalScaleValLbl.Parent := FToolbarPanel;
  FGlobalScaleValLbl.Caption := '100%';
  FGlobalScaleValLbl.AutoSize := False;
  FGlobalScaleValLbl.Layout := tlCenter;
  FGlobalScaleValLbl.Alignment := taRightJustify;
  FGlobalScaleValLbl.Transparent := True;
  FGlobalScaleValLbl.ShowAccelChar := False;
  FGlobalScaleValLbl.Font.Style := [fsBold];
  FGlobalScaleValLbl.SetBounds(0, 8, 42, 26);


  // Main 3-Pane Body
  FDesignerBody := TPanel.Create(FDesignerBg);
  FDesignerBody.Parent := FDesignerBg;
  FDesignerBody.Align := alClient;
  FDesignerBody.BevelOuter := bvNone;

  // Left: Atomic Chip Palette
  FPalettePanel := TPanel.Create(FDesignerBody);
  FPalettePanel.Parent := FDesignerBody;
  FPalettePanel.Align := alLeft;
  FPalettePanel.Width := 280;
  FPalettePanel.BevelOuter := bvNone;

  // Search row: inset edit with magnifier glyph, clear affordance and
  // shown/total counter inside the field (simulation P2), not flush
  // full-bleed against the panel edges.
  FPaletteSearchRow := TPanel.Create(FPalettePanel);
  FPaletteSearchRow.Parent := FPalettePanel;
  FPaletteSearchRow.Align := alTop;
  FPaletteSearchRow.Height := 48;
  FPaletteSearchRow.BevelOuter := bvNone;
  FPaletteSearchRow.OnPaint := @PaletteSearchRowPaint;
  FPaletteSearchRow.OnResize := @PaletteSearchRowResize;

  FPaletteSearchGlyph := TLabel.Create(FPaletteSearchRow);
  FPaletteSearchGlyph.Parent := FPaletteSearchRow;
  FPaletteSearchGlyph.Caption := '⌕';
  FPaletteSearchGlyph.Anchors := [akLeft, akTop];
  FPaletteSearchGlyph.BorderSpacing.Left := 14;
  FPaletteSearchGlyph.BorderSpacing.Top := 13;
  FPaletteSearchGlyph.Font.Size := 13;
  FPaletteSearchGlyph.Transparent := True;
  FPaletteSearchGlyph.SetBounds(14, 10, 18, 20);

  FPaletteSearchEdit := TEdit.Create(FPaletteSearchRow);
  FPaletteSearchEdit.Parent := FPaletteSearchRow;
  // Width is driven explicitly by PaletteSearchRowResize (anchored
  // akRight captured a stale right spacing at build time and left the
  // field short of the available row width).
  FPaletteSearchEdit.Anchors := [akLeft, akTop];
  FPaletteSearchEdit.BorderSpacing.Left := 34;
  // Right reservation leaves room for count + clear + view-mode segment.
  FPaletteSearchEdit.BorderSpacing.Right := 140;
  FPaletteSearchEdit.BorderSpacing.Top := 9;
  FPaletteSearchEdit.Height := 30;
  FPaletteSearchEdit.BorderStyle := bsSingle;
  FPaletteSearchEdit.SetBounds(34, 9,
    Max(60, FPaletteSearchRow.ClientWidth - 152), 30);
  FPaletteSearchEdit.TextHint := 'Search chips…';
  FPaletteSearchEdit.OnChange := @PaletteSearchChange;
  FPaletteSearchEdit.OnKeyDown := @PaletteSearchKeyDown;

  FPaletteCountLbl := TLabel.Create(FPaletteSearchRow);
  FPaletteCountLbl.Parent := FPaletteSearchRow;
  FPaletteCountLbl.Anchors := [akRight, akTop];
  FPaletteCountLbl.BorderSpacing.Right := 70;
  FPaletteCountLbl.BorderSpacing.Top := 16;
  FPaletteCountLbl.Width := 40;
  FPaletteCountLbl.Caption := '';
  FPaletteCountLbl.Alignment := taRightJustify;
  FPaletteCountLbl.Font.Size := 9;
  FPaletteCountLbl.Transparent := True;
  FPaletteCountLbl.SetBounds(FPaletteSearchRow.ClientWidth - 110, 16, 40, 16);

  FPaletteClearLbl := TLabel.Create(FPaletteSearchRow);
  FPaletteClearLbl.Parent := FPaletteSearchRow;
  FPaletteClearLbl.Anchors := [akRight, akTop];
  FPaletteClearLbl.BorderSpacing.Right := 116;
  FPaletteClearLbl.BorderSpacing.Top := 14;
  FPaletteClearLbl.Width := 16;
  FPaletteClearLbl.Caption := '✕';
  FPaletteClearLbl.Alignment := taCenter;
  FPaletteClearLbl.Cursor := crHandPoint;
  FPaletteClearLbl.Hint := 'Clear search';
  FPaletteClearLbl.ShowHint := True;
  FPaletteClearLbl.Visible := False;
  FPaletteClearLbl.Transparent := True;
  FPaletteClearLbl.OnClick := @PaletteClearSearchClick;
  FPaletteClearLbl.SetBounds(FPaletteSearchRow.ClientWidth - 132, 14, 16, 18);

  // Palette view mode: segmented pair living with the palette it controls.
  // Grid button is flush right; list button sits 4px left of it.
  FPaletteGridBtn := TBitBtn.Create(FPaletteSearchRow);
  FPaletteGridBtn.Parent := FPaletteSearchRow;
  FPaletteGridBtn.Caption := '⊞';
  FPaletteGridBtn.Tag := 1;
  FPaletteGridBtn.Hint := 'Grid view (P3)';
  FPaletteGridBtn.ShowHint := True;
  FPaletteGridBtn.Anchors := [akRight, akTop];
  FPaletteGridBtn.BorderSpacing.Right := 8;
  FPaletteGridBtn.BorderSpacing.Top := 11;
  FPaletteGridBtn.SetBounds(FPaletteSearchRow.ClientWidth - 34, 11, 26, 26);
  FPaletteGridBtn.OnClick := @PaletteModeBtnClick;

  FPaletteListBtn := TBitBtn.Create(FPaletteSearchRow);
  FPaletteListBtn.Parent := FPaletteSearchRow;
  FPaletteListBtn.Caption := '☰';
  FPaletteListBtn.Tag := 0;
  FPaletteListBtn.Hint := 'List view (P2)';
  FPaletteListBtn.ShowHint := True;
  FPaletteListBtn.Anchors := [akRight, akTop];
  FPaletteListBtn.BorderSpacing.Right := 36;
  FPaletteListBtn.BorderSpacing.Top := 11;
  FPaletteListBtn.SetBounds(FPaletteSearchRow.ClientWidth - 62, 11, 26, 26);
  FPaletteListBtn.OnClick := @PaletteModeBtnClick;

  FPaletteScroll := TScrollBox.Create(FPalettePanel);
  FPaletteScroll.Parent := FPalettePanel;
  FPaletteScroll.Align := alClient;
  FPaletteScroll.BorderStyle := bsNone;
  FPaletteScroll.VertScrollBar.Tracking := True;

  FPaletteListPanel := TPanel.Create(FPaletteScroll);
  FPaletteListPanel.Parent := FPaletteScroll;
  FPaletteListPanel.Align := alTop;
  FPaletteListPanel.AutoSize := False;
  FPaletteListPanel.BevelOuter := bvNone;

  // Right: Contextual Inspector
  FInspectorPanel := TPanel.Create(FDesignerBody);
  FInspectorPanel.Parent := FDesignerBody;
  FInspectorPanel.Align := alRight;
  FInspectorPanel.Width := INSP_PANEL_W;
  FInspectorPanel.BevelOuter := bvNone;

  FBreadcrumbLbl := TLabel.Create(FInspectorPanel);
  FBreadcrumbLbl.Parent := FInspectorPanel;
  FBreadcrumbLbl.Align := alTop;
  FBreadcrumbLbl.Caption := ' Window › Section › Chip';
  FBreadcrumbLbl.Font.Style := [fsBold];
  FBreadcrumbLbl.Layout := tlCenter;
  FBreadcrumbLbl.AutoSize := False;
  FBreadcrumbLbl.Height := 26;
  // Hidden: the clickable status footer under the canvas shows the same
  // 4-level breadcrumb (SyncInspectorFromSelection still writes this label).
  FBreadcrumbLbl.Visible := False;

  // Level segment bar: highlights the selected level, click selects that level
  SegPanel := TPanel.Create(FInspectorPanel);
  SegPanel.Parent := FInspectorPanel;
  SegPanel.Align := alTop;
  SegPanel.Height := 26;
  SegPanel.BevelOuter := bvNone;
  // alLeft stacks last-created at the left, so create Chip first to end
  // up reading Window | Section | Row | Chip left-to-right.
  for i := 3 downto 0 do
  begin
    FSegButtons[i] := TBitBtn.Create(SegPanel);
    FSegButtons[i].Parent := SegPanel;
    FSegButtons[i].Align := alLeft;
    FSegButtons[i].Width := 66;
    FSegButtons[i].Tag := i;
    case i of
      0: FSegButtons[i].Caption := 'Window';
      1: FSegButtons[i].Caption := 'Section';
      2: FSegButtons[i].Caption := 'Row';
    else
      FSegButtons[i].Caption := 'Chip';
    end;
    FSegButtons[i].OnClick := @SegmentBtnClick;
  end;


  FInspectorScroll := TScrollBox.Create(FInspectorPanel);
  FInspectorScroll.Parent := FInspectorPanel;
  FInspectorScroll.Align := alClient;
  FInspectorScroll.BorderStyle := bsNone;
  FInspectorScroll.VertScrollBar.Tracking := True;

  FInspectorInner := TPanel.Create(FInspectorScroll);
  FInspectorInner.Parent := FInspectorScroll;
  FInspectorInner.Align := alTop;
  FInspectorInner.Height := 1100;
  FInspectorInner.BevelOuter := bvNone;

  // Inspector groups: category cards on a fixed grid (see INSP_* constants).
  // Controls are created top-to-bottom so tab order matches visual order.
  FEmptyLbl := TLabel.Create(FInspectorInner);
  FEmptyLbl.Parent := FInspectorInner;
  FEmptyLbl.Caption := 'No selection — click an element on the canvas, or drag a chip onto it.';
  FEmptyLbl.WordWrap := True;
  FEmptyLbl.Alignment := taCenter;
  FEmptyLbl.SetBounds(16, 80, 224, 90);
  FEmptyLbl.Visible := False;

  // ---- Window -------------------------------------------------------------
  FWinPropsGroup := TPanel.Create(FInspectorInner);
  FWinPropsGroup.Parent := FInspectorInner;
  FWinPropsGroup.SetBounds(0, 4, INSP_GROUP_W, 300);
  FWinPropsGroup.BevelOuter := bvNone;
  InspMakeLabel(FWinPropsGroup, 'Window', 8, 6, 224, True);
  Y := 34;

  CatY := Y;
  Cat := InspMakeCard(FWinPropsGroup, '⌖ Position', CatY);
  CY := INSP_CARD_HDR;
  InspMakeLabel(Cat, 'Anchor', INSP_X1, CY, INSP_COL_W);
  CY := CY + INSP_LBL_H + 4;
  for i := 0 to 8 do
  begin
    Col := i mod 3;
    Row := i div 3;
    FAnchorBtns[i] := TBitBtn.Create(Cat);
    FAnchorBtns[i].Parent := Cat;
    FAnchorBtns[i].Caption := ANCHOR_GLYPHS[i];
    case i of
      0: FAnchorBtns[i].Hint := 'Anchor top-left';
      1: FAnchorBtns[i].Hint := 'Anchor top-center';
      2: FAnchorBtns[i].Hint := 'Anchor top-right';
      3: FAnchorBtns[i].Hint := 'Anchor middle-left';
      4: FAnchorBtns[i].Hint := 'Anchor center';
      5: FAnchorBtns[i].Hint := 'Anchor middle-right';
      6: FAnchorBtns[i].Hint := 'Anchor bottom-left';
      7: FAnchorBtns[i].Hint := 'Anchor bottom-center';
    else
      FAnchorBtns[i].Hint := 'Anchor bottom-right';
    end;
    FAnchorBtns[i].ShowHint := True;
    FAnchorBtns[i].Tag := i;
    FAnchorBtns[i].SetBounds(INSP_X1 + Col * 74, CY + Row * 32, 68, INSP_CTRL_H);
    FAnchorBtns[i].TabOrder := FInspTabCounter; Inc(FInspTabCounter);
    FAnchorBtns[i].OnClick := @AnchorBtnClick;
  end;
  CY := CY + 3 * 32 + 8;
  Lbl := InspMakeLabel(Cat, 'X position', INSP_X1, CY, INSP_COL_W);
  FWinPosXSpin := InspMakeSpin(Cat, Lbl, INSP_X1, CY, INSP_COL_W, 0, 7680,
    'Window X position in pixels (0 = left edge)');
  Lbl := InspMakeLabel(Cat, 'Y position', INSP_X2, CY, INSP_COL_W);
  FWinPosYSpin := InspMakeSpin(Cat, Lbl, INSP_X2, CY, INSP_COL_W, 0, 4320,
    'Window Y position in pixels (0 = top edge)');
  CY := CY + INSP_ROW_STEP;
  Cat.Height := CY + 8;
  Y := CatY + Cat.Height + INSP_CARD_GAP;

  CatY := Y;
  Cat := InspMakeCard(FWinPropsGroup, '◐ Appearance', CatY);
  CY := INSP_CARD_HDR;
  FWinBgToggle := TToggleSwitch.Create(Cat);
  FWinBgToggle.Parent := Cat;
  FWinBgToggle.Caption := 'Window background';
  FWinBgToggle.SetBounds(INSP_X1, CY, 200, INSP_CTRL_H);
  FWinBgToggle.TabOrder := FInspTabCounter; Inc(FInspTabCounter);
  FWinBgToggle.OnChange := @InspectorControlChanged;
  CY := CY + INSP_CTRL_H + 8;
  Cat.Height := CY + 8;
  Y := CatY + Cat.Height + INSP_CARD_GAP;

  CatY := Y;
  Cat := InspMakeCard(FWinPropsGroup, '⧉ Spacing', CatY);
  CY := INSP_CARD_HDR;
  InspMakeLabel(Cat, 'Direction', INSP_X1, CY, INSP_COL_W * 2);
  CY := CY + INSP_LBL_H + 2;
  for i := 0 to 1 do
  begin
    FWinDirBtns[i] := TBitBtn.Create(Cat);
    FWinDirBtns[i].Parent := Cat;
    FWinDirBtns[i].Caption := IfThen(i = 0, '↓ Vertical', '→ Horizontal');
    FWinDirBtns[i].Hint := 'Section direction: ' + FWinDirBtns[i].Caption;
    FWinDirBtns[i].ShowHint := True;
    FWinDirBtns[i].Tag := 100 + i;
    FWinDirBtns[i].SetBounds(INSP_X1 + i * 110, CY, 106, INSP_CTRL_H);
    FWinDirBtns[i].TabOrder := FInspTabCounter; Inc(FInspTabCounter);
    FWinDirBtns[i].OnClick := @SegmentOptionClick;
  end;
  CY := CY + INSP_CTRL_H + 8;
  Lbl := InspMakeLabel(Cat, 'Section gap', INSP_X1, CY, INSP_COL_W);
  FWinGapSpin := InspMakeSpin(Cat, Lbl, INSP_X1, CY, INSP_COL_W, 0, 64,
    'Gap between sections in pixels');
  CY := CY + INSP_ROW_STEP;
  Lbl := InspMakeLabel(Cat, '⤢ Scale %', INSP_X1, CY, INSP_COL_W * 2);
  FWinScaleBar := TTrackBar.Create(Cat);
  FWinScaleBar.Parent := Cat;
  FWinScaleBar.Min := 50;
  FWinScaleBar.Max := 300;
  FWinScaleBar.Position := 100;
  FWinScaleBar.Frequency := 25;
  FWinScaleBar.Hint := 'Window scale (contents and fonts)';
  FWinScaleBar.ShowHint := True;
  FWinScaleBar.SetBounds(INSP_X1, CY + INSP_LBL_H + 2, 120, INSP_CTRL_H);
  FWinScaleBar.TabOrder := FInspTabCounter; Inc(FInspTabCounter);
  FWinScaleBar.OnChange := @ScaleBarChanged;
  FWinScaleSpin := InspMakeSpin(Cat, Lbl, INSP_X1 + 128, CY, 68, 50, 300,
    'Window scale (contents and fonts)');
  CY := CY + INSP_ROW_STEP;
  Cat.Height := CY + 8;
  Y := CatY + Cat.Height + INSP_CARD_GAP;
  FWinPropsGroup.Height := Y + 4;

  // ---- Section ------------------------------------------------------------
  FSecGroup := TPanel.Create(FInspectorInner);
  FSecGroup.Parent := FInspectorInner;
  FSecGroup.SetBounds(0, 4, INSP_GROUP_W, 380);
  FSecGroup.BevelOuter := bvNone;
  InspMakeLabel(FSecGroup, 'Section', 8, 6, 224, True);
  Y := 34;

  CatY := Y;
  Cat := InspMakeCard(FSecGroup, '◐ Appearance', CatY);
  CY := INSP_CARD_HDR;
  InspMakeColorRow(Cat, 'Background', 'Pick section background color', CY,
    FSecBgEdit, FSecBgBtn, FSecBgAlphaSpin, @SecBgBtnChanged);
  FSecBgEdit.TextHint := 'rrggbbaa';
  CY := CY + INSP_ROW_STEP;
  InspMakeLabel(Cat, 'Accent edge', INSP_X1, CY, INSP_COL_W * 2);
  CY := CY + INSP_LBL_H + 2;
  for i := 0 to 4 do
  begin
    FSecAccentBtns[i] := TBitBtn.Create(Cat);
    FSecAccentBtns[i].Parent := Cat;
    case i of
      0: begin FSecAccentBtns[i].Caption := '∅'; FSecAccentBtns[i].Hint := 'Accent: none'; end;
      1: begin FSecAccentBtns[i].Caption := '▔'; FSecAccentBtns[i].Hint := 'Accent: top bar'; end;
      2: begin FSecAccentBtns[i].Caption := '▏'; FSecAccentBtns[i].Hint := 'Accent: left bar'; end;
      3: begin FSecAccentBtns[i].Caption := '▕'; FSecAccentBtns[i].Hint := 'Accent: right bar'; end;
    else
      begin FSecAccentBtns[i].Caption := '◫'; FSecAccentBtns[i].Hint := 'Accent: left + right bars'; end;
    end;
    FSecAccentBtns[i].ShowHint := True;
    FSecAccentBtns[i].Tag := 200 + i;
    FSecAccentBtns[i].SetBounds(INSP_X1 + i * 44, CY, 40, INSP_CTRL_H);
    FSecAccentBtns[i].TabOrder := FInspTabCounter; Inc(FInspTabCounter);
    FSecAccentBtns[i].OnClick := @SegmentOptionClick;
  end;
  CY := CY + INSP_CTRL_H + 8;
  InspMakeColorRow(Cat, 'Accent color', 'Pick accent color', CY,
    FSecAccentColorEdit, FSecAccentBtn, FSecAccentAlphaSpin, @SecAccentBtnChanged);
  FSecAccentColorEdit.TextHint := 'rrggbbaa';
  CY := CY + INSP_ROW_STEP;
  FSecSepToggle := TToggleSwitch.Create(Cat);
  FSecSepToggle.Parent := Cat;
  FSecSepToggle.Caption := 'Separator after section';
  FSecSepToggle.SetBounds(INSP_X1, CY, 216, INSP_CTRL_H);
  FSecSepToggle.TabOrder := FInspTabCounter; Inc(FInspTabCounter);
  FSecSepToggle.OnChange := @InspectorControlChanged;
  CY := CY + INSP_CTRL_H + 8;
  Cat.Height := CY + 8;
  Y := CatY + Cat.Height + INSP_CARD_GAP;

  CatY := Y;
  Cat := InspMakeCard(FSecGroup, '⧉ Spacing', CatY);
  CY := INSP_CARD_HDR;
  Lbl := InspMakeLabel(Cat, 'Padding', INSP_X1, CY, INSP_COL_W);
  FSecPadSpin := InspMakeSpin(Cat, Lbl, INSP_X1, CY, INSP_COL_W, 0, 32,
    'Inner padding in pixels');
  Lbl := InspMakeLabel(Cat, '↕ Row gap', INSP_X2, CY, INSP_COL_W);
  FSecRowGapSpin := InspMakeSpin(Cat, Lbl, INSP_X2, CY, INSP_COL_W, -4, 32,
    'Space between rows in pixels (negative pulls rows closer)');
  CY := CY + INSP_ROW_STEP;
  Lbl := InspMakeLabel(Cat, '↔ Column gap', INSP_X1, CY, INSP_COL_W);
  FSecColGapSpin := InspMakeSpin(Cat, Lbl, INSP_X1, CY, INSP_COL_W, 0, 48,
    'Space between columns in pixels');
  CY := CY + INSP_ROW_STEP;
  Lbl := InspMakeLabel(Cat, '⤢ Scale %', INSP_X1, CY, INSP_COL_W * 2);
  FSecScaleBar := TTrackBar.Create(Cat);
  FSecScaleBar.Parent := Cat;
  FSecScaleBar.Min := 50;
  FSecScaleBar.Max := 300;
  FSecScaleBar.Position := 100;
  FSecScaleBar.Frequency := 25;
  FSecScaleBar.Hint := 'Section scale (contents and fonts)';
  FSecScaleBar.ShowHint := True;
  FSecScaleBar.SetBounds(INSP_X1, CY + INSP_LBL_H + 2, 120, INSP_CTRL_H);
  FSecScaleBar.TabOrder := FInspTabCounter; Inc(FInspTabCounter);
  FSecScaleBar.OnChange := @ScaleBarChanged;
  FSecScaleSpin := InspMakeSpin(Cat, Lbl, INSP_X1 + 128, CY, 68, 50, 300,
    'Section scale (contents and fonts)');
  CY := CY + INSP_ROW_STEP;
  Cat.Height := CY + 8;
  Y := CatY + Cat.Height + INSP_CARD_GAP;
  FSecGroup.Height := Y + 4;

  // ---- Chip ---------------------------------------------------------------
  FChipGroup := TPanel.Create(FInspectorInner);
  FChipGroup.Parent := FInspectorInner;
  FChipGroup.SetBounds(0, 4, INSP_GROUP_W, 520);
  FChipGroup.BevelOuter := bvNone;
  InspMakeLabel(FChipGroup, 'Chip', 8, 6, 224, True);
  Y := 34;

  CatY := Y;
  Cat := InspMakeCard(FChipGroup, 'T Text', CatY);
  CY := INSP_CARD_HDR;
  Lbl := InspMakeLabel(Cat, 'Text / label', INSP_X1, CY, INSP_COL_W * 2);
  FChipTextEdit := InspMakeEdit(Cat, Lbl, INSP_X1, CY, INSP_CARD_W - 16, 'Chip text or label');
  FChipTextEdit.TextHint := 'FPS';
  CY := CY + INSP_ROW_STEP;
  Lbl := InspMakeLabel(Cat, 'Format string', INSP_X1, CY, INSP_COL_W * 2);
  FChipFormatEdit := InspMakeEdit(Cat, Lbl, INSP_X1, CY, INSP_CARD_W - 16, 'printf-style format, e.g. GPU %d%%');
  FChipFormatEdit.TextHint := 'GPU %d%%';
  CY := CY + INSP_ROW_STEP;
  Lbl := InspMakeLabel(Cat, 'Precision', INSP_X1, CY, INSP_COL_W);
  FChipPrecisionSpin := InspMakeSpin(Cat, Lbl, INSP_X1, CY, INSP_COL_W, -1, 4,
    'Decimal places (-1 = auto)');
  Lbl := InspMakeLabel(Cat, 'Unit', INSP_X2, CY, INSP_COL_W);
  FChipUnitCombo := TComboBox.Create(Cat);
  FChipUnitCombo.Parent := Cat;
  FChipUnitCombo.Style := csDropDownList;
  FChipUnitCombo.Items.Add('Auto');
  FChipUnitCombo.Items.Add('None');
  FChipUnitCombo.Items.Add('Custom');
  FChipUnitCombo.SetBounds(INSP_X2, CY + INSP_LBL_H + 2, INSP_COL_W, INSP_CTRL_H);
  FChipUnitCombo.Constraints.MinWidth := INSP_COL_W;
  FChipUnitCombo.Constraints.MaxWidth := INSP_COL_W;
  FChipUnitCombo.Constraints.MinHeight := INSP_CTRL_H;
  FChipUnitCombo.Constraints.MaxHeight := INSP_CTRL_H;
  FChipUnitCombo.TabOrder := FInspTabCounter; Inc(FInspTabCounter);
  FChipUnitCombo.OnChange := @InspectorControlChanged;
  FChipUnitCombo.OnExit := @InspectorControlExit;
  Lbl.FocusControl := FChipUnitCombo;
  CY := CY + INSP_ROW_STEP;
  FChipCustomUnitLbl := InspMakeLabel(Cat, 'Custom unit', INSP_X1, CY, INSP_COL_W * 2);
  FChipCustomUnitEdit := InspMakeEdit(Cat, FChipCustomUnitLbl, INSP_X1, CY, 120,
    'Unit suffix used when Unit is Custom');
  FChipCustomUnitEdit.TextHint := 'ms';
  CY := CY + INSP_ROW_STEP;
  Cat.Height := CY + 8;
  Y := CatY + Cat.Height + INSP_CARD_GAP;

  CatY := Y;
  Cat := InspMakeCard(FChipGroup, '◐ Appearance', CatY);
  CY := INSP_CARD_HDR;
  InspMakeColorRow(Cat, 'Color', 'Pick chip text color', CY,
    FChipColorEdit, FChipColorBtn, FChipColorAlphaSpin, @ChipColorBtnChanged);
  FChipColorEdit.TextHint := 'rrggbbaa';
  CY := CY + INSP_ROW_STEP;
  Lbl := InspMakeLabel(Cat, 'Font size', INSP_X1, CY, INSP_COL_W);
  FChipFontSizeSpin := InspMakeSpin(Cat, Lbl, INSP_X1, CY, INSP_COL_W, 0, 96,
    'Font size (0 = inherit from section)');
  CY := CY + INSP_ROW_STEP;
  InspMakeColorRow(Cat, 'Background', 'Pick chip background color', CY,
    FChipBgEdit, FChipBgBtn, FChipBgAlphaSpin, @ChipBgBtnChanged);
  FChipBgEdit.TextHint := 'rrggbbaa';
  CY := CY + INSP_ROW_STEP;
  Cat.Height := CY + 8;
  Y := CatY + Cat.Height + INSP_CARD_GAP;

  CatY := Y;
  Cat := InspMakeCard(FChipGroup, '⧉ Layout', CatY);
  CY := INSP_CARD_HDR;
  InspMakeLabel(Cat, 'Alignment', INSP_X1, CY, INSP_COL_W * 2);
  CY := CY + INSP_LBL_H + 2;
  for i := 0 to 3 do
  begin
    FChipAlignBtns[i] := TBitBtn.Create(Cat);
    FChipAlignBtns[i].Parent := Cat;
    case i of
      0: begin FChipAlignBtns[i].Caption := 'Default'; FChipAlignBtns[i].Hint := 'Alignment: default'; end;
      1: begin FChipAlignBtns[i].Caption := '←'; FChipAlignBtns[i].Hint := 'Alignment: left'; end;
      2: begin FChipAlignBtns[i].Caption := '≡'; FChipAlignBtns[i].Hint := 'Alignment: center'; end;
    else
      begin FChipAlignBtns[i].Caption := '→'; FChipAlignBtns[i].Hint := 'Alignment: right'; end;
    end;
    FChipAlignBtns[i].ShowHint := True;
    FChipAlignBtns[i].Tag := 300 + i;
    FChipAlignBtns[i].SetBounds(INSP_X1 + i * 55, CY, 51, INSP_CTRL_H);
    FChipAlignBtns[i].TabOrder := FInspTabCounter; Inc(FInspTabCounter);
    FChipAlignBtns[i].OnClick := @SegmentOptionClick;
  end;
  CY := CY + INSP_CTRL_H + 8;
  Lbl := InspMakeLabel(Cat, 'Columns', INSP_X1, CY, INSP_COL_W);
  FChipColSpanSpin := InspMakeSpin(Cat, Lbl, INSP_X1, CY, INSP_COL_W, 1, 12,
    'How many columns this chip spans');
  CY := CY + INSP_ROW_STEP;
  InspMakeLabel(Cat, 'Separator (right)', INSP_X1, CY, INSP_COL_W * 2);
  CY := CY + INSP_LBL_H + 2;
  for i := 0 to 2 do
  begin
    FChipSepBtns[i] := TBitBtn.Create(Cat);
    FChipSepBtns[i].Parent := Cat;
    case i of
      0: begin FChipSepBtns[i].Caption := '∅'; FChipSepBtns[i].Hint := 'Separator: none'; end;
      1: begin FChipSepBtns[i].Caption := '|'; FChipSepBtns[i].Hint := 'Separator: character'; end;
    else
      begin FChipSepBtns[i].Caption := '─'; FChipSepBtns[i].Hint := 'Separator: line'; end;
    end;
    FChipSepBtns[i].ShowHint := True;
    FChipSepBtns[i].Tag := 400 + i;
    FChipSepBtns[i].SetBounds(INSP_X1 + i * 73, CY, 69, INSP_CTRL_H);
    FChipSepBtns[i].TabOrder := FInspTabCounter; Inc(FInspTabCounter);
    FChipSepBtns[i].OnClick := @SegmentOptionClick;
  end;
  CY := CY + INSP_CTRL_H + 8;
  InspMakeLabel(Cat, 'Border', INSP_X1, CY, INSP_COL_W * 2);
  CY := CY + INSP_LBL_H + 2;
  for i := 0 to 3 do
  begin
    FChipBorderBtns[i] := TBitBtn.Create(Cat);
    FChipBorderBtns[i].Parent := Cat;
    case i of
      0: begin FChipBorderBtns[i].Caption := 'Top';    FChipBorderBtns[i].Hint := 'Border: top'; end;
      1: begin FChipBorderBtns[i].Caption := 'Bottom'; FChipBorderBtns[i].Hint := 'Border: bottom'; end;
      2: begin FChipBorderBtns[i].Caption := 'Left';   FChipBorderBtns[i].Hint := 'Border: left'; end;
    else
      begin FChipBorderBtns[i].Caption := 'Right';  FChipBorderBtns[i].Hint := 'Border: right'; end;
    end;
    FChipBorderBtns[i].ShowHint := True;
    FChipBorderBtns[i].Tag := 500 + i;
    FChipBorderBtns[i].SetBounds(INSP_X1 + i * 55, CY, 51, INSP_CTRL_H);
    FChipBorderBtns[i].TabOrder := FInspTabCounter; Inc(FInspTabCounter);
    FChipBorderBtns[i].OnClick := @BorderEdgeClick;
  end;
  CY := CY + INSP_CTRL_H + 8;
  InspMakeColorRow(Cat, 'Border color', 'Pick chip border color', CY,
    FChipBorderColorEdit, FChipBorderColorBtn, FChipBorderAlphaSpin,
    @ChipBorderColorBtnChanged);
  FChipBorderColorEdit.TextHint := 'rrggbbaa';
  CY := CY + INSP_ROW_STEP;
  Lbl := InspMakeLabel(Cat, 'Border thickness', INSP_X1, CY, INSP_COL_W);
  FChipBorderThickSpin := InspMakeSpin(Cat, Lbl, INSP_X1, CY, INSP_COL_W, 1, 8,
    'Chip border thickness in pixels');
  CY := CY + INSP_ROW_STEP;
  Cat.Height := CY + 8;
  Y := CatY + Cat.Height + INSP_CARD_GAP;

  FChipAdvToggle := TBitBtn.Create(FChipGroup);
  FChipAdvToggle.Parent := FChipGroup;
  FChipAdvToggle.Caption := '▸ Advanced';
  FChipAdvToggle.Hint := 'Exec command and other power-user options';
  FChipAdvToggle.ShowHint := True;
  FChipAdvToggle.SetBounds(6, Y, INSP_CARD_W, INSP_CTRL_H);
  FChipAdvToggle.TabOrder := FInspTabCounter; Inc(FInspTabCounter);
  FChipAdvToggle.OnClick := @AdvancedToggleChanged;
  FChipGroupCollapsedH := Y + INSP_CTRL_H + 10;
  FChipAdvFullH := 62;
  FChipAdvancedPanel := TPanel.Create(FChipGroup);
  FChipAdvancedPanel.Parent := FChipGroup;
  FChipAdvancedPanel.BevelOuter := bvNone;
  FChipAdvancedPanel.BorderStyle := bsNone;
  FChipAdvancedPanel.Caption := '';
  FChipAdvancedPanel.SetBounds(6, Y + INSP_CTRL_H + 8, INSP_CARD_W, FChipAdvFullH);
  if FOwnerForm is Tgoverlayform then
    FChipAdvancedPanel.OnPaint := @Tgoverlayform(FOwnerForm).SubCardPaint;
  InspMakeLabel(FChipAdvancedPanel, '⚙ Exec command (custom chips)', 10, 6, 208);
  FChipExecEdit := InspMakeEdit(FChipAdvancedPanel, nil, 10, 6, INSP_CARD_W - 20,
    'Shell command for custom exec chips');
  FChipExecEdit.TextHint := 'e.g. cat /tmp/x';
  FChipAdvancedPanel.Visible := False;
  FChipGroup.Height := FChipGroupCollapsedH;

  // ---- Row ----------------------------------------------------------------
  FRowGroup := TPanel.Create(FInspectorInner);
  FRowGroup.Parent := FInspectorInner;
  FRowGroup.SetBounds(0, 4, INSP_GROUP_W, 380);
  FRowGroup.BevelOuter := bvNone;
  InspMakeLabel(FRowGroup, 'Row', 8, 6, 224, True);
  Y := 34;

  CatY := Y;
  Cat := InspMakeCard(FRowGroup, '◐ Appearance', CatY);
  CY := INSP_CARD_HDR;
  InspMakeColorRow(Cat, 'Background', 'Pick row background color', CY,
    FRowBgEdit, FRowBgBtn, FRowBgAlphaSpin, @RowBgBtnChanged);
  FRowBgEdit.TextHint := 'rrggbbaa';
  CY := CY + INSP_ROW_STEP;
  Cat.Height := CY + 8;
  Y := CatY + Cat.Height + INSP_CARD_GAP;

  CatY := Y;
  Cat := InspMakeCard(FRowGroup, '⧉ Spacing', CatY);
  CY := INSP_CARD_HDR;
  FRowPadLbl := InspMakeLabel(Cat, 'Padding', INSP_X1, CY, INSP_COL_W);
  FRowPadSpin := InspMakeSpin(Cat, FRowPadLbl, INSP_X1, CY, INSP_COL_W, -1, 32,
    'Row inner padding in pixels (-1 = inherit from section)');
  FRowColGapLbl := InspMakeLabel(Cat, 'Column gap', INSP_X2, CY, INSP_COL_W);
  FRowColGapSpin := InspMakeSpin(Cat, FRowColGapLbl, INSP_X2, CY, INSP_COL_W, -1, 48,
    'Space between columns in pixels (-1 = inherit from section)');
  CY := CY + INSP_ROW_STEP;
  Cat.Height := CY + 8;
  Y := CatY + Cat.Height + INSP_CARD_GAP;

  CatY := Y;
  Cat := InspMakeCard(FRowGroup, 'Actions', CatY);
  CY := INSP_CARD_HDR;
  FMoveUpBtn := TBitBtn.Create(Cat);
  FMoveUpBtn.Parent := Cat;
  FMoveUpBtn.Caption := '↑ Up';
  FMoveUpBtn.Hint := 'Move row up';
  FMoveUpBtn.ShowHint := True;
  FMoveUpBtn.Tag := 0;
  FMoveUpBtn.SetBounds(INSP_X1, CY, 51, INSP_CTRL_H);
  FMoveUpBtn.TabOrder := FInspTabCounter; Inc(FInspTabCounter);
  FMoveUpBtn.OnClick := @MoveElemBtnClick;
  FMoveDownBtn := TBitBtn.Create(Cat);
  FMoveDownBtn.Parent := Cat;
  FMoveDownBtn.Caption := '↓ Down';
  FMoveDownBtn.Hint := 'Move row down';
  FMoveDownBtn.ShowHint := True;
  FMoveDownBtn.Tag := 1;
  FMoveDownBtn.SetBounds(INSP_X1 + 55, CY, 51, INSP_CTRL_H);
  FMoveDownBtn.TabOrder := FInspTabCounter; Inc(FInspTabCounter);
  FMoveDownBtn.OnClick := @MoveElemBtnClick;
  FAddRowBtn := TBitBtn.Create(Cat);
  FAddRowBtn.Parent := Cat;
  FAddRowBtn.Caption := '+ Row';
  FAddRowBtn.Hint := 'Add a row below this one';
  FAddRowBtn.ShowHint := True;
  FAddRowBtn.SetBounds(INSP_X1 + 110, CY, 51, INSP_CTRL_H);
  FAddRowBtn.TabOrder := FInspTabCounter; Inc(FInspTabCounter);
  FAddRowBtn.OnClick := @AddRowBtnClick;
  FDeleteElemBtn := TBitBtn.Create(Cat);
  FDeleteElemBtn.Parent := Cat;
  FDeleteElemBtn.Caption := 'Delete';
  FDeleteElemBtn.Hint := 'Delete this row';
  FDeleteElemBtn.ShowHint := True;
  FDeleteElemBtn.SetBounds(INSP_X1 + 165, CY, 51, INSP_CTRL_H);
  FDeleteElemBtn.TabOrder := FInspTabCounter; Inc(FInspTabCounter);
  FDeleteElemBtn.OnClick := @DeleteElemBtnClick;
  CY := CY + INSP_CTRL_H + 8;
  Cat.Height := CY + 8;
  Y := CatY + Cat.Height + INSP_CARD_GAP;
  FRowGroup.Height := Y + 4;

  // Center: WYSIWYG Canvas
  FCanvasPanel := TPanel.Create(FDesignerBody);
  FCanvasPanel.Parent := FDesignerBody;
  FCanvasPanel.Align := alClient;
  FCanvasPanel.BevelOuter := bvNone;
  // Focus sink for canvas keyboard shortcuts: clicking the canvas moves
  // focus here so Delete/Ctrl+Z/Ctrl+X reach AppKeyDownHook instead of
  // staying in the last inspector text control.
  FCanvasPanel.TabStop := True;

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

  // Status footer: clickable breadcrumb + live indicator + empty-canvas restore
  FStatusPanel := TPanel.Create(FCanvasPanel);
  FStatusPanel.Parent := FCanvasPanel;
  FStatusPanel.Align := alBottom;
  FStatusPanel.Height := 28;
  FStatusPanel.BevelOuter := bvNone;
  FStatusPanel.OnPaint := @StatusPanelPaint;

  for i := 0 to 3 do
  begin
    FStatusSegLbls[i] := TLabel.Create(FStatusPanel);
    FStatusSegLbls[i].Parent := FStatusPanel;
    FStatusSegLbls[i].AutoSize := False;
    FStatusSegLbls[i].Layout := tlCenter;
    FStatusSegLbls[i].Cursor := crHandPoint;
    FStatusSegLbls[i].Tag := i;
    FStatusSegLbls[i].SetBounds(8 + i * 118, 4, 112, 20);
    FStatusSegLbls[i].OnClick := @StatusSegClick;
  end;

  FModeLabelsBtn := TBitBtn.Create(FStatusPanel);
  FModeLabelsBtn.Parent := FStatusPanel;
  FModeLabelsBtn.Caption := 'Labels';
  FModeLabelsBtn.Tag := 0;
  FModeLabelsBtn.Hint := 'Show chip names on the canvas';
  FModeLabelsBtn.ShowHint := True;
  FModeLabelsBtn.SetBounds(478, 3, 56, 22);
  FModeLabelsBtn.OnClick := @TextModeBtnClick;

  FModeValuesBtn := TBitBtn.Create(FStatusPanel);
  FModeValuesBtn.Parent := FStatusPanel;
  FModeValuesBtn.Caption := 'Values';
  FModeValuesBtn.Tag := 1;
  FModeValuesBtn.Hint := 'Show example values on the canvas';
  FModeValuesBtn.ShowHint := True;
  FModeValuesBtn.SetBounds(536, 3, 58, 22);
  FModeValuesBtn.OnClick := @TextModeBtnClick;

  FStatusLiveLbl := TLabel.Create(FStatusPanel);
  FStatusLiveLbl.Parent := FStatusPanel;
  FStatusLiveLbl.AutoSize := False;
  FStatusLiveLbl.Layout := tlCenter;
  FStatusLiveLbl.ShowHint := True;
  FStatusLiveLbl.SetBounds(676, 4, 300, 20);

  FStatusModeLbl := TLabel.Create(FStatusPanel);
  FStatusModeLbl.Parent := FStatusPanel;
  FStatusModeLbl.AutoSize := False;
  FStatusModeLbl.Layout := tlCenter;
  FStatusModeLbl.Caption := 'Canvas text:';
  FStatusModeLbl.SetBounds(404, 4, 68, 20);

  FStatusCountsLbl := TLabel.Create(FStatusPanel);
  FStatusCountsLbl.Parent := FStatusPanel;
  FStatusCountsLbl.AutoSize := False;
  FStatusCountsLbl.Alignment := taRightJustify;
  FStatusCountsLbl.Layout := tlCenter;
  FStatusCountsLbl.ShowHint := True;
  FStatusCountsLbl.SetBounds(990, 4, 176, 20);

  FRestoreThemeBtn := TBitBtn.Create(FStatusPanel);
  FRestoreThemeBtn.Parent := FStatusPanel;
  FRestoreThemeBtn.Align := alRight;
  FRestoreThemeBtn.Width := 170;
  FRestoreThemeBtn.Caption := 'Restore active theme';
  FRestoreThemeBtn.Hint := 'The canvas is empty — restore the active theme layout';
  FRestoreThemeBtn.ShowHint := True;
  FRestoreThemeBtn.Visible := False;
  FRestoreThemeBtn.OnClick := @RestoreThemeBtnClick;

  FCanvasPaintBox := TPaintBox.Create(FCanvasPanel);
  FCanvasPaintBox.Parent := FCanvasPanel;
  FCanvasPaintBox.Align := alClient;

  FCanvasCtrl := TMhDesignerCanvas.Create(FCanvasPaintBox);
  FCanvasCtrl.OnSelectionChanged := @CanvasSelectionChanged;
  FCanvasCtrl.OnMutated := @CanvasMutated;
  FCanvasCtrl.OnZoomChanged := @CanvasZoomChanged;
  FCanvasCtrl.OnTextModeChanged := @CanvasTextModeChanged;
  FCanvasCtrl.OnContextRequest := @CanvasContextRequest;

  // Canvas context menu: create/move/select/delete actions live here now
  // (Delete also stays visible in the inspector quick-action bar).
  FCanvasMenu := TPopupMenu.Create(nil);
  FCanvasMenu.OnPopup := @CanvasMenuPopup;
  FMenuMoveUp := TMenuItem.Create(FCanvasMenu);
  FMenuMoveUp.Caption := 'Move up';
  FMenuMoveUp.Tag := 0;
  FMenuMoveUp.OnClick := @CanvasMenuMoveClick;
  FCanvasMenu.Items.Add(FMenuMoveUp);
  FMenuMoveDown := TMenuItem.Create(FCanvasMenu);
  FMenuMoveDown.Caption := 'Move down';
  FMenuMoveDown.Tag := 1;
  FMenuMoveDown.OnClick := @CanvasMenuMoveClick;
  FCanvasMenu.Items.Add(FMenuMoveDown);
  FMenuMoveLeft := TMenuItem.Create(FCanvasMenu);
  FMenuMoveLeft.Caption := 'Move left';
  FMenuMoveLeft.Tag := 2;
  FMenuMoveLeft.OnClick := @CanvasMenuMoveClick;
  FCanvasMenu.Items.Add(FMenuMoveLeft);
  FMenuMoveRight := TMenuItem.Create(FCanvasMenu);
  FMenuMoveRight.Caption := 'Move right';
  FMenuMoveRight.Tag := 3;
  FMenuMoveRight.OnClick := @CanvasMenuMoveClick;
  FCanvasMenu.Items.Add(FMenuMoveRight);
  FMenuMoveSecUp := TMenuItem.Create(FCanvasMenu);
  FMenuMoveSecUp.Caption := 'Move section up';
  FMenuMoveSecUp.Tag := 0;
  FMenuMoveSecUp.OnClick := @CanvasMenuMoveSecClick;
  FCanvasMenu.Items.Add(FMenuMoveSecUp);
  FMenuMoveSecDown := TMenuItem.Create(FCanvasMenu);
  FMenuMoveSecDown.Caption := 'Move section down';
  FMenuMoveSecDown.Tag := 1;
  FMenuMoveSecDown.OnClick := @CanvasMenuMoveSecClick;
  FCanvasMenu.Items.Add(FMenuMoveSecDown);
  FMenuSep1 := TMenuItem.Create(FCanvasMenu);
  FMenuSep1.Caption := '-';
  FCanvasMenu.Items.Add(FMenuSep1);
  FMenuAddRow := TMenuItem.Create(FCanvasMenu);
  FMenuAddRow.Caption := '+ Row';
  FMenuAddRow.OnClick := @AddRowBtnClick;
  FCanvasMenu.Items.Add(FMenuAddRow);
  FMenuAddSection := TMenuItem.Create(FCanvasMenu);
  FMenuAddSection.Caption := '+ Section';
  FMenuAddSection.OnClick := @AddSecBtnClick;
  FCanvasMenu.Items.Add(FMenuAddSection);
  FMenuAddWindow := TMenuItem.Create(FCanvasMenu);
  FMenuAddWindow.Caption := '+ Window';
  FMenuAddWindow.OnClick := @AddWinBtnClick;
  FCanvasMenu.Items.Add(FMenuAddWindow);
  FMenuSep2 := TMenuItem.Create(FCanvasMenu);
  FMenuSep2.Caption := '-';
  FCanvasMenu.Items.Add(FMenuSep2);
  FMenuSelectWindow := TMenuItem.Create(FCanvasMenu);
  FMenuSelectWindow.Caption := 'Window';
  FMenuSelectWindow.Tag := 0;
  FMenuSelectWindow.OnClick := @CanvasMenuSelectClick;
  FMenuSelectSection := TMenuItem.Create(FCanvasMenu);
  FMenuSelectSection.Caption := 'Section';
  FMenuSelectSection.Tag := 1;
  FMenuSelectSection.OnClick := @CanvasMenuSelectClick;
  FMenuSelectRow := TMenuItem.Create(FCanvasMenu);
  FMenuSelectRow.Caption := 'Row';
  FMenuSelectRow.Tag := 2;
  FMenuSelectRow.OnClick := @CanvasMenuSelectClick;
  FMenuSelectChip := TMenuItem.Create(FCanvasMenu);
  FMenuSelectChip.Caption := 'Chip';
  FMenuSelectChip.Tag := 3;
  FMenuSelectChip.OnClick := @CanvasMenuSelectClick;
  FMenuSelect := TMenuItem.Create(FCanvasMenu);
  FMenuSelect.Caption := 'Select';
  FMenuSelect.Add(FMenuSelectWindow);
  FMenuSelect.Add(FMenuSelectSection);
  FMenuSelect.Add(FMenuSelectRow);
  FMenuSelect.Add(FMenuSelectChip);
  FCanvasMenu.Items.Add(FMenuSelect);
  FMenuSep3 := TMenuItem.Create(FCanvasMenu);
  FMenuSep3.Caption := '-';
  FCanvasMenu.Items.Add(FMenuSep3);
  FMenuDelete := TMenuItem.Create(FCanvasMenu);
  FMenuDelete.Caption := 'Delete';
  FMenuDelete.OnClick := @DeleteElemBtnClick;
  FCanvasMenu.Items.Add(FMenuDelete);

  // Floating collapse arrows at canvas edges: always visible (unlike the
  // panels they toggle), so collapsed panels can always be reopened.
  FPaletteArrowBtn := TBitBtn.Create(FCanvasPanel);
  FPaletteArrowBtn.Parent := FCanvasPanel;
  FPaletteArrowBtn.Caption := '‹';
  FPaletteArrowBtn.Hint := 'Collapse chip palette';
  FPaletteArrowBtn.ShowHint := True;
  FPaletteArrowBtn.SetBounds(4, 8, 26, 30);
  FPaletteArrowBtn.OnClick := @PaletteArrowClick;

  FInspectorArrowBtn := TBitBtn.Create(FCanvasPanel);
  FInspectorArrowBtn.Parent := FCanvasPanel;
  FInspectorArrowBtn.Caption := '›';
  FInspectorArrowBtn.Hint := 'Collapse properties panel';
  FInspectorArrowBtn.ShowHint := True;
  FInspectorArrowBtn.SetBounds(4, 8, 26, 30);
  FInspectorArrowBtn.OnClick := @InspectorArrowClick;
  LayoutPanelArrows;
  FCanvasCtrl.OnUndoRequest := @CanvasUndoRequest;
  FCanvasCtrl.OnRedoRequest := @CanvasRedoRequest;
  FCanvasCtrl.OnDeleteRequest := @CanvasDeleteRequest;
  FCanvasCtrl.OnCopyRequest := @CanvasCopyRequest;
  FCanvasCtrl.OnCutRequest := @CanvasCutRequest;
  FCanvasCtrl.OnPasteRequest := @CanvasPasteRequest;
  FCanvasCtrl.OnMoveRequest := @CanvasMoveRequest;

  LayoutDesignerToolbar;
  ApplyAdvancedVisibility;
  RebuildPaletteList('');
  UpdateStatusFooter;
end;

procedure TMangoHudNextUiHelper.PopulateSettingsHardwareCombos;
var
  Sensors: TStringList;
  GpuModel: string;
  i: Integer;
begin
  if Assigned(FGpuModeCombo) then
  begin
    FGpuModeCombo.Items.Clear;
    FGpuModeCombo.Items.Add('ACTIVE (Auto — follows app)');
    GpuModel := Trim(GetSysGPUModel);
    if GpuModel <> '' then
      FGpuModeCombo.Items.Add('0 — ' + GpuModel)
    else
      FGpuModeCombo.Items.Add('0');
    for i := 1 to 9 do
      FGpuModeCombo.Items.Add(IntToStr(i));
  end;

  if Assigned(FCpuSensorCombo) then
  begin
    FCpuSensorCombo.Items.Clear;
    FCpuSensorCombo.Items.Add('Auto');
    Sensors := TStringList.Create;
    try
      DiscoverCpuHwmonSensors(Sensors);
      for i := 0 to Sensors.Count - 1 do
        FCpuSensorCombo.Items.Add(Sensors[i]);
    finally
      Sensors.Free;
    end;
  end;
end;

procedure TMangoHudNextUiHelper.PopulateSettingsFontCombo;
var
  FontDirs, FoundFiles, SortedEntries: TStringList;
  FontDir, FilePath, DispName, KeyName: string;
  SeenNames: TStringList;
  i, SepPos: Integer;
begin
  if not (Assigned(FFontCombo) and Assigned(FFontPaths)) then Exit;
  FFontCombo.Items.Clear;
  FFontPaths.Clear;
  FFontCombo.Items.Add('default');
  FFontPaths.Add('default');

  SortedEntries := TStringList.Create;
  SeenNames := TStringList.Create;
  try
    SortedEntries.Sorted := True;
    SortedEntries.Duplicates := dupIgnore;
    SeenNames.Sorted := True;
    SeenNames.CaseSensitive := False;
    SeenNames.Duplicates := dupIgnore;

    FontDirs := GetStandardFontDirectories;
    try
      for FontDir in FontDirs do
      begin
        if not DirectoryExists(FontDir) then Continue;
        FoundFiles := FindAllFiles(FontDir, '*.ttf;*.otf', True);
        try
          for FilePath in FoundFiles do
          begin
            DispName := ChangeFileExt(ExtractFileName(FilePath), '');
            if DispName = '' then Continue;
            if SeenNames.IndexOf(DispName) >= 0 then Continue;
            SeenNames.Add(DispName);
            SortedEntries.Add(LowerCase(DispName) + #9 + DispName + #9 + FilePath);
          end;
        finally
          FoundFiles.Free;
        end;
      end;
    finally
      FontDirs.Free;
    end;

    for i := 0 to SortedEntries.Count - 1 do
    begin
      KeyName := SortedEntries[i];
      SepPos := Pos(#9, KeyName);
      if SepPos > 0 then Delete(KeyName, 1, SepPos);
      SepPos := Pos(#9, KeyName);
      if SepPos > 0 then
      begin
        DispName := Copy(KeyName, 1, SepPos - 1);
        FilePath := Copy(KeyName, SepPos + 1, Length(KeyName));
        FFontCombo.Items.Add(DispName);
        FFontPaths.Add(FilePath);
      end;
    end;
  finally
    SeenNames.Free;
    SortedEntries.Free;
  end;
  FFontCombo.ItemIndex := 0;
end;

procedure TMangoHudNextUiHelper.BuildSettingsTab;
begin
  FSettingsScroll := TScrollBox.Create(FSettingsTab);
  FSettingsScroll.Parent := FSettingsTab;
  FSettingsScroll.Align := alClient;
  FSettingsScroll.BorderStyle := bsNone;
  FSettingsScroll.VertScrollBar.Tracking := True;
  FSettingsScroll.OnResize := @SettingsScrollResize;

  FSettingsBg := TPanel.Create(FSettingsScroll);
  FSettingsBg.Parent := FSettingsScroll;
  FSettingsBg.SetBounds(0, 0, 920, 780);
  FSettingsBg.BevelOuter := bvNone;

  // Card 1: Engine & Global Options
  FSetEngineCard := TPanel.Create(FSettingsBg);
  FSetEngineCard.Parent := FSettingsBg;
  FSetEngineCard.BevelOuter := bvNone;
  FSetEngineCard.Tag := 9999;
  FSetEngineCard.OnPaint := @SettingsCardPaint;

  FSetEngineHeaderLbl := TLabel.Create(FSetEngineCard);
  FSetEngineHeaderLbl.Parent := FSetEngineCard;
  FSetEngineHeaderLbl.Caption := 'Settings';
  FSetEngineHeaderLbl.ShowAccelChar := False;
  FSetEngineHeaderLbl.Transparent := True;
  FSetEngineHeaderLbl.Font.Style := [fsBold];
  FSetEngineHeaderLbl.Font.Size := 11;
  FSetEngineHeaderLbl.SetBounds(20, 14, 280, 22);

  FSetOutLbl := TLabel.Create(FSetEngineCard);
  FSetOutLbl.Parent := FSetEngineCard;
  FSetOutLbl.Caption := 'Output Mode';
  FSetOutLbl.ShowAccelChar := False;
  FSetOutLbl.Transparent := True;
  FOutputCombo := TComboBox.Create(FSetEngineCard);
  FOutputCombo.Parent := FSetEngineCard;
  FOutputCombo.Style := csDropDownList;
  FOutputCombo.Items.Add('app');
  FOutputCombo.Items.Add('layer');
  FOutputCombo.Items.Add('inject');
  FOutputCombo.ShowHint := True;
  FOutputCombo.Hint := 'app: Wayland subsurface | layer: Wayland layer-shell | inject: OpenGL/Vulkan hook';
  FOutputCombo.OnChange := @SettingsControlChanged;

  FSetFpsLbl := TLabel.Create(FSetEngineCard);
  FSetFpsLbl.Parent := FSetEngineCard;
  FSetFpsLbl.Caption := 'FPS Limit';
  FSetFpsLbl.ShowAccelChar := False;
  FSetFpsLbl.Transparent := True;
  FFpsLimitSpin := TSpinEdit.Create(FSetEngineCard);
  FFpsLimitSpin.Parent := FSetEngineCard;
  FFpsLimitSpin.MinValue := 0; FFpsLimitSpin.MaxValue := 1000;
  FFpsLimitSpin.OnChange := @SettingsControlChanged;

  FFpsHintLbl := TLabel.Create(FSetEngineCard);
  FFpsHintLbl.Parent := FSetEngineCard;
  FFpsHintLbl.Caption := '0 = disabled';
  FFpsHintLbl.ShowAccelChar := False;
  FFpsHintLbl.Transparent := True;
  FFpsHintLbl.Font.Size := 8;

  FSetFontLbl := TLabel.Create(FSetEngineCard);
  FSetFontLbl.Parent := FSetEngineCard;
  FSetFontLbl.Caption := 'Font';
  FSetFontLbl.ShowAccelChar := False;
  FSetFontLbl.Transparent := True;
  FFontCombo := TComboBox.Create(FSetEngineCard);
  FFontCombo.Parent := FSetEngineCard;
  FFontCombo.Style := csDropDownList;
  FFontCombo.OnChange := @SettingsControlChanged;
  PopulateSettingsFontCombo;

  FSetFontSizeLbl := TLabel.Create(FSetEngineCard);
  FSetFontSizeLbl.Parent := FSetEngineCard;
  FSetFontSizeLbl.Caption := 'Font Size';
  FSetFontSizeLbl.ShowAccelChar := False;
  FSetFontSizeLbl.Transparent := True;
  FFontSizeSpin := TSpinEdit.Create(FSetEngineCard);
  FFontSizeSpin.Parent := FSetEngineCard;
  FFontSizeSpin.MinValue := 8; FFontSizeSpin.MaxValue := 72;
  FFontSizeSpin.ShowHint := True;
  FFontSizeSpin.Hint := 'Default font size for cells without an explicit font_size. Use Global Scale in Designer to resize an entire theme.';
  FFontSizeSpin.OnChange := @SettingsControlChanged;

  FSetGpuLbl := TLabel.Create(FSetEngineCard);
  FSetGpuLbl.Parent := FSetEngineCard;
  FSetGpuLbl.Caption := 'Active GPU';
  FSetGpuLbl.ShowAccelChar := False;
  FSetGpuLbl.Transparent := True;
  FGpuModeCombo := TComboBox.Create(FSetEngineCard);
  FGpuModeCombo.Parent := FSetEngineCard;
  FGpuModeCombo.Style := csDropDownList;
  FGpuModeCombo.OnChange := @SettingsControlChanged;

  FSetCpuSensorLbl := TLabel.Create(FSetEngineCard);
  FSetCpuSensorLbl.Parent := FSetEngineCard;
  FSetCpuSensorLbl.Caption := 'CPU Sensor';
  FSetCpuSensorLbl.ShowAccelChar := False;
  FSetCpuSensorLbl.Transparent := True;
  FCpuSensorCombo := TComboBox.Create(FSetEngineCard);
  FCpuSensorCombo.Parent := FSetEngineCard;
  FCpuSensorCombo.Style := csDropDown;
  FCpuSensorCombo.OnChange := @SettingsControlChanged;

  PopulateSettingsHardwareCombos;

  FNoDisplayToggle := TToggleSwitch.Create(FSetEngineCard);
  FNoDisplayToggle.Parent := FSetEngineCard;
  FNoDisplayToggle.Caption := 'Start Hidden (no_display)';
  FNoDisplayToggle.OnChange := @SettingsControlChanged;

  FRememberFocusToggle := TToggleSwitch.Create(FSetEngineCard);
  FRememberFocusToggle.Parent := FSetEngineCard;
  FRememberFocusToggle.Caption := 'Remember Focus';
  FRememberFocusToggle.OnChange := @SettingsControlChanged;

  FSetLiveLbl := TLabel.Create(FSetEngineCard);
  FSetLiveLbl.Parent := FSetEngineCard;
  FSetLiveLbl.Caption := 'Live HUD Control';
  FSetLiveLbl.ShowAccelChar := False;
  FSetLiveLbl.Transparent := True;

  FLiveToggleBtn := TBitBtn.Create(FSetEngineCard);
  FLiveToggleBtn.Parent := FSetEngineCard;
  FLiveToggleBtn.Caption := 'Toggle HUD';
  FLiveToggleBtn.Cursor := crHandPoint;
  FLiveToggleBtn.Tag := 0;
  FLiveToggleBtn.OnClick := @LiveHudControlClick;

  FLiveShowBtn := TBitBtn.Create(FSetEngineCard);
  FLiveShowBtn.Parent := FSetEngineCard;
  FLiveShowBtn.Caption := 'Show';
  FLiveShowBtn.Cursor := crHandPoint;
  FLiveShowBtn.Tag := 1;
  FLiveShowBtn.OnClick := @LiveHudControlClick;

  FLiveHideBtn := TBitBtn.Create(FSetEngineCard);
  FLiveHideBtn.Parent := FSetEngineCard;
  FLiveHideBtn.Caption := 'Hide';
  FLiveHideBtn.Cursor := crHandPoint;
  FLiveHideBtn.Tag := 2;
  FLiveHideBtn.OnClick := @LiveHudControlClick;

  FDiscoveredItemsBtn := TBitBtn.Create(FSetEngineCard);
  FDiscoveredItemsBtn.Parent := FSetEngineCard;
  FDiscoveredItemsBtn.Caption := 'Discovered Items';
  FDiscoveredItemsBtn.Cursor := crHandPoint;
  FDiscoveredItemsBtn.ShowHint := True;
  FDiscoveredItemsBtn.Hint := 'Inspect all chips and options from mangohud-next (implemented vs new)';
  FDiscoveredItemsBtn.OnClick := @DiscoveredItemsBtnClick;

  // Card 2: Blacklist
  FSetHwCard := TPanel.Create(FSettingsBg);
  FSetHwCard.Parent := FSettingsBg;
  FSetHwCard.BevelOuter := bvNone;
  FSetHwCard.Tag := 9999;
  FSetHwCard.OnPaint := @SettingsCardPaint;

  FSetHwHeaderLbl := TLabel.Create(FSetHwCard);
  FSetHwHeaderLbl.Parent := FSetHwCard;
  FSetHwHeaderLbl.Caption := 'Blacklist';
  FSetHwHeaderLbl.ShowAccelChar := False;
  FSetHwHeaderLbl.Transparent := True;
  FSetHwHeaderLbl.Font.Style := [fsBold];
  FSetHwHeaderLbl.Font.Size := 11;
  FSetHwHeaderLbl.SetBounds(20, 14, 280, 22);

  FSetBlacklistLbl := TLabel.Create(FSetHwCard);
  FSetBlacklistLbl.Parent := FSetHwCard;
  FSetBlacklistLbl.Caption := 'One executable per line ("gamescope" is built-in)';
  FSetBlacklistLbl.ShowAccelChar := False;
  FSetBlacklistLbl.Transparent := True;

  FBlacklistResetBtn := TBitBtn.Create(FSetHwCard);
  FBlacklistResetBtn.Parent := FSetHwCard;
  FBlacklistResetBtn.Caption := 'Restore Classic Defaults';
  FBlacklistResetBtn.Cursor := crHandPoint;
  FBlacklistResetBtn.OnClick := @BlacklistResetBtnClick;

  FBlacklistMemo := TMemo.Create(FSetHwCard);
  FBlacklistMemo.Parent := FSetHwCard;
  FBlacklistMemo.ScrollBars := ssAutoVertical;
  FBlacklistMemo.OnChange := @SettingsControlChanged;

  // Card 2b: Discovered Options (hidden when none detected or configured)
  FSetDiscOptCard := TPanel.Create(FSettingsBg);
  FSetDiscOptCard.Parent := FSettingsBg;
  FSetDiscOptCard.BevelOuter := bvNone;
  FSetDiscOptCard.Tag := 9999;
  FSetDiscOptCard.OnPaint := @SettingsCardPaint;
  FSetDiscOptCard.Visible := False;

  FSetDiscOptHeaderLbl := TLabel.Create(FSetDiscOptCard);
  FSetDiscOptHeaderLbl.Parent := FSetDiscOptCard;
  FSetDiscOptHeaderLbl.Caption := 'Discovered Options';
  FSetDiscOptHeaderLbl.ShowAccelChar := False;
  FSetDiscOptHeaderLbl.Transparent := True;
  FSetDiscOptHeaderLbl.Font.Style := [fsBold];
  FSetDiscOptHeaderLbl.Font.Size := 11;
  FSetDiscOptHeaderLbl.SetBounds(20, 14, 280, 22);

  FSetDiscOptHintLbl := TLabel.Create(FSetDiscOptCard);
  FSetDiscOptHintLbl.Parent := FSetDiscOptCard;
  FSetDiscOptHintLbl.Caption := 'New options detected in mangohud-server. Leave blank to keep server default.';
  FSetDiscOptHintLbl.ShowAccelChar := False;
  FSetDiscOptHintLbl.Transparent := True;

  FSetDiscOptMarkSeenBtn := TBitBtn.Create(FSetDiscOptCard);
  FSetDiscOptMarkSeenBtn.Parent := FSetDiscOptCard;
  FSetDiscOptMarkSeenBtn.Caption := 'Mark all seen';
  FSetDiscOptMarkSeenBtn.Cursor := crHandPoint;
  FSetDiscOptMarkSeenBtn.Visible := False;
  FSetDiscOptMarkSeenBtn.OnClick := @DiscOptMarkAllSeenClick;

  // Card 3: Compact Advanced YAML launcher
  FSetYamlCard := TPanel.Create(FSettingsBg);
  FSetYamlCard.Parent := FSettingsBg;
  FSetYamlCard.BevelOuter := bvNone;
  FSetYamlCard.Tag := 9999;
  FSetYamlCard.OnPaint := @SettingsCardPaint;

  FSetYamlHeaderLbl := TLabel.Create(FSetYamlCard);
  FSetYamlHeaderLbl.Parent := FSetYamlCard;
  FSetYamlHeaderLbl.Caption := 'Advanced YAML';
  FSetYamlHeaderLbl.ShowAccelChar := False;
  FSetYamlHeaderLbl.Transparent := True;
  FSetYamlHeaderLbl.Font.Style := [fsBold];
  FSetYamlHeaderLbl.Font.Size := 11;
  FSetYamlHeaderLbl.SetBounds(20, 14, 180, 22);

  FYamlStatusLabel := TLabel.Create(FSetYamlCard);
  FYamlStatusLabel.Parent := FSetYamlCard;
  FYamlStatusLabel.ShowAccelChar := False;
  FYamlStatusLabel.Transparent := True;
  FYamlStatusLabel.SetBounds(20, 46, 420, 20);

  FOpenYamlEditorBtn := TBitBtn.Create(FSetYamlCard);
  FOpenYamlEditorBtn.Parent := FSetYamlCard;
  FOpenYamlEditorBtn.Caption := 'Open YAML Editor...';
  FOpenYamlEditorBtn.Cursor := crHandPoint;
  FOpenYamlEditorBtn.SetBounds(420, 26, 168, 32);
  FOpenYamlEditorBtn.OnClick := @OpenYamlEditorBtnClick;

  FOpenYamlBtn := TBitBtn.Create(FSetYamlCard);
  FOpenYamlBtn.Parent := FSetYamlCard;
  FOpenYamlBtn.Caption := 'Open File';
  FOpenYamlBtn.Cursor := crHandPoint;
  FOpenYamlBtn.SetBounds(598, 26, 100, 32);
  FOpenYamlBtn.OnClick := @OpenYamlBtnClick;
end;

procedure TMangoHudNextUiHelper.RebuildPaletteList(const AFilter: string);
const
  CARD_H = 54;
  CARD_STEP = 62;
var
  i, Y, W, MatchCount, YExp, HeaderTopCol, CatTotal: Integer;
  Q, LastCat: string;
  Item: TMhChipCatalogItem;
  CatLbl: TLabel;
  Card: TPanel;
  HdrPanel, GrpPanel: TPanel;
  GrpH, GrpExpH, TileInCat: Integer;
  IsLight, CatCollapsed: Boolean;
  Tok: TMhDesignerTokens;
  CatCounts: TStringList;
  OrdIdx: array of Integer;
  OrdI, OrdN, OrdC: Integer;
  OrdCats: TStringList;
begin
  // Search-row layout with the row's real width: controls were positioned
  // at creation time (panel still at its design width), so re-place them
  // here on every rebuild (rebuilds ride every palette resize).
  if Assigned(FPaletteSearchRow) and (FPaletteSearchRow.ClientWidth > 0) then
  begin
    if Assigned(FPaletteSearchEdit) then
      FPaletteSearchEdit.SetBounds(34, 9,
        Max(50, FPaletteSearchRow.ClientWidth - 152), 30);
    if Assigned(FPaletteCountLbl) then
      FPaletteCountLbl.SetBounds(FPaletteSearchRow.ClientWidth - 110, 16, 40, 16);
    if Assigned(FPaletteClearLbl) then
      FPaletteClearLbl.SetBounds(FPaletteSearchRow.ClientWidth - 132, 14, 16, 18);
    if Assigned(FPaletteListBtn) then
      FPaletteListBtn.SetBounds(FPaletteSearchRow.ClientWidth - 62, 11, 26, 26);
    if Assigned(FPaletteGridBtn) then
      FPaletteGridBtn.SetBounds(FPaletteSearchRow.ClientWidth - 34, 11, 26, 26);
  end;
  if Assigned(FPaletteAnimTimer) then
    FPaletteAnimTimer.Enabled := False;
  // Rebuild frees every card; drop the hover reference first.
  FHoveredPaletteCard := nil;
  FPaletteFocusCard := nil;
  FPaletteListPanel.DisableAutoSizing;
  {$IFDEF LCLqt6}
  if FPaletteListPanel.HandleAllocated then
    QWidget_setUpdatesEnabled(TQtWidget(FPaletteListPanel.Handle).Widget, False);
  {$ENDIF}
  try
  while FPaletteListPanel.ControlCount > 0 do
    FPaletteListPanel.Controls[0].Free;
  SetLength(FPaletteEntries, 0);
  SetLength(FPaletteGroups, 0);

  // Presence badges: occurrences of each catalog metric in the document.
  SetLength(FPaletteCounts, GetChipCatalogCount);
  for i := 0 to GetChipCatalogCount - 1 do
    FPaletteCounts[i] := CountCatalogChipsInDoc(GetChipCatalogItem(i));

  // NOTE: pending-new is cleared only by explicit palette insertion
  // (click or drag), never by mere presence in the document: a chip that
  // predates discovery must not consume the new flag.

  IsLight := CurrentTheme = tmLight;
  Tok := DesignerTokens(IsLight);
  Q := LowerCase(Trim(AFilter));
  if FPaletteGridMode then
  begin
    RebuildPaletteGrid(Q, Tok, IsLight);
    Exit;
  end;
  CatCounts := TStringList.Create;
  try
    for i := 0 to GetChipCatalogCount - 1 do
    begin
      Item := GetChipCatalogItem(i);
      if (Q <> '') and
         (Pos(Q, LowerCase(Item.Title)) = 0) and
         (Pos(Q, LowerCase(Item.Category)) = 0) and
         (Pos(Q, LowerCase(Item.MetricKey)) = 0) and
         (Pos(Q, LowerCase(Item.Description)) = 0) then
        Continue;
      CatCounts.Values[Item.Category] :=
        IntToStr(StrToIntDef(CatCounts.Values[Item.Category], 0) + 1);
    end;

    LastCat := '';
    MatchCount := 0;
    Y := 4;
    YExp := 4;
    HeaderTopCol := 4;
    W := Max(180, FPaletteScroll.ClientWidth - 12);
    FPaletteLastW := W;
    CatCollapsed := False;

    // Iterate grouped by category in canonical order: the builtin
    // catalog is contiguous, but runtime-discovered items are appended
    // as a tail and must join their category group instead of
    // re-opening it.
    OrdCats := BuildPaletteCategoryOrder;
    try
      SetLength(OrdIdx, GetChipCatalogCount);
      OrdN := 0;
      for OrdC := 0 to OrdCats.Count - 1 do
        for i := 0 to GetChipCatalogCount - 1 do
          if GetChipCatalogItem(i).Category = OrdCats[OrdC] then
          begin
            OrdIdx[OrdN] := i;
            Inc(OrdN);
          end;
    finally
      OrdCats.Free;
    end;

    for OrdI := 0 to High(OrdIdx) do
    begin
      i := OrdIdx[OrdI];
      Item := GetChipCatalogItem(i);
      if (Q <> '') and
         (Pos(Q, LowerCase(Item.Title)) = 0) and
         (Pos(Q, LowerCase(Item.Category)) = 0) and
         (Pos(Q, LowerCase(Item.MetricKey)) = 0) and
         (Pos(Q, LowerCase(Item.Description)) = 0) then
        Continue;

      if Item.Category <> LastCat then
      begin
        LastCat := Item.Category;
        CatCollapsed := (Q = '') and Assigned(FPaletteCollapsed) and
          (FPaletteCollapsed.IndexOf(LastCat) >= 0);
        CatTotal := StrToIntDef(CatCounts.Values[LastCat], 0);
        // One sub-panel per group: tiles keep their expanded local coords
        // and the panel height (animated, clipped by the parent) reveals
        // or folds them -- no per-tile motion during expand/collapse.
        if CatTotal > 0 then
          GrpExpH := 32 + CatTotal * CARD_STEP
        else
          GrpExpH := 32;
        GrpH := GrpExpH;
        if CatCollapsed then GrpH := 32;
        GrpPanel := TPanel.Create(FPaletteListPanel);
        GrpPanel.Parent := FPaletteListPanel;
        GrpPanel.BevelOuter := bvNone;
        GrpPanel.BorderStyle := bsNone;
        GrpPanel.Color := FPaletteListPanel.Color;
        GrpPanel.SetBounds(4, Y, W, GrpH);
        SetLength(FPaletteGroups, Length(FPaletteGroups) + 1);
        with FPaletteGroups[High(FPaletteGroups)] do
        begin
          Cat := LastCat;
          Panel := GrpPanel;
          ExpH := GrpExpH;
        end;
        HdrPanel := TPanel.Create(GrpPanel);
        HdrPanel.Parent := GrpPanel;
        HdrPanel.BevelOuter := bvNone;
        HdrPanel.Hint := LastCat;
        HdrPanel.Cursor := crHandPoint;
        HdrPanel.OnClick := @PaletteCategoryClick;
        HdrPanel.OnPaint := @PaletteHeaderPaint;
        HdrPanel.OnMouseEnter := @PaletteCardMouseEnter;
        HdrPanel.OnMouseLeave := @PaletteCardMouseLeave;
        HdrPanel.SetBounds(0, 0, W, 30);
        HeaderTopCol := Y;
        TileInCat := 0;
        SetLength(FPaletteEntries, Length(FPaletteEntries) + 1);
        with FPaletteEntries[High(FPaletteEntries)] do
        begin
          Ctrl := HdrPanel;
          Cat := LastCat;
          CatCount := CatTotal;
          IsHeader := True;
          ExpTop := YExp;
        end;
        HdrPanel.Invalidate;
        Inc(Y, GrpH);
        Inc(YExp, GrpExpH);
      end;

      Inc(MatchCount);
      Card := TPanel.Create(GrpPanel);
      Card.Parent := GrpPanel;
      Card.BevelOuter := bvNone;
      Card.Hint := Item.Description + ' (click or drag to canvas)';
      Card.ShowHint := True;
      Card.Cursor := crHandPoint;
      Card.Tag := i;
      Card.SetBounds(0, 32 + TileInCat * CARD_STEP, W, CARD_H);
      Card.Visible := not CatCollapsed;
      SetLength(FPaletteEntries, Length(FPaletteEntries) + 1);
      with FPaletteEntries[High(FPaletteEntries)] do
      begin
        Ctrl := Card;
        Cat := LastCat;
        CatCount := 0;
        IsHeader := False;
        ExpTop := HeaderTopCol + 32 + TileInCat * CARD_STEP;
      end;
      Inc(TileInCat);
      Card.OnPaint := @PaletteCardPaint;
      Card.OnClick := @PaletteChipClick;
      Card.OnMouseDown := @PaletteChipMouseDown;
      Card.OnMouseEnter := @PaletteCardMouseEnter;
      Card.OnMouseLeave := @PaletteCardMouseLeave;
    end;

    if MatchCount = 0 then
    begin
      CatLbl := TLabel.Create(FPaletteListPanel);
      CatLbl.Parent := FPaletteListPanel;
      CatLbl.Caption := '  No chips match your search — click to clear.';
      CatLbl.Hint := 'Clear search';
      CatLbl.Cursor := crHandPoint;
      CatLbl.OnClick := @PaletteClearSearchClick;
      CatLbl.AutoSize := False;
      CatLbl.SetBounds(4, Y, W, 22);
      Inc(Y, 24);
    end;
  finally
    CatCounts.Free;
  end;

  if Assigned(FPaletteCountLbl) then
  begin
    FPaletteCountLbl.Caption :=
      IntToStr(MatchCount) + '/' + IntToStr(GetChipCatalogCount);
    FPaletteCountLbl.Font.Color := Tok.Muted;
  end;
  if Assigned(FPaletteClearLbl) then
    FPaletteClearLbl.Font.Color := Tok.Muted;
  if Assigned(FPaletteSearchGlyph) then
    FPaletteSearchGlyph.Font.Color := Tok.Muted;
  if Assigned(FPaletteSearchEdit) then
  begin
    if IsLight then
      FPaletteSearchEdit.Color := RGBToColor(255, 255, 255)
    else
      FPaletteSearchEdit.Color := RGBToColor(17, 26, 45);
  end;
  if Assigned(FPaletteSearchRow) then
    FPaletteSearchRow.Invalidate;
  if Assigned(FPaletteClearLbl) then
    FPaletteClearLbl.Visible := Q <> '';

  FPaletteListPanel.Height := Y + 4;
  finally
    {$IFDEF LCLqt6}
    if FPaletteListPanel.HandleAllocated then
      QWidget_setUpdatesEnabled(TQtWidget(FPaletteListPanel.Handle).Widget, True);
    {$ENDIF}
    FPaletteListPanel.EnableAutoSizing;
  end;
end;

procedure TMangoHudNextUiHelper.PaletteCategoryClick(Sender: TObject);
var
  Cat: string;
  Idx, i: Integer;
  WasCollapsed: Boolean;
  Cats: TStringList;
begin
  if not (Sender is TControl) then Exit;
  Cat := TControl(Sender).Hint;
  if Cat = '' then Exit;
  if not Assigned(FPaletteCollapsed) then
  begin
    FPaletteCollapsed := TStringList.Create;
    FPaletteCollapsed.Sorted := True;
  end;
  Idx := FPaletteCollapsed.IndexOf(Cat);
  WasCollapsed := Idx >= 0;
  if WasCollapsed then
  begin
    FPaletteCollapsed.Delete(Idx);
    // Accordion: expanding a group collapses every other group, so at
    // most one group is ever expanded in the chips panel.
    Cats := BuildPaletteCategoryOrder;
    try
      for i := 0 to Cats.Count - 1 do
        if (not SameText(Cats[i], Cat)) and
           (FPaletteCollapsed.IndexOf(Cats[i]) < 0) then
          FPaletteCollapsed.Add(Cats[i]);
    finally
      Cats.Free;
    end;
  end
  else
    FPaletteCollapsed.Add(Cat);
  if Trim(FPaletteSearchEdit.Text) <> '' then
    // Search active: instant rebuild, deferred so the clicked label is
    // not freed inside its own click dispatch.
    Application.QueueAsyncCall(@PaletteRebuildAsync, 0)
  else
    StartPaletteCategoryAnim;
end;

procedure TMangoHudNextUiHelper.PaletteRebuildAsync(Data: PtrInt);
begin
  RebuildPaletteList(FPaletteSearchEdit.Text);
end;

procedure TMangoHudNextUiHelper.SchedulePaletteRebuild;
begin
  if Assigned(FPaletteRefreshTimer) then
    FPaletteRefreshTimer.Enabled := True;
end;

procedure TMangoHudNextUiHelper.PaletteRefreshTimerTick(Sender: TObject);
begin
  FPaletteRefreshTimer.Enabled := False;
  if Assigned(FPaletteSearchEdit) then
    RebuildPaletteList(FPaletteSearchEdit.Text);
end;

procedure TMangoHudNextUiHelper.StartPaletteCategoryAnim;
var
  i, j, Y, ToH: Integer;
  SearchActive: Boolean;
begin
  if (Length(FPaletteGroups) = 0) or (not Assigned(FPaletteAnimTimer)) then
  begin
    Application.QueueAsyncCall(@PaletteRebuildAsync, 0);
    Exit;
  end;
  SearchActive := Assigned(FPaletteSearchEdit) and
    (Trim(FPaletteSearchEdit.Text) <> '');
  SetLength(FPaletteAnimFromTop, Length(FPaletteGroups));
  SetLength(FPaletteAnimToTop, Length(FPaletteGroups));
  SetLength(FPaletteAnimFromGH, Length(FPaletteGroups));
  SetLength(FPaletteAnimToGH, Length(FPaletteGroups));
  Y := 4;
  for i := 0 to High(FPaletteGroups) do
  begin
    FPaletteAnimFromTop[i] := FPaletteGroups[i].Panel.Top;
    FPaletteAnimFromGH[i] := FPaletteGroups[i].Panel.Height;
    if (not SearchActive) and Assigned(FPaletteCollapsed) and
       (FPaletteCollapsed.IndexOf(FPaletteGroups[i].Cat) >= 0) then
      ToH := 32
    else
      ToH := FPaletteGroups[i].ExpH;
    FPaletteAnimToGH[i] := ToH;
    FPaletteAnimToTop[i] := Y;
    Inc(Y, ToH);
  end;
  FPaletteAnimFromH := FPaletteListPanel.Height;
  if FPaletteGridMode then
    FPaletteAnimToH := Y + 8
  else
    FPaletteAnimToH := Y + 4;
  // Groups whose height changes take part in the fold: their tiles must
  // be visible so the growing/shrinking panel clip reveals/folds them
  // smoothly (no per-tile motion, no pop-in).
  for i := 0 to High(FPaletteEntries) do
  begin
    if FPaletteEntries[i].IsHeader then
      FPaletteEntries[i].Ctrl.Invalidate
    else
    begin
      for j := 0 to High(FPaletteGroups) do
        if SameText(FPaletteGroups[j].Cat, FPaletteEntries[i].Cat) and
           (FPaletteAnimFromGH[j] <> FPaletteAnimToGH[j]) then
        begin
          FPaletteEntries[i].Ctrl.Visible := True;
          Break;
        end;
    end;
  end;
  FPaletteAnimStart := GetTickCount64;
  FPaletteAnimTimer.Enabled := True;
end;

procedure TMangoHudNextUiHelper.PaletteAnimTick(Sender: TObject);
const
  ANIM_MS = 260;
var
  i, V: Integer;
  T, Ease, U: Double;
  Elapsed: QWord;
  Pnl: TPanel;
begin
  if Length(FPaletteGroups) = 0 then
  begin
    FPaletteAnimTimer.Enabled := False;
    Exit;
  end;
  // Clock-based progress: a late timer tick lands on the right frame
  // instead of stretching the motion, which is what made the old fixed
  // 8-step animation judder.
  Elapsed := GetTickCount64 - FPaletteAnimStart;
  if Elapsed >= ANIM_MS then
  begin
    for i := 0 to High(FPaletteGroups) do
    begin
      FPaletteGroups[i].Panel.Top := FPaletteAnimToTop[i];
      FPaletteGroups[i].Panel.Height := FPaletteAnimToGH[i];
    end;
    FPaletteListPanel.Height := FPaletteAnimToH;
    // Folded groups go back to invisible tiles (the panel clip already
    // hides them; this just avoids painting hidden tiles on rebuilds).
    for i := 0 to High(FPaletteEntries) do
      if (not FPaletteEntries[i].IsHeader) and Assigned(FPaletteCollapsed) and
         (FPaletteCollapsed.IndexOf(FPaletteEntries[i].Cat) >= 0) and
         Assigned(FPaletteSearchEdit) and (Trim(FPaletteSearchEdit.Text) = '') then
        FPaletteEntries[i].Ctrl.Visible := False;
    FPaletteAnimTimer.Enabled := False;
    Exit;
  end;
  T := Elapsed / ANIM_MS;
  // Ease-in-out cubic: slow departure and landing, no snap at the ends.
  if T < 0.5 then
    Ease := 4 * T * T * T
  else
  begin
    U := -2 * T + 2;
    Ease := 1 - (U * U * U) / 2;
  end;
  // Only the group panels move (a handful of controls), tiles never do.
  for i := 0 to High(FPaletteGroups) do
  begin
    Pnl := FPaletteGroups[i].Panel;
    V := FPaletteAnimFromTop[i] +
      Round((FPaletteAnimToTop[i] - FPaletteAnimFromTop[i]) * Ease);
    if Pnl.Top <> V then Pnl.Top := V;
    V := FPaletteAnimFromGH[i] +
      Round((FPaletteAnimToGH[i] - FPaletteAnimFromGH[i]) * Ease);
    if Pnl.Height <> V then Pnl.Height := V;
  end;
  V := FPaletteAnimFromH + Round((FPaletteAnimToH - FPaletteAnimFromH) * Ease);
  if FPaletteListPanel.Height <> V then FPaletteListPanel.Height := V;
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

function TMangoHudNextUiHelper.InspMakeLabel(AParent: TWinControl;
  const ACap: string; AX, AY, AW: Integer; ABold: Boolean = False): TLabel;
begin
  Result := TLabel.Create(AParent);
  Result.Parent := AParent;
  Result.Caption := ACap;
  Result.ShowAccelChar := False;
  Result.Transparent := True;
  if ABold then Result.Font.Style := [fsBold];
  Result.SetBounds(AX, AY, AW, INSP_LBL_H);
end;

function TMangoHudNextUiHelper.InspMakeSpin(AParent: TWinControl;
  ALabel: TLabel; AX, AY, AW, AMin, AMax: Integer; const AHInt: string): TSpinEdit;
begin
  Result := TSpinEdit.Create(AParent);
  Result.Parent := AParent;
  Result.MinValue := AMin;
  Result.MaxValue := AMax;
  if AHInt <> '' then begin Result.Hint := AHInt; Result.ShowHint := True; end;
  Result.SetBounds(AX, AY + INSP_LBL_H + 2, AW, INSP_CTRL_H);
  // Qt expands QSpinBox to its style minimum size hint; pin exact size.
  Result.Constraints.MinWidth := AW;
  Result.Constraints.MaxWidth := AW;
  Result.Constraints.MinHeight := INSP_CTRL_H;
  Result.Constraints.MaxHeight := INSP_CTRL_H;
  Result.TabOrder := FInspTabCounter; Inc(FInspTabCounter);
  Result.OnChange := @InspectorControlChanged;
  Result.OnExit := @InspectorControlExit;
  if Assigned(ALabel) then ALabel.FocusControl := Result;
end;

function TMangoHudNextUiHelper.InspMakeEdit(AParent: TWinControl;
  ALabel: TLabel; AX, AY, AW: Integer; const AHInt: string = ''): TEdit;
begin
  Result := TEdit.Create(AParent);
  Result.Parent := AParent;
  if AHInt <> '' then begin Result.Hint := AHInt; Result.ShowHint := True; end;
  Result.SetBounds(AX, AY + INSP_LBL_H + 2, AW, INSP_CTRL_H);
  Result.Constraints.MinWidth := AW;
  Result.Constraints.MaxWidth := AW;
  Result.Constraints.MinHeight := INSP_CTRL_H;
  Result.Constraints.MaxHeight := INSP_CTRL_H;
  Result.TabOrder := FInspTabCounter; Inc(FInspTabCounter);
  Result.OnChange := @InspectorControlChanged;
  Result.OnExit := @InspectorControlExit;
  if Assigned(ALabel) then ALabel.FocusControl := Result;
end;

function TMangoHudNextUiHelper.InspMakeCard(AParent: TPanel;
  const ACap: string; AY: Integer): TPanel;
var
  Hdr: TLabel;
begin
  Result := TPanel.Create(AParent);
  Result.Parent := AParent;
  Result.BevelOuter := bvNone;
  Result.BorderStyle := bsNone;
  Result.Caption := '';
  Result.SetBounds(6, AY, INSP_CARD_W, 60);
  if FOwnerForm is Tgoverlayform then
    Result.OnPaint := @Tgoverlayform(FOwnerForm).SubCardPaint;
  Hdr := InspMakeLabel(Result, ACap, 10, 6, INSP_CARD_W - 20, True);
  Hdr.Tag := INSP_CAT_TAG;
end;

procedure TMangoHudNextUiHelper.InspMakeColorRow(AParent: TWinControl;
  const ACap, AHInt: string; AY: Integer; out AEdit: TEdit;
  out ABtn: TColorButton; out AAlphaSpin: TSpinEdit; AOnPick: TNotifyEvent);
var
  Lbl: TLabel;
begin
  Lbl := InspMakeLabel(AParent, ACap, INSP_X1, AY, INSP_COL_W * 2);
  ABtn := TColorButton.Create(AParent);
  ABtn.Parent := AParent;
  ABtn.Hint := AHInt;
  ABtn.ShowHint := True;
  ABtn.SetBounds(INSP_X1, AY + INSP_LBL_H + 2, INSP_CTRL_H, INSP_CTRL_H);
  // TColorButton is a speed button: not a tab stop, no TabOrder.
  ABtn.OnColorChanged := AOnPick;
  AEdit := TEdit.Create(AParent);
  AEdit.Parent := AParent;
  AEdit.Font.Name := 'Monospace';
  AEdit.SetBounds(INSP_X1 + 32, AY + INSP_LBL_H + 2, 100, INSP_CTRL_H);
  AEdit.TabOrder := FInspTabCounter; Inc(FInspTabCounter);
  AEdit.OnChange := @InspectorControlChanged;
  AEdit.OnExit := @InspectorControlExit;
  Lbl.FocusControl := AEdit;
  AAlphaSpin := TSpinEdit.Create(AParent);
  AAlphaSpin.Parent := AParent;
  AAlphaSpin.MinValue := 0;
  AAlphaSpin.MaxValue := 100;
  AAlphaSpin.Value := 100;
  AAlphaSpin.Hint := ACap + ' opacity (%) — alpha channel of the hex value';
  AAlphaSpin.ShowHint := True;
  AAlphaSpin.SetBounds(INSP_X1 + 136, AY + INSP_LBL_H + 2, 64, INSP_CTRL_H);
  AAlphaSpin.Constraints.MinWidth := 64;
  AAlphaSpin.Constraints.MaxWidth := 64;
  AAlphaSpin.Constraints.MinHeight := INSP_CTRL_H;
  AAlphaSpin.Constraints.MaxHeight := INSP_CTRL_H;
  AAlphaSpin.TabOrder := FInspTabCounter; Inc(FInspTabCounter);
  AAlphaSpin.OnChange := @ColorAlphaChanged;
  AAlphaSpin.OnExit := @InspectorControlExit;
end;

procedure TMangoHudNextUiHelper.MarkHexEdit(AEdit: TEdit);
var
  SS: WideString;
  Invalid: Boolean;
begin
  if not Assigned(AEdit) then Exit;
  Invalid := not IsValidHexColorText(AEdit.Text);
  if Invalid then
    AEdit.Font.Color := RGBToColor(220, 38, 38)
  else
    AEdit.Font.Color := clDefault;
  // Qt QSS wins over Font.Color, so paint the invalid state via stylesheet too.
  if AEdit.HandleAllocated then
  begin
    if CurrentTheme = tmLight then
    begin
      if Invalid then
        SS := WideString('QLineEdit { border: 1px solid rgb(220,38,38); color: rgb(185,28,28); border-radius: 4px; padding: 2px 6px; }')
      else
        SS := WideString('QLineEdit { border: 1px solid rgb(200,200,200); border-radius: 4px; padding: 2px 6px; }');
    end
    else
    begin
      if Invalid then
        SS := WideString('QLineEdit { background-color: rgb(38,46,72); color: rgb(248,113,113); border: 1px solid rgb(220,38,38); border-radius: 4px; padding: 2px 6px; }')
      else
        SS := WideString('QLineEdit { background-color: rgb(38,46,72); color: rgb(255,255,255); border: 1px solid rgb(55,70,108); border-radius: 4px; padding: 2px 6px; }');
    end;
    QWidget_setStyleSheet(TQtWidget(AEdit.Handle).Widget, @SS);
  end;
end;

procedure TMangoHudNextUiHelper.ApplyAlphaToEdit(AEdit: TEdit; ASpin: TSpinEdit);
var
  S: string;
  A: Byte;
begin
  if FUpdating or not Assigned(AEdit) or not Assigned(ASpin) then Exit;
  S := Trim(AEdit.Text);
  if not IsValidHexColorText(S) then Exit;
  A := Round(ASpin.Value * 255 / 100);
  if Length(S) = 6 then
    AEdit.Text := LowerCase(S) + Format('%.2x', [A])
  else
    AEdit.Text := LowerCase(Copy(S, 1, 6)) + Format('%.2x', [A]);
end;

procedure TMangoHudNextUiHelper.ColorAlphaChanged(Sender: TObject);
begin
  if Sender = FSecBgAlphaSpin then ApplyAlphaToEdit(FSecBgEdit, FSecBgAlphaSpin)
  else if Sender = FSecAccentAlphaSpin then ApplyAlphaToEdit(FSecAccentColorEdit, FSecAccentAlphaSpin)
  else if Sender = FChipColorAlphaSpin then ApplyAlphaToEdit(FChipColorEdit, FChipColorAlphaSpin)
  else if Sender = FChipBgAlphaSpin then ApplyAlphaToEdit(FChipBgEdit, FChipBgAlphaSpin)
  else if Sender = FRowBgAlphaSpin then ApplyAlphaToEdit(FRowBgEdit, FRowBgAlphaSpin);
end;

procedure TMangoHudNextUiHelper.ApplyPickedColor(ABtn: TColorButton;
  AEdit: TEdit; AAlphaSpin: TSpinEdit);
var
  A: Byte;
begin
  if FUpdating then Exit;
  A := HexAlphaByte(AEdit.Text);
  AEdit.Text := FormatRGBA(ABtn.ButtonColor, A);
  if Assigned(AAlphaSpin) then
  begin
    FUpdating := True;
    try
      AAlphaSpin.Value := Round(A * 100 / 255);
    finally
      FUpdating := False;
    end;
  end;
end;

procedure TMangoHudNextUiHelper.ScaleBarChanged(Sender: TObject);
begin
  if FUpdating then Exit;
  if Sender = FWinScaleBar then
    FWinScaleSpin.Value := FWinScaleBar.Position
  else if Sender = FSecScaleBar then
    FSecScaleSpin.Value := FSecScaleBar.Position;
end;

procedure TMangoHudNextUiHelper.SegmentOptionClick(Sender: TObject);
var
  T: Integer;
begin
  if FUpdating then Exit;
  T := TComponent(Sender).Tag;
  if (T >= 100) and (T < 200) then FWinDirSel := T - 100
  else if (T >= 200) and (T < 300) then FSecAccentSel := T - 200
  else if (T >= 300) and (T < 400) then FChipAlignSel := T - 300
  else if (T >= 400) and (T < 500) then FChipSepSel := T - 400
  else Exit;
  RefreshSegmentOptions;
  InspectorControlChanged(Sender);
end;

procedure TMangoHudNextUiHelper.RefreshSegmentOptions;

  procedure StyleSegGroup(ABtns: array of TBitBtn; ASel, ACount: Integer);
  var
    Tok: TMhDesignerTokens;
    i: Integer;
    Bg, Fg, Rad, SS: string;

    function RGBStr(C: TColor): string;
    var
      R: Longint;
    begin
      R := ColorToRGB(C);
      Result := Format('rgb(%d,%d,%d)', [Red(R), Green(R), Blue(R)]);
    end;

  begin
    if ACount <= 0 then Exit;
    Tok := DesignerTokens(CurrentTheme = tmLight);
    for i := 0 to ACount - 1 do
    begin
      if not Assigned(ABtns[i]) then Continue;
      if i = ASel then
      begin
        Bg := RGBStr(Tok.Accent);
        if CurrentTheme = tmLight then Fg := 'rgb(255,255,255)' else Fg := 'rgb(6,32,46)';
        ABtns[i].Font.Style := [fsBold];
      end
      else
      begin
        Bg := RGBStr(Tok.Panel);
        Fg := RGBStr(Tok.Text);
        ABtns[i].Font.Style := [];
      end;
      if (ACount = 1) then Rad := '6px'
      else if i = 0 then Rad := '6px 0px 0px 6px'
      else if i = ACount - 1 then Rad := '0px 6px 6px 0px'
      else Rad := '0px';
      SS := WideString(Format(
        'QPushButton { background-color: %s; color: %s; border: 1px solid %s; border-radius: %s; padding: 2px 2px; font-weight: %s; } ' +
        'QPushButton:hover { border: 1px solid %s; }',
        [Bg, Fg, RGBStr(Tok.Border), Rad, IfThen(i = ASel, '800', '500'), RGBStr(Tok.Accent)]));
      if not ABtns[i].HandleAllocated then ABtns[i].HandleNeeded;
      if ABtns[i].HandleAllocated then
        QWidget_setStyleSheet(TQtWidget(ABtns[i].Handle).Widget, @SS);
    end;
  end;

begin
  StyleSegGroup(FWinDirBtns, FWinDirSel, 2);
  StyleSegGroup(FSecAccentBtns, FSecAccentSel, 5);
  StyleSegGroup(FChipAlignBtns, FChipAlignSel, 4);
  StyleSegGroup(FChipSepBtns, FChipSepSel, 3);
end;

procedure TMangoHudNextUiHelper.ApplyInspectorLabelTheme(AParent: TWinControl;
  ACol, AAccentCol: TColor);
var
  i: Integer;
begin
  if not Assigned(AParent) then Exit;
  for i := 0 to AParent.ComponentCount - 1 do
  begin
    if AParent.Components[i] is TLabel then
    begin
      if TLabel(AParent.Components[i]).Tag = INSP_CAT_TAG then
        TLabel(AParent.Components[i]).Font.Color := AAccentCol
      else
        TLabel(AParent.Components[i]).Font.Color := ACol;
    end;
    if AParent.Components[i] is TWinControl then
      ApplyInspectorLabelTheme(TWinControl(AParent.Components[i]), ACol, AAccentCol);
  end;
end;

procedure TMangoHudNextUiHelper.SyncInspectorFromSelection;
var
  W: TMhWindow;
  S: TMhSection;
  C: TMhChip;
  wi, si, ri, ci, i, ActiveSeg: Integer;
  Col: TColor;
  Alpha: Byte;
begin
  FUpdating := True;
  try
    wi := FCanvasCtrl.SelWin;
    si := FCanvasCtrl.SelSec;
    ri := FCanvasCtrl.SelRow;
    ci := FCanvasCtrl.SelChip;

    case FCanvasCtrl.SelectionLevel of
      mslWindow: ActiveSeg := 0;
      mslSection: ActiveSeg := 1;
      mslRow: ActiveSeg := 2;
      mslChip: ActiveSeg := 3;
    else
      ActiveSeg := -1;
    end;
    if FInspectorLevel >= 0 then
      ActiveSeg := FInspectorLevel;
    for i := 0 to 3 do
      if i = ActiveSeg then
        FSegButtons[i].Font.Style := [fsBold]
      else
        FSegButtons[i].Font.Style := [];

    FWinPropsGroup.Visible := ActiveSeg = 0;
    FSecGroup.Visible := ActiveSeg = 1;
    FRowGroup.Visible := ActiveSeg = 2;
    FChipGroup.Visible := ActiveSeg = 3;
    FEmptyLbl.Visible := ActiveSeg < 0;

    if (wi < 0) or (wi >= FConfig.DesignerDoc.WindowCount) then
    begin
      FWinPropsGroup.Visible := False;
      FSecGroup.Visible := False;
      FRowGroup.Visible := False;
      FChipGroup.Visible := False;
      FEmptyLbl.Visible := True;
      FBreadcrumbLbl.Caption := ' No selection — click an element or drag a chip onto the canvas';
      FUpdating := False;
      UpdateSegmentStates;
      UpdateStatusFooter;
      Exit;
    end;

    W := FConfig.DesignerDoc.Windows[wi];

    // Clamp the effective level to what the document actually has
    if ActiveSeg > 0 then
    begin
      if W.SectionCount = 0 then
        ActiveSeg := 0
      else if (ActiveSeg > 1) and (W.Sections[Max(0, si)].RowCount = 0) then
        ActiveSeg := 1
      else if (ActiveSeg > 2) and (si >= 0) and (si < W.SectionCount) and
         (ri >= 0) and (ri < W.Sections[si].RowCount) and
         (W.Sections[si].Rows[ri].ChipCount = 0) then
        ActiveSeg := 2;
      FWinPropsGroup.Visible := ActiveSeg = 0;
      FSecGroup.Visible := ActiveSeg = 1;
      FRowGroup.Visible := ActiveSeg = 2;
      FChipGroup.Visible := ActiveSeg = 3;
      for i := 0 to 3 do
        if i = ActiveSeg then FSegButtons[i].Font.Style := [fsBold] else FSegButtons[i].Font.Style := [];
    end;

    FBreadcrumbLbl.Caption := ' ' + W.Title;

    FWinPosXSpin.Value := W.PosX;
    FWinPosYSpin.Value := W.PosY;
    FWinGapSpin.Value := W.SectionGap;
    FWinScaleSpin.Value := Round(IfThen(W.Scale > 0, W.Scale, 1.0) * 100);
    FWinScaleBar.Position := FWinScaleSpin.Value;
    FWinBgToggle.Checked := W.Background;
    if W.SectionDirection = msdHorizontal then FWinDirSel := 1 else FWinDirSel := 0;

    for i := 0 to 8 do
      if W.Anchor = ANCHOR_VALUES[i] then
      begin
        FAnchorBtns[i].Font.Style := [fsBold];
        FAnchorBtns[i].Font.Color := RGBToColor(48, 190, 240);
      end
      else
      begin
        FAnchorBtns[i].Font.Style := [];
        FAnchorBtns[i].Font.Color := clDefault;
      end;

    S := nil;
    if (si >= 0) and (si < W.SectionCount) then
    begin
      S := W.Sections[si];
      FBreadcrumbLbl.Caption := FBreadcrumbLbl.Caption + ' › ' + IfThen(S.Title <> '', S.Title, 'Section');
      FSecBgEdit.Text := S.BgColor;
      FSecBgBtn.ButtonColor := ParseHexToTColor(S.BgColor, clWhite, Alpha);
      FSecBgAlphaSpin.Value := Round(Alpha * 100 / 255);
      MarkHexEdit(FSecBgEdit);
      FSecPadSpin.Value := S.Padding;
      FSecScaleSpin.Value := Round(IfThen(S.Scale > 0, S.Scale, 1.0) * 100);
      FSecScaleBar.Position := FSecScaleSpin.Value;
      FSecColGapSpin.Value := S.ColGap;
      FSecRowGapSpin.Value := S.RowGap;
      FSecAccentSel := Ord(S.AccentEdge);
      FSecAccentColorEdit.Text := S.AccentColor;
      FSecAccentBtn.ButtonColor := ParseHexToTColor(S.AccentColor, clWhite, Alpha);
      FSecAccentAlphaSpin.Value := Round(Alpha * 100 / 255);
      MarkHexEdit(FSecAccentColorEdit);
      FSecSepToggle.Checked := S.SeparatorAfter;
    end;

    if Assigned(S) and (ri >= 0) and (ri < S.RowCount) then
    begin
      FBreadcrumbLbl.Caption := FBreadcrumbLbl.Caption + ' › Row ' + IntToStr(ri + 1);
      FRowBgEdit.Text := S.Rows[ri].BgColor;
      FRowBgBtn.ButtonColor := ParseHexToTColor(S.Rows[ri].BgColor, clWhite, Alpha);
      FRowBgAlphaSpin.Value := Round(Alpha * 100 / 255);
      MarkHexEdit(FRowBgEdit);
      FRowPadSpin.Value := S.Rows[ri].Padding;
      FRowColGapSpin.Value := S.Rows[ri].ColGap;
      if S.Rows[ri].Padding < 0 then
        FRowPadLbl.Caption := 'Padding (inherit)'
      else
        FRowPadLbl.Caption := 'Padding';
      if S.Rows[ri].ColGap < 0 then
        FRowColGapLbl.Caption := 'Column gap (inherit)'
      else
        FRowColGapLbl.Caption := 'Column gap';
    end;

    if Assigned(S) and (ri >= 0) and (ri < S.RowCount) and
       (ci >= 0) and (ci < S.Rows[ri].ChipCount) then
    begin
      C := S.Rows[ri].Chips[ci];
      FBreadcrumbLbl.Caption := FBreadcrumbLbl.Caption + ' › ' + C.DisplayLabel;
      FChipTextEdit.Text := C.Text;
      FChipFormatEdit.Text := C.FormatStr;
      FChipColorEdit.Text := C.Color;
      Col := ParseHexToTColor(C.Color, clWhite, Alpha);
      FChipColorBtn.ButtonColor := Col;
      FChipColorAlphaSpin.Value := Round(Alpha * 100 / 255);
      MarkHexEdit(FChipColorEdit);
      FChipBgEdit.Text := C.BgColor;
      FChipBgBtn.ButtonColor := ParseHexToTColor(C.BgColor, clWhite, Alpha);
      FChipBgAlphaSpin.Value := Round(Alpha * 100 / 255);
      MarkHexEdit(FChipBgEdit);
      FChipFontSizeSpin.Value := C.FontSize;
      FChipPrecisionSpin.Value := C.Precision;
      FChipColSpanSpin.Value := C.ColSpan;
      FChipUnitCombo.ItemIndex := Ord(C.UnitMode);
      FChipCustomUnitEdit.Text := C.CustomUnit;
      FChipCustomUnitEdit.Visible := C.UnitMode = mumCustom;
      FChipCustomUnitLbl.Visible := C.UnitMode = mumCustom;
      case C.Align of
        maLeft:   FChipAlignSel := 1;
        maCenter: FChipAlignSel := 2;
        maRight:  FChipAlignSel := 3;
      else
        FChipAlignSel := 0;
      end;
      FChipSepSel := Ord(C.SeparatorRight);
      FChipBorderMask := 0;
      if C.BorderTop then FChipBorderMask := FChipBorderMask or 1;
      if C.BorderBottom then FChipBorderMask := FChipBorderMask or 2;
      if C.BorderLeft then FChipBorderMask := FChipBorderMask or 4;
      if C.BorderRight then FChipBorderMask := FChipBorderMask or 8;
      FChipBorderColorEdit.Text := C.BorderColor;
      FChipBorderColorBtn.ButtonColor := ParseHexToTColor(C.BorderColor, clWhite, Alpha);
      FChipBorderAlphaSpin.Value := Round(Alpha * 100 / 255);
      MarkHexEdit(FChipBorderColorEdit);
      FChipBorderThickSpin.Value := C.BorderThickness;
      UpdateBorderButtons;
      FChipExecEdit.Text := C.ExecCommand;
    end;
  finally
    FUpdating := False;
  end;
  RefreshSegmentOptions;
  UpdateSegmentStates;
  UpdateStatusFooter;
end;

procedure TMangoHudNextUiHelper.ApplyAdvancedVisibility;
begin
  // Only the Chip tab keeps a collapsible Advanced category (Exec command);
  // Window/Section primary controls are always visible in their categories.
  if not Assigned(FChipAdvancedPanel) then Exit;
  FChipAdvancedPanel.Visible := FChipAdvExpanded;
  if FChipAdvExpanded then FChipAdvancedPanel.Height := FChipAdvFullH;
  if Assigned(FChipAdvToggle) then
    FChipAdvToggle.Caption := IfThen(FChipAdvExpanded, '▾ Advanced', '▸ Advanced');
  if FChipGroupCollapsedH > 0 then
    FChipGroup.Height := FChipGroupCollapsedH +
      IfThen(FChipAdvExpanded, FChipAdvFullH + 8, 0);
end;

procedure TMangoHudNextUiHelper.LayoutStatusBar;
var
  PW, X, SegW, SegAvail, VisibleSegs, LiveW, RestoreW, i: Integer;
const
  MODE_GROUP_W = 182; // Canvas text label (68) + Labels (56) + Values (58) + gaps
  COUNTS_W = 184;
begin
  if not Assigned(FStatusPanel) then Exit;
  PW := FStatusPanel.ClientWidth;
  if PW <= 0 then Exit;

  RestoreW := 0;
  if Assigned(FRestoreThemeBtn) and FRestoreThemeBtn.Visible then
    RestoreW := 178;

  if Assigned(FStatusCountsLbl) then
    FStatusCountsLbl.Visible := PW >= 700;

  LiveW := PW div 5;
  if LiveW < 110 then LiveW := 110;
  if LiveW > 230 then LiveW := 230;

  VisibleSegs := 0;
  for i := 0 to 3 do
    if Assigned(FStatusSegLbls[i]) and FStatusSegLbls[i].Visible then
      Inc(VisibleSegs);

  SegAvail := PW - 8 - MODE_GROUP_W - LiveW - RestoreW - 30;
  if Assigned(FStatusCountsLbl) and FStatusCountsLbl.Visible then
    Dec(SegAvail, COUNTS_W);
  SegW := 0;
  if VisibleSegs > 0 then
  begin
    SegW := SegAvail div VisibleSegs;
    if SegW < 56 then SegW := 56;
    if SegW > 150 then SegW := 150;
  end;

  X := 8;
  for i := 0 to 3 do
    if Assigned(FStatusSegLbls[i]) and FStatusSegLbls[i].Visible then
    begin
      FStatusSegLbls[i].SetBounds(X, 4, SegW, 20);
      Inc(X, SegW + 2);
    end;
  Inc(X, 4);

  if Assigned(FStatusModeLbl) then
  begin
    FStatusModeLbl.SetBounds(X, 4, 66, 20);
    Inc(X, 68);
  end;
  if Assigned(FModeLabelsBtn) then
  begin
    FModeLabelsBtn.SetBounds(X, 3, 56, 22);
    Inc(X, 58);
  end;
  if Assigned(FModeValuesBtn) then
    FModeValuesBtn.SetBounds(X, 3, 58, 22);
  Inc(X, 66);

  if Assigned(FStatusLiveLbl) then
    FStatusLiveLbl.SetBounds(X, 4, LiveW, 20);

  if Assigned(FStatusCountsLbl) and FStatusCountsLbl.Visible then
    FStatusCountsLbl.SetBounds(PW - RestoreW - COUNTS_W, 4, COUNTS_W - 8, 20);
end;

procedure TMangoHudNextUiHelper.StatusPanelPaint(Sender: TObject);
var
  Tok: TMhDesignerTokens;
begin
  if not (Sender is TPanel) then Exit;
  Tok := DesignerTokens(CurrentTheme = tmLight);
  TPanel(Sender).Canvas.Pen.Color := Tok.Border;
  TPanel(Sender).Canvas.Pen.Width := 1;
  TPanel(Sender).Canvas.MoveTo(0, 0);
  TPanel(Sender).Canvas.LineTo(TPanel(Sender).ClientWidth, 0);
end;

procedure TMangoHudNextUiHelper.UpdateStatusFooter;
var
  wi, si, ri, ci, i, Wins, Secs, Rows, Chips: Integer;
  W: TMhWindow;
  S: TMhSection;
  C: TMhChip;
  Tok: TMhDesignerTokens;
  Lvl: TMhSelectionLevel;

  procedure SetSeg(AIdx: Integer; const AText: string; AActive: Boolean);
  begin
    FStatusSegLbls[AIdx].Caption := AText;
    FStatusSegLbls[AIdx].Hint := AText;
    FStatusSegLbls[AIdx].ShowHint := True;
    FStatusSegLbls[AIdx].Visible := True;
    if AActive then
    begin
      FStatusSegLbls[AIdx].Font.Style := [fsBold];
      FStatusSegLbls[AIdx].Font.Color := Tok.Accent;
    end
    else
    begin
      FStatusSegLbls[AIdx].Font.Style := [];
      FStatusSegLbls[AIdx].Font.Color := Tok.Muted;
    end;
  end;

begin
  if not Assigned(FStatusPanel) then Exit;
  Tok := DesignerTokens(CurrentTheme = tmLight);

  UpdateStatusLiveLabel;

  if Assigned(FRestoreThemeBtn) then
    FRestoreThemeBtn.Visible := Assigned(FConfig) and Assigned(FConfig.DesignerDoc) and
      (FConfig.DesignerDoc.WindowCount = 0);

  // Document counts (read-only overview).
  Wins := 0; Secs := 0; Rows := 0; Chips := 0;
  if Assigned(FConfig) and Assigned(FConfig.DesignerDoc) then
  begin
    Wins := FConfig.DesignerDoc.WindowCount;
    for wi := 0 to Wins - 1 do
    begin
      W := FConfig.DesignerDoc.Windows[wi];
      Inc(Secs, W.SectionCount);
      for si := 0 to W.SectionCount - 1 do
      begin
        Inc(Rows, W.Sections[si].RowCount);
        for ri := 0 to W.Sections[si].RowCount - 1 do
          Inc(Chips, W.Sections[si].Rows[ri].ChipCount);
      end;
    end;
  end;
  if Assigned(FStatusCountsLbl) then
  begin
    FStatusCountsLbl.Caption :=
      Format('%d win · %d sec · %d rows · %d chips', [Wins, Secs, Rows, Chips]);
    FStatusCountsLbl.Hint := FStatusCountsLbl.Caption;
  end;

  for i := 0 to 3 do
  begin
    FStatusSegLbls[i].Caption := '';
    FStatusSegLbls[i].Hint := '';
    FStatusSegLbls[i].Visible := False;
  end;
  if (not Assigned(FConfig)) or (not Assigned(FConfig.DesignerDoc)) or
     (not Assigned(FCanvasCtrl)) then
  begin
    LayoutStatusBar;
    Exit;
  end;

  wi := FCanvasCtrl.SelWin;
  si := FCanvasCtrl.SelSec;
  ri := FCanvasCtrl.SelRow;
  ci := FCanvasCtrl.SelChip;
  Lvl := FCanvasCtrl.SelectionLevel;

  if (wi >= 0) and (wi < FConfig.DesignerDoc.WindowCount) then
  begin
    W := FConfig.DesignerDoc.Windows[wi];
    SetSeg(0, IfThen(W.Title <> '', W.Title, 'Window'), Lvl = mslWindow);
    if (si >= 0) and (si < W.SectionCount) then
    begin
      S := W.Sections[si];
      SetSeg(1, '› ' + IfThen(S.Title <> '', S.Title, 'Section'), Lvl = mslSection);
      if (ri >= 0) and (ri < S.RowCount) then
      begin
        SetSeg(2, '› Row ' + IntToStr(ri + 1), Lvl = mslRow);
        if (ci >= 0) and (ci < S.Rows[ri].ChipCount) then
        begin
          C := S.Rows[ri].Chips[ci];
          SetSeg(3, '› ' + C.DisplayLabel, Lvl = mslChip);
        end;
      end;
    end;
  end;
  LayoutStatusBar;
end;

procedure TMangoHudNextUiHelper.SyncSettingsFromConfig;
var
  i, GpuIdx, FontIdx: Integer;
  FontVal, FontDisp: string;
begin
  FUpdating := True;
  try
    i := FOutputCombo.Items.IndexOf(FConfig.OutputMode);
    if i < 0 then i := 0;
    FOutputCombo.ItemIndex := i;
    FFpsLimitSpin.Value := Round(FConfig.FpsLimit);

    FontVal := Trim(FConfig.Font);
    if (FontVal = '') or SameText(FontVal, 'default') then
      FFontCombo.ItemIndex := 0
    else
    begin
      FontIdx := -1;
      for i := 0 to FFontPaths.Count - 1 do
      begin
        if SameText(FFontPaths[i], FontVal) or
           SameText(ExtractFileName(FFontPaths[i]), ExtractFileName(FontVal)) then
        begin
          FontIdx := i;
          Break;
        end;
      end;
      if FontIdx < 0 then
      begin
        FontDisp := ChangeFileExt(ExtractFileName(FontVal), '');
        if FontDisp = '' then FontDisp := FontVal;
        FFontCombo.Items.Add(FontDisp);
        FFontPaths.Add(FontVal);
        FontIdx := FFontCombo.Items.Count - 1;
      end;
      FFontCombo.ItemIndex := FontIdx;
    end;

    FFontSizeSpin.Value := FConfig.FontSize;
    FGlobalScaleTrack.Position := FConfig.GlobalScalePercent;
    FGlobalScaleValLbl.Caption := IntToStr(FGlobalScaleTrack.Position) + '%';
    if Assigned(FCanvasCtrl) then
      FCanvasCtrl.SetGlobalScale(FConfig.GlobalScalePercent);
    FNoDisplayToggle.Checked := FConfig.NoDisplay;
    FRememberFocusToggle.Checked := FConfig.RememberFocus;

    if SameText(Trim(FConfig.GpuMode), 'ACTIVE') then
      FGpuModeCombo.ItemIndex := 0
    else
    begin
      GpuIdx := StrToIntDef(Trim(FConfig.GpuMode), FConfig.GpuIndex);
      if (GpuIdx >= 0) and (GpuIdx + 1 < FGpuModeCombo.Items.Count) then
        FGpuModeCombo.ItemIndex := GpuIdx + 1
      else
        FGpuModeCombo.ItemIndex := 1;
    end;

    if Trim(FConfig.CpuSensor) = '' then
    begin
      FCpuSensorCombo.ItemIndex := 0;
      FCpuSensorCombo.Text := 'Auto';
    end
    else
    begin
      i := FCpuSensorCombo.Items.IndexOf(Trim(FConfig.CpuSensor));
      if i >= 0 then
        FCpuSensorCombo.ItemIndex := i
      else
        FCpuSensorCombo.Text := Trim(FConfig.CpuSensor);
    end;

    FBlacklistMemo.Lines.Assign(FConfig.Blacklist);
    UpdateYamlEditorState;
  finally
    FUpdating := False;
  end;
end;

procedure TMangoHudNextUiHelper.SyncConfigFromSettings;
var
  i: Integer;
  Line, SensorVal: string;
begin
  if FOutputCombo.ItemIndex >= 0 then
    FConfig.OutputMode := FOutputCombo.Items[FOutputCombo.ItemIndex];
  FConfig.FpsLimit := FFpsLimitSpin.Value;
  if (FFontCombo.ItemIndex >= 0) and (FFontCombo.ItemIndex < FFontPaths.Count) then
    FConfig.Font := FFontPaths[FFontCombo.ItemIndex]
  else
    FConfig.Font := 'default';
  if Trim(FConfig.Font) = '' then FConfig.Font := 'default';
  FConfig.FontSize := FFontSizeSpin.Value;
  FConfig.GlobalScalePercent := FGlobalScaleTrack.Position;
  FConfig.OverridePosition := False;
  FConfig.NoDisplay := FNoDisplayToggle.Checked;
  FConfig.RememberFocus := FRememberFocusToggle.Checked;

  if FGpuModeCombo.ItemIndex <= 0 then
  begin
    FConfig.GpuMode := 'ACTIVE';
    FConfig.GpuIndex := 0;
  end
  else
  begin
    FConfig.GpuIndex := FGpuModeCombo.ItemIndex - 1;
    FConfig.GpuMode := IntToStr(FConfig.GpuIndex);
  end;

  SensorVal := Trim(FCpuSensorCombo.Text);
  if SameText(SensorVal, 'Auto') then
    SensorVal := '';
  FConfig.CpuSensor := SensorVal;

  FConfig.BlacklistCustomized := True;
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

function TMangoHudNextUiHelper.IsDiscoveryPending(const ACatalogId: string): Boolean;
begin
  Result := Assigned(FDiscoveryState) and FDiscoveryState.IsPending(ACatalogId);
end;

procedure TMangoHudNextUiHelper.MarkCatalogChipUsed(const ACatalogId: string);
begin
  if (not Assigned(FDiscoveryState)) or (not FDiscoveryState.IsPending(ACatalogId)) then Exit;
  FDiscoveryState.MarkSeen(ACatalogId);
  SaveDiscoveryState(FDiscoveryState);
  // Re-apply tail so palette flags/groups reflect the seen transition.
  ApplyDiscoveredItemsToCatalog(FDiscoveryState.Items, FDiscoveryState.PendingIds);
  SchedulePaletteRebuild;
end;

function TMangoHudNextUiHelper.BuildPaletteCategoryOrder: TStringList;
const
  PREFERRED: array[0..6] of string = (
    'Performance', 'GPU', 'CPU & RAM', 'Engine & Display',
    'System & Extras', 'Widgets & Layout', 'Uncategorized');
var
  i, p: Integer;
  Cat: string;
begin
  Result := TStringList.Create;
  // Canonical order first (only groups actually present in the catalog),
  // then any unknown categories in first-appearance order.
  for p := 0 to High(PREFERRED) do
    for i := 0 to GetChipCatalogCount - 1 do
      if SameText(GetChipCatalogItem(i).Category, PREFERRED[p]) then
      begin
        Result.Add(PREFERRED[p]);
        Break;
      end;
  for i := 0 to GetChipCatalogCount - 1 do
  begin
    Cat := GetChipCatalogItem(i).Category;
    if Result.IndexOf(Cat) < 0 then
      Result.Add(Cat);
  end;
end;

function TMangoHudNextUiHelper.CreateDiscoveryPopup: TForm;
var
  Lbl: TLabel;
  ListBox: TListBox;
  BtnPanel: TPanel;
  ViewBtn, CloseBtn: TBitBtn;
  i: Integer;
  M: TMhDiscoveredMetric;
  O: TMhDiscoveredOption;
  HasMetrics, HasOptions: Boolean;
begin
  HasMetrics := Assigned(FDiscoveryState) and FDiscoveryState.HasUnannouncedPending;
  HasOptions := Assigned(FDiscoveryState) and FDiscoveryState.HasUnannouncedPendingOptions;

  Result := TForm.Create(FOwnerForm);
  Result.Caption := 'New in mangohud-next';
  Result.Width := 460;
  Result.Height := 340;
  Result.Position := poScreenCenter;
  Result.BorderStyle := bsDialog;

  Lbl := TLabel.Create(Result);
  Lbl.Parent := Result;
  Lbl.Align := alTop;
  Lbl.Height := 44;
  Lbl.Layout := tlBottom;
  if HasMetrics and HasOptions then
    Lbl.Caption := '  The installed mangohud-next server adds these new metrics and options:'
  else if HasOptions then
    Lbl.Caption := '  The installed mangohud-next server adds these new options:'
  else
    Lbl.Caption := '  The installed mangohud-next server adds these new metrics:';

  ListBox := TListBox.Create(Result);
  ListBox.Name := 'DiscoveryList';
  ListBox.Parent := Result;
  ListBox.Align := alClient;
  if Assigned(FDiscoveryState) then
  begin
    for i := 0 to High(FDiscoveryState.Items) do
    begin
      M := FDiscoveryState.Items[i];
      if FDiscoveryState.IsPending(M.Id) and (not FDiscoveryState.IsAnnounced(M.Id)) then
        ListBox.Items.Add('✦ ' + M.Title + '  (' + M.Category + ')');
    end;
    for i := 0 to High(FDiscoveryState.OptionItems) do
    begin
      O := FDiscoveryState.OptionItems[i];
      if FDiscoveryState.IsOptionPending(O.Id) and (not FDiscoveryState.IsOptionAnnounced(O.Id)) then
        ListBox.Items.Add('⚙ ' + O.Title + '  (Option: ' + O.Key + ')');
    end;
  end;

  BtnPanel := TPanel.Create(Result);
  BtnPanel.Parent := Result;
  BtnPanel.Align := alBottom;
  BtnPanel.Height := 48;
  BtnPanel.BevelOuter := bvNone;

  CloseBtn := TBitBtn.Create(BtnPanel);
  CloseBtn.Parent := BtnPanel;
  CloseBtn.Caption := 'Close';
  CloseBtn.ModalResult := mrCancel;
  CloseBtn.SetBounds(Result.Width - 236, 8, 96, 32);

  ViewBtn := TBitBtn.Create(BtnPanel);
  ViewBtn.Parent := BtnPanel;
  if HasOptions and (not HasMetrics) then
    ViewBtn.Caption := 'Show in Options'
  else
    ViewBtn.Caption := 'Show in palette';
  ViewBtn.ModalResult := mrOk;
  ViewBtn.SetBounds(Result.Width - 132, 8, 116, 32);
end;

procedure TMangoHudNextUiHelper.MaybeShowDiscoveryPopup;
var
  Popup: TForm;
  Res: TModalResult;
  ShownIds, ShownOptIds: TStringList;
  i: Integer;
  M: TMhDiscoveredMetric;
  O: TMhDiscoveredOption;
  HasMetrics, HasOptions: Boolean;
begin
  if FDiscoveryPopupShown then Exit;
  if not Assigned(FDiscoveryState) then Exit;
  HasMetrics := FDiscoveryState.HasUnannouncedPending;
  HasOptions := FDiscoveryState.HasUnannouncedPendingOptions;
  if (not HasMetrics) and (not HasOptions) then Exit;
  if GetEnvironmentVariable('GOVERLAY_TEST') = '1' then Exit;
  if not Assigned(FOwnerForm) then Exit;
  if not FOwnerForm.Visible then Exit; // LoadConfig at startup: defer to tab enter
  FDiscoveryPopupShown := True;
  ShownIds := TStringList.Create;
  ShownOptIds := TStringList.Create;
  try
    for i := 0 to High(FDiscoveryState.Items) do
    begin
      M := FDiscoveryState.Items[i];
      if FDiscoveryState.IsPending(M.Id) and (not FDiscoveryState.IsAnnounced(M.Id)) then
        ShownIds.Add(M.Id);
    end;
    for i := 0 to High(FDiscoveryState.OptionItems) do
    begin
      O := FDiscoveryState.OptionItems[i];
      if FDiscoveryState.IsOptionPending(O.Id) and (not FDiscoveryState.IsOptionAnnounced(O.Id)) then
        ShownOptIds.Add(O.Id);
    end;
    Popup := CreateDiscoveryPopup;
    try
      Res := Popup.ShowModal;
    finally
      Popup.Free;
    end;
    for i := 0 to ShownIds.Count - 1 do
      FDiscoveryState.MarkAnnounced(ShownIds[i]);
    for i := 0 to ShownOptIds.Count - 1 do
      FDiscoveryState.MarkOptionAnnounced(ShownOptIds[i]);
    SaveDiscoveryState(FDiscoveryState);
  finally
    ShownIds.Free;
    ShownOptIds.Free;
  end;
  if Res = mrOk then
  begin
    if HasOptions and (not HasMetrics) then
    begin
      if Assigned(FPageControl) and Assigned(FSettingsTab) then
        FPageControl.ActivePage := FSettingsTab;
      if Assigned(FSettingsScroll) then
        ReflowSettingsTab(FSettingsScroll.ClientWidth);
    end
    else
    begin
      if Assigned(FPalettePanel) then
      begin
        FPalettePanel.Visible := True;
        FConfig.DesignerPaletteVisible := True;
        UpdatePanelArrows;
      end;
      SchedulePaletteRebuild;
    end;
  end;
end;

function TMangoHudNextUiHelper.PaletteCategoryHeaderCount(const ACategory: string): Integer;
var
  i: Integer;
begin
  Result := 0;
  for i := 0 to High(FPaletteEntries) do
    if FPaletteEntries[i].IsHeader and SameText(FPaletteEntries[i].Cat, ACategory) then
      Inc(Result);
end;

function TMangoHudNextUiHelper.PaletteCategoryOrder: TStringList;
begin
  Result := BuildPaletteCategoryOrder;
end;

function TMangoHudNextUiHelper.StatusLiveText: string;
begin
  Result := '';
  if Assigned(FStatusLiveLbl) then
    Result := FStatusLiveLbl.Caption;
end;

function TMangoHudNextUiHelper.StatusCountsText: string;
begin
  Result := '';
  if Assigned(FStatusCountsLbl) then
    Result := FStatusCountsLbl.Caption;
end;

function TMangoHudNextUiHelper.StatusBreadcrumbVisibleCount: Integer;
var
  i: Integer;
begin
  Result := 0;
  for i := 0 to 3 do
    if Assigned(FStatusSegLbls[i]) and FStatusSegLbls[i].Visible then
      Inc(Result);
end;

function TMangoHudNextUiHelper.PaletteDotColorForCatalogId(const ACatalogId: string): TColor;
var
  Item: TMhChipCatalogItem;
  i: Integer;
begin
  Result := RGBToColor(148, 163, 184);
  for i := 0 to GetChipCatalogCount - 1 do
  begin
    Item := GetChipCatalogItem(i);
    if SameText(Item.Id, ACatalogId) then
      Exit(PaletteDotColorOf(Item, Result));
  end;
end;

procedure TMangoHudNextUiHelper.RebuildDiscoveredOptionsCard;
var
  i, j, Total: Integer;
  Keys, Titles, Ids, Defaults, Descs: TStringList;
  K, IdStr, DefVal, DescStr, TitleStr: string;
  Lbl: TLabel;
  Ed: TEdit;
  Tok: TMhDesignerTokens;
  IsLight: Boolean;
  Found: Boolean;
begin
  if not Assigned(FSetDiscOptCard) then Exit;
  for i := 0 to High(FDiscOptRows) do
  begin
    FreeAndNil(FDiscOptRows[i].Lbl);
    FreeAndNil(FDiscOptRows[i].Edit);
  end;
  SetLength(FDiscOptRows, 0);

  Keys := TStringList.Create;
  Titles := TStringList.Create;
  Ids := TStringList.Create;
  Defaults := TStringList.Create;
  Descs := TStringList.Create;
  try
    if Assigned(FDiscoveryState) then
      for i := 0 to High(FDiscoveryState.OptionItems) do
      begin
        K := Trim(FDiscoveryState.OptionItems[i].Key);
        if (K = '') or (Keys.IndexOf(K) >= 0) then Continue;
        Keys.Add(K);
        Titles.Add(FDiscoveryState.OptionItems[i].Title);
        Ids.Add(FDiscoveryState.OptionItems[i].Id);
        Defaults.Add(FDiscoveryState.OptionItems[i].DefaultVal);
        Descs.Add(FDiscoveryState.OptionItems[i].Description);
      end;

    if Assigned(FConfig) and Assigned(FConfig.ExtraOptions) then
      for i := 0 to FConfig.ExtraOptions.Count - 1 do
      begin
        K := Trim(FConfig.ExtraOptions.Names[i]);
        if K = '' then Continue;
        Found := Keys.IndexOf(K) >= 0;
        if not Found then
        begin
          Keys.Add(K);
          Titles.Add(HumanizeMetricToken(K));
          Ids.Add('opt:' + LowerCase(K));
          Defaults.Add('');
          Descs.Add('Configured option (' + K + ')');
        end;
      end;

    Total := Keys.Count;
    if Total = 0 then
    begin
      FSetDiscOptCard.Visible := False;
      if Assigned(FSetDiscOptMarkSeenBtn) then
        FSetDiscOptMarkSeenBtn.Visible := False;
      Exit;
    end;

    IsLight := CurrentTheme = tmLight;
    Tok := DesignerTokens(IsLight);
    SetLength(FDiscOptRows, Total);
    FUpdating := True;
    try
      for i := 0 to Total - 1 do
      begin
        K := Keys[i];
        IdStr := Ids[i];
        TitleStr := Titles[i];
        DefVal := Defaults[i];
        DescStr := Descs[i];

        Lbl := TLabel.Create(FSetDiscOptCard);
        Lbl.Parent := FSetDiscOptCard;
        Lbl.ShowAccelChar := False;
        Lbl.Transparent := True;
        if Assigned(FDiscoveryState) and FDiscoveryState.IsOptionPending(IdStr) then
        begin
          Lbl.Caption := '✦ ' + TitleStr + ' (' + K + ')';
          Lbl.Font.Color := Tok.Accent;
        end
        else
        begin
          Lbl.Caption := TitleStr + ' (' + K + ')';
          Lbl.Font.Color := Tok.Text;
        end;
        Lbl.Hint := DescStr;
        Lbl.ShowHint := True;

        Ed := TEdit.Create(FSetDiscOptCard);
        Ed.Parent := FSetDiscOptCard;
        Ed.Tag := i;
        Ed.Text := '';
        if Assigned(FConfig) and Assigned(FConfig.ExtraOptions) then
          Ed.Text := FConfig.ExtraOptions.Values[K];
        if DefVal <> '' then
          Ed.TextHint := 'default: ' + DefVal
        else
          Ed.TextHint := 'default (unset)';
        Ed.Hint := DescStr;
        Ed.ShowHint := True;
        Ed.OnChange := @DiscOptEditChanged;
        if IsLight then
        begin
          Ed.Color := RGBToColor(255, 255, 255);
          Ed.Font.Color := RGBToColor(30, 34, 45);
        end
        else
        begin
          Ed.Color := RGBToColor(22, 25, 34);
          Ed.Font.Color := RGBToColor(230, 237, 243);
        end;

        FDiscOptRows[i].Key := K;
        FDiscOptRows[i].Id := IdStr;
        FDiscOptRows[i].Lbl := Lbl;
        FDiscOptRows[i].Edit := Ed;
      end;
    finally
      FUpdating := False;
    end;

    if Assigned(FSetDiscOptMarkSeenBtn) then
      FSetDiscOptMarkSeenBtn.Visible :=
        Assigned(FDiscoveryState) and (FDiscoveryState.PendingOptionCount > 0);
    FSetDiscOptCard.Visible := True;
  finally
    Keys.Free;
    Titles.Free;
    Ids.Free;
    Defaults.Free;
    Descs.Free;
  end;
  j := 0;
  if j <> 0 then ;
end;

procedure TMangoHudNextUiHelper.DiscOptEditChanged(Sender: TObject);
var
  Ed: TEdit;
  Idx: Integer;
  Val, K, IdStr: string;
  IsLight: Boolean;
  Tok: TMhDesignerTokens;
begin
  if FUpdating then Exit;
  if not (Sender is TEdit) then Exit;
  Ed := TEdit(Sender);
  Idx := Ed.Tag;
  if (Idx < 0) or (Idx > High(FDiscOptRows)) then Exit;
  K := FDiscOptRows[Idx].Key;
  IdStr := FDiscOptRows[Idx].Id;
  Val := Trim(Ed.Text);
  if Assigned(FConfig) and Assigned(FConfig.ExtraOptions) then
  begin
    if Val = '' then
    begin
      Idx := FConfig.ExtraOptions.IndexOfName(K);
      if Idx >= 0 then FConfig.ExtraOptions.Delete(Idx);
    end
    else
      FConfig.ExtraOptions.Values[K] := Val;
  end;
  Idx := Ed.Tag;
  if Assigned(FDiscoveryState) and FDiscoveryState.IsOptionPending(IdStr) then
  begin
    FDiscoveryState.MarkOptionSeen(IdStr);
    SaveDiscoveryState(FDiscoveryState);
    if Assigned(FDiscOptRows[Idx].Lbl) then
    begin
      IsLight := CurrentTheme = tmLight;
      Tok := DesignerTokens(IsLight);
      FDiscOptRows[Idx].Lbl.Caption := StringReplace(
        FDiscOptRows[Idx].Lbl.Caption, '✦ ', '', []);
      FDiscOptRows[Idx].Lbl.Font.Color := Tok.Text;
    end;
    if Assigned(FSetDiscOptMarkSeenBtn) then
      FSetDiscOptMarkSeenBtn.Visible := FDiscoveryState.PendingOptionCount > 0;
  end;
  ScheduleAutosave;
end;

procedure TMangoHudNextUiHelper.DiscOptMarkAllSeenClick(Sender: TObject);
var
  i: Integer;
begin
  if not Assigned(FDiscoveryState) then Exit;
  for i := FDiscoveryState.PendingOptionIds.Count - 1 downto 0 do
    FDiscoveryState.MarkOptionSeen(FDiscoveryState.PendingOptionIds[i]);
  SaveDiscoveryState(FDiscoveryState);
  RebuildDiscoveredOptionsCard;
  if Assigned(FSettingsScroll) then
    ReflowSettingsTab(FSettingsScroll.ClientWidth);
end;

type
  TMhDiscoveredItemsDialog = class(TForm)
  private
    FOwnerHelper: TMangoHudNextUiHelper;
    FItems: TMhInventoryArray;
    FSummaryLbl: TLabel;
    FFilterCombo: TComboBox;
    FSearchEdit: TEdit;
    FRescanBtn: TBitBtn;
    FListView: TListView;
    FCloseBtn: TBitBtn;
    procedure FilterChanged(Sender: TObject);
    procedure RescanClicked(Sender: TObject);
    procedure FormResizeHandler(Sender: TObject);
    procedure RefreshData(ARunScan: Boolean);
    procedure PopulateList;
  public
    constructor CreateDialog(AOwner: TComponent; AHelper: TMangoHudNextUiHelper);
  end;

constructor TMhDiscoveredItemsDialog.CreateDialog(AOwner: TComponent;
  AHelper: TMangoHudNextUiHelper);
var
  TopPanel, BotPanel: TPanel;
  Col: TListColumn;
  IsLight: Boolean;
  Tok: TMhDesignerTokens;
begin
  inherited CreateNew(AOwner, 0);
  FOwnerHelper := AHelper;
  IsLight := CurrentTheme = tmLight;
  Tok := DesignerTokens(IsLight);

  Caption := 'Discovered Items — MangoHud Next';
  Width := 740;
  Height := 520;
  Constraints.MinWidth := 620;
  Constraints.MinHeight := 360;
  Position := poScreenCenter;
  Color := Tok.Bg;
  OnResize := @FormResizeHandler;

  TopPanel := TPanel.Create(Self);
  TopPanel.Parent := Self;
  TopPanel.Align := alTop;
  TopPanel.Height := 82;
  TopPanel.BevelOuter := bvNone;
  TopPanel.Color := Tok.Panel;

  FSummaryLbl := TLabel.Create(TopPanel);
  FSummaryLbl.Parent := TopPanel;
  FSummaryLbl.SetBounds(16, 12, 700, 20);
  FSummaryLbl.Font.Style := [fsBold];
  FSummaryLbl.Font.Color := Tok.Text;
  FSummaryLbl.ShowAccelChar := False;
  FSummaryLbl.Transparent := True;

  FFilterCombo := TComboBox.Create(TopPanel);
  FFilterCombo.Parent := TopPanel;
  FFilterCombo.Style := csDropDownList;
  FFilterCombo.Items.Add('All');
  FFilterCombo.Items.Add('Not Implemented');
  FFilterCombo.Items.Add('Implemented');
  FFilterCombo.Items.Add('Chips Only');
  FFilterCombo.Items.Add('Options Only');
  FFilterCombo.ItemIndex := 0;
  FFilterCombo.SetBounds(16, 42, 160, 28);
  FFilterCombo.OnChange := @FilterChanged;

  FSearchEdit := TEdit.Create(TopPanel);
  FSearchEdit.Parent := TopPanel;
  FSearchEdit.TextHint := 'Filter by name, key, or category...';
  FSearchEdit.SetBounds(186, 42, 420, 28);
  FSearchEdit.OnChange := @FilterChanged;
  if IsLight then
  begin
    FSearchEdit.Color := RGBToColor(255, 255, 255);
    FSearchEdit.Font.Color := RGBToColor(30, 34, 45);
  end
  else
  begin
    FSearchEdit.Color := RGBToColor(22, 25, 34);
    FSearchEdit.Font.Color := RGBToColor(230, 237, 243);
  end;

  FRescanBtn := TBitBtn.Create(TopPanel);
  FRescanBtn.Parent := TopPanel;
  FRescanBtn.Caption := 'Rescan';
  FRescanBtn.Cursor := crHandPoint;
  FRescanBtn.SetBounds(618, 41, 106, 30);
  FRescanBtn.OnClick := @RescanClicked;

  FListView := TListView.Create(Self);
  FListView.Parent := Self;
  FListView.Align := alClient;
  FListView.ViewStyle := vsReport;
  FListView.RowSelect := True;
  FListView.ReadOnly := True;
  FListView.GridLines := True;
  FListView.BorderSpacing.Around := 12;
  if IsLight then
  begin
    FListView.Color := RGBToColor(255, 255, 255);
    FListView.Font.Color := RGBToColor(30, 34, 45);
  end
  else
  begin
    FListView.Color := RGBToColor(22, 25, 34);
    FListView.Font.Color := RGBToColor(230, 237, 243);
  end;

  Col := FListView.Columns.Add;
  Col.Caption := 'Status';
  Col.Width := 135;
  Col := FListView.Columns.Add;
  Col.Caption := 'Type';
  Col.Width := 72;
  Col := FListView.Columns.Add;
  Col.Caption := 'Name';
  Col.Width := 175;
  Col := FListView.Columns.Add;
  Col.Caption := 'Key';
  Col.Width := 185;
  Col := FListView.Columns.Add;
  Col.Caption := 'Category / Info';
  Col.Width := 155;

  BotPanel := TPanel.Create(Self);
  BotPanel.Parent := Self;
  BotPanel.Align := alBottom;
  BotPanel.Height := 50;
  BotPanel.BevelOuter := bvNone;
  BotPanel.Color := Tok.Panel;

  FCloseBtn := TBitBtn.Create(BotPanel);
  FCloseBtn.Parent := BotPanel;
  FCloseBtn.Caption := 'Close';
  FCloseBtn.ModalResult := mrClose;
  FCloseBtn.Cursor := crHandPoint;
  FCloseBtn.SetBounds(Width - 116, 10, 100, 30);

  FormResizeHandler(Self);
  RefreshData(True);
end;

procedure TMhDiscoveredItemsDialog.FormResizeHandler(Sender: TObject);
begin
  if Assigned(FRescanBtn) then
    FRescanBtn.Left := ClientWidth - 16 - FRescanBtn.Width;
  if Assigned(FSearchEdit) and Assigned(FRescanBtn) then
    FSearchEdit.Width := Max(120, FRescanBtn.Left - FSearchEdit.Left - 12);
  if Assigned(FSummaryLbl) then
    FSummaryLbl.Width := Max(200, ClientWidth - 32);
  if Assigned(FCloseBtn) then
    FCloseBtn.Left := ClientWidth - 16 - FCloseBtn.Width;
end;

procedure TMhDiscoveredItemsDialog.FilterChanged(Sender: TObject);
begin
  PopulateList;
end;

procedure TMhDiscoveredItemsDialog.RescanClicked(Sender: TObject);
begin
  RefreshData(True);
end;

procedure TMhDiscoveredItemsDialog.RefreshData(ARunScan: Boolean);
var
  BinPath: string;
begin
  BinPath := ResolveMangoHudNextServerBinary;
  if ARunScan and Assigned(FOwnerHelper) and Assigned(FOwnerHelper.FDiscoveryState) then
  begin
    if not RunGetMetricsDiscovery(FOwnerHelper.FDiscoveryState) then
    begin
      if BinPath <> '' then
        RunDiscoveryScan(FOwnerHelper.FDiscoveryState, BinPath);
    end;
    if not RunGetOptionsDiscovery(FOwnerHelper.FDiscoveryState) then
    begin
      if BinPath <> '' then
        RunOptionDiscoveryScan(FOwnerHelper.FDiscoveryState, BinPath);
    end;
    ApplyDiscoveredItemsToCatalog(
      FOwnerHelper.FDiscoveryState.Items,
      FOwnerHelper.FDiscoveryState.PendingIds);
    FOwnerHelper.RebuildDiscoveredOptionsCard;
    if Assigned(FOwnerHelper.FSettingsScroll) then
      FOwnerHelper.ReflowSettingsTab(FOwnerHelper.FSettingsScroll.ClientWidth);
    FOwnerHelper.SchedulePaletteRebuild;
  end;
  FItems := CollectMangoHudNextInventory(BinPath);
  PopulateList;
end;

procedure TMhDiscoveredItemsDialog.PopulateList;
var
  i, FilterIdx: Integer;
  Q, CatInfo: string;
  ChipsTotal, ChipsImpl, ChipsNew: Integer;
  OptsTotal, OptsImpl, OptsNew: Integer;
  LI: TListItem;
begin
  ChipsTotal := 0; ChipsImpl := 0; ChipsNew := 0;
  OptsTotal := 0;  OptsImpl := 0;  OptsNew := 0;
  for i := 0 to High(FItems) do
  begin
    if FItems[i].Kind = 'chip' then
    begin
      Inc(ChipsTotal);
      if FItems[i].Implemented then Inc(ChipsImpl) else Inc(ChipsNew);
    end
    else
    begin
      Inc(OptsTotal);
      if FItems[i].Implemented then Inc(OptsImpl) else Inc(OptsNew);
    end;
  end;
  if Assigned(FSummaryLbl) then
    FSummaryLbl.Caption := Format(
      'Chips: %d (%d implemented, %d not implemented)   •   Options: %d (%d implemented, %d not implemented)',
      [ChipsTotal, ChipsImpl, ChipsNew, OptsTotal, OptsImpl, OptsNew]);

  if not Assigned(FListView) then Exit;
  FilterIdx := 0;
  if Assigned(FFilterCombo) then FilterIdx := FFilterCombo.ItemIndex;
  Q := '';
  if Assigned(FSearchEdit) then Q := LowerCase(Trim(FSearchEdit.Text));

  FListView.Items.BeginUpdate;
  try
    FListView.Items.Clear;
    for i := 0 to High(FItems) do
    begin
      case FilterIdx of
        1: if FItems[i].Implemented then Continue;
        2: if not FItems[i].Implemented then Continue;
        3: if FItems[i].Kind <> 'chip' then Continue;
        4: if FItems[i].Kind <> 'option' then Continue;
      end;
      if (Q <> '') and
         (Pos(Q, LowerCase(FItems[i].Title)) = 0) and
         (Pos(Q, LowerCase(FItems[i].Key)) = 0) and
         (Pos(Q, LowerCase(FItems[i].Category)) = 0) and
         (Pos(Q, LowerCase(FItems[i].Detail)) = 0) then
        Continue;

      LI := FListView.Items.Add;
      if FItems[i].Implemented then
        LI.Caption := '✓ Implemented'
      else
        LI.Caption := '✦ Not implemented';
      if FItems[i].Kind = 'chip' then
        LI.SubItems.Add('Chip')
      else
        LI.SubItems.Add('Option');
      LI.SubItems.Add(FItems[i].Title);
      LI.SubItems.Add(FItems[i].Key);
      CatInfo := FItems[i].Category;
      if Trim(FItems[i].Detail) <> '' then
        CatInfo := CatInfo + ' — ' + FItems[i].Detail;
      LI.SubItems.Add(CatInfo);
    end;
  finally
    FListView.Items.EndUpdate;
  end;
end;

procedure TMangoHudNextUiHelper.DiscoveredItemsBtnClick(Sender: TObject);
begin
  ShowDiscoveredItemsDialog;
end;

procedure TMangoHudNextUiHelper.ShowDiscoveredItemsDialog;
var
  Dlg: TMhDiscoveredItemsDialog;
begin
  Dlg := TMhDiscoveredItemsDialog.CreateDialog(FOwnerForm, Self);
  try
    Dlg.ShowModal;
  finally
    Dlg.Free;
  end;
end;

procedure TMangoHudNextUiHelper.DiscoveryScanDone(Sender: TObject);
var
  PrevJson: string;
begin
  FDiscoveryThread := nil; // worker frees itself (FreeOnTerminate)
  LoadDiscoveryState(FDiscoveryState);
  ApplyDiscoveredItemsToCatalog(FDiscoveryState.Items, FDiscoveryState.PendingIds);
  if Assigned(FConfig) and SameText(Trim(FConfig.ActiveTheme), STOCK_FULL_THEME_ID) then
  begin
    PrevJson := FConfig.DesignerDoc.SaveToJson;
    BuildFullDesignerDoc(FConfig.DesignerDoc, GetDetectedCpuCoreCount);
    if FConfig.DesignerDoc.SaveToJson <> PrevJson then
    begin
      FConfig.UseDesignerLayout := True;
      RecalculateAnchoredWindows(FConfig.DesignerDoc, FCanvasCtrl.RefWidth, FCanvasCtrl.RefHeight);
      FUndoStack.Push(FConfig.DesignerDoc);
      FCanvasCtrl.SetDocument(FConfig.DesignerDoc);
      UpdateUndoRedoButtons;
      SyncInspectorFromSelection;
      ScheduleAutosave;
    end;
  end;
  RebuildDiscoveredOptionsCard;
  if Assigned(FSettingsScroll) then
    ReflowSettingsTab(FSettingsScroll.ClientWidth);
  SchedulePaletteRebuild;
  MaybeShowDiscoveryPopup;
end;

procedure TMangoHudNextUiHelper.UpdateUndoRedoButtons;
begin
  FUndoBtn.Enabled := FUndoStack.CanUndo;
  FRedoBtn.Enabled := FUndoStack.CanRedo;
end;

procedure TMangoHudNextUiHelper.UpdateYamlEditorState;
var
  IsLight: Boolean;
  Tok: TMhDesignerTokens;
begin
  IsLight := CurrentTheme = tmLight;
  Tok := DesignerTokens(IsLight);
  if Assigned(FYamlStatusLabel) then
  begin
    if FConfig.CustomYaml then
    begin
      FYamlStatusLabel.Caption := 'Manual YAML active — editing Settings will switch back to auto-compiled YAML';
      FYamlStatusLabel.Font.Color := IfThen(IsLight, RGBToColor(154, 103, 0), RGBToColor(240, 180, 64));
    end
    else
    begin
      FYamlStatusLabel.Caption := 'Auto-compiled from Settings & active theme';
      FYamlStatusLabel.Font.Color := Tok.Muted;
    end;
  end;
  RefreshYamlPreview;
end;

procedure TMangoHudNextUiHelper.ScheduleAutosave;
begin
  FHasPendingSave := True;
  ShowSaveState('Salvando…', False);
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
    ShowSaveState('● salvo ' + FormatDateTime('hh:nn', Now), True);
  end;
end;

procedure TMangoHudNextUiHelper.FlushPendingAutosave;
begin
  if FAutosaveTimer.Enabled or FHasPendingSave then
  begin
    FAutosaveTimer.Enabled := False;
    FHasPendingSave := False;
    SaveConfig;
    ShowSaveState('● salvo ' + FormatDateTime('hh:nn', Now), True);
  end;
end;

procedure TMangoHudNextUiHelper.CommitDesignerMutation;
begin
  if (Trim(FConfig.ActiveTheme) <> '') and
     ((not FConfig.ActiveThemeIsEditable) or SameText(Trim(FConfig.ActiveTheme), STOCK_FULL_THEME_ID)) then
    FConfig.ActiveTheme := '';
  FConfig.UseDesignerLayout := True;
  FUndoStack.Push(FConfig.DesignerDoc);
  FCoalesceCtrl := nil;
  UpdateUndoRedoButtons;
  UpdateYamlBanner;
  FCanvasCtrl.Invalidate;
  SyncInspectorFromSelection;
  ScheduleAutosave;
  // Deferred: palette cards may be mid-click/drag dispatch.
  SchedulePaletteRebuild;
end;

procedure TMangoHudNextUiHelper.CommitDesignerMutationPushless;
begin
  // Same as CommitDesignerMutation minus the undo push: used while a field
  // edit session is in flight (see FlushUndoCoalesce).
  if (Trim(FConfig.ActiveTheme) <> '') and
     ((not FConfig.ActiveThemeIsEditable) or SameText(Trim(FConfig.ActiveTheme), STOCK_FULL_THEME_ID)) then
    FConfig.ActiveTheme := '';
  FConfig.UseDesignerLayout := True;
  UpdateYamlBanner;
  FCanvasCtrl.Invalidate;
  SyncInspectorFromSelection;
  ScheduleAutosave;
end;

procedure TMangoHudNextUiHelper.FlushUndoCoalesce;
begin
  if not Assigned(FCoalesceCtrl) then Exit;
  FUndoStack.Push(FConfig.DesignerDoc);
  FCoalesceCtrl := nil;
  UpdateUndoRedoButtons;
end;

procedure TMangoHudNextUiHelper.LoadConfig;
var
  StateFile, YamlFile, BinPath, FP: string;
  i: Integer;
begin
  StateFile := TConfigManager.GetMangoHudNextStatePath;
  YamlFile := TConfigManager.GetMangoHudNextYamlPath;
  FConfig.ThemeBuiltInDir := GetBuiltInThemesDir;
  FConfig.ThemeUserDir := TConfigManager.GetMangoHudNextUserThemesDir;
  FConfig.LoadFromFile(StateFile, YamlFile);
  FConfig.ValidateActiveTheme;
  FPaletteGridMode := FConfig.PaletteGridMode;
  UpdatePaletteModeUI;
  // Runtime-discovered metrics: load persisted state + catalog tail before
  // the palette rebuild so discovered chips are offered immediately. The
  // (rare) rescan itself runs on a worker thread below.
  LoadDiscoveryState(FDiscoveryState);
  if not FDiscoveryState.Loaded then
    SeedDiscoveryState(FDiscoveryState);
  if FDiscoveryState.SeenOptionIds.Count = 0 then
    SeedOptionDiscoveryState(FDiscoveryState);
  ApplyDiscoveredItemsToCatalog(FDiscoveryState.Items, FDiscoveryState.PendingIds);
  RebuildDiscoveredOptionsCard;
  if Assigned(FSettingsScroll) then
    ReflowSettingsTab(FSettingsScroll.ClientWidth);
  // Rebuild now only when Designer is showing (or in automated test mode);
  // otherwise defer until the user switches to Designer so opening Themes stays fast.
  if (Assigned(FDesignerTab) and FDesignerTab.Showing) or
     (GetEnvironmentVariable('GOVERLAY_TEST') = '1') then
  begin
    if Assigned(FPaletteSearchEdit) then
      RebuildPaletteList(FPaletteSearchEdit.Text)
    else
      RebuildPaletteList('');
  end
  else
    FPaletteLastW := -1;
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
    FPalettePanel.Visible := FConfig.DesignerPaletteVisible;
    FInspectorPanel.Visible := FConfig.DesignerInspectorVisible;
    if not FPalettePanel.Visible then FPalettePanel.Width := 0;
    if not FInspectorPanel.Visible then FInspectorPanel.Width := 0;
    UpdatePanelArrows;
    FWinAdvExpanded := False;
    FSecAdvExpanded := False;
    // Legacy global flag seeds the (now Chip-only) Advanced state once.
    FChipAdvExpanded := FConfig.DesignerAdvancedVisible;
    if FConfig.DesignerCanvasTextMode = 1 then
      FCanvasCtrl.SetCanvasTextMode(ctmValues)
    else
      FCanvasCtrl.SetCanvasTextMode(ctmLabels);
  finally
    FUpdating := False;
  end;
  ApplyAdvancedVisibility;

  SyncSettingsFromConfig;
  SyncInspectorFromSelection;
  UpdateUndoRedoButtons;
  UpdateYamlBanner;
  // Fingerprint-gated background rescan: a hash of the server binary is
  // cheap; the full anchored scan only runs (off-thread) when it changed.
  if (GetEnvironmentVariable('GOVERLAY_TEST') <> '1') and (not Assigned(FDiscoveryThread)) then
  begin
    BinPath := ResolveMangoHudNextServerBinary;
    if BinPath <> '' then
    begin
      FP := FingerprintFile(BinPath);
      if (not FDiscoveryState.Loaded) or
         (not SameText(FDiscoveryState.Fingerprint, FP)) or
         (not SameText(FDiscoveryState.OptionFingerprint, 'opt:bin:' + FP)) then
        FDiscoveryThread := TMhDiscoveryThread.Create(BinPath, @DiscoveryScanDone);
    end;
  end;
  MaybeShowDiscoveryPopup;
  RefreshThemeStrip;
  UpdatePresetCardStyles;
  UpdateRaplPowerBanner;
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
  Tok: TMhDesignerTokens;
  i: Integer;
  {$IFDEF LCLqt6}
  BtnStyle: WideString;
  {$ENDIF}
begin
  IsLight := CurrentTheme = tmLight;
  Tok := DesignerTokens(IsLight);
  BgCol := Tok.Bg;
  CardCol := Tok.Panel;
  TxtCol := Tok.Text;

  FDesignerBg.Color := BgCol;
  FToolbarPanel.Color := CardCol;
  FPalettePanel.Color := CardCol;
  FInspectorPanel.Color := CardCol;
  FCanvasPanel.Color := BgCol;
  FBreadcrumbLbl.Font.Color := TxtCol;
  FSettingsBg.Color := BgCol;
  FSetEngineCard.Color := CardCol;
  FSetHwCard.Color := CardCol;
  if Assigned(FSetDiscOptCard) then FSetDiscOptCard.Color := CardCol;
  FSetYamlCard.Color := CardCol;

  if IsLight then
  begin
    FYamlThemeBanner.Color := RGBToColor(219, 234, 254);
    FYamlThemeBannerLbl.Font.Color := RGBToColor(30, 58, 138);
  end
  else
  begin
    FYamlThemeBanner.Color := RGBToColor(38, 46, 72);
    FYamlThemeBannerLbl.Font.Color := RGBToColor(48, 190, 240);
  end;
  StyleRaplPowerBanner;

  FCanvasCtrl.SetTheme(IsLight);
  if Assigned(FCanvasResLbl) then
    FCanvasResLbl.Font.Color := Tok.Muted;
  if Assigned(FStatusPanel) then
  begin
    FStatusPanel.Color := CardCol;
    for i := 0 to 3 do
      FStatusSegLbls[i].Font.Color := Tok.Muted;
    FStatusLiveLbl.Font.Color := Tok.Muted;
  end;
  UpdateStatusFooter;
  if Assigned(FWinPropsGroup) then FWinPropsGroup.Color := CardCol;
  if Assigned(FSecGroup) then FSecGroup.Color := CardCol;
  if Assigned(FRowGroup) then FRowGroup.Color := CardCol;
  if Assigned(FChipGroup) then FChipGroup.Color := CardCol;
  ApplyInspectorLabelTheme(FInspectorInner, TxtCol, Tok.Accent);
  RebuildPaletteList(FPaletteSearchEdit.Text);
  StyleDesignerControls;
  if Assigned(FPresetsScrollBox) then
  begin
    FPresetsScrollBox.Color := BgCol;
    ApplyModernScrollBarStylesheet(FPresetsScrollBox);
  end;
  if Assigned(FPresetsWrapper) then
    FPresetsWrapper.Invalidate;
  RefreshThemeStrip;
  UpdatePresetCardStyles;
  if Assigned(FFpsHintLbl) then
    FFpsHintLbl.Font.Color := Tok.Muted;
  if Assigned(FSetScaleLbl) then
    FSetScaleLbl.Font.Color := Tok.Muted;
  if Assigned(FGlobalScaleValLbl) then
    FGlobalScaleValLbl.Font.Color := TxtCol;
  if Assigned(FYamlStatusLabel) then
  begin
    if FConfig.CustomYaml then
      FYamlStatusLabel.Font.Color := IfThen(IsLight, RGBToColor(154, 103, 0), RGBToColor(240, 180, 64))
    else
      FYamlStatusLabel.Font.Color := Tok.Muted;
  end;
  if Assigned(FBlacklistMemo) then
  begin
    if IsLight then
    begin
      FBlacklistMemo.Color := RGBToColor(255, 255, 255);
      FBlacklistMemo.Font.Color := RGBToColor(30, 34, 45);
    end
    else
    begin
      FBlacklistMemo.Color := RGBToColor(22, 25, 34);
      FBlacklistMemo.Font.Color := RGBToColor(230, 237, 243);
    end;
  end;
  if Assigned(FOpenYamlEditorBtn) then
  begin
    StyleBitBtnTheme(FOpenYamlEditorBtn, RGBToColor(255, 255, 255), Tok.Accent);
    {$IFDEF LCLqt6}
    BtnStyle :=
      'QPushButton { background-color: #2b82d9; color: #ffffff; border: 1px solid #3c94eb; border-radius: 6px; font-weight: 600; padding: 4px 12px; }' +
      'QPushButton:hover { background-color: #358fe8; }' +
      'QPushButton:pressed { background-color: #226eb8; }';
    QWidget_setStyleSheet(TQtWidget(FOpenYamlEditorBtn.Handle).Widget, @BtnStyle);
    {$ENDIF}
  end;
  if Assigned(FOpenYamlBtn) then StyleBitBtnTheme(FOpenYamlBtn, TxtCol, CardCol);
  if Assigned(FBlacklistResetBtn) then StyleBitBtnTheme(FBlacklistResetBtn, TxtCol, CardCol);
  if Assigned(FSetDiscOptHeaderLbl) then FSetDiscOptHeaderLbl.Font.Color := TxtCol;
  if Assigned(FSetDiscOptHintLbl) then FSetDiscOptHintLbl.Font.Color := Tok.Muted;
  if Assigned(FSetDiscOptMarkSeenBtn) then StyleBitBtnTheme(FSetDiscOptMarkSeenBtn, TxtCol, CardCol);
  for i := 0 to High(FDiscOptRows) do
  begin
    if Assigned(FDiscOptRows[i].Lbl) then
    begin
      if Assigned(FDiscoveryState) and FDiscoveryState.IsOptionPending(FDiscOptRows[i].Id) then
        FDiscOptRows[i].Lbl.Font.Color := Tok.Accent
      else
        FDiscOptRows[i].Lbl.Font.Color := TxtCol;
    end;
    if Assigned(FDiscOptRows[i].Edit) then
    begin
      if IsLight then
      begin
        FDiscOptRows[i].Edit.Color := RGBToColor(255, 255, 255);
        FDiscOptRows[i].Edit.Font.Color := RGBToColor(30, 34, 45);
      end
      else
      begin
        FDiscOptRows[i].Edit.Color := RGBToColor(22, 25, 34);
        FDiscOptRows[i].Edit.Font.Color := RGBToColor(230, 237, 243);
      end;
    end;
  end;
  if Assigned(FLiveToggleBtn) then StyleBitBtnTheme(FLiveToggleBtn, TxtCol, CardCol);
  if Assigned(FLiveShowBtn) then StyleBitBtnTheme(FLiveShowBtn, TxtCol, CardCol);
  if Assigned(FLiveHideBtn) then StyleBitBtnTheme(FLiveHideBtn, TxtCol, CardCol);
  if Assigned(FDiscoveredItemsBtn) then StyleBitBtnTheme(FDiscoveredItemsBtn, TxtCol, CardCol);
  if Assigned(FSetEngineCard) then FSetEngineCard.Invalidate;
  if Assigned(FSetHwCard) then FSetHwCard.Invalidate;
  if Assigned(FSetDiscOptCard) then FSetDiscOptCard.Invalidate;
  if Assigned(FSetYamlCard) then FSetYamlCard.Invalidate;
  if Assigned(FYamlEditorForm) then
    FYamlEditorForm.ApplyTheme;
  StyleActiveThemeButtons;
end;

procedure TMangoHudNextUiHelper.SettingsCardPaint(Sender: TObject);
const
  CORNER_R = 8;
var
  P: TPanel;
  Tok: TMhDesignerTokens;
  IsLight: Boolean;
begin
  if not (Sender is TPanel) then Exit;
  P := TPanel(Sender);
  IsLight := CurrentTheme = tmLight;
  Tok := DesignerTokens(IsLight);

  P.Canvas.Brush.Color := Tok.Bg;
  P.Canvas.Brush.Style := bsSolid;
  P.Canvas.Pen.Color := Tok.Bg;
  P.Canvas.Pen.Width := 1;
  P.Canvas.FillRect(P.ClientRect);

  {$IFDEF LCLqt6}
  if P.Canvas.Handle <> 0 then
    TQtDeviceContext(P.Canvas.Handle).setRenderHint(QPainterAntialiasing, True);
  {$ENDIF}

  P.Canvas.Brush.Color := Tok.Panel;
  P.Canvas.Brush.Style := bsSolid;
  P.Canvas.Pen.Color := Tok.Border;
  P.Canvas.Pen.Width := 1;
  P.Canvas.RoundRect(0, 0, P.Width - 1, P.Height - 1, CORNER_R * 2, CORNER_R * 2);

  if P = FSetEngineCard then
  begin
    P.Canvas.Pen.Color := Tok.Border;
    P.Canvas.MoveTo(20, 212);
    P.Canvas.LineTo(P.Width - 20, 212);
  end;
end;

procedure TMangoHudNextUiHelper.ReflowSettingsTab(AW: Integer);
var
  CardW, Pad, ColGap, ColW, LeftX, RightX, LblW, i, NextCardTop, RowY, OptLblW: Integer;
begin
  if Assigned(FSettingsScroll) then
  begin
    FSettingsScroll.DisableAutoSizing;
    {$IFDEF LCLqt6}
    if FSettingsScroll.HandleAllocated then
      QWidget_setUpdatesEnabled(TQtWidget(FSettingsScroll.Handle).Widget, False);
    {$ENDIF}
  end;
  try
  Pad := 20;
  CardW := Max(680, AW - Pad * 2);
  FSettingsBg.Width := Max(AW, CardW + Pad * 2);
  ColGap := 28;
  ColW := (CardW - 40 - ColGap) div 2;
  LeftX := 20;
  RightX := LeftX + ColW + ColGap;
  LblW := 104;

  // Card 1: Engine & Global Options
  FSetEngineCard.SetBounds(Pad, 14, CardW, 274);
  FSetOutLbl.SetBounds(LeftX, 54, LblW, 20);
  FOutputCombo.SetBounds(LeftX + LblW, 50, Max(140, ColW - LblW), 28);

  FSetFpsLbl.SetBounds(RightX, 54, LblW, 20);
  FFpsLimitSpin.SetBounds(RightX + LblW, 50, 100, 28);
  FFpsHintLbl.SetBounds(RightX + LblW + 108, 56, 96, 18);

  FSetFontLbl.SetBounds(LeftX, 96, LblW, 20);
  FFontCombo.SetBounds(LeftX + LblW, 92, Max(140, ColW - LblW), 28);

  FSetFontSizeLbl.SetBounds(RightX, 96, LblW, 20);
  FFontSizeSpin.SetBounds(RightX + LblW, 92, 100, 28);

  FSetGpuLbl.SetBounds(LeftX, 138, LblW, 20);
  FGpuModeCombo.SetBounds(LeftX + LblW, 134, Max(140, ColW - LblW), 28);

  FSetCpuSensorLbl.SetBounds(RightX, 138, LblW, 20);
  FCpuSensorCombo.SetBounds(RightX + LblW, 134, Max(140, ColW - LblW), 28);

  FNoDisplayToggle.SetBounds(LeftX, 176, 240, 24);
  FRememberFocusToggle.SetBounds(RightX, 176, 220, 24);

  FSetLiveLbl.SetBounds(LeftX, 232, 118, 20);
  FLiveToggleBtn.SetBounds(LeftX + 124, 227, 106, 30);
  FLiveShowBtn.SetBounds(LeftX + 238, 227, 76, 30);
  FLiveHideBtn.SetBounds(LeftX + 322, 227, 76, 30);
  if Assigned(FDiscoveredItemsBtn) then
    FDiscoveredItemsBtn.SetBounds(CardW - 20 - 156, 227, 156, 30);

  // Card 2: Blacklist
  FSetHwCard.SetBounds(Pad, FSetEngineCard.Top + FSetEngineCard.Height + 14, CardW, 224);
  FSetBlacklistLbl.SetBounds(LeftX, 54, Max(260, CardW - 240), 20);
  FBlacklistResetBtn.SetBounds(CardW - 20 - 172, 50, 172, 26);
  FBlacklistMemo.SetBounds(LeftX, 82, CardW - 40, 124);

  NextCardTop := FSetHwCard.Top + FSetHwCard.Height + 14;

  // Card 2b: Discovered Options (when visible)
  if Assigned(FSetDiscOptCard) and FSetDiscOptCard.Visible then
  begin
    FSetDiscOptCard.SetBounds(Pad, NextCardTop, CardW, 82 + Length(FDiscOptRows) * 38 + 14);
    FSetDiscOptHintLbl.SetBounds(LeftX, 46, Max(240, CardW - 220), 20);
    if Assigned(FSetDiscOptMarkSeenBtn) then
      FSetDiscOptMarkSeenBtn.SetBounds(CardW - 20 - 140, 14, 140, 26);
    OptLblW := Max(220, Min(340, CardW div 2 - 40));
    RowY := 82;
    for i := 0 to High(FDiscOptRows) do
    begin
      if Assigned(FDiscOptRows[i].Lbl) then
        FDiscOptRows[i].Lbl.SetBounds(LeftX, RowY + 5, OptLblW, 20);
      if Assigned(FDiscOptRows[i].Edit) then
        FDiscOptRows[i].Edit.SetBounds(LeftX + OptLblW + 12, RowY,
          Max(140, CardW - 40 - OptLblW - 12), 28);
      Inc(RowY, 38);
    end;
    NextCardTop := FSetDiscOptCard.Top + FSetDiscOptCard.Height + 14;
  end;

  // Card 3: Compact Advanced YAML launcher
  FSetYamlCard.SetBounds(Pad, NextCardTop, CardW, 84);
  FYamlStatusLabel.SetBounds(LeftX, 46, Max(240, CardW - 320), 20);
  FOpenYamlBtn.SetBounds(CardW - 20 - 104, 26, 104, 32);
  FOpenYamlEditorBtn.SetBounds(FOpenYamlBtn.Left - 172 - 10, 26, 172, 32);

  FSettingsBg.Height := FSetYamlCard.Top + FSetYamlCard.Height + 80;
  finally
    if Assigned(FSettingsScroll) then
    begin
      {$IFDEF LCLqt6}
      if FSettingsScroll.HandleAllocated then
        QWidget_setUpdatesEnabled(TQtWidget(FSettingsScroll.Handle).Widget, True);
      {$ENDIF}
      FSettingsScroll.EnableAutoSizing;
    end;
  end;
end;

procedure TMangoHudNextUiHelper.SettingsScrollResize(Sender: TObject);
begin
  if GSuppressLayoutReflow then Exit;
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
  if Assigned(FPresetsWrapper) and Assigned(FPresetTab) and
     (FPresetTab.Showing or
      ((not (Assigned(FDesignerTab) and FDesignerTab.Showing)) and
       (not (Assigned(FSettingsTab) and FSettingsTab.Showing)))) then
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
        MainForm.FMangoHudNextMissingBanner.SetBounds(16,
          IfThen(Assigned(FMuralToolbar), FMuralToolbar.Height + 12, 12),
          Max(200, FPresetTab.ClientWidth - 32), 72);
        MainForm.FMangoHudNextMissingBanner.BringToFront;
        TopPad := Max(MainForm.FMangoHudNextMissingBanner.Top +
          MainForm.FMangoHudNextMissingBanner.Height + 16, TopPad);
      end;
    end;

    LayoutMural(GridW, TopPad);
  end;

  if (Assigned(FDesignerTab) and FDesignerTab.Showing) or
     (GetEnvironmentVariable('GOVERLAY_TEST') = '1') then
  begin
    if AContentW < 1100 then
      FPaletteTargetW := 240
    else
      FPaletteTargetW := 280;
    // Inspector never shrinks below the grid floor; the canvas yields instead.
    FInspectorTargetW := INSP_PANEL_W;
    if not (Assigned(FPanelAnimTimer) and FPanelAnimTimer.Enabled) then
    begin
      if FPalettePanel.Visible then FPalettePanel.Width := FPaletteTargetW;
      if FInspectorPanel.Visible then FInspectorPanel.Width := FInspectorTargetW;
    end;
    if Assigned(FPaletteSearchEdit) and Assigned(FPaletteSearchRow) then
      FPaletteSearchEdit.Width := Max(60, FPaletteSearchRow.ClientWidth - 152);
    LayoutDesignerToolbar;
    LayoutPanelArrows;
    if Assigned(FPaletteSearchEdit) and Assigned(FPaletteScroll) and
       (not (Assigned(FPanelAnimTimer) and FPanelAnimTimer.Enabled)) and
       (FPaletteScroll.ClientWidth > 0) and
       (Max(180, FPaletteScroll.ClientWidth - 12) <> FPaletteLastW) then
      RebuildPaletteList(FPaletteSearchEdit.Text);
    FCanvasCtrl.Invalidate;
  end;

  if Assigned(FSettingsTab) and FSettingsTab.Showing then
    ReflowSettingsTab(FSettingsScroll.ClientWidth);
end;

procedure TMangoHudNextUiHelper.RefreshYamlPreview;
var
  YamlFile, YamlText: string;
  SL: TStringList;
begin
  if not Assigned(FYamlEditorForm) then Exit;
  YamlFile := TConfigManager.GetMangoHudNextYamlPath;
  YamlText := '';
  if FConfig.CustomYaml and FileExists(YamlFile) then
  begin
    SL := TStringList.Create;
    try
      SL.LoadFromFile(YamlFile);
      YamlText := SL.Text;
    finally
      SL.Free;
    end;
  end
  else
    YamlText := FConfig.GenerateYaml;
  FYamlEditorForm.SetContent(YamlText, YamlFile, FConfig.CustomYaml);
end;

procedure TMangoHudNextUiHelper.ReloadThemes;
begin
  FThemeRegistry.ScanDirectories(GetBuiltInThemesDir, TConfigManager.GetMangoHudNextUserThemesDir);
  RebuildMural;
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
  RefreshThemeStrip;
  UpdatePresetCardStyles;
  SyncInspectorFromSelection;
  ScheduleAutosave;
  SchedulePaletteRebuild;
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
  finally
    FUpdating := False;
  end;
  FCanvasCtrl.Invalidate;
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
    FConfig.ApplyColorTheme(mncStock);
  Theme := FThemeRegistry.FindById(AThemeId);
  if not Assigned(Theme) then Exit;

  FConfig.ActiveTheme := Theme.Id;
  if SameText(Trim(Theme.Id), STOCK_FULL_THEME_ID) then
  begin
    BuildFullDesignerDoc(FConfig.DesignerDoc, GetDetectedCpuCoreCount);
    FConfig.UseDesignerLayout := True;
    RecalculateAnchoredWindows(FConfig.DesignerDoc, FCanvasCtrl.RefWidth, FCanvasCtrl.RefHeight);
    FUndoStack.Push(FConfig.DesignerDoc);
    FCanvasCtrl.SetDocument(FConfig.DesignerDoc);
  end
  else if Theme.IsEditable and FConfig.DesignerDoc.LoadFromFile(Theme.LayoutPath) then
  begin
    FConfig.UseDesignerLayout := True;
    RecalculateAnchoredWindows(FConfig.DesignerDoc, FCanvasCtrl.RefWidth, FCanvasCtrl.RefHeight);
    FUndoStack.Push(FConfig.DesignerDoc);
    FCanvasCtrl.SetDocument(FConfig.DesignerDoc);
  end;
  UpdateUndoRedoButtons;
  UpdateYamlBanner;
  RefreshThemeStrip;
  UpdatePresetCardStyles;
  SyncInspectorFromSelection;
  ScheduleAutosave;
  SchedulePaletteRebuild;
end;

procedure TMangoHudNextUiHelper.ClearTheme;
begin
  // Clearing must rebuild the Designer document from the default (Stock)
  // preset and restore Stock's default MangoHud colors.
  SelectTheme(STOCK_THEME_ID);
end;

procedure TMangoHudNextUiHelper.OpenYamlEditor(AEnableCustomYaml: Boolean; AShowModal: Boolean);
begin
  if not Assigned(FYamlEditorForm) then
  begin
    FYamlEditorForm := TMangoHudNextYamlEditorForm.Create(FOwnerForm);
    FYamlEditorForm.OnApplyYaml := @ModalApplyYaml;
    FYamlEditorForm.OnResetYaml := @ModalResetYaml;
    FYamlEditorForm.OnOpenExternal := @OpenYamlBtnClick;
  end;
  if AEnableCustomYaml and (not FConfig.CustomYaml) then
    SetCustomYamlMode(True)
  else
    RefreshYamlPreview;
  FYamlEditorForm.ApplyTheme;
  if AShowModal and (GetEnvironmentVariable('GOVERLAY_TEST') <> '1') then
    FYamlEditorForm.ShowModal;
end;

procedure TMangoHudNextUiHelper.EditThemeInYaml(const AThemeId: string);
var
  YamlFile: string;
begin
  SelectTheme(AThemeId);
  FlushPendingAutosave;
  YamlFile := TConfigManager.GetMangoHudNextYamlPath;
  FConfig.WriteYamlFile(YamlFile, True);
  OpenYamlEditor(True, GetEnvironmentVariable('GOVERLAY_TEST') <> '1');
end;

procedure TMangoHudNextUiHelper.SetCustomYamlMode(AEnabled: Boolean);
begin
  FConfig.CustomYaml := AEnabled;
  UpdateYamlEditorState;
  RefreshThemeStrip;
  UpdatePresetCardStyles;
  SaveConfig;
  UpdateStatusLiveLabel;
end;

procedure TMangoHudNextUiHelper.InsertPaletteChip(const ACatalogId: string);
begin
  MarkCatalogChipUsed(ACatalogId);
  FCanvasCtrl.InsertChipFromCatalog(ACatalogId);
end;

function TMangoHudNextUiHelper.PaletteChipCount(const ACatalogId: string): Integer;
var
  Item: TMhChipCatalogItem;
  i: Integer;
begin
  Result := 0;
  for i := 0 to GetChipCatalogCount - 1 do
  begin
    Item := GetChipCatalogItem(i);
    if SameText(Item.Id, ACatalogId) then
    begin
      if i <= High(FPaletteCounts) then
        Result := FPaletteCounts[i];
      Exit;
    end;
  end;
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

procedure TMangoHudNextUiHelper.MasterToggleChanged(Sender: TObject);
begin
  if Assigned(FOnMasterToggleChange) then
    FOnMasterToggleChange(Sender);
end;

procedure TMangoHudNextUiHelper.SetMasterToggleChecked(AChecked: Boolean);
begin
  if Assigned(FMasterToggle) then
  begin
    FMasterToggle.Checked := AChecked;
    FMasterToggle.Invalidate;
  end;
end;

procedure TMangoHudNextUiHelper.SetContentEnabled(AEnabled: Boolean);
  procedure SetTree(ACtrl: TWinControl);
  var
    i: Integer;
    C: TControl;
  begin
    if not Assigned(ACtrl) then Exit;
    for i := 0 to ACtrl.ControlCount - 1 do
    begin
      C := ACtrl.Controls[i];
      if C = FMasterToggle then Continue;
      C.Enabled := AEnabled;
      if C is TWinControl then
        SetTree(TWinControl(C));
    end;
  end;
begin
  if Assigned(FMuralSearchEdit) then FMuralSearchEdit.Enabled := AEnabled;
  if Assigned(FMuralChips[0]) then FMuralChips[0].Enabled := AEnabled;
  if Assigned(FMuralChips[1]) then FMuralChips[1].Enabled := AEnabled;
  if Assigned(FMuralChips[2]) then FMuralChips[2].Enabled := AEnabled;
  if Assigned(FMuralChips[3]) then FMuralChips[3].Enabled := AEnabled;
  if Assigned(FPresetsScrollBox) then
    SetTree(FPresetsScrollBox);
  if Assigned(FDesignerTab) then
    SetTree(FDesignerTab);
  if Assigned(FSettingsTab) then
    SetTree(FSettingsTab);
  if Assigned(FMasterToggle) then
    FMasterToggle.Enabled := True;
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
  if SenderTag >= 5000 then
  begin
    MuralCardClick(Sender);
    Exit;
  end;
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
  for i := 0 to High(FMuralCards) do
    if Assigned(FMuralCards[i].Panel) and (FMuralCards[i].Panel.Tag = SenderTag) then
    begin
      NewHover := FMuralCards[i].Panel;
      Break;
    end;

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
  if GSuppressLayoutReflow then Exit;
  if Assigned(FPresetsScrollBox) and (FPresetsScrollBox.ClientWidth > 100) then
    Reflow(FPresetsScrollBox.ClientWidth, FPresetsScrollBox.ClientHeight);
end;

procedure TMangoHudNextUiHelper.PresetsWrapperPaint(Sender: TObject);
var
  P: TPanel;
begin
  P := TPanel(Sender);
  if CurrentTheme = tmLight then
    P.Canvas.Brush.Color := RGBToColor(245, 245, 245)
  else
    P.Canvas.Brush.Color := DesignerTokens(False).Bg;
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
    BgClear := RGBToColor(245, 245, 245);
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
    // Classic dark tones (themeunit): card bg/border, input bg/border, accent.
    BgClear := DesignerTokens(False).Bg;
    if AIsSelected and AIsHovered then
    begin BgColor := RGBToColor(55, 70, 108); BorderColor := RGBToColor(125, 211, 252); PenW := 2; end
    else if AIsSelected then
    begin BgColor := RGBToColor(38, 46, 72); BorderColor := RGBToColor(48, 190, 240); PenW := 2; end
    else if AIsHovered then
    begin BgColor := RGBToColor(38, 46, 72); BorderColor := RGBToColor(55, 70, 108); PenW := 1; end
    else if ADimmed then
    begin BgColor := RGBToColor(22, 26, 40); BorderColor := RGBToColor(40, 48, 68); PenW := 1; end
    else
    begin BgColor := RGBToColor(26, 30, 46); BorderColor := RGBToColor(32, 38, 52); PenW := 1; end;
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
    ColText := RGBToColor(30, 41, 59);
  end
  else
  begin
    PanelBg := RGBToColor(22, 26, 40);
    PanelBdr := RGBToColor(55, 70, 108);
    TrackBg := RGBToColor(38, 46, 72);
    ColText := RGBToColor(226, 236, 255);
  end;

  ColGpu  := HexToTColor(FConfig.GpuColor, RGBToColor(46, 151, 98));
  ColCpu  := HexToTColor(FConfig.CpuColor, RGBToColor(46, 151, 203));
  ColVram := HexToTColor(FConfig.VramColor, RGBToColor(173, 100, 193));
  ColEng  := HexToTColor(FConfig.EngineColor, RGBToColor(235, 91, 91));
  ColCyan := RGBToColor(48, 190, 240);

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
var
  Card: TPanel;
  IsSelected, IsHovered: Boolean;
begin
  // Dormant: the active-theme strip was replaced by the Themes mural.
  if not (Sender is TPanel) then Exit;
  Card := TPanel(Sender);
  IsSelected := (FActiveThemeCardId <> '') and (not FConfig.CustomYaml);
  IsHovered := (Card = FHoveredPresetCard);
  DrawCardChrome(Card, IsSelected, IsHovered, False, False);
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
begin
  if not Assigned(FThemeRegistry) then Exit;
  if Assigned(FPresetBrowseThemesBtn) then
    FPresetBrowseThemesBtn.Caption := Format('Browse All (%d) →', [FThemeRegistry.Count]);

  // Legacy slot-0 semantics kept for callers/tests: the resolved active
  // theme (Stock in Builder Mode), 0 while Custom YAML is active.
  FActiveThemeCardId := '';
  FVisibleThemeCardCount := 0;
  if not FConfig.CustomYaml then
  begin
    Theme := nil;
    if Trim(FConfig.ActiveTheme) <> '' then
      Theme := FThemeRegistry.FindById(FConfig.ActiveTheme);
    if not Assigned(Theme) then
      Theme := FThemeRegistry.FindById(STOCK_THEME_ID);
    if Assigned(Theme) then
    begin
      FActiveThemeCardId := Theme.Id;
      FVisibleThemeCardCount := 1;
    end;
  end;

  UpdateMuralActiveState;
end;

procedure TMangoHudNextUiHelper.UpdatePresetCardStyles;
var
  i: Integer;
  TitleCol, SubCol: TColor;
  {$IFDEF LCLqt6}
  ScaleBtnSS: WideString;
  {$ENDIF}
begin
  if CurrentTheme = tmLight then
  begin
    TitleCol := LightTextColor;
    SubCol := RGBToColor(71, 85, 105);
    {$IFDEF LCLqt6}
    ScaleBtnSS := 'QPushButton { background-color: rgb(241,245,249); color: rgb(30,41,59); border: 1px solid rgb(203,213,225); border-radius: 4px; padding: 0px; min-height: 0px; min-width: 0px; font-weight: 700; font-size: 11px; } ' +
                  'QPushButton:hover { background-color: rgb(226,232,240); } ' +
                  'QPushButton:disabled { color: rgb(148,163,184); }';
    {$ENDIF}
  end
  else
  begin
    TitleCol := DarkTextColor;
    SubCol := RGBToColor(170, 170, 204);
    {$IFDEF LCLqt6}
    ScaleBtnSS := 'QPushButton { background-color: rgb(39,45,62); color: rgb(226,232,240); border: 1px solid rgb(62,72,96); border-radius: 4px; padding: 0px; min-height: 0px; min-width: 0px; font-weight: 700; font-size: 11px; } ' +
                  'QPushButton:hover { background-color: rgb(52,62,84); } ' +
                  'QPushButton:disabled { color: rgb(100,116,139); }';
    {$ENDIF}
  end;

  if Assigned(FMuralEmptyLbl) then
    FMuralEmptyLbl.Font.Color := SubCol;
  for i := 0 to High(FMuralHeaders) do
    if Assigned(FMuralHeaders[i].Lbl) then
      FMuralHeaders[i].Lbl.Font.Color := TitleCol;
  for i := 0 to High(FMuralCards) do
  begin
    if Assigned(FMuralCards[i].Panel) then FMuralCards[i].Panel.Invalidate;
    if Assigned(FMuralCards[i].NameLbl) then
      FMuralCards[i].NameLbl.Font.Color := TitleCol;
    if Assigned(FMuralCards[i].MetaLbl) then
      FMuralCards[i].MetaLbl.Font.Color := SubCol;
    if Assigned(FMuralCards[i].ScaleLbl) then
      FMuralCards[i].ScaleLbl.Font.Color := TitleCol;
    {$IFDEF LCLqt6}
    if Assigned(FMuralCards[i].ScaleDownBtn) and FMuralCards[i].ScaleDownBtn.HandleAllocated then
      QWidget_setStyleSheet(TQtWidget(FMuralCards[i].ScaleDownBtn.Handle).Widget, @ScaleBtnSS);
    if Assigned(FMuralCards[i].ScaleUpBtn) and FMuralCards[i].ScaleUpBtn.HandleAllocated then
      QWidget_setStyleSheet(TQtWidget(FMuralCards[i].ScaleUpBtn.Handle).Widget, @ScaleBtnSS);
    {$ENDIF}
  end;
  UpdateMuralScaleLabels;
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
    PrimarySS := 'QPushButton { background-color: rgb(38,46,72); color: rgb(48,190,240); border: 1px solid rgb(48,190,240); border-radius: 6px; padding: 2px 10px; font-weight: 600; } ' +
                 'QPushButton:hover { background-color: rgb(55,70,108); color: rgb(224,242,254); border: 1px solid rgb(125,211,252); } ' +
                 'QPushButton:pressed { background-color: rgb(28,34,54); }';
    GhostSS   := 'QPushButton { background-color: rgb(38,46,72); color: rgb(170,170,170); border: 1px solid rgb(55,70,108); border-radius: 6px; padding: 2px 8px; font-weight: 500; } ' +
                 'QPushButton:hover { background-color: rgb(56,34,42); color: rgb(252,165,165); border: 1px solid rgb(248,113,113); } ' +
                 'QPushButton:pressed { background-color: rgb(44,26,32); }';
  end;

  if Assigned(FPresetBrowseThemesBtn) then
  begin
    if IsLight then FPresetBrowseThemesBtn.Font.Color := RGBToColor(2, 132, 199)
    else FPresetBrowseThemesBtn.Font.Color := RGBToColor(48, 190, 240);
    {$IFDEF LCLqt6}
    if FPresetBrowseThemesBtn.HandleAllocated then
      QWidget_setStyleSheet(TQtWidget(FPresetBrowseThemesBtn.Handle).Widget, @PrimarySS);
    {$ENDIF}
  end;

  if Assigned(FClearThemeBtn) then
  begin
    if IsLight then FClearThemeBtn.Font.Color := RGBToColor(71, 85, 105)
    else FClearThemeBtn.Font.Color := RGBToColor(170, 170, 170);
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

procedure TMangoHudNextUiHelper.PaletteSearchRowResize(Sender: TObject);
begin
  // Search field fills the row up to the counter/clear/view-mode cluster
  // anchored at the right edge (152px reserved: glyph indent handled by
  // Left=34, right cluster starts at ClientWidth-118).
  if Assigned(FPaletteSearchEdit) and Assigned(FPaletteSearchRow) then
    FPaletteSearchEdit.Width := Max(60, FPaletteSearchRow.ClientWidth - 152);
end;

procedure TMangoHudNextUiHelper.PaletteSearchChange(Sender: TObject);
begin
  FPaletteFocusIdx := 0;
  RebuildPaletteList(FPaletteSearchEdit.Text);
end;

procedure TMangoHudNextUiHelper.PaletteClearSearchClick(Sender: TObject);
begin
  if Assigned(FPaletteSearchEdit) then
    FPaletteSearchEdit.Text := ''; // OnChange rebuilds and hides the clear affordance
end;

function TMangoHudNextUiHelper.PaletteHeaderCaption(const ACat: string;
  ACount: Integer; ACollapsed: Boolean): string;
begin
  if ACollapsed then
    Result := '  ▸ ' + ACat + ' (' + IntToStr(ACount) + ')'
  else
    Result := '  ▾ ' + ACat + ' (' + IntToStr(ACount) + ')';
end;

function TMangoHudNextUiHelper.CountCatalogChipsInDoc(const AItem: TMhChipCatalogItem): Integer;
var
  Doc: TMhDesignerDoc;
  wi, si, ri, ci: Integer;
  Ch: TMhChip;
  Match: Boolean;
begin
  Result := 0;
  if not Assigned(FConfig) or not Assigned(FConfig.DesignerDoc) then Exit;
  Doc := FConfig.DesignerDoc;
  for wi := 0 to Doc.WindowCount - 1 do
    for si := 0 to Doc.Windows[wi].SectionCount - 1 do
      for ri := 0 to Doc.Windows[wi].Sections[si].RowCount - 1 do
        for ci := 0 to Doc.Windows[wi].Sections[si].Rows[ri].ChipCount - 1 do
        begin
          Ch := Doc.Windows[wi].Sections[si].Rows[ri].Chips[ci];
          if AItem.Kind = mckMetric then
            Match := (Ch.Kind = mckMetric) and SameText(Ch.MetricKey, AItem.MetricKey)
          else
            Match := (Ch.Kind = AItem.Kind) and
              ((AItem.MetricKey = '') or SameText(Ch.MetricKey, AItem.MetricKey));
          if Match then Inc(Result);
        end;
end;

procedure TMangoHudNextUiHelper.PaletteCardMouseEnter(Sender: TObject);
var
  NewHover: TPanel;
begin
  if not (Sender is TPanel) then Exit;
  NewHover := TPanel(Sender);
  if NewHover <> FHoveredPaletteCard then
  begin
    if Assigned(FHoveredPaletteCard) then
      FHoveredPaletteCard.Invalidate;
    FHoveredPaletteCard := NewHover;
    FHoveredPaletteCard.Invalidate;
  end;
end;

procedure TMangoHudNextUiHelper.PaletteCardMouseLeave(Sender: TObject);
begin
  if Assigned(FHoveredPaletteCard) and (Sender = FHoveredPaletteCard) then
  begin
    FHoveredPaletteCard := nil;
    TPanel(Sender).Invalidate;
  end;
end;

function TMangoHudNextUiHelper.PaletteHexColor(const AHex: string; AFallback: TColor): TColor;
var
  R, G, B: Integer;
begin
  Result := AFallback;
  if Length(Trim(AHex)) >= 6 then
  begin
    R := StrToIntDef('$' + Copy(Trim(AHex), 1, 2), -1);
    G := StrToIntDef('$' + Copy(Trim(AHex), 3, 2), -1);
    B := StrToIntDef('$' + Copy(Trim(AHex), 5, 2), -1);
    if (R >= 0) and (G >= 0) and (B >= 0) then
      Result := RGBToColor(R, G, B);
  end;
end;

function TMangoHudNextUiHelper.PaletteDotColorOf(const AItem: TMhChipCatalogItem; AFallback: TColor): TColor;
var
  Key: string;
begin
  // Group-coded dots in FIXED Stock colours, stable across colour-theme
  // switches; the sample keeps the chip's own default colour, faithful
  // to what gets inserted. Resolution order: memory subfamily by key,
  // widget-kind families, then category, then metric-key prefix
  // fallback (Uncategorized items have no meaningful category).
  Key := UpperCase(AItem.MetricKey);
  if (Pos('GPU.VRAM', Key) = 1) or (Key = 'GPU.GTT_USED')
    or (Key = 'GPU.PROCESS_VRAM_USED') then
    Result := PaletteHexColor('ad64c1', AFallback)
  else if AItem.Kind in [mckGraph, mckProgress, mckExec] then
    Result := PaletteHexColor('22d3ee', AFallback)
  else if AItem.Kind in [mckText, mckIcon, mckDivider, mckSpacer] then
    Result := PaletteHexColor('94a3b8', AFallback)
  else if SameText(AItem.Category, 'Performance') then
    Result := PaletteHexColor('eb5b5b', AFallback)
  else if SameText(AItem.Category, 'Engine & Display') then
    Result := PaletteHexColor('d97706', AFallback)
  else if SameText(AItem.Category, 'GPU') then
    Result := PaletteHexColor('2e9762', AFallback)
  else if SameText(AItem.Category, 'CPU & RAM') then
  begin
    if Pos('RAM.', Key) = 1 then
      Result := PaletteHexColor('c26693', AFallback)
    else
      Result := PaletteHexColor('2e97cb', AFallback);
  end
  else if SameText(AItem.Category, 'System & Extras') then
    Result := PaletteHexColor('94a3b8', AFallback)
  else if (Pos('GPU.', Key) = 1) or SameText(AItem.DefaultRole, 'gpu') then
    Result := PaletteHexColor('2e9762', AFallback)
  else if (Pos('CPU.', Key) = 1) or (Pos('CPU_', Key) = 1) then
    Result := PaletteHexColor('2e97cb', AFallback)
  else if Pos('RAM.', Key) = 1 then
    Result := PaletteHexColor('c26693', AFallback)
  else if Key = 'ENGINE_NAME' then
    Result := PaletteHexColor('eb5b5b', AFallback)
  else
    Result := PaletteHexColor('94a3b8', AFallback);
end;

procedure TMangoHudNextUiHelper.PaletteCardFillColors(AIsUsed, AIsHovered: Boolean;
  out AFill, ABorder: TColor);
var
  Tok: TMhDesignerTokens;
begin
  Tok := DesignerTokens(CurrentTheme = tmLight);
  if CurrentTheme = tmLight then
  begin
    if AIsHovered and AIsUsed then
      AFill := RGBToColor(191, 224, 250)
    else if AIsHovered then
      AFill := RGBToColor(238, 244, 252)
    else if AIsUsed then
      AFill := RGBToColor(214, 236, 252)
    else
      AFill := RGBToColor(255, 255, 255);
    ABorder := RGBToColor(203, 213, 225);
  end
  else
  begin
    if AIsHovered and AIsUsed then
      AFill := RGBToColor(68, 86, 130)
    else if AIsHovered then
      AFill := RGBToColor(43, 57, 91)
    else if AIsUsed then
      AFill := RGBToColor(49, 68, 107)
    else
      AFill := RGBToColor(31, 42, 67);
    ABorder := RGBToColor(62, 79, 118);
  end;
  if AIsHovered then
    ABorder := Tok.Accent;
end;

procedure TMangoHudNextUiHelper.PaletteCardPaint(Sender: TObject);
var
  Card: TPanel;
  Item: TMhChipCatalogItem;
  Tok: TMhDesignerTokens;
  Idx, SampleW, BadgeW, BadgeX, TitleMaxW: Integer;
  DotColor, SampleColor, FillColor, BorderCol: TColor;
  IsHovered, IsUsed: Boolean;
  Sample, BadgeText, TitleText, DescText: string;

  function TruncateTo(const S: string; AMaxWidth: Integer): string;
  begin
    Result := S;
    while (Result <> '') and (Card.Canvas.TextWidth(Result) > AMaxWidth) do
      Result := Copy(Result, 1, Length(Result) - 1);
    if (Result <> S) and (Length(Result) > 1) then
      Result := Copy(Result, 1, Length(Result) - 1) + '…';
  end;

begin
  if not (Sender is TPanel) then Exit;
  Card := TPanel(Sender);
  Idx := Card.Tag;
  if (Idx < 0) or (Idx >= GetChipCatalogCount) then Exit;
  Item := GetChipCatalogItem(Idx);
  Tok := DesignerTokens(CurrentTheme = tmLight);

  // Own chrome: DrawCardChrome's idle fill is nearly identical to the
  // palette panel background, which made cards indistinguishable.
  // Lighter fill + visible border, like the approved simulation.
  // Already-in-document cards get a tinted fill (scannable at a glance);
  // the ×N badge is kept only for duplicates (>= 2) where it warns.
  IsUsed := (Idx <= High(FPaletteCounts)) and (FPaletteCounts[Idx] > 0);
  IsHovered := Card = FHoveredPaletteCard;
  PaletteCardFillColors(IsUsed, IsHovered, FillColor, BorderCol);
  if IsDiscoveryPending(Item.Id) then
    BorderCol := Tok.Accent;
  Card.Canvas.Brush.Color := Tok.Bg;
  Card.Canvas.Brush.Style := bsSolid;
  Card.Canvas.Pen.Color := Tok.Bg;
  Card.Canvas.Pen.Width := 1;
  Card.Canvas.FillRect(Card.ClientRect);
  {$IFDEF LCLqt6}
  if Card.Canvas.Handle <> 0 then
    TQtDeviceContext(Card.Canvas.Handle).setRenderHint(QPainterAntialiasing, True);
  {$ENDIF}
  Card.Canvas.Brush.Color := FillColor;
  Card.Canvas.Pen.Color := BorderCol;
  Card.Canvas.Pen.Width := 1;
  Card.Canvas.RoundRect(1, 1, Card.Width - 1, Card.Height - 1, 16, 16);
  // Text must paint clear: the fills above leave a solid brush behind.
  Card.Canvas.Brush.Style := bsClear;

  DotColor := PaletteDotColorOf(Item, Tok.Muted);
  SampleColor := PaletteHexColor(Item.DefaultColor, Tok.Muted);
  Sample := MockSampleTextForCatalogItem(Item);
  BadgeText := '';
  if (Idx <= High(FPaletteCounts)) and (FPaletteCounts[Idx] > 1) then
    BadgeText := '×' + IntToStr(FPaletteCounts[Idx]);

  Card.Canvas.Font.Name := Card.Font.Name;
  Card.Canvas.Font.Size := 10;
  Card.Canvas.Font.Style := [fsBold];
  Sample := TruncateTo(Sample, 108);
  SampleW := 0;
  if Sample <> '' then
    SampleW := Card.Canvas.TextWidth(Sample);

  BadgeW := 0;
  BadgeX := Card.Width - 12;
  if BadgeText <> '' then
  begin
    BadgeW := Card.Canvas.TextWidth(BadgeText) + 14;
    BadgeX := Card.Width - 12 - SampleW - BadgeW;
    if Sample <> '' then Dec(BadgeX, 8);
    Card.Canvas.Brush.Style := bsSolid;
    Card.Canvas.Brush.Color := Tok.Border;
    Card.Canvas.Pen.Color := Tok.Border;
    Card.Canvas.RoundRect(BadgeX, 8, BadgeX + BadgeW, 26, 14, 14);
    Card.Canvas.Font.Size := 9;
    Card.Canvas.Font.Color := Tok.Accent;
    Card.Canvas.TextOut(BadgeX + (BadgeW - Card.Canvas.TextWidth(BadgeText)) div 2, 11, BadgeText);
    Card.Canvas.Font.Size := 10;
    Card.Canvas.Brush.Style := bsClear;
  end;

  if Sample <> '' then
  begin
    Card.Canvas.Font.Color := SampleColor;
    Card.Canvas.TextOut(Card.Width - 12 - SampleW, 9, Sample);
  end;

  // Role dot, aligned with the title line.
  Card.Canvas.Brush.Style := bsSolid;
  Card.Canvas.Brush.Color := DotColor;
  Card.Canvas.Pen.Color := DotColor;
  Card.Canvas.Ellipse(11, 13, 22, 24);
  // The dot re-solidifies the brush; title/description must paint clear.
  Card.Canvas.Brush.Style := bsClear;

  TitleMaxW := (BadgeX - 8) - 30;
  if BadgeText = '' then
    TitleMaxW := ((Card.Width - 12 - SampleW) - 8) - 30;
  if TitleMaxW < 24 then TitleMaxW := 24;
  if IsDiscoveryPending(Item.Id) then
    TitleText := TruncateTo('✦ ' + Item.Title, TitleMaxW)
  else
    TitleText := TruncateTo(Item.Title, TitleMaxW);
  Card.Canvas.Font.Color := Tok.Text;
  Card.Canvas.TextOut(30, 9, TitleText);

  DescText := TruncateTo(Item.Description, Card.Width - 42);
  Card.Canvas.Font.Style := [];
  Card.Canvas.Font.Size := 8;
  Card.Canvas.Font.Color := Tok.Muted;
  Card.Canvas.TextOut(30, 32, DescText);
end;

procedure TMangoHudNextUiHelper.PaletteHeaderPaint(Sender: TObject);
var
  Pnl: TPanel;
  Tok: TMhDesignerTokens;
  Cat, CountText, ChevText: string;
  Collapsed, Hovered: Boolean;
  i, CatCount, ChevW, CountW: Integer;
begin
  if not (Sender is TPanel) then Exit;
  Pnl := TPanel(Sender);
  Cat := Pnl.Hint;
  Tok := DesignerTokens(CurrentTheme = tmLight);
  Hovered := Pnl = FHoveredPaletteCard;

  Pnl.Canvas.Brush.Color := Tok.Bg;
  Pnl.Canvas.Brush.Style := bsSolid;
  Pnl.Canvas.Pen.Color := Tok.Bg;
  Pnl.Canvas.Pen.Width := 1;
  Pnl.Canvas.FillRect(Pnl.ClientRect);
  if Hovered then
  begin
    {$IFDEF LCLqt6}
    if Pnl.Canvas.Handle <> 0 then
      TQtDeviceContext(Pnl.Canvas.Handle).setRenderHint(QPainterAntialiasing, True);
    {$ENDIF}
    Pnl.Canvas.Brush.Color := Tok.Panel;
    Pnl.Canvas.Pen.Color := Tok.Panel;
    Pnl.Canvas.RoundRect(2, 2, Pnl.Width - 2, Pnl.Height - 2, 14, 14);
  end;

  Collapsed := Assigned(FPaletteCollapsed) and (FPaletteCollapsed.IndexOf(Cat) >= 0)
    and (Trim(FPaletteSearchEdit.Text) = '');
  CatCount := 0;
  for i := 0 to High(FPaletteEntries) do
    if FPaletteEntries[i].IsHeader and (FPaletteEntries[i].Cat = Cat) then
    begin
      CatCount := FPaletteEntries[i].CatCount;
      Break;
    end;

  Pnl.Canvas.Brush.Style := bsClear;
  Pnl.Canvas.Font.Name := Pnl.Font.Name;
  Pnl.Canvas.Font.Size := 10;
  Pnl.Canvas.Font.Style := [fsBold];
  Pnl.Canvas.Font.Color := Tok.Text;
  Pnl.Canvas.TextOut(10, 8, Cat);

  if Collapsed then ChevText := '▸' else ChevText := '▾';
  CountText := '(' + IntToStr(CatCount) + ')';
  Pnl.Canvas.Font.Size := 9;
  ChevW := Pnl.Canvas.TextWidth(ChevText);
  CountW := Pnl.Canvas.TextWidth(CountText);
  Pnl.Canvas.Font.Color := Tok.Muted;
  Pnl.Canvas.TextOut(Pnl.Width - 12 - ChevW - 6 - CountW, 9, CountText);
  Pnl.Canvas.Font.Color := Tok.Accent;
  Pnl.Canvas.TextOut(Pnl.Width - 12 - ChevW, 9, ChevText);
end;

procedure TMangoHudNextUiHelper.PaletteSearchRowPaint(Sender: TObject);
var
  Pnl: TPanel;
  Tok: TMhDesignerTokens;
begin
  // Plain background only: the edit control draws its own frame, so a
  // painted field rect behind it read as a second, empty search box.
  if not (Sender is TPanel) then Exit;
  Pnl := TPanel(Sender);
  Tok := DesignerTokens(CurrentTheme = tmLight);
  Pnl.Canvas.Brush.Color := Tok.Bg;
  Pnl.Canvas.Brush.Style := bsSolid;
  Pnl.Canvas.Pen.Color := Tok.Bg;
  Pnl.Canvas.Pen.Width := 1;
  Pnl.Canvas.FillRect(Pnl.ClientRect);
end;

procedure TMangoHudNextUiHelper.PaletteTilePaint(Sender: TObject);
var
  Card: TPanel;
  Item: TMhChipCatalogItem;
  Tok: TMhDesignerTokens;
  Idx, PW_i, BadgeW: Integer;
  DotColor, SampleColor, FillColor, BorderCol: TColor;
  IsHovered, IsUsed, IsFocused: Boolean;
  Sample, BadgeText, TitleText: string;
  Pts: array of TPoint;

  function TruncateTo(const S: string; AMaxWidth: Integer): string;
  begin
    Result := S;
    while (Result <> '') and (Card.Canvas.TextWidth(Result) > AMaxWidth) do
      Result := Copy(Result, 1, Length(Result) - 1);
    if (Result <> S) and (Length(Result) > 1) then
      Result := Copy(Result, 1, Length(Result) - 1) + '…';
  end;

begin
  if not (Sender is TPanel) then Exit;
  Card := TPanel(Sender);
  Idx := Card.Tag;
  if (Idx < 0) or (Idx >= GetChipCatalogCount) then Exit;
  Item := GetChipCatalogItem(Idx);
  Tok := DesignerTokens(CurrentTheme = tmLight);
  IsUsed := (Idx <= High(FPaletteCounts)) and (FPaletteCounts[Idx] > 0);
  IsHovered := Card = FHoveredPaletteCard;
  IsFocused := Card = FPaletteFocusCard;
  PaletteCardFillColors(IsUsed, IsHovered or IsFocused, FillColor, BorderCol);
  if IsFocused then
    BorderCol := Tok.Accent;
  if IsDiscoveryPending(Item.Id) then
    BorderCol := Tok.Accent;

  Card.Canvas.Brush.Color := Tok.Bg;
  Card.Canvas.Brush.Style := bsSolid;
  Card.Canvas.Pen.Color := Tok.Bg;
  Card.Canvas.Pen.Width := 1;
  Card.Canvas.FillRect(Card.ClientRect);
  {$IFDEF LCLqt6}
  if Card.Canvas.Handle <> 0 then
    TQtDeviceContext(Card.Canvas.Handle).setRenderHint(QPainterAntialiasing, True);
  {$ENDIF}
  Card.Canvas.Brush.Color := FillColor;
  Card.Canvas.Pen.Color := BorderCol;
  Card.Canvas.Pen.Width := 2;
  Card.Canvas.RoundRect(1, 1, Card.Width - 1, Card.Height - 1, 16, 16);
  Card.Canvas.Brush.Style := bsClear;

  DotColor := PaletteDotColorOf(Item, Tok.Muted);
  SampleColor := PaletteHexColor(Item.DefaultColor, Tok.Muted);
  Sample := MockSampleTextForCatalogItem(Item);
  BadgeText := '';
  if (Idx <= High(FPaletteCounts)) and (FPaletteCounts[Idx] > 1) then
    BadgeText := '×' + IntToStr(FPaletteCounts[Idx]);

  Card.Canvas.Font.Name := Card.Font.Name;
  Card.Canvas.Font.Style := [fsBold];

  BadgeW := 0;
  if BadgeText <> '' then
  begin
    Card.Canvas.Font.Size := 9;
    BadgeW := Card.Canvas.TextWidth(BadgeText) + 14;
    Card.Canvas.Brush.Style := bsSolid;
    Card.Canvas.Brush.Color := Tok.Border;
    Card.Canvas.Pen.Color := Tok.Border;
    Card.Canvas.RoundRect(Card.Width - 10 - BadgeW, 8, Card.Width - 10, 26, 14, 14);
    Card.Canvas.Font.Color := Tok.Accent;
    Card.Canvas.TextOut(Card.Width - 10 - BadgeW +
      (BadgeW - Card.Canvas.TextWidth(BadgeText)) div 2, 11, BadgeText);
    Card.Canvas.Brush.Style := bsClear;
  end;

  Card.Canvas.Font.Size := 9;
  if IsDiscoveryPending(Item.Id) then
    TitleText := TruncateTo('✦ ' + Item.Title, Card.Width - 38 - BadgeW - 6)
  else
    TitleText := TruncateTo(Item.Title, Card.Width - 38 - BadgeW - 6);
  Card.Canvas.Font.Color := Tok.Text;
  Card.Canvas.TextOut(26, 9, TitleText);

  Card.Canvas.Brush.Style := bsSolid;
  Card.Canvas.Brush.Color := DotColor;
  Card.Canvas.Pen.Color := DotColor;
  Card.Canvas.Ellipse(11, 12, 21, 22);
  Card.Canvas.Brush.Style := bsClear;

  if Item.Kind = mckGraph then
  begin
    SetLength(Pts, 13);
    for PW_i := 0 to 12 do
      Pts[PW_i] := Point(12 + PW_i * (Card.Width - 24) div 12,
        62 - ((PW_i * 37) mod 17) + ((PW_i * PW_i) mod 5));
    Card.Canvas.Pen.Color := SampleColor;
    Card.Canvas.Pen.Width := 2;
    Card.Canvas.Polyline(Pts);
  end
  else if Sample <> '' then
  begin
    Card.Canvas.Font.Size := 11;
    Card.Canvas.Font.Color := SampleColor;
    Card.Canvas.TextOut(12, 38, TruncateTo(Sample, Card.Width - 18));
  end;
end;

procedure TMangoHudNextUiHelper.UpdatePaletteModeUI;
begin
  // Segment highlight (state, not action) is painted by UpdateSegmentStates;
  // it needs the canvas, which does not exist yet during early construction.
  if not Assigned(FPaletteListBtn) then Exit;
  if Assigned(FPaletteListBtn) then
    FPaletteListBtn.Hint := 'List view (P2)';
  if Assigned(FPaletteGridBtn) then
    FPaletteGridBtn.Hint := 'Grid view (P3)';
  if Assigned(FCanvasCtrl) then
    UpdateSegmentStates;
end;

procedure TMangoHudNextUiHelper.PaletteModeBtnClick(Sender: TObject);
var
  NewMode: Boolean;
begin
  if not (Sender is TComponent) then Exit;
  NewMode := TComponent(Sender).Tag = 1;
  if NewMode = FPaletteGridMode then Exit;
  FPaletteGridMode := NewMode;
  FConfig.PaletteGridMode := FPaletteGridMode;
  UpdatePaletteModeUI;
  ScheduleAutosave;
  RebuildPaletteList(FPaletteSearchEdit.Text);
end;

procedure TMangoHudNextUiHelper.PaletteSearchKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
var
  NewIdx, i: Integer;
  NewCard: TPanel;
  Item: TMhChipCatalogItem;
begin
  if not FPaletteGridMode then Exit;
  if Key = VK_ESCAPE then
  begin
    FPaletteSearchEdit.Text := '';
    Key := 0;
    Exit;
  end;
  if Key = VK_RETURN then
  begin
    if (FPaletteFocusIdx >= 0) and (FPaletteFocusIdx <= High(FPaletteVisible)) then
    begin
      Item := GetChipCatalogItem(FPaletteVisible[FPaletteFocusIdx]);
      FCanvasCtrl.InsertChipFromCatalog(Item.Id);
    end;
    Key := 0;
    Exit;
  end;
  NewIdx := FPaletteFocusIdx;
  case Key of
    VK_UP: Dec(NewIdx, 2);
    VK_DOWN: Inc(NewIdx, 2);
    VK_LEFT: Dec(NewIdx);
    VK_RIGHT: Inc(NewIdx);
  else
    Exit;
  end;
  if Length(FPaletteVisible) = 0 then Exit;
  if NewIdx < 0 then NewIdx := 0;
  if NewIdx > High(FPaletteVisible) then NewIdx := High(FPaletteVisible);
  Key := 0;
  if NewIdx = FPaletteFocusIdx then Exit;
  NewCard := nil;
  for i := 0 to High(FPaletteEntries) do
    if (not FPaletteEntries[i].IsHeader) and
       (FPaletteEntries[i].Ctrl.Tag = FPaletteVisible[NewIdx]) then
    begin
      if FPaletteEntries[i].Ctrl is TPanel then
        NewCard := TPanel(FPaletteEntries[i].Ctrl);
      Break;
    end;
  if Assigned(FPaletteFocusCard) then
    FPaletteFocusCard.Invalidate;
  FPaletteFocusIdx := NewIdx;
  FPaletteFocusCard := NewCard;
  if Assigned(FPaletteFocusCard) then
    FPaletteFocusCard.Invalidate;
end;

function TMangoHudNextUiHelper.RebuildPaletteGrid(const AQ: string;
  const ATok: TMhDesignerTokens; AIsLight: Boolean): Integer;
const
  TILE_H = 76;
  STEP_Y = 84;
  GAP = 8;
var
  i, n, Col, RowInCat, TileW, TileX, TileY, MaxY, LW, HeaderTop, TotalMatched: Integer;
  Item: TMhChipCatalogItem;
  Tile, HdrPanel, GrpPanel: TPanel;
  GrpH, GrpExpH: Integer;
  LastCat: string;
  CatCollapsed: Boolean;
  CatCounts: TStringList;
  CatTotal: Integer;
  CatLbl: TLabel;
  OrdIdx: array of Integer;
  OrdI, OrdN, OrdC: Integer;
  OrdCats: TStringList;
begin
  Result := 0;
  UpdatePaletteModeUI;
  SetLength(FPaletteVisible, 0);
  FPaletteFocusCard := nil;
  LW := Max(180, FPaletteScroll.ClientWidth - 12);
  FPaletteLastW := LW;
  TileW := (LW - GAP) div 2;

  CatCounts := TStringList.Create;
  try
    for i := 0 to GetChipCatalogCount - 1 do
    begin
      Item := GetChipCatalogItem(i);
      if (AQ <> '') and
         (Pos(AQ, LowerCase(Item.Title)) = 0) and
         (Pos(AQ, LowerCase(Item.Category)) = 0) and
         (Pos(AQ, LowerCase(Item.MetricKey)) = 0) and
         (Pos(AQ, LowerCase(Item.Description)) = 0) then
        Continue;
      CatCounts.Values[Item.Category] :=
        IntToStr(StrToIntDef(CatCounts.Values[Item.Category], 0) + 1);
    end;

    LastCat := '';
    CatCollapsed := False;
    n := 0;
    Col := 0;
    RowInCat := 0;
    TileY := 4;
    MaxY := 4;
    HeaderTop := 4;
    TotalMatched := 0;

    // Same grouped-by-category iteration as the list mode: discovered
    // tail items join their existing category group (see RebuildPaletteList).
    OrdCats := BuildPaletteCategoryOrder;
    try
      SetLength(OrdIdx, GetChipCatalogCount);
      OrdN := 0;
      for OrdC := 0 to OrdCats.Count - 1 do
        for i := 0 to GetChipCatalogCount - 1 do
          if GetChipCatalogItem(i).Category = OrdCats[OrdC] then
          begin
            OrdIdx[OrdN] := i;
            Inc(OrdN);
          end;
    finally
      OrdCats.Free;
    end;

    for OrdI := 0 to High(OrdIdx) do
    begin
      i := OrdIdx[OrdI];
      Item := GetChipCatalogItem(i);
      if (AQ <> '') and
         (Pos(AQ, LowerCase(Item.Title)) = 0) and
         (Pos(AQ, LowerCase(Item.Category)) = 0) and
         (Pos(AQ, LowerCase(Item.MetricKey)) = 0) and
         (Pos(AQ, LowerCase(Item.Description)) = 0) then
        Continue;
      Inc(TotalMatched);

      if Item.Category <> LastCat then
      begin
        LastCat := Item.Category;
        CatCollapsed := (AQ = '') and Assigned(FPaletteCollapsed) and
          (FPaletteCollapsed.IndexOf(LastCat) >= 0);
        CatTotal := StrToIntDef(CatCounts.Values[LastCat], 0);
        // One sub-panel per group (see RebuildPaletteList): tiles keep
        // their expanded local slots; animating the panel height reveals
        // or folds them, clipped by the panel bounds.
        GrpExpH := 32 + ((CatTotal + 1) div 2) * STEP_Y;
        GrpH := GrpExpH;
        if CatCollapsed then GrpH := 32;
        GrpPanel := TPanel.Create(FPaletteListPanel);
        GrpPanel.Parent := FPaletteListPanel;
        GrpPanel.BevelOuter := bvNone;
        GrpPanel.BorderStyle := bsNone;
        GrpPanel.Color := FPaletteListPanel.Color;
        GrpPanel.SetBounds(4, TileY, LW, GrpH);
        SetLength(FPaletteGroups, Length(FPaletteGroups) + 1);
        with FPaletteGroups[High(FPaletteGroups)] do
        begin
          Cat := LastCat;
          Panel := GrpPanel;
          ExpH := GrpExpH;
        end;
        HdrPanel := TPanel.Create(GrpPanel);
        HdrPanel.Parent := GrpPanel;
        HdrPanel.BevelOuter := bvNone;
        HdrPanel.Hint := LastCat;
        HdrPanel.Cursor := crHandPoint;
        HdrPanel.OnClick := @PaletteCategoryClick;
        HdrPanel.OnPaint := @PaletteHeaderPaint;
        HdrPanel.OnMouseEnter := @PaletteCardMouseEnter;
        HdrPanel.OnMouseLeave := @PaletteCardMouseLeave;
        HdrPanel.SetBounds(0, 0, LW, 30);
        HeaderTop := TileY;
        SetLength(FPaletteEntries, Length(FPaletteEntries) + 1);
        with FPaletteEntries[High(FPaletteEntries)] do
        begin
          Ctrl := HdrPanel;
          Cat := LastCat;
          CatCount := CatTotal;
          IsHeader := True;
          ExpTop := TileY;
        end;
        HdrPanel.Invalidate;
        if HeaderTop + GrpH > MaxY then
          MaxY := HeaderTop + GrpH;
        Inc(TileY, GrpH);
        Col := 0;
        RowInCat := 0;
      end;

      TileX := Col * (TileW + GAP);
      Tile := TPanel.Create(GrpPanel);
      Tile.Parent := GrpPanel;
      Tile.BevelOuter := bvNone;
      Tile.Hint := Item.Description + ' (click or drag to canvas)';
      Tile.ShowHint := True;
      Tile.Cursor := crHandPoint;
      Tile.Tag := i;
      Tile.SetBounds(TileX, 32 + RowInCat * STEP_Y, TileW, TILE_H);
      Tile.Visible := not CatCollapsed;
      Tile.OnPaint := @PaletteTilePaint;
      Tile.OnClick := @PaletteChipClick;
      Tile.OnMouseDown := @PaletteChipMouseDown;
      Tile.OnMouseEnter := @PaletteCardMouseEnter;
      Tile.OnMouseLeave := @PaletteCardMouseLeave;

      SetLength(FPaletteEntries, Length(FPaletteEntries) + 1);
      with FPaletteEntries[High(FPaletteEntries)] do
      begin
        Ctrl := Tile;
        Cat := LastCat;
        CatCount := 0;
        IsHeader := False;
        ExpTop := HeaderTop + 32 + RowInCat * STEP_Y;
      end;

      Inc(Col);
      if Col = 2 then
      begin
        Col := 0;
        Inc(RowInCat);
      end;
      if not CatCollapsed then
      begin
        SetLength(FPaletteVisible, Length(FPaletteVisible) + 1);
        FPaletteVisible[High(FPaletteVisible)] := i;
        if n = FPaletteFocusIdx then
          FPaletteFocusCard := Tile;
        Inc(n);
        Result := n;
      end;
    end;

    if TotalMatched = 0 then
    begin
      CatLbl := TLabel.Create(FPaletteListPanel);
      CatLbl.Parent := FPaletteListPanel;
      CatLbl.Caption := '  No chips match your search — click to clear.';
      CatLbl.Hint := 'Clear search';
      CatLbl.Cursor := crHandPoint;
      CatLbl.OnClick := @PaletteClearSearchClick;
      CatLbl.AutoSize := False;
      CatLbl.SetBounds(4, TileY, LW, 22);
      Inc(TileY, 24);
      MaxY := TileY;
    end;
  finally
    CatCounts.Free;
  end;

  if (Result > 0) and (not Assigned(FPaletteFocusCard)) then
  begin
    FPaletteFocusIdx := 0;
    for i := 0 to High(FPaletteEntries) do
      if (not FPaletteEntries[i].IsHeader) and FPaletteEntries[i].Ctrl.Visible then
      begin
        if FPaletteEntries[i].Ctrl is TPanel then
          FPaletteFocusCard := TPanel(FPaletteEntries[i].Ctrl);
        Break;
      end;
  end;

  FPaletteListPanel.Height := MaxY + 8;

  if Assigned(FPaletteCountLbl) then
  begin
    FPaletteCountLbl.Caption :=
      IntToStr(TotalMatched) + '/' + IntToStr(GetChipCatalogCount);
    FPaletteCountLbl.Font.Color := ATok.Muted;
  end;
  if Assigned(FPaletteClearLbl) then
  begin
    FPaletteClearLbl.Font.Color := ATok.Muted;
    FPaletteClearLbl.Visible := AQ <> '';
  end;
  if Assigned(FPaletteSearchGlyph) then
    FPaletteSearchGlyph.Font.Color := ATok.Muted;
  if Assigned(FPaletteSearchEdit) then
  begin
    if AIsLight then
      FPaletteSearchEdit.Color := RGBToColor(255, 255, 255)
    else
      FPaletteSearchEdit.Color := RGBToColor(17, 26, 45);
  end;
  if Assigned(FPaletteSearchRow) then
    FPaletteSearchRow.Invalidate;
end;

procedure TMangoHudNextUiHelper.PaletteChipClick(Sender: TObject);
var
  Item: TMhChipCatalogItem;
begin
  if not (Sender is TComponent) then Exit;
  Item := GetChipCatalogItem(TComponent(Sender).Tag);
  MarkCatalogChipUsed(Item.Id);
  FCanvasCtrl.InsertChipFromCatalog(Item.Id);
  if Assigned(FCanvasPanel) then FCanvasPanel.SetFocus;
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
    MarkCatalogChipUsed(Item.Id);
    FCanvasCtrl.BeginExternalDrag(Item.Id);
    TControl(Sender).BeginDrag(False, 6);
  end;
end;

procedure TMangoHudNextUiHelper.CanvasSelectionChanged(Sender: TObject);
begin
  FlushUndoCoalesce;
  FInspectorLevel := -1;
  SyncInspectorFromSelection;
end;

procedure TMangoHudNextUiHelper.SelectInspectorLevel(ALevel: Integer);
var
  wi, si, ri: Integer;
  W: TMhWindow;
begin
  wi := FCanvasCtrl.SelWin;
  if (wi < 0) or (wi >= FConfig.DesignerDoc.WindowCount) then Exit;
  W := FConfig.DesignerDoc.Windows[wi];
  si := FCanvasCtrl.SelSec;
  ri := FCanvasCtrl.SelRow;
  case ALevel of
    0: FCanvasCtrl.Select(wi, -1, -1, -1);
    1:
      if W.SectionCount > 0 then
        FCanvasCtrl.Select(wi, Max(0, si), -1, -1);
    2:
      if (W.SectionCount > 0) and (W.Sections[Max(0, si)].RowCount > 0) then
        FCanvasCtrl.Select(wi, Max(0, si), Max(0, ri), -1);
    3:
      if (W.SectionCount > 0) and (W.Sections[Max(0, si)].RowCount > 0) and
         (W.Sections[Max(0, si)].Rows[Max(0, ri)].ChipCount > 0) then
        FCanvasCtrl.Select(wi, Max(0, si), Max(0, ri), Max(0, FCanvasCtrl.SelChip));
  end;
  // Canvas ClampSelection cannot represent Window while sections exist, so
  // the explicit inspector level is applied after the selection settles.
  FInspectorLevel := ALevel;
  SyncInspectorFromSelection;
end;

procedure TMangoHudNextUiHelper.CanvasMutated(Sender: TObject);
begin
  CommitDesignerMutation;
end;

procedure TMangoHudNextUiHelper.CanvasZoomChanged(Sender: TObject);
begin
  UpdateSegmentStates;
  UpdateStatusFooter;
end;

procedure TMangoHudNextUiHelper.CanvasTextModeChanged(Sender: TObject);
begin
  UpdateSegmentStates;
end;

procedure TMangoHudNextUiHelper.TextModeBtnClick(Sender: TObject);
begin
  if TComponent(Sender).Tag = 1 then
    FCanvasCtrl.SetCanvasTextMode(ctmValues)
  else
    FCanvasCtrl.SetCanvasTextMode(ctmLabels);
  FConfig.DesignerCanvasTextMode := Ord(FCanvasCtrl.CanvasTextMode);
  ScheduleAutosave;
end;

procedure TMangoHudNextUiHelper.CanvasContextRequest(Sender: TObject);
var
  Pt: TPoint;
  Cli: TPoint;
  W, S, R, C: Integer;
begin
  Pt := Mouse.CursorPos;
  Cli := FCanvasPaintBox.ScreenToClient(Pt);
  if FCanvasCtrl.HitTest(Cli.X, Cli.Y, W, S, R, C) then
  begin
    if C >= 0 then
      FCanvasCtrl.Select(W, S, R, C)
    else if R >= 0 then
      FCanvasCtrl.Select(W, S, R, -1)
    else if S >= 0 then
      FCanvasCtrl.Select(W, S, -1, -1)
    else
      FCanvasCtrl.Select(W, -1, -1, -1);
  end
  else
    FCanvasCtrl.Select(-1, -1, -1, -1);
  FCanvasMenu.Popup(Pt.X, Pt.Y);
end;

procedure TMangoHudNextUiHelper.CanvasMenuPopup(Sender: TObject);
var
  Lvl: TMhSelectionLevel;
  wi, si: Integer;
  HasMove, HasCreate: Boolean;
begin
  Lvl := FCanvasCtrl.SelectionLevel;
  wi := FCanvasCtrl.SelWin;
  si := FCanvasCtrl.SelSec;
  HasMove := Lvl in [mslRow, mslChip];
  HasCreate := Lvl <> mslNone;
  FMenuMoveUp.Visible := HasMove;
  FMenuMoveDown.Visible := HasMove;
  FMenuMoveLeft.Visible := Lvl = mslChip;
  FMenuMoveRight.Visible := Lvl = mslChip;
  FMenuMoveSecUp.Visible := Lvl = mslSection;
  FMenuMoveSecDown.Visible := Lvl = mslSection;
  if Lvl = mslSection then
  begin
    FMenuMoveSecUp.Enabled := Assigned(FConfig.DesignerDoc) and (wi >= 0) and
      (wi < FConfig.DesignerDoc.WindowCount) and (si > 0);
    FMenuMoveSecDown.Enabled := Assigned(FConfig.DesignerDoc) and (wi >= 0) and
      (wi < FConfig.DesignerDoc.WindowCount) and (si >= 0) and
      (si < FConfig.DesignerDoc.Windows[wi].SectionCount - 1);
  end;
  FMenuSep1.Visible := HasMove or (Lvl = mslSection);
  FMenuAddRow.Visible := Lvl in [mslSection, mslRow, mslChip];
  FMenuAddSection.Visible := HasCreate;
  FMenuAddWindow.Visible := Lvl = mslNone;
  FMenuSelect.Visible := HasCreate;
  FMenuSep2.Visible := HasCreate;
  FMenuSep3.Visible := HasCreate;
  FMenuDelete.Visible := HasCreate;
end;

procedure TMangoHudNextUiHelper.CanvasMenuMoveClick(Sender: TObject);
begin
  CanvasMoveRequest(Self, TComponent(Sender).Tag);
end;

procedure TMangoHudNextUiHelper.CanvasMenuSelectClick(Sender: TObject);
begin
  SelectInspectorLevel(TComponent(Sender).Tag);
end;

procedure TMangoHudNextUiHelper.CanvasMenuMoveSecClick(Sender: TObject);
var
  wi, si, Target: Integer;
  W: TMhWindow;
begin
  wi := FCanvasCtrl.SelWin;
  si := FCanvasCtrl.SelSec;
  if (wi < 0) or (wi >= FConfig.DesignerDoc.WindowCount) then Exit;
  W := FConfig.DesignerDoc.Windows[wi];
  if (si < 0) or (si >= W.SectionCount) then Exit;
  if TComponent(Sender).Tag = 0 then
    Target := si - 1
  else
    Target := si + 1;
  if (Target < 0) or (Target >= W.SectionCount) then Exit;
  W.MoveSection(si, Target);
  FCanvasCtrl.Select(wi, Target, -1, -1);
  CommitDesignerMutation;
end;

procedure TMangoHudNextUiHelper.UpdateSegmentStates;
var
  Tok: TMhDesignerTokens;
  IsLight: Boolean;
  i, ActiveSeg: Integer;
  LevelColors: array[0..3] of TColor;

  function RGBStr(C: TColor): string;
  var
    R: Longint;
  begin
    R := ColorToRGB(C);
    Result := Format('rgb(%d,%d,%d)', [Red(R), Green(R), Blue(R)]);
  end;

  procedure StylePill(ABtn: TBitBtn; AActive: Boolean; APos: Integer; AActiveColor: TColor);
  var
    SS: WideString;
    Bg, Fg, Rad: string;
  begin
    if not Assigned(ABtn) then Exit;
    if AActive then
    begin
      Bg := RGBStr(AActiveColor);
      if IsLight then Fg := 'rgb(255,255,255)' else Fg := 'rgb(6,32,46)';
      ABtn.Font.Style := [fsBold];
    end
    else
    begin
      Bg := RGBStr(Tok.Bg);
      Fg := RGBStr(Tok.Muted);
      ABtn.Font.Style := [];
    end;
    case APos of
      0: Rad := '10px 0px 0px 10px';
      2: Rad := '0px 10px 10px 0px';
    else
      Rad := '0px';
    end;
    SS := WideString(Format(
      'QPushButton { background-color: %s; color: %s; border: 1px solid %s; border-radius: %s; padding: 2px 4px; font-weight: %s; } ' +
      'QPushButton:hover { border: 1px solid %s; }',
      [Bg, Fg, RGBStr(Tok.Border), Rad, IfThen(AActive, '800', '500'), RGBStr(Tok.Accent)]));
    if not ABtn.HandleAllocated then ABtn.HandleNeeded;
    if ABtn.HandleAllocated then
      QWidget_setStyleSheet(TQtWidget(ABtn.Handle).Widget, @SS);
  end;

  // Standalone toolbar buttons: designer tokens, 6px radius (not a segment).
  procedure StyleToolbarBtn(ABtn: TBitBtn);
  var
    SS: WideString;
  begin
    if not Assigned(ABtn) then Exit;
    SS := WideString(Format(
      'QPushButton { background-color: %s; color: %s; border: 1px solid %s; border-radius: 6px; padding: 2px 4px; font-weight: 500; } ' +
      'QPushButton:hover { border: 1px solid %s; } ' +
      'QPushButton:disabled { color: %s; }',
      [RGBStr(Tok.Panel), RGBStr(Tok.Text), RGBStr(Tok.Border), RGBStr(Tok.Accent), RGBStr(Tok.Muted)]));
    if not ABtn.HandleAllocated then ABtn.HandleNeeded;
    if ABtn.HandleAllocated then
      QWidget_setStyleSheet(TQtWidget(ABtn.Handle).Widget, @SS);
  end;

begin
  if not Assigned(FSegButtons[0]) then Exit;
  IsLight := CurrentTheme = tmLight;
  Tok := DesignerTokens(IsLight);

  if (FCanvasCtrl.SelWin < 0) or (FCanvasCtrl.SelWin >= FConfig.DesignerDoc.WindowCount) then
    ActiveSeg := -1
  else if FInspectorLevel >= 0 then
    ActiveSeg := FInspectorLevel
  else
    case FCanvasCtrl.SelectionLevel of
      mslWindow: ActiveSeg := 0;
      mslSection: ActiveSeg := 1;
      mslRow: ActiveSeg := 2;
      mslChip: ActiveSeg := 3;
    else
      ActiveSeg := -1;
    end;

  LevelColors[0] := Tok.SelWindow;
  LevelColors[1] := Tok.Accent;
  LevelColors[2] := Tok.SelRow;
  LevelColors[3] := Tok.SelChip;
  for i := 0 to 3 do
  begin
    if i = 0 then StylePill(FSegButtons[i], i = ActiveSeg, 0, LevelColors[i])
    else if i = 3 then StylePill(FSegButtons[i], i = ActiveSeg, 2, LevelColors[i])
    else StylePill(FSegButtons[i], i = ActiveSeg, 1, LevelColors[i]);
  end;

  StylePill(FZoomFitBtn, FCanvasCtrl.ZoomFit, 0, Tok.Accent);
  if Assigned(FZoomPctBtn) then
  begin
    // One percent segment: caption is the real zoom in percent mode, and
    // '100%' as the jump-to action while in Fit. Active in percent mode.
    if FCanvasCtrl.ZoomFit then
      FZoomPctBtn.Caption := '100%'
    else
      FZoomPctBtn.Caption := IntToStr(Round(FCanvasCtrl.ZoomScale * 100)) + '%';
    StylePill(FZoomPctBtn, not FCanvasCtrl.ZoomFit, 2, Tok.Accent);
  end;
  StyleToolbarBtn(FSavePresetBtn);
  StyleToolbarBtn(FUndoBtn);
  StyleToolbarBtn(FRedoBtn);
  StyleToolbarBtn(FZoomOutBtn);
  StyleToolbarBtn(FZoomInBtn);
  StylePill(FPaletteListBtn, not FPaletteGridMode, 0, Tok.Accent);
  StylePill(FPaletteGridBtn, FPaletteGridMode, 2, Tok.Accent);
  StylePill(FModeLabelsBtn, FCanvasCtrl.CanvasTextMode = ctmLabels, 0, Tok.Accent);
  StylePill(FModeValuesBtn, FCanvasCtrl.CanvasTextMode = ctmValues, 2, Tok.Accent);
end;

procedure TMangoHudNextUiHelper.StyleDesignerControls;
var
  Tok: TMhDesignerTokens;
  Inputs: array[0..29] of TControl;
  Buttons: array[0..29] of TBitBtn;
  i: Integer;
begin
  if not Assigned(FDesignerBg) then Exit;
  Tok := DesignerTokens(CurrentTheme = tmLight);

  Inputs[0] := FPaletteSearchEdit;
  Inputs[1] := FResCombo;
  Inputs[2] := FWinPosXSpin; Inputs[3] := FWinPosYSpin; Inputs[4] := FWinGapSpin;
  Inputs[5] := FSecBgEdit; Inputs[6] := FSecPadSpin; Inputs[7] := FSecColGapSpin;
  Inputs[8] := FSecRowGapSpin; Inputs[9] := FSecAccentColorEdit;
  Inputs[10] := FChipTextEdit; Inputs[11] := FChipFormatEdit; Inputs[12] := FChipColorEdit;
  Inputs[13] := FChipBgEdit; Inputs[14] := FChipFontSizeSpin; Inputs[15] := FChipPrecisionSpin;
  Inputs[16] := FChipColSpanSpin; Inputs[17] := FChipUnitCombo;
  Inputs[18] := FChipExecEdit;
  Inputs[19] := FWinScaleSpin; Inputs[20] := FSecScaleSpin;
  Inputs[21] := FRowBgEdit; Inputs[22] := FRowPadSpin; Inputs[23] := FRowColGapSpin;
  Inputs[24] := FChipCustomUnitEdit;
  Inputs[25] := FSecBgAlphaSpin; Inputs[26] := FSecAccentAlphaSpin;
  Inputs[27] := FChipColorAlphaSpin; Inputs[28] := FChipBgAlphaSpin;
  Inputs[29] := FRowBgAlphaSpin;
  for i := 0 to 29 do
  begin
    if not Assigned(Inputs[i]) then Continue;
    // No HandleNeeded forcing here: allocating handles for every Designer
    // input during construction perturbs Qt widget lifetimes on tab switches.
    StyleInputControl(Inputs[i]);
  end;

  Buttons[0] := FSavePresetBtn; Buttons[1] := FUndoBtn; Buttons[2] := FRedoBtn;
  Buttons[3] := nil; Buttons[4] := nil;
  Buttons[5] := nil; Buttons[6] := nil;
  Buttons[7] := FAddWinBtn; Buttons[8] := FAddSecBtn; Buttons[9] := FAddRowBtn;
  Buttons[10] := FDeleteElemBtn;
  Buttons[11] := FMoveUpBtn; Buttons[12] := FMoveDownBtn;
  Buttons[13] := FMoveLeftBtn; Buttons[14] := FMoveRightBtn;
  Buttons[15] := FZoomFitBtn; Buttons[16] := FZoomPctBtn;
  Buttons[17] := nil; Buttons[18] := nil; Buttons[19] := FChipAdvToggle;
  Buttons[20] := FRestoreThemeBtn;
  Buttons[21] := FSegButtons[0]; Buttons[22] := FSegButtons[1];
  Buttons[23] := FSegButtons[2]; Buttons[24] := FSegButtons[3];
  Buttons[25] := FModeLabelsBtn; Buttons[26] := FModeValuesBtn;
  Buttons[27] := FPaletteArrowBtn; Buttons[28] := FInspectorArrowBtn;
  Buttons[29] := nil;
  for i := 0 to 29 do
    if Assigned(Buttons[i]) then
      StyleBitBtnTheme(Buttons[i], Tok.Text, Tok.Panel);
  for i := 0 to 8 do
    if Assigned(FAnchorBtns[i]) then
      StyleBitBtnTheme(FAnchorBtns[i], Tok.Text, Tok.Panel);

  StylePanelArrows;
  // Segmented pills override the generic button look (order matters in Qt QSS).
  UpdateSegmentStates;
  RefreshSegmentOptions;
  MarkHexEdit(FSecBgEdit);
  MarkHexEdit(FSecAccentColorEdit);
  MarkHexEdit(FChipColorEdit);
  MarkHexEdit(FChipBgEdit);
  MarkHexEdit(FRowBgEdit);
end;

procedure TMangoHudNextUiHelper.StylePanelArrows;
var
  Tok: TMhDesignerTokens;
  SS: WideString;

  function RGBStr(C: TColor): string;
  var
    R: Longint;
  begin
    R := ColorToRGB(C);
    Result := Format('rgb(%d,%d,%d)', [Red(R), Green(R), Blue(R)]);
  end;

  procedure ApplyArrow(ABtn: TBitBtn; ALeftSide: Boolean);
  var
    Rad, Borders: string;
  begin
    if not Assigned(ABtn) then Exit;
    if ALeftSide then
    begin
      Rad := '0px 8px 8px 0px';
      Borders := 'border-left: none;';
    end
    else
    begin
      Rad := '8px 0px 0px 8px';
      Borders := 'border-right: none;';
    end;
    SS := WideString(Format(
      'QPushButton { background-color: %s; color: %s; border: 1px solid %s; %s border-radius: %s; padding: 0px; } ' +
      'QPushButton:hover { border: 1px solid %s; %s }',
      [RGBStr(Tok.Panel), RGBStr(Tok.Text), RGBStr(Tok.Border), Borders, Rad,
       RGBStr(Tok.Accent), Borders]));
    if not ABtn.HandleAllocated then ABtn.HandleNeeded;
    if ABtn.HandleAllocated then
      QWidget_setStyleSheet(TQtWidget(ABtn.Handle).Widget, @SS);
  end;

begin
  Tok := DesignerTokens(CurrentTheme = tmLight);
  ApplyArrow(FPaletteArrowBtn, True);
  ApplyArrow(FInspectorArrowBtn, False);
end;

procedure TMangoHudNextUiHelper.CanvasUndoRequest(Sender: TObject);
begin
  UndoBtnClick(nil);
end;

procedure TMangoHudNextUiHelper.CanvasRedoRequest(Sender: TObject);
begin
  RedoBtnClick(nil);
end;

procedure TMangoHudNextUiHelper.CanvasDeleteRequest(Sender: TObject);
begin
  DeleteElemBtnClick(nil);
end;

procedure TMangoHudNextUiHelper.ClearCanvasClipboard;
begin
  FreeAndNil(FClipWindow);
  FreeAndNil(FClipSection);
  FreeAndNil(FClipRow);
  FreeAndNil(FClipChip);
  FClipKind := mslNone;
end;

procedure TMangoHudNextUiHelper.StoreSelectionClone;
var
  wi, si, ri, ci: Integer;
  W: TMhWindow;
  S: TMhSection;
begin
  ClearCanvasClipboard;
  if not Assigned(FCanvasCtrl) or not Assigned(FConfig) then Exit;
  wi := FCanvasCtrl.SelWin;
  si := FCanvasCtrl.SelSec;
  ri := FCanvasCtrl.SelRow;
  ci := FCanvasCtrl.SelChip;
  if (wi < 0) or (wi >= FConfig.DesignerDoc.WindowCount) then Exit;
  W := FConfig.DesignerDoc.Windows[wi];
  FClipKind := FCanvasCtrl.SelectionLevel;
  case FClipKind of
    mslWindow:
      FClipWindow := W.Clone;
    mslSection:
      if (si >= 0) and (si < W.SectionCount) then
        FClipSection := W.Sections[si].Clone;
    mslRow:
      if (si >= 0) and (si < W.SectionCount) then
      begin
        S := W.Sections[si];
        if (ri >= 0) and (ri < S.RowCount) then
          FClipRow := S.Rows[ri].Clone;
      end;
    mslChip:
      if (si >= 0) and (si < W.SectionCount) then
      begin
        S := W.Sections[si];
        if (ri >= 0) and (ri < S.RowCount) then
          if (ci >= 0) and (ci < S.Rows[ri].ChipCount) then
            FClipChip := S.Rows[ri].Chips[ci].Clone;
      end;
  else
    FClipKind := mslNone;
  end;
  if FClipKind = mslWindow then
  begin
    if not Assigned(FClipWindow) then FClipKind := mslNone;
  end
  else if FClipKind = mslSection then
  begin
    if not Assigned(FClipSection) then FClipKind := mslNone;
  end
  else if FClipKind = mslRow then
  begin
    if not Assigned(FClipRow) then FClipKind := mslNone;
  end
  else if FClipKind = mslChip then
  begin
    if not Assigned(FClipChip) then FClipKind := mslNone;
  end;
end;

procedure TMangoHudNextUiHelper.CanvasCopyRequest(Sender: TObject);
begin
  StoreSelectionClone;
end;

procedure TMangoHudNextUiHelper.CanvasCutRequest(Sender: TObject);
begin
  StoreSelectionClone;
  if FClipKind <> mslNone then DeleteElemBtnClick(nil);
end;

procedure TMangoHudNextUiHelper.CanvasPasteRequest(Sender: TObject);
var
  wi, si, ri, ci: Integer;
  W: TMhWindow;
  S: TMhSection;
  NewWin: TMhWindow;
  NewSec: TMhSection;
  NewRow: TMhRow;
  NewChip: TMhChip;
  InsIdx: Integer;
begin
  if FClipKind = mslNone then Exit;
  if (FClipKind = mslWindow) and (not Assigned(FClipWindow)) then Exit;
  if (FClipKind = mslSection) and (not Assigned(FClipSection)) then Exit;
  if (FClipKind = mslRow) and (not Assigned(FClipRow)) then Exit;
  if (FClipKind = mslChip) and (not Assigned(FClipChip)) then Exit;
  if not Assigned(FCanvasCtrl) or not Assigned(FConfig) then Exit;

  wi := FCanvasCtrl.SelWin;
  si := FCanvasCtrl.SelSec;
  ri := FCanvasCtrl.SelRow;
  ci := FCanvasCtrl.SelChip;
  if wi >= FConfig.DesignerDoc.WindowCount then wi := -1;
  if wi >= 0 then W := FConfig.DesignerDoc.Windows[wi] else W := nil;

  case FClipKind of
    mslWindow:
      begin
        NewWin := FClipWindow.Clone;
        NewWin.PosX := NewWin.PosX + 24;
        NewWin.PosY := NewWin.PosY + 24;
        if (FCanvasCtrl.RefWidth > 0) and (NewWin.PosX + 200 > FCanvasCtrl.RefWidth) then
          NewWin.PosX := 24;
        if (FCanvasCtrl.RefHeight > 0) and (NewWin.PosY + 120 > FCanvasCtrl.RefHeight) then
          NewWin.PosY := 24;
        wi := FConfig.DesignerDoc.AddWindow(NewWin);
        FCanvasCtrl.Select(wi, -1, -1, -1);
      end;
    mslSection:
      begin
        NewSec := FClipSection.Clone;
        if not Assigned(W) then
        begin
          NewWin := TMhWindow.Create;
          wi := FConfig.DesignerDoc.AddWindow(NewWin);
          W := NewWin;
        end;
        if (si >= 0) and (si < W.SectionCount) then
          InsIdx := si + 1
        else
          InsIdx := W.SectionCount;
        W.InsertSection(InsIdx, NewSec);
        FCanvasCtrl.Select(wi, InsIdx, -1, -1);
      end;
    mslRow:
      begin
        NewRow := FClipRow.Clone;
        if not Assigned(W) then
        begin
          NewWin := TMhWindow.Create;
          wi := FConfig.DesignerDoc.AddWindow(NewWin);
          W := NewWin;
        end;
        S := nil;
        if (si < 0) or (si >= W.SectionCount) then
        begin
          NewSec := TMhSection.Create;
          si := W.AddSection(NewSec);
        end
        else
          S := W.Sections[si];
        if not Assigned(S) then S := W.Sections[si];
        if (ri >= 0) and (ri < S.RowCount) then
          InsIdx := ri + 1
        else
          InsIdx := S.RowCount;
        S.InsertRow(InsIdx, NewRow);
        FCanvasCtrl.Select(wi, si, InsIdx, -1);
      end;
    mslChip:
      begin
        NewChip := FClipChip.Clone;
        if not Assigned(W) then
        begin
          NewWin := TMhWindow.Create;
          wi := FConfig.DesignerDoc.AddWindow(NewWin);
          W := NewWin;
        end;
        S := nil;
        if (si < 0) or (si >= W.SectionCount) then
        begin
          NewSec := TMhSection.Create;
          si := W.AddSection(NewSec);
        end
        else
          S := W.Sections[si];
        if not Assigned(S) then S := W.Sections[si];
        if (ri < 0) or (ri >= S.RowCount) then
        begin
          NewRow := TMhRow.Create;
          ri := S.AddRow(NewRow);
          S.Rows[ri].AddChip(NewChip);
          FCanvasCtrl.Select(wi, si, ri, 0);
        end
        else
        begin
          if (ci >= 0) and (ci < S.Rows[ri].ChipCount) then
            InsIdx := ci + 1
          else
            InsIdx := S.Rows[ri].ChipCount;
          S.Rows[ri].InsertChip(InsIdx, NewChip);
          FCanvasCtrl.Select(wi, si, ri, InsIdx);
        end;
      end;
  else
    Exit;
  end;

  FCanvasCtrl.ClampSelection;
  CommitDesignerMutation;
end;

procedure TMangoHudNextUiHelper.CanvasMoveRequest(Sender: TObject; ADir: Integer);
var
  Fake: TComponent;
begin
  Fake := TComponent.Create(nil);
  try
    Fake.Tag := ADir;
    MoveElemBtnClick(Fake);
  finally
    Fake.Free;
  end;
end;

procedure TMangoHudNextUiHelper.ZoomFitBtnClick(Sender: TObject);
begin
  // OnZoomChanged -> CanvasZoomChanged updates the zoom segment
  FCanvasCtrl.SetFitZoom;
end;

procedure TMangoHudNextUiHelper.ZoomPctBtnClick(Sender: TObject);
begin
  // Jump to actual pixels; at 100% the segment caption is already '100%'.
  FCanvasCtrl.SetZoomPercent(1.0);
end;

procedure TMangoHudNextUiHelper.ZoomStepBtnClick(Sender: TObject);
begin
  if not Assigned(FCanvasCtrl) then Exit;
  if not (Sender is TComponent) then Exit;
  FCanvasCtrl.ZoomStep(TComponent(Sender).Tag);
end;

procedure TMangoHudNextUiHelper.ToolbarPaint(Sender: TObject);
var
  Pnl: TPanel;
  Tok: TMhDesignerTokens;
begin
  if not (Sender is TPanel) then Exit;
  Pnl := TPanel(Sender);
  Tok := DesignerTokens(CurrentTheme = tmLight);
  Pnl.Canvas.Brush.Color := Tok.Panel;
  Pnl.Canvas.Brush.Style := bsSolid;
  Pnl.Canvas.Pen.Color := Tok.Panel;
  Pnl.Canvas.Pen.Width := 1;
  Pnl.Canvas.FillRect(Pnl.ClientRect);
  Pnl.Canvas.Pen.Color := Tok.Border;
  Pnl.Canvas.MoveTo(0, Pnl.ClientHeight - 1);
  Pnl.Canvas.LineTo(Pnl.ClientWidth, Pnl.ClientHeight - 1);
end;

procedure TMangoHudNextUiHelper.ShowSaveState(const ACaption: string; ASaved: Boolean);
begin
  FSaveStateText := ACaption;
  FSaveStateSaved := ASaved;
  UpdateStatusLiveLabel;
end;

procedure TMangoHudNextUiHelper.UpdateStatusLiveLabel;
var
  Tok: TMhDesignerTokens;
begin
  if not Assigned(FStatusLiveLbl) then Exit;
  Tok := DesignerTokens(CurrentTheme = tmLight);
  if Assigned(FConfig) and FConfig.CustomYaml then
  begin
    FStatusLiveLbl.Caption := '⚠ Custom YAML — edits not saved to HUD';
    FStatusLiveLbl.Hint :=
      'Custom YAML active — Designer edits are not saved to the HUD. ' +
      'Right-click canvas for actions.';
    FStatusLiveLbl.Font.Color := RGBToColor($D9, $77, $06);
  end
  else
  begin
    if FSaveStateText <> '' then
      FStatusLiveLbl.Caption := FSaveStateText
    else
      FStatusLiveLbl.Caption := '● Autosave';
    FStatusLiveLbl.Hint :=
      'Changes apply live (autosave) · Right-click canvas for actions';
    if FSaveStateSaved then
      FStatusLiveLbl.Font.Color := Tok.Accent
    else
      FStatusLiveLbl.Font.Color := Tok.Muted;
  end;
end;

procedure TMangoHudNextUiHelper.SegmentBtnClick(Sender: TObject);
begin
  SelectInspectorLevel(TComponent(Sender).Tag);
end;

procedure TMangoHudNextUiHelper.StatusSegClick(Sender: TObject);
var
  Idx: Integer;
begin
  Idx := TComponent(Sender).Tag;
  if (Idx < 0) or (Idx > 3) then Exit;
  if FStatusSegLbls[Idx].Caption = '' then Exit;
  SelectInspectorLevel(Idx);
end;

procedure TMangoHudNextUiHelper.RestoreThemeBtnClick(Sender: TObject);
begin
  FUpdating := True;
  try
    if Trim(FConfig.ActiveTheme) <> '' then
      SelectTheme(FConfig.ActiveTheme)
    else
      FConfig.SyncDesignerFromLegacy;
  finally
    FUpdating := False;
  end;
  FConfig.DesignerDoc.EnsureNonEmpty;
  FCanvasCtrl.SetDocument(FConfig.DesignerDoc);
  FCanvasCtrl.Select(0, 0, 0, 0);
  CommitDesignerMutation;
end;

procedure TMangoHudNextUiHelper.AppKeyDownHook(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  AC: TControl;
  IsTextEntry, DesignerActive, ThemesActive: Boolean;
begin
  // Ctrl+C/Ctrl+V belong to the canvas while Designer is showing (the
  // previous handler's Ctrl+C would otherwise copy the launch command).
  // Only intercept when the canvas actually handles the key (selection
  // present for copy); otherwise fall through to the previous handler.
  AC := Screen.ActiveControl;
  IsTextEntry := Assigned(AC) and ((AC is TEdit) or (AC is TSpinEdit) or
    (AC is TComboBox) or (AC is TMemo));
  DesignerActive := Assigned(FCanvasCtrl) and Assigned(FDesignerTab) and
    Assigned(FDesignerTab.PageControl) and
    (FDesignerTab.PageControl.ActivePage = FDesignerTab);
  if DesignerActive and (not IsTextEntry) and (Shift = [ssCtrl]) and
     ((Key = Ord('C')) or (Key = Ord('V'))) then
  begin
    if FCanvasCtrl.HandleKeyDown(Key, Shift) then
    begin
      Key := 0;
      Exit;
    end;
  end;

  // Mural keyboard navigation while the Themes tab is showing (desktop
  // mirror of the gamepad spatial navigation; Enter only applies once
  // navigation mode was entered by a directional key).
  ThemesActive := Assigned(FPresetTab) and Assigned(FPresetTab.PageControl) and
    (FPresetTab.PageControl.ActivePage = FPresetTab);
  if ThemesActive and (not IsTextEntry) and (Shift = []) and
     ((Key = VK_UP) or (Key = VK_DOWN) or (Key = VK_LEFT) or
      (Key = VK_RIGHT) or (Key = VK_PRIOR) or (Key = VK_NEXT) or
      (Key = VK_HOME) or (Key = VK_END) or (Key = VK_RETURN)) then
  begin
    if HandleMuralNavKey(Key) then
    begin
      Key := 0;
      Exit;
    end;
  end;

  if Assigned(FPrevAppKeyDown) then
    FPrevAppKeyDown(Sender, Key, Shift);
  if Key = 0 then Exit;
  if not Assigned(FCanvasCtrl) then Exit;
  // Only while the Designer sub-tab is the visible page
  if (FDesignerTab.PageControl.ActivePage <> FDesignerTab) then Exit;
  // Never steal keys from text-entry controls
  AC := Screen.ActiveControl;
  if Assigned(AC) and ((AC is TEdit) or (AC is TSpinEdit) or (AC is TComboBox) or (AC is TMemo)) then
    Exit;
  if (Key = Ord('T')) and (ssCtrl in Shift) then
  begin
    if Assigned(FConfig) and (FConfig.DesignerCanvasTextMode = 1) then
      TextModeBtnClick(FModeLabelsBtn)
    else
      TextModeBtnClick(FModeValuesBtn);
    Key := 0;
    Exit;
  end;
  if FCanvasCtrl.HandleKeyDown(Key, Shift) then
    Key := 0;
end;

procedure TMangoHudNextUiHelper.LayoutDesignerToolbar;
var
  CW, X, LeftEnd, CenterW, CenterX, PalW, InspW, CanvasW: Integer;
  TrackW, RightW, RightStart: Integer;
  Center: array[0..5] of TControl;
  i: Integer;

  function GapBefore(AIdx: Integer): Integer;
  begin
    // Segment-internal join (Fit|Pct) has no gap; groups use 6px.
    if AIdx = 4 then
      Result := 0
    else
      Result := 6;
  end;

begin
  if not Assigned(FToolbarPanel) then Exit;
  CW := FToolbarPanel.ClientWidth;

  // Responsive priorities: steppers first, then the Canvas: label, then the
  // Scale: label. Primary controls (Save, undo/redo, combo, zoom segment,
  // Global Scale trackbar) stay visible.
  if CW > 0 then
  begin
    if Assigned(FZoomOutBtn) then FZoomOutBtn.Visible := CW >= 760;
    if Assigned(FZoomInBtn) then FZoomInBtn.Visible := CW >= 760;
    if Assigned(FCanvasResLbl) then FCanvasResLbl.Visible := CW >= 640;
    if Assigned(FSetScaleLbl) then FSetScaleLbl.Visible := CW >= 820;
  end;

  // Left zone: document + history.
  X := 8;
  if Assigned(FSavePresetBtn) then begin FSavePresetBtn.SetBounds(X, 8, FSavePresetBtn.Width, 26); Inc(X, FSavePresetBtn.Width + 6); end;
  if Assigned(FUndoBtn) then begin FUndoBtn.SetBounds(X, 8, FUndoBtn.Width, 26); Inc(X, FUndoBtn.Width + 6); end;
  if Assigned(FRedoBtn) then begin FRedoBtn.SetBounds(X, 8, FRedoBtn.Width, 26); Inc(X, FRedoBtn.Width + 6); end;
  LeftEnd := X - 6;

  // Right zone: Global Scale slider + percentage readout.
  TrackW := IfThen((CW = 0) or (CW >= 860), 112, 84);
  RightW := TrackW + 4 + 42;
  if Assigned(FSetScaleLbl) and FSetScaleLbl.Visible then
    Inc(RightW, 42 + 4);
  if CW > 0 then
    RightStart := Max(LeftEnd + 12, CW - 10 - RightW)
  else
    RightStart := 680;

  X := RightStart;
  if Assigned(FSetScaleLbl) and FSetScaleLbl.Visible then
  begin
    FSetScaleLbl.SetBounds(X, 8, 42, 26);
    Inc(X, 46);
  end;
  if Assigned(FGlobalScaleTrack) then
  begin
    FGlobalScaleTrack.SetBounds(X, 7, TrackW, 28);
    Inc(X, TrackW + 4);
  end;
  if Assigned(FGlobalScaleValLbl) then
    FGlobalScaleValLbl.SetBounds(X, 8, 42, 26);

  // Center zone: canvas reference + zoom, centered over the canvas area
  // (between palette and inspector; either may be hidden/animating).
  Center[0] := FCanvasResLbl;
  Center[1] := FResCombo;
  Center[2] := FZoomOutBtn;
  Center[3] := FZoomFitBtn;
  Center[4] := FZoomPctBtn;
  Center[5] := FZoomInBtn;
  CenterW := 0;
  for i := 0 to 5 do
    if Assigned(Center[i]) and Center[i].Visible then
    begin
      if CenterW > 0 then Inc(CenterW, GapBefore(i));
      Inc(CenterW, Center[i].Width);
    end;

  PalW := 0;
  if Assigned(FPalettePanel) and FPalettePanel.Visible then
    PalW := FPalettePanel.Width;
  InspW := 0;
  if Assigned(FInspectorPanel) and FInspectorPanel.Visible then
    InspW := FInspectorPanel.Width;
  CanvasW := CW - PalW - InspW;
  if CanvasW < 0 then CanvasW := 0;
  CenterX := PalW + Max(0, (CanvasW - CenterW) div 2);
  if CenterX < LeftEnd + 12 then CenterX := LeftEnd + 12;
  if (CW > 0) and (CenterX + CenterW > RightStart - 12) then
    CenterX := Max(LeftEnd + 12, RightStart - 12 - CenterW);

  X := CenterX;
  for i := 0 to 5 do
    if Assigned(Center[i]) and Center[i].Visible then
    begin
      if X > CenterX then Inc(X, GapBefore(i));
      Center[i].SetBounds(X, 8, Center[i].Width, 26);
      Inc(X, Center[i].Width);
    end;

  LayoutStatusBar;
end;


function TMangoHudNextUiHelper.IsRaplEnergyMissingPermission: Boolean;
const
  TargetFile = '/sys/class/powercap/intel-rapl:0/energy_uj';
var
  FS: TFileStream;
begin
  if FMockRaplPowerState = 0 then Exit(True);
  if FMockRaplPowerState = 1 then Exit(False);
  if not FileExists(TargetFile) then Exit(False);
  try
    FS := TFileStream.Create(TargetFile, fmOpenRead or fmShareDenyNone);
    try
      Result := False;
    finally
      FS.Free;
    end;
  except
    Result := True;
  end;
end;

procedure TMangoHudNextUiHelper.StyleRaplPowerBanner;
var
  BgClr, TextClr, SubTextClr: TColor;
begin
  if not Assigned(FRaplPowerBanner) then Exit;
  if CurrentTheme = tmLight then
  begin
    BgClr      := $00DDF4FF;
    TextClr    := clBlack;
    SubTextClr := $00444444;
  end
  else
  begin
    BgClr      := $001A2433;
    TextClr    := clWhite;
    SubTextClr := $00CCCCCC;
  end;
  FRaplPowerBanner.Color := BgClr;
  if Assigned(FRaplAccentBar) then FRaplAccentBar.Brush.Color := $0000A5FF;
  if Assigned(FRaplTitleLbl) then FRaplTitleLbl.Font.Color := TextClr;
  if Assigned(FRaplDescLbl) then FRaplDescLbl.Font.Color := SubTextClr;
end;

procedure TMangoHudNextUiHelper.UpdateRaplPowerBanner;
begin
  if not Assigned(FRaplPowerBanner) then Exit;
  FRaplPowerBanner.Visible := (not FConfig.DismissRaplPowerBanner) and IsRaplEnergyMissingPermission;
  if FRaplPowerBanner.Visible then
    FRaplPowerBanner.BringToFront;
end;

procedure TMangoHudNextUiHelper.RaplEnableBtnClick(Sender: TObject);
const
  UdevFile = '/etc/udev/rules.d/70-intel-rapl.rules';
var
  Response: Integer;
begin
  Response := MessageDlg(rsMhNextRaplDialogTitle, rsMhNextRaplDialogPrompt,
    mtConfirmation, [mbYes, mbNo, mbCancel], 0);
  if Response = mrYes then
  begin
    ExecuteShellCommand('pkexec sh -c "echo ''ACTION==\"add|change\", SUBSYSTEM==\"powercap\", KERNEL==\"intel-rapl*\", RUN+=\"/bin/chmod o+r /sys/%p/energy_uj\"'' > ' + UdevFile + ' && udevadm control --reload-rules && udevadm trigger"');
    UpdateRaplPowerBanner;
  end
  else if Response = mrNo then
  begin
    ExecuteShellCommand('pkexec sh -c "chmod o+r /sys/class/powercap/intel-rapl:0/energy_uj && ([ -e /sys/class/powercap/intel-rapl:0:0/energy_uj ] && chmod o+r /sys/class/powercap/intel-rapl:0:0/energy_uj || true)"');
    UpdateRaplPowerBanner;
  end;
end;

procedure TMangoHudNextUiHelper.RaplDismissBtnClick(Sender: TObject);
begin
  FConfig.DismissRaplPowerBanner := True;
  SaveConfig;
  UpdateRaplPowerBanner;
end;

function TMangoHudNextUiHelper.MuralSectionOf(ATheme: TMangoHudNextTheme): string;
begin
  if not Assigned(ATheme) then Exit('minimal');
  if ATheme.IsUserTheme then Exit('user');
  if LowerCase(Trim(ATheme.Category)) = 'horizontal' then Exit('horizontal');
  if LowerCase(Trim(ATheme.Category)) = 'vertical' then Exit('vertical');
  Result := 'minimal';
end;

function TMangoHudNextUiHelper.MuralIsActive(ATheme: TMangoHudNextTheme): Boolean;
var
  ActiveId: string;
begin
  Result := False;
  if not Assigned(ATheme) then Exit;
  ActiveId := Trim(FConfig.ActiveTheme);
  if (ActiveId = '') or SameText(ActiveId, STOCK_THEME_ID) then
    ActiveId := STOCK_BASIC_THEME_ID;
  Result := SameText(ActiveId, ATheme.Id);
end;

procedure TMangoHudNextUiHelper.ClearMuralCards;
var
  i: Integer;
begin
  if Assigned(FMuralAnimTimer) then
    FMuralAnimTimer.Enabled := False;
  FHoveredPresetCard := nil;
  for i := 0 to High(FMuralCards) do
    if Assigned(FMuralCards[i].Panel) then FMuralCards[i].Panel.Free;
  SetLength(FMuralCards, 0);
  for i := 0 to High(FMuralHeaders) do
    if Assigned(FMuralHeaders[i].Lbl) then FMuralHeaders[i].Lbl.Free;
  SetLength(FMuralHeaders, 0);
  FMuralVisibleCount := 0;
end;

procedure TMangoHudNextUiHelper.UpdateMuralActiveState;
var
  i: Integer;
  Theme: TMangoHudNextTheme;
begin
  for i := 0 to High(FMuralCards) do
  begin
    Theme := FMuralCards[i].Theme;
    if Assigned(Theme) and Assigned(FMuralCards[i].NameLbl) then
    begin
      if MuralIsActive(Theme) then
        FMuralCards[i].NameLbl.Caption := Theme.Name + '  ● ' + rsMhThemesActive
      else
        FMuralCards[i].NameLbl.Caption := Theme.Name;
    end;
  end;
  InvalidateMuralCards;
end;

procedure TMangoHudNextUiHelper.RebuildMural;
const
  SECTIONS: array[0..3] of string = ('user', 'vertical', 'horizontal', 'minimal');
var
  i, Idx, s: Integer;
  Theme: TMangoHudNextTheme;
  Meta, SrcPart: string;
  Card: TPanel;
  Img: TImage;
  NameLbl, MetaLbl, ScaleLbl: TLabel;
  ScaleDownBtn, ScaleUpBtn: TBitBtn;
  SecLbl: TLabel;
  SecCaps: array[0..3] of string;
begin
  if not Assigned(FPresetsWrapper) or not Assigned(FThemeRegistry) then Exit;
  ClearMuralCards;

  SecCaps[0] := rsMhThemesCatUser;
  SecCaps[1] := rsMhThemesCatVertical;
  SecCaps[2] := rsMhThemesCatHorizontal;
  SecCaps[3] := rsMhThemesCatMinimal;

  Idx := 0;
  for i := 0 to FThemeRegistry.Count - 1 do
  begin
    Theme := FThemeRegistry.GetTheme(i);
    if not Assigned(Theme) then Continue;

    SetLength(FMuralCards, Idx + 1);
    FMuralCards[Idx].Theme := Theme;
    FMuralCards[Idx].Section := MuralSectionOf(Theme);
    FMuralCards[Idx].IsMatched := False;
    FMuralCards[Idx].WasVisible := False;
    FMuralCards[Idx].FromLeft := 0;
    FMuralCards[Idx].FromTop := 0;
    FMuralCards[Idx].ToLeft := 0;
    FMuralCards[Idx].ToTop := 0;
    FMuralCards[Idx].ToW := 240;
    FMuralCards[Idx].ToH := 180;
    FMuralCards[Idx].StaggerIdx := 0;

    Card := TPanel.Create(FPresetsWrapper);
    Card.Parent := FPresetsWrapper;
    Card.Visible := False;
    Card.BevelOuter := bvNone;
    Card.BorderStyle := bsNone;
    Card.Caption := '';
    Card.Tag := 5000 + Idx;
    Card.Cursor := crHandPoint;
    Card.ShowHint := True;
    Card.Hint := Trim(Theme.Description);
    if Card.Hint = '' then Card.Hint := Theme.Name;
    Card.OnPaint := @MuralCardPaint;
    Card.OnClick := @MuralCardClick;
    Card.OnMouseEnter := @PresetCardMouseEnter;
    Card.OnMouseLeave := @PresetCardMouseLeave;
    FMuralCards[Idx].Panel := Card;

    Img := TImage.Create(Card);
    Img.Parent := Card;
    Img.Stretch := True;
    Img.Proportional := True;
    Img.Center := True;
    Img.Tag := 5000 + Idx;
    Img.OnClick := @MuralCardClick;
    Img.OnMouseEnter := @PresetCardMouseEnter;
    Img.OnMouseLeave := @PresetCardMouseLeave;
    if (Theme.PreviewPath <> '') and FileExists(Theme.PreviewPath) then
      try
        Img.Picture.LoadFromFile(Theme.PreviewPath);
      except
        Img.Picture.Clear;
      end;
    FMuralCards[Idx].Img := Img;

    NameLbl := TLabel.Create(Card);
    NameLbl.Parent := Card;
    NameLbl.Caption := Theme.Name;
    if MuralIsActive(Theme) then
      NameLbl.Caption := NameLbl.Caption + '  ● ' + rsMhThemesActive;
    NameLbl.ShowAccelChar := False;
    NameLbl.AutoSize := False;
    NameLbl.Font.Size := 10;
    NameLbl.Font.Style := [fsBold];
    NameLbl.Transparent := True;
    NameLbl.Tag := 5000 + Idx;
    NameLbl.OnClick := @MuralCardClick;
    NameLbl.OnMouseEnter := @PresetCardMouseEnter;
    NameLbl.OnMouseLeave := @PresetCardMouseLeave;
    FMuralCards[Idx].NameLbl := NameLbl;

    MetaLbl := TLabel.Create(Card);
    MetaLbl.Parent := Card;
    if Trim(Theme.Author) <> '' then Meta := 'by ' + Theme.Author
    else Meta := Theme.Name;
    if Theme.IsUserTheme then SrcPart := rsMhThemesCatUser
    else SrcPart := rsMhThemesBuiltin;
    Meta := Format(rsMhThemesMeta, [Meta,
      CapitalizeWord(Theme.Category), SrcPart]);
    MetaLbl.Caption := Meta;
    MetaLbl.ShowAccelChar := False;
    MetaLbl.AutoSize := False;
    MetaLbl.Font.Size := 8;
    MetaLbl.Transparent := True;
    MetaLbl.Tag := 5000 + Idx;
    MetaLbl.OnClick := @MuralCardClick;
    MetaLbl.OnMouseEnter := @PresetCardMouseEnter;
    MetaLbl.OnMouseLeave := @PresetCardMouseLeave;
    FMuralCards[Idx].MetaLbl := MetaLbl;

    ScaleDownBtn := TBitBtn.Create(Card);
    ScaleDownBtn.Parent := Card;
    ScaleDownBtn.Caption := '-';
    ScaleDownBtn.Tag := 7000 + Idx;
    ScaleDownBtn.Hint := 'Decrease HUD scale (-25%)';
    ScaleDownBtn.ShowHint := True;
    ScaleDownBtn.Cursor := crHandPoint;
    ScaleDownBtn.OnClick := @MuralScaleBtnClick;
    ScaleDownBtn.OnMouseWheel := @MuralMouseWheel;
    FMuralCards[Idx].ScaleDownBtn := ScaleDownBtn;

    ScaleLbl := TLabel.Create(Card);
    ScaleLbl.Parent := Card;
    ScaleLbl.Caption := IntToStr(EnsureRange(FConfig.GlobalScalePercent, 50, 200)) + '%';
    ScaleLbl.Alignment := taCenter;
    ScaleLbl.Layout := tlCenter;
    ScaleLbl.AutoSize := False;
    ScaleLbl.Transparent := True;
    ScaleLbl.ShowAccelChar := False;
    ScaleLbl.Font.Size := 8;
    ScaleLbl.Font.Style := [fsBold];
    ScaleLbl.OnMouseWheel := @MuralMouseWheel;
    FMuralCards[Idx].ScaleLbl := ScaleLbl;

    ScaleUpBtn := TBitBtn.Create(Card);
    ScaleUpBtn.Parent := Card;
    ScaleUpBtn.Caption := '+';
    ScaleUpBtn.Tag := 8000 + Idx;
    ScaleUpBtn.Hint := 'Increase HUD scale (+25%)';
    ScaleUpBtn.ShowHint := True;
    ScaleUpBtn.Cursor := crHandPoint;
    ScaleUpBtn.OnClick := @MuralScaleBtnClick;
    ScaleUpBtn.OnMouseWheel := @MuralMouseWheel;
    FMuralCards[Idx].ScaleUpBtn := ScaleUpBtn;

    Card.OnMouseWheel := @MuralMouseWheel;
    Img.OnMouseWheel := @MuralMouseWheel;
    NameLbl.OnMouseWheel := @MuralMouseWheel;
    MetaLbl.OnMouseWheel := @MuralMouseWheel;

    Inc(Idx);
  end;

  SetLength(FMuralHeaders, Length(SECTIONS));
  for s := 0 to High(SECTIONS) do
  begin
    SecLbl := TLabel.Create(FPresetsWrapper);
    SecLbl.Parent := FPresetsWrapper;
    SecLbl.Caption := SecCaps[s];
    SecLbl.ShowAccelChar := False;
    SecLbl.AutoSize := False;
    SecLbl.Font.Size := 10;
    SecLbl.Font.Style := [fsBold];
    SecLbl.Transparent := True;
    SecLbl.Visible := False;
    FMuralHeaders[s].Section := SECTIONS[s];
    FMuralHeaders[s].BaseCaption := SecCaps[s];
    FMuralHeaders[s].Lbl := SecLbl;
  end;

  ApplyMuralFilter(False);
end;

procedure TMangoHudNextUiHelper.ApplyMuralFilter(AAnimate: Boolean);
var
  i, s, Cnt, EnterIdx: Integer;
  Q: string;
  Theme: TMangoHudNextTheme;
  DoAnim: Boolean;
begin
  if not Assigned(FPresetsWrapper) then Exit;

  if Assigned(FMuralAnimTimer) then
    FMuralAnimTimer.Enabled := False;

  Q := '';
  if Assigned(FMuralSearchEdit) then Q := FMuralSearchEdit.Text;

  FMuralVisibleCount := 0;
  for i := 0 to High(FMuralCards) do
  begin
    if Assigned(FMuralCards[i].Panel) then
    begin
      FMuralCards[i].WasVisible := FMuralCards[i].Panel.Visible;
      FMuralCards[i].FromLeft := FMuralCards[i].Panel.Left;
      FMuralCards[i].FromTop := FMuralCards[i].Panel.Top;
    end
    else
    begin
      FMuralCards[i].WasVisible := False;
      FMuralCards[i].FromLeft := 0;
      FMuralCards[i].FromTop := 0;
    end;

    Theme := FMuralCards[i].Theme;
    FMuralCards[i].IsMatched := Assigned(Theme) and Theme.MatchesQuery(Q, FMuralFilter);
    if FMuralCards[i].IsMatched then
      Inc(FMuralVisibleCount);
  end;

  for s := 0 to High(FMuralHeaders) do
  begin
    Cnt := 0;
    for i := 0 to High(FMuralCards) do
      if FMuralCards[i].IsMatched and (FMuralCards[i].Section = FMuralHeaders[s].Section) then
        Inc(Cnt);
    if Assigned(FMuralHeaders[s].Lbl) then
    begin
      FMuralHeaders[s].Lbl.Visible := (Cnt > 0);
      if Cnt > 0 then
        FMuralHeaders[s].Lbl.Caption := FMuralHeaders[s].BaseCaption + ' · ' + IntToStr(Cnt);
    end;
  end;

  if Assigned(FMuralEmptyLbl) then
    FMuralEmptyLbl.Visible := (FMuralVisibleCount = 0);

  LayoutMural(0, 16);

  DoAnim := AAnimate and (GetEnvironmentVariable('GOVERLAY_TEST') <> '1') and
            Assigned(FMuralAnimTimer) and Assigned(FPresetTab) and FPresetTab.Showing;

  if DoAnim then
  begin
    EnterIdx := 0;
    {$IFDEF LCLqt6}
    if Assigned(FPresetsWrapper) and FPresetsWrapper.HandleAllocated then
      QWidget_setUpdatesEnabled(TQtWidget(FPresetsWrapper.Handle).Widget, False);
    try
    {$ENDIF}
      for i := 0 to High(FMuralCards) do
      begin
        if not Assigned(FMuralCards[i].Panel) then Continue;
        if not FMuralCards[i].IsMatched then
          FMuralCards[i].Panel.Visible := False
        else if not FMuralCards[i].WasVisible then
        begin
          FMuralCards[i].StaggerIdx := Min(4, EnterIdx);
          Inc(EnterIdx);
          FMuralCards[i].FromLeft := FMuralCards[i].ToLeft;
          FMuralCards[i].FromTop := FMuralCards[i].ToTop + 16;
          FMuralCards[i].Panel.SetBounds(FMuralCards[i].FromLeft, FMuralCards[i].FromTop,
            FMuralCards[i].ToW, FMuralCards[i].ToH);
          FMuralCards[i].Panel.Visible := True;
        end
        else
        begin
          FMuralCards[i].StaggerIdx := 0;
          FMuralCards[i].Panel.SetBounds(FMuralCards[i].FromLeft, FMuralCards[i].FromTop,
            FMuralCards[i].ToW, FMuralCards[i].ToH);
          FMuralCards[i].Panel.Visible := True;
        end;
      end;
    {$IFDEF LCLqt6}
    finally
      if Assigned(FPresetsWrapper) and FPresetsWrapper.HandleAllocated then
        QWidget_setUpdatesEnabled(TQtWidget(FPresetsWrapper.Handle).Widget, True);
    end;
    {$ENDIF}
    FMuralAnimStart := 0;
    FMuralAnimTimer.Enabled := True;
  end
  else
  begin
    {$IFDEF LCLqt6}
    if Assigned(FPresetsWrapper) and FPresetsWrapper.HandleAllocated then
      QWidget_setUpdatesEnabled(TQtWidget(FPresetsWrapper.Handle).Widget, False);
    try
    {$ENDIF}
      for i := 0 to High(FMuralCards) do
        if Assigned(FMuralCards[i].Panel) then
        begin
          FMuralCards[i].Panel.Visible := FMuralCards[i].IsMatched;
          if FMuralCards[i].IsMatched then
            FMuralCards[i].Panel.SetBounds(FMuralCards[i].ToLeft, FMuralCards[i].ToTop,
              FMuralCards[i].ToW, FMuralCards[i].ToH);
        end;
    {$IFDEF LCLqt6}
    finally
      if Assigned(FPresetsWrapper) and FPresetsWrapper.HandleAllocated then
        QWidget_setUpdatesEnabled(TQtWidget(FPresetsWrapper.Handle).Widget, True);
    end;
    {$ENDIF}
  end;

  if FMuralNavActive and (not MuralFocusIsVisible) then
    ClearMuralNavMode;
  UpdatePresetCardStyles;
end;

function TMangoHudNextUiHelper.IsMuralAnimating: Boolean;
begin
  Result := Assigned(FMuralAnimTimer) and FMuralAnimTimer.Enabled;
end;

procedure TMangoHudNextUiHelper.CancelMuralAnim;
var
  i: Integer;
begin
  if (not Assigned(FMuralAnimTimer)) or (not FMuralAnimTimer.Enabled) then Exit;
  FMuralAnimTimer.Enabled := False;
  FMuralAnimStart := 0;
  for i := 0 to High(FMuralCards) do
    if Assigned(FMuralCards[i].Panel) and FMuralCards[i].IsMatched then
      FMuralCards[i].Panel.SetBounds(FMuralCards[i].ToLeft, FMuralCards[i].ToTop,
        FMuralCards[i].ToW, FMuralCards[i].ToH);
end;

procedure TMangoHudNextUiHelper.PlayMuralEntrance;
var
  i: Integer;
begin
  CancelMuralAnim;
  if not Assigned(FPresetsWrapper) then Exit;
  if (GetEnvironmentVariable('GOVERLAY_TEST') = '1') or
     (not Assigned(FPresetTab)) or (not FPresetTab.Showing) then
  begin
    ApplyMuralFilter(False);
    Exit;
  end;
  // Mark matched cards as not-yet-visible so ApplyMuralFilter runs the
  // staggered 16px rise-in entrance on FMuralAnimTimer (single timer).
  for i := 0 to High(FMuralCards) do
    if Assigned(FMuralCards[i].Panel) and FMuralCards[i].IsMatched then
      FMuralCards[i].Panel.Visible := False;
  ApplyMuralFilter(True);
end;

procedure TMangoHudNextUiHelper.MuralAnimTick(Sender: TObject);
const
  ANIM_MS = 180;
  STAGGER_MS = 15;
var
  i, LocalElapsed, CurX, CurY: Integer;
  Elapsed: QWord;
  T, Ease: Double;
  AllDone: Boolean;
begin
  if not Assigned(FMuralAnimTimer) then Exit;
  if FMuralAnimStart = 0 then
  begin
    FMuralAnimStart := GetTickCount64;
    Exit;
  end;
  Elapsed := GetTickCount64 - FMuralAnimStart;
  AllDone := True;

  {$IFDEF LCLqt6}
  if Assigned(FPresetsWrapper) and FPresetsWrapper.HandleAllocated then
    QWidget_setUpdatesEnabled(TQtWidget(FPresetsWrapper.Handle).Widget, False);
  try
  {$ENDIF}
    for i := 0 to High(FMuralCards) do
    begin
      if (not FMuralCards[i].IsMatched) or (not Assigned(FMuralCards[i].Panel)) then Continue;
      if not FMuralCards[i].WasVisible then
        LocalElapsed := Max(0, Integer(Elapsed) - FMuralCards[i].StaggerIdx * STAGGER_MS)
      else
        LocalElapsed := Integer(Elapsed);

      if LocalElapsed < ANIM_MS then
      begin
        AllDone := False;
        T := LocalElapsed / ANIM_MS;
        Ease := 1.0 - Power(1.0 - T, 3);
        CurX := Round(FMuralCards[i].FromLeft + (FMuralCards[i].ToLeft - FMuralCards[i].FromLeft) * Ease);
        CurY := Round(FMuralCards[i].FromTop + (FMuralCards[i].ToTop - FMuralCards[i].FromTop) * Ease);
        FMuralCards[i].Panel.SetBounds(CurX, CurY, FMuralCards[i].ToW, FMuralCards[i].ToH);
      end
      else
        FMuralCards[i].Panel.SetBounds(FMuralCards[i].ToLeft, FMuralCards[i].ToTop,
          FMuralCards[i].ToW, FMuralCards[i].ToH);
    end;
  {$IFDEF LCLqt6}
  finally
    if Assigned(FPresetsWrapper) and FPresetsWrapper.HandleAllocated then
      QWidget_setUpdatesEnabled(TQtWidget(FPresetsWrapper.Handle).Widget, True);
  end;
  {$ENDIF}

  if AllDone then
  begin
    FMuralAnimTimer.Enabled := False;
    FMuralAnimStart := 0;
  end;
end;

procedure TMangoHudNextUiHelper.LayoutMural(AGridW, ATopPad: Integer);
const
  MURAL_GAP = 14;
  MURAL_HDR_H = 24;
  MURAL_SEC_GAP = 18;
  SECTIONS: array[0..3] of string = ('user', 'vertical', 'horizontal', 'minimal');
var
  i, s, ViewW, GridW, Y, Cols, CardW, PrevH, CardH, X, CW, SearchW: Integer;
  MaxScrollPos: Integer;
  Col: Integer;
  HasSection: Boolean;
  HdrLbl: TLabel;
begin
  if not Assigned(FPresetsWrapper) then Exit;
  FPresetsWrapper.DisableAutoSizing;
  {$IFDEF LCLqt6}
  if FPresetsWrapper.HandleAllocated then
    QWidget_setUpdatesEnabled(TQtWidget(FPresetsWrapper.Handle).Widget, False);
  {$ENDIF}
  try
  if Assigned(FPresetsScrollBox) and (FPresetsScrollBox.ClientWidth > 100) then
    ViewW := FPresetsScrollBox.ClientWidth
  else
    ViewW := PRESET_WRAPPER_W + 2 * PRESET_OUTER_PAD;
  if AGridW > 0 then
    GridW := AGridW
  else
    GridW := Max(680, ViewW - 2 * PRESET_OUTER_PAD);

  // Single toolbar row: search flexes to fill the space left by the
  // fixed chips (4*84) and the right-aligned master toggle.
  if Assigned(FMuralToolbar) and Assigned(FMuralSearchEdit) then
  begin
    if Assigned(FMasterToggle) then
    begin
      CW := Max(44, FMasterToggle.GetOptimalWidth);
      SearchW := Max(120, FMuralToolbar.ClientWidth - 360 - CW - 16);
      FMasterToggle.SetBounds(FMuralToolbar.ClientWidth - 12 - CW, 12, CW, 22);
    end
    else
      SearchW := Max(140, FMuralToolbar.ClientWidth - 360);
    FMuralSearchEdit.SetBounds(12, 9, SearchW, 28);
    for i := 0 to 3 do
      if Assigned(FMuralChips[i]) then
        FMuralChips[i].Left := 12 + SearchW + 8 + i * 84;
  end;

  Y := ATopPad;
  Cols := Max(1, Min(4, (GridW + MURAL_GAP) div (240 + MURAL_GAP)));
  CardW := (GridW - (Cols - 1) * MURAL_GAP) div Cols;

  for s := 0 to High(SECTIONS) do
  begin
    HasSection := False;
    HdrLbl := nil;
    for i := 0 to High(FMuralHeaders) do
      if FMuralHeaders[i].Section = SECTIONS[s] then
      begin
        HdrLbl := FMuralHeaders[i].Lbl;
        Break;
      end;
    for i := 0 to High(FMuralCards) do
      if FMuralCards[i].IsMatched and (FMuralCards[i].Section = SECTIONS[s]) then
      begin
        HasSection := True;
        Break;
      end;
    if not HasSection then Continue;
    if Assigned(HdrLbl) then HdrLbl.SetBounds(0, Y, GridW, 20);
    Y := Y + MURAL_HDR_H;
    // Section-aware preview height: horizontal strips are wide and short,
    // vertical stacks are tall; stock/user use medium height.
    if SECTIONS[s] = 'horizontal' then
      PrevH := Max(56, Min(104, CardW div 5))
    else if SECTIONS[s] = 'vertical' then
      PrevH := Max(150, Min(230, (CardW * 9) div 10))
    else
      PrevH := Max(96, Min(168, (CardW * 9) div 16));
    CardH := PrevH + 62;
    Col := 0;
    X := 0;
    for i := 0 to High(FMuralCards) do
    begin
      if (not FMuralCards[i].IsMatched) or (FMuralCards[i].Section <> SECTIONS[s]) then Continue;
      if Col = Cols - 1 then CW := GridW - X else CW := CardW;
      FMuralCards[i].ToLeft := X;
      FMuralCards[i].ToTop := Y;
      FMuralCards[i].ToW := CW;
      FMuralCards[i].ToH := CardH;
      if (not Assigned(FMuralAnimTimer)) or (not FMuralAnimTimer.Enabled) then
      begin
        if Assigned(FMuralCards[i].Panel) then
          FMuralCards[i].Panel.SetBounds(X, Y, CW, CardH);
      end;
      if Assigned(FMuralCards[i].Img) then
        FMuralCards[i].Img.SetBounds(6, 6, Max(10, CW - 12), PrevH);
      if Assigned(FMuralCards[i].NameLbl) then
        FMuralCards[i].NameLbl.SetBounds(10, PrevH + 9, Max(10, CW - 98), 18);
      if Assigned(FMuralCards[i].MetaLbl) then
        FMuralCards[i].MetaLbl.SetBounds(10, PrevH + 29, Max(10, CW - 20), 16);
      if Assigned(FMuralCards[i].ScaleDownBtn) then
        FMuralCards[i].ScaleDownBtn.SetBounds(Max(10, CW - 86), PrevH + 9, 20, 18);
      if Assigned(FMuralCards[i].ScaleLbl) then
        FMuralCards[i].ScaleLbl.SetBounds(Max(10, CW - 66), PrevH + 9, 36, 18);
      if Assigned(FMuralCards[i].ScaleUpBtn) then
        FMuralCards[i].ScaleUpBtn.SetBounds(Max(10, CW - 30), PrevH + 9, 20, 18);
      Inc(Col);
      X := X + CW + MURAL_GAP;
      if Col >= Cols then
      begin
        Col := 0;
        X := 0;
        Y := Y + CardH + MURAL_GAP;
      end;
    end;
    if Col > 0 then Y := Y + CardH + MURAL_GAP;
    Y := Y + MURAL_SEC_GAP;
  end;

  if Assigned(FMuralEmptyLbl) and FMuralEmptyLbl.Visible then
  begin
    FMuralEmptyLbl.SetBounds(0, Y, GridW, 24);
    Y := Y + 24;
  end;

  FPresetsWrapper.SetBounds(PRESET_OUTER_PAD, 0, GridW,
    Max(Y + 16, FPresetTab.ClientHeight));

  // Always-visible scrollbar with proportional thumb, synced to the real
  // content height on every layout pass.
  if Assigned(FPresetsScrollBox) then
  begin
    FPresetsScrollBox.VertScrollBar.Range := Max(0, FPresetsWrapper.Height);
    FPresetsScrollBox.VertScrollBar.Page :=
      Max(1, Min(32767, FPresetsScrollBox.ClientHeight));
    FPresetsScrollBox.VertScrollBar.Visible :=
      FPresetsWrapper.Height > FPresetsScrollBox.ClientHeight + 4;
    MaxScrollPos := Max(0, FPresetsWrapper.Height -
      FPresetsScrollBox.ClientHeight);
    if FPresetsScrollBox.VertScrollBar.Position > MaxScrollPos then
      FPresetsScrollBox.VertScrollBar.Position := MaxScrollPos;
  end;
  finally
    {$IFDEF LCLqt6}
    if FPresetsWrapper.HandleAllocated then
      QWidget_setUpdatesEnabled(TQtWidget(FPresetsWrapper.Handle).Widget, True);
    {$ENDIF}
    FPresetsWrapper.EnableAutoSizing;
  end;
end;

procedure TMangoHudNextUiHelper.DrawMuralMatte(P: TPanel; const R: TRect);
begin
  if (R.Right <= R.Left) or (R.Bottom <= R.Top) then Exit;
  if CurrentTheme = tmLight then
  begin
    P.Canvas.Brush.Color := RGBToColor(226, 232, 240);
    P.Canvas.Pen.Color := RGBToColor(180, 195, 215);
  end
  else
  begin
    P.Canvas.Brush.Color := RGBToColor(5, 7, 10);
    P.Canvas.Pen.Color := RGBToColor(35, 42, 61);
  end;
  P.Canvas.Brush.Style := bsSolid;
  P.Canvas.FillRect(R);
  P.Canvas.Brush.Style := bsClear;
  P.Canvas.Pen.Width := 1;
  P.Canvas.Rectangle(R);
  P.Canvas.Brush.Style := bsSolid;
end;

procedure TMangoHudNextUiHelper.MuralCardPaint(Sender: TObject);
var
  Idx: Integer;
  Theme: TMangoHudNextTheme;
  P: TPanel;
begin
  if not (Sender is TPanel) then Exit;
  P := TPanel(Sender);
  Idx := P.Tag - 5000;
  Theme := nil;
  if (Idx >= 0) and (Idx <= High(FMuralCards)) then
    Theme := FMuralCards[Idx].Theme;
  DrawCardChrome(P, MuralIsActive(Theme), FHoveredPresetCard = P, True, False);
  if (Idx >= 0) and (Idx <= High(FMuralCards)) and
     Assigned(FMuralCards[Idx].Img) then
    DrawMuralMatte(P, FMuralCards[Idx].Img.BoundsRect);
  if FMuralNavActive and Assigned(Theme) and
     SameText(Theme.Id, FMuralFocusThemeId) then
  begin
    P.Canvas.Brush.Style := bsClear;
    P.Canvas.Pen.Color := RGBToColor(250, 204, 21);
    P.Canvas.Pen.Width := 3;
    P.Canvas.Rectangle(Rect(2, 2, P.Width - 3, P.Height - 3));
    P.Canvas.Pen.Width := 1;
    P.Canvas.Brush.Style := bsSolid;
  end;
end;

function TMangoHudNextUiHelper.HandleCustomWheel(AControl: TControl;
  ADeltaX, ADeltaY: Integer): Boolean;
var
  NewPos, MaxPos, Delta: Integer;
begin
  Result := True;
  if not Assigned(FPresetsScrollBox) then
    Exit(False);
  Delta := ADeltaY;
  if Delta = 0 then
    Delta := ADeltaX;
  MaxPos := Max(0, FPresetsScrollBox.VertScrollBar.Range -
    FPresetsScrollBox.VertScrollBar.Page);
  NewPos := ScrollPositionAfterWheel(
    FPresetsScrollBox.VertScrollBar.Position, Delta, MaxPos);
  if NewPos <> FPresetsScrollBox.VertScrollBar.Position then
    FPresetsScrollBox.VertScrollBar.Position := NewPos;
  ClearMuralNavMode;
end;

procedure TMangoHudNextUiHelper.MuralMouseWheel(Sender: TObject;
  Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
var
  NewPos, MaxPos, Pixels: Integer;
begin
  Handled := False;
  if not Assigned(FPresetsScrollBox) then Exit;
  Pixels := WheelDeltaToPixels(WheelDelta);
  MaxPos := Max(0, FPresetsScrollBox.VertScrollBar.Range -
    FPresetsScrollBox.VertScrollBar.Page);
  NewPos := ScrollPositionAfterWheel(
    FPresetsScrollBox.VertScrollBar.Position, Pixels, MaxPos);
  if NewPos <> FPresetsScrollBox.VertScrollBar.Position then
    FPresetsScrollBox.VertScrollBar.Position := NewPos;
  ClearMuralNavMode;
  Handled := True;
end;

procedure TMangoHudNextUiHelper.MuralMouseWheelPublic(Sender: TObject;
  Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
begin
  MuralMouseWheel(Sender, Shift, WheelDelta, MousePos, Handled);
end;

function TMangoHudNextUiHelper.GetMuralCardPanel(const AThemeId: string): TPanel;
var
  Idx: Integer;
begin
  Result := nil;
  Idx := MuralCardIndexOfTheme(AThemeId);
  if Idx >= 0 then Result := FMuralCards[Idx].Panel;
end;

procedure TMangoHudNextUiHelper.UpdateMuralHintVis;
begin
  if Assigned(FMuralHintPanel) then
    FMuralHintPanel.Visible := FMuralNavActive;
end;

procedure TMangoHudNextUiHelper.InvalidateMuralCards;
var
  i: Integer;
begin
  for i := 0 to High(FMuralCards) do
    if Assigned(FMuralCards[i].Panel) then FMuralCards[i].Panel.Invalidate;
end;

procedure TMangoHudNextUiHelper.ClearMuralNavMode;
begin
  if not FMuralNavActive then Exit;
  FMuralNavActive := False;
  UpdateMuralHintVis;
  InvalidateMuralCards;
end;

procedure TMangoHudNextUiHelper.ScrollMuralToRect(const ARect: TRect);
var
  SB: TControlScrollBar;
  MaxPos: Integer;
begin
  if not Assigned(FPresetsScrollBox) then Exit;
  SB := FPresetsScrollBox.VertScrollBar;
  if ARect.Top < SB.Position then
    SB.Position := ARect.Top
  else if ARect.Bottom > SB.Position + SB.Page then
    SB.Position := ARect.Bottom - SB.Page;
  MaxPos := Max(0, SB.Range - SB.Page);
  if SB.Position > MaxPos then SB.Position := MaxPos;
  if SB.Position < 0 then SB.Position := 0;
end;

function TMangoHudNextUiHelper.MuralFocusIsVisible: Boolean;
var
  i: Integer;
begin
  Result := False;
  if FMuralFocusThemeId = '' then Exit;
  for i := 0 to High(FMuralCards) do
    if FMuralCards[i].IsMatched and Assigned(FMuralCards[i].Theme) and
       SameText(FMuralCards[i].Theme.Id, FMuralFocusThemeId) then
      Exit(True);
end;

procedure TMangoHudNextUiHelper.MoveMuralFocus(ADir: Integer);
type
  TEntry = record
    Id: string;
    R: TRect;
  end;
var
  Entries: array of TEntry;
  i, Cur, Best, BestScore, Cx, Cy, Nx, Ny, Score: Integer;
  SeedId: string;

  procedure AddEntry(const AId: string; const AR: TRect);
  begin
    SetLength(Entries, Length(Entries) + 1);
    Entries[High(Entries)].Id := AId;
    Entries[High(Entries)].R := AR;
  end;

begin
  SetLength(Entries, 0);
  for i := 0 to High(FMuralCards) do
    if FMuralCards[i].IsMatched and Assigned(FMuralCards[i].Panel) and Assigned(FMuralCards[i].Theme) then
      AddEntry(FMuralCards[i].Theme.Id, FMuralCards[i].Panel.BoundsRect);
  if Length(Entries) = 0 then Exit;

  Cur := -1;
  for i := 0 to High(Entries) do
    if SameText(Entries[i].Id, FMuralFocusThemeId) then
    begin
      Cur := i;
      Break;
    end;
  if Cur < 0 then
  begin
    SeedId := Trim(FConfig.ActiveTheme);
    if (SeedId = '') or SameText(SeedId, STOCK_THEME_ID) then
      SeedId := STOCK_BASIC_THEME_ID;
    for i := 0 to High(Entries) do
      if SameText(Entries[i].Id, SeedId) then
      begin
        Cur := i;
        Break;
      end;
    if Cur < 0 then Cur := 0;
    FMuralFocusThemeId := Entries[Cur].Id;
  end;

  if ADir = 4 then
    Cur := 0
  else if ADir = 5 then
    Cur := High(Entries)
  else
  begin
    Cx := (Entries[Cur].R.Left + Entries[Cur].R.Right) div 2;
    Cy := (Entries[Cur].R.Top + Entries[Cur].R.Bottom) div 2;
    Best := -1;
    BestScore := High(Integer);
    for i := 0 to High(Entries) do
    begin
      if i = Cur then Continue;
      Nx := (Entries[i].R.Left + Entries[i].R.Right) div 2;
      Ny := (Entries[i].R.Top + Entries[i].R.Bottom) div 2;
      Score := -1;
      case ADir of
        0: if Ny < Cy - 4 then Score := (Cy - Ny) + 2 * Abs(Nx - Cx);
        1: if Ny > Cy + 4 then Score := (Ny - Cy) + 2 * Abs(Nx - Cx);
        2: if Nx < Cx - 4 then Score := (Cx - Nx) + 2 * Abs(Ny - Cy);
        3: if Nx > Cx + 4 then Score := (Nx - Cx) + 2 * Abs(Ny - Cy);
      end;
      if (Score >= 0) and (Score < BestScore) then
      begin
        BestScore := Score;
        Best := i;
      end;
    end;
    if Best >= 0 then Cur := Best;
  end;

  FMuralFocusThemeId := Entries[Cur].Id;
  FMuralNavActive := True;
  UpdateMuralHintVis;
  InvalidateMuralCards;
  ScrollMuralToRect(Entries[Cur].R);
end;

procedure TMangoHudNextUiHelper.ApplyMuralFocus;
begin
  if FMuralFocusThemeId = '' then MoveMuralFocus(4);
  if FMuralFocusThemeId = '' then Exit;
  MuralClickThemeCard(FMuralFocusThemeId);
end;

function TMangoHudNextUiHelper.HandleMuralNavKey(AKey: Word): Boolean;
var
  SB: TControlScrollBar;
  MaxPos: Integer;
begin
  Result := False;
  if not Assigned(FPresetsWrapper) then Exit;
  case AKey of
    VK_UP: MoveMuralFocus(0);
    VK_DOWN: MoveMuralFocus(1);
    VK_LEFT: MoveMuralFocus(2);
    VK_RIGHT: MoveMuralFocus(3);
    VK_HOME: MoveMuralFocus(4);
    VK_END: MoveMuralFocus(5);
    VK_PRIOR, VK_NEXT:
      begin
        if not Assigned(FPresetsScrollBox) then Exit;
        SB := FPresetsScrollBox.VertScrollBar;
        MaxPos := Max(0, SB.Range - SB.Page);
        if AKey = VK_NEXT then
          SB.Position := Min(MaxPos, SB.Position + (SB.Page * 9) div 10)
        else
          SB.Position := Max(0, SB.Position - (SB.Page * 9) div 10);
        FMuralNavActive := True;
        UpdateMuralHintVis;
      end;
    VK_RETURN:
      begin
        if not FMuralNavActive then Exit;
        ApplyMuralFocus;
      end;
  else
    Exit;
  end;
  Result := True;
end;

procedure TMangoHudNextUiHelper.MuralCardClick(Sender: TObject);
var
  SenderTag, Idx: Integer;
begin
  if not (Sender is TControl) then Exit;
  ClearMuralNavMode;
  SenderTag := TControl(Sender).Tag;
  if (SenderTag >= 5000) and (SenderTag < 6000) then
  begin
    Idx := SenderTag - 5000;
    if (Idx >= 0) and (Idx <= High(FMuralCards)) and
       Assigned(FMuralCards[Idx].Theme) then
      SelectTheme(FMuralCards[Idx].Theme.Id);
  end;
end;

procedure TMangoHudNextUiHelper.MuralSearchChange(Sender: TObject);
begin
  ApplyMuralFilter(True);
end;

procedure TMangoHudNextUiHelper.UpdateMuralChips;
const
  CHIP_KEYS: array[0..3] of string =
    ('all', 'vertical', 'horizontal', 'user');
var
  i: Integer;
begin
  for i := 0 to 3 do
    if Assigned(FMuralChips[i]) then
    begin
      if SameText(CHIP_KEYS[i], FMuralFilter) then
        FMuralChips[i].Font.Style := [fsBold]
      else
        FMuralChips[i].Font.Style := [];
      FMuralChips[i].Invalidate;
    end;
end;

procedure TMangoHudNextUiHelper.MuralChipClick(Sender: TObject);
const
  CHIP_KEYS: array[0..3] of string =
    ('all', 'vertical', 'horizontal', 'user');
var
  Idx: Integer;
begin
  if not (Sender is TControl) then Exit;
  Idx := TControl(Sender).Tag;
  if (Idx < 0) or (Idx > 3) then Exit;
  FMuralFilter := CHIP_KEYS[Idx];
  UpdateMuralChips;
  ApplyMuralFilter(True);
end;

procedure TMangoHudNextUiHelper.UpdateMuralScaleLabels;
var
  i, Pct: Integer;
  Txt: string;
begin
  if not Assigned(FConfig) then Exit;
  Pct := EnsureRange(FConfig.GlobalScalePercent, 50, 200);
  Txt := IntToStr(Pct) + '%';
  for i := 0 to High(FMuralCards) do
  begin
    if Assigned(FMuralCards[i].ScaleLbl) then
      FMuralCards[i].ScaleLbl.Caption := Txt;
    if Assigned(FMuralCards[i].ScaleDownBtn) then
      FMuralCards[i].ScaleDownBtn.Enabled := Pct > 50;
    if Assigned(FMuralCards[i].ScaleUpBtn) then
      FMuralCards[i].ScaleUpBtn.Enabled := Pct < 200;
  end;
end;

procedure TMangoHudNextUiHelper.MuralScaleBtnClick(Sender: TObject);
var
  SenderTag, Idx, Delta, NewScale: Integer;
begin
  if not (Sender is TControl) then Exit;
  SenderTag := TControl(Sender).Tag;
  if (SenderTag >= 7000) and (SenderTag < 8000) then
  begin
    Idx := SenderTag - 7000;
    Delta := -25;
  end
  else if (SenderTag >= 8000) and (SenderTag < 9000) then
  begin
    Idx := SenderTag - 8000;
    Delta := 25;
  end
  else
    Exit;

  if (Idx < 0) or (Idx > High(FMuralCards)) or (not Assigned(FMuralCards[Idx].Theme)) then Exit;
  if not SameText(Trim(FConfig.ActiveTheme), FMuralCards[Idx].Theme.Id) then
    SelectTheme(FMuralCards[Idx].Theme.Id);

  NewScale := EnsureRange(FConfig.GlobalScalePercent + Delta, 50, 200);
  FConfig.GlobalScalePercent := NewScale;
  if Assigned(FGlobalScaleTrack) then
  begin
    FUpdating := True;
    try
      FGlobalScaleTrack.Position := NewScale;
    finally
      FUpdating := False;
    end;
  end;
  if Assigned(FGlobalScaleValLbl) then
    FGlobalScaleValLbl.Caption := IntToStr(NewScale) + '%';
  if Assigned(FCanvasCtrl) then
    FCanvasCtrl.SetGlobalScale(NewScale);
  UpdateMuralScaleLabels;
  ScheduleAutosave;
end;

procedure TMangoHudNextUiHelper.MuralOpenFolderClick(Sender: TObject);
var
  UserDir: string;
begin
  UserDir := TConfigManager.GetMangoHudNextUserThemesDir;
  if UserDir = '' then Exit;
  if not DirectoryExists(UserDir) then ForceDirectories(UserDir);
  OpenDocument(UserDir);
  ReloadThemes;
end;

procedure TMangoHudNextUiHelper.OpenUserThemesFolder;
begin
  MuralOpenFolderClick(nil);
end;

function TMangoHudNextUiHelper.GetMuralCardThemeId(AIndex: Integer): string;
var
  i, Seen: Integer;
begin
  Result := '';
  if AIndex < 0 then Exit;
  Seen := 0;
  for i := 0 to High(FMuralCards) do
    if FMuralCards[i].IsMatched and Assigned(FMuralCards[i].Theme) then
    begin
      if Seen = AIndex then
        Exit(FMuralCards[i].Theme.Id);
      Inc(Seen);
    end;
end;

function TMangoHudNextUiHelper.GetChipBorderButton(AEdge: Integer): TBitBtn;
begin
  Result := nil;
  if (AEdge >= 0) and (AEdge <= 3) then Result := FChipBorderBtns[AEdge];
end;

function TMangoHudNextUiHelper.GetMuralHeaderCaption(const ASection: string): string;
var
  i: Integer;
begin
  Result := '';
  for i := 0 to High(FMuralHeaders) do
    if SameText(FMuralHeaders[i].Section, ASection) and
       Assigned(FMuralHeaders[i].Lbl) then
    begin
      Result := FMuralHeaders[i].Lbl.Caption;
      Break;
    end;
end;

function TMangoHudNextUiHelper.MuralCardImageHeight(const AThemeId: string): Integer;
var
  Idx: Integer;
begin
  Result := -1;
  Idx := MuralCardIndexOfTheme(AThemeId);
  if (Idx >= 0) and Assigned(FMuralCards[Idx].Img) then
    Result := FMuralCards[Idx].Img.Height;
end;

function TMangoHudNextUiHelper.MuralCardIndexOfTheme(const AThemeId: string): Integer;
var
  i: Integer;
begin
  Result := -1;
  for i := 0 to High(FMuralCards) do
    if Assigned(FMuralCards[i].Theme) and
       SameText(FMuralCards[i].Theme.Id, AThemeId) then
    begin
      Result := i;
      Break;
    end;
end;

procedure TMangoHudNextUiHelper.SetMuralFilter(const AKey: string);
begin
  FMuralFilter := LowerCase(Trim(AKey));
  if FMuralFilter = '' then FMuralFilter := 'all';
  UpdateMuralChips;
  ApplyMuralFilter(True);
end;

procedure TMangoHudNextUiHelper.MuralClickThemeCard(const AThemeId: string);
var
  Idx: Integer;
  LookupId: string;
begin
  LookupId := Trim(AThemeId);
  if (LookupId = '') or SameText(LookupId, STOCK_THEME_ID) then
    LookupId := STOCK_BASIC_THEME_ID;
  Idx := MuralCardIndexOfTheme(LookupId);
  if Idx >= 0 then MuralCardClick(FMuralCards[Idx].Panel);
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
  FlushUndoCoalesce;
  if FUndoStack.Undo(FConfig.DesignerDoc) then
  begin
    FCanvasCtrl.SetDocument(FConfig.DesignerDoc);
    UpdateUndoRedoButtons;
    SyncInspectorFromSelection;
    ScheduleAutosave;
    SchedulePaletteRebuild;
  end;
end;

procedure TMangoHudNextUiHelper.RedoBtnClick(Sender: TObject);
begin
  FlushUndoCoalesce;
  if FUndoStack.Redo(FConfig.DesignerDoc) then
  begin
    FCanvasCtrl.SetDocument(FConfig.DesignerDoc);
    UpdateUndoRedoButtons;
    SyncInspectorFromSelection;
    ScheduleAutosave;
    SchedulePaletteRebuild;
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

procedure TMangoHudNextUiHelper.PaletteArrowClick(Sender: TObject);
begin
  if Assigned(FAnimPanel) and (FAnimPanel = FPalettePanel) then
    TogglePanelAnimation(FPalettePanel, FAnimToW = 0)
  else
    TogglePanelAnimation(FPalettePanel, not FPalettePanel.Visible);
end;

procedure TMangoHudNextUiHelper.InspectorArrowClick(Sender: TObject);
begin
  if Assigned(FAnimPanel) and (FAnimPanel = FInspectorPanel) then
    TogglePanelAnimation(FInspectorPanel, FAnimToW = 0)
  else
    TogglePanelAnimation(FInspectorPanel, not FInspectorPanel.Visible);
end;

procedure TMangoHudNextUiHelper.UpdatePanelArrows;
var
  PalShown, InspShown: Boolean;
begin
  if not Assigned(FPaletteArrowBtn) then Exit;
  PalShown := FPalettePanel.Visible or
    (Assigned(FAnimPanel) and (FAnimPanel = FPalettePanel) and (FAnimToW > 0));
  InspShown := FInspectorPanel.Visible or
    (Assigned(FAnimPanel) and (FAnimPanel = FInspectorPanel) and (FAnimToW > 0));
  if PalShown then
  begin
    FPaletteArrowBtn.Caption := '‹';
    FPaletteArrowBtn.Hint := 'Collapse chip palette';
  end
  else
  begin
    FPaletteArrowBtn.Caption := '›';
    FPaletteArrowBtn.Hint := 'Expand chip palette';
  end;
  if InspShown then
  begin
    FInspectorArrowBtn.Caption := '›';
    FInspectorArrowBtn.Hint := 'Collapse properties panel';
  end
  else
  begin
    FInspectorArrowBtn.Caption := '‹';
    FInspectorArrowBtn.Hint := 'Expand properties panel';
  end;
end;

procedure TMangoHudNextUiHelper.LayoutPanelArrows;
begin
  if not Assigned(FPaletteArrowBtn) then Exit;
  // Centered on the panel seam (mid-height tab handles), not stranded
  // in the top corner over the canvas/search row.
  FPaletteArrowBtn.SetBounds(0, Max(0, (FCanvasPanel.ClientHeight - 44) div 2), 18, 44);
  FInspectorArrowBtn.SetBounds(Max(0, FCanvasPanel.ClientWidth - 18),
    Max(0, (FCanvasPanel.ClientHeight - 44) div 2), 18, 44);
end;

procedure TMangoHudNextUiHelper.TogglePanelAnimation(APanel: TPanel; AShow: Boolean);
var
  TargetW: Integer;
begin
  if APanel = FPalettePanel then
  begin
    TargetW := FPaletteTargetW;
    FConfig.DesignerPaletteVisible := AShow;
  end
  else
  begin
    TargetW := FInspectorTargetW;
    FConfig.DesignerInspectorVisible := AShow;
  end;
  FAnimPanel := APanel;
  if AShow then
  begin
    APanel.Visible := True;
    APanel.Width := 0;
    FAnimFromW := 0;
    FAnimToW := TargetW;
  end
  else
  begin
    FAnimFromW := APanel.Width;
    FAnimToW := 0;
  end;
  FAnimStep := 0;
  UpdatePanelArrows;
  FPanelAnimTimer.Enabled := True;
  FCanvasCtrl.Invalidate;
  ScheduleAutosave;
end;

procedure TMangoHudNextUiHelper.PanelAnimTick(Sender: TObject);
var
  T, Ease: Double;
  W: Integer;
begin
  if not Assigned(FAnimPanel) then
  begin
    FPanelAnimTimer.Enabled := False;
    Exit;
  end;
  Inc(FAnimStep);
  T := FAnimStep / 8;
  if T >= 1 then
  begin
    FAnimPanel.Width := FAnimToW;
    if FAnimToW = 0 then
      FAnimPanel.Visible := False;
    FPanelAnimTimer.Enabled := False;
    if FAnimPanel = FPalettePanel then
      RebuildPaletteList(FPaletteSearchEdit.Text);
    LayoutDesignerToolbar;
    LayoutPanelArrows;
    UpdatePanelArrows;
    FCanvasCtrl.Invalidate;
    FAnimPanel := nil;
    Exit;
  end;
  Ease := 1 - (1 - T) * (1 - T);
  W := FAnimFromW + Round((FAnimToW - FAnimFromW) * Ease);
  FAnimPanel.Width := W;
  LayoutDesignerToolbar;
  LayoutPanelArrows;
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
  DocX, DocY: Integer;
begin
  W := TMhWindow.Create;
  W.Title := 'Window ' + IntToStr(FConfig.DesignerDoc.WindowCount + 1);
  W.PosX := 32 + FConfig.DesignerDoc.WindowCount * 40;
  W.PosY := 32 + FConfig.DesignerDoc.WindowCount * 40;
  // From the canvas context menu: place the new window at the click point
  if FCanvasCtrl.TakeContextDoc(DocX, DocY) then
  begin
    W.PosX := DocX;
    W.PosY := DocY;
  end;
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
  end
  else if (ri >= 0) and (ri < S.RowCount) then
  begin
    // Row-level selection (no chip): arrows move the row itself
    if (Dir = 0) and (ri > 0) then
    begin
      S.MoveRow(ri, ri - 1);
      FCanvasCtrl.Select(wi, si, ri - 1, -1);
      CommitDesignerMutation;
    end
    else if (Dir = 1) and (ri < S.RowCount - 1) then
    begin
      S.MoveRow(ri, ri + 1);
      FCanvasCtrl.Select(wi, si, ri + 1, -1);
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

  // Deliberately no EnsureNonEmpty here: an empty canvas shows the
  // restore-active-theme action in the status footer instead.
  FCanvasCtrl.ClampSelection;
  CommitDesignerMutation;
end;

procedure TMangoHudNextUiHelper.InspectorControlChanged(Sender: TObject);
var
  wi, si, ri, ci: Integer;
  W: TMhWindow;
  S: TMhSection;
  C: TMhChip;
  ELvl: TMhSelectionLevel;
begin
  if FUpdating then Exit;
  wi := FCanvasCtrl.SelWin;
  si := FCanvasCtrl.SelSec;
  ri := FCanvasCtrl.SelRow;
  ci := FCanvasCtrl.SelChip;
  if (wi < 0) or (wi >= FConfig.DesignerDoc.WindowCount) then Exit;

  // Undo coalescing: one push per field edit session, flushed on exit,
  // on focus change to another control, or before Undo/Redo.
  if Assigned(FCoalesceCtrl) and (FCoalesceCtrl <> Sender) then
    FlushUndoCoalesce;
  if not Assigned(FCoalesceCtrl) then
    FCoalesceCtrl := Sender;

  W := FConfig.DesignerDoc.Windows[wi];

  // Write only the effective level's fields (explicit segment wins over canvas level).
  case FInspectorLevel of
    0: ELvl := mslWindow;
    1: ELvl := mslSection;
    2: ELvl := mslRow;
    3: ELvl := mslChip;
  else
    ELvl := FCanvasCtrl.SelectionLevel;
  end;
  case ELvl of
    mslWindow:
      begin
        W.PosX := FWinPosXSpin.Value;
        W.PosY := FWinPosYSpin.Value;
        W.SectionGap := FWinGapSpin.Value;
        W.Scale := FWinScaleSpin.Value / 100.0;
        W.Background := FWinBgToggle.Checked;
        if FWinDirSel = 1 then W.SectionDirection := msdHorizontal else W.SectionDirection := msdVertical;
      end;
    mslSection:
      if (si >= 0) and (si < W.SectionCount) then
      begin
        S := W.Sections[si];
        MarkHexEdit(FSecBgEdit);
        if IsValidHexColorText(FSecBgEdit.Text) then
          S.BgColor := Trim(FSecBgEdit.Text);
        S.Padding := FSecPadSpin.Value;
        S.Scale := FSecScaleSpin.Value / 100.0;
        S.ColGap := FSecColGapSpin.Value;
        S.RowGap := FSecRowGapSpin.Value;
        if (FSecAccentSel >= 0) and (FSecAccentSel <= 4) then
          S.AccentEdge := TMhAccentEdge(FSecAccentSel);
        MarkHexEdit(FSecAccentColorEdit);
        if IsValidHexColorText(FSecAccentColorEdit.Text) then
          S.AccentColor := Trim(FSecAccentColorEdit.Text);
        S.SeparatorAfter := FSecSepToggle.Checked;
      end;
    mslRow:
      if (si >= 0) and (si < W.SectionCount) then
      begin
        S := W.Sections[si];
        if (ri >= 0) and (ri < S.RowCount) then
        begin
          MarkHexEdit(FRowBgEdit);
          if IsValidHexColorText(FRowBgEdit.Text) then
            S.Rows[ri].BgColor := Trim(FRowBgEdit.Text);
          S.Rows[ri].Padding := FRowPadSpin.Value;
          S.Rows[ri].ColGap := FRowColGapSpin.Value;
          if FRowPadSpin.Value < 0 then
            FRowPadLbl.Caption := 'Padding (inherit)'
          else
            FRowPadLbl.Caption := 'Padding';
          if FRowColGapSpin.Value < 0 then
            FRowColGapLbl.Caption := 'Column gap (inherit)'
          else
            FRowColGapLbl.Caption := 'Column gap';
        end;
      end;
    mslChip:
      if (si >= 0) and (si < W.SectionCount) then
      begin
        S := W.Sections[si];
        if (ri >= 0) and (ri < S.RowCount) and (ci >= 0) and (ci < S.Rows[ri].ChipCount) then
        begin
          C := S.Rows[ri].Chips[ci];
          C.Text := FChipTextEdit.Text;
          C.FormatStr := FChipFormatEdit.Text;
          MarkHexEdit(FChipColorEdit);
          if IsValidHexColorText(FChipColorEdit.Text) then
            C.Color := Trim(FChipColorEdit.Text);
          MarkHexEdit(FChipBgEdit);
          if IsValidHexColorText(FChipBgEdit.Text) then
            C.BgColor := Trim(FChipBgEdit.Text);
          C.FontSize := FChipFontSizeSpin.Value;
          C.Precision := FChipPrecisionSpin.Value;
          C.ColSpan := FChipColSpanSpin.Value;
          if FChipUnitCombo.ItemIndex >= 0 then C.UnitMode := TMhUnitMode(FChipUnitCombo.ItemIndex);
          C.CustomUnit := FChipCustomUnitEdit.Text;
          FChipCustomUnitEdit.Visible := C.UnitMode = mumCustom;
          FChipCustomUnitLbl.Visible := C.UnitMode = mumCustom;
          case FChipAlignSel of
            1: C.Align := maLeft;
            2: C.Align := maCenter;
            3: C.Align := maRight;
          else
            C.Align := maDefault;
          end;
          if (FChipSepSel >= 0) and (FChipSepSel <= 2) then
            C.SeparatorRight := TMhSepRight(FChipSepSel);
          C.BorderTop := (FChipBorderMask and 1) <> 0;
          C.BorderBottom := (FChipBorderMask and 2) <> 0;
          C.BorderLeft := (FChipBorderMask and 4) <> 0;
          C.BorderRight := (FChipBorderMask and 8) <> 0;
          MarkHexEdit(FChipBorderColorEdit);
          if IsValidHexColorText(FChipBorderColorEdit.Text) then
            C.BorderColor := Trim(FChipBorderColorEdit.Text);
          C.BorderThickness := FChipBorderThickSpin.Value;
          C.ExecCommand := FChipExecEdit.Text;
        end;
      end;
  else
    Exit;
  end;

  CommitDesignerMutationPushless;
end;

procedure TMangoHudNextUiHelper.InspectorControlExit(Sender: TObject);
begin
  if Assigned(FCoalesceCtrl) and (FCoalesceCtrl = Sender) then
    FlushUndoCoalesce;
end;

procedure TMangoHudNextUiHelper.AdvancedToggleChanged(Sender: TObject);
var
  CollapsedGH, ExpandedGH: Integer;
begin
  if FUpdating then Exit;
  // Only the Chip tab still has a collapsible Advanced category.
  if Sender <> FChipAdvToggle then Exit;
  FChipAdvExpanded := not FChipAdvExpanded;
  FAdvAnimPanel := FChipAdvancedPanel;
  FAdvAnimGroup := FChipGroup;
  FAdvAnimFullH := FChipAdvFullH;
  CollapsedGH := FChipGroupCollapsedH;
  ExpandedGH := FChipGroupCollapsedH + FChipAdvFullH + 8;
  FAdvAnimExpand := FChipAdvExpanded;
  FConfig.DesignerAdvancedVisible := FChipAdvExpanded;
  // Animated height toggle (same ease as side panels); instant state is
  // restored by ApplyAdvancedVisibility on LoadConfig.
  FAdvAnimFromH := FAdvAnimPanel.Height;
  FAdvAnimFromGH := FAdvAnimGroup.Height;
  if FAdvAnimExpand then
  begin
    FAdvAnimToH := FAdvAnimFullH;
    FAdvAnimToGH := ExpandedGH;
  end
  else
  begin
    FAdvAnimToH := 0;
    FAdvAnimToGH := CollapsedGH;
  end;
  FAdvAnimStep := 0;
  FAdvAnimPanel.Visible := True;
  FAdvAnimPanel.Height := FAdvAnimFromH;
  FAdvAnimGroup.Height := FAdvAnimFromGH;
  TBitBtn(Sender).Caption := IfThen(FAdvAnimExpand, '▾ Advanced', '▸ Advanced');
  FAdvAnimTimer.Enabled := True;
  ScheduleAutosave;
end;

procedure TMangoHudNextUiHelper.AdvAnimTick(Sender: TObject);
var
  T, Ease: Double;
begin
  if not Assigned(FAdvAnimPanel) then
  begin
    FAdvAnimTimer.Enabled := False;
    Exit;
  end;
  Inc(FAdvAnimStep);
  T := FAdvAnimStep / 8;
  if T >= 1 then
  begin
    FAdvAnimPanel.Height := FAdvAnimFullH;
    if not FAdvAnimExpand then
      FAdvAnimPanel.Visible := False;
    FAdvAnimGroup.Height := FAdvAnimToGH;
    FAdvAnimTimer.Enabled := False;
    Exit;
  end;
  Ease := 1 - (1 - T) * (1 - T);
  FAdvAnimPanel.Height := FAdvAnimFromH + Round((FAdvAnimToH - FAdvAnimFromH) * Ease);
  FAdvAnimGroup.Height := FAdvAnimFromGH + Round((FAdvAnimToGH - FAdvAnimFromGH) * Ease);
end;

procedure TMangoHudNextUiHelper.ChipColorBtnChanged(Sender: TObject);
begin
  ApplyPickedColor(FChipColorBtn, FChipColorEdit, FChipColorAlphaSpin);
end;

procedure TMangoHudNextUiHelper.ChipBorderColorBtnChanged(Sender: TObject);
begin
  ApplyPickedColor(FChipBorderColorBtn, FChipBorderColorEdit, FChipBorderAlphaSpin);
end;

procedure TMangoHudNextUiHelper.UpdateBorderButtons;
var
  i: Integer;
begin
  for i := 0 to 3 do
    if Assigned(FChipBorderBtns[i]) then
    begin
      if (FChipBorderMask and (1 shl i)) <> 0 then
        FChipBorderBtns[i].Font.Style := [fsBold]
      else
        FChipBorderBtns[i].Font.Style := [];
      FChipBorderBtns[i].Invalidate;
    end;
end;

procedure TMangoHudNextUiHelper.BorderEdgeClick(Sender: TObject);
var
  Idx: Integer;
begin
  if FUpdating or not (Sender is TControl) then Exit;
  Idx := TControl(Sender).Tag - 500;
  if (Idx < 0) or (Idx > 3) then Exit;
  FChipBorderMask := FChipBorderMask xor (1 shl Idx);
  UpdateBorderButtons;
  InspectorControlChanged(Sender);
end;

procedure TMangoHudNextUiHelper.SecBgBtnChanged(Sender: TObject);
begin
  ApplyPickedColor(FSecBgBtn, FSecBgEdit, FSecBgAlphaSpin);
end;

procedure TMangoHudNextUiHelper.SecAccentBtnChanged(Sender: TObject);
begin
  ApplyPickedColor(FSecAccentBtn, FSecAccentColorEdit, FSecAccentAlphaSpin);
end;

procedure TMangoHudNextUiHelper.ChipBgBtnChanged(Sender: TObject);
begin
  ApplyPickedColor(FChipBgBtn, FChipBgEdit, FChipBgAlphaSpin);
end;

procedure TMangoHudNextUiHelper.RowBgBtnChanged(Sender: TObject);
begin
  ApplyPickedColor(FRowBgBtn, FRowBgEdit, FRowBgAlphaSpin);
end;

procedure TMangoHudNextUiHelper.SettingsControlChanged(Sender: TObject);
begin
  if FUpdating then Exit;
  if FConfig.CustomYaml then
  begin
    FConfig.CustomYaml := False;
    UpdateYamlEditorState;
    UpdateStatusLiveLabel;
  end;
  ScheduleAutosave;
end;

procedure TMangoHudNextUiHelper.BlacklistResetBtnClick(Sender: TObject);
begin
  PopulateDefaultNextBlacklist(FConfig.Blacklist);
  FConfig.BlacklistCustomized := True;
  if FConfig.CustomYaml then
  begin
    FConfig.CustomYaml := False;
    UpdateYamlEditorState;
    UpdateStatusLiveLabel;
  end;
  FUpdating := True;
  try
    FBlacklistMemo.Lines.Assign(FConfig.Blacklist);
  finally
    FUpdating := False;
  end;
  ScheduleAutosave;
end;

procedure TMangoHudNextUiHelper.GlobalScaleTrackChanged(Sender: TObject);
begin
  if Assigned(FGlobalScaleValLbl) and Assigned(FGlobalScaleTrack) then
    FGlobalScaleValLbl.Caption := IntToStr(FGlobalScaleTrack.Position) + '%';
  if Assigned(FCanvasCtrl) and Assigned(FGlobalScaleTrack) then
    FCanvasCtrl.SetGlobalScale(FGlobalScaleTrack.Position);
  if Assigned(FConfig) and Assigned(FGlobalScaleTrack) and (not FUpdating) then
    FConfig.GlobalScalePercent := FGlobalScaleTrack.Position;
  UpdateMuralScaleLabels;
  SettingsControlChanged(Sender);
end;

procedure TMangoHudNextUiHelper.RunMangoHudNextDbusCommand(const ASubCmd: string);
var
  Proc: TProcess;
begin
  if GetEnvironmentVariable('GOVERLAY_TEST') = '1' then Exit;
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := 'sh';
    Proc.Parameters.Add('-c');
    Proc.Parameters.Add('mangohud-next ' + ASubCmd + ' 2>/dev/null || true');
    Proc.Options := [poNoConsole];
    try
      Proc.Execute;
    except
    end;
  finally
    Proc.Free;
  end;
end;

procedure TMangoHudNextUiHelper.LiveHudControlClick(Sender: TObject);
begin
  if not (Sender is TComponent) then Exit;
  case TComponent(Sender).Tag of
    0: RunMangoHudNextDbusCommand('toggle_hud');
    1: RunMangoHudNextDbusCommand('show_hud');
    2: RunMangoHudNextDbusCommand('hide_hud');
  end;
end;

procedure TMangoHudNextUiHelper.OpenYamlEditorBtnClick(Sender: TObject);
begin
  OpenYamlEditor(False, True);
end;

procedure TMangoHudNextUiHelper.ModalApplyYaml(Sender: TObject);
var
  YamlFile: string;
begin
  if not Assigned(FYamlEditorForm) then Exit;
  YamlFile := TConfigManager.GetMangoHudNextYamlPath;
  FConfig.CustomYaml := True;
  if FConfig.WriteRawYamlFile(YamlFile, FYamlEditorForm.GetContent) then
    ReloadLiveConfig;
  FConfig.SaveToFile(TConfigManager.GetMangoHudNextStatePath);
  UpdateYamlEditorState;
  UpdateStatusLiveLabel;
  if Assigned(FOnConfigSaved) then
    FOnConfigSaved(Self);
end;

procedure TMangoHudNextUiHelper.ModalResetYaml(Sender: TObject);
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
