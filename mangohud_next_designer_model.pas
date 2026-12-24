unit mangohud_next_designer_model;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, StrUtils, Math, fpjson, jsonparser;

type
  TMhChipKind = (
    mckMetric,
    mckText,
    mckIcon,
    mckGraph,
    mckProgress,
    mckDivider,
    mckSpacer,
    mckExec
  );

  TMhAlign = (maLeft, maCenter, maRight, maDefault);
  TMhUnitMode = (mumAuto, mumNone, mumCustom);
  TMhSepRight = (msrNone, msrChar, msrLine);
  TMhAccentEdge = (maeNone, maeTop, maeLeft, maeRight, maeLeftRight);
  TMhSectionDir = (msdVertical, msdHorizontal);

  TMhAnchor = (
    manNone,
    manTopLeft, manTopCenter, manTopRight,
    manMidLeft, manCenter, manMidRight,
    manBotLeft, manBotCenter, manBotRight
  );

  TMhPresetKind = (
    mpkDefault,
    mpkFpsOnly,
    mpkMinimalHorizontal,
    mpkDetailed,
    mpkMultiWindow
  );

  TMhChipCatalogItem = record
    Id: string;
    Title: string;
    Category: string;
    Description: string;
    Kind: TMhChipKind;
    MetricKey: string;
    DefaultText: string;
    DefaultFormat: string;
    DefaultColor: string;
    DefaultRole: string;
    DefaultPrecision: Integer;
    DefaultUnitMode: TMhUnitMode;
    DefaultCustomUnit: string;
    ProgressMaxKey: string;
  end;

  { TMhChip }
  TMhChip = class(TObject)
  public
    Kind: TMhChipKind;
    MetricKey: string;
    GpuIndex: Integer;
    CoreIndex: Integer;
    Text: string;
    FormatStr: string;
    Precision: Integer;
    UnitMode: TMhUnitMode;
    CustomUnit: string;
    Color: string;
    BgColor: string;
    FontSize: Integer;
    Padding: Integer;
    Align: TMhAlign;
    ColSpan: Integer;
    Truncate: Integer;
    ValueReserve: Integer;
    SeparatorRight: TMhSepRight;
    SeparatorChar: string;
    SeparatorColor: string;
    SeparatorThickness: Integer;
    BorderTop: Boolean;
    BorderBottom: Boolean;
    BorderLeft: Boolean;
    BorderRight: Boolean;
    BorderColor: string;
    BorderThickness: Integer;
    ExecCommand: string;
    ProgressMaxKey: string;
    Role: string;

    constructor Create;
    function Clone: TMhChip;
    function BorderEdgesToJsonArray: TJSONArray;
    function DisplayLabel: string;
    function ToJson: TJSONObject;
    procedure FromJson(AObj: TJSONObject);
  end;

  { TMhRow }
  TMhRow = class(TObject)
  private
    FChips: TFPList;
    function GetChip(AIndex: Integer): TMhChip;
    function GetChipCount: Integer;
  public
    BgColor: string;
    Padding: Integer;
    ColGap: Integer;

    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    function AddChip(AChip: TMhChip): Integer;
    procedure InsertChip(AIndex: Integer; AChip: TMhChip);
    procedure DeleteChip(AIndex: Integer);
    procedure MoveChip(AFrom, ATo: Integer);
    function Clone: TMhRow;
    function ToJson: TJSONObject;
    procedure FromJson(AObj: TJSONObject);

    property ChipCount: Integer read GetChipCount;
    property Chips[AIndex: Integer]: TMhChip read GetChip;
  end;

  { TMhSection }
  TMhSection = class(TObject)
  private
    FRows: TFPList;
    function GetRow(AIndex: Integer): TMhRow;
    function GetRowCount: Integer;
  public
    Title: string;
    BgColor: string;
    Padding: Integer;
    ColGap: Integer;
    RowGap: Integer;
    TrimBackground: Boolean;
    DebugCellBoxes: Boolean;
    AccentEdge: TMhAccentEdge;
    AccentColor: string;
    AccentColor2: string;
    AccentThickness: Integer;
    SeparatorAfter: Boolean;
    SeparatorColor: string;
    SeparatorThickness: Integer;
    Scale: Double;

    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    function AddRow(ARow: TMhRow): Integer;
    procedure InsertRow(AIndex: Integer; ARow: TMhRow);
    procedure DeleteRow(AIndex: Integer);
    procedure MoveRow(AFrom, ATo: Integer);
    function Clone: TMhSection;
    function ToJson: TJSONObject;
    procedure FromJson(AObj: TJSONObject);

    property RowCount: Integer read GetRowCount;
    property Rows[AIndex: Integer]: TMhRow read GetRow;
  end;

  { TMhWindow }
  TMhWindow = class(TObject)
  private
    FSections: TFPList;
    function GetSection(AIndex: Integer): TMhSection;
    function GetSectionCount: Integer;
  public
    Title: string;
    PosX: Integer;
    PosY: Integer;
    Anchor: TMhAnchor;
    MarginX: Integer;
    MarginY: Integer;
    Background: Boolean;
    SectionDirection: TMhSectionDir;
    SectionGap: Integer;
    WindowAccentEdge: TMhAccentEdge;
    WindowAccentColor: string;
    WindowAccentThickness: Integer;
    Scale: Double;

    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    function AddSection(ASec: TMhSection): Integer;
    procedure InsertSection(AIndex: Integer; ASec: TMhSection);
    procedure DeleteSection(AIndex: Integer);
    procedure MoveSection(AFrom, ATo: Integer);
    function Clone: TMhWindow;
    function ToJson: TJSONObject;
    procedure FromJson(AObj: TJSONObject);

    property SectionCount: Integer read GetSectionCount;
    property Sections[AIndex: Integer]: TMhSection read GetSection;
  end;

  { TMhDesignerDoc }
  TMhDesignerDoc = class(TObject)
  private
    FWindows: TFPList;
    function GetWindow(AIndex: Integer): TMhWindow;
    function GetWindowCount: Integer;
  public
    Version: Integer;
    CanvasWidth: Integer;
    CanvasHeight: Integer;

    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    function AddWindow(AWin: TMhWindow): Integer;
    procedure DeleteWindow(AIndex: Integer);
    procedure Assign(ASource: TMhDesignerDoc);
    function ToJsonObject: TJSONObject;
    function SaveToJson: string;
    function LoadFromJson(const AStr: string): Boolean;
    function SaveToFile(const AFilePath: string): Boolean;
    function LoadFromFile(const AFilePath: string): Boolean;
    procedure EnsureNonEmpty;
    procedure ApplyColorPalette(const AGpuCol, ACpuCol, AVramCol, ARamCol, AEngCol, ATxtCol: string);
    function CompileHudYaml(AGlobalGpuIndex: Integer = 0;
      const ADefaultTextColor: string = 'ffffff'; ABaseFontSize: Integer = 24): string;

    property WindowCount: Integer read GetWindowCount;
    property Windows[AIndex: Integer]: TMhWindow read GetWindow;
  end;

  { TMhUndoStack }
  TMhUndoStack = class(TObject)
  private
    FStates: TStringList;
    FIndex: Integer;
    FMaxDepth: Integer;
  public
    constructor Create(AMaxDepth: Integer = 50);
    destructor Destroy; override;
    procedure Clear;
    procedure Reset(ADoc: TMhDesignerDoc);
    procedure Push(ADoc: TMhDesignerDoc);
    function CanUndo: Boolean;
    function CanRedo: Boolean;
    function Undo(ADoc: TMhDesignerDoc): Boolean;
    function Redo(ADoc: TMhDesignerDoc): Boolean;
  end;

const
  STOCK_FULL_THEME_ID = 'stock-full';

function GetDetectedCpuCoreCount: Integer;
procedure BuildFullDesignerDoc(ADoc: TMhDesignerDoc; ACoreCount: Integer = -1);

function GetChipCatalogCount: Integer;
function GetChipCatalogItem(AIndex: Integer): TMhChipCatalogItem;
function GetBuiltInChipCatalogCount: Integer;
function GetBuiltInChipCatalogItem(AIndex: Integer): TMhChipCatalogItem;
procedure SetDiscoveredChipCatalogItems(const AItems: array of TMhChipCatalogItem);
procedure ClearDiscoveredChipCatalogItems;
function FindChipCatalogItem(const AId: string; out AItem: TMhChipCatalogItem): Boolean;
function CreateChipFromCatalog(const AId: string): TMhChip;
function MockSampleTextForChip(AChip: TMhChip): string;
function MockSampleTextForCatalogItem(const AItem: TMhChipCatalogItem): string;
procedure BuildPresetDoc(ADoc: TMhDesignerDoc; APreset: TMhPresetKind;
  const AGpuCol: string = '2e9762'; const ACpuCol: string = '2e97cb';
  const AVramCol: string = 'ad64c1'; const ARamCol: string = 'c26693';
  const AEngCol: string = 'eb5b5b'; const ATxtCol: string = 'ffffff';
  AGpuIndex: Integer = 0; const AGpuLabel: string = 'GPU'; const ACpuLabel: string = 'CPU';
  AUseIcons: Boolean = False; APosX: Integer = 10; APosY: Integer = 10);

function ChipKindToStr(K: TMhChipKind): string;
function StrToChipKind(const S: string): TMhChipKind;
function AlignToStr(A: TMhAlign): string;
function StrToAlign(const S: string): TMhAlign;
function UnitModeToStr(U: TMhUnitMode): string;
function StrToUnitMode(const S: string): TMhUnitMode;
function SepRightToStr(R: TMhSepRight): string;
function StrToSepRight(const S: string): TMhSepRight;
function AccentEdgeToStr(E: TMhAccentEdge): string;
function StrToAccentEdge(const S: string): TMhAccentEdge;
function SectionDirToStr(D: TMhSectionDir): string;
function StrToSectionDir(const S: string): TMhSectionDir;
function AnchorToStr(A: TMhAnchor): string;
function StrToAnchor(const S: string): TMhAnchor;
function DesignerYamlQuote(const S: string): string;
function DesignerSanitizeHex(const S, AFallback: string): string;
function MetricKeyToYamlValue(const AMetricKey: string; AGpuIdx, ACoreIdx: Integer): string;

implementation

const
  CHIP_CATALOG: array[0..74] of TMhChipCatalogItem = (
    // Performance
    (Id: 'fps'; Title: 'FPS'; Category: 'Performance'; Description: 'Frames per second';
      Kind: mckMetric; MetricKey: 'FPS'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: 0;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'frametime'; Title: 'Frametime'; Category: 'Performance'; Description: 'Frame time in ms';
      Kind: mckMetric; MetricKey: 'FRAMETIME'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: 2;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'frametime_min'; Title: 'FT Min'; Category: 'Performance'; Description: 'Minimum frametime';
      Kind: mckMetric; MetricKey: 'FRAMETIME_MIN'; DefaultText: ''; DefaultFormat: 'MIN %.1f';
      DefaultColor: '94a3b8'; DefaultRole: 'text'; DefaultPrecision: 1;
      DefaultUnitMode: mumCustom; DefaultCustomUnit: 'ms'; ProgressMaxKey: ''),
    (Id: 'frametime_max'; Title: 'FT Max'; Category: 'Performance'; Description: 'Maximum frametime';
      Kind: mckMetric; MetricKey: 'FRAMETIME_MAX'; DefaultText: ''; DefaultFormat: 'MAX %.1f';
      DefaultColor: '94a3b8'; DefaultRole: 'text'; DefaultPrecision: 1;
      DefaultUnitMode: mumCustom; DefaultCustomUnit: 'ms'; ProgressMaxKey: ''),
    (Id: 'app_frametime'; Title: 'App Frametime'; Category: 'Performance'; Description: 'Application frame time in ms';
      Kind: mckMetric; MetricKey: 'APP_FRAMETIME'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: 2;
      DefaultUnitMode: mumCustom; DefaultCustomUnit: 'ms'; ProgressMaxKey: ''),
    (Id: 'app_frametime_min'; Title: 'App FT Min'; Category: 'Performance'; Description: 'Minimum application frametime';
      Kind: mckMetric; MetricKey: 'APP_FRAMETIME_MIN'; DefaultText: ''; DefaultFormat: 'MIN %.1f';
      DefaultColor: '94a3b8'; DefaultRole: 'text'; DefaultPrecision: 1;
      DefaultUnitMode: mumCustom; DefaultCustomUnit: 'ms'; ProgressMaxKey: ''),
    (Id: 'app_frametime_max'; Title: 'App FT Max'; Category: 'Performance'; Description: 'Maximum application frametime';
      Kind: mckMetric; MetricKey: 'APP_FRAMETIME_MAX'; DefaultText: ''; DefaultFormat: 'MAX %.1f';
      DefaultColor: '94a3b8'; DefaultRole: 'text'; DefaultPrecision: 1;
      DefaultUnitMode: mumCustom; DefaultCustomUnit: 'ms'; ProgressMaxKey: ''),
    (Id: 'app_frametimes'; Title: 'App Frametimes'; Category: 'Performance'; Description: 'Application frametime series plot';
      Kind: mckGraph; MetricKey: 'APP_FRAMETIMES'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumCustom; DefaultCustomUnit: 'ms'; ProgressMaxKey: ''),
    (Id: 'hud_frametime'; Title: 'HUD Frametime'; Category: 'Performance'; Description: 'HUD overlay frame time in ms';
      Kind: mckMetric; MetricKey: 'HUD_FRAMETIME'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: 2;
      DefaultUnitMode: mumCustom; DefaultCustomUnit: 'ms'; ProgressMaxKey: ''),
    (Id: 'hud_frametime_min'; Title: 'HUD FT Min'; Category: 'Performance'; Description: 'Minimum HUD frametime';
      Kind: mckMetric; MetricKey: 'HUD_FRAMETIME_MIN'; DefaultText: ''; DefaultFormat: 'MIN %.1f';
      DefaultColor: '94a3b8'; DefaultRole: 'text'; DefaultPrecision: 1;
      DefaultUnitMode: mumCustom; DefaultCustomUnit: 'ms'; ProgressMaxKey: ''),
    (Id: 'hud_frametime_max'; Title: 'HUD FT Max'; Category: 'Performance'; Description: 'Maximum HUD frametime';
      Kind: mckMetric; MetricKey: 'HUD_FRAMETIME_MAX'; DefaultText: ''; DefaultFormat: 'MAX %.1f';
      DefaultColor: '94a3b8'; DefaultRole: 'text'; DefaultPrecision: 1;
      DefaultUnitMode: mumCustom; DefaultCustomUnit: 'ms'; ProgressMaxKey: ''),
    (Id: 'hud_frametimes'; Title: 'HUD Frametimes'; Category: 'Performance'; Description: 'HUD frametime series plot';
      Kind: mckGraph; MetricKey: 'HUD_FRAMETIMES'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumCustom; DefaultCustomUnit: 'ms'; ProgressMaxKey: ''),
    (Id: 'refresh_frametime'; Title: 'Refresh Frametime'; Category: 'Performance'; Description: 'Display refresh interval in ms';
      Kind: mckMetric; MetricKey: 'REFRESH_FRAMETIME'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: 2;
      DefaultUnitMode: mumCustom; DefaultCustomUnit: 'ms'; ProgressMaxKey: ''),
    (Id: 'refresh_frametime_min'; Title: 'Refresh FT Min'; Category: 'Performance'; Description: 'Minimum refresh interval';
      Kind: mckMetric; MetricKey: 'REFRESH_FRAMETIME_MIN'; DefaultText: ''; DefaultFormat: 'MIN %.1f';
      DefaultColor: '94a3b8'; DefaultRole: 'text'; DefaultPrecision: 1;
      DefaultUnitMode: mumCustom; DefaultCustomUnit: 'ms'; ProgressMaxKey: ''),
    (Id: 'refresh_frametime_max'; Title: 'Refresh FT Max'; Category: 'Performance'; Description: 'Maximum refresh interval';
      Kind: mckMetric; MetricKey: 'REFRESH_FRAMETIME_MAX'; DefaultText: ''; DefaultFormat: 'MAX %.1f';
      DefaultColor: '94a3b8'; DefaultRole: 'text'; DefaultPrecision: 1;
      DefaultUnitMode: mumCustom; DefaultCustomUnit: 'ms'; ProgressMaxKey: ''),
    (Id: 'refresh_frametimes'; Title: 'Refresh Frametimes'; Category: 'Performance'; Description: 'Refresh interval series plot';
      Kind: mckGraph; MetricKey: 'REFRESH_FRAMETIMES'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumCustom; DefaultCustomUnit: 'ms'; ProgressMaxKey: ''),
    (Id: 'engine_name'; Title: 'Engine'; Category: 'Engine & Display'; Description: 'Graphics API / Engine';
      Kind: mckMetric; MetricKey: 'ENGINE_NAME'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'eb5b5b'; DefaultRole: 'engine'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'vulkan_driver'; Title: 'Vulkan Driver'; Category: 'Engine & Display'; Description: 'Active Vulkan driver';
      Kind: mckMetric; MetricKey: 'VULKAN_DRIVER'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'refresh_fps'; Title: 'Refresh FPS'; Category: 'Engine & Display'; Description: 'Display refresh rate';
      Kind: mckMetric; MetricKey: 'REFRESH_FPS'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'app_fps'; Title: 'App FPS'; Category: 'Performance'; Description: 'Application FPS';
      Kind: mckMetric; MetricKey: 'APP_FPS'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'hud_fps'; Title: 'HUD FPS'; Category: 'Performance'; Description: 'HUD render FPS';
      Kind: mckMetric; MetricKey: 'HUD_FPS'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'frame_count'; Title: 'Frame Count'; Category: 'Performance'; Description: 'Total rendered frames';
      Kind: mckMetric; MetricKey: 'FRAME_COUNT'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'hdr'; Title: 'HDR'; Category: 'Engine & Display'; Description: 'HDR status';
      Kind: mckMetric; MetricKey: 'HDR'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'anti_lag'; Title: 'Anti-Lag'; Category: 'Engine & Display'; Description: 'AMD Anti-Lag status';
      Kind: mckMetric; MetricKey: 'ANTI_LAG'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'resolution'; Title: 'Resolution'; Category: 'Engine & Display'; Description: 'Viewport resolution';
      Kind: mckMetric; MetricKey: 'RESOLUTION'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: '94a3b8'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'focused'; Title: 'Window Focused'; Category: 'Engine & Display'; Description: 'Application window focus state';
      Kind: mckMetric; MetricKey: 'FOCUSED'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'focused_seats'; Title: 'Focused Seats'; Category: 'Engine & Display'; Description: 'Wayland seats focusing the window';
      Kind: mckMetric; MetricKey: 'FOCUSED_SEATS'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),

    // GPU
    (Id: 'gpu_name'; Title: 'GPU Name'; Category: 'GPU'; Description: 'Active GPU model name';
      Kind: mckMetric; MetricKey: 'GPU.NAME'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: '2e9762'; DefaultRole: 'gpu'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'gpu_load'; Title: 'GPU Load'; Category: 'GPU'; Description: 'GPU utilization %';
      Kind: mckMetric; MetricKey: 'GPU.LOAD'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: 0;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'gpu_temp'; Title: 'GPU Temp'; Category: 'GPU'; Description: 'GPU core temperature';
      Kind: mckMetric; MetricKey: 'GPU.TEMP'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: 0;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'gpu_junc'; Title: 'GPU Junction'; Category: 'GPU'; Description: 'GPU hotspot/junction temp';
      Kind: mckMetric; MetricKey: 'GPU.JUNCTION_TEMP'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: 0;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'gpu_clock'; Title: 'GPU Clock'; Category: 'GPU'; Description: 'GPU core clock MHz';
      Kind: mckMetric; MetricKey: 'GPU.CORE_CLOCK'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: 0;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'gpu_power'; Title: 'GPU Power'; Category: 'GPU'; Description: 'GPU board power draw';
      Kind: mckMetric; MetricKey: 'GPU.POWER'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: 0;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'gpu_power_lim'; Title: 'GPU Power Limit'; Category: 'GPU'; Description: 'GPU power cap W';
      Kind: mckMetric; MetricKey: 'GPU.POWER_LIMIT'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: 0;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'gpu_volt'; Title: 'GPU Voltage'; Category: 'GPU'; Description: 'GPU core voltage mV';
      Kind: mckMetric; MetricKey: 'GPU.VOLTAGE'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'gpu_fan'; Title: 'GPU Fan'; Category: 'GPU'; Description: 'GPU fan speed';
      Kind: mckMetric; MetricKey: 'GPU.FAN_SPEED'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'vram_used'; Title: 'VRAM Used'; Category: 'GPU'; Description: 'Used VRAM in GiB';
      Kind: mckMetric; MetricKey: 'GPU.VRAM_USED'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: 1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'vram_used_total'; Title: 'VRAM Used/Total'; Category: 'GPU'; Description: 'VRAM used / total GiB';
      Kind: mckMetric; MetricKey: 'GPU.VRAM_USED_TOTAL'; DefaultText: ''; DefaultFormat: '%.1f / %.1f';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: 1;
      DefaultUnitMode: mumCustom; DefaultCustomUnit: 'GiB'; ProgressMaxKey: ''),
    (Id: 'vram_total'; Title: 'VRAM Total'; Category: 'GPU'; Description: 'Total dedicated GPU VRAM in GiB';
      Kind: mckMetric; MetricKey: 'GPU.VRAM_TOTAL'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ad64c1'; DefaultRole: 'vram'; DefaultPrecision: 1;
      DefaultUnitMode: mumCustom; DefaultCustomUnit: 'GiB'; ProgressMaxKey: ''),
    (Id: 'proc_gtt'; Title: 'Process GTT'; Category: 'GPU'; Description: 'Per-process shared GTT memory used';
      Kind: mckMetric; MetricKey: 'GPU.PROCESS_GTT_USED'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ad64c1'; DefaultRole: 'vram'; DefaultPrecision: 1;
      DefaultUnitMode: mumCustom; DefaultCustomUnit: 'GiB'; ProgressMaxKey: ''),
    (Id: 'gtt_used'; Title: 'GTT Used'; Category: 'GPU'; Description: 'Shared GTT memory used';
      Kind: mckMetric; MetricKey: 'GPU.GTT_USED'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: 1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'vram_clock'; Title: 'VRAM Clock'; Category: 'GPU'; Description: 'VRAM memory clock';
      Kind: mckMetric; MetricKey: 'GPU.VRAM_CLOCK'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: 0;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'vram_temp'; Title: 'VRAM Temp'; Category: 'GPU'; Description: 'VRAM temperature';
      Kind: mckMetric; MetricKey: 'GPU.VRAM_TEMP'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: 0;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'proc_gpu_load'; Title: 'Proc GPU Load'; Category: 'GPU'; Description: 'Per-process GPU load';
      Kind: mckMetric; MetricKey: 'GPU.PROCESS_LOAD'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: 0;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'proc_vram'; Title: 'Proc VRAM'; Category: 'GPU'; Description: 'Per-process VRAM used';
      Kind: mckMetric; MetricKey: 'GPU.PROCESS_VRAM_USED'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: 1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),

    // CPU & RAM
    (Id: 'cpu_load'; Title: 'CPU Load'; Category: 'CPU & RAM'; Description: 'Total CPU utilization %';
      Kind: mckMetric; MetricKey: 'CPU.LOAD'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: 0;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'cpu_max_load'; Title: 'CPU Max Core'; Category: 'CPU & RAM'; Description: 'Busiest core load %';
      Kind: mckMetric; MetricKey: 'CPU.MAX_LOAD'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: 0;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'cpu_freq'; Title: 'CPU Freq'; Category: 'CPU & RAM'; Description: 'CPU frequency MHz';
      Kind: mckMetric; MetricKey: 'CPU.FREQ'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: 0;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'cpu_temp'; Title: 'CPU Temp'; Category: 'CPU & RAM'; Description: 'CPU package temperature';
      Kind: mckMetric; MetricKey: 'CPU.TEMP'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: 0;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'cpu_power'; Title: 'CPU Power'; Category: 'CPU & RAM'; Description: 'CPU package power W';
      Kind: mckMetric; MetricKey: 'CPU.POWER'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: 0;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'cpu_uncore'; Title: 'Uncore Power'; Category: 'CPU & RAM'; Description: 'CPU uncore/SoC power W';
      Kind: mckMetric; MetricKey: 'CPU.UNCORE_POWER'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: 0;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'cpu_core_load'; Title: 'CPU Core N'; Category: 'CPU & RAM'; Description: 'Per-core CPU load';
      Kind: mckMetric; MetricKey: 'CPU.CORE_LOAD'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: 0;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'cpu_core_freq'; Title: 'CPU Core Freq'; Category: 'CPU & RAM'; Description: 'Per-core CPU frequency in MHz';
      Kind: mckMetric; MetricKey: 'CPU.CORE_FREQ'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: '2e97cb'; DefaultRole: 'cpu'; DefaultPrecision: 0;
      DefaultUnitMode: mumCustom; DefaultCustomUnit: 'MHz'; ProgressMaxKey: ''),
    (Id: 'ram_used'; Title: 'RAM Used'; Category: 'CPU & RAM'; Description: 'System RAM used GiB';
      Kind: mckMetric; MetricKey: 'RAM.USED'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: 1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'ram_total'; Title: 'RAM Total'; Category: 'CPU & RAM'; Description: 'Total installed system RAM in GiB';
      Kind: mckMetric; MetricKey: 'RAM.TOTAL'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'c26693'; DefaultRole: 'ram'; DefaultPrecision: 1;
      DefaultUnitMode: mumCustom; DefaultCustomUnit: 'GiB'; ProgressMaxKey: ''),
    (Id: 'ram_used_total'; Title: 'RAM Used/Total'; Category: 'CPU & RAM'; Description: 'System RAM used / total';
      Kind: mckMetric; MetricKey: 'RAM.USED_TOTAL'; DefaultText: ''; DefaultFormat: '%.1f / %.1f';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: 1;
      DefaultUnitMode: mumCustom; DefaultCustomUnit: 'GiB'; ProgressMaxKey: ''),
    (Id: 'swap_used'; Title: 'Swap Used'; Category: 'CPU & RAM'; Description: 'Swap memory used';
      Kind: mckMetric; MetricKey: 'RAM.SWAP_USED'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: 1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'ram_temp'; Title: 'RAM Temp'; Category: 'CPU & RAM'; Description: 'Memory DIMM temperature';
      Kind: mckMetric; MetricKey: 'RAM.TEMP'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: 0;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),

    // System & Extras
    (Id: 'os_name'; Title: 'OS'; Category: 'System & Extras'; Description: 'Operating system name';
      Kind: mckMetric; MetricKey: 'OS_NAME'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'kernel'; Title: 'Kernel'; Category: 'System & Extras'; Description: 'Linux kernel version';
      Kind: mckMetric; MetricKey: 'KERNEL'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'desktop_session'; Title: 'Session'; Category: 'System & Extras'; Description: 'Desktop session / compositor';
      Kind: mckMetric; MetricKey: 'DESKTOP_SESSION'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'arch'; Title: 'Arch'; Category: 'System & Extras'; Description: 'CPU architecture';
      Kind: mckMetric; MetricKey: 'ARCH'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'client_exe'; Title: 'Client Exe'; Category: 'System & Extras'; Description: 'Running executable name';
      Kind: mckMetric; MetricKey: 'CLIENT_EXE'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'cpu_name'; Title: 'CPU Model'; Category: 'CPU & RAM'; Description: 'CPU marketing name';
      Kind: mckMetric; MetricKey: 'CPU_NAME'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: '2e97cb'; DefaultRole: 'cpu'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'cpu_governor'; Title: 'Governor'; Category: 'CPU & RAM'; Description: 'CPU scaling governor';
      Kind: mckMetric; MetricKey: 'CPU_GOVERNOR'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'power_profile'; Title: 'Power Profile'; Category: 'System & Extras'; Description: 'System power profile';
      Kind: mckMetric; MetricKey: 'POWER_PROFILE'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'wine_version'; Title: 'Wine'; Category: 'System & Extras'; Description: 'Wine / Proton version';
      Kind: mckMetric; MetricKey: 'WINE_VERSION'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'winesync'; Title: 'WineSync'; Category: 'System & Extras'; Description: 'Esync / Fsync / NTSync';
      Kind: mckMetric; MetricKey: 'WINESYNC'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'gamemode'; Title: 'GameMode'; Category: 'System & Extras'; Description: 'Feral GameMode status';
      Kind: mckMetric; MetricKey: 'GAMEMODE'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'vkbasalt'; Title: 'vkBasalt'; Category: 'System & Extras'; Description: 'vkBasalt post-processing';
      Kind: mckMetric; MetricKey: 'VKBASALT'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'media'; Title: 'Media'; Category: 'System & Extras'; Description: 'Now playing media title';
      Kind: mckMetric; MetricKey: 'MEDIA_TITLE'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'media_album'; Title: 'Media Album'; Category: 'System & Extras'; Description: 'Now playing media album';
      Kind: mckMetric; MetricKey: 'MEDIA_ALBUM'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'media_artist'; Title: 'Media Artist'; Category: 'System & Extras'; Description: 'Now playing media artist';
      Kind: mckMetric; MetricKey: 'MEDIA_ARTIST'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),

    // Widgets & Layout
    (Id: 'graph'; Title: 'Frametime Graph'; Category: 'Widgets & Layout'; Description: 'Live frametime plot';
      Kind: mckGraph; MetricKey: 'FRAMETIMES'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: ''; DefaultRole: ''; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'progress'; Title: 'Progress Bar'; Category: 'Widgets & Layout'; Description: 'Progress bar bound to metric';
      Kind: mckProgress; MetricKey: 'GPU.LOAD'; DefaultText: ''; DefaultFormat: '';
      DefaultColor: '22d3ee'; DefaultRole: 'gpu'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: '')
  );

const
  EXTRA_WIDGETS: array[0..4] of TMhChipCatalogItem = (
    (Id: 'text'; Title: 'Text Label'; Category: 'Widgets & Layout'; Description: 'Custom static text label';
      Kind: mckText; MetricKey: ''; DefaultText: 'Label'; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'icon'; Title: 'Icon'; Category: 'Widgets & Layout'; Description: 'Built-in vector icon';
      Kind: mckIcon; MetricKey: ''; DefaultText: 'tachometer'; DefaultFormat: '';
      DefaultColor: '2e9762'; DefaultRole: 'gpu'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'divider'; Title: 'Divider Line'; Category: 'Widgets & Layout'; Description: 'Full-width 1px divider';
      Kind: mckDivider; MetricKey: ''; DefaultText: ''; DefaultFormat: '';
      DefaultColor: '2a3242ff'; DefaultRole: ''; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'spacer'; Title: 'Spacer'; Category: 'Widgets & Layout'; Description: 'Empty alignment cell';
      Kind: mckSpacer; MetricKey: ''; DefaultText: ''; DefaultFormat: '';
      DefaultColor: ''; DefaultRole: ''; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: ''),
    (Id: 'exec'; Title: 'Custom Exec'; Category: 'Widgets & Layout'; Description: 'Shell command output';
      Kind: mckExec; MetricKey: ''; DefaultText: 'Exec'; DefaultFormat: '';
      DefaultColor: 'ffffff'; DefaultRole: 'text'; DefaultPrecision: -1;
      DefaultUnitMode: mumAuto; DefaultCustomUnit: ''; ProgressMaxKey: '')
  );

function DesignerYamlQuote(const S: string): string;
var
  Escaped: string;
begin
  Escaped := StringReplace(S, '\', '\\', [rfReplaceAll]);
  Escaped := StringReplace(Escaped, '"', '\"', [rfReplaceAll]);
  Escaped := StringReplace(Escaped, #13, '', [rfReplaceAll]);
  Escaped := StringReplace(Escaped, #10, '\n', [rfReplaceAll]);
  Result := '"' + Escaped + '"';
end;

function DesignerSanitizeHex(const S, AFallback: string): string;
var
  Clean: string;
  i: Integer;
begin
  Clean := Trim(S);
  if (Clean <> '') and (Clean[1] = '#') then
    Delete(Clean, 1, 1);
  if (Length(Clean) <> 6) and (Length(Clean) <> 8) then
    Exit(AFallback);
  for i := 1 to Length(Clean) do
    if not (Clean[i] in ['0'..'9', 'a'..'f', 'A'..'F']) then
      Exit(AFallback);
  Result := LowerCase(Clean);
end;

function ChipKindToStr(K: TMhChipKind): string;
begin
  case K of
    mckMetric:   Result := 'metric';
    mckText:     Result := 'text';
    mckIcon:     Result := 'icon';
    mckGraph:    Result := 'graph';
    mckProgress: Result := 'progress';
    mckDivider:  Result := 'divider';
    mckSpacer:   Result := 'spacer';
    mckExec:     Result := 'exec';
  else
    Result := 'metric';
  end;
end;

function StrToChipKind(const S: string): TMhChipKind;
var
  L: string;
begin
  L := LowerCase(Trim(S));
  if L = 'text' then Result := mckText
  else if L = 'icon' then Result := mckIcon
  else if L = 'graph' then Result := mckGraph
  else if L = 'progress' then Result := mckProgress
  else if L = 'divider' then Result := mckDivider
  else if L = 'spacer' then Result := mckSpacer
  else if L = 'exec' then Result := mckExec
  else Result := mckMetric;
end;

function AlignToStr(A: TMhAlign): string;
begin
  case A of
    maCenter:  Result := 'center';
    maRight:   Result := 'right';
    maDefault: Result := 'default';
  else
    Result := 'left';
  end;
end;

function StrToAlign(const S: string): TMhAlign;
var
  L: string;
begin
  L := LowerCase(Trim(S));
  if L = 'center' then Result := maCenter
  else if L = 'right' then Result := maRight
  else if L = 'left' then Result := maLeft
  else Result := maDefault;
end;

function UnitModeToStr(U: TMhUnitMode): string;
begin
  case U of
    mumNone:   Result := 'none';
    mumCustom: Result := 'custom';
  else
    Result := 'auto';
  end;
end;

function StrToUnitMode(const S: string): TMhUnitMode;
var
  L: string;
begin
  L := LowerCase(Trim(S));
  if L = 'none' then Result := mumNone
  else if L = 'custom' then Result := mumCustom
  else Result := mumAuto;
end;

function SepRightToStr(R: TMhSepRight): string;
begin
  case R of
    msrChar: Result := 'char';
    msrLine: Result := 'line';
  else
    Result := 'none';
  end;
end;

function StrToSepRight(const S: string): TMhSepRight;
var
  L: string;
begin
  L := LowerCase(Trim(S));
  if L = 'char' then Result := msrChar
  else if L = 'line' then Result := msrLine
  else Result := msrNone;
end;

function AccentEdgeToStr(E: TMhAccentEdge): string;
begin
  case E of
    maeTop:       Result := 'top';
    maeLeft:      Result := 'left';
    maeRight:     Result := 'right';
    maeLeftRight: Result := 'left_right';
  else
    Result := 'none';
  end;
end;

function StrToAccentEdge(const S: string): TMhAccentEdge;
var
  L: string;
begin
  L := LowerCase(Trim(S));
  if L = 'top' then Result := maeTop
  else if L = 'left' then Result := maeLeft
  else if L = 'right' then Result := maeRight
  else if L = 'left_right' then Result := maeLeftRight
  else Result := maeNone;
end;

function SectionDirToStr(D: TMhSectionDir): string;
begin
  if D = msdHorizontal then Result := 'horizontal' else Result := 'vertical';
end;

function StrToSectionDir(const S: string): TMhSectionDir;
begin
  if LowerCase(Trim(S)) = 'horizontal' then Result := msdHorizontal else Result := msdVertical;
end;

function AnchorToStr(A: TMhAnchor): string;
begin
  case A of
    manTopLeft:   Result := 'top_left';
    manTopCenter: Result := 'top_center';
    manTopRight:  Result := 'top_right';
    manMidLeft:   Result := 'mid_left';
    manCenter:    Result := 'center';
    manMidRight:  Result := 'mid_right';
    manBotLeft:   Result := 'bot_left';
    manBotCenter: Result := 'bot_center';
    manBotRight:  Result := 'bot_right';
  else
    Result := 'none';
  end;
end;

function StrToAnchor(const S: string): TMhAnchor;
var
  L: string;
begin
  L := LowerCase(Trim(S));
  if L = 'top_left' then Result := manTopLeft
  else if L = 'top_center' then Result := manTopCenter
  else if L = 'top_right' then Result := manTopRight
  else if L = 'mid_left' then Result := manMidLeft
  else if L = 'center' then Result := manCenter
  else if L = 'mid_right' then Result := manMidRight
  else if L = 'bot_left' then Result := manBotLeft
  else if L = 'bot_center' then Result := manBotCenter
  else if L = 'bot_right' then Result := manBotRight
  else Result := manNone;
end;

function MetricKeyToYamlValue(const AMetricKey: string; AGpuIdx, ACoreIdx: Integer): string;
var
  GIdx, CIdx: string;
  DotPos: Integer;
  Prefix, SubKey: string;
begin
  if AGpuIdx < 0 then GIdx := '0' else GIdx := IntToStr(AGpuIdx);
  if ACoreIdx < 0 then CIdx := '0' else CIdx := IntToStr(ACoreIdx);

  DotPos := Pos('.', AMetricKey);
  if DotPos > 0 then
  begin
    Prefix := UpperCase(Copy(AMetricKey, 1, DotPos - 1));
    SubKey := UpperCase(Copy(AMetricKey, DotPos + 1, MaxInt));
    if Prefix = 'GPU' then
      Result := '[GPU, ' + GIdx + ', ' + SubKey + ']'
    else if Prefix = 'CPU' then
    begin
      if SubKey = 'CORE_LOAD' then
        Result := '[CPU, ' + CIdx + ', LOAD]'
      else if SubKey = 'CORE_FREQ' then
        Result := '[CPU, ' + CIdx + ', FREQ]'
      else
        Result := '[CPU, ' + SubKey + ']';
    end
    else if Prefix = 'RAM' then
      Result := '[RAM, ' + SubKey + ']'
    else
      Result := AMetricKey;
  end
  else
    Result := AMetricKey;
end;

var
  // Runtime-discovered catalog tail (mangohud-next-metric-discovery).
  // Appended after the built-in catalog; empty unless discovery ran.
  GDiscoveredCatalog: array of TMhChipCatalogItem = nil;

function GetBuiltInChipCatalogCount: Integer;
begin
  Result := Length(CHIP_CATALOG) + Length(EXTRA_WIDGETS);
end;

function GetBuiltInChipCatalogItem(AIndex: Integer): TMhChipCatalogItem;
begin
  if (AIndex >= 0) and (AIndex < Length(CHIP_CATALOG)) then
    Result := CHIP_CATALOG[AIndex]
  else if (AIndex >= Length(CHIP_CATALOG)) and (AIndex < Length(CHIP_CATALOG) + Length(EXTRA_WIDGETS)) then
    Result := EXTRA_WIDGETS[AIndex - Length(CHIP_CATALOG)]
  else
    Result := CHIP_CATALOG[0];
end;

procedure SetDiscoveredChipCatalogItems(const AItems: array of TMhChipCatalogItem);
var
  i: Integer;
begin
  SetLength(GDiscoveredCatalog, Length(AItems));
  for i := 0 to High(AItems) do
    GDiscoveredCatalog[i] := AItems[i];
end;

procedure ClearDiscoveredChipCatalogItems;
begin
  SetLength(GDiscoveredCatalog, 0);
end;

function GetChipCatalogCount: Integer;
begin
  Result := GetBuiltInChipCatalogCount + Length(GDiscoveredCatalog);
end;

function GetChipCatalogItem(AIndex: Integer): TMhChipCatalogItem;
var
  BuiltInCount: Integer;
begin
  BuiltInCount := GetBuiltInChipCatalogCount;
  if (AIndex >= BuiltInCount) and (AIndex < BuiltInCount + Length(GDiscoveredCatalog)) then
    Result := GDiscoveredCatalog[AIndex - BuiltInCount]
  else
    Result := GetBuiltInChipCatalogItem(AIndex);
end;

function FindChipCatalogItem(const AId: string; out AItem: TMhChipCatalogItem): Boolean;
var
  i: Integer;
  Target: string;
begin
  Result := False;
  Target := LowerCase(Trim(AId));
  for i := 0 to GetChipCatalogCount - 1 do
  begin
    AItem := GetChipCatalogItem(i);
    if LowerCase(AItem.Id) = Target then
      Exit(True);
  end;
end;

function MockSampleTextForChip(AChip: TMhChip): string;
var
  Key: string;
begin
  // Shared mock telemetry for canvas rendering and palette previews:
  // one mapping, so a chip samples the same in both places.
  case AChip.Kind of
    mckText:     Result := AChip.Text;
    mckIcon:     Result := '[' + AChip.Text + ']';
    mckGraph:
      if Trim(AChip.MetricKey) <> '' then
        Result := StringReplace(UpperCase(AChip.MetricKey), '_', ' ', [rfReplaceAll])
      else
        Result := 'FRAMETIMES';
    mckProgress: Result := AChip.Text;
    mckDivider:  Result := '';
    mckSpacer:   Result := '';
    mckExec:     if AChip.Text <> '' then Result := AChip.Text + ': ok' else Result := 'ok';
  else
    begin
      Key := UpperCase(AChip.MetricKey);
      if Key = 'FPS' then Result := '144 FPS'
      else if Key = 'FRAMETIME' then Result := '6.9 ms'
      else if Key = 'FRAMETIME_MIN' then Result := 'MIN 5.8 ms'
      else if Key = 'FRAMETIME_MAX' then Result := 'MAX 9.2 ms'
      else if Key = 'ENGINE_NAME' then Result := 'VULKAN'
      else if Key = 'VULKAN_DRIVER' then Result := 'RADV'
      else if Key = 'RESOLUTION' then Result := '1920x1080'
      else if Key = 'GPU.NAME' then Result := 'AMD Radeon RX 7800 XT'
      else if Key = 'GPU.LOAD' then Result := '68%'
      else if Key = 'GPU.TEMP' then Result := '64 °C'
      else if Key = 'GPU.JUNCTION_TEMP' then Result := '74 °C'
      else if Key = 'GPU.CORE_CLOCK' then Result := '2420 MHz'
      else if Key = 'GPU.POWER' then Result := '185 W'
      else if Key = 'GPU.POWER_LIMIT' then Result := '263 W'
      else if Key = 'GPU.VOLTAGE' then Result := '1050 mV'
      else if Key = 'GPU.FAN_SPEED' then Result := '1450 RPM'
      else if Key = 'GPU.VRAM_USED' then Result := '5.2 GiB'
      else if Key = 'GPU.VRAM_USED_TOTAL' then Result := '5.2 / 16.0 GiB'
      else if Key = 'GPU.VRAM_CLOCK' then Result := '2438 MHz'
      else if Key = 'CPU_NAME' then Result := 'AMD Ryzen 7 7800X3D 8-Core Processor'
      else if Key = 'CPU.LOAD' then Result := '34%'
      else if Key = 'CPU.MAX_LOAD' then Result := '52%'
      else if Key = 'CPU.FREQ' then Result := '4650 MHz'
      else if Key = 'CPU.TEMP' then Result := '58 °C'
      else if Key = 'CPU.POWER' then Result := '65 W'
      else if Key = 'RAM.USED' then Result := '12.4 GiB'
      else if Key = 'RAM.USED_TOTAL' then Result := '12.4 / 32.0 GiB'
      else if Key = 'RAM.SWAP_USED' then Result := '0.2 GiB'
      else if Key = 'RAM.TEMP' then Result := '42 °C'
      else if Key = 'REFRESH_FPS' then Result := '144 Hz'
      else if Key = 'APP_FPS' then Result := '144 FPS'
      else if Key = 'HUD_FPS' then Result := '144 FPS'
      else if Key = 'FRAME_COUNT' then Result := '1.2M'
      else if Key = 'HDR' then Result := 'HDR10'
      else if Key = 'ANTI_LAG' then Result := 'Anti-Lag 2'
      else if Key = 'ARCH' then Result := 'x86_64'
      else if Key = 'CLIENT_EXE' then Result := 'vkcube'
      else if Key = 'CPU.CORE_LOAD' then Result := '18 %'
      else if Key = 'CPU.UNCORE_POWER' then Result := '0 W'
      else if Key = 'CPU_GOVERNOR' then Result := 'performance'
      else if Key = 'DESKTOP_SESSION' then Result := 'Plasma'
      else if Key = 'GAMEMODE' then Result := 'ON'
      else if Key = 'GPU.GTT_USED' then Result := '0.4 GiB'
      else if Key = 'GPU.PROCESS_LOAD' then Result := '12 %'
      else if Key = 'GPU.PROCESS_VRAM_USED' then Result := '0.8 GiB'
      else if Key = 'GPU.VRAM_TEMP' then Result := '52 °C'
      else if Key = 'KERNEL' then Result := '6.12.4'
      else if Key = 'MEDIA_TITLE' then Result := 'Track Title'
      else if Key = 'OS_NAME' then Result := 'Arch Linux'
      else if Key = 'POWER_PROFILE' then Result := 'balanced'
      else if Key = 'VKBASALT' then Result := 'ON'
      else if Key = 'WINESYNC' then Result := 'futex2'
      else if Key = 'WINE_VERSION' then Result := 'Proton 9.0'
      else if Key = 'APP_FRAMETIME' then Result := '6.8 ms'
      else if Key = 'APP_FRAMETIME_MIN' then Result := 'MIN 5.6 ms'
      else if Key = 'APP_FRAMETIME_MAX' then Result := 'MAX 8.9 ms'
      else if Key = 'HUD_FRAMETIME' then Result := '0.4 ms'
      else if Key = 'HUD_FRAMETIME_MIN' then Result := 'MIN 0.2 ms'
      else if Key = 'HUD_FRAMETIME_MAX' then Result := 'MAX 0.8 ms'
      else if Key = 'REFRESH_FRAMETIME' then Result := '6.9 ms'
      else if Key = 'REFRESH_FRAMETIME_MIN' then Result := 'MIN 6.7 ms'
      else if Key = 'REFRESH_FRAMETIME_MAX' then Result := 'MAX 7.2 ms'
      else if Key = 'FOCUSED' then Result := 'Yes'
      else if Key = 'FOCUSED_SEATS' then Result := 'seat0'
      else if Key = 'GPU.VRAM_TOTAL' then Result := '16.0 GiB'
      else if Key = 'GPU.PROCESS_GTT_USED' then Result := '0.3 GiB'
      else if Key = 'CPU.CORE_FREQ' then Result := '4650 MHz'
      else if Key = 'RAM.TOTAL' then Result := '32.0 GiB'
      else if Key = 'MEDIA_ALBUM' then Result := 'Album Name'
      else if Key = 'MEDIA_ARTIST' then Result := 'Artist Name'
      else if (AChip.Kind = mckMetric) and (AChip.CustomUnit <> '') then
      begin
        // Discovered metrics carry their upstream unit: synthesize a
        // plausible sample instead of falling back to the bare title.
        if SameText(AChip.CustomUnit, 'MHz') then Result := '2400 MHz'
        else if SameText(AChip.CustomUnit, 'GiB') or SameText(AChip.CustomUnit, 'GB') then Result := '8.0 ' + AChip.CustomUnit
        else if SameText(AChip.CustomUnit, 'MiB') or SameText(AChip.CustomUnit, 'MB') then Result := '512 ' + AChip.CustomUnit
        else if SameText(AChip.CustomUnit, 'ms') then Result := '6.9 ms'
        else if AChip.CustomUnit = '%' then Result := '45%'
        else if SameText(AChip.CustomUnit, 'W') then Result := '125 W'
        else if (AChip.CustomUnit = '°C') or SameText(AChip.CustomUnit, 'C') then Result := '62 °C'
        else if SameText(AChip.CustomUnit, 'RPM') then Result := '1500 RPM'
        else if SameText(AChip.CustomUnit, 'mV') then Result := '1050 mV'
        else if SameText(AChip.CustomUnit, 'Hz') then Result := '144 Hz'
        else if SameText(AChip.CustomUnit, 'FPS') then Result := '120 FPS'
        else if AChip.Precision > 0 then
          Result := Format('%.*f %s', [AChip.Precision, 12.4, AChip.CustomUnit])
        else if AChip.Precision = 0 then
          Result := Format('42 %s', [AChip.CustomUnit])
        else
          Result := 'sample ' + AChip.CustomUnit;
      end
      else if AChip.Precision = 0 then Result := '42'
      else if AChip.Precision > 0 then Result := Format('%.*f', [AChip.Precision, 12.4])
      else Result := 'sample';

      if AChip.FormatStr <> '' then
      begin
        if Pos('GPU', AChip.FormatStr) > 0 then Result := 'GPU 68%'
        else if Pos('CPU', AChip.FormatStr) > 0 then Result := 'CPU 34%'
        else if Pos('VRAM', AChip.FormatStr) > 0 then Result := 'VRAM 5.2 GiB'
        else if Pos('RAM', AChip.FormatStr) > 0 then Result := 'RAM 12.4 GiB'
        else if (Pos('MIN', AChip.FormatStr) > 0) and (Pos('MIN', Result) = 0) then Result := 'MIN 5.8 ms'
        else if (Pos('MAX', AChip.FormatStr) > 0) and (Pos('MAX', Result) = 0) then Result := 'MAX 9.2 ms';
      end;
    end;
  end;
end;

function MockSampleTextForCatalogItem(const AItem: TMhChipCatalogItem): string;
var
  Chip: TMhChip;
begin
  Chip := CreateChipFromCatalog(AItem.Id);
  try
    Result := MockSampleTextForChip(Chip);
    // Kinds whose sample is their own text (progress bars) sample empty
    // from the catalog defaults: preview the bound metric instead.
    if (Result = '') and (AItem.MetricKey <> '') then
    begin
      Chip.Kind := mckMetric;
      Result := MockSampleTextForChip(Chip);
    end;
  finally
    Chip.Free;
  end;
end;

function CreateChipFromCatalog(const AId: string): TMhChip;
var
  Item: TMhChipCatalogItem;
begin
  Result := TMhChip.Create;
  if FindChipCatalogItem(AId, Item) then
  begin
    Result.Kind := Item.Kind;
    Result.MetricKey := Item.MetricKey;
    Result.Text := Item.DefaultText;
    Result.FormatStr := Item.DefaultFormat;
    Result.Color := Item.DefaultColor;
    Result.Role := Item.DefaultRole;
    Result.Precision := Item.DefaultPrecision;
    Result.UnitMode := Item.DefaultUnitMode;
    Result.CustomUnit := Item.DefaultCustomUnit;
    Result.ProgressMaxKey := Item.ProgressMaxKey;
  end;
end;

{ TMhChip }

constructor TMhChip.Create;
begin
  inherited Create;
  Kind := mckMetric;
  MetricKey := 'FPS';
  GpuIndex := -1;
  CoreIndex := 0;
  Text := '';
  FormatStr := '';
  Precision := -1;
  UnitMode := mumAuto;
  CustomUnit := '';
  Color := '';
  BgColor := '';
  FontSize := 0;
  Padding := -1;
  Align := maDefault;
  ColSpan := 1;
  Truncate := 0;
  ValueReserve := -1;
  SeparatorRight := msrNone;
  SeparatorChar := '|';
  SeparatorColor := '';
  SeparatorThickness := 1;
  BorderTop := False;
  BorderBottom := False;
  BorderLeft := False;
  BorderRight := False;
  BorderColor := '';
  BorderThickness := 1;
  ExecCommand := '';
  ProgressMaxKey := '';
  Role := '';
end;

function TMhChip.Clone: TMhChip;
begin
  Result := TMhChip.Create;
  Result.Kind := Kind;
  Result.MetricKey := MetricKey;
  Result.GpuIndex := GpuIndex;
  Result.CoreIndex := CoreIndex;
  Result.Text := Text;
  Result.FormatStr := FormatStr;
  Result.Precision := Precision;
  Result.UnitMode := UnitMode;
  Result.CustomUnit := CustomUnit;
  Result.Color := Color;
  Result.BgColor := BgColor;
  Result.FontSize := FontSize;
  Result.Padding := Padding;
  Result.Align := Align;
  Result.ColSpan := ColSpan;
  Result.Truncate := Truncate;
  Result.ValueReserve := ValueReserve;
  Result.SeparatorRight := SeparatorRight;
  Result.SeparatorChar := SeparatorChar;
  Result.SeparatorColor := SeparatorColor;
  Result.SeparatorThickness := SeparatorThickness;
  Result.BorderTop := BorderTop;
  Result.BorderBottom := BorderBottom;
  Result.BorderLeft := BorderLeft;
  Result.BorderRight := BorderRight;
  Result.BorderColor := BorderColor;
  Result.BorderThickness := BorderThickness;
  Result.ExecCommand := ExecCommand;
  Result.ProgressMaxKey := ProgressMaxKey;
  Result.Role := Role;
end;

function TMhChip.DisplayLabel: string;
var
  i: Integer;
  Item: TMhChipCatalogItem;
begin
  case Kind of
    mckText:     if Text <> '' then Result := Text else Result := 'Text';
    mckIcon:     Result := 'Icon:' + Text;
    mckGraph:    Result := 'Graph';
    mckProgress: Result := 'Bar:' + MetricKey;
    mckDivider:  Result := '────';
    mckSpacer:   Result := 'Spacer';
    mckExec:     if Text <> '' then Result := Text else Result := 'Exec';
  else
    begin
      for i := 0 to GetChipCatalogCount - 1 do
      begin
        Item := GetChipCatalogItem(i);
        if (Item.Kind = mckMetric) and SameText(Item.MetricKey, MetricKey) then
          Exit(Item.Title);
      end;
      Result := MetricKey;
    end;
  end;
end;

function TMhChip.BorderEdgesToJsonArray: TJSONArray;
begin
  Result := TJSONArray.Create;
  if BorderTop then Result.Add('top');
  if BorderBottom then Result.Add('bottom');
  if BorderLeft then Result.Add('left');
  if BorderRight then Result.Add('right');
end;

function TMhChip.ToJson: TJSONObject;
begin
  Result := TJSONObject.Create;
  Result.Add('kind', ChipKindToStr(Kind));
  if MetricKey <> '' then Result.Add('metric_key', MetricKey);
  if GpuIndex >= 0 then Result.Add('gpu_index', GpuIndex);
  if CoreIndex <> 0 then Result.Add('core_index', CoreIndex);
  if Text <> '' then Result.Add('text', Text);
  if FormatStr <> '' then Result.Add('format', FormatStr);
  if Precision >= 0 then Result.Add('precision', Precision);
  if UnitMode <> mumAuto then Result.Add('unit_mode', UnitModeToStr(UnitMode));
  if CustomUnit <> '' then Result.Add('custom_unit', CustomUnit);
  if Color <> '' then Result.Add('color', Color);
  if BgColor <> '' then Result.Add('bg_color', BgColor);
  if FontSize > 0 then Result.Add('font_size', FontSize);
  if Padding >= 0 then Result.Add('padding', Padding);
  if Align <> maDefault then Result.Add('align', AlignToStr(Align));
  if ColSpan > 1 then Result.Add('colspan', ColSpan);
  if Truncate > 0 then Result.Add('truncate', Truncate);
  if ValueReserve >= 0 then Result.Add('value_reserve', ValueReserve);
  if SeparatorRight <> msrNone then
  begin
    Result.Add('separator_right', SepRightToStr(SeparatorRight));
    if SeparatorChar <> '' then Result.Add('separator_char', SeparatorChar);
    if SeparatorColor <> '' then Result.Add('separator_color', SeparatorColor);
    if SeparatorThickness <> 1 then Result.Add('separator_thickness', SeparatorThickness);
  end;
  if BorderTop or BorderBottom or BorderLeft or BorderRight then
  begin
    Result.Add('border', BorderEdgesToJsonArray);
    if BorderColor <> '' then Result.Add('border_color', BorderColor);
    if BorderThickness <> 1 then Result.Add('border_thickness', BorderThickness);
  end;
  if ExecCommand <> '' then Result.Add('exec_cmd', ExecCommand);
  if ProgressMaxKey <> '' then Result.Add('progress_max_key', ProgressMaxKey);
  if Role <> '' then Result.Add('role', Role);
end;

procedure TMhChip.FromJson(AObj: TJSONObject);
var
  i: Integer;
begin
  if not Assigned(AObj) then Exit;
  Kind := StrToChipKind(AObj.Get('kind', 'metric'));
  MetricKey := AObj.Get('metric_key', '');
  GpuIndex := AObj.Get('gpu_index', -1);
  CoreIndex := AObj.Get('core_index', 0);
  Text := AObj.Get('text', '');
  FormatStr := AObj.Get('format', '');
  Precision := AObj.Get('precision', -1);
  UnitMode := StrToUnitMode(AObj.Get('unit_mode', 'auto'));
  CustomUnit := AObj.Get('custom_unit', '');
  Color := AObj.Get('color', '');
  BgColor := AObj.Get('bg_color', '');
  FontSize := AObj.Get('font_size', 0);
  Padding := AObj.Get('padding', -1);
  Align := StrToAlign(AObj.Get('align', 'default'));
  ColSpan := AObj.Get('colspan', 1);
  if ColSpan < 1 then ColSpan := 1;
  Truncate := AObj.Get('truncate', 0);
  ValueReserve := AObj.Get('value_reserve', -1);
  SeparatorRight := StrToSepRight(AObj.Get('separator_right', 'none'));
  SeparatorChar := AObj.Get('separator_char', '|');
  SeparatorColor := AObj.Get('separator_color', '');
  SeparatorThickness := AObj.Get('separator_thickness', 1);
  BorderTop := False;
  BorderBottom := False;
  BorderLeft := False;
  BorderRight := False;
  BorderColor := AObj.Get('border_color', '');
  BorderThickness := AObj.Get('border_thickness', 1);
  if BorderThickness < 1 then BorderThickness := 1;
  if AObj.Get('border', TJSONArray(nil)) <> nil then
  begin
    for i := 0 to AObj.Get('border', TJSONArray(nil)).Count - 1 do
    begin
      case LowerCase(AObj.Get('border', TJSONArray(nil)).Items[i].AsString) of
        'top': BorderTop := True;
        'bottom': BorderBottom := True;
        'left': BorderLeft := True;
        'right': BorderRight := True;
      end;
    end;
  end
  else if AObj.Get('border', '') <> '' then
  begin
    case LowerCase(AObj.Get('border', '')) of
      'top': BorderTop := True;
      'bottom': BorderBottom := True;
      'left': BorderLeft := True;
      'right': BorderRight := True;
    end;
  end;
  ExecCommand := AObj.Get('exec_cmd', '');
  ProgressMaxKey := AObj.Get('progress_max_key', '');
  Role := AObj.Get('role', '');
end;

{ TMhRow }

constructor TMhRow.Create;
begin
  inherited Create;
  FChips := TFPList.Create;
  BgColor := '';
  Padding := -1;
  ColGap := -1;
end;

destructor TMhRow.Destroy;
begin
  Clear;
  FChips.Free;
  inherited Destroy;
end;

procedure TMhRow.Clear;
var
  i: Integer;
begin
  for i := 0 to FChips.Count - 1 do
    TMhChip(FChips[i]).Free;
  FChips.Clear;
end;

function TMhRow.GetChip(AIndex: Integer): TMhChip;
begin
  Result := TMhChip(FChips[AIndex]);
end;

function TMhRow.GetChipCount: Integer;
begin
  Result := FChips.Count;
end;

function TMhRow.AddChip(AChip: TMhChip): Integer;
begin
  Result := FChips.Add(AChip);
end;

procedure TMhRow.InsertChip(AIndex: Integer; AChip: TMhChip);
begin
  if AIndex < 0 then AIndex := 0;
  if AIndex > FChips.Count then AIndex := FChips.Count;
  FChips.Insert(AIndex, AChip);
end;

procedure TMhRow.DeleteChip(AIndex: Integer);
begin
  if (AIndex < 0) or (AIndex >= FChips.Count) then Exit;
  TMhChip(FChips[AIndex]).Free;
  FChips.Delete(AIndex);
end;

procedure TMhRow.MoveChip(AFrom, ATo: Integer);
begin
  if (AFrom < 0) or (AFrom >= FChips.Count) then Exit;
  if (ATo < 0) or (ATo >= FChips.Count) then Exit;
  if AFrom = ATo then Exit;
  FChips.Move(AFrom, ATo);
end;

function TMhRow.Clone: TMhRow;
var
  i: Integer;
begin
  Result := TMhRow.Create;
  Result.BgColor := BgColor;
  Result.Padding := Padding;
  Result.ColGap := ColGap;
  for i := 0 to FChips.Count - 1 do
    Result.AddChip(Chips[i].Clone);
end;

function TMhRow.ToJson: TJSONObject;
var
  Arr: TJSONArray;
  i: Integer;
begin
  Result := TJSONObject.Create;
  if BgColor <> '' then Result.Add('bg_color', BgColor);
  if Padding >= 0 then Result.Add('padding', Padding);
  if ColGap >= 0 then Result.Add('col_gap', ColGap);
  Arr := TJSONArray.Create;
  for i := 0 to FChips.Count - 1 do
    Arr.Add(Chips[i].ToJson);
  Result.Add('chips', Arr);
end;

procedure TMhRow.FromJson(AObj: TJSONObject);
var
  Arr: TJSONArray;
  i: Integer;
  C: TMhChip;
begin
  Clear;
  if not Assigned(AObj) then Exit;
  BgColor := AObj.Get('bg_color', '');
  Padding := AObj.Get('padding', -1);
  ColGap := AObj.Get('col_gap', -1);
  Arr := AObj.Get('chips', TJSONArray(nil));
  if Assigned(Arr) then
    for i := 0 to Arr.Count - 1 do
      if Arr.Types[i] = jtObject then
      begin
        C := TMhChip.Create;
        C.FromJson(Arr.Objects[i]);
        AddChip(C);
      end;
end;

{ TMhSection }

constructor TMhSection.Create;
begin
  inherited Create;
  FRows := TFPList.Create;
  Title := '';
  BgColor := '';
  Padding := 8;
  ColGap := 10;
  RowGap := 4;
  TrimBackground := False;
  DebugCellBoxes := False;
  AccentEdge := maeNone;
  AccentColor := '22d3eeff';
  AccentColor2 := '4ade80ff';
  AccentThickness := 2;
  SeparatorAfter := False;
  SeparatorColor := '1e3246';
  SeparatorThickness := 1;
  Scale := 1.0;
end;

destructor TMhSection.Destroy;
begin
  Clear;
  FRows.Free;
  inherited Destroy;
end;

procedure TMhSection.Clear;
var
  i: Integer;
begin
  for i := 0 to FRows.Count - 1 do
    TMhRow(FRows[i]).Free;
  FRows.Clear;
end;

function TMhSection.GetRow(AIndex: Integer): TMhRow;
begin
  Result := TMhRow(FRows[AIndex]);
end;

function TMhSection.GetRowCount: Integer;
begin
  Result := FRows.Count;
end;

function TMhSection.AddRow(ARow: TMhRow): Integer;
begin
  Result := FRows.Add(ARow);
end;

procedure TMhSection.InsertRow(AIndex: Integer; ARow: TMhRow);
begin
  if AIndex < 0 then AIndex := 0;
  if AIndex > FRows.Count then AIndex := FRows.Count;
  FRows.Insert(AIndex, ARow);
end;

procedure TMhSection.DeleteRow(AIndex: Integer);
begin
  if (AIndex < 0) or (AIndex >= FRows.Count) then Exit;
  TMhRow(FRows[AIndex]).Free;
  FRows.Delete(AIndex);
end;

procedure TMhSection.MoveRow(AFrom, ATo: Integer);
begin
  if (AFrom < 0) or (AFrom >= FRows.Count) then Exit;
  if (ATo < 0) or (ATo >= FRows.Count) then Exit;
  if AFrom = ATo then Exit;
  FRows.Move(AFrom, ATo);
end;

function TMhSection.Clone: TMhSection;
var
  i: Integer;
begin
  Result := TMhSection.Create;
  Result.Title := Title;
  Result.BgColor := BgColor;
  Result.Padding := Padding;
  Result.ColGap := ColGap;
  Result.RowGap := RowGap;
  Result.TrimBackground := TrimBackground;
  Result.DebugCellBoxes := DebugCellBoxes;
  Result.AccentEdge := AccentEdge;
  Result.AccentColor := AccentColor;
  Result.AccentColor2 := AccentColor2;
  Result.AccentThickness := AccentThickness;
  Result.SeparatorAfter := SeparatorAfter;
  Result.SeparatorColor := SeparatorColor;
  Result.SeparatorThickness := SeparatorThickness;
  Result.Scale := Scale;
  for i := 0 to FRows.Count - 1 do
    Result.AddRow(Rows[i].Clone);
end;

function TMhSection.ToJson: TJSONObject;
var
  Arr: TJSONArray;
  i: Integer;
begin
  Result := TJSONObject.Create;
  if Title <> '' then Result.Add('title', Title);
  if BgColor <> '' then Result.Add('bg_color', BgColor);
  Result.Add('padding', Padding);
  Result.Add('col_gap', ColGap);
  Result.Add('row_gap', RowGap);
  if TrimBackground then Result.Add('trim_background', True);
  if DebugCellBoxes then Result.Add('debug_cell_boxes', True);
  if AccentEdge <> maeNone then
  begin
    Result.Add('accent_edge', AccentEdgeToStr(AccentEdge));
    Result.Add('accent_color', AccentColor);
    if AccentColor2 <> '' then Result.Add('accent_color_2', AccentColor2);
    Result.Add('accent_thickness', AccentThickness);
  end;
  if Abs(Scale - 1.0) > 0.001 then Result.Add('scale', Scale);
  if SeparatorAfter then
  begin
    Result.Add('separator_after', True);
    Result.Add('separator_color', SeparatorColor);
    Result.Add('separator_thickness', SeparatorThickness);
  end;
  Arr := TJSONArray.Create;
  for i := 0 to FRows.Count - 1 do
    Arr.Add(Rows[i].ToJson);
  Result.Add('rows', Arr);
end;

procedure TMhSection.FromJson(AObj: TJSONObject);
var
  Arr: TJSONArray;
  i: Integer;
  R: TMhRow;
begin
  Clear;
  if not Assigned(AObj) then Exit;
  Title := AObj.Get('title', '');
  BgColor := AObj.Get('bg_color', '');
  Padding := AObj.Get('padding', 8);
  ColGap := AObj.Get('col_gap', 10);
  RowGap := AObj.Get('row_gap', 4);
  TrimBackground := AObj.Get('trim_background', False);
  DebugCellBoxes := AObj.Get('debug_cell_boxes', False);
  AccentEdge := StrToAccentEdge(AObj.Get('accent_edge', 'none'));
  AccentColor := AObj.Get('accent_color', '22d3eeff');
  AccentColor2 := AObj.Get('accent_color_2', '4ade80ff');
  AccentThickness := AObj.Get('accent_thickness', 2);
  SeparatorAfter := AObj.Get('separator_after', False);
  SeparatorColor := AObj.Get('separator_color', '1e3246');
  SeparatorThickness := AObj.Get('separator_thickness', 1);
  Scale := AObj.Get('scale', 1.0);
  if Scale < 0.5 then Scale := 0.5;
  if Scale > 3.0 then Scale := 3.0;
  Arr := AObj.Get('rows', TJSONArray(nil));
  if Assigned(Arr) then
    for i := 0 to Arr.Count - 1 do
      if Arr.Types[i] = jtObject then
      begin
        R := TMhRow.Create;
        R.FromJson(Arr.Objects[i]);
        AddRow(R);
      end;
end;

{ TMhWindow }

constructor TMhWindow.Create;
begin
  inherited Create;
  FSections := TFPList.Create;
  Title := 'Window';
  PosX := 32;
  PosY := 32;
  Anchor := manNone;
  MarginX := 32;
  MarginY := 32;
  Background := False;
  SectionDirection := msdVertical;
  SectionGap := 8;
  WindowAccentEdge := maeNone;
  WindowAccentColor := '22d3eeff';
  WindowAccentThickness := 1;
  Scale := 1.0;
end;

destructor TMhWindow.Destroy;
begin
  Clear;
  FSections.Free;
  inherited Destroy;
end;

procedure TMhWindow.Clear;
var
  i: Integer;
begin
  for i := 0 to FSections.Count - 1 do
    TMhSection(FSections[i]).Free;
  FSections.Clear;
end;

function TMhWindow.GetSection(AIndex: Integer): TMhSection;
begin
  Result := TMhSection(FSections[AIndex]);
end;

function TMhWindow.GetSectionCount: Integer;
begin
  Result := FSections.Count;
end;

function TMhWindow.AddSection(ASec: TMhSection): Integer;
begin
  Result := FSections.Add(ASec);
end;

procedure TMhWindow.InsertSection(AIndex: Integer; ASec: TMhSection);
begin
  if AIndex < 0 then AIndex := 0;
  if AIndex > FSections.Count then AIndex := FSections.Count;
  FSections.Insert(AIndex, ASec);
end;

procedure TMhWindow.DeleteSection(AIndex: Integer);
begin
  if (AIndex < 0) or (AIndex >= FSections.Count) then Exit;
  TMhSection(FSections[AIndex]).Free;
  FSections.Delete(AIndex);
end;

procedure TMhWindow.MoveSection(AFrom, ATo: Integer);
begin
  if (AFrom < 0) or (AFrom >= FSections.Count) then Exit;
  if (ATo < 0) or (ATo >= FSections.Count) then Exit;
  if AFrom = ATo then Exit;
  FSections.Move(AFrom, ATo);
end;

function TMhWindow.Clone: TMhWindow;
var
  i: Integer;
begin
  Result := TMhWindow.Create;
  Result.Title := Title;
  Result.PosX := PosX;
  Result.PosY := PosY;
  Result.Anchor := Anchor;
  Result.MarginX := MarginX;
  Result.MarginY := MarginY;
  Result.Background := Background;
  Result.SectionDirection := SectionDirection;
  Result.SectionGap := SectionGap;
  Result.WindowAccentEdge := WindowAccentEdge;
  Result.WindowAccentColor := WindowAccentColor;
  Result.WindowAccentThickness := WindowAccentThickness;
  Result.Scale := Scale;
  for i := 0 to FSections.Count - 1 do
    Result.AddSection(Sections[i].Clone);
end;

function TMhWindow.ToJson: TJSONObject;
var
  Arr: TJSONArray;
  i: Integer;
begin
  Result := TJSONObject.Create;
  Result.Add('title', Title);
  Result.Add('pos_x', PosX);
  Result.Add('pos_y', PosY);
  if Anchor <> manNone then Result.Add('anchor', AnchorToStr(Anchor));
  Result.Add('margin_x', MarginX);
  Result.Add('margin_y', MarginY);
  Result.Add('background', Background);
  Result.Add('section_direction', SectionDirToStr(SectionDirection));
  Result.Add('section_gap', SectionGap);
  if Abs(Scale - 1.0) > 0.001 then Result.Add('scale', Scale);
  if WindowAccentEdge <> maeNone then
  begin
    Result.Add('window_accent_edge', AccentEdgeToStr(WindowAccentEdge));
    Result.Add('window_accent_color', WindowAccentColor);
    Result.Add('window_accent_thickness', WindowAccentThickness);
  end;
  Arr := TJSONArray.Create;
  for i := 0 to FSections.Count - 1 do
    Arr.Add(Sections[i].ToJson);
  Result.Add('sections', Arr);
end;

procedure TMhWindow.FromJson(AObj: TJSONObject);
var
  Arr: TJSONArray;
  i: Integer;
  S: TMhSection;
begin
  Clear;
  if not Assigned(AObj) then Exit;
  Title := AObj.Get('title', 'Window');
  PosX := AObj.Get('pos_x', 32);
  PosY := AObj.Get('pos_y', 32);
  Anchor := StrToAnchor(AObj.Get('anchor', 'none'));
  MarginX := AObj.Get('margin_x', 32);
  MarginY := AObj.Get('margin_y', 32);
  Background := AObj.Get('background', False);
  SectionDirection := StrToSectionDir(AObj.Get('section_direction', 'vertical'));
  SectionGap := AObj.Get('section_gap', 8);
  WindowAccentEdge := StrToAccentEdge(AObj.Get('window_accent_edge', 'none'));
  WindowAccentColor := AObj.Get('window_accent_color', '22d3eeff');
  WindowAccentThickness := AObj.Get('window_accent_thickness', 1);
  Scale := AObj.Get('scale', 1.0);
  if Scale < 0.5 then Scale := 0.5;
  if Scale > 3.0 then Scale := 3.0;
  Arr := AObj.Get('sections', TJSONArray(nil));
  if Assigned(Arr) then
    for i := 0 to Arr.Count - 1 do
      if Arr.Types[i] = jtObject then
      begin
        S := TMhSection.Create;
        S.FromJson(Arr.Objects[i]);
        AddSection(S);
      end;
end;

{ TMhDesignerDoc }

constructor TMhDesignerDoc.Create;
begin
  inherited Create;
  FWindows := TFPList.Create;
  Version := 1;
  CanvasWidth := 1920;
  CanvasHeight := 1080;
end;

destructor TMhDesignerDoc.Destroy;
begin
  Clear;
  FWindows.Free;
  inherited Destroy;
end;

procedure TMhDesignerDoc.Clear;
var
  i: Integer;
begin
  for i := 0 to FWindows.Count - 1 do
    TMhWindow(FWindows[i]).Free;
  FWindows.Clear;
end;

function TMhDesignerDoc.GetWindow(AIndex: Integer): TMhWindow;
begin
  Result := TMhWindow(FWindows[AIndex]);
end;

function TMhWindowCountGuard(L: TFPList): Integer; inline;
begin
  Result := L.Count;
end;

function TMhDesignerDoc.GetWindowCount: Integer;
begin
  Result := TMhWindowCountGuard(FWindows);
end;

function TMhDesignerDoc.AddWindow(AWin: TMhWindow): Integer;
begin
  Result := FWindows.Add(AWin);
end;

procedure TMhDesignerDoc.DeleteWindow(AIndex: Integer);
begin
  if (AIndex < 0) or (AIndex >= FWindows.Count) then Exit;
  TMhWindow(FWindows[AIndex]).Free;
  FWindows.Delete(AIndex);
end;

procedure TMhDesignerDoc.Assign(ASource: TMhDesignerDoc);
var
  i: Integer;
begin
  if not Assigned(ASource) then Exit;
  Clear;
  Version := ASource.Version;
  CanvasWidth := ASource.CanvasWidth;
  CanvasHeight := ASource.CanvasHeight;
  for i := 0 to ASource.WindowCount - 1 do
    AddWindow(ASource.Windows[i].Clone);
end;

function TMhDesignerDoc.ToJsonObject: TJSONObject;
var
  Arr: TJSONArray;
  i: Integer;
begin
  Result := TJSONObject.Create;
  Result.Add('version', Version);
  Result.Add('canvas_width', CanvasWidth);
  Result.Add('canvas_height', CanvasHeight);
  Arr := TJSONArray.Create;
  for i := 0 to FWindows.Count - 1 do
    Arr.Add(Windows[i].ToJson);
  Result.Add('windows', Arr);
end;

function TMhDesignerDoc.SaveToJson: string;
var
  Obj: TJSONObject;
begin
  Obj := ToJsonObject;
  try
    Result := Obj.FormatJSON([], 2);
  finally
    Obj.Free;
  end;
end;

function TMhDesignerDoc.LoadFromJson(const AStr: string): Boolean;
var
  Data: TJSONData;
  Obj: TJSONObject;
  Arr: TJSONArray;
  i: Integer;
  W: TMhWindow;
begin
  Result := False;
  if Trim(AStr) = '' then Exit;
  Data := nil;
  try
    try
      Data := GetJSON(AStr);
    except
      Exit(False);
    end;
    if not (Data is TJSONObject) then Exit(False);
    Obj := TJSONObject(Data);
    Clear;
    Version := Obj.Get('version', 1);
    CanvasWidth := Obj.Get('canvas_width', 1920);
    CanvasHeight := Obj.Get('canvas_height', 1080);
    if CanvasWidth < 320 then CanvasWidth := 1920;
    if CanvasHeight < 200 then CanvasHeight := 1080;
    Arr := Obj.Get('windows', TJSONArray(nil));
    if Assigned(Arr) then
      for i := 0 to Arr.Count - 1 do
        if Arr.Types[i] = jtObject then
        begin
          W := TMhWindow.Create;
          W.FromJson(Arr.Objects[i]);
          AddWindow(W);
        end;
    Result := True;
  finally
    Data.Free;
  end;
end;

function TMhDesignerDoc.SaveToFile(const AFilePath: string): Boolean;
var
  Dir, TmpFile: string;
  SL: TStringList;
begin
  Result := False;
  if Trim(AFilePath) = '' then Exit;
  Dir := ExtractFileDir(AFilePath);
  if (Dir <> '') and (not DirectoryExists(Dir)) then
    ForceDirectories(Dir);
  TmpFile := AFilePath + '.tmp';
  SL := TStringList.Create;
  try
    SL.Text := SaveToJson;
    SL.SaveToFile(TmpFile);
    if FileExists(AFilePath) then
      DeleteFile(AFilePath);
    Result := RenameFile(TmpFile, AFilePath);
    if not Result then
    begin
      SL.SaveToFile(AFilePath);
      Result := FileExists(AFilePath);
    end;
  finally
    SL.Free;
    if FileExists(TmpFile) then
      DeleteFile(TmpFile);
  end;
end;

function TMhDesignerDoc.LoadFromFile(const AFilePath: string): Boolean;
var
  SL: TStringList;
begin
  Result := False;
  if not FileExists(AFilePath) then Exit;
  SL := TStringList.Create;
  try
    try
      SL.LoadFromFile(AFilePath);
      Result := LoadFromJson(SL.Text);
    except
      Result := False;
    end;
  finally
    SL.Free;
  end;
end;

procedure TMhDesignerDoc.EnsureNonEmpty;
var
  W: TMhWindow;
  S: TMhSection;
  R: TMhRow;
begin
  if WindowCount = 0 then
  begin
    W := TMhWindow.Create;
    S := TMhSection.Create;
    R := TMhRow.Create;
    R.AddChip(CreateChipFromCatalog('fps'));
    S.AddRow(R);
    W.AddSection(S);
    AddWindow(W);
  end;
end;

procedure TMhDesignerDoc.ApplyColorPalette(const AGpuCol, ACpuCol, AVramCol, ARamCol, AEngCol, ATxtCol: string);
var
  wi, si, ri, ci: Integer;
  C: TMhChip;
  Col: string;
begin
  for wi := 0 to WindowCount - 1 do
    for si := 0 to Windows[wi].SectionCount - 1 do
      for ri := 0 to Windows[wi].Sections[si].RowCount - 1 do
        for ci := 0 to Windows[wi].Sections[si].Rows[ri].ChipCount - 1 do
        begin
          C := Windows[wi].Sections[si].Rows[ri].Chips[ci];
          if C.Role = 'gpu' then Col := AGpuCol
          else if C.Role = 'cpu' then Col := ACpuCol
          else if C.Role = 'vram' then Col := AVramCol
          else if C.Role = 'ram' then Col := ARamCol
          else if C.Role = 'engine' then Col := AEngCol
          else if C.Role = 'text' then Col := ATxtCol
          else Continue;
          C.Color := DesignerSanitizeHex(Col, C.Color);
        end;
end;

function TMhDesignerDoc.CompileHudYaml(AGlobalGpuIndex: Integer;
  const ADefaultTextColor: string; ABaseFontSize: Integer = 24): string;
var
  SL: TStringList;
  DefTxtCol: string;
  CurWinScale, CurSecScale: Double;
  CurSecBg: string;
  CurSecBgOnCell: Boolean;

  function ScaleGuard(AValue: Double): Double;
  begin
    if AValue > 0 then Result := AValue else Result := 1.0;
  end;

  function ScaledInt(AValue: Integer; AScale: Double): Integer;
  begin
    Result := Round(AValue * AScale);
  end;

  function MaxRowCols(ASec: TMhSection): Integer;
  var
    r, c, SumSpan: Integer;
    Row: TMhRow;
  begin
    Result := 1;
    for r := 0 to ASec.RowCount - 1 do
    begin
      Row := ASec.Rows[r];
      SumSpan := 0;
      for c := 0 to Row.ChipCount - 1 do
        SumSpan := SumSpan + Row.Chips[c].ColSpan;
      if SumSpan > Result then
        Result := SumSpan;
    end;
  end;

  function ChipToInlineYaml(AChip: TMhChip; const ARowBg: string; AMaxCols: Integer): string;
  var
    Parts: TStringList;
    EffectiveGpu, EffFont: Integer;
    ValExpr, EffColor, EffBg: string;
    ColStr: string;
    EdgeList: string;
    EdgeCount, ScaledBorderThickness: Integer;

    procedure AddPart(const P: string);
    begin
      Parts.Add(P);
    end;
  begin
    if AChip.Kind = mckSpacer then
      Exit('null');

    if AChip.Kind = mckDivider then
    begin
      EffColor := DesignerSanitizeHex(AChip.Color, '2a3242ff');
      Result := '{table: {rows: []}, background_color: "' + EffColor + '", padding: 1';
      if AMaxCols > 1 then
        Result := Result + ', colspan: ' + IntToStr(AMaxCols);
      Result := Result + '}';
      Exit;
    end;

    Parts := TStringList.Create;
    try
      EffectiveGpu := AChip.GpuIndex;
      if EffectiveGpu < 0 then EffectiveGpu := AGlobalGpuIndex;
      if EffectiveGpu < 0 then EffectiveGpu := 0;

      case AChip.Kind of
        mckText:
          AddPart('text: ' + DesignerYamlQuote(AChip.Text));
        mckIcon:
          AddPart('icon: ' + DesignerYamlQuote(AChip.Text));
        mckGraph:
          AddPart('graph: FRAMETIMES');
        mckProgress:
          begin
            AddPart('progress: ' + MetricKeyToYamlValue(AChip.MetricKey, EffectiveGpu, AChip.CoreIndex));
            if Trim(AChip.ProgressMaxKey) <> '' then
              AddPart('max: ' + MetricKeyToYamlValue(AChip.ProgressMaxKey, EffectiveGpu, AChip.CoreIndex));
            AddPart('text: ' + DesignerYamlQuote(AChip.Text));
          end;
        mckExec:
          AddPart('exec: ' + DesignerYamlQuote(AChip.ExecCommand));
        mckMetric:
          begin
            if (UpperCase(AChip.MetricKey) = 'GPU.VRAM_USED_TOTAL') then
            begin
              if Trim(AChip.FormatStr) <> '' then
                AddPart('format: ' + DesignerYamlQuote(AChip.FormatStr))
              else
                AddPart('format: "%.1f / %.1f"');
              AddPart('values: [' + MetricKeyToYamlValue('GPU.VRAM_USED', EffectiveGpu, 0) + ', ' +
                MetricKeyToYamlValue('GPU.VRAM_TOTAL', EffectiveGpu, 0) + ']');
            end
            else if (UpperCase(AChip.MetricKey) = 'RAM.USED_TOTAL') then
            begin
              if Trim(AChip.FormatStr) <> '' then
                AddPart('format: ' + DesignerYamlQuote(AChip.FormatStr))
              else
                AddPart('format: "%.1f / %.1f"');
              AddPart('values: [' + MetricKeyToYamlValue('RAM.USED', EffectiveGpu, 0) + ', ' +
                MetricKeyToYamlValue('RAM.TOTAL', EffectiveGpu, 0) + ']');
            end
            else if Trim(AChip.FormatStr) <> '' then
            begin
              ValExpr := MetricKeyToYamlValue(AChip.MetricKey, EffectiveGpu, AChip.CoreIndex);
              AddPart('format: ' + DesignerYamlQuote(AChip.FormatStr));
              AddPart('values: [' + ValExpr + ']');
            end
            else
              AddPart('value: ' + MetricKeyToYamlValue(AChip.MetricKey, EffectiveGpu, AChip.CoreIndex));
          end;
      end;

      if AChip.Precision >= 0 then
        AddPart('precision: ' + IntToStr(AChip.Precision));

      case AChip.UnitMode of
        mumNone:   AddPart('unit: false');
        mumCustom: if Trim(AChip.CustomUnit) <> '' then AddPart('unit: ' + DesignerYamlQuote(AChip.CustomUnit));
      end;

      if AChip.Color <> '' then
      begin
        ColStr := DesignerSanitizeHex(AChip.Color, '');
        if ColStr <> '' then
          AddPart('color: "' + ColStr + '"');
      end
      else if (AChip.Kind in [mckMetric, mckExec]) and (DefTxtCol <> 'ffffff') then
        AddPart('color: "' + DefTxtCol + '"');

      EffBg := Trim(AChip.BgColor);
      if EffBg = '' then EffBg := Trim(ARowBg);
      // Section background reaches the runtime per-cell: when the section
      // itself is wrapped in a cell (accented or multi-section), emit it on
      // that outer cell so col_gap/row_gap are painted uniformly without
      // dark vertical dividers between chips.
      if (EffBg = '') and (not CurSecBgOnCell) then EffBg := Trim(CurSecBg);
      if EffBg <> '' then
      begin
        ColStr := DesignerSanitizeHex(EffBg, '');
        if ColStr <> '' then
          AddPart('background_color: "' + ColStr + '"');
      end;

      if (AChip.FontSize > 0) or (Abs(CurWinScale * CurSecScale - 1.0) > 0.001) then
      begin
        EffFont := AChip.FontSize;
        if EffFont <= 0 then EffFont := ABaseFontSize;
        AddPart('font_size: ' + IntToStr(Max(1, Round(EffFont * CurWinScale * CurSecScale))));
      end;
      if AChip.Padding >= 0 then
        AddPart('padding: ' + IntToStr(ScaledInt(AChip.Padding, CurWinScale * CurSecScale)));
      if AChip.ColSpan > 1 then
        AddPart('colspan: ' + IntToStr(AChip.ColSpan));
      if AChip.Align <> maDefault then
        AddPart('align: ' + AlignToStr(AChip.Align));
      if AChip.Truncate > 0 then
        AddPart('truncate: ' + IntToStr(AChip.Truncate));
      if AChip.ValueReserve >= 0 then
        AddPart('value_reserve: ' + IntToStr(AChip.ValueReserve));

      if AChip.SeparatorRight = msrChar then
      begin
        AddPart('separator: ' + DesignerYamlQuote(AChip.SeparatorChar));
        if AChip.SeparatorColor <> '' then
          AddPart('separator_color: "' + DesignerSanitizeHex(AChip.SeparatorColor, 'ffffff') + '"');
      end
      else if AChip.SeparatorRight = msrLine then
      begin
        AddPart('separator: true');
        if AChip.SeparatorColor <> '' then
          AddPart('separator_color: "' + DesignerSanitizeHex(AChip.SeparatorColor, '334155') + '"');
        if AChip.SeparatorThickness > 0 then
          AddPart('separator_thickness: ' + IntToStr(AChip.SeparatorThickness));
      end;

      if AChip.BorderTop or AChip.BorderBottom or AChip.BorderLeft or AChip.BorderRight then
      begin
        EdgeList := '';
        EdgeCount := 0;
        if AChip.BorderTop then begin EdgeList := EdgeList + 'top'; Inc(EdgeCount); end;
        if AChip.BorderBottom then
        begin
          if EdgeList <> '' then EdgeList := EdgeList + ', ';
          EdgeList := EdgeList + 'bottom'; Inc(EdgeCount);
        end;
        if AChip.BorderLeft then
        begin
          if EdgeList <> '' then EdgeList := EdgeList + ', ';
          EdgeList := EdgeList + 'left'; Inc(EdgeCount);
        end;
        if AChip.BorderRight then
        begin
          if EdgeList <> '' then EdgeList := EdgeList + ', ';
          EdgeList := EdgeList + 'right'; Inc(EdgeCount);
        end;
        if EdgeCount = 1 then
          AddPart('border: ' + EdgeList)
        else
          AddPart('border: [' + EdgeList + ']');
        if AChip.BorderColor <> '' then
        begin
          ColStr := DesignerSanitizeHex(AChip.BorderColor, '');
          if ColStr <> '' then
            AddPart('border_color: "' + ColStr + '"');
        end;
        ScaledBorderThickness := ScaledInt(AChip.BorderThickness, CurWinScale * CurSecScale);
        if ScaledBorderThickness <> 1 then
          AddPart('border_thickness: ' + IntToStr(ScaledBorderThickness));
      end;

      Parts.Delimiter := ',';
      Result := '{' + StringReplace(Parts.CommaText, '"', '', []) + '}';
      // Build comma+space joined manually to preserve quotes inside parts
      Result := '{';
      for EffectiveGpu := 0 to Parts.Count - 1 do
      begin
        if EffectiveGpu > 0 then Result := Result + ', ';
        Result := Result + Parts[EffectiveGpu];
      end;
      Result := Result + '}';
    finally
      Parts.Free;
    end;
  end;

  procedure EmitAccentCell(const AIndent, AColor: string; AThickness, AColSpan: Integer);
  var
    Line: string;
  begin
    Line := AIndent + '{table: {rows: []}, background_color: "' +
      DesignerSanitizeHex(AColor, '22d3eeff') + '", padding: ' + IntToStr(AThickness);
    if AColSpan > 1 then
      Line := Line + ', colspan: ' + IntToStr(AColSpan);
    Line := Line + '}';
    SL.Add(Line);
  end;

  procedure EmitAccentCellItem(const AIndent, AColor: string; AThickness: Integer);
  begin
    SL.Add(AIndent + '- table:');
    SL.Add(AIndent + '    rows: []');
    SL.Add(AIndent + '  background_color: "' + DesignerSanitizeHex(AColor, '22d3eeff') + '"');
    SL.Add(AIndent + '  padding: ' + IntToStr(AThickness));
  end;

  procedure EmitSectionTable(ASec: TMhSection; const AIndent: string; AAsCellItem: Boolean;
    AForceNoAccent: Boolean = False);
  var
    r, c, MaxCols: Integer;
    Row: TMhRow;
    RowLine: string;
    BodyIndent, TableIndent: string;
    HasHorizontalAccent: Boolean;
    Accent: TMhAccentEdge;
  begin
    CurSecScale := ScaleGuard(ASec.Scale);
    CurSecBg := ASec.BgColor;
    MaxCols := MaxRowCols(ASec);
    Accent := ASec.AccentEdge;
    if AForceNoAccent then
      Accent := maeNone;
    HasHorizontalAccent := Accent in [maeLeft, maeRight, maeLeftRight];
    CurSecBgOnCell := AAsCellItem or (Accent = maeTop) or HasHorizontalAccent;
    // Content indent inside the emitted `table:` map. For a cell item the
    // `table` key sits 2 columns right of the dash, so its map must indent
    // 4 from AIndent; indenting by only 2 leaves `table:` null and flattens
    // every section property into the cell map, which mangohud-next rejects.
    if AAsCellItem then
      TableIndent := AIndent + '    '
    else
      TableIndent := AIndent + '  ';

    if Accent = maeTop then
    begin
      if AAsCellItem then
        SL.Add(AIndent + '- table:')
      else
        SL.Add(AIndent + 'table:');
      BodyIndent := TableIndent;
      SL.Add(BodyIndent + 'padding: 0');
      SL.Add(BodyIndent + 'col_gap: 0');
      SL.Add(BodyIndent + 'row_gap: 0');
      SL.Add(BodyIndent + 'rows:');
      SL.Add(BodyIndent + '- - table:');
      SL.Add(BodyIndent + '      rows: []');
      SL.Add(BodyIndent + '    background_color: "' + DesignerSanitizeHex(ASec.AccentColor, '22d3eeff') + '"');
      SL.Add(BodyIndent + '    padding: ' + IntToStr(ScaledInt(ASec.AccentThickness, CurWinScale * CurSecScale)));
      SL.Add(BodyIndent + '- - table:');
      BodyIndent := BodyIndent + '      ';
    end
    else if HasHorizontalAccent then
    begin
      if AAsCellItem then
        SL.Add(AIndent + '- table:')
      else
        SL.Add(AIndent + 'table:');
      BodyIndent := TableIndent;
      SL.Add(BodyIndent + 'padding: 0');
      SL.Add(BodyIndent + 'col_gap: 0');
      SL.Add(BodyIndent + 'row_gap: 0');
      SL.Add(BodyIndent + 'rows:');
      if Accent in [maeLeft, maeLeftRight] then
      begin
        SL.Add(BodyIndent + '- - table:');
        SL.Add(BodyIndent + '      rows: []');
        SL.Add(BodyIndent + '    background_color: "' + DesignerSanitizeHex(ASec.AccentColor, '22d3eeff') + '"');
        SL.Add(BodyIndent + '    padding: ' + IntToStr(ScaledInt(ASec.AccentThickness, CurWinScale * CurSecScale)));
        SL.Add(BodyIndent + '  - table:');
      end
      else
        SL.Add(BodyIndent + '- - table:');
      BodyIndent := BodyIndent + '      ';
    end
    else
    begin
      if AAsCellItem then
        SL.Add(AIndent + '- table:')
      else
        SL.Add(AIndent + 'table:');
      BodyIndent := TableIndent;
    end;

    SL.Add(BodyIndent + 'padding: ' + IntToStr(ScaledInt(ASec.Padding, CurWinScale * CurSecScale)));
    SL.Add(BodyIndent + 'col_gap: ' + IntToStr(ScaledInt(ASec.ColGap, CurWinScale * CurSecScale)));
    SL.Add(BodyIndent + 'row_gap: ' + IntToStr(ScaledInt(ASec.RowGap, CurWinScale * CurSecScale)));
    if ASec.TrimBackground then
      SL.Add(BodyIndent + 'trim_background: true');
    if ASec.DebugCellBoxes then
      SL.Add(BodyIndent + 'debug_cell_boxes: true');
    SL.Add(BodyIndent + 'rows:');

    if ASec.RowCount = 0 then
      SL.Add(BodyIndent + '- [ {text: "Empty"} ]')
    else
    begin
      for r := 0 to ASec.RowCount - 1 do
      begin
        Row := ASec.Rows[r];
        if Row.ChipCount = 0 then Continue;
        RowLine := BodyIndent + '- [ ';
        for c := 0 to Row.ChipCount - 1 do
        begin
          if c > 0 then RowLine := RowLine + ', ';
          RowLine := RowLine + ChipToInlineYaml(Row.Chips[c], Row.BgColor, MaxCols);
        end;
        RowLine := RowLine + ' ]';
        SL.Add(RowLine);
      end;
    end;

    if (Accent <> maeTop) and (not HasHorizontalAccent) then
    begin
      if ASec.BgColor <> '' then
        SL.Add(AIndent + '  background_color: "' + DesignerSanitizeHex(ASec.BgColor, '14171ae8') + '"');
      if ASec.SeparatorAfter then
      begin
        SL.Add(AIndent + '  separator: true');
        SL.Add(AIndent + '  separator_color: "' + DesignerSanitizeHex(ASec.SeparatorColor, '1e3246') + '"');
        SL.Add(AIndent + '  separator_thickness: ' + IntToStr(ScaledInt(ASec.SeparatorThickness, CurWinScale * CurSecScale)));
      end;
    end
    else
    begin
      if ASec.BgColor <> '' then
        SL.Add(TableIndent + '    background_color: "' + DesignerSanitizeHex(ASec.BgColor, '14171ae8') + '"');
      if Accent in [maeRight, maeLeftRight] then
      begin
        SL.Add(AIndent + '    - table:');
        SL.Add(AIndent + '        rows: []');
        if Accent = maeLeftRight then
          SL.Add(AIndent + '      background_color: "' + DesignerSanitizeHex(ASec.AccentColor2, ASec.AccentColor) + '"')
        else
          SL.Add(AIndent + '      background_color: "' + DesignerSanitizeHex(ASec.AccentColor, '22d3eeff') + '"');
        SL.Add(AIndent + '      padding: ' + IntToStr(ScaledInt(ASec.AccentThickness, CurWinScale * CurSecScale)));
      end;
    end;
  end;

  procedure EmitWindow(AWin: TMhWindow);
  var
    si: Integer;
    Sec: TMhSection;
    InnerIndent: string;
  begin
    CurWinScale := ScaleGuard(AWin.Scale);
    SL.Add('    - position: [' + IntToStr(AWin.PosX) + ', ' + IntToStr(AWin.PosY) + ']');
    SL.Add('      background: ' + LowerCase(BoolToStr(AWin.Background, True)));
    if AWin.SectionCount = 0 then
    begin
      SL.Add('      table:');
      SL.Add('        rows:');
      SL.Add('        - [ {text: "MangoHud Next"} ]');
      Exit;
    end;

    if (AWin.SectionCount = 1) and (AWin.WindowAccentEdge = maeNone) then
    begin
      EmitSectionTable(AWin.Sections[0], '      ', False);
      Exit;
    end;

    SL.Add('      table:');
    SL.Add('        padding: 0');
    if AWin.SectionDirection = msdHorizontal then
    begin
      SL.Add('        col_gap: ' + IntToStr(ScaledInt(AWin.SectionGap, CurWinScale)));
      SL.Add('        row_gap: 0');
    end
    else
    begin
      SL.Add('        col_gap: 0');
      SL.Add('        row_gap: ' + IntToStr(ScaledInt(AWin.SectionGap, CurWinScale)));
    end;
    SL.Add('        rows:');

    if AWin.WindowAccentEdge = maeTop then
    begin
      SL.Add('        - - table:');
      SL.Add('              rows: []');
      SL.Add('            background_color: "' + DesignerSanitizeHex(AWin.WindowAccentColor, '22d3eeff') + '"');
      SL.Add('            padding: ' + IntToStr(ScaledInt(AWin.WindowAccentThickness, CurWinScale)));
      if (AWin.SectionDirection = msdHorizontal) and (AWin.SectionCount > 1) then
        SL.Add('            colspan: ' + IntToStr(AWin.SectionCount));
    end;

    if AWin.SectionDirection = msdHorizontal then
    begin
      SL.Add('        -');
      InnerIndent := '          ';
      for si := 0 to AWin.SectionCount - 1 do
      begin
        Sec := AWin.Sections[si];
        if Sec.AccentEdge in [maeLeft, maeLeftRight] then
          EmitAccentCellItem(InnerIndent, Sec.AccentColor, ScaledInt(Sec.AccentThickness, CurWinScale * ScaleGuard(Sec.Scale)));
        EmitSectionTable(Sec, InnerIndent, True,
          Sec.AccentEdge in [maeLeft, maeRight, maeLeftRight]);
        if Sec.AccentEdge in [maeRight, maeLeftRight] then
        begin
          if Sec.AccentEdge = maeLeftRight then
            EmitAccentCellItem(InnerIndent, Sec.AccentColor2, ScaledInt(Sec.AccentThickness, CurWinScale * ScaleGuard(Sec.Scale)))
          else
            EmitAccentCellItem(InnerIndent, Sec.AccentColor, ScaledInt(Sec.AccentThickness, CurWinScale * ScaleGuard(Sec.Scale)));
        end;
      end;
    end
    else
    begin
      for si := 0 to AWin.SectionCount - 1 do
      begin
        Sec := AWin.Sections[si];
        SL.Add('        -');
        if Sec.AccentEdge in [maeLeft, maeLeftRight] then
          EmitAccentCellItem('          ', Sec.AccentColor, ScaledInt(Sec.AccentThickness, CurWinScale * ScaleGuard(Sec.Scale)));
        EmitSectionTable(Sec, '          ', True,
          Sec.AccentEdge in [maeLeft, maeRight, maeLeftRight]);
        if Sec.AccentEdge in [maeRight, maeLeftRight] then
        begin
          if Sec.AccentEdge = maeLeftRight then
            EmitAccentCellItem('          ', Sec.AccentColor2, ScaledInt(Sec.AccentThickness, CurWinScale * ScaleGuard(Sec.Scale)))
          else
            EmitAccentCellItem('          ', Sec.AccentColor, ScaledInt(Sec.AccentThickness, CurWinScale * ScaleGuard(Sec.Scale)));
        end;
      end;
    end;
  end;

var
  wi: Integer;
begin
  DefTxtCol := DesignerSanitizeHex(ADefaultTextColor, 'ffffff');
  SL := TStringList.Create;
  try
    SL.Add('hud:');
    SL.Add('  windows:');
    if WindowCount = 0 then
    begin
      SL.Add('    - position: [10, 10]');
      SL.Add('      background: true');
      SL.Add('      table:');
      SL.Add('        rows:');
      SL.Add('        - [ {text: "MangoHud Next"} ]');
    end
    else
      for wi := 0 to WindowCount - 1 do
        EmitWindow(Windows[wi]);
    Result := SL.Text;
  finally
    SL.Free;
  end;
end;

{ TMhUndoStack }

constructor TMhUndoStack.Create(AMaxDepth: Integer);
begin
  inherited Create;
  FStates := TStringList.Create;
  FIndex := -1;
  if AMaxDepth < 5 then AMaxDepth := 5;
  FMaxDepth := AMaxDepth;
end;

destructor TMhUndoStack.Destroy;
begin
  FStates.Free;
  inherited Destroy;
end;

procedure TMhUndoStack.Clear;
begin
  FStates.Clear;
  FIndex := -1;
end;

procedure TMhUndoStack.Reset(ADoc: TMhDesignerDoc);
begin
  Clear;
  if Assigned(ADoc) then
  begin
    FStates.Add(ADoc.SaveToJson);
    FIndex := 0;
  end;
end;

procedure TMhUndoStack.Push(ADoc: TMhDesignerDoc);
var
  Snap: string;
begin
  if not Assigned(ADoc) then Exit;
  Snap := ADoc.SaveToJson;
  if (FIndex >= 0) and (FIndex < FStates.Count) and (FStates[FIndex] = Snap) then
    Exit;
  while FStates.Count - 1 > FIndex do
    FStates.Delete(FStates.Count - 1);
  FStates.Add(Snap);
  while FStates.Count > FMaxDepth do
    FStates.Delete(0);
  FIndex := FStates.Count - 1;
end;

function TMhUndoStack.CanUndo: Boolean;
begin
  Result := FIndex > 0;
end;

function TMhUndoStack.CanRedo: Boolean;
begin
  Result := (FIndex >= 0) and (FIndex < FStates.Count - 1);
end;

function TMhUndoStack.Undo(ADoc: TMhDesignerDoc): Boolean;
begin
  Result := False;
  if (not Assigned(ADoc)) or (not CanUndo) then Exit;
  Dec(FIndex);
  Result := ADoc.LoadFromJson(FStates[FIndex]);
end;

function TMhUndoStack.Redo(ADoc: TMhDesignerDoc): Boolean;
begin
  Result := False;
  if (not Assigned(ADoc)) or (not CanRedo) then Exit;
  Inc(FIndex);
  Result := ADoc.LoadFromJson(FStates[FIndex]);
end;

{ Built-in Preset Builders }

function MakeLabelChip(const AText, AColor, ARole: string; AUseIcon: Boolean;
  const AIconName: string): TMhChip;
begin
  Result := TMhChip.Create;
  if AUseIcon and (AIconName <> '') then
  begin
    Result.Kind := mckIcon;
    Result.Text := AIconName;
  end
  else
  begin
    Result.Kind := mckText;
    Result.Text := AText;
  end;
  Result.Color := AColor;
  Result.Role := ARole;
end;

function MakeMetricChip(const AMetricKey, AColor, ARole: string;
  AGpuIdx: Integer = -1; APrecision: Integer = -1): TMhChip;
begin
  Result := TMhChip.Create;
  Result.Kind := mckMetric;
  Result.MetricKey := AMetricKey;
  Result.GpuIndex := AGpuIdx;
  Result.Color := AColor;
  Result.Role := ARole;
  Result.Precision := APrecision;
end;

procedure BuildPresetDoc(ADoc: TMhDesignerDoc; APreset: TMhPresetKind;
  const AGpuCol, ACpuCol, AVramCol, ARamCol, AEngCol, ATxtCol: string;
  AGpuIndex: Integer; const AGpuLabel, ACpuLabel: string;
  AUseIcons: Boolean; APosX, APosY: Integer);
var
  W, W2: TMhWindow;
  S: TMhSection;
  R: TMhRow;
  GL, CL: string;

  procedure AddPairRow(ASec: TMhSection; const ALbl, ACol, AIcon: string;
    const AK1: string; const AK2: string = '');
  var
    Row: TMhRow;
  begin
    Row := TMhRow.Create;
    Row.AddChip(MakeLabelChip(ALbl, ACol, '', AUseIcons, AIcon));
    Row.AddChip(MakeMetricChip(AK1, ATxtCol, 'text', AGpuIndex));
    if AK2 <> '' then
      Row.AddChip(MakeMetricChip(AK2, ATxtCol, 'text', AGpuIndex));
    ASec.AddRow(Row);
  end;

  procedure AddContRow(ASec: TMhSection; const AK1: string; const AK2: string = '');
  var
    Row: TMhRow;
    Sp: TMhChip;
  begin
    Row := TMhRow.Create;
    Sp := TMhChip.Create;
    Sp.Kind := mckSpacer;
    Row.AddChip(Sp);
    Row.AddChip(MakeMetricChip(AK1, ATxtCol, 'text', AGpuIndex));
    if AK2 <> '' then
      Row.AddChip(MakeMetricChip(AK2, ATxtCol, 'text', AGpuIndex));
    ASec.AddRow(Row);
  end;

  procedure AddGraphRow(ASec: TMhSection; AColSpan: Integer = 3);
  var
    Row: TMhRow;
    G: TMhChip;
  begin
    Row := TMhRow.Create;
    G := TMhChip.Create;
    G.Kind := mckGraph;
    G.MetricKey := 'FRAMETIMES';
    G.ColSpan := AColSpan;
    Row.AddChip(G);
    ASec.AddRow(Row);
  end;

begin
  if not Assigned(ADoc) then Exit;
  ADoc.Clear;
  GL := Trim(AGpuLabel); if GL = '' then GL := 'GPU';
  CL := Trim(ACpuLabel); if CL = '' then CL := 'CPU';

  W := TMhWindow.Create;
  W.PosX := APosX;
  W.PosY := APosY;
  W.Background := True;

  case APreset of
    mpkFpsOnly:
      begin
        W.Title := 'FPS Only';
        S := TMhSection.Create;
        S.Title := 'FPS';
        S.Padding := 4;
        S.ColGap := 8;
        S.RowGap := -2;
        S.TrimBackground := True;
        R := TMhRow.Create;
        R.AddChip(MakeMetricChip('ENGINE_NAME', AEngCol, 'engine'));
        R.AddChip(MakeMetricChip('FPS', ATxtCol, 'text'));
        R.AddChip(MakeMetricChip('FRAMETIME', ATxtCol, 'text'));
        S.AddRow(R);
        W.AddSection(S);
        ADoc.AddWindow(W);
      end;

    mpkMinimalHorizontal:
      begin
        W.Title := 'Minimal Horizontal';
        S := TMhSection.Create;
        S.Title := 'Ribbon';
        S.Padding := 4;
        S.ColGap := 12;
        S.RowGap := -2;
        S.TrimBackground := True;
        R := TMhRow.Create;
        R.AddChip(MakeLabelChip(GL, AGpuCol, 'gpu', AUseIcons, 'tachometer'));
        R.AddChip(MakeMetricChip('GPU.LOAD', ATxtCol, 'text', AGpuIndex));
        R.AddChip(MakeMetricChip('GPU.TEMP', ATxtCol, 'text', AGpuIndex));
        R.Chips[R.ChipCount - 1].SeparatorRight := msrChar;
        R.Chips[R.ChipCount - 1].SeparatorChar := '|';
        R.AddChip(MakeLabelChip(CL, ACpuCol, 'cpu', AUseIcons, 'cogs'));
        R.AddChip(MakeMetricChip('CPU.LOAD', ATxtCol, 'text'));
        R.AddChip(MakeMetricChip('CPU.TEMP', ATxtCol, 'text'));
        R.Chips[R.ChipCount - 1].SeparatorRight := msrChar;
        R.Chips[R.ChipCount - 1].SeparatorChar := '|';
        R.AddChip(MakeMetricChip('ENGINE_NAME', AEngCol, 'engine'));
        R.AddChip(MakeMetricChip('FPS', ATxtCol, 'text'));
        R.AddChip(MakeMetricChip('FRAMETIME', ATxtCol, 'text'));
        S.AddRow(R);
        W.AddSection(S);
        ADoc.AddWindow(W);
      end;

    mpkMultiWindow:
      begin
        W.Title := 'Performance';
        S := TMhSection.Create;
        S.Title := 'FPS & Graph';
        S.Padding := 6;
        S.ColGap := 8;
        S.RowGap := 2;
        R := TMhRow.Create;
        R.AddChip(MakeMetricChip('ENGINE_NAME', AEngCol, 'engine'));
        R.AddChip(MakeMetricChip('FPS', ATxtCol, 'text'));
        R.AddChip(MakeMetricChip('FRAMETIME', ATxtCol, 'text'));
        S.AddRow(R);
        R := TMhRow.Create;
        R.AddChip(MakeLabelChip('FT', AEngCol, 'engine', False, ''));
        R.AddChip(MakeMetricChip('FRAMETIME_MIN', ATxtCol, 'text', -1, 2));
        R.AddChip(MakeMetricChip('FRAMETIME_MAX', ATxtCol, 'text', -1, 2));
        S.AddRow(R);
        AddGraphRow(S, 3);
        W.AddSection(S);
        ADoc.AddWindow(W);

        W2 := TMhWindow.Create;
        W2.Title := 'Hardware';
        W2.PosX := APosX;
        W2.PosY := APosY + 150;
        W2.Background := True;
        S := TMhSection.Create;
        S.Title := 'GPU & CPU';
        S.Padding := 6;
        S.ColGap := 8;
        S.RowGap := 2;
        AddPairRow(S, GL, AGpuCol, 'tachometer', 'GPU.NAME', 'GPU.LOAD');
        AddContRow(S, 'GPU.TEMP', 'GPU.CORE_CLOCK');
        AddPairRow(S, 'VRAM', AVramCol, 'microchip', 'GPU.VRAM_USED_TOTAL', 'GPU.VRAM_CLOCK');
        AddPairRow(S, CL, ACpuCol, 'cogs', 'CPU.LOAD', 'CPU.FREQ');
        AddContRow(S, 'CPU.TEMP', 'CPU.POWER');
        AddPairRow(S, 'RAM', ARamCol, 'memory', 'RAM.USED_TOTAL', 'RAM.TEMP');
        W2.AddSection(S);
        ADoc.AddWindow(W2);
      end;

    mpkDetailed:
      begin
        W.Title := 'Detailed HUD';
        S := TMhSection.Create;
        S.Title := 'Hardware & Telemetry';
        S.Padding := 6;
        S.ColGap := 8;
        S.RowGap := 0;
        AddPairRow(S, GL, AGpuCol, 'tachometer', 'GPU.NAME', 'GPU.LOAD');
        AddContRow(S, 'GPU.TEMP', 'GPU.JUNCTION_TEMP');
        AddContRow(S, 'GPU.CORE_CLOCK', 'GPU.POWER');
        AddContRow(S, 'GPU.VOLTAGE', 'GPU.FAN_SPEED');
        AddPairRow(S, 'VRAM', AVramCol, 'microchip', 'GPU.VRAM_USED_TOTAL', 'GPU.VRAM_CLOCK');
        AddPairRow(S, CL, ACpuCol, 'cogs', 'CPU.LOAD', 'CPU.MAX_LOAD');
        AddContRow(S, 'CPU.FREQ', 'CPU.TEMP');
        AddContRow(S, 'CPU.POWER', '');
        AddPairRow(S, 'RAM', ARamCol, 'memory', 'RAM.USED_TOTAL', 'RAM.SWAP_USED');
        R := TMhRow.Create;
        R.AddChip(MakeMetricChip('ENGINE_NAME', AEngCol, 'engine'));
        R.AddChip(MakeMetricChip('FPS', ATxtCol, 'text'));
        R.AddChip(MakeMetricChip('FRAMETIME', ATxtCol, 'text'));
        S.AddRow(R);
        R := TMhRow.Create;
        R.AddChip(MakeLabelChip('Min/Max', AEngCol, 'engine', False, ''));
        R.AddChip(MakeMetricChip('FRAMETIME_MIN', ATxtCol, 'text', -1, 2));
        R.AddChip(MakeMetricChip('FRAMETIME_MAX', ATxtCol, 'text', -1, 2));
        S.AddRow(R);
        AddGraphRow(S, 3);
        AddPairRow(S, 'Driver', ATxtCol, '', 'VULKAN_DRIVER', 'RESOLUTION');
        AddPairRow(S, 'Wine', ATxtCol, '', 'WINE_VERSION', 'WINESYNC');
        AddPairRow(S, 'System', ATxtCol, '', 'KERNEL', 'GAMEMODE');
        W.AddSection(S);
        ADoc.AddWindow(W);
      end;
  else // mpkDefault
    begin
      W.Title := 'Default HUD';
      S := TMhSection.Create;
      S.Title := 'Main';
      S.Padding := 4;
      S.ColGap := 8;
      S.RowGap := -2;
      AddPairRow(S, GL, AGpuCol, 'tachometer', 'GPU.LOAD', 'GPU.TEMP');
      AddContRow(S, 'GPU.CORE_CLOCK', 'GPU.POWER');
      AddPairRow(S, 'VRAM', AVramCol, 'microchip', 'GPU.VRAM_USED', 'GPU.VRAM_CLOCK');
      AddPairRow(S, CL, ACpuCol, 'cogs', 'CPU.LOAD', 'CPU.FREQ');
      AddContRow(S, 'CPU.TEMP', 'CPU.POWER');
      AddPairRow(S, 'RAM', ARamCol, 'memory', 'RAM.USED', 'RAM.TEMP');
      R := TMhRow.Create;
      R.AddChip(MakeMetricChip('ENGINE_NAME', AEngCol, 'engine'));
      R.AddChip(MakeMetricChip('FPS', ATxtCol, 'text'));
      R.AddChip(MakeMetricChip('FRAMETIME', ATxtCol, 'text'));
      S.AddRow(R);
      AddGraphRow(S, 3);
      W.AddSection(S);
      ADoc.AddWindow(W);
    end;
  end;
end;

function GetDetectedCpuCoreCount: Integer;
var
  SL: TStringList;
  i, Count: Integer;
  Line: string;
begin
  Result := 1;
  if not FileExists('/proc/cpuinfo') then Exit;
  SL := TStringList.Create;
  try
    try
      SL.LoadFromFile('/proc/cpuinfo');
      Count := 0;
      for i := 0 to SL.Count - 1 do
      begin
        Line := LowerCase(Trim(SL[i]));
        if (Pos('processor', Line) = 1) and (Pos(':', Line) > 0) then
          Inc(Count);
      end;
      if Count >= 1 then
        Result := Count;
    except
      Result := 1;
    end;
  finally
    SL.Free;
  end;
end;

procedure BuildFullDesignerDoc(ADoc: TMhDesignerDoc; ACoreCount: Integer = -1);
var
  W: TMhWindow;
  SecGpu, SecVram, SecCpu, SecRam, SecPerf, SecDisplay, SecSys, SecDisc: TMhSection;
  R: TMhRow;
  CoveredKeys: TStringList;
  CoreCount, c, i: Integer;
  Item: TMhChipCatalogItem;
  MK: string;
  TargetSec: TMhSection;
  Chip: TMhChip;

  function NewSection(const ATitle: string): TMhSection;
  begin
    Result := TMhSection.Create;
    Result.Title := ATitle;
    Result.Padding := 6;
    Result.ColGap := 8;
    Result.RowGap := 0;
  end;

  function MakeSpacer: TMhChip;
  begin
    Result := TMhChip.Create;
    Result.Kind := mckSpacer;
  end;

  procedure MarkKeyCovered(const AMetricKey: string);
  var
    U: string;
  begin
    U := UpperCase(Trim(AMetricKey));
    if U = '' then Exit;
    CoveredKeys.Add(U);
    if U = 'GPU.VRAM_USED_TOTAL' then
    begin
      CoveredKeys.Add('GPU.VRAM_USED');
      CoveredKeys.Add('GPU.VRAM_TOTAL');
    end
    else if U = 'RAM.USED_TOTAL' then
    begin
      CoveredKeys.Add('RAM.USED');
      CoveredKeys.Add('RAM.TOTAL');
    end;
  end;

  procedure AddCatalogMetric(ARow: TMhRow; const ACatId: string;
    ACoreIdx: Integer = -1; const AColorOverride: string = ''; AColSpan: Integer = 1);
  var
    C: TMhChip;
  begin
    C := CreateChipFromCatalog(ACatId);
    if not Assigned(C) then Exit;
    if ACoreIdx >= 0 then
      C.CoreIndex := ACoreIdx;
    if AColorOverride <> '' then
      C.Color := AColorOverride;
    if AColSpan > 1 then
      C.ColSpan := AColSpan;
    MarkKeyCovered(C.MetricKey);
    ARow.AddChip(C);
  end;

  function StartRow(ASec: TMhSection): TMhRow;
  begin
    Result := TMhRow.Create;
    ASec.AddRow(Result);
  end;

begin
  if not Assigned(ADoc) then Exit;
  CoreCount := ACoreCount;
  if CoreCount <= 0 then
    CoreCount := GetDetectedCpuCoreCount;

  ADoc.Clear;
  CoveredKeys := TStringList.Create;
  try
    CoveredKeys.Sorted := True;
    CoveredKeys.Duplicates := dupIgnore;

    W := TMhWindow.Create;
    W.Title := 'Full HUD';
    W.PosX := 10;
    W.PosY := 10;
    W.Background := True;

    SecGpu := NewSection('GPU');
    SecVram := NewSection('VRAM');
    SecCpu := NewSection('CPU');
    SecRam := NewSection('RAM');
    SecPerf := NewSection('Performance');
    SecDisplay := NewSection('Engine & Display');
    SecSys := NewSection('System & Extras');
    SecDisc := NewSection('Discovered');

    // GPU
    R := StartRow(SecGpu);
    R.AddChip(MakeLabelChip('GPU', '2e9762', 'gpu', False, ''));
    AddCatalogMetric(R, 'gpu_load');
    AddCatalogMetric(R, 'gpu_temp');

    R := StartRow(SecGpu);
    R.AddChip(MakeSpacer);
    AddCatalogMetric(R, 'gpu_junc');
    AddCatalogMetric(R, 'gpu_clock');

    R := StartRow(SecGpu);
    R.AddChip(MakeSpacer);
    AddCatalogMetric(R, 'gpu_power');
    AddCatalogMetric(R, 'gpu_power_lim');

    R := StartRow(SecGpu);
    R.AddChip(MakeSpacer);
    AddCatalogMetric(R, 'gpu_volt');
    AddCatalogMetric(R, 'gpu_fan');

    R := StartRow(SecGpu);
    R.AddChip(MakeSpacer);
    AddCatalogMetric(R, 'proc_gpu_load');

    // VRAM
    R := StartRow(SecVram);
    R.AddChip(MakeLabelChip('VRAM', 'ad64c1', 'vram', False, ''));
    AddCatalogMetric(R, 'vram_used_total');
    AddCatalogMetric(R, 'vram_clock');

    R := StartRow(SecVram);
    R.AddChip(MakeSpacer);
    AddCatalogMetric(R, 'vram_temp');
    AddCatalogMetric(R, 'gtt_used');

    R := StartRow(SecVram);
    R.AddChip(MakeSpacer);
    AddCatalogMetric(R, 'proc_vram');
    AddCatalogMetric(R, 'proc_gtt');

    // CPU
    R := StartRow(SecCpu);
    R.AddChip(MakeLabelChip('CPU', '2e97cb', 'cpu', False, ''));
    AddCatalogMetric(R, 'cpu_load');
    AddCatalogMetric(R, 'cpu_temp');

    R := StartRow(SecCpu);
    R.AddChip(MakeSpacer);
    AddCatalogMetric(R, 'cpu_max_load');
    AddCatalogMetric(R, 'cpu_freq');

    R := StartRow(SecCpu);
    R.AddChip(MakeSpacer);
    AddCatalogMetric(R, 'cpu_power');
    AddCatalogMetric(R, 'cpu_uncore');

    R := StartRow(SecCpu);
    R.AddChip(MakeSpacer);
    AddCatalogMetric(R, 'cpu_governor');

    for c := 0 to CoreCount - 1 do
    begin
      R := StartRow(SecCpu);
      R.AddChip(MakeLabelChip('CPU ' + IntToStr(c), '2e97cb', 'cpu', False, ''));
      AddCatalogMetric(R, 'cpu_core_load', c);
      AddCatalogMetric(R, 'cpu_core_freq', c);
    end;

    // RAM
    R := StartRow(SecRam);
    R.AddChip(MakeLabelChip('RAM', 'c26693', 'ram', False, ''));
    AddCatalogMetric(R, 'ram_used_total');
    AddCatalogMetric(R, 'swap_used');

    R := StartRow(SecRam);
    R.AddChip(MakeSpacer);
    AddCatalogMetric(R, 'ram_temp');

    // Performance (single primary FRAMETIMES graph + compact APP/HUD/REFRESH rows)
    R := StartRow(SecPerf);
    AddCatalogMetric(R, 'engine_name', -1, 'eb5b5b');
    AddCatalogMetric(R, 'fps');
    AddCatalogMetric(R, 'frametime');

    R := StartRow(SecPerf);
    R.AddChip(MakeLabelChip('Min/Max', 'eb5b5b', 'engine', False, ''));
    AddCatalogMetric(R, 'frametime_min');
    AddCatalogMetric(R, 'frametime_max');

    R := StartRow(SecPerf);
    AddCatalogMetric(R, 'graph', -1, '', 3);

    R := StartRow(SecPerf);
    R.AddChip(MakeLabelChip('App', 'eb5b5b', 'engine', False, ''));
    AddCatalogMetric(R, 'app_fps');
    AddCatalogMetric(R, 'app_frametime');

    R := StartRow(SecPerf);
    R.AddChip(MakeSpacer);
    AddCatalogMetric(R, 'app_frametime_min');
    AddCatalogMetric(R, 'app_frametime_max');

    R := StartRow(SecPerf);
    R.AddChip(MakeLabelChip('HUD', 'eb5b5b', 'engine', False, ''));
    AddCatalogMetric(R, 'hud_fps');
    AddCatalogMetric(R, 'hud_frametime');

    R := StartRow(SecPerf);
    R.AddChip(MakeSpacer);
    AddCatalogMetric(R, 'hud_frametime_min');
    AddCatalogMetric(R, 'hud_frametime_max');

    R := StartRow(SecPerf);
    R.AddChip(MakeLabelChip('Refresh', 'eb5b5b', 'engine', False, ''));
    AddCatalogMetric(R, 'refresh_fps');
    AddCatalogMetric(R, 'refresh_frametime');

    R := StartRow(SecPerf);
    R.AddChip(MakeSpacer);
    AddCatalogMetric(R, 'refresh_frametime_min');
    AddCatalogMetric(R, 'refresh_frametime_max');

    R := StartRow(SecPerf);
    R.AddChip(MakeLabelChip('Frames', 'ffffff', 'text', False, ''));
    AddCatalogMetric(R, 'frame_count');

    // Engine & Display
    R := StartRow(SecDisplay);
    R.AddChip(MakeLabelChip('Driver', 'ffffff', 'text', False, ''));
    AddCatalogMetric(R, 'vulkan_driver');
    AddCatalogMetric(R, 'resolution');

    R := StartRow(SecDisplay);
    R.AddChip(MakeLabelChip('Display', 'ffffff', 'text', False, ''));
    AddCatalogMetric(R, 'hdr');
    AddCatalogMetric(R, 'anti_lag');

    R := StartRow(SecDisplay);
    R.AddChip(MakeLabelChip('Focus', 'ffffff', 'text', False, ''));
    AddCatalogMetric(R, 'focused');
    AddCatalogMetric(R, 'focused_seats');

    // System & Extras
    R := StartRow(SecSys);
    R.AddChip(MakeLabelChip('OS', 'ffffff', 'text', False, ''));
    AddCatalogMetric(R, 'os_name');
    AddCatalogMetric(R, 'arch');

    R := StartRow(SecSys);
    R.AddChip(MakeLabelChip('System', 'ffffff', 'text', False, ''));
    AddCatalogMetric(R, 'kernel');
    AddCatalogMetric(R, 'desktop_session');

    R := StartRow(SecSys);
    R.AddChip(MakeLabelChip('Power', 'ffffff', 'text', False, ''));
    AddCatalogMetric(R, 'power_profile');
    AddCatalogMetric(R, 'client_exe');

    R := StartRow(SecSys);
    R.AddChip(MakeLabelChip('Wine', 'ffffff', 'text', False, ''));
    AddCatalogMetric(R, 'wine_version');
    AddCatalogMetric(R, 'winesync');

    R := StartRow(SecSys);
    R.AddChip(MakeLabelChip('Layers', 'ffffff', 'text', False, ''));
    AddCatalogMetric(R, 'gamemode');
    AddCatalogMetric(R, 'vkbasalt');

    R := StartRow(SecSys);
    R.AddChip(MakeLabelChip('Media', 'ffffff', 'text', False, ''));
    AddCatalogMetric(R, 'media');
    AddCatalogMetric(R, 'media_artist');

    R := StartRow(SecSys);
    R.AddChip(MakeSpacer);
    AddCatalogMetric(R, 'media_album');

    // Auto-append pass: include every remaining built-in or runtime-discovered
    // metric chip not yet placed by the curated sections.
    for i := 0 to GetChipCatalogCount - 1 do
    begin
      Item := GetChipCatalogItem(i);
      MK := UpperCase(Trim(Item.MetricKey));
      if MK = '' then Continue;
      if Item.Kind in [mckText, mckIcon, mckDivider, mckSpacer, mckExec] then Continue;
      if SameText(Item.Category, 'Widgets & Layout') then Continue;
      if (MK = 'APP_FRAMETIMES') or (MK = 'HUD_FRAMETIMES') or (MK = 'REFRESH_FRAMETIMES') or
         (MK = 'GPU.NAME') or (MK = 'CPU_NAME') then
        Continue;
      if CoveredKeys.IndexOf(MK) >= 0 then Continue;
      MarkKeyCovered(MK);

      if SameText(Item.Category, 'GPU') then
        TargetSec := SecGpu
      else if SameText(Item.Category, 'CPU & RAM') then
      begin
        if (Pos('RAM', MK) > 0) or (Pos('SWAP', MK) > 0) then
          TargetSec := SecRam
        else
          TargetSec := SecCpu;
      end
      else if SameText(Item.Category, 'Performance') then
        TargetSec := SecPerf
      else if SameText(Item.Category, 'Engine & Display') then
        TargetSec := SecDisplay
      else if SameText(Item.Category, 'System & Extras') then
        TargetSec := SecSys
      else
        TargetSec := SecDisc;

      Chip := CreateChipFromCatalog(Item.Id);
      if not Assigned(Chip) then Continue;
      R := StartRow(TargetSec);
      if Chip.Kind = mckGraph then
      begin
        Chip.ColSpan := 3;
        R.AddChip(Chip);
      end
      else
      begin
        R.AddChip(MakeLabelChip(Item.Title, 'ffffff', 'text', False, ''));
        R.AddChip(Chip);
      end;
    end;

    W.AddSection(SecGpu);
    W.AddSection(SecVram);
    W.AddSection(SecCpu);
    W.AddSection(SecRam);
    W.AddSection(SecPerf);
    W.AddSection(SecDisplay);
    W.AddSection(SecSys);
    if SecDisc.RowCount > 0 then
      W.AddSection(SecDisc)
    else
      SecDisc.Free;

    ADoc.AddWindow(W);
  finally
    CoveredKeys.Free;
  end;
end;

end.
