unit overlay_utils;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Math, StdCtrls, Graphics, Types, FileUtil, StrUtils, process, LCLType,
  systemdetector, apputils;

var
  FONTS: TStringList;                   // Available system fonts cache

function GetUserConfigDir(): String;
function GetMangoHudConfigDir(): String;
function GetVkBasaltConfigDir(): String;
function GetVkPostConfigDir(): String;
function GetVkSumiConfigDir(): String;
function GetGOverlayConfigDir(): String;
function GetGOverlayDataDir(): String;
function GetGOverlayCacheDir(): String;
function GetEnvironmentDConfigDir(): String;
function VirtualKeyToX11KeySymName(AKey: Word): String;
function ResolveCapturedKeySym(const ANativeSymName: String; AKey: Word; AShiftPressed: Boolean = False): String;

function IsMangoHudGloballyEnabled(AUseNext: Boolean = False): Boolean;
procedure EnableMangoHudGlobally(AUseNext: Boolean = False);
procedure DisableMangoHudGlobally();

function LoadFont(const Parametro: string; out Valor: TStringList): Boolean;
function GetStandardFontDirectories: TStringList;
procedure ListarFontesNoDiretorio(ComboBox: TComboBox);
procedure ListFontDirectories(out Dirs: TStringList);

procedure GetNetworkInterfaces(ComboBox: TComboBox);

type
  { TWeightedProgressMapper - maps arbitrary per-step raw percentages (0..100)
    into contiguous, weighted, strictly monotonic global slices across 0..MaxPercent }
  TWeightedProgressMapper = class(TObject)
  private
    FWeights: array of Integer;
    FSliceStarts: array of Integer;
    FSliceEnds: array of Integer;
    FStepCount: Integer;
    FCurrentStep: Integer;
    FLastPercent: Integer;
    FMaxPercent: Integer;
    FActive: Boolean;
    function GetSliceStart(AIndex: Integer): Integer;
    function GetSliceEnd(AIndex: Integer): Integer;
  public
    constructor Create;
    procedure Init(const AWeights: array of Integer; AMaxPercent: Integer = 98);
    procedure BeginStep(AStepIndex: Integer);
    function MapProgress(ARawPercent: Integer): Integer;
    function CompleteStep: Integer;
    function FormatStatus(const AStatus: string): string;
    procedure Deactivate;
    property Active: Boolean read FActive;
    property StepCount: Integer read FStepCount;
    property CurrentStep: Integer read FCurrentStep;
    property LastPercent: Integer read FLastPercent;
    property SliceStart[AIndex: Integer]: Integer read GetSliceStart;
    property SliceEnd[AIndex: Integer]: Integer read GetSliceEnd;
  end;

implementation

function c_getenv(name: PChar): PChar; cdecl; external 'c' name 'getenv';

function GetLiveEnv(const AName: string): String;
var
  Val: PChar;
begin
  Val := c_getenv(PChar(AName));
  if Val <> nil then
    Result := string(Val)
  else
    Result := '';
end;

function GetUserConfigDir(): String;
var
  UserConfig: String;
begin
  UserConfig := GetLiveEnv('XDG_CONFIG_HOME');
  if UserConfig = '' then
    UserConfig := GetUserDir + '.config';
  Result := UserConfig;
end;

function ResolveSharedHostConfigDir(const SubDir: String): String;
var
  ConfigHome: String;
begin
  ConfigHome := GetLiveEnv('HOST_XDG_CONFIG_HOME');
  if ConfigHome = '' then
    ConfigHome := GetLiveEnv('XDG_CONFIG_HOME');
  if ConfigHome = '' then
    ConfigHome := GetUserDir + '.config';
  Result := IncludeTrailingPathDelimiter(ConfigHome) + SubDir;
end;

function GetMangoHudConfigDir(): String;
begin
  Result := ResolveSharedHostConfigDir('MangoHud');
end;

function GetVkBasaltConfigDir(): String;
begin
  Result := ResolveSharedHostConfigDir('vkBasalt');
end;

function GetVkPostConfigDir(): String;
begin
  Result := ResolveSharedHostConfigDir('vkPost');
end;

// Function to get vkSumi config directory with proper XDG support
function GetVkSumiConfigDir(): String;
begin
  Result := ResolveSharedHostConfigDir('vkSumi');
end;

function GetGOverlayConfigDir(): String;
var
  ConfigHome: String;
begin
  ConfigHome := GetLiveEnv('HOST_XDG_CONFIG_HOME');
  if ConfigHome = '' then
    ConfigHome := GetLiveEnv('XDG_CONFIG_HOME');
  if ConfigHome = '' then
    ConfigHome := GetUserDir + '.config';
  Result := IncludeTrailingPathDelimiter(ConfigHome) + 'goverlay';
end;

function GetGOverlayDataDir(): String;
var
  DataHome: String;
begin
  DataHome := GetLiveEnv('HOST_XDG_DATA_HOME');
  if DataHome = '' then
    DataHome := GetLiveEnv('XDG_DATA_HOME');
  if DataHome = '' then
    DataHome := GetUserDir + '.local/share';
  Result := IncludeTrailingPathDelimiter(DataHome) + 'goverlay';
end;

function GetGOverlayCacheDir(): String;
var
  CacheHome: String;
begin
  CacheHome := GetLiveEnv('HOST_XDG_CACHE_HOME');
  if CacheHome = '' then
    CacheHome := GetLiveEnv('XDG_CACHE_HOME');
  if CacheHome = '' then
    CacheHome := GetUserDir + '.cache';
  Result := IncludeTrailingPathDelimiter(CacheHome) + 'goverlay';
end;

function GetEnvironmentDConfigDir(): String;
var
  ConfigHome: String;
begin
  ConfigHome := GetEnvironmentVariable('HOST_XDG_CONFIG_HOME');
  if ConfigHome = '' then
    ConfigHome := GetEnvironmentVariable('XDG_CONFIG_HOME');
  if ConfigHome = '' then
    ConfigHome := GetUserDir + '.config';
  Result := IncludeTrailingPathDelimiter(ConfigHome) + 'environment.d';
end;

function IsMangoHudGloballyEnabled(AUseNext: Boolean = False): Boolean;
var
  ConfigFile, TargetLine: String;
  FileContent: TStringList;
  i: Integer;
begin
  Result := False;
  if AUseNext then
    TargetLine := 'MANGOHUD_NEXT=1'
  else
    TargetLine := 'MANGOHUD=1';
  ConfigFile := IncludeTrailingPathDelimiter(GetEnvironmentDConfigDir()) + 'mangohud.conf';
  if not FileExists(ConfigFile) then
    Exit;
  FileContent := TStringList.Create;
  try
    try
      FileContent.LoadFromFile(ConfigFile);
      for i := 0 to FileContent.Count - 1 do
      begin
        if Trim(FileContent[i]) = TargetLine then
        begin
          Result := True;
          Break;
        end;
      end;
    except
      Result := False;
    end;
  finally
    FileContent.Free;
  end;
end;

procedure EnableMangoHudGlobally(AUseNext: Boolean = False);
var
  ConfigDir, ConfigFile: String;
  FileContent: TStringList;
begin
  ConfigDir := GetEnvironmentDConfigDir();
  ConfigFile := IncludeTrailingPathDelimiter(ConfigDir) + 'mangohud.conf';
  if not DirectoryExists(ConfigDir) then
    ForceDirectories(ConfigDir);
  FileContent := TStringList.Create;
  try
    if AUseNext then
      FileContent.Add('MANGOHUD_NEXT=1')
    else
      FileContent.Add('MANGOHUD=1');
    FileContent.SaveToFile(ConfigFile);
  finally
    FileContent.Free;
  end;
end;

procedure DisableMangoHudGlobally();
var
  ConfigFile: String;
begin
  ConfigFile := IncludeTrailingPathDelimiter(GetEnvironmentDConfigDir()) + 'mangohud.conf';
  if FileExists(ConfigFile) then
    DeleteFile(ConfigFile);
end;

function LoadFont(const Parametro: string; out Valor: TStringList): Boolean;
const
  BUF_SIZE = 2048;
var
  Process: TProcess;
  Output: TStream;
  BytesRead: longint;
  Buffer: array[1..BUF_SIZE] of byte;
  TempList: TStringList;
begin
  if Assigned(Valor) then
    FreeAndNil(Valor);

  Process := TProcess.Create(nil);
  Output := TMemoryStream.Create;
  Valor := TStringList.Create;
  Valor.Sorted := True;
  Valor.Duplicates := dupIgnore;

  Process.Executable := FindDefaultExecutablePath('sh');
  Process.Parameters.Add('-c');
  Process.Parameters.Add('fc-list -f "%{file}\n" :lang=en:fontformat=TrueType');
  Process.Options := [poUsePipes];
  Process.Execute;

  repeat
    BytesRead := Process.Output.Read(Buffer, BUF_SIZE);
    Output.Write(Buffer, BytesRead);
  until BytesRead = 0;

  Process.Free;

  TempList := TStringList.Create;
  try
    Output.Position := 0;
    TempList.LoadFromStream(Output);
    Valor.Text := StringReplace(TempList.Text, '\n', LineEnding, [rfReplaceAll, rfIgnoreCase]);
  finally
    TempList.Free;
  end;

  Output.Free;
  Result := Valor.Text <> '';
end;

function GetStandardFontDirectories: TStringList;
var
  Dir: String;
  i: Integer;
begin
  Result := TStringList.Create;
  Result.Duplicates := dupIgnore;
  Result.Sorted := True;

  Result.Add('/usr/share/fonts');
  Result.Add('/usr/local/share/fonts');
  Result.Add(GetUserConfigDir + '/../.local/share/fonts');
  Result.Add(GetUserConfigDir + '/../.fonts');
  Result.Add('/run/current-system/sw/share/fonts');
  Result.Add(GetEnvironmentVariable('HOME') + '/.nix-profile/share/fonts');
  Result.Add('/var/lib/flatpak/exports/share/fonts');
  Result.Add(GetUserConfigDir + '/../.local/share/flatpak/exports/share/fonts');

  for i := Result.Count - 1 downto 0 do
  begin
    if not DirectoryExists(Result[i]) then
      Result.Delete(i);
  end;
end;

procedure ListarFontesNoDiretorio(ComboBox: TComboBox);
var
  Arquivos, AllFonts, FontDirs: TStringList;
  Arquivo, FontDir: String;
begin
  AllFonts := TStringList.Create;
  AllFonts.Duplicates := dupIgnore;
  AllFonts.Sorted := True;

  if LoadFont('fonts', FONTS) then
  begin
    for Arquivo in FONTS do
      AllFonts.Add(Arquivo);
  end
  else
  begin
    FontDirs := GetStandardFontDirectories;
    try
      for FontDir in FontDirs do
      begin
        if DirectoryExists(FontDir) then
        begin
          Arquivos := FindAllFiles(FontDir, '*.ttf', True);
          try
            for Arquivo in Arquivos do
              AllFonts.Add(Arquivo);
          finally
            Arquivos.Free;
          end;
        end;
      end;
    finally
      FontDirs.Free;
    end;
  end;

  try
    for Arquivo in AllFonts do
    begin
      ComboBox.Items.Add(ExtractFileName(Arquivo));
    end;
  finally
    AllFonts.Free;
  end;
end;

procedure ListFontDirectories(out Dirs: TStringList);
var
  FontDirs: TStringList;
  Arquivo, FontDir: String;
begin
  if LoadFont('fonts', FONTS) then
  begin
    for Arquivo in FONTS do
    begin
      Dirs.Add(ExtractFileDir(Arquivo));
    end;
  end
  else
  begin
    FontDirs := GetStandardFontDirectories;
    try
      for FontDir in FontDirs do
      begin
        if DirectoryExists(FontDir) then
          Dirs.Add(FontDir);
      end;
    finally
      FontDirs.Free;
    end;
  end;
end;

function VirtualKeyToX11KeySymName(AKey: Word): String;
begin
  Result := '';
  if (AKey >= VK_A) and (AKey <= VK_Z) then
    Result := Chr(AKey)
  else if (AKey >= VK_0) and (AKey <= VK_9) then
    Result := Chr(AKey)
  else if (AKey >= VK_NUMPAD0) and (AKey <= VK_NUMPAD9) then
    Result := 'KP_' + IntToStr(AKey - VK_NUMPAD0)
  else if (AKey >= VK_F1) and (AKey <= VK_F24) then
    Result := 'F' + IntToStr(AKey - VK_F1 + 1)
  else
  begin
    case AKey of
      VK_BACK:       Result := 'BackSpace';
      VK_TAB:        Result := 'Tab';
      VK_RETURN:     Result := 'Return';
      VK_PAUSE:      Result := 'Pause';
      VK_SPACE:      Result := 'space';
      VK_PRIOR:      Result := 'Page_Up';
      VK_NEXT:       Result := 'Page_Down';
      VK_END:        Result := 'End';
      VK_HOME:       Result := 'Home';
      VK_LEFT:       Result := 'Left';
      VK_UP:         Result := 'Up';
      VK_RIGHT:      Result := 'Right';
      VK_DOWN:       Result := 'Down';
      VK_SNAPSHOT:   Result := 'Print';
      VK_INSERT:     Result := 'Insert';
      VK_DELETE:     Result := 'Delete';
      VK_MULTIPLY:   Result := 'KP_Multiply';
      VK_ADD:        Result := 'KP_Add';
      VK_SUBTRACT:   Result := 'KP_Subtract';
      VK_DECIMAL:    Result := 'KP_Decimal';
      VK_DIVIDE:     Result := 'KP_Divide';
      VK_SCROLL:     Result := 'Scroll_Lock';
      VK_OEM_1:      Result := 'semicolon';
      VK_OEM_PLUS:   Result := 'equal';
      VK_OEM_COMMA:  Result := 'comma';
      VK_OEM_MINUS:  Result := 'minus';
      VK_OEM_PERIOD: Result := 'period';
      VK_OEM_2:      Result := 'slash';
      VK_OEM_3:      Result := 'grave';
      VK_OEM_4:      Result := 'bracketleft';
      VK_OEM_5:      Result := 'backslash';
      VK_OEM_6:      Result := 'bracketright';
      VK_OEM_7:      Result := 'apostrophe';
    end;
  end;
end;

function ResolveCapturedKeySym(const ANativeSymName: String; AKey: Word; AShiftPressed: Boolean = False): String;
begin
  Result := Trim(ANativeSymName);
  if (Result = 'NoSymbol') or (Result = 'Escape') then
    Result := '';
  if Result = '' then
    Result := VirtualKeyToX11KeySymName(AKey);
  if (Length(Result) = 1) and
     (((Result[1] >= 'a') and (Result[1] <= 'z')) or
      ((Result[1] >= 'A') and (Result[1] <= 'Z'))) then
  begin
    if AShiftPressed then
      Result := UpperCase(Result)
    else
      Result := LowerCase(Result);
  end;
end;

procedure GetNetworkInterfaces(ComboBox: TComboBox);
var
  Interfaces: TStringList;
  i: Integer;
begin
  ComboBox.Items.Clear;
  Interfaces := systemdetector.GetNetworkInterfaces;
  try
    for i := 0 to Interfaces.Count - 1 do
      ComboBox.Items.Add(Interfaces[i]);
  finally
    Interfaces.Free;
  end;
end;

{ TWeightedProgressMapper }

constructor TWeightedProgressMapper.Create;
begin
  inherited Create;
  FStepCount := 0;
  FCurrentStep := -1;
  FLastPercent := 0;
  FMaxPercent := 98;
  FActive := False;
end;

function TWeightedProgressMapper.GetSliceStart(AIndex: Integer): Integer;
begin
  if (AIndex >= 0) and (AIndex < FStepCount) then
    Result := FSliceStarts[AIndex]
  else
    Result := 0;
end;

function TWeightedProgressMapper.GetSliceEnd(AIndex: Integer): Integer;
begin
  if (AIndex >= 0) and (AIndex < FStepCount) then
    Result := FSliceEnds[AIndex]
  else
    Result := 0;
end;

procedure TWeightedProgressMapper.Init(const AWeights: array of Integer; AMaxPercent: Integer = 98);
var
  N, i, TotalWeight, CumWeight: Integer;
begin
  N := Length(AWeights);
  if N = 0 then
  begin
    SetLength(FWeights, 0);
    SetLength(FSliceStarts, 0);
    SetLength(FSliceEnds, 0);
    FStepCount := 0;
    FCurrentStep := -1;
    FLastPercent := 0;
    FActive := False;
    Exit;
  end;

  FMaxPercent := Max(1, Min(100, AMaxPercent));
  SetLength(FWeights, N);
  SetLength(FSliceStarts, N);
  SetLength(FSliceEnds, N);

  TotalWeight := 0;
  for i := 0 to N - 1 do
  begin
    if AWeights[i] <= 0 then
      FWeights[i] := 1
    else
      FWeights[i] := AWeights[i];
    TotalWeight := TotalWeight + FWeights[i];
  end;

  CumWeight := 0;
  for i := 0 to N - 1 do
  begin
    if i = 0 then
      FSliceStarts[i] := 0
    else
      FSliceStarts[i] := FSliceEnds[i - 1];

    CumWeight := CumWeight + FWeights[i];
    if i = N - 1 then
      FSliceEnds[i] := FMaxPercent
    else
      FSliceEnds[i] := Round((CumWeight / TotalWeight) * FMaxPercent);
  end;

  FStepCount := N;
  FCurrentStep := -1;
  FLastPercent := 0;
  FActive := True;
end;

procedure TWeightedProgressMapper.BeginStep(AStepIndex: Integer);
begin
  if (not FActive) or (FStepCount <= 0) then Exit;
  FCurrentStep := Max(0, Min(FStepCount - 1, AStepIndex));
  FLastPercent := Max(FLastPercent, FSliceStarts[FCurrentStep]);
end;

function TWeightedProgressMapper.MapProgress(ARawPercent: Integer): Integer;
var
  ClampedRaw, Mapped: Integer;
begin
  ClampedRaw := Max(0, Min(100, ARawPercent));
  if (not FActive) or (FCurrentStep < 0) or (FCurrentStep >= FStepCount) then
  begin
    FLastPercent := Max(FLastPercent, ClampedRaw);
    Result := FLastPercent;
    Exit;
  end;

  Mapped := FSliceStarts[FCurrentStep] +
    Round((ClampedRaw / 100.0) * (FSliceEnds[FCurrentStep] - FSliceStarts[FCurrentStep]));
  Mapped := Max(FLastPercent, Min(FSliceEnds[FCurrentStep], Mapped));
  FLastPercent := Mapped;
  Result := FLastPercent;
end;

function TWeightedProgressMapper.CompleteStep: Integer;
begin
  if FActive and (FCurrentStep >= 0) and (FCurrentStep < FStepCount) then
    FLastPercent := Max(FLastPercent, FSliceEnds[FCurrentStep]);
  Result := FLastPercent;
end;

function TWeightedProgressMapper.FormatStatus(const AStatus: string): string;
begin
  if FActive and (FStepCount > 0) and (FCurrentStep >= 0) then
    Result := '(' + IntToStr(FCurrentStep + 1) + '/' + IntToStr(FStepCount) + ') ' + AStatus
  else
    Result := AStatus;
end;

procedure TWeightedProgressMapper.Deactivate;
begin
  FActive := False;
end;

initialization
  FONTS := nil;

finalization
  if Assigned(FONTS) then
    FreeAndNil(FONTS);

end.
