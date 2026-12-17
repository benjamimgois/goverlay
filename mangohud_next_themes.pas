unit mangohud_next_themes;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, StrUtils, fpjson, jsonparser;

type
  { TMangoHudNextTheme }
  TMangoHudNextTheme = class(TObject)
  public
    Id: string;
    Name: string;
    Author: string;
    Description: string;
    Category: string;
    Tags: TStringList;
    Featured: Boolean;
    IsUserTheme: Boolean;
    FolderPath: string;
    YamlPath: string;
    PreviewPath: string;

    constructor Create;
    destructor Destroy; override;
    function MatchesQuery(const AQuery, ACategoryFilter: string): Boolean;
  end;

  { TMangoHudNextThemeRegistry }
  TMangoHudNextThemeRegistry = class(TObject)
  private
    FThemes: TFPList;
    procedure ScanRoot(const ARootDir: string; AIsUser: Boolean);
    procedure SortThemes;
    function IndexOfId(const AId: string): Integer;
  public
    constructor Create;
    destructor Destroy; override;

    procedure Clear;
    procedure ScanDirectories(const ABuiltInDir, AUserDir: string);
    function Count: Integer;
    function GetTheme(AIndex: Integer): TMangoHudNextTheme;
    function FindById(const AId: string): TMangoHudNextTheme;
    function GetFeaturedForStrip(const AActiveThemeId: string; AMaxCount: Integer = 3): TFPList;
  end;

function ExtractMangoHudNextHudSection(const ARawYaml: string): string;
function LoadThemeHudYaml(const AYamlPath: string): string;

implementation

function IsSafeThemeRelPath(const ARelPath: string): Boolean;
begin
  Result := (ARelPath <> '') and
            (Pos('..', ARelPath) = 0) and
            (ARelPath[1] <> '/') and
            (ARelPath[1] <> '\');
end;

function ExtractMangoHudNextHudSection(const ARawYaml: string): string;
var
  SL, OutSL: TStringList;
  i, ColonPos: Integer;
  Line, KeyPart: string;
  InHud: Boolean;
begin
  Result := '';
  if Trim(ARawYaml) = '' then Exit;

  SL := TStringList.Create;
  OutSL := TStringList.Create;
  try
    SL.Text := ARawYaml;
    InHud := False;
    for i := 0 to SL.Count - 1 do
    begin
      Line := SL[i];
      if (Length(Line) > 0) and (not (Line[1] in [' ', #9, '#'])) then
      begin
        ColonPos := Pos(':', Line);
        if ColonPos > 0 then
        begin
          KeyPart := LowerCase(Trim(Copy(Line, 1, ColonPos - 1)));
          if not InHud then
          begin
            if (KeyPart = 'hud') or (KeyPart = 'hud_table') then
            begin
              InHud := True;
              OutSL.Add(Line);
            end;
            Continue;
          end
          else
          begin
            if (KeyPart <> 'hud') and (KeyPart <> 'hud_table') then
              Break;
          end;
        end;
      end;

      if InHud then
        OutSL.Add(Line);
    end;

    while (OutSL.Count > 0) and (Trim(OutSL[OutSL.Count - 1]) = '') do
      OutSL.Delete(OutSL.Count - 1);

    Result := TrimRight(OutSL.Text);
  finally
    OutSL.Free;
    SL.Free;
  end;
end;

function LoadThemeHudYaml(const AYamlPath: string): string;
var
  SL: TStringList;
begin
  Result := '';
  if (AYamlPath = '') or (not FileExists(AYamlPath)) then Exit;
  SL := TStringList.Create;
  try
    try
      SL.LoadFromFile(AYamlPath);
      Result := ExtractMangoHudNextHudSection(SL.Text);
    except
      Result := '';
    end;
  finally
    SL.Free;
  end;
end;

{ TMangoHudNextTheme }

constructor TMangoHudNextTheme.Create;
begin
  inherited Create;
  Tags := TStringList.Create;
  Tags.Duplicates := dupIgnore;
  Category := 'other';
  Featured := False;
  IsUserTheme := False;
end;

destructor TMangoHudNextTheme.Destroy;
begin
  Tags.Free;
  inherited Destroy;
end;

function TMangoHudNextTheme.MatchesQuery(const AQuery, ACategoryFilter: string): Boolean;
var
  Q, Cat, Haystack: string;
  i: Integer;
  CatOk: Boolean;
begin
  Cat := LowerCase(Trim(ACategoryFilter));
  if (Cat = '') or (Cat = 'all') then
    CatOk := True
  else if Cat = 'user' then
    CatOk := IsUserTheme
  else
  begin
    CatOk := (LowerCase(Category) = Cat);
    if not CatOk then
      for i := 0 to Tags.Count - 1 do
        if LowerCase(Tags[i]) = Cat then
        begin
          CatOk := True;
          Break;
        end;
  end;

  if not CatOk then Exit(False);

  Q := LowerCase(Trim(AQuery));
  if Q = '' then Exit(True);

  Haystack := LowerCase(Id + ' ' + Name + ' ' + Author + ' ' + Description + ' ' + Category);
  for i := 0 to Tags.Count - 1 do
    Haystack := Haystack + ' ' + LowerCase(Tags[i]);

  Result := Pos(Q, Haystack) > 0;
end;

{ TMangoHudNextThemeRegistry }

constructor TMangoHudNextThemeRegistry.Create;
begin
  inherited Create;
  FThemes := TFPList.Create;
end;

destructor TMangoHudNextThemeRegistry.Destroy;
begin
  Clear;
  FThemes.Free;
  inherited Destroy;
end;

procedure TMangoHudNextThemeRegistry.Clear;
var
  i: Integer;
begin
  for i := 0 to FThemes.Count - 1 do
    TMangoHudNextTheme(FThemes[i]).Free;
  FThemes.Clear;
end;

function TMangoHudNextThemeRegistry.IndexOfId(const AId: string): Integer;
var
  i: Integer;
begin
  Result := -1;
  for i := 0 to FThemes.Count - 1 do
    if SameText(TMangoHudNextTheme(FThemes[i]).Id, AId) then
      Exit(i);
end;

procedure TMangoHudNextThemeRegistry.ScanRoot(const ARootDir: string; AIsUser: Boolean);
var
  SR: TSearchRec;
  BaseDir, ThemeDir, JsonPath, YamlRel, PrevRel, JsonStr: string;
  Theme: TMangoHudNextTheme;
  SL: TStringList;
  JData: TJSONData;
  JObj: TJSONObject;
  JArr: TJSONArray;
  i, ExistingIdx: Integer;
begin
  if (Trim(ARootDir) = '') or (not DirectoryExists(ARootDir)) then Exit;
  BaseDir := IncludeTrailingPathDelimiter(ARootDir);

  if FindFirst(BaseDir + '*', faDirectory, SR) = 0 then
  begin
    try
      repeat
        if ((SR.Attr and faDirectory) <> 0) and (SR.Name <> '.') and (SR.Name <> '..') then
        begin
          ThemeDir := BaseDir + SR.Name + DirectorySeparator;
          YamlRel := 'theme.yml';
          PrevRel := 'preview.png';

          Theme := TMangoHudNextTheme.Create;
          Theme.Id := SR.Name;
          Theme.Name := SR.Name;
          Theme.Author := '';
          Theme.Description := '';
          Theme.Category := 'other';
          Theme.Featured := False;
          Theme.IsUserTheme := AIsUser;
          Theme.FolderPath := ExcludeTrailingPathDelimiter(ThemeDir);

          JsonPath := ThemeDir + 'theme.json';
          if FileExists(JsonPath) then
          begin
            SL := TStringList.Create;
            JData := nil;
            try
              try
                SL.LoadFromFile(JsonPath);
                JsonStr := SL.Text;
                JData := GetJSON(JsonStr);
                if (JData <> nil) and (JData.JSONType = jtObject) then
                begin
                  JObj := TJSONObject(JData);
                  if Trim(JObj.Get('name', '')) <> '' then
                    Theme.Name := Trim(JObj.Get('name', ''));
                  Theme.Author := Trim(JObj.Get('author', ''));
                  Theme.Description := Trim(JObj.Get('description', ''));
                  if Trim(JObj.Get('category', '')) <> '' then
                    Theme.Category := LowerCase(Trim(JObj.Get('category', '')));
                  Theme.Featured := JObj.Get('featured', False);

                  if IsSafeThemeRelPath(Trim(JObj.Get('yaml', ''))) then
                    YamlRel := Trim(JObj.Get('yaml', ''));
                  if IsSafeThemeRelPath(Trim(JObj.Get('preview', ''))) then
                    PrevRel := Trim(JObj.Get('preview', ''));

                  JArr := JObj.Get('tags', TJSONArray(nil));
                  if Assigned(JArr) then
                    for i := 0 to JArr.Count - 1 do
                      if Trim(JArr.Strings[i]) <> '' then
                        Theme.Tags.Add(Trim(JArr.Strings[i]));
                end;
              except
                // Ignore malformed theme.json; keep folder-name fallback
              end;
            finally
              if JData <> nil then JData.Free;
              SL.Free;
            end;
          end;

          Theme.YamlPath := ThemeDir + YamlRel;
          if FileExists(ThemeDir + PrevRel) then
            Theme.PreviewPath := ThemeDir + PrevRel
          else
            Theme.PreviewPath := '';

          if FileExists(Theme.YamlPath) then
          begin
            ExistingIdx := IndexOfId(Theme.Id);
            if ExistingIdx >= 0 then
            begin
              TMangoHudNextTheme(FThemes[ExistingIdx]).Free;
              FThemes[ExistingIdx] := Theme;
            end
            else
              FThemes.Add(Theme);
          end
          else
            Theme.Free;
        end;
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;
end;

procedure TMangoHudNextThemeRegistry.SortThemes;
var
  i, j: Integer;
  A, B: TMangoHudNextTheme;
  SwapNeeded: Boolean;
begin
  for i := 0 to FThemes.Count - 2 do
    for j := i + 1 to FThemes.Count - 1 do
    begin
      A := TMangoHudNextTheme(FThemes[i]);
      B := TMangoHudNextTheme(FThemes[j]);
      SwapNeeded := False;
      if (not A.Featured) and B.Featured then
        SwapNeeded := True
      else if (A.Featured = B.Featured) and (CompareText(A.Name, B.Name) > 0) then
        SwapNeeded := True;
      if SwapNeeded then
      begin
        FThemes[i] := B;
        FThemes[j] := A;
      end;
    end;
end;

procedure TMangoHudNextThemeRegistry.ScanDirectories(const ABuiltInDir, AUserDir: string);
begin
  Clear;
  ScanRoot(ABuiltInDir, False);
  ScanRoot(AUserDir, True);
  SortThemes;
end;

function TMangoHudNextThemeRegistry.Count: Integer;
begin
  Result := FThemes.Count;
end;

function TMangoHudNextThemeRegistry.GetTheme(AIndex: Integer): TMangoHudNextTheme;
begin
  if (AIndex >= 0) and (AIndex < FThemes.Count) then
    Result := TMangoHudNextTheme(FThemes[AIndex])
  else
    Result := nil;
end;

function TMangoHudNextThemeRegistry.FindById(const AId: string): TMangoHudNextTheme;
var
  Idx: Integer;
begin
  Idx := IndexOfId(AId);
  if Idx >= 0 then
    Result := TMangoHudNextTheme(FThemes[Idx])
  else
    Result := nil;
end;

function TMangoHudNextThemeRegistry.GetFeaturedForStrip(const AActiveThemeId: string; AMaxCount: Integer): TFPList;
var
  ActiveTheme, Candidate: TMangoHudNextTheme;
  i: Integer;
  AlreadyIncluded: Boolean;
begin
  Result := TFPList.Create;
  if AMaxCount <= 0 then Exit;

  ActiveTheme := nil;
  if Trim(AActiveThemeId) <> '' then
    ActiveTheme := FindById(AActiveThemeId);

  AlreadyIncluded := False;
  if Assigned(ActiveTheme) then
  begin
    for i := 0 to FThemes.Count - 1 do
    begin
      if i >= AMaxCount then Break;
      if TMangoHudNextTheme(FThemes[i]) = ActiveTheme then
      begin
        AlreadyIncluded := True;
        Break;
      end;
    end;
    if not AlreadyIncluded then
      Result.Add(ActiveTheme);
  end;

  for i := 0 to FThemes.Count - 1 do
  begin
    if Result.Count >= AMaxCount then Break;
    Candidate := TMangoHudNextTheme(FThemes[i]);
    if Result.IndexOf(Candidate) < 0 then
      Result.Add(Candidate);
  end;
end;

end.
