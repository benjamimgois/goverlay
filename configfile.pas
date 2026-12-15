unit configfile;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils{$IFDEF UNIX}, BaseUnix{$ENDIF};

type
  /// <summary>
  /// Lightweight wrapper around a TStringList for INI/key-value config files.
  /// Provides section-aware Get/Set/Delete operations without the overhead
  /// of TIniFile (which requires a section) and works with plain key=value
  /// files like MangoHud.conf, vkBasalt.conf, OptiScaler.ini, etc.
  /// </summary>
  TConfigFile = class
  private
    FLines: TStringList;
    FFilePath: string;
    FModified: Boolean;
    function FindLineIndex(const AKeyPrefix: string; AStartIndex: Integer = 0): Integer;
    function FindLineIndexInSection(const AKeyPrefix, ASection: string): Integer;
    function FindSectionIndex(const ASection: string): Integer;
    function IsSectionHeader(const ALine: string; out ASectionName: string): Boolean;
  public
    constructor Create;
    destructor Destroy; override;

    /// <summary>Load config from disk. Returns False if file does not exist.</summary>
    function Load(const AFilePath: string): Boolean;

    /// <summary>Save config back to disk (only if modified). Creates dirs if needed.</summary>
    function Save: Boolean;

    /// <summary>Access the raw TStringList for advanced operations.</summary>
    property Lines: TStringList read FLines;

    /// <summary>Full path of the loaded file.</summary>
    property FilePath: string read FFilePath;

    /// <summary>True if any Set* or Delete* was called since last Load/Save.</summary>
    property Modified: Boolean read FModified;

    // -----------------------------------------------------------------------
    // String values (key=value)
    // -----------------------------------------------------------------------

    /// <summary>
    /// Get the value for a key. Returns Default if key not found.
    /// KeyPrefix should include the trailing '=' (e.g. 'ShortcutKey=').
    /// </summary>
    function GetValue(const AKeyPrefix, ADefault: string; const ASection: string = ''): string;

    /// <summary>
    /// Set a key=value line. Creates or updates the line.
    /// If ASection is provided, the key is searched/added within that section.
    /// </summary>
    procedure SetValue(const AKeyPrefix, AValue: string; const ASection: string = '');

    /// <summary>
    /// Delete the first line matching the key prefix. Returns True if deleted.
    /// </summary>
    function DeleteKey(const AKeyPrefix: string): Boolean;

    // -----------------------------------------------------------------------
    // Boolean values (key=true/false/1/0 or standalone flags)
    // -----------------------------------------------------------------------

    /// <summary>
    /// Check if a boolean flag is present and enabled.
    /// Supports 'true', '1', 'yes', 'on' as True; anything else or missing as False.
    /// For standalone flags (no value), use HasKey.
    /// </summary>
    function GetBool(const AKeyPrefix: string; ADefault: Boolean = False): Boolean;

    /// <summary>
    /// Set a boolean key=value. Writes 'true' or 'false'.</summary>
    procedure SetBool(const AKeyPrefix: string; AValue: Boolean; const ASection: string = '');

    // -----------------------------------------------------------------------
    // Integer values
    // -----------------------------------------------------------------------

    /// <summary>Get integer value. Returns Default if not found or not numeric.</summary>
    function GetInt(const AKeyPrefix: string; ADefault: Integer): Integer;

    /// <summary>Set integer value.</summary>
    procedure SetInt(const AKeyPrefix: string; AValue: Integer; const ASection: string = '');

    // -----------------------------------------------------------------------
    // Presence checks
    // -----------------------------------------------------------------------

    /// <summary>True if any line starts with the given prefix.</summary>
    function HasKey(const AKeyPrefix: string): Boolean;

    /// <summary>True if the given section header exists.</summary>
    function HasSection(const ASection: string): Boolean;

    // -----------------------------------------------------------------------
    // Batch / advanced
    // -----------------------------------------------------------------------

    /// <summary>Clear all lines and mark as modified.</summary>
    procedure Clear;

    /// <summary>Add a raw line at the end.</summary>
    procedure AddRaw(const ALine: string);

    /// <summary>Remove all lines whose content contains ASubstring.</summary>
    function DeleteLinesContaining(const ASubstring: string): Integer;
  end;

implementation

uses
  StrUtils;

constructor TConfigFile.Create;
begin
  inherited;
  FLines := TStringList.Create;
end;

destructor TConfigFile.Destroy;
begin
  FLines.Free;
  inherited;
end;

function TConfigFile.Load(const AFilePath: string): Boolean;
begin
  FFilePath := AFilePath;
  FModified := False;
  FLines.Clear;
  Result := FileExists(AFilePath);
  if Result then
    FLines.LoadFromFile(AFilePath);
end;

function TConfigFile.Save: Boolean;
var
  Dir, TempFile: string;
begin
  Result := False;
  if not FModified then Exit;
  if FFilePath = '' then Exit;

  Dir := ExtractFilePath(FFilePath);
  if (Dir <> '') and not DirectoryExists(Dir) then
    ForceDirectories(Dir);

  // Write to a temporary file in the same directory first, then atomically rename to destination.
  // This completely avoids file locking / flock collisions (e.g. FPC EAGAIN double-close EBADF)
  // when background threads or external processes have the target file open.
  TempFile := FFilePath + '.tmp.' + IntToStr(GetProcessID);
  try
    FLines.SaveToFile(TempFile);
    {$IFDEF UNIX}
    if fpRename(PChar(TempFile), PChar(FFilePath)) = 0 then
      Result := True
    else
    begin
      // Fallback if fpRename fails (e.g. cross-filesystem boundary)
      DeleteFile(FFilePath);
      Result := RenameFile(TempFile, FFilePath);
      if not Result then
      begin
        // Final fallback: direct write
        FLines.SaveToFile(FFilePath);
        Result := True;
      end;
    end;
    {$ELSE}
    if RenameFile(TempFile, FFilePath) then
      Result := True
    else
    begin
      DeleteFile(FFilePath);
      Result := RenameFile(TempFile, FFilePath);
      if not Result then
      begin
        FLines.SaveToFile(FFilePath);
        Result := True;
      end;
    end;
    {$ENDIF}
    if Result then
      FModified := False;
  except
    on E: Exception do
    begin
      WriteLn('[CONFIGFILE] Failed to save "', FFilePath, '": ', E.Message);
      Result := False;
    end;
  end;
  if FileExists(TempFile) then
    DeleteFile(TempFile);
end;

function TConfigFile.IsSectionHeader(const ALine: string; out ASectionName: string): Boolean;
var
  Trimmed: string;
begin
  Trimmed := Trim(ALine);
  Result := (Length(Trimmed) > 2) and (Trimmed[1] = '[') and (Trimmed[Length(Trimmed)] = ']');
  if Result then
    ASectionName := Trimmed;
end;

function IsCommentLine(const ALine: string): Boolean;
var
  Trimmed: string;
begin
  Trimmed := TrimLeft(ALine);
  Result := (Length(Trimmed) > 0) and ((Trimmed[1] = ';') or (Trimmed[1] = '#'));
end;

function CleanSectionName(const ASection: string): string;
var
  S: string;
begin
  S := Trim(ASection);
  if (Length(S) >= 2) and (S[1] = '[') and (S[Length(S)] = ']') then
    S := Copy(S, 2, Length(S) - 2);
  Result := LowerCase(Trim(S));
end;

function CleanKeyLine(const AStr: string): string;
var
  i: Integer;
begin
  Result := '';
  for i := 1 to Length(AStr) do
    if not (AStr[i] in [' ', #9]) then
      Result := Result + AStr[i];
  Result := LowerCase(Result);
end;


function TConfigFile.FindLineIndex(const AKeyPrefix: string; AStartIndex: Integer = 0): Integer;
var
  i: Integer;
  CleanPrefix: string;
  CleanLine: string;
begin
  Result := -1;
  CleanPrefix := CleanKeyLine(AKeyPrefix);
  for i := AStartIndex to FLines.Count - 1 do
    if not IsCommentLine(FLines[i]) then
    begin
      CleanLine := CleanKeyLine(FLines[i]);
      if LeftStr(CleanLine, Length(CleanPrefix)) = CleanPrefix then
      begin
        Result := i;
        Exit;
      end;
    end;
end;

function TConfigFile.FindSectionIndex(const ASection: string): Integer;
var
  i: Integer;
  SectionName: string;
  CleanTargetSec: string;
begin
  Result := -1;
  CleanTargetSec := CleanSectionName(ASection);
  if CleanTargetSec = '' then Exit;

  SectionName := '';
  for i := 0 to FLines.Count - 1 do
  begin
    if IsSectionHeader(FLines[i], SectionName) and (CleanSectionName(SectionName) = CleanTargetSec) then
    begin
      Result := i;
      Exit;
    end;
  end;
end;

function TConfigFile.FindLineIndexInSection(const AKeyPrefix, ASection: string): Integer;
var
  i: Integer;
  InSection: Boolean;
  SectionName: string;
  Trimmed: string;
  CleanPrefix: string;
  CleanLine: string;
  CleanTargetSec: string;
begin
  Result := -1;
  CleanTargetSec := CleanSectionName(ASection);
  InSection := (CleanTargetSec = '');
  CleanPrefix := CleanKeyLine(AKeyPrefix);

  for i := 0 to FLines.Count - 1 do
  begin
    Trimmed := Trim(FLines[i]);

    if IsSectionHeader(Trimmed, SectionName) then
    begin
      if InSection and (CleanSectionName(SectionName) <> CleanTargetSec) then
        Exit; // left the target section without finding the key
      InSection := (CleanSectionName(SectionName) = CleanTargetSec);
      Continue;
    end;

    if InSection and not IsCommentLine(FLines[i]) then
    begin
      CleanLine := CleanKeyLine(FLines[i]);
      if LeftStr(CleanLine, Length(CleanPrefix)) = CleanPrefix then
      begin
        Result := i;
        Exit;
      end;
    end;
  end;
end;

function TConfigFile.GetValue(const AKeyPrefix, ADefault: string; const ASection: string = ''): string;
var
  idx: Integer;
  s: string;
begin
  if ASection <> '' then
    idx := FindLineIndexInSection(AKeyPrefix, ASection)
  else
    idx := FindLineIndex(AKeyPrefix);

  if idx < 0 then
  begin
    Result := ADefault;
    Exit;
  end;

  s := FLines[idx];
  // strip everything before and including the first '=' after the key prefix
  idx := Pos('=', s);
  if idx > 0 then
    Result := Trim(Copy(s, idx + 1, MaxInt))
  else
    Result := ADefault;
end;

procedure TConfigFile.SetValue(const AKeyPrefix, AValue: string; const ASection: string = '');
var
  idx, secIdx, insertIdx, i: Integer;
  SectionName: string;
  CleanSec: string;
begin
  if ASection <> '' then
    idx := FindLineIndexInSection(AKeyPrefix, ASection)
  else
    idx := FindLineIndex(AKeyPrefix);

  if idx >= 0 then
  begin
    FLines[idx] := AKeyPrefix + AValue;
  end
  else
  begin
    // Key not found
    if ASection <> '' then
    begin
      secIdx := FindSectionIndex(ASection);
      if secIdx >= 0 then
      begin
        // Find end of section (before next section header or EOF)
        insertIdx := FLines.Count;
        for i := secIdx + 1 to FLines.Count - 1 do
        begin
          if IsSectionHeader(FLines[i], SectionName) then
          begin
            insertIdx := i;
            Break;
          end;
        end;
        FLines.Insert(insertIdx, AKeyPrefix + AValue);
        FModified := True;
        Exit;
      end;
      // Section not found — add section header with brackets + key
      CleanSec := CleanSectionName(ASection);
      FLines.Add('[' + CleanSec + ']');
      FLines.Add(AKeyPrefix + AValue);
      FModified := True;
      Exit;
    end;
    FLines.Add(AKeyPrefix + AValue);
  end;
  FModified := True;
end;

function TConfigFile.DeleteKey(const AKeyPrefix: string): Boolean;
var
  idx: Integer;
begin
  idx := FindLineIndex(AKeyPrefix);
  Result := idx >= 0;
  if Result then
  begin
    FLines.Delete(idx);
    FModified := True;
  end;
end;

function TConfigFile.GetBool(const AKeyPrefix: string; ADefault: Boolean): Boolean;
var
  v: string;
begin
  v := LowerCase(Trim(GetValue(AKeyPrefix, '')));
  if v = '' then
    Result := ADefault
  else
    Result := (v = 'true') or (v = '1') or (v = 'yes') or (v = 'on');
end;

procedure TConfigFile.SetBool(const AKeyPrefix: string; AValue: Boolean; const ASection: string = '');
begin
  if AValue then
    SetValue(AKeyPrefix, 'true', ASection)
  else
    SetValue(AKeyPrefix, 'false', ASection);
end;

function TConfigFile.GetInt(const AKeyPrefix: string; ADefault: Integer): Integer;
var
  v: string;
  i: Integer;
begin
  v := Trim(GetValue(AKeyPrefix, ''));
  if TryStrToInt(v, i) then
    Result := i
  else
    Result := ADefault;
end;

procedure TConfigFile.SetInt(const AKeyPrefix: string; AValue: Integer; const ASection: string = '');
begin
  SetValue(AKeyPrefix, IntToStr(AValue), ASection);
end;

function TConfigFile.HasKey(const AKeyPrefix: string): Boolean;
begin
  Result := FindLineIndex(AKeyPrefix) >= 0;
end;

function TConfigFile.HasSection(const ASection: string): Boolean;
begin
  Result := FindSectionIndex(ASection) >= 0;
end;

procedure TConfigFile.Clear;
begin
  FLines.Clear;
  FModified := True;
end;

procedure TConfigFile.AddRaw(const ALine: string);
begin
  FLines.Add(ALine);
  FModified := True;
end;

function TConfigFile.DeleteLinesContaining(const ASubstring: string): Integer;
var
  i: Integer;
begin
  Result := 0;
  for i := FLines.Count - 1 downto 0 do
    if Pos(ASubstring, FLines[i]) > 0 then
    begin
      FLines.Delete(i);
      Inc(Result);
      FModified := True;
    end;
end;

end.
