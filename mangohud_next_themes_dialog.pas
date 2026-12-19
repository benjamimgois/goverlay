unit mangohud_next_themes_dialog;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  Buttons, Math, LCLIntf, LCLType,
  themeunit, mangohud_next_themes;

type
  TMangoHudNextThemeDialogAction = (tdaNone, tdaApply, tdaEditYaml);

  { TMangoHudNextThemesDialog }
  TMangoHudNextThemesDialog = class(TForm)
  private
    FRegistry: TMangoHudNextThemeRegistry;
    FBuiltInDir: string;
    FUserThemesDir: string;
    FActiveThemeId: string;
    FSelectedThemeId: string;
    FCategoryFilter: string;
    FActionResult: TMangoHudNextThemeDialogAction;
    FFilteredThemes: TFPList;
    FSelectedPicture: TPicture;

    FTopBar: TPanel;
    FSearchEdit: TEdit;
    FCatButtons: array[0..4] of TBitBtn;
    FSplitPanel: TPanel;
    FListScrollBox: TScrollBox;
    FListHost: TPanel;
    FRowPanels: TFPList;
    FDetailPanel: TPanel;
    FDetailTitleLbl: TLabel;
    FDetailMetaLbl: TLabel;
    FPreviewBox: TPaintBox;
    FDetailDescLbl: TLabel;
    FFooterPanel: TPanel;
    FApplyBtn: TBitBtn;
    FEditYamlBtn: TBitBtn;
    FOpenUserDirBtn: TBitBtn;
    FCloseBtn: TBitBtn;

    procedure BuildUI;
    procedure ApplyDialogTheme;
    procedure RebuildList;
    procedure UpdateDetailPane;
    procedure SearchEditChange(Sender: TObject);
    procedure CatBtnClick(Sender: TObject);
    procedure RowClick(Sender: TObject);
    procedure RowPaint(Sender: TObject);
    procedure PreviewBoxPaint(Sender: TObject);
    procedure ApplyBtnClick(Sender: TObject);
    procedure EditYamlBtnClick(Sender: TObject);
    procedure OpenUserDirBtnClick(Sender: TObject);
    procedure CloseBtnClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  public
    constructor CreateWithRegistry(AOwner: TComponent;
      ARegistry: TMangoHudNextThemeRegistry;
      const ABuiltInDir, AUserThemesDir, AActiveThemeId: string);
    destructor Destroy; override;

    procedure SetCategoryFilter(const ACategory: string);
    procedure SelectThemeById(const AId: string);
    procedure TriggerApply;
    procedure TriggerEditYaml;
    function FilteredCount: Integer;

    property SearchEdit: TEdit read FSearchEdit;
    property CategoryFilter: string read FCategoryFilter;
    property SelectedThemeId: string read FSelectedThemeId;
    property ActionResult: TMangoHudNextThemeDialogAction read FActionResult;
  end;

procedure DrawThemePreviewViewport(ACanvas: TCanvas; const ARect: TRect;
  APicture: TPicture; const APlaceholder: string; AIsLight, AClampToNative: Boolean);

implementation

uses
  {$IFDEF LCLqt6}
  qt6,
  qtobjects,
  {$ELSE}
  qt5,
  {$ENDIF}
  qtwidgets;

const
  CAT_KEYS: array[0..4] of string = ('all', 'horizontal', 'vertical', 'minimal', 'user');
  CAT_LABELS: array[0..4] of string = ('All', 'Horizontal', 'Vertical', 'Minimal', 'User');

procedure DrawThemePreviewViewport(ACanvas: TCanvas; const ARect: TRect;
  APicture: TPicture; const APlaceholder: string; AIsLight, AClampToNative: Boolean);
var
  BgCol, BdrCol, TxtCol: TColor;
  AvailW, AvailH, PicW, PicH, DrawW, DrawH, DrawX, DrawY: Integer;
  Scale: Double;
  DestRect: TRect;
  Pad: Integer;
begin
  if AIsLight then
  begin
    BgCol := RGBToColor(20, 26, 40);
    BdrCol := RGBToColor(170, 170, 204);
    TxtCol := RGBToColor(203, 213, 225);
  end
  else
  begin
    BgCol := RGBToColor(22, 26, 40);
    BdrCol := RGBToColor(55, 70, 108);
    TxtCol := RGBToColor(170, 170, 204);
  end;

  {$IFDEF LCLqt6}
  if ACanvas.Handle <> 0 then
  begin
    TQtDeviceContext(ACanvas.Handle).setRenderHint(QPainterAntialiasing, True);
    TQtDeviceContext(ACanvas.Handle).setRenderHint(QPainterSmoothPixmapTransform, True);
  end;
  {$ENDIF}

  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := BgCol;
  ACanvas.Pen.Color := BdrCol;
  ACanvas.Pen.Width := 1;
  ACanvas.RoundRect(ARect.Left, ARect.Top, ARect.Right, ARect.Bottom, 10, 10);

  Pad := 4;
  AvailW := Max(1, (ARect.Right - ARect.Left) - 2 * Pad);
  AvailH := Max(1, (ARect.Bottom - ARect.Top) - 2 * Pad);

  if Assigned(APicture) and Assigned(APicture.Graphic) and (not APicture.Graphic.Empty) and
     (APicture.Width > 0) and (APicture.Height > 0) then
  begin
    PicW := APicture.Width;
    PicH := APicture.Height;
    Scale := Min(AvailW / PicW, AvailH / PicH);
    if AClampToNative and (Scale > 1.0) then
      Scale := 1.0;
    DrawW := Max(1, Round(PicW * Scale));
    DrawH := Max(1, Round(PicH * Scale));
    DrawX := ARect.Left + Pad + (AvailW - DrawW) div 2;
    DrawY := ARect.Top + Pad + (AvailH - DrawH) div 2;
    DestRect := Rect(DrawX, DrawY, DrawX + DrawW, DrawY + DrawH);
    ACanvas.StretchDraw(DestRect, APicture.Graphic);
  end
  else
  begin
    ACanvas.Brush.Style := bsClear;
    ACanvas.Font.Color := TxtCol;
    ACanvas.Font.Size := 9;
    DrawX := ARect.Left + Max(8, (ARect.Right - ARect.Left - ACanvas.TextWidth(APlaceholder)) div 2);
    DrawY := ARect.Top + Max(4, (ARect.Bottom - ARect.Top - ACanvas.TextHeight(APlaceholder)) div 2);
    ACanvas.TextOut(DrawX, DrawY, APlaceholder);
    ACanvas.Brush.Style := bsSolid;
  end;
end;

{ TMangoHudNextThemesDialog }

constructor TMangoHudNextThemesDialog.CreateWithRegistry(AOwner: TComponent;
  ARegistry: TMangoHudNextThemeRegistry;
  const ABuiltInDir, AUserThemesDir, AActiveThemeId: string);
begin
  inherited CreateNew(AOwner);
  FRegistry := ARegistry;
  FBuiltInDir := ABuiltInDir;
  FUserThemesDir := AUserThemesDir;
  FActiveThemeId := Trim(AActiveThemeId);
  FSelectedThemeId := FActiveThemeId;
  FCategoryFilter := 'all';
  FActionResult := tdaNone;
  FFilteredThemes := TFPList.Create;
  FRowPanels := TFPList.Create;
  FSelectedPicture := TPicture.Create;

  Caption := 'MangoHud Next — Themes';
  Width := 860;
  Height := 540;
  BorderStyle := bsDialog;
  Position := poMainFormCenter;
  KeyPreview := True;
  OnKeyDown := @FormKeyDown;

  BuildUI;
  ApplyDialogTheme;
  RebuildList;
end;

destructor TMangoHudNextThemesDialog.Destroy;
begin
  FSelectedPicture.Free;
  FRowPanels.Free;
  FFilteredThemes.Free;
  inherited Destroy;
end;

procedure TMangoHudNextThemesDialog.BuildUI;
var
  i: Integer;
begin
  FTopBar := TPanel.Create(Self);
  FTopBar.Parent := Self;
  FTopBar.Align := alTop;
  FTopBar.Height := 52;
  FTopBar.BevelOuter := bvNone;
  FTopBar.BorderStyle := bsNone;
  FTopBar.Caption := '';

  FSearchEdit := TEdit.Create(FTopBar);
  FSearchEdit.Parent := FTopBar;
  FSearchEdit.SetBounds(16, 12, 260, 28);
  FSearchEdit.TextHint := 'Search themes...';
  FSearchEdit.OnChange := @SearchEditChange;

  for i := 0 to 4 do
  begin
    FCatButtons[i] := TBitBtn.Create(FTopBar);
    FCatButtons[i].Parent := FTopBar;
    FCatButtons[i].Caption := CAT_LABELS[i];
    FCatButtons[i].Tag := i;
    FCatButtons[i].Cursor := crHandPoint;
    FCatButtons[i].SetBounds(292 + i * 96, 12, 88, 28);
    FCatButtons[i].OnClick := @CatBtnClick;
  end;

  FFooterPanel := TPanel.Create(Self);
  FFooterPanel.Parent := Self;
  FFooterPanel.Align := alBottom;
  FFooterPanel.Height := 54;
  FFooterPanel.BevelOuter := bvNone;
  FFooterPanel.BorderStyle := bsNone;
  FFooterPanel.Caption := '';

  FOpenUserDirBtn := TBitBtn.Create(FFooterPanel);
  FOpenUserDirBtn.Parent := FFooterPanel;
  FOpenUserDirBtn.Caption := 'Open User Themes Folder';
  FOpenUserDirBtn.Cursor := crHandPoint;
  FOpenUserDirBtn.SetBounds(16, 12, 200, 30);
  FOpenUserDirBtn.OnClick := @OpenUserDirBtnClick;

  FEditYamlBtn := TBitBtn.Create(FFooterPanel);
  FEditYamlBtn.Parent := FFooterPanel;
  FEditYamlBtn.Caption := 'Edit in YAML';
  FEditYamlBtn.Cursor := crHandPoint;
  FEditYamlBtn.SetBounds(480, 12, 120, 30);
  FEditYamlBtn.OnClick := @EditYamlBtnClick;

  FApplyBtn := TBitBtn.Create(FFooterPanel);
  FApplyBtn.Parent := FFooterPanel;
  FApplyBtn.Caption := 'Apply Theme';
  FApplyBtn.Cursor := crHandPoint;
  FApplyBtn.SetBounds(610, 12, 130, 30);
  FApplyBtn.OnClick := @ApplyBtnClick;

  FCloseBtn := TBitBtn.Create(FFooterPanel);
  FCloseBtn.Parent := FFooterPanel;
  FCloseBtn.Caption := 'Close';
  FCloseBtn.Cursor := crHandPoint;
  FCloseBtn.SetBounds(750, 12, 94, 30);
  FCloseBtn.OnClick := @CloseBtnClick;

  FSplitPanel := TPanel.Create(Self);
  FSplitPanel.Parent := Self;
  FSplitPanel.Align := alClient;
  FSplitPanel.BevelOuter := bvNone;
  FSplitPanel.BorderStyle := bsNone;
  FSplitPanel.Caption := '';

  FListScrollBox := TScrollBox.Create(FSplitPanel);
  FListScrollBox.Parent := FSplitPanel;
  FListScrollBox.Align := alLeft;
  FListScrollBox.Width := 268;
  FListScrollBox.BorderStyle := bsNone;
  FListScrollBox.AutoScroll := True;
  FListScrollBox.HorzScrollBar.Visible := False;
  FListScrollBox.VertScrollBar.Tracking := True;
  ApplyModernScrollBarStylesheet(FListScrollBox);

  FListHost := TPanel.Create(FListScrollBox);
  FListHost.Parent := FListScrollBox;
  FListHost.BevelOuter := bvNone;
  FListHost.BorderStyle := bsNone;
  FListHost.Caption := '';
  FListHost.SetBounds(0, 0, 250, 400);

  FDetailPanel := TPanel.Create(FSplitPanel);
  FDetailPanel.Parent := FSplitPanel;
  FDetailPanel.Align := alClient;
  FDetailPanel.BevelOuter := bvNone;
  FDetailPanel.BorderStyle := bsNone;
  FDetailPanel.Caption := '';

  FDetailTitleLbl := TLabel.Create(FDetailPanel);
  FDetailTitleLbl.Parent := FDetailPanel;
  FDetailTitleLbl.ShowAccelChar := False;
  FDetailTitleLbl.Transparent := True;
  FDetailTitleLbl.Font.Size := 12;
  FDetailTitleLbl.Font.Style := [fsBold];
  FDetailTitleLbl.SetBounds(16, 12, 540, 26);

  FDetailMetaLbl := TLabel.Create(FDetailPanel);
  FDetailMetaLbl.Parent := FDetailPanel;
  FDetailMetaLbl.ShowAccelChar := False;
  FDetailMetaLbl.Transparent := True;
  FDetailMetaLbl.Font.Size := 9;
  FDetailMetaLbl.SetBounds(16, 38, 540, 20);

  FPreviewBox := TPaintBox.Create(FDetailPanel);
  FPreviewBox.Parent := FDetailPanel;
  FPreviewBox.SetBounds(16, 68, 558, 256);
  FPreviewBox.OnPaint := @PreviewBoxPaint;

  FDetailDescLbl := TLabel.Create(FDetailPanel);
  FDetailDescLbl.Parent := FDetailPanel;
  FDetailDescLbl.ShowAccelChar := False;
  FDetailDescLbl.Transparent := True;
  FDetailDescLbl.WordWrap := True;
  FDetailDescLbl.AutoSize := False;
  FDetailDescLbl.Font.Size := 9;
  FDetailDescLbl.SetBounds(16, 336, 558, 84);
end;

procedure TMangoHudNextThemesDialog.ApplyDialogTheme;
var
  IsLight: Boolean;
  BgCol, PaneCol, TitleCol, SubCol, InputBg, InputFg: TColor;
  SS: WideString;
  i: Integer;
begin
  IsLight := (CurrentTheme = tmLight);
  if IsLight then
  begin
    BgCol := RGBToColor(245, 245, 245);
    PaneCol := RGBToColor(238, 241, 246);
    TitleCol := LightTextColor;
    SubCol := RGBToColor(71, 85, 105);
    InputBg := clWhite;
    InputFg := RGBToColor(26, 34, 51);
    SS := 'QLineEdit { background-color: rgb(255,255,255); color: rgb(26,34,51); border: 1px solid rgb(200,206,218); border-radius: 6px; padding: 2px 8px; }' +
          'QLineEdit:focus { border: 1px solid rgb(14,165,233); }';
  end
  else
  begin
    BgCol := RGBToColor(22, 26, 40);
    PaneCol := RGBToColor(26, 30, 46);
    TitleCol := DarkTextColor;
    SubCol := RGBToColor(170, 170, 204);
    InputBg := RGBToColor(38, 46, 72);
    InputFg := clWhite;
    SS := 'QLineEdit { background-color: rgb(38,46,72); color: rgb(255,255,255); border: 1px solid rgb(55,70,108); border-radius: 6px; padding: 2px 8px; }' +
          'QLineEdit:focus { border: 1px solid rgb(56,189,248); }';
  end;

  Color := BgCol;
  FTopBar.Color := BgCol;
  FFooterPanel.Color := BgCol;
  FSplitPanel.Color := BgCol;
  FListScrollBox.Color := PaneCol;
  FListHost.Color := PaneCol;
  FDetailPanel.Color := BgCol;
  FDetailTitleLbl.Font.Color := TitleCol;
  FDetailMetaLbl.Font.Color := SubCol;
  FDetailDescLbl.Font.Color := TitleCol;

  FSearchEdit.Color := InputBg;
  FSearchEdit.Font.Color := InputFg;
  {$IFDEF LCLqt6}
  if FSearchEdit.HandleAllocated then
    QWidget_setStyleSheet(TQtWidget(FSearchEdit.Handle).Widget, @SS);
  {$ENDIF}

  for i := 0 to 4 do
    if CAT_KEYS[i] = FCategoryFilter then
      StyleBitBtnTheme(FCatButtons[i], RGBToColor(48, 190, 240), PaneCol)
    else
      StyleBitBtnTheme(FCatButtons[i], TitleCol, PaneCol);

  StyleBitBtnTheme(FOpenUserDirBtn, TitleCol, PaneCol);
  StyleBitBtnTheme(FEditYamlBtn, TitleCol, PaneCol);
  StyleBitBtnTheme(FApplyBtn, RGBToColor(48, 190, 240), PaneCol);
  StyleBitBtnTheme(FCloseBtn, TitleCol, PaneCol);
end;

procedure TMangoHudNextThemesDialog.RebuildList;
var
  i, YPos: Integer;
  Theme: TMangoHudNextTheme;
  Row: TPanel;
  Query: string;
  FoundSelected: Boolean;
begin
  for i := 0 to FRowPanels.Count - 1 do
    TPanel(FRowPanels[i]).Free;
  FRowPanels.Clear;
  FFilteredThemes.Clear;

  Query := '';
  if Assigned(FSearchEdit) then
    Query := FSearchEdit.Text;

  if Assigned(FRegistry) then
    for i := 0 to FRegistry.Count - 1 do
    begin
      Theme := FRegistry.GetTheme(i);
      if Assigned(Theme) and Theme.MatchesQuery(Query, FCategoryFilter) then
        FFilteredThemes.Add(Theme);
    end;

  FoundSelected := False;
  for i := 0 to FFilteredThemes.Count - 1 do
    if SameText(TMangoHudNextTheme(FFilteredThemes[i]).Id, FSelectedThemeId) then
    begin
      FoundSelected := True;
      Break;
    end;
  if (not FoundSelected) and (FFilteredThemes.Count > 0) then
    FSelectedThemeId := TMangoHudNextTheme(FFilteredThemes[0]).Id
  else if FFilteredThemes.Count = 0 then
    FSelectedThemeId := '';

  YPos := 8;
  for i := 0 to FFilteredThemes.Count - 1 do
  begin
    Row := TPanel.Create(FListHost);
    Row.Parent := FListHost;
    Row.BevelOuter := bvNone;
    Row.BorderStyle := bsNone;
    Row.Caption := '';
    Row.Tag := i;
    Row.Cursor := crHandPoint;
    Row.SetBounds(10, YPos, 236, 54);
    Row.OnPaint := @RowPaint;
    Row.OnClick := @RowClick;
    FRowPanels.Add(Row);
    Inc(YPos, 60);
  end;

  FListHost.Height := Max(FListScrollBox.ClientHeight, YPos + 8);
  UpdateDetailPane;
end;

procedure TMangoHudNextThemesDialog.UpdateDetailPane;
var
  Theme: TMangoHudNextTheme;
  SrcText, CatText, AuthText: string;
begin
  Theme := nil;
  if (FSelectedThemeId <> '') and Assigned(FRegistry) then
    Theme := FRegistry.FindById(FSelectedThemeId);

  FSelectedPicture.Clear;
  if Assigned(Theme) then
  begin
    FDetailTitleLbl.Caption := Theme.Name;
    if Theme.Author <> '' then AuthText := 'by ' + Theme.Author else AuthText := 'Community / Local';
    if Theme.IsStock then
      FDetailMetaLbl.Caption := AuthText + '  ·  Built-in'
    else
    begin
      CatText := Theme.Category;
      if Theme.IsUserTheme then SrcText := 'User' else SrcText := 'Built-in';
      FDetailMetaLbl.Caption := AuthText + '  ·  ' + CatText + '  ·  ' + SrcText;
    end;
    if Trim(Theme.Description) <> '' then
      FDetailDescLbl.Caption := Theme.Description
    else
      FDetailDescLbl.Caption := 'No description provided. Located at: ' + Theme.FolderPath;

    if (Theme.PreviewPath <> '') and FileExists(Theme.PreviewPath) then
      try
        FSelectedPicture.LoadFromFile(Theme.PreviewPath);
      except
        FSelectedPicture.Clear;
      end;

    FApplyBtn.Enabled := True;
    FEditYamlBtn.Enabled := True;
  end
  else
  begin
    FDetailTitleLbl.Caption := 'No themes match your filter';
    FDetailMetaLbl.Caption := '';
    FDetailDescLbl.Caption := 'Try clearing the search query or opening your user themes folder to add custom YAML themes.';
    FApplyBtn.Enabled := False;
    FEditYamlBtn.Enabled := False;
  end;

  FPreviewBox.Invalidate;
end;

procedure TMangoHudNextThemesDialog.RowPaint(Sender: TObject);
var
  Row: TPanel;
  Idx: Integer;
  Theme: TMangoHudNextTheme;
  IsSel, IsActive, IsLight: Boolean;
  BgCol, BdrCol, NameCol, SubCol, BadgeCol: TColor;
  SubText: string;
begin
  if not (Sender is TPanel) then Exit;
  Row := TPanel(Sender);
  Idx := Row.Tag;
  if (Idx < 0) or (Idx >= FFilteredThemes.Count) then Exit;

  Theme := TMangoHudNextTheme(FFilteredThemes[Idx]);
  IsSel := SameText(Theme.Id, FSelectedThemeId);
  IsActive := (FActiveThemeId <> '') and SameText(Theme.Id, FActiveThemeId);
  IsLight := (CurrentTheme = tmLight);

  if IsLight then
  begin
    if IsSel then begin BgCol := RGBToColor(224, 242, 254); BdrCol := RGBToColor(14, 165, 233); end
    else begin BgCol := RGBToColor(248, 250, 252); BdrCol := RGBToColor(203, 213, 225); end;
    NameCol := LightTextColor;
    SubCol := RGBToColor(100, 116, 139);
  end
  else
  begin
    if IsSel then begin BgCol := RGBToColor(38, 46, 72); BdrCol := RGBToColor(48, 190, 240); end
    else begin BgCol := RGBToColor(26, 30, 46); BdrCol := RGBToColor(32, 38, 52); end;
    NameCol := DarkTextColor;
    SubCol := RGBToColor(170, 170, 204);
  end;
  BadgeCol := RGBToColor(48, 190, 240);

  {$IFDEF LCLqt6}
  if Row.Canvas.Handle <> 0 then
    TQtDeviceContext(Row.Canvas.Handle).setRenderHint(QPainterAntialiasing, True);
  {$ENDIF}

  Row.Canvas.Brush.Color := FListHost.Color;
  Row.Canvas.FillRect(Row.ClientRect);

  Row.Canvas.Brush.Color := BgCol;
  Row.Canvas.Pen.Color := BdrCol;
  Row.Canvas.Pen.Width := 1;
  Row.Canvas.RoundRect(0, 0, Row.Width, Row.Height, 10, 10);

  Row.Canvas.Brush.Style := bsClear;
  if IsActive then
  begin
    Row.Canvas.Brush.Style := bsSolid;
    Row.Canvas.Brush.Color := BadgeCol;
    Row.Canvas.Pen.Color := BadgeCol;
    Row.Canvas.Ellipse(10, 14, 18, 22);
    Row.Canvas.Brush.Style := bsClear;
  end;

  Row.Canvas.Font.Color := NameCol;
  Row.Canvas.Font.Size := 9;
  Row.Canvas.Font.Style := [fsBold];
  if IsActive then
    Row.Canvas.TextOut(24, 9, Theme.Name)
  else
    Row.Canvas.TextOut(10, 9, Theme.Name);

  Row.Canvas.Font.Color := SubCol;
  Row.Canvas.Font.Size := 8;
  Row.Canvas.Font.Style := [];
  if Theme.Author <> '' then SubText := 'by ' + Theme.Author else SubText := Theme.Category;
  if Theme.IsUserTheme then SubText := SubText + ' · User';
  Row.Canvas.TextOut(10, 30, SubText);
  Row.Canvas.Brush.Style := bsSolid;
end;

procedure TMangoHudNextThemesDialog.PreviewBoxPaint(Sender: TObject);
begin
  DrawThemePreviewViewport(FPreviewBox.Canvas, FPreviewBox.ClientRect,
    FSelectedPicture, 'No preview image available', CurrentTheme = tmLight, True);
end;

procedure TMangoHudNextThemesDialog.RowClick(Sender: TObject);
var
  Idx, i: Integer;
begin
  if not (Sender is TPanel) then Exit;
  Idx := TPanel(Sender).Tag;
  if (Idx < 0) or (Idx >= FFilteredThemes.Count) then Exit;
  FSelectedThemeId := TMangoHudNextTheme(FFilteredThemes[Idx]).Id;
  for i := 0 to FRowPanels.Count - 1 do
    TPanel(FRowPanels[i]).Invalidate;
  UpdateDetailPane;
end;

procedure TMangoHudNextThemesDialog.SearchEditChange(Sender: TObject);
begin
  RebuildList;
end;

procedure TMangoHudNextThemesDialog.CatBtnClick(Sender: TObject);
var
  Idx: Integer;
begin
  if not (Sender is TBitBtn) then Exit;
  Idx := TBitBtn(Sender).Tag;
  if (Idx >= 0) and (Idx <= 4) then
    SetCategoryFilter(CAT_KEYS[Idx]);
end;

procedure TMangoHudNextThemesDialog.SetCategoryFilter(const ACategory: string);
begin
  FCategoryFilter := LowerCase(Trim(ACategory));
  if FCategoryFilter = '' then FCategoryFilter := 'all';
  ApplyDialogTheme;
  RebuildList;
end;

procedure TMangoHudNextThemesDialog.SelectThemeById(const AId: string);
var
  i: Integer;
begin
  FSelectedThemeId := Trim(AId);
  for i := 0 to FRowPanels.Count - 1 do
    TPanel(FRowPanels[i]).Invalidate;
  UpdateDetailPane;
end;

procedure TMangoHudNextThemesDialog.TriggerApply;
begin
  if FSelectedThemeId = '' then Exit;
  FActionResult := tdaApply;
  ModalResult := mrOk;
end;

procedure TMangoHudNextThemesDialog.TriggerEditYaml;
begin
  if FSelectedThemeId = '' then Exit;
  FActionResult := tdaEditYaml;
  ModalResult := mrOk;
end;

function TMangoHudNextThemesDialog.FilteredCount: Integer;
begin
  Result := FFilteredThemes.Count;
end;

procedure TMangoHudNextThemesDialog.ApplyBtnClick(Sender: TObject);
begin
  TriggerApply;
end;

procedure TMangoHudNextThemesDialog.EditYamlBtnClick(Sender: TObject);
begin
  TriggerEditYaml;
end;

procedure TMangoHudNextThemesDialog.OpenUserDirBtnClick(Sender: TObject);
begin
  if FUserThemesDir <> '' then
  begin
    if not DirectoryExists(FUserThemesDir) then
      ForceDirectories(FUserThemesDir);
    OpenDocument(FUserThemesDir);
    if Assigned(FRegistry) then
    begin
      FRegistry.ScanDirectories(FBuiltInDir, FUserThemesDir);
      RebuildList;
    end;
  end;
end;

procedure TMangoHudNextThemesDialog.CloseBtnClick(Sender: TObject);
begin
  FActionResult := tdaNone;
  ModalResult := mrCancel;
end;

procedure TMangoHudNextThemesDialog.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
  begin
    Key := 0;
    CloseBtnClick(nil);
  end;
end;

end.
