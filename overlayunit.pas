unit overlayunit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, process, Forms, Controls, Graphics, Dialogs, ExtCtrls, Math,
  unix, BaseUnix, StdCtrls, Spin, ComCtrls, Buttons, ActnList, Menus, aboutunit, optiscaler_update, protontricksunit,
  blacklistUnit, LCLtype, Clipbrd, LCLIntf, IniFiles,
  FileUtil, StrUtils, Types, fpjson, jsonparser, git2pas, howto, themeunit, systemdetector, constants,
  bgmod_resources, hintsunit,
  {$IFDEF LCLqt6}
  qt6,
  {$ELSE}
  qt5,
  {$ENDIF}
  qtwidgets, fpreadjpeg, configmanager, IntfGraphics, GraphType, FPImage, Grids,
  configkeys, configfile, uihelpers, apputils, overlay_config, overlay_utils,
  goverlay_strings, toggle_switch,
  floating_dock, finish_dialog, floating_overlay, pasplot_form, first_run_dialog, profile_pill,
  gamepad_input, gamepad_nav, mangohud_engine_pill, mangohud_next_config, mangohud_next_ui, tab_anim, appimage_manager, scroll_router;



type
  TParamDef = record
    Name: string;
    Min, Max, Default: Integer;
    IsDeg: Boolean;
  end;

const
  PARAMS: array[0..14] of TParamDef = (
    (Name: 'Brightness';  Min: 0; Max: 200; Default: 100; IsDeg: False),
    (Name: 'Contrast';    Min: 0; Max: 200; Default: 100; IsDeg: False),
    (Name: 'Exposure';    Min: 0; Max: 600; Default: 300; IsDeg: False),
    (Name: 'Gamma';       Min: 0; Max: 200; Default: 100; IsDeg: False),
    (Name: 'Saturation';  Min: 0; Max: 200; Default: 100; IsDeg: False),
    (Name: 'Vibrance';    Min: 0; Max: 200; Default: 100; IsDeg: False),
    (Name: 'Hue';         Min: 0; Max: 360; Default: 180; IsDeg: True),
    (Name: 'Temperature'; Min: 0; Max: 200; Default: 100; IsDeg: False),
    (Name: 'Tint';        Min: 0; Max: 200; Default: 100; IsDeg: False),
    (Name: 'Red Gain';    Min: 0; Max: 200; Default: 100; IsDeg: False),
    (Name: 'Green Gain';  Min: 0; Max: 200; Default: 100; IsDeg: False),
    (Name: 'Blue Gain';   Min: 0; Max: 200; Default: 100; IsDeg: False),
    (Name: 'Shadows';     Min: 0; Max: 200; Default: 100; IsDeg: False),
    (Name: 'Midtones';    Min: 0; Max: 200; Default: 100; IsDeg: False),
    (Name: 'Highlights';  Min: 0; Max: 200; Default: 100; IsDeg: False)
  );

  PARAM_HINTS: array[0..14] of string = (
    'Adjusts the overall lightness or darkness of the image.',
    'Adjusts the difference between the brightest and darkest areas.',
    'Adjusts the amount of light in the image.',
    'Adjusts the luminance of the mid-tones.',
    'Adjusts the overall intensity and richness of all colors.',
    'Intelligently boosts the saturation of muted colors.',
    'Shifts the overall color spectrum (hue) of the image.',
    'Adjusts the color warmth (cool blue to warm orange).',
    'Adjusts the balance between green and magenta.',
    'Adjusts the intensity of the red color channel.',
    'Adjusts the intensity of the green color channel.',
    'Adjusts the intensity of the blue color channel.',
    'Adjusts the brightness of the darkest areas (shadows).',
    'Adjusts the brightness of the middle gray tones.',
    'Adjusts the brightness of the brightest areas (highlights).'
  );

  GAMEPAD_POLL_INITIAL_MS = 50;
  GAMEPAD_POLL_CONNECTED_ACTIVE_MS = 16;
  GAMEPAD_POLL_CONNECTED_INACTIVE_MS = 500;
  GAMEPAD_POLL_DISCONNECTED_MS = 2000;

function GamepadPollIntervalFor(AConnected, AActive: Boolean): Integer;

type

  { TStartupDownloadThread - runs OptiScaler/DLSS Enabler/FSR4 downloads in background
    so the main thread stays free to repaint the splash form }
  TStartupDownloadThread = class(TThread)
  private
    FOwner:       TObject;   // holds Tgoverlayform; declared as TObject to avoid forward-ref
    FPercent:     Integer;
    FStatus:      string;
    FFailedFiles: TStringList;
    FNeedsDownload: Boolean;
    FPendingUpdates: TPendingUpdateArray;
    FProgressMapper: TWeightedProgressMapper;
    procedure DoUpdateSplash;
    procedure DoShowPendingUpdatesBanner;
    procedure OnDownloadProgress(APercent: Integer; const AStatus: string);
  protected
    procedure Execute; override;
  public
    constructor Create(AOwner: TObject);
    destructor Destroy; override;
    property FailedFiles: TStringList read FFailedFiles;
    property NeedsDownload: Boolean read FNeedsDownload;
    property PendingUpdates: TPendingUpdateArray read FPendingUpdates;
  end;

  { TManualUpdateBatchThread - downloads and installs user-approved banner updates }
  TManualUpdateBatchThread = class(TThread)
  private
    FOwner: TObject;
    FItems: TPendingUpdateArray;
    FPercent: Integer;
    FStatus: string;
    FFailedNames: TStringList;
    FProgressMapper: TWeightedProgressMapper;
    procedure DoUpdateProgress;
    procedure OnStepProgress(APercent: Integer; const AStatus: string);
  protected
    procedure Execute; override;
  public
    constructor Create(AOwner: TObject; const AItems: TPendingUpdateArray);
    destructor Destroy; override;
    property FailedNames: TStringList read FFailedNames;
  end;

  { THelixSRCompileThread - runs HelixSR neural shader compilation in background
    so the main thread stays free to repaint the splash progress bar }
  THelixSRCompileThread = class(TThread)
  private
    FOwner:   TObject;
    FPercent: Integer;
    FStatus:  string;
    FSuccess: Boolean;
    procedure DoUpdateProgress;
  protected
    procedure Execute; override;
  public
    constructor Create(AOwner: TObject);
    procedure OnCompileProgress(APercent: Integer; const AStatus: string);
    property Success: Boolean read FSuccess;
  end;

  { TDlssNrExtractThread - runs DLSS-NR neural model extraction in background
    without blocking the GUI }
  TDlssNrExtractThread = class(TThread)
  private
    FOwner:     TObject;
    FModelPath: string;
    FArch:      string;
    FPercent:   Integer;
    FStatus:    string;
    FSuccess:   Boolean;
    FErrorMsg:  string;
    procedure DoUpdateProgress;
  protected
    procedure Execute; override;
  public
    constructor Create(AOwner: TObject; const AModelPath: string; const AArch: string = '');
    procedure OnExtractProgress(APercent: Integer; const AStatus: string);
    property Success: Boolean read FSuccess;
    property ErrorMsg: string read FErrorMsg;
  end;

  { TChangelogFetchThread - fetches release notes in background and shows popup }
  TChangelogFetchThread = class(TThread)
  private
    FVersion:      string;
    FReleaseNotes: string;
    procedure DoShowChangelog;
  protected
    procedure Execute; override;
  public
    constructor Create(const AVersion: string);
  end;

  { Tgoverlayform }

  Tgoverlayform = class(TForm)
    acteffectsListBox: TListBox;
    actprotonlogsCheckBox: TCheckBox;
    preferredUpscalerLabel: TLabel;
    preferredUpscalerComboBox: TComboBox;
    fgInputLabel: TLabel;
    fgInputComboBox: TComboBox;
    fgOutputLabel: TLabel;
    fgOutputComboBox: TComboBox;
    offsetySpinEdit: TSpinEdit;
    patcherlistLabel: TLabel;
    optipatcherLabel: TLabel;
    optipatcherLabel1: TLabel;
    saveasMenuItem: TMenuItem;
    optipatcherCheckBox: TCheckBox;
    offsetxSpinEdit: TSpinEdit;
    stagememCheckBox: TCheckBox;
    addBitBtn: TBitBtn;
    afLabel: TLabel;
    afterburnercolorBitBtn1: TBitBtn;
    afterburnercolorLabel: TLabel;
    afTrackBar: TTrackBar;
    afvalueLabel: TLabel;
    alphavalueLabel: TLabel;
    archCheckBox: TCheckBox;
    autodetectmesaLabel: TLabel;
    autodetectnvLabel: TLabel;
    autouploadCheckBox: TCheckBox;
    aveffectsListBox: TListBox;
    backgroundLabel: TLabel;
    basicBitBtn: TBitBtn;
    basichorizontalBitBtn: TBitBtn;
    basichorizontalLabel: TLabel;
    basicLabel: TLabel;
    batteryCheckBox: TCheckBox;
    batteryColorButton: TColorButton;
    batteryLabel: TLabel;
    batterytimeCheckBox: TCheckBox;
    batterywattCheckBox: TCheckBox;
    bottomcenterRadioButton: TRadioButton;
    bottomleftRadioButton: TRadioButton;
    bottomrightRadioButton: TRadioButton;
    casLabel: TLabel;
    casTrackBar: TTrackBar;
    casvalueLabel: TLabel;
    commandPanel: TPanel;
    commandPaintBox: TPaintBox;
    emurtCheckBox: TCheckBox;
    enhdrCheckBox: TCheckBox;
    largeaddressCheckBox: TCheckBox;
    enwaylandCheckBox: TCheckBox;
    disablentsyncCheckBox: TCheckBox;
    fexstatsCheckBox: TCheckBox;
    forcenvapiCheckBox: TCheckBox;
    forcezinkCheckBox: TCheckBox;
    gamemodeCheckBox: TCheckBox;
    statusBar: TStatusBar;
    gamesTabSheet: TTabSheet;
    wow64CheckBox: TCheckBox;
    hidenvidiaCheckBox: TCheckBox;
    nofastclearsCheckBox: TCheckBox;
    ramtempCheckBox: TCheckBox;
    customenvEdit: TEdit;
    simdeckCheckBox: TCheckBox;
    obs_vkcaptureCheckBox: TCheckBox;
    gameperfCheckBox: TCheckBox;
    tweaksLabel: TLabel;
    checkupdBitBtn: TBitBtn;
    colorthemeLabel: TLabel;
    columvalueLabel: TLabel;
    coreloadtypeBitBtn: TBitBtn;
    cpuavgloadCheckBox: TCheckBox;
    cpuColorButton: TColorButton;
    cpucoretypeCheckBox: TCheckBox;
    cpuefficiencyCheckBox: TCheckBox;
    cpuframesjouleBitBtn: TBitBtn;
    cpufreqCheckBox: TCheckBox;
    cpuload1ColorButton: TColorButton;
    cpuload2ColorButton: TColorButton;
    cpuload3ColorButton: TColorButton;
    cpuloadcolorCheckBox: TCheckBox;
    cpuloadcoreCheckBox: TCheckBox;
    cpumainmetricsLabel: TLabel;
    cpunameEdit: TEdit;
    cpupowerCheckBox: TCheckBox;
    cputempCheckBox: TCheckBox;
    cputempLabel: TLabel;
    customcommandEdit: TEdit;
    customLabel: TLabel;
    customolorLabel: TLabel;
    delayTrackBar: TTrackBar;
    delayvalueLabel: TLabel;
    deviceCheckBox: TCheckBox;
    diskioCheckBox: TCheckBox;
    displayserverCheckBox: TCheckBox;
    distroinfoCheckBox: TCheckBox;
    dlsLabel: TLabel;
    dlsTrackBar: TTrackBar;
    dlsvalueLabel: TLabel;
    durationTrackBar: TTrackBar;
    durationvalueLabel: TLabel;
    dxapiCheckBox: TCheckBox;
    emufp8CheckBox: TCheckBox;
    forceFsr4Int8CheckBox: TCheckBox;
    unmanagedIniCheckBox: TCheckBox;
    engineColorButton: TColorButton;
    engineshortCheckBox: TCheckBox;
    engineversionCheckBox: TCheckBox;
    extrasTabSheet: TTabSheet;
    fahrenheitCheckBox: TCheckBox;
    fakenvapi1: TLabel;
    fakenvapi2: TLabel;
    fakenvapiLabel: TLabel;
    fcatCheckBox: TCheckBox;
    filenameComboBox: TComboBox;
    filenameLabel: TLabel;
    filterRadioGroup: TRadioGroup;
    FontcolorButton: TColorButton;
    fontcolorLabel: TLabel;
    fontComboBox: TComboBox;
    fontLabel: TLabel;
    fontsizeTrackBar: TTrackBar;
    fontsizevalueLabel: TLabel;
    forcelatencyflexCheckBox: TCheckBox;
    forcereflexCheckBox: TCheckBox;
    fpsavgBitBtn: TBitBtn;
    fpsavgCheckBox: TCheckBox;
    fpsCheckBox: TCheckBox;
    fpscolor1ColorButton: TColorButton;
    fpscolor2ColorButton: TColorButton;
    fpscolor2SpinEdit: TSpinEdit;
    fpscolor3ColorButton: TColorButton;
    fpscolor3SpinEdit: TSpinEdit;
    fpscolorCheckBox: TCheckBox;
    fpslimmetComboBox: TComboBox;
    fpslimtoggleComboBox: TComboBox;
    fpsonlyBitBtn: TBitBtn;
    fpsonlyLabel: TLabel;
    framecountCheckBox: TCheckBox;
    frametimegraphCheckBox: TCheckBox;
    frametimedetailedCheckBox: TCheckBox;
    frametimegraphColorButton: TColorButton;
    frametimetypeBitBtn: TBitBtn;
    fsrCheckBox: TCheckBox;
    fsrLabel: TLabel;
    fsrLabel1: TLabel;
    fsrversionComboBox: TComboBox;
    fsrversionLabel: TLabel;
    ftraceCheckBox: TCheckBox;
    fullBitBtn: TBitBtn;
    fullLabel: TLabel;
    fxaaLabel: TLabel;
    fxaaTrackBar: TTrackBar;
    fxaavalueLabel: TLabel;
    gamemodestatusCheckBox: TCheckBox;
    geLabel: TLabel;
    geSpeedButton: TSpeedButton;
    glvsyncComboBox: TComboBox;
    goverlaybarPanel: TPanel;
    goverlayBitBtn: TBitBtn;
    goverlayPageControl: TPageControl;
    goverlayPanel: TPanel;
    gpuavgloadCheckBox: TCheckBox;
    gpuColorButton: TColorButton;
    gpuefficiencyCheckBox: TCheckBox;
    gpufanCheckBox: TCheckBox;
    gpuframesjouleBitBtn: TBitBtn;
    gpufreqCheckBox: TCheckBox;
    gpuinfoLabel: TLabel;
    gpujunctempCheckBox: TCheckBox;
    gpuload1ColorButton: TColorButton;
    gpuload2ColorButton: TColorButton;
    gpuload3ColorButton: TColorButton;
    gpuloadcolorCheckBox: TCheckBox;
    gpumemfreqCheckBox: TCheckBox;
    gpumemtempCheckBox: TCheckBox;
    gpumodelCheckBox: TCheckBox;
    gpunameEdit: TEdit;
    gpupowerCheckBox: TCheckBox;
    gpupowerLabel: TLabel;
    gpupowerlimitCheckBox: TCheckBox;
    gputempCheckBox: TCheckBox;
    gputempLabel: TLabel;
    gputhrottlingCheckBox: TCheckBox;
    gputhrottlinggraphCheckBox: TCheckBox;
    gpuvoltageCheckBox: TCheckBox;
    gupdateBitBtn: TBitBtn;
    blacklistMenuItem: TMenuItem;
    globalenableMenuItem: TMenuItem;
    hdrCheckBox: TCheckBox;
    hidehudCheckBox: TCheckBox;
    horizontalRadioButton: TRadioButton;
    horizontalstrechCheckBox: TCheckBox;
    hudbackgroundColorButton: TColorButton;
    hudcompactCheckBox: TCheckBox;
    hudonoffComboBox: TComboBox;
    hudtitleEdit: TEdit;
    hudtoggleLabel: TLabel;
    hudversionCheckBox: TCheckBox;
    intelpowerfixBitBtn: TBitBtn;
    intervalTrackBar: TTrackBar;
    intervalvalueLabel: TLabel;
    iordrwColorButton: TColorButton;
    mark1Label: TLabel;
    mark2Label: TLabel;
    latencyflexComboBox: TComboBox;
    layoutsLabel: TLabel;
    limtoggleLabel: TLabel;
    logdelayLabel: TLabel;
    logdurationLabel: TLabel;
    logfolderBitBtn: TBitBtn;
    logfolderEdit: TEdit;
    logfolderLabel: TLabel;
    logintervalLabel: TLabel;
    logtoggleComboBox: TComboBox;
    logtoggleLabel: TLabel;
    mainmetricLabel: TLabel;
    mangocolorBitBtn: TBitBtn;
    mangocolorLabel: TLabel;
    mark3Label: TLabel;
    mediaCheckBox: TCheckBox;
    mediaColorButton: TColorButton;
    memLabel: TLabel;
    menuLabel: TLabel;
    menuscaleComboBox: TComboBox;
    loglevelLabel: TLabel;
    loglevelComboBox: TComboBox;
    menuscaleTrackBar: TTrackBar;
    menuscalevalueLabel: TLabel;
    mesaImage: TImage;
    mesaRadioButton: TRadioButton;
    methodLabel: TLabel;
    metricsTabSheet: TTabSheet;
    middleleftRadioButton: TRadioButton;
    middlerightRadioButton: TRadioButton;
    minusButton: TSpeedButton;
    mipmapLabel: TLabel;
    mipmapTrackBar: TTrackBar;
    mipmapvalueLabel: TLabel;
    networkCheckBox: TCheckBox;
    networkComboBox: TComboBox;
    notificationLabel: TLabel;
    nvidiaImage: TImage;
    nvidiaRadioButton: TRadioButton;
    openglImage: TImage;
    optionsLabel: TLabel;
    optiscalerTabSheet: TTabSheet;
    optLabel: TLabel;
    optLabel1: TLabel;
    optLabel2: TLabel;
    optversionComboBox: TComboBox;
    othersLabel: TLabel;
    overrideCheckBox: TCheckBox;
    pbarLabel: TLabel;
    pcidevComboBox: TComboBox;
    performanceTabSheet: TTabSheet;
    plusSpeedButton: TSpeedButton;
    popupBitBtn: TBitBtn;
    presetTabSheet: TTabSheet;
    procmemCheckBox: TCheckBox;
    procvramCheckBox: TCheckBox;
    ramColorButton: TColorButton;
    ramusageCheckBox: TCheckBox;
    reflexComboBox: TComboBox;
    refreshrateCheckBox: TCheckBox;
    reshadeLabel1: TLabel;
    reshadeLabel2: TLabel;
    reshaderefreshBitBtn: TBitBtn;
    resolutionCheckBox: TCheckBox;
    roundRadioButton: TRadioButton;
    saveBitBtn: TBitBtn;
    searchEdit: TEdit;
    deckpreset1MenuItem: TMenuItem;
    deckpreset2MenuItem: TMenuItem;
    deckpreset3MenuItem: TMenuItem;
    deckpreset4MenuItem: TMenuItem;
    shortcutkeyComboBox: TComboBox;
    shortcutkeyLabel: TLabel;
    dlssenablerToggleLabel: TLabel;
    dlssenablerToggleBtn: TBitBtn;
    showfpslimCheckBox: TCheckBox;
    smaaLabel: TLabel;
    smaaTrackBar: TTrackBar;
    smaavalueLabel: TLabel;
    spoofCheckBox: TCheckBox;
    squareRadioButton: TRadioButton;
    subBitBtn: TBitBtn;
    swapusageCheckBox: TCheckBox;
    systemLabel: TLabel;
    tweaksTabSheet: TTabSheet;
    launchArgsTabSheet: TTabSheet;
    settingsSpeedButton: TSpeedButton;
    settingsMenu: TPopupMenu;
    themeMenuItem: TMenuItem;
    settingsWhatsNewMenuItem: TMenuItem;
    settingsDonateMenuItem: TMenuItem;
    settingsAboutMenuItem: TMenuItem;
    timeCheckBox: TCheckBox;
    toggleImage: TImage;
    Timer: TTimer;
    openConfigFileMenuItem: TMenuItem;
    openLogFileMenuItem: TMenuItem;
    lsfgMigrationMenuItem: TMenuItem;
    cloneGlobalDockMenuItem: TMenuItem;
    loadconfigMenuItem: TMenuItem;
    saveoptionsItem: TMenuItem;
    layoutImageList: TImageList;
    popsaveMenu: TPopupMenu;
    C: TComboBox;
    goverlayPaintBox: TPaintBox;
    Process: TProcess;
    iconsImageList: TImageList;
    columImageList: TImageList;
    dependencieSpeedButton: TSpeedButton;
    globalbuttonImageList: TImageList;
    mangohudLabel: TLabel;
    dependenciesLabel: TLabel;
    topcenterRadioButton: TRadioButton;
    topleftRadioButton: TRadioButton;
    toprightRadioButton: TRadioButton;
    tracelogCheckBox: TCheckBox;
    transparencyLabel: TLabel;
    transpTrackBar: TTrackBar;
    updateBitBtn: TBitBtn;
    updateProgressBar: TProgressBar;
    updatestatusLabel: TLabel;
    usercustomBitBtn: TBitBtn;
    usesdlCheckBox: TCheckBox;
    heapdelayCheckBox: TCheckBox;
    versioningCheckBox: TCheckBox;
    verticalRadioButton: TRadioButton;
    visualTabSheet: TTabSheet;
    vkbasaltLabel: TLabel;
    goverlayimage: TImage;
    optiscalerLabel: TLabel;
    vkbasaltstatusCheckBox: TCheckBox;
    vkbasaltTabSheet: TTabSheet;
    reshadeTabSheet: TTabSheet;
    vksumiTabSheet: TTabSheet;
    losslessScalingTabSheet: TTabSheet;
    frameLimiterTabSheet: TTabSheet;
    FFrameLimiterScrollBox: TScrollBox;
    FFrameLimiterBgPanel: TPanel;
    FFrameLimiterHeaderCard: TPanel;
    FFrameLimiterIconBox: TPanel;
    FFrameLimiterIconImg: TImage;
    FVkNemuHeaderTitleLbl: TLabel;
    FVkNemuHeaderSubLbl: TLabel;
    FVkNemuVerBadgePanel: TPanel;
    FVkNemuVerBadgeLbl: TLabel;
    FFrameLimiterPresetsLbl: TLabel;
    FFrameLimiterParamsCard: TPanel;
    FFrameLimiterParamsHdr: TLabel;
    FFrameLimiterParamsDiv: TShape;
    FVkNemuIdleFpsHelp: TLabel;
    FVkNemuTimeoutHelp: TLabel;
    FVkNemuInputHelp: TLabel;
    FVkNemuDelayHelp: TLabel;
    FVkNemuUnfocusedHelp: TLabel;
    FFrameLimiterStatusCard: TPanel;
    FFrameLimiterStatusHdr: TLabel;
    FVkNemuStatusDot: TShape;
    FVkNemuStatusName: TLabel;
    FVkNemuStatusVer: TLabel;
    vkbtogglekeyCombobox: TComboBox;
    vktoggleLabel: TLabel;
    vpsCheckBox: TCheckBox;
    vramColorButton: TColorButton;
    vramusageCheckBox: TCheckBox;
    vsyncComboBox: TComboBox;
    vulkandriverCheckBox: TCheckBox;
    vulkanImage: TImage;
    whitecolorBitBtn: TBitBtn;
    whitecolorLabel: TLabel;
    wineCheckBox: TCheckBox;
    wineColorButton: TColorButton;
    wined3dCheckBox: TCheckBox;
    wineLabel: TLabel;
    winesyncCheckBox: TCheckBox;
    xessLabel: TLabel;
    xessLabel1: TLabel;
    dlssLabel: TLabel;
    dlssLabel1: TLabel;


    procedure aboutMenuItemClick(Sender: TObject);
    procedure addBitBtnClick(Sender: TObject);
    procedure afterburnercolorBitBtn1Click(Sender: TObject);
    procedure afTrackBarChange(Sender: TObject);
    procedure basicBitBtnClick(Sender: TObject);
    procedure basichorizontalBitBtnClick(Sender: TObject);
    procedure blacklistBitBtnClick(Sender: TObject);
    procedure blacklistMenuItemClick(Sender: TObject);
    procedure casTrackBarChange(Sender: TObject);
    procedure commandPaintBoxClick(Sender: TObject);
    procedure commandPaintBoxPaint(Sender: TObject);
    procedure ResetCopyFeedback(Sender: TObject);
    procedure delayTrackBarChange(Sender: TObject);
    procedure dlsTrackBarChange(Sender: TObject);
    procedure donateMenuItemClick(Sender: TObject);
    procedure whatsNewMenuItemClick(Sender: TObject);
    procedure patcherlistLabelClick(Sender: TObject);
    procedure protontricksManagerButtonClick(Sender: TObject);
    procedure durationTrackBarChange(Sender: TObject);
    procedure forcelatencyflexCheckBoxChange(Sender: TObject);
    procedure forcereflexCheckBoxChange(Sender: TObject);
    procedure fpsavgBitBtnClick(Sender: TObject);
    procedure fpsonlyBitBtnClick(Sender: TObject);
    procedure filterRadioGroupClick(Sender: TObject);
    procedure fullBitBtnClick(Sender: TObject);
    procedure fxaaTrackBarChange(Sender: TObject);
    procedure globalenableMenuItemClick(Sender: TObject);
    procedure gamemodeCheckBoxClick(Sender: TObject);
    procedure cpupowerCheckBoxClick(Sender: TObject);
    procedure goverlayBitBtnClick(Sender: TObject);
    procedure gpuframesjouleBitBtnClick(Sender: TObject);
    procedure gupdateBitBtnClick(Sender: TObject);
    procedure howtoBitBtnClick(Sender: TObject);
    procedure howtoSteamClick(Sender: TObject);
    procedure howtoHeroicClick(Sender: TObject);
    procedure intelpowerfixBitBtnClick(Sender: TObject);
    procedure InitializeIntelPowerFixButton;
    function IsIntelCPU: Boolean;
    procedure intervalTrackBarChange(Sender: TObject);
    procedure logfolderBitBtnClick(Sender: TObject);
    procedure coreloadtypeBitBtnClick(Sender: TObject);
    procedure fontsizeTrackBarChange(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure frametimetypeBitBtnClick(Sender: TObject);
    procedure fsrversionComboBoxChange(Sender: TObject);
    procedure preferredUpscalerComboBoxChange(Sender: TObject);
    procedure loglevelComboBoxChange(Sender: TObject);
    procedure filenameComboBoxChange(Sender: TObject);
    procedure gputempCheckBoxChange(Sender: TObject);
    procedure cputempCheckBoxChange(Sender: TObject);
    procedure mangocolorBitBtnClick(Sender: TObject);
    procedure gamesLabelClick(Sender: TObject);
    procedure mangohudLabelClick(Sender: TObject);
    procedure menuscaleTrackBarChange(Sender: TObject);
    procedure mesaRadioButtonChange(Sender: TObject);
    procedure nvidiaRadioButtonChange(Sender: TObject);
    procedure gpudriverComboBoxChange(Sender: TObject);
    procedure optiscalerRadioButtonClick(Sender: TObject);
    procedure dlssenablerRadioButtonClick(Sender: TObject);
    procedure noneUpscalerRadioButtonClick(Sender: TObject);
    procedure optiscalerLogoImageClick(Sender: TObject);
    procedure dlssEnablerLogoImageClick(Sender: TObject);
    procedure noneUpscalerLogoImageClick(Sender: TObject);
    procedure helixsrRadioButtonClick(Sender: TObject);
    procedure helixsrLogoImageClick(Sender: TObject);
    procedure dlssnrRadioButtonClick(Sender: TObject);
    procedure dlssnrLogoImageClick(Sender: TObject);
    procedure OsMethodCardPaint(Sender: TObject);
    procedure OsMethodHeaderToggleChange(Sender: TObject);
    procedure SyncOsMethodToggleUI;
    procedure SyncMangoHudMasterToggle;
    procedure MangoHudMasterToggleChange(Sender: TObject);
    procedure SyncVkSumiMasterToggle;
    procedure VkSumiMasterToggleChange(Sender: TObject);
    procedure SyncTweaksMasterToggle;
    procedure TweaksMasterToggleChange(Sender: TObject);
    procedure helixsrNativeDlssCheckBoxChange(Sender: TObject);
    procedure UpdateUpscalerImageOpacity;
    procedure optiscalerLabelClick(Sender: TObject);
    procedure reshaderefreshBitBtnClick(Sender: TObject);
    procedure openConfigFileMenuItemClick(Sender: TObject);
    procedure openLogFileMenuItemClick(Sender: TObject);
    procedure lsfgMigrationMenuItemClick(Sender: TObject);
    procedure TargetExeMenuItemClick(Sender: TObject);
    procedure UserThemesFolderMenuItemClick(Sender: TObject);
    procedure CloneGlobalDockMenuItemClick(Sender: TObject);
    procedure loadconfigMenuItemClick(Sender: TObject);
    procedure saveoptionsItemClick(Sender: TObject);
    procedure deckpreset1MenuItemClick(Sender: TObject);
    procedure deckpreset2MenuItemClick(Sender: TObject);
    procedure deckpreset3MenuItemClick(Sender: TObject);
    procedure deckpreset4MenuItemClick(Sender: TObject);
    procedure minusButtonClick(Sender: TObject);
    procedure mipmapTrackBarChange(Sender: TObject);
    procedure goverlayPaintBoxPaint(Sender: TObject);
    procedure goverlayPaintBoxMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure goverlayPaintBoxMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure GlobalLogoClick(Sender: TObject);
    procedure pcidevComboBoxChange(Sender: TObject);
    procedure optversionComboBoxChange(Sender: TObject);
    procedure plusSpeedButtonClick(Sender: TObject);
    procedure UpdateDockMenuItemsVisibility;
    procedure popupBitBtnClick(Sender: TObject);
    procedure saveBitBtnClick(Sender: TObject);
    procedure saveasMenuItemClick(Sender: TObject);
    procedure smaaTrackBarChange(Sender: TObject);
    procedure subBitBtnClick(Sender: TObject);
    procedure settingsSpeedButtonClick(Sender: TObject);
    procedure themeMenuItemClick(Sender: TObject);
    procedure TimerTimer(Sender: TObject);
    procedure transpTrackBarChange(Sender: TObject);
    procedure SetAllCheckBoxesToFalse;
    procedure SetAllCheckBoxesToTrue;
    procedure checkupdBitBtnClick(Sender: TObject);
    procedure tweaksLabelClick(Sender: TObject);
    procedure updateBitBtnClick(Sender: TObject);
    procedure vkbasaltLabelClick(Sender: TObject);
    procedure mangohudLabelMouseEnter(Sender: TObject);
    procedure mangohudLabelMouseLeave(Sender: TObject);
    procedure vkbasaltLabelMouseEnter(Sender: TObject);
    procedure vkbasaltLabelMouseLeave(Sender: TObject);
    procedure optiscalerLabelMouseEnter(Sender: TObject);
    procedure optiscalerLabelMouseLeave(Sender: TObject);
    procedure tweaksLabelMouseEnter(Sender: TObject);
    procedure tweaksLabelMouseLeave(Sender: TObject);
    procedure SearchEditChange(Sender: TObject);
    procedure whitecolorBitBtnClick(Sender: TObject);
    procedure GenericControlClick(Sender: TObject);
    procedure GenericControlChange(Sender: TObject);
    procedure WireAutoSaveEvents;
    procedure autoSaveTimerTimer(Sender: TObject);
    procedure savedStatusTimerTimer(Sender: TObject);
    procedure TriggerAutoSave;
    procedure StartAutoSaveTimer;
    procedure ShowSavedStatus;
    procedure VkNemuToggleChange(Sender: TObject);
    procedure VkNemuToggleClick(Sender: TObject);
    procedure VkNemuControlChange(Sender: TObject);
    function  GetVkNemuLaunchEnv: string;
    procedure LoadVkNemuConfig;
    procedure SaveVkNemuConfig;
    procedure LoadVkBasaltConfig;
    procedure reshadeTabSheetShow(Sender: TObject);
    procedure ReshadeTabSheetResize(Sender: TObject);
    procedure vkbasaltTabSheetShow(Sender: TObject);
    procedure VkBasaltTabSheetResize(Sender: TObject);
    procedure vkSumiTabSheetShow(Sender: TObject);
    procedure presetTabSheetShow(Sender: TObject);
    procedure performanceTabSheetShow(Sender: TObject);
    procedure visualTabSheetShow(Sender: TObject);
    procedure metricsTabSheetShow(Sender: TObject);
    procedure extrasTabSheetShow(Sender: TObject);
    procedure benchmarksTabSheetShow(Sender: TObject);
    procedure BenchmarksTabSheetResize(Sender: TObject);
    procedure tweaksTabSheetShow(Sender: TObject);
    procedure launchArgsTabSheetShow(Sender: TObject);
    procedure SyncAllToggles;
    procedure LoadMangoHudConfig;
    procedure SaveMangoHudConfig;
    procedure SaveMangoHudPreset(PresetNumber: Integer);
    procedure LoadOptiScalerConfig;
    procedure LoadVkSumiConfig;
    procedure LoadTweaksFromFGMod;

  private
    FCommandCopiedTime: QWord;
    // Moved to public:
    {     FLaunchCommand: string;
    FOptiscalerUpdate: TOptiscalerTab; }
    // Moved to public:
    {     FReshadeProgressBar: TProgressBar;
    FReshadePhaseLabel: TLabel;
    FReshadeDownloadedOnFirstShow: Boolean;
    FAutoDownloadingReshade: Boolean; }
    FStatusTimer: TTimer;

    FSplashForm:             TForm;
    FSplashBrandingImage:    TImage;
    FSplashDetailLabel:      TLabel;
    FSplashPercentLabel:     TLabel;
    FSplashProgressBar:      TProgressBar;
    FSplashDetailsButton:    TSpeedButton;
    FSplashLogForm:          TForm;
    FSplashLogMemo:          TMemo;
    FSplashLogList:          TStringList;
    FSplashLogRawBuffer:     string;
    FStartupDownloadsChecked: Boolean;
    FDeferredChangelogVersion: string;
    FDeferredChangelogNotes:   string;

    // Moved to public:
    {     FNavItems:       array of TPanel;    // item panels
    FNavIndicators:  array of TShape;    // left indicator bars
    FNavIcons:       array of TLabel;    // unicode icon labels
    FNavLabels:      array of TLabel;    // caption labels
    FNavActive:      Integer;            // index of active item (-1 = none)
    FNavHoveredIdx:  Integer;            // index of hovered item (-1 = none)
    FNavClickCBs:    array of TNotifyEvent; // click callbacks per item
    FNavCollapsed:   Boolean;            // sidebar collapsed state
    FPresetsBgBox:   TPaintBox;          // full-width navy paintbox background for Presets tab
    FPresetsWrapper: TPanel;             // centered wrapper for the Presets tab content
    FNavToggleBtn:   TSpeedButton;       // collapse/expand button
    FNavSmallIcon:   TImage;             // small app icon shown when collapsed
    FOptiScalerImg:  TImage;             // custom image for optiscaler icon
    FMangoHudImg:    TImage;             // custom image for mangohud icon
    FNavAnimTimer:   TTimer;             // sidebar animation timer
    FNavAnimTarget:  Integer;            // animation target width
    FNavAnimCurrent: Integer;            // animation current width (fixed-point *10)

    // Settings button (bottom of sidebar)
    FSettingsIconLbl: TLabel;
    FDepsMenuItem:       TMenuItem;  // dependency status item inside settingsMenu
    FCubeAutoLaunchItem: TMenuItem;  // settings menu toggle for auto-launch of cube
    FHowToMenuItem:      TMenuItem;  // "How to Use" shortcut inside settings menu
    FCubeAutoLaunch:     Boolean;    // whether to auto-launch pascube/vkcube }

    // Moved to public:
    {     // vkBasalt tab redesign
    FVkReshadeCard:  TPanel;
    FVkBuiltinCard:  TPanel;
    FVkToggleCard:   TPanel;
    FVkAvHdrLbl:     TLabel;
    FVkActHdrLbl:    TLabel;
    // Fresh value labels (avoid LFM reparenting issues)
    FVkCasValLbl:    TLabel;
    FVkFxaaValLbl:   TLabel;
    FVkSmaaValLbl:   TLabel;
    FVkDlsValLbl:    TLabel;
    // Custom icons for built-in effects
    FVkCasIcon:      TImage;
    FVkFxaaIcon:     TImage;
    FVkSmaaIcon:     TImage;
    FVkDlsIcon:      TImage;
    // vkBasalt Reshade effects MD3 list (replaces dual listboxes)
    FVkReshadePB:    TPaintBox;
    FVkReshadeSB:    TScrollBar;
    FVkReshadeScrollPos: Integer;
    FVkReshadeHoverIdx:  Integer; }
    // Moved to public:
    {     FOsScrollBox:    TScrollBox;
    FOsBgPanel:      TPanel;     // inner panel — paints BG color reliably in Qt6
    FOsGpuCard:      TPanel;
    FOsOptionsCard:  TPanel;
    FOsBuildCard:    TPanel;
    FOsBuildLbl:     TLabel;
    FOsStatusCard:   TPanel;
    FOsOptiSec:      TPanel;   // replaces optiscalerGroupBox as visual container
    FOsImgSec:       TPanel;   // replaces imgmenuGroupBox
    FOsFakeSec:      TPanel; }

    // Moved to public:
    {     // Metrics tab card redesign
    FMtScrollBox:    TScrollBox;
    FMtBgPanel:      TPanel;
    FMtGpuCard:      TPanel;
    FMtCpuCard:      TPanel; }

    // Custom env groupbox (Tweaks tab)

    // Moved to public:
    {     FOsStatDots:     array[0..5] of TShape;   // 0=OptiScaler 1=FakeNVAPI 2=FSR 3=XeSS 4=DLSS 5=OptiPatcher
    FOsStatNameLbls: array[0..5] of TLabel;
    FOsStatVerLbls:  array[0..5] of TLabel; }

    // Moved to public:
    {     FNavToolBtns:    array[0..3] of TSpeedButton;
    FNavToolEnabled: array[0..3] of Boolean;
    FNavToolImgListSmall: TImageList; }  // smaller ON/OFF icons for collapsed nav

    // Moved to public:
    {     // FPS Limit custom input (replaces chip grid)
    FFpsLimitEdit:   TEdit;              // comma-separated FPS values
    FFpsLimitTitleLbl: TLabel;
    FFpsLimitHintLbl:  TLabel; }

    // Moved to public:
    {     // Home tab
    FHomeTabSheet:     TTabSheet;
    FHomeModDots:      array[0..11] of TShape;   // status dots: MangoHud, vkBasalt, OptiScaler, vkSumi
    FHomeModVerLbls:   array[0..11] of TLabel;   // version text
    FHomeOptiLbls:     array[0..4] of TLabel;   // library version labels: FakeNvAPI, Optipatcher, FSR, XeSS, DLSS
    FHomeLibDots:      array[0..4] of TShape;   // library status dots
    FHomeDepDots:      array[0..7] of TShape;
    FHomeDepLbls:      array[0..7] of TLabel;
    FHomeGlobalBtn:    TPanel;
    FHomeBtnRow:       TPanel;
    FClearConfigBtn:   TPanel;    // Clear configuration button in Home/System card }

    // Moved to public:
    {     // Preset tab code-generated cards
    FPresetLayoutCards:   array[0..4] of TPanel;
    FPresetColorCards:    array[0..3] of TPanel;
    FPresetLayoutSelBars: array[0..4] of TPanel;
    FPresetColorSelBars:  array[0..3] of TPanel;
    FActiveLayoutCard:    Integer;   // -1 = none selected
    FActiveColorCard:     Integer;   // -1 = none selected
    FHoveredPresetCard:   TPanel;    // nil = none hovered }

    // Moved to public:
    {     // Visual tab code-generated cards (2-card layout: [0]=Appearance, [1]=Layout)
    FVisualCards:   array[0..5] of TPanel;
    FVisualGpuBar:  TPanel;
    FVisualHudBar:  TPanel;
    // Visual tab inner section panels (GroupBox-style) within FVisualCards[0]
    // [0]=Orientation [1]=Borders [2]=Background [3]=Fonts [4]=Position [5]=Columns
    FVisualSections: array[0..5] of TPanel;
    FVisualHudSep:   TPanel;  // horizontal separator above HUD row within main card }
    
    // Key capture references — each button shows the captured shortcut in its caption
    // Moved to public: FCaptureBtn
    // Moved to public:
    {     FVisualCaptureBtn:  TBitBtn;
    FLimitCaptureBtn:   TBitBtn;
    FLoggingCaptureBtn: TBitBtn; }
    // Moved to public:
    {     FVkToggleCaptureBtn:    TBitBtn;
    FVkToggleTitleLbl:      TLabel; }
    // Moved to public:
    {     FOsShortcutCaptureBtn:  TBitBtn;
    FCaptureBtn:            TBitBtn; }
    FCaptureForm:       TForm;
    FCaptureRightShift: Boolean;
    FCaptureRightCtrl:  Boolean;
    FCaptureRightAlt:         Boolean;
    FCaptureRightSuper:       Boolean;
    FCaptureLastNativeKeySym: LongWord;
    {$IFDEF LCLqt6}
    FCaptureEventHook:  QObject_hookH;
    {$ENDIF}

    // Moved to public:
    {     // Extras tab code-generated layout
    FExtScrollBox:  TScrollBox;
    FExtBgPanel:    TPanel;
    FExtSysCard:    TPanel;   // wrapper card for systemGroupBox
    FExtLogCard:    TPanel;   // wrapper card for loggingGroupBox }

    // Moved to public:
    {     // vkSumi tab controls
    FVsCards:       array[0..2] of TPanel;
    FVsEnabledCB:   TCheckBox;
    FVsToggleEdit:  TEdit;
    FVsRestoreBtn:      TBitBtn;
    FVsToggleCaptureBtn: TBitBtn;
    FVsToggleTitleLbl:  TLabel;
    FVsLuminanceTitleLbl: TLabel;
    FVsChrominanceTitleLbl: TLabel;
    FVsTrackbars:   array[0..14] of TTrackBar;
    FVsValLabels:   array[0..14] of TLabel;
    FVsNameLabels:  array[0..14] of TLabel;
    FVsScrollBox:   TScrollBox;
    FVsBgPanel:     TPanel; }

    // Moved to public:
    {     // Performance tab code-generated cards
    FPerfCards:   array[0..3] of TPanel;
    FPerfLeftLbl: array[0..2] of TLabel;  // left-section title labels
    FPerfRightLbl:array[0..2] of TLabel;  // right-section title labels
    FVsyncRows:   array[0..1] of TPanel;  // Vulkan/OpenGL row chips
    FPerfInfoSec: TPanel;
    FPerfVsyncSec: TPanel;
    FPerfLimitSec: TPanel;
    FPerfFiltersSec: TPanel; }



    procedure BuildPresetsWrapper;
    procedure AddNavyBgToTab(ATab: TTabSheet);
    procedure PresetCardPaint(Sender: TObject);
    procedure PresetCardClick(Sender: TObject);
    procedure PresetCardMouseEnter(Sender: TObject);
    procedure PresetCardMouseLeave(Sender: TObject);
    function  FindPresetCard(ASender: TObject): TPanel;
    procedure UpdatePresetCardVisuals;
    procedure ProcessSplashLogRaw(const S: string);
    procedure AddSplashLogRaw(const S: string);
    procedure AddSplashLog(const AMsg: string);
    procedure OnSplashDetailsClick(Sender: TObject);
    procedure OnSplashLogFormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure SplashFormPaint(Sender: TObject);
    procedure LoadSteamGamesAsync(Data: PtrInt);
    procedure StartupDownloadsAsync(Data: PtrInt);
    procedure BuildVkSumiTab;
    procedure VkSumiSliderChange(Sender: TObject);
    procedure VsRestoreBtnClick(Sender: TObject);
    procedure VsCompareToggleChange(Sender: TObject);
    procedure VsDaltonizeComboChange(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure InitVisualTab;
    procedure VisualCardPaint(Sender: TObject);
    procedure UpdateVisualCardTheme;
    // Moved to public: CaptureFormKeyDown
    procedure InitPerformanceTab;
    procedure InitExtrasTab;
    procedure InitOptiScalerTab;
    procedure InitLosslessScalingTab;
    procedure BuildFpsLimitEdit;
    procedure UpdatePerfCardTheme;
    procedure UpdateExtrasCardTheme;
    procedure InitMetricsTab;
    procedure InitVkBasaltTab;
    procedure InitTweaksCards;


    procedure InitGamesTab;
    procedure LoadSteamGames;
    procedure RefreshGameCards;
    procedure UpdateGameCardBadge(const AGameName: string);
    procedure GamesScrollBoxResize(Sender: TObject);
    procedure GamesEmptySpaceClick(Sender: TObject);
    procedure GameCardMouseEnter(Sender: TObject);
    procedure GameCardMouseLeave(Sender: TObject);
    procedure GameCardMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure GameCardOpenFolderClick(Sender: TObject);
    procedure GameCardOpenPrefixClick(Sender: TObject);
    procedure GameCardUninstallClick(Sender: TObject);
    procedure AddNonSteamFolderClick(Sender: TObject);
    procedure RemoveFolderMenuItemClick(Sender: TObject);
    procedure LoadNonSteamFolders(var ACardIndex: Integer; const ACardsPerRow, ARowMargin: Integer);
    procedure DrawCardRibbon(Bmp: TBitmap; BadgeMask: Integer);
    function  InsertSpacesInUppercase(const AName: string): string;
    function  SanitizeFileName(const AName: string): string;
    procedure CheckAndUpdateConfigVersion;
  public
    FClearedConfig: Boolean;
    procedure SaveWindowGeometry;
    procedure LoadWindowGeometry;
    function  IsModuleEnabled(const AModuleName: string): Boolean;
    procedure SetModuleEnabled(const AModuleName: string; AEnabled: Boolean);
    procedure CheckAndShowChangelog;
    procedure ShowChangelogAsync(Data: PtrInt);
    procedure CheckAppImageIntegrationAsync(Data: PtrInt);
    procedure DeferredShowChangelogPopup(Data: PtrInt);
    procedure RefreshGameCardsAsync(Data: PtrInt);
    procedure BuildNextGameCardsBatchAsync(Data: PtrInt);
    function  GetMangoHudConfigEnvPrefix: string;
    function  GetMangoHudLaunchEnv: string;
    function  GetVkBasaltConfigEnvPrefix: string;
    function  GetVkPostConfigEnvPrefix: string;
    function  GetVkSumiConfigEnvPrefix: string;
    function  GetVkBasaltLaunchEnv: string;
    function  GetVkPostLaunchEnv: string;
    function  GetVkSumiLaunchEnv: string;
    function  GetLosslessScalingLaunchEnv: string;
    function  GetTweaksLaunchEnv: string;
    function  GetPasCubeUncappedParam: string;
    function  GetPasCubeLosslessParam: string;
    procedure ShowGameThumb(ACard: TPanel);
    procedure ApplyAllCardsDim;
    // Moved to public:
    {     function GetGeneralCheckBox(Index: Integer): TCheckBox;
    function GetGraphicsCheckBox(Index: Integer): TCheckBox;
    function GetPerformanceCheckBox(Index: Integer): TCheckBox;
    function OsHexToKeyStr(const HexStr: string): string; }
    procedure RemoveMangoHudFromFGMod;
    procedure InitCustomEnvGroupBox;
    procedure ApplyCustomEnvTheme;
    procedure CustomEnvAddClick(Sender: TObject);
    procedure CustomEnvRemoveClick(Sender: TObject);
    procedure TweaksGridPrepareCanvas(sender: TObject; aCol, aRow: Integer; aState: TGridDrawState);
    procedure TweaksGridDrawCell(Sender: TObject; aCol, aRow: Integer; aRect: TRect; aState: TGridDrawState);
    procedure TweaksGridMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure TweaksGridResize(Sender: TObject);



    // MD3-style reshade effects list (vkBasalt tab)
    procedure VkReshadeMD3Paint(Sender: TObject);
    procedure VkReshadeMD3MouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure VkReshadeMD3MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure VkReshadeMD3MouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
    procedure VkReshadeMD3ScrollChange(Sender: TObject);
    function TweaksMD3ItemHeight: Integer;
    function TweaksMD3HeaderHeight: Integer;
    procedure ApplyImageAntialiasing;
    
    // Home tab
    procedure InitHomeTab;
    procedure RefreshHomeModuleStatus;
    procedure RefreshHomeDeps;
    procedure HomeDiagramPaint(Sender: TObject);
    procedure HomeBtnRowResize(Sender: TObject);
    procedure HomeGlobalBtnClick(Sender: TObject);
    procedure HomeGameBtnClick(Sender: TObject);
    procedure HomeGlobalBtnEnter(Sender: TObject);
    procedure HomeGlobalBtnLeave(Sender: TObject);
    procedure HomeGameBtnEnter(Sender: TObject);
    procedure HomeGameBtnLeave(Sender: TObject);
    procedure ClearConfigBtnClick(Sender: TObject);
    procedure ClearConfigBtnEnter(Sender: TObject);
    procedure ClearConfigBtnLeave(Sender: TObject);
    procedure HomeChannelComboChange(Sender: TObject);
    function  GetMangoHudVersion: string;
    function  GetVkBasaltVersion: string;
    function  GetVkSumiVersion: string;
    function  GetVkNemuVersion: string;
    procedure RefreshHomeVkNemuStatus;
    function  FindBinPath(const BinName: string): string;
    function  FindLibPath(const LibName: string): string;

    // Keyboard shortcuts
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    
    // Status bar and search
    procedure StatusTimerTick(Sender: TObject);
    procedure ClearSearchHighlights;

    // Navigation label hover helpers
    procedure DoNavLabelMouseEnter(ALabel: TLabel);
    procedure DoNavLabelMouseLeave(ALabel: TLabel);

    // Layout helper
    procedure UnanchorControl(Ctrl: TControl);
    procedure UnanchorAllChildren(AParent: TWinControl);

    // Save helpers (extracted from saveBitBtnClick)
    procedure SaveTweaksConfig;
    procedure SaveOptiScalerConfig(ASilent: Boolean = False);
    procedure SaveVkBasaltConfig;

    // MangoHud config loading helpers
    procedure LoadMangoHudBoolFlag(const ATrimmedLine: string);
    procedure LoadMangoHudKeyValue(const AKey, AValue: string);
    procedure RestoreIfMaximized;
    function  IsOptiScalerActive: Boolean;
    function  GetOptiScalerProxyDll: string;
    function  IsReshadeActive: Boolean;
    function  IsVkBasaltActive: Boolean;
    function  IsVkPostActive: Boolean;
    function  IsVkSumiActive: Boolean;
    function  IsLsfgActive: Boolean;
    procedure WarnIfVkSumiLsfgConflict;
    function  GetReshadeProxyDll: string;
  public
    FLoadingConfig: Boolean;
    FVkNemuSectionLbl:        TLabel;
    FVkNemuToggle:            TToggleSwitch;
    FVkNemuCheckBox:          TCheckBox;
    FVkNemuToggleBtn:         TSpeedButton;
    FVkNemuDivider:           TPanel;
    FVkNemuIdleFpsSpin:       TSpinEdit;
    FVkNemuIdleFpsLbl:        TLabel;
    FVkNemuTimeoutSpin:       TSpinEdit;
    FVkNemuTimeoutLbl:        TLabel;
    FVkNemuInputCombo:        TComboBox;
    FVkNemuInputLbl:          TLabel;
    FVkNemuUnfocusedToggle:   TToggleSwitch;
    FVkNemuUnfocusedCheckBox: TCheckBox;
    FVkNemuDelaySpin:         TSpinEdit;
    FVkNemuDelayLbl:          TLabel;
    FVkNemuFlowCard:          TPanel;
    FIntelCpuOverrideForTest: Integer; // -1: auto, 0: false, 1: true
    FPreviousFilenameIndex: Integer;
    FLastLosslessShowTick: QWord;
    FLastLosslessGame: string;
    FLastOptiScalerShowTick: QWord;
    FLastOptiScalerGame: string;
    autoSaveTimer: TTimer;
    savedStatusTimer: TTimer;
    savedStatusLabel: TLabel;
    // OptiScaler fields (moved from private)
    FOsScrollBox:    TScrollBox;
    FOsBgPanel:      TPanel;
    FOsUpscalerCard: TPanel;
    FOsMethodToggle: TToggleSwitch;
    FOsMethodCards: array[0..3] of TPanel;
    FOsLastMethodIdx: Integer;
    FOsLogoMetrics: array[0..3] of TOpticalLogoMetric;
    FSyncingOsMethodToggle: Boolean;
    FOsGpuCard:      TPanel;
    gpudriverComboBox: TComboBox;
    gpudriverLabel:  TLabel;
    FOsOptionsCard:  TPanel;
    FOsBuildCard:    TPanel;
    FOsBuildLbl:     TLabel;
    FOsStatusCard:   TPanel;
    FOsMainSec:      TPanel;
    FOsSpatialSec:   TPanel;
    FOsTemporalSec:  TPanel;
    FOsImgSec:       TPanel;
    FOsFakeSec:      TPanel;
    FOsMainLbl:      TLabel;
    FOsSpatialLbl:   TLabel;
    FOsTemporalLbl:  TLabel;
    FOsFakeLbl:      TLabel;
    FOsPatcherListBtn: TSpeedButton;
    optiscalerRadioButton: TRadioButton;
    dlssenablerRadioButton: TRadioButton;
    noneUpscalerRadioButton: TRadioButton;
    helixsrRadioButton: TRadioButton;
    dlssnrRadioButton: TRadioButton;
    optiscalerLogoImage: TImage;
    dlssEnablerLogoImage: TImage;
    noneUpscalerLogoImage: TImage;
    helixsrLogoImage: TImage;
    dlssnrLogoImage: TImage;
    helixsrNativeDlssCheckBox: TCheckBox;
    dlssEnablerVersionLabel: TLabel;
    streamlineVersionLabel: TLabel;
    FOptiScalerPngLogo: TPortableNetworkGraphic;
    FDlssEnablerPngLogo: TPortableNetworkGraphic;
    FNoneUpscalerPngLogo: TPortableNetworkGraphic;
    FHelixSrPngLogo: TPortableNetworkGraphic;
    FDlssNrPngLogo: TPortableNetworkGraphic;
    FOptiScalerPngLogoDimmed: TPortableNetworkGraphic;
    FDlssEnablerPngLogoDimmed: TPortableNetworkGraphic;
    FNoneUpscalerPngLogoDimmed: TPortableNetworkGraphic;
    FHelixSrPngLogoDimmed: TPortableNetworkGraphic;
    FDlssNrPngLogoDimmed: TPortableNetworkGraphic;
    FOsStatDots:     array[0..5] of TShape;
    FOsStatNameLbls: array[0..5] of TLabel;
    FOsStatVerLbls:  array[0..5] of TLabel;
    FOsShortcutCaptureBtn:  TBitBtn;
    FCaptureBtn:            TBitBtn;
    FLaunchCommand: string;
    FOptiscalerUpdate: TOptiscalerTab;
    FBenchmarkTimer: TTimer;
    FBenchmarkWasRunning: Boolean;
    FBenchmarkStarted: Boolean;
    FBenchmarkStartTicks: Integer;
    FActiveGameName: string;
    FActiveGameAppId: string;
    FActiveGamePath: string;
    FActiveGameIsNonSteam: Boolean;

    // Home tab fields (moved from private)
    FHomeTabSheet:     TTabSheet;
    FHomeModDots:      array[0..12] of TShape;   // status dots: MangoHud..vkNemu, vkPost
    FHomeModVerLbls:   array[0..12] of TLabel;   // version text
    FHomeOptiLbls:     array[0..4] of TLabel;   // library version labels: FakeNvAPI, Optipatcher, FSR, XeSS, DLSS
    FHomeLibDots:      array[0..4] of TShape;   // library status dots
    FHomeDepDots:      array[0..7] of TShape;
    FHomeDepLbls:      array[0..7] of TLabel;
    FHomeGlobalBtn:    TPanel;
    FHomeBtnRow:       TPanel;
    FClearConfigBtn:   TPanel;    // Clear configuration button in Home/System card

    // vkBasalt/Reshade/Sumi fields (moved from private)
    // MangoHud UI helper fields (moved from private)
    FPresetsBgBox:   TPaintBox;          // full-width navy paintbox background for Presets tab
    FPresetsWrapper: TPanel;             // centered wrapper for the Presets tab content
    // Preset tab code-generated cards
    FPresetLayoutCards:   array[0..4] of TPanel;
    FPresetColorCards:    array[0..3] of TPanel;
    FPresetLayoutSelBars: array[0..4] of TPanel;
    FPresetColorSelBars:  array[0..3] of TPanel;
    FActiveLayoutCard:    Integer;   // -1 = none selected
    FActiveColorCard:     Integer;   // -1 = none selected
    FHoveredPresetCard:   TPanel;    // nil = none hovered
    // Visual tab code-generated cards (2-card layout: [0]=Appearance, [1]=Layout)
    FVisualCards:   array[0..5] of TPanel;
    FVisualGpuBar:  TPanel;
    FVisualHudBar:  TPanel;
    // Visual tab inner section panels (GroupBox-style) within FVisualCards[0]
    // [0]=Orientation [1]=Borders [2]=Background [3]=Fonts [4]=Position [5]=Columns
    FVisualSections: array[0..5] of TPanel;
    FVisualHudSep:   TPanel;  // horizontal separator above HUD row within main card
    FVisualCaptureBtn:  TBitBtn;
    FLimitCaptureBtn:   TBitBtn;
    FLoggingCaptureBtn: TBitBtn;
    FExtGplotLabel:     TLabel;
    FGplotBtn:          TBitBtn;
    benchmarksTabSheet: TTabSheet;
    FPasPlotPanel:      TPasPlotPanel;
    FColumnsMinusBtn:   TBitBtn;
    FColumnsPlusBtn:    TBitBtn;
    // Extras tab code-generated layout
    FExtScrollBox:  TScrollBox;
    FExtBgPanel:    TPanel;
    FExtSysCard:    TPanel;   // wrapper card for systemGroupBox
    FExtLogCard:    TPanel;   // wrapper card for loggingGroupBox
    FExtPlatformSec:   TPanel;
    FExtWineSec:       TPanel;
    FExtGamingSec:     TPanel;
    FExtSessionSec:    TPanel;
    FExtLogTimingsSec: TPanel;
    FExtLogToolsSec:   TPanel;
    FExtTempPillBtn:   TBitBtn;
    // Performance tab code-generated cards
    FPerfScrollBox: TScrollBox;
    FPerfBgPanel:   TPanel;
    FPerfCards:   array[0..3] of TPanel;
    FPerfLeftLbl: array[0..2] of TLabel;  // left-section title labels
    FPerfRightLbl:array[0..2] of TLabel;  // right-section title labels
    FVsyncRows:   array[0..1] of TPanel;  // Vulkan/OpenGL row chips
    FPerfInfoSec: TPanel;
    FPerfVsyncSec: TPanel;
    FPerfLimitSec: TPanel;
    FPerfFrametimeSec: TPanel;
    FVkNemuSec: TPanel;
    FVkNemuPresetBtns: array[0..4] of TBitBtn;
    // Radeon Chill-style Frame Limiter controls
    FChillProfileCards: array[0..3] of TPanel;
    FChillProfileIcons: array[0..3] of TLabel;
    FChillProfileTitles: array[0..3] of TLabel;
    FChillProfileSubs: array[0..3] of TLabel;
    FFrameLimiterMasterToggle: TToggleSwitch;
    FLastChillProfileIdx: Integer;
    FSavedChillMaxFps: Integer;
    FSyncingFrameLimiterToggle: Boolean;
    FSyncingMangoHudToggle: Boolean;
    FSyncingVkSumiToggle: Boolean;
    FSyncingTweaksToggle: Boolean;
    FChillLimitsCard: TPanel;
    FChillLimitsHdr: TLabel;
    FChillMinTitleLbl: TLabel;
    FChillMinSubLbl: TLabel;
    FChillMinUnitLbl: TLabel;
    FChillMinSlider: TTrackBar;
    FChillMaxTitleLbl: TLabel;
    FChillMaxSubLbl: TLabel;
    FChillMaxUnitLbl: TLabel;
    FChillMaxSlider: TTrackBar;
    FChillMaxSpin: TSpinEdit;
    FChillMangoWarnLbl: TLabel;
    FUpdatingChillLimits: Boolean;
    FChillActiveProfileIdx: Integer;
    FPerfFiltersSec: TPanel;
    FFpsPresetChips: array[0..3] of TBitBtn;
    // FPS Limit custom input (replaces chip grid)
    FFpsLimitEdit:   TEdit;              // comma-separated FPS values
    FFpsLimitTitleLbl: TLabel;
    FFpsLimitHintLbl:  TLabel;
    // Metrics tab card redesign
    FMtScrollBox:    TScrollBox;
    FMtBgPanel:      TPanel;
    FMtGpuCard:      TPanel;
    FMtCpuCard:      TPanel;
    FMtMemCard:      TPanel;
    // vkBasalt tab redesign
    FVkReshadeCard:  TPanel;
    FVkBuiltinCard:  TPanel;
    FVkPipelineCard: TPanel;
    FVkPipelinePB:   TPaintBox;
    FVkPipelineSB:   TScrollBar;
    FVkPipelineScrollPos: Integer;
    FPipelineEffects: TStringList;
    FVkToggleCard:   TPanel;
    FVkAvHdrLbl:     TLabel;
    FVkActHdrLbl:    TLabel;
    // Fresh value labels (avoid LFM reparenting issues)
    FVkCasValLbl:    TLabel;
    FVkFxaaValLbl:   TLabel;
    FVkSmaaValLbl:   TLabel;
    FVkDlsValLbl:    TLabel;
    // Custom icons for built-in effects
    FVkCasIcon:      TImage;
    FVkFxaaIcon:     TImage;
    FVkSmaaIcon:     TImage;
    FVkDlsIcon:      TImage;
    FVkLutIcon:      TImage;
    FVkLutLabel:     TLabel;
    FVkLutPathEdit:  TEdit;
    FVkLutBrowseBtn: TBitBtn;
    FVkLutClearBtn:  TBitBtn;
    // vkBasalt Reshade effects MD3 list (replaces dual listboxes)
    FVkReshadePB:    TPaintBox;
    FVkReshadeSB:    TScrollBar;
    FVkReshadeScrollPos: Integer;
    FVkReshadeHoverIdx:  Integer;
    // vkSumi tab controls
    FVsCards:       array[0..3] of TPanel;
    FVsEnabledCB:   TCheckBox;
    FVsToggleEdit:  TEdit;
    FVsRestoreBtn:      TBitBtn;
    FVkRestoreBtn:      TBitBtn;
    FVsToggleCaptureBtn: TBitBtn;
    FVsToggleTitleLbl:  TLabel;
    FVsToggleKeyLbl:    TLabel;
    FVsLuminanceTitleLbl: TLabel;
    FVsChrominanceTitleLbl: TLabel;
    FVsTrackbars:   array[0..14] of TTrackBar;
    FVsValLabels:   array[0..14] of TLabel;
    FVsNameLabels:  array[0..14] of TLabel;
    FVsScrollBox:   TScrollBox;
    FVsBgPanel:     TPanel;
    FVsCompareCB:   TCheckBox;
    FVsCompareToggle: TControl;
    FVsDaltonizeLabel: TLabel;
    FVsDaltonizeCombo: TComboBox;
    FLastVkSumiLsfgWarnTick: QWord;
    FVsStatusCard:      TPanel;
    FMhClassicMasterToggle: TToggleSwitch;
    FVsMasterToggle:    TToggleSwitch;
    FTweaksHeaderBar:   TPanel;
    FTweaksHeaderTitleLbl: TLabel;
    FTweaksMasterToggle: TToggleSwitch;
    FVsStatusTitleLbl:  TLabel;
    FVsStatDot:         TShape;
    FVsStatNameLbl:     TLabel;
    FVsStatVerLbl:      TLabel;
    FVkReshadeSyncBtn:      TBitBtn;  // Sync/update reshade shaders button
    FVkToggleCaptureBtn:    TBitBtn;
    FVkToggleTitleLbl:      TLabel;
    FVkToggleLabel:         TLabel;
    FReshadeProgressBar: TProgressBar;
    FReshadePhaseLabel: TLabel;
    FReshadeDownloadedOnFirstShow: Boolean;
    FAutoDownloadingReshade: Boolean;
    FOsDriverLoading: Boolean;
    FCustomSec:       TPanel;
    FCustomListBox:   TListBox;
    FTweaksGrid:       TStringGrid;

    // Tweaks tab MD3-style custom list (replaces TStringGrid)
    FTweaksPaintBox:   TPaintBox;
    FTweaksScrollBar:  TScrollBar;
    FTweaksScrollPos:  Integer;
    FTweaksHoverIdx:   Integer;
    FArgsPaintBox:     TPaintBox;
    FArgsScrollBar:    TScrollBar;
    FArgsScrollPos:    Integer;
    FArgsHoverIdx:     Integer;
    FTweaksCopiedRowIdx: Integer;
    FTweaksCopiedIsArgs: Boolean;
    FTweaksCopiedTimer:  TTimer;
    FTweaksCatExpanded: array[0..3] of Boolean; // General, Graphics, Performance, Latency reduction
    FAntilagCheckBox:  TCheckBox;  // ENABLE_LAYER_MESA_ANTI_LAG=1
    FFSR4UpgradeCheckBox: TCheckBox;   // PROTON_FSR4_UPGRADE=1
    FDLSSUpgradeCheckBox: TCheckBox;   // PROTON_DLSS_UPGRADE=1
    FXeSSUpgradeCheckBox: TCheckBox;   // PROTON_XESS_UPGRADE=1
    FReEngineRTCheckBox: TCheckBox;    // RE Engine RT workaround
    FLowLatencyCheckBox: TCheckBox;
    FLowLatencyReflexCheckBox: TCheckBox;
    FLowLatencySpoofNvidiaCheckBox: TCheckBox;
    FLowLatencyHideAmdGpuCheckBox: TCheckBox;
    FProtonVkd3dLowLatencyCheckBox: TCheckBox; // PROTON_VKD3D_LOWLATENCY=1 and PROTON_DXVK_LOWLATENCY=1
    FProtonLocalShaderCacheCheckBox: TCheckBox; // PROTON_LOCAL_SHADER_CACHE=1
    FProtonDiscordBridgeCheckBox: TCheckBox;   // PROTON_DISCORD_BRIDGE=1
    FProtonVkd3dHeapCheckBox: TCheckBox;       // VKD3D_CONFIG=descriptor_heap
    FNvidiaDlssRROverrideCheckBox: TCheckBox;  // NGX_DLSS_RR_OVERRIDE=on
    FVkd3dRtasSizeMultCheckBox: TCheckBox;     // VKD3D_RTAS_SIZE_MULT
    FVkd3dRtasSizeMultValue: string;
    FProtonZludaCheckBox: TCheckBox;           // PROTON_ZLUDA=1
    FProtonSonyWinDevNamesCheckBox: TCheckBox; // PROTON_SONY_WINDOWS_DEVICE_NAMES=1
    FProtonSteamInputXboxCheckBox: TCheckBox;  // PROTON_STEAM_INPUT_XBOX_PROMPTS=1
    FProtonSonyAutoXInputCheckBox: TCheckBox;  // PROTON_SONY_AUTO_XINPUT=0
    FProtonSonyHidrawXInputCheckBox: TCheckBox;// PROTON_SONY_HIDRAW_XINPUT=1
    FProtonDualSenseNonEvCheckBox: TCheckBox;  // PROTON_DUALSENSE_HAPTICS_PREFER_NON_EVENT=1
    FProtonSpatialSoundCheckBox: TCheckBox;     // PROTON_SPATIAL_SOUND=1
    FProtonVistaFileDialogCheckBox: TCheckBox;  // PROTON_USE_VISTA_FILE_DIALOG=1
    FProtonNgxUpdaterCheckBox: TCheckBox;       // PROTON_ENABLE_NGX_UPDATER=1
    FProtonDualSenseSpeakerCheckBox: TCheckBox; // PROTON_DUALSENSE_SPEAKER=0
    FProtonVkd3dDescHeapCheckBox: TCheckBox;    // PROTON_VKD3D_DESCRIPTOR_HEAP=1
    FGamesHelper:      TObject;
    FGameHubHelper:    TObject;
    FBasaltHelper:     TObject;
    FMangoHelper:      TObject;
    FTweaksHelper:     TObject;
    FTabAnimator:      TTabEntranceAnimator;
    FLastAnimatedTab:  TTabSheet;
    FSwitchingNavSection: Boolean;
    FPreparedTab: TTabSheet;
    FActiveTabPrepared: Boolean;
    FOptiScalerHelper: TObject;
    FHomeHelper:       TObject;

    // Navigation rail fields (moved from private)
    FNavItems:       array of TPanel;    // item panels
    FNavIndicators:  array of TShape;    // left indicator bars
    FNavIcons:       array of TLabel;    // unicode icon labels
    FNavImgIcons:    array of TImage;    // PNG image icons
    FNavIconActive:  array of Boolean;   // loaded icon variant per item
    FNavLabels:      array of TLabel;    // caption labels
    FNavActive:      Integer;            // index of active item (-1 = none)
    FNavHoveredIdx:  Integer;            // index of hovered item (-1 = none)
    FNavClickCBs:    array of TNotifyEvent; // click callbacks per item
    FNavCollapsed:   Boolean;            // sidebar collapsed state
    FNavToggleBtn:   TSpeedButton;       // collapse/expand button
    FNavSmallIcon:   TImage;             // small app icon shown when collapsed
    FOptiScalerImg:  TImage;             // custom image for optiscaler icon
    FMangoHudImg:    TImage;             // custom image for mangohud icon
    FNavAnimTimer:   TTimer;             // sidebar animation timer
    FNavAnimTarget:  Integer;            // animation target width
    FNavAnimCurrent: Integer;            // animation current width (fixed-point *10)
    FNavAnimFromWidth: Integer;          // animation starting width
    FNavAnimStartTick: QWord;            // animation start timestamp
    FNavAnimLastTick:  QWord;            // previous animation tick timestamp
    FPerfNavName: string;
    FPerfNavStartTick: QWord;
    FPerfNavIdleQueued: Boolean;

     // Settings button (bottom of sidebar)
    FSettingsIconLbl: TLabel;
    FDepsMenuItem:       TMenuItem;  // dependency status item inside settingsMenu
    FWinePrefixMenuItem: TMenuItem;  // Wine Prefix menu item inside settingsMenu
    FCubeAutoLaunchItem: TMenuItem;  // settings menu toggle for auto-launch of cube
    FCreateSteamShortcutItem: TMenuItem; // settings menu item to create steam shortcut
    FLaunchSplashItem:   TMenuItem;  // settings menu toggle for launch splash screen
    FModulesMenuItem:    TMenuItem;  // settings menu item to manage integrations / modules
    FTargetExeMenuItem:  TMenuItem;  // per-game manual target exe item inside popsaveMenu
    FUserThemesFolderMenuItem: TMenuItem; // MangoHud Next user themes folder item inside popsaveMenu
    FOptiScalerPlaceholder: TPanel;
    FLosslessPlaceholder:   TPanel;
    FVkBasaltPlaceholder:   TPanel;
    FReshadePlaceholder:    TPanel;
    FVkSumiPlaceholder:     TPanel;
    FHowToMenuItem:      TMenuItem;  // "How to Use" shortcut inside settings menu
    FCubeAutoLaunch:     Boolean;    // whether to auto-launch pascube/vkcube
    FShowLaunchSplash:   Boolean;    // whether to show launch splash screen on game start
    FPromotingProfile:   Boolean;    // guard against re-entrant profile promotion

    FNavToolEnabled: array[0..3] of Boolean;
    FNavHelper:      TObject;            // cached sidebar nav helper

    FGamesScrollBox: TScrollBox;
    FGamesPanel: TPanel;
    FGamesLoaded: Boolean;
    FCoverThread: TThread;
    FGameDiscoveryThread: TThread;
  FClosing: Boolean;  // true when form is closing — threads check this
    FHoveredCard:    TPanel;    // card currently under mouse
    FHoverBrightness: Integer; // 0..100 progress (kept for diagnostics)
    FHoverDir:       Integer;  // +1 expand, -1 shrink
    FHoverTimer:     TTimer;   // drives hover scale animation
    FHoverBaseLeft:  Integer;  // original Left of hovered card before expansion
    FHoverBaseTop:   Integer;  // original Top of hovered card before expansion
    FHoverStartTick: QWord;    // hover transition start timestamp
    FHoverLastTick:  QWord;    // previous hover tick timestamp
    FHoverStartExpand: Double; // scale expansion at transition start
    FHoverTargetExpand: Double;// target expansion (0 or SEL_EXPAND)
    FHoverCurrentExpand: Integer;
    FInReflow:       Boolean;  // true while ReflowGamesGrid is running
    FReflowCount:    Integer;  // debug: how many reflows in a row
    FCardPanels:  TList;    // ordered list of game card TPanels
    FOrigCovers:  TList;    // parallel list of TLazIntfImage originals (owned)
    FNonSteamCoverThread: TThread;  // background thread for non-Steam cover downloads
    // Moved to public:
    {     FActiveGameName:    string;   // non-empty when editing a game-specific config
    FActiveGameIsNonSteam: Boolean; } // true when editing a non-steam game config
    FPreviewBtn:        TBitBtn;  // bottom-bar quick preview button (pascube/vkcube)
    FFADock:            TFloatingActionDock;      // floating action pill-dock
    FFloatingToast:     TFloatingToast;           // floating warning/error toast overlay
    FFloatingProgress:  TFloatingProgressBanner;  // floating download progress banner
    FGameThumbBmp:       TBitmap;              // game cover drawn on the sidebar paintbox
    FGlobalCardThumbBmp: TBitmap;              // Global Config card drawn on the sidebar paintbox
    FGameThumbFlying:    Boolean;              // true while card cover is flying into sidebar slot
    FGlobalThumbPng:    TPortableNetworkGraphic; // global-config icon (white, transparent)
    FSidebarThumbCache: TBitmap;
    FSidebarThumbCacheSrc: TObject;
    FSidebarThumbCacheMode: Integer;
    FSidebarThumbCacheW: Integer;
    FSidebarThumbCacheH: Integer;
    FSidebarThumbCacheCollapsed: Boolean;
    FSidebarThumbCacheBg: TColor;
    FSidebarThumbCacheBuilds: Integer;
    FSidebarThumbCacheHits: Integer;
    FGameCardMenu: TPopupMenu;      // right-click context menu for game cards
    FRemoveFoldersMenu: TPopupMenu;  // right-click context menu for Add Non-Steam Folder card
    FGamesPopupMenu: TPopupMenu;     // contextual menu for Games tab floating dock
    FOpenPrefixMenuItem: TMenuItem;  // hidden for non-Steam cards
    FCloneGlobalMenuItem: TMenuItem;
    FUninstallMenuItem: TMenuItem;
    FUninstallSeparatorMenuItem: TMenuItem;
    FSetCoverMenuItem: TMenuItem;    // import custom cover art
    FSetCoverFileMenuItem: TMenuItem; // import cover from local file
    FSetCoverUrlMenuItem: TMenuItem;  // import cover from URL
    FResetCoverMenuItem: TMenuItem;  // reset cover to local/fallback art
    FRightClickedCard: TPanel;      // card that triggered the context menu
    FGameMenuImgList: TImageList;   // icons for the game card context menu
    FMangoIconGfx: TPortableNetworkGraphic;  // cached badge icon for MangoHud
    FOptiIconGfx:  TPortableNetworkGraphic;
  public
    FLosslessScalingHelper: TObject;
    FReshadeHelper: TObject;
    FMangoHudMissingBanner: TPanel;
    FMangoHudNextMissingBanner: TPanel;
    FVkBasaltMissingBanner: TPanel;
    FReshadeMissingBanner:  TPanel;
    FVkSumiMissingBanner: TPanel;
    FTweaksMissingBanner: TPanel;
    FGameProfilePill: TGameProfilePill;
    FMangoHudEngine: TMangoHudEngine;
    FMangoHudEnginePill: TMangoHudEnginePill;
    FMangoHudNextUi: TMangoHudNextUiHelper;
    nextPresetTabSheet, nextDesignerTabSheet, nextSettingsTabSheet: TTabSheet;
    FRuntimeProfileItem: TMenuItem;
    FRuntimeProfile: Boolean;
    FGamepadNavItem: TMenuItem;
    FGamepadNavEnabled: Boolean;
    FGamepadInput: TGamepadInput;
    FGamepadNav: TGamepadNavManager;
    FGamepadPollTimer: TTimer;
    FGameSpecificMenuItem: TMenuItem;
    FTweaksBannerPinned: Boolean;
    FDlssNrMissingBanner: TPanel;
    // Global blue update notification banner (above goverlayPageControl)
    FGlobalUpdateBanner: TPanel;
    FGlobalUpdateAccentBar: TPanel;
    FGlobalUpdateTitleLbl: TLabel;
    FGlobalUpdateSubLbl: TLabel;
    FGlobalUpdateBtn: TBitBtn;
    FGlobalUpdateDismissBtn: TBitBtn;
    FGlobalUpdateProgressBar: TProgressBar;
    FGlobalUpdateStatusLbl: TLabel;
    FPendingUpdates: TPendingUpdateArray;
    FManualUpdateThread: TThread;
    FLosslessMissingBanner: TPanel;
    FOptiMissingBanner: TPanel;
    FCachedMissingDeps: TStringList;
    FCachedDepsValid: Boolean;
    FCachedMangoHudNextValid: Boolean;
    FCachedMangoHudNextAvailable: Boolean;
    FMockMangoHudInstalled: Integer; // -1 = real detection, 0 = mock missing, 1 = mock installed
    FMockMangoHudNextInstalled: Integer; // -1 = real detection, 0 = mock missing, 1 = mock installed
    FMockVkBasaltInstalled: Integer; // -1 = real detection, 0 = mock missing, 1 = mock installed
    FMockReShadeInstalled: Integer;  // -1 = real detection, 0 = mock missing, 1 = mock installed
    FMockVkSumiInstalled: Integer;   // -1 = real detection, 0 = mock missing, 1 = mock installed
    FMockDlssNrModelReady: Integer; // -1 = real detection, 0 = mock missing, 1 = mock ready
    property SplashForm: TForm read FSplashForm;
    property SplashBrandingImage: TImage read FSplashBrandingImage;
    procedure RuntimeProfileMenuItemClick(Sender: TObject);
    procedure LoadRuntimeProfileConfig;
    procedure SaveRuntimeProfileConfig;
    procedure GamepadNavMenuItemClick(Sender: TObject);
    procedure LoadGamepadNavConfig;
    procedure SaveGamepadNavConfig;
    procedure GamepadPollTimerTick(Sender: TObject);
    procedure UseGlobalBtnClick(Sender: TObject);
    procedure UseCustomProfileClick(Sender: TObject);
    procedure UpdateGameProfileStatusUI;
    procedure UpdateMangoHudEnginePillUI;
    procedure MangoHudEnginePillChanged(Sender: TObject);
    procedure MangoHudNextConfigSaved(Sender: TObject);
    procedure ApplyMangoHudEngineTabs;
    procedure HideMangoHudNextTabs;
    function  IsActivePageMangoHudNext: Boolean;
    procedure SyncMangoHudBackendToBgmodConfigs(AEngine: TMangoHudEngine);
    procedure EnsureActiveGameProfilePromoted;
    procedure ShowBootSplash(const AStatus: string);
    procedure UpdateBootSplash(APercent: Integer; const AStatus: string);
    procedure HideBootSplash;
    destructor Destroy; override;
    procedure InvalidateDependenciesCache;
    function GetCachedMissingDeps: TStringList;
    function GetActiveTabConfigFile: string;
    function GetActiveTabLogFile: string;
    procedure RefreshOsStatusDots;
    procedure RefreshHomeOptiStatus;
    procedure RefreshHomeMakoStatus;
    procedure PerfCardPaint(Sender: TObject);
    procedure TweaksCheckChange(Sender: TObject);
    procedure SyncTweaksGridFromCheckBoxes;
    // MD3-style tweaks list (replaces grid)
    procedure InitTweaksMD3;
    procedure TweaksMD3Paint(Sender: TObject);
    procedure TweaksMD3MouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure TweaksMD3MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure TweaksMD3MouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
    procedure TweaksMD3ScrollChange(Sender: TObject);
    procedure TweaksMD3FABClick(Sender: TObject);
    procedure TweaksMD3MouseLeave(Sender: TObject);
    procedure ArgsMD3Paint(Sender: TObject);
    procedure ArgsMD3MouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure ArgsMD3MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure ArgsMD3MouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
    procedure ArgsMD3ScrollChange(Sender: TObject);
    procedure ArgsMD3MouseLeave(Sender: TObject);
    procedure TweaksMD3CopiedTimer(Sender: TObject);
    procedure TriggerTabEntranceAnimation;
    procedure AnimateTabMethodChange(ATab: TTabSheet; AExcludeCtrl: TControl = nil);

    function IsMangoHudInstalled: Boolean;
    function IsMangoHudNextInstalled: Boolean;
    function IsVkBasaltInstalled: Boolean;
    function IsReShadeInstalled: Boolean;
    function IsVkSumiInstalled: Boolean;
    function IsGamemodeInstalled: Boolean;
    procedure UpdateToolMissingDependencyBanners;
    procedure RecheckDependenciesClick(Sender: TObject);
    procedure ViewStatusClick(Sender: TObject);
    procedure EnsureGlobalUpdateBanner;
    procedure ShowGlobalUpdateBanner(const AItems: TPendingUpdateArray);
    procedure HideGlobalUpdateBanner;
    procedure UpdateGlobalUpdateBannerTheme;
    procedure ReflowGlobalUpdateBanner;
    procedure GlobalUpdateBtnClick(Sender: TObject);
    procedure GlobalUpdateDismissBtnClick(Sender: TObject);
    procedure OnManualUpdateBatchTerminate(Sender: TObject);
    function CreateDependencyWarningBanner(AParent: TWinControl; const AToolName, AFlatpakCmd, ANativePkg: string; AOnRecheck, AOnStatus: TNotifyEvent): TPanel;
    procedure EnsureTweaksMissingBanner;
    procedure ShowTweaksMissingBanner(const ATitle, ADesc: string; APinned: Boolean = False);
    procedure HideTweaksMissingBanner;
    function IsCursorOverTweaksBanner: Boolean;

    function IsOptiScalerInstalled: Boolean;
    function IsDlssEnablerInstalled: Boolean;
    function IsHelixSrInstalled: Boolean;
    procedure ShowStatusMessage(const AMessage: string; ADuration: Integer = 3000);
    function GetGeneralCheckBox(Index: Integer): TCheckBox;
    function GetGraphicsCheckBox(Index: Integer): TCheckBox;
    function GetPerformanceCheckBox(Index: Integer): TCheckBox;
    function OsHexToKeyStr(const HexStr: string): string;
    procedure PresetsBgBoxPaint(Sender: TObject);
    procedure PresetsWrapperPaint(Sender: TObject);
    procedure BuildNavRail;
    procedure BuildSettingsButton;
    procedure RestoreNavRailColors;
    procedure SettingsBtnMouseEnter(Sender: TObject);
    procedure SettingsBtnMouseLeave(Sender: TObject);
    procedure SettingsBtnClick(Sender: TObject);
    procedure CubeAutoLaunchMenuItemClick(Sender: TObject);
    procedure CreateSteamShortcutMenuItemClick(Sender: TObject);
    procedure LaunchSplashMenuItemClick(Sender: TObject);
    procedure LoadLaunchSplashConfig;
    procedure SaveLaunchSplashConfig;
    procedure ModulesMenuItemClick(Sender: TObject);
    procedure ManageModulesClick(Sender: TObject);
    procedure EnableUpscalersModuleClick(Sender: TObject);
    procedure EnableFrameGenModuleClick(Sender: TObject);
    procedure EnablePostProcessingModuleClick(Sender: TObject);
    procedure EnableReshadeModuleClick(Sender: TObject);
    procedure EnableVkSumiModuleClick(Sender: TObject);
    procedure EnableVkBasaltModuleClick(Sender: TObject);
    procedure UpdateTabModulePlaceholders;
    procedure EnsureModulePlaceholder(ATabSheet: TTabSheet; const AModuleName, ATitle, ADesc: string; var APlaceholder: TPanel);
     procedure BenchmarkTimerTick(Sender: TObject);
     procedure CopyPasCubeLogs;
     procedure UpdateGamesNavItemCaption;
    function  GetGameToolEnabled(const AGameName: string; AToolIdx: Integer): Boolean;
    procedure SetGameToolEnabled(const AGameName: string; AToolIdx: Integer; AEnabled: Boolean);
    procedure ApplyToolEnabledState(AToolIdx: Integer; AEnabled: Boolean);
    function  ActiveToolIndex: Integer;
    procedure SetSaveBtnEnabled(AEnabled: Boolean);
    procedure SetControlTreeEnabled(ACtrl: TWinControl; AEnabled: Boolean);
    procedure PatchGameFGModWineDllOverrides(const AFGModFile: string; AEnabled: Boolean);
    procedure PatchGameFGModConditionalExport(const AFGModFile, AConditionalLine, ASearchKey: string);
    procedure PatchGameFGModConfigPath(const AFGModFile, AEnvVar, AConfigPath: string);
    procedure RemoveTweaksFromGameFGMod(const AFGModFile: string);
    procedure RemoveOptiScalerGameFiles(const AGameCfgDir: string);
    procedure CopyOptiScalerGameFiles(const AGameCfgDir: string);
    procedure NavItemClick(Sender: TObject);
    procedure NavItemMouseEnter(Sender: TObject);
    procedure NavItemMouseLeave(Sender: TObject);
    procedure NavItemPaint(Sender: TObject);
    procedure NavToggleClick(Sender: TObject);
    procedure NavAnimTick(Sender: TObject);
    procedure ApplyNavWidth(AWidth: Integer; AReflowActive: Boolean = True);
    procedure PerfNavBegin(const AName: string);
    procedure PerfNavPhase(const APhase: string);
    procedure PerfNavQueueIdle;
    procedure PerfNavIdleCallback(AData: PtrInt);
    procedure InvalidateSidebarThumbCache;
    procedure ApplyNavCollapsed;
    function  GetLaunchCommand: string;
    function  GetGameConfigDir(const AGameName: string): string;
    function  GetGameLogDir(const AGameName: string): string;
    function  GetMangoHudContextDir: string;
    function  SaveMangoHudConfigToFile(const ADestFile: string): Boolean;
    procedure SaveMangoHudConfigDialog;
    function  LoadMangoHudConfigFromFile(const ASourceFile: string): Boolean;
    procedure LoadMangoHudConfigDialog;
    procedure LoadGameToggleStates;
    procedure ReflowActiveTabContent(AContentW, AContentH: Integer);
    procedure ReflowPresetTab(AContentW: Integer);
    procedure ReflowVisualTab(AContentW, AContentH: Integer);
    procedure ReflowPerformanceTab(AContentW, AContentH: Integer);
    procedure FpsPresetChipClick(Sender: TObject);
    procedure ReflowOptiScalerTabNew(AContentW: Integer);
    procedure ReflowLosslessScalingTab(AContentW: Integer);
    procedure ReflowMetricsTab(AContentW: Integer);
    procedure ReflowExtrasTab(AContentW: Integer);
    procedure ReflowVkBasaltTab(AContentW: Integer);
    procedure ReflowVkSumiTab(AContentW: Integer);
    procedure StartCube;
    procedure StopCube;
    procedure ReflowGamesGrid;
    procedure LoadGlobalThumb;
    procedure ShowHomeTab(Sender: TObject = nil);
    procedure VkRestoreBtnClick(Sender: TObject);
    procedure VkLutBrowseBtnClick(Sender: TObject);
    procedure VkLutClearBtnClick(Sender: TObject);
    procedure EnsureGameFGModOptiScalerConditional(const AFGModFile: string);
    procedure SetNavActive(AIndex: Integer);
    procedure GameCardClick(Sender: TObject);
    procedure ShowRemoveFoldersMenu(Sender: TObject; X, Y: Integer);
    procedure ShowGamesPopupMenu;
    procedure CoverThreadTerminated(Sender: TObject);
    function  SearchSteamStoreGame(const AGameName: string; out AAppId: string): Boolean;
    function  DownloadSteamCover(const AAppId, ACachePath: string): Boolean;
    function  CleanGameNameForSearch(const AName: string): string;
    function  SearchWebCover(const AGameName, ACachePath: string): Boolean;
    function  FindFileInDir(const ADir, AFileName: string): string;
    procedure UpdateGameContextLabel;
    procedure PreviewBtnClick(Sender: TObject);
    procedure HideGameThumb;
    function  GetGameThumbRect(ABmpW, ABmpH: Integer): TRect;
    procedure ApplyCardBrightness(ACard: TPanel; BrightFactor: Integer);
    procedure HoverTimerTick(Sender: TObject);
    function ParseAcfValue(const AContent, AKey: string): string;
    procedure GetSteamLibraries(Libraries: TStringList);
    function GetAppBaseDir: string;
    procedure UpdateGlobalEnableMenuItemVisibility;
    procedure UpdateCommandPanelRightAnchor(AButtonsVisible: Boolean);
    procedure InitFloatingDock;
    procedure DockPreviewClick(Sender: TObject);
    procedure DockMenuClick(Sender: TObject);
    procedure DockAddClick(Sender: TObject);
    procedure DockFinishClick(Sender: TObject);
    procedure optiscalerTabSheetShow(Sender: TObject);
    procedure losslessScalingTabSheetShow(Sender: TObject);
    procedure frameLimiterTabSheetShow(Sender: TObject);
    procedure FrameLimiterScrollBoxResize(Sender: TObject);
    procedure ReflowFrameLimiterTab;
    procedure ApplyFrameLimiterTheme;
    procedure VkNemuPresetClick(Sender: TObject);
    procedure UpdateVkNemuPresetHighlight;
    function  GetPrimaryMonitorRefreshHz: Integer;
    function  GetActiveMangoHudMaxFps: Integer;
    procedure SetActiveMangoHudMaxFps(AVal: Integer);
    procedure ChillProfileCardClick(Sender: TObject);
    procedure FrameLimiterMasterToggleChange(Sender: TObject);
    procedure ChillMinSliderChange(Sender: TObject);
    procedure ChillMinSpinChange(Sender: TObject);
    procedure ChillMaxSliderChange(Sender: TObject);
    procedure ChillMaxSpinChange(Sender: TObject);
    procedure SyncChillLimitsFromState;
    procedure UpdateChillMangoWarning;
    procedure ChillProfileCardPaint(Sender: TObject);
    procedure ActiveTabShow(Sender: TObject);
    procedure PrepareActiveTabShow(AForce: Boolean = False);
    procedure BeginTabVisibilityBatch;
    procedure EndTabVisibilityBatch;
    procedure goverlayPageControlChange(Sender: TObject);
    function  CloneGlobalConfigToGame(const AGameName: string; const AGamePath: string = ''): Boolean;
    procedure GameCardCloneGlobalClick(Sender: TObject);
    procedure GameCardSetCoverClick(Sender: TObject);
    procedure GameCardSetCoverUrlClick(Sender: TObject);
    procedure GameCardResetCoverClick(Sender: TObject);

    // Exposed vkBasalt/Reshade/Sumi methods
    procedure SubCardPaint(Sender: TObject);
    procedure CaptureBtnClick(Sender: TObject);
    procedure ResetCaptureModifierState;
    procedure TrackCaptureNativeKeySym(ANativeVirtualKey: LongWord; AIsPress: Boolean);
    {$IFDEF LCLqt6}
    function CaptureFormQtEventFilter(Sender: QObjectH; Event: QEventH): Boolean; cdecl;
    {$ENDIF}
    procedure CaptureFormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure GplotBtnClick(Sender: TObject);
    procedure SaveVkSumiConfig;
    procedure ReflowSliderInSection(ASec: TPanel; AIndex: Integer);
    procedure UpdateGenericCardTheme(Card: TPanel);
    procedure ReshadeGitProgress(APhase: string; APercent: Integer);
    procedure UpdateVkNemuFlowDiagram;
    function  IsActiveGameUsingCustomProfile: Boolean;
    function  GetEffectiveGameName: string;
    function  GetEffectiveConfigDir: string;
    procedure SyncActiveConfigFilePaths;
    procedure ReloadActiveProfileUI;
  end;





procedure ListFilesToListBox(const BaseDir: string; ListBox: TListBox; const FilterExts: array of string; const Recursive: Boolean = True; const SkipDotDirs: Boolean = True);
procedure CleanupUnsolicitedDesktopFiles;

var
  goverlayform: Tgoverlayform;

  // ============================================================================
  // DESIGN SYSTEM CONSTANTS
  // ============================================================================
var
  // ============================================================================
  // APPLICATION STATE AND VERSION
  // ============================================================================
  GVERSION: string;                     // Current Goverlay version
  GCHANNEL: string;                     // Release channel (stable/git)
  mangohudsel: boolean;                 // MangoHud tab selected
  vkbasaltsel: boolean;                 // vkBasalt tab selected

  // ============================================================================
  // CONFIGURATION FILE PATHS AND FOLDERS
  // ============================================================================
  MANGOHUDCFGFILE: string;              // Path to MangoHud.conf
  MANGOHUDFOLDER: string;               // MangoHud configuration folder
  VKBASALTFOLDER: string;               // vkBasalt configuration folder
  VKBASALTCFGFILE: string;              // Path to vkBasalt.conf
  VKSUMIFOLDER: string;                 // vkSumi configuration folder
  VKSUMICFGFILE: string;                // Path to vkSumi.conf
  GOVERLAYFOLDER: string;               // Goverlay configuration folder
  BLACKLISTFILE: string;                // Path to application blacklist

  // ============================================================================
  // GENERAL UTILITY VARIABLES
  // ============================================================================
  s: string;                            // General purpose string variable
  AUX: string;                          // Auxiliary string variable 1
  AUX2: string;                         // Auxiliary string variable 2
  Color: string;                        // Color value storage

  // ============================================================================
  // MANGOHUD CONFIGURATION - VISUAL SETTINGS
  // ============================================================================
  ORIENTATION, HUDTITLE, BORDERTYPE, HUDALPHA, HUDCOLOR, FONTTYPE, FONTPATH, FONTSIZE, FONTCOLOR, HUDPOSITION, TOGGLEHUD, HIDEHUD, HUDCOMPACT, PCIDEV, TABLECOLUMNS: string;
  OFFSET: string;                       // HUD offset from edge

  // ============================================================================
  // MANGOHUD CONFIGURATION - GPU METRICS
  // ============================================================================
  GPUTEXT, GPUCOLOR: string;            // GPU text label and color
  GPUAVGLOAD, GPULOADCHANGE, GPULOADCOLOR, GPULOADVALUE: string;  // GPU load metrics
  VRAM, VRAMCOLOR, IOCOLOR: string;     // VRAM and I/O settings
  GPUFREQ, GPUMEMFREQ: string;          // GPU frequencies
  GPUTEMP, GPUMEMTEMP, GPUJUNCTEMP: string;  // GPU temperatures
  GPUFAN: string;                       // GPU fan speed
  GPUPOWER: string;                     // GPU power consumption
  GPUTHR, GPUTHRG: string;              // GPU throttling
  GPUMODEL, VULKANDRIVER, GPUVOLTAGE: string;  // GPU info

  // ============================================================================
  // MANGOHUD CONFIGURATION - CPU METRICS
  // ============================================================================
  CPUTEXT, CPUCOLOR: string;            // CPU text label and color
  CPUAVGLOAD, CPULOADCORE: string;      // CPU load metrics
  CPULOADCHANGE, CPULOADCOLOR, CPULOADVALUE: string;  // CPU load display settings
  CPUCOREFREQ: string;                  // CPU core frequencies
  CPUTEMP: string;                      // CPU temperature
  CORELOADTYPE: string;                 // Core load display type
  CPUPOWER: string;                     // CPU power consumption
  RAM, RAMCOLOR: string;                // RAM usage and color
  IOSTATS, IOREAD, IOWRITE: string;     // I/O statistics
  SWAP: string;                         // Swap memory usage
  PROCMEM: string;                      // Process memory usage

  // ============================================================================
  // MANGOHUD CONFIGURATION - PERFORMANCE METRICS
  // ============================================================================
  FPS, FPSAVG: string;                  // FPS display
  FRAMETIMING: string;                  // Frame timing graph
  SHOWFPSLIM: string;                   // Show FPS limiter value
  FRAMECOUNT: string;                   // Frame count display
  FRAMETIMEC: string;                   // Frame time calculation
  HISTOGRAM: string;                    // Frame time histogram
  FPSLIM, FPSLIMMET: string;            // FPS limit value and method
  FPSCOLOR, FPSVALUE, FPSCHANGE: string;  // FPS color settings
  VSYNC, GLVSYNC: string;               // V-Sync settings
  FILTER, AFFILTER, MIPMAPFILTER: string;  // Texture filters
  FPSLIMTOGGLE: string;                 // FPS limiter toggle hotkey
  fpsArray: TStringArray;               // FPS value array for parsing

  // ============================================================================
  // MANGOHUD CONFIGURATION - SYSTEM INFORMATION
  // ============================================================================
  DISTROINFO1, DISTROINFO2, DISTROINFO3, DISTROINFO4: string;  // Distribution info lines
  DISTRONAME: string;                   // Linux distribution name
  ARCH: string;                         // System architecture
  RESOLUTION: string;                   // Screen resolution
  SESSION, SESSIONTXT, USERSESSION: string;  // Session type info
  TIME: string;                         // Time display
  WINE, WINECOLOR: string;              // Wine version and color
  ENGINE, ENGINECOLOR, ENGINESHORT: string;  // Rendering engine info
  HUDVERSION: string;                   // MangoHud version display
  GAMEMODE: string;                     // GameMode status

  // ============================================================================
  // MANGOHUD CONFIGURATION - EXTRA FEATURES
  // ============================================================================
  VKBASALT: string;                     // vkBasalt effects display
  FCAT: string;                         // Frame rate target monitor
  FSR: string;                          // FidelityFX Super Resolution
  HDR: string;                          // HDR setting
  WINESYNC: string;                     // Wine sync method
  VPS: string;                          // Variable Pre-scaled
  FTEMP: string;                        // Frame temperature
  REFRESHRATE: string;                  // Screen refresh rate
  BATTERY, BATTERYCOLOR: string;        // Battery status and color
  BATTERYWATT, BATTERYTIME: string;     // Battery wattage and time remaining
  DEVICE, DEVICEICON: string;           // Device name and icon
  MEDIA, MEDIACOLOR: string;            // Media player info and color
  CUSTOMCMD1, CUSTOMCMD2: string;       // Custom commands
  NETWORK: string;                      // Network interface

  // ============================================================================
  // MANGOHUD CONFIGURATION - LOGGING
  // ============================================================================
  LOGFOLDER: string;                    // Log output folder
  LOGDURATION: string;                  // Log duration
  LOGDELAY: string;                     // Log start delay
  LOGINTERVAL: string;                  // Log sampling interval
  LOGTOGGLE: string;                    // Log toggle hotkey
  LOGVER: string;                       // Log version/format
  LOGAUTO: string;                      // Automatic logging

  // ============================================================================
  // APPLICATION BLACKLIST AND REPOSITORY
  // ============================================================================
  BlacklistStr: string;                 // Blacklist string representation
  RepoDir: string;                      // ReShade shader repository directory

  // ============================================================================
  // SYSTEM DETECTION AND HARDWARE INFO
  // ============================================================================
  GPU0: string;                         // Primary GPU identifier
  LSPCI0: string;                       // lspci output cache
  GPUNUMBER: integer;                   // Selected GPU number
  GPUCOUNT: integer;                    // Total GPU count
  GPUDESC: TStringList;                 // GPU description list
  GPUPCIADDR: TStringList;              // PCI address per pcidevComboBox entry ('' for "Use both GPUs")

  // ============================================================================
  // UI AND DISPLAY CONTROL
  // ============================================================================
  COLUMNS: integer;                     // UI column count
  maxValue: integer;                    // Maximum value for progress/range
  currentValue: integer;                // Current value for progress/range
  i: integer;                           // General loop counter

  // ============================================================================
  // DATA STRUCTURES AND COLLECTIONS
  // ============================================================================
  FONTFOLDERS: TStringList;             // Font directory paths
  FILELINES: TStringList;               // File content buffer

  // ============================================================================
  // TEMPORARY PROCESSING VARIABLES (kept for compatibility)
  // ============================================================================
  ArquivoConfig: TextFile;              // Config file handle (Portuguese name kept)
  Linha: string;                        // Line buffer (Portuguese name kept)
  CaminhoArquivo: string;               // File path (Portuguese name kept)
  NomeCampo: string;                    // Field name (Portuguese name kept)
  ValorCampo: string;                   // Field value (Portuguese name kept)

  const
  DarkBackgroundColor = $00281A16; // dark navy background color BGR (#161A28)
  DarkerBackgroundColor = $00232323;  // darker panel color BGR for unselected item
  DarkTextColor = clwhite;  // set light color

  // Nav rail
  NAV_ITEM_H      = 64;   // height of each nav item
  NAV_ITEM_W      = 211;  // width (same as sidebar)
  NAV_INDICATOR_W = 3;    // active indicator bar width
  NAV_ICON_SIZE   = 28;   // icon area size
  NAV_COLOR_BG        = $00281A16; // item bg — matches sidebar body (R=22,G=26,B=40)
  NAV_COLOR_HOVER     = $003A2820; // item hover (R=32,G=40,B=58)
  NAV_COLOR_ACTIVE    = $004C3830; // item active (R=48,G=56,B=76)
  NAV_COLOR_INDICATOR = clHighlight; // active indicator — system accent/selection color
  NAV_IND_GAMES = $0000A5FF;  // amber (R=255,G=165,B=0)  — Games category accent
  NAV_IND_TOOLS = clHighlight; // tools keep the system accent colour
  // Light theme nav colors
  NAV_LIGHT_BG        = $00E8E8E8;
  NAV_LIGHT_HOVER     = $00D0D0D0;
  NAV_W_EXPANDED  = 211;
  NAV_W_COLLAPSED = 60;

function IsProcessRunningPure(const ProcName: string): Boolean;

implementation

uses
  xlib, x, tweaks_md3, games_tab, game_hub, vkbasalt_tab, mangohud_ui, goverlay_system, optiscaler_tab, home_tab, sidebar_nav, changelogunit, lossless_scaling_tab, lsfg_migration_dialog, notificationunit, reshade_tab
  {$IFDEF LCLqt6}
  , qtobjects
  {$ENDIF}
  ;

// Shared constants for game card dimensions — used by LoadSteamGames,
// ReflowGamesGrid, ApplyCardBrightness, and the cover download thread.
const
  CARD_W      = 150;
  CARD_H      = 215;
  CARD_IMG_H  = 215;
  GRAD_H      = 55;
  CARD_MARGIN = 8;
  SEL_EXPAND  = 3;  // px expansion per side for hover scale-up (~1.03×)
  HOVER_ANIM_MS = 160;

// Forward declaration — defined later in the file


// ============================================================================
// Debug logger — writes timestamped lines to stderr
// ============================================================================
var
  GDbgT0: QWord = 0;

procedure DbgLog(const Msg: string);
var
  T: QWord;
  LogPath: string;
  F: TextFile;
begin
  T := GetTickCount64;
  if GDbgT0 = 0 then GDbgT0 := T;
  WriteLn(StdErr, Format('[%6d ms] %s', [T - GDbgT0, Msg]));
  try
    LogPath := IncludeTrailingPathDelimiter(TConfigManager.GetGoverlayFolder) + 'benchmark_debug.log';
    TConfigManager.EnsureDirectoryExists(TConfigManager.GetGoverlayFolder);
    AssignFile(F, LogPath);
    if FileExists(LogPath) then
      Append(F)
    else
      Rewrite(F);
    WriteLn(F, Format('[%6d ms] %s', [T - GDbgT0, Msg]));
    CloseFile(F);
  except
    // ignore
  end;
end;

// ============================================================================
// Background thread: downloads missing Steam cover images via Steam CDN
// ============================================================================


// ============================================================================
// Background thread: downloads non-Steam cover images (Steam Store + web search)
// ============================================================================


procedure Tgoverlayform.CoverThreadTerminated(Sender: TObject);
begin
  TGamesTabHelper(FGamesHelper).CoverThreadTerminated(Sender);
end;
procedure Tgoverlayform.protontricksManagerButtonClick(Sender: TObject);
begin
  if not Assigned(protontricksform) then
    Application.CreateForm(Tprotontricksform, protontricksform);
  protontricksform.ShowModal;
end;



{$R *.lfm}


{ Tgoverlayform }


//radeon theme
// Send desktop notification - works in both Flatpak and normal environments
//Function to convert color codes to #RRGGBB format
procedure Tgoverlayform.SetAllCheckBoxesToFalse;
var
  i: Integer;
  ParentControl: TWinControl;
begin
  for i := 0 to ComponentCount - 1 do
  begin
    if Components[i] is TCheckBox then
    begin
      if (Components[i] = FVkNemuCheckBox) or (Components[i] = FVkNemuUnfocusedCheckBox) then
        Continue;
      ParentControl := (Components[i] as TCheckBox).Parent;
      while Assigned(ParentControl) do
      begin
        if (ParentControl = FVkNemuSec) or
           (ParentControl = optiscalertabsheet) or
           (ParentControl = vkbasalttabsheet) or
           (ParentControl = tweakstabsheet) or
           (ParentControl = losslessScalingTabSheet) or
           (ParentControl = reshadeTabSheet) or
           (ParentControl = vksumiTabSheet) or
           (ParentControl = launchArgsTabSheet) then
          Break;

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
  if Assigned(FMangoHelper) then
    TMangoHudUiHelper(FMangoHelper).ResetMetricGraphs;
  SyncAllToggles;
end;


//Procedure to check all checkboxes
procedure Tgoverlayform.SetAllCheckBoxesToTrue;
var
  i: Integer;
  ParentControl: TWinControl;
begin
  // List of MangoHud-related TabSheets where we want to select all checkboxes
  // Exclude vkNemu, optiscalertabsheet, vkbasalttabsheet, and tweakstabsheet
  for i := 0 to ComponentCount - 1 do
  begin
    if Components[i] is TCheckBox then
    begin
      if (Components[i] = FVkNemuCheckBox) or (Components[i] = FVkNemuUnfocusedCheckBox) then
        Continue;
      // Get the parent control hierarchy to check if this checkbox is in a MangoHud tab
      ParentControl := (Components[i] as TCheckBox).Parent;
      
      // Walk up the parent chain to find if it's in a TabSheet
      while Assigned(ParentControl) do
      begin
        // If we find one of the excluded sections/tabs, skip this checkbox
        if (ParentControl = FVkNemuSec) or
           (ParentControl = optiscalertabsheet) or 
           (ParentControl = vkbasalttabsheet) or 
           (ParentControl = tweakstabsheet) or
           (ParentControl = losslessScalingTabSheet) or
           (ParentControl = reshadeTabSheet) or
           (ParentControl = vksumiTabSheet) or
           (ParentControl = launchArgsTabSheet) then
        begin
          Break; // Don't set this checkbox
        end;
        
        // If we're in one of the MangoHud tabs or reached the form, set the checkbox
        if (ParentControl = presetTabSheet) or
           (ParentControl = visualTabSheet) or
           (ParentControl = performanceTabSheet) or
           (ParentControl = metricsTabSheet) or
           (ParentControl = extrasTabSheet) then
        begin
          (Components[i] as TCheckBox).Checked := True;
          Break;
        end;
        
        // Move up the parent chain
        ParentControl := ParentControl.Parent;
      end;
    end;
  end;
  if Assigned(FMangoHelper) then
    TMangoHudUiHelper(FMangoHelper).ResetMetricGraphs;
  SyncAllToggles;
end;

procedure Tgoverlayform.checkupdBitBtnClick(Sender: TObject);
var
  HasUpdates: Boolean;
begin
  if Assigned(FOptiscalerUpdate) then
  begin
    // For Custom Build, this button is labeled "Select Folder..." - prompt user to select folder
    if Assigned(optversionComboBox) and (optversionComboBox.ItemIndex = 2) then
    begin
      FOptiscalerUpdate.SelectAndImportCustomBuild;
      Exit;
    end;

    // Store the state before checking
    HasUpdates := False;

    // Check for updates
    FOptiscalerUpdate.CheckForUpdatesOnClick;

    // Check if any update is available after checking
    if Assigned(FOptiscalerUpdate.DeckyLabel2) and FOptiscalerUpdate.DeckyLabel2.Visible then
      HasUpdates := True;

    if Assigned(FOptiscalerUpdate.FakeNvapiLabel2) and FOptiscalerUpdate.FakeNvapiLabel2.Visible then
      HasUpdates := True;

    // Show notification if no updates available
    if not HasUpdates then
      SendNotification('Goverlay', 'No updates for OptiScaler available', GetIconFile);

    // Refresh status dots so the new version tag appears next to the installed version
    RefreshOsStatusDots;
  end;
end;

procedure Tgoverlayform.tweaksLabelClick(Sender: TObject);
begin
  PerfNavBegin('tweaks');
  DbgLog('>> tweaksLabelClick BEGIN');
  SetNavActive(4);

//Enable goverlay tabs
BeginTabVisibilityBatch;
  FSwitchingNavSection := True;
try
  goverlayPageControl.ShowTabs:=true;
  presetTabSheet.TabVisible:=false;
  visualTabSheet.TabVisible:=false;
  performanceTabSheet.TabVisible:=false;
  metricsTabSheet.TabVisible:=false;
  extrasTabSheet.TabVisible:=false;
  if Assigned(benchmarksTabSheet) then benchmarksTabSheet.TabVisible:=false;
  HideMangoHudNextTabs;
  vkbasalttabsheet.TabVisible:=false; //disable vkbasalt tab
  if Assigned(reshadeTabSheet) then reshadeTabSheet.TabVisible:=false; //disable reshade tab
  vksumiTabSheet.TabVisible:=false;   //disable vksumi tab
  optiscalertabsheet.TabVisible:=false; //disable optiscaler tab
  losslessScalingTabSheet.TabVisible:=false; //disable lossless scaling tab
  if Assigned(frameLimiterTabSheet) then frameLimiterTabSheet.TabVisible:=false;
  gamesTabSheet.TabVisible:=false; //disable games tab
  FHomeTabSheet.TabVisible:=false; //disable home tab
  tweakstabsheet.TabVisible:=true;
  if Assigned(launchArgsTabSheet) then
    launchArgsTabSheet.TabVisible:=true;

  if (goverlayPageControl.ActivePage <> tweaksTabSheet) and
     (goverlayPageControl.ActivePage <> launchArgsTabSheet) then
    goverlayPageControl.ActivePage:=tweaksTabsheet;
finally
  FSwitchingNavSection := False;
  EndTabVisibilityBatch;
end;

//Hide notification messages
notificationLabel.Visible:=false;
commandPanel.Visible:=false;
UpdateMangoHudEnginePillUI;


// Floating dock — show Menu, Add button, and Finish on tweaks tab
if Assigned(FFADock) then FFADock.UpdateForTab(False, True, True);
UpdateGlobalEnableMenuItemVisibility;
  ApplyToolEnabledState(3, FNavToolEnabled[3]);
  SetSaveBtnEnabled(True);

PrepareActiveTabShow(True);
UpdateToolMissingDependencyBanners;
PerfNavPhase('setup');
TriggerTabEntranceAnimation;
PerfNavPhase('layout');
PerfNavQueueIdle;

end;

procedure Tgoverlayform.updateBitBtnClick(Sender: TObject);
begin
  optversionComboBox.Visible := False;
  updateBitBtn.Visible := False;
  checkupdBitBtn.Visible := False;
  updateProgressBar.Visible := True;
  updatestatusLabel.Visible := True;
  try
    FOptiscalerUpdate.UpdateButtonClick(Sender);
  finally
    updateProgressBar.Visible := False;
    updatestatusLabel.Visible := False;
    optversionComboBox.Visible := True;
    updateBitBtn.Visible := True;
    checkupdBitBtn.Visible := True;
  end;
  // Reload installed versions and refresh the Software Status card immediately.
  // UpdateButtonClick internally reassigns FGModPath to the global pristine
  // (bgmod/) for asset sync purposes; restore it to the active game/global
  // config dir so the status card reflects the freshly installed versions
  // (gameconfig/<game>/ when a game is active, gameconfig/global/ otherwise).
  if Assigned(FOptiscalerUpdate) then
  begin
    FOptiscalerUpdate.FGModPath := GetGameConfigDir(FActiveGameName);
    FOptiscalerUpdate.LoadVersionsFromFile;
  end;
  RefreshOsStatusDots;
end;











procedure Tgoverlayform.vkbasaltLabelClick(Sender: TObject);
var
  GameCfgDir: string;
begin
  PerfNavBegin('post_processing');
  DbgLog('>> vkbasaltLabelClick BEGIN');

  // In game mode, point vkBasalt config to the active game-specific folder
  if IsActiveGameUsingCustomProfile then
  begin
    GameCfgDir := GetGameConfigDir(FActiveGameName);
    if not DirectoryExists(GameCfgDir) then
      ForceDirectories(GameCfgDir);
    VKBASALTCFGFILE := GameCfgDir + 'vkBasalt.conf';
    VKSUMICFGFILE := GameCfgDir + 'vkSumi.conf';
  end
  else
  begin
    VKBASALTCFGFILE := IncludeTrailingPathDelimiter(GetVkBasaltConfigDir()) + 'vkBasalt.conf';
    VKSUMICFGFILE := IncludeTrailingPathDelimiter(GetVkSumiConfigDir()) + 'vkSumi.conf';
  end;

  // ReShade config is not reloaded by its show handler, so load it once here.
  if Assigned(FReshadeHelper) then
    TReshadeTabHelper(FReshadeHelper).LoadConfig;

  //Show ReShade, vkBasalt and vkSumi tabs
  BeginTabVisibilityBatch;
  FSwitchingNavSection := True;
  try
    goverlayPageControl.ShowTabs:=true;
    presetTabSheet.TabVisible:=false;
    visualTabSheet.TabVisible:=false;
    performanceTabSheet.TabVisible:=false;
    metricsTabSheet.TabVisible:=false;
    extrasTabSheet.TabVisible:=false;
    if Assigned(benchmarksTabSheet) then benchmarksTabSheet.TabVisible:=false;
    HideMangoHudNextTabs;
    optiscalertabsheet.TabVisible:=false;
    losslessScalingTabSheet.TabVisible:=false;
    if Assigned(frameLimiterTabSheet) then frameLimiterTabSheet.TabVisible:=false;
    tweakstabsheet.TabVisible:=false;
    if Assigned(launchArgsTabSheet) then launchArgsTabSheet.TabVisible:=false;
    gamesTabSheet.TabVisible:=false;
    FHomeTabSheet.TabVisible:=false;

    if Assigned(reshadeTabSheet) then
      reshadeTabSheet.TabVisible:=true;
    vkbasalttabsheet.TabVisible:=false;
    vksumiTabSheet.TabVisible:=true;
    if Assigned(reshadeTabSheet) then
      goverlayPageControl.ActivePage:=reshadeTabSheet
    else
      goverlayPageControl.ActivePage:=vkbasaltTabsheet;
  finally
    FSwitchingNavSection := False;
  EndTabVisibilityBatch;
  end;

  SetNavActive(2);

  //Hide notification messages
  notificationLabel.Visible:=false;
  commandPanel.Visible:=false;
  UpdateMangoHudEnginePillUI;

  PrepareActiveTabShow(True);

  // Floating dock — show Preview and Menu buttons for vkBasalt/vkSumi
  if Assigned(FFADock) then FFADock.UpdateForTab(True, True, False);
  UpdateGlobalEnableMenuItemVisibility;
  UpdateToolMissingDependencyBanners;
  PerfNavPhase('setup');
  TriggerTabEntranceAnimation;
  PerfNavPhase('layout');
  PerfNavQueueIdle;

end;

// Helper function to lighten a color by blending with white
function LightenColor(AColor: TColor; Amount: Byte): TColor;
var
  R, G, B: Byte;
begin
  R := Red(AColor);
  G := Green(AColor);
  B := Blue(AColor);
  R := R + (255 - R) * Amount div 255;
  G := G + (255 - G) * Amount div 255;
  B := B + (255 - B) * Amount div 255;
  Result := RGBToColor(R, G, B);
end;

procedure Tgoverlayform.DoNavLabelMouseEnter(ALabel: TLabel);
begin
  if ALabel.Font.Color <> clWhite then
    ALabel.Font.Color := LightenColor(ALabel.Font.Color, 80);
end;

procedure Tgoverlayform.DoNavLabelMouseLeave(ALabel: TLabel);
begin
  if ALabel.Font.Color <> clWhite then
    ALabel.Font.Color := clGray;
end;

procedure Tgoverlayform.mangohudLabelMouseEnter(Sender: TObject);
begin
  DoNavLabelMouseEnter(mangohudLabel);
end;

procedure Tgoverlayform.mangohudLabelMouseLeave(Sender: TObject);
begin
  DoNavLabelMouseLeave(mangohudLabel);
end;

procedure Tgoverlayform.vkbasaltLabelMouseEnter(Sender: TObject);
begin
  DoNavLabelMouseEnter(vkbasaltLabel);
end;

procedure Tgoverlayform.vkbasaltLabelMouseLeave(Sender: TObject);
begin
  DoNavLabelMouseLeave(vkbasaltLabel);
end;

procedure Tgoverlayform.optiscalerLabelMouseEnter(Sender: TObject);
begin
  DoNavLabelMouseEnter(optiscalerLabel);
end;

procedure Tgoverlayform.optiscalerLabelMouseLeave(Sender: TObject);
begin
  DoNavLabelMouseLeave(optiscalerLabel);
end;

procedure Tgoverlayform.tweaksLabelMouseEnter(Sender: TObject);
begin
  DoNavLabelMouseEnter(tweaksLabel);
end;

procedure Tgoverlayform.tweaksLabelMouseLeave(Sender: TObject);
begin
  DoNavLabelMouseLeave(tweaksLabel);
end;

procedure Tgoverlayform.whitecolorBitBtnClick(Sender: TObject);
begin
  //Set mangohud colors
hudbackgroundColorButton.ButtonColor:= clblack;

fontColorButton.ButtonColor := clwhite;
gpuload1ColorButton.ButtonColor:=clWhite;
gpuload2ColorButton.ButtonColor:=clWhite;
gpuload3ColorButton.ButtonColor:=clWhite;
cpuload1ColorButton.ButtonColor:=clWhite;
cpuload2ColorButton.ButtonColor:=clWhite;
cpuload3ColorButton.ButtonColor:=clWhite;

gpuColorButton.ButtonColor:=clwhite;
cpuColorButton.ButtonColor:=clwhite;
vramColorButton.ButtonColor:=clwhite;
ramColorButton.ButtonColor:=clwhite;
iordrwColorButton.ButtonColor:=clwhite;
wineColorButton.ButtonColor:=clwhite;
engineColorButton.ButtonColor:=clwhite;
batteryColorButton.ButtonColor:= clwhite;
mediaColorButton.ButtonColor:= clwhite;
frametimegraphColorButton.ButtonColor:= clwhite;
fpscolor1ColorButton.ButtonColor:= clwhite;
fpscolor2ColorButton.ButtonColor:= clwhite;
fpscolor3ColorButton.ButtonColor:= clwhite;


//Save button
saveBitbtn.Click;
end;


procedure Tgoverlayform.TimerTimer(Sender: TObject);
begin
  goverlayPaintBox.Invalidate;
end;

procedure Tgoverlayform.AddNavyBgToTab(ATab: TTabSheet);
var
  BgBox: TPaintBox;
begin
  BgBox := TPaintBox.Create(Self);
  BgBox.Parent  := ATab;
  BgBox.Align   := alClient;
  BgBox.OnPaint := @PresetsBgBoxPaint;
end;

procedure Tgoverlayform.PresetsBgBoxPaint(Sender: TObject);
var
  PB: TPaintBox;
begin
  PB := TPaintBox(Sender);
  if CurrentTheme = tmLight then
    PB.Canvas.Brush.Color := LighterBackgroundColor
  else
    PB.Canvas.Brush.Color := RGBToColor(22, 26, 40);
  PB.Canvas.FillRect(Rect(0, 0, PB.Width, PB.Height));
end;

procedure Tgoverlayform.PresetsWrapperPaint(Sender: TObject);
var
  P: TPanel;
begin
  P := TPanel(Sender);
  if CurrentTheme = tmLight then
    P.Canvas.Brush.Color := LighterBackgroundColor
  else
    P.Canvas.Brush.Color := RGBToColor(22, 26, 40);
  P.Canvas.FillRect(Rect(0, 0, P.Width, P.Height));
end;

function Tgoverlayform.GetGameThumbRect(ABmpW, ABmpH: Integer): TRect;
const
  THUMB_MARGIN = 8;
  THUMB_GAP    = 12;
var
  TWidth, THeight: Integer;
  ThumbY, ThumbW, ThumbH: Integer;
  AvailH, IconTop: Integer;
begin
  Result := Rect(0, 0, 0, 0);
  if (Length(FNavItems) = 0) or (ABmpW <= 0) or (ABmpH <= 0) then Exit;

  TWidth  := goverlayPaintBox.Width;
  THeight := goverlayPaintBox.Height;

  ThumbY := (FNavItems[High(FNavItems)].Top - goverlayPaintBox.Top)
            + FNavItems[High(FNavItems)].Height + THUMB_GAP;
  ThumbH := (THeight - 52) - ThumbY - THUMB_GAP;
  if ThumbH < 4 then ThumbH := 4;
  ThumbW := TWidth - THUMB_MARGIN * 2;
  if ThumbW < 4 then ThumbW := 4;

  if ThumbW * ABmpH div ABmpW > ThumbH then
    ThumbW := ThumbH * ABmpW div ABmpH;
  ThumbH := ThumbW * ABmpH div ABmpW;

  AvailH := (THeight - 52) - ThumbY - THUMB_GAP;
  IconTop := ThumbY + (AvailH - ThumbH) div 2;
  if IconTop < ThumbY then IconTop := ThumbY;

  Result := Rect(
    (TWidth - ThumbW) div 2, IconTop,
    (TWidth - ThumbW) div 2 + ThumbW, IconTop + ThumbH);
end;

procedure Tgoverlayform.InvalidateSidebarThumbCache;
begin
  FSidebarThumbCacheSrc := nil;
  FSidebarThumbCacheMode := 0;
  FSidebarThumbCacheW := 0;
  FSidebarThumbCacheH := 0;
end;

procedure Tgoverlayform.goverlayPaintBoxPaint(Sender: TObject);
const
  THUMB_MARGIN = 8;
  THUMB_GAP    = 12;
var
  TWidth, THeight: Integer;
  ThumbY, ThumbW, ThumbH: Integer;
  ThumbDst: TRect;
  AvailH, IconTop: Integer;
  BgColor: TColor;

  function GetCachedThumb(AMode: Integer; AImage: TGraphic; ADstW, ADstH: Integer): TBitmap;
  begin
    Result := nil;
    if (not Assigned(AImage)) or (ADstW <= 0) or (ADstH <= 0) then Exit;
    if (Assigned(FSidebarThumbCache) and
        (FSidebarThumbCacheSrc = TObject(AImage)) and
        (FSidebarThumbCacheMode = AMode) and
        (FSidebarThumbCacheW = ADstW) and
        (FSidebarThumbCacheH = ADstH) and
        (FSidebarThumbCacheCollapsed = FNavCollapsed) and
        (FSidebarThumbCacheBg = BgColor)) then
    begin
      Inc(FSidebarThumbCacheHits);
      Exit(FSidebarThumbCache);
    end;

    if not Assigned(FSidebarThumbCache) then
      FSidebarThumbCache := TBitmap.Create;
    FSidebarThumbCache.SetSize(ADstW, ADstH);
    FSidebarThumbCache.Canvas.Brush.Style := bsSolid;
    FSidebarThumbCache.Canvas.Brush.Color := BgColor;
    FSidebarThumbCache.Canvas.FillRect(Rect(0, 0, ADstW, ADstH));
    FSidebarThumbCache.Canvas.StretchDraw(Rect(0, 0, ADstW, ADstH), AImage);
    FSidebarThumbCacheSrc := TObject(AImage);
    FSidebarThumbCacheMode := AMode;
    FSidebarThumbCacheW := ADstW;
    FSidebarThumbCacheH := ADstH;
    FSidebarThumbCacheCollapsed := FNavCollapsed;
    FSidebarThumbCacheBg := BgColor;
    Inc(FSidebarThumbCacheBuilds);
    Result := FSidebarThumbCache;
  end;

begin
  TWidth  := goverlayPaintBox.Width;
  THeight := goverlayPaintBox.Height;
  if (TWidth <= 0) or (THeight <= 0) then Exit;

  if CurrentTheme = tmLight then
    BgColor := RGBToColor(238, 238, 238)
  else
    BgColor := RGBToColor(22, 26, 40);

  // Solid theme background + subtle edge lines, painted directly (no per-paint bitmap).
  goverlayPaintBox.Canvas.Brush.Style := bsSolid;
  goverlayPaintBox.Canvas.Brush.Color := BgColor;
  goverlayPaintBox.Canvas.FillRect(Rect(0, 0, TWidth, THeight));

  if CurrentTheme = tmLight then
    goverlayPaintBox.Canvas.Pen.Color := RGBToColor(200, 200, 200)
  else
    goverlayPaintBox.Canvas.Pen.Color := RGBToColor(55, 64, 95);
  goverlayPaintBox.Canvas.Line(0, 0, 0, THeight);

  if CurrentTheme = tmLight then
    goverlayPaintBox.Canvas.Pen.Color := RGBToColor(218, 218, 218)
  else
    goverlayPaintBox.Canvas.Pen.Color := RGBToColor(36, 42, 62);
  goverlayPaintBox.Canvas.Line(TWidth - 1, 0, TWidth - 1, THeight);

  // Draw thumbnail/icon in the gap between the last nav item and the settings button.
  if (Length(FNavItems) > 0) and
     (Assigned(FGameThumbBmp) or Assigned(FGlobalCardThumbBmp) or Assigned(FGlobalThumbPng)) then
  begin
    ThumbY := (FNavItems[High(FNavItems)].Top - goverlayPaintBox.Top)
              + FNavItems[High(FNavItems)].Height + THUMB_GAP;
    ThumbH := (THeight - 52) - ThumbY - THUMB_GAP;
    if ThumbH < 4 then ThumbH := 4;
    ThumbW := TWidth - THUMB_MARGIN * 2;
    if ThumbW < 4 then ThumbW := 4;

    if Assigned(FGameThumbBmp) and (FGameThumbBmp.Width > 0) then
    begin
      if not FGameThumbFlying then
      begin
        ThumbDst := GetGameThumbRect(FGameThumbBmp.Width, FGameThumbBmp.Height);
        goverlayPaintBox.Canvas.Draw(ThumbDst.Left, ThumbDst.Top,
          GetCachedThumb(1, FGameThumbBmp, ThumbDst.Right - ThumbDst.Left,
            ThumbDst.Bottom - ThumbDst.Top));
      end;
    end
    else if (FActiveGameName = '') and
            ((FNavActive > 0) or (Assigned(FGameHubHelper) and TGameHubHelper(FGameHubHelper).IsHubVisible)) and
            Assigned(FGlobalCardThumbBmp) and (FGlobalCardThumbBmp.Width > 0) then
    begin
      if not FGameThumbFlying then
      begin
        ThumbDst := GetGameThumbRect(FGlobalCardThumbBmp.Width, FGlobalCardThumbBmp.Height);
        goverlayPaintBox.Canvas.Draw(ThumbDst.Left, ThumbDst.Top,
          GetCachedThumb(2, FGlobalCardThumbBmp, ThumbDst.Right - ThumbDst.Left,
            ThumbDst.Bottom - ThumbDst.Top));
      end;
    end
    else if Assigned(FGlobalThumbPng) and (FGlobalThumbPng.Width > 0)
         and (FNavActive > 0) then
    begin
      if ThumbW > ThumbH then ThumbW := ThumbH
      else ThumbH := ThumbW;
      if FNavCollapsed then
      begin
        ThumbW := ThumbW * 3 div 4;
        ThumbH := ThumbH * 3 div 4;
        goverlayPaintBox.Canvas.Font.Size := 7;
      end
      else
      begin
        ThumbW := ThumbW div 2;
        ThumbH := ThumbH div 2;
        goverlayPaintBox.Canvas.Font.Size := 9;
      end;
      goverlayPaintBox.Canvas.Font.Style := [];

      AvailH := (THeight - 52) - ThumbY - THUMB_GAP;
      IconTop := ThumbY + (AvailH - ThumbH - 6 - 16) div 2;
      if IconTop < ThumbY then IconTop := ThumbY;

      ThumbDst := Rect(
        (TWidth - ThumbW) div 2, IconTop,
        (TWidth - ThumbW) div 2 + ThumbW, IconTop + ThumbH);
      goverlayPaintBox.Canvas.Draw(ThumbDst.Left, ThumbDst.Top,
        GetCachedThumb(3, FGlobalThumbPng, ThumbW, ThumbH));

      if CurrentTheme = tmLight then
        goverlayPaintBox.Canvas.Font.Color := clBlack
      else
        goverlayPaintBox.Canvas.Font.Color  := clWhite;
      goverlayPaintBox.Canvas.Brush.Style := bsClear;
      if FNavCollapsed then
      begin
        goverlayPaintBox.Canvas.TextOut(
          (TWidth - goverlayPaintBox.Canvas.TextWidth('Global')) div 2,
          IconTop + ThumbH + 6, 'Global');
      end
      else
      begin
        goverlayPaintBox.Canvas.TextOut(
          (TWidth - goverlayPaintBox.Canvas.TextWidth('Global config')) div 2,
          IconTop + ThumbH + 6, 'Global config');
      end;
    end;
  end;
end;

procedure Tgoverlayform.goverlayPaintBoxMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  ThumbY: Integer;
begin
  // Show hand cursor over top logo area or bottom active-context thumbnail slot
  if Y <= 68 then
  begin
    goverlayPaintBox.Cursor := crHandPoint;
    Exit;
  end;

  if (Length(FNavItems) > 0) and
     (Assigned(FGameThumbBmp) or
      ((Assigned(FGlobalCardThumbBmp) or Assigned(FGlobalThumbPng)) and
       ((FNavActive > 0) or (Assigned(FGameHubHelper) and TGameHubHelper(FGameHubHelper).IsHubVisible)))) then
  begin
    ThumbY := (FNavItems[High(FNavItems)].Top - goverlayPaintBox.Top)
              + FNavItems[High(FNavItems)].Height + 12;
    if (Y >= ThumbY) and (Y <= goverlayPaintBox.Height - 52) then
    begin
      goverlayPaintBox.Cursor := crHandPoint;
      Exit;
    end;
  end;

  goverlayPaintBox.Cursor := crDefault;
end;

procedure Tgoverlayform.goverlayPaintBoxMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  ThumbY: Integer;
begin
  if Button <> mbLeft then Exit;

  // Top-left logo hit area -> Global Profile Hub
  if Y <= 68 then
  begin
    GlobalLogoClick(Sender);
    Exit;
  end;

  // Bottom active-context thumbnail hit area -> jump back to Hub for current context
  if (Length(FNavItems) > 0) and (Assigned(FGameHubHelper)) then
  begin
    ThumbY := (FNavItems[High(FNavItems)].Top - goverlayPaintBox.Top)
              + FNavItems[High(FNavItems)].Height + 12;
    if (Y >= ThumbY) and (Y <= goverlayPaintBox.Height - 52) then
    begin
      SetNavActive(0);
      BeginTabVisibilityBatch;
  FSwitchingNavSection := True;
      try
        goverlayPageControl.ShowTabs := False;
        presetTabSheet.TabVisible := False;
        visualTabSheet.TabVisible := False;
        performanceTabSheet.TabVisible := False;
        metricsTabSheet.TabVisible := False;
        extrasTabSheet.TabVisible := False;
        if Assigned(benchmarksTabSheet) then benchmarksTabSheet.TabVisible := False;
        vkbasalttabsheet.TabVisible := False;
        if Assigned(reshadeTabSheet) then reshadeTabSheet.TabVisible := False;
        vksumiTabSheet.TabVisible := False;
        optiscalertabsheet.TabVisible := False;
        losslessScalingTabSheet.TabVisible := False;
        if Assigned(frameLimiterTabSheet) then frameLimiterTabSheet.TabVisible := False;
        tweakstabsheet.TabVisible := False;
        if Assigned(launchArgsTabSheet) then launchArgsTabSheet.TabVisible := False;
        FHomeTabSheet.TabVisible := False;
        HideMangoHudNextTabs;
        gamesTabSheet.TabVisible := True;
        goverlayPageControl.ActivePage := gamesTabSheet;
      finally
        FSwitchingNavSection := False;
  EndTabVisibilityBatch;
      end;

      notificationLabel.Visible := False;
      commandPanel.Visible := False;
      UpdateGameProfileStatusUI;

      if FActiveGameName <> '' then
        TGameHubHelper(FGameHubHelper).ShowGameHub(nil)
      else
        TGameHubHelper(FGameHubHelper).ShowGlobalHub;
    end;
  end;
end;

procedure Tgoverlayform.GlobalLogoClick(Sender: TObject);
begin
  // Switch cleanly to Global context and open the Profile Hub
  if FActiveGameName <> '' then
  begin
    if Assigned(autoSaveTimer) then
      autoSaveTimer.Enabled := False;
    FActiveGameName := '';
    FActiveGameAppId := '';
    FActiveGamePath := '';
    MANGOHUDCFGFILE := GetGameConfigDir('') + 'MangoHud.conf';
    VKBASALTCFGFILE := IncludeTrailingPathDelimiter(GetVkBasaltConfigDir()) + 'vkBasalt.conf';
    VKSUMICFGFILE := IncludeTrailingPathDelimiter(GetVkSumiConfigDir()) + 'vkSumi.conf';
    UpdateGameContextLabel;
    HideGameThumb;
    LoadGameToggleStates;
    LoadMangoHudConfig;
    SetSaveBtnEnabled(True);
    FLaunchCommand := GetLaunchCommand;
    if Assigned(commandPaintBox) then
      commandPaintBox.Invalidate;
    UpdateGameProfileStatusUI;

    if Assigned(FOptiscalerUpdate) then
    begin
      FOptiscalerUpdate.FGModPath := GetGameConfigDir('');
      try
        FOptiscalerUpdate.LoadVersionsFromFile;
        FOptiscalerUpdate.InitializeTab;
        RefreshOsStatusDots;
      except
        on E: Exception do
          WriteLn('[WARN] GlobalLogoClick: could not reload OptiScaler status - ', E.Message);
      end;
    end;
  end;

  LoadGlobalThumb;
  SetNavActive(0);
  UpdateGamesNavItemCaption;

  BeginTabVisibilityBatch;
  FSwitchingNavSection := True;
  try
    goverlayPageControl.ShowTabs := False;
    presetTabSheet.TabVisible := False;
    visualTabSheet.TabVisible := False;
    performanceTabSheet.TabVisible := False;
    metricsTabSheet.TabVisible := False;
    extrasTabSheet.TabVisible := False;
    if Assigned(benchmarksTabSheet) then benchmarksTabSheet.TabVisible := False;
    vkbasalttabsheet.TabVisible := False;
    if Assigned(reshadeTabSheet) then reshadeTabSheet.TabVisible := False;
    vksumiTabSheet.TabVisible := False;
    optiscalertabsheet.TabVisible := False;
    losslessScalingTabSheet.TabVisible := False;
    if Assigned(frameLimiterTabSheet) then frameLimiterTabSheet.TabVisible := False;
    tweakstabsheet.TabVisible := False;
    if Assigned(launchArgsTabSheet) then launchArgsTabSheet.TabVisible := False;
    FHomeTabSheet.TabVisible := False;
    HideMangoHudNextTabs;

    gamesTabSheet.TabVisible := True;
    goverlayPageControl.ActivePage := gamesTabSheet;
  finally
    FSwitchingNavSection := False;
  EndTabVisibilityBatch;
  end;

  notificationLabel.Visible := False;
  commandPanel.Visible := False;
  UpdateGameProfileStatusUI;

  if Assigned(FGameHubHelper) then
    TGameHubHelper(FGameHubHelper).ShowGlobalHub;
end;

//Functions for shaders

// List files from BaseDir directory in ListBox, optionally filtering by extensions.
// Ex.: FilterExts = []  -> list everything
//      FilterExts = ['.fx', '.fxh'] -> list only ReShade effects
procedure ListFilesToListBox(const BaseDir: string; ListBox: TListBox;
  const FilterExts: array of string; const Recursive: Boolean;
  const SkipDotDirs: Boolean);
var
  SeenNames: TStringList;

  function HasAllowedExt(const FileName: string): Boolean;
  var
    i: Integer;
    E: String;
  begin
    if Length(FilterExts) = 0 then
      Exit(True);
    E := LowerCase(ExtractFileExt(FileName));
    for i := 0 to High(FilterExts) do
      if E = LowerCase(FilterExts[i]) then
        Exit(True);
    Result := False;
  end;

  function RelativeToBase(const FullPath, Base: string): string;
  var
    A, B: String;
  begin
    A := ExpandFileName(FullPath);
    B := IncludeTrailingPathDelimiter(ExpandFileName(Base));
    Result := A;
    if Pos(B, A) = 1 then
      Delete(Result, 1, Length(B));
  end;

  procedure Scan(const Dir: string);
  var
    SR: TSearchRec;
    Path, Child, BaseName: String;
  begin
    Path := IncludeTrailingPathDelimiter(Dir);
    if FindFirst(Path + '*', faAnyFile, SR) = 0 then
    begin
      try
        repeat
          if (SR.Name = '.') or (SR.Name = '..') then
            Continue;

          Child := Path + SR.Name;

          if (SR.Attr and faDirectory) <> 0 then
          begin
            // skip hidden folders (.git, .github, etc.) if desired
            if SkipDotDirs and (Length(SR.Name) > 0) and (SR.Name[1] = '.') then
              Continue;
            if Recursive then
              Scan(Child);
          end
          else
          begin
            if HasAllowedExt(SR.Name) then
            begin
              BaseName := ChangeFileExt(SR.Name, '');
              // Exclude built-in effects that have dedicated native implementations (cas, fxaa, smaa, dls, lut)
              if IsVkBasaltBuiltInEffect(BaseName) then
                Continue;

              // Ensure each effect name is listed only once (no duplicates)
              if SeenNames.IndexOf(BaseName) >= 0 then
                Continue;

              SeenNames.Add(BaseName);
              ListBox.Items.Add(RelativeToBase(Child, BaseDir));
            end;
          end;
        until FindNext(SR) <> 0;
      finally
        FindClose(SR);
      end;
    end;
  end;

begin
  ListBox.Items.BeginUpdate;
  SeenNames := TStringList.Create;
  SeenNames.CaseSensitive := False;
  try
    ListBox.Items.Clear;
    Scan(BaseDir);
    // Sort at the end (optional)
    // Note: if you want to keep natural hierarchy, comment out the line below.
    ListBox.Sorted := True;
  finally
    SeenNames.Free;
    ListBox.Items.EndUpdate;
  end;
end;

procedure Tgoverlayform.LoadOptiScalerConfig;
begin
  TOptiScalerTabHelper(FOptiScalerHelper).LoadOptiScalerConfig;
end;

procedure Tgoverlayform.LoadMangoHudConfig;
begin
  TMangoHudUiHelper(FMangoHelper).LoadMangoHudConfig;
  LoadVkNemuConfig;
  SyncMangoHudMasterToggle;
end;



procedure Tgoverlayform.LoadMangoHudBoolFlag(const ATrimmedLine: string);
begin
  TMangoHudUiHelper(FMangoHelper).LoadMangoHudBoolFlag(ATrimmedLine);
end;

procedure Tgoverlayform.LoadMangoHudKeyValue(const AKey, AValue: string);
begin
  TMangoHudUiHelper(FMangoHelper).LoadMangoHudKeyValue(AKey, AValue);
end;

procedure Tgoverlayform.SaveMangoHudConfig;
begin
  TMangoHudUiHelper(FMangoHelper).SaveMangoHudConfig;
  SaveVkNemuConfig;
end;

procedure Tgoverlayform.VkNemuToggleClick(Sender: TObject);
begin
  if not TConfigManager.IsModuleEnabled(MODULE_VKNEMU, False) then Exit;
  if Assigned(FVkNemuCheckBox) then
    FVkNemuCheckBox.Checked := not FVkNemuCheckBox.Checked
  else if Assigned(FVkNemuToggle) then
    FVkNemuToggle.Checked := not FVkNemuToggle.Checked;
  VkNemuToggleChange(Sender);
end;

procedure Tgoverlayform.VkNemuToggleChange(Sender: TObject);
var
  AEnabled: Boolean;
  DisColor, LblColor, HelpColor: TColor;
  i: Integer;
begin
  if Assigned(FVkNemuCheckBox) then
    AEnabled := FVkNemuCheckBox.Checked
  else if Assigned(FVkNemuToggle) then
    AEnabled := FVkNemuToggle.Checked
  else
    Exit;

  if Assigned(FVkNemuToggle) then
    FVkNemuToggle.Checked := AEnabled;
  if Assigned(FVkNemuCheckBox) then
    FVkNemuCheckBox.Checked := AEnabled;

  if Assigned(FVkNemuToggleBtn) then
    FVkNemuToggleBtn.ImageIndex := IfThen(AEnabled, 1, 0);

  DisColor := IfThen(CurrentTheme = tmLight, $00A0A0A0, RGBToColor(100, 110, 130));
  LblColor := IfThen(AEnabled, IfThen(CurrentTheme = tmLight, LightTextColor, DarkTextColor), DisColor);
  HelpColor := IfThen(AEnabled, IfThen(CurrentTheme = tmLight, RGBToColor(96, 104, 122), RGBToColor(156, 166, 190)), DisColor);

  if Assigned(FVkNemuSectionLbl) then   FVkNemuSectionLbl.Enabled   := True;
  if Assigned(FVkNemuIdleFpsLbl) then
  begin
    FVkNemuIdleFpsLbl.Enabled    := AEnabled;
    FVkNemuIdleFpsLbl.Font.Color := LblColor;
  end;
  if Assigned(FVkNemuIdleFpsSpin) then  FVkNemuIdleFpsSpin.Enabled  := AEnabled;
  if Assigned(FVkNemuTimeoutLbl) then
  begin
    FVkNemuTimeoutLbl.Enabled    := AEnabled;
    FVkNemuTimeoutLbl.Font.Color := LblColor;
  end;
  if Assigned(FVkNemuTimeoutSpin) then  FVkNemuTimeoutSpin.Enabled  := AEnabled;
  if Assigned(FVkNemuInputLbl) then
  begin
    FVkNemuInputLbl.Enabled    := AEnabled;
    FVkNemuInputLbl.Font.Color := LblColor;
  end;
  if Assigned(FVkNemuInputCombo) then   FVkNemuInputCombo.Enabled   := AEnabled;
  if Assigned(FVkNemuUnfocusedToggle) then FVkNemuUnfocusedToggle.Enabled := AEnabled;
  if Assigned(FVkNemuUnfocusedCheckBox) then FVkNemuUnfocusedCheckBox.Enabled := AEnabled;
  if Assigned(FVkNemuDelayLbl) then
  begin
    FVkNemuDelayLbl.Enabled    := AEnabled;
    FVkNemuDelayLbl.Font.Color := LblColor;
  end;
  if Assigned(FVkNemuDelaySpin) then    FVkNemuDelaySpin.Enabled    := AEnabled;

  if Assigned(FVkNemuIdleFpsHelp) then
  begin
    FVkNemuIdleFpsHelp.Enabled := AEnabled;
    FVkNemuIdleFpsHelp.Font.Color := HelpColor;
  end;
  if Assigned(FVkNemuTimeoutHelp) then
  begin
    FVkNemuTimeoutHelp.Enabled := AEnabled;
    FVkNemuTimeoutHelp.Font.Color := HelpColor;
  end;
  if Assigned(FVkNemuInputHelp) then
  begin
    FVkNemuInputHelp.Enabled := AEnabled;
    FVkNemuInputHelp.Font.Color := HelpColor;
  end;
  if Assigned(FVkNemuDelayHelp) then
  begin
    FVkNemuDelayHelp.Enabled := AEnabled;
    FVkNemuDelayHelp.Font.Color := HelpColor;
  end;
  if Assigned(FVkNemuUnfocusedHelp) then
  begin
    FVkNemuUnfocusedHelp.Enabled := AEnabled;
    FVkNemuUnfocusedHelp.Font.Color := HelpColor;
  end;
  for i := 0 to 4 do
    if Assigned(FVkNemuPresetBtns[i]) then
      FVkNemuPresetBtns[i].Enabled := True;

  if Assigned(FVkNemuUnfocusedToggle) then FVkNemuUnfocusedToggle.Invalidate;

  UpdateVkNemuPresetHighlight;
  UpdateVkNemuFlowDiagram;

  if Assigned(Sender) and (not FLoadingConfig) and (not FClosing) then
  begin
    SaveVkNemuConfig;
    LoadGameToggleStates;
    if (FActiveGameName <> '') and Assigned(FGamesHelper) then
      TGamesTabHelper(FGamesHelper).UpdateGameCardBadge(FActiveGameName);
    ShowSavedStatus;
    if Assigned(FFADock) then
      FFADock.TriggerSyncPulse;
  end;
end;

procedure Tgoverlayform.UpdateVkNemuFlowDiagram;
begin
  if Assigned(FVkNemuFlowCard) then
    FVkNemuFlowCard.Invalidate;
end;

procedure Tgoverlayform.VkNemuControlChange(Sender: TObject);
begin
  UpdateVkNemuPresetHighlight;
  UpdateVkNemuFlowDiagram;
  if (not FLoadingConfig) and (not FClosing) then
  begin
    SaveVkNemuConfig;
    ShowSavedStatus;
    if Assigned(FFADock) then
      FFADock.TriggerSyncPulse;
  end;
end;

function Tgoverlayform.GetVkNemuLaunchEnv: string;
var
  IdleFps, TimeoutVal, DelayVal: Integer;
  InputMode: string;
begin
  if not Assigned(FVkNemuToggle) then
    Exit('');

  if not FVkNemuToggle.Checked then
    Exit('DISABLE_VKNEMU=1 ');

  if Assigned(FVkNemuIdleFpsSpin) then IdleFps := FVkNemuIdleFpsSpin.Value else IdleFps := 30;
  if Assigned(FVkNemuTimeoutSpin) then TimeoutVal := FVkNemuTimeoutSpin.Value else TimeoutVal := 2;
  if Assigned(FVkNemuDelaySpin) then DelayVal := FVkNemuDelaySpin.Value else DelayVal := 0;
  if Assigned(FVkNemuInputCombo) and (Trim(FVkNemuInputCombo.Text) <> '') then
    InputMode := LowerCase(Trim(FVkNemuInputCombo.Text))
  else
    InputMode := 'all';

  Result := 'VKNEMU=1 VKNEMU_IDLE_FPS=' + IntToStr(IdleFps) +
            ' VKNEMU_TIMEOUT=' + IntToStr(TimeoutVal) +
            ' VKNEMU_UNFOCUSED=' + IfThen(Assigned(FVkNemuUnfocusedToggle) and FVkNemuUnfocusedToggle.Checked, '1', '0') +
            ' VKNEMU_INPUT=' + InputMode + ' ';
  if DelayVal > 0 then
    Result := Result + 'VKNEMU_DELAY=' + IntToStr(DelayVal) + ' ';
end;

procedure Tgoverlayform.LoadVkNemuConfig;
var
  WasLoading: Boolean;
  GlobalPath, GamePath, ConfigPath: string;
  Ini: TIniFile;
  AEnabled: Boolean;
  IdleFps, TimeoutVal, DelayVal: Integer;
  AUnfocused: Boolean;
  InputMode: string;

  procedure ReadBgmod(const APath: string);
  begin
    if not FileExists(APath) then Exit;
    Ini := TIniFile.Create(APath);
    try
      AEnabled   := Ini.ReadString('Config', 'GOVERLAY_VKNEMU', '0') = '1';
      IdleFps    := Ini.ReadInteger('Config', 'VKNEMU_IDLE_FPS', IdleFps);
      TimeoutVal := Ini.ReadInteger('Config', 'VKNEMU_TIMEOUT', TimeoutVal);
      AUnfocused := Ini.ReadBool('Config', 'VKNEMU_UNFOCUSED', AUnfocused);
      InputMode  := Ini.ReadString('Config', 'VKNEMU_INPUT', InputMode);
      DelayVal   := Ini.ReadInteger('Config', 'VKNEMU_DELAY', DelayVal);
    finally
      Ini.Free;
    end;
  end;

begin
  WasLoading := FLoadingConfig;
  FLoadingConfig := True;
  try
    AEnabled   := False;
    IdleFps    := 30;
    TimeoutVal := 2;
    AUnfocused := True;
    InputMode  := 'all';
    DelayVal   := 0;

    GlobalPath := GetGameConfigDir('') + 'bgmod.conf';
    GamePath   := '';
    if IsActiveGameUsingCustomProfile then
      GamePath := GetGameConfigDir(FActiveGameName) + 'bgmod.conf';

    if FileExists(GlobalPath) or ((GamePath <> '') and FileExists(GamePath)) then
    begin
      ReadBgmod(GlobalPath);
      if GamePath <> '' then
        ReadBgmod(GamePath);
    end
    else
    begin
      ConfigPath := GetConfigFilePath;
      if FileExists(ConfigPath) then
      begin
        Ini := TIniFile.Create(ConfigPath);
        try
          AEnabled   := Ini.ReadBool('vkNemu', VKNEMU_KEY_ENABLED, AEnabled);
          IdleFps    := Ini.ReadInteger('vkNemu', VKNEMU_KEY_IDLE_FPS, IdleFps);
          TimeoutVal := Ini.ReadInteger('vkNemu', VKNEMU_KEY_TIMEOUT, TimeoutVal);
          AUnfocused := Ini.ReadBool('vkNemu', VKNEMU_KEY_UNFOCUSED, AUnfocused);
          InputMode  := Ini.ReadString('vkNemu', VKNEMU_KEY_INPUT, InputMode);
          DelayVal   := Ini.ReadInteger('vkNemu', VKNEMU_KEY_DELAY, DelayVal);
        finally
          Ini.Free;
        end;
      end;
    end;

    if Assigned(FVkNemuCheckBox) then FVkNemuCheckBox.Checked := AEnabled;
    if Assigned(FVkNemuIdleFpsSpin) then FVkNemuIdleFpsSpin.Value := IdleFps;
    if Assigned(FVkNemuTimeoutSpin) then FVkNemuTimeoutSpin.Value := TimeoutVal;
    if Assigned(FVkNemuUnfocusedCheckBox) then FVkNemuUnfocusedCheckBox.Checked := AUnfocused;
    if Assigned(FVkNemuInputCombo) then FVkNemuInputCombo.Text := InputMode;
    if Assigned(FVkNemuDelaySpin) then FVkNemuDelaySpin.Value := DelayVal;

    if Assigned(FVkNemuToggle) and Assigned(FVkNemuCheckBox) then
      FVkNemuToggle.Checked := FVkNemuCheckBox.Checked;
    if Assigned(FVkNemuToggleBtn) and Assigned(FVkNemuCheckBox) then
      FVkNemuToggleBtn.ImageIndex := IfThen(FVkNemuCheckBox.Checked, 1, 0);
    if Assigned(FVkNemuUnfocusedToggle) and Assigned(FVkNemuUnfocusedCheckBox) then
      FVkNemuUnfocusedToggle.Checked := FVkNemuUnfocusedCheckBox.Checked;

    VkNemuToggleChange(nil);
    UpdateVkNemuFlowDiagram;
  finally
    FLoadingConfig := WasLoading;
  end;
end;

procedure Tgoverlayform.SaveVkNemuConfig;
var
  AEnabled, AUnfocused: Boolean;
  IdleFps, TimeoutVal, DelayVal: Integer;
  InputMode, BgmodPath, ConfigPath: string;
  Ini: TIniFile;

  procedure WriteBgmod(const APath: string);
  begin
    ForceDirectories(ExtractFilePath(APath));
    Ini := TIniFile.Create(APath);
    try
      Ini.WriteString('Config', 'GOVERLAY_VKNEMU', IfThen(AEnabled, '1', '0'));
      Ini.WriteInteger('Config', 'VKNEMU_IDLE_FPS', IdleFps);
      Ini.WriteInteger('Config', 'VKNEMU_TIMEOUT', TimeoutVal);
      Ini.WriteString('Config', 'VKNEMU_UNFOCUSED', IfThen(AUnfocused, '1', '0'));
      Ini.WriteString('Config', 'VKNEMU_INPUT', InputMode);
      Ini.WriteInteger('Config', 'VKNEMU_DELAY', DelayVal);
    finally
      Ini.Free;
    end;
  end;

begin
  if not Assigned(FVkNemuToggle) then Exit;
  EnsureActiveGameProfilePromoted;

  AEnabled := FVkNemuToggle.Checked;
  if Assigned(FVkNemuIdleFpsSpin) then IdleFps := FVkNemuIdleFpsSpin.Value else IdleFps := 30;
  if Assigned(FVkNemuTimeoutSpin) then TimeoutVal := FVkNemuTimeoutSpin.Value else TimeoutVal := 2;
  if Assigned(FVkNemuUnfocusedToggle) then AUnfocused := FVkNemuUnfocusedToggle.Checked else AUnfocused := True;
  if Assigned(FVkNemuInputCombo) and (Trim(FVkNemuInputCombo.Text) <> '') then
    InputMode := LowerCase(Trim(FVkNemuInputCombo.Text))
  else
    InputMode := 'all';
  if Assigned(FVkNemuDelaySpin) then DelayVal := FVkNemuDelaySpin.Value else DelayVal := 0;

  BgmodPath := GetGameConfigDir(FActiveGameName) + 'bgmod.conf';
  WriteBgmod(BgmodPath);

  if FActiveGameName = '' then
  begin
    ConfigPath := GetConfigFilePath;
    ForceDirectories(ExtractFilePath(ConfigPath));
    Ini := TIniFile.Create(ConfigPath);
    try
      Ini.WriteString('vkNemu', VKNEMU_KEY_ENABLED, IfThen(AEnabled, '1', '0'));
      Ini.WriteInteger('vkNemu', VKNEMU_KEY_IDLE_FPS, IdleFps);
      Ini.WriteInteger('vkNemu', VKNEMU_KEY_TIMEOUT, TimeoutVal);
      Ini.WriteString('vkNemu', VKNEMU_KEY_UNFOCUSED, IfThen(AUnfocused, '1', '0'));
      Ini.WriteString('vkNemu', VKNEMU_KEY_INPUT, InputMode);
      Ini.WriteInteger('vkNemu', VKNEMU_KEY_DELAY, DelayVal);
    finally
      Ini.Free;
    end;
  end;
end;

procedure Tgoverlayform.SyncAllToggles;
begin
  if Assigned(FMangoHelper) then
    TMangoHudUiHelper(FMangoHelper).SyncAllToggles;
  if Assigned(FOptiScalerHelper) then
    TOptiScalerTabHelper(FOptiScalerHelper).SyncAllToggles;
  SyncMangoHudMasterToggle;
  SyncVkSumiMasterToggle;
  SyncTweaksMasterToggle;
end;

procedure SetChildrenEnabled(AParent: TWinControl; AEnabled: Boolean;
  AExclude1: TControl = nil; AExclude2: TControl = nil);
  procedure ApplyChildren(ANode: TWinControl);
  var
    i: Integer;
    C: TControl;
  begin
    for i := 0 to ANode.ControlCount - 1 do
    begin
      C := ANode.Controls[i];
      if (C = AExclude1) or (C = AExclude2) then Continue;
      C.Enabled := AEnabled;
      if C is TWinControl then
        ApplyChildren(TWinControl(C));
    end;
  end;
begin
  if not Assigned(AParent) then Exit;
  AParent.Enabled := True;
  ApplyChildren(AParent);
end;

procedure Tgoverlayform.SyncMangoHudMasterToggle;
var
  CfgPath: string;
  Ini: TIniFile;
  IsOn: Boolean;
begin
  IsOn := False;
  CfgPath := GetEffectiveConfigDir + 'bgmod.conf';
  if FileExists(CfgPath) then
  begin
    Ini := TIniFile.Create(CfgPath);
    try
      IsOn := Ini.ReadString('Config', 'GOVERLAY_MANGOHUD', '0') = '1';
    finally
      Ini.Free;
    end;
  end;
  FNavToolEnabled[0] := IsOn;
  FSyncingMangoHudToggle := True;
  try
    if Assigned(FMhClassicMasterToggle) then
      FMhClassicMasterToggle.Checked := IsOn;
    if Assigned(FMangoHudNextUi) then
      FMangoHudNextUi.SetMasterToggleChecked(IsOn);
  finally
    FSyncingMangoHudToggle := False;
  end;
  if Assigned(FMangoHudNextUi) then
    FMangoHudNextUi.SetContentEnabled(IsOn);
  SetChildrenEnabled(FPresetsWrapper, IsOn, FMhClassicMasterToggle, layoutsLabel);
  if Assigned(FMhClassicMasterToggle) then
    FMhClassicMasterToggle.Enabled := True;
  SetChildrenEnabled(visualTabSheet, IsOn);
  SetChildrenEnabled(performanceTabSheet, IsOn);
  SetChildrenEnabled(metricsTabSheet, IsOn);
  SetChildrenEnabled(extrasTabSheet, IsOn);
end;

procedure Tgoverlayform.MangoHudMasterToggleChange(Sender: TObject);
var
  CfgPath: string;
  Ini: TIniFile;
  IsOn: Boolean;
begin
  if FLoadingConfig or FSyncingMangoHudToggle then Exit;
  if not (Sender is TToggleSwitch) then Exit;
  IsOn := TToggleSwitch(Sender).Checked;
  EnsureActiveGameProfilePromoted;
  CfgPath := GetGameConfigDir(FActiveGameName) + 'bgmod.conf';
  ForceDirectories(ExtractFilePath(CfgPath));
  Ini := TIniFile.Create(CfgPath);
  try
    Ini.WriteString('Config', 'GOVERLAY_MANGOHUD', IfThen(IsOn, '1', '0'));
  finally
    Ini.Free;
  end;
  FNavToolEnabled[0] := IsOn;
  FSyncingMangoHudToggle := True;
  try
    if Assigned(FMhClassicMasterToggle) and (Sender <> FMhClassicMasterToggle) then
      FMhClassicMasterToggle.Checked := IsOn;
    if Assigned(FMangoHudNextUi) and (Sender <> FMangoHudNextUi.MasterToggle) then
      FMangoHudNextUi.SetMasterToggleChecked(IsOn);
  finally
    FSyncingMangoHudToggle := False;
  end;
  if Assigned(FMangoHudNextUi) then
    FMangoHudNextUi.SetContentEnabled(IsOn);
  SetChildrenEnabled(FPresetsWrapper, IsOn, FMhClassicMasterToggle, layoutsLabel);
  if Assigned(FMhClassicMasterToggle) then
    FMhClassicMasterToggle.Enabled := True;
  SetChildrenEnabled(visualTabSheet, IsOn);
  SetChildrenEnabled(performanceTabSheet, IsOn);
  SetChildrenEnabled(metricsTabSheet, IsOn);
  SetChildrenEnabled(extrasTabSheet, IsOn);
end;

procedure Tgoverlayform.SyncVkSumiMasterToggle;
var
  CfgPath: string;
  Ini: TIniFile;
  IsOn, CanEnable: Boolean;
begin
  IsOn := False;
  CfgPath := GetEffectiveConfigDir + 'bgmod.conf';
  if FileExists(CfgPath) then
  begin
    Ini := TIniFile.Create(CfgPath);
    try
      IsOn := Ini.ReadString('Config', 'GOVERLAY_VKSUMI', '0') = '1';
    finally
      Ini.Free;
    end;
  end;
  FSyncingVkSumiToggle := True;
  try
    if Assigned(FVsMasterToggle) then
      FVsMasterToggle.Checked := IsOn;
  finally
    FSyncingVkSumiToggle := False;
  end;
  if Assigned(FVsEnabledCB) then
    FVsEnabledCB.Checked := IsOn;
  FNavToolEnabled[1] := GetGameToolEnabled(GetEffectiveGameName, 1);
  CanEnable := IsOn and TConfigManager.IsModuleEnabled(MODULE_VKSUMI) and IsVkSumiInstalled;
  SetChildrenEnabled(FVsCards[1], CanEnable, FVsMasterToggle, FVsLuminanceTitleLbl);
  SetChildrenEnabled(FVsCards[2], CanEnable);
  SetChildrenEnabled(FVsCards[0], CanEnable);
  if Assigned(FVsMasterToggle) then
    FVsMasterToggle.Enabled := TConfigManager.IsModuleEnabled(MODULE_VKSUMI) and IsVkSumiInstalled;
end;

procedure Tgoverlayform.VkSumiMasterToggleChange(Sender: TObject);
var
  CfgPath: string;
  Ini: TIniFile;
  IsOn, CanEnable: Boolean;
begin
  if FLoadingConfig or FSyncingVkSumiToggle then Exit;
  if not (Sender is TToggleSwitch) then Exit;
  IsOn := TToggleSwitch(Sender).Checked;
  EnsureActiveGameProfilePromoted;
  CfgPath := GetGameConfigDir(FActiveGameName) + 'bgmod.conf';
  ForceDirectories(ExtractFilePath(CfgPath));
  Ini := TIniFile.Create(CfgPath);
  try
    Ini.WriteString('Config', 'GOVERLAY_VKSUMI', IfThen(IsOn, '1', '0'));
  finally
    Ini.Free;
  end;
  if Assigned(FVsEnabledCB) then
    FVsEnabledCB.Checked := IsOn;
  FNavToolEnabled[1] := GetGameToolEnabled(GetEffectiveGameName, 1);
  CanEnable := IsOn and TConfigManager.IsModuleEnabled(MODULE_VKSUMI) and IsVkSumiInstalled;
  SetChildrenEnabled(FVsCards[1], CanEnable, FVsMasterToggle, FVsLuminanceTitleLbl);
  SetChildrenEnabled(FVsCards[2], CanEnable);
  SetChildrenEnabled(FVsCards[0], CanEnable);
  if Assigned(FVsMasterToggle) then
    FVsMasterToggle.Enabled := TConfigManager.IsModuleEnabled(MODULE_VKSUMI) and IsVkSumiInstalled;
end;

procedure Tgoverlayform.SyncTweaksMasterToggle;
var
  CfgPath: string;
  Ini: TIniFile;
  IsOn: Boolean;
begin
  IsOn := False;
  CfgPath := GetEffectiveConfigDir + 'bgmod.conf';
  if FileExists(CfgPath) then
  begin
    Ini := TIniFile.Create(CfgPath);
    try
      IsOn := Ini.ReadString('Config', 'GOVERLAY_TWEAKS', '0') = '1';
    finally
      Ini.Free;
    end;
  end;
  FNavToolEnabled[3] := IsOn;
  FSyncingTweaksToggle := True;
  try
    if Assigned(FTweaksMasterToggle) then
      FTweaksMasterToggle.Checked := IsOn;
  finally
    FSyncingTweaksToggle := False;
  end;
  if Assigned(FGamepadNav) then FGamepadNav.NotifyContextChanged;
  if Assigned(FTweaksPaintBox) then FTweaksPaintBox.Invalidate;
  if Assigned(FArgsPaintBox) then FArgsPaintBox.Invalidate;
end;

procedure Tgoverlayform.TweaksMasterToggleChange(Sender: TObject);
var
  CfgPath: string;
  Ini: TIniFile;
  IsOn: Boolean;
begin
  if FLoadingConfig or FSyncingTweaksToggle then Exit;
  if not (Sender is TToggleSwitch) then Exit;
  IsOn := TToggleSwitch(Sender).Checked;
  EnsureActiveGameProfilePromoted;
  CfgPath := GetGameConfigDir(FActiveGameName) + 'bgmod.conf';
  ForceDirectories(ExtractFilePath(CfgPath));
  Ini := TIniFile.Create(CfgPath);
  try
    Ini.WriteString('Config', 'GOVERLAY_TWEAKS', IfThen(IsOn, '1', '0'));
  finally
    Ini.Free;
  end;
  FNavToolEnabled[3] := IsOn;
  if Assigned(FGamepadNav) then FGamepadNav.NotifyContextChanged;
  if Assigned(FTweaksPaintBox) then FTweaksPaintBox.Invalidate;
  if Assigned(FArgsPaintBox) then FArgsPaintBox.Invalidate;
end;

procedure Tgoverlayform.LoadVkBasaltConfig;
var
  Settings: TVkBasaltSettings;
begin
  FLoadingConfig := True;
  try
    // Reset all controls before loading so stale values from a previous config
    // do not bleed into the newly loaded one.
    acteffectsListBox.Items.Clear;
    casTrackBar.Position  := 0;
    fxaaTrackBar.Position := 0;
    smaaTrackBar.Position := 0;
    dlsTrackBar.Position  := 0;
    casvalueLabel.Caption  := '0';
    fxaavalueLabel.Caption := '0';
    smaavalueLabel.Caption := '0';
    dlsvalueLabel.Caption  := '0';
    if Assigned(FVkCasValLbl) then FVkCasValLbl.Caption := '0';
    if Assigned(FVkFxaaValLbl) then FVkFxaaValLbl.Caption := '0';
    if Assigned(FVkSmaaValLbl) then FVkSmaaValLbl.Caption := '0';
    if Assigned(FVkDlsValLbl) then FVkDlsValLbl.Caption := '0';

    if not Assigned(FPipelineEffects) then
      FPipelineEffects := TStringList.Create;
    FPipelineEffects.Clear;

    if not FileExists(VKBASALTCFGFILE) then
    begin
      if Assigned(FVkLutPathEdit) then FVkLutPathEdit.Text := '';
      if Assigned(FVkPipelinePB) then FVkPipelinePB.Invalidate;
      Exit;
    end;

    if not overlay_config.LoadVkBasaltConfig(VKBASALTCFGFILE, aveffectsListbox.Items, acteffectsListBox.Items, Settings, FPipelineEffects) then
      Exit;

    // Map settings back to controls
    casTrackBar.Position := Settings.CasPosition;
    casvalueLabel.Caption := IntToStr(casTrackBar.Position);
    if Assigned(FVkCasValLbl) then FVkCasValLbl.Caption := casvalueLabel.Caption;

    fxaaTrackBar.Position := Settings.FxaaPosition;
    fxaavalueLabel.Caption := IntToStr(fxaaTrackBar.Position);
    if Assigned(FVkFxaaValLbl) then FVkFxaaValLbl.Caption := fxaavalueLabel.Caption;

    smaaTrackBar.Position := Settings.SmaaPosition;
    smaavalueLabel.Caption := IntToStr(smaaTrackBar.Position);
    if Assigned(FVkSmaaValLbl) then FVkSmaaValLbl.Caption := smaavalueLabel.Caption;

    dlsTrackBar.Position := Settings.DlsPosition;
    dlsvalueLabel.Caption := IntToStr(dlsTrackBar.Position);
    if Assigned(FVkDlsValLbl) then FVkDlsValLbl.Caption := dlsvalueLabel.Caption;

    if Assigned(FVkLutPathEdit) then
      FVkLutPathEdit.Text := Settings.LutFile;

    if Settings.ToggleKey <> '' then
    begin
      vkbtogglekeyCombobox.Text := Settings.ToggleKey;
      if Assigned(FVkToggleCaptureBtn) then
        FVkToggleCaptureBtn.Caption := '⌨ ' + Settings.ToggleKey;
    end;

    if Assigned(FVkReshadePB) then FVkReshadePB.Invalidate;
    if Assigned(FVkPipelinePB) then FVkPipelinePB.Invalidate;
  finally
    FLoadingConfig := False;
  end;
end;

procedure Tgoverlayform.reshadeTabSheetShow(Sender: TObject);
var
  VkShadersDir: string;
begin
  if PerfLogEnabled then PerfLog('tab_show', 0, 'reshade');
  UpdateTabModulePlaceholders;

  VkShadersDir := TConfigManager.GetReshadeFolder;
  if DirectoryExists(VkShadersDir) and (aveffectsListbox.Items.Count = 0) then
  begin
    ListFilesToListBox(VkShadersDir, aveffectsListbox, ['.fx', '.glsl']);
    aveffectsListbox.Enabled := True;
    acteffectsListbox.Enabled := True;
    addBitbtn.Enabled := True;
    subBitbtn.Enabled := True;
    reshaderefreshBitbtn.Enabled := True;
    if Assigned(FVkReshadePB) then
      FVkReshadePB.Invalidate;
  end;

  if Assigned(FReshadeHelper) then
  begin
    TReshadeTabHelper(FReshadeHelper).UpdateReShadeTheme;
    TReshadeTabHelper(FReshadeHelper).RefreshStatus;
    TReshadeTabHelper(FReshadeHelper).UpdateVkBasaltBanner(IsVkBasaltInstalled);
    if Assigned(reshadeTabSheet) and (reshadeTabSheet.ClientWidth > 0) then
      TReshadeTabHelper(FReshadeHelper).ReflowReShadeTab(reshadeTabSheet.ClientWidth);
  end;
end;

procedure Tgoverlayform.ReshadeTabSheetResize(Sender: TObject);
begin
  if GSuppressLayoutReflow then Exit;
  if (goverlayPageControl.ActivePage = reshadeTabSheet) and Assigned(FReshadeHelper) and
     Assigned(reshadeTabSheet) and (reshadeTabSheet.ClientWidth > 0) then
    TReshadeTabHelper(FReshadeHelper).ReflowReShadeTab(reshadeTabSheet.ClientWidth);
end;

procedure Tgoverlayform.vkbasaltTabSheetShow(Sender: TObject);
var
  RepoDir: string;
  ContentW: Integer;
begin
  if PerfLogEnabled then PerfLog('tab_show', 0, 'vkbasalt');
  UpdateTabModulePlaceholders;
  if not TConfigManager.IsModuleEnabled(MODULE_VKBASALT) then
  begin
    SetSaveBtnEnabled(False);
    Exit;
  end;

  // Reload vkBasalt config whenever the tab becomes visible so that
  // changes saved from another context (or another tab switch) are reflected
  // in the UI. This fixes the issue where switching away and back to vkBasalt
  // would show stale/reset values even though the file was saved correctly.
  LoadVkBasaltConfig;

  ContentW := vkbasaltTabSheet.ClientWidth;
  if ContentW < 400 then
    ContentW := Max(1, Self.ClientWidth - IfThen(FNavCollapsed, NAV_W_COLLAPSED, NAV_W_EXPANDED));
  ReflowVkBasaltTab(ContentW);

  if Assigned(FBasaltHelper) then
    TVkBasaltTabHelper(FBasaltHelper).UpdateVkBasaltTheme;

  if not FReshadeDownloadedOnFirstShow and TConfigManager.IsModuleEnabled(MODULE_VKBASALT) then
  begin
    FReshadeDownloadedOnFirstShow := True;
    RepoDir := TConfigManager.GetReshadeFolder;
    if not DirectoryExists(RepoDir) then
    begin
      FAutoDownloadingReshade := True;
      try
        reshaderefreshBitBtnClick(nil);
      finally
        FAutoDownloadingReshade := False;
      end;
    end;
  end;
end;

procedure Tgoverlayform.VkBasaltTabSheetResize(Sender: TObject);
begin
  if GSuppressLayoutReflow then Exit;
  if (goverlayPageControl.ActivePage = vkbasaltTabSheet) and (vkbasaltTabSheet.ClientWidth > 0) then
    ReflowVkBasaltTab(vkbasaltTabSheet.ClientWidth);
end;

procedure Tgoverlayform.vkSumiTabSheetShow(Sender: TObject);
var
  ContentW: Integer;
  Card: TPanel;
  ci, gi: Integer;
begin
  if PerfLogEnabled then PerfLog('tab_show', 0, 'vksumi');
  UpdateTabModulePlaceholders;
  UpdateToolMissingDependencyBanners;
  if (not TConfigManager.IsModuleEnabled(MODULE_VKSUMI)) or (not IsVkSumiInstalled) then
  begin
    if Assigned(FVsCards[1]) then SetControlTreeEnabled(FVsCards[1], False);
    if Assigned(FVsCards[2]) then SetControlTreeEnabled(FVsCards[2], False);
    if Assigned(FVsCards[0]) then SetControlTreeEnabled(FVsCards[0], False);
    SetSaveBtnEnabled(False);
    if Assigned(FVsScrollBox) then
      ContentW := FVsScrollBox.ClientWidth
    else
      ContentW := vksumiTabSheet.ClientWidth;
    if ContentW < 400 then ContentW := 400;
    ReflowVkSumiTab(ContentW);
    Exit;
  end;

  LoadVkSumiConfig;
  SyncVkSumiMasterToggle;
  // Reflow vkSumi tab with correct width when tab becomes visible
  if Assigned(FVsScrollBox) then
    ContentW := FVsScrollBox.ClientWidth
  else
    ContentW := vksumiTabSheet.ClientWidth;
  if ContentW < 400 then ContentW := 400;
  ReflowVkSumiTab(ContentW);

  // Force section repaint
  for ci := 1 to 2 do
  begin
    Card := FVsCards[ci];
    if Assigned(Card) then
      for gi := 0 to Card.ControlCount - 1 do
        if Card.Controls[gi] is TPanel then
          TPanel(Card.Controls[gi]).Invalidate;
  end;
end;

procedure Tgoverlayform.presetTabSheetShow(Sender: TObject);
var
  ContentW: Integer;
begin
  if PerfLogEnabled then PerfLog('tab_show', 0, 'preset');
  if Assigned(FFADock) then FFADock.UpdateForTab(True, True, False);
  ContentW := Max(1, Self.ClientWidth - goverlayPaintBox.Width);
  ReflowPresetTab(ContentW);
end;

procedure Tgoverlayform.performanceTabSheetShow(Sender: TObject);
var
  ContentW: Integer;
begin
  if PerfLogEnabled then PerfLog('tab_show', 0, 'performance');
  if Assigned(FFADock) then FFADock.UpdateForTab(True, True, False);
  ContentW := Max(1, Self.ClientWidth - goverlayPaintBox.Width);
  ReflowPerformanceTab(ContentW, Self.ClientHeight);
  UpdatePerfCardTheme;
  if Assigned(FMangoHelper) then
    TMangoHudUiHelper(FMangoHelper).SyncPerformanceToggles;
  if Assigned(FVkNemuSec) then
    SetControlTreeEnabled(FVkNemuSec, True)
  else
    VkNemuToggleChange(nil);
end;

procedure Tgoverlayform.visualTabSheetShow(Sender: TObject);
var
  ContentW: Integer;
begin
  if PerfLogEnabled then PerfLog('tab_show', 0, 'visual');
  if Assigned(FFADock) then FFADock.UpdateForTab(True, True, False);
  ContentW := Max(1, Self.ClientWidth - goverlayPaintBox.Width);
  ReflowVisualTab(ContentW, Self.ClientHeight);
  UpdateVisualCardTheme;
  if Assigned(FMangoHelper) then
  begin
    TMangoHudUiHelper(FMangoHelper).SyncVisualToggles;
    TMangoHudUiHelper(FMangoHelper).SyncVisualPills;
  end;
end;

procedure Tgoverlayform.metricsTabSheetShow(Sender: TObject);
begin
  if PerfLogEnabled then PerfLog('tab_show', 0, 'metrics');
  if Assigned(FFADock) then FFADock.UpdateForTab(True, True, False);
  if Assigned(FMangoHelper) then
  begin
    TMangoHudUiHelper(FMangoHelper).ReflowMetricsTab(metricsTabSheet.ClientWidth);
    TMangoHudUiHelper(FMangoHelper).UpdateMetricsCardTheme;
    TMangoHudUiHelper(FMangoHelper).SyncMetricsToggles;
  end;
end;

procedure Tgoverlayform.extrasTabSheetShow(Sender: TObject);
begin
  if PerfLogEnabled then PerfLog('tab_show', 0, 'extras');
  if Assigned(FFADock) then FFADock.UpdateForTab(True, True, False);
  if Assigned(FMangoHelper) then
  begin
    TMangoHudUiHelper(FMangoHelper).ReflowExtrasTab(extrasTabSheet.ClientWidth);
    TMangoHudUiHelper(FMangoHelper).UpdateExtrasCardTheme;
    TMangoHudUiHelper(FMangoHelper).SyncExtrasToggles;
  end;
end;

procedure Tgoverlayform.benchmarksTabSheetShow(Sender: TObject);
begin
  if PerfLogEnabled then PerfLog('tab_show', 0, 'benchmarks');
  if Assigned(FFADock) then
    FFADock.UpdateForTab(False, False, False, False, False);
  if Assigned(FPasPlotPanel) then
  begin
    FPasPlotPanel.ApplyThemeStyling;
    FPasPlotPanel.RefreshGamesAndRuns(FActiveGameName);
    if Assigned(benchmarksTabSheet) and (benchmarksTabSheet.ClientWidth > 0) then
      FPasPlotPanel.ReflowLayout(benchmarksTabSheet.ClientWidth);
  end;
end;

procedure Tgoverlayform.BenchmarksTabSheetResize(Sender: TObject);
begin
  if GSuppressLayoutReflow then Exit;
  if Assigned(FPasPlotPanel) and Assigned(benchmarksTabSheet) and (benchmarksTabSheet.ClientWidth > 0) then
    FPasPlotPanel.ReflowLayout(benchmarksTabSheet.ClientWidth);
end;

procedure Tgoverlayform.tweaksTabSheetShow(Sender: TObject);
begin
  if PerfLogEnabled then PerfLog('tab_show', 0, 'tweaks');
  LoadTweaksFromFGMod;
  SyncTweaksMasterToggle;
  UpdateToolMissingDependencyBanners;
  if Assigned(FTweaksPaintBox) then
    FTweaksPaintBox.Invalidate;
end;

procedure Tgoverlayform.launchArgsTabSheetShow(Sender: TObject);
begin
  if PerfLogEnabled then PerfLog('tab_show', 0, 'launch_args');
  LoadTweaksFromFGMod;
  UpdateToolMissingDependencyBanners;
  if Assigned(FArgsPaintBox) then
    FArgsPaintBox.Invalidate;
end;

// ============================================================================
// MODERN DESIGN SYSTEM HELPERS
// ============================================================================
// ============================================================================
// KEYBOARD SHORTCUTS HANDLER
// ============================================================================

procedure Tgoverlayform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  // Ctrl+S = Save configuration
  if (Shift = [ssCtrl]) and (Key = Ord('S')) then
  begin
    saveBitBtnClick(nil);
    ShowStatusMessage('⚙️ Configuration saved successfully!');
    Key := 0;  // Mark as handled
  end
  // Ctrl+C = Copy command
  else if (Shift = [ssCtrl]) and (Key = Ord('C')) then
  begin
    commandPaintBoxClick(nil);
    ShowStatusMessage('📋 Command copied to clipboard!');
    Key := 0;
  end
  // Ctrl+F = Focus search field
  else if (Shift = [ssCtrl]) and (Key = Ord('F')) then
  begin
    if Assigned(searchEdit) then
    begin
      searchEdit.SetFocus;
      searchEdit.SelectAll;
      ShowStatusMessage('Type to search...');
    end;
    Key := 0;
  end
  // F1 = Help/How to use
  else if Key = VK_F1 then
  begin
    howtoBitBtnClick(nil);
    Key := 0;
  end;
end;

// ============================================================================
// STATUS BAR AND SEARCH HELPERS
// ============================================================================

procedure Tgoverlayform.ShowStatusMessage(const AMessage: string; ADuration: Integer = 3000);
begin
  if not Assigned(statusBar) then Exit;
  
  statusBar.SimpleText := AMessage;
  
  // Reset and start timer for auto-clear
  if Assigned(FStatusTimer) then
  begin
    FStatusTimer.Enabled := False;
    FStatusTimer.Interval := ADuration;
    FStatusTimer.Enabled := True;
  end;
end;

procedure Tgoverlayform.StatusTimerTick(Sender: TObject);
begin
  if Assigned(statusBar) then
    statusBar.SimpleText := '';
  
  if Assigned(FStatusTimer) then
    FStatusTimer.Enabled := False;
end;

procedure Tgoverlayform.ClearSearchHighlights;
var
  i, j, k: Integer;
  TabSheet: TTabSheet;
  Container: TWinControl;
  ThemeTextColor: TColor;
  ThemeBgColor: TColor;
begin
  // Use the current theme colors to restore controls properly
  if CurrentTheme = tmDark then
  begin
    ThemeTextColor := DarkTextColor;
    ThemeBgColor   := DarkBackgroundColor;
  end
  else
  begin
    ThemeTextColor := LightTextColor;
    ThemeBgColor   := LightBackgroundColor;
  end;

  for i := 0 to goverlayPageControl.PageCount - 1 do
  begin
    TabSheet := goverlayPageControl.Pages[i];

    for j := 0 to TabSheet.ControlCount - 1 do
    begin
      if TabSheet.Controls[j] is TCheckBox then
      begin
        TCheckBox(TabSheet.Controls[j]).Font.Style := [];
        TCheckBox(TabSheet.Controls[j]).Font.Color := ThemeTextColor;
        TCheckBox(TabSheet.Controls[j]).Color := ThemeBgColor;
      end
      else if TabSheet.Controls[j] is TLabel then
      begin
        TLabel(TabSheet.Controls[j]).Font.Style := [];
        TLabel(TabSheet.Controls[j]).Font.Color := ThemeTextColor;
        TLabel(TabSheet.Controls[j]).Transparent := True;
      end;

      if TabSheet.Controls[j] is TWinControl then
      begin
        Container := TWinControl(TabSheet.Controls[j]);
        for k := 0 to Container.ControlCount - 1 do
        begin
          if Container.Controls[k] is TCheckBox then
          begin
            TCheckBox(Container.Controls[k]).Font.Style := [];
            TCheckBox(Container.Controls[k]).Font.Color := ThemeTextColor;
            TCheckBox(Container.Controls[k]).Color := ThemeBgColor;
          end
          else if Container.Controls[k] is TLabel then
          begin
            TLabel(Container.Controls[k]).Font.Style := [];
            TLabel(Container.Controls[k]).Font.Color := ThemeTextColor;
            TLabel(Container.Controls[k]).Transparent := True;
          end;
        end;
      end;
    end;
  end;
end;

procedure Tgoverlayform.SearchEditChange(Sender: TObject);
var
  i, j, k: Integer;
  TabSheet: TTabSheet;
  Container: TWinControl;
  Query: string;
  FoundAny: Boolean;
  MatchCount: Integer;
  
  procedure CheckControl(AControl: TControl);
  begin
    if AControl is TCheckBox then
    begin
      if Pos(Query, LowerCase(TCheckBox(AControl).Caption)) > 0 then
      begin
        TCheckBox(AControl).Font.Style := [fsBold];
        TCheckBox(AControl).Font.Color := clBlack;
        TCheckBox(AControl).Color := $00FFFF80;  // Light yellow background
        Inc(MatchCount);
        WriteLn('[SEARCH] Match (CheckBox): ', TCheckBox(AControl).Caption);
        if not FoundAny then
        begin
          goverlayPageControl.ActivePage := TabSheet;
          FoundAny := True;
        end;
      end;
    end
    else if AControl is TLabel then
    begin
      if Pos(Query, LowerCase(TLabel(AControl).Caption)) > 0 then
      begin
        TLabel(AControl).Font.Style := [fsBold];
        TLabel(AControl).Font.Color := clBlack;
        TLabel(AControl).Color := $00FFFF80;  // Light yellow background
        TLabel(AControl).Transparent := False;
        Inc(MatchCount);
        if not FoundAny then
        begin
          goverlayPageControl.ActivePage := TabSheet;
          FoundAny := True;
        end;
      end;
    end;
  end;
  
begin
  Query := LowerCase(Trim(searchEdit.Text));
  
  // Clear if query is too short
  if Length(Query) < 2 then
  begin
    ClearSearchHighlights;
    if Length(Query) > 0 then
      ShowStatusMessage('Type at least 2 characters to search');
    Exit;
  end;
  
  ClearSearchHighlights;
  FoundAny := False;
  MatchCount := 0;
  
  // Search in all tabs
  for i := 0 to goverlayPageControl.PageCount - 1 do
  begin
    TabSheet := goverlayPageControl.Pages[i];
    // Check direct controls
    for j := 0 to TabSheet.ControlCount - 1 do
    begin
      CheckControl(TabSheet.Controls[j]);
      
      // Also search inside containers (GroupBox, Panel, etc)
      if TabSheet.Controls[j] is TWinControl then
      begin
        Container := TWinControl(TabSheet.Controls[j]);
        for k := 0 to Container.ControlCount - 1 do
        begin
          CheckControl(Container.Controls[k]);
        end;
      end;
    end;
  end;
  
  if FoundAny then
    ShowStatusMessage(Format('%d result(s) for: "%s"', [MatchCount, searchEdit.Text]))
  else
    ShowStatusMessage(Format('No results for: "%s"', [searchEdit.Text]));
end;

procedure Tgoverlayform.FormClose(Sender: TObject; var CloseAction: TCloseAction);
var
  k: Integer;
begin
  if Assigned(autoSaveTimer) and autoSaveTimer.Enabled then
  begin
    autoSaveTimer.Enabled := False;
    if not FClearedConfig then
      TriggerAutoSave;
  end;
  if not FClearedConfig then
    SaveWindowGeometry;
  FClosing := True;
  if Assigned(FGamesHelper) then
    TGamesTabHelper(FGamesHelper).CancelPendingGameLoads;
  if Assigned(FCoverThread) then
  begin
    FCoverThread.Terminate;
    FCoverThread := nil; // thread frees itself (FreeOnTerminate = True)
  end;
  if Assigned(FNonSteamCoverThread) then
  begin
    FNonSteamCoverThread.Terminate;
    FNonSteamCoverThread := nil; // thread frees itself (FreeOnTerminate = True)
  end;
  if Assigned(FOrigCovers) then
  begin
    for k := 0 to FOrigCovers.Count - 1 do
      if FOrigCovers[k] <> nil then
        TLazIntfImage(FOrigCovers[k]).Free;
    FreeAndNil(FOrigCovers);
  end;
  FreeAndNil(FCardPanels);
  FSidebarThumbCacheSrc := nil;
  FreeAndNil(FSidebarThumbCache);
  FreeAndNil(FGlobalThumbPng);
  FreeAndNil(FMangoIconGfx);
  FreeAndNil(FOptiIconGfx);
  FreeAndNil(FOptiScalerPngLogo);
  FreeAndNil(FDlssEnablerPngLogo);
  FreeAndNil(FNoneUpscalerPngLogo);
  FreeAndNil(FHelixSrPngLogo);
  FreeAndNil(FDlssNrPngLogo);
  FreeAndNil(FOptiScalerPngLogoDimmed);
  FreeAndNil(FDlssEnablerPngLogoDimmed);
  FreeAndNil(FNoneUpscalerPngLogoDimmed);
  FreeAndNil(FHelixSrPngLogoDimmed);
  FreeAndNil(FDlssNrPngLogoDimmed);
  FreeAndNil(FOptiScalerHelper);
  FreeAndNil(FLosslessScalingHelper);
  FreeAndNil(FReshadeHelper);
  FreeAndNil(FHomeHelper);
  if Assigned(FGamepadPollTimer) then
    FGamepadPollTimer.Enabled := False;
  FreeAndNil(FGamepadNav);
  FreeAndNil(FGamepadInput);
  ScrollRouter.Uninstall;
  FreeAndNil(FNavHelper);
  FreeAndNil(FTweaksHelper);
  FreeAndNil(FTabAnimator);
  FreeAndNil(FGameHubHelper);
  FreeAndNil(FGamesHelper);
  FreeAndNil(FBasaltHelper);
  FreeAndNil(FMangoHelper);
  if Assigned(FCachedMissingDeps) then
    FreeAndNil(FCachedMissingDeps);
  ExecuteGUICommand('killall pascube');
  ExecuteGUICommand('killall vkcube');
end;

destructor Tgoverlayform.Destroy;
begin
  ScrollRouter.Uninstall;
  if Assigned(FMangoHudEnginePill) then
    FreeAndNil(FMangoHudEnginePill);
  if Assigned(FMangoHudNextUi) then
    FreeAndNil(FMangoHudNextUi);
  if Assigned(FGameProfilePill) then
    FreeAndNil(FGameProfilePill);
  if Assigned(FCachedMissingDeps) then
    FreeAndNil(FCachedMissingDeps);
  inherited Destroy;
end;

procedure Tgoverlayform.UnanchorControl(Ctrl: TControl);
begin
  if Assigned(Ctrl) then
  begin
    Ctrl.AnchorSideLeft.Control := nil;
    Ctrl.AnchorSideRight.Control := nil;
    Ctrl.AnchorSideTop.Control := nil;
    Ctrl.AnchorSideBottom.Control := nil;
    Ctrl.Anchors := [akTop, akLeft];
  end;
end;

procedure Tgoverlayform.UnanchorAllChildren(AParent: TWinControl);
var
  i: Integer;
begin
  if not Assigned(AParent) then Exit;
  for i := 0 to AParent.ControlCount - 1 do
    UnanchorControl(AParent.Controls[i]);
end;

procedure Tgoverlayform.UpdateCommandPanelRightAnchor(AButtonsVisible: Boolean);
begin
  if not Assigned(commandPanel) then Exit;
  if AButtonsVisible and Assigned(FPreviewBtn) then
  begin
    commandPanel.AnchorSideRight.Control := FPreviewBtn;
    commandPanel.AnchorSideRight.Side    := asrLeft;
    commandPanel.BorderSpacing.Right     := 6;
  end
  else if Assigned(goverlaybarPanel) then
  begin
    commandPanel.AnchorSideRight.Control := goverlaybarPanel;
    commandPanel.AnchorSideRight.Side    := asrRight;
    commandPanel.BorderSpacing.Right     := 153;
  end;
end;

// ---------------------------------------------------------------------------
//  InitFloatingDock — creates the floating action pill-dock anchored to
//  goverlayPanel (the main content area) and wires its three action buttons.
// ---------------------------------------------------------------------------

procedure Tgoverlayform.InitFloatingDock;
begin
  FFADock := TFloatingActionDock.Create(goverlayPanel);
  FFADock.OnPreviewClick := @DockPreviewClick;
  FFADock.OnMenuClick    := @DockMenuClick;
  FFADock.OnAddClick     := @DockAddClick;
  FFADock.OnFinishClick  := @DockFinishClick;
  // Initialize for initial Games tab
  FFADock.UpdateForTab(False, True, True, True, False, '+ Add Folder');

  // Initialize floating overlays
  FFloatingToast    := TFloatingToast.Create(goverlayPanel);
  FFloatingProgress := TFloatingProgressBanner.Create(goverlayPanel);

  // Compact segmented pill for active game mode (Global vs Custom Profile)
  FGameProfilePill := TGameProfilePill.Create(goverlayPanel);
  FGameProfilePill.OnSelectGlobal := @UseGlobalBtnClick;
  FGameProfilePill.OnSelectCustom := @UseCustomProfileClick;

  // Global MangoHud Engine selector pill (Next | Classic)
  FMangoHudEngine := TConfigManager.GetMangoHudEngine(IsMangoHudNextInstalled);
  if (FMangoHudEngine = mheNext) and (not IsMangoHudNextInstalled) then
    FMangoHudEngine := mheClassic;
  FMangoHudEnginePill := TMangoHudEnginePill.Create(goverlayPanel);
  FMangoHudEnginePill.SetEngine(FMangoHudEngine, False);
  FMangoHudEnginePill.OnSelectEngine := @MangoHudEnginePillChanged;

  // MangoHud Next 3-tab UI
  FMangoHudNextUi := TMangoHudNextUiHelper.Create(Self, goverlayPageControl);
  FMangoHudNextUi.OnConfigSaved := @MangoHudNextConfigSaved;
  FMangoHudNextUi.OnMasterToggleChange := @MangoHudMasterToggleChange;
  nextPresetTabSheet := FMangoHudNextUi.PresetTabSheet;
  nextDesignerTabSheet := FMangoHudNextUi.DesignerTabSheet;
  nextSettingsTabSheet := FMangoHudNextUi.SettingsTabSheet;
  if Assigned(benchmarksTabSheet) and Assigned(nextSettingsTabSheet) then
    benchmarksTabSheet.PageIndex := Min(nextSettingsTabSheet.PageIndex + 1, goverlayPageControl.PageCount - 1);
end;

// Dock: Preview button — forwards to the existing pascube / vkcube launch logic
procedure Tgoverlayform.DockPreviewClick(Sender: TObject);
begin
  PreviewBtnClick(nil);
end;

// Dock: Menu button — shows the options popup (save, presets, etc. or Games tab menu)
procedure Tgoverlayform.DockMenuClick(Sender: TObject);
begin
  if (goverlayPageControl.ActivePage = gamesTabSheet) and Assigned(FGamesHelper) then
    TGamesTabHelper(FGamesHelper).ShowGamesPopupMenu
  else
    popupBitBtnClick(nil);
end;

// Dock: Add button — opens custom environment variable creation dialog or folder picker
procedure Tgoverlayform.DockAddClick(Sender: TObject);
begin
  if (goverlayPageControl.ActivePage = gamesTabSheet) and Assigned(FGamesHelper) then
    TGamesTabHelper(FGamesHelper).AddNonSteamFolderClick(nil)
  else
    TweaksMD3FABClick(nil);
end;

// Dock: Finish Config button — opens the Finish Configuration modal dialog
procedure Tgoverlayform.DockFinishClick(Sender: TObject);
begin
  if Assigned(FReshadeHelper) then
    TReshadeTabHelper(FReshadeHelper).OfferD3DCompiler47OnApply;
  ShowFinishDialog(Self, GetLaunchCommand, FActiveGameName, FActiveGameIsNonSteam);
end;



procedure Tgoverlayform.SplashFormPaint(Sender: TObject);
var
  R: TRect;
begin
  if not Assigned(FSplashForm) then Exit;
  R := FSplashForm.ClientRect;
  FSplashForm.Canvas.GradientFill(R, RGBToColor(14, 24, 42), RGBToColor(6, 10, 20), gdVertical);
end;

type
  TTextIOFunc = function(var F: TextRec): Integer;

var
  OldStdoutInOut: TTextIOFunc = nil;
  OldStderrInOut: TTextIOFunc = nil;

function RedirectedStdoutInOut(var F: TextRec): Integer;
var
  S: string;
begin
  if F.BufPos > 0 then
  begin
    SetString(S, PChar(F.BufPtr), F.BufPos);

    if Assigned(OldStdoutInOut) then
      Result := OldStdoutInOut(F)
    else
      Result := 0;

    if Assigned(goverlayform) then
      goverlayform.AddSplashLogRaw(S);
  end
  else
    Result := 0;
end;

function RedirectedStderrInOut(var F: TextRec): Integer;
var
  S: string;
begin
  if F.BufPos > 0 then
  begin
    SetString(S, PChar(F.BufPtr), F.BufPos);

    if Assigned(OldStderrInOut) then
      Result := OldStderrInOut(F)
    else
      Result := 0;

    if Assigned(goverlayform) then
      goverlayform.AddSplashLogRaw(S);
  end
  else
    Result := 0;
end;

procedure InstallStdoutHook;
begin
  if OldStdoutInOut = nil then
  begin
    OldStdoutInOut := TTextIOFunc(TextRec(Output).InOutFunc);
    TextRec(Output).InOutFunc := @RedirectedStdoutInOut;
  end;
  if OldStderrInOut = nil then
  begin
    OldStderrInOut := TTextIOFunc(TextRec(ErrOutput).InOutFunc);
    TextRec(ErrOutput).InOutFunc := @RedirectedStderrInOut;
  end;
end;

procedure Tgoverlayform.ProcessSplashLogRaw(const S: string);
var
  I: Integer;
  CleanLine: string;
begin
  FSplashLogRawBuffer := FSplashLogRawBuffer + S;

  while Pos(#10, FSplashLogRawBuffer) > 0 do
  begin
    I := Pos(#10, FSplashLogRawBuffer);
    CleanLine := Copy(FSplashLogRawBuffer, 1, I - 1);
    if (Length(CleanLine) > 0) and (CleanLine[Length(CleanLine)] = #13) then
      Delete(CleanLine, Length(CleanLine), 1);

    Delete(FSplashLogRawBuffer, 1, I);

    if not Assigned(FSplashLogList) then
      FSplashLogList := TStringList.Create;

    FSplashLogList.Add(CleanLine);

    if Assigned(FSplashLogMemo) and Assigned(FSplashLogMemo.Parent) then
    begin
      FSplashLogMemo.Lines.Add(CleanLine);
    end;
  end;
end;

procedure Tgoverlayform.AddSplashLogRaw(const S: string);
begin
  ProcessSplashLogRaw(S);
end;

procedure Tgoverlayform.AddSplashLog(const AMsg: string);
begin
  AddSplashLogRaw(AMsg + sLineBreak);
end;

procedure Tgoverlayform.OnSplashLogFormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caFree;
  FSplashLogForm := nil;
  FSplashLogMemo := nil;
end;

procedure Tgoverlayform.OnSplashDetailsClick(Sender: TObject);
var
  LogHeader: TLabel;
begin
  if Assigned(FSplashLogForm) then
  begin
    FSplashLogForm.Show;
    FSplashLogForm.BringToFront;
    if Assigned(FSplashLogMemo) then
    begin
      GetGlobalLogs(FSplashLogMemo.Lines);
      FSplashLogMemo.SelStart := Length(FSplashLogMemo.Text);
    end;
    Exit;
  end;

  FSplashLogForm := TForm.Create(nil);
  FSplashLogForm.Caption := 'Initialization & Download Logs';
  FSplashLogForm.Width := 680;
  FSplashLogForm.Height := 420;
  FSplashLogForm.Position := poScreenCenter;
  FSplashLogForm.Color := RGBToColor(10, 16, 28);
  FSplashLogForm.FormStyle := fsStayOnTop;
  FSplashLogForm.OnClose := @OnSplashLogFormClose;

  LogHeader := TLabel.Create(FSplashLogForm);
  LogHeader.Parent := FSplashLogForm;
  LogHeader.Align := alTop;
  LogHeader.Height := 32;
  LogHeader.Caption := '  💻 Goverlay Initialization Logs';
  LogHeader.Font.Name := 'Noto Sans';
  LogHeader.Font.Size := 11;
  LogHeader.Font.Style := [fsBold];
  LogHeader.Font.Color := RGBToColor(0, 255, 200);
  LogHeader.Layout := tlCenter;

  FSplashLogMemo := TMemo.Create(FSplashLogForm);
  FSplashLogMemo.Parent := FSplashLogForm;
  FSplashLogMemo.Align := alClient;
  FSplashLogMemo.ReadOnly := True;
  FSplashLogMemo.ScrollBars := ssVertical;
  FSplashLogMemo.Color := RGBToColor(6, 10, 20);
  FSplashLogMemo.Font.Name := 'Monospace';
  FSplashLogMemo.Font.Size := 9;
  FSplashLogMemo.Font.Color := RGBToColor(210, 220, 235);
  FSplashLogMemo.BorderStyle := bsNone;

  if Assigned(FSplashLogList) then
    FSplashLogMemo.Lines.Assign(FSplashLogList);

  GetGlobalLogs(FSplashLogMemo.Lines);
  FSplashLogMemo.SelStart := Length(FSplashLogMemo.Text);

  FSplashLogForm.Show;
end;

{$I goverlay_splash_data.inc}

procedure Tgoverlayform.ShowBootSplash(const AStatus: string);
const
  SW = 580;
  SH = 330;
var
  BrandingFile: string;
  LogoImg: TPicture;
  MemStream: TMemoryStream;
  PngImg: TPortableNetworkGraphic;
begin
  if Assigned(FSplashForm) then Exit;

  if not Assigned(FSplashLogList) then
    FSplashLogList := TStringList.Create;

  // Create standalone splash window (580x330, no window decorations)
  FSplashForm := TForm.Create(nil);
  FSplashForm.BorderStyle := bsNone;
  FSplashForm.FormStyle   := fsStayOnTop;
  FSplashForm.Color       := RGBToColor(10, 16, 28);
  FSplashForm.Width       := SW;
  FSplashForm.Height      := SH;
  FSplashForm.Position    := poScreenCenter;
  FSplashForm.Caption     := '';
  FSplashForm.OnPaint     := @SplashFormPaint;

  // 1. Header Branding Image: data/goverlay_splash_small.png with subtitle
  FSplashBrandingImage := TImage.Create(FSplashForm);
  FSplashBrandingImage.Parent           := FSplashForm;
  FSplashBrandingImage.Stretch          := True;
  FSplashBrandingImage.Proportional     := True;
  FSplashBrandingImage.Center           := True;
  FSplashBrandingImage.Transparent      := True;
  FSplashBrandingImage.AntialiasingMode := amOn;
  FSplashBrandingImage.SetBounds((SW - 240) div 2, 55, 240, 75);

  BrandingFile := GetAppBaseDir + 'data/goverlay_splash_small.png';
  if not FileExists(BrandingFile) then
    BrandingFile := GetAppBaseDir + 'goverlay_splash_small.png';
  if not FileExists(BrandingFile) then
    BrandingFile := 'data/goverlay_splash_small.png';
  if not FileExists(BrandingFile) then
    BrandingFile := '/usr/share/goverlay/data/goverlay_splash_small.png';
  if not FileExists(BrandingFile) then
    BrandingFile := '/usr/local/share/goverlay/data/goverlay_splash_small.png';
  if not FileExists(BrandingFile) then
    BrandingFile := '/app/share/goverlay/data/goverlay_splash_small.png';
  if not FileExists(BrandingFile) then
    BrandingFile := GetAppBaseDir + 'data/goverlay_splash.png';
  if not FileExists(BrandingFile) then
    BrandingFile := 'data/goverlay_splash.png';
  if not FileExists(BrandingFile) then
    BrandingFile := '/usr/share/goverlay/data/goverlay_splash.png';
  if not FileExists(BrandingFile) then
    BrandingFile := GetAppBaseDir + 'data/goverlay_logo.png';

  if (BrandingFile <> '') and FileExists(BrandingFile) then
  begin
    LogoImg := TPicture.Create;
    try
      LogoImg.LoadFromFile(BrandingFile);
      FSplashBrandingImage.Picture.Assign(LogoImg);
    finally
      LogoImg.Free;
    end;
  end
  else
  begin
    // Embedded fallback: load built-in full splash branding logo
    MemStream := TMemoryStream.Create;
    PngImg := TPortableNetworkGraphic.Create;
    try
      MemStream.WriteBuffer(GOVERLAY_SPLASH_DATA[0], SizeOf(GOVERLAY_SPLASH_DATA));
      MemStream.Position := 0;
      PngImg.LoadFromStream(MemStream);
      FSplashBrandingImage.Picture.Assign(PngImg);
    finally
      PngImg.Free;
      MemStream.Free;
    end;
  end;

  // 2. Progress Bar (Restored original width, leaving room for percentage at end)
  FSplashProgressBar := TProgressBar.Create(FSplashForm);
  FSplashProgressBar.Parent   := FSplashForm;
  FSplashProgressBar.Min      := 0;
  FSplashProgressBar.Max      := 100;
  FSplashProgressBar.Position := 0;
  FSplashProgressBar.SetBounds(32, 195, SW - 128, 20);

  // 3. Percentage label at the end (right side) of the progress bar: "42%"
  FSplashPercentLabel := TLabel.Create(FSplashForm);
  FSplashPercentLabel.Parent      := FSplashForm;
  FSplashPercentLabel.Caption     := '0%';
  FSplashPercentLabel.Font.Name   := 'Noto Sans';
  FSplashPercentLabel.Font.Size   := 10;
  FSplashPercentLabel.Font.Style  := [fsBold];
  FSplashPercentLabel.Font.Color  := RGBToColor(56, 189, 201);
  FSplashPercentLabel.Transparent := True;
  FSplashPercentLabel.Alignment   := taRightJustify;
  FSplashPercentLabel.AutoSize    := False;
  FSplashPercentLabel.SetBounds(SW - 88, 194, 56, 22);

  // 4. Detail Label (Directly below progress bar, left-aligned): "Downloading Optiscaler stable..."
  FSplashDetailLabel := TLabel.Create(FSplashForm);
  FSplashDetailLabel.Parent      := FSplashForm;
  FSplashDetailLabel.Caption     := AStatus;
  FSplashDetailLabel.Font.Name   := 'Noto Sans';
  FSplashDetailLabel.Font.Size   := 9;
  FSplashDetailLabel.Font.Color  := RGBToColor(180, 195, 215);
  FSplashDetailLabel.Transparent := True;
  FSplashDetailLabel.Alignment   := taLeftJustify;
  FSplashDetailLabel.AutoSize    := False;
  FSplashDetailLabel.SetBounds(32, 222, SW - 160, 22);

  // 5. Details Button (Bottom right corner with terminal icon prompt ">_ Details")
  FSplashDetailsButton := TSpeedButton.Create(FSplashForm);
  FSplashDetailsButton.Parent    := FSplashForm;
  FSplashDetailsButton.Caption   := '>_ Details';
  FSplashDetailsButton.Font.Name := 'Noto Sans';
  FSplashDetailsButton.Font.Size := 9;
  FSplashDetailsButton.Font.Style := [fsBold];
  FSplashDetailsButton.Font.Color := RGBToColor(0, 255, 200);
  FSplashDetailsButton.Flat     := True;
  FSplashDetailsButton.SetBounds(SW - 108, SH - 36, 92, 28);
  FSplashDetailsButton.OnClick  := @OnSplashDetailsClick;

  if AStatus <> '' then
    AddSplashLog('[  0%] ' + AStatus);

  FSplashForm.Show;
  Application.ProcessMessages;
end;

procedure Tgoverlayform.UpdateBootSplash(APercent: Integer; const AStatus: string);
begin
  if AStatus <> '' then
    AddSplashLog(Format('[%3d%%] %s', [APercent, AStatus]));

  if not Assigned(FSplashForm) then Exit;

  if Assigned(FSplashProgressBar) then
    FSplashProgressBar.Position := APercent;

  if Assigned(FSplashDetailLabel) then
    FSplashDetailLabel.Caption := AStatus;

  if Assigned(FSplashPercentLabel) then
    FSplashPercentLabel.Caption := IntToStr(APercent) + '%';

  if Assigned(FSplashLogMemo) and Assigned(FSplashLogForm) and FSplashLogForm.Visible then
  begin
    GetGlobalLogs(FSplashLogMemo.Lines);
    FSplashLogMemo.SelStart := Length(FSplashLogMemo.Text);
  end;

  Application.ProcessMessages;
end;

procedure Tgoverlayform.HideBootSplash;
begin
  if Assigned(FSplashLogForm) and (not FSplashLogForm.Visible) then
    FreeAndNil(FSplashLogForm);

  if Assigned(FSplashForm) then
    FreeAndNil(FSplashForm);

  if Assigned(FSplashLogList) then
    FreeAndNil(FSplashLogList);

  FSplashProgressBar := nil;
  FSplashDetailLabel := nil;
  FSplashPercentLabel := nil;
  FSplashBrandingImage := nil;
  FSplashDetailsButton := nil;

  Application.ProcessMessages;
end;

procedure Tgoverlayform.LoadSteamGamesAsync(Data: PtrInt);
begin
  if FGamesLoaded then Exit;
  FGamesLoaded := True;
  LoadSteamGames;
end;

procedure Tgoverlayform.StartupDownloadsAsync(Data: PtrInt);
var
  ThreadNeedsDownload: Boolean;
  DownloadThread: TStartupDownloadThread;
  FailedNotice: string;
  i: Integer;
  RepoDir: string;
begin
  if FStartupDownloadsChecked then Exit;
  FStartupDownloadsChecked := True;

  // DLSS-NR's derived networks, for models extracted before GOverlay made
  // them. Local work, no download: its own thread, whether or not the
  // downloads below run; quick once they are made.
  if GetEnvironmentVariable('GOVERLAY_TEST') <> '1' then
    StartDlssNrDerivedNetworks;

  // The worker evaluates the needs-download gate (missing libraries and
  // network update checks) itself and shows the splash lazily at the
  // first download progress, so the main window stays responsive while
  // checks are in flight (#522). This loop only pumps messages until the
  // worker finishes.
  ThreadNeedsDownload := False;
  DownloadThread := TStartupDownloadThread.Create(Self);
  try
    DownloadThread.Start;
    while not DownloadThread.Finished do
    begin
      Application.ProcessMessages;
      Sleep(16); // ~60 fps paint budget
    end;

    ThreadNeedsDownload := DownloadThread.NeedsDownload;

    // Collect failed downloads before freeing the thread
    FailedNotice := '';
    if DownloadThread.FailedFiles.Count > 0 then
    begin
      if DownloadThread.FailedFiles.Count <= 2 then
      begin
        for i := 0 to DownloadThread.FailedFiles.Count - 1 do
        begin
          if FailedNotice <> '' then
            FailedNotice := FailedNotice + ', ';
          FailedNotice := FailedNotice + DownloadThread.FailedFiles[i];
        end;
        FailedNotice := Format(rsStartupDownloadFailedDetails, [FailedNotice]);
      end
      else
        FailedNotice := Format(rsStartupDownloadFailedSummary, [DownloadThread.FailedFiles.Count]);
    end;
  finally
    DownloadThread.Free;
  end;

  if not ThreadNeedsDownload then
  begin
    // Nothing was missing and no update was available (or every check
    // failed silently): the splash was never shown, go straight to the
    // changelog as before.
    Application.QueueAsyncCall(@ShowChangelogAsync, 0);
    Exit;
  end;

  HideBootSplash;
  Self.Show;
  RefreshOsStatusDots;
  InvalidateDependenciesCache;
  UpdateToolMissingDependencyBanners;

  // Ensure vkBasalt available effects listbox is populated if shaders directory was downloaded
  RepoDir := TConfigManager.GetReshadeFolder;
  if DirectoryExists(RepoDir) and (aveffectsListbox.Items.Count = 0) then
  begin
    ListFilesToListBox(RepoDir, aveffectsListbox, ['.fx', '.glsl']);
    aveffectsListbox.Enabled := True;
    acteffectsListbox.Enabled := True;
    addBitbtn.Enabled := True;
    subBitbtn.Enabled := True;
    reshaderefreshBitbtn.Enabled := True;
    if Assigned(FVkReshadePB) then
      FVkReshadePB.Invalidate;
  end;

  if FailedNotice <> '' then
    ShowToast(ntWarning, FailedNotice, 6000);

  // Check and display changelog popup only after main window is fully visible
  Application.QueueAsyncCall(@ShowChangelogAsync, 0);
end;

procedure Tgoverlayform.FormCreate(Sender: TObject);
var
 // Process: TProcess;
   saida, Output, FileLines, DefaultConfigContent: TStringList;
   i, FoundIndex: Integer;
   ConfigFilePath,ConfigFileBlacklistPath, ConfigDir,ConfigBlacklistDir: string;
   MarketName, GpuLineAddr, GpuLineDesc: string;
   Missing: TStringList;
   OSFile: TextFile;

   SavedTheme: TThemeMode;
   SavedDriver: string;
   TestMode: Boolean;
   NeedsDownload: Boolean;
   TargetIntf: TLazIntfImage;
   ix, iy: Integer;
   dx, dy, distSq: Double;
   fgCol, bgCol: TFPColor;

begin
  FGamesHelper := TGamesTabHelper.Create(Self);
  FGameHubHelper := TGameHubHelper.Create(Self);
  FTweaksHelper := TTweaksMD3Helper.Create(Self);
  FTabAnimator := TTabEntranceAnimator.Create;
  FLastAnimatedTab := goverlayPageControl.ActivePage;
  FBasaltHelper := TVkBasaltTabHelper.Create(Self);
  FMangoHelper := TMangoHudUiHelper.Create(Self);
  FOptiScalerHelper := TOptiScalerTabHelper.Create(Self);
  FLosslessScalingHelper := TLosslessScalingTabHelper.Create(Self);
  FHomeHelper := THomeTabHelper.Create(Self);
  FNavHelper := TSidebarNavHelper.Create(Self);
  FReshadeDownloadedOnFirstShow := False;
  FAutoDownloadingReshade := False;
  FClearedConfig := False;
  FOsDriverLoading := False;
  FMockMangoHudInstalled := -1;
  FMockMangoHudNextInstalled := -1;
  FMockVkBasaltInstalled := -1;
  FMockReShadeInstalled := -1;
  FMockVkSumiInstalled := -1;
  FMockDlssNrModelReady := -1;
  FIntelCpuOverrideForTest := -1;
  FCachedMissingDeps := nil;
  FCachedDepsValid := False;
  FCachedMangoHudNextValid := False;
  FPreviousFilenameIndex := 0;

  // Test mode (GOVERLAY_TEST=1): skip network update checks and background
  // download/install work so automated tests start deterministically.
  TestMode := GetEnvironmentVariable('GOVERLAY_TEST') = '1';

  // Load window and application branding icon
  try
    ConfigFilePath := GetAppBaseDir + 'goverlay.ico';
    if FileExists(ConfigFilePath) then
    begin
      Self.Icon.LoadFromFile(ConfigFilePath);
      Application.Icon.LoadFromFile(ConfigFilePath);
    end;
  except
  end;

  //Program Version
  GVERSION := '2.2';
  GCHANNEL := 'git'; //stable ou git

  // Initialize bgmod directory with embedded scripts
  // This ensures bgmod scripts are always available without downloading
  InitializeBGModDirectory;

  // Initialize the isolated global profile directory after bgmod/ has been
  // populated (either from bundled templates or from the auto-install above).
  InitializeGlobalConfigDirectory;

  // Synchronize wrapper binaries across all existing per-game directories
  SyncAllGameConfigBinaries;

  //Set Window caption
  if GCHANNEL = 'stable' then
  begin
    goverlayform.Caption:= 'Goverlay ' + GVERSION;
  end
  else
  begin
    goverlayform.Caption:= 'Goverlay ' + GVERSION + ' (git testing build)';
  end;

   // Check for Goverlay updates
  if not TestMode then
    CheckGoverlayUpdate(GVERSION, GCHANNEL, gupdateBitBtn);

  // Check and update config version
  CheckAndUpdateConfigVersion;
  LoadWindowGeometry;
  LoadLaunchSplashConfig;
  LoadRuntimeProfileConfig;
  LoadGamepadNavConfig;

  //Set initial TAB
  goverlayPageControl.ActivePage:=gamesTabsheet;

   // Initialize menu selections
  mangohudsel := true;
  goverlayPanel.Visible:=true;
  goverlayPanel.BorderStyle := bsNone;
  goverlayPanel.Color := RGBToColor(22, 26, 40);
  goverlayPanel.ParentColor := False;
  goverlayPanel.OnPaint := @PresetsWrapperPaint;
  goverlayPageControl.Style := tsTabs;
  goverlayPageControl.BorderSpacing.Bottom := 0;
  
  // Apply comprehensive tooltips to all components
  ApplyAllHints(Self);
  
  // Prevent maximizing — layout is fixed-width and doesn't benefit from it
  BorderIcons := BorderIcons - [biMaximize];

  // Apply modern design system
  //ApplyModernTypography(Self);  // Disabled - user preference
  //ApplyModernSpacing(Self);  // Disabled - user preference
  ApplyIconsToButtons(Self);
  BuildNavRail;
  BuildPresetsWrapper;
  BuildSettingsButton;

  // Apply navy background to remaining tabs (vkBasalt, Tweaks)
  // Games & OptiScaler tabs handle background internally via FOsBgPanel
  AddNavyBgToTab(vkbasaltTabSheet);

  // Create ReShade tab sheet (placed first before vkBasalt)
  reshadeTabSheet := TTabSheet.Create(goverlayPageControl);
  reshadeTabSheet.PageControl := goverlayPageControl;
  reshadeTabSheet.Caption     := 'ReShade';
  reshadeTabSheet.TabVisible  := False;
  reshadeTabSheet.PageIndex   := vkbasaltTabSheet.PageIndex;
  reshadeTabSheet.OnResize    := @ReshadeTabSheetResize;

  FReshadeHelper := TReshadeTabHelper.Create(Self);
  TReshadeTabHelper(FReshadeHelper).BuildReShadeTab;

  // Create Color Grading (vkSumi) tab sheet (must exist before BuildVkSumiTab)
  vksumiTabSheet := TTabSheet.Create(goverlayPageControl);
  vksumiTabSheet.PageControl := goverlayPageControl;
  vksumiTabSheet.Caption     := 'Color Grading';
  vksumiTabSheet.TabVisible  := False;
  vksumiTabSheet.PageIndex   := vkbasaltTabSheet.PageIndex + 1;

  // Create Frame Interpolation tab sheet
  losslessScalingTabSheet := TTabSheet.Create(goverlayPageControl);
  losslessScalingTabSheet.PageControl := goverlayPageControl;
  losslessScalingTabSheet.Caption     := 'Frame Interpolation';
  losslessScalingTabSheet.TabVisible  := False;
  losslessScalingTabSheet.PageIndex   := optiscalertabsheet.PageIndex + 1;

  // Create Frame Limiter (vkNemu) tab sheet inside Upscalers
  frameLimiterTabSheet := TTabSheet.Create(goverlayPageControl);
  frameLimiterTabSheet.PageControl := goverlayPageControl;
  frameLimiterTabSheet.Caption     := 'Frame Limiter';
  frameLimiterTabSheet.TabVisible  := False;
  frameLimiterTabSheet.PageIndex   := losslessScalingTabSheet.PageIndex + 1;

  // Tweaks sub-tabs: EnvVars and Launch options
  tweaksTabSheet.Caption := 'EnvVars';
  launchArgsTabSheet := TTabSheet.Create(goverlayPageControl);
  launchArgsTabSheet.PageControl := goverlayPageControl;
  launchArgsTabSheet.Caption     := 'Launch options';
  launchArgsTabSheet.TabVisible  := False;
  launchArgsTabSheet.PageIndex   := tweaksTabSheet.PageIndex + 1;

  BuildVkSumiTab;
  InitTweaksCards;

  customenvEdit.Anchors := [akTop, akLeft];

  InitCustomEnvGroupBox;

  // Mark controls that should preserve their custom colors during theme changes.
  // This replaces the hardcoded name blacklist in themeunit.pas.
  saveBitBtn.Tag := 9999;
  saveBitBtn.Visible := False;

  // Align popupBitBtn (Menu ☰) to the right side of goverlaybarPanel (left of savedStatusLabel)
  if Assigned(popupBitBtn) then
  begin
    popupBitBtn.AnchorSideLeft.Control := nil;
    popupBitBtn.AnchorSideRight.Control := goverlaybarPanel;
    popupBitBtn.AnchorSideRight.Side := asrBottom;
    popupBitBtn.AnchorSideTop.Control := goverlaybarPanel;
    popupBitBtn.AnchorSideTop.Side := asrCenter;
    popupBitBtn.AnchorSideBottom.Control := goverlaybarPanel;
    popupBitBtn.AnchorSideBottom.Side := asrCenter;
    popupBitBtn.Anchors := [akRight, akBottom];
    popupBitBtn.BorderSpacing.Right := 85;
  end;

  if Assigned(openConfigFileMenuItem) then
    openConfigFileMenuItem.Caption := 'Open config folder';
  if Assigned(openLogFileMenuItem) then
    openLogFileMenuItem.Caption := 'Open log folder';

  cloneGlobalDockMenuItem := TMenuItem.Create(popsaveMenu);
  cloneGlobalDockMenuItem.Caption := 'Clone global configs';
  cloneGlobalDockMenuItem.ImageIndex := 24;
  cloneGlobalDockMenuItem.Visible := False;
  cloneGlobalDockMenuItem.OnClick := @CloneGlobalDockMenuItemClick;
  popsaveMenu.Items.Add(cloneGlobalDockMenuItem);

  FTargetExeMenuItem := TMenuItem.Create(popsaveMenu);
  FTargetExeMenuItem.Caption := 'Target executable (auto)';
  FTargetExeMenuItem.Visible := False;
  FTargetExeMenuItem.OnClick := @TargetExeMenuItemClick;
  TargetIntf := TLazIntfImage.Create(16, 16, [riqfRGB, riqfAlpha]);
  try
    TargetIntf.CreateData;
    bgCol.red := 0; bgCol.green := 0; bgCol.blue := 0; bgCol.alpha := 0;
    fgCol.red := $CDCD; fgCol.green := $CDCD; fgCol.blue := $CDCD; fgCol.alpha := $FFFF;
    for iy := 0 to 15 do
      for ix := 0 to 15 do
      begin
        dx := ix - 7.5;
        dy := iy - 7.5;
        distSq := dx * dx + dy * dy;
        if ((distSq >= 19.0) and (distSq <= 30.5)) or
           ((ix in [7, 8]) and (iy in [1, 2, 3, 7, 8, 12, 13, 14])) or
           ((iy in [7, 8]) and (ix in [1, 2, 3, 7, 8, 12, 13, 14])) then
          TargetIntf.Colors[ix, iy] := fgCol
        else
          TargetIntf.Colors[ix, iy] := bgCol;
      end;
    FTargetExeMenuItem.Bitmap.LoadFromIntfImage(TargetIntf);
    FTargetExeMenuItem.Bitmap.Transparent := True;
  finally
    TargetIntf.Free;
  end;
  popsaveMenu.Items.Add(FTargetExeMenuItem);

  FUserThemesFolderMenuItem := TMenuItem.Create(popsaveMenu);
  FUserThemesFolderMenuItem.Caption := rsMhThemesOpenUserFolder;
  if Assigned(openConfigFileMenuItem) then
    FUserThemesFolderMenuItem.ImageIndex := openConfigFileMenuItem.ImageIndex;
  FUserThemesFolderMenuItem.Visible := False;
  FUserThemesFolderMenuItem.OnClick := @UserThemesFolderMenuItemClick;
  popsaveMenu.Items.Add(FUserThemesFolderMenuItem);

  savedStatusLabel := TLabel.Create(Self);
  savedStatusLabel.Parent := goverlaybarPanel;
  savedStatusLabel.AnchorSideLeft.Control := nil;
  savedStatusLabel.AnchorSideRight.Control := goverlaybarPanel;
  savedStatusLabel.AnchorSideRight.Side := asrBottom;
  savedStatusLabel.AnchorSideTop.Control := goverlaybarPanel;
  savedStatusLabel.AnchorSideTop.Side := asrCenter;
  savedStatusLabel.AnchorSideBottom.Control := goverlaybarPanel;
  savedStatusLabel.AnchorSideBottom.Side := asrCenter;
  savedStatusLabel.Anchors := [akRight, akBottom];
  savedStatusLabel.BorderSpacing.Right := 16;
  savedStatusLabel.Caption := '✓ Saved';
  savedStatusLabel.Font.Name := 'Noto Sans';
  savedStatusLabel.Font.Size := 10;
  savedStatusLabel.Font.Style := [fsBold];
  savedStatusLabel.Font.Color := RGBToColor(48, 190, 240);
  savedStatusLabel.Visible := False;

  autoSaveTimer := TTimer.Create(Self);
  autoSaveTimer.Interval := 300;
  autoSaveTimer.Enabled := False;
  autoSaveTimer.OnTimer := @autoSaveTimerTimer;

  savedStatusTimer := TTimer.Create(Self);
  savedStatusTimer.Interval := 2000;
  savedStatusTimer.Enabled := False;
  savedStatusTimer.OnTimer := @savedStatusTimerTimer;
  notificationLabel.Tag := 9999;
  dependenciesLabel.Tag := 9999;
  vkbasaltLabel.Tag := 9999;

  optLabel1.Tag := 9999;
  optLabel2.Tag := 9999;
  fakenvapi1.Tag := 9999;
  fakenvapi2.Tag := 9999;
  fsrLabel1.Tag := 9999;
  xessLabel1.Tag := 9999;
  gupdateBitBtn.Tag := 9999;
  updateBitBtn.Tag := 9999;
  mangohudLabel.Tag := 9999;
  optiscalerLabel.Tag := 9999;
  tweaksLabel.Tag := 9999;
  autodetectnvLabel.Tag := 9999;
  autodetectmesaLabel.Tag := 9999;
  topleftRadioButton.Tag := 9999;
  topcenterRadioButton.Tag := 9999;
  toprightRadioButton.Tag := 9999;
  bottomleftRadioButton.Tag := 9999;
  bottomrightRadioButton.Tag := 9999;
  bottomcenterRadioButton.Tag := 9999;
  middleleftRadioButton.Tag := 9999;
  middlerightRadioButton.Tag := 9999;
  patcherlistLabel.Tag := 9999;
  optipatcherLabel1.Tag := 9999;
  dlssLabel1.Tag := 9999;

  // Create components dynamically for now
  searchEdit := TEdit.Create(Self);
  searchEdit.Parent := Self;
  searchEdit.Top := 72;
  searchEdit.Left := 10;
  searchEdit.Width := 191;
  searchEdit.Height := 22;
  searchEdit.Font.Size := 9;
  searchEdit.TextHint := '🔍 Search... (Ctrl+F)';
  searchEdit.OnChange := @SearchEditChange;
  searchEdit.Visible := False;
  searchEdit.Tag := 9999;
  TQtWidget(searchEdit.Handle).StyleSheet :=
    'QLineEdit {' +
    '  background-color: rgba(255,255,255,25);' +
    '  border: 1px solid rgba(255,255,255,55);' +
    '  border-radius: 6px;' +
    '  color: rgba(255,255,255,210);' +
    '  padding: 1px 5px;' +
    '  selection-background-color: rgba(255,255,255,80);' +
    '}' +
    'QLineEdit:focus {' +
    '  border: 1px solid rgba(255,255,255,100);' +
    '  background-color: rgba(255,255,255,40);' +
    '}';

  statusBar := TStatusBar.Create(Self);
  statusBar.Parent := Self;
  statusBar.Align := alNone;
  statusBar.Top := 97;
  statusBar.Left := 10;
  statusBar.Width := 191;
  statusBar.Height := 14;
  statusBar.SimplePanel := True;
  statusBar.SimpleText := '';
  statusBar.Font.Size := 7;
  statusBar.Visible := False;
  statusBar.Tag := 9999;
  TQtWidget(statusBar.Handle).StyleSheet :=
    'QStatusBar {' +
    '  background: transparent;' +
    '  border: none;' +
    '  color: rgba(255,255,255,140);' +
    '}';

  // Create status timer
  FStatusTimer := TTimer.Create(Self);
  FStatusTimer.Enabled := False;
  FStatusTimer.OnTimer := @StatusTimerTick;

  FBenchmarkTimer := TTimer.Create(Self);
  FBenchmarkTimer.Enabled := False;
  FBenchmarkTimer.Interval := 1000;
  FBenchmarkTimer.OnTimer := @BenchmarkTimerTick;
  FBenchmarkWasRunning := False;

  // Initialize Games tab container (discovery runs on a worker thread after FormShow)
  InitGamesTab;
  FGamesLoaded := False;
  FGameDiscoveryThread := nil;

  // Initialize Visual tab card layout
  InitVisualTab;

  // Initialize Performance tab card layout
  InitPerformanceTab;

  // Initialize Metrics tab card layout
  InitMetricsTab;

  // Initialize OptiScaler tab card layout
  InitOptiScalerTab;

  // Initialize OptiScaler tab

  // Initialize Lossless Scaling tab
  InitLosslessScalingTab;

  // Initialize vkBasalt tab modern UI
  InitVkBasaltTab;
   vkbasaltTabSheet.OnResize := @VkBasaltTabSheetResize;

   // Initialize vkSumi tab
   goverlayPageControl.OnChange := @goverlayPageControlChange;

  // Initialize Extras tab
  InitExtrasTab;

  // Create Benchmarks (PasPlot) tab under MangoHud
  benchmarksTabSheet := TTabSheet.Create(goverlayPageControl);
  benchmarksTabSheet.PageControl := goverlayPageControl;
  benchmarksTabSheet.Caption     := 'PasPlot';
  benchmarksTabSheet.TabVisible  := False;
  benchmarksTabSheet.PageIndex   := extrasTabSheet.PageIndex + 1;
  benchmarksTabSheet.OnResize    := @BenchmarksTabSheetResize;

  FPasPlotPanel := TPasPlotPanel.Create(benchmarksTabSheet, FActiveGameName);
  FPasPlotPanel.Parent := benchmarksTabSheet;
  FPasPlotPanel.Align  := alClient;

  // Initialize Home tab
  InitHomeTab;

  // All pages share one show dispatcher so setup runs once regardless of
  // whether the page was reached from the sidebar or a sub-tab.
  for i := 0 to goverlayPageControl.PageCount - 1 do
    goverlayPageControl.Pages[i].OnShow := @ActiveTabShow;

  // Enable keyboard shortcuts
  Self.KeyPreview := True;
  Self.OnKeyDown  := @FormKeyDown;
  Self.OnResize   := @FormResize;
  
  vkbasaltsel := false;


  // Load and apply saved theme
  SavedTheme := LoadThemePreference;
  ApplyTheme(Self, SavedTheme);

  // Restore nav rail dark colors (theme engine overwrites the dynamic panels)
  RestoreNavRailColors;

  // Apply per-control theme overrides for dynamically created controls
  ApplyCustomEnvTheme;

  if Assigned(FGameProfilePill) then
    FGameProfilePill.RefreshTheme;
  if Assigned(FMangoHudEnginePill) then
    FMangoHudEnginePill.RefreshTheme;
  UpdateGlobalUpdateBannerTheme;
  if Assigned(FMangoHudNextUi) then
    FMangoHudNextUi.ApplyTheme;
  if Assigned(FGameHubHelper) then
    TGameHubHelper(FGameHubHelper).ApplyTheme;
  if Assigned(FGamesHelper) then
    TGamesTabHelper(FGamesHelper).ApplyTheme;
  ApplyFrameLimiterTheme;

  themeMenuItem.Visible := False;

  // Bring settings button to front to ensure it's visible
  settingsSpeedButton.BringToFront;

  // Create the floating action dock (replaces goverlaybarPanel for actions)
  InitFloatingDock;

  // Install application-wide high-resolution wheel routing (Qt6 pixelDelta).
  ScrollRouter.Install;

  // Initialize gamepad navigation subsystem (zero hard dependencies; idle until controller active)
  FGamepadInput := TGamepadInput.Create(GetEnvironmentVariable('GOVERLAY_TEST') <> '1');
  FGamepadNav := TGamepadNavManager.Create(Self);
  FGamepadNav.Enabled := FGamepadNavEnabled;
  FGamepadNav.ApplyTheme(SavedTheme = tmDark);
  if Assigned(FTweaksHelper) then
    TTweaksMD3Helper(FTweaksHelper).RegisterFocusProviders;
  FGamepadPollTimer := TTimer.Create(Self);
  FGamepadPollTimer.Interval := GAMEPAD_POLL_INITIAL_MS;
  FGamepadPollTimer.OnTimer := @GamepadPollTimerTick;
  FGamepadPollTimer.Enabled := FGamepadNavEnabled and (GetEnvironmentVariable('GOVERLAY_TEST') <> '1');

  // Hide the legacy bottom bar — the floating dock replaces it on all tabs
  goverlaybarPanel.Visible := False;

  // Global Enable button and label are hidden — FGMOD is always used
  geSpeedButton.Visible := False;
  geLabel.Visible       := False;

  // Load tweaks tab state from fgmod file
  LoadTweaksFromFGMod;

  Timer.Enabled := False;  // no animated repaint — static glassmorphism
  goverlayPaintBox.OnPaint := @goverlayPaintBoxPaint;
  goverlayPaintBox.OnMouseUp := @goverlayPaintBoxMouseUp;
  goverlayPaintBox.OnMouseMove := @goverlayPaintBoxMouseMove;

  // Define important file paths with proper XDG and Flatpak support
  GOVERLAYFOLDER := IncludeTrailingPathDelimiter(GetGOverlayConfigDir());
  // Use XDG-compliant path with proper Flatpak support (HOST_XDG_CONFIG_HOME)
  // Games don't run in sandbox, so MangoHud needs configs in the real host location
  MANGOHUDFOLDER := IncludeTrailingPathDelimiter(GetMangoHudConfigDir());
  MANGOHUDCFGFILE := GetGameConfigDir('') + 'MangoHud.conf';
  if not DirectoryExists(ExtractFilePath(MANGOHUDCFGFILE)) then
    ForceDirectories(ExtractFilePath(MANGOHUDCFGFILE));
  if not FileExists(MANGOHUDCFGFILE) and FileExists(MANGOHUDFOLDER + 'MangoHud.conf') then
    ExecuteShellCommand('cp ' + QuotedStr(MANGOHUDFOLDER + 'MangoHud.conf') + ' ' + QuotedStr(MANGOHUDCFGFILE));
  BLACKLISTFILE := TConfigManager.GetBlacklistFile;
  USERSESSION := GetEnvironmentVariable('XDG_SESSION_TYPE');
  VKBASALTFOLDER := IncludeTrailingPathDelimiter(GetVkBasaltConfigDir());
  VKBASALTCFGFILE := IncludeTrailingPathDelimiter(GetVkBasaltConfigDir()) + 'vkBasalt.conf';
  RepoDir := TConfigManager.GetReshadeFolder;
  VKSUMIFOLDER := IncludeTrailingPathDelimiter(GetVkSumiConfigDir());
  VKSUMICFGFILE := VKSUMIFOLDER + 'vkSumi.conf';


  //if reshade dir exists just load the files and enable fields
  if DirectoryExists(RepoDir) then
  begin
   //ShowMessage('diretorio existe".');
  ListFilesToListBox(RepoDir, aveffectsListbox, ['.fx', '.glsl']);
  if Assigned(FVkReshadePB) then FVkReshadePB.Invalidate;

  //Enable elements
   aveffectsListbox.Enabled:=true;
   acteffectsListbox.Enabled:=true;
   addBitbtn.Enabled:=true;
   subBitbtn.Enabled:=true;

  //Enable update button
  reshaderefreshBitbtn.Enabled:=true;
  end;


  //Get distro information
  SaveDistroInfo;


  // Dependencies are shown in the settings menu; hide sidebar widgets
  dependencieSpeedButton.Visible := False;
  dependenciesLabel.Visible      := False;

  //Check for dependencies
   Missing := GetCachedMissingDeps;
   if Missing.Count = 0 then
   begin
    dependencieSpeedbutton.ImageIndex := 0 ; //green icon
    dependenciesLabel.Caption := 'Status' ;
    if Assigned(FDepsMenuItem) then
    begin
      FDepsMenuItem.Caption := 'Status';
      FDepsMenuItem.ImageIndex := 0; // green icon
    end;
   end
  else
  begin
    dependencieSpeedbutton.ImageIndex := 1 ;  //red icon
    dependenciesLabel.Caption := ('Missing: ' + LineEnding + Missing.Text);
    if Assigned(FDepsMenuItem) then
    begin
      FDepsMenuItem.Caption := 'Status';
      FDepsMenuItem.ImageIndex := 1; // red icon
    end;
    
    // Disable gamemodeCheckBox if gamemode is missing
    if Missing.IndexOf(DEP_GAMEMODE) >= 0 then
    begin
      gamemodeCheckBox.Enabled := False;
      gamemodeCheckBox.Hint := 'GameMode is not installed - install gamemode package to enable this feature';
      gamemodeCheckBox.ShowHint := True;
    end;
  end;

  // Connect GameMode checkbox click event
  gamemodeCheckBox.OnClick := @gamemodeCheckBoxClick;

  // Connect CPU Power checkbox click event
  cpupowerCheckBox.OnClick := @cpupowerCheckBoxClick;



   // Ensure default configurations are created
   EnsureDefaultConfigFiles(GVERSION, GCHANNEL, vkbtogglekeyCombobox.Text);

  //Load available text fonts
   ListarFontesNoDiretorio(fontComboBox);


  //Detect system GPUs

  // One lspci -D call lists every GPU with its PCI address (domain
  // included). The address is what MangoHud's pci_dev needs: gpu_list
  // indexes follow MangoHud's render-node order, not this lspci order.
    saida := TStringList.Create;

    Process.Executable := FindDefaultExecutablePath('sh');
    Process.Parameters.Add('-c');
    Process.Parameters.Add('lspci -D | grep -i -e "VGA" -e "Display controller" -e "3D controller" -e "video"');
    Process.Options := [poUsePipes];
    Process.Execute;
    Process.WaitOnExit;

    saida.LoadFromStream(Process.output);
    Process.Free;

    GPUDESC := TStringList.Create;  // List variable for GPU descriptions
    GPUPCIADDR := TStringList.Create;  // PCI address per pcidevComboBox entry
    GPUNUMBER := 0;

    for i := 0 to saida.Count - 1 do
    begin
      if Trim(saida[i]) = '' then Continue;
      if not ParseLspciGpuLine(saida[i], GpuLineAddr, GpuLineDesc) then
      begin
        GpuLineAddr := '';
        GpuLineDesc := Trim(saida[i]);
      end;

      MarketName := ExtractGpuMarketName(GpuLineDesc);
      if MarketName = '' then
        MarketName := GpuLineDesc;
      if MarketName = '' then
        MarketName := 'GPU ' + IntToStr(GPUNUMBER);

      pcidevComboBox.Items.Add('GPU ' + IntToStr(GPUNUMBER) + ': ' + MarketName);
      GPUDESC.Add(MarketName);
      GPUPCIADDR.Add(GpuLineAddr);
      Inc(GPUNUMBER);
    end;
    saida.Free;


    // Add "Use both GPUs" option if multiple GPUs are detected. Tag keeps the
    // 1-based position of that entry (0 when it is absent), so the config
    // logic can recognise it without matching on the item text.
    pcidevCombobox.Tag := 0;
    if GPUNUMBER > 1 then
    begin
      pcidevCombobox.Items.Add('Use both GPUs');
      pcidevCombobox.Tag := pcidevCombobox.Items.Count;
      GPUDESC.Add('All GPUs');
      GPUPCIADDR.Add('');
    end;


   //Detect network devices on startup
   GetNetworkInterfaces(networkcombobox);


     //Determine toggle position - MangoHUD
     Process := TProcess.Create(nil);
     saida := TStringList.Create;

     Process.Executable := FindDefaultExecutablePath('sh');
     Process.Parameters.Add('-c');
     Process.Parameters.Add('cat /etc/environment | grep MANGOHUD=1');
     Process.Options := [poUsePipes];
     Process.Execute;
     Process.WaitOnExit;
     saida.LoadFromStream(Process.output);


     if saida.Count > 0 then    // Count will prevent the out of bound error, case the string doesn't exist
     else
     Process.Free;
     saida.Free;
     
     //Select games as initial option
     gamesLabelClick(nil);

     // Initial MANGOHUD STOCK values

     alphavalueLabel.Caption:= FormatFloat('#0.0', transpTrackbar.Position/10);
     fontsizevalueLabel.Caption:=inttostr(fontsizeTrackbar.Position);
     fontcombobox.ItemIndex:=0;
     if afTrackbar.Position = 0 then
       afvalueLabel.Caption:= '0 (Off)'
     else
       afvalueLabel.Caption:= IntToStr(afTrackbar.Position) + 'x';
     mipmapvalueLabel.Caption:= IntToStr(mipmapTrackbar.Position);
     // Set log folder path - use XDG-compliant data directory
     logfolderEdit.text := GetGameLogDir(FActiveGameName);
     if not DirectoryExists(logfolderEdit.text) then
       try ForceDirectories(logfolderEdit.text); except end;
     try OrganizeMangoHudCsvLogs; except end;
     durationvalueLabel.Caption:=FormatFloat('#0', durationTrackbar.Position) +'s';
     delayvalueLabel.Caption:=FormatFloat('#0', delayTrackbar.Position) + 's' ;
     intervalvalueLabel.Caption:=FormatFloat('#0', intervalTrackbar.Position) + 'ms' ;
     COLUMNS:=3;
     columvalueLabel.Caption:='3';
     if Assigned(FMangoHelper) then TMangoHudUiHelper(FMangoHelper).UpdateColumnsIndicator;

     //#################################################    Checkgroups

     // Default GPU selection
     if pcidevCombobox.Items.Count > 0 then
     begin
       if pcidevCombobox.ItemIndex = -1 then
         pcidevCombobox.ItemIndex := 0;
     end
     else
     begin
       pcidevCombobox.ItemIndex := -1;
     end;

    // Load Mangohud config file
    LoadMangoHudConfig;


    //Load vkbasalt configuration
    LoadVkBasaltConfig;
    LoadVkSumiConfig;


    // Load all OptiScaler configs (combines fgmod, fake-nvapi, and OptiScaler.ini settings)
    FLoadingConfig := True;
    try
      LoadOptiScalerConfig;
    finally
      FLoadingConfig := False;
    end;

    //Initiate optiscaler

    FOptiscalerUpdate := TOptiscalerTab.Create;

    FOptiscalerUpdate.FGModPath := GetOptiScalerInstallPath;
    FOptiscalerUpdate.UpdateBtn := updatebitBtn;
    FOptiscalerUpdate.CheckupdBtn := checkupdBitbtn;
    FOptiscalerUpdate.ProgressBar := updateProgressBar;
    FOptiscalerUpdate.StatusLabel := updatestatusLabel;
    FOptiscalerUpdate.OptiLabel := optlabel1;
    FOptiscalerUpdate.OptiLabel2 := optlabel2;
    FOptiscalerUpdate.FakeNvapiLabel := fakenvapi1;
    FOptiscalerUpdate.XessLabel := xessLabel1;
    FOptiscalerUpdate.FsrLabel := fsrlabel1;
    FOptiscalerUpdate.FsrVersionComboBox := fsrversionComboBox;
    FOptiscalerUpdate.OptVersionComboBox := optversionComboBox;
    FOptiscalerUpdate.FakeNvapiLabel2 := fakenvapi2;
    FOptiscalerUpdate.OptiPatcherLabel := optipatcherLabel1;
    FOptiscalerUpdate.NotificationLabel := notificationLabel;
    FOptiscalerUpdate.DlssLabel := dlssLabel1;

    // Connect OnChange event for OptiScaler channel selection
    optversionComboBox.OnChange := @optversionComboBoxChange;

    //Initialize tab
    FOptiscalerUpdate.InitializeTab;

    // Check NVIDIA module and configure controls
    // Show "Auto Detected" indicator under the hardware-detected driver.
    FOsDriverLoading := True;
    try
      if IsNvidiaModuleLoaded then
      begin
        autodetectnvLabel.Visible := True;
        autodetectnvLabel.Font.Color := clOlive;
        autodetectmesaLabel.Visible := False;
      end
      else
      begin
        autodetectmesaLabel.Visible := True;
        autodetectmesaLabel.Font.Color := clOlive;
        autodetectnvLabel.Visible := False;
      end;

      if Assigned(gpudriverComboBox) then
      begin
        gpudriverComboBox.Items.Clear;
        if IsNvidiaModuleLoaded then
        begin
          gpudriverComboBox.Items.Add('Mesa');
          gpudriverComboBox.Items.Add('NVIDIA (Auto)');
        end
        else
        begin
          gpudriverComboBox.Items.Add('Mesa (Auto)');
          gpudriverComboBox.Items.Add('NVIDIA');
        end;
        gpudriverComboBox.Hint := 'GPU driver backend for OptiScaler (DLSS spoofing, Reflex, and LatencyFlex)';
        gpudriverComboBox.ShowHint := True;
      end;

      SavedDriver := LoadOptiScalerDriverPreference;
      if SameText(SavedDriver, 'nvidia') then
      begin
        nvidiaRadioButton.Checked := True;
        if Assigned(gpudriverComboBox) then gpudriverComboBox.ItemIndex := 1;
      end
      else if SameText(SavedDriver, 'mesa') then
      begin
        mesaRadioButton.Checked := True;
        if Assigned(gpudriverComboBox) then gpudriverComboBox.ItemIndex := 0;
      end
      else
      begin
        // First launch (no preference saved yet): run auto-detection
        if IsNvidiaModuleLoaded then
        begin
          nvidiaRadioButton.Checked := True;
          if Assigned(gpudriverComboBox) then gpudriverComboBox.ItemIndex := 1;
        end
        else
        begin
          mesaRadioButton.Checked := True;
          if Assigned(gpudriverComboBox) then gpudriverComboBox.ItemIndex := 0;
        end;
      end;
    finally
      FOsDriverLoading := False;
    end;

    WriteLn(StdErr, '[DEBUG_GPU] nvidiaRadioButton.Enabled = ', nvidiaRadioButton.Enabled, ', Checked = ', nvidiaRadioButton.Checked);
    WriteLn(StdErr, '[DEBUG_GPU] mesaRadioButton.Enabled = ', mesaRadioButton.Enabled, ', Checked = ', mesaRadioButton.Checked);

    //Check for updates on startup
    if (not TestMode) and Assigned(FOptiscalerUpdate) and (optversionComboBox.ItemIndex <> 2) then
      FOptiscalerUpdate.CheckForUpdatesOnClick;

    if (not TestMode) and Assigned(FReshadeHelper) then
      TReshadeTabHelper(FReshadeHelper).CheckForUpdates(False);

    // Populate Home tab and OptiScaler status card after update check
    RefreshHomeOptiStatus;
    RefreshOsStatusDots;

    // Initialize global enable menu item checked state
    globalenableMenuItem.Checked := IsMangoHudGloballyEnabled(FMangoHudEngine = mheNext);
    
    // Initialize globalenableMenuItem visibility based on active tab
    UpdateGlobalEnableMenuItemVisibility;

    // Load saved toggle states for global mode on startup
    LoadGameToggleStates;

    // Wire all checkboxes, radiobuttons, comboboxes, spin edits, etc. to trigger auto-save
    WireAutoSaveEvents;
end; // form create

// ---------------------------------------------------------------------------
// Tweaks grid mapping
// ---------------------------------------------------------------------------
function Tgoverlayform.GetGeneralCheckBox(Index: Integer): TCheckBox;
begin
  case Index of
    0: Result := simdeckCheckBox;        // Simulate Steam Deck
    1: Result := enhdrCheckBox;          // Enable HDR
    2: Result := enwaylandCheckBox;      // Enable Wayland
    3: Result := actprotonlogsCheckBox;  // Active Proton Logs
    4: Result := usesdlCheckBox;         // Use SDL Input
    5: Result := obs_vkcaptureCheckBox;  // OBS Vulkan Capture
  else
    raise Exception.Create('Invalid general checkbox index: ' + IntToStr(Index));
  end;
end;

// Helper function to access graphicsGroupBox checkboxes by index (replaces graphicsCheckGroup)
function Tgoverlayform.GetGraphicsCheckBox(Index: Integer): TCheckBox;
begin
  case Index of
    0: Result := emurtCheckBox;        // Emulate RT (old AMD)
    1: Result := hidenvidiaCheckBox;   // Hide Nvidia GPU
    2: Result := forcenvapiCheckBox;   // Force enable NVAPI
    3: Result := wined3dCheckBox;      // Use old WINED3D
    4: Result := forcezinkCheckBox;    // Force Zink
  else
    raise Exception.Create('Invalid graphics checkbox index: ' + IntToStr(Index));
  end;
end;

// Helper function to access performanceGroupBox checkboxes by index (replaces performanceCheckGroup)
function Tgoverlayform.GetPerformanceCheckBox(Index: Integer): TCheckBox;
begin
  case Index of
    0: Result := gamemodeCheckBox;       // Always use GameMode
    1: Result := gameperfCheckBox;       // Sets CPU governor to performance (game-performance)
    2: Result := wow64CheckBox;          // Use WOW64
    3: Result := largeaddressCheckBox;   // Large Address Aware
    4: Result := stagememCheckBox;       // Staging shared memory
    5: Result := disablentsyncCheckBox;  // Disable NTSYNC
    6: Result := heapdelayCheckBox;      // Heap Delay Free
  else
    raise Exception.Create('Invalid performance checkbox index: ' + IntToStr(Index));
  end;
end;


function Tgoverlayform.OsHexToKeyStr(const HexStr: string): string;
begin
  Result := optiscaler_tab.OsHexToKeyStr(HexStr);
end;

procedure Tgoverlayform.TweaksCheckChange(Sender: TObject);
begin
  // Listbox reflects the saved fgmod file; updated after Save
end;

// ---------------------------------------------------------------------------
// Tweaks grid event handlers
// ---------------------------------------------------------------------------

procedure Tgoverlayform.TweaksGridPrepareCanvas(sender: TObject; aCol, aRow: Integer; aState: TGridDrawState);
var
  Grid: TStringGrid;
  Cat: string;
begin
  Grid := Sender as TStringGrid;

  // Header styling
  if aRow < Grid.FixedRows then
  begin
    Grid.Canvas.Brush.Color := $00303040;
    Grid.Canvas.Font.Color  := $00CCAAAA;
    Grid.Canvas.Font.Style  := [fsBold];
    Exit;
  end;

  // Zebra + checked-row styling
  if Grid.Cells[0, aRow] = '1' then
  begin
    Grid.Canvas.Brush.Color := $00384858;
    Grid.Canvas.Font.Color  := clWhite;
  end
  else if (aRow - Grid.FixedRows) mod 2 = 1 then
  begin
    Grid.Canvas.Brush.Color := $00282838;
    Grid.Canvas.Font.Color  := $00CCCCCC;
  end
  else
  begin
    Grid.Canvas.Brush.Color := $002E1E1A;
    Grid.Canvas.Font.Color  := $00AAAAAA;
  end;

  // Category colour
  if aCol = 1 then
  begin
    // Both sides of these comparisons come from TweakCategoryName, so the
    // colouring follows the header text instead of being pinned to one wording.
    Cat := Grid.Cells[1, aRow];
    if Cat = TweakCategoryName(TWEAK_CAT_GENERAL)  then Grid.Canvas.Font.Color := $00E8E8E8;
    if Cat = TweakCategoryName(TWEAK_CAT_GRAPHICS) then Grid.Canvas.Font.Color := $00F0A860;
    if Cat = TweakCategoryName(TWEAK_CAT_PERF)     then Grid.Canvas.Font.Color := $0040D8F0;
    if Cat = TweakCategoryName(TWEAK_CAT_CUSTOM)   then Grid.Canvas.Font.Color := $00B0B0B0;
  end;

  // Monospace for variable column
  if aCol = 2 then
    Grid.Canvas.Font.Name := 'DejaVu Sans Mono';
end;

procedure Tgoverlayform.TweaksGridDrawCell(Sender: TObject; aCol, aRow: Integer; aRect: TRect; aState: TGridDrawState);
var
  Grid: TStringGrid;
  BoxRect: TRect;
  TxtRect: TRect;
  Txt: string;
const
  BOX_SIZE = 14;
  PAD = 8;
begin
  Grid := Sender as TStringGrid;

  // Checkbox column (0)
  if (aCol = 0) and (aRow >= Grid.FixedRows) then
  begin
    Grid.Canvas.FillRect(aRect);

    BoxRect.Left   := aRect.Left + (Grid.ColWidths[0] - BOX_SIZE) div 2;
    BoxRect.Top    := aRect.Top + (aRect.Height - BOX_SIZE) div 2;
    BoxRect.Right  := BoxRect.Left + BOX_SIZE;
    BoxRect.Bottom := BoxRect.Top + BOX_SIZE;

    Grid.Canvas.Brush.Color := $002E1E1A;
    Grid.Canvas.Pen.Color   := $00AAAAAA;
    Grid.Canvas.Rectangle(BoxRect);

    if Grid.Cells[0, aRow] = '1' then
    begin
      Grid.Canvas.Brush.Color := $00F0BE30; // accent cyan
      Grid.Canvas.Pen.Color   := $00F0BE30;
      InflateRect(BoxRect, -3, -3);
      Grid.Canvas.FillRect(BoxRect);
      // White checkmark
      Grid.Canvas.Font.Name  := 'DejaVu Sans';
      Grid.Canvas.Font.Size  := 8;
      Grid.Canvas.Font.Style := [fsBold];
      Grid.Canvas.Font.Color := clWhite;
      Grid.Canvas.TextOut(BoxRect.Left - 1, BoxRect.Top - 3, '✓');
    end;
    Exit;
  end;

  // Text columns — draw with horizontal padding
  if (aCol > 0) and (aRow >= Grid.FixedRows) then
  begin
    Txt := Grid.Cells[aCol, aRow];
    TxtRect := aRect;
    InflateRect(TxtRect, -PAD, 0);
    Grid.Canvas.FillRect(aRect);
    Grid.Canvas.TextRect(TxtRect, TxtRect.Left, TxtRect.Top + (TxtRect.Height - Grid.Canvas.TextHeight(Txt)) div 2, Txt);
  end;
end;

procedure Tgoverlayform.TweaksGridMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Grid: TStringGrid;
  Col, Row: Integer;
  Chk: TCheckBox;
begin
  Grid := Sender as TStringGrid;
  Grid.MouseToCell(X, Y, Col, Row);
  if (Button <> mbLeft) or (Col <> 0) or (Row < Grid.FixedRows) then Exit;

  // Toggle cell value
  if Grid.Cells[Col, Row] = '1' then
    Grid.Cells[Col, Row] := '0'
  else
    Grid.Cells[Col, Row] := '1';

  // Sync hidden checkbox for predefined rows
  if Row - Grid.FixedRows < TWEAK_ROW_COUNT then
  begin
    Chk := GetTweakRowCheckBox(Self, Row - Grid.FixedRows);
    if Assigned(Chk) then
      Chk.Checked := Grid.Cells[0, Row] = '1';
  end;

  Grid.InvalidateCell(Col, Row);
end;

procedure Tgoverlayform.TweaksGridResize(Sender: TObject);
var
  Grid: TStringGrid;
  UsedW: Integer;
const
  SCROLLBAR_PAD = 4;
begin
  Grid := Sender as TStringGrid;
  UsedW := Grid.ColWidths[0] + Grid.ColWidths[1] + Grid.ColWidths[2] + SCROLLBAR_PAD;
  if Grid.ClientWidth > UsedW then
    Grid.ColWidths[3] := Grid.ClientWidth - UsedW
  else
    Grid.ColWidths[3] := 120; // minimum fallback
end;

procedure Tgoverlayform.SyncTweaksGridFromCheckBoxes;
var
  i: Integer;
  Chk: TCheckBox;
begin
  if Assigned(FTweaksGrid) then
  begin
    for i := 0 to TWEAK_ROW_COUNT - 1 do
    begin
      Chk := GetTweakRowCheckBox(Self, i);
      if Assigned(Chk) then
      begin
        if Chk.Checked then
          FTweaksGrid.Cells[0, i + 1] := '1'
        else
          FTweaksGrid.Cells[0, i + 1] := '0';
        FTweaksGrid.Cells[1, i + 1] := TweakCategoryName(TWEAK_ROWS[i].Category);
        FTweaksGrid.Cells[2, i + 1] := TWEAK_ROWS[i].VarName;
        FTweaksGrid.Cells[3, i + 1] := TWEAK_ROWS[i].Description;
      end;
    end;
  end;
  // Also refresh MD3 view if active
  if Assigned(FTweaksPaintBox) then
    FTweaksPaintBox.Invalidate;
end;

// ============================================================================
// TWEAKS TAB — MD3-style custom painted list
// ============================================================================

function Tgoverlayform.TweaksMD3ItemHeight: Integer;
begin
  Result := 44;
end;

function Tgoverlayform.TweaksMD3HeaderHeight: Integer;
begin
  Result := 36;
end;

procedure Tgoverlayform.InitTweaksMD3;
begin
  TTweaksMD3Helper(FTweaksHelper).InitTweaksMD3;
end;

procedure Tgoverlayform.TweaksMD3Paint(Sender: TObject);
begin
  TTweaksMD3Helper(FTweaksHelper).Paint(Sender);
end;
procedure Tgoverlayform.TweaksMD3MouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  TTweaksMD3Helper(FTweaksHelper).MouseMove(Sender, Shift, X, Y);
end;
procedure Tgoverlayform.TweaksMD3MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  TTweaksMD3Helper(FTweaksHelper).MouseDown(Sender, Button, Shift, X, Y);
end;
procedure Tgoverlayform.TweaksMD3MouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
begin
  TTweaksMD3Helper(FTweaksHelper).MouseWheel(Sender, Shift, WheelDelta, MousePos, Handled);
end;
procedure Tgoverlayform.TweaksMD3ScrollChange(Sender: TObject);
begin
  TTweaksMD3Helper(FTweaksHelper).ScrollChange(Sender);
end;

procedure Tgoverlayform.TweaksMD3FABClick(Sender: TObject);
begin
  TTweaksMD3Helper(FTweaksHelper).FABClick(Sender);
end;

procedure Tgoverlayform.TweaksMD3MouseLeave(Sender: TObject);
begin
  if Assigned(FTweaksHelper) then
    TTweaksMD3Helper(FTweaksHelper).MouseLeave(Sender);
end;

procedure Tgoverlayform.ArgsMD3Paint(Sender: TObject);
begin
  if Assigned(FTweaksHelper) then
    TTweaksMD3Helper(FTweaksHelper).Paint(Sender);
end;

procedure Tgoverlayform.ArgsMD3MouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if Assigned(FTweaksHelper) then
    TTweaksMD3Helper(FTweaksHelper).MouseMove(Sender, Shift, X, Y);
end;

procedure Tgoverlayform.ArgsMD3MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Assigned(FTweaksHelper) then
    TTweaksMD3Helper(FTweaksHelper).MouseDown(Sender, Button, Shift, X, Y);
end;

procedure Tgoverlayform.ArgsMD3MouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
begin
  if Assigned(FTweaksHelper) then
    TTweaksMD3Helper(FTweaksHelper).MouseWheel(Sender, Shift, WheelDelta, MousePos, Handled);
end;

procedure Tgoverlayform.ArgsMD3ScrollChange(Sender: TObject);
begin
  if Assigned(FTweaksHelper) then
    TTweaksMD3Helper(FTweaksHelper).ScrollChange(Sender);
end;

procedure Tgoverlayform.ArgsMD3MouseLeave(Sender: TObject);
begin
  if Assigned(FTweaksHelper) then
    TTweaksMD3Helper(FTweaksHelper).MouseLeave(Sender);
end;

procedure Tgoverlayform.TweaksMD3CopiedTimer(Sender: TObject);
begin
  if Assigned(FTweaksHelper) then
    TTweaksMD3Helper(FTweaksHelper).ClearCopiedFeedback;
end;
procedure Tgoverlayform.ApplyImageAntialiasing;
  procedure ScanImages(AParent: TWinControl);
  var
    i: Integer;
    C: TControl;
  begin
    for i := 0 to AParent.ControlCount - 1 do
    begin
      C := AParent.Controls[i];
      if C is TImage then
      begin
        TImage(C).AntialiasingMode := amOn;
        TImage(C).Invalidate;
      end
      else if C is TWinControl then
        ScanImages(TWinControl(C));
    end;
  end;
begin
  ScanImages(Self);
end;

procedure Tgoverlayform.RestoreIfMaximized;
begin
  if WindowState = wsMaximized then
  begin
    WindowState := wsNormal;
    Application.ProcessMessages;
  end;
end;

procedure Tgoverlayform.StartCube;
begin
  if not FCubeAutoLaunch then Exit;
  StopCube; // Prevent duplicates
  RestoreIfMaximized;

  // NATIVE MODE
  if IsPasCubeAvailable then
     ExecuteGUICommandAsync(GetMangoHudLaunchEnv + GetVkBasaltLaunchEnv + GetVkPostLaunchEnv + GetVkSumiLaunchEnv + GetLosslessScalingLaunchEnv + GetTweaksLaunchEnv + GetGOverlayPackageEnv + GetPasCubeCommand + ' --version "' + GVERSION + '"' + GetPasCubeNicknameParam + ' &')
  else if IsCommandAvailable('vkcube') then
  begin
    SendNotification('Goverlay', 'PasCube was not located, using vkcube instead', GetIconFile);
    if USERSESSION = 'wayland' then
      ExecuteGUICommandAsync(GetMangoHudLaunchEnv + GetVkBasaltLaunchEnv + GetVkPostLaunchEnv + GetVkSumiLaunchEnv + GetLosslessScalingLaunchEnv + GetTweaksLaunchEnv + 'vkcube --wsi wayland &')
    else
      ExecuteGUICommandAsync(GetMangoHudLaunchEnv + GetVkBasaltLaunchEnv + GetVkPostLaunchEnv + GetVkSumiLaunchEnv + GetLosslessScalingLaunchEnv + GetTweaksLaunchEnv + 'vkcube &');
  end
  else
     SendNotification('Goverlay', 'PasCube and VkCube were not located.', GetIconFile);
end;

procedure Tgoverlayform.StopCube;
var
  Proc: TProcess;
begin
  // Kill cube processes without the 200ms GUI-wait sleep used by ExecuteGUICommand
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindDefaultExecutablePath('sh');
    Proc.Parameters.Add('-c');
    Proc.Parameters.Add('killall pascube vkcube vkcube-wayland 2>/dev/null; true');
    Proc.Options := [poNoConsole];
    Proc.Execute;
  finally
    Proc.Free;
  end;
end;


procedure Tgoverlayform.FormShow(Sender: TObject);
var
  TabSS: WideString;
  GlobalSS: WideString;
  TabWidget: QWidgetH;
  TabBar: QTabBarH;
  PanelWidget: QWidgetH;
  TestMode, NeedsDownload: Boolean;
  OrigParent, OrigLabelParent: TWinControl;
begin
  TestMode := GetEnvironmentVariable('GOVERLAY_TEST') = '1';

  // Enable smooth rendering for all TImage controls
  ApplyImageAntialiasing;

  // Remove goverlayPanel QFrame border (Qt6 ignores LCL BorderStyle := bsNone at runtime)
  PanelWidget := TQtWidget(goverlayPanel.Handle).Widget;
  QFrame_setFrameStyle(QFrameH(PanelWidget), 0);  // QFrame::NoFrame = 0

  // Style tab bar to match navy UI
  TabWidget := TQtWidget(goverlayPageControl.Handle).Widget;
  TabSS := WideString(GetTabBarStyleSheet(True));
  QWidget_setStyleSheet(TabWidget, @TabSS);

  // Apply global slate-navy Input stylesheet (QComboBox, QLineEdit, QSpinBox, QPushButton, QSlider) that overrides KDE/Breeze theme
  // This affects ALL input widgets across the entire application with custom sleek chevron arrows.
  GlobalSS := WideString(GetComboBoxStyleSheet(True)) + ' ' +
    WideString(GetSpinBoxStyleSheet(True)) + ' ' +
    GetModernScrollBarStylesheet + ' ' +
    'QLineEdit { background-color: rgb(38,46,72); color: rgb(255,255,255); ' +
    'border: 1px solid rgb(55,70,108); border-radius: 4px; padding: 2px 6px; } ' +
    'QLineEdit:hover { border: 1px solid rgb(80,110,170); } ' +
    'QLineEdit:focus { border: 1px solid rgb(48,190,240); } ' +
    'QLineEdit:disabled { background-color: rgb(28,34,54); color: rgb(100,110,130); } ' +
    'QPushButton, QToolButton { background-color: rgb(38,46,72); color: rgb(255,255,255); ' +
    'border: 1px solid rgb(55,70,108); border-radius: 4px; padding: 3px 8px; } ' +
    'QPushButton:hover, QToolButton:hover { background-color: rgb(50,62,96); border: 1px solid rgb(80,110,170); } ' +
    'QPushButton:pressed, QToolButton:pressed { background-color: rgb(28,34,54); } ' +
    'QPushButton:disabled, QToolButton:disabled { background-color: rgb(28,34,54); color: rgb(100,110,130); border: 1px solid rgb(40,48,70); } ' +
    'QSlider::groove:horizontal { height: 6px; background: rgb(38,46,72); border-radius: 3px; } ' +
    'QSlider::sub-page:horizontal { background: rgb(48,190,240); border-radius: 3px; } ' +
    'QSlider::handle:horizontal { background: rgb(220,225,240); border: 1px solid rgb(48,190,240); width: 14px; margin-top: -4px; margin-bottom: -4px; border-radius: 7px; } ' +
    'QSlider::handle:horizontal:hover { background: rgb(255,255,255); } ' +
    'QSlider::groove:vertical { width: 6px; background: rgb(38,46,72); border-radius: 3px; } ' +
    'QSlider::add-page:vertical { background: rgb(48,190,240); border-radius: 3px; } ' +
    'QSlider::handle:vertical { background: rgb(220,225,240); border: 1px solid rgb(48,190,240); height: 14px; margin-left: -4px; margin-right: -4px; border-radius: 7px; } ' +
    'QSlider::handle:vertical:hover { background: rgb(255,255,255); }';
  // Apply slate-navy Input stylesheet (QComboBox, QLineEdit, QSpinBox, QPushButton, QSlider) to the main form
  // Scoped to Tgoverlayform so native system dialogs (e.g. QFileDialog / TSelectDirectoryDialog) preserve clean system colors.
  QWidget_setStyleSheet(TQtWidget(Handle).Widget, @GlobalSS);

  // Instantly apply theme to all tab cards and controls on application startup
  ApplyCustomEnvTheme;

  // Make tabs stretch to fill the full tab bar width (eliminates gray strip to the right)
  TabBar := QTabWidget_tabBar(QTabWidgetH(TabWidget));
  QTabBar_setExpanding(TabBar, True);

  // Initialize Intel CPU power monitoring fix button state
  InitializeIntelPowerFixButton;

  // Ensure all UI controls fire auto-save
  WireAutoSaveEvents;

  // Open Library as the default initial tab on launch.
  gamesLabelClick(nil);

  // Show first-run onboarding wizard on fresh installations
  if (not TestMode) and (not TConfigManager.IsFirstRunWizardCompleted) then
    ShowFirstRunSetupDialog(Self, True);

  // Prompt AppImage users to integrate with desktop and Steam Gaming Mode
  if (not TestMode) and ShouldShowIntegrationPrompt then
    Application.QueueAsyncCall(@CheckAppImageIntegrationAsync, 0);

  // Discover game library on a background worker thread after the first frame
  // is painted so startup never blocks the UI thread (#525). Card widgets are
  // built lazily in small chunks when discovery completes.
  if (not TestMode) and (not FGamesLoaded) and (not Assigned(FGameDiscoveryThread)) and Assigned(FGamesHelper) then
    TGamesTabHelper(FGamesHelper).StartBackgroundDiscovery;

  CleanupUnsolicitedDesktopFiles;
  UpdateTabModulePlaceholders;

  // Auto-install OptiScaler & DLSS Enabler if missing — deferred via QueueAsyncCall so
  // the window is fully painted before the splash appears.
  // When startup downloads finish (or if none needed), ShowChangelogAsync is queued so "What's New"
  // only appears once the main window is visible.
  if (not TestMode) and IsBGModInitialized then
    Application.QueueAsyncCall(@StartupDownloadsAsync, 0)
  else
    Application.QueueAsyncCall(@ShowChangelogAsync, 0);

  UpdateToolMissingDependencyBanners;
  if Assigned(FFADock) and FFADock.Visible then
    FFADock.BringToFront;
end;

procedure Tgoverlayform.frametimetypeBitBtnClick(Sender: TObject);
begin
     //Change icon and hint on click
  case frametimetypeBitBtn.ImageIndex of
    8: begin
      frametimetypeBitBtn.ImageIndex:=7;
      frametimetypeBitBtn.Hint:='Use histogram for frametime information';
    end;
    7: begin
      frametimetypeBitBtn.ImageIndex:=8;
      frametimetypeBitBtn.Hint:='Use regular curve for frametime information';
    end;
 end;

  if Assigned(FMangoHelper) then
    TMangoHudUiHelper(FMangoHelper).RefreshFormatPills;
  GenericControlChange(Sender);
end;

function Tgoverlayform.GetCachedMissingDeps: TStringList;
begin
  if (not FCachedDepsValid) or (FCachedMissingDeps = nil) then
  begin
    if Assigned(FCachedMissingDeps) then
      FreeAndNil(FCachedMissingDeps);
    CheckDependencies(FCachedMissingDeps);
    FCachedDepsValid := True;
  end;
  Result := FCachedMissingDeps;
end;

procedure Tgoverlayform.InvalidateDependenciesCache;
begin
  FCachedDepsValid := False;
  FCachedMangoHudNextValid := False;
end;

function Tgoverlayform.IsMangoHudInstalled: Boolean;
var
  Missing: TStringList;
begin
  if FMockMangoHudInstalled = 0 then Exit(False);
  if FMockMangoHudInstalled = 1 then Exit(True);
  Missing := GetCachedMissingDeps;
  Result := (Missing.IndexOf(DEP_MANGOHUD) < 0) and
            (Missing.IndexOf(DEP_MANGOHUD_RUNTIME) < 0);
end;

function Tgoverlayform.IsMangoHudNextInstalled: Boolean;
begin
  if FMockMangoHudNextInstalled = 0 then Exit(False);
  if FMockMangoHudNextInstalled = 1 then Exit(True);
  if not FCachedMangoHudNextValid then
  begin
    FCachedMangoHudNextAvailable := IsMangoHudNextAvailable;
    FCachedMangoHudNextValid := True;
  end;
  Result := FCachedMangoHudNextAvailable;
end;

function Tgoverlayform.IsVkBasaltInstalled: Boolean;
var
  Missing: TStringList;
begin
  if FMockVkBasaltInstalled = 0 then Exit(False);
  if FMockVkBasaltInstalled = 1 then Exit(True);
  if optiscaler_update.IsVkBasaltInstalled then Exit(True);
  Missing := GetCachedMissingDeps;
  Result := (Missing.IndexOf(DEP_VKBASALT) < 0) and
            (Missing.IndexOf(DEP_VKBASALT_RUNTIME) < 0);
end;

function Tgoverlayform.IsReShadeInstalled: Boolean;
begin
  if FMockReShadeInstalled = 0 then Exit(False);
  if FMockReShadeInstalled = 1 then Exit(True);
  Result := optiscaler_update.IsReShadeInstalled;
end;

function Tgoverlayform.IsVkSumiInstalled: Boolean;
var
  Missing: TStringList;
begin
  if FMockVkSumiInstalled = 0 then Exit(False);
  if FMockVkSumiInstalled = 1 then Exit(True);
  if optiscaler_update.IsVkSumiInstalled then Exit(True);
  Missing := GetCachedMissingDeps;
  Result := (Missing.IndexOf(DEP_VKSUMI) < 0) and
            (Missing.IndexOf(DEP_VKSUMI_RUNTIME) < 0);
end;

function Tgoverlayform.IsGamemodeInstalled: Boolean;
var
  Missing: TStringList;
begin
  Missing := GetCachedMissingDeps;
  Result := (Missing.IndexOf(DEP_GAMEMODE) < 0);
end;

function Tgoverlayform.CreateDependencyWarningBanner(
  AParent: TWinControl;
  const AToolName, AFlatpakCmd, ANativePkg: string;
  AOnRecheck, AOnStatus: TNotifyEvent
): TPanel;
var
  Banner: TPanel;
  AccentBar: TShape;
  IconLbl, TitleLbl, DescLbl: TLabel;
  ManageBtn: TBitBtn;
  BgClr, BorderClr, TextClr, SubTextClr: TColor;
begin
  if CurrentTheme = tmLight then
  begin
    BgClr      := $00DDF4FF; // warm amber/yellow tint in BGR (R=255, G=244, B=221)
    BorderClr  := $0000A5FF; // amber accent (R=255, G=165, B=0)
    TextClr    := clBlack;
    SubTextClr := $00444444;
  end
  else
  begin
    BgClr      := $001A2433; // dark navy/amber tint in BGR (R=51, G=36, B=26)
    BorderClr  := $0000A5FF; // amber accent
    TextClr    := clWhite;
    SubTextClr := $00CCCCCC;
  end;

  Banner := TPanel.Create(Self);
  Banner.Parent := AParent;
  Banner.Tag := 9995;
  Banner.BevelOuter := bvNone;
  Banner.Color := BgClr;
  Banner.Caption := '';
  Banner.Height := 72;

  // Left amber accent bar
  AccentBar := TShape.Create(Self);
  AccentBar.Parent := Banner;
  AccentBar.Tag := 9995;
  AccentBar.Shape := stRectangle;
  AccentBar.Brush.Color := BorderClr;
  AccentBar.Pen.Style := psClear;
  AccentBar.SetBounds(0, 0, 4, Banner.Height);
  AccentBar.Anchors := [akLeft, akTop, akBottom];

  // Warning icon
  IconLbl := TLabel.Create(Self);
  IconLbl.Parent := Banner;
  IconLbl.Tag := 9995;
  IconLbl.Caption := '⚠️';
  IconLbl.Font.Size := 16;
  IconLbl.Transparent := True;
  IconLbl.SetBounds(14, 22, 24, 24);

  // Title label
  TitleLbl := TLabel.Create(Self);
  TitleLbl.Parent := Banner;
  TitleLbl.Tag := 9995;
  TitleLbl.Caption := AToolName + ' is not installed';
  TitleLbl.Font.Bold := True;
  TitleLbl.Font.Size := 10;
  TitleLbl.Font.Color := TextClr;
  TitleLbl.Transparent := True;
  TitleLbl.SetBounds(46, 14, 380, 20);

  // Description / instruction label
  DescLbl := TLabel.Create(Self);
  DescLbl.Parent := Banner;
  DescLbl.Tag := 9995;
  if (ANativePkg = 'reshade') or (ANativePkg = '') then
    DescLbl.Caption := AToolName + ' runtime is not installed or enabled.'
  else
    DescLbl.Caption := 'System package not found. Please install ''' + ANativePkg + ''' using your package manager.';
  DescLbl.Font.Size := 9;
  DescLbl.Font.Color := SubTextClr;
  DescLbl.Transparent := True;
  DescLbl.SetBounds(46, 38, 480, 20);

  // Action button: Manage modules / Select DLL (far right)
  ManageBtn := TBitBtn.Create(Self);
  ManageBtn.Parent := Banner;
  ManageBtn.Tag := 9995;
  ManageBtn.Cursor := crHandPoint;
  if Assigned(AOnStatus) and (TMethod(AOnStatus).Code <> TMethod(@ViewStatusClick).Code) then
  begin
    ManageBtn.Caption := 'Select DLL...';
    ManageBtn.OnClick := AOnStatus;
    ManageBtn.Width := 104;
  end
  else
  begin
    ManageBtn.Caption := 'Manage modules';
    ManageBtn.OnClick := @ManageModulesClick;
    ManageBtn.Width := 136;
  end;
  ManageBtn.Height := 28;
  ManageBtn.Top := 22;
  ManageBtn.AnchorSideRight.Control := Banner;
  ManageBtn.AnchorSideRight.Side := asrRight;
  ManageBtn.BorderSpacing.Right := 12;
  ManageBtn.Anchors := [akTop, akRight];

  Result := Banner;
end;

procedure Tgoverlayform.ManageModulesClick(Sender: TObject);
begin
  ModulesMenuItemClick(Sender);
end;

procedure Tgoverlayform.RecheckDependenciesClick(Sender: TObject);
begin
  InvalidateDependenciesCache;
  UpdateToolMissingDependencyBanners;
  UpdateMangoHudEnginePillUI;
  if IsMangoHudInstalled and IsVkBasaltInstalled then
    SendNotification('GOverlay', 'All required dependencies detected.', GetIconFile);
end;

procedure Tgoverlayform.ViewStatusClick(Sender: TObject);
begin
  ShowHomeTab(Sender);
end;

procedure Tgoverlayform.UpdateToolMissingDependencyBanners;
var
  MangoInstalled, VkInstalled, SumiInstalled, GamemodeInstalled: Boolean;
  IsMangoActivePage: Boolean;
  CurToolIdx, j: Integer;
  BannerTitle, BannerDesc: string;
  Lbl: TLabel;
begin
  MangoInstalled := IsMangoHudInstalled;
  VkInstalled := IsVkBasaltInstalled;
  SumiInstalled := IsVkSumiInstalled;
  GamemodeInstalled := IsGamemodeInstalled;
  CurToolIdx := ActiveToolIndex;

  IsMangoActivePage := (CurToolIdx = 0);

  // 1. MangoHud Banner (engine-aware: Classic vs Next)
  if FMangoHudEngine = mheNext then
  begin
    if Assigned(FMangoHudMissingBanner) then
      FMangoHudMissingBanner.Visible := False;
    if not IsMangoHudNextInstalled then
    begin
      if not Assigned(FMangoHudNextMissingBanner) then
        FMangoHudNextMissingBanner := CreateDependencyWarningBanner(
          nextPresetTabSheet,
          'MangoHud Next',
          'flatpak install org.freedesktop.Platform.VulkanLayer.MangoHud',
          'mangohud-next',
          @RecheckDependenciesClick,
          @ViewStatusClick
        );
      if IsMangoActivePage and Assigned(goverlayPageControl.ActivePage) then
      begin
        FMangoHudNextMissingBanner.Parent := goverlayPageControl.ActivePage;
        FMangoHudNextMissingBanner.SetBounds(16, 12, Max(200, goverlayPageControl.ActivePage.ClientWidth - 32), 72);
        FMangoHudNextMissingBanner.Visible := True;
        FMangoHudNextMissingBanner.BringToFront;
        SetControlTreeEnabled(goverlayPageControl.ActivePage, False);
        SetSaveBtnEnabled(False);
      end;
    end
    else
    begin
      if Assigned(FMangoHudNextMissingBanner) then
        FMangoHudNextMissingBanner.Visible := False;
      if IsMangoActivePage and Assigned(goverlayPageControl.ActivePage) then
      begin
        SetControlTreeEnabled(goverlayPageControl.ActivePage, True);
        SetSaveBtnEnabled(True);
      end;
    end;
  end
  else
  begin
    if Assigned(FMangoHudNextMissingBanner) then
      FMangoHudNextMissingBanner.Visible := False;
    if not MangoInstalled then
    begin
      if not Assigned(FMangoHudMissingBanner) then
        FMangoHudMissingBanner := CreateDependencyWarningBanner(
          presetTabSheet,
          'MangoHud',
          'flatpak install org.freedesktop.Platform.VulkanLayer.MangoHud',
          'mangohud',
          @RecheckDependenciesClick,
          @ViewStatusClick
        );

      if IsMangoActivePage and Assigned(goverlayPageControl.ActivePage) then
      begin
        FMangoHudMissingBanner.Parent := goverlayPageControl.ActivePage;
        FMangoHudMissingBanner.SetBounds(16, 12, Max(200, goverlayPageControl.ActivePage.ClientWidth - 32), 72);
        FMangoHudMissingBanner.Visible := True;
        FMangoHudMissingBanner.BringToFront;
        SetControlTreeEnabled(goverlayPageControl.ActivePage, False);
        SetSaveBtnEnabled(False);
      end;
    end
    else
    begin
      if Assigned(FMangoHudMissingBanner) then
        FMangoHudMissingBanner.Visible := False;
      if IsMangoActivePage and Assigned(goverlayPageControl.ActivePage) then
      begin
        SetControlTreeEnabled(goverlayPageControl.ActivePage, True);
        SetSaveBtnEnabled(True);
      end;
    end;
  end;

  if (goverlayPageControl.ActivePage = presetTabSheet) and (presetTabSheet.ClientWidth > 0) then
    ReflowPresetTab(presetTabSheet.ClientWidth);
  if IsActivePageMangoHudNext and Assigned(FMangoHudNextUi) and (goverlayPageControl.ActivePage.ClientWidth > 0) then
    FMangoHudNextUi.Reflow(goverlayPanel.ClientWidth, goverlayPanel.ClientHeight);

  // 2. vkBasalt Banner
  if Assigned(FReshadeHelper) then
    TReshadeTabHelper(FReshadeHelper).UpdateVkBasaltBanner(VkInstalled);

  // 3. vkSumi Banner
  if (not TConfigManager.IsModuleEnabled(MODULE_VKSUMI)) or (not SumiInstalled) then
  begin
    if not Assigned(FVkSumiMissingBanner) then
      FVkSumiMissingBanner := CreateDependencyWarningBanner(
        FVsBgPanel,
        'vkSumi',
        'flatpak install org.freedesktop.Platform.VulkanLayer.vkSumi',
        'vksumi',
        @RecheckDependenciesClick,
        @ViewStatusClick
      );

    if (goverlayPageControl.ActivePage = vksumiTabSheet) then
    begin
      if Assigned(FVsBgPanel) then
        FVkSumiMissingBanner.Parent := FVsBgPanel;
      FVkSumiMissingBanner.Visible := True;
      FVkSumiMissingBanner.BringToFront;
      if Assigned(FVsCards[1]) then SetControlTreeEnabled(FVsCards[1], False);
      if Assigned(FVsCards[2]) then SetControlTreeEnabled(FVsCards[2], False);
      if Assigned(FVsCards[0]) then SetControlTreeEnabled(FVsCards[0], False);
      SetSaveBtnEnabled(False);
    end;
  end
  else
  begin
    if Assigned(FVkSumiMissingBanner) then
      FVkSumiMissingBanner.Visible := False;
    if (goverlayPageControl.ActivePage = vksumiTabSheet) then
    begin
      if Assigned(FVsCards[1]) then SetControlTreeEnabled(FVsCards[1], True);
      if Assigned(FVsCards[2]) then SetControlTreeEnabled(FVsCards[2], True);
      if Assigned(FVsCards[0]) then SetControlTreeEnabled(FVsCards[0], True);
      SetSaveBtnEnabled(True);
    end;
  end;

  if (goverlayPageControl.ActivePage = vksumiTabSheet) and (vksumiTabSheet.ClientWidth > 0) then
    ReflowVkSumiTab(vksumiTabSheet.ClientWidth);

  // 4. OptiScaler / Upscaling Banner
  if Assigned(FOptiScalerHelper) then
    TOptiScalerTabHelper(FOptiScalerHelper).UpdateUpscalerMissingBanner;

  // 5. Frame Interpolation Banner
  if Assigned(FLosslessScalingHelper) then
    TLosslessScalingTabHelper(FLosslessScalingHelper).UpdateLosslessMissingBanner;

  // 6. Tweaks Banner: hidden by default, shown on-demand when hovering over items missing dependencies
  HideTweaksMissingBanner;

  if ((goverlayPageControl.ActivePage = tweaksTabSheet) or (goverlayPageControl.ActivePage = launchArgsTabSheet)) and Assigned(FTweaksPaintBox) then
    FTweaksPaintBox.Invalidate;
  if (goverlayPageControl.ActivePage = launchArgsTabSheet) and Assigned(FArgsPaintBox) then
    FArgsPaintBox.Invalidate;
end;

procedure Tgoverlayform.EnsureTweaksMissingBanner;
begin
  if not Assigned(FTweaksMissingBanner) then
  begin
    FTweaksMissingBanner := CreateDependencyWarningBanner(
      tweaksTabSheet,
      'GameMode',
      '',
      'gamemode',
      @RecheckDependenciesClick,
      @ViewStatusClick
    );
    FTweaksMissingBanner.Align := alNone;
    FTweaksMissingBanner.SetBounds(8, 8, Max(200, tweaksTabSheet.ClientWidth - 16), 68);
    FTweaksMissingBanner.Visible := False;
  end;
end;

procedure Tgoverlayform.ShowTweaksMissingBanner(const ATitle, ADesc: string; APinned: Boolean = False);
var
  j: Integer;
  Lbl: TLabel;
begin
  EnsureTweaksMissingBanner;
  if APinned then
    FTweaksBannerPinned := True;
  FTweaksMissingBanner.Parent := tweaksTabSheet;
  FTweaksMissingBanner.SetBounds(8, 8, Max(200, tweaksTabSheet.ClientWidth - 16), 68);
  for j := 0 to FTweaksMissingBanner.ControlCount - 1 do
    if FTweaksMissingBanner.Controls[j] is TLabel then
    begin
      Lbl := TLabel(FTweaksMissingBanner.Controls[j]);
      if Lbl.Font.Bold then
        Lbl.Caption := ATitle
      else if Lbl.Caption <> '⚠️' then
        Lbl.Caption := ADesc;
    end;
  if not FTweaksMissingBanner.Visible then
  begin
    FTweaksMissingBanner.Visible := True;
    FTweaksMissingBanner.BringToFront;
  end;
end;

procedure Tgoverlayform.HideTweaksMissingBanner;
begin
  FTweaksBannerPinned := False;
  if Assigned(FTweaksMissingBanner) and FTweaksMissingBanner.Visible then
    FTweaksMissingBanner.Visible := False;
end;

function Tgoverlayform.IsCursorOverTweaksBanner: Boolean;
var
  LocalPt: TPoint;
begin
  Result := False;
  if not Assigned(FTweaksMissingBanner) or (not FTweaksMissingBanner.Visible) then
    Exit;
  LocalPt := FTweaksMissingBanner.ScreenToClient(Mouse.CursorPos);
  Result := PtInRect(FTweaksMissingBanner.ClientRect, LocalPt);
end;

// Check if OptiScaler is installed by looking for goverlay.vars file in cache folders
function Tgoverlayform.IsOptiScalerInstalled: Boolean;
begin
  Result := FileExists(IncludeTrailingPathDelimiter(GetBGModOriginalPath) + 'goverlay.vars') or
            FileExists(IncludeTrailingPathDelimiter(GetBGModOriginalEdgePath) + 'goverlay.vars');
end;

function Tgoverlayform.IsDlssEnablerInstalled: Boolean;
begin
  Result := FileExists(IncludeTrailingPathDelimiter(GetDlssEnablerPath(True)) + 'version.dll') or
            FileExists(IncludeTrailingPathDelimiter(GetDlssEnablerPath(False)) + 'version.dll') or
            FileExists('/usr/share/dlss-enabler') or FileExists('/usr/lib/dlss-enabler');
end;

function Tgoverlayform.IsHelixSrInstalled: Boolean;
var
  HelixPath: string;
begin
  HelixPath := IncludeTrailingPathDelimiter(GetBGModOriginalHelixSRPath);
  Result := FileExists(HelixPath + 'amd_fidelityfx_dx12.dll') or
            FileExists(HelixPath + 'HelixSR-fsrfg' + PathDelim + 'amd_fidelityfx_dx12.dll') or
            FileExists(HelixPath + 'HelixSR' + PathDelim + 'helixsr.dll') or
            FileExists(HelixPath + 'helixsr_setup.json') or
            FileExists('/usr/share/HelixSR');
end;

procedure Tgoverlayform.UpdateGlobalEnableMenuItemVisibility;
var
  IsMangoHudTab: Boolean;
begin
  // Determine if we are on a MangoHud tab
  IsMangoHudTab := (goverlayPageControl.ActivePage = presetTabSheet) or
                   (goverlayPageControl.ActivePage = visualTabSheet) or
                   (goverlayPageControl.ActivePage = performanceTabSheet) or
                   (goverlayPageControl.ActivePage = metricsTabSheet) or
                   (goverlayPageControl.ActivePage = extrasTabSheet) or
                   IsActivePageMangoHudNext;
  
  // Show the menu item only on MangoHud tabs
  globalenableMenuItem.Visible := IsMangoHudTab;
end;


procedure Tgoverlayform.ApplyCustomEnvTheme;
var
  i: Integer;
begin
  if Assigned(FCustomListBox) then
  begin
    if CurrentTheme = tmLight then
      FCustomListBox.Color := $00D8D8D8   // light gray for light theme
    else
      FCustomListBox.Color := clDefault;  // revert to system default for dark theme
  end;

  // Update Visual tab card colors for the new theme
  UpdateVisualCardTheme;

  // Update Performance tab card colors for the new theme
  UpdatePerfCardTheme;

  // Update Extras tab card colors
  UpdateExtrasCardTheme;

  // Update Benchmarks (PasPlot) tab theme
  if Assigned(FPasPlotPanel) then
    FPasPlotPanel.ApplyThemeStyling;

  // Update Metrics tab cards
  if Assigned(FMangoHelper) then
    TMangoHudUiHelper(FMangoHelper).UpdateMetricsCardTheme;

  // Update OptiScaler tab cards
  UpdateGenericCardTheme(FOsUpscalerCard);
  UpdateGenericCardTheme(FOsGpuCard);
  UpdateGenericCardTheme(FOsOptionsCard);
  if Assigned(FOsBuildCard) then
    UpdateGenericCardTheme(FOsBuildCard);
  if Assigned(FOsBuildLbl) then
    FOsBuildLbl.Font.Color := IfThen(CurrentTheme = tmLight, LightTextColor, DarkTextColor);
  UpdateGenericCardTheme(FOsStatusCard);

  // Update vkBasalt tab cards
  if Assigned(FBasaltHelper) then
    TVkBasaltTabHelper(FBasaltHelper).UpdateVkBasaltTheme
  else
  begin
    UpdateGenericCardTheme(FVkReshadeCard);
    UpdateGenericCardTheme(FVkBuiltinCard);
    UpdateGenericCardTheme(FVkPipelineCard);
    UpdateGenericCardTheme(FVkToggleCard);
  end;

  // Update vkSumi tab cards
  for i := 0 to 3 do
    if Assigned(FVsCards[i]) then
      UpdateGenericCardTheme(FVsCards[i]);

  // Update vkSumi tab background and scrollbox colors
  if Assigned(vksumiTabSheet) then
  begin
    if CurrentTheme = tmLight then
      vksumiTabSheet.Color := $00F0F0F0
    else
      vksumiTabSheet.Color := RGBToColor(22, 26, 40);
  end;

  if Assigned(FVsScrollBox) then
  begin
    if CurrentTheme = tmLight then
      FVsScrollBox.Color := $00F0F0F0
    else
      FVsScrollBox.Color := RGBToColor(22, 26, 40);
  end;

  if Assigned(FVsBgPanel) then
  begin
    if CurrentTheme = tmLight then
      FVsBgPanel.Color := $00F0F0F0
    else
      FVsBgPanel.Color := RGBToColor(22, 26, 40);
    FVsBgPanel.Invalidate;
  end;

  // Update Lossless Scaling tab theme
  if Assigned(FLosslessScalingHelper) then
  begin
    TLosslessScalingTabHelper(FLosslessScalingHelper).ApplyThemeStyles;
    TLosslessScalingTabHelper(FLosslessScalingHelper).UpdateDllStatus;
  end;

  // Update ReShade / Post Processing tab theme
  if Assigned(FReshadeHelper) then
    TReshadeTabHelper(FReshadeHelper).UpdateReShadeTheme;

  // Apply modern scrollbar stylesheet to dynamic tab scrollboxes and standalone scrollbars
  if Assigned(FGamesScrollBox)  then ApplyModernScrollBarStylesheet(FGamesScrollBox);
  if Assigned(FMtScrollBox)      then ApplyModernScrollBarStylesheet(FMtScrollBox);
  if Assigned(FExtScrollBox)     then ApplyModernScrollBarStylesheet(FExtScrollBox);
  if Assigned(FOsScrollBox)      then ApplyModernScrollBarStylesheet(FOsScrollBox);
  if Assigned(FVsScrollBox)      then ApplyModernScrollBarStylesheet(FVsScrollBox);
  if Assigned(FTweaksScrollBar)  then ApplyModernScrollBarStylesheet(FTweaksScrollBar);
  if Assigned(FVkReshadeSB)      then ApplyModernScrollBarStylesheet(FVkReshadeSB);
  if Assigned(FLosslessScalingHelper) then
    ApplyModernScrollBarStylesheet(TLosslessScalingTabHelper(FLosslessScalingHelper).ScrollBox);
  if Assigned(FVkPipelineSB)     then ApplyModernScrollBarStylesheet(FVkPipelineSB);

  // Invalidate painted backgrounds so custom paint handlers repaint with new theme
  if Assigned(FPresetsBgBox)      then FPresetsBgBox.Invalidate;
  if Assigned(FPresetsWrapper)    then FPresetsWrapper.Invalidate;
  if Assigned(FExtBgPanel)        then FExtBgPanel.Invalidate;
  if Assigned(FOsBgPanel)         then FOsBgPanel.Invalidate;
  if Assigned(FMtBgPanel)         then FMtBgPanel.Invalidate;
  if Assigned(FGamesPanel)        then FGamesPanel.Invalidate;
  if Assigned(goverlayPaintBox)   then goverlayPaintBox.Invalidate;
  if Assigned(goverlayPanel)      then goverlayPanel.Invalidate;
  if Assigned(goverlaybarPanel)   then goverlaybarPanel.Invalidate;
  // Invalidate all TTabSheets to repaint BgBox children
  for i := 0 to goverlayPageControl.PageCount - 1 do
    goverlayPageControl.Pages[i].Invalidate;
end;

procedure Tgoverlayform.InitCustomEnvGroupBox;
begin
  // Bottom bar and its child controls are no longer visible —
  // custom vars are managed inside the grid via a floating "+" button.
  // Only create the hidden legacy listbox for minimal compatibility.
  FCustomListBox := TListBox.Create(Self);
  FCustomListBox.Parent  := Self;
  FCustomListBox.Visible := False;
end;

procedure Tgoverlayform.CustomEnvAddClick(Sender: TObject);
var
  Val: string;
  Row: Integer;
  IsArg: Boolean;
  ArgDesc: string;
begin
  Val := Trim(InputBox('Add Environment Variable or Launch Argument',
                       'Enter variable (KEY=VAL) or argument (-arg / +arg):', ''));
  if Val = '' then Exit;

  // Add as a new row in the grid (after predefined rows)
  if Assigned(FTweaksGrid) then
  begin
    Row := FTweaksGrid.RowCount;
    FTweaksGrid.RowCount := Row + 1;
    FTweaksGrid.Cells[0, Row] := '1';         // checked by default
    IsArg := IsLaunchArgument(Val);
    if IsArg then
    begin
      FTweaksGrid.Cells[1, Row] := TweakCategoryName(TWEAK_CAT_ARGS);
      FTweaksGrid.Cells[2, Row] := Val;
      if FindPredefinedArg(Val, ArgDesc) then
        FTweaksGrid.Cells[3, Row] := ArgDesc
      else if FActiveGameName = '' then
        FTweaksGrid.Cells[3, Row] := 'Global'
      else
        FTweaksGrid.Cells[3, Row] := 'Local';
    end
    else
    begin
      FTweaksGrid.Cells[1, Row] := TweakCategoryName(TWEAK_CAT_CUSTOM);
      FTweaksGrid.Cells[2, Row] := Val;
      if FActiveGameName = '' then
        FTweaksGrid.Cells[3, Row] := 'Global'
      else
        FTweaksGrid.Cells[3, Row] := 'Local';
    end;
  end;
end;

procedure Tgoverlayform.CustomEnvRemoveClick(Sender: TObject);
var
  Row: Integer;
  ArgDesc: string;
begin
  if not Assigned(FTweaksGrid) then Exit;
  Row := FTweaksGrid.Row;
  // Only allow deleting custom rows (below predefined)
  if Row > TWEAK_ROW_COUNT then
  begin
    // Guard against deleting predefined arguments or predefined wrappers
    if (FTweaksGrid.Cells[1, Row] = TweakCategoryName(TWEAK_CAT_ARGS)) and
       FindPredefinedArg(FTweaksGrid.Cells[2, Row], ArgDesc) then
      Exit;
    if (FTweaksGrid.Cells[1, Row] = TweakCategoryName(TWEAK_CAT_WRAPPERS)) and
       FindPredefinedWrapper(FTweaksGrid.Cells[2, Row], ArgDesc) then
      Exit;
    if (FActiveGameName <> '') and (FTweaksGrid.Cells[3, Row] = 'Global') then
      Exit;
    FTweaksGrid.DeleteRow(Row);
    // Keep row selection valid
    if FTweaksGrid.RowCount > 1 then
      FTweaksGrid.Row := FTweaksGrid.RowCount - 1;
  end;
end;

procedure Tgoverlayform.LoadTweaksFromFGMod;
begin
  FLoadingConfig := True;
  try
    TTweaksMD3Helper(FTweaksHelper).LoadTweaksFromFGMod;
  finally
    FLoadingConfig := False;
  end;
  SyncTweaksMasterToggle;
end;

procedure Tgoverlayform.mangocolorBitBtnClick(Sender: TObject);
begin

//Set mangohud colors
hudbackgroundColorButton.ButtonColor:= clblack;

fontColorButton.ButtonColor := clwhite;
gpuload1ColorButton.ButtonColor:=COLOR_LOAD_LOW;
gpuload2ColorButton.ButtonColor:=COLOR_LOAD_MED;
gpuload3ColorButton.ButtonColor:=COLOR_LOAD_HIGH;
cpuload1ColorButton.ButtonColor:=COLOR_LOAD_LOW;
cpuload2ColorButton.ButtonColor:=COLOR_LOAD_MED;
cpuload3ColorButton.ButtonColor:=COLOR_LOAD_HIGH;

gpuColorButton.ButtonColor:=$0062972E;
cpuColorButton.ButtonColor:=$00CB972E;
vramColorButton.ButtonColor:=$00C164AD;
ramColorButton.ButtonColor:=$009366C2;
iordrwColorButton.ButtonColor:=$00D391A4;
wineColorButton.ButtonColor:=$005B5BEB;
engineColorButton.ButtonColor:=$005B5BEB;
batteryColorButton.ButtonColor:= clLime;
mediaColorButton.ButtonColor:= clYellow;
frametimegraphColorButton.ButtonColor:= clLime;
fpscolor1ColorButton.ButtonColor:= clRed;
fpscolor2ColorButton.ButtonColor:= clYellow;
fpscolor3ColorButton.ButtonColor:= clLime;


//Save button
saveBitbtn.Click;
end;

procedure Tgoverlayform.gamesLabelClick(Sender: TObject);
var
  WasInGameMode: Boolean;
  LastGameName: string;
begin
  PerfNavBegin('games');
  // When on a tool tab, item 0 returns to the active context's Profile Hub
  // ("Game Hub" in Game mode, "Global Hub" in Global mode).
  if (FNavActive > 0) and Assigned(FGameHubHelper) then
  begin
    SetNavActive(0);
    BeginTabVisibilityBatch;
  FSwitchingNavSection := True;
    try
      goverlayPageControl.ShowTabs := False;
      presetTabSheet.TabVisible := False;
      visualTabSheet.TabVisible := False;
      performanceTabSheet.TabVisible := False;
      metricsTabSheet.TabVisible := False;
      extrasTabSheet.TabVisible := False;
      if Assigned(benchmarksTabSheet) then benchmarksTabSheet.TabVisible := False;
      vkbasalttabsheet.TabVisible := False;
      if Assigned(reshadeTabSheet) then reshadeTabSheet.TabVisible := False;
      vksumiTabSheet.TabVisible := False;
      optiscalertabsheet.TabVisible := False;
      losslessScalingTabSheet.TabVisible := False;
      if Assigned(frameLimiterTabSheet) then frameLimiterTabSheet.TabVisible := False;
      tweakstabsheet.TabVisible := False;
      if Assigned(launchArgsTabSheet) then launchArgsTabSheet.TabVisible := False;
      FHomeTabSheet.TabVisible := False;
      HideMangoHudNextTabs;
      gamesTabSheet.TabVisible := True;
      goverlayPageControl.ActivePage := gamesTabSheet;
    finally
      FSwitchingNavSection := False;
  EndTabVisibilityBatch;
    end;
    notificationLabel.Visible := False;
    commandPanel.Visible := False;
    UpdateGameProfileStatusUI;
    if FActiveGameName <> '' then
      TGameHubHelper(FGameHubHelper).ShowGameHub(nil)
    else
      TGameHubHelper(FGameHubHelper).ShowGlobalHub;
    PrepareActiveTabShow(True);
    PerfNavPhase('setup');
    PerfNavPhase('layout');
    PerfNavQueueIdle;
    Exit;
  end;

  WasInGameMode := FActiveGameName <> '';
  LastGameName := FActiveGameName;

  // Clicking "Games" from the Hub or Global mode returns to the Games Library
  if WasInGameMode then
  begin
    if Assigned(autoSaveTimer) then
      autoSaveTimer.Enabled := False;
    FActiveGameName := '';
    FActiveGameAppId := '';
    FActiveGamePath := '';
    MANGOHUDCFGFILE := GetGameConfigDir('') + 'MangoHud.conf';
    VKBASALTCFGFILE := IncludeTrailingPathDelimiter(GetVkBasaltConfigDir()) + 'vkBasalt.conf';
    VKSUMICFGFILE := IncludeTrailingPathDelimiter(GetVkSumiConfigDir()) + 'vkSumi.conf';
    UpdateGameContextLabel;
    HideGameThumb;
    LoadGameToggleStates;  // reset all tools to enabled, hide toggles
    LoadMangoHudConfig;
    SetSaveBtnEnabled(True);
    FLaunchCommand := GetLaunchCommand;
    if Assigned(commandPaintBox) then
      commandPaintBox.Invalidate;
    UpdateGameProfileStatusUI;

    // Re-point the OptiScaler tab at the global config dir and reload versions
    // so Software status reflects gameconfig/global/ instead of the last game.
    if Assigned(FOptiscalerUpdate) then
    begin
      FOptiscalerUpdate.FGModPath := GetGameConfigDir('');
      try
        FOptiscalerUpdate.LoadVersionsFromFile;
        FOptiscalerUpdate.InitializeTab;
        RefreshOsStatusDots;
      except
        on E: Exception do
          WriteLn('[WARN] gamesLabelClick: could not reload OptiScaler status - ', E.Message);
      end;
    end;

    if Assigned(FLosslessScalingHelper) then
    begin
      try
        TLosslessScalingTabHelper(FLosslessScalingHelper).LoadLosslessConfig;
      except
        on E: Exception do
          WriteLn('[WARN] gamesLabelClick: could not reload Lossless config - ', E.Message);
      end;
    end;
    if Assigned(FOptiScalerHelper) then
    begin
      try
        TOptiScalerTabHelper(FOptiScalerHelper).LoadOptiScalerConfig;
      except
        on E: Exception do
          WriteLn('[WARN] gamesLabelClick: could not reload OptiScaler config - ', E.Message);
      end;
    end;
    if Assigned(autoSaveTimer) then
      autoSaveTimer.Enabled := False;
  end;

  SetNavActive(0);

  //Disable tabs
  BeginTabVisibilityBatch;
  FSwitchingNavSection := True;
  try
    goverlayPageControl.ShowTabs:=false;
    presetTabSheet.TabVisible:=false;
    visualTabSheet.TabVisible:=false;
    performanceTabSheet.TabVisible:=false;
    metricsTabSheet.TabVisible:=false;
    extrasTabSheet.TabVisible:=false;
    if Assigned(benchmarksTabSheet) then benchmarksTabSheet.TabVisible:=false;
    vkbasalttabsheet.TabVisible:=false;
    if Assigned(reshadeTabSheet) then
      reshadeTabSheet.TabVisible:=false;
    vksumiTabSheet.TabVisible:=false;
    optiscalertabsheet.TabVisible:=false;
    losslessScalingTabSheet.TabVisible:=false;
    if Assigned(frameLimiterTabSheet) then frameLimiterTabSheet.TabVisible:=false;
    tweakstabsheet.TabVisible:=false;
    if Assigned(launchArgsTabSheet) then
      launchArgsTabSheet.TabVisible:=false;
    FHomeTabSheet.TabVisible:=false;
    HideMangoHudNextTabs;

    gamesTabSheet.TabVisible:=true;
    goverlayPageControl.ActivePage:=gamesTabSheet;
  finally
    FSwitchingNavSection := False;
  EndTabVisibilityBatch;
  end;

  if Assigned(FGameHubHelper) then
    TGameHubHelper(FGameHubHelper).HideHub;

  // Only update card badge when returning from game config — avoids expensive full library rebuild.
  // Skipped on startup calls (FGamesLoaded=False) and when just re-entering the
  // games tab from global mode (no per-game config was touched).
  if WasInGameMode and FGamesLoaded and (LastGameName <> '') then
    UpdateGameCardBadge(LastGameName);

  //Hide notification messages
  notificationLabel.Visible:=false;
  commandPanel.Visible:=false;
  UpdateMangoHudEnginePillUI;


  // Floating dock configured for Games tab
  if Assigned(FFADock) then FFADock.UpdateForTab(False, True, True, True, False, '+ Add Folder');

  if Visible and (not FGamesLoaded) and (GetEnvironmentVariable('GOVERLAY_TEST') <> '1') and Assigned(FGamesHelper) then
    TGamesTabHelper(FGamesHelper).EnsureGamesLoadedOnTabOpen;

  if FGamesLoaded and Assigned(FGamesScrollBox) and (FGamesScrollBox.ClientWidth > 0) then
    ReflowGamesGrid;
  PrepareActiveTabShow(True);
  PerfNavPhase('setup');
  TriggerTabEntranceAnimation;
  PerfNavPhase('layout');
  PerfNavQueueIdle;
end;

procedure Tgoverlayform.mangohudLabelClick(Sender: TObject);
var
  GameCfgDir: string;
begin
  PerfNavBegin('mangohud');
  DbgLog('>> mangohudLabelClick BEGIN');

  if FMangoHudEngine = mheClassic then
  begin
    // In game mode, point MangoHud config to the active game-specific folder
    if IsActiveGameUsingCustomProfile then
    begin
      GameCfgDir := GetGameConfigDir(FActiveGameName);
      if not DirectoryExists(GameCfgDir) then
        ForceDirectories(GameCfgDir);
      MANGOHUDCFGFILE := GameCfgDir + 'MangoHud.conf';
    end
    else
      MANGOHUDCFGFILE := GetGameConfigDir('') + 'MangoHud.conf';
  end;

  SetNavActive(1);

//Enable goverlay tabs
BeginTabVisibilityBatch;
  FSwitchingNavSection := True;
try
  goverlayPageControl.ShowTabs:=true;
  vkbasalttabsheet.TabVisible:=false; //disable vkbasalt tab
  if Assigned(reshadeTabSheet) then reshadeTabSheet.TabVisible:=false; //disable reshade tab
  vksumiTabSheet.TabVisible:=false;   //disable vksumi tab
  optiscalertabsheet.TabVisible:=false; //disable optiscaler tab
  losslessScalingTabSheet.TabVisible:=false; //disable lossless scaling tab
  if Assigned(frameLimiterTabSheet) then frameLimiterTabSheet.TabVisible:=false;
  tweakstabsheet.TabVisible:=false;  //disable tweaks tab
  if Assigned(launchArgsTabSheet) then launchArgsTabSheet.TabVisible:=false;
  gamesTabSheet.TabVisible:=false; //disable games tab
  FHomeTabSheet.TabVisible:=false; //hide home tab when switching to mangohud

  ApplyMangoHudEngineTabs;
finally
  FSwitchingNavSection := False;
  EndTabVisibilityBatch;
end;

//Hide notification messages
notificationLabel.Visible:=false;
commandPanel.Visible:=false;


// Floating dock — show Preview and Menu buttons for MangoHud
if Assigned(FFADock) then FFADock.UpdateForTab(True, True, False);
UpdateGlobalEnableMenuItemVisibility;
UpdateGameProfileStatusUI;

// Reload config when entering the MangoHud tab, then prepare once.
if FMangoHudEngine = mheNext then
begin
  if Assigned(FMangoHudNextUi) then
    FMangoHudNextUi.LoadConfig;
end
else
  LoadMangoHudConfig;
PrepareActiveTabShow(True);
UpdateToolMissingDependencyBanners;
if Assigned(FFADock) then
  FFADock.BringToFront;
PerfNavPhase('setup');
TriggerTabEntranceAnimation;
PerfNavPhase('layout');
PerfNavQueueIdle;

DbgLog('<< mangohudLabelClick END');
end;

procedure Tgoverlayform.menuscaleTrackBarChange(Sender: TObject);
var
  Idx: Integer;
begin
  //Display new values and trackbar changes (divide by 10)
  if menuscaleTrackbar.Position <= 0 then
    menuscalevalueLabel.Caption := 'auto'
  else
    menuscalevalueLabel.Caption := FormatFloat('#0.0', menuscaleTrackbar.Position / 10);
  if Assigned(menuscaleComboBox) then
  begin
    if menuscaleTrackbar.Position <= 0 then
      menuscaleComboBox.ItemIndex := 0
    else
    begin
      Idx := menuscaleTrackbar.Position - 9;
      if (Idx >= 1) and (Idx < menuscaleComboBox.Items.Count) then
        menuscaleComboBox.ItemIndex := Idx;
    end;
  end;
  StartAutoSaveTimer;
end;

procedure Tgoverlayform.mesaRadioButtonChange(Sender: TObject);
begin
  if mesaRadioButton.Checked then
  begin
      if Assigned(gpudriverComboBox) and (gpudriverComboBox.ItemIndex <> 0) then
        gpudriverComboBox.ItemIndex := 0;
      //Enable reflex options
      forcereflexCheckBox.Enabled := true;
      reflexComboBox.Enabled := forcereflexCheckBox.Checked;
      spoofCheckBox.Enabled := true;
      SaveOptiScalerDriverPreference('mesa');
      if not FOsDriverLoading then
        SaveOptiScalerConfig(True);
  end;
end;

procedure Tgoverlayform.nvidiaRadioButtonChange(Sender: TObject);
begin
  if nvidiaRadioButton.Checked then
  begin
      if Assigned(gpudriverComboBox) and (gpudriverComboBox.ItemIndex <> 1) then
        gpudriverComboBox.ItemIndex := 1;
      //disable reflex options
      forcereflexCheckBox.Enabled := false;
      reflexComboBox.Enabled := false;
      spoofCheckBox.Enabled := false;
      SaveOptiScalerDriverPreference('nvidia');
      if not FOsDriverLoading then
        SaveOptiScalerConfig(True);
  end;
end;

procedure Tgoverlayform.gpudriverComboBoxChange(Sender: TObject);
begin
  if gpudriverComboBox = nil then Exit;
  case gpudriverComboBox.ItemIndex of
    0: if Assigned(mesaRadioButton) then mesaRadioButton.Checked := True;
    1: if Assigned(nvidiaRadioButton) then nvidiaRadioButton.Checked := True;
  end;
end;

procedure Tgoverlayform.optiscalerRadioButtonClick(Sender: TObject);
var
  Idx: Integer;
  OptVer: string;
begin
  if FLoadingConfig then Exit;
  if Assigned(optiscalerRadioButton) and not optiscalerRadioButton.Checked then Exit;

  // Conflict check with AFMF
  if not FLoadingConfig and Assigned(FLosslessScalingHelper) and
     (TLosslessScalingTabHelper(FLosslessScalingHelper).InterpolationMethod = imAfmf) then
  begin
    if (Application.Title = 'goverlay-gui-tests') or
       (MessageDlg('Frame Interpolation Conflict',
         'AMD Fluid Motion Frames (AFMF) is currently active. AFMF is incompatible with concurrent upscaling or frame generation layers.' + LineEnding + LineEnding +
         'Do you want to disable Frame Interpolation and activate OptiScaler?',
         mtConfirmation, [mbYes, mbNo], 0) = mrYes) then
    begin
      TLosslessScalingTabHelper(FLosslessScalingHelper).SetInterpolationMethod(imNone);
      TLosslessScalingTabHelper(FLosslessScalingHelper).SaveLosslessConfig;
    end
    else
    begin
      if Assigned(noneUpscalerRadioButton) then
        noneUpscalerRadioButton.Checked := True;
      if Assigned(optiscalerRadioButton) then
        optiscalerRadioButton.Checked := False;
      UpdateUpscalerImageOpacity;
      Exit;
    end;
  end;

  if Assigned(optiscalerRadioButton) then
  begin
    optiscalerRadioButton.Checked := True;
    if Assigned(dlssenablerRadioButton) then
      dlssenablerRadioButton.Checked := False;
    if Assigned(noneUpscalerRadioButton) then
      noneUpscalerRadioButton.Checked := False;
    if Assigned(helixsrRadioButton) then
      helixsrRadioButton.Checked := False;
    if Assigned(dlssnrRadioButton) then
      dlssnrRadioButton.Checked := False;

    if Assigned(filenameComboBox) then
    begin
      if IsReshadeActive and SameText(GetReshadeProxyDll, 'dxgi.dll') then
      begin
        Idx := filenameComboBox.Items.IndexOf('version.dll');
        if Idx >= 0 then
          filenameComboBox.ItemIndex := Idx;
        ShowToast(ntInfo, 'dxgi.dll is in use by ReShade. OptiScaler proxy set to version.dll.', 4000);
      end
      else
      begin
        Idx := filenameComboBox.Items.IndexOf('dxgi.dll');
        if Idx >= 0 then
          filenameComboBox.ItemIndex := Idx;
      end;
      FPreviousFilenameIndex := filenameComboBox.ItemIndex;
    end;
    if Assigned(optlabel2) then
    begin
      optlabel2.Visible := False;
      optlabel2.Hint := '';
    end;
  end;
  UpdateUpscalerImageOpacity;
  if Assigned(FOptiScalerHelper) then
  begin
    TOptiScalerTabHelper(FOptiScalerHelper).UpdateUpscalerMissingBanner;
    TOptiScalerTabHelper(FOptiScalerHelper).UpdateFrameGenOptionsUI;
  end;
  if Assigned(FOptiscalerUpdate) then
    FOptiscalerUpdate.LoadVersionsFromFile;

  if Assigned(optversionComboBox) then
  begin
    optversionComboBox.Enabled := True;
    OptVer := '';
    if Assigned(optlabel1) then
      OptVer := optlabel1.Caption;

    if Pos('custom', LowerCase(OptVer)) > 0 then
      optversionComboBox.ItemIndex := 2
    else if ((Length(OptVer) > 5) and (Copy(OptVer, 1, 5) = 'edge-')) or
            ((Length(OptVer) > 8) and (Copy(OptVer, 1, 8) = 'nightly-')) then
      optversionComboBox.ItemIndex := 1
    else
      optversionComboBox.ItemIndex := 0;

    if Assigned(FOptiscalerUpdate) then
      FOptiscalerUpdate.UpdateCustomBuildUI;
  end;

  if Assigned(FOptiScalerHelper) then
    TOptiScalerTabHelper(FOptiScalerHelper).ReflowOptiScalerTabNew(0);

  RefreshOsStatusDots;
  ApplyToolEnabledState(2, FNavToolEnabled[2]);
  SetSaveBtnEnabled(True);
  if GetEnvironmentVariable('GOVERLAY_TEST') = '1' then
    SaveOptiScalerConfig(True);
  StartAutoSaveTimer;
  AnimateTabMethodChange(optiscalerTabSheet, FOsUpscalerCard);
end;

procedure Tgoverlayform.dlssenablerRadioButtonClick(Sender: TObject);
var
  Idx: Integer;
begin
  if FLoadingConfig then Exit;
  if Assigned(dlssenablerRadioButton) and not dlssenablerRadioButton.Checked then Exit;

  // Conflict check with AFMF
  if not FLoadingConfig and Assigned(FLosslessScalingHelper) and
     (TLosslessScalingTabHelper(FLosslessScalingHelper).InterpolationMethod = imAfmf) then
  begin
    if (Application.Title = 'goverlay-gui-tests') or
       (MessageDlg('Frame Interpolation Conflict',
         'AMD Fluid Motion Frames (AFMF) is currently active. AFMF is incompatible with concurrent upscaling or frame generation layers.' + LineEnding + LineEnding +
         'Do you want to disable Frame Interpolation and activate DLSS Enabler?',
         mtConfirmation, [mbYes, mbNo], 0) = mrYes) then
    begin
      TLosslessScalingTabHelper(FLosslessScalingHelper).SetInterpolationMethod(imNone);
      TLosslessScalingTabHelper(FLosslessScalingHelper).SaveLosslessConfig;
    end
    else
    begin
      if Assigned(noneUpscalerRadioButton) then
        noneUpscalerRadioButton.Checked := True;
      if Assigned(dlssenablerRadioButton) then
        dlssenablerRadioButton.Checked := False;
      UpdateUpscalerImageOpacity;
      Exit;
    end;
  end;

  if Assigned(dlssenablerRadioButton) then
  begin
    dlssenablerRadioButton.Checked := True;
    if Assigned(optiscalerRadioButton) then
      optiscalerRadioButton.Checked := False;
    if Assigned(noneUpscalerRadioButton) then
      noneUpscalerRadioButton.Checked := False;
    if Assigned(helixsrRadioButton) then
      helixsrRadioButton.Checked := False;
    if Assigned(dlssnrRadioButton) then
      dlssnrRadioButton.Checked := False;

    if Assigned(filenameComboBox) then
    begin
      Idx := filenameComboBox.Items.IndexOf('version.dll');
      if Idx >= 0 then
        filenameComboBox.ItemIndex := Idx;
      FPreviousFilenameIndex := filenameComboBox.ItemIndex;
    end;
    if Assigned(optlabel2) then
    begin
      optlabel2.Visible := False;
      optlabel2.Hint := '';
    end;
  end;
  UpdateUpscalerImageOpacity;
  if Assigned(FOptiScalerHelper) then
  begin
    TOptiScalerTabHelper(FOptiScalerHelper).UpdateUpscalerMissingBanner;
    TOptiScalerTabHelper(FOptiScalerHelper).UpdateFrameGenOptionsUI;
    TOptiScalerTabHelper(FOptiScalerHelper).ReflowOptiScalerTabNew(0);
  end;
  if Assigned(FOptiscalerUpdate) then
    FOptiscalerUpdate.LoadVersionsFromFile;
  RefreshOsStatusDots;
  ApplyToolEnabledState(2, FNavToolEnabled[2]);
  SetSaveBtnEnabled(True);

  if Assigned(optversionComboBox) then
  begin
    optversionComboBox.Enabled := True;
  end;
  if GetEnvironmentVariable('GOVERLAY_TEST') = '1' then
    SaveOptiScalerConfig(True);
  StartAutoSaveTimer;
  AnimateTabMethodChange(optiscalerTabSheet, FOsUpscalerCard);
end;

procedure Tgoverlayform.noneUpscalerRadioButtonClick(Sender: TObject);
begin
  if FLoadingConfig then Exit;
  if Assigned(noneUpscalerRadioButton) and not noneUpscalerRadioButton.Checked then Exit;

  if Assigned(noneUpscalerRadioButton) then
  begin
    noneUpscalerRadioButton.Checked := True;
    if Assigned(optiscalerRadioButton) then
      optiscalerRadioButton.Checked := False;
    if Assigned(dlssenablerRadioButton) then
      dlssenablerRadioButton.Checked := False;
    if Assigned(helixsrRadioButton) then
      helixsrRadioButton.Checked := False;
    if Assigned(dlssnrRadioButton) then
      dlssnrRadioButton.Checked := False;
  end;
  UpdateUpscalerImageOpacity;
  if Assigned(FOptiScalerHelper) then
  begin
    TOptiScalerTabHelper(FOptiScalerHelper).UpdateUpscalerMissingBanner;
    TOptiScalerTabHelper(FOptiScalerHelper).UpdateFrameGenOptionsUI;
    TOptiScalerTabHelper(FOptiScalerHelper).ReflowOptiScalerTabNew(0);
  end;
  if Assigned(FOptiscalerUpdate) then
    FOptiscalerUpdate.LoadVersionsFromFile;

  if Assigned(optversionComboBox) then
    optversionComboBox.Enabled := False;

  RefreshOsStatusDots;
  ApplyToolEnabledState(2, FNavToolEnabled[2]);
  SetSaveBtnEnabled(True);
  if GetEnvironmentVariable('GOVERLAY_TEST') = '1' then
    SaveOptiScalerConfig(True);
  StartAutoSaveTimer;
  AnimateTabMethodChange(optiscalerTabSheet, FOsUpscalerCard);
end;

procedure Tgoverlayform.optiscalerLogoImageClick(Sender: TObject);
begin
  if Assigned(optiscalerRadioButton) then
  begin
    if not optiscalerRadioButton.Checked then
      optiscalerRadioButton.Checked := True
    else
      optiscalerRadioButtonClick(optiscalerRadioButton);
  end;
end;

procedure Tgoverlayform.dlssEnablerLogoImageClick(Sender: TObject);
begin
  if Assigned(dlssenablerRadioButton) then
  begin
    if not dlssenablerRadioButton.Checked then
      dlssenablerRadioButton.Checked := True
    else
      dlssenablerRadioButtonClick(dlssenablerRadioButton);
  end;
end;

procedure Tgoverlayform.noneUpscalerLogoImageClick(Sender: TObject);
begin
  if Assigned(noneUpscalerRadioButton) then
  begin
    if not noneUpscalerRadioButton.Checked then
      noneUpscalerRadioButton.Checked := True
    else
      noneUpscalerRadioButtonClick(noneUpscalerRadioButton);
  end;
end;

procedure Tgoverlayform.helixsrLogoImageClick(Sender: TObject);
begin
  if Assigned(helixsrRadioButton) then
  begin
    if not helixsrRadioButton.Checked then
      helixsrRadioButton.Checked := True
    else
      helixsrRadioButtonClick(helixsrRadioButton);
  end;
end;

procedure Tgoverlayform.dlssnrLogoImageClick(Sender: TObject);
begin
  if Assigned(dlssnrRadioButton) then
  begin
    if not dlssnrRadioButton.Checked then
      dlssnrRadioButton.Checked := True
    else
      dlssnrRadioButtonClick(dlssnrRadioButton);
  end;
end;

procedure Tgoverlayform.dlssnrRadioButtonClick(Sender: TObject);
var
  Idx: Integer;
begin
  if FLoadingConfig then Exit;
  if Assigned(dlssnrRadioButton) and not dlssnrRadioButton.Checked then Exit;
  if Assigned(dlssnrRadioButton) then
  begin
    dlssnrRadioButton.Checked := True;
    if Assigned(optiscalerRadioButton) then optiscalerRadioButton.Checked := False;
    if Assigned(dlssenablerRadioButton) then dlssenablerRadioButton.Checked := False;
    if Assigned(noneUpscalerRadioButton) then noneUpscalerRadioButton.Checked := False;
    if Assigned(helixsrRadioButton) then helixsrRadioButton.Checked := False;

    if Assigned(filenameComboBox) then
    begin
      if IsReshadeActive and SameText(GetReshadeProxyDll, 'dxgi.dll') then
      begin
        Idx := filenameComboBox.Items.IndexOf('version.dll');
        if Idx >= 0 then filenameComboBox.ItemIndex := Idx;
      end
      else
      begin
        Idx := filenameComboBox.Items.IndexOf('dxgi.dll');
        if Idx >= 0 then filenameComboBox.ItemIndex := Idx;
      end;
    end;
    if Assigned(optlabel2) then
    begin
      optlabel2.Visible := False;
      optlabel2.Hint := '';
    end;
    if Assigned(updatebitBtn) then
      updatebitBtn.Visible := False;
    if Assigned(checkupdBitbtn) then
    begin
      checkupdBitbtn.Visible := True;
      checkupdBitbtn.Enabled := True;
    end;
    UpdateUpscalerImageOpacity;
    if Assigned(FOptiScalerHelper) then
    begin
      TOptiScalerTabHelper(FOptiScalerHelper).UpdateUpscalerMissingBanner;
      TOptiScalerTabHelper(FOptiScalerHelper).ReflowOptiScalerTabNew(0);
    end;
    RefreshOsStatusDots;
    StartAutoSaveTimer;
    if FActiveGameName <> '' then
      CopyOptiScalerGameFiles(GetGameConfigDir(FActiveGameName));
    if Assigned(FOptiScalerHelper) then
      TOptiScalerTabHelper(FOptiScalerHelper).ReflowOptiScalerTabNew(0);
    // As the other methods do: re-enables the options that None disabled
    ApplyToolEnabledState(2, FNavToolEnabled[2]);
    AnimateTabMethodChange(optiscalerTabSheet, FOsUpscalerCard);
  end;
end;

procedure Tgoverlayform.helixsrNativeDlssCheckBoxChange(Sender: TObject);
begin
  StartAutoSaveTimer;
  if FActiveGameName <> '' then
    CopyOptiScalerGameFiles(GetGameConfigDir(FActiveGameName));
  if Assigned(FOptiScalerHelper) then
  begin
    TOptiScalerTabHelper(FOptiScalerHelper).UpdateFrameGenOptionsUI;
    TOptiScalerTabHelper(FOptiScalerHelper).ReflowOptiScalerTabNew(0);
  end;
end;

procedure Tgoverlayform.helixsrRadioButtonClick(Sender: TObject);
var
  Idx: Integer;
  CompileThread: THelixSRCompileThread;
  CompileSuccess: Boolean;
  ErrDetail: string;
begin
  if FLoadingConfig then Exit;
  if Assigned(helixsrRadioButton) and not helixsrRadioButton.Checked then Exit;

  if Assigned(helixsrRadioButton) then
  begin
    helixsrRadioButton.Checked := True;
    if Assigned(optiscalerRadioButton) then
      optiscalerRadioButton.Checked := False;
    if Assigned(dlssenablerRadioButton) then
      dlssenablerRadioButton.Checked := False;
    if Assigned(noneUpscalerRadioButton) then
      noneUpscalerRadioButton.Checked := False;
    if Assigned(dlssnrRadioButton) then
      dlssnrRadioButton.Checked := False;

    if Assigned(filenameComboBox) then
    begin
      if IsReshadeActive and SameText(GetReshadeProxyDll, 'dxgi.dll') then
      begin
        Idx := filenameComboBox.Items.IndexOf('version.dll');
        if Idx >= 0 then
          filenameComboBox.ItemIndex := Idx;
        ShowToast(ntInfo, 'dxgi.dll is in use by ReShade. HelixSR proxy set to version.dll.', 4000);
      end
      else
      begin
        Idx := filenameComboBox.Items.IndexOf('dxgi.dll');
        if Idx >= 0 then
          filenameComboBox.ItemIndex := Idx;
      end;
      FPreviousFilenameIndex := filenameComboBox.ItemIndex;
    end;
  end;

  UpdateUpscalerImageOpacity;
  if Assigned(FOptiScalerHelper) then
  begin
    TOptiScalerTabHelper(FOptiScalerHelper).UpdateUpscalerMissingBanner;
    TOptiScalerTabHelper(FOptiScalerHelper).UpdateFrameGenOptionsUI;
    TOptiScalerTabHelper(FOptiScalerHelper).ReflowOptiScalerTabNew(0);
  end;
  AnimateTabMethodChange(optiscalerTabSheet, FOsUpscalerCard);

  if Assigned(optversionComboBox) then
    optversionComboBox.Enabled := False;

  RefreshOsStatusDots;

  if (not FLoadingConfig) and (not IsHelixSRCompiled) and (GetEnvironmentVariable('GOVERLAY_TEST') <> '1') then
  begin
    // Switch controls in Software Status card to embedded progress mode
    if Assigned(optversionComboBox) then optversionComboBox.Visible := False;
    if Assigned(checkupdBitBtn) then checkupdBitBtn.Visible := False;
    if Assigned(updateBitBtn) then updateBitBtn.Visible := False;
    if Assigned(updateProgressBar) then
    begin
      updateProgressBar.Position := 0;
      updateProgressBar.Visible := True;
    end;
    if Assigned(updatestatusLabel) then
    begin
      updatestatusLabel.Caption := 'Preparing HelixSR neural compilation...';
      updatestatusLabel.Visible := True;
    end;
    Application.ProcessMessages;

    CompileThread := THelixSRCompileThread.Create(Self);
    try
      CompileThread.Start;
      while not CompileThread.Finished do
      begin
        Application.ProcessMessages;
        Sleep(16);
      end;
      CompileSuccess := CompileThread.Success;
    finally
      if Assigned(updateProgressBar) then updateProgressBar.Visible := False;
      if Assigned(updatestatusLabel) then updatestatusLabel.Visible := False;
      if Assigned(optversionComboBox) then optversionComboBox.Visible := True;
      if Assigned(checkupdBitBtn) then checkupdBitBtn.Visible := True;
      CompileThread.Free;
    end;

    if CompileSuccess then
      ShowToast(ntSuccess, 'HelixSR compiled successfully!', 4000)
    else
    begin
      ErrDetail := GetHelixSRLastCompileError;
      if (Pos('wine', LowerCase(ErrDetail)) > 0) or
         (Pos('proton', LowerCase(ErrDetail)) > 0) or
         (Pos('kernel32', LowerCase(ErrDetail)) > 0) then
        ShowToast(ntError, 'HelixSR compilation failed: ' + ErrDetail + '. Ensure system Wine or compatible Proton is installed.', 7000)
      else
        ShowToast(ntError, 'HelixSR compilation failed. Ensure Wine/Proton and Python are available.', 6000);
    end;
  end;

  RefreshOsStatusDots;
  ApplyToolEnabledState(2, FNavToolEnabled[2]);
  SetSaveBtnEnabled(True);
  SaveOptiScalerConfig(True);
  StartAutoSaveTimer;
end;

procedure Tgoverlayform.OsMethodCardPaint(Sender: TObject);
var
  P: TPanel;
  IsActive: Boolean;
begin
  if not (Sender is TPanel) then Exit;
  P := TPanel(Sender);
  case P.Tag of
    0: IsActive := Assigned(optiscalerRadioButton) and optiscalerRadioButton.Checked;
    1: IsActive := Assigned(dlssenablerRadioButton) and dlssenablerRadioButton.Checked;
    2: IsActive := Assigned(helixsrRadioButton) and helixsrRadioButton.Checked;
    3: IsActive := Assigned(dlssnrRadioButton) and dlssnrRadioButton.Checked;
  else
    IsActive := False;
  end;
  PaintSelectableCard(P, IsActive);
end;

procedure Tgoverlayform.SyncOsMethodToggleUI;
var
  i: Integer;
  OsEnabled: Boolean;
begin
  if Assigned(optiscalerRadioButton) and optiscalerRadioButton.Checked then
    FOsLastMethodIdx := 0
  else if Assigned(dlssenablerRadioButton) and dlssenablerRadioButton.Checked then
    FOsLastMethodIdx := 1
  else if Assigned(helixsrRadioButton) and helixsrRadioButton.Checked then
    FOsLastMethodIdx := 2
  else if Assigned(dlssnrRadioButton) and dlssnrRadioButton.Checked then
    FOsLastMethodIdx := 3;

  OsEnabled := not (Assigned(noneUpscalerRadioButton) and noneUpscalerRadioButton.Checked);
  if Assigned(FOsMethodToggle) then
  begin
    FSyncingOsMethodToggle := True;
    try
      FOsMethodToggle.Checked := OsEnabled;
    finally
      FSyncingOsMethodToggle := False;
    end;
    FOsMethodToggle.Invalidate;
  end;
  for i := 0 to 3 do
    if Assigned(FOsMethodCards[i]) then
      FOsMethodCards[i].Invalidate;
end;

procedure Tgoverlayform.OsMethodHeaderToggleChange(Sender: TObject);
begin
  if FSyncingOsMethodToggle or FLoadingConfig then Exit;
  if not Assigned(FOsMethodToggle) then Exit;

  if not FOsMethodToggle.Checked then
  begin
    if Assigned(optiscalerRadioButton) and optiscalerRadioButton.Checked then
      FOsLastMethodIdx := 0
    else if Assigned(dlssenablerRadioButton) and dlssenablerRadioButton.Checked then
      FOsLastMethodIdx := 1
    else if Assigned(helixsrRadioButton) and helixsrRadioButton.Checked then
      FOsLastMethodIdx := 2
    else if Assigned(dlssnrRadioButton) and dlssnrRadioButton.Checked then
      FOsLastMethodIdx := 3;
    noneUpscalerLogoImageClick(Sender);
  end
  else
  begin
    case FOsLastMethodIdx of
      1: dlssEnablerLogoImageClick(Sender);
      2: helixsrLogoImageClick(Sender);
      3: dlssnrLogoImageClick(Sender);
    else
      optiscalerLogoImageClick(Sender);
    end;
  end;
  SyncOsMethodToggleUI;
end;

procedure Tgoverlayform.UpdateUpscalerImageOpacity;
begin
  if Assigned(optiscalerLogoImage) and Assigned(optiscalerRadioButton) then
  begin
    optiscalerLogoImage.Enabled := True;
    if optiscalerRadioButton.Checked then
    begin
      if Assigned(FOptiScalerPngLogo) then
        optiscalerLogoImage.Picture.Assign(FOptiScalerPngLogo);
    end
    else
    begin
      if Assigned(FOptiScalerPngLogoDimmed) then
        optiscalerLogoImage.Picture.Assign(FOptiScalerPngLogoDimmed);
    end;
  end;

  if Assigned(dlssEnablerLogoImage) and Assigned(dlssenablerRadioButton) then
  begin
    dlssEnablerLogoImage.Enabled := True;
    if dlssenablerRadioButton.Checked then
    begin
      if Assigned(FDlssEnablerPngLogo) then
        dlssEnablerLogoImage.Picture.Assign(FDlssEnablerPngLogo);
    end
    else
    begin
      if Assigned(FDlssEnablerPngLogoDimmed) then
        dlssEnablerLogoImage.Picture.Assign(FDlssEnablerPngLogoDimmed);
    end;
  end;

  if Assigned(noneUpscalerLogoImage) and Assigned(noneUpscalerRadioButton) then
  begin
    noneUpscalerLogoImage.Enabled := True;
    if noneUpscalerRadioButton.Checked then
    begin
      if Assigned(FNoneUpscalerPngLogo) then
        noneUpscalerLogoImage.Picture.Assign(FNoneUpscalerPngLogo);
    end
    else
    begin
      if Assigned(FNoneUpscalerPngLogoDimmed) then
        noneUpscalerLogoImage.Picture.Assign(FNoneUpscalerPngLogoDimmed);
    end;
  end;

  if Assigned(helixsrLogoImage) and Assigned(helixsrRadioButton) then
  begin
    helixsrLogoImage.Enabled := True;
    if helixsrRadioButton.Checked then
    begin
      if Assigned(FHelixSrPngLogo) then
        helixsrLogoImage.Picture.Assign(FHelixSrPngLogo);
    end
    else
    begin
      if Assigned(FHelixSrPngLogoDimmed) then
        helixsrLogoImage.Picture.Assign(FHelixSrPngLogoDimmed);
    end;
  end;

  if Assigned(dlssnrLogoImage) and Assigned(dlssnrRadioButton) then
  begin
    dlssnrLogoImage.Enabled := True;
    if dlssnrRadioButton.Checked then
    begin
      if Assigned(FDlssNrPngLogo) then
        dlssnrLogoImage.Picture.Assign(FDlssNrPngLogo);
    end
    else
    begin
      if Assigned(FDlssNrPngLogoDimmed) then
        dlssnrLogoImage.Picture.Assign(FDlssNrPngLogoDimmed);
    end;
  end;

  SyncOsMethodToggleUI;
end;


procedure Tgoverlayform.optiscalerLabelClick(Sender: TObject);
begin
  PerfNavBegin('upscalers');
  DbgLog('>> optiscalerLabelClick BEGIN');
  SetNavActive(3);

  // Disable unrelated tabs
  BeginTabVisibilityBatch;
  FSwitchingNavSection := True;
  try
    goverlayPageControl.ShowTabs := True;
    presetTabSheet.TabVisible := False;
    visualTabSheet.TabVisible := False;
    performanceTabSheet.TabVisible := False;
    metricsTabSheet.TabVisible := False;
    extrasTabSheet.TabVisible := False;
    if Assigned(benchmarksTabSheet) then benchmarksTabSheet.TabVisible := False;
    vkbasalttabsheet.TabVisible := False;
    if Assigned(reshadeTabSheet) then
      reshadeTabSheet.TabVisible := False;
    vksumiTabSheet.TabVisible := False;
    tweakstabsheet.TabVisible := False;
    if Assigned(launchArgsTabSheet) then
      launchArgsTabSheet.TabVisible := False;
    gamesTabSheet.TabVisible := False;
    FHomeTabSheet.TabVisible := False;

    optiscalertabsheet.TabVisible := True;
    losslessScalingTabSheet.TabVisible := True;
    if Assigned(frameLimiterTabSheet) then
      frameLimiterTabSheet.TabVisible := True;

    HideMangoHudNextTabs;

    if (goverlayPageControl.ActivePage <> losslessScalingTabSheet) and
       (goverlayPageControl.ActivePage <> optiscalertabsheet) and
       ((not Assigned(frameLimiterTabSheet)) or (goverlayPageControl.ActivePage <> frameLimiterTabSheet)) then
      goverlayPageControl.ActivePage := optiscalerTabsheet;
  finally
    FSwitchingNavSection := False;
  EndTabVisibilityBatch;
  end;

  // Hide notification messages
  notificationLabel.Visible := False;
  commandPanel.Visible := False;
  UpdateMangoHudEnginePillUI;

  PrepareActiveTabShow(True);

  UpdateToolMissingDependencyBanners;
  if Assigned(FFADock) and FFADock.Visible then
    FFADock.BringToFront;
  PerfNavPhase('setup');
  TriggerTabEntranceAnimation;
  PerfNavPhase('layout');
  PerfNavQueueIdle;

  DbgLog('<< optiscalerLabelClick END');
end;

procedure Tgoverlayform.ReshadeGitProgress(APhase: string; APercent: Integer);
begin
  if Assigned(FReshadeProgressBar) then
  begin
    if FReshadeProgressBar.Min <> 0 then FReshadeProgressBar.Min := 0;
    if FReshadeProgressBar.Max <> 100 then FReshadeProgressBar.Max := 100;
    FReshadeProgressBar.Position := APercent;
  end;

  if Assigned(FReshadePhaseLabel) then
  begin
    if FAutoDownloadingReshade then
      FReshadePhaseLabel.Caption := Format('Downloading reshade shaders: %d%%', [APercent])
    else if APhase <> '' then
      FReshadePhaseLabel.Caption := Format('%s: %d%%', [APhase, APercent])
    else
      FReshadePhaseLabel.Caption := Format('%d%%', [APercent]);
  end;

  Application.ProcessMessages;
end;

procedure Tgoverlayform.reshaderefreshBitBtnClick(Sender: TObject);
begin
  TVkBasaltTabHelper(FBasaltHelper).reshaderefreshBitBtnClick(Sender);
end;

procedure Tgoverlayform.saveoptionsItemClick(Sender: TObject);
begin

end;

procedure Tgoverlayform.minusButtonClick(Sender: TObject);
begin
   if COLUMNS = 0 then
     COLUMNS := StrToIntDef(columvalueLabel.Caption, 3);
   COLUMNS := COLUMNS-1;
   if COLUMNS <= 1 then
     COLUMNS:=1;

   columvalueLabel.Caption:=inttostr(COLUMNS);
   if Assigned(FMangoHelper) then TMangoHudUiHelper(FMangoHelper).UpdateColumnsIndicator;
   GenericControlChange(Sender);
end;

procedure Tgoverlayform.mipmapTrackBarChange(Sender: TObject);
begin
  //Display new values and trackbar changes
  mipmapvalueLabel.Caption:= IntToStr(mipmapTrackbar.Position);
  StartAutoSaveTimer;
end;


procedure Tgoverlayform.fontsizeTrackBarChange(Sender: TObject);
begin
  //Display new values and trackbar changes
  fontsizevalueLabel.Caption:= IntToStr(fontsizeTrackbar.Position) + 'px';
  StartAutoSaveTimer;
end;

procedure Tgoverlayform.coreloadtypeBitBtnClick(Sender: TObject);
begin
  // Toggle between percent and graph format in segmented pill
  case coreloadtypeBitBtn.ImageIndex of
    6: begin
      coreloadtypeBitBtn.ImageIndex := 7;
      coreloadtypeBitBtn.Hint       := 'Core load format: Vertical bars (Bars) · Click to switch to percentage (%)';
    end;
    7: begin
      coreloadtypeBitBtn.ImageIndex := 6;
      coreloadtypeBitBtn.Hint       := 'Core load format: Percentage (%) · Click to switch to vertical bars (Bars)';
    end;
  end;

  if Assigned(FMangoHelper) then
    TMangoHudUiHelper(FMangoHelper).RefreshFormatPills;
  GenericControlChange(Sender);
end;

procedure Tgoverlayform.aboutMenuItemClick(Sender: TObject);
begin
  if not Assigned(aboutForm) then
    Application.CreateForm(TaboutForm, aboutForm);
  aboutForm.ShowModal;
end;

procedure Tgoverlayform.addBitBtnClick(Sender: TObject);
  var
  i, added: Integer;
  S: string;

  function AnySelected(LB: TListBox): Boolean;
  var
    j: Integer;
  begin
    if LB.MultiSelect then
    begin
      for j := 0 to LB.Items.Count - 1 do
        if LB.Selected[j] then Exit(True);
      Result := False;
    end
    else
      Result := LB.ItemIndex >= 0;
  end;

begin
  // check selection
  if not AnySelected(aveffectsListbox) then
  begin
    ShowMessage(rsEffectSelectAvailable);
    Exit;
  end;

  added := 0;

  if aveffectsListbox.MultiSelect then
  begin
    // Add all elements
    for i := 0 to aveffectsListbox.Items.Count - 1 do
      if aveffectsListbox.Selected[i] then
      begin
        S := aveffectsListbox.Items[i];
        if acteffectsListbox.Items.IndexOf(S) = -1 then
        begin
          acteffectsListbox.Items.Add(S);
          Inc(added);
        end;
      end;
  end
  else
  begin
    // Add unique item
    S := aveffectsListbox.Items[aveffectsListbox.ItemIndex];
    if acteffectsListbox.Items.IndexOf(S) = -1 then
    begin
      acteffectsListbox.Items.Add(S);
      Inc(added);
    end
    else
      ShowMessage(rsEffectAlreadyActive);
  end;

  // select the last selected:
  if added > 0 then
    acteffectsListbox.ItemIndex := acteffectsListbox.Items.Count - 1;

  TriggerAutoSave;
end;

procedure Tgoverlayform.afterburnercolorBitBtn1Click(Sender: TObject);
begin
//Set afterburner colors
hudbackgroundColorButton.ButtonColor:= clblack;

fontColorButton.ButtonColor := clFuchsia;
gpuload1ColorButton.ButtonColor:=clFuchsia;
gpuload2ColorButton.ButtonColor:=clFuchsia;
gpuload3ColorButton.ButtonColor:=clFuchsia;
cpuload1ColorButton.ButtonColor:=clFuchsia;
cpuload2ColorButton.ButtonColor:=clFuchsia;
cpuload3ColorButton.ButtonColor:=clFuchsia;

gpuColorButton.ButtonColor:=clFuchsia;
cpuColorButton.ButtonColor:=clFuchsia;
vramColorButton.ButtonColor:=clFuchsia;
ramColorButton.ButtonColor:=clFuchsia;
iordrwColorButton.ButtonColor:=clFuchsia;
wineColorButton.ButtonColor:=clFuchsia;
engineColorButton.ButtonColor:=clFuchsia;
batteryColorButton.ButtonColor:= clFuchsia;
mediaColorButton.ButtonColor:= clFuchsia;
frametimegraphColorButton.ButtonColor:= clFuchsia;
fpscolor1ColorButton.ButtonColor:= clFuchsia;
fpscolor2ColorButton.ButtonColor:= clFuchsia;
fpscolor3ColorButton.ButtonColor:= clFuchsia;


//Save button
saveBitbtn.Click;
end;

procedure Tgoverlayform.afTrackBarChange(Sender: TObject);
begin
  //Display new values and trackbar changes
  if afTrackbar.Position = 0 then
    afvalueLabel.Caption:= '0 (Off)'
  else
    afvalueLabel.Caption:= IntToStr(afTrackbar.Position) + 'x';
  StartAutoSaveTimer;
end;

procedure Tgoverlayform.filterRadioGroupClick(Sender: TObject);
begin
  if FLoadingConfig then Exit;
  StartAutoSaveTimer;
end;

procedure Tgoverlayform.basicBitBtnClick(Sender: TObject);
begin
    //Set all checkboxes to false
  SetAllCheckBoxesToFalse;

    //Set vertical orientation
  verticalRadioButton.Checked:=true;

  //Check basic options
    //fps
    fpsCheckbox.Checked:=true;
    frametimegraphCheckbox.Checked:=true;
    fpscolorCheckbox.Checked:=true;
    //gpu
    gpuavgloadCheckbox.Checked:=true;
    vramusageCheckbox.Checked:=true;
    gputempCheckbox.Checked:=true;
    gpufreqCheckbox.Checked:=true;
    gpupowerCheckbox.Checked:=true;
    gpumemfreqCheckbox.Checked:=true;
    gpuloadcolorCheckbox.Checked:=true;
    //cpu
    cpuavgloadCheckbox.Checked:=true;
    cpufreqCheckbox.Checked:=true;
    cputempCheckbox.Checked:=true;
    cpupowerCheckbox.Checked:=true;
    ramusageCheckbox.Checked:=true;
    cpuloadcolorCheckbox.Checked:=true;
    //battery
    batteryCheckbox.Checked:=true;

  //Save button
  saveBitbtn.Click;
  SyncAllToggles;
end;

procedure Tgoverlayform.basichorizontalBitBtnClick(Sender: TObject);
begin
   //Set all checkboxes to false
  SetAllCheckBoxesToFalse;

  //Set horizontal orientation
  horizontalRadioButton.Checked:=true;

  //Check basic options
    //fps
    fpsCheckbox.Checked:=true;
    frametimegraphCheckbox.Checked:=true;
    engineversionCheckbox.Checked:=true;
    fpscolorCheckbox.Checked:=true;
    //gpu
    gpuavgloadCheckbox.Checked:=true;
    vramusageCheckbox.Checked:=true;
    gpupowerCheckbox.Checked:=true;
    gpuloadcolorCheckbox.Checked:=true;
    //cpu
    cpuavgloadCheckbox.Checked:=true;
    cpupowerCheckbox.Checked:=true;
    ramusageCheckbox.Checked:=true;
    cpuloadcolorCheckbox.Checked:=true;
    //battery
    batteryCheckbox.Checked:=true;

  //Save button
  saveBitbtn.Click;
  SyncAllToggles;
end;

procedure Tgoverlayform.blacklistBitBtnClick(Sender: TObject);
begin
  if not Assigned(blacklistForm) then
    Application.CreateForm(TblacklistForm, blacklistForm);
  blacklistForm.ShowModal; // Form show as modal window
end;

procedure Tgoverlayform.blacklistMenuItemClick(Sender: TObject);
begin
  if not Assigned(blacklistForm) then
    Application.CreateForm(TblacklistForm, blacklistForm);
  blacklistForm.ShowModal; // Form show as modal window
end;

procedure Tgoverlayform.casTrackBarChange(Sender: TObject);
begin
  casvaluelabel.Caption := inttostr(casTrackbar.Position);
  if Assigned(FVkCasValLbl) then FVkCasValLbl.Caption := casvaluelabel.Caption;
  if not FLoadingConfig and Assigned(FBasaltHelper) then
  begin
    if casTrackBar.Position > 0 then
      TVkBasaltTabHelper(FBasaltHelper).AddEffectToPipeline('cas')
    else
      TVkBasaltTabHelper(FBasaltHelper).RemoveEffectFromPipeline('cas');
  end;
  StartAutoSaveTimer;
end;

procedure Tgoverlayform.delayTrackBarChange(Sender: TObject);
begin
    //Display new values and trackbar changes
  delayvalueLabel.Caption:= FormatFloat('#0', delayTrackbar.Position)+ 's';
  StartAutoSaveTimer;
end;

procedure Tgoverlayform.dlsTrackBarChange(Sender: TObject);
begin
  dlsvaluelabel.Caption := inttostr(dlsTrackbar.Position);
  if Assigned(FVkDlsValLbl) then FVkDlsValLbl.Caption := dlsvaluelabel.Caption;
  if not FLoadingConfig and Assigned(FBasaltHelper) then
  begin
    if dlsTrackBar.Position > 0 then
      TVkBasaltTabHelper(FBasaltHelper).AddEffectToPipeline('dls')
    else
      TVkBasaltTabHelper(FBasaltHelper).RemoveEffectFromPipeline('dls');
  end;
  StartAutoSaveTimer;
end;

procedure Tgoverlayform.donateMenuItemClick(Sender: TObject);
begin
  try
    if not OpenURL(URL_KOFI) then
      ShowMessage(rsLinkOpenFailed);
  except
    on E: Exception do
      ShowMessage(Format(rsLinkOpenError, [E.Message]));
  end;
end;

procedure Tgoverlayform.patcherlistLabelClick(Sender: TObject);
begin
  try
    if not OpenURL('https://github.com/optiscaler/OptiPatcher/blob/main/GameSupport.md') then
      ShowMessage(rsLinkOpenFailed);
  except
    on E: Exception do
      ShowMessage(Format(rsLinkOpenError, [E.Message]));
  end;
end;

procedure Tgoverlayform.durationTrackBarChange(Sender: TObject);
begin
  //Display new values and trackbar changes
  durationvalueLabel.Caption:= FormatFloat('#0', durationTrackbar.Position) + 's' ;
  StartAutoSaveTimer;
end;

procedure Tgoverlayform.forcelatencyflexCheckBoxChange(Sender: TObject);
begin
  // Enable/disable latencyflexComboBox based on forcelatencyflexCheckBox state
  latencyflexComboBox.Enabled := forcelatencyflexCheckBox.Checked;
  StartAutoSaveTimer;
end;

procedure Tgoverlayform.forcereflexCheckBoxChange(Sender: TObject);
begin
  // Enable/disable reflexComboBox based on forcereflexCheckBox state
  reflexComboBox.Enabled := forcereflexCheckBox.Checked;
  // Default to "Force enable" (index 2) when enabling from "Follow game setting" (index 0)
  // so the enabled toggle persists as force_reflex=2 instead of force_reflex=0
  if (not FLoadingConfig) and forcereflexCheckBox.Checked and (reflexComboBox.ItemIndex <= 0) then
    reflexComboBox.ItemIndex := 2;
  StartAutoSaveTimer;
end;

procedure Tgoverlayform.gputempCheckBoxChange(Sender: TObject);
begin
  if FLoadingConfig then Exit;
  // GPU temperature depends on GPU average load - automatically enable it when temp is checked
  if gputempCheckBox.Checked then
    gpuavgloadCheckBox.Checked := True;
end;

procedure Tgoverlayform.cputempCheckBoxChange(Sender: TObject);
begin
  if FLoadingConfig then Exit;
  // CPU temperature depends on CPU average load - automatically enable it when temp is checked
  if cputempCheckBox.Checked then
    cpuavgloadCheckBox.Checked := True;
end;


procedure Tgoverlayform.fpsavgBitBtnClick(Sender: TObject);
begin
       //Change caption and hint on click
  case fpsavgBitBtn.ImageIndex of
    9: begin
      fpsavgBitBtn.ImageIndex:=10;
      fpsavgBitBtn.Hint:='Display 0.1% low fps';
    end;
    10: begin
      fpsavgBitBtn.ImageIndex:=9;
      fpsavgBitBtn.Hint:='Display 1% low fps';
    end;
 end;

  if Assigned(FMangoHelper) then
    TMangoHudUiHelper(FMangoHelper).RefreshFormatPills;
  GenericControlChange(Sender);
end;

procedure Tgoverlayform.fpsonlyBitBtnClick(Sender: TObject);
begin
  // Clear all MangoHud checkboxes while guarding against spurious auto-saves.
  FLoadingConfig := True;
  try
    SetAllCheckBoxesToFalse;
    // Mark the fps_only preset state — SaveMangoHudConfigCore will write only
    // the fps_only token instead of a full config built from (empty) UI state.
    TMangoHudUiHelper(FMangoHelper).SetFpsOnly(True);
  finally
    FLoadingConfig := False;
  end;

  // Delegate to the normal save path, which now carries Settings.FpsOnly=True.
  // This also handles mirroring to ~/.config/MangoHud/MangoHud.conf,
  // Steam Flatpak, and bgmod.conf — no duplication needed here.
  SaveMangoHudConfig;

  ShowSavedStatus;
  SyncAllToggles;
end;

procedure Tgoverlayform.fullBitBtnClick(Sender: TObject);
begin
    //Set all checkboxes to true
  SetAllCheckBoxesToTrue;

  //Set vertical orientation
  verticalRadioButton.Checked:=true;

  //uncheck specific ones
  hidehudCheckbox.Checked:=false;
  engineshortCheckbox.Checked:=false;
  fcatcheckbox.Checked:=false;
  fahrenheitCheckBox.Checked:=false;
  versioningCheckbox.Checked:=false;
  autouploadCheckbox.Checked:=false;


  //Save button
  saveBitbtn.Click;
  SyncAllToggles;

end;

procedure Tgoverlayform.fxaaTrackBarChange(Sender: TObject);
begin
  fxaavaluelabel.Caption := inttostr(fxaaTrackbar.Position);
  if Assigned(FVkFxaaValLbl) then FVkFxaaValLbl.Caption := fxaavaluelabel.Caption;
  if not FLoadingConfig and Assigned(FBasaltHelper) then
  begin
    if fxaaTrackBar.Position > 0 then
      TVkBasaltTabHelper(FBasaltHelper).AddEffectToPipeline('fxaa')
    else
      TVkBasaltTabHelper(FBasaltHelper).RemoveEffectFromPipeline('fxaa');
  end;
  StartAutoSaveTimer;
end;

procedure Tgoverlayform.goverlayBitBtnClick(Sender: TObject);
var
GPUInfo: TStringList;
AProcess: TProcess;
I: Integer;
GPUBrand: string;
CPUInfo: TStringList;
CPUBrand: string;

begin
//Set common colors
hudbackgroundColorButton.ButtonColor:= clblack;

fontColorButton.ButtonColor := clSilver;
gpuload1ColorButton.ButtonColor:=COLOR_GOVERLAY_CYAN;
gpuload2ColorButton.ButtonColor:=COLOR_LOAD_MED;
gpuload3ColorButton.ButtonColor:=COLOR_LOAD_HIGH;
cpuload1ColorButton.ButtonColor:=COLOR_GOVERLAY_CYAN;
cpuload2ColorButton.ButtonColor:=COLOR_LOAD_MED;
cpuload3ColorButton.ButtonColor:=COLOR_LOAD_HIGH;

engineColorButton.ButtonColor:=clSilver;
wineColorButton.ButtonColor:=clyellow;
batteryColorButton.ButtonColor:= clSilver;
mediaColorButton.ButtonColor:= clSilver;
iordrwColorButton.ButtonColor:=clSilver;
frametimegraphColorButton.ButtonColor:= clwhite;
fpscolor1ColorButton.ButtonColor:= clRed;
fpscolor2ColorButton.ButtonColor:= clYellow;
fpscolor3ColorButton.ButtonColor:= clLime;


//Detect GPU and set colors according to BRAND using systemdetector
GPUBrand := GPUVendorToString(DetectGPUVendor);

// Change button colors based on GPU brand
if Pos('AMD', GPUBrand) > 0 then
 begin
   gpuColorButton.ButtonColor := COLOR_AMD_RED;
   vramColorButton.ButtonColor := COLOR_AMD_RED;
 end
 else if Pos('NVIDIA', GPUBrand) > 0 then
 begin
   gpuColorButton.ButtonColor := COLOR_NVIDIA_GREEN;
   vramColorButton.ButtonColor := COLOR_NVIDIA_GREEN;
 end
 else if Pos('Intel', GPUBrand) > 0 then
 begin
   if Pos('ARC', GPUBrand) > 0 then
   begin
     gpuColorButton.ButtonColor := COLOR_INTEL_ARC_YELLOW;
     vramColorButton.ButtonColor := COLOR_INTEL_ARC_YELLOW;
   end;
 end;



  //Detect CPU and set colors according to BRAND
  CPUBrand := '';
  CPUInfo := TStringList.Create;
  try
    // Load CPU information from /proc/cpuinfo
    CPUInfo.LoadFromFile('/proc/cpuinfo');

    // Look for the line that contains "vendor_id" (CPU brand)
    for I := 0 to CPUInfo.Count - 1 do
    begin
      if Pos('vendor_id', CPUInfo[I]) > 0 then
      begin
        CPUBrand := Trim(Copy(CPUInfo[I], Pos(':', CPUInfo[I]) + 1, MaxInt));
        Break;
      end;
    end;
  finally
    CPUInfo.Free;
  end;

  // Change button colors based on CPU brand
  if Pos('AuthenticAMD', CPUBrand) > 0 then
  begin
     cpuColorButton.ButtonColor := $000080FA; // Change color for AMD
     ramColorButton.ButtonColor := $000080FA; // Change color for RAM button
     frametimegraphColorButton.ButtonColor := $000080FA; // Change color for Frame Time Graph
  end
  else if Pos('GenuineIntel', CPUBrand) > 0 then
  begin
    cpuColorButton.ButtonColor := $00ff5500; // Example color for Intel
    ramColorButton.ButtonColor := $00ff5500; // Change color for RAM button
    frametimegraphColorButton.ButtonColor := $00ff5500; // Change color for Frame Time Graph
  end;




//Save button
saveBitbtn.Click;
end;

procedure Tgoverlayform.gpuframesjouleBitBtnClick(Sender: TObject);
begin
  // Toggle between 'Frames / Joule' and 'Joules / Frame' in segmented pill.
  gpuframesjouleBitBtn.Tag := 1 - gpuframesjouleBitBtn.Tag;
  cpuframesjouleBitBtn.Tag := gpuframesjouleBitBtn.Tag;
  if gpuframesjouleBitBtn.Tag = 1 then
  begin
    gpuframesjouleBitBtn.Hint    := 'Efficiency format: Joules per Frame (J/F) · Click to switch to Frames per Joule (F/J)';
    cpuframesjouleBitBtn.Hint    := 'Efficiency format: Joules per Frame (J/F) · Click to switch to Frames per Joule (F/J)';
  end
  else
  begin
    gpuframesjouleBitBtn.Hint    := 'Efficiency format: Frames per Joule (F/J) · Click to switch to Joules per Frame (J/F)';
    cpuframesjouleBitBtn.Hint    := 'Efficiency format: Frames per Joule (F/J) · Click to switch to Joules per Frame (J/F)';
  end;

  if Assigned(FMangoHelper) then
    TMangoHudUiHelper(FMangoHelper).RefreshFormatPills;
  GenericControlChange(Sender);
end;

procedure Tgoverlayform.gupdateBitBtnClick(Sender: TObject);
var
  ReleaseURL: string;
begin
  if GLatestVersion <> '' then
  begin
    ReleaseURL := URL_GOVERLAY_RELEASES + GLatestVersion;
    if IsWritableAppImage then
      ShowAppImageSelfUpdateDialog(Self, GetCurrentAppImagePath, GLatestVersion, ReleaseURL)
    else
      OpenURL(ReleaseURL);
  end;
end;

procedure Tgoverlayform.howtoBitBtnClick(Sender: TObject);
begin
  if not Assigned(howtoForm) then
    Application.CreateForm(ThowtoForm, howtoForm);
  howtoform.showmodal;
end;

procedure Tgoverlayform.howtoSteamClick(Sender: TObject);
var
  VideoPath: String;
begin
  VideoPath := GetAppBaseDir + 'assets/video/bgmod-steam.mp4';
  if not FileExists(VideoPath) then
  begin
    ShowMessage(rsVideoTutorialMissing);
    Exit;
  end;

  if not OpenURL('file://' + VideoPath) then
    ShowMessage(rsVideoPlayerMissing);
end;

procedure Tgoverlayform.howtoHeroicClick(Sender: TObject);
var
  VideoPath: String;
begin
  VideoPath := GetAppBaseDir + 'assets/video/bgmod-heroic.mp4';
  if not FileExists(VideoPath) then
  begin
    ShowMessage(rsVideoTutorialMissing);
    Exit;
  end;

  if not OpenURL('file://' + VideoPath) then
    ShowMessage(rsVideoPlayerMissing);
end;

function Tgoverlayform.IsIntelCPU: Boolean;
var
  CPUInfo: TStringList;
  I: Integer;
  CPUBrand: string;
begin
  if FIntelCpuOverrideForTest = 1 then Exit(True);
  if FIntelCpuOverrideForTest = 0 then Exit(False);

  Result := False;
  CPUBrand := '';
  CPUInfo := TStringList.Create;
  try
    if FileExists('/proc/cpuinfo') then
    begin
      CPUInfo.LoadFromFile('/proc/cpuinfo');
      for I := 0 to CPUInfo.Count - 1 do
      begin
        if Pos('vendor_id', CPUInfo[I]) > 0 then
        begin
          CPUBrand := Trim(Copy(CPUInfo[I], Pos(':', CPUInfo[I]) + 1, MaxInt));
          Break;
        end;
      end;
    end;
  finally
    CPUInfo.Free;
  end;
  if Pos('GenuineIntel', CPUBrand) > 0 then
    Result := True;
end;

procedure Tgoverlayform.InitializeIntelPowerFixButton;
var
  TargetFile: string;
  FS: TFileStream;
  Readable: Boolean;
begin
  if not IsIntelCPU then
  begin
    intelpowerfixBitBtn.Visible := False;
    Exit;
  end;

  TargetFile := '/sys/class/powercap/intel-rapl:0/energy_uj';
  if not FileExists(TargetFile) then
  begin
    intelpowerfixBitBtn.Visible := False;
    Exit;
  end;

  Readable := False;
  try
    FS := TFileStream.Create(TargetFile, fmOpenRead or fmShareDenyNone);
    FS.Free;
    Readable := True;
  except
    Readable := False;
  end;

  if Readable then
    intelpowerfixBitBtn.ImageIndex := 0 // Green/Active
  else
    intelpowerfixBitBtn.ImageIndex := 1; // Red/Inactive
end;

procedure Tgoverlayform.intelpowerfixBitBtnClick(Sender: TObject);
var
  Response: Integer;
  UdevFile: string;
begin
  UdevFile := '/etc/udev/rules.d/70-intel-rapl.rules';

  if FileExists(UdevFile) then
  begin
    Response := MessageDlg(rsIntelFixTitle, rsIntelFixRemovePrompt,
                           mtConfirmation, [mbYes, mbNo], 0);
    if Response = mrYes then
    begin
      ExecuteShellCommand('pkexec rm -f ' + UdevFile);
      ShowMessage(rsIntelFixRemoved);
      InitializeIntelPowerFixButton;
    end;
    Exit;
  end;

  // Otherwise, the fix is either temporary or inactive
  Response := MessageDlg(rsIntelFixTitle, rsIntelFixApplyPrompt,
                         mtConfirmation, [mbYes, mbNo, mbCancel], 0);

  if Response = mrYes then
  begin
    ExecuteShellCommand('pkexec sh -c "echo ''ACTION==\"add|change\", SUBSYSTEM==\"powercap\", KERNEL==\"intel-rapl*\", RUN+=\"/bin/chmod o+r /sys/%p/energy_uj\"'' > ' + UdevFile + ' && udevadm control --reload-rules && udevadm trigger"');
    InitializeIntelPowerFixButton;
  end
  else if Response = mrNo then
  begin
    ExecuteShellCommand('pkexec chmod o+r /sys/class/powercap/intel-rapl:0/energy_uj');
    InitializeIntelPowerFixButton;
  end
  else
  begin
    ShowMessage(rsActionAborted);
  end;
end;

procedure Tgoverlayform.intervalTrackBarChange(Sender: TObject);
begin
   //Display new values and trackbar changes
  intervalvalueLabel.Caption:= FormatFloat('#0', intervalTrackbar.Position) + 'ms';
  StartAutoSaveTimer;
end;

procedure Tgoverlayform.logfolderBitBtnClick(Sender: TObject);
var
  selectedFolder: string;

  begin
    // Dialog to select folder
    with TSelectDirectoryDialog.Create(Self) do
    begin
      try
        // Configurations
        Title := 'Select folder for logs';


        // if folder is selected
        if Execute then
        begin
          // store path in variable
          selectedFolder := FileName;

          // display path in edit
          logfolderEdit.Text := selectedFolder;

        end;
      finally
        Free;
      end;
    end;
  end;





procedure Tgoverlayform.pcidevComboBoxChange(Sender: TObject);
begin
  // Bound in overlayunit.lfm, so WireAutoSaveEvents skips this combobox:
  // start the autosave here, like every other MangoHud control (#500)
  GenericControlChange(Sender);
end;

procedure Tgoverlayform.optversionComboBoxChange(Sender: TObject);
begin
  // Immediately refresh version labels in the Software Status card for the selected channel
  // and check for remote updates (suppressed for Custom Build)
  if Assigned(FOptiscalerUpdate) then
  begin
    FOptiscalerUpdate.UpdateCustomBuildUI;
    FOptiscalerUpdate.LoadVersionsFromFile;
    if optversionComboBox.ItemIndex <> 2 then
      FOptiscalerUpdate.CheckForUpdatesOnClick;
    RefreshOsStatusDots;
  end;
  if Assigned(FOptiScalerHelper) then
    TOptiScalerTabHelper(FOptiScalerHelper).ReflowOptiScalerTabNew(0);
  if optversionComboBox.ItemIndex = 2 then
    ShowToast(ntInfo, 'Custom build selected. Missing companion libraries are inherited from stable cache.', 4000);
  // Sync emufp8CheckBox enabled state with the current optversionComboBox selection
  fsrversionComboBoxChange(nil);
  // Persist channel selection (OPT_CHANNEL) to active profile's bgmod.conf
  StartAutoSaveTimer;
  if FActiveGameName <> '' then
    CopyOptiScalerGameFiles(GetGameConfigDir(FActiveGameName));
end;

procedure Tgoverlayform.fsrversionComboBoxChange(Sender: TObject);
begin
  // emufp8CheckBox is linked to TToggleSwitch (keep underlying checkbox hidden)
  emufp8CheckBox.Visible := False;
  emufp8CheckBox.Enabled := True;

  emufp8CheckBox.Caption := 'Force MLFG in RDNA3';
  emufp8CheckBox.Hint := 'Emulate FP8 to active MLFG';

  // forceFsr4Int8CheckBox is linked to TToggleSwitch (keep underlying checkbox hidden)
  if Assigned(forceFsr4Int8CheckBox) then
    forceFsr4Int8CheckBox.Visible := False;

  if (Sender <> nil) and not FLoadingConfig then
    StartAutoSaveTimer;
end;

procedure Tgoverlayform.preferredUpscalerComboBoxChange(Sender: TObject);
begin
  if (Sender <> nil) and not FLoadingConfig then
    StartAutoSaveTimer;
end;

procedure Tgoverlayform.loglevelComboBoxChange(Sender: TObject);
begin
  if (Sender <> nil) and not FLoadingConfig then
    StartAutoSaveTimer;
end;

procedure Tgoverlayform.filenameComboBoxChange(Sender: TObject);
var
  NewDll, ReshadeDll: string;
begin
  if FLoadingConfig then Exit;

  if Assigned(filenameComboBox) and (filenameComboBox.ItemIndex >= 0) and (filenameComboBox.ItemIndex < filenameComboBox.Items.Count) then
    NewDll := filenameComboBox.Items[filenameComboBox.ItemIndex]
  else
    Exit;

  if IsReshadeActive then
  begin
    ReshadeDll := GetReshadeProxyDll;
    if (ReshadeDll <> '') and SameText(NewDll, ReshadeDll) then
    begin
      filenameComboBox.ItemIndex := FPreviousFilenameIndex;
      if SameText(NewDll, 'dxgi.dll') then
        ShowToast(ntWarning, 'dxgi.dll is already in use by ReShade (DX11/DX12). We recommend using version.dll for OptiScaler.', 4000)
      else
        ShowToast(ntWarning, Format('Proxy DLL "%s" is already in use by ReShade. Choose a different Proxy DLL.', [NewDll]), 4000);
      Exit;
    end;
  end;

  FPreviousFilenameIndex := filenameComboBox.ItemIndex;
  SaveOptiScalerConfig(True);
  StartAutoSaveTimer;
end;

function Tgoverlayform.IsOptiScalerActive: Boolean;
begin
  Result := FNavToolEnabled[2] and
            TConfigManager.IsModuleEnabled(MODULE_UPSCALERS) and
            Assigned(noneUpscalerRadioButton) and
            not noneUpscalerRadioButton.Checked;
end;

function Tgoverlayform.GetOptiScalerProxyDll: string;
begin
  if Assigned(filenameComboBox) and (filenameComboBox.ItemIndex >= 0) and (filenameComboBox.ItemIndex < filenameComboBox.Items.Count) then
    Result := filenameComboBox.Items[filenameComboBox.ItemIndex]
  else
    Result := '';
end;

function Tgoverlayform.IsReshadeActive: Boolean;
begin
  Result := FNavToolEnabled[1] and
            TConfigManager.IsModuleEnabled(MODULE_POSTPROCESSING) and
            Assigned(FReshadeHelper) and
            (TReshadeTabHelper(FReshadeHelper).SelectedMethod = rmReshade);
end;

function Tgoverlayform.IsVkBasaltActive: Boolean;
var
  ConfPath: string;
  Ini: TIniFile;
begin
  if not FNavToolEnabled[1] then Exit(False);
  if Assigned(FReshadeHelper) then
    Result := TReshadeTabHelper(FReshadeHelper).SelectedMethod = rmVkBasalt
  else
  begin
    ConfPath := GetEffectiveConfigDir + 'bgmod.conf';
    Result := False;
    if FileExists(ConfPath) then
    begin
      Ini := TIniFile.Create(ConfPath);
      try
        Result := Ini.ReadString('Config', 'GOVERLAY_VKBASALT', '0') = '1';
      finally
        Ini.Free;
      end;
    end;
  end;
end;

function Tgoverlayform.IsVkPostActive: Boolean;
var
  ConfPath: string;
  Ini: TIniFile;
begin
  if not FNavToolEnabled[1] then Exit(False);
  if Assigned(FReshadeHelper) then
    Result := TReshadeTabHelper(FReshadeHelper).SelectedMethod = rmVkPost
  else
  begin
    ConfPath := GetEffectiveConfigDir + 'bgmod.conf';
    Result := False;
    if FileExists(ConfPath) then
    begin
      Ini := TIniFile.Create(ConfPath);
      try
        Result := Ini.ReadString('Config', 'GOVERLAY_VKPOST', '0') = '1';
      finally
        Ini.Free;
      end;
    end;
  end;
end;

function Tgoverlayform.IsVkSumiActive: Boolean;
var
  Positions: array[0..14] of Integer;
  i: Integer;
  DaltonizeActive, CompareActive: Boolean;
begin
  if Assigned(FVsMasterToggle) and (not FVsMasterToggle.Checked) then
    Exit(False);
  if (not FNavToolEnabled[1]) or (not TConfigManager.IsModuleEnabled(MODULE_VKSUMI)) then
    Exit(False);

  for i := 0 to 14 do
  begin
    if Assigned(FVsTrackbars[i]) then
      Positions[i] := FVsTrackbars[i].Position
    else
      Positions[i] := VKSUMI_DEFAULTS[i];
  end;
  DaltonizeActive := Assigned(FVsDaltonizeCombo) and (FVsDaltonizeCombo.ItemIndex > 0);
  CompareActive := Assigned(FVsCompareCB) and FVsCompareCB.Checked;

  Result := (not IsVkSumiAtDefaults(Positions)) or DaltonizeActive or CompareActive;
end;

function Tgoverlayform.IsLsfgActive: Boolean;
begin
  Result := FNavToolEnabled[2] and
            Assigned(FLosslessScalingHelper) and
            (TLosslessScalingTabHelper(FLosslessScalingHelper).GetInterpolationMethod = imLsfg);
end;

procedure Tgoverlayform.WarnIfVkSumiLsfgConflict;
var
  NowTick: QWord;
begin
  if FLoadingConfig or (GetEnvironmentVariable('GOVERLAY_TEST') = '1') then
    Exit;
  if not (IsVkSumiActive and IsLsfgActive) then
    Exit;

  NowTick := GetTickCount64;
  if (FLastVkSumiLsfgWarnTick > 0) and (NowTick - FLastVkSumiLsfgWarnTick < 3000) then
    Exit;
  FLastVkSumiLsfgWarnTick := NowTick;

  ShowToast(ntWarning,
    'vkSumi and lsfg-vk are incompatible when enabled together and may prevent Vulkan apps/PasCube from launching. Disable one of them.',
    5500);
end;

function Tgoverlayform.GetReshadeProxyDll: string;
begin
  if Assigned(FReshadeHelper) then
    Result := TReshadeTabHelper(FReshadeHelper).GetCurrentProxyDll
  else
    Result := '';
end;

procedure Tgoverlayform.plusSpeedButtonClick(Sender: TObject);
begin
   if COLUMNS = 0 then
     COLUMNS := StrToIntDef(columvalueLabel.Caption, 3);
   COLUMNS := COLUMNS+1;
   if COLUMNS >= 6 then
     COLUMNS:=6;

   columvalueLabel.Caption:=inttostr(COLUMNS);
   if Assigned(FMangoHelper) then TMangoHudUiHelper(FMangoHelper).UpdateColumnsIndicator;
   GenericControlChange(Sender);
end;

procedure Tgoverlayform.UpdateDockMenuItemsVisibility;
begin
  // Menu items: "Save options" and "Load config" (when available) come first, followed by "Open config folder" and "Open log folder"
  openConfigFileMenuItem.Caption := 'Open config folder';
  openLogFileMenuItem.Caption := 'Open log folder';
  openConfigFileMenuItem.Visible := True;
  openLogFileMenuItem.Visible := True;

  // "lsfg-vk Migration Assistant" is visible directly below "Open log folder" when on the Lossless Scaling tab and lsfg-vk is selected
  lsfgMigrationMenuItem.Visible := (goverlayPageControl.ActivePage = losslessScalingTabSheet) and
    Assigned(FLosslessScalingHelper) and
    (TLosslessScalingTabHelper(FLosslessScalingHelper).InterpolationMethod = imLsfg);

  if Assigned(FTargetExeMenuItem) then
  begin
    FTargetExeMenuItem.Visible := (goverlayPageControl.ActivePage = losslessScalingTabSheet) and
      (FActiveGameName <> '') and
      Assigned(FLosslessScalingHelper) and
      (TLosslessScalingTabHelper(FLosslessScalingHelper).InterpolationMethod in [imLsfg, imMako]);
    if FTargetExeMenuItem.Visible then
      FTargetExeMenuItem.Caption := TLosslessScalingTabHelper(FLosslessScalingHelper).GetTargetExeMenuCaption;
  end;

  // Control menu item visibility based on active tab
  if (goverlayPageControl.ActivePage = vkbasaltTabSheet) or
     (goverlayPageControl.ActivePage = vksumiTabSheet) or
     (goverlayPageControl.ActivePage = reshadeTabSheet) then
  begin
    // vkBasalt tab: show save options and save as, hide MangoHud-specific items
    loadconfigMenuItem.Visible := True;
    saveoptionsItem.Visible := True;
    saveasMenuItem.Visible := True;
    deckpreset1MenuItem.Visible := False;
    deckpreset2MenuItem.Visible := False;
    deckpreset3MenuItem.Visible := False;
    deckpreset4MenuItem.Visible := False;
    blacklistMenuItem.Visible := False;
  end
  else if (goverlayPageControl.ActivePage = optiscalerTabSheet) or
          (goverlayPageControl.ActivePage = losslessScalingTabSheet) or
          (Assigned(frameLimiterTabSheet) and (goverlayPageControl.ActivePage = frameLimiterTabSheet)) or
          (goverlayPageControl.ActivePage = tweaksTabSheet) or
          (goverlayPageControl.ActivePage = launchArgsTabSheet) then
  begin
    // OptiScaler, Lossless Scaling, and Tweaks tabs: hide Save options/Load config, show Config folder, Log folder, and global enable
    loadconfigMenuItem.Visible := False;
    saveoptionsItem.Visible := False;
    saveasMenuItem.Visible := False;
    deckpreset1MenuItem.Visible := False;
    deckpreset2MenuItem.Visible := False;
    deckpreset3MenuItem.Visible := False;
    deckpreset4MenuItem.Visible := False;
    blacklistMenuItem.Visible := False;
  end
  else
  begin
    // MangoHud tab: show all options
    loadconfigMenuItem.Visible := True;
    saveoptionsItem.Visible := True;
    saveasMenuItem.Visible := True;
    deckpreset1MenuItem.Visible := True;
    deckpreset2MenuItem.Visible := True;
    deckpreset3MenuItem.Visible := True;
    deckpreset4MenuItem.Visible := True;
    blacklistMenuItem.Visible := True;
  end;

  if Assigned(cloneGlobalDockMenuItem) then
    cloneGlobalDockMenuItem.Visible := (FActiveGameName <> '');

  if Assigned(FUserThemesFolderMenuItem) then
    FUserThemesFolderMenuItem.Visible :=
      (goverlayPageControl.ActivePage = nextPresetTabSheet) or
      (goverlayPageControl.ActivePage = nextDesignerTabSheet) or
      (goverlayPageControl.ActivePage = nextSettingsTabSheet);
end;

procedure Tgoverlayform.popupBitBtnClick(Sender: TObject);
begin
  UpdateDockMenuItemsVisibility;
  popsaveMenu.PopUp;
end;


procedure Tgoverlayform.SaveTweaksConfig;
begin
  TTweaksMD3Helper(FTweaksHelper).SaveTweaksConfig;
end;

procedure Tgoverlayform.SaveOptiScalerConfig(ASilent: Boolean);
begin
  TOptiScalerTabHelper(FOptiScalerHelper).SaveOptiScalerConfig(ASilent);
end;

procedure Tgoverlayform.SaveVkSumiConfig;
var
  Settings: TVkSumiSettings;
  ErrMsg: string;
  i: Integer;
begin
  EnsureActiveGameProfilePromoted;
  Settings.SumiFolder := VKSUMIFOLDER;
  Settings.SumiCfgFile := VKSUMICFGFILE;
  Settings.Version := GVERSION;
  Settings.Channel := GCHANNEL;
  if Assigned(FVsMasterToggle) then
  begin
    if Assigned(FVsEnabledCB) then
      FVsEnabledCB.Checked := FVsMasterToggle.Checked;
    Settings.Enabled := FVsMasterToggle.Checked;
  end
  else
  begin
    if Assigned(FVsEnabledCB) then
      FVsEnabledCB.Checked := True;
    Settings.Enabled := True;
  end;

  if Assigned(FVsToggleEdit) and (Trim(FVsToggleEdit.Text) <> '') then
    Settings.ToggleKeys := FVsToggleEdit.Text
  else
    Settings.ToggleKeys := 'Shift_R+F9';

  for i := 0 to 14 do
  begin
    if Assigned(FVsTrackbars[i]) then
      Settings.TrackbarPositions[i] := FVsTrackbars[i].Position
    else
      Settings.TrackbarPositions[i] := 100;
  end;
  if Assigned(FVsCompareCB) then
    Settings.Compare := FVsCompareCB.Checked
  else
    Settings.Compare := False;

  if Assigned(FVsDaltonizeCombo) and (FVsDaltonizeCombo.ItemIndex >= 0) then
    Settings.Daltonize := FVsDaltonizeCombo.ItemIndex
  else
    Settings.Daltonize := 0;

  Settings.ActiveGameName := FActiveGameName;

  if not overlay_config.SaveVkSumiConfig(Settings, ErrMsg) then
  begin
    if ErrMsg <> '' then
      ShowMessage(ErrMsg);
    Exit;
  end;

  // In game-specific mode: inject VKSUMI_CONFIG_FILE into the game bgmod
  // so the launcher can locate the per-game config at runtime.
  if FActiveGameName <> '' then
    PatchGameFGModConfigPath(
      GetGameConfigDir(FActiveGameName) + 'bgmod',
      'VKSUMI_CONFIG_FILE',
      VKSUMICFGFILE);

  // SendNotification('vkSumi', 'Configuration saved to ' + VKSUMICFGFILE, GetIconFile);

  notificationLabel.Visible := False;
  FLaunchCommand := GetLaunchCommand;
  commandPaintBox.Invalidate;
end;

procedure Tgoverlayform.LoadVkSumiConfig;
var
  Settings: TVkSumiSettings;
  i: Integer;
begin
  FLoadingConfig := True;
  try
    if Assigned(FVsEnabledCB) then
      FVsEnabledCB.Checked := True;

    if Assigned(FVsToggleEdit) then
      FVsToggleEdit.Text := 'Home';

    if Assigned(FVsToggleCaptureBtn) then
      FVsToggleCaptureBtn.Caption := '⌨ Home';

    for i := 0 to 14 do
    begin
      if Assigned(FVsTrackbars[i]) then
        FVsTrackbars[i].Position := 0;
    end;

    if not overlay_config.LoadVkSumiConfig(VKSUMICFGFILE, Settings) then
      Exit;

    if Assigned(FVsEnabledCB) then
      FVsEnabledCB.Checked := Settings.Enabled;

    if Assigned(FVsToggleEdit) then
      FVsToggleEdit.Text := Settings.ToggleKeys;

    if Assigned(FVsToggleCaptureBtn) and Assigned(FVsToggleEdit) then
      FVsToggleCaptureBtn.Caption := '⌨ ' + FVsToggleEdit.Text;

    if Assigned(FVsCompareCB) then
      FVsCompareCB.Checked := Settings.Compare;
    if Assigned(FVsCompareToggle) and Assigned(FVsCompareCB) then
      TToggleSwitch(FVsCompareToggle).Checked := FVsCompareCB.Checked;

    if Assigned(FVsDaltonizeCombo) then
      FVsDaltonizeCombo.ItemIndex := Settings.Daltonize;

    for i := 0 to 14 do
    begin
      if Assigned(FVsTrackbars[i]) then
        FVsTrackbars[i].Position := Settings.TrackbarPositions[i];
    end;
  finally
    FLoadingConfig := False;
  end;
  SyncVkSumiMasterToggle;
end;

procedure Tgoverlayform.VsRestoreBtnClick(Sender: TObject);
begin
  TVkBasaltTabHelper(FBasaltHelper).VsRestoreBtnClick(Sender);
end;

procedure Tgoverlayform.VsCompareToggleChange(Sender: TObject);
begin
  if not FLoadingConfig then
    SaveVkSumiConfig;
end;

procedure Tgoverlayform.VsDaltonizeComboChange(Sender: TObject);
begin
  if not FLoadingConfig then
    SaveVkSumiConfig;
end;

procedure Tgoverlayform.VkRestoreBtnClick(Sender: TObject);
begin
  if Assigned(FBasaltHelper) then
    TVkBasaltTabHelper(FBasaltHelper).VkRestoreBtnClick(Sender);
end;

procedure Tgoverlayform.VkLutBrowseBtnClick(Sender: TObject);
begin
  if Assigned(FBasaltHelper) then
    TVkBasaltTabHelper(FBasaltHelper).VkLutBrowseBtnClick(Sender);
end;

procedure Tgoverlayform.VkLutClearBtnClick(Sender: TObject);
begin
  if Assigned(FBasaltHelper) then
    TVkBasaltTabHelper(FBasaltHelper).VkLutClearBtnClick(Sender);
end;

procedure Tgoverlayform.SaveVkBasaltConfig;
var
  Settings: TVkBasaltSettings;
  ErrMsg: string;
begin
  EnsureActiveGameProfilePromoted;
  if VKBASALTFOLDER = '' then
  begin
    ShowMessage(rsVkBasaltDirMissing);
    Exit;
  end;

  Settings.BasaltFolder := VKBASALTFOLDER;
  Settings.BasaltCfgFile := VKBASALTCFGFILE;
  Settings.Version := GVERSION;
  Settings.Channel := GCHANNEL;
  Settings.ToggleKey := vkbtogglekeyCombobox.Text;
  Settings.CasPosition := casTrackBar.Position;
  Settings.FxaaPosition := fxaatrackbar.Position;
  Settings.SmaaPosition := smaatrackbar.Position;
  Settings.DlsPosition := dlstrackbar.Position;
  Settings.ReshadeEffects := acteffectsListbox.Items;
  Settings.PipelineEffects := FPipelineEffects;
  Settings.ActiveGameName := FActiveGameName;
  if Assigned(FVkLutPathEdit) then
    Settings.LutFile := FVkLutPathEdit.Text
  else
    Settings.LutFile := '';
  Settings.LutEnabled := (Trim(Settings.LutFile) <> '') and
    (Assigned(FPipelineEffects) and (FPipelineEffects.IndexOf('lut') >= 0));

  if not overlay_config.SaveVkBasaltConfig(Settings, ErrMsg) then
  begin
    if ErrMsg <> '' then
      ShowMessage(ErrMsg);
    Exit;
  end;

  // In game-specific mode: inject VKBASALT_CONFIG_FILE into the game bgmod
  if FActiveGameName <> '' then
    PatchGameFGModConfigPath(
      GetGameConfigDir(FActiveGameName) + 'bgmod',
      'VKBASALT_CONFIG_FILE',
      VKBASALTCFGFILE);

  // SendNotification('vkBasalt', 'configuration saved', GetIconFile);

  notificationLabel.Visible := False;
  FLaunchCommand := GetLaunchCommand;
  commandPaintBox.Invalidate;
end;

procedure Tgoverlayform.saveBitBtnClick(Sender: TObject);
begin
  if IsActivePageMangoHudNext then
  begin
    if Assigned(FMangoHudNextUi) then
      FMangoHudNextUi.SaveConfig;
    notificationLabel.Visible := False;
    FLaunchCommand := GetLaunchCommand;
    commandPaintBox.Invalidate;
    Exit;
  end;

  EnsureActiveGameProfilePromoted;
  // ################### SAVE TWEAKS TAB SETTINGS
  if (goverlayPageControl.ActivePage = tweaksTabSheet) or (goverlayPageControl.ActivePage = launchArgsTabSheet) then
  begin
    SaveTweaksConfig;
    Exit;
  end;

  // ################### SAVE OPTISCALER SETTINGS
  if goverlayPageControl.ActivePage = optiscalerTabSheet then
  begin
    SaveOptiScalerConfig;
    Exit;
  end;

  // ################### SAVE LOSSLESS SCALING SETTINGS
  if (goverlayPageControl.ActivePage = losslessScalingTabSheet) and Assigned(FLosslessScalingHelper) then
  begin
    TLosslessScalingTabHelper(FLosslessScalingHelper).SaveLosslessConfig;
    Exit;
  end;

  // ################### SAVE RESHADE SETTINGS
  if (goverlayPageControl.ActivePage = reshadeTabSheet) and Assigned(FReshadeHelper) then
  begin
    TReshadeTabHelper(FReshadeHelper).SaveConfig;
    notificationLabel.Visible := False;
    FLaunchCommand := GetLaunchCommand;
    commandPaintBox.Invalidate;
    Exit;
  end;

  // ################### SAVE MANGOHUD

   if (goverlayPageControl.ActivePage <> vkbasaltTabSheet) and
      (goverlayPageControl.ActivePage <> vksumiTabSheet) and
      (goverlayPageControl.ActivePage <> reshadeTabSheet) then
   begin


  // Save MangoHud configuration
    SaveMangoHudConfig;

  // Popup a notification
    // SendNotification('MangoHud', 'Configuration saved', GetIconFile);

    notificationLabel.Visible := False;
    FLaunchCommand := GetLaunchCommand;
    commandPaintBox.Invalidate;

    //########################################### SAVE BLACKLIST
    // The blacklist is always applied to the global MangoHud.conf (it filters
    // process names system-wide). SyncBlacklistToMangoHud resolves blacklist.conf
    // through TConfigManager so MANGOHUDCFGFILE can keep pointing to the
    // game-specific path when in game mode.
    SyncBlacklistToMangoHud;

end;  //  ################### END - SAVE MANGOHUD




    // ################### START - SAVE VKBASALT
    if goverlayPageControl.ActivePage = vkbasaltTabSheet then
    begin
      SaveVkBasaltConfig;
      Exit;
    end;

    // ################### START - SAVE VKSUMI
    if goverlayPageControl.ActivePage = vksumiTabSheet then
    begin
      SaveVkSumiConfig;
      Exit;
    end;

    // ################### START - SAVE FRAME LIMITER (VKNEMU)
    if Assigned(frameLimiterTabSheet) and (goverlayPageControl.ActivePage = frameLimiterTabSheet) then
    begin
      SaveVkNemuConfig;
      LoadGameToggleStates;
      Exit;
    end;

end; // ########################################      end save button click       ###############################################################################

function Tgoverlayform.GetActiveTabConfigFile: string;
var
  ConfigDir: string;
  IsLsfg: Boolean;
begin
  Result := '';
  ConfigDir := IncludeTrailingPathDelimiter(GetEffectiveConfigDir);

  if (goverlayPageControl.ActivePage = presetTabSheet) or
     (goverlayPageControl.ActivePage = visualTabSheet) or
     (goverlayPageControl.ActivePage = performanceTabSheet) or
     (goverlayPageControl.ActivePage = metricsTabSheet) or
     (goverlayPageControl.ActivePage = extrasTabSheet) then
  begin
    Result := MANGOHUDCFGFILE;
    if (Result = '') or not FileExists(Result) then
    begin
      saveBitBtnClick(nil);
      Result := MANGOHUDCFGFILE;
    end;
  end
  else if goverlayPageControl.ActivePage = vkbasaltTabSheet then
  begin
    Result := VKBASALTCFGFILE;
    if (Result = '') or not FileExists(Result) then
    begin
      saveBitBtnClick(nil);
      Result := VKBASALTCFGFILE;
    end;
  end
  else if goverlayPageControl.ActivePage = vksumiTabSheet then
  begin
    Result := VKSUMICFGFILE;
    if (Result = '') or not FileExists(Result) then
    begin
      SaveVkSumiConfig;
      Result := VKSUMICFGFILE;
    end;
  end
  else if goverlayPageControl.ActivePage = optiscalerTabSheet then
  begin
    Result := ConfigDir + 'OptiScaler.ini';
    if not FileExists(Result) then
      SaveOptiScalerConfig(True);
  end
  else if goverlayPageControl.ActivePage = losslessScalingTabSheet then
  begin
    if Assigned(FLosslessScalingHelper) then
      TLosslessScalingTabHelper(FLosslessScalingHelper).SaveLosslessConfig;

    IsLsfg := False;
    if Assigned(FLosslessScalingHelper) then
    begin
      if TLosslessScalingTabHelper(FLosslessScalingHelper).InterpolationMethod = imLsfg then
        IsLsfg := True
      else if (TLosslessScalingTabHelper(FLosslessScalingHelper).InterpolationMethod = imNone) and
              FileExists(ConfigDir + 'lsfg.toml') and not FileExists(ConfigDir + 'conf.toml') then
        IsLsfg := True;
    end;

    if IsLsfg then
    begin
      Result := ConfigDir + 'conf.toml';
      if not FileExists(Result) and Assigned(FLosslessScalingHelper) then
        Result := TLosslessScalingTabHelper(FLosslessScalingHelper).WriteLsfgTomlConfig(GetGameConfigDir(FActiveGameName));
      if (Result = '') or not FileExists(Result) then
      begin
        if FileExists(ConfigDir + 'lsfg.toml') then
          Result := ConfigDir + 'lsfg.toml'
        else
          Result := ConfigDir + 'conf.toml';
      end;
    end
    else
    begin
      Result := ConfigDir + 'conf.toml';
      if not FileExists(Result) and Assigned(FLosslessScalingHelper) then
        Result := TLosslessScalingTabHelper(FLosslessScalingHelper).WriteMakoTomlConfig(GetGameConfigDir(FActiveGameName));
      if (Result = '') or not FileExists(Result) then
        Result := ConfigDir + 'conf.toml';
    end;
  end
  else if (goverlayPageControl.ActivePage = tweaksTabSheet) or (goverlayPageControl.ActivePage = launchArgsTabSheet) then
  begin
    Result := ConfigDir + 'bgmod.conf';
    if not FileExists(Result) then
      SaveTweaksConfig;
  end;
end;

function Tgoverlayform.GetActiveTabLogFile: string;
var
  LogDir, ConfigDir: string;
  IsLsfg: Boolean;
begin
  LogDir := GetGameLogDir(FActiveGameName);
  ConfigDir := IncludeTrailingPathDelimiter(GetGameConfigDir(FActiveGameName));
  Result := '';

  if (goverlayPageControl.ActivePage = presetTabSheet) or
     (goverlayPageControl.ActivePage = visualTabSheet) or
     (goverlayPageControl.ActivePage = performanceTabSheet) or
     (goverlayPageControl.ActivePage = metricsTabSheet) or
     (goverlayPageControl.ActivePage = extrasTabSheet) then
  begin
    Result := LogDir + 'mangohud.log';
  end
  else if goverlayPageControl.ActivePage = vkbasaltTabSheet then
    Result := LogDir + 'vkbasalt.log'
  else if goverlayPageControl.ActivePage = vksumiTabSheet then
    Result := LogDir + 'vksumi.log'
  else if goverlayPageControl.ActivePage = optiscalerTabSheet then
  begin
    if Assigned(helixsrRadioButton) and helixsrRadioButton.Checked then
    begin
      Result := LogDir + 'helixsr.log';
      if not FileExists(Result) and (FActiveGameName <> '') then
      begin
        if FileExists(LogDir + 'optiscaler.log') then
          Result := LogDir + 'optiscaler.log';
      end;
    end
    else if Assigned(dlssenablerRadioButton) and dlssenablerRadioButton.Checked then
    begin
      Result := LogDir + 'dlss-enabler.log';
      if not FileExists(Result) and (FActiveGameName <> '') then
      begin
        if FileExists(LogDir + 'fakenvapi.log') then
          Result := LogDir + 'fakenvapi.log';
      end;
    end
    else
    begin
      Result := LogDir + 'optiscaler.log';
      if not FileExists(Result) and (FActiveGameName <> '') then
      begin
        if FileExists(ConfigDir + 'OptiScaler.log') then
          Result := ConfigDir + 'OptiScaler.log';
      end;
    end;
  end
  else if goverlayPageControl.ActivePage = losslessScalingTabSheet then
  begin
    IsLsfg := False;
    if Assigned(FLosslessScalingHelper) then
    begin
      if TLosslessScalingTabHelper(FLosslessScalingHelper).InterpolationMethod = imLsfg then
        IsLsfg := True
      else if (TLosslessScalingTabHelper(FLosslessScalingHelper).InterpolationMethod = imNone) and
              FileExists(LogDir + 'lsfg.log') and not FileExists(LogDir + 'mako.log') then
        IsLsfg := True;
    end;

    if Assigned(FLosslessScalingHelper) and
       (TLosslessScalingTabHelper(FLosslessScalingHelper).InterpolationMethod = imAfmf) then
      Result := LogDir + 'afmf.log'
    else if IsLsfg then
      Result := LogDir + 'lsfg.log'
    else
      Result := LogDir + 'mako.log';
  end
  else if goverlayPageControl.ActivePage = reshadeTabSheet then
    Result := LogDir + 'reshade.log'
  else if (goverlayPageControl.ActivePage = tweaksTabSheet) or (goverlayPageControl.ActivePage = launchArgsTabSheet) then
    Result := LogDir + 'bgmod.log'
  else
    Result := LogDir + 'bgmod.log';
end;

procedure Tgoverlayform.openConfigFileMenuItemClick(Sender: TObject);
var
  TargetFile: string;
  TargetDir: string;
begin
  TargetFile := GetActiveTabConfigFile;

  if TargetFile <> '' then
    TargetDir := ExtractFilePath(TargetFile)
  else
    TargetDir := GetGameConfigDir(FActiveGameName);

  if TargetDir <> '' then
  begin
    if not DirectoryExists(TargetDir) then
      ForceDirectories(TargetDir);
    ExecuteShellCommand('xdg-open ' + QuotedStr(TargetDir) + ' &');
  end;
end;

procedure Tgoverlayform.openLogFileMenuItemClick(Sender: TObject);
var
  TargetDir: string;
begin
  TargetDir := GetGameLogDir(FActiveGameName);

  if TargetDir <> '' then
  begin
    if not DirectoryExists(TargetDir) then
      ForceDirectories(TargetDir);
    ExecuteShellCommand('xdg-open ' + QuotedStr(TargetDir) + ' &');
  end;
end;

procedure Tgoverlayform.lsfgMigrationMenuItemClick(Sender: TObject);
begin
  ShowLsfgMigrationDialog(Self, FLosslessScalingHelper);
end;

procedure Tgoverlayform.UserThemesFolderMenuItemClick(Sender: TObject);
begin
  if Assigned(FMangoHudNextUi) then
    FMangoHudNextUi.OpenUserThemesFolder;
end;

procedure Tgoverlayform.TargetExeMenuItemClick(Sender: TObject);
var
  Helper: TLosslessScalingTabHelper;
  ManualExe, InitDir: string;
  Choice: TModalResult;
  OpenDlg: TOpenDialog;
begin
  if (FActiveGameName = '') or not Assigned(FLosslessScalingHelper) then Exit;
  Helper := TLosslessScalingTabHelper(FLosslessScalingHelper);
  ManualExe := Helper.GetManualTargetExe;

  if ManualExe <> '' then
  begin
    Choice := QuestionDlg(
      'Target executable',
      'Current manual executable:' + LineEnding + ManualExe,
      mtConfirmation,
      [mrYes, 'Select executable...', mrNo, 'Reset to auto', mrCancel, 'Cancel'],
      0
    );
    if Choice = mrNo then
    begin
      Helper.SetManualTargetExe('');
      UpdateDockMenuItemsVisibility;
      ShowToast(ntInfo, 'Target executable reset to automatic detection', 2500);
      Exit;
    end;
    if Choice <> mrYes then Exit;
  end;

  OpenDlg := TOpenDialog.Create(Self);
  try
    OpenDlg.Title := 'Select target executable';
    OpenDlg.Filter := 'All files (*)|*';

    InitDir := '';
    if (ManualExe <> '') and DirectoryExists(ExtractFileDir(ManualExe)) then
      InitDir := ExtractFileDir(ManualExe)
    else if (FActiveGamePath <> '') and DirectoryExists(FActiveGamePath) then
      InitDir := FActiveGamePath
    else if (FActiveGamePath <> '') and FileExists(FActiveGamePath) and DirectoryExists(ExtractFileDir(FActiveGamePath)) then
      InitDir := ExtractFileDir(FActiveGamePath);

    if InitDir <> '' then
      OpenDlg.InitialDir := InitDir;

    if OpenDlg.Execute then
    begin
      Helper.SetManualTargetExe(OpenDlg.FileName);
      UpdateDockMenuItemsVisibility;
      ShowToast(ntSuccess, 'Target executable set to ' + ExtractFileName(OpenDlg.FileName), 2500);
    end;
  finally
    OpenDlg.Free;
  end;
end;

procedure Tgoverlayform.loadconfigMenuItemClick(Sender: TObject);
var
  OpenDlg: TOpenDialog;
  SelectedFile: string;
  TargetFile: string;
  ToolName: string;
  ConfigLines: TStringList;
begin
  if (goverlayPageControl.ActivePage <> vkbasaltTabSheet) and
     (goverlayPageControl.ActivePage <> vksumiTabSheet) then
  begin
    LoadMangoHudConfigDialog;
    Exit;
  end;

  OpenDlg := TOpenDialog.Create(Self);
  try
    OpenDlg.Filter := 'Configuration files (*.conf)|*.conf|All files (*.*)|*.*';

    if (goverlayPageControl.ActivePage = vkbasaltTabSheet) then
    begin
      OpenDlg.Title := 'Select vkBasalt configuration file (*.conf)';
      ToolName := 'vkBasalt';
      TargetFile := VKBASALTCFGFILE;
    end
    else
    begin
      OpenDlg.Title := 'Select vkSumi configuration file (*.conf)';
      ToolName := 'vkSumi';
      TargetFile := VKSUMICFGFILE;
    end;

    if OpenDlg.Execute then
    begin
      SelectedFile := OpenDlg.FileName;
      if FileExists(SelectedFile) and (TargetFile <> '') then
      begin
        ConfigLines := TStringList.Create;
        try
          ConfigLines.LoadFromFile(SelectedFile);
          ConfigLines.SaveToFile(TargetFile);
        finally
          ConfigLines.Free;
        end;

        if (goverlayPageControl.ActivePage = vkbasaltTabSheet) then
          LoadVkBasaltConfig
        else
          LoadVkSumiConfig;

        SendNotification('Goverlay', ToolName + ' configuration loaded successfully', GetIconFile);
      end;
    end;
  finally
    OpenDlg.Free;
  end;
end;

procedure Tgoverlayform.saveasMenuItemClick(Sender: TObject);
var
  SelectedDirectory: string;
  DestinationFile: string;
begin
  if (goverlayPageControl.ActivePage <> vkbasaltTabSheet) then
  begin
    SaveMangoHudConfigDialog;
    Exit;
  end;

  // Show directory selection dialog for vkBasalt
  with TSelectDirectoryDialog.Create(Self) do
  begin
    try
      Title := 'Select directory to save configuration file';

      if Execute then
      begin
        SelectedDirectory := FileName;
        DestinationFile := IncludeTrailingPathDelimiter(SelectedDirectory) + 'vkBasalt.conf';
        SaveVkBasaltConfig;
        if FileExists(VKBASALTCFGFILE) then
        begin
          ExecuteShellCommand('cp ' + QuotedStr(VKBASALTCFGFILE) + ' ' + QuotedStr(DestinationFile));
          SendNotification('vkBasalt', 'Configuration exported to: ' + DestinationFile, GetIconFile);
        end
        else
          ShowMessage(rsVkBasaltDirMissing);
      end;
    finally
      Free;
    end;
  end;
end;

procedure Tgoverlayform.smaaTrackBarChange(Sender: TObject);
begin
  smaavaluelabel.Caption := inttostr(smaaTrackbar.Position);
  if Assigned(FVkSmaaValLbl) then FVkSmaaValLbl.Caption := smaavaluelabel.Caption;
  if not FLoadingConfig and Assigned(FBasaltHelper) then
  begin
    if smaaTrackBar.Position > 0 then
      TVkBasaltTabHelper(FBasaltHelper).AddEffectToPipeline('smaa')
    else
      TVkBasaltTabHelper(FBasaltHelper).RemoveEffectFromPipeline('smaa');
  end;
  StartAutoSaveTimer;
end;




procedure Tgoverlayform.subBitBtnClick(Sender: TObject);
  var
  i, idx, removed: Integer;

  function AnySelected(LB: TListBox): Boolean;
  var
    j: Integer;
  begin
    if LB.MultiSelect then
    begin
      for j := 0 to LB.Items.Count - 1 do
        if LB.Selected[j] then Exit(True);
      Result := False;
    end
    else
      Result := LB.ItemIndex >= 0;
  end;

begin
  if acteffectsListbox.Items.Count = 0 then
  begin
    ShowMessage(rsEffectNoneActive);
    Exit;
  end;

  if not AnySelected(acteffectsListbox) then
  begin
    ShowMessage(rsEffectSelectToRemove);
    Exit;
  end;

  removed := 0;

  if acteffectsListbox.MultiSelect then
  begin
    // Remove last to first
    acteffectsListbox.Items.BeginUpdate;
    try
      for i := acteffectsListbox.Items.Count - 1 downto 0 do
        if acteffectsListbox.Selected[i] then
        begin
          acteffectsListbox.Items.Delete(i);
          Inc(removed);
        end;
    finally
      acteffectsListbox.Items.EndUpdate;
    end;
    // clean selection
    acteffectsListbox.ItemIndex := -1;
  end
  else
  begin
    idx := acteffectsListbox.ItemIndex;
    acteffectsListbox.Items.Delete(idx);
    Inc(removed);
    // Select next neighbor item if exists
    if acteffectsListbox.Items.Count > 0 then
    begin
      if idx >= acteffectsListbox.Items.Count then
        idx := acteffectsListbox.Items.Count - 1;
      acteffectsListbox.ItemIndex := idx;
    end
    else
      acteffectsListbox.ItemIndex := -1;
  end;

  TriggerAutoSave;
end;

procedure Tgoverlayform.settingsSpeedButtonClick(Sender: TObject);
begin
  settingsMenu.PopUp;
end;

procedure Tgoverlayform.themeMenuItemClick(Sender: TObject);
var
  NewTheme: TThemeMode;
begin
  // Toggle between themes
  NewTheme := ToggleTheme(Self);

  // Update settings menu theme item caption
  if NewTheme = tmLight then
    themeMenuItem.Caption := 'Switch to Dark theme'
  else
    themeMenuItem.Caption := 'Switch to Light theme';

  // Restore nav rail colors (theme engine overwrites the dynamic panels)
  RestoreNavRailColors;

  // Apply per-control theme overrides for dynamically created controls
  ApplyCustomEnvTheme;

  if Assigned(FGameProfilePill) then
    FGameProfilePill.RefreshTheme;
  if Assigned(FMangoHudEnginePill) then
    FMangoHudEnginePill.RefreshTheme;
  UpdateGlobalUpdateBannerTheme;
  if Assigned(FMangoHudNextUi) then
    FMangoHudNextUi.ApplyTheme;
  if Assigned(FGameHubHelper) then
    TGameHubHelper(FGameHubHelper).ApplyTheme;
  if Assigned(FGamesHelper) then
    TGamesTabHelper(FGamesHelper).ApplyTheme;
  ApplyFrameLimiterTheme;

  // Re-apply transparent Qt stylesheet to status bar (theme change overrides it)
  TQtWidget(statusBar.Handle).StyleSheet :=
    'QStatusBar {' +
    '  background: transparent;' +
    '  border: none;' +
    '  color: rgba(255,255,255,140);' +
    '}';
end;

procedure Tgoverlayform.transpTrackBarChange(Sender: TObject);
begin
  //Display new values and trackbar changes
  alphavalueLabel.Caption:= FormatFloat('#0.0', transpTrackbar.Position/10);
  StartAutoSaveTimer;
end;

procedure Tgoverlayform.SaveMangoHudPreset(PresetNumber: Integer);
var
  ConfigLines: TStringList;
  ConfigDir, PresetsFilePath: string;
  PresetHeader: string;
  ExistingLines: TStringList;
  i: Integer;
  CurrentPresetNumber: Integer;
  InPresetSection: Boolean;
  PresetAlreadyExists: Boolean;
begin
  // Use XDG-compliant path with proper Flatpak support (HOST_XDG_CONFIG_HOME)
  ConfigDir := GetMangoHudConfigDir();
  PresetsFilePath := ConfigDir + '/presets.conf';

  // Create directory if it doesn't exist (use CreateHostDirectory for Flatpak compatibility)
  if not DirectoryExists(ConfigDir) then
    CreateHostDirectory(ConfigDir);

  ConfigLines := TStringList.Create;
  try
    // Generate current configuration using SaveMangoHudConfig logic
    // We'll reuse the same logic but save to a different file

    // First, call SaveMangoHudConfig to generate the configuration
    SaveMangoHudConfig;

    // Read the generated MangoHud.conf to get current settings
    ConfigLines.LoadFromFile(ConfigDir + '/MangoHud.conf');

    // Now we need to check if presets.conf exists and if this preset already exists
    PresetAlreadyExists := False;

    if FileExists(PresetsFilePath) then
    begin
      ExistingLines := TStringList.Create;
      try
        ExistingLines.LoadFromFile(PresetsFilePath);

        // Check if this preset number already exists
        for i := 0 to ExistingLines.Count - 1 do
        begin
          if Trim(ExistingLines[i]) = '[preset ' + IntToStr(PresetNumber) + ']' then
          begin
            PresetAlreadyExists := True;
            Break;
          end;
        end;

        if PresetAlreadyExists then
        begin
          // Remove existing preset section
          InPresetSection := False;
          i := 0;
          while i < ExistingLines.Count do
          begin
            if Trim(ExistingLines[i]) = '[preset ' + IntToStr(PresetNumber) + ']' then
            begin
              InPresetSection := True;
              ExistingLines.Delete(i);
              Continue;
            end;

            if InPresetSection then
            begin
              // Check if we hit another preset section
              if (Length(Trim(ExistingLines[i])) > 0) and
                 (Trim(ExistingLines[i])[1] = '[') and
                 (Pos('[preset ', Trim(ExistingLines[i])) = 1) then
              begin
                InPresetSection := False;
              end
              else
              begin
                ExistingLines.Delete(i);
                Continue;
              end;
            end;

            Inc(i);
          end;

          // Save existing lines (without the old preset)
          ExistingLines.SaveToFile(PresetsFilePath);
        end;

      finally
        ExistingLines.Free;
      end;
    end;

    // Prepare the preset content to append
    PresetHeader := '[preset ' + IntToStr(PresetNumber) + ']';

    // Create new preset content
    ExistingLines := TStringList.Create;
    try
      if FileExists(PresetsFilePath) then
        ExistingLines.LoadFromFile(PresetsFilePath);

      // Add blank line before new preset if file is not empty
      if ExistingLines.Count > 0 then
        ExistingLines.Add('');

      // Add preset header
      ExistingLines.Add(PresetHeader);

      // Add all configuration lines from ConfigLines
      for i := 0 to ConfigLines.Count - 1 do
        ExistingLines.Add(ConfigLines[i]);

      // Save the complete file
      ExistingLines.SaveToFile(PresetsFilePath);

      // Send notification via D-Bus
      SendNotification('Goverlay', 'Steam Deck Preset ' + IntToStr(PresetNumber) + ' saved successfully!');

    finally
      ExistingLines.Free;
    end;

  finally
    ConfigLines.Free;
  end;
end;

procedure Tgoverlayform.deckpreset1MenuItemClick(Sender: TObject);
begin
  SaveMangoHudPreset(1);
end;

procedure Tgoverlayform.deckpreset2MenuItemClick(Sender: TObject);
begin
  SaveMangoHudPreset(2);
end;

procedure Tgoverlayform.deckpreset3MenuItemClick(Sender: TObject);
begin
  SaveMangoHudPreset(3);
end;

procedure Tgoverlayform.deckpreset4MenuItemClick(Sender: TObject);
begin
  SaveMangoHudPreset(4);
end;

// Remove MANGOHUD=1 from fgmod file
procedure Tgoverlayform.RemoveMangoHudFromFGMod;
var
  ConfigPath: string;
  Ini: TIniFile;
begin
  ConfigPath := GetGameConfigDir(FActiveGameName) + 'bgmod.conf';

  if FileExists(ConfigPath) then
  begin
    Ini := TIniFile.Create(ConfigPath);
    try
      Ini.WriteString('Config', 'GOVERLAY_MANGOHUD', '0');
    finally
      Ini.Free;
    end;
  end;
end;

// Event handler for Global Enable MangoHud menu item
procedure Tgoverlayform.globalenableMenuItemClick(Sender: TObject);
var
  DialogResult: Integer;
  IsCurrentlyEnabled: Boolean;
begin
  try
    // Check current state
    IsCurrentlyEnabled := IsMangoHudGloballyEnabled(FMangoHudEngine = mheNext);
    
    if not IsCurrentlyEnabled then
    begin
      // Show warning dialog before enabling
      DialogResult := MessageDlg(
        rsMangoHudGlobalTitle,
        rsMangoHudGlobalPrompt,
        mtWarning,
        [mbYes, mbNo],
        0
      );
      
      // If user clicked No, abort
      if DialogResult = mrNo then
      begin
        globalenableMenuItem.Checked := False;
        Exit;
      end;
      
      // User clicked Yes, enable MangoHud globally
      EnableMangoHudGlobally(FMangoHudEngine = mheNext);
      globalenableMenuItem.Checked := True;
      
      // Remove MANGOHUD=1 from fgmod to prevent double HUD loading
      RemoveMangoHudFromFGMod();
      
      // Update UI visibility
      UpdateGlobalEnableMenuItemVisibility();
      
      // Ask if user wants to restart session now
      DialogResult := MessageDlg(
        rsRestartSessionTitle,
        rsMangoHudEnabledPrompt,
        mtInformation,
        [mbYes, mbNo],
        0
      );
      
      if DialogResult = mrYes then
      begin
        // Execute logout command based on desktop environment
        ExecuteSessionLogout();
      end;
    end
    else
    begin
      // Disable MangoHud globally (no warning needed)
      DisableMangoHudGlobally();
      globalenableMenuItem.Checked := False;
      
      // Update UI visibility
      UpdateGlobalEnableMenuItemVisibility();
      
      // Ask if user wants to restart session now
      DialogResult := MessageDlg(
        rsRestartSessionTitle,
        rsMangoHudDisabledPrompt,
        mtInformation,
        [mbYes, mbNo],
        0
      );
      
      if DialogResult = mrYes then
      begin
        // Execute logout command based on desktop environment
        ExecuteSessionLogout();
      end;
    end;
  except
    on E: Exception do
    begin
      MessageDlg(
        rsErrorTitle,
        Format(rsMangoHudGlobalFailed, [E.Message]),
        mtError,
        [mbOK],
        0
      );
      globalenableMenuItem.Checked := IsMangoHudGloballyEnabled(FMangoHudEngine = mheNext);
    end;
  end;
end;

procedure Tgoverlayform.gamemodeCheckBoxClick(Sender: TObject);
begin
  if FLoadingConfig then Exit;
end;

procedure Tgoverlayform.cpupowerCheckBoxClick(Sender: TObject);
var
  TargetFile: string;
  FS: TFileStream;
  Readable: Boolean;
begin
  if FLoadingConfig then Exit;
  if not cpupowerCheckBox.Checked then Exit;
  if not IsIntelCPU then Exit;

  TargetFile := '/sys/class/powercap/intel-rapl:0/energy_uj';
  if not FileExists(TargetFile) then Exit; // Non-Intel or RAPL not supported

  Readable := False;
  try
    FS := TFileStream.Create(TargetFile, fmOpenRead or fmShareDenyNone);
    FS.Free;
    Readable := True;
  except
    Readable := False;
  end;

  if not Readable then
    intelpowerfixBitBtnClick(Sender);
end;

// ============================================================================
// PRESETS — modern card-grid UI
// ============================================================================

procedure Tgoverlayform.BuildPresetsWrapper;
begin
  TMangoHudUiHelper(FMangoHelper).BuildPresetsWrapper;
end;

function Tgoverlayform.FindPresetCard(ASender: TObject): TPanel;
begin
  Result := TMangoHudUiHelper(FMangoHelper).FindPresetCard(ASender);
end;

procedure Tgoverlayform.UpdatePresetCardVisuals;
begin
  TMangoHudUiHelper(FMangoHelper).UpdatePresetCardVisuals;
end;

procedure Tgoverlayform.PresetCardPaint(Sender: TObject);
begin
  TMangoHudUiHelper(FMangoHelper).PresetCardPaint(Sender);
end;

procedure Tgoverlayform.PresetCardClick(Sender: TObject);
begin
  TMangoHudUiHelper(FMangoHelper).PresetCardClick(Sender);
end;

procedure Tgoverlayform.PresetCardMouseEnter(Sender: TObject);
begin
  TMangoHudUiHelper(FMangoHelper).PresetCardMouseEnter(Sender);
end;

procedure Tgoverlayform.PresetCardMouseLeave(Sender: TObject);
begin
  TMangoHudUiHelper(FMangoHelper).PresetCardMouseLeave(Sender);
end;

procedure Tgoverlayform.BuildNavRail;
begin
  TSidebarNavHelper(FNavHelper).BuildNavRail;
end;

procedure Tgoverlayform.BuildSettingsButton;
begin
  TSidebarNavHelper(FNavHelper).BuildSettingsButton;
end;

procedure Tgoverlayform.SettingsBtnMouseEnter(Sender: TObject);
begin
  TSidebarNavHelper(FNavHelper).SettingsBtnMouseEnter(Sender);
end;

procedure Tgoverlayform.SettingsBtnMouseLeave(Sender: TObject);
begin
  TSidebarNavHelper(FNavHelper).SettingsBtnMouseLeave(Sender);
end;

procedure Tgoverlayform.SettingsBtnClick(Sender: TObject);
begin
  TSidebarNavHelper(FNavHelper).SettingsBtnClick(Sender);
end;

procedure Tgoverlayform.CubeAutoLaunchMenuItemClick(Sender: TObject);
begin
  TSidebarNavHelper(FNavHelper).CubeAutoLaunchMenuItemClick(Sender);
end;

procedure Tgoverlayform.CreateSteamShortcutMenuItemClick(Sender: TObject);
var
  ShortcutProc: TProcess;
  PythonScript: string;
  IconPath: string;
  GridDir: string;
  OutputList: TStringList;
  Msg: string;
  IsSteamRunning: Boolean;
  TargetExe: string;
begin
  IsSteamRunning := IsProcessRunningPure('steam');
  if IsSteamRunning then
  begin
    ShowMessage(rsSteamRunning);
    Exit;
  end;

  PythonScript := GetAppBaseDir + 'assets/goverlay-steam-shortcut.py';
  if not FileExists(PythonScript) then
  begin
    // Check local fallback directory if not installed (e.g. running from compile folder)
    PythonScript := ExtractFilePath(Application.ExeName) + 'assets/goverlay-steam-shortcut.py';
  end;

  if not FileExists(PythonScript) then
  begin
    // Check local assets directory if running from compile folder without bin subpath
    PythonScript := ExtractFilePath(Application.ExeName) + 'goverlay-steam-shortcut.py';
  end;

  if not FileExists(PythonScript) then
  begin
    ShowMessage(Format(rsSteamHelperMissing, [PythonScript]));
    Exit;
  end;

  IconPath := GetAppBaseDir + 'data/icons/512x512/goverlay.png';
  if not FileExists(IconPath) then
  begin
    IconPath := ExtractFilePath(Application.ExeName) + 'data/icons/512x512/goverlay.png';
  end;
  if not FileExists(IconPath) then
  begin
    IconPath := ExtractFilePath(Application.ExeName) + 'icons/512x512/goverlay.png';
  end;

  GridDir := GetAppBaseDir + 'data/steam_grid';
  if not DirectoryExists(GridDir) then
  begin
    GridDir := ExtractFilePath(Application.ExeName) + 'data/steam_grid';
  end;
  if not DirectoryExists(GridDir) then
  begin
    GridDir := ExtractFilePath(Application.ExeName) + 'steam_grid';
  end;

  ShortcutProc := TProcess.Create(nil);
  OutputList := TStringList.Create;
  try
    ShortcutProc.Executable := FindDefaultExecutablePath('python3');
    if ShortcutProc.Executable = '' then
    begin
      ShowMessage(rsPython3Missing);
      Exit;
    end;

    TargetExe := GetEnvironmentVariable('APPIMAGE');
    if (TargetExe = '') or (not FileExists(TargetExe)) then
      TargetExe := Application.ExeName;

    ShortcutProc.Parameters.Add(PythonScript);
    ShortcutProc.Parameters.Add('add');
    ShortcutProc.Parameters.Add(TargetExe);
    if FileExists(IconPath) then
      ShortcutProc.Parameters.Add(IconPath)
    else
      ShortcutProc.Parameters.Add('');
    if DirectoryExists(GridDir) then
      ShortcutProc.Parameters.Add(GridDir);

    ShortcutProc.Options := [poUsePipes, poStderrToOutPut];
    ShortcutProc.Execute;
    ShortcutProc.WaitOnExit;

    OutputList.LoadFromStream(ShortcutProc.Output);
    if OutputList.Count > 0 then
      Msg := OutputList.Text
    else
      Msg := 'No output from helper script.';

    if ShortcutProc.ExitStatus = 0 then
      ShowMessage(Msg)
    else
      ShowMessage(Format(rsSteamShortcutFailed, [ShortcutProc.ExitStatus, Msg]));
  finally
    ShortcutProc.Free;
    OutputList.Free;
  end;
end;

procedure Tgoverlayform.UpdateGamesNavItemCaption;
begin
  TSidebarNavHelper(FNavHelper).UpdateGamesNavItemCaption;
end;

procedure Tgoverlayform.LoadGameToggleStates;
begin
  TSidebarNavHelper(FNavHelper).LoadGameToggleStates;
end;

function Tgoverlayform.GetGameToolEnabled(const AGameName: string; AToolIdx: Integer): Boolean;
begin
  Result := TSidebarNavHelper(FNavHelper).GetGameToolEnabled(AGameName, AToolIdx);
end;

procedure Tgoverlayform.SetGameToolEnabled(const AGameName: string; AToolIdx: Integer; AEnabled: Boolean);
begin
  TSidebarNavHelper(FNavHelper).SetGameToolEnabled(AGameName, AToolIdx, AEnabled);
end;

procedure Tgoverlayform.ApplyToolEnabledState(AToolIdx: Integer; AEnabled: Boolean);
begin
  TSidebarNavHelper(FNavHelper).ApplyToolEnabledState(AToolIdx, AEnabled);
end;

function Tgoverlayform.ActiveToolIndex: Integer;
begin
  Result := TSidebarNavHelper(FNavHelper).ActiveToolIndex;
end;

procedure Tgoverlayform.GenericControlClick(Sender: TObject);
begin
  if FLoadingConfig or FClosing then Exit;
  // Any intentional user interaction cancels the fps_only preset mode
  if Assigned(FMangoHelper) then
    TMangoHudUiHelper(FMangoHelper).SetFpsOnly(False);
  StartAutoSaveTimer;
end;

procedure Tgoverlayform.GenericControlChange(Sender: TObject);
begin
  if FLoadingConfig or FClosing then Exit;
  // Any intentional user interaction cancels the fps_only preset mode
  if Assigned(FMangoHelper) then
    TMangoHudUiHelper(FMangoHelper).SetFpsOnly(False);
  StartAutoSaveTimer;
end;

procedure Tgoverlayform.WireAutoSaveEvents;
  procedure ProcessWinControl(AWinCtrl: TWinControl);
  var
    i: Integer;
    Ctrl: TControl;
  begin
    if AWinCtrl = nil then Exit;
    for i := 0 to AWinCtrl.ControlCount - 1 do
    begin
      Ctrl := AWinCtrl.Controls[i];

      if Ctrl is TCheckBox then
      begin
        if not Assigned(TCheckBox(Ctrl).OnClick) then
          TCheckBox(Ctrl).OnClick := @GenericControlClick;
        if not Assigned(TCheckBox(Ctrl).OnChange) then
          TCheckBox(Ctrl).OnChange := @GenericControlChange;
      end
      else if Ctrl is TToggleSwitch then
      begin
        if not Assigned(TToggleSwitch(Ctrl).OnChange) then
          TToggleSwitch(Ctrl).OnChange := @GenericControlChange;
      end
      else if Ctrl is TRadioButton then
      begin
        if not Assigned(TRadioButton(Ctrl).OnClick) then
          TRadioButton(Ctrl).OnClick := @GenericControlClick;
      end
      else if Ctrl is TRadioGroup then
      begin
        if not Assigned(TRadioGroup(Ctrl).OnClick) then
          TRadioGroup(Ctrl).OnClick := @GenericControlClick;
        if not Assigned(TRadioGroup(Ctrl).OnSelectionChanged) then
          TRadioGroup(Ctrl).OnSelectionChanged := @GenericControlClick;
      end
      else if Ctrl is TComboBox then
      begin
        if not Assigned(TComboBox(Ctrl).OnChange) then
          TComboBox(Ctrl).OnChange := @GenericControlChange;
      end
      else if Ctrl is TColorButton then
      begin
        if not Assigned(TColorButton(Ctrl).OnColorChanged) then
          TColorButton(Ctrl).OnColorChanged := @GenericControlClick;
      end
      else if Ctrl is TListBox then
      begin
        if not Assigned(TListBox(Ctrl).OnClick) then
          TListBox(Ctrl).OnClick := @GenericControlClick;
      end
      else if Ctrl is TSpinEdit then
      begin
        if not Assigned(TSpinEdit(Ctrl).OnChange) then
          TSpinEdit(Ctrl).OnChange := @GenericControlChange;
      end
      else if Ctrl is TTrackBar then
      begin
        if not Assigned(TTrackBar(Ctrl).OnChange) then
          TTrackBar(Ctrl).OnChange := @GenericControlChange;
      end
      else if (Ctrl is TCustomEdit) and (Ctrl.Tag <> 9999) then
      begin
        if not Assigned(TCustomEdit(Ctrl).OnChange) then
          TCustomEdit(Ctrl).OnChange := @GenericControlChange;
      end;

      if Ctrl is TWinControl then
        ProcessWinControl(TWinControl(Ctrl));
    end;
  end;
begin
  ProcessWinControl(Self);
end;

procedure Tgoverlayform.TriggerAutoSave;
begin
  if (MANGOHUDCFGFILE = '') or FLoadingConfig or FClosing or FClearedConfig then Exit;
  saveBitBtnClick(nil);
  ShowSavedStatus;
  if Assigned(FFADock) then
    FFADock.TriggerSyncPulse;
end;

procedure Tgoverlayform.StartAutoSaveTimer;
begin
  if FLoadingConfig or FClearedConfig then Exit;
  if Assigned(autoSaveTimer) then
  begin
    autoSaveTimer.Enabled := False;
    autoSaveTimer.Interval := 300;
    autoSaveTimer.Enabled := True;
  end;
end;

procedure Tgoverlayform.ShowSavedStatus;
begin
  if Assigned(FFADock) then
    FFADock.TriggerMenuSavePulse
  else if Assigned(savedStatusLabel) then
  begin
    savedStatusLabel.Caption := '✓ Saved';
    savedStatusLabel.Visible := True;
    if Assigned(savedStatusTimer) then
    begin
      savedStatusTimer.Enabled := False;
      savedStatusTimer.Interval := 1800;
      savedStatusTimer.Enabled := True;
    end;
  end;
end;

procedure Tgoverlayform.autoSaveTimerTimer(Sender: TObject);
begin
  autoSaveTimer.Enabled := False;
  TriggerAutoSave;
end;

procedure Tgoverlayform.savedStatusTimerTimer(Sender: TObject);
begin
  savedStatusTimer.Enabled := False;
  if Assigned(savedStatusLabel) then
    savedStatusLabel.Visible := False;
end;

procedure Tgoverlayform.SetSaveBtnEnabled(AEnabled: Boolean);
begin
  TSidebarNavHelper(FNavHelper).SetSaveBtnEnabled(AEnabled);
end;

procedure Tgoverlayform.SetControlTreeEnabled(ACtrl: TWinControl; AEnabled: Boolean);
begin
  TSidebarNavHelper(FNavHelper).SetControlTreeEnabled(ACtrl, AEnabled);
end;

procedure Tgoverlayform.RemoveTweaksFromGameFGMod(const AFGModFile: string);
begin
  TSidebarNavHelper(FNavHelper).RemoveTweaksFromGameFGMod(AFGModFile);
end;

procedure Tgoverlayform.RemoveOptiScalerGameFiles(const AGameCfgDir: string);
begin
  TSidebarNavHelper(FNavHelper).RemoveOptiScalerGameFiles(AGameCfgDir);
end;

procedure Tgoverlayform.CopyOptiScalerGameFiles(const AGameCfgDir: string);
begin
  TSidebarNavHelper(FNavHelper).CopyOptiScalerGameFiles(AGameCfgDir);
end;

procedure Tgoverlayform.RestoreNavRailColors;
begin
  TSidebarNavHelper(FNavHelper).RestoreNavRailColors;
end;

procedure Tgoverlayform.SetNavActive(AIndex: Integer);
begin
  TSidebarNavHelper(FNavHelper).SetNavActive(AIndex);
end;

procedure Tgoverlayform.NavItemClick(Sender: TObject);
begin
  TSidebarNavHelper(FNavHelper).NavItemClick(Sender);
end;

procedure Tgoverlayform.NavItemMouseEnter(Sender: TObject);
begin
  TSidebarNavHelper(FNavHelper).NavItemMouseEnter(Sender);
end;

procedure Tgoverlayform.NavItemMouseLeave(Sender: TObject);
begin
  TSidebarNavHelper(FNavHelper).NavItemMouseLeave(Sender);
end;

procedure Tgoverlayform.NavItemPaint(Sender: TObject);
begin
  TSidebarNavHelper(FNavHelper).NavItemPaint(Sender);
end;

procedure Tgoverlayform.ApplyNavCollapsed;
begin
  TSidebarNavHelper(FNavHelper).ApplyNavCollapsed;
end;

procedure Tgoverlayform.NavToggleClick(Sender: TObject);
begin
  TSidebarNavHelper(FNavHelper).NavToggleClick(Sender);
end;

procedure Tgoverlayform.NavAnimTick(Sender: TObject);
begin
  TSidebarNavHelper(FNavHelper).NavAnimTick(Sender);
end;

procedure Tgoverlayform.ApplyNavWidth(AWidth: Integer; AReflowActive: Boolean);
begin
  TSidebarNavHelper(FNavHelper).ApplyNavWidth(AWidth, AReflowActive);
end;

procedure Tgoverlayform.PerfNavBegin(const AName: string);
begin
  if not PerfLogEnabled then Exit;
  FPerfNavName := AName;
  FPerfNavStartTick := GetTickCount64;
  FPerfNavIdleQueued := False;
end;

procedure Tgoverlayform.PerfNavPhase(const APhase: string);
begin
  if not PerfLogEnabled then Exit;
  PerfLog(APhase, GetTickCount64 - FPerfNavStartTick, FPerfNavName);
end;

procedure Tgoverlayform.PerfNavQueueIdle;
begin
  if (not PerfLogEnabled) or FPerfNavIdleQueued then Exit;
  FPerfNavIdleQueued := True;
  Application.QueueAsyncCall(@PerfNavIdleCallback, 0);
end;

procedure Tgoverlayform.PerfNavIdleCallback(AData: PtrInt);
begin
  FPerfNavIdleQueued := False;
  if not PerfLogEnabled then Exit;
  PerfLog('nav_first_idle', GetTickCount64 - FPerfNavStartTick, FPerfNavName);
end;

procedure Tgoverlayform.ReflowActiveTabContent(AContentW, AContentH: Integer);
var
  CurTab: TTabSheet;
begin
  if not Assigned(goverlayPageControl) then Exit;
  CurTab := goverlayPageControl.ActivePage;
  if not Assigned(CurTab) then Exit;
  if AContentW < 1 then
    AContentW := Max(1, ClientWidth - goverlayPaintBox.Width);
  if AContentH < 1 then
    AContentH := Max(1, ClientHeight);

  if CurTab = presetTabSheet then
    ReflowPresetTab(AContentW)
  else if CurTab = visualTabSheet then
    ReflowVisualTab(AContentW, AContentH)
  else if CurTab = performanceTabSheet then
    ReflowPerformanceTab(AContentW, AContentH)
  else if CurTab = metricsTabSheet then
    ReflowMetricsTab(AContentW)
  else if CurTab = extrasTabSheet then
    ReflowExtrasTab(AContentW)
  else if CurTab = optiscalerTabSheet then
    ReflowOptiScalerTabNew(AContentW)
  else if CurTab = losslessScalingTabSheet then
    ReflowLosslessScalingTab(AContentW)
  else if CurTab = vkbasaltTabSheet then
    ReflowVkBasaltTab(AContentW)
  else if CurTab = vksumiTabSheet then
    ReflowVkSumiTab(AContentW)
  else if Assigned(frameLimiterTabSheet) and (CurTab = frameLimiterTabSheet) then
    ReflowFrameLimiterTab
  else if CurTab = gamesTabSheet then
  begin
    if Assigned(FGameHubHelper) and TGameHubHelper(FGameHubHelper).IsHubVisible then
      TGameHubHelper(FGameHubHelper).ReflowLayout
    else if FGamesLoaded then
      ReflowGamesGrid;
  end
  else if Assigned(reshadeTabSheet) and (CurTab = reshadeTabSheet) then
  begin
    if Assigned(FReshadeHelper) then
      TReshadeTabHelper(FReshadeHelper).ReflowReShadeTab(AContentW);
  end
  else if Assigned(benchmarksTabSheet) and (CurTab = benchmarksTabSheet) then
  begin
    if Assigned(FPasPlotPanel) then
      FPasPlotPanel.ReflowLayout(AContentW);
  end
  else if IsActivePageMangoHudNext and Assigned(FMangoHudNextUi) then
    FMangoHudNextUi.Reflow(AContentW, AContentH)
  else if (CurTab = tweaksTabSheet) and Assigned(FTweaksPaintBox) then
    FTweaksPaintBox.Invalidate
  else if Assigned(launchArgsTabSheet) and (CurTab = launchArgsTabSheet) and Assigned(FArgsPaintBox) then
    FArgsPaintBox.Invalidate;
end;

procedure Tgoverlayform.FormResize(Sender: TObject);
var
  NavW, ContentW, ContentH: Integer;
begin
  DbgLog('  FormResize BEGIN');
  if Assigned(FTabAnimator) then
    FTabAnimator.CancelAndSnap;
  if Assigned(FGamesHelper) then
    TGamesTabHelper(FGamesHelper).CancelCardFlyAnimation;
  NavW     := goverlayPaintBox.Width;
  ContentW := Max(1, Self.ClientWidth - NavW);
  ContentH := Max(1, Self.ClientHeight);   // always reliable in FormResize

  goverlayPanel.Left  := NavW;
  goverlayPanel.Width := ContentW;
  ReflowGlobalUpdateBanner;

  if Length(FNavItems) > 0 then
  begin
    // ApplyNavWidth reflows only the currently active tab; hidden tabs
    // refresh their layout when shown.
    ApplyNavWidth(NavW, True);
  end
  else
  begin
    ReflowPresetTab(ContentW);
    ReflowVisualTab(ContentW, ContentH);
    ReflowPerformanceTab(ContentW, ContentH);
    ReflowMetricsTab(ContentW);
    ReflowExtrasTab(ContentW);
    ReflowOptiScalerTabNew(ContentW);
    ReflowLosslessScalingTab(ContentW);
    ReflowVkBasaltTab(ContentW);
    ReflowVkSumiTab(ContentW);

    if Assigned(FMangoHudNextUi) then
      FMangoHudNextUi.Reflow(ContentW, ContentH);

    if FGamesLoaded then
      ReflowGamesGrid;
  end;

  // Keep floating overlays visible and repositioned after every resize
  if Assigned(FFADock) then FFADock.BringToFront;
  if Assigned(FGameProfilePill) then
  begin
    FGameProfilePill.Reposition;
    if FGameProfilePill.Visible then
      FGameProfilePill.BringToFront;
  end;
  UpdateMangoHudEnginePillUI;
  if Assigned(FFloatingToast) then
  begin
    FFloatingToast.Reposition;
    FFloatingToast.BringToFront;
  end;
  if Assigned(FFloatingProgress) then
  begin
    FFloatingProgress.Reposition;
    FFloatingProgress.BringToFront;
  end;
  if Assigned(FGamepadNav) and Assigned(FGamepadNav.HintBar) then
    FGamepadNav.HintBar.Reposition;
end;

// ============================================================================
// TAB REFLOW — redistribute controls when the window is resized
// ============================================================================

procedure Tgoverlayform.ReflowPresetTab(AContentW: Integer);
const
  WRAPPER_W  = 829;
  PC_W       = 130;
  PC_H       = 140;
  PC_MIN_GAP = 8;
  HDR_H      = 24;    // approximate section header height
  CARD_PAD_T = 16;    // gap between header bottom and card row
  SEC_GAP    = 32;    // gap between card row bottom and next header
  CONTENT_H  = HDR_H + CARD_PAD_T + PC_H + SEC_GAP + HDR_H + CARD_PAD_T + PC_H; // 392
  MIN_TOP_PAD = 20;
var
  W, Gap5, StartX5, Gap4, StartX4, X, i: Integer;
  LayoutTop, ColorHdrTop, ColorTop, TopPad: Integer;
begin
  // Centre the fixed-width wrapper
  if Assigned(FPresetsWrapper) then
  begin
    FPresetsWrapper.Left   := Max(0, (AContentW - WRAPPER_W) div 2);
    FPresetsWrapper.Height := presetTabSheet.ClientHeight;
  end;

  if not Assigned(FPresetLayoutCards[0]) then Exit;

  W := WRAPPER_W;

  // Vertically centre the content block in the tab
  TopPad := Max(MIN_TOP_PAD, (presetTabSheet.ClientHeight - CONTENT_H) div 2 - 40);
  if Assigned(FMangoHudMissingBanner) and FMangoHudMissingBanner.Visible and (FMangoHudMissingBanner.Parent = presetTabSheet) then
  begin
    FMangoHudMissingBanner.SetBounds(16, 12, Max(200, presetTabSheet.ClientWidth - 32), 72);
    TopPad := Max(FMangoHudMissingBanner.Top + FMangoHudMissingBanner.Height + 16, TopPad);
  end;

  // ── Section 1: Layouts ───────────────────────────────────────────────────
  layoutsLabel.Left := 4;
  layoutsLabel.Top  := TopPad;
  if Assigned(FMhClassicMasterToggle) then
    FMhClassicMasterToggle.SetBounds(W - 4 - Max(44, FMhClassicMasterToggle.GetOptimalWidth), TopPad, Max(44, FMhClassicMasterToggle.GetOptimalWidth), 22);
  LayoutTop         := TopPad + HDR_H + CARD_PAD_T;

  Gap5    := Max(PC_MIN_GAP, (W - 5 * PC_W) div 6);
  StartX5 := (W - 5 * PC_W - 4 * Gap5) div 2;
  for i := 0 to 4 do
  begin
    X := StartX5 + i * (PC_W + Gap5);
    FPresetLayoutCards[i].SetBounds(X, LayoutTop, PC_W, PC_H);
    FPresetLayoutSelBars[i].SetBounds(0, PC_H - 3, PC_W, 3);
  end;

  // ── Section 2: Color Theme ───────────────────────────────────────────────
  ColorHdrTop := LayoutTop + PC_H + SEC_GAP;
  colorthemeLabel.Left := 4;
  colorthemeLabel.Top  := ColorHdrTop;
  ColorTop := ColorHdrTop + HDR_H + CARD_PAD_T;

  Gap4    := Max(PC_MIN_GAP, (W - 4 * PC_W) div 5);
  StartX4 := (W - 4 * PC_W - 3 * Gap4) div 2;
  for i := 0 to 3 do
  begin
    X := StartX4 + i * (PC_W + Gap4);
    FPresetColorCards[i].SetBounds(X, ColorTop, PC_W, PC_H);
    FPresetColorSelBars[i].SetBounds(0, PC_H - 3, PC_W, 3);
  end;

  // Section headers adapt to the active theme; card label colors are fixed
  // inside PresetCardPaint since cards have their own painted background.
  if CurrentTheme = tmLight then
  begin
    layoutsLabel.Font.Color    := LightTextColor;
    colorthemeLabel.Font.Color := LightTextColor;
  end
  else
  begin
    layoutsLabel.Font.Color    := DarkTextColor;
    colorthemeLabel.Font.Color := DarkTextColor;
  end;

  // Refresh card visuals (colours + selection bars) for the current theme
  UpdatePresetCardVisuals;
end;

// ============================================================================
// VISUAL TAB — card redesign
// ============================================================================

procedure Tgoverlayform.VisualCardPaint(Sender: TObject);
const
  // Dark theme
  DARK_BG     = $00362E2E;   // RGB( 46, 46, 54) dark panel
  DARK_BRD    = $005A5050;   // RGB( 80, 80, 90)
  // Light theme
  LIGHT_BG    = $00FFFFFF;   // pure white
  LIGHT_BRD   = $00C8C0C0;   // RGB(192,192,200)
var
  Card: TPanel;
  BgColor, BorderColor: TColor;
begin
  if not (Sender is TPanel) then Exit;
  Card := TPanel(Sender);

  if CurrentTheme = tmLight then
  begin
    BgColor     := LIGHT_BG;
    BorderColor := LIGHT_BRD;
  end
  else
  begin
    BgColor     := DARK_BG;
    BorderColor := DARK_BRD;
  end;

  Card.Canvas.Brush.Color := BgColor;
  Card.Canvas.Brush.Style := bsSolid;
  Card.Canvas.FillRect(Card.ClientRect);

  Card.Canvas.Brush.Style := bsClear;
  Card.Canvas.Pen.Color   := BorderColor;
  Card.Canvas.Pen.Width   := 1;
  Card.Canvas.Rectangle(0, 0, Card.Width, Card.Height);
end;

procedure Tgoverlayform.PerfCardPaint(Sender: TObject);
// Option B card style: elevated blue-gray fill + subtle blue border + cyan top accent
const
  DARK_BG   = $002E1E1A;  // rgb(26, 30, 46)
  DARK_BRD  = $003E2824;  // rgb(36, 40, 62)
  LIGHT_BG  = $00F0F0F0;  // rgb(240, 240, 240)
  LIGHT_BRD = $00D0D0D0;  // rgb(208, 208, 208)
  CYAN_H    = 2;
  CYAN_CLR  = $00F0BE30;  // rgb(48, 190, 240)
var
  Card: TPanel;
  CardBg, CardBrd: TColor;
begin
  if not (Sender is TPanel) then Exit;
  Card := TPanel(Sender);
  if CurrentTheme = tmLight then
  begin
    CardBg  := LIGHT_BG;
    CardBrd := LIGHT_BRD;
  end
  else
  begin
    CardBg  := DARK_BG;
    CardBrd := DARK_BRD;
  end;

  // Fill background
  Card.Canvas.Brush.Color := CardBg;
  Card.Canvas.Brush.Style := bsSolid;
  Card.Canvas.FillRect(Card.ClientRect);

  // Border (all four sides)
  Card.Canvas.Brush.Style := bsClear;
  Card.Canvas.Pen.Color   := CardBrd;
  Card.Canvas.Pen.Width   := 1;
  Card.Canvas.Rectangle(0, 0, Card.Width, Card.Height);

  // Cyan top accent stripe
  Card.Canvas.Brush.Color := CYAN_CLR;
  Card.Canvas.Brush.Style := bsSolid;
  Card.Canvas.Pen.Style   := psClear;
  Card.Canvas.FillRect(Rect(0, 0, Card.Width, CYAN_H));
  Card.Canvas.Pen.Style   := psSolid;
end;

procedure Tgoverlayform.SubCardPaint(Sender: TObject);
// Sub-section style: thick rounded blue-gray fill + soft border, no cyan accent.
const
  DARK_BG     = $002E1E1A;  // rgb(26, 30, 46)
  DARK_BRD    = $00342620;  // rgb(32, 38, 52)
  LIGHT_BG    = $00F0F0F0;  // rgb(240, 240, 240)
  LIGHT_BRD   = $00E0E0E0;  // rgb(224, 224, 224)
  DARK_CONT   = $00281A16;  // rgb(22, 26, 40) tab/container bg
  LIGHT_CONT  = $00F5F5F5;  // rgb(245, 245, 245)
  CORNER_R    = 6;
var
  P: TPanel;
  Bg, Brd, Cont: TColor;
begin
  if not (Sender is TPanel) then Exit;
  P := TPanel(Sender);

  if CurrentTheme = tmLight then
  begin
    Bg   := LIGHT_BG;
    Brd  := LIGHT_BRD;
    Cont := LIGHT_CONT;
  end
  else
  begin
    Bg   := DARK_BG;
    Brd  := DARK_BRD;
    Cont := DARK_CONT;
  end;

  if P.Parent is TWinControl then
    Cont := TWinControl(P.Parent).Color;

  // 1. Wipe the client area with the container colour so the pixels outside the
  //    rounded shape don't keep stale square corners.
  P.Canvas.Brush.Color := Cont;
  P.Canvas.Brush.Style := bsSolid;
  P.Canvas.Pen.Color   := Cont;
  P.Canvas.Pen.Width   := 1;
  P.Canvas.FillRect(P.ClientRect);

  {$IFDEF LCLqt6}
  if P.Canvas.Handle <> 0 then
    TQtDeviceContext(P.Canvas.Handle).setRenderHint(QPainterAntialiasing, True);
  {$ENDIF}

  // 2. Rounded background fill (radius 6).
  P.Canvas.Brush.Color := Bg;
  P.Canvas.Brush.Style := bsSolid;
  P.Canvas.RoundRect(0, 0, P.Width, P.Height, CORNER_R * 2, CORNER_R * 2);

  // 3. Soft border stroke hugging the rounded shape.
  P.Canvas.Brush.Style := bsClear;
  P.Canvas.Pen.Color   := Brd;
  P.Canvas.Pen.Width   := 1;
  P.Canvas.RoundRect(0, 0, P.Width, P.Height, CORNER_R * 2, CORNER_R * 2);
end;

procedure Tgoverlayform.UpdateVisualCardTheme;
begin
  TMangoHudUiHelper(FMangoHelper).UpdateVisualCardTheme;
end;

function IsX11ModifierPressed(Keysym: LongWord): Boolean;
var
  d: PDisplay;
  keys: array[0..31] of Char;
  keycode: Byte;
begin
  Result := False;
  FillChar(keys, SizeOf(keys), 0);
  d := XOpenDisplay(nil);
  if d <> nil then
  begin
    keycode := XKeysymToKeycode(d, Keysym);
    if keycode <> 0 then
    begin
      XQueryKeymap(d, keys);
      Result := (Byte(keys[keycode div 8]) and (1 shl (keycode mod 8))) <> 0;
    end;
    XCloseDisplay(d);
  end;
end;

// ============================================================================
// KEYBIND CAPTURE
// ============================================================================

procedure Tgoverlayform.ResetCaptureModifierState;
begin
  FCaptureRightShift       := False;
  FCaptureRightCtrl        := False;
  FCaptureRightAlt         := False;
  FCaptureRightSuper       := False;
  FCaptureLastNativeKeySym := 0;
end;

procedure Tgoverlayform.TrackCaptureNativeKeySym(ANativeVirtualKey: LongWord; AIsPress: Boolean);
begin
  case ANativeVirtualKey of
    $FFE2: FCaptureRightShift := AIsPress; // XK_Shift_R
    $FFE4: FCaptureRightCtrl  := AIsPress; // XK_Control_R
    $FFEA,
    $FE03: FCaptureRightAlt   := AIsPress; // XK_Alt_R / XK_ISO_Level3_Shift
    $FFEC: FCaptureRightSuper := AIsPress; // XK_Super_R
  end;
  if AIsPress and (ANativeVirtualKey <> 0) and
     not (((ANativeVirtualKey >= $FFE1) and (ANativeVirtualKey <= $FFEE)) or
          (ANativeVirtualKey = $FE03) or (ANativeVirtualKey = $FF7E)) then
    FCaptureLastNativeKeySym := ANativeVirtualKey;
end;

{$IFDEF LCLqt6}
function Tgoverlayform.CaptureFormQtEventFilter(Sender: QObjectH; Event: QEventH): Boolean; cdecl;
var
  EvType: QEventType;
begin
  Result := False;
  if Event = nil then Exit;
  EvType := QEvent_type(Event);
  if (EvType = QEventKeyPress) or (EvType = QEventKeyRelease) then
    TrackCaptureNativeKeySym(QKeyEvent_nativeVirtualKey(QKeyEventH(Event)), EvType = QEventKeyPress);
end;
{$ENDIF}

procedure Tgoverlayform.CaptureFormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  KeyStr, ModStr, FinalStr, NativeSymName: string;
  SymPtr: PChar;
begin
  KeyStr := '';
  ModStr := '';

  if Key = VK_ESCAPE then
  begin
    if Assigned(FCaptureForm) then
      FCaptureForm.ModalResult := mrCancel;
    Key := 0;
    Exit;
  end;

  // Allow clearing vkPost hotkeys with Backspace
  if (Key = VK_BACK) and Assigned(FCaptureBtn) and (FCaptureBtn.Tag in [8, 9, 10, 11, 12, 13]) then
  begin
    if Assigned(FReshadeHelper) and Assigned(TReshadeTabHelper(FReshadeHelper).VkPostHelper) then
      TReshadeTabHelper(FReshadeHelper).VkPostHelper.ApplyCapturedKey(FCaptureBtn.Tag, '');
    if Assigned(FCaptureForm) then
      FCaptureForm.ModalResult := mrOk;
    Key := 0;
    Exit;
  end;

  // Ignore pure modifier presses until a real key is pressed
  if (Key = VK_SHIFT) or (Key = VK_CONTROL) or (Key = VK_MENU) or (Key = VK_LWIN) or (Key = VK_RWIN) then
    Exit;

  // ── OptiScaler path (tag=5): store Windows VK hex directly, bypass X11 naming
  if Assigned(FCaptureBtn) and (FCaptureBtn.Tag = 5) then
  begin
    shortcutkeyComboBox.Text  := Format('0x%.2x', [Key]);
    FCaptureBtn.Caption       := '⌨ ' + OsHexToKeyStr(shortcutkeyComboBox.Text);
    if not FLoadingConfig then
    begin
      SaveOptiScalerConfig(True);
      ShowSavedStatus;
    end;
    if Assigned(FCaptureForm) then
      FCaptureForm.ModalResult := mrOk;
    Key := 0;
    Exit;
  end;

  // ── ReShade path (tag=7): store Windows VK and modifiers for ReShade
  if Assigned(FCaptureBtn) and (FCaptureBtn.Tag = 7) then
  begin
    if Assigned(FReshadeHelper) then
      TReshadeTabHelper(FReshadeHelper).ApplyCapturedKey(Key, Shift);
    if Assigned(FCaptureForm) then
      FCaptureForm.ModalResult := mrOk;
    Key := 0;
    Exit;
  end;

  // ── MangoHud / vkBasalt path: X11 Keysym format with optional modifiers
  if ssShift in Shift then
  begin
    if FCaptureRightShift or IsX11ModifierPressed($FFE2) then
      ModStr := ModStr + 'Shift_R+'
    else
      ModStr := ModStr + 'Shift_L+';
  end;
  if ssCtrl  in Shift then
  begin
    if FCaptureRightCtrl or IsX11ModifierPressed($FFE4) then
      ModStr := ModStr + 'Control_R+'
    else
      ModStr := ModStr + 'Control_L+';
  end;
  if ssAlt   in Shift then
  begin
    if FCaptureRightAlt or IsX11ModifierPressed($FFEA) or IsX11ModifierPressed($FE03) then
      ModStr := ModStr + 'Alt_R+'
    else
      ModStr := ModStr + 'Alt_L+';
  end;
  if ssSuper in Shift then
  begin
    if FCaptureRightSuper or IsX11ModifierPressed($FFEC) then
      ModStr := ModStr + 'Super_R+'
    else
      ModStr := ModStr + 'Super_L+';
  end;

  NativeSymName := '';
  if FCaptureLastNativeKeySym <> 0 then
  begin
    SymPtr := XKeysymToString(FCaptureLastNativeKeySym);
    FCaptureLastNativeKeySym := 0;
    if SymPtr <> nil then
      NativeSymName := string(SymPtr);
  end;
  KeyStr := ResolveCapturedKeySym(NativeSymName, Key, ssShift in Shift);
  if KeyStr = '' then
    Exit;

  FinalStr := ModStr + KeyStr;

  if Assigned(FCaptureBtn) then
  begin
    if FCaptureBtn.Tag in [8, 9, 10, 11, 12, 13] then
    begin
      if Assigned(FReshadeHelper) and Assigned(TReshadeTabHelper(FReshadeHelper).VkPostHelper) then
        TReshadeTabHelper(FReshadeHelper).VkPostHelper.ApplyCapturedKey(FCaptureBtn.Tag, FinalStr);
    end
    else
    begin
      FCaptureBtn.Caption := '⌨ ' + FinalStr;
      if FCaptureBtn.Tag = 1 then hudonoffComboBox.Text      := FinalStr
      else if FCaptureBtn.Tag = 2 then fpslimtoggleComboBox.Text := FinalStr
      else if FCaptureBtn.Tag = 3 then logtoggleComboBox.Text    := FinalStr
      else if FCaptureBtn.Tag = 4 then vkbtogglekeyCombobox.Text := FinalStr
      else if FCaptureBtn.Tag = 6 then FVsToggleEdit.Text        := FinalStr;

      if (FCaptureBtn.Tag in [1, 2, 3, 4, 6]) and not FLoadingConfig then
      begin
        if Assigned(autoSaveTimer) then
          autoSaveTimer.Enabled := False;
        TriggerAutoSave;
      end;
    end;
  end;

  if Assigned(FCaptureForm) then
    FCaptureForm.ModalResult := mrOk;
  
  Key := 0; // Mark as handled
end;

procedure Tgoverlayform.GplotBtnClick(Sender: TObject);
begin
  if Assigned(benchmarksTabSheet) then
  begin
    benchmarksTabSheet.TabVisible := True;
    goverlayPageControl.ActivePage := benchmarksTabSheet;
    goverlayPageControlChange(goverlayPageControl);
  end
  else
    ShowGplotDialog(Self, FActiveGameName);
end;

procedure Tgoverlayform.CaptureBtnClick(Sender: TObject);
var
  Lbl: TLabel;
begin
  if not Assigned(Sender) then Exit;
  
  // The clicked button is both the trigger and the display target
  FCaptureBtn := TBitBtn(Sender);

  FCaptureForm := TForm.Create(Self);
  try
    FCaptureForm.Position := poMainFormCenter;
    FCaptureForm.Width := 340;
    FCaptureForm.Height := 100;
    FCaptureForm.BorderStyle := bsSingle;
    FCaptureForm.BorderIcons := [biSystemMenu];
    FCaptureForm.Caption := 'Capture Key';
    FCaptureForm.Color := IfThen(CurrentTheme = tmLight, clWhite, $00362E2E);
    FCaptureForm.KeyPreview := True;
    FCaptureForm.OnKeyDown := @CaptureFormKeyDown;

    Lbl := TLabel.Create(FCaptureForm);
    Lbl.Parent := FCaptureForm;
    Lbl.AutoSize := False;
    Lbl.Align := alClient;
    Lbl.Alignment := taCenter;
    Lbl.Layout := tlCenter;
    Lbl.WordWrap := True;
    Lbl.Font.Name := 'Noto Sans';
    Lbl.Font.Size := 10;
    Lbl.Font.Color := IfThen(CurrentTheme = tmLight, LightTextColor, DarkTextColor);
    if FCaptureBtn.Tag in [8, 9, 10, 11, 12, 13] then
      Lbl.Caption := 'Press the key combination you want to use as shortcut.' + sLineBreak + '(Press Backspace to clear, ESC to cancel)'
    else
      Lbl.Caption := 'Press the key combination you want to use as shortcut.' + sLineBreak + '(Press ESC to cancel)';

    ResetCaptureModifierState;
    {$IFDEF LCLqt6}
    FCaptureEventHook := nil;
    if QCoreApplication_instance <> nil then
    begin
      FCaptureEventHook := QObject_hook_Create(QCoreApplication_instance);
      QObject_hook_hook_events(FCaptureEventHook, @CaptureFormQtEventFilter);
    end;
    {$ENDIF}

    FCaptureForm.ShowModal;
  finally
    {$IFDEF LCLqt6}
    if FCaptureEventHook <> nil then
    begin
      QObject_hook_Destroy(FCaptureEventHook);
      FCaptureEventHook := nil;
    end;
    {$ENDIF}
    ResetCaptureModifierState;
    FCaptureForm.Free;
    FCaptureForm := nil;
  end;
end;

procedure Tgoverlayform.InitVisualTab;
begin
  TMangoHudUiHelper(FMangoHelper).InitVisualTab;
end;

procedure Tgoverlayform.ReflowVisualTab(AContentW, AContentH: Integer);
begin
  TMangoHudUiHelper(FMangoHelper).ReflowVisualTab(AContentW, AContentH);
end;

procedure Tgoverlayform.BuildFpsLimitEdit;
begin
  TMangoHudUiHelper(FMangoHelper).BuildFpsLimitEdit;
end;

procedure Tgoverlayform.InitPerformanceTab;
begin
  TMangoHudUiHelper(FMangoHelper).InitPerformanceTab;
end;

procedure Tgoverlayform.InitExtrasTab;
begin
  TMangoHudUiHelper(FMangoHelper).InitExtrasTab;
end;

procedure Tgoverlayform.UpdatePerfCardTheme;
begin
  TMangoHudUiHelper(FMangoHelper).UpdatePerfCardTheme;
end;

procedure Tgoverlayform.UpdateGenericCardTheme(Card: TPanel);
const
  DARK_BG   = $002E1E1A;  // matches SubCardPaint / PerfCardPaint dark fill
  LIGHT_BG  = $00F0F0F0;  // matches SubCardPaint / PerfCardPaint light fill
var
  CardBg, TextColor: TColor;
  SS: WideString;

  procedure ApplyToContainer(Container: TWinControl);
  var
    k: Integer;
  begin
    for k := 0 to Container.ControlCount - 1 do
    begin
      if Container.Controls[k] is TLabel then
        TLabel(Container.Controls[k]).Font.Color := TextColor
      else if Container.Controls[k] is TCheckBox then
      begin
        TCheckBox(Container.Controls[k]).ParentColor := True;
        TCheckBox(Container.Controls[k]).Font.Color := TextColor;
      end
      else if Container.Controls[k] is TRadioButton then
      begin
        TRadioButton(Container.Controls[k]).ParentColor := True;
        TRadioButton(Container.Controls[k]).Font.Color := TextColor;
      end
      else if Container.Controls[k] is TComboBox then
      begin
        TComboBox(Container.Controls[k]).Font.Color := TextColor;
        if CurrentTheme = tmLight then
          TComboBox(Container.Controls[k]).Color := LighterBackgroundColor
        else
          TComboBox(Container.Controls[k]).Color := RGBToColor(38, 46, 72);
        SS := WideString(GetComboBoxStyleSheet(CurrentTheme = tmDark));
        QWidget_setStyleSheet(TQtWidget(TComboBox(Container.Controls[k]).Handle).Widget, @SS);
      end
      else if Container.Controls[k] is TEdit then
      begin
        TEdit(Container.Controls[k]).Font.Color := TextColor;
        if CurrentTheme = tmLight then
        begin
          TEdit(Container.Controls[k]).Color := LighterBackgroundColor;
          SS := 'QLineEdit { background-color: rgb(245,245,245); color: rgb(0,0,0); border: 1px solid rgb(210,210,210); border-radius: 4px; padding: 2px; }';
        end
        else
        begin
          TEdit(Container.Controls[k]).Color := RGBToColor(38, 46, 72);
          SS := 'QLineEdit { background-color: rgb(38,46,72); color: rgb(255,255,255); border: 1px solid rgb(55,70,108); border-radius: 4px; padding: 2px 6px; }' +
                'QLineEdit:hover { border: 1px solid rgb(80,110,170); }' +
                'QLineEdit:focus { border: 1px solid rgb(48,190,240); }' +
                'QLineEdit:disabled { background-color: rgb(28,34,54); color: rgb(100,110,130); }';
        end;
        QWidget_setStyleSheet(TQtWidget(TEdit(Container.Controls[k]).Handle).Widget, @SS);
      end
      else if Container.Controls[k] is TPanel then
      begin
        // Recurse into sub-panels (e.g. FOsOptiSec, FOsImguiSec)
        TPanel(Container.Controls[k]).Color := CardBg;
        ApplyToContainer(TPanel(Container.Controls[k]));
      end
      else if Container.Controls[k] is TToggleSwitch then
      begin
        TToggleSwitch(Container.Controls[k]).ParentColor := True;
        TToggleSwitch(Container.Controls[k]).Color := CardBg;
      end
      else if Container.Controls[k] is TBitBtn then
      begin
        StyleBitBtnTheme(TBitBtn(Container.Controls[k]), TextColor, CardBg);
      end;
    end;
  end;

begin
  if not Assigned(Card) then Exit;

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

  Card.Color := CardBg;
  Card.Invalidate;

  ApplyToContainer(Card);

  // Force QCheckBox and QRadioButton background transparent via Qt stylesheet
  if CurrentTheme = tmLight then
    SS := 'QCheckBox, QRadioButton { color: rgb(0,0,0); background-color: transparent; }'
  else
    SS := 'QCheckBox, QRadioButton { color: rgb(255,255,255); background-color: transparent; }';
  QWidget_setStyleSheet(TQtWidget(Card.Handle).Widget, @SS);
end;

procedure Tgoverlayform.UpdateExtrasCardTheme;
begin
  TMangoHudUiHelper(FMangoHelper).UpdateExtrasCardTheme;
end;

procedure Tgoverlayform.ReflowPerformanceTab(AContentW, AContentH: Integer);
begin
  TMangoHudUiHelper(FMangoHelper).ReflowPerformanceTab(AContentW, AContentH);
end;

procedure Tgoverlayform.FpsPresetChipClick(Sender: TObject);
var
  ValStr, CurText: string;
  Items: TStringList;
  i: Integer;
begin
  if not (Sender is TControl) then Exit;
  ValStr := TControl(Sender).Hint;
  if ValStr = '0' then
  begin
    FFpsLimitEdit.Text := '0';
    Exit;
  end;
  CurText := Trim(FFpsLimitEdit.Text);
  if (CurText = '') or (CurText = '0') then
  begin
    FFpsLimitEdit.Text := ValStr;
    Exit;
  end;
  Items := TStringList.Create;
  try
    Items.Delimiter := ',';
    Items.StrictDelimiter := False;
    Items.DelimitedText := CurText;
    for i := 0 to Items.Count - 1 do
      if Trim(Items[i]) = ValStr then Exit;
    FFpsLimitEdit.Text := CurText + ', ' + ValStr;
  finally
    Items.Free;
  end;
end;

// ============================================================================
// OPTISCALER TAB — card redesign (GroupBox-level reparenting)
// ============================================================================

procedure Tgoverlayform.InitOptiScalerTab;
begin
  TOptiScalerTabHelper(FOptiScalerHelper).InitOptiScalerTab;
end;

procedure Tgoverlayform.RefreshOsStatusDots;
begin
  TOptiScalerTabHelper(FOptiScalerHelper).RefreshOsStatusDots;
end;

procedure Tgoverlayform.ReflowOptiScalerTabNew(AContentW: Integer);
begin
  TOptiScalerTabHelper(FOptiScalerHelper).ReflowOptiScalerTabNew(AContentW);
end;

// ============================================================================
// LOSSLESS SCALING TAB
// ============================================================================

procedure Tgoverlayform.ApplyFrameLimiterTheme;
var
  Bg, CardBg, Brd, Txt, Muted, IconBg: TColor;
  IconStyle: string;
  VerStr: string;
begin
  if not Assigned(FFrameLimiterScrollBox) then Exit;
  if CurrentTheme = tmLight then
  begin
    Bg := RGBToColor(245, 246, 250);
    CardBg := RGBToColor(240, 240, 240);
    Brd := RGBToColor(224, 224, 224);
    Txt := RGBToColor(24, 28, 38);
    Muted := RGBToColor(96, 104, 122);
    IconBg := RGBToColor(232, 237, 248);
  end
  else
  begin
    Bg := RGBToColor(22, 26, 40);
    CardBg := RGBToColor(26, 30, 46);
    Brd := RGBToColor(32, 38, 52);
    Txt := RGBToColor(238, 241, 248);
    Muted := RGBToColor(156, 166, 190);
    IconBg := RGBToColor(38, 46, 72);
  end;

  FFrameLimiterScrollBox.Color := Bg;
  if Assigned(FFrameLimiterBgPanel) then
    FFrameLimiterBgPanel.Color := Bg;

  IconStyle := Format(
    'QFrame { background-color: rgb(%d,%d,%d); border: 1px solid rgb(%d,%d,%d); border-radius: 10px; }',
    [Red(IconBg), Green(IconBg), Blue(IconBg), Red(Brd), Green(Brd), Blue(Brd)]);

  {$IFDEF LCLqt6}
  if Assigned(FFrameLimiterIconBox) then
  begin
    FFrameLimiterIconBox.HandleNeeded;
    TQtWidget(FFrameLimiterIconBox.Handle).StyleSheet := IconStyle;
  end;
  {$ENDIF}
  // Cards use native SubCardPaint for exact parity with Frame Interpolation / Optiscaler
  if Assigned(FFrameLimiterHeaderCard) then
  begin
    FFrameLimiterHeaderCard.Color := CardBg;
    FFrameLimiterHeaderCard.Invalidate;
  end;
  if Assigned(FFrameLimiterMasterToggle) then
    FFrameLimiterMasterToggle.Invalidate;
  if Assigned(FFrameLimiterParamsCard) then
  begin
    FFrameLimiterParamsCard.Color := CardBg;
    FFrameLimiterParamsCard.Invalidate;
  end;
  if Assigned(FFrameLimiterStatusCard) then
    FFrameLimiterStatusCard.Visible := False;
  if Assigned(FChillLimitsCard) then
  begin
    FChillLimitsCard.Color := CardBg;
    FChillLimitsCard.Invalidate;
  end;

  if Assigned(FVkNemuHeaderTitleLbl) then FVkNemuHeaderTitleLbl.Font.Color := Txt;
  if Assigned(FVkNemuHeaderSubLbl) then FVkNemuHeaderSubLbl.Font.Color := Muted;
  if Assigned(FFrameLimiterPresetsLbl) then FFrameLimiterPresetsLbl.Font.Color := Txt;
  if Assigned(FChillLimitsHdr) then FChillLimitsHdr.Font.Color := Txt;
  if Assigned(FChillMinTitleLbl) then FChillMinTitleLbl.Font.Color := Txt;
  if Assigned(FChillMinSubLbl) then FChillMinSubLbl.Font.Color := Muted;
  if Assigned(FChillMinUnitLbl) then FChillMinUnitLbl.Font.Color := Muted;
  if Assigned(FChillMaxTitleLbl) then FChillMaxTitleLbl.Font.Color := Txt;
  if Assigned(FChillMaxSubLbl) then FChillMaxSubLbl.Font.Color := Muted;
  if Assigned(FChillMaxUnitLbl) then FChillMaxUnitLbl.Font.Color := Muted;
  if Assigned(FChillMangoWarnLbl) then
    FChillMangoWarnLbl.Font.Color := IfThen(CurrentTheme = tmLight, RGBToColor(180, 110, 0), RGBToColor(251, 191, 36));
  if Assigned(FFrameLimiterParamsHdr) then FFrameLimiterParamsHdr.Font.Color := Txt;
  if Assigned(FFrameLimiterParamsDiv) then FFrameLimiterParamsDiv.Brush.Color := IfThen(CurrentTheme = tmLight, RGBToColor(210, 214, 224), RGBToColor(48, 56, 78));
  if Assigned(FFrameLimiterStatusHdr) then FFrameLimiterStatusHdr.Font.Color := Txt;
  if Assigned(FVkNemuStatusName) then FVkNemuStatusName.Font.Color := Txt;

  if Assigned(FVkNemuVerBadgePanel) then
    FVkNemuVerBadgePanel.Visible := False;
  if Assigned(FVkNemuToggleBtn) then
    FVkNemuToggleBtn.Visible := False;

  VerStr := Trim(GetVkNemuVersion);
  if (Length(VerStr) > 1) and ((VerStr[1] = 'v') or (VerStr[1] = 'V')) then
    Delete(VerStr, 1, 1);

  if Assigned(FVkNemuStatusDot) and Assigned(FVkNemuStatusVer) then
  begin
    if (VerStr <> '') and (Pos('not', LowerCase(VerStr)) = 0) then
    begin
      FVkNemuStatusDot.Brush.Color := RGBToColor(34, 197, 94);
      FVkNemuStatusVer.Caption := VerStr;
      FVkNemuStatusVer.Font.Color := RGBToColor(48, 190, 240);
    end
    else
    begin
      FVkNemuStatusDot.Brush.Color := RGBToColor(110, 118, 136);
      FVkNemuStatusVer.Caption := 'Not installed';
      FVkNemuStatusVer.Font.Color := Muted;
    end;
  end;

  if Assigned(FVkNemuIdleFpsHelp) then FVkNemuIdleFpsHelp.Font.Color := Muted;
  if Assigned(FVkNemuTimeoutHelp) then FVkNemuTimeoutHelp.Font.Color := Muted;
  if Assigned(FVkNemuInputHelp) then FVkNemuInputHelp.Font.Color := Muted;
  if Assigned(FVkNemuDelayHelp) then FVkNemuDelayHelp.Font.Color := Muted;
  if Assigned(FVkNemuUnfocusedHelp) then FVkNemuUnfocusedHelp.Font.Color := Muted;
  if Assigned(FVkNemuSec) then FVkNemuSec.Color := CardBg;

  UpdateVkNemuPresetHighlight;
  UpdateVkNemuFlowDiagram;
end;

function Tgoverlayform.GetPrimaryMonitorRefreshHz: Integer;
{$IFDEF LCLqt6}
var
  Scr: QScreenH;
  Rate: Double;
{$ENDIF}
begin
  Result := 60;
  {$IFDEF LCLqt6}
  try
    Scr := QGuiApplication_primaryScreen();
    if Scr <> nil then
    begin
      Rate := QScreen_refreshRate(Scr);
      if (Rate >= 30.0) and (Rate <= 360.0) then
        Result := Round(Rate);
    end;
  except
    Result := 60;
  end;
  {$ENDIF}
end;

function Tgoverlayform.GetActiveMangoHudMaxFps: Integer;
var
  S, FirstTok: string;
  CommaPos: Integer;
begin
  Result := 0;
  if (FMangoHudEngine = mheNext) and Assigned(FMangoHudNextUi) and
     Assigned(FMangoHudNextUi.FpsLimitSpin) then
  begin
    Result := Max(0, Min(300, FMangoHudNextUi.FpsLimitSpin.Value));
    Exit;
  end;

  if Assigned(FFpsLimitEdit) then
  begin
    S := Trim(FFpsLimitEdit.Text);
    CommaPos := Pos(',', S);
    if CommaPos > 0 then
      FirstTok := Trim(Copy(S, 1, CommaPos - 1))
    else
      FirstTok := S;
    Result := Max(0, Min(300, StrToIntDef(FirstTok, 0)));
  end;
end;

procedure Tgoverlayform.SetActiveMangoHudMaxFps(AVal: Integer);
var
  S, Rest: string;
  CommaPos: Integer;
begin
  AVal := Max(0, Min(300, AVal));
  if (FMangoHudEngine = mheNext) and Assigned(FMangoHudNextUi) and
     Assigned(FMangoHudNextUi.FpsLimitSpin) then
  begin
    FMangoHudNextUi.FpsLimitSpin.Value := AVal;
    if (not FLoadingConfig) and (not FClosing) then
      FMangoHudNextUi.SaveConfig;
    Exit;
  end;

  if Assigned(FFpsLimitEdit) then
  begin
    S := Trim(FFpsLimitEdit.Text);
    CommaPos := Pos(',', S);
    if CommaPos > 0 then
    begin
      Rest := Copy(S, CommaPos, Length(S) - CommaPos + 1);
      FFpsLimitEdit.Text := IntToStr(AVal) + Rest;
    end
    else
      FFpsLimitEdit.Text := IntToStr(AVal);
    if (not FLoadingConfig) and (not FClosing) then
      StartAutoSaveTimer;
  end;
end;

procedure Tgoverlayform.UpdateChillMangoWarning;
var
  ShowWarn, WasVisible: Boolean;
begin
  if not Assigned(FChillMangoWarnLbl) then Exit;
  ShowWarn := (not FNavToolEnabled[0]) and Assigned(FChillMaxSpin) and (FChillMaxSpin.Value > 0);
  WasVisible := FChillMangoWarnLbl.Visible;
  if WasVisible <> ShowWarn then
  begin
    FChillMangoWarnLbl.Visible := ShowWarn;
    ReflowFrameLimiterTab;
  end;
end;

procedure Tgoverlayform.SyncChillLimitsFromState;
var
  MinV, MaxV: Integer;
begin
  FUpdatingChillLimits := True;
  try
    if Assigned(FVkNemuIdleFpsSpin) then
      MinV := Max(10, Min(300, FVkNemuIdleFpsSpin.Value))
    else
      MinV := 30;
    MaxV := GetActiveMangoHudMaxFps;

    if Assigned(FChillMinSlider) then FChillMinSlider.Position := MinV;
    if Assigned(FChillMaxSlider) then FChillMaxSlider.Position := MaxV;
    if Assigned(FChillMaxSpin) then FChillMaxSpin.Value := MaxV;
    if Assigned(FChillMaxUnitLbl) then
      FChillMaxUnitLbl.Caption := IfThen(MaxV = 0, 'Unlim.', 'fps');
  finally
    FUpdatingChillLimits := False;
  end;
  UpdateChillMangoWarning;
  UpdateVkNemuPresetHighlight;
  UpdateVkNemuFlowDiagram;
end;

procedure Tgoverlayform.ChillMinSliderChange(Sender: TObject);
var
  V: Integer;
begin
  if FUpdatingChillLimits then Exit;
  V := Max(10, Min(300, FChillMinSlider.Position));
  FUpdatingChillLimits := True;
  try
    if Assigned(FVkNemuIdleFpsSpin) then FVkNemuIdleFpsSpin.Value := V;
    if Assigned(FChillMaxSpin) and (FChillMaxSpin.Value > 0) and (V > FChillMaxSpin.Value) then
    begin
      FChillMaxSpin.Value := V;
      if Assigned(FChillMaxSlider) then FChillMaxSlider.Position := V;
      SetActiveMangoHudMaxFps(V);
    end;
  finally
    FUpdatingChillLimits := False;
  end;
  VkNemuControlChange(Sender);
  UpdateChillMangoWarning;
end;

procedure Tgoverlayform.ChillMinSpinChange(Sender: TObject);
var
  V: Integer;
begin
  if FUpdatingChillLimits or FLoadingConfig then Exit;
  V := Max(10, Min(300, FVkNemuIdleFpsSpin.Value));
  FUpdatingChillLimits := True;
  try
    if Assigned(FChillMinSlider) then FChillMinSlider.Position := V;
    if Assigned(FChillMaxSpin) and (FChillMaxSpin.Value > 0) and (V > FChillMaxSpin.Value) then
    begin
      FChillMaxSpin.Value := V;
      if Assigned(FChillMaxSlider) then FChillMaxSlider.Position := V;
      SetActiveMangoHudMaxFps(V);
    end;
  finally
    FUpdatingChillLimits := False;
  end;
  VkNemuControlChange(Sender);
  UpdateChillMangoWarning;
end;

procedure Tgoverlayform.ChillMaxSliderChange(Sender: TObject);
var
  V: Integer;
begin
  if FUpdatingChillLimits then Exit;
  V := Max(0, Min(300, FChillMaxSlider.Position));
  FUpdatingChillLimits := True;
  try
    if Assigned(FChillMaxSpin) then FChillMaxSpin.Value := V;
    if Assigned(FChillMaxUnitLbl) then
      FChillMaxUnitLbl.Caption := IfThen(V = 0, 'Unlim.', 'fps');
    if (V > 0) and Assigned(FVkNemuIdleFpsSpin) and (V < FVkNemuIdleFpsSpin.Value) then
    begin
      FVkNemuIdleFpsSpin.Value := V;
      if Assigned(FChillMinSlider) then FChillMinSlider.Position := V;
      VkNemuControlChange(Sender);
    end;
  finally
    FUpdatingChillLimits := False;
  end;
  SetActiveMangoHudMaxFps(V);
  UpdateVkNemuPresetHighlight;
  UpdateVkNemuFlowDiagram;
  UpdateChillMangoWarning;
end;

procedure Tgoverlayform.ChillMaxSpinChange(Sender: TObject);
var
  V: Integer;
begin
  if FUpdatingChillLimits or FLoadingConfig then Exit;
  V := Max(0, Min(300, FChillMaxSpin.Value));
  FUpdatingChillLimits := True;
  try
    if Assigned(FChillMaxSlider) then FChillMaxSlider.Position := V;
    if Assigned(FChillMaxUnitLbl) then
      FChillMaxUnitLbl.Caption := IfThen(V = 0, 'Unlim.', 'fps');
    if (V > 0) and Assigned(FVkNemuIdleFpsSpin) and (V < FVkNemuIdleFpsSpin.Value) then
    begin
      FVkNemuIdleFpsSpin.Value := V;
      if Assigned(FChillMinSlider) then FChillMinSlider.Position := V;
      VkNemuControlChange(Sender);
    end;
  finally
    FUpdatingChillLimits := False;
  end;
  SetActiveMangoHudMaxFps(V);
  UpdateVkNemuPresetHighlight;
  UpdateVkNemuFlowDiagram;
  UpdateChillMangoWarning;
end;

procedure Tgoverlayform.FrameLimiterMasterToggleChange(Sender: TObject);
var
  WasLoading: Boolean;
begin
  if FSyncingFrameLimiterToggle or FLoadingConfig then Exit;
  if not Assigned(FFrameLimiterMasterToggle) then Exit;

  if not FFrameLimiterMasterToggle.Checked then
  begin
    if FChillActiveProfileIdx >= 0 then
      FLastChillProfileIdx := FChillActiveProfileIdx;
    FSavedChillMaxFps := GetActiveMangoHudMaxFps;
    WasLoading := FLoadingConfig;
    FLoadingConfig := True;
    FUpdatingChillLimits := True;
    try
      if Assigned(FVkNemuCheckBox) then FVkNemuCheckBox.Checked := False;
      if Assigned(FVkNemuToggle) then FVkNemuToggle.Checked := False;
      if Assigned(FChillMaxSpin) then FChillMaxSpin.Value := 0;
      if Assigned(FChillMaxSlider) then FChillMaxSlider.Position := 0;
      if Assigned(FChillMaxUnitLbl) then FChillMaxUnitLbl.Caption := 'Unlim.';
    finally
      FUpdatingChillLimits := False;
      FLoadingConfig := WasLoading;
    end;
    SetActiveMangoHudMaxFps(0);
    if (FMangoHudEngine = mheClassic) and (not FLoadingConfig) and (not FClosing) then
      TriggerAutoSave;
    VkNemuToggleChange(Sender);
    UpdateChillMangoWarning;
  end
  else
  begin
    if (FLastChillProfileIdx >= 0) and (FLastChillProfileIdx <= 2) and
       Assigned(FChillProfileCards[FLastChillProfileIdx]) then
    begin
      ChillProfileCardClick(FChillProfileCards[FLastChillProfileIdx]);
    end
    else
    begin
      WasLoading := FLoadingConfig;
      FLoadingConfig := True;
      FUpdatingChillLimits := True;
      try
        if Assigned(FVkNemuCheckBox) then FVkNemuCheckBox.Checked := True;
        if Assigned(FVkNemuToggle) then FVkNemuToggle.Checked := True;
        if FSavedChillMaxFps > 0 then
        begin
          if Assigned(FChillMaxSpin) then FChillMaxSpin.Value := FSavedChillMaxFps;
          if Assigned(FChillMaxSlider) then FChillMaxSlider.Position := FSavedChillMaxFps;
          if Assigned(FChillMaxUnitLbl) then FChillMaxUnitLbl.Caption := 'fps';
        end;
      finally
        FUpdatingChillLimits := False;
        FLoadingConfig := WasLoading;
      end;
      if FSavedChillMaxFps > 0 then
        SetActiveMangoHudMaxFps(FSavedChillMaxFps);
      if (FMangoHudEngine = mheClassic) and (not FLoadingConfig) and (not FClosing) then
        TriggerAutoSave;
      VkNemuToggleChange(Sender);
      UpdateChillMangoWarning;
    end;
  end;
end;

procedure Tgoverlayform.ChillProfileCardClick(Sender: TObject);
var
  Idx, R, MinFps, MaxFps, TimeoutVal: Integer;
  WasLoading: Boolean;
begin
  if not (Sender is TControl) then Exit;
  Idx := TControl(Sender).Tag;
  if (Idx < 0) or (Idx > 3) then Exit;
  if Idx = 3 then
  begin
    FLastChillProfileIdx := 3;
    if not ((Assigned(FVkNemuToggle) and FVkNemuToggle.Checked) or (GetActiveMangoHudMaxFps > 0)) then
    begin
      WasLoading := FLoadingConfig;
      FLoadingConfig := True;
      try
        if Assigned(FVkNemuCheckBox) then FVkNemuCheckBox.Checked := True;
        if Assigned(FVkNemuToggle) then FVkNemuToggle.Checked := True;
      finally
        FLoadingConfig := WasLoading;
      end;
      VkNemuToggleChange(Sender);
    end;
    UpdateVkNemuPresetHighlight;
    Exit;
  end;

  R := GetPrimaryMonitorRefreshHz;
  case Idx of
    0: begin MinFps := Max(30, Round(R / 2)); MaxFps := R;              TimeoutVal := 5;  end; // Gaming
    1: begin MinFps := Max(30, R - 3);        MaxFps := Max(30, R - 3); TimeoutVal := 15; end; // eSports
    2: begin MinFps := 20;                    MaxFps := 40;             TimeoutVal := 3;  end; // Mobile
  else
    Exit;
  end;

  WasLoading := FLoadingConfig;
  FLoadingConfig := True;
  FUpdatingChillLimits := True;
  try
    if Assigned(FVkNemuIdleFpsSpin) then FVkNemuIdleFpsSpin.Value := MinFps;
    if Assigned(FChillMinSlider) then FChillMinSlider.Position := MinFps;
    if Assigned(FChillMaxSpin) then FChillMaxSpin.Value := MaxFps;
    if Assigned(FChillMaxSlider) then FChillMaxSlider.Position := MaxFps;
    if Assigned(FChillMaxUnitLbl) then FChillMaxUnitLbl.Caption := IfThen(MaxFps = 0, 'Unlim.', 'fps');
    if Assigned(FVkNemuTimeoutSpin) then FVkNemuTimeoutSpin.Value := TimeoutVal;
    if Assigned(FVkNemuDelaySpin) then FVkNemuDelaySpin.Value := 0;
    if Assigned(FVkNemuInputCombo) then FVkNemuInputCombo.ItemIndex := 0; // 'all'
    if Assigned(FVkNemuUnfocusedCheckBox) then FVkNemuUnfocusedCheckBox.Checked := True;
    if Assigned(FVkNemuUnfocusedToggle) then FVkNemuUnfocusedToggle.Checked := True;
    if Assigned(FVkNemuCheckBox) then FVkNemuCheckBox.Checked := True;
    if Assigned(FVkNemuToggle) then FVkNemuToggle.Checked := True;
  finally
    FUpdatingChillLimits := False;
    FLoadingConfig := WasLoading;
  end;
  SetActiveMangoHudMaxFps(MaxFps);
  if (FMangoHudEngine = mheClassic) and (not FLoadingConfig) and (not FClosing) then
    TriggerAutoSave;
  VkNemuToggleChange(Sender);
  UpdateChillMangoWarning;
end;

procedure Tgoverlayform.ChillProfileCardPaint(Sender: TObject);
begin
  PaintSelectableCard(TPanel(Sender), TPanel(Sender).Tag = FChillActiveProfileIdx);
end;

procedure Tgoverlayform.UpdateVkNemuPresetHighlight;
var
  i, R, ActiveIdx: Integer;
  CurMin, CurMax, CurTo, CurDelay: Integer;
  CurUnfocus, IsLight, IsActive: Boolean;
  CurWake: string;
  PresetMin, PresetMax, PresetTo: array[0..2] of Integer;
  AccentTxt, NormalTxt, MutedTxt: TColor;
  HintText: string;
begin
  R := GetPrimaryMonitorRefreshHz;
  PresetMin[0] := Max(30, Round(R / 2)); PresetMax[0] := R;              PresetTo[0] := 5;  // Gaming
  PresetMin[1] := Max(30, R - 3);        PresetMax[1] := Max(30, R - 3); PresetTo[1] := 15; // eSports
  PresetMin[2] := 20;                    PresetMax[2] := 40;             PresetTo[2] := 3;  // Mobile

  if Assigned(FVkNemuIdleFpsSpin) then CurMin := FVkNemuIdleFpsSpin.Value else CurMin := 30;
  CurMax := GetActiveMangoHudMaxFps;
  if Assigned(FVkNemuTimeoutSpin) then CurTo := FVkNemuTimeoutSpin.Value else CurTo := 5;
  if Assigned(FVkNemuDelaySpin) then CurDelay := FVkNemuDelaySpin.Value else CurDelay := 0;
  if Assigned(FVkNemuInputCombo) then CurWake := LowerCase(Trim(FVkNemuInputCombo.Text)) else CurWake := 'all';
  if Assigned(FVkNemuUnfocusedToggle) then CurUnfocus := FVkNemuUnfocusedToggle.Checked else CurUnfocus := True;
  IsLight := CurrentTheme = tmLight;

  ActiveIdx := 3; // Custom by default
  for i := 0 to 2 do
    if (CurMin = PresetMin[i]) and (CurMax = PresetMax[i]) and (CurTo = PresetTo[i]) and
       (CurDelay = 0) and (CurWake = 'all') and CurUnfocus then
    begin
      ActiveIdx := i;
      Break;
    end;

  IsActive := (Assigned(FVkNemuToggle) and FVkNemuToggle.Checked) or (CurMax > 0);
  if IsActive then
  begin
    FLastChillProfileIdx := ActiveIdx;
    FChillActiveProfileIdx := ActiveIdx;
  end
  else
  begin
    FChillActiveProfileIdx := -1;
    ActiveIdx := -1;
  end;

  if Assigned(FFrameLimiterMasterToggle) then
  begin
    FSyncingFrameLimiterToggle := True;
    try
      FFrameLimiterMasterToggle.Checked := IsActive;
    finally
      FSyncingFrameLimiterToggle := False;
    end;
    FFrameLimiterMasterToggle.Invalidate;
  end;

  if IsLight then
  begin
    AccentTxt := RGBToColor(3, 105, 161);
    NormalTxt := RGBToColor(24, 28, 38);
    MutedTxt  := RGBToColor(100, 110, 130);
  end
  else
  begin
    AccentTxt := RGBToColor(125, 211, 252);
    NormalTxt := RGBToColor(232, 236, 245);
    MutedTxt  := RGBToColor(150, 160, 184);
  end;

  for i := 0 to 3 do
  begin
    if not Assigned(FChillProfileCards[i]) then Continue;
    if i <= 2 then
    begin
      if PresetMin[i] = PresetMax[i] then
        HintText := Format('%d FPS', [PresetMin[i]])
      else
        HintText := Format('%d–%d FPS', [PresetMin[i], PresetMax[i]]);
    end
    else
      HintText := 'Manual values';

    FChillProfileCards[i].Hint := HintText;
    FChillProfileCards[i].ShowHint := True;
    if Assigned(FChillProfileSubs[i]) then
    begin
      FChillProfileSubs[i].Caption := HintText;
      FChillProfileSubs[i].Visible := False;
    end;

    IsActive := (i = ActiveIdx);
    if Assigned(FChillProfileIcons[i]) then
    begin
      FChillProfileIcons[i].Font.Color := IfThen(IsActive, AccentTxt, MutedTxt);
      FChillProfileIcons[i].Hint := HintText;
      FChillProfileIcons[i].ShowHint := True;
    end;
    if Assigned(FChillProfileTitles[i]) then
    begin
      FChillProfileTitles[i].Font.Color := IfThen(IsActive, AccentTxt, NormalTxt);
      FChillProfileTitles[i].Hint := HintText;
      FChillProfileTitles[i].ShowHint := True;
    end;
    if Assigned(FChillProfileSubs[i]) then
      FChillProfileSubs[i].Font.Color := IfThen(IsActive, AccentTxt, MutedTxt);

    FChillProfileCards[i].Invalidate;
  end;
end;

procedure Tgoverlayform.VkNemuPresetClick(Sender: TObject);
const
  PRESET_FPS: array[1..4] of Integer = (15, 30, 20, 15);
  PRESET_TO:  array[1..4] of Integer = (2, 3, 1, 60);
var
  Idx: Integer;
  WasLoading: Boolean;
begin
  if not (Sender is TBitBtn) then Exit;
  Idx := TBitBtn(Sender).Tag;
  if (Idx < 0) or (Idx > 4) then Exit;

  if Idx = 0 then
  begin
    if Assigned(FVkNemuCheckBox) then FVkNemuCheckBox.Checked := False;
    if Assigned(FVkNemuToggle) then FVkNemuToggle.Checked := False;
    VkNemuToggleChange(Sender);
    Exit;
  end;

  WasLoading := FLoadingConfig;
  FLoadingConfig := True;
  try
    if Assigned(FVkNemuIdleFpsSpin) then FVkNemuIdleFpsSpin.Value := PRESET_FPS[Idx];
    if Assigned(FVkNemuTimeoutSpin) then FVkNemuTimeoutSpin.Value := PRESET_TO[Idx];
    if Assigned(FVkNemuDelaySpin) then FVkNemuDelaySpin.Value := 0;
    if Assigned(FVkNemuInputCombo) then FVkNemuInputCombo.ItemIndex := 0; // 'all'
    if Assigned(FVkNemuUnfocusedCheckBox) then FVkNemuUnfocusedCheckBox.Checked := True;
    if Assigned(FVkNemuUnfocusedToggle) then FVkNemuUnfocusedToggle.Checked := True;
    if Assigned(FVkNemuCheckBox) then FVkNemuCheckBox.Checked := True;
    if Assigned(FVkNemuToggle) then FVkNemuToggle.Checked := True;
  finally
    FLoadingConfig := WasLoading;
  end;
  VkNemuToggleChange(Sender);
end;

procedure Tgoverlayform.frameLimiterTabSheetShow(Sender: TObject);
begin
  if PerfLogEnabled then PerfLog('tab_show', 0, 'frame_limiter');
  if Assigned(FFADock) then
    FFADock.UpdateForTab(True, True, False);
  LoadVkNemuConfig;
  if (FMangoHudEngine = mheNext) and Assigned(FMangoHudNextUi) then
    FMangoHudNextUi.LoadConfig;
  SyncChillLimitsFromState;
  ApplyFrameLimiterTheme;
  ReflowFrameLimiterTab;
end;

procedure Tgoverlayform.FrameLimiterScrollBoxResize(Sender: TObject);
begin
  if GSuppressLayoutReflow then Exit;
  ReflowFrameLimiterTab;
end;

procedure Tgoverlayform.ReflowFrameLimiterTab;
const
  MARGIN = 10;
  GAP = 10;
var
  AvailW, ContentW, LeftX, Y, i, CardW, CardGap: Integer;
  ColW, Col1X, Col2X, Col3X, ColGap, NemuCtrlH, LimitsH, Row1Y, Row2Y, SliderW: Integer;
begin
  if not Assigned(FFrameLimiterScrollBox) then Exit;
  AvailW := Max(360, FFrameLimiterScrollBox.ClientWidth);
  ContentW := AvailW - MARGIN * 2;
  if ContentW < 300 then ContentW := AvailW - 8;
  LeftX := MARGIN;

  Y := MARGIN;

  // Card 1: Radeon Chill-style Profiles (Gaming / eSports / Mobile / Custom)
  if Assigned(FFrameLimiterHeaderCard) then
  begin
    FFrameLimiterHeaderCard.SetBounds(LeftX, Y, ContentW, 132);
    if Assigned(FFrameLimiterIconBox) then FFrameLimiterIconBox.Visible := False;
    if Assigned(FVkNemuHeaderTitleLbl) then FVkNemuHeaderTitleLbl.Visible := False;
    if Assigned(FVkNemuHeaderSubLbl) then FVkNemuHeaderSubLbl.Visible := False;
    if Assigned(FVkNemuVerBadgePanel) then FVkNemuVerBadgePanel.Visible := False;
    if Assigned(FVkNemuToggleBtn) then FVkNemuToggleBtn.Visible := False;

    if Assigned(FFrameLimiterPresetsLbl) then
    begin
      FFrameLimiterPresetsLbl.Caption := 'Profiles';
      FFrameLimiterPresetsLbl.Font.Size := 10;
      FFrameLimiterPresetsLbl.SetBounds(16, 10, Max(80, ContentW - 92), 20);
    end;

    if Assigned(FFrameLimiterMasterToggle) then
    begin
      ColW := FFrameLimiterMasterToggle.GetOptimalWidth;
      if ColW < 40 then ColW := 44;
      FFrameLimiterMasterToggle.SetBounds(ContentW - 16 - ColW, 8, ColW, 22);
    end;

    CardGap := 10;
    CardW := Max(72, (ContentW - 32 - CardGap * 3) div 4);
    for i := 0 to 3 do
    begin
      if Assigned(FChillProfileCards[i]) then
      begin
        FChillProfileCards[i].SetBounds(16 + i * (CardW + CardGap), 36, CardW, 82);
        if Assigned(FChillProfileIcons[i]) then
          FChillProfileIcons[i].SetBounds(4, 10, CardW - 8, 40);
        if Assigned(FChillProfileTitles[i]) then
          FChillProfileTitles[i].SetBounds(4, 52, CardW - 8, 20);
        if Assigned(FChillProfileSubs[i]) then
          FChillProfileSubs[i].Visible := False;
        FChillProfileCards[i].Invalidate;
      end;
    end;
    for i := 0 to 4 do
      if Assigned(FVkNemuPresetBtns[i]) then
        FVkNemuPresetBtns[i].Visible := False;
    Inc(Y, 132 + GAP);
  end;

  // Card 2: Unified FPS Limits (Min FPS = vkNemu, Max FPS = MangoHud)
  if Assigned(FChillLimitsCard) then
  begin
    LimitsH := 146;
    if Assigned(FChillMangoWarnLbl) and FChillMangoWarnLbl.Visible then
      Inc(LimitsH, 24);
    FChillLimitsCard.SetBounds(LeftX, Y, ContentW, LimitsH);
    if Assigned(FChillLimitsHdr) then
      FChillLimitsHdr.SetBounds(16, 10, ContentW - 32, 20);

    Row1Y := 40;
    Row2Y := 92;
    SliderW := Max(100, ContentW - 32 - 200 - 156);

    // Min FPS row
    if Assigned(FChillMinTitleLbl) then FChillMinTitleLbl.SetBounds(16, Row1Y, 190, 18);
    if Assigned(FChillMinSubLbl) then FChillMinSubLbl.SetBounds(16, Row1Y + 18, 190, 14);
    if Assigned(FChillMinSlider) then FChillMinSlider.SetBounds(216, Row1Y + 4, SliderW, 26);
    if Assigned(FVkNemuIdleFpsSpin) then
    begin
      FVkNemuIdleFpsSpin.AutoSize := False;
      FVkNemuIdleFpsSpin.Constraints.MinHeight := 28;
      FVkNemuIdleFpsSpin.Constraints.MaxHeight := 28;
      FVkNemuIdleFpsSpin.SetBounds(216 + SliderW + 10, Row1Y + 3, 72, 28);
    end;
    if Assigned(FChillMinUnitLbl) then FChillMinUnitLbl.SetBounds(216 + SliderW + 92, Row1Y + 9, 50, 16);

    // Max FPS row
    if Assigned(FChillMaxTitleLbl) then FChillMaxTitleLbl.SetBounds(16, Row2Y, 190, 18);
    if Assigned(FChillMaxSubLbl) then FChillMaxSubLbl.SetBounds(16, Row2Y + 18, 190, 14);
    if Assigned(FChillMaxSlider) then FChillMaxSlider.SetBounds(216, Row2Y + 4, SliderW, 26);
    if Assigned(FChillMaxSpin) then
    begin
      FChillMaxSpin.AutoSize := False;
      FChillMaxSpin.Constraints.MinHeight := 28;
      FChillMaxSpin.Constraints.MaxHeight := 28;
      FChillMaxSpin.SetBounds(216 + SliderW + 10, Row2Y + 3, 72, 28);
    end;
    if Assigned(FChillMaxUnitLbl) then FChillMaxUnitLbl.SetBounds(216 + SliderW + 92, Row2Y + 9, 54, 16);

    if Assigned(FChillMangoWarnLbl) and FChillMangoWarnLbl.Visible then
      FChillMangoWarnLbl.SetBounds(216, Row2Y + 36, Max(160, ContentW - 232), 18);

    Inc(Y, LimitsH + GAP);
  end;

  // Card 3: vkNemu Parameters (compact balanced 3-column layout)
  if Assigned(FFrameLimiterParamsCard) then
  begin
    FFrameLimiterParamsCard.SetBounds(LeftX, Y, ContentW, 174);
    if Assigned(FFrameLimiterParamsHdr) then
    begin
      FFrameLimiterParamsHdr.Caption := 'Idle Limiter Behavior (vkNemu)';
      FFrameLimiterParamsHdr.Font.Size := 10;
      FFrameLimiterParamsHdr.SetBounds(16, 10, ContentW - 32, 20);
    end;

    if Assigned(FVkNemuSec) then
    begin
      FVkNemuSec.SetBounds(1, 34, ContentW - 2, 136);
      if Assigned(FVkNemuDivider) then FVkNemuDivider.Visible := False;
      if Assigned(FVkNemuSectionLbl) then FVkNemuSectionLbl.Visible := False;
      if Assigned(FVkNemuIdleFpsLbl) then FVkNemuIdleFpsLbl.Visible := False;
      if Assigned(FVkNemuIdleFpsHelp) then FVkNemuIdleFpsHelp.Visible := False;

      Col1X := 15;
      ColGap := 16;
      ColW := Max(100, (ContentW - 32 - ColGap * 2) div 3);
      Col2X := Col1X + ColW + ColGap;
      Col3X := Col2X + ColW + ColGap;

      NemuCtrlH := 30;
      if Assigned(FVkNemuInputCombo) and (FVkNemuInputCombo.Height > 24) and (FVkNemuInputCombo.Height <= 34) then
        NemuCtrlH := FVkNemuInputCombo.Height;

      // Single balanced Row 1: Timeout | Wake Input Trigger | Resume Delay
      if Assigned(FVkNemuTimeoutLbl) then
      begin
        FVkNemuTimeoutLbl.Caption := 'Timeout (seconds)';
        FVkNemuTimeoutLbl.SetBounds(Col1X, 4, ColW, 16);
      end;
      if Assigned(FVkNemuTimeoutSpin) then
      begin
        FVkNemuTimeoutSpin.AutoSize := False;
        FVkNemuTimeoutSpin.Constraints.MinHeight := NemuCtrlH;
        FVkNemuTimeoutSpin.Constraints.MaxHeight := NemuCtrlH;
        FVkNemuTimeoutSpin.SetBounds(Col1X, 22, ColW, NemuCtrlH);
      end;
      if Assigned(FVkNemuTimeoutHelp) then
        FVkNemuTimeoutHelp.SetBounds(Col1X, 22 + NemuCtrlH + 3, ColW, 14);

      if Assigned(FVkNemuInputLbl) then
      begin
        FVkNemuInputLbl.Caption := 'Wake Input Trigger';
        FVkNemuInputLbl.SetBounds(Col2X, 4, ColW, 16);
      end;
      if Assigned(FVkNemuInputCombo) then
      begin
        FVkNemuInputCombo.Constraints.MinHeight := NemuCtrlH;
        FVkNemuInputCombo.Constraints.MaxHeight := NemuCtrlH;
        FVkNemuInputCombo.SetBounds(Col2X, 22, ColW, NemuCtrlH);
      end;
      if Assigned(FVkNemuInputHelp) then
        FVkNemuInputHelp.SetBounds(Col2X, 22 + NemuCtrlH + 3, ColW, 14);

      if Assigned(FVkNemuDelayLbl) then
      begin
        FVkNemuDelayLbl.Caption := 'Resume Delay (seconds)';
        FVkNemuDelayLbl.SetBounds(Col3X, 4, ColW, 16);
      end;
      if Assigned(FVkNemuDelaySpin) then
      begin
        FVkNemuDelaySpin.AutoSize := False;
        FVkNemuDelaySpin.Constraints.MinHeight := NemuCtrlH;
        FVkNemuDelaySpin.Constraints.MaxHeight := NemuCtrlH;
        FVkNemuDelaySpin.SetBounds(Col3X, 22, ColW, NemuCtrlH);
      end;
      if Assigned(FVkNemuDelayHelp) then
        FVkNemuDelayHelp.SetBounds(Col3X, 22 + NemuCtrlH + 3, ColW, 14);

      // Divider + Row 2: Cap on window unfocus
      if Assigned(FFrameLimiterParamsDiv) then
        FFrameLimiterParamsDiv.SetBounds(15, 76, ContentW - 32, 1);

      if Assigned(FVkNemuUnfocusedToggle) then
      begin
        FVkNemuUnfocusedToggle.Left := 15;
        FVkNemuUnfocusedToggle.Top := 86;
        FVkNemuUnfocusedToggle.Width := FVkNemuUnfocusedToggle.GetOptimalWidth;
      end;
      if Assigned(FVkNemuUnfocusedHelp) then
      begin
        FVkNemuUnfocusedHelp.Caption := 'Immediately drop to Min FPS when the game window loses focus.';
        FVkNemuUnfocusedHelp.SetBounds(15, 110, ContentW - 32, 16);
      end;
    end;
    Inc(Y, 174 + GAP);
  end;

  // Live State Transition Flow Diagram below parameters
  if Assigned(FVkNemuFlowCard) then
  begin
    FVkNemuFlowCard.SetBounds(LeftX, Y, ContentW, 96);
    Inc(Y, 96 + GAP);
  end;

  // Hide Software Status card
  if Assigned(FFrameLimiterStatusCard) then
    FFrameLimiterStatusCard.Visible := False;

  // Only show the vertical scrollbar if content actually overflows the viewport
  if Assigned(FFrameLimiterBgPanel) then
  begin
    FFrameLimiterBgPanel.Width := AvailW;
    FFrameLimiterBgPanel.Height := Max(FFrameLimiterScrollBox.ClientHeight, Y);
    FFrameLimiterScrollBox.VertScrollBar.Visible := (Y > FFrameLimiterScrollBox.ClientHeight);
  end;
end;

procedure Tgoverlayform.ActiveTabShow(Sender: TObject);
begin
  if FSwitchingNavSection then Exit;
  FActiveTabPrepared := False;
  PrepareActiveTabShow;
end;

procedure Tgoverlayform.BeginTabVisibilityBatch;
begin
  if not Assigned(goverlayPageControl) then Exit;
  goverlayPageControl.DisableAlign;
  {$IFDEF LCLqt6}
  if goverlayPageControl.HandleAllocated then
    QWidget_setUpdatesEnabled(TQtWidget(goverlayPageControl.Handle).Widget, False);
  {$ENDIF}
end;

procedure Tgoverlayform.EndTabVisibilityBatch;
begin
  if not Assigned(goverlayPageControl) then Exit;
  goverlayPageControl.EnableAlign;
  {$IFDEF LCLqt6}
  if goverlayPageControl.HandleAllocated then
    QWidget_setUpdatesEnabled(TQtWidget(goverlayPageControl.Handle).Widget, True);
  {$ENDIF}
end;

procedure Tgoverlayform.PrepareActiveTabShow(AForce: Boolean = False);
begin
  if not Assigned(goverlayPageControl) then Exit;
  if (not AForce) and FActiveTabPrepared and
     (FPreparedTab = goverlayPageControl.ActivePage) then
    Exit;
  FPreparedTab := goverlayPageControl.ActivePage;
  FActiveTabPrepared := True;
  if goverlayPageControl.ActivePage = losslessScalingTabSheet then
    losslessScalingTabSheetShow(nil)
  else if Assigned(frameLimiterTabSheet) and
          (goverlayPageControl.ActivePage = frameLimiterTabSheet) then
    frameLimiterTabSheetShow(nil)
  else if goverlayPageControl.ActivePage = optiscalerTabSheet then
    optiscalerTabSheetShow(nil)
  else if goverlayPageControl.ActivePage = vkbasaltTabSheet then
    vkbasaltTabSheetShow(nil)
  else if Assigned(reshadeTabSheet) and
          (goverlayPageControl.ActivePage = reshadeTabSheet) then
    reshadeTabSheetShow(nil)
  else if goverlayPageControl.ActivePage = vksumiTabSheet then
    vkSumiTabSheetShow(nil)
  else if goverlayPageControl.ActivePage = tweaksTabSheet then
    tweaksTabSheetShow(nil)
  else if Assigned(launchArgsTabSheet) and
          (goverlayPageControl.ActivePage = launchArgsTabSheet) then
    launchArgsTabSheetShow(nil)
  else if goverlayPageControl.ActivePage = presetTabSheet then
    presetTabSheetShow(nil)
  else if goverlayPageControl.ActivePage = visualTabSheet then
    visualTabSheetShow(nil)
  else if goverlayPageControl.ActivePage = performanceTabSheet then
    performanceTabSheetShow(nil)
  else if goverlayPageControl.ActivePage = metricsTabSheet then
    metricsTabSheetShow(nil)
  else if goverlayPageControl.ActivePage = extrasTabSheet then
    extrasTabSheetShow(nil)
  else if Assigned(benchmarksTabSheet) and
          (goverlayPageControl.ActivePage = benchmarksTabSheet) then
    benchmarksTabSheetShow(nil)
  else if IsActivePageMangoHudNext and Assigned(FMangoHudNextUi) then
  begin
    if Assigned(FFADock) then FFADock.UpdateForTab(True, True, False);
    FMangoHudNextUi.Reflow(goverlayPanel.ClientWidth, goverlayPanel.ClientHeight);
  end;
end;

procedure Tgoverlayform.goverlayPageControlChange(Sender: TObject);
begin
  if Assigned(FTabAnimator) then
    FTabAnimator.CancelAndSnap;
  if Assigned(FMangoHudNextUi) then
    FMangoHudNextUi.CancelMuralAnim;
  if Assigned(FGamepadNav) then
    FGamepadNav.NotifyContextChanged;
  if FSwitchingNavSection then
    Exit;

  if goverlayPageControl.ActivePage <> losslessScalingTabSheet then
    FLastLosslessShowTick := 0;
  if goverlayPageControl.ActivePage <> optiscalerTabSheet then
    FLastOptiScalerShowTick := 0;

  PrepareActiveTabShow;

  UpdateToolMissingDependencyBanners;
  if Assigned(FFADock) and FFADock.Visible then
    FFADock.BringToFront;
  if Assigned(FGamepadNav) and Assigned(FGamepadNav.HintBar) then
    FGamepadNav.HintBar.Reposition;
  TriggerTabEntranceAnimation;
end;

procedure Tgoverlayform.TriggerTabEntranceAnimation;
var
  CurTab: TTabSheet;
begin
  if (not Assigned(FTabAnimator)) or (not Assigned(goverlayPageControl)) then Exit;
  CurTab := goverlayPageControl.ActivePage;
  if (not Assigned(CurTab)) or (CurTab = FLastAnimatedTab) then Exit;
  FLastAnimatedTab := CurTab;

  if IsReducedMotionMode then
  begin
    if Assigned(FMangoHudNextUi) then
      FMangoHudNextUi.CancelMuralAnim;
    FTabAnimator.CancelAndSnap;
    Exit;
  end;

  // Exclude MangoHud Next Designer (heavy interactive canvas & anchored panels)
  if Assigned(nextDesignerTabSheet) and (CurTab = nextDesignerTabSheet) then
    Exit;

  // Coordinate MangoHud Next Themes mural via its own timer (no competing timers)
  if Assigned(nextPresetTabSheet) and (CurTab = nextPresetTabSheet) then
  begin
    if Assigned(FMangoHudNextUi) then
      FMangoHudNextUi.PlayMuralEntrance;
    Exit;
  end;

  // Custom-painted TPaintBox tabs
  if Assigned(tweaksTabSheet) and (CurTab = tweaksTabSheet) then
  begin
    if Assigned(FTweaksHelper) and Assigned(FTweaksPaintBox) then
      FTabAnimator.StartForPaintBox(FTweaksPaintBox, @TTweaksMD3Helper(FTweaksHelper).SetAnimOffsetY);
    Exit;
  end;

  if Assigned(launchArgsTabSheet) and (CurTab = launchArgsTabSheet) then
  begin
    if Assigned(FTweaksHelper) and Assigned(FArgsPaintBox) then
      FTabAnimator.StartForPaintBox(FArgsPaintBox, @TTweaksMD3Helper(FTweaksHelper).SetAnimOffsetY);
    Exit;
  end;

  if Assigned(benchmarksTabSheet) and (CurTab = benchmarksTabSheet) then
  begin
    if Assigned(FPasPlotPanel) then
      FTabAnimator.StartForControlsAndPaintBox(
        [FPasPlotPanel.KpiCardAvgFps, FPasPlotPanel.KpiCardLows,
         FPasPlotPanel.KpiCardFrametime, FPasPlotPanel.KpiCardPower],
        FPasPlotPanel.ChartPaintBox,
        @FPasPlotPanel.SetAnimOffsetY);
    Exit;
  end;

  // Card-panel tabs (Home, Games, MangoHud Classic, MangoHud Next Settings,
  // vkBasalt, ReShade, vkSumi, OptiScaler, Lossless Scaling, Benchmarks)
  FTabAnimator.StartForTab(CurTab);
end;

procedure Tgoverlayform.AnimateTabMethodChange(ATab: TTabSheet; AExcludeCtrl: TControl = nil);
begin
  if (not Assigned(FTabAnimator)) or (not Assigned(ATab)) or (not ATab.Showing) then Exit;
  if FLoadingConfig then Exit;
  if IsReducedMotionMode then
  begin
    FTabAnimator.CancelAndSnap;
    Exit;
  end;
  FTabAnimator.StartForTab(ATab, AExcludeCtrl);
end;

procedure Tgoverlayform.optiscalerTabSheetShow(Sender: TObject);
begin
  if FLoadingConfig then Exit;
  if (Sender <> nil) and Assigned(FTabAnimator) and FTabAnimator.Active then Exit;
  if (Sender <> nil) and (FActiveGameName = FLastOptiScalerGame) and
     (GetTickCount64 - FLastOptiScalerShowTick < 250) then
  begin
    if Assigned(FFADock) then FFADock.UpdateForTab(False, True, False);
    Exit;
  end;
  FLastOptiScalerShowTick := GetTickCount64;
  FLastOptiScalerGame := FActiveGameName;
  if PerfLogEnabled then PerfLog('tab_show', 0, 'optiscaler');

  UpdateTabModulePlaceholders;
  if not TConfigManager.IsModuleEnabled(MODULE_UPSCALERS) then
    Exit;

  FLastLosslessShowTick := 0;
  FLoadingConfig := True;
  try
    if Assigned(FLosslessScalingHelper) then
      TLosslessScalingTabHelper(FLosslessScalingHelper).LoadLosslessConfig;
    LoadOptiScalerConfig;
    fsrversionComboBoxChange(nil);
    ApplyToolEnabledState(2, FNavToolEnabled[2]);
    UpdateGlobalEnableMenuItemVisibility;
    TSidebarNavHelper(FNavHelper).SetSaveBtnEnabled(True);
    if Assigned(FFADock) then FFADock.UpdateForTab(False, True, False);
    ReflowOptiScalerTabNew(0);
  finally
    FLoadingConfig := False;
  end;
  if Assigned(FOptiscalerUpdate) and (optversionComboBox.ItemIndex <> 2) then
    FOptiscalerUpdate.CheckForUpdatesOnClick;
end;

procedure Tgoverlayform.InitLosslessScalingTab;
begin
  if Assigned(FLosslessScalingHelper) then
    TLosslessScalingTabHelper(FLosslessScalingHelper).InitLosslessScalingTab;
end;

procedure Tgoverlayform.ReflowLosslessScalingTab(AContentW: Integer);
begin
  if Assigned(FLosslessScalingHelper) then
    TLosslessScalingTabHelper(FLosslessScalingHelper).ReflowLosslessScalingTab(AContentW);
end;

procedure Tgoverlayform.losslessScalingTabSheetShow(Sender: TObject);
begin
  if PerfLogEnabled then PerfLog('tab_show', 0, 'lossless');
  UpdateTabModulePlaceholders;
  if not TConfigManager.IsModuleEnabled(MODULE_FRAMEGENERATION) then
    Exit;

  if FLoadingConfig then Exit;
  if (FActiveGameName = FLastLosslessGame) and (GetTickCount64 - FLastLosslessShowTick < 50) then
  begin
    if Assigned(FFADock) then FFADock.UpdateForTab(True, True, False);
    Exit;
  end;
  FLastLosslessShowTick := GetTickCount64;
  FLastLosslessGame := FActiveGameName;

  FLoadingConfig := True;
  try
    if Assigned(FLosslessScalingHelper) then
    begin
      TLosslessScalingTabHelper(FLosslessScalingHelper).LoadLosslessConfig;
      if Assigned(TLosslessScalingTabHelper(FLosslessScalingHelper).DllPathEdit) then
      begin
        TLosslessScalingTabHelper(FLosslessScalingHelper).DllPathEdit.SelStart := 0;
        TLosslessScalingTabHelper(FLosslessScalingHelper).DllPathEdit.SelLength := 0;
      end;
    end;
    ApplyToolEnabledState(2, FNavToolEnabled[2]);
    if Assigned(FLosslessScalingHelper) then
      TLosslessScalingTabHelper(FLosslessScalingHelper).UpdateControlsEnabled;
    UpdateGlobalEnableMenuItemVisibility;
    TSidebarNavHelper(FNavHelper).SetSaveBtnEnabled(True);
    if Assigned(FFADock) then FFADock.UpdateForTab(True, True, False);
    ReflowLosslessScalingTab(Max(1, Self.ClientWidth - goverlayPaintBox.Width));
  finally
    FLoadingConfig := False;
  end;
end;


// ============================================================================
// METRICS TAB — modern card redesign
// ============================================================================

procedure Tgoverlayform.InitMetricsTab;
begin
  TMangoHudUiHelper(FMangoHelper).InitMetricsTab;
end;

procedure Tgoverlayform.ReflowMetricsTab(AContentW: Integer);
begin
  TMangoHudUiHelper(FMangoHelper).ReflowMetricsTab(AContentW);
end;

procedure Tgoverlayform.ReflowExtrasTab(AContentW: Integer);
begin
  TMangoHudUiHelper(FMangoHelper).ReflowExtrasTab(AContentW);
end;

procedure Tgoverlayform.InitTweaksCards;
begin
  TTweaksMD3Helper(FTweaksHelper).InitTweaksCards;
end;

procedure Tgoverlayform.InitVkBasaltTab;
begin
  TVkBasaltTabHelper(FBasaltHelper).InitVkBasaltTab;
end;

procedure Tgoverlayform.ReflowVkBasaltTab(AContentW: Integer);
begin
  TVkBasaltTabHelper(FBasaltHelper).ReflowVkBasaltTab(AContentW);
end;

procedure Tgoverlayform.ReflowVkSumiTab(AContentW: Integer);
begin
  TVkBasaltTabHelper(FBasaltHelper).ReflowVkSumiTab(AContentW);
end;

procedure Tgoverlayform.ReflowSliderInSection(ASec: TPanel; AIndex: Integer);
const
  SEC_PAD = 8;
  LBL_W   = 100;
var
  AvailW: Integer;
begin
  if not Assigned(FVsTrackbars[AIndex]) then Exit;
  AvailW := ASec.Width - 2 * SEC_PAD;
  FVsTrackbars[AIndex].Left  := SEC_PAD + LBL_W;
  if Assigned(FVsValLabels[AIndex]) then
  begin
    FVsValLabels[AIndex].Left  := AvailW - 40;
    FVsTrackbars[AIndex].Width := FVsValLabels[AIndex].Left - FVsTrackbars[AIndex].Left - 8;
  end;
end;

// ============================================================================
// GAMES TAB — Steam installed games grid
// ============================================================================
// VKBASALT RESHADE EFFECTS — MD3-style owner-drawn list with toggles
// ============================================================================

procedure Tgoverlayform.VkReshadeMD3Paint(Sender: TObject);
begin
  TVkBasaltTabHelper(FBasaltHelper).VkReshadeMD3Paint(Sender);
end;

procedure Tgoverlayform.VkReshadeMD3MouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  TVkBasaltTabHelper(FBasaltHelper).VkReshadeMD3MouseMove(Sender, Shift, X, Y);
end;

procedure Tgoverlayform.VkReshadeMD3MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  TVkBasaltTabHelper(FBasaltHelper).VkReshadeMD3MouseDown(Sender, Button, Shift, X, Y);
end;

procedure Tgoverlayform.VkReshadeMD3MouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
begin
  TVkBasaltTabHelper(FBasaltHelper).VkReshadeMD3MouseWheel(Sender, Shift, WheelDelta, MousePos, Handled);
end;

procedure Tgoverlayform.VkReshadeMD3ScrollChange(Sender: TObject);
begin
  TVkBasaltTabHelper(FBasaltHelper).VkReshadeMD3ScrollChange(Sender);
end;

procedure Tgoverlayform.InitGamesTab;
begin
  TGamesTabHelper(FGamesHelper).InitGamesTab;
end;
function Tgoverlayform.GetAppBaseDir: string;
var
  AppDir, BinaryDir: string;
begin
  AppDir := GetEnvironmentVariable('APPDIR');
  if AppDir <> '' then
    Result := IncludeTrailingPathDelimiter(AppDir) + 'bin/'
  else
  begin
    BinaryDir := ExtractFilePath(Application.ExeName);
    if DirectoryExists(BinaryDir + 'assets') or DirectoryExists(BinaryDir + 'data') then
      Result := BinaryDir
    else
      Result := ExtractFilePath(ExtractFileDir(Application.ExeName)) + 'share/goverlay/';
  end;
end;

procedure Tgoverlayform.GetSteamLibraries(Libraries: TStringList);
var
  HomeDir, VdfPath, LibPath, Line: string;
  VdfFile: TStringList;
  i, p1, p2, p3, p4: Integer;

  procedure AddLibrary(const APath: string);
  var
    Info, ExistingInfo: BaseUnix.Stat;
    j: Integer;
    ExistingPath: string;
  begin
    if not DirectoryExists(APath) then
      Exit;
    if BaseUnix.fpStat(APath, Info) <> 0 then
      Exit;
    // Check against already-added libraries using (st_dev, st_ino)
    for j := 0 to Libraries.Count - 1 do
    begin
      ExistingPath := Libraries[j];
      if (BaseUnix.fpStat(ExistingPath, ExistingInfo) = 0) and
         (Info.st_dev = ExistingInfo.st_dev) and
         (Info.st_ino = ExistingInfo.st_ino) then
        Exit; // same physical directory
    end;
    Libraries.Add(APath);
  end;

begin
  HomeDir := IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME'));

  // Native Steam
  AddLibrary(HomeDir + '.local/share/Steam/steamapps');

  // Flatpak Steam
  AddLibrary(HomeDir + '.var/app/com.valvesoftware.Steam/.local/share/Steam/steamapps');

  // Parse libraryfolders.vdf for additional library paths
  VdfPath := HomeDir + '.local/share/Steam/steamapps/libraryfolders.vdf';
  if not FileExists(VdfPath) then
    VdfPath := HomeDir + '.steam/steam/steamapps/libraryfolders.vdf';
  if not FileExists(VdfPath) then
    Exit;

  VdfFile := TStringList.Create;
  try
    VdfFile.LoadFromFile(VdfPath);
    for i := 0 to VdfFile.Count - 1 do
    begin
      Line := Trim(VdfFile[i]);
      if Copy(LowerCase(Line), 1, 6) = '"path"' then
      begin
        // Format: "path"    "/some/path"
        p1 := Pos('"', Line);
        p2 := PosEx('"', Line, p1 + 1);
        p3 := PosEx('"', Line, p2 + 1);
        p4 := PosEx('"', Line, p3 + 1);
        if (p3 > 0) and (p4 > p3) then
        begin
          LibPath := Copy(Line, p3 + 1, p4 - p3 - 1) + '/steamapps';
          AddLibrary(LibPath);
        end;
      end;
    end;
  finally
    VdfFile.Free;
  end;
end;

function Tgoverlayform.ParseAcfValue(const AContent, AKey: string): string;
var
  Lines: TStringList;
  Line, Pattern: string;
  i, p1, p2: Integer;
begin
  Result := '';
  Pattern := LowerCase('"' + AKey + '"');
  Lines := TStringList.Create;
  try
    Lines.Text := AContent;
    for i := 0 to Lines.Count - 1 do
    begin
      Line := Trim(Lines[i]);
      if Copy(LowerCase(Line), 1, Length(Pattern)) = Pattern then
      begin
        // Extract the second quoted value on this line
        p1 := Pos('"', Line);
        p2 := PosEx('"', Line, p1 + 1);
        p1 := PosEx('"', Line, p2 + 1);
        p2 := PosEx('"', Line, p1 + 1);
        if (p1 > 0) and (p2 > p1) then
        begin
          Result := Copy(Line, p1 + 1, p2 - p1 - 1);
          Exit;
        end;
      end;
    end;
  finally
    Lines.Free;
  end;
end;

// Applies the bottom gradient to a cover bitmap (raw byte access for speed).
function BreakGameName(const Name: string): string;
const
  MAX_CH = 19;
var
  Words: TStringList;
  Line, W: string;
  i: Integer;
begin
  Words := TStringList.Create;
  try
    Words.Delimiter := ' ';
    Words.StrictDelimiter := True;
    Words.DelimitedText := Name;
    Result := '';
    Line   := '';
    for i := 0 to Words.Count - 1 do
    begin
      W := Words[i];
      if Line = '' then
        Line := W
      else if Length(Line) + 1 + Length(W) <= MAX_CH then
        Line := Line + ' ' + W
      else
      begin
        if Result <> '' then Result := Result + LineEnding;
        Result := Result + Line;
        Line := W;
      end;
    end;
    if Line <> '' then
    begin
      if Result <> '' then Result := Result + LineEnding;
      Result := Result + Line;
    end;
  finally
    Words.Free;
  end;
end;

procedure Tgoverlayform.DrawCardRibbon(Bmp: TBitmap; BadgeMask: Integer);
begin
  TGamesTabHelper(FGamesHelper).DrawCardRibbon(Bmp, BadgeMask);
end;
procedure Tgoverlayform.LoadSteamGames;
begin
  TGamesTabHelper(FGamesHelper).LoadSteamGames;
end;
procedure Tgoverlayform.RefreshGameCards;
begin
  TGamesTabHelper(FGamesHelper).RefreshGameCards;
end;
procedure Tgoverlayform.UpdateGameCardBadge(const AGameName: string);
begin
  if Assigned(FGamesHelper) then
    TGamesTabHelper(FGamesHelper).UpdateGameCardBadge(AGameName);
end;

function Tgoverlayform.CloneGlobalConfigToGame(const AGameName: string; const AGamePath: string): Boolean;
begin
  if Assigned(FGamesHelper) then
    Result := TGamesTabHelper(FGamesHelper).CloneGlobalConfigToGame(AGameName, AGamePath)
  else
    Result := False;
end;

procedure Tgoverlayform.GameCardCloneGlobalClick(Sender: TObject);
begin
  if Assigned(FGamesHelper) then
    TGamesTabHelper(FGamesHelper).GameCardCloneGlobalClick(Sender);
end;

procedure Tgoverlayform.GameCardSetCoverClick(Sender: TObject);
begin
  if Assigned(FGamesHelper) then
    TGamesTabHelper(FGamesHelper).GameCardSetCoverClick(Sender);
end;

procedure Tgoverlayform.GameCardSetCoverUrlClick(Sender: TObject);
begin
  if Assigned(FGamesHelper) then
    TGamesTabHelper(FGamesHelper).GameCardSetCoverUrlClick(Sender);
end;

procedure Tgoverlayform.GameCardResetCoverClick(Sender: TObject);
begin
  if Assigned(FGamesHelper) then
    TGamesTabHelper(FGamesHelper).GameCardResetCoverClick(Sender);
end;

procedure Tgoverlayform.CloneGlobalDockMenuItemClick(Sender: TObject);
begin
  if FActiveGameName = '' then Exit;

  if MessageDlg('Goverlay',
                Format('Overwrite current configuration for "%s" with global settings?', [FActiveGameName]),
                mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;

  if CloneGlobalConfigToGame(FActiveGameName) then
  begin
    LoadGameToggleStates;

    if (goverlayPageControl.ActivePage = presetTabSheet) or
       (goverlayPageControl.ActivePage = visualTabSheet) or
       (goverlayPageControl.ActivePage = performanceTabSheet) or
       (goverlayPageControl.ActivePage = metricsTabSheet) or
       (goverlayPageControl.ActivePage = extrasTabSheet) then
    begin
      LoadMangoHudConfig;
    end
    else if (goverlayPageControl.ActivePage = vkbasaltTabSheet) or
            (goverlayPageControl.ActivePage = vksumiTabSheet) then
    begin
      LoadVkBasaltConfig;
    end
    else if goverlayPageControl.ActivePage = optiscalerTabSheet then
    begin
      if Assigned(FOptiscalerUpdate) then
      begin
        FOptiscalerUpdate.FGModPath := GetGameConfigDir(FActiveGameName);
        try
          FOptiscalerUpdate.LoadVersionsFromFile;
          FOptiscalerUpdate.InitializeTab;
          RefreshOsStatusDots;
        except
        end;
      end;
      LoadOptiScalerConfig;
    end
    else if (goverlayPageControl.ActivePage = tweaksTabSheet) or (goverlayPageControl.ActivePage = launchArgsTabSheet) then
    begin
      LoadTweaksFromFGMod;
    end
    else if goverlayPageControl.ActivePage = losslessScalingTabSheet then
    begin
      losslessScalingTabSheetShow(nil);
    end;

    FLaunchCommand := GetLaunchCommand;
    if Assigned(commandPaintBox) then
      commandPaintBox.Invalidate;

    SendNotification('Goverlay', 'Global configurations cloned successfully for ' + FActiveGameName, GetIconFile);
  end;
end;
function Tgoverlayform.GetMangoHudVersion: string;
begin
  Result := THomeTabHelper(FHomeHelper).GetMangoHudVersion;
end;

function Tgoverlayform.GetVkBasaltVersion: string;
begin
  Result := THomeTabHelper(FHomeHelper).GetVkBasaltVersion;
end;

function Tgoverlayform.GetVkSumiVersion: string;
begin
  Result := THomeTabHelper(FHomeHelper).GetVkSumiVersion;
end;

function Tgoverlayform.GetVkNemuVersion: string;
begin
  Result := THomeTabHelper(FHomeHelper).GetVkNemuVersion;
end;

procedure Tgoverlayform.RefreshHomeVkNemuStatus;
begin
  if Assigned(FHomeHelper) then
    THomeTabHelper(FHomeHelper).RefreshHomeVkNemuStatus;
end;

function Tgoverlayform.FindBinPath(const BinName: string): string;
begin
  Result := THomeTabHelper(FHomeHelper).FindBinPath(BinName);
end;

function Tgoverlayform.FindLibPath(const LibName: string): string;
begin
  Result := THomeTabHelper(FHomeHelper).FindLibPath(LibName);
end;

procedure Tgoverlayform.HomeDiagramPaint(Sender: TObject);
begin
  THomeTabHelper(FHomeHelper).HomeDiagramPaint(Sender);
end;

procedure Tgoverlayform.HomeBtnRowResize(Sender: TObject);
begin
  THomeTabHelper(FHomeHelper).HomeBtnRowResize(Sender);
end;

procedure Tgoverlayform.HomeGlobalBtnClick(Sender: TObject);
begin
  THomeTabHelper(FHomeHelper).HomeGlobalBtnClick(Sender);
end;

procedure Tgoverlayform.HomeGameBtnClick(Sender: TObject);
begin
  THomeTabHelper(FHomeHelper).HomeGameBtnClick(Sender);
end;

procedure Tgoverlayform.HomeGlobalBtnEnter(Sender: TObject);
begin
  THomeTabHelper(FHomeHelper).HomeGlobalBtnEnter(Sender);
end;

procedure Tgoverlayform.HomeGlobalBtnLeave(Sender: TObject);
begin
  THomeTabHelper(FHomeHelper).HomeGlobalBtnLeave(Sender);
end;

procedure Tgoverlayform.HomeGameBtnEnter(Sender: TObject);
begin
  THomeTabHelper(FHomeHelper).HomeGameBtnEnter(Sender);
end;

procedure Tgoverlayform.HomeGameBtnLeave(Sender: TObject);
begin
  THomeTabHelper(FHomeHelper).HomeGameBtnLeave(Sender);
end;

procedure Tgoverlayform.ClearConfigBtnClick(Sender: TObject);
begin
  THomeTabHelper(FHomeHelper).ClearConfigBtnClick(Sender);
end;

procedure Tgoverlayform.ClearConfigBtnEnter(Sender: TObject);
begin
  THomeTabHelper(FHomeHelper).ClearConfigBtnEnter(Sender);
end;

procedure Tgoverlayform.ClearConfigBtnLeave(Sender: TObject);
begin
  THomeTabHelper(FHomeHelper).ClearConfigBtnLeave(Sender);
end;

procedure Tgoverlayform.HomeChannelComboChange(Sender: TObject);
begin
  THomeTabHelper(FHomeHelper).HomeChannelComboChange(Sender);
end;

procedure Tgoverlayform.RefreshHomeModuleStatus;
begin
  THomeTabHelper(FHomeHelper).RefreshHomeModuleStatus;
end;

procedure Tgoverlayform.RefreshHomeOptiStatus;
begin
  THomeTabHelper(FHomeHelper).RefreshHomeOptiStatus;
end;

procedure Tgoverlayform.RefreshHomeMakoStatus;
begin
  if Assigned(FHomeHelper) then
    THomeTabHelper(FHomeHelper).RefreshHomeMakoStatus;
end;

procedure Tgoverlayform.RefreshHomeDeps;
begin
  InvalidateDependenciesCache;
  THomeTabHelper(FHomeHelper).RefreshHomeDeps;
end;

procedure Tgoverlayform.BuildVkSumiTab;
begin
  TVkBasaltTabHelper(FBasaltHelper).BuildVkSumiTab;
end;

procedure Tgoverlayform.VkSumiSliderChange(Sender: TObject);
begin
  TVkBasaltTabHelper(FBasaltHelper).VkSumiSliderChange(Sender);
end;

procedure Tgoverlayform.InitHomeTab;
begin
  THomeTabHelper(FHomeHelper).InitHomeTab;
end;

procedure Tgoverlayform.ShowHomeTab(Sender: TObject);
begin
  THomeTabHelper(FHomeHelper).ShowHomeTab(Sender);
end;

procedure Tgoverlayform.ReflowGamesGrid;
begin
  TGamesTabHelper(FGamesHelper).ReflowGamesGrid;
end;
procedure Tgoverlayform.GamesScrollBoxResize(Sender: TObject);
begin
  TGamesTabHelper(FGamesHelper).GamesScrollBoxResize(Sender);
end;
procedure Tgoverlayform.GamesEmptySpaceClick(Sender: TObject);
begin
  TGamesTabHelper(FGamesHelper).GamesEmptySpaceClick(Sender);
end;
procedure Tgoverlayform.GameCardMouseEnter(Sender: TObject);
begin
  TGamesTabHelper(FGamesHelper).GameCardMouseEnter(Sender);
end;
procedure Tgoverlayform.GameCardMouseLeave(Sender: TObject);
begin
  TGamesTabHelper(FGamesHelper).GameCardMouseLeave(Sender);
end;
procedure Tgoverlayform.GameCardClick(Sender: TObject);
begin
  TGamesTabHelper(FGamesHelper).GameCardClick(Sender);
end;
procedure Tgoverlayform.GameCardMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  TGamesTabHelper(FGamesHelper).GameCardMouseUp(Sender, Button, Shift, X, Y);
end;
procedure Tgoverlayform.GameCardOpenFolderClick(Sender: TObject);
begin
  TGamesTabHelper(FGamesHelper).GameCardOpenFolderClick(Sender);
end;
procedure Tgoverlayform.GameCardOpenPrefixClick(Sender: TObject);
begin
  TGamesTabHelper(FGamesHelper).GameCardOpenPrefixClick(Sender);
end;
procedure Tgoverlayform.GameCardUninstallClick(Sender: TObject);
begin
  TGamesTabHelper(FGamesHelper).GameCardUninstallClick(Sender);
end;
procedure Tgoverlayform.AddNonSteamFolderClick(Sender: TObject);
begin
  TGamesTabHelper(FGamesHelper).AddNonSteamFolderClick(Sender);
end;
procedure Tgoverlayform.ShowRemoveFoldersMenu(Sender: TObject; X, Y: Integer);
begin
  TGamesTabHelper(FGamesHelper).ShowRemoveFoldersMenu(Sender, X, Y);
end;
procedure Tgoverlayform.ShowGamesPopupMenu;
begin
  TGamesTabHelper(FGamesHelper).ShowGamesPopupMenu;
end;
procedure Tgoverlayform.RemoveFolderMenuItemClick(Sender: TObject);
begin
  TGamesTabHelper(FGamesHelper).RemoveFolderMenuItemClick(Sender);
end;
procedure Tgoverlayform.LoadNonSteamFolders(var ACardIndex: Integer;
  const ACardsPerRow, ARowMargin: Integer);
begin
  TGamesTabHelper(FGamesHelper).LoadNonSteamFolders(ACardIndex, ACardsPerRow, ARowMargin);
end;
function Tgoverlayform.SanitizeFileName(const AName: string): string;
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

function Tgoverlayform.CleanGameNameForSearch(const AName: string): string;
var
  i: Integer;
begin
  Result := AName;

  // Replace underscores and hyphens with spaces
  Result := StringReplace(Result, '_', ' ', [rfReplaceAll]);
  Result := StringReplace(Result, '-', ' - ', [rfReplaceAll]);

  // Insert spaces in CamelCase / PascalCase
  // e.g. "HorizonChaseTurbo" -> "Horizon Chase Turbo"
  i := 2;
  while i <= Length(Result) do
  begin
    if (Result[i] in ['A'..'Z']) and (Result[i-1] in ['a'..'z']) then
    begin
      // Lowercase followed by uppercase: e.g. "HorizonC" -> "Horizon C"
      Insert(' ', Result, i);
      Inc(i, 2);
    end
    else if (Result[i] in ['A'..'Z']) and (i > 1) and
            (Result[i-1] in ['A'..'Z']) and
            (i < Length(Result)) and (Result[i+1] in ['a'..'z']) then
    begin
      // Insert space before last capital in a run followed by lowercase
      // e.g. "HOTWHEELSUnleashed" -> "HOTWHEELS Unleashed"
      Insert(' ', Result, i);
      Inc(i, 2);
    end
    else
      Inc(i);
  end;

  // All-uppercase long names: try common game-title words
  // e.g. "HOTWHEELSUNLEASHED" -> "HOT WHEELS UNLEASHED"
  if (Length(Result) > 8) and (Result = UpperCase(Result)) then
  begin
    Result := InsertSpacesInUppercase(Result);
  end;

  // Expand common abbreviations (longer matches must come first)
  Result := StringReplace(Result, 'GTAV', 'Grand Theft Auto V', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, 'GTA', 'Grand Theft Auto', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, 'RDR2', 'Red Dead Redemption 2', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, 'RDR', 'Red Dead Redemption', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, 'COD', 'Call of Duty', [rfReplaceAll, rfIgnoreCase]);
  Result := StringReplace(Result, 'NFS', 'Need for Speed', [rfReplaceAll, rfIgnoreCase]);

  // Clean up multiple spaces
  while Pos('  ', Result) > 0 do
    Result := StringReplace(Result, '  ', ' ', [rfReplaceAll]);

  Result := Trim(Result);
end;

function Tgoverlayform.InsertSpacesInUppercase(const AName: string): string;
const
  COMMON_WORDS: array[0..88] of string = (
    'HOT','WHEELS','UNLEASHED','WHEEL','GRAND','THEFT','AUTO',
    'ENHANCED','DEFINITIVE','EDITION','REMASTERED','REMAKE','DELUXE',
    'ULTIMATE','COMPLETE','COLLECTION','GAME','YEAR','STANDARD',
    'SPECIAL','LEGENDARY','BATTLE','FIELD','MODERN','WARFARE',
    'KNIGHT','ARKHAM','CITY','ASYLUM','ORIGINS','ORIGIN',
    'REVENGE','REVOLUTION','EVOLUTION','INFAMOUS','SECOND',
    'SON','INFINITE','ADVANCED','BLACK','GATE','FRONTIER',
    'DEVELOPER','STUDIO','INTERACTIVE','SOFTWARE','DARK',
    'SOULS','BLOOD','BORNE','SEKIRO','ELDEN','RING',
    'HORIZON','CHASE','TURBO','ZERO','DAWN','FORBIDDEN',
    'WEST','GHOST','RUNNER','LOOP','HERO','CONTROL',
    'RETURNAL','SPIDER','MAN','MILES','MORALES','RATCHET',
    'CLANK','DEMON','SLAYER','DOOM','ETERNAL','WOLFENSTEIN',
    'YOUNG','BLOOD','NEW','ORDER','COLOSSUS','SHADOW',
    'TOMB','RAIDER','LAST','US','PART','UNCHARTED'
  );
var
  i, w, WordLen: Integer;
  Found: Boolean;
begin
  Result := AName;
  i := 1;
  while i <= Length(Result) do
  begin
    Found := False;
    // Try longest words first
    for w := Low(COMMON_WORDS) to High(COMMON_WORDS) do
    begin
      WordLen := Length(COMMON_WORDS[w]);
      if (i + WordLen - 1 <= Length(Result)) and
         (Copy(Result, i, WordLen) = COMMON_WORDS[w]) then
      begin
        if (i > 1) and (Result[i-1] <> ' ') then
        begin
          Insert(' ', Result, i);
          Inc(i);
        end;
        Inc(i, WordLen);
        Found := True;
        Break;
      end;
    end;
    if not Found then
      Inc(i);
  end;
  Result := Trim(Result);
end;

// ============================================================================
// Web image search fallback (Bing, no API key required)
// ============================================================================

function Tgoverlayform.SearchWebCover(const AGameName, ACachePath: string): Boolean;
begin
  Result := TGamesTabHelper(FGamesHelper).SearchWebCover(AGameName, ACachePath);
end;
function Tgoverlayform.SearchSteamStoreGame(const AGameName: string; out AAppId: string): Boolean;
begin
  Result := TGamesTabHelper(FGamesHelper).SearchSteamStoreGame(AGameName, AAppId);
end;
function Tgoverlayform.DownloadSteamCover(const AAppId, ACachePath: string): Boolean;
begin
  Result := TGamesTabHelper(FGamesHelper).DownloadSteamCover(AAppId, ACachePath);
end;
function Tgoverlayform.GetGameConfigDir(const AGameName: string): string;
var
  GameDirName: string;
begin
  if AGameName = '' then
    GameDirName := 'global'
  else
    GameDirName := SanitizeFileName(AGameName);

  // Use the centralized Flatpak-aware helper so game configs are stored in
  // the same location whether Goverlay is running natively or as Flatpak.
  Result := IncludeTrailingPathDelimiter(TConfigManager.GetHostDataDir) +
            'goverlay/gameconfig/' + GameDirName + '/';
end;

function Tgoverlayform.GetGameLogDir(const AGameName: string): string;
var
  BaseLogs: string;
begin
  BaseLogs := IncludeTrailingPathDelimiter(TConfigManager.GetHostDataDir) + 'goverlay/logs/';
  if AGameName = '' then
    Result := BaseLogs
  else
    Result := BaseLogs + SanitizeFileName(AGameName) + '/';
end;

function Tgoverlayform.IsActiveGameUsingCustomProfile: Boolean;
begin
  Result := (FActiveGameName <> '') and
            ((not FRuntimeProfile) or IsGameProfileEnabled(GetGameConfigDir(FActiveGameName)));
end;

function Tgoverlayform.GetEffectiveGameName: string;
begin
  if IsActiveGameUsingCustomProfile then
    Result := FActiveGameName
  else
    Result := '';
end;

function Tgoverlayform.GetEffectiveConfigDir: string;
begin
  Result := GetGameConfigDir(GetEffectiveGameName);
end;

procedure Tgoverlayform.SyncActiveConfigFilePaths;
var
  GameCfgDir: string;
begin
  if IsActiveGameUsingCustomProfile then
  begin
    GameCfgDir := GetGameConfigDir(FActiveGameName);
    MANGOHUDCFGFILE := GameCfgDir + 'MangoHud.conf';
    VKBASALTCFGFILE := GameCfgDir + 'vkBasalt.conf';
    VKSUMICFGFILE   := GameCfgDir + 'vkSumi.conf';
  end
  else
  begin
    MANGOHUDCFGFILE := GetGameConfigDir('') + 'MangoHud.conf';
    VKBASALTCFGFILE := IncludeTrailingPathDelimiter(GetVkBasaltConfigDir()) + 'vkBasalt.conf';
    VKSUMICFGFILE   := IncludeTrailingPathDelimiter(GetVkSumiConfigDir()) + 'vkSumi.conf';
  end;
end;

procedure Tgoverlayform.ReloadActiveProfileUI;
var
  WasLoading: Boolean;
begin
  if Assigned(autoSaveTimer) then
    autoSaveTimer.Enabled := False;
  WasLoading := FLoadingConfig;
  FLoadingConfig := True;
  try
    SyncActiveConfigFilePaths;
    LoadGameToggleStates;
    LoadMangoHudConfig;
    FLoadingConfig := True;
    LoadVkBasaltConfig;
    FLoadingConfig := True;
    LoadVkSumiConfig;
    FLoadingConfig := True;
    LoadVkNemuConfig;
    FLoadingConfig := True;
    if Assigned(FReshadeHelper) then
    begin
      try
        TReshadeTabHelper(FReshadeHelper).LoadConfig;
      except
      end;
      FLoadingConfig := True;
    end;
    if Assigned(FOptiscalerUpdate) then
    begin
      FOptiscalerUpdate.FGModPath := GetEffectiveConfigDir;
      try
        FOptiscalerUpdate.LoadVersionsFromFile;
        FOptiscalerUpdate.InitializeTab;
        RefreshOsStatusDots;
      except
        on E: Exception do
          WriteLn('[WARN] ReloadActiveProfileUI: could not reload OptiScaler status - ', E.Message);
      end;
      FLoadingConfig := True;
    end;
    if Assigned(FLosslessScalingHelper) then
    begin
      try
        TLosslessScalingTabHelper(FLosslessScalingHelper).LoadLosslessConfig;
      except
        on E: Exception do
          WriteLn('[WARN] ReloadActiveProfileUI: could not reload Lossless config - ', E.Message);
      end;
      FLoadingConfig := True;
    end;
    if Assigned(FOptiScalerHelper) then
    begin
      try
        TOptiScalerTabHelper(FOptiScalerHelper).LoadOptiScalerConfig;
      except
        on E: Exception do
          WriteLn('[WARN] ReloadActiveProfileUI: could not reload OptiScaler config - ', E.Message);
      end;
      FLoadingConfig := True;
    end;
    if Assigned(FTweaksHelper) then
    begin
      try
        LoadTweaksFromFGMod;
      except
        on E: Exception do
          WriteLn('[WARN] ReloadActiveProfileUI: could not reload Tweaks config - ', E.Message);
      end;
      FLoadingConfig := True;
    end;
    FLaunchCommand := GetLaunchCommand;
    if Assigned(commandPaintBox) then
      commandPaintBox.Invalidate;
    UpdateGameProfileStatusUI;
  finally
    FLoadingConfig := WasLoading;
  end;
  if Assigned(autoSaveTimer) then
    autoSaveTimer.Enabled := False;
end;

function Tgoverlayform.GetMangoHudContextDir: string;
begin
  if IsActiveGameUsingCustomProfile then
    Result := GetGameConfigDir(FActiveGameName)
  else
    Result := IncludeTrailingPathDelimiter(GetMangoHudConfigDir());
end;

function Tgoverlayform.SaveMangoHudConfigToFile(const ADestFile: string): Boolean;
var
  GameCfgDir, DestDir: string;
  ConfigLines: TStringList;
begin
  Result := False;
  if Trim(ADestFile) = '' then Exit;

  EnsureActiveGameProfilePromoted;
  GameCfgDir := GetGameConfigDir(FActiveGameName);
  if not DirectoryExists(GameCfgDir) then
    ForceDirectories(GameCfgDir);
  MANGOHUDCFGFILE := GameCfgDir + 'MangoHud.conf';

  SaveMangoHudConfig;
  notificationLabel.Visible := False;
  FLaunchCommand := GetLaunchCommand;
  commandPaintBox.Invalidate;
  SyncBlacklistToMangoHud;

  if not FileExists(MANGOHUDCFGFILE) then
  begin
    ShowMessage(rsMangoHudConfigMissing);
    Exit;
  end;

  DestDir := ExtractFileDir(ADestFile);
  if (DestDir <> '') and not DirectoryExists(DestDir) then
    ForceDirectories(DestDir);

  if ExpandFileName(ADestFile) <> ExpandFileName(MANGOHUDCFGFILE) then
  begin
    ConfigLines := TStringList.Create;
    try
      ConfigLines.LoadFromFile(MANGOHUDCFGFILE);
      ConfigLines.SaveToFile(ADestFile);
    finally
      ConfigLines.Free;
    end;
  end;

  SendNotification('MangoHud', 'Configuration saved to: ' + ADestFile, GetIconFile);
  Result := True;
end;

procedure Tgoverlayform.SaveMangoHudConfigDialog;
var
  SaveDlg: TSaveDialog;
  ContextDir, DestFile: string;
begin
  ContextDir := GetMangoHudContextDir;
  if not DirectoryExists(ContextDir) then
    ForceDirectories(ContextDir);

  SaveDlg := TSaveDialog.Create(Self);
  try
    SaveDlg.Title := 'Save MangoHud configuration';
    SaveDlg.Filter := 'Configuration files (*.conf)|*.conf|All files (*.*)|*.*';
    SaveDlg.DefaultExt := 'conf';
    SaveDlg.InitialDir := ExcludeTrailingPathDelimiter(ContextDir);
    SaveDlg.FileName := 'custom.conf';
    SaveDlg.Options := SaveDlg.Options + [ofOverwritePrompt];
    if SaveDlg.Execute then
    begin
      DestFile := SaveDlg.FileName;
      if ExtractFileExt(DestFile) = '' then
        DestFile := DestFile + '.conf';
      SaveMangoHudConfigToFile(DestFile);
    end;
  finally
    SaveDlg.Free;
  end;
end;

function Tgoverlayform.LoadMangoHudConfigFromFile(const ASourceFile: string): Boolean;
var
  GameCfgDir: string;
  ConfigLines: TStringList;
begin
  Result := False;
  if (Trim(ASourceFile) = '') or not FileExists(ASourceFile) then Exit;

  EnsureActiveGameProfilePromoted;
  GameCfgDir := GetGameConfigDir(FActiveGameName);
  if not DirectoryExists(GameCfgDir) then
    ForceDirectories(GameCfgDir);
  MANGOHUDCFGFILE := GameCfgDir + 'MangoHud.conf';

  if ExpandFileName(ASourceFile) <> ExpandFileName(MANGOHUDCFGFILE) then
  begin
    ConfigLines := TStringList.Create;
    try
      ConfigLines.LoadFromFile(ASourceFile);
      ConfigLines.SaveToFile(MANGOHUDCFGFILE);
    finally
      ConfigLines.Free;
    end;
  end;

  LoadMangoHudConfig;
  FActiveLayoutCard := 4;
  if Assigned(FMangoHelper) then
  begin
    UpdatePresetCardVisuals;
    TMangoHudUiHelper(FMangoHelper).SyncAllToggles;
  end;
  FLaunchCommand := GetLaunchCommand;
  commandPaintBox.Invalidate;
  SendNotification('Goverlay', 'MangoHud configuration loaded: ' + ExtractFileName(ASourceFile), GetIconFile);
  Result := True;
end;

procedure Tgoverlayform.LoadMangoHudConfigDialog;
var
  OpenDlg: TOpenDialog;
  ContextDir: string;
begin
  ContextDir := GetMangoHudContextDir;
  OpenDlg := TOpenDialog.Create(Self);
  try
    OpenDlg.Title := 'Select MangoHud configuration file (*.conf)';
    OpenDlg.Filter := 'Configuration files (*.conf)|*.conf|All files (*.*)|*.*';
    if DirectoryExists(ContextDir) then
      OpenDlg.InitialDir := ExcludeTrailingPathDelimiter(ContextDir);
    if OpenDlg.Execute then
      LoadMangoHudConfigFromFile(OpenDlg.FileName);
  finally
    OpenDlg.Free;
  end;
end;

function Tgoverlayform.FindFileInDir(const ADir, AFileName: string): string;
var
  Files: TStringList;
begin
  Result := '';
  if not DirectoryExists(ADir) then Exit;
  Files := FindAllFiles(ADir, AFileName, True);
  try
    if Files.Count > 0 then
      Result := Files[0];
  finally
    Files.Free;
  end;
end;

// Returns 'MANGOHUD_CONFIGFILE=<effective_config>/MangoHud.conf ' when a custom
// game profile or global profile config exists so vkcube/pascube previews match
// the effective settings shown in the UI.
function Tgoverlayform.GetMangoHudConfigEnvPrefix: string;
var
  CfgFile, SystemCfgFile: string;
begin
  if IsActiveGameUsingCustomProfile then
    Result := 'MANGOHUD_CONFIGFILE="' + GetGameConfigDir(FActiveGameName) + 'MangoHud.conf" '
  else
  begin
    CfgFile := GetGameConfigDir('') + 'MangoHud.conf';
    if FileExists(CfgFile) then
      Result := 'MANGOHUD_CONFIGFILE="' + CfgFile + '" '
    else
    begin
      SystemCfgFile := IncludeTrailingPathDelimiter(GetMangoHudConfigDir()) + 'MangoHud.conf';
      if FileExists(SystemCfgFile) then
        Result := 'MANGOHUD_CONFIGFILE="' + SystemCfgFile + '" '
      else if FActiveGameName <> '' then
        Result := 'MANGOHUD_CONFIGFILE="' + CfgFile + '" '
      else
        Result := '';
    end;
  end;
end;

// Returns MANGOHUD_CONFIGFILE + MANGOHUD=1 only when MangoHud is enabled.
function Tgoverlayform.GetMangoHudLaunchEnv: string;
begin
  if not FNavToolEnabled[0] then
    Result := 'MANGOHUD=0 DISABLE_MANGOHUD=1 MANGOHUD_NEXT=0 DISABLE_MANGOHUD_NEXT=1 '
  else if FMangoHudEngine = mheNext then
    Result := 'MANGOHUD_NEXT=1 DISABLE_MANGOHUD=1 '
  else
    Result := GetMangoHudConfigEnvPrefix + 'MANGOHUD=1 DISABLE_MANGOHUD_NEXT=1 ';
end;

// Returns VKBASALT_CONFIG_FILE + ENABLE_VKBASALT=1 only when vkBasalt is enabled and active.
function Tgoverlayform.GetVkBasaltLaunchEnv: string;
begin
  if not IsVkBasaltActive then
    Result := 'ENABLE_VKBASALT=0 DISABLE_VKBASALT=1 '
  else
    Result := GetVkBasaltConfigEnvPrefix + 'ENABLE_VKBASALT=1 ';
end;

// Returns VKPOST_CONFIG_FILE + ENABLE_VKPOST=1 only when vkPost is enabled and active.
function Tgoverlayform.GetVkPostLaunchEnv: string;
begin
  if not IsVkPostActive then
    Result := 'ENABLE_VKPOST=0 DISABLE_VKPOST=1 '
  else
    Result := GetVkPostConfigEnvPrefix + 'ENABLE_VKPOST=1 ';
end;

function Tgoverlayform.GetVkPostConfigEnvPrefix: string;
begin
  if IsActiveGameUsingCustomProfile then
    Result := 'VKPOST_CONFIG_FILE="' + GetGameConfigDir(FActiveGameName) + 'vkPost.conf" '
  else
    Result := 'VKPOST_CONFIG_FILE="' + TConfigManager.GetVkPostConfigFile + '" ';
end;

// Returns VKSUMI_CONFIG_FILE + ENABLE_VKSUMI=1 only when vkSumi is enabled and customized.
function Tgoverlayform.GetVkSumiLaunchEnv: string;
begin
  if not IsVkSumiActive then
    Result := 'ENABLE_VKSUMI=0 DISABLE_VKSUMI=1 '
  else
    Result := GetVkSumiConfigEnvPrefix + 'ENABLE_VKSUMI=1 ';
end;

function Tgoverlayform.GetVkBasaltConfigEnvPrefix: string;
begin
  if IsActiveGameUsingCustomProfile then
    Result := 'VKBASALT_CONFIG_FILE="' + GetGameConfigDir(FActiveGameName) + 'vkBasalt.conf" '
  else
    Result := '';
end;

function Tgoverlayform.GetVkSumiConfigEnvPrefix: string;
begin
  if IsActiveGameUsingCustomProfile then
    Result := 'VKSUMI_CONFIG_FILE="' + GetGameConfigDir(FActiveGameName) + 'vkSumi.conf" '
  else
    Result := '';
end;

function Tgoverlayform.GetLosslessScalingLaunchEnv: string;
var
  EnvStr: string;
begin
  Result := '';
  if not FNavToolEnabled[2] then
    Exit;
  if Assigned(FLosslessScalingHelper) then
  begin
    EnvStr := TLosslessScalingTabHelper(FLosslessScalingHelper).BuildEnvLine;
    if EnvStr <> '' then
      Result := EnvStr + ' ';
  end;
end;

function Tgoverlayform.GetTweaksLaunchEnv: string;
var
  ConfigPath: string;
  Ini: TIniFile;
  EnvList: TStringList;
  i, p: Integer;
  Key, Val, Line, EnvResult: string;
begin
  Result := '';
  if not FNavToolEnabled[3] then Exit;

  ConfigPath := GetEffectiveConfigDir + 'bgmod.conf';
  if not FileExists(ConfigPath) then Exit;

  EnvList := TStringList.Create;
  try
    Ini := TIniFile.Create(ConfigPath);
    try
      Ini.ReadSectionValues('Env', EnvList);
    finally
      Ini.Free;
    end;

    EnvResult := '';
    for i := 0 to EnvList.Count - 1 do
    begin
      Line := EnvList[i];
      p := Pos('=', Line);
      if p > 0 then
      begin
        Key := Trim(Copy(Line, 1, p - 1));
        Val := Trim(Copy(Line, p + 1, MaxInt));
        if (Key = 'MANGOHUD_CONFIGFILE') or (Key = 'DXIL_SPIRV_CONFIG') or
           (Pos('LSFG_', Key) = 1) or (Pos('LSFGVK_', Key) = 1) or
           SameText(Key, 'game-performance') then
          Continue;

        if (Key <> '') and (Val <> '') then
          EnvResult := EnvResult + Key + '="' + Val + '" ';
      end;
    end;
    Result := EnvResult;
  finally
    EnvList.Free;
  end;
end;

function Tgoverlayform.GetLaunchCommand: string;
var
  Cmd, BgmodBin: string;
begin
  if FRuntimeProfile then
  begin
    BgmodBin := GetUnifiedBgmodPath;
    if (FActiveGameName <> '') and FActiveGameIsNonSteam and (Pos(' ', BgmodBin) = 0) then
      Cmd := BgmodBin + ' '
    else
      Cmd := '"' + BgmodBin + '" ';

    if not ((FActiveGameName <> '') and FActiveGameIsNonSteam) then
      Cmd := Cmd + LAUNCH_COMMAND_SUFFIX;

    Result := Cmd;
    FLaunchCommand := Cmd;
    Exit;
  end;

  if FActiveGameName <> '' then
  begin
    if FActiveGameIsNonSteam and (Pos(' ', GetGameConfigDir(FActiveGameName)) = 0) then
      Cmd := GetGameConfigDir(FActiveGameName) + 'bgmod '
    else
      Cmd := '"' + GetGameConfigDir(FActiveGameName) + 'bgmod" ';
  end
  else
    Cmd := '"' + GetGameConfigDir('') + 'bgmod" ';

  // Check if gamemode should be added (performance checkbox 0)
  if GetPerformanceCheckBox(0).Checked then
    Cmd := Cmd + ENV_GAMEMODERUN + ' ';

  // Suffix %command% for Steam launches
  if not ((FActiveGameName <> '') and FActiveGameIsNonSteam) then
    Cmd := Cmd + LAUNCH_COMMAND_SUFFIX;

  // RE Engine RT workaround suffix
  if Assigned(FReEngineRTCheckBox) and FReEngineRTCheckBox.Checked then
    Cmd := Cmd + LAUNCH_SUFFIX_WINE_DETECTION;

  Result := Cmd;
  FLaunchCommand := Cmd;
end;

function Tgoverlayform.GetPasCubeUncappedParam: string;
begin
  if (goverlayPageControl.ActivePage = losslessScalingTabSheet) or (GetLosslessScalingLaunchEnv <> '') then
    Result := ' --uncapped'
  else
    Result := '';
end;

function Tgoverlayform.GetPasCubeLosslessParam: string;
begin
  if (goverlayPageControl.ActivePage = losslessScalingTabSheet) or (GetLosslessScalingLaunchEnv <> '') then
    Result := ' --lossless-scaling'
  else
    Result := '';
end;

procedure Tgoverlayform.UpdateGameContextLabel;
begin
  // Game context label removed — active game is shown in the sidebar thumb instead
end;

procedure Tgoverlayform.PreviewBtnClick(Sender: TObject);
var
  AlreadyRunning: Boolean;
begin
  AlreadyRunning := IsProcessRunningPure('pascube') or IsProcessRunningPure('vkcube');
  if AlreadyRunning then
  begin
    StopCube;
    FBenchmarkTimer.Enabled := False;
    FBenchmarkWasRunning := False;
    FBenchmarkStarted := False;
    if Assigned(FFADock) then
      FFADock.PreviewRunning := False;
    Exit;
  end;

  // Flush debounced MangoHud Next autosave so a just-selected theme/layout
  // is already in MangoHud.yml when the preview cube launches.
  if (FMangoHudEngine = mheNext) and Assigned(FMangoHudNextUi) then
  begin
    FMangoHudNextUi.FlushPendingAutosave;
    if not FileExists(TConfigManager.GetMangoHudNextYamlPath) then
      FMangoHudNextUi.SaveConfig;
  end;

  if IsPasCubeAvailable then
  begin
    WarnIfVkSumiLsfgConflict;
    try
      DeleteFile(IncludeTrailingPathDelimiter(TConfigManager.GetGoverlayFolder) + 'benchmark_debug.log');
    except
    end;
    DbgLog('*** PREVIEW BUTTON CLICK - RUNNING PASCUBE ***');
    if GetLosslessScalingLaunchEnv <> '' then
      DbgLog('[LosslessScaling] ' + Trim(GetLosslessScalingLaunchEnv));
    RestoreIfMaximized;
    ExecuteGUICommand('killall pascube vkcube 2>/dev/null; true');
    Sleep(100);
    ExecuteGUICommand(GetMangoHudLaunchEnv + GetVkBasaltLaunchEnv + GetVkPostLaunchEnv + GetVkSumiLaunchEnv + GetVkNemuLaunchEnv + GetLosslessScalingLaunchEnv + GetTweaksLaunchEnv + GetGOverlayPackageEnv + GetPasCubeCommand + ' --version "' + GVERSION + '"' + GetPasCubeNicknameParam + GetPasCubeUncappedParam + GetPasCubeLosslessParam + ' &');
    FBenchmarkWasRunning := True;
    FBenchmarkStarted := False;
    FBenchmarkStartTicks := 0;
    FBenchmarkTimer.Enabled := True;
    if Assigned(FFADock) then
      FFADock.PreviewRunning := True;
  end
  else if IsCommandAvailable('vkcube') then
  begin
    RestoreIfMaximized;
    ExecuteGUICommand(GetMangoHudLaunchEnv + GetVkBasaltLaunchEnv + GetVkPostLaunchEnv + GetVkSumiLaunchEnv + GetLosslessScalingLaunchEnv + GetTweaksLaunchEnv + 'vkcube &');
    FBenchmarkWasRunning := True;
    FBenchmarkStarted := False;
    FBenchmarkStartTicks := 0;
    FBenchmarkTimer.Enabled := True;
    if Assigned(FFADock) then
      FFADock.PreviewRunning := True;
  end
  else
    SendNotification('Goverlay', 'PasCube and VkCube not found.', GetIconFile);
end;

procedure Tgoverlayform.ShowGameThumb(ACard: TPanel);
begin
  TGamesTabHelper(FGamesHelper).ShowGameThumb(ACard);
end;
procedure Tgoverlayform.LoadGlobalThumb;
begin
  TGamesTabHelper(FGamesHelper).LoadGlobalThumb;
end;
procedure Tgoverlayform.HideGameThumb;
begin
  if Assigned(FGamesHelper) then
    TGamesTabHelper(FGamesHelper).CancelCardFlyAnimation;
  LoadGlobalThumb;
end;

// ============================================================================
// Card hover brightness animation
// ============================================================================

procedure Tgoverlayform.ApplyCardBrightness(ACard: TPanel; BrightFactor: Integer);
begin
  TGamesTabHelper(FGamesHelper).ApplyCardBrightness(ACard, BrightFactor);
end;
procedure Tgoverlayform.ApplyAllCardsDim;
begin
  TGamesTabHelper(FGamesHelper).ApplyAllCardsDim;
end;
procedure Tgoverlayform.HoverTimerTick(Sender: TObject);
var
  NowTick, Elapsed, TickInterval: QWord;
  T, Ease: Double;
  Expand, ExpandIdx: Integer;
begin
  if not Assigned(FHoveredCard) then
  begin
    FHoverTimer.Enabled := False;
    Exit;
  end;

  // Skip animation tick if a reflow is currently running (avoids ChangeBounds loops)
  if FInReflow then
    Exit;

  NowTick := GetTickCount64;
  if FHoverLastTick > 0 then
    TickInterval := NowTick - FHoverLastTick
  else
    TickInterval := 0;
  FHoverLastTick := NowTick;
  if FHoverStartTick = 0 then
    FHoverStartTick := NowTick;
  Elapsed := NowTick - FHoverStartTick;

  if PerfLogEnabled then
    PerfLog('hover_tick', TickInterval, Format('elapsed=%d target=%.1f',
      [Elapsed, FHoverTargetExpand]));

  T := Elapsed / HOVER_ANIM_MS;
  if T >= 1.0 then
    T := 1.0;
  Ease := 1.0 - Power(1.0 - T, 3);
  Expand := Round(FHoverStartExpand +
    (FHoverTargetExpand - FHoverStartExpand) * Ease);
  FHoverCurrentExpand := Expand;
  if SEL_EXPAND > 0 then
    FHoverBrightness := Round(Expand * 100 / SEL_EXPAND);

  FHoveredCard.SetBounds(
    FHoverBaseLeft - Expand,
    FHoverBaseTop  - Expand,
    CARD_W + 2 * Expand,
    CARD_H + 2 * Expand);
  for ExpandIdx := 0 to FHoveredCard.ControlCount - 1 do
    if (FHoveredCard.Controls[ExpandIdx] is TImage) and
       (FHoveredCard.Controls[ExpandIdx].Tag <> 9990) then
    begin
      TImage(FHoveredCard.Controls[ExpandIdx]).SetBounds(
        0, 0, CARD_W + 2 * Expand, CARD_H + 2 * Expand);
      if FHoveredCard.Controls[ExpandIdx].Tag = 9995 then Break;
    end;

  if T >= 1.0 then
  begin
    FHoverTimer.Enabled := False;
    if FHoverTargetExpand <= 0 then
    begin
      FHoveredCard.SetBounds(FHoverBaseLeft, FHoverBaseTop, CARD_W, CARD_H);
      for ExpandIdx := 0 to FHoveredCard.ControlCount - 1 do
        if (FHoveredCard.Controls[ExpandIdx] is TImage) and
           (FHoveredCard.Controls[ExpandIdx].Tag <> 9990) then
        begin
          TImage(FHoveredCard.Controls[ExpandIdx]).SetBounds(0, 0, CARD_W, CARD_H);
          if FHoveredCard.Controls[ExpandIdx].Tag = 9995 then Break;
        end;
      FHoverCurrentExpand := 0;
      FHoverBrightness := 0;
      FHoveredCard := nil;
    end
    else
    begin
      FHoverCurrentExpand := Round(FHoverTargetExpand);
      FHoverBrightness := 100;
    end;
  end;
end;

procedure Tgoverlayform.ResetCopyFeedback(Sender: TObject);
begin
  if Sender is TTimer then
  begin
    TTimer(Sender).Enabled := False;
    TTimer(Sender).Free;
  end;
  if Assigned(commandPaintBox) then
    commandPaintBox.Invalidate;
end;

procedure Tgoverlayform.commandPaintBoxClick(Sender: TObject);
var
  T: TTimer;
begin
  Clipbrd.Clipboard.AsText := GetLaunchCommand;
  FCommandCopiedTime := GetTickCount64;
  commandPaintBox.Invalidate;
  
  T := TTimer.Create(Self);
  T.Interval := 2000;
  T.OnTimer := @ResetCopyFeedback;
  T.Enabled := True;
end;

procedure Tgoverlayform.commandPaintBoxPaint(Sender: TObject);
const
  // GitHub Dark inspired palette
  CLR_BG         = $22161B;  // #161b22
  CLR_BORDER     = $FFA658;  // #58a6ff
  CLR_PATH       = $87E77E;  // #7ee787
  CLR_COMMAND    = $727BFF;  // #ff7b72
  CLR_ENVVAR     = $FFC079;  // #79c0ff
  CLR_KEYWORD    = $FFA8D2;  // #d2a8ff
  CLR_DEFAULT    = $D9D1C9;  // #c9d1d9
var
  PB: TPaintBox;
  R: TRect;
  S, Token: string;
  X, Y, i: Integer;
  IsCommandCopied: Boolean;
  CColor: TColor;
begin
  PB := TPaintBox(Sender);
  R := PB.ClientRect;

  // Background
  PB.Canvas.Brush.Color := CLR_BG;
  PB.Canvas.FillRect(R);

  // Border
  PB.Canvas.Pen.Color := CLR_BORDER;
  PB.Canvas.Rectangle(R);

  // Command text uses the full available height, vertically centered
  PB.Canvas.Font.Name  := 'DejaVu Sans Mono';
  PB.Canvas.Font.Size  := 9;
  PB.Canvas.Font.Style := [];

  S := GetLaunchCommand;
  if S = '' then S := 'envvars %command%';

  // Shrink font until the command fits (reserve 40 px for copy icon + margins)
  while (PB.Canvas.Font.Size > 7) and (PB.Canvas.TextWidth(S) > (R.Right - 40)) do
    PB.Canvas.Font.Size := PB.Canvas.Font.Size - 1;

  X := 10;
  Y := (PB.Height - PB.Canvas.TextHeight('A')) div 2;
  i := 1;
  while i <= Length(S) do
  begin
    while (i <= Length(S)) and (S[i] = ' ') do
    begin
      X := X + PB.Canvas.TextWidth(' ');
      Inc(i);
    end;
    if i > Length(S) then Break;

    Token := '';
    if S[i] = '"' then
    begin
      Token := '"';
      Inc(i);
      while (i <= Length(S)) and (S[i] <> '"') do
      begin
        Token := Token + S[i];
        Inc(i);
      end;
      if (i <= Length(S)) and (S[i] = '"') then
      begin
        Token := Token + '"';
        Inc(i);
      end;
      CColor := CLR_PATH; // green for quoted paths
    end
    else
    begin
      while (i <= Length(S)) and (S[i] <> ' ') do
      begin
        Token := Token + S[i];
        Inc(i);
      end;

      if Token = '%command%' then
        CColor := CLR_COMMAND          // coral for %command%
      else if Pos('=', Token) > 0 then
        CColor := CLR_ENVVAR           // blue for env vars
      else if (Token = '--') or (Token = 'env') or (Token = 'gamemoderun') then
        CColor := CLR_KEYWORD          // purple for keywords
      else
        CColor := CLR_DEFAULT;         // light gray for the rest
    end;

    PB.Canvas.Font.Color := CColor;
    PB.Canvas.TextOut(X, Y, Token);
    X := X + PB.Canvas.TextWidth(Token);
  end;

  // Copy feedback
  IsCommandCopied := (GetTickCount64 - FCommandCopiedTime) < 2000;

  if IsCommandCopied then
  begin
    PB.Canvas.Font.Color := clLime;
    PB.Canvas.Font.Style := [fsBold];
    PB.Canvas.TextOut(R.Right - PB.Canvas.TextWidth('Copied! ✓') - 10, Y, 'Copied! ✓');
    PB.Canvas.Font.Style := [];
  end
  else
  begin
    if Assigned(iconsImageList) then
      iconsImageList.Draw(PB.Canvas, R.Right - 24, (PB.Height - 16) div 2, 22);
  end;
end;

function Tgoverlayform.IsModuleEnabled(const AModuleName: string): Boolean;
begin
  Result := TConfigManager.IsModuleEnabled(AModuleName);
end;

procedure Tgoverlayform.SetModuleEnabled(const AModuleName: string;
  AEnabled: Boolean);
begin
  TConfigManager.SetModuleEnabled(AModuleName, AEnabled);
end;

procedure Tgoverlayform.CheckAndUpdateConfigVersion;
var
  IniFile: TIniFile;
  ConfigPath, ConfigDir: string;
begin
  try
    ConfigPath := GetConfigFilePath;
    ConfigDir := ExtractFilePath(ConfigPath);

    if not DirectoryExists(ConfigDir) then
      ForceDirectories(ConfigDir);

    IniFile := TIniFile.Create(ConfigPath);
    try
      TConfigManager.MigrateExistingInstallation(IniFile);
      // Always update config with the current version
      IniFile.WriteString('General', 'Version', GVERSION);
    finally
      IniFile.Free;
    end;
  except
    // Fail silently so startup isn't aborted
  end;
end;

procedure Tgoverlayform.LoadWindowGeometry;
var
  IniFile: TIniFile;
  ConfigPath, ConfigDir: string;
  W, H: Integer;
  IsMax: Boolean;
begin
  Constraints.MinWidth := 1045;
  Constraints.MinHeight := 683;
  try
    ConfigPath := GetConfigFilePath;
    ConfigDir := ExtractFilePath(ConfigPath);
    if not DirectoryExists(ConfigDir) or not FileExists(ConfigPath) then
      Exit;

    IniFile := TIniFile.Create(ConfigPath);
    try
      W := IniFile.ReadInteger('Window', 'Width', 0);
      H := IniFile.ReadInteger('Window', 'Height', 0);
      IsMax := IniFile.ReadBool('Window', 'Maximized', False);

      if (W >= Constraints.MinWidth) and (H >= Constraints.MinHeight) then
      begin
        Self.Width := W;
        Self.Height := H;
      end;

      if IsMax then
        Self.WindowState := wsMaximized;
    finally
      IniFile.Free;
    end;
  except
    // Fail silently so startup isn't aborted
  end;
end;

procedure Tgoverlayform.SaveWindowGeometry;
var
  IniFile: TIniFile;
  ConfigPath, ConfigDir: string;
  IsMax: Boolean;
begin
  try
    ConfigPath := GetConfigFilePath;
    ConfigDir := ExtractFilePath(ConfigPath);
    if not DirectoryExists(ConfigDir) then
      ForceDirectories(ConfigDir);

    IniFile := TIniFile.Create(ConfigPath);
    try
      IsMax := (Self.WindowState = wsMaximized);
      IniFile.WriteBool('Window', 'Maximized', IsMax);
      if not IsMax then
      begin
        IniFile.WriteInteger('Window', 'Width', Self.Width);
        IniFile.WriteInteger('Window', 'Height', Self.Height);
      end;
    finally
      IniFile.Free;
    end;
  except
    // Fail silently so startup isn't aborted
  end;
end;

procedure Tgoverlayform.LoadLaunchSplashConfig;
var
  IniFile: TIniFile;
  ConfigPath: string;
begin
  FShowLaunchSplash := True;
  try
    ConfigPath := GetConfigFilePath;
    if FileExists(ConfigPath) then
    begin
      IniFile := TIniFile.Create(ConfigPath);
      try
        FShowLaunchSplash := IniFile.ReadBool('General', 'ShowLaunchSplash', True);
      finally
        IniFile.Free;
      end;
    end;
  except
  end;
  if Assigned(FLaunchSplashItem) then
    FLaunchSplashItem.Checked := FShowLaunchSplash;
end;

procedure Tgoverlayform.SaveLaunchSplashConfig;
var
  IniFile: TIniFile;
  ConfigPath, ConfigDir, BgmodPath, SplashVal: string;
  BaseCfgDir, TargetConf: string;
  SearchRec: TSearchRec;
begin
  SplashVal := IfThen(FShowLaunchSplash, '1', '0');

  // 1. Save to goverlay.conf under [General] ShowLaunchSplash
  try
    ConfigPath := GetConfigFilePath;
    ConfigDir := ExtractFilePath(ConfigPath);
    if not DirectoryExists(ConfigDir) then
      ForceDirectories(ConfigDir);
    IniFile := TIniFile.Create(ConfigPath);
    try
      IniFile.WriteBool('General', 'ShowLaunchSplash', FShowLaunchSplash);
    finally
      IniFile.Free;
    end;
  except
  end;

  // 2. Save to global bgmod.conf and propagate to all existing per-game bgmod.conf files
  try
    BgmodPath := GetGameConfigDir('') + 'bgmod.conf';
    if DirectoryExists(ExtractFilePath(BgmodPath)) then
    begin
      IniFile := TIniFile.Create(BgmodPath);
      try
        IniFile.WriteString('Config', 'SHOW_LAUNCH_SPLASH', SplashVal);
      finally
        IniFile.Free;
      end;
    end;

    BaseCfgDir := IncludeTrailingPathDelimiter(TConfigManager.GetHostDataDir) + 'goverlay/gameconfig/';
    if DirectoryExists(BaseCfgDir) and (FindFirst(BaseCfgDir + '*', faDirectory, SearchRec) = 0) then
    begin
      try
        repeat
          if (SearchRec.Name <> '.') and (SearchRec.Name <> '..') and
             ((SearchRec.Attr and faDirectory) <> 0) and
             (LowerCase(SearchRec.Name) <> 'global') then
          begin
            TargetConf := IncludeTrailingPathDelimiter(BaseCfgDir + SearchRec.Name) + 'bgmod.conf';
            if FileExists(TargetConf) then
            begin
              try
                IniFile := TIniFile.Create(TargetConf);
                try
                  IniFile.WriteString('Config', 'SHOW_LAUNCH_SPLASH', SplashVal);
                finally
                  IniFile.Free;
                end;
              except
              end;
            end;
          end;
        until FindNext(SearchRec) <> 0;
      finally
        FindClose(SearchRec);
      end;
    end;

    // Ensure active game's bgmod.conf is written if its directory exists even when bgmod.conf did not exist yet
    if FActiveGameName <> '' then
    begin
      BgmodPath := GetGameConfigDir(FActiveGameName) + 'bgmod.conf';
      if DirectoryExists(ExtractFilePath(BgmodPath)) then
      begin
        IniFile := TIniFile.Create(BgmodPath);
        try
          IniFile.WriteString('Config', 'SHOW_LAUNCH_SPLASH', SplashVal);
        finally
          IniFile.Free;
        end;
      end;
    end;
  except
  end;
end;

procedure Tgoverlayform.LaunchSplashMenuItemClick(Sender: TObject);
begin
  if Assigned(FLaunchSplashItem) then
    FShowLaunchSplash := FLaunchSplashItem.Checked
  else
    FShowLaunchSplash := not FShowLaunchSplash;
  SaveLaunchSplashConfig;
end;

procedure Tgoverlayform.LoadRuntimeProfileConfig;
var
  IniFile: TIniFile;
  ConfigPath: string;
begin
  FRuntimeProfile := True;
  try
    ConfigPath := GetConfigFilePath;
    if FileExists(ConfigPath) then
    begin
      IniFile := TIniFile.Create(ConfigPath);
      try
        FRuntimeProfile := IniFile.ReadBool('General', GOVERLAY_KEY_RUNTIME_PROFILE, True);
      finally
        IniFile.Free;
      end;
    end;
  except
  end;
  if Assigned(FRuntimeProfileItem) then
    FRuntimeProfileItem.Checked := FRuntimeProfile;

  // Sync into global bgmod.conf only when it exists and disagrees
  try
    ConfigPath := GetGameConfigDir('') + 'bgmod.conf';
    if FileExists(ConfigPath) then
    begin
      IniFile := TIniFile.Create(ConfigPath);
      try
        if IniFile.ReadString('Config', BGMOD_KEY_RUNTIME_PROFILE, '') <> IfThen(FRuntimeProfile, '1', '0') then
          IniFile.WriteString('Config', BGMOD_KEY_RUNTIME_PROFILE, IfThen(FRuntimeProfile, '1', '0'));
      finally
        IniFile.Free;
      end;
    end;
  except
  end;
end;

procedure Tgoverlayform.SaveRuntimeProfileConfig;
var
  IniFile: TIniFile;
  ConfigPath: string;
begin
  try
    ConfigPath := GetConfigFilePath;
    ForceDirectories(ExtractFilePath(ConfigPath));
    IniFile := TIniFile.Create(ConfigPath);
    try
      IniFile.WriteBool('General', GOVERLAY_KEY_RUNTIME_PROFILE, FRuntimeProfile);
    finally
      IniFile.Free;
    end;
  except
  end;

  try
    ConfigPath := GetGameConfigDir('') + 'bgmod.conf';
    if DirectoryExists(ExtractFilePath(ConfigPath)) then
    begin
      IniFile := TIniFile.Create(ConfigPath);
      try
        IniFile.WriteString('Config', BGMOD_KEY_RUNTIME_PROFILE, IfThen(FRuntimeProfile, '1', '0'));
      finally
        IniFile.Free;
      end;
    end;
  except
  end;
end;

procedure Tgoverlayform.RuntimeProfileMenuItemClick(Sender: TObject);
begin
  if Assigned(FRuntimeProfileItem) then
    FRuntimeProfile := FRuntimeProfileItem.Checked
  else
    FRuntimeProfile := not FRuntimeProfile;
  SaveRuntimeProfileConfig;
  FLaunchCommand := GetLaunchCommand;
  if Assigned(commandPaintBox) then
    commandPaintBox.Invalidate;
  UpdateGameProfileStatusUI;
end;

procedure Tgoverlayform.LoadGamepadNavConfig;
var
  IniFile: TIniFile;
  ConfigPath: string;
begin
  FGamepadNavEnabled := True;
  try
    ConfigPath := GetConfigFilePath;
    if FileExists(ConfigPath) then
    begin
      IniFile := TIniFile.Create(ConfigPath);
      try
        FGamepadNavEnabled := IniFile.ReadBool('General', GOVERLAY_KEY_GAMEPAD_NAV, True);
      finally
        IniFile.Free;
      end;
    end;
  except
  end;
  if Assigned(FGamepadNavItem) then
    FGamepadNavItem.Checked := FGamepadNavEnabled;
  if Assigned(FGamepadNav) then
    FGamepadNav.Enabled := FGamepadNavEnabled;
  if Assigned(FGamepadPollTimer) then
    FGamepadPollTimer.Enabled := FGamepadNavEnabled and (GetEnvironmentVariable('GOVERLAY_TEST') <> '1');
end;

procedure Tgoverlayform.SaveGamepadNavConfig;
var
  IniFile: TIniFile;
  ConfigPath: string;
begin
  try
    ConfigPath := GetConfigFilePath;
    ForceDirectories(ExtractFilePath(ConfigPath));
    IniFile := TIniFile.Create(ConfigPath);
    try
      IniFile.WriteBool('General', GOVERLAY_KEY_GAMEPAD_NAV, FGamepadNavEnabled);
    finally
      IniFile.Free;
    end;
  except
  end;
end;

procedure Tgoverlayform.GamepadNavMenuItemClick(Sender: TObject);
begin
  if Assigned(FGamepadNavItem) then
    FGamepadNavEnabled := FGamepadNavItem.Checked
  else
    FGamepadNavEnabled := not FGamepadNavEnabled;
  SaveGamepadNavConfig;
  if Assigned(FGamepadNav) then
    FGamepadNav.Enabled := FGamepadNavEnabled;
  if Assigned(FGamepadPollTimer) then
    FGamepadPollTimer.Enabled := FGamepadNavEnabled and (GetEnvironmentVariable('GOVERLAY_TEST') <> '1');
end;

function GamepadPollIntervalFor(AConnected, AActive: Boolean): Integer;
begin
  if AConnected then
  begin
    if AActive then
      Result := GAMEPAD_POLL_CONNECTED_ACTIVE_MS
    else
      Result := GAMEPAD_POLL_CONNECTED_INACTIVE_MS;
  end
  else
    Result := GAMEPAD_POLL_DISCONNECTED_MS;
end;

procedure Tgoverlayform.GamepadPollTimerTick(Sender: TObject);
var
  Actions: TGamepadActionArray;
  RX, RY: Single;
  i: Integer;
  ActiveNow: Boolean;
  WasConnected: Boolean;
begin
  if (not FGamepadNavEnabled) or not Assigned(FGamepadInput) or not Assigned(FGamepadNav) then
    Exit;

  WasConnected := FGamepadInput.Connected;
  FGamepadInput.Poll(GetTickCount64, Actions, RX, RY);
  ActiveNow := FGamepadNav.IsApplicationActive;

  if WasConnected and not FGamepadInput.Connected then
    FGamepadNav.NotifyDisconnected;

  FGamepadPollTimer.Interval := GamepadPollIntervalFor(FGamepadInput.Connected, ActiveNow);

  if not ActiveNow then
    Exit;

  for i := 0 to High(Actions) do
    FGamepadNav.HandleAction(Actions[i]);

  FGamepadNav.HandleRightStick(RX, RY);
end;

procedure Tgoverlayform.UpdateGameProfileStatusUI;
var
  GameCfgDir: string;
  PillState: TGameProfilePillState;
begin
  if not Assigned(FGameProfilePill) then
  begin
    UpdateMangoHudEnginePillUI;
    Exit;
  end;
  if (FActiveGameName = '') or (not FRuntimeProfile) or
     (goverlayPageControl.ActivePage = gamesTabSheet) or
     (goverlayPageControl.ActivePage = FHomeTabSheet) then
  begin
    FGameProfilePill.Visible := False;
    FGameProfilePill.SetLockedToGlobal(False);
    UpdateMangoHudEnginePillUI;
    Exit;
  end;

  GameCfgDir := IncludeTrailingPathDelimiter(GetGameConfigDir(FActiveGameName));
  if IsGameProfileEnabled(GameCfgDir) then
    PillState := psCustom
  else if FileExists(GameCfgDir + 'bgmod.conf') then
    PillState := psPausedCustom
  else
    PillState := psGlobal;

  FGameProfilePill.SetLockedToGlobal((ActiveToolIndex = 0) and (FMangoHudEngine = mheNext));
  FGameProfilePill.UpdateState(PillState, FActiveGameName);
  FGameProfilePill.Reposition;
  FGameProfilePill.Visible := True;
  FGameProfilePill.BringToFront;
  UpdateMangoHudEnginePillUI;
end;

procedure Tgoverlayform.UpdateMangoHudEnginePillUI;
begin
  if not Assigned(FMangoHudEnginePill) then Exit;
  if (ActiveToolIndex <> 0) or (not IsMangoHudNextInstalled) then
  begin
    FMangoHudEnginePill.Visible := False;
    Exit;
  end;
  if Assigned(FGameProfilePill) and FGameProfilePill.Visible then
    FMangoHudEnginePill.Reposition(FGameProfilePill.ContainerPanel)
  else
    FMangoHudEnginePill.Reposition(nil);
  FMangoHudEnginePill.Visible := True;
  FMangoHudEnginePill.BringToFront;
end;

function Tgoverlayform.IsActivePageMangoHudNext: Boolean;
begin
  Result := Assigned(FMangoHudNextUi) and
            Assigned(goverlayPageControl) and
            FMangoHudNextUi.OwnsTabSheet(goverlayPageControl.ActivePage);
end;

procedure Tgoverlayform.HideMangoHudNextTabs;
begin
  if Assigned(nextPresetTabSheet) then nextPresetTabSheet.TabVisible := False;
  if Assigned(nextDesignerTabSheet) then nextDesignerTabSheet.TabVisible := False;
  if Assigned(nextSettingsTabSheet) then nextSettingsTabSheet.TabVisible := False;
end;

procedure Tgoverlayform.ApplyMangoHudEngineTabs;
begin
  if FMangoHudEngine = mheNext then
  begin
    presetTabSheet.TabVisible := False;
    visualTabSheet.TabVisible := False;
    performanceTabSheet.TabVisible := False;
    metricsTabSheet.TabVisible := False;
    extrasTabSheet.TabVisible := False;
    if Assigned(nextPresetTabSheet) then nextPresetTabSheet.TabVisible := True;
    if Assigned(nextDesignerTabSheet) then nextDesignerTabSheet.TabVisible := True;
    if Assigned(nextSettingsTabSheet) then nextSettingsTabSheet.TabVisible := True;
    if Assigned(benchmarksTabSheet) then benchmarksTabSheet.TabVisible := True;

    if Assigned(nextPresetTabSheet) then
      goverlayPageControl.ActivePage := nextPresetTabSheet;
  end
  else
  begin
    HideMangoHudNextTabs;
    presetTabSheet.TabVisible := True;
    visualTabSheet.TabVisible := True;
    performanceTabSheet.TabVisible := True;
    metricsTabSheet.TabVisible := True;
    extrasTabSheet.TabVisible := True;
    if Assigned(benchmarksTabSheet) then benchmarksTabSheet.TabVisible := True;

    goverlayPageControl.ActivePage := presetTabSheet;
  end;
end;

procedure Tgoverlayform.SyncMangoHudBackendToBgmodConfigs(AEngine: TMangoHudEngine);
var
  BackendStr, GlobalCfg, GameCfgRoot: string;
  SR: TSearchRec;
  Ini: TIniFile;

  procedure PatchBgmod(const APath: string);
  begin
    if not FileExists(APath) then Exit;
    try
      Ini := TIniFile.Create(APath);
      try
        Ini.WriteString('Config', 'GOVERLAY_MANGOHUD_BACKEND', BackendStr);
      finally
        Ini.Free;
      end;
    except
    end;
  end;
begin
  if AEngine = mheNext then BackendStr := 'next' else BackendStr := 'classic';
  GlobalCfg := GetGameConfigDir('') + 'bgmod.conf';
  PatchBgmod(GlobalCfg);
  GameCfgRoot := IncludeTrailingPathDelimiter(TConfigManager.GetHostDataDir) + 'goverlay' + DirectorySeparator + 'gameconfig' + DirectorySeparator;
  if FindFirst(GameCfgRoot + '*', faDirectory, SR) = 0 then
  begin
    try
      repeat
        if (SR.Name <> '.') and (SR.Name <> '..') and ((SR.Attr and faDirectory) <> 0) then
          PatchBgmod(GameCfgRoot + SR.Name + DirectorySeparator + 'bgmod.conf');
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;
end;

procedure Tgoverlayform.MangoHudNextConfigSaved(Sender: TObject);
begin
  notificationLabel.Visible := False;
  FLaunchCommand := GetLaunchCommand;
  commandPaintBox.Invalidate;
  SyncMangoHudBackendToBgmodConfigs(mheNext);
  if Assigned(FFADock) and FFADock.Visible then
    FFADock.BringToFront;
end;

procedure Tgoverlayform.MangoHudEnginePillChanged(Sender: TObject);
var
  WasPreviewRunning: Boolean;
begin
  if not Assigned(FMangoHudEnginePill) then Exit;
  FMangoHudEngine := FMangoHudEnginePill.Engine;
  TConfigManager.SetMangoHudEngine(FMangoHudEngine);
  SyncMangoHudBackendToBgmodConfigs(FMangoHudEngine);

  ApplyMangoHudEngineTabs;
  if FMangoHudEngine = mheNext then
  begin
    if Assigned(FMangoHudNextUi) then
    begin
      FMangoHudNextUi.LoadConfig;
      FMangoHudNextUi.Reflow(goverlayPanel.ClientWidth, goverlayPanel.ClientHeight);
    end;
  end
  else
  begin
    if IsActiveGameUsingCustomProfile then
      MANGOHUDCFGFILE := GetGameConfigDir(FActiveGameName) + 'MangoHud.conf'
    else
      MANGOHUDCFGFILE := GetGameConfigDir('') + 'MangoHud.conf';
    LoadMangoHudConfig;
  end;

  UpdateGameProfileStatusUI;
  UpdateToolMissingDependencyBanners;
  UpdateGlobalEnableMenuItemVisibility;
  globalenableMenuItem.Checked := IsMangoHudGloballyEnabled(FMangoHudEngine = mheNext);
  if Assigned(FFADock) then
    FFADock.UpdateForTab(True, True, False);

  WasPreviewRunning := IsProcessRunningPure('pascube') or IsProcessRunningPure('vkcube');
  if WasPreviewRunning then
  begin
    ExecuteGUICommand('killall pascube vkcube vkcube-wayland 2>/dev/null; true');
    PreviewBtnClick(nil);
  end;
end;

procedure Tgoverlayform.UseGlobalBtnClick(Sender: TObject);
var
  GameCfgDir, LauncherId: string;
begin
  if FActiveGameName = '' then Exit;
  GameCfgDir := IncludeTrailingPathDelimiter(GetGameConfigDir(FActiveGameName));
  LauncherId := '';
  if not FActiveGameIsNonSteam then
    LauncherId := FActiveGameAppId;
  WriteGameProfileIdentity(GameCfgDir, FActiveGameName, FActiveGamePath, False, LauncherId);
  UpsertGamesIndexProfileState(FActiveGameName, FActiveGamePath,
    IfThen(FActiveGameIsNonSteam, '', 'steam'), LauncherId, '', False, False);
  UpdateGameCardBadge(FActiveGameName);
  ReloadActiveProfileUI;
  SendNotification('Goverlay', FActiveGameName + ' now uses the global settings at launch', GetIconFile);
end;

procedure Tgoverlayform.UseCustomProfileClick(Sender: TObject);
var
  GameCfgDir, LauncherId: string;
  Marker: TStringList;
begin
  if FActiveGameName = '' then Exit;
  GameCfgDir := IncludeTrailingPathDelimiter(GetGameConfigDir(FActiveGameName));
  if IsGameProfileEnabled(GameCfgDir) then Exit;

  LauncherId := '';
  if not FActiveGameIsNonSteam then
    LauncherId := FActiveGameAppId;

  if not FileExists(GameCfgDir + 'bgmod.conf') then
  begin
    if Assigned(FGamesHelper) then
      TGamesTabHelper(FGamesHelper).CloneGlobalConfigToGame(FActiveGameName, FActiveGamePath);
    if not FileExists(GameCfgDir + 'bgmod.conf') then
    begin
      ForceDirectories(GameCfgDir);
      Marker := TStringList.Create;
      try
        Marker.Add('[Config]');
        Marker.SaveToFile(GameCfgDir + 'bgmod.conf');
      finally
        Marker.Free;
      end;
    end;
  end;

  WriteGameProfileIdentity(GameCfgDir, FActiveGameName, FActiveGamePath, True, LauncherId);
  UpsertGamesIndexProfileState(FActiveGameName, FActiveGamePath,
    IfThen(FActiveGameIsNonSteam, '', 'steam'), LauncherId, '', False, True);
  SyncActiveConfigFilePaths;
  if Assigned(FOptiscalerUpdate) then
    FOptiscalerUpdate.FGModPath := GameCfgDir;
  UpdateGameCardBadge(FActiveGameName);
  ReloadActiveProfileUI;
  SendNotification('Goverlay', FActiveGameName + ' now uses its game-specific settings at launch', GetIconFile);
end;

procedure Tgoverlayform.EnsureActiveGameProfilePromoted;
var
  GameCfgDir, LauncherId: string;
  Marker: TStringList;
begin
  if (FActiveGameName = '') or FLoadingConfig or FPromotingProfile then Exit;
  GameCfgDir := IncludeTrailingPathDelimiter(GetGameConfigDir(FActiveGameName));
  if IsGameProfileEnabled(GameCfgDir) then Exit;

  FPromotingProfile := True;
  try
    if (not FileExists(GameCfgDir + 'bgmod.conf')) or IsGameProfileExplicitlyDisabled(GameCfgDir) then
    begin
      if Assigned(FGamesHelper) then
        TGamesTabHelper(FGamesHelper).CloneGlobalConfigToGame(FActiveGameName, FActiveGamePath);
      if not FileExists(GameCfgDir + 'bgmod.conf') then
      begin
        ForceDirectories(GameCfgDir);
        Marker := TStringList.Create;
        try
          Marker.Add('[Config]');
          Marker.SaveToFile(GameCfgDir + 'bgmod.conf');
        finally
          Marker.Free;
        end;
      end;
    end;

    LauncherId := '';
    if not FActiveGameIsNonSteam then
      LauncherId := FActiveGameAppId;
    WriteGameProfileIdentity(GameCfgDir, FActiveGameName, FActiveGamePath, True, LauncherId);
    UpsertGamesIndexProfileState(FActiveGameName, FActiveGamePath,
      IfThen(FActiveGameIsNonSteam, '', 'steam'), LauncherId, '', False, True);
    SyncActiveConfigFilePaths;
    if Assigned(FOptiscalerUpdate) then
      FOptiscalerUpdate.FGModPath := GameCfgDir;
    UpdateGameCardBadge(FActiveGameName);
    UpdateGameProfileStatusUI;
  finally
    FPromotingProfile := False;
  end;
end;

procedure Tgoverlayform.ModulesMenuItemClick(Sender: TObject);
begin
  if ShowFirstRunSetupDialog(Self, False) then
  begin
    if not TConfigManager.IsModuleEnabled(MODULE_VKNEMU, False) then
    begin
      if Assigned(FVkNemuCheckBox) and FVkNemuCheckBox.Checked then
      begin
        FVkNemuCheckBox.Checked := False;
        if Assigned(FVkNemuToggle) then FVkNemuToggle.Checked := False;
        VkNemuToggleChange(nil);
        SaveVkNemuConfig;
      end;
    end;
    if Assigned(FVkNemuSec) then
      SetControlTreeEnabled(FVkNemuSec, True);
    UpdateTabModulePlaceholders;
    InvalidateDependenciesCache;
    UpdateToolMissingDependencyBanners;
    if Assigned(FHomeHelper) then
      THomeTabHelper(FHomeHelper).RefreshHomeModuleStatus;
    if (GetEnvironmentVariable('GOVERLAY_TEST') <> '1') and HasMissingMandatoryLibraries then
    begin
      FStartupDownloadsChecked := False;
      Application.QueueAsyncCall(@StartupDownloadsAsync, 0);
    end;
  end;
end;

procedure Tgoverlayform.EnableUpscalersModuleClick(Sender: TObject);
begin
  TConfigManager.SetModuleEnabled(MODULE_OPTISCALER, True);
  TConfigManager.SetModuleEnabled(MODULE_DLSSENABLER, True);
  TConfigManager.SetModuleEnabled(MODULE_HELIXSR, True);
  TConfigManager.SetModuleEnabled(MODULE_UPSCALERS, True);
  UpdateTabModulePlaceholders;
  if (GetEnvironmentVariable('GOVERLAY_TEST') <> '1') and HasMissingMandatoryLibraries then
  begin
    FStartupDownloadsChecked := False;
    Application.QueueAsyncCall(@StartupDownloadsAsync, 0);
  end;
  optiscalerTabSheetShow(nil);
end;

procedure Tgoverlayform.EnableFrameGenModuleClick(Sender: TObject);
begin
  TConfigManager.SetModuleEnabled(MODULE_LSFGVK, True);
  TConfigManager.SetModuleEnabled(MODULE_MAKO, True);
  TConfigManager.SetModuleEnabled(MODULE_AFMF, True);
  TConfigManager.SetModuleEnabled(MODULE_FRAMEGENERATION, True);
  UpdateTabModulePlaceholders;
  if (GetEnvironmentVariable('GOVERLAY_TEST') <> '1') and HasMissingMandatoryLibraries then
  begin
    FStartupDownloadsChecked := False;
    Application.QueueAsyncCall(@StartupDownloadsAsync, 0);
  end;
  losslessScalingTabSheetShow(nil);
end;

procedure Tgoverlayform.EnablePostProcessingModuleClick(Sender: TObject);
begin
  TConfigManager.SetModuleEnabled(MODULE_VKBASALT, True);
  TConfigManager.SetModuleEnabled(MODULE_RESHADE, True);
  TConfigManager.SetModuleEnabled(MODULE_VKSUMI, True);
  TConfigManager.SetModuleEnabled(MODULE_POSTPROCESSING, True);
  UpdateTabModulePlaceholders;
  if Assigned(FHomeHelper) then
    THomeTabHelper(FHomeHelper).RefreshHomeModuleStatus;
  if (GetEnvironmentVariable('GOVERLAY_TEST') <> '1') and HasMissingMandatoryLibraries then
  begin
    FStartupDownloadsChecked := False;
    Application.QueueAsyncCall(@StartupDownloadsAsync, 0);
  end;
  vkbasaltTabSheetShow(nil);
end;

procedure Tgoverlayform.EnableReshadeModuleClick(Sender: TObject);
begin
  TConfigManager.SetModuleEnabled(MODULE_RESHADE, True);
  TConfigManager.SetModuleEnabled(MODULE_POSTPROCESSING, True);
  UpdateTabModulePlaceholders;
  if Assigned(FHomeHelper) then
    THomeTabHelper(FHomeHelper).RefreshHomeModuleStatus;
  if (GetEnvironmentVariable('GOVERLAY_TEST') <> '1') and HasMissingMandatoryLibraries then
  begin
    FStartupDownloadsChecked := False;
    Application.QueueAsyncCall(@StartupDownloadsAsync, 0);
  end;
  reshadeTabSheetShow(nil);
end;

procedure Tgoverlayform.EnableVkSumiModuleClick(Sender: TObject);
begin
  TConfigManager.SetModuleEnabled(MODULE_VKSUMI, True);
  TConfigManager.SetModuleEnabled(MODULE_POSTPROCESSING, True);
  UpdateTabModulePlaceholders;
  if Assigned(FHomeHelper) then
    THomeTabHelper(FHomeHelper).RefreshHomeModuleStatus;
  if (GetEnvironmentVariable('GOVERLAY_TEST') <> '1') and HasMissingMandatoryLibraries then
  begin
    FStartupDownloadsChecked := False;
    Application.QueueAsyncCall(@StartupDownloadsAsync, 0);
  end;
  vkSumiTabSheetShow(nil);
end;

procedure Tgoverlayform.EnableVkBasaltModuleClick(Sender: TObject);
begin
  TConfigManager.SetModuleEnabled(MODULE_VKBASALT, True);
  TConfigManager.SetModuleEnabled(MODULE_POSTPROCESSING, True);
  UpdateTabModulePlaceholders;
  if Assigned(FHomeHelper) then
    THomeTabHelper(FHomeHelper).RefreshHomeModuleStatus;
  if (GetEnvironmentVariable('GOVERLAY_TEST') <> '1') and HasMissingMandatoryLibraries then
  begin
    FStartupDownloadsChecked := False;
    Application.QueueAsyncCall(@StartupDownloadsAsync, 0);
  end;
  vkbasaltTabSheetShow(nil);
end;

procedure Tgoverlayform.EnsureModulePlaceholder(ATabSheet: TTabSheet;
  const AModuleName, ATitle, ADesc: string; var APlaceholder: TPanel);
begin
  if Assigned(APlaceholder) then
    APlaceholder.Visible := False;
end;

procedure Tgoverlayform.UpdateTabModulePlaceholders;
begin
  if Assigned(optiscalertabsheet) then
    EnsureModulePlaceholder(optiscalertabsheet, MODULE_UPSCALERS,
      'Upscaling Ecosystem is Disabled',
      'OptiScaler, DLSS Enabler, HelixSR, and central FSR4 builds are currently disabled. Click below to enable this module and download required components.',
      FOptiScalerPlaceholder);

  if Assigned(losslessScalingTabSheet) then
    EnsureModulePlaceholder(losslessScalingTabSheet, MODULE_FRAMEGENERATION,
      'Frame Generation & Motion Fluidity is Disabled',
      'Lossless Scaling (lsfg-vk), MAKO renderer, and AFMF driver frame generation are currently disabled. Click below to enable this module and download required components.',
      FLosslessPlaceholder);

  if Assigned(vkbasaltTabSheet) then
    EnsureModulePlaceholder(vkbasaltTabSheet, MODULE_VKBASALT,
      'vkBasalt is Disabled',
      'vkBasalt post-processing shaders are currently disabled. Click below to enable vkBasalt and download required shaders.',
      FVkBasaltPlaceholder);

  if Assigned(reshadeTabSheet) then
    EnsureModulePlaceholder(reshadeTabSheet, MODULE_RESHADE,
      'ReShade is Disabled',
      'ReShade runtime and standard shader packages are currently disabled. Click below to enable ReShade and download required components.',
      FReshadePlaceholder);

  if Assigned(vksumiTabSheet) then
    EnsureModulePlaceholder(vksumiTabSheet, MODULE_VKSUMI,
      'vkSumi is Disabled',
      'vkSumi color grading and 3D LUT tools are currently disabled. Click below to enable vkSumi and download required components.',
      FVkSumiPlaceholder);
end;

{ TStartupDownloadThread }

constructor TStartupDownloadThread.Create(AOwner: TObject);
begin
  inherited Create(True);   // suspended
  FOwner := AOwner;
  FNeedsDownload := False;
  FreeOnTerminate := False; // caller waits for finish, then frees
  FFailedFiles := TStringList.Create;
  FFailedFiles.Duplicates := dupIgnore;
  FProgressMapper := TWeightedProgressMapper.Create;
end;

destructor TStartupDownloadThread.Destroy;
begin
  FProgressMapper.Free;
  FFailedFiles.Free;
  inherited Destroy;
end;

procedure TStartupDownloadThread.DoUpdateSplash;
var
  Form: Tgoverlayform;
begin
  Form := Tgoverlayform(FOwner);
  // Lazy splash: the main window stays visible (and responsive) while the
  // worker only evaluates whether anything needs downloading; hide it and
  // show the splash at the first real download progress.
  if not Assigned(Form.SplashForm) then
  begin
    Form.Hide;
    Form.ShowBootSplash(FStatus);
  end;
  Form.UpdateBootSplash(FPercent, FStatus);
end;

procedure TStartupDownloadThread.DoShowPendingUpdatesBanner;
var
  MainForm: Tgoverlayform;
begin
  if Assigned(FOwner) and (FOwner is Tgoverlayform) and (Length(FPendingUpdates) > 0) then
  begin
    MainForm := Tgoverlayform(FOwner);
    MainForm.ShowGlobalUpdateBanner(FPendingUpdates);
  end;
end;

procedure TStartupDownloadThread.OnDownloadProgress(APercent: Integer; const AStatus: string);
begin
  if Terminated then Exit;
  if FProgressMapper.Active then
    FPercent := FProgressMapper.MapProgress(APercent)
  else
    FPercent := APercent;
  FStatus := AStatus;
  Synchronize(@DoUpdateSplash);
end;

procedure CleanupUnsolicitedDesktopFiles;
var
  AppDir, F: string;
  TargetFiles: array[0..4] of string = (
    'mako.desktop',
    'mako-renderer.desktop',
    'MAKO-Renderer.desktop',
    'MAKO.desktop',
    'lsfg-vk-ui.desktop'
  );
  i: Integer;
begin
  AppDir := IncludeTrailingPathDelimiter(GetUserDir) + '.local' + PathDelim + 'share' + PathDelim + 'applications' + PathDelim;
  if DirectoryExists(AppDir) then
  begin
    for i := Low(TargetFiles) to High(TargetFiles) do
    begin
      F := AppDir + TargetFiles[i];
      if FileExists(F) then
      begin
        try
          DeleteFile(F);
        except
        end;
      end;
    end;
  end;
end;

procedure TStartupDownloadThread.Execute;
type
  TStartupStepKind = (
    skOptiScalerStable,
    skOptiScalerEdge,
    skOptiPatcher,
    skFsr4,
    skDlssEnablerStable,
    skDlssEnablerEdge,
    skHelixSR,
    skVkSumi,
    skReShade,
    skVkBasalt,
    skVkPost,
    skSharedShaders,
    skMako,
    skLsfgVk,
    skAfmf,
    skVkNemu,
    skDlssNrRdna3,
    skDlssNrRdna4,
    skDlssNr32Rdna3,
    skDlssNr32Rdna4
  );
var
  IsTestEnv: Boolean;
  NeedOptiStable, NeedOptiEdge, NeedOptiPatcher: Boolean;
  NeedDlssEnablerStable, NeedDlssEnablerEdge: Boolean;
  NeedHelixSR, NeedDlssNrRdna3, NeedDlssNrRdna4: Boolean;
  NeedReShade, NeedVkSumi, NeedVkPost, NeedVkNemu: Boolean;
  NeedMako, NeedLsfgVk, NeedAfmf: Boolean;
  OptiDir, DlssEnablerDir, FsrBase, ReShadeBin: string;
  MissingOptiCore: Boolean;
  Steps: array of TStartupStepKind;
  Weights: array of Integer;
  i: Integer;

  procedure AddStep(AKind: TStartupStepKind; AWeight: Integer);
  var
    Idx: Integer;
  begin
    Idx := Length(Steps);
    SetLength(Steps, Idx + 1);
    SetLength(Weights, Idx + 1);
    Steps[Idx] := AKind;
    Weights[Idx] := AWeight;
  end;

  procedure CollectIfAvailable(AKind: TPendingUpdateKind);
  var
    Item: TPendingUpdateItem;
    Idx: Integer;
  begin
    if Terminated then Exit;
    if CheckModuleUpdateForBanner(AKind, Item) and
       (not TConfigManager.IsUpdateDismissed(Item.ModuleKey, Item.RemoteVersion)) then
    begin
      Idx := Length(FPendingUpdates);
      SetLength(FPendingUpdates, Idx + 1);
      FPendingUpdates[Idx] := Item;
    end;
  end;

begin
  try
    SanitizeImplicitVulkanLayers;

    IsTestEnv := GetEnvironmentVariable('GOVERLAY_TEST') = '1';
    NeedOptiStable := False;
    NeedOptiEdge := False;
    NeedOptiPatcher := False;
    NeedDlssEnablerStable := False;
    NeedDlssEnablerEdge := False;
    NeedHelixSR := False;
    NeedDlssNrRdna3 := False;
    NeedDlssNrRdna4 := False;
    NeedReShade := False;
    NeedVkSumi := False;
    NeedVkPost := False;
    NeedVkNemu := False;
    NeedMako := False;
    NeedLsfgVk := False;
    NeedAfmf := False;

    // Gate first, on this worker thread: only OptiPatcher and OptiScaler Nightly
    // auto-update at startup (plus initial self-healing for missing mandatory libs).
    // All other enabled modules are checked after auto-steps and surfaced via the
    // global blue update notification banner.
    if not IsTestEnv then
    begin
      if TConfigManager.IsModuleEnabled(MODULE_OPTISCALER) then
      begin
        NeedOptiEdge := FileExists(IncludeTrailingPathDelimiter(GetBGModOriginalEdgePath) + 'OptiScaler.dll') and
                        IsOptiScalerChannelUpdateAvailable(False);
        NeedOptiPatcher := IsOptiPatcherUpdateAvailable;
      end;
    end;

    FNeedsDownload := HasMissingMandatoryLibraries or NeedOptiEdge or NeedOptiPatcher;

    if FNeedsDownload then
    begin
      // Collect only pending steps so already-installed, up-to-date modules
      // do not consume empty slices of the monotonic 0..98% progress bar.
      Steps := nil;
      Weights := nil;

      OptiDir := IncludeTrailingPathDelimiter(GetBGModOriginalPath);
      DlssEnablerDir := IncludeTrailingPathDelimiter(GetDlssEnablerPath(True));
      FsrBase := IncludeTrailingPathDelimiter(GetFSR4BasePath);
      ReShadeBin := IncludeTrailingPathDelimiter(GetReShadeBinPath);

      if TConfigManager.IsModuleEnabled(MODULE_OPTISCALER) then
      begin
        MissingOptiCore :=
          (not FileExists(OptiDir + 'OptiScaler.dll')) or
          (not FileExists(OptiDir + 'amd_fidelityfx_upscaler_dx12.dll')) or
          (not FileExists(OptiDir + 'nvngx_dlss.dll')) or
          (not FileExists(OptiDir + 'nvngx_dlssd.dll')) or
          (not FileExists(OptiDir + 'nvngx_dlssg.dll')) or
          (not FileExists(OptiDir + 'dlssg_to_fsr3_amd_is_better.dll')) or
          (not FileExists(OptiDir + 'fakenvapi.dll'));

        if MissingOptiCore then
          AddStep(skOptiScalerStable, 20);
        if NeedOptiEdge then
          AddStep(skOptiScalerEdge, 20);
        if NeedOptiPatcher or
           ((not FileExists(OptiDir + 'plugins' + PathDelim + 'OptiPatcher.asi')) and
            (not FileExists(IncludeTrailingPathDelimiter(GetGOverlayDataDir) + 'optiscaler' + PathDelim + 'plugins' + PathDelim + 'OptiPatcher.asi'))) then
          AddStep(skOptiPatcher, 2);
        if (not FileExists(FsrBase + 'Latest' + PathDelim + 'amd_fidelityfx_upscaler_dx12.dll')) or
           (not HasAnyFSR4VersionBuild(FsrBase)) then
          AddStep(skFsr4, 14);
      end;

      if TConfigManager.IsModuleEnabled(MODULE_DLSSENABLER) and
         (not FileExists(DlssEnablerDir + 'version.dll')) then
        AddStep(skDlssEnablerStable, 16);

      if TConfigManager.IsModuleEnabled(MODULE_HELIXSR) and
         (not FileExists(GetHelixSRDx12DllPath(GetBGModOriginalHelixSRPath))) then
        AddStep(skHelixSR, 16);

      if TConfigManager.IsModuleEnabled(MODULE_VKSUMI) and (not IsVkSumiInstalled) then
        AddStep(skVkSumi, 3);

      if TConfigManager.IsModuleEnabled(MODULE_RESHADE) and
         ((not FileExists(ReShadeBin + 'ReShade64.dll')) or
          (not FileExists(ReShadeBin + 'ReShade32.dll'))) then
        AddStep(skReShade, 6);

      if TConfigManager.IsModuleEnabled(MODULE_VKBASALT) and (not IsVkBasaltInstalled) then
        AddStep(skVkBasalt, 4);

      if (not IsTestEnv) and TConfigManager.IsModuleEnabled(MODULE_VKPOST) and (not IsVkPostInstalled) then
        AddStep(skVkPost, 5);

      if (TConfigManager.IsModuleEnabled(MODULE_RESHADE) or
          TConfigManager.IsModuleEnabled(MODULE_VKBASALT) or
          TConfigManager.IsModuleEnabled(MODULE_VKPOST)) and
         (not AreSharedReShadeShadersInstalled) then
        AddStep(skSharedShaders, 14);

      if TConfigManager.IsModuleEnabled(MODULE_MAKO) and (not IsMakoInstalled) then
        AddStep(skMako, 5);

      if TConfigManager.IsModuleEnabled(MODULE_LSFGVK) and (not IsLsfgVkInstalled) then
        AddStep(skLsfgVk, 5);

      if TConfigManager.IsModuleEnabled(MODULE_AFMF) and (not IsAfmfInstalled) then
        AddStep(skAfmf, 5);

      if (not IsTestEnv) and TConfigManager.IsModuleEnabled(MODULE_VKNEMU) and (not IsVkNemuInstalled) then
        AddStep(skVkNemu, 3);

      if (not IsTestEnv) and IsDlssNrModelReady then
      begin
        if IsDlssNrInstalled('rdna3') and (not IsDlssNr32Installed('rdna3')) then
          AddStep(skDlssNr32Rdna3, 6);
        if IsDlssNrInstalled('rdna4') and (not IsDlssNr32Installed('rdna4')) then
          AddStep(skDlssNr32Rdna4, 6);
      end;

      FProgressMapper.Init(Weights, 98);

      for i := 0 to High(Steps) do
      begin
        if Terminated then Break;
        FProgressMapper.BeginStep(i);
        case Steps[i] of
          skOptiScalerStable:
            CheckAndInstallOptiScaler(GetFGModPath, True, @OnDownloadProgress, FFailedFiles, False);
          skOptiScalerEdge:
            CheckAndInstallOptiScaler(GetFGModPath, False, @OnDownloadProgress, FFailedFiles, True);
          skOptiPatcher:
            CheckAndInstallOptiPatcher(False, @OnDownloadProgress, FFailedFiles);
          skFsr4:
            CheckAndInstallFsr4(False, @OnDownloadProgress, FFailedFiles);
          skDlssEnablerStable:
            CheckAndInstallDlssEnabler(True, False, @OnDownloadProgress, FFailedFiles);
          skDlssEnablerEdge:
            CheckAndInstallDlssEnabler(False, True, @OnDownloadProgress, FFailedFiles);
          skHelixSR:
            CheckAndInstallHelixSR(False, @OnDownloadProgress, FFailedFiles);
          skVkSumi:
            CheckAndInstallVkSumi(False, @OnDownloadProgress);
          skReShade:
            CheckAndInstallReShade(False, @OnDownloadProgress, FFailedFiles);
          skVkBasalt:
            CheckAndInstallVkBasalt(False, @OnDownloadProgress);
          skVkPost:
            CheckAndInstallVkPost(False, @OnDownloadProgress);
          skSharedShaders:
            CheckAndInstallSharedReShadeShaders(False, @OnDownloadProgress, FFailedFiles);
          skMako:
            CheckAndInstallMako(False, @OnDownloadProgress);
          skLsfgVk:
            CheckAndInstallLsfgVk(False, @OnDownloadProgress);
          skAfmf:
            CheckAndInstallAfmf(False, @OnDownloadProgress);
          skVkNemu:
            CheckAndInstallVkNemu(False, @OnDownloadProgress);
          skDlssNrRdna3:
            CheckAndInstallDlssNr('rdna3', True, @OnDownloadProgress, FFailedFiles);
          skDlssNrRdna4:
            CheckAndInstallDlssNr('rdna4', True, @OnDownloadProgress, FFailedFiles);
          skDlssNr32Rdna3:
            CheckAndInstallDlssNr32('rdna3', False, @OnDownloadProgress);
          skDlssNr32Rdna4:
            CheckAndInstallDlssNr32('rdna4', False, @OnDownloadProgress);
        end;
        FProgressMapper.CompleteStep;
      end;

      CleanupUnsolicitedDesktopFiles;

      FProgressMapper.Deactivate;
      OnDownloadProgress(100, 'Finishing setup...');
    end;

    // Non-blocking background checks for notify-only modules -> global blue banner
    if (not IsTestEnv) and (not Terminated) then
    begin
      FPendingUpdates := nil;
      if TConfigManager.IsModuleEnabled(MODULE_OPTISCALER) then
        CollectIfAvailable(pukOptiScalerStable);
      if TConfigManager.IsModuleEnabled(MODULE_DLSSENABLER) then
      begin
        CollectIfAvailable(pukDlssEnablerStable);
        CollectIfAvailable(pukDlssEnablerEdge);
      end;
      if TConfigManager.IsModuleEnabled(MODULE_HELIXSR) then
        CollectIfAvailable(pukHelixSR);
      if TConfigManager.IsModuleEnabled(MODULE_UPSCALERS) then
      begin
        CollectIfAvailable(pukDlssNrRdna3);
        CollectIfAvailable(pukDlssNrRdna4);
      end;
      if TConfigManager.IsModuleEnabled(MODULE_RESHADE) then
        CollectIfAvailable(pukReShade);
      if TConfigManager.IsModuleEnabled(MODULE_VKSUMI) then
        CollectIfAvailable(pukVkSumi);
      if TConfigManager.IsModuleEnabled(MODULE_VKPOST) then
        CollectIfAvailable(pukVkPost);
      if TConfigManager.IsModuleEnabled(MODULE_VKNEMU) then
        CollectIfAvailable(pukVkNemu);
      if TConfigManager.IsModuleEnabled(MODULE_MAKO) then
        CollectIfAvailable(pukMako);
      if TConfigManager.IsModuleEnabled(MODULE_LSFGVK) then
        CollectIfAvailable(pukLsfgVk);
      if TConfigManager.IsModuleEnabled(MODULE_AFMF) then
        CollectIfAvailable(pukAfmf);

      if (Length(FPendingUpdates) > 0) and (not Terminated) then
        Synchronize(@DoShowPendingUpdatesBanner);
    end;
  except
    on E: Exception do
      WriteLn('[GOVERLAY] StartupDownload error: ', E.Message);
  end;
end;

{ TManualUpdateBatchThread }

constructor TManualUpdateBatchThread.Create(AOwner: TObject; const AItems: TPendingUpdateArray);
var
  i: Integer;
begin
  inherited Create(True);
  FOwner := AOwner;
  FreeOnTerminate := True;
  FFailedNames := TStringList.Create;
  FProgressMapper := TWeightedProgressMapper.Create;
  SetLength(FItems, Length(AItems));
  for i := 0 to High(AItems) do
    FItems[i] := AItems[i];
  FPercent := 0;
  FStatus := '';
end;

destructor TManualUpdateBatchThread.Destroy;
begin
  FProgressMapper.Free;
  FFailedNames.Free;
  inherited Destroy;
end;

procedure TManualUpdateBatchThread.DoUpdateProgress;
var
  MainForm: Tgoverlayform;
begin
  if Assigned(FOwner) and (FOwner is Tgoverlayform) then
  begin
    MainForm := Tgoverlayform(FOwner);
    if Assigned(MainForm.FGlobalUpdateProgressBar) then
      MainForm.FGlobalUpdateProgressBar.Position := FPercent;
    if Assigned(MainForm.FGlobalUpdateStatusLbl) then
      MainForm.FGlobalUpdateStatusLbl.Caption := FStatus;
  end;
end;

procedure TManualUpdateBatchThread.OnStepProgress(APercent: Integer; const AStatus: string);
begin
  if Terminated then Exit;
  FPercent := FProgressMapper.MapProgress(APercent);
  if AStatus <> '' then
    FStatus := AStatus;
  Synchronize(@DoUpdateProgress);
end;

procedure TManualUpdateBatchThread.Execute;
var
  Weights: array of Integer;
  i: Integer;
  Ok: Boolean;
  DummyFailed: TStringList;
begin
  if Length(FItems) = 0 then Exit;
  try
    SetLength(Weights, Length(FItems));
    for i := 0 to High(FItems) do
      Weights[i] := 10;
    FProgressMapper.Init(Weights, 100);
    DummyFailed := TStringList.Create;
    try
      for i := 0 to High(FItems) do
      begin
        if Terminated then Break;
        FProgressMapper.BeginStep(i);
        FStatus := 'Updating ' + FItems[i].DisplayName + '...';
        FPercent := FProgressMapper.MapProgress(0);
        Synchronize(@DoUpdateProgress);
        Ok := False;
        try
          case FItems[i].Kind of
            pukOptiScalerStable:  Ok := CheckAndInstallOptiScaler(GetFGModPath, True, @OnStepProgress, DummyFailed, True);
            pukDlssEnablerStable: Ok := CheckAndInstallDlssEnabler(True, True, @OnStepProgress, DummyFailed);
            pukDlssEnablerEdge:   Ok := CheckAndInstallDlssEnabler(False, True, @OnStepProgress, DummyFailed);
            pukHelixSR:           Ok := CheckAndInstallHelixSR(True, @OnStepProgress, DummyFailed);
            pukDlssNrRdna3:
            begin
              Ok := CheckAndInstallDlssNr('rdna3', True, @OnStepProgress, DummyFailed);
              if Ok and (FItems[i].RemoteVersion <> '') and
                 IsDlssNrUpdateAvailable(FItems[i].RemoteVersion, GetDlssNrVersion('rdna3')) then
                Ok := False;
            end;
            pukDlssNrRdna4:
            begin
              Ok := CheckAndInstallDlssNr('rdna4', True, @OnStepProgress, DummyFailed);
              if Ok and (FItems[i].RemoteVersion <> '') and
                 IsDlssNrUpdateAvailable(FItems[i].RemoteVersion, GetDlssNrVersion('rdna4')) then
                Ok := False;
            end;
            pukReShade:           Ok := CheckAndInstallReShade(True, @OnStepProgress, DummyFailed);
            pukVkSumi:            Ok := CheckAndInstallVkSumi(True, @OnStepProgress);
            pukVkPost:            Ok := CheckAndInstallVkPost(True, @OnStepProgress);
            pukVkNemu:            Ok := CheckAndInstallVkNemu(True, @OnStepProgress);
            pukMako:              Ok := CheckAndInstallMako(True, @OnStepProgress);
            pukLsfgVk:            Ok := CheckAndInstallLsfgVk(True, @OnStepProgress);
            pukAfmf:              Ok := CheckAndInstallAfmf(True, @OnStepProgress);
          end;
        except
          Ok := False;
        end;
        if not Ok then
          FFailedNames.Add(FItems[i].DisplayName);
        FProgressMapper.CompleteStep;
      end;
      FPercent := 100;
      FStatus := 'Done';
      Synchronize(@DoUpdateProgress);
    finally
      DummyFailed.Free;
    end;
  except
    on E: Exception do
    begin
      WriteLn('[GOVERLAY] ManualUpdateBatch error: ', E.Message);
      if FFailedNames.Count = 0 then
        FFailedNames.Add('Update batch error: ' + E.Message);
    end;
  end;
end;

procedure Tgoverlayform.EnsureGlobalUpdateBanner;
begin
  if Assigned(FGlobalUpdateBanner) then Exit;
  if not Assigned(goverlayPanel) then Exit;

  FGlobalUpdateBanner := TPanel.Create(Self);
  FGlobalUpdateBanner.Parent := goverlayPanel;
  FGlobalUpdateBanner.BevelOuter := bvNone;
  FGlobalUpdateBanner.Caption := '';
  FGlobalUpdateBanner.Visible := False;
  FGlobalUpdateBanner.Height := 58;
  FGlobalUpdateBanner.AnchorSideLeft.Control := goverlayPanel;
  FGlobalUpdateBanner.AnchorSideTop.Control := goverlayPanel;
  FGlobalUpdateBanner.AnchorSideRight.Control := goverlayPanel;
  FGlobalUpdateBanner.AnchorSideRight.Side := asrBottom;
  FGlobalUpdateBanner.Anchors := [akTop, akLeft, akRight];

  FGlobalUpdateAccentBar := TPanel.Create(FGlobalUpdateBanner);
  FGlobalUpdateAccentBar.Parent := FGlobalUpdateBanner;
  FGlobalUpdateAccentBar.BevelOuter := bvNone;
  FGlobalUpdateAccentBar.Caption := '';
  FGlobalUpdateAccentBar.SetBounds(0, 0, 4, 58);
  FGlobalUpdateAccentBar.Anchors := [akTop, akLeft, akBottom];

  FGlobalUpdateTitleLbl := TLabel.Create(FGlobalUpdateBanner);
  FGlobalUpdateTitleLbl.Parent := FGlobalUpdateBanner;
  FGlobalUpdateTitleLbl.Font.Size := 10;
  FGlobalUpdateTitleLbl.Font.Style := [fsBold];
  FGlobalUpdateTitleLbl.Transparent := True;
  FGlobalUpdateTitleLbl.AutoSize := False;
  FGlobalUpdateTitleLbl.ShowAccelChar := False;

  FGlobalUpdateSubLbl := TLabel.Create(FGlobalUpdateBanner);
  FGlobalUpdateSubLbl.Parent := FGlobalUpdateBanner;
  FGlobalUpdateSubLbl.Font.Size := 8;
  FGlobalUpdateSubLbl.Transparent := True;
  FGlobalUpdateSubLbl.AutoSize := False;
  FGlobalUpdateSubLbl.ShowAccelChar := False;

  FGlobalUpdateBtn := TBitBtn.Create(FGlobalUpdateBanner);
  FGlobalUpdateBtn.Parent := FGlobalUpdateBanner;
  FGlobalUpdateBtn.Caption := 'Update';
  FGlobalUpdateBtn.Font.Size := 9;
  FGlobalUpdateBtn.Font.Style := [fsBold];
  FGlobalUpdateBtn.Cursor := crHandPoint;
  FGlobalUpdateBtn.OnClick := @GlobalUpdateBtnClick;

  FGlobalUpdateDismissBtn := TBitBtn.Create(FGlobalUpdateBanner);
  FGlobalUpdateDismissBtn.Parent := FGlobalUpdateBanner;
  FGlobalUpdateDismissBtn.Caption := 'Dismiss';
  FGlobalUpdateDismissBtn.Font.Size := 9;
  FGlobalUpdateDismissBtn.Cursor := crHandPoint;
  FGlobalUpdateDismissBtn.OnClick := @GlobalUpdateDismissBtnClick;

  FGlobalUpdateProgressBar := TProgressBar.Create(FGlobalUpdateBanner);
  FGlobalUpdateProgressBar.Parent := FGlobalUpdateBanner;
  FGlobalUpdateProgressBar.Min := 0;
  FGlobalUpdateProgressBar.Max := 100;
  FGlobalUpdateProgressBar.Position := 0;
  FGlobalUpdateProgressBar.Visible := False;

  FGlobalUpdateStatusLbl := TLabel.Create(FGlobalUpdateBanner);
  FGlobalUpdateStatusLbl.Parent := FGlobalUpdateBanner;
  FGlobalUpdateStatusLbl.Font.Size := 9;
  FGlobalUpdateStatusLbl.Font.Style := [fsBold];
  FGlobalUpdateStatusLbl.Transparent := True;
  FGlobalUpdateStatusLbl.AutoSize := False;
  FGlobalUpdateStatusLbl.Visible := False;
  FGlobalUpdateStatusLbl.ShowAccelChar := False;

  UpdateGlobalUpdateBannerTheme;
  ReflowGlobalUpdateBanner;
end;

procedure Tgoverlayform.UpdateGlobalUpdateBannerTheme;
var
  IsLight: Boolean;
  BgCol, AccCol, TitleCol, SubCol, BtnBg, GhostBg: TColor;
begin
  if not Assigned(FGlobalUpdateBanner) then Exit;
  IsLight := CurrentTheme = tmLight;
  if IsLight then
  begin
    BgCol    := RGBToColor(224, 242, 254);
    AccCol   := RGBToColor(2, 132, 199);
    TitleCol := RGBToColor(12, 74, 110);
    SubCol   := RGBToColor(3, 105, 161);
    BtnBg    := RGBToColor(2, 132, 199);
    GhostBg  := RGBToColor(255, 255, 255);
  end
  else
  begin
    BgCol    := RGBToColor(22, 38, 58);
    AccCol   := RGBToColor(48, 190, 240);
    TitleCol := RGBToColor(230, 244, 255);
    SubCol   := RGBToColor(156, 196, 228);
    BtnBg    := RGBToColor(14, 165, 233);
    GhostBg  := RGBToColor(32, 52, 76);
  end;

  FGlobalUpdateBanner.Color := BgCol;
  if Assigned(FGlobalUpdateAccentBar) then
    FGlobalUpdateAccentBar.Color := AccCol;
  if Assigned(FGlobalUpdateTitleLbl) then
    FGlobalUpdateTitleLbl.Font.Color := TitleCol;
  if Assigned(FGlobalUpdateSubLbl) then
    FGlobalUpdateSubLbl.Font.Color := SubCol;
  if Assigned(FGlobalUpdateStatusLbl) then
    FGlobalUpdateStatusLbl.Font.Color := TitleCol;
  if Assigned(FGlobalUpdateBtn) then
    StyleBitBtnTheme(FGlobalUpdateBtn, clWhite, BtnBg);
  if Assigned(FGlobalUpdateDismissBtn) then
    StyleBitBtnTheme(FGlobalUpdateDismissBtn, TitleCol, GhostBg);
end;

procedure Tgoverlayform.ReflowGlobalUpdateBanner;
var
  W, BtnW, DismissW, RightPad, TextW: Integer;
begin
  if not Assigned(FGlobalUpdateBanner) then Exit;
  W := FGlobalUpdateBanner.ClientWidth;
  if W < 200 then W := Max(200, goverlayPanel.ClientWidth);
  BtnW := 96;
  DismissW := 80;
  RightPad := 14;
  TextW := Max(100, W - 18 - BtnW - DismissW - 8 - RightPad - 12);

  if Assigned(FGlobalUpdateAccentBar) then
    FGlobalUpdateAccentBar.SetBounds(0, 0, 4, FGlobalUpdateBanner.Height);
  if Assigned(FGlobalUpdateTitleLbl) then
    FGlobalUpdateTitleLbl.SetBounds(16, 9, TextW, 20);
  if Assigned(FGlobalUpdateSubLbl) then
    FGlobalUpdateSubLbl.SetBounds(16, 31, TextW, 18);
  if Assigned(FGlobalUpdateBtn) then
    FGlobalUpdateBtn.SetBounds(W - RightPad - DismissW - 8 - BtnW, 15, BtnW, 28);
  if Assigned(FGlobalUpdateDismissBtn) then
    FGlobalUpdateDismissBtn.SetBounds(W - RightPad - DismissW, 15, DismissW, 28);
  if Assigned(FGlobalUpdateStatusLbl) then
    FGlobalUpdateStatusLbl.SetBounds(16, 10, Max(120, W - 32), 18);
  if Assigned(FGlobalUpdateProgressBar) then
    FGlobalUpdateProgressBar.SetBounds(16, 34, Max(120, W - 32), 12);
end;

procedure Tgoverlayform.ShowGlobalUpdateBanner(const AItems: TPendingUpdateArray);
var
  i: Integer;
  ListText: string;
begin
  if Length(AItems) = 0 then
  begin
    HideGlobalUpdateBanner;
    Exit;
  end;
  EnsureGlobalUpdateBanner;
  if not Assigned(FGlobalUpdateBanner) then Exit;

  SetLength(FPendingUpdates, Length(AItems));
  for i := 0 to High(AItems) do
    FPendingUpdates[i] := AItems[i];

  if Length(AItems) = 1 then
  begin
    FGlobalUpdateTitleLbl.Caption := 'Update available: ' + AItems[0].DisplayName + ' (' + AItems[0].RemoteVersion + ')';
    FGlobalUpdateSubLbl.Caption := 'A newer version is available. Automatic updates are disabled for this module.';
    FGlobalUpdateBtn.Caption := 'Update';
  end
  else
  begin
    ListText := '';
    for i := 0 to High(AItems) do
    begin
      if i > 0 then ListText := ListText + ', ';
      ListText := ListText + AItems[i].DisplayName + ' (' + AItems[i].RemoteVersion + ')';
    end;
    FGlobalUpdateTitleLbl.Caption := Format('%d updates available', [Length(AItems)]);
    FGlobalUpdateSubLbl.Caption := ListText;
    FGlobalUpdateBtn.Caption := 'Update All';
  end;

  FGlobalUpdateTitleLbl.Visible := True;
  FGlobalUpdateSubLbl.Visible := True;
  FGlobalUpdateBtn.Visible := True;
  FGlobalUpdateDismissBtn.Visible := True;
  FGlobalUpdateProgressBar.Visible := False;
  FGlobalUpdateStatusLbl.Visible := False;

  FGlobalUpdateBanner.Visible := True;
  FGlobalUpdateBanner.BringToFront;
  goverlayPageControl.AnchorSideTop.Control := FGlobalUpdateBanner;
  goverlayPageControl.AnchorSideTop.Side := asrBottom;
  UpdateGlobalUpdateBannerTheme;
  ReflowGlobalUpdateBanner;
end;

procedure Tgoverlayform.HideGlobalUpdateBanner;
begin
  if Assigned(FGlobalUpdateBanner) then
    FGlobalUpdateBanner.Visible := False;
  if Assigned(goverlayPageControl) and Assigned(goverlayPanel) then
  begin
    goverlayPageControl.AnchorSideTop.Control := goverlayPanel;
    goverlayPageControl.AnchorSideTop.Side := asrTop;
  end;
end;

procedure Tgoverlayform.GlobalUpdateBtnClick(Sender: TObject);
begin
  if Length(FPendingUpdates) = 0 then Exit;
  if Assigned(FManualUpdateThread) then Exit;

  FGlobalUpdateTitleLbl.Visible := False;
  FGlobalUpdateSubLbl.Visible := False;
  FGlobalUpdateBtn.Visible := False;
  FGlobalUpdateDismissBtn.Visible := False;
  FGlobalUpdateProgressBar.Position := 0;
  FGlobalUpdateProgressBar.Visible := True;
  FGlobalUpdateStatusLbl.Caption := 'Starting updates...';
  FGlobalUpdateStatusLbl.Visible := True;
  ReflowGlobalUpdateBanner;

  FManualUpdateThread := TManualUpdateBatchThread.Create(Self, FPendingUpdates);
  FManualUpdateThread.OnTerminate := @OnManualUpdateBatchTerminate;
  FManualUpdateThread.Start;
end;

procedure Tgoverlayform.OnManualUpdateBatchTerminate(Sender: TObject);
var
  FailedCount: Integer;
begin
  FailedCount := 0;
  if (Sender is TManualUpdateBatchThread) then
    FailedCount := TManualUpdateBatchThread(Sender).FailedNames.Count;
  FManualUpdateThread := nil;
  FPendingUpdates := nil;
  HideGlobalUpdateBanner;
  if FailedCount = 0 then
    ShowToast(ntSuccess, 'Updates installed successfully!', 3500)
  else
    ShowToast(ntWarning, Format('%d update(s) failed. Check Home tab for details.', [FailedCount]), 4500);
  if Assigned(FHomeHelper) then
    THomeTabHelper(FHomeHelper).RefreshHomeModuleStatus;
  RefreshOsStatusDots;
end;

procedure Tgoverlayform.GlobalUpdateDismissBtnClick(Sender: TObject);
var
  i: Integer;
begin
  for i := 0 to High(FPendingUpdates) do
    TConfigManager.SetDismissedUpdateVersion(FPendingUpdates[i].ModuleKey, FPendingUpdates[i].RemoteVersion);
  FPendingUpdates := nil;
  HideGlobalUpdateBanner;
  ShowToast(ntInfo, 'Update notification dismissed — you can still update anytime in the Home tab.', 3500);
end;

{ THelixSRCompileThread }

constructor THelixSRCompileThread.Create(AOwner: TObject);
begin
  inherited Create(True); // suspended
  FOwner := AOwner;
  FreeOnTerminate := False;
  FSuccess := False;
  FPercent := 0;
  FStatus := '';
end;

procedure THelixSRCompileThread.DoUpdateProgress;
var
  MainForm: Tgoverlayform;
begin
  if Assigned(FOwner) and (FOwner is Tgoverlayform) then
  begin
    MainForm := Tgoverlayform(FOwner);
    if Assigned(MainForm.updateProgressBar) and MainForm.updateProgressBar.Visible then
      MainForm.updateProgressBar.Position := FPercent;
    if Assigned(MainForm.updatestatusLabel) and MainForm.updatestatusLabel.Visible then
    begin
      if FStatus <> '' then
        MainForm.updatestatusLabel.Caption := FStatus;
    end;
  end;
end;

procedure THelixSRCompileThread.OnCompileProgress(APercent: Integer; const AStatus: string);
begin
  if Terminated then Exit;
  FPercent := APercent;
  FStatus := AStatus;
  Synchronize(@DoUpdateProgress);
end;

procedure THelixSRCompileThread.Execute;
begin
  try
    FSuccess := CompileHelixSR(@OnCompileProgress);
  except
    on E: Exception do
    begin
      FSuccess := False;
      WriteLn('[HELIXSR] Compile error: ', E.Message);
    end;
  end;
end;

{ TDlssNrExtractThread }

constructor TDlssNrExtractThread.Create(AOwner: TObject; const AModelPath: string; const AArch: string = '');
begin
  inherited Create(True);
  FOwner := AOwner;
  FModelPath := AModelPath;
  FArch := AArch;
  FSuccess := False;
  FErrorMsg := '';
  FPercent := 0;
  FStatus := '';
  FreeOnTerminate := False;
end;

procedure TDlssNrExtractThread.DoUpdateProgress;
var
  MainForm: Tgoverlayform;
begin
  if Assigned(FOwner) and (FOwner is Tgoverlayform) then
  begin
    MainForm := Tgoverlayform(FOwner);
    if Assigned(MainForm.updateProgressBar) and MainForm.updateProgressBar.Visible then
      MainForm.updateProgressBar.Position := FPercent;
    if Assigned(MainForm.updatestatusLabel) and MainForm.updatestatusLabel.Visible then
    begin
      if FStatus <> '' then
        MainForm.updatestatusLabel.Caption := FStatus;
    end;
  end;
end;

procedure TDlssNrExtractThread.OnExtractProgress(APercent: Integer; const AStatus: string);
begin
  if Terminated then Exit;
  FPercent := APercent;
  FStatus := AStatus;
  Synchronize(@DoUpdateProgress);
end;

procedure TDlssNrExtractThread.Execute;
begin
  try
    FSuccess := ExtractDlssNrModel(FModelPath, FErrorMsg, @OnExtractProgress, FArch);
  except
    on E: Exception do
    begin
      FSuccess := False;
      FErrorMsg := E.Message;
      WriteLn('[DLSS-NR] Extract error: ', E.Message);
    end;
  end;
end;

{ TChangelogFetchThread }

constructor TChangelogFetchThread.Create(const AVersion: string);
begin
  inherited Create(True);
  FVersion := AVersion;
  FReleaseNotes := '';
  FreeOnTerminate := True;
end;

procedure TChangelogFetchThread.DoShowChangelog;
begin
  if Assigned(goverlayform) and ((not goverlayform.Visible) or Assigned(goverlayform.FSplashForm)) then
  begin
    goverlayform.FDeferredChangelogVersion := FVersion;
    goverlayform.FDeferredChangelogNotes   := FReleaseNotes;
    Application.QueueAsyncCall(@goverlayform.DeferredShowChangelogPopup, 0);
    Exit;
  end;
  ShowChangelogPopup(FVersion, FReleaseNotes);
end;

procedure Tgoverlayform.DeferredShowChangelogPopup(Data: PtrInt);
begin
  if (not Visible) or Assigned(FSplashForm) then
  begin
    Application.QueueAsyncCall(@DeferredShowChangelogPopup, 0);
    Exit;
  end;
  ShowChangelogPopup(FDeferredChangelogVersion, FDeferredChangelogNotes);
end;

procedure TChangelogFetchThread.Execute;
begin
  FReleaseNotes := GetReleaseNotes(FVersion);
  if not Terminated then
    Synchronize(@DoShowChangelog);
end;

procedure Tgoverlayform.CheckAndShowChangelog;
var
  IniFile: TIniFile;
  ConfigPath, ConfigDir, SeenVer: string;
begin
  // Test mode: skip release-notes fetch (network) and popup entirely
  if GetEnvironmentVariable('GOVERLAY_TEST') = '1' then Exit;
  try
    ConfigPath := GetConfigFilePath;
    ConfigDir := ExtractFilePath(ConfigPath);
    if not DirectoryExists(ConfigDir) then
      ForceDirectories(ConfigDir);

    IniFile := TIniFile.Create(ConfigPath);
    try
      SeenVer := IniFile.ReadString('General', 'ChangelogSeenVersion', '');
      if SeenVer <> GVERSION then
      begin
        // Mark as seen immediately so a crash in the thread won't re-show it
        IniFile.WriteString('General', 'ChangelogSeenVersion', GVERSION);
        // Fetch release notes and show popup asynchronously (avoids blocking main thread on curl)
        with TChangelogFetchThread.Create(GVERSION) do
          Start;
      end;
    finally
      IniFile.Free;
    end;
  except
    // Fail silently so startup isn't aborted
  end;
end;

procedure Tgoverlayform.CheckAppImageIntegrationAsync(Data: PtrInt);
begin
  if ShouldShowIntegrationPrompt then
    ShowAppImageIntegrationDialog(Self, GetAppBaseDir);
end;

procedure Tgoverlayform.ShowChangelogAsync(Data: PtrInt);
begin
  CheckAndShowChangelog;
end;

procedure Tgoverlayform.whatsNewMenuItemClick(Sender: TObject);
begin
  with TChangelogFetchThread.Create(GVERSION) do
    Start;
end;

procedure Tgoverlayform.RefreshGameCardsAsync(Data: PtrInt);
begin
  TGamesTabHelper(FGamesHelper).RefreshGameCardsAsync(Data);
end;

procedure Tgoverlayform.BuildNextGameCardsBatchAsync(Data: PtrInt);
begin
  if Assigned(FGamesHelper) then
    TGamesTabHelper(FGamesHelper).BuildNextGameCardsBatch(Data);
end;

procedure Tgoverlayform.PatchGameFGModWineDllOverrides(const AFGModFile: string; AEnabled: Boolean);
begin
  // Obsolete: bgmod handles OptiScaler overrides natively
end;

procedure Tgoverlayform.PatchGameFGModConditionalExport(const AFGModFile, AConditionalLine, ASearchKey: string);
begin
  // Obsolete: bgmod handles tool conditionals natively
end;

procedure Tgoverlayform.PatchGameFGModConfigPath(const AFGModFile, AEnvVar, AConfigPath: string);
var
  ConfigPath: string;
  Ini: TIniFile;
begin
  ConfigPath := ExtractFilePath(AFGModFile) + 'bgmod.conf';
  ForceDirectories(ExtractFilePath(ConfigPath));
  Ini := TIniFile.Create(ConfigPath);
  try
    Ini.WriteString('Env', AEnvVar, AConfigPath);
  finally
    Ini.Free;
  end;
end;

procedure Tgoverlayform.EnsureGameFGModOptiScalerConditional(const AFGModFile: string);
begin
  // Obsolete: bgmod binary manages OptiScaler conditional logic natively.
end;

function IsProcessRunningPure(const ProcName: string): Boolean;
var
  SR: TSearchRec;
  Pid: Integer;
  CommPath, Name: string;
  SL: TStringList;
begin
  Result := False;
  if FindFirst('/proc/*', faDirectory, SR) = 0 then
  begin
    try
      repeat
        if (SR.Attr and faDirectory = faDirectory) and TryStrToInt(SR.Name, Pid) then
        begin
          CommPath := '/proc/' + SR.Name + '/comm';
          if FileExists(CommPath) then
          begin
            SL := TStringList.Create;
            try
              SL.LoadFromFile(CommPath);
              if SL.Count > 0 then
              begin
                Name := Trim(SL[0]);
                if Name = ProcName then
                begin
                  Result := True;
                  Break;
                end;
              end;
            finally
              SL.Free;
            end;
          end;
        end;
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;
end;

procedure Tgoverlayform.BenchmarkTimerTick(Sender: TObject);
var
  ProcCheck: TProcess;
  IsRunning: Boolean;
  ExitCode: Integer;
begin
  DbgLog(Format('BenchmarkTimerTick: WasRunning=%d Started=%d StartTicks=%d', 
    [Ord(FBenchmarkWasRunning), Ord(FBenchmarkStarted), FBenchmarkStartTicks]));

  if not FBenchmarkWasRunning then
  begin
    FBenchmarkTimer.Enabled := False;
    DbgLog('BenchmarkTimerTick: FBenchmarkWasRunning is False. Disabling timer.');
    Exit;
  end;

  // Primary check: Pure Pascal proc search
  IsRunning := IsProcessRunningPure('pascube');
  DbgLog(Format('BenchmarkTimerTick: IsProcessRunningPure = %d', [Ord(IsRunning)]));

  if not IsRunning then
  begin
    // Fallback: pgrep check
    ProcCheck := TProcess.Create(nil);
    try
      ProcCheck.Executable := 'pgrep';
      ProcCheck.Parameters.Add('-x');
      ProcCheck.Parameters.Add('pascube');
      ProcCheck.Options := [poWaitOnExit];
      ProcCheck.Execute;
      ExitCode := ProcCheck.ExitStatus;
      DbgLog(Format('BenchmarkTimerTick: pgrep fallback exit code = %d', [ExitCode]));
      if ExitCode = 0 then
        IsRunning := True;
    except
      on E: Exception do
      begin
        DbgLog('BenchmarkTimerTick: Exception during pgrep execute: ' + E.Message);
      end;
    end;
    ProcCheck.Free;
  end;

  DbgLog(Format('BenchmarkTimerTick: Final IsRunning=%d', [Ord(IsRunning)]));

  if IsRunning then
  begin
    if not FBenchmarkStarted then
    begin
      FBenchmarkStarted := True;
      DbgLog('BenchmarkTimerTick: pascube started successfully in process table.');
    end;
    if Assigned(FFADock) and not FFADock.PreviewRunning then
      FFADock.PreviewRunning := True;
  end
  else
  begin
     if Assigned(FFADock) and FFADock.PreviewRunning then
       FFADock.PreviewRunning := False;
     if FBenchmarkStarted then
     begin
       FBenchmarkTimer.Enabled := False;
       FBenchmarkWasRunning := False;
       DbgLog('BenchmarkTimerTick: pascube terminated. Results shown in PasCube overlay.');
       CopyPasCubeLogs;
       if Assigned(FHomeHelper) then
         THomeTabHelper(FHomeHelper).RefreshUserNickname;
     end
     else
     begin
       Inc(FBenchmarkStartTicks);
       if FBenchmarkStartTicks > 15 then
       begin
         FBenchmarkTimer.Enabled := False;
         FBenchmarkWasRunning := False;
         DbgLog('BenchmarkTimerTick: pascube failed to start within 15 seconds. Aborting.');
       end;
     end;
   end;
 end;

procedure Tgoverlayform.CopyPasCubeLogs;
var
  PasCubeDir, LogsDir, SrcDebug, SrcThread, DestDebug, DestThread: string;
  PasCubeCmd: string;
begin
  try
    LogsDir := TConfigManager.GetGoverlayLogsDir;
    TConfigManager.EnsureDirectoryExists(LogsDir);

    PasCubeCmd := GetPasCubeCommand;
    PasCubeDir := ExtractFilePath(PasCubeCmd);
    if PasCubeDir = '' then
      PasCubeDir := ExtractFilePath(ParamStr(0));

    SrcDebug := IncludeTrailingPathDelimiter(PasCubeDir) + 'pascube_debug.log';
    SrcThread := IncludeTrailingPathDelimiter(PasCubeDir) + 'pascube_thread.log';
    DestDebug := IncludeTrailingPathDelimiter(LogsDir) + 'pascube_debug.log';
    DestThread := IncludeTrailingPathDelimiter(LogsDir) + 'pascube_thread.log';

    if FileExists(SrcDebug) then
    begin
      CopyFile(SrcDebug, DestDebug);
      DbgLog('CopyPasCubeLogs: copied pascube_debug.log to ' + DestDebug);
    end
    else
      DbgLog('CopyPasCubeLogs: pascube_debug.log not found at ' + SrcDebug);

    if FileExists(SrcThread) then
    begin
      CopyFile(SrcThread, DestThread);
      DbgLog('CopyPasCubeLogs: copied pascube_thread.log to ' + DestThread);
    end
    else
      DbgLog('CopyPasCubeLogs: pascube_thread.log not found at ' + SrcThread);
  except
    on E: Exception do
      DbgLog('CopyPasCubeLogs: exception: ' + E.Message);
  end;
end;

initialization
  InstallStdoutHook;

end.
