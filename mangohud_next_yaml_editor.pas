unit mangohud_next_yaml_editor;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, StdCtrls, ExtCtrls, Buttons, Forms, Graphics,
  Dialogs, Math, SynEdit, SynEditHighlighter, SynEditTypes,
  toggle_switch, themeunit;

type
  TYamlTokenKind = (
    ytkSpace,
    ytkComment,
    ytkKey,
    ytkString,
    ytkNumber,
    ytkBoolean,
    ytkMetric,
    ytkSymbol,
    ytkIdentifier
  );

  { TSynYamlHighlighter }
  TSynYamlHighlighter = class(TSynCustomHighlighter)
  private
    FLineText: string;
    FTokenPos: Integer; // 0-based
    FRun: Integer;      // 1-based
    FTokenKind: TYamlTokenKind;
    FAttriComment: TSynHighlighterAttributes;
    FAttriKey: TSynHighlighterAttributes;
    FAttriString: TSynHighlighterAttributes;
    FAttriNumber: TSynHighlighterAttributes;
    FAttriBoolean: TSynHighlighterAttributes;
    FAttriMetric: TSynHighlighterAttributes;
    FAttriSymbol: TSynHighlighterAttributes;
    FAttriIdentifier: TSynHighlighterAttributes;
    FAttriSpace: TSynHighlighterAttributes;
    function IsKeyAtPosition(APos: Integer): Boolean;
    function IsUpperMetricToken(const S: string): Boolean;
  protected
    function GetDefaultAttribute(Index: integer): TSynHighlighterAttributes; override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure ApplyTheme(AIsLight: Boolean);
    procedure SetLine(const NewValue: String; LineNumber: Integer); override;
    procedure Next; override;
    function GetEol: Boolean; override;
    function GetToken: String; override;
    procedure GetTokenEx(out TokenStart: PChar; out TokenLength: integer); override;
    function GetTokenAttribute: TSynHighlighterAttributes; override;
    function GetTokenKind: integer; override;
    function GetTokenPos: Integer; override;
    property AttriComment: TSynHighlighterAttributes read FAttriComment;
    property AttriKey: TSynHighlighterAttributes read FAttriKey;
    property AttriString: TSynHighlighterAttributes read FAttriString;
    property AttriNumber: TSynHighlighterAttributes read FAttriNumber;
    property AttriBoolean: TSynHighlighterAttributes read FAttriBoolean;
    property AttriMetric: TSynHighlighterAttributes read FAttriMetric;
    property AttriSymbol: TSynHighlighterAttributes read FAttriSymbol;
    property AttriIdentifier: TSynHighlighterAttributes read FAttriIdentifier;
  end;

  { TMangoHudNextYamlEditorForm }
  TMangoHudNextYamlEditorForm = class(TForm)
  private
    FTopPanel: TPanel;
    FBottomPanel: TPanel;
    FStatusLabel: TLabel;
    FPathLabel: TLabel;
    FEditor: TSynEdit;
    FHighlighter: TSynYamlHighlighter;
    FResetBtn: TBitBtn;
    FOpenExtBtn: TBitBtn;
    FCloseBtn: TBitBtn;
    FApplyBtn: TBitBtn;
    FOnApplyYaml: TNotifyEvent;
    FOnResetYaml: TNotifyEvent;
    FOnOpenExternal: TNotifyEvent;
    procedure ApplyBtnClick(Sender: TObject);
    procedure ResetBtnClick(Sender: TObject);
    procedure OpenExtBtnClick(Sender: TObject);
    procedure CloseBtnClick(Sender: TObject);
    procedure FormResizeHandler(Sender: TObject);
    procedure UpdateStatusBadge(ACustomMode: Boolean);
  public
    constructor Create(AOwner: TComponent); override;
    procedure ApplyTheme;
    procedure SetContent(const AYamlText, AYamlPath: string; ACustomMode: Boolean);
    function GetContent: string;
    property Editor: TSynEdit read FEditor;
    property Highlighter: TSynYamlHighlighter read FHighlighter;
    property StatusLabel: TLabel read FStatusLabel;
    property PathLabel: TLabel read FPathLabel;
    property ApplyBtn: TBitBtn read FApplyBtn;
    property ResetBtn: TBitBtn read FResetBtn;
    property OpenExtBtn: TBitBtn read FOpenExtBtn;
    property CloseBtn: TBitBtn read FCloseBtn;
    property OnApplyYaml: TNotifyEvent read FOnApplyYaml write FOnApplyYaml;
    property OnResetYaml: TNotifyEvent read FOnResetYaml write FOnResetYaml;
    property OnOpenExternal: TNotifyEvent read FOnOpenExternal write FOnOpenExternal;
  end;

implementation

{ TSynYamlHighlighter }

constructor TSynYamlHighlighter.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FAttriComment := TSynHighlighterAttributes.Create('Comment', 'Comment');
  FAttriKey := TSynHighlighterAttributes.Create('Key', 'Key');
  FAttriString := TSynHighlighterAttributes.Create('String', 'String');
  FAttriNumber := TSynHighlighterAttributes.Create('Number', 'Number');
  FAttriBoolean := TSynHighlighterAttributes.Create('Boolean', 'Boolean');
  FAttriMetric := TSynHighlighterAttributes.Create('Metric', 'Metric');
  FAttriSymbol := TSynHighlighterAttributes.Create('Symbol', 'Symbol');
  FAttriIdentifier := TSynHighlighterAttributes.Create('Identifier', 'Identifier');
  FAttriSpace := TSynHighlighterAttributes.Create('Space', 'Space');

  AddAttribute(FAttriComment);
  AddAttribute(FAttriKey);
  AddAttribute(FAttriString);
  AddAttribute(FAttriNumber);
  AddAttribute(FAttriBoolean);
  AddAttribute(FAttriMetric);
  AddAttribute(FAttriSymbol);
  AddAttribute(FAttriIdentifier);
  AddAttribute(FAttriSpace);

  SetAttributesOnChange(@DefHighlightChange);
  ApplyTheme(False);
end;

procedure TSynYamlHighlighter.ApplyTheme(AIsLight: Boolean);
begin
  if AIsLight then
  begin
    FAttriComment.Foreground := RGBToColor(110, 118, 129);
    FAttriComment.Style := [fsItalic];
    FAttriKey.Foreground := RGBToColor(5, 80, 174);
    FAttriKey.Style := [fsBold];
    FAttriString.Foreground := RGBToColor(17, 99, 41);
    FAttriString.Style := [];
    FAttriNumber.Foreground := RGBToColor(149, 56, 0);
    FAttriNumber.Style := [];
    FAttriBoolean.Foreground := RGBToColor(130, 80, 223);
    FAttriBoolean.Style := [fsBold];
    FAttriMetric.Foreground := RGBToColor(176, 62, 0);
    FAttriMetric.Style := [fsBold];
    FAttriSymbol.Foreground := RGBToColor(87, 96, 106);
    FAttriSymbol.Style := [];
    FAttriIdentifier.Foreground := RGBToColor(36, 41, 47);
    FAttriIdentifier.Style := [];
  end
  else
  begin
    FAttriComment.Foreground := RGBToColor(139, 148, 158);
    FAttriComment.Style := [fsItalic];
    FAttriKey.Foreground := RGBToColor(121, 192, 255);
    FAttriKey.Style := [fsBold];
    FAttriString.Foreground := RGBToColor(126, 231, 135);
    FAttriString.Style := [];
    FAttriNumber.Foreground := RGBToColor(255, 166, 87);
    FAttriNumber.Style := [];
    FAttriBoolean.Foreground := RGBToColor(210, 168, 255);
    FAttriBoolean.Style := [fsBold];
    FAttriMetric.Foreground := RGBToColor(255, 203, 107);
    FAttriMetric.Style := [fsBold];
    FAttriSymbol.Foreground := RGBToColor(152, 166, 189);
    FAttriSymbol.Style := [];
    FAttriIdentifier.Foreground := RGBToColor(230, 237, 243);
    FAttriIdentifier.Style := [];
  end;
  DefHighlightChange(Self);
end;

function TSynYamlHighlighter.GetDefaultAttribute(Index: integer): TSynHighlighterAttributes;
begin
  case Index of
    SYN_ATTR_COMMENT:    Result := FAttriComment;
    SYN_ATTR_IDENTIFIER: Result := FAttriIdentifier;
    SYN_ATTR_KEYWORD:    Result := FAttriKey;
    SYN_ATTR_STRING:     Result := FAttriString;
    SYN_ATTR_WHITESPACE: Result := FAttriSpace;
    SYN_ATTR_SYMBOL:     Result := FAttriSymbol;
  else
    Result := FAttriIdentifier;
  end;
end;

procedure TSynYamlHighlighter.SetLine(const NewValue: String; LineNumber: Integer);
begin
  inherited SetLine(NewValue, LineNumber);
  FLineText := NewValue;
  FRun := 1;
  FTokenPos := 0;
  Next;
end;

function TSynYamlHighlighter.IsKeyAtPosition(APos: Integer): Boolean;
var
  k: Integer;
begin
  Result := False;
  k := APos;
  while (k <= Length(FLineText)) and (FLineText[k] in ['a'..'z', 'A'..'Z', '0'..'9', '_', '-']) do
    Inc(k);
  if (k > APos) and (k <= Length(FLineText)) and (FLineText[k] = ':') then
    Result := True;
end;

function TSynYamlHighlighter.IsUpperMetricToken(const S: string): Boolean;
var
  i: Integer;
  HasAlpha: Boolean;
begin
  Result := False;
  if Length(S) < 2 then Exit;
  HasAlpha := False;
  for i := 1 to Length(S) do
  begin
    if S[i] in ['A'..'Z'] then
      HasAlpha := True
    else if not (S[i] in ['0'..'9', '_']) then
      Exit;
  end;
  Result := HasAlpha;
end;

procedure TSynYamlHighlighter.Next;
var
  StartPos: Integer;
  QuoteChar: Char;
  Tok, LowTok: string;
begin
  FTokenPos := FRun - 1;
  if FRun > Length(FLineText) then
  begin
    FTokenKind := ytkSpace;
    Exit;
  end;

  if FLineText[FRun] in [' ', #9] then
  begin
    FTokenKind := ytkSpace;
    while (FRun <= Length(FLineText)) and (FLineText[FRun] in [' ', #9]) do
      Inc(FRun);
    Exit;
  end;

  if FLineText[FRun] = '#' then
  begin
    FTokenKind := ytkComment;
    FRun := Length(FLineText) + 1;
    Exit;
  end;

  if FLineText[FRun] in ['"', ''''] then
  begin
    FTokenKind := ytkString;
    QuoteChar := FLineText[FRun];
    Inc(FRun);
    while FRun <= Length(FLineText) do
    begin
      if (QuoteChar = '"') and (FLineText[FRun] = '\') then
        Inc(FRun, 2)
      else if FLineText[FRun] = QuoteChar then
      begin
        Inc(FRun);
        Break;
      end
      else
        Inc(FRun);
    end;
    Exit;
  end;

  if FLineText[FRun] in [':', '-', '[', ']', '{', '}', ','] then
  begin
    // Negative number check: '-' followed by digit
    if (FLineText[FRun] = '-') and (FRun < Length(FLineText)) and (FLineText[FRun + 1] in ['0'..'9']) then
    begin
      FTokenKind := ytkNumber;
      Inc(FRun);
      while (FRun <= Length(FLineText)) and (FLineText[FRun] in ['0'..'9', '.']) do
        Inc(FRun);
      Exit;
    end;
    FTokenKind := ytkSymbol;
    Inc(FRun);
    Exit;
  end;

  if FLineText[FRun] in ['0'..'9'] then
  begin
    FTokenKind := ytkNumber;
    while (FRun <= Length(FLineText)) and (FLineText[FRun] in ['0'..'9', '.']) do
      Inc(FRun);
    Exit;
  end;

  if FLineText[FRun] in ['a'..'z', 'A'..'Z', '_', '/'] then
  begin
    StartPos := FRun;
    if IsKeyAtPosition(StartPos) then
    begin
      FTokenKind := ytkKey;
      while (FRun <= Length(FLineText)) and (FLineText[FRun] in ['a'..'z', 'A'..'Z', '0'..'9', '_', '-']) do
        Inc(FRun);
      Exit;
    end;

    while (FRun <= Length(FLineText)) and
          not (FLineText[FRun] in [' ', #9, ':', '[', ']', '{', '}', ',', '#']) do
      Inc(FRun);
    Tok := Copy(FLineText, StartPos, FRun - StartPos);
    LowTok := LowerCase(Tok);
    if (LowTok = 'true') or (LowTok = 'false') or (LowTok = 'null') then
      FTokenKind := ytkBoolean
    else if IsUpperMetricToken(Tok) then
      FTokenKind := ytkMetric
    else
      FTokenKind := ytkIdentifier;
    Exit;
  end;

  FTokenKind := ytkIdentifier;
  Inc(FRun);
end;

function TSynYamlHighlighter.GetEol: Boolean;
begin
  Result := FRun > Length(FLineText);
end;

function TSynYamlHighlighter.GetToken: String;
begin
  Result := Copy(FLineText, FTokenPos + 1, FRun - FTokenPos - 1);
end;

procedure TSynYamlHighlighter.GetTokenEx(out TokenStart: PChar; out TokenLength: integer);
begin
  TokenLength := FRun - FTokenPos - 1;
  if TokenLength > 0 then
    TokenStart := @FLineText[FTokenPos + 1]
  else
    TokenStart := nil;
end;

function TSynYamlHighlighter.GetTokenAttribute: TSynHighlighterAttributes;
begin
  case FTokenKind of
    ytkComment:    Result := FAttriComment;
    ytkKey:        Result := FAttriKey;
    ytkString:     Result := FAttriString;
    ytkNumber:     Result := FAttriNumber;
    ytkBoolean:    Result := FAttriBoolean;
    ytkMetric:     Result := FAttriMetric;
    ytkSymbol:     Result := FAttriSymbol;
    ytkSpace:      Result := FAttriSpace;
  else
    Result := FAttriIdentifier;
  end;
end;

function TSynYamlHighlighter.GetTokenKind: integer;
begin
  Result := Ord(FTokenKind);
end;

function TSynYamlHighlighter.GetTokenPos: Integer;
begin
  Result := FTokenPos;
end;

{ TMangoHudNextYamlEditorForm }

constructor TMangoHudNextYamlEditorForm.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  Caption := 'MangoHud Next — YAML Editor';
  Position := poMainFormCenter;
  Width := 920;
  Height := 640;
  Constraints.MinWidth := 680;
  Constraints.MinHeight := 440;
  BorderStyle := bsSizeable;
  OnResize := @FormResizeHandler;

  FTopPanel := TPanel.Create(Self);
  FTopPanel.Parent := Self;
  FTopPanel.Align := alTop;
  FTopPanel.Height := 46;
  FTopPanel.BevelOuter := bvNone;
  FTopPanel.BorderStyle := bsNone;

  FStatusLabel := TLabel.Create(FTopPanel);
  FStatusLabel.Parent := FTopPanel;
  FStatusLabel.ShowAccelChar := False;
  FStatusLabel.SetBounds(14, 14, 480, 20);

  FPathLabel := TLabel.Create(FTopPanel);
  FPathLabel.Parent := FTopPanel;
  FPathLabel.ShowAccelChar := False;
  FPathLabel.Alignment := taRightJustify;
  FPathLabel.Anchors := [akTop, akRight];
  FPathLabel.SetBounds(540, 14, 366, 20);

  FBottomPanel := TPanel.Create(Self);
  FBottomPanel.Parent := Self;
  FBottomPanel.Align := alBottom;
  FBottomPanel.Height := 52;
  FBottomPanel.BevelOuter := bvNone;
  FBottomPanel.BorderStyle := bsNone;

  FResetBtn := TBitBtn.Create(FBottomPanel);
  FResetBtn.Parent := FBottomPanel;
  FResetBtn.Caption := 'Reset to Default';
  FResetBtn.Cursor := crHandPoint;
  FResetBtn.SetBounds(14, 12, 136, 28);
  FResetBtn.OnClick := @ResetBtnClick;

  FOpenExtBtn := TBitBtn.Create(FBottomPanel);
  FOpenExtBtn.Parent := FBottomPanel;
  FOpenExtBtn.Caption := 'Open in External Editor';
  FOpenExtBtn.Cursor := crHandPoint;
  FOpenExtBtn.SetBounds(158, 12, 172, 28);
  FOpenExtBtn.OnClick := @OpenExtBtnClick;

  FCloseBtn := TBitBtn.Create(FBottomPanel);
  FCloseBtn.Parent := FBottomPanel;
  FCloseBtn.Caption := 'Close';
  FCloseBtn.Cursor := crHandPoint;
  FCloseBtn.Anchors := [akTop, akRight];
  FCloseBtn.SetBounds(700, 12, 92, 28);
  FCloseBtn.OnClick := @CloseBtnClick;

  FApplyBtn := TBitBtn.Create(FBottomPanel);
  FApplyBtn.Parent := FBottomPanel;
  FApplyBtn.Caption := 'Apply YAML';
  FApplyBtn.Cursor := crHandPoint;
  FApplyBtn.Anchors := [akTop, akRight];
  FApplyBtn.SetBounds(800, 12, 106, 28);
  FApplyBtn.OnClick := @ApplyBtnClick;

  FHighlighter := TSynYamlHighlighter.Create(Self);

  FEditor := TSynEdit.Create(Self);
  FEditor.Parent := Self;
  FEditor.Align := alClient;
  FEditor.BorderStyle := bsNone;
  FEditor.Highlighter := FHighlighter;
  FEditor.Font.Name := 'Monospace';
  FEditor.Font.Size := 10;
  FEditor.Gutter.Visible := True;
  FEditor.Options := FEditor.Options + [eoTabsToSpaces, eoAutoIndent];
  FEditor.TabWidth := 2;

  ApplyTheme;
end;

procedure TMangoHudNextYamlEditorForm.FormResizeHandler(Sender: TObject);
begin
  if Assigned(FPathLabel) and Assigned(FTopPanel) then
    FPathLabel.Left := Max(294, FTopPanel.ClientWidth - FPathLabel.Width - 14);
  if Assigned(FApplyBtn) and Assigned(FCloseBtn) and Assigned(FBottomPanel) then
  begin
    FApplyBtn.Left := FBottomPanel.ClientWidth - FApplyBtn.Width - 14;
    FCloseBtn.Left := FApplyBtn.Left - FCloseBtn.Width - 8;
  end;
end;

procedure TMangoHudNextYamlEditorForm.UpdateStatusBadge(ACustomMode: Boolean);
var
  IsLight: Boolean;
begin
  if not Assigned(FStatusLabel) then Exit;
  IsLight := CurrentTheme = tmLight;
  if ACustomMode then
  begin
    FStatusLabel.Caption := 'Manual YAML active — click Apply YAML to save changes';
    if IsLight then
      FStatusLabel.Font.Color := RGBToColor(154, 103, 0)
    else
      FStatusLabel.Font.Color := RGBToColor(240, 180, 64);
  end
  else
  begin
    FStatusLabel.Caption := 'Direct YAML editing — click Apply YAML to save to MangoHud.yml';
    if IsLight then
      FStatusLabel.Font.Color := RGBToColor(87, 96, 106)
    else
      FStatusLabel.Font.Color := RGBToColor(150, 160, 178);
  end;
end;

procedure TMangoHudNextYamlEditorForm.ApplyTheme;
var
  IsLight: Boolean;
  Bg, CardBg, TextCol, GutterBg, GutterText, LineHi: TColor;
begin
  IsLight := CurrentTheme = tmLight;
  if IsLight then
  begin
    Bg := RGBToColor(244, 246, 249);
    CardBg := RGBToColor(255, 255, 255);
    TextCol := RGBToColor(30, 34, 45);
    GutterBg := RGBToColor(240, 242, 246);
    GutterText := RGBToColor(110, 118, 129);
    LineHi := RGBToColor(236, 242, 252);
  end
  else
  begin
    Bg := RGBToColor(30, 34, 45);
    CardBg := RGBToColor(22, 25, 34);
    TextCol := RGBToColor(230, 237, 243);
    GutterBg := RGBToColor(27, 31, 42);
    GutterText := RGBToColor(110, 120, 140);
    LineHi := RGBToColor(36, 42, 58);
  end;

  Color := Bg;
  FTopPanel.Color := Bg;
  FBottomPanel.Color := Bg;
  FPathLabel.Font.Color := GutterText;
  StyleBitBtnTheme(FResetBtn, TextCol, CardBg);
  StyleBitBtnTheme(FOpenExtBtn, TextCol, CardBg);
  StyleBitBtnTheme(FCloseBtn, TextCol, CardBg);
  StyleBitBtnTheme(FApplyBtn, RGBToColor(255, 255, 255), RGBToColor(43, 130, 217));

  FHighlighter.ApplyTheme(IsLight);
  FEditor.Color := CardBg;
  FEditor.Font.Color := TextCol;
  FEditor.Gutter.Color := GutterBg;
  FEditor.LineHighlightColor.Background := LineHi;
  FEditor.LineHighlightColor.Foreground := clNone;
  UpdateStatusBadge(False);
end;

procedure TMangoHudNextYamlEditorForm.SetContent(const AYamlText, AYamlPath: string; ACustomMode: Boolean);
begin
  FEditor.Lines.Text := AYamlText;
  FEditor.ReadOnly := False;
  FApplyBtn.Enabled := True;
  FPathLabel.Caption := AYamlPath;
  FPathLabel.Hint := AYamlPath;
  UpdateStatusBadge(ACustomMode);
end;

function TMangoHudNextYamlEditorForm.GetContent: string;
begin
  Result := FEditor.Lines.Text;
end;

procedure TMangoHudNextYamlEditorForm.ApplyBtnClick(Sender: TObject);
begin
  if Assigned(FOnApplyYaml) then
    FOnApplyYaml(Self);
end;

procedure TMangoHudNextYamlEditorForm.ResetBtnClick(Sender: TObject);
begin
  if Assigned(FOnResetYaml) then
    FOnResetYaml(Self);
end;

procedure TMangoHudNextYamlEditorForm.OpenExtBtnClick(Sender: TObject);
begin
  if Assigned(FOnOpenExternal) then
    FOnOpenExternal(Self);
end;

procedure TMangoHudNextYamlEditorForm.CloseBtnClick(Sender: TObject);
begin
  ModalResult := mrClose;
  Close;
end;

end.
