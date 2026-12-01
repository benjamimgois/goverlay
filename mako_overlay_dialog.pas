unit mako_overlay_dialog;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, ExtCtrls, StdCtrls,
  ComCtrls, Buttons, LCLType, LCLIntf, themeunit, hintsunit;

type
  TMakoOverlaySettings = record
    StyleIndex: Integer;     // 0=rectangle, 1=bar, 2=fps-only
    PosIndex: Integer;       // 0..6 (top-left .. bottom-right)
    BarPosIndex: Integer;    // 0=top, 1=bottom
    SizeIndex: Integer;      // 0=small, 1=medium, 2=large
    Opacity: Integer;        // 10..100
  end;

  { TMakoOverlayDialog }
  TMakoOverlayDialog = class(TForm)
  private
    FHeaderPanel: TPanel;
    FTitleLabel: TLabel;
    FCloseBtn: TBitBtn;
    FContentPanel: TPanel;
    FFooterPanel: TPanel;
    FSaveBtn: TBitBtn;
    FCancelBtn: TBitBtn;

    FStyleLabel: TLabel;
    FStyleComboBox: TComboBox;
    FPosLabel: TLabel;
    FPosComboBox: TComboBox;
    FBarPosComboBox: TComboBox;
    FSizeLabel: TLabel;
    FSizeComboBox: TComboBox;
    FOpacityLabel: TLabel;
    FOpacityValueLabel: TLabel;
    FOpacityTrackBar: TTrackBar;

    FDragging: Boolean;
    FDragStart: TPoint;

    procedure HeaderMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure HeaderMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure HeaderMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure CloseClick(Sender: TObject);
    procedure SaveClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormPaint(Sender: TObject);
    procedure StyleComboChange(Sender: TObject);
    procedure OpacityTrackBarChange(Sender: TObject);
  public
    constructor CreateNew(AOwner: TComponent; Dummy: Integer = 0); override;
    procedure UpdatePositionVisibility;
    property StyleComboBox: TComboBox read FStyleComboBox;
    property PosComboBox: TComboBox read FPosComboBox;
    property BarPosComboBox: TComboBox read FBarPosComboBox;
    property SizeComboBox: TComboBox read FSizeComboBox;
    property OpacityTrackBar: TTrackBar read FOpacityTrackBar;
    property OpacityValueLabel: TLabel read FOpacityValueLabel;
  end;

function ShowMakoOverlayDialog(AOwner: TComponent; var Settings: TMakoOverlaySettings): Boolean;

implementation

const
  FORM_W = 440;
  FORM_H = 246;
  CLR_BG_DARK    = $00281A16; // RGB(22, 26, 40)
  CLR_PANEL_DARK = $002E2620; // RGB(32, 38, 46)
  CLR_TEXT_DARK  = $00D4CDC7;
  CLR_BORDER     = $004A3E32; // RGB(50, 62, 74)

function ShowMakoOverlayDialog(AOwner: TComponent; var Settings: TMakoOverlaySettings): Boolean;
var
  Dlg: TMakoOverlayDialog;
  ClampedOpacity: Integer;
begin
  Result := False;
  Dlg := TMakoOverlayDialog.CreateNew(AOwner);
  try
    if (Settings.StyleIndex >= 0) and (Settings.StyleIndex < Dlg.FStyleComboBox.Items.Count) then
      Dlg.FStyleComboBox.ItemIndex := Settings.StyleIndex
    else
      Dlg.FStyleComboBox.ItemIndex := 0;

    if (Settings.PosIndex >= 0) and (Settings.PosIndex < Dlg.FPosComboBox.Items.Count) then
      Dlg.FPosComboBox.ItemIndex := Settings.PosIndex
    else
      Dlg.FPosComboBox.ItemIndex := 0;

    if (Settings.BarPosIndex >= 0) and (Settings.BarPosIndex < Dlg.FBarPosComboBox.Items.Count) then
      Dlg.FBarPosComboBox.ItemIndex := Settings.BarPosIndex
    else
      Dlg.FBarPosComboBox.ItemIndex := 0;

    if (Settings.SizeIndex >= 0) and (Settings.SizeIndex < Dlg.FSizeComboBox.Items.Count) then
      Dlg.FSizeComboBox.ItemIndex := Settings.SizeIndex
    else
      Dlg.FSizeComboBox.ItemIndex := 1;

    ClampedOpacity := Settings.Opacity;
    if ClampedOpacity < 10 then ClampedOpacity := 10;
    if ClampedOpacity > 100 then ClampedOpacity := 100;
    Dlg.FOpacityTrackBar.Position := ClampedOpacity;
    Dlg.FOpacityValueLabel.Caption := IntToStr(ClampedOpacity) + '%';
    Dlg.UpdatePositionVisibility;

    if Dlg.ShowModal = mrOk then
    begin
      Settings.StyleIndex  := Dlg.FStyleComboBox.ItemIndex;
      Settings.PosIndex    := Dlg.FPosComboBox.ItemIndex;
      Settings.BarPosIndex := Dlg.FBarPosComboBox.ItemIndex;
      Settings.SizeIndex   := Dlg.FSizeComboBox.ItemIndex;
      Settings.Opacity     := Dlg.FOpacityTrackBar.Position;
      Result := True;
    end;
  finally
    Dlg.Free;
  end;
end;

{ TMakoOverlayDialog }

constructor TMakoOverlayDialog.CreateNew(AOwner: TComponent; Dummy: Integer);
const
  COL_W = 190;
  LEFT_X = 24;
  RIGHT_X = 226;
var
  IsLight: Boolean;
  BgCol, PanelBg, TextCol, AccentCol: TColor;
  Y: Integer;
begin
  inherited CreateNew(AOwner, Dummy);

  IsLight := (CurrentTheme = tmLight);
  if IsLight then
  begin
    BgCol     := LightBackgroundColor;
    PanelBg   := LighterBackgroundColor;
    TextCol   := LightTextColor;
    AccentCol := $00D47800;
  end
  else
  begin
    BgCol     := CLR_BG_DARK;
    PanelBg   := CLR_PANEL_DARK;
    TextCol   := CLR_TEXT_DARK;
    AccentCol := $00F4A942;
  end;

  BorderStyle    := bsNone;
  Position       := poOwnerFormCenter;
  Width          := FORM_W;
  Height         := FORM_H;
  Color          := BgCol;
  KeyPreview     := True;
  OnKeyDown      := @FormKeyDown;
  OnPaint        := @FormPaint;
  DoubleBuffered := True;

  // Header panel
  FHeaderPanel := TPanel.Create(Self);
  FHeaderPanel.Parent           := Self;
  FHeaderPanel.SetBounds(0, 0, FORM_W, 42);
  FHeaderPanel.BevelOuter       := bvNone;
  FHeaderPanel.BevelInner       := bvNone;
  FHeaderPanel.ParentBackground := False;
  FHeaderPanel.Color            := PanelBg;
  FHeaderPanel.OnMouseDown      := @HeaderMouseDown;
  FHeaderPanel.OnMouseMove      := @HeaderMouseMove;
  FHeaderPanel.OnMouseUp        := @HeaderMouseUp;

  FTitleLabel := TLabel.Create(Self);
  FTitleLabel.Parent      := FHeaderPanel;
  FTitleLabel.SetBounds(16, 12, FORM_W - 60, 20);
  FTitleLabel.Caption     := '⚙ MAKO Overlay Settings';
  FTitleLabel.Font.Style  := [fsBold];
  FTitleLabel.Font.Size   := 10;
  FTitleLabel.Font.Color  := TextCol;
  FTitleLabel.OnMouseDown := @HeaderMouseDown;
  FTitleLabel.OnMouseMove := @HeaderMouseMove;
  FTitleLabel.OnMouseUp   := @HeaderMouseUp;

  FCloseBtn := TBitBtn.Create(Self);
  FCloseBtn.Parent     := FHeaderPanel;
  FCloseBtn.SetBounds(FORM_W - 36, 8, 26, 26);
  FCloseBtn.Caption    := '✕';
  FCloseBtn.Font.Size  := 9;
  FCloseBtn.Font.Style := [fsBold];
  FCloseBtn.Cursor     := crHandPoint;
  FCloseBtn.OnClick    := @CloseClick;
  if IsLight then
    StyleBitBtnTheme(FCloseBtn, LightTextColor, PanelBg)
  else
    StyleBitBtnTheme(FCloseBtn, clWhite, PanelBg);

  // Footer panel
  FFooterPanel := TPanel.Create(Self);
  FFooterPanel.Parent           := Self;
  FFooterPanel.SetBounds(0, FORM_H - 50, FORM_W, 50);
  FFooterPanel.BevelOuter       := bvNone;
  FFooterPanel.BevelInner       := bvNone;
  FFooterPanel.ParentBackground := False;
  FFooterPanel.Color            := PanelBg;

  FSaveBtn := TBitBtn.Create(Self);
  FSaveBtn.Parent  := FFooterPanel;
  FSaveBtn.SetBounds(FORM_W - 190, 10, 85, 30);
  FSaveBtn.Caption := 'Save';
  FSaveBtn.Cursor  := crHandPoint;
  FSaveBtn.OnClick := @SaveClick;
  if IsLight then
    StyleBitBtnTheme(FSaveBtn, LightTextColor, PanelBg)
  else
    StyleBitBtnTheme(FSaveBtn, clWhite, PanelBg);

  FCancelBtn := TBitBtn.Create(Self);
  FCancelBtn.Parent  := FFooterPanel;
  FCancelBtn.SetBounds(FORM_W - 95, 10, 85, 30);
  FCancelBtn.Caption := 'Cancel';
  FCancelBtn.Cursor  := crHandPoint;
  FCancelBtn.OnClick := @CloseClick;
  if IsLight then
    StyleBitBtnTheme(FCancelBtn, LightTextColor, PanelBg)
  else
    StyleBitBtnTheme(FCancelBtn, clWhite, PanelBg);

  // Content panel
  FContentPanel := TPanel.Create(Self);
  FContentPanel.Parent           := Self;
  FContentPanel.SetBounds(0, 42, FORM_W, FORM_H - 42 - 50);
  FContentPanel.BevelOuter       := bvNone;
  FContentPanel.BevelInner       := bvNone;
  FContentPanel.ParentBackground := False;
  FContentPanel.Color            := BgCol;

  // Row 1: Style & Position
  Y := 16;

  FStyleLabel := TLabel.Create(Self);
  FStyleLabel.Parent     := FContentPanel;
  FStyleLabel.SetBounds(LEFT_X, Y, COL_W, 16);
  FStyleLabel.Caption    := 'Style';
  FStyleLabel.Font.Style := [fsBold];
  FStyleLabel.Font.Color := TextCol;

  FStyleComboBox := TComboBox.Create(Self);
  FStyleComboBox.Parent   := FContentPanel;
  FStyleComboBox.Style    := csDropDownList;
  FStyleComboBox.Items.Add('Rectangle');
  FStyleComboBox.Items.Add('Horizontal Bar');
  FStyleComboBox.Items.Add('FPS Only');
  FStyleComboBox.ItemIndex := 0;
  FStyleComboBox.Hint     := HINT_MAKO_OVERLAY_STYLE;
  FStyleComboBox.ShowHint := True;
  FStyleComboBox.OnChange := @StyleComboChange;
  FStyleComboBox.SetBounds(LEFT_X, Y + 22, COL_W, 26);
  StyleInputControl(FStyleComboBox);

  FPosLabel := TLabel.Create(Self);
  FPosLabel.Parent     := FContentPanel;
  FPosLabel.SetBounds(RIGHT_X, Y, COL_W, 16);
  FPosLabel.Caption    := 'Position';
  FPosLabel.Font.Style := [fsBold];
  FPosLabel.Font.Color := TextCol;

  FPosComboBox := TComboBox.Create(Self);
  FPosComboBox.Parent   := FContentPanel;
  FPosComboBox.Style    := csDropDownList;
  FPosComboBox.Items.Add('top-left');
  FPosComboBox.Items.Add('top-center');
  FPosComboBox.Items.Add('top-right');
  FPosComboBox.Items.Add('center');
  FPosComboBox.Items.Add('bottom-left');
  FPosComboBox.Items.Add('bottom-center');
  FPosComboBox.Items.Add('bottom-right');
  FPosComboBox.ItemIndex := 0;
  FPosComboBox.Hint     := HINT_MAKO_OVERLAY_POS;
  FPosComboBox.ShowHint := True;
  FPosComboBox.SetBounds(RIGHT_X, Y + 22, COL_W, 26);
  StyleInputControl(FPosComboBox);

  FBarPosComboBox := TComboBox.Create(Self);
  FBarPosComboBox.Parent   := FContentPanel;
  FBarPosComboBox.Style    := csDropDownList;
  FBarPosComboBox.Items.Add('top');
  FBarPosComboBox.Items.Add('bottom');
  FBarPosComboBox.ItemIndex := 0;
  FBarPosComboBox.Hint     := HINT_MAKO_OVERLAY_POS;
  FBarPosComboBox.ShowHint := True;
  FBarPosComboBox.Visible  := False;
  FBarPosComboBox.SetBounds(RIGHT_X, Y + 22, COL_W, 26);
  StyleInputControl(FBarPosComboBox);

  // Row 2: Size & Opacity
  Y := 82;

  FSizeLabel := TLabel.Create(Self);
  FSizeLabel.Parent     := FContentPanel;
  FSizeLabel.SetBounds(LEFT_X, Y, COL_W, 16);
  FSizeLabel.Caption    := 'Size';
  FSizeLabel.Font.Style := [fsBold];
  FSizeLabel.Font.Color := TextCol;

  FSizeComboBox := TComboBox.Create(Self);
  FSizeComboBox.Parent   := FContentPanel;
  FSizeComboBox.Style    := csDropDownList;
  FSizeComboBox.Items.Add('Small');
  FSizeComboBox.Items.Add('Medium');
  FSizeComboBox.Items.Add('Large');
  FSizeComboBox.ItemIndex := 1;
  FSizeComboBox.Hint     := HINT_MAKO_OVERLAY_SIZE;
  FSizeComboBox.ShowHint := True;
  FSizeComboBox.SetBounds(LEFT_X, Y + 22, COL_W, 26);
  StyleInputControl(FSizeComboBox);

  FOpacityLabel := TLabel.Create(Self);
  FOpacityLabel.Parent     := FContentPanel;
  FOpacityLabel.SetBounds(RIGHT_X, Y, COL_W - 50, 16);
  FOpacityLabel.Caption    := 'Opacity';
  FOpacityLabel.Font.Style := [fsBold];
  FOpacityLabel.Font.Color := TextCol;

  FOpacityValueLabel := TLabel.Create(Self);
  FOpacityValueLabel.Parent     := FContentPanel;
  FOpacityValueLabel.Alignment  := taRightJustify;
  FOpacityValueLabel.AutoSize   := False;
  FOpacityValueLabel.SetBounds(RIGHT_X + COL_W - 48, Y, 48, 16);
  FOpacityValueLabel.Caption    := '100%';
  FOpacityValueLabel.Font.Style := [fsBold];
  FOpacityValueLabel.Font.Color := AccentCol;

  FOpacityTrackBar := TTrackBar.Create(Self);
  FOpacityTrackBar.Parent    := FContentPanel;
  FOpacityTrackBar.Min       := 10;
  FOpacityTrackBar.Max       := 100;
  FOpacityTrackBar.Position  := 100;
  FOpacityTrackBar.PageSize  := 10;
  FOpacityTrackBar.TickStyle := tsNone;
  FOpacityTrackBar.Hint      := HINT_MAKO_OVERLAY_OPACITY;
  FOpacityTrackBar.ShowHint  := True;
  FOpacityTrackBar.OnChange  := @OpacityTrackBarChange;
  FOpacityTrackBar.SetBounds(RIGHT_X, Y + 22, COL_W, 26);
end;

procedure TMakoOverlayDialog.UpdatePositionVisibility;
var
  IsBar: Boolean;
begin
  IsBar := Assigned(FStyleComboBox) and (FStyleComboBox.ItemIndex = 1);
  if Assigned(FPosComboBox) then
    FPosComboBox.Visible := not IsBar;
  if Assigned(FBarPosComboBox) then
    FBarPosComboBox.Visible := IsBar;
end;

procedure TMakoOverlayDialog.StyleComboChange(Sender: TObject);
begin
  UpdatePositionVisibility;
end;

procedure TMakoOverlayDialog.OpacityTrackBarChange(Sender: TObject);
begin
  if Assigned(FOpacityValueLabel) and Assigned(FOpacityTrackBar) then
    FOpacityValueLabel.Caption := IntToStr(FOpacityTrackBar.Position) + '%';
end;

procedure TMakoOverlayDialog.HeaderMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
  begin
    FDragging  := True;
    FDragStart := Point(X, Y);
  end;
end;

procedure TMakoOverlayDialog.HeaderMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if FDragging then
  begin
    Left := Left + (X - FDragStart.X);
    Top  := Top  + (Y - FDragStart.Y);
  end;
end;

procedure TMakoOverlayDialog.HeaderMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  FDragging := False;
end;

procedure TMakoOverlayDialog.CloseClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

procedure TMakoOverlayDialog.SaveClick(Sender: TObject);
begin
  ModalResult := mrOk;
end;

procedure TMakoOverlayDialog.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
  begin
    Key := 0;
    ModalResult := mrCancel;
  end;
end;

procedure TMakoOverlayDialog.FormPaint(Sender: TObject);
begin
  Canvas.Brush.Color := Color;
  Canvas.Brush.Style := bsSolid;
  Canvas.Pen.Style   := psSolid;
  if CurrentTheme = tmLight then
    Canvas.Pen.Color := clSilver
  else
    Canvas.Pen.Color := CLR_BORDER;
  Canvas.Rectangle(ClientRect);
end;

end.
