unit pe_utils;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TDetectedGraphicsApi = (
    gapiUnknown,
    gapiDX9,
    gapiDX11,
    gapiDX12,
    gapiOpenGL,
    gapiDX8
  );

function DetectPEGraphicsApi(const AExePath: string): TDetectedGraphicsApi;
function DetectLegacyDirect3DApi(const AExePath: string): TDetectedGraphicsApi;
function InferGameInstallRoot(const AInitialExePath, ASteamInstallPath: string): string;
function ScoreGameExecutableCandidate(const AExePath: string; const AInstallRoot: string = ''): Integer;
function ResolveRealGameExecutable(const AInitialExePath: string; const ASteamInstallPath: string = ''): string;
function ResolveRealGameExecutableEx(const AInitialExePath, ASteamInstallPath: string;
  out AInstallRoot: string; out AInitialScore, ABestScore: Integer): string;
function FindBestExeInSingleDir(const ADir: string): string;
function FindMainGameExecutable(const AGameDir: string): string;
function RecommendedProxyForApi(AApi: TDetectedGraphicsApi): string;
function GraphicsApiDisplayName(AApi: TDetectedGraphicsApi): string;

implementation

type
  TSectionRange = record
    VirtualAddress: LongWord;
    SpanSize: LongWord;
    PointerToRawData: LongWord;
  end;

function RvaToFileOffset(ARva: LongWord; const ASections: array of TSectionRange;
  AStreamSize: Int64; out AOffset: Int64): Boolean;
var
  i: Integer;
  StartVA, EndVA: Int64;
begin
  Result := False;
  for i := 0 to High(ASections) do
  begin
    StartVA := Int64(ASections[i].VirtualAddress);
    EndVA := StartVA + Int64(ASections[i].SpanSize);
    if (Int64(ARva) >= StartVA) and (Int64(ARva) < EndVA) then
    begin
      AOffset := Int64(ASections[i].PointerToRawData) + (Int64(ARva) - StartVA);
      if (AOffset >= 0) and (AOffset < AStreamSize) then
      begin
        Result := True;
        Exit;
      end;
    end;
  end;
end;

function ReadNullTerminatedAscii(AStream: TStream; AOffset: Int64): string;
var
  Buf: array[0..255] of Byte;
  BytesRead, i: Integer;
begin
  Result := '';
  if (AOffset < 0) or (AOffset >= AStream.Size) then Exit;
  AStream.Position := AOffset;
  BytesRead := AStream.Read(Buf, SizeOf(Buf));
  for i := 0 to BytesRead - 1 do
  begin
    if Buf[i] = 0 then
    begin
      SetString(Result, PAnsiChar(@Buf[0]), i);
      Exit;
    end;
  end;
  if BytesRead > 0 then
    SetString(Result, PAnsiChar(@Buf[0]), BytesRead);
end;

function DetectPEGraphicsApi(const AExePath: string): TDetectedGraphicsApi;
var
  Stream: TFileStream;
  PeOffset, ImportRVA: LongWord;
  OptOffset, DataDirOffset, SecTableOffset, CurOffset, NameOffset: Int64;
  Sig: array[0..3] of Byte;
  NumSections, OptHeaderSize, Magic: Word;
  SecRaw: array[0..39] of Byte;
  ImpRaw: array[0..19] of Byte;
  Sections: array of TSectionRange;
  VSize, VAddr, RSize, RPtr, OriginalFirstThunk, NameRVA, FirstThunk: LongWord;
  i, Count: Integer;
  DllName: string;
  HasD3D8, HasD3D9, HasD3D11, HasD3D12, HasDXGI, HasOpenGL: Boolean;
begin
  Result := gapiUnknown;
  if (AExePath = '') or not FileExists(AExePath) then Exit;

  HasD3D8 := False;
  HasD3D9 := False;
  HasD3D11 := False;
  HasD3D12 := False;
  HasDXGI := False;
  HasOpenGL := False;

  try
    Stream := TFileStream.Create(AExePath, fmOpenRead or fmShareDenyNone);
    try
      if Stream.Size < $40 then Exit;
      Stream.Position := $3C;
      if Stream.Read(PeOffset, SizeOf(PeOffset)) <> SizeOf(PeOffset) then Exit;
      PeOffset := LEtoN(PeOffset);

      if Int64(PeOffset) + 24 > Stream.Size then Exit;
      Stream.Position := PeOffset;
      if Stream.Read(Sig, SizeOf(Sig)) <> SizeOf(Sig) then Exit;
      if (Sig[0] <> $50) or (Sig[1] <> $45) or (Sig[2] <> 0) or (Sig[3] <> 0) then Exit;

      Stream.Position := Int64(PeOffset) + 6;
      if Stream.Read(NumSections, SizeOf(NumSections)) <> SizeOf(NumSections) then Exit;
      NumSections := LEtoN(NumSections);
      if (NumSections = 0) or (NumSections > 256) then Exit;

      Stream.Position := Int64(PeOffset) + 20;
      if Stream.Read(OptHeaderSize, SizeOf(OptHeaderSize)) <> SizeOf(OptHeaderSize) then Exit;
      OptHeaderSize := LEtoN(OptHeaderSize);

      OptOffset := Int64(PeOffset) + 24;
      if OptOffset + Int64(OptHeaderSize) > Stream.Size then Exit;
      if OptHeaderSize < 2 then Exit;

      Stream.Position := OptOffset;
      if Stream.Read(Magic, SizeOf(Magic)) <> SizeOf(Magic) then Exit;
      Magic := LEtoN(Magic);

      if Magic = $010B then
        DataDirOffset := OptOffset + 96   // PE32
      else if Magic = $020B then
        DataDirOffset := OptOffset + 112  // PE32+
      else
        Exit;

      // Ensure at least DataDirectory[0..1] (Export + Import) fit inside OptionalHeader
      if (DataDirOffset - OptOffset) + 16 > Int64(OptHeaderSize) then Exit;
      if DataDirOffset + 16 > Stream.Size then Exit;

      Stream.Position := DataDirOffset + 8;
      if Stream.Read(ImportRVA, SizeOf(ImportRVA)) <> SizeOf(ImportRVA) then Exit;
      ImportRVA := LEtoN(ImportRVA);
      if ImportRVA = 0 then Exit;

      SecTableOffset := OptOffset + Int64(OptHeaderSize);
      if SecTableOffset + Int64(NumSections) * 40 > Stream.Size then Exit;

      SetLength(Sections, NumSections);
      Stream.Position := SecTableOffset;
      for i := 0 to NumSections - 1 do
      begin
        if Stream.Read(SecRaw, SizeOf(SecRaw)) <> SizeOf(SecRaw) then Exit;
        Move(SecRaw[8], VSize, 4);
        Move(SecRaw[12], VAddr, 4);
        Move(SecRaw[16], RSize, 4);
        Move(SecRaw[20], RPtr, 4);
        VSize := LEtoN(VSize);
        VAddr := LEtoN(VAddr);
        RSize := LEtoN(RSize);
        RPtr := LEtoN(RPtr);

        Sections[i].VirtualAddress := VAddr;
        if VSize > RSize then
          Sections[i].SpanSize := VSize
        else
          Sections[i].SpanSize := RSize;
        Sections[i].PointerToRawData := RPtr;
      end;

      if not RvaToFileOffset(ImportRVA, Sections, Stream.Size, CurOffset) then Exit;

      Count := 0;
      while (CurOffset + 20 <= Stream.Size) and (Count < 512) do
      begin
        Inc(Count);
        Stream.Position := CurOffset;
        if Stream.Read(ImpRaw, SizeOf(ImpRaw)) <> SizeOf(ImpRaw) then Break;
        Move(ImpRaw[0], OriginalFirstThunk, 4);
        Move(ImpRaw[12], NameRVA, 4);
        Move(ImpRaw[16], FirstThunk, 4);
        OriginalFirstThunk := LEtoN(OriginalFirstThunk);
        NameRVA := LEtoN(NameRVA);
        FirstThunk := LEtoN(FirstThunk);

        if (OriginalFirstThunk = 0) and (NameRVA = 0) and (FirstThunk = 0) then Break;
        if NameRVA = 0 then
        begin
          Inc(CurOffset, 20);
          Continue;
        end;

        if RvaToFileOffset(NameRVA, Sections, Stream.Size, NameOffset) then
        begin
          DllName := LowerCase(ExtractFileName(ReadNullTerminatedAscii(Stream, NameOffset)));
          if DllName = 'd3d8.dll' then
            HasD3D8 := True
          else if DllName = 'd3d9.dll' then
            HasD3D9 := True
          else if DllName = 'd3d11.dll' then
            HasD3D11 := True
          else if DllName = 'd3d12.dll' then
            HasD3D12 := True
          else if DllName = 'dxgi.dll' then
            HasDXGI := True
          else if DllName = 'opengl32.dll' then
            HasOpenGL := True;
        end;

        Inc(CurOffset, 20);
      end;
    finally
      Stream.Free;
    end;
  except
    Exit(gapiUnknown);
  end;

  if HasD3D12 then
    Result := gapiDX12
  else if HasD3D11 or HasDXGI then
    Result := gapiDX11
  else if HasD3D9 then
    Result := gapiDX9
  else if HasD3D8 then
    Result := gapiDX8
  else if HasOpenGL then
    Result := gapiOpenGL;
end;

function IsIgnoredHelperExe(const AFileName: string): Boolean;
var
  Low: string;
begin
  Low := LowerCase(AFileName);
  Result :=
    (Pos('unins', Low) = 1) or
    (Pos('crashreport', Low) > 0) or
    (Pos('crashhandler', Low) > 0) or
    (Pos('crashpad', Low) > 0) or
    (Pos('bugreport', Low) > 0) or
    (Pos('unitycrashhandler', Low) > 0) or
    (Pos('vc_redist', Low) > 0) or
    (Pos('vcredist', Low) > 0) or
    (Pos('dxsetup', Low) > 0) or
    (Pos('dotnet', Low) > 0) or
    (Pos('ue4prereq', Low) > 0) or
    (Pos('ueprereq', Low) > 0) or
    (Pos('cef_process', Low) > 0) or
    (Pos('cefsubprocess', Low) > 0) or
    (Pos('zfgamebrowser', Low) > 0) or
    (Pos('easyanticheat', Low) > 0) or
    (Pos('beservice', Low) > 0) or
    (Pos('battleye', Low) > 0) or
    (Pos('crashclientreporter', Low) > 0) or
    (Pos('crashcapture', Low) > 0) or
    (Pos('epicwebhelper', Low) > 0) or
    (Pos('unrealcefsubprocess', Low) > 0) or
    (Pos('loginhelper', Low) > 0) or
    (Pos('errrep', Low) > 0) or
    (Pos('webbooster', Low) > 0) or
    (Pos('ace-service', Low) > 0) or
    (Pos('ace-setup', Low) > 0);
end;

function FileExistsInDirCaseInsensitive(const ADir, ATargetName: string): Boolean;
var
  SR: TSearchRec;
  LowTarget: string;
begin
  Result := False;
  if (ADir = '') or not DirectoryExists(ADir) then Exit;
  if FileExists(IncludeTrailingPathDelimiter(ADir) + ATargetName) then
    Exit(True);
  LowTarget := LowerCase(ATargetName);
  if FindFirst(IncludeTrailingPathDelimiter(ADir) + '*', faAnyFile and not faDirectory, SR) = 0 then
  begin
    try
      repeat
        if LowerCase(SR.Name) = LowTarget then
        begin
          Result := True;
          Break;
        end;
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;
end;

function DirectoryExistsCaseInsensitive(const AParentDir, ATargetDirName: string): Boolean;
var
  SR: TSearchRec;
  LowTarget: string;
begin
  Result := False;
  if (AParentDir = '') or not DirectoryExists(AParentDir) then Exit;
  if DirectoryExists(IncludeTrailingPathDelimiter(AParentDir) + ATargetDirName) then
    Exit(True);
  LowTarget := LowerCase(ATargetDirName);
  if FindFirst(IncludeTrailingPathDelimiter(AParentDir) + '*', faDirectory, SR) = 0 then
  begin
    try
      repeat
        if ((SR.Attr and faDirectory) <> 0) and (SR.Name <> '.') and (SR.Name <> '..') then
        begin
          if LowerCase(SR.Name) = LowTarget then
          begin
            Result := True;
            Break;
          end;
        end;
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;
end;

function DirHasNativeUpscalerDll(const ADir: string): Boolean;
var
  SR: TSearchRec;
  Low: string;
begin
  Result := False;
  if (ADir = '') or not DirectoryExists(ADir) then Exit;
  // Do not treat Goverlay-deployed upscaler DLLs as native game upscalers (prevents self-poisoning)
  if FileExistsInDirCaseInsensitive(ADir, 'goverlay.vars') then
    Exit(False);
  if FindFirst(IncludeTrailingPathDelimiter(ADir) + '*.dll', faAnyFile and not faDirectory, SR) = 0 then
  begin
    try
      repeat
        Low := LowerCase(SR.Name);
        if (Low = 'nvngx_dlss.dll') or
           (Low = 'nvngx_dlssd.dll') or
           (Low = 'nvngx_dlssg.dll') or
           (Low = 'libxess.dll') or
           (Low = 'libxess_fg.dll') or
           (Low = 'sl.interposer.dll') or
           (Pos('amd_fidelityfx_', Low) = 1) or
           (Pos('ffx_fsr', Low) = 1) then
        begin
          Result := True;
          Break;
        end;
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;
end;

function IsLauncherOrBinSubfolderName(const AFolderName: string): Boolean;
var
  Low: string;
begin
  Low := LowerCase(Trim(AFolderName));
  Result :=
    (Low = 'launcher') or
    (Low = '2klauncher') or
    (Low = 'paradox launcher') or
    (Low = 'pc_launcher') or
    (Low = 'app') or
    (Low = 'client') or
    (Low = 'update') or
    (Low = 'boot') or
    (Low = 'bin') or
    (Low = 'binaries') or
    (Low = 'binaries_dx12') or
    (Low = 'x64') or
    (Low = 'x64_dx12') or
    (Low = 'x86') or
    (Low = 'win64') or
    (Low = 'win32') or
    (Low = 'retail') or
    (Low = 'system') or
    (Pos('launcher', Low) > 0);
end;

procedure ScanTreeForBestExe(const ADir, AInstallRoot: string; ADepth, AMaxDepth: Integer;
  var BestPath: string; var BestScore: Integer; var BestSize: Int64); forward;

function ExtractSteamCommonGameRoot(const APath: string): string;
var
  Norm, LowNorm, Candidate: string;
  Idx, AfterCommon, SlashPos: Integer;
begin
  Result := '';
  if APath = '' then Exit;
  Norm := StringReplace(APath, '\', '/', [rfReplaceAll]);
  LowNorm := LowerCase(Norm);
  Idx := Pos('/steamapps/common/', LowNorm);
  if Idx = 0 then Exit;

  AfterCommon := Idx + Length('/steamapps/common/');
  if AfterCommon > Length(Norm) then Exit;

  SlashPos := Pos('/', Copy(Norm, AfterCommon, MaxInt));
  if SlashPos > 0 then
    Candidate := Copy(Norm, 1, AfterCommon + SlashPos - 2)
  else
    Candidate := Norm;

  Candidate := ExcludeTrailingPathDelimiter(Candidate);
  if (Length(Candidate) >= AfterCommon) and DirectoryExists(Candidate) then
    Result := Candidate;
end;

function IsGenericLibraryContainerDir(const ADir: string): Boolean;
var
  Clean, HomeDir, Base: string;
begin
  Clean := ExcludeTrailingPathDelimiter(Trim(ADir));
  if (Clean = '') or (Clean = '/') then
    Exit(True);

  HomeDir := ExcludeTrailingPathDelimiter(Trim(GetEnvironmentVariable('HOME')));
  if (HomeDir <> '') and (LowerCase(Clean) = LowerCase(HomeDir)) then
    Exit(True);

  Base := LowerCase(ExtractFileName(Clean));
  Result :=
    (Base = 'home') or
    (Base = 'users') or
    (Base = 'common') or
    (Base = 'steamapps') or
    (Base = 'games') or
    (Base = 'heroic') or
    (Base = 'lutris') or
    (Base = 'epic') or
    (Base = 'gog') or
    (Base = 'program files') or
    (Base = 'program files (x86)') or
    (Base = 'drive_c') or
    (Base = 'applications') or
    (Base = 'opt') or
    (Base = 'mnt') or
    (Base = 'media') or
    (Base = 'run');
end;

function HasLauncherEvidence(const AExePath: string): Boolean;
var
  FileName, ExeDir, BaseName, LowName, ParentFolderName: string;
  HasEngineSig: Boolean;
begin
  Result := False;
  if (AExePath = '') or not FileExists(AExePath) then Exit;

  FileName := ExtractFileName(AExePath);
  ExeDir := IncludeTrailingPathDelimiter(ExtractFilePath(AExePath));
  BaseName := ChangeFileExt(FileName, '');
  LowName := LowerCase(BaseName);
  ParentFolderName := LowerCase(ExtractFileName(ExcludeTrailingPathDelimiter(ExeDir)));

  if (Pos('launcher', LowName) > 0) or
     (Pos('prelauncher', LowName) > 0) or
     (Pos('dowser', LowName) > 0) or
     (Pos('patcher', LowName) > 0) or
     (Pos('updater', LowName) > 0) or
     (Pos('setup', LowName) > 0) or
     (Pos('install', LowName) > 0) or
     (LowName = 'boot') or
     (Pos('ffxivboot', LowName) > 0) or
     (Pos('webview', LowName) > 0) or
     (Pos('launcher', ParentFolderName) > 0) or
     (ParentFolderName = 'boot') then
    Exit(True);

  HasEngineSig :=
    DirectoryExistsCaseInsensitive(ExeDir, BaseName + '_Data') or
    FileExistsInDirCaseInsensitive(ExeDir, 'UnityPlayer.dll') or
    FileExistsInDirCaseInsensitive(ExeDir, 'GameAssembly.dll') or
    (Pos('-shipping', LowName) > 0);

  if (not HasEngineSig) and (not DirHasNativeUpscalerDll(ExeDir)) and
     (FileExistsInDirCaseInsensitive(ExeDir, 'libcef.dll') or
      FileExistsInDirCaseInsensitive(ExeDir, 'chrome_elf.dll') or
      FileExistsInDirCaseInsensitive(ExeDir, 'Qt5Core.dll') or
      FileExistsInDirCaseInsensitive(ExeDir, 'Qt6Core.dll') or
      FileExistsInDirCaseInsensitive(ExeDir, 'WebView2Loader.dll') or
      FileExistsInDirCaseInsensitive(ExeDir, 'icudtl.dat') or
      FileExistsInDirCaseInsensitive(ExeDir, 'resources.pak')) then
    Result := True;
end;

function InferGameInstallRoot(const AInitialExePath, ASteamInstallPath: string): string;
var
  CurDir, ParentDir, FolderName, SteamRoot, ProbePath: string;
  Steps, ProbeScore: Integer;
  ProbeSize: Int64;
begin
  if (ASteamInstallPath <> '') and DirectoryExists(ASteamInstallPath) then
    Exit(ExcludeTrailingPathDelimiter(ASteamInstallPath));

  SteamRoot := ExtractSteamCommonGameRoot(AInitialExePath);
  if SteamRoot <> '' then
    Exit(SteamRoot);

  if (AInitialExePath <> '') and DirectoryExists(AInitialExePath) then
    CurDir := ExcludeTrailingPathDelimiter(AInitialExePath)
  else
    CurDir := ExcludeTrailingPathDelimiter(ExtractFilePath(AInitialExePath));

  if CurDir = '' then Exit('');

  Steps := 0;
  while Steps < 3 do
  begin
    FolderName := LowerCase(ExtractFileName(CurDir));
    ParentDir := ExcludeTrailingPathDelimiter(ExtractFilePath(CurDir));
    if (ParentDir = '') or (ParentDir = CurDir) then Break;

    if IsLauncherOrBinSubfolderName(FolderName) or
       DirectoryExistsCaseInsensitive(ParentDir, 'Engine') then
    begin
      CurDir := ParentDir;
      Inc(Steps);
    end
    else
      Break;
  end;

  if (Steps = 0) and (AInitialExePath <> '') and FileExists(AInitialExePath) and
     HasLauncherEvidence(AInitialExePath) then
  begin
    ProbePath := '';
    ProbeScore := -1000;
    ProbeSize := -1;
    ScanTreeForBestExe(CurDir, CurDir, 0, 6, ProbePath, ProbeScore, ProbeSize);
    if ProbeScore < 25 then
    begin
      ParentDir := ExcludeTrailingPathDelimiter(ExtractFilePath(CurDir));
      if (ParentDir <> '') and (ParentDir <> CurDir) and
         DirectoryExists(ParentDir) and (not IsGenericLibraryContainerDir(ParentDir)) then
        CurDir := ParentDir;
    end;
  end;

  Result := CurDir;
end;

function GetSingleFileSize(const AFilePath: string): Int64;
var
  SR: TSearchRec;
begin
  Result := 0;
  if FindFirst(AFilePath, faAnyFile and not faDirectory, SR) = 0 then
  begin
    Result := SR.Size;
    FindClose(SR);
  end;
end;

function ScoreGameExecutableCandidate(const AExePath: string; const AInstallRoot: string = ''): Integer;
var
  FileName, ExeDir, BaseName, LowName, ParentFolderName, NormPath: string;
  HasUpscaler, HasEngineSig, HasLauncherPenalty: Boolean;
  Api: TDetectedGraphicsApi;
  FileSize: Int64;
begin
  Result := -1000;
  if (AExePath = '') or not FileExists(AExePath) then Exit;

  FileName := ExtractFileName(AExePath);
  if IsIgnoredHelperExe(FileName) then Exit;

  Result := 0;
  ExeDir := IncludeTrailingPathDelimiter(ExtractFilePath(AExePath));
  BaseName := ChangeFileExt(FileName, '');
  LowName := LowerCase(BaseName);
  ParentFolderName := LowerCase(ExtractFileName(ExcludeTrailingPathDelimiter(ExeDir)));
  NormPath := LowerCase(StringReplace(AExePath, '\', '/', [rfReplaceAll]));

  HasLauncherPenalty := False;
  if (Pos('launcher', LowName) > 0) or
     (Pos('prelauncher', LowName) > 0) or
     (Pos('dowser', LowName) > 0) or
     (Pos('patcher', LowName) > 0) or
     (Pos('updater', LowName) > 0) or
     (Pos('setup', LowName) > 0) or
     (Pos('install', LowName) > 0) or
     (LowName = 'boot') or
     (Pos('ffxivboot', LowName) > 0) or
     (Pos('webview', LowName) > 0) or
     (Pos('launcher', ParentFolderName) > 0) or
     (ParentFolderName = 'boot') then
  begin
    Dec(Result, 150);
    HasLauncherPenalty := True;
  end;

  HasUpscaler := DirHasNativeUpscalerDll(ExeDir);
  if HasUpscaler then
    Inc(Result, 120);

  HasEngineSig := False;

  // Unity Engine signature: <ExeBaseName>_Data folder and/or UnityPlayer.dll / GameAssembly.dll
  if DirectoryExistsCaseInsensitive(ExeDir, BaseName + '_Data') then
  begin
    HasEngineSig := True;
    Inc(Result, 100);
  end;
  if FileExistsInDirCaseInsensitive(ExeDir, 'UnityPlayer.dll') or
     FileExistsInDirCaseInsensitive(ExeDir, 'GameAssembly.dll') then
  begin
    HasEngineSig := True;
    Inc(Result, 60);
  end;

  // Unreal Engine Shipping signature (exclude Engine/Binaries/ tools unless explicitly -shipping)
  if (Pos('-shipping', LowName) > 0) or
     (((Pos('/binaries/win64/', NormPath) > 0) or (Pos('/binaries/win32/', NormPath) > 0)) and
      (Pos('/engine/binaries/', NormPath) = 0)) then
  begin
    HasEngineSig := True;
    Inc(Result, 90);
  end
  else if (Pos('/engine/binaries/', NormPath) > 0) then
  begin
    Dec(Result, 60);
  end
  else if DirectoryExistsCaseInsensitive(ExeDir, 'Engine') then
  begin
    // Root-level Unreal Engine bootstrapper sitting beside Engine/ directory
    Dec(Result, 40);
  end;

  // Common game binary directory bonus
  if (ParentFolderName = 'bin') or
     (ParentFolderName = 'x64') or
     (ParentFolderName = 'x86_64') or
     (ParentFolderName = 'x64_dx12') or
     (ParentFolderName = 'binaries') or
     (ParentFolderName = 'binaries_dx12') or
     (ParentFolderName = 'win64') or
     (ParentFolderName = 'retail') or
     (ParentFolderName = 'game') then
    Inc(Result, 25);

  if (Pos('dx12', ParentFolderName) > 0) or (Pos('dx12', LowName) > 0) then
    Inc(Result, 15);

  // Store / DRM / Middleware DLLs in the same directory
  if FileExistsInDirCaseInsensitive(ExeDir, 'steam_api64.dll') or
     FileExistsInDirCaseInsensitive(ExeDir, 'steam_api.dll') or
     FileExistsInDirCaseInsensitive(ExeDir, 'EOSSDK-Win64-Shipping.dll') or
     FileExistsInDirCaseInsensitive(ExeDir, 'galaxy64.dll') or
     FileExistsInDirCaseInsensitive(ExeDir, 'bink2w64.dll') then
    Inc(Result, 30);

  // CEF / Electron / Qt / WebView2 UI Launcher signature
  if (not HasUpscaler) and (not HasEngineSig) and
     (FileExistsInDirCaseInsensitive(ExeDir, 'libcef.dll') or
      FileExistsInDirCaseInsensitive(ExeDir, 'chrome_elf.dll') or
      FileExistsInDirCaseInsensitive(ExeDir, 'Qt5Core.dll') or
      FileExistsInDirCaseInsensitive(ExeDir, 'Qt6Core.dll') or
      FileExistsInDirCaseInsensitive(ExeDir, 'WebView2Loader.dll') or
      FileExistsInDirCaseInsensitive(ExeDir, 'icudtl.dat') or
      FileExistsInDirCaseInsensitive(ExeDir, 'resources.pak')) then
  begin
    Dec(Result, 100);
    HasLauncherPenalty := True;
  end;

  // PE Import Table 3D Graphics API
  Api := DetectPEGraphicsApi(AExePath);
  case Api of
    gapiDX12:   Inc(Result, 55);
    gapiDX11:   Inc(Result, 40);
    gapiDX8,
    gapiDX9,
    gapiOpenGL: Inc(Result, 30);
  end;

  // File size bonus
  FileSize := GetSingleFileSize(AExePath);
  if FileSize >= Int64(100) * 1024 * 1024 then
    Inc(Result, 35)
  else if FileSize >= Int64(20) * 1024 * 1024 then
    Inc(Result, 20)
  else if FileSize >= Int64(5) * 1024 * 1024 then
    Inc(Result, 10)
  else if (FileSize > 0) and (not HasLauncherPenalty) and
          ((FileSize >= 512 * 1024) or HasEngineSig or HasUpscaler or (Api <> gapiUnknown)) then
    Inc(Result, 5);
end;

function ShouldSkipCandidateScanDir(const ADirName: string): Boolean;
var
  Low: string;
begin
  Low := LowerCase(ADirName);
  Result :=
    (Low = '.') or
    (Low = '..') or
    (Low = '_commonredist') or
    (Low = 'directx') or
    (Low = 'vc') or
    (Low = 'vcredist') or
    (Low = 'dotnet') or
    (Low = 'mono') or
    (Low = 'monobleedingedge') or
    (Low = 'crashreportclient') or
    (Low = 'bugreportclient') or
    (Low = 'shadercache') or
    (Low = 'shaders') or
    (Low = 'plugins') or
    (Low = 'mods') or
    (Low = 'content') or
    (Low = 'paks') or
    (Low = 'cooked') or
    (Low = 'movies') or
    (Low = 'audio') or
    (Low = 'sound') or
    (Low = 'music') or
    (Low = 'logs') or
    (Low = 'saved') or
    (Low = 'intermediate') or
    (Low = 'deriveddatacache') or
    (Low = 'webcache') or
    (Low = 'easyanticheat') or
    (Low = 'battleye') or
    (Low = 'i18n') or
    (Low = 'l10n') or
    (Low = 'locale') or
    (Low = 'locales') or
    (Low = 'localization') or
    (Low = 'translation') or
    (Low = 'translations') or
    (Low = 'anticheatexpert') or
    (Low = 'extras') or
    (Low = 'redist') or
    ((Length(Low) > 5) and (Copy(Low, Length(Low) - 4, 5) = '_data'));
end;

procedure ScanTreeForBestExe(const ADir, AInstallRoot: string; ADepth, AMaxDepth: Integer;
  var BestPath: string; var BestScore: Integer; var BestSize: Int64);
var
  SR: TSearchRec;
  FullPath: string;
  CandScore: Integer;
  CandSize: Int64;
begin
  if (ADepth > AMaxDepth) or (ADir = '') or not DirectoryExists(ADir) then Exit;

  if FindFirst(IncludeTrailingPathDelimiter(ADir) + '*.exe', faAnyFile and not faDirectory, SR) = 0 then
  begin
    try
      repeat
        if not IsIgnoredHelperExe(SR.Name) then
        begin
          FullPath := IncludeTrailingPathDelimiter(ADir) + SR.Name;
          CandScore := ScoreGameExecutableCandidate(FullPath, AInstallRoot);
          CandSize := SR.Size;
          if (CandScore > BestScore) or
             ((CandScore = BestScore) and (CandSize > BestSize)) then
          begin
            BestScore := CandScore;
            BestSize := CandSize;
            BestPath := FullPath;
          end;
        end;
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;

  if ADepth >= AMaxDepth then Exit;

  if FindFirst(IncludeTrailingPathDelimiter(ADir) + '*', faDirectory, SR) = 0 then
  begin
    try
      repeat
        if ((SR.Attr and faDirectory) <> 0) and not ShouldSkipCandidateScanDir(SR.Name) then
        begin
          ScanTreeForBestExe(IncludeTrailingPathDelimiter(ADir) + SR.Name,
            AInstallRoot, ADepth + 1, AMaxDepth, BestPath, BestScore, BestSize);
        end;
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;
end;

function ResolveRealGameExecutableEx(const AInitialExePath, ASteamInstallPath: string;
  out AInstallRoot: string; out AInitialScore, ABestScore: Integer): string;
var
  BestPath: string;
  BestSize: Int64;
begin
  Result := AInitialExePath;
  AInstallRoot := '';
  AInitialScore := -1000;
  ABestScore := -1000;

  AInstallRoot := InferGameInstallRoot(AInitialExePath, ASteamInstallPath);
  if (AInstallRoot = '') or not DirectoryExists(AInstallRoot) then
    Exit;

  if (AInitialExePath <> '') and FileExists(AInitialExePath) then
    AInitialScore := ScoreGameExecutableCandidate(AInitialExePath, AInstallRoot);

  BestPath := '';
  BestSize := -1;
  ScanTreeForBestExe(AInstallRoot, AInstallRoot, 0, 6, BestPath, ABestScore, BestSize);

  if (BestPath <> '') and (ABestScore >= 25) then
  begin
    if (AInitialScore < 0) or (AInitialExePath = '') or not FileExists(AInitialExePath) then
      Result := BestPath
    else if (ABestScore >= AInitialScore + 30) then
      Result := BestPath;
  end;
end;

function ResolveRealGameExecutable(const AInitialExePath: string; const ASteamInstallPath: string = ''): string;
var
  InstallRoot: string;
  InitialScore, BestScore: Integer;
begin
  Result := ResolveRealGameExecutableEx(AInitialExePath, ASteamInstallPath,
    InstallRoot, InitialScore, BestScore);
end;

function FindBestExeInSingleDir(const ADir: string): string;
var
  CleanDir: string;
  BestScore: Integer;
  BestSize: Int64;
begin
  Result := '';
  if (ADir = '') or not DirectoryExists(ADir) then Exit;
  CleanDir := ExcludeTrailingPathDelimiter(ADir);
  BestScore := -1000;
  BestSize := -1;
  ScanTreeForBestExe(CleanDir, CleanDir, 0, 0, Result, BestScore, BestSize);
end;

function FindMainGameExecutable(const AGameDir: string): string;
var
  BestScore: Integer;
  BestSize: Int64;
begin
  Result := '';
  if (AGameDir = '') or not DirectoryExists(AGameDir) then Exit;
  BestScore := -1000;
  BestSize := -1;
  ScanTreeForBestExe(ExcludeTrailingPathDelimiter(AGameDir),
    ExcludeTrailingPathDelimiter(AGameDir), 0, 6, Result, BestScore, BestSize);
end;

// A renderer module that loads Direct3D at run time (LoadLibrary("d3d8.dll"),
// GetProcAddress("Direct3DCreate8")) has no import for it: Max Payne's
// e2driver\e2_d3d8_driver_mfc.dll does this. It counts when the module names
// d3d8.dll (or d3d9.dll) and its Direct3DCreate function, and no other
// graphics runtime: hooking and wrapper tools (DxWnd, say) name them all.
function DetectDynamicDirect3DLoad(const APath: string): TDetectedGraphicsApi;
const
  MAX_SCANNED_SIZE = 16 * 1024 * 1024;
  Runtimes: array[0..9] of string = ('d3d8.dll', 'd3d9.dll', 'd3d10.dll', 'd3d10_1.dll',
    'd3d11.dll', 'd3d12.dll', 'dxgi.dll', 'ddraw.dll', 'opengl32.dll', 'vulkan-1.dll');
var
  Stream: TFileStream;
  Data: AnsiString;
  Named: string;
  r, NamedCount: Integer;

  // ASCII or UTF-16 (LoadLibraryW)
  function Mentions(const AName: string): Boolean;
  var
    Wide: AnsiString;
    i: Integer;
  begin
    Result := Pos(AName, Data) > 0;
    if Result then Exit;
    SetLength(Wide, Length(AName) * 2);
    for i := 1 to Length(AName) do
    begin
      Wide[2 * i - 1] := AName[i];
      Wide[2 * i] := #0;
    end;
    Result := Pos(Wide, Data) > 0;
  end;

begin
  Result := gapiUnknown;
  Data := '';
  try
    Stream := TFileStream.Create(APath, fmOpenRead or fmShareDenyNone);
    try
      if (Stream.Size <= 0) or (Stream.Size > MAX_SCANNED_SIZE) then Exit;
      SetLength(Data, Stream.Size);
      Stream.ReadBuffer(Data[1], Stream.Size);
    finally
      Stream.Free;
    end;
  except
    Exit;
  end;
  Data := LowerCase(Data);
  NamedCount := 0;
  Named := '';
  for r := 0 to High(Runtimes) do
    if Mentions(Runtimes[r]) then
    begin
      Inc(NamedCount);
      Named := Runtimes[r];
    end;
  if NamedCount <> 1 then Exit;
  if (Named = 'd3d8.dll') and (Pos('direct3dcreate8', Data) > 0) then
    Result := gapiDX8
  else if (Named = 'd3d9.dll') and (Pos('direct3dcreate9', Data) > 0) then
    Result := gapiDX9;
end;

// Old games often load Direct3D from a renderer module instead of importing it
// in the exe (Max Payne: e2driver\e2_d3d8_driver_mfc.dll). Returns gapiDX8 or
// gapiDX9 when the exe imports d3d8.dll / d3d9.dll, or a DLL next to it or one
// folder below imports it or loads it at run time, and gapiUnknown otherwise.
// An exe that imports a newer API (DX11/DX12/OpenGL) is not a legacy Direct3D
// game. D3D8 wins over D3D9 in the module scan because a D3D8 game needs
// DXVK's d3d8.dll on top of what a D3D9 game needs.
function DetectLegacyDirect3DApi(const AExePath: string): TDetectedGraphicsApi;
const
  MAX_SCANNED_MODULES = 256;
  MAX_MODULE_SIZE = 64 * 1024 * 1024;
var
  ExeApi: TDetectedGraphicsApi;
  Scanned: Integer;
  FoundDX8, FoundDX9: Boolean;

  function IsOwnRuntimeDir(const ADirName: string): Boolean;
  var
    Low: string;
  begin
    Low := LowerCase(ADirName);
    Result := (Low = 'dlssnr-amd') or (Low = 'reshade-shaders') or
              (Low = 'vk-override') or (Low = 'optiscaler') or
              (Low = 'd3d12_optiscaler');
  end;

  // Modules the DLSS-NR and ReShade routes put in the game folder: they are
  // not the game's renderer, whatever they import.
  function IsOwnRuntimeModule(const AFileName: string): Boolean;
  var
    Low: string;
  begin
    Low := LowerCase(AFileName);
    Result := (Low = 'reshade32.dll') or (Low = 'reshade64.dll') or
              (Low = 'vulkan-1.dll') or (Low = 'winevulkan.dll');
  end;

  // A Direct3D runtime in the game folder is a copy or a wrapper (DXVK's
  // d3d8.dll, which the D3D8 route copies, imports d3d9.dll), not the renderer.
  function IsDirect3DRuntimeModule(const AFileName: string): Boolean;
  var
    Low: string;
  begin
    Low := LowerCase(AFileName);
    Result := (Low = 'd3d8.dll') or (Low = 'd3d9.dll') or (Low = 'd3d10.dll') or
              (Low = 'd3d10_1.dll') or (Low = 'd3d10core.dll') or (Low = 'd3d11.dll') or
              (Low = 'd3d12.dll') or (Low = 'd3d12core.dll') or (Low = 'dxgi.dll') or
              (Low = 'ddraw.dll') or (Low = 'opengl32.dll');
  end;

  procedure ScanDir(const ADir: string; ADepth: Integer);
  var
    SR: TSearchRec;
    Path: string;
    Api: TDetectedGraphicsApi;
  begin
    if FindFirst(IncludeTrailingPathDelimiter(ADir) + '*', faAnyFile, SR) <> 0 then Exit;
    try
      repeat
        if (SR.Name = '.') or (SR.Name = '..') then Continue;
        Path := IncludeTrailingPathDelimiter(ADir) + SR.Name;
        if (SR.Attr and faDirectory) <> 0 then
        begin
          if (ADepth = 0) and not ShouldSkipCandidateScanDir(SR.Name) and
             not IsOwnRuntimeDir(SR.Name) then
            ScanDir(Path, ADepth + 1);
        end
        else if SameText(ExtractFileExt(SR.Name), '.dll') and
                (SR.Size > 0) and (SR.Size <= MAX_MODULE_SIZE) and
                not IsOwnRuntimeModule(SR.Name) and not IsDirect3DRuntimeModule(SR.Name) then
        begin
          Inc(Scanned);
          Api := DetectPEGraphicsApi(Path);
          if Api = gapiUnknown then
            Api := DetectDynamicDirect3DLoad(Path);
          case Api of
            gapiDX8: FoundDX8 := True;
            gapiDX9: FoundDX9 := True;
          end;
        end;
      until FoundDX8 or (Scanned >= MAX_SCANNED_MODULES) or (FindNext(SR) <> 0);
    finally
      FindClose(SR);
    end;
  end;

begin
  Result := gapiUnknown;
  if (AExePath = '') or not FileExists(AExePath) then Exit;

  ExeApi := DetectPEGraphicsApi(AExePath);
  case ExeApi of
    gapiDX8, gapiDX9: Exit(ExeApi);
    gapiDX11, gapiDX12, gapiOpenGL: Exit(gapiUnknown);
  end;

  Scanned := 0;
  FoundDX8 := False;
  FoundDX9 := False;
  ScanDir(ExtractFileDir(AExePath), 0);
  if FoundDX8 then
    Result := gapiDX8
  else if FoundDX9 then
    Result := gapiDX9;
end;

function RecommendedProxyForApi(AApi: TDetectedGraphicsApi): string;
begin
  case AApi of
    gapiDX9:    Result := 'd3d9.dll';
    gapiDX11:   Result := 'dxgi.dll';
    gapiDX12:   Result := 'dxgi.dll';
    gapiOpenGL: Result := 'opengl32.dll';
  else
    Result := '';
  end;
end;

function GraphicsApiDisplayName(AApi: TDetectedGraphicsApi): string;
begin
  case AApi of
    gapiDX8:    Result := 'DirectX 8';
    gapiDX9:    Result := 'DirectX 9';
    gapiDX11:   Result := 'DirectX 11';
    gapiDX12:   Result := 'DirectX 12';
    gapiOpenGL: Result := 'OpenGL';
  else
    Result := '';
  end;
end;

end.
