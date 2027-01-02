unit tweaks_md3;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, StdCtrls, ExtCtrls, Buttons, Grids, Graphics, Types, Dialogs, Math, Forms, IniFiles, Clipbrd, goverlay_system, apputils, overlayunit, goverlay_strings, themeunit, toggle_switch, gamepad_nav;

type
  TTweakFocusItemKind = (tfkTweak, tfkCustomVar, tfkPredefinedArg, tfkCustomArg, tfkOrderedCmd);

  TTweakFocusLayoutItem = record
    Kind: TTweakFocusItemKind;
    Key: string;
    Category: Integer;
    TweakIndex: Integer;
    GridRow: Integer;
    OrderedIndex: Integer;
    Rect: TRect;
    Enabled: Boolean;
  end;

  TTweakFocusLayout = array of TTweakFocusLayoutItem;

  TTweakRow = record
    CheckBox: TCheckBox;
    // Category is the identity of the group a row belongs to, not the text
    // drawn for it. TweakCategoryName maps it to the header caption.
    Category: Integer;
    VarName: string;
    Description: string;
    Hidden: Boolean;
  end;

  TPredefinedArg = record
    Arg: string;
    Description: string;
  end;

const
  TWEAK_CAT_GENERAL      = 0;
  TWEAK_CAT_GRAPHICS     = 1;
  TWEAK_CAT_PERF         = 2;
  TWEAK_CAT_LATENCY      = 3;
  TWEAK_CAT_CONTROLLERS  = 4;
  TWEAK_CAT_EXPERIMENTAL = 5;
  // Custom rows are added by the user at run time; they are not part of
  // TWEAK_ROWS but share the category column of the backing grid.
  TWEAK_CAT_CUSTOM       = 6;
  TWEAK_CAT_ARGS         = 7;
  TWEAK_CAT_PRELAUNCH    = 8;
  TWEAK_CAT_WRAPPERS     = 9;
  TWEAK_CAT_POSTLAUNCH   = 10;

  PREDEFINED_ARG_COUNT = 5;
  PREDEFINED_ARGS: array[0..PREDEFINED_ARG_COUNT - 1] of TPredefinedArg = (
    (Arg: '-novid';  Description: 'Skip intro videos and logos'),
    (Arg: '-vulkan'; Description: 'Force native Vulkan renderer'),
    (Arg: '-dx11';   Description: 'Force DirectX 11 backend'),
    (Arg: '-dx12';   Description: 'Force DirectX 12 backend'),
    (Arg: '-nojoy';  Description: 'Disable joystick subsystem')
  );

  PREDEFINED_WRAPPER_COUNT = 5;
  PREDEFINED_WRAPPERS: array[0..PREDEFINED_WRAPPER_COUNT - 1] of TPredefinedArg = (
    (Arg: 'gamemoderun';                                          Description: 'Use Feral Gamemode set of optimisations'),
    (Arg: 'game-performance';                                     Description: '[cachyos] Sets CPU governor to performance'),
    (Arg: 'kde-inhibit --notifications --colorCorrect --screenSaver'; Description: '[KDE] Inhibit notifications, night color and screensaver'),
    (Arg: 'systemd-inhibit --what=idle:sleep';                      Description: '[systemd] Prevent system idle and sleep while playing'),
    (Arg: 'prime-run';                                            Description: '[NVIDIA] Offload rendering to discrete NVIDIA GPU (PRIME)')
  );

  TWEAK_ROW_COUNT = 45;
  TWEAK_ROWS: array[0..TWEAK_ROW_COUNT - 1] of TTweakRow = (
    (CheckBox: nil; Category: TWEAK_CAT_GENERAL;      VarName: 'SteamDeck=1';                                           Description: 'Simulate Steam Deck hardware';                                      Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_PERF;         VarName: '#gamemode';                                             Description: 'Use Feral Gamemode set of optimisations';                           Hidden: True),
    (CheckBox: nil; Category: TWEAK_CAT_GENERAL;      VarName: 'PROTON_ENABLE_HDR=1';                                   Description: 'Enable HDR';                                                        Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_GENERAL;      VarName: 'PROTON_ENABLE_WAYLAND=1';                               Description: 'Enable Wayland';                                                    Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_GENERAL;      VarName: 'PROTON_LOG=1';                                          Description: 'Active Proton Logs';                                                Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_CONTROLLERS;  VarName: 'PROTON_USE_SDL=1';                                      Description: 'Use SDL instead of Steam Input';                                    Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_GENERAL;      VarName: 'OBS_VKCAPTURE=1';                                       Description: 'Activate Vulkan capture for OBS Studio';                            Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_GRAPHICS;     VarName: 'RADV_PERFTEST=rt,emulate_rt';                           Description: 'Emulates RT on older AMD GPUs';                                     Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_GRAPHICS;     VarName: 'PROTON_HIDE_NVIDIA_GPU=1';                              Description: 'Hide Nvidia GPU';                                                   Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_GRAPHICS;     VarName: 'PROTON_ENABLE_NVAPI=1';                                 Description: 'Force enable NVAPI';                                                Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_GRAPHICS;     VarName: 'PROTON_USE_WINED3D=1';                                  Description: 'Use old WINED3D';                                                   Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_EXPERIMENTAL; VarName: 'MESA_LOADER_DRIVER_OVERRIDE=zink';                      Description: '[MESA] Uses OpenGL over Vulkan translation (ZINK)';                 Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_GRAPHICS;     VarName: 'RADV_DEBUG=nofastclears';                               Description: 'Disables fast clear optimization (AMD)';                            Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_GRAPHICS;     VarName: 'PROTON_FSR4_UPGRADE=1';                                 Description: 'Automatically upgrade FSR to the latest version';                   Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_GRAPHICS;     VarName: 'PROTON_DLSS_UPGRADE=1';                                 Description: 'Automatically upgrade DLSS to the latest version';                  Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_GRAPHICS;     VarName: 'PROTON_XESS_UPGRADE=1';                                 Description: 'Automatically upgrade XeSS to the latest version';                  Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_PERF;         VarName: 'game-performance';                                      Description: '[cachyos] Sets CPU governor to performance';                        Hidden: True),
    (CheckBox: nil; Category: TWEAK_CAT_PERF;         VarName: 'PROTON_USE_WOW64=1';                                    Description: 'Windows 64-bit compatibility';                                      Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_PERF;         VarName: 'PROTON_FORCE_LARGE_ADDRESS_AWARE=1';                    Description: 'Allows 32-bit games to use more than 2GB RAM';                      Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_PERF;         VarName: 'STAGING_SHARED_MEMORY=1';                               Description: 'Memory optimization for AMD GPUs';                                  Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_PERF;         VarName: 'PROTON_NO_NTSYNC=1';                                    Description: 'Disable NTSYNC';                                                    Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_PERF;         VarName: 'PROTON_HEAP_DELAY_FREE=1';                              Description: 'Delay in heap allocation (Wine)';                                   Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_EXPERIMENTAL; VarName: '#winedetectionenable=false';                            Description: 'Enable RE Engine Ray Tracing workaround';                           Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_LATENCY;      VarName: 'LOW_LATENCY_LAYER=1';                                   Description: '[proton-cachyos] Expose to enable the layer';                       Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_LATENCY;      VarName: 'LOW_LATENCY_LAYER_REFLEX=1';                            Description: '[proton-cachyos] Expose Reflex support';                            Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_LATENCY;      VarName: 'LOW_LATENCY_LAYER_SPOOF_NVIDIA=1';                      Description: '[proton-cachyos] Report device as NVIDIA GPU';                      Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_LATENCY;      VarName: 'DXVK_CONFIG="dxgi.hideAmdGpu = True"';                  Description: '[proton-cachyos] Also hide AMD GPU';                                Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_LATENCY;      VarName: 'ENABLE_LAYER_MESA_ANTI_LAG=1';                          Description: '[MESA] Enable AMD Anti-Lag 2';                                      Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_LATENCY;      VarName: 'PROTON_VKD3D_LOWLATENCY / PROTON_DXVK_LOWLATENCY';      Description: '[proton-cachyos] Low latency frame pacing (DX8 to DX12)';           Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_PERF;         VarName: 'PROTON_LOCAL_SHADER_CACHE=1';                           Description: '[proton-cachyos] Enable per-game shader cache';                     Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_GENERAL;      VarName: 'PROTON_DISCORD_BRIDGE=1';                               Description: '[proton-cachyos] Enable Discord''s Rich Presence.';                 Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_EXPERIMENTAL; VarName: 'VKD3D_CONFIG=descriptor_heap';                          Description: 'Alternative descriptor heap';                                       Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_EXPERIMENTAL; VarName: 'NGX_DLSS_RR_OVERRIDE=on';                               Description: '[nvidia] Activates Ray Reconstruction';                             Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_EXPERIMENTAL; VarName: 'VKD3D_RTAS_SIZE_MULT=8';                                Description: 'Multiplier for Ray Tracing Acceleration Structures size';           Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_EXPERIMENTAL; VarName: 'PROTON_ZLUDA=1';                                        Description: '[proton-cachyos] Enable 32-bit PhysX on AMD via ZLUDA';             Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_CONTROLLERS;  VarName: 'PROTON_SONY_WINDOWS_DEVICE_NAMES=1';                    Description: '[GE] Use Windows names for Sony controllers';                        Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_CONTROLLERS;  VarName: 'PROTON_STEAM_INPUT_XBOX_PROMPTS=1';                     Description: '[GE] Force Xbox prompts on Steam Deck/Controller';                  Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_CONTROLLERS;  VarName: 'PROTON_SONY_AUTO_XINPUT=0';                             Description: '[GE] Disable Sony XInput auto-fallback';                            Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_CONTROLLERS;  VarName: 'PROTON_SONY_HIDRAW_XINPUT=1';                           Description: '[GE] Force Sony hidraw XInput mode';                                Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_CONTROLLERS;  VarName: 'PROTON_DUALSENSE_HAPTICS_PREFER_NON_EVENT=1';           Description: '[GE] Prefer non-event device for DualSense';                        Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_GENERAL;      VarName: 'PROTON_SPATIAL_SOUND=1';                                Description: '[proton-cachyos] 3D spatial audio on headphones (Steam Audio)';     Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_GENERAL;      VarName: 'PROTON_USE_VISTA_FILE_DIALOG=1';                        Description: '[GE] Use modern Vista-style Open/Save file dialogs';                Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_GRAPHICS;     VarName: 'PROTON_ENABLE_NGX_UPDATER=1';                           Description: '[proton-cachyos] Enable NVIDIA NGX/DLSS model updater';             Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_CONTROLLERS;  VarName: 'PROTON_DUALSENSE_SPEAKER=0';                            Description: '[GE] Mute DualSense / Edge controller speaker';                     Hidden: False),
    (CheckBox: nil; Category: TWEAK_CAT_EXPERIMENTAL; VarName: 'PROTON_VKD3D_DESCRIPTOR_HEAP=1';                        Description: '[GE] Force VK_EXT_descriptor_heap on NVIDIA proprietary';           Hidden: False)
  );

type
  TTweaksMD3Helper = class
  private
    FForm: Tgoverlayform;
    FAnimOffsetY: Integer;
    FTweaksFocusProvider: TGamepadFocusProvider;
    FArgsFocusProvider: TGamepadFocusProvider;
    function IsTweakRowFocusEnabled(AIndex: Integer): Boolean;
    function HandleCustomWheel(AControl: TControl; ADeltaX, ADeltaY: Integer): Boolean;
  public
    constructor Create(AForm: Tgoverlayform);
    destructor Destroy; override;
    procedure SetAnimOffsetY(AOffsetY: Integer);
    procedure InitTweaksMD3;
    procedure RegisterFocusProviders;
    procedure Paint(Sender: TObject);
    procedure MouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure MouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
    procedure MouseLeave(Sender: TObject);
    procedure ScrollChange(Sender: TObject);
    procedure PromptAddLaunchItem(ACategory: Integer);
    procedure ClearCopiedFeedback;
    procedure CopyEntryText(const AText: string; ARowIdx: Integer; AIsArgsTab: Boolean);
    function ApplyEditAtRow(ARow, ACategory: Integer; const ANewValue: string; out AErrMsg: string): Boolean;
    procedure EditEntryAtRow(ARow, ACategory: Integer; AIsArgsTab: Boolean);
    procedure FABClick(Sender: TObject);
    function ItemHeight: Integer;
    function HeaderHeight: Integer;
    procedure InitTweaksCards;
    procedure SaveTweaksConfig;
    procedure LoadTweaksFromFGMod;
    function BuildTweaksFocusLayout(APaintBox: TPaintBox): TTweakFocusLayout;
    function BuildArgsFocusLayout(APaintBox: TPaintBox): TTweakFocusLayout;
    function IsFocusItemEnabled(const AItem: TTweakFocusLayoutItem): Boolean;
    function ActivateFocusItem(const AItem: TTweakFocusLayoutItem): Boolean;
    procedure EnsureFocusItemVisible(const AItem: TTweakFocusLayoutItem; AAnchor: TPaintBox);
    property TweaksFocusProvider: TGamepadFocusProvider read FTweaksFocusProvider;
    property ArgsFocusProvider: TGamepadFocusProvider read FArgsFocusProvider;
  end;

function GetTweakRowCheckBox(Form: Tgoverlayform; Index: Integer): TCheckBox;
// Header caption for a TWEAK_CAT_* value. Display only: nothing branches on
// the string it returns.
function TweakCategoryName(ACategory: Integer): string;
function FindPredefinedArg(const AArg: string; out ADesc: string): Boolean;
function FindPredefinedWrapper(const ACmd: string; out ADesc: string): Boolean;
function IsLaunchArgument(const AText: string): Boolean;
procedure ParseToggleCommandLine(const ALine: string; out ACmd: string; out AEnabled: Boolean);
procedure ReadRawConfigSection(const AFilePath, ASectionName: string; AOutLines: TStrings);
procedure WriteRawConfigSection(const AFilePath, ASectionName: string; ALines: TStrings);
procedure InsertTweaksGridRow(AGrid: TStringGrid; AInsertAt: Integer);
procedure GetItemActionRects(const ARect: TRect; AShowReorder, AShowCopy, AShowEdit: Boolean;
  out ACopyRect, AEditRect, AUpRect, ADownRect: TRect; out ARightLimitX: Integer);

implementation

uses
  {$IFDEF LCLqt6}
  qt6,
  qtobjects,
  {$ELSE}
  qt5,
  {$ENDIF}
  scroll_input, scroll_router;

const
  CARD_MARGIN_X      = 4;
  CARD_GAP           = 10;
  CARD_HDR_H         = 32;
  INFO_BANNER_H      = 34;
  CARD_PAD_BOTTOM    = 8;
  ITEM_H             = 50;
  CARD_CORNER_RADIUS = 6;

type
  TTweaksFocusProviderImpl = class(TGamepadFocusProvider)
  private
    FForm: Tgoverlayform;
    FHelper: TTweaksMD3Helper;
    FAnchor: TPaintBox;
    FIsArgs: Boolean;
    FLayout: TTweakFocusLayout;
  public
    constructor Create(AHelper: TTweaksMD3Helper; AAnchor: TPaintBox;
      AIsArgs: Boolean);
    procedure RefreshLayout;
    procedure RebuildTargets; override;
    function ItemRect(AIndex: Integer): TRect;
  end;

  TTweaksFocusTarget = class(TGamepadVirtualTarget)
  private
    FHelper: TTweaksMD3Helper;
    FItem: TTweakFocusLayoutItem;
    FIndex: Integer;
  public
    constructor Create(AProvider: TTweaksFocusProviderImpl;
      const AItem: TTweakFocusLayoutItem; AAnchor: TPaintBox;
      AHelper: TTweaksMD3Helper; AIndex: Integer);
    function GetBounds: TRect; override;
    function IsEnabled: Boolean; override;
    function Activate: Boolean; override;
    procedure EnsureVisible; override;
  end;

function TweakItemRect(AInnerLeft, AInnerRight, AColGap, AColW,
  ATopBase, AIndex, AItemHeight: Integer; AIs2Col: Boolean): TRect;
var
  Col, Row: Integer;
begin
  if AIs2Col then
  begin
    Col := AIndex mod 2;
    Row := AIndex div 2;
    if Col = 0 then
      Result := Rect(AInnerLeft, ATopBase + Row * AItemHeight,
        AInnerLeft + AColW, ATopBase + (Row + 1) * AItemHeight)
    else
      Result := Rect(AInnerLeft + AColW + AColGap,
        ATopBase + Row * AItemHeight, AInnerRight,
        ATopBase + (Row + 1) * AItemHeight);
  end
  else
    Result := Rect(AInnerLeft, ATopBase + AIndex * AItemHeight,
      AInnerRight, ATopBase + (AIndex + 1) * AItemHeight);
end;

function TweakOrderedItemRect(AInnerLeft, AInnerRight, ATopBase,
  AIndex, AItemHeight: Integer): TRect;
begin
  Result := Rect(AInnerLeft, ATopBase + AIndex * AItemHeight,
    AInnerRight, ATopBase + (AIndex + 1) * AItemHeight);
end;

constructor TTweaksFocusProviderImpl.Create(AHelper: TTweaksMD3Helper;
  AAnchor: TPaintBox; AIsArgs: Boolean);
begin
  inherited Create;
  FHelper := AHelper;
  FForm := AHelper.FForm;
  FAnchor := AAnchor;
  FIsArgs := AIsArgs;
end;

procedure TTweaksFocusProviderImpl.RefreshLayout;
begin
  if FIsArgs then
    FLayout := FHelper.BuildArgsFocusLayout(FAnchor)
  else
    FLayout := FHelper.BuildTweaksFocusLayout(FAnchor);
end;

procedure TTweaksFocusProviderImpl.RebuildTargets;
var
  i: Integer;
  T: TTweaksFocusTarget;
begin
  ClearTargets;
  RefreshLayout;
  for i := 0 to High(FLayout) do
  begin
    T := TTweaksFocusTarget.Create(Self, FLayout[i], FAnchor, FHelper, i);
    AddTarget(T);
  end;
end;

function TTweaksFocusProviderImpl.ItemRect(AIndex: Integer): TRect;
begin
  if (AIndex >= 0) and (AIndex < Length(FLayout)) then
    Result := FLayout[AIndex].Rect
  else
    Result := Rect(0, 0, 0, 0);
end;

constructor TTweaksFocusTarget.Create(AProvider: TTweaksFocusProviderImpl;
  const AItem: TTweakFocusLayoutItem; AAnchor: TPaintBox;
  AHelper: TTweaksMD3Helper; AIndex: Integer);
begin
  inherited Create(AProvider, AItem.Key, AAnchor);
  FHelper := AHelper;
  FItem := AItem;
  FIndex := AIndex;
end;

function TTweaksFocusTarget.GetBounds: TRect;
begin
  Result := TTweaksFocusProviderImpl(Provider).ItemRect(FIndex);
end;

function TTweaksFocusTarget.IsEnabled: Boolean;
begin
  Result := FHelper.IsFocusItemEnabled(FItem);
end;

function TTweaksFocusTarget.Activate: Boolean;
begin
  Result := FHelper.ActivateFocusItem(FItem);
end;

procedure TTweaksFocusTarget.EnsureVisible;
var
  P: TTweaksFocusProviderImpl;
begin
  P := TTweaksFocusProviderImpl(Provider);
  P.RefreshLayout;
  FItem.Rect := P.ItemRect(FIndex);
  FHelper.EnsureFocusItemVisible(FItem, TPaintBox(Anchor));
  P.RefreshLayout;
end;

function TweakCategoryName(ACategory: Integer): string;
begin
  case ACategory of
    TWEAK_CAT_GENERAL:      Result := 'General';
    TWEAK_CAT_GRAPHICS:     Result := 'Graphics';
    TWEAK_CAT_PERF:         Result := 'Performance';
    TWEAK_CAT_LATENCY:      Result := 'Latency reduction';
    TWEAK_CAT_CONTROLLERS:  Result := 'Controllers';
    TWEAK_CAT_EXPERIMENTAL: Result := 'Experimental';
    TWEAK_CAT_CUSTOM:       Result := 'Custom';
    TWEAK_CAT_ARGS:         Result := 'Launch Arguments';
    TWEAK_CAT_PRELAUNCH:    Result := 'Pre-Launch Commands';
    TWEAK_CAT_WRAPPERS:     Result := 'Wrapper Commands';
    TWEAK_CAT_POSTLAUNCH:   Result := 'Post-Launch Commands';
  else
    Result := '';
  end;
end;

function FindPredefinedArg(const AArg: string; out ADesc: string): Boolean;
var
  i: Integer;
begin
  Result := False;
  ADesc := '';
  for i := 0 to PREDEFINED_ARG_COUNT - 1 do
  begin
    if SameText(PREDEFINED_ARGS[i].Arg, AArg) then
    begin
      ADesc := PREDEFINED_ARGS[i].Description;
      Result := True;
      Exit;
    end;
  end;
end;

function FindPredefinedWrapper(const ACmd: string; out ADesc: string): Boolean;
var
  i: Integer;
begin
  Result := False;
  ADesc := '';
  for i := 0 to PREDEFINED_WRAPPER_COUNT - 1 do
  begin
    if SameText(PREDEFINED_WRAPPERS[i].Arg, ACmd) then
    begin
      ADesc := PREDEFINED_WRAPPERS[i].Description;
      Result := True;
      Exit;
    end;
  end;
end;

procedure ParseToggleCommandLine(const ALine: string; out ACmd: string; out AEnabled: Boolean);
var
  S: string;
begin
  S := Trim(ALine);
  if (Length(S) >= 2) and (Copy(S, Length(S) - 1, 2) = '=1') then
  begin
    ACmd := Trim(Copy(S, 1, Length(S) - 2));
    AEnabled := True;
  end
  else if (Length(S) >= 2) and (Copy(S, Length(S) - 1, 2) = '=0') then
  begin
    ACmd := Trim(Copy(S, 1, Length(S) - 2));
    AEnabled := False;
  end
  else
  begin
    ACmd := S;
    AEnabled := True;
  end;
end;

procedure ReadRawConfigSection(const AFilePath, ASectionName: string; AOutLines: TStrings);
var
  Lines: TStringList;
  i: Integer;
  TrimLine, SecName: string;
  InSection: Boolean;
begin
  if (AFilePath = '') or not FileExists(AFilePath) or not Assigned(AOutLines) then Exit;
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(AFilePath);
    InSection := False;
    for i := 0 to Lines.Count - 1 do
    begin
      TrimLine := Trim(Lines[i]);
      if (TrimLine = '') or (TrimLine[1] = ';') or (TrimLine[1] = '#') then
        Continue;
      if (Length(TrimLine) >= 2) and (TrimLine[1] = '[') and (TrimLine[Length(TrimLine)] = ']') then
      begin
        SecName := Trim(Copy(TrimLine, 2, Length(TrimLine) - 2));
        InSection := SameText(SecName, ASectionName);
        Continue;
      end;
      if InSection then
        AOutLines.Add(TrimLine);
    end;
  finally
    Lines.Free;
  end;
end;

procedure WriteRawConfigSection(const AFilePath, ASectionName: string; ALines: TStrings);
var
  FileLines: TStringList;
  i, SecStart, SecEnd: Integer;
  TrimLine, SecName: string;
  HasLines: Boolean;
begin
  if AFilePath = '' then Exit;
  HasLines := Assigned(ALines) and (ALines.Count > 0);
  if (not FileExists(AFilePath)) and (not HasLines) then Exit;

  FileLines := TStringList.Create;
  try
    if FileExists(AFilePath) then
      FileLines.LoadFromFile(AFilePath);

    SecStart := -1;
    SecEnd := FileLines.Count;
    for i := 0 to FileLines.Count - 1 do
    begin
      TrimLine := Trim(FileLines[i]);
      if (Length(TrimLine) >= 2) and (TrimLine[1] = '[') and (TrimLine[Length(TrimLine)] = ']') then
      begin
        SecName := Trim(Copy(TrimLine, 2, Length(TrimLine) - 2));
        if SecStart < 0 then
        begin
          if SameText(SecName, ASectionName) then
            SecStart := i;
        end
        else
        begin
          SecEnd := i;
          Break;
        end;
      end;
    end;

    if SecStart >= 0 then
    begin
      for i := SecEnd - 1 downto SecStart do
        FileLines.Delete(i);
      if HasLines then
      begin
        FileLines.Insert(SecStart, '[' + ASectionName + ']');
        for i := 0 to ALines.Count - 1 do
          FileLines.Insert(SecStart + 1 + i, ALines[i]);
        if (SecStart + 1 + ALines.Count < FileLines.Count) and (Trim(FileLines[SecStart + 1 + ALines.Count]) <> '') then
          FileLines.Insert(SecStart + 1 + ALines.Count, '');
      end
      else
      begin
        // Clean up extra blank line left after section removal
        while (SecStart < FileLines.Count) and (Trim(FileLines[SecStart]) = '') do
          FileLines.Delete(SecStart);
      end;
    end
    else if HasLines then
    begin
      if (FileLines.Count > 0) and (Trim(FileLines[FileLines.Count - 1]) <> '') then
        FileLines.Add('');
      FileLines.Add('[' + ASectionName + ']');
      for i := 0 to ALines.Count - 1 do
        FileLines.Add(ALines[i]);
    end;

    ForceDirectories(ExtractFilePath(AFilePath));
    FileLines.SaveToFile(AFilePath);
  finally
    FileLines.Free;
  end;
end;

function IsLaunchArgument(const AText: string): Boolean;
var
  Trimmed: string;
begin
  Trimmed := Trim(AText);
  Result := (Pos('-', Trimmed) = 1) or
            (Pos('+', Trimmed) = 1);
end;

function IsPredefinedTweakKey(const AKey: string): Boolean;
begin
  Result := SameText(AKey, 'SteamDeck') or
            SameText(AKey, 'PROTON_ENABLE_HDR') or
            SameText(AKey, 'ENABLE_HDR_WSI') or
            SameText(AKey, 'DXVK_HDR') or
            SameText(AKey, 'PROTON_ENABLE_WAYLAND') or
            SameText(AKey, 'PROTON_LOG') or
            SameText(AKey, 'PROTON_USE_SDL') or
            SameText(AKey, 'OBS_VKCAPTURE') or
            SameText(AKey, 'RADV_PERFTEST') or
            SameText(AKey, 'PROTON_HIDE_NVIDIA_GPU') or
            SameText(AKey, 'PROTON_ENABLE_NVAPI') or
            SameText(AKey, 'PROTON_USE_WINED3D') or
            SameText(AKey, 'MESA_LOADER_DRIVER_OVERRIDE') or
            SameText(AKey, '__GLX_VENDOR_LIBRARY_NAME') or
            SameText(AKey, 'PROTON_FSR4_UPGRADE') or
            SameText(AKey, 'PROTON_DLSS_UPGRADE') or
            SameText(AKey, 'PROTON_XESS_UPGRADE') or
            SameText(AKey, 'game-performance') or
            SameText(AKey, 'game_performance') or
            SameText(AKey, 'PROTON_USE_WOW64') or
            SameText(AKey, 'PROTON_FORCE_LARGE_ADDRESS_AWARE') or
            SameText(AKey, 'STAGING_SHARED_MEMORY') or
            SameText(AKey, 'PROTON_NO_NTSYNC') or
            SameText(AKey, 'PROTON_HEAP_DELAY_FREE') or
            SameText(AKey, 'ENABLE_LAYER_MESA_ANTI_LAG') or
            SameText(AKey, 'RADV_DEBUG') or
            SameText(AKey, 'LOW_LATENCY_LAYER') or
            SameText(AKey, 'LOW_LATENCY_LAYER_REFLEX') or
            SameText(AKey, 'LOW_LATENCY_LAYER_SPOOF_NVIDIA') or
            SameText(AKey, 'DXVK_CONFIG') or
            SameText(AKey, 'PROTON_VKD3D_LOWLATENCY') or
            SameText(AKey, 'PROTON_DXVK_LOWLATENCY') or
            SameText(AKey, 'PROTON_LOCAL_SHADER_CACHE') or
            SameText(AKey, 'PROTON_DISCORD_BRIDGE') or
            SameText(AKey, 'VKD3D_CONFIG') or
            SameText(AKey, 'PROTON_VKD3D_HEAP') or
            SameText(AKey, 'NGX_DLSS_RR_OVERRIDE') or
            SameText(AKey, 'VKD3D_RTAS_SIZE_MULT') or
            SameText(AKey, 'PROTON_ZLUDA') or
            SameText(AKey, 'PROTON_SONY_WINDOWS_DEVICE_NAMES') or
            SameText(AKey, 'PROTON_STEAM_INPUT_XBOX_PROMPTS') or
            SameText(AKey, 'PROTON_SONY_AUTO_XINPUT') or
            SameText(AKey, 'PROTON_SONY_HIDRAW_XINPUT') or
            SameText(AKey, 'PROTON_DUALSENSE_HAPTICS_PREFER_NON_EVENT') or
            SameText(AKey, 'PROTON_SPATIAL_SOUND') or
            SameText(AKey, 'PROTON_USE_VISTA_FILE_DIALOG') or
            SameText(AKey, 'PROTON_ENABLE_NGX_UPDATER') or
            SameText(AKey, 'PROTON_DUALSENSE_SPEAKER') or
            SameText(AKey, 'PROTON_VKD3D_DESCRIPTOR_HEAP') or
            SameText(AKey, 'DXIL_SPIRV_CONFIG') or
            SameText(AKey, 'MANGOHUD_CONFIGFILE');
end;

procedure ParseTweakLine(const ALine: string; out AKey, AVal: string);
var
  p: Integer;
  CleanLine: string;
begin
  CleanLine := Trim(ALine);
  p := Pos('#customenv', CleanLine);
  if p > 0 then
    CleanLine := Trim(Copy(CleanLine, 1, p - 1));
  p := Pos('=', CleanLine);
  if p > 0 then
  begin
    AKey := Trim(Copy(CleanLine, 1, p - 1));
    AVal := Trim(Copy(CleanLine, p + 1, MaxInt));
  end
  else
  begin
    AKey := CleanLine;
    AVal := '';
  end;
end;

function FormatTweakLine(const AKey, AVal: string): string;
begin
  if AVal <> '' then
    Result := AKey + '=' + AVal
  else
    Result := AKey;
end;

procedure ParseArgLine(const ALine: string; out AArg, AToggle: string);
var
  p, j: Integer;
  CleanLine: string;
begin
  CleanLine := Trim(ALine);
  p := 0;
  for j := Length(CleanLine) downto 1 do
    if CleanLine[j] = '=' then
    begin
      p := j;
      Break;
    end;
  if p > 0 then
  begin
    AArg := Trim(Copy(CleanLine, 1, p - 1));
    AToggle := Trim(Copy(CleanLine, p + 1, MaxInt));
  end
  else
  begin
    AArg := CleanLine;
    AToggle := '';
  end;
end;

function FindTweakInList(AList: TStringList; const AKey: string; out AVal: string): Boolean;
var
  idx: Integer;
  K, V: string;
begin
  Result := False;
  AVal := '';
  if not Assigned(AList) then Exit;
  for idx := 0 to AList.Count - 1 do
  begin
    ParseTweakLine(AList[idx], K, V);
    if SameText(K, AKey) then
    begin
      AVal := V;
      Result := True;
      Exit;
    end;
  end;
end;

function FindArgInList(AList: TStringList; const AArg: string): Boolean;
var
  idx: Integer;
  K, V: string;
begin
  Result := False;
  if not Assigned(AList) then Exit;
  for idx := 0 to AList.Count - 1 do
  begin
    ParseArgLine(AList[idx], K, V);
    if SameText(K, AArg) then
    begin
      Result := (V = '1') or (V = '');
      Exit;
    end;
  end;
end;

function FindCommandInRawList(AList: TStringList; const ACmd: string; out AEnabled: Boolean): Boolean;
var
  idx: Integer;
  K: string;
  En: Boolean;
begin
  Result := False;
  AEnabled := False;
  if not Assigned(AList) then Exit;
  for idx := 0 to AList.Count - 1 do
  begin
    ParseToggleCommandLine(AList[idx], K, En);
    if SameText(K, ACmd) then
    begin
      AEnabled := En;
      Result := True;
      Exit;
    end;
  end;
end;

procedure SwapTweaksGridRows(AGrid: TStringGrid; RowA, RowB: Integer);
var
  Col: Integer;
  Tmp: string;
begin
  if (not Assigned(AGrid)) or (RowA = RowB) then Exit;
  if (RowA < 0) or (RowB < 0) or (RowA >= AGrid.RowCount) or (RowB >= AGrid.RowCount) then Exit;
  for Col := 0 to AGrid.ColCount - 1 do
  begin
    Tmp := AGrid.Cells[Col, RowA];
    AGrid.Cells[Col, RowA] := AGrid.Cells[Col, RowB];
    AGrid.Cells[Col, RowB] := Tmp;
  end;
end;

procedure InsertTweaksGridRow(AGrid: TStringGrid; AInsertAt: Integer);
var
  r, Col, InsertIdx: Integer;
begin
  if not Assigned(AGrid) then Exit;
  InsertIdx := AInsertAt;
  if InsertIdx < 0 then InsertIdx := 0;
  if InsertIdx > AGrid.RowCount then InsertIdx := AGrid.RowCount;

  AGrid.RowCount := AGrid.RowCount + 1;
  for r := AGrid.RowCount - 2 downto InsertIdx do
    for Col := 0 to AGrid.ColCount - 1 do
      AGrid.Cells[Col, r + 1] := AGrid.Cells[Col, r];

  for Col := 0 to AGrid.ColCount - 1 do
    AGrid.Cells[Col, InsertIdx] := '';
end;

procedure GetItemActionRects(const ARect: TRect; AShowReorder, AShowCopy, AShowEdit: Boolean;
  out ACopyRect, AEditRect, AUpRect, ADownRect: TRect; out ARightLimitX: Integer);
var
  ToggleX, BtnTop, BtnBot, CursorRight: Integer;
  HasAny: Boolean;
begin
  ACopyRect := Rect(0, 0, 0, 0);
  AEditRect := Rect(0, 0, 0, 0);
  AUpRect   := Rect(0, 0, 0, 0);
  ADownRect := Rect(0, 0, 0, 0);

  ToggleX := ARect.Right - 46;
  BtnTop := ARect.Top + (ARect.Height - 22) div 2;
  BtnBot := BtnTop + 22;
  CursorRight := ToggleX - 6;
  HasAny := False;

  if AShowReorder then
  begin
    ADownRect := Rect(CursorRight - 18, BtnTop, CursorRight, BtnBot);
    Dec(CursorRight, 20);
    AUpRect := Rect(CursorRight - 18, BtnTop, CursorRight, BtnBot);
    Dec(CursorRight, 20);
    HasAny := True;
    if AShowEdit or AShowCopy then
      Dec(CursorRight, 2);
  end;

  if AShowEdit then
  begin
    AEditRect := Rect(CursorRight - 18, BtnTop, CursorRight, BtnBot);
    Dec(CursorRight, 20);
    HasAny := True;
  end;

  if AShowCopy then
  begin
    ACopyRect := Rect(CursorRight - 18, BtnTop, CursorRight, BtnBot);
    Dec(CursorRight, 20);
    HasAny := True;
  end;

  if HasAny then
    ARightLimitX := CursorRight - 4
  else
    ARightLimitX := ToggleX;
end;

function GetTweakRowCheckBox(Form: Tgoverlayform; Index: Integer): TCheckBox;
begin
  case Index of
    0: Result := Form.simdeckCheckBox;
    1: Result := Form.gamemodeCheckBox;
    2: Result := Form.enhdrCheckBox;
    3: Result := Form.enwaylandCheckBox;
    4: Result := Form.actprotonlogsCheckBox;
    5: Result := Form.usesdlCheckBox;
    6: Result := Form.obs_vkcaptureCheckBox;
    7: Result := Form.emurtCheckBox;
    8: Result := Form.hidenvidiaCheckBox;
    9: Result := Form.forcenvapiCheckBox;
    10: Result := Form.wined3dCheckBox;
    11: Result := Form.forcezinkCheckBox;
    12: Result := Form.nofastclearsCheckBox;
    13: Result := Form.FFSR4UpgradeCheckBox;
    14: Result := Form.FDLSSUpgradeCheckBox;
    15: Result := Form.FXeSSUpgradeCheckBox;
    16: Result := Form.gameperfCheckBox;
    17: Result := Form.wow64CheckBox;
    18: Result := Form.largeaddressCheckBox;
    19: Result := Form.stagememCheckBox;
    20: Result := Form.disablentsyncCheckBox;
    21: Result := Form.heapdelayCheckBox;
    22: Result := Form.FReEngineRTCheckBox;
    23: Result := Form.FLowLatencyCheckBox;
    24: Result := Form.FLowLatencyReflexCheckBox;
    25: Result := Form.FLowLatencySpoofNvidiaCheckBox;
    26: Result := Form.FLowLatencyHideAmdGpuCheckBox;
    27: Result := Form.FAntilagCheckBox;
    28: Result := Form.FProtonVkd3dLowLatencyCheckBox;
    29: Result := Form.FProtonLocalShaderCacheCheckBox;
    30: Result := Form.FProtonDiscordBridgeCheckBox;
    31: Result := Form.FProtonVkd3dHeapCheckBox;
    32: Result := Form.FNvidiaDlssRROverrideCheckBox;
    33: Result := Form.FVkd3dRtasSizeMultCheckBox;
    34: Result := Form.FProtonZludaCheckBox;
    35: Result := Form.FProtonSonyWinDevNamesCheckBox;
    36: Result := Form.FProtonSteamInputXboxCheckBox;
    37: Result := Form.FProtonSonyAutoXInputCheckBox;
    38: Result := Form.FProtonSonyHidrawXInputCheckBox;
    39: Result := Form.FProtonDualSenseNonEvCheckBox;
    40: Result := Form.FProtonSpatialSoundCheckBox;
    41: Result := Form.FProtonVistaFileDialogCheckBox;
    42: Result := Form.FProtonNgxUpdaterCheckBox;
    43: Result := Form.FProtonDualSenseSpeakerCheckBox;
    44: Result := Form.FProtonVkd3dDescHeapCheckBox;
  else
    Result := nil;
  end;
end;

function IsTweakRowHidden(Form: Tgoverlayform; ACheckBox: TCheckBox): Boolean;
var
  i: Integer;
begin
  Result := False;
  if not Assigned(ACheckBox) then Exit;
  for i := 0 to TWEAK_ROW_COUNT - 1 do
    if GetTweakRowCheckBox(Form, i) = ACheckBox then
      Exit(TWEAK_ROWS[i].Hidden);
end;

constructor TTweaksMD3Helper.Create(AForm: Tgoverlayform);
begin
  FForm := AForm;
  FAnimOffsetY := 0;
  FTweaksFocusProvider := nil;
  FArgsFocusProvider := nil;
end;

destructor TTweaksMD3Helper.Destroy;
begin
  if Assigned(FForm) then
  begin
    if Assigned(FForm.FTweaksPaintBox) then
      ScrollRouter.UnregisterCustomScroller(FForm.FTweaksPaintBox);
    if Assigned(FForm.FArgsPaintBox) then
      ScrollRouter.UnregisterCustomScroller(FForm.FArgsPaintBox);
  end;
  if Assigned(FForm) and Assigned(FForm.FGamepadNav) then
  begin
    if Assigned(FTweaksFocusProvider) then
      FForm.FGamepadNav.UnregisterFocusProvider(FTweaksFocusProvider);
    if Assigned(FArgsFocusProvider) then
      FForm.FGamepadNav.UnregisterFocusProvider(FArgsFocusProvider);
  end;
  FreeAndNil(FTweaksFocusProvider);
  FreeAndNil(FArgsFocusProvider);
  inherited Destroy;
end;

procedure TTweaksMD3Helper.RegisterFocusProviders;
begin
  if not Assigned(FForm) or not Assigned(FForm.FGamepadNav) then Exit;
  if Assigned(FTweaksFocusProvider) then
    FForm.FGamepadNav.RegisterFocusProvider(FTweaksFocusProvider);
  if Assigned(FArgsFocusProvider) then
    FForm.FGamepadNav.RegisterFocusProvider(FArgsFocusProvider);
end;

function TTweaksMD3Helper.IsTweakRowFocusEnabled(AIndex: Integer): Boolean;
var
  Chk: TCheckBox;
  IsKorthos: Boolean;
begin
  Result := False;
  if (AIndex < 0) or (AIndex >= TWEAK_ROW_COUNT) then Exit;
  Chk := GetTweakRowCheckBox(FForm, AIndex);
  if not Assigned(Chk) then Exit;
  if (TWEAK_ROWS[AIndex].VarName = '#gamemode') and
     (not FForm.IsGamemodeInstalled) then
    Exit;

  IsKorthos := (Chk = FForm.FLowLatencyCheckBox) or
               (Chk = FForm.FLowLatencyReflexCheckBox) or
               (Chk = FForm.FLowLatencySpoofNvidiaCheckBox) or
               (Chk = FForm.FLowLatencyHideAmdGpuCheckBox);

  if (Chk = FForm.FAntilagCheckBox) and (not Chk.Checked) and
     (FForm.FLowLatencyCheckBox.Checked or
      FForm.FLowLatencyReflexCheckBox.Checked or
      FForm.FLowLatencySpoofNvidiaCheckBox.Checked or
      FForm.FLowLatencyHideAmdGpuCheckBox.Checked) then
    Exit;

  if IsKorthos and (not Chk.Checked) and FForm.FAntilagCheckBox.Checked then
    Exit;

  if IsKorthos and (not Chk.Checked) and
     FForm.FProtonVkd3dLowLatencyCheckBox.Checked then
    Exit;

  if (Chk = FForm.FProtonVkd3dLowLatencyCheckBox) and (not Chk.Checked) and
     (FForm.FLowLatencyCheckBox.Checked or
      FForm.FLowLatencyReflexCheckBox.Checked or
      FForm.FLowLatencySpoofNvidiaCheckBox.Checked or
      FForm.FLowLatencyHideAmdGpuCheckBox.Checked) then
    Exit;

  if (Chk = FForm.FLowLatencySpoofNvidiaCheckBox) and (not Chk.Checked) and
     FForm.FLowLatencyHideAmdGpuCheckBox.Checked then
    Exit;

  if (Chk = FForm.FLowLatencyHideAmdGpuCheckBox) and (not Chk.Checked) and
     FForm.FLowLatencySpoofNvidiaCheckBox.Checked then
    Exit;

  Result := True;
end;

function TTweaksMD3Helper.IsFocusItemEnabled(
  const AItem: TTweakFocusLayoutItem): Boolean;
begin
  Result := (not Assigned(FForm.FTweaksMasterToggle)) or
            FForm.FTweaksMasterToggle.Checked;
  if not Result then Exit;

  case AItem.Kind of
    tfkTweak:
      Result := IsTweakRowFocusEnabled(AItem.TweakIndex);
    tfkCustomVar, tfkPredefinedArg, tfkCustomArg:
      Result := True;
    tfkOrderedCmd:
      Result := not ((AItem.Category = TWEAK_CAT_WRAPPERS) and
                     SameText(FForm.FTweaksGrid.Cells[2, AItem.GridRow], 'gamemoderun') and
                     (not FForm.IsGamemodeInstalled));
  end;
end;

function TTweaksMD3Helper.ActivateFocusItem(
  const AItem: TTweakFocusLayoutItem): Boolean;
var
  Chk: TCheckBox;
  r: Integer;
  ArgText: string;
begin
  Result := False;
  if not IsFocusItemEnabled(AItem) then Exit;
  if not Assigned(FForm.FTweaksGrid) then Exit;

  case AItem.Kind of
    tfkTweak:
      begin
        Chk := GetTweakRowCheckBox(FForm, AItem.TweakIndex);
        if not Assigned(Chk) then Exit;
        Chk.Checked := not Chk.Checked;
        if Assigned(FForm.FTweaksPaintBox) then
          FForm.FTweaksPaintBox.Invalidate;
        FForm.TriggerAutoSave;
        Result := True;
      end;

    tfkCustomVar:
      begin
        r := AItem.GridRow;
        if (r < 1 + TWEAK_ROW_COUNT) or (r >= FForm.FTweaksGrid.RowCount) then Exit;
        if FForm.FTweaksGrid.Cells[0, r] = '1' then
          FForm.FTweaksGrid.Cells[0, r] := '0'
        else
          FForm.FTweaksGrid.Cells[0, r] := '1';
        if Assigned(FForm.FTweaksPaintBox) then
          FForm.FTweaksPaintBox.Invalidate;
        FForm.TriggerAutoSave;
        Result := True;
      end;

    tfkPredefinedArg:
      begin
        ArgText := PREDEFINED_ARGS[AItem.TweakIndex].Arg;
        for r := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
          if (FForm.FTweaksGrid.Cells[1, r] = TweakCategoryName(TWEAK_CAT_ARGS)) and
             SameText(FForm.FTweaksGrid.Cells[2, r], ArgText) then
          begin
            if FForm.FTweaksGrid.Cells[0, r] = '1' then
              FForm.FTweaksGrid.Cells[0, r] := '0'
            else
              FForm.FTweaksGrid.Cells[0, r] := '1';
            if Assigned(FForm.FArgsPaintBox) then
              FForm.FArgsPaintBox.Invalidate;
            FForm.TriggerAutoSave;
            Result := True;
            Exit;
          end;
      end;

    tfkCustomArg, tfkOrderedCmd:
      begin
        r := AItem.GridRow;
        if (r < 1 + TWEAK_ROW_COUNT) or (r >= FForm.FTweaksGrid.RowCount) then Exit;
        if FForm.FTweaksGrid.Cells[0, r] = '1' then
          FForm.FTweaksGrid.Cells[0, r] := '0'
        else
          FForm.FTweaksGrid.Cells[0, r] := '1';
        if Assigned(FForm.FArgsPaintBox) then
          FForm.FArgsPaintBox.Invalidate;
        FForm.TriggerAutoSave;
        Result := True;
      end;
  end;
end;

procedure TTweaksMD3Helper.EnsureFocusItemVisible(
  const AItem: TTweakFocusLayoutItem; AAnchor: TPaintBox);
var
  IsArgs: Boolean;
  PB: TPaintBox;
  SB: TScrollBar;
  R: TRect;
  ScrollPos, MaxScroll, Margin, NewPos: Integer;
begin
  if not Assigned(AAnchor) then Exit;
  IsArgs := Assigned(FForm.FArgsPaintBox) and (AAnchor = FForm.FArgsPaintBox);
  if IsArgs then
  begin
    PB := FForm.FArgsPaintBox;
    SB := FForm.FArgsScrollBar;
    ScrollPos := FForm.FArgsScrollPos;
  end
  else
  begin
    PB := FForm.FTweaksPaintBox;
    SB := FForm.FTweaksScrollBar;
    ScrollPos := FForm.FTweaksScrollPos;
  end;
  if not Assigned(PB) or not Assigned(SB) then Exit;

  Margin := 24;
  R := AItem.Rect;
  NewPos := ScrollPos;
  if R.Top < Margin then
    NewPos := ScrollPos + (R.Top - Margin)
  else if R.Bottom > PB.ClientHeight - Margin then
    NewPos := ScrollPos + (R.Bottom - (PB.ClientHeight - Margin));

  MaxScroll := Max(0, SB.Max);
  if NewPos < 0 then NewPos := 0;
  if NewPos > MaxScroll then NewPos := MaxScroll;
  if NewPos = ScrollPos then Exit;

  if IsArgs then
    FForm.FArgsScrollPos := NewPos
  else
    FForm.FTweaksScrollPos := NewPos;
  SB.Position := NewPos;
  PB.Invalidate;
end;

procedure TTweaksMD3Helper.SetAnimOffsetY(AOffsetY: Integer);
begin
  FAnimOffsetY := AOffsetY;
end;

function TTweaksMD3Helper.ItemHeight: Integer;
begin
  Result := 50;
end;

function TTweaksMD3Helper.HeaderHeight: Integer;
begin
  Result := 32;
end;

function TTweaksMD3Helper.BuildTweaksFocusLayout(
  APaintBox: TPaintBox): TTweakFocusLayout;
var
  Is2Col, MasterOn: Boolean;
  CardLeft, CardRight, InnerLeft, InnerRight, InnerW, ColGap, ColW: Integer;
  Y, CatIdx, ItemCount, BannerH, Rows, CardH, CatItemCount, i: Integer;
  CustomVarCount, CustomItemCount: Integer;
  R: TRect;
  CatName: string;
  Chk: TCheckBox;

  procedure AddItem(AKind: TTweakFocusItemKind; const AKey: string;
    ACategory, ATweakIndex, AGridRow, AOrderedIndex: Integer;
    const ARect: TRect; AEnabled: Boolean);
  var
    N: Integer;
  begin
    N := Length(Result);
    SetLength(Result, N + 1);
    Result[N].Kind := AKind;
    Result[N].Key := AKey;
    Result[N].Category := ACategory;
    Result[N].TweakIndex := ATweakIndex;
    Result[N].GridRow := AGridRow;
    Result[N].OrderedIndex := AOrderedIndex;
    Result[N].Rect := ARect;
    Result[N].Enabled := AEnabled;
  end;

begin
  SetLength(Result, 0);
  if not Assigned(APaintBox) then Exit;

  Is2Col := APaintBox.Width >= 700;
  MasterOn := (not Assigned(FForm.FTweaksMasterToggle)) or
             FForm.FTweaksMasterToggle.Checked;
  CardLeft := CARD_MARGIN_X;
  CardRight := APaintBox.Width - CARD_MARGIN_X;
  InnerLeft := CardLeft + 8;
  InnerRight := CardRight - 8;
  InnerW := InnerRight - InnerLeft;
  ColGap := 8;
  ColW := (InnerW - ColGap) div 2;
  Y := -FForm.FTweaksScrollPos + CARD_GAP + FAnimOffsetY;

  for CatIdx := 0 to 5 do
  begin
    ItemCount := 0;
    for i := 0 to TWEAK_ROW_COUNT - 1 do
      if (TWEAK_ROWS[i].Category = CatIdx) and (not TWEAK_ROWS[i].Hidden) then
        Inc(ItemCount);
    if ItemCount = 0 then Continue;

    BannerH := 0;
    if CatIdx = TWEAK_CAT_EXPERIMENTAL then
      BannerH := INFO_BANNER_H + CARD_PAD_BOTTOM;

    if Is2Col then
      Rows := (ItemCount + 1) div 2
    else
      Rows := ItemCount;
    CardH := CARD_HDR_H + BannerH + (Rows * ITEM_H) + CARD_PAD_BOTTOM;

    CatItemCount := 0;
    for i := 0 to TWEAK_ROW_COUNT - 1 do
    begin
      if (TWEAK_ROWS[i].Category <> CatIdx) or TWEAK_ROWS[i].Hidden then
        Continue;
      R := TweakItemRect(InnerLeft, InnerRight, ColGap, ColW,
        Y + CARD_HDR_H + BannerH, CatItemCount, ITEM_H, Is2Col);
      Chk := GetTweakRowCheckBox(FForm, i);
      AddItem(tfkTweak, 'tweak:' + IntToStr(i), CatIdx, i, -1, -1, R,
        Assigned(Chk) and (MasterOn and IsTweakRowFocusEnabled(i)));
      Inc(CatItemCount);
    end;
    Inc(Y, CardH + CARD_GAP);
  end;

  Inc(Y, INFO_BANNER_H + CARD_GAP);

  CustomVarCount := 0;
  if Assigned(FForm.FTweaksGrid) and
     (FForm.FTweaksGrid.RowCount > 1 + TWEAK_ROW_COUNT) then
  begin
    CatName := TweakCategoryName(TWEAK_CAT_CUSTOM);
    for i := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
      if FForm.FTweaksGrid.Cells[1, i] = CatName then
        Inc(CustomVarCount);
  end;

  if CustomVarCount > 0 then
  begin
    if Is2Col then
      Rows := (CustomVarCount + 1) div 2
    else
      Rows := CustomVarCount;
    CardH := CARD_HDR_H + (Rows * ITEM_H) + CARD_PAD_BOTTOM;
    CustomItemCount := 0;
    CatName := TweakCategoryName(TWEAK_CAT_CUSTOM);
    for i := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
    begin
      if FForm.FTweaksGrid.Cells[1, i] <> CatName then Continue;
      R := TweakItemRect(InnerLeft, InnerRight, ColGap, ColW,
        Y + CARD_HDR_H, CustomItemCount, ITEM_H, Is2Col);
      AddItem(tfkCustomVar, 'custom:' + IntToStr(i), TWEAK_CAT_CUSTOM,
        -1, i, -1, R, MasterOn);
      Inc(CustomItemCount);
    end;
  end;
end;

function TTweaksMD3Helper.BuildArgsFocusLayout(
  APaintBox: TPaintBox): TTweakFocusLayout;
var
  Is2Col, MasterOn: Boolean;
  CardLeft, CardRight, InnerLeft, InnerRight, InnerW, ColGap, ColW: Integer;
  Y, Rows, CardH, i, k, OrdIdx, TotalInCat: Integer;
  R: TRect;
  CatName, Cmd, DummyDesc: string;
  procedure AddItem(AKind: TTweakFocusItemKind; const AKey: string;
    ACategory, ATweakIndex, AGridRow, AOrderedIndex: Integer;
    const ARect: TRect; AEnabled: Boolean);
  var
    N: Integer;
  begin
    N := Length(Result);
    SetLength(Result, N + 1);
    Result[N].Kind := AKind;
    Result[N].Key := AKey;
    Result[N].Category := ACategory;
    Result[N].TweakIndex := ATweakIndex;
    Result[N].GridRow := AGridRow;
    Result[N].OrderedIndex := AOrderedIndex;
    Result[N].Rect := ARect;
    Result[N].Enabled := AEnabled;
  end;

  procedure AddOrderedSection(ACategory: Integer);
  var
    CardHeight, idx, GridRow: Integer;
    ItemR: TRect;
    CN: string;
  begin
    CN := TweakCategoryName(ACategory);
    TotalInCat := 0;
    if Assigned(FForm.FTweaksGrid) and
       (FForm.FTweaksGrid.RowCount > 1 + TWEAK_ROW_COUNT) then
      for idx := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
        if FForm.FTweaksGrid.Cells[1, idx] = CN then
          Inc(TotalInCat);
    if TotalInCat > 0 then
      CardHeight := CARD_HDR_H + (TotalInCat * ITEM_H) + CARD_PAD_BOTTOM
    else
      CardHeight := CARD_HDR_H + 36;

    if TotalInCat > 0 then
    begin
      OrdIdx := 0;
      for idx := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
      begin
        if FForm.FTweaksGrid.Cells[1, idx] <> CN then Continue;
        GridRow := idx;
        ItemR := TweakOrderedItemRect(InnerLeft, InnerRight,
          Y + CARD_HDR_H, OrdIdx, ITEM_H);
        Cmd := FForm.FTweaksGrid.Cells[2, GridRow];
        AddItem(tfkOrderedCmd, 'cmd:' + IntToStr(ACategory) + ':' +
          IntToStr(GridRow), ACategory, -1, GridRow, OrdIdx, ItemR,
          MasterOn and (not ((ACategory = TWEAK_CAT_WRAPPERS) and
            SameText(Cmd, 'gamemoderun') and (not FForm.IsGamemodeInstalled))));
        Inc(OrdIdx);
      end;
    end;
    Inc(Y, CardHeight + CARD_GAP);
  end;

begin
  SetLength(Result, 0);
  if not Assigned(APaintBox) then Exit;

  Is2Col := APaintBox.Width >= 700;
  MasterOn := (not Assigned(FForm.FTweaksMasterToggle)) or
             FForm.FTweaksMasterToggle.Checked;
  CardLeft := CARD_MARGIN_X;
  CardRight := APaintBox.Width - CARD_MARGIN_X;
  InnerLeft := CardLeft + 8;
  InnerRight := CardRight - 8;
  InnerW := InnerRight - InnerLeft;
  ColGap := 8;
  ColW := (InnerW - ColGap) div 2;
  Y := -FForm.FArgsScrollPos + CARD_GAP + FAnimOffsetY;

  Inc(Y, INFO_BANNER_H + CARD_GAP);
  AddOrderedSection(TWEAK_CAT_PRELAUNCH);
  AddOrderedSection(TWEAK_CAT_WRAPPERS);

  if Is2Col then
    Rows := (PREDEFINED_ARG_COUNT + 1) div 2
  else
    Rows := PREDEFINED_ARG_COUNT;
  CardH := CARD_HDR_H + (Rows * ITEM_H) + CARD_PAD_BOTTOM;
  for i := 0 to PREDEFINED_ARG_COUNT - 1 do
  begin
    R := TweakItemRect(InnerLeft, InnerRight, ColGap, ColW,
      Y + CARD_HDR_H, i, ITEM_H, Is2Col);
    AddItem(tfkPredefinedArg, 'arg:pre:' + IntToStr(i), TWEAK_CAT_ARGS,
      i, -1, -1, R, MasterOn);
  end;
  Inc(Y, CardH + CARD_GAP);

  TotalInCat := 0;
  if Assigned(FForm.FTweaksGrid) and
     (FForm.FTweaksGrid.RowCount > 1 + TWEAK_ROW_COUNT) then
    for i := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
      if (FForm.FTweaksGrid.Cells[1, i] = TweakCategoryName(TWEAK_CAT_ARGS)) and
         (not FindPredefinedArg(FForm.FTweaksGrid.Cells[2, i], DummyDesc)) then
        Inc(TotalInCat);
  if TotalInCat > 0 then
  begin
    if Is2Col then
      Rows := (TotalInCat + 1) div 2
    else
      Rows := TotalInCat;
    CardH := CARD_HDR_H + (Rows * ITEM_H) + CARD_PAD_BOTTOM;
    k := 0;
    for i := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
    begin
      if (FForm.FTweaksGrid.Cells[1, i] <> TweakCategoryName(TWEAK_CAT_ARGS)) or
         FindPredefinedArg(FForm.FTweaksGrid.Cells[2, i], DummyDesc) then
        Continue;
      R := TweakItemRect(InnerLeft, InnerRight, ColGap, ColW,
        Y + CARD_HDR_H, k, ITEM_H, Is2Col);
      AddItem(tfkCustomArg, 'arg:custom:' + IntToStr(i), TWEAK_CAT_ARGS,
        -1, i, -1, R, MasterOn);
      Inc(k);
    end;
  end
  else
    CardH := CARD_HDR_H + 36;
  Inc(Y, CardH + CARD_GAP);

  AddOrderedSection(TWEAK_CAT_POSTLAUNCH);
end;

procedure TTweaksMD3Helper.InitTweaksMD3;
var
  i: Integer;
begin
  // Default all categories expanded
  FForm.FTweaksCatExpanded[0] := True;
  FForm.FTweaksCatExpanded[1] := True;
  FForm.FTweaksCatExpanded[2] := True;
  FForm.FTweaksCatExpanded[3] := True;
  FForm.FTweaksScrollPos := 0;
  FForm.FTweaksHoverIdx := -1;
  FForm.FTweaksCopiedRowIdx := -1;
  FForm.FTweaksCopiedIsArgs := False;
  FForm.FTweaksCopiedTimer := TTimer.Create(FForm);
  FForm.FTweaksCopiedTimer.Enabled := False;
  FForm.FTweaksCopiedTimer.Interval := 1500;
  FForm.FTweaksCopiedTimer.OnTimer := @FForm.TweaksMD3CopiedTimer;

  // Hide old LFM visual elements from the Tweaks tab
  FForm.tweaksLabel.Visible := False;
  FForm.customenvEdit.Visible := False;

  // Header bar with master ON/OFF toggle (created before Align=alClient PaintBox)
  FForm.FTweaksHeaderBar := TPanel.Create(FForm);
  FForm.FTweaksHeaderBar.Parent := FForm.tweaksTabSheet;
  FForm.FTweaksHeaderBar.Align := alTop;
  FForm.FTweaksHeaderBar.Height := 32;
  FForm.FTweaksHeaderBar.BevelOuter := bvNone;
  FForm.FTweaksHeaderBar.BorderStyle := bsNone;
  FForm.FTweaksHeaderBar.Caption := '';
  FForm.FTweaksHeaderBar.Color := DARK_TAB_BG;

  FForm.FTweaksHeaderTitleLbl := TLabel.Create(FForm);
  FForm.FTweaksHeaderTitleLbl.Parent := FForm.FTweaksHeaderBar;
  FForm.FTweaksHeaderTitleLbl.Caption := '';
  FForm.FTweaksHeaderTitleLbl.Visible := False;

  FForm.FTweaksMasterToggle := TToggleSwitch.Create(FForm);
  FForm.FTweaksMasterToggle.Parent := FForm.FTweaksHeaderBar;
  FForm.FTweaksMasterToggle.Caption := '';
  FForm.FTweaksMasterToggle.Hint := 'Enable or disable Tweaks';
  FForm.FTweaksMasterToggle.ShowHint := True;
  FForm.FTweaksMasterToggle.OnChange := @FForm.TweaksMasterToggleChange;
  FForm.FTweaksMasterToggle.Anchors := [akTop, akRight];
  FForm.FTweaksMasterToggle.SetBounds(Max(60, FForm.FTweaksHeaderBar.ClientWidth - 60), 6, 44, 22);

  // PaintBox fills the tab client area
  FForm.FTweaksPaintBox := TPaintBox.Create(FForm);
  FForm.FTweaksPaintBox.Parent      := FForm.tweaksTabSheet;
  FForm.FTweaksPaintBox.Align       := alClient;
  FForm.FTweaksPaintBox.Color       := DARK_TAB_BG;
  FForm.FTweaksPaintBox.OnPaint     := @FForm.TweaksMD3Paint;
  FForm.FTweaksPaintBox.OnMouseMove := @FForm.TweaksMD3MouseMove;
  FForm.FTweaksPaintBox.OnMouseDown := @FForm.TweaksMD3MouseDown;
  FForm.FTweaksPaintBox.OnMouseWheel:= @FForm.TweaksMD3MouseWheel;
  FForm.FTweaksPaintBox.OnMouseLeave:= @FForm.TweaksMD3MouseLeave;
  
  // Vertical scrollbar (right edge)
  FForm.FTweaksScrollBar := TScrollBar.Create(FForm);
  FForm.FTweaksScrollBar.Parent      := FForm.tweaksTabSheet;
  FForm.FTweaksScrollBar.Kind        := sbVertical;
  FForm.FTweaksScrollBar.Align       := alRight;
  FForm.FTweaksScrollBar.Width       := 6;
  FForm.FTweaksScrollBar.Visible     := False;
  FForm.FTweaksScrollBar.OnChange    := @FForm.TweaksMD3ScrollChange;
  ApplyModernScrollBarStylesheet(FForm.FTweaksScrollBar);

  // Launch Arguments sub-tab controls
  if Assigned(FForm.launchArgsTabSheet) then
  begin
    FForm.FArgsScrollPos := 0;
    FForm.FArgsHoverIdx := -1;

    FForm.FArgsPaintBox := TPaintBox.Create(FForm);
    FForm.FArgsPaintBox.Parent       := FForm.launchArgsTabSheet;
    FForm.FArgsPaintBox.Align        := alClient;
    FForm.FArgsPaintBox.Color        := DARK_TAB_BG;
    FForm.FArgsPaintBox.OnPaint      := @FForm.ArgsMD3Paint;
    FForm.FArgsPaintBox.OnMouseMove  := @FForm.ArgsMD3MouseMove;
    FForm.FArgsPaintBox.OnMouseDown  := @FForm.ArgsMD3MouseDown;
    FForm.FArgsPaintBox.OnMouseWheel := @FForm.ArgsMD3MouseWheel;
    FForm.FArgsPaintBox.OnMouseLeave := @FForm.ArgsMD3MouseLeave;

    FForm.FArgsScrollBar := TScrollBar.Create(FForm);
    FForm.FArgsScrollBar.Parent      := FForm.launchArgsTabSheet;
    FForm.FArgsScrollBar.Kind        := sbVertical;
    FForm.FArgsScrollBar.Align       := alRight;
    FForm.FArgsScrollBar.Width       := 6;
    FForm.FArgsScrollBar.Visible     := False;
    FForm.FArgsScrollBar.OnChange    := @FForm.ArgsMD3ScrollChange;
    ApplyModernScrollBarStylesheet(FForm.FArgsScrollBar);
  end;

  if not Assigned(FTweaksFocusProvider) then
    FTweaksFocusProvider := TTweaksFocusProviderImpl.Create(Self, FForm.FTweaksPaintBox, False);
  if Assigned(FForm.FArgsPaintBox) and not Assigned(FArgsFocusProvider) then
    FArgsFocusProvider := TTweaksFocusProviderImpl.Create(Self, FForm.FArgsPaintBox, True);

  // Route high-resolution touchpad scrolling through the shared normalizer.
  if Assigned(FForm.FTweaksPaintBox) then
    ScrollRouter.RegisterCustomScroller(FForm.FTweaksPaintBox, @HandleCustomWheel);
  if Assigned(FForm.FArgsPaintBox) then
    ScrollRouter.RegisterCustomScroller(FForm.FArgsPaintBox, @HandleCustomWheel);

  // Hidden checkbox for AMD Anti-Lag 2 (not in LFM — created dynamically)
  FForm.FAntilagCheckBox := TCheckBox.Create(FForm);
  FForm.FAntilagCheckBox.Parent      := FForm;
  FForm.FAntilagCheckBox.Visible     := False;
  FForm.FAntilagCheckBox.Name        := 'antilagCheckBox';
  FForm.FAntilagCheckBox.Caption     := 'Enable AMD Anti-Lag 2';

  // Hidden checkboxes for upgrade tweaks (not in LFM — created dynamically)
  FForm.FFSR4UpgradeCheckBox := TCheckBox.Create(FForm);
  FForm.FFSR4UpgradeCheckBox.Parent  := FForm;
  FForm.FFSR4UpgradeCheckBox.Visible := False;
  FForm.FFSR4UpgradeCheckBox.Name    := 'fsr4upgradeCheckBox';
  FForm.FFSR4UpgradeCheckBox.Caption := 'Automatically upgrade FSR to the latest version';

  FForm.FDLSSUpgradeCheckBox := TCheckBox.Create(FForm);
  FForm.FDLSSUpgradeCheckBox.Parent  := FForm;
  FForm.FDLSSUpgradeCheckBox.Visible := False;
  FForm.FDLSSUpgradeCheckBox.Name    := 'dlssupgradeCheckBox';
  FForm.FDLSSUpgradeCheckBox.Caption := 'Automatically upgrade DLSS to the latest version';

  FForm.FXeSSUpgradeCheckBox := TCheckBox.Create(FForm);
  FForm.FXeSSUpgradeCheckBox.Parent  := FForm;
  FForm.FXeSSUpgradeCheckBox.Visible := False;
  FForm.FXeSSUpgradeCheckBox.Name    := 'xessupgradeCheckBox';
  FForm.FXeSSUpgradeCheckBox.Caption := 'Automatically upgrade XeSS to the latest version';

  FForm.FReEngineRTCheckBox := TCheckBox.Create(FForm);
  FForm.FReEngineRTCheckBox.Parent  := FForm;
  FForm.FReEngineRTCheckBox.Visible := False;
  FForm.FReEngineRTCheckBox.Name    := 'reenginertCheckBox';
  FForm.FReEngineRTCheckBox.Caption := 'Enable RE Engine Ray Tracing workaround';

  FForm.FLowLatencyCheckBox := TCheckBox.Create(FForm);
  FForm.FLowLatencyCheckBox.Parent  := FForm;
  FForm.FLowLatencyCheckBox.Visible := False;
  FForm.FLowLatencyCheckBox.Name    := 'lowLatencyCheckBox';
  FForm.FLowLatencyCheckBox.Caption := 'Expose to enable the layer';
  FForm.FLowLatencyCheckBox.Hint    := 'Needs Korthos low latency';

  FForm.FLowLatencyReflexCheckBox := TCheckBox.Create(FForm);
  FForm.FLowLatencyReflexCheckBox.Parent  := FForm;
  FForm.FLowLatencyReflexCheckBox.Visible := False;
  FForm.FLowLatencyReflexCheckBox.Name    := 'lowLatencyReflexCheckBox';
  FForm.FLowLatencyReflexCheckBox.Caption := 'Expose Reflex support';
  FForm.FLowLatencyReflexCheckBox.Hint    := 'Expose Reflex support (VK_NV_low_latency2) instead of AMD Anti-Lag 2 (Needs Korthos low latency)';

  FForm.FLowLatencySpoofNvidiaCheckBox := TCheckBox.Create(FForm);
  FForm.FLowLatencySpoofNvidiaCheckBox.Parent  := FForm;
  FForm.FLowLatencySpoofNvidiaCheckBox.Visible := False;
  FForm.FLowLatencySpoofNvidiaCheckBox.Name    := 'lowLatencySpoofNvidiaCheckBox';
  FForm.FLowLatencySpoofNvidiaCheckBox.Caption := 'Report device as NVIDIA GPU';
  FForm.FLowLatencySpoofNvidiaCheckBox.Hint    := 'Report device as NVIDIA GPU (breaks FSR4 upgrade path) (Needs Korthos low latency)';

  FForm.FLowLatencyHideAmdGpuCheckBox := TCheckBox.Create(FForm);
  FForm.FLowLatencyHideAmdGpuCheckBox.Parent  := FForm;
  FForm.FLowLatencyHideAmdGpuCheckBox.Visible := False;
  FForm.FLowLatencyHideAmdGpuCheckBox.Name    := 'lowLatencyHideAmdGpuCheckBox';
  FForm.FLowLatencyHideAmdGpuCheckBox.Caption := 'Also hide AMD GPU';
  FForm.FLowLatencyHideAmdGpuCheckBox.Hint    := 'Also hide AMD GPU, but it''s safer than SPOOF_NVIDIA (Needs Korthos low latency)';

  FForm.FProtonVkd3dLowLatencyCheckBox := TCheckBox.Create(FForm);
  FForm.FProtonVkd3dLowLatencyCheckBox.Parent  := FForm;
  FForm.FProtonVkd3dLowLatencyCheckBox.Visible := False;
  FForm.FProtonVkd3dLowLatencyCheckBox.Name    := 'protonVkd3dLowLatencyCheckBox';
  FForm.FProtonVkd3dLowLatencyCheckBox.Caption := 'Enable PROTON_VKD3D_LOWLATENCY / PROTON_DXVK_LOWLATENCY';

  FForm.FProtonLocalShaderCacheCheckBox := TCheckBox.Create(FForm);
  FForm.FProtonLocalShaderCacheCheckBox.Parent  := FForm;
  FForm.FProtonLocalShaderCacheCheckBox.Visible := False;
  FForm.FProtonLocalShaderCacheCheckBox.Name    := 'protonLocalShaderCacheCheckBox';
  FForm.FProtonLocalShaderCacheCheckBox.Caption := 'Enable PROTON_LOCAL_SHADER_CACHE';

  FForm.FProtonDiscordBridgeCheckBox := TCheckBox.Create(FForm);
  FForm.FProtonDiscordBridgeCheckBox.Parent  := FForm;
  FForm.FProtonDiscordBridgeCheckBox.Visible := False;
  FForm.FProtonDiscordBridgeCheckBox.Name    := 'protonDiscordBridgeCheckBox';
  FForm.FProtonDiscordBridgeCheckBox.Caption := 'Enable PROTON_DISCORD_BRIDGE';

  FForm.FProtonVkd3dHeapCheckBox := TCheckBox.Create(FForm);
  FForm.FProtonVkd3dHeapCheckBox.Parent  := FForm;
  FForm.FProtonVkd3dHeapCheckBox.Visible := False;
  FForm.FProtonVkd3dHeapCheckBox.Name    := 'protonVkd3dHeapCheckBox';
  FForm.FProtonVkd3dHeapCheckBox.Caption := 'Enable VKD3D_CONFIG=descriptor_heap';

  FForm.FNvidiaDlssRROverrideCheckBox := TCheckBox.Create(FForm);
  FForm.FNvidiaDlssRROverrideCheckBox.Parent  := FForm;
  FForm.FNvidiaDlssRROverrideCheckBox.Visible := False;
  FForm.FNvidiaDlssRROverrideCheckBox.Name    := 'nvidiaDlssRROverrideCheckBox';
  FForm.FNvidiaDlssRROverrideCheckBox.Caption := 'Enable NGX_DLSS_RR_OVERRIDE';

  FForm.FVkd3dRtasSizeMultCheckBox := TCheckBox.Create(FForm);
  FForm.FVkd3dRtasSizeMultCheckBox.Parent  := FForm;
  FForm.FVkd3dRtasSizeMultCheckBox.Visible := False;
  FForm.FVkd3dRtasSizeMultCheckBox.Name    := 'vkd3dRtasSizeMultCheckBox';
  FForm.FVkd3dRtasSizeMultCheckBox.Caption := 'Enable VKD3D_RTAS_SIZE_MULT';
  FForm.FVkd3dRtasSizeMultValue := '8';

  FForm.FProtonZludaCheckBox := TCheckBox.Create(FForm);
  FForm.FProtonZludaCheckBox.Parent  := FForm;
  FForm.FProtonZludaCheckBox.Visible := False;
  FForm.FProtonZludaCheckBox.Name    := 'protonZludaCheckBox';
  FForm.FProtonZludaCheckBox.Caption := 'Enable PROTON_ZLUDA';

  FForm.FProtonSonyWinDevNamesCheckBox := TCheckBox.Create(FForm);
  FForm.FProtonSonyWinDevNamesCheckBox.Parent  := FForm;
  FForm.FProtonSonyWinDevNamesCheckBox.Visible := False;
  FForm.FProtonSonyWinDevNamesCheckBox.Name    := 'protonSonyWinDevNamesCheckBox';
  FForm.FProtonSonyWinDevNamesCheckBox.Caption := 'Enable PROTON_SONY_WINDOWS_DEVICE_NAMES';

  FForm.FProtonSteamInputXboxCheckBox := TCheckBox.Create(FForm);
  FForm.FProtonSteamInputXboxCheckBox.Parent  := FForm;
  FForm.FProtonSteamInputXboxCheckBox.Visible := False;
  FForm.FProtonSteamInputXboxCheckBox.Name    := 'protonSteamInputXboxCheckBox';
  FForm.FProtonSteamInputXboxCheckBox.Caption := 'Enable PROTON_STEAM_INPUT_XBOX_PROMPTS';

  FForm.FProtonSonyAutoXInputCheckBox := TCheckBox.Create(FForm);
  FForm.FProtonSonyAutoXInputCheckBox.Parent  := FForm;
  FForm.FProtonSonyAutoXInputCheckBox.Visible := False;
  FForm.FProtonSonyAutoXInputCheckBox.Name    := 'protonSonyAutoXInputCheckBox';
  FForm.FProtonSonyAutoXInputCheckBox.Caption := 'Disable PROTON_SONY_AUTO_XINPUT';

  FForm.FProtonSonyHidrawXInputCheckBox := TCheckBox.Create(FForm);
  FForm.FProtonSonyHidrawXInputCheckBox.Parent  := FForm;
  FForm.FProtonSonyHidrawXInputCheckBox.Visible := False;
  FForm.FProtonSonyHidrawXInputCheckBox.Name    := 'protonSonyHidrawXInputCheckBox';
  FForm.FProtonSonyHidrawXInputCheckBox.Caption := 'Enable PROTON_SONY_HIDRAW_XINPUT';

  FForm.FProtonDualSenseNonEvCheckBox := TCheckBox.Create(FForm);
  FForm.FProtonDualSenseNonEvCheckBox.Parent  := FForm;
  FForm.FProtonDualSenseNonEvCheckBox.Visible := False;
  FForm.FProtonDualSenseNonEvCheckBox.Name    := 'protonDualSenseNonEvCheckBox';
  FForm.FProtonDualSenseNonEvCheckBox.Caption := 'Enable PROTON_DUALSENSE_HAPTICS_PREFER_NON_EVENT';

  FForm.FProtonSpatialSoundCheckBox := TCheckBox.Create(FForm);
  FForm.FProtonSpatialSoundCheckBox.Parent  := FForm;
  FForm.FProtonSpatialSoundCheckBox.Visible := False;
  FForm.FProtonSpatialSoundCheckBox.Name    := 'protonSpatialSoundCheckBox';
  FForm.FProtonSpatialSoundCheckBox.Caption := 'Enable PROTON_SPATIAL_SOUND';

  FForm.FProtonVistaFileDialogCheckBox := TCheckBox.Create(FForm);
  FForm.FProtonVistaFileDialogCheckBox.Parent  := FForm;
  FForm.FProtonVistaFileDialogCheckBox.Visible := False;
  FForm.FProtonVistaFileDialogCheckBox.Name    := 'protonVistaFileDialogCheckBox';
  FForm.FProtonVistaFileDialogCheckBox.Caption := 'Enable PROTON_USE_VISTA_FILE_DIALOG';

  FForm.FProtonNgxUpdaterCheckBox := TCheckBox.Create(FForm);
  FForm.FProtonNgxUpdaterCheckBox.Parent  := FForm;
  FForm.FProtonNgxUpdaterCheckBox.Visible := False;
  FForm.FProtonNgxUpdaterCheckBox.Name    := 'protonNgxUpdaterCheckBox';
  FForm.FProtonNgxUpdaterCheckBox.Caption := 'Enable PROTON_ENABLE_NGX_UPDATER';

  FForm.FProtonDualSenseSpeakerCheckBox := TCheckBox.Create(FForm);
  FForm.FProtonDualSenseSpeakerCheckBox.Parent  := FForm;
  FForm.FProtonDualSenseSpeakerCheckBox.Visible := False;
  FForm.FProtonDualSenseSpeakerCheckBox.Name    := 'protonDualSenseSpeakerCheckBox';
  FForm.FProtonDualSenseSpeakerCheckBox.Caption := 'Disable PROTON_DUALSENSE_SPEAKER';

  FForm.FProtonVkd3dDescHeapCheckBox := TCheckBox.Create(FForm);
  FForm.FProtonVkd3dDescHeapCheckBox.Parent  := FForm;
  FForm.FProtonVkd3dDescHeapCheckBox.Visible := False;
  FForm.FProtonVkd3dDescHeapCheckBox.Name    := 'protonVkd3dDescHeapCheckBox';
  FForm.FProtonVkd3dDescHeapCheckBox.Caption := 'Enable PROTON_VKD3D_DESCRIPTOR_HEAP';

  // Hidden grid used as data store for custom variables (visual is PaintBox)
  FForm.FTweaksGrid := TStringGrid.Create(FForm);
  FForm.FTweaksGrid.Parent      := FForm;
  FForm.FTweaksGrid.Visible     := False;
  FForm.FTweaksGrid.ColCount    := 4;
  FForm.FTweaksGrid.RowCount    := 1 + TWEAK_ROW_COUNT;
  FForm.FTweaksGrid.FixedRows   := 1;
  for i := 0 to TWEAK_ROW_COUNT - 1 do
  begin
    FForm.FTweaksGrid.Cells[0, i + 1] := '0';
    FForm.FTweaksGrid.Cells[1, i + 1] := TweakCategoryName(TWEAK_ROWS[i].Category);
    FForm.FTweaksGrid.Cells[2, i + 1] := TWEAK_ROWS[i].VarName;
    FForm.FTweaksGrid.Cells[3, i + 1] := TWEAK_ROWS[i].Description;
  end;
end;

function GetHeaderAddButtonRect(ARight, AY: Integer): TRect;
begin
  Result := Rect(ARight - 24, AY - 2, ARight, AY + 18);
end;

function DrawHeaderAddButton(ACanvas: TCanvas; ARight, AY: Integer): TRect;
var
  TX, TY: Integer;
begin
  Result := GetHeaderAddButtonRect(ARight, AY);
  ACanvas.Brush.Color := RGBToColor(24, 46, 62);
  ACanvas.Pen.Color   := RGBToColor(56, 189, 201);
  ACanvas.Pen.Width   := 1;
  ACanvas.RoundRect(Result.Left, Result.Top, Result.Right, Result.Bottom, 6, 6);

  ACanvas.Font.Name  := 'DejaVu Sans';
  ACanvas.Font.Size  := 10;
  ACanvas.Font.Style := [fsBold];
  ACanvas.Font.Color := RGBToColor(110, 225, 240);
  ACanvas.Brush.Style := bsClear;
  TX := Result.Left + (Result.Width - ACanvas.TextWidth('+')) div 2;
  TY := Result.Top + (Result.Height - ACanvas.TextHeight('+')) div 2;
  ACanvas.TextOut(TX, TY, '+');
end;

const
  HELP_PRELAUNCH_CARD = 'Executed sequentially via /bin/sh before the game starts, using the original host environment (without game overlays). Failures are logged and will not block launch.';
  HELP_WRAPPERS_CARD = 'Prepended in order before the game command (e.g. wrapper1 wrapper2 <game>) and stay active for the entire game session. Missing binaries are skipped safely.';
  HELP_PREDEF_ARGS_CARD = 'Common command-line flags appended after the game executable (e.g. <game> -novid -vulkan).';
  HELP_CUSTOM_ARGS_CARD = 'User-defined command-line flags appended after the game executable. Must start with "-", "--", or "+".';
  HELP_POSTLAUNCH_CARD = 'Executed sequentially via /bin/sh after the game exits (including crashes or signals), using the original host environment for reliable cleanup.';

function GetHeaderHelpButtonRect(ACanvas: TCanvas; ATitleX, AY: Integer; const ATitle: string): TRect;
var
  TitleW: Integer;
begin
  ACanvas.Font.Name  := 'DejaVu Sans';
  ACanvas.Font.Size  := 10;
  ACanvas.Font.Style := [fsBold];
  TitleW := ACanvas.TextWidth(ATitle);
  if TitleW <= 0 then
    TitleW := Length(ATitle) * 8;
  Result := Rect(ATitleX + TitleW + 6, AY, ATitleX + TitleW + 22, AY + 16);
end;

function DrawHeaderHelpButton(ACanvas: TCanvas; ATitleX, AY: Integer; const ATitle: string): TRect;
var
  TX, TY: Integer;
begin
  Result := GetHeaderHelpButtonRect(ACanvas, ATitleX, AY, ATitle);
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := RGBToColor(30, 42, 62);
  ACanvas.Pen.Color   := RGBToColor(78, 108, 148);
  ACanvas.Pen.Width   := 1;
  ACanvas.RoundRect(Result.Left, Result.Top, Result.Right, Result.Bottom, 16, 16);

  ACanvas.Font.Name  := 'DejaVu Sans';
  ACanvas.Font.Size  := 8;
  ACanvas.Font.Style := [fsBold];
  ACanvas.Font.Color := RGBToColor(165, 200, 238);
  ACanvas.Brush.Style := bsClear;
  TX := Result.Left + (Result.Width - ACanvas.TextWidth('?')) div 2;
  TY := Result.Top + (Result.Height - ACanvas.TextHeight('?')) div 2;
  ACanvas.TextOut(TX, TY, '?');
end;

procedure TTweaksMD3Helper.Paint(Sender: TObject);

  procedure DrawToggle(ACanvas: TCanvas; AX, AY: Integer; AOn: Boolean; AEnabled: Boolean = True);
  var
    TrackColor, BorderColor, ThumbColor: TColor;
    ThumbLeft, ThumbTop, ThumbRight, ThumbBottom: Integer;
  const
    TRACK_W = 38;
    TRACK_H = 20;
    THUMB_D = 14;
    RADIUS  = 10;
    PAD     = 3;
  begin
    if not AEnabled then
    begin
      TrackColor  := RGBToColor(32, 36, 48);    // dimmed disabled track
      BorderColor := RGBToColor(42, 48, 62);
      ThumbColor  := RGBToColor(90, 95, 110);
    end
    else if AOn then
    begin
      TrackColor  := RGBToColor(52, 175, 90);   // vibrant clean green
      BorderColor := RGBToColor(42, 150, 75);
      ThumbColor  := clWhite;
    end
    else
    begin
      TrackColor  := RGBToColor(44, 50, 68);    // sleek dark slate track
      BorderColor := RGBToColor(58, 66, 88);
      ThumbColor  := RGBToColor(200, 205, 215);
    end;

    // Track pill (smooth stadium shape)
    ACanvas.Brush.Color := TrackColor;
    ACanvas.Pen.Color   := BorderColor;
    ACanvas.Pen.Width   := 1;
    ACanvas.RoundRect(AX, AY, AX + TRACK_W, AY + TRACK_H, TRACK_H, TRACK_H);

    // Thumb position
    if AOn then
      ThumbLeft := AX + TRACK_W - THUMB_D - PAD
    else
      ThumbLeft := AX + PAD;
    ThumbTop    := AY + (TRACK_H - THUMB_D) div 2;
    ThumbRight  := ThumbLeft + THUMB_D;
    ThumbBottom := ThumbTop + THUMB_D;

    // Subtle drop shadow under thumb for crisp contrast
    ACanvas.Brush.Color := RGBToColor(16, 20, 30);
    ACanvas.Pen.Color   := RGBToColor(16, 20, 30);
    ACanvas.Ellipse(ThumbLeft, ThumbTop + 1, ThumbRight, ThumbBottom + 1);

    // White thumb circle
    ACanvas.Brush.Color := ThumbColor;
    ACanvas.Pen.Color   := ThumbColor;
    ACanvas.Ellipse(ThumbLeft, ThumbTop, ThumbRight, ThumbBottom);
  end;

  procedure DrawBadge(ACanvas: TCanvas; AX, AY: Integer; const AText: string; ABgColor, ABorderColor, ATextColor: TColor; out ABadgeW: Integer);
  var
    TxtW, TxtH, PadH, PadV: Integer;
    BadgeRect: TRect;
  begin
    PadH := 5;
    PadV := 2;
    ACanvas.Font.Name  := 'DejaVu Sans';
    ACanvas.Font.Size  := 7;
    ACanvas.Font.Style := [fsBold];
    TxtW := ACanvas.TextWidth(AText);
    TxtH := ACanvas.TextHeight(AText);
    ABadgeW := TxtW + (PadH * 2);
    BadgeRect := Rect(AX, AY, AX + ABadgeW, AY + TxtH + (PadV * 2));

    ACanvas.Brush.Color := ABgColor;
    ACanvas.Pen.Color   := ABorderColor;
    ACanvas.Pen.Width   := 1;
    ACanvas.RoundRect(BadgeRect.Left, BadgeRect.Top, BadgeRect.Right, BadgeRect.Bottom, 4, 4);

    ACanvas.Font.Color  := ATextColor;
    ACanvas.Brush.Style := bsClear;
    ACanvas.TextOut(AX + PadH, AY + PadV, AText);
  end;

  // Modern subtle "N active" pill shown in card headers, right aligned.
  procedure DrawActivePill(ACanvas: TCanvas; ARight, AY: Integer; const AText: string);
  var
    TxtW, BadgeW, TX, TY: Integer;
  const
    BADGE_H = 16;
    PAD_H   = 6;
  begin
    ACanvas.Font.Name  := 'DejaVu Sans';
    ACanvas.Font.Size  := 8;
    ACanvas.Font.Style := [fsBold];
    TxtW   := ACanvas.TextWidth(AText);
    BadgeW := TxtW + 12;
    TX     := ARight - BadgeW;

    ACanvas.Brush.Color := IfThen(
      (not Assigned(FForm.FTweaksMasterToggle)) or FForm.FTweaksMasterToggle.Checked,
      RGBToColor(22, 48, 36), RGBToColor(32, 36, 48));
    ACanvas.Pen.Color   := IfThen(
      (not Assigned(FForm.FTweaksMasterToggle)) or FForm.FTweaksMasterToggle.Checked,
      RGBToColor(36, 120, 75), RGBToColor(52, 58, 72));
    ACanvas.Pen.Width   := 1;
    ACanvas.RoundRect(TX, AY, TX + BadgeW, AY + BADGE_H, BADGE_H, BADGE_H);

    ACanvas.Font.Color  := IfThen(
      (not Assigned(FForm.FTweaksMasterToggle)) or FForm.FTweaksMasterToggle.Checked,
      RGBToColor(74, 222, 128), RGBToColor(120, 128, 145));
    ACanvas.Brush.Style := bsClear;
    TY := AY + (BADGE_H - ACanvas.TextHeight(AText)) div 2;
    ACanvas.TextOut(TX + PAD_H, TY, AText);
  end;

  procedure DrawItem(ACanvas: TCanvas; const ARect: TRect; const AVar, ADesc: string;
                     AChecked, AHover: Boolean; AIsCustom: Boolean; AIsArg: Boolean = False;
                     AEnabled: Boolean = True; ACategory: Integer = -1;
                     AShowReorder: Boolean = False; ACanMoveUp: Boolean = False;
                     ACanMoveDown: Boolean = False; ACopied: Boolean = False);
  var
    ToggleX, ToggleY, DelX, TextX, DescTop, VarTop, BadgeW, p, RightLimitX, CX, CY: Integer;
    CleanDesc, Prefix, BadgeText, PredefinedDesc: string;
    BadgeBg, BadgeBorder, BadgeTxtColor: TColor;
    HasBadge, IsPredefined, IsPredefinedArg, IsPredefinedWrap, HasDelBtn, ShowEdit, ShowCopy: Boolean;
    VarRect, DescRect, CopyRect, EditRect, UpRect, DownRect: TRect;
  const
    DEL_W = 22;
  begin
    BadgeBg := RGBToColor(30, 36, 50);
    BadgeBorder := RGBToColor(80, 90, 110);
    BadgeTxtColor := clWhite;

    // Item Background (hover or active feedback)
    if AHover then
    begin
      ACanvas.Brush.Color := RGBToColor(36, 44, 68);
      ACanvas.Pen.Color   := RGBToColor(55, 70, 108);
      ACanvas.Pen.Width   := 1;
      ACanvas.RoundRect(ARect.Left, ARect.Top + 1, ARect.Right, ARect.Bottom - 1, 6, 6);
    end
    else if AChecked then
    begin
      ACanvas.Brush.Color := RGBToColor(28, 36, 54);
      ACanvas.Pen.Color   := RGBToColor(38, 48, 70);
      ACanvas.Pen.Width   := 1;
      ACanvas.RoundRect(ARect.Left, ARect.Top + 1, ARect.Right, ARect.Bottom - 1, 6, 6);
    end;

    IsPredefinedArg := (AIsArg or (ACategory = TWEAK_CAT_ARGS)) and FindPredefinedArg(AVar, PredefinedDesc);
    IsPredefinedWrap := (not IsPredefinedArg) and (ACategory = TWEAK_CAT_WRAPPERS) and FindPredefinedWrapper(AVar, PredefinedDesc);
    IsPredefined := IsPredefinedArg or IsPredefinedWrap;
    HasDelBtn := AIsCustom and not ((FForm.FActiveGameName <> '') and (ADesc = 'Global')) and not IsPredefined;

    // Delete button for custom items (hidden for Global items in game profile and predefined items)
    if HasDelBtn then
    begin
      DelX := ARect.Left + 8;
      ACanvas.Font.Name   := 'DejaVu Sans';
      ACanvas.Font.Size   := 12;
      ACanvas.Font.Style  := [fsBold];
      ACanvas.Font.Color  := RGBToColor(220, 80, 80);
      ACanvas.Brush.Style := bsClear;
      ACanvas.TextOut(DelX, ARect.Top + (ARect.Height - ACanvas.TextHeight('×')) div 2, '×');
      TextX := ARect.Left + 8 + DEL_W;
    end
    else
      TextX := ARect.Left + 10;

    // Toggle switch (aligned right)
    ToggleX := ARect.Right - 46;
    ToggleY := ARect.Top + (ARect.Height - 20) div 2;
    DrawToggle(ACanvas, ToggleX, ToggleY, AChecked, AEnabled);

    ShowEdit := AIsCustom and (not IsPredefined);
    ShowCopy := ShowEdit or AHover or ACopied;
    GetItemActionRects(ARect, AShowReorder, ShowCopy, ShowEdit, CopyRect, EditRect, UpRect, DownRect, RightLimitX);

    if AShowReorder then
    begin
      ACanvas.Brush.Style := bsSolid;
      ACanvas.Brush.Color := RGBToColor(30, 38, 56);
      ACanvas.Pen.Color   := RGBToColor(52, 66, 94);
      ACanvas.Pen.Width   := 1;
      ACanvas.RoundRect(UpRect.Left, UpRect.Top, UpRect.Right, UpRect.Bottom, 4, 4);
      ACanvas.RoundRect(DownRect.Left, DownRect.Top, DownRect.Right, DownRect.Bottom, 4, 4);

      ACanvas.Font.Name  := 'DejaVu Sans';
      ACanvas.Font.Size  := 8;
      ACanvas.Font.Style := [fsBold];
      ACanvas.Brush.Style := bsClear;
      if ACanMoveUp then ACanvas.Font.Color := RGBToColor(185, 200, 225)
      else ACanvas.Font.Color := RGBToColor(70, 80, 96);
      ACanvas.TextOut(UpRect.Left + (UpRect.Width - ACanvas.TextWidth('↑')) div 2,
                      UpRect.Top + (UpRect.Height - ACanvas.TextHeight('↑')) div 2, '↑');
      if ACanMoveDown then ACanvas.Font.Color := RGBToColor(185, 200, 225)
      else ACanvas.Font.Color := RGBToColor(70, 80, 96);
      ACanvas.TextOut(DownRect.Left + (DownRect.Width - ACanvas.TextWidth('↓')) div 2,
                      DownRect.Top + (DownRect.Height - ACanvas.TextHeight('↓')) div 2, '↓');
    end;

    if ShowEdit then
    begin
      ACanvas.Brush.Style := bsSolid;
      ACanvas.Brush.Color := RGBToColor(30, 38, 56);
      ACanvas.Pen.Color   := RGBToColor(52, 66, 94);
      ACanvas.Pen.Width   := 1;
      ACanvas.RoundRect(EditRect.Left, EditRect.Top, EditRect.Right, EditRect.Bottom, 4, 4);

      ACanvas.Font.Name  := 'DejaVu Sans';
      ACanvas.Font.Size  := 9;
      ACanvas.Font.Style := [];
      ACanvas.Font.Color := RGBToColor(185, 200, 225);
      ACanvas.Brush.Style := bsClear;
      ACanvas.TextOut(EditRect.Left + (EditRect.Width - ACanvas.TextWidth('✎')) div 2,
                      EditRect.Top + (EditRect.Height - ACanvas.TextHeight('✎')) div 2, '✎');
    end;

    if ShowCopy then
    begin
      if ACopied then
      begin
        ACanvas.Brush.Style := bsSolid;
        ACanvas.Brush.Color := RGBToColor(22, 48, 36);
        ACanvas.Pen.Color   := RGBToColor(36, 120, 75);
        ACanvas.Pen.Width   := 1;
        ACanvas.RoundRect(CopyRect.Left, CopyRect.Top, CopyRect.Right, CopyRect.Bottom, 4, 4);

        ACanvas.Font.Name  := 'DejaVu Sans';
        ACanvas.Font.Size  := 9;
        ACanvas.Font.Style := [fsBold];
        ACanvas.Font.Color := RGBToColor(74, 222, 128);
        ACanvas.Brush.Style := bsClear;
        ACanvas.TextOut(CopyRect.Left + (CopyRect.Width - ACanvas.TextWidth('✓')) div 2,
                        CopyRect.Top + (CopyRect.Height - ACanvas.TextHeight('✓')) div 2, '✓');
      end
      else
      begin
        ACanvas.Brush.Style := bsSolid;
        ACanvas.Brush.Color := RGBToColor(30, 38, 56);
        ACanvas.Pen.Color   := RGBToColor(52, 66, 94);
        ACanvas.Pen.Width   := 1;
        ACanvas.RoundRect(CopyRect.Left, CopyRect.Top, CopyRect.Right, CopyRect.Bottom, 4, 4);

        CX := (CopyRect.Left + CopyRect.Right) div 2;
        CY := (CopyRect.Top + CopyRect.Bottom) div 2;
        ACanvas.Pen.Color   := RGBToColor(185, 200, 225);
        ACanvas.Pen.Width   := 1;
        ACanvas.Brush.Style := bsClear;
        ACanvas.Rectangle(CX - 1, CY - 5, CX + 5, CY + 2);
        ACanvas.Brush.Style := bsSolid;
        ACanvas.Brush.Color := RGBToColor(30, 38, 56);
        ACanvas.Rectangle(CX - 4, CY - 2, CX + 2, CY + 5);
      end;
    end;

    if AIsCustom then
    begin
      HasBadge := False;
      CleanDesc := '';
      BadgeText := '';

      if IsPredefinedArg then
      begin
        CleanDesc := PredefinedDesc;
      end
      else if IsPredefinedWrap then
      begin
        CleanDesc := PredefinedDesc;
        if Pos('[KDE]', CleanDesc) = 1 then
        begin
          HasBadge := True;
          BadgeText := 'KDE';
          BadgeBg := RGBToColor(22, 44, 68);
          BadgeBorder := RGBToColor(45, 130, 195);
          BadgeTxtColor := RGBToColor(90, 195, 255);
          CleanDesc := Trim(Copy(CleanDesc, 6, MaxInt));
        end
        else if Pos('[systemd]', CleanDesc) = 1 then
        begin
          HasBadge := True;
          BadgeText := 'systemd';
          BadgeBg := RGBToColor(24, 48, 54);
          BadgeBorder := RGBToColor(55, 145, 160);
          BadgeTxtColor := RGBToColor(115, 215, 225);
          CleanDesc := Trim(Copy(CleanDesc, 10, MaxInt));
        end
        else if Pos('[NVIDIA]', CleanDesc) = 1 then
        begin
          HasBadge := True;
          BadgeText := 'NVIDIA';
          BadgeBg := RGBToColor(18, 48, 24);
          BadgeBorder := RGBToColor(60, 165, 75);
          BadgeTxtColor := RGBToColor(115, 230, 125);
          CleanDesc := Trim(Copy(CleanDesc, 9, MaxInt));
        end
        else if Pos('[cachyos]', CleanDesc) = 1 then
        begin
          HasBadge := True;
          BadgeText := 'CachyOS';
          BadgeBg := RGBToColor(42, 34, 66);
          BadgeBorder := RGBToColor(110, 80, 180);
          BadgeTxtColor := RGBToColor(180, 140, 255);
          CleanDesc := Trim(Copy(CleanDesc, 10, MaxInt));
        end;
      end
      else if (FForm.FActiveGameName <> '') and (ADesc = 'Global') then
      begin
        HasBadge := True;
        BadgeText := 'Global';
        BadgeBg := RGBToColor(18, 42, 58);
        BadgeBorder := RGBToColor(36, 110, 150);
        BadgeTxtColor := RGBToColor(80, 195, 245);
        case ACategory of
          TWEAK_CAT_PRELAUNCH:  CleanDesc := 'Global catalog pre-launch command';
          TWEAK_CAT_WRAPPERS:   CleanDesc := 'Global catalog wrapper';
          TWEAK_CAT_POSTLAUNCH: CleanDesc := 'Global catalog post-launch command';
        else
          if AIsArg then
            CleanDesc := 'Global catalog argument'
          else
            CleanDesc := 'Global catalog preset';
        end;
      end
      else if (FForm.FActiveGameName <> '') and (ADesc = 'Local') then
      begin
        HasBadge := True;
        BadgeText := 'Game';
        BadgeBg := RGBToColor(48, 32, 58);
        BadgeBorder := RGBToColor(130, 75, 160);
        BadgeTxtColor := RGBToColor(215, 155, 255);
        case ACategory of
          TWEAK_CAT_PRELAUNCH:  CleanDesc := 'Game-specific pre-launch command';
          TWEAK_CAT_WRAPPERS:   CleanDesc := 'Game-specific wrapper command';
          TWEAK_CAT_POSTLAUNCH: CleanDesc := 'Game-specific post-launch command';
        else
          if AIsArg then
            CleanDesc := 'Game-specific launch argument'
          else
            CleanDesc := 'Game-specific custom variable';
        end;
      end
      else
      begin
        case ACategory of
          TWEAK_CAT_PRELAUNCH:  CleanDesc := 'Custom pre-launch command';
          TWEAK_CAT_WRAPPERS:   CleanDesc := 'Custom wrapper command';
          TWEAK_CAT_POSTLAUNCH: CleanDesc := 'Custom post-launch command';
        else
          if AIsArg then
            CleanDesc := 'Custom launch argument'
          else
            CleanDesc := 'Custom environment variable';
        end;
      end;

      if IsPredefinedWrap then
      begin
        // Match EnvVars & Predefined Arguments hierarchy: description + badge on line 1, command on line 2
        DescTop := ARect.Top + 6;
        ACanvas.Font.Name  := 'DejaVu Sans';
        ACanvas.Font.Size  := 9;
        ACanvas.Font.Style := [];
        if not AEnabled then
          ACanvas.Font.Color := RGBToColor(120, 130, 145)
        else
          ACanvas.Font.Color := clWhite;
        ACanvas.Brush.Style := bsClear;

        BadgeW := 0;
        if HasBadge then
        begin
          ACanvas.Font.Name  := 'DejaVu Sans';
          ACanvas.Font.Size  := 7;
          ACanvas.Font.Style := [fsBold];
          BadgeW := ACanvas.TextWidth(BadgeText) + 10;
          ACanvas.Font.Name  := 'DejaVu Sans';
          ACanvas.Font.Size  := 9;
          ACanvas.Font.Style := [];
          DescRect := Rect(TextX, DescTop, RightLimitX - BadgeW - 12, DescTop + 18);
        end
        else
          DescRect := Rect(TextX, DescTop, RightLimitX - 10, DescTop + 18);

        ACanvas.TextRect(DescRect, TextX, DescTop, CleanDesc);

        if HasBadge then
          DrawBadge(ACanvas, TextX + Min(ACanvas.TextWidth(CleanDesc) + 6, RightLimitX - TextX - BadgeW - 6), DescTop + 1, BadgeText, BadgeBg, BadgeBorder, BadgeTxtColor, BadgeW);

        VarTop := ARect.Top + 27;
        ACanvas.Font.Name  := 'DejaVu Sans Mono';
        ACanvas.Font.Size  := 8;
        ACanvas.Font.Style := [];
        if not AEnabled then
          ACanvas.Font.Color := RGBToColor(85, 95, 110)
        else
          ACanvas.Font.Color := RGBToColor(135, 145, 165);
        ACanvas.Brush.Style := bsClear;
        VarRect := Rect(TextX, VarTop, RightLimitX - 8, VarTop + 16);
        ACanvas.TextRect(VarRect, TextX, VarTop, AVar);
        Exit;
      end;

      // Title line: AVar (monospace, bold)
      DescTop := ARect.Top + 6;
      ACanvas.Font.Name  := 'DejaVu Sans Mono';
      ACanvas.Font.Size  := 9;
      ACanvas.Font.Style := [fsBold];
      if not AEnabled then
        ACanvas.Font.Color := RGBToColor(120, 130, 145)
      else
        ACanvas.Font.Color := clWhite;
      ACanvas.Brush.Style := bsClear;

      BadgeW := 0;
      if HasBadge then
      begin
        ACanvas.Font.Name  := 'DejaVu Sans';
        ACanvas.Font.Size  := 7;
        ACanvas.Font.Style := [fsBold];
        BadgeW := ACanvas.TextWidth(BadgeText) + 10;
        ACanvas.Font.Name  := 'DejaVu Sans Mono';
        ACanvas.Font.Size  := 9;
        ACanvas.Font.Style := [fsBold];
        DescRect := Rect(TextX, DescTop, RightLimitX - BadgeW - 12, DescTop + 18);
      end
      else
        DescRect := Rect(TextX, DescTop, RightLimitX - 10, DescTop + 18);

      ACanvas.TextRect(DescRect, TextX, DescTop, AVar);

      if HasBadge then
        DrawBadge(ACanvas, TextX + Min(ACanvas.TextWidth(AVar) + 8, RightLimitX - TextX - BadgeW - 6), DescTop + 1, BadgeText, BadgeBg, BadgeBorder, BadgeTxtColor, BadgeW);

      // Subtitle line (DejaVu Sans, muted slate)
      VarTop := ARect.Top + 27;
      ACanvas.Font.Name  := 'DejaVu Sans';
      ACanvas.Font.Size  := 8;
      ACanvas.Font.Style := [];
      ACanvas.Font.Color := RGBToColor(135, 145, 165);
      ACanvas.Brush.Style := bsClear;
      VarRect := Rect(TextX, VarTop, RightLimitX - 8, VarTop + 16);
      ACanvas.TextRect(VarRect, TextX, VarTop, CleanDesc);
      Exit;
    end;

    // Prefix & Badge detection
    HasBadge := False;
    CleanDesc := ADesc;
    BadgeText := '';
    if (AVar = 'PROTON_ENABLE_NVAPI=1') or
       (AVar = 'LOW_LATENCY_LAYER_SPOOF_NVIDIA=1') or
       (AVar = 'DXVK_CONFIG="dxgi.hideAmdGpu = True"') or
       (Pos('SPOOF', UpperCase(AVar)) > 0) or
       (Pos('ANTI-CHEAT', UpperCase(ADesc)) > 0) or
       (Pos('ANTICHEAT', UpperCase(ADesc)) > 0) then
    begin
      HasBadge := True;
      BadgeText := 'EAC/Anti-Cheat';
      BadgeBg := RGBToColor(55, 30, 20);
      BadgeBorder := RGBToColor(200, 110, 40);
      BadgeTxtColor := RGBToColor(255, 175, 70);
      if Pos('[', CleanDesc) = 1 then
      begin
        p := Pos(']', CleanDesc);
        if p > 0 then
          CleanDesc := Trim(Copy(CleanDesc, p + 1, MaxInt));
      end;
    end
    else if Pos('[low_latency_layer]', ADesc) = 1 then
    begin
      Prefix := '[low_latency_layer]';
      HasBadge := True;
      BadgeText := 'LowLatency';
      BadgeBg := RGBToColor(52, 42, 22);
      BadgeBorder := RGBToColor(160, 120, 35);
      BadgeTxtColor := RGBToColor(245, 185, 55);
      CleanDesc := Trim(Copy(ADesc, Length(Prefix) + 1, MaxInt));
    end
    else if (Pos('[proton-ge]', ADesc) = 1) or (Pos('[GE]', ADesc) = 1) then
    begin
      if Pos('[proton-ge]', ADesc) = 1 then
        Prefix := '[proton-ge]'
      else
        Prefix := '[GE]';
      HasBadge := True;
      BadgeText := 'GE';
      BadgeBg := RGBToColor(24, 52, 54);
      BadgeBorder := RGBToColor(56, 165, 160);
      BadgeTxtColor := RGBToColor(110, 235, 225);
      CleanDesc := Trim(Copy(ADesc, Length(Prefix) + 1, MaxInt));
    end
    else if (Pos('[proton-cachyos]', ADesc) = 1) or (Pos('[cachyos]', ADesc) = 1) then
    begin
      if Pos('[proton-cachyos]', ADesc) = 1 then
        Prefix := '[proton-cachyos]'
      else
        Prefix := '[cachyos]';
      HasBadge := True;
      BadgeText := 'CachyOS';
      BadgeBg := RGBToColor(42, 34, 66);
      BadgeBorder := RGBToColor(110, 80, 180);
      BadgeTxtColor := RGBToColor(180, 140, 255);
      CleanDesc := Trim(Copy(ADesc, Length(Prefix) + 1, MaxInt));
    end
    else if Pos('[MESA]', ADesc) = 1 then
    begin
      Prefix := '[MESA]';
      HasBadge := True;
      BadgeText := 'MESA';
      BadgeBg := RGBToColor(22, 44, 64);
      BadgeBorder := RGBToColor(45, 125, 180);
      BadgeTxtColor := RGBToColor(70, 195, 255);
      CleanDesc := Trim(Copy(ADesc, Length(Prefix) + 1, MaxInt));
    end
    else if (Pos('RADV', UpperCase(AVar)) > 0) or (Pos('RADV', UpperCase(ADesc)) > 0) then
    begin
      HasBadge := True;
      BadgeText := 'RADEON';
      BadgeBg := RGBToColor(55, 20, 20);
      BadgeBorder := RGBToColor(210, 45, 45);
      BadgeTxtColor := RGBToColor(255, 110, 110);
      if Pos('[', CleanDesc) = 1 then
      begin
        p := Pos(']', CleanDesc);
        if p > 0 then
          CleanDesc := Trim(Copy(CleanDesc, p + 1, MaxInt));
      end;
    end
    else if (Pos('NVIDIA', UpperCase(AVar)) > 0) or (Pos('NVIDIA', UpperCase(ADesc)) > 0) then
    begin
      HasBadge := True;
      BadgeText := 'NVIDIA';
      BadgeBg := RGBToColor(18, 48, 24);
      BadgeBorder := RGBToColor(60, 165, 75);
      BadgeTxtColor := RGBToColor(115, 230, 125);
      if Pos('[', CleanDesc) = 1 then
      begin
        p := Pos(']', CleanDesc);
        if p > 0 then
          CleanDesc := Trim(Copy(CleanDesc, p + 1, MaxInt));
      end;
    end;

    // Description text
    DescTop := ARect.Top + 6;
    ACanvas.Font.Name  := 'DejaVu Sans';
    ACanvas.Font.Size  := 9;
    ACanvas.Font.Style := [];
    if not AEnabled then
      ACanvas.Font.Color := RGBToColor(120, 130, 145)
    else if AIsCustom then
      ACanvas.Font.Color := RGBToColor(170, 180, 195)
    else
      ACanvas.Font.Color := clWhite;
    ACanvas.Brush.Style := bsClear;

    if HasBadge then
    begin
      BadgeW := 0;
      ACanvas.Font.Name  := 'DejaVu Sans';
      ACanvas.Font.Size  := 7;
      ACanvas.Font.Style := [fsBold];
      BadgeW := ACanvas.TextWidth(BadgeText) + 10;

      ACanvas.Font.Name  := 'DejaVu Sans';
      ACanvas.Font.Size  := 9;
      ACanvas.Font.Style := [];
      DescRect := Rect(TextX, DescTop, RightLimitX - BadgeW - 12, DescTop + 18);
    end
    else
      DescRect := Rect(TextX, DescTop, RightLimitX - 10, DescTop + 18);
    ACanvas.TextRect(DescRect, TextX, DescTop, CleanDesc);

    // Draw badge chip if present
    if HasBadge then
    begin
      DrawBadge(ACanvas, TextX + Min(ACanvas.TextWidth(CleanDesc) + 6, RightLimitX - TextX - BadgeW - 6), DescTop + 1, BadgeText, BadgeBg, BadgeBorder, BadgeTxtColor, BadgeW);
    end;

    // VarName (monospace, muted slate)
    VarTop := ARect.Top + 27;
    ACanvas.Font.Name  := 'DejaVu Sans Mono';
    ACanvas.Font.Size  := 8;
    ACanvas.Font.Style := [];
    if not AEnabled then
      ACanvas.Font.Color := RGBToColor(85, 95, 110)
    else
      ACanvas.Font.Color := RGBToColor(135, 145, 165);
    ACanvas.Brush.Style := bsClear;
    VarRect := Rect(TextX, VarTop, RightLimitX - 8, VarTop + 16);
    ACanvas.TextRect(VarRect, TextX, VarTop, AVar);
  end;

var
  PB: TPaintBox;
  Y, RowIdx, i, CatIdx, ItemCount, ActiveCount, CustomCount, Rows, CardH, TotalContentH: Integer;
  CardLeft, CardRight, InnerLeft, InnerRight, InnerW, ColGap, ColW, Col, Row, CatItemCount, CustomItemCount: Integer;
  CustomVarCount, ActiveCustomCount, LaunchArgCount, ActiveArgCount, ArgItemCount: Integer;
  BannerH, ItemTopY: Integer;
  CatNames: array[0..5] of string;
  HoverIdx: Integer;
  R, AddBtnRect: TRect;
  Chk: TCheckBox;
  Is2Col: Boolean;
  IsRowEnabled: Boolean;
  TweaksMasterOn: Boolean;
  GamemodeInstalled: Boolean;
  ActiveStr, ItemVarName: string;

  procedure DrawInfoBannerAt(AY: Integer);
  begin
    PB.Canvas.Brush.Color := RGBToColor(20, 26, 38);
    PB.Canvas.Pen.Color   := RGBToColor(38, 52, 78);
    PB.Canvas.Pen.Width   := 1;
    PB.Canvas.RoundRect(CardLeft, AY, CardRight, AY + INFO_BANNER_H, CARD_CORNER_RADIUS * 2, CARD_CORNER_RADIUS * 2);

    PB.Canvas.Font.Name  := 'DejaVu Sans';
    PB.Canvas.Font.Size  := 9;
    PB.Canvas.Font.Style := [fsBold];
    PB.Canvas.Font.Color := RGBToColor(56, 189, 201);
    PB.Canvas.Brush.Style := bsClear;
    PB.Canvas.TextOut(CardLeft + 12, AY + 9, 'ⓘ');

    PB.Canvas.Font.Name  := 'DejaVu Sans';
    PB.Canvas.Font.Size  := 8;
    PB.Canvas.Font.Style := [];
    PB.Canvas.Font.Color := RGBToColor(145, 160, 185);
    PB.Canvas.Brush.Style := bsClear;
    if FForm.FActiveGameName = '' then
      PB.Canvas.TextOut(CardLeft + 28, AY + 10, 'Custom items added in Global mode are cataloged and can be toggled per game.')
    else
      PB.Canvas.TextOut(CardLeft + 28, AY + 10, 'Global catalog items are listed below. Toggling applies only to this game.');
  end;

  procedure PaintOrderedSection(ACategory: Integer; const ATitle, AEmptyHint: string);
  var
    k, TotalInCat, ActiveInCat, OrdIdx, CardHeight: Integer;
    CatName: string;
    ItemR, PlusR: TRect;
    ItemRowEnabled: Boolean;
  begin
    CatName := TweakCategoryName(ACategory);
    TotalInCat := 0;
    ActiveInCat := 0;
    if Assigned(FForm.FTweaksGrid) and (FForm.FTweaksGrid.RowCount > 1 + TWEAK_ROW_COUNT) then
    begin
      for k := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
      begin
        if FForm.FTweaksGrid.Cells[1, k] = CatName then
        begin
          Inc(TotalInCat);
          if FForm.FTweaksGrid.Cells[0, k] = '1' then Inc(ActiveInCat);
        end;
      end;
    end;

    if TotalInCat > 0 then
      CardHeight := CARD_HDR_H + (TotalInCat * ITEM_H) + CARD_PAD_BOTTOM
    else
      CardHeight := CARD_HDR_H + 36;

    PB.Canvas.Brush.Color := DARK_CARD_BG;
    PB.Canvas.Pen.Color   := DARK_CARD_BORDER;
    PB.Canvas.Pen.Width   := 1;
    PB.Canvas.RoundRect(CardLeft, Y, CardRight, Y + CardHeight, CARD_CORNER_RADIUS * 2, CARD_CORNER_RADIUS * 2);

    PB.Canvas.Font.Name  := 'DejaVu Sans';
    PB.Canvas.Font.Size  := 10;
    PB.Canvas.Font.Style := [fsBold];
    PB.Canvas.Font.Color := clWhite;
    PB.Canvas.Brush.Style := bsClear;
    PB.Canvas.TextOut(CardLeft + 12, Y + 8, ATitle);
    DrawHeaderHelpButton(PB.Canvas, CardLeft + 12, Y + 8, ATitle);

    PlusR := DrawHeaderAddButton(PB.Canvas, CardRight - 12, Y + 8);
    if ActiveInCat > 0 then
      DrawActivePill(PB.Canvas, PlusR.Left - 8, Y + 8, IntToStr(ActiveInCat) + ' active');

    if TotalInCat > 0 then
    begin
      OrdIdx := 0;
      for k := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
      begin
        if FForm.FTweaksGrid.Cells[1, k] <> CatName then Continue;
        ItemR := TweakOrderedItemRect(InnerLeft, InnerRight, Y + CARD_HDR_H, OrdIdx, ITEM_H);
        ItemRowEnabled := TweaksMasterOn and (not ((ACategory = TWEAK_CAT_WRAPPERS) and SameText(FForm.FTweaksGrid.Cells[2, k], 'gamemoderun') and (not FForm.IsGamemodeInstalled)));
        DrawItem(PB.Canvas, ItemR, FForm.FTweaksGrid.Cells[2, k], FForm.FTweaksGrid.Cells[3, k],
                 FForm.FTweaksGrid.Cells[0, k] = '1', HoverIdx = RowIdx, True, False, ItemRowEnabled, ACategory,
                 True, OrdIdx > 0, OrdIdx < TotalInCat - 1,
                 (FForm.FTweaksCopiedRowIdx = RowIdx) and FForm.FTweaksCopiedIsArgs);
        Inc(OrdIdx);
        Inc(RowIdx);
      end;
    end
    else
    begin
      PB.Canvas.Font.Name  := 'DejaVu Sans';
      PB.Canvas.Font.Size  := 8;
      PB.Canvas.Font.Style := [];
      PB.Canvas.Font.Color := RGBToColor(135, 145, 165);
      PB.Canvas.Brush.Style := bsClear;
      PB.Canvas.TextOut(InnerLeft + 6, Y + CARD_HDR_H + 9, AEmptyHint);
    end;

    Inc(Y, CardHeight + CARD_GAP);
  end;
begin
  PB := Sender as TPaintBox;
  PB.Canvas.Brush.Color := DARK_TAB_BG;
  PB.Canvas.FillRect(PB.ClientRect);
  TweaksMasterOn := (not Assigned(FForm.FTweaksMasterToggle)) or FForm.FTweaksMasterToggle.Checked;

  if Assigned(FForm.FTweaksHeaderBar) then
  begin
    if CurrentTheme = tmLight then
    begin
      FForm.FTweaksHeaderBar.Color := LightBackgroundColor;
      if Assigned(FForm.FTweaksHeaderTitleLbl) then
        FForm.FTweaksHeaderTitleLbl.Font.Color := LightTextColor;
    end
    else
    begin
      FForm.FTweaksHeaderBar.Color := DARK_TAB_BG;
      if Assigned(FForm.FTweaksHeaderTitleLbl) then
        FForm.FTweaksHeaderTitleLbl.Font.Color := clWhite;
    end;
    if Assigned(FForm.FTweaksMasterToggle) then
      FForm.FTweaksMasterToggle.SetBounds(
        Max(60, FForm.FTweaksHeaderBar.ClientWidth - 16 - Max(44, FForm.FTweaksMasterToggle.GetOptimalWidth)),
        6, Max(44, FForm.FTweaksMasterToggle.GetOptimalWidth), 22);
  end;

  {$IFDEF LCLqt6}
  if PB.Canvas.Handle <> 0 then
  begin
    TQtDeviceContext(PB.Canvas.Handle).setRenderHint(QPainterAntialiasing, True);
    TQtDeviceContext(PB.Canvas.Handle).setRenderHint(QPainterSmoothPixmapTransform, True);
  end;
  {$ENDIF}

  if PB = FForm.FArgsPaintBox then
  begin
    HoverIdx := FForm.FArgsHoverIdx;
    Is2Col   := PB.Width >= 700;
    CardLeft  := CARD_MARGIN_X;
    CardRight := PB.Width - CARD_MARGIN_X;
    InnerLeft := CardLeft + 8;
    InnerRight := CardRight - 8;
    InnerW := InnerRight - InnerLeft;
    ColGap := 8;
    ColW := (InnerW - ColGap) div 2;
    Y := -FForm.FArgsScrollPos + CARD_GAP + FAnimOffsetY;
    RowIdx := 0;

    // Contextual Info Chip Banner at top of Arguments/Launch lifecycle view
    DrawInfoBannerAt(Y);
    Inc(Y, INFO_BANNER_H + CARD_GAP);

    // 1. Pre-Launch Commands Card
    PaintOrderedSection(TWEAK_CAT_PRELAUNCH, 'Pre-Launch Commands',
      '＋ No pre-launch commands added yet. Click + to add one.');

    // 2. Wrapper Commands Card
    PaintOrderedSection(TWEAK_CAT_WRAPPERS, 'Wrapper Commands',
      '＋ No wrapper commands available.');

    // 3. Predefined Arguments Card
    ActiveArgCount := 0;
    if Assigned(FForm.FTweaksGrid) and (FForm.FTweaksGrid.RowCount > 1 + TWEAK_ROW_COUNT) then
    begin
      for i := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
      begin
        if (FForm.FTweaksGrid.Cells[1, i] = TweakCategoryName(TWEAK_CAT_ARGS)) and
           FindPredefinedArg(FForm.FTweaksGrid.Cells[2, i], ItemVarName) and
           (FForm.FTweaksGrid.Cells[0, i] = '1') then
          Inc(ActiveArgCount);
      end;
    end;

    if Is2Col then
      Rows := (PREDEFINED_ARG_COUNT + 1) div 2
    else
      Rows := PREDEFINED_ARG_COUNT;
    CardH := CARD_HDR_H + (Rows * ITEM_H) + CARD_PAD_BOTTOM;

    PB.Canvas.Brush.Color := DARK_CARD_BG;
    PB.Canvas.Pen.Color   := DARK_CARD_BORDER;
    PB.Canvas.Pen.Width   := 1;
    PB.Canvas.RoundRect(CardLeft, Y, CardRight, Y + CardH, CARD_CORNER_RADIUS * 2, CARD_CORNER_RADIUS * 2);

    PB.Canvas.Font.Name  := 'DejaVu Sans';
    PB.Canvas.Font.Size  := 10;
    PB.Canvas.Font.Style := [fsBold];
    PB.Canvas.Font.Color := clWhite;
    PB.Canvas.Brush.Style := bsClear;
    PB.Canvas.TextOut(CardLeft + 12, Y + 8, 'Arguments');
    DrawHeaderHelpButton(PB.Canvas, CardLeft + 12, Y + 8, 'Arguments');

    if ActiveArgCount > 0 then
    begin
      ActiveStr := IntToStr(ActiveArgCount) + ' active';
      DrawActivePill(PB.Canvas, CardRight - 12, Y + 8, ActiveStr);
    end;

    for i := 0 to PREDEFINED_ARG_COUNT - 1 do
    begin
      ItemTopY := Y + CARD_HDR_H;
      R := TweakItemRect(InnerLeft, InnerRight, ColGap, ColW, ItemTopY, i, ITEM_H, Is2Col);

      IsRowEnabled := False;
      if Assigned(FForm.FTweaksGrid) and (FForm.FTweaksGrid.RowCount > 1 + TWEAK_ROW_COUNT) then
      begin
        for CatItemCount := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
        begin
          if (FForm.FTweaksGrid.Cells[1, CatItemCount] = TweakCategoryName(TWEAK_CAT_ARGS)) and
             SameText(FForm.FTweaksGrid.Cells[2, CatItemCount], PREDEFINED_ARGS[i].Arg) then
          begin
            IsRowEnabled := FForm.FTweaksGrid.Cells[0, CatItemCount] = '1';
            Break;
          end;
        end;
      end;

      DrawItem(PB.Canvas, R, PREDEFINED_ARGS[i].Arg, PREDEFINED_ARGS[i].Description,
               IsRowEnabled, HoverIdx = RowIdx, False, True, TweaksMasterOn, TWEAK_CAT_ARGS,
               False, False, False, (FForm.FTweaksCopiedRowIdx = RowIdx) and FForm.FTweaksCopiedIsArgs);
      Inc(RowIdx);
    end;

    Inc(Y, CardH + CARD_GAP);

    // 4. Custom Arguments Card
    LaunchArgCount := 0;
    ActiveArgCount := 0;
    if Assigned(FForm.FTweaksGrid) and (FForm.FTweaksGrid.RowCount > 1 + TWEAK_ROW_COUNT) then
    begin
      for i := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
      begin
        if (FForm.FTweaksGrid.Cells[1, i] = TweakCategoryName(TWEAK_CAT_ARGS)) and
           not FindPredefinedArg(FForm.FTweaksGrid.Cells[2, i], ItemVarName) then
        begin
          Inc(LaunchArgCount);
          if FForm.FTweaksGrid.Cells[0, i] = '1' then Inc(ActiveArgCount);
        end;
      end;
    end;

    if LaunchArgCount > 0 then
    begin
      if Is2Col then
        Rows := (LaunchArgCount + 1) div 2
      else
        Rows := LaunchArgCount;
      CardH := CARD_HDR_H + (Rows * ITEM_H) + CARD_PAD_BOTTOM;
    end
    else
      CardH := CARD_HDR_H + 36;

    PB.Canvas.Brush.Color := DARK_CARD_BG;
    PB.Canvas.Pen.Color   := DARK_CARD_BORDER;
    PB.Canvas.Pen.Width   := 1;
    PB.Canvas.RoundRect(CardLeft, Y, CardRight, Y + CardH, CARD_CORNER_RADIUS * 2, CARD_CORNER_RADIUS * 2);

    PB.Canvas.Font.Name  := 'DejaVu Sans';
    PB.Canvas.Font.Size  := 10;
    PB.Canvas.Font.Style := [fsBold];
    PB.Canvas.Font.Color := clWhite;
    PB.Canvas.Brush.Style := bsClear;
    PB.Canvas.TextOut(CardLeft + 12, Y + 8, 'Custom Arguments');
    DrawHeaderHelpButton(PB.Canvas, CardLeft + 12, Y + 8, 'Custom Arguments');

    AddBtnRect := DrawHeaderAddButton(PB.Canvas, CardRight - 12, Y + 8);
    if ActiveArgCount > 0 then
    begin
      ActiveStr := IntToStr(ActiveArgCount) + ' active';
      DrawActivePill(PB.Canvas, AddBtnRect.Left - 8, Y + 8, ActiveStr);
    end;

    if LaunchArgCount > 0 then
    begin
      ArgItemCount := 0;
      for i := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
      begin
        if (FForm.FTweaksGrid.Cells[1, i] <> TweakCategoryName(TWEAK_CAT_ARGS)) or
           FindPredefinedArg(FForm.FTweaksGrid.Cells[2, i], ItemVarName) then Continue;

        R := TweakItemRect(InnerLeft, InnerRight, ColGap, ColW, Y + CARD_HDR_H, ArgItemCount, ITEM_H, Is2Col);

        DrawItem(PB.Canvas, R, FForm.FTweaksGrid.Cells[2, i], FForm.FTweaksGrid.Cells[3, i],
                 FForm.FTweaksGrid.Cells[0, i] = '1', HoverIdx = RowIdx, True, True, TweaksMasterOn, TWEAK_CAT_ARGS,
                 False, False, False, (FForm.FTweaksCopiedRowIdx = RowIdx) and FForm.FTweaksCopiedIsArgs);
        Inc(ArgItemCount);
        Inc(RowIdx);
      end;
    end
    else
    begin
      PB.Canvas.Font.Name  := 'DejaVu Sans';
      PB.Canvas.Font.Size  := 8;
      PB.Canvas.Font.Style := [];
      PB.Canvas.Font.Color := RGBToColor(135, 145, 165);
      PB.Canvas.Brush.Style := bsClear;
      PB.Canvas.TextOut(InnerLeft + 6, Y + CARD_HDR_H + 9, '＋ No custom arguments added yet. Click + to add one.');
    end;

    Inc(Y, CardH + CARD_GAP);

    // 5. Post-Launch Commands Card
    PaintOrderedSection(TWEAK_CAT_POSTLAUNCH, 'Post-Launch Commands',
      '＋ No post-launch commands added yet. Click + to add one.');

    TotalContentH := (Y - FAnimOffsetY) + FForm.FArgsScrollPos + 80;
    if Assigned(FForm.FArgsScrollBar) then
    begin
      if TotalContentH > PB.Height then
      begin
        FForm.FArgsScrollBar.Max := TotalContentH - PB.Height;
        FForm.FArgsScrollBar.PageSize := 1;
        FForm.FArgsScrollBar.Visible := True;
      end
      else
      begin
        FForm.FArgsScrollBar.Visible := False;
        FForm.FArgsScrollPos := 0;
      end;
    end;
    Exit;
  end;

  HoverIdx := FForm.FTweaksHoverIdx;
  Is2Col   := PB.Width >= 700;
  GamemodeInstalled   := FForm.IsGamemodeInstalled;

  CardLeft  := CARD_MARGIN_X;
  CardRight := PB.Width - CARD_MARGIN_X;
  InnerLeft := CardLeft + 8;
  InnerRight := CardRight - 8;
  InnerW := InnerRight - InnerLeft;
  ColGap := 8;
  ColW := (InnerW - ColGap) div 2;

  Y := -FForm.FTweaksScrollPos + CARD_GAP + FAnimOffsetY;
  RowIdx := 0;

  CatNames[0] := TweakCategoryName(TWEAK_CAT_GENERAL);
  CatNames[1] := TweakCategoryName(TWEAK_CAT_GRAPHICS);
  CatNames[2] := TweakCategoryName(TWEAK_CAT_PERF);
  CatNames[3] := TweakCategoryName(TWEAK_CAT_LATENCY);
  CatNames[4] := TweakCategoryName(TWEAK_CAT_CONTROLLERS);
  CatNames[5] := TweakCategoryName(TWEAK_CAT_EXPERIMENTAL);

  // Draw 6 predefined category cards
  for CatIdx := 0 to 5 do
  begin
    ItemCount := 0;
    ActiveCount := 0;
    for i := 0 to TWEAK_ROW_COUNT - 1 do
    begin
      if (TWEAK_ROWS[i].Category = CatIdx) and (not TWEAK_ROWS[i].Hidden) then
      begin
        Inc(ItemCount);
        Chk := GetTweakRowCheckBox(FForm, i);
        if Assigned(Chk) and Chk.Checked then Inc(ActiveCount);
      end;
    end;

    if ItemCount = 0 then Continue;

    BannerH := 0;
    if CatIdx = TWEAK_CAT_EXPERIMENTAL then
      BannerH := INFO_BANNER_H + CARD_PAD_BOTTOM;

    if Is2Col then
      Rows := (ItemCount + 1) div 2
    else
      Rows := ItemCount;
    CardH := CARD_HDR_H + BannerH + (Rows * ITEM_H) + CARD_PAD_BOTTOM;

    // Draw Card Container
    PB.Canvas.Brush.Color := DARK_CARD_BG;
    PB.Canvas.Pen.Color   := DARK_CARD_BORDER;
    PB.Canvas.Pen.Width   := 1;
    PB.Canvas.RoundRect(CardLeft, Y, CardRight, Y + CardH, CARD_CORNER_RADIUS * 2, CARD_CORNER_RADIUS * 2);

    // Draw Card Header
    PB.Canvas.Font.Name  := 'DejaVu Sans';
    PB.Canvas.Font.Size  := 10;
    PB.Canvas.Font.Style := [fsBold];
    if CatIdx = TWEAK_CAT_EXPERIMENTAL then
      PB.Canvas.Font.Color := RGBToColor(245, 158, 11)
    else
      PB.Canvas.Font.Color := clWhite;
    PB.Canvas.Brush.Style := bsClear;
    if CatIdx = TWEAK_CAT_EXPERIMENTAL then
      PB.Canvas.TextOut(CardLeft + 12, Y + 8, '⚠ ' + CatNames[CatIdx])
    else
      PB.Canvas.TextOut(CardLeft + 12, Y + 8, CatNames[CatIdx]);

    if ActiveCount > 0 then
    begin
      ActiveStr := IntToStr(ActiveCount) + ' active';
      DrawActivePill(PB.Canvas, CardRight - 12, Y + 8, ActiveStr);
    end;

    // Draw Warning Banner for Experimental category
    if CatIdx = TWEAK_CAT_EXPERIMENTAL then
    begin
      PB.Canvas.Brush.Color := RGBToColor(42, 30, 15);
      PB.Canvas.Pen.Color   := RGBToColor(120, 80, 20);
      PB.Canvas.Pen.Width   := 1;
      PB.Canvas.RoundRect(InnerLeft, Y + CARD_HDR_H, InnerRight, Y + CARD_HDR_H + INFO_BANNER_H, CARD_CORNER_RADIUS * 2, CARD_CORNER_RADIUS * 2);

      PB.Canvas.Font.Name  := 'DejaVu Sans';
      PB.Canvas.Font.Size  := 9;
      PB.Canvas.Font.Style := [fsBold];
      PB.Canvas.Font.Color := RGBToColor(245, 158, 11);
      PB.Canvas.Brush.Style := bsClear;
      PB.Canvas.TextOut(InnerLeft + 10, Y + CARD_HDR_H + 9, '⚠');

      PB.Canvas.Font.Name  := 'DejaVu Sans';
      PB.Canvas.Font.Size  := 8;
      PB.Canvas.Font.Style := [];
      PB.Canvas.Font.Color := RGBToColor(220, 200, 170);
      PB.Canvas.Brush.Style := bsClear;
      PB.Canvas.TextOut(InnerLeft + 26, Y + CARD_HDR_H + 10, 'Experimental options can cause instability or crashes. Use with caution.');
    end;

    // Draw Items
    CatItemCount := 0;
    for i := 0 to TWEAK_ROW_COUNT - 1 do
    begin
      if (TWEAK_ROWS[i].Category <> CatIdx) or TWEAK_ROWS[i].Hidden then Continue;
      Chk := GetTweakRowCheckBox(FForm, i);
      ItemTopY := Y + CARD_HDR_H + BannerH;
      R := TweakItemRect(InnerLeft, InnerRight, ColGap, ColW, ItemTopY, CatItemCount, ITEM_H, Is2Col);

      IsRowEnabled := IsTweakRowFocusEnabled(i);

      ItemVarName := TWEAK_ROWS[i].VarName;
      if (Chk = FForm.FVkd3dRtasSizeMultCheckBox) then
      begin
        if FForm.FVkd3dRtasSizeMultValue <> '' then
          ItemVarName := 'VKD3D_RTAS_SIZE_MULT=' + FForm.FVkd3dRtasSizeMultValue
        else
          ItemVarName := 'VKD3D_RTAS_SIZE_MULT=8';
      end;

      DrawItem(PB.Canvas, R, ItemVarName, TWEAK_ROWS[i].Description,
               Assigned(Chk) and Chk.Checked, HoverIdx = RowIdx, False, False, IsRowEnabled and TweaksMasterOn, CatIdx,
               False, False, False, (FForm.FTweaksCopiedRowIdx = RowIdx) and (not FForm.FTweaksCopiedIsArgs));
      Inc(CatItemCount);
      Inc(RowIdx);
    end;

    Inc(Y, CardH + CARD_GAP);
  end;

  // Draw Info Chip Banner before custom cards
  PB.Canvas.Brush.Color := RGBToColor(20, 26, 38);
  PB.Canvas.Pen.Color   := RGBToColor(38, 52, 78);
  PB.Canvas.Pen.Width   := 1;
  PB.Canvas.RoundRect(CardLeft, Y, CardRight, Y + INFO_BANNER_H, CARD_CORNER_RADIUS * 2, CARD_CORNER_RADIUS * 2);

  PB.Canvas.Font.Name  := 'DejaVu Sans';
  PB.Canvas.Font.Size  := 9;
  PB.Canvas.Font.Style := [fsBold];
  PB.Canvas.Font.Color := RGBToColor(56, 189, 201);
  PB.Canvas.Brush.Style := bsClear;
  PB.Canvas.TextOut(CardLeft + 12, Y + 9, 'ⓘ');

  PB.Canvas.Font.Name  := 'DejaVu Sans';
  PB.Canvas.Font.Size  := 8;
  PB.Canvas.Font.Style := [];
  PB.Canvas.Font.Color := RGBToColor(145, 160, 185);
  PB.Canvas.Brush.Style := bsClear;
  if FForm.FActiveGameName = '' then
    PB.Canvas.TextOut(CardLeft + 28, Y + 10, 'Custom items added in Global mode are cataloged and can be toggled per game.')
  else
    PB.Canvas.TextOut(CardLeft + 28, Y + 10, 'Global catalog items are listed below. Toggling applies only to this game.');

  Inc(Y, INFO_BANNER_H + CARD_GAP);

  // Count custom variables (only TWEAK_CAT_CUSTOM belongs on EnvVars tab)
  CustomVarCount := 0;
  ActiveCustomCount := 0;
  LaunchArgCount := 0;
  ActiveArgCount := 0;
  if Assigned(FForm.FTweaksGrid) and (FForm.FTweaksGrid.RowCount > 1 + TWEAK_ROW_COUNT) then
  begin
    for i := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
    begin
      if FForm.FTweaksGrid.Cells[1, i] = TweakCategoryName(TWEAK_CAT_CUSTOM) then
      begin
        Inc(CustomVarCount);
        if FForm.FTweaksGrid.Cells[0, i] = '1' then Inc(ActiveCustomCount);
      end;
    end;
  end;

  // 1. Custom Variables Card
  if CustomVarCount > 0 then
  begin
    if Is2Col then
      Rows := (CustomVarCount + 1) div 2
    else
      Rows := CustomVarCount;
    CardH := CARD_HDR_H + (Rows * ITEM_H) + CARD_PAD_BOTTOM;
  end
  else
    CardH := CARD_HDR_H + 36;

  PB.Canvas.Brush.Color := DARK_CARD_BG;
  PB.Canvas.Pen.Color   := DARK_CARD_BORDER;
  PB.Canvas.Pen.Width   := 1;
  PB.Canvas.RoundRect(CardLeft, Y, CardRight, Y + CardH, CARD_CORNER_RADIUS * 2, CARD_CORNER_RADIUS * 2);

  PB.Canvas.Font.Name  := 'DejaVu Sans';
  PB.Canvas.Font.Size  := 10;
  PB.Canvas.Font.Style := [fsBold];
  PB.Canvas.Font.Color := clWhite;
  PB.Canvas.Brush.Style := bsClear;
  PB.Canvas.TextOut(CardLeft + 12, Y + 8, TweakCategoryName(TWEAK_CAT_CUSTOM) + ' Variables');

  if ActiveCustomCount > 0 then
  begin
    ActiveStr := IntToStr(ActiveCustomCount) + ' active';
    DrawActivePill(PB.Canvas, CardRight - 12, Y + 8, ActiveStr);
  end;

  if CustomVarCount > 0 then
  begin
    CustomItemCount := 0;
    for i := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
    begin
      if FForm.FTweaksGrid.Cells[1, i] <> TweakCategoryName(TWEAK_CAT_CUSTOM) then Continue;
      R := TweakItemRect(InnerLeft, InnerRight, ColGap, ColW, Y + CARD_HDR_H, CustomItemCount, ITEM_H, Is2Col);

      DrawItem(PB.Canvas, R, FForm.FTweaksGrid.Cells[2, i], FForm.FTweaksGrid.Cells[3, i],
               FForm.FTweaksGrid.Cells[0, i] = '1', HoverIdx = RowIdx, True, False, True, TWEAK_CAT_CUSTOM,
               False, False, False, (FForm.FTweaksCopiedRowIdx = RowIdx) and (not FForm.FTweaksCopiedIsArgs));
      Inc(CustomItemCount);
      Inc(RowIdx);
    end;
  end
  else
  begin
    PB.Canvas.Font.Name  := 'DejaVu Sans';
    PB.Canvas.Font.Size  := 8;
    PB.Canvas.Font.Style := [];
    PB.Canvas.Font.Color := RGBToColor(135, 145, 165);
    PB.Canvas.Brush.Style := bsClear;
    PB.Canvas.TextOut(InnerLeft + 6, Y + CARD_HDR_H + 9, '＋ No custom variables added yet. Click the + button to create one.');
  end;

  Inc(Y, CardH + CARD_GAP);

  // Update Scrollbar (with padding for floating dock)
  TotalContentH := (Y - FAnimOffsetY) + FForm.FTweaksScrollPos + 80;
  if TotalContentH > PB.Height then
  begin
    FForm.FTweaksScrollBar.Max := TotalContentH - PB.Height;
    FForm.FTweaksScrollBar.PageSize := 1;
    FForm.FTweaksScrollBar.Visible := True;
  end
  else
  begin
    FForm.FTweaksScrollBar.Visible := False;
    FForm.FTweaksScrollPos := 0;
  end;
end;

procedure TTweaksMD3Helper.MouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  PB: TPaintBox;
  OldHover, RowIdx, i, CatIdx, ItemCount, CustomCount, Rows, CardH: Integer;
  CustomVarCount, LaunchArgCount, ArgItemCount: Integer;
  BannerH, ItemTopY, DummyRight: Integer;
  YPos, CardLeft, CardRight, InnerLeft, InnerRight, InnerW, ColGap, ColW, Col, Row, CatItemCount, CustomItemCount: Integer;
  ItemRect, PlusRect, HelpRect, CopyR, EditR, UpR, DownR: TRect;
  TweakHint, DummyDesc: string;
  Is2Col, IsOverHelp: Boolean;

  procedure CheckOrderedHover(ACategory: Integer; const ATitle, AHelpText: string);
  var
    k, TotalInCat, OrdIdx, CardHeight, DummyRight: Integer;
    CatName: string;
    ItemR, PlusR, HelpR, CopyR, EditR, UpR, DownR: TRect;
    IsPredefWrap, IsCopiedRow: Boolean;
  begin
    CatName := TweakCategoryName(ACategory);
    TotalInCat := 0;
    if Assigned(FForm.FTweaksGrid) and (FForm.FTweaksGrid.RowCount > 1 + TWEAK_ROW_COUNT) then
    begin
      for k := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
        if FForm.FTweaksGrid.Cells[1, k] = CatName then
          Inc(TotalInCat);
    end;

    if TotalInCat > 0 then
      CardHeight := CARD_HDR_H + (TotalInCat * ITEM_H) + CARD_PAD_BOTTOM
    else
      CardHeight := CARD_HDR_H + 36;

    HelpR := GetHeaderHelpButtonRect(PB.Canvas, CardLeft + 12, YPos + 8, ATitle);
    if (X >= HelpR.Left) and (X < HelpR.Right) and (Y >= HelpR.Top) and (Y < HelpR.Bottom) then
    begin
      TweakHint := AHelpText;
      IsOverHelp := True;
    end;

    PlusR := GetHeaderAddButtonRect(CardRight - 12, YPos + 8);
    if (X >= PlusR.Left) and (X < PlusR.Right) and (Y >= PlusR.Top) and (Y < PlusR.Bottom) then
      TweakHint := 'Add entry to ' + ATitle;

    if (FForm.FArgsHoverIdx < 0) and (TotalInCat > 0) then
    begin
      OrdIdx := 0;
      for k := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
      begin
        if FForm.FTweaksGrid.Cells[1, k] <> CatName then Continue;
        ItemR := TweakOrderedItemRect(InnerLeft, InnerRight, YPos + CARD_HDR_H, OrdIdx, ITEM_H);
        if (X >= ItemR.Left) and (X < ItemR.Right) and (Y >= ItemR.Top) and (Y < ItemR.Bottom) then
        begin
          FForm.FArgsHoverIdx := RowIdx;
          IsPredefWrap := (ACategory = TWEAK_CAT_WRAPPERS) and FindPredefinedWrapper(FForm.FTweaksGrid.Cells[2, k], TweakHint);
          if not IsPredefWrap then
            TweakHint := FForm.FTweaksGrid.Cells[2, k];
          GetItemActionRects(ItemR, True, True, not IsPredefWrap, CopyR, EditR, UpR, DownR, DummyRight);
          IsCopiedRow := (FForm.FTweaksCopiedRowIdx = RowIdx) and FForm.FTweaksCopiedIsArgs;
          if PtInRect(CopyR, Point(X, Y)) then
          begin
            if IsCopiedRow then TweakHint := 'Copied!'
            else TweakHint := 'Copy to clipboard';
          end
          else if (not IsPredefWrap) and PtInRect(EditR, Point(X, Y)) then
          begin
            if (FForm.FActiveGameName <> '') and (FForm.FTweaksGrid.Cells[3, k] = 'Global') then
              TweakHint := 'Customize for this game (creates Local copy)'
            else
              TweakHint := 'Edit entry';
          end;
          if (ACategory = TWEAK_CAT_WRAPPERS) and SameText(FForm.FTweaksGrid.Cells[2, k], 'gamemoderun') and (not FForm.IsGamemodeInstalled) then
          begin
            TweakHint := TweakHint + ' (NOT INSTALLED)';
            FForm.ShowTweaksMissingBanner('GameMode is not installed',
              'System package not found. Please install ''gamemode'' using your package manager.');
          end;
          Break;
        end;
        Inc(OrdIdx);
        Inc(RowIdx);
      end;
    end
    else
      Inc(RowIdx, TotalInCat);

    Inc(YPos, CardHeight + CARD_GAP);
  end;
begin
  PB := Sender as TPaintBox;

  if PB = FForm.FArgsPaintBox then
  begin
    OldHover := FForm.FArgsHoverIdx;
    FForm.FArgsHoverIdx := -1;
    TweakHint := '';
    IsOverHelp := False;

    YPos := -FForm.FArgsScrollPos + CARD_GAP;
    RowIdx := 0;
    Is2Col := PB.Width >= 700;
    CardLeft := CARD_MARGIN_X;
    CardRight := PB.Width - CARD_MARGIN_X;
    InnerLeft := CardLeft + 8;
    InnerRight := CardRight - 8;
    InnerW := InnerRight - InnerLeft;
    ColGap := 8;
    ColW := (InnerW - ColGap) div 2;

    // Top Info Chip Banner offset
    Inc(YPos, INFO_BANNER_H + CARD_GAP);

    // 1. Pre-Launch Commands hover
    CheckOrderedHover(TWEAK_CAT_PRELAUNCH, 'Pre-Launch Commands', HELP_PRELAUNCH_CARD);

    // 2. Wrapper Commands hover
    CheckOrderedHover(TWEAK_CAT_WRAPPERS, 'Wrapper Commands', HELP_WRAPPERS_CARD);

    // 3. Predefined Arguments Card hover
    if Is2Col then Rows := (PREDEFINED_ARG_COUNT + 1) div 2 else Rows := PREDEFINED_ARG_COUNT;
    CardH := CARD_HDR_H + (Rows * ITEM_H) + CARD_PAD_BOTTOM;

    HelpRect := GetHeaderHelpButtonRect(PB.Canvas, CardLeft + 12, YPos + 8, 'Arguments');
    if (X >= HelpRect.Left) and (X < HelpRect.Right) and (Y >= HelpRect.Top) and (Y < HelpRect.Bottom) then
    begin
      TweakHint := HELP_PREDEF_ARGS_CARD;
      IsOverHelp := True;
    end;

    if FForm.FArgsHoverIdx < 0 then
    begin
      for i := 0 to PREDEFINED_ARG_COUNT - 1 do
      begin
        ItemTopY := YPos + CARD_HDR_H;
        ItemRect := TweakItemRect(InnerLeft, InnerRight, ColGap, ColW, ItemTopY, i, ITEM_H, Is2Col);

        if (X >= ItemRect.Left) and (X < ItemRect.Right) and (Y >= ItemRect.Top) and (Y < ItemRect.Bottom) then
        begin
          FForm.FArgsHoverIdx := RowIdx;
          TweakHint := PREDEFINED_ARGS[i].Description;
          GetItemActionRects(ItemRect, False, True, False, CopyR, EditR, UpR, DownR, DummyRight);
          if PtInRect(CopyR, Point(X, Y)) then
          begin
            if (FForm.FTweaksCopiedRowIdx = RowIdx) and FForm.FTweaksCopiedIsArgs then
              TweakHint := 'Copied!'
            else
              TweakHint := 'Copy to clipboard';
          end;
          Break;
        end;
        Inc(RowIdx);
      end;
    end
    else
      Inc(RowIdx, PREDEFINED_ARG_COUNT);

    Inc(YPos, CardH + CARD_GAP);

    // 4. Custom Arguments Card hover
    LaunchArgCount := 0;
    if Assigned(FForm.FTweaksGrid) and (FForm.FTweaksGrid.RowCount > 1 + TWEAK_ROW_COUNT) then
    begin
      for i := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
        if (FForm.FTweaksGrid.Cells[1, i] = TweakCategoryName(TWEAK_CAT_ARGS)) and
           not FindPredefinedArg(FForm.FTweaksGrid.Cells[2, i], DummyDesc) then
          Inc(LaunchArgCount);
    end;

    if LaunchArgCount > 0 then
    begin
      if Is2Col then Rows := (LaunchArgCount + 1) div 2 else Rows := LaunchArgCount;
      CardH := CARD_HDR_H + (Rows * ITEM_H) + CARD_PAD_BOTTOM;
    end
    else
      CardH := CARD_HDR_H + 36;

    HelpRect := GetHeaderHelpButtonRect(PB.Canvas, CardLeft + 12, YPos + 8, 'Custom Arguments');
    if (X >= HelpRect.Left) and (X < HelpRect.Right) and (Y >= HelpRect.Top) and (Y < HelpRect.Bottom) then
    begin
      TweakHint := HELP_CUSTOM_ARGS_CARD;
      IsOverHelp := True;
    end;

    PlusRect := GetHeaderAddButtonRect(CardRight - 12, YPos + 8);
    if (X >= PlusRect.Left) and (X < PlusRect.Right) and (Y >= PlusRect.Top) and (Y < PlusRect.Bottom) then
      TweakHint := 'Add entry to Custom Arguments';

    if (FForm.FArgsHoverIdx < 0) and (LaunchArgCount > 0) then
    begin
      ArgItemCount := 0;
      for i := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
      begin
        if (FForm.FTweaksGrid.Cells[1, i] <> TweakCategoryName(TWEAK_CAT_ARGS)) or
           FindPredefinedArg(FForm.FTweaksGrid.Cells[2, i], DummyDesc) then Continue;

        ItemRect := TweakItemRect(InnerLeft, InnerRight, ColGap, ColW, YPos + CARD_HDR_H, ArgItemCount, ITEM_H, Is2Col);

        if (X >= ItemRect.Left) and (X < ItemRect.Right) and (Y >= ItemRect.Top) and (Y < ItemRect.Bottom) then
        begin
          FForm.FArgsHoverIdx := RowIdx;
          TweakHint := FForm.FTweaksGrid.Cells[2, i];
          GetItemActionRects(ItemRect, False, True, True, CopyR, EditR, UpR, DownR, DummyRight);
          if PtInRect(CopyR, Point(X, Y)) then
          begin
            if (FForm.FTweaksCopiedRowIdx = RowIdx) and FForm.FTweaksCopiedIsArgs then
              TweakHint := 'Copied!'
            else
              TweakHint := 'Copy to clipboard';
          end
          else if PtInRect(EditR, Point(X, Y)) then
          begin
            if (FForm.FActiveGameName <> '') and (FForm.FTweaksGrid.Cells[3, i] = 'Global') then
              TweakHint := 'Customize for this game (creates Local copy)'
            else
              TweakHint := 'Edit entry';
          end;
          Break;
        end;
        Inc(ArgItemCount);
        Inc(RowIdx);
      end;
    end
    else
      Inc(RowIdx, LaunchArgCount);

    Inc(YPos, CardH + CARD_GAP);

    // 5. Post-Launch Commands hover
    CheckOrderedHover(TWEAK_CAT_POSTLAUNCH, 'Post-Launch Commands', HELP_POSTLAUNCH_CARD);

    if IsOverHelp then
      PB.Cursor := crHelp
    else
      PB.Cursor := crDefault;

    if TweakHint <> '' then
    begin
      if PB.Hint <> TweakHint then
      begin
        PB.Hint := TweakHint;
        PB.ShowHint := True;
        if IsOverHelp then
          Application.ActivateHint(PB.ClientToScreen(Point(X, Y)));
      end;
    end
    else
    begin
      if PB.Hint <> '' then
      begin
        PB.Hint := '';
        PB.ShowHint := False;
        Application.CancelHint;
      end;
    end;

    if OldHover <> FForm.FArgsHoverIdx then
      PB.Invalidate;
    Exit;
  end;

  OldHover := FForm.FTweaksHoverIdx;
  FForm.FTweaksHoverIdx := -1;
  TweakHint := '';

  YPos := -FForm.FTweaksScrollPos + CARD_GAP;
  RowIdx := 0;
  Is2Col := PB.Width >= 700;
  CardLeft := CARD_MARGIN_X;
  CardRight := PB.Width - CARD_MARGIN_X;
  InnerLeft := CardLeft + 8;
  InnerRight := CardRight - 8;
  InnerW := InnerRight - InnerLeft;
  ColGap := 8;
  ColW := (InnerW - ColGap) div 2;

  for CatIdx := 0 to 5 do
  begin
    ItemCount := 0;
    for i := 0 to TWEAK_ROW_COUNT - 1 do
      if (TWEAK_ROWS[i].Category = CatIdx) and (not TWEAK_ROWS[i].Hidden) then Inc(ItemCount);

    if ItemCount = 0 then Continue;

    BannerH := 0;
    if CatIdx = TWEAK_CAT_EXPERIMENTAL then
      BannerH := INFO_BANNER_H + CARD_PAD_BOTTOM;

    if Is2Col then Rows := (ItemCount + 1) div 2 else Rows := ItemCount;
    CardH := CARD_HDR_H + BannerH + (Rows * ITEM_H) + CARD_PAD_BOTTOM;

    CatItemCount := 0;
    for i := 0 to TWEAK_ROW_COUNT - 1 do
    begin
      if (TWEAK_ROWS[i].Category <> CatIdx) or TWEAK_ROWS[i].Hidden then Continue;
      ItemTopY := YPos + CARD_HDR_H + BannerH;
      ItemRect := TweakItemRect(InnerLeft, InnerRight, ColGap, ColW, ItemTopY, CatItemCount, ITEM_H, Is2Col);

      if (X >= ItemRect.Left) and (X < ItemRect.Right) and (Y >= ItemRect.Top) and (Y < ItemRect.Bottom) then
      begin
        FForm.FTweaksHoverIdx := RowIdx;
        if TWEAK_ROWS[i].VarName = 'LOW_LATENCY_LAYER=1' then
          TweakHint := 'Integrated Korthos low latency layer in proton-cachyos'
        else if TWEAK_ROWS[i].VarName = 'LOW_LATENCY_LAYER_REFLEX=1' then
          TweakHint := 'Expose Reflex support (VK_NV_low_latency2) instead of AMD Anti-Lag 2 (proton-cachyos)'
        else if TWEAK_ROWS[i].VarName = 'LOW_LATENCY_LAYER_SPOOF_NVIDIA=1' then
          TweakHint := 'Report device as NVIDIA GPU (breaks FSR4 upgrade path) (proton-cachyos)'
        else if TWEAK_ROWS[i].VarName = 'DXVK_CONFIG="dxgi.hideAmdGpu = True"' then
          TweakHint := 'Also hide AMD GPU, but it''s safer than SPOOF_NVIDIA (proton-cachyos)'
        else if TWEAK_ROWS[i].VarName = '#gamemode' then
          TweakHint := 'Use Feral Gamemode set of optimisations'
        else if TWEAK_ROWS[i].VarName = 'ENABLE_LAYER_MESA_ANTI_LAG=1' then
          TweakHint := ''
        else if (Pos('PROTON_VKD3D_LOWLATENCY', TWEAK_ROWS[i].VarName) > 0) or
           (TWEAK_ROWS[i].VarName = 'PROTON_LOCAL_SHADER_CACHE=1') or
           (TWEAK_ROWS[i].VarName = 'PROTON_DISCORD_BRIDGE=1') or
           (TWEAK_ROWS[i].VarName = 'PROTON_ZLUDA=1') or
           (TWEAK_ROWS[i].VarName = 'PROTON_SPATIAL_SOUND=1') or
           (TWEAK_ROWS[i].VarName = 'PROTON_ENABLE_NGX_UPDATER=1') or
           (TWEAK_ROWS[i].VarName = 'game-performance') then
          TweakHint := 'Works only with CachyOS'
        else if TWEAK_ROWS[i].VarName = 'PROTON_VKD3D_DESCRIPTOR_HEAP=1' then
          TweakHint := 'Forces VK_EXT_descriptor_heap on NVIDIA proprietary drivers (proton-GE).'
        else if (Pos('[GE]', TWEAK_ROWS[i].Description) = 1) or
           (Pos('[proton-ge]', TWEAK_ROWS[i].Description) = 1) then
          TweakHint := 'Works with proton-GE'
        else if Pos('descriptor_heap', TWEAK_ROWS[i].VarName) > 0 then
          TweakHint := 'Alternative descriptor heap for D3D12. Fixes ray tracing in Control Resonant and similar titles, but may decrease performance or crash in other games.'
        else if TWEAK_ROWS[i].VarName = 'NGX_DLSS_RR_OVERRIDE=on' then
          TweakHint := 'Forces NVIDIA DLSS Ray Reconstruction on supported hardware and titles.'
        else if TWEAK_ROWS[i].VarName = 'VKD3D_RTAS_SIZE_MULT=8' then
          TweakHint := 'Multiplies Ray Tracing Acceleration Structures buffer size by 8 to prevent RT out-of-memory crashes.'
        else if TWEAK_ROWS[i].VarName = 'MESA_LOADER_DRIVER_OVERRIDE=zink' then
          TweakHint := 'Forces OpenGL to run over Vulkan via Mesa Zink driver (experimental).'
        else if TWEAK_ROWS[i].VarName = '#winedetectionenable=false' then
          TweakHint := 'Disables Wine detection in RE Engine games to avoid crashes or black screens.';

        if (TWEAK_ROWS[i].VarName = '#gamemode') and (not FForm.IsGamemodeInstalled) then
        begin
          TweakHint := TweakHint + ' (NOT INSTALLED)';
          FForm.ShowTweaksMissingBanner('GameMode is not installed',
            'System package not found. Please install ''gamemode'' using your package manager.');
        end
        else if (not FForm.FTweaksBannerPinned) and (not FForm.IsCursorOverTweaksBanner) then
          FForm.HideTweaksMissingBanner;

        GetItemActionRects(ItemRect, False, True, False, CopyR, EditR, UpR, DownR, DummyRight);
        if PtInRect(CopyR, Point(X, Y)) then
        begin
          if (FForm.FTweaksCopiedRowIdx = RowIdx) and (not FForm.FTweaksCopiedIsArgs) then
            TweakHint := 'Copied!'
          else
            TweakHint := 'Copy to clipboard';
        end;
        Break;
      end;
      Inc(CatItemCount);
      Inc(RowIdx);
    end;

    if FForm.FTweaksHoverIdx >= 0 then Break;
    Inc(YPos, CardH + CARD_GAP);
  end;

  // Account for Info Chip Banner offset
  Inc(YPos, INFO_BANNER_H + CARD_GAP);

  // Count custom variables (only TWEAK_CAT_CUSTOM belongs on EnvVars tab)
  CustomVarCount := 0;
  LaunchArgCount := 0;
  if Assigned(FForm.FTweaksGrid) and (FForm.FTweaksGrid.RowCount > 1 + TWEAK_ROW_COUNT) then
  begin
    for i := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
      if FForm.FTweaksGrid.Cells[1, i] = TweakCategoryName(TWEAK_CAT_CUSTOM) then
        Inc(CustomVarCount);
  end;

  // Custom Variables card hover
  if CustomVarCount > 0 then
  begin
    if Is2Col then Rows := (CustomVarCount + 1) div 2 else Rows := CustomVarCount;
    CardH := CARD_HDR_H + (Rows * ITEM_H) + CARD_PAD_BOTTOM;

    if FForm.FTweaksHoverIdx < 0 then
    begin
      CustomItemCount := 0;
      for i := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
      begin
        if FForm.FTweaksGrid.Cells[1, i] <> TweakCategoryName(TWEAK_CAT_CUSTOM) then Continue;
        ItemRect := TweakItemRect(InnerLeft, InnerRight, ColGap, ColW, YPos + CARD_HDR_H, CustomItemCount, ITEM_H, Is2Col);

        if (X >= ItemRect.Left) and (X < ItemRect.Right) and (Y >= ItemRect.Top) and (Y < ItemRect.Bottom) then
        begin
          FForm.FTweaksHoverIdx := RowIdx;
          TweakHint := FForm.FTweaksGrid.Cells[2, i];
          GetItemActionRects(ItemRect, False, True, True, CopyR, EditR, UpR, DownR, DummyRight);
          if PtInRect(CopyR, Point(X, Y)) then
          begin
            if (FForm.FTweaksCopiedRowIdx = RowIdx) and (not FForm.FTweaksCopiedIsArgs) then
              TweakHint := 'Copied!'
            else
              TweakHint := 'Copy to clipboard';
          end
          else if PtInRect(EditR, Point(X, Y)) then
          begin
            if (FForm.FActiveGameName <> '') and (FForm.FTweaksGrid.Cells[3, i] = 'Global') then
              TweakHint := 'Customize for this game (creates Local copy)'
            else
              TweakHint := 'Edit entry';
          end;
          Break;
        end;
        Inc(CustomItemCount);
        Inc(RowIdx);
      end;
    end
    else
      Inc(RowIdx, CustomVarCount);
  end;

  if TweakHint <> '' then
  begin
    if PB.Hint <> TweakHint then
    begin
      PB.Hint := TweakHint;
      PB.ShowHint := True;
    end;
  end
  else
  begin
    if PB.Hint <> '' then
    begin
      PB.Hint := '';
      PB.ShowHint := False;
      Application.CancelHint;
    end;
  end;

  if (FForm.FTweaksHoverIdx < 0) and (not FForm.FTweaksBannerPinned) and (not FForm.IsCursorOverTweaksBanner) then
    FForm.HideTweaksMissingBanner;

  if OldHover <> FForm.FTweaksHoverIdx then
    PB.Invalidate;
end;

procedure TTweaksMD3Helper.MouseLeave(Sender: TObject);
begin
  if Sender = FForm.FArgsPaintBox then
  begin
    FForm.FArgsHoverIdx := -1;
    if Assigned(FForm.FArgsPaintBox) then
      FForm.FArgsPaintBox.Invalidate;
    Exit;
  end;

  FForm.FTweaksHoverIdx := -1;
  if (not FForm.FTweaksBannerPinned) and (not FForm.IsCursorOverTweaksBanner) then
    FForm.HideTweaksMissingBanner;
  if Assigned(FForm.FTweaksPaintBox) then
    FForm.FTweaksPaintBox.Invalidate;
end;

procedure TTweaksMD3Helper.MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  PB: TPaintBox;
  RowIdx, i, CatIdx, ItemCount, CustomCount, Rows, CardH: Integer;
  CustomVarCount, LaunchArgCount, ArgItemCount: Integer;
  BannerH, ItemTopY, DummyRight: Integer;
  YPos, CardLeft, CardRight, InnerLeft, InnerRight, InnerW, ColGap, ColW, Col, Row, CatItemCount, CustomItemCount: Integer;
  ItemRect, PlusRect, CopyR, EditR, UpR, DownR: TRect;
  Chk: TCheckBox;
  Is2Col: Boolean;
  DummyDesc, PromptVal, CopyVarText: string;

  function HandleOrderedClick(ACategory: Integer): Boolean;
  var
    k, r, TotalInCat, OrdIdx, CardHeight, PrevGridRow, NextGridRow, DummyR: Integer;
    CatName: string;
    ItemR, PlusR, HCopyR, HEditR, HUpR, HDownR: TRect;
    IsPredefWrap: Boolean;
  begin
    Result := False;
    CatName := TweakCategoryName(ACategory);
    TotalInCat := 0;
    if Assigned(FForm.FTweaksGrid) and (FForm.FTweaksGrid.RowCount > 1 + TWEAK_ROW_COUNT) then
    begin
      for k := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
        if FForm.FTweaksGrid.Cells[1, k] = CatName then
          Inc(TotalInCat);
    end;

    if TotalInCat > 0 then
      CardHeight := CARD_HDR_H + (TotalInCat * ITEM_H) + CARD_PAD_BOTTOM
    else
      CardHeight := CARD_HDR_H + 36;

    PlusR := GetHeaderAddButtonRect(CardRight - 12, YPos + 8);
    if (X >= PlusR.Left) and (X < PlusR.Right) and (Y >= PlusR.Top) and (Y < PlusR.Bottom) then
    begin
      PromptAddLaunchItem(ACategory);
      Exit(True);
    end;

    if TotalInCat > 0 then
    begin
      OrdIdx := 0;
      for k := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
      begin
        if FForm.FTweaksGrid.Cells[1, k] <> CatName then Continue;
        ItemR := TweakOrderedItemRect(InnerLeft, InnerRight, YPos + CARD_HDR_H, OrdIdx, ITEM_H);
        if (X >= ItemR.Left) and (X < ItemR.Right) and (Y >= ItemR.Top) and (Y < ItemR.Bottom) then
        begin
          IsPredefWrap := (ACategory = TWEAK_CAT_WRAPPERS) and FindPredefinedWrapper(FForm.FTweaksGrid.Cells[2, k], DummyDesc);
          GetItemActionRects(ItemR, True, True, not IsPredefWrap, HCopyR, HEditR, HUpR, HDownR, DummyR);

          // Copy button
          if PtInRect(HCopyR, Point(X, Y)) then
          begin
            CopyEntryText(FForm.FTweaksGrid.Cells[2, k], RowIdx, True);
            Exit(True);
          end;

          // Edit button (custom/global entries)
          if (not IsPredefWrap) and PtInRect(HEditR, Point(X, Y)) then
          begin
            EditEntryAtRow(k, ACategory, True);
            Exit(True);
          end;

          // Up reorder button
          if PtInRect(HUpR, Point(X, Y)) then
          begin
            PrevGridRow := -1;
            for r := k - 1 downto 1 + TWEAK_ROW_COUNT do
              if FForm.FTweaksGrid.Cells[1, r] = CatName then
              begin
                PrevGridRow := r;
                Break;
              end;
            if PrevGridRow >= 0 then
            begin
              SwapTweaksGridRows(FForm.FTweaksGrid, PrevGridRow, k);
              PB.Invalidate;
              FForm.TriggerAutoSave;
            end;
            Exit(True);
          end;

          // Down reorder button
          if PtInRect(HDownR, Point(X, Y)) then
          begin
            NextGridRow := -1;
            for r := k + 1 to FForm.FTweaksGrid.RowCount - 1 do
              if FForm.FTweaksGrid.Cells[1, r] = CatName then
              begin
                NextGridRow := r;
                Break;
              end;
            if NextGridRow >= 0 then
            begin
              SwapTweaksGridRows(FForm.FTweaksGrid, k, NextGridRow);
              PB.Invalidate;
              FForm.TriggerAutoSave;
            end;
            Exit(True);
          end;

          // Delete button hit (left 28px) for custom/local entries
          if (not IsPredefWrap) and (X < ItemR.Left + 28) then
          begin
            if (FForm.FActiveGameName <> '') and (FForm.FTweaksGrid.Cells[3, k] = 'Global') then
            begin
              if FForm.FTweaksGrid.Cells[0, k] = '1' then
                FForm.FTweaksGrid.Cells[0, k] := '0'
              else
                FForm.FTweaksGrid.Cells[0, k] := '1';
              PB.Invalidate;
              FForm.TriggerAutoSave;
              Exit(True);
            end;
            FForm.FTweaksGrid.DeleteRow(k);
            PB.Invalidate;
            FForm.TriggerAutoSave;
            Exit(True);
          end;

          // Toggle item (guard missing gamemode binary)
          if (ACategory = TWEAK_CAT_WRAPPERS) and SameText(FForm.FTweaksGrid.Cells[2, k], 'gamemoderun') and
             (not FForm.IsGamemodeInstalled) and (FForm.FTweaksGrid.Cells[0, k] <> '1') then
          begin
            FForm.ShowTweaksMissingBanner('GameMode is not installed',
              'System package not found. Please install ''gamemode'' using your package manager.',
              True);
            ShowMessage('gamemode is not installed. Please install the gamemode package first.');
            Exit(True);
          end;

          if FForm.FTweaksGrid.Cells[0, k] = '1' then
            FForm.FTweaksGrid.Cells[0, k] := '0'
          else
            FForm.FTweaksGrid.Cells[0, k] := '1';
          PB.Invalidate;
          FForm.TriggerAutoSave;
          Exit(True);
        end;
        Inc(OrdIdx);
        Inc(RowIdx);
      end;
    end;

    Inc(YPos, CardHeight + CARD_GAP);
  end;
begin
  if Button <> mbLeft then Exit;
  if Assigned(FForm.FTweaksMasterToggle) and (not FForm.FTweaksMasterToggle.Checked) then Exit;
  PB := Sender as TPaintBox;

  if PB = FForm.FArgsPaintBox then
  begin
    YPos := -FForm.FArgsScrollPos + CARD_GAP;
    RowIdx := 0;
    Is2Col := PB.Width >= 700;
    CardLeft := CARD_MARGIN_X;
    CardRight := PB.Width - CARD_MARGIN_X;
    InnerLeft := CardLeft + 8;
    InnerRight := CardRight - 8;
    InnerW := InnerRight - InnerLeft;
    ColGap := 8;
    ColW := (InnerW - ColGap) div 2;

    // Top Info Chip Banner offset
    Inc(YPos, INFO_BANNER_H + CARD_GAP);

    // 1. Pre-Launch Commands Card click
    if HandleOrderedClick(TWEAK_CAT_PRELAUNCH) then Exit;

    // 2. Wrapper Commands Card click
    if HandleOrderedClick(TWEAK_CAT_WRAPPERS) then Exit;

    // 3. Predefined Arguments Card click
    if Is2Col then Rows := (PREDEFINED_ARG_COUNT + 1) div 2 else Rows := PREDEFINED_ARG_COUNT;
    CardH := CARD_HDR_H + (Rows * ITEM_H) + CARD_PAD_BOTTOM;

    for i := 0 to PREDEFINED_ARG_COUNT - 1 do
    begin
      ItemTopY := YPos + CARD_HDR_H;
      ItemRect := TweakItemRect(InnerLeft, InnerRight, ColGap, ColW, ItemTopY, i, ITEM_H, Is2Col);

      if (X >= ItemRect.Left) and (X < ItemRect.Right) and (Y >= ItemRect.Top) and (Y < ItemRect.Bottom) then
      begin
        GetItemActionRects(ItemRect, False, True, False, CopyR, EditR, UpR, DownR, DummyRight);
        if PtInRect(CopyR, Point(X, Y)) then
        begin
          CopyEntryText(PREDEFINED_ARGS[i].Arg, RowIdx, True);
          Exit;
        end;
        if Assigned(FForm.FTweaksGrid) and (FForm.FTweaksGrid.RowCount > 1 + TWEAK_ROW_COUNT) then
        begin
          for ArgItemCount := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
          begin
            if (FForm.FTweaksGrid.Cells[1, ArgItemCount] = TweakCategoryName(TWEAK_CAT_ARGS)) and
               SameText(FForm.FTweaksGrid.Cells[2, ArgItemCount], PREDEFINED_ARGS[i].Arg) then
            begin
              if FForm.FTweaksGrid.Cells[0, ArgItemCount] = '1' then
                FForm.FTweaksGrid.Cells[0, ArgItemCount] := '0'
              else
                FForm.FTweaksGrid.Cells[0, ArgItemCount] := '1';
              PB.Invalidate;
              FForm.TriggerAutoSave;
              Exit;
            end;
          end;
        end;
        Exit;
      end;
      Inc(RowIdx);
    end;

    Inc(YPos, CardH + CARD_GAP);

    // 4. Custom Arguments Card click
    LaunchArgCount := 0;
    if Assigned(FForm.FTweaksGrid) and (FForm.FTweaksGrid.RowCount > 1 + TWEAK_ROW_COUNT) then
    begin
      for i := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
        if (FForm.FTweaksGrid.Cells[1, i] = TweakCategoryName(TWEAK_CAT_ARGS)) and
           not FindPredefinedArg(FForm.FTweaksGrid.Cells[2, i], DummyDesc) then
          Inc(LaunchArgCount);
    end;

    if LaunchArgCount > 0 then
    begin
      if Is2Col then Rows := (LaunchArgCount + 1) div 2 else Rows := LaunchArgCount;
      CardH := CARD_HDR_H + (Rows * ITEM_H) + CARD_PAD_BOTTOM;
    end
    else
      CardH := CARD_HDR_H + 36;

    PlusRect := GetHeaderAddButtonRect(CardRight - 12, YPos + 8);
    if (X >= PlusRect.Left) and (X < PlusRect.Right) and (Y >= PlusRect.Top) and (Y < PlusRect.Bottom) then
    begin
      PromptAddLaunchItem(TWEAK_CAT_ARGS);
      Exit;
    end;

    if LaunchArgCount > 0 then
    begin
      ArgItemCount := 0;
      for i := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
      begin
        if (FForm.FTweaksGrid.Cells[1, i] <> TweakCategoryName(TWEAK_CAT_ARGS)) or
           FindPredefinedArg(FForm.FTweaksGrid.Cells[2, i], DummyDesc) then Continue;

        ItemRect := TweakItemRect(InnerLeft, InnerRight, ColGap, ColW, YPos + CARD_HDR_H, ArgItemCount, ITEM_H, Is2Col);

        if (X >= ItemRect.Left) and (X < ItemRect.Right) and (Y >= ItemRect.Top) and (Y < ItemRect.Bottom) then
        begin
          GetItemActionRects(ItemRect, False, True, True, CopyR, EditR, UpR, DownR, DummyRight);
          if PtInRect(CopyR, Point(X, Y)) then
          begin
            CopyEntryText(FForm.FTweaksGrid.Cells[2, i], RowIdx, True);
            Exit;
          end;
          if PtInRect(EditR, Point(X, Y)) then
          begin
            EditEntryAtRow(i, TWEAK_CAT_ARGS, True);
            Exit;
          end;

          // Delete button hit (left 28px of the item)
          if X < ItemRect.Left + 28 then
          begin
            if (FForm.FActiveGameName <> '') and (FForm.FTweaksGrid.Cells[3, i] = 'Global') then
            begin
              // Guard: Cannot delete global catalog entries from within a game profile; toggle instead
              if FForm.FTweaksGrid.Cells[0, i] = '1' then
                FForm.FTweaksGrid.Cells[0, i] := '0'
              else
                FForm.FTweaksGrid.Cells[0, i] := '1';
              PB.Invalidate;
              FForm.TriggerAutoSave;
              Exit;
            end;

            FForm.FTweaksGrid.DeleteRow(i);
            PB.Invalidate;
            FForm.TriggerAutoSave;
            Exit;
          end;

          // Otherwise toggle custom argument
          if FForm.FTweaksGrid.Cells[0, i] = '1' then
            FForm.FTweaksGrid.Cells[0, i] := '0'
          else
            FForm.FTweaksGrid.Cells[0, i] := '1';
          PB.Invalidate;
          FForm.TriggerAutoSave;
          Exit;
        end;
        Inc(ArgItemCount);
        Inc(RowIdx);
      end;
    end;

    Inc(YPos, CardH + CARD_GAP);

    // 5. Post-Launch Commands Card click
    if HandleOrderedClick(TWEAK_CAT_POSTLAUNCH) then Exit;

    Exit;
  end;

  YPos := -FForm.FTweaksScrollPos + CARD_GAP;
  RowIdx := 0;
  Is2Col := PB.Width >= 700;
  CardLeft := CARD_MARGIN_X;
  CardRight := PB.Width - CARD_MARGIN_X;
  InnerLeft := CardLeft + 8;
  InnerRight := CardRight - 8;
  InnerW := InnerRight - InnerLeft;
  ColGap := 8;
  ColW := (InnerW - ColGap) div 2;

  for CatIdx := 0 to 5 do
  begin
    ItemCount := 0;
    for i := 0 to TWEAK_ROW_COUNT - 1 do
      if (TWEAK_ROWS[i].Category = CatIdx) and (not TWEAK_ROWS[i].Hidden) then Inc(ItemCount);

    if ItemCount = 0 then Continue;

    BannerH := 0;
    if CatIdx = TWEAK_CAT_EXPERIMENTAL then
      BannerH := INFO_BANNER_H + CARD_PAD_BOTTOM;

    if Is2Col then Rows := (ItemCount + 1) div 2 else Rows := ItemCount;
    CardH := CARD_HDR_H + BannerH + (Rows * ITEM_H) + CARD_PAD_BOTTOM;

    CatItemCount := 0;
    for i := 0 to TWEAK_ROW_COUNT - 1 do
    begin
      if (TWEAK_ROWS[i].Category <> CatIdx) or TWEAK_ROWS[i].Hidden then Continue;
      ItemTopY := YPos + CARD_HDR_H + BannerH;
      ItemRect := TweakItemRect(InnerLeft, InnerRight, ColGap, ColW, ItemTopY, CatItemCount, ITEM_H, Is2Col);

      if (X >= ItemRect.Left) and (X < ItemRect.Right) and (Y >= ItemRect.Top) and (Y < ItemRect.Bottom) then
      begin
        GetItemActionRects(ItemRect, False, True, False, CopyR, EditR, UpR, DownR, DummyRight);
        if PtInRect(CopyR, Point(X, Y)) then
        begin
          CopyVarText := TWEAK_ROWS[i].VarName;
          if GetTweakRowCheckBox(FForm, i) = FForm.FVkd3dRtasSizeMultCheckBox then
          begin
            if FForm.FVkd3dRtasSizeMultValue <> '' then
              CopyVarText := 'VKD3D_RTAS_SIZE_MULT=' + FForm.FVkd3dRtasSizeMultValue
            else
              CopyVarText := 'VKD3D_RTAS_SIZE_MULT=8';
          end;
          CopyEntryText(CopyVarText, RowIdx, False);
          Exit;
        end;
        Chk := GetTweakRowCheckBox(FForm, i);
        if Assigned(Chk) then
        begin
          if (Chk = FForm.FAntilagCheckBox) and (not Chk.Checked) and
             (FForm.FLowLatencyCheckBox.Checked or FForm.FLowLatencyReflexCheckBox.Checked or
              FForm.FLowLatencySpoofNvidiaCheckBox.Checked or FForm.FLowLatencyHideAmdGpuCheckBox.Checked) then
          begin
            ShowMessage(rsAntiLagBlockedByKorthos);
          end
          else if ((Chk = FForm.FLowLatencyCheckBox) or (Chk = FForm.FLowLatencyReflexCheckBox) or
                   (Chk = FForm.FLowLatencySpoofNvidiaCheckBox) or (Chk = FForm.FLowLatencyHideAmdGpuCheckBox)) and
                  (not Chk.Checked) and FForm.FAntilagCheckBox.Checked then
          begin
            ShowMessage(rsKorthosBlockedByAntiLag);
          end
          else if (Chk = FForm.FLowLatencySpoofNvidiaCheckBox) and (not Chk.Checked) and FForm.FLowLatencyHideAmdGpuCheckBox.Checked then
            ShowMessage(rsSpoofBlockedByHideAmdGpu)
          else if (Chk = FForm.FLowLatencyHideAmdGpuCheckBox) and (not Chk.Checked) and FForm.FLowLatencySpoofNvidiaCheckBox.Checked then
            ShowMessage(rsSpoofBlockedByHideAmdGpu)
          else if ((Chk = FForm.FLowLatencyCheckBox) or (Chk = FForm.FLowLatencyReflexCheckBox) or
                   (Chk = FForm.FLowLatencySpoofNvidiaCheckBox) or (Chk = FForm.FLowLatencyHideAmdGpuCheckBox)) and
                  (not Chk.Checked) and FForm.FProtonVkd3dLowLatencyCheckBox.Checked then
            ShowMessage('Korthos Low Latency options cannot be used together with PROTON_VKD3D_LOWLATENCY / PROTON_DXVK_LOWLATENCY.')
          else if (Chk = FForm.FProtonVkd3dLowLatencyCheckBox) and (not Chk.Checked) and
                  (FForm.FLowLatencyCheckBox.Checked or FForm.FLowLatencyReflexCheckBox.Checked or
                   FForm.FLowLatencySpoofNvidiaCheckBox.Checked or FForm.FLowLatencyHideAmdGpuCheckBox.Checked) then
            ShowMessage('PROTON_VKD3D_LOWLATENCY / PROTON_DXVK_LOWLATENCY cannot be used together with Korthos Low Latency options.')
          else if (TWEAK_ROWS[i].VarName = '#gamemode') and (not FForm.IsGamemodeInstalled) then
          begin
            FForm.ShowTweaksMissingBanner('GameMode is not installed',
              'System package not found. Please install ''gamemode'' using your package manager.',
              True);
            ShowMessage('gamemode is not installed. Please install the gamemode package first.');
          end
          else
          begin
            if (Chk = FForm.FVkd3dRtasSizeMultCheckBox) and (not Chk.Checked) then
            begin
              PromptVal := FForm.FVkd3dRtasSizeMultValue;
              if PromptVal = '' then PromptVal := '8';
              if InputQuery('VKD3D RTAS Size Multiplier', 'Enter multiplier for Ray Tracing Acceleration Structures size:', PromptVal) then
              begin
                PromptVal := Trim(PromptVal);
                if PromptVal = '' then PromptVal := '8';
                FForm.FVkd3dRtasSizeMultValue := PromptVal;
                Chk.Checked := True;
                PB.Invalidate;
                FForm.TriggerAutoSave;
              end;
              Exit;
            end;
            Chk.Checked := not Chk.Checked;
            PB.Invalidate;
            FForm.TriggerAutoSave;
          end;
        end;
        Exit;
      end;
      Inc(CatItemCount);
      Inc(RowIdx);
    end;

    Inc(YPos, CardH + CARD_GAP);
  end;

  // Account for Info Chip Banner offset
  Inc(YPos, INFO_BANNER_H + CARD_GAP);

  // Count custom variables (only TWEAK_CAT_CUSTOM belongs on EnvVars tab)
  CustomVarCount := 0;
  LaunchArgCount := 0;
  if Assigned(FForm.FTweaksGrid) and (FForm.FTweaksGrid.RowCount > 1 + TWEAK_ROW_COUNT) then
  begin
    for i := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
      if FForm.FTweaksGrid.Cells[1, i] = TweakCategoryName(TWEAK_CAT_CUSTOM) then
        Inc(CustomVarCount);
  end;

  // Custom Variables card click
  if CustomVarCount > 0 then
  begin
    if Is2Col then Rows := (CustomVarCount + 1) div 2 else Rows := CustomVarCount;
    CardH := CARD_HDR_H + (Rows * ITEM_H) + CARD_PAD_BOTTOM;

    CustomItemCount := 0;
    for i := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
    begin
      if FForm.FTweaksGrid.Cells[1, i] <> TweakCategoryName(TWEAK_CAT_CUSTOM) then Continue;
      ItemRect := TweakItemRect(InnerLeft, InnerRight, ColGap, ColW, YPos + CARD_HDR_H, CustomItemCount, ITEM_H, Is2Col);

      if (X >= ItemRect.Left) and (X < ItemRect.Right) and (Y >= ItemRect.Top) and (Y < ItemRect.Bottom) then
      begin
        GetItemActionRects(ItemRect, False, True, True, CopyR, EditR, UpR, DownR, DummyRight);
        if PtInRect(CopyR, Point(X, Y)) then
        begin
          CopyEntryText(FForm.FTweaksGrid.Cells[2, i], RowIdx, False);
          Exit;
        end;
        if PtInRect(EditR, Point(X, Y)) then
        begin
          EditEntryAtRow(i, TWEAK_CAT_CUSTOM, False);
          Exit;
        end;

        // Delete button hit (left 28px of the item)
        if X < ItemRect.Left + 28 then
        begin
          if (FForm.FActiveGameName <> '') and (FForm.FTweaksGrid.Cells[3, i] = 'Global') then
          begin
            // Guard: Cannot delete global catalog entries from within a game profile; toggle instead
            if FForm.FTweaksGrid.Cells[0, i] = '1' then
              FForm.FTweaksGrid.Cells[0, i] := '0'
            else
              FForm.FTweaksGrid.Cells[0, i] := '1';
            PB.Invalidate;
            FForm.TriggerAutoSave;
            Exit;
          end;

          FForm.FTweaksGrid.DeleteRow(i);
          PB.Invalidate;
          FForm.TriggerAutoSave;
          Exit;
        end;

        // Otherwise toggle variable
        if FForm.FTweaksGrid.Cells[0, i] = '1' then
          FForm.FTweaksGrid.Cells[0, i] := '0'
        else
          FForm.FTweaksGrid.Cells[0, i] := '1';
        PB.Invalidate;
        FForm.TriggerAutoSave;
        Exit;
      end;
      Inc(CustomItemCount);
      Inc(RowIdx);
    end;
  end
  else
    CardH := CARD_HDR_H + 36;
end;

function TTweaksMD3Helper.HandleCustomWheel(AControl: TControl;
  ADeltaX, ADeltaY: Integer): Boolean;
var
  MaxScroll, Delta: Integer;
begin
  Result := True;
  Delta := ADeltaY;
  if Delta = 0 then
    Delta := ADeltaX;

  if AControl = FForm.FArgsPaintBox then
  begin
    if not Assigned(FForm.FArgsScrollBar) or not FForm.FArgsScrollBar.Visible then
      Exit;
    MaxScroll := FForm.FArgsScrollBar.Max;
    FForm.FArgsScrollPos := ScrollPositionAfterWheel(FForm.FArgsScrollPos, Delta, MaxScroll);
    FForm.FArgsScrollBar.Position := FForm.FArgsScrollPos;
    FForm.FArgsPaintBox.Invalidate;
    Exit;
  end;

  if AControl = FForm.FTweaksPaintBox then
  begin
    if not Assigned(FForm.FTweaksScrollBar) or not FForm.FTweaksScrollBar.Visible then
      Exit;
    MaxScroll := FForm.FTweaksScrollBar.Max;
    FForm.FTweaksScrollPos := ScrollPositionAfterWheel(FForm.FTweaksScrollPos, Delta, MaxScroll);
    FForm.FTweaksScrollBar.Position := FForm.FTweaksScrollPos;
    FForm.FTweaksPaintBox.Invalidate;
    Exit;
  end;

  Result := False;
end;

procedure TTweaksMD3Helper.MouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
var
  Pixels: Integer;
begin
  Pixels := WheelDeltaToPixels(WheelDelta);
  if (Sender = FForm.FArgsPaintBox) and Assigned(FForm.FArgsScrollBar) then
  begin
    if not FForm.FArgsScrollBar.Visible then Exit;
    Handled := HandleCustomWheel(FForm.FArgsPaintBox, 0, Pixels);
    Exit;
  end;

  if Assigned(FForm.FTweaksScrollBar) and FForm.FTweaksScrollBar.Visible then
    Handled := HandleCustomWheel(FForm.FTweaksPaintBox, 0, Pixels);
end;

procedure TTweaksMD3Helper.ScrollChange(Sender: TObject);
begin
  if (Sender = FForm.FArgsScrollBar) and Assigned(FForm.FArgsPaintBox) then
  begin
    FForm.FArgsScrollPos := FForm.FArgsScrollBar.Position;
    FForm.FArgsPaintBox.Invalidate;
    Exit;
  end;

  FForm.FTweaksScrollPos := FForm.FTweaksScrollBar.Position;
  if Assigned(FForm.FTweaksPaintBox) then
    FForm.FTweaksPaintBox.Invalidate;
end;

procedure TTweaksMD3Helper.ClearCopiedFeedback;
begin
  if Assigned(FForm.FTweaksCopiedTimer) then
    FForm.FTweaksCopiedTimer.Enabled := False;
  FForm.FTweaksCopiedRowIdx := -1;
  if Assigned(FForm.FTweaksPaintBox) then
    FForm.FTweaksPaintBox.Invalidate;
  if Assigned(FForm.FArgsPaintBox) then
    FForm.FArgsPaintBox.Invalidate;
end;

procedure TTweaksMD3Helper.CopyEntryText(const AText: string; ARowIdx: Integer; AIsArgsTab: Boolean);
begin
  if AText = '' then Exit;
  Clipbrd.Clipboard.AsText := AText;
  FForm.FTweaksCopiedRowIdx := ARowIdx;
  FForm.FTweaksCopiedIsArgs := AIsArgsTab;
  if Assigned(FForm.FTweaksCopiedTimer) then
  begin
    FForm.FTweaksCopiedTimer.Enabled := False;
    FForm.FTweaksCopiedTimer.Interval := 1500;
    FForm.FTweaksCopiedTimer.Enabled := True;
  end;
  if AIsArgsTab then
  begin
    if Assigned(FForm.FArgsPaintBox) then
      FForm.FArgsPaintBox.Invalidate;
  end
  else
  begin
    if Assigned(FForm.FTweaksPaintBox) then
      FForm.FTweaksPaintBox.Invalidate;
  end;
end;

function TTweaksMD3Helper.ApplyEditAtRow(ARow, ACategory: Integer; const ANewValue: string; out AErrMsg: string): Boolean;
var
  OldVal, NewVal, CatName: string;
  r: Integer;
  IsFork: Boolean;
begin
  Result := False;
  AErrMsg := '';
  if not Assigned(FForm.FTweaksGrid) then Exit;
  if (ARow < 1 + TWEAK_ROW_COUNT) or (ARow >= FForm.FTweaksGrid.RowCount) then Exit;

  OldVal := Trim(FForm.FTweaksGrid.Cells[2, ARow]);
  NewVal := Trim(ANewValue);
  if (NewVal = '') or (NewVal = OldVal) then
    Exit(False);

  if (ACategory = TWEAK_CAT_ARGS) and (not IsLaunchArgument(NewVal)) then
  begin
    AErrMsg := 'Invalid launch argument. Must start with "-", "--", or "+".';
    Exit(False);
  end;

  CatName := TweakCategoryName(ACategory);
  IsFork := (FForm.FActiveGameName <> '') and (FForm.FTweaksGrid.Cells[3, ARow] = 'Global');

  for r := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
  begin
    if FForm.FTweaksGrid.Cells[1, r] <> CatName then Continue;
    if (not IsFork) and (r = ARow) then Continue;
    if SameText(Trim(FForm.FTweaksGrid.Cells[2, r]), NewVal) then
    begin
      AErrMsg := 'An entry with this value already exists in ' + CatName + '.';
      Exit(False);
    end;
  end;

  if IsFork then
  begin
    FForm.FTweaksGrid.Cells[0, ARow] := '0';
    InsertTweaksGridRow(FForm.FTweaksGrid, ARow + 1);
    FForm.FTweaksGrid.Cells[0, ARow + 1] := '1';
    FForm.FTweaksGrid.Cells[1, ARow + 1] := CatName;
    FForm.FTweaksGrid.Cells[2, ARow + 1] := NewVal;
    FForm.FTweaksGrid.Cells[3, ARow + 1] := 'Local';
  end
  else
    FForm.FTweaksGrid.Cells[2, ARow] := NewVal;

  Result := True;
end;

procedure TTweaksMD3Helper.EditEntryAtRow(ARow, ACategory: Integer; AIsArgsTab: Boolean);
var
  TitleStr, PromptStr, Val, ErrMsg, CatName: string;
  IsFork: Boolean;
begin
  if not Assigned(FForm.FTweaksGrid) then Exit;
  if (ARow < 1 + TWEAK_ROW_COUNT) or (ARow >= FForm.FTweaksGrid.RowCount) then Exit;

  CatName := TweakCategoryName(ACategory);
  IsFork := (FForm.FActiveGameName <> '') and (FForm.FTweaksGrid.Cells[3, ARow] = 'Global');

  if IsFork then
  begin
    TitleStr := 'Customize ' + CatName + ' for ' + FForm.FActiveGameName;
    PromptStr := 'Editing a Global item creates a game-specific copy (Global entry stays unchanged):';
  end
  else
  begin
    case ACategory of
      TWEAK_CAT_PRELAUNCH:
        begin
          TitleStr := 'Edit Pre-Launch Command';
          PromptStr := 'Edit command to run before the game starts:';
        end;
      TWEAK_CAT_WRAPPERS:
        begin
          TitleStr := 'Edit Wrapper Command';
          PromptStr := 'Edit wrapper command:';
        end;
      TWEAK_CAT_POSTLAUNCH:
        begin
          TitleStr := 'Edit Post-Launch Command';
          PromptStr := 'Edit command to run after the game exits:';
        end;
      TWEAK_CAT_ARGS:
        begin
          TitleStr := 'Edit Launch Argument';
          PromptStr := 'Edit launch argument (-arg or +arg):';
        end;
    else
      begin
        TitleStr := 'Edit Environment Variable';
        PromptStr := 'Edit variable (KEY=VALUE):';
      end;
    end;
  end;

  Val := FForm.FTweaksGrid.Cells[2, ARow];
  if not InputQuery(TitleStr, PromptStr, Val) then Exit;

  if ApplyEditAtRow(ARow, ACategory, Val, ErrMsg) then
  begin
    if AIsArgsTab then
    begin
      if Assigned(FForm.FArgsPaintBox) then
        FForm.FArgsPaintBox.Invalidate;
    end
    else
    begin
      if Assigned(FForm.FTweaksPaintBox) then
        FForm.FTweaksPaintBox.Invalidate;
    end;
    FForm.TriggerAutoSave;
  end
  else if ErrMsg <> '' then
    ShowMessage(ErrMsg);
end;

procedure TTweaksMD3Helper.PromptAddLaunchItem(ACategory: Integer);
var
  Val, TitleStr, PromptStr, ArgDesc: string;
  Row: Integer;
begin
  case ACategory of
    TWEAK_CAT_PRELAUNCH:
      begin
        TitleStr := 'Add Pre-Launch Command';
        PromptStr := 'Enter command to run before the game starts (e.g. echo "Pre-launch"):';
      end;
    TWEAK_CAT_WRAPPERS:
      begin
        TitleStr := 'Add Wrapper Command';
        PromptStr := 'Enter wrapper command (e.g. strangle 60 or kde-inhibit --screenSaver):';
      end;
    TWEAK_CAT_POSTLAUNCH:
      begin
        TitleStr := 'Add Post-Launch Command';
        PromptStr := 'Enter command to run after the game exits (e.g. echo "Post-launch"):';
      end;
  else
    begin
      ACategory := TWEAK_CAT_ARGS;
      TitleStr := 'Add Launch Argument';
      PromptStr := 'Enter launch argument (-arg or +arg):';
    end;
  end;

  Val := Trim(InputBox(TitleStr, PromptStr, ''));
  if Val = '' then Exit;

  if (ACategory = TWEAK_CAT_ARGS) and (not IsLaunchArgument(Val)) then
  begin
    ShowMessage('Invalid launch argument. Must start with "-", "--", or "+".');
    Exit;
  end;

  if not Assigned(FForm.FTweaksGrid) then Exit;
  Row := FForm.FTweaksGrid.RowCount;
  FForm.FTweaksGrid.RowCount := Row + 1;
  FForm.FTweaksGrid.Cells[0, Row] := '1';
  FForm.FTweaksGrid.Cells[1, Row] := TweakCategoryName(ACategory);
  FForm.FTweaksGrid.Cells[2, Row] := Val;
  if (ACategory = TWEAK_CAT_ARGS) and FindPredefinedArg(Val, ArgDesc) then
    FForm.FTweaksGrid.Cells[3, Row] := ArgDesc
  else if (ACategory = TWEAK_CAT_WRAPPERS) and FindPredefinedWrapper(Val, ArgDesc) then
    FForm.FTweaksGrid.Cells[3, Row] := ArgDesc
  else if FForm.FActiveGameName = '' then
    FForm.FTweaksGrid.Cells[3, Row] := 'Global'
  else
    FForm.FTweaksGrid.Cells[3, Row] := 'Local';

  if Assigned(FForm.FArgsPaintBox) then
    FForm.FArgsPaintBox.Invalidate;
  FForm.TriggerAutoSave;
end;

procedure TTweaksMD3Helper.FABClick(Sender: TObject);
var
  Val: string;
  Row: Integer;
  IsArgTab: Boolean;
begin
  IsArgTab := Assigned(FForm.launchArgsTabSheet) and (FForm.goverlayPageControl.ActivePage = FForm.launchArgsTabSheet);

  if IsArgTab then
  begin
    PromptAddLaunchItem(TWEAK_CAT_ARGS);
  end
  else
  begin
    Val := Trim(InputBox('Add Environment Variable',
                         'Enter variable (KEY=VALUE):', ''));
    if Val = '' then Exit;

    if not Assigned(FForm.FTweaksGrid) then Exit;
    Row := FForm.FTweaksGrid.RowCount;
    FForm.FTweaksGrid.RowCount := Row + 1;
    FForm.FTweaksGrid.Cells[0, Row] := '1';
    FForm.FTweaksGrid.Cells[1, Row] := TweakCategoryName(TWEAK_CAT_CUSTOM);
    FForm.FTweaksGrid.Cells[2, Row] := Val;
    if FForm.FActiveGameName = '' then
      FForm.FTweaksGrid.Cells[3, Row] := 'Global'
    else
      FForm.FTweaksGrid.Cells[3, Row] := 'Local';

    if Assigned(FForm.FTweaksPaintBox) then
      FForm.FTweaksPaintBox.Invalidate;
    FForm.TriggerAutoSave;
  end;
end;

procedure TTweaksMD3Helper.InitTweaksCards;
const
  BG   = $002E1E1A;
  HDR  = 35;   // accent bar (3) + title area
  SHDR = 22;   // section-title height offset added to each reparented control
  GAP  = 4;
var
  BgBox: TPaintBox;
  BasicCard, AdvCard: TPanel;
  GenSec, GfxSec, PerfSec: TPanel;
  Bar: TPanel;
  Lbl: TLabel;
  HalfW: Integer;
  i: Integer;
  procedure MakeBar(ACard: TPanel);
  begin
    Bar := TPanel.Create(ACard);
    Bar.Parent     := ACard;
    Bar.BevelOuter := bvNone;
    Bar.Caption    := '';
    Bar.Color      := RGBToColor(48, 190, 240);
    Bar.SetBounds(0, 0, ACard.Width, 3);
    Bar.Anchors    := [akLeft, akRight, akTop];
  end;
  procedure MakeLbl(ACard: TPanel; const ACaption: string);
  begin
    Lbl := TLabel.Create(ACard);
    Lbl.Parent      := ACard;
    Lbl.Caption     := ACaption;
    Lbl.Font.Color  := clWhite;
    Lbl.Font.Size   := 10;
    Lbl.Font.Style  := [fsBold];
    Lbl.AutoSize    := True;
    Lbl.SetBounds(12, 8, 250, 22);
    Lbl.Transparent := True;
  end;
  function MakeSec(ACard: TPanel; const ATitle: string;
                   ALeft, ATop, AWidth, AHeight: Integer): TPanel;
  var SLbl: TLabel;
  begin
    Result := TPanel.Create(ACard);
    Result.Parent      := ACard;
    Result.BevelOuter  := bvNone;
    Result.BorderStyle := bsNone;
    Result.Caption     := '';
    Result.Color       := BG;
    Result.OnPaint     := @FForm.SubCardPaint;
    Result.SetBounds(ALeft, ATop, AWidth, AHeight);
    Result.Anchors     := [akLeft, akTop, akRight, akBottom];
    SLbl := TLabel.Create(Result);
    SLbl.Parent      := Result;
    SLbl.Caption     := ATitle;
    SLbl.Font.Color  := $00CCAAAA;
    SLbl.Font.Style  := [fsBold];
    SLbl.Font.Size   := 8;
    SLbl.Left        := 6;
    SLbl.Top         := 4;
    SLbl.Transparent := True;
    SLbl.AutoSize    := True;
  end;
  procedure ReparentTo(C: TControl; APanel: TPanel);
  begin
    C.AnchorSideLeft.Control   := nil;
    C.AnchorSideTop.Control    := nil;
    C.AnchorSideRight.Control  := nil;
    C.AnchorSideBottom.Control := nil;
    C.Anchors := [akLeft, akTop];
    C.Top     := C.Top + SHDR;
    C.Parent  := APanel;
  end;
  procedure DarkChk(C: TCheckBox);
  begin
    C.ParentColor := False; C.Color := BG; C.Font.Color := clWhite; C.Font.Size := 9;
  end;
begin
  BgBox := TPaintBox.Create(FForm);
  BgBox.Parent  := FForm.tweaksTabSheet;
  BgBox.Align   := alClient;
  BgBox.OnPaint := @FForm.PresetsBgBoxPaint;

  // ── Basic Tweaks card ──
  BasicCard := TPanel.Create(FForm);
  BasicCard.Parent     := FForm.tweaksTabSheet;
  BasicCard.BevelOuter := bvNone;
  BasicCard.Caption    := '';
  BasicCard.Color      := BG;
  BasicCard.OnPaint    := @FForm.PerfCardPaint;
  BasicCard.SetBounds(4, 2, FForm.tweaksTabSheet.ClientWidth - 8, 214);
  BasicCard.Anchors    := [akLeft, akTop, akRight];
  MakeBar(BasicCard);
  MakeLbl(BasicCard, 'Basic Tweaks');

  HalfW  := (BasicCard.Width - 12) div 2;
  GenSec := MakeSec(BasicCard, 'General',  4,            HDR + GAP, HalfW, 214 - HDR - GAP - 4);
  GfxSec := MakeSec(BasicCard, 'Graphics', 4 + HalfW + 4, HDR + GAP, HalfW, 214 - HDR - GAP - 4);

  // General controls → GenSec
  ReparentTo(FForm.simdeckCheckBox,       GenSec); DarkChk(FForm.simdeckCheckBox);       FForm.simdeckCheckBox.OnChange       := @FForm.TweaksCheckChange;
  ReparentTo(FForm.enhdrCheckBox,         GenSec); DarkChk(FForm.enhdrCheckBox);         FForm.enhdrCheckBox.OnChange         := @FForm.TweaksCheckChange;
  ReparentTo(FForm.actprotonlogsCheckBox, GenSec); DarkChk(FForm.actprotonlogsCheckBox); FForm.actprotonlogsCheckBox.OnChange := @FForm.TweaksCheckChange;
  ReparentTo(FForm.enwaylandCheckBox,     GenSec); DarkChk(FForm.enwaylandCheckBox);     FForm.enwaylandCheckBox.OnChange     := @FForm.TweaksCheckChange;
  ReparentTo(FForm.usesdlCheckBox,        GenSec); DarkChk(FForm.usesdlCheckBox);        FForm.usesdlCheckBox.OnChange        := @FForm.TweaksCheckChange;
  ReparentTo(FForm.obs_vkcaptureCheckBox, GenSec); DarkChk(FForm.obs_vkcaptureCheckBox); FForm.obs_vkcaptureCheckBox.OnChange := @FForm.TweaksCheckChange;

  // Graphics controls → GfxSec
  ReparentTo(FForm.emurtCheckBox,         GfxSec); DarkChk(FForm.emurtCheckBox);         FForm.emurtCheckBox.OnChange         := @FForm.TweaksCheckChange;
  ReparentTo(FForm.forcenvapiCheckBox,    GfxSec); DarkChk(FForm.forcenvapiCheckBox);    FForm.forcenvapiCheckBox.OnChange    := @FForm.TweaksCheckChange;
  ReparentTo(FForm.forcezinkCheckBox,     GfxSec); DarkChk(FForm.forcezinkCheckBox);     FForm.forcezinkCheckBox.OnChange     := @FForm.TweaksCheckChange;
  ReparentTo(FForm.hidenvidiaCheckBox,    GfxSec); DarkChk(FForm.hidenvidiaCheckBox);    FForm.hidenvidiaCheckBox.OnChange    := @FForm.TweaksCheckChange;
  ReparentTo(FForm.wined3dCheckBox,       GfxSec); DarkChk(FForm.wined3dCheckBox);       FForm.wined3dCheckBox.OnChange       := @FForm.TweaksCheckChange;
  ReparentTo(FForm.nofastclearsCheckBox,  GfxSec); DarkChk(FForm.nofastclearsCheckBox);  FForm.nofastclearsCheckBox.OnChange  := @FForm.TweaksCheckChange;

  // ── Advanced Tweaks card ──
  AdvCard := TPanel.Create(FForm);
  AdvCard.Parent     := FForm.tweaksTabSheet;
  AdvCard.BevelOuter := bvNone;
  AdvCard.Caption    := '';
  AdvCard.Color      := BG;
  AdvCard.OnPaint    := @FForm.PerfCardPaint;
  AdvCard.SetBounds(4, 221, FForm.tweaksTabSheet.ClientWidth - 8, 210);
  AdvCard.Anchors    := [akLeft, akTop, akRight];
  MakeBar(AdvCard);
  MakeLbl(AdvCard, 'Advanced Tweaks');

  HalfW   := (AdvCard.Width - 12) div 2;
  PerfSec := MakeSec(AdvCard, 'Performance', 4,             HDR + GAP, HalfW, 210 - HDR - GAP - 4);
  FForm.FCustomSec := MakeSec(AdvCard, 'Custom',   4 + HalfW + 4, HDR + GAP,
                         AdvCard.Width - HalfW - 16, 184 - HDR - GAP - 4);

  // Performance controls → PerfSec
  ReparentTo(FForm.gamemodeCheckBox,      PerfSec); DarkChk(FForm.gamemodeCheckBox);      FForm.gamemodeCheckBox.OnChange      := @FForm.TweaksCheckChange;
  FForm.gamemodeCheckBox.Left := 10;
  FForm.gamemodeCheckBox.Top  := 128;
  ReparentTo(FForm.gameperfCheckBox,       PerfSec); DarkChk(FForm.gameperfCheckBox);       FForm.gameperfCheckBox.OnChange       := @FForm.TweaksCheckChange;
  ReparentTo(FForm.largeaddressCheckBox,  PerfSec); DarkChk(FForm.largeaddressCheckBox);  FForm.largeaddressCheckBox.OnChange  := @FForm.TweaksCheckChange;
  ReparentTo(FForm.wow64CheckBox,         PerfSec); DarkChk(FForm.wow64CheckBox);          FForm.wow64CheckBox.OnChange         := @FForm.TweaksCheckChange;
  ReparentTo(FForm.stagememCheckBox,      PerfSec); DarkChk(FForm.stagememCheckBox);       FForm.stagememCheckBox.OnChange      := @FForm.TweaksCheckChange;
  ReparentTo(FForm.disablentsyncCheckBox, PerfSec); DarkChk(FForm.disablentsyncCheckBox);  FForm.disablentsyncCheckBox.OnChange := @FForm.TweaksCheckChange;
  ReparentTo(FForm.heapdelayCheckBox,     PerfSec); DarkChk(FForm.heapdelayCheckBox);      FForm.heapdelayCheckBox.OnChange     := @FForm.TweaksCheckChange;

  // Hide old cards — grid will replace them
  BasicCard.Visible := False;
  AdvCard.Visible   := False;
  FForm.FCustomSec.Visible := False;

  // ── MD3-style custom tweaks list ──
  InitTweaksMD3;
end;

procedure TTweaksMD3Helper.SaveTweaksConfig;
var
  LaunchCommand: string;
  ConfigPath: string;
  Ini: TIniFile;
  i: Integer;
  HasTweaks: Boolean;
  DSpirvVal: string;
  DMangoCfgVal: string;
  CustomLine: string;
  CustomKey, CustomVal: string;
  ArgStr, DummyDesc: string;
  p: Integer;
  FileLines: TStringList;
  Modified: Boolean;
  WrappersActive, WrappersCatalog, PreLaunchActive, PreLaunchCatalog, PostLaunchActive, PostLaunchCatalog: TStringList;
begin
  FForm.EnsureActiveGameProfilePromoted;
  WrappersActive := TStringList.Create;
  WrappersCatalog := TStringList.Create;
  PreLaunchActive := TStringList.Create;
  PreLaunchCatalog := TStringList.Create;
  PostLaunchActive := TStringList.Create;
  PostLaunchCatalog := TStringList.Create;
  try
  // Check if any tweaks are active
  HasTweaks := FForm.GetGeneralCheckBox(0).Checked or FForm.GetGeneralCheckBox(1).Checked or
               FForm.GetGeneralCheckBox(2).Checked or FForm.GetGeneralCheckBox(3).Checked or
               FForm.GetGeneralCheckBox(4).Checked or FForm.GetGeneralCheckBox(5).Checked or
               FForm.GetGraphicsCheckBox(0).Checked or FForm.GetGraphicsCheckBox(1).Checked or
               FForm.GetGraphicsCheckBox(2).Checked or FForm.GetGraphicsCheckBox(3).Checked or
               FForm.GetGraphicsCheckBox(4).Checked or
               FForm.nofastclearsCheckBox.Checked or
               FForm.GetPerformanceCheckBox(0).Checked or FForm.GetPerformanceCheckBox(1).Checked or
               FForm.GetPerformanceCheckBox(2).Checked or FForm.GetPerformanceCheckBox(3).Checked or
               FForm.GetPerformanceCheckBox(4).Checked or FForm.GetPerformanceCheckBox(5).Checked or
               FForm.GetPerformanceCheckBox(6).Checked or
               FForm.FAntilagCheckBox.Checked or
               ((not IsTweakRowHidden(FForm, FForm.FLowLatencyCheckBox)) and FForm.FLowLatencyCheckBox.Checked) or
               ((not IsTweakRowHidden(FForm, FForm.FLowLatencyReflexCheckBox)) and FForm.FLowLatencyReflexCheckBox.Checked) or
               ((not IsTweakRowHidden(FForm, FForm.FLowLatencySpoofNvidiaCheckBox)) and FForm.FLowLatencySpoofNvidiaCheckBox.Checked) or
               ((not IsTweakRowHidden(FForm, FForm.FLowLatencyHideAmdGpuCheckBox)) and FForm.FLowLatencyHideAmdGpuCheckBox.Checked) or
               FForm.FProtonVkd3dLowLatencyCheckBox.Checked or
               FForm.FProtonLocalShaderCacheCheckBox.Checked or
               FForm.FProtonDiscordBridgeCheckBox.Checked or
               FForm.FProtonZludaCheckBox.Checked or
               FForm.FProtonSonyWinDevNamesCheckBox.Checked or
               FForm.FProtonSteamInputXboxCheckBox.Checked or
               FForm.FProtonSonyAutoXInputCheckBox.Checked or
               FForm.FProtonSonyHidrawXInputCheckBox.Checked or
               FForm.FProtonDualSenseNonEvCheckBox.Checked or
               FForm.FProtonSpatialSoundCheckBox.Checked or
               FForm.FProtonVistaFileDialogCheckBox.Checked or
               FForm.FProtonNgxUpdaterCheckBox.Checked or
               FForm.FProtonDualSenseSpeakerCheckBox.Checked or
               FForm.FProtonVkd3dDescHeapCheckBox.Checked or
               FForm.FFSR4UpgradeCheckBox.Checked or
               FForm.FDLSSUpgradeCheckBox.Checked or
               FForm.FXeSSUpgradeCheckBox.Checked or
               FForm.FReEngineRTCheckBox.Checked or
               (Assigned(FForm.FTweaksGrid) and (FForm.FTweaksGrid.RowCount > 1 + TWEAK_ROW_COUNT));

  // Determine the bgmod.conf path
  ConfigPath := FForm.GetGameConfigDir(FForm.FActiveGameName) + 'bgmod.conf';

  ForceDirectories(ExtractFilePath(ConfigPath));
  Ini := TIniFile.Create(ConfigPath);
  try
    // 1. Write Config section
    if (not Assigned(FForm.FTweaksMasterToggle)) or FForm.FTweaksMasterToggle.Checked then
      Ini.WriteString('Config', 'GOVERLAY_TWEAKS', '1')
    else
      Ini.WriteString('Config', 'GOVERLAY_TWEAKS', '0');
    if FForm.GetPerformanceCheckBox(0).Checked then
      Ini.WriteString('Config', 'gamemode', '1')
    else
      Ini.WriteString('Config', 'gamemode', '0');

    if FForm.FReEngineRTCheckBox.Checked then
      Ini.WriteString('Config', 'winedetectionenable', '0')
    else
      Ini.WriteString('Config', 'winedetectionenable', '1');

    // 2. Erase Env section but preserve active tools envvars
    DSpirvVal := Ini.ReadString('Env', 'DXIL_SPIRV_CONFIG', '');
    DMangoCfgVal := Ini.ReadString('Env', 'MANGOHUD_CONFIGFILE', '');
    Ini.EraseSection('Env');
    if (Ini.ReadString('Config', 'GOVERLAY_OPTISCALER', '0') = '1') and (DSpirvVal <> '') then
      Ini.WriteString('Env', 'DXIL_SPIRV_CONFIG', DSpirvVal);
    if (Ini.ReadString('Config', 'GOVERLAY_MANGOHUD', '0') = '1') and (DMangoCfgVal <> '') then
      Ini.WriteString('Env', 'MANGOHUD_CONFIGFILE', DMangoCfgVal);

    // 3. Write active tweaks to Env
    if FForm.GetGeneralCheckBox(0).Checked then
      Ini.WriteString('Env', 'SteamDeck', '1');

    if FForm.GetGeneralCheckBox(1).Checked then
    begin
      Ini.WriteString('Env', 'PROTON_ENABLE_HDR', '1');
      Ini.WriteString('Env', 'ENABLE_HDR_WSI', '1');
      Ini.WriteString('Env', 'DXVK_HDR', '1');
    end;

    if FForm.GetGeneralCheckBox(2).Checked then
      Ini.WriteString('Env', 'PROTON_ENABLE_WAYLAND', '1');

    if FForm.GetGeneralCheckBox(3).Checked then
      Ini.WriteString('Env', 'PROTON_LOG', '1');

    if FForm.GetGeneralCheckBox(4).Checked then
      Ini.WriteString('Env', 'PROTON_USE_SDL', '1');

    if FForm.GetGeneralCheckBox(5).Checked then
      Ini.WriteString('Env', 'OBS_VKCAPTURE', '1');

    if FForm.GetGraphicsCheckBox(0).Checked then
      Ini.WriteString('Env', 'RADV_PERFTEST', 'rt,emulate_rt');

    if FForm.GetGraphicsCheckBox(1).Checked then
      Ini.WriteString('Env', 'PROTON_HIDE_NVIDIA_GPU', '1');

    if FForm.GetGraphicsCheckBox(2).Checked then
      Ini.WriteString('Env', 'PROTON_ENABLE_NVAPI', '1');

    if FForm.GetGraphicsCheckBox(3).Checked then
      Ini.WriteString('Env', 'PROTON_USE_WINED3D', '1');

    if FForm.GetGraphicsCheckBox(4).Checked then
    begin
      Ini.WriteString('Env', 'MESA_LOADER_DRIVER_OVERRIDE', 'zink');
      if IsNvidiaModuleLoaded then
        Ini.WriteString('Env', '__GLX_VENDOR_LIBRARY_NAME', 'mesa');
    end;

    if FForm.nofastclearsCheckBox.Checked then
      Ini.WriteString('Env', 'RADV_DEBUG', 'nofastclears');

    if FForm.FFSR4UpgradeCheckBox.Checked then
      Ini.WriteString('Env', 'PROTON_FSR4_UPGRADE', '1');

    if FForm.FDLSSUpgradeCheckBox.Checked then
      Ini.WriteString('Env', 'PROTON_DLSS_UPGRADE', '1');

    if FForm.FXeSSUpgradeCheckBox.Checked then
      Ini.WriteString('Env', 'PROTON_XESS_UPGRADE', '1');

    if FForm.GetPerformanceCheckBox(1).Checked then
      Ini.WriteString('Env', 'game-performance', '1');

    if FForm.GetPerformanceCheckBox(2).Checked then
      Ini.WriteString('Env', 'PROTON_USE_WOW64', '1');

    if FForm.GetPerformanceCheckBox(3).Checked then
      Ini.WriteString('Env', 'PROTON_FORCE_LARGE_ADDRESS_AWARE', '1');

    if FForm.GetPerformanceCheckBox(4).Checked then
      Ini.WriteString('Env', 'STAGING_SHARED_MEMORY', '1');

    if FForm.GetPerformanceCheckBox(5).Checked then
      Ini.WriteString('Env', 'PROTON_NO_NTSYNC', '1');

    if FForm.GetPerformanceCheckBox(6).Checked then
      Ini.WriteString('Env', 'PROTON_HEAP_DELAY_FREE', '1');

    if FForm.FAntilagCheckBox.Checked then
      Ini.WriteString('Env', 'ENABLE_LAYER_MESA_ANTI_LAG', '1');

    if (not IsTweakRowHidden(FForm, FForm.FLowLatencyCheckBox)) and FForm.FLowLatencyCheckBox.Checked then
      Ini.WriteString('Env', 'LOW_LATENCY_LAYER', '1');

    if (not IsTweakRowHidden(FForm, FForm.FLowLatencyReflexCheckBox)) and FForm.FLowLatencyReflexCheckBox.Checked then
      Ini.WriteString('Env', 'LOW_LATENCY_LAYER_REFLEX', '1');

    if (not IsTweakRowHidden(FForm, FForm.FLowLatencySpoofNvidiaCheckBox)) and FForm.FLowLatencySpoofNvidiaCheckBox.Checked then
      Ini.WriteString('Env', 'LOW_LATENCY_LAYER_SPOOF_NVIDIA', '1');

    if (not IsTweakRowHidden(FForm, FForm.FLowLatencyHideAmdGpuCheckBox)) and FForm.FLowLatencyHideAmdGpuCheckBox.Checked then
      Ini.WriteString('Env', 'DXVK_CONFIG', 'dxgi.customDeviceDescription=10de:2204,dxgi.hideAmdGpu=True');

    if FForm.FProtonVkd3dLowLatencyCheckBox.Checked then
    begin
      Ini.WriteString('Env', 'PROTON_VKD3D_LOWLATENCY', '1');
      Ini.WriteString('Env', 'PROTON_DXVK_LOWLATENCY', '1');
    end;

    if FForm.FProtonLocalShaderCacheCheckBox.Checked then
      Ini.WriteString('Env', 'PROTON_LOCAL_SHADER_CACHE', '1');

    if FForm.FProtonDiscordBridgeCheckBox.Checked then
      Ini.WriteString('Env', 'PROTON_DISCORD_BRIDGE', '1');

    if FForm.FProtonVkd3dHeapCheckBox.Checked then
      Ini.WriteString('Env', 'VKD3D_CONFIG', 'descriptor_heap');

    if FForm.FNvidiaDlssRROverrideCheckBox.Checked then
      Ini.WriteString('Env', 'NGX_DLSS_RR_OVERRIDE', 'on');

    if FForm.FVkd3dRtasSizeMultCheckBox.Checked then
    begin
      if FForm.FVkd3dRtasSizeMultValue <> '' then
        Ini.WriteString('Env', 'VKD3D_RTAS_SIZE_MULT', FForm.FVkd3dRtasSizeMultValue)
      else
        Ini.WriteString('Env', 'VKD3D_RTAS_SIZE_MULT', '8');
    end;

    if FForm.FProtonZludaCheckBox.Checked then
      Ini.WriteString('Env', 'PROTON_ZLUDA', '1');

    if FForm.FProtonSonyWinDevNamesCheckBox.Checked then
      Ini.WriteString('Env', 'PROTON_SONY_WINDOWS_DEVICE_NAMES', '1');

    if FForm.FProtonSteamInputXboxCheckBox.Checked then
      Ini.WriteString('Env', 'PROTON_STEAM_INPUT_XBOX_PROMPTS', '1');

    if FForm.FProtonSonyAutoXInputCheckBox.Checked then
      Ini.WriteString('Env', 'PROTON_SONY_AUTO_XINPUT', '0');

    if FForm.FProtonSonyHidrawXInputCheckBox.Checked then
      Ini.WriteString('Env', 'PROTON_SONY_HIDRAW_XINPUT', '1');

    if FForm.FProtonDualSenseNonEvCheckBox.Checked then
      Ini.WriteString('Env', 'PROTON_DUALSENSE_HAPTICS_PREFER_NON_EVENT', '1');

    if FForm.FProtonSpatialSoundCheckBox.Checked then
      Ini.WriteString('Env', 'PROTON_SPATIAL_SOUND', '1');

    if FForm.FProtonVistaFileDialogCheckBox.Checked then
      Ini.WriteString('Env', 'PROTON_USE_VISTA_FILE_DIALOG', '1');

    if FForm.FProtonNgxUpdaterCheckBox.Checked then
      Ini.WriteString('Env', 'PROTON_ENABLE_NGX_UPDATER', '1');

    if FForm.FProtonDualSenseSpeakerCheckBox.Checked then
      Ini.WriteString('Env', 'PROTON_DUALSENSE_SPEAKER', '0');

    if FForm.FProtonVkd3dDescHeapCheckBox.Checked then
      Ini.WriteString('Env', 'PROTON_VKD3D_DESCRIPTOR_HEAP', '1');

    // 4. Custom environment variables and launch arguments from grid
    if Assigned(FForm.FTweaksGrid) then
    begin
      if FForm.FActiveGameName = '' then
      begin
        Ini.EraseSection('CustomVariables');
        Ini.EraseSection('CustomArguments');
      end;
      Ini.EraseSection('Args');

      for i := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
      begin
        if FForm.FTweaksGrid.Cells[1, i] = TweakCategoryName(TWEAK_CAT_ARGS) then
        begin
          ArgStr := Trim(FForm.FTweaksGrid.Cells[2, i]);
          if ArgStr <> '' then
          begin
            if FForm.FTweaksGrid.Cells[0, i] = '1' then
              Ini.WriteString('Args', ArgStr, '1');

            if (FForm.FActiveGameName = '') and not FindPredefinedArg(ArgStr, DummyDesc) then
              Ini.WriteString('CustomArguments', ArgStr, '1');
          end;
        end
        else if FForm.FTweaksGrid.Cells[1, i] = TweakCategoryName(TWEAK_CAT_WRAPPERS) then
        begin
          ArgStr := Trim(FForm.FTweaksGrid.Cells[2, i]);
          if ArgStr <> '' then
          begin
            if FForm.FTweaksGrid.Cells[0, i] = '1' then
              WrappersActive.Add(ArgStr + '=1');
            if (FForm.FActiveGameName = '') and not FindPredefinedWrapper(ArgStr, DummyDesc) then
              WrappersCatalog.Add(ArgStr + '=1');
          end;
        end
        else if FForm.FTweaksGrid.Cells[1, i] = TweakCategoryName(TWEAK_CAT_PRELAUNCH) then
        begin
          ArgStr := Trim(FForm.FTweaksGrid.Cells[2, i]);
          if ArgStr <> '' then
          begin
            if FForm.FTweaksGrid.Cells[0, i] = '1' then
              PreLaunchActive.Add(ArgStr + '=1');
            if FForm.FActiveGameName = '' then
              PreLaunchCatalog.Add(ArgStr + '=1');
          end;
        end
        else if FForm.FTweaksGrid.Cells[1, i] = TweakCategoryName(TWEAK_CAT_POSTLAUNCH) then
        begin
          ArgStr := Trim(FForm.FTweaksGrid.Cells[2, i]);
          if ArgStr <> '' then
          begin
            if FForm.FTweaksGrid.Cells[0, i] = '1' then
              PostLaunchActive.Add(ArgStr + '=1');
            if FForm.FActiveGameName = '' then
              PostLaunchCatalog.Add(ArgStr + '=1');
          end;
        end
        else if FForm.FTweaksGrid.Cells[1, i] = TweakCategoryName(TWEAK_CAT_CUSTOM) then
        begin
          CustomLine := Trim(FForm.FTweaksGrid.Cells[2, i]);
          if CustomLine <> '' then
          begin
            ParseTweakLine(CustomLine, CustomKey, CustomVal);
            if CustomKey <> '' then
            begin
              if FForm.FTweaksGrid.Cells[0, i] = '1' then
                Ini.WriteString('Env', CustomKey, CustomVal);

              if FForm.FActiveGameName = '' then
                Ini.WriteString('CustomVariables', CustomKey, CustomVal);
            end;
          end;
        end;
      end;
    end;

    // Refresh grid to reflect saved state
    FForm.SyncTweaksGridFromCheckBoxes;

    // Show notification
    // SendNotification('Tweaks', 'Configuration saved', GetIconFile);

  finally
    Ini.Free;
  end;

  // Write raw ordered sections after Ini.Free so embedded '=' and exact order are preserved
  WriteRawConfigSection(ConfigPath, 'PreLaunch', PreLaunchActive);
  WriteRawConfigSection(ConfigPath, 'Wrappers', WrappersActive);
  WriteRawConfigSection(ConfigPath, 'PostLaunch', PostLaunchActive);
  if FForm.FActiveGameName = '' then
  begin
    WriteRawConfigSection(ConfigPath, 'CustomPreLaunch', PreLaunchCatalog);
    WriteRawConfigSection(ConfigPath, 'CustomWrappers', WrappersCatalog);
    WriteRawConfigSection(ConfigPath, 'CustomPostLaunch', PostLaunchCatalog);
  end;

  // Post-process bgmod.conf [Env] section only to ensure legacy 'game-performance' is standalone (keep [Wrappers] intact)
  if FileExists(ConfigPath) then
  begin
    FileLines := TStringList.Create;
    try
      FileLines.LoadFromFile(ConfigPath);
      Modified := False;
      DummyDesc := '';
      for i := 0 to FileLines.Count - 1 do
      begin
        ArgStr := Trim(FileLines[i]);
        if (Length(ArgStr) >= 2) and (ArgStr[1] = '[') and (ArgStr[Length(ArgStr)] = ']') then
        begin
          DummyDesc := Trim(Copy(ArgStr, 2, Length(ArgStr) - 2));
          Continue;
        end;
        if SameText(DummyDesc, 'Env') and
           ((ArgStr = 'game-performance=1') or (Pos('game-performance=', ArgStr) = 1)) then
        begin
          FileLines[i] := 'game-performance';
          Modified := True;
        end;
      end;
      if Modified then
        FileLines.SaveToFile(ConfigPath);
    finally
      FileLines.Free;
    end;
  end;

  FForm.notificationLabel.Visible := False;
  FForm.FLaunchCommand := FForm.GetLaunchCommand;
  FForm.commandPaintBox.Invalidate;
  finally
    WrappersActive.Free;
    WrappersCatalog.Free;
    PreLaunchActive.Free;
    PreLaunchCatalog.Free;
    PostLaunchActive.Free;
    PostLaunchCatalog.Free;
  end;
end;

procedure TTweaksMD3Helper.LoadTweaksFromFGMod;
var
  ConfigPath, GlobalConfigPath: string;
  Ini, GlobalIni: TIniFile;
  EnvList, CustomVarList, GlobalCustomList: TStringList;
  ArgsList, CustomArgList, GlobalCustomArgList: TStringList;
  i, Row, p: Integer;
  Key, Val, MatchVal, DummyDesc: string;

  procedure LoadOrderedCommandCategory(ACategory: Integer; const AActiveSec, ACatalogSec: string;
                                       const ATargetPath, AGlobalPath: string);
  var
    ActiveRaw, CatalogRaw, GlobalActiveRaw, AddedCmds: TStringList;
    idx, GridRow: Integer;
    Cmd, Desc: string;
    Enabled, DummyEn: Boolean;

    function AlreadyAdded(const ACmd: string): Boolean;
    var
      j: Integer;
    begin
      Result := False;
      for j := 0 to AddedCmds.Count - 1 do
        if SameText(AddedCmds[j], ACmd) then
          Exit(True);
    end;

    function FindPredefForCat(const ACmd: string; out ADesc: string): Boolean;
    begin
      if ACategory = TWEAK_CAT_WRAPPERS then
        Result := FindPredefinedWrapper(ACmd, ADesc)
      else
      begin
        ADesc := '';
        Result := False;
      end;
    end;

  begin
    ActiveRaw := TStringList.Create;
    CatalogRaw := TStringList.Create;
    GlobalActiveRaw := TStringList.Create;
    AddedCmds := TStringList.Create;
    try
      if FileExists(ATargetPath) then
        ReadRawConfigSection(ATargetPath, AActiveSec, ActiveRaw);

      if FForm.FActiveGameName = '' then
      begin
        if FileExists(ATargetPath) then
          ReadRawConfigSection(ATargetPath, ACatalogSec, CatalogRaw);
      end
      else if (AGlobalPath <> '') and FileExists(AGlobalPath) then
      begin
        ReadRawConfigSection(AGlobalPath, ACatalogSec, CatalogRaw);
        ReadRawConfigSection(AGlobalPath, AActiveSec, GlobalActiveRaw);
        for idx := 0 to GlobalActiveRaw.Count - 1 do
        begin
          ParseToggleCommandLine(GlobalActiveRaw[idx], Cmd, DummyEn);
          if (Cmd <> '') and
             (not FindPredefForCat(Cmd, Desc)) and
             (not FindCommandInRawList(CatalogRaw, Cmd, DummyEn)) then
            CatalogRaw.Add(Cmd + '=1');
        end;
      end;

      // 1. Active entries in exact saved order
      for idx := 0 to ActiveRaw.Count - 1 do
      begin
        ParseToggleCommandLine(ActiveRaw[idx], Cmd, Enabled);
        if (Cmd = '') or AlreadyAdded(Cmd) then Continue;
        GridRow := FForm.FTweaksGrid.RowCount;
        FForm.FTweaksGrid.RowCount := GridRow + 1;
        if Enabled then
          FForm.FTweaksGrid.Cells[0, GridRow] := '1'
        else
          FForm.FTweaksGrid.Cells[0, GridRow] := '0';
        FForm.FTweaksGrid.Cells[1, GridRow] := TweakCategoryName(ACategory);
        FForm.FTweaksGrid.Cells[2, GridRow] := Cmd;
        if FindPredefForCat(Cmd, Desc) then
          FForm.FTweaksGrid.Cells[3, GridRow] := Desc
        else if (FForm.FActiveGameName = '') or FindCommandInRawList(CatalogRaw, Cmd, DummyEn) then
          FForm.FTweaksGrid.Cells[3, GridRow] := 'Global'
        else
          FForm.FTweaksGrid.Cells[3, GridRow] := 'Local';
        AddedCmds.Add(Cmd);
      end;

      // 2. Remaining predefined entries (always visible)
      if ACategory = TWEAK_CAT_WRAPPERS then
      begin
        for idx := 0 to PREDEFINED_WRAPPER_COUNT - 1 do
        begin
          Cmd := PREDEFINED_WRAPPERS[idx].Arg;
          if AlreadyAdded(Cmd) then Continue;
          GridRow := FForm.FTweaksGrid.RowCount;
          FForm.FTweaksGrid.RowCount := GridRow + 1;
          FForm.FTweaksGrid.Cells[0, GridRow] := '0';
          FForm.FTweaksGrid.Cells[1, GridRow] := TweakCategoryName(ACategory);
          FForm.FTweaksGrid.Cells[2, GridRow] := Cmd;
          FForm.FTweaksGrid.Cells[3, GridRow] := PREDEFINED_WRAPPERS[idx].Description;
          AddedCmds.Add(Cmd);
        end;
      end;

      // 3. Remaining catalog entries (disabled by default in current profile)
      for idx := 0 to CatalogRaw.Count - 1 do
      begin
        ParseToggleCommandLine(CatalogRaw[idx], Cmd, DummyEn);
        if (Cmd = '') or AlreadyAdded(Cmd) then Continue;
        if FindPredefForCat(Cmd, Desc) then Continue;
        GridRow := FForm.FTweaksGrid.RowCount;
        FForm.FTweaksGrid.RowCount := GridRow + 1;
        FForm.FTweaksGrid.Cells[0, GridRow] := '0';
        FForm.FTweaksGrid.Cells[1, GridRow] := TweakCategoryName(ACategory);
        FForm.FTweaksGrid.Cells[2, GridRow] := Cmd;
        FForm.FTweaksGrid.Cells[3, GridRow] := 'Global';
        AddedCmds.Add(Cmd);
      end;
    finally
      AddedCmds.Free;
      GlobalActiveRaw.Free;
      CatalogRaw.Free;
      ActiveRaw.Free;
    end;
  end;

  procedure MigrateLegacyPerfWrappers(const ATargetPath: string);
  var
    EnvRaw: TStringList;
    idx, GridRow: Integer;
    LegacyGamemode, LegacyGamePerf: Boolean;
    LineTrim: string;

    procedure EnableWrapperInGrid(const ACmd: string);
    var
      r: Integer;
    begin
      for r := 1 + TWEAK_ROW_COUNT to FForm.FTweaksGrid.RowCount - 1 do
      begin
        if (FForm.FTweaksGrid.Cells[1, r] = TweakCategoryName(TWEAK_CAT_WRAPPERS)) and
           SameText(FForm.FTweaksGrid.Cells[2, r], ACmd) then
        begin
          FForm.FTweaksGrid.Cells[0, r] := '1';
          Exit;
        end;
      end;
    end;

  begin
    LegacyGamemode := FForm.GetPerformanceCheckBox(0).Checked;
    LegacyGamePerf := FForm.GetPerformanceCheckBox(1).Checked;
    if (not LegacyGamePerf) and FileExists(ATargetPath) then
    begin
      EnvRaw := TStringList.Create;
      try
        ReadRawConfigSection(ATargetPath, 'Env', EnvRaw);
        for idx := 0 to EnvRaw.Count - 1 do
        begin
          LineTrim := Trim(EnvRaw[idx]);
          if SameText(LineTrim, 'game-performance') or SameText(LineTrim, 'game-performance=1') then
          begin
            LegacyGamePerf := True;
            Break;
          end;
        end;
      finally
        EnvRaw.Free;
      end;
    end;

    // Clear legacy EnvVars checkboxes so subsequent saves persist cleanly in [Wrappers]
    FForm.GetPerformanceCheckBox(0).Checked := False;
    FForm.GetPerformanceCheckBox(1).Checked := False;

    if LegacyGamemode then
      EnableWrapperInGrid('gamemoderun');
    if LegacyGamePerf then
      EnableWrapperInGrid('game-performance');
  end;

  procedure ProcessPredefinedEnv(AIni: TIniFile; AEnvList: TStringList);
  var
    idx: Integer;
    K, V: string;
  begin
    // Load gamemode state from Config
    FForm.GetPerformanceCheckBox(0).Checked := AIni.ReadString('Config', 'gamemode', '0') = '1';

    // Load winedetectionenable state from Config
    FForm.FReEngineRTCheckBox.Checked := AIni.ReadString('Config', 'winedetectionenable', '1') = '0';

    for idx := 0 to AEnvList.Count - 1 do
    begin
      K := AEnvList.Names[idx];
      V := AEnvList.ValueFromIndex[idx];

      if SameText(K, 'SteamDeck') then
        FForm.GetGeneralCheckBox(0).Checked := V = '1'
      else if SameText(K, 'PROTON_ENABLE_HDR') then
        FForm.GetGeneralCheckBox(1).Checked := V = '1'
      else if SameText(K, 'PROTON_ENABLE_WAYLAND') then
        FForm.GetGeneralCheckBox(2).Checked := V = '1'
      else if SameText(K, 'PROTON_LOG') then
        FForm.GetGeneralCheckBox(3).Checked := V = '1'
      else if SameText(K, 'PROTON_USE_SDL') then
        FForm.GetGeneralCheckBox(4).Checked := V = '1'
      else if SameText(K, 'OBS_VKCAPTURE') then
        FForm.GetGeneralCheckBox(5).Checked := V = '1'
      else if SameText(K, 'RADV_PERFTEST') and (Pos('rt', V) > 0) then
        FForm.GetGraphicsCheckBox(0).Checked := True
      else if SameText(K, 'PROTON_HIDE_NVIDIA_GPU') then
        FForm.GetGraphicsCheckBox(1).Checked := V = '1'
      else if SameText(K, 'PROTON_ENABLE_NVAPI') then
        FForm.GetGraphicsCheckBox(2).Checked := V = '1'
      else if SameText(K, 'PROTON_USE_WINED3D') then
        FForm.GetGraphicsCheckBox(3).Checked := V = '1'
      else if SameText(K, 'MESA_LOADER_DRIVER_OVERRIDE') and SameText(V, 'zink') then
        FForm.GetGraphicsCheckBox(4).Checked := True
      else if SameText(K, 'PROTON_FSR4_UPGRADE') then
        FForm.FFSR4UpgradeCheckBox.Checked := V = '1'
      else if SameText(K, 'PROTON_DLSS_UPGRADE') then
        FForm.FDLSSUpgradeCheckBox.Checked := V = '1'
      else if SameText(K, 'PROTON_XESS_UPGRADE') then
        FForm.FXeSSUpgradeCheckBox.Checked := V = '1'
      else if SameText(K, 'game-performance') or SameText(K, 'game_performance') or
              SameText(Trim(AEnvList[idx]), 'game-performance') or SameText(Trim(AEnvList[idx]), 'game-performance=1') then
        FForm.GetPerformanceCheckBox(1).Checked := True
      else if SameText(K, 'PROTON_USE_WOW64') then
        FForm.GetPerformanceCheckBox(2).Checked := V = '1'
      else if SameText(K, 'PROTON_FORCE_LARGE_ADDRESS_AWARE') then
        FForm.GetPerformanceCheckBox(3).Checked := V = '1'
      else if SameText(K, 'STAGING_SHARED_MEMORY') then
        FForm.GetPerformanceCheckBox(4).Checked := V = '1'
      else if SameText(K, 'PROTON_NO_NTSYNC') then
        FForm.GetPerformanceCheckBox(5).Checked := V = '1'
      else if SameText(K, 'PROTON_HEAP_DELAY_FREE') then
        FForm.GetPerformanceCheckBox(6).Checked := V = '1'
      else if SameText(K, 'ENABLE_LAYER_MESA_ANTI_LAG') then
        FForm.FAntilagCheckBox.Checked := V = '1'
      else if SameText(K, 'RADV_DEBUG') and SameText(V, 'nofastclears') then
        FForm.nofastclearsCheckBox.Checked := True
      else if SameText(K, 'LOW_LATENCY_LAYER') then
        FForm.FLowLatencyCheckBox.Checked := (not IsTweakRowHidden(FForm, FForm.FLowLatencyCheckBox)) and (V = '1')
      else if SameText(K, 'LOW_LATENCY_LAYER_REFLEX') then
        FForm.FLowLatencyReflexCheckBox.Checked := (not IsTweakRowHidden(FForm, FForm.FLowLatencyReflexCheckBox)) and (V = '1')
      else if SameText(K, 'LOW_LATENCY_LAYER_SPOOF_NVIDIA') then
        FForm.FLowLatencySpoofNvidiaCheckBox.Checked := (not IsTweakRowHidden(FForm, FForm.FLowLatencySpoofNvidiaCheckBox)) and (V = '1')
      else if SameText(K, 'DXVK_CONFIG') and (Pos('hideAmdGpu', V) > 0) then
        FForm.FLowLatencyHideAmdGpuCheckBox.Checked := not IsTweakRowHidden(FForm, FForm.FLowLatencyHideAmdGpuCheckBox)
      else if SameText(K, 'PROTON_VKD3D_LOWLATENCY') or SameText(K, 'PROTON_DXVK_LOWLATENCY') then
      begin
        if V = '1' then
          FForm.FProtonVkd3dLowLatencyCheckBox.Checked := True;
      end
      else if SameText(K, 'PROTON_LOCAL_SHADER_CACHE') then
        FForm.FProtonLocalShaderCacheCheckBox.Checked := V = '1'
      else if SameText(K, 'PROTON_DISCORD_BRIDGE') then
        FForm.FProtonDiscordBridgeCheckBox.Checked := V = '1'
      else if (SameText(K, 'VKD3D_CONFIG') and (Pos('descriptor_heap', V) > 0)) or
              (SameText(K, 'PROTON_VKD3D_HEAP') and (V = '1')) then
      begin
        FForm.FProtonVkd3dHeapCheckBox.Checked := True;
      end
      else if SameText(K, 'NGX_DLSS_RR_OVERRIDE') and (SameText(V, 'on') or (V = '1')) then
        FForm.FNvidiaDlssRROverrideCheckBox.Checked := True
      else if SameText(K, 'VKD3D_RTAS_SIZE_MULT') and (V <> '') then
      begin
        FForm.FVkd3dRtasSizeMultValue := V;
        FForm.FVkd3dRtasSizeMultCheckBox.Checked := True;
      end
      else if SameText(K, 'PROTON_ZLUDA') then
        FForm.FProtonZludaCheckBox.Checked := V = '1'
      else if SameText(K, 'PROTON_SONY_WINDOWS_DEVICE_NAMES') then
        FForm.FProtonSonyWinDevNamesCheckBox.Checked := V = '1'
      else if SameText(K, 'PROTON_STEAM_INPUT_XBOX_PROMPTS') then
        FForm.FProtonSteamInputXboxCheckBox.Checked := V = '1'
      else if SameText(K, 'PROTON_SONY_AUTO_XINPUT') then
        FForm.FProtonSonyAutoXInputCheckBox.Checked := V = '0'
      else if SameText(K, 'PROTON_SONY_HIDRAW_XINPUT') then
        FForm.FProtonSonyHidrawXInputCheckBox.Checked := V = '1'
      else if SameText(K, 'PROTON_DUALSENSE_HAPTICS_PREFER_NON_EVENT') then
        FForm.FProtonDualSenseNonEvCheckBox.Checked := V = '1'
      else if SameText(K, 'PROTON_SPATIAL_SOUND') then
        FForm.FProtonSpatialSoundCheckBox.Checked := V = '1'
      else if SameText(K, 'PROTON_USE_VISTA_FILE_DIALOG') then
        FForm.FProtonVistaFileDialogCheckBox.Checked := V = '1'
      else if SameText(K, 'PROTON_ENABLE_NGX_UPDATER') then
        FForm.FProtonNgxUpdaterCheckBox.Checked := V = '1'
      else if SameText(K, 'PROTON_DUALSENSE_SPEAKER') then
        FForm.FProtonDualSenseSpeakerCheckBox.Checked := V = '0'
      else if SameText(K, 'PROTON_VKD3D_DESCRIPTOR_HEAP') then
        FForm.FProtonVkd3dDescHeapCheckBox.Checked := V = '1';
    end;
  end;

begin
  // Reset all tweaks checkboxes first
  FForm.GetGeneralCheckBox(0).Checked := False;
  FForm.GetGeneralCheckBox(1).Checked := False;
  FForm.GetGeneralCheckBox(2).Checked := False;
  FForm.GetGeneralCheckBox(3).Checked := False;
  FForm.GetGeneralCheckBox(4).Checked := False;
  FForm.GetGeneralCheckBox(5).Checked := False;

  // Reset graphicsCheckGroup checkboxes
  FForm.GetGraphicsCheckBox(0).Checked := False;
  FForm.GetGraphicsCheckBox(1).Checked := False;
  FForm.GetGraphicsCheckBox(2).Checked := False;
  FForm.GetGraphicsCheckBox(3).Checked := False;
  FForm.GetGraphicsCheckBox(4).Checked := False;

  // Reset performanceCheckGroup checkboxes
  FForm.GetPerformanceCheckBox(0).Checked := False;
  FForm.GetPerformanceCheckBox(1).Checked := False;
  FForm.GetPerformanceCheckBox(2).Checked := False;
  FForm.GetPerformanceCheckBox(3).Checked := False;
  FForm.GetPerformanceCheckBox(4).Checked := False;
  FForm.GetPerformanceCheckBox(5).Checked := False;
  FForm.GetPerformanceCheckBox(6).Checked := False;
  FForm.FAntilagCheckBox.Checked := False;
  FForm.FFSR4UpgradeCheckBox.Checked := False;
  FForm.FDLSSUpgradeCheckBox.Checked := False;
  FForm.FXeSSUpgradeCheckBox.Checked := False;
  FForm.FReEngineRTCheckBox.Checked := False;
  FForm.FLowLatencyCheckBox.Checked := False;
  FForm.FLowLatencyReflexCheckBox.Checked := False;
  FForm.FLowLatencySpoofNvidiaCheckBox.Checked := False;
  FForm.FLowLatencyHideAmdGpuCheckBox.Checked := False;
  FForm.FProtonVkd3dLowLatencyCheckBox.Checked := False;
  FForm.FProtonLocalShaderCacheCheckBox.Checked := False;
  FForm.FProtonDiscordBridgeCheckBox.Checked := False;
  FForm.FProtonVkd3dHeapCheckBox.Checked := False;
  FForm.FNvidiaDlssRROverrideCheckBox.Checked := False;
  FForm.FVkd3dRtasSizeMultCheckBox.Checked := False;
  FForm.FVkd3dRtasSizeMultValue := '8';
  FForm.FProtonZludaCheckBox.Checked := False;
  FForm.FProtonSonyWinDevNamesCheckBox.Checked := False;
  FForm.FProtonSteamInputXboxCheckBox.Checked := False;
  FForm.FProtonSonyAutoXInputCheckBox.Checked := False;
  FForm.FProtonSonyHidrawXInputCheckBox.Checked := False;
  FForm.FProtonDualSenseNonEvCheckBox.Checked := False;
  FForm.FProtonSpatialSoundCheckBox.Checked := False;
  FForm.FProtonVistaFileDialogCheckBox.Checked := False;
  FForm.FProtonNgxUpdaterCheckBox.Checked := False;
  FForm.FProtonDualSenseSpeakerCheckBox.Checked := False;
  FForm.FProtonVkd3dDescHeapCheckBox.Checked := False;

  // Reset custom env list
  FForm.customenvEdit.Text := '';
  if Assigned(FForm.FCustomListBox) then
    FForm.FCustomListBox.Items.Clear;

  // Reset grid to predefined rows only (discard previous custom rows)
  if Assigned(FForm.FTweaksGrid) then
    FForm.FTweaksGrid.RowCount := 1 + TWEAK_ROW_COUNT;

  if FForm.FActiveGameName = '' then
  begin
    // ==========================================
    // GLOBAL MODE LOADING
    // ==========================================
    ConfigPath := FForm.GetGameConfigDir('') + 'bgmod.conf';
    Ini := nil;
    EnvList := TStringList.Create;
    CustomVarList := TStringList.Create;
    ArgsList := TStringList.Create;
    CustomArgList := TStringList.Create;
    try
      if FileExists(ConfigPath) then
      begin
        Ini := TIniFile.Create(ConfigPath);
        Ini.ReadSectionValues('Env', EnvList);
        ProcessPredefinedEnv(Ini, EnvList);
        Ini.ReadSectionValues('CustomVariables', CustomVarList);
        Ini.ReadSectionValues('Args', ArgsList);
        Ini.ReadSectionValues('CustomArguments', CustomArgList);
      end;

      // 1. Predefined launch arguments
      for p := 0 to PREDEFINED_ARG_COUNT - 1 do
      begin
        Row := FForm.FTweaksGrid.RowCount;
        FForm.FTweaksGrid.RowCount := Row + 1;
        if FindArgInList(ArgsList, PREDEFINED_ARGS[p].Arg) then
          FForm.FTweaksGrid.Cells[0, Row] := '1'
        else
          FForm.FTweaksGrid.Cells[0, Row] := '0';
        FForm.FTweaksGrid.Cells[1, Row] := TweakCategoryName(TWEAK_CAT_ARGS);
        FForm.FTweaksGrid.Cells[2, Row] := PREDEFINED_ARGS[p].Arg;
        FForm.FTweaksGrid.Cells[3, Row] := PREDEFINED_ARGS[p].Description;
      end;

      // 2. Custom environment variables from [CustomVariables]
      for i := 0 to CustomVarList.Count - 1 do
      begin
        ParseTweakLine(CustomVarList[i], Key, Val);
        if Key <> '' then
        begin
          Row := FForm.FTweaksGrid.RowCount;
          FForm.FTweaksGrid.RowCount := Row + 1;
          if FindTweakInList(EnvList, Key, MatchVal) and (MatchVal = Val) then
          begin
            FForm.FTweaksGrid.Cells[0, Row] := '1';
            if Assigned(FForm.FCustomListBox) then
              FForm.FCustomListBox.Items.Add(FormatTweakLine(Key, Val));
          end
          else
            FForm.FTweaksGrid.Cells[0, Row] := '0';

          FForm.FTweaksGrid.Cells[1, Row] := TweakCategoryName(TWEAK_CAT_CUSTOM);
          FForm.FTweaksGrid.Cells[2, Row] := FormatTweakLine(Key, Val);
          FForm.FTweaksGrid.Cells[3, Row] := 'Global';
        end;
      end;

      // Backward compatibility: Any non-predefined custom variable in [Env] not in [CustomVariables]
      for i := 0 to EnvList.Count - 1 do
      begin
        ParseTweakLine(EnvList[i], Key, Val);
        if (Key <> '') and not IsPredefinedTweakKey(Key) and not FindTweakInList(CustomVarList, Key, MatchVal) then
        begin
          Row := FForm.FTweaksGrid.RowCount;
          FForm.FTweaksGrid.RowCount := Row + 1;
          FForm.FTweaksGrid.Cells[0, Row] := '1';
          FForm.FTweaksGrid.Cells[1, Row] := TweakCategoryName(TWEAK_CAT_CUSTOM);
          FForm.FTweaksGrid.Cells[2, Row] := FormatTweakLine(Key, Val);
          FForm.FTweaksGrid.Cells[3, Row] := 'Global';
          if Assigned(FForm.FCustomListBox) then
            FForm.FCustomListBox.Items.Add(FormatTweakLine(Key, Val));
        end;
      end;

      // 3. Custom launch arguments from [CustomArguments]
      for i := 0 to CustomArgList.Count - 1 do
      begin
        ParseArgLine(CustomArgList[i], Key, Val);
        if (Key <> '') and not FindPredefinedArg(Key, DummyDesc) then
        begin
          Row := FForm.FTweaksGrid.RowCount;
          FForm.FTweaksGrid.RowCount := Row + 1;
          if FindArgInList(ArgsList, Key) then
            FForm.FTweaksGrid.Cells[0, Row] := '1'
          else
            FForm.FTweaksGrid.Cells[0, Row] := '0';

          FForm.FTweaksGrid.Cells[1, Row] := TweakCategoryName(TWEAK_CAT_ARGS);
          FForm.FTweaksGrid.Cells[2, Row] := Key;
          FForm.FTweaksGrid.Cells[3, Row] := 'Global';
        end;
      end;

      // Backward compatibility: Any non-predefined argument in [Args] not in [CustomArguments]
      for i := 0 to ArgsList.Count - 1 do
      begin
        ParseArgLine(ArgsList[i], Key, Val);
        if (Key <> '') and not FindPredefinedArg(Key, DummyDesc) and not FindArgInList(CustomArgList, Key) then
        begin
          Row := FForm.FTweaksGrid.RowCount;
          FForm.FTweaksGrid.RowCount := Row + 1;
          FForm.FTweaksGrid.Cells[0, Row] := '1';
          FForm.FTweaksGrid.Cells[1, Row] := TweakCategoryName(TWEAK_CAT_ARGS);
          FForm.FTweaksGrid.Cells[2, Row] := Key;
          FForm.FTweaksGrid.Cells[3, Row] := 'Global';
        end;
      end;

      LoadOrderedCommandCategory(TWEAK_CAT_PRELAUNCH, 'PreLaunch', 'CustomPreLaunch', ConfigPath, '');
      LoadOrderedCommandCategory(TWEAK_CAT_WRAPPERS, 'Wrappers', 'CustomWrappers', ConfigPath, '');
      MigrateLegacyPerfWrappers(ConfigPath);
      LoadOrderedCommandCategory(TWEAK_CAT_POSTLAUNCH, 'PostLaunch', 'CustomPostLaunch', ConfigPath, '');

    finally
      CustomArgList.Free;
      ArgsList.Free;
      CustomVarList.Free;
      EnvList.Free;
      if Assigned(Ini) then Ini.Free;
    end;
  end
  else
  begin
    // ==========================================
    // GAME PROFILE MODE LOADING
    // ==========================================
    GlobalConfigPath := FForm.GetGameConfigDir('') + 'bgmod.conf';
    if FForm.IsActiveGameUsingCustomProfile then
      ConfigPath := FForm.GetGameConfigDir(FForm.FActiveGameName) + 'bgmod.conf'
    else
      ConfigPath := GlobalConfigPath;

    // 1. Gather global custom catalogs (variables and arguments)
    GlobalCustomList := TStringList.Create;
    GlobalCustomArgList := TStringList.Create;
    try
      if FileExists(GlobalConfigPath) then
      begin
        GlobalIni := TIniFile.Create(GlobalConfigPath);
        EnvList := TStringList.Create;
        ArgsList := TStringList.Create;
        try
          GlobalIni.ReadSectionValues('CustomVariables', GlobalCustomList);
          GlobalIni.ReadSectionValues('Env', EnvList);
          for i := 0 to EnvList.Count - 1 do
          begin
            ParseTweakLine(EnvList[i], Key, Val);
            if (Key <> '') and not IsPredefinedTweakKey(Key) and not FindTweakInList(GlobalCustomList, Key, MatchVal) then
            begin
              if Val <> '' then
                GlobalCustomList.Add(Key + '=' + Val)
              else
                GlobalCustomList.Add(Key);
            end;
          end;

          GlobalIni.ReadSectionValues('CustomArguments', GlobalCustomArgList);
          GlobalIni.ReadSectionValues('Args', ArgsList);
          for i := 0 to ArgsList.Count - 1 do
          begin
            ParseArgLine(ArgsList[i], Key, Val);
            if (Key <> '') and not FindPredefinedArg(Key, DummyDesc) and not FindArgInList(GlobalCustomArgList, Key) then
              GlobalCustomArgList.Add(Key + '=1');
          end;
        finally
          ArgsList.Free;
          EnvList.Free;
          GlobalIni.Free;
        end;
      end;

      // 2. Load game's config if exists
      EnvList := TStringList.Create;
      ArgsList := TStringList.Create;
      try
        if FileExists(ConfigPath) then
        begin
          Ini := TIniFile.Create(ConfigPath);
          try
            Ini.ReadSectionValues('Env', EnvList);
            ProcessPredefinedEnv(Ini, EnvList);
            Ini.ReadSectionValues('Args', ArgsList);
          finally
            Ini.Free;
          end;
        end;

        // 3. Predefined launch arguments (checked if in game's [Args])
        for p := 0 to PREDEFINED_ARG_COUNT - 1 do
        begin
          Row := FForm.FTweaksGrid.RowCount;
          FForm.FTweaksGrid.RowCount := Row + 1;
          if FindArgInList(ArgsList, PREDEFINED_ARGS[p].Arg) then
            FForm.FTweaksGrid.Cells[0, Row] := '1'
          else
            FForm.FTweaksGrid.Cells[0, Row] := '0';
          FForm.FTweaksGrid.Cells[1, Row] := TweakCategoryName(TWEAK_CAT_ARGS);
          FForm.FTweaksGrid.Cells[2, Row] := PREDEFINED_ARGS[p].Arg;
          FForm.FTweaksGrid.Cells[3, Row] := PREDEFINED_ARGS[p].Description;
        end;

        // 4. Populate global custom variables into grid
        for i := 0 to GlobalCustomList.Count - 1 do
        begin
          ParseTweakLine(GlobalCustomList[i], Key, Val);
          if Key <> '' then
          begin
            Row := FForm.FTweaksGrid.RowCount;
            FForm.FTweaksGrid.RowCount := Row + 1;
            if FindTweakInList(EnvList, Key, MatchVal) and (MatchVal = Val) then
            begin
              FForm.FTweaksGrid.Cells[0, Row] := '1';
              if Assigned(FForm.FCustomListBox) then
                FForm.FCustomListBox.Items.Add(FormatTweakLine(Key, Val));
            end
            else
              FForm.FTweaksGrid.Cells[0, Row] := '0';

            FForm.FTweaksGrid.Cells[1, Row] := TweakCategoryName(TWEAK_CAT_CUSTOM);
            FForm.FTweaksGrid.Cells[2, Row] := FormatTweakLine(Key, Val);
            FForm.FTweaksGrid.Cells[3, Row] := 'Global';
          end;
        end;

        // 5. Populate any game-specific local custom variables into grid
        for i := 0 to EnvList.Count - 1 do
        begin
          ParseTweakLine(EnvList[i], Key, Val);
          if (Key <> '') and not IsPredefinedTweakKey(Key) and
             not (FindTweakInList(GlobalCustomList, Key, MatchVal) and (MatchVal = Val)) then
          begin
            Row := FForm.FTweaksGrid.RowCount;
            FForm.FTweaksGrid.RowCount := Row + 1;
            FForm.FTweaksGrid.Cells[0, Row] := '1';
            FForm.FTweaksGrid.Cells[1, Row] := TweakCategoryName(TWEAK_CAT_CUSTOM);
            FForm.FTweaksGrid.Cells[2, Row] := FormatTweakLine(Key, Val);
            FForm.FTweaksGrid.Cells[3, Row] := 'Local';
            if Assigned(FForm.FCustomListBox) then
              FForm.FCustomListBox.Items.Add(FormatTweakLine(Key, Val));
          end;
        end;

        // 6. Populate global custom arguments into grid (checked if in game's [Args], default '0')
        for i := 0 to GlobalCustomArgList.Count - 1 do
        begin
          ParseArgLine(GlobalCustomArgList[i], Key, Val);
          if (Key <> '') and not FindPredefinedArg(Key, DummyDesc) then
          begin
            Row := FForm.FTweaksGrid.RowCount;
            FForm.FTweaksGrid.RowCount := Row + 1;
            if FindArgInList(ArgsList, Key) then
              FForm.FTweaksGrid.Cells[0, Row] := '1'
            else
              FForm.FTweaksGrid.Cells[0, Row] := '0';

            FForm.FTweaksGrid.Cells[1, Row] := TweakCategoryName(TWEAK_CAT_ARGS);
            FForm.FTweaksGrid.Cells[2, Row] := Key;
            FForm.FTweaksGrid.Cells[3, Row] := 'Global';
          end;
        end;

        // 7. Populate any game-specific local custom arguments into grid
        for i := 0 to ArgsList.Count - 1 do
        begin
          ParseArgLine(ArgsList[i], Key, Val);
          if (Key <> '') and not FindPredefinedArg(Key, DummyDesc) and not FindArgInList(GlobalCustomArgList, Key) then
          begin
            Row := FForm.FTweaksGrid.RowCount;
            FForm.FTweaksGrid.RowCount := Row + 1;
            FForm.FTweaksGrid.Cells[0, Row] := '1';
            FForm.FTweaksGrid.Cells[1, Row] := TweakCategoryName(TWEAK_CAT_ARGS);
            FForm.FTweaksGrid.Cells[2, Row] := Key;
            FForm.FTweaksGrid.Cells[3, Row] := 'Local';
          end;
        end;

        LoadOrderedCommandCategory(TWEAK_CAT_PRELAUNCH, 'PreLaunch', 'CustomPreLaunch', ConfigPath, GlobalConfigPath);
        LoadOrderedCommandCategory(TWEAK_CAT_WRAPPERS, 'Wrappers', 'CustomWrappers', ConfigPath, GlobalConfigPath);
        MigrateLegacyPerfWrappers(ConfigPath);
        LoadOrderedCommandCategory(TWEAK_CAT_POSTLAUNCH, 'PostLaunch', 'CustomPostLaunch', ConfigPath, GlobalConfigPath);

      finally
        ArgsList.Free;
        EnvList.Free;
      end;
    finally
      GlobalCustomArgList.Free;
      GlobalCustomList.Free;
    end;
  end;

  FForm.SyncTweaksGridFromCheckBoxes;
end;

end.
