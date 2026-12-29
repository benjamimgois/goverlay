program bgmod_uninstaller;

{$mode objfpc}{$H+}

uses
  tzguard, Classes, SysUtils, IniFiles, Process, BaseUnix, Unix, pe_utils;

function GetBGModPath: string; forward;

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

function setenv(name: PChar; value: PChar; overwrite: Integer): Integer; cdecl; external 'c' name 'setenv';
function execvp(file_: PChar; argv: PPChar): Integer; cdecl; external 'c' name 'execvp';

procedure SetEnvironmentVariable(const Name, Value: string);
begin
  setenv(PChar(Name), PChar(Value), 1);
end;

const
  BGMOD_UNINSTALLER_VERSION = '1.9.3';

var
  GameDir: string;
  CentralLogDir: string;
  CentralLogFile: string;
  UninstallerPath: string;

procedure UpdateCentralLogPaths;
var
  DataHome, GameDirName: string;
begin
  if GameDir = '' then Exit;
  GameDirName := ExtractFileName(ExcludeTrailingPathDelimiter(GameDir));
  if GameDirName = '' then Exit;
  
  if CentralLogFile = '' then
  begin
    DataHome := GetEnvironmentVariable('HOST_XDG_DATA_HOME');
    if DataHome = '' then
      DataHome := GetEnvironmentVariable('XDG_DATA_HOME');
    if DataHome = '' then
      DataHome := GetUserDir + '.local/share';
      
    CentralLogDir := IncludeTrailingPathDelimiter(DataHome) + 'goverlay' + PathDelim + 'logs' + PathDelim + GameDirName;
    CentralLogFile := IncludeTrailingPathDelimiter(CentralLogDir) + 'bgmod-uninstaller.log';
  end;
end;

procedure Log(const Msg: string);
var
  F: TextFile;
  LogMsg: string;
begin
  if (GameDir <> '') and (CentralLogFile = '') then
    UpdateCentralLogPaths;

  LogMsg := FormatDateTime('yyyy-MM-dd hh:nn:ss', Now) + ' - ' + Msg;
  WriteLn(LogMsg);
  
  // Append to /tmp/bgmod-uninstaller.log
  try
    AssignFile(F, '/tmp/bgmod-uninstaller.log');
    if FileExists('/tmp/bgmod-uninstaller.log') then
      Append(F)
    else
      Rewrite(F);
    WriteLn(F, LogMsg);
    CloseFile(F);
  except
    // ignore logging failures
  end;
  
  
  // Append to central GOverlay logs directory if resolved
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
  end;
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

procedure ResolveGameDirectory;
var
  Arg, ExePath, LutrisId, Cmd, Cand, FullPath, Ext: string;
  i, j, PosPipe, LastDoubleDash, CandidateIdx, InitialScore, BestScore: Integer;
  LauncherIni: TIniFile;
  LauncherList: TStringList;
  KeyLine, KeyName, EntryVal, TargetSub, Repl, CleanKey, ConfPath, TargetExeName, ConfigDirEnv, ResolvedExe: string;
  HeuristicRoot, CustomConfPath, CustomDir, CachedTarget: string;
  IsExecExt, MatchedLauncherRule: Boolean;
begin
  GameDir := '';
  TargetExeName := '';

  // 0. Check explicit CUSTOM_GAME_DIR override in bgmod.conf (highest precedence)
  CustomConfPath := '';
  ConfigDirEnv := GetEnvironmentVariable('BGMOD_CONFIG_DIR');
  if (ConfigDirEnv <> '') and FileExists(IncludeTrailingPathDelimiter(ConfigDirEnv) + 'bgmod.conf') then
    CustomConfPath := IncludeTrailingPathDelimiter(ConfigDirEnv) + 'bgmod.conf'
  else if FileExists(ExtractFilePath(ParamStr(0)) + 'bgmod.conf') then
    CustomConfPath := ExtractFilePath(ParamStr(0)) + 'bgmod.conf'
  else if FileExists(IncludeTrailingPathDelimiter(GetBGModPath) + 'bgmod.conf') then
    CustomConfPath := IncludeTrailingPathDelimiter(GetBGModPath) + 'bgmod.conf';

  CustomDir := '';
  CachedTarget := '';
  if CustomConfPath <> '' then
  begin
    try
      LauncherIni := TIniFile.Create(CustomConfPath);
      try
        CustomDir := NormalizeCustomGameDir(LauncherIni.ReadString('Config', 'CUSTOM_GAME_DIR', ''));
        CachedTarget := Trim(LauncherIni.ReadString('Config', 'TARGET_EXE', ''));
      finally
        LauncherIni.Free;
      end;
    except
    end;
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
        ConfPath := ExtractFilePath(ParamStr(0)) + 'bgmod.conf';
        if not FileExists(ConfPath) then
          ConfPath := IncludeTrailingPathDelimiter(GetBGModPath) + 'bgmod.conf';
          
        if FileExists(ConfPath) then
        begin
          LauncherIni := TIniFile.Create(ConfPath);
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

  // 3b. Check cached TARGET_EXE/GAME_DIR from bgmod.conf
  ConfigDirEnv := GetEnvironmentVariable('BGMOD_CONFIG_DIR');
  if ConfigDirEnv = '' then
    ConfigDirEnv := ExtractFilePath(ParamStr(0));
  if (GameDir = '') and (ConfigDirEnv <> '') and FileExists(IncludeTrailingPathDelimiter(ConfigDirEnv) + 'bgmod.conf') then
  begin
    try
      LauncherIni := TIniFile.Create(IncludeTrailingPathDelimiter(ConfigDirEnv) + 'bgmod.conf');
      try
        if TargetExeName = '' then
          TargetExeName := LauncherIni.ReadString('Config', 'TARGET_EXE', '');
        GameDir := LauncherIni.ReadString('Config', 'GAME_DIR', '');
        if GameDir <> '' then
          Log('Resolved GameDir from cached bgmod.conf: ' + GameDir + ' (exe: ' + TargetExeName + ')');
      finally
        LauncherIni.Free;
      end;
    except
    end;
  end;
  
  // 4. Unreal Engine subfolder resolution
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

function GetFileSize(const APath: string): Int64;
var
  sb: stat;
begin
  Result := -1;
  if (APath <> '') and (FpStat(PChar(APath), sb) = 0) then
    Result := sb.st_size;
end;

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

// Removes the DLSS-NR ReShade route GOverlay installs into 32-bit Direct3D 8/9
// games: every file and folder its dlssnr-amd-install.txt lists, relative to
// the game folder (folders end in '/'). Only for GOverlay's own installs
// (dlssnrroute in goverlay.vars); the generic cleanup below does not know
// these files (ReShade32.dll as a Vulkan layer, vulkan-1.dll, d3d8.dll...).
procedure RemoveDlssNrDx9Install(const AGameDir: string);
var
  Manifest: TStringList;
  ManifestPath, Entry, Target: string;
  LinkInfo: Stat;
  i: Integer;
begin
  if not SameText(ReadVarFromFile(IncludeTrailingPathDelimiter(AGameDir) + 'goverlay.vars', 'dlssnrroute'), 'reshade-dx9') then
    Exit;
  ManifestPath := IncludeTrailingPathDelimiter(AGameDir) + 'dlssnr-amd-install.txt';
  if not FileExists(ManifestPath) then Exit;
  Log('Removing the DLSS-NR ReShade route (32-bit DirectX 8/9)...');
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
      if (Entry[1] = '/') or (Copy(Entry, 1, 2) = '..') or (Pos('/..', Entry) > 0) then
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

function GetGOverlayBaseDataPath(const ARunningPath: string): string;
var
  DataHome, FlatpakBase: string;
  PosFlatpak: Integer;
begin
  PosFlatpak := Pos('io.github.benjamimgois.goverlay', ARunningPath);
  if PosFlatpak > 0 then
  begin
    FlatpakBase := Copy(ARunningPath, 1, PosFlatpak + Length('io.github.benjamimgois.goverlay'));
    Result := IncludeTrailingPathDelimiter(FlatpakBase) + 'data' + PathDelim + 'goverlay';
  end
  else
  begin
    DataHome := GetEnvironmentVariable('HOST_XDG_DATA_HOME');
    if DataHome = '' then
      DataHome := GetEnvironmentVariable('XDG_DATA_HOME');
    if DataHome = '' then
      DataHome := GetUserDir + '.local/share';
    Result := IncludeTrailingPathDelimiter(DataHome) + 'goverlay';
  end;
  Result := IncludeTrailingPathDelimiter(Result);
end;

// A proxy DLL is GOverlay-owned when:
// 1. Primary check: goverlay.vars in TargetDir records proxydll=<name>,
//    and FileName matches that recorded name.
// 2. Fallback check (legacy installs where proxydll is not yet recorded):
//    goverlay.vars exists and the file size of FileName matches one of the
//    candidate OptiScaler/proxy DLLs in GlobalPath or the central cache
//    directories. Third-party DLLs (e.g. ReShade) with differing sizes are preserved.
function IsProxyDllName(const FileName: string): Boolean; forward;

function IsGOverlayProxyFile(const TargetDir, FileName: string): Boolean;
var
  VarsFile, RecordedProxy, RecordedReshade, TargetFile: string;
  TargetSize: Int64;
  CandidatePath, GlobalPath, DataHome, ConfPath, TempCfg: string;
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

  // Fallback 1: check bgmod.conf in TargetDir or BGMOD_CONFIG_DIR
  ConfPath := IncludeTrailingPathDelimiter(TargetDir) + 'bgmod.conf';
  if not FileExists(ConfPath) then
  begin
    TempCfg := GetEnvironmentVariable('BGMOD_CONFIG_DIR');
    if TempCfg <> '' then
      ConfPath := IncludeTrailingPathDelimiter(TempCfg) + 'bgmod.conf';
  end;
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

  // 1. Check GlobalPath from GetBGModPath
  GlobalPath := GetBGModPath;
  if GlobalPath <> '' then
  begin
    if (TargetSize = GetFileSize(IncludeTrailingPathDelimiter(GlobalPath) + 'renames' + PathDelim + FileName)) or
       (TargetSize = GetFileSize(IncludeTrailingPathDelimiter(GlobalPath) + 'OptiScaler.dll')) then
    begin
      Result := True;
      Exit;
    end;
  end;

  // 1b. Check the per-game config payload
  TempCfg := GetEnvironmentVariable('BGMOD_CONFIG_DIR');
  if TempCfg <> '' then
  begin
    if TargetSize = GetFileSize(IncludeTrailingPathDelimiter(TempCfg) + FileName) then
    begin
      Result := True;
      Exit;
    end;
  end;

  // 2. Check central cache folders under GOverlay data path
  DataHome := GetGOverlayBaseDataPath(UninstallerPath);

  Folders[0] := 'optiscaler-stable';
  Folders[1] := 'optiscaler-edge';
  Folders[2] := 'optiscaler-custom';
  Folders[3] := 'dlssenabler-stable';
  Folders[4] := 'dlssenabler-edge';
  Folders[5] := 'optiscaler-helixsr';

  for f := 0 to High(Folders) do
  begin
    CandidatePath := IncludeTrailingPathDelimiter(DataHome) + Folders[f] + PathDelim;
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

  // 3. Check central ReShade bin folder under GOverlay data path/reshade/bin
  CandidatePath := IncludeTrailingPathDelimiter(DataHome) + 'reshade' + PathDelim + 'bin' + PathDelim;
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
begin
  Result := SameText(FileName, 'dxgi.dll') or
            SameText(FileName, 'winmm.dll') or
            SameText(FileName, 'dbghelp.dll') or
            SameText(FileName, 'version.dll') or
            SameText(FileName, 'wininet.dll') or
            SameText(FileName, 'winhttp.dll') or
            SameText(FileName, 'd3d12.dll') or
            SameText(FileName, 'd3d11.dll') or
            SameText(FileName, 'd3d9.dll') or
            SameText(FileName, 'opengl32.dll') or
            SameText(FileName, 'ReShade64.dll') or
            SameText(FileName, 'ReShade32.dll');
end;

// True only when the game file exists and its size matches the payload
// distributed by GOverlay in ASourceDir. When no source payload exists (or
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

// sizes differ), the file is treated as genuine and must not be deleted.
function IsGOverlaySourcePayload(const AGameDir, ASourceDir, FileName: string): Boolean;
var
  GameFile, SrcFile: string;
begin
  Result := False;
  if (AGameDir = '') or (ASourceDir = '') then Exit;
  GameFile := IncludeTrailingPathDelimiter(AGameDir) + FileName;
  SrcFile := IncludeTrailingPathDelimiter(ASourceDir) + FileName;
  if not FileExists(GameFile) or not FileExists(SrcFile) then Exit;
  Result := GetFileSize(GameFile) = GetFileSize(SrcFile);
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
  else if not IsOriginalGameFile then
  begin
    if IsProxyDllName(FileName) then
    begin
      if IsGOverlayProxyFile(TargetDir, FileName) then
        SafeDeleteFile(FullFile)
      else
        Log('Skipping deletion of third-party proxy DLL: ' + FullFile);
    end
    else
      SafeDeleteFile(FullFile);
  end;
end;


function GetBGModPath: string;
var
  Ini: TIniFile;
  IsStable: Boolean;
  ChannelFolder: string;
begin
  IsStable := True;
  if FileExists(IncludeTrailingPathDelimiter(UninstallerPath) + 'bgmod.conf') then
  begin
    Ini := TIniFile.Create(IncludeTrailingPathDelimiter(UninstallerPath) + 'bgmod.conf');
    try
      IsStable := Ini.ReadInteger('Config', 'OPT_CHANNEL', 0) <> 1;
    finally
      Ini.Free;
    end;
  end;

  if IsStable then
    ChannelFolder := 'optiscaler-stable'
  else
    ChannelFolder := 'optiscaler-edge';

  Result := IncludeTrailingPathDelimiter(GetGOverlayBaseDataPath(UninstallerPath)) + ChannelFolder;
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
  Candidates: array[0..10] of string = (
    'optiscaler.log',
    'dlss-enabler.log',
    'fakenvapi.log',
    'helixsr.log',
    'vksumi.log',
    'vkbasalt.log',
    'reshade.log',
    'mako.log',
    'lsfg.log',
    'bgmod-uninstaller.log',
    'mangohud.log'
  );
  i: Integer;
  FoundSrc, TargetDest: string;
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
  end;
end;

var
  TempStr, Key, Val, Line, CurrentOverrides, VarsFile: string;
  i, StartArgIdx: Integer;
  Args: array of PChar;
  ArgsStrings: array of string;
  IsGlobalUninstall: Boolean;
  BackupsDir: string;


{$if defined(CPUAARCH64) and defined(LINUX)}
procedure Dummy_libc_csu_init; cdecl; public name '__libc_csu_init';
begin
end;

procedure Dummy_libc_csu_fini; cdecl; public name '__libc_csu_fini';
begin
end;
{$endif}

begin
  GameDir := '';
  UninstallerPath := ExtractFilePath(ParamStr(0));

  // Original-DLL backup folder lives in the per-game GOverlay config dir.
  // Check explicit environment variables first (e.g. passed from GOverlay GUI
  // or scripts), otherwise resolve relative to UninstallerPath. Backups are only
  // restored from here; never written by the uninstaller.
  BackupsDir := GetEnvironmentVariable('BGMOD_BACKUPS_DIR');
  if BackupsDir <> '' then
    BackupsDir := IncludeTrailingPathDelimiter(BackupsDir)
  else
  begin
    TempStr := GetEnvironmentVariable('BGMOD_CONFIG_DIR');
    if TempStr <> '' then
    begin
      Key := ExtractFileName(ExcludeTrailingPathDelimiter(TempStr));
      Val := ExtractFilePath(ExcludeTrailingPathDelimiter(TempStr));
      if (Key <> '') and (LowerCase(ExtractFileName(ExcludeTrailingPathDelimiter(Val))) = 'gameconfig') and
         (LowerCase(Key) <> 'global') and (LowerCase(Key) <> 'bgmod') then
      begin
        BackupsDir := IncludeTrailingPathDelimiter(ExtractFilePath(ExcludeTrailingPathDelimiter(Val))) +
                      'backups' + PathDelim + Key + PathDelim;
        if not DirectoryExists(BackupsDir) then
          BackupsDir := IncludeTrailingPathDelimiter(TempStr) + 'backups' + PathDelim;
      end
      else
        BackupsDir := IncludeTrailingPathDelimiter(TempStr) + 'backups' + PathDelim;
    end
    else
      BackupsDir := UninstallerPath + 'backups' + PathDelim;
  end;
  
  // Resolve central GOverlay log path
  CentralLogDir := '';
  CentralLogFile := '';
  TempStr := GetEnvironmentVariable('BGMOD_CONFIG_DIR');
  if TempStr = '' then
    TempStr := UninstallerPath;
  if TempStr <> '' then
  begin
    TempStr := ExcludeTrailingPathDelimiter(TempStr);
    Key := ExtractFileName(TempStr); // GameName or 'bgmod'
    Val := ExtractFilePath(TempStr); // Parent folder path (e.g. gameconfig/ or share/goverlay/)
    if Val <> '' then
    begin
      Line := ExtractFileName(ExcludeTrailingPathDelimiter(Val));
      CurrentOverrides := ExtractFilePath(ExcludeTrailingPathDelimiter(Val));
      if LowerCase(Line) = 'gameconfig' then
      begin
        CentralLogDir := IncludeTrailingPathDelimiter(CurrentOverrides) + 'logs' + PathDelim + Key;
        CentralLogFile := IncludeTrailingPathDelimiter(CentralLogDir) + 'bgmod-uninstaller.log';
      end
      else if LowerCase(Key) = 'bgmod' then
      begin
        CentralLogDir := IncludeTrailingPathDelimiter(Val) + 'logs';
        CentralLogFile := IncludeTrailingPathDelimiter(CentralLogDir) + 'bgmod-uninstaller.log';
      end;
    end;
  end;

  Log('Executing bgmod-uninstaller v' + BGMOD_UNINSTALLER_VERSION + ': ' + ParamStr(0));

  IsGlobalUninstall := False;
  for i := 1 to ParamCount do
  begin
    if (ParamStr(i) = '--global') or (ParamStr(i) = '-g') then
    begin
      IsGlobalUninstall := True;
      Break;
    end;
  end;

  if IsGlobalUninstall then
  begin
    Log('========================= bgmod global uninstall =========================');
    // Get goverlay base folder (parent of cache folders)
    // ExtractFileDir of GetBGModPath is e.g. ~/.local/share/goverlay
    TempStr := IncludeTrailingPathDelimiter(ExtractFileDir(ExcludeTrailingPathDelimiter(GetBGModPath)));

    // Delete stable cache
    if DirectoryExists(TempStr + 'optiscaler-stable') then
    begin
      Log('Removing stable cache directory: ' + TempStr + 'optiscaler-stable');
      SafeDeleteDirectory(TempStr + 'optiscaler-stable');
    end;

    // Delete edge cache
    if DirectoryExists(TempStr + 'optiscaler-edge') then
    begin
      Log('Removing edge cache directory: ' + TempStr + 'optiscaler-edge');
      SafeDeleteDirectory(TempStr + 'optiscaler-edge');
    end;

    // Delete dlssenabler cache
    if DirectoryExists(TempStr + 'dlssenabler-stable') then
    begin
      Log('Removing dlssenabler stable cache directory: ' + TempStr + 'dlssenabler-stable');
      SafeDeleteDirectory(TempStr + 'dlssenabler-stable');
    end;
    if DirectoryExists(TempStr + 'dlssenabler-edge') then
    begin
      Log('Removing legacy dlssenabler edge cache directory: ' + TempStr + 'dlssenabler-edge');
      SafeDeleteDirectory(TempStr + 'dlssenabler-edge');
    end;

    // Delete bgmod template folder
    if DirectoryExists(TempStr + 'bgmod') then
    begin
      Log('Removing global bgmod template directory: ' + TempStr + 'bgmod');
      SafeDeleteDirectory(TempStr + 'bgmod');
    end;
    Exit;
  end;

  // Resolve the game folder directory
  ResolveGameDirectory;
  
  Log('========================= bgmod uninstaller initialization =========================');
  Log('Uninstaller location: ' + UninstallerPath);
  Log('Game directory: ' + GameDir);

  if GameDir <> '' then
  begin
    if not DirectoryExists(GameDir) then
      Log('Error: Resolved game directory does not exist: ' + GameDir)
    else if fpAccess(PChar(GameDir), W_OK) <> 0 then
      Log('Error: No write permission to game directory: ' + GameDir)
    else
    begin
      Log('Starting uninstallation from game directory...');

      // Delete legacy in-GameDir <file>.b backups (untrusted post-bug).
      // The new isolated-folder backup mechanism does not use these; any
      // leftover .b files come from the previous buggy SafeBackupFile that
      // could store a previous GOverlay proxy as the "original". Removing
      // them is unconditional so this uninstall cannot restore a proxy via
      // the old .b path (which no longer exists in SafeCleanOrRestore anyway,
      // but we delete the breadcrumbs so they don't linger in GameDir).
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'd3dcompiler_47.dll.b');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'amd_fidelityfx_dx12.dll.b');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'amd_fidelityfx_loader_dx12.dll.b');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'amd_fidelityfx_framegeneration_dx12.dll.b');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'amd_fidelityfx_upscaler_dx12.dll.b');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'amd_fidelityfx_vk.dll.b');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'libxess.dll.b');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'libxess_dx11.dll.b');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'libxess_fg.dll.b');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'libxell.dll.b');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'nvngx.dll.b');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'nvngx_dlss.dll.b');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'nvngx_dlssd.dll.b');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'nvngx_dlssg.dll.b');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'dxgi.dll.b');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'winmm.dll.b');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'dbghelp.dll.b');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'version.dll.b');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'wininet.dll.b');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'winhttp.dll.b');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'd3d11.dll.b');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'd3d9.dll.b');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'opengl32.dll.b');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'ReShade64.dll.b');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'ReShade32.dll.b');
      Log('Cleaned legacy in-GameDir .b breadcrumbs (if any).');

      // DLSS-NR ReShade route (32-bit Direct3D 8/9 games), by its manifest
      RemoveDlssNrDx9Install(GameDir);

      // Original game files (ONLY restore if backup exists, do NOT delete if no backup)
      SafeCleanOrRestore(GameDir, BackupsDir, 'd3dcompiler_47.dll', True);
      SafeCleanOrRestore(GameDir, BackupsDir, 'amd_fidelityfx_dx12.dll', True);
      SafeCleanOrRestore(GameDir, BackupsDir, 'amd_fidelityfx_framegeneration_dx12.dll', True);
      SafeCleanOrRestore(GameDir, BackupsDir, 'amd_fidelityfx_upscaler_dx12.dll', True);
      SafeCleanOrRestore(GameDir, BackupsDir, 'amd_fidelityfx_vk.dll', True);
      SafeCleanOrRestore(GameDir, BackupsDir, 'libxess.dll', True);
      SafeCleanOrRestore(GameDir, BackupsDir, 'libxess_dx11.dll', True);
      SafeCleanOrRestore(GameDir, BackupsDir, 'libxess_fg.dll', True);
      SafeCleanOrRestore(GameDir, BackupsDir, 'libxell.dll', True);
      
      // Copied proxy/supporting files (restore if backup exists, otherwise safe to delete)
      SafeCleanOrRestore(GameDir, BackupsDir, 'OptiScaler.dll', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'amdxcffx64.dll', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'amdvkffx64.dll', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'dxgi.dll', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'winmm.dll', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'dbghelp.dll', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'version.dll', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'wininet.dll', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'winhttp.dll', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'd3d12.dll', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'd3d11.dll', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'd3d9.dll', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'opengl32.dll', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'ReShade64.dll', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'ReShade32.dll', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'OptiScaler.ini', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'amd_fidelityfx_loader_dx12.dll', not IsGOverlayInstalledDll(GameDir, 'amd_fidelityfx_loader_dx12.dll'));
      SafeCleanOrRestore(GameDir, BackupsDir, 'OptiScaler.log', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'OptiScaler.asi', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'dlssg_to_fsr3_amd_is_better.dll', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'dlssg_to_fsr3.ini', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'dlssg_to_fsr3.log', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'nvapi64.dll', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'fakenvapi.ini', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'fakenvapi.log', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'fakenvapi.dll', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'nvngx.dll', True);
      SafeCleanOrRestore(GameDir, BackupsDir, 'nvngx.ini', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'nvngx_dlss.dll', not IsGOverlayInstalledDll(GameDir, 'nvngx_dlss.dll'));
      SafeCleanOrRestore(GameDir, BackupsDir, 'nvngx_dlssd.dll', not IsGOverlayInstalledDll(GameDir, 'nvngx_dlssd.dll'));
      SafeCleanOrRestore(GameDir, BackupsDir, 'nvngx_dlssg.dll', not IsGOverlayInstalledDll(GameDir, 'nvngx_dlssg.dll'));
      SafeCleanOrRestore(GameDir, BackupsDir, 'dlss-enabler.dll', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'dlss-enabler-upscaler.dll', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'dlss-enabler.log', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'dlss-enabler.ini', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'helixsr.ini', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'helixsr.log', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'nvngx-wrapper.dll', False);
      SafeCleanOrRestore(GameDir, BackupsDir, '_nvngx.dll', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'dlssg_to_fsr3_amd_is_better-3.0.dll', False);
      // Streamline DLLs:
      // Critical native host DLLs: sl.common.dll, sl.interposer.dll, sl.pcl.dll
      // These are required by games using Streamline (e.g. God of War Ragnarök).
      // They MUST be restored if backup exists, and MUST NOT be deleted if no backup exists.
      SafeCleanOrRestore(GameDir, BackupsDir, 'sl.common.dll', True);
      SafeCleanOrRestore(GameDir, BackupsDir, 'sl.interposer.dll', True);
      SafeCleanOrRestore(GameDir, BackupsDir, 'sl.pcl.dll', True);

      // Optional Streamline plugin DLLs: restore if backup exists, delete only if
      // explicitly recorded in installed_dlls manifest.
      SafeCleanOrRestore(GameDir, BackupsDir, 'sl.deepdvc.dll', not IsGOverlayInstalledDll(GameDir, 'sl.deepdvc.dll'));
      SafeCleanOrRestore(GameDir, BackupsDir, 'sl.directsr.dll', not IsGOverlayInstalledDll(GameDir, 'sl.directsr.dll'));
      SafeCleanOrRestore(GameDir, BackupsDir, 'sl.dlss.dll', not IsGOverlayInstalledDll(GameDir, 'sl.dlss.dll'));
      SafeCleanOrRestore(GameDir, BackupsDir, 'sl.dlss_d.dll', not IsGOverlayInstalledDll(GameDir, 'sl.dlss_d.dll'));
      SafeCleanOrRestore(GameDir, BackupsDir, 'sl.dlss_g.dll', not IsGOverlayInstalledDll(GameDir, 'sl.dlss_g.dll'));
      SafeCleanOrRestore(GameDir, BackupsDir, 'sl.imgui.dll', not IsGOverlayInstalledDll(GameDir, 'sl.imgui.dll'));
      SafeCleanOrRestore(GameDir, BackupsDir, 'sl.nis.dll', not IsGOverlayInstalledDll(GameDir, 'sl.nis.dll'));
      SafeCleanOrRestore(GameDir, BackupsDir, 'sl.nvperf.dll', not IsGOverlayInstalledDll(GameDir, 'sl.nvperf.dll'));
      SafeCleanOrRestore(GameDir, BackupsDir, 'sl.reflex.dll', not IsGOverlayInstalledDll(GameDir, 'sl.reflex.dll'));
      SafeCleanOrRestore(GameDir, BackupsDir, 'sl.template.dll', not IsGOverlayInstalledDll(GameDir, 'sl.template.dll'));
      SafeCleanOrRestore(GameDir, BackupsDir, 'sl.reflex_vk.dll', not IsGOverlayInstalledDll(GameDir, 'sl.reflex_vk.dll'));
      SafeCleanOrRestore(GameDir, BackupsDir, 'sl.common.log', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'sl.interposer.log', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'MangoHud.conf', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'vkBasalt.conf', False);
      SafeCleanOrRestore(GameDir, BackupsDir, 'vkSumi.conf', False);
      
      // Remove plugins folder (only files matching global plugins)
      CleanDirectory(IncludeTrailingPathDelimiter(GetBGModPath) + 'plugins', IncludeTrailingPathDelimiter(GameDir) + 'plugins');
      RemoveDir(IncludeTrailingPathDelimiter(GameDir) + 'plugins');
      if IsOptiScalerDirExternallyManaged(GameDir) then
        Log('OptiScaler directory is managed externally by Vortex or another mod manager; skipping deletion.')
      else
        SafeDeleteDirectory(IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler');
      SafeDeleteDirectory(IncludeTrailingPathDelimiter(GameDir) + 'D3D12_OptiScaler');
      SafeDeleteDirectory(IncludeTrailingPathDelimiter(GameDir) + 'HelixSR');
      SafeDeleteDirectory(IncludeTrailingPathDelimiter(GameDir) + 'helixsr-fg');
      SafeDeleteDirectory(IncludeTrailingPathDelimiter(GameDir) + 'dlssnr-amd');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'dlssnr-amd.ini');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'dlssnr_core.dll');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'nvngx.dll_dlssnr.dll');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'nvngx_dlssnr.dll');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'dlssnr-amd-install.txt');
      
      // Synchronize tool logs to central logs folder before removing files
      if CentralLogDir <> '' then
        SyncGameDirLogsToCentral(GameDir, CentralLogDir);

      // Remove wrappers and script configs
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'bgmod');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'fgmod');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'bgmod-uninstaller.sh');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'bgmod-remover.sh');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'bgmod.conf');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'bgmod.log');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'mako.log');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'lsfg.log');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'optiscaler.log');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'OptiScaler.log');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'dlss-enabler.log');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'fakenvapi.log');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'helixsr.log');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'helixsr.ini');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'mangohud.log');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'vksumi.log');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'vkbasalt.log');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'bgmod-uninstaller.log');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'MangoHud.conf');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'vkBasalt.conf');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'vkSumi.conf');
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'bgmod-uninstaller');
      VarsFile := IncludeTrailingPathDelimiter(GameDir) + 'goverlay.vars';
      if FileExists(VarsFile) and (ReadVarFromFile(VarsFile, 'reshadeproxy') <> '') then
      begin
        SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'ReShade.ini');
        SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'ReShade.log');
        SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'reshade.log');
        SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'ReShadeGUI.ini');
      end;
      SafeDeleteFile(IncludeTrailingPathDelimiter(GameDir) + 'goverlay.vars');
      
      Log('Uninstallation from game directory completed.');
    end;
  end;

  // Execute the game/original command if requested
  StartArgIdx := 1;
  while (StartArgIdx <= ParamCount) and ((ParamStr(StartArgIdx) = '--') or (ParamStr(StartArgIdx) = '--global') or (ParamStr(StartArgIdx) = '-g')) do
    Inc(StartArgIdx);
    
  if StartArgIdx > ParamCount then
  begin
    Log('bgmod uninstaller done.');
    Exit;
  end;
  
  TempStr := ParamStr(StartArgIdx);
  Log('Game Executable: ' + TempStr);
  
  SetLength(ArgsStrings, ParamCount - StartArgIdx + 1);
  SetLength(Args, ParamCount - StartArgIdx + 2);
  
  ArgsStrings[0] := TempStr;
  Args[0] := PChar(ArgsStrings[0]);
  
  for i := StartArgIdx + 1 to ParamCount do
  begin
    ArgsStrings[i - StartArgIdx] := ParamStr(i);
    Args[i - StartArgIdx] := PChar(ArgsStrings[i - StartArgIdx]);
    Log('Arg ' + IntToStr(i - StartArgIdx) + ': ' + ArgsStrings[i - StartArgIdx]);
  end;
  Args[ParamCount - StartArgIdx + 1] := nil;
  
  Log('------------------------------------------------------------------------');
  Log('Launching subprocess: ' + ArgsStrings[0]);
  Log('------------------------------------------------------------------------');
  
  execvp(Args[0], @Args[0]);
  
  // If we reach here, execvp failed
  Log('Error: execvp failed');
  Halt(127);
end.
