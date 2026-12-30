program bgmod;

{$mode objfpc}{$H+}

uses
  tzguard, Classes, SysUtils, IniFiles, Process, BaseUnix, Unix, pe_utils;

function CopyFile(const Src, Dst: string): Boolean;
var
  SrcStream, DstStream: TFileStream;
begin
  Result := False;
  try
    SrcStream := TFileStream.Create(Src, fmOpenRead or fmShareDenyWrite);
    try
      DstStream := TFileStream.Create(Dst, fmCreate);
      try
        DstStream.CopyFrom(SrcStream, SrcStream.Size);
        Result := True;
      finally
        DstStream.Free;
      end;
    finally
      SrcStream.Free;
    end;
  except
    // ignore copy failures
  end;
end;

function execv(path: PChar; argv: PPChar): Integer; cdecl; external 'c' name 'execv';
function execvp(file_: PChar; argv: PPChar): Integer; cdecl; external 'c' name 'execvp';
function execvpe(file_: PChar; argv: PPChar; envp: PPChar): Integer; cdecl; external 'c' name 'execvpe';
function setenv(name: PChar; value: PChar; overwrite: Integer): Integer; cdecl; external 'c' name 'setenv';
function setpgid(pid, pgid: cint): cint; cdecl; external 'c' name 'setpgid';
function realpath(path: PChar; resolved: PChar): PChar; cdecl; external 'c' name 'realpath';
procedure libc_free(p: Pointer); cdecl; external 'c' name 'free';

procedure SetEnvironmentVariable(const Name, Value: string);
begin
  setenv(PChar(Name), PChar(Value), 1);
end;

function EnvSetState(const AName: string): string;
begin
  if GetEnvironmentVariable(AName) <> '' then
    Result := 'set'
  else
    Result := 'unset';
end;

procedure SetEnvVarInList(EnvStrings: TStringList; const AKey, AVal: string);
var
  idx: Integer;
  Prefix: string;
begin
  Prefix := AKey + '=';
  for idx := 0 to EnvStrings.Count - 1 do
  begin
    if Pos(Prefix, EnvStrings[idx]) = 1 then
    begin
      EnvStrings[idx] := Prefix + AVal;
      Exit;
    end;
  end;
  EnvStrings.Add(Prefix + AVal);
end;

function GetEnvVarFromList(EnvStrings: TStringList; const AKey: string): string;
var
  idx: Integer;
  Prefix: string;
begin
  Prefix := AKey + '=';
  for idx := 0 to EnvStrings.Count - 1 do
  begin
    if Pos(Prefix, EnvStrings[idx]) = 1 then
    begin
      Result := Copy(EnvStrings[idx], Length(Prefix) + 1, MaxInt);
      Exit;
    end;
  end;
  Result := '';
end;

procedure RemoveEnvVarFromList(EnvStrings: TStringList; const AKey: string);
var
  idx: Integer;
  Prefix: string;
begin
  Prefix := AKey + '=';
  for idx := EnvStrings.Count - 1 downto 0 do
  begin
    if Pos(Prefix, EnvStrings[idx]) = 1 then
      EnvStrings.Delete(idx);
  end;
end;

function StripPreloadBasename(const APreloadValue, ABasename: string): string;
var
  i, StartPos, Len: Integer;
  Token, Kept: string;
begin
  Result := '';
  Kept := '';
  Len := Length(APreloadValue);
  i := 1;
  while i <= Len do
  begin
    while (i <= Len) and ((APreloadValue[i] = ':') or (APreloadValue[i] = ' ') or (APreloadValue[i] = #9)) do
      Inc(i);
    if i > Len then
      Break;
    StartPos := i;
    while (i <= Len) and (APreloadValue[i] <> ':') and (APreloadValue[i] <> ' ') and (APreloadValue[i] <> #9) do
      Inc(i);
    Token := Copy(APreloadValue, StartPos, i - StartPos);
    if (Token <> '') and (ExtractFileName(Token) <> ABasename) then
    begin
      if Kept <> '' then
        Kept := Kept + ':' + Token
      else
        Kept := Token;
    end;
  end;
  Result := Kept;
end;

function StripVulkanInstanceLayers(const ALayersValue: string; const ABlockedLayers: array of string): string;
var
  i, j, StartPos, Len: Integer;
  Token, Kept: string;
  IsBlocked: Boolean;
begin
  Result := '';
  Kept := '';
  Len := Length(ALayersValue);
  i := 1;
  while i <= Len do
  begin
    while (i <= Len) and (ALayersValue[i] = ':') do
      Inc(i);
    if i > Len then
      Break;
    StartPos := i;
    while (i <= Len) and (ALayersValue[i] <> ':') do
      Inc(i);
    Token := Copy(ALayersValue, StartPos, i - StartPos);
    if Token <> '' then
    begin
      IsBlocked := False;
      for j := Low(ABlockedLayers) to High(ABlockedLayers) do
      begin
        if Token = ABlockedLayers[j] then
        begin
          IsBlocked := True;
          Break;
        end;
      end;
      if not IsBlocked then
      begin
        if Kept <> '' then
          Kept := Kept + ':' + Token
        else
          Kept := Token;
      end;
    end;
  end;
  Result := Kept;
end;

function ResolveMakoPrivateLayerDir(const AHomeDir, AXdgDataHome: string): string;
var
  Candidate: string;
begin
  Result := '';
  if AXdgDataHome <> '' then
  begin
    Candidate := IncludeTrailingPathDelimiter(AXdgDataHome) + 'mako-render/vulkan/implicit_layer.d';
    if DirectoryExists(Candidate) then
      Exit(Candidate);
  end;
  if AHomeDir <> '' then
  begin
    Candidate := IncludeTrailingPathDelimiter(AHomeDir) + '.local/share/mako-render/vulkan/implicit_layer.d';
    if DirectoryExists(Candidate) then
      Exit(Candidate);
  end;
  if DirectoryExists('/usr/share/mako-render/vulkan/implicit_layer.d') then
    Exit('/usr/share/mako-render/vulkan/implicit_layer.d');
  if DirectoryExists('/usr/local/share/mako-render/vulkan/implicit_layer.d') then
    Exit('/usr/local/share/mako-render/vulkan/implicit_layer.d');
end;

function ResolveMakoVrrLeaseBinary(const AHomeDir, AXdgDataHome: string): string;
var
  Candidate: string;
begin
  Result := '';
  if AXdgDataHome <> '' then
  begin
    Candidate := ExpandFileName(IncludeTrailingPathDelimiter(AXdgDataHome) + '../bin/mako-vrr-lease');
    if FileExists(Candidate) and (fpAccess(PChar(Candidate), X_OK) = 0) then
      Exit(Candidate);
  end;
  if AHomeDir <> '' then
  begin
    Candidate := IncludeTrailingPathDelimiter(AHomeDir) + '.local/bin/mako-vrr-lease';
    if FileExists(Candidate) and (fpAccess(PChar(Candidate), X_OK) = 0) then
      Exit(Candidate);
  end;
  if FileExists('/usr/bin/mako-vrr-lease') and (fpAccess('/usr/bin/mako-vrr-lease', X_OK) = 0) then
    Exit('/usr/bin/mako-vrr-lease');
  if FileExists('/usr/local/bin/mako-vrr-lease') and (fpAccess('/usr/local/bin/mako-vrr-lease', X_OK) = 0) then
    Exit('/usr/local/bin/mako-vrr-lease');
end;

// tzguard rewrites TZ before the RTL parses the timezone file. When the
// variable was already present, glibc can update the startup envp entry in
// place, so an env snapshot taken after the guard may carry the guard's path.
// Restore the value the game would have seen without GOverlay.
procedure RestoreTimezoneEnv(AEnv: TStringList);
var
  idx: Integer;
begin
  for idx := AEnv.Count - 1 downto 0 do
  begin
    if Pos('TZ=', AEnv[idx]) = 1 then
    begin
      if TzGuardHadTz then
        AEnv[idx] := 'TZ=' + TzGuardOriginalTz
      else
        AEnv.Delete(idx);
    end
    else if Pos('TZDIR=', AEnv[idx]) = 1 then
    begin
      if TzGuardHadTzDir then
        AEnv[idx] := 'TZDIR=' + TzGuardOriginalTzDir
      else
        AEnv.Delete(idx);
    end;
  end;
end;

procedure SplitCommandLineArgs(const AStr: string; AList: TStrings);
var
  i, len: Integer;
  InQuote: Boolean;
  QuoteChar: Char;
  Token: string;
begin
  Token := '';
  InQuote := False;
  QuoteChar := #0;
  i := 1;
  len := Length(AStr);
  while i <= len do
  begin
    if InQuote then
    begin
      if AStr[i] = QuoteChar then
        InQuote := False
      else
        Token := Token + AStr[i];
    end
    else
    begin
      if (AStr[i] = '"') or (AStr[i] = '''') then
      begin
        InQuote := True;
        QuoteChar := AStr[i];
      end
      else if (AStr[i] <= ' ') then
      begin
        if Token <> '' then
        begin
          AList.Add(Token);
          Token := '';
        end;
      end
      else
        Token := Token + AStr[i];
    end;
    Inc(i);
  end;
  if Token <> '' then
    AList.Add(Token);
end;

procedure ReadRawConfigSection(const AFilePath, ASectionName: string; AOutLines: TStrings);
var
  Lines: TStringList;
  i: Integer;
  TrimLine, SecName: string;
  InSection: Boolean;
begin
  if (AFilePath = '') or not FileExists(AFilePath) or not Assigned(AOutLines) then Exit;
  Lines := TStringList.Create;
  try
    try
      Lines.LoadFromFile(AFilePath);
    except
      Exit;
    end;
    InSection := False;
    for i := 0 to Lines.Count - 1 do
    begin
      TrimLine := Trim(Lines[i]);
      if (TrimLine = '') or (TrimLine[1] = ';') or (TrimLine[1] = '#') then
        Continue;
      if (Length(TrimLine) >= 2) and (TrimLine[1] = '[') and (TrimLine[Length(TrimLine)] = ']') then
      begin
        SecName := Trim(Copy(TrimLine, 2, Length(TrimLine) - 2));
        InSection := SameText(SecName, ASectionName);
        Continue;
      end;
      if InSection then
        AOutLines.Add(TrimLine);
    end;
  finally
    Lines.Free;
  end;
end;

procedure ParseToggleCommandLine(const ALine: string; out ACmd: string; out AEnabled: Boolean);
var
  S: string;
begin
  S := Trim(ALine);
  if (Length(S) >= 2) and (Copy(S, Length(S) - 1, 2) = '=1') then
  begin
    ACmd := Trim(Copy(S, 1, Length(S) - 2));
    AEnabled := True;
  end
  else if (Length(S) >= 2) and (Copy(S, Length(S) - 1, 2) = '=0') then
  begin
    ACmd := Trim(Copy(S, 1, Length(S) - 2));
    AEnabled := False;
  end
  else
  begin
    ACmd := S;
    AEnabled := True;
  end;
end;

function IsWrapperExecutableValid(const AExe: string): Boolean;
var
  Resolved: string;
begin
  Result := False;
  if AExe = '' then Exit;
  if Pos('/', AExe) > 0 then
    Result := FileExists(AExe) and (not DirectoryExists(AExe)) and (fpAccess(PChar(AExe), X_OK) = 0)
  else
  begin
    Resolved := FileSearch(AExe, GetEnvironmentVariable('PATH'));
    Result := (Resolved <> '') and (not DirectoryExists(Resolved)) and (fpAccess(PChar(Resolved), X_OK) = 0);
  end;
end;

const
  BGMOD_VERSION = '1.9.6';

var
  GameDir: string;
  TargetExeName: string;
  NativeElfExeName: string;
  CentralLogDir: string;
  CentralLogFile: string;
  BgmodPath: string;
  ConfigDir: string;
  SourceDir: string;
  GameProfileName: string;
  ProfileDir: string;
  GameKey: string;
  GameDisplayName: string;
  BaseDataDir: string;
  StateDir: string;
  LegacyBackupsDir: string;
  StartupLogBuffer: TStringList = nil;
  StartupLogFlushing: Boolean = False;
  UpscalerType: Integer;
  HelixSrNativeDlss: Integer;
  HasGamePerformance: Boolean;
  GOverlayReshade: Boolean;
  ReshadeDllName: string;
  DllName: string;
  OrigDllExistedBefore: array[0..25] of Boolean;
  InstalledDllsList: TStringList;
  PrevInstalledDlls, InstalledDllsCsv, EntryItem: string;
  FsrVariantCopied, IsPinnedSdkFsr: Boolean;
  ActiveFsrVer: string;
  OrigDlls: array[0..25] of string = (
    'd3dcompiler_47.dll',
    'amd_fidelityfx_dx12.dll',
    'amd_fidelityfx_loader_dx12.dll',
    'amd_fidelityfx_framegeneration_dx12.dll',
    'amd_fidelityfx_upscaler_dx12.dll',
    'amd_fidelityfx_vk.dll',
    'libxess.dll',
    'libxess_dx11.dll',
    'libxess_fg.dll',
    'libxell.dll',
    'nvngx.dll',
    'nvngx_dlss.dll',
    'nvngx_dlssd.dll',
    'nvngx_dlssg.dll',
    'sl.common.dll',
    'sl.deepdvc.dll',
    'sl.directsr.dll',
    'sl.dlss.dll',
    'sl.dlss_d.dll',
    'sl.dlss_g.dll',
    'sl.imgui.dll',
    'sl.interposer.dll',
    'sl.nis.dll',
    'sl.nvperf.dll',
    'sl.pcl.dll',
    'sl.reflex.dll'
  );
  StreamlineDlls: array[0..11] of string = (
    'sl.common.dll',
    'sl.deepdvc.dll',
    'sl.directsr.dll',
    'sl.dlss.dll',
    'sl.dlss_d.dll',
    'sl.dlss_g.dll',
    'sl.imgui.dll',
    'sl.interposer.dll',
    'sl.nis.dll',
    'sl.nvperf.dll',
    'sl.pcl.dll',
    'sl.reflex.dll'
  );
  ProxyDlls: array[0..11] of string = (
    'dxgi.dll',
    'winmm.dll',
    'dbghelp.dll',
    'version.dll',
    'wininet.dll',
    'winhttp.dll',
    'd3d12.dll',
    'd3d11.dll',
    'd3d9.dll',
    'opengl32.dll',
    'ReShade64.dll',
    'ReShade32.dll'
  );

procedure Log(const Msg: string);
var
  F: TextFile;
  LogMsg: string;
begin
  LogMsg := FormatDateTime('yyyy-MM-dd hh:nn:ss', Now) + ' - ' + Msg;
  WriteLn(LogMsg);
  
  // Append to /tmp/bgmod.log
  try
    AssignFile(F, '/tmp/bgmod.log');
    if FileExists('/tmp/bgmod.log') then
      Append(F)
    else
      Rewrite(F);
    WriteLn(F, LogMsg);
    CloseFile(F);
  except
    // ignore logging failures
  end;
  
  
  // Append to central GOverlay logs directory if resolved, otherwise buffer
  // in memory until runtime game identity resolution completes.
  if CentralLogFile <> '' then
  begin
    try
      if not DirectoryExists(CentralLogDir) then
        ForceDirectories(CentralLogDir);
      AssignFile(F, CentralLogFile);
      if FileExists(CentralLogFile) then
        Append(F)
      else
        Rewrite(F);
      WriteLn(F, LogMsg);
      CloseFile(F);
    except
      // ignore logging failures
    end;
  end
  else if not StartupLogFlushing then
  begin
    if StartupLogBuffer = nil then
      StartupLogBuffer := TStringList.Create;
    StartupLogBuffer.Add(LogMsg);
  end;
end;

procedure FlushStartupLogToCentral;
var
  F: TextFile;
  i: Integer;
begin
  if (CentralLogFile = '') or (StartupLogBuffer = nil) then Exit;
  StartupLogFlushing := True;
  try
    try
      if not DirectoryExists(CentralLogDir) then
        ForceDirectories(CentralLogDir);
      AssignFile(F, CentralLogFile);
      if FileExists(CentralLogFile) then
        Append(F)
      else
        Rewrite(F);
      for i := 0 to StartupLogBuffer.Count - 1 do
        WriteLn(F, StartupLogBuffer[i]);
      CloseFile(F);
    except
      // ignore logging failures
    end;
  finally
    FreeAndNil(StartupLogBuffer);
    StartupLogFlushing := False;
  end;
end;

procedure AppendFileContent(const SrcPath, DestPath: string);
var
  SrcF, DestF: TextFile;
  Line: string;
begin
  if not FileExists(SrcPath) or (DestPath = '') then Exit;
  try
    AssignFile(SrcF, SrcPath);
    Reset(SrcF);
    AssignFile(DestF, DestPath);
    if FileExists(DestPath) then
      Append(DestF)
    else
      Rewrite(DestF);
    WriteLn(DestF, FormatDateTime('yyyy-MM-dd hh:nn:ss', Now) + ' - --- Content from ' + ExtractFileName(SrcPath) + ' ---');
    while not Eof(SrcF) do
    begin
      ReadLn(SrcF, Line);
      WriteLn(DestF, Line);
    end;
    CloseFile(SrcF);
    CloseFile(DestF);
  except
    // ignore copy failures
  end;
end;

function UnixPathToWinePath(const AUnixPath: string): string; forward;

function IsAbsoluteLogPath(const APath: string): Boolean;
var
  S: string;
begin
  S := Trim(APath);
  Result := ((Length(S) >= 2) and (S[2] = ':')) or
            ((Length(S) >= 1) and ((S[1] = '/') or (S[1] = '\')));
end;

function IsGoverlayCentralOptiLogPath(const APath: string): Boolean;
var
  LowPath: string;
begin
  LowPath := LowerCase(Trim(APath));
  Result := ((Pos('\goverlay\logs\', LowPath) > 0) or (Pos('/goverlay/logs/', LowPath) > 0)) and
            (Copy(LowPath, Length(LowPath) - Length('optiscaler.log') + 1, MaxInt) = 'optiscaler.log');
end;

procedure EnsureOptiScalerLogging(const AIniPath: string; AUpscalerType: Integer = 0; const ACentralLogDir: string = '');
var
  Ini: TIniFile;
  CentralOptiLogPath, CurLogFile, CurLogToFile, CurLogLevel: string;
begin
  if not FileExists(AIniPath) then Exit;
  CentralOptiLogPath := '';
  if Trim(ACentralLogDir) <> '' then
  begin
    try
      if not DirectoryExists(ACentralLogDir) then
        ForceDirectories(ACentralLogDir);
    except
    end;
    CentralOptiLogPath := UnixPathToWinePath(IncludeTrailingPathDelimiter(ACentralLogDir) + 'optiscaler.log');
  end;
  try
    Ini := TIniFile.Create(AIniPath);
    try
      CurLogFile := Trim(Ini.ReadString('Log', 'LogFileName', 'auto'));
      CurLogToFile := LowerCase(Trim(Ini.ReadString('Log', 'LogToFile', 'auto')));
      CurLogLevel := LowerCase(Trim(Ini.ReadString('Log', 'LogLevel', 'auto')));

      if (CentralOptiLogPath <> '') or (AUpscalerType = 4) then
        Ini.WriteString('Log', 'LogToFile', 'true')
      else if (CurLogToFile = 'auto') or (CurLogToFile = 'true') then
        Ini.WriteString('Log', 'LogToFile', 'false');

      if CentralOptiLogPath <> '' then
      begin
        if (not IsAbsoluteLogPath(CurLogFile)) or IsGoverlayCentralOptiLogPath(CurLogFile) then
          Ini.WriteString('Log', 'LogFileName', CentralOptiLogPath);
      end
      else if SameText(CurLogFile, 'auto') then
        Ini.WriteString('Log', 'LogFileName', 'OptiScaler.log');

      if AUpscalerType = 4 then
      begin
        Ini.WriteString('Log', 'LogToConsole', 'true');
        if (CurLogLevel = 'auto') or (CurLogLevel = '') then
          Ini.WriteString('Log', 'LogLevel', '0');
      end
      else
      begin
        if SameText(Trim(Ini.ReadString('Log', 'LogToConsole', 'auto')), 'auto') then
          Ini.WriteString('Log', 'LogToConsole', 'true');
        if CurLogLevel = 'auto' then
          Ini.WriteString('Log', 'LogLevel', '2');
      end;
    finally
      Ini.Free;
    end;
  except
  end;
end;

procedure InitToolLogFile(const APath, AToolName, AGameDir, AConfigPath: string);
var
  F: TextFile;
begin
  if APath = '' then Exit;
  try
    if not DirectoryExists(ExtractFilePath(APath)) then
      ForceDirectories(ExtractFilePath(APath));
    AssignFile(F, APath);
    if FileExists(APath) then
      Append(F)
    else
      Rewrite(F);
    WriteLn(F, FormatDateTime('yyyy-MM-dd hh:nn:ss', Now) + ' - ========================= ' + AToolName + ' logging initialized =========================');
    if AGameDir <> '' then
      WriteLn(F, FormatDateTime('yyyy-MM-dd hh:nn:ss', Now) + ' - Game directory: ' + AGameDir);
    if AConfigPath <> '' then
      WriteLn(F, FormatDateTime('yyyy-MM-dd hh:nn:ss', Now) + ' - Config: ' + AConfigPath);
    CloseFile(F);
  except
    // ignore logging failures
  end;
end;

function FindFileCaseInsensitive(const ADir, AFileName: string): string;
var
  Info: TSearchRec;
  CleanDir, TargetLow: string;
begin
  Result := '';
  if (ADir = '') or not DirectoryExists(ADir) then Exit;
  CleanDir := IncludeTrailingPathDelimiter(ADir);
  if FileExists(CleanDir + AFileName) then
  begin
    Result := CleanDir + AFileName;
    Exit;
  end;
  TargetLow := LowerCase(AFileName);
  if FindFirst(CleanDir + '*', faAnyFile, Info) = 0 then
  begin
    repeat
      if (Info.Attr and faDirectory) = 0 then
      begin
        if LowerCase(Info.Name) = TargetLow then
        begin
          Result := CleanDir + Info.Name;
          Break;
        end;
      end;
    until FindNext(Info) <> 0;
    FindClose(Info);
  end;
end;

procedure SafeSyncLogFile(const Src, Dest: string);
var
  SrcStream, DstStream: TFileStream;
  SrcSize, DstSize: Int64;
  St: Stat;
begin
  if (Src = '') or (Dest = '') or not FileExists(Src) then Exit;
  if LowerCase(Src) = LowerCase(Dest) then Exit;

  if fpStat(PChar(Src), St) <> 0 then Exit;
  SrcSize := St.st_size;
  if SrcSize <= 0 then Exit;

  DstSize := -1;
  if fpStat(PChar(Dest), St) = 0 then
    DstSize := St.st_size;

  if (SrcSize = DstSize) and (DstSize > 0) then Exit;

  try
    if not DirectoryExists(ExtractFilePath(Dest)) then
      ForceDirectories(ExtractFilePath(Dest));
    SrcStream := TFileStream.Create(Src, fmOpenRead or fmShareDenyNone);
    try
      DstStream := TFileStream.Create(Dest, fmCreate);
      try
        DstStream.CopyFrom(SrcStream, SrcStream.Size);
      finally
        DstStream.Free;
      end;
    finally
      SrcStream.Free;
    end;
  except
    // ignore sync errors
  end;
end;

procedure SyncGameDirLogsToCentral(const AGameDir, ACentralDir: string);
var
  Candidates: array[0..14] of string = (
    'optiscaler.log',
    'dlssnr-amd.log',
    'dlss-enabler.log',
    'fakenvapi.log',
    'helixsr.log',
    'helixsr_loader.log',
    'nvexec.log',
    'afmf.log',
    'vksumi.log',
    'vkbasalt.log',
    'reshade.log',
    'mako.log',
    'lsfg.log',
    'bgmod-uninstaller.log',
    'mangohud.log'
  );
  i: Integer;
  FoundSrc, TargetDest, SubDir: string;
begin
  if (AGameDir = '') or (ACentralDir = '') or not DirectoryExists(AGameDir) then Exit;
  try
    if not DirectoryExists(ACentralDir) then
      ForceDirectories(ACentralDir);
  except
    Exit;
  end;

  for i := Low(Candidates) to High(Candidates) do
  begin
    FoundSrc := FindFileCaseInsensitive(AGameDir, Candidates[i]);
    if (FoundSrc <> '') and FileExists(FoundSrc) then
    begin
      TargetDest := IncludeTrailingPathDelimiter(ACentralDir) + Candidates[i];
      SafeSyncLogFile(FoundSrc, TargetDest);
    end;

    SubDir := IncludeTrailingPathDelimiter(AGameDir) + 'HelixSR';
    if DirectoryExists(SubDir) then
    begin
      FoundSrc := FindFileCaseInsensitive(SubDir, Candidates[i]);
      if (FoundSrc <> '') and FileExists(FoundSrc) then
      begin
        TargetDest := IncludeTrailingPathDelimiter(ACentralDir) + Candidates[i];
        SafeSyncLogFile(FoundSrc, TargetDest);
      end;

      FoundSrc := FindFileCaseInsensitive(SubDir + PathDelim + 'helixsr-fg', Candidates[i]);
      if (FoundSrc <> '') and FileExists(FoundSrc) then
      begin
        TargetDest := IncludeTrailingPathDelimiter(ACentralDir) + Candidates[i];
        SafeSyncLogFile(FoundSrc, TargetDest);
      end;
    end;

    SubDir := IncludeTrailingPathDelimiter(AGameDir) + 'optiscaler';
    if DirectoryExists(SubDir) then
    begin
      FoundSrc := FindFileCaseInsensitive(SubDir, Candidates[i]);
      if (FoundSrc <> '') and FileExists(FoundSrc) then
      begin
        TargetDest := IncludeTrailingPathDelimiter(ACentralDir) + Candidates[i];
        SafeSyncLogFile(FoundSrc, TargetDest);
      end;
    end;
  end;
end;

var
  GLoggerSignalReceived: cint = 0;
  GSupervisorGamePid: TPid = -1;
  GSupervisorLoggerPid: TPid = -1;

procedure LoggerSigHandler(sig: cint); cdecl;
begin
  GLoggerSignalReceived := sig;
end;

procedure SupervisorSigHandler(sig: cint); cdecl;
begin
  if GSupervisorGamePid > 0 then
    fpKill(GSupervisorGamePid, sig);
  if GSupervisorLoggerPid > 0 then
    fpKill(GSupervisorLoggerPid, sig);
end;

procedure RunSubprocessLogger(ReadFd, OrigStderrFd: cint; 
  const MakoCent, LsfgCent, OptiCent,
        SumiCent, BasaltCent,
        MangoCent, DlssCent,
        HelixCent, AfmfCent,
        AGameDir, ACentralDir: string;
  LogMako, LogLsfg, LogOpti, LogSumi, LogBasalt, LogMango, LogDlss,
  LogHelix, LogAfmf: Boolean);
var
  MakoCentFd: cint;
  LsfgCentFd: cint;
  OptiCentFd: cint;
  SumiCentFd: cint;
  BasaltCentFd: cint;
  MangoCentFd: cint;
  DlssCentFd: cint;
  HelixCentFd: cint;
  AfmfCentFd: cint;
  Buf: array[0..4095] of char;
  N: TsSize;
  i: Integer;
  LineBuf, Line, OutLine, LowLine: string;
  IsMako, IsLsfg, IsOpti, IsSumi, IsBasalt, IsMango, IsDlss: Boolean;
  IsHelix, IsAfmf: Boolean;
  ParentPid: TPid;
  Fds: TFDSet;
  Tv: TTimeVal;
  SelRes: cint;
  LastSyncTick, ParentCheckTick: QWord;
begin
  ParentPid := fpGetppid;
  fpsetsid;

  GLoggerSignalReceived := 0;
  FpSignal(SIGTERM, SignalHandler(@LoggerSigHandler));
  FpSignal(SIGINT, SignalHandler(@LoggerSigHandler));
  FpSignal(SIGHUP, SignalHandler(@LoggerSigHandler));

  // Initial sync at logger startup
  SyncGameDirLogsToCentral(AGameDir, ACentralDir);

  MakoCentFd := -1;
  LsfgCentFd := -1;
  OptiCentFd := -1;
  SumiCentFd := -1;
  BasaltCentFd := -1;
  MangoCentFd := -1;
  DlssCentFd := -1;
  HelixCentFd := -1;
  AfmfCentFd := -1;

  if LogMako and (MakoCent <> '') then
    MakoCentFd := fpOpen(PChar(MakoCent), O_WRONLY or O_CREAT or O_APPEND, &644);

  if LogLsfg and (LsfgCent <> '') then
    LsfgCentFd := fpOpen(PChar(LsfgCent), O_WRONLY or O_CREAT or O_APPEND, &644);

  if LogOpti and (OptiCent <> '') then
    OptiCentFd := fpOpen(PChar(OptiCent), O_WRONLY or O_CREAT or O_APPEND, &644);

  if LogSumi and (SumiCent <> '') then
    SumiCentFd := fpOpen(PChar(SumiCent), O_WRONLY or O_CREAT or O_APPEND, &644);

  if LogBasalt and (BasaltCent <> '') then
    BasaltCentFd := fpOpen(PChar(BasaltCent), O_WRONLY or O_CREAT or O_APPEND, &644);

  if LogMango and (MangoCent <> '') then
    MangoCentFd := fpOpen(PChar(MangoCent), O_WRONLY or O_CREAT or O_APPEND, &644);

  if LogDlss and (DlssCent <> '') then
    DlssCentFd := fpOpen(PChar(DlssCent), O_WRONLY or O_CREAT or O_APPEND, &644);

  if LogHelix and (HelixCent <> '') then
    HelixCentFd := fpOpen(PChar(HelixCent), O_WRONLY or O_CREAT or O_APPEND, &644);

  if LogAfmf and (AfmfCent <> '') then
    AfmfCentFd := fpOpen(PChar(AfmfCent), O_WRONLY or O_CREAT or O_APPEND, &644);

  LineBuf := '';
  LastSyncTick := GetTickCount64;
  ParentCheckTick := GetTickCount64;
  while GLoggerSignalReceived = 0 do
  begin
    fpFD_ZERO(Fds);
    fpFD_SET(ReadFd, Fds);
    Tv.tv_sec := 1;
    Tv.tv_usec := 0;

    SelRes := fpSelect(ReadFd + 1, @Fds, nil, nil, @Tv);

    // Periodic sync every 2 seconds
    if (GetTickCount64 - LastSyncTick > 2000) then
    begin
      SyncGameDirLogsToCentral(AGameDir, ACentralDir);
      LastSyncTick := GetTickCount64;
    end;

    // Check if launcher parent process has exited
    if (ParentPid > 0) and (GetTickCount64 - ParentCheckTick > 2000) then
    begin
      ParentCheckTick := GetTickCount64;
      if (fpKill(ParentPid, 0) <> 0) and (SelRes = 0) then
      begin
        // Parent exited and pipe is idle: finish logging
        Break;
      end;
    end;

    if SelRes > 0 then
    begin
      N := fpRead(ReadFd, @Buf, SizeOf(Buf));
      if N <= 0 then Break;

    // Forward all raw stderr traffic to original stderr so console and Steam logs stay intact
    if OrigStderrFd >= 0 then
      fpWrite(OrigStderrFd, @Buf, N);

    for i := 0 to N - 1 do
    begin
      if Buf[i] = #10 then
      begin
        Line := TrimRight(LineBuf);
        LineBuf := '';
        if Line <> '' then
        begin
          LowLine := LowerCase(Line);
          OutLine := FormatDateTime('yyyy-MM-dd hh:nn:ss', Now) + ' - ' + Line + LineEnding;

          if LogMako then
          begin
            IsMako := (Pos('mako', LowLine) > 0) or 
                      (Pos('lsfg', LowLine) > 0) or 
                      (Pos('lossless', LowLine) > 0);
            if IsMako then
            begin
              if MakoCentFd >= 0 then fpWrite(MakoCentFd, PChar(OutLine), Length(OutLine));
            end;
          end;

          if LogLsfg then
          begin
            IsLsfg := (Pos('lsfg', LowLine) > 0) or 
                      (Pos('lossless', LowLine) > 0);
            if IsLsfg then
            begin
              if LsfgCentFd >= 0 then fpWrite(LsfgCentFd, PChar(OutLine), Length(OutLine));
            end;
          end;

          if LogOpti then
          begin
            IsOpti := (Pos('optiscaler', LowLine) > 0) or 
                      (Pos('nvngx', LowLine) > 0) or 
                      (Pos('fakenvapi', LowLine) > 0);
            if IsOpti then
            begin
              if OptiCentFd >= 0 then fpWrite(OptiCentFd, PChar(OutLine), Length(OutLine));
            end;
          end;

          if LogSumi then
          begin
            IsSumi := (Pos('vksumi', LowLine) > 0);
            if IsSumi then
            begin
              if SumiCentFd >= 0 then fpWrite(SumiCentFd, PChar(OutLine), Length(OutLine));
            end;
          end;

          if LogBasalt then
          begin
            IsBasalt := (Pos('vkbasalt', LowLine) > 0);
            if IsBasalt then
            begin
              if BasaltCentFd >= 0 then fpWrite(BasaltCentFd, PChar(OutLine), Length(OutLine));
            end;
          end;

          if LogMango then
          begin
            IsMango := (Pos('mangohud', LowLine) > 0) or
                       (Pos('mangoapp', LowLine) > 0);
            if IsMango then
            begin
              if MangoCentFd >= 0 then fpWrite(MangoCentFd, PChar(OutLine), Length(OutLine));
            end;
          end;

          if LogDlss then
          begin
            IsDlss := (Pos('dlss-enabler', LowLine) > 0) or
                      (Pos('dlssenabler', LowLine) > 0) or
                      (Pos('fakenvapi', LowLine) > 0);
            if IsDlss then
            begin
              if DlssCentFd >= 0 then fpWrite(DlssCentFd, PChar(OutLine), Length(OutLine));
            end;
          end;

          if LogHelix then
          begin
            IsHelix := (Pos('helixsr', LowLine) > 0) or
                       (Pos('hxsr', LowLine) > 0) or
                       (Pos('dx12_upscaler', LowLine) > 0) or
                       (Pos('helix', LowLine) > 0);
            if IsHelix then
            begin
              if HelixCentFd >= 0 then fpWrite(HelixCentFd, PChar(OutLine), Length(OutLine));
            end;
          end;

          if LogAfmf then
          begin
            IsAfmf := (Pos('afmf', LowLine) > 0) or
                      (Pos('fluid motion', LowLine) > 0);
            if IsAfmf then
            begin
              if AfmfCentFd >= 0 then fpWrite(AfmfCentFd, PChar(OutLine), Length(OutLine));
            end;
          end;
        end;
      end
      else if Buf[i] <> #13 then
        LineBuf := LineBuf + Buf[i];
    end;
  end;
  end;

  if LineBuf <> '' then
  begin
    Line := TrimRight(LineBuf);
    LowLine := LowerCase(Line);
    OutLine := FormatDateTime('yyyy-MM-dd hh:nn:ss', Now) + ' - ' + Line + LineEnding;

    if LogMako and ((Pos('mako', LowLine) > 0) or (Pos('lsfg', LowLine) > 0) or (Pos('lossless', LowLine) > 0)) then
    begin
      if MakoCentFd >= 0 then fpWrite(MakoCentFd, PChar(OutLine), Length(OutLine));
    end;

    if LogLsfg and ((Pos('lsfg', LowLine) > 0) or (Pos('lossless', LowLine) > 0)) then
    begin
      if LsfgCentFd >= 0 then fpWrite(LsfgCentFd, PChar(OutLine), Length(OutLine));
    end;

    if LogOpti and ((Pos('optiscaler', LowLine) > 0) or (Pos('nvngx', LowLine) > 0) or (Pos('fakenvapi', LowLine) > 0)) then
    begin
      if OptiCentFd >= 0 then fpWrite(OptiCentFd, PChar(OutLine), Length(OutLine));
    end;

    if LogSumi and (Pos('vksumi', LowLine) > 0) then
    begin
      if SumiCentFd >= 0 then fpWrite(SumiCentFd, PChar(OutLine), Length(OutLine));
    end;

    if LogBasalt and (Pos('vkbasalt', LowLine) > 0) then
    begin
      if BasaltCentFd >= 0 then fpWrite(BasaltCentFd, PChar(OutLine), Length(OutLine));
    end;

    if LogMango and ((Pos('mangohud', LowLine) > 0) or (Pos('mangoapp', LowLine) > 0)) then
    begin
      if MangoCentFd >= 0 then fpWrite(MangoCentFd, PChar(OutLine), Length(OutLine));
    end;

    if LogDlss and ((Pos('dlss-enabler', LowLine) > 0) or (Pos('dlssenabler', LowLine) > 0) or (Pos('fakenvapi', LowLine) > 0)) then
    begin
      if DlssCentFd >= 0 then fpWrite(DlssCentFd, PChar(OutLine), Length(OutLine));
    end;

    if LogHelix and ((Pos('helixsr', LowLine) > 0) or (Pos('hxsr', LowLine) > 0) or (Pos('dx12_upscaler', LowLine) > 0) or (Pos('helix', LowLine) > 0)) then
    begin
      if HelixCentFd >= 0 then fpWrite(HelixCentFd, PChar(OutLine), Length(OutLine));
    end;

    if LogAfmf and ((Pos('afmf', LowLine) > 0) or (Pos('fluid motion', LowLine) > 0)) then
    begin
      if AfmfCentFd >= 0 then fpWrite(AfmfCentFd, PChar(OutLine), Length(OutLine));
    end;
  end;

  if MakoCentFd >= 0 then fpClose(MakoCentFd);
  if LsfgCentFd >= 0 then fpClose(LsfgCentFd);
  if OptiCentFd >= 0 then fpClose(OptiCentFd);
  if SumiCentFd >= 0 then fpClose(SumiCentFd);
  if BasaltCentFd >= 0 then fpClose(BasaltCentFd);
  if MangoCentFd >= 0 then fpClose(MangoCentFd);
  if DlssCentFd >= 0 then fpClose(DlssCentFd);
  if HelixCentFd >= 0 then fpClose(HelixCentFd);
  if AfmfCentFd >= 0 then fpClose(AfmfCentFd);
  if ReadFd >= 0 then fpClose(ReadFd);
  if OrigStderrFd >= 0 then fpClose(OrigStderrFd);

  // Synchronize all file-based tool logs from GameDir to CentralLogDir
  SyncGameDirLogsToCentral(AGameDir, ACentralDir);

  fpExit(0);
end;

function GetCommandOutput(const Cmd: string): string;
begin
  Result := '';
  try
    // RunCommand drains stdout/stderr while waiting; poWaitOnExit with
    // read-after-exit deadlocked once output exceeded the pipe buffer.
    RunCommand('/bin/sh', ['-c', Cmd], Result);
    Result := Trim(Result);
  except
    on E: Exception do
      Log('Error running shell command: ' + E.Message);
  end;
end;

function IsElfBinary(const AFilePath: string): Boolean;
var
  F: TFileStream;
  Magic: array[0..3] of Byte;
begin
  Result := False;
  if (AFilePath = '') or not FileExists(AFilePath) or DirectoryExists(AFilePath) then Exit;
  try
    F := TFileStream.Create(AFilePath, fmOpenRead or fmShareDenyNone);
    try
      if F.Size >= 4 then
      begin
        F.ReadBuffer(Magic, 4);
        Result := (Magic[0] = $7F) and (Magic[1] = Ord('E')) and
                  (Magic[2] = Ord('L')) and (Magic[3] = Ord('F'));
      end;
    finally
      F.Free;
    end;
  except
    Result := False;
  end;
end;

// True only for ELF programs (PT_INTERP header present), not shared libraries.
// e_type cannot be used: PIE executables are ET_DYN just like .so files.
function IsElfExecutable(const AFilePath: string): Boolean;
var
  F: TFileStream;
  Ident: array[0..15] of Byte;
  PhOff: QWord;
  PhOff32, PType: LongWord;
  PhEntSize, PhNum, i: Word;
begin
  Result := False;
  if not IsElfBinary(AFilePath) then Exit;
  try
    F := TFileStream.Create(AFilePath, fmOpenRead or fmShareDenyNone);
    try
      F.ReadBuffer(Ident, 16);
      // Only little-endian ELF32/ELF64 is parsed; anything else is not a game binary here
      if (Ident[5] <> 1) or not (Ident[4] in [1, 2]) then Exit;
      if Ident[4] = 2 then
      begin
        // ELFCLASS64
        F.Position := 32;
        F.ReadBuffer(PhOff, 8);
        F.Position := 54;
      end
      else
      begin
        // ELFCLASS32
        F.Position := 28;
        F.ReadBuffer(PhOff32, 4);
        PhOff := PhOff32;
        F.Position := 42;
      end;
      F.ReadBuffer(PhEntSize, 2);
      F.ReadBuffer(PhNum, 2);
      if (PhNum = 0) or (PhNum = $FFFF) or (PhEntSize < 4) then Exit;
      for i := 0 to PhNum - 1 do
      begin
        F.Position := PhOff + QWord(i) * PhEntSize;
        F.ReadBuffer(PType, 4);
        if PType = 3 then // PT_INTERP
        begin
          Result := True;
          Exit;
        end;
      end;
    finally
      F.Free;
    end;
  except
    Result := False;
  end;
end;

function IsKnownWrapper(const AName: string): Boolean;
var
  Low: string;
begin
  Low := LowerCase(AName);
  Result := (Low = 'env') or
            (Low = 'gamemoderun') or
            (Low = 'mangohud') or
            (Low = 'mangoapp') or
            (Low = 'vkbasalt') or
            (Low = 'vksumi') or
            (Low = 'optirun') or
            (Low = 'primrun') or
            (Low = 'prime-run') or
            (Low = 'gamescope') or
            (Low = 'kde-inhibit') or
            (Low = 'systemd-inhibit') or
            (Low = 'obs-gamecapture') or
            (Low = 'strangle') or
            (Low = 'game-performance') or
            (Low = 'pressure-vessel-wrap') or
            (Low = 'steam-runtime-launch-client') or
            (Low = 'steam-launch-wrapper') or
            (Low = '_v2-entry-point') or
            (Low = 'sh') or
            (Low = 'bash') or
            (Low = 'zsh') or
            (Low = 'python') or
            (Low = 'python3') or
            (Low = 'perl') or
            (Low = 'flatpak-spawn') or
            (Low = 'steam') or
            (Low = 'bgmod') or
            (Low = 'fgmod');
end;

function IsNativeExecutable(const AExeName: string): Boolean;
begin
  Result := (AExeName <> '') and (LowerCase(ExtractFileExt(AExeName)) <> '.exe');
end;

const
  PE_MACHINE_I386 = $014C;
  PE_MACHINE_AMD64 = $8664;

// Reads the Machine field of a Windows PE executable: e_lfanew (uint32 at
// 0x3C) points at the "PE\0\0" signature, followed by the Machine uint16.
// Returns 0 when the file is missing, unreadable or not a valid PE image.
function GetPEMachine(const AExePath: string): Word;
var
  Stream: TFileStream;
  PeOffset: LongWord;
  Signature: array[0..3] of Byte;
  Machine: Word;
begin
  Result := 0;
  if (AExePath = '') or not FileExists(AExePath) then Exit;
  try
    Stream := TFileStream.Create(AExePath, fmOpenRead or fmShareDenyNone);
    try
      if Stream.Size < $40 then Exit;
      Stream.Position := $3C;
      if Stream.Read(PeOffset, SizeOf(PeOffset)) <> SizeOf(PeOffset) then Exit;
      PeOffset := LEtoN(PeOffset);
      if Int64(PeOffset) + 6 > Stream.Size then Exit;
      Stream.Position := PeOffset;
      if Stream.Read(Signature, SizeOf(Signature)) <> SizeOf(Signature) then Exit;
      if (Signature[0] <> $50) or (Signature[1] <> $45) or
         (Signature[2] <> 0) or (Signature[3] <> 0) then Exit;
      if Stream.Read(Machine, SizeOf(Machine)) <> SizeOf(Machine) then Exit;
      Result := LEtoN(Machine);
    finally
      Stream.Free;
    end;
  except
    Result := 0;
  end;
end;

// Picks the ReShade runtime matching the game's architecture. A 64-bit DLL
// cannot be loaded into a 32-bit process, so i386 executables get
// ReShade32.dll. Anything else, or an unreadable exe, keeps ReShade64.dll.
function SelectReShadeDllName(const AExePath: string): string;
var
  Machine: Word;
begin
  Machine := GetPEMachine(AExePath);
  if Machine = PE_MACHINE_I386 then
  begin
    Result := 'ReShade32.dll';
    Log('Detected 32-bit (i386) game executable: ' + AExePath + '. Using ReShade32.dll.');
  end
  else if Machine = PE_MACHINE_AMD64 then
  begin
    Result := 'ReShade64.dll';
    Log('Detected 64-bit (x86-64) game executable: ' + AExePath + '. Using ReShade64.dll.');
  end
  else
  begin
    Result := 'ReShade64.dll';
    Log('Warning: Could not determine game executable architecture (' + AExePath + '). Falling back to ReShade64.dll.');
  end;
end;

function IsReShadeRuntimeName(const AFileName: string): Boolean;
begin
  Result := SameText(AFileName, 'ReShade64.dll') or SameText(AFileName, 'ReShade32.dll');
end;

function BuildActiveInList(const AExeName, ANativeElf: string): string;
var
  Prof: string;
begin
  Prof := ChangeFileExt(ExtractFileName(AExeName), '');
  if Prof = '' then Prof := AExeName;
  
  if IsNativeExecutable(AExeName) then
  begin
    Result := '["' + AExeName + '"';
    if Prof <> AExeName then
      Result := Result + ', "' + Prof + '"';
    if LowerCase(Prof) <> Prof then
      Result := Result + ', "' + LowerCase(Prof) + '"';
    if (ANativeElf <> '') and (ANativeElf <> AExeName) then
      Result := Result + ', "' + ANativeElf + '"';
    Result := Result + ']';
  end
  else
  begin
    Result := '["' + AExeName + '", "' + Prof + '", "' + Prof + '.exe", "' + Prof + '_dx12.exe", "' + Prof + '_dx11.exe", "' + LowerCase(Prof) + '_dx12.exe", "' + LowerCase(Prof) + '_dx11.exe", "wine64-preloader", "wine-preloader"]';
  end;
end;

function FindElfInDirectory(const ADir: string; MaxDepth: Integer = 2; AProgramsOnly: Boolean = True): string;
var
  SR: TSearchRec;
  CleanDir, Res: string;
begin
  Result := '';
  if (ADir = '') or not DirectoryExists(ADir) or (MaxDepth < 0) then Exit;
  CleanDir := IncludeTrailingPathDelimiter(ADir);
  
  // First pass: check direct files in ADir
  if FindFirst(CleanDir + '*', faAnyFile, SR) = 0 then
  begin
    try
      repeat
        if (SR.Name <> '.') and (SR.Name <> '..') and ((SR.Attr and faDirectory) = 0) then
        begin
          if ((AProgramsOnly and IsElfExecutable(CleanDir + SR.Name)) or
              (not AProgramsOnly and IsElfBinary(CleanDir + SR.Name))) and
             not IsKnownWrapper(SR.Name) then
          begin
            Result := SR.Name;
            Break;
          end;
        end;
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;
  
  // Second pass: check subdirectories
  if (Result = '') and (MaxDepth > 0) then
  begin
    if FindFirst(CleanDir + '*', faDirectory, SR) = 0 then
    begin
      try
        repeat
          if (SR.Name <> '.') and (SR.Name <> '..') and ((SR.Attr and faDirectory) <> 0) then
          begin
            Res := FindElfInDirectory(CleanDir + SR.Name, MaxDepth - 1, AProgramsOnly);
            if Res <> '' then
            begin
              Result := Res;
              Break;
            end;
          end;
        until FindNext(SR) <> 0;
      finally
        FindClose(SR);
      end;
    end;
  end;
end;

function FindUEShippingExe(const BaseDir: string; Depth: Integer): string;
var
  SR: TSearchRec;
  SearchPath, Res: string;
begin
  Result := '';
  if Depth > 4 then Exit;
  
  if DirectoryExists(IncludeTrailingPathDelimiter(BaseDir) + 'Binaries' + PathDelim + 'Win64') then
  begin
    SearchPath := IncludeTrailingPathDelimiter(BaseDir) + 'Binaries' + PathDelim + 'Win64' + PathDelim + '*.exe';
    if FindFirst(SearchPath, faAnyFile, SR) = 0 then
    begin
      try
        repeat
          if (SR.Attr and faDirectory) = 0 then
          begin
            Result := IncludeTrailingPathDelimiter(BaseDir) + 'Binaries' + PathDelim + 'Win64';
            TargetExeName := SR.Name;
            Break;
          end;
        until FindNext(SR) <> 0;
      finally
        FindClose(SR);
      end;
      if Result <> '' then Exit;
    end;
  end;

  if DirectoryExists(IncludeTrailingPathDelimiter(BaseDir) + 'Binaries' + PathDelim + 'Linux') then
  begin
    SearchPath := IncludeTrailingPathDelimiter(BaseDir) + 'Binaries' + PathDelim + 'Linux' + PathDelim + '*';
    if FindFirst(SearchPath, faAnyFile, SR) = 0 then
    begin
      try
        repeat
          if (SR.Attr and faDirectory) = 0 then
          begin
            if IsElfBinary(IncludeTrailingPathDelimiter(BaseDir) + 'Binaries' + PathDelim + 'Linux' + PathDelim + SR.Name) then
            begin
              Result := IncludeTrailingPathDelimiter(BaseDir) + 'Binaries' + PathDelim + 'Linux';
              TargetExeName := SR.Name;
              Break;
            end;
          end;
        until FindNext(SR) <> 0;
      finally
        FindClose(SR);
      end;
      if Result <> '' then Exit;
    end;
  end;

  SearchPath := IncludeTrailingPathDelimiter(BaseDir) + '*';
  if FindFirst(SearchPath, faDirectory, SR) = 0 then
  begin
    try
      repeat
        if (SR.Name <> '.') and (SR.Name <> '..') and ((SR.Attr and faDirectory) <> 0) then
        begin
          if (UpperCase(SR.Name) <> 'ENGINE') and
             (UpperCase(SR.Name) <> 'BUGREPORTCLIENT') and
             (UpperCase(SR.Name) <> 'CRASHREPORTCLIENT') then
          begin
            Res := FindUEShippingExe(IncludeTrailingPathDelimiter(BaseDir) + SR.Name, Depth + 1);
            if Res <> '' then
            begin
              Result := Res;
              Break;
            end;
          end;
        end;
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;
end;

procedure CopyDirectory(const SrcDir, DestDir: string);
var
  SR: TSearchRec;
  SrcFile, DestFile: string;
begin
  if not DirectoryExists(DestDir) then
    ForceDirectories(DestDir);
    
  if FindFirst(IncludeTrailingPathDelimiter(SrcDir) + '*', faAnyFile, SR) = 0 then
  begin
    try
      repeat
        if (SR.Name <> '.') and (SR.Name <> '..') then
        begin
          SrcFile := IncludeTrailingPathDelimiter(SrcDir) + SR.Name;
          DestFile := IncludeTrailingPathDelimiter(DestDir) + SR.Name;
          
          if (SR.Attr and faDirectory) <> 0 then
            CopyDirectory(SrcFile, DestFile)
          else
          begin
            try
              if FileExists(DestFile) then
                DeleteFile(DestFile);
              CopyFile(SrcFile, DestFile);
              // Ensure permissions are copied
              fpChmod(DestFile, &755);
            except
              on E: Exception do
                Log('Failed to copy file ' + SrcFile + ' -> ' + DestFile + ': ' + E.Message);
            end;
          end;
        end;
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;
end;

function DetectRDNAArchitectureSysfs: Integer;
var
  SR: TSearchRec;
  DeviceDir, Vendor, DeviceId, Uevent, Haystack: string;
  Markers: array[0..31] of string;
  i: Integer;

  function ReadText(const APath: string): string;
  var
    Lines: TStringList;
  begin
    Result := '';
    if not FileExists(APath) then Exit;
    Lines := TStringList.Create;
    try
      try
        Lines.LoadFromFile(APath);
        Result := LowerCase(Lines.Text);
      except
        Result := '';
      end;
    finally
      Lines.Free;
    end;
  end;

begin
  Result := 2;
  Markers[0] := 'navi4';
  Markers[1] := 'navi 4';
  Markers[2] := 'navi44';
  Markers[3] := 'navi 44';
  Markers[4] := 'navi48';
  Markers[5] := 'navi 48';
  Markers[6] := 'gfx12';
  Markers[7] := 'rx 9';
  Markers[8] := 'rx9';
  Markers[9] := 'radeon 9';
  Markers[10] := '9070';
  Markers[11] := '9060';
  Markers[12] := '9080';
  Markers[13] := '9050';
  Markers[14] := '7590';
  Markers[15] := '7591';
  Markers[16] := '7592';
  Markers[17] := '7593';
  Markers[18] := '7500';
  Markers[19] := '7501';
  Markers[20] := '7502';
  Markers[21] := '7503';
  Markers[22] := '7504';
  Markers[23] := '7505';
  Markers[24] := '7506';
  Markers[25] := 'rdna4';
  Markers[26] := 'rdna 4';
  Markers[27] := 'navi4x';
  Markers[28] := 'gfx1200';
  Markers[29] := 'gfx1201';
  Markers[30] := 'gfx1202';
  Markers[31] := '';

  if FindFirst('/sys/class/drm/card*', faAnyFile, SR) = 0 then
  try
    repeat
      DeviceDir := IncludeTrailingPathDelimiter('/sys/class/drm/' + SR.Name) + 'device';
      if DirectoryExists(DeviceDir) then
      begin
        Vendor := ReadText(DeviceDir + '/vendor');
        if Pos('1002', Vendor) > 0 then
        begin
          DeviceId := ReadText(DeviceDir + '/device');
          Uevent := ReadText(DeviceDir + '/uevent');
          Haystack := DeviceId + ' ' + Uevent;
          for i := Low(Markers) to High(Markers) do
          begin
            if (Markers[i] <> '') and (Pos(Markers[i], Haystack) > 0) then
            begin
              Result := 1;
              Exit;
            end;
          end;
        end;
      end;
    until FindNext(SR) <> 0;
  finally
    FindClose(SR);
  end;
end;

function GetGOverlayBaseDataPath(const LocalBgmodPath: string): string;
var
  DataHome, FlatpakBase: string;
  PosFlatpak: Integer;
begin
  PosFlatpak := Pos('io.github.benjamimgois.goverlay', LocalBgmodPath);
  if PosFlatpak > 0 then
  begin
    FlatpakBase := Copy(LocalBgmodPath, 1, PosFlatpak + Length('io.github.benjamimgois.goverlay'));
    Result := IncludeTrailingPathDelimiter(FlatpakBase) + 'data' + PathDelim + 'goverlay';
  end
  else
  begin
    DataHome := GetEnvironmentVariable('XDG_DATA_HOME');
    if DataHome = '' then
      DataHome := GetUserDir + '.local/share';
    Result := IncludeTrailingPathDelimiter(DataHome) + 'goverlay';
  end;
  Result := IncludeTrailingPathDelimiter(Result);
end;

function GetGlobalBGModPath(const LocalBgmodPath: string): string;
var
  UpscalerType: Integer;
  OptChannel: Integer;
  DlssNrArch: Integer;
  DlssNrResolvedArch: Integer;
  EffectiveArch: Integer;
  Ini: TIniFile;
  ChannelFolder: string;
  BaseDir: string;
begin
  UpscalerType := 0;
  OptChannel := 0;
  DlssNrArch := 0;
  DlssNrResolvedArch := 0;
  if FileExists(IncludeTrailingPathDelimiter(LocalBgmodPath) + 'bgmod.conf') then
  begin
    Ini := TIniFile.Create(IncludeTrailingPathDelimiter(LocalBgmodPath) + 'bgmod.conf');
    try
      UpscalerType := Ini.ReadInteger('Config', 'UPSCALER_TYPE', 0);
      OptChannel := Ini.ReadInteger('Config', 'OPT_CHANNEL', 0);
      DlssNrArch := Ini.ReadInteger('Config', 'DLSSNR_ARCH', 0);
      DlssNrResolvedArch := Ini.ReadInteger('Config', 'DLSSNR_RESOLVED_ARCH', 0);
    finally
      Ini.Free;
    end;
  end;

  // Resolve the base data directory (Flatpak-aware) so the DLSS-NR
  // channel fallback below can probe candidate directories.
  BaseDir := GetGOverlayBaseDataPath(LocalBgmodPath);

  if UpscalerType = 1 then
  begin
    if OptChannel = 1 then
      ChannelFolder := 'dlssenabler-edge'
    else
      ChannelFolder := 'dlssenabler-stable';
  end
  else if UpscalerType = 3 then
    ChannelFolder := 'optiscaler-helixsr'
  else if UpscalerType = 4 then
  begin
    if DlssNrArch = 1 then
      EffectiveArch := 1
    else if DlssNrArch = 2 then
      EffectiveArch := 2
    else if DlssNrResolvedArch in [1, 2] then
      EffectiveArch := DlssNrResolvedArch
    else
      EffectiveArch := DetectRDNAArchitectureSysfs;

    if EffectiveArch = 1 then
    begin
      ChannelFolder := 'dlss-nr-rdna4';
      Log('DLSS-NR target architecture: RDNA4');
    end
    else
    begin
      ChannelFolder := 'dlss-nr-rdna3';
      Log('DLSS-NR target architecture: RDNA3');
    end;

    if not DirectoryExists(IncludeTrailingPathDelimiter(BaseDir) + ChannelFolder) then
    begin
      if (ChannelFolder = 'dlss-nr-rdna4') and DirectoryExists(IncludeTrailingPathDelimiter(BaseDir) + 'dlss-nr-rdna3') then
      begin
        Log('Warning: Target DLSS-NR channel ' + ChannelFolder + ' not found in ' + BaseDir + '; falling back to dlss-nr-rdna3');
        ChannelFolder := 'dlss-nr-rdna3';
      end
      else if (ChannelFolder = 'dlss-nr-rdna3') and DirectoryExists(IncludeTrailingPathDelimiter(BaseDir) + 'dlss-nr-rdna4') then
      begin
        Log('Warning: Target DLSS-NR channel ' + ChannelFolder + ' not found in ' + BaseDir + '; falling back to dlss-nr-rdna4');
        ChannelFolder := 'dlss-nr-rdna4';
      end;
    end;
  end
  else if OptChannel = 2 then
    ChannelFolder := 'optiscaler-custom'
  else if OptChannel = 1 then
    ChannelFolder := 'optiscaler-edge'
  else
    ChannelFolder := 'optiscaler-stable';

  Result := IncludeTrailingPathDelimiter(BaseDir) + ChannelFolder;
  Result := IncludeTrailingPathDelimiter(Result);
end;

function GetFsr4BasePath(const LocalBgmodPath: string): string;
begin
  Result := IncludeTrailingPathDelimiter(GetGOverlayBaseDataPath(LocalBgmodPath)) + 'FSR4' + PathDelim;
end;

function GetFileSize(const APath: string): Int64;
var
  sb: stat;
begin
  Result := -1;
  if (APath <> '') and (FpStat(PChar(APath), sb) = 0) then
    Result := sb.st_size;
end;

// Compare specific keys between two goverlay.vars files.
// ignoreFsrVersion=True  -> only OptiScalerVersion/FakeNVAPI/DLSS-Enabler/Streamline (cache sync check)
// ignoreFsrVersion=False -> also includes fsrversion (GameDir freshness check)
function NeedsUpdateWithKeys(const LocalPath, GlobalPath: string; IgnoreFsrVersion: Boolean): Boolean;
var
  LocalVars, GlobalVars: string;
  LocalSL, GlobalSL: TStringList;
  LocalVal, GlobalVal: string;
  VersionKeys: array[0..5] of string = (
    'optiscalerversion',
    'fakenvapiversion',
    'dlssenablerversion',
    'streamlineversion',
    'upscalertype',
    'fsrversion'
  );
  k, LastKey: Integer;

  function GetValFromList(SL: TStringList; const AKey: string): string;
  var
    j, sp: Integer;
    ln, k2: string;
  begin
    Result := '';
    for j := 0 to SL.Count - 1 do
    begin
      ln := Trim(SL[j]);
      sp := Pos('=', ln);
      if sp > 0 then
      begin
        k2 := Trim(Copy(ln, 1, sp - 1));
        if SameText(k2, AKey) then
        begin
          Result := Trim(Copy(ln, sp + 1, Length(ln)));
          Exit;
        end;
      end;
    end;
  end;

begin
  Result := False;
  LocalVars  := IncludeTrailingPathDelimiter(LocalPath)  + 'goverlay.vars';
  GlobalVars := IncludeTrailingPathDelimiter(GlobalPath) + 'goverlay.vars';

  if not FileExists(GlobalVars) then Exit;
  if not FileExists(LocalVars) then
  begin
    Result := True;
    Exit;
  end;

  // When ignoring fsrversion (cache sync), compare all version keys except fsrversion (last key).
  if IgnoreFsrVersion then
    LastKey := 4
  else
    LastKey := 5;

  LocalSL  := TStringList.Create;
  GlobalSL := TStringList.Create;
  try
    try
      LocalSL.LoadFromFile(LocalVars);
      GlobalSL.LoadFromFile(GlobalVars);
      for k := 0 to LastKey do
      begin
        LocalVal  := GetValFromList(LocalSL,  VersionKeys[k]);
        GlobalVal := GetValFromList(GlobalSL, VersionKeys[k]);
        if LocalVal <> GlobalVal then
        begin
          Result := True;
          Exit;
        end;
      end;
    except
      on E: Exception do
        Log('Error loading vars files for comparison: ' + E.Message);
    end;
  finally
    LocalSL.Free;
    GlobalSL.Free;
  end;
end;

// Cache → ConfigDir: ignore fsrversion (user preference, not a version change)
function NeedsLocalUpdate(const LocalPath, GlobalPath: string): Boolean;
begin
  Result := NeedsUpdateWithKeys(LocalPath, GlobalPath, True);
end;

// ConfigDir → GameDir: include fsrversion so an INT8/Latest change triggers reinstall.
// Also performs file-level integrity checks for Streamline and proxy libraries.
function NeedsGameDirUpdate(const LocalPath, GlobalPath: string): Boolean;
var
  i: Integer;
begin
  Result := NeedsUpdateWithKeys(LocalPath, GlobalPath, False);
  if Result then Exit;

  // Additional file integrity check for DLSS Enabler / Streamline:
  // If any Streamline DLL in SourceDir is missing or has a different size in GameDir, trigger reinstall
  if UpscalerType = 1 then
  begin
    for i := 0 to High(StreamlineDlls) do
    begin
      if FileExists(SourceDir + StreamlineDlls[i]) then
      begin
        if (not FileExists(LocalPath + StreamlineDlls[i])) or
           (GetFileSize(LocalPath + StreamlineDlls[i]) <> GetFileSize(SourceDir + StreamlineDlls[i])) then
        begin
          Log('Streamline DLL ' + StreamlineDlls[i] + ' missing or size mismatch in game directory, update needed.');
          Result := True;
          Exit;
        end;
      end;
    end;
  end
  else if UpscalerType = 3 then
  begin
    if HelixSrNativeDlss = 1 then
    begin
      if (not FileExists(LocalPath + 'dxgi.dll')) or (not FileExists(LocalPath + 'nvngx.dll')) then
      begin
        Log('HelixSR Native DLSS files missing in game directory, update needed.');
        Result := True;
        Exit;
      end;
    end
    else
    begin
      if (not FileExists(LocalPath + DllName)) or
         (not FileExists(LocalPath + 'OptiScaler.dll')) or
         (not FileExists(LocalPath + 'HelixSR' + PathDelim + 'helixsr.dll')) or
         (DirectoryExists(GlobalPath + 'helixsr-scaler' + PathDelim + 'OptiScaler') and (not DirectoryExists(LocalPath + 'OptiScaler'))) then
      begin
        Log('HelixSR OptiScaler files missing in game directory, update needed.');
        Result := True;
        Exit;
      end;
    end;
  end
  else if UpscalerType = 4 then
  begin
    if (not FileExists(LocalPath + DllName)) or
       (not DirectoryExists(LocalPath + 'dlssnr-amd')) or
       ((FileExists(SourceDir + 'optiscaler' + PathDelim + 'dlssnr_core.dll') or
         FileExists(SourceDir + 'dlssnr_core.dll')) and
        (not FileExists(LocalPath + 'dlssnr_core.dll'))) or
       (FileExists(SourceDir + 'optiscaler' + PathDelim + 'asi' + PathDelim + 'dlssnr-amd.asi') and
        ((not FileExists(LocalPath + 'OptiScaler' + PathDelim + 'plugins' + PathDelim + 'dlssnr-amd.asi')) or
         (GetFileSize(LocalPath + 'OptiScaler' + PathDelim + 'plugins' + PathDelim + 'dlssnr-amd.asi') <>
          GetFileSize(SourceDir + 'optiscaler' + PathDelim + 'asi' + PathDelim + 'dlssnr-amd.asi')))) or
       (FileExists(SourceDir + 'optiscaler' + PathDelim + 'asi' + PathDelim + 'nr_present_probe.exe') and
        ((not FileExists(LocalPath + 'dlssnr-amd' + PathDelim + 'nr_present_probe.exe')) or
         (GetFileSize(LocalPath + 'dlssnr-amd' + PathDelim + 'nr_present_probe.exe') <>
          GetFileSize(SourceDir + 'optiscaler' + PathDelim + 'asi' + PathDelim + 'nr_present_probe.exe')))) then
    begin
      Log('DLSS-NR files missing or outdated in game directory, update needed.');
      Result := True;
      Exit;
    end;
  end;
end;



// Marker-based ownership check.
// A proxy DLL is GOverlay-owned when:
// 1. Primary check: goverlay.vars in TargetDir records proxydll=<name>,
//    and FileName matches that recorded name.
// 2. Fallback check (legacy installs where proxydll is not yet recorded):
//    goverlay.vars exists and the file size of FileName matches one of the
//    candidate OptiScaler/proxy DLLs in BgmodPath, GlobalPath, or the
//    central cache directories. Third-party DLLs (e.g. ReShade) with differing
//    sizes are preserved.
function IsProxyDllName(const FileName: string): Boolean; forward;
function ReadVarFromFile(const FilePath, Key: string): string; forward;
procedure RemoveVarFromFile(const FilePath, Key: string); forward;
function IsGOverlaySourcePayload(const AGameDir, ASourceDir, FileName: string): Boolean; forward;
function IsGOverlayInstalledDll(const AGameDir, FileName: string): Boolean; forward;

function IsGOverlayProxyFile(const TargetDir, FileName: string): Boolean;
var
  VarsFile, RecordedProxy, RecordedReshade, TargetFile: string;
  TargetSize: Int64;
  CandidatePath, GlobalPath, DataHome, ConfPath: string;
  Folders: array[0..5] of string;
  f: Integer;
  Ini: TIniFile;
begin
  Result := False;
  if not IsProxyDllName(FileName) then Exit;

  VarsFile := IncludeTrailingPathDelimiter(TargetDir) + 'goverlay.vars';
  if not FileExists(VarsFile) then Exit;

  // Primary tier: explicit proxydll or reshadeproxy marker in goverlay.vars
  RecordedProxy := ReadVarFromFile(VarsFile, 'proxydll');
  if (RecordedProxy <> '') and SameText(RecordedProxy, FileName) then
  begin
    Result := True;
    Exit;
  end;

  RecordedReshade := ReadVarFromFile(VarsFile, 'reshadeproxy');
  if (RecordedReshade <> '') and SameText(RecordedReshade, FileName) then
  begin
    Result := True;
    Exit;
  end;

  // Fallback 1: check bgmod.conf in TargetDir or ConfigDir
  ConfPath := IncludeTrailingPathDelimiter(TargetDir) + 'bgmod.conf';
  if not FileExists(ConfPath) and (ConfigDir <> '') then
    ConfPath := IncludeTrailingPathDelimiter(ConfigDir) + 'bgmod.conf';
  if FileExists(ConfPath) then
  begin
    Ini := TIniFile.Create(ConfPath);
    try
      RecordedProxy := Ini.ReadString('Config', 'DLL', '');
      RecordedReshade := Ini.ReadString('Config', 'RESHADE_DLL', '');
    finally
      Ini.Free;
    end;
    // Do not trust the configured filename alone: fall through to payload size
    // verification so third-party proxies sharing the same name (e.g. Cyber
    // Engine Tweaks version.dll or RED4ext winmm.dll) are never claimed.
    if ((RecordedProxy <> '') and SameText(RecordedProxy, FileName)) or
       ((RecordedReshade <> '') and SameText(RecordedReshade, FileName)) then
      Log('Proxy ' + FileName + ' recorded in bgmod.conf; verifying file payload before cleanup.');
  end;

  // Fallback 2: if dlssenablerversion is present in legacy goverlay.vars without proxydll,
  // the deployed proxy was version.dll
  if ReadVarFromFile(VarsFile, 'dlssenablerversion') <> '' then
  begin
    if SameText(FileName, 'version.dll') then
    begin
      Result := True;
      Exit;
    end;
  end;

  // Fallback 3 for legacy installs: compare file size against candidate OptiScaler or ReShade DLLs
  TargetFile := IncludeTrailingPathDelimiter(TargetDir) + FileName;
  TargetSize := GetFileSize(TargetFile);
  if TargetSize <= 0 then Exit;

  // 1. Check local BgmodPath
  if BgmodPath <> '' then
  begin
    if (TargetSize = GetFileSize(IncludeTrailingPathDelimiter(BgmodPath) + 'renames' + PathDelim + FileName)) or
       (TargetSize = GetFileSize(IncludeTrailingPathDelimiter(BgmodPath) + 'OptiScaler.dll')) then
    begin
      Result := True;
      Exit;
    end;
  end;

  // 1b. Check the per-game ConfigDir payload
  if ConfigDir <> '' then
  begin
    if TargetSize = GetFileSize(IncludeTrailingPathDelimiter(ConfigDir) + FileName) then
    begin
      Result := True;
      Exit;
    end;
  end;

  // 2. Check GlobalPath
  GlobalPath := GetGlobalBGModPath(ProfileDir);
  if GlobalPath <> '' then
  begin
    if (TargetSize = GetFileSize(IncludeTrailingPathDelimiter(GlobalPath) + 'renames' + PathDelim + FileName)) or
       (TargetSize = GetFileSize(IncludeTrailingPathDelimiter(GlobalPath) + 'OptiScaler.dll')) then
    begin
      Result := True;
      Exit;
    end;
  end;

  // 3. Check central cache folders under GOverlay data path
  DataHome := GetGOverlayBaseDataPath(BgmodPath);

  Folders[0] := 'optiscaler-stable';
  Folders[1] := 'optiscaler-edge';
  Folders[2] := 'optiscaler-custom';
  Folders[3] := 'dlssenabler-stable';
  Folders[4] := 'dlssenabler-edge';
  Folders[5] := 'optiscaler-helixsr';

  for f := 0 to High(Folders) do
  begin
    CandidatePath := DataHome + Folders[f] + PathDelim;
    if DirectoryExists(CandidatePath) then
    begin
      if (TargetSize = GetFileSize(CandidatePath + 'renames' + PathDelim + FileName)) or
         (TargetSize = GetFileSize(CandidatePath + 'OptiScaler.dll')) or
         (TargetSize = GetFileSize(CandidatePath + 'helixsr-scaler' + PathDelim + 'OptiScaler.dll')) or
         (TargetSize = GetFileSize(CandidatePath + 'optiscaler' + PathDelim + 'OptiScaler.dll')) or
         (TargetSize = GetFileSize(CandidatePath + 'dlss-loader' + PathDelim + 'dxgi.dll')) or
         (TargetSize = GetFileSize(CandidatePath + FileName)) then
      begin
        Result := True;
        Exit;
      end;
    end;
  end;

  // 4. Check central ReShade bin folder
  CandidatePath := DataHome + 'reshade' + PathDelim + 'bin' + PathDelim;
  if DirectoryExists(CandidatePath) then
  begin
    if (TargetSize = GetFileSize(CandidatePath + 'ReShade64.dll')) or
       (TargetSize = GetFileSize(CandidatePath + 'ReShade32.dll')) or
       (TargetSize = GetFileSize(CandidatePath + FileName)) then
    begin
      Result := True;
      Exit;
    end;
  end;
end;

function IsProxyDllName(const FileName: string): Boolean;
var
  i: Integer;
begin
  Result := False;
  for i := 0 to High(ProxyDlls) do
    if SameText(FileName, ProxyDlls[i]) then
      Exit(True);
end;

// Returns True when goverlay.vars in TargetDir contains any OptiScaler-specific
// marker key. ReShade-only keys (e.g. reshadeproxy) are ignored.
function HasOptiScalerVarsMarker(const TargetDir: string): Boolean;
const
  Keys: array[0..4] of string = (
    'proxydll',
    'upscalertype',
    'dlssenablerversion',
    'optiscalerversion',
    'fsrversion'
  );
var
  VarsFile: string;
  i: Integer;
begin
  Result := False;
  VarsFile := IncludeTrailingPathDelimiter(TargetDir) + 'goverlay.vars';
  if not FileExists(VarsFile) then Exit;
  for i := 0 to High(Keys) do
  begin
    if ReadVarFromFile(VarsFile, Keys[i]) <> '' then
      Exit(True);
  end;
end;

// Removes all OptiScaler-specific keys from goverlay.vars while preserving
// unrelated keys such as reshadeproxy. Deletes goverlay.vars if empty.
procedure RemoveOptiScalerVars(const TargetDir: string);
const
  Keys: array[0..5] of string = (
    'proxydll',
    'upscalertype',
    'dlssenablerversion',
    'optiscalerversion',
    'fsrversion',
    'installed_dlls'
  );
var
  VarsFile: string;
  i: Integer;
begin
  VarsFile := IncludeTrailingPathDelimiter(TargetDir) + 'goverlay.vars';
  if not FileExists(VarsFile) then Exit;
  for i := 0 to High(Keys) do
    RemoveVarFromFile(VarsFile, Keys[i]);
end;

// Returns True only when actual OptiScaler/upscaler leftovers are present.
// A goverlay.vars file containing only reshadeproxy (ReShade metadata) must
// NOT trigger OptiScaler cleanup.
function HasOptiScalerLeftovers(const TargetDir, ADllName: string): Boolean;
var
  VarsFile, GamePath: string;
begin
  Result := False;
  GamePath := IncludeTrailingPathDelimiter(TargetDir);
  VarsFile := GamePath + 'goverlay.vars';

  if HasOptiScalerVarsMarker(TargetDir) then
  begin
    Result := True;
    Exit;
  end;

  if FileExists(GamePath + 'OptiScaler.dll') or
     FileExists(GamePath + 'OptiScaler.ini') or
     FileExists(GamePath + 'fakenvapi.dll') or
     FileExists(GamePath + 'dlssg_to_fsr3_amd_is_better.dll') or
     DirectoryExists(GamePath + 'D3D12_OptiScaler') or
     DirectoryExists(GamePath + 'HelixSR') or
     DirectoryExists(GamePath + 'helixsr-fg') or
     FileExists(GamePath + 'helixsr.ini') then
  begin
    Result := True;
    Exit;
  end;

  // No OptiScaler-specific marker was found. A goverlay.vars containing only
  // reshadeproxy is ReShade metadata and must never trigger OptiScaler
  // cleanup, even though IsGOverlayProxyFile recognizes ReShade proxies.
  if FileExists(VarsFile) and (ReadVarFromFile(VarsFile, 'reshadeproxy') <> '') then
    Exit(False);

  if IsGOverlayProxyFile(TargetDir, ADllName) then
    Result := True;
end;

procedure CopyDirectoryFiltered(const SrcDir, DestDir: string);
var
  SR: TSearchRec;
  SrcFile, DestFile: string;
begin
  if not DirectoryExists(DestDir) then
    ForceDirectories(DestDir);
    
  if FindFirst(IncludeTrailingPathDelimiter(SrcDir) + '*', faAnyFile, SR) = 0 then
  begin
    try
      repeat
        if (SR.Name <> '.') and (SR.Name <> '..') then
        begin
          if (UpperCase(SR.Name) = 'BGMOD.CONF') or (UpperCase(SR.Name) = 'OPTISCALER.INI') or (UpperCase(SR.Name) = 'FAKENVAPI.INI') then
            Continue;
            
          SrcFile := IncludeTrailingPathDelimiter(SrcDir) + SR.Name;
          DestFile := IncludeTrailingPathDelimiter(DestDir) + SR.Name;
          
          if (SR.Attr and faDirectory) <> 0 then
            CopyDirectoryFiltered(SrcFile, DestFile)
          else
          begin
            try
              if FileExists(DestFile) then
                DeleteFile(DestFile);
              CopyFile(SrcFile, DestFile);
              fpChmod(DestFile, &755);
            except
              on E: Exception do
                Log('Failed to copy file ' + SrcFile + ' -> ' + DestFile + ': ' + E.Message);
            end;
          end;
        end;
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;
end;

// Reads a key=value pair from a flat text vars file.
// Returns empty string if not found.
function ReadVarFromFile(const FilePath, Key: string): string;
var
  SL: TStringList;
  i, SepPos: Integer;
  Line, K, V: string;
begin
  Result := '';
  if not FileExists(FilePath) then Exit;
  SL := TStringList.Create;
  try
    SL.LoadFromFile(FilePath);
    for i := 0 to SL.Count - 1 do
    begin
      Line := Trim(SL[i]);
      SepPos := Pos('=', Line);
      if SepPos > 0 then
      begin
        K := Trim(Copy(Line, 1, SepPos - 1));
        V := Trim(Copy(Line, SepPos + 1, Length(Line)));
        if SameText(K, Key) then
        begin
          Result := V;
          Exit;
        end;
      end;
    end;
  finally
    SL.Free;
  end;
end;

// After CopyDirectoryFiltered syncs the cache to ConfigDir, this restores
// the correct FSR DLL in ConfigDir based on the saved fsrversion value.
// This ensures the subsequent copy to GameDir picks the right DLL.
procedure RestoreFsrDllInConfigDir(const AConfigDir, ASourceDir: string);
const
  FSR_DLL_VARIANTS: array[0..2] of string = (
    'amd_fidelityfx_upscaler_dx12.dll',
    'amdvkffx64.dll',
    'amdxcffx64.dll'
  );
var
  FsrVer, SrcDll, DestDll, FsrBase, FsrSrcDir, FileName: string;
  SR: TSearchRec;
  I: Integer;
  Copied: Boolean;
begin
  FsrVer := ReadVarFromFile(IncludeTrailingPathDelimiter(AConfigDir) + 'goverlay.vars', 'fsrversion');
  if FsrVer = '' then Exit;

  FsrBase := GetFsr4BasePath(BgmodPath);
  if not DirectoryExists(FsrBase) then
    FsrBase := IncludeTrailingPathDelimiter(ExtractFilePath(ExcludeTrailingPathDelimiter(ASourceDir))) + 'FSR4';

  // Purge previous FSR DLL variants so switching builds cannot leave orphans.
  for I := 0 to High(FSR_DLL_VARIANTS) do
  begin
    DestDll := IncludeTrailingPathDelimiter(AConfigDir) + FSR_DLL_VARIANTS[I];
    if FileExists(DestDll) then
      DeleteFile(DestDll);
  end;

  Copied := False;
  if (FsrVer <> 'Latest') and (FsrVer <> 'Latest (FP8)') then
  begin
    FsrSrcDir := IncludeTrailingPathDelimiter(FsrBase) + FsrVer;
    if SameText(FsrVer, '4.0.2c INT8') or SameText(FsrVer, '4.0.2c (INT8)') then
      FsrSrcDir := IncludeTrailingPathDelimiter(FsrBase) + '4.0.2c';

    if DirectoryExists(FsrSrcDir) then
    begin
      if FindFirst(IncludeTrailingPathDelimiter(FsrSrcDir) + '*.dll', faAnyFile, SR) = 0 then
      try
        repeat
          if (SR.Attr and faDirectory) = 0 then
          begin
            FileName := SR.Name;
            if CopyFile(IncludeTrailingPathDelimiter(FsrSrcDir) + FileName,
                        IncludeTrailingPathDelimiter(AConfigDir) + FileName) then
              Copied := True;
          end;
        until FindNext(SR) <> 0;
      finally
        FindClose(SR);
      end;
    end;
  end;

  if not Copied then
  begin
    // Fall back to Latest, then to the OptiScaler cache root.
    SrcDll := IncludeTrailingPathDelimiter(FsrBase) + 'Latest' + PathDelim + 'amd_fidelityfx_upscaler_dx12.dll';
    if not FileExists(SrcDll) then
      SrcDll := IncludeTrailingPathDelimiter(ASourceDir) + 'amd_fidelityfx_upscaler_dx12.dll';

    DestDll := IncludeTrailingPathDelimiter(AConfigDir) + 'amd_fidelityfx_upscaler_dx12.dll';
    if FileExists(SrcDll) then
    begin
      Log('Restoring Latest FSR4 DLL in config dir after sync.');
      CopyFile(SrcDll, DestDll);
    end
    else
      Log('Warning: FSR4 DLL not found at: ' + SrcDll);
  end
  else
  begin
    Log('Restoring FSR4 ' + FsrVer + ' DLLs in config dir after sync.');
  end;
end;

procedure PreserveFileTimestamp(const Src, Dest: string);
var
  sb: stat;
  ub: utimbuf;
begin
  if (FpStat(PChar(Src), sb) = 0) then
  begin
    ub.actime := sb.st_atime;
    ub.modtime := sb.st_mtime;
    FpUtime(PChar(Dest), @ub);
  end;
end;

procedure SafeCopyFile(const Src, Dest: string; APreserveTimestamp: Boolean = False);
begin
  if not FileExists(Src) then
  begin
    Log('Warning: Source file ' + Src + ' does not exist, skipping copy');
    Exit;
  end;
  try
    ForceDirectories(ExtractFilePath(Dest));
    if FileExists(Dest) then
      DeleteFile(Dest);
    if CopyFile(Src, Dest) then
    begin
      fpChmod(Dest, &755);
      if APreserveTimestamp then
        PreserveFileTimestamp(Src, Dest);
      Log('Successfully copied: ' + Src + ' -> ' + Dest);
    end
    else
      Log('Failed to copy: ' + Src + ' -> ' + Dest);
  except
    on E: Exception do
      Log('Exception copying ' + Src + ' -> ' + Dest + ': ' + E.Message);
  end;
end;

procedure SyncOptiScalerIni(const AConfigDir, AGameDir: string; APreserveIni: Boolean; AUnmanagedIni: Boolean = False; AUpscalerType: Integer = 0; const ACentralLogDir: string = '');
var
  ConfigIni, GameIni: string;
  AgeConfig, AgeGame: TDateTime;
  ConfigExists, GameExists: Boolean;
begin
  ConfigIni := IncludeTrailingPathDelimiter(AConfigDir) + 'OptiScaler.ini';
  GameIni := IncludeTrailingPathDelimiter(AGameDir) + 'OptiScaler.ini';

  ConfigExists := FileExists(ConfigIni);
  GameExists := FileExists(GameIni);

  if not ConfigExists and not GameExists then
    Exit;

  if AUnmanagedIni and GameExists then
  begin
    Log('Unmanaged INI mode enabled: preserving GameDir/OptiScaler.ini untouched.');
    EnsureOptiScalerLogging(GameIni, AUpscalerType, ACentralLogDir);
    Exit;
  end;

  if not ConfigExists and GameExists then
  begin
    Log('OptiScaler.ini found only in game directory. Syncing to config directory...');
    SafeCopyFile(GameIni, ConfigIni, True);
    EnsureOptiScalerLogging(GameIni, AUpscalerType, ACentralLogDir);
    Exit;
  end;

  if ConfigExists and not GameExists then
  begin
    Log('OptiScaler.ini not found in game directory. Initializing from config directory...');
    SafeCopyFile(ConfigIni, GameIni, True);
    EnsureOptiScalerLogging(GameIni, AUpscalerType, ACentralLogDir);
    Exit;
  end;

  if not APreserveIni then
  begin
    Log('PreserveIni is false. Overwriting OptiScaler.ini in game directory...');
    SafeCopyFile(ConfigIni, GameIni, True);
    EnsureOptiScalerLogging(GameIni, AUpscalerType, ACentralLogDir);
    Exit;
  end;

  if FileAge(ConfigIni, AgeConfig) and FileAge(GameIni, AgeGame) then
  begin
    if AgeGame > AgeConfig then
    begin
      Log('Game directory OptiScaler.ini is newer (modified in-game). Syncing back to config directory...');
      SafeCopyFile(GameIni, ConfigIni, True);
    end
    else if AgeConfig > AgeGame then
    begin
      Log('Config directory OptiScaler.ini is newer (modified in GOverlay). Syncing to game directory...');
      SafeCopyFile(ConfigIni, GameIni, True);
    end
    else
      Log('OptiScaler.ini is up to date.');
  end;
  EnsureOptiScalerLogging(GameIni, AUpscalerType, ACentralLogDir);
end;

procedure SyncFakeNvapiIni(const AConfigDir, AGameDir: string);
var
  ConfigIni, GameIni: string;
  AgeConfig, AgeGame: TDateTime;
  ConfigExists, GameExists: Boolean;
begin
  ConfigIni := IncludeTrailingPathDelimiter(AConfigDir) + 'fakenvapi.ini';
  GameIni := IncludeTrailingPathDelimiter(AGameDir) + 'fakenvapi.ini';

  ConfigExists := FileExists(ConfigIni);
  GameExists := FileExists(GameIni);

  if not ConfigExists and not GameExists then
    Exit;

  if not ConfigExists and GameExists then
  begin
    Log('fakenvapi.ini found only in game directory. Syncing to config directory...');
    SafeCopyFile(GameIni, ConfigIni, True);
    Exit;
  end;

  if ConfigExists and not GameExists then
  begin
    Log('fakenvapi.ini not found in game directory. Initializing from config directory...');
    SafeCopyFile(ConfigIni, GameIni, True);
    Exit;
  end;

  if FileAge(ConfigIni, AgeConfig) and FileAge(GameIni, AgeGame) then
  begin
    if AgeGame > AgeConfig then
    begin
      Log('Game directory fakenvapi.ini is newer. Syncing back to config directory...');
      SafeCopyFile(GameIni, ConfigIni, True);
    end
    else if AgeConfig > AgeGame then
    begin
      Log('Config directory fakenvapi.ini is newer. Syncing to game directory...');
      SafeCopyFile(ConfigIni, GameIni, True);
    end
    else
      Log('fakenvapi.ini is up to date.');
  end;
end;

procedure SyncHelixSrIni(const AConfigDir, AGameDir, ASourceDir: string; ANativeDlss, APreserveIni, AUnmanagedIni: Boolean);
var
  GameIni, ConfigIni, TemplateIni: string;
  AgeConfig, AgeGame: TDateTime;
begin
  if ANativeDlss then
    GameIni := IncludeTrailingPathDelimiter(AGameDir) + 'helixsr.ini'
  else
    GameIni := IncludeTrailingPathDelimiter(AGameDir) + 'HelixSR' + PathDelim + 'helixsr.ini';

  ConfigIni := '';
  if (not ANativeDlss) and FileExists(IncludeTrailingPathDelimiter(AConfigDir) + 'HelixSR' + PathDelim + 'helixsr.ini') then
    ConfigIni := IncludeTrailingPathDelimiter(AConfigDir) + 'HelixSR' + PathDelim + 'helixsr.ini'
  else if FileExists(IncludeTrailingPathDelimiter(AConfigDir) + 'helixsr.ini') then
    ConfigIni := IncludeTrailingPathDelimiter(AConfigDir) + 'helixsr.ini';

  TemplateIni := '';
  if FileExists(IncludeTrailingPathDelimiter(ASourceDir) + 'HelixSR-fsrfg' + PathDelim + 'helixsr.ini') then
    TemplateIni := IncludeTrailingPathDelimiter(ASourceDir) + 'HelixSR-fsrfg' + PathDelim + 'helixsr.ini'
  else if FileExists(IncludeTrailingPathDelimiter(ASourceDir) + 'helixsr.ini') then
    TemplateIni := IncludeTrailingPathDelimiter(ASourceDir) + 'helixsr.ini';

  if not FileExists(GameIni) then
  begin
    if ConfigIni <> '' then
    begin
      ForceDirectories(ExtractFilePath(GameIni));
      SafeCopyFile(ConfigIni, GameIni, True);
      Log('helixsr.ini not found in game directory. Initializing from config directory...');
    end
    else if TemplateIni <> '' then
    begin
      ForceDirectories(ExtractFilePath(GameIni));
      SafeCopyFile(TemplateIni, GameIni, False);
      Log('helixsr.ini not found in game directory. Initializing from template...');
    end;
    Exit;
  end;

  if AUnmanagedIni then
  begin
    Log('Unmanaged INI mode enabled: preserving ' + GameIni + ' untouched.');
    Exit;
  end;

  if ConfigIni = '' then
    Exit;

  if not APreserveIni then
  begin
    Log('PreserveIni is false. Overwriting helixsr.ini in game directory...');
    SafeCopyFile(ConfigIni, GameIni, True);
    Exit;
  end;

  if FileAge(ConfigIni, AgeConfig) and FileAge(GameIni, AgeGame) then
  begin
    if AgeConfig > AgeGame then
    begin
      Log('Config directory helixsr.ini is newer (modified in GOverlay). Syncing to game directory...');
      SafeCopyFile(ConfigIni, GameIni, True);
    end
    else
      Log('helixsr.ini in game directory is up to date or newer. Preserving...');
  end;
end;

procedure SafeDeleteFile(const Path: string);
begin
  if not FileExists(Path) then Exit;
  try
    if DeleteFile(Path) then
      Log('Cleaned up file: ' + Path)
    else
      Log('Failed to delete file: ' + Path);
  except
    on E: Exception do
      Log('Exception deleting ' + Path + ': ' + E.Message);
  end;
end;

procedure SafeDeleteDirectory(const Path: string);
var
  SR: TSearchRec;
  FileP: string;
begin
  if not DirectoryExists(Path) then Exit;
  
  if FindFirst(IncludeTrailingPathDelimiter(Path) + '*', faAnyFile, SR) = 0 then
  begin
    try
      repeat
        if (SR.Name <> '.') and (SR.Name <> '..') then
        begin
          FileP := IncludeTrailingPathDelimiter(Path) + SR.Name;
          if (SR.Attr and faDirectory) <> 0 then
            SafeDeleteDirectory(FileP)
          else
            SafeDeleteFile(FileP);
        end;
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;
  
  try
    if RemoveDir(Path) then
      Log('Removed directory: ' + Path)
    else
      Log('Failed to remove directory: ' + Path);
  except
    on E: Exception do
      Log('Exception removing directory ' + Path + ': ' + E.Message);
  end;
end;

procedure CleanDirectory(const SrcDir, DestDir: string);
var
  SR: TSearchRec;
  SrcFile, DestFile: string;
begin
  if not DirectoryExists(SrcDir) or not DirectoryExists(DestDir) then Exit;
  
  if FindFirst(IncludeTrailingPathDelimiter(SrcDir) + '*', faAnyFile, SR) = 0 then
  begin
    try
      repeat
        if (SR.Name <> '.') and (SR.Name <> '..') then
        begin
          SrcFile := IncludeTrailingPathDelimiter(SrcDir) + SR.Name;
          DestFile := IncludeTrailingPathDelimiter(DestDir) + SR.Name;
          
          if (SR.Attr and faDirectory) <> 0 then
          begin
            CleanDirectory(SrcFile, DestFile);
            RemoveDir(DestFile);
          end
          else
          begin
            if FileExists(DestFile) then
              SafeDeleteFile(DestFile);
          end;
        end;
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;
end;

// Restore an original DLL from the per-game backup folder, or fall through to
// the marker-based delete if no backup exists. The in-GameDir `<file>.b`
// mechanism is gone — backups now live in BackupsDir (outside GameDir) so
// they cannot be corrupted by reinstalls or Steam "Verify integrity".
procedure SafeCleanOrRestore(const TargetDir, BackupsDir, FileName: string; IsOriginalGameFile: Boolean);
var
  FullFile, FullBackup: string;
begin
  FullFile := IncludeTrailingPathDelimiter(TargetDir) + FileName;
  FullBackup := IncludeTrailingPathDelimiter(BackupsDir) + FileName;

  if FileExists(FullBackup) then
  begin
    try
      if FileExists(FullFile) then
        DeleteFile(FullFile);
      if CopyFile(FullBackup, FullFile) then
      begin
        Log('Restored original ' + FileName + ' from ' + BackupsDir);
        DeleteFile(FullBackup);
      end
      else
        Log('Failed to restore ' + FileName + ' from backup');
    except
      on E: Exception do
        Log('Exception restoring ' + FileName + ': ' + E.Message);
    end;
  end
  else if (LegacyBackupsDir <> '') and FileExists(IncludeTrailingPathDelimiter(LegacyBackupsDir) + FileName) then
  begin
    FullBackup := IncludeTrailingPathDelimiter(LegacyBackupsDir) + FileName;
    try
      if FileExists(FullFile) then
        DeleteFile(FullFile);
      if CopyFile(FullBackup, FullFile) then
      begin
        Log('Restored original ' + FileName + ' from legacy backup ' + LegacyBackupsDir);
        DeleteFile(FullBackup);
      end
      else
        Log('Failed to restore ' + FileName + ' from legacy backup');
    except
      on E: Exception do
        Log('Exception restoring ' + FileName + ' from legacy backup: ' + E.Message);
    end;
  end
  else if not IsOriginalGameFile then
  begin
    if IsProxyDllName(FileName) then
    begin
      if IsGOverlayProxyFile(TargetDir, FileName) then
        SafeDeleteFile(FullFile)
      else
        Log('Skipping deletion of third-party proxy DLL: ' + FullFile);
    end
    else if LowerCase(ExtractFileExt(FileName)) = '.dll' then
    begin
      if IsGOverlayInstalledDll(TargetDir, FileName) then
        SafeDeleteFile(FullFile)
      else
        Log('Skipping deletion of non-GOverlay DLL: ' + FullFile);
    end
    else
      SafeDeleteFile(FullFile);
  end;
end;

// Remove the ReShade DLL recorded in goverlay.vars, restoring the game's own
// file if one was backed up.
procedure RemoveRecordedReShadeProxy(const GameDir, BackupsDir, Recorded: string);
begin
  // The DLL chained through OptiScaler is not a proxy name; it is always ours
  if IsReShadeRuntimeName(Recorded) then
    SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + Recorded)
  else
    SafeCleanOrRestore(GameDir, BackupsDir, Recorded, False);
end;

function IsReShadeBinary(const APath: string): Boolean;
var
  Stream: TFileStream;
  Content: AnsiString;
begin
  Result := False;
  try
    Stream := TFileStream.Create(APath, fmOpenRead or fmShareDenyNone);
    try
      if (Stream.Size <= 0) or (Stream.Size > 64 * 1024 * 1024) then Exit;
      SetLength(Content, Stream.Size);
      if Content <> '' then
        Stream.ReadBuffer(Content[1], Length(Content));
      // An export every ReShade build has, whatever its version
      Result := Pos('ReShadeRegisterAddon', Content) > 0;
    finally
      Stream.Free;
    end;
  except
    on E: Exception do
      Log('Could not read ' + APath + ': ' + E.Message);
  end;
end;

// Back up whatever sits under a name ReShade has not been using. SafeBackupFile
// stops once goverlay.vars exists, which would lose a file the first time the
// proxy name changes.
// UpscalerProxy is the name an upscaler was installed under when this launch
// began; the cleanup steps may have dropped that record since.
procedure BackupBeforeNewReShadeName(const GameDir, BackupsDir, DllFile, UpscalerProxy: string);
var
  FullSrc, FullDest: string;
begin
  if (Trim(GameDir) = '') or (Trim(BackupsDir) = '') then Exit;
  FullSrc := IncludeTrailingPathDelimiter(GameDir) + DllFile;
  FullDest := IncludeTrailingPathDelimiter(BackupsDir) + DllFile;
  if not FileExists(FullSrc) or FileExists(FullDest) then Exit;
  // Never keep our own files: restoring one would bring the tool back
  if SameText(UpscalerProxy, DllFile) or IsReShadeBinary(FullSrc) then Exit;
  ForceDirectories(BackupsDir);
  if CopyFile(FullSrc, FullDest) then
    Log('Backed up ' + DllFile + ' before installing ReShade over it')
  else
    Log('Failed to backup ' + DllFile);
end;

// Back up the genuine original DLL from GameDir into the per-game backup
// folder, never inside GameDir. The backup is only written on the first
// install for this game (when goverlay.vars is NOT yet present in GameDir),
// and only if the destination slot is empty. This double guard prevents the
// reinstall-corruption bug where a previously-installed GOverlay proxy
// (sitting in GameDir/<name> on the second install) would be backed up as
// "original" — because on reinstall, goverlay.vars already exists, so this
// function becomes a no-op and the original captured on the first install
// (or nothing, when the game shipped no such DLL) stays intact in
// BackupsDir. Uses CopyFile (not Rename) so the GameDir file is left in
// place for the subsequent overwrite by the proxy install step.
procedure SafeBackupFile(const GameDir, BackupsDir, DllFile: string);
var
  FullSrc, FullDest: string;
begin
  if (Trim(GameDir) = '') or (Trim(BackupsDir) = '') then Exit;
  FullSrc := IncludeTrailingPathDelimiter(GameDir) + DllFile;
  FullDest := IncludeTrailingPathDelimiter(BackupsDir) + DllFile;

  if not FileExists(FullSrc) then Exit;
  if FileExists(FullDest) then
  begin
    Log('Skipping backup of ' + DllFile + ' (backup slot already filled)');
    Exit;
  end;

  if IsProxyDllName(DllFile) and IsReShadeBinary(FullSrc) then
  begin
    Log('Skipping backup of ReShade binary: ' + DllFile);
    Exit;
  end;

  if HasOptiScalerVarsMarker(GameDir) then
  begin
    // If OptiScaler markers exist in goverlay.vars, this game folder previously had an OptiScaler installation.
    // For proxy DLLs (like dxgi.dll, version.dll) or mod files matching SourceDir,
    // do NOT back up as original.
    // However, if FullSrc is a native game file that was never backed up (e.g. newly supported
    // Streamline DLL or file restored via Steam validation) and differs from SourceDir, back it up!
    if FileExists(SourceDir + DllFile) and (GetFileSize(FullSrc) <> GetFileSize(SourceDir + DllFile)) then
    begin
      Log('Detected native game file for newly tracked ' + DllFile + ' despite goverlay.vars, backing up...');
    end
    else
    begin
      Log('Skipping backup of ' + DllFile + ' (game already has GOverlay install)');
      Exit;
    end;
  end;

  try
    if not DirectoryExists(BackupsDir) then
      ForceDirectories(BackupsDir);
    if CopyFile(FullSrc, FullDest) then
      Log('Backed up original ' + DllFile + ' -> ' + BackupsDir + DllFile)
    else
      Log('Failed to backup ' + DllFile);
  except
    on E: Exception do
      Log('Exception backing up ' + DllFile + ': ' + E.Message);
  end;
end;

function GetInstalledUpscalerType(const TargetDir: string): Integer;
var
  VarsPath, Val: string;
begin
  Result := -1;
  VarsPath := IncludeTrailingPathDelimiter(TargetDir) + 'goverlay.vars';
  if FileExists(VarsPath) then
  begin
    Val := ReadVarFromFile(VarsPath, 'upscalertype');
    if Val = '1' then Exit(1);
    if Val = '3' then Exit(3);
    if Val = '4' then Exit(4);
    if Val = '0' then Exit(0);

    Val := ReadVarFromFile(VarsPath, 'dlssenablerversion');
    if Val <> '' then Exit(1);

    Val := ReadVarFromFile(VarsPath, 'optiscalerversion');
    if Val <> '' then Exit(0);
  end;

  if FileExists(IncludeTrailingPathDelimiter(TargetDir) + 'dlssnr-amd-install.txt') or
     DirectoryExists(IncludeTrailingPathDelimiter(TargetDir) + 'dlssnr-amd') then
    Exit(4);

  if DirectoryExists(IncludeTrailingPathDelimiter(TargetDir) + 'OptiScaler') then
    Exit(1);
  if DirectoryExists(IncludeTrailingPathDelimiter(TargetDir) + 'D3D12_OptiScaler') or
     FileExists(IncludeTrailingPathDelimiter(TargetDir) + 'OptiScaler.dll') then
    Exit(0);
end;

procedure WriteVarToFile(const FilePath, Key, Value: string);
var
  SL: TStringList;
  idx, SepPos: Integer;
  Line, K: string;
  Found: Boolean;
begin
  SL := TStringList.Create;
  try
    if FileExists(FilePath) then
      SL.LoadFromFile(FilePath);
    Found := False;
    for idx := 0 to SL.Count - 1 do
    begin
      Line := Trim(SL[idx]);
      SepPos := Pos('=', Line);
      if SepPos > 0 then
      begin
        K := Trim(Copy(Line, 1, SepPos - 1));
        if SameText(K, Key) then
        begin
          SL[idx] := Key + '=' + Value;
          Found := True;
          Break;
        end;
      end;
    end;
    if not Found then
      SL.Add(Key + '=' + Value);
    SL.SaveToFile(FilePath);
  finally
    SL.Free;
  end;
end;

procedure RemoveVarFromFile(const FilePath, Key: string);
var
  SL: TStringList;
  idx, SepPos: Integer;
  Line, K: string;
begin
  if not FileExists(FilePath) then Exit;
  SL := TStringList.Create;
  try
    SL.LoadFromFile(FilePath);
    for idx := SL.Count - 1 downto 0 do
    begin
      Line := Trim(SL[idx]);
      SepPos := Pos('=', Line);
      if SepPos > 0 then
      begin
        K := Trim(Copy(Line, 1, SepPos - 1));
        if SameText(K, Key) then
          SL.Delete(idx);
      end;
    end;
    if SL.Count = 0 then
      SafeDeleteFile(FilePath)
    else
      SL.SaveToFile(FilePath);
  finally
    SL.Free;
  end;
end;

// ---------------------------------------------------------------------------
// DLSS-NR ReShade route for 32-bit DirectX 8/9 games
//
// DLSSNR-AMD's OptiScaler route exists only in its 64-bit package. For 32-bit
// games its i686 package has the reshade-feeder-dx9 route: ReShade loaded as a
// Vulkan layer under DXVK by a Vulkan loader in the game folder, with the NR
// add-on. GOverlay copies the same files the package's install.sh copies for
// that route and lists them in dlssnr-amd-install.txt, in the installer's own
// format (one path per line, relative to the game folder, folders end in '/').
// ---------------------------------------------------------------------------
const
  DLSSNR_MANIFEST = 'dlssnr-amd-install.txt';
  DLSSNR_ROUTE_DX9 = 'reshade-dx9';
  // The networks' weights in GOverlay's dlss-nr-models: the two models it
  // extracts, and the ones it makes from them with the package's difference
  // files and tools, as install.sh does
  DLSSNR_NETWORK_FILES: array[0..7] of string = ('CC_SILVER_AARDWOLD.bin', 'CC_SMALL_FP8.bin',
    'CC_SMALL_FP8_EXPERIMENTAL.bin', 'CC_SMALL_FP8_OPTIMIZED.bin',
    'CC_SMALL_FP8_OPTIMIZED_INT4.bin', 'CC_SMALL_FP8_OPTIMIZED_INT4_SINK.bin',
    'CC_SILVER_AARDWOLD_OPTIMIZED.bin', 'CC_SILVER_AARDWOLD_OPTIMIZED_INT4.bin');
  DLSSNR_INT4_WEIGHTS = 'CC_SILVER_AARDWOLD_OPTIMIZED_INT4.bin';
  DLSSNR_SMALL_INT4_WEIGHTS = 'CC_SMALL_FP8_OPTIMIZED_INT4.bin';
  // Optimized networks' int4 layers (both 0.0.9 legacy and 0.1.0-hotfix names)
  DLSSNR_INT4_LEVELS: array[0..6] of string = (
    'int4', 'int4-performance', 'int4-ultra',
    'CC_SILVER_AARDWOLD_OPTIMIZED-balanced', 'CC_SILVER_AARDWOLD_OPTIMIZED-performance',
    'CC_SILVER_AARDWOLD_OPTIMIZED-ultra', 'CC_SMALL_FP8_OPTIMIZED-ultra');
  DLSSNR_INT4_LAYER = 'VK_LAYER_DLSSNR_int4';

// One of the runtime's int4 level folders without its restore tables
// (*.fix.bin, *.mu.bin): only making the int4 weights needs those, and
// install.sh leaves them in the package too. Copied quietly: ~170 files each.
procedure CopyDlssNrInt4Level(const ASrcDir, ADestDir: string);
var
  SR: TSearchRec;
  Src, Dest, Low: string;

  function EndsWith(const AText, ASuffix: string): Boolean;
  begin
    Result := (Length(AText) >= Length(ASuffix)) and
              (Copy(AText, Length(AText) - Length(ASuffix) + 1, Length(ASuffix)) = ASuffix);
  end;

begin
  ForceDirectories(ADestDir);
  if FindFirst(IncludeTrailingPathDelimiter(ASrcDir) + '*', faAnyFile, SR) <> 0 then Exit;
  try
    repeat
      if (SR.Name = '.') or (SR.Name = '..') then Continue;
      Src := IncludeTrailingPathDelimiter(ASrcDir) + SR.Name;
      Dest := IncludeTrailingPathDelimiter(ADestDir) + SR.Name;
      if (SR.Attr and faDirectory) <> 0 then
        CopyDlssNrInt4Level(Src, Dest)
      else
      begin
        Low := LowerCase(SR.Name);
        if EndsWith(Low, '.fix.bin') or EndsWith(Low, '.mu.bin') then Continue;
        if FileExists(Dest) then
          DeleteFile(Dest);
        if CopyFile(Src, Dest) then
          fpChmod(Dest, &755)
        else
          Log('Failed to copy: ' + Src + ' -> ' + Dest);
      end;
    until FindNext(SR) <> 0;
  finally
    FindClose(SR);
  end;
end;

// Puts the networks' weights GOverlay has in AModelsDir into the game's
// dlssnr-amd/ when they are missing or differ, for both DLSS-NR routes. With
// the int4 weights it also puts the runtime's int4 level folders there
// (ARefreshInt4: again even when present, after the runtime was installed).
procedure SyncDlssNrNetworks(const AGameDir, AModelsDir, ARuntimeDir: string; ARefreshInt4: Boolean);
var
  NrPath, ModelsPath, Src, Int4Src: string;
  n, lv: Integer;
begin
  NrPath := IncludeTrailingPathDelimiter(AGameDir) + 'dlssnr-amd' + PathDelim;
  ModelsPath := IncludeTrailingPathDelimiter(AModelsDir);
  ForceDirectories(NrPath);
  for n := 0 to High(DLSSNR_NETWORK_FILES) do
  begin
    Src := ModelsPath + DLSSNR_NETWORK_FILES[n];
    if FileExists(Src) and (GetFileSize(Src) <> GetFileSize(NrPath + DLSSNR_NETWORK_FILES[n])) then
      SafeCopyFile(Src, NrPath + DLSSNR_NETWORK_FILES[n]);
  end;

  if (ARuntimeDir = '') or
     (not FileExists(NrPath + DLSSNR_INT4_WEIGHTS) and not FileExists(NrPath + DLSSNR_SMALL_INT4_WEIGHTS)) then Exit;
  Int4Src := IncludeTrailingPathDelimiter(ARuntimeDir) + 'int4' + PathDelim + 'dlssnr-amd' + PathDelim;
  for lv := 0 to High(DLSSNR_INT4_LEVELS) do
    if DirectoryExists(Int4Src + DLSSNR_INT4_LEVELS[lv]) and
       (ARefreshInt4 or not DirectoryExists(NrPath + DLSSNR_INT4_LEVELS[lv])) then
    begin
      Log('Installing DLSS-NR int4 layers (' + DLSSNR_INT4_LEVELS[lv] + ') from ' + Int4Src);
      CopyDlssNrInt4Level(Int4Src + DLSSNR_INT4_LEVELS[lv], NrPath + DLSSNR_INT4_LEVELS[lv]);
    end;
end;

// The 64-bit runtime with the int4 level folders: the OptiScaler route's
// source folder, or the profile's DLSS-NR channel folder when the source is a
// profile copy without them (the global profile)
function DlssNrInt4Runtime(const ASourceDir, AConfigDir: string): string;
begin
  Result := ASourceDir;
  if not DirectoryExists(IncludeTrailingPathDelimiter(ASourceDir) + 'int4' + PathDelim + 'dlssnr-amd') then
    Result := GetGlobalBGModPath(AConfigDir);
end;

function IsSafeDlssNrManifestEntry(const AEntry: string): Boolean;
begin
  Result := (AEntry <> '') and (AEntry[1] <> '/') and
            (Copy(AEntry, 1, 2) <> '..') and (Pos('/..', AEntry) = 0);
end;

// Deletes every file and folder listed in the game's dlssnr-amd-install.txt,
// then the list itself.
procedure RemoveDlssNrManifestInstall(const AGameDir: string);
var
  Manifest: TStringList;
  ManifestPath, Entry, Target: string;
  LinkInfo: Stat;
  i: Integer;
begin
  ManifestPath := IncludeTrailingPathDelimiter(AGameDir) + DLSSNR_MANIFEST;
  if not FileExists(ManifestPath) then Exit;
  Manifest := TStringList.Create;
  try
    try
      Manifest.LoadFromFile(ManifestPath);
    except
      on E: Exception do
      begin
        Log('Warning: could not read ' + ManifestPath + ': ' + E.Message);
        Exit;
      end;
    end;
    for i := 0 to Manifest.Count - 1 do
    begin
      Entry := Trim(Manifest[i]);
      if Entry = '' then Continue;
      if not IsSafeDlssNrManifestEntry(Entry) then
      begin
        Log('Skipping suspicious DLSS-NR manifest entry: ' + Entry);
        Continue;
      end;
      Target := IncludeTrailingPathDelimiter(AGameDir) + ExcludeTrailingPathDelimiter(Entry);
      // A link (a shared shader folder, say) is removed, never what it points to
      if (fpLStat(PChar(Target), LinkInfo) = 0) and fpS_ISLNK(LinkInfo.st_mode) then
      begin
        if fpUnlink(PChar(Target)) = 0 then
          Log('Removed link: ' + Target)
        else
          Log('Failed to remove link: ' + Target);
      end
      else if DirectoryExists(Target) then
        SafeDeleteDirectory(Target)
      else
        SafeDeleteFile(Target);
    end;
  finally
    Manifest.Free;
  end;
  SafeDeleteFile(ManifestPath);
end;

// True when GOverlay (not the user, by hand) installed the ReShade route here.
function IsGOverlayDlssNrDx9Install(const AGameDir: string): Boolean;
begin
  Result := SameText(ReadVarFromFile(IncludeTrailingPathDelimiter(AGameDir) + 'goverlay.vars', 'dlssnrroute'),
                     DLSSNR_ROUTE_DX9);
end;

procedure RemoveGOverlayDlssNrDx9Install(const AGameDir: string);
var
  VarsPath: string;
begin
  if not IsGOverlayDlssNrDx9Install(AGameDir) then Exit;
  Log('Removing the DLSS-NR ReShade route (32-bit DirectX 8/9) from the game directory...');
  // dlssnr-amd.log is in the manifest: keep the last one in GOverlay's logs
  if CentralLogDir <> '' then
    SyncGameDirLogsToCentral(AGameDir, CentralLogDir);
  RemoveDlssNrManifestInstall(AGameDir);
  VarsPath := IncludeTrailingPathDelimiter(AGameDir) + 'goverlay.vars';
  // Only this route's keys: a ReShade proxy GOverlay recorded keeps its own
  RemoveVarFromFile(VarsPath, 'upscalertype');
  RemoveVarFromFile(VarsPath, 'dlssnrroute');
  RemoveVarFromFile(VarsPath, 'dlssnrruntime');
  RemoveVarFromFile(VarsPath, 'dlssnrapi');
end;

// The ReShade route is for 32-bit games that draw with Direct3D 8 or 9.
function IsDlssNrDx9RouteTarget(const AExePath: string; out AApi: TDetectedGraphicsApi): Boolean;
begin
  AApi := gapiUnknown;
  Result := False;
  if GetPEMachine(AExePath) <> PE_MACHINE_I386 then Exit;
  AApi := DetectLegacyDirect3DApi(AExePath);
  Result := AApi in [gapiDX8, gapiDX9];
end;

// The i686 runtime sits next to the 64-bit channel folder: dlss-nr-rdna3 ->
// dlss-nr-rdna3-i686. Falls back to the other architecture's as the 64-bit
// channel does. Returns '' when none is installed.
function ResolveDlssNr32RuntimeDir(const AChannelDir: string): string;
var
  Candidate, Other: string;
begin
  Result := '';
  Candidate := ExcludeTrailingPathDelimiter(AChannelDir) + '-i686';
  if FileExists(IncludeTrailingPathDelimiter(Candidate) + 'reshade' + PathDelim + 'dlssnr_amd.addon32') then
    Exit(IncludeTrailingPathDelimiter(Candidate));

  Other := '';
  if Pos('dlss-nr-rdna4', Candidate) > 0 then
    Other := StringReplace(Candidate, 'dlss-nr-rdna4', 'dlss-nr-rdna3', [])
  else if Pos('dlss-nr-rdna3', Candidate) > 0 then
    Other := StringReplace(Candidate, 'dlss-nr-rdna3', 'dlss-nr-rdna4', []);
  if (Other <> '') and
     FileExists(IncludeTrailingPathDelimiter(Other) + 'reshade' + PathDelim + 'dlssnr_amd.addon32') then
  begin
    Log('Warning: 32-bit DLSS-NR runtime ' + Candidate + ' not found; falling back to ' + Other);
    Result := IncludeTrailingPathDelimiter(Other);
  end;
end;

// DXVK's 32-bit d3d8.dll for Direct3D 8 games. Wine's own d3d8 draws with
// wined3d (OpenGL), so without DXVK's a D3D8 game never reaches Vulkan, where
// the ReShade layer is. Looked for, in order:
//   1. the Proton build that launches the game (its path is in our arguments)
//   2. the Proton build named by PROTONPATH (umu-launcher: Heroic, Lutris,
//      Faugus) or STEAM_COMPAT_TOOL_PATHS (Steam)
//   3. the newest one installed: Steam's compatibility tools and Proton
//      builds (native, Flatpak, system-wide), Lutris' and Heroic's Proton and
//      DXVK builds
// Recent Proton builds (Proton 9 and later, GE-Proton, Proton-CachyOS) ship it;
// standalone DXVK has it since 2.4.
var
  DxvkD3D8Searched: Boolean = False;
  DxvkD3D8Path: string = '';

function IsDxvkD3D8Candidate(const APath: string): Boolean;
begin
  Result := FileExists(APath) and (GetPEMachine(APath) = PE_MACHINE_I386);
end;

// d3d8.dll in a Proton build folder, whatever its version's layout
function ProtonBuildD3D8(const AProtonDir: string): string;
const
  RelPaths: array[0..2] of string = (
    'files/lib/wine/dxvk/i386-windows/d3d8.dll',  // Proton 9 and later, GE-Proton, Proton-CachyOS
    'files/lib/wine/dxvk/d3d8.dll',
    'dist/lib/wine/dxvk/d3d8.dll');
var
  c: Integer;
  Dir: string;
begin
  Result := '';
  if AProtonDir = '' then Exit;
  Dir := IncludeTrailingPathDelimiter(AProtonDir);
  for c := 0 to High(RelPaths) do
    if IsDxvkD3D8Candidate(Dir + RelPaths[c]) then
      Exit(Dir + RelPaths[c]);
end;

// Steam library folders (steamapps/) listed in a libraryfolders.vdf
procedure AddSteamLibraries(const AVdfPath: string; ALibraries: TStrings);
var
  Vdf: TStringList;
  i, p1, p2, p3, p4: Integer;
  Line: string;
begin
  if not FileExists(AVdfPath) then Exit;
  Vdf := TStringList.Create;
  try
    try
      Vdf.LoadFromFile(AVdfPath);
    except
      Exit;
    end;
    for i := 0 to Vdf.Count - 1 do
    begin
      Line := Trim(Vdf[i]);
      if LowerCase(Copy(Line, 1, 6)) <> '"path"' then Continue;
      p1 := Pos('"', Line);
      p2 := Pos('"', Line, p1 + 1);
      p3 := Pos('"', Line, p2 + 1);
      p4 := Pos('"', Line, p3 + 1);
      if (p3 > 0) and (p4 > p3) then
        ALibraries.Add(IncludeTrailingPathDelimiter(Copy(Line, p3 + 1, p4 - p3 - 1)) + 'steamapps');
    end;
  finally
    Vdf.Free;
  end;
end;

// The newest d3d8.dll (by modification time) in the subfolders of AParent:
// Proton build folders, or DXVK release folders (x32/d3d8.dll). In Steam
// libraries' common/ only folders named like Proton are looked at.
procedure ConsiderInstalledD3D8(const AParent: string; ADxvkRelease, AProtonNamesOnly: Boolean;
  var ABest: string; var ABestAge: LongInt);
var
  SR: TSearchRec;
  Candidate: string;
  Age: LongInt;
begin
  if not DirectoryExists(AParent) then Exit;
  if FindFirst(IncludeTrailingPathDelimiter(AParent) + '*', faDirectory, SR) <> 0 then Exit;
  try
    repeat
      if (SR.Name = '.') or (SR.Name = '..') or ((SR.Attr and faDirectory) = 0) then Continue;
      if AProtonNamesOnly and (Pos('proton', LowerCase(SR.Name)) = 0) then Continue;
      if ADxvkRelease then
      begin
        Candidate := IncludeTrailingPathDelimiter(AParent) + SR.Name + '/x32/d3d8.dll';
        if not IsDxvkD3D8Candidate(Candidate) then Candidate := '';
      end
      else
        Candidate := ProtonBuildD3D8(IncludeTrailingPathDelimiter(AParent) + SR.Name);
      if Candidate = '' then Continue;
      Age := FileAge(Candidate);
      if (ABest = '') or (Age > ABestAge) then
      begin
        ABest := Candidate;
        ABestAge := Age;
      end;
    until FindNext(SR) <> 0;
  finally
    FindClose(SR);
  end;
end;

function FindDxvkD3D8: string;
var
  i: Integer;
  Arg, Home, DataHome, Source: string;
  Paths, Libraries: TStringList;
  BestAge: LongInt;
begin
  if DxvkD3D8Searched then Exit(DxvkD3D8Path);
  DxvkD3D8Searched := True;
  Result := '';
  Source := '';

  // 1. The Proton build that launches the game
  for i := 1 to ParamCount do
  begin
    Arg := ParamStr(i);
    if (ExtractFileName(Arg) = 'proton') and FileExists(Arg) then
    begin
      Result := ProtonBuildD3D8(ExtractFileDir(Arg));
      if Result <> '' then
      begin
        Source := 'the Proton build that launches the game';
        Break;
      end;
    end;
  end;

  // 2. The Proton build the launcher names in the environment
  if Result = '' then
  begin
    Result := ProtonBuildD3D8(GetEnvironmentVariable('PROTONPATH'));
    if Result <> '' then
      Source := 'PROTONPATH';
  end;
  if Result = '' then
  begin
    Paths := TStringList.Create;
    try
      Paths.Delimiter := ':';
      Paths.StrictDelimiter := True;
      Paths.DelimitedText := GetEnvironmentVariable('STEAM_COMPAT_TOOL_PATHS');
      for i := 0 to Paths.Count - 1 do
      begin
        Result := ProtonBuildD3D8(Paths[i]);
        if Result <> '' then
        begin
          Source := 'STEAM_COMPAT_TOOL_PATHS';
          Break;
        end;
      end;
    finally
      Paths.Free;
    end;
  end;

  // 3. The newest one installed
  if Result = '' then
  begin
    Home := IncludeTrailingPathDelimiter(GetUserDir);
    DataHome := GetEnvironmentVariable('XDG_DATA_HOME');
    if DataHome = '' then
      DataHome := Home + '.local/share';
    DataHome := IncludeTrailingPathDelimiter(DataHome);
    BestAge := -1;
    Libraries := TStringList.Create;
    try
      Libraries.Sorted := True;
      Libraries.Duplicates := dupIgnore;
      // Proton builds: Steam (native, Flatpak, system-wide), Lutris, Heroic
      ConsiderInstalledD3D8(DataHome + 'Steam/compatibilitytools.d', False, False, Result, BestAge);
      ConsiderInstalledD3D8(Home + '.steam/root/compatibilitytools.d', False, False, Result, BestAge);
      ConsiderInstalledD3D8(Home + '.steam/steam/compatibilitytools.d', False, False, Result, BestAge);
      ConsiderInstalledD3D8(Home + '.var/app/com.valvesoftware.Steam/data/Steam/compatibilitytools.d', False, False, Result, BestAge);
      ConsiderInstalledD3D8(Home + '.var/app/com.valvesoftware.Steam/.local/share/Steam/compatibilitytools.d', False, False, Result, BestAge);
      ConsiderInstalledD3D8('/usr/share/steam/compatibilitytools.d', False, False, Result, BestAge);
      ConsiderInstalledD3D8(DataHome + 'lutris/runners/wine', False, False, Result, BestAge);
      ConsiderInstalledD3D8(Home + '.var/app/net.lutris.Lutris/data/lutris/runners/wine', False, False, Result, BestAge);
      ConsiderInstalledD3D8(Home + '.config/heroic/tools/proton', False, False, Result, BestAge);
      ConsiderInstalledD3D8(Home + '.var/app/com.heroicgameslauncher.hgl/config/heroic/tools/proton', False, False, Result, BestAge);
      // Valve's Proton builds in every Steam library
      Libraries.Add(DataHome + 'Steam/steamapps');
      Libraries.Add(Home + '.var/app/com.valvesoftware.Steam/.local/share/Steam/steamapps');
      AddSteamLibraries(DataHome + 'Steam/steamapps/libraryfolders.vdf', Libraries);
      AddSteamLibraries(Home + '.steam/steam/steamapps/libraryfolders.vdf', Libraries);
      AddSteamLibraries(Home + '.var/app/com.valvesoftware.Steam/.local/share/Steam/steamapps/libraryfolders.vdf', Libraries);
      for i := 0 to Libraries.Count - 1 do
        ConsiderInstalledD3D8(IncludeTrailingPathDelimiter(Libraries[i]) + 'common', False, True, Result, BestAge);
      // DXVK builds: Lutris, Heroic
      ConsiderInstalledD3D8(DataHome + 'lutris/runtime/dxvk', True, False, Result, BestAge);
      ConsiderInstalledD3D8(Home + '.var/app/net.lutris.Lutris/data/lutris/runtime/dxvk', True, False, Result, BestAge);
      ConsiderInstalledD3D8(Home + '.config/heroic/tools/dxvk', True, False, Result, BestAge);
      ConsiderInstalledD3D8(Home + '.var/app/com.heroicgameslauncher.hgl/config/heroic/tools/dxvk', True, False, Result, BestAge);
    finally
      Libraries.Free;
    end;
    if Result <> '' then
      Source := 'the newest installed DXVK';
  end;

  if Result <> '' then
    Log('DXVK d3d8.dll for Direct3D 8: ' + Result + ' (' + Source + ')');
  DxvkD3D8Path := Result;
end;

// True when the game's dlssnr-amd-install.txt lists AEntry
function DlssNrManifestLists(const AGameDir, AEntry: string): Boolean;
var
  Manifest: TStringList;
  i: Integer;
begin
  Result := False;
  if not FileExists(IncludeTrailingPathDelimiter(AGameDir) + DLSSNR_MANIFEST) then Exit;
  Manifest := TStringList.Create;
  try
    try
      Manifest.LoadFromFile(IncludeTrailingPathDelimiter(AGameDir) + DLSSNR_MANIFEST);
    except
      Exit;
    end;
    for i := 0 to Manifest.Count - 1 do
      if SameText(Trim(Manifest[i]), AEntry) then
        Exit(True);
  finally
    Manifest.Free;
  end;
end;

function FilesDiffer(const AFirst, ASecond: string): Boolean;
var
  A, B: TMemoryStream;
begin
  Result := True;
  if not (FileExists(AFirst) and FileExists(ASecond)) then Exit;
  if GetFileSize(AFirst) <> GetFileSize(ASecond) then Exit;
  A := TMemoryStream.Create;
  B := TMemoryStream.Create;
  try
    try
      A.LoadFromFile(AFirst);
      B.LoadFromFile(ASecond);
      Result := (A.Size <> B.Size) or not CompareMem(A.Memory, B.Memory, A.Size);
    except
      Result := True;
    end;
  finally
    B.Free;
    A.Free;
  end;
end;

// The d3d8.dll GOverlay copied follows the DXVK build found at launch, so a
// Proton update (or a switch to another build) reaches the game too.
procedure RefreshDlssNrDx9D3D8(const AGameDir: string);
var
  Src, Dst: string;
begin
  if not DlssNrManifestLists(AGameDir, 'd3d8.dll') then Exit;
  Src := FindDxvkD3D8;
  if Src = '' then Exit;
  Dst := IncludeTrailingPathDelimiter(AGameDir) + 'd3d8.dll';
  if not FilesDiffer(Src, Dst) then Exit;
  Log('Updating the game''s DXVK d3d8.dll from ' + Src);
  SafeCopyFile(Src, Dst);
end;

// PROTON_USE_WINED3D=1 draws Direct3D 8-11 with wined3d instead of DXVK: the
// game then never reaches Vulkan, and the route's renderer=gdi would leave it
// without 3D at all.
function IsWineD3DForced(const AConfigDir: string): Boolean;
var
  Ini: TIniFile;
begin
  Result := Trim(GetEnvironmentVariable('PROTON_USE_WINED3D')) = '1';
  if Result or not FileExists(IncludeTrailingPathDelimiter(AConfigDir) + 'bgmod.conf') then Exit;
  Ini := TIniFile.Create(IncludeTrailingPathDelimiter(AConfigDir) + 'bgmod.conf');
  try
    Result := Trim(Ini.ReadString('Env', 'PROTON_USE_WINED3D', '')) = '1';
  finally
    Ini.Free;
  end;
end;

// True when a WINEDLLOVERRIDES value ("a,b=n,b;c=n") already names ADll.
function HasDllOverride(const AOverrides, ADll: string): Boolean;
var
  Entries, Names: TStringList;
  i, j, EqPos: Integer;
begin
  Result := False;
  Entries := TStringList.Create;
  Names := TStringList.Create;
  try
    Entries.Delimiter := ';';
    Entries.StrictDelimiter := True;
    Entries.DelimitedText := AOverrides;
    Names.Delimiter := ',';
    Names.StrictDelimiter := True;
    for i := 0 to Entries.Count - 1 do
    begin
      EqPos := Pos('=', Entries[i]);
      if EqPos > 0 then
        Names.DelimitedText := Copy(Entries[i], 1, EqPos - 1)
      else
        Names.DelimitedText := Entries[i];
      for j := 0 to Names.Count - 1 do
        if SameText(Trim(Names[j]), ADll) then
          Exit(True);
    end;
  finally
    Names.Free;
    Entries.Free;
  end;
end;

function AddDllOverride(const AOverrides, ADll, AMode: string): string;
begin
  Result := AOverrides;
  if HasDllOverride(Result, ADll) then Exit;
  if Result <> '' then
    Result := Result + ';';
  Result := Result + ADll + '=' + AMode;
end;

// Sets Key = Value in [Section] of an ini held as text lines, keeping comments,
// order and the section's own spacing around '='. A missing key is added at the
// end of its section, a missing section at the end of the file.
procedure SetIniTextValue(Lines: TStrings; const ASection, AKey, AValue: string);
var
  i, SecStart, SecEnd, EqPos, InsertAt: Integer;
  L, T, Sep: string;
begin
  SecStart := -1;
  SecEnd := Lines.Count;
  for i := 0 to Lines.Count - 1 do
  begin
    T := Trim(Lines[i]);
    if (T = '') or (T[1] <> '[') then Continue;
    if SecStart >= 0 then
    begin
      SecEnd := i;
      Break;
    end;
    if SameText(T, '[' + ASection + ']') then
      SecStart := i;
  end;

  if SecStart < 0 then
  begin
    Lines.Add('[' + ASection + ']');
    Lines.Add(AKey + ' = ' + AValue);
    Exit;
  end;

  Sep := '';
  InsertAt := SecStart + 1;
  for i := SecStart + 1 to SecEnd - 1 do
  begin
    L := Lines[i];
    T := Trim(L);
    if (T = '') or (T[1] in [';', '#']) then Continue;
    EqPos := Pos('=', L);
    if EqPos = 0 then Continue;
    InsertAt := i + 1;
    if Sep = '' then
    begin
      if (EqPos > 1) and (L[EqPos - 1] = ' ') then
        Sep := ' = '
      else
        Sep := '=';
    end;
    if SameText(Trim(Copy(L, 1, EqPos - 1)), AKey) then
    begin
      if (EqPos > 1) and (L[EqPos - 1] = ' ') then
        Lines[i] := AKey + ' = ' + AValue
      else
        Lines[i] := AKey + '=' + AValue;
      Exit;
    end;
  end;
  if Sep = '' then
    Sep := ' = ';
  Lines.Insert(InsertAt, AKey + Sep + AValue);
end;

function GetIniTextValue(Lines: TStrings; const ASection, AKey: string): string;
var
  i, EqPos: Integer;
  T: string;
  InSection: Boolean;
begin
  Result := '';
  InSection := False;
  for i := 0 to Lines.Count - 1 do
  begin
    T := Trim(Lines[i]);
    if T = '' then Continue;
    if T[1] = '[' then
    begin
      InSection := SameText(T, '[' + ASection + ']');
      Continue;
    end;
    if not InSection or (T[1] in [';', '#']) then Continue;
    EqPos := Pos('=', T);
    if (EqPos > 0) and SameText(Trim(Copy(T, 1, EqPos - 1)), AKey) then
      Exit(Trim(Copy(T, EqPos + 1, MaxInt)));
  end;
end;

// Applies the DLSS-NR settings GOverlay saved for this game (gameconfig's
// dlssnr-amd.ini) to the add-on's dlssnr-amd.ini. [Network], [Preprocess] and
// [RenoDX] use the same keys on both routes; the OptiScaler route's [wilsjo2]
// keys are called [DlssNr] in the add-on. NRHookPoint is OptiScaler-only.
procedure ApplyGOverlayDlssNrSettings(Lines: TStrings; const AConfigIni: string);
const
  SharedSections: array[0..2] of string = ('Network', 'Preprocess', 'RenoDX');
  Wilsjo2Keys: array[0..3] of string = ('Passes', 'WorkingScale', 'SkinProtection', 'FrameReuse');
var
  Cfg: TIniFile;
  Keys: TStringList;
  s, k: Integer;
begin
  if not FileExists(AConfigIni) then Exit;
  Cfg := TIniFile.Create(AConfigIni);
  Keys := TStringList.Create;
  try
    for s := 0 to High(SharedSections) do
    begin
      Keys.Clear;
      Cfg.ReadSection(SharedSections[s], Keys);
      for k := 0 to Keys.Count - 1 do
      begin
        if SameText(SharedSections[s], 'RenoDX') and SameText(Keys[k], 'NRHookPoint') then Continue;
        SetIniTextValue(Lines, SharedSections[s], Keys[k], Trim(Cfg.ReadString(SharedSections[s], Keys[k], '')));
      end;
    end;
    for k := 0 to High(Wilsjo2Keys) do
      if Cfg.ValueExists('wilsjo2', Wilsjo2Keys[k]) then
        SetIniTextValue(Lines, 'DlssNr', Wilsjo2Keys[k], Trim(Cfg.ReadString('wilsjo2', Wilsjo2Keys[k], '')));
  finally
    Keys.Free;
    Cfg.Free;
  end;
end;

// The network a game starts with needs its weights in dlssnr-amd/. GOverlay
// extracts CC_SMALL_FP8 and CC_SILVER_AARDWOLD and makes the derived networks
// from them, which can fail (no python3, a model of another DLL version). When
// the chosen one is missing the game starts with CC_SMALL_FP8, or
// CC_SILVER_AARDWOLD without it (as install.sh does).
procedure EnsureDlssNrModelAvailable(Lines: TStrings; const ARuntimeDir: string);
var
  Model, Fallback: string;
begin
  Model := GetIniTextValue(Lines, 'Network', 'Model');
  if Model = '' then
    Model := 'CC_SMALL_FP8';
  if FileExists(IncludeTrailingPathDelimiter(ARuntimeDir) + Model + '.bin') then Exit;
  if FileExists(IncludeTrailingPathDelimiter(ARuntimeDir) + 'CC_SMALL_FP8.bin') then
    Fallback := 'CC_SMALL_FP8'
  else
    Fallback := 'CC_SILVER_AARDWOLD';
  if SameText(Fallback, Model) then Exit;
  Log('DLSS-NR: ' + Model + ' weights are not installed; the game starts with ' + Fallback + '.');
  SetIniTextValue(Lines, 'Network', 'Model', Fallback);
end;

// Writes the game's dlssnr-amd.ini: the add-on ini of the package with the
// RenoDX style on (install.sh's default), then GOverlay's settings on top.
procedure WriteDlssNrDx9Ini(const AGameDir, ARuntimeDir, AConfigDir: string);
var
  Lines: TStringList;
  GamePath: string;
begin
  GamePath := IncludeTrailingPathDelimiter(AGameDir);
  Lines := TStringList.Create;
  try
    if FileExists(ARuntimeDir + 'ini' + PathDelim + 'dlssnr-amd-addon.ini') then
      Lines.LoadFromFile(ARuntimeDir + 'ini' + PathDelim + 'dlssnr-amd-addon.ini')
    else
      Log('Warning: ' + ARuntimeDir + 'ini/dlssnr-amd-addon.ini not found; writing GOverlay settings only.');
    SetIniTextValue(Lines, 'RenoDX', 'Enabled', '1');
    ApplyGOverlayDlssNrSettings(Lines, IncludeTrailingPathDelimiter(AConfigDir) + 'dlssnr-amd.ini');
    EnsureDlssNrModelAvailable(Lines, GamePath + 'dlssnr-amd');
    Lines.SaveToFile(GamePath + 'dlssnr-amd.ini');
    // NR puts this copy back when dlssnr-amd.ini is deleted (as after install.sh)
    if DirectoryExists(GamePath + 'dlssnr-amd') then
      Lines.SaveToFile(GamePath + 'dlssnr-amd' + PathDelim + 'dlssnr-amd.default.ini');
  finally
    Lines.Free;
  end;
end;

// Applies GOverlay's settings to an installed dlssnr-amd.ini when they were
// saved after it was written, keeping what the user changed in game.
procedure SyncDlssNrDx9Ini(const AGameDir, AConfigDir: string);
var
  Lines: TStringList;
  GameIni, ConfigIni: string;
  AgeGame, AgeConfig: TDateTime;
begin
  GameIni := IncludeTrailingPathDelimiter(AGameDir) + 'dlssnr-amd.ini';
  ConfigIni := IncludeTrailingPathDelimiter(AConfigDir) + 'dlssnr-amd.ini';
  if not FileExists(ConfigIni) or not FileExists(GameIni) then Exit;
  if not (FileAge(ConfigIni, AgeConfig) and FileAge(GameIni, AgeGame)) then Exit;
  if AgeConfig <= AgeGame then Exit;
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(GameIni);
    ApplyGOverlayDlssNrSettings(Lines, ConfigIni);
    EnsureDlssNrModelAvailable(Lines, IncludeTrailingPathDelimiter(AGameDir) + 'dlssnr-amd');
    Lines.SaveToFile(GameIni);
    Log('Applied GOverlay DLSS-NR settings to ' + GameIni);
  finally
    Lines.Free;
  end;
end;

// Applies the DLSS-NR settings GOverlay saved for this game (gameconfig's
// dlssnr-amd.ini) to the 64-bit OptiScaler route's dlssnr-amd.ini, keeping
// RenoDX.NRHookPoint and [wilsjo2] as saved while preserving unrelated keys.
procedure ApplyGOverlayDlssNrOptiScalerSettings(Lines: TStrings; const AConfigIni: string);
const
  OptiSections: array[0..3] of string = ('Network', 'Preprocess', 'RenoDX', 'wilsjo2');
var
  Cfg: TIniFile;
  Keys: TStringList;
  s, k: Integer;
begin
  if not FileExists(AConfigIni) then Exit;
  Cfg := TIniFile.Create(AConfigIni);
  Keys := TStringList.Create;
  try
    for s := 0 to High(OptiSections) do
    begin
      Keys.Clear;
      Cfg.ReadSection(OptiSections[s], Keys);
      for k := 0 to Keys.Count - 1 do
        SetIniTextValue(Lines, OptiSections[s], Keys[k], Trim(Cfg.ReadString(OptiSections[s], Keys[k], '')));
    end;
  finally
    Keys.Free;
    Cfg.Free;
  end;
end;

// Synchronizes dlssnr-amd.ini on the 64-bit OptiScaler route using timestamp-
// aware key-level merging so in-game END overlay adjustments survive restarts
// while newer GOverlay changes still apply.
procedure SyncDlssNrOptiScalerIni(const AGameDir, ASourceDir, AConfigDir: string; APreserveIni, AUnmanagedIni: Boolean);
var
  Lines: TStringList;
  GamePath, GameIni, ConfigIni, TemplateIni: string;
  AgeGame, AgeConfig: TDateTime;
begin
  GamePath := IncludeTrailingPathDelimiter(AGameDir);
  GameIni := GamePath + 'dlssnr-amd.ini';
  ConfigIni := IncludeTrailingPathDelimiter(AConfigDir) + 'dlssnr-amd.ini';
  TemplateIni := IncludeTrailingPathDelimiter(ASourceDir) + 'ini' + PathDelim + 'dlssnr-amd-optiscaler.ini';

  if not FileExists(GameIni) then
  begin
    if (not FileExists(ConfigIni)) and (not FileExists(TemplateIni)) then Exit;
    Lines := TStringList.Create;
    try
      if FileExists(TemplateIni) then
        Lines.LoadFromFile(TemplateIni);
      ApplyGOverlayDlssNrOptiScalerSettings(Lines, ConfigIni);
      EnsureDlssNrModelAvailable(Lines, GamePath + 'dlssnr-amd');
      Lines.SaveToFile(GameIni);
      if DirectoryExists(GamePath + 'dlssnr-amd') then
        Lines.SaveToFile(GamePath + 'dlssnr-amd' + PathDelim + 'dlssnr-amd.default.ini');
      Log('Initialized DLSS-NR OptiScaler dlssnr-amd.ini in ' + GameIni);
    finally
      Lines.Free;
    end;
    Exit;
  end;

  if AUnmanagedIni then
  begin
    Log('Unmanaged INI mode enabled: preserving GameDir/dlssnr-amd.ini untouched.');
    Exit;
  end;

  if not FileExists(ConfigIni) then Exit;

  if APreserveIni then
  begin
    if FileAge(ConfigIni, AgeConfig) and FileAge(GameIni, AgeGame) and (AgeConfig <= AgeGame) then
    begin
      Log('Game directory dlssnr-amd.ini is up to date or newer (modified in-game). Preserving...');
      Exit;
    end;
  end;

  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(GameIni);
    ApplyGOverlayDlssNrOptiScalerSettings(Lines, ConfigIni);
    EnsureDlssNrModelAvailable(Lines, GamePath + 'dlssnr-amd');
    Lines.SaveToFile(GameIni);
    Log('Merged GOverlay DLSS-NR settings into ' + GameIni);
  finally
    Lines.Free;
  end;
end;

function DlssNrDx9RuntimeVersion(const ARuntimeDir: string): string;
begin
  Result := ReadVarFromFile(ARuntimeDir + 'goverlay.vars', 'OPTISCALER_DLSSNR_VERSION');
end;

// Reinstall when the route is not (completely) there, the runtime or the
// extracted models changed, or the game's Direct3D version changed.
function DlssNrDx9NeedsInstall(const AGameDir, ARuntimeDir, AModelsDir: string;
  AApi: TDetectedGraphicsApi): Boolean;
const
  ModelFiles: array[0..1] of string = ('CC_SILVER_AARDWOLD.bin', 'CC_SMALL_FP8.bin');
var
  GamePath, VarsPath, Central, Installed: string;
  m: Integer;
begin
  GamePath := IncludeTrailingPathDelimiter(AGameDir);
  VarsPath := GamePath + 'goverlay.vars';
  Result := True;
  if not IsGOverlayDlssNrDx9Install(AGameDir) then Exit;
  if not FileExists(GamePath + DLSSNR_MANIFEST) or
     not FileExists(GamePath + 'ReShade32.dll') or
     not FileExists(GamePath + 'dlssnr_amd.addon32') or
     not FileExists(GamePath + 'vulkan-1.dll') then Exit;
  if ReadVarFromFile(VarsPath, 'dlssnrruntime') <> DlssNrDx9RuntimeVersion(ARuntimeDir) then Exit;
  if ReadVarFromFile(VarsPath, 'dlssnrapi') <> GraphicsApiDisplayName(AApi) then Exit;
  if (AApi = gapiDX8) and not FileExists(GamePath + 'd3d8.dll') and (FindDxvkD3D8 <> '') then Exit;
  for m := 0 to High(ModelFiles) do
  begin
    Central := IncludeTrailingPathDelimiter(AModelsDir) + ModelFiles[m];
    Installed := GamePath + 'dlssnr-amd' + PathDelim + ModelFiles[m];
    if FileExists(Central) and (GetFileSize(Central) <> GetFileSize(Installed)) then Exit;
  end;
  Result := False;
end;

// Installs the reshade-feeder-dx9 route of the i686 package into the game
// folder: what install.sh copies for kind=dx9, plus DXVK's d3d8.dll for
// Direct3D 8 games. Returns False (and installs nothing) without a model.
function DeployDlssNrDx9Route(const AGameDir, ARuntimeDir, AConfigDir, AModelsDir: string;
  AApi: TDetectedGraphicsApi): Boolean;
const
  PayloadDirs: array[0..1] of string = ('reshade', 'vulkan');
  ModelFiles: array[0..1] of string = ('CC_SILVER_AARDWOLD.bin', 'CC_SMALL_FP8.bin');
var
  Manifest: TStringList;
  SR: TSearchRec;
  GamePath, ModelsPath, Src, D3D8Src, VarsPath: string;
  d, m: Integer;
  HasModel: Boolean;

  procedure AddEntry(const AEntry: string);
  begin
    if Manifest.IndexOf(AEntry) < 0 then
      Manifest.Add(AEntry);
  end;

begin
  Result := False;
  GamePath := IncludeTrailingPathDelimiter(AGameDir);
  ModelsPath := IncludeTrailingPathDelimiter(AModelsDir);

  HasModel := False;
  for m := 0 to High(ModelFiles) do
    if FileExists(ModelsPath + ModelFiles[m]) then
      HasModel := True;
  if not HasModel then
  begin
    Log('DLSS-NR: no extracted model in ' + AModelsDir + '. Select nvngx_dlssnr.dll in GOverlay first; nothing was installed.');
    Exit;
  end;

  if FileExists(GamePath + DLSSNR_MANIFEST) then
  begin
    Log('Found a previous DLSS-NR installation, removing it first.');
    RemoveDlssNrManifestInstall(AGameDir);
  end;

  Log('Installing the DLSS-NR ReShade route (32-bit, ' + GraphicsApiDisplayName(AApi) + ') from ' + ARuntimeDir);
  Manifest := TStringList.Create;
  try
    AddEntry(DLSSNR_MANIFEST);

    // Runtime folder (shaders, language files), the networks' weights and,
    // with CC_SILVER_AARDWOLD_OPTIMIZED's int4 weights, its int4 layers
    CopyDirectory(ARuntimeDir + 'dlssnr-amd', GamePath + 'dlssnr-amd');
    AddEntry('dlssnr-amd/');
    SyncDlssNrNetworks(AGameDir, AModelsDir, ARuntimeDir, True);

    // ReShade, its add-on and shaders, and the Vulkan loader that loads ReShade
    // as a layer: everything in reshade/ and vulkan/ except dxgi.dll (the
    // reshade-feeder route's) and the D3D9 preset, which replaces ReShadePreset.ini
    for d := 0 to High(PayloadDirs) do
    begin
      if FindFirst(ARuntimeDir + PayloadDirs[d] + PathDelim + '*', faAnyFile, SR) <> 0 then Continue;
      try
        repeat
          if (SR.Name = '.') or (SR.Name = '..') or SameText(SR.Name, 'dxgi.dll') or
             SameText(SR.Name, 'ReShadePreset-d3d9.ini') then
            Continue;
          Src := ARuntimeDir + PayloadDirs[d] + PathDelim + SR.Name;
          if (SR.Attr and faDirectory) <> 0 then
          begin
            CopyDirectory(Src, GamePath + SR.Name);
            AddEntry(SR.Name + '/');
          end
          else
          begin
            SafeCopyFile(Src, GamePath + SR.Name);
            AddEntry(SR.Name);
          end;
        until FindNext(SR) <> 0;
      finally
        FindClose(SR);
      end;
    end;
    if FileExists(ARuntimeDir + 'vulkan' + PathDelim + 'ReShadePreset-d3d9.ini') then
    begin
      SafeCopyFile(ARuntimeDir + 'vulkan' + PathDelim + 'ReShadePreset-d3d9.ini', GamePath + 'ReShadePreset.ini');
      AddEntry('ReShadePreset.ini');
    end;

    // The package's int4 builds of these files replace them, as install.sh does
    if FindFirst(ARuntimeDir + 'int4' + PathDelim + 'reshade' + PathDelim + '*', faAnyFile, SR) = 0 then
    begin
      try
        repeat
          if (SR.Attr and faDirectory) <> 0 then Continue;
          if FileExists(GamePath + SR.Name) then
            SafeCopyFile(ARuntimeDir + 'int4' + PathDelim + 'reshade' + PathDelim + SR.Name, GamePath + SR.Name);
        until FindNext(SR) <> 0;
      finally
        FindClose(SR);
      end;
    end;

    WriteDlssNrDx9Ini(AGameDir, ARuntimeDir, AConfigDir);
    AddEntry('dlssnr-amd.ini');
    AddEntry('dlssnr-amd.log');
    AddEntry('ReShade.log');

    // Direct3D 8: DXVK's d3d8.dll, loaded through the d3d8=n,b override. A
    // d3d8.dll the game folder already has (a d3d8to9 wrapper of a mod, say) is
    // kept: through the same override it hands the game to Direct3D 9 and DXVK.
    if AApi = gapiDX8 then
    begin
      if FileExists(GamePath + 'd3d8.dll') then
        Log('The game folder has its own d3d8.dll; it is kept and loaded through the d3d8 override.')
      else
      begin
        D3D8Src := FindDxvkD3D8;
        if D3D8Src <> '' then
        begin
          SafeCopyFile(D3D8Src, GamePath + 'd3d8.dll');
          AddEntry('d3d8.dll');
        end;
      end;
    end;

    Manifest.SaveToFile(GamePath + DLSSNR_MANIFEST);
  finally
    Manifest.Free;
  end;

  VarsPath := GamePath + 'goverlay.vars';
  WriteVarToFile(VarsPath, 'upscalertype', '4');
  WriteVarToFile(VarsPath, 'dlssnrroute', DLSSNR_ROUTE_DX9);
  WriteVarToFile(VarsPath, 'dlssnrruntime', DlssNrDx9RuntimeVersion(ARuntimeDir));
  WriteVarToFile(VarsPath, 'dlssnrapi', GraphicsApiDisplayName(AApi));
  Result := True;
end;

function UnixPathToWinePath(const AUnixPath: string): string;
var
  i: Integer;
begin
  Result := AUnixPath;
  if Result = '' then Exit;
  for i := 1 to Length(Result) do
    if Result[i] = '/' then
      Result[i] := '\';
  if (Length(Result) > 0) and (Result[1] = '\') then
    Result := 'Z:' + Result
  else if (Length(Result) > 0) and (Pos(':', Result) = 0) then
    Result := 'Z:\' + Result;
end;

function BuildReShadeSearchPath(const AUnixDir: string): string;
var
  CleanDir, WinePath, AltWinePath: string;
begin
  Result := '';
  if AUnixDir = '' then Exit;
  CleanDir := ExcludeTrailingPathDelimiter(AUnixDir);
  WinePath := UnixPathToWinePath(CleanDir);
  Result := WinePath + ',' + WinePath + '\**';

  // Support dual /var/home and /home paths on symlinked OSTree environments (e.g. Bazzite/SteamOS)
  if Pos('Z:\var\home\', WinePath) = 1 then
  begin
    AltWinePath := 'Z:\home\' + Copy(WinePath, Length('Z:\var\home\') + 1, MaxInt);
    Result := Result + ',' + AltWinePath + ',' + AltWinePath + '\**';
  end
  else if (Pos('Z:\home\', WinePath) = 1) and DirectoryExists('/var/home') then
  begin
    AltWinePath := 'Z:\var\home\' + Copy(WinePath, Length('Z:\home\') + 1, MaxInt);
    Result := Result + ',' + AltWinePath + ',' + AltWinePath + '\**';
  end;
end;

// Returns True only when FileName is explicitly recorded in goverlay.vars'
// installed_dlls manifest (meaning GOverlay copied it into an empty slot).
function IsGOverlayInstalledDll(const AGameDir, FileName: string): Boolean;
var
  VarsFile, RawList, Item: string;
  P: Integer;
begin
  Result := False;
  if (AGameDir = '') or (FileName = '') then Exit;
  VarsFile := IncludeTrailingPathDelimiter(AGameDir) + 'goverlay.vars';
  if not FileExists(VarsFile) then Exit;
  RawList := ReadVarFromFile(VarsFile, 'installed_dlls');
  while RawList <> '' do
  begin
    P := Pos(',', RawList);
    if P > 0 then
    begin
      Item := Trim(Copy(RawList, 1, P - 1));
      Delete(RawList, 1, P);
    end
    else
    begin
      Item := Trim(RawList);
      RawList := '';
    end;
    if (Item <> '') and SameText(Item, FileName) then
      Exit(True);
  end;
end;

// True only when the game file exists and its size matches the payload
// distributed by GOverlay in ASourceDir (or standard central cache folders).
// When no source payload exists (or sizes differ), the file is treated as genuine
// and must not be deleted.
function IsGOverlaySourcePayload(const AGameDir, ASourceDir, FileName: string): Boolean;
var
  GameFile, SrcFile, GlobalPath: string;
  Folders: array[0..3] of string;
  f: Integer;
begin
  Result := False;
  if AGameDir = '' then Exit;
  GameFile := IncludeTrailingPathDelimiter(AGameDir) + FileName;
  if not FileExists(GameFile) then Exit;

  // 1. Check specified source directory
  if ASourceDir <> '' then
  begin
    SrcFile := IncludeTrailingPathDelimiter(ASourceDir) + FileName;
    if FileExists(SrcFile) and (GetFileSize(GameFile) = GetFileSize(SrcFile)) then
      Exit(True);
  end;

  // 2. Fallback to central cache directories
  GlobalPath := GetGOverlayBaseDataPath(BgmodPath);
  Folders[0] := GlobalPath + 'optiscaler-stable';
  Folders[1] := GlobalPath + 'optiscaler-edge';
  Folders[2] := GlobalPath + 'bgmod';
  Folders[3] := '/usr/share/goverlay';

  for f := 0 to High(Folders) do
  begin
    SrcFile := IncludeTrailingPathDelimiter(Folders[f]) + FileName;
    if FileExists(SrcFile) and (GetFileSize(GameFile) = GetFileSize(SrcFile)) then
      Exit(True);
  end;
end;

function IsOptiScalerDirExternallyManaged(const AGameDir: string): Boolean;
const
  Markers: array[0..3] of string = (
    '__folder_managed_by_vortex',
    'vortex.deployment.json',
    '__folder_managed_by_mod_manager',
    '.mod_manager_managed'
  );
var
  Dir: string;
  i: Integer;
begin
  Result := False;
  Dir := IncludeTrailingPathDelimiter(AGameDir) + 'OptiScaler' + PathDelim;
  if not DirectoryExists(Dir) then Exit;
  for i := 0 to High(Markers) do
    if FileExists(Dir + Markers[i]) then
      Exit(True);
end;

function IsNativeGameDll(const FileName: string): Boolean;
begin
  Result := (FileName = 'd3dcompiler_47.dll') or
            (FileName = 'nvngx.dll') or
            (FileName = 'amd_fidelityfx_dx12.dll') or
            (FileName = 'amd_fidelityfx_loader_dx12.dll') or
            (FileName = 'amd_fidelityfx_framegeneration_dx12.dll') or
            (FileName = 'amd_fidelityfx_upscaler_dx12.dll') or
            (FileName = 'amd_fidelityfx_vk.dll') or
            (FileName = 'libxess.dll') or
            (FileName = 'libxess_dx11.dll') or
            (FileName = 'libxess_fg.dll') or
            (FileName = 'libxell.dll') or
            (FileName = 'sl.common.dll') or
            (FileName = 'sl.interposer.dll') or
            (FileName = 'sl.pcl.dll');
end;

procedure PurgeUpscalerFromGameDir(const AGameDir, ABackupsDir: string);
var
  i: Integer;
begin
  Log('Purging installed upscaler files from game directory...');
  if CentralLogDir <> '' then
    SyncGameDirLogsToCentral(AGameDir, CentralLogDir);
  // The 32-bit ReShade route is removed by its manifest; the lines below only
  // know the OptiScaler routes' files.
  RemoveGOverlayDlssNrDx9Install(AGameDir);
  for i := 0 to High(OrigDlls) do
  begin
    if IsNativeGameDll(OrigDlls[i]) or ((ABackupsDir <> '') and FileExists(IncludeTrailingPathDelimiter(ABackupsDir) + OrigDlls[i])) then
      SafeCleanOrRestore(AGameDir, ABackupsDir, OrigDlls[i], True)
    else
      SafeCleanOrRestore(AGameDir, ABackupsDir, OrigDlls[i], False);
  end;

  for i := 0 to High(ProxyDlls) do
  begin
    if GOverlayReshade and (SameText(ProxyDlls[i], ReshadeDllName) or IsReShadeRuntimeName(ProxyDlls[i])) then
      Continue;
    SafeCleanOrRestore(AGameDir, ABackupsDir, ProxyDlls[i], False);
  end;

  SafeDeleteFile(IncludeTrailingPathDelimiter(AGameDir) + 'OptiScaler.dll');
  SafeDeleteFile(IncludeTrailingPathDelimiter(AGameDir) + 'OptiScaler.ini');
  SafeDeleteFile(IncludeTrailingPathDelimiter(AGameDir) + 'OptiScaler.log');
  SafeDeleteFile(IncludeTrailingPathDelimiter(AGameDir) + 'OptiScaler.asi');
  SafeDeleteFile(IncludeTrailingPathDelimiter(AGameDir) + 'dlss-enabler.dll');
  SafeDeleteFile(IncludeTrailingPathDelimiter(AGameDir) + 'dlss-enabler-upscaler.dll');
  SafeDeleteFile(IncludeTrailingPathDelimiter(AGameDir) + 'dlss-enabler.log');
  SafeDeleteFile(IncludeTrailingPathDelimiter(AGameDir) + '_nvngx.dll');
  SafeDeleteFile(IncludeTrailingPathDelimiter(AGameDir) + 'nvngx-wrapper.dll');
  SafeDeleteFile(IncludeTrailingPathDelimiter(AGameDir) + 'nvapi64.dll');
  SafeDeleteFile(IncludeTrailingPathDelimiter(AGameDir) + 'fakenvapi.ini');
  SafeDeleteFile(IncludeTrailingPathDelimiter(AGameDir) + 'fakenvapi.log');
  SafeDeleteFile(IncludeTrailingPathDelimiter(AGameDir) + 'fakenvapi.dll');
  SafeDeleteFile(IncludeTrailingPathDelimiter(AGameDir) + 'dlssg_to_fsr3_amd_is_better.dll');
  SafeDeleteFile(IncludeTrailingPathDelimiter(AGameDir) + 'amdxcffx64.dll');
  SafeDeleteFile(IncludeTrailingPathDelimiter(AGameDir) + 'amdvkffx64.dll');

  if IsOptiScalerDirExternallyManaged(AGameDir) then
    Log('OptiScaler directory is managed externally by Vortex or another mod manager; skipping deletion.')
  else
    SafeDeleteDirectory(IncludeTrailingPathDelimiter(AGameDir) + 'OptiScaler');
  SafeDeleteDirectory(IncludeTrailingPathDelimiter(AGameDir) + 'D3D12_OptiScaler');
  SafeDeleteDirectory(IncludeTrailingPathDelimiter(AGameDir) + 'HelixSR');
  SafeDeleteDirectory(IncludeTrailingPathDelimiter(AGameDir) + 'helixsr-fg');
  SafeDeleteFile(IncludeTrailingPathDelimiter(AGameDir) + 'helixsr.ini');
  SafeDeleteFile(IncludeTrailingPathDelimiter(AGameDir) + 'helixsr.log');
  SafeDeleteDirectory(IncludeTrailingPathDelimiter(AGameDir) + 'dlssnr-amd');
  SafeDeleteFile(IncludeTrailingPathDelimiter(AGameDir) + 'dlssnr-amd.ini');
  SafeDeleteFile(IncludeTrailingPathDelimiter(AGameDir) + 'dlssnr_core.dll');
  SafeDeleteFile(IncludeTrailingPathDelimiter(AGameDir) + 'nvngx.dll_dlssnr.dll');
  SafeDeleteFile(IncludeTrailingPathDelimiter(AGameDir) + 'nvngx_dlssnr.dll');
  SafeDeleteFile(IncludeTrailingPathDelimiter(AGameDir) + 'dlssnr-amd-install.txt');
  if DirectoryExists(IncludeTrailingPathDelimiter(AGameDir) + 'plugins') then
  begin
    CleanDirectory(IncludeTrailingPathDelimiter(ProfileDir) + 'plugins', IncludeTrailingPathDelimiter(AGameDir) + 'plugins');
    RemoveDir(IncludeTrailingPathDelimiter(AGameDir) + 'plugins');
  end;

  if GOverlayReshade then
    RemoveOptiScalerVars(AGameDir)
  else
    SafeDeleteFile(IncludeTrailingPathDelimiter(AGameDir) + 'goverlay.vars');
end;

procedure SanitizeVkBasaltConfig(const AConfigFile: string);
var
  SL: TStringList;
  i, p: Integer;
  Line, Key, Val, HostConfigDir, FlatpakConfigMarker, HomeDir, RelPart, FlatpakShaderDir: string;
  Modified: Boolean;
begin
  if not FileExists(AConfigFile) then Exit;
  HomeDir := GetEnvironmentVariable('HOME');
  if HomeDir = '' then HomeDir := GetUserDir;
  HostConfigDir := IncludeTrailingPathDelimiter(HomeDir) + '.config/vkBasalt/';
  FlatpakConfigMarker := '.var/app/io.github.benjamimgois.goverlay/config/vkBasalt/';

  SL := TStringList.Create;
  try
    try
      SL.LoadFromFile(AConfigFile);
      Modified := False;
      for i := 0 to SL.Count - 1 do
      begin
        Line := SL[i];
        p := Pos(FlatpakConfigMarker, Line);
        if p > 0 then
        begin
          p := Pos('=', Line);
          if p > 0 then
          begin
            Key := Trim(Copy(Line, 1, p - 1));
            Val := Trim(Copy(Line, p + 1, MaxInt));
            p := Pos(FlatpakConfigMarker, Val);
            if p > 0 then
            begin
              RelPart := Copy(Val, p + Length(FlatpakConfigMarker), MaxInt);
              FlatpakShaderDir := Copy(Val, 1, p + Length(FlatpakConfigMarker) - 1) + 'reshade-shaders';
              if not DirectoryExists(HostConfigDir + 'reshade-shaders') and DirectoryExists(FlatpakShaderDir) then
              begin
                ForceDirectories(HostConfigDir);
                CopyDirectory(FlatpakShaderDir, HostConfigDir + 'reshade-shaders');
              end;
              SL[i] := Key + ' = ' + HostConfigDir + RelPart;
              Modified := True;
            end;
          end;
        end;
      end;
      if Modified then
      begin
        SL.SaveToFile(AConfigFile);
        Log('Sanitized vkBasalt.conf to use container-accessible host config paths.');
      end;
    except
      on E: Exception do
        Log('Warning: Failed to sanitize vkBasalt.conf: ' + E.Message);
    end;
  finally
    SL.Free;
  end;
end;

function IsSensitiveFlagName(const S: string): Boolean;
var
  LowS: string;
begin
  LowS := LowerCase(S);
  Result := (LowS = '-auth_password') or (LowS = '-auth_login') or
            (LowS = '-epicuserid') or (LowS = '-epicpassword') or
            (LowS = '-authtoken') or (LowS = '-epicauthtoken');
end;

function RedactSensitiveParam(const Param: string): string;
var
  LowParam: string;
  PosEq: Integer;
begin
  LowParam := LowerCase(Param);
  if (Pos('-auth_password=', LowParam) = 1) or
     (Pos('-auth_login=', LowParam) = 1) or
     (Pos('-epicuserid=', LowParam) = 1) or
     (Pos('-epicpassword=', LowParam) = 1) or
     (Pos('-authtoken=', LowParam) = 1) or
     (Pos('-epicauthtoken=', LowParam) = 1) then
  begin
    PosEq := Pos('=', Param);
    Result := Copy(Param, 1, PosEq) + '[REDACTED]';
    Exit;
  end;
  Result := Param;
end;

function NormalizeCustomGameDir(const ARawDir: string): string;
var
  HomeDir: string;
begin
  Result := Trim(ARawDir);
  if (Length(Result) >= 2) and
     (((Result[1] = '"') and (Result[Length(Result)] = '"')) or
      ((Result[1] = '''') and (Result[Length(Result)] = ''''))) then
    Result := Trim(Copy(Result, 2, Length(Result) - 2));

  if (Result = '~') or (Pos('~/', Result) = 1) then
  begin
    HomeDir := GetEnvironmentVariable('HOME');
    if HomeDir = '' then
      HomeDir := GetUserDir;
    HomeDir := ExcludeTrailingPathDelimiter(HomeDir);
    if Result = '~' then
      Result := HomeDir
    else
      Result := HomeDir + Copy(Result, 2, MaxInt);
  end;
end;

procedure ApplyCachedTargetExe;
var
  CacheIni: TIniFile;
begin
  if TargetExeName <> '' then Exit;
  if (StateDir <> '') and FileExists(StateDir + 'runtime.cache') then
  begin
    try
      CacheIni := TIniFile.Create(StateDir + 'runtime.cache');
      try
        TargetExeName := CacheIni.ReadString('Cache', 'TARGET_EXE', '');
        if GameDir = '' then
          GameDir := CacheIni.ReadString('Cache', 'GAME_DIR', '');
        if TargetExeName <> '' then
          Log('Resolved TargetExeName from state cache: ' + TargetExeName + ' (dir: ' + GameDir + ')');
      finally
        CacheIni.Free;
      end;
    except
    end;
  end;
  if (TargetExeName = '') and (ConfigDir <> '') and FileExists(ConfigDir + 'bgmod.conf') then
  begin
    try
      CacheIni := TIniFile.Create(ConfigDir + 'bgmod.conf');
      try
        TargetExeName := CacheIni.ReadString('Config', 'TARGET_EXE', '');
        if GameDir = '' then
          GameDir := CacheIni.ReadString('Config', 'GAME_DIR', '');
        if TargetExeName <> '' then
          Log('Resolved TargetExeName from cached bgmod.conf: ' + TargetExeName + ' (dir: ' + GameDir + ')');
      finally
        CacheIni.Free;
      end;
    except
    end;
  end;
end;

procedure AdjustUnrealGameDir;
var
  ExePath: string;
begin
  if (GameDir <> '') and DirectoryExists(IncludeTrailingPathDelimiter(GameDir) + 'Engine') then
  begin
    Log('UE Engine folder detected, searching for shipping executable...');
    ExePath := FindUEShippingExe(GameDir, 1);
    if ExePath <> '' then
    begin
      GameDir := ExePath;
      Log('Adjusted UE GameDir: ' + GameDir);
    end;
  end;
end;

procedure ResolveGameDirectory(AUseCache: Boolean = True);
var
  Arg, ExePath, LutrisId, Cmd, Cand, FullPath, Ext: string;
  i, j, PosPipe, LastDoubleDash, CandidateIdx, InitialScore, BestScore: Integer;
  LauncherIni: TIniFile;
  LauncherList: TStringList;
  KeyLine, KeyName, EntryVal, TargetSub, Repl, CleanKey, ResolvedExe: string;
  HeuristicRoot, CustomConfPath, CustomDir, CachedTarget, ManualTarget, ManualDir: string;
  IsExecExt, MatchedLauncherRule: Boolean;
begin
  GameDir := '';
  NativeElfExeName := '';

  // 0. Check explicit MANUAL_TARGET_EXE / CUSTOM_GAME_DIR overrides in bgmod.conf (highest precedence, never overwritten)
  CustomConfPath := '';
  if (ConfigDir <> '') and FileExists(IncludeTrailingPathDelimiter(ConfigDir) + 'bgmod.conf') then
    CustomConfPath := IncludeTrailingPathDelimiter(ConfigDir) + 'bgmod.conf'
  else if FileExists(ExtractFilePath(ParamStr(0)) + 'bgmod.conf') then
    CustomConfPath := ExtractFilePath(ParamStr(0)) + 'bgmod.conf';

  CustomDir := '';
  CachedTarget := '';
  ManualTarget := '';
  if CustomConfPath <> '' then
  begin
    try
      LauncherIni := TIniFile.Create(CustomConfPath);
      try
        ManualTarget := NormalizeCustomGameDir(LauncherIni.ReadString('Config', 'MANUAL_TARGET_EXE', ''));
        CustomDir := NormalizeCustomGameDir(LauncherIni.ReadString('Config', 'CUSTOM_GAME_DIR', ''));
        CachedTarget := Trim(LauncherIni.ReadString('Config', 'TARGET_EXE', ''));
      finally
        LauncherIni.Free;
      end;
    except
    end;
  end;

  if ManualTarget <> '' then
  begin
    TargetExeName := ExtractFileName(ManualTarget);
    if (LowerCase(ExtractFileExt(TargetExeName)) <> '.exe') and FileExists(ManualTarget) then
      NativeElfExeName := TargetExeName;
    ManualDir := ExtractFileDir(ManualTarget);
    if (ManualDir <> '') and DirectoryExists(ManualDir) then
    begin
      GameDir := IncludeTrailingPathDelimiter(ManualDir);
      Log('Resolved GameDir and TargetExeName from MANUAL_TARGET_EXE override: ' + GameDir + ' (exe: ' + TargetExeName + ')');
      Exit;
    end;
    Log('Warning: MANUAL_TARGET_EXE directory does not exist: ' + ManualDir + '. Keeping TargetExeName=' + TargetExeName);
  end;

  if CustomDir <> '' then
  begin
    if DirectoryExists(CustomDir) then
    begin
      GameDir := IncludeTrailingPathDelimiter(CustomDir);
      ExePath := FindBestExeInSingleDir(CustomDir);
      if ExePath <> '' then
        TargetExeName := ExtractFileName(ExePath)
      else if (CachedTarget <> '') and FileExists(GameDir + CachedTarget) then
        TargetExeName := CachedTarget
      else
      begin
        for i := 1 to ParamCount do
        begin
          Arg := ParamStr(i);
          if LowerCase(ExtractFileExt(Arg)) = '.exe' then
          begin
            TargetExeName := ExtractFileName(Arg);
            Break;
          end;
        end;
        if (TargetExeName = '') and (CachedTarget <> '') then
          TargetExeName := CachedTarget;
      end;
      Log('Resolved GameDir from CUSTOM_GAME_DIR override: ' + GameDir + ' (exe: ' + TargetExeName + ')');
      Exit;
    end
    else
      Log('Warning: CUSTOM_GAME_DIR directory does not exist: ' + CustomDir + '. Falling back to automatic detection.');
  end;
  
  // 1. Check command line arguments for .exe
  for i := 1 to ParamCount do
  begin
    Arg := ParamStr(i);
    if LowerCase(ExtractFileExt(Arg)) = '.exe' then
    begin
      // Game launcher replacements
      MatchedLauncherRule := False;
      LauncherList := TStringList.Create;
      LauncherIni := nil;
      try
        if FileExists(ExtractFilePath(ParamStr(0)) + 'bgmod.conf') then
        begin
          LauncherIni := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'bgmod.conf');
          LauncherIni.ReadSectionValues('Launchers', LauncherList);
        end;
        
        // Always include built-in default rules after any custom rules so user overrides win without dropping defaults
        LauncherList.Add('Cyberpunk 2077=REDprelauncher.exe|bin/x64/Cyberpunk2077.exe');
        LauncherList.Add('Witcher 3=REDprelauncher.exe|bin/x64_dx12/witcher3.exe');
        LauncherList.Add('Baldurs Gate 3=Launcher/LariLauncher.exe|bin/bg3_dx11.exe');
        LauncherList.Add('Baldurs Gate 3 Alt=Launcher\LariLauncher.exe|bin/bg3_dx11.exe');
        LauncherList.Add('HITMAN 3=Launcher.exe|Retail/HITMAN3.exe');
        LauncherList.Add('HITMAN World of Assassination=Launcher.exe|Retail/HITMAN3.exe');
        LauncherList.Add('SYNCED=Launcher/sop_launcher.exe|SYNCED.exe');
        LauncherList.Add('2KLauncher=2KLauncher/LauncherPatcher.exe|DoesntMatter.exe');
        LauncherList.Add('Warhammer 40,000 DARKTIDE=launcher/Launcher.exe|binaries/Darktide.exe');
        LauncherList.Add('Warhammer Vermintide 2=launcher/Launcher.exe|binaries_dx12/vermintide2_dx12.exe');
        LauncherList.Add('Satisfactory=FactoryGameSteam.exe|Engine/Binaries/Win64/FactoryGameSteam-Win64-Shipping.exe');
        LauncherList.Add('FINAL FANTASY XIV Online=boot/ffxivboot.exe|game/ffxiv_dx11.exe');
        LauncherList.Add('DuneAwakening=Launcher/FuncomLauncher.exe|DuneSandbox/Binaries/Win64/DuneSandbox-Win64-Shipping.exe');
        
        for j := 0 to LauncherList.Count - 1 do
        begin
          KeyLine := LauncherList[j];
          PosPipe := Pos('=', KeyLine);
          if PosPipe > 0 then
          begin
            KeyName := Trim(Copy(KeyLine, 1, PosPipe - 1));
            CleanKey := KeyName;
            if Pos(' Alt', CleanKey) > 0 then
              CleanKey := Copy(CleanKey, 1, Pos(' Alt', CleanKey) - 1);
            if Pos(' alt', CleanKey) > 0 then
              CleanKey := Copy(CleanKey, 1, Pos(' alt', CleanKey) - 1);
              
            EntryVal := Trim(Copy(KeyLine, PosPipe + 1, MaxInt));
            PosPipe := Pos('|', EntryVal);
            if PosPipe > 0 then
            begin
              TargetSub := Trim(Copy(EntryVal, 1, PosPipe - 1));
              Repl := Trim(Copy(EntryVal, PosPipe + 1, MaxInt));
              
              if ((Pos(LowerCase(CleanKey), LowerCase(Arg)) > 0) or
                  (Pos(StringReplace(LowerCase(CleanKey), ' ', '', [rfReplaceAll]),
                       StringReplace(LowerCase(Arg), ' ', '', [rfReplaceAll])) > 0)) and
                 (Pos(LowerCase(TargetSub), LowerCase(Arg)) > 0) then
              begin
                Arg := StringReplace(Arg, TargetSub, Repl, [rfReplaceAll, rfIgnoreCase]);
                MatchedLauncherRule := True;
                Break;
              end;
            end;
          end;
        end;
      finally
        if Assigned(LauncherIni) then
          LauncherIni.Free;
        LauncherList.Free;
      end;

      if not MatchedLauncherRule then
      begin
        ResolvedExe := ResolveRealGameExecutableEx(Arg, GetEnvironmentVariable('STEAM_COMPAT_INSTALL_PATH'),
          HeuristicRoot, InitialScore, BestScore);
        if (ResolvedExe <> '') and (ResolvedExe <> Arg) then
        begin
          Log('Heuristic executable detector redirected launcher ' + Arg +
              ' (score=' + IntToStr(InitialScore) + ') -> ' + ResolvedExe +
              ' (score=' + IntToStr(BestScore) + ', root=' + HeuristicRoot + ')');
          Arg := ResolvedExe;
        end;
      end;
      
      TargetExeName := ExtractFileName(Arg);
      GameDir := ExtractFilePath(Arg);
      Log('Resolved GameDir from argument: ' + GameDir + ' (exe: ' + TargetExeName + ')');
      Break;
    end;
  end;

  // 1b. If no .exe argument was found, check for native Linux game executables
  if TargetExeName = '' then
  begin
    // Check if there is a container delimiter '--' (e.g. Steam Linux Runtime)
    // If present (and not just index 1), start scanning from after the last '--'
    LastDoubleDash := 0;
    for i := 1 to ParamCount do
    begin
      if (ParamStr(i) = '--') and (i > 1) then
        LastDoubleDash := i;
    end;

    CandidateIdx := -1;
    if LastDoubleDash > 0 then
    begin
      for i := LastDoubleDash + 1 to ParamCount do
      begin
        Cand := ParamStr(i);
        if (Cand <> '') and (Cand[1] <> '-') and not IsKnownWrapper(ExtractFileName(Cand)) then
        begin
          CandidateIdx := i;
          Break;
        end;
      end;
    end;

    if CandidateIdx < 0 then
    begin
      for i := 1 to ParamCount do
      begin
        Cand := ParamStr(i);
        if (Cand <> '') and (Cand[1] <> '-') and not IsKnownWrapper(ExtractFileName(Cand)) then
        begin
          CandidateIdx := i;
          Break;
        end;
      end;
    end;

    if CandidateIdx > 0 then
    begin
      Arg := ParamStr(CandidateIdx);
      FullPath := Arg;
      if not FileExists(FullPath) and FileExists(IncludeTrailingPathDelimiter(GetCurrentDir) + Arg) then
        FullPath := IncludeTrailingPathDelimiter(GetCurrentDir) + Arg;

      if FileExists(FullPath) and not DirectoryExists(FullPath) then
      begin
        Ext := LowerCase(ExtractFileExt(FullPath));
        IsExecExt := (Ext = '.x86_64') or (Ext = '.x86') or (Ext = '.bin') or (Ext = '.sh');
        if IsElfBinary(FullPath) or IsExecExt or (fpAccess(PChar(FullPath), X_OK) = 0) then
        begin
          TargetExeName := ExtractFileName(FullPath);
          GameDir := ExtractFilePath(FullPath);
          if GameDir = '' then
            GameDir := GetCurrentDir;
          Log('Resolved native Linux GameDir from argument: ' + GameDir + ' (exe: ' + TargetExeName + ')');
          if Ext = '.sh' then
          begin
            NativeElfExeName := FindElfInDirectory(GameDir, 2);
            // Fall back to any ELF for statically linked binaries (no PT_INTERP)
            if NativeElfExeName = '' then
              NativeElfExeName := FindElfInDirectory(GameDir, 2, False);
            if NativeElfExeName <> '' then
              Log('Discovered primary ELF binary in game directory: ' + NativeElfExeName);
          end;
        end;
      end
      else
      begin
        TargetExeName := ExtractFileName(Arg);
        GameDir := ExtractFilePath(Arg);
        if GameDir = '' then
          GameDir := GetCurrentDir;
        Log('Resolved native Linux executable from argument name: ' + GameDir + ' (exe: ' + TargetExeName + ')');
      end;
    end;
  end;
  
  // 2. Check command line arguments for Lutris game run ID
  if GameDir = '' then
  begin
    for i := 1 to ParamCount do
    begin
      Arg := ParamStr(i);
      if Pos('lutris:rungameid/', Arg) = 1 then
      begin
        LutrisId := Copy(Arg, Length('lutris:rungameid/') + 1, MaxInt);
        Log('Detected Lutris game ID: ' + LutrisId);
        
        Cmd := 'lutris_id=' + LutrisId + '; slug=$(lutris --list-games --json 2>/dev/null | jq -r ".[] | select(.id == $lutris_id) | .slug"); [ -n "$slug" ] && config_file=$(find ~/.config/lutris/games/ -iname "${slug}-*.yml" | head -1); [ -n "$config_file" ] && grep -E "^\s*exe:" "$config_file" | sed "s/.*exe:[[:space:]]*//"';
        ExePath := GetCommandOutput(Cmd);
        if ExePath <> '' then
        begin
          TargetExeName := ExtractFileName(ExePath);
          GameDir := ExtractFilePath(ExePath);
          Log('Resolved Lutris GameDir: ' + GameDir + ' (exe: ' + TargetExeName + ')');
        end
        else
          Log('Failed to resolve Lutris slug or game configuration file');
        Break;
      end;
    end;
  end;
  
  // 3. Check STEAM_COMPAT_INSTALL_PATH fallback
  if GameDir = '' then
  begin
    GameDir := GetEnvironmentVariable('STEAM_COMPAT_INSTALL_PATH');
    if GameDir <> '' then
    begin
      if DirectoryExists(GameDir) then
        Log('Resolved GameDir from STEAM_COMPAT_INSTALL_PATH: ' + GameDir)
      else
      begin
        Log('Warning: STEAM_COMPAT_INSTALL_PATH directory does not exist: ' + GameDir + '. Discarding in favor of cached config.');
        GameDir := '';
      end;
    end;
  end;

  // 3b. Check cached TARGET_EXE from state cache / bgmod.conf
  if AUseCache then
    ApplyCachedTargetExe;

  // 4. Unreal Engine subfolder resolution
  AdjustUnrealGameDir;
end;

// ---------------------------------------------------------------------------
// Unified bgmod runtime game identity & profile resolution
// ---------------------------------------------------------------------------

const
  GAME_PROFILE_IDENTITY_FILE = 'goverlay-profile.conf'; // keep in sync with configkeys.pas

type
  TBgmodGameIndexEntry = record
    GameKey:       string;
    DisplayName:   string;
    Source:        string;
    LauncherId:    string;
    UmuId:         string;
    InstallPath:   string;
    RealPath:      string;
    IsFile:        Boolean;
    CustomEnabled: Boolean;
  end;
  TBgmodGameIndexArray = array of TBgmodGameIndexEntry;

function IsGenericUmuId(const AUmuId: string): Boolean;
var
  S: string;
begin
  S := LowerCase(Trim(AUmuId));
  Result := (S = '') or (S = '0') or (S = 'umu-0') or (S = 'umu-default') or (S = 'umu-none');
end;

function NormalizeProfilePath(const APath: string; AAsDir: Boolean): string;
var
  Buf: PChar;
  P: string;
begin
  Result := '';
  P := Trim(APath);
  if P = '' then Exit;
  P := ExpandFileName(P);
  if P <> PathDelim then
  begin
    Buf := realpath(PChar(ExcludeTrailingPathDelimiter(P)), nil);
    if Buf <> nil then
    begin
      P := StrPas(Buf);
      libc_free(Buf);
    end;
  end;
  if AAsDir then
    Result := IncludeTrailingPathDelimiter(P)
  else
    Result := ExcludeTrailingPathDelimiter(P);
end;

function SanitizeKeyForBgmod(const AName: string): string;
var
  i, NewLen: Integer;
  LastWasUnderscore: Boolean;
  Ch: Char;
begin
  Result := AName;
  for i := 1 to Length(Result) do
    if not (Result[i] in ['a'..'z', 'A'..'Z', '0'..'9', '_', '-', ' ', '.', '+', '(', ')', '[', ']']) then
      Result[i] := '_';

  LastWasUnderscore := False;
  NewLen := 0;
  for i := 1 to Length(Result) do
  begin
    Ch := Result[i];
    if Ch = '_' then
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
      Result[NewLen] := Ch;
      LastWasUnderscore := False;
    end;
  end;
  SetLength(Result, NewLen);
  Result := Trim(Result);
  if Result = '' then
    Result := 'game';
end;

procedure SplitTabFields(const ALine: string; AOut: TStringList);
var
  StartIdx, i: Integer;
begin
  AOut.Clear;
  StartIdx := 1;
  for i := 1 to Length(ALine) do
  begin
    if ALine[i] = #9 then
    begin
      AOut.Add(Copy(ALine, StartIdx, i - StartIdx));
      StartIdx := i + 1;
    end;
  end;
  AOut.Add(Copy(ALine, StartIdx, Length(ALine) - StartIdx + 1));
end;

function LoadGamesIndex(const AIndexPath: string): TBgmodGameIndexArray;
var
  Lines, Fields: TStringList;
  i: Integer;
  Line: string;
begin
  SetLength(Result, 0);
  if (AIndexPath = '') or not FileExists(AIndexPath) then Exit;
  Lines := TStringList.Create;
  Fields := TStringList.Create;
  try
    try
      Lines.LoadFromFile(AIndexPath);
      for i := 0 to Lines.Count - 1 do
      begin
        Line := Trim(Lines[i]);
        if (Line = '') or (Line[1] = '#') then Continue;
        SplitTabFields(Line, Fields);
        if Fields.Count < 9 then Continue;
        SetLength(Result, Length(Result) + 1);
        Result[High(Result)].GameKey := Fields[0];
        Result[High(Result)].DisplayName := Fields[1];
        Result[High(Result)].Source := Fields[2];
        Result[High(Result)].LauncherId := Fields[3];
        Result[High(Result)].UmuId := Fields[4];
        Result[High(Result)].InstallPath := Fields[5];
        Result[High(Result)].RealPath := Fields[6];
        Result[High(Result)].IsFile := Fields[7] = '1';
        Result[High(Result)].CustomEnabled := Fields[8] = '1';
      end;
    except
    end;
  finally
    Fields.Free;
    Lines.Free;
  end;
end;

function ReadSteamAcfGameName(const AAcfPath: string): string;
var
  Lines: TStringList;
  i, p1, p2: Integer;
  Line, LowerL: string;
begin
  Result := '';
  if not FileExists(AAcfPath) then Exit;
  Lines := TStringList.Create;
  try
    try
      Lines.LoadFromFile(AAcfPath);
      for i := 0 to Lines.Count - 1 do
      begin
        Line := Trim(Lines[i]);
        LowerL := LowerCase(Line);
        if Pos('"name"', LowerL) = 1 then
        begin
          Delete(Line, 1, 6);
          Line := Trim(Line);
          p1 := Pos('"', Line);
          if p1 > 0 then
          begin
            Delete(Line, 1, p1);
            p2 := Pos('"', Line);
            if p2 > 0 then
            begin
              Result := Trim(Copy(Line, 1, p2 - 1));
              Exit;
            end;
          end;
        end;
      end;
    except
    end;
  finally
    Lines.Free;
  end;
end;

function IsGenericSubdirOrLib(const AFolderName: string): Boolean;
const
  GENERIC_DIRS: array[0..19] of string = (
    'bin', 'x64', 'x86', 'win64', 'win32', 'binaries', 'shipping',
    'retail', 'game', 'client', 'linux', 'engine', 'data',
    'common', 'games', 'heroic', 'lutris', 'exe', 'system', 'program'
  );
var
  i: Integer;
  LowName: string;
begin
  LowName := LowerCase(Trim(AFolderName));
  if LowName = '' then Exit(True);
  for i := Low(GENERIC_DIRS) to High(GENERIC_DIRS) do
    if LowName = GENERIC_DIRS[i] then Exit(True);
  Result := False;
end;

function DeriveFallbackGameKey(const ASteamAppId, AGameDir, ATargetExe: string; out ADisplayName: string): string;
var
  NormDir, CommonMarker, SteamAppsDir, AcfName, HomeDir, CurDir, FolderName: string;
  p, Depth: Integer;
begin
  Result := 'global';
  ADisplayName := '';
  NormDir := ExcludeTrailingPathDelimiter(AGameDir);

  if (ASteamAppId <> '') and (NormDir <> '') then
  begin
    p := Pos('/steamapps/common/', LowerCase(NormDir));
    if p > 0 then
    begin
      SteamAppsDir := Copy(NormDir, 1, p + Length('/steamapps'));
      AcfName := ReadSteamAcfGameName(IncludeTrailingPathDelimiter(SteamAppsDir) + 'appmanifest_' + ASteamAppId + '.acf');
      if AcfName <> '' then
      begin
        ADisplayName := AcfName;
        Result := SanitizeKeyForBgmod(AcfName);
        Exit;
      end;
      CommonMarker := Copy(NormDir, p + Length('/steamapps/common/'), MaxInt);
      p := Pos(PathDelim, CommonMarker);
      if p > 0 then
        CommonMarker := Copy(CommonMarker, 1, p - 1);
      if CommonMarker <> '' then
      begin
        ADisplayName := CommonMarker;
        Result := SanitizeKeyForBgmod(CommonMarker);
        Exit;
      end;
    end;
  end;

  if NormDir <> '' then
  begin
    HomeDir := ExcludeTrailingPathDelimiter(NormalizeProfilePath(GetEnvironmentVariable('HOME'), False));
    CurDir := NormDir;
    Depth := 0;
    while (CurDir <> '') and (CurDir <> PathDelim) and (CurDir <> HomeDir) and (Depth < 5) do
    begin
      FolderName := ExtractFileName(CurDir);
      if (FolderName <> '') and not IsGenericSubdirOrLib(FolderName) then
      begin
        ADisplayName := FolderName;
        Result := SanitizeKeyForBgmod(FolderName);
        Exit;
      end;
      CurDir := ExcludeTrailingPathDelimiter(ExtractFilePath(CurDir));
      Inc(Depth);
    end;
  end;

  if ATargetExe <> '' then
  begin
    FolderName := ChangeFileExt(ExtractFileName(ATargetExe), '');
    if FolderName <> '' then
    begin
      ADisplayName := FolderName;
      Result := SanitizeKeyForBgmod(FolderName);
      Exit;
    end;
  end;
end;

function IsSystemFolderCandidate(const APath: string): Boolean;
const
  SYSTEM_FOLDERS: array[0..8] of string = (
    '/usr', '/usr/bin', '/usr/games', '/opt', '/bin', '/sbin', '/etc', '/var', '/tmp'
  );
var
  NormPath: string;
  i: Integer;
begin
  Result := False;
  NormPath := NormalizeProfilePath(APath, False);
  if NormPath = '' then Exit;
  for i := Low(SYSTEM_FOLDERS) to High(SYSTEM_FOLDERS) do
    if NormPath = SYSTEM_FOLDERS[i] then
      Exit(True);
end;

function MatchIndexByPath(const AIndex: TBgmodGameIndexArray; const AGameDir, AExePath: string;
  out ADisplayName, AMatchedPath: string): string;
var
  NormGameDir, NormExe, HomeDir, CandPath: string;
  i, Score, BestScore: Integer;
  CandIsDir: Boolean;
begin
  Result := '';
  ADisplayName := '';
  AMatchedPath := '';
  NormGameDir := NormalizeProfilePath(AGameDir, True);
  if NormGameDir = '' then Exit;
  NormExe := NormalizeProfilePath(AExePath, False);
  HomeDir := NormalizeProfilePath(GetEnvironmentVariable('HOME'), True);
  BestScore := 0;

  for i := 0 to High(AIndex) do
  begin
    CandPath := Trim(AIndex[i].RealPath);
    if CandPath = '' then
      CandPath := Trim(AIndex[i].InstallPath);
    if CandPath = '' then Continue;

    CandIsDir := not AIndex[i].IsFile;
    if CandIsDir then
    begin
      // Launcher shortcuts and stale entries may point at a system folder;
      // a prefix match there would assign an unrelated profile.
      if IsSystemFolderCandidate(CandPath) then Continue;
      CandPath := IncludeTrailingPathDelimiter(CandPath);
      if (CandPath = PathDelim) or (CandPath = HomeDir) then Continue;
      if Pos(CandPath, NormGameDir) = 1 then
      begin
        Score := Length(CandPath);
        if (Score > BestScore) or ((Score = BestScore) and (AnsiCompareText(AIndex[i].GameKey, Result) < 0)) then
        begin
          BestScore := Score;
          Result := AIndex[i].GameKey;
          ADisplayName := AIndex[i].DisplayName;
          AMatchedPath := CandPath;
        end;
      end;
    end
    else
    begin
      CandPath := ExcludeTrailingPathDelimiter(CandPath);
      if (NormExe <> '') and (CandPath = NormExe) then
      begin
        Score := Length(CandPath);
        if (Score > BestScore) or ((Score = BestScore) and (AnsiCompareText(AIndex[i].GameKey, Result) < 0)) then
        begin
          BestScore := Score;
          Result := AIndex[i].GameKey;
          ADisplayName := AIndex[i].DisplayName;
          AMatchedPath := CandPath;
        end;
      end;
    end;
  end;
end;

// Legacy fallback when games.index is missing or lacks an entry for an older profile
function FindLegacyProfileByPath(const AGameConfigRoot, AGameDir, AExePath: string; out AMatched: string): string;
var
  SR: TSearchRec;
  Names: TStringList;
  i, c, BestScore, Score: Integer;
  ProfDir, NormGameDir, NormExe, HomeDir, Cand, NormCand, BestName: string;
  Candidates: array[0..1] of string;
  Ini: TIniFile;
begin
  Result := '';
  AMatched := '';
  if (AGameConfigRoot = '') or not DirectoryExists(AGameConfigRoot) then Exit;
  NormGameDir := NormalizeProfilePath(AGameDir, True);
  if NormGameDir = '' then Exit;
  NormExe := NormalizeProfilePath(AExePath, False);
  HomeDir := NormalizeProfilePath(GetEnvironmentVariable('HOME'), True);
  BestScore := 0;
  BestName := '';

  Names := TStringList.Create;
  try
    if FindFirst(IncludeTrailingPathDelimiter(AGameConfigRoot) + '*', faDirectory, SR) = 0 then
    begin
      try
        repeat
          if (SR.Name = '.') or (SR.Name = '..') or ((SR.Attr and faDirectory) = 0) then Continue;
          if SameText(SR.Name, 'global') then Continue;
          Names.Add(SR.Name);
        until FindNext(SR) <> 0;
      finally
        FindClose(SR);
      end;
    end;
    Names.Sort;

    for i := 0 to Names.Count - 1 do
    begin
      ProfDir := IncludeTrailingPathDelimiter(AGameConfigRoot) + Names[i] + PathDelim;
      if not FileExists(ProfDir + 'bgmod.conf') then Continue;

      Candidates[0] := '';
      Candidates[1] := '';
      try
        if FileExists(ProfDir + GAME_PROFILE_IDENTITY_FILE) then
        begin
          Ini := TIniFile.Create(ProfDir + GAME_PROFILE_IDENTITY_FILE);
          try
            if Trim(Ini.ReadString('Profile', 'ENABLED', '0')) <> '1' then
              Continue;
            Candidates[0] := Ini.ReadString('Profile', 'GAME_PATH', '');
          finally
            Ini.Free;
          end;
        end;
        Ini := TIniFile.Create(ProfDir + 'bgmod.conf');
        try
          Candidates[1] := Ini.ReadString('Config', 'GAME_DIR', '');
        finally
          Ini.Free;
        end;
      except
      end;

      for c := Low(Candidates) to High(Candidates) do
      begin
        Cand := Trim(Candidates[c]);
        if Cand = '' then Continue;
        Score := 0;
        if DirectoryExists(Cand) then
        begin
          NormCand := NormalizeProfilePath(Cand, True);
          if (NormCand = PathDelim) or (NormCand = HomeDir) then Continue;
          if Pos(NormCand, NormGameDir) = 1 then
            Score := Length(NormCand);
        end
        else
        begin
          NormCand := NormalizeProfilePath(Cand, False);
          if (NormExe <> '') and (NormCand = NormExe) then
            Score := Length(NormCand);
        end;

        if Score > BestScore then
        begin
          BestScore := Score;
          BestName := Names[i];
          Result := Names[i];
          AMatched := Cand;
        end;
      end;
    end;
  finally
    Names.Free;
  end;
end;

function IsCustomProfileActiveForGame(const AProfileDir: string): Boolean;
var
  Ini: TIniFile;
begin
  Result := False;
  if not FileExists(IncludeTrailingPathDelimiter(AProfileDir) + 'bgmod.conf') then Exit;
  if FileExists(IncludeTrailingPathDelimiter(AProfileDir) + GAME_PROFILE_IDENTITY_FILE) then
  begin
    try
      Ini := TIniFile.Create(IncludeTrailingPathDelimiter(AProfileDir) + GAME_PROFILE_IDENTITY_FILE);
      try
        Result := Trim(Ini.ReadString('Profile', 'ENABLED', '0')) = '1';
      finally
        Ini.Free;
      end;
    except
      Result := False;
    end;
    Exit;
  end;
  // Legacy profile without goverlay-profile.conf: active if it has cached GAME_DIR
  try
    Ini := TIniFile.Create(IncludeTrailingPathDelimiter(AProfileDir) + 'bgmod.conf');
    try
      Result := Trim(Ini.ReadString('Config', 'GAME_DIR', '')) <> '';
    finally
      Ini.Free;
    end;
  except
    Result := False;
  end;
end;

function IsDefaultGlobalLogFolder(const AFolder, ABaseDataDir: string): Boolean;
var
  NormFolder, NormBase: string;
begin
  NormFolder := ExcludeTrailingPathDelimiter(Trim(AFolder));
  NormBase := ExcludeTrailingPathDelimiter(Trim(ABaseDataDir));
  Result := (NormFolder = '') or
            SameText(NormFolder, NormBase) or
            SameText(NormFolder, NormBase + '/logs') or
            SameText(NormFolder, NormBase + '/logs/global');
end;

procedure RedirectGlobalMangoHudConfig(const ASrcConf, ADestConf, ATargetLogDir, ABaseDataDir: string);
var
  Lines: TStringList;
  i: Integer;
  HasOutputFolder: Boolean;
  LineTrim, Val: string;
begin
  if not FileExists(ASrcConf) then Exit;
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(ASrcConf);
    HasOutputFolder := False;
    for i := 0 to Lines.Count - 1 do
    begin
      LineTrim := Trim(Lines[i]);
      if Pos('output_folder=', LowerCase(LineTrim)) = 1 then
      begin
        HasOutputFolder := True;
        Val := Copy(LineTrim, Length('output_folder=') + 1, MaxInt);
        if IsDefaultGlobalLogFolder(Val, ABaseDataDir) then
          Lines[i] := 'output_folder=' + ATargetLogDir;
      end;
    end;
    if not HasOutputFolder then
      Lines.Add('output_folder=' + ATargetLogDir);
    ForceDirectories(ExtractFilePath(ADestConf));
    Lines.SaveToFile(ADestConf);
  finally
    Lines.Free;
  end;
end;

function FindGameArgInsertPos(AStart: Integer): Integer;
var
  i: Integer;
  Param: string;
begin
  Result := AStart;
  for i := AStart to ParamCount do
  begin
    Param := ParamStr(i);
    if (Param <> '') and (Param[1] <> '-') and (LowerCase(ExtractFileExt(Param)) = '.exe') then
    begin
      Result := i;
      Exit;
    end;
  end;
end;

function FindSplashBinary(const ABgmodPath, ASourceDir: string): string;
var
  DataHome, HomeDir: string;
  Candidates: array[0..13] of string;
  idx: Integer;
begin
  Result := '';
  DataHome := GetGOverlayBaseDataPath(ABgmodPath);
  HomeDir := GetEnvironmentVariable('HOME');
  if HomeDir = '' then HomeDir := GetUserDir;

  Candidates[0] := IncludeTrailingPathDelimiter(ABgmodPath) + 'bgmod-splash';
  Candidates[1] := IncludeTrailingPathDelimiter(ASourceDir) + 'bgmod-splash';
  Candidates[2] := IncludeTrailingPathDelimiter(DataHome) + 'bgmod/bgmod-splash';
  Candidates[3] := IncludeTrailingPathDelimiter(DataHome) + 'gameconfig/global/bgmod-splash';
  Candidates[4] := '/usr/libexec/goverlay/bgmod-splash';
  Candidates[5] := '/usr/libexec/bgmod-splash';
  Candidates[6] := '/usr/local/libexec/goverlay/bgmod-splash';
  Candidates[7] := '/app/bin/bgmod-splash';
  Candidates[8] := '/app/libexec/goverlay/bgmod-splash';
  Candidates[9] := '/usr/bin/bgmod-splash';
  Candidates[10] := '/var/lib/flatpak/app/io.github.benjamimgois.goverlay/current/active/files/bin/bgmod-splash';
  Candidates[11] := '/var/lib/flatpak/app/io.github.benjamimgois.goverlay/current/active/files/libexec/goverlay/bgmod-splash';
  Candidates[12] := IncludeTrailingPathDelimiter(HomeDir) + '.local/share/flatpak/app/io.github.benjamimgois.goverlay/current/active/files/bin/bgmod-splash';
  Candidates[13] := IncludeTrailingPathDelimiter(HomeDir) + '.local/share/flatpak/app/io.github.benjamimgois.goverlay/current/active/files/libexec/goverlay/bgmod-splash';

  for idx := 0 to High(Candidates) do
  begin
    if (Candidates[idx] <> '') and FileExists(Candidates[idx]) and (fpAccess(PChar(Candidates[idx]), X_OK) = 0) then
      Exit(Candidates[idx]);
  end;

  Result := FileSearch('bgmod-splash', GetEnvironmentVariable('PATH'));
end;

function FindMasterBGModDir(const ARunningDir: string): string;
var
  DataHome, CleanRunningDir, HomeDir, FlatpakMaster: string;
  Candidates: array[0..13] of string;
  idx: Integer;
  CandDir: string;
begin
  Result := '';
  CleanRunningDir := '';
  if ARunningDir <> '' then
    CleanRunningDir := IncludeTrailingPathDelimiter(ARunningDir);

  HomeDir := GetEnvironmentVariable('HOME');
  if HomeDir = '' then HomeDir := GetUserDir;

  DataHome := GetEnvironmentVariable('HOST_XDG_DATA_HOME');
  if DataHome = '' then
    DataHome := GetEnvironmentVariable('XDG_DATA_HOME');
  if DataHome = '' then
    DataHome := IncludeTrailingPathDelimiter(HomeDir) + '.local/share';

  // If running from a Flatpak game profile, prioritize the sandboxed Flatpak template directory
  if (ARunningDir <> '') and (Pos('io.github.benjamimgois.goverlay', ARunningDir) > 0) then
  begin
    FlatpakMaster := IncludeTrailingPathDelimiter(GetGOverlayBaseDataPath(ARunningDir)) + 'bgmod/';
    if FileExists(FlatpakMaster + 'bgmod') and ((CleanRunningDir = '') or (ExpandFileName(FlatpakMaster) <> ExpandFileName(CleanRunningDir))) then
    begin
      Result := FlatpakMaster;
      Exit;
    end;
  end;

  // 1. System packages
  Candidates[0] := '/usr/libexec/goverlay/';
  Candidates[1] := '/usr/local/libexec/goverlay/';
  Candidates[2] := '/usr/lib/goverlay/';
  Candidates[3] := '/usr/local/lib/goverlay/';
  Candidates[4] := '/usr/libexec/';
  Candidates[5] := '/usr/local/libexec/';

  // 2. Flatpak system & user host paths
  Candidates[6] := '/var/lib/flatpak/app/io.github.benjamimgois.goverlay/current/active/files/bin/';
  Candidates[7] := '/var/lib/flatpak/app/io.github.benjamimgois.goverlay/current/active/files/libexec/goverlay/';
  Candidates[8] := '/var/lib/flatpak/app/io.github.benjamimgois.goverlay/current/active/files/lib/goverlay/';
  Candidates[9] := IncludeTrailingPathDelimiter(HomeDir) + '.local/share/flatpak/app/io.github.benjamimgois.goverlay/current/active/files/bin/';
  Candidates[10] := IncludeTrailingPathDelimiter(HomeDir) + '.local/share/flatpak/app/io.github.benjamimgois.goverlay/current/active/files/libexec/goverlay/';
  Candidates[11] := IncludeTrailingPathDelimiter(HomeDir) + '.local/share/flatpak/app/io.github.benjamimgois.goverlay/current/active/files/lib/goverlay/';

  // 3. User template cache
  Candidates[12] := IncludeTrailingPathDelimiter(DataHome) + 'goverlay/bgmod/';

  // 4. AppImage / Development
  if GetEnvironmentVariable('APPDIR') <> '' then
    Candidates[13] := IncludeTrailingPathDelimiter(GetEnvironmentVariable('APPDIR')) + 'lib/'
  else
    Candidates[13] := '';

  for idx := 0 to High(Candidates) do
  begin
    CandDir := Candidates[idx];
    if (CandDir <> '') and FileExists(CandDir + 'bgmod') then
    begin
      if (CleanRunningDir = '') or (ExpandFileName(CandDir) <> ExpandFileName(CleanRunningDir)) then
      begin
        Result := CandDir;
        Exit;
      end;
    end;
  end;
end;

function CheckBGModNeedsUpdate(const ARunningBgmod, AMasterBgmod: string): Boolean;
var
  RunningStat, MasterStat: Stat;
begin
  Result := False;
  if (ARunningBgmod = '') or (AMasterBgmod = '') then Exit;
  if not FileExists(ARunningBgmod) or not FileExists(AMasterBgmod) then Exit;
  if ExpandFileName(ARunningBgmod) = ExpandFileName(AMasterBgmod) then Exit;

  if (fpStat(PChar(ARunningBgmod), RunningStat) = 0) and (fpStat(PChar(AMasterBgmod), MasterStat) = 0) then
  begin
    // Same device and inode indicates the same physical file (e.g. hardlink)
    if (RunningStat.st_dev = MasterStat.st_dev) and (RunningStat.st_ino = MasterStat.st_ino) then
      Exit(False);

    // If master is newer or differing in size, an update is needed
    if (MasterStat.st_mtime > RunningStat.st_mtime) or (MasterStat.st_size <> RunningStat.st_size) then
      Result := True;
  end;
end;

function PerformAtomicBinaryUpdate(const ASrcFile, ADstFile: string): Boolean;
var
  TmpFile: string;
begin
  Result := False;
  if not FileExists(ASrcFile) then Exit;

  TmpFile := ADstFile + '.tmp.' + IntToStr(fpGetPid);
  if FileExists(TmpFile) then
    fpUnlink(PChar(TmpFile));

  if CopyFile(ASrcFile, TmpFile) then
  begin
    fpChmod(PChar(TmpFile), &755);
    if fpRename(PChar(TmpFile), PChar(ADstFile)) = 0 then
      Result := True
    else
      fpUnlink(PChar(TmpFile));
  end;
end;

function PerformWrapperSelfUpdate(const ARunningDir, AMasterDir: string): Boolean;
var
  CleanRunningDir, CleanMasterDir: string;
  BgmodUpdated: Boolean;
begin
  Result := False;
  CleanRunningDir := IncludeTrailingPathDelimiter(ARunningDir);
  CleanMasterDir := IncludeTrailingPathDelimiter(AMasterDir);

  BgmodUpdated := PerformAtomicBinaryUpdate(CleanMasterDir + 'bgmod', CleanRunningDir + 'bgmod');

  if FileExists(CleanMasterDir + 'bgmod-uninstaller') then
    PerformAtomicBinaryUpdate(CleanMasterDir + 'bgmod-uninstaller', CleanRunningDir + 'bgmod-uninstaller');

  if FileExists(CleanMasterDir + 'bgmod-splash') then
    PerformAtomicBinaryUpdate(CleanMasterDir + 'bgmod-splash', CleanRunningDir + 'bgmod-splash');

  fpUnlink(PChar(CleanRunningDir + 'fgmod'));
  fpSymlink(PChar('bgmod'), PChar(CleanRunningDir + 'fgmod'));

  Result := BgmodUpdated;
end;

procedure SpawnLaunchSplashAsync(
  const ASplashExe: string;
  const AGameTitle: string;
  AItems: TStringList;
  AEnvp: PPChar;
  const AUseFlatpak: Boolean = False;
  const AFlatpakBin: string = '';
  const AUseFlatpakSpawn: Boolean = False
);
var
  SplashArgsList: TStringList;
  SplashArgs: array of PChar;
  SanitizedEnv: array of PChar;
  EnvPtr: PPChar;
  EnvStr: string;
  EnvCount, idx: Integer;
  ForkPid: TPid;
  Status: cint;
  DevNull: cint;
begin
  if (AItems = nil) or (AItems.Count = 0) then Exit;
  if (not AUseFlatpak) and (ASplashExe = '') then Exit;
  if (GetEnvironmentVariable('DISPLAY') = '') and (GetEnvironmentVariable('WAYLAND_DISPLAY') = '') then Exit;

  SplashArgsList := TStringList.Create;
  try
    if AUseFlatpak then
    begin
      if AUseFlatpakSpawn then
      begin
        SplashArgsList.Add('flatpak-spawn');
        SplashArgsList.Add('--host');
        SplashArgsList.Add('flatpak');
      end
      else
        SplashArgsList.Add(AFlatpakBin);
      SplashArgsList.Add('run');
      SplashArgsList.Add('--command=sh');
      SplashArgsList.Add('io.github.benjamimgois.goverlay');
      SplashArgsList.Add('-c');
      SplashArgsList.Add(
        'export QT_PLUGIN_PATH=/app/plugins; ' +
        'bin="$1"; shift; ' +
        'for c in /app/bin/bgmod-splash /app/libexec/bgmod-splash /app/libexec/goverlay/bgmod-splash "$bin"; do ' +
        '  [ -x "$c" ] && exec "$c" "$@"; ' +
        'done; ' +
        'exit 127'
      );
      SplashArgsList.Add('_');
      SplashArgsList.Add(ASplashExe);
    end
    else
      SplashArgsList.Add(ASplashExe);

    if AGameTitle <> '' then
      SplashArgsList.Add('--game=' + AGameTitle);

    for idx := 0 to AItems.Count - 1 do
      SplashArgsList.Add('--item=' + AItems[idx]);

    SplashArgsList.Add('--duration=2500');

    SetLength(SplashArgs, SplashArgsList.Count + 1);
    for idx := 0 to SplashArgsList.Count - 1 do
      SplashArgs[idx] := PChar(SplashArgsList[idx]);
    SplashArgs[SplashArgsList.Count] := nil;

    // Strip Steam's LD_LIBRARY_PATH / LD_PRELOAD so splash/flatpak uses host/runtime libs cleanly
    EnvCount := 0;
    EnvPtr := AEnvp;
    if EnvPtr <> nil then
    begin
      while EnvPtr^ <> nil do
      begin
        EnvStr := StrPas(EnvPtr^);
        if (Pos('LD_LIBRARY_PATH=', EnvStr) <> 1) and
           (Pos('LD_PRELOAD=', EnvStr) <> 1) then
        begin
          Inc(EnvCount);
          SetLength(SanitizedEnv, EnvCount);
          SanitizedEnv[EnvCount - 1] := EnvPtr^;
        end;
        Inc(EnvPtr);
      end;
    end;
    SetLength(SanitizedEnv, EnvCount + 1);
    SanitizedEnv[EnvCount] := nil;

    ForkPid := fpFork;
    if ForkPid = 0 then
    begin
      // Detached grandchild creation so grandchild is reparented to init (PID 1)
      if fpFork = 0 then
      begin
        DevNull := fpOpen('/dev/null', O_RDWR);
        if DevNull >= 0 then
        begin
          fpDup2(DevNull, 0);
          fpDup2(DevNull, 1);
          fpDup2(DevNull, 2);
          fpClose(DevNull);
        end;
        execvpe(SplashArgs[0], @SplashArgs[0], @SanitizedEnv[0]);
        fpExit(0);
      end;
      fpExit(0);
    end
    else if ForkPid > 0 then
    begin
      // Parent: wait for immediate child to reap it instantly
      Status := 0;
      fpWaitPid(ForkPid, Status, 0);
    end;
  finally
    SplashArgsList.Free;
  end;
end;

procedure RunLaunchHookCommands(const APhaseName: string; ACommands, AOrigEnv: TStrings; ATimeoutSec: Integer = 15);
var
  i, DevNullFd, SelRes: Integer;
  Cmd, LineBuf, OutLine: string;
  PipeFds: array[0..1] of cint;
  ChildPid, WaitRes: TPid;
  Status: cint;
  OrigEnvArgs: array of PChar;
  ShArgs: array[0..3] of PChar;
  Fds: TFDSet;
  Tv: TTimeVal;
  StartTick, KillTick: QWord;
  TimedOut, ChildDone: Boolean;
  Buf: array[0..1023] of Char;
  N, k: LongInt;

  // AStr is usually the caller's OutLine passed as const (no extra reference),
  // so the complete line must go to its own variable: assigning OutLine here
  // would free the string that is still being iterated.
  procedure FlushHookLines(const AStr: string; AForceFlush: Boolean);
  var
    idx: Integer;
    HookLine: string;
  begin
    for idx := 1 to Length(AStr) do
    begin
      if AStr[idx] = #10 then
      begin
        HookLine := TrimRight(LineBuf);
        LineBuf := '';
        if HookLine <> '' then
          Log('[' + APhaseName + '] ' + HookLine);
      end
      else if AStr[idx] <> #13 then
        LineBuf := LineBuf + AStr[idx];
    end;
    if AForceFlush and (TrimRight(LineBuf) <> '') then
    begin
      Log('[' + APhaseName + '] ' + TrimRight(LineBuf));
      LineBuf := '';
    end;
  end;

begin
  if (not Assigned(ACommands)) or (ACommands.Count = 0) then Exit;

  if TryStrToInt(GetEnvironmentVariable('BGMOD_HOOK_TIMEOUT'), k) and (k > 0) then
    ATimeoutSec := k;

  SetLength(OrigEnvArgs, AOrigEnv.Count + 1);
  for i := 0 to AOrigEnv.Count - 1 do
    OrigEnvArgs[i] := PChar(AOrigEnv[i]);
  OrigEnvArgs[AOrigEnv.Count] := nil;

  for i := 0 to ACommands.Count - 1 do
  begin
    Cmd := Trim(ACommands[i]);
    if Cmd = '' then Continue;
    Log('[' + APhaseName + '] Running: ' + Cmd);

    PipeFds[0] := -1;
    PipeFds[1] := -1;
    if fpPipe(PipeFds) <> 0 then
    begin
      Log('[' + APhaseName + '] Warning: failed to create output pipe for command: ' + Cmd);
      Continue;
    end;

    ChildPid := fpFork;
    if ChildPid = 0 then
    begin
      setpgid(0, 0);
      fpClose(PipeFds[0]);
      DevNullFd := fpOpen('/dev/null', O_RDONLY, 0);
      if DevNullFd >= 0 then
      begin
        fpDup2(DevNullFd, 0);
        if DevNullFd > 2 then fpClose(DevNullFd);
      end;
      fpDup2(PipeFds[1], 1);
      fpDup2(PipeFds[1], 2);
      if PipeFds[1] > 2 then fpClose(PipeFds[1]);

      ShArgs[0] := '/bin/sh';
      ShArgs[1] := '-c';
      ShArgs[2] := PChar(Cmd);
      ShArgs[3] := nil;
      execvpe('/bin/sh', @ShArgs[0], @OrigEnvArgs[0]);
      fpExit(127);
    end
    else if ChildPid > 0 then
    begin
      fpClose(PipeFds[1]);
      PipeFds[1] := -1;
      LineBuf := '';
      StartTick := GetTickCount64;
      TimedOut := False;
      ChildDone := False;
      Status := 0;

      while not ChildDone do
      begin
        fpFD_ZERO(Fds);
        fpFD_SET(PipeFds[0], Fds);
        Tv.tv_sec := 0;
        Tv.tv_usec := 25000;
        SelRes := fpSelect(PipeFds[0] + 1, @Fds, nil, nil, @Tv);
        if SelRes > 0 then
        begin
          N := fpRead(PipeFds[0], @Buf, SizeOf(Buf));
          if N > 0 then
          begin
            OutLine := '';
            SetString(OutLine, PChar(@Buf[0]), N);
            FlushHookLines(OutLine, False);
          end;
        end;

        WaitRes := fpWaitPid(ChildPid, Status, WNOHANG);
        if WaitRes = ChildPid then
        begin
          ChildDone := True;
        end
        else if (WaitRes < 0) and (fpGetErrno <> ESysEINTR) then
        begin
          ChildDone := True;
        end
        else if (ATimeoutSec > 0) and (GetTickCount64 - StartTick >= QWord(ATimeoutSec) * 1000) then
        begin
          TimedOut := True;
          Log('[' + APhaseName + '] Warning: Command timed out after ' + IntToStr(ATimeoutSec) + 's, terminating: ' + Cmd);
          fpKill(-ChildPid, SIGTERM);
          KillTick := GetTickCount64;
          while GetTickCount64 - KillTick < 500 do
          begin
            WaitRes := fpWaitPid(ChildPid, Status, WNOHANG);
            if WaitRes = ChildPid then
            begin
              ChildDone := True;
              Break;
            end;
            Sleep(25);
          end;
          if not ChildDone then
          begin
            fpKill(-ChildPid, SIGKILL);
            while fpWaitPid(ChildPid, Status, 0) < 0 do
              if fpGetErrno <> ESysEINTR then Break;
            ChildDone := True;
          end;
        end;
      end;

      // Drain any remaining buffered output from the pipe
      while True do
      begin
        fpFD_ZERO(Fds);
        fpFD_SET(PipeFds[0], Fds);
        Tv.tv_sec := 0;
        Tv.tv_usec := 0;
        if fpSelect(PipeFds[0] + 1, @Fds, nil, nil, @Tv) <= 0 then Break;
        N := fpRead(PipeFds[0], @Buf, SizeOf(Buf));
        if N <= 0 then Break;
        OutLine := '';
        SetString(OutLine, PChar(@Buf[0]), N);
        FlushHookLines(OutLine, False);
      end;
      FlushHookLines('', True);
      fpClose(PipeFds[0]);

      if not TimedOut then
      begin
        if wIfExited(Status) then
        begin
          k := wExitStatus(Status);
          if k = 0 then
            Log('[' + APhaseName + '] Completed (exit code 0): ' + Cmd)
          else
            Log('[' + APhaseName + '] Warning: Exited with code ' + IntToStr(k) + ': ' + Cmd);
        end
        else if wIfSignaled(Status) then
          Log('[' + APhaseName + '] Warning: Terminated by signal ' + IntToStr(wTermSig(Status)) + ': ' + Cmd);
      end;
    end
    else
    begin
      fpClose(PipeFds[0]);
      fpClose(PipeFds[1]);
      Log('[' + APhaseName + '] Warning: fpFork failed for command: ' + Cmd);
    end;
  end;
end;

var
  DllBase, CurrentOverrides, NewOverrides, TempStr, GlobalBgmodPath, OptiBaseDir: string;
  TomlPath, LsfgDllPath, LsfgFlow, LsfgPerf, LsfgHdr, LsfgLegacy, LsfgPacing, LsfgPerfStr, LsfgHdrStr, LsfgLegacyStr, InterpolationMethod, LsfgGpu: string;
  LsfgOverridePresent, LsfgPreserveSwapchain, LsfgOverridePresentStr, LsfgPreserveSwapchainStr: string;
  MakoScalingEnabled, MakoScalingMethod, MakoScalingFactor, MakoScalingSharpness, MakoScalingSs: string;
  MakoAdaptive, MakoTargetFps, MakoAdaptiveMaxMult, MakoSteady2xCap, MakoAllowFp16: string;
  MakoBaseFpsCap, MakoRefreshThreshold, MakoFgLive, MakoUltraPerf: string;
  MakoFgProvisioned, MakoFgModel, MakoFgMode, MakoHdrQuality, MakoAntiLag: string;
  MakoOverlay, MakoOverlayStyle, MakoOverlayPos, MakoOverlayBarPos, MakoOverlaySize, MakoOverlayOpacity: string;
  MakoMailboxCompat, MakoSwapchainCompat, MakoGpuHeadroom, MakoHdrExposure: string;
  DxvkExisting, DxvkAntiLag, Vkd3dExisting, WineChildHackExisting: string;
  MakoDisableSteamOverlay, MakoOrigLayers, MakoStrippedLayers, MakoOrigPreload, MakoStrippedPreload: string;
  MakoEnvHome, MakoEnvXdgData, MakoPrivateLayerDir, MakoSpatialDir, MakoLayerPath: string;
  MakoGamescopeWayland, MakoWaylandDisplay, MakoVrrBin, MakoVrrToken: string;
  HasOtherGoverlayVkLayers: Boolean;
  MakoVrrProc: TProcess;
  AfmfPerfMode, AfmfSearchMode, AfmfFastMotion, AfmfPacing, AfmfGovernor, AfmfPresentMode: string;
  AfmfMultiplier, AfmfExtraImages: string;
  AfmfMinFps, AfmfHudDetect, AfmfGamescope, AfmfDirectIngest, AfmfDirectOutput, AfmfAsync: string;
  AfmfStaticSad, AfmfLog, AfmfProfile: string;
  VkNemuIdleFps, VkNemuTimeout, VkNemuUnfocused, VkNemuInput, VkNemuDelay: string;
  ProfileName, CurProfile: string;
  HasNonPreviewProfile, InProfileSection: Boolean;
  LsfgMult, AfmfMultInt: Integer;
  TomlLines: TStringList;
  GOverlayMangoHud, GOverlayVkBasalt, GOverlayVkPost, GOverlayVkSumi, GOverlayVkNemu, GOverlayOptiscaler, GOverlayTweaks, GOverlayLossless, PreserveIni, UnmanagedIni: Boolean;
  GOverlayMangoHudBackend: string;
  PreloadVal: string;
  InstalledUpscaler: Integer;
  Ini: TIniFile;
  EnvList, EnvStrings, OrigEnvStrings, ActiveArgsList, ArgsConfigList: TStringList;
  ActiveWrappersList, ActiveWrapperTokens, PreLaunchList, PostLaunchList, RawSecList, TempTokens: TStringList;
  HookCmd: string;
  HookEnabled: Boolean;
  BackupsDir: string;
  IsPerGameProfile: Boolean;
  i, j, p, StartArgIdx, EnvCount: Integer;
  InsertAfter, ArgBase: Integer;
  NextArgIsSensitive: Boolean;
  Key, Val, Line: string;
  ReshadeDllBase, TargetReShadeDll, ReShadeDataDir, ReShadeSrcDll, ReShadeBinName: string;
  ReShadeShadersDir, WineShaders, WineTextures, AltWineShaders, AltWineTextures, EffectPaths, TexturePaths, OverlayKey, AltShadersDir: string;
  ReShadeIniFile, PrevReshadeProxy, VarsFile, PrevUpscalerProxy: string;
  ReShadeHeldDllName: Boolean;
  GlobalReShadeIni, GameReShadeIni, OptiIni: TIniFile;
  EnvArgs: array of PChar;
  Args: array of PChar;
  ArgsStrings: array of string;
  MakoCentralLogFile: string;
  LsfgCentralLogFile: string;
  OptiCentralLogFile, InternalOptiLogPath: string;
  DlssCentralLogFile: string;
  DlssNrCentralLogFile: string;
  DlssNrModelsDir: string;
  DlssNr32Dir, DlssNrChannelDir: string;
  DlssNrDx9Route, DlssNrDx9Active: Boolean;
  DlssNrDx9Api: TDetectedGraphicsApi;
  WineD3DConfig: string;
  Int4LayerDir: string;
  VkLayerPath: string;
  FlatpakVulkanDir: string;
  VkInstanceLayers: string;
  MangoCentralLogFile: string;
  SumiCentralLogFile: string;
  BasaltCentralLogFile: string;
  ReShadeCentralLogFile: string;
  HelixSRCentralLogFile: string;
  AfmfCentralLogFile: string;
  HasAnyToolLogging: Boolean;
  ShowLaunchSplash, HasSplashSetting: Boolean;
  RawSplashVal, GlobalConfPath: string;
  GlobalSplashIni: TIniFile;
  IsNrIni: Boolean;
  ShouldApplyDlssNrOptiKeys: Boolean;
  AgeOptiConfig, AgeOptiGame: TDateTime;
  GameOptiIni, ConfigOptiIni: string;
  SplashExe, SplashGameTitle: string;
  SplashItems: TStringList;
  PipeFds: array[0..1] of cint;
  LoggerPid, GamePid: TPid;
  GameStatus, LoggerStatus: cint;
  OrigStderr: cint;
  k: Integer;
  MasterDir: string;
  ReExecArgs: array of PChar;
  ReExecStrs: array of string;
  IsUnifiedLaunch, RuntimeProfileOn, GameDirResolved: Boolean;
  GameConfigRoot, IdentityReason, SteamIdVal, SteamIdSource, HeroicIdVal, UmuIdVal, MatchedPath, CustomOverrideDir: string;
  ArgAppIdVal, FallbackArgAppId, SteamGameIdRaw, SteamGameIdShortcutVal, SteamGameIdPlainVal, EnvSteamAppId, EnvCompatAppId: string;
  GamesIndex: TBgmodGameIndexArray;
  IdxPos: Integer;
  GameId64: QWord;
  HasGameModeConfig, HasWineDetectDisable: Boolean;
  RedirectedMangoPath: string;


{$if defined(CPUAARCH64) and defined(LINUX)}
procedure Dummy_libc_csu_init; cdecl; public name '__libc_csu_init';
begin
end;

procedure Dummy_libc_csu_fini; cdecl; public name '__libc_csu_fini';
begin
end;
{$endif}

begin
  try
  FpSignal(SIGTERM, SignalHandler(@SupervisorSigHandler));
  FpSignal(SIGINT, SignalHandler(@SupervisorSigHandler));
  FpSignal(SIGHUP, SignalHandler(@SupervisorSigHandler));

  OrigEnvStrings := TStringList.Create;
  EnvCount := 0;
  while envp[EnvCount] <> nil do
  begin
    OrigEnvStrings.Add(StrPas(envp[EnvCount]));
    Inc(EnvCount);
  end;
  RestoreTimezoneEnv(OrigEnvStrings);

  BgmodPath := ExtractFilePath(ParamStr(0));
  ProfileDir := BgmodPath;
  GameKey := '';
  GameDisplayName := '';
  BaseDataDir := GetGOverlayBaseDataPath(BgmodPath);
  StateDir := '';
  LegacyBackupsDir := '';
  IsUnifiedLaunch := False;
  IsPerGameProfile := False;
  GameConfigRoot := '';

  // Resolve central GOverlay log path (deferred in unified mode until Phase 1
  // resolves GameKey, so early logs are buffered in RAM and never split).
  CentralLogDir := '';
  CentralLogFile := '';
  if BgmodPath <> '' then
  begin
    TempStr := ExcludeTrailingPathDelimiter(BgmodPath);
    GameProfileName := ExtractFileName(TempStr); // GameName, 'global', or 'bgmod'
    Key := GameProfileName;
    Val := ExtractFilePath(TempStr); // Parent folder path (e.g. gameconfig/ or goverlay/)
    Line := ExtractFileName(ExcludeTrailingPathDelimiter(Val)); // 'gameconfig' or 'goverlay'

    IsUnifiedLaunch := (LowerCase(GameProfileName) = 'bgmod') or
                       ((LowerCase(GameProfileName) = 'global') and (LowerCase(Line) = 'gameconfig'));

    if IsUnifiedLaunch then
    begin
      if LowerCase(GameProfileName) = 'bgmod' then
      begin
        GameConfigRoot := IncludeTrailingPathDelimiter(BaseDataDir) + 'gameconfig' + PathDelim;
        ConfigDir := IncludeTrailingPathDelimiter(GameConfigRoot) + 'global' + PathDelim;
      end
      else
      begin
        GameConfigRoot := IncludeTrailingPathDelimiter(Val);
        ConfigDir := BgmodPath;
      end;
      ProfileDir := ConfigDir;
      if FileExists(ConfigDir + 'OptiScaler.dll') then
        SourceDir := ConfigDir
      else
        SourceDir := BgmodPath;
    end
    else
    begin
      ConfigDir := BgmodPath;
      ProfileDir := BgmodPath;
      SourceDir := GetGlobalBGModPath(BgmodPath);
      if SourceDir = '' then
        SourceDir := BgmodPath;

      IsPerGameProfile := (LowerCase(Line) = 'gameconfig') and (LowerCase(GameProfileName) <> 'bgmod') and (LowerCase(GameProfileName) <> 'global');
      if IsPerGameProfile then
      begin
        GameKey := GameProfileName;
        BackupsDir := IncludeTrailingPathDelimiter(BaseDataDir) + 'backups' + PathDelim + GameKey + PathDelim;
        LegacyBackupsDir := ConfigDir + 'backups' + PathDelim;
        StateDir := IncludeTrailingPathDelimiter(BaseDataDir) + 'state' + PathDelim + GameKey + PathDelim;
      end
      else
        BackupsDir := ConfigDir + 'backups' + PathDelim;

      if Val <> '' then
      begin
        CurrentOverrides := ExtractFilePath(ExcludeTrailingPathDelimiter(Val));
        if LowerCase(Line) = 'gameconfig' then
        begin
          CentralLogDir := IncludeTrailingPathDelimiter(CurrentOverrides) + 'logs' + PathDelim + GameProfileName;
          CentralLogFile := IncludeTrailingPathDelimiter(CentralLogDir) + 'bgmod.log';
          if not DirectoryExists(CentralLogDir) then
            ForceDirectories(CentralLogDir);
        end;
      end;
    end;
  end;
  
  Log('Executing bgmod v' + BGMOD_VERSION + ': ' + ParamStr(0));
  // Early diagnostic breadcrumbs (arguments are only counted, never printed)
  Log('Startup: ParamCount=' + IntToStr(ParamCount) +
    ', BGMOD_UPDATED=' + GetEnvironmentVariable('BGMOD_UPDATED') +
    ', TZ=' + EnvSetState('TZ') +
    ', LD_PRELOAD=' + EnvSetState('LD_PRELOAD'));
  
  // Runtime wrapper self-update check
  if (GetEnvironmentVariable('BGMOD_UPDATED') <> '1') and (BgmodPath <> '') then
  begin
    MasterDir := FindMasterBGModDir(BgmodPath);
    if (MasterDir <> '') and CheckBGModNeedsUpdate(ParamStr(0), IncludeTrailingPathDelimiter(MasterDir) + 'bgmod') then
    begin
      Log('Master wrapper binaries found at: ' + MasterDir);
      Log('Performing atomic self-update of wrapper binaries...');
      if PerformWrapperSelfUpdate(BgmodPath, MasterDir) then
      begin
        Log('Wrapper binaries self-updated successfully. Re-executing...');
        SetEnvironmentVariable('BGMOD_UPDATED', '1');

        SetLength(ReExecStrs, ParamCount + 1);
        SetLength(ReExecArgs, ParamCount + 2);
        for k := 0 to ParamCount do
        begin
          ReExecStrs[k] := ParamStr(k);
          ReExecArgs[k] := PChar(ReExecStrs[k]);
        end;
        ReExecArgs[ParamCount + 1] := nil;

        execv(PChar(ReExecStrs[0]), @ReExecArgs[0]);
        Log('Warning: execv failed after self-update (errno=' + IntToStr(fpGetErrno) + '). Continuing with current process.');
      end
      else
        Log('Warning: Self-update failed to replace binaries. Continuing with current process.');
    end;
  end;

  if GetEnvironmentVariable('BGMOD_UPDATED') = '1' then
    Log('BGMod active after wrapper self-update.');

  // -------------------------------------------------------------------------
  // Unified Launcher Phase 1 (Game Identity) & Phase 2 (Config Source)
  // -------------------------------------------------------------------------
  GameDirResolved := False;
  if IsUnifiedLaunch then
  begin
    RuntimeProfileOn := True;
    if FileExists(ConfigDir + 'bgmod.conf') then
    begin
      try
        Ini := TIniFile.Create(ConfigDir + 'bgmod.conf');
        try
          RuntimeProfileOn := Trim(Ini.ReadString('Config', 'RUNTIME_PROFILE', '1')) <> '0';
        finally
          Ini.Free;
        end;
      except
      end;
    end;

    GamesIndex := LoadGamesIndex(GameConfigRoot + 'games.index');
    IdentityReason := '';
    MatchedPath := '';

    // Layer 1: Steam AppID (prefer authoritative AppId= arg and 64-bit shortcut SteamGameId over env vars)
    ArgAppIdVal := '';
    FallbackArgAppId := '';
    for IdxPos := 1 to ParamCount do
    begin
      TempStr := Trim(ParamStr(IdxPos));
      if (Length(TempStr) > 6) and SameText(Copy(TempStr, 1, 6), 'AppId=') then
      begin
        TempStr := Trim(Copy(TempStr, 7, MaxInt));
        if (TempStr <> '') and (TempStr <> '0') then
        begin
          if (IdxPos > 1) and SameText(Trim(ParamStr(IdxPos - 1)), 'SteamLaunch') then
          begin
            ArgAppIdVal := TempStr;
            Break;
          end
          else if FallbackArgAppId = '' then
            FallbackArgAppId := TempStr;
        end;
      end;
    end;
    if ArgAppIdVal = '' then
      ArgAppIdVal := FallbackArgAppId;

    SteamGameIdShortcutVal := '';
    SteamGameIdPlainVal := '';
    SteamGameIdRaw := Trim(GetEnvironmentVariable('SteamGameId'));
    if (SteamGameIdRaw <> '') and TryStrToQWord(SteamGameIdRaw, GameId64) and
       ((GameId64 and QWord($FFFFFFFF)) = QWord($02000000)) then
    begin
      TempStr := IntToStr(GameId64 shr 32);
      if (TempStr <> '') and (TempStr <> '0') then
        SteamGameIdShortcutVal := TempStr;
    end
    else if (SteamGameIdRaw <> '') and (SteamGameIdRaw <> '0') then
      SteamGameIdPlainVal := SteamGameIdRaw;

    EnvSteamAppId := Trim(GetEnvironmentVariable('SteamAppId'));
    EnvCompatAppId := Trim(GetEnvironmentVariable('STEAM_COMPAT_APP_ID'));

    if (ArgAppIdVal <> '') or (SteamGameIdRaw <> '') or
       (EnvSteamAppId <> '') or (EnvCompatAppId <> '') then
      Log('Steam identity candidates: AppIdArg=' + ArgAppIdVal +
        ', SteamGameId=' + SteamGameIdRaw +
        ', SteamAppId=' + EnvSteamAppId +
        ', STEAM_COMPAT_APP_ID=' + EnvCompatAppId);

    SteamIdVal := '';
    SteamIdSource := '';
    if ArgAppIdVal <> '' then
    begin
      SteamIdVal := ArgAppIdVal;
      SteamIdSource := 'AppId';
    end
    else if SteamGameIdShortcutVal <> '' then
    begin
      SteamIdVal := SteamGameIdShortcutVal;
      SteamIdSource := 'SteamGameId';
    end
    else if (EnvSteamAppId <> '') and (EnvSteamAppId <> '0') then
    begin
      SteamIdVal := EnvSteamAppId;
      SteamIdSource := 'SteamAppId';
    end
    else if (EnvCompatAppId <> '') and (EnvCompatAppId <> '0') then
    begin
      SteamIdVal := EnvCompatAppId;
      SteamIdSource := 'STEAM_COMPAT_APP_ID';
    end
    else if SteamGameIdPlainVal <> '' then
    begin
      SteamIdVal := SteamGameIdPlainVal;
      SteamIdSource := 'SteamGameId';
    end;

    if SteamIdVal <> '' then
    begin
      for IdxPos := 0 to High(GamesIndex) do
      begin
        if (SameText(GamesIndex[IdxPos].Source, 'steam') or
            SameText(GamesIndex[IdxPos].Source, 'steam-shortcut')) and
           (GamesIndex[IdxPos].LauncherId = SteamIdVal) then
        begin
          GameKey := GamesIndex[IdxPos].GameKey;
          GameDisplayName := GamesIndex[IdxPos].DisplayName;
          IdentityReason := SteamIdSource + '=' + SteamIdVal;
          Break;
        end;
      end;
    end;

    // Layer 2: Heroic HEROIC_APP_NAME (works even when GAMEID=umu-0)
    if GameKey = '' then
    begin
      HeroicIdVal := Trim(GetEnvironmentVariable('HEROIC_APP_NAME'));
      if HeroicIdVal <> '' then
      begin
        for IdxPos := 0 to High(GamesIndex) do
        begin
          if SameText(GamesIndex[IdxPos].Source, 'heroic') and SameText(GamesIndex[IdxPos].LauncherId, HeroicIdVal) then
          begin
            GameKey := GamesIndex[IdxPos].GameKey;
            GameDisplayName := GamesIndex[IdxPos].DisplayName;
            IdentityReason := 'HEROIC_APP_NAME=' + HeroicIdVal;
            Break;
          end;
        end;
      end;
    end;

    // Layer 3: UMU GAMEID (only non-generic IDs)
    if GameKey = '' then
    begin
      UmuIdVal := Trim(GetEnvironmentVariable('GAMEID'));
      if not IsGenericUmuId(UmuIdVal) then
      begin
        for IdxPos := 0 to High(GamesIndex) do
        begin
          if (GamesIndex[IdxPos].UmuId <> '') and SameText(GamesIndex[IdxPos].UmuId, UmuIdVal) then
          begin
            GameKey := GamesIndex[IdxPos].GameKey;
            GameDisplayName := GamesIndex[IdxPos].DisplayName;
            IdentityReason := 'GAMEID=' + UmuIdVal;
            Break;
          end;
        end;
      end;
    end;

    // Layer 4: Single realpath() on launched game vs games.index (and legacy profiles)
    if GameKey = '' then
    begin
      ResolveGameDirectory(False);
      GameDirResolved := True;
      if GameDir <> '' then
      begin
        if TargetExeName <> '' then
          TempStr := IncludeTrailingPathDelimiter(GameDir) + TargetExeName
        else
          TempStr := '';
        GameKey := MatchIndexByPath(GamesIndex, GameDir, TempStr, GameDisplayName, MatchedPath);
        if GameKey <> '' then
          IdentityReason := 'path match ' + MatchedPath
        else
        begin
          GameKey := FindLegacyProfileByPath(GameConfigRoot, GameDir, TempStr, MatchedPath);
          if GameKey <> '' then
          begin
            GameDisplayName := GameKey;
            IdentityReason := 'legacy profile path ' + MatchedPath;
          end;
        end;
      end;
    end;

    // Layer 5: Unknown-game fallback (for games never scanned by GOverlay)
    if GameKey = '' then
    begin
      if not GameDirResolved and (GameDir = '') then
        GameDir := GetEnvironmentVariable('STEAM_COMPAT_INSTALL_PATH');
      GameKey := DeriveFallbackGameKey(SteamIdVal, GameDir, TargetExeName, GameDisplayName);
      if GameKey <> 'global' then
        IdentityReason := 'fallback from game metadata/path'
      else
        IdentityReason := 'unresolved';
    end;

    // Finalize per-game logs, backups, and state (always per GameKey, even in Global mode)
    CentralLogDir := IncludeTrailingPathDelimiter(BaseDataDir) + 'logs' + PathDelim + GameKey;
    CentralLogFile := IncludeTrailingPathDelimiter(CentralLogDir) + 'bgmod.log';
    FlushStartupLogToCentral;

    if not SameText(GameKey, 'global') then
    begin
      BackupsDir := IncludeTrailingPathDelimiter(BaseDataDir) + 'backups' + PathDelim + GameKey + PathDelim;
      LegacyBackupsDir := IncludeTrailingPathDelimiter(GameConfigRoot) + GameKey + PathDelim + 'backups' + PathDelim;
      StateDir := IncludeTrailingPathDelimiter(BaseDataDir) + 'state' + PathDelim + GameKey + PathDelim;
    end;

    // Phase 2: Config Source Selection (Global default unless active custom profile exists)
    if not RuntimeProfileOn then
    begin
      Log('Profile: ' + GameKey + ' -> ' + ConfigDir + ' (automatic selection disabled, RUNTIME_PROFILE=0)');
    end
    else if not SameText(GameKey, 'global') then
    begin
      TempStr := IncludeTrailingPathDelimiter(GameConfigRoot) + GameKey + PathDelim;
      if IsCustomProfileActiveForGame(TempStr) then
      begin
        ConfigDir := TempStr;
        ProfileDir := TempStr;
        GameProfileName := GameKey;
        IsPerGameProfile := True;
        SourceDir := GetGlobalBGModPath(ProfileDir);
        if SourceDir = '' then
          SourceDir := BgmodPath;
        Log('Profile: ' + GameKey + ' -> ' + ConfigDir + ' (custom profile, matched via ' + IdentityReason + ')');
      end
      else
      begin
        GameProfileName := GameKey;
        IsPerGameProfile := False;
        Log('Profile: ' + GameKey + ' -> ' + ConfigDir + ' (global profile, identity via ' + IdentityReason + ')');
      end;
    end
    else
    begin
      Log('Profile: unresolved game identity -> ' + ConfigDir + ' (global profile)');
    end;
  end;
  
  // Default values
  GOverlayMangoHud := False;
  GOverlayMangoHudBackend := 'classic';
  GOverlayVkBasalt := False;
  GOverlayVkPost := False;
  GOverlayVkSumi := False;
  GOverlayVkNemu := False;
  VkNemuIdleFps := '30';
  VkNemuTimeout := '2';
  VkNemuUnfocused := '1';
  VkNemuInput := 'all';
  VkNemuDelay := '0';
  GOverlayOptiscaler := False;
  GOverlayReshade := False;
  GOverlayTweaks := False;
  GOverlayLossless := False;
  ShowLaunchSplash := True;
  HasSplashSetting := False;
  DllName := 'dxgi.dll';
  ReshadeDllName := 'dxgi.dll';
  PreserveIni := True;
  UnmanagedIni := False;
  
  EnvList := TStringList.Create;
  EnvStrings := TStringList.Create;
  ActiveArgsList := TStringList.Create;
  ActiveWrappersList := TStringList.Create;
  ActiveWrapperTokens := TStringList.Create;
  PreLaunchList := TStringList.Create;
  PostLaunchList := TStringList.Create;
  
  HasGameModeConfig := False;
  HasWineDetectDisable := False;
  // Read configurations from bgmod.conf
  if FileExists(ConfigDir + 'bgmod.conf') then
  begin
    Ini := TIniFile.Create(ConfigDir + 'bgmod.conf');
    try
      RawSplashVal := Trim(Ini.ReadString('Config', 'SHOW_LAUNCH_SPLASH', ''));
      if RawSplashVal <> '' then
      begin
        ShowLaunchSplash := RawSplashVal = '1';
        HasSplashSetting := True;
      end;
      HasGameModeConfig := Ini.ReadString('Config', 'gamemode', '0') = '1';
      HasWineDetectDisable := Ini.ReadString('Config', 'winedetectionenable', '1') = '0';
      GOverlayMangoHud := Ini.ReadString('Config', 'GOVERLAY_MANGOHUD', '0') = '1';
      GOverlayMangoHudBackend := LowerCase(Trim(Ini.ReadString('Config', 'GOVERLAY_MANGOHUD_BACKEND', 'classic')));
      if GOverlayMangoHudBackend <> 'next' then GOverlayMangoHudBackend := 'classic';
      GOverlayVkBasalt := Ini.ReadString('Config', 'GOVERLAY_VKBASALT', '0') = '1';
      GOverlayVkPost := Ini.ReadString('Config', 'GOVERLAY_VKPOST', '0') = '1';
      GOverlayVkSumi := Ini.ReadString('Config', 'GOVERLAY_VKSUMI', '0') = '1';
      GOverlayVkNemu := Ini.ReadString('Config', 'GOVERLAY_VKNEMU', '0') = '1';
      VkNemuIdleFps := Ini.ReadString('Config', 'VKNEMU_IDLE_FPS', '30');
      VkNemuTimeout := Ini.ReadString('Config', 'VKNEMU_TIMEOUT', '2');
      VkNemuUnfocused := Ini.ReadString('Config', 'VKNEMU_UNFOCUSED', '1');
      VkNemuInput := Ini.ReadString('Config', 'VKNEMU_INPUT', 'all');
      VkNemuDelay := Ini.ReadString('Config', 'VKNEMU_DELAY', '0');
      GOverlayOptiscaler := Ini.ReadString('Config', 'GOVERLAY_OPTISCALER', '0') = '1';
      GOverlayReshade := Ini.ReadString('Config', 'GOVERLAY_RESHADE', '0') = '1';
      ReshadeDllName := Ini.ReadString('Config', 'RESHADE_DLL', 'dxgi.dll');
      if ReshadeDllName = '' then ReshadeDllName := 'dxgi.dll';
      GOverlayTweaks := Ini.ReadString('Config', 'GOVERLAY_TWEAKS', '0') = '1';
      GOverlayLossless := Ini.ReadString('Config', 'GOVERLAY_LOSSLESS', '0') = '1';
      InterpolationMethod := LowerCase(Trim(Ini.ReadString('Config', 'INTERPOLATION_METHOD', '')));
      if InterpolationMethod = '' then
      begin
        if GOverlayLossless then
          InterpolationMethod := 'mako'
        else
          InterpolationMethod := 'none';
      end;
      if InterpolationMethod = 'none' then
        GOverlayLossless := False;

      UpscalerType := Ini.ReadInteger('Config', 'UPSCALER_TYPE', 0);
      HelixSrNativeDlss := Ini.ReadInteger('Config', 'HELIXSR_NATIVE_DLSS', 0);
      DllName := Ini.ReadString('Config', 'DLL', 'dxgi.dll');
      PreserveIni := Ini.ReadString('Config', 'PRESERVE_INI', 'true') = 'true';
      UnmanagedIni := Ini.ReadString('Config', 'OPT_UNMANAGED_INI', '0') = '1';
      
      LsfgDllPath := Ini.ReadString('Config', 'LS_DLL_PATH', Ini.ReadString('Env', 'LSFG_DLL_PATH', ''));
      LsfgMult := Ini.ReadInteger('Config', 'LS_MULTIPLIER', Ini.ReadInteger('Env', 'LSFG_MULTIPLIER', 2));
      LsfgFlow := Ini.ReadString('Config', 'LS_FLOW_SCALE', Ini.ReadString('Env', 'LSFG_FLOW_SCALE', '1.0'));
      LsfgPerf := Ini.ReadString('Config', 'LS_PERFORMANCE_MODE', Ini.ReadString('Env', 'LSFG_PERFORMANCE_MODE', '0'));
      LsfgHdr := Ini.ReadString('Config', 'LS_HDR_MODE', Ini.ReadString('Env', 'LSFG_HDR_MODE', '0'));
      LsfgLegacy := Ini.ReadString('Config', 'LS_NO_FP16', Ini.ReadString('Env', 'LSFG_LEGACY', '1'));
      LsfgPacing := Ini.ReadString('Config', 'LS_PACING', Ini.ReadString('Env', 'LSFG_EXPERIMENTAL_PRESENT_MODE', 'vsync'));
      LsfgGpu := Ini.ReadString('Config', 'LS_GPU', Ini.ReadString('Env', 'LSFG_GPU', ''));
      LsfgOverridePresent := Ini.ReadString('Config', 'LS_OVERRIDE_PRESENT_MODE', Ini.ReadString('Env', 'LSFG_OVERRIDE_PRESENT_MODE', '1'));
      LsfgPreserveSwapchain := Ini.ReadString('Config', 'LS_PRESERVE_SWAPCHAIN_IMAGE_COUNT', Ini.ReadString('Env', 'LSFG_PRESERVE_SWAPCHAIN_IMAGE_COUNT', '0'));
      MakoHdrExposure := Ini.ReadString('Config', 'MAKO_HDR_EXPOSURE', '0');
      MakoGpuHeadroom := Ini.ReadString('Config', 'MAKO_GPU_HEADROOM_PERCENT', '0');
      
      AfmfPerfMode := Ini.ReadString('Config', 'AFMF_PERFORMANCE_MODE', 'auto');
      AfmfSearchMode := Ini.ReadString('Config', 'AFMF_SEARCH_MODE', 'auto');
      AfmfFastMotion := Ini.ReadString('Config', 'AFMF_FAST_MOTION_RESPONSE', 'blend');
      AfmfPacing := Ini.ReadString('Config', 'AFMF_PACING', '1');
      AfmfGovernor := Ini.ReadString('Config', 'AFMF_GOVERNOR', '0');
      AfmfMultiplier := Trim(Ini.ReadString('Config', 'AFMF_MULTIPLIER', '2'));
      AfmfPresentMode := Ini.ReadString('Config', 'AFMF_PRESENT_MODE', 'auto');
      AfmfMinFps := Ini.ReadString('Config', 'AFMF_MIN_FPS', '30');
      AfmfHudDetect := Ini.ReadString('Config', 'AFMF_HUD_DETECT', '1');
      AfmfGamescope := Ini.ReadString('Config', 'AFMF_GAMESCOPE', '0');
      AfmfDirectIngest := Ini.ReadString('Config', 'AFMF_DIRECT_INGEST', '0');
      AfmfDirectOutput := Ini.ReadString('Config', 'AFMF_DIRECT_OUTPUT', '0');
      AfmfAsync := Ini.ReadString('Config', 'AFMF_ASYNC', '0');
      AfmfStaticSad := Ini.ReadString('Config', 'AFMF_STATIC_BLOCK_SAD', Ini.ReadString('Config', 'AFMF_STATIC_SAD', '0'));
      AfmfLog := Ini.ReadString('Config', 'AFMF_LOG', 'none');
      AfmfProfile := Ini.ReadString('Config', 'AFMF_PROFILE', '0');
      
      Ini.ReadSectionValues('Env', EnvList);

      ArgsConfigList := TStringList.Create;
      try
        Ini.ReadSectionValues('Args', ArgsConfigList);
        for i := 0 to ArgsConfigList.Count - 1 do
        begin
          Line := Trim(ArgsConfigList[i]);
          if Line = '' then Continue;
          p := 0;
          for j := Length(Line) downto 1 do
          begin
            if Line[j] = '=' then
            begin
              p := j;
              Break;
            end;
          end;
          if p > 0 then
          begin
            Key := Trim(Copy(Line, 1, p - 1));
            Val := Trim(Copy(Line, p + 1, Length(Line) - p));
          end
          else
          begin
            Key := Line;
            Val := '1';
          end;
          if (Val = '1') or (Val = '') then
            SplitCommandLineArgs(Key, ActiveArgsList);
        end;
      finally
        ArgsConfigList.Free;
      end;
    finally
      Ini.Free;
    end;

    // Read raw ordered sections ([Wrappers], [PreLaunch], [PostLaunch]) so embedded '=' and order are preserved
    RawSecList := TStringList.Create;
    try
      ReadRawConfigSection(ConfigDir + 'bgmod.conf', 'Wrappers', RawSecList);
      for i := 0 to RawSecList.Count - 1 do
      begin
        ParseToggleCommandLine(RawSecList[i], HookCmd, HookEnabled);
        if HookEnabled and (HookCmd <> '') then
          ActiveWrappersList.Add(HookCmd);
      end;

      RawSecList.Clear;
      ReadRawConfigSection(ConfigDir + 'bgmod.conf', 'PreLaunch', RawSecList);
      for i := 0 to RawSecList.Count - 1 do
      begin
        ParseToggleCommandLine(RawSecList[i], HookCmd, HookEnabled);
        if HookEnabled and (HookCmd <> '') then
          PreLaunchList.Add(HookCmd);
      end;

      RawSecList.Clear;
      ReadRawConfigSection(ConfigDir + 'bgmod.conf', 'PostLaunch', RawSecList);
      for i := 0 to RawSecList.Count - 1 do
      begin
        ParseToggleCommandLine(RawSecList[i], HookCmd, HookEnabled);
        if HookEnabled and (HookCmd <> '') then
          PostLaunchList.Add(HookCmd);
      end;
    finally
      RawSecList.Free;
    end;
  end;

  if HasGameModeConfig and (ActiveWrappersList.IndexOf('gamemoderun') < 0) then
    ActiveWrappersList.Add('gamemoderun');
  if HasWineDetectDisable and (ActiveArgsList.IndexOf('/WineDetectionEnabled:False') < 0) then
    ActiveArgsList.Add('/WineDetectionEnabled:False');

  // Fallback to global bgmod.conf when SHOW_LAUNCH_SPLASH is not explicitly set in a per-game config
  if (not HasSplashSetting) and IsPerGameProfile and (ConfigDir <> '') then
  begin
    GlobalConfPath := IncludeTrailingPathDelimiter(ExtractFilePath(ExcludeTrailingPathDelimiter(ConfigDir))) +
                      'global' + PathDelim + 'bgmod.conf';
    if FileExists(GlobalConfPath) then
    begin
      GlobalSplashIni := TIniFile.Create(GlobalConfPath);
      try
        RawSplashVal := Trim(GlobalSplashIni.ReadString('Config', 'SHOW_LAUNCH_SPLASH', ''));
        if RawSplashVal <> '' then
        begin
          ShowLaunchSplash := RawSplashVal = '1';
          Log('SHOW_LAUNCH_SPLASH not set in game bgmod.conf; inherited from global bgmod.conf: ' + RawSplashVal);
        end;
      finally
        GlobalSplashIni.Free;
      end;
    end;
  end;

  // Resolve the game folder directory (or apply CUSTOM_GAME_DIR / cache if already resolved)
  if not GameDirResolved then
    ResolveGameDirectory(True)
  else
  begin
    CustomOverrideDir := '';
    if (ConfigDir <> '') and FileExists(ConfigDir + 'bgmod.conf') then
    begin
      try
        Ini := TIniFile.Create(ConfigDir + 'bgmod.conf');
        try
          CustomOverrideDir := NormalizeCustomGameDir(Ini.ReadString('Config', 'CUSTOM_GAME_DIR', ''));
        finally
          Ini.Free;
        end;
      except
      end;
    end;
    if (CustomOverrideDir <> '') and DirectoryExists(CustomOverrideDir) then
      ResolveGameDirectory(True)
    else
    begin
      TempStr := GameDir;
      ApplyCachedTargetExe;
      if GameDir <> TempStr then
        AdjustUnrealGameDir;
    end;
  end;

  // Cache resolved TARGET_EXE and GAME_DIR in isolated state/<GameKey>/runtime.cache
  // (and in per-game bgmod.conf for backward compatibility).
  if (GameKey <> '') and (not SameText(GameKey, 'global')) and (TargetExeName <> '') and (StateDir <> '') then
  begin
    try
      ForceDirectories(StateDir);
      Ini := TIniFile.Create(StateDir + 'runtime.cache');
      try
        Ini.WriteString('Cache', 'TARGET_EXE', TargetExeName);
        if GameDir <> '' then
          Ini.WriteString('Cache', 'GAME_DIR', GameDir);
      finally
        Ini.Free;
      end;
    except
    end;
  end;
  if IsPerGameProfile and (TargetExeName <> '') and (ConfigDir <> '') and FileExists(ConfigDir + 'bgmod.conf') then
  begin
    try
      Ini := TIniFile.Create(ConfigDir + 'bgmod.conf');
      try
        Ini.WriteString('Config', 'TARGET_EXE', TargetExeName);
        if GameDir <> '' then
          Ini.WriteString('Config', 'GAME_DIR', GameDir);
      finally
        Ini.Free;
      end;
    except
      on E: Exception do
        Log('Warning: Failed to cache TARGET_EXE to bgmod.conf: ' + E.Message);
    end;
  end;

  Log('========================= bgmod initialization =========================');
  Log('bgmod location: ' + BgmodPath);
  Log('Game directory: ' + GameDir);
  Log('Config: MangoHud=' + BoolToStr(GOverlayMangoHud, '1', '0') + 
      ', vkBasalt=' + BoolToStr(GOverlayVkBasalt, '1', '0') + 
      ', vkPost=' + BoolToStr(GOverlayVkPost, '1', '0') + 
      ', vkSumi=' + BoolToStr(GOverlayVkSumi, '1', '0') + 
      ', vkNemu=' + BoolToStr(GOverlayVkNemu, '1', '0') +
      ', ReShade=' + BoolToStr(GOverlayReshade, '1', '0') +
      ', OptiScaler=' + BoolToStr(GOverlayOptiscaler, '1', '0') + 
      ', Tweaks=' + BoolToStr(GOverlayTweaks, '1', '0') +
      ', Lossless=' + BoolToStr(GOverlayLossless, '1', '0') +
      ', Method=' + InterpolationMethod +
      ', DLL=' + DllName +
      ', ReshadeDLL=' + ReshadeDllName +
      ', PreserveIni=' + BoolToStr(PreserveIni, 'true', 'false') +
      ', UnmanagedIni=' + BoolToStr(UnmanagedIni, 'true', 'false') +
      ', Splash=' + BoolToStr(ShowLaunchSplash, '1', '0'));
      
  // DLSS-NR in a 32-bit Direct3D 8/9 game: DLSSNR-AMD's OptiScaler route is
  // 64-bit only, so these games get the ReShade route of its i686 package.
  DlssNrDx9Route := False;
  DlssNrDx9Active := False;
  DlssNrDx9Api := gapiUnknown;
  DlssNr32Dir := '';
  if GOverlayOptiscaler and (UpscalerType = 4) and (GameDir <> '') and (TargetExeName <> '') and
     not IsNativeExecutable(TargetExeName) then
  begin
    if IsDlssNrDx9RouteTarget(IncludeTrailingPathDelimiter(GameDir) + TargetExeName, DlssNrDx9Api) then
    begin
      DlssNrDx9Route := True;
      Log('32-bit ' + GraphicsApiDisplayName(DlssNrDx9Api) + ' game: DLSS-NR uses its ReShade route (its OptiScaler route needs a 64-bit game).');
    end
    else if GetPEMachine(IncludeTrailingPathDelimiter(GameDir) + TargetExeName) = PE_MACHINE_I386 then
      Log('Warning: 32-bit game that does not draw with Direct3D 8 or 9. DLSS-NR''s OptiScaler route needs a 64-bit game ' +
          'and its ReShade route a Direct3D 8 or 9 one, so DLSS-NR will likely not load here.');
  end;

  // Copy and configure files for the game
  if GameDir <> '' then
  begin
    if not DirectoryExists(GameDir) then
      Log('Error: Resolved game directory does not exist: ' + GameDir)
    else if fpAccess(PChar(GameDir), W_OK) <> 0 then
      Log('Error: No write permission to game directory: ' + GameDir)
    else
    begin
      // Read before any step below rewrites goverlay.vars
      PrevUpscalerProxy := ReadVarFromFile(IncludeTrailingPathDelimiter(GameDir) + 'goverlay.vars', 'proxydll');

      // --- DLSS-NR ReShade route (32-bit Direct3D 8/9) ---
      if DlssNrDx9Route then
      begin
        // The 64-bit channel folder (dlss-nr-rdna3/4) of this profile's architecture;
        // in the global profile SourceDir is the profile's own copy instead.
        DlssNrChannelDir := GetGlobalBGModPath(ConfigDir);
        DlssNrModelsDir := IncludeTrailingPathDelimiter(GetGOverlayBaseDataPath(BgmodPath)) + 'dlss-nr-models';
        // Older GOverlay versions kept the extracted models only in the 64-bit runtime
        if not FileExists(IncludeTrailingPathDelimiter(DlssNrModelsDir) + 'CC_SILVER_AARDWOLD.bin') and
           not FileExists(IncludeTrailingPathDelimiter(DlssNrModelsDir) + 'CC_SMALL_FP8.bin') and
           (FileExists(DlssNrChannelDir + 'dlssnr-amd' + PathDelim + 'CC_SILVER_AARDWOLD.bin') or
            FileExists(DlssNrChannelDir + 'dlssnr-amd' + PathDelim + 'CC_SMALL_FP8.bin')) then
          DlssNrModelsDir := DlssNrChannelDir + 'dlssnr-amd';
        DlssNr32Dir := ResolveDlssNr32RuntimeDir(DlssNrChannelDir);
        if IsWineD3DForced(ConfigDir) then
        begin
          Log('Warning: PROTON_USE_WINED3D=1 draws the game with wined3d instead of DXVK, so it never reaches Vulkan, ' +
              'where DLSS-NR''s ReShade route attaches. DLSS-NR is not installed in this game.');
          RemoveGOverlayDlssNrDx9Install(GameDir);
        end
        else if (DlssNrDx9Api = gapiDX8) and
                not FileExists(IncludeTrailingPathDelimiter(GameDir) + 'd3d8.dll') and (FindDxvkD3D8 = '') then
        begin
          // Without DXVK's d3d8.dll the game would get the route's renderer=gdi
          // but still draw with wined3d: no picture at all. It keeps Wine's own
          // Direct3D 8 instead.
          Log('Warning: no DXVK d3d8.dll found for this Direct3D 8 game (Proton 9 or later, GE-Proton, Proton-CachyOS, ' +
              'or DXVK 2.4 or later in Lutris or Heroic has one). DLSS-NR is not installed, so the game runs with Wine''s own Direct3D 8.');
          RemoveGOverlayDlssNrDx9Install(GameDir);
        end
        else if DlssNr32Dir = '' then
        begin
          Log('Warning: the 32-bit DLSS-NR runtime (' + ExcludeTrailingPathDelimiter(DlssNrChannelDir) + '-i686) is not installed. ' +
              'Open GOverlay with DLSS-NR selected to download it.');
          // An installed route keeps working with the runtime it was installed from
          DlssNrDx9Active := IsGOverlayDlssNrDx9Install(GameDir);
        end
        else
        begin
          if not IsGOverlayDlssNrDx9Install(GameDir) then
          begin
            if FileExists(IncludeTrailingPathDelimiter(GameDir) + DLSSNR_MANIFEST) then
            begin
              Log('Removing a DLSS-NR installation made by its own installer; GOverlay manages DLSS-NR in this game now.');
              RemoveDlssNrManifestInstall(GameDir);
            end;
            // e.g. the 64-bit OptiScaler route, installed here before GOverlay knew the game is 32-bit
            if GetInstalledUpscalerType(GameDir) >= 0 then
              PurgeUpscalerFromGameDir(GameDir, BackupsDir);
          end;

          if DlssNrDx9NeedsInstall(GameDir, DlssNr32Dir, DlssNrModelsDir, DlssNrDx9Api) then
            DlssNrDx9Active := DeployDlssNrDx9Route(GameDir, DlssNr32Dir, ConfigDir, DlssNrModelsDir, DlssNrDx9Api)
          else
          begin
            Log('DLSS-NR ReShade route in game directory is already up to date, skipping copy.');
            // Networks GOverlay made since the route was installed
            SyncDlssNrNetworks(GameDir, DlssNrModelsDir, DlssNr32Dir, False);
            SyncDlssNrDx9Ini(GameDir, ConfigDir);
            if DlssNrDx9Api = gapiDX8 then
              RefreshDlssNrDx9D3D8(GameDir);
            DlssNrDx9Active := True;
          end;
        end;
      end
      // --- OptiScaler Copy and Configuration ---
      else if GOverlayOptiscaler and IsNativeExecutable(TargetExeName) then
      begin
        Log('Native Linux executable detected (' + TargetExeName + '). Skipping OptiScaler Windows DLL deployment.');
      end
      else if GOverlayOptiscaler then
      begin
        InstalledUpscaler := GetInstalledUpscalerType(GameDir);
        if (InstalledUpscaler >= 0) and
           ((InstalledUpscaler <> UpscalerType) or IsGOverlayDlssNrDx9Install(GameDir)) then
        begin
          Log('Upscaler switch detected (installed=' + IntToStr(InstalledUpscaler) + ', target=' + IntToStr(UpscalerType) + '). Purging previous upscaler files...');
          PurgeUpscalerFromGameDir(GameDir, BackupsDir);
        end;

        if (SourceDir <> ConfigDir) and NeedsLocalUpdate(ConfigDir, SourceDir) then
        begin
          Log('OptiScaler update detected. Syncing local config files from ' + SourceDir);
          ActiveFsrVer := Trim(ReadVarFromFile(IncludeTrailingPathDelimiter(ConfigDir) + 'goverlay.vars', 'fsrversion'));
          CopyDirectoryFiltered(SourceDir, ConfigDir);
          if ActiveFsrVer <> '' then
            WriteVarToFile(IncludeTrailingPathDelimiter(ConfigDir) + 'goverlay.vars', 'fsrversion', ActiveFsrVer);
          // Re-apply the saved FSR DLL version in ConfigDir after the sync overwrote it.
          RestoreFsrDllInConfigDir(ConfigDir, SourceDir);
        end;

        // A ReShade proxy under OptiScaler's name must not count as installed
        VarsFile := IncludeTrailingPathDelimiter(GameDir) + 'goverlay.vars';
        ReShadeHeldDllName := SameText(ReadVarFromFile(VarsFile, 'reshadeproxy'), DllName);
        if ReShadeHeldDllName then
        begin
          Log('ReShade was installed as ' + DllName + ', which OptiScaler now uses. Removing it...');
          // Leave any backup of the game's own file in place; restoring it
          // here would only let OptiScaler overwrite the sole copy
          SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + DllName);
          RemoveVarFromFile(VarsFile, 'reshadeproxy');
        end;

        if (UpscalerType in [3, 4]) and
           FileExists(IncludeTrailingPathDelimiter(ConfigDir) + 'goverlay.vars') and
           (ReadVarFromFile(IncludeTrailingPathDelimiter(ConfigDir) + 'goverlay.vars', 'upscalertype') <> IntToStr(UpscalerType)) then
          WriteVarToFile(IncludeTrailingPathDelimiter(ConfigDir) + 'goverlay.vars', 'upscalertype', IntToStr(UpscalerType));

        if (not ReShadeHeldDllName) and
           FileExists(IncludeTrailingPathDelimiter(GameDir) + DllName) and
           FileExists(IncludeTrailingPathDelimiter(GameDir) + 'goverlay.vars') and
           not NeedsGameDirUpdate(IncludeTrailingPathDelimiter(GameDir), ConfigDir) then
        begin
          Log('OptiScaler files in game directory are already up to date, skipping copy.');
          // DLSS-NR networks GOverlay made since the files were installed
          if UpscalerType = 4 then
          begin
            SyncDlssNrNetworks(GameDir, IncludeTrailingPathDelimiter(GetGOverlayBaseDataPath(BgmodPath)) + 'dlss-nr-models',
                               DlssNrInt4Runtime(SourceDir, ConfigDir), False);
            SyncDlssNrOptiScalerIni(GameDir, SourceDir, ConfigDir, PreserveIni, UnmanagedIni);
          end
          else if UpscalerType = 3 then
            SyncHelixSrIni(ConfigDir, GameDir, SourceDir, HelixSrNativeDlss = 1, PreserveIni, UnmanagedIni);
          SyncOptiScalerIni(ConfigDir, GameDir, PreserveIni, UnmanagedIni, UpscalerType, CentralLogDir);
          SyncFakeNvapiIni(ConfigDir, GameDir);
          if ReadVarFromFile(IncludeTrailingPathDelimiter(GameDir) + 'goverlay.vars', 'proxydll') = '' then
            WriteVarToFile(IncludeTrailingPathDelimiter(GameDir) + 'goverlay.vars', 'proxydll', DllName);
        end
        else
        begin
          Log('Installing/Updating OptiScaler files in game directory...');
          PrevInstalledDlls := ReadVarFromFile(IncludeTrailingPathDelimiter(GameDir) + 'goverlay.vars', 'installed_dlls');
          for i := 0 to High(OrigDlls) do
            OrigDllExistedBefore[i] := FileExists(IncludeTrailingPathDelimiter(GameDir) + OrigDlls[i]);
          // 1. Cleanup old injectors
          SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'nvngx.dll');
          SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + '_nvngx.dll');
          SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'nvngx-wrapper.dll');
          SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'dlss-enabler.dll');
          SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler.dll');

          // 1b. Delete legacy in-GameDir <file>.b backups (untrusted post-bug).
          // The new isolated-folder backup mechanism does not use these; any
          // leftover .b files come from the previous buggy SafeBackupFile that
          // could store a previous GOverlay proxy as the "original". Removing
          // them is unconditional so the next uninstall cannot restore a proxy.
          for i := 0 to High(OrigDlls) do
            if FileExists(IncludeTrailingPathDelimiter(GameDir) + OrigDlls[i] + '.b') then
            begin
              SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + OrigDlls[i] + '.b');
              Log('Deleted legacy .b backup of ' + OrigDlls[i]);
            end;
          for i := 0 to High(ProxyDlls) do
            if FileExists(IncludeTrailingPathDelimiter(GameDir) + ProxyDlls[i] + '.b') then
            begin
              SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + ProxyDlls[i] + '.b');
              Log('Deleted legacy .b backup of ' + ProxyDlls[i]);
            end;

          // 2. Backup original DLLs
          for i := 0 to High(OrigDlls) do
            SafeBackupFile(GameDir, BackupsDir, OrigDlls[i]);

          // 3. Backup proxy DLLs
          for i := 0 to High(ProxyDlls) do
          begin
            if SameText(ProxyDlls[i], DllName) then
              SafeBackupFile(GameDir, BackupsDir, ProxyDlls[i])
            else if GOverlayReshade and (SameText(ProxyDlls[i], ReshadeDllName) or IsReShadeRuntimeName(ProxyDlls[i])) then
              Continue
            else
              SafeCleanOrRestore(GameDir, BackupsDir, ProxyDlls[i], False);
          end;
            
          // 4. Remove conflicting nvapi64 files
          SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'nvapi64.dll');
          SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'nvapi64.dll.b');
          
          // 5. Core Install - Copy proxy DLL
          if UpscalerType = 3 then
          begin
            if HelixSrNativeDlss = 1 then
            begin
              Log('Installing HelixSR in Native DLSS mode (direct loader)...');
              if FileExists(SourceDir + 'dlss-loader' + PathDelim + 'dxgi.dll') then
                SafeCopyFile(SourceDir + 'dlss-loader' + PathDelim + 'dxgi.dll', IncludeTrailingPathDelimiter(GameDir) + 'dxgi.dll')
              else if FileExists(ConfigDir + 'dxgi.dll') then
                SafeCopyFile(ConfigDir + 'dxgi.dll', IncludeTrailingPathDelimiter(GameDir) + 'dxgi.dll');

              if FileExists(SourceDir + 'HelixSR-fsrfg' + PathDelim + 'amd_fidelityfx_dx12.dll') then
                SafeCopyFile(SourceDir + 'HelixSR-fsrfg' + PathDelim + 'amd_fidelityfx_dx12.dll', IncludeTrailingPathDelimiter(GameDir) + 'nvngx.dll')
              else if FileExists(SourceDir + 'amd_fidelityfx_dx12.dll') then
                SafeCopyFile(SourceDir + 'amd_fidelityfx_dx12.dll', IncludeTrailingPathDelimiter(GameDir) + 'nvngx.dll')
              else if FileExists(ConfigDir + 'nvngx.dll') then
                SafeCopyFile(ConfigDir + 'nvngx.dll', IncludeTrailingPathDelimiter(GameDir) + 'nvngx.dll');

              SyncHelixSrIni(ConfigDir, GameDir, SourceDir, True, PreserveIni, UnmanagedIni);

              if DirectoryExists(SourceDir + 'HelixSR-fsrfg' + PathDelim + 'helixsr-fg') then
                CopyDirectory(SourceDir + 'HelixSR-fsrfg' + PathDelim + 'helixsr-fg', IncludeTrailingPathDelimiter(GameDir) + 'helixsr-fg')
              else if DirectoryExists(SourceDir + 'helixsr-fg') then
                CopyDirectory(SourceDir + 'helixsr-fg', IncludeTrailingPathDelimiter(GameDir) + 'helixsr-fg');

              SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler.dll');
              SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler.ini');
              SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler.asi');
            end
            else
            begin
              Log('Installing HelixSR in Standard mode (OptiScaler + Backend HelixSR)...');
              // Base OptiScaler companion files
              OptiBaseDir := IncludeTrailingPathDelimiter(GetGOverlayBaseDataPath(BgmodPath)) + 'optiscaler-stable' + PathDelim;
              if FileExists(OptiBaseDir + 'libxess.dll') then
                SafeCopyFile(OptiBaseDir + 'libxess.dll', IncludeTrailingPathDelimiter(GameDir) + 'libxess.dll');
              if not DirectoryExists(SourceDir + 'helixsr-scaler' + PathDelim + 'OptiScaler' + PathDelim + 'plugins') then
              begin
                if DirectoryExists(OptiBaseDir + 'plugins') then
                  CopyDirectory(OptiBaseDir + 'plugins', IncludeTrailingPathDelimiter(GameDir) + 'plugins');
              end
              else
              begin
                // helixsr-scaler already supplies OptiPatcher.asi under OptiScaler/plugins/.
                // Purge duplicate plugins in GameDir/plugins to avoid hook collisions.
                SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'plugins' + PathDelim + 'OptiPatcher.asi');
              end;

              // OptiScaler.dll & Proxy DLL: For HelixSR (UpscalerType = 3), prioritize helixsr-scaler/OptiScaler.dll
              if FileExists(SourceDir + 'helixsr-scaler' + PathDelim + 'OptiScaler.dll') then
              begin
                SafeCopyFile(SourceDir + 'helixsr-scaler' + PathDelim + 'OptiScaler.dll', IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler.dll');
                SafeCopyFile(SourceDir + 'helixsr-scaler' + PathDelim + 'OptiScaler.dll', IncludeTrailingPathDelimiter(GameDir) + DllName);
              end
              else if FileExists(SourceDir + 'optiscaler' + PathDelim + 'OptiScaler.dll') then
              begin
                SafeCopyFile(SourceDir + 'optiscaler' + PathDelim + 'OptiScaler.dll', IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler.dll');
                SafeCopyFile(SourceDir + 'optiscaler' + PathDelim + 'OptiScaler.dll', IncludeTrailingPathDelimiter(GameDir) + DllName);
              end
              else if FileExists(SourceDir + 'OptiScaler.dll') then
              begin
                SafeCopyFile(SourceDir + 'OptiScaler.dll', IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler.dll');
                SafeCopyFile(SourceDir + 'OptiScaler.dll', IncludeTrailingPathDelimiter(GameDir) + DllName);
              end
              else if FileExists(ConfigDir + 'OptiScaler.dll') then
              begin
                SafeCopyFile(ConfigDir + 'OptiScaler.dll', IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler.dll');
                SafeCopyFile(ConfigDir + 'OptiScaler.dll', IncludeTrailingPathDelimiter(GameDir) + DllName);
              end;

              // Deploy companion OptiScaler directory from helixsr-scaler if present
              if DirectoryExists(SourceDir + 'helixsr-scaler' + PathDelim + 'OptiScaler') then
                CopyDirectory(SourceDir + 'helixsr-scaler' + PathDelim + 'OptiScaler', IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler');

              // fakenvapi.dll & ini
              if FileExists(SourceDir + 'optiscaler' + PathDelim + 'fakenvapi.dll') then
                SafeCopyFile(SourceDir + 'optiscaler' + PathDelim + 'fakenvapi.dll', IncludeTrailingPathDelimiter(GameDir) + 'fakenvapi.dll')
              else if FileExists(SourceDir + 'fakenvapi.dll') then
                SafeCopyFile(SourceDir + 'fakenvapi.dll', IncludeTrailingPathDelimiter(GameDir) + 'fakenvapi.dll')
              else if FileExists(ConfigDir + 'fakenvapi.dll') then
                SafeCopyFile(ConfigDir + 'fakenvapi.dll', IncludeTrailingPathDelimiter(GameDir) + 'fakenvapi.dll');

              if FileExists(ConfigDir + 'fakenvapi.ini') then
                SafeCopyFile(ConfigDir + 'fakenvapi.ini', IncludeTrailingPathDelimiter(GameDir) + 'fakenvapi.ini')
              else if FileExists(SourceDir + 'optiscaler' + PathDelim + 'fakenvapi.ini') then
                SafeCopyFile(SourceDir + 'optiscaler' + PathDelim + 'fakenvapi.ini', IncludeTrailingPathDelimiter(GameDir) + 'fakenvapi.ini')
              else if FileExists(SourceDir + 'fakenvapi.ini') then
                SafeCopyFile(SourceDir + 'fakenvapi.ini', IncludeTrailingPathDelimiter(GameDir) + 'fakenvapi.ini');

              // Deploy HelixSR folder
              ForceDirectories(IncludeTrailingPathDelimiter(GameDir) + 'HelixSR');
              if FileExists(SourceDir + 'HelixSR' + PathDelim + 'helixsr.dll') then
              begin
                SafeCopyFile(SourceDir + 'HelixSR' + PathDelim + 'helixsr.dll', IncludeTrailingPathDelimiter(GameDir) + 'HelixSR' + PathDelim + 'helixsr.dll');
                SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'HelixSR' + PathDelim + 'helixsr_upscaler.dll');
              end
              else if FileExists(SourceDir + 'HelixSR-fsrfg' + PathDelim + 'amd_fidelityfx_dx12.dll') then
              begin
                SafeCopyFile(SourceDir + 'HelixSR-fsrfg' + PathDelim + 'amd_fidelityfx_dx12.dll', IncludeTrailingPathDelimiter(GameDir) + 'HelixSR' + PathDelim + 'helixsr.dll');
                SafeCopyFile(SourceDir + 'HelixSR-fsrfg' + PathDelim + 'amd_fidelityfx_dx12.dll', IncludeTrailingPathDelimiter(GameDir) + 'HelixSR' + PathDelim + 'helixsr_upscaler.dll');
              end
              else if FileExists(SourceDir + 'amd_fidelityfx_dx12.dll') then
              begin
                SafeCopyFile(SourceDir + 'amd_fidelityfx_dx12.dll', IncludeTrailingPathDelimiter(GameDir) + 'HelixSR' + PathDelim + 'helixsr.dll');
                SafeCopyFile(SourceDir + 'amd_fidelityfx_dx12.dll', IncludeTrailingPathDelimiter(GameDir) + 'HelixSR' + PathDelim + 'helixsr_upscaler.dll');
              end;

              // Deploy helixsr-fg folder for DLSS Frame Generation
              if DirectoryExists(SourceDir + 'HelixSR-fsrfg' + PathDelim + 'helixsr-fg') then
                CopyDirectory(SourceDir + 'HelixSR-fsrfg' + PathDelim + 'helixsr-fg', IncludeTrailingPathDelimiter(GameDir) + 'HelixSR' + PathDelim + 'helixsr-fg')
              else if DirectoryExists(SourceDir + 'helixsr-fg') then
                CopyDirectory(SourceDir + 'helixsr-fg', IncludeTrailingPathDelimiter(GameDir) + 'HelixSR' + PathDelim + 'helixsr-fg');

              if FileExists(SourceDir + 'amd-fsr' + PathDelim + 'amd_fidelityfx_framegeneration_dx12.dll') then
                SafeCopyFile(SourceDir + 'amd-fsr' + PathDelim + 'amd_fidelityfx_framegeneration_dx12.dll', IncludeTrailingPathDelimiter(GameDir) + 'HelixSR' + PathDelim + 'amd_fidelityfx_framegeneration_dx12.dll');
              if FileExists(SourceDir + 'amd-fsr' + PathDelim + 'amd_fidelityfx_upscaler_dx12.amd.dll') then
                SafeCopyFile(SourceDir + 'amd-fsr' + PathDelim + 'amd_fidelityfx_upscaler_dx12.amd.dll', IncludeTrailingPathDelimiter(GameDir) + 'HelixSR' + PathDelim + 'amd_fidelityfx_upscaler_dx12.amd.dll');
              SyncHelixSrIni(ConfigDir, GameDir, SourceDir, False, PreserveIni, UnmanagedIni);

              // Initialize OptiScaler.ini from helixsr-scaler template if present and config not yet initialized
              if FileExists(SourceDir + 'helixsr-scaler' + PathDelim + 'OptiScaler.ini') then
              begin
                if (not FileExists(IncludeTrailingPathDelimiter(ConfigDir) + 'OptiScaler.ini')) or (not PreserveIni) then
                  SafeCopyFile(SourceDir + 'helixsr-scaler' + PathDelim + 'OptiScaler.ini', IncludeTrailingPathDelimiter(ConfigDir) + 'OptiScaler.ini');
              end;

              // OptiScaler.ini & fakenvapi.ini handling
              SyncOptiScalerIni(ConfigDir, GameDir, PreserveIni, UnmanagedIni, UpscalerType, CentralLogDir);
              SyncFakeNvapiIni(ConfigDir, GameDir);

              // Update OptiScaler.ini with HelixSR backend configuration
              if FileExists(IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler.ini') then
              begin
                OptiIni := TIniFile.Create(IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler.ini');
                try
                  if (OptiIni.ReadString('Upscalers', 'Dx12Upscaler', 'auto') = 'auto') or
                     (OptiIni.ReadString('Upscalers', 'Dx12Upscaler', '') = 'fsr31') then
                    OptiIni.WriteString('Upscalers', 'Dx12Upscaler', 'dlss');

                  OptiIni.WriteString('DLSS', 'HelixSR', 'true');
                  OptiIni.WriteString('Plugins', 'LoadAsiPlugins', 'true');

                  // In HelixSR 3.x / HelixSR Scaler 2.1+, helixsr.dll is an NVNGX DLSS DLL.
                  // Forcing FfxDx12Path/FfxDx12SRPath to helixsr.dll causes invalid entrypoint crashes (Fatal Error).
                  // Setting them to auto allows OptiScaler to load its bundled OptiScaler/amd_fidelityfx_upscaler_dx12.dll for FSR.
                  OptiIni.WriteString('Libraries', 'FfxDx12Path', 'auto');
                  OptiIni.WriteString('Libraries', 'FfxDx12SRPath', 'auto');
                  OptiIni.WriteString('Libraries', 'FfxDx12FGPath', 'auto');
                finally
                  OptiIni.Free;
                end;
              end;
            end;
          end
          else if UpscalerType = 1 then
          begin
            // 5a. First copy base OptiScaler files from optiscaler-stable if available
            OptiBaseDir := IncludeTrailingPathDelimiter(GetGOverlayBaseDataPath(BgmodPath)) + 'optiscaler-stable' + PathDelim;
            if FileExists(OptiBaseDir + 'OptiScaler.dll') then
            begin
              Log('Installing base OptiScaler files for DLSS Enabler...');
              SafeCopyFile(OptiBaseDir + 'fakenvapi.dll', IncludeTrailingPathDelimiter(GameDir) + 'fakenvapi.dll');
              SafeCopyFile(OptiBaseDir + 'libxess.dll', IncludeTrailingPathDelimiter(GameDir) + 'libxess.dll');
              if DirectoryExists(OptiBaseDir + 'plugins') then
                CopyDirectory(OptiBaseDir + 'plugins', IncludeTrailingPathDelimiter(GameDir) + 'plugins');
            end;

            // 5b. Overwrite OptiScaler.dll with DLSS Enabler version.dll
            if FileExists(SourceDir + 'version.dll') then
            begin
              Log('Installing DLSS Enabler version.dll as OptiScaler.dll');
              SafeCopyFile(SourceDir + 'version.dll', IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler.dll');
            end
            else if FileExists(SourceDir + 'OptiScaler.dll') then
            begin
              SafeCopyFile(SourceDir + 'OptiScaler.dll', IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler.dll');
            end;

            // 5c. Copy OptiScaler.dll as the target proxy DLL
            Log('Using OptiScaler.dll as proxy DLL ' + DllName);
            SafeCopyFile(IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler.dll', IncludeTrailingPathDelimiter(GameDir) + DllName);
          end
          else if UpscalerType = 4 then
          begin
            Log('Installing DLSS-NR files in game directory...');

            // OptiScaler.dll runtime + proxy DLL (0.0.9 layout -> legacy -> ConfigDir -> OptiBaseDir)
            if FileExists(SourceDir + 'optiscaler' + PathDelim + 'release' + PathDelim + 'OptiScaler.dll') then
            begin
              SafeCopyFile(SourceDir + 'optiscaler' + PathDelim + 'release' + PathDelim + 'OptiScaler.dll', IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler.dll');
              SafeCopyFile(SourceDir + 'optiscaler' + PathDelim + 'release' + PathDelim + 'OptiScaler.dll', IncludeTrailingPathDelimiter(GameDir) + DllName);
            end
            else if FileExists(SourceDir + 'optiscaler' + PathDelim + 'OptiScaler.dll') then
            begin
              SafeCopyFile(SourceDir + 'optiscaler' + PathDelim + 'OptiScaler.dll', IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler.dll');
              SafeCopyFile(SourceDir + 'optiscaler' + PathDelim + 'OptiScaler.dll', IncludeTrailingPathDelimiter(GameDir) + DllName);
            end
            else if FileExists(SourceDir + 'OptiScaler.dll') then
            begin
              SafeCopyFile(SourceDir + 'OptiScaler.dll', IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler.dll');
              SafeCopyFile(SourceDir + 'OptiScaler.dll', IncludeTrailingPathDelimiter(GameDir) + DllName);
            end
            else if FileExists(ConfigDir + 'OptiScaler.dll') then
            begin
              SafeCopyFile(ConfigDir + 'OptiScaler.dll', IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler.dll');
              SafeCopyFile(ConfigDir + 'OptiScaler.dll', IncludeTrailingPathDelimiter(GameDir) + DllName);
            end
            else if FileExists(OptiBaseDir + 'OptiScaler.dll') then
            begin
              SafeCopyFile(OptiBaseDir + 'OptiScaler.dll', IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler.dll');
              SafeCopyFile(OptiBaseDir + 'OptiScaler.dll', IncludeTrailingPathDelimiter(GameDir) + DllName);
            end;

            // DLSS-NR backend library and NGX shims
            if FileExists(SourceDir + 'optiscaler' + PathDelim + 'dlssnr_core.dll') then
              SafeCopyFile(SourceDir + 'optiscaler' + PathDelim + 'dlssnr_core.dll', IncludeTrailingPathDelimiter(GameDir) + 'dlssnr_core.dll')
            else if FileExists(SourceDir + 'dlssnr_core.dll') then
              SafeCopyFile(SourceDir + 'dlssnr_core.dll', IncludeTrailingPathDelimiter(GameDir) + 'dlssnr_core.dll');

            if FileExists(SourceDir + 'optiscaler' + PathDelim + 'nvngx.dll_dlssnr.dll') then
              SafeCopyFile(SourceDir + 'optiscaler' + PathDelim + 'nvngx.dll_dlssnr.dll', IncludeTrailingPathDelimiter(GameDir) + 'nvngx.dll_dlssnr.dll')
            else if FileExists(SourceDir + 'nvngx.dll_dlssnr.dll') then
              SafeCopyFile(SourceDir + 'nvngx.dll_dlssnr.dll', IncludeTrailingPathDelimiter(GameDir) + 'nvngx.dll_dlssnr.dll');

            if FileExists(SourceDir + 'optiscaler' + PathDelim + 'nvngx_dlssnr.dll') then
              SafeCopyFile(SourceDir + 'optiscaler' + PathDelim + 'nvngx_dlssnr.dll', IncludeTrailingPathDelimiter(GameDir) + 'nvngx_dlssnr.dll')
            else if FileExists(SourceDir + 'nvngx_dlssnr.dll') then
              SafeCopyFile(SourceDir + 'nvngx_dlssnr.dll', IncludeTrailingPathDelimiter(GameDir) + 'nvngx_dlssnr.dll');

            // Supporting OptiScaler and plugins directories
            if DirectoryExists(SourceDir + 'optiscaler' + PathDelim + 'release' + PathDelim + 'OptiScaler') then
              CopyDirectory(SourceDir + 'optiscaler' + PathDelim + 'release' + PathDelim + 'OptiScaler', IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler')
            else if DirectoryExists(SourceDir + 'optiscaler' + PathDelim + 'OptiScaler') then
              CopyDirectory(SourceDir + 'optiscaler' + PathDelim + 'OptiScaler', IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler')
            else if DirectoryExists(SourceDir + 'OptiScaler') then
              CopyDirectory(SourceDir + 'OptiScaler', IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler')
            else if DirectoryExists(OptiBaseDir + 'OptiScaler') then
              CopyDirectory(OptiBaseDir + 'OptiScaler', IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler');

            if DirectoryExists(ConfigDir + 'plugins') then
            begin
              if FileExists(SourceDir + 'optiscaler' + PathDelim + 'release' + PathDelim + 'OptiScaler.dll') then
                CopyDirectory(ConfigDir + 'plugins', IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler' + PathDelim + 'plugins')
              else
                CopyDirectory(ConfigDir + 'plugins', IncludeTrailingPathDelimiter(GameDir) + 'plugins');
            end;
            if DirectoryExists(SourceDir + 'optiscaler' + PathDelim + 'plugins') then
              CopyDirectory(SourceDir + 'optiscaler' + PathDelim + 'plugins', IncludeTrailingPathDelimiter(GameDir) + 'plugins')
            else if DirectoryExists(SourceDir + 'plugins') then
              CopyDirectory(SourceDir + 'plugins', IncludeTrailingPathDelimiter(GameDir) + 'plugins');

            // 0.0.9 ASI plugin (dlssnr-amd.asi -> <Game>/OptiScaler/plugins/dlssnr-amd.asi for OptiScaler 0.10+)
            if FileExists(SourceDir + 'optiscaler' + PathDelim + 'asi' + PathDelim + 'dlssnr-amd.asi') then
            begin
              ForceDirectories(IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler' + PathDelim + 'plugins');
              SafeCopyFile(SourceDir + 'optiscaler' + PathDelim + 'asi' + PathDelim + 'dlssnr-amd.asi',
                           IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler' + PathDelim + 'plugins' + PathDelim + 'dlssnr-amd.asi');
            end
            else if FileExists(ConfigDir + 'OptiScaler' + PathDelim + 'plugins' + PathDelim + 'dlssnr-amd.asi') then
            begin
              ForceDirectories(IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler' + PathDelim + 'plugins');
              SafeCopyFile(ConfigDir + 'OptiScaler' + PathDelim + 'plugins' + PathDelim + 'dlssnr-amd.asi',
                           IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler' + PathDelim + 'plugins' + PathDelim + 'dlssnr-amd.asi');
            end;

            // dlssnr-amd runtime directory (weights + Vulkan control layer)
            if DirectoryExists(SourceDir + 'dlssnr-amd') then
              CopyDirectory(SourceDir + 'dlssnr-amd', IncludeTrailingPathDelimiter(GameDir) + 'dlssnr-amd');
            ForceDirectories(IncludeTrailingPathDelimiter(GameDir) + 'dlssnr-amd');

            // 0.1.1+ NR Control helper probe (dlssnr-amd\nr_present_probe.exe)
            if FileExists(SourceDir + 'optiscaler' + PathDelim + 'asi' + PathDelim + 'nr_present_probe.exe') then
              SafeCopyFile(SourceDir + 'optiscaler' + PathDelim + 'asi' + PathDelim + 'nr_present_probe.exe',
                           IncludeTrailingPathDelimiter(GameDir) + 'dlssnr-amd' + PathDelim + 'nr_present_probe.exe')
            else if FileExists(ConfigDir + 'optiscaler' + PathDelim + 'asi' + PathDelim + 'nr_present_probe.exe') then
              SafeCopyFile(ConfigDir + 'optiscaler' + PathDelim + 'asi' + PathDelim + 'nr_present_probe.exe',
                           IncludeTrailingPathDelimiter(GameDir) + 'dlssnr-amd' + PathDelim + 'nr_present_probe.exe')
            else if FileExists(ConfigDir + 'dlssnr-amd' + PathDelim + 'nr_present_probe.exe') then
              SafeCopyFile(ConfigDir + 'dlssnr-amd' + PathDelim + 'nr_present_probe.exe',
                           IncludeTrailingPathDelimiter(GameDir) + 'dlssnr-amd' + PathDelim + 'nr_present_probe.exe');

            // Central neural model weights
            DlssNrModelsDir := IncludeTrailingPathDelimiter(GetGOverlayBaseDataPath(BgmodPath)) + 'dlss-nr-models';
            if FileExists(IncludeTrailingPathDelimiter(DlssNrModelsDir) + 'CC_SILVER_AARDWOLD.bin') then
              SafeCopyFile(IncludeTrailingPathDelimiter(DlssNrModelsDir) + 'CC_SILVER_AARDWOLD.bin', IncludeTrailingPathDelimiter(GameDir) + 'dlssnr-amd' + PathDelim + 'CC_SILVER_AARDWOLD.bin');
            if FileExists(IncludeTrailingPathDelimiter(DlssNrModelsDir) + 'CC_SMALL_FP8.bin') then
              SafeCopyFile(IncludeTrailingPathDelimiter(DlssNrModelsDir) + 'CC_SMALL_FP8.bin', IncludeTrailingPathDelimiter(GameDir) + 'dlssnr-amd' + PathDelim + 'CC_SMALL_FP8.bin');
            if FileExists(IncludeTrailingPathDelimiter(DlssNrModelsDir) + 'dlssnr.bin') then
              SafeCopyFile(IncludeTrailingPathDelimiter(DlssNrModelsDir) + 'dlssnr.bin', IncludeTrailingPathDelimiter(GameDir) + 'dlssnr-amd' + PathDelim + 'dlssnr.bin');
            if FileExists(IncludeTrailingPathDelimiter(DlssNrModelsDir) + 'dlssnr-small.bin') then
              SafeCopyFile(IncludeTrailingPathDelimiter(DlssNrModelsDir) + 'dlssnr-small.bin', IncludeTrailingPathDelimiter(GameDir) + 'dlssnr-amd' + PathDelim + 'dlssnr-small.bin');
            // The networks GOverlay made from them, with the int4 layers' folders
            SyncDlssNrNetworks(GameDir, DlssNrModelsDir, DlssNrInt4Runtime(SourceDir, ConfigDir), True);

            // Vulkan control layer shipped with the runtime
            if DirectoryExists(SourceDir + 'optiscaler' + PathDelim + 'control' + PathDelim + 'layer') then
              CopyDirectory(SourceDir + 'optiscaler' + PathDelim + 'control' + PathDelim + 'layer', IncludeTrailingPathDelimiter(GameDir) + 'dlssnr-amd' + PathDelim + 'control' + PathDelim + 'layer');

            // dlssnr-amd.ini configuration (non-destructive timestamp-aware merge)
            SyncDlssNrOptiScalerIni(GameDir, SourceDir, ConfigDir, PreserveIni, UnmanagedIni);

            // FakeNVAPI for DLSS-NR (NVAPI spoofing on AMD/Intel GPUs)
            if FileExists(ConfigDir + 'fakenvapi.dll') then
              SafeCopyFile(ConfigDir + 'fakenvapi.dll', IncludeTrailingPathDelimiter(GameDir) + 'fakenvapi.dll')
            else if FileExists(SourceDir + 'fakenvapi.dll') then
              SafeCopyFile(SourceDir + 'fakenvapi.dll', IncludeTrailingPathDelimiter(GameDir) + 'fakenvapi.dll')
            else if FileExists(OptiBaseDir + 'fakenvapi.dll') then
              SafeCopyFile(OptiBaseDir + 'fakenvapi.dll', IncludeTrailingPathDelimiter(GameDir) + 'fakenvapi.dll');

            if FileExists(ConfigDir + 'fakenvapi.ini') then
              SafeCopyFile(ConfigDir + 'fakenvapi.ini', IncludeTrailingPathDelimiter(GameDir) + 'fakenvapi.ini')
            else if FileExists(SourceDir + 'fakenvapi.ini') then
              SafeCopyFile(SourceDir + 'fakenvapi.ini', IncludeTrailingPathDelimiter(GameDir) + 'fakenvapi.ini')
            else if FileExists(OptiBaseDir + 'fakenvapi.ini') then
              SafeCopyFile(OptiBaseDir + 'fakenvapi.ini', IncludeTrailingPathDelimiter(GameDir) + 'fakenvapi.ini');

            // OptiScaler.ini handling + enable the DLSS-NR backend
            GameOptiIni := IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler.ini';
            ConfigOptiIni := IncludeTrailingPathDelimiter(ConfigDir) + 'OptiScaler.ini';
            IsNrIni := False;
            if FileExists(GameOptiIni) then
            begin
              OptiIni := TIniFile.Create(GameOptiIni);
              try
                IsNrIni := OptiIni.ValueExists('DlssNr', 'RunBeforeSR');
              finally
                OptiIni.Free;
              end;
            end;
            if not IsNrIni and FileExists(ConfigOptiIni) then
            begin
              OptiIni := TIniFile.Create(ConfigOptiIni);
              try
                IsNrIni := OptiIni.ValueExists('DlssNr', 'RunBeforeSR');
              finally
                OptiIni.Free;
              end;
            end;

            // Decide whether to apply user-facing [DlssNr] keys from bgmod.conf
            // BEFORE SyncOptiScalerIni aligns timestamps.
            if (not FileExists(GameOptiIni)) or (not IsNrIni) then
              ShouldApplyDlssNrOptiKeys := True
            else if UnmanagedIni then
              ShouldApplyDlssNrOptiKeys := False
            else if not PreserveIni then
              ShouldApplyDlssNrOptiKeys := True
            else if FileExists(ConfigOptiIni) and
                    FileAge(ConfigOptiIni, AgeOptiConfig) and
                    FileAge(GameOptiIni, AgeOptiGame) then
              ShouldApplyDlssNrOptiKeys := AgeOptiConfig > AgeOptiGame
            else
              ShouldApplyDlssNrOptiKeys := False;

            if not IsNrIni then
            begin
              if FileExists(SourceDir + 'optiscaler' + PathDelim + 'release' + PathDelim + 'OptiScaler.ini') then
                SafeCopyFile(SourceDir + 'optiscaler' + PathDelim + 'release' + PathDelim + 'OptiScaler.ini', GameOptiIni)
              else if FileExists(SourceDir + 'optiscaler' + PathDelim + 'OptiScaler.ini') then
                SafeCopyFile(SourceDir + 'optiscaler' + PathDelim + 'OptiScaler.ini', GameOptiIni)
              else if FileExists(SourceDir + 'OptiScaler.ini') then
                SafeCopyFile(SourceDir + 'OptiScaler.ini', GameOptiIni);
            end;
            SyncOptiScalerIni(ConfigDir, GameDir, PreserveIni, UnmanagedIni, UpscalerType, CentralLogDir);
            if FileExists(GameOptiIni) then
            begin
              OptiIni := TIniFile.Create(GameOptiIni);
              try
                OptiIni.WriteString('DlssNr', 'Enabled', 'true');
                OptiIni.WriteString('DlssNr', 'WhitePointSource', '1');
                if ShouldApplyDlssNrOptiKeys and FileExists(IncludeTrailingPathDelimiter(ConfigDir) + 'bgmod.conf') then
                begin
                  Ini := TIniFile.Create(IncludeTrailingPathDelimiter(ConfigDir) + 'bgmod.conf');
                  try
                    case Ini.ReadInteger('Config', 'DLSSNR_PASSES', 0) of
                      1: OptiIni.WriteString('DlssNr', 'Passes', '2');
                      2: OptiIni.WriteString('DlssNr', 'Passes', '3');
                    else
                      OptiIni.WriteString('DlssNr', 'Passes', '1');
                    end;
                    if Ini.ReadBool('Config', 'DLSSNR_RUN_BEFORE_SR', False) then
                      OptiIni.WriteString('DlssNr', 'RunBeforeSR', 'true')
                    else
                      OptiIni.WriteString('DlssNr', 'RunBeforeSR', 'false');
                    if Ini.ReadBool('Config', 'DLSSNR_FINISHED_PICTURE', False) then
                      OptiIni.WriteString('DlssNr', 'FinishedPicture', 'true')
                    else
                      OptiIni.WriteString('DlssNr', 'FinishedPicture', 'false');
                    if Ini.ReadBool('Config', 'DLSSNR_SKIN_PROTECTION', False) then
                      OptiIni.WriteString('DlssNr', 'SkinProtection', 'true')
                    else
                      OptiIni.WriteString('DlssNr', 'SkinProtection', 'false');
                  finally
                    Ini.Free;
                  end;
                end;
                if FileExists(IncludeTrailingPathDelimiter(GameDir) + 'dlssnr_core.dll') then
                  OptiIni.WriteString('Libraries', 'NvngxPath', UnixPathToWinePath(IncludeTrailingPathDelimiter(GameDir) + 'dlssnr_core.dll'));
                if FileExists(IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler' + PathDelim + 'plugins' + PathDelim + 'dlssnr-amd.asi') or
                   FileExists(IncludeTrailingPathDelimiter(GameDir) + 'plugins' + PathDelim + 'dlssnr-amd.asi') then
                begin
                  OptiIni.WriteString('Plugins', 'LoadAsiPlugins', 'true');
                  // OptiScaler's default FGShortcutKey (auto) binds End, colliding with NR Control's End key.
                  if SameText(Trim(OptiIni.ReadString('Menu', 'FGShortcutKey', 'auto')), 'auto') or
                     (Trim(OptiIni.ReadString('Menu', 'FGShortcutKey', '')) = '') then
                    OptiIni.WriteString('Menu', 'FGShortcutKey', '-1');
                end;
                OptiIni.WriteString('Log', 'LogToFile', 'true');
                OptiIni.WriteString('Menu', 'OverlayMenu', 'true');
                OptiIni.WriteString('Menu', 'DisableSplash', 'false');
                OptiIni.WriteString('Menu', 'ShortcutKeyRequireCtrl', 'false');
                OptiIni.WriteString('Menu', 'ShortcutKeyRequireAlt', 'false');
              finally
                OptiIni.Free;
              end;
            end;
          end
          else if FileExists(SourceDir + 'renames' + PathDelim + DllName) then
          begin
            Log('Using pre-renamed dll ' + DllName);
            SafeCopyFile(SourceDir + 'renames' + PathDelim + DllName, IncludeTrailingPathDelimiter(GameDir) + DllName);
          end
          else
          begin
            Log('Pre-renamed dll not found, falling back to OptiScaler.dll as ' + DllName);
            SafeCopyFile(SourceDir + 'OptiScaler.dll', IncludeTrailingPathDelimiter(GameDir) + DllName);
          end;
          
          // 6. OptiScaler.ini & fakenvapi.ini Handling
          if UpscalerType <> 4 then
            SyncOptiScalerIni(ConfigDir, GameDir, PreserveIni, UnmanagedIni, UpscalerType, CentralLogDir);
          SyncFakeNvapiIni(ConfigDir, GameDir);
            
          // 7. Copy plugins/ folder if it exists
          if DirectoryExists(SourceDir + 'plugins') then
          begin
            Log('Installing ASI plugins directory...');
            CopyDirectory(SourceDir + 'plugins', IncludeTrailingPathDelimiter(GameDir) + 'plugins');
          end;
          
          // 7b. Copy D3D12_OptiScaler/ folder if it exists
          if DirectoryExists(SourceDir + 'D3D12_OptiScaler') then
          begin
            Log('Installing D3D12_OptiScaler directory...');
            CopyDirectory(SourceDir + 'D3D12_OptiScaler', IncludeTrailingPathDelimiter(GameDir) + 'D3D12_OptiScaler');
          end
          else if DirectoryExists(SourceDir + 'D3D12_Optiscaler') then
          begin
            Log('Installing D3D12_Optiscaler directory...');
            CopyDirectory(SourceDir + 'D3D12_Optiscaler', IncludeTrailingPathDelimiter(GameDir) + 'D3D12_OptiScaler');
          end;

          // 7c. Copy OptiScaler/ directory if it exists (DLSS Enabler)
          if DirectoryExists(SourceDir + 'OptiScaler') then
          begin
            Log('Installing OptiScaler directory...');
            CopyDirectory(SourceDir + 'OptiScaler', IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler');
          end;
          
          // 8. Copy supporting libraries
          SafeCopyFile(SourceDir + 'libxess.dll', IncludeTrailingPathDelimiter(GameDir) + 'libxess.dll');
          SafeCopyFile(SourceDir + 'libxess_dx11.dll', IncludeTrailingPathDelimiter(GameDir) + 'libxess_dx11.dll');
          SafeCopyFile(SourceDir + 'libxess_fg.dll', IncludeTrailingPathDelimiter(GameDir) + 'libxess_fg.dll');
          SafeCopyFile(SourceDir + 'libxell.dll', IncludeTrailingPathDelimiter(GameDir) + 'libxell.dll');
          SafeCopyFile(SourceDir + 'amd_fidelityfx_loader_dx12.dll', IncludeTrailingPathDelimiter(GameDir) + 'amd_fidelityfx_loader_dx12.dll');
          if FileExists(SourceDir + 'amd_fidelityfx_dx12.dll') then
            SafeCopyFile(SourceDir + 'amd_fidelityfx_dx12.dll', IncludeTrailingPathDelimiter(GameDir) + 'amd_fidelityfx_dx12.dll')
          else if FileExists(SourceDir + 'amd_fidelityfx_loader_dx12.dll') then
            SafeCopyFile(SourceDir + 'amd_fidelityfx_loader_dx12.dll', IncludeTrailingPathDelimiter(GameDir) + 'amd_fidelityfx_loader_dx12.dll');
          SafeCopyFile(SourceDir + 'amd_fidelityfx_framegeneration_dx12.dll', IncludeTrailingPathDelimiter(GameDir) + 'amd_fidelityfx_framegeneration_dx12.dll');
          if UpscalerType <> 3 then
          begin
            // Purge previous FSR4 DLL variants so switching between SDK and driver builds leaves no orphans.
            SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'amd_fidelityfx_upscaler_dx12.dll');
            SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'amdxcffx64.dll');
            SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'amdvkffx64.dll');

            FsrVariantCopied := False;
            if FileExists(ConfigDir + 'amd_fidelityfx_upscaler_dx12.dll') then
            begin
              SafeCopyFile(ConfigDir + 'amd_fidelityfx_upscaler_dx12.dll', IncludeTrailingPathDelimiter(GameDir) + 'amd_fidelityfx_upscaler_dx12.dll');
              FsrVariantCopied := True;
            end;
            if FileExists(ConfigDir + 'amdxcffx64.dll') then
            begin
              SafeCopyFile(ConfigDir + 'amdxcffx64.dll', IncludeTrailingPathDelimiter(GameDir) + 'amdxcffx64.dll');
              FsrVariantCopied := True;
            end;
            if FileExists(ConfigDir + 'amdvkffx64.dll') then
            begin
              SafeCopyFile(ConfigDir + 'amdvkffx64.dll', IncludeTrailingPathDelimiter(GameDir) + 'amdvkffx64.dll');
              FsrVariantCopied := True;
            end;
            if not FsrVariantCopied then
              SafeCopyFile(SourceDir + 'amd_fidelityfx_upscaler_dx12.dll', IncludeTrailingPathDelimiter(GameDir) + 'amd_fidelityfx_upscaler_dx12.dll');
          end
          else
          begin
            // For HelixSR: HLX FSR 4 is placed inside OptiScaler/amd_fidelityfx_upscaler_dx12.dll.
            // Do NOT overwrite native root FSR DLLs. If native backups exist in BackupsDir, restore them to root.
            if (BackupsDir <> '') and FileExists(IncludeTrailingPathDelimiter(BackupsDir) + 'amd_fidelityfx_upscaler_dx12.dll') then
              SafeCopyFile(IncludeTrailingPathDelimiter(BackupsDir) + 'amd_fidelityfx_upscaler_dx12.dll', IncludeTrailingPathDelimiter(GameDir) + 'amd_fidelityfx_upscaler_dx12.dll');
            if (BackupsDir <> '') and FileExists(IncludeTrailingPathDelimiter(BackupsDir) + 'amd_fidelityfx_dx12.dll') then
              SafeCopyFile(IncludeTrailingPathDelimiter(BackupsDir) + 'amd_fidelityfx_dx12.dll', IncludeTrailingPathDelimiter(GameDir) + 'amd_fidelityfx_dx12.dll');
            if (BackupsDir <> '') and FileExists(IncludeTrailingPathDelimiter(BackupsDir) + 'amd_fidelityfx_framegeneration_dx12.dll') then
              SafeCopyFile(IncludeTrailingPathDelimiter(BackupsDir) + 'amd_fidelityfx_framegeneration_dx12.dll', IncludeTrailingPathDelimiter(GameDir) + 'amd_fidelityfx_framegeneration_dx12.dll');
          end;
          SafeCopyFile(SourceDir + 'amd_fidelityfx_vk.dll', IncludeTrailingPathDelimiter(GameDir) + 'amd_fidelityfx_vk.dll');
          SafeCopyFile(SourceDir + 'nvngx.dll', IncludeTrailingPathDelimiter(GameDir) + 'nvngx.dll');
          SafeCopyFile(SourceDir + 'nvngx_dlss.dll', IncludeTrailingPathDelimiter(GameDir) + 'nvngx_dlss.dll');
          SafeCopyFile(SourceDir + 'nvngx_dlssd.dll', IncludeTrailingPathDelimiter(GameDir) + 'nvngx_dlssd.dll');
          SafeCopyFile(SourceDir + 'nvngx_dlssg.dll', IncludeTrailingPathDelimiter(GameDir) + 'nvngx_dlssg.dll');
          
          // Streamline SDK libraries
          for i := 0 to High(StreamlineDlls) do
            SafeCopyFile(SourceDir + StreamlineDlls[i], IncludeTrailingPathDelimiter(GameDir) + StreamlineDlls[i]);
          
          // 9. Copy Nukem FG
          SafeCopyFile(SourceDir + 'dlssg_to_fsr3_amd_is_better.dll', IncludeTrailingPathDelimiter(GameDir) + 'dlssg_to_fsr3_amd_is_better.dll');
          
          // 10. Copy FakeNVAPI
          SafeCopyFile(SourceDir + 'fakenvapi.dll', IncludeTrailingPathDelimiter(GameDir) + 'fakenvapi.dll');
          if FileExists(ConfigDir + 'fakenvapi.ini') then
            SafeCopyFile(ConfigDir + 'fakenvapi.ini', IncludeTrailingPathDelimiter(GameDir) + 'fakenvapi.ini')
          else
            SafeCopyFile(SourceDir + 'fakenvapi.ini', IncludeTrailingPathDelimiter(GameDir) + 'fakenvapi.ini');
          
          // 11. Copy uninstaller
          SafeCopyFile(SourceDir + 'bgmod-uninstaller', IncludeTrailingPathDelimiter(GameDir) + 'bgmod-uninstaller');
          
          // 12. Copy version file to game folder
          SafeCopyFile(ConfigDir + 'goverlay.vars', IncludeTrailingPathDelimiter(GameDir) + 'goverlay.vars');
          WriteVarToFile(IncludeTrailingPathDelimiter(GameDir) + 'goverlay.vars', 'upscalertype', IntToStr(UpscalerType));
          WriteVarToFile(IncludeTrailingPathDelimiter(GameDir) + 'goverlay.vars', 'proxydll', DllName);

          // Record newly-installed OrigDlls so cleanup only deletes DLLs GOverlay added.
          InstalledDllsList := TStringList.Create;
          try
            InstalledDllsList.CaseSensitive := False;
            InstalledDllsList.Duplicates := dupIgnore;
            while PrevInstalledDlls <> '' do
            begin
              if Pos(',', PrevInstalledDlls) > 0 then
              begin
                EntryItem := Trim(Copy(PrevInstalledDlls, 1, Pos(',', PrevInstalledDlls) - 1));
                Delete(PrevInstalledDlls, 1, Pos(',', PrevInstalledDlls));
              end
              else
              begin
                EntryItem := Trim(PrevInstalledDlls);
                PrevInstalledDlls := '';
              end;
              if (EntryItem <> '') and (InstalledDllsList.IndexOf(EntryItem) < 0) then
                InstalledDllsList.Add(EntryItem);
            end;
            for i := 0 to High(OrigDlls) do
            begin
              if (not OrigDllExistedBefore[i]) and
                 FileExists(IncludeTrailingPathDelimiter(GameDir) + OrigDlls[i]) and
                 (InstalledDllsList.IndexOf(OrigDlls[i]) < 0) then
                InstalledDllsList.Add(OrigDlls[i]);
            end;
            InstalledDllsCsv := '';
            for i := 0 to InstalledDllsList.Count - 1 do
            begin
              if InstalledDllsCsv <> '' then
                InstalledDllsCsv := InstalledDllsCsv + ',';
              InstalledDllsCsv := InstalledDllsCsv + InstalledDllsList[i];
            end;
            if InstalledDllsCsv <> '' then
              WriteVarToFile(IncludeTrailingPathDelimiter(GameDir) + 'goverlay.vars', 'installed_dlls', InstalledDllsCsv);
          finally
            InstalledDllsList.Free;
          end;
        end;
      end
      else
      begin
        Log('OptiScaler is disabled, checking for cleanup...');
        RemoveGOverlayDlssNrDx9Install(GameDir);
        if HasOptiScalerLeftovers(GameDir, DllName) then
        begin
          Log('OptiScaler leftovers detected in game directory, cleaning up...');
          if CentralLogDir <> '' then
            SyncGameDirLogsToCentral(GameDir, CentralLogDir);
          for i := 0 to High(OrigDlls) do
          begin
            if IsNativeGameDll(OrigDlls[i]) or ((BackupsDir <> '') and FileExists(IncludeTrailingPathDelimiter(BackupsDir) + OrigDlls[i])) then
              SafeCleanOrRestore(GameDir, BackupsDir, OrigDlls[i], True)
            else
              SafeCleanOrRestore(GameDir, BackupsDir, OrigDlls[i], False);
          end;
          for i := 0 to High(ProxyDlls) do
          begin
            if GOverlayReshade and (SameText(ProxyDlls[i], ReshadeDllName) or IsReShadeRuntimeName(ProxyDlls[i])) then
              Continue;
            SafeCleanOrRestore(GameDir, BackupsDir, ProxyDlls[i], False);
          end;
          SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler.dll');
          SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler.ini');
          SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler.log');
          SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler.asi');
          if GOverlayReshade then
            RemoveOptiScalerVars(GameDir)
          else
            SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'goverlay.vars');
          SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'nvapi64.dll');
          SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'fakenvapi.ini');
          SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'fakenvapi.log');
          SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'fakenvapi.dll');
          SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'dlssg_to_fsr3_amd_is_better.dll');
          SafeDeleteDirectory(IncludeTrailingPathDelimiter(GameDir) + 'D3D12_OptiScaler');
          SafeDeleteDirectory(IncludeTrailingPathDelimiter(GameDir) + 'HelixSR');
          SafeDeleteDirectory(IncludeTrailingPathDelimiter(GameDir) + 'helixsr-fg');
          SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'helixsr.ini');
          if IsOptiScalerDirExternallyManaged(GameDir) then
            Log('OptiScaler directory is managed externally by Vortex or another mod manager; skipping deletion.')
          else
            SafeDeleteDirectory(IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler');
          CleanDirectory(IncludeTrailingPathDelimiter(ProfileDir) + 'plugins', IncludeTrailingPathDelimiter(GameDir) + 'plugins');
          RemoveDir(IncludeTrailingPathDelimiter(GameDir) + 'plugins');
          SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'bgmod.log');
          SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'MangoHud.conf');
          SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'vkBasalt.conf');
          SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'vkSumi.conf');
          Log('Cleanup of disabled OptiScaler completed.');
        end
        else
          Log('OptiScaler is disabled, no leftovers found.');
      end;
      
      // --- MangoHud Configuration Copy ---
      RedirectedMangoPath := '';
      if GOverlayMangoHud then
      begin
        if (not IsPerGameProfile) and (GameKey <> '') and (not SameText(GameKey, 'global')) then
        begin
          RedirectedMangoPath := IncludeTrailingPathDelimiter(GameDir) + 'MangoHud.conf';
          RedirectGlobalMangoHudConfig(ProfileDir + 'MangoHud.conf',
            RedirectedMangoPath, CentralLogDir, BaseDataDir);
        end
        else
          SafeCopyFile(ProfileDir + 'MangoHud.conf', IncludeTrailingPathDelimiter(GameDir) + 'MangoHud.conf');
      end
      else
        SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'MangoHud.conf');
        
      // --- vkBasalt Configuration Copy ---
      if GOverlayVkBasalt then
      begin
        SafeCopyFile(ProfileDir + 'vkBasalt.conf', IncludeTrailingPathDelimiter(GameDir) + 'vkBasalt.conf');
        SanitizeVkBasaltConfig(IncludeTrailingPathDelimiter(GameDir) + 'vkBasalt.conf');
      end
      else
        SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'vkBasalt.conf');

      // --- vkSumi Configuration Copy ---
      if GOverlayVkSumi then
        SafeCopyFile(ProfileDir + 'vkSumi.conf', IncludeTrailingPathDelimiter(GameDir) + 'vkSumi.conf')
      else
        SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'vkSumi.conf');

      // --- ReShade Deployment and Configuration ---
      if DlssNrDx9Active then
      begin
        // The DLSS-NR route runs its own ReShade as a Vulkan layer. A second
        // ReShade loaded as a Direct3D proxy would hook the game twice.
        if GOverlayReshade then
          Log('ReShade runs as part of the DLSS-NR route in this game; GOverlay''s ReShade deployment is skipped.');
        VarsFile := IncludeTrailingPathDelimiter(GameDir) + 'goverlay.vars';
        PrevReshadeProxy := ReadVarFromFile(VarsFile, 'reshadeproxy');
        if PrevReshadeProxy <> '' then
        begin
          Log('Removing the ReShade proxy GOverlay installed earlier (' + PrevReshadeProxy + ')...');
          RemoveRecordedReShadeProxy(GameDir, BackupsDir, PrevReshadeProxy);
          RemoveVarFromFile(VarsFile, 'reshadeproxy');
        end;
      end
      else if GOverlayReshade and IsNativeExecutable(TargetExeName) then
      begin
        Log('Native Linux executable detected (' + TargetExeName + '). Skipping ReShade Windows DLL deployment.');
      end
      else if GOverlayReshade then
      begin
        Log('ReShade is enabled. Preparing deployment...');
        ReShadeBinName := SelectReShadeDllName(IncludeTrailingPathDelimiter(GameDir) + TargetExeName);
        ReShadeDataDir := IncludeTrailingPathDelimiter(GetGOverlayBaseDataPath(BgmodPath)) + 'reshade';
        ReShadeSrcDll := IncludeTrailingPathDelimiter(ReShadeDataDir) + 'bin' + PathDelim + ReShadeBinName;

        // Check fallback locations for the selected ReShade DLL if not found in primary directory
        if not FileExists(ReShadeSrcDll) then
        begin
          if (Pos('io.github.benjamimgois.goverlay', BgmodPath) > 0) and
             FileExists(GetUserDir + '.local/share/goverlay/reshade/bin/' + ReShadeBinName) then
          begin
            ReShadeDataDir := GetUserDir + '.local/share/goverlay/reshade';
            ReShadeSrcDll := IncludeTrailingPathDelimiter(ReShadeDataDir) + 'bin' + PathDelim + ReShadeBinName;
          end
          else if FileExists(GetUserDir + '.var/app/io.github.benjamimgois.goverlay/data/goverlay/reshade/bin/' + ReShadeBinName) then
          begin
            ReShadeDataDir := GetUserDir + '.var/app/io.github.benjamimgois.goverlay/data/goverlay/reshade';
            ReShadeSrcDll := IncludeTrailingPathDelimiter(ReShadeDataDir) + 'bin' + PathDelim + ReShadeBinName;
          end;
        end;

        if not FileExists(ReShadeSrcDll) then
          Log('Warning: ' + ReShadeBinName + ' not found in ' + ReShadeSrcDll)
        else
        begin
          // Only the latest name is recorded, so remove the old file first
          if GOverlayOptiscaler and SameText(DllName, ReshadeDllName) then
            TargetReShadeDll := ReShadeBinName
          else
            TargetReShadeDll := ReshadeDllName;
          VarsFile := IncludeTrailingPathDelimiter(GameDir) + 'goverlay.vars';
          PrevReshadeProxy := ReadVarFromFile(VarsFile, 'reshadeproxy');
          if (PrevReshadeProxy <> '') and not SameText(PrevReshadeProxy, TargetReShadeDll) then
          begin
            Log('ReShade moves from ' + PrevReshadeProxy + ' to ' + TargetReShadeDll + '. Removing the old file...');
            RemoveRecordedReShadeProxy(GameDir, BackupsDir, PrevReshadeProxy);
          end;

          if GOverlayOptiscaler and SameText(DllName, ReshadeDllName) then
          begin
            Log('OptiScaler and ReShade both configured for ' + ReshadeDllName + '. Chaining via OptiScaler [ReShade] loader...');
            TargetReShadeDll := ReShadeBinName;
            SafeCopyFile(ReShadeSrcDll, IncludeTrailingPathDelimiter(GameDir) + TargetReShadeDll);

            if FileExists(IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler.ini') then
            begin
              OptiIni := TIniFile.Create(IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler.ini');
              try
                OptiIni.WriteString('ReShade', 'Enabled', 'true');
                OptiIni.WriteString('ReShade', 'Path', TargetReShadeDll);
              finally
                OptiIni.Free;
              end;
              Log('Configured OptiScaler.ini [ReShade] Enabled=true, Path=' + TargetReShadeDll);
            end;
          end
          else
          begin
            TargetReShadeDll := ReshadeDllName;
            Log('Deploying ReShade runtime as ' + TargetReShadeDll + ' into game directory...');
            if not SameText(TargetReShadeDll, PrevUpscalerProxy) then
              SafeBackupFile(GameDir, BackupsDir, TargetReShadeDll);
            if not SameText(PrevReshadeProxy, TargetReShadeDll) then
              BackupBeforeNewReShadeName(GameDir, BackupsDir, TargetReShadeDll, PrevUpscalerProxy);
            SafeCopyFile(ReShadeSrcDll, IncludeTrailingPathDelimiter(GameDir) + TargetReShadeDll);
          end;

          // Check alternative ReShade shaders directory if primary has no shaders folder
          if not DirectoryExists(IncludeTrailingPathDelimiter(ReShadeDataDir) + 'shaders') then
          begin
            if (Pos('io.github.benjamimgois.goverlay', BgmodPath) > 0) and
               DirectoryExists(GetUserDir + '.local/share/goverlay/reshade/shaders') then
              ReShadeDataDir := GetUserDir + '.local/share/goverlay/reshade'
            else if DirectoryExists(GetUserDir + '.var/app/io.github.benjamimgois.goverlay/data/goverlay/reshade/shaders') then
              ReShadeDataDir := GetUserDir + '.var/app/io.github.benjamimgois.goverlay/data/goverlay/reshade';
          end;

          // Generate/update ReShade.ini with Wine paths (avoid overlapping parent+child recursive paths)
          ReShadeShadersDir := IncludeTrailingPathDelimiter(ReShadeDataDir) + 'shaders';
          if DirectoryExists(IncludeTrailingPathDelimiter(ReShadeShadersDir) + 'Shaders') then
            EffectPaths := BuildReShadeSearchPath(IncludeTrailingPathDelimiter(ReShadeShadersDir) + 'Shaders')
          else
            EffectPaths := BuildReShadeSearchPath(ReShadeShadersDir);
          if DirectoryExists(IncludeTrailingPathDelimiter(ReShadeShadersDir) + 'Textures') then
            TexturePaths := BuildReShadeSearchPath(IncludeTrailingPathDelimiter(ReShadeShadersDir) + 'Textures')
          else
            TexturePaths := BuildReShadeSearchPath(ReShadeShadersDir);

          // Support cross-environment discovery: if both Flatpak and Host reshade folders exist, include both
          AltShadersDir := '';
          if (Pos('io.github.benjamimgois.goverlay', ReShadeDataDir) > 0) and
             DirectoryExists(GetUserDir + '.local/share/goverlay/reshade/shaders') then
            AltShadersDir := GetUserDir + '.local/share/goverlay/reshade/shaders'
          else if (Pos('io.github.benjamimgois.goverlay', ReShadeDataDir) = 0) and
                  DirectoryExists(GetUserDir + '.var/app/io.github.benjamimgois.goverlay/data/goverlay/reshade/shaders') then
            AltShadersDir := GetUserDir + '.var/app/io.github.benjamimgois.goverlay/data/goverlay/reshade/shaders';

          if AltShadersDir <> '' then
          begin
            if DirectoryExists(IncludeTrailingPathDelimiter(AltShadersDir) + 'Shaders') then
              EffectPaths := EffectPaths + ',' +
                             BuildReShadeSearchPath(IncludeTrailingPathDelimiter(AltShadersDir) + 'Shaders')
            else
              EffectPaths := EffectPaths + ',' + BuildReShadeSearchPath(AltShadersDir);
            if DirectoryExists(IncludeTrailingPathDelimiter(AltShadersDir) + 'Textures') then
              TexturePaths := TexturePaths + ',' +
                              BuildReShadeSearchPath(IncludeTrailingPathDelimiter(AltShadersDir) + 'Textures')
            else
              TexturePaths := TexturePaths + ',' + BuildReShadeSearchPath(AltShadersDir);
          end;

          OverlayKey := '36,0,0,0';
          if FileExists(IncludeTrailingPathDelimiter(ReShadeDataDir) + 'ReShade.ini') then
          begin
            GlobalReShadeIni := TIniFile.Create(IncludeTrailingPathDelimiter(ReShadeDataDir) + 'ReShade.ini');
            try
              OverlayKey := GlobalReShadeIni.ReadString('INPUT', 'KeyOverlay',
                GlobalReShadeIni.ReadString('GENERAL', 'KeyOverlay', '36,0,0,0'));
            finally
              GlobalReShadeIni.Free;
            end;
          end;

          ReShadeIniFile := IncludeTrailingPathDelimiter(GameDir) + 'ReShade.ini';
          GameReShadeIni := TIniFile.Create(ReShadeIniFile);
          try
            GameReShadeIni.WriteString('GENERAL', 'EffectSearchPaths', EffectPaths);
            GameReShadeIni.WriteString('GENERAL', 'TextureSearchPaths', TexturePaths);
            if GameReShadeIni.ReadString('GENERAL', 'PresetPath', '') = '' then
              GameReShadeIni.WriteString('GENERAL', 'PresetPath', '.\ReShadePreset.ini');
            if GameReShadeIni.ReadString('INPUT', 'KeyOverlay', '') = '' then
              GameReShadeIni.WriteString('INPUT', 'KeyOverlay', OverlayKey);
            if GameReShadeIni.ReadString('GENERAL', 'KeyOverlay', '') = '' then
              GameReShadeIni.WriteString('GENERAL', 'KeyOverlay', OverlayKey);
          finally
            GameReShadeIni.Free;
          end;
          Log('Generated/updated ReShade.ini with Wine paths.');

          VarsFile := IncludeTrailingPathDelimiter(GameDir) + 'goverlay.vars';
          WriteVarToFile(VarsFile, 'reshadeproxy', TargetReShadeDll);
          Log('Recorded reshadeproxy=' + TargetReShadeDll + ' in goverlay.vars');
        end;
      end
      else
      begin
        VarsFile := IncludeTrailingPathDelimiter(GameDir) + 'goverlay.vars';
        PrevReshadeProxy := ReadVarFromFile(VarsFile, 'reshadeproxy');
        if PrevReshadeProxy <> '' then
        begin
          Log('ReShade is disabled. Removing previously recorded proxy ' + PrevReshadeProxy + '...');
          RemoveRecordedReShadeProxy(GameDir, BackupsDir, PrevReshadeProxy);
          RemoveVarFromFile(VarsFile, 'reshadeproxy');
          SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'ReShade.ini');
        end;
        if FileExists(IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler.ini') then
        begin
          OptiIni := TIniFile.Create(IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler.ini');
          try
            OptiIni.WriteString('ReShade', 'Enabled', 'false');
          finally
            OptiIni.Free;
          end;
        end;
      end;
    end;
  end;
  
  // Set up Environment Variables
  Log('Exporting environment variables...');
  
  // Initialize EnvStrings with current environment from envp
  EnvCount := 0;
  while envp[EnvCount] <> nil do
  begin
    EnvStrings.Add(StrPas(envp[EnvCount]));
    Inc(EnvCount);
  end;
  RestoreTimezoneEnv(EnvStrings);

  // Guarantee PATH is present in EnvStrings for subprocesses and detached helpers
  if GetEnvVarFromList(EnvStrings, 'PATH') = '' then
  begin
    Val := GetEnvironmentVariable('PATH');
    if Val <> '' then
      SetEnvVarInList(EnvStrings, 'PATH', Val);
  end;
  
  // Export environment variables read from bgmod.conf [Env] section
  HasGamePerformance := False;
  for i := 0 to EnvList.Count - 1 do
  begin
    Line := EnvList[i];
    if SameText(Trim(Line), 'game-performance') or SameText(Trim(Line), 'game-performance=1') or
       SameText(Copy(Trim(Line), 1, 17), 'game-performance=') then
    begin
      HasGamePerformance := True;
      Continue;
    end;
    p := Pos('=', Line);
    if p > 0 then
    begin
      Key := Copy(Line, 1, p - 1);
      Val := Copy(Line, p + 1, MaxInt);
      if SameText(Key, 'game-performance') then
      begin
        HasGamePerformance := True;
        Continue;
      end;
      // Always export DXIL_SPIRV_CONFIG and MANGOHUD_CONFIGFILE.
      // Export LSFG_* / LSFGVK_* environment variables if GOverlayLossless is enabled.
      // Other environment variables are exported if GOverlayTweaks is enabled.
      if ((Key = 'MANGOHUD_CONFIGFILE') and (GOverlayMangoHudBackend <> 'next')) or (Key = 'DXIL_SPIRV_CONFIG') or
         (GOverlayLossless and ((Pos('LSFG_', Key) = 1) or (Pos('LSFGVK_', Key) = 1))) or
         GOverlayTweaks then
      begin
        SetEnvVarInList(EnvStrings, Key, Val);
        Log('Export [Env]: ' + Key + '=' + Val);
      end;
    end;
  end;
  
  // Export explicit config flags
  if GOverlayMangoHud then
  begin
    if GOverlayMangoHudBackend = 'next' then
    begin
      SetEnvVarInList(EnvStrings, 'MANGOHUD_NEXT', '1');
      SetEnvVarInList(EnvStrings, 'DISABLE_MANGOHUD', '1');
      RemoveEnvVarFromList(EnvStrings, 'MANGOHUD');
      RemoveEnvVarFromList(EnvStrings, 'MANGOHUD_CONFIGFILE');
      Log('Export: MANGOHUD_NEXT=1, DISABLE_MANGOHUD=1');
      if (Pos('cs2.sh', ParamStr(StartArgIdx)) = 0) and (Pos('RiseOfTheTombRaider.sh', ParamStr(StartArgIdx)) = 0) and
         ((InsertAfter <= 0) or ((Pos('cs2.sh', ParamStr(InsertAfter)) = 0) and (Pos('RiseOfTheTombRaider.sh', ParamStr(InsertAfter)) = 0))) then
      begin
        PreloadVal := GetEnvVarFromList(EnvStrings, 'LD_PRELOAD');
        if Pos('libMangoHud-next.so', PreloadVal) = 0 then
        begin
          if PreloadVal <> '' then
            PreloadVal := PreloadVal + ':libMangoHud-next.so'
          else
            PreloadVal := 'libMangoHud-next.so';
          SetEnvVarInList(EnvStrings, 'LD_PRELOAD', PreloadVal);
          Log('Export: LD_PRELOAD=' + PreloadVal);
        end;
      end;
    end
    else
    begin
      SetEnvVarInList(EnvStrings, 'MANGOHUD', '1');
      SetEnvVarInList(EnvStrings, 'DISABLE_MANGOHUD_NEXT', '1');
      Log('Export: MANGOHUD=1, DISABLE_MANGOHUD_NEXT=1');
      if (not IsPerGameProfile) and (GameKey <> '') and (not SameText(GameKey, 'global')) then
      begin
        if (RedirectedMangoPath = '') or (not FileExists(RedirectedMangoPath)) then
        begin
          if StateDir <> '' then
          begin
            RedirectedMangoPath := StateDir + 'MangoHud.conf';
            RedirectGlobalMangoHudConfig(ProfileDir + 'MangoHud.conf',
              RedirectedMangoPath, CentralLogDir, BaseDataDir);
          end;
        end;
        if (RedirectedMangoPath <> '') and FileExists(RedirectedMangoPath) then
        begin
          SetEnvVarInList(EnvStrings, 'MANGOHUD_CONFIGFILE', RedirectedMangoPath);
          Log('Export (redirected global): MANGOHUD_CONFIGFILE=' + RedirectedMangoPath);
        end;
      end;
    end;
  end
  else
  begin
    SetEnvVarInList(EnvStrings, 'MANGOHUD', '0');
    SetEnvVarInList(EnvStrings, 'DISABLE_MANGOHUD', '1');
    SetEnvVarInList(EnvStrings, 'DISABLE_MANGOHUD_NEXT', '1');
  end;
  if GOverlayVkBasalt then
  begin
    SetEnvVarInList(EnvStrings, 'ENABLE_VKBASALT', '1');
    Log('Export: ENABLE_VKBASALT=1');
    SetEnvVarInList(EnvStrings, 'VKBASALT_LOG_LEVEL', 'info');
    Log('Export: VKBASALT_LOG_LEVEL=info');
    if CentralLogDir <> '' then
    begin
      SetEnvVarInList(EnvStrings, 'VKBASALT_LOG_FILE', IncludeTrailingPathDelimiter(CentralLogDir) + 'vkbasalt.log');
      Log('Export: VKBASALT_LOG_FILE=' + IncludeTrailingPathDelimiter(CentralLogDir) + 'vkbasalt.log');
    end;
  end;
  if GOverlayVkPost then
  begin
    SetEnvVarInList(EnvStrings, 'ENABLE_VKPOST', '1');
    SetEnvVarInList(EnvStrings, 'ENABLE_VKBASALT', '0');
    SetEnvVarInList(EnvStrings, 'DISABLE_VKBASALT', '1');
    Log('Export: ENABLE_VKPOST=1 (vkBasalt disabled)');
    if FileExists(IncludeTrailingPathDelimiter(ConfigDir) + 'vkPost.conf') then
    begin
      SetEnvVarInList(EnvStrings, 'VKPOST_CONFIG_FILE', IncludeTrailingPathDelimiter(ConfigDir) + 'vkPost.conf');
      Log('Export: VKPOST_CONFIG_FILE=' + IncludeTrailingPathDelimiter(ConfigDir) + 'vkPost.conf');
    end
    else if FileExists(IncludeTrailingPathDelimiter(GameDir) + 'vkPost.conf') then
    begin
      SetEnvVarInList(EnvStrings, 'VKPOST_CONFIG_FILE', IncludeTrailingPathDelimiter(GameDir) + 'vkPost.conf');
      Log('Export: VKPOST_CONFIG_FILE=' + IncludeTrailingPathDelimiter(GameDir) + 'vkPost.conf');
    end;
    if CentralLogDir <> '' then
    begin
      SetEnvVarInList(EnvStrings, 'VKPOST_LOG_LEVEL', 'info');
      SetEnvVarInList(EnvStrings, 'VKPOST_LOG_FILE', IncludeTrailingPathDelimiter(CentralLogDir) + 'vkpost.log');
    end;
    // Automatically inject libvkpost-gl.so for native Linux games outside Flatpak
    if IsNativeExecutable(TargetExeName) and (GetEnvironmentVariable('FLATPAK_ID') = '') then
    begin
      PreloadVal := GetEnvVarFromList(EnvStrings, 'LD_PRELOAD');
      if Pos('libvkpost-gl.so', PreloadVal) = 0 then
      begin
        if FileExists(IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME')) + '.local/lib/vkpost-gl/lib64/libvkpost-gl.so') or
           FileExists(IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME')) + '.local/lib/vkpost-gl/lib/libvkpost-gl.so') or
           FileExists(IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME')) + '.local/lib/vkpost-gl/lib/x86_64-linux-gnu/libvkpost-gl.so') or
           FileExists(IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME')) + '.local/lib/vkpost-gl/lib/aarch64-linux-gnu/libvkpost-gl.so') then
        begin
          if PreloadVal <> '' then
            PreloadVal := IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME')) + '.local/lib/vkpost-gl/$LIB/libvkpost-gl.so:' + PreloadVal
          else
            PreloadVal := IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME')) + '.local/lib/vkpost-gl/$LIB/libvkpost-gl.so';
          SetEnvVarInList(EnvStrings, 'LD_PRELOAD', PreloadVal);
          Log('Export: LD_PRELOAD += user libvkpost-gl.so ($LIB)');
        end
        else if FileExists('/usr/lib/vkpost/libvkpost-gl.so') or FileExists('/usr/lib64/vkpost/libvkpost-gl.so') then
        begin
          if PreloadVal <> '' then
            PreloadVal := '/usr/$LIB/vkpost/libvkpost-gl.so:' + PreloadVal
          else
            PreloadVal := '/usr/$LIB/vkpost/libvkpost-gl.so';
          SetEnvVarInList(EnvStrings, 'LD_PRELOAD', PreloadVal);
          Log('Export: LD_PRELOAD += system libvkpost-gl.so ($LIB)');
        end
        else if FileExists('/usr/lib/libvkpost-gl.so') or
                FileExists('/usr/lib64/libvkpost-gl.so') or
                FileExists('/usr/lib/x86_64-linux-gnu/libvkpost-gl.so') or
                FileExists('/usr/lib/aarch64-linux-gnu/libvkpost-gl.so') then
        begin
          if PreloadVal <> '' then
            PreloadVal := 'libvkpost-gl.so:' + PreloadVal
          else
            PreloadVal := 'libvkpost-gl.so';
          SetEnvVarInList(EnvStrings, 'LD_PRELOAD', PreloadVal);
          Log('Export: LD_PRELOAD += libvkpost-gl.so');
        end;
      end;
    end;
  end;
  if GOverlayVkSumi then
  begin
    SetEnvVarInList(EnvStrings, 'ENABLE_VKSUMI', '1');
    Log('Export: ENABLE_VKSUMI=1');
    SetEnvVarInList(EnvStrings, 'VKSUMI_DEBUG', '1');
    Log('Export: VKSUMI_DEBUG=1');
    if FileExists(IncludeTrailingPathDelimiter(GameDir) + 'vkSumi.conf') then
    begin
      SetEnvVarInList(EnvStrings, 'VKSUMI_CONFIG_FILE', IncludeTrailingPathDelimiter(GameDir) + 'vkSumi.conf');
      Log('Export: VKSUMI_CONFIG_FILE=' + IncludeTrailingPathDelimiter(GameDir) + 'vkSumi.conf');
    end
    else if FileExists(ProfileDir + 'vkSumi.conf') then
    begin
      SetEnvVarInList(EnvStrings, 'VKSUMI_CONFIG_FILE', ProfileDir + 'vkSumi.conf');
      Log('Export: VKSUMI_CONFIG_FILE=' + ProfileDir + 'vkSumi.conf');
    end;
  end;
  if GOverlayVkNemu then
  begin
    SetEnvVarInList(EnvStrings, 'VKNEMU', '1');
    Log('Export: VKNEMU=1');
    SetEnvVarInList(EnvStrings, 'VKNEMU_IDLE_FPS', VkNemuIdleFps);
    Log('Export: VKNEMU_IDLE_FPS=' + VkNemuIdleFps);
    SetEnvVarInList(EnvStrings, 'VKNEMU_TIMEOUT', VkNemuTimeout);
    Log('Export: VKNEMU_TIMEOUT=' + VkNemuTimeout);
    SetEnvVarInList(EnvStrings, 'VKNEMU_UNFOCUSED', VkNemuUnfocused);
    Log('Export: VKNEMU_UNFOCUSED=' + VkNemuUnfocused);
    SetEnvVarInList(EnvStrings, 'VKNEMU_INPUT', VkNemuInput);
    Log('Export: VKNEMU_INPUT=' + VkNemuInput);
    SetEnvVarInList(EnvStrings, 'VKNEMU_DELAY', VkNemuDelay);
    Log('Export: VKNEMU_DELAY=' + VkNemuDelay);
  end
  else
  begin
    SetEnvVarInList(EnvStrings, 'DISABLE_VKNEMU', '1');
    Log('Export: DISABLE_VKNEMU=1');
  end;
  if GOverlayLossless and (InterpolationMethod = 'lsfg') then
  begin
    SetEnvVarInList(EnvStrings, 'ENABLE_LSFGVK', '1');
    Log('Export: ENABLE_LSFGVK=1');
  end
  else if not GOverlayLossless then
  begin
    SetEnvVarInList(EnvStrings, 'DISABLE_LSFGVK', '1');
    Log('Export: DISABLE_LSFGVK=1');
  end;
  if DlssNrDx9Active then
  begin
    // The route's own Vulkan loader (vulkan-1.dll, winevulkan.dll) loads ReShade
    // as a layer; Direct3D 8 games also need DXVK's d3d8.dll (copied as d3d8.dll).
    CurrentOverrides := GetEnvVarFromList(EnvStrings, 'WINEDLLOVERRIDES');
    NewOverrides := AddDllOverride(CurrentOverrides, 'winevulkan', 'n,b');
    NewOverrides := AddDllOverride(NewOverrides, 'vulkan-1', 'n,b');
    if (DlssNrDx9Api = gapiDX8) and FileExists(IncludeTrailingPathDelimiter(GameDir) + 'd3d8.dll') then
      NewOverrides := AddDllOverride(NewOverrides, 'd3d8', 'n,b');
    if NewOverrides <> CurrentOverrides then
    begin
      SetEnvVarInList(EnvStrings, 'WINEDLLOVERRIDES', NewOverrides);
      Log('Export WINEDLLOVERRIDES=' + NewOverrides);
    end;

    // Wine draws the parts it renders itself (DirectDraw, video playback,
    // dxdiagn) with wined3d. ReShade, loaded in the same process, hooks
    // wined3d's OpenGL context (stack overflow) or Vulkan instance (destroyed
    // under it: crash). The game itself draws with DXVK, so wined3d is set to
    // its no-3D renderer, unless the user set a renderer in [Env].
    WineD3DConfig := GetEnvVarFromList(EnvStrings, 'WINE_D3D_CONFIG');
    if Pos('renderer=', LowerCase(WineD3DConfig)) = 0 then
    begin
      if WineD3DConfig <> '' then
        WineD3DConfig := WineD3DConfig + ';renderer=gdi'
      else
        WineD3DConfig := 'renderer=gdi';
      SetEnvVarInList(EnvStrings, 'WINE_D3D_CONFIG', WineD3DConfig);
      Log('Export WINE_D3D_CONFIG=' + WineD3DConfig);
    end;

    // CC_SILVER_AARDWOLD_OPTIMIZED's int4 layers need DLSSNR-AMD's host Vulkan
    // layer (it turns on VK_KHR_pipeline_binary on the game's device), as
    // install.sh's launch line has it; the OptiScaler route's NR plugin does
    // that itself. Always on, so any network can be switched to in game.
    Int4LayerDir := IncludeTrailingPathDelimiter(GameDir) + 'dlssnr-amd' + PathDelim + 'int4' + PathDelim + 'layer';
    if (FileExists(IncludeTrailingPathDelimiter(GameDir) + 'dlssnr-amd' + PathDelim + DLSSNR_INT4_WEIGHTS) or
        FileExists(IncludeTrailingPathDelimiter(GameDir) + 'dlssnr-amd' + PathDelim + DLSSNR_SMALL_INT4_WEIGHTS)) and
       DirectoryExists(Int4LayerDir) then
    begin
      VkLayerPath := GetEnvVarFromList(EnvStrings, 'VK_ADD_LAYER_PATH');
      if VkLayerPath <> '' then
        VkLayerPath := VkLayerPath + ':' + Int4LayerDir
      else
        VkLayerPath := Int4LayerDir;
      SetEnvVarInList(EnvStrings, 'VK_ADD_LAYER_PATH', VkLayerPath);
      Log('Export VK_ADD_LAYER_PATH=' + VkLayerPath);

      VkInstanceLayers := GetEnvVarFromList(EnvStrings, 'VK_INSTANCE_LAYERS');
      if Pos(DLSSNR_INT4_LAYER, VkInstanceLayers) = 0 then
      begin
        if VkInstanceLayers <> '' then
          VkInstanceLayers := VkInstanceLayers + ':' + DLSSNR_INT4_LAYER
        else
          VkInstanceLayers := DLSSNR_INT4_LAYER;
        SetEnvVarInList(EnvStrings, 'VK_INSTANCE_LAYERS', VkInstanceLayers);
        Log('Export VK_INSTANCE_LAYERS=' + VkInstanceLayers);
      end;
    end;
  end
  else if DlssNrDx9Route then
    Log('DLSS-NR is not installed in this 32-bit game; no DLSS-NR environment exported.')
  else if GOverlayOptiscaler and not IsNativeExecutable(TargetExeName) then
  begin
    DllBase := ChangeFileExt(DllName, '');
    CurrentOverrides := GetEnvVarFromList(EnvStrings, 'WINEDLLOVERRIDES');
    if CurrentOverrides <> '' then
      NewOverrides := CurrentOverrides + ';' + DllBase + '=n,b'
    else
      NewOverrides := DllBase + '=n,b';
    if (UpscalerType = 3) and (HelixSrNativeDlss = 1) then
    begin
      if Pos('nvngx=', NewOverrides) = 0 then
        NewOverrides := NewOverrides + ';nvngx=n,b';
    end;
    if UpscalerType <> 3 then
    begin
      ActiveFsrVer := Trim(ReadVarFromFile(IncludeTrailingPathDelimiter(ConfigDir) + 'goverlay.vars', 'fsrversion'));
      IsPinnedSdkFsr := (ActiveFsrVer <> '') and
                        (not SameText(ActiveFsrVer, 'Latest')) and
                        (not SameText(ActiveFsrVer, 'Latest (FP8)')) and
                        (not FileExists(IncludeTrailingPathDelimiter(ConfigDir) + 'amdxcffx64.dll')) and
                        (not FileExists(IncludeTrailingPathDelimiter(ConfigDir) + 'amdvkffx64.dll'));
      if IsPinnedSdkFsr then
      begin
        RemoveEnvVarFromList(EnvStrings, 'PROTON_FSR4_UPGRADE');
        RemoveEnvVarFromList(EnvStrings, 'PROTON_FSR4_RDNA3_UPGRADE');
        NewOverrides := AddDllOverride(NewOverrides, 'amdxcffx64', '');
        Log('Pinned SDK FSR4 (' + ActiveFsrVer + ') active: disabled PROTON_FSR4_UPGRADE and system amdxcffx64 override.');
      end;
    end;
    SetEnvVarInList(EnvStrings, 'WINEDLLOVERRIDES', NewOverrides);
    Log('Export WINEDLLOVERRIDES=' + NewOverrides);

    // DLSS-NR installs a custom Vulkan implicit layer; expose it to the loader.
    if (UpscalerType = 4) and
       DirectoryExists(IncludeTrailingPathDelimiter(GameDir) + 'dlssnr-amd' + PathDelim + 'control' + PathDelim + 'layer') then
    begin
      VkLayerPath := GetEnvVarFromList(EnvStrings, 'VK_ADD_LAYER_PATH');
      if VkLayerPath <> '' then
        VkLayerPath := VkLayerPath + ':' + IncludeTrailingPathDelimiter(GameDir) + 'dlssnr-amd' + PathDelim + 'control' + PathDelim + 'layer'
      else
        VkLayerPath := IncludeTrailingPathDelimiter(GameDir) + 'dlssnr-amd' + PathDelim + 'control' + PathDelim + 'layer';
      SetEnvVarInList(EnvStrings, 'VK_ADD_LAYER_PATH', VkLayerPath);
      Log('Export VK_ADD_LAYER_PATH=' + VkLayerPath);

      VkInstanceLayers := GetEnvVarFromList(EnvStrings, 'VK_INSTANCE_LAYERS');
      if VkInstanceLayers <> '' then
        VkInstanceLayers := VkInstanceLayers + ':' + 'VK_LAYER_DLSSNR_control'
      else
        VkInstanceLayers := 'VK_LAYER_DLSSNR_control';
      SetEnvVarInList(EnvStrings, 'VK_INSTANCE_LAYERS', VkInstanceLayers);
      Log('Export VK_INSTANCE_LAYERS=' + VkInstanceLayers);
    end;
  end;

  // Export Flatpak Vulkan implicit layers path so host Vulkan loader finds vkSumi, vkNemu, and companion layers
  if Pos('io.github.benjamimgois.goverlay', BgmodPath) > 0 then
  begin
    FlatpakVulkanDir := ExtractFileDir(ExcludeTrailingPathDelimiter(GetGOverlayBaseDataPath(BgmodPath))) + PathDelim + 'vulkan' + PathDelim + 'implicit_layer.d';
    if DirectoryExists(FlatpakVulkanDir) then
    begin
      VkLayerPath := GetEnvVarFromList(EnvStrings, 'VK_ADD_IMPLICIT_LAYER_PATH');
      if VkLayerPath <> '' then
      begin
        if Pos(FlatpakVulkanDir, VkLayerPath) = 0 then
          VkLayerPath := FlatpakVulkanDir + ':' + VkLayerPath;
      end
      else
        VkLayerPath := FlatpakVulkanDir;
      SetEnvVarInList(EnvStrings, 'VK_ADD_IMPLICIT_LAYER_PATH', VkLayerPath);
      Log('Export VK_ADD_IMPLICIT_LAYER_PATH=' + VkLayerPath);
    end;
  end;

  if GOverlayReshade and not DlssNrDx9Active and not IsNativeExecutable(TargetExeName) then
  begin
    CurrentOverrides := GetEnvVarFromList(EnvStrings, 'WINEDLLOVERRIDES');
    NewOverrides := CurrentOverrides;

    if not (GOverlayOptiscaler and SameText(DllName, ReshadeDllName)) then
    begin
      ReshadeDllBase := ChangeFileExt(ReshadeDllName, '');
      if Pos(ReshadeDllBase + '=', NewOverrides) = 0 then
      begin
        if NewOverrides <> '' then
          NewOverrides := NewOverrides + ';' + ReshadeDllBase + '=n,b'
        else
          NewOverrides := ReshadeDllBase + '=n,b';
      end;
    end;

    // DirectX ReShade transpiles shaders to HLSL and needs native d3dcompiler_47.dll
    // under Wine/Proton (builtin vkd3d-shader fails with E5002 on D3D9 and E5017 on D3D11).
    if (not SameText(ReshadeDllName, 'opengl32.dll')) and (Pos('d3dcompiler_47=', LowerCase(NewOverrides)) = 0) then
    begin
      if NewOverrides <> '' then
        NewOverrides := NewOverrides + ';d3dcompiler_47=n,b'
      else
        NewOverrides := 'd3dcompiler_47=n,b';
    end;

    if NewOverrides <> CurrentOverrides then
    begin
      SetEnvVarInList(EnvStrings, 'WINEDLLOVERRIDES', NewOverrides);
      Log('Export WINEDLLOVERRIDES=' + NewOverrides);
    end;
  end;
  
  if GOverlayLossless then
  begin
    if InterpolationMethod = 'lsfg' then
    begin
      TomlPath := IncludeTrailingPathDelimiter(ConfigDir) + 'conf.toml';
      TomlLines := TStringList.Create;
      try
        // If conf.toml or lsfg.toml already exists, load existing settings from it
        if FileExists(TomlPath) then
          TomlLines.LoadFromFile(TomlPath)
        else if FileExists(IncludeTrailingPathDelimiter(ConfigDir) + 'lsfg.toml') then
          TomlLines.LoadFromFile(IncludeTrailingPathDelimiter(ConfigDir) + 'lsfg.toml');

        for i := 0 to TomlLines.Count - 1 do
        begin
          Line := Trim(TomlLines[i]);
          if (Line = '') or (Line[1] = '#') or (Line[1] = '[') then Continue;
          p := Pos('=', Line);
          if p > 0 then
          begin
            Key := LowerCase(Trim(Copy(Line, 1, p - 1)));
            Val := Trim(Copy(Line, p + 1, MaxInt));
            if (Length(Val) >= 2) and (Val[1] in ['"', '''']) and (Val[Length(Val)] in ['"', '''']) then
              Val := Copy(Val, 2, Length(Val) - 2);
            if (Key = 'dll') and (LsfgDllPath = '') then LsfgDllPath := Val
            else if Key = 'multiplier' then LsfgMult := StrToIntDef(Val, LsfgMult)
            else if Key = 'flow_scale' then LsfgFlow := Val
            else if Key = 'performance_mode' then LsfgPerfStr := Val
            else if Key = 'allow_fp16' then
            begin
              if (LowerCase(Val) = 'true') or (Val = '1') then LsfgLegacyStr := 'false' else LsfgLegacyStr := 'true';
            end
            else if (Key = 'legacy') or (Key = 'no_fp16') then LsfgLegacyStr := Val
            else if (Key = 'pacing') or (Key = 'experimental_present_mode') then LsfgPacing := Val
            else if Key = 'override_present_mode' then LsfgOverridePresentStr := Val
            else if Key = 'preserve_swapchain_image_count' then LsfgPreserveSwapchainStr := Val;
          end;
        end;
        
        if LsfgFlow = '' then LsfgFlow := '1.0';
        if (LsfgPerfStr <> 'true') and (LsfgPerfStr <> 'false') then
        begin
          if LsfgPerf = '1' then LsfgPerfStr := 'true' else LsfgPerfStr := 'false';
        end;
        if (LsfgLegacyStr <> 'true') and (LsfgLegacyStr <> 'false') then
        begin
          if LsfgLegacy = '1' then LsfgLegacyStr := 'true' else LsfgLegacyStr := 'false';
        end;
        if (LsfgOverridePresentStr <> 'true') and (LsfgOverridePresentStr <> 'false') then
        begin
          if LsfgOverridePresent = '0' then LsfgOverridePresentStr := 'false' else LsfgOverridePresentStr := 'true';
        end;
        if (LsfgPreserveSwapchainStr <> 'true') and (LsfgPreserveSwapchainStr <> 'false') then
        begin
          if LsfgPreserveSwapchain = '1' then LsfgPreserveSwapchainStr := 'true' else LsfgPreserveSwapchainStr := 'false';
        end;
        
        LsfgPacing := LowerCase(Trim(LsfgPacing));
        if (LsfgPacing <> 'vsync') and (LsfgPacing <> 'none') then
          LsfgPacing := 'vsync';

        TomlLines.Clear;
        TomlLines.Add('version = 2');
        TomlLines.Add('');
        TomlLines.Add('[global]');
        TomlLines.Add('dll = "' + LsfgDllPath + '"');
        if LsfgLegacyStr = 'true' then
          TomlLines.Add('allow_fp16 = false')
        else
          TomlLines.Add('allow_fp16 = true');
        TomlLines.Add('');
        TomlLines.Add('[[profile]]');
        TomlLines.Add('name = "pascube"');
        TomlLines.Add('active_in = ["pascube"]');
        TomlLines.Add('multiplier = ' + IntToStr(LsfgMult));
        TomlLines.Add('flow_scale = ' + LsfgFlow);
        TomlLines.Add('performance_mode = ' + LsfgPerfStr);
        TomlLines.Add('pacing = "' + LsfgPacing + '"');
        TomlLines.Add('override_present_mode = ' + LsfgOverridePresentStr);
        TomlLines.Add('preserve_swapchain_image_count = ' + LsfgPreserveSwapchainStr);
        TomlLines.Add('');
        TomlLines.Add('[[profile]]');
        TomlLines.Add('name = "vkcube"');
        TomlLines.Add('active_in = ["vkcube"]');
        TomlLines.Add('multiplier = ' + IntToStr(LsfgMult));
        TomlLines.Add('flow_scale = ' + LsfgFlow);
        TomlLines.Add('performance_mode = ' + LsfgPerfStr);
        TomlLines.Add('pacing = "' + LsfgPacing + '"');
        TomlLines.Add('override_present_mode = ' + LsfgOverridePresentStr);
        TomlLines.Add('preserve_swapchain_image_count = ' + LsfgPreserveSwapchainStr);
        
        if TargetExeName <> '' then
        begin
          ProfileName := ChangeFileExt(ExtractFileName(TargetExeName), '');
          if ProfileName = '' then ProfileName := TargetExeName;
          TomlLines.Add('');
          TomlLines.Add('[[profile]]');
          TomlLines.Add('name = "' + ProfileName + '"');
          TomlLines.Add('active_in = ' + BuildActiveInList(TargetExeName, NativeElfExeName));
          TomlLines.Add('multiplier = ' + IntToStr(LsfgMult));
          TomlLines.Add('flow_scale = ' + LsfgFlow);
          TomlLines.Add('performance_mode = ' + LsfgPerfStr);
          TomlLines.Add('pacing = "' + LsfgPacing + '"');
          TomlLines.Add('override_present_mode = ' + LsfgOverridePresentStr);
          TomlLines.Add('preserve_swapchain_image_count = ' + LsfgPreserveSwapchainStr);
        end;
        
        TomlLines.SaveToFile(TomlPath);
        
        SetEnvVarInList(EnvStrings, 'LSFGVK_CONFIG', TomlPath);
        SetEnvVarInList(EnvStrings, 'LSFG_CONFIG', TomlPath);
        SetEnvVarInList(EnvStrings, 'LSFGVK_PACING_MODE', LsfgPacing);
        Log('Export: LSFGVK_CONFIG=' + TomlPath);
        Log('Export: LSFG_CONFIG=' + TomlPath);
        Log('Export: LSFGVK_PACING_MODE=' + LsfgPacing);
        if LsfgGpu <> '' then
        begin
          SetEnvVarInList(EnvStrings, 'LSFG_GPU', LsfgGpu);
          Log('Export: LSFG_GPU=' + LsfgGpu);
        end;
      finally
        TomlLines.Free;
      end;
    end
    else if (InterpolationMethod = 'mako') or (InterpolationMethod = '') then
    begin
      TomlPath := IncludeTrailingPathDelimiter(ConfigDir) + 'conf.toml';
      TomlLines := TStringList.Create;
      try
        // If conf.toml or lsfg.toml already exists, load existing settings
        if FileExists(TomlPath) then
        begin
          CurProfile := '';
          TomlLines.LoadFromFile(TomlPath);
          HasNonPreviewProfile := False;
          InProfileSection := False;
          for i := 0 to TomlLines.Count - 1 do
          begin
            Line := Trim(TomlLines[i]);
            if (Line = '') or (Line[1] = '#') then Continue;
            if Pos('[[profile]]', Line) > 0 then
            begin
              InProfileSection := True;
              Continue;
            end;
            if Line[1] = '[' then
            begin
              InProfileSection := False;
              Continue;
            end;
            if InProfileSection then
            begin
              p := Pos('=', Line);
              if p > 0 then
              begin
                Key := LowerCase(Trim(Copy(Line, 1, p - 1)));
                if Key = 'name' then
                begin
                  Val := Trim(Copy(Line, p + 1, MaxInt));
                  if (Length(Val) >= 2) and (Val[1] in ['"', '''']) and (Val[Length(Val)] in ['"', '''']) then
                    Val := Copy(Val, 2, Length(Val) - 2);
                  Val := LowerCase(Val);
                  if (Val <> '') and (Val <> 'pascube') and (Val <> 'vkcube') then
                  begin
                    HasNonPreviewProfile := True;
                    Break;
                  end;
                end;
              end;
            end;
          end;
          for i := 0 to TomlLines.Count - 1 do
          begin
            Line := Trim(TomlLines[i]);
            if (Line = '') or (Line[1] = '#') then Continue;
            if Pos('[[profile]]', Line) > 0 then
            begin
              CurProfile := '';
              Continue;
            end;
            p := Pos('=', Line);
            if p > 0 then
            begin
              Key := LowerCase(Trim(Copy(Line, 1, p - 1)));
              Val := Trim(Copy(Line, p + 1, MaxInt));
              if (Length(Val) >= 2) and (Val[1] in ['"', '''']) and (Val[Length(Val)] in ['"', '''']) then
                Val := Copy(Val, 2, Length(Val) - 2);
              if Key = 'name' then
              begin
                CurProfile := LowerCase(Val);
                Continue;
              end;
              if HasNonPreviewProfile and (TargetExeName <> '') and ((CurProfile = 'pascube') or (CurProfile = 'vkcube')) then
                Continue;
              if (Key = 'dll') and (LsfgDllPath = '') then LsfgDllPath := Val
              else if Key = 'multiplier' then LsfgMult := StrToIntDef(Val, LsfgMult)
              else if Key = 'flow_scale' then LsfgFlow := Val
              else if Key = 'performance_mode' then LsfgPerfStr := Val
              else if Key = 'ultra_performance' then MakoUltraPerf := Val
              else if Key = 'allow_fp16' then MakoAllowFp16 := Val
              else if (Key = 'legacy') or (Key = 'no_fp16') then
              begin
                if (Val = 'true') or (Val = '1') then MakoAllowFp16 := 'false' else MakoAllowFp16 := 'true';
              end
              else if Key = 'frame_generation_enabled' then MakoFgLive := Val
              else if Key = 'frame_generation_refresh_threshold' then MakoRefreshThreshold := Val
              else if Key = 'base_fps_cap' then MakoBaseFpsCap := Val
              else if Key = 'adaptive' then MakoAdaptive := Val
              else if Key = 'target_fps' then MakoTargetFps := Val
              else if Key = 'adaptive_max_multiplier' then MakoAdaptiveMaxMult := Val
              else if Key = 'adaptive_auto_base_fps_cap' then MakoSteady2xCap := Val
              else if Key = 'scaling_enabled' then MakoScalingEnabled := Val
              else if Key = 'scaling_method' then MakoScalingMethod := Val
              else if Key = 'scaling_factor' then MakoScalingFactor := Val
              else if Key = 'scaling_sharpness' then MakoScalingSharpness := Val
              else if Key = 'scaling_supersampling' then MakoScalingSs := Val
              else if Key = 'frame_generation_provisioned' then MakoFgProvisioned := Val
              else if Key = 'frame_generation_model' then MakoFgModel := Val
              else if Key = 'mako_fg_mode' then MakoFgMode := Val
              else if Key = 'hdr_quality' then MakoHdrQuality := Val
              else if Key = 'anti_lag' then MakoAntiLag := Val
              else if Key = 'overlay' then MakoOverlay := Val
              else if Key = 'overlay_style' then MakoOverlayStyle := Val
              else if Key = 'overlay_position' then MakoOverlayPos := Val
              else if Key = 'overlay_bar_position' then MakoOverlayBarPos := Val
              else if Key = 'overlay_size' then MakoOverlaySize := Val
              else if Key = 'overlay_opacity' then MakoOverlayOpacity := Val
              else if Key = 'mailbox_presentation_compatibility' then MakoMailboxCompat := Val
              else if Key = 'swapchain_image_count_compatibility' then MakoSwapchainCompat := Val
              else if Key = 'gpu_headroom_percent' then MakoGpuHeadroom := Val
              else if (Key = 'pacing') or (Key = 'experimental_present_mode') then LsfgPacing := Val;
            end;
          end;
        end
        else if FileExists(IncludeTrailingPathDelimiter(ConfigDir) + 'lsfg.toml') then
        begin
          TomlLines.LoadFromFile(IncludeTrailingPathDelimiter(ConfigDir) + 'lsfg.toml');
          for i := 0 to TomlLines.Count - 1 do
          begin
            Line := Trim(TomlLines[i]);
            if (Line = '') or (Line[1] = '#') or (Line[1] = '[') then Continue;
            p := Pos('=', Line);
            if p > 0 then
            begin
              Key := LowerCase(Trim(Copy(Line, 1, p - 1)));
              Val := Trim(Copy(Line, p + 1, MaxInt));
              if (Length(Val) >= 2) and (Val[1] in ['"', '''']) and (Val[Length(Val)] in ['"', '''']) then
                Val := Copy(Val, 2, Length(Val) - 2);
              if (Key = 'dll') and (LsfgDllPath = '') then LsfgDllPath := Val
              else if Key = 'multiplier' then LsfgMult := StrToIntDef(Val, LsfgMult)
              else if Key = 'flow_scale' then LsfgFlow := Val
              else if Key = 'performance_mode' then LsfgPerfStr := Val
              else if (Key = 'legacy') or (Key = 'no_fp16') then
              begin
                if (Val = 'true') or (Val = '1') then MakoAllowFp16 := 'false' else MakoAllowFp16 := 'true';
              end
              else if (Key = 'pacing') or (Key = 'experimental_present_mode') then LsfgPacing := Val;
            end;
          end;
        end;

        if LsfgFlow = '' then LsfgFlow := '1.00';
        if LsfgPerfStr = '' then LsfgPerfStr := 'false';
        if MakoUltraPerf = '' then MakoUltraPerf := 'false';
        if MakoAllowFp16 = '' then MakoAllowFp16 := 'true';
        if MakoFgLive = '' then MakoFgLive := 'true';
        if MakoRefreshThreshold = '' then MakoRefreshThreshold := '0';
        if MakoBaseFpsCap = '' then MakoBaseFpsCap := '0';
        if MakoAdaptive = '' then MakoAdaptive := 'false';
        if MakoTargetFps = '' then MakoTargetFps := '90';
        if MakoAdaptiveMaxMult = '' then MakoAdaptiveMaxMult := '3';
        if MakoSteady2xCap = '' then MakoSteady2xCap := 'false';
        if MakoScalingEnabled = '' then MakoScalingEnabled := 'false';
        if MakoScalingMethod = '' then MakoScalingMethod := 'mako';
        if MakoScalingFactor = '' then MakoScalingFactor := '1.50';
        if MakoScalingSharpness = '' then MakoScalingSharpness := '0.80';
        if MakoScalingSs = '' then MakoScalingSs := 'false';
        if MakoFgProvisioned = '' then MakoFgProvisioned := 'true';
        if MakoFgModel = '' then MakoFgModel := 'mako-fg';
        if MakoFgMode = '' then MakoFgMode := 'balanced';
        if MakoHdrQuality = '' then MakoHdrQuality := 'performance';
        if MakoAntiLag = '' then MakoAntiLag := 'false';
        if MakoOverlay = '' then MakoOverlay := 'false';
        if MakoOverlayStyle = '' then MakoOverlayStyle := 'rectangle';
        if MakoOverlayPos = '' then MakoOverlayPos := 'top-left';
        if MakoOverlayBarPos = '' then MakoOverlayBarPos := 'top';
        if MakoOverlaySize = '' then MakoOverlaySize := 'medium';
        if MakoOverlayOpacity = '' then MakoOverlayOpacity := '100';
        if MakoMailboxCompat = '' then MakoMailboxCompat := 'false';
        if MakoSwapchainCompat = '' then MakoSwapchainCompat := 'false';
        if MakoGpuHeadroom = '' then MakoGpuHeadroom := '0';

        TomlLines.Clear;
        TomlLines.Add('version = 2');
        TomlLines.Add('');
        TomlLines.Add('[global]');
        if LsfgDllPath <> '' then
          TomlLines.Add('dll = "' + LsfgDllPath + '"');
        TomlLines.Add('allow_fp16 = ' + MakoAllowFp16);
        TomlLines.Add('');

        // Profile: pascube
        TomlLines.Add('[[profile]]');
        TomlLines.Add('name = "pascube"');
        TomlLines.Add('active_in = ["pascube"]');
        if MakoScalingEnabled = 'true' then
        begin
          TomlLines.Add('scaling_enabled = true');
          TomlLines.Add('scaling_method = "' + MakoScalingMethod + '"');
          TomlLines.Add('scaling_factor = ' + MakoScalingFactor);
          TomlLines.Add('scaling_supersampling = ' + MakoScalingSs);
          TomlLines.Add('scaling_sharpness = ' + MakoScalingSharpness);
        end
        else
          TomlLines.Add('scaling_enabled = false');
        TomlLines.Add('frame_generation_provisioned = ' + MakoFgProvisioned);
        TomlLines.Add('frame_generation_model = "' + MakoFgModel + '"');
        TomlLines.Add('mako_fg_mode = "' + MakoFgMode + '"');

        if MakoAdaptive = 'true' then
        begin
          TomlLines.Add('frame_generation_enabled = true');
          TomlLines.Add('adaptive = true');
          TomlLines.Add('target_fps = ' + MakoTargetFps);
          TomlLines.Add('adaptive_max_multiplier = ' + MakoAdaptiveMaxMult);
          TomlLines.Add('adaptive_auto_base_fps_cap = ' + MakoSteady2xCap);
        end
        else if LsfgMult >= 2 then
        begin
          TomlLines.Add('multiplier = ' + IntToStr(LsfgMult));
          TomlLines.Add('frame_generation_enabled = ' + MakoFgLive);
          TomlLines.Add('adaptive = false');
        end
        else
        begin
          TomlLines.Add('frame_generation_enabled = false');
          TomlLines.Add('adaptive = false');
        end;
        TomlLines.Add('frame_generation_refresh_threshold = ' + MakoRefreshThreshold);
        TomlLines.Add('base_fps_cap = ' + MakoBaseFpsCap);
        TomlLines.Add('gpu_headroom_percent = ' + MakoGpuHeadroom);
        TomlLines.Add('performance_mode = ' + LsfgPerfStr);
        TomlLines.Add('ultra_performance = ' + MakoUltraPerf);
        TomlLines.Add('hdr_quality = "' + MakoHdrQuality + '"');
        TomlLines.Add('anti_lag = ' + MakoAntiLag);
        TomlLines.Add('mailbox_presentation_compatibility = ' + MakoMailboxCompat);
        TomlLines.Add('swapchain_image_count_compatibility = ' + MakoSwapchainCompat);
        TomlLines.Add('overlay = ' + MakoOverlay);
        TomlLines.Add('overlay_style = "' + MakoOverlayStyle + '"');
        TomlLines.Add('overlay_position = "' + MakoOverlayPos + '"');
        TomlLines.Add('overlay_bar_position = "' + MakoOverlayBarPos + '"');
        TomlLines.Add('overlay_size = "' + MakoOverlaySize + '"');
        TomlLines.Add('overlay_opacity = ' + MakoOverlayOpacity);
        TomlLines.Add('flow_scale = ' + LsfgFlow);
        TomlLines.Add('pacing = "none"');
        TomlLines.Add('');

        // Profile: vkcube
        TomlLines.Add('[[profile]]');
        TomlLines.Add('name = "vkcube"');
        TomlLines.Add('active_in = ["vkcube"]');
        if MakoScalingEnabled = 'true' then
        begin
          TomlLines.Add('scaling_enabled = true');
          TomlLines.Add('scaling_method = "' + MakoScalingMethod + '"');
          TomlLines.Add('scaling_factor = ' + MakoScalingFactor);
          TomlLines.Add('scaling_supersampling = ' + MakoScalingSs);
          TomlLines.Add('scaling_sharpness = ' + MakoScalingSharpness);
        end
        else
          TomlLines.Add('scaling_enabled = false');
        TomlLines.Add('frame_generation_provisioned = ' + MakoFgProvisioned);
        TomlLines.Add('frame_generation_model = "' + MakoFgModel + '"');
        TomlLines.Add('mako_fg_mode = "' + MakoFgMode + '"');

        if MakoAdaptive = 'true' then
        begin
          TomlLines.Add('frame_generation_enabled = true');
          TomlLines.Add('adaptive = true');
          TomlLines.Add('target_fps = ' + MakoTargetFps);
          TomlLines.Add('adaptive_max_multiplier = ' + MakoAdaptiveMaxMult);
          TomlLines.Add('adaptive_auto_base_fps_cap = ' + MakoSteady2xCap);
        end
        else if LsfgMult >= 2 then
        begin
          TomlLines.Add('multiplier = ' + IntToStr(LsfgMult));
          TomlLines.Add('frame_generation_enabled = ' + MakoFgLive);
          TomlLines.Add('adaptive = false');
        end
        else
        begin
          TomlLines.Add('frame_generation_enabled = false');
          TomlLines.Add('adaptive = false');
        end;
        TomlLines.Add('frame_generation_refresh_threshold = ' + MakoRefreshThreshold);
        TomlLines.Add('base_fps_cap = ' + MakoBaseFpsCap);
        TomlLines.Add('gpu_headroom_percent = ' + MakoGpuHeadroom);
        TomlLines.Add('performance_mode = ' + LsfgPerfStr);
        TomlLines.Add('ultra_performance = ' + MakoUltraPerf);
        TomlLines.Add('hdr_quality = "' + MakoHdrQuality + '"');
        TomlLines.Add('anti_lag = ' + MakoAntiLag);
        TomlLines.Add('mailbox_presentation_compatibility = ' + MakoMailboxCompat);
        TomlLines.Add('swapchain_image_count_compatibility = ' + MakoSwapchainCompat);
        TomlLines.Add('overlay = ' + MakoOverlay);
        TomlLines.Add('overlay_style = "' + MakoOverlayStyle + '"');
        TomlLines.Add('overlay_position = "' + MakoOverlayPos + '"');
        TomlLines.Add('overlay_bar_position = "' + MakoOverlayBarPos + '"');
        TomlLines.Add('overlay_size = "' + MakoOverlaySize + '"');
        TomlLines.Add('overlay_opacity = ' + MakoOverlayOpacity);
        TomlLines.Add('flow_scale = ' + LsfgFlow);
        TomlLines.Add('pacing = "none"');

        if TargetExeName <> '' then
        begin
          ProfileName := ChangeFileExt(ExtractFileName(TargetExeName), '');
          if ProfileName = '' then ProfileName := TargetExeName;
          TomlLines.Add('');
          TomlLines.Add('[[profile]]');
          TomlLines.Add('name = "' + ProfileName + '"');
          TomlLines.Add('active_in = ' + BuildActiveInList(TargetExeName, NativeElfExeName));
          if MakoScalingEnabled = 'true' then
          begin
            TomlLines.Add('scaling_enabled = true');
            TomlLines.Add('scaling_method = "' + MakoScalingMethod + '"');
            TomlLines.Add('scaling_factor = ' + MakoScalingFactor);
            TomlLines.Add('scaling_supersampling = ' + MakoScalingSs);
            TomlLines.Add('scaling_sharpness = ' + MakoScalingSharpness);
          end
          else
            TomlLines.Add('scaling_enabled = false');
          TomlLines.Add('frame_generation_provisioned = ' + MakoFgProvisioned);
          TomlLines.Add('frame_generation_model = "' + MakoFgModel + '"');
          TomlLines.Add('mako_fg_mode = "' + MakoFgMode + '"');

          if MakoAdaptive = 'true' then
          begin
            TomlLines.Add('frame_generation_enabled = true');
            TomlLines.Add('adaptive = true');
            TomlLines.Add('target_fps = ' + MakoTargetFps);
            TomlLines.Add('adaptive_max_multiplier = ' + MakoAdaptiveMaxMult);
            TomlLines.Add('adaptive_auto_base_fps_cap = ' + MakoSteady2xCap);
          end
          else if LsfgMult >= 2 then
          begin
            TomlLines.Add('multiplier = ' + IntToStr(LsfgMult));
            TomlLines.Add('frame_generation_enabled = ' + MakoFgLive);
            TomlLines.Add('adaptive = false');
          end
          else
          begin
            TomlLines.Add('frame_generation_enabled = false');
            TomlLines.Add('adaptive = false');
          end;
          TomlLines.Add('frame_generation_refresh_threshold = ' + MakoRefreshThreshold);
          TomlLines.Add('base_fps_cap = ' + MakoBaseFpsCap);
          TomlLines.Add('gpu_headroom_percent = ' + MakoGpuHeadroom);
          TomlLines.Add('performance_mode = ' + LsfgPerfStr);
          TomlLines.Add('ultra_performance = ' + MakoUltraPerf);
          TomlLines.Add('hdr_quality = "' + MakoHdrQuality + '"');
          TomlLines.Add('anti_lag = ' + MakoAntiLag);
          TomlLines.Add('mailbox_presentation_compatibility = ' + MakoMailboxCompat);
          TomlLines.Add('swapchain_image_count_compatibility = ' + MakoSwapchainCompat);
          TomlLines.Add('overlay = ' + MakoOverlay);
          TomlLines.Add('overlay_style = "' + MakoOverlayStyle + '"');
          TomlLines.Add('overlay_position = "' + MakoOverlayPos + '"');
          TomlLines.Add('overlay_bar_position = "' + MakoOverlayBarPos + '"');
          TomlLines.Add('overlay_size = "' + MakoOverlaySize + '"');
          TomlLines.Add('overlay_opacity = ' + MakoOverlayOpacity);
          TomlLines.Add('flow_scale = ' + LsfgFlow);
          TomlLines.Add('pacing = "none"');
        end;
        
        TomlLines.SaveToFile(TomlPath);
        TomlLines.SaveToFile(IncludeTrailingPathDelimiter(ConfigDir) + 'lsfg.toml');
        
        // Remove PROTON_ENABLE_WAYLAND when MAKO is active (Wayland conflict guard)
        RemoveEnvVarFromList(EnvStrings, 'PROTON_ENABLE_WAYLAND');

        SetEnvVarInList(EnvStrings, 'ENABLE_MAKO', '1');
        SetEnvVarInList(EnvStrings, 'MAKO_CONFIG', TomlPath);
        if MakoHdrExposure = '1' then
        begin
          SetEnvVarInList(EnvStrings, 'MAKO_DISABLE_HDR_EXPOSURE', '0');
          SetEnvVarInList(EnvStrings, 'DXVK_HDR', '1');
        end
        else
          SetEnvVarInList(EnvStrings, 'MAKO_DISABLE_HDR_EXPOSURE', '1');

        // Gamescope WSI & AFMF isolation (mirrors mako-launch 5.5.0)
        RemoveEnvVarFromList(EnvStrings, 'ENABLE_GAMESCOPE_WSI');
        SetEnvVarInList(EnvStrings, 'DISABLE_GAMESCOPE_WSI', '1');
        SetEnvVarInList(EnvStrings, 'DISABLE_AFMF', '1');
        Log('Unset: ENABLE_GAMESCOPE_WSI; Export: DISABLE_GAMESCOPE_WSI=1, DISABLE_AFMF=1');

        // Steam Overlay isolation (opt-out with MAKO_DISABLE_STEAM_OVERLAY=0)
        MakoDisableSteamOverlay := GetEnvVarFromList(EnvStrings, 'MAKO_DISABLE_STEAM_OVERLAY');
        if MakoDisableSteamOverlay = '' then
          MakoDisableSteamOverlay := GetEnvironmentVariable('MAKO_DISABLE_STEAM_OVERLAY');
        if MakoDisableSteamOverlay <> '0' then
        begin
          RemoveEnvVarFromList(EnvStrings, 'ENABLE_VK_LAYER_VALVE_steam_overlay_1');
          SetEnvVarInList(EnvStrings, 'DISABLE_VK_LAYER_VALVE_steam_overlay_1', '1');

          MakoOrigLayers := GetEnvVarFromList(EnvStrings, 'VK_INSTANCE_LAYERS');
          if MakoOrigLayers <> '' then
          begin
            MakoStrippedLayers := StripVulkanInstanceLayers(MakoOrigLayers,
              ['VK_LAYER_VALVE_steam_overlay_64', 'VK_LAYER_VALVE_steam_overlay_32']);
            if MakoStrippedLayers <> '' then
              SetEnvVarInList(EnvStrings, 'VK_INSTANCE_LAYERS', MakoStrippedLayers)
            else
              RemoveEnvVarFromList(EnvStrings, 'VK_INSTANCE_LAYERS');
            Log('MAKO Steam Overlay VK_INSTANCE_LAYERS sanitized: "' + MakoOrigLayers + '" -> "' + MakoStrippedLayers + '"');
          end;

          MakoOrigPreload := GetEnvVarFromList(EnvStrings, 'LD_PRELOAD');
          if MakoOrigPreload <> '' then
          begin
            MakoStrippedPreload := StripPreloadBasename(MakoOrigPreload, 'gameoverlayrenderer.so');
            if MakoStrippedPreload <> '' then
              SetEnvVarInList(EnvStrings, 'LD_PRELOAD', MakoStrippedPreload)
            else
              RemoveEnvVarFromList(EnvStrings, 'LD_PRELOAD');
            Log('MAKO Steam Overlay LD_PRELOAD sanitized: "' + MakoOrigPreload + '" -> "' + MakoStrippedPreload + '"');
          end;

          Log('MAKO Steam Overlay isolation applied (DISABLE_VK_LAYER_VALVE_steam_overlay_1=1)');
        end
        else
          Log('MAKO Steam Overlay isolation skipped (MAKO_DISABLE_STEAM_OVERLAY=0)');

        // Vulkan implicit-layer isolation: standalone vs Goverlay-managed layer coexistence
        HasOtherGoverlayVkLayers := GOverlayMangoHud or GOverlayVkBasalt or GOverlayVkPost or GOverlayVkSumi or
          GOverlayVkNemu or (GOverlayOptiscaler and (UpscalerType = 4));
        MakoEnvHome := GetEnvVarFromList(EnvStrings, 'HOME');
        if MakoEnvHome = '' then
          MakoEnvHome := GetEnvironmentVariable('HOME');
        MakoEnvXdgData := GetEnvVarFromList(EnvStrings, 'XDG_DATA_HOME');
        if MakoEnvXdgData = '' then
          MakoEnvXdgData := GetEnvironmentVariable('XDG_DATA_HOME');
        MakoPrivateLayerDir := ResolveMakoPrivateLayerDir(MakoEnvHome, MakoEnvXdgData);

        if (not HasOtherGoverlayVkLayers) and (MakoPrivateLayerDir <> '') then
        begin
          MakoLayerPath := MakoPrivateLayerDir;
          if MakoScalingEnabled = 'true' then
          begin
            MakoSpatialDir := ExpandFileName(IncludeTrailingPathDelimiter(MakoPrivateLayerDir) + '../spatial_scaling.d');
            if DirectoryExists(MakoSpatialDir) then
              MakoLayerPath := MakoLayerPath + ':' + MakoSpatialDir;
          end;
          SetEnvVarInList(EnvStrings, 'VK_IMPLICIT_LAYER_PATH', MakoLayerPath);
          RemoveEnvVarFromList(EnvStrings, 'VK_ADD_IMPLICIT_LAYER_PATH');
          Log('MAKO standalone layer isolation: VK_IMPLICIT_LAYER_PATH=' + MakoLayerPath + ' (VK_ADD_IMPLICIT_LAYER_PATH unset)');
        end
        else
        begin
          SetEnvVarInList(EnvStrings, 'DISABLE_VK_LAYER_VALVE_steam_fossilize_1', '1');
          Log('MAKO coexistence layer isolation: DISABLE_VK_LAYER_VALVE_steam_fossilize_1=1 (HasOtherGoverlayVkLayers=' +
            BoolToStr(HasOtherGoverlayVkLayers, '1', '0') + ', PrivateDir=' + MakoPrivateLayerDir + ')');
        end;

        // Best-effort Gamescope VRR lease helper (non-fatal)
        MakoGamescopeWayland := GetEnvVarFromList(EnvStrings, 'GAMESCOPE_WAYLAND_DISPLAY');
        if MakoGamescopeWayland = '' then
          MakoGamescopeWayland := GetEnvironmentVariable('GAMESCOPE_WAYLAND_DISPLAY');
        MakoWaylandDisplay := GetEnvVarFromList(EnvStrings, 'WAYLAND_DISPLAY');
        if MakoWaylandDisplay = '' then
          MakoWaylandDisplay := GetEnvironmentVariable('WAYLAND_DISPLAY');
        if (MakoGamescopeWayland <> '') and ((MakoWaylandDisplay = '') or (MakoWaylandDisplay = MakoGamescopeWayland)) then
        begin
          MakoVrrBin := ResolveMakoVrrLeaseBinary(MakoEnvHome, MakoEnvXdgData);
          if MakoVrrBin <> '' then
          begin
            Randomize;
            MakoVrrToken := IntToStr(fpGetPid) + '-' + IntToStr(Random(MaxInt)) + '-' + IntToStr(Random(MaxInt));
            SetEnvVarInList(EnvStrings, 'MAKO_VRR_LEASE_TOKEN', MakoVrrToken);
            try
              MakoVrrProc := TProcess.Create(nil);
              try
                MakoVrrProc.Executable := '/bin/sh';
                MakoVrrProc.Parameters.Add('-c');
                MakoVrrProc.Parameters.Add('"$1" --start "$2" "$3" >/dev/null 2>&1');
                MakoVrrProc.Parameters.Add('_');
                MakoVrrProc.Parameters.Add(MakoVrrBin);
                MakoVrrProc.Parameters.Add(IntToStr(fpGetPid));
                MakoVrrProc.Parameters.Add(MakoVrrToken);
                MakoVrrProc.Options := [poWaitOnExit, poNoConsole];
                MakoVrrProc.Execute;
                Log('MAKO VRR lease helper invoked: ' + MakoVrrBin + ' (exit=' + IntToStr(MakoVrrProc.ExitStatus) + ')');
              finally
                MakoVrrProc.Free;
              end;
            except
              on E: Exception do
                Log('MAKO VRR lease helper warning (non-fatal): ' + E.Message);
            end;
          end;
        end;

        WineChildHackExisting := GetEnvVarFromList(EnvStrings, 'WINE_DISABLE_VK_CHILD_WINDOW_RENDERING_HACK');
        if WineChildHackExisting = '' then
          WineChildHackExisting := GetEnvironmentVariable('WINE_DISABLE_VK_CHILD_WINDOW_RENDERING_HACK');
        if WineChildHackExisting = '' then
          SetEnvVarInList(EnvStrings, 'WINE_DISABLE_VK_CHILD_WINDOW_RENDERING_HACK', '1');

        if MakoAntiLag = 'true' then
        begin
          SetEnvVarInList(EnvStrings, 'MAKO_ANTI_LAG', '1');
          Vkd3dExisting := GetEnvVarFromList(EnvStrings, 'VKD3D_SWAPCHAIN_LATENCY_FRAMES');
          if Vkd3dExisting = '' then
            Vkd3dExisting := GetEnvironmentVariable('VKD3D_SWAPCHAIN_LATENCY_FRAMES');
          if Vkd3dExisting = '' then
            SetEnvVarInList(EnvStrings, 'VKD3D_SWAPCHAIN_LATENCY_FRAMES', '1');

          DxvkAntiLag := 'dxgi.maxFrameLatency = 1; d3d9.maxFrameLatency = 1; dxvk.latencySleep = True; dxvk.disableNvLowLatency2 = True; dxvk.enableNvLowLatency2 = False';
          DxvkExisting := GetEnvVarFromList(EnvStrings, 'DXVK_CONFIG');
          if DxvkExisting = '' then
            DxvkExisting := GetEnvironmentVariable('DXVK_CONFIG');
          if DxvkExisting <> '' then
            SetEnvVarInList(EnvStrings, 'DXVK_CONFIG', DxvkAntiLag + '; ' + DxvkExisting)
          else
            SetEnvVarInList(EnvStrings, 'DXVK_CONFIG', DxvkAntiLag);
        end;

        SetEnvVarInList(EnvStrings, 'DISABLE_LSFG', '1');
        SetEnvVarInList(EnvStrings, 'DISABLE_LSFGVK', '1');
        SetEnvVarInList(EnvStrings, 'LSFG_CONFIG', TomlPath);
        if ProfileName <> '' then
        begin
          SetEnvVarInList(EnvStrings, 'MAKO_PROFILE', ProfileName);
          Log('Export: MAKO_PROFILE=' + ProfileName);
        end;
        if MakoScalingEnabled = 'true' then
        begin
          SetEnvVarInList(EnvStrings, 'ENABLE_MAKO_SPATIAL_SCALING', '1');
          Log('Export: ENABLE_MAKO_SPATIAL_SCALING=1');
        end;
        if LsfgGpu <> '' then
        begin
          SetEnvVarInList(EnvStrings, 'MAKO_GPU', LsfgGpu);
          SetEnvVarInList(EnvStrings, 'LSFG_GPU', LsfgGpu);
          Log('Export: MAKO_GPU=' + LsfgGpu);
        end;
        Log('Export: ENABLE_MAKO=1');
        Log('Export: MAKO_CONFIG=' + TomlPath);
        Log('Export: LSFG_CONFIG=' + TomlPath);
      finally
        TomlLines.Free;
      end;
    end
    else if InterpolationMethod = 'afmf' then
    begin
      SetEnvVarInList(EnvStrings, 'AFMF_ENABLE', '1');
      SetEnvVarInList(EnvStrings, 'DISABLE_LSFGVK', '1');
      Log('Export: AFMF_ENABLE=1');
      Log('Export: DISABLE_LSFGVK=1');

      AfmfMultInt := StrToIntDef(AfmfMultiplier, 2);
      if not (AfmfMultInt in [2, 3, 4]) then
        AfmfMultInt := 2;
      SetEnvVarInList(EnvStrings, 'AFMF_MULTIPLIER', IntToStr(AfmfMultInt));
      Log('Export: AFMF_MULTIPLIER=' + IntToStr(AfmfMultInt));

      if AfmfPerfMode <> '' then
      begin
        SetEnvVarInList(EnvStrings, 'AFMF_PERFORMANCE_MODE', AfmfPerfMode);
        Log('Export: AFMF_PERFORMANCE_MODE=' + AfmfPerfMode);
      end;

      if AfmfSearchMode <> '' then
      begin
        SetEnvVarInList(EnvStrings, 'AFMF_SEARCH_MODE', AfmfSearchMode);
        Log('Export: AFMF_SEARCH_MODE=' + AfmfSearchMode);
      end;

      if AfmfFastMotion <> '' then
      begin
        SetEnvVarInList(EnvStrings, 'AFMF_FAST_MOTION_RESPONSE', AfmfFastMotion);
        Log('Export: AFMF_FAST_MOTION_RESPONSE=' + AfmfFastMotion);
      end;

      if AfmfPacing <> '' then
      begin
        SetEnvVarInList(EnvStrings, 'AFMF_PACING', AfmfPacing);
        Log('Export: AFMF_PACING=' + AfmfPacing);
      end;

      if AfmfGovernor <> '' then
      begin
        SetEnvVarInList(EnvStrings, 'AFMF_GOVERNOR', AfmfGovernor);
        Log('Export: AFMF_GOVERNOR=' + AfmfGovernor);
      end;

      if AfmfPresentMode <> '' then
      begin
        SetEnvVarInList(EnvStrings, 'AFMF_PRESENT_MODE', AfmfPresentMode);
        Log('Export: AFMF_PRESENT_MODE=' + AfmfPresentMode);
      end;

      if (AfmfMinFps <> '') and (AfmfMinFps <> '0') then
      begin
        SetEnvVarInList(EnvStrings, 'AFMF_MIN_FPS', AfmfMinFps);
        Log('Export: AFMF_MIN_FPS=' + AfmfMinFps);
      end;

      if AfmfHudDetect <> '' then
      begin
        SetEnvVarInList(EnvStrings, 'AFMF_HUD_DETECT', AfmfHudDetect);
        Log('Export: AFMF_HUD_DETECT=' + AfmfHudDetect);
      end;

      if AfmfGamescope = '1' then
      begin
        AfmfExtraImages := IntToStr(5 + (AfmfMultInt - 2));
        SetEnvVarInList(EnvStrings, 'AFMF_GAMESCOPE', '1');
        SetEnvVarInList(EnvStrings, 'AFMF_EXTRA_IMAGES', AfmfExtraImages);
        Log('Export: AFMF_GAMESCOPE=1');
        Log('Export: AFMF_EXTRA_IMAGES=' + AfmfExtraImages);
      end;

      if AfmfDirectIngest = '1' then
      begin
        SetEnvVarInList(EnvStrings, 'AFMF_DIRECT_INGEST', '1');
        Log('Export: AFMF_DIRECT_INGEST=1');
      end;

      if AfmfDirectOutput = '1' then
      begin
        SetEnvVarInList(EnvStrings, 'AFMF_DIRECT_OUTPUT', '1');
        Log('Export: AFMF_DIRECT_OUTPUT=1');
      end;

      if AfmfAsync = '1' then
      begin
        SetEnvVarInList(EnvStrings, 'AFMF_ASYNC', '1');
        Log('Export: AFMF_ASYNC=1');
      end;

      if (AfmfStaticSad <> '') and (AfmfStaticSad <> '0') then
      begin
        SetEnvVarInList(EnvStrings, 'AFMF_STATIC_BLOCK_SAD', AfmfStaticSad);
        Log('Export: AFMF_STATIC_BLOCK_SAD=' + AfmfStaticSad);
      end;

      if (AfmfLog <> '') and (AfmfLog <> 'none') then
      begin
        SetEnvVarInList(EnvStrings, 'AFMF_LOG', AfmfLog);
        Log('Export: AFMF_LOG=' + AfmfLog);
      end;

      if AfmfProfile = '1' then
      begin
        SetEnvVarInList(EnvStrings, 'AFMF_PROFILE', '1');
        Log('Export: AFMF_PROFILE=1');
      end;
    end;
  end;
  
  EnvList.Free;
  
  // Serialize EnvStrings into EnvArgs
  SetLength(EnvArgs, EnvStrings.Count + 1);
  for i := 0 to EnvStrings.Count - 1 do
    EnvArgs[i] := PChar(EnvStrings[i]);
  EnvArgs[EnvStrings.Count] := nil;
  
  // Execute the game
  StartArgIdx := 1;
  while (StartArgIdx <= ParamCount) and (ParamStr(StartArgIdx) = '--') do
    Inc(StartArgIdx);
    
  if StartArgIdx > ParamCount then
  begin
    Log('bgmod done (no command was specified).');
    ActiveArgsList.Free;
    ActiveWrappersList.Free;
    ActiveWrapperTokens.Free;
    PreLaunchList.Free;
    PostLaunchList.Free;
    OrigEnvStrings.Free;
    EnvStrings.Free;
    Exit;
  end;
  
  InsertAfter := FindGameArgInsertPos(StartArgIdx);

  // Split and validate enabled custom/predefined wrappers in order
  TempTokens := TStringList.Create;
  try
    for i := 0 to ActiveWrappersList.Count - 1 do
    begin
      TempTokens.Clear;
      SplitCommandLineArgs(ActiveWrappersList[i], TempTokens);
      if TempTokens.Count = 0 then Continue;
      if IsWrapperExecutableValid(TempTokens[0]) then
      begin
        Log('Using wrapper: ' + ActiveWrappersList[i]);
        for j := 0 to TempTokens.Count - 1 do
          ActiveWrapperTokens.Add(TempTokens[j]);
      end
      else
        Log('Warning: Skipping wrapper "' + ActiveWrappersList[i] + '" (executable not found: ' + TempTokens[0] + ')');
    end;
  finally
    TempTokens.Free;
    ActiveWrappersList.Free;
  end;

  ArgBase := ActiveWrapperTokens.Count;
  if HasGamePerformance and GOverlayTweaks and (ActiveWrapperTokens.IndexOf('game-performance') < 0) then
  begin
    Log('Using wrapper: game-performance');
    Inc(ArgBase);
  end;

  if InsertAfter <> StartArgIdx then
    Log('Game Executable: ' + ParamStr(InsertAfter) + ' (via ' + ParamStr(StartArgIdx) + ')')
  else
    Log('Game Executable: ' + ParamStr(StartArgIdx));

  SetLength(ArgsStrings, ArgBase + ActiveArgsList.Count + (ParamCount - StartArgIdx + 1));
  SetLength(Args, Length(ArgsStrings) + 1);
  p := 0;
  for i := 0 to ActiveWrapperTokens.Count - 1 do
  begin
    ArgsStrings[p] := ActiveWrapperTokens[i];
    Log('Arg ' + IntToStr(p) + ' (wrapper): ' + ArgsStrings[p]);
    Inc(p);
  end;
  if HasGamePerformance and GOverlayTweaks and (ActiveWrapperTokens.IndexOf('game-performance') < 0) then
  begin
    ArgsStrings[p] := 'game-performance';
    Inc(p);
  end;
  ActiveWrapperTokens.Free;

  NextArgIsSensitive := False;
  // Command up to and including the game executable
  for i := StartArgIdx to InsertAfter do
  begin
    ArgsStrings[p] := ParamStr(i);
    if NextArgIsSensitive then
    begin
      Log('Arg ' + IntToStr(p) + ': [REDACTED]');
      NextArgIsSensitive := False;
    end
    else
    begin
      Log('Arg ' + IntToStr(p) + ': ' + RedactSensitiveParam(ArgsStrings[p]));
      if IsSensitiveFlagName(ArgsStrings[p]) then
        NextArgIsSensitive := True;
    end;
    Inc(p);
  end;
  // Injected launch arguments
  for j := 0 to ActiveArgsList.Count - 1 do
  begin
    ArgsStrings[p] := ActiveArgsList[j];
    if NextArgIsSensitive then
    begin
      Log('Arg ' + IntToStr(p) + ' (injected): [REDACTED]');
      NextArgIsSensitive := False;
    end
    else
    begin
      Log('Arg ' + IntToStr(p) + ' (injected): ' + RedactSensitiveParam(ArgsStrings[p]));
      if IsSensitiveFlagName(ArgsStrings[p]) then
        NextArgIsSensitive := True;
    end;
    Inc(p);
  end;
  // Remaining arguments after the game executable
  for i := InsertAfter + 1 to ParamCount do
  begin
    ArgsStrings[p] := ParamStr(i);
    if NextArgIsSensitive then
    begin
      Log('Arg ' + IntToStr(p) + ': [REDACTED]');
      NextArgIsSensitive := False;
    end
    else
    begin
      Log('Arg ' + IntToStr(p) + ': ' + RedactSensitiveParam(ArgsStrings[p]));
      if IsSensitiveFlagName(ArgsStrings[p]) then
        NextArgIsSensitive := True;
    end;
    Inc(p);
  end;

  for i := 0 to High(ArgsStrings) do
    Args[i] := PChar(ArgsStrings[i]);
  Args[Length(ArgsStrings)] := nil;

  ActiveArgsList.Free;
  
  Log('------------------------------------------------------------------------');
  Log('Launching subprocess: ' + ArgsStrings[0]);
  Log('------------------------------------------------------------------------');
  
  // Setup tool logging in CentralLogDir
  MakoCentralLogFile := '';
  LsfgCentralLogFile := '';
  OptiCentralLogFile := '';
  DlssCentralLogFile := '';
  MangoCentralLogFile := '';
  SumiCentralLogFile := '';
  BasaltCentralLogFile := '';
  ReShadeCentralLogFile := '';
  HelixSRCentralLogFile := '';
  DlssNrCentralLogFile := '';
  AfmfCentralLogFile := '';
  InternalOptiLogPath := '';

  if GOverlayMangoHud then
  begin
    if CentralLogDir <> '' then
    begin
      MangoCentralLogFile := IncludeTrailingPathDelimiter(CentralLogDir) + 'mangohud.log';
      InitToolLogFile(MangoCentralLogFile, 'MangoHud', GameDir, IncludeTrailingPathDelimiter(ConfigDir) + 'MangoHud.conf');
      Log('MangoHud central log: ' + MangoCentralLogFile);
    end;
  end;

  if GOverlayLossless and (InterpolationMethod = 'mako') then
  begin
    if ProfileName = '' then
      ProfileName := ExtractFileName(ExcludeTrailingPathDelimiter(ConfigDir));

    if CentralLogDir <> '' then
    begin
      MakoCentralLogFile := IncludeTrailingPathDelimiter(CentralLogDir) + 'mako.log';
      InitToolLogFile(MakoCentralLogFile, 'MAKO', GameDir, TomlPath);
      Log('MAKO central log: ' + MakoCentralLogFile);
    end;
  end;

  if GOverlayLossless and (InterpolationMethod = 'lsfg') then
  begin
    if ProfileName = '' then
      ProfileName := ExtractFileName(ExcludeTrailingPathDelimiter(ConfigDir));

    if CentralLogDir <> '' then
    begin
      LsfgCentralLogFile := IncludeTrailingPathDelimiter(CentralLogDir) + 'lsfg.log';
      InitToolLogFile(LsfgCentralLogFile, 'lsfg-vk', GameDir, TomlPath);
      Log('lsfg-vk central log: ' + LsfgCentralLogFile);
    end;
  end;

  if GOverlayOptiscaler then
  begin
    if CentralLogDir <> '' then
    begin
      OptiCentralLogFile := IncludeTrailingPathDelimiter(CentralLogDir) + 'optiscaler.log';
      InitToolLogFile(OptiCentralLogFile, 'OptiScaler', GameDir, IncludeTrailingPathDelimiter(ConfigDir) + 'OptiScaler.ini');
      Log('OptiScaler central log: ' + OptiCentralLogFile);
    end;

    if UpscalerType = 1 then
    begin
      if CentralLogDir <> '' then
      begin
        DlssCentralLogFile := IncludeTrailingPathDelimiter(CentralLogDir) + 'dlss-enabler.log';
        InitToolLogFile(DlssCentralLogFile, 'DLSS Enabler', GameDir, '');
        Log('DLSS Enabler central log: ' + DlssCentralLogFile);
      end;
    end
    else if UpscalerType = 3 then
    begin
      if CentralLogDir <> '' then
      begin
        HelixSRCentralLogFile := IncludeTrailingPathDelimiter(CentralLogDir) + 'helixsr.log';
        InitToolLogFile(HelixSRCentralLogFile, 'HelixSR', GameDir, '');
        Log('HelixSR central log: ' + HelixSRCentralLogFile);
      end;
    end
    else if UpscalerType = 4 then
    begin
      if CentralLogDir <> '' then
      begin
        DlssNrCentralLogFile := IncludeTrailingPathDelimiter(CentralLogDir) + 'dlssnr-amd.log';
        InitToolLogFile(DlssNrCentralLogFile, 'DLSS-NR', GameDir, '');
        Log('DLSS-NR central log: ' + DlssNrCentralLogFile);
      end;
    end;
  end;

  if GOverlayLossless and (InterpolationMethod = 'afmf') then
  begin
    if CentralLogDir <> '' then
    begin
      AfmfCentralLogFile := IncludeTrailingPathDelimiter(CentralLogDir) + 'afmf.log';
      InitToolLogFile(AfmfCentralLogFile, 'AFMF', GameDir, '');
      Log('AFMF central log: ' + AfmfCentralLogFile);
    end;
  end;

  if GOverlayVkSumi then
  begin
    if CentralLogDir <> '' then
    begin
      SumiCentralLogFile := IncludeTrailingPathDelimiter(CentralLogDir) + 'vksumi.log';
      InitToolLogFile(SumiCentralLogFile, 'vkSumi', GameDir, IncludeTrailingPathDelimiter(ConfigDir) + 'vkSumi.conf');
      Log('vkSumi central log: ' + SumiCentralLogFile);
    end;
  end;

  if GOverlayVkBasalt then
  begin
    if CentralLogDir <> '' then
    begin
      BasaltCentralLogFile := IncludeTrailingPathDelimiter(CentralLogDir) + 'vkbasalt.log';
      InitToolLogFile(BasaltCentralLogFile, 'vkBasalt', GameDir, IncludeTrailingPathDelimiter(ConfigDir) + 'vkBasalt.conf');
      Log('vkBasalt central log: ' + BasaltCentralLogFile);
    end;
  end;

  if GOverlayReshade then
  begin
    if CentralLogDir <> '' then
    begin
      ReShadeCentralLogFile := IncludeTrailingPathDelimiter(CentralLogDir) + 'reshade.log';
      InitToolLogFile(ReShadeCentralLogFile, 'ReShade', GameDir, IncludeTrailingPathDelimiter(GameDir) + 'ReShade.ini');
      Log('ReShade central log: ' + ReShadeCentralLogFile);
    end;
  end;

  HasAnyToolLogging := GOverlayMangoHud or (GOverlayLossless and ((InterpolationMethod = 'mako') or (InterpolationMethod = 'lsfg') or (InterpolationMethod = 'afmf'))) or GOverlayOptiscaler or GOverlayVkSumi or GOverlayVkBasalt or GOverlayVkPost or GOverlayReshade;

  LoggerPid := -1;
  GamePid := -1;
  OrigStderr := -1;
  PipeFds[0] := -1;
  PipeFds[1] := -1;

  // If any tool logging is enabled, spawn background stderr filter process
  if HasAnyToolLogging and (
     (MakoCentralLogFile <> '') or
     (LsfgCentralLogFile <> '') or
     (OptiCentralLogFile <> '') or
     (DlssCentralLogFile <> '') or
     (MangoCentralLogFile <> '') or
     (SumiCentralLogFile <> '') or
     (BasaltCentralLogFile <> '') or
     (ReShadeCentralLogFile <> '') or
     (HelixSRCentralLogFile <> '') or
     (DlssNrCentralLogFile <> '') or
     (AfmfCentralLogFile <> '')
  ) then
  begin
    if fpPipe(PipeFds) = 0 then
    begin
      OrigStderr := fpDup(2);
      LoggerPid := fpFork;
      if LoggerPid = 0 then
      begin
        // Child: background logger process
        fpClose(PipeFds[1]);
        RunSubprocessLogger(PipeFds[0], OrigStderr,
          MakoCentralLogFile,
          LsfgCentralLogFile,
          OptiCentralLogFile,
          SumiCentralLogFile,
          BasaltCentralLogFile,
          MangoCentralLogFile,
          DlssCentralLogFile,
          HelixSRCentralLogFile,
          AfmfCentralLogFile,
          GameDir, CentralLogDir,
          (GOverlayLossless and (InterpolationMethod = 'mako')),
          (GOverlayLossless and (InterpolationMethod = 'lsfg')),
          GOverlayOptiscaler,
          GOverlayVkSumi,
          GOverlayVkBasalt,
          GOverlayMangoHud,
          (GOverlayOptiscaler and (UpscalerType = 1)),
          (GOverlayOptiscaler and (UpscalerType = 3)),
          (GOverlayLossless and (InterpolationMethod = 'afmf'))
        );
      end
      else if LoggerPid > 0 then
      begin
        GSupervisorLoggerPid := LoggerPid;
        // Parent: close read end in supervisor
        fpClose(PipeFds[0]);
        PipeFds[0] := -1;
      end;
    end;
  end;

  // Synchronize any existing tool logs from GameDir to CentralLogDir before game execution
  if CentralLogDir <> '' then
    SyncGameDirLogsToCentral(GameDir, CentralLogDir);

  // If launch splash is enabled, spawn bgmod-splash asynchronously
  if ShowLaunchSplash then
  begin
    SplashItems := TStringList.Create;
    try
      if GOverlayMangoHud then
        SplashItems.Add('MangoHud');

      if GOverlayOptiscaler then
      begin
        if UpscalerType = 1 then
          SplashItems.Add('DLSS Enabler')
        else if UpscalerType = 3 then
          SplashItems.Add('HelixSR')
        else if UpscalerType = 4 then
          SplashItems.Add('DLSS-NR')
        else
          SplashItems.Add('OptiScaler');
      end;

      if GOverlayLossless then
      begin
        if InterpolationMethod = 'afmf' then
          SplashItems.Add('Frame interpolation (AFMF)')
        else if InterpolationMethod = 'lsfg' then
          SplashItems.Add('Frame interpolation (lsfg-vk)')
        else if InterpolationMethod = 'mako' then
          SplashItems.Add('Frame interpolation (Mako)')
        else
          SplashItems.Add('Frame interpolation');
      end;

      if GOverlayVkBasalt then
        SplashItems.Add('vkBasalt');

      if GOverlayReshade then
        SplashItems.Add('ReShade');

      if GOverlayVkSumi then
        SplashItems.Add('vkSumi');

      if GOverlayVkNemu then
        SplashItems.Add('vkNemu');

      if GOverlayTweaks then
        SplashItems.Add('Environment Variables');

      if GetEnvironmentVariable('BGMOD_UPDATED') = '1' then
        SplashItems.Add('BGMod updated');

      if SplashItems.Count > 0 then
      begin
        SplashGameTitle := '';
        if GameDisplayName <> '' then
          SplashGameTitle := GameDisplayName
        else if (LowerCase(GameProfileName) <> 'bgmod') and (LowerCase(GameProfileName) <> 'global') and (GameProfileName <> '') then
          SplashGameTitle := GameProfileName
        else if TargetExeName <> '' then
          SplashGameTitle := ChangeFileExt(TargetExeName, '');

        // When launched from a Flatpak profile on the host, bgmod-splash needs the Flatpak Qt6 runtime
        SplashExe := FindSplashBinary(BgmodPath, SourceDir);
        if Pos('io.github.benjamimgois.goverlay', BgmodPath) > 0 then
        begin
          if FileExists('/.flatpak-info') and (GetEnvironmentVariable('FLATPAK_ID') <> 'io.github.benjamimgois.goverlay') then
          begin
            if FileSearch('flatpak-spawn', GetEnvironmentVariable('PATH')) <> '' then
            begin
              Log('Spawning launch splash via flatpak-spawn --host flatpak run --command=sh io.github.benjamimgois.goverlay');
              SpawnLaunchSplashAsync(SplashExe, SplashGameTitle, SplashItems, @EnvArgs[0], True, '', True);
            end
            else if SplashExe <> '' then
            begin
              Log('Spawning launch splash (fallback): ' + SplashExe);
              SpawnLaunchSplashAsync(SplashExe, SplashGameTitle, SplashItems, @EnvArgs[0]);
            end
            else
              Log('Launch splash skipped: bgmod-splash binary not found.');
          end
          else if not FileExists('/.flatpak-info') then
          begin
            TempStr := FileSearch('flatpak', GetEnvironmentVariable('PATH'));
            if (TempStr = '') and FileExists('/usr/bin/flatpak') then
              TempStr := '/usr/bin/flatpak';
            if TempStr <> '' then
            begin
              Log('Spawning launch splash via Flatpak: ' + TempStr + ' run --command=sh io.github.benjamimgois.goverlay');
              SpawnLaunchSplashAsync(SplashExe, SplashGameTitle, SplashItems, @EnvArgs[0], True, TempStr, False);
            end
            else if SplashExe <> '' then
            begin
              Log('Spawning launch splash (fallback): ' + SplashExe);
              SpawnLaunchSplashAsync(SplashExe, SplashGameTitle, SplashItems, @EnvArgs[0]);
            end
            else
              Log('Launch splash skipped: bgmod-splash binary not found.');
          end
          else
          begin
            if SplashExe <> '' then
            begin
              Log('Spawning launch splash: ' + SplashExe);
              SpawnLaunchSplashAsync(SplashExe, SplashGameTitle, SplashItems, @EnvArgs[0]);
            end
            else
              Log('Launch splash skipped: bgmod-splash binary not found.');
          end;
        end
        else
        begin
          if SplashExe <> '' then
          begin
            Log('Spawning launch splash: ' + SplashExe);
            SpawnLaunchSplashAsync(SplashExe, SplashGameTitle, SplashItems, @EnvArgs[0]);
          end
          else
            Log('Launch splash skipped: bgmod-splash binary not found.');
        end;
      end;
    finally
      SplashItems.Free;
    end;
  end;

  // Execute sequential pre-launch hooks with clean original environment before forking the game
  RunLaunchHookCommands('PreLaunch', PreLaunchList, OrigEnvStrings, 15);
  PreLaunchList.Free;

  GamePid := fpFork;
  if GamePid = 0 then
  begin
    // Child: redirect stderr to pipe write end if tool logging is active
    if PipeFds[1] >= 0 then
    begin
      fpDup2(PipeFds[1], 2);
      fpClose(PipeFds[1]);
    end;
    if OrigStderr >= 0 then
      fpClose(OrigStderr);

    execvpe(Args[0], @Args[0], @EnvArgs[0]);
    
    // If we reach here, execvpe failed
    Log('Error: execvpe failed');
    fpExit(127);
  end
  else if GamePid > 0 then
  begin
    GSupervisorGamePid := GamePid;

    // Parent supervisor: close pipe write end so bgmod does not keep the pipe open
    if PipeFds[1] >= 0 then
    begin
      fpClose(PipeFds[1]);
      PipeFds[1] := -1;
    end;
    if OrigStderr >= 0 then
    begin
      fpClose(OrigStderr);
      OrigStderr := -1;
    end;

    // Wait for game process to exit
    GameStatus := 0;
    while fpWaitPid(GamePid, GameStatus, 0) < 0 do
    begin
      if fpGetErrno <> ESysEINTR then
        Break;
    end;
    GSupervisorGamePid := -1;

    // Execute sequential post-launch hooks after game exits (including crash or signal)
    RunLaunchHookCommands('PostLaunch', PostLaunchList, OrigEnvStrings, 15);
    PostLaunchList.Free;
    OrigEnvStrings.Free;

    // Clean up background logger process if active
    if LoggerPid > 0 then
    begin
      LoggerStatus := 0;
      if fpKill(LoggerPid, 0) = 0 then
      begin
        fpKill(LoggerPid, SIGTERM);
        while fpWaitPid(LoggerPid, LoggerStatus, 0) < 0 do
        begin
          if fpGetErrno <> ESysEINTR then
            Break;
        end;
      end;
      GSupervisorLoggerPid := -1;
    end;

    EnvStrings.Free;

    if wIfExited(GameStatus) then
      Halt(wExitStatus(GameStatus))
    else if wIfSignaled(GameStatus) then
      Halt(128 + wTermSig(GameStatus))
    else
      Halt(0);
  end
  else
  begin
    Log('Error: fpFork for game process failed');
    if PipeFds[1] >= 0 then fpClose(PipeFds[1]);
    if OrigStderr >= 0 then fpClose(OrigStderr);
    if LoggerPid > 0 then
    begin
      fpKill(LoggerPid, SIGTERM);
      fpWaitPid(LoggerPid, LoggerStatus, 0);
    end;
    PostLaunchList.Free;
    OrigEnvStrings.Free;
    EnvStrings.Free;
    Halt(1);
  end;
  except
    on E: Exception do
    begin
      // Top-level crash diagnostics: class, message and backtrace go to stderr,
      // /tmp/bgmod.log and the central log (when resolved).
      Log('FATAL: unhandled ' + E.ClassName + ': ' + E.Message);
      Log('  at ' + BackTraceStrFunc(ExceptAddr));
      for k := 0 to ExceptFrameCount - 1 do
        Log('  at ' + BackTraceStrFunc(ExceptFrames[k]));
      if (CentralLogFile <> '') and (StartupLogBuffer <> nil) then
        FlushStartupLogToCentral;
      Halt(1);
    end;
  end;
end.
