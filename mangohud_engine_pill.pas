unit mangohud_engine_pill;

{$mode objfpc}{$H+}

// ---------------------------------------------------------------------------
//  TMangoHudEnginePill — compact segmented pill in the top-right header of
//  goverlayPanel (positioned to the left of TGameProfilePill) for switching
//  GOverlay globally between MangoHud Next (YAML) and Classic (MangoHud.conf).
// ---------------------------------------------------------------------------

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, ExtCtrls, Math,
  LCLIntf, LCLType, configmanager;

type
  TMangoHudEngineSegment = (esegNone, esegNext, esegClassic);

  { TMangoHudEnginePill }
  TMangoHudEnginePill = class(TObject)
  private
    FParent:        TWinControl;
    FPanel:         TPanel;
    FPaintBox:      TPaintBox;
    FEngine:        TMangoHudEngine;
    FHoveredSeg:    TMangoHudEngineSegment;
    FPressedSeg:    TMangoHudEngineSegment;
    FNextRect:      TRect;
    FClassicRect:   TRect;
    FLastAnchor:    TControl;
    FOnSelectEngine: TNotifyEvent;

    function  GetVisible: Boolean;
    procedure SetVisible(AValue: Boolean);
    function  GetSegmentAt(AX, AY: Integer): TMangoHudEngineSegment;
    procedure LayoutSegments;
    procedure UpdateHintAndCursor;

    procedure PillPaint(Sender: TObject);
    procedure PillMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure PillMouseLeave(Sender: TObject);
    procedure PillMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure PillMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure PillClick(Sender: TObject);

  public
    constructor Create(AParent: TWinControl);
    destructor  Destroy; override;

    procedure SetEngine(AEngine: TMangoHudEngine; ATriggerCallback: Boolean = False);
    procedure RefreshTheme;
    procedure Reposition(AAnchorLeftOfControl: TControl = nil);
    procedure BringToFront;

    // Deterministic test helpers
    procedure PerformNextClick;
    procedure PerformClassicClick;

    property Visible:        Boolean                read GetVisible write SetVisible;
    property Engine:         TMangoHudEngine        read FEngine;
    property ContainerPanel: TPanel                 read FPanel;
    property OnSelectEngine: TNotifyEvent           read FOnSelectEngine write FOnSelectEngine;
  end;

implementation

uses
  {$IFDEF LCLqt6}
  qt6,
  qtobjects,
  {$ELSE}
  qt5,
  {$ENDIF}
  qtwidgets,
  themeunit;

const
  PILL_WIDTH      = 136;
  PILL_HEIGHT     = 28;
  PILL_TOP        = 2;
  PILL_RIGHT      = 10;
  PILL_GAP        = 8;
  CORNER_DIAM     = 12; // 6px radius
  SEG_CORNER_DIAM = 8;  // 4px radius
  INNER_PAD       = 2;
  SEG_GAP         = 2;
  NEXT_SEG_W      = 62;

{ TMangoHudEnginePill }

constructor TMangoHudEnginePill.Create(AParent: TWinControl);
var
  SS: WideString;
begin
  inherited Create;
  FParent     := AParent;
  FEngine     := mheClassic;
  FHoveredSeg := esegNone;
  FPressedSeg := esegNone;
  FLastAnchor := nil;

  FPanel                  := TPanel.Create(AParent);
  FPanel.Parent           := AParent;
  FPanel.BevelOuter       := bvNone;
  FPanel.BevelInner       := bvNone;
  FPanel.BorderStyle      := bsNone;
  FPanel.ParentBackground := False;
  FPanel.Tag              := 9999; // Protect from DoApplyTheme clobbering
  FPanel.Width            := PILL_WIDTH;
  FPanel.Height           := PILL_HEIGHT;
  FPanel.Top              := PILL_TOP;
  FPanel.Anchors          := [akTop, akRight];
  FPanel.Visible          := False;
  FPanel.ShowHint         := True;

  if FPanel.HandleAllocated then
  begin
    SS := 'background: transparent; border: none;';
    QWidget_setStyleSheet(TQtWidget(FPanel.Handle).Widget, @SS);
  end;

  FPaintBox              := TPaintBox.Create(FPanel);
  FPaintBox.Parent       := FPanel;
  FPaintBox.Align        := alClient;
  FPaintBox.ShowHint     := True;
  FPaintBox.OnPaint      := @PillPaint;
  FPaintBox.OnMouseMove  := @PillMouseMove;
  FPaintBox.OnMouseLeave := @PillMouseLeave;
  FPaintBox.OnMouseDown  := @PillMouseDown;
  FPaintBox.OnMouseUp    := @PillMouseUp;
  FPaintBox.OnClick      := @PillClick;

  LayoutSegments;
  RefreshTheme;
  Reposition(nil);
  UpdateHintAndCursor;
end;

destructor TMangoHudEnginePill.Destroy;
begin
  if Assigned(FPanel) then
    FPanel.Visible := False;
  inherited;
end;

procedure TMangoHudEnginePill.LayoutSegments;
var
  RightEnd: Integer;
begin
  FNextRect := Rect(
    INNER_PAD,
    INNER_PAD,
    INNER_PAD + NEXT_SEG_W,
    PILL_HEIGHT - INNER_PAD
  );
  RightEnd := PILL_WIDTH - INNER_PAD;
  FClassicRect := Rect(
    FNextRect.Right + SEG_GAP,
    INNER_PAD,
    RightEnd,
    PILL_HEIGHT - INNER_PAD
  );
end;

procedure TMangoHudEnginePill.Reposition(AAnchorLeftOfControl: TControl);
begin
  FLastAnchor := AAnchorLeftOfControl;
  if not Assigned(FPanel) or not Assigned(FParent) then Exit;
  FPanel.Top := PILL_TOP;
  if Assigned(AAnchorLeftOfControl) and AAnchorLeftOfControl.Visible then
    FPanel.Left := Max(8, AAnchorLeftOfControl.Left - FPanel.Width - PILL_GAP)
  else
    FPanel.Left := Max(8, FParent.ClientWidth - FPanel.Width - PILL_RIGHT);
end;

procedure TMangoHudEnginePill.BringToFront;
begin
  if Assigned(FPanel) then
    FPanel.BringToFront;
end;

function TMangoHudEnginePill.GetVisible: Boolean;
begin
  Result := Assigned(FPanel) and FPanel.Visible;
end;

procedure TMangoHudEnginePill.SetVisible(AValue: Boolean);
begin
  if not Assigned(FPanel) then Exit;
  FPanel.Visible := AValue;
  if AValue then
  begin
    Reposition(FLastAnchor);
    FPanel.BringToFront;
  end;
end;

procedure TMangoHudEnginePill.UpdateHintAndCursor;
var
  HintText: string;
  Clickable: Boolean;
begin
  if not Assigned(FPaintBox) then Exit;

  case FHoveredSeg of
    esegNext:
      begin
        Clickable := (FEngine <> mheNext);
        if Clickable then
          HintText := 'Switch to MangoHud Next (YAML config)'
        else
          HintText := 'MangoHud Next active (YAML config)';
      end;
    esegClassic:
      begin
        Clickable := (FEngine <> mheClassic);
        if Clickable then
          HintText := 'Switch to MangoHud Classic (legacy MangoHud.conf)'
        else
          HintText := 'MangoHud Classic active (legacy MangoHud.conf)';
      end;
  else
    begin
      Clickable := False;
      if FEngine = mheNext then
        HintText := 'MangoHud Next active (click Classic for legacy mode)'
      else
        HintText := 'MangoHud Classic active (click Next for YAML mode)';
    end;
  end;

  FPaintBox.Hint := HintText;
  if Assigned(FPanel) then
    FPanel.Hint := HintText;
  if Clickable then
    FPaintBox.Cursor := crHandPoint
  else
    FPaintBox.Cursor := crDefault;
end;

procedure TMangoHudEnginePill.SetEngine(AEngine: TMangoHudEngine; ATriggerCallback: Boolean);
var
  Changed: Boolean;
begin
  Changed := (FEngine <> AEngine);
  FEngine := AEngine;
  UpdateHintAndCursor;
  if Assigned(FPaintBox) then
    FPaintBox.Invalidate;
  if ATriggerCallback and Changed and Assigned(FOnSelectEngine) then
    FOnSelectEngine(Self);
end;

procedure TMangoHudEnginePill.RefreshTheme;
begin
  if Assigned(FPanel) then
  begin
    if CurrentTheme = tmLight then
      FPanel.Color := RGBToColor(245, 246, 248)
    else
      FPanel.Color := RGBToColor(22, 26, 40);
  end;
  if Assigned(FPaintBox) then
    FPaintBox.Invalidate;
end;

function TMangoHudEnginePill.GetSegmentAt(AX, AY: Integer): TMangoHudEngineSegment;
var
  Pt: TPoint;
begin
  Pt := Point(AX, AY);
  if PtInRect(FNextRect, Pt) then
    Result := esegNext
  else if PtInRect(FClassicRect, Pt) then
    Result := esegClassic
  else
    Result := esegNone;
end;

procedure TMangoHudEnginePill.PillPaint(Sender: TObject);
var
  PB: TPaintBox;
  IsLight: Boolean;
  BackdropCol, ContainerFill, ContainerBorder: TColor;
  NextFill, NextBorder, NextText: TColor;
  ClassicFill, ClassicBorder, ClassicText: TColor;
  InactiveText, HoverFill, HoverText: TColor;
  TextW, TextH, TextX, TextY: Integer;
begin
  PB := Sender as TPaintBox;
  IsLight := (CurrentTheme = tmLight);

  if IsLight then
  begin
    BackdropCol     := RGBToColor(245, 246, 248);
    ContainerFill   := RGBToColor(236, 239, 245);
    ContainerBorder := RGBToColor(204, 211, 224);
    NextFill        := RGBToColor(224, 242, 254);
    NextBorder      := RGBToColor(14, 165, 233);
    NextText        := RGBToColor(12, 74, 110);
    ClassicFill     := clWhite;
    ClassicBorder   := RGBToColor(184, 196, 216);
    ClassicText     := RGBToColor(26, 34, 51);
    InactiveText    := RGBToColor(100, 116, 139);
    HoverFill       := RGBToColor(223, 229, 240);
    HoverText       := RGBToColor(26, 34, 51);
  end
  else
  begin
    BackdropCol     := RGBToColor(22, 26, 40);
    ContainerFill   := RGBToColor(24, 30, 42);
    ContainerBorder := RGBToColor(46, 58, 80);
    NextFill        := RGBToColor(20, 62, 82);
    NextBorder      := RGBToColor(56, 189, 248);
    NextText        := RGBToColor(186, 230, 253);
    ClassicFill     := RGBToColor(37, 48, 72);
    ClassicBorder   := RGBToColor(61, 82, 122);
    ClassicText     := RGBToColor(226, 236, 255);
    InactiveText    := RGBToColor(130, 140, 165);
    HoverFill       := RGBToColor(42, 53, 72);
    HoverText       := clWhite;
  end;

  PB.Canvas.Brush.Color := BackdropCol;
  PB.Canvas.Brush.Style := bsSolid;
  PB.Canvas.Pen.Color   := BackdropCol;
  PB.Canvas.FillRect(Rect(0, 0, PB.Width, PB.Height));

  {$IFDEF LCLqt6}
  if PB.Canvas.Handle <> 0 then
    TQtDeviceContext(PB.Canvas.Handle).setRenderHint(QPainterAntialiasing, True);
  {$ENDIF}

  PB.Canvas.Brush.Color := ContainerFill;
  PB.Canvas.Brush.Style := bsSolid;
  PB.Canvas.Pen.Color   := ContainerBorder;
  PB.Canvas.Pen.Width   := 1;
  PB.Canvas.RoundRect(0, 0, PB.Width - 1, PB.Height - 1, CORNER_DIAM, CORNER_DIAM);

  PB.Canvas.Font.Name := 'Noto Sans';
  PB.Canvas.Font.Size := 8;

  // Next segment
  if FEngine = mheNext then
  begin
    PB.Canvas.Brush.Color := NextFill;
    PB.Canvas.Brush.Style := bsSolid;
    PB.Canvas.Pen.Color   := NextBorder;
    PB.Canvas.RoundRect(FNextRect.Left, FNextRect.Top, FNextRect.Right, FNextRect.Bottom,
      SEG_CORNER_DIAM, SEG_CORNER_DIAM);
    PB.Canvas.Font.Style := [fsBold];
    PB.Canvas.Font.Color := NextText;
  end
  else
  begin
    if (FHoveredSeg = esegNext) or (FPressedSeg = esegNext) then
    begin
      PB.Canvas.Brush.Color := HoverFill;
      PB.Canvas.Brush.Style := bsSolid;
      PB.Canvas.Pen.Color   := HoverFill;
      PB.Canvas.RoundRect(FNextRect.Left, FNextRect.Top, FNextRect.Right, FNextRect.Bottom,
        SEG_CORNER_DIAM, SEG_CORNER_DIAM);
      PB.Canvas.Font.Color := HoverText;
    end
    else
      PB.Canvas.Font.Color := InactiveText;
    PB.Canvas.Font.Style := [];
  end;

  PB.Canvas.Brush.Style := bsClear;
  TextW := PB.Canvas.TextWidth('Next');
  TextH := PB.Canvas.TextHeight('Next');
  TextX := FNextRect.Left + (FNextRect.Right - FNextRect.Left - TextW) div 2;
  TextY := FNextRect.Top + (FNextRect.Bottom - FNextRect.Top - TextH) div 2;
  PB.Canvas.TextOut(TextX, TextY, 'Next');

  // Classic segment
  if FEngine = mheClassic then
  begin
    PB.Canvas.Brush.Color := ClassicFill;
    PB.Canvas.Brush.Style := bsSolid;
    PB.Canvas.Pen.Color   := ClassicBorder;
    PB.Canvas.RoundRect(FClassicRect.Left, FClassicRect.Top, FClassicRect.Right, FClassicRect.Bottom,
      SEG_CORNER_DIAM, SEG_CORNER_DIAM);
    PB.Canvas.Font.Style := [fsBold];
    PB.Canvas.Font.Color := ClassicText;
  end
  else
  begin
    if (FHoveredSeg = esegClassic) or (FPressedSeg = esegClassic) then
    begin
      PB.Canvas.Brush.Color := HoverFill;
      PB.Canvas.Brush.Style := bsSolid;
      PB.Canvas.Pen.Color   := HoverFill;
      PB.Canvas.RoundRect(FClassicRect.Left, FClassicRect.Top, FClassicRect.Right, FClassicRect.Bottom,
        SEG_CORNER_DIAM, SEG_CORNER_DIAM);
      PB.Canvas.Font.Color := HoverText;
    end
    else
      PB.Canvas.Font.Color := InactiveText;
    PB.Canvas.Font.Style := [];
  end;

  PB.Canvas.Brush.Style := bsClear;
  TextW := PB.Canvas.TextWidth('Classic');
  TextH := PB.Canvas.TextHeight('Classic');
  TextX := FClassicRect.Left + (FClassicRect.Right - FClassicRect.Left - TextW) div 2;
  TextY := FClassicRect.Top + (FClassicRect.Bottom - FClassicRect.Top - TextH) div 2;
  PB.Canvas.TextOut(TextX, TextY, 'Classic');
end;

procedure TMangoHudEnginePill.PillMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  NewHover: TMangoHudEngineSegment;
begin
  NewHover := GetSegmentAt(X, Y);
  if NewHover <> FHoveredSeg then
  begin
    FHoveredSeg := NewHover;
    UpdateHintAndCursor;
    FPaintBox.Invalidate;
  end;
end;

procedure TMangoHudEnginePill.PillMouseLeave(Sender: TObject);
begin
  if (FHoveredSeg <> esegNone) or (FPressedSeg <> esegNone) then
  begin
    FHoveredSeg := esegNone;
    FPressedSeg := esegNone;
    UpdateHintAndCursor;
    FPaintBox.Invalidate;
  end;
end;

procedure TMangoHudEnginePill.PillMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button <> mbLeft then Exit;
  FPressedSeg := GetSegmentAt(X, Y);
  FPaintBox.Invalidate;
end;

procedure TMangoHudEnginePill.PillMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if FPressedSeg <> esegNone then
  begin
    FPressedSeg := esegNone;
    FPaintBox.Invalidate;
  end;
end;

procedure TMangoHudEnginePill.PillClick(Sender: TObject);
var
  Pt: TPoint;
  Seg: TMangoHudEngineSegment;
begin
  Pt := FPaintBox.ScreenToClient(Mouse.CursorPos);
  Seg := GetSegmentAt(Pt.X, Pt.Y);
  if (Seg = esegNext) and (FEngine <> mheNext) then
    PerformNextClick
  else if (Seg = esegClassic) and (FEngine <> mheClassic) then
    PerformClassicClick;
end;

procedure TMangoHudEnginePill.PerformNextClick;
begin
  if FEngine = mheNext then Exit;
  SetEngine(mheNext, True);
end;

procedure TMangoHudEnginePill.PerformClassicClick;
begin
  if FEngine = mheClassic then Exit;
  SetEngine(mheClassic, True);
end;

end.
