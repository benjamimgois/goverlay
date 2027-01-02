unit gamepad_nav;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, ExtCtrls, StdCtrls, Buttons,
  ComCtrls, Spin, Menus, LCLType, LCLIntf, Types, dynlibs, Math, Process,
  gamepad_input;

const
  GAMEPAD_FOCUS_COLOR_NAV  = $00F0BE30; // Cyan RGB(48, 190, 240) in BGR
  GAMEPAD_FOCUS_COLOR_EDIT = $0000A5FF; // Amber RGB(255, 165, 0) in BGR
  GAMEPAD_RING_THICKNESS   = 3;
  GAMEPAD_RSTICK_DEADZONE  = 0.25;

type
  { TGamepadControlRef - holds a control and drops it when the control is freed }
  TGamepadControlRef = class(TComponent)
  private
    FControl: TControl;
    procedure SetControl(AValue: TControl);
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    property Control: TControl read FControl write SetControl;
  end;

  TGamepadFocusProvider = class;

  { TGamepadVirtualTarget - one focusable item painted by a custom control }
  TGamepadVirtualTarget = class
  private
    FProvider: TGamepadFocusProvider;
    FKey: string;
    FAnchorRef: TGamepadControlRef;
    function GetAnchor: TControl;
  public
    constructor Create(AProvider: TGamepadFocusProvider; const AKey: string;
      AAnchor: TControl);
    destructor Destroy; override;

    function GetBounds: TRect; virtual; abstract; // anchor client coordinates
    function IsEnabled: Boolean; virtual;
    function Activate: Boolean; virtual;
    procedure EnsureVisible; virtual;

    property Provider: TGamepadFocusProvider read FProvider;
    property Key: string read FKey;
    property Anchor: TControl read GetAnchor;
  end;

  { TGamepadFocusProvider - supplies virtual focus targets for custom-painted UI }
  TGamepadFocusProvider = class
  private
    FTargets: TList;
  protected
    procedure ClearTargets;
    procedure AddTarget(ATarget: TGamepadVirtualTarget);
    procedure RebuildTargets; virtual; abstract;
    property Targets: TList read FTargets;
  public
    constructor Create;
    destructor Destroy; override;

    procedure CollectTargets(AList: TList);
    function FindTarget(const AKey: string): TGamepadVirtualTarget; virtual;
  end;

  { TGamepadFocusRing }
  TGamepadFocusRing = class
  private
    FTop: TPanel;
    FBottom: TPanel;
    FLeft: TPanel;
    FRight: TPanel;
    FVisible: Boolean;
    FCurrentColor: TColor;
    FTargetRef: TGamepadControlRef;
    FTargetRect: TRect;
    function GetTargetControl: TControl;
    function CreateStrip(AOwner: TComponent): TPanel;
    procedure SetStripBounds(AStrip: TPanel; AParentForm: TCustomForm;
      ALeft, ATop, AWidth, AHeight: Integer; AColor: TColor);
  public
    constructor Create(AOwner: TComponent);
    destructor Destroy; override;

    procedure AttachTo(ATarget: TControl; AEditMode: Boolean);
    procedure AttachToRect(AParentForm: TCustomForm; const ARectInForm: TRect;
      AEditMode: Boolean; AClipControl: TControl = nil);
    procedure Hide;
    function OwnsControl(ACtrl: TControl): Boolean;

    property Visible: Boolean read FVisible;
    property CurrentColor: TColor read FCurrentColor;
    property TargetControl: TControl read GetTargetControl;
    property TargetRect: TRect read FTargetRect;
  end;

  { TGamepadHintBar }
  TGamepadHintBar = class
  private
    FPanel: TPanel;
    FLabel: TLabel;
    FIsDark: Boolean;
    function GetVisible: Boolean;
    function GetHintText: string;
  public
    constructor Create(AParentForm: TForm);
    destructor Destroy; override;

    procedure ShowHints(const AText: string);
    procedure Hide;
    procedure ApplyTheme(AIsDark: Boolean);

    property Visible: Boolean read GetVisible;
    property HintText: string read GetHintText;
    property Panel: TPanel read FPanel;
  end;

  TXOpenDisplayFunc = function(display_name: PChar): Pointer; cdecl;
  TXCloseDisplayFunc = function(display: Pointer): LongInt; cdecl;
  TXFlushFunc = function(display: Pointer): LongInt; cdecl;
  TXTestFakeRelativeMotionEventFunc = function(display: Pointer; x, y: LongInt; delay: LongWord): LongInt; cdecl;
  TXTestFakeButtonEventFunc = function(display: Pointer; button: LongWord; is_press: LongInt; delay: LongWord): LongInt; cdecl;

  { TGamepadVirtualMouse }
  TGamepadVirtualMouse = class
  private
    FX11Lib: TLibHandle;
    FXtstLib: TLibHandle;
    FXDisplay: Pointer;
    FXTestReady: Boolean;
    FXTestChecked: Boolean;
    FXOpenDisplay: TXOpenDisplayFunc;
    FXCloseDisplay: TXCloseDisplayFunc;
    FXFlush: TXFlushFunc;
    FXTestFakeRelativeMotionEvent: TXTestFakeRelativeMotionEventFunc;
    FXTestFakeButtonEvent: TXTestFakeButtonEventFunc;

    FFallbackCursor: TShape;
    FVirtualPos: TPoint;
    FHasVirtualPos: Boolean;

    procedure EnsureXTestLoaded;
    procedure EnsureFallbackPos(AActiveForm: TCustomForm);
    procedure UpdateFallbackCursorVisual(AActiveForm: TCustomForm; AShow: Boolean);
    procedure DispatchFallbackClick(AActiveForm: TCustomForm; ARightClick: Boolean);
  public
    constructor Create;
    destructor Destroy; override;

    procedure MoveBy(ARightX, ARightY: Single; AActiveForm: TCustomForm);
    procedure ClickLeft(AActiveForm: TCustomForm);
    procedure ClickRight(AActiveForm: TCustomForm);
    procedure HidePointer;
    function OwnsControl(ACtrl: TControl): Boolean;

    property VirtualPos: TPoint read FVirtualPos;
    property XTestReady: Boolean read FXTestReady;
  end;

  { TGamepadNavManager }
  TGamepadNavManager = class
  private
    FMainForm: TForm;
    FEnabled: Boolean;
    FFocusRef: TGamepadControlRef;
    FVirtualProviders: TList;
    FVirtualFocusProvider: TGamepadFocusProvider;
    FVirtualFocusKey: string;
    FEditMode: Boolean;
    FVirtualMouseActive: Boolean;
    FGamepadActive: Boolean;
    FActiveWindowOverride: Integer; // -1: auto, 0: force inactive, 1: force active
    FApplicationActiveOverride: Integer; // -1: auto, 0: force inactive, 1: force active
    FSimulateNoActiveFormForTest: Boolean;
    FLastVirtualKeyboardTriggered: Boolean;
    FSimulatedHandheldForTest: Integer; // -1: auto, 0: false, 1: true

    FFocusRing: TGamepadFocusRing;
    FHintBar: TGamepadHintBar;
    FVirtualMouse: TGamepadVirtualMouse;

    procedure SetEnabled(AValue: Boolean);
    function GetFocusedControl: TControl;
    procedure SetFocusedControl(AValue: TControl);
    property CurrentFocus: TControl read GetFocusedControl write SetFocusedControl;
    function GetFocusedVirtualTarget: TGamepadVirtualTarget;
    function GetFocusedVirtualTargetKey: string;
    procedure ClearCurrentFocus;
    procedure SetCurrentFocusObject(ATarget: TObject);
    function IsControlAliveAndVisible(ACtrl: TControl): Boolean;
    function IsVirtualTargetValid(ATarget: TGamepadVirtualTarget;
      ARefForm: TCustomForm): Boolean;
    function IsMainForm(AForm: TCustomForm): Boolean;
    function GetActiveTargetForm: TCustomForm;
    function IsClickableCustomPanel(ACtrl: TControl): Boolean;
    function IsFocusableControl(ACtrl: TControl): Boolean;
    function GetControlRectInForm(ACtrl: TControl; ARefForm: TCustomForm): TRect;
    function GetVirtualTargetRectInForm(ATarget: TGamepadVirtualTarget;
      ARefForm: TCustomForm): TRect;
    function GetTargetRectInForm(ATarget: TObject; ARefForm: TCustomForm): TRect;
    function FindInitialControl(ARefForm: TCustomForm): TControl;
    function FindInitialTarget(ARefForm: TCustomForm): TObject;
    function FindInitialTargetInList(ACandidates: TList;
      ARefForm: TCustomForm): TObject;
    function FindVirtualTargetInList(ACandidates: TList;
      AProvider: TGamepadFocusProvider;
      const AKey: string): TGamepadVirtualTarget;
    function HasCurrentFocus: Boolean;
    function FindBestNeighborObject(ACurrent: TObject; ADir: TGamepadAction;
      ACandidates: TList; ARefForm: TCustomForm): TObject;
    function StepEditControl(ADir: TGamepadAction): Boolean;
    function ActivateControl(ACtrl: TControl): Boolean;
    function HandleBackAction: Boolean;
    function SwitchSubTab(ADelta: Integer): Boolean;
    function HandleQuickToggle: Boolean;
    function HandleContextMenu: Boolean;
    procedure TriggerSteamOSVirtualKeyboard;
    procedure RefreshFocusVisuals;
    procedure UpdateHintBarText;
  public
    constructor Create(AMainForm: TForm);
    destructor Destroy; override;

    function IsApplicationActive: Boolean;
    procedure RegisterFocusProvider(AProvider: TGamepadFocusProvider);
    procedure UnregisterFocusProvider(AProvider: TGamepadFocusProvider);
    procedure CollectFocusableControls(ARoot: TWinControl; AList: TList);
    procedure CollectVirtualTargets(ARefForm: TCustomForm; AList: TList);
    procedure CollectFocusTargets(ARefForm: TCustomForm; AList: TList);
    function FindBestNeighbor(ACurrent: TControl; ADir: TGamepadAction;
      ACandidates: TList; ARefForm: TCustomForm): TControl;
    procedure ScrollControlIntoView(ACtrl: TControl);

    function HandleAction(AAction: TGamepadAction): Boolean;
    procedure HandleRightStick(AX, AY: Single);
    procedure FocusControlExplicit(ACtrl: TControl);
    procedure FocusVirtualTargetExplicit(AProvider: TGamepadFocusProvider;
      const AKey: string);
    procedure NotifyContextChanged;
    procedure NotifyRealMouseMove;
    procedure NotifyDisconnected;
    procedure ApplyTheme(AIsDark: Boolean);

    property Enabled: Boolean read FEnabled write SetEnabled;
    property FocusedControl: TControl read GetFocusedControl;
    property FocusedVirtualTarget: TGamepadVirtualTarget read GetFocusedVirtualTarget;
    property FocusedVirtualTargetKey: string read GetFocusedVirtualTargetKey;
    property EditMode: Boolean read FEditMode;
    property VirtualMouseActive: Boolean read FVirtualMouseActive;
    property GamepadActive: Boolean read FGamepadActive;
    property FocusRing: TGamepadFocusRing read FFocusRing;
    property HintBar: TGamepadHintBar read FHintBar;
    property ActiveWindowOverride: Integer read FActiveWindowOverride write FActiveWindowOverride;
    property ApplicationActiveOverride: Integer read FApplicationActiveOverride write FApplicationActiveOverride;
    property SimulateNoActiveFormForTest: Boolean read FSimulateNoActiveFormForTest write FSimulateNoActiveFormForTest;
    property LastVirtualKeyboardTriggered: Boolean read FLastVirtualKeyboardTriggered;
    property SimulatedHandheldForTest: Integer read FSimulatedHandheldForTest write FSimulatedHandheldForTest;
  end;

function IsApplicationWindowActive(AApplicationActive, AHasActiveForm,
  AMainFormVisible: Boolean): Boolean;

implementation

uses
  overlayunit, toggle_switch, systemdetector;

type
  TControlCrack = class(TControl);

function IsApplicationWindowActive(AApplicationActive, AHasActiveForm,
  AMainFormVisible: Boolean): Boolean;
begin
  Result := AApplicationActive;
  if Result and not AHasActiveForm then
    Result := AMainFormVisible;
end;

{ TGamepadControlRef }

procedure TGamepadControlRef.SetControl(AValue: TControl);
begin
  if FControl = AValue then Exit;
  if Assigned(FControl) then
    FControl.RemoveFreeNotification(Self);
  FControl := AValue;
  if Assigned(FControl) then
    FControl.FreeNotification(Self);
end;

procedure TGamepadControlRef.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FControl) then
    FControl := nil;
end;

{ TGamepadVirtualTarget }

constructor TGamepadVirtualTarget.Create(AProvider: TGamepadFocusProvider;
  const AKey: string; AAnchor: TControl);
begin
  inherited Create;
  FProvider := AProvider;
  FKey := AKey;
  FAnchorRef := TGamepadControlRef.Create(nil);
  FAnchorRef.Control := AAnchor;
end;

destructor TGamepadVirtualTarget.Destroy;
begin
  FAnchorRef.Free;
  inherited Destroy;
end;

function TGamepadVirtualTarget.GetAnchor: TControl;
begin
  Result := FAnchorRef.Control;
end;

function TGamepadVirtualTarget.IsEnabled: Boolean;
begin
  Result := True;
end;

function TGamepadVirtualTarget.Activate: Boolean;
begin
  Result := False;
end;

procedure TGamepadVirtualTarget.EnsureVisible;
begin
end;

{ TGamepadFocusProvider }

constructor TGamepadFocusProvider.Create;
begin
  inherited Create;
  FTargets := TList.Create;
end;

destructor TGamepadFocusProvider.Destroy;
begin
  ClearTargets;
  FTargets.Free;
  inherited Destroy;
end;

procedure TGamepadFocusProvider.ClearTargets;
var
  i: Integer;
begin
  if not Assigned(FTargets) then Exit;
  for i := 0 to FTargets.Count - 1 do
    TObject(FTargets[i]).Free;
  FTargets.Clear;
end;

procedure TGamepadFocusProvider.AddTarget(ATarget: TGamepadVirtualTarget);
begin
  if Assigned(FTargets) and Assigned(ATarget) then
    FTargets.Add(ATarget);
end;

procedure TGamepadFocusProvider.CollectTargets(AList: TList);
var
  i: Integer;
begin
  if not Assigned(AList) then Exit;
  ClearTargets;
  RebuildTargets;
  for i := 0 to FTargets.Count - 1 do
    AList.Add(FTargets[i]);
end;

function TGamepadFocusProvider.FindTarget(const AKey: string): TGamepadVirtualTarget;
var
  i: Integer;
  T: TGamepadVirtualTarget;
begin
  Result := nil;
  if not Assigned(FTargets) then Exit;
  for i := 0 to FTargets.Count - 1 do
  begin
    T := TGamepadVirtualTarget(FTargets[i]);
    if T.Key = AKey then
    begin
      Result := T;
      Exit;
    end;
  end;
end;

{ TGamepadFocusRing }

constructor TGamepadFocusRing.Create(AOwner: TComponent);
begin
  inherited Create;
  FTop := CreateStrip(AOwner);
  FBottom := CreateStrip(AOwner);
  FLeft := CreateStrip(AOwner);
  FRight := CreateStrip(AOwner);
  FVisible := False;
  FCurrentColor := GAMEPAD_FOCUS_COLOR_NAV;
  FTargetRef := TGamepadControlRef.Create(nil);
  FTargetRect := Rect(0, 0, 0, 0);
end;

destructor TGamepadFocusRing.Destroy;
begin
  FTargetRef.Free;
  FTop.Free;
  FBottom.Free;
  FLeft.Free;
  FRight.Free;
  inherited Destroy;
end;

function TGamepadFocusRing.GetTargetControl: TControl;
begin
  Result := FTargetRef.Control;
end;

function TGamepadFocusRing.CreateStrip(AOwner: TComponent): TPanel;
begin
  Result := TPanel.Create(AOwner);
  Result.BevelOuter := bvNone;
  Result.BevelInner := bvNone;
  Result.ParentBackground := False;
  Result.ParentColor := False;
  Result.Caption := '';
  Result.Enabled := False;
  Result.Visible := False;
  Result.Color := GAMEPAD_FOCUS_COLOR_NAV;
end;

procedure TGamepadFocusRing.SetStripBounds(AStrip: TPanel; AParentForm: TCustomForm;
  ALeft, ATop, AWidth, AHeight: Integer; AColor: TColor);
begin
  if AStrip.Parent <> AParentForm then
    AStrip.Parent := AParentForm;
  AStrip.Color := AColor;
  AStrip.SetBounds(ALeft, ATop, Max(1, AWidth), Max(1, AHeight));
  AStrip.Visible := True;
  AStrip.BringToFront;
end;

procedure TGamepadFocusRing.AttachTo(ATarget: TControl; AEditMode: Boolean);
var
  TargetForm: TCustomForm;
  TopLeftScr, BotRightScr: TPoint;
  R, ClipR, VpRect: TRect;
  Walk: TWinControl;
begin
  if not Assigned(ATarget) or not ATarget.Visible then
  begin
    Hide;
    Exit;
  end;

  TargetForm := GetParentForm(ATarget);
  if not Assigned(TargetForm) then
  begin
    Hide;
    Exit;
  end;

  TopLeftScr := ATarget.ClientToScreen(Point(0, 0));
  BotRightScr := ATarget.ClientToScreen(Point(ATarget.Width, ATarget.Height));
  R.TopLeft := TargetForm.ScreenToClient(TopLeftScr);
  R.BottomRight := TargetForm.ScreenToClient(BotRightScr);

  // Clip against any enclosing TScrollBox viewport
  Walk := ATarget.Parent;
  while Assigned(Walk) and (Walk <> TargetForm) do
  begin
    if Walk is TScrollBox then
    begin
      VpRect.TopLeft := TargetForm.ScreenToClient(Walk.ClientToScreen(Point(0, 0)));
      VpRect.BottomRight := TargetForm.ScreenToClient(Walk.ClientToScreen(Point(Walk.ClientWidth, Walk.ClientHeight)));
      if IntersectRect(ClipR, R, VpRect) then
        R := ClipR
      else
      begin
        Hide;
        Exit;
      end;
    end;
    Walk := Walk.Parent;
  end;

  AttachToRect(TargetForm, R, AEditMode, nil);
  if FVisible then
    FTargetRef.Control := ATarget;
end;

procedure TGamepadFocusRing.AttachToRect(AParentForm: TCustomForm;
  const ARectInForm: TRect; AEditMode: Boolean; AClipControl: TControl);
var
  R, ClipR, VpRect: TRect;
  TL, BR: TPoint;
  T: Integer;
begin
  if not Assigned(AParentForm) then
  begin
    Hide;
    Exit;
  end;

  R := ARectInForm;
  if Assigned(AClipControl) then
  begin
    if not AClipControl.Visible then
    begin
      Hide;
      Exit;
    end;
    TL := AParentForm.ScreenToClient(AClipControl.ClientToScreen(Point(0, 0)));
    BR := AParentForm.ScreenToClient(AClipControl.ClientToScreen(
      Point(AClipControl.ClientWidth, AClipControl.ClientHeight)));
    VpRect := Rect(TL.X, TL.Y, BR.X, BR.Y);
    if IntersectRect(ClipR, R, VpRect) then
      R := ClipR
    else
    begin
      Hide;
      Exit;
    end;
  end;

  if (R.Right <= R.Left) or (R.Bottom <= R.Top) then
  begin
    Hide;
    Exit;
  end;

  if AEditMode then
    FCurrentColor := GAMEPAD_FOCUS_COLOR_EDIT
  else
    FCurrentColor := GAMEPAD_FOCUS_COLOR_NAV;

  T := GAMEPAD_RING_THICKNESS;
  SetStripBounds(FTop, AParentForm, R.Left - T, R.Top - T, (R.Right - R.Left) + 2 * T, T, FCurrentColor);
  SetStripBounds(FBottom, AParentForm, R.Left - T, R.Bottom, (R.Right - R.Left) + 2 * T, T, FCurrentColor);
  SetStripBounds(FLeft, AParentForm, R.Left - T, R.Top, T, R.Bottom - R.Top, FCurrentColor);
  SetStripBounds(FRight, AParentForm, R.Right, R.Top, T, R.Bottom - R.Top, FCurrentColor);

  FTargetRef.Control := nil;
  FTargetRect := R;
  FVisible := True;
end;

procedure TGamepadFocusRing.Hide;
begin
  FTop.Visible := False;
  FBottom.Visible := False;
  FLeft.Visible := False;
  FRight.Visible := False;
  FVisible := False;
  FTargetRef.Control := nil;
  FTargetRect := Rect(0, 0, 0, 0);
end;

function TGamepadFocusRing.OwnsControl(ACtrl: TControl): Boolean;
begin
  Result := (ACtrl = FTop) or (ACtrl = FBottom) or (ACtrl = FLeft) or (ACtrl = FRight);
end;

{ TGamepadHintBar }

constructor TGamepadHintBar.Create(AParentForm: TForm);
begin
  inherited Create;
  FIsDark := True;
  FPanel := TPanel.Create(AParentForm);
  FPanel.Parent := AParentForm;
  FPanel.Align := alBottom;
  FPanel.Height := 28;
  FPanel.BevelOuter := bvNone;
  FPanel.ParentBackground := False;
  FPanel.ParentColor := False;
  FPanel.Caption := '';
  FPanel.Visible := False;

  FLabel := TLabel.Create(FPanel);
  FLabel.Parent := FPanel;
  FLabel.Align := alClient;
  FLabel.Alignment := taCenter;
  FLabel.Layout := tlCenter;
  FLabel.Font.Size := 8;
  FLabel.Font.Style := [fsBold];
  FLabel.ShowAccelChar := False;
  ApplyTheme(True);
end;

destructor TGamepadHintBar.Destroy;
begin
  FPanel.Free;
  inherited Destroy;
end;

procedure TGamepadHintBar.ApplyTheme(AIsDark: Boolean);
begin
  FIsDark := AIsDark;
  if AIsDark then
  begin
    FPanel.Color := $00231712;
    FLabel.Font.Color := $00E8E8E8;
  end
  else
  begin
    FPanel.Color := $00E8E8E8;
    FLabel.Font.Color := $00202020;
  end;
end;

procedure TGamepadHintBar.ShowHints(const AText: string);
begin
  FLabel.Caption := AText;
  if not FPanel.Visible then
    FPanel.Visible := True;
end;

procedure TGamepadHintBar.Hide;
begin
  FPanel.Visible := False;
end;

function TGamepadHintBar.GetVisible: Boolean;
begin
  Result := Assigned(FPanel) and FPanel.Visible;
end;

function TGamepadHintBar.GetHintText: string;
begin
  if Assigned(FLabel) then
    Result := FLabel.Caption
  else
    Result := '';
end;

{ TGamepadVirtualMouse }

constructor TGamepadVirtualMouse.Create;
begin
  inherited Create;
  FX11Lib := NilHandle;
  FXtstLib := NilHandle;
  FXDisplay := nil;
  FXTestReady := False;
  FXTestChecked := False;
  FFallbackCursor := nil;
  FVirtualPos := Point(200, 200);
  FHasVirtualPos := False;
end;

destructor TGamepadVirtualMouse.Destroy;
begin
  HidePointer;
  FFallbackCursor.Free;
  if (FXDisplay <> nil) and Assigned(FXCloseDisplay) then
  begin
    FXCloseDisplay(FXDisplay);
    FXDisplay := nil;
  end;
  if FXtstLib <> NilHandle then
  begin
    UnloadLibrary(FXtstLib);
    FXtstLib := NilHandle;
  end;
  if FX11Lib <> NilHandle then
  begin
    UnloadLibrary(FX11Lib);
    FX11Lib := NilHandle;
  end;
  inherited Destroy;
end;

procedure TGamepadVirtualMouse.EnsureXTestLoaded;
begin
  if FXTestChecked then Exit;
  FXTestChecked := True;
  if (GetEnvironmentVariable('DISPLAY') = '') or (GetEnvironmentVariable('GOVERLAY_TEST') = '1') then
    Exit;

  FX11Lib := LoadLibrary('libX11.so.6');
  FXtstLib := LoadLibrary('libXtst.so.6');
  if (FX11Lib = NilHandle) or (FXtstLib = NilHandle) then
    Exit;

  Pointer(FXOpenDisplay) := GetProcedureAddress(FX11Lib, 'XOpenDisplay');
  Pointer(FXCloseDisplay) := GetProcedureAddress(FX11Lib, 'XCloseDisplay');
  Pointer(FXFlush) := GetProcedureAddress(FX11Lib, 'XFlush');
  Pointer(FXTestFakeRelativeMotionEvent) := GetProcedureAddress(FXtstLib, 'XTestFakeRelativeMotionEvent');
  Pointer(FXTestFakeButtonEvent) := GetProcedureAddress(FXtstLib, 'XTestFakeButtonEvent');

  if Assigned(FXOpenDisplay) and Assigned(FXCloseDisplay) and Assigned(FXFlush) and
     Assigned(FXTestFakeRelativeMotionEvent) and Assigned(FXTestFakeButtonEvent) then
  begin
    FXDisplay := FXOpenDisplay(nil);
    FXTestReady := (FXDisplay <> nil);
  end;
end;

procedure TGamepadVirtualMouse.EnsureFallbackPos(AActiveForm: TCustomForm);
begin
  if not Assigned(AActiveForm) then Exit;
  if not FHasVirtualPos then
  begin
    FVirtualPos := Point(AActiveForm.ClientWidth div 2, AActiveForm.ClientHeight div 2);
    FHasVirtualPos := True;
  end;
end;

procedure TGamepadVirtualMouse.UpdateFallbackCursorVisual(AActiveForm: TCustomForm; AShow: Boolean);
begin
  if not AShow or not Assigned(AActiveForm) then
  begin
    if Assigned(FFallbackCursor) then
      FFallbackCursor.Visible := False;
    Exit;
  end;

  if not Assigned(FFallbackCursor) then
  begin
    FFallbackCursor := TShape.Create(nil);
    FFallbackCursor.Shape := stCircle;
    FFallbackCursor.Width := 10;
    FFallbackCursor.Height := 10;
    FFallbackCursor.Brush.Color := GAMEPAD_FOCUS_COLOR_NAV;
    FFallbackCursor.Pen.Color := clWhite;
    FFallbackCursor.Pen.Width := 2;
    FFallbackCursor.Enabled := False;
  end;

  if FFallbackCursor.Parent <> AActiveForm then
    FFallbackCursor.Parent := AActiveForm;
  FFallbackCursor.SetBounds(FVirtualPos.X - 5, FVirtualPos.Y - 5, 10, 10);
  FFallbackCursor.Visible := True;
  FFallbackCursor.BringToFront;
end;

procedure TGamepadVirtualMouse.MoveBy(ARightX, ARightY: Single; AActiveForm: TCustomForm);
var
  Mag, Speed: Single;
  DX, DY: Integer;
begin
  Mag := Sqrt(ARightX * ARightX + ARightY * ARightY);
  if Mag < GAMEPAD_RSTICK_DEADZONE then
    Exit;

  Speed := 14.0 * Mag;
  DX := Round((ARightX / Mag) * Speed);
  DY := Round((ARightY / Mag) * Speed);
  if (DX = 0) and (DY = 0) then
    Exit;

  EnsureXTestLoaded;
  if FXTestReady and (FXDisplay <> nil) then
  begin
    FXTestFakeRelativeMotionEvent(FXDisplay, DX, DY, 0);
    FXFlush(FXDisplay);
    UpdateFallbackCursorVisual(AActiveForm, False);
  end
  else if Assigned(AActiveForm) then
  begin
    EnsureFallbackPos(AActiveForm);
    FVirtualPos.X := EnsureRange(FVirtualPos.X + DX, 0, Max(1, AActiveForm.ClientWidth - 1));
    FVirtualPos.Y := EnsureRange(FVirtualPos.Y + DY, 0, Max(1, AActiveForm.ClientHeight - 1));
    UpdateFallbackCursorVisual(AActiveForm, True);
  end;
end;

procedure TGamepadVirtualMouse.DispatchFallbackClick(AActiveForm: TCustomForm; ARightClick: Boolean);
var
  Target: TControl;
  ScrPt, LocalPt: TPoint;
begin
  if not Assigned(AActiveForm) then Exit;
  EnsureFallbackPos(AActiveForm);
  Target := AActiveForm.ControlAtPos(FVirtualPos, [capfRecursive, capfOnlyClientAreas, capfAllowWinControls]);
  if not Assigned(Target) then Exit;

  if ARightClick then
  begin
    if Assigned(TControlCrack(Target).PopupMenu) then
    begin
      ScrPt := AActiveForm.ClientToScreen(FVirtualPos);
      TControlCrack(Target).PopupMenu.Popup(ScrPt.X, ScrPt.Y);
    end;
  end
  else
  begin
    if Target is TToggleSwitch then
      TToggleSwitch(Target).Checked := not TToggleSwitch(Target).Checked
    else if Target is TCheckBox then
      TCheckBox(Target).Checked := not TCheckBox(Target).Checked
    else if Target is TRadioButton then
      TRadioButton(Target).Checked := True
    else if Assigned(TControlCrack(Target).OnClick) then
      TControlCrack(Target).OnClick(Target)
    else
    begin
      LocalPt := Target.ScreenToClient(AActiveForm.ClientToScreen(FVirtualPos));
      TControlCrack(Target).MouseDown(mbLeft, [], LocalPt.X, LocalPt.Y);
      TControlCrack(Target).MouseUp(mbLeft, [], LocalPt.X, LocalPt.Y);
    end;
  end;
end;

procedure TGamepadVirtualMouse.ClickLeft(AActiveForm: TCustomForm);
begin
  EnsureXTestLoaded;
  if FXTestReady and (FXDisplay <> nil) then
  begin
    FXTestFakeButtonEvent(FXDisplay, 1, 1, 0);
    FXTestFakeButtonEvent(FXDisplay, 1, 0, 0);
    FXFlush(FXDisplay);
  end
  else
    DispatchFallbackClick(AActiveForm, False);
end;

procedure TGamepadVirtualMouse.ClickRight(AActiveForm: TCustomForm);
begin
  EnsureXTestLoaded;
  if FXTestReady and (FXDisplay <> nil) then
  begin
    FXTestFakeButtonEvent(FXDisplay, 3, 1, 0);
    FXTestFakeButtonEvent(FXDisplay, 3, 0, 0);
    FXFlush(FXDisplay);
  end
  else
    DispatchFallbackClick(AActiveForm, True);
end;

procedure TGamepadVirtualMouse.HidePointer;
begin
  if Assigned(FFallbackCursor) then
    FFallbackCursor.Visible := False;
end;

function TGamepadVirtualMouse.OwnsControl(ACtrl: TControl): Boolean;
begin
  Result := Assigned(FFallbackCursor) and (ACtrl = FFallbackCursor);
end;

{ TGamepadNavManager }

constructor TGamepadNavManager.Create(AMainForm: TForm);
begin
  inherited Create;
  FMainForm := AMainForm;
  FEnabled := True;
  FFocusRef := TGamepadControlRef.Create(nil);
  FVirtualProviders := TList.Create;
  FVirtualFocusProvider := nil;
  FVirtualFocusKey := '';
  FEditMode := False;
  FVirtualMouseActive := False;
  FGamepadActive := False;
  FActiveWindowOverride := -1;
  FApplicationActiveOverride := -1;
  FSimulateNoActiveFormForTest := False;
  FLastVirtualKeyboardTriggered := False;
  FSimulatedHandheldForTest := -1;

  FFocusRing := TGamepadFocusRing.Create(nil);
  FHintBar := TGamepadHintBar.Create(AMainForm);
  FVirtualMouse := TGamepadVirtualMouse.Create;
end;

destructor TGamepadNavManager.Destroy;
begin
  FVirtualMouse.Free;
  FHintBar.Free;
  FFocusRing.Free;
  FFocusRef.Free;
  FVirtualProviders.Free;
  inherited Destroy;
end;

procedure TGamepadNavManager.SetEnabled(AValue: Boolean);
begin
  FEnabled := AValue;
  if not FEnabled then
  begin
    FEditMode := False;
    FVirtualMouseActive := False;
    FFocusRing.Hide;
    FHintBar.Hide;
    FVirtualMouse.HidePointer;
  end;
end;

function TGamepadNavManager.GetFocusedControl: TControl;
begin
  Result := FFocusRef.Control;
end;

procedure TGamepadNavManager.ClearCurrentFocus;
begin
  FFocusRef.Control := nil;
  FVirtualFocusProvider := nil;
  FVirtualFocusKey := '';
end;

procedure TGamepadNavManager.SetFocusedControl(AValue: TControl);
begin
  if AValue = nil then
    ClearCurrentFocus
  else
  begin
    FVirtualFocusProvider := nil;
    FVirtualFocusKey := '';
    FFocusRef.Control := AValue;
  end;
end;

procedure TGamepadNavManager.SetCurrentFocusObject(ATarget: TObject);
begin
  if ATarget is TControl then
    SetFocusedControl(TControl(ATarget))
  else if ATarget is TGamepadVirtualTarget then
  begin
    FFocusRef.Control := nil;
    FVirtualFocusProvider := TGamepadVirtualTarget(ATarget).Provider;
    FVirtualFocusKey := TGamepadVirtualTarget(ATarget).Key;
  end
  else
    ClearCurrentFocus;
end;

function TGamepadNavManager.GetFocusedVirtualTarget: TGamepadVirtualTarget;
begin
  Result := nil;
  if Assigned(FVirtualFocusProvider) and (FVirtualFocusKey <> '') then
    Result := FVirtualFocusProvider.FindTarget(FVirtualFocusKey);
end;

function TGamepadNavManager.GetFocusedVirtualTargetKey: string;
begin
  Result := FVirtualFocusKey;
end;

function TGamepadNavManager.IsApplicationActive: Boolean;
var
  AppActive, HasActiveForm, MainVisible: Boolean;
begin
  if FActiveWindowOverride = 0 then Exit(False);
  if FActiveWindowOverride = 1 then Exit(True);
  // LCL leaves Screen.ActiveForm nil until a native control receives focus.
  // The initial Library tab has no focused native control, but the visible
  // main form is still the active application window.
  AppActive := Assigned(Application) and Application.Active;
  if FApplicationActiveOverride = 0 then
    AppActive := False
  else if FApplicationActiveOverride = 1 then
    AppActive := True;
  HasActiveForm := Assigned(Screen) and Assigned(Screen.ActiveForm);
  if FSimulateNoActiveFormForTest then
    HasActiveForm := False;
  MainVisible := Assigned(FMainForm) and FMainForm.Visible;
  Result := IsApplicationWindowActive(AppActive, HasActiveForm, MainVisible);
end;

function TGamepadNavManager.IsMainForm(AForm: TCustomForm): Boolean;
begin
  Result := (AForm = FMainForm);
end;

function TGamepadNavManager.GetActiveTargetForm: TCustomForm;
begin
  if Assigned(Screen) and Assigned(Screen.ActiveForm) and
     Screen.ActiveForm.Visible and
     ((FActiveWindowOverride <> 1) or (fsModal in Screen.ActiveForm.FormState)) then
    Result := Screen.ActiveForm
  else
    Result := FMainForm;
end;

function TGamepadNavManager.IsControlAliveAndVisible(ACtrl: TControl): Boolean;
var
  W: TWinControl;
begin
  Result := False;
  if not Assigned(ACtrl) then Exit;
  if not ACtrl.Visible or not ACtrl.Enabled then Exit;
  if (ACtrl.Width <= 0) or (ACtrl.Height <= 0) then Exit;

  W := ACtrl.Parent;
  while Assigned(W) do
  begin
    if W is TTabSheet then
    begin
      if Assigned(TTabSheet(W).PageControl) and (TTabSheet(W).PageControl.ActivePage <> W) then
        Exit;
    end
    else if (W <> FMainForm) and ((not W.Visible) or (not W.Enabled)) then
      Exit;
    W := W.Parent;
  end;
  Result := True;
end;

function TGamepadNavManager.IsVirtualTargetValid(ATarget: TGamepadVirtualTarget;
  ARefForm: TCustomForm): Boolean;
var
  R: TRect;
begin
  Result := False;
  if not Assigned(ATarget) or not Assigned(ARefForm) then Exit;
  if not Assigned(ATarget.Anchor) then Exit;
  if not IsControlAliveAndVisible(ATarget.Anchor) then Exit;
  if GetParentForm(ATarget.Anchor) <> ARefForm then Exit;
  if not ATarget.IsEnabled then Exit;
  R := GetVirtualTargetRectInForm(ATarget, ARefForm);
  Result := (R.Right > R.Left) and (R.Bottom > R.Top);
end;

function TGamepadNavManager.IsClickableCustomPanel(ACtrl: TControl): Boolean;
var
  GF: Tgoverlayform;
  i: Integer;
begin
  Result := False;
  if not (ACtrl is TPanel) then Exit;

  if Assigned(FMainForm) and (FMainForm is Tgoverlayform) then
  begin
    GF := Tgoverlayform(FMainForm);
    for i := 0 to High(GF.FNavItems) do
      if GF.FNavItems[i] = ACtrl then Exit(True);

    if Assigned(GF.FCardPanels) and (GF.FCardPanels.IndexOf(ACtrl) >= 0) then
      Exit(True);

    for i := 0 to High(GF.FPresetLayoutCards) do
      if GF.FPresetLayoutCards[i] = ACtrl then Exit(True);
  end;

  if Assigned(TControlCrack(ACtrl).OnClick) and (ACtrl.Cursor = crHandPoint) then
    Result := True;
end;

function TGamepadNavManager.IsFocusableControl(ACtrl: TControl): Boolean;
begin
  Result := False;
  if not Assigned(ACtrl) then Exit;
  if FFocusRing.OwnsControl(ACtrl) or FVirtualMouse.OwnsControl(ACtrl) or
     (ACtrl = FHintBar.Panel) then
    Exit;
  if not ACtrl.Visible or not ACtrl.Enabled then Exit;
  if (ACtrl.Width <= 0) or (ACtrl.Height <= 0) then Exit;
  // Graphic children (image/label) of an already-focusable panel are part
  // of that panel's target, not separate stops (e.g. mural theme cards).
  if (ACtrl is TGraphicControl) and (ACtrl.Parent is TWinControl) and
     IsFocusableControl(TControl(ACtrl.Parent)) then Exit;

  if (ACtrl is TCustomButton) or
     (ACtrl is TSpeedButton) or
     (ACtrl is TCheckBox) or
     (ACtrl is TRadioButton) or
     (ACtrl is TTrackBar) or
     (ACtrl is TComboBox) or
     (ACtrl is TCustomEdit) or
     (ACtrl is TSpinEdit) or
     (ACtrl is TToggleSwitch) or
     IsClickableCustomPanel(ACtrl) then
    Result := True;
end;

procedure TGamepadNavManager.CollectFocusableControls(ARoot: TWinControl; AList: TList);
var
  i: Integer;
  Child: TControl;
  PG: TPageControl;
begin
  if not Assigned(ARoot) or not Assigned(AList) then Exit;
  if (ARoot <> FMainForm) and ((not ARoot.Visible) or (not ARoot.Enabled)) then Exit;
  if (ARoot = FHintBar.Panel) or FFocusRing.OwnsControl(ARoot) then Exit;

  if ARoot is TPageControl then
  begin
    PG := TPageControl(ARoot);
    if Assigned(PG.ActivePage) then
      CollectFocusableControls(PG.ActivePage, AList);
    Exit;
  end;

  for i := 0 to ARoot.ControlCount - 1 do
  begin
    Child := ARoot.Controls[i];
    if not Child.Visible or not Child.Enabled then Continue;
    if IsFocusableControl(Child) then
      AList.Add(Child);
    if Child is TWinControl then
      CollectFocusableControls(TWinControl(Child), AList);
  end;
end;

procedure TGamepadNavManager.RegisterFocusProvider(AProvider: TGamepadFocusProvider);
begin
  if not Assigned(AProvider) or not Assigned(FVirtualProviders) then Exit;
  if FVirtualProviders.IndexOf(AProvider) < 0 then
    FVirtualProviders.Add(AProvider);
end;

procedure TGamepadNavManager.UnregisterFocusProvider(AProvider: TGamepadFocusProvider);
begin
  if not Assigned(AProvider) or not Assigned(FVirtualProviders) then Exit;
  if FVirtualFocusProvider = AProvider then
  begin
    ClearCurrentFocus;
    FEditMode := False;
    if FGamepadActive then
      RefreshFocusVisuals;
  end;
  FVirtualProviders.Remove(AProvider);
end;

procedure TGamepadNavManager.CollectVirtualTargets(ARefForm: TCustomForm; AList: TList);
var
  i, j: Integer;
  PT: TList;
  Provider: TGamepadFocusProvider;
  Target: TGamepadVirtualTarget;
begin
  if not Assigned(ARefForm) or not Assigned(AList) or not Assigned(FVirtualProviders) then Exit;
  PT := TList.Create;
  try
    for i := 0 to FVirtualProviders.Count - 1 do
    begin
      Provider := TGamepadFocusProvider(FVirtualProviders[i]);
      PT.Clear;
      Provider.CollectTargets(PT);
      for j := 0 to PT.Count - 1 do
      begin
        Target := TGamepadVirtualTarget(PT[j]);
        if IsVirtualTargetValid(Target, ARefForm) then
          AList.Add(Target);
      end;
    end;
  finally
    PT.Free;
  end;
end;

procedure TGamepadNavManager.CollectFocusTargets(ARefForm: TCustomForm; AList: TList);
begin
  if not Assigned(ARefForm) or not Assigned(AList) then Exit;
  CollectFocusableControls(ARefForm, AList);
  CollectVirtualTargets(ARefForm, AList);
end;

function TGamepadNavManager.GetControlRectInForm(ACtrl: TControl; ARefForm: TCustomForm): TRect;
var
  TL, BR: TPoint;
begin
  if not Assigned(ACtrl) or not Assigned(ARefForm) then
  begin
    Result := Rect(0, 0, 0, 0);
    Exit;
  end;
  TL := ARefForm.ScreenToClient(ACtrl.ClientToScreen(Point(0, 0)));
  BR := ARefForm.ScreenToClient(ACtrl.ClientToScreen(Point(ACtrl.Width, ACtrl.Height)));
  Result := Rect(TL.X, TL.Y, BR.X, BR.Y);
end;

function TGamepadNavManager.GetVirtualTargetRectInForm(ATarget: TGamepadVirtualTarget;
  ARefForm: TCustomForm): TRect;
var
  R: TRect;
  TL, BR: TPoint;
begin
  Result := Rect(0, 0, 0, 0);
  if not Assigned(ATarget) or not Assigned(ATarget.Anchor) or not Assigned(ARefForm) then Exit;
  R := ATarget.GetBounds;
  if (R.Right <= R.Left) or (R.Bottom <= R.Top) then Exit;
  TL := ARefForm.ScreenToClient(ATarget.Anchor.ClientToScreen(R.TopLeft));
  BR := ARefForm.ScreenToClient(ATarget.Anchor.ClientToScreen(R.BottomRight));
  Result := Rect(TL.X, TL.Y, BR.X, BR.Y);
end;

function TGamepadNavManager.GetTargetRectInForm(ATarget: TObject;
  ARefForm: TCustomForm): TRect;
begin
  Result := Rect(0, 0, 0, 0);
  if ATarget is TControl then
    Result := GetControlRectInForm(TControl(ATarget), ARefForm)
  else if ATarget is TGamepadVirtualTarget then
    Result := GetVirtualTargetRectInForm(TGamepadVirtualTarget(ATarget), ARefForm);
end;

function TGamepadNavManager.FindBestNeighborObject(ACurrent: TObject;
  ADir: TGamepadAction; ACandidates: TList; ARefForm: TCustomForm): TObject;
var
  CurR, CandR: TRect;
  CurCX, CurCY, CandCX, CandCY: Double;
  PrimaryDist, CrossDist, Score, BestScore: Double;
  i: Integer;
  Cand: TObject;
  ValidDir: Boolean;
begin
  Result := nil;
  if not Assigned(ACurrent) or not Assigned(ACandidates) or not Assigned(ARefForm) then Exit;

  CurR := GetTargetRectInForm(ACurrent, ARefForm);
  CurCX := (CurR.Left + CurR.Right) * 0.5;
  CurCY := (CurR.Top + CurR.Bottom) * 0.5;
  BestScore := 1e18;

  for i := 0 to ACandidates.Count - 1 do
  begin
    Cand := TObject(ACandidates[i]);
    if Cand = ACurrent then Continue;

    CandR := GetTargetRectInForm(Cand, ARefForm);
    CandCX := (CandR.Left + CandR.Right) * 0.5;
    CandCY := (CandR.Top + CandR.Bottom) * 0.5;

    ValidDir := False;
    PrimaryDist := 0;
    CrossDist := 0;

    case ADir of
      gaUp:
        if CandCY < CurCY - 2.0 then
        begin
          ValidDir := True;
          PrimaryDist := CurCY - CandCY;
          CrossDist := Abs(CandCX - CurCX);
        end;
      gaDown:
        if CandCY > CurCY + 2.0 then
        begin
          ValidDir := True;
          PrimaryDist := CandCY - CurCY;
          CrossDist := Abs(CandCX - CurCX);
        end;
      gaLeft:
        if CandCX < CurCX - 2.0 then
        begin
          ValidDir := True;
          PrimaryDist := CurCX - CandCX;
          CrossDist := Abs(CandCY - CurCY);
        end;
      gaRight:
        if CandCX > CurCX + 2.0 then
        begin
          ValidDir := True;
          PrimaryDist := CandCX - CurCX;
          CrossDist := Abs(CandCY - CurCY);
        end;
    end;

    if ValidDir then
    begin
      Score := PrimaryDist + 2.5 * CrossDist;
      if Score < BestScore then
      begin
        BestScore := Score;
        Result := Cand;
      end;
    end;
  end;
end;

function TGamepadNavManager.FindBestNeighbor(ACurrent: TControl; ADir: TGamepadAction;
  ACandidates: TList; ARefForm: TCustomForm): TControl;
begin
  Result := TControl(FindBestNeighborObject(ACurrent, ADir, ACandidates, ARefForm));
end;

function TGamepadNavManager.FindInitialTargetInList(ACandidates: TList;
  ARefForm: TCustomForm): TObject;
var
  i: Integer;
  Cand, Best: TObject;
  R: TRect;
  Score, BestScore: Double;
begin
  Result := nil;
  if not Assigned(ACandidates) or not Assigned(ARefForm) then Exit;
  Best := nil;
  BestScore := 1e18;
  for i := 0 to ACandidates.Count - 1 do
  begin
    Cand := TObject(ACandidates[i]);
    R := GetTargetRectInForm(Cand, ARefForm);
    Score := R.Top * 1.5 + R.Left;
    if Score < BestScore then
    begin
      BestScore := Score;
      Best := Cand;
    end;
  end;
  Result := Best;
end;

function TGamepadNavManager.FindVirtualTargetInList(ACandidates: TList;
  AProvider: TGamepadFocusProvider;
  const AKey: string): TGamepadVirtualTarget;
var
  i: Integer;
  T: TGamepadVirtualTarget;
begin
  Result := nil;
  if not Assigned(ACandidates) or not Assigned(AProvider) then Exit;
  for i := 0 to ACandidates.Count - 1 do
    if TObject(ACandidates[i]) is TGamepadVirtualTarget then
    begin
      T := TGamepadVirtualTarget(ACandidates[i]);
      if (T.Provider = AProvider) and (T.Key = AKey) then
      begin
        Result := T;
        Exit;
      end;
    end;
end;

function TGamepadNavManager.HasCurrentFocus: Boolean;
begin
  Result := Assigned(CurrentFocus) or
    (Assigned(FVirtualFocusProvider) and (FVirtualFocusKey <> ''));
end;

function TGamepadNavManager.FindInitialTarget(ARefForm: TCustomForm): TObject;
var
  List: TList;
begin
  Result := nil;
  if not Assigned(ARefForm) then Exit;
  List := TList.Create;
  try
    CollectFocusTargets(ARefForm, List);
    Result := FindInitialTargetInList(List, ARefForm);
  finally
    List.Free;
  end;
end;

function TGamepadNavManager.FindInitialControl(ARefForm: TCustomForm): TControl;
var
  Obj: TObject;
begin
  Result := nil;
  Obj := FindInitialTarget(ARefForm);
  if Obj is TControl then
    Result := TControl(Obj);
end;

procedure TGamepadNavManager.ScrollControlIntoView(ACtrl: TControl);
var
  Walk: TWinControl;
  SB: TScrollBox;
  CtrlTL, CtrlBR, VpTL, VpBR: TPoint;
  Margin: Integer;
begin
  if not Assigned(ACtrl) then Exit;
  Margin := 24;
  Walk := ACtrl.Parent;
  while Assigned(Walk) do
  begin
    if Walk is TScrollBox then
    begin
      SB := TScrollBox(Walk);
      CtrlTL := ACtrl.ClientToScreen(Point(0, 0));
      CtrlBR := ACtrl.ClientToScreen(Point(ACtrl.Width, ACtrl.Height));
      VpTL := SB.ClientToScreen(Point(0, 0));
      VpBR := SB.ClientToScreen(Point(SB.ClientWidth, SB.ClientHeight));

      if CtrlTL.Y < VpTL.Y + Margin then
        SB.VertScrollBar.Position := Max(0, SB.VertScrollBar.Position - (VpTL.Y + Margin - CtrlTL.Y))
      else if CtrlBR.Y > VpBR.Y - Margin then
        SB.VertScrollBar.Position := SB.VertScrollBar.Position + (CtrlBR.Y - (VpBR.Y - Margin));

      if CtrlTL.X < VpTL.X + Margin then
        SB.HorzScrollBar.Position := Max(0, SB.HorzScrollBar.Position - (VpTL.X + Margin - CtrlTL.X))
      else if CtrlBR.X > VpBR.X - Margin then
        SB.HorzScrollBar.Position := SB.HorzScrollBar.Position + (CtrlBR.X - (VpBR.X - Margin));
    end;
    Walk := Walk.Parent;
  end;
end;

function TGamepadNavManager.StepEditControl(ADir: TGamepadAction): Boolean;
var
  TB: TTrackBar;
  CB: TComboBox;
  SE: TSpinEdit;
  StepSize, NewVal: Integer;
begin
  Result := False;
  if not Assigned(CurrentFocus) then Exit;

  if CurrentFocus is TTrackBar then
  begin
    TB := TTrackBar(CurrentFocus);
    StepSize := Max(1, TB.PageSize);
    if (TB.Max - TB.Min) <= 20 then
      StepSize := 1;
    NewVal := TB.Position;
    case ADir of
      gaRight, gaUp:   NewVal := Min(TB.Max, TB.Position + StepSize);
      gaLeft, gaDown:  NewVal := Max(TB.Min, TB.Position - StepSize);
    else
      Exit(False);
    end;
    if NewVal <> TB.Position then
    begin
      TB.Position := NewVal;
      if Assigned(TB.OnChange) then
        TB.OnChange(TB);
    end;
    Exit(True);
  end
  else if CurrentFocus is TComboBox then
  begin
    CB := TComboBox(CurrentFocus);
    if CB.Items.Count = 0 then Exit(True);
    NewVal := CB.ItemIndex;
    case ADir of
      gaRight, gaDown: NewVal := Min(CB.Items.Count - 1, Max(0, CB.ItemIndex) + 1);
      gaLeft, gaUp:    NewVal := Max(0, CB.ItemIndex - 1);
    else
      Exit(False);
    end;
    if NewVal <> CB.ItemIndex then
    begin
      CB.ItemIndex := NewVal;
      if Assigned(CB.OnChange) then
        CB.OnChange(CB);
    end;
    Exit(True);
  end
  else if CurrentFocus is TSpinEdit then
  begin
    SE := TSpinEdit(CurrentFocus);
    NewVal := SE.Value;
    case ADir of
      gaRight, gaUp:  NewVal := Min(SE.MaxValue, SE.Value + Max(1, SE.Increment));
      gaLeft, gaDown: NewVal := Max(SE.MinValue, SE.Value - Max(1, SE.Increment));
    else
      Exit(False);
    end;
    if NewVal <> SE.Value then
    begin
      SE.Value := NewVal;
      if Assigned(SE.OnChange) then
        SE.OnChange(SE);
    end;
    Exit(True);
  end;
end;

procedure TGamepadNavManager.TriggerSteamOSVirtualKeyboard;
var
  IsHandheld: Boolean;
  Proc: TProcess;
begin
  if FSimulatedHandheldForTest = 1 then
    IsHandheld := True
  else if FSimulatedHandheldForTest = 0 then
    IsHandheld := False
  else
    IsHandheld := systemdetector.IsHandheldOrAPU;

  if not IsHandheld then Exit;
  FLastVirtualKeyboardTriggered := True;

  if GetEnvironmentVariable('GOVERLAY_TEST') = '1' then
    Exit;

  try
    Proc := TProcess.Create(nil);
    try
      Proc.Executable := 'xdg-open';
      Proc.Parameters.Add('steam://open/keyboard');
      Proc.Options := [poNoConsole];
      Proc.Execute;
    finally
      Proc.Free;
    end;
  except
    // Non-fatal if xdg-open is unavailable
  end;
end;

function TGamepadNavManager.ActivateControl(ACtrl: TControl): Boolean;
begin
  Result := False;
  if not Assigned(ACtrl) then Exit;

  if (ACtrl is TTrackBar) or (ACtrl is TComboBox) or (ACtrl is TSpinEdit) then
  begin
    FEditMode := not FEditMode;
    Exit(True);
  end;

  if ACtrl is TCustomEdit then
  begin
    if TWinControl(ACtrl).CanFocus then
      TWinControl(ACtrl).SetFocus;
    TriggerSteamOSVirtualKeyboard;
    Exit(True);
  end;

  if ACtrl is TToggleSwitch then
  begin
    TToggleSwitch(ACtrl).Checked := not TToggleSwitch(ACtrl).Checked;
    Exit(True);
  end;

  if ACtrl is TCheckBox then
  begin
    TCheckBox(ACtrl).Checked := not TCheckBox(ACtrl).Checked;
    Exit(True);
  end;

  if ACtrl is TRadioButton then
  begin
    TRadioButton(ACtrl).Checked := True;
    if Assigned(TRadioButton(ACtrl).OnClick) then
      TRadioButton(ACtrl).OnClick(ACtrl);
    Exit(True);
  end;

  if ACtrl is TCustomButton then
  begin
    TCustomButton(ACtrl).Click;
    Exit(True);
  end;

  if ACtrl is TSpeedButton then
  begin
    TSpeedButton(ACtrl).Click;
    Exit(True);
  end;

  if Assigned(TControlCrack(ACtrl).OnClick) then
  begin
    TControlCrack(ACtrl).OnClick(ACtrl);
    Exit(True);
  end;
end;

function TGamepadNavManager.HandleBackAction: Boolean;
var
  ActiveForm: TCustomForm;
  GF: Tgoverlayform;
begin
  if FEditMode then
  begin
    FEditMode := False;
    Exit(True);
  end;

  ActiveForm := GetActiveTargetForm;
  if Assigned(ActiveForm) and not IsMainForm(ActiveForm) then
  begin
    ActiveForm.ModalResult := mrCancel;
    ActiveForm.Close;
    CurrentFocus := nil;
    Exit(True);
  end;

  if Assigned(CurrentFocus) and (CurrentFocus is TCustomEdit) then
  begin
    if Assigned(FMainForm) and FMainForm.CanFocus then
      FMainForm.SetFocus;
    Exit(True);
  end;

  if Assigned(FMainForm) and (FMainForm is Tgoverlayform) then
  begin
    GF := Tgoverlayform(FMainForm);
    // If focused in content area, jump back to active sidebar nav item
    if (GF.FNavActive >= 0) and (GF.FNavActive < Length(GF.FNavItems)) and
       Assigned(GF.FNavItems[GF.FNavActive]) and
       (CurrentFocus <> GF.FNavItems[GF.FNavActive]) then
    begin
      CurrentFocus := GF.FNavItems[GF.FNavActive];
      Exit(True);
    end;
    // If inside a game profile, exit back to Games tab
    if GF.FActiveGameName <> '' then
    begin
      GF.gamesLabelClick(nil);
      if (Length(GF.FNavItems) > 0) and Assigned(GF.FNavItems[0]) then
        CurrentFocus := GF.FNavItems[0];
      Exit(True);
    end;
  end;

  Result := False;
end;

function TGamepadNavManager.SwitchSubTab(ADelta: Integer): Boolean;
var
  GF: Tgoverlayform;
  PG: TPageControl;
  VisPages: array of TTabSheet;
  i, CurIdx, NextIdx: Integer;
begin
  Result := False;
  if not Assigned(FMainForm) or not (FMainForm is Tgoverlayform) then Exit;
  GF := Tgoverlayform(FMainForm);
  PG := GF.goverlayPageControl;
  if not Assigned(PG) or not PG.Visible or not PG.ShowTabs then Exit;

  SetLength(VisPages, 0);
  CurIdx := -1;
  for i := 0 to PG.PageCount - 1 do
  begin
    if PG.Pages[i].TabVisible then
    begin
      if PG.Pages[i] = PG.ActivePage then
        CurIdx := Length(VisPages);
      SetLength(VisPages, Length(VisPages) + 1);
      VisPages[High(VisPages)] := PG.Pages[i];
    end;
  end;

  if Length(VisPages) <= 1 then Exit;
  if CurIdx < 0 then CurIdx := 0;
  NextIdx := (CurIdx + ADelta + Length(VisPages)) mod Length(VisPages);
  if NextIdx <> CurIdx then
  begin
    PG.ActivePage := VisPages[NextIdx];
    if Assigned(PG.OnChange) then
      PG.OnChange(PG);
    FEditMode := False;
    SetCurrentFocusObject(FindInitialTarget(FMainForm));
    Result := True;
  end;
end;

function TGamepadNavManager.HandleQuickToggle: Boolean;
begin
  Result := False;
  if Assigned(CurrentFocus) and (CurrentFocus is TToggleSwitch) and
     TToggleSwitch(CurrentFocus).HasGraphButton then
  begin
    TToggleSwitch(CurrentFocus).GraphActive := not TToggleSwitch(CurrentFocus).GraphActive;
    if Assigned(TToggleSwitch(CurrentFocus).OnGraphClick) then
      TToggleSwitch(CurrentFocus).OnGraphClick(CurrentFocus);
    Exit(True);
  end;

  // Sidebar tool toggle buttons were removed; ON/OFF toggling lives in the Profile Hub.
end;

function TGamepadNavManager.HandleContextMenu: Boolean;
var
  GF: Tgoverlayform;
  ScrPt: TPoint;
begin
  Result := False;
  if Assigned(CurrentFocus) and Assigned(TControlCrack(CurrentFocus).PopupMenu) then
  begin
    ScrPt := CurrentFocus.ClientToScreen(Point(CurrentFocus.Width div 2, CurrentFocus.Height div 2));
    TControlCrack(CurrentFocus).PopupMenu.Popup(ScrPt.X, ScrPt.Y);
    Exit(True);
  end;
  if Assigned(FMainForm) and (FMainForm is Tgoverlayform) then
  begin
    GF := Tgoverlayform(FMainForm);
    if Assigned(GF.FFADock) and GF.FFADock.Visible then
    begin
      GF.DockMenuClick(nil);
      Exit(True);
    end;
  end;
end;

procedure TGamepadNavManager.RefreshFocusVisuals;
var
  Target: TGamepadVirtualTarget;
  TargetForm: TCustomForm;
  R: TRect;
begin
  if not FEnabled or FVirtualMouseActive or not FGamepadActive then
  begin
    FFocusRing.Hide;
    Exit;
  end;

  if Assigned(FVirtualFocusProvider) then
  begin
    Target := GetFocusedVirtualTarget;
    if Assigned(Target) and Assigned(Target.Anchor) and Target.IsEnabled and
       IsControlAliveAndVisible(Target.Anchor) then
    begin
      Target.EnsureVisible;
      TargetForm := GetParentForm(Target.Anchor);
      if Assigned(TargetForm) then
      begin
        R := GetVirtualTargetRectInForm(Target, TargetForm);
        FFocusRing.AttachToRect(TargetForm, R, FEditMode, Target.Anchor);
        Exit;
      end;
    end;
    FFocusRing.Hide;
    Exit;
  end;

  if Assigned(CurrentFocus) and IsControlAliveAndVisible(CurrentFocus) then
  begin
    ScrollControlIntoView(CurrentFocus);
    FFocusRing.AttachTo(CurrentFocus, FEditMode);
  end
  else
    FFocusRing.Hide;
end;

procedure TGamepadNavManager.UpdateHintBarText;
var
  Txt: string;
begin
  if not FEnabled or not FGamepadActive then
  begin
    FHintBar.Hide;
    Exit;
  end;

  if FVirtualMouseActive then
    Txt := '[RS] Cursor   [RT/R3] Left Click   [LT] Right Click   [D-Pad] Focus Mode'
  else if FEditMode then
    Txt := '[Left/Right] Adjust   [A/B] Done'
  else if Assigned(GetFocusedVirtualTarget) then
    Txt := '[A] Toggle   [B] Back   [LB/RB] Sub-tabs   [Start] Save   [RS] Mouse'
  else if Assigned(CurrentFocus) and ((CurrentFocus is TTrackBar) or (CurrentFocus is TComboBox) or (CurrentFocus is TSpinEdit)) then
    Txt := '[A] Edit   [B] Back   [LB/RB] Sub-tabs   [Start] Save   [RS] Mouse'
  else if Assigned(CurrentFocus) and (CurrentFocus is TCustomEdit) then
    Txt := '[A] Keyboard   [B] Unfocus   [LB/RB] Sub-tabs   [RS] Mouse'
  else
    Txt := '[A] Select   [B] Back   [LB/RB] Sub-tabs   [X] Toggle   [Start] Save   [RS] Mouse';

  FHintBar.ShowHints(Txt);
end;

function TGamepadNavManager.HandleAction(AAction: TGamepadAction): Boolean;
var
  ActiveForm: TCustomForm;
  Candidates: TList;
  TempList: TList;
  CurrentObj, NextObj: TObject;
  Target: TGamepadVirtualTarget;
  GF: Tgoverlayform;
begin
  Result := False;
  if (not FEnabled) or (not IsApplicationActive) or (AAction = gaNone) then
    Exit(False);

  FGamepadActive := True;
  ActiveForm := GetActiveTargetForm;

  // Virtual mouse click actions
  if FVirtualMouseActive then
  begin
    if AAction = gaMouseLeftClick then
    begin
      FVirtualMouse.ClickLeft(ActiveForm);
      UpdateHintBarText;
      Exit(True);
    end
    else if AAction = gaMouseRightClick then
    begin
      FVirtualMouse.ClickRight(ActiveForm);
      UpdateHintBarText;
      Exit(True);
    end
    else if AAction in [gaUp, gaDown, gaLeft, gaRight] then
    begin
      // D-Pad or Left Stick exits virtual mouse back to spatial focus mode
      FVirtualMouseActive := False;
      FVirtualMouse.HidePointer;
    end;
  end;

  // Ensure focused target is still valid on the active form
  if Assigned(FVirtualFocusProvider) then
  begin
    TempList := TList.Create;
    try
      FVirtualFocusProvider.CollectTargets(TempList);
      Target := FVirtualFocusProvider.FindTarget(FVirtualFocusKey);
      if not IsVirtualTargetValid(Target, ActiveForm) then
      begin
        ClearCurrentFocus;
        FEditMode := False;
      end;
    finally
      TempList.Free;
    end;
  end
  else if not IsControlAliveAndVisible(CurrentFocus) or
          (GetParentForm(CurrentFocus) <> ActiveForm) then
  begin
    ClearCurrentFocus;
    FEditMode := False;
  end;

  // Edit mode stepping for TrackBar / ComboBox / SpinEdit
  if FEditMode then
  begin
    if AAction in [gaUp, gaDown, gaLeft, gaRight] then
    begin
      Result := StepEditControl(AAction);
      RefreshFocusVisuals;
      UpdateHintBarText;
      Exit;
    end
    else if AAction in [gaConfirm, gaBack] then
    begin
      FEditMode := False;
      RefreshFocusVisuals;
      UpdateHintBarText;
      Exit(True);
    end;
  end;

  case AAction of
    gaUp, gaDown, gaLeft, gaRight:
      begin
        Candidates := TList.Create;
        try
          CollectFocusTargets(ActiveForm, Candidates);
          if Assigned(FVirtualFocusProvider) then
            CurrentObj := FindVirtualTargetInList(Candidates, FVirtualFocusProvider, FVirtualFocusKey)
          else
            CurrentObj := CurrentFocus;

          if not Assigned(CurrentObj) then
          begin
            ClearCurrentFocus;
            SetCurrentFocusObject(FindInitialTargetInList(Candidates, ActiveForm));
          end
          else
          begin
            NextObj := FindBestNeighborObject(CurrentObj, AAction, Candidates, ActiveForm);
            if Assigned(NextObj) then
              SetCurrentFocusObject(NextObj);
          end;
        finally
          Candidates.Free;
        end;
        Result := HasCurrentFocus;
      end;

    gaConfirm:
      begin
        if not HasCurrentFocus then
        begin
          Candidates := TList.Create;
          try
            CollectFocusTargets(ActiveForm, Candidates);
            SetCurrentFocusObject(FindInitialTargetInList(Candidates, ActiveForm));
          finally
            Candidates.Free;
          end;
        end;
        if Assigned(FVirtualFocusProvider) then
        begin
          Target := GetFocusedVirtualTarget;
          if Assigned(Target) then
            Result := Target.Activate;
        end
        else
          Result := ActivateControl(CurrentFocus);
      end;

    gaBack:
      Result := HandleBackAction;

    gaPrevSubTab:
      Result := SwitchSubTab(-1);

    gaNextSubTab:
      Result := SwitchSubTab(1);

    gaQuickToggle:
      Result := HandleQuickToggle;

    gaContextMenu:
      Result := HandleContextMenu;

    gaSave:
      if Assigned(FMainForm) and (FMainForm is Tgoverlayform) then
      begin
        GF := Tgoverlayform(FMainForm);
        GF.saveBitBtnClick(nil);
        Result := True;
      end;
  end;

  RefreshFocusVisuals;
  UpdateHintBarText;
end;

procedure TGamepadNavManager.HandleRightStick(AX, AY: Single);
var
  Mag: Single;
  ActiveForm: TCustomForm;
begin
  if (not FEnabled) or (not IsApplicationActive) then Exit;
  Mag := Sqrt(AX * AX + AY * AY);
  if Mag < GAMEPAD_RSTICK_DEADZONE then Exit;

  FGamepadActive := True;
  if not FVirtualMouseActive then
  begin
    FVirtualMouseActive := True;
    FEditMode := False;
    FFocusRing.Hide;
  end;

  ActiveForm := GetActiveTargetForm;
  FVirtualMouse.MoveBy(AX, AY, ActiveForm);
  UpdateHintBarText;
end;

procedure TGamepadNavManager.FocusControlExplicit(ACtrl: TControl);
begin
  CurrentFocus := ACtrl;
  FEditMode := False;
  FVirtualMouseActive := False;
  FVirtualMouse.HidePointer;
  if FGamepadActive then
  begin
    RefreshFocusVisuals;
    UpdateHintBarText;
  end;
end;

procedure TGamepadNavManager.FocusVirtualTargetExplicit(
  AProvider: TGamepadFocusProvider; const AKey: string);
var
  TempList: TList;
  Target: TGamepadVirtualTarget;
begin
  if Assigned(AProvider) then
  begin
    TempList := TList.Create;
    try
      AProvider.CollectTargets(TempList);
      Target := AProvider.FindTarget(AKey);
      if Assigned(Target) and IsVirtualTargetValid(Target, GetActiveTargetForm) then
        SetCurrentFocusObject(Target)
      else
        ClearCurrentFocus;
    finally
      TempList.Free;
    end;
  end
  else
    ClearCurrentFocus;
  FEditMode := False;
  FVirtualMouseActive := False;
  FVirtualMouse.HidePointer;
  if FGamepadActive then
  begin
    RefreshFocusVisuals;
    UpdateHintBarText;
  end;
end;

// Removes everything gamepad navigation drew once the controller is gone
procedure TGamepadNavManager.NotifyContextChanged;
var
  ActiveForm: TCustomForm;
  Target: TGamepadVirtualTarget;
begin
  ActiveForm := GetActiveTargetForm;
  if Assigned(FVirtualFocusProvider) then
  begin
    Target := FVirtualFocusProvider.FindTarget(FVirtualFocusKey);
    if not IsVirtualTargetValid(Target, ActiveForm) then
    begin
      ClearCurrentFocus;
      FEditMode := False;
    end;
  end
  else if Assigned(CurrentFocus) then
  begin
    if not IsControlAliveAndVisible(CurrentFocus) or
       (GetParentForm(CurrentFocus) <> ActiveForm) then
    begin
      ClearCurrentFocus;
      FEditMode := False;
    end;
  end;
  if FGamepadActive then
  begin
    RefreshFocusVisuals;
    UpdateHintBarText;
  end;
end;

procedure TGamepadNavManager.NotifyDisconnected;
begin
  FGamepadActive := False;
  FEditMode := False;
  FVirtualMouseActive := False;
  FFocusRing.Hide;
  FHintBar.Hide;
  FVirtualMouse.HidePointer;
end;

procedure TGamepadNavManager.NotifyRealMouseMove;
begin
  if FFocusRing.Visible then
    FFocusRing.Hide;
  if FVirtualMouseActive then
  begin
    FVirtualMouseActive := False;
    FVirtualMouse.HidePointer;
  end;
end;

procedure TGamepadNavManager.ApplyTheme(AIsDark: Boolean);
begin
  if Assigned(FHintBar) then
    FHintBar.ApplyTheme(AIsDark);
end;

end.
