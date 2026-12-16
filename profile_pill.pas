unit profile_pill;

{$mode objfpc}{$H+}

// ---------------------------------------------------------------------------
//  TGameProfilePill — compact segmented pill in the top-right header of
//  goverlayPanel for switching between Global Settings and a game's Custom
//  Profile (1-click bidirectional switching with Dark/Light emerald theme).
// ---------------------------------------------------------------------------

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, ExtCtrls, Math,
  LCLIntf, LCLType;

type
  TGameProfilePillState = (psGlobal, psCustom, psPausedCustom);
  TGameProfileSegment = (segNone, segGlobal, segCustom);

  { TGameProfilePill }
  TGameProfilePill = class(TObject)
  private
    FParent:        TWinControl;
    FPanel:         TPanel;
    FPaintBox:      TPaintBox;
    FState:         TGameProfilePillState;
    FGameName:      string;
    FLockedToGlobal: Boolean;
    FLockedHint:    string;
    FHoveredSeg:    TGameProfileSegment;
    FPressedSeg:    TGameProfileSegment;
    FGlobalRect:    TRect;
    FCustomRect:    TRect;
    FOnSelectGlobal: TNotifyEvent;
    FOnSelectCustom: TNotifyEvent;

    function  GetVisible: Boolean;
    procedure SetVisible(AValue: Boolean);
    function  GetIsCustomActive: Boolean;
    function  GetIsPausedCustom: Boolean;
    function  GetSegmentAt(AX, AY: Integer): TGameProfileSegment;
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

    procedure UpdateState(AState: TGameProfilePillState; const AGameName: string);
    procedure SetLockedToGlobal(ALocked: Boolean; const AHint: string = '');
    procedure RefreshTheme;
    procedure Reposition;
    procedure BringToFront;

    // Deterministic test helpers
    procedure PerformGlobalClick;
    procedure PerformCustomClick;

    property Visible:        Boolean               read GetVisible write SetVisible;
    property State:          TGameProfilePillState read FState;
    property GameName:       string                read FGameName;
    property LockedToGlobal: Boolean               read FLockedToGlobal;
    property ContainerPanel: TPanel                read FPanel;
    property IsCustomActive: Boolean               read GetIsCustomActive;
    property IsPausedCustom: Boolean               read GetIsPausedCustom;
    property OnSelectGlobal: TNotifyEvent          read FOnSelectGlobal write FOnSelectGlobal;
    property OnSelectCustom: TNotifyEvent          read FOnSelectCustom write FOnSelectCustom;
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
  PILL_WIDTH      = 168;
  PILL_HEIGHT     = 28;
  PILL_TOP        = 2;
  PILL_RIGHT      = 10;
  CORNER_DIAM     = 12; // 6px radius
  SEG_CORNER_DIAM = 8;  // 4px radius
  INNER_PAD       = 2;
  SEG_GAP         = 2;
  GLOBAL_SEG_W    = 74;

{ TGameProfilePill }

constructor TGameProfilePill.Create(AParent: TWinControl);
var
  SS: WideString;
begin
  inherited Create;
  FParent     := AParent;
  FState      := psGlobal;
  FGameName   := '';
  FHoveredSeg := segNone;
  FPressedSeg := segNone;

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

  {$IFDEF LCLqt6}
  if not FPanel.HandleAllocated then
    FPanel.HandleNeeded;
  if FPanel.HandleAllocated then
  begin
    QWidget_setAttribute(TQtWidget(FPanel.Handle).Widget, QtWA_TranslucentBackground, True);
    QFrame_setFrameStyle(QFrameH(TQtWidget(FPanel.Handle).Widget), 0);
    SS := 'QFrame, QWidget { border: none; background: transparent; }';
    QWidget_setStyleSheet(TQtWidget(FPanel.Handle).Widget, @SS);
  end;
  {$ENDIF}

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
  Reposition;
  RefreshTheme;
end;

destructor TGameProfilePill.Destroy;
begin
  if Assigned(FPanel) then
    FPanel.Visible := False;
  inherited;
end;

procedure TGameProfilePill.LayoutSegments;
var
  RightEnd: Integer;
begin
  FGlobalRect := Rect(
    INNER_PAD,
    INNER_PAD,
    INNER_PAD + GLOBAL_SEG_W,
    PILL_HEIGHT - INNER_PAD
  );
  RightEnd := PILL_WIDTH - INNER_PAD;
  FCustomRect := Rect(
    FGlobalRect.Right + SEG_GAP,
    INNER_PAD,
    RightEnd,
    PILL_HEIGHT - INNER_PAD
  );
end;

procedure TGameProfilePill.Reposition;
begin
  if not Assigned(FPanel) or not Assigned(FParent) then Exit;
  FPanel.Top  := PILL_TOP;
  FPanel.Left := Max(8, FParent.ClientWidth - FPanel.Width - PILL_RIGHT);
end;

procedure TGameProfilePill.BringToFront;
begin
  if Assigned(FPanel) then
    FPanel.BringToFront;
end;

function TGameProfilePill.GetVisible: Boolean;
begin
  Result := Assigned(FPanel) and FPanel.Visible;
end;

procedure TGameProfilePill.SetVisible(AValue: Boolean);
begin
  if not Assigned(FPanel) then Exit;
  FPanel.Visible := AValue;
  if AValue then
  begin
    Reposition;
    FPanel.BringToFront;
  end;
end;

function TGameProfilePill.GetIsCustomActive: Boolean;
begin
  Result := FState = psCustom;
end;

function TGameProfilePill.GetIsPausedCustom: Boolean;
begin
  Result := FState = psPausedCustom;
end;

procedure TGameProfilePill.UpdateHintAndCursor;
var
  GameLabel, HintText: string;
  Clickable: Boolean;
begin
  if not Assigned(FPaintBox) then Exit;
  GameLabel := FGameName;
  if GameLabel = '' then
    GameLabel := 'this game';

  case FHoveredSeg of
    segGlobal:
      begin
        Clickable := (not FLockedToGlobal) and (FState = psCustom);
        if FLockedToGlobal then
          HintText := FLockedHint
        else if Clickable then
          HintText := 'Use global settings at launch (pauses custom profile)'
        else
          HintText := 'Using global settings';
      end;
    segCustom:
      begin
        Clickable := (not FLockedToGlobal) and (FState <> psCustom);
        if FLockedToGlobal then
          HintText := FLockedHint
        else if FState = psPausedCustom then
          HintText := 'Resume saved custom profile for ' + GameLabel
        else if FState = psGlobal then
          HintText := 'Create custom profile for ' + GameLabel
        else
          HintText := 'Using custom profile for ' + GameLabel;
      end;
  else
    begin
      Clickable := False;
      if FLockedToGlobal then
        HintText := FLockedHint
      else if FState = psCustom then
        HintText := 'Custom profile active for ' + GameLabel
      else if FState = psPausedCustom then
        HintText := 'Global settings active (saved custom profile paused for ' + GameLabel + ')'
      else
        HintText := 'Global settings active';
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

procedure TGameProfilePill.UpdateState(AState: TGameProfilePillState; const AGameName: string);
begin
  FState    := AState;
  FGameName := AGameName;
  UpdateHintAndCursor;
  if Assigned(FPaintBox) then
    FPaintBox.Invalidate;
end;

procedure TGameProfilePill.SetLockedToGlobal(ALocked: Boolean; const AHint: string);
begin
  FLockedToGlobal := ALocked;
  if AHint <> '' then
    FLockedHint := AHint
  else
    FLockedHint := 'MangoHud Next currently uses a single global configuration (~/.config/MangoHud/MangoHud.yml)';
  UpdateHintAndCursor;
  if Assigned(FPaintBox) then
    FPaintBox.Invalidate;
end;

procedure TGameProfilePill.RefreshTheme;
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

function TGameProfilePill.GetSegmentAt(AX, AY: Integer): TGameProfileSegment;
var
  Pt: TPoint;
begin
  Pt := Point(AX, AY);
  if PtInRect(FGlobalRect, Pt) then
    Result := segGlobal
  else if PtInRect(FCustomRect, Pt) then
    Result := segCustom
  else
    Result := segNone;
end;

procedure TGameProfilePill.PillPaint(Sender: TObject);
var
  PB: TPaintBox;
  IsLight: Boolean;
  BackdropCol, ContainerFill, ContainerBorder: TColor;
  GlobalFill, GlobalBorder, GlobalText: TColor;
  CustomFill, CustomBorder, CustomText, DotCol: TColor;
  InactiveText, HoverFill, HoverText: TColor;
  ShowDot: Boolean;
  TextW, TextH, TextX, TextY: Integer;
  DotSize, DotGap, TotalW, StartX, DotY: Integer;
begin
  PB := Sender as TPaintBox;
  IsLight := (CurrentTheme = tmLight);

  if IsLight then
  begin
    BackdropCol     := RGBToColor(245, 246, 248);
    ContainerFill   := RGBToColor(236, 239, 245);
    ContainerBorder := RGBToColor(204, 211, 224);
    GlobalFill      := clWhite;
    GlobalBorder    := RGBToColor(184, 196, 216);
    GlobalText      := RGBToColor(26, 34, 51);
    CustomFill      := RGBToColor(228, 246, 236);
    CustomBorder    := RGBToColor(39, 174, 96);
    CustomText      := RGBToColor(20, 90, 50);
    InactiveText    := RGBToColor(100, 116, 139);
    HoverFill       := RGBToColor(223, 229, 240);
    HoverText       := RGBToColor(26, 34, 51);
  end
  else
  begin
    BackdropCol     := RGBToColor(22, 26, 40);
    ContainerFill   := RGBToColor(24, 30, 42);
    ContainerBorder := RGBToColor(46, 58, 80);
    GlobalFill      := RGBToColor(37, 48, 72);
    GlobalBorder    := RGBToColor(61, 82, 122);
    GlobalText      := RGBToColor(226, 236, 255);
    CustomFill      := RGBToColor(24, 56, 43);
    CustomBorder    := RGBToColor(46, 204, 113);
    CustomText      := RGBToColor(184, 245, 212);
    InactiveText    := RGBToColor(130, 140, 165);
    HoverFill       := RGBToColor(42, 53, 72);
    HoverText       := clWhite;
  end;

  // 1. Fill corners with tab-bar backdrop color
  PB.Canvas.Brush.Color := BackdropCol;
  PB.Canvas.Brush.Style := bsSolid;
  PB.Canvas.Pen.Color   := BackdropCol;
  PB.Canvas.FillRect(Rect(0, 0, PB.Width, PB.Height));

  {$IFDEF LCLqt6}
  if PB.Canvas.Handle <> 0 then
    TQtDeviceContext(PB.Canvas.Handle).setRenderHint(QPainterAntialiasing, True);
  {$ENDIF}

  // 2. Outer pill container
  PB.Canvas.Brush.Color := ContainerFill;
  PB.Canvas.Brush.Style := bsSolid;
  PB.Canvas.Pen.Color   := ContainerBorder;
  PB.Canvas.Pen.Width   := 1;
  PB.Canvas.RoundRect(0, 0, PB.Width - 1, PB.Height - 1, CORNER_DIAM, CORNER_DIAM);

  PB.Canvas.Font.Name := 'Noto Sans';
  PB.Canvas.Font.Size := 8;

  // 3. Global segment
  if FLockedToGlobal or (FState <> psCustom) then
  begin
    PB.Canvas.Brush.Color := GlobalFill;
    PB.Canvas.Brush.Style := bsSolid;
    PB.Canvas.Pen.Color   := GlobalBorder;
    PB.Canvas.RoundRect(FGlobalRect.Left, FGlobalRect.Top, FGlobalRect.Right, FGlobalRect.Bottom,
      SEG_CORNER_DIAM, SEG_CORNER_DIAM);
    PB.Canvas.Font.Style := [fsBold];
    PB.Canvas.Font.Color := GlobalText;
  end
  else
  begin
    if (FHoveredSeg = segGlobal) or (FPressedSeg = segGlobal) then
    begin
      PB.Canvas.Brush.Color := HoverFill;
      PB.Canvas.Brush.Style := bsSolid;
      PB.Canvas.Pen.Color   := HoverFill;
      PB.Canvas.RoundRect(FGlobalRect.Left, FGlobalRect.Top, FGlobalRect.Right, FGlobalRect.Bottom,
        SEG_CORNER_DIAM, SEG_CORNER_DIAM);
      PB.Canvas.Font.Color := HoverText;
    end
    else
      PB.Canvas.Font.Color := InactiveText;
    PB.Canvas.Font.Style := [];
  end;

  PB.Canvas.Brush.Style := bsClear;
  TextW := PB.Canvas.TextWidth('Global');
  TextH := PB.Canvas.TextHeight('Global');
  TextX := FGlobalRect.Left + (FGlobalRect.Right - FGlobalRect.Left - TextW) div 2;
  TextY := FGlobalRect.Top + (FGlobalRect.Bottom - FGlobalRect.Top - TextH) div 2;
  PB.Canvas.TextOut(TextX, TextY, 'Global');

  // 4. Custom segment
  ShowDot := (not FLockedToGlobal) and ((FState = psCustom) or (FState = psPausedCustom));
  if (not FLockedToGlobal) and (FState = psCustom) then
  begin
    PB.Canvas.Brush.Color := CustomFill;
    PB.Canvas.Brush.Style := bsSolid;
    PB.Canvas.Pen.Color   := CustomBorder;
    PB.Canvas.RoundRect(FCustomRect.Left, FCustomRect.Top, FCustomRect.Right, FCustomRect.Bottom,
      SEG_CORNER_DIAM, SEG_CORNER_DIAM);
    PB.Canvas.Font.Style := [fsBold];
    PB.Canvas.Font.Color := CustomText;
    DotCol  := CustomBorder;
    DotSize := 6;
  end
  else
  begin
    if (not FLockedToGlobal) and ((FHoveredSeg = segCustom) or (FPressedSeg = segCustom)) then
    begin
      PB.Canvas.Brush.Color := HoverFill;
      PB.Canvas.Brush.Style := bsSolid;
      PB.Canvas.Pen.Color   := HoverFill;
      PB.Canvas.RoundRect(FCustomRect.Left, FCustomRect.Top, FCustomRect.Right, FCustomRect.Bottom,
        SEG_CORNER_DIAM, SEG_CORNER_DIAM);
      PB.Canvas.Font.Color := HoverText;
    end
    else
      PB.Canvas.Font.Color := InactiveText;
    PB.Canvas.Font.Style := [];
    if IsLight then
      DotCol := RGBToColor(217, 119, 6)
    else
      DotCol := RGBToColor(245, 158, 11);
    DotSize := 5;
  end;

  TextW := PB.Canvas.TextWidth('Custom');
  TextH := PB.Canvas.TextHeight('Custom');
  TextY := FCustomRect.Top + (FCustomRect.Bottom - FCustomRect.Top - TextH) div 2;

  if ShowDot then
  begin
    DotGap := 5;
    TotalW := DotSize + DotGap + TextW;
    StartX := FCustomRect.Left + (FCustomRect.Right - FCustomRect.Left - TotalW) div 2;
    DotY   := FCustomRect.Top + (FCustomRect.Bottom - FCustomRect.Top - DotSize) div 2;

    PB.Canvas.Brush.Color := DotCol;
    PB.Canvas.Brush.Style := bsSolid;
    PB.Canvas.Pen.Color   := DotCol;
    PB.Canvas.Ellipse(StartX, DotY, StartX + DotSize, DotY + DotSize);

    PB.Canvas.Brush.Style := bsClear;
    PB.Canvas.TextOut(StartX + DotSize + DotGap, TextY, 'Custom');
  end
  else
  begin
    PB.Canvas.Brush.Style := bsClear;
    TextX := FCustomRect.Left + (FCustomRect.Right - FCustomRect.Left - TextW) div 2;
    PB.Canvas.TextOut(TextX, TextY, 'Custom');
  end;
end;

procedure TGameProfilePill.PillMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  Seg: TGameProfileSegment;
begin
  Seg := GetSegmentAt(X, Y);
  if Seg <> FHoveredSeg then
  begin
    FHoveredSeg := Seg;
    UpdateHintAndCursor;
    if Assigned(FPaintBox) then
      FPaintBox.Invalidate;
  end;
end;

procedure TGameProfilePill.PillMouseLeave(Sender: TObject);
begin
  if (FHoveredSeg <> segNone) or (FPressedSeg <> segNone) then
  begin
    FHoveredSeg := segNone;
    FPressedSeg := segNone;
    UpdateHintAndCursor;
    if Assigned(FPaintBox) then
      FPaintBox.Invalidate;
  end;
end;

procedure TGameProfilePill.PillMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button <> mbLeft then Exit;
  FPressedSeg := GetSegmentAt(X, Y);
  if Assigned(FPaintBox) then
    FPaintBox.Invalidate;
end;

procedure TGameProfilePill.PillMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if FPressedSeg <> segNone then
  begin
    FPressedSeg := segNone;
    if Assigned(FPaintBox) then
      FPaintBox.Invalidate;
  end;
end;

procedure TGameProfilePill.PillClick(Sender: TObject);
var
  Pt: TPoint;
  Seg: TGameProfileSegment;
begin
  if not Assigned(FPaintBox) then Exit;
  Pt  := FPaintBox.ScreenToClient(Mouse.CursorPos);
  Seg := GetSegmentAt(Pt.X, Pt.Y);
  if Seg = segGlobal then
    PerformGlobalClick
  else if Seg = segCustom then
    PerformCustomClick;
end;

procedure TGameProfilePill.PerformGlobalClick;
begin
  if FLockedToGlobal then Exit;
  if (FState = psCustom) and Assigned(FOnSelectGlobal) then
    FOnSelectGlobal(Self);
end;

procedure TGameProfilePill.PerformCustomClick;
begin
  if FLockedToGlobal then Exit;
  if (FState <> psCustom) and Assigned(FOnSelectCustom) then
    FOnSelectCustom(Self);
end;

end.
