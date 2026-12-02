unit mako_spatial_dialog;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, ExtCtrls, StdCtrls,
  ComCtrls, Buttons, LCLType, LCLIntf, themeunit, toggle_switch;

type
  TMakoSpatialSettings = record
    MethodIndex: Integer;     // 0=Disabled, 1=LS1 Quality, 2=LS1 Performance, 3=MAKO Scaler, 4=Native
    FactorPos: Integer;       // 100..200 (1.00x .. 2.00x)
    SharpnessPos: Integer;    // 0..100 (0.00 .. 1.00)
    Supersampling: Boolean;   // Quality Supersampling
  end;

  { TMakoSpatialDialog }
  TMakoSpatialDialog = class(TForm)
  private
    FHeaderPanel: TPanel;
    FTitleLabel: TLabel;
    FCloseBtn: TBitBtn;
    FContentPanel: TPanel;
    FFooterPanel: TPanel;
    FSaveBtn: TBitBtn;
    FCancelBtn: TBitBtn;

    FMethodLabel: TLabel;
    FMethodComboBox: TComboBox;
    FFactorLabel: TLabel;
    FFactorValueLabel: TLabel;
    FFactorTrackBar: TTrackBar;
    FSharpnessLabel: TLabel;
    FSharpnessValueLabel: TLabel;
    FSharpnessTrackBar: TTrackBar;
    FSupersamplingCheckBox: TCheckBox;
    FSupersamplingToggle: TToggleSwitch;

    FDragging: Boolean;
    FDragStart: TPoint;

    procedure HeaderMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure HeaderMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure HeaderMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure CloseClick(Sender: TObject);
    procedure SaveClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormPaint(Sender: TObject);
    procedure MethodComboChange(Sender: TObject);
    procedure FactorTrackBarChange(Sender: TObject);
    procedure SharpnessTrackBarChange(Sender: TObject);
    procedure UpdateFactorLabel;
    procedure UpdateSharpnessLabel;
  public
    constructor CreateNew(AOwner: TComponent; Dummy: Integer = 0); override;
    procedure UpdateControlsState;
    property MethodComboBox: TComboBox read FMethodComboBox;
    property FactorTrackBar: TTrackBar read FFactorTrackBar;
    property FactorValueLabel: TLabel read FFactorValueLabel;
    property SharpnessTrackBar: TTrackBar read FSharpnessTrackBar;
    property SharpnessValueLabel: TLabel read FSharpnessValueLabel;
    property SupersamplingCheckBox: TCheckBox read FSupersamplingCheckBox;
    property SupersamplingToggle: TToggleSwitch read FSupersamplingToggle;
  end;

function ShowMakoSpatialDialog(AOwner: TComponent; var Settings: TMakoSpatialSettings): Boolean;

implementation

const
  FORM_W = 440;
  FORM_H = 310;
  CLR_BG_DARK    = $00281A16; // RGB(22, 26, 40)
  CLR_PANEL_DARK = $002E2620; // RGB(32, 38, 46)
  CLR_TEXT_DARK  = $00D4CDC7;
  CLR_BORDER     = $004A3E32; // RGB(50, 62, 74)

function ShowMakoSpatialDialog(AOwner: TComponent; var Settings: TMakoSpatialSettings): Boolean;
var
  Dlg: TMakoSpatialDialog;
  ClampedFactor, ClampedSharpness: Integer;
begin
  Result := False;
  Dlg := TMakoSpatialDialog.CreateNew(AOwner);
  try
    if (Settings.MethodIndex >= 0) and (Settings.MethodIndex < Dlg.FMethodComboBox.Items.Count) then
      Dlg.FMethodComboBox.ItemIndex := Settings.MethodIndex
    else
      Dlg.FMethodComboBox.ItemIndex := 0;

    ClampedFactor := Settings.FactorPos;
    if ClampedFactor < 100 then ClampedFactor := 100;
    if ClampedFactor > 200 then ClampedFactor := 200;
    Dlg.FFactorTrackBar.Position := ClampedFactor;
    Dlg.UpdateFactorLabel;

    ClampedSharpness := Settings.SharpnessPos;
    if ClampedSharpness < 0 then ClampedSharpness := 0;
    if ClampedSharpness > 100 then ClampedSharpness := 100;
    Dlg.FSharpnessTrackBar.Position := ClampedSharpness;
    Dlg.UpdateSharpnessLabel;

    Dlg.FSupersamplingCheckBox.Checked := Settings.Supersampling;
    Dlg.FSupersamplingToggle.SyncFromLinked;
    Dlg.UpdateControlsState;

    if Dlg.ShowModal = mrOk then
    begin
      Settings.MethodIndex   := Dlg.FMethodComboBox.ItemIndex;
      Settings.FactorPos     := Dlg.FFactorTrackBar.Position;
      Settings.SharpnessPos  := Dlg.FSharpnessTrackBar.Position;
      Settings.Supersampling := Dlg.FSupersamplingCheckBox.Checked;
      Result := True;
    end;
  finally
    Dlg.Free;
  end;
end;

{ TMakoSpatialDialog }

constructor TMakoSpatialDialog.CreateNew(AOwner: TComponent; Dummy: Integer);
const
  LEFT_X  = 24;
  INNER_W = FORM_W - 48; // 392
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
  FTitleLabel.Caption     := '⚙ Spatial Upscaling';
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

  // Row 1: Scaling Method
  Y := 16;

  FMethodLabel := TLabel.Create(Self);
  FMethodLabel.Parent     := FContentPanel;
  FMethodLabel.SetBounds(LEFT_X, Y, INNER_W, 16);
  FMethodLabel.Caption    := 'Scaling Method';
  FMethodLabel.Font.Style := [fsBold];
  FMethodLabel.Font.Color := TextCol;

  FMethodComboBox := TComboBox.Create(Self);
  FMethodComboBox.Parent   := FContentPanel;
  FMethodComboBox.Style    := csDropDownList;
  FMethodComboBox.Items.Add('Disabled (No Upscaling)');
  FMethodComboBox.Items.Add('LS1 Quality (AI)');
  FMethodComboBox.Items.Add('LS1 Performance (AI)');
  FMethodComboBox.Items.Add('MAKO Scaler (Fast)');
  FMethodComboBox.Items.Add('Native (Pass-through)');
  FMethodComboBox.ItemIndex := 0;
  FMethodComboBox.Hint     := 'Upscaling algorithm (LS1 requires Lossless.dll)';
  FMethodComboBox.ShowHint := True;
  FMethodComboBox.OnChange := @MethodComboChange;
  FMethodComboBox.SetBounds(LEFT_X, Y + 20, INNER_W, 26);
  StyleInputControl(FMethodComboBox);

  // Row 2: Scaling Factor
  Y := 74;

  FFactorLabel := TLabel.Create(Self);
  FFactorLabel.Parent     := FContentPanel;
  FFactorLabel.SetBounds(LEFT_X, Y, INNER_W - 60, 16);
  FFactorLabel.Caption    := 'Scaling Factor';
  FFactorLabel.Font.Style := [fsBold];
  FFactorLabel.Font.Color := TextCol;

  FFactorValueLabel := TLabel.Create(Self);
  FFactorValueLabel.Parent     := FContentPanel;
  FFactorValueLabel.Alignment  := taRightJustify;
  FFactorValueLabel.AutoSize   := False;
  FFactorValueLabel.SetBounds(LEFT_X + INNER_W - 56, Y, 56, 16);
  FFactorValueLabel.Caption    := '1.50x';
  FFactorValueLabel.Font.Style := [fsBold];
  FFactorValueLabel.Font.Color := AccentCol;

  FFactorTrackBar := TTrackBar.Create(Self);
  FFactorTrackBar.Parent    := FContentPanel;
  FFactorTrackBar.Min       := 100;
  FFactorTrackBar.Max       := 200;
  FFactorTrackBar.Position  := 150;
  FFactorTrackBar.PageSize  := 10;
  FFactorTrackBar.TickStyle := tsNone;
  FFactorTrackBar.Hint      := 'Resolution scale factor: 1.00x to 2.00x';
  FFactorTrackBar.ShowHint  := True;
  FFactorTrackBar.OnChange  := @FactorTrackBarChange;
  FFactorTrackBar.SetBounds(LEFT_X, Y + 20, INNER_W, 26);

  // Row 3: Sharpness
  Y := 130;

  FSharpnessLabel := TLabel.Create(Self);
  FSharpnessLabel.Parent     := FContentPanel;
  FSharpnessLabel.SetBounds(LEFT_X, Y, INNER_W - 60, 16);
  FSharpnessLabel.Caption    := 'Sharpness';
  FSharpnessLabel.Font.Style := [fsBold];
  FSharpnessLabel.Font.Color := TextCol;

  FSharpnessValueLabel := TLabel.Create(Self);
  FSharpnessValueLabel.Parent     := FContentPanel;
  FSharpnessValueLabel.Alignment  := taRightJustify;
  FSharpnessValueLabel.AutoSize   := False;
  FSharpnessValueLabel.SetBounds(LEFT_X + INNER_W - 56, Y, 56, 16);
  FSharpnessValueLabel.Caption    := '0.80';
  FSharpnessValueLabel.Font.Style := [fsBold];
  FSharpnessValueLabel.Font.Color := AccentCol;

  FSharpnessTrackBar := TTrackBar.Create(Self);
  FSharpnessTrackBar.Parent    := FContentPanel;
  FSharpnessTrackBar.Min       := 0;
  FSharpnessTrackBar.Max       := 100;
  FSharpnessTrackBar.Position  := 80;
  FSharpnessTrackBar.PageSize  := 10;
  FSharpnessTrackBar.TickStyle := tsNone;
  FSharpnessTrackBar.Hint      := 'Post-upscale sharpening amount (0.00 to 1.00)';
  FSharpnessTrackBar.ShowHint  := True;
  FSharpnessTrackBar.OnChange  := @SharpnessTrackBarChange;
  FSharpnessTrackBar.SetBounds(LEFT_X, Y + 20, INNER_W, 26);

  // Row 4: Quality Supersampling
  Y := 186;

  FSupersamplingCheckBox := TCheckBox.Create(Self);
  FSupersamplingCheckBox.Parent      := FContentPanel;
  FSupersamplingCheckBox.ParentColor := True;
  FSupersamplingCheckBox.Caption     := 'Quality Supersampling';
  FSupersamplingCheckBox.Hint        := 'Enhance edge anti-aliasing during upscaling';
  FSupersamplingCheckBox.ShowHint    := True;
  FSupersamplingCheckBox.Visible     := False;

  FSupersamplingToggle := TToggleSwitch.Create(Self);
  FSupersamplingToggle.Parent := FContentPanel;
  FSupersamplingToggle.LinkToCheckBox(FSupersamplingCheckBox);
  FSupersamplingToggle.SetBounds(LEFT_X, Y, INNER_W, 24);
  FSupersamplingToggle.Font.Color := TextCol;

  UpdateControlsState;
end;

procedure TMakoSpatialDialog.UpdateFactorLabel;
begin
  if Assigned(FFactorValueLabel) and Assigned(FFactorTrackBar) then
    FFactorValueLabel.Caption := StringReplace(FormatFloat('0.00', FFactorTrackBar.Position / 100.0), ',', '.', [rfReplaceAll]) + 'x';
end;

procedure TMakoSpatialDialog.UpdateSharpnessLabel;
begin
  if Assigned(FSharpnessValueLabel) and Assigned(FSharpnessTrackBar) then
    FSharpnessValueLabel.Caption := StringReplace(FormatFloat('0.00', FSharpnessTrackBar.Position / 100.0), ',', '.', [rfReplaceAll]);
end;

procedure TMakoSpatialDialog.UpdateControlsState;
var
  IsActive: Boolean;
begin
  IsActive := Assigned(FMethodComboBox) and (FMethodComboBox.ItemIndex > 0);
  if Assigned(FFactorLabel) then FFactorLabel.Enabled := IsActive;
  if Assigned(FFactorTrackBar) then FFactorTrackBar.Enabled := IsActive;
  if Assigned(FFactorValueLabel) then FFactorValueLabel.Enabled := IsActive;
  if Assigned(FSharpnessLabel) then FSharpnessLabel.Enabled := IsActive;
  if Assigned(FSharpnessTrackBar) then FSharpnessTrackBar.Enabled := IsActive;
  if Assigned(FSharpnessValueLabel) then FSharpnessValueLabel.Enabled := IsActive;
  if Assigned(FSupersamplingCheckBox) then FSupersamplingCheckBox.Enabled := IsActive;
  if Assigned(FSupersamplingToggle) then
  begin
    FSupersamplingToggle.Enabled := IsActive;
    FSupersamplingToggle.SyncFromLinked;
  end;
end;

procedure TMakoSpatialDialog.MethodComboChange(Sender: TObject);
begin
  UpdateControlsState;
end;

procedure TMakoSpatialDialog.FactorTrackBarChange(Sender: TObject);
begin
  UpdateFactorLabel;
end;

procedure TMakoSpatialDialog.SharpnessTrackBarChange(Sender: TObject);
begin
  UpdateSharpnessLabel;
end;

procedure TMakoSpatialDialog.HeaderMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
  begin
    FDragging  := True;
    FDragStart := Point(X, Y);
  end;
end;

procedure TMakoSpatialDialog.HeaderMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if FDragging then
  begin
    Left := Left + (X - FDragStart.X);
    Top  := Top  + (Y - FDragStart.Y);
  end;
end;

procedure TMakoSpatialDialog.HeaderMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  FDragging := False;
end;

procedure TMakoSpatialDialog.CloseClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

procedure TMakoSpatialDialog.SaveClick(Sender: TObject);
begin
  ModalResult := mrOk;
end;

procedure TMakoSpatialDialog.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
  begin
    Key := 0;
    ModalResult := mrCancel;
  end
  else if Key = VK_RETURN then
  begin
    Key := 0;
    ModalResult := mrOk;
  end;
end;

procedure TMakoSpatialDialog.FormPaint(Sender: TObject);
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
