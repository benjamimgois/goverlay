unit tzguard;

{
  Pre-initialization timezone guard for the bgmod wrapper family.

  Why this unit exists (see openspec change fix-bgmod-fpc-timezone-crash):
  the Free Pascal 3.2.2 runtime parses the system timezone file from the
  initialization section of the Unix unit, which runs before the program's
  begin block. That parser does not validate the TZif magic, does not bound
  the isdst byte it reads from the file, and writes it as an index into the
  two-entry TZNAME array. A file it cannot parse therefore faults the process
  before any GOverlay code (and any GOverlay log line) can run.

  Units initialize in uses-clause order, so a unit listed before anything that
  pulls in the standard RTL units can rewrite TZ before the runtime parses it.

  This unit must depend only on System, BaseUnix and ctypes. Adding Classes or
  any unit that depends on the RTL's file/time helpers would make the runtime
  initialize the Unix unit first and defeat the guard.
}

{$mode objfpc}{$H+}

interface

type
  TTzStringArray = array of string;

  TTzProbeEnv = record
    HasTz: Boolean;
    TzValue: string;
    HasTzDir: Boolean;
    TzDirValue: string;
    EtcTimezonePath: string;
    EtcLocaltimePath: string;
    AltLocaltimePath: string;
    ZoneInfoDir: string;
  end;

  TTzDecision = (tzAccepted, tzFallbackSafe, tzSafeSkip);

var
  { Original environment, captured before the guard changes anything. bgmod
    uses these to keep the launched game's environment untouched. }
  TzGuardHadTz: Boolean = False;
  TzGuardOriginalTz: string = '';
  TzGuardHadTzDir: Boolean = False;
  TzGuardOriginalTzDir: string = '';

  { Result of the last TzApply run, exposed for diagnostics and tests. }
  TzGuardDecision: TTzDecision = tzAccepted;
  TzGuardSourcePath: string = '';
  TzGuardSourceOrigin: string = '';
  TzGuardChosenPath: string = '';
  TzGuardReason: string = '';
  TzGuardLogPath: string = '';

function TzDefaultProbeEnv: TTzProbeEnv;
function TzReadProbeEnv: TTzProbeEnv;
function TzResolveSource(const AEnv: TTzProbeEnv; out APath, AOrigin: string): Boolean;
function TzValidateFile(const APath: string; out AReason: string): Boolean;
function TzValidateData(const AData: string; out AReason: string): Boolean;
function TzSystemUtcCandidates: TTzStringArray;
function TzEmbeddedUtcTzif: string;
function TzSafeSkipPath: string;
function TzSelectFallback(const ACandidates: array of string;
  const AEmbeddedTempPath: string; out APath, AReason: string): Boolean;
procedure TzApply(const ALogPath: string);

implementation

uses
  BaseUnix, ctypes;

function c_setenv(name, value: PAnsiChar; overwrite: cint): cint; cdecl; external 'c' name 'setenv';
function c_getenv(name: PAnsiChar): PAnsiChar; cdecl; external 'c' name 'getenv';
function c_time(tloc: Pointer): clong; cdecl; external 'c' name 'time';
function c_localtime_r(timer: Pointer; res: Pointer): Pointer; cdecl; external 'c' name 'localtime_r';

const
  DefaultZoneInfoDir = '/usr/share/zoneinfo';
  MaxTimezoneFileSize = 4 * 1024 * 1024;
  { A path that cannot be opened. FPC's ReadTimezoneFile exits early when the
    file is missing, which leaves num_types = 0 and makes GetLocalTimezone bail
    out safely. This is the last-resort guard, never a normal result. }
  SafeSkipPath = '/nonexistent/goverlay-timezone';

type
  TGlobalsTm = record
    tm_sec: cint;
    tm_min: cint;
    tm_hour: cint;
    tm_mday: cint;
    tm_mon: cint;
    tm_year: cint;
    tm_wday: cint;
    tm_yday: cint;
    tm_isdst: cint;
    tm_gmtoff: clong;
    tm_zone: PAnsiChar;
  end;

function TzTrim(const S: string): string;
var
  First, Last: Integer;
begin
  First := 1;
  Last := Length(S);
  while (First <= Last) and (S[First] in [' ', #9, #10, #13]) do
    Inc(First);
  while (Last >= First) and (S[Last] in [' ', #9, #10, #13]) do
    Dec(Last);
  Result := Copy(S, First, Last - First + 1);
end;

function TzFirstLine(const S: string): string;
var
  Cut: Integer;
begin
  Cut := Pos(#10, S);
  if Cut > 0 then
    Result := Copy(S, 1, Cut - 1)
  else
    Result := S;
  Cut := Pos(#13, Result);
  if Cut > 0 then
    Result := Copy(Result, 1, Cut - 1);
  Result := TzTrim(Result);
end;

function TzJoinPath(const ADir, AName: string): string;
var
  Base: string;
begin
  Base := ADir;
  if (Base <> '') and (Base[Length(Base)] <> '/') then
    Base := Base + '/';
  Result := Base + AName;
end;

function TzDirName(const APath: string): string;
var
  i: Integer;
begin
  i := Length(APath);
  while (i > 1) and (APath[i] <> '/') do
    Dec(i);
  if i <= 1 then
    Result := '/'
  else
    Result := Copy(APath, 1, i - 1);
end;

function TzPad2(AValue: Integer): string;
begin
  Result := Chr(Ord('0') + (AValue div 10) mod 10) + Chr(Ord('0') + AValue mod 10);
end;

function TzTimestamp: string;
var
  Stamp: clong;
  Tm: TGlobalsTm;
begin
  Stamp := c_time(nil);
  if c_localtime_r(@Stamp, @Tm) = nil then
    Exit('0000-00-00 00:00:00');
  Result :=
    Chr(Ord('0') + (Tm.tm_year + 1900) div 1000 mod 10) +
    Chr(Ord('0') + (Tm.tm_year + 1900) div 100 mod 10) +
    Chr(Ord('0') + (Tm.tm_year + 1900) div 10 mod 10) +
    Chr(Ord('0') + (Tm.tm_year + 1900) mod 10) + '-' +
    TzPad2(Tm.tm_mon + 1) + '-' + TzPad2(Tm.tm_mday) + ' ' +
    TzPad2(Tm.tm_hour) + ':' + TzPad2(Tm.tm_min) + ':' + TzPad2(Tm.tm_sec);
end;

{ Reads at most AMaxSize bytes from a regular file. Directories, missing files
  and read errors all fail with a reason instead of raising. }
function TzReadLimited(const APath: string; AMaxSize: Int64; out AData: string;
  out AReason: string): Boolean;
var
  Fd: cint;
  Info: Stat;
  Total: Int64;
  Chunk: ssize_t;
begin
  Result := False;
  AData := '';
  AReason := '';
  Fd := fpOpen(APath, O_RDONLY);
  if Fd < 0 then
  begin
    AReason := 'cannot open';
    Exit;
  end;
  try
    if fpFStat(Fd, Info) <> 0 then
    begin
      AReason := 'cannot stat';
      Exit;
    end;
    if (Info.st_mode and S_IFMT) <> S_IFREG then
    begin
      AReason := 'not a regular file';
      Exit;
    end;
    if Info.st_size > AMaxSize then
    begin
      AReason := 'file too large';
      Exit;
    end;
    if Info.st_size <= 0 then
    begin
      AReason := 'empty file';
      Exit;
    end;
    SetLength(AData, Info.st_size);
    Total := 0;
    while Total < Info.st_size do
    begin
      Chunk := fpRead(Fd, @PByte(AData)[Total], Info.st_size - Total);
      if Chunk < 0 then
      begin
        AData := '';
        AReason := 'read error';
        Exit;
      end;
      if Chunk = 0 then
        Break;
      Inc(Total, Chunk);
    end;
    SetLength(AData, Total);
    Result := Total > 0;
    if not Result then
      AReason := 'empty file';
  finally
    fpClose(Fd);
  end;
end;

function TzWriteFile(const APath, AData: string): Boolean;
var
  Fd: cint;
  Total, Written: Int64;
begin
  Result := False;
  Fd := fpOpen(APath, O_WRONLY or O_CREAT or O_TRUNC, TMode(420));
  if Fd < 0 then
    Exit;
  try
    Total := 0;
    while Total < Length(AData) do
    begin
      Written := fpWrite(Fd, @PByte(AData)[Total], Length(AData) - Total);
      if Written <= 0 then
        Exit;
      Inc(Total, Written);
    end;
    Result := True;
  finally
    fpClose(Fd);
  end;
end;

function TzAppendLog(const ALogPath, ALine: string): Boolean;
var
  Fd: cint;
  Data: string;
  Total, Written: Int64;
begin
  Result := False;
  if ALogPath = '' then
    Exit;
  Fd := fpOpen(ALogPath, O_WRONLY or O_CREAT or O_APPEND, TMode(420));
  if Fd < 0 then
    Exit;
  try
    Data := TzTimestamp + ' - tzguard: ' + ALine + #10;
    Total := 0;
    while Total < Length(Data) do
    begin
      Written := fpWrite(Fd, @PByte(Data)[Total], Length(Data) - Total);
      if Written <= 0 then
        Exit;
      Inc(Total, Written);
    end;
    Result := True;
  finally
    fpClose(Fd);
  end;
end;

function TzResolveLink(const APath: string): string;
var
  Target: string;
  LengthRead: cint;
  Buffer: array[0..4095] of Char;
begin
  LengthRead := fpReadLink(PChar(APath), @Buffer[0], SizeOf(Buffer));
  if LengthRead <= 0 then
    Exit(APath);
  SetLength(Target, LengthRead);
  Move(Buffer[0], Target[1], LengthRead);
  if (Target <> '') and (Target[1] <> '/') then
    Target := TzJoinPath(TzDirName(APath), Target);
  Result := Target;
end;

function TzBe32(AData: PByte; AOffset: Int64): Int64;
begin
  Result :=
    (Int64(AData[AOffset]) shl 24) or
    (Int64(AData[AOffset + 1]) shl 16) or
    (Int64(AData[AOffset + 2]) shl 8) or
    Int64(AData[AOffset + 3]);
end;

function TzDefaultProbeEnv: TTzProbeEnv;
begin
  Result.HasTz := False;
  Result.TzValue := '';
  Result.HasTzDir := False;
  Result.TzDirValue := '';
  Result.EtcTimezonePath := '/etc/timezone';
  Result.EtcLocaltimePath := '/etc/localtime';
  Result.AltLocaltimePath := '/usr/lib/zoneinfo/localtime';
  Result.ZoneInfoDir := DefaultZoneInfoDir;
end;

function TzReadProbeEnv: TTzProbeEnv;
var
  Value: PChar;
begin
  Result := TzDefaultProbeEnv;
  Value := c_getenv('TZ');
  Result.HasTz := Value <> nil;
  if Value <> nil then
    Result.TzValue := StrPas(Value);
  Value := c_getenv('TZDIR');
  Result.HasTzDir := Value <> nil;
  if Value <> nil then
  begin
    Result.TzDirValue := StrPas(Value);
    if Result.TzDirValue <> '' then
      Result.ZoneInfoDir := Result.TzDirValue;
  end;
end;

function TzResolveSource(const AEnv: TTzProbeEnv; out APath, AOrigin: string): Boolean;
var
  Name, Data, Reason: string;
  Info: Stat;
  ZoneDir: string;
begin
  Result := False;
  APath := '';
  AOrigin := '';
  ZoneDir := AEnv.ZoneInfoDir;
  if ZoneDir = '' then
    ZoneDir := DefaultZoneInfoDir;

  { Same precedence as FPC's Unix.GetTimezoneFile: only a TZ value that starts
    with ':' names a file. Any other TZ form is a POSIX rule string that the
    runtime ignores, so the guard must ignore it too. }
  if AEnv.HasTz and (AEnv.TzValue <> '') and (AEnv.TzValue[1] = ':') then
  begin
    Name := Copy(AEnv.TzValue, 2, MaxInt);
    if Name <> '' then
    begin
      if Name[1] = '/' then
        APath := Name
      else
        APath := TzJoinPath(ZoneDir, Name);
      AOrigin := 'TZ';
      Exit(True);
    end;
  end;

  if (AEnv.EtcTimezonePath <> '') and
     TzReadLimited(AEnv.EtcTimezonePath, 4096, Data, Reason) then
  begin
    Name := TzFirstLine(Data);
    if Name <> '' then
    begin
      if Name[1] = '/' then
        APath := Name
      else
        APath := TzJoinPath(ZoneDir, Name);
      AOrigin := AEnv.EtcTimezonePath;
      Exit(True);
    end;
  end;

  if (AEnv.EtcLocaltimePath <> '') and
     (fpStat(AEnv.EtcLocaltimePath, Info) = 0) then
  begin
    APath := TzResolveLink(AEnv.EtcLocaltimePath);
    AOrigin := AEnv.EtcLocaltimePath;
    Exit(True);
  end;

  if (AEnv.AltLocaltimePath <> '') and
     (fpStat(AEnv.AltLocaltimePath, Info) = 0) then
  begin
    APath := TzResolveLink(AEnv.AltLocaltimePath);
    AOrigin := AEnv.AltLocaltimePath;
    Exit(True);
  end;
end;

function TzValidateData(const AData: string; out AReason: string): Boolean;
var
  Data: PByte;
  Size: Int64;
  GmtCount, StdCount, LeapCount, TimeCount, TypeCount, CharCount: Int64;
  V1Size, TypesOffset, Index: Int64;
begin
  Result := False;
  AReason := '';
  Size := Length(AData);
  if Size < 44 then
  begin
    AReason := 'shorter than a TZif header';
    Exit;
  end;
  Data := PByte(AData);
  if (Data[0] <> Ord('T')) or (Data[1] <> Ord('Z')) or
     (Data[2] <> Ord('i')) or (Data[3] <> Ord('f')) then
  begin
    AReason := 'missing TZif magic';
    Exit;
  end;

  GmtCount := TzBe32(Data, 20);
  StdCount := TzBe32(Data, 24);
  LeapCount := TzBe32(Data, 28);
  TimeCount := TzBe32(Data, 32);
  TypeCount := TzBe32(Data, 36);
  CharCount := TzBe32(Data, 40);

  if (GmtCount > 65535) or (StdCount > 65535) or (LeapCount > 100000) or
     (TimeCount > 1000000) or (TypeCount > 100000) or (CharCount > 1000000) then
  begin
    AReason := 'implausible header counts';
    Exit;
  end;

  { FPC writes types[i].isstd/isgmt for every ttisstd/ttisgmt entry, so more
    entries than types would overflow the types array. }
  if (StdCount > TypeCount) or (GmtCount > TypeCount) then
  begin
    AReason := 'std/gmt type counts exceed type count';
    Exit;
  end;

  V1Size := 44 + TimeCount * 5 + TypeCount * 6 + CharCount +
    LeapCount * 8 + StdCount + GmtCount;
  if V1Size > Size then
  begin
    AReason := 'truncated v1 data block';
    Exit;
  end;

  TypesOffset := 44 + TimeCount * 5;
  Index := 0;
  while Index < TypeCount do
  begin
    if Data[TypesOffset + Index * 6 + 4] > 1 then
    begin
      AReason := 'out-of-range isdst flag';
      Exit;
    end;
    Inc(Index);
  end;

  Result := True;
end;

function TzValidateFile(const APath: string; out AReason: string): Boolean;
var
  Data, ReadReason: string;
begin
  Result := False;
  AReason := '';
  if APath = '' then
  begin
    AReason := 'no timezone path';
    Exit;
  end;
  if not TzReadLimited(APath, MaxTimezoneFileSize, Data, ReadReason) then
  begin
    AReason := ReadReason;
    Exit;
  end;
  Result := TzValidateData(Data, AReason);
end;

function TzSystemUtcCandidates: TTzStringArray;
begin
  SetLength(Result, 3);
  Result[0] := '/usr/share/zoneinfo/UTC';
  Result[1] := '/usr/share/zoneinfo/Etc/UTC';
  Result[2] := '/usr/lib/zoneinfo/UTC';
end;

function TzEmbeddedUtcTzif: string;
const
  { Minimal version-1 TZif: no transitions, one UTC/GMT type with an empty
    name. 20-byte magic block + 24-byte counts + 6-byte type + 1-byte name. }
  Payload: array[0..50] of Byte = (
    $54, $5A, $69, $66, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00,
    $00, $00, $00, $00, $00,
    $00, $00, $00, $00,  { ttisgmtcnt }
    $00, $00, $00, $00,  { ttisstdcnt }
    $00, $00, $00, $00,  { leapcnt }
    $00, $00, $00, $00,  { timecnt }
    $00, $00, $00, $01,  { typecnt }
    $00, $00, $00, $01,  { charcnt }
    $00, $00, $00, $00,  { utoff }
    $00,                 { isdst }
    $00,                 { desigidx }
    $00                  { names }
  );
var
  Index: Integer;
begin
  SetLength(Result, SizeOf(Payload));
  for Index := 0 to High(Payload) do
    Result[Index + 1] := Chr(Payload[Index]);
end;

function TzSafeSkipPath: string;
begin
  Result := SafeSkipPath;
end;

function TzSelectFallback(const ACandidates: array of string;
  const AEmbeddedTempPath: string; out APath, AReason: string): Boolean;
var
  Index: Integer;
  Candidate, ValidateReason, Embedded: string;
begin
  APath := '';
  AReason := '';
  for Index := Low(ACandidates) to High(ACandidates) do
  begin
    Candidate := ACandidates[Index];
    if TzValidateFile(Candidate, ValidateReason) then
    begin
      APath := Candidate;
      AReason := 'system UTC file';
      Exit(True);
    end;
  end;

  Embedded := TzEmbeddedUtcTzif;
  if (AEmbeddedTempPath <> '') and TzWriteFile(AEmbeddedTempPath, Embedded) and
     TzValidateFile(AEmbeddedTempPath, ValidateReason) then
  begin
    APath := AEmbeddedTempPath;
    AReason := 'embedded UTC TZif';
    Exit(True);
  end;

  APath := SafeSkipPath;
  AReason := 'no usable UTC file; safe skip';
  Result := True;
end;

function TzTempUtcPath: string;
var
  TempDir: PChar;
begin
  TempDir := c_getenv('TMPDIR');
  if (TempDir = nil) or (StrPas(TempDir) = '') then
    Result := '/tmp/goverlay-utc.tzif'
  else
    Result := TzJoinPath(StrPas(TempDir), 'goverlay-utc.tzif');
end;

function TzDefaultLogPath: string;
var
  ProgramName: string;
begin
  ProgramName := ParamStr(0);
  if Pos('uninstaller', ProgramName) > 0 then
    Result := '/tmp/bgmod-uninstaller.log'
  else if Pos('splash', ProgramName) > 0 then
    Result := '/tmp/bgmod-splash.log'
  else
    Result := '/tmp/bgmod.log';
end;

procedure TzApply(const ALogPath: string);
var
  Env: TTzProbeEnv;
  Resolved, Origin, Reason, FallbackPath, FallbackReason, Detail: string;
  ResolvedOk, Valid, FallbackUsed: Boolean;
begin
  Env := TzReadProbeEnv;
  TzGuardHadTz := Env.HasTz;
  TzGuardOriginalTz := Env.TzValue;
  TzGuardHadTzDir := Env.HasTzDir;
  TzGuardOriginalTzDir := Env.TzDirValue;
  TzGuardLogPath := ALogPath;

  TzGuardSourcePath := '';
  TzGuardSourceOrigin := '';
  TzGuardChosenPath := '';
  TzGuardReason := '';

  ResolvedOk := TzResolveSource(Env, Resolved, Origin);
  TzGuardSourcePath := Resolved;
  TzGuardSourceOrigin := Origin;

  Valid := False;
  if ResolvedOk then
    Valid := TzValidateFile(Resolved, Reason)
  else
    Reason := 'no timezone source found';

  FallbackUsed := False;
  if Valid then
  begin
    TzGuardDecision := tzAccepted;
    TzGuardChosenPath := Resolved;
    TzGuardReason := 'accepted';
  end
  else
  begin
    TzSelectFallback(TzSystemUtcCandidates, TzTempUtcPath, FallbackPath, FallbackReason);
    TzGuardChosenPath := FallbackPath;
    FallbackUsed := True;
    if FallbackPath = SafeSkipPath then
      TzGuardDecision := tzSafeSkip
    else
      TzGuardDecision := tzFallbackSafe;
    TzGuardReason := Reason + '; ' + FallbackReason;
  end;

  if TzGuardChosenPath <> '' then
    c_setenv('TZ', PAnsiChar(':' + TzGuardChosenPath), 1);

  if FallbackUsed then
    Detail := 'source=' + TzGuardSourceOrigin + ':' + TzGuardSourcePath +
      ' rejected=' + Reason + ' fallback=' + TzGuardChosenPath
  else
    Detail := 'source=' + TzGuardSourceOrigin + ':' + TzGuardSourcePath + ' accepted';

  TzAppendLog(ALogPath, Detail);
end;

initialization
  try
    TzApply(TzDefaultLogPath);
  except
    { The guard must never be the reason a wrapper fails to start. If anything
      unexpected happens, point TZ at the safe path so the runtime parser bails
      out cleanly instead of reading the original source. }
    c_setenv('TZ', PAnsiChar(':' + SafeSkipPath), 1);
  end;

end.
