unit scroll_router;

{$mode objfpc}{$H+}

// ---------------------------------------------------------------------------
//  Application-wide wheel router for Qt6/LCL.
//
//  Installs a persistent QCoreApplication event filter for QEventWheel,
//  normalizes angleDelta + pixelDelta (see scroll_input.pas), resolves the
//  LCL control under the pointer and applies the normalized scroll to:
//    - registered custom-painted scrollers (Tweaks/Args, ReShade/vkPost
//      pipelines, Mural, Designer canvas)
//    - the nearest TScrollingWinControl / TScrollBox
//    - a TListBox as a fallback
//    - any remaining control with an OnMouseWheel handler
//
//  Handled events are consumed so the same wheel event is never applied twice
//  by both the router and the native Qt/LCL path.
// ---------------------------------------------------------------------------

interface

uses
  Classes, SysUtils, Controls, Forms, StdCtrls, ComCtrls, LMessages, Math,
  {$IFDEF LCLqt6}
  qt6,
  {$ELSE}
  qt5,
  {$ENDIF}
  scroll_input;

type
  TCustomWheelScrollHandler = function(AControl: TControl;
    ADeltaX, ADeltaY: Integer): Boolean of object;

  TScrollRouter = class(TComponent)
  private
    type
      PEntry = ^TEntry;
      TEntry = record
        Control: TControl;
        Handler: TCustomWheelScrollHandler;
      end;
    var
      FEntries: TList;
      FInstalled: Boolean;
      FDispatching: Boolean;
      {$IFDEF LCLqt6}
      FHook: QObject_hookH;
      {$ENDIF}
      FAccumX: TWheelDeltaAccumulator;
      FAccumY: TWheelDeltaAccumulator;
      FLastTarget: TControl;
      FListBoxTarget: TControl;
      FListBoxResidual: Double;

    function FindCustomScroller(AControl: TControl;
      out AHandler: TCustomWheelScrollHandler): Boolean;
    procedure RemoveEntryFor(AControl: TControl);
    function HandleDeltaAtTarget(AControl: TControl; ADeltaX, ADeltaY: Integer): Boolean;
    function ApplyToScrollingControl(AControl: TScrollingWinControl;
      ADeltaX, ADeltaY: Integer): Boolean;
    function ApplyToListBox(AListBox: TCustomListBox;
      ADeltaX, ADeltaY: Integer): Boolean;
    procedure DispatchToMouseWheelHandler(AControl: TControl; ADeltaY: Integer);
    procedure ResetListBoxAccumulator;
    {$IFDEF LCLqt6}
    function QtWheelEventFilter(Sender: QObjectH; Event: QEventH): Boolean; cdecl;
    function ResolveQtWheelTarget(Sender: QObjectH; Event: QEventH): TControl;
    {$ENDIF}
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    procedure Install;
    procedure Uninstall;
    property Installed: Boolean read FInstalled;

    procedure RegisterCustomScroller(AControl: TControl;
      AHandler: TCustomWheelScrollHandler);
    procedure UnregisterCustomScroller(AControl: TControl);
    function HasCustomScroller(AControl: TControl): Boolean;

    procedure ResetAccumulators;

    { Resolve the largest visible scrollable control (standard scroll box,
      list box, or registered custom scroller) under a window/form. Used as a
      fallback for right-stick scrolling when focus is not inside a scroller. }
    function FindPrimaryScrollable(ARoot: TWinControl): TControl;

    { Apply an already-normalized pixel delta to a target directly. }
    function RouteWheelToControl(AControl: TControl;
      ADeltaX, ADeltaY: Integer): Boolean;

    { Apply raw Qt wheel deltas exactly like the application hook does.
      Public for deterministic GUI tests. }
    function RouteRawWheelToControl(AControl: TControl;
      AAngleX, AAngleY, APixelX, APixelY: Integer): Boolean;
  end;

var
  ScrollRouter: TScrollRouter;

implementation

uses
  LCLType, qtobjects, qtwidgets, qtint;

type
  TControlWheelCrack = class(TControl)
  public
    property OnMouseWheel;
  end;

function QtWidgetFromWidgetH(AWidget: QWidgetH): TQtWidget;
var
  H: HWND;
begin
  Result := nil;
  while AWidget <> nil do
  begin
    H := HwndFromWidgetH(AWidget);
    if H <> 0 then
    begin
      Result := TQtWidget(H);
      Exit;
    end;
    AWidget := QWidget_parentWidget(AWidget);
  end;
end;

constructor TScrollRouter.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FEntries := TList.Create;
  FInstalled := False;
  FDispatching := False;
  {$IFDEF LCLqt6}
  FHook := nil;
  {$ENDIF}
  FLastTarget := nil;
  FListBoxTarget := nil;
  FListBoxResidual := 0;
  FAccumX.Reset;
  FAccumY.Reset;
end;

destructor TScrollRouter.Destroy;
begin
  Uninstall;
  if Assigned(FEntries) then
  begin
    while FEntries.Count > 0 do
    begin
      Dispose(PEntry(FEntries[FEntries.Count - 1]));
      FEntries.Delete(FEntries.Count - 1);
    end;
    FreeAndNil(FEntries);
  end;
  inherited Destroy;
end;

procedure TScrollRouter.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  if (Operation = opRemove) and (AComponent is TControl) then
  begin
    RemoveEntryFor(TControl(AComponent));
    if FLastTarget = TControl(AComponent) then
      FLastTarget := nil;
    if FListBoxTarget = TControl(AComponent) then
      ResetListBoxAccumulator;
  end;
  inherited Notification(AComponent, Operation);
end;

procedure TScrollRouter.ResetAccumulators;
begin
  FAccumX.Reset;
  FAccumY.Reset;
  FLastTarget := nil;
  ResetListBoxAccumulator;
end;

procedure TScrollRouter.ResetListBoxAccumulator;
begin
  FListBoxTarget := nil;
  FListBoxResidual := 0;
end;

procedure TScrollRouter.Install;
begin
  {$IFDEF LCLqt6}
  if FInstalled then
    Exit;
  if QCoreApplication_instance() = nil then
    Exit;
  FHook := QObject_hook_Create(QCoreApplication_instance());
  if FHook = nil then
    Exit;
  QObject_hook_hook_events(FHook, @QtWheelEventFilter);
  FInstalled := True;
  {$ENDIF}
end;

procedure TScrollRouter.Uninstall;
begin
  {$IFDEF LCLqt6}
  if FHook <> nil then
  begin
    QObject_hook_Destroy(FHook);
    FHook := nil;
  end;
  FInstalled := False;
  {$ENDIF}
end;

procedure TScrollRouter.RegisterCustomScroller(AControl: TControl;
  AHandler: TCustomWheelScrollHandler);
var
  i: Integer;
  Entry: PEntry;
begin
  if (not Assigned(AControl)) or (not Assigned(AHandler)) then
    Exit;
  for i := 0 to FEntries.Count - 1 do
  begin
    Entry := PEntry(FEntries[i]);
    if Entry^.Control = AControl then
    begin
      Entry^.Handler := AHandler;
      Exit;
    end;
  end;
  New(Entry);
  Entry^.Control := AControl;
  Entry^.Handler := AHandler;
  FEntries.Add(Entry);
  AControl.FreeNotification(Self);
end;

procedure TScrollRouter.RemoveEntryFor(AControl: TControl);
var
  i: Integer;
  Entry: PEntry;
begin
  if (not Assigned(FEntries)) or (not Assigned(AControl)) then
    Exit;
  for i := FEntries.Count - 1 downto 0 do
  begin
    Entry := PEntry(FEntries[i]);
    if Entry^.Control = AControl then
    begin
      Dispose(Entry);
      FEntries.Delete(i);
    end;
  end;
end;

procedure TScrollRouter.UnregisterCustomScroller(AControl: TControl);
begin
  RemoveEntryFor(AControl);
  if FLastTarget = AControl then
    FLastTarget := nil;
end;

function TScrollRouter.FindCustomScroller(AControl: TControl;
  out AHandler: TCustomWheelScrollHandler): Boolean;
var
  i: Integer;
  Entry: PEntry;
begin
  Result := False;
  AHandler := nil;
  if not Assigned(AControl) or not Assigned(FEntries) then
    Exit;
  for i := 0 to FEntries.Count - 1 do
  begin
    Entry := PEntry(FEntries[i]);
    if Entry^.Control = AControl then
    begin
      AHandler := Entry^.Handler;
      Exit(Assigned(AHandler));
    end;
  end;
end;

function TScrollRouter.HasCustomScroller(AControl: TControl): Boolean;
var
  Handler: TCustomWheelScrollHandler;
begin
  Result := FindCustomScroller(AControl, Handler);
end;

function TScrollRouter.FindPrimaryScrollable(ARoot: TWinControl): TControl;
var
  Best: TControl;
  BestArea: Int64;

  procedure Visit(AControl: TControl);
  var
    i: Integer;
    IsCandidate: Boolean;
    Area: Int64;
    SB: TScrollingWinControl;
    LB: TCustomListBox;
  begin
    if (not Assigned(AControl)) or (not AControl.Visible) then
      Exit;
    if (AControl is TTabSheet) and (AControl.Parent is TPageControl) and
       (TPageControl(AControl.Parent).ActivePage <> TTabSheet(AControl)) then
      Exit;

    IsCandidate := False;
    if HasCustomScroller(AControl) then
      IsCandidate := True
    else if AControl is TScrollingWinControl then
    begin
      SB := TScrollingWinControl(AControl);
      IsCandidate :=
        (Assigned(SB.VertScrollBar) and SB.VertScrollBar.Visible and
         (SB.VertScrollBar.Range > SB.VertScrollBar.Page)) or
        (Assigned(SB.HorzScrollBar) and SB.HorzScrollBar.Visible and
         (SB.HorzScrollBar.Range > SB.HorzScrollBar.Page));
    end
    else if AControl is TCustomListBox then
    begin
      LB := TCustomListBox(AControl);
      IsCandidate := LB.Items.Count > 0;
    end;

    if IsCandidate then
    begin
      Area := Int64(AControl.Width) * Int64(AControl.Height);
      if Area > BestArea then
      begin
        BestArea := Area;
        Best := AControl;
      end;
    end;

    if AControl is TWinControl then
      for i := 0 to TWinControl(AControl).ControlCount - 1 do
        Visit(TWinControl(AControl).Controls[i]);
  end;

begin
  Result := nil;
  if not Assigned(ARoot) then
    Exit;
  Best := nil;
  BestArea := 0;
  Visit(ARoot);
  Result := Best;
end;

function TScrollRouter.ApplyToScrollingControl(AControl: TScrollingWinControl;
  ADeltaX, ADeltaY: Integer): Boolean;
var
  Bar: TControlScrollBar;
  MaxPos, NewPos: Integer;
begin
  Result := False;
  if not Assigned(AControl) then
    Exit;

  if (ADeltaX = 0) and (ADeltaY = 0) then
  begin
    if Assigned(AControl.VertScrollBar) and AControl.VertScrollBar.Visible and
       (AControl.VertScrollBar.Range > AControl.VertScrollBar.Page) then
      Exit(True);
    if Assigned(AControl.HorzScrollBar) and AControl.HorzScrollBar.Visible and
       (AControl.HorzScrollBar.Range > AControl.HorzScrollBar.Page) then
      Exit(True);
    Exit(False);
  end;

  if ADeltaY <> 0 then
  begin
    Bar := AControl.VertScrollBar;
    if Assigned(Bar) and Bar.Visible then
    begin
      MaxPos := Max(0, Bar.Range - Bar.Page);
      if MaxPos > 0 then
      begin
        NewPos := ScrollPositionAfterWheel(Bar.Position, ADeltaY, MaxPos);
        if NewPos <> Bar.Position then
          Bar.Position := NewPos;
        Exit(True);
      end;
    end;
  end;

  if ADeltaX <> 0 then
  begin
    Bar := AControl.HorzScrollBar;
    if Assigned(Bar) and Bar.Visible then
    begin
      MaxPos := Max(0, Bar.Range - Bar.Page);
      if MaxPos > 0 then
      begin
        NewPos := ScrollPositionAfterWheel(Bar.Position, ADeltaX, MaxPos);
        if NewPos <> Bar.Position then
          Bar.Position := NewPos;
        Exit(True);
      end;
    end;
  end;

  // A horizontal-only scroll area still responds to the vertical wheel.
  if (not Result) and (ADeltaY <> 0) and (ADeltaX = 0) then
  begin
    if AControl.VertScrollBar = nil then
      Exit(False);
    if (not AControl.VertScrollBar.Visible) or
       (AControl.VertScrollBar.Range <= AControl.VertScrollBar.Page) then
    begin
      Bar := AControl.HorzScrollBar;
      if Assigned(Bar) and Bar.Visible then
      begin
        MaxPos := Max(0, Bar.Range - Bar.Page);
        if MaxPos > 0 then
        begin
          NewPos := ScrollPositionAfterWheel(Bar.Position, ADeltaY, MaxPos);
          if NewPos <> Bar.Position then
            Bar.Position := NewPos;
          Exit(True);
        end;
      end;
    end;
  end;
end;

function TScrollRouter.ApplyToListBox(AListBox: TCustomListBox;
  ADeltaX, ADeltaY: Integer): Boolean;
var
  ItemH, Steps, NewTop, MaxTop: Integer;
begin
  Result := False;
  if not Assigned(AListBox) then
    Exit;
  if AListBox.Items.Count <= 0 then
    Exit;
  if ADeltaY = 0 then
    Exit(True);

  if FListBoxTarget <> AListBox then
  begin
    FListBoxTarget := AListBox;
    FListBoxResidual := 0;
  end;
  FListBoxResidual := FListBoxResidual + ADeltaY;

  ItemH := Max(1, AListBox.ItemHeight);
  Steps := Trunc(FListBoxResidual / ItemH);
  if Steps <> 0 then
  begin
    FListBoxResidual := FListBoxResidual - Steps * ItemH;
    MaxTop := Max(0, AListBox.Items.Count - 1);
    NewTop := AListBox.TopIndex - Steps;
    if NewTop < 0 then
      NewTop := 0
    else if NewTop > MaxTop then
      NewTop := MaxTop;
    if NewTop <> AListBox.TopIndex then
      AListBox.TopIndex := NewTop;
  end;
  Result := True;
end;

procedure TScrollRouter.DispatchToMouseWheelHandler(AControl: TControl;
  ADeltaY: Integer);
var
  WheelDelta: Integer;
  Handled: Boolean;
  Handler: TMouseWheelEvent;
  MousePos: TPoint;
begin
  if not Assigned(AControl) then
    Exit;
  WheelDelta := WheelPixelsToDelta(ADeltaY);
  if WheelDelta = 0 then
    Exit;
  Handler := TControlWheelCrack(AControl).OnMouseWheel;
  if not Assigned(Handler) then
    Exit;
  MousePos := AControl.ScreenToClient(Mouse.CursorPos);
  Handled := False;
  Handler(AControl, [], WheelDelta, MousePos, Handled);
end;

function TScrollRouter.HandleDeltaAtTarget(AControl: TControl;
  ADeltaX, ADeltaY: Integer): Boolean;
var
  Walk, MouseFallback: TControl;
  Handler: TCustomWheelScrollHandler;
begin
  Result := False;
  if not Assigned(AControl) then
    Exit;
  Walk := AControl;
  MouseFallback := nil;
  while Assigned(Walk) do
  begin
    if FindCustomScroller(Walk, Handler) then
    begin
      if (ADeltaX <> 0) or (ADeltaY <> 0) then
        Result := Handler(Walk, ADeltaX, ADeltaY)
      else
        Result := True;
      if Result then
        Exit;
    end;

    if Walk is TScrollingWinControl then
      if ApplyToScrollingControl(TScrollingWinControl(Walk), ADeltaX, ADeltaY) then
        Exit(True);

    if Walk is TCustomListBox then
      if ApplyToListBox(TCustomListBox(Walk), ADeltaX, ADeltaY) then
        Exit(True);

    if (MouseFallback = nil) and Assigned(TControlWheelCrack(Walk).OnMouseWheel) then
      MouseFallback := Walk;

    Walk := Walk.Parent;
  end;

  if Assigned(MouseFallback) then
  begin
    DispatchToMouseWheelHandler(MouseFallback, ADeltaY);
    Exit(True);
  end;
end;

function TScrollRouter.RouteWheelToControl(AControl: TControl;
  ADeltaX, ADeltaY: Integer): Boolean;
begin
  Result := HandleDeltaAtTarget(AControl, ADeltaX, ADeltaY);
end;

function TScrollRouter.RouteRawWheelToControl(AControl: TControl;
  AAngleX, AAngleY, APixelX, APixelY: Integer): Boolean;
var
  DX, DY: Integer;
begin
  Result := False;
  if not Assigned(AControl) then
    Exit;
  if AControl <> FLastTarget then
  begin
    FLastTarget := AControl;
    FAccumX.Reset;
    FAccumY.Reset;
  end;
  DX := FAccumX.Feed(AAngleX, APixelX);
  DY := FAccumY.Feed(AAngleY, APixelY);
  Result := HandleDeltaAtTarget(AControl, DX, DY);
end;

{$IFDEF LCLqt6}
function TScrollRouter.ResolveQtWheelTarget(Sender: QObjectH;
  Event: QEventH): TControl;
var
  GlobalF: TQtPointF;
  SenderQt: TQtWidget;
  SenderCtrl, HitCtrl: TControl;
  GX, GY: Integer;
begin
  Result := nil;
  SenderCtrl := nil;

  if Sender <> nil then
  begin
    SenderQt := QtWidgetFromWidgetH(QWidgetH(Sender));
    if Assigned(SenderQt) then
      SenderCtrl := SenderQt.LCLObject;
  end;

  QWheelEvent_globalPosition(QWheelEventH(Event), @GlobalF);
  GX := Round(GlobalF.x);
  GY := Round(GlobalF.y);
  if (GX <> 0) or (GY <> 0) then
    HitCtrl := FindControlAtPosition(Point(GX, GY), False)
  else
    HitCtrl := nil;

  // Prefer the pointer hit-test (it resolves GraphicControls such as
  // TPaintBox), but keep the event receiver if the hit belongs to a
  // different top-level window (or is missing in headless tests).
  if Assigned(HitCtrl) and Assigned(SenderCtrl) then
  begin
    if (GetParentForm(HitCtrl, False) <> nil) and
       (GetParentForm(SenderCtrl, False) <> nil) and
       (GetParentForm(HitCtrl, False) <> GetParentForm(SenderCtrl, False)) then
      HitCtrl := SenderCtrl;
  end;
  if not Assigned(HitCtrl) then
    HitCtrl := SenderCtrl;

  Result := HitCtrl;
end;

function TScrollRouter.QtWheelEventFilter(Sender: QObjectH;
  Event: QEventH): Boolean; cdecl;
var
  AnglePt, PixelPt: TQtPoint;
  Target: TControl;
begin
  Result := False;
  if (not FInstalled) or FDispatching or (Event = nil) then
    Exit;
  if QEvent_type(Event) <> QEventWheel then
    Exit;

  try
    QWheelEvent_angleDelta(QWheelEventH(Event), @AnglePt);
    QWheelEvent_pixelDelta(QWheelEventH(Event), @PixelPt);
    if (AnglePt.x = 0) and (AnglePt.y = 0) and
       (PixelPt.x = 0) and (PixelPt.y = 0) then
      Exit;

    Target := ResolveQtWheelTarget(Sender, Event);
    if not Assigned(Target) then
      Exit;

    FDispatching := True;
    try
      Result := RouteRawWheelToControl(Target,
        AnglePt.x, AnglePt.y, PixelPt.x, PixelPt.y);
    finally
      FDispatching := False;
    end;
  except
    Result := False;
  end;
end;
{$ENDIF}

initialization
  ScrollRouter := TScrollRouter.Create(nil);

finalization
  FreeAndNil(ScrollRouter);

end.
