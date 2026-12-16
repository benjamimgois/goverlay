unit mangohud_next_ui;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  Buttons, ComCtrls, Spin, Math, LCLIntf, LCLType, Process,
  themeunit, constants, configmanager, toggle_switch, mangohud_next_config;

type
  { TMangoHudNextUiHelper }
  TMangoHudNextUiHelper = class(TObject)
  private
    FOwnerForm: TForm;
    FPageControl: TPageControl;
    FConfig: TMangoHudNextConfig;
    FUpdating: Boolean;
    FOnConfigSaved: TNotifyEvent;

    // Tab sheets
    FPresetTab: TTabSheet;
    FVisualTab: TTabSheet;
    FPerfTab: TTabSheet;
    FMetricsTab: TTabSheet;
    FExtrasTab: TTabSheet;
    FYamlTab: TTabSheet;

    // Scroll boxes & card lists for theming
    FScrollBoxes: array[0..5] of TScrollBox;
    FCards: TFPList;
    FTitles: TFPList;
    FSubLabels: TFPList;
    FPresetCards: array[0..4] of TPanel;
    FPresetTitles: array[0..4] of TLabel;
    FPresetDescs: array[0..4] of TLabel;

    // Visual controls
    FPosXSpin, FPosYSpin: TSpinEdit;
    FBgToggle, FTrimBgToggle, FDebugBoxesToggle, FUseIconsToggle, FNoDisplayToggle: TToggleSwitch;
    FPaddingSpin, FColGapSpin, FRowGapSpin, FFontSizeSpin: TSpinEdit;
    FFontEdit: TEdit;
    FOutputCombo: TComboBox;
    FGpuColorEdit, FCpuColorEdit, FVramColorEdit, FRamColorEdit, FEngineColorEdit: TEdit;
    FToggleHudBtn: TBitBtn;

    // Performance controls
    FFpsLimitSpin: TFloatSpinEdit;
    FEngineNameToggle, FVkDriverToggle, FFpsToggle, FFrametimeToggle: TToggleSwitch;
    FFrametimeMinMaxToggle, FFrametimeGraphToggle, FRefreshFpsToggle: TToggleSwitch;
    FAppFpsToggle, FHudFpsToggle, FFrameCountToggle, FHdrToggle, FAntiLagToggle, FResToggle: TToggleSwitch;

    // Metrics controls
    FGpuIdxSpin: TSpinEdit;
    FGpuNameToggle, FGpuLoadToggle, FGpuTempToggle, FGpuJuncToggle: TToggleSwitch;
    FGpuClockToggle, FGpuPowerToggle, FGpuPowerLimToggle, FGpuVoltToggle, FGpuFanToggle: TToggleSwitch;
    FVramUsedToggle, FVramTotalToggle, FGttUsedToggle, FVramClockToggle, FVramTempToggle: TToggleSwitch;
    FProcGpuLoadToggle, FProcVramToggle: TToggleSwitch;
    FCpuLoadToggle, FCpuMaxLoadToggle, FCpuFreqToggle, FCpuTempToggle: TToggleSwitch;
    FCpuPowerToggle, FCpuUncoreToggle, FCpuPerCoreToggle: TToggleSwitch;
    FCpuSensorEdit: TEdit;
    FRamUsedToggle, FRamTotalToggle, FSwapUsedToggle, FRamTempToggle: TToggleSwitch;

    // Extras controls
    FOsNameToggle, FKernelToggle, FSessionToggle, FArchToggle, FClientExeToggle: TToggleSwitch;
    FCpuNameToggle, FCpuGovToggle, FPowerProfToggle, FWineVerToggle, FWineSyncToggle: TToggleSwitch;
    FGameModeToggle, FVkBasaltToggle, FMediaToggle, FRememberFocusToggle: TToggleSwitch;
    FExecLabelEdit, FExecCmdEdit: TEdit;
    FBlacklistMemo: TMemo;

    // YAML tab controls
    FCustomYamlToggle: TToggleSwitch;
    FYamlStatusLabel: TLabel;
    FYamlMemo: TMemo;
    FApplyYamlBtn, FResetYamlBtn, FOpenYamlBtn: TBitBtn;

    function CreateTab(const ACaption: string; AIdx: Integer): TTabSheet;
    function CreateCard(AParent: TWinControl; const ATitle: string; ATop, AHeight: Integer): TPanel;
    function CreateToggleRow(AParent: TWinControl; const ACaption: string; ALeft, ATop, AWidth: Integer;
      out ALbl: TLabel): TToggleSwitch;
    function CreateLabeledEdit(AParent: TWinControl; const ACaption: string; ALeft, ATop, AWidth: Integer;
      out ALbl: TLabel): TEdit;
    function CreateLabeledSpin(AParent: TWinControl; const ACaption: string; ALeft, ATop, AMin, AMax: Integer;
      out ALbl: TLabel): TSpinEdit;

    procedure BuildPresetsTab;
    procedure BuildVisualTab;
    procedure BuildPerformanceTab;
    procedure BuildMetricsTab;
    procedure BuildExtrasTab;
    procedure BuildYamlTab;

    procedure PresetCardClick(Sender: TObject);
    procedure ControlChanged(Sender: TObject);
    procedure ToggleHudLiveClick(Sender: TObject);
    procedure CustomYamlToggleChanged(Sender: TObject);
    procedure ApplyYamlBtnClick(Sender: TObject);
    procedure ResetYamlBtnClick(Sender: TObject);
    procedure OpenYamlBtnClick(Sender: TObject);

    procedure SyncControlsFromConfig;
    procedure SyncConfigFromControls;
    procedure UpdatePresetCardStyles;
    procedure UpdateYamlTabState;
  public
    constructor Create(AOwnerForm: TForm; APageControl: TPageControl);
    destructor Destroy; override;

    procedure LoadConfig;
    procedure SaveConfig;
    procedure ApplyTheme;
    procedure Reflow(AContentW, AContentH: Integer);
    procedure RefreshYamlPreview;
    procedure SelectPreset(APreset: TMangoHudNextPreset);
    procedure SetCustomYamlMode(AEnabled: Boolean);
    function OwnsTabSheet(ATab: TTabSheet): Boolean;

    property PresetTabSheet: TTabSheet read FPresetTab;
    property VisualTabSheet: TTabSheet read FVisualTab;
    property PerformanceTabSheet: TTabSheet read FPerfTab;
    property MetricsTabSheet: TTabSheet read FMetricsTab;
    property ExtrasTabSheet: TTabSheet read FExtrasTab;
    property YamlTabSheet: TTabSheet read FYamlTab;
    property Config: TMangoHudNextConfig read FConfig;
    property YamlMemo: TMemo read FYamlMemo;
    property CustomYamlToggle: TToggleSwitch read FCustomYamlToggle;
    property OnConfigSaved: TNotifyEvent read FOnConfigSaved write FOnConfigSaved;
  end;

implementation

uses
  apputils, systemdetector;

{ TMangoHudNextUiHelper }

constructor TMangoHudNextUiHelper.Create(AOwnerForm: TForm; APageControl: TPageControl);
begin
  inherited Create;
  FOwnerForm := AOwnerForm;
  FPageControl := APageControl;
  FConfig := TMangoHudNextConfig.Create;
  FUpdating := False;
  FCards := TFPList.Create;
  FTitles := TFPList.Create;
  FSubLabels := TFPList.Create;

  FPresetTab  := CreateTab('Presets', 0);
  FVisualTab  := CreateTab('Visual', 1);
  FPerfTab    := CreateTab('Performance', 2);
  FMetricsTab := CreateTab('Metrics', 3);
  FExtrasTab  := CreateTab('Extras', 4);
  FYamlTab    := CreateTab('YAML', 5);

  BuildPresetsTab;
  BuildVisualTab;
  BuildPerformanceTab;
  BuildMetricsTab;
  BuildExtrasTab;
  BuildYamlTab;

  LoadConfig;
  ApplyTheme;
end;

destructor TMangoHudNextUiHelper.Destroy;
begin
  FConfig.Free;
  FCards.Free;
  FTitles.Free;
  FSubLabels.Free;
  inherited Destroy;
end;

function TMangoHudNextUiHelper.CreateTab(const ACaption: string; AIdx: Integer): TTabSheet;
var
  SB: TScrollBox;
begin
  Result := TTabSheet.Create(FPageControl);
  Result.PageControl := FPageControl;
  Result.Caption := ACaption;
  Result.TabVisible := False;

  SB := TScrollBox.Create(Result);
  SB.Parent := Result;
  SB.Align := alClient;
  SB.BorderStyle := bsNone;
  SB.HorzScrollBar.Visible := False;
  SB.VertScrollBar.Tracking := True;
  FScrollBoxes[AIdx] := SB;
end;

function TMangoHudNextUiHelper.CreateCard(AParent: TWinControl; const ATitle: string; ATop, AHeight: Integer): TPanel;
var
  TitleLbl: TLabel;
begin
  Result := TPanel.Create(AParent);
  Result.Parent := AParent;
  Result.SetBounds(16, ATop, 740, AHeight);
  Result.Anchors := [akLeft, akTop, akRight];
  Result.BevelOuter := bvNone;
  Result.BorderStyle := bsSingle;
  Result.Tag := 9999;
  FCards.Add(Result);

  if ATitle <> '' then
  begin
    TitleLbl := TLabel.Create(Result);
    TitleLbl.Parent := Result;
    TitleLbl.Caption := ATitle;
    TitleLbl.Font.Style := [fsBold];
    TitleLbl.Font.Size := 10;
    TitleLbl.SetBounds(16, 12, 400, 22);
    FTitles.Add(TitleLbl);
  end;
end;

function TMangoHudNextUiHelper.CreateToggleRow(AParent: TWinControl; const ACaption: string;
  ALeft, ATop, AWidth: Integer; out ALbl: TLabel): TToggleSwitch;
begin
  Result := TToggleSwitch.Create(AParent);
  Result.Parent := AParent;
  Result.SetBounds(ALeft, ATop, 40, 20);
  Result.OnChange := @ControlChanged;

  ALbl := TLabel.Create(AParent);
  ALbl.Parent := AParent;
  ALbl.Caption := ACaption;
  ALbl.SetBounds(ALeft + 50, ATop + 1, Max(80, AWidth - 54), 20);
  FSubLabels.Add(ALbl);
end;

function TMangoHudNextUiHelper.CreateLabeledEdit(AParent: TWinControl; const ACaption: string;
  ALeft, ATop, AWidth: Integer; out ALbl: TLabel): TEdit;
begin
  ALbl := TLabel.Create(AParent);
  ALbl.Parent := AParent;
  ALbl.Caption := ACaption;
  ALbl.SetBounds(ALeft, ATop, AWidth, 18);
  FSubLabels.Add(ALbl);

  Result := TEdit.Create(AParent);
  Result.Parent := AParent;
  Result.SetBounds(ALeft, ATop + 20, AWidth, 26);
  Result.OnEditingDone := @ControlChanged;
end;

function TMangoHudNextUiHelper.CreateLabeledSpin(AParent: TWinControl; const ACaption: string;
  ALeft, ATop, AMin, AMax: Integer; out ALbl: TLabel): TSpinEdit;
begin
  ALbl := TLabel.Create(AParent);
  ALbl.Parent := AParent;
  ALbl.Caption := ACaption;
  ALbl.SetBounds(ALeft, ATop, 140, 18);
  FSubLabels.Add(ALbl);

  Result := TSpinEdit.Create(AParent);
  Result.Parent := AParent;
  Result.SetBounds(ALeft, ATop + 20, 110, 26);
  Result.MinValue := AMin;
  Result.MaxValue := AMax;
  Result.OnChange := @ControlChanged;
end;

procedure TMangoHudNextUiHelper.BuildPresetsTab;
const
  NAMES: array[0..4] of string = (
    'Default',
    'FPS Only',
    'Minimal Horizontal',
    'Detailed',
    'Multi-Window'
  );
  DESCS: array[0..4] of string = (
    'Matches upstream MangoHud Next default layout (GPU, CPU, VRAM, RAM, FPS & graph).',
    'Compact overlay showing Engine, FPS and Frametime only.',
    'Single horizontal bar across the top with GPU, CPU and FPS separated cleanly.',
    'Full telemetry: GPU sensors, VRAM, CPU, RAM/Swap, HDR, Anti-Lag, Wine & GameMode.',
    'Two independent HUD windows: performance/graph at top and hardware stats below.'
  );
var
  i, Col, Row: Integer;
  Card: TPanel;
  Hdr, Desc: TLabel;
begin
  for i := 0 to 4 do
  begin
    Col := i mod 2;
    Row := i div 2;
    Card := TPanel.Create(FScrollBoxes[0]);
    Card.Parent := FScrollBoxes[0];
    Card.SetBounds(16 + Col * 376, 16 + Row * 124, 360, 108);
    Card.BevelOuter := bvNone;
    Card.BorderStyle := bsSingle;
    Card.Cursor := crHandPoint;
    Card.Tag := i;
    Card.OnClick := @PresetCardClick;

    Hdr := TLabel.Create(Card);
    Hdr.Parent := Card;
    Hdr.Caption := NAMES[i];
    Hdr.Font.Style := [fsBold];
    Hdr.Font.Size := 11;
    Hdr.SetBounds(16, 14, 328, 22);
    Hdr.Tag := i;
    Hdr.OnClick := @PresetCardClick;

    Desc := TLabel.Create(Card);
    Desc.Parent := Card;
    Desc.Caption := DESCS[i];
    Desc.WordWrap := True;
    Desc.SetBounds(16, 42, 328, 52);
    Desc.Tag := i;
    Desc.OnClick := @PresetCardClick;

    FPresetCards[i] := Card;
    FPresetTitles[i] := Hdr;
    FPresetDescs[i] := Desc;
  end;
end;

procedure TMangoHudNextUiHelper.BuildVisualTab;
var
  C1, C2: TPanel;
  Lbl: TLabel;
begin
  C1 := CreateCard(FScrollBoxes[1], 'Window & Table Layout', 16, 228);
  FPosXSpin := CreateLabeledSpin(C1, 'Position X (px)', 16, 44, 0, 7680, Lbl);
  FPosYSpin := CreateLabeledSpin(C1, 'Position Y (px)', 152, 44, 0, 4320, Lbl);
  FPaddingSpin := CreateLabeledSpin(C1, 'Cell Padding', 288, 44, 0, 64, Lbl);
  FColGapSpin := CreateLabeledSpin(C1, 'Column Gap', 424, 44, 0, 64, Lbl);
  FRowGapSpin := CreateLabeledSpin(C1, 'Row Gap', 560, 44, -16, 64, Lbl);

  FBgToggle := CreateToggleRow(C1, 'Window Background', 16, 112, 210, Lbl);
  FTrimBgToggle := CreateToggleRow(C1, 'Trim Row Background', 240, 112, 220, Lbl);
  FDebugBoxesToggle := CreateToggleRow(C1, 'Debug Cell Boxes', 480, 112, 210, Lbl);
  FUseIconsToggle := CreateToggleRow(C1, 'Use Icons for Labels', 16, 148, 210, Lbl);
  FNoDisplayToggle := CreateToggleRow(C1, 'Hide HUD on Start (no_display)', 240, 148, 260, Lbl);

  FToggleHudBtn := TBitBtn.Create(C1);
  FToggleHudBtn.Parent := C1;
  FToggleHudBtn.Caption := 'Toggle HUD Live (D-Bus)';
  FToggleHudBtn.SetBounds(520, 144, 196, 30);
  FToggleHudBtn.OnClick := @ToggleHudLiveClick;

  C2 := CreateCard(FScrollBoxes[1], 'Typography, Output & Colors', 260, 196);
  FFontEdit := CreateLabeledEdit(C2, 'Font (default or path)', 16, 44, 280, Lbl);
  FFontSizeSpin := CreateLabeledSpin(C2, 'Font Size', 316, 44, 8, 96, Lbl);

  Lbl := TLabel.Create(C2);
  Lbl.Parent := C2;
  Lbl.Caption := 'Output Mode';
  Lbl.SetBounds(452, 44, 150, 18);
  FSubLabels.Add(Lbl);
  FOutputCombo := TComboBox.Create(C2);
  FOutputCombo.Parent := C2;
  FOutputCombo.Style := csDropDownList;
  FOutputCombo.Items.Add('app');
  FOutputCombo.Items.Add('layer');
  FOutputCombo.Items.Add('inject');
  FOutputCombo.SetBounds(452, 64, 160, 26);
  FOutputCombo.OnChange := @ControlChanged;

  FGpuColorEdit := CreateLabeledEdit(C2, 'GPU Color (hex)', 16, 112, 124, Lbl);
  FCpuColorEdit := CreateLabeledEdit(C2, 'CPU Color (hex)', 156, 112, 124, Lbl);
  FVramColorEdit := CreateLabeledEdit(C2, 'VRAM Color (hex)', 296, 112, 124, Lbl);
  FRamColorEdit := CreateLabeledEdit(C2, 'RAM Color (hex)', 436, 112, 124, Lbl);
  FEngineColorEdit := CreateLabeledEdit(C2, 'Engine Color (hex)', 576, 112, 124, Lbl);
end;

procedure TMangoHudNextUiHelper.BuildPerformanceTab;
var
  C1: TPanel;
  Lbl: TLabel;
begin
  C1 := CreateCard(FScrollBoxes[2], 'Framerate, Frame Timing & Display', 16, 280);

  Lbl := TLabel.Create(C1);
  Lbl.Parent := C1;
  Lbl.Caption := 'FPS Limit (0 = disabled)';
  Lbl.SetBounds(16, 44, 200, 18);
  FSubLabels.Add(Lbl);

  FFpsLimitSpin := TFloatSpinEdit.Create(C1);
  FFpsLimitSpin.Parent := C1;
  FFpsLimitSpin.SetBounds(16, 64, 140, 26);
  FFpsLimitSpin.MinValue := 0;
  FFpsLimitSpin.MaxValue := 1000;
  FFpsLimitSpin.DecimalPlaces := 1;
  FFpsLimitSpin.OnChange := @ControlChanged;

  FFpsToggle := CreateToggleRow(C1, 'FPS', 16, 112, 200, Lbl);
  FFrametimeToggle := CreateToggleRow(C1, 'Frametime', 250, 112, 200, Lbl);
  FFrametimeMinMaxToggle := CreateToggleRow(C1, 'Frametime Min / Max', 480, 112, 220, Lbl);

  FFrametimeGraphToggle := CreateToggleRow(C1, 'Frametime Graph', 16, 148, 200, Lbl);
  FEngineNameToggle := CreateToggleRow(C1, 'Engine Name', 250, 148, 200, Lbl);
  FVkDriverToggle := CreateToggleRow(C1, 'Vulkan Driver', 480, 148, 220, Lbl);

  FHdrToggle := CreateToggleRow(C1, 'HDR Status', 16, 184, 200, Lbl);
  FAntiLagToggle := CreateToggleRow(C1, 'Anti-Lag / Reflex', 250, 184, 200, Lbl);
  FResToggle := CreateToggleRow(C1, 'Resolution', 480, 184, 220, Lbl);

  FRefreshFpsToggle := CreateToggleRow(C1, 'Refresh FPS', 16, 220, 200, Lbl);
  FAppFpsToggle := CreateToggleRow(C1, 'App FPS', 250, 220, 200, Lbl);
  FHudFpsToggle := CreateToggleRow(C1, 'HUD FPS', 480, 220, 220, Lbl);
  FFrameCountToggle := CreateToggleRow(C1, 'Cumulative Frame Count', 16, 250, 240, Lbl);
end;

procedure TMangoHudNextUiHelper.BuildMetricsTab;
var
  CGpu, CCpu, CRam: TPanel;
  Lbl: TLabel;
begin
  CGpu := CreateCard(FScrollBoxes[3], 'GPU & VRAM Metrics', 16, 286);
  FGpuIdxSpin := CreateLabeledSpin(CGpu, 'GPU Index', 16, 44, 0, 7, Lbl);

  FGpuNameToggle := CreateToggleRow(CGpu, 'GPU Name', 160, 64, 180, Lbl);
  FGpuLoadToggle := CreateToggleRow(CGpu, 'GPU Load', 360, 64, 180, Lbl);
  FGpuTempToggle := CreateToggleRow(CGpu, 'GPU Temp', 540, 64, 180, Lbl);

  FGpuJuncToggle := CreateToggleRow(CGpu, 'Junction Temp', 16, 108, 200, Lbl);
  FGpuClockToggle := CreateToggleRow(CGpu, 'Core Clock', 250, 108, 200, Lbl);
  FGpuPowerToggle := CreateToggleRow(CGpu, 'GPU Power', 480, 108, 200, Lbl);

  FGpuPowerLimToggle := CreateToggleRow(CGpu, 'Power Limit', 16, 142, 200, Lbl);
  FGpuVoltToggle := CreateToggleRow(CGpu, 'GPU Voltage', 250, 142, 200, Lbl);
  FGpuFanToggle := CreateToggleRow(CGpu, 'Fan Speed', 480, 142, 200, Lbl);

  FVramUsedToggle := CreateToggleRow(CGpu, 'VRAM Used', 16, 176, 200, Lbl);
  FVramTotalToggle := CreateToggleRow(CGpu, 'VRAM Total', 250, 176, 200, Lbl);
  FGttUsedToggle := CreateToggleRow(CGpu, 'GTT Used', 480, 176, 200, Lbl);

  FVramClockToggle := CreateToggleRow(CGpu, 'VRAM Clock', 16, 210, 200, Lbl);
  FVramTempToggle := CreateToggleRow(CGpu, 'VRAM Temp', 250, 210, 200, Lbl);
  FProcGpuLoadToggle := CreateToggleRow(CGpu, 'Process GPU Load', 480, 210, 220, Lbl);
  FProcVramToggle := CreateToggleRow(CGpu, 'Process VRAM Used', 16, 244, 220, Lbl);

  CCpu := CreateCard(FScrollBoxes[3], 'CPU Metrics', 318, 174);
  FCpuLoadToggle := CreateToggleRow(CCpu, 'CPU Load', 16, 46, 200, Lbl);
  FCpuMaxLoadToggle := CreateToggleRow(CCpu, 'CPU Max Core Load', 250, 46, 210, Lbl);
  FCpuFreqToggle := CreateToggleRow(CCpu, 'CPU Freq', 480, 46, 200, Lbl);

  FCpuTempToggle := CreateToggleRow(CCpu, 'CPU Temp', 16, 82, 200, Lbl);
  FCpuPowerToggle := CreateToggleRow(CCpu, 'CPU Power', 250, 82, 200, Lbl);
  FCpuUncoreToggle := CreateToggleRow(CCpu, 'Uncore Power', 480, 82, 200, Lbl);

  FCpuPerCoreToggle := CreateToggleRow(CCpu, 'Per-Core Load (0..3)', 16, 118, 220, Lbl);
  FCpuSensorEdit := CreateLabeledEdit(CCpu, 'CPU Sensor Override (e.g. k10temp,temp1_input)', 250, 112, 380, Lbl);

  CRam := CreateCard(FScrollBoxes[3], 'RAM & Swap Metrics', 508, 108);
  FRamUsedToggle := CreateToggleRow(CRam, 'RAM Used', 16, 48, 160, Lbl);
  FRamTotalToggle := CreateToggleRow(CRam, 'RAM Total', 190, 48, 160, Lbl);
  FSwapUsedToggle := CreateToggleRow(CRam, 'Swap Used', 364, 48, 160, Lbl);
  FRamTempToggle := CreateToggleRow(CRam, 'DDR5 RAM Temp', 538, 48, 180, Lbl);
end;

procedure TMangoHudNextUiHelper.BuildExtrasTab;
var
  C1, C2: TPanel;
  Lbl: TLabel;
begin
  C1 := CreateCard(FScrollBoxes[4], 'System, Wine & Shell Metrics', 16, 248);
  FOsNameToggle := CreateToggleRow(C1, 'OS Name', 16, 46, 200, Lbl);
  FKernelToggle := CreateToggleRow(C1, 'Kernel Release', 250, 46, 200, Lbl);
  FSessionToggle := CreateToggleRow(C1, 'Desktop Session', 480, 46, 200, Lbl);

  FArchToggle := CreateToggleRow(C1, 'Client Arch', 16, 82, 200, Lbl);
  FClientExeToggle := CreateToggleRow(C1, 'Client Executable', 250, 82, 200, Lbl);
  FCpuNameToggle := CreateToggleRow(C1, 'CPU Model Name', 480, 82, 200, Lbl);

  FCpuGovToggle := CreateToggleRow(C1, 'CPU Governor', 16, 118, 200, Lbl);
  FPowerProfToggle := CreateToggleRow(C1, 'Power Profile', 250, 118, 200, Lbl);
  FWineVerToggle := CreateToggleRow(C1, 'Wine / Proton Version', 480, 118, 210, Lbl);

  FWineSyncToggle := CreateToggleRow(C1, 'WineSync Method', 16, 154, 200, Lbl);
  FGameModeToggle := CreateToggleRow(C1, 'GameMode Status', 250, 154, 200, Lbl);
  FVkBasaltToggle := CreateToggleRow(C1, 'vkBasalt Status', 480, 154, 200, Lbl);

  FMediaToggle := CreateToggleRow(C1, 'Media Title (playerctl)', 16, 190, 220, Lbl);
  FRememberFocusToggle := CreateToggleRow(C1, 'Remember Focus', 250, 190, 200, Lbl);

  C2 := CreateCard(FScrollBoxes[4], 'Custom Exec Cell & Blacklist', 280, 210);
  FExecLabelEdit := CreateLabeledEdit(C2, 'Custom Exec Label', 16, 44, 180, Lbl);
  FExecCmdEdit := CreateLabeledEdit(C2, 'Custom Exec Shell Command', 212, 44, 490, Lbl);

  Lbl := TLabel.Create(C2);
  Lbl.Parent := C2;
  Lbl.Caption := 'Blacklist (one executable name per line)';
  Lbl.SetBounds(16, 102, 340, 18);
  FSubLabels.Add(Lbl);

  FBlacklistMemo := TMemo.Create(C2);
  FBlacklistMemo.Parent := C2;
  FBlacklistMemo.SetBounds(16, 124, 686, 70);
  FBlacklistMemo.ScrollBars := ssAutoVertical;
  FBlacklistMemo.OnEditingDone := @ControlChanged;
end;

procedure TMangoHudNextUiHelper.BuildYamlTab;
var
  TopCard: TPanel;
  Lbl: TLabel;
begin
  TopCard := CreateCard(FScrollBoxes[5], 'MangoHud.yml (Live Preview & Manual Override)', 16, 480);

  FCustomYamlToggle := CreateToggleRow(TopCard, 'Custom YAML (manual edit mode — GOverlay will not overwrite)', 16, 46, 470, Lbl);
  FCustomYamlToggle.OnChange := @CustomYamlToggleChanged;

  FYamlStatusLabel := TLabel.Create(TopCard);
  FYamlStatusLabel.Parent := TopCard;
  FYamlStatusLabel.SetBounds(16, 76, 680, 18);
  FSubLabels.Add(FYamlStatusLabel);

  FYamlMemo := TMemo.Create(TopCard);
  FYamlMemo.Parent := TopCard;
  FYamlMemo.SetBounds(16, 100, 708, 320);
  FYamlMemo.Anchors := [akLeft, akTop, akRight, akBottom];
  FYamlMemo.Font.Name := 'monospace';
  FYamlMemo.Font.Size := 9;
  FYamlMemo.ScrollBars := ssBoth;
  FYamlMemo.WordWrap := False;

  FApplyYamlBtn := TBitBtn.Create(TopCard);
  FApplyYamlBtn.Parent := TopCard;
  FApplyYamlBtn.Caption := 'Apply YAML';
  FApplyYamlBtn.SetBounds(16, 434, 130, 30);
  FApplyYamlBtn.Anchors := [akLeft, akBottom];
  FApplyYamlBtn.OnClick := @ApplyYamlBtnClick;

  FResetYamlBtn := TBitBtn.Create(TopCard);
  FResetYamlBtn.Parent := TopCard;
  FResetYamlBtn.Caption := 'Reset to Default';
  FResetYamlBtn.SetBounds(158, 434, 150, 30);
  FResetYamlBtn.Anchors := [akLeft, akBottom];
  FResetYamlBtn.OnClick := @ResetYamlBtnClick;

  FOpenYamlBtn := TBitBtn.Create(TopCard);
  FOpenYamlBtn.Parent := TopCard;
  FOpenYamlBtn.Caption := 'Open File';
  FOpenYamlBtn.SetBounds(320, 434, 120, 30);
  FOpenYamlBtn.Anchors := [akLeft, akBottom];
  FOpenYamlBtn.OnClick := @OpenYamlBtnClick;
end;

procedure TMangoHudNextUiHelper.PresetCardClick(Sender: TObject);
var
  Idx: Integer;
begin
  if not (Sender is TControl) then Exit;
  Idx := TControl(Sender).Tag;
  if (Idx < 0) or (Idx > 4) then Exit;
  SelectPreset(TMangoHudNextPreset(Idx));
end;

procedure TMangoHudNextUiHelper.SelectPreset(APreset: TMangoHudNextPreset);
begin
  FConfig.CustomYaml := False;
  FConfig.ApplyPreset(APreset);
  SyncControlsFromConfig;
  SaveConfig;
end;

procedure TMangoHudNextUiHelper.SetCustomYamlMode(AEnabled: Boolean);
begin
  FConfig.CustomYaml := AEnabled;
  FUpdating := True;
  try
    if Assigned(FCustomYamlToggle) then
      FCustomYamlToggle.Checked := AEnabled;
  finally
    FUpdating := False;
  end;
  FConfig.SaveToFile(TConfigManager.GetMangoHudNextStatePath);
  if not AEnabled then
    FConfig.WriteYamlFile(TConfigManager.GetMangoHudNextYamlPath, True);
  UpdateYamlTabState;
  RefreshYamlPreview;
end;

procedure TMangoHudNextUiHelper.ControlChanged(Sender: TObject);
begin
  if FUpdating then Exit;
  SyncConfigFromControls;
  SaveConfig;
end;

procedure TMangoHudNextUiHelper.CustomYamlToggleChanged(Sender: TObject);
begin
  if FUpdating then Exit;
  SetCustomYamlMode(FCustomYamlToggle.Checked);
end;

procedure TMangoHudNextUiHelper.ApplyYamlBtnClick(Sender: TObject);
begin
  if not FConfig.CustomYaml then Exit;
  FConfig.WriteRawYamlFile(TConfigManager.GetMangoHudNextYamlPath, FYamlMemo.Text);
  FConfig.SaveToFile(TConfigManager.GetMangoHudNextStatePath);
  if Assigned(FOnConfigSaved) then
    FOnConfigSaved(Self);
end;

procedure TMangoHudNextUiHelper.ResetYamlBtnClick(Sender: TObject);
begin
  FConfig.SetDefaults;
  SyncControlsFromConfig;
  FConfig.SaveToFile(TConfigManager.GetMangoHudNextStatePath);
  FConfig.WriteYamlFile(TConfigManager.GetMangoHudNextYamlPath, True);
  UpdateYamlTabState;
  RefreshYamlPreview;
  if Assigned(FOnConfigSaved) then
    FOnConfigSaved(Self);
end;

procedure TMangoHudNextUiHelper.OpenYamlBtnClick(Sender: TObject);
var
  YamlPath: string;
begin
  YamlPath := TConfigManager.GetMangoHudNextYamlPath;
  if not FileExists(YamlPath) then
    FConfig.WriteYamlFile(YamlPath, False);
  OpenDocument(YamlPath);
end;

procedure TMangoHudNextUiHelper.ToggleHudLiveClick(Sender: TObject);
var
  Cmd: string;
begin
  if IsCommandAvailable('mangohud-next') then
    Cmd := 'mangohud-next toggle_hud'
  else
    Cmd := 'busctl --user call io.mangohud.socket /io/mangohud/socket io.mangohud.socket1 toggle_hud';
  ExecuteGUICommand(Cmd + ' >/dev/null 2>&1 &');
end;

procedure TMangoHudNextUiHelper.SyncControlsFromConfig;
var
  Idx: Integer;
begin
  FUpdating := True;
  try
    FPosXSpin.Value := FConfig.PositionX;
    FPosYSpin.Value := FConfig.PositionY;
    FPaddingSpin.Value := FConfig.Padding;
    FColGapSpin.Value := FConfig.ColGap;
    FRowGapSpin.Value := FConfig.RowGap;
    FBgToggle.Checked := FConfig.WindowBackground;
    FTrimBgToggle.Checked := FConfig.TrimBackground;
    FDebugBoxesToggle.Checked := FConfig.DebugCellBoxes;
    FUseIconsToggle.Checked := FConfig.UseIcons;
    FNoDisplayToggle.Checked := FConfig.NoDisplay;
    FFontEdit.Text := FConfig.Font;
    FFontSizeSpin.Value := FConfig.FontSize;
    Idx := FOutputCombo.Items.IndexOf(FConfig.OutputMode);
    if Idx < 0 then Idx := 0;
    FOutputCombo.ItemIndex := Idx;
    FGpuColorEdit.Text := FConfig.GpuColor;
    FCpuColorEdit.Text := FConfig.CpuColor;
    FVramColorEdit.Text := FConfig.VramColor;
    FRamColorEdit.Text := FConfig.RamColor;
    FEngineColorEdit.Text := FConfig.EngineColor;

    FFpsLimitSpin.Value := FConfig.FpsLimit;
    FFpsToggle.Checked := FConfig.ShowFps;
    FFrametimeToggle.Checked := FConfig.ShowFrametime;
    FFrametimeMinMaxToggle.Checked := FConfig.ShowFrametimeMinMax;
    FFrametimeGraphToggle.Checked := FConfig.ShowFrametimeGraph;
    FEngineNameToggle.Checked := FConfig.ShowEngineName;
    FVkDriverToggle.Checked := FConfig.ShowVulkanDriver;
    FHdrToggle.Checked := FConfig.ShowHdr;
    FAntiLagToggle.Checked := FConfig.ShowAntiLag;
    FResToggle.Checked := FConfig.ShowResolution;
    FRefreshFpsToggle.Checked := FConfig.ShowRefreshFps;
    FAppFpsToggle.Checked := FConfig.ShowAppFps;
    FHudFpsToggle.Checked := FConfig.ShowHudFps;
    FFrameCountToggle.Checked := FConfig.ShowFrameCount;

    FGpuIdxSpin.Value := FConfig.GpuIndex;
    FGpuNameToggle.Checked := FConfig.ShowGpuName;
    FGpuLoadToggle.Checked := FConfig.ShowGpuLoad;
    FGpuTempToggle.Checked := FConfig.ShowGpuTemp;
    FGpuJuncToggle.Checked := FConfig.ShowGpuJunctionTemp;
    FGpuClockToggle.Checked := FConfig.ShowGpuCoreClock;
    FGpuPowerToggle.Checked := FConfig.ShowGpuPower;
    FGpuPowerLimToggle.Checked := FConfig.ShowGpuPowerLimit;
    FGpuVoltToggle.Checked := FConfig.ShowGpuVoltage;
    FGpuFanToggle.Checked := FConfig.ShowGpuFan;
    FVramUsedToggle.Checked := FConfig.ShowVramUsed;
    FVramTotalToggle.Checked := FConfig.ShowVramTotal;
    FGttUsedToggle.Checked := FConfig.ShowGttUsed;
    FVramClockToggle.Checked := FConfig.ShowVramClock;
    FVramTempToggle.Checked := FConfig.ShowVramTemp;
    FProcGpuLoadToggle.Checked := FConfig.ShowProcessGpuLoad;
    FProcVramToggle.Checked := FConfig.ShowProcessVram;

    FCpuLoadToggle.Checked := FConfig.ShowCpuLoad;
    FCpuMaxLoadToggle.Checked := FConfig.ShowCpuMaxLoad;
    FCpuFreqToggle.Checked := FConfig.ShowCpuFreq;
    FCpuTempToggle.Checked := FConfig.ShowCpuTemp;
    FCpuPowerToggle.Checked := FConfig.ShowCpuPower;
    FCpuUncoreToggle.Checked := FConfig.ShowCpuUncorePower;
    FCpuPerCoreToggle.Checked := FConfig.ShowCpuPerCore;
    FCpuSensorEdit.Text := FConfig.CpuSensor;
    FRamUsedToggle.Checked := FConfig.ShowRamUsed;
    FRamTotalToggle.Checked := FConfig.ShowRamTotal;
    FSwapUsedToggle.Checked := FConfig.ShowSwapUsed;
    FRamTempToggle.Checked := FConfig.ShowRamTemp;

    FOsNameToggle.Checked := FConfig.ShowOsName;
    FKernelToggle.Checked := FConfig.ShowKernel;
    FSessionToggle.Checked := FConfig.ShowDesktopSession;
    FArchToggle.Checked := FConfig.ShowArch;
    FClientExeToggle.Checked := FConfig.ShowClientExe;
    FCpuNameToggle.Checked := FConfig.ShowCpuName;
    FCpuGovToggle.Checked := FConfig.ShowCpuGovernor;
    FPowerProfToggle.Checked := FConfig.ShowPowerProfile;
    FWineVerToggle.Checked := FConfig.ShowWineVersion;
    FWineSyncToggle.Checked := FConfig.ShowWineSync;
    FGameModeToggle.Checked := FConfig.ShowGameMode;
    FVkBasaltToggle.Checked := FConfig.ShowVkBasalt;
    FMediaToggle.Checked := FConfig.ShowMedia;
    FRememberFocusToggle.Checked := FConfig.RememberFocus;
    FExecLabelEdit.Text := FConfig.CustomExecLabel;
    FExecCmdEdit.Text := FConfig.CustomExecCommand;
    FBlacklistMemo.Lines.Assign(FConfig.Blacklist);

    FCustomYamlToggle.Checked := FConfig.CustomYaml;
  finally
    FUpdating := False;
  end;

  UpdatePresetCardStyles;
  UpdateYamlTabState;
  RefreshYamlPreview;
end;

procedure TMangoHudNextUiHelper.SyncConfigFromControls;
var
  i: Integer;
  Line: string;
begin
  FConfig.PositionX := FPosXSpin.Value;
  FConfig.PositionY := FPosYSpin.Value;
  FConfig.Padding := FPaddingSpin.Value;
  FConfig.ColGap := FColGapSpin.Value;
  FConfig.RowGap := FRowGapSpin.Value;
  FConfig.WindowBackground := FBgToggle.Checked;
  FConfig.TrimBackground := FTrimBgToggle.Checked;
  FConfig.DebugCellBoxes := FDebugBoxesToggle.Checked;
  FConfig.UseIcons := FUseIconsToggle.Checked;
  FConfig.NoDisplay := FNoDisplayToggle.Checked;
  FConfig.Font := Trim(FFontEdit.Text);
  if FConfig.Font = '' then FConfig.Font := 'default';
  FConfig.FontSize := FFontSizeSpin.Value;
  if FOutputCombo.ItemIndex >= 0 then
    FConfig.OutputMode := FOutputCombo.Items[FOutputCombo.ItemIndex];
  FConfig.GpuColor := SanitizeHexColor(FGpuColorEdit.Text, FConfig.GpuColor);
  FConfig.CpuColor := SanitizeHexColor(FCpuColorEdit.Text, FConfig.CpuColor);
  FConfig.VramColor := SanitizeHexColor(FVramColorEdit.Text, FConfig.VramColor);
  FConfig.RamColor := SanitizeHexColor(FRamColorEdit.Text, FConfig.RamColor);
  FConfig.EngineColor := SanitizeHexColor(FEngineColorEdit.Text, FConfig.EngineColor);

  FConfig.FpsLimit := FFpsLimitSpin.Value;
  FConfig.ShowFps := FFpsToggle.Checked;
  FConfig.ShowFrametime := FFrametimeToggle.Checked;
  FConfig.ShowFrametimeMinMax := FFrametimeMinMaxToggle.Checked;
  FConfig.ShowFrametimeGraph := FFrametimeGraphToggle.Checked;
  FConfig.ShowEngineName := FEngineNameToggle.Checked;
  FConfig.ShowVulkanDriver := FVkDriverToggle.Checked;
  FConfig.ShowHdr := FHdrToggle.Checked;
  FConfig.ShowAntiLag := FAntiLagToggle.Checked;
  FConfig.ShowResolution := FResToggle.Checked;
  FConfig.ShowRefreshFps := FRefreshFpsToggle.Checked;
  FConfig.ShowAppFps := FAppFpsToggle.Checked;
  FConfig.ShowHudFps := FHudFpsToggle.Checked;
  FConfig.ShowFrameCount := FFrameCountToggle.Checked;

  FConfig.GpuIndex := FGpuIdxSpin.Value;
  FConfig.ShowGpuName := FGpuNameToggle.Checked;
  FConfig.ShowGpuLoad := FGpuLoadToggle.Checked;
  FConfig.ShowGpuTemp := FGpuTempToggle.Checked;
  FConfig.ShowGpuJunctionTemp := FGpuJuncToggle.Checked;
  FConfig.ShowGpuCoreClock := FGpuClockToggle.Checked;
  FConfig.ShowGpuPower := FGpuPowerToggle.Checked;
  FConfig.ShowGpuPowerLimit := FGpuPowerLimToggle.Checked;
  FConfig.ShowGpuVoltage := FGpuVoltToggle.Checked;
  FConfig.ShowGpuFan := FGpuFanToggle.Checked;
  FConfig.ShowVramUsed := FVramUsedToggle.Checked;
  FConfig.ShowVramTotal := FVramTotalToggle.Checked;
  FConfig.ShowGttUsed := FGttUsedToggle.Checked;
  FConfig.ShowVramClock := FVramClockToggle.Checked;
  FConfig.ShowVramTemp := FVramTempToggle.Checked;
  FConfig.ShowProcessGpuLoad := FProcGpuLoadToggle.Checked;
  FConfig.ShowProcessVram := FProcVramToggle.Checked;

  FConfig.ShowCpuLoad := FCpuLoadToggle.Checked;
  FConfig.ShowCpuMaxLoad := FCpuMaxLoadToggle.Checked;
  FConfig.ShowCpuFreq := FCpuFreqToggle.Checked;
  FConfig.ShowCpuTemp := FCpuTempToggle.Checked;
  FConfig.ShowCpuPower := FCpuPowerToggle.Checked;
  FConfig.ShowCpuUncorePower := FCpuUncoreToggle.Checked;
  FConfig.ShowCpuPerCore := FCpuPerCoreToggle.Checked;
  FConfig.CpuSensor := Trim(FCpuSensorEdit.Text);
  FConfig.ShowRamUsed := FRamUsedToggle.Checked;
  FConfig.ShowRamTotal := FRamTotalToggle.Checked;
  FConfig.ShowSwapUsed := FSwapUsedToggle.Checked;
  FConfig.ShowRamTemp := FRamTempToggle.Checked;

  FConfig.ShowOsName := FOsNameToggle.Checked;
  FConfig.ShowKernel := FKernelToggle.Checked;
  FConfig.ShowDesktopSession := FSessionToggle.Checked;
  FConfig.ShowArch := FArchToggle.Checked;
  FConfig.ShowClientExe := FClientExeToggle.Checked;
  FConfig.ShowCpuName := FCpuNameToggle.Checked;
  FConfig.ShowCpuGovernor := FCpuGovToggle.Checked;
  FConfig.ShowPowerProfile := FPowerProfToggle.Checked;
  FConfig.ShowWineVersion := FWineVerToggle.Checked;
  FConfig.ShowWineSync := FWineSyncToggle.Checked;
  FConfig.ShowGameMode := FGameModeToggle.Checked;
  FConfig.ShowVkBasalt := FVkBasaltToggle.Checked;
  FConfig.ShowMedia := FMediaToggle.Checked;
  FConfig.RememberFocus := FRememberFocusToggle.Checked;
  FConfig.CustomExecLabel := Trim(FExecLabelEdit.Text);
  FConfig.CustomExecCommand := Trim(FExecCmdEdit.Text);

  FConfig.Blacklist.Clear;
  for i := 0 to FBlacklistMemo.Lines.Count - 1 do
  begin
    Line := Trim(FBlacklistMemo.Lines[i]);
    if Line <> '' then
      FConfig.Blacklist.Add(Line);
  end;
end;

procedure TMangoHudNextUiHelper.LoadConfig;
begin
  FConfig.LoadFromFile(TConfigManager.GetMangoHudNextStatePath, TConfigManager.GetMangoHudNextYamlPath);
  SyncControlsFromConfig;
end;

procedure TMangoHudNextUiHelper.SaveConfig;
begin
  FConfig.SaveToFile(TConfigManager.GetMangoHudNextStatePath);
  if not FConfig.CustomYaml then
    FConfig.WriteYamlFile(TConfigManager.GetMangoHudNextYamlPath, False);
  RefreshYamlPreview;
  if Assigned(FOnConfigSaved) then
    FOnConfigSaved(Self);
end;

procedure TMangoHudNextUiHelper.RefreshYamlPreview;
var
  YamlPath: string;
begin
  if not Assigned(FYamlMemo) then Exit;
  YamlPath := TConfigManager.GetMangoHudNextYamlPath;
  if FConfig.CustomYaml and FileExists(YamlPath) then
  begin
    try
      FYamlMemo.Lines.LoadFromFile(YamlPath);
    except
      FYamlMemo.Text := FConfig.GenerateYaml;
    end;
  end
  else
    FYamlMemo.Text := FConfig.GenerateYaml;
end;

procedure TMangoHudNextUiHelper.UpdateYamlTabState;
begin
  if not Assigned(FYamlMemo) then Exit;
  FYamlMemo.ReadOnly := not FConfig.CustomYaml;
  if Assigned(FApplyYamlBtn) then
    FApplyYamlBtn.Enabled := FConfig.CustomYaml;
  if Assigned(FYamlStatusLabel) then
  begin
    if FConfig.CustomYaml then
      FYamlStatusLabel.Caption := 'Manual mode active: edit MangoHud.yml below and click Apply YAML.'
    else
      FYamlStatusLabel.Caption := 'Managed mode: MangoHud.yml is compiled automatically from the UI tabs.';
  end;
end;

procedure TMangoHudNextUiHelper.UpdatePresetCardStyles;
var
  i: Integer;
  IsLight, IsActive: Boolean;
  CardBg, ActiveBg, TitleCol, DescCol: TColor;
begin
  IsLight := (CurrentTheme = tmLight);
  if IsLight then
  begin
    CardBg := clWhite;
    ActiveBg := RGBToColor(224, 242, 254);
    TitleCol := RGBToColor(26, 34, 51);
    DescCol := RGBToColor(90, 102, 122);
  end
  else
  begin
    CardBg := RGBToColor(30, 36, 54);
    ActiveBg := RGBToColor(20, 62, 82);
    TitleCol := RGBToColor(235, 242, 255);
    DescCol := RGBToColor(168, 178, 200);
  end;

  for i := 0 to 4 do
  begin
    if not Assigned(FPresetCards[i]) then Continue;
    IsActive := (Ord(FConfig.ActivePreset) = i) and (not FConfig.CustomYaml);
    if IsActive then
      FPresetCards[i].Color := ActiveBg
    else
      FPresetCards[i].Color := CardBg;
    if Assigned(FPresetTitles[i]) then FPresetTitles[i].Font.Color := TitleCol;
    if Assigned(FPresetDescs[i]) then FPresetDescs[i].Font.Color := DescCol;
  end;
end;

procedure TMangoHudNextUiHelper.ApplyTheme;
var
  IsLight: Boolean;
  PageBg, CardBg, TitleCol, SubCol, InputBg, InputFg: TColor;
  i: Integer;
  P: TPanel;
  L: TLabel;
begin
  IsLight := (CurrentTheme = tmLight);
  if IsLight then
  begin
    PageBg := RGBToColor(245, 246, 248);
    CardBg := clWhite;
    TitleCol := RGBToColor(26, 34, 51);
    SubCol := RGBToColor(60, 72, 92);
    InputBg := clWhite;
    InputFg := RGBToColor(26, 34, 51);
  end
  else
  begin
    PageBg := RGBToColor(22, 26, 40);
    CardBg := RGBToColor(30, 36, 54);
    TitleCol := RGBToColor(235, 242, 255);
    SubCol := RGBToColor(196, 206, 224);
    InputBg := RGBToColor(20, 24, 38);
    InputFg := RGBToColor(232, 238, 250);
  end;

  for i := 0 to 5 do
    if Assigned(FScrollBoxes[i]) then
      FScrollBoxes[i].Color := PageBg;

  for i := 0 to FCards.Count - 1 do
  begin
    P := TPanel(FCards[i]);
    if Assigned(P) then
      P.Color := CardBg;
  end;
  for i := 0 to FTitles.Count - 1 do
  begin
    L := TLabel(FTitles[i]);
    if Assigned(L) then
      L.Font.Color := TitleCol;
  end;
  for i := 0 to FSubLabels.Count - 1 do
  begin
    L := TLabel(FSubLabels[i]);
    if Assigned(L) then
      L.Font.Color := SubCol;
  end;

  if Assigned(FYamlMemo) then
  begin
    FYamlMemo.Color := InputBg;
    FYamlMemo.Font.Color := InputFg;
  end;
  if Assigned(FBlacklistMemo) then
  begin
    FBlacklistMemo.Color := InputBg;
    FBlacklistMemo.Font.Color := InputFg;
  end;

  UpdatePresetCardStyles;
end;

procedure TMangoHudNextUiHelper.Reflow(AContentW, AContentH: Integer);
var
  i, CardW: Integer;
  P: TPanel;
begin
  CardW := Max(520, AContentW - 48);
  for i := 0 to FCards.Count - 1 do
  begin
    P := TPanel(FCards[i]);
    if Assigned(P) then
      P.Width := CardW;
  end;
  if Assigned(FYamlMemo) and Assigned(FYamlMemo.Parent) and (AContentH > 260) then
  begin
    TPanel(FYamlMemo.Parent).Height := Max(360, AContentH - 48);
  end;
end;

function TMangoHudNextUiHelper.OwnsTabSheet(ATab: TTabSheet): Boolean;
begin
  Result := Assigned(ATab) and (
    (ATab = FPresetTab) or (ATab = FVisualTab) or (ATab = FPerfTab) or
    (ATab = FMetricsTab) or (ATab = FExtrasTab) or (ATab = FYamlTab)
  );
end;

end.
