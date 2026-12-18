unit gamepad_input;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, BaseUnix, Unix, dynlibs, Math;

type
  TGamepadAction = (
    gaNone,
    gaUp,
    gaDown,
    gaLeft,
    gaRight,
    gaConfirm,
    gaBack,
    gaQuickToggle,
    gaContextMenu,
    gaPrevSubTab,
    gaNextSubTab,
    gaSave,
    gaMouseLeftClick,
    gaMouseRightClick
  );
  TGamepadActionArray = array of TGamepadAction;

  TGamepadBackendKind = (gbkNone, gbkSDL2, gbkEvdev, gbkJoystick);

  TGamepadButton = (
    gbA,
    gbB,
    gbX,
    gbY,
    gbLB,
    gbRB,
    gbBack,
    gbStart,
    gbL3,
    gbR3,
    gbDpadUp,
    gbDpadDown,
    gbDpadLeft,
    gbDpadRight
  );
  TGamepadButtonSet = set of TGamepadButton;

  TGamepadState = record
    Buttons: TGamepadButtonSet;
    LeftX: SmallInt;
    LeftY: SmallInt;
    RightX: SmallInt;
    RightY: SmallInt;
    LeftTrigger: SmallInt;
    RightTrigger: SmallInt;
    Connected: Boolean;
  end;

  // Linux /dev/input/js* 8-byte event struct
  TJsEvent = packed record
    Time: UInt32;
    Value: Int16;
    EventType: Byte;
    Number: Byte;
  end;

  // Linux /dev/input/event* input_event struct (64-bit / 32-bit timeval layout)
  TEvdevInputEvent = packed record
    TvSec: PtrInt;
    TvUsec: PtrInt;
    EvType: UInt16;
    EvCode: UInt16;
    EvValue: Int32;
  end;

const
  GAMEPAD_STICK_DEADZONE     = 8000;
  GAMEPAD_DIR_AXIS_THRESHOLD = 0.45;
  GAMEPAD_TRIGGER_THRESHOLD  = 16000;
  GAMEPAD_REPEAT_INITIAL_MS  = 350;
  GAMEPAD_REPEAT_INTERVAL_MS = 110;
  GAMEPAD_HOTPLUG_SCAN_MS    = 2000;
  GAMEPAD_JS_REST_RAIL       = 30000;
  GAMEPAD_EVDEV_KEYBOARD_LIMIT = 8;

function NormalizeStickAxis(ARaw: SmallInt; ADeadzone: SmallInt = GAMEPAD_STICK_DEADZONE): Single;
function HasGamepadButtons(const ACodes: array of Word): Boolean;
function EvdevLooksLikeGamepad(const AKeyBits, AAbsBits: array of Byte): Boolean;
function JsRestPositionAtRail(const AState: TGamepadState): Boolean;
procedure ApplyJsEventToState(const AEv: TJsEvent; var AState: TGamepadState);
procedure ApplyEvdevEventToState(const AEv: TEvdevInputEvent; var AState: TGamepadState);
function UpdateDirectionRepeat(ADir: TGamepadAction; ANowMs: QWord;
  var AHeldDir: TGamepadAction; var AHeldSinceMs, ALastRepeatMs: QWord;
  AInitialDelayMs: QWord = GAMEPAD_REPEAT_INITIAL_MS;
  ARepeatIntervalMs: QWord = GAMEPAD_REPEAT_INTERVAL_MS): TGamepadAction;

type
  TSDL_SetHint = function(name, value: PChar): LongInt; cdecl;
  TSDL_InitSubSystem = function(flags: UInt32): LongInt; cdecl;
  TSDL_QuitSubSystem = procedure(flags: UInt32); cdecl;
  TSDL_NumJoysticks = function: LongInt; cdecl;
  TSDL_IsGameController = function(joystick_index: LongInt): LongInt; cdecl;
  TSDL_GameControllerOpen = function(joystick_index: LongInt): Pointer; cdecl;
  TSDL_GameControllerClose = procedure(gamecontroller: Pointer); cdecl;
  TSDL_GameControllerGetAttached = function(gamecontroller: Pointer): LongInt; cdecl;
  TSDL_GameControllerUpdate = procedure; cdecl;
  TSDL_GameControllerGetButton = function(gamecontroller: Pointer; button: LongInt): Byte; cdecl;
  TSDL_GameControllerGetAxis = function(gamecontroller: Pointer; axis: LongInt): Int16; cdecl;

  { TGamepadInput }
  TGamepadInput = class
  private
    FAllowHardwareProbe: Boolean;
    FBackendKind: TGamepadBackendKind;
    FState: TGamepadState;
    FPrevButtons: TGamepadButtonSet;
    FPrevLTActive: Boolean;
    FPrevRTActive: Boolean;
    FHeldDir: TGamepadAction;
    FHeldSinceMs: QWord;
    FLastRepeatMs: QWord;
    FLastScanMs: QWord;

    // SDL2 dynamic symbols
    FSdlLib: TLibHandle;
    FSdlLoaded: Boolean;
    FSdlInited: Boolean;
    FSdlController: Pointer;
    FSDL_SetHint: TSDL_SetHint;
    FSDL_InitSubSystem: TSDL_InitSubSystem;
    FSDL_QuitSubSystem: TSDL_QuitSubSystem;
    FSDL_NumJoysticks: TSDL_NumJoysticks;
    FSDL_IsGameController: TSDL_IsGameController;
    FSDL_GameControllerOpen: TSDL_GameControllerOpen;
    FSDL_GameControllerClose: TSDL_GameControllerClose;
    FSDL_GameControllerGetAttached: TSDL_GameControllerGetAttached;
    FSDL_GameControllerUpdate: TSDL_GameControllerUpdate;
    FSDL_GameControllerGetButton: TSDL_GameControllerGetButton;
    FSDL_GameControllerGetAxis: TSDL_GameControllerGetAxis;

    // Kernel fallback fd (evdev or js*)
    FFd: cint;

    function OpenSDL2Controller: Boolean;
    function OpenEvdevController: Boolean;
    function OpenJsController: Boolean;
    procedure PollSDL2;
    procedure PollEvdev;
    procedure PollJs;
    function ComputeCombinedDirection: TGamepadAction;
    procedure CloseActiveDevice;
  public
    constructor Create(AAllowHardwareProbe: Boolean = True);
    destructor Destroy; override;

    function LoadSDL2(const ALibName: string = 'libSDL2-2.0.so.0'): Boolean;
    function TryOpenController: Boolean;
    function Poll(ANowMs: QWord; out AActions: TGamepadActionArray;
      out ARightStickX, ARightStickY: Single): Boolean;

    property BackendKind: TGamepadBackendKind read FBackendKind;
    property Connected: Boolean read FState.Connected;
    property State: TGamepadState read FState;
  end;

implementation

const
  SDL_INIT_GAMECONTROLLER = $00002000;

  // SDL_GameControllerButton indices
  SDL_CONTROLLER_BUTTON_A         = 0;
  SDL_CONTROLLER_BUTTON_B         = 1;
  SDL_CONTROLLER_BUTTON_X         = 2;
  SDL_CONTROLLER_BUTTON_Y         = 3;
  SDL_CONTROLLER_BUTTON_BACK      = 4;
  SDL_CONTROLLER_BUTTON_START     = 6;
  SDL_CONTROLLER_BUTTON_LSTICK    = 7;
  SDL_CONTROLLER_BUTTON_RSTICK    = 8;
  SDL_CONTROLLER_BUTTON_LB        = 9;
  SDL_CONTROLLER_BUTTON_RB        = 10;
  SDL_CONTROLLER_BUTTON_DPAD_UP   = 11;
  SDL_CONTROLLER_BUTTON_DPAD_DOWN = 12;
  SDL_CONTROLLER_BUTTON_DPAD_LEFT = 13;
  SDL_CONTROLLER_BUTTON_DPAD_RIGHT= 14;

  // SDL_GameControllerAxis indices
  SDL_CONTROLLER_AXIS_LEFTX        = 0;
  SDL_CONTROLLER_AXIS_LEFTY        = 1;
  SDL_CONTROLLER_AXIS_RIGHTX       = 2;
  SDL_CONTROLLER_AXIS_RIGHTY       = 3;
  SDL_CONTROLLER_AXIS_TRIGGERLEFT  = 4;
  SDL_CONTROLLER_AXIS_TRIGGERRIGHT = 5;

  // Linux evdev constants
  EV_KEY       = $01;
  EV_ABS       = $03;
  BTN_SOUTH    = $130;
  BTN_EAST     = $131;
  BTN_NORTH    = $133;
  BTN_WEST     = $134;
  BTN_TL       = $136;
  BTN_TR       = $137;
  BTN_SELECT   = $13A;
  BTN_START    = $13B;
  BTN_THUMBL   = $13D;
  BTN_THUMBR   = $13E;
  BTN_DPAD_UP   = $220;
  BTN_DPAD_DOWN = $221;
  BTN_DPAD_LEFT = $222;
  BTN_DPAD_RIGHT= $223;
  ABS_X        = $00;
  ABS_Y        = $01;
  ABS_Z        = $02;
  ABS_RX       = $03;
  ABS_RY       = $04;
  ABS_RZ       = $05;
  ABS_HAT0X    = $10;
  ABS_HAT0Y    = $11;

  // _IOR('E', 0x20 + EV_KEY, 96) on Linux x86_64/arm64: (2 shl 30) or (96 shl 16) or ($45 shl 8) or $21
  EVIOCGBIT_KEY_96 = culong($80604521);
  // _IOR('E', 0x20 + EV_ABS, 8): ABS_MAX is $3F, so 8 bytes cover every ABS code
  EVIOCGBIT_ABS_8  = culong($80084523);

  // Standard keyboard codes span $01 (KEY_ESC) .. $58 (KEY_F12), keypad included.
  KEYBOARD_KEY_FIRST = 1;
  KEYBOARD_KEY_LAST  = $58;

  // Gamepad button range: BTN_SOUTH ($130) .. BTN_THUMB region, excl. $140.
  // The wider joystick range ($120..$12F, e.g. BTN_TOP2) also matches
  // non-gamepad HID devices, so the js fallback requires this range (#521).
  BTN_GAMEPAD_FIRST = $130;
  BTN_DIGI          = $140;

  // _IOR('j', 0x12, __u8) and _IOR('j', 0x34, __u16[KEY_MAX - BTN_MISC + 1])
  JSIOCGBUTTONS = culong($80016A12);
  JSIOCGBTNMAP  = culong($84006A34);
  JS_BTNMAP_LEN = $2FF - $100 + 1;

function ClampSmallInt(AVal: Int32): SmallInt;
begin
  if AVal > 32767 then Result := 32767
  else if AVal < -32768 then Result := -32768
  else Result := SmallInt(AVal);
end;

function NormalizeStickAxis(ARaw: SmallInt; ADeadzone: SmallInt): Single;
var
  AbsVal, Denom: Double;
begin
  AbsVal := Abs(Int32(ARaw));
  if AbsVal <= ADeadzone then
    Exit(0.0);
  Denom := 32767.0 - ADeadzone;
  if Denom <= 1.0 then
    Denom := 1.0;
  Result := (AbsVal - ADeadzone) / Denom;
  if Result > 1.0 then
    Result := 1.0;
  if ARaw < 0 then
    Result := -Result;
end;

function HasGamepadButtons(const ACodes: array of Word): Boolean;
var
  i: Integer;
begin
  for i := 0 to High(ACodes) do
    if (ACodes[i] >= BTN_GAMEPAD_FIRST) and (ACodes[i] < BTN_DIGI) then
      Exit(True);
  Result := False;
end;

function EvdevBitIsSet(const ABits: array of Byte; ACode: Integer): Boolean;
var
  ByteIdx, BitIdx: Integer;
begin
  ByteIdx := ACode div 8;
  BitIdx := ACode mod 8;
  Result := (ByteIdx >= 0) and (ByteIdx <= High(ABits)) and
            ((ABits[ByteIdx] and (1 shl BitIdx)) <> 0);
end;

function EvdevKeyboardKeyCount(const AKeyBits: array of Byte): Integer;
var
  Code: Integer;
begin
  Result := 0;
  for Code := KEYBOARD_KEY_FIRST to KEYBOARD_KEY_LAST do
    if EvdevBitIsSet(AKeyBits, Code) then
      Inc(Result);
end;

// Virtual keyboards (e.g. RustDesk UInput, #521 follow-up) advertise nearly
// every key code, including BTN_SOUTH, so that bit alone is not enough on the
// evdev path: a gamepad must also expose stick/hat axes, and a device flooding
// standard keyboard codes is a keyboard even if it spoofs axes.
function EvdevLooksLikeGamepad(const AKeyBits, AAbsBits: array of Byte): Boolean;
begin
  Result := EvdevBitIsSet(AKeyBits, BTN_SOUTH) and
    ((EvdevBitIsSet(AAbsBits, ABS_X) and EvdevBitIsSet(AAbsBits, ABS_Y)) or
     (EvdevBitIsSet(AAbsBits, ABS_HAT0X) and EvdevBitIsSet(AAbsBits, ABS_HAT0Y))) and
    (EvdevKeyboardKeyCount(AKeyBits) < GAMEPAD_EVDEV_KEYBOARD_LIMIT);
end;

// Non-gamepad HID devices exposed via js* (e.g. motherboard RGB controllers,
// issue #521) rest with stick axes pinned at a rail. Only axes Goverlay
// consumes as sticks are judged; triggers/unused axes may rest at extremes
// on real pads and must not cause rejection.
function JsRestPositionAtRail(const AState: TGamepadState): Boolean;
begin
  Result := (Abs(Int32(AState.LeftX)) >= GAMEPAD_JS_REST_RAIL) or
            (Abs(Int32(AState.LeftY)) >= GAMEPAD_JS_REST_RAIL) or
            (Abs(Int32(AState.RightX)) >= GAMEPAD_JS_REST_RAIL) or
            (Abs(Int32(AState.RightY)) >= GAMEPAD_JS_REST_RAIL);
end;

// The js interface also exposes devices that are not controllers, such as the
// virtual absolute mouse of game streaming hosts. Its resting position reads as
// a stick held in a corner.
function IsJsGamepad(AFd: cint): Boolean;
var
  Count: Byte;
  Map: array[0..JS_BTNMAP_LEN - 1] of Word;
begin
  Count := 0;
  FillChar(Map, SizeOf(Map), 0);
  Result := (fpIOCtl(AFd, JSIOCGBUTTONS, @Count) >= 0) and
            (fpIOCtl(AFd, JSIOCGBTNMAP, @Map[0]) >= 0) and
            (Count > 0) and
            HasGamepadButtons(Slice(Map, Count));
end;

procedure SetButtonFlag(var AButtons: TGamepadButtonSet; ABtn: TGamepadButton; APressed: Boolean);
begin
  if APressed then
    Include(AButtons, ABtn)
  else
    Exclude(AButtons, ABtn);
end;

procedure ApplyJsEventToState(const AEv: TJsEvent; var AState: TGamepadState);
var
  EvKind: Byte;
  Pressed: Boolean;
begin
  EvKind := AEv.EventType and $7F;
  if EvKind = 1 then
  begin
    Pressed := (AEv.Value <> 0);
    case AEv.Number of
      0: SetButtonFlag(AState.Buttons, gbA, Pressed);
      1: SetButtonFlag(AState.Buttons, gbB, Pressed);
      2: SetButtonFlag(AState.Buttons, gbX, Pressed);
      3: SetButtonFlag(AState.Buttons, gbY, Pressed);
      4: SetButtonFlag(AState.Buttons, gbLB, Pressed);
      5: SetButtonFlag(AState.Buttons, gbRB, Pressed);
      6: SetButtonFlag(AState.Buttons, gbBack, Pressed);
      7: SetButtonFlag(AState.Buttons, gbStart, Pressed);
      9: SetButtonFlag(AState.Buttons, gbL3, Pressed);
      10: SetButtonFlag(AState.Buttons, gbR3, Pressed);
    end;
  end
  else if EvKind = 2 then
  begin
    case AEv.Number of
      0: AState.LeftX := AEv.Value;
      1: AState.LeftY := AEv.Value;
      2: AState.LeftTrigger := AEv.Value;
      3: AState.RightX := AEv.Value;
      4: AState.RightY := AEv.Value;
      5: AState.RightTrigger := AEv.Value;
      6: begin
        SetButtonFlag(AState.Buttons, gbDpadLeft, AEv.Value < -16000);
        SetButtonFlag(AState.Buttons, gbDpadRight, AEv.Value > 16000);
      end;
      7: begin
        SetButtonFlag(AState.Buttons, gbDpadUp, AEv.Value < -16000);
        SetButtonFlag(AState.Buttons, gbDpadDown, AEv.Value > 16000);
      end;
    end;
  end;
end;

procedure ApplyEvdevEventToState(const AEv: TEvdevInputEvent; var AState: TGamepadState);
var
  Pressed: Boolean;
  ScaledTrig: Int32;
begin
  if AEv.EvType = EV_KEY then
  begin
    Pressed := (AEv.EvValue <> 0);
    case AEv.EvCode of
      BTN_SOUTH:      SetButtonFlag(AState.Buttons, gbA, Pressed);
      BTN_EAST:       SetButtonFlag(AState.Buttons, gbB, Pressed);
      BTN_NORTH:      SetButtonFlag(AState.Buttons, gbX, Pressed);
      BTN_WEST:       SetButtonFlag(AState.Buttons, gbY, Pressed);
      BTN_TL:         SetButtonFlag(AState.Buttons, gbLB, Pressed);
      BTN_TR:         SetButtonFlag(AState.Buttons, gbRB, Pressed);
      BTN_SELECT:     SetButtonFlag(AState.Buttons, gbBack, Pressed);
      BTN_START:      SetButtonFlag(AState.Buttons, gbStart, Pressed);
      BTN_THUMBL:     SetButtonFlag(AState.Buttons, gbL3, Pressed);
      BTN_THUMBR:     SetButtonFlag(AState.Buttons, gbR3, Pressed);
      BTN_DPAD_UP:    SetButtonFlag(AState.Buttons, gbDpadUp, Pressed);
      BTN_DPAD_DOWN:  SetButtonFlag(AState.Buttons, gbDpadDown, Pressed);
      BTN_DPAD_LEFT:  SetButtonFlag(AState.Buttons, gbDpadLeft, Pressed);
      BTN_DPAD_RIGHT: SetButtonFlag(AState.Buttons, gbDpadRight, Pressed);
    end;
  end
  else if AEv.EvType = EV_ABS then
  begin
    case AEv.EvCode of
      ABS_X: AState.LeftX := ClampSmallInt(AEv.EvValue);
      ABS_Y: AState.LeftY := ClampSmallInt(AEv.EvValue);
      ABS_Z: begin
        if (AEv.EvValue >= 0) and (AEv.EvValue <= 255) then
          ScaledTrig := (AEv.EvValue * 32767) div 255
        else
          ScaledTrig := AEv.EvValue;
        AState.LeftTrigger := ClampSmallInt(ScaledTrig);
      end;
      ABS_RX: AState.RightX := ClampSmallInt(AEv.EvValue);
      ABS_RY: AState.RightY := ClampSmallInt(AEv.EvValue);
      ABS_RZ: begin
        if (AEv.EvValue >= 0) and (AEv.EvValue <= 255) then
          ScaledTrig := (AEv.EvValue * 32767) div 255
        else
          ScaledTrig := AEv.EvValue;
        AState.RightTrigger := ClampSmallInt(ScaledTrig);
      end;
      ABS_HAT0X: begin
        SetButtonFlag(AState.Buttons, gbDpadLeft, AEv.EvValue < 0);
        SetButtonFlag(AState.Buttons, gbDpadRight, AEv.EvValue > 0);
      end;
      ABS_HAT0Y: begin
        SetButtonFlag(AState.Buttons, gbDpadUp, AEv.EvValue < 0);
        SetButtonFlag(AState.Buttons, gbDpadDown, AEv.EvValue > 0);
      end;
    end;
  end;
end;

function UpdateDirectionRepeat(ADir: TGamepadAction; ANowMs: QWord;
  var AHeldDir: TGamepadAction; var AHeldSinceMs, ALastRepeatMs: QWord;
  AInitialDelayMs, ARepeatIntervalMs: QWord): TGamepadAction;
begin
  if ADir = gaNone then
  begin
    AHeldDir := gaNone;
    Exit(gaNone);
  end;

  if ADir <> AHeldDir then
  begin
    AHeldDir := ADir;
    AHeldSinceMs := ANowMs;
    ALastRepeatMs := ANowMs;
    Exit(ADir);
  end;

  if (ANowMs >= AHeldSinceMs) and (ANowMs - AHeldSinceMs >= AInitialDelayMs) and
     (ANowMs >= ALastRepeatMs) and (ANowMs - ALastRepeatMs >= ARepeatIntervalMs) then
  begin
    ALastRepeatMs := ANowMs;
    Exit(ADir);
  end;

  Result := gaNone;
end;

{ TGamepadInput }

constructor TGamepadInput.Create(AAllowHardwareProbe: Boolean);
begin
  inherited Create;
  FAllowHardwareProbe := AAllowHardwareProbe;
  FBackendKind := gbkNone;
  FillChar(FState, SizeOf(FState), 0);
  FPrevButtons := [];
  FPrevLTActive := False;
  FPrevRTActive := False;
  FHeldDir := gaNone;
  FHeldSinceMs := 0;
  FLastRepeatMs := 0;
  FLastScanMs := 0;
  FSdlLib := NilHandle;
  FSdlLoaded := False;
  FSdlInited := False;
  FSdlController := nil;
  FFd := -1;
end;

destructor TGamepadInput.Destroy;
begin
  CloseActiveDevice;
  if FSdlInited and Assigned(FSDL_QuitSubSystem) then
  begin
    FSDL_QuitSubSystem(SDL_INIT_GAMECONTROLLER);
    FSdlInited := False;
  end;
  if FSdlLib <> NilHandle then
  begin
    UnloadLibrary(FSdlLib);
    FSdlLib := NilHandle;
  end;
  inherited Destroy;
end;

procedure TGamepadInput.CloseActiveDevice;
begin
  if (FSdlController <> nil) and Assigned(FSDL_GameControllerClose) then
  begin
    FSDL_GameControllerClose(FSdlController);
    FSdlController := nil;
  end;
  if FFd >= 0 then
  begin
    fpClose(FFd);
    FFd := -1;
  end;
  FBackendKind := gbkNone;
  FillChar(FState, SizeOf(FState), 0);
  FPrevButtons := [];
  FPrevLTActive := False;
  FPrevRTActive := False;
  FHeldDir := gaNone;
end;

function TGamepadInput.LoadSDL2(const ALibName: string): Boolean;
begin
  if FSdlLoaded then
    Exit(True);
  FSdlLib := LoadLibrary(ALibName);
  if FSdlLib = NilHandle then
    Exit(False);

  Pointer(FSDL_SetHint) := GetProcedureAddress(FSdlLib, 'SDL_SetHint');
  Pointer(FSDL_InitSubSystem) := GetProcedureAddress(FSdlLib, 'SDL_InitSubSystem');
  Pointer(FSDL_QuitSubSystem) := GetProcedureAddress(FSdlLib, 'SDL_QuitSubSystem');
  Pointer(FSDL_NumJoysticks) := GetProcedureAddress(FSdlLib, 'SDL_NumJoysticks');
  Pointer(FSDL_IsGameController) := GetProcedureAddress(FSdlLib, 'SDL_IsGameController');
  Pointer(FSDL_GameControllerOpen) := GetProcedureAddress(FSdlLib, 'SDL_GameControllerOpen');
  Pointer(FSDL_GameControllerClose) := GetProcedureAddress(FSdlLib, 'SDL_GameControllerClose');
  Pointer(FSDL_GameControllerGetAttached) := GetProcedureAddress(FSdlLib, 'SDL_GameControllerGetAttached');
  Pointer(FSDL_GameControllerUpdate) := GetProcedureAddress(FSdlLib, 'SDL_GameControllerUpdate');
  Pointer(FSDL_GameControllerGetButton) := GetProcedureAddress(FSdlLib, 'SDL_GameControllerGetButton');
  Pointer(FSDL_GameControllerGetAxis) := GetProcedureAddress(FSdlLib, 'SDL_GameControllerGetAxis');

  if not Assigned(FSDL_InitSubSystem) or not Assigned(FSDL_NumJoysticks) or
     not Assigned(FSDL_IsGameController) or not Assigned(FSDL_GameControllerOpen) or
     not Assigned(FSDL_GameControllerUpdate) or not Assigned(FSDL_GameControllerGetButton) or
     not Assigned(FSDL_GameControllerGetAxis) then
  begin
    UnloadLibrary(FSdlLib);
    FSdlLib := NilHandle;
    Exit(False);
  end;

  if Assigned(FSDL_SetHint) then
    FSDL_SetHint(PChar('SDL_JOYSTICK_ALLOW_BACKGROUND_EVENTS'), PChar('1'));
  if FSDL_InitSubSystem(SDL_INIT_GAMECONTROLLER) <> 0 then
  begin
    UnloadLibrary(FSdlLib);
    FSdlLib := NilHandle;
    Exit(False);
  end;

  FSdlInited := True;
  FSdlLoaded := True;
  Result := True;
end;

function TGamepadInput.OpenSDL2Controller: Boolean;
var
  i, Count: LongInt;
begin
  Result := False;
  if not LoadSDL2 then
    Exit;
  FSDL_GameControllerUpdate();
  Count := FSDL_NumJoysticks();
  for i := 0 to Count - 1 do
  begin
    if FSDL_IsGameController(i) <> 0 then
    begin
      FSdlController := FSDL_GameControllerOpen(i);
      if FSdlController <> nil then
      begin
        FBackendKind := gbkSDL2;
        FState.Connected := True;
        Exit(True);
      end;
    end;
  end;
end;

function TGamepadInput.OpenEvdevController: Boolean;
var
  i: Integer;
  Path: string;
  Fd: cint;
  KeyBits: array[0..95] of Byte;
  AbsBits: array[0..7] of Byte;
begin
  Result := False;
  for i := 0 to 31 do
  begin
    Path := '/dev/input/event' + IntToStr(i);
    if not FileExists(Path) then Continue;
    Fd := fpOpen(PChar(Path), O_RDONLY or O_NONBLOCK);
    if Fd < 0 then Continue;

    FillChar(KeyBits, SizeOf(KeyBits), 0);
    FillChar(AbsBits, SizeOf(AbsBits), 0);
    if (fpIOCtl(Fd, EVIOCGBIT_KEY_96, @KeyBits[0]) >= 0) and
       (fpIOCtl(Fd, EVIOCGBIT_ABS_8, @AbsBits[0]) >= 0) and
       EvdevLooksLikeGamepad(KeyBits, AbsBits) then
    begin
      FFd := Fd;
      FBackendKind := gbkEvdev;
      FState.Connected := True;
      Exit(True);
    end;
    fpClose(Fd);
  end;
end;

function TGamepadInput.OpenJsController: Boolean;
var
  i: Integer;
  Path: string;
  Fd: cint;
  TempState: TGamepadState;
  Ev: TJsEvent;
  N: ssize_t;
  ProbeCount: Integer;
begin
  Result := False;
  for i := 0 to 7 do
  begin
    Path := '/dev/input/js' + IntToStr(i);
    if not FileExists(Path) then Continue;
    Fd := fpOpen(PChar(Path), O_RDONLY or O_NONBLOCK);
    if Fd < 0 then Continue;
    if IsJsGamepad(Fd) then
    begin
      // Probe resting position (#521): drain the init batch queued by the
      // kernel on open. Rejection here only skips this scan round; the
      // hotplug re-scan accepts the device once its sticks centre.
      FillChar(TempState, SizeOf(TempState), 0);
      ProbeCount := 0;
      while ProbeCount < 64 do
      begin
        N := fpRead(Fd, Ev, SizeOf(Ev));
        if N <> SizeOf(Ev) then Break;
        ApplyJsEventToState(Ev, TempState);
        Inc(ProbeCount);
      end;
      if not JsRestPositionAtRail(TempState) then
      begin
        FFd := Fd;
        FBackendKind := gbkJoystick;
        FState := TempState;
        FState.Connected := True;
        Exit(True);
      end;
    end;
    fpClose(Fd);
  end;
end;

function TGamepadInput.TryOpenController: Boolean;
begin
  CloseActiveDevice;
  if not FAllowHardwareProbe then
    Exit(False);
  Result := OpenSDL2Controller or OpenEvdevController or OpenJsController;
end;

procedure TGamepadInput.PollSDL2;
begin
  FSDL_GameControllerUpdate;
  if Assigned(FSDL_GameControllerGetAttached) and
     (FSDL_GameControllerGetAttached(FSdlController) = 0) then
  begin
    CloseActiveDevice;
    Exit;
  end;

  SetButtonFlag(FState.Buttons, gbA,         FSDL_GameControllerGetButton(FSdlController, SDL_CONTROLLER_BUTTON_A) <> 0);
  SetButtonFlag(FState.Buttons, gbB,         FSDL_GameControllerGetButton(FSdlController, SDL_CONTROLLER_BUTTON_B) <> 0);
  SetButtonFlag(FState.Buttons, gbX,         FSDL_GameControllerGetButton(FSdlController, SDL_CONTROLLER_BUTTON_X) <> 0);
  SetButtonFlag(FState.Buttons, gbY,         FSDL_GameControllerGetButton(FSdlController, SDL_CONTROLLER_BUTTON_Y) <> 0);
  SetButtonFlag(FState.Buttons, gbBack,      FSDL_GameControllerGetButton(FSdlController, SDL_CONTROLLER_BUTTON_BACK) <> 0);
  SetButtonFlag(FState.Buttons, gbStart,     FSDL_GameControllerGetButton(FSdlController, SDL_CONTROLLER_BUTTON_START) <> 0);
  SetButtonFlag(FState.Buttons, gbL3,        FSDL_GameControllerGetButton(FSdlController, SDL_CONTROLLER_BUTTON_LSTICK) <> 0);
  SetButtonFlag(FState.Buttons, gbR3,        FSDL_GameControllerGetButton(FSdlController, SDL_CONTROLLER_BUTTON_RSTICK) <> 0);
  SetButtonFlag(FState.Buttons, gbLB,        FSDL_GameControllerGetButton(FSdlController, SDL_CONTROLLER_BUTTON_LB) <> 0);
  SetButtonFlag(FState.Buttons, gbRB,        FSDL_GameControllerGetButton(FSdlController, SDL_CONTROLLER_BUTTON_RB) <> 0);
  SetButtonFlag(FState.Buttons, gbDpadUp,    FSDL_GameControllerGetButton(FSdlController, SDL_CONTROLLER_BUTTON_DPAD_UP) <> 0);
  SetButtonFlag(FState.Buttons, gbDpadDown,  FSDL_GameControllerGetButton(FSdlController, SDL_CONTROLLER_BUTTON_DPAD_DOWN) <> 0);
  SetButtonFlag(FState.Buttons, gbDpadLeft,  FSDL_GameControllerGetButton(FSdlController, SDL_CONTROLLER_BUTTON_DPAD_LEFT) <> 0);
  SetButtonFlag(FState.Buttons, gbDpadRight, FSDL_GameControllerGetButton(FSdlController, SDL_CONTROLLER_BUTTON_DPAD_RIGHT) <> 0);

  FState.LeftX        := FSDL_GameControllerGetAxis(FSdlController, SDL_CONTROLLER_AXIS_LEFTX);
  FState.LeftY        := FSDL_GameControllerGetAxis(FSdlController, SDL_CONTROLLER_AXIS_LEFTY);
  FState.RightX       := FSDL_GameControllerGetAxis(FSdlController, SDL_CONTROLLER_AXIS_RIGHTX);
  FState.RightY       := FSDL_GameControllerGetAxis(FSdlController, SDL_CONTROLLER_AXIS_RIGHTY);
  FState.LeftTrigger  := FSDL_GameControllerGetAxis(FSdlController, SDL_CONTROLLER_AXIS_TRIGGERLEFT);
  FState.RightTrigger := FSDL_GameControllerGetAxis(FSdlController, SDL_CONTROLLER_AXIS_TRIGGERRIGHT);
end;

procedure TGamepadInput.PollEvdev;
var
  Ev: TEvdevInputEvent;
  N: ssize_t;
  Err: cint;
begin
  while FFd >= 0 do
  begin
    N := fpRead(FFd, Ev, SizeOf(Ev));
    if N = SizeOf(Ev) then
      ApplyEvdevEventToState(Ev, FState)
    else if N < 0 then
    begin
      Err := fpgeterrno;
      if (Err = ESysEAGAIN) or (Err = ESysEWOULDBLOCK) then
        Break;
      CloseActiveDevice;
      Break;
    end
    else
      Break;
  end;
end;

procedure TGamepadInput.PollJs;
var
  Ev: TJsEvent;
  N: ssize_t;
  Err: cint;
begin
  while FFd >= 0 do
  begin
    N := fpRead(FFd, Ev, SizeOf(Ev));
    if N = SizeOf(Ev) then
      ApplyJsEventToState(Ev, FState)
    else if N < 0 then
    begin
      Err := fpgeterrno;
      if (Err = ESysEAGAIN) or (Err = ESysEWOULDBLOCK) then
        Break;
      CloseActiveDevice;
      Break;
    end
    else
      Break;
  end;
end;

function TGamepadInput.ComputeCombinedDirection: TGamepadAction;
var
  LX, LY: Single;
begin
  if gbDpadUp in FState.Buttons then Exit(gaUp);
  if gbDpadDown in FState.Buttons then Exit(gaDown);
  if gbDpadLeft in FState.Buttons then Exit(gaLeft);
  if gbDpadRight in FState.Buttons then Exit(gaRight);

  LX := NormalizeStickAxis(FState.LeftX);
  LY := NormalizeStickAxis(FState.LeftY);
  if (Abs(LX) >= GAMEPAD_DIR_AXIS_THRESHOLD) or (Abs(LY) >= GAMEPAD_DIR_AXIS_THRESHOLD) then
  begin
    if Abs(LX) >= Abs(LY) then
    begin
      if LX < 0 then Exit(gaLeft) else Exit(gaRight);
    end
    else
    begin
      if LY < 0 then Exit(gaUp) else Exit(gaDown);
    end;
  end;

  Result := gaNone;
end;

function TGamepadInput.Poll(ANowMs: QWord; out AActions: TGamepadActionArray;
  out ARightStickX, ARightStickY: Single): Boolean;
var
  Count: Integer;
  DirAction, RepAction: TGamepadAction;
  LTActive, RTActive: Boolean;

  procedure PushAction(A: TGamepadAction);
  begin
    if A = gaNone then Exit;
    SetLength(AActions, Count + 1);
    AActions[Count] := A;
    Inc(Count);
  end;

begin
  SetLength(AActions, 0);
  Count := 0;
  ARightStickX := 0.0;
  ARightStickY := 0.0;

  if FBackendKind = gbkNone then
  begin
    if FAllowHardwareProbe and ((FLastScanMs = 0) or (ANowMs - FLastScanMs >= GAMEPAD_HOTPLUG_SCAN_MS)) then
    begin
      FLastScanMs := ANowMs;
      TryOpenController;
    end;
    if FBackendKind = gbkNone then
      Exit(False);
  end;

  case FBackendKind of
    gbkSDL2:     PollSDL2;
    gbkEvdev:    PollEvdev;
    gbkJoystick: PollJs;
  end;

  if not FState.Connected then
    Exit(False);

  // Edge-triggered button actions
  if (gbA in FState.Buttons) and not (gbA in FPrevButtons) then PushAction(gaConfirm);
  if (gbB in FState.Buttons) and not (gbB in FPrevButtons) then PushAction(gaBack);
  if (gbX in FState.Buttons) and not (gbX in FPrevButtons) then PushAction(gaQuickToggle);
  if (gbY in FState.Buttons) and not (gbY in FPrevButtons) then PushAction(gaContextMenu);
  if (gbLB in FState.Buttons) and not (gbLB in FPrevButtons) then PushAction(gaPrevSubTab);
  if (gbRB in FState.Buttons) and not (gbRB in FPrevButtons) then PushAction(gaNextSubTab);
  if (gbStart in FState.Buttons) and not (gbStart in FPrevButtons) then PushAction(gaSave);

  // Trigger + R3 mouse click edges
  RTActive := FState.RightTrigger >= GAMEPAD_TRIGGER_THRESHOLD;
  LTActive := FState.LeftTrigger >= GAMEPAD_TRIGGER_THRESHOLD;
  if (RTActive and not FPrevRTActive) or ((gbR3 in FState.Buttons) and not (gbR3 in FPrevButtons)) then
    PushAction(gaMouseLeftClick);
  if LTActive and not FPrevLTActive then
    PushAction(gaMouseRightClick);

  FPrevButtons := FState.Buttons;
  FPrevLTActive := LTActive;
  FPrevRTActive := RTActive;

  // Directional repeat (D-Pad + Left Stick)
  DirAction := ComputeCombinedDirection;
  RepAction := UpdateDirectionRepeat(DirAction, ANowMs, FHeldDir, FHeldSinceMs, FLastRepeatMs);
  PushAction(RepAction);

  // Right stick normalized analog output
  ARightStickX := NormalizeStickAxis(FState.RightX);
  ARightStickY := NormalizeStickAxis(FState.RightY);

  Result := True;
end;

end.
