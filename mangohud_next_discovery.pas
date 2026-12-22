unit mangohud_next_discovery;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, StrUtils, Math, fpjson, jsonparser, Process,
  mangohud_next_designer_model;

type
  TMhDiscSection = (mdsGPU, mdsCPU, mdsRAM, mdsBare, mdsOther);

  TMhDiscoveredMetric = record
    Id: string;
    BareKey: string;
    Section: TMhDiscSection;
    SectionName: string; // 'GPU', 'CPU', 'RAM', 'BARE' or the raw prefix
    Category: string;
    Title: string;
    MetricKey: string;
    Color: string;
    Role: string;
    MetricType: string;
    MetricUnit: string;
  end;

  TMhDiscoveredMetricArray = array of TMhDiscoveredMetric;
  TMhInt64Array = array of Int64;

  TMhDiscoveryState = class(TObject)
  public
    Fingerprint: string;
    SeenIds: TStringList;
    PendingIds: TStringList;
    AnnouncedIds: TStringList; // pending ids the popup already announced
    Items: array of TMhDiscoveredMetric;
    PendingGen: Integer;
    BannerDismissedGen: Integer;
    Loaded: Boolean; // a state file existed and parsed
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    function IsPending(const AId: string): Boolean;
    function IsSeen(const AId: string): Boolean;
    function IsAnnounced(const AId: string): Boolean;
    function HasUnannouncedPending: Boolean;
    function PendingCount: Integer;
    procedure MarkSeen(const AId: string);
    procedure MarkAnnounced(const AId: string);
    function BannerVisible: Boolean;
    procedure DismissBanner;
  end;

var
  // Test hook: when set, overrides the default discovery state location.
  DiscoveryStatePathOverride: string = '';

function MangoHudNextServerCandidatePaths: TStringList;
function ResolveMangoHudNextServerBinaryIn(const APaths: array of string): string;
function ResolveMangoHudNextServerBinary: string;
function FingerprintFile(const APath: string): string;
function ExtractPrintableTokens(const APath: string; ATokens: TStringList): Boolean;
function ExtractPrintableTokensAtOffsets(const APath: string; ATokens: TStringList;
  var AOffsets: TMhInt64Array): Boolean;
function HumanizeMetricToken(const AToken: string): string;
function HumanizeSectionMetricTitle(const ASectionName, ABareKey: string): string;
function ScanTokensForMetrics(const ATokens: TStringList): TMhDiscoveredMetricArray;
function ScanTokensForMetricsAtOffsets(const ATokens: TStringList;
  const AOffsets: array of Int64): TMhDiscoveredMetricArray;
function ScanBinaryFileForMetrics(const APath: string): TMhDiscoveredMetricArray;
function DiscoveredMetricToCatalogItem(const AMetric: TMhDiscoveredMetric): TMhChipCatalogItem;
procedure ApplyDiscoveredItemsToCatalog(const AItems: array of TMhDiscoveredMetric;
  const APendingIds: TStringList = nil);
function GetDiscoveryStatePath: string;
procedure LoadDiscoveryStateFromFile(AState: TMhDiscoveryState; const APath: string);
function SaveDiscoveryStateToFile(AState: TMhDiscoveryState; const APath: string): Boolean;
procedure LoadDiscoveryState(AState: TMhDiscoveryState);
procedure SaveDiscoveryState(AState: TMhDiscoveryState);
procedure SeedDiscoveryState(AState: TMhDiscoveryState);
function RunDiscoveryScan(AState: TMhDiscoveryState; const ABinaryPath: string): Boolean;
function ParseGetMetricsJson(const AJson: string;
  out AMetrics: TMhDiscoveredMetricArray): Boolean;
function RunGetMetricsText(const AExe: string; out AText: string): Boolean;
function RunGetMetricsDiscovery(AState: TMhDiscoveryState;
  const AExe: string = 'mangohud-next'): Boolean;
procedure ReconcileDiscovered(AState: TMhDiscoveryState;
  const AFound: TMhDiscoveredMetricArray; const ANewFingerprint: string;
  out AAddedPending: Boolean);

type
  TMhDiscoveryThread = class(TThread)
  private
    FOnDone: TNotifyEvent;
    FBinaryPath: string;
    procedure NotifyDone;
  protected
    procedure Execute; override;
  public
    constructor Create(ABinaryPath: string; AOnDone: TNotifyEvent);
    procedure CancelCallback;
  end;

implementation

const
  DISC_TOKEN_WINDOW = 16;
  DISC_BYTE_WINDOW = 768;

{ TMhDiscoveryState }

constructor TMhDiscoveryState.Create;
begin
  inherited Create;
  SeenIds := TStringList.Create;
  PendingIds := TStringList.Create;
  AnnouncedIds := TStringList.Create;
  Clear;
end;

destructor TMhDiscoveryState.Destroy;
begin
  SeenIds.Free;
  PendingIds.Free;
  AnnouncedIds.Free;
  inherited Destroy;
end;

procedure TMhDiscoveryState.Clear;
begin
  Fingerprint := '';
  SeenIds.Clear;
  PendingIds.Clear;
  AnnouncedIds.Clear;
  SetLength(Items, 0);
  PendingGen := 0;
  BannerDismissedGen := 0;
  Loaded := False;
end;

function TMhDiscoveryState.IsPending(const AId: string): Boolean;
begin
  Result := PendingIds.IndexOf(AId) >= 0;
end;

function TMhDiscoveryState.IsSeen(const AId: string): Boolean;
begin
  Result := SeenIds.IndexOf(AId) >= 0;
end;

function TMhDiscoveryState.IsAnnounced(const AId: string): Boolean;
begin
  Result := AnnouncedIds.IndexOf(AId) >= 0;
end;

function TMhDiscoveryState.HasUnannouncedPending: Boolean;
var
  i: Integer;
begin
  Result := False;
  for i := 0 to PendingIds.Count - 1 do
    if not IsAnnounced(PendingIds[i]) then
      Exit(True);
end;

function TMhDiscoveryState.PendingCount: Integer;
begin
  Result := PendingIds.Count;
end;

procedure TMhDiscoveryState.MarkSeen(const AId: string);
var
  i: Integer;
begin
  if AId = '' then Exit;
  i := PendingIds.IndexOf(AId);
  if i >= 0 then PendingIds.Delete(i);
  i := AnnouncedIds.IndexOf(AId);
  if i >= 0 then AnnouncedIds.Delete(i);
  if SeenIds.IndexOf(AId) < 0 then SeenIds.Add(AId);
end;

procedure TMhDiscoveryState.MarkAnnounced(const AId: string);
begin
  if (AId <> '') and (AnnouncedIds.IndexOf(AId) < 0) then
    AnnouncedIds.Add(AId);
end;

function TMhDiscoveryState.BannerVisible: Boolean;
begin
  Result := (PendingIds.Count > 0) and (BannerDismissedGen < PendingGen);
end;

procedure TMhDiscoveryState.DismissBanner;
begin
  BannerDismissedGen := PendingGen;
end;

{ Path resolution }

function IsFlatpakSandbox: Boolean;
begin
  Result := FileExists('/.flatpak-info');
end;

procedure AddCandidate(AList: TStringList; const APath: string);
begin
  if (APath <> '') and (AList.IndexOf(APath) < 0) then
    AList.Add(APath);
end;

function MangoHudNextServerCandidatePaths: TStringList;
var
  EnvBin, PathEnv, UserHome: string;
  Parts: TStringList;
  i: Integer;
begin
  Result := TStringList.Create;
  EnvBin := Trim(GetEnvironmentVariable('MANGOHUD_SERVER_BIN'));
  AddCandidate(Result, EnvBin);
  if IsFlatpakSandbox then
  begin
    AddCandidate(Result, '/usr/lib/extensions/vulkan/MangoHud/bin/mangohud-server');
    AddCandidate(Result, '/app/lib/extensions/vulkan/MangoHud/bin/mangohud-server');
    AddCandidate(Result, '/usr/lib/extensions/vulkan/MangoHud/libexec/mangohud-server');
    AddCandidate(Result, '/app/lib/extensions/vulkan/MangoHud/libexec/mangohud-server');
    AddCandidate(Result, '/usr/lib/extensions/vulkan/MangoHud/mangohud-server');
    AddCandidate(Result, '/app/lib/extensions/vulkan/MangoHud/mangohud-server');
  end
  else
  begin
    PathEnv := GetEnvironmentVariable('PATH');
    if PathEnv <> '' then
    begin
      Parts := TStringList.Create;
      try
        Parts.Delimiter := ':';
        Parts.StrictDelimiter := True;
        Parts.DelimitedText := PathEnv;
        for i := 0 to Parts.Count - 1 do
          if Trim(Parts[i]) <> '' then
            AddCandidate(Result, IncludeTrailingPathDelimiter(Trim(Parts[i])) + 'mangohud-server');
      finally
        Parts.Free;
      end;
    end;
    AddCandidate(Result, '/usr/bin/mangohud-server');
    AddCandidate(Result, '/usr/local/bin/mangohud-server');
    AddCandidate(Result, '/bin/mangohud-server');
    UserHome := GetEnvironmentVariable('HOME');
    if UserHome <> '' then
      AddCandidate(Result, IncludeTrailingPathDelimiter(UserHome) + '.local/bin/mangohud-server');
  end;
end;

function ResolveMangoHudNextServerBinaryIn(const APaths: array of string): string;
var
  i: Integer;
begin
  Result := '';
  for i := 0 to High(APaths) do
    if (APaths[i] <> '') and FileExists(APaths[i]) then
      Exit(APaths[i]);
end;

function ResolveMangoHudNextServerBinary: string;
var
  Candidates: TStringList;
  Arr: array of string;
  i: Integer;
begin
  Candidates := MangoHudNextServerCandidatePaths;
  try
    SetLength(Arr, Candidates.Count);
    for i := 0 to Candidates.Count - 1 do Arr[i] := Candidates[i];
    Result := ResolveMangoHudNextServerBinaryIn(Arr);
  finally
    Candidates.Free;
  end;
end;

{ Fingerprint }

function FingerprintFile(const APath: string): string;
var
  FS: TFileStream;
  Buf: array[0..65535] of Byte;
  N: int64;
  H: UInt64;
  i, ReadCount: Integer;
  Age: Integer;
begin
  Result := '';
  if (APath = '') or (not FileExists(APath)) then Exit;
  FS := nil;
  try
    try
      FS := TFileStream.Create(APath, fmOpenRead or fmShareDenyNone);
      H := UInt64($CBF29CE484222325);
      N := FS.Size;
      {$PUSH}
      {$Q-} // FNV-1a relies on unsigned wraparound; debug builds check overflow
      while True do
      begin
        ReadCount := FS.Read(Buf, SizeOf(Buf));
        if ReadCount <= 0 then Break;
        for i := 0 to ReadCount - 1 do
        begin
          H := H xor UInt64(Buf[i]);
          H := H * UInt64($100000001B3);
        end;
      end;
      {$POP}
      Age := FileAge(APath);
      Result := IntToStr(N) + ':' + IntToStr(Age) + ':' + LowerCase(IntToHex(Int64(H), 16));
    except
      Result := '';
    end;
  finally
    FS.Free;
  end;
end;

{ Token extraction }

function IsStandaloneTokenRun(const ARun: string): Boolean;
var
  i: Integer;
begin
  Result := (Length(ARun) >= 3) and (ARun[1] in ['A'..'Z', 'a'..'z', '0'..'9', '_']);
  if not Result then Exit;
  for i := 1 to Length(ARun) do
    if not (ARun[i] in ['A'..'Z', 'a'..'z', '0'..'9', '_']) then
      Exit(False);
end;

procedure FlushTokenRun(ATokens: TStringList; var AOffsets: TMhInt64Array;
  const ARun: string; ARunOffset: Int64);
begin
  // Only standalone runs (the whole printable run is one identifier-like
  // token) count: metric names in the string table are NUL-terminated
  // literals, while sentences/symbol fragments must not leak tokens.
  if not IsStandaloneTokenRun(ARun) then Exit;
  ATokens.Add(ARun);
  SetLength(AOffsets, Length(AOffsets) + 1);
  AOffsets[High(AOffsets)] := ARunOffset;
end;

function ExtractPrintableTokensAtOffsets(const APath: string; ATokens: TStringList;
  var AOffsets: TMhInt64Array): Boolean;
var
  FS: TFileStream;
  Buf: array[0..65535] of Byte;
  ReadCount, i: Integer;
  Run: string;
  RunOffset, ChunkBase, FilePos: Int64;
begin
  Result := False;
  SetLength(AOffsets, 0);
  if (APath = '') or (not FileExists(APath)) then Exit;
  FS := nil;
  try
    try
      FS := TFileStream.Create(APath, fmOpenRead or fmShareDenyNone);
      if FS.Size > 64 * 1024 * 1024 then Exit;
      Run := '';
      RunOffset := -1;
      FilePos := 0;
      while True do
      begin
        ChunkBase := FilePos;
        ReadCount := FS.Read(Buf, SizeOf(Buf));
        if ReadCount <= 0 then Break;
        FilePos := FilePos + ReadCount;
        for i := 0 to ReadCount - 1 do
        begin
          if (Buf[i] >= 32) and (Buf[i] <= 126) then
          begin
            if Run = '' then RunOffset := ChunkBase + i;
            Run := Run + Chr(Buf[i]);
          end
          else
          begin
            if Length(Run) >= 3 then FlushTokenRun(ATokens, AOffsets, Run, RunOffset);
            Run := '';
            RunOffset := -1;
          end;
        end;
      end;
      if Length(Run) >= 3 then FlushTokenRun(ATokens, AOffsets, Run, RunOffset);
      Result := True;
    except
      Result := False;
    end;
  finally
    FS.Free;
  end;
end;

function ExtractPrintableTokens(const APath: string; ATokens: TStringList): Boolean;
var
  Offsets: array of Int64;
begin
  Result := ExtractPrintableTokensAtOffsets(APath, ATokens, Offsets);
end;

{ Humanization }

function HumanizeMetricToken(const AToken: string): string;
var
  Parts: TStringList;
  i: Integer;
  W, U: string;
begin
  Result := '';
  Parts := TStringList.Create;
  try
    Parts.Delimiter := '_';
    Parts.StrictDelimiter := True;
    Parts.DelimitedText := AToken;
    for i := 0 to Parts.Count - 1 do
    begin
      W := Parts[i];
      if W = '' then Continue;
      U := UpperCase(W);
      if (U = 'GPU') or (U = 'CPU') or (U = 'RAM') or (U = 'FPS') or (U = 'VRAM') or (U = 'OS') or
         (U = 'GTT') or (U = 'HUD') or (U = 'HDR') then
        W := U
      else
        W := UpperCase(Copy(W, 1, 1)) + LowerCase(Copy(W, 2, Length(W)));
      if Result <> '' then Result := Result + ' ';
      Result := Result + W;
    end;
  finally
    Parts.Free;
  end;
  if Result = '' then Result := AToken;
end;

function HumanizeSectionMetricTitle(const ASectionName, ABareKey: string): string;
var
  Base, UBase, Sec: string;
begin
  Base := HumanizeMetricToken(ABareKey);
  UBase := UpperCase(Base);
  Sec := UpperCase(Trim(ASectionName));
  if (Sec = 'RAM') and (Pos('RAM', UBase) <> 1) then
    Result := 'RAM ' + Base
  else if (Sec = 'CPU_CORE') and (Pos('CPU CORE', UBase) <> 1) then
    Result := 'CPU Core ' + Base
  else if (Sec = 'CPU') and (Pos('CPU', UBase) <> 1) then
    Result := 'CPU ' + Base
  else if (Sec = 'GPU') and (Pos('GPU', UBase) <> 1) and
          (Pos('VRAM', UBase) <> 1) and (Pos('GTT', UBase) <> 1) then
    Result := 'GPU ' + Base
  else
    Result := Base;
end;

{ Anchored scan }

type
  TMhAnchor = record
    Bare: string;
    SectionName: string;
    Section: TMhDiscSection;
    Category: string;
    Color: string;
    Role: string;
  end;

procedure SplitMetricKey(const AKey: string; out ASectionName: string;
  out ASection: TMhDiscSection; out ABare: string; const ACategory: string);
var
  DotPos: Integer;
  Prefix: string;
begin
  DotPos := Pos('.', AKey);
  if DotPos > 1 then
  begin
    Prefix := UpperCase(Copy(AKey, 1, DotPos - 1));
    ABare := UpperCase(Copy(AKey, DotPos + 1, MaxInt));
    ASectionName := Prefix;
    if Prefix = 'GPU' then ASection := mdsGPU
    else if Prefix = 'CPU' then ASection := mdsCPU
    else if Prefix = 'RAM' then ASection := mdsRAM
    else ASection := mdsOther;
  end
  else
  begin
    ABare := UpperCase(AKey);
    ASectionName := 'BARE';
    ASection := mdsBare;
  end;
  if ACategory <> '' then ; // category resolved by caller
end;

function IsAllCapsToken(const AToken: string): Boolean;
var
  i: Integer;
begin
  Result := (Length(AToken) >= 4) and (AToken[1] in ['A'..'Z']);
  if not Result then Exit;
  for i := 1 to Length(AToken) do
    if not (AToken[i] in ['A'..'Z', '0'..'9', '_']) then
      Exit(False);
end;

function IsDeniedDiscoveryToken(const AToken: string): Boolean;
var
  i: Integer;
  AllSame, HasVowel: Boolean;
begin
  // Shape rejects: trailing underscore fragments and repeated-char filler
  // ('XXXXXXXX', 'FFFFFFFF') that printable-run mining picks up.
  if (Length(AToken) > 0) and (AToken[Length(AToken)] = '_') then
    Exit(True);
  AllSame := True;
  HasVowel := False;
  for i := 1 to Length(AToken) do
  begin
    if AToken[i] <> AToken[1] then AllSame := False;
    if AToken[i] in ['A', 'E', 'I', 'O', 'U'] then HasVowel := True;
  end;
  if AllSame then Exit(True);
  if (Length(AToken) >= 8) and (not HasVowel) then Exit(True);
  // Prefix families that are environment/D-Bus/logging names, not metrics.
  if (Pos('XDG_', AToken) = 1) or (Pos('LD_PRELOAD', AToken) = 1) or
     (Pos('DBUS_', AToken) = 1) or (Pos('BUS_', AToken) = 1) or
     (Pos('SPDLOG', AToken) = 1) or (Pos('MANGOHUD_LOG', AToken) = 1) or
     (Pos('WAYLAND_', AToken) = 1) or
     (Pos('DISABLE_MANGOHUD', AToken) = 1) then
    Exit(True);
  // Non-metric literals observed in the server string table (engines,
  // vendors, generic words) plus format placeholders. Metric-shaped real
  // names are deliberately not listed here.
  case AToken of
    'DXVK', 'VKD3D', 'VULKAN', 'OPENGL', 'WINED3D', 'ZINK', 'DAMAVAND',
    'FERAL3D', 'MANGOHUD', 'SERVER', 'CLIENT', 'TRUE', 'FALSE', 'NULL',
    'UNIX', 'SOCKET', 'DBUS', 'SYSTEMD', 'WAYLAND', 'XDG', 'HOME',
    'KERNEL32', 'WINDOWS', 'LINUX', 'UNKNOWN', 'DEFAULT', 'CURRENT',
    'ENABLED', 'DISABLED', 'ERROR', 'WARNING', 'DEBUG', 'INFO',
    'ENOENT', 'EINVAL', 'EACCES', 'EPERM', 'ENODEV', 'PRETTY_NAME',
    'NVIDIA', 'PUBLIC', 'IN_SET',
    'GET_SYSTEM', 'SET_OPTION', 'HIDE_HUD', 'TOGGLE_HUD', 'PREFLIGHT',
    'REQUEST_FD', 'INTROSPECT', 'PROPERTIES', 'PEER', 'FPS_LIMIT':
      Result := True;
  else
    Result := False;
  end;
end;

function ScanTokensForMetricsCore(const ATokens: TStringList;
  const AOffsets: array of Int64; AUseOffsets: Boolean): TMhDiscoveredMetricArray;
var
  Anchors: array of TMhAnchor;
  KnownBare: TStringList;
  OccAnchorIdx: array of Integer;
  OccTokenIdx: array of Integer;
  Results: array of TMhDiscoveredMetric;
  ResultDist: array of Int64;
  Item: TMhChipCatalogItem;
  SecName, Bare: string;
  Sec: TMhDiscSection;
  i, j, k, BestAnchor, OccCount: Integer;
  BestDist, Dist: Int64;
  Tok, UTok: string;
  Anchor: TMhAnchor;
  Metric: TMhDiscoveredMetric;
  FoundExisting: Boolean;
begin
  SetLength(Result, 0);
  if ATokens = nil then Exit;
  Anchors := nil;
  KnownBare := TStringList.Create;
  try
    // Anchors + known set from the built-in catalog only.
    for i := 0 to GetBuiltInChipCatalogCount - 1 do
    begin
      Item := GetBuiltInChipCatalogItem(i);
      if Item.MetricKey = '' then Continue;
      SplitMetricKey(Item.MetricKey, SecName, Sec, Bare, Item.Category);
      if KnownBare.IndexOf(Bare) < 0 then KnownBare.Add(Bare);
      if KnownBare.IndexOf(UpperCase(Item.MetricKey)) < 0 then
        KnownBare.Add(UpperCase(Item.MetricKey));
      // Avoid duplicate anchors (same bare+section).
      FoundExisting := False;
      for j := 0 to High(Anchors) do
        if (Anchors[j].Bare = Bare) and (Anchors[j].SectionName = SecName) then
        begin
          FoundExisting := True;
          Break;
        end;
      if not FoundExisting then
      begin
        SetLength(Anchors, Length(Anchors) + 1);
        Anchors[High(Anchors)].Bare := Bare;
        Anchors[High(Anchors)].SectionName := SecName;
        Anchors[High(Anchors)].Section := Sec;
        Anchors[High(Anchors)].Category := Item.Category;
        Anchors[High(Anchors)].Color := Item.DefaultColor;
        Anchors[High(Anchors)].Role := Item.DefaultRole;
      end;
    end;
    if Length(Anchors) = 0 then Exit;

    // Anchor occurrences in token order.
    OccAnchorIdx := nil;
    OccTokenIdx := nil;
    for i := 0 to ATokens.Count - 1 do
    begin
      UTok := UpperCase(ATokens[i]);
      for j := 0 to High(Anchors) do
        if Anchors[j].Bare = UTok then
        begin
          SetLength(OccAnchorIdx, Length(OccAnchorIdx) + 1);
          SetLength(OccTokenIdx, Length(OccTokenIdx) + 1);
          OccAnchorIdx[High(OccAnchorIdx)] := j;
          OccTokenIdx[High(OccTokenIdx)] := i;
        end;
    end;
    OccCount := Length(OccAnchorIdx);
    if OccCount = 0 then Exit;

    Results := nil;
    ResultDist := nil;
    for i := 0 to ATokens.Count - 1 do
    begin
      Tok := ATokens[i];
      if not IsAllCapsToken(Tok) then Continue;
      if KnownBare.IndexOf(Tok) >= 0 then Continue;
      if IsDeniedDiscoveryToken(Tok) then Continue;
      if (Pos('_', Tok) = 0) and (Length(Tok) < 6) then Continue;
      // Nearest anchor occurrence within window. With byte offsets the
      // window is in file bytes (the metric string table is one packed
      // block); without them it falls back to token distance.
      BestAnchor := -1;
      BestDist := High(Int64);
      for k := 0 to OccCount - 1 do
      begin
        if AUseOffsets then
        begin
          Dist := Abs(AOffsets[OccTokenIdx[k]] - AOffsets[i]);
          if Dist > DISC_BYTE_WINDOW then Continue;
        end
        else
        begin
          Dist := Abs(OccTokenIdx[k] - i);
          if Dist > DISC_TOKEN_WINDOW then Continue;
        end;
        if Dist < BestDist then
        begin
          BestDist := Dist;
          BestAnchor := OccAnchorIdx[k];
        end;
      end;
      if BestAnchor < 0 then Continue;
      // Underscore-less names are only trusted when packed right against
      // an anchor (real table neighbours); this drops code-section noise
      // that merely drifts within the wider byte window.
      if Pos('_', Tok) = 0 then
      begin
        if AUseOffsets then
        begin
          if BestDist > 96 then Continue;
        end
        else if BestDist > 2 then
          Continue;
      end;
      Anchor := Anchors[BestAnchor];
      // Dedupe by bare+section, keeping the closest-anchor entry.
      FoundExisting := False;
      for j := 0 to High(Results) do
        if (Results[j].BareKey = Tok) and (Results[j].SectionName = Anchor.SectionName) then
        begin
          FoundExisting := True;
          if BestDist < ResultDist[j] then
          begin
            ResultDist[j] := BestDist;
            Results[j].Category := Anchor.Category;
            Results[j].Color := Anchor.Color;
            Results[j].Role := Anchor.Role;
          end;
          Break;
        end;
      if FoundExisting then Continue;
      Metric.BareKey := Tok;
      Metric.Section := Anchor.Section;
      Metric.SectionName := Anchor.SectionName;
      Metric.Category := Anchor.Category;
      Metric.Color := Anchor.Color;
      Metric.Role := Anchor.Role;
      Metric.Title := HumanizeSectionMetricTitle(Anchor.SectionName, Tok);
      case Anchor.Section of
        mdsGPU: Metric.MetricKey := 'GPU.' + Tok;
        mdsCPU: Metric.MetricKey := 'CPU.' + Tok;
        mdsRAM: Metric.MetricKey := 'RAM.' + Tok;
        mdsBare: Metric.MetricKey := Tok;
      else
        Metric.MetricKey := Anchor.SectionName + '.' + Tok;
      end;
      Metric.Id := 'disc:' + LowerCase(Anchor.SectionName) + ':' + LowerCase(Tok);
      SetLength(Results, Length(Results) + 1);
      SetLength(ResultDist, Length(ResultDist) + 1);
      Results[High(Results)] := Metric;
      ResultDist[High(ResultDist)] := BestDist;
    end;
    Result := Results;
  finally
    KnownBare.Free;
  end;
end;

function ScanTokensForMetrics(const ATokens: TStringList): TMhDiscoveredMetricArray;
var
  NoOffsets: array of Int64;
begin
  Result := ScanTokensForMetricsCore(ATokens, NoOffsets, False);
end;

function ScanTokensForMetricsAtOffsets(const ATokens: TStringList;
  const AOffsets: array of Int64): TMhDiscoveredMetricArray;
begin
  Result := ScanTokensForMetricsCore(ATokens, AOffsets, Length(AOffsets) = ATokens.Count);
end;

function ScanBinaryFileForMetrics(const APath: string): TMhDiscoveredMetricArray;
var
  Toks: TStringList;
  Offsets: array of Int64;
begin
  SetLength(Result, 0);
  Toks := TStringList.Create;
  try
    if ExtractPrintableTokensAtOffsets(APath, Toks, Offsets) then
      Result := ScanTokensForMetricsAtOffsets(Toks, Offsets);
  finally
    Toks.Free;
  end;
end;

function ScanBinaryFileForMetricsCountAnchors(const APath: string;
  out AAnchorsFound: Integer): TMhDiscoveredMetricArray;
var
  Toks, UpperSet: TStringList;
  OffsetsArr: array of Int64;
  i: Integer;
  Item: TMhChipCatalogItem;
  SecName, Bare: string;
  Sec: TMhDiscSection;
begin
  // Helper used by RunDiscoveryScan: same scan plus anchor-presence report.
  SetLength(Result, 0);
  AAnchorsFound := 0;
  Toks := TStringList.Create;
  UpperSet := TStringList.Create;
  try
    if not ExtractPrintableTokensAtOffsets(APath, Toks, OffsetsArr) then Exit;
    Result := ScanTokensForMetricsAtOffsets(Toks, OffsetsArr);
    UpperSet.Sorted := True;
    UpperSet.Duplicates := dupIgnore;
    for i := 0 to Toks.Count - 1 do
      UpperSet.Add(UpperCase(Toks[i]));
    for i := 0 to GetBuiltInChipCatalogCount - 1 do
    begin
      Item := GetBuiltInChipCatalogItem(i);
      if Item.MetricKey = '' then Continue;
      SplitMetricKey(Item.MetricKey, SecName, Sec, Bare, Item.Category);
      if UpperSet.IndexOf(Bare) >= 0 then Inc(AAnchorsFound);
    end;
  finally
    UpperSet.Free;
    Toks.Free;
  end;
end;

function DiscoveredMetricToCatalogItem(const AMetric: TMhDiscoveredMetric): TMhChipCatalogItem;
var
  DescCat, DescKey, DescType, DescUnit, Meta: string;
begin
  FillChar(Result, SizeOf(Result), 0);
  Result.Id := AMetric.Id;
  Result.Title := AMetric.Title;
  Result.Category := AMetric.Category;
  DescCat := Trim(AMetric.Category);
  if DescCat = '' then DescCat := Trim(AMetric.SectionName);
  if DescCat = '' then DescCat := 'Discovered';
  DescKey := Trim(AMetric.MetricKey);
  if DescKey = '' then DescKey := Trim(AMetric.BareKey);
  DescType := Trim(AMetric.MetricType);
  DescUnit := Trim(AMetric.MetricUnit);
  Meta := DescKey;
  if DescType <> '' then
  begin
    Meta := Meta + ', ' + DescType;
    if DescUnit <> '' then
      Meta := Meta + ' in ' + DescUnit;
  end
  else if DescUnit <> '' then
    Meta := Meta + ', ' + DescUnit;
  Result.Description := DescCat + ' metric (' + Meta + ')';
  if SameText(Trim(AMetric.MetricType), 'float[]') then
    Result.Kind := mckGraph
  else
    Result.Kind := mckMetric;
  Result.MetricKey := AMetric.MetricKey;
  Result.DefaultText := '';
  Result.DefaultFormat := '';
  Result.DefaultColor := AMetric.Color;
  if Result.DefaultColor = '' then Result.DefaultColor := 'ffffff';
  Result.DefaultRole := AMetric.Role;
  if Result.DefaultRole = '' then Result.DefaultRole := 'text';
  if SameText(AMetric.MetricType, 'int') or SameText(AMetric.MetricType, 'uint64') then
    Result.DefaultPrecision := 0
  else if SameText(AMetric.MetricType, 'float') then
    Result.DefaultPrecision := 1
  else
    Result.DefaultPrecision := -1;
  if Trim(AMetric.MetricUnit) <> '' then
  begin
    Result.DefaultUnitMode := mumCustom;
    Result.DefaultCustomUnit := Trim(AMetric.MetricUnit);
  end
  else
  begin
    Result.DefaultUnitMode := mumAuto;
    Result.DefaultCustomUnit := '';
  end;
  Result.ProgressMaxKey := '';
end;

procedure ApplyDiscoveredItemsToCatalog(const AItems: array of TMhDiscoveredMetric;
  const APendingIds: TStringList = nil);
var
  CatItems: array of TMhChipCatalogItem;
  i: Integer;
begin
  SetLength(CatItems, Length(AItems));
  for i := 0 to High(AItems) do
  begin
    CatItems[i] := DiscoveredMetricToCatalogItem(AItems[i]);
    // Discovered items are born in their inferred category (flagged
    // while pending-new); only an item whose inference yielded no
    // category lands in the trailing Uncategorized group. APendingIds
    // is kept for signature compatibility and no longer re-groups.
    if CatItems[i].Category = '' then
      CatItems[i].Category := 'Uncategorized';
  end;
  SetDiscoveredChipCatalogItems(CatItems);
end;

{ State persistence }

function GetDiscoveryStatePath: string;
var
  CfgBase: string;
begin
  if DiscoveryStatePathOverride <> '' then
    Exit(DiscoveryStatePathOverride);
  // Same directory as TConfigManager.GetMangoHudNextStatePath
  // (user config dir + 'goverlay'), resolved without importing
  // configmanager to keep this unit dependency-light.
  CfgBase := Trim(GetEnvironmentVariable('XDG_CONFIG_HOME'));
  if CfgBase = '' then
    CfgBase := IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME')) + '.config';
  Result := IncludeTrailingPathDelimiter(IncludeTrailingPathDelimiter(CfgBase) + 'goverlay') +
    'mangohud-next-discovery.json';
end;

function SectionFromName(const AName: string): TMhDiscSection;
begin
  if AName = 'GPU' then Result := mdsGPU
  else if AName = 'CPU' then Result := mdsCPU
  else if AName = 'RAM' then Result := mdsRAM
  else if AName = 'BARE' then Result := mdsBare
  else Result := mdsOther;
end;

procedure LoadDiscoveryStateFromFile(AState: TMhDiscoveryState; const APath: string);
var
  SL: TStringList;
  Data: TJSONData;
  Obj, ItemObj: TJSONObject;
  Arr: TJSONArray;
  i: Integer;
  M: TMhDiscoveredMetric;
begin
  AState.Clear;
  if (APath = '') or (not FileExists(APath)) then Exit;
  SL := TStringList.Create;
  Data := nil;
  try
    try
      SL.LoadFromFile(APath);
      Data := GetJSON(SL.Text);
    except
      Exit;
    end;
    if (Data = nil) or (Data.JSONType <> jtObject) then Exit;
    Obj := TJSONObject(Data);
    AState.Fingerprint := Obj.Get('fingerprint', '');
    AState.PendingGen := Obj.Get('pendingGen', 0);
    AState.BannerDismissedGen := Obj.Get('bannerDismissedGen', 0);
    Arr := Obj.Get('seen', TJSONArray(nil));
    if Arr <> nil then
      for i := 0 to Arr.Count - 1 do
        AState.SeenIds.Add(Arr.Items[i].AsString);
    Arr := Obj.Get('pending', TJSONArray(nil));
    if Arr <> nil then
      for i := 0 to Arr.Count - 1 do
        AState.PendingIds.Add(Arr.Items[i].AsString);
    Arr := Obj.Get('announced', TJSONArray(nil));
    if Arr <> nil then
      for i := 0 to Arr.Count - 1 do
        AState.AnnouncedIds.Add(Arr.Items[i].AsString)
    else
      // Legacy state (written before the announced set existed): pending
      // items were already announced -- repeatedly -- by the popup, so
      // seed them as announced instead of announcing them once more.
      for i := 0 to AState.PendingIds.Count - 1 do
        AState.AnnouncedIds.Add(AState.PendingIds[i]);
    Arr := Obj.Get('items', TJSONArray(nil));
    if Arr <> nil then
    begin
      SetLength(AState.Items, Arr.Count);
      for i := 0 to Arr.Count - 1 do
      begin
        if Arr.Items[i].JSONType <> jtObject then Continue;
        ItemObj := TJSONObject(Arr.Items[i]);
        M.Id := ItemObj.Get('id', '');
        M.BareKey := ItemObj.Get('bare', '');
        M.SectionName := ItemObj.Get('section', 'BARE');
        M.Section := SectionFromName(M.SectionName);
        M.Category := ItemObj.Get('category', '');
        M.Title := ItemObj.Get('title', '');
        M.MetricKey := ItemObj.Get('metricKey', '');
        M.Color := ItemObj.Get('color', '');
        M.Role := ItemObj.Get('role', '');
        M.MetricType := ItemObj.Get('type', '');
        M.MetricUnit := ItemObj.Get('unit', '');
        AState.Items[i] := M;
      end;
    end;
    AState.Loaded := True;
  finally
    Data.Free;
    SL.Free;
  end;
end;

function SaveDiscoveryStateToFile(AState: TMhDiscoveryState; const APath: string): Boolean;
var
  Obj, ItemObj: TJSONObject;
  SeenArr, PendingArr, AnnouncedArr, ItemsArr: TJSONArray;
  SL: TStringList;
  Dir: string;
  i: Integer;
begin
  Result := False;
  if APath = '' then Exit;
  Obj := TJSONObject.Create;
  SL := TStringList.Create;
  try
   try
    Obj.Add('fingerprint', AState.Fingerprint);
    Obj.Add('pendingGen', AState.PendingGen);
    Obj.Add('bannerDismissedGen', AState.BannerDismissedGen);
    SeenArr := TJSONArray.Create;
    for i := 0 to AState.SeenIds.Count - 1 do SeenArr.Add(AState.SeenIds[i]);
    Obj.Add('seen', SeenArr);
    PendingArr := TJSONArray.Create;
    for i := 0 to AState.PendingIds.Count - 1 do PendingArr.Add(AState.PendingIds[i]);
    Obj.Add('pending', PendingArr);
    AnnouncedArr := TJSONArray.Create;
    for i := 0 to AState.AnnouncedIds.Count - 1 do AnnouncedArr.Add(AState.AnnouncedIds[i]);
    Obj.Add('announced', AnnouncedArr);
    ItemsArr := TJSONArray.Create;
    for i := 0 to High(AState.Items) do
    begin
      ItemObj := TJSONObject.Create;
      ItemObj.Add('id', AState.Items[i].Id);
      ItemObj.Add('bare', AState.Items[i].BareKey);
      ItemObj.Add('section', AState.Items[i].SectionName);
      ItemObj.Add('category', AState.Items[i].Category);
      ItemObj.Add('title', AState.Items[i].Title);
      ItemObj.Add('metricKey', AState.Items[i].MetricKey);
      ItemObj.Add('color', AState.Items[i].Color);
      ItemObj.Add('role', AState.Items[i].Role);
      ItemObj.Add('type', AState.Items[i].MetricType);
      ItemObj.Add('unit', AState.Items[i].MetricUnit);
      ItemsArr.Add(ItemObj);
    end;
    Obj.Add('items', ItemsArr);
    SL.Text := Obj.AsJSON;
    Dir := ExtractFileDir(APath);
    if (Dir <> '') and (not DirectoryExists(Dir)) then ForceDirectories(Dir);
    SL.SaveToFile(APath);
    Result := True;
   except
    Result := False;
   end;
  finally
    Obj.Free;
    SL.Free;
  end;
end;

procedure LoadDiscoveryState(AState: TMhDiscoveryState);
begin
  LoadDiscoveryStateFromFile(AState, GetDiscoveryStatePath);
end;

procedure SaveDiscoveryState(AState: TMhDiscoveryState);
begin
  SaveDiscoveryStateToFile(AState, GetDiscoveryStatePath);
end;

procedure SeedDiscoveryState(AState: TMhDiscoveryState);
var
  i: Integer;
  Item: TMhChipCatalogItem;
begin
  if AState.SeenIds.Count > 0 then Exit;
  for i := 0 to GetBuiltInChipCatalogCount - 1 do
  begin
    Item := GetBuiltInChipCatalogItem(i);
    if (Item.Id <> '') and (AState.SeenIds.IndexOf(Item.Id) < 0) then
      AState.SeenIds.Add(Item.Id);
  end;
end;

procedure ReconcileDiscovered(AState: TMhDiscoveryState;
  const AFound: TMhDiscoveredMetricArray; const ANewFingerprint: string;
  out AAddedPending: Boolean);
var
  i, j: Integer;
  StillThere: Boolean;
begin
  AAddedPending := False;
  // Reconcile: current items are exactly what this build contains.
  AState.Items := AFound;
  // Prune pending ids that are no longer offered.
  for i := AState.PendingIds.Count - 1 downto 0 do
  begin
    StillThere := False;
    for j := 0 to High(AFound) do
      if AFound[j].Id = AState.PendingIds[i] then
      begin
        StillThere := True;
        Break;
      end;
    if not StillThere then
    begin
      j := AState.AnnouncedIds.IndexOf(AState.PendingIds[i]);
      if j >= 0 then AState.AnnouncedIds.Delete(j);
      AState.PendingIds.Delete(i);
    end;
  end;
  // New candidates become pending.
  for i := 0 to High(AFound) do
  begin
    if AState.IsSeen(AFound[i].Id) then Continue;
    if AState.PendingIds.IndexOf(AFound[i].Id) < 0 then
    begin
      AState.PendingIds.Add(AFound[i].Id);
      Inc(AState.PendingGen);
      AAddedPending := True;
    end;
  end;
  AState.Fingerprint := ANewFingerprint;
  AState.Loaded := True;
  SaveDiscoveryState(AState);
end;

function RunDiscoveryScan(AState: TMhDiscoveryState; const ABinaryPath: string): Boolean;
var
  FP: string;
  Found: array of TMhDiscoveredMetric;
  AnchorsFound: Integer;
  Added: Boolean;
begin
  Result := False;
  if (AState = nil) or (ABinaryPath = '') or (not FileExists(ABinaryPath)) then Exit;
  FP := FingerprintFile(ABinaryPath);
  if FP = '' then Exit;
  // Legacy state stored the raw hash without the 'bin:' source prefix.
  if AState.Loaded and (SameText(AState.Fingerprint, 'bin:' + FP) or
     SameText(AState.Fingerprint, FP)) then Exit(False);
  if not AState.Loaded then SeedDiscoveryState(AState);
  Found := ScanBinaryFileForMetricsCountAnchors(ABinaryPath, AnchorsFound);
  if AnchorsFound = 0 then Exit(False); // unscannable: silent, no state advance
  ReconcileDiscovered(AState, Found, 'bin:' + FP, Added);
  Result := Added;
end;

function ParseGetMetricsJson(const AJson: string;
  out AMetrics: TMhDiscoveredMetricArray): Boolean;
var
  Data: TJSONData;
  Root, TopObj, SecObj, LeafObj: TJSONObject;
  BuiltinKeys: TStringList;
  M: TMhDiscoveredMetric;
  TopName, SecName, Key, TypeStr, UnitStr, UKey: string;
  ti, ti2, si, li, i, TotalLeaves: Integer;
  Item: TMhChipCatalogItem;
  Dup: Boolean;
const
  TOP_NAMES: array[0..1] of string = ('system', 'client');
begin
  Result := False;
  SetLength(AMetrics, 0);
  if Trim(AJson) = '' then Exit;
  Data := nil;
  BuiltinKeys := TStringList.Create;
  try
    BuiltinKeys.Sorted := True;
    BuiltinKeys.Duplicates := dupIgnore;
    for i := 0 to GetBuiltInChipCatalogCount - 1 do
    begin
      Item := GetBuiltInChipCatalogItem(i);
      if Trim(Item.MetricKey) <> '' then
        BuiltinKeys.Add(UpperCase(Trim(Item.MetricKey)));
    end;
    try
      Data := GetJSON(AJson);
    except
      Exit;
    end;
    if (Data = nil) or (Data.JSONType <> jtObject) then Exit;
    Root := TJSONObject(Data);
    TotalLeaves := 0;
    for ti := 0 to 1 do
    begin
      TopName := TOP_NAMES[ti];
      if Root.Get(TopName, TJSONObject(nil)) = nil then Continue;
      TopObj := nil;
      for ti2 := 0 to Root.Count - 1 do
        if SameText(Root.Names[ti2], TopName) then
        begin
          TopObj := TJSONObject(Root.Items[ti2]);
          Break;
        end;
      if TopObj = nil then Continue;
      if TopObj.JSONType <> jtObject then Continue;
      for si := 0 to TopObj.Count - 1 do
      begin
        SecName := TopObj.Names[si];
        if TopObj.Items[si].JSONType <> jtObject then Continue;
        SecObj := TJSONObject(TopObj.Items[si]);
        for li := 0 to SecObj.Count - 1 do
        begin
          Key := SecObj.Names[li];
          if SecObj.Items[li].JSONType <> jtObject then Continue;
          LeafObj := TJSONObject(SecObj.Items[li]);
          TypeStr := LeafObj.Get('type', '');
          UnitStr := LeafObj.Get('unit', '');
          Inc(TotalLeaves);

          FillChar(M, SizeOf(M), 0);
          M.BareKey := Key;
          M.MetricType := TypeStr;
          M.MetricUnit := UnitStr;
          M.Title := HumanizeMetricToken(Key);
          M.Color := '';
          M.Role := 'text';
          UKey := UpperCase(Key);
          if SecName = 'GPU' then
          begin
            M.Section := mdsGPU;
            M.SectionName := 'GPU';
            M.MetricKey := 'GPU.' + Key;
            M.Category := 'GPU';
            if (Pos('VRAM', UKey) > 0) or (Pos('GTT', UKey) > 0) then
              M.Role := 'vram'
            else
              M.Role := 'gpu';
          end
          else if SecName = 'CPU' then
          begin
            M.Section := mdsCPU;
            M.SectionName := 'CPU';
            M.MetricKey := 'CPU.' + Key;
            M.Category := 'CPU & RAM';
            M.Role := 'cpu';
          end
          else if SecName = 'CPU_CORE' then
          begin
            M.Section := mdsOther;
            M.SectionName := 'CPU_CORE';
            M.MetricKey := 'CPU.CORE_' + Key;
            M.Category := 'CPU & RAM';
            M.Role := 'cpu';
          end
          else if SecName = 'RAM' then
          begin
            M.Section := mdsRAM;
            M.SectionName := 'RAM';
            M.MetricKey := 'RAM.' + Key;
            M.Category := 'CPU & RAM';
            M.Role := 'ram';
          end
          else if SecName = 'GLOBAL' then
          begin
            M.Section := mdsBare;
            M.SectionName := 'BARE';
            M.MetricKey := Key;
            if TopName = 'system' then
              M.Category := 'System & Extras'
            else if SameText(TypeStr, 'string') then
              M.Category := 'Engine & Display'
            else
              M.Category := 'Performance';
          end
          else
          begin
            M.Section := mdsOther;
            M.SectionName := UpperCase(SecName);
            M.MetricKey := UpperCase(SecName) + '.' + Key;
            M.Category := 'Uncategorized';
          end;
          M.Id := 'disc:' + LowerCase(M.SectionName) + ':' + LowerCase(Key);
          M.Title := HumanizeSectionMetricTitle(M.SectionName, Key);

          // Built-in catalog wins; never re-offer its metrics as discovered.
          if BuiltinKeys.IndexOf(UpperCase(M.MetricKey)) >= 0 then Continue;
          Dup := False;
          for i := 0 to High(AMetrics) do
            if AMetrics[i].Id = M.Id then
            begin
              Dup := True;
              Break;
            end;
          if Dup then Continue;
          SetLength(AMetrics, Length(AMetrics) + 1);
          AMetrics[High(AMetrics)] := M;
        end;
      end;
    end;
    Result := TotalLeaves > 0;
    if not Result then SetLength(AMetrics, 0);
  finally
    Data.Free;
    BuiltinKeys.Free;
  end;
end;

function RunGetMetricsText(const AExe: string; out AText: string): Boolean;
var
  P: TProcess;
  SL: TStringList;
  Waited: Integer;
begin
  Result := False;
  AText := '';
  if AExe = '' then Exit;
  P := TProcess.Create(nil);
  SL := TStringList.Create;
  try
    try
      P.Executable := AExe;
      P.Parameters.Add('get_metrics');
      P.Options := [poUsePipes, poNoConsole];
      P.Execute;
      Waited := 0;
      while P.Running and (Waited < 15000) do
      begin
        Sleep(50);
        Inc(Waited, 50);
      end;
      if P.Running then
      begin
        P.Terminate(0);
        Exit;
      end;
      if P.ExitCode <> 0 then Exit;
      SL.LoadFromStream(P.Output);
      AText := SL.Text;
      Result := Trim(AText) <> '';
    except
      Result := False;
      AText := '';
    end;
  finally
    SL.Free;
    P.Free;
  end;
end;

function GetMetricsFingerprint(const AMetrics: TMhDiscoveredMetricArray): string;
var
  Lines: TStringList;
  i, j: Integer;
  H: UInt64;
  S: string;
begin
  Lines := TStringList.Create;
  try
    for i := 0 to High(AMetrics) do
      Lines.Add(AMetrics[i].SectionName + '.' + AMetrics[i].BareKey + '|' +
        AMetrics[i].MetricType + '|' + AMetrics[i].MetricUnit);
    Lines.Sort;
    H := UInt64($CBF29CE484222325);
    {$PUSH}
    {$Q-}
    for i := 0 to Lines.Count - 1 do
    begin
      S := Lines[i];
      for j := 1 to Length(S) do
      begin
        H := H xor UInt64(Byte(S[j]));
        H := H * UInt64($100000001B3);
      end;
      H := H xor UInt64(10);
      H := H * UInt64($100000001B3);
    end;
    {$POP}
    Result := 'gm:' + LowerCase(IntToHex(Int64(H), 16));
  finally
    Lines.Free;
  end;
end;

function RunGetMetricsDiscovery(AState: TMhDiscoveryState;
  const AExe: string = 'mangohud-next'): Boolean;
var
  Text: string;
  Found: TMhDiscoveredMetricArray;
  FP: string;
  Added: Boolean;
begin
  Result := False;
  if AState = nil then Exit;
  if not RunGetMetricsText(AExe, Text) then Exit;
  if not ParseGetMetricsJson(Text, Found) then Exit;
  FP := GetMetricsFingerprint(Found);
  if AState.Loaded and SameText(AState.Fingerprint, FP) then
  begin
    Result := True; // source answered and nothing changed: handled, no fallback
    Exit;
  end;
  if not AState.Loaded then SeedDiscoveryState(AState);
  ReconcileDiscovered(AState, Found, FP, Added);
  Result := True;
end;

{ Background thread }

constructor TMhDiscoveryThread.Create(ABinaryPath: string; AOnDone: TNotifyEvent);
begin
  inherited Create(False);
  FBinaryPath := ABinaryPath;
  FOnDone := AOnDone;
  FreeOnTerminate := True;
end;

procedure TMhDiscoveryThread.NotifyDone;
begin
  if Assigned(FOnDone) then FOnDone(Self);
end;

procedure TMhDiscoveryThread.CancelCallback;
begin
  FOnDone := nil;
end;

procedure TMhDiscoveryThread.Execute;
var
  St: TMhDiscoveryState;
  Bin: string;
begin
  try
    St := TMhDiscoveryState.Create;
    try
      LoadDiscoveryState(St);
      // Primary source: upstream get_metrics schema. The binary scan is
      // only the fallback for builds without the command (or when the
      // call otherwise fails); both feed the same reconcile/state machine.
      if not RunGetMetricsDiscovery(St) then
      begin
        Bin := FBinaryPath;
        if Bin = '' then Bin := ResolveMangoHudNextServerBinary;
        if Bin <> '' then RunDiscoveryScan(St, Bin);
      end;
    finally
      St.Free;
    end;
  except
    // Discovery is best-effort; never surface worker failures.
  end;
  Synchronize(@NotifyDone);
end;

end.
