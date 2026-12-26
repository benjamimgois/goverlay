unit appimage_manager;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, BaseUnix, Process, IniFiles, FileUtil, StrUtils,
  fpjson, jsonparser, Forms, Controls, Graphics, StdCtrls, ComCtrls, Dialogs, LCLIntf,
  configmanager;

const
  APPIMAGE_CONFIG_SECTION = 'AppImage';
  APPIMAGE_KEY_PROMPT_DISMISSED = 'IntegrationPromptDismissed';
  APPIMAGE_STABLE_SUBPATH = 'Applications/Goverlay.AppImage';
  APPIMAGE_DESKTOP_FILENAME = 'io.github.benjamimgois.goverlay.desktop';
  APPIMAGE_ICON_FILENAME = 'io.github.benjamimgois.goverlay.png';
  APPIMAGE_ICON_RELPATH = '.local/share/icons/hicolor/512x512/apps/' + APPIMAGE_ICON_FILENAME;
  APPIMAGE_DESKTOP_RELPATH = '.local/share/applications/' + APPIMAGE_DESKTOP_FILENAME;
  APPIMAGE_RELEASES_API_BASE = 'https://api.github.com/repos/benjamimgois/goverlay/releases/';

type
  TAppImageReleaseAsset = record
    DownloadUrl: string;
    Sha256Url: string;
    ExpectedSha256: string;
    AssetName: string;
    AssetSize: Int64;
    ErrorMessage: string;
  end;

  TAppImageProgressProc = procedure(ADownloaded, ATotal: Int64; const AStatus: string) of object;
  TAppImageFinishedProc = procedure(ASuccess, ACancelled: Boolean; const AError: string) of object;

  { TAppImageUpdateThread }
  TAppImageUpdateThread = class(TThread)
  private
    FTargetAppImage: string;
    FVersionTag: string;
    FOnProgress: TAppImageProgressProc;
    FOnFinished: TAppImageFinishedProc;
    FDownloaded: Int64;
    FTotal: Int64;
    FStatus: string;
    FSuccess: Boolean;
    FCancelled: Boolean;
    FErrorMsg: string;
    procedure SyncProgress;
    procedure SyncFinished;
    procedure ReportProgress(ADownloaded, ATotal: Int64; const AStatus: string);
  protected
    procedure Execute; override;
  public
    constructor Create(const ATargetAppImage, AVersionTag: string;
      AOnProgress: TAppImageProgressProc; AOnFinished: TAppImageFinishedProc);
  end;

function GetHostArchName: string;
function GetCurrentAppImagePath: string;
function GetStableAppImagePath(const AHomeDir: string = ''): string;
function IsWritableAppImage(const AAppImagePath: string = ''): Boolean;
function IsIntegrationPromptDismissed(const AConfigPath: string = ''): Boolean;
procedure SetIntegrationPromptDismissed(ADismissed: Boolean; const AConfigPath: string = '');
function HasExistingDesktopIntegration(const AAppImagePath: string; const AAppsDir: string = ''): Boolean;
function ShouldShowIntegrationPrompt(const AAppImagePath: string = '';
  const AHomeDir: string = ''; const AConfigPath: string = ''): Boolean;
function IsSteamInstalled(const AHomeDir: string = ''): Boolean;
function IsSteamProcessRunning: Boolean;
function ShutdownSteamAndWait(ATimeoutMs: Integer = 15000): Boolean;

function ParseSha256Text(const AText: string): string;
function ParseAppImageReleaseJson(const AJsonText, AHostArch: string;
  out AAsset: TAppImageReleaseAsset): Boolean;
function ResolveAppImageReleaseAsset(const AVersionTag: string;
  out AAsset: TAppImageReleaseAsset; const AHostArch: string = ''): Boolean;
function ComputeFileSha256(const AFilePath: string): string;
function VerifyAppImageFile(const AFilePath, AExpectedSha256: string;
  out AError: string): Boolean;
function ApplyAppImageUpdate(const AStagedFile, ATargetAppImage: string;
  out AError: string): Boolean;

function InstallDesktopIntegration(const ASourceAppImage, AAppBaseDir: string;
  out AStablePath, AError: string; const AHomeDir: string = ''): Boolean;
function CreateSteamShortcutForAppImage(const ATargetExe, AAppBaseDir: string;
  out AOutputMsg: string): Boolean;
procedure RelaunchAppImage(const AAppImagePath: string);

procedure ShowAppImageSelfUpdateDialog(AOwner: TComponent;
  const ATargetAppImage, AVersionTag, AReleaseUrl: string);
procedure ShowAppImageIntegrationDialog(AOwner: TComponent; const AAppBaseDir: string);

implementation

function ResolveEffectiveHomeDir(const AHomeDir: string): string;
begin
  if AHomeDir <> '' then
    Result := IncludeTrailingPathDelimiter(AHomeDir)
  else
    Result := IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME'));
end;

function ResolveEffectiveConfigPath(const AConfigPath: string): string;
begin
  if AConfigPath <> '' then
    Result := AConfigPath
  else
    Result := TConfigManager.GetConfigFilePath;
end;

function ResolveEffectiveAppImagePath(const AAppImagePath: string): string;
begin
  if AAppImagePath <> '' then
    Result := AAppImagePath
  else
    Result := GetCurrentAppImagePath;
end;

function GetHostArchName: string;
begin
  {$IFDEF CPUAARCH64}
  Result := 'aarch64';
  {$ELSE}
  Result := 'x86_64';
  {$ENDIF}
end;

function GetCurrentAppImagePath: string;
begin
  Result := Trim(GetEnvironmentVariable('APPIMAGE'));
end;

function GetStableAppImagePath(const AHomeDir: string): string;
begin
  Result := ResolveEffectiveHomeDir(AHomeDir) + APPIMAGE_STABLE_SUBPATH;
end;

function IsWritableAppImage(const AAppImagePath: string): Boolean;
var
  TargetPath, ParentDir: string;
begin
  Result := False;
  TargetPath := ResolveEffectiveAppImagePath(AAppImagePath);
  if (TargetPath = '') or (not FileExists(TargetPath)) then
    Exit;
  ParentDir := ExtractFileDir(TargetPath);
  if ParentDir = '' then
    ParentDir := '.';
  Result := (fpAccess(PChar(TargetPath), W_OK) = 0) and
            (fpAccess(PChar(ParentDir), W_OK) = 0);
end;

function IsIntegrationPromptDismissed(const AConfigPath: string): Boolean;
var
  Ini: TIniFile;
  CfgPath: string;
begin
  Result := False;
  CfgPath := ResolveEffectiveConfigPath(AConfigPath);
  if (CfgPath = '') or (not FileExists(CfgPath)) then
    Exit;
  try
    Ini := TIniFile.Create(CfgPath);
    try
      Result := Ini.ReadBool(APPIMAGE_CONFIG_SECTION, APPIMAGE_KEY_PROMPT_DISMISSED, False);
    finally
      Ini.Free;
    end;
  except
    Result := False;
  end;
end;

procedure SetIntegrationPromptDismissed(ADismissed: Boolean; const AConfigPath: string);
var
  Ini: TIniFile;
  CfgPath, CfgDir: string;
begin
  CfgPath := ResolveEffectiveConfigPath(AConfigPath);
  if CfgPath = '' then
    Exit;
  CfgDir := ExtractFileDir(CfgPath);
  if (CfgDir <> '') and (not DirectoryExists(CfgDir)) then
    ForceDirectories(CfgDir);
  try
    Ini := TIniFile.Create(CfgPath);
    try
      Ini.WriteBool(APPIMAGE_CONFIG_SECTION, APPIMAGE_KEY_PROMPT_DISMISSED, ADismissed);
      Ini.UpdateFile;
    finally
      Ini.Free;
    end;
  except
  end;
end;

function HasExistingDesktopIntegration(const AAppImagePath: string;
  const AAppsDir: string): Boolean;
var
  DirToScan, TargetNorm, TargetBase, LowerLine, LowerTarget, LowerBase: string;
  SR: TSearchRec;
  Lines: TStringList;
  i: Integer;
  IsExecMatch, IsGearLeverGoverlay: Boolean;
begin
  Result := False;
  if AAppImagePath = '' then
    Exit;
  if AAppsDir <> '' then
    DirToScan := IncludeTrailingPathDelimiter(AAppsDir)
  else
    DirToScan := ResolveEffectiveHomeDir('') + '.local/share/applications/';
  if not DirectoryExists(DirToScan) then
    Exit;

  TargetNorm := ExpandFileName(AAppImagePath);
  TargetBase := ExtractFileName(TargetNorm);
  LowerTarget := LowerCase(TargetNorm);
  LowerBase := LowerCase(TargetBase);

  if FindFirst(DirToScan + '*.desktop', faAnyFile and not faDirectory, SR) = 0 then
  begin
    try
      repeat
        Lines := TStringList.Create;
        try
          try
            Lines.LoadFromFile(DirToScan + SR.Name);
          except
            Continue;
          end;
          IsGearLeverGoverlay := Pos('goverlay', LowerCase(SR.Name)) > 0;
          for i := 0 to Lines.Count - 1 do
          begin
            LowerLine := LowerCase(Trim(Lines[i]));
            if Pos('exec=', LowerLine) = 1 then
            begin
              IsExecMatch := (Pos(LowerTarget, LowerLine) > 0) or
                             ((LowerBase <> '') and (Pos('gearlever', LowerLine) > 0) and IsGearLeverGoverlay) or
                             ((LowerBase <> '') and (Pos('/' + LowerBase, LowerLine) > 0) and IsGearLeverGoverlay);
              if IsExecMatch then
              begin
                Result := True;
                Exit;
              end;
            end;
          end;
        finally
          Lines.Free;
        end;
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;
end;

function ShouldShowIntegrationPrompt(const AAppImagePath: string;
  const AHomeDir: string; const AConfigPath: string): Boolean;
var
  CurrentPath, StablePath, AppsDir: string;
begin
  Result := False;
  CurrentPath := ResolveEffectiveAppImagePath(AAppImagePath);
  if (CurrentPath = '') or (not FileExists(CurrentPath)) then
    Exit;
  if IsIntegrationPromptDismissed(AConfigPath) then
    Exit;
  StablePath := ExpandFileName(GetStableAppImagePath(AHomeDir));
  if SameText(ExpandFileName(CurrentPath), StablePath) then
    Exit;
  AppsDir := ResolveEffectiveHomeDir(AHomeDir) + '.local/share/applications/';
  if HasExistingDesktopIntegration(CurrentPath, AppsDir) then
    Exit;
  Result := True;
end;

function IsSteamInstalled(const AHomeDir: string): Boolean;
var
  Home: string;
begin
  Home := ResolveEffectiveHomeDir(AHomeDir);
  Result := DirectoryExists(Home + '.local/share/Steam') or
            DirectoryExists(Home + '.steam/steam') or
            DirectoryExists(Home + '.var/app/com.valvesoftware.Steam');
end;

function IsSteamProcessRunning: Boolean;
var
  SR: TSearchRec;
  Pid: Integer;
  CommPath: string;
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
              try
                SL.LoadFromFile(CommPath);
                if (SL.Count > 0) and (Trim(SL[0]) = 'steam') then
                begin
                  Result := True;
                  Break;
                end;
              except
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

function ShutdownSteamAndWait(ATimeoutMs: Integer): Boolean;
var
  SteamBin: string;
  Proc: TProcess;
  Elapsed: Integer;
begin
  if not IsSteamProcessRunning then
    Exit(True);

  SteamBin := FindDefaultExecutablePath('steam');
  if SteamBin <> '' then
  begin
    Proc := TProcess.Create(nil);
    try
      Proc.Executable := SteamBin;
      Proc.Parameters.Add('-shutdown');
      Proc.Options := [];
      try
        Proc.Execute;
      except
      end;
    finally
      Proc.Free;
    end;
  end;

  Elapsed := 0;
  while Elapsed < ATimeoutMs do
  begin
    Sleep(300);
    Inc(Elapsed, 300);
    if not IsSteamProcessRunning then
      Exit(True);
  end;
  Result := not IsSteamProcessRunning;
end;

function IsHex64(const S: string): Boolean;
var
  i: Integer;
  C: Char;
begin
  if Length(S) <> 64 then
    Exit(False);
  for i := 1 to 64 do
  begin
    C := S[i];
    if not (C in ['0'..'9', 'a'..'f', 'A'..'F']) then
      Exit(False);
  end;
  Result := True;
end;

function ParseSha256Text(const AText: string): string;
var
  Cleaned, Token: string;
  i, Len: Integer;
begin
  Result := '';
  Cleaned := Trim(AText);
  if Cleaned = '' then
    Exit;
  if AnsiStartsText('sha256:', Cleaned) then
    Delete(Cleaned, 1, 7);
  Len := Length(Cleaned);
  i := 1;
  while i <= Len do
  begin
    while (i <= Len) and (Cleaned[i] in [' ', #9, #13, #10]) do
      Inc(i);
    Token := '';
    while (i <= Len) and not (Cleaned[i] in [' ', #9, #13, #10]) do
    begin
      Token := Token + Cleaned[i];
      Inc(i);
    end;
    if IsHex64(Token) then
      Exit(LowerCase(Token));
  end;
end;

function ParseAppImageReleaseJson(const AJsonText, AHostArch: string;
  out AAsset: TAppImageReleaseAsset): Boolean;
var
  JSONData, AssetsNode: TJSONData;
  RootObj, ItemObj: TJSONObject;
  AssetsArr: TJSONArray;
  i: Integer;
  NameStr, UrlStr, DigestStr, TargetSuffix, ExpectedShaName: string;
  SizeVal: Int64;
begin
  Result := False;
  FillChar(AAsset, SizeOf(AAsset), 0);
  if (Trim(AJsonText) = '') or (Trim(AHostArch) = '') then
  begin
    AAsset.ErrorMessage := 'Empty release metadata or architecture.';
    Exit;
  end;

  TargetSuffix := '-' + LowerCase(AHostArch) + '.appimage';
  try
    JSONData := GetJSON(AJsonText);
  except
    on E: Exception do
    begin
      AAsset.ErrorMessage := 'Failed to parse release JSON: ' + E.Message;
      Exit;
    end;
  end;

  try
    if not (JSONData is TJSONObject) then
    begin
      AAsset.ErrorMessage := 'Unexpected GitHub release JSON format.';
      Exit;
    end;
    RootObj := TJSONObject(JSONData);
    AssetsNode := RootObj.Find('assets');
    if (AssetsNode = nil) or not (AssetsNode is TJSONArray) then
    begin
      AAsset.ErrorMessage := 'Release JSON contains no assets.';
      Exit;
    end;
    AssetsArr := TJSONArray(AssetsNode);

    // First pass: locate matching AppImage asset
    for i := 0 to AssetsArr.Count - 1 do
    begin
      if not (AssetsArr.Items[i] is TJSONObject) then
        Continue;
      ItemObj := TJSONObject(AssetsArr.Items[i]);
      NameStr := ItemObj.Get('name', '');
      if (Pos('goverlay-', LowerCase(NameStr)) = 1) and
         AnsiEndsText(TargetSuffix, NameStr) then
      begin
        UrlStr := ItemObj.Get('browser_download_url', '');
        DigestStr := ItemObj.Get('digest', '');
        SizeVal := ItemObj.Get('size', Int64(0));
        if UrlStr <> '' then
        begin
          AAsset.AssetName := NameStr;
          AAsset.DownloadUrl := UrlStr;
          AAsset.AssetSize := SizeVal;
          AAsset.ExpectedSha256 := ParseSha256Text(DigestStr);
          Result := True;
          Break;
        end;
      end;
    end;

    if not Result then
    begin
      AAsset.ErrorMessage := Format('No AppImage asset found for architecture %s.', [AHostArch]);
      Exit;
    end;

    // Second pass: locate matching .sha256 sidecar asset
    ExpectedShaName := LowerCase(AAsset.AssetName) + '.sha256';
    for i := 0 to AssetsArr.Count - 1 do
    begin
      if not (AssetsArr.Items[i] is TJSONObject) then
        Continue;
      ItemObj := TJSONObject(AssetsArr.Items[i]);
      NameStr := ItemObj.Get('name', '');
      if LowerCase(NameStr) = ExpectedShaName then
      begin
        AAsset.Sha256Url := ItemObj.Get('browser_download_url', '');
        Break;
      end;
    end;
  finally
    JSONData.Free;
  end;
end;

function FetchUrlText(const AUrl: string; out ABody: string): Boolean;
var
  Params: array of string;
begin
  ABody := '';
  Params := [
    '-fsSL',
    '-H', 'Accept: application/vnd.github.v3+json',
    '-H', 'User-Agent: Goverlay',
    AUrl
  ];
  try
    Result := RunCommand('curl', Params, ABody, [poStderrToOutPut]) and (Trim(ABody) <> '');
  except
    Result := False;
  end;
end;

function ResolveAppImageReleaseAsset(const AVersionTag: string;
  out AAsset: TAppImageReleaseAsset; const AHostArch: string): Boolean;
var
  Arch, CleanTag, ApiUrl, JsonText, ShaText: string;
  GotJson: Boolean;
begin
  Result := False;
  FillChar(AAsset, SizeOf(AAsset), 0);
  if AHostArch <> '' then
    Arch := AHostArch
  else
    Arch := GetHostArchName;

  CleanTag := Trim(AVersionTag);
  if CleanTag = '' then
  begin
    ApiUrl := APPIMAGE_RELEASES_API_BASE + 'latest';
    GotJson := FetchUrlText(ApiUrl, JsonText);
  end
  else
  begin
    ApiUrl := APPIMAGE_RELEASES_API_BASE + 'tags/' + CleanTag;
    GotJson := FetchUrlText(ApiUrl, JsonText);
    if (not GotJson) and (not AnsiStartsText('v', CleanTag)) then
    begin
      ApiUrl := APPIMAGE_RELEASES_API_BASE + 'tags/v' + CleanTag;
      GotJson := FetchUrlText(ApiUrl, JsonText);
    end;
  end;

  if not GotJson then
  begin
    AAsset.ErrorMessage := 'Failed to query GitHub Releases API.';
    Exit;
  end;

  if not ParseAppImageReleaseJson(JsonText, Arch, AAsset) then
    Exit;

  if (AAsset.ExpectedSha256 = '') and (AAsset.Sha256Url <> '') then
  begin
    if FetchUrlText(AAsset.Sha256Url, ShaText) then
      AAsset.ExpectedSha256 := ParseSha256Text(ShaText);
  end;

  if not IsHex64(AAsset.ExpectedSha256) then
  begin
    AAsset.ErrorMessage := 'Could not resolve a valid SHA-256 checksum for the release asset.';
    Exit;
  end;

  Result := True;
end;

function ComputeFileSha256(const AFilePath: string): string;
var
  Output: string;
begin
  Result := '';
  if not FileExists(AFilePath) then
    Exit;
  try
    if RunCommand('sha256sum', [AFilePath], Output, []) then
      Result := ParseSha256Text(Output);
  except
    Result := '';
  end;
end;

function VerifyAppImageFile(const AFilePath, AExpectedSha256: string;
  out AError: string): Boolean;
var
  FS: TFileStream;
  Magic: array[0..3] of Byte;
  ActualSha, ExpectedNorm: string;
begin
  Result := False;
  AError := '';

  if not FileExists(AFilePath) then
  begin
    AError := 'Downloaded AppImage file does not exist.';
    Exit;
  end;

  try
    FS := TFileStream.Create(AFilePath, fmOpenRead or fmShareDenyNone);
    try
      if FS.Size <= 0 then
      begin
        AError := 'Downloaded AppImage file is empty.';
        Exit;
      end;
      if FS.Size < 4 then
      begin
        AError := 'Downloaded file is too small to be a valid AppImage.';
        Exit;
      end;
      FS.ReadBuffer(Magic, 4);
      if (Magic[0] <> $7F) or (Magic[1] <> Ord('E')) or
         (Magic[2] <> Ord('L')) or (Magic[3] <> Ord('F')) then
      begin
        AError := 'Downloaded file is not a valid ELF executable.';
        Exit;
      end;
    finally
      FS.Free;
    end;
  except
    on E: Exception do
    begin
      AError := 'Failed to read downloaded AppImage: ' + E.Message;
      Exit;
    end;
  end;

  ExpectedNorm := ParseSha256Text(AExpectedSha256);
  if not IsHex64(ExpectedNorm) then
  begin
    AError := 'Invalid expected SHA-256 checksum.';
    Exit;
  end;

  ActualSha := ComputeFileSha256(AFilePath);
  if ActualSha = '' then
  begin
    AError := 'Failed to compute SHA-256 checksum of downloaded AppImage.';
    Exit;
  end;

  if not SameText(ActualSha, ExpectedNorm) then
  begin
    AError := 'SHA-256 checksum mismatch for downloaded AppImage.';
    Exit;
  end;

  Result := True;
end;

function ApplyAppImageUpdate(const AStagedFile, ATargetAppImage: string;
  out AError: string): Boolean;
begin
  Result := False;
  AError := '';
  if not FileExists(AStagedFile) then
  begin
    AError := 'Staged AppImage file is missing.';
    Exit;
  end;
  if fpChmod(PChar(AStagedFile), $1ED) <> 0 then
  begin
    AError := 'Failed to mark the updated AppImage as executable.';
    Exit;
  end;
  if fpRename(PChar(AStagedFile), PChar(ATargetAppImage)) <> 0 then
  begin
    AError := 'Failed to replace the existing AppImage atomically.';
    Exit;
  end;
  Result := True;
end;

{ TAppImageUpdateThread }

constructor TAppImageUpdateThread.Create(const ATargetAppImage, AVersionTag: string;
  AOnProgress: TAppImageProgressProc; AOnFinished: TAppImageFinishedProc);
begin
  inherited Create(True);
  FreeOnTerminate := False;
  FTargetAppImage := ATargetAppImage;
  FVersionTag := AVersionTag;
  FOnProgress := AOnProgress;
  FOnFinished := AOnFinished;
  FSuccess := False;
  FCancelled := False;
  FErrorMsg := '';
end;

procedure TAppImageUpdateThread.SyncProgress;
begin
  if Assigned(FOnProgress) then
    FOnProgress(FDownloaded, FTotal, FStatus);
end;

procedure TAppImageUpdateThread.SyncFinished;
begin
  if Assigned(FOnFinished) then
    FOnFinished(FSuccess, FCancelled, FErrorMsg);
end;

procedure TAppImageUpdateThread.ReportProgress(ADownloaded, ATotal: Int64;
  const AStatus: string);
begin
  FDownloaded := ADownloaded;
  FTotal := ATotal;
  FStatus := AStatus;
  Synchronize(@SyncProgress);
end;

procedure TAppImageUpdateThread.Execute;
var
  Asset: TAppImageReleaseAsset;
  StagedPath, ErrMsg: string;
  Proc: TProcess;
  CurSize: Int64;
  SR: TSearchRec;
begin
  StagedPath := FTargetAppImage + '.new';
  ReportProgress(0, 0, 'Resolving release asset...');

  if not ResolveAppImageReleaseAsset(FVersionTag, Asset) then
  begin
    FErrorMsg := Asset.ErrorMessage;
    Synchronize(@SyncFinished);
    Exit;
  end;

  if Terminated then
  begin
    FCancelled := True;
    Synchronize(@SyncFinished);
    Exit;
  end;

  if FileExists(StagedPath) then
    SysUtils.DeleteFile(StagedPath);

  ReportProgress(0, Asset.AssetSize, 'Downloading ' + Asset.AssetName + '...');

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FindDefaultExecutablePath('curl');
    if Proc.Executable = '' then
    begin
      FErrorMsg := 'curl is required to download updates.';
      Synchronize(@SyncFinished);
      Exit;
    end;
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add('-L');
    Proc.Parameters.Add('-sS');
    Proc.Parameters.Add('-o');
    Proc.Parameters.Add(StagedPath);
    Proc.Parameters.Add(Asset.DownloadUrl);
    Proc.Options := [];
    try
      Proc.Execute;
    except
      on E: Exception do
      begin
        FErrorMsg := 'Failed to start download: ' + E.Message;
        Synchronize(@SyncFinished);
        Exit;
      end;
    end;

    while Proc.Running do
    begin
      if Terminated then
      begin
        Proc.Terminate(0);
        Proc.WaitOnExit;
        if FileExists(StagedPath) then
          SysUtils.DeleteFile(StagedPath);
        FCancelled := True;
        Synchronize(@SyncFinished);
        Exit;
      end;
      CurSize := 0;
      if FindFirst(StagedPath, faAnyFile, SR) = 0 then
      begin
        CurSize := SR.Size;
        FindClose(SR);
      end;
      ReportProgress(CurSize, Asset.AssetSize, 'Downloading ' + Asset.AssetName + '...');
      Sleep(150);
    end;

    if Proc.ExitStatus <> 0 then
    begin
      if FileExists(StagedPath) then
        SysUtils.DeleteFile(StagedPath);
      FErrorMsg := Format('Download failed (curl exit code %d).', [Proc.ExitStatus]);
      Synchronize(@SyncFinished);
      Exit;
    end;
  finally
    Proc.Free;
  end;

  if Terminated then
  begin
    if FileExists(StagedPath) then
      SysUtils.DeleteFile(StagedPath);
    FCancelled := True;
    Synchronize(@SyncFinished);
    Exit;
  end;

  ReportProgress(Asset.AssetSize, Asset.AssetSize, 'Verifying integrity...');
  if not VerifyAppImageFile(StagedPath, Asset.ExpectedSha256, ErrMsg) then
  begin
    if FileExists(StagedPath) then
      SysUtils.DeleteFile(StagedPath);
    FErrorMsg := ErrMsg;
    Synchronize(@SyncFinished);
    Exit;
  end;

  ReportProgress(Asset.AssetSize, Asset.AssetSize, 'Applying update...');
  if not ApplyAppImageUpdate(StagedPath, FTargetAppImage, ErrMsg) then
  begin
    if FileExists(StagedPath) then
      SysUtils.DeleteFile(StagedPath);
    FErrorMsg := ErrMsg;
    Synchronize(@SyncFinished);
    Exit;
  end;

  FSuccess := True;
  ReportProgress(Asset.AssetSize, Asset.AssetSize, 'Update complete.');
  Synchronize(@SyncFinished);
end;

function InstallDesktopIntegration(const ASourceAppImage, AAppBaseDir: string;
  out AStablePath, AError: string; const AHomeDir: string): Boolean;
var
  Home, AppsBinDir, DesktopDir, IconDir, TmpTarget, IconSrc, IconDst, DesktopPath: string;
  DesktopLines: TStringList;
begin
  Result := False;
  AError := '';
  Home := ResolveEffectiveHomeDir(AHomeDir);
  AStablePath := GetStableAppImagePath(Home);

  if (ASourceAppImage = '') or (not FileExists(ASourceAppImage)) then
  begin
    AError := 'Source AppImage file does not exist.';
    Exit;
  end;

  AppsBinDir := ExtractFileDir(AStablePath);
  DesktopDir := Home + '.local/share/applications';
  IconDir := Home + '.local/share/icons/hicolor/512x512/apps';
  TmpTarget := AStablePath + '.tmp';

  if (not DirectoryExists(AppsBinDir)) and (not ForceDirectories(AppsBinDir)) then
  begin
    AError := 'Failed to create directory: ' + AppsBinDir;
    Exit;
  end;
  if (not DirectoryExists(DesktopDir)) and (not ForceDirectories(DesktopDir)) then
  begin
    AError := 'Failed to create directory: ' + DesktopDir;
    Exit;
  end;
  if (not DirectoryExists(IconDir)) and (not ForceDirectories(IconDir)) then
  begin
    AError := 'Failed to create directory: ' + IconDir;
    Exit;
  end;

  if FileExists(TmpTarget) then
    SysUtils.DeleteFile(TmpTarget);

  try
    if not CopyFile(ASourceAppImage, TmpTarget, [cffOverwriteFile]) then
    begin
      AError := 'Failed to copy AppImage to ' + AStablePath;
      if FileExists(TmpTarget) then
        SysUtils.DeleteFile(TmpTarget);
      Exit;
    end;
  except
    on E: Exception do
    begin
      AError := 'Failed to copy AppImage: ' + E.Message;
      if FileExists(TmpTarget) then
        SysUtils.DeleteFile(TmpTarget);
      Exit;
    end;
  end;

  if fpChmod(PChar(TmpTarget), $1ED) <> 0 then
  begin
    AError := 'Failed to set executable permissions on ' + AStablePath;
    SysUtils.DeleteFile(TmpTarget);
    Exit;
  end;

  if fpRename(PChar(TmpTarget), PChar(AStablePath)) <> 0 then
  begin
    AError := 'Failed to finalize AppImage at ' + AStablePath;
    SysUtils.DeleteFile(TmpTarget);
    Exit;
  end;

  // Install icon if available
  IconSrc := IncludeTrailingPathDelimiter(AAppBaseDir) + 'data/icons/512x512/goverlay.png';
  if not FileExists(IconSrc) then
    IconSrc := ExtractFilePath(Application.ExeName) + 'data/icons/512x512/goverlay.png';
  if FileExists(IconSrc) then
  begin
    IconDst := Home + APPIMAGE_ICON_RELPATH;
    try
      CopyFile(IconSrc, IconDst, [cffOverwriteFile]);
    except
    end;
  end;

  DesktopPath := Home + APPIMAGE_DESKTOP_RELPATH;
  DesktopLines := TStringList.Create;
  try
    DesktopLines.Add('[Desktop Entry]');
    DesktopLines.Add('Name=Goverlay');
    DesktopLines.Add('GenericName=Gaming Overlay Settings');
    DesktopLines.Add('Comment=Linux gaming tools, made easy');
    DesktopLines.Add('Exec="' + AStablePath + '"');
    DesktopLines.Add('Icon=io.github.benjamimgois.goverlay');
    DesktopLines.Add('StartupWMClass=goverlay');
    DesktopLines.Add('Terminal=false');
    DesktopLines.Add('Type=Application');
    DesktopLines.Add('Categories=Game;');
    DesktopLines.Add('Keywords=MangoHud;vkBasalt;msi;afterburner;OptiScaler;tweaks');
    try
      DesktopLines.SaveToFile(DesktopPath);
    except
      on E: Exception do
      begin
        AError := 'Failed to write desktop entry: ' + E.Message;
        Exit;
      end;
    end;
  finally
    DesktopLines.Free;
  end;

  Result := True;
end;

function CreateSteamShortcutForAppImage(const ATargetExe, AAppBaseDir: string;
  out AOutputMsg: string): Boolean;
var
  BaseDir, ExeDir, PythonScript, IconPath, GridDir, PythonBin: string;
  Proc: TProcess;
  OutputList: TStringList;
begin
  Result := False;
  AOutputMsg := '';
  BaseDir := IncludeTrailingPathDelimiter(AAppBaseDir);
  ExeDir := ExtractFilePath(Application.ExeName);

  PythonBin := FindDefaultExecutablePath('python3');
  if PythonBin = '' then
  begin
    AOutputMsg := 'python3 is not installed. Steam shortcut could not be created automatically.';
    Exit;
  end;

  PythonScript := BaseDir + 'assets/goverlay-steam-shortcut.py';
  if not FileExists(PythonScript) then
    PythonScript := ExeDir + 'assets/goverlay-steam-shortcut.py';
  if not FileExists(PythonScript) then
    PythonScript := ExeDir + 'goverlay-steam-shortcut.py';
  if not FileExists(PythonScript) then
  begin
    AOutputMsg := 'Steam shortcut helper script was not found.';
    Exit;
  end;

  IconPath := BaseDir + 'data/icons/512x512/goverlay.png';
  if not FileExists(IconPath) then
    IconPath := ExeDir + 'data/icons/512x512/goverlay.png';
  if not FileExists(IconPath) then
    IconPath := ExeDir + 'icons/512x512/goverlay.png';

  GridDir := BaseDir + 'data/steam_grid';
  if not DirectoryExists(GridDir) then
    GridDir := ExeDir + 'data/steam_grid';
  if not DirectoryExists(GridDir) then
    GridDir := ExeDir + 'steam_grid';

  Proc := TProcess.Create(nil);
  OutputList := TStringList.Create;
  try
    Proc.Executable := PythonBin;
    Proc.Parameters.Add(PythonScript);
    Proc.Parameters.Add('add');
    Proc.Parameters.Add(ATargetExe);
    if FileExists(IconPath) then
      Proc.Parameters.Add(IconPath)
    else
      Proc.Parameters.Add('');
    if DirectoryExists(GridDir) then
      Proc.Parameters.Add(GridDir);

    Proc.Options := [poUsePipes, poStderrToOutPut];
    try
      Proc.Execute;
      Proc.WaitOnExit;
      OutputList.LoadFromStream(Proc.Output);
      AOutputMsg := Trim(OutputList.Text);
      Result := Proc.ExitStatus = 0;
    except
      on E: Exception do
        AOutputMsg := 'Failed to run Steam shortcut helper: ' + E.Message;
    end;
  finally
    Proc.Free;
    OutputList.Free;
  end;
end;

procedure RelaunchAppImage(const AAppImagePath: string);
var
  Proc: TProcess;
begin
  if (AAppImagePath = '') or (not FileExists(AAppImagePath)) then
    Exit;
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := AAppImagePath;
    Proc.Options := [];
    try
      Proc.Execute;
    except
    end;
  finally
    Proc.Free;
  end;
end;

type
  { TUpdateDialogController }
  TUpdateDialogController = class
  private
    FForm: TForm;
    FStatusLbl: TLabel;
    FDetailLbl: TLabel;
    FProgress: TProgressBar;
    FCancelBtn: TButton;
    FThread: TAppImageUpdateThread;
    FReleaseUrl: string;
    FTargetAppImage: string;
    FClosing: Boolean;
    procedure OnCancelClick(Sender: TObject);
    procedure OnFormShow(Sender: TObject);
    procedure OnProgress(ADownloaded, ATotal: Int64; const AStatus: string);
    procedure OnFinished(ASuccess, ACancelled: Boolean; const AError: string);
  end;

procedure TUpdateDialogController.OnCancelClick(Sender: TObject);
begin
  if Assigned(FThread) and (not FClosing) then
  begin
    FClosing := True;
    FCancelBtn.Enabled := False;
    FStatusLbl.Caption := 'Cancelling...';
    FThread.Terminate;
  end;
end;

procedure TUpdateDialogController.OnFormShow(Sender: TObject);
begin
  FThread.Start;
end;

procedure TUpdateDialogController.OnProgress(ADownloaded, ATotal: Int64;
  const AStatus: string);
var
  Pct: Integer;
begin
  FStatusLbl.Caption := AStatus;
  if ATotal > 0 then
  begin
    FProgress.Style := pbstNormal;
    Pct := Round((ADownloaded / ATotal) * 100);
    if Pct < 0 then Pct := 0;
    if Pct > 100 then Pct := 100;
    FProgress.Position := Pct;
    FDetailLbl.Caption := Format('%.1f MB / %.1f MB (%d%%)',
      [ADownloaded / (1024 * 1024), ATotal / (1024 * 1024), Pct]);
  end
  else
  begin
    FProgress.Style := pbstMarquee;
    if ADownloaded > 0 then
      FDetailLbl.Caption := Format('%.1f MB downloaded', [ADownloaded / (1024 * 1024)])
    else
      FDetailLbl.Caption := '';
  end;
end;

procedure TUpdateDialogController.OnFinished(ASuccess, ACancelled: Boolean;
  const AError: string);
begin
  FForm.ModalResult := mrClose;
  FForm.Close;
  if ACancelled then
    Exit;

  if ASuccess then
  begin
    if MessageDlg('Update Complete',
      'Goverlay has been updated successfully. Restart now?',
      mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    begin
      RelaunchAppImage(FTargetAppImage);
      Application.Terminate;
    end;
  end
  else
  begin
    if MessageDlg('Update Failed',
      AError + LineEnding + LineEnding + 'Open the GitHub release page in your browser instead?',
      mtError, [mbYes, mbNo], 0) = mrYes then
    begin
      if FReleaseUrl <> '' then
        OpenURL(FReleaseUrl);
    end;
  end;
end;

procedure ShowAppImageSelfUpdateDialog(AOwner: TComponent;
  const ATargetAppImage, AVersionTag, AReleaseUrl: string);
var
  Dlg: TForm;
  Ctrl: TUpdateDialogController;
begin
  Ctrl := TUpdateDialogController.Create;
  Dlg := TForm.CreateNew(AOwner);
  try
    Dlg.Caption := 'Updating Goverlay';
    Dlg.Position := poScreenCenter;
    Dlg.BorderStyle := bsDialog;
    Dlg.Width := 420;
    Dlg.Height := 165;

    Ctrl.FForm := Dlg;
    Ctrl.FReleaseUrl := AReleaseUrl;
    Ctrl.FTargetAppImage := ATargetAppImage;
    Ctrl.FClosing := False;

    Ctrl.FStatusLbl := TLabel.Create(Dlg);
    Ctrl.FStatusLbl.Parent := Dlg;
    Ctrl.FStatusLbl.SetBounds(20, 18, 380, 22);
    Ctrl.FStatusLbl.Caption := 'Preparing update...';

    Ctrl.FProgress := TProgressBar.Create(Dlg);
    Ctrl.FProgress.Parent := Dlg;
    Ctrl.FProgress.SetBounds(20, 48, 380, 22);
    Ctrl.FProgress.Min := 0;
    Ctrl.FProgress.Max := 100;
    Ctrl.FProgress.Style := pbstMarquee;

    Ctrl.FDetailLbl := TLabel.Create(Dlg);
    Ctrl.FDetailLbl.Parent := Dlg;
    Ctrl.FDetailLbl.SetBounds(20, 78, 380, 20);
    Ctrl.FDetailLbl.Caption := '';

    Ctrl.FCancelBtn := TButton.Create(Dlg);
    Ctrl.FCancelBtn.Parent := Dlg;
    Ctrl.FCancelBtn.SetBounds(300, 114, 100, 30);
    Ctrl.FCancelBtn.Caption := 'Cancel';
    Ctrl.FCancelBtn.OnClick := @Ctrl.OnCancelClick;

    Ctrl.FThread := TAppImageUpdateThread.Create(
      ATargetAppImage, AVersionTag, @Ctrl.OnProgress, @Ctrl.OnFinished);

    Dlg.OnShow := @Ctrl.OnFormShow;
    Dlg.ShowModal;

    if Assigned(Ctrl.FThread) then
    begin
      Ctrl.FThread.Terminate;
      Ctrl.FThread.WaitFor;
      Ctrl.FThread.Free;
    end;
  finally
    Dlg.Free;
    Ctrl.Free;
  end;
end;

procedure ShowAppImageIntegrationDialog(AOwner: TComponent; const AAppBaseDir: string);
var
  Dlg: TForm;
  TitleLbl, DescLbl: TLabel;
  ChkDesktop, ChkSteam, ChkDontAsk: TCheckBox;
  BtnIntegrate, BtnSkip: TButton;
  HasSteam, SteamOk: Boolean;
  CurrentPath, StablePath, TargetForSteam, ErrMsg, SteamMsg: string;
begin
  CurrentPath := GetCurrentAppImagePath;
  if CurrentPath = '' then
    Exit;

  HasSteam := IsSteamInstalled;
  Dlg := TForm.CreateNew(AOwner);
  try
    Dlg.Caption := 'Goverlay AppImage Integration';
    Dlg.Position := poScreenCenter;
    Dlg.BorderStyle := bsDialog;
    Dlg.Width := 480;
    if HasSteam then
      Dlg.Height := 270
    else
      Dlg.Height := 230;

    TitleLbl := TLabel.Create(Dlg);
    TitleLbl.Parent := Dlg;
    TitleLbl.SetBounds(20, 16, 440, 24);
    TitleLbl.Font.Style := [fsBold];
    TitleLbl.Caption := 'Integrate Goverlay with your system?';

    DescLbl := TLabel.Create(Dlg);
    DescLbl.Parent := Dlg;
    DescLbl.SetBounds(20, 42, 440, 38);
    DescLbl.WordWrap := True;
    DescLbl.Caption := 'Goverlay is running from a temporary location. Installing it to ~/Applications keeps your menu entry, Steam shortcut, and self-updates working smoothly.';

    ChkDesktop := TCheckBox.Create(Dlg);
    ChkDesktop.Parent := Dlg;
    ChkDesktop.SetBounds(20, 90, 440, 24);
    ChkDesktop.Caption := 'Install to ~/Applications and add to application menu';
    ChkDesktop.Checked := True;

    ChkSteam := nil;
    if HasSteam then
    begin
      ChkSteam := TCheckBox.Create(Dlg);
      ChkSteam.Parent := Dlg;
      ChkSteam.SetBounds(20, 120, 440, 24);
      ChkSteam.Caption := 'Add to Steam (with Steam Deck Gaming Mode artwork)';
      ChkSteam.Checked := True;
    end;

    ChkDontAsk := TCheckBox.Create(Dlg);
    ChkDontAsk.Parent := Dlg;
    if HasSteam then
      ChkDontAsk.SetBounds(20, 162, 440, 24)
    else
      ChkDontAsk.SetBounds(20, 126, 440, 24);
    ChkDontAsk.Caption := 'Don''t ask again';
    ChkDontAsk.Checked := False;

    BtnSkip := TButton.Create(Dlg);
    BtnSkip.Parent := Dlg;
    BtnSkip.ModalResult := mrCancel;
    BtnSkip.Caption := 'Skip';
    if HasSteam then
      BtnSkip.SetBounds(250, 212, 95, 32)
    else
      BtnSkip.SetBounds(250, 174, 95, 32);

    BtnIntegrate := TButton.Create(Dlg);
    BtnIntegrate.Parent := Dlg;
    BtnIntegrate.ModalResult := mrOK;
    BtnIntegrate.Default := True;
    BtnIntegrate.Caption := 'Integrate';
    if HasSteam then
      BtnIntegrate.SetBounds(355, 212, 105, 32)
    else
      BtnIntegrate.SetBounds(355, 174, 105, 32);

    if Dlg.ShowModal <> mrOK then
    begin
      if ChkDontAsk.Checked then
        SetIntegrationPromptDismissed(True);
      Exit;
    end;

    if ChkDontAsk.Checked then
      SetIntegrationPromptDismissed(True);

    TargetForSteam := CurrentPath;
    StablePath := '';

    if ChkDesktop.Checked then
    begin
      if not InstallDesktopIntegration(CurrentPath, AAppBaseDir, StablePath, ErrMsg) then
      begin
        MessageDlg('Desktop Integration Failed', ErrMsg, mtError, [mbOK], 0);
        Exit;
      end;
      TargetForSteam := StablePath;
    end;

    if Assigned(ChkSteam) and ChkSteam.Checked then
    begin
      SteamOk := True;
      if IsSteamProcessRunning then
      begin
        if MessageDlg('Steam is Running',
          'Steam is currently running and must be closed to add the Gaming Mode shortcut.' +
          LineEnding + 'Close Steam now?',
          mtConfirmation, [mbYes, mbNo], 0) = mrYes then
        begin
          if not ShutdownSteamAndWait(15000) then
          begin
            SteamOk := False;
            ShowMessage('Steam did not close in time. You can add the shortcut later via Create Steam Shortcut after closing Steam.');
          end;
        end
        else
        begin
          SteamOk := False;
          ShowMessage('Steam shortcut skipped. You can add it later via Create Steam Shortcut after closing Steam.');
        end;
      end;

      if SteamOk then
      begin
        if not CreateSteamShortcutForAppImage(TargetForSteam, AAppBaseDir, SteamMsg) then
          ShowMessage('Desktop integration succeeded, but Steam shortcut could not be created:' + LineEnding + SteamMsg);
      end;
    end;

    if StablePath <> '' then
    begin
      if MessageDlg('Integration Complete',
        'Goverlay has been installed to ' + StablePath + '.' + LineEnding +
        'Relaunch from the installed location now?',
        mtConfirmation, [mbYes, mbNo], 0) = mrYes then
      begin
        RelaunchAppImage(StablePath);
        Application.Terminate;
      end;
    end;
  finally
    Dlg.Free;
  end;
end;

end.
