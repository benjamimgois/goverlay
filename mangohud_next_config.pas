unit mangohud_next_config;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, IniFiles, StrUtils, constants, configmanager, systemdetector,
  mangohud_next_themes, mangohud_next_designer_model;

type
  TMangoHudNextPreset = (
    mnpDefault,
    mnpFpsOnly,
    mnpMinimalHorizontal,
    mnpDetailed,
    mnpMultiWindow
  );

  TMangoHudNextColorTheme = (
    mncStock,
    mncGoverlay,
    mncSimpleWhite,
    mncAfterburner
  );

  { TMangoHudNextConfig }
  TMangoHudNextConfig = class(TObject)
  public
    // Meta
    ActivePreset: TMangoHudNextPreset;
    ActiveColorTheme: TMangoHudNextColorTheme;
    ActiveTheme: string;
    ThemeBuiltInDir: string;
    ThemeUserDir: string;
    CustomYaml: Boolean;
    DesignerDoc: TMhDesignerDoc;
    UseDesignerLayout: Boolean;
    CanvasResMode: string; // 'auto', '1280x800', '1920x1080', etc.
    DesignerPaletteVisible: Boolean;
    PaletteGridMode: Boolean;
    DesignerInspectorVisible: Boolean;
    DesignerAdvancedVisible: Boolean;
    DesignerCanvasTextMode: Integer; // 0 = Labels, 1 = Values

    // Options (mangohud-next server/config.h)
    Font: string;
    FontSize: Integer;
    FpsLimit: Double;
    OutputMode: string; // 'app', 'layer', 'inject'
    NoDisplay: Boolean;
    CpuSensor: string;
    RememberFocus: Boolean;
    Blacklist: TStringList;

    // Visual / Window / Table
    PositionX: Integer;
    PositionY: Integer;
    WindowBackground: Boolean;
    Padding: Integer;
    ColGap: Integer;
    RowGap: Integer;
    TrimBackground: Boolean;
    DebugCellBoxes: Boolean;
    HorizontalLayout: Boolean;
    MultiWindow: Boolean;
    UseIcons: Boolean;
    GpuColor: string;
    CpuColor: string;
    VramColor: string;
    RamColor: string;
    EngineColor: string;
    TextColor: string;

    // Performance
    ShowEngineName: Boolean;
    ShowVulkanDriver: Boolean;
    ShowFps: Boolean;
    ShowFrametime: Boolean;
    ShowFrametimeMinMax: Boolean;
    ShowFrametimeGraph: Boolean;
    ShowRefreshFps: Boolean;
    ShowAppFps: Boolean;
    ShowHudFps: Boolean;
    ShowFrameCount: Boolean;
    ShowHdr: Boolean;
    ShowAntiLag: Boolean;
    ShowResolution: Boolean;

    // GPU Metrics
    GpuIndex: Integer;
    GpuLabel: string;
    ShowGpuName: Boolean;
    ShowGpuLoad: Boolean;
    ShowGpuTemp: Boolean;
    ShowGpuJunctionTemp: Boolean;
    ShowGpuCoreClock: Boolean;
    ShowGpuPower: Boolean;
    ShowGpuPowerLimit: Boolean;
    ShowGpuVoltage: Boolean;
    ShowGpuFan: Boolean;
    ShowVramUsed: Boolean;
    ShowVramTotal: Boolean;
    ShowGttUsed: Boolean;
    ShowVramClock: Boolean;
    ShowVramTemp: Boolean;
    ShowProcessGpuLoad: Boolean;
    ShowProcessVram: Boolean;

    // CPU & RAM Metrics
    CpuLabel: string;
    ShowCpuLoad: Boolean;
    ShowCpuMaxLoad: Boolean;
    ShowCpuFreq: Boolean;
    ShowCpuTemp: Boolean;
    ShowCpuPower: Boolean;
    ShowCpuUncorePower: Boolean;
    ShowCpuPerCore: Boolean;
    ShowRamUsed: Boolean;
    ShowRamTotal: Boolean;
    ShowSwapUsed: Boolean;
    ShowRamTemp: Boolean;

    // Extras & Shell-backed Metrics
    ShowOsName: Boolean;
    ShowKernel: Boolean;
    ShowDesktopSession: Boolean;
    ShowArch: Boolean;
    ShowClientExe: Boolean;
    ShowCpuName: Boolean;
    ShowCpuGovernor: Boolean;
    ShowPowerProfile: Boolean;
    ShowWineVersion: Boolean;
    ShowWineSync: Boolean;
    ShowGameMode: Boolean;
    ShowVkBasalt: Boolean;
    ShowMedia: Boolean;
    CustomExecLabel: string;
    CustomExecCommand: string;

    constructor Create;
    destructor Destroy; override;

    procedure SetDefaults;
    procedure SyncDesignerFromLegacy;
    function GetLayoutFilePath(const AStateFile: string): string;
    function PresetToDesignerKind(APreset: TMangoHudNextPreset): TMhPresetKind;
    function ActiveThemeIsEditable: Boolean;
    procedure ApplyPreset(APreset: TMangoHudNextPreset);
    procedure ApplyGoverlayColors(AGpuVendor: TGPUVendor; const ACpuVendor: string);
    procedure ApplyColorTheme(ATheme: TMangoHudNextColorTheme);
    procedure Assign(ASource: TMangoHudNextConfig);
    procedure LoadFromFile(const AStateFile: string; const AYamlFile: string = '');
    procedure SaveToFile(const AStateFile: string);
    function ResolveThemeHudYaml(out AHudYaml: string): Boolean;
    function ValidateActiveTheme: Boolean;
    function RecoverActiveThemeFromYaml(const AYamlFile: string): Boolean;
    function GenerateYaml: string;
    function WriteYamlFile(const AYamlFile: string; AForce: Boolean = False): Boolean;
    function WriteRawYamlFile(const AYamlFile, ARawYaml: string): Boolean;
  end;

function PresetToString(APreset: TMangoHudNextPreset): string;
function StringToPreset(const S: string): TMangoHudNextPreset;
function ColorThemeToString(ATheme: TMangoHudNextColorTheme): string;
function StringToColorTheme(const S: string): TMangoHudNextColorTheme;
function DetectCpuVendor: string;
function YamlQuote(const S: string): string;
function SanitizeHexColor(const S, AFallback: string): string;

implementation

function PresetToString(APreset: TMangoHudNextPreset): string;
begin
  case APreset of
    mnpDefault:           Result := 'default';
    mnpFpsOnly:           Result := 'fps_only';
    mnpMinimalHorizontal: Result := 'minimal_horizontal';
    mnpDetailed:          Result := 'detailed';
    mnpMultiWindow:       Result := 'multi_window';
  else
    Result := 'default';
  end;
end;

function StringToPreset(const S: string): TMangoHudNextPreset;
var
  Lower: string;
begin
  Lower := LowerCase(Trim(S));
  if Lower = 'fps_only' then Result := mnpFpsOnly
  else if Lower = 'minimal_horizontal' then Result := mnpMinimalHorizontal
  else if Lower = 'detailed' then Result := mnpDetailed
  else if Lower = 'multi_window' then Result := mnpMultiWindow
  else Result := mnpDefault;
end;

function ColorThemeToString(ATheme: TMangoHudNextColorTheme): string;
begin
  case ATheme of
    mncStock:       Result := 'stock';
    mncGoverlay:    Result := 'goverlay';
    mncSimpleWhite: Result := 'simple_white';
    mncAfterburner: Result := 'afterburner';
  else
    Result := 'stock';
  end;
end;

function StringToColorTheme(const S: string): TMangoHudNextColorTheme;
var
  Lower: string;
begin
  Lower := LowerCase(Trim(S));
  if Lower = 'goverlay' then Result := mncGoverlay
  else if Lower = 'simple_white' then Result := mncSimpleWhite
  else if Lower = 'afterburner' then Result := mncAfterburner
  else Result := mncStock;
end;

function DetectCpuVendor: string;
var
  SL: TStringList;
  i: Integer;
begin
  Result := '';
  if not FileExists('/proc/cpuinfo') then Exit;
  SL := TStringList.Create;
  try
    try
      SL.LoadFromFile('/proc/cpuinfo');
      for i := 0 to SL.Count - 1 do
      begin
        if Pos('vendor_id', SL[i]) > 0 then
        begin
          Result := Trim(Copy(SL[i], Pos(':', SL[i]) + 1, MaxInt));
          Break;
        end;
      end;
    except
      Result := '';
    end;
  finally
    SL.Free;
  end;
end;

function YamlQuote(const S: string): string;
var
  Escaped: string;
begin
  Escaped := StringReplace(S, '\', '\\', [rfReplaceAll]);
  Escaped := StringReplace(Escaped, '"', '\"', [rfReplaceAll]);
  Escaped := StringReplace(Escaped, #13, '', [rfReplaceAll]);
  Escaped := StringReplace(Escaped, #10, '\n', [rfReplaceAll]);
  Result := '"' + Escaped + '"';
end;

function SanitizeHexColor(const S, AFallback: string): string;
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

{ TMangoHudNextConfig }

constructor TMangoHudNextConfig.Create;
begin
  inherited Create;
  Blacklist := TStringList.Create;
  Blacklist.Duplicates := dupIgnore;
  DesignerDoc := TMhDesignerDoc.Create;
  ThemeBuiltInDir := '';
  ThemeUserDir := '';
  SetDefaults;
end;

destructor TMangoHudNextConfig.Destroy;
begin
  DesignerDoc.Free;
  Blacklist.Free;
  inherited Destroy;
end;

procedure TMangoHudNextConfig.SetDefaults;
begin
  ActivePreset := mnpDefault;
  ActiveColorTheme := mncStock;
  ActiveTheme := '';
  CustomYaml := False;
  UseDesignerLayout := False;
  CanvasResMode := 'auto';
  DesignerPaletteVisible := True;
  PaletteGridMode := True;  // grid (P3) is the default palette view
  DesignerInspectorVisible := True;
  DesignerAdvancedVisible := False;
  DesignerCanvasTextMode := 0;

  Font := 'default';
  FontSize := 24;
  FpsLimit := 0.0;
  OutputMode := 'app';
  NoDisplay := False;
  CpuSensor := '';
  RememberFocus := False;
  Blacklist.Clear;

  PositionX := 10;
  PositionY := 10;
  WindowBackground := True;
  Padding := 0;
  ColGap := 8;
  RowGap := -2;
  TrimBackground := False;
  DebugCellBoxes := False;
  HorizontalLayout := False;
  MultiWindow := False;
  UseIcons := False;
  GpuColor := '2e9762';
  CpuColor := '2e97cb';
  VramColor := 'ad64c1';
  RamColor := 'c26693';
  EngineColor := 'eb5b5b';
  TextColor := 'ffffff';

  // Performance (matches upstream HudYaml defaults)
  ShowEngineName := True;
  ShowVulkanDriver := False;
  ShowFps := True;
  ShowFrametime := True;
  ShowFrametimeMinMax := False;
  ShowFrametimeGraph := True;
  ShowRefreshFps := False;
  ShowAppFps := False;
  ShowHudFps := False;
  ShowFrameCount := False;
  ShowHdr := False;
  ShowAntiLag := False;
  ShowResolution := False;

  // GPU
  GpuIndex := 0;
  GpuLabel := '';
  ShowGpuName := False;
  ShowGpuLoad := True;
  ShowGpuTemp := True;
  ShowGpuJunctionTemp := False;
  ShowGpuCoreClock := True;
  ShowGpuPower := True;
  ShowGpuPowerLimit := False;
  ShowGpuVoltage := False;
  ShowGpuFan := False;
  ShowVramUsed := True;
  ShowVramTotal := False;
  ShowGttUsed := False;
  ShowVramClock := True;
  ShowVramTemp := False;
  ShowProcessGpuLoad := False;
  ShowProcessVram := False;

  // CPU & RAM
  CpuLabel := '';
  ShowCpuLoad := True;
  ShowCpuMaxLoad := False;
  ShowCpuFreq := True;
  ShowCpuTemp := True;
  ShowCpuPower := True;
  ShowCpuUncorePower := False;
  ShowCpuPerCore := False;
  ShowRamUsed := True;
  ShowRamTotal := False;
  ShowSwapUsed := False;
  ShowRamTemp := True;

  // Extras
  ShowOsName := False;
  ShowKernel := False;
  ShowDesktopSession := False;
  ShowArch := False;
  ShowClientExe := False;
  ShowCpuName := False;
  ShowCpuGovernor := False;
  ShowPowerProfile := False;
  ShowWineVersion := False;
  ShowWineSync := False;
  ShowGameMode := False;
  ShowVkBasalt := False;
  ShowMedia := False;
  CustomExecLabel := '';
  CustomExecCommand := '';
  if Assigned(DesignerDoc) then
    SyncDesignerFromLegacy;
end;

function TMangoHudNextConfig.PresetToDesignerKind(APreset: TMangoHudNextPreset): TMhPresetKind;
begin
  case APreset of
    mnpFpsOnly:           Result := mpkFpsOnly;
    mnpMinimalHorizontal: Result := mpkMinimalHorizontal;
    mnpDetailed:          Result := mpkDetailed;
    mnpMultiWindow:       Result := mpkMultiWindow;
  else
    Result := mpkDefault;
  end;
end;

function TMangoHudNextConfig.GetLayoutFilePath(const AStateFile: string): string;
var
  Dir: string;
begin
  Dir := ExtractFileDir(AStateFile);
  if Dir <> '' then
    Result := IncludeTrailingPathDelimiter(Dir) + 'mangohud-next-layout.json'
  else
    Result := 'mangohud-next-layout.json';
end;

procedure TMangoHudNextConfig.SyncDesignerFromLegacy;
begin
  if not Assigned(DesignerDoc) then Exit;
  BuildPresetDoc(
    DesignerDoc,
    PresetToDesignerKind(ActivePreset),
    GpuColor, CpuColor, VramColor, RamColor, EngineColor, TextColor,
    GpuIndex, GpuLabel, CpuLabel, UseIcons, PositionX, PositionY
  );
end;

function TMangoHudNextConfig.ActiveThemeIsEditable: Boolean;
var
  Reg: TMangoHudNextThemeRegistry;
  Theme: TMangoHudNextTheme;
  BuiltInDir, UserDir: string;
begin
  Result := False;
  if (Trim(ActiveTheme) = '') or SameText(Trim(ActiveTheme), STOCK_THEME_ID) then
    Exit(True);
  BuiltInDir := Trim(ThemeBuiltInDir);
  if BuiltInDir = '' then
    BuiltInDir := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) +
      'data' + DirectorySeparator + 'mangohud-next' + DirectorySeparator + 'themes';
  UserDir := Trim(ThemeUserDir);
  if UserDir = '' then
    UserDir := TConfigManager.GetMangoHudNextUserThemesDir;
  Reg := TMangoHudNextThemeRegistry.Create;
  try
    Reg.ScanDirectories(BuiltInDir, UserDir);
    Theme := Reg.FindById(ActiveTheme);
    if Assigned(Theme) then
      Result := Theme.IsEditable;
  finally
    Reg.Free;
  end;
end;

procedure TMangoHudNextConfig.ApplyGoverlayColors(AGpuVendor: TGPUVendor; const ACpuVendor: string);
begin
  ActiveTheme := '';
  ActiveColorTheme := mncGoverlay;
  EngineColor := 'c0c0c0';
  TextColor := 'c0c0c0';

  case AGpuVendor of
    gpuAMD:
      begin
        GpuColor := 'f1003b';
        VramColor := 'f1003b';
      end;
    gpuNVIDIA:
      begin
        GpuColor := '75b800';
        VramColor := '75b800';
      end;
    gpuIntel:
      begin
        GpuColor := '01c6fe';
        VramColor := '01c6fe';
      end;
  else
    begin
      GpuColor := '30bef0';
      VramColor := '30bef0';
    end;
  end;

  if Pos('AuthenticAMD', ACpuVendor) > 0 then
  begin
    CpuColor := 'fa8000';
    RamColor := 'fa8000';
  end
  else if Pos('GenuineIntel', ACpuVendor) > 0 then
  begin
    CpuColor := '0055ff';
    RamColor := '0055ff';
  end
  else
  begin
    CpuColor := '30bef0';
    RamColor := '30bef0';
  end;
end;

procedure TMangoHudNextConfig.ApplyColorTheme(ATheme: TMangoHudNextColorTheme);
begin
  ActiveTheme := '';
  ActiveColorTheme := ATheme;
  case ATheme of
    mncStock:
      begin
        GpuColor := '2e9762';
        CpuColor := '2e97cb';
        VramColor := 'ad64c1';
        RamColor := 'c26693';
        EngineColor := 'eb5b5b';
        TextColor := 'ffffff';
      end;
    mncGoverlay:
      ApplyGoverlayColors(DetectGPUVendor, DetectCpuVendor);
    mncSimpleWhite:
      begin
        GpuColor := 'ffffff';
        CpuColor := 'ffffff';
        VramColor := 'ffffff';
        RamColor := 'ffffff';
        EngineColor := 'ffffff';
        TextColor := 'ffffff';
      end;
    mncAfterburner:
      begin
        GpuColor := 'ff00ff';
        CpuColor := 'ff00ff';
        VramColor := 'ff00ff';
        RamColor := 'ff00ff';
        EngineColor := 'ff00ff';
        TextColor := 'ff00ff';
      end;
  end;
end;

procedure TMangoHudNextConfig.ApplyPreset(APreset: TMangoHudNextPreset);
var
  SavedBlacklist: TStringList;
  SavedOutput, SavedFont, SavedCpuSensor: string;
  SavedGpuLabel, SavedCpuLabel: string;
  SavedGpuCol, SavedCpuCol, SavedVramCol, SavedRamCol, SavedEngCol, SavedTxtCol: string;
  SavedColorTheme: TMangoHudNextColorTheme;
  SavedFontSize: Integer;
  SavedFpsLimit: Double;
begin
  SavedBlacklist := TStringList.Create;
  try
    SavedBlacklist.Assign(Blacklist);
    SavedOutput := OutputMode;
    SavedFont := Font;
    SavedFontSize := FontSize;
    SavedFpsLimit := FpsLimit;
    SavedCpuSensor := CpuSensor;
    SavedGpuLabel := GpuLabel;
    SavedCpuLabel := CpuLabel;
    SavedColorTheme := ActiveColorTheme;
    SavedGpuCol := GpuColor;
    SavedCpuCol := CpuColor;
    SavedVramCol := VramColor;
    SavedRamCol := RamColor;
    SavedEngCol := EngineColor;
    SavedTxtCol := TextColor;

    SetDefaults;
    ActivePreset := APreset;
    Blacklist.Assign(SavedBlacklist);
    OutputMode := SavedOutput;
    Font := SavedFont;
    FontSize := SavedFontSize;
    FpsLimit := SavedFpsLimit;
    CpuSensor := SavedCpuSensor;
    GpuLabel := SavedGpuLabel;
    CpuLabel := SavedCpuLabel;
    ActiveColorTheme := SavedColorTheme;
    GpuColor := SavedGpuCol;
    CpuColor := SavedCpuCol;
    VramColor := SavedVramCol;
    RamColor := SavedRamCol;
    EngineColor := SavedEngCol;
    TextColor := SavedTxtCol;

    case APreset of
      mnpDefault:
        ; // SetDefaults already matches upstream HudYaml
      mnpFpsOnly:
        begin
          ShowGpuLoad := False;
          ShowGpuTemp := False;
          ShowGpuCoreClock := False;
          ShowGpuPower := False;
          ShowVramUsed := False;
          ShowVramClock := False;
          ShowCpuLoad := False;
          ShowCpuFreq := False;
          ShowCpuTemp := False;
          ShowCpuPower := False;
          ShowRamUsed := False;
          ShowRamTemp := False;
          ShowFrametimeGraph := False;
          TrimBackground := True;
        end;
      mnpMinimalHorizontal:
        begin
          HorizontalLayout := True;
          ShowGpuCoreClock := False;
          ShowGpuPower := False;
          ShowVramUsed := False;
          ShowVramClock := False;
          ShowCpuFreq := False;
          ShowCpuPower := False;
          ShowRamUsed := False;
          ShowRamTemp := False;
          ShowFrametimeGraph := False;
          Padding := 4;
          ColGap := 12;
          TrimBackground := True;
        end;
      mnpDetailed:
        begin
          ShowGpuName := True;
          ShowGpuJunctionTemp := True;
          ShowGpuPowerLimit := True;
          ShowGpuVoltage := True;
          ShowGpuFan := True;
          ShowVramTotal := True;
          ShowVramTemp := True;
          ShowCpuMaxLoad := True;
          ShowRamTotal := True;
          ShowSwapUsed := True;
          ShowVulkanDriver := True;
          ShowFrametimeMinMax := True;
          ShowHdr := True;
          ShowAntiLag := True;
          ShowResolution := True;
          ShowWineVersion := True;
          ShowWineSync := True;
          ShowGameMode := True;
          ShowKernel := True;
        end;
      mnpMultiWindow:
        begin
          MultiWindow := True;
          ShowGpuName := True;
          ShowVramTotal := True;
          ShowRamTotal := True;
          ShowFrametimeMinMax := True;
          ShowHdr := True;
        end;
    end;
  finally
    SavedBlacklist.Free;
  end;
  if Assigned(DesignerDoc) then
    SyncDesignerFromLegacy;
end;

procedure TMangoHudNextConfig.Assign(ASource: TMangoHudNextConfig);
begin
  if not Assigned(ASource) then Exit;
  ActivePreset := ASource.ActivePreset;
  ActiveColorTheme := ASource.ActiveColorTheme;
  ActiveTheme := ASource.ActiveTheme;
  ThemeBuiltInDir := ASource.ThemeBuiltInDir;
  ThemeUserDir := ASource.ThemeUserDir;
  CustomYaml := ASource.CustomYaml;
  Font := ASource.Font;
  FontSize := ASource.FontSize;
  FpsLimit := ASource.FpsLimit;
  OutputMode := ASource.OutputMode;
  NoDisplay := ASource.NoDisplay;
  CpuSensor := ASource.CpuSensor;
  RememberFocus := ASource.RememberFocus;
  Blacklist.Assign(ASource.Blacklist);

  PositionX := ASource.PositionX;
  PositionY := ASource.PositionY;
  WindowBackground := ASource.WindowBackground;
  Padding := ASource.Padding;
  ColGap := ASource.ColGap;
  RowGap := ASource.RowGap;
  TrimBackground := ASource.TrimBackground;
  DebugCellBoxes := ASource.DebugCellBoxes;
  HorizontalLayout := ASource.HorizontalLayout;
  MultiWindow := ASource.MultiWindow;
  UseIcons := ASource.UseIcons;
  GpuColor := ASource.GpuColor;
  CpuColor := ASource.CpuColor;
  VramColor := ASource.VramColor;
  RamColor := ASource.RamColor;
  EngineColor := ASource.EngineColor;
  TextColor := ASource.TextColor;

  ShowEngineName := ASource.ShowEngineName;
  ShowVulkanDriver := ASource.ShowVulkanDriver;
  ShowFps := ASource.ShowFps;
  ShowFrametime := ASource.ShowFrametime;
  ShowFrametimeMinMax := ASource.ShowFrametimeMinMax;
  ShowFrametimeGraph := ASource.ShowFrametimeGraph;
  ShowRefreshFps := ASource.ShowRefreshFps;
  ShowAppFps := ASource.ShowAppFps;
  ShowHudFps := ASource.ShowHudFps;
  ShowFrameCount := ASource.ShowFrameCount;
  ShowHdr := ASource.ShowHdr;
  ShowAntiLag := ASource.ShowAntiLag;
  ShowResolution := ASource.ShowResolution;

  GpuIndex := ASource.GpuIndex;
  GpuLabel := ASource.GpuLabel;
  ShowGpuName := ASource.ShowGpuName;
  ShowGpuLoad := ASource.ShowGpuLoad;
  ShowGpuTemp := ASource.ShowGpuTemp;
  ShowGpuJunctionTemp := ASource.ShowGpuJunctionTemp;
  ShowGpuCoreClock := ASource.ShowGpuCoreClock;
  ShowGpuPower := ASource.ShowGpuPower;
  ShowGpuPowerLimit := ASource.ShowGpuPowerLimit;
  ShowGpuVoltage := ASource.ShowGpuVoltage;
  ShowGpuFan := ASource.ShowGpuFan;
  ShowVramUsed := ASource.ShowVramUsed;
  ShowVramTotal := ASource.ShowVramTotal;
  ShowGttUsed := ASource.ShowGttUsed;
  ShowVramClock := ASource.ShowVramClock;
  ShowVramTemp := ASource.ShowVramTemp;
  ShowProcessGpuLoad := ASource.ShowProcessGpuLoad;
  ShowProcessVram := ASource.ShowProcessVram;

  CpuLabel := ASource.CpuLabel;
  ShowCpuLoad := ASource.ShowCpuLoad;
  ShowCpuMaxLoad := ASource.ShowCpuMaxLoad;
  ShowCpuFreq := ASource.ShowCpuFreq;
  ShowCpuTemp := ASource.ShowCpuTemp;
  ShowCpuPower := ASource.ShowCpuPower;
  ShowCpuUncorePower := ASource.ShowCpuUncorePower;
  ShowCpuPerCore := ASource.ShowCpuPerCore;
  ShowRamUsed := ASource.ShowRamUsed;
  ShowRamTotal := ASource.ShowRamTotal;
  ShowSwapUsed := ASource.ShowSwapUsed;
  ShowRamTemp := ASource.ShowRamTemp;

  ShowOsName := ASource.ShowOsName;
  ShowKernel := ASource.ShowKernel;
  ShowDesktopSession := ASource.ShowDesktopSession;
  ShowArch := ASource.ShowArch;
  ShowClientExe := ASource.ShowClientExe;
  ShowCpuName := ASource.ShowCpuName;
  ShowCpuGovernor := ASource.ShowCpuGovernor;
  ShowPowerProfile := ASource.ShowPowerProfile;
  ShowWineVersion := ASource.ShowWineVersion;
  ShowWineSync := ASource.ShowWineSync;
  ShowGameMode := ASource.ShowGameMode;
  ShowVkBasalt := ASource.ShowVkBasalt;
  ShowMedia := ASource.ShowMedia;
  CustomExecLabel := ASource.CustomExecLabel;
  CustomExecCommand := ASource.CustomExecCommand;
  UseDesignerLayout := ASource.UseDesignerLayout;
  CanvasResMode := ASource.CanvasResMode;
  DesignerPaletteVisible := ASource.DesignerPaletteVisible;
  PaletteGridMode := ASource.PaletteGridMode;
  DesignerInspectorVisible := ASource.DesignerInspectorVisible;
  DesignerAdvancedVisible := ASource.DesignerAdvancedVisible;
  DesignerCanvasTextMode := ASource.DesignerCanvasTextMode;
  if Assigned(DesignerDoc) and Assigned(ASource.DesignerDoc) then
    DesignerDoc.Assign(ASource.DesignerDoc);
end;

procedure TMangoHudNextConfig.LoadFromFile(const AStateFile: string; const AYamlFile: string);
var
  Ini: TIniFile;
  RawBlacklist: string;
  FS: TFormatSettings;
begin
  SetDefaults;
  if not FileExists(AStateFile) then
  begin
    if not RecoverActiveThemeFromYaml(AYamlFile) then
    begin
      if (AYamlFile <> '') and FileExists(AYamlFile) then
        CustomYaml := True;
      if FileExists(GetLayoutFilePath(AStateFile)) and DesignerDoc.LoadFromFile(GetLayoutFilePath(AStateFile)) then
        UseDesignerLayout := True;
    end;
    Exit;
  end;

  FS := DefaultFormatSettings;
  FS.DecimalSeparator := '.';

  Ini := TIniFile.Create(AStateFile);
  try
    ActivePreset := StringToPreset(Ini.ReadString('Meta', 'ActivePreset', 'default'));
    ActiveTheme := Trim(Ini.ReadString('Meta', 'ActiveTheme', ''));
    CustomYaml := Ini.ReadBool('Meta', 'CustomYaml', False);
    CanvasResMode := Trim(Ini.ReadString('Visual', 'CanvasResMode', 'auto'));
    if CanvasResMode = '' then CanvasResMode := 'auto';
    DesignerPaletteVisible := Ini.ReadBool('Visual', 'DesignerPaletteVisible', True);
    PaletteGridMode := Ini.ReadBool('Visual', 'PaletteGridMode', True);
    DesignerInspectorVisible := Ini.ReadBool('Visual', 'DesignerInspectorVisible', True);
    DesignerAdvancedVisible := Ini.ReadBool('Visual', 'DesignerAdvancedVisible', False);
    DesignerCanvasTextMode := Ini.ReadInteger('Visual', 'DesignerCanvasTextMode', 0);
    if (DesignerCanvasTextMode < 0) or (DesignerCanvasTextMode > 1) then DesignerCanvasTextMode := 0;

    Font := Ini.ReadString('Options', 'Font', Font);
    FontSize := Ini.ReadInteger('Options', 'FontSize', FontSize);
    FpsLimit := StrToFloatDef(StringReplace(Ini.ReadString('Options', 'FpsLimit', '0'), ',', '.', [rfReplaceAll]), 0.0, FS);
    OutputMode := LowerCase(Trim(Ini.ReadString('Options', 'OutputMode', OutputMode)));
    if (OutputMode <> 'app') and (OutputMode <> 'layer') and (OutputMode <> 'inject') then
      OutputMode := 'app';
    NoDisplay := Ini.ReadBool('Options', 'NoDisplay', NoDisplay);
    CpuSensor := Ini.ReadString('Options', 'CpuSensor', CpuSensor);
    RememberFocus := Ini.ReadBool('Options', 'RememberFocus', RememberFocus);
    RawBlacklist := Ini.ReadString('Options', 'Blacklist', '');
    Blacklist.Clear;
    if RawBlacklist <> '' then
      Blacklist.CommaText := RawBlacklist;

    PositionX := Ini.ReadInteger('Visual', 'PositionX', PositionX);
    PositionY := Ini.ReadInteger('Visual', 'PositionY', PositionY);
    WindowBackground := Ini.ReadBool('Visual', 'WindowBackground', WindowBackground);
    Padding := Ini.ReadInteger('Visual', 'Padding', Padding);
    ColGap := Ini.ReadInteger('Visual', 'ColGap', ColGap);
    RowGap := Ini.ReadInteger('Visual', 'RowGap', RowGap);
    TrimBackground := Ini.ReadBool('Visual', 'TrimBackground', TrimBackground);
    DebugCellBoxes := Ini.ReadBool('Visual', 'DebugCellBoxes', DebugCellBoxes);
    HorizontalLayout := Ini.ReadBool('Visual', 'HorizontalLayout', HorizontalLayout);
    MultiWindow := Ini.ReadBool('Visual', 'MultiWindow', MultiWindow);
    UseIcons := Ini.ReadBool('Visual', 'UseIcons', UseIcons);
    ActiveColorTheme := StringToColorTheme(Ini.ReadString('Visual', 'ColorTheme', 'stock'));
    GpuColor := SanitizeHexColor(Ini.ReadString('Visual', 'GpuColor', GpuColor), GpuColor);
    CpuColor := SanitizeHexColor(Ini.ReadString('Visual', 'CpuColor', CpuColor), CpuColor);
    VramColor := SanitizeHexColor(Ini.ReadString('Visual', 'VramColor', VramColor), VramColor);
    RamColor := SanitizeHexColor(Ini.ReadString('Visual', 'RamColor', RamColor), RamColor);
    EngineColor := SanitizeHexColor(Ini.ReadString('Visual', 'EngineColor', EngineColor), EngineColor);
    TextColor := SanitizeHexColor(Ini.ReadString('Visual', 'TextColor', TextColor), TextColor);

    ShowEngineName := Ini.ReadBool('Performance', 'ShowEngineName', ShowEngineName);
    ShowVulkanDriver := Ini.ReadBool('Performance', 'ShowVulkanDriver', ShowVulkanDriver);
    ShowFps := Ini.ReadBool('Performance', 'ShowFps', ShowFps);
    ShowFrametime := Ini.ReadBool('Performance', 'ShowFrametime', ShowFrametime);
    ShowFrametimeMinMax := Ini.ReadBool('Performance', 'ShowFrametimeMinMax', ShowFrametimeMinMax);
    ShowFrametimeGraph := Ini.ReadBool('Performance', 'ShowFrametimeGraph', ShowFrametimeGraph);
    ShowRefreshFps := Ini.ReadBool('Performance', 'ShowRefreshFps', ShowRefreshFps);
    ShowAppFps := Ini.ReadBool('Performance', 'ShowAppFps', ShowAppFps);
    ShowHudFps := Ini.ReadBool('Performance', 'ShowHudFps', ShowHudFps);
    ShowFrameCount := Ini.ReadBool('Performance', 'ShowFrameCount', ShowFrameCount);
    ShowHdr := Ini.ReadBool('Performance', 'ShowHdr', ShowHdr);
    ShowAntiLag := Ini.ReadBool('Performance', 'ShowAntiLag', ShowAntiLag);
    ShowResolution := Ini.ReadBool('Performance', 'ShowResolution', ShowResolution);

    GpuIndex := Ini.ReadInteger('Metrics', 'GpuIndex', GpuIndex);
    GpuLabel := Ini.ReadString('Metrics', 'GpuLabel', GpuLabel);
    ShowGpuName := Ini.ReadBool('Metrics', 'ShowGpuName', ShowGpuName);
    ShowGpuLoad := Ini.ReadBool('Metrics', 'ShowGpuLoad', ShowGpuLoad);
    ShowGpuTemp := Ini.ReadBool('Metrics', 'ShowGpuTemp', ShowGpuTemp);
    ShowGpuJunctionTemp := Ini.ReadBool('Metrics', 'ShowGpuJunctionTemp', ShowGpuJunctionTemp);
    ShowGpuCoreClock := Ini.ReadBool('Metrics', 'ShowGpuCoreClock', ShowGpuCoreClock);
    ShowGpuPower := Ini.ReadBool('Metrics', 'ShowGpuPower', ShowGpuPower);
    ShowGpuPowerLimit := Ini.ReadBool('Metrics', 'ShowGpuPowerLimit', ShowGpuPowerLimit);
    ShowGpuVoltage := Ini.ReadBool('Metrics', 'ShowGpuVoltage', ShowGpuVoltage);
    ShowGpuFan := Ini.ReadBool('Metrics', 'ShowGpuFan', ShowGpuFan);
    ShowVramUsed := Ini.ReadBool('Metrics', 'ShowVramUsed', ShowVramUsed);
    ShowVramTotal := Ini.ReadBool('Metrics', 'ShowVramTotal', ShowVramTotal);
    ShowGttUsed := Ini.ReadBool('Metrics', 'ShowGttUsed', ShowGttUsed);
    ShowVramClock := Ini.ReadBool('Metrics', 'ShowVramClock', ShowVramClock);
    ShowVramTemp := Ini.ReadBool('Metrics', 'ShowVramTemp', ShowVramTemp);
    ShowProcessGpuLoad := Ini.ReadBool('Metrics', 'ShowProcessGpuLoad', ShowProcessGpuLoad);
    ShowProcessVram := Ini.ReadBool('Metrics', 'ShowProcessVram', ShowProcessVram);

    CpuLabel := Ini.ReadString('Metrics', 'CpuLabel', CpuLabel);
    ShowCpuLoad := Ini.ReadBool('Metrics', 'ShowCpuLoad', ShowCpuLoad);
    ShowCpuMaxLoad := Ini.ReadBool('Metrics', 'ShowCpuMaxLoad', ShowCpuMaxLoad);
    ShowCpuFreq := Ini.ReadBool('Metrics', 'ShowCpuFreq', ShowCpuFreq);
    ShowCpuTemp := Ini.ReadBool('Metrics', 'ShowCpuTemp', ShowCpuTemp);
    ShowCpuPower := Ini.ReadBool('Metrics', 'ShowCpuPower', ShowCpuPower);
    ShowCpuUncorePower := Ini.ReadBool('Metrics', 'ShowCpuUncorePower', ShowCpuUncorePower);
    ShowCpuPerCore := Ini.ReadBool('Metrics', 'ShowCpuPerCore', ShowCpuPerCore);
    ShowRamUsed := Ini.ReadBool('Metrics', 'ShowRamUsed', ShowRamUsed);
    ShowRamTotal := Ini.ReadBool('Metrics', 'ShowRamTotal', ShowRamTotal);
    ShowSwapUsed := Ini.ReadBool('Metrics', 'ShowSwapUsed', ShowSwapUsed);
    ShowRamTemp := Ini.ReadBool('Metrics', 'ShowRamTemp', ShowRamTemp);

    ShowOsName := Ini.ReadBool('Extras', 'ShowOsName', ShowOsName);
    ShowKernel := Ini.ReadBool('Extras', 'ShowKernel', ShowKernel);
    ShowDesktopSession := Ini.ReadBool('Extras', 'ShowDesktopSession', ShowDesktopSession);
    ShowArch := Ini.ReadBool('Extras', 'ShowArch', ShowArch);
    ShowClientExe := Ini.ReadBool('Extras', 'ShowClientExe', ShowClientExe);
    ShowCpuName := Ini.ReadBool('Extras', 'ShowCpuName', ShowCpuName);
    ShowCpuGovernor := Ini.ReadBool('Extras', 'ShowCpuGovernor', ShowCpuGovernor);
    ShowPowerProfile := Ini.ReadBool('Extras', 'ShowPowerProfile', ShowPowerProfile);
    ShowWineVersion := Ini.ReadBool('Extras', 'ShowWineVersion', ShowWineVersion);
    ShowWineSync := Ini.ReadBool('Extras', 'ShowWineSync', ShowWineSync);
    ShowGameMode := Ini.ReadBool('Extras', 'ShowGameMode', ShowGameMode);
    ShowVkBasalt := Ini.ReadBool('Extras', 'ShowVkBasalt', ShowVkBasalt);
    ShowMedia := Ini.ReadBool('Extras', 'ShowMedia', ShowMedia);
    CustomExecLabel := Ini.ReadString('Extras', 'CustomExecLabel', CustomExecLabel);
    CustomExecCommand := Ini.ReadString('Extras', 'CustomExecCommand', CustomExecCommand);
  finally
    Ini.Free;
  end;

  if DesignerDoc.LoadFromFile(GetLayoutFilePath(AStateFile)) then
    UseDesignerLayout := True
  else
    SyncDesignerFromLegacy;
end;

procedure TMangoHudNextConfig.SaveToFile(const AStateFile: string);
var
  Dir: string;
  Ini: TIniFile;
  FS: TFormatSettings;
begin
  Dir := ExtractFileDir(AStateFile);
  if (Dir <> '') and (not DirectoryExists(Dir)) then
    ForceDirectories(Dir);

  FS := DefaultFormatSettings;
  FS.DecimalSeparator := '.';

  Ini := TIniFile.Create(AStateFile);
  try
    Ini.WriteString('Meta', 'ActivePreset', PresetToString(ActivePreset));
    Ini.WriteString('Meta', 'ActiveTheme', ActiveTheme);
    Ini.WriteBool('Meta', 'CustomYaml', CustomYaml);
    Ini.WriteString('Visual', 'CanvasResMode', CanvasResMode);
    Ini.WriteBool('Visual', 'DesignerPaletteVisible', DesignerPaletteVisible);
    Ini.WriteBool('Visual', 'PaletteGridMode', PaletteGridMode);
    Ini.WriteBool('Visual', 'DesignerInspectorVisible', DesignerInspectorVisible);
    Ini.WriteBool('Visual', 'DesignerAdvancedVisible', DesignerAdvancedVisible);
    Ini.WriteInteger('Visual', 'DesignerCanvasTextMode', DesignerCanvasTextMode);

    Ini.WriteString('Options', 'Font', Font);
    Ini.WriteInteger('Options', 'FontSize', FontSize);
    Ini.WriteString('Options', 'FpsLimit', FormatFloat('0.##', FpsLimit, FS));
    Ini.WriteString('Options', 'OutputMode', OutputMode);
    Ini.WriteBool('Options', 'NoDisplay', NoDisplay);
    Ini.WriteString('Options', 'CpuSensor', CpuSensor);
    Ini.WriteBool('Options', 'RememberFocus', RememberFocus);
    Ini.WriteString('Options', 'Blacklist', Blacklist.CommaText);

    Ini.WriteInteger('Visual', 'PositionX', PositionX);
    Ini.WriteInteger('Visual', 'PositionY', PositionY);
    Ini.WriteBool('Visual', 'WindowBackground', WindowBackground);
    Ini.WriteInteger('Visual', 'Padding', Padding);
    Ini.WriteInteger('Visual', 'ColGap', ColGap);
    Ini.WriteInteger('Visual', 'RowGap', RowGap);
    Ini.WriteBool('Visual', 'TrimBackground', TrimBackground);
    Ini.WriteBool('Visual', 'DebugCellBoxes', DebugCellBoxes);
    Ini.WriteBool('Visual', 'HorizontalLayout', HorizontalLayout);
    Ini.WriteBool('Visual', 'MultiWindow', MultiWindow);
    Ini.WriteBool('Visual', 'UseIcons', UseIcons);
    Ini.WriteString('Visual', 'ColorTheme', ColorThemeToString(ActiveColorTheme));
    Ini.WriteString('Visual', 'GpuColor', GpuColor);
    Ini.WriteString('Visual', 'CpuColor', CpuColor);
    Ini.WriteString('Visual', 'VramColor', VramColor);
    Ini.WriteString('Visual', 'RamColor', RamColor);
    Ini.WriteString('Visual', 'EngineColor', EngineColor);
    Ini.WriteString('Visual', 'TextColor', TextColor);

    Ini.WriteBool('Performance', 'ShowEngineName', ShowEngineName);
    Ini.WriteBool('Performance', 'ShowVulkanDriver', ShowVulkanDriver);
    Ini.WriteBool('Performance', 'ShowFps', ShowFps);
    Ini.WriteBool('Performance', 'ShowFrametime', ShowFrametime);
    Ini.WriteBool('Performance', 'ShowFrametimeMinMax', ShowFrametimeMinMax);
    Ini.WriteBool('Performance', 'ShowFrametimeGraph', ShowFrametimeGraph);
    Ini.WriteBool('Performance', 'ShowRefreshFps', ShowRefreshFps);
    Ini.WriteBool('Performance', 'ShowAppFps', ShowAppFps);
    Ini.WriteBool('Performance', 'ShowHudFps', ShowHudFps);
    Ini.WriteBool('Performance', 'ShowFrameCount', ShowFrameCount);
    Ini.WriteBool('Performance', 'ShowHdr', ShowHdr);
    Ini.WriteBool('Performance', 'ShowAntiLag', ShowAntiLag);
    Ini.WriteBool('Performance', 'ShowResolution', ShowResolution);

    Ini.WriteInteger('Metrics', 'GpuIndex', GpuIndex);
    Ini.WriteString('Metrics', 'GpuLabel', GpuLabel);
    Ini.WriteBool('Metrics', 'ShowGpuName', ShowGpuName);
    Ini.WriteBool('Metrics', 'ShowGpuLoad', ShowGpuLoad);
    Ini.WriteBool('Metrics', 'ShowGpuTemp', ShowGpuTemp);
    Ini.WriteBool('Metrics', 'ShowGpuJunctionTemp', ShowGpuJunctionTemp);
    Ini.WriteBool('Metrics', 'ShowGpuCoreClock', ShowGpuCoreClock);
    Ini.WriteBool('Metrics', 'ShowGpuPower', ShowGpuPower);
    Ini.WriteBool('Metrics', 'ShowGpuPowerLimit', ShowGpuPowerLimit);
    Ini.WriteBool('Metrics', 'ShowGpuVoltage', ShowGpuVoltage);
    Ini.WriteBool('Metrics', 'ShowGpuFan', ShowGpuFan);
    Ini.WriteBool('Metrics', 'ShowVramUsed', ShowVramUsed);
    Ini.WriteBool('Metrics', 'ShowVramTotal', ShowVramTotal);
    Ini.WriteBool('Metrics', 'ShowGttUsed', ShowGttUsed);
    Ini.WriteBool('Metrics', 'ShowVramClock', ShowVramClock);
    Ini.WriteBool('Metrics', 'ShowVramTemp', ShowVramTemp);
    Ini.WriteBool('Metrics', 'ShowProcessGpuLoad', ShowProcessGpuLoad);
    Ini.WriteBool('Metrics', 'ShowProcessVram', ShowProcessVram);

    Ini.WriteString('Metrics', 'CpuLabel', CpuLabel);
    Ini.WriteBool('Metrics', 'ShowCpuLoad', ShowCpuLoad);
    Ini.WriteBool('Metrics', 'ShowCpuMaxLoad', ShowCpuMaxLoad);
    Ini.WriteBool('Metrics', 'ShowCpuFreq', ShowCpuFreq);
    Ini.WriteBool('Metrics', 'ShowCpuTemp', ShowCpuTemp);
    Ini.WriteBool('Metrics', 'ShowCpuPower', ShowCpuPower);
    Ini.WriteBool('Metrics', 'ShowCpuUncorePower', ShowCpuUncorePower);
    Ini.WriteBool('Metrics', 'ShowCpuPerCore', ShowCpuPerCore);
    Ini.WriteBool('Metrics', 'ShowRamUsed', ShowRamUsed);
    Ini.WriteBool('Metrics', 'ShowRamTotal', ShowRamTotal);
    Ini.WriteBool('Metrics', 'ShowSwapUsed', ShowSwapUsed);
    Ini.WriteBool('Metrics', 'ShowRamTemp', ShowRamTemp);

    Ini.WriteBool('Extras', 'ShowOsName', ShowOsName);
    Ini.WriteBool('Extras', 'ShowKernel', ShowKernel);
    Ini.WriteBool('Extras', 'ShowDesktopSession', ShowDesktopSession);
    Ini.WriteBool('Extras', 'ShowArch', ShowArch);
    Ini.WriteBool('Extras', 'ShowClientExe', ShowClientExe);
    Ini.WriteBool('Extras', 'ShowCpuName', ShowCpuName);
    Ini.WriteBool('Extras', 'ShowCpuGovernor', ShowCpuGovernor);
    Ini.WriteBool('Extras', 'ShowPowerProfile', ShowPowerProfile);
    Ini.WriteBool('Extras', 'ShowWineVersion', ShowWineVersion);
    Ini.WriteBool('Extras', 'ShowWineSync', ShowWineSync);
    Ini.WriteBool('Extras', 'ShowGameMode', ShowGameMode);
    Ini.WriteBool('Extras', 'ShowVkBasalt', ShowVkBasalt);
    Ini.WriteBool('Extras', 'ShowMedia', ShowMedia);
    Ini.WriteString('Extras', 'CustomExecLabel', CustomExecLabel);
    Ini.WriteString('Extras', 'CustomExecCommand', CustomExecCommand);
  finally
    Ini.Free;
  end;

  if UseDesignerLayout and Assigned(DesignerDoc) and (DesignerDoc.WindowCount > 0) then
    DesignerDoc.SaveToFile(GetLayoutFilePath(AStateFile));
end;

function TMangoHudNextConfig.ResolveThemeHudYaml(out AHudYaml: string): Boolean;
var
  Reg: TMangoHudNextThemeRegistry;
  Theme: TMangoHudNextTheme;
  BuiltInDir, UserDir: string;
begin
  Result := False;
  AHudYaml := '';
  if (Trim(ActiveTheme) = '') or SameText(Trim(ActiveTheme), STOCK_THEME_ID) then Exit;

  BuiltInDir := Trim(ThemeBuiltInDir);
  if BuiltInDir = '' then
    BuiltInDir := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) +
      'data' + DirectorySeparator + 'mangohud-next' + DirectorySeparator + 'themes';

  UserDir := Trim(ThemeUserDir);
  if UserDir = '' then
    UserDir := TConfigManager.GetMangoHudNextUserThemesDir;

  Reg := TMangoHudNextThemeRegistry.Create;
  try
    Reg.ScanDirectories(BuiltInDir, UserDir);
    Theme := Reg.FindById(ActiveTheme);
    if Assigned(Theme) then
    begin
      AHudYaml := LoadThemeHudYaml(Theme.YamlPath);
      Result := Trim(AHudYaml) <> '';
    end;
  finally
    Reg.Free;
  end;
end;

function TMangoHudNextConfig.RecoverActiveThemeFromYaml(const AYamlFile: string): Boolean;
var
  Reg: TMangoHudNextThemeRegistry;
  Theme: TMangoHudNextTheme;
  BuiltInDir, UserDir, ActiveHud, ThemeHud: string;
  SL: TStringList;
  i: Integer;
begin
  // The state file is gone (e.g. Clear Configuration wipes it but not the
  // mangohud-next YAML) yet a YAML is active: if its hud section is
  // verbatim a known theme's, that theme is still the active one —
  // restore it instead of misreporting a manual custom-YAML edit.
  Result := False;
  if (AYamlFile = '') or (not FileExists(AYamlFile)) then Exit;

  BuiltInDir := Trim(ThemeBuiltInDir);
  if BuiltInDir = '' then
    BuiltInDir := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) +
      'data' + DirectorySeparator + 'mangohud-next' + DirectorySeparator + 'themes';

  UserDir := Trim(ThemeUserDir);
  if UserDir = '' then
    UserDir := TConfigManager.GetMangoHudNextUserThemesDir;

  SL := TStringList.Create;
  try
    try
      SL.LoadFromFile(AYamlFile);
      ActiveHud := Trim(ExtractMangoHudNextHudSection(SL.Text));
    except
      ActiveHud := '';
    end;
  finally
    SL.Free;
  end;
  if ActiveHud = '' then Exit;

  Reg := TMangoHudNextThemeRegistry.Create;
  try
    Reg.ScanDirectories(BuiltInDir, UserDir);
    for i := 0 to Reg.Count - 1 do
    begin
      Theme := Reg.GetTheme(i);
      if (Theme.YamlPath = '') or (not FileExists(Theme.YamlPath)) then Continue;
      ThemeHud := Trim(LoadThemeHudYaml(Theme.YamlPath));
      if (ThemeHud <> '') and (ThemeHud = ActiveHud) then
      begin
        ActiveTheme := Theme.Id;
        if Theme.IsEditable and DesignerDoc.LoadFromFile(Theme.LayoutPath) then
          UseDesignerLayout := True;
        Result := True;
        Break;
      end;
    end;
  finally
    Reg.Free;
  end;
end;

function TMangoHudNextConfig.ValidateActiveTheme: Boolean;
var
  DummyHud: string;
begin
  if Trim(ActiveTheme) = '' then Exit(True);
  Result := ResolveThemeHudYaml(DummyHud);
  if not Result then
    ActiveTheme := '';
end;

function TMangoHudNextConfig.GenerateYaml: string;
var
  SL: TStringList;
  ThemeHud: string;
  FS: TFormatSettings;
  GpuCol, CpuCol, VramCol, RamCol, EngCol, TxtCol, ValColSuffix: string;
  GpuText, CpuText: string;
  GpuIdxStr, OutMode, FontVal: string;
  i: Integer;
  BlackItem: string;

  procedure AddTableHeader(const AIndent: string);
  begin
    SL.Add(AIndent + 'table:');
    if Padding <> 0 then
      SL.Add(AIndent + '  padding: ' + IntToStr(Padding));
    if ColGap <> 8 then
      SL.Add(AIndent + '  col_gap: ' + IntToStr(ColGap));
    if RowGap <> -2 then
      SL.Add(AIndent + '  row_gap: ' + IntToStr(RowGap));
    if TrimBackground then
      SL.Add(AIndent + '  trim_background: true');
    if DebugCellBoxes then
      SL.Add(AIndent + '  debug_cell_boxes: true');
    SL.Add(AIndent + '  rows:');
  end;

  procedure AddRowCells(const AIndent: string; const ACells: array of string);
  var
    k: Integer;
    Line: string;
  begin
    if Length(ACells) = 0 then Exit;
    Line := AIndent + '- [ ';
    for k := 0 to High(ACells) do
    begin
      if k > 0 then Line := Line + ', ';
      Line := Line + ACells[k];
    end;
    Line := Line + ' ]';
    SL.Add(Line);
  end;

  procedure EmitPairRows(const AIndent, ALabel, AColor, AIcon: string; const AValues: array of string);
  var
    k: Integer;
    FirstCell: string;
  begin
    if Length(AValues) = 0 then Exit;
    if UseIcons and (AIcon <> '') then
      FirstCell := '{icon: ' + YamlQuote(AIcon) + ', color: "' + AColor + '"}'
    else
      FirstCell := '{text: ' + YamlQuote(ALabel) + ', color: "' + AColor + '"}';

    k := 0;
    while k < Length(AValues) do
    begin
      if k = 0 then
      begin
        if k + 1 < Length(AValues) then
          AddRowCells(AIndent, [FirstCell, AValues[k], AValues[k + 1]])
        else
          AddRowCells(AIndent, [FirstCell, AValues[k]]);
      end
      else
      begin
        if k + 1 < Length(AValues) then
          AddRowCells(AIndent, ['null', AValues[k], AValues[k + 1]])
        else
          AddRowCells(AIndent, ['null', AValues[k]]);
      end;
      Inc(k, 2);
    end;
  end;

  procedure AppendHardwareRows(const AIndent: string; var ARowCount: Integer);
  var
    Vals: array of string;
    Count: Integer;

    procedure PushVal(const V: string);
    begin
      SetLength(Vals, Count + 1);
      Vals[Count] := V;
      Inc(Count);
    end;
  begin
    // GPU
    SetLength(Vals, 0); Count := 0;
    if ShowGpuName then PushVal('{value: [GPU, ' + GpuIdxStr + ', NAME], color: "' + TxtCol + '"}');
    if ShowGpuLoad then PushVal('{value: [GPU, ' + GpuIdxStr + ', LOAD]' + ValColSuffix + '}');
    if ShowGpuTemp then PushVal('{value: [GPU, ' + GpuIdxStr + ', TEMP]' + ValColSuffix + '}');
    if ShowGpuJunctionTemp then PushVal('{value: [GPU, ' + GpuIdxStr + ', JUNCTION_TEMP]' + ValColSuffix + '}');
    if ShowGpuCoreClock then PushVal('{value: [GPU, ' + GpuIdxStr + ', CORE_CLOCK]' + ValColSuffix + '}');
    if ShowGpuPower then PushVal('{value: [GPU, ' + GpuIdxStr + ', POWER]' + ValColSuffix + '}');
    if ShowGpuPowerLimit then PushVal('{value: [GPU, ' + GpuIdxStr + ', POWER_LIMIT]' + ValColSuffix + '}');
    if ShowGpuVoltage then PushVal('{value: [GPU, ' + GpuIdxStr + ', VOLTAGE]' + ValColSuffix + '}');
    if ShowGpuFan then PushVal('{value: [GPU, ' + GpuIdxStr + ', FAN_SPEED]' + ValColSuffix + '}');
    if ShowProcessGpuLoad then PushVal('{value: [GPU, ' + GpuIdxStr + ', PROCESS_LOAD]' + ValColSuffix + '}');
    if Count > 0 then
    begin
      EmitPairRows(AIndent, GpuText, GpuCol, 'tachometer', Vals);
      Inc(ARowCount);
    end;

    // VRAM
    SetLength(Vals, 0); Count := 0;
    if ShowVramUsed and ShowVramTotal then
      PushVal('{format: "%.1f / %.1f", unit: GiB, values: [[GPU, ' + GpuIdxStr + ', VRAM_USED], [GPU, ' + GpuIdxStr + ', VRAM_TOTAL]]' + ValColSuffix + '}')
    else
    begin
      if ShowVramUsed then PushVal('{value: [GPU, ' + GpuIdxStr + ', VRAM_USED]' + ValColSuffix + '}');
      if ShowVramTotal then PushVal('{value: [GPU, ' + GpuIdxStr + ', VRAM_TOTAL]' + ValColSuffix + '}');
    end;
    if ShowGttUsed then PushVal('{value: [GPU, ' + GpuIdxStr + ', GTT_USED]' + ValColSuffix + '}');
    if ShowVramClock then PushVal('{value: [GPU, ' + GpuIdxStr + ', VRAM_CLOCK]' + ValColSuffix + '}');
    if ShowVramTemp then PushVal('{value: [GPU, ' + GpuIdxStr + ', VRAM_TEMP]' + ValColSuffix + '}');
    if ShowProcessVram then PushVal('{value: [GPU, ' + GpuIdxStr + ', PROCESS_VRAM_USED]' + ValColSuffix + '}');
    if Count > 0 then
    begin
      EmitPairRows(AIndent, 'VRAM', VramCol, 'microchip', Vals);
      Inc(ARowCount);
    end;

    // CPU
    SetLength(Vals, 0); Count := 0;
    if ShowCpuLoad then PushVal('{value: [CPU, LOAD]' + ValColSuffix + '}');
    if ShowCpuMaxLoad then PushVal('{value: [CPU, MAX_LOAD]' + ValColSuffix + '}');
    if ShowCpuFreq then PushVal('{value: [CPU, FREQ]' + ValColSuffix + '}');
    if ShowCpuTemp then PushVal('{value: [CPU, TEMP]' + ValColSuffix + '}');
    if ShowCpuPower then PushVal('{value: [CPU, POWER]' + ValColSuffix + '}');
    if ShowCpuUncorePower then PushVal('{value: [CPU, UNCORE_POWER]' + ValColSuffix + '}');
    if ShowCpuPerCore then
    begin
      PushVal('{value: [CPU, 0, LOAD]' + ValColSuffix + '}');
      PushVal('{value: [CPU, 1, LOAD]' + ValColSuffix + '}');
      PushVal('{value: [CPU, 2, LOAD]' + ValColSuffix + '}');
      PushVal('{value: [CPU, 3, LOAD]' + ValColSuffix + '}');
    end;
    if Count > 0 then
    begin
      EmitPairRows(AIndent, CpuText, CpuCol, 'cogs', Vals);
      Inc(ARowCount);
    end;

    // RAM
    SetLength(Vals, 0); Count := 0;
    if ShowRamUsed and ShowRamTotal then
      PushVal('{format: "%.1f / %.1f", unit: GiB, values: [[RAM, USED], [RAM, TOTAL]]' + ValColSuffix + '}')
    else
    begin
      if ShowRamUsed then PushVal('{value: [RAM, USED]' + ValColSuffix + '}');
      if ShowRamTotal then PushVal('{value: [RAM, TOTAL]' + ValColSuffix + '}');
    end;
    if ShowSwapUsed then PushVal('{value: [RAM, SWAP_USED]' + ValColSuffix + '}');
    if ShowRamTemp then PushVal('{value: [RAM, TEMP]' + ValColSuffix + '}');
    if Count > 0 then
    begin
      EmitPairRows(AIndent, 'RAM', RamCol, 'memory', Vals);
      Inc(ARowCount);
    end;
  end;

  procedure AppendPerfAndExtrasRows(const AIndent: string; var ARowCount: Integer);
  var
    FirstCell: string;
    PerfCells: array of string;
    Count: Integer;

    procedure PushPerf(const V: string);
    begin
      SetLength(PerfCells, Count + 1);
      PerfCells[Count] := V;
      Inc(Count);
    end;
  begin
    SetLength(PerfCells, 0); Count := 0;
    if ShowEngineName then
      FirstCell := '{value: ENGINE_NAME, color: "' + EngCol + '"}'
    else
      FirstCell := '{text: "FPS", color: "' + EngCol + '"}';

    if ShowFps then PushPerf('{value: FPS' + ValColSuffix + '}');
    if ShowFrametime then PushPerf('{value: FRAMETIME' + ValColSuffix + '}');
    if ShowFrametimeMinMax then
    begin
      PushPerf('{value: FRAMETIME_MIN, precision: 2' + ValColSuffix + '}');
      PushPerf('{value: FRAMETIME_MAX, precision: 2' + ValColSuffix + '}');
    end;
    if ShowVulkanDriver then PushPerf('{value: VULKAN_DRIVER' + ValColSuffix + '}');
    if ShowRefreshFps then PushPerf('{value: REFRESH_FPS' + ValColSuffix + '}');
    if ShowAppFps then PushPerf('{value: APP_FPS' + ValColSuffix + '}');
    if ShowHudFps then PushPerf('{value: HUD_FPS' + ValColSuffix + '}');
    if ShowFrameCount then PushPerf('{value: FRAME_COUNT' + ValColSuffix + '}');
    if ShowHdr then PushPerf('{value: HDR' + ValColSuffix + '}');
    if ShowAntiLag then PushPerf('{value: ANTI_LAG' + ValColSuffix + '}');
    if ShowResolution then PushPerf('{value: RESOLUTION' + ValColSuffix + '}');

    if Count > 0 then
    begin
      EmitPairRows(AIndent, IfThen(ShowEngineName, 'ENGINE', 'FPS'), EngCol, '', PerfCells);
      // Replace first cell on the first emitted line with ENGINE_NAME value if requested
      if ShowEngineName and (SL.Count > 0) then
        SL[SL.Count - ((Count + 1) div 2)] := StringReplace(
          SL[SL.Count - ((Count + 1) div 2)],
          '{text: "ENGINE", color: "' + EngCol + '"}',
          FirstCell,
          []
        );
      Inc(ARowCount);
    end
    else if ShowEngineName then
    begin
      AddRowCells(AIndent, [FirstCell]);
      Inc(ARowCount);
    end;

    if ShowFrametimeGraph then
    begin
      AddRowCells(AIndent, ['{graph: FRAMETIMES, colspan: 3}']);
      Inc(ARowCount);
    end;

    // Extras / System
    if ShowOsName then begin AddRowCells(AIndent, ['{text: "OS", color: "' + TxtCol + '"}', '{value: OS_NAME, colspan: 2' + ValColSuffix + '}']); Inc(ARowCount); end;
    if ShowKernel then begin AddRowCells(AIndent, ['{text: "Kernel", color: "' + TxtCol + '"}', '{value: KERNEL, colspan: 2' + ValColSuffix + '}']); Inc(ARowCount); end;
    if ShowDesktopSession then begin AddRowCells(AIndent, ['{text: "Session", color: "' + TxtCol + '"}', '{value: DESKTOP_SESSION, colspan: 2' + ValColSuffix + '}']); Inc(ARowCount); end;
    if ShowArch then begin AddRowCells(AIndent, ['{text: "Arch", color: "' + TxtCol + '"}', '{value: ARCH, colspan: 2' + ValColSuffix + '}']); Inc(ARowCount); end;
    if ShowClientExe then begin AddRowCells(AIndent, ['{text: "Exe", color: "' + TxtCol + '"}', '{value: CLIENT_EXE, colspan: 2' + ValColSuffix + '}']); Inc(ARowCount); end;
    if ShowCpuName then begin AddRowCells(AIndent, ['{text: "CPU Model", color: "' + CpuCol + '"}', '{value: CPU_NAME, colspan: 2' + ValColSuffix + '}']); Inc(ARowCount); end;
    if ShowCpuGovernor then begin AddRowCells(AIndent, ['{text: "Governor", color: "' + CpuCol + '"}', '{value: CPU_GOVERNOR, colspan: 2' + ValColSuffix + '}']); Inc(ARowCount); end;
    if ShowPowerProfile then begin AddRowCells(AIndent, ['{text: "Power", color: "' + TxtCol + '"}', '{value: POWER_PROFILE, colspan: 2' + ValColSuffix + '}']); Inc(ARowCount); end;
    if ShowWineVersion then begin AddRowCells(AIndent, ['{text: "Wine", color: "' + TxtCol + '"}', '{value: WINE_VERSION, colspan: 2' + ValColSuffix + '}']); Inc(ARowCount); end;
    if ShowWineSync then begin AddRowCells(AIndent, ['{text: "WineSync", color: "' + TxtCol + '"}', '{value: WINESYNC, colspan: 2' + ValColSuffix + '}']); Inc(ARowCount); end;
    if ShowGameMode then begin AddRowCells(AIndent, ['{text: "GameMode", color: "' + TxtCol + '"}', '{value: GAMEMODE, colspan: 2' + ValColSuffix + '}']); Inc(ARowCount); end;
    if ShowVkBasalt then begin AddRowCells(AIndent, ['{text: "vkBasalt", color: "' + TxtCol + '"}', '{value: VKBASALT, colspan: 2' + ValColSuffix + '}']); Inc(ARowCount); end;
    if ShowMedia then begin AddRowCells(AIndent, ['{text: "Media", color: "' + TxtCol + '"}', '{value: MEDIA_TITLE, colspan: 2' + ValColSuffix + '}']); Inc(ARowCount); end;
    if Trim(CustomExecCommand) <> '' then
    begin
      AddRowCells(AIndent, [
        '{text: ' + YamlQuote(IfThen(Trim(CustomExecLabel) <> '', CustomExecLabel, 'Exec')) + ', color: "' + TxtCol + '"}',
        '{exec: ' + YamlQuote(CustomExecCommand) + ', colspan: 2' + ValColSuffix + '}'
      ]);
      Inc(ARowCount);
    end;
  end;

  procedure AppendHorizontalRow(const AIndent: string; var ARowCount: Integer);
  var
    Cells: array of string;
    Count: Integer;

    procedure PushCell(const C: string);
    begin
      SetLength(Cells, Count + 1);
      Cells[Count] := C;
      Inc(Count);
    end;
  begin
    SetLength(Cells, 0); Count := 0;
    if ShowGpuLoad or ShowGpuTemp then
    begin
      PushCell('{text: ' + YamlQuote(GpuText) + ', color: "' + GpuCol + '"}');
      if ShowGpuLoad then PushCell('{value: [GPU, ' + GpuIdxStr + ', LOAD]' + ValColSuffix + '}');
      if ShowGpuTemp then PushCell('{value: [GPU, ' + GpuIdxStr + ', TEMP], separator: "|"' + ValColSuffix + '}');
    end;
    if ShowCpuLoad or ShowCpuTemp then
    begin
      PushCell('{text: ' + YamlQuote(CpuText) + ', color: "' + CpuCol + '"}');
      if ShowCpuLoad then PushCell('{value: [CPU, LOAD]' + ValColSuffix + '}');
      if ShowCpuTemp then PushCell('{value: [CPU, TEMP], separator: "|"' + ValColSuffix + '}');
    end;
    if ShowEngineName then
      PushCell('{value: ENGINE_NAME, color: "' + EngCol + '"}');
    if ShowFps then
      PushCell('{value: FPS' + ValColSuffix + '}');
    if ShowFrametime then
      PushCell('{value: FRAMETIME' + ValColSuffix + '}');
    if Count > 0 then
    begin
      AddRowCells(AIndent, Cells);
      Inc(ARowCount);
    end;
  end;

var
  RowCount, Win2Rows: Integer;
begin
  FS := DefaultFormatSettings;
  FS.DecimalSeparator := '.';

  GpuCol := SanitizeHexColor(GpuColor, '2e9762');
  CpuCol := SanitizeHexColor(CpuColor, '2e97cb');
  VramCol := SanitizeHexColor(VramColor, 'ad64c1');
  RamCol := SanitizeHexColor(RamColor, 'c26693');
  EngCol := SanitizeHexColor(EngineColor, 'eb5b5b');
  TxtCol := SanitizeHexColor(TextColor, 'ffffff');
  if TxtCol <> 'ffffff' then
    ValColSuffix := ', color: "' + TxtCol + '"'
  else
    ValColSuffix := '';
  GpuText := Trim(GpuLabel);
  if GpuText = '' then GpuText := 'GPU';
  CpuText := Trim(CpuLabel);
  if CpuText = '' then CpuText := 'CPU';
  if GpuIndex < 0 then GpuIdxStr := '0' else GpuIdxStr := IntToStr(GpuIndex);

  OutMode := LowerCase(Trim(OutputMode));
  if (OutMode <> 'app') and (OutMode <> 'layer') and (OutMode <> 'inject') then
    OutMode := 'app';

  FontVal := Trim(Font);
  if FontVal = '' then FontVal := 'default';

  SL := TStringList.Create;
  try
    SL.Add('# Generated by GOverlay for MangoHud Next');
    SL.Add('options:');
    if FontVal = 'default' then
      SL.Add('  font: default')
    else
      SL.Add('  font: ' + YamlQuote(FontVal));
    SL.Add('  font_size: ' + IntToStr(FontSize));
    SL.Add('  fps_limit: ' + FormatFloat('0.0#', FpsLimit, FS));
    SL.Add('  output: ' + OutMode);
    if NoDisplay then
      SL.Add('  no_display: true');
    if Trim(CpuSensor) <> '' then
      SL.Add('  cpu_sensor: ' + YamlQuote(Trim(CpuSensor)));
    if RememberFocus then
      SL.Add('  remember_focus: true');

    if Blacklist.Count > 0 then
    begin
      SL.Add('  blacklist:');
      for i := 0 to Blacklist.Count - 1 do
      begin
        BlackItem := Trim(Blacklist[i]);
        if BlackItem <> '' then
          SL.Add('    - ' + YamlQuote(BlackItem));
      end;
    end;

    SL.Add('');
    if (Trim(ActiveTheme) <> '') and (not SameText(Trim(ActiveTheme), STOCK_THEME_ID)) and
       (not ActiveThemeIsEditable) and ResolveThemeHudYaml(ThemeHud) then
    begin
      SL.Add(ThemeHud);
      Result := SL.Text;
      Exit;
    end;
    if (Trim(ActiveTheme) <> '') and (not SameText(Trim(ActiveTheme), STOCK_THEME_ID)) and
       (not ActiveThemeIsEditable) then
      ActiveTheme := '';

    if UseDesignerLayout and Assigned(DesignerDoc) and (DesignerDoc.WindowCount > 0) then
    begin
      SL.Add(DesignerDoc.CompileHudYaml(GpuIndex, TextColor, FontSize));
      Result := SL.Text;
      Exit;
    end;

    SL.Add('hud:');
    SL.Add('  windows:');
    SL.Add('    - position: [' + IntToStr(PositionX) + ', ' + IntToStr(PositionY) + ']');
    SL.Add('      background: ' + LowerCase(BoolToStr(WindowBackground, True)));
    AddTableHeader('      ');

    RowCount := 0;
    if MultiWindow then
    begin
      AppendPerfAndExtrasRows('          ', RowCount);
      if RowCount = 0 then
        AddRowCells('          ', ['{text: "MangoHud Next"}']);

      SL.Add('    - position: [' + IntToStr(PositionX) + ', ' + IntToStr(PositionY + 150) + ']');
      SL.Add('      background: ' + LowerCase(BoolToStr(WindowBackground, True)));
      AddTableHeader('      ');
      Win2Rows := 0;
      AppendHardwareRows('          ', Win2Rows);
      if Win2Rows = 0 then
        AddRowCells('          ', ['{text: "Hardware"}']);
    end
    else if HorizontalLayout then
    begin
      AppendHorizontalRow('          ', RowCount);
      if RowCount = 0 then
        AddRowCells('          ', ['{text: "MangoHud Next"}']);
    end
    else
    begin
      AppendHardwareRows('          ', RowCount);
      AppendPerfAndExtrasRows('          ', RowCount);
      if RowCount = 0 then
        AddRowCells('          ', ['{text: "MangoHud Next"}']);
    end;

    Result := SL.Text;
  finally
    SL.Free;
  end;
end;

function TMangoHudNextConfig.WriteYamlFile(const AYamlFile: string; AForce: Boolean): Boolean;
begin
  if CustomYaml and (not AForce) then
    Exit(False);
  Result := WriteRawYamlFile(AYamlFile, GenerateYaml);
end;

function TMangoHudNextConfig.WriteRawYamlFile(const AYamlFile, ARawYaml: string): Boolean;
var
  Dir: string;
  SL: TStringList;
begin
  Result := False;
  if Trim(AYamlFile) = '' then Exit;
  Dir := ExtractFileDir(AYamlFile);
  if (Dir <> '') and (not DirectoryExists(Dir)) then
    ForceDirectories(Dir);

  SL := TStringList.Create;
  try
    SL.Text := ARawYaml;
    // In-place write (truncate existing inode) instead of delete+rename:
    // replacing the file would break mangohud-next's inotify file watch,
    // so a running preview would never hot-reload the new YAML.
    SL.SaveToFile(AYamlFile);
    Result := FileExists(AYamlFile);
  finally
    SL.Free;
  end;
end;

end.
