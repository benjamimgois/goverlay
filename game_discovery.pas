unit game_discovery;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, StrUtils, BaseUnix, fpjson, jsonparser;

type
  TGameKind = (gkSteam, gkNonSteam);
  TGameSource = (gsSteam, gsSteamShortcut, gsHeroic, gsFaugus, gsLocal);

  TGameDiscoveryItem = record
    Kind:          TGameKind;
    Source:        TGameSource;
    Name:          string;
    AppID:         string;
    InstallDir:    string;
    LibPath:       string;
    SubPath:       string;
    IsAppImage:    Boolean;
    IsNativeLinux: Boolean;
    CoverPath:     string;
    // Heroic appName referenced by a Steam shortcut's LaunchOptions
    // (heroic://launch?appName=<id>), when present.
    HeroicAppName: string;
    // True when this shortcut was linked to a discovered Heroic game and its
    // duplicate Games tab card must be suppressed.
    LinkedToHeroic: Boolean;
  end;

  TGameDiscoveryArray = array of TGameDiscoveryItem;
  TAppImageNameNormalizer = function(const AFileName: string): string;

// Normalize a directory path for cross-source deduplication.
function NormalizeDiscoveryPath(const APath: string): string;

// Return True if AGames already contains a non-Steam item matching ASubPath.
function HasDiscoveredPath(const AGames: TGameDiscoveryArray; const ASubPath: string): Boolean;

// Append AItem to AGames when its normalized SubPath is not already present (for non-Steam).
function AddDiscoveredGameUnique(var AGames: TGameDiscoveryArray; const AItem: TGameDiscoveryItem): Boolean;

// Return True if AFilePath is a regular executable file carrying the ELF magic header.
function IsElfExecutable(const AFilePath: string): Boolean;

// Return True if ADirName matches a known non-game asset, save, redist, or cache directory.
function IsIgnoredNonGameSubdir(const ADirName: string): Boolean;

// Return True if AFileName matches a known installer, redistributable, or crash-reporter executable.
function IsIgnoredHelperExeName(const AFileName: string): Boolean;

// Inspect ADir up to AMaxDepth for Windows or native Linux game executables.
function InspectGameFolder(const ADir: string; AMaxDepth: Integer;
  out AHasExe, AIsNativeLinux: Boolean): Boolean;

// Locate the primary native Linux ELF executable under AGameDir up to AMaxDepth (returns full path or '').
function FindMainLinuxExecutable(const AGameDir: string; AMaxDepth: Integer = 2): string;

// Scan a manually added non-Steam folder (auto-detecting single-game vs library-root layout).
procedure DiscoverNonSteamFolder(const AFolderPath: string;
  var AGames: TGameDiscoveryArray; ANormalizeAppImage: TAppImageNameNormalizer = nil);

// Parse Heroic Legendary installed.json into AGames.
procedure ParseHeroicLegendaryInstalled(const AJsonFile: string; var AGames: TGameDiscoveryArray);

// Parse Heroic GOG installed.json (with optional gog_library.json title lookup) into AGames.
procedure ParseHeroicGogInstalled(const AInstalledJson, ALibraryJson: string;
  var AGames: TGameDiscoveryArray);

// Parse Heroic Nile installed.json (with optional nile_library.json title lookup) into AGames.
procedure ParseHeroicNileInstalled(const AInstalledJson, ALibraryJson: string;
  var AGames: TGameDiscoveryArray);

// Parse Heroic sideload_apps/library.json into AGames.
procedure ParseHeroicSideloadLibrary(const ALibraryJson: string; var AGames: TGameDiscoveryArray);

// Discover all installed games from a Heroic config root directory.
procedure DiscoverHeroicGamesInDir(const AHeroicConfigDir: string;
  var AGames: TGameDiscoveryArray);

// Parse a Faugus Launcher games.json file into AGames.
procedure ParseFaugusGamesJson(const AGamesJsonFile: string; var AGames: TGameDiscoveryArray);

// Parse Steam binary userdata/*/config/shortcuts.vdf into AGames.
procedure ParseSteamShortcutsVdf(const AVdfFile: string; var AGames: TGameDiscoveryArray);

// Extract the Heroic appName from shortcut LaunchOptions containing
// heroic://launch?appName=<id>. Returns '' when absent.
function ExtractHeroicAppNameFromLaunchOptions(const ALaunchOptions: string): string;

// Return True when AExePath points at a known game launcher (Heroic, Lutris,
// Steam, Flatpak). Such shortcuts must not be indexed with an install path.
function IsLauncherExecutablePath(const AExePath: string): Boolean;

// Mark Steam shortcuts that reference a discovered Heroic game as linked, so
// the Games tab shows one card while games.index keeps both entries.
procedure LinkSteamShortcutsToHeroic(var AGames: TGameDiscoveryArray);

// Score a Steam Store search candidate title against a query title (-1000 = reject, >= 500 = match).
function ScoreSteamSearchMatch(const AQuery, ACandidate: string): Integer;

// Compute lowercase hexadecimal SHA-256 digest of AText (FIPS 180-4, pure Pascal).
function ComputeSha256Hex(const AText: string): string;

// Resolve Heroic hero artwork (art_background preferred over art_cover) from
// Heroic JSON libraries and its images-cache/<sha256(url)> store.
// Returns True if a local cached path or remote artwork URL was found.
function FindHeroicHeroInfo(const AGameName, ASubPath: string;
  out ALocalCachePath, ARemoteUrl: string): Boolean;

// Resolve a local hero/banner image for a non-Steam game following the cascade:
//   1. Goverlay hero cache (AHeroCacheDir)
//   2. Heroic images-cache (SHA-256 of art_background / art_cover; also returns ARemoteUrl)
//   3. Faugus Launcher banners/ (and games.json AppID)
//   4. Lutris banners/
//   5. Steam non-Steam shortcut grid (*_hero.{png,jpg})
//   6. Game install folder (hero / banner / background)
// Returns True when AHeroPath points to an existing local file.
function ResolveNonSteamLocalHero(const AGameName, ASubPath, AHeroCacheDir: string;
  out AHeroPath, ARemoteUrl: string; const AShortcutId: string = ''): Boolean;

implementation

function NormalizeDiscoveryPath(const APath: string): string;
var
  Trimmed: string;
begin
  Trimmed := Trim(APath);
  if Trimmed = '' then
    Exit('');
  Result := ExcludeTrailingPathDelimiter(ExpandFileName(Trimmed));
end;

function HasDiscoveredPath(const AGames: TGameDiscoveryArray; const ASubPath: string): Boolean;
var
  TargetNorm: string;
  i: Integer;
begin
  Result := False;
  TargetNorm := NormalizeDiscoveryPath(ASubPath);
  if TargetNorm = '' then
    Exit;

  for i := 0 to High(AGames) do
  begin
    if (AGames[i].Kind = gkNonSteam) and
       (NormalizeDiscoveryPath(AGames[i].SubPath) = TargetNorm) then
      Exit(True);
  end;
end;

function AddDiscoveredGameUnique(var AGames: TGameDiscoveryArray;
  const AItem: TGameDiscoveryItem): Boolean;
begin
  if (AItem.Kind = gkNonSteam) and HasDiscoveredPath(AGames, AItem.SubPath) then
    Exit(False);

  SetLength(AGames, Length(AGames) + 1);
  AGames[High(AGames)] := AItem;
  Result := True;
end;

function IsElfExecutable(const AFilePath: string): Boolean;
var
  Info: BaseUnix.Stat;
  FS: TFileStream;
  Magic: array[0..3] of Byte;
begin
  Result := False;
  if not FileExists(AFilePath) then
    Exit;

  if BaseUnix.fpStat(AFilePath, Info) <> 0 then
    Exit;
  if not fpS_ISREG(Info.st_mode) then
    Exit;
  // Require at least one execute bit (user/group/other)
  if (Info.st_mode and &111) = 0 then
    Exit;

  try
    FS := TFileStream.Create(AFilePath, fmOpenRead or fmShareDenyNone);
    try
      if FS.Read(Magic[0], 4) = 4 then
        Result := (Magic[0] = $7F) and (Magic[1] = Ord('E')) and
                  (Magic[2] = Ord('L')) and (Magic[3] = Ord('F'));
    finally
      FS.Free;
    end;
  except
    Result := False;
  end;
end;

function IsIgnoredNonGameSubdir(const ADirName: string): Boolean;
const
  IGNORED_DIRS: array[0..37] of string = (
    'prefixes', 'common', 'compatdata', 'shadercache', 'downloads', 'tmp', 'temp',
    'save', 'saves', 'movies', 'movie', 'video', 'videos', 'docs', 'doc',
    'ereg', 'redist', '_commonredist', 'directx', 'vcredist', 'logs', 'log',
    'cache', 'crash', 'crashdumps', 'widescreen_patch', 'patch', 'patches',
    'mods', 'config', 'configs', 'soundtrack', 'ost', 'artbook', 'extras',
    'manual', 'manuals', 'support'
  );
var
  Lower: string;
  i: Integer;
begin
  Lower := LowerCase(Trim(ADirName));
  for i := Low(IGNORED_DIRS) to High(IGNORED_DIRS) do
    if Lower = IGNORED_DIRS[i] then
      Exit(True);
  Result := False;
end;

function IsIgnoredHelperExeName(const AFileName: string): Boolean;
const
  HELPER_PREFIXES: array[0..14] of string = (
    'unins', 'vcredist', 'vc_redist', 'dxsetup', 'crashhandler',
    'crashreport', 'unitycrashhandler', 'ereg', 'ndp', 'dotnet',
    'physx', 'openal', 'oalinst', 'ue4prereq', 'ueprereq'
  );
var
  Lower: string;
  i: Integer;
begin
  Lower := LowerCase(ExtractFileName(AFileName));
  if (Lower = 'setup.exe') or (Lower = 'install.exe') or (Lower = 'redist.exe') then
    Exit(True);

  for i := Low(HELPER_PREFIXES) to High(HELPER_PREFIXES) do
    if Pos(HELPER_PREFIXES[i], Lower) = 1 then
      Exit(True);
  Result := False;
end;

function HasExecuteBit(const AFilePath: string): Boolean;
var
  Info: BaseUnix.Stat;
begin
  Result := (BaseUnix.fpStat(AFilePath, Info) = 0) and
            fpS_ISREG(Info.st_mode) and ((Info.st_mode and &111) <> 0);
end;

function InspectGameFolder(const ADir: string; AMaxDepth: Integer;
  out AHasExe, AIsNativeLinux: Boolean): Boolean;
var
  HasWinExe, HasLinuxBinary, HasLinuxScript: Boolean;

  procedure Scan(const ACurDir: string; ADepth: Integer);
  var
    SR: TSearchRec;
    FullPath, LowerName, Ext: string;
  begin
    if FindFirst(IncludeTrailingPathDelimiter(ACurDir) + '*', faAnyFile, SR) <> 0 then
      Exit;
    try
      repeat
        if (SR.Name = '.') or (SR.Name = '..') then
          Continue;

        FullPath := IncludeTrailingPathDelimiter(ACurDir) + SR.Name;
        if (SR.Attr and faDirectory) <> 0 then
        begin
          if (ADepth < AMaxDepth) and (not IsIgnoredNonGameSubdir(SR.Name)) then
            Scan(FullPath, ADepth + 1);
          Continue;
        end;

        LowerName := LowerCase(SR.Name);
        Ext := LowerCase(ExtractFileExt(SR.Name));

        if Ext = '.exe' then
        begin
          if not IsIgnoredHelperExeName(SR.Name) then
            HasWinExe := True;
        end
        else if (Ext = '.appimage') or (Ext = '.x86_64') or (Ext = '.x86') then
          HasLinuxBinary := True
        else if Ext = '.sh' then
        begin
          if HasExecuteBit(FullPath) or (LowerName = 'start.sh') or
             (LowerName = 'run.sh') or (LowerName = 'launch.sh') then
            HasLinuxScript := True;
        end
        else if (Pos('.so.', LowerName) = 0) and (Ext <> '.so') and IsElfExecutable(FullPath) then
          HasLinuxBinary := True;
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;

begin
  HasWinExe := False;
  HasLinuxBinary := False;
  HasLinuxScript := False;

  if DirectoryExists(ADir) then
    Scan(ADir, 0);

  AHasExe := HasWinExe or HasLinuxBinary or HasLinuxScript;
  AIsNativeLinux := HasLinuxBinary or (HasLinuxScript and (not HasWinExe));
  Result := AHasExe;
end;

function FindMainLinuxExecutable(const AGameDir: string; AMaxDepth: Integer = 2): string;
var
  BestPath: string;
  BestDepth: Integer;
  BestSize: Int64;

  procedure ScanDir(const ADir: string; ADepth: Integer);
  var
    SR: TSearchRec;
    FullPath, LowerName, Ext: string;
  begin
    if (ADepth > AMaxDepth) or (ADir = '') or not DirectoryExists(ADir) then Exit;

    if FindFirst(IncludeTrailingPathDelimiter(ADir) + '*', faAnyFile, SR) = 0 then
    try
      repeat
        if (SR.Name = '.') or (SR.Name = '..') then Continue;
        FullPath := IncludeTrailingPathDelimiter(ADir) + SR.Name;
        if (SR.Attr and faDirectory) <> 0 then
        begin
          if (ADepth < AMaxDepth) and (not IsIgnoredNonGameSubdir(SR.Name)) then
            ScanDir(FullPath, ADepth + 1);
          Continue;
        end;

        LowerName := LowerCase(SR.Name);
        Ext := LowerCase(ExtractFileExt(SR.Name));
        if (LowerName = 'bgmod') or (LowerName = 'bgmod-uninstaller') or
           (LowerName = 'bgmod-splash') or (LowerName = 'pascube') or
           IsIgnoredHelperExeName(SR.Name) then
          Continue;
        if (Ext = '.so') or (Pos('.so.', LowerName) > 0) or
           (Ext = '.exe') or (Ext = '.dll') or (Ext = '.sh') or (Ext = '.appimage') then
          Continue;

        if IsElfExecutable(FullPath) then
        begin
          if (ADepth < BestDepth) or ((ADepth = BestDepth) and (SR.Size > BestSize)) then
          begin
            BestPath := FullPath;
            BestDepth := ADepth;
            BestSize := SR.Size;
          end;
        end;
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;

begin
  Result := '';
  if (AGameDir = '') or not DirectoryExists(AGameDir) then Exit;
  BestPath := '';
  BestDepth := MaxInt;
  BestSize := -1;
  ScanDir(ExcludeTrailingPathDelimiter(AGameDir), 0);
  Result := BestPath;
end;

procedure DiscoverNonSteamFolder(const AFolderPath: string;
  var AGames: TGameDiscoveryArray; ANormalizeAppImage: TAppImageNameNormalizer = nil);
var
  CleanFolder, SubPath, GameName, Ext: string;
  RootHasNonAppImageExe, RootIsLinux, DeepHasExe, DeepIsLinux: Boolean;
  SubHasExe, SubIsLinux, FoundChildGame: Boolean;
  SR: TSearchRec;
  Item: TGameDiscoveryItem;

  function HasRootNonAppImageExe(const ADir: string; out AIsLinux: Boolean): Boolean;
  var
    RSR: TSearchRec;
    FullPath, LowerName, RExt: string;
    WinExe, LinuxBin, LinuxSh: Boolean;
  begin
    WinExe := False;
    LinuxBin := False;
    LinuxSh := False;
    if FindFirst(IncludeTrailingPathDelimiter(ADir) + '*', faAnyFile, RSR) = 0 then
    try
      repeat
        if (RSR.Name = '.') or (RSR.Name = '..') then Continue;
        if (RSR.Attr and faDirectory) <> 0 then Continue;
        FullPath := IncludeTrailingPathDelimiter(ADir) + RSR.Name;
        LowerName := LowerCase(RSR.Name);
        RExt := LowerCase(ExtractFileExt(RSR.Name));
        if RExt = '.exe' then
        begin
          if not IsIgnoredHelperExeName(RSR.Name) then
            WinExe := True;
        end
        else if (RExt = '.x86_64') or (RExt = '.x86') then
          LinuxBin := True
        else if RExt = '.sh' then
        begin
          if HasExecuteBit(FullPath) or (LowerName = 'start.sh') or
             (LowerName = 'run.sh') or (LowerName = 'launch.sh') then
            LinuxSh := True;
        end
        else if (RExt <> '.appimage') and (Pos('.so.', LowerName) = 0) and
                (RExt <> '.so') and IsElfExecutable(FullPath) then
          LinuxBin := True;
      until FindNext(RSR) <> 0;
    finally
      FindClose(RSR);
    end;
    Result := WinExe or LinuxBin or LinuxSh;
    AIsLinux := LinuxBin or (LinuxSh and (not WinExe));
  end;

  function MakeLocalItem(const AName, ALibPath, ASubPath: string;
    AIsAppImage, AIsLinux: Boolean): TGameDiscoveryItem;
  begin
    Result := Default(TGameDiscoveryItem);
    Result.Kind := gkNonSteam;
    Result.Source := gsLocal;
    Result.Name := AName;
    Result.LibPath := ALibPath;
    Result.SubPath := ASubPath;
    Result.IsAppImage := AIsAppImage;
    Result.IsNativeLinux := AIsLinux;
  end;

begin
  CleanFolder := NormalizeDiscoveryPath(AFolderPath);
  if (CleanFolder = '') or (not DirectoryExists(CleanFolder)) then
    Exit;

  // If the selected folder itself contains a game executable at root, register
  // it as a single game and avoid turning its internal subfolders into cards.
  RootHasNonAppImageExe := HasRootNonAppImageExe(CleanFolder, RootIsLinux);
  if RootHasNonAppImageExe then
  begin
    GameName := ExtractFileName(CleanFolder);
    if GameName <> '' then
      AddDiscoveredGameUnique(AGames,
        MakeLocalItem(GameName, ExtractFileDir(CleanFolder), CleanFolder, False, RootIsLinux));
    Exit;
  end;

  FoundChildGame := False;
  if FindFirst(IncludeTrailingPathDelimiter(CleanFolder) + '*', faAnyFile, SR) = 0 then
  try
    repeat
      if (SR.Name = '.') or (SR.Name = '..') then
        Continue;

      SubPath := IncludeTrailingPathDelimiter(CleanFolder) + SR.Name;

      if (SR.Attr and faDirectory) = 0 then
      begin
        Ext := LowerCase(ExtractFileExt(SR.Name));
        if Ext = '.appimage' then
        begin
          if Assigned(ANormalizeAppImage) then
            GameName := ANormalizeAppImage(SR.Name)
          else
            GameName := ChangeFileExt(SR.Name, '');
          if GameName <> '' then
          begin
            Item := MakeLocalItem(GameName, CleanFolder, SubPath, True, True);
            AddDiscoveredGameUnique(AGames, Item);
            FoundChildGame := True;
          end;
        end;
        Continue;
      end;

      if IsIgnoredNonGameSubdir(SR.Name) then
        Continue;

      if InspectGameFolder(SubPath, 2, SubHasExe, SubIsLinux) then
      begin
        Item := MakeLocalItem(SR.Name, CleanFolder, SubPath, False, SubIsLinux);
        AddDiscoveredGameUnique(AGames, Item);
        FoundChildGame := True;
      end;
    until FindNext(SR) <> 0;
  finally
    FindClose(SR);
  end;

  // Fallback for single-game folders whose executable resides one level deep (e.g. bin/game.exe)
  if (not FoundChildGame) and InspectGameFolder(CleanFolder, 1, DeepHasExe, DeepIsLinux) then
  begin
    GameName := ExtractFileName(CleanFolder);
    if GameName <> '' then
      AddDiscoveredGameUnique(AGames,
        MakeLocalItem(GameName, ExtractFileDir(CleanFolder), CleanFolder, False, DeepIsLinux));
  end;
end;

function LoadJsonFileSafe(const AFilePath: string): TJSONData;
var
  SL: TStringList;
begin
  Result := nil;
  if not FileExists(AFilePath) then
    Exit;
  SL := TStringList.Create;
  try
    try
      SL.LoadFromFile(AFilePath);
      if Trim(SL.Text) <> '' then
        Result := GetJSON(SL.Text);
    except
      FreeAndNil(Result);
    end;
  finally
    SL.Free;
  end;
end;

procedure PopulateHeroicTitleMap(const ALibraryJson, AArrayKey: string;
  AMap: TStringList);
var
  Data, ArrItem: TJSONData;
  RootObj, ItemObj: TJSONObject;
  Arr: TJSONArray;
  i: Integer;
  AppKey, Title: string;
begin
  Data := LoadJsonFileSafe(ALibraryJson);
  if not Assigned(Data) then
    Exit;
  try
    Arr := nil;
    if Data is TJSONArray then
      Arr := TJSONArray(Data)
    else if Data is TJSONObject then
    begin
      RootObj := TJSONObject(Data);
      ArrItem := RootObj.Find(AArrayKey);
      if not Assigned(ArrItem) then
        ArrItem := RootObj.Find('games');
      if Assigned(ArrItem) and (ArrItem is TJSONArray) then
        Arr := TJSONArray(ArrItem);
    end;

    if Assigned(Arr) then
    begin
      for i := 0 to Arr.Count - 1 do
      begin
        if not (Arr.Items[i] is TJSONObject) then Continue;
        ItemObj := TJSONObject(Arr.Items[i]);
        AppKey := Trim(ItemObj.Get('app_name', ''));
        if AppKey = '' then
          AppKey := Trim(ItemObj.Get('id', ''));
        Title := Trim(ItemObj.Get('title', ''));
        if (AppKey <> '') and (Title <> '') then
          AMap.Values[AppKey] := Title;
      end;
    end;
  finally
    Data.Free;
  end;
end;

procedure ParseHeroicLegendaryInstalled(const AJsonFile: string;
  var AGames: TGameDiscoveryArray);
var
  Data: TJSONData;
  RootObj, EntryObj: TJSONObject;
  i: Integer;
  InstallPath, Title, PlatformStr: string;
  Item: TGameDiscoveryItem;
begin
  Data := LoadJsonFileSafe(AJsonFile);
  if not Assigned(Data) then
    Exit;
  try
    if not (Data is TJSONObject) then
      Exit;
    RootObj := TJSONObject(Data);
    for i := 0 to RootObj.Count - 1 do
    begin
      if not (RootObj.Items[i] is TJSONObject) then
        Continue;
      EntryObj := TJSONObject(RootObj.Items[i]);
      if EntryObj.Get('is_dlc', False) then
        Continue;

      InstallPath := NormalizeDiscoveryPath(EntryObj.Get('install_path', ''));
      if (InstallPath = '') or (not DirectoryExists(InstallPath)) then
        Continue;

      Title := Trim(EntryObj.Get('title', ''));
      if Title = '' then
        Title := ExtractFileName(InstallPath);
      PlatformStr := EntryObj.Get('platform', '');

      Item := Default(TGameDiscoveryItem);
      Item.Kind := gkNonSteam;
      Item.Source := gsHeroic;
      Item.Name := Title;
      Item.AppID := RootObj.Names[i];
      Item.SubPath := InstallPath;
      Item.LibPath := ExtractFileDir(InstallPath);
      Item.IsNativeLinux := SameText(PlatformStr, 'linux');
      AddDiscoveredGameUnique(AGames, Item);
    end;
  finally
    Data.Free;
  end;
end;

procedure ParseHeroicGogInstalled(const AInstalledJson, ALibraryJson: string;
  var AGames: TGameDiscoveryArray);
var
  Data, InstData: TJSONData;
  RootObj, EntryObj: TJSONObject;
  Arr: TJSONArray;
  TitleMap: TStringList;
  i: Integer;
  AppName, InstallPath, Title, PlatformStr: string;
  Item: TGameDiscoveryItem;
begin
  Data := LoadJsonFileSafe(AInstalledJson);
  if not Assigned(Data) then
    Exit;

  TitleMap := TStringList.Create;
  try
    if ALibraryJson <> '' then
      PopulateHeroicTitleMap(ALibraryJson, 'games', TitleMap);

    Arr := nil;
    if Data is TJSONArray then
      Arr := TJSONArray(Data)
    else if Data is TJSONObject then
    begin
      RootObj := TJSONObject(Data);
      InstData := RootObj.Find('installed');
      if Assigned(InstData) and (InstData is TJSONArray) then
        Arr := TJSONArray(InstData);
    end;

    if not Assigned(Arr) then
      Exit;

    for i := 0 to Arr.Count - 1 do
    begin
      if not (Arr.Items[i] is TJSONObject) then
        Continue;
      EntryObj := TJSONObject(Arr.Items[i]);
      if EntryObj.Get('is_dlc', False) then
        Continue;

      InstallPath := NormalizeDiscoveryPath(EntryObj.Get('install_path', ''));
      if (InstallPath = '') or (not DirectoryExists(InstallPath)) then
        Continue;

      AppName := Trim(EntryObj.Get('appName', ''));
      if AppName = '' then
        AppName := Trim(EntryObj.Get('app_name', ''));
      Title := Trim(EntryObj.Get('title', ''));
      if (Title = '') and (AppName <> '') then
        Title := Trim(TitleMap.Values[AppName]);
      if Title = '' then
        Title := ExtractFileName(InstallPath);
      PlatformStr := EntryObj.Get('platform', '');

      Item := Default(TGameDiscoveryItem);
      Item.Kind := gkNonSteam;
      Item.Source := gsHeroic;
      Item.Name := Title;
      Item.AppID := AppName;
      Item.SubPath := InstallPath;
      Item.LibPath := ExtractFileDir(InstallPath);
      Item.IsNativeLinux := SameText(PlatformStr, 'linux');
      AddDiscoveredGameUnique(AGames, Item);
    end;
  finally
    TitleMap.Free;
    Data.Free;
  end;
end;

procedure ParseHeroicNileInstalled(const AInstalledJson, ALibraryJson: string;
  var AGames: TGameDiscoveryArray);
var
  Data: TJSONData;
  EntryObj: TJSONObject;
  Arr: TJSONArray;
  TitleMap: TStringList;
  i: Integer;
  AppId, InstallPath, Title: string;
  Item: TGameDiscoveryItem;
begin
  Data := LoadJsonFileSafe(AInstalledJson);
  if not Assigned(Data) then
    Exit;

  TitleMap := TStringList.Create;
  try
    if ALibraryJson <> '' then
      PopulateHeroicTitleMap(ALibraryJson, 'library', TitleMap);

    if not (Data is TJSONArray) then
      Exit;
    Arr := TJSONArray(Data);

    for i := 0 to Arr.Count - 1 do
    begin
      if not (Arr.Items[i] is TJSONObject) then
        Continue;
      EntryObj := TJSONObject(Arr.Items[i]);

      InstallPath := NormalizeDiscoveryPath(EntryObj.Get('path', ''));
      if (InstallPath = '') or (not DirectoryExists(InstallPath)) then
        Continue;

      AppId := Trim(EntryObj.Get('id', ''));
      Title := '';
      if AppId <> '' then
        Title := Trim(TitleMap.Values[AppId]);
      if Title = '' then
        Title := ExtractFileName(InstallPath);

      Item := Default(TGameDiscoveryItem);
      Item.Kind := gkNonSteam;
      Item.Source := gsHeroic;
      Item.Name := Title;
      Item.AppID := AppId;
      Item.SubPath := InstallPath;
      Item.LibPath := ExtractFileDir(InstallPath);
      Item.IsNativeLinux := False;
      AddDiscoveredGameUnique(AGames, Item);
    end;
  finally
    TitleMap.Free;
    Data.Free;
  end;
end;

procedure ParseHeroicSideloadLibrary(const ALibraryJson: string;
  var AGames: TGameDiscoveryArray);
var
  Data, GamesData, InstData: TJSONData;
  RootObj, EntryObj, InstObj: TJSONObject;
  Arr: TJSONArray;
  i: Integer;
  FolderPath, ExePath, Title, PlatformStr: string;
  IsDlc: Boolean;
  Item: TGameDiscoveryItem;
begin
  Data := LoadJsonFileSafe(ALibraryJson);
  if not Assigned(Data) then
    Exit;
  try
    if not (Data is TJSONObject) then
      Exit;
    RootObj := TJSONObject(Data);
    GamesData := RootObj.Find('games');
    if not (Assigned(GamesData) and (GamesData is TJSONArray)) then
      Exit;

    Arr := TJSONArray(GamesData);
    for i := 0 to Arr.Count - 1 do
    begin
      if not (Arr.Items[i] is TJSONObject) then
        Continue;
      EntryObj := TJSONObject(Arr.Items[i]);
      if not EntryObj.Get('is_installed', True) then
        Continue;

      FolderPath := Trim(EntryObj.Get('folder_name', ''));
      ExePath := '';
      PlatformStr := '';
      IsDlc := False;

      InstData := EntryObj.Find('install');
      if Assigned(InstData) and (InstData is TJSONObject) then
      begin
        InstObj := TJSONObject(InstData);
        ExePath := Trim(InstObj.Get('executable', ''));
        PlatformStr := InstObj.Get('platform', '');
        IsDlc := InstObj.Get('is_dlc', False);
      end;
      if IsDlc then
        Continue;

      if (FolderPath = '') and (ExePath <> '') then
        FolderPath := ExtractFileDir(ExePath);
      FolderPath := NormalizeDiscoveryPath(FolderPath);
      if (FolderPath = '') or (not DirectoryExists(FolderPath)) then
        Continue;

      Title := Trim(EntryObj.Get('title', ''));
      if Title = '' then
        Title := ExtractFileName(FolderPath);

      Item := Default(TGameDiscoveryItem);
      Item.Kind := gkNonSteam;
      Item.Source := gsHeroic;
      Item.Name := Title;
      Item.AppID := Trim(EntryObj.Get('app_name', ''));
      Item.SubPath := FolderPath;
      Item.LibPath := ExtractFileDir(FolderPath);
      Item.IsNativeLinux := SameText(PlatformStr, 'linux');
      AddDiscoveredGameUnique(AGames, Item);
    end;
  finally
    Data.Free;
  end;
end;

procedure DiscoverHeroicGamesInDir(const AHeroicConfigDir: string;
  var AGames: TGameDiscoveryArray);
var
  BaseDir: string;
begin
  if not DirectoryExists(AHeroicConfigDir) then
    Exit;
  BaseDir := IncludeTrailingPathDelimiter(AHeroicConfigDir);

  ParseHeroicLegendaryInstalled(
    BaseDir + 'legendaryConfig/legendary/installed.json', AGames);
  ParseHeroicGogInstalled(
    BaseDir + 'gog_store/installed.json',
    BaseDir + 'store_cache/gog_library.json', AGames);
  ParseHeroicNileInstalled(
    BaseDir + 'nile_config/nile/installed.json',
    BaseDir + 'store_cache/nile_library.json', AGames);
  ParseHeroicSideloadLibrary(
    BaseDir + 'sideload_apps/library.json', AGames);
end;

procedure ParseFaugusGamesJson(const AGamesJsonFile: string;
  var AGames: TGameDiscoveryArray);
var
  Data: TJSONData;
  Arr: TJSONArray;
  EntryObj: TJSONObject;
  i, e, r: Integer;
  Title, RawPath, PrefixPath, GameDir, CoverPath, CandidateExe, GameId, FaugusRoot, HomeDir: string;
  FaugusSearchRoots: array[0..4] of string;
  Item: TGameDiscoveryItem;
const
  COVER_EXTS: array[0..3] of string = ('.png', '.jpg', '.jpeg', '.webp');

  function FindFaugusImage(const AKey: string): string;
  var
    RootIdx, ExtIdx: Integer;
    RootDir, Candidate: string;
  begin
    Result := '';
    if AKey = '' then Exit;
    for RootIdx := Low(FaugusSearchRoots) to High(FaugusSearchRoots) do
    begin
      RootDir := FaugusSearchRoots[RootIdx];
      if (RootDir = '') or (not DirectoryExists(RootDir)) then Continue;
      for ExtIdx := Low(COVER_EXTS) to High(COVER_EXTS) do
      begin
        Candidate := RootDir + 'covers' + PathDelim + AKey + COVER_EXTS[ExtIdx];
        if FileExists(Candidate) then Exit(Candidate);
      end;
      for ExtIdx := Low(COVER_EXTS) to High(COVER_EXTS) do
      begin
        Candidate := RootDir + 'banners' + PathDelim + AKey + COVER_EXTS[ExtIdx];
        if FileExists(Candidate) then Exit(Candidate);
      end;
    end;
  end;

begin
  Data := LoadJsonFileSafe(AGamesJsonFile);
  if not Assigned(Data) then
    Exit;
  FaugusRoot := IncludeTrailingPathDelimiter(ExtractFileDir(AGamesJsonFile));
  HomeDir := IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME'));
  if HomeDir = PathDelim then HomeDir := IncludeTrailingPathDelimiter(GetUserDir);
  FaugusSearchRoots[0] := FaugusRoot;
  FaugusSearchRoots[1] := HomeDir + '.local/share/faugus-launcher/';
  FaugusSearchRoots[2] := HomeDir + '.config/faugus-launcher/';
  FaugusSearchRoots[3] := HomeDir + '.var/app/io.github.Faugus.faugus-launcher/data/faugus-launcher/';
  FaugusSearchRoots[4] := HomeDir + '.var/app/io.github.Faugus.faugus-launcher/config/faugus-launcher/';
  for r := 1 to High(FaugusSearchRoots) do
    if SameFileName(FaugusSearchRoots[r], FaugusRoot) then
      FaugusSearchRoots[r] := '';
  try
    if not (Data is TJSONArray) then
      Exit;
    Arr := TJSONArray(Data);
    for i := 0 to Arr.Count - 1 do
    begin
      if not (Arr.Items[i] is TJSONObject) then
        Continue;
      EntryObj := TJSONObject(Arr.Items[i]);
      if EntryObj.Get('hidden', False) then
        Continue;

      Title := Trim(EntryObj.Get('title', ''));
      if Title = '' then
        Title := Trim(EntryObj.Get('name', ''));
      if Title = '' then
        Continue;

      RawPath := Trim(EntryObj.Get('path', ''));
      PrefixPath := Trim(EntryObj.Get('prefix', ''));
      GameDir := '';

      if RawPath <> '' then
      begin
        if DirectoryExists(RawPath) then
          GameDir := NormalizeDiscoveryPath(RawPath)
        else if FileExists(RawPath) then
          GameDir := NormalizeDiscoveryPath(ExtractFileDir(RawPath))
        else if PrefixPath <> '' then
        begin
          CandidateExe := ExpandFileName(IncludeTrailingPathDelimiter(PrefixPath) + RawPath);
          if FileExists(CandidateExe) then
            GameDir := NormalizeDiscoveryPath(ExtractFileDir(CandidateExe));
        end;
      end;

      if (GameDir = '') or (not DirectoryExists(GameDir)) then
        Continue;

      GameId := Trim(EntryObj.Get('gameid', ''));
      CoverPath := Trim(EntryObj.Get('cover', ''));
      if (CoverPath <> '') and (not FileExists(CoverPath)) then
        CoverPath := '';

      if CoverPath = '' then
        CoverPath := FindFaugusImage(GameId);
      if CoverPath = '' then
        CoverPath := FindFaugusImage(Title);

      Item := Default(TGameDiscoveryItem);
      Item.Kind := gkNonSteam;
      Item.Source := gsFaugus;
      Item.Name := Title;
      Item.AppID := GameId;
      Item.SubPath := GameDir;
      Item.LibPath := ExtractFileDir(GameDir);
      Item.IsNativeLinux := False;
      Item.CoverPath := CoverPath;
      AddDiscoveredGameUnique(AGames, Item);
    end;
  finally
    Data.Free;
  end;
end;

function NormalizeTitleForMatch(const S: string): string;
var
  Res: string;
  i: Integer;
begin
  Res := S;
  Res := StringReplace(Res, '™', '', [rfReplaceAll]);
  Res := StringReplace(Res, '®', '', [rfReplaceAll]);
  Res := StringReplace(Res, '©', '', [rfReplaceAll]);
  Res := LowerCase(Res);
  for i := 1 to Length(Res) do
    if Res[i] in [':', '-', '_', '/', '.', '''', ',', '!', '?', '&', '+'] then
      Res[i] := ' ';
  while Pos('  ', Res) > 0 do
    Res := StringReplace(Res, '  ', ' ', [rfReplaceAll]);
  Result := Trim(Res);
end;

procedure TokenizeNormalizedTitle(const ANorm: string; ATokens: TStringList);
var
  i, StartIdx: Integer;
  Tok: string;
begin
  ATokens.Clear;
  i := 1;
  while i <= Length(ANorm) do
  begin
    while (i <= Length(ANorm)) and (ANorm[i] = ' ') do
      Inc(i);
    if i > Length(ANorm) then Break;
    StartIdx := i;
    while (i <= Length(ANorm)) and (ANorm[i] <> ' ') do
      Inc(i);
    Tok := Copy(ANorm, StartIdx, i - StartIdx);
    if Tok <> '' then
      ATokens.Add(Tok);
  end;
end;

function NormalizeSequelToken(const ATok: string): string;
var
  i: Integer;
  AllDigits: Boolean;
begin
  Result := '';
  if ATok = '' then Exit;
  if ATok = 'ii' then Exit('2');
  if ATok = 'iii' then Exit('3');
  if ATok = 'iv' then Exit('4');
  if ATok = 'v' then Exit('5');
  if ATok = 'vi' then Exit('6');
  AllDigits := True;
  for i := 1 to Length(ATok) do
    if not (ATok[i] in ['0'..'9']) then
    begin
      AllDigits := False;
      Break;
    end;
  if AllDigits and (Length(ATok) <= 2) then
    Result := ATok;
end;

function HasTokenPhrase(const ANormText, APhrase: string): Boolean;
begin
  Result := Pos(' ' + APhrase + ' ', ' ' + ANormText + ' ') > 0;
end;

function ScoreSteamSearchMatch(const AQuery, ACandidate: string): Integer;
const
  HARD_REJECT_MARKERS: array[0..6] of string = (
    'soundtrack', 'ost', 'demo', 'dlc', 'season pass', 'artbook', 'vr'
  );
  PENALTY_MARKERS: array[0..6] of string = (
    'terminal cut', 'definitive edition', 'remastered', 'remake',
    'bundle', 'collection', 'pack'
  );
var
  NormQ, NormC, SeqQ, SeqC, SeqTok: string;
  QTokens, CTokens: TStringList;
  i, MatchedQ, ExtraC: Integer;
begin
  Result := -1000;
  NormQ := NormalizeTitleForMatch(AQuery);
  NormC := NormalizeTitleForMatch(ACandidate);
  if (NormQ = '') or (NormC = '') then Exit;
  if NormQ = NormC then Exit(1000);

  for i := Low(HARD_REJECT_MARKERS) to High(HARD_REJECT_MARKERS) do
    if HasTokenPhrase(NormC, HARD_REJECT_MARKERS[i]) and
       (not HasTokenPhrase(NormQ, HARD_REJECT_MARKERS[i])) then
      Exit(-1000);

  QTokens := TStringList.Create;
  CTokens := TStringList.Create;
  try
    TokenizeNormalizedTitle(NormQ, QTokens);
    TokenizeNormalizedTitle(NormC, CTokens);
    if (QTokens.Count = 0) or (CTokens.Count = 0) then Exit;

    SeqQ := '';
    for i := 0 to QTokens.Count - 1 do
    begin
      SeqTok := NormalizeSequelToken(QTokens[i]);
      if SeqTok <> '' then
      begin
        if SeqQ <> '' then SeqQ := SeqQ + ',';
        SeqQ := SeqQ + SeqTok;
      end;
    end;

    SeqC := '';
    for i := 0 to CTokens.Count - 1 do
    begin
      SeqTok := NormalizeSequelToken(CTokens[i]);
      if SeqTok <> '' then
      begin
        if SeqC <> '' then SeqC := SeqC + ',';
        SeqC := SeqC + SeqTok;
      end;
    end;

    if SeqQ <> SeqC then
      Exit(-1000);

    MatchedQ := 0;
    for i := 0 to QTokens.Count - 1 do
      if CTokens.IndexOf(QTokens[i]) >= 0 then
        Inc(MatchedQ);

    if MatchedQ < QTokens.Count then
      Exit(-1000);

    ExtraC := CTokens.Count - MatchedQ;
    if ExtraC < 0 then ExtraC := 0;

    Result := 800 - (ExtraC * 40);
    if Pos(NormQ + ' ', NormC + ' ') = 1 then
      Inc(Result, 100);

    for i := Low(PENALTY_MARKERS) to High(PENALTY_MARKERS) do
      if HasTokenPhrase(NormC, PENALTY_MARKERS[i]) and
         (not HasTokenPhrase(NormQ, PENALTY_MARKERS[i])) then
        Dec(Result, 400);
  finally
    CTokens.Free;
    QTokens.Free;
  end;
end;

function StripVdfQuotes(const AValue: string): string;
begin
  Result := Trim(AValue);
  if (Length(Result) >= 2) and (Result[1] = '"') and (Result[Length(Result)] = '"') then
    Result := Copy(Result, 2, Length(Result) - 2);
  Result := Trim(Result);
end;

function HasSteamShortcutId(const AGames: TGameDiscoveryArray; const AAppId: string): Boolean;
var
  i: Integer;
begin
  Result := False;
  if AAppId = '' then Exit;
  for i := 0 to High(AGames) do
    if (AGames[i].Source = gsSteamShortcut) and (AGames[i].AppID = AAppId) then
      Exit(True);
end;

function ExtractHeroicAppNameFromLaunchOptions(const ALaunchOptions: string): string;
var
  Value, LowerValue: string;
  StartPos, EndPos: Integer;
const
  HEROIC_URL = 'heroic://launch';
  APPNAME_KEY = 'appname=';
begin
  Result := '';
  Value := Trim(ALaunchOptions);
  if Value = '' then Exit;

  LowerValue := LowerCase(Value);
  StartPos := Pos(HEROIC_URL, LowerValue);
  if StartPos = 0 then Exit;

  StartPos := Pos(APPNAME_KEY, LowerValue, StartPos);
  if StartPos = 0 then Exit;
  StartPos := StartPos + Length(APPNAME_KEY);

  EndPos := StartPos;
  while (EndPos <= Length(Value)) and
        not (Value[EndPos] in ['&', ' ', #9, #10, #13, '"', '''', '?', '#']) do
    Inc(EndPos);

  Result := Trim(Copy(Value, StartPos, EndPos - StartPos));
end;

function IsLauncherExecutablePath(const AExePath: string): Boolean;
var
  BaseName: string;
begin
  BaseName := LowerCase(Trim(ExtractFileName(AExePath)));
  Result := (BaseName = 'heroic') or
            (BaseName = 'heroic-bin') or
            (BaseName = 'heroic.sh') or
            (BaseName = 'lutris') or
            (BaseName = 'steam') or
            (BaseName = 'steam.sh') or
            (BaseName = 'flatpak');
end;

procedure LinkSteamShortcutsToHeroic(var AGames: TGameDiscoveryArray);
var
  i, j: Integer;
begin
  for i := 0 to High(AGames) do
  begin
    if (AGames[i].Source <> gsSteamShortcut) or (AGames[i].LinkedToHeroic) then
      Continue;
    if Trim(AGames[i].HeroicAppName) = '' then
      Continue;

    for j := 0 to High(AGames) do
      if (AGames[j].Source = gsHeroic) and
         SameText(Trim(AGames[j].AppID), Trim(AGames[i].HeroicAppName)) then
      begin
        AGames[i].LinkedToHeroic := True;
        Break;
      end;
  end;
end;

procedure ParseSteamShortcutsVdf(const AVdfFile: string; var AGames: TGameDiscoveryArray);
var
  Stream: TFileStream;
  Data: TBytes;
  PosIdx, DataLen: SizeInt;

  function ReadByte(out B: Byte): Boolean;
  begin
    if PosIdx >= DataLen then Exit(False);
    B := Data[PosIdx];
    Inc(PosIdx);
    Result := True;
  end;

  function ReadCString(out S: string): Boolean;
  var
    StartIdx: SizeInt;
  begin
    S := '';
    StartIdx := PosIdx;
    while (PosIdx < DataLen) and (Data[PosIdx] <> 0) do
      Inc(PosIdx);
    if PosIdx >= DataLen then Exit(False);
    if PosIdx > StartIdx then
      SetString(S, PAnsiChar(@Data[StartIdx]), PosIdx - StartIdx);
    Inc(PosIdx); // skip NUL
    Result := True;
  end;

  function ReadUInt32LE(out V: UInt32): Boolean;
  begin
    V := 0;
    if PosIdx + 4 > DataLen then Exit(False);
    V := UInt32(Data[PosIdx]) or
         (UInt32(Data[PosIdx + 1]) shl 8) or
         (UInt32(Data[PosIdx + 2]) shl 16) or
         (UInt32(Data[PosIdx + 3]) shl 24);
    Inc(PosIdx, 4);
    Result := True;
  end;

  function SkipBytes(ACount: SizeInt): Boolean;
  begin
    if PosIdx + ACount > DataLen then Exit(False);
    Inc(PosIdx, ACount);
    Result := True;
  end;

  function SkipVdfMap: Boolean;
  var
    Tag: Byte;
    Key, DummyStr: string;
  begin
    Result := False;
    while PosIdx < DataLen do
    begin
      if not ReadByte(Tag) then Exit(False);
      if Tag = $08 then Exit(True);
      if not ReadCString(Key) then Exit(False);
      case Tag of
        $00: if not SkipVdfMap then Exit(False);
        $01: if not ReadCString(DummyStr) then Exit(False);
        $02, $03: if not SkipBytes(4) then Exit(False);
        $07, $0A: if not SkipBytes(8) then Exit(False);
      else
        Exit(False);
      end;
    end;
    Result := False;
  end;

  function ReadShortcutEntry(out AppIdStr, AppName, ExePath, StartDir, LaunchOptions: string): Boolean;
  var
    Tag: Byte;
    Key, ValStr: string;
    ValU32: UInt32;
    HasAppId: Boolean;
  begin
    AppIdStr := '';
    AppName := '';
    ExePath := '';
    StartDir := '';
    LaunchOptions := '';
    HasAppId := False;
    while PosIdx < DataLen do
    begin
      if not ReadByte(Tag) then Exit(False);
      if Tag = $08 then
      begin
        Result := HasAppId or (AppName <> '');
        Exit;
      end;
      if not ReadCString(Key) then Exit(False);
      case Tag of
        $00:
          if not SkipVdfMap then Exit(False);
        $01:
          begin
            if not ReadCString(ValStr) then Exit(False);
            if SameText(Key, 'AppName') then
              AppName := Trim(ValStr)
            else if SameText(Key, 'Exe') then
              ExePath := StripVdfQuotes(ValStr)
            else if SameText(Key, 'StartDir') then
              StartDir := StripVdfQuotes(ValStr)
            else if SameText(Key, 'LaunchOptions') then
              LaunchOptions := StripVdfQuotes(ValStr);
          end;
        $02:
          begin
            if not ReadUInt32LE(ValU32) then Exit(False);
            if SameText(Key, 'appid') then
            begin
              AppIdStr := IntToStr(UInt64(ValU32));
              HasAppId := True;
            end;
          end;
        $03:
          if not SkipBytes(4) then Exit(False);
        $07, $0A:
          if not SkipBytes(8) then Exit(False);
      else
        Exit(False);
      end;
    end;
    Result := False;
  end;

var
  Tag, EntryTag: Byte;
  RootKey, EntryKey: string;
  AppIdStr, AppName, ExePath, StartDir, LaunchOptions, SubPath, Ext: string;
  Item: TGameDiscoveryItem;
begin
  if (AVdfFile = '') or (not FileExists(AVdfFile)) then Exit;
  try
    Stream := TFileStream.Create(AVdfFile, fmOpenRead or fmShareDenyNone);
    try
      DataLen := Stream.Size;
      if DataLen <= 0 then Exit;
      SetLength(Data, DataLen);
      Stream.ReadBuffer(Data[0], DataLen);
    finally
      Stream.Free;
    end;
  except
    Exit;
  end;

  PosIdx := 0;
  while PosIdx < DataLen do
  begin
    if not ReadByte(Tag) then Exit;
    if Tag = $08 then Exit;
    if not ReadCString(RootKey) then Exit;
    if Tag <> $00 then
    begin
      case Tag of
        $01: if not ReadCString(EntryKey) then Exit;
        $02, $03: if not SkipBytes(4) then Exit;
        $07, $0A: if not SkipBytes(8) then Exit;
      else
        Exit;
      end;
      Continue;
    end;

    if not SameText(RootKey, 'shortcuts') then
    begin
      if not SkipVdfMap then Exit;
      Continue;
    end;

    // Parse entries inside "shortcuts" map
    while PosIdx < DataLen do
    begin
      if not ReadByte(EntryTag) then Exit;
      if EntryTag = $08 then Break;
      if not ReadCString(EntryKey) then Exit;
      if EntryTag <> $00 then
      begin
        case EntryTag of
          $01: if not ReadCString(RootKey) then Exit;
          $02, $03: if not SkipBytes(4) then Exit;
          $07, $0A: if not SkipBytes(8) then Exit;
        else
          Exit;
        end;
        Continue;
      end;

      if not ReadShortcutEntry(AppIdStr, AppName, ExePath, StartDir, LaunchOptions) then
        Exit;

      if (AppName = '') or (AppIdStr = '') then
        Continue;
      // Exclude GOverlay's own Steam shortcut
      if SameText(AppName, 'Goverlay') or
         (Pos('goverlay', LowerCase(ExtractFileName(ExePath))) = 1) then
        Continue;
      if HasSteamShortcutId(AGames, AppIdStr) then
        Continue;

      Ext := LowerCase(ExtractFileExt(ExePath));
      SubPath := '';
      if IsLauncherExecutablePath(ExePath) then
        // Launcher shortcuts have no real game install path; matching by
        // AppId must stay the only way bgmod identifies them.
        SubPath := ''
      else if (StartDir <> '') and DirectoryExists(StartDir) then
        SubPath := ExcludeTrailingPathDelimiter(StartDir)
      else if ExePath <> '' then
      begin
        if Ext = '.appimage' then
          SubPath := ExePath
        else if ExtractFileDir(ExePath) <> '' then
          SubPath := ExcludeTrailingPathDelimiter(ExtractFileDir(ExePath))
        else
          SubPath := ExePath;
      end;

      Item := Default(TGameDiscoveryItem);
      Item.Kind := gkNonSteam;
      Item.Source := gsSteamShortcut;
      Item.Name := AppName;
      Item.AppID := AppIdStr;
      Item.SubPath := SubPath;
      Item.HeroicAppName := ExtractHeroicAppNameFromLaunchOptions(LaunchOptions);
      Item.LinkedToHeroic := False;
      Item.IsAppImage := (Ext = '.appimage');
      Item.IsNativeLinux := Item.IsAppImage or (Ext = '.sh') or
        ((ExePath <> '') and (Ext <> '.exe') and (Ext <> '.bat') and (Ext <> '.msi') and
         (Ext <> '.lnk') and FileExists(ExePath) and IsElfExecutable(ExePath));

      if SubPath <> '' then
        AddDiscoveredGameUnique(AGames, Item)
      else
      begin
        SetLength(AGames, Length(AGames) + 1);
        AGames[High(AGames)] := Item;
      end;
    end;
  end;
end;

function ComputeSha256Hex(const AText: string): string;
const
  K: array[0..63] of LongWord = (
    $428a2f98, $71374491, $b5c0fbcf, $e9b5dba5, $3956c25b, $59f111f1, $923f82a4, $ab1c5ed5,
    $d807aa98, $12835b01, $243185be, $550c7dc3, $72be5d74, $80deb1fe, $9bdc06a7, $c19bf174,
    $e49b69c1, $efbe4786, $0fc19dc6, $240ca1cc, $2de92c6f, $4a7484aa, $5cb0a9dc, $76f988da,
    $983e5152, $a831c66d, $b00327c8, $bf597fc7, $c6e00bf3, $d5a79147, $06ca6351, $14292967,
    $27b70a85, $2e1b2138, $4d2c6dfc, $53380d13, $650a7354, $766a0abb, $81c2c92e, $92722c85,
    $a2bfe8a1, $a81a664b, $c24b8b70, $c76c51a3, $d192e819, $d6990624, $f40e3585, $106aa070,
    $19a4c116, $1e376c08, $2748774c, $34b0bcb5, $391c0cb3, $4ed8aa4a, $5b9cca4f, $682e6ff3,
    $748f82ee, $78a5636f, $84c87814, $8cc70208, $90befffa, $a4506ceb, $bef9a3f7, $c67178f2
  );
  function ROR(X: LongWord; N: Integer): LongWord; inline;
  begin
    Result := (X shr N) or (X shl (32 - N));
  end;
var
  Msg: array of Byte;
  OrigLen, PaddedLen, BitLen: QWord;
  H0, H1, H2, H3, H4, H5, H6, H7: LongWord;
  A, B, C, D, E, F, G, H, S0, S1, Ch, Maj, Temp1, Temp2: LongWord;
  W: array[0..63] of LongWord;
  ChunkOff, i: Integer;
begin
{$PUSH}{$Q-}{$R-}
  OrigLen := Length(AText);
  PaddedLen := OrigLen + 1;
  while (PaddedLen mod 64) <> 56 do
    Inc(PaddedLen);
  PaddedLen := PaddedLen + 8;

  SetLength(Msg, PaddedLen);
  FillChar(Msg[0], PaddedLen, 0);
  if OrigLen > 0 then
    Move(AText[1], Msg[0], OrigLen);
  Msg[OrigLen] := $80;

  BitLen := OrigLen * 8;
  for i := 0 to 7 do
    Msg[PaddedLen - 1 - i] := Byte((BitLen shr (i * 8)) and $FF);

  H0 := $6a09e667;
  H1 := $bb67ae85;
  H2 := $3c6ef372;
  H3 := $a54ff53a;
  H4 := $510e527f;
  H5 := $9b05688c;
  H6 := $1f83d9ab;
  H7 := $5be0cd19;

  ChunkOff := 0;
  while ChunkOff < Integer(PaddedLen) do
  begin
    for i := 0 to 15 do
      W[i] := (LongWord(Msg[ChunkOff + i * 4]) shl 24) or
              (LongWord(Msg[ChunkOff + i * 4 + 1]) shl 16) or
              (LongWord(Msg[ChunkOff + i * 4 + 2]) shl 8) or
              LongWord(Msg[ChunkOff + i * 4 + 3]);
    for i := 16 to 63 do
    begin
      S0 := ROR(W[i - 15], 7) xor ROR(W[i - 15], 18) xor (W[i - 15] shr 3);
      S1 := ROR(W[i - 2], 17) xor ROR(W[i - 2], 19) xor (W[i - 2] shr 10);
      W[i] := W[i - 16] + S0 + W[i - 7] + S1;
    end;

    A := H0; B := H1; C := H2; D := H3;
    E := H4; F := H5; G := H6; H := H7;

    for i := 0 to 63 do
    begin
      S1 := ROR(E, 6) xor ROR(E, 11) xor ROR(E, 25);
      Ch := (E and F) xor ((not E) and G);
      Temp1 := H + S1 + Ch + K[i] + W[i];
      S0 := ROR(A, 2) xor ROR(A, 13) xor ROR(A, 22);
      Maj := (A and B) xor (A and C) xor (B and C);
      Temp2 := S0 + Maj;

      H := G;
      G := F;
      F := E;
      E := D + Temp1;
      D := C;
      C := B;
      B := A;
      A := Temp1 + Temp2;
    end;

    H0 := H0 + A; H1 := H1 + B; H2 := H2 + C; H3 := H3 + D;
    H4 := H4 + E; H5 := H5 + F; H6 := H6 + G; H7 := H7 + H;

    Inc(ChunkOff, 64);
  end;

  Result := LowerCase(
    IntToHex(H0, 8) + IntToHex(H1, 8) + IntToHex(H2, 8) + IntToHex(H3, 8) +
    IntToHex(H4, 8) + IntToHex(H5, 8) + IntToHex(H6, 8) + IntToHex(H7, 8));
{$POP}
end;

function HeroHomeDir: string;
begin
  Result := GetEnvironmentVariable('HOME');
  if Result = '' then
    Result := GetUserDir;
  Result := IncludeTrailingPathDelimiter(Result);
end;

function SanitizeHeroKey(const AName: string): string;
const
  BAD_CHARS: set of Char = ['/', '\', ':', '*', '?', '"', '<', '>', '|'];
var
  i: Integer;
begin
  Result := Trim(AName);
  for i := 1 to Length(Result) do
    if Result[i] in BAD_CHARS then
      Result[i] := '_';
end;

function MakeHeroSlug(const AName: string): string;
var
  S: string;
  i: Integer;
  LastDash: Boolean;
begin
  S := LowerCase(Trim(AName));
  Result := '';
  LastDash := True;
  for i := 1 to Length(S) do
  begin
    if S[i] in ['a'..'z', '0'..'9'] then
    begin
      Result := Result + S[i];
      LastDash := False;
    end
    else if not LastDash then
    begin
      Result := Result + '-';
      LastDash := True;
    end;
  end;
  if (Result <> '') and (Result[Length(Result)] = '-') then
    SetLength(Result, Length(Result) - 1);
end;

function GetFileSizeBytes(const APath: string): Int64;
var
  Info: TSearchRec;
begin
  Result := 0;
  if (APath <> '') and (FindFirst(APath, faAnyFile and (not faDirectory), Info) = 0) then
  begin
    Result := Info.Size;
    FindClose(Info);
  end;
end;

function TryHeroFile(const APath: string; out AOutPath: string): Boolean;
begin
  Result := False;
  AOutPath := '';
  if (APath <> '') and FileExists(APath) and (GetFileSizeBytes(APath) > 0) then
  begin
    AOutPath := APath;
    Result := True;
  end;
end;

function FindHeroicHeroInfo(const AGameName, ASubPath: string;
  out ALocalCachePath, ARemoteUrl: string): Boolean;
var
  HomeDir, HeroicDir, NormSubPath, SubBase: string;
  HeroicDirs: array[0..1] of string;
  JsonFiles: array[0..3] of string;
  ArrayKeys: array[0..3] of string;
  d, f, i: Integer;
  FullJson, ArtBg, ArtCover, CacheCandidate: string;
  Title, InstallPath, FolderName: string;
  JsonData: TJSONData;
  Arr: TJSONArray;
  Obj, InstallObj: TJSONObject;
  Matched: Boolean;
begin
  ALocalCachePath := '';
  ARemoteUrl := '';
  Result := False;
  if (Trim(AGameName) = '') and (Trim(ASubPath) = '') then Exit;

  HomeDir := HeroHomeDir;
  HeroicDirs[0] := HomeDir + '.config/heroic/';
  HeroicDirs[1] := HomeDir + '.var/app/com.heroicgameslauncher.hgl/config/heroic/';

  JsonFiles[0] := 'store_cache/legendary_library.json'; ArrayKeys[0] := 'library';
  JsonFiles[1] := 'store_cache/gog_library.json';       ArrayKeys[1] := 'games';
  JsonFiles[2] := 'store_cache/nile_library.json';      ArrayKeys[2] := 'library';
  JsonFiles[3] := 'sideload_apps/library.json';         ArrayKeys[3] := 'games';

  NormSubPath := NormalizeDiscoveryPath(ASubPath);
  if NormSubPath <> '' then
    SubBase := ExtractFileName(ExcludeTrailingPathDelimiter(NormSubPath))
  else
    SubBase := '';

  for d := Low(HeroicDirs) to High(HeroicDirs) do
  begin
    HeroicDir := IncludeTrailingPathDelimiter(HeroicDirs[d]);
    if not DirectoryExists(HeroicDir) then Continue;

    for f := Low(JsonFiles) to High(JsonFiles) do
    begin
      FullJson := HeroicDir + JsonFiles[f];
      if not FileExists(FullJson) then Continue;

      JsonData := LoadJsonFileSafe(FullJson);
      if JsonData = nil then Continue;
      try
        Arr := nil;
        if JsonData is TJSONArray then
          Arr := TJSONArray(JsonData)
        else if (JsonData is TJSONObject) and
                (TJSONObject(JsonData).Find(ArrayKeys[f]) is TJSONArray) then
          Arr := TJSONArray(TJSONObject(JsonData).Find(ArrayKeys[f]));

        if Arr = nil then Continue;

        for i := 0 to Arr.Count - 1 do
        begin
          if not (Arr.Items[i] is TJSONObject) then Continue;
          Obj := TJSONObject(Arr.Items[i]);

          Title := Trim(Obj.Get('title', ''));
          FolderName := Trim(Obj.Get('folder_name', ''));
          InstallPath := '';
          if Obj.Find('install') is TJSONObject then
          begin
            InstallObj := TJSONObject(Obj.Find('install'));
            InstallPath := NormalizeDiscoveryPath(InstallObj.Get('install_path', ''));
          end;

          Matched := ((Trim(AGameName) <> '') and SameText(Title, Trim(AGameName))) or
                     ((NormSubPath <> '') and (InstallPath <> '') and (InstallPath = NormSubPath)) or
                     ((SubBase <> '') and (FolderName <> '') and SameText(SubBase, FolderName));
          if not Matched then Continue;

          ArtBg := Trim(Obj.Get('art_background', ''));
          ArtCover := Trim(Obj.Get('art_cover', ''));

          // Prefer art_background (true widescreen hero) over art_cover
          if ArtBg <> '' then
          begin
            CacheCandidate := HeroicDir + 'images-cache/' + ComputeSha256Hex(ArtBg);
            if FileExists(CacheCandidate) and (GetFileSizeBytes(CacheCandidate) > 0) then
            begin
              ALocalCachePath := CacheCandidate;
              ARemoteUrl := ArtBg;
              Exit(True);
            end;
          end;

          if ArtCover <> '' then
          begin
            CacheCandidate := HeroicDir + 'images-cache/' + ComputeSha256Hex(ArtCover);
            if FileExists(CacheCandidate) and (GetFileSizeBytes(CacheCandidate) > 0) then
            begin
              ALocalCachePath := CacheCandidate;
              ARemoteUrl := ArtCover;
              Exit(True);
            end;
          end;

          if (ARemoteUrl = '') and (ArtBg <> '') then
            ARemoteUrl := ArtBg
          else if (ARemoteUrl = '') and (ArtCover <> '') then
            ARemoteUrl := ArtCover;

          if ARemoteUrl <> '' then
            Result := True;
        end;
      finally
        JsonData.Free;
      end;
    end;
  end;
end;

function ResolveNonSteamLocalHero(const AGameName, ASubPath, AHeroCacheDir: string;
  out AHeroPath, ARemoteUrl: string; const AShortcutId: string = ''): Boolean;
var
  HomeDir, SanitizedName, Slug, NormSubPath, Resolved: string;
  HeroicLocal, HeroicRemote: string;
  FaugusDirs: array[0..3] of string;
  LutrisDirs: array[0..1] of string;
  SteamRoots: array[0..2] of string;
  Exts: array[0..3] of string;
  FolderBases: array[0..2] of string;
  FaugusGames: TGameDiscoveryArray;
  DirPath, GridDir: string;
  i, j, fg: Integer;
  SR: TSearchRec;

  function CheckExts(const ABase: string): Boolean;
  var
    e: Integer;
  begin
    Result := False;
    for e := Low(Exts) to High(Exts) do
      if TryHeroFile(ABase + Exts[e], Resolved) then
      begin
        AHeroPath := Resolved;
        Result := True;
        Exit;
      end;
  end;

begin
  AHeroPath := '';
  ARemoteUrl := '';
  Result := False;
  if (Trim(AGameName) = '') and (Trim(ASubPath) = '') then Exit;

  HomeDir := HeroHomeDir;
  SanitizedName := SanitizeHeroKey(AGameName);
  Slug := MakeHeroSlug(AGameName);
  NormSubPath := NormalizeDiscoveryPath(ASubPath);

  Exts[0] := '.jpg';
  Exts[1] := '.png';
  Exts[2] := '.jpeg';
  Exts[3] := '.webp';

  // 1. Goverlay hero cache
  if (AHeroCacheDir <> '') and DirectoryExists(AHeroCacheDir) then
  begin
    DirPath := IncludeTrailingPathDelimiter(AHeroCacheDir);
    if (SanitizedName <> '') and CheckExts(DirPath + SanitizedName) then Exit(True);
    if (Trim(AGameName) <> '') and (SanitizedName <> Trim(AGameName)) and
       CheckExts(DirPath + Trim(AGameName)) then Exit(True);
  end;

  // 2. Heroic Games Launcher (images-cache/<sha256(art_background | art_cover)>)
  HeroicLocal := '';
  HeroicRemote := '';
  if FindHeroicHeroInfo(AGameName, ASubPath, HeroicLocal, HeroicRemote) then
  begin
    ARemoteUrl := HeroicRemote;
    if HeroicLocal <> '' then
    begin
      AHeroPath := HeroicLocal;
      Exit(True);
    end;
  end;

  // 3. Faugus Launcher banners (native and Flatpak)
  FaugusDirs[0] := HomeDir + '.local/share/faugus-launcher/';
  FaugusDirs[1] := HomeDir + '.config/faugus-launcher/';
  FaugusDirs[2] := HomeDir + '.var/app/io.github.Faugus.faugus-launcher/data/faugus-launcher/';
  FaugusDirs[3] := HomeDir + '.var/app/io.github.Faugus.faugus-launcher/config/faugus-launcher/';
  for i := Low(FaugusDirs) to High(FaugusDirs) do
  begin
    DirPath := IncludeTrailingPathDelimiter(FaugusDirs[i]);
    if not DirectoryExists(DirPath) then Continue;

    if (Trim(AGameName) <> '') and CheckExts(DirPath + 'banners/' + Trim(AGameName)) then Exit(True);
    if (SanitizedName <> '') and CheckExts(DirPath + 'banners/' + SanitizedName) then Exit(True);
    if (Slug <> '') and CheckExts(DirPath + 'banners/' + Slug) then Exit(True);

    if FileExists(DirPath + 'games.json') then
    begin
      SetLength(FaugusGames, 0);
      ParseFaugusGamesJson(DirPath + 'games.json', FaugusGames);
      for fg := 0 to High(FaugusGames) do
      begin
        if SameText(FaugusGames[fg].Name, Trim(AGameName)) or
           ((NormSubPath <> '') and (FaugusGames[fg].SubPath = NormSubPath)) then
        begin
          if FaugusGames[fg].AppID <> '' then
          begin
            for j := Low(FaugusDirs) to High(FaugusDirs) do
              if CheckExts(IncludeTrailingPathDelimiter(FaugusDirs[j]) + 'banners/' + FaugusGames[fg].AppID) then
                Exit(True);
          end;
        end;
      end;
    end;
  end;

  // 4. Lutris banners (native and Flatpak)
  LutrisDirs[0] := HomeDir + '.local/share/lutris/';
  LutrisDirs[1] := HomeDir + '.var/app/net.lutris.Lutris/data/lutris/';
  for i := Low(LutrisDirs) to High(LutrisDirs) do
  begin
    DirPath := IncludeTrailingPathDelimiter(LutrisDirs[i]);
    if not DirectoryExists(DirPath) then Continue;
    if (Slug <> '') and CheckExts(DirPath + 'banners/' + Slug) then Exit(True);
    if (SanitizedName <> '') and CheckExts(DirPath + 'banners/' + SanitizedName) then Exit(True);
  end;

  // 5. Steam non-Steam shortcut custom grid (*_hero.{png,jpg})
  if Trim(AShortcutId) <> '' then
  begin
    SteamRoots[0] := HomeDir + '.local/share/Steam/userdata/';
    SteamRoots[1] := HomeDir + '.steam/steam/userdata/';
    SteamRoots[2] := HomeDir + '.var/app/com.valvesoftware.Steam/.local/share/Steam/userdata/';
    for i := Low(SteamRoots) to High(SteamRoots) do
    begin
      DirPath := IncludeTrailingPathDelimiter(SteamRoots[i]);
      if not DirectoryExists(DirPath) then Continue;
      if FindFirst(DirPath + '*', faDirectory, SR) = 0 then
      begin
        try
          repeat
            if (SR.Name <> '.') and (SR.Name <> '..') and
               ((SR.Attr and faDirectory) = faDirectory) then
            begin
              GridDir := DirPath + SR.Name + '/config/grid/';
              if TryHeroFile(GridDir + AShortcutId + '_hero.png', Resolved) or
                 TryHeroFile(GridDir + AShortcutId + '_hero.jpg', Resolved) then
              begin
                AHeroPath := Resolved;
                Exit(True);
              end;
            end;
          until FindNext(SR) <> 0;
        finally
          FindClose(SR);
        end;
      end;
    end;
  end;

  // 6. Game install folder (hero / banner / background)
  if (ASubPath <> '') and DirectoryExists(ASubPath) then
  begin
    DirPath := IncludeTrailingPathDelimiter(ASubPath);
    FolderBases[0] := 'hero';
    FolderBases[1] := 'banner';
    FolderBases[2] := 'background';
    for i := Low(FolderBases) to High(FolderBases) do
      if CheckExts(DirPath + FolderBases[i]) then
        Exit(True);
  end;
end;

end.
