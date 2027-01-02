unit tab_anim;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Math, Controls, ComCtrls, ExtCtrls, Forms;

const
  TAB_ANIM_MS             = 180;
  TAB_ANIM_INTERVAL_MS    = 16;
  TAB_ANIM_RISE_PX        = 16;
  TAB_ANIM_STAGGER_MS     = 15;
  TAB_ANIM_MAX_STAGGER_IDX = 4;

function IsReducedMotionMode: Boolean;
procedure ResetReducedMotionCache;

type
  TTabPaintOffsetCallback = procedure(AOffsetY: Integer) of object;

  TTabAnimItem = record
    Ctrl: TControl;
    ToTop: Integer;
    ToLeft: Integer;
    StaggerIdx: Integer;
  end;

  { TTabEntranceAnimator }
  TTabEntranceAnimator = class
  private
    FTimer: TTimer;
    FStartTick: QWord;
    FLastTick: QWord;
    FItems: array of TTabAnimItem;
    FCardParent: TWinControl;
    FPaintBox: TPaintBox;
    FPaintOffsetCb: TTabPaintOffsetCallback;
    FActive: Boolean;
    function IsTestBypass: Boolean;
    procedure OnTick(Sender: TObject);
    procedure AddPanelChildren(AContainer: TWinControl;
      AFilterViewport: Boolean; AViewTop, AViewBottom: Integer;
      AExcludeCtrl: TControl);
    procedure SortAndStart;
  public
    constructor Create;
    destructor Destroy; override;
    procedure CancelAndSnap;
    procedure StartForTab(ATab: TTabSheet; AExcludeCtrl: TControl = nil);
    procedure StartForControls(const AControls: array of TControl);
    procedure StartForPaintBox(APaintBox: TPaintBox; AOffsetCb: TTabPaintOffsetCallback);
    procedure StartForControlsAndPaintBox(const AControls: array of TControl;
      APaintBox: TPaintBox; AOffsetCb: TTabPaintOffsetCallback);
    property Active: Boolean read FActive;
  end;

implementation

uses
  apputils
  {$IFDEF LCLqt6}
  , qt6, qtwidgets
  {$ENDIF}
  ;

var
  GReducedMotionInitialized: Boolean = False;
  GReducedMotionMode: Boolean = False;

function IsReducedMotionMode: Boolean;
var
  Session: string;
begin
  if not GReducedMotionInitialized then
  begin
    Session := LowerCase(GetLiveEnvValue('DESKTOP_SESSION'));
    GReducedMotionMode :=
      (GetLiveEnvValue('GOVERLAY_REDUCE_MOTION') = '1') or
      (GetLiveEnvValue('GAMESCOPE_WAYLAND_DISPLAY') <> '') or
      (GetLiveEnvValue('GAMESCOPE_STATS') <> '') or
      (Pos('gamescope', Session) > 0);
    GReducedMotionInitialized := True;
  end;
  Result := GReducedMotionMode;
end;

procedure ResetReducedMotionCache;
begin
  GReducedMotionInitialized := False;
  GReducedMotionMode := False;
end;

{ TTabEntranceAnimator }

constructor TTabEntranceAnimator.Create;
begin
  inherited Create;
  FTimer := TTimer.Create(nil);
  FTimer.Enabled := False;
  FTimer.Interval := TAB_ANIM_INTERVAL_MS;
  FTimer.OnTimer := @OnTick;
  FActive := False;
end;

destructor TTabEntranceAnimator.Destroy;
begin
  CancelAndSnap;
  FTimer.Free;
  inherited Destroy;
end;

function TTabEntranceAnimator.IsTestBypass: Boolean;
begin
  Result := GetLiveEnvValue('GOVERLAY_TEST') = '1';
end;

procedure TTabEntranceAnimator.CancelAndSnap;
var
  i: Integer;
begin
  if Assigned(FTimer) then
    FTimer.Enabled := False;

  if Length(FItems) > 0 then
  begin
    {$IFDEF LCLqt6}
    if (Length(FItems) > 1) and Assigned(FCardParent) and FCardParent.HandleAllocated then
      QWidget_setUpdatesEnabled(TQtWidget(FCardParent.Handle).Widget, False);
    try
    {$ENDIF}
      for i := 0 to High(FItems) do
        if Assigned(FItems[i].Ctrl) and (FItems[i].Ctrl.Align = alNone) then
          FItems[i].Ctrl.Top := FItems[i].ToTop;
    {$IFDEF LCLqt6}
    finally
      if (Length(FItems) > 1) and Assigned(FCardParent) and FCardParent.HandleAllocated then
        QWidget_setUpdatesEnabled(TQtWidget(FCardParent.Handle).Widget, True);
    end;
    {$ENDIF}
  end;
  SetLength(FItems, 0);
  FCardParent := nil;

  if Assigned(FPaintOffsetCb) then
    FPaintOffsetCb(0);
  if Assigned(FPaintBox) then
    FPaintBox.Invalidate;

  FPaintBox := nil;
  FPaintOffsetCb := nil;
  FStartTick := 0;
  FLastTick := 0;
  FActive := False;
end;

procedure TTabEntranceAnimator.AddPanelChildren(AContainer: TWinControl;
  AFilterViewport: Boolean; AViewTop, AViewBottom: Integer;
  AExcludeCtrl: TControl);
var
  i, Count: Integer;
  C: TControl;
begin
  if not Assigned(AContainer) then Exit;
  Count := Length(FItems);
  for i := 0 to AContainer.ControlCount - 1 do
  begin
    C := AContainer.Controls[i];
    if not ((C is TPanel) or (C is TPageControl)) then Continue;
    if (C = AExcludeCtrl) then Continue;
    if (not C.Visible) or (C.Align <> alNone) then Continue;
    if AFilterViewport then
    begin
      if (C.Top + C.Height < AViewTop) or (C.Top > AViewBottom) then
        Continue;
    end;
    SetLength(FItems, Count + 1);
    FItems[Count].Ctrl := C;
    FItems[Count].ToTop := C.Top;
    FItems[Count].ToLeft := C.Left;
    FItems[Count].StaggerIdx := 0;
    Inc(Count);
  end;
end;

procedure TTabEntranceAnimator.SortAndStart;
var
  i, j: Integer;
  Tmp: TTabAnimItem;
begin
  // Insertion sort ascending by (ToTop, ToLeft)
  for i := 1 to High(FItems) do
  begin
    Tmp := FItems[i];
    j := i - 1;
    while (j >= 0) and
          ((FItems[j].ToTop > Tmp.ToTop) or
           ((FItems[j].ToTop = Tmp.ToTop) and (FItems[j].ToLeft > Tmp.ToLeft))) do
    begin
      FItems[j + 1] := FItems[j];
      Dec(j);
    end;
    FItems[j + 1] := Tmp;
  end;

  FCardParent := nil;
  if (Length(FItems) > 0) and Assigned(FItems[0].Ctrl) then
    FCardParent := FItems[0].Ctrl.Parent;

  {$IFDEF LCLqt6}
  if (Length(FItems) > 1) and Assigned(FCardParent) and FCardParent.HandleAllocated then
    QWidget_setUpdatesEnabled(TQtWidget(FCardParent.Handle).Widget, False);
  try
  {$ENDIF}
    for i := 0 to High(FItems) do
    begin
      FItems[i].StaggerIdx := Min(TAB_ANIM_MAX_STAGGER_IDX, i);
      FItems[i].Ctrl.Top := FItems[i].ToTop + TAB_ANIM_RISE_PX;
    end;
  {$IFDEF LCLqt6}
  finally
    if (Length(FItems) > 1) and Assigned(FCardParent) and FCardParent.HandleAllocated then
      QWidget_setUpdatesEnabled(TQtWidget(FCardParent.Handle).Widget, True);
  end;
  {$ENDIF}

  FStartTick := 0;
  FLastTick := 0;
  FActive := True;
  FTimer.Enabled := True;
end;

procedure TTabEntranceAnimator.StartForTab(ATab: TTabSheet; AExcludeCtrl: TControl = nil);
var
  i, BestArea, Area, ViewTop, ViewBottom: Integer;
  C: TControl;
  ScrollBox: TScrollBox;
  Wrapper: TPanel;
begin
  CancelAndSnap;
  if (not Assigned(ATab)) or (not ATab.Showing) or IsTestBypass or IsReducedMotionMode then
    Exit;

  // 1. Find the primary visible TScrollBox direct child (prefer alClient / largest area)
  ScrollBox := nil;
  BestArea := -1;
  for i := 0 to ATab.ControlCount - 1 do
  begin
    C := ATab.Controls[i];
    if (C is TScrollBox) and C.Visible then
    begin
      Area := C.Width * C.Height;
      if (C.Align = alClient) and ((not Assigned(ScrollBox)) or (ScrollBox.Align <> alClient) or (Area > BestArea)) then
      begin
        ScrollBox := TScrollBox(C);
        BestArea := Area;
      end
      else if ((not Assigned(ScrollBox)) or (ScrollBox.Align <> alClient)) and (Area > BestArea) then
      begin
        ScrollBox := TScrollBox(C);
        BestArea := Area;
      end;
    end;
  end;

  // 2. If a ScrollBox exists, find its largest visible TPanel wrapper
  Wrapper := nil;
  if Assigned(ScrollBox) then
  begin
    BestArea := -1;
    for i := 0 to ScrollBox.ControlCount - 1 do
    begin
      C := ScrollBox.Controls[i];
      if (C is TPanel) and C.Visible then
      begin
        Area := C.Width * C.Height;
        if Area > BestArea then
        begin
          Wrapper := TPanel(C);
          BestArea := Area;
        end;
      end;
    end;

    // 3. Collect visible Align=alNone TPanel cards intersecting the scroll viewport
    if Assigned(Wrapper) then
    begin
      ViewTop := ScrollBox.VertScrollBar.Position - Wrapper.Top;
      ViewBottom := ViewTop + ScrollBox.ClientHeight;
      AddPanelChildren(Wrapper, True, ViewTop, ViewBottom, AExcludeCtrl);
    end;

    // Fallback: direct TPanel cards inside ScrollBox
    if Length(FItems) = 0 then
    begin
      ViewTop := ScrollBox.VertScrollBar.Position;
      ViewBottom := ViewTop + ScrollBox.ClientHeight;
      AddPanelChildren(ScrollBox, True, ViewTop, ViewBottom, AExcludeCtrl);
    end;

    // Fallback: animate the wrapper itself if it is unaligned
    if (Length(FItems) = 0) and Assigned(Wrapper) and (Wrapper.Align = alNone) and (Wrapper <> AExcludeCtrl) then
    begin
      SetLength(FItems, 1);
      FItems[0].Ctrl := Wrapper;
      FItems[0].ToTop := Wrapper.Top;
      FItems[0].ToLeft := Wrapper.Left;
      FItems[0].StaggerIdx := 0;
    end;
  end
  else
  begin
    // No ScrollBox: look for direct unaligned TPanel children on the tab sheet
    AddPanelChildren(ATab, False, 0, 0, AExcludeCtrl);
  end;

  if Length(FItems) = 0 then
    Exit;

  SortAndStart;
end;

procedure TTabEntranceAnimator.StartForControls(const AControls: array of TControl);
var
  i, Count: Integer;
begin
  CancelAndSnap;
  if IsTestBypass or IsReducedMotionMode then
    Exit;

  Count := 0;
  for i := 0 to High(AControls) do
  begin
    if (not Assigned(AControls[i])) or (not AControls[i].Visible) or (AControls[i].Align <> alNone) then
      Continue;
    SetLength(FItems, Count + 1);
    FItems[Count].Ctrl := AControls[i];
    FItems[Count].ToTop := AControls[i].Top;
    FItems[Count].ToLeft := AControls[i].Left;
    FItems[Count].StaggerIdx := 0;
    Inc(Count);
  end;

  if Length(FItems) = 0 then
    Exit;

  SortAndStart;
end;

procedure TTabEntranceAnimator.StartForPaintBox(APaintBox: TPaintBox;
  AOffsetCb: TTabPaintOffsetCallback);
begin
  CancelAndSnap;
  if (not Assigned(APaintBox)) or (not Assigned(AOffsetCb)) then
    Exit;

  if (not APaintBox.IsVisible) or IsTestBypass or IsReducedMotionMode then
  begin
    AOffsetCb(0);
    APaintBox.Invalidate;
    Exit;
  end;

  FPaintBox := APaintBox;
  FPaintOffsetCb := AOffsetCb;
  FPaintOffsetCb(TAB_ANIM_RISE_PX);
  FPaintBox.Invalidate;

  FStartTick := 0;
  FLastTick := 0;
  FActive := True;
  FTimer.Enabled := True;
end;

procedure TTabEntranceAnimator.StartForControlsAndPaintBox(
  const AControls: array of TControl; APaintBox: TPaintBox;
  AOffsetCb: TTabPaintOffsetCallback);
var
  i, Count: Integer;
begin
  CancelAndSnap;
  if IsTestBypass or IsReducedMotionMode then
  begin
    if Assigned(AOffsetCb) then
      AOffsetCb(0);
    Exit;
  end;

  Count := 0;
  for i := 0 to High(AControls) do
  begin
    if (not Assigned(AControls[i])) or (not AControls[i].Visible) or (AControls[i].Align <> alNone) then
      Continue;
    SetLength(FItems, Count + 1);
    FItems[Count].Ctrl := AControls[i];
    FItems[Count].ToTop := AControls[i].Top;
    FItems[Count].ToLeft := AControls[i].Left;
    FItems[Count].StaggerIdx := 0;
    Inc(Count);
  end;

  if Assigned(APaintBox) and Assigned(AOffsetCb) and APaintBox.IsVisible then
  begin
    FPaintBox := APaintBox;
    FPaintOffsetCb := AOffsetCb;
    FPaintOffsetCb(TAB_ANIM_RISE_PX);
    FPaintBox.Invalidate;
  end;

  if Length(FItems) > 0 then
    SortAndStart
  else if Assigned(FPaintOffsetCb) then
  begin
    FStartTick := 0;
    FLastTick := 0;
    FActive := True;
    FTimer.Enabled := True;
  end;
end;

procedure TTabEntranceAnimator.OnTick(Sender: TObject);
var
  i, LocalElapsed: Integer;
  Elapsed, NowTick, TickInterval: QWord;
  T, Ease: Double;
  AllDone: Boolean;
begin
  NowTick := GetTickCount64;
  if PerfLogEnabled then
  begin
    if FLastTick > 0 then
      TickInterval := NowTick - FLastTick
    else
      TickInterval := 0;
    FLastTick := NowTick;
  end;
  if FStartTick = 0 then
  begin
    FStartTick := NowTick;
    if PerfLogEnabled then
      PerfLog('tab_anim_tick', TickInterval, 'first=1');
    Exit;
  end;
  Elapsed := NowTick - FStartTick;
  if PerfLogEnabled then
    PerfLog('tab_anim_tick', TickInterval, Format('elapsed=%d items=%d',
      [Elapsed, Length(FItems)]));
  AllDone := True;

  if Length(FItems) > 0 then
  begin
    {$IFDEF LCLqt6}
    if (Length(FItems) > 1) and Assigned(FCardParent) and FCardParent.HandleAllocated then
      QWidget_setUpdatesEnabled(TQtWidget(FCardParent.Handle).Widget, False);
    try
    {$ENDIF}
      for i := 0 to High(FItems) do
      begin
        if (not Assigned(FItems[i].Ctrl)) or (FItems[i].Ctrl.Align <> alNone) then
          Continue;
        LocalElapsed := Max(0, Integer(Elapsed) - FItems[i].StaggerIdx * TAB_ANIM_STAGGER_MS);
        if LocalElapsed < TAB_ANIM_MS then
        begin
          AllDone := False;
          T := LocalElapsed / TAB_ANIM_MS;
          Ease := 1.0 - Power(1.0 - T, 3);
          FItems[i].Ctrl.Top := Round((FItems[i].ToTop + TAB_ANIM_RISE_PX) - TAB_ANIM_RISE_PX * Ease);
        end
        else
          FItems[i].Ctrl.Top := FItems[i].ToTop;
      end;
    {$IFDEF LCLqt6}
    finally
      if (Length(FItems) > 1) and Assigned(FCardParent) and FCardParent.HandleAllocated then
        QWidget_setUpdatesEnabled(TQtWidget(FCardParent.Handle).Widget, True);
    end;
    {$ENDIF}
  end;

  if Assigned(FPaintOffsetCb) then
  begin
    if Integer(Elapsed) < TAB_ANIM_MS then
    begin
      AllDone := False;
      T := Integer(Elapsed) / TAB_ANIM_MS;
      Ease := 1.0 - Power(1.0 - T, 3);
      FPaintOffsetCb(Round(TAB_ANIM_RISE_PX * (1.0 - Ease)));
    end
    else
      FPaintOffsetCb(0);
    if Assigned(FPaintBox) then
      FPaintBox.Invalidate;
  end;

  if AllDone then
  begin
    FTimer.Enabled := False;
    SetLength(FItems, 0);
    FCardParent := nil;
    FPaintBox := nil;
    FPaintOffsetCb := nil;
    FStartTick := 0;
    FLastTick := 0;
    FActive := False;
  end;
end;

end.
