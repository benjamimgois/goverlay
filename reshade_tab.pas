unit reshade_tab;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, StrUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls, Buttons,
  ComCtrls, Math, themeunit, constants, hintsunit, apputils, configmanager, pe_utils, vkpost_tab,
  toggle_switch;

type
  TReshadePackInfo = record
    ID: string;
    Name: string;
    RepoUrl: string;
    CheckFile: string;
    Description: string;
  end;

  TReshadeMethod = (rmNone, rmReshade, rmVkBasalt, rmVkPost);

  { TReshadeTabHelper }

  TReshadeTabHelper = class
  private
    FForm: TForm;
    FScrollBox: TScrollBox;
    FBgPanel: TPanel;
    FReShadeThemeCacheValid: Boolean;
    FReShadeThemeCacheMode: TThemeMode;
    FReShadeThemeCacheRevision: Integer;

    // Card 0: Method
    FMethodCard: TPanel;
    FMethodTitleLbl: TLabel;
    FMethodToggle: TToggleSwitch;
    FMethodCards: array[0..2] of TPanel;
    FLastMethod: TReshadeMethod;
    FLogoMetrics: array[0..2] of TOpticalLogoMetric;
    FSyncingMethodToggle: Boolean;
    FNoneRadio: TRadioButton;
    FNoneLogoImg: TImage;
    FNoneSubLbl: TLabel;
    FReshadeRadio: TRadioButton;
    FReshadeLogoImg: TImage;
    FReshadeSubLbl: TLabel;
    FVkBasaltRadio: TRadioButton;
    FVkBasaltLogoImg: TImage;
    FVkBasaltSubLbl: TLabel;
    FVkPostRadio: TRadioButton;
    FVkPostLogoImg: TImage;
    FVkPostSubLbl: TLabel;
    FVkPostHelper: TVkPostTabHelper;

    FPlatformNoticePanel: TPanel;
    FPlatformNoticeLbl: TLabel;
    FIsNativeLinuxGame: Boolean;

    FNonePngLogo: TPortableNetworkGraphic;
    FNonePngDimmed: TPortableNetworkGraphic;
    FReshadePngLogo: TPortableNetworkGraphic;
    FReshadePngDimmed: TPortableNetworkGraphic;
    FVkBasaltPngLogo: TPortableNetworkGraphic;
    FVkBasaltPngDimmed: TPortableNetworkGraphic;
    FVkPostPngLogo: TPortableNetworkGraphic;
    FVkPostPngDimmed: TPortableNetworkGraphic;

    FSelectedMethod: TReshadeMethod;
    FNoneNoticeLbl: TLabel;

    // Cards
    FStatusCard: TPanel;
    FShadersCard: TPanel;
    FConfigCard: TPanel;

    // Card 1: Config
    FConfigTitleLbl: TLabel;
    FToggleTitleLbl: TLabel;
    FToggleBtn: TBitBtn;
    FHotkeyComboBox: TComboBox;
    FHotkeyValue: string;
    FProxyTitleLbl: TLabel;
    FProxyComboBox: TComboBox;
    FProxyHintLbl: TLabel;
    FPreviousProxyIndex: Integer;
    FAutoConfirmProxyResolution: Integer;
    FLoading: Boolean;
    FDetectedApi: TDetectedGraphicsApi;
    FD3DCompilerShownAppId: string;
    FD3DCompilerDeclinedAppIds: TStringList;
    FD3DCompilerAutoAnswer: Integer;
    FD3DCompilerOfferCount: Integer;

    // Card 2: Shader Packages
    FShadersTitleLbl: TLabel;
    FOpenShadersBtn: TBitBtn;
    FPackPanels: array of TPanel;
    FPackNameLbls: array of TLabel;
    FPackDescLbls: array of TLabel;
    FPackStatusLbls: array of TLabel;
    FPackActionBtns: array of TBitBtn;

    // Card 3: Software Status
    FStatusTitleLbl: TLabel;
    FVersionComboBox: TComboBox;
    FStatDot: TShape;
    FStatNameLbl: TLabel;
    FStatVerLbl: TLabel;
    FVkStatDot: TShape;
    FVkStatNameLbl: TLabel;
    FVkStatVerLbl: TLabel;
    FVkPostStatDot: TShape;
    FVkPostStatNameLbl: TLabel;
    FVkPostStatVerLbl: TLabel;
    FVkPostInstallBtn: TBitBtn;
    FUpdateBtn: TBitBtn;
    FUpdateAvailable: Boolean;
    FRemoteVersion: string;
    FCheckingUpdate: Boolean;
    FCheckThread: TThread;
    FInstallThread: TThread;

    function IsLoading: Boolean;
    procedure OfferD3DCompiler47(const AProxyDll: string; AFromApply: Boolean);
    function PromptDxgiResolution: Integer;
    procedure OnPackActionClick(Sender: TObject);
    procedure OnUpdateBtnClick(Sender: TObject);
    procedure OnOpenShadersBtnClick(Sender: TObject);
    procedure OnHotkeyChange(Sender: TObject);
    procedure OnProxyChange(Sender: TObject);
    procedure OnMethodNoneClick(Sender: TObject);
    procedure OnMethodReshadeClick(Sender: TObject);
    procedure OnMethodVkBasaltClick(Sender: TObject);
    procedure OnMethodVkPostClick(Sender: TObject);
    procedure MethodCardPaint(Sender: TObject);
    procedure MethodHeaderToggleChange(Sender: TObject);
    procedure SyncMethodToggleUI;
    procedure OnVkPostInstallBtnClick(Sender: TObject);
    function GetVkPostEffectiveCfgPath: string;
    procedure UpdateMethodOpacity;
    procedure UpdatePlatformNotice;
    procedure ApplyMethodSelection(AMethod: TReshadeMethod; ASave: Boolean = True);
    function MkCard(ATop, AHeight: Integer): TPanel;
  public
    constructor Create(AForm: TForm);
    destructor Destroy; override;

    procedure BuildReShadeTab;
    procedure ReshadeScrollBoxResize(Sender: TObject);
    procedure ReflowReShadeTab(AContentW: Integer);
    procedure RefreshStatus;
    procedure LoadConfig;
    procedure SaveConfig;
    // Apply saves nothing on this tab, so a ReShade profile enabled earlier
    // gets its d3dcompiler_47 check here
    procedure OfferD3DCompiler47OnApply;
    procedure ResetD3DCompilerPromptState;
    procedure BeginLoad;
    procedure EndLoad;
    procedure ApplyCapturedKey(AKey: Word; AShift: TShiftState);
    procedure SyncHotkeyUI;
    procedure SelectMethod(AMethod: TReshadeMethod);
    procedure UpdateVkBasaltBanner(AVkInstalled: Boolean);
    procedure UpdateReShadeTheme;
    procedure CheckForUpdates(AInteractive: Boolean = False);
    procedure SetUpdateState(AAvailable: Boolean; const ARemoteVer: string);
    function GetCurrentProxyDll: string;

    property BgPanel: TPanel read FBgPanel;
    property ScrollBox: TScrollBox read FScrollBox;
    property MethodCard: TPanel read FMethodCard;
    property MethodToggle: TToggleSwitch read FMethodToggle;
    property ReshadeCard: TPanel read FMethodCards[0];
    property VkBasaltCard: TPanel read FMethodCards[1];
    property VkPostCard: TPanel read FMethodCards[2];
    property NoneRadio: TRadioButton read FNoneRadio;
    property ReshadeRadio: TRadioButton read FReshadeRadio;
    property VkBasaltRadio: TRadioButton read FVkBasaltRadio;
    property VkPostRadio: TRadioButton read FVkPostRadio;
    property NoneLogoImg: TImage read FNoneLogoImg;
    property ReshadeLogoImg: TImage read FReshadeLogoImg;
    property VkBasaltLogoImg: TImage read FVkBasaltLogoImg;
    property VkPostLogoImg: TImage read FVkPostLogoImg;
    property NoneSubLbl: TLabel read FNoneSubLbl;
    property ReshadeSubLbl: TLabel read FReshadeSubLbl;
    property VkBasaltSubLbl: TLabel read FVkBasaltSubLbl;
    property VkPostSubLbl: TLabel read FVkPostSubLbl;
    property VkPostHelper: TVkPostTabHelper read FVkPostHelper;
    property PlatformNoticePanel: TPanel read FPlatformNoticePanel;
    property PlatformNoticeLbl: TLabel read FPlatformNoticeLbl;
    property IsNativeLinuxGame: Boolean read FIsNativeLinuxGame;
    property SelectedMethod: TReshadeMethod read FSelectedMethod;
    property NoneNoticeLbl: TLabel read FNoneNoticeLbl;

    property StatusCard: TPanel read FStatusCard;
    property ShadersCard: TPanel read FShadersCard;
    property ConfigCard: TPanel read FConfigCard;
    property OptionsCard: TPanel read FConfigCard;
    property VersionComboBox: TComboBox read FVersionComboBox;
    property UpdateBtn: TBitBtn read FUpdateBtn;
    property OpenShadersBtn: TBitBtn read FOpenShadersBtn;
    property ProxyComboBox: TComboBox read FProxyComboBox;
    property PreviousProxyIndex: Integer read FPreviousProxyIndex write FPreviousProxyIndex;
    property AutoConfirmProxyResolution: Integer read FAutoConfirmProxyResolution write FAutoConfirmProxyResolution;
    // For tests: a non-zero answer (mrYes/mrNo) replaces the d3dcompiler_47
    // dialogs and nothing is installed
    property D3DCompilerAutoAnswer: Integer read FD3DCompilerAutoAnswer write FD3DCompilerAutoAnswer;
    property D3DCompilerOfferCount: Integer read FD3DCompilerOfferCount;
    property HotkeyComboBox: TComboBox read FHotkeyComboBox;
    property ToggleBtn: TBitBtn read FToggleBtn;
    property StatDot: TShape read FStatDot;
    property StatNameLbl: TLabel read FStatNameLbl;
    property StatVerLbl: TLabel read FStatVerLbl;
    property VkStatDot: TShape read FVkStatDot;
    property VkStatNameLbl: TLabel read FVkStatNameLbl;
    property VkStatVerLbl: TLabel read FVkStatVerLbl;
    property VkPostStatDot: TShape read FVkPostStatDot;
    property VkPostStatNameLbl: TLabel read FVkPostStatNameLbl;
    property VkPostStatVerLbl: TLabel read FVkPostStatVerLbl;
    property VkPostInstallBtn: TBitBtn read FVkPostInstallBtn;
    property UpdateAvailable: Boolean read FUpdateAvailable;
    property RemoteVersion: string read FRemoteVersion;
  end;

const
  RESHADE_PACK_COUNT = 5;
  RESHADE_PACKS: array[0..RESHADE_PACK_COUNT - 1] of TReshadePackInfo = (
    (
      ID: 'standard';
      Name: 'Standard Effects (crosire)';
      RepoUrl: 'https://github.com/crosire/reshade-shaders/archive/refs/heads/slim.tar.gz';
      CheckFile: 'DisplayDepth.fx';
      Description: 'Core shaders, SMAA, FXAA, Bloom, LUT, Daltonize, Deband, and display calibration tools.'
    ),
    (
      ID: 'sweetfx';
      Name: 'SweetFX (CeeJayDK)';
      RepoUrl: 'https://github.com/CeeJayDK/SweetFX/archive/refs/heads/master.tar.gz';
      CheckFile: 'SweetFX/ASCII.fx';
      Description: 'Classic post-processing suite: CAS, CRT, Bloom, HDR, Curves, ColorMatrix, and Vibrance.'
    ),
    (
      ID: 'quint';
      Name: 'qUINT (Marty McFly)';
      RepoUrl: 'https://github.com/martymcmodding/qUINT/archive/refs/heads/master.tar.gz';
      CheckFile: 'qUINT_bloom.fx';
      Description: 'Next-gen screen-space shaders: MXAO, SSR, Depth of Field, Lightroom color grading.'
    ),
    (
      ID: 'astrayfx';
      Name: 'AstrayFX (BlueSkyDefender)';
      RepoUrl: 'https://github.com/BlueSkyDefender/AstrayFX/archive/refs/heads/master.tar.gz';
      CheckFile: 'Depth_Cues.fx';
      Description: 'Cinematic depth effects, volumetric lighting, and advanced perspective controls.'
    ),
    (
      ID: 'prod80';
      Name: 'Prod80 Color Grading';
      RepoUrl: 'https://github.com/prod80/prod80-ReShade-Repository/archive/refs/heads/master.tar.gz';
      CheckFile: 'PD80_01B_RT_Correct_Color.fx';
      Description: 'Professional studio photography curves, saturation, film contrast, and balance filters.'
    )
  );

function IsD3DCompiler47Installed(const AGamePath, AAppId: string): Boolean;

implementation

uses
  {$IFDEF LCLqt6}
  qt6, qtwidgets,
  {$ENDIF}
  overlayunit, optiscaler_tab, optiscaler_update, bgmod_resources, IniFiles, FileUtil,
  notificationunit, protontricksunit, game_discovery, Process, LCLType;

const
  MARGIN   = 4;
  CARD_GAP = 6;
  CARD_P   = 14;

function ReShadeKeyToDisplayName(const AKeyVal: string): string;
var
  Parts: TStringArray;
  VkCode, CtrlVal, ShiftVal, AltVal: Integer;
  Prefix, KeyName: string;
begin
  if Trim(AKeyVal) = '' then
  begin
    Result := 'Home';
    Exit;
  end;

  Parts := AKeyVal.Split([',']);
  if Length(Parts) >= 1 then
  begin
    VkCode := StrToIntDef(Trim(Parts[0]), 36);
    CtrlVal := 0;
    ShiftVal := 0;
    AltVal := 0;
    if Length(Parts) >= 2 then CtrlVal := StrToIntDef(Trim(Parts[1]), 0);
    if Length(Parts) >= 3 then ShiftVal := StrToIntDef(Trim(Parts[2]), 0);
    if Length(Parts) >= 4 then AltVal := StrToIntDef(Trim(Parts[3]), 0);

    Prefix := '';
    if CtrlVal = 1 then Prefix := Prefix + 'Ctrl+';
    if AltVal = 1 then Prefix := Prefix + 'Alt+';
    if ShiftVal = 1 then Prefix := Prefix + 'Shift+';

    KeyName := OsHexToKeyStr(IntToStr(VkCode));
    if KeyName = '' then
      KeyName := 'VK ' + IntToStr(VkCode);

    Result := Prefix + KeyName;
  end
  else
    Result := 'Home';
end;

function FormatBytes(ABytes: Int64): string;
begin
  if ABytes >= 1048576 then
    Result := Format('%.1f MB', [ABytes / 1048576.0])
  else if ABytes >= 1024 then
    Result := Format('%.0f KB', [ABytes / 1024.0])
  else
    Result := IntToStr(ABytes) + ' B';
end;

type
  TReshadeAsyncInstallThread = class(TThread)
  private
    FPackIdx: Integer;
    FIsFullUpdate: Boolean;
    FHelper: TReshadeTabHelper;
    procedure SyncDone;
  protected
    procedure Execute; override;
  public
    constructor Create(AHelper: TReshadeTabHelper; APackIdx: Integer; AFullUpdate: Boolean = False);
    procedure DetachHelper;
  end;

  TReshadeCheckUpdateThread = class(TThread)
  private
    FHelper: TReshadeTabHelper;
    FInteractive: Boolean;
    FLocalVer: string;
    FRemoteVer: string;
    procedure SyncResult;
  protected
    procedure Execute; override;
  public
    constructor Create(AHelper: TReshadeTabHelper; AInteractive: Boolean);
    procedure DetachHelper;
  end;

constructor TReshadeAsyncInstallThread.Create(AHelper: TReshadeTabHelper; APackIdx: Integer; AFullUpdate: Boolean);
begin
  inherited Create(True);
  FreeOnTerminate := True;
  FHelper := AHelper;
  FPackIdx := APackIdx;
  FIsFullUpdate := AFullUpdate;
  Start;
end;

procedure TReshadeAsyncInstallThread.DetachHelper;
begin
  FHelper := nil;
end;

procedure TReshadeAsyncInstallThread.SyncDone;
begin
  if not Assigned(FHelper) then Exit;
  if FHelper.FInstallThread = Self then
    FHelper.FInstallThread := nil;
  if FIsFullUpdate then
  begin
    FHelper.FUpdateAvailable := False;
    FHelper.FRemoteVersion := '';
  end;
  if Assigned(FHelper.FUpdateBtn) then
    FHelper.FUpdateBtn.Enabled := True;
  FHelper.RefreshStatus;
  if Assigned(FHelper.FForm) and (FHelper.FForm is Tgoverlayform) then
    Tgoverlayform(FHelper.FForm).RefreshHomeModuleStatus;
  if FIsFullUpdate then
    ShowToast(ntSuccess, 'ReShade updated to ' + GetReShadeInstalledVersion + '.', 3500);
end;

procedure TReshadeAsyncInstallThread.Execute;
begin
  try
    if FIsFullUpdate then
    begin
      CheckAndInstallReShade(True, nil, nil);
    end
    else if (FPackIdx >= 0) and (FPackIdx < RESHADE_PACK_COUNT) then
    begin
      InstallReShadeShaderPack(RESHADE_PACKS[FPackIdx].ID, RESHADE_PACKS[FPackIdx].RepoUrl, nil);
    end;
  except
    on E: Exception do
      WriteLn('[RESHADE] Async install error: ', E.Message);
  end;
  Synchronize(@SyncDone);
end;

constructor TReshadeCheckUpdateThread.Create(AHelper: TReshadeTabHelper; AInteractive: Boolean);
begin
  inherited Create(True);
  FreeOnTerminate := True;
  FHelper := AHelper;
  FInteractive := AInteractive;
  Start;
end;

procedure TReshadeCheckUpdateThread.DetachHelper;
begin
  FHelper := nil;
end;

procedure TReshadeCheckUpdateThread.Execute;
var
  DummyUrl: string;
begin
  FLocalVer := '';
  FRemoteVer := '';
  try
    FLocalVer := GetReShadeInstalledVersion;
    FRemoteVer := GetReShadeLatestRemoteVersion(DummyUrl);
  except
    on E: Exception do
      WriteLn('[RESHADE] Update check error: ', E.Message);
  end;
  Synchronize(@SyncResult);
end;

procedure TReshadeCheckUpdateThread.SyncResult;
var
  CleanLocal, CleanRemote: string;
begin
  if not Assigned(FHelper) then Exit;
  if FHelper.FCheckThread = Self then
    FHelper.FCheckThread := nil;
  FHelper.FCheckingUpdate := False;

  CleanLocal := Trim(FLocalVer);
  CleanRemote := Trim(FRemoteVer);
  while (CleanLocal <> '') and (CleanLocal[1] in ['v', 'V']) do
    Delete(CleanLocal, 1, 1);
  while (CleanRemote <> '') and (CleanRemote[1] in ['v', 'V']) do
    Delete(CleanRemote, 1, 1);

  if IsReShadeUpdateAvailable(CleanLocal, CleanRemote) then
  begin
    FHelper.SetUpdateState(True, CleanRemote);
    if FInteractive then
      ShowToast(ntInfo, 'ReShade update available: ' + CleanRemote, 4000);
  end
  else
  begin
    FHelper.SetUpdateState(False, CleanRemote);
    if FInteractive then
    begin
      if CleanLocal <> '' then
        ShowToast(ntInfo, 'ReShade is already up to date (' + CleanLocal + ').', 3000)
      else
        ShowToast(ntInfo, 'No ReShade updates available.', 3000);
    end;
  end;
end;

constructor TReshadeTabHelper.Create(AForm: TForm);
begin
  FForm := AForm;
  FSelectedMethod := rmReshade;
  FLastMethod := rmReshade;
  FSyncingMethodToggle := False;
  FPreviousProxyIndex := 0;
  FAutoConfirmProxyResolution := 0;
  FUpdateAvailable := False;
  FRemoteVersion := '';
  FCheckingUpdate := False;
  FCheckThread := nil;
  FInstallThread := nil;
  FD3DCompilerDeclinedAppIds := TStringList.Create;
end;

destructor TReshadeTabHelper.Destroy;
begin
  if Assigned(FCheckThread) then
  begin
    TReshadeCheckUpdateThread(FCheckThread).DetachHelper;
    FCheckThread := nil;
  end;
  if Assigned(FInstallThread) then
  begin
    TReshadeAsyncInstallThread(FInstallThread).DetachHelper;
    FInstallThread := nil;
  end;
  FD3DCompilerDeclinedAppIds.Free;
  FreeAndNil(FNonePngLogo);
  FreeAndNil(FNonePngDimmed);
  FreeAndNil(FReshadePngLogo);
  FreeAndNil(FReshadePngDimmed);
  FreeAndNil(FVkBasaltPngLogo);
  FreeAndNil(FVkBasaltPngDimmed);
  FreeAndNil(FVkPostPngLogo);
  FreeAndNil(FVkPostPngDimmed);
  FreeAndNil(FVkPostHelper);
  inherited Destroy;
end;

function TReshadeTabHelper.IsLoading: Boolean;
begin
  Result := FLoading;
end;

procedure TReshadeTabHelper.BeginLoad;
begin
  FLoading := True;
end;

procedure TReshadeTabHelper.EndLoad;
begin
  FLoading := False;
end;

procedure TReshadeTabHelper.ApplyCapturedKey(AKey: Word; AShift: TShiftState);
var
  CtrlVal, ShiftVal, AltVal: Integer;
begin
  CtrlVal := IfThen(ssCtrl in AShift, 1, 0);
  ShiftVal := IfThen(ssShift in AShift, 1, 0);
  AltVal := IfThen(ssAlt in AShift, 1, 0);
  FHotkeyValue := Format('%d,%d,%d,%d', [AKey, CtrlVal, ShiftVal, AltVal]);
  SyncHotkeyUI;
  if not FLoading then
  begin
    SaveConfig;
    if Assigned(FForm) and (FForm is Tgoverlayform) and not Tgoverlayform(FForm).FLoadingConfig then
      Tgoverlayform(FForm).StartAutoSaveTimer;
  end;
end;

procedure TReshadeTabHelper.SyncHotkeyUI;
begin
  if Assigned(FToggleBtn) then
    FToggleBtn.Caption := '⌨ ' + ReShadeKeyToDisplayName(FHotkeyValue);

  if Assigned(FHotkeyComboBox) then
  begin
    if (Pos('36,0,0,0', FHotkeyValue) = 1) or (FHotkeyValue = '36') then FHotkeyComboBox.ItemIndex := 0
    else if (Pos('113,0,1,0', FHotkeyValue) = 1) or (Pos('113', FHotkeyValue) = 1) then FHotkeyComboBox.ItemIndex := 1
    else if (Pos('35,0,0,0', FHotkeyValue) = 1) or (FHotkeyValue = '35') then FHotkeyComboBox.ItemIndex := 2
    else if (Pos('45,0,0,0', FHotkeyValue) = 1) or (FHotkeyValue = '45') then FHotkeyComboBox.ItemIndex := 3
    else if (Pos('33,0,0,0', FHotkeyValue) = 1) or (FHotkeyValue = '33') then FHotkeyComboBox.ItemIndex := 4
    else if (Pos('122,0,0,0', FHotkeyValue) = 1) or (FHotkeyValue = '122') then FHotkeyComboBox.ItemIndex := 5
    else FHotkeyComboBox.ItemIndex := -1;
  end;
end;

function TReshadeTabHelper.MkCard(ATop, AHeight: Integer): TPanel;
var
  Card: TPanel;
  IsLight: Boolean;
  CardBg: TColor;
begin
  IsLight := CurrentTheme = tmLight;
  CardBg := IfThen(IsLight, clWhite, DARK_CARD_BG);

  Card := TPanel.Create(FBgPanel);
  Card.Parent := FBgPanel;
  Card.BevelOuter := bvNone;
  Card.BorderStyle := bsNone;
  Card.Color := CardBg;
  Card.DoubleBuffered := True;
  Card.Top := ATop;
  Card.Height := AHeight;
  Card.Left := MARGIN;
  Card.Width := Max(200, FBgPanel.Width - (MARGIN * 2));
  if Assigned(FForm) and (FForm is Tgoverlayform) then
    Card.OnPaint := @Tgoverlayform(FForm).SubCardPaint;
  Result := Card;
end;

procedure TReshadeTabHelper.BuildReShadeTab;
var
  MainForm: Tgoverlayform;
  IsLight: Boolean;
  BgClr, TxtClr: TColor;
  i, PackY: Integer;
  PPanel: TPanel;
  IconPath: string;
begin
  MainForm := Tgoverlayform(FForm);
  if not Assigned(MainForm) or not Assigned(MainForm.reshadeTabSheet) then Exit;

  IsLight := CurrentTheme = tmLight;
  BgClr := IfThen(IsLight, $00F0F0F0, RGBToColor(22, 26, 40));
  TxtClr := IfThen(IsLight, LightTextColor, DarkTextColor);

  MainForm.reshadeTabSheet.Color := BgClr;

  // ScrollBox
  FScrollBox := TScrollBox.Create(MainForm.reshadeTabSheet);
  FScrollBox.Parent := MainForm.reshadeTabSheet;
  FScrollBox.Align := alClient;
  FScrollBox.AutoScroll := True;
  FScrollBox.BorderStyle := bsNone;
  FScrollBox.HorzScrollBar.Visible := False;
  FScrollBox.Color := BgClr;
  FScrollBox.ParentColor := False;
  FScrollBox.OnResize := @ReshadeScrollBoxResize;
  ApplyModernScrollBarStylesheet(FScrollBox);

  // Background Container
  FBgPanel := TPanel.Create(FScrollBox);
  FBgPanel.Parent := FScrollBox;
  FBgPanel.BevelOuter := bvNone;
  FBgPanel.Color := BgClr;
  FBgPanel.Caption := '';
  FBgPanel.OnPaint := @MainForm.PresetsWrapperPaint;
  FBgPanel.Left := 0;
  FBgPanel.Top := 0;
  FBgPanel.Width := FScrollBox.ClientWidth;
  FBgPanel.Height := 580;

  // ----------------------------------------------------
  // Card 0: Method (Top: 10, Height: 132) — 3 Selectable Cards + Header Toggle
  // ----------------------------------------------------
  FMethodCard := MkCard(10, 132);

  FMethodTitleLbl := TLabel.Create(FMethodCard);
  FMethodTitleLbl.Parent := FMethodCard;
  StyleMainCard(FMethodCard, FMethodTitleLbl, 'Method');

  FMethodToggle := TToggleSwitch.Create(FMethodCard);
  FMethodToggle.Parent := FMethodCard;
  FMethodToggle.Size := tssNormal;
  FMethodToggle.Checked := True;
  FMethodToggle.Hint := 'Enable or disable post-processing';
  FMethodToggle.ShowHint := True;
  FMethodToggle.OnChange := @MethodHeaderToggleChange;

  FMethodCards[0] := TPanel.Create(FMethodCard);
  FMethodCards[0].Parent := FMethodCard;
  FMethodCards[0].BevelOuter := bvNone;
  FMethodCards[0].Caption := '';
  FMethodCards[0].Tag := 0;
  FMethodCards[0].Cursor := crHandPoint;
  FMethodCards[0].OnPaint := @MethodCardPaint;
  FMethodCards[0].OnClick := @OnMethodReshadeClick;
  FMethodCards[0].Hint := 'Proton — ReShade DLL proxy for Windows / Proton games only (does not run in native Linux apps or PasCube preview).';
  FMethodCards[0].ShowHint := True;

  FMethodCards[1] := TPanel.Create(FMethodCard);
  FMethodCards[1].Parent := FMethodCard;
  FMethodCards[1].BevelOuter := bvNone;
  FMethodCards[1].Caption := '';
  FMethodCards[1].Tag := 1;
  FMethodCards[1].Cursor := crHandPoint;
  FMethodCards[1].OnPaint := @MethodCardPaint;
  FMethodCards[1].OnClick := @OnMethodVkBasaltClick;
  FMethodCards[1].Hint := 'Native / Proton — Vulkan post-processing layer for Native Linux and Proton games (works in PasCube preview).';
  FMethodCards[1].ShowHint := True;

  FMethodCards[2] := TPanel.Create(FMethodCard);
  FMethodCards[2].Parent := FMethodCard;
  FMethodCards[2].BevelOuter := bvNone;
  FMethodCards[2].Caption := '';
  FMethodCards[2].Tag := 2;
  FMethodCards[2].Cursor := crHandPoint;
  FMethodCards[2].OnPaint := @MethodCardPaint;
  FMethodCards[2].OnClick := @OnMethodVkPostClick;
  FMethodCards[2].Hint := 'Native / Proton — Modern Vulkan, OpenGL & Proton post-processing layer (ReShade 6.9, native Wayland, live reload).';
  FMethodCards[2].ShowHint := True;

  // Option 1: None (hidden compatibility radio)
  FNoneRadio := TRadioButton.Create(FMethodCard);
  FNoneRadio.Parent := FMethodCard;
  FNoneRadio.Caption := '';
  StyleToggleControl(FNoneRadio);
  FNoneRadio.Checked := False;
  FNoneRadio.Visible := False;
  FNoneRadio.Hint := 'Disable post-processing effects.';
  FNoneRadio.ShowHint := True;
  FNoneRadio.OnClick := @OnMethodNoneClick;

  FNoneLogoImg := TImage.Create(FMethodCard);
  FNoneLogoImg.Parent := FMethodCard;
  FNoneLogoImg.Visible := False;
  FNoneLogoImg.AntialiasingMode := amOn;
  FNoneLogoImg.StretchInEnabled := True;
  FNoneLogoImg.StretchOutEnabled := True;
  FNoneLogoImg.Transparent := True;
  FNoneLogoImg.Center := True;
  FNoneLogoImg.Proportional := True;
  FNoneLogoImg.Stretch := True;
  FNoneLogoImg.Cursor := crHandPoint;
  FNoneLogoImg.Hint := 'Disable post-processing effects.';
  FNoneLogoImg.ShowHint := True;
  FNoneLogoImg.OnClick := @OnMethodNoneClick;

  FNoneSubLbl := TLabel.Create(FMethodCard);
  FNoneSubLbl.Parent := FMethodCard;
  FNoneSubLbl.Caption := '';
  FNoneSubLbl.Visible := False;
  FNoneSubLbl.Alignment := taCenter;
  FNoneSubLbl.AutoSize := False;
  FNoneSubLbl.Transparent := True;
  FNoneSubLbl.Font.Name := UI_FONT_FAMILY;
  FNoneSubLbl.Font.Size := 8;
  FNoneSubLbl.Font.Color := IfThen(IsLight, clGray, clMedGray);
  FNoneSubLbl.Cursor := crHandPoint;
  FNoneSubLbl.Hint := 'Disable post-processing effects.';
  FNoneSubLbl.ShowHint := True;
  FNoneSubLbl.OnClick := @OnMethodNoneClick;

  // Option 2: ReShade
  FReshadeRadio := TRadioButton.Create(FMethodCard);
  FReshadeRadio.Parent := FMethodCard;
  FReshadeRadio.Caption := '';
  StyleToggleControl(FReshadeRadio);
  FReshadeRadio.Checked := True;
  FReshadeRadio.Visible := False;
  FReshadeRadio.Hint := FMethodCards[0].Hint;
  FReshadeRadio.ShowHint := True;
  FReshadeRadio.OnClick := @OnMethodReshadeClick;

  FReshadeLogoImg := TImage.Create(FMethodCards[0]);
  FReshadeLogoImg.Parent := FMethodCards[0];
  FReshadeLogoImg.AntialiasingMode := amOn;
  FReshadeLogoImg.StretchInEnabled := True;
  FReshadeLogoImg.StretchOutEnabled := True;
  FReshadeLogoImg.Transparent := True;
  FReshadeLogoImg.Center := True;
  FReshadeLogoImg.Proportional := True;
  FReshadeLogoImg.Stretch := True;
  FReshadeLogoImg.Cursor := crHandPoint;
  FReshadeLogoImg.Hint := FMethodCards[0].Hint;
  FReshadeLogoImg.ShowHint := True;
  FReshadeLogoImg.OnClick := @OnMethodReshadeClick;

  FReshadeSubLbl := TLabel.Create(FMethodCard);
  FReshadeSubLbl.Parent := FMethodCard;
  FReshadeSubLbl.Caption := 'Proton';
  FReshadeSubLbl.Visible := False;
  FReshadeSubLbl.Alignment := taCenter;
  FReshadeSubLbl.AutoSize := False;
  FReshadeSubLbl.Transparent := True;
  FReshadeSubLbl.Font.Name := UI_FONT_FAMILY;
  FReshadeSubLbl.Font.Size := 8;
  FReshadeSubLbl.Font.Color := IfThen(IsLight, clGray, clMedGray);
  FReshadeSubLbl.Cursor := crHandPoint;
  FReshadeSubLbl.Hint := FMethodCards[0].Hint;
  FReshadeSubLbl.ShowHint := True;
  FReshadeSubLbl.OnClick := @OnMethodReshadeClick;

  // Option 3: vkBasalt
  FVkBasaltRadio := TRadioButton.Create(FMethodCard);
  FVkBasaltRadio.Parent := FMethodCard;
  FVkBasaltRadio.Caption := '';
  StyleToggleControl(FVkBasaltRadio);
  FVkBasaltRadio.Checked := False;
  FVkBasaltRadio.Visible := False;
  FVkBasaltRadio.Hint := FMethodCards[1].Hint;
  FVkBasaltRadio.ShowHint := True;
  FVkBasaltRadio.OnClick := @OnMethodVkBasaltClick;

  FVkBasaltLogoImg := TImage.Create(FMethodCards[1]);
  FVkBasaltLogoImg.Parent := FMethodCards[1];
  FVkBasaltLogoImg.AntialiasingMode := amOn;
  FVkBasaltLogoImg.StretchInEnabled := True;
  FVkBasaltLogoImg.StretchOutEnabled := True;
  FVkBasaltLogoImg.Transparent := True;
  FVkBasaltLogoImg.Center := True;
  FVkBasaltLogoImg.Proportional := True;
  FVkBasaltLogoImg.Stretch := True;
  FVkBasaltLogoImg.Cursor := crHandPoint;
  FVkBasaltLogoImg.Hint := FMethodCards[1].Hint;
  FVkBasaltLogoImg.ShowHint := True;
  FVkBasaltLogoImg.OnClick := @OnMethodVkBasaltClick;

  FVkBasaltSubLbl := TLabel.Create(FMethodCard);
  FVkBasaltSubLbl.Parent := FMethodCard;
  FVkBasaltSubLbl.Caption := 'Native / Proton';
  FVkBasaltSubLbl.Visible := False;
  FVkBasaltSubLbl.ShowAccelChar := False;
  FVkBasaltSubLbl.Alignment := taCenter;
  FVkBasaltSubLbl.AutoSize := False;
  FVkBasaltSubLbl.Transparent := True;
  FVkBasaltSubLbl.Font.Name := UI_FONT_FAMILY;
  FVkBasaltSubLbl.Font.Size := 8;
  FVkBasaltSubLbl.Font.Color := IfThen(IsLight, clGray, clMedGray);
  FVkBasaltSubLbl.Cursor := crHandPoint;
  FVkBasaltSubLbl.Hint := FMethodCards[1].Hint;
  FVkBasaltSubLbl.ShowHint := True;
  FVkBasaltSubLbl.OnClick := @OnMethodVkBasaltClick;

  // Option 4: vkPost
  FVkPostRadio := TRadioButton.Create(FMethodCard);
  FVkPostRadio.Parent := FMethodCard;
  FVkPostRadio.Caption := '';
  StyleToggleControl(FVkPostRadio);
  FVkPostRadio.Checked := False;
  FVkPostRadio.Visible := False;
  FVkPostRadio.Hint := FMethodCards[2].Hint;
  FVkPostRadio.ShowHint := True;
  FVkPostRadio.OnClick := @OnMethodVkPostClick;

  FVkPostLogoImg := TImage.Create(FMethodCards[2]);
  FVkPostLogoImg.Parent := FMethodCards[2];
  FVkPostLogoImg.AntialiasingMode := amOn;
  FVkPostLogoImg.StretchInEnabled := True;
  FVkPostLogoImg.StretchOutEnabled := True;
  FVkPostLogoImg.Transparent := True;
  FVkPostLogoImg.Center := True;
  FVkPostLogoImg.Proportional := True;
  FVkPostLogoImg.Stretch := True;
  FVkPostLogoImg.Cursor := crHandPoint;
  FVkPostLogoImg.Hint := FMethodCards[2].Hint;
  FVkPostLogoImg.ShowHint := True;
  FVkPostLogoImg.OnClick := @OnMethodVkPostClick;

  FVkPostSubLbl := TLabel.Create(FMethodCard);
  FVkPostSubLbl.Parent := FMethodCard;
  FVkPostSubLbl.Caption := 'Native / Proton';
  FVkPostSubLbl.Visible := False;
  FVkPostSubLbl.Alignment := taCenter;
  FVkPostSubLbl.AutoSize := False;
  FVkPostSubLbl.Transparent := True;
  FVkPostSubLbl.Font.Name := UI_FONT_FAMILY;
  FVkPostSubLbl.Font.Size := 8;
  FVkPostSubLbl.Font.Color := IfThen(IsLight, clGray, clMedGray);
  FVkPostSubLbl.Cursor := crHandPoint;
  FVkPostSubLbl.Hint := FMethodCards[2].Hint;
  FVkPostSubLbl.ShowHint := True;
  FVkPostSubLbl.OnClick := @OnMethodVkPostClick;

  // Load Method PNGs
  FNonePngLogo := TPortableNetworkGraphic.Create;
  FReshadePngLogo := TPortableNetworkGraphic.Create;
  FVkBasaltPngLogo := TPortableNetworkGraphic.Create;
  FVkPostPngLogo := TPortableNetworkGraphic.Create;

  IconPath := GetAppBaseDir + 'assets/icons/upscaler_none.png';
  if not FileExists(IconPath) then IconPath := 'assets/icons/upscaler_none.png';
  if FileExists(IconPath) then FNonePngLogo.LoadFromFile(IconPath);

  IconPath := GetAppBaseDir + 'assets/icons/method_reshade.png';
  if not FileExists(IconPath) then IconPath := 'assets/icons/method_reshade.png';
  if FileExists(IconPath) then FReshadePngLogo.LoadFromFile(IconPath);

  IconPath := GetAppBaseDir + 'assets/icons/method_vkbasalt.png';
  if not FileExists(IconPath) then IconPath := 'assets/icons/method_vkbasalt.png';
  if FileExists(IconPath) then FVkBasaltPngLogo.LoadFromFile(IconPath);

  IconPath := GetAppBaseDir + 'assets/icons/method_vkpost.png';
  if not FileExists(IconPath) then IconPath := 'assets/icons/method_vkpost.png';
  if FileExists(IconPath) then FVkPostPngLogo.LoadFromFile(IconPath);

  FNonePngDimmed := CreateDimmedPng(FNonePngLogo, 50);
  FReshadePngDimmed := CreateDimmedPng(FReshadePngLogo, 50);
  FVkBasaltPngDimmed := CreateDimmedPng(FVkBasaltPngLogo, 50);
  FVkPostPngDimmed := CreateDimmedPng(FVkPostPngLogo, 50);

  FLogoMetrics[0].ImgW := FReshadePngLogo.Width;
  FLogoMetrics[0].ImgH := FReshadePngLogo.Height;
  MeasurePngOpaqueSize(FReshadePngLogo, FLogoMetrics[0].ContentW, FLogoMetrics[0].ContentH);

  FLogoMetrics[1].ImgW := FVkBasaltPngLogo.Width;
  FLogoMetrics[1].ImgH := FVkBasaltPngLogo.Height;
  MeasurePngOpaqueSize(FVkBasaltPngLogo, FLogoMetrics[1].ContentW, FLogoMetrics[1].ContentH);

  FLogoMetrics[2].ImgW := FVkPostPngLogo.Width;
  FLogoMetrics[2].ImgH := FVkPostPngLogo.Height;
  MeasurePngOpaqueSize(FVkPostPngLogo, FLogoMetrics[2].ContentW, FLogoMetrics[2].ContentH);

  FNoneLogoImg.Picture.Assign(FNonePngLogo);
  FReshadeLogoImg.Picture.Assign(FReshadePngLogo);
  FVkBasaltLogoImg.Picture.Assign(FVkBasaltPngLogo);
  FVkPostLogoImg.Picture.Assign(FVkPostPngLogo);

  // Build dedicated vkPost configuration cards
  FVkPostHelper := TVkPostTabHelper.Create(FForm, FBgPanel);
  FVkPostHelper.OnGetCfgPath := @GetVkPostEffectiveCfgPath;
  FVkPostHelper.OnCaptureKeyClick := @MainForm.CaptureBtnClick;
  FVkPostHelper.BuildCards;

  // Informational label for None state
  FNoneNoticeLbl := TLabel.Create(FBgPanel);
  FNoneNoticeLbl.Parent := FBgPanel;
  FNoneNoticeLbl.Caption := 'Post-processing is disabled. Select ReShade, vkBasalt, or vkPost above to configure effects.';
  FNoneNoticeLbl.Font.Color := IfThen(IsLight, clGray, clMedGray);
  FNoneNoticeLbl.Font.Size := 10;
  FNoneNoticeLbl.Alignment := taCenter;
  FNoneNoticeLbl.AutoSize := False;
  FNoneNoticeLbl.Visible := False;

  // Contextual platform notice strip for ReShade
  FPlatformNoticePanel := TPanel.Create(FBgPanel);
  FPlatformNoticePanel.Parent := FBgPanel;
  FPlatformNoticePanel.BevelOuter := bvNone;
  FPlatformNoticePanel.BorderStyle := bsNone;
  FPlatformNoticePanel.Caption := '';
  FPlatformNoticePanel.Visible := False;

  FPlatformNoticeLbl := TLabel.Create(FPlatformNoticePanel);
  FPlatformNoticeLbl.Parent := FPlatformNoticePanel;
  FPlatformNoticeLbl.Align := alClient;
  FPlatformNoticeLbl.BorderSpacing.Left := 12;
  FPlatformNoticeLbl.BorderSpacing.Right := 12;
  FPlatformNoticeLbl.BorderSpacing.Top := 6;
  FPlatformNoticeLbl.BorderSpacing.Bottom := 6;
  FPlatformNoticeLbl.Layout := tlCenter;
  FPlatformNoticeLbl.WordWrap := True;
  FPlatformNoticeLbl.Transparent := True;
  FPlatformNoticeLbl.Font.Name := UI_FONT_FAMILY;
  FPlatformNoticeLbl.Font.Size := 8;
  UpdatePlatformNotice;

  // ----------------------------------------------------
  // ----------------------------------------------------
  // Card 1: Options (Top: 120, Height: 72)
  // ----------------------------------------------------
  FConfigCard := MkCard(120, 72);

  FConfigTitleLbl := TLabel.Create(FConfigCard);
  FConfigTitleLbl.Parent := FConfigCard;
  StyleMainCard(FConfigCard, FConfigTitleLbl, 'Options');

  FToggleTitleLbl := TLabel.Create(FConfigCard);
  FToggleTitleLbl.Parent := FConfigCard;
  FToggleTitleLbl.Caption := 'Toggle:';
  FToggleTitleLbl.Font.Color := TxtClr;
  FToggleTitleLbl.SetBounds(CARD_P, 38, 55, 20);

  FToggleBtn := TBitBtn.Create(FConfigCard);
  FToggleBtn.Parent := FConfigCard;
  FToggleBtn.Tag := 7;
  FToggleBtn.Anchors := [akLeft, akTop];
  FToggleBtn.Cursor := crHandPoint;
  FToggleBtn.OnClick := @MainForm.CaptureBtnClick;
  FToggleBtn.SetBounds(CARD_P + 63, 34, 110, 28);
  FToggleBtn.Caption := '⌨ Home';
  StyleActionButton(FToggleBtn);

  FHotkeyComboBox := TComboBox.Create(FConfigCard);
  FHotkeyComboBox.Parent := FConfigCard;
  FHotkeyComboBox.Visible := False;
  FHotkeyComboBox.Style := csDropDownList;
  FHotkeyComboBox.Items.Add('Home (VK 36, Default)');
  FHotkeyComboBox.Items.Add('Shift+F2');
  FHotkeyComboBox.Items.Add('End (VK 35)');
  FHotkeyComboBox.Items.Add('Insert (VK 45)');
  FHotkeyComboBox.Items.Add('Page Up (VK 33)');
  FHotkeyComboBox.Items.Add('F11 (VK 122)');
  FHotkeyComboBox.ItemIndex := 0;
  FHotkeyComboBox.OnChange := @OnHotkeyChange;
  FHotkeyComboBox.SetBounds(CARD_P + 63, 34, 110, 28);

  FProxyTitleLbl := TLabel.Create(FConfigCard);
  FProxyTitleLbl.Parent := FConfigCard;
  FProxyTitleLbl.Caption := 'Proxy DLL:';
  FProxyTitleLbl.Font.Color := TxtClr;
  FProxyTitleLbl.SetBounds(250, 38, 75, 20);

  FProxyComboBox := TComboBox.Create(FConfigCard);
  FProxyComboBox.Parent := FConfigCard;
  FProxyComboBox.Style := csDropDownList;
  FProxyComboBox.Items.Add('dxgi.dll (Default - DirectX 11/12)');
  FProxyComboBox.Items.Add('d3d11.dll (DirectX 11)');
  FProxyComboBox.Items.Add('d3d12.dll (DirectX 12)');
  FProxyComboBox.Items.Add('d3d9.dll (DirectX 9)');
  FProxyComboBox.Items.Add('opengl32.dll (OpenGL)');
  FProxyComboBox.ItemIndex := 0;
  FPreviousProxyIndex := 0;
  FProxyComboBox.OnChange := @OnProxyChange;
  FProxyComboBox.SetBounds(330, 34, 220, 28);
  FProxyComboBox.Hint := 'OptiScaler Co-existence: ReShade and OptiScaler cannot share the same Proxy DLL. Choose a different DLL (e.g. d3d11.dll or version.dll).';
  FProxyComboBox.ShowHint := True;

  FProxyHintLbl := TLabel.Create(FConfigCard);
  FProxyHintLbl.Parent := FConfigCard;
  FProxyHintLbl.Caption := '';
  FProxyHintLbl.Font.Name := UI_FONT_FAMILY;
  FProxyHintLbl.Font.Size := 8;
  FProxyHintLbl.Font.Color := CLR_TEXT_ACCENT;
  FProxyHintLbl.AutoSize := False;
  FProxyHintLbl.Transparent := True;
  FProxyHintLbl.Visible := False;
  FProxyHintLbl.SetBounds(140, 9, 410, 18);

  // ----------------------------------------------------
  // Card 2: Shaders (Top: 210, Height: 330)
  // ----------------------------------------------------
  FShadersCard := MkCard(210, 330);

  FShadersTitleLbl := TLabel.Create(FShadersCard);
  FShadersTitleLbl.Parent := FShadersCard;
  StyleMainCard(FShadersCard, FShadersTitleLbl, 'Shaders');

  FOpenShadersBtn := TBitBtn.Create(FShadersCard);
  FOpenShadersBtn.Parent := FShadersCard;
  FOpenShadersBtn.Caption := 'Open Shaders Directory';
  FOpenShadersBtn.Cursor := crHandPoint;
  FOpenShadersBtn.OnClick := @OnOpenShadersBtnClick;
  FOpenShadersBtn.SetBounds(Max(150, FShadersCard.Width - CARD_P - 180), 6, 180, 26);
  StyleActionButton(FOpenShadersBtn);

  SetLength(FPackPanels, RESHADE_PACK_COUNT);
  SetLength(FPackNameLbls, RESHADE_PACK_COUNT);
  SetLength(FPackDescLbls, RESHADE_PACK_COUNT);
  SetLength(FPackStatusLbls, RESHADE_PACK_COUNT);
  SetLength(FPackActionBtns, RESHADE_PACK_COUNT);

  PackY := 36;
  for i := 0 to RESHADE_PACK_COUNT - 1 do
  begin
    PPanel := TPanel.Create(FShadersCard);
    PPanel.Parent := FShadersCard;
    PPanel.BevelOuter := bvNone;
    PPanel.Color := IfThen(IsLight, RGBToColor(245, 245, 245), RGBToColor(20, 23, 35));
    PPanel.SetBounds(CARD_P, PackY, FShadersCard.Width - (CARD_P * 2), 52);
    FPackPanels[i] := PPanel;

    FPackNameLbls[i] := TLabel.Create(PPanel);
    FPackNameLbls[i].Parent := PPanel;
    FPackNameLbls[i].Caption := RESHADE_PACKS[i].Name;
    FPackNameLbls[i].Font.Bold := True;
    FPackNameLbls[i].Font.Color := TxtClr;
    FPackNameLbls[i].SetBounds(10, 6, 300, 18);

    FPackDescLbls[i] := TLabel.Create(PPanel);
    FPackDescLbls[i].Parent := PPanel;
    FPackDescLbls[i].Caption := RESHADE_PACKS[i].Description;
    FPackDescLbls[i].Font.Size := 9;
    FPackDescLbls[i].Font.Color := IfThen(IsLight, clGray, clMedGray);
    FPackDescLbls[i].SetBounds(10, 26, 500, 16);

    FPackStatusLbls[i] := TLabel.Create(PPanel);
    FPackStatusLbls[i].Parent := PPanel;
    FPackStatusLbls[i].Caption := 'Checking...';
    FPackStatusLbls[i].Font.Size := 9;
    FPackStatusLbls[i].Font.Color := TxtClr;
    FPackStatusLbls[i].SetBounds(PPanel.Width - 230, 16, 100, 20);

    FPackActionBtns[i] := TBitBtn.Create(PPanel);
    FPackActionBtns[i].Parent := PPanel;
    FPackActionBtns[i].Tag := i;
    FPackActionBtns[i].Caption := 'Install';
    FPackActionBtns[i].Cursor := crHandPoint;
    FPackActionBtns[i].OnClick := @OnPackActionClick;
    FPackActionBtns[i].SetBounds(PPanel.Width - 120, 12, 110, 28);
    StyleActionButton(FPackActionBtns[i]);

    Inc(PackY, 58);
  end;

  // ----------------------------------------------------
  // Card 3: Software status (Top: 550, Height: 126)
  // ----------------------------------------------------
  FStatusCard := MkCard(550, 126);

  FStatusTitleLbl := TLabel.Create(FStatusCard);
  FStatusTitleLbl.Parent := FStatusCard;
  StyleMainCard(FStatusCard, FStatusTitleLbl, 'Software Status');

  // Row 1: ReShade
  FStatDot := TShape.Create(FStatusCard);
  FStatDot.Parent := FStatusCard;
  FStatDot.Shape := stEllipse;
  FStatDot.Brush.Color := $00666666;
  FStatDot.Pen.Style := psClear;
  FStatDot.SetBounds(CARD_P, 46, 8, 8);

  FStatNameLbl := TLabel.Create(FStatusCard);
  FStatNameLbl.Parent := FStatusCard;
  FStatNameLbl.Caption := 'ReShade';
  FStatNameLbl.Font.Name := UI_FONT_FAMILY;
  FStatNameLbl.Font.Color := IfThen(CurrentTheme = tmLight, LightTextColor, clWhite);
  FStatNameLbl.Font.Size := 9;
  FStatNameLbl.Font.Style := [fsBold];
  FStatNameLbl.AutoSize := True;
  FStatNameLbl.Transparent := True;
  FStatNameLbl.Left := CARD_P + 14;
  FStatNameLbl.Top := 42;

  FStatVerLbl := TLabel.Create(FStatusCard);
  FStatVerLbl.Parent := FStatusCard;
  FStatVerLbl.Caption := '—';
  FStatVerLbl.Font.Name := UI_FONT_FAMILY;
  FStatVerLbl.Font.Color := $00666666;
  FStatVerLbl.Font.Size := 9;
  FStatVerLbl.Font.Style := [];
  FStatVerLbl.AutoSize := True;
  FStatVerLbl.Transparent := True;
  FStatVerLbl.Left := FStatNameLbl.Left + 65;
  FStatVerLbl.Top := 42;

  FUpdateBtn := TBitBtn.Create(FStatusCard);
  FUpdateBtn.Parent := FStatusCard;
  FUpdateBtn.Caption := 'Check updates';
  FUpdateBtn.Cursor := crHandPoint;
  FUpdateBtn.OnClick := @OnUpdateBtnClick;
  FUpdateBtn.SetBounds(FStatVerLbl.Left + FStatVerLbl.Width + 16, 36, 130, 28);
  StyleActionButton(FUpdateBtn);

  // Row 2: vkBasalt (below ReShade)
  FVkStatDot := TShape.Create(FStatusCard);
  FVkStatDot.Parent := FStatusCard;
  FVkStatDot.Shape := stEllipse;
  FVkStatDot.Brush.Color := $00666666;
  FVkStatDot.Pen.Style := psClear;
  FVkStatDot.SetBounds(CARD_P, 72, 8, 8);

  FVkStatNameLbl := TLabel.Create(FStatusCard);
  FVkStatNameLbl.Parent := FStatusCard;
  FVkStatNameLbl.Caption := 'vkBasalt';
  FVkStatNameLbl.Font.Name := UI_FONT_FAMILY;
  FVkStatNameLbl.Font.Color := IfThen(CurrentTheme = tmLight, LightTextColor, clWhite);
  FVkStatNameLbl.Font.Size := 9;
  FVkStatNameLbl.Font.Style := [fsBold];
  FVkStatNameLbl.AutoSize := True;
  FVkStatNameLbl.Transparent := True;
  FVkStatNameLbl.Left := CARD_P + 14;
  FVkStatNameLbl.Top := 68;

  FVkStatVerLbl := TLabel.Create(FStatusCard);
  FVkStatVerLbl.Parent := FStatusCard;
  FVkStatVerLbl.Caption := '—';
  FVkStatVerLbl.Font.Name := UI_FONT_FAMILY;
  FVkStatVerLbl.Font.Color := $00666666;
  FVkStatVerLbl.Font.Size := 9;
  FVkStatVerLbl.Font.Style := [];
  FVkStatVerLbl.AutoSize := True;
  FVkStatVerLbl.Transparent := True;
  FVkStatVerLbl.Left := FVkStatNameLbl.Left + 65;
  FVkStatVerLbl.Top := 68;

  // Row 3: vkPost (below vkBasalt)
  FVkPostStatDot := TShape.Create(FStatusCard);
  FVkPostStatDot.Parent := FStatusCard;
  FVkPostStatDot.Shape := stEllipse;
  FVkPostStatDot.Brush.Color := $00666666;
  FVkPostStatDot.Pen.Style := psClear;
  FVkPostStatDot.SetBounds(CARD_P, 98, 8, 8);

  FVkPostStatNameLbl := TLabel.Create(FStatusCard);
  FVkPostStatNameLbl.Parent := FStatusCard;
  FVkPostStatNameLbl.Caption := 'vkPost';
  FVkPostStatNameLbl.Font.Name := UI_FONT_FAMILY;
  FVkPostStatNameLbl.Font.Color := IfThen(CurrentTheme = tmLight, LightTextColor, clWhite);
  FVkPostStatNameLbl.Font.Size := 9;
  FVkPostStatNameLbl.Font.Style := [fsBold];
  FVkPostStatNameLbl.AutoSize := True;
  FVkPostStatNameLbl.Transparent := True;
  FVkPostStatNameLbl.Left := CARD_P + 14;
  FVkPostStatNameLbl.Top := 94;

  FVkPostStatVerLbl := TLabel.Create(FStatusCard);
  FVkPostStatVerLbl.Parent := FStatusCard;
  FVkPostStatVerLbl.Caption := '—';
  FVkPostStatVerLbl.Font.Name := UI_FONT_FAMILY;
  FVkPostStatVerLbl.Font.Color := $00666666;
  FVkPostStatVerLbl.Font.Size := 9;
  FVkPostStatVerLbl.Font.Style := [];
  FVkPostStatVerLbl.AutoSize := True;
  FVkPostStatVerLbl.Transparent := True;
  FVkPostStatVerLbl.Left := FVkPostStatNameLbl.Left + 65;
  FVkPostStatVerLbl.Top := 94;

  FVkPostInstallBtn := TBitBtn.Create(FStatusCard);
  FVkPostInstallBtn.Parent := FStatusCard;
  FVkPostInstallBtn.Caption := 'Install / Update';
  FVkPostInstallBtn.Cursor := crHandPoint;
  FVkPostInstallBtn.OnClick := @OnVkPostInstallBtnClick;
  FVkPostInstallBtn.SetBounds(FVkPostStatVerLbl.Left + 120, 88, 130, 26);
  StyleActionButton(FVkPostInstallBtn);

  FSelectedMethod := rmReshade;
  LoadConfig;
  RefreshStatus;
end;

procedure TReshadeTabHelper.OnMethodNoneClick(Sender: TObject);
begin
  if FSelectedMethod = rmNone then Exit;
  ApplyMethodSelection(rmNone, not FLoading);
end;

procedure TReshadeTabHelper.OnMethodReshadeClick(Sender: TObject);
begin
  if FSelectedMethod = rmReshade then Exit;
  ApplyMethodSelection(rmReshade, not FLoading);
end;

procedure TReshadeTabHelper.OnMethodVkBasaltClick(Sender: TObject);
begin
  if FSelectedMethod = rmVkBasalt then Exit;
  ApplyMethodSelection(rmVkBasalt, not FLoading);
end;

procedure TReshadeTabHelper.OnMethodVkPostClick(Sender: TObject);
begin
  if FSelectedMethod = rmVkPost then Exit;
  ApplyMethodSelection(rmVkPost, not FLoading);
end;

function TReshadeTabHelper.GetVkPostEffectiveCfgPath: string;
var
  MainForm: Tgoverlayform;
begin
  if Assigned(FForm) and (FForm is Tgoverlayform) then
  begin
    MainForm := Tgoverlayform(FForm);
    if Trim(MainForm.FActiveGameName) <> '' then
      Result := MainForm.GetGameConfigDir(MainForm.FActiveGameName) + 'vkPost.conf'
    else
      Result := TConfigManager.GetVkPostConfigFile;
  end
  else
    Result := TConfigManager.GetVkPostConfigFile;
end;

procedure TReshadeTabHelper.OnVkPostInstallBtnClick(Sender: TObject);
begin
  FVkPostInstallBtn.Enabled := False;
  try
    if CheckAndInstallVkPost(True) then
      ShowToast(ntSuccess, 'vkPost installed/updated successfully.', 3500)
    else
      ShowToast(ntWarning, 'Failed to install or update vkPost.', 3500);
    RefreshStatus;
  finally
    FVkPostInstallBtn.Enabled := True;
  end;
end;

procedure TReshadeTabHelper.SelectMethod(AMethod: TReshadeMethod);
begin
  ApplyMethodSelection(AMethod, not FLoading);
end;

procedure TReshadeTabHelper.MethodCardPaint(Sender: TObject);
var
  P: TPanel;
  IsActive: Boolean;
begin
  if not (Sender is TPanel) then Exit;
  P := TPanel(Sender);
  case P.Tag of
    0: IsActive := (FSelectedMethod = rmReshade);
    1: IsActive := (FSelectedMethod = rmVkBasalt);
    2: IsActive := (FSelectedMethod = rmVkPost);
  else
    IsActive := False;
  end;
  PaintSelectableCard(P, IsActive);
end;

procedure TReshadeTabHelper.SyncMethodToggleUI;
var
  i: Integer;
begin
  if FSelectedMethod <> rmNone then
    FLastMethod := FSelectedMethod;
  if Assigned(FMethodToggle) then
  begin
    FSyncingMethodToggle := True;
    try
      FMethodToggle.Checked := (FSelectedMethod <> rmNone);
    finally
      FSyncingMethodToggle := False;
    end;
    FMethodToggle.Invalidate;
  end;
  for i := 0 to 2 do
    if Assigned(FMethodCards[i]) then
      FMethodCards[i].Invalidate;
end;

procedure TReshadeTabHelper.MethodHeaderToggleChange(Sender: TObject);
var
  Target: TReshadeMethod;
begin
  if FSyncingMethodToggle or FLoading then Exit;
  if not Assigned(FMethodToggle) then Exit;

  if not FMethodToggle.Checked then
  begin
    if FSelectedMethod <> rmNone then
      FLastMethod := FSelectedMethod;
    ApplyMethodSelection(rmNone, not FLoading);
  end
  else
  begin
    Target := FLastMethod;
    if Target = rmNone then
      Target := rmReshade;
    ApplyMethodSelection(Target, not FLoading);
  end;
end;

procedure TReshadeTabHelper.UpdateMethodOpacity;
begin
  if Assigned(FNoneLogoImg) and Assigned(FNonePngLogo) and Assigned(FNonePngDimmed) then
  begin
    if FSelectedMethod = rmNone then
      FNoneLogoImg.Picture.Assign(FNonePngLogo)
    else
      FNoneLogoImg.Picture.Assign(FNonePngDimmed);
  end;

  if Assigned(FReshadeLogoImg) and Assigned(FReshadePngLogo) and Assigned(FReshadePngDimmed) then
  begin
    if FSelectedMethod = rmReshade then
      FReshadeLogoImg.Picture.Assign(FReshadePngLogo)
    else
      FReshadeLogoImg.Picture.Assign(FReshadePngDimmed);
  end;

  if Assigned(FVkBasaltLogoImg) and Assigned(FVkBasaltPngLogo) and Assigned(FVkBasaltPngDimmed) then
  begin
    if FSelectedMethod = rmVkBasalt then
      FVkBasaltLogoImg.Picture.Assign(FVkBasaltPngLogo)
    else
      FVkBasaltLogoImg.Picture.Assign(FVkBasaltPngDimmed);
  end;

  if Assigned(FVkPostLogoImg) and Assigned(FVkPostPngLogo) and Assigned(FVkPostPngDimmed) then
  begin
    if FSelectedMethod = rmVkPost then
      FVkPostLogoImg.Picture.Assign(FVkPostPngLogo)
    else
      FVkPostLogoImg.Picture.Assign(FVkPostPngDimmed);
  end;

  SyncMethodToggleUI;
end;

procedure TReshadeTabHelper.UpdatePlatformNotice;
var
  IsLight: Boolean;
begin
  if not Assigned(FPlatformNoticePanel) or not Assigned(FPlatformNoticeLbl) then Exit;
  IsLight := CurrentTheme = tmLight;

  if FIsNativeLinuxGame then
  begin
    FPlatformNoticeLbl.Caption :=
      '⚠ Native Linux game detected. ReShade only works with Windows/Proton games — switch to vkBasalt or vkPost for this game.';
    if IsLight then
    begin
      FPlatformNoticePanel.Color := RGBToColor(255, 244, 222);
      FPlatformNoticeLbl.Font.Color := RGBToColor(145, 82, 0);
    end
    else
    begin
      FPlatformNoticePanel.Color := RGBToColor(58, 42, 18);
      FPlatformNoticeLbl.Font.Color := RGBToColor(255, 210, 115);
    end;
  end
  else
  begin
    FPlatformNoticeLbl.Caption :=
      'ⓘ ReShade only works with Windows/Proton games — it will not appear in PasCube preview (use vkBasalt for native Linux).';
    if IsLight then
    begin
      FPlatformNoticePanel.Color := RGBToColor(232, 240, 254);
      FPlatformNoticeLbl.Font.Color := RGBToColor(30, 64, 120);
    end
    else
    begin
      FPlatformNoticePanel.Color := RGBToColor(28, 38, 58);
      FPlatformNoticeLbl.Font.Color := RGBToColor(175, 200, 235);
    end;
  end;
end;

procedure TReshadeTabHelper.UpdateReShadeTheme;
var
  IsLight: Boolean;
  BgClr, CardBg, TxtClr, SubClr: TColor;
  MainForm: Tgoverlayform;
begin
  if FReShadeThemeCacheValid and (FReShadeThemeCacheMode = CurrentTheme) and
     (FReShadeThemeCacheRevision = GetThemeRevision) then
    Exit;
  IsLight := CurrentTheme = tmLight;
  BgClr := IfThen(IsLight, $00F0F0F0, RGBToColor(22, 26, 40));
  CardBg := IfThen(IsLight, clWhite, DARK_CARD_BG);
  TxtClr := IfThen(IsLight, LightTextColor, DarkTextColor);
  SubClr := IfThen(IsLight, clGray, clMedGray);

  if Assigned(FForm) and (FForm is Tgoverlayform) then
  begin
    MainForm := Tgoverlayform(FForm);
    if Assigned(MainForm.reshadeTabSheet) then
      MainForm.reshadeTabSheet.Color := BgClr;
  end;
  if Assigned(FScrollBox) then FScrollBox.Color := BgClr;
  if Assigned(FBgPanel) then FBgPanel.Color := BgClr;

  if Assigned(FMethodCard) then FMethodCard.Color := CardBg;
  if Assigned(FConfigCard) then FConfigCard.Color := CardBg;
  if Assigned(FShadersCard) then FShadersCard.Color := CardBg;
  if Assigned(FStatusCard) then FStatusCard.Color := CardBg;

  if Assigned(FNoneSubLbl) then FNoneSubLbl.Font.Color := SubClr;
  if Assigned(FReshadeSubLbl) then FReshadeSubLbl.Font.Color := SubClr;
  if Assigned(FVkBasaltSubLbl) then FVkBasaltSubLbl.Font.Color := SubClr;
  if Assigned(FVkPostSubLbl) then FVkPostSubLbl.Font.Color := SubClr;
  if Assigned(FVkPostHelper) then FVkPostHelper.UpdateTheme;
  if Assigned(FNoneNoticeLbl) then FNoneNoticeLbl.Font.Color := SubClr;

  if Assigned(FToggleTitleLbl) then FToggleTitleLbl.Font.Color := TxtClr;
  if Assigned(FProxyTitleLbl) then FProxyTitleLbl.Font.Color := TxtClr;
  if Assigned(FStatNameLbl) then FStatNameLbl.Font.Color := IfThen(IsLight, LightTextColor, clWhite);
  if Assigned(FVkStatNameLbl) then FVkStatNameLbl.Font.Color := IfThen(IsLight, LightTextColor, clWhite);
  if Assigned(FVkPostStatNameLbl) then FVkPostStatNameLbl.Font.Color := IfThen(IsLight, LightTextColor, clWhite);

  UpdatePlatformNotice;
  SyncMethodToggleUI;
  FReShadeThemeCacheMode := CurrentTheme;
  FReShadeThemeCacheRevision := GetThemeRevision;
  FReShadeThemeCacheValid := True;
end;

procedure TReshadeTabHelper.ApplyMethodSelection(AMethod: TReshadeMethod; ASave: Boolean);
var
  MainForm: Tgoverlayform;
  OptiDll: string;
  OptIdx, Res: Integer;
  PrevMethod: TReshadeMethod;
begin
  PrevMethod := FSelectedMethod;
  FSelectedMethod := AMethod;
  if Assigned(FNoneRadio) then FNoneRadio.Checked := (AMethod = rmNone);
  if Assigned(FReshadeRadio) then FReshadeRadio.Checked := (AMethod = rmReshade);
  if Assigned(FVkBasaltRadio) then FVkBasaltRadio.Checked := (AMethod = rmVkBasalt);
  if Assigned(FVkPostRadio) then FVkPostRadio.Checked := (AMethod = rmVkPost);
  UpdateMethodOpacity;

  MainForm := Tgoverlayform(FForm);
  if Assigned(MainForm) then
  begin
    // Ensure vkBasalt cards are parented to FBgPanel
    if Assigned(MainForm.FVkReshadeCard) and (MainForm.FVkReshadeCard.Parent <> FBgPanel) then
    begin
      MainForm.FVkReshadeCard.Parent := FBgPanel;
      MainForm.FVkBuiltinCard.Parent := FBgPanel;
      MainForm.FVkPipelineCard.Parent := FBgPanel;
      MainForm.FVkToggleCard.Parent := FBgPanel;
    end;

    case AMethod of
      rmNone:
      begin
        if Assigned(FPlatformNoticePanel) then FPlatformNoticePanel.Visible := False;
        if Assigned(FStatusCard) then FStatusCard.Visible := False;
        if Assigned(FConfigCard) then FConfigCard.Visible := False;
        if Assigned(FShadersCard) then FShadersCard.Visible := False;
        if Assigned(MainForm.FVkReshadeCard) then MainForm.FVkReshadeCard.Visible := False;
        if Assigned(MainForm.FVkBuiltinCard) then MainForm.FVkBuiltinCard.Visible := False;
        if Assigned(MainForm.FVkPipelineCard) then MainForm.FVkPipelineCard.Visible := False;
        if Assigned(MainForm.FVkToggleCard) then MainForm.FVkToggleCard.Visible := False;
        if Assigned(FVkPostHelper) then FVkPostHelper.SetVisible(False);
        if Assigned(FNoneNoticeLbl) then FNoneNoticeLbl.Visible := True;
      end;

      rmReshade:
      begin
        if Assigned(MainForm) and MainForm.IsOptiScalerActive and ASave and not FLoading then
        begin
          OptiDll := MainForm.GetOptiScalerProxyDll;
          if (OptiDll <> '') and SameText(GetCurrentProxyDll, OptiDll) then
          begin
            if SameText(GetCurrentProxyDll, 'dxgi.dll') then
            begin
              Res := PromptDxgiResolution;
              if Res = mrYes then
              begin
                if Assigned(MainForm.filenameComboBox) then
                begin
                  OptIdx := MainForm.filenameComboBox.Items.IndexOf('version.dll');
                  if OptIdx >= 0 then
                    MainForm.filenameComboBox.ItemIndex := OptIdx;
                  MainForm.FPreviousFilenameIndex := MainForm.filenameComboBox.ItemIndex;
                end;
                MainForm.SaveOptiScalerConfig(True);
                ShowToast(ntSuccess, 'OptiScaler switched to version.dll. ReShade configured with dxgi.dll.', 4000);
              end
              else
              begin
                FProxyComboBox.ItemIndex := 1; // d3d11.dll fallback
                FPreviousProxyIndex := 1;
                ShowToast(ntWarning, 'OptiScaler kept on dxgi.dll. ReShade proxy set to d3d11.dll.', 4000);
              end;
            end
            else
            begin
              FProxyComboBox.ItemIndex := 0;
              if SameText(GetCurrentProxyDll, OptiDll) then
                FProxyComboBox.ItemIndex := 1;
              FPreviousProxyIndex := FProxyComboBox.ItemIndex;
              ShowToast(ntWarning, Format('Proxy DLL conflict resolved: ReShade set to %s.', [GetCurrentProxyDll]), 4000);
            end;
          end;
        end;

        UpdatePlatformNotice;
        if Assigned(FPlatformNoticePanel) then FPlatformNoticePanel.Visible := True;
        if Assigned(FStatusCard) then FStatusCard.Visible := True;
        if Assigned(FConfigCard) then FConfigCard.Visible := True;
        if Assigned(FShadersCard) then FShadersCard.Visible := True;
        if Assigned(MainForm.FVkReshadeCard) then MainForm.FVkReshadeCard.Visible := False;
        if Assigned(MainForm.FVkBuiltinCard) then MainForm.FVkBuiltinCard.Visible := False;
        if Assigned(MainForm.FVkPipelineCard) then MainForm.FVkPipelineCard.Visible := False;
        if Assigned(MainForm.FVkToggleCard) then MainForm.FVkToggleCard.Visible := False;
        if Assigned(FVkPostHelper) then FVkPostHelper.SetVisible(False);
        if Assigned(FNoneNoticeLbl) then FNoneNoticeLbl.Visible := False;
      end;

      rmVkBasalt:
      begin
        if Assigned(FPlatformNoticePanel) then FPlatformNoticePanel.Visible := False;
        if Assigned(FStatusCard) then FStatusCard.Visible := False;
        if Assigned(FConfigCard) then FConfigCard.Visible := False;
        if Assigned(FShadersCard) then FShadersCard.Visible := False;
        if Assigned(MainForm.FVkReshadeCard) then MainForm.FVkReshadeCard.Visible := True;
        if Assigned(MainForm.FVkBuiltinCard) then MainForm.FVkBuiltinCard.Visible := True;
        if Assigned(MainForm.FVkPipelineCard) then MainForm.FVkPipelineCard.Visible := True;
        if Assigned(MainForm.FVkToggleCard) then MainForm.FVkToggleCard.Visible := False;
        if Assigned(FVkPostHelper) then FVkPostHelper.SetVisible(False);
        if Assigned(FNoneNoticeLbl) then FNoneNoticeLbl.Visible := False;
      end;

      rmVkPost:
      begin
        if Assigned(FPlatformNoticePanel) then FPlatformNoticePanel.Visible := False;
        if Assigned(FStatusCard) then FStatusCard.Visible := False;
        if Assigned(FConfigCard) then FConfigCard.Visible := False;
        if Assigned(FShadersCard) then FShadersCard.Visible := False;
        if Assigned(MainForm.FVkReshadeCard) then MainForm.FVkReshadeCard.Visible := False;
        if Assigned(MainForm.FVkBuiltinCard) then MainForm.FVkBuiltinCard.Visible := False;
        if Assigned(MainForm.FVkPipelineCard) then MainForm.FVkPipelineCard.Visible := False;
        if Assigned(MainForm.FVkToggleCard) then MainForm.FVkToggleCard.Visible := False;
        if Assigned(FNoneNoticeLbl) then FNoneNoticeLbl.Visible := False;
        if Assigned(FVkPostHelper) then
        begin
          FVkPostHelper.Version := GVERSION;
          FVkPostHelper.Channel := GCHANNEL;
          FVkPostHelper.ActiveGameName := MainForm.FActiveGameName;
          FVkPostHelper.SetVisible(True);
          if not FLoading then FVkPostHelper.LoadConfig;
        end;
      end;
    end;

    UpdateVkBasaltBanner(MainForm.IsVkBasaltInstalled);
  end;

  if Assigned(FScrollBox) then
    ReflowReShadeTab(FScrollBox.ClientWidth);

  if (not FLoading) and (AMethod <> PrevMethod) and Assigned(MainForm) then
    MainForm.AnimateTabMethodChange(MainForm.reshadeTabSheet, FMethodCard);

  if ASave and not FLoading then
  begin
    SaveConfig;
    if Assigned(FForm) and (FForm is Tgoverlayform) and not Tgoverlayform(FForm).FLoadingConfig then
      Tgoverlayform(FForm).StartAutoSaveTimer;
  end;

  // Re-apply missing-dependency state after SaveConfig: saving reloads tool toggle
  // states, which can re-enable the Save button even though the selected method is
  // missing its runtime.
  UpdateVkBasaltBanner(MainForm.IsVkBasaltInstalled);
end;

procedure TReshadeTabHelper.UpdateVkBasaltBanner(AVkInstalled: Boolean);
var
  MainForm: Tgoverlayform;
  IsPostProcessingActive: Boolean;
begin
  MainForm := Tgoverlayform(FForm);
  if not Assigned(MainForm) then Exit;

  IsPostProcessingActive := (MainForm.ActiveToolIndex = 1);

  if FSelectedMethod = rmVkBasalt then
  begin
    if Assigned(MainForm.FReshadeMissingBanner) then
      MainForm.FReshadeMissingBanner.Visible := False;
    if not AVkInstalled then
    begin
      if not Assigned(MainForm.FVkBasaltMissingBanner) then
        MainForm.FVkBasaltMissingBanner := MainForm.CreateDependencyWarningBanner(
          FBgPanel,
          'vkBasalt',
          'flatpak install org.freedesktop.Platform.VulkanLayer.vkBasalt',
          'vkbasalt',
          @MainForm.RecheckDependenciesClick,
          @MainForm.ViewStatusClick
        );
      MainForm.FVkBasaltMissingBanner.Parent := FBgPanel;
      MainForm.FVkBasaltMissingBanner.Visible := True;
      MainForm.FVkBasaltMissingBanner.BringToFront;
      if Assigned(MainForm.FVkReshadeCard) then MainForm.SetControlTreeEnabled(MainForm.FVkReshadeCard, False);
      if Assigned(MainForm.FVkBuiltinCard) then MainForm.SetControlTreeEnabled(MainForm.FVkBuiltinCard, False);
      if Assigned(MainForm.FVkPipelineCard) then MainForm.SetControlTreeEnabled(MainForm.FVkPipelineCard, False);
      if Assigned(MainForm.FVkToggleCard) then MainForm.SetControlTreeEnabled(MainForm.FVkToggleCard, False);
      if IsPostProcessingActive then
        MainForm.SetSaveBtnEnabled(False);
    end
    else
    begin
      if Assigned(MainForm.FVkBasaltMissingBanner) then
        MainForm.FVkBasaltMissingBanner.Visible := False;
      if Assigned(MainForm.FVkReshadeCard) then MainForm.SetControlTreeEnabled(MainForm.FVkReshadeCard, True);
      if Assigned(MainForm.FVkBuiltinCard) then MainForm.SetControlTreeEnabled(MainForm.FVkBuiltinCard, True);
      if Assigned(MainForm.FVkPipelineCard) then MainForm.SetControlTreeEnabled(MainForm.FVkPipelineCard, True);
      if Assigned(MainForm.FVkToggleCard) then MainForm.SetControlTreeEnabled(MainForm.FVkToggleCard, True);
      if IsPostProcessingActive then
        MainForm.SetSaveBtnEnabled(True);
    end;
  end
  else if FSelectedMethod = rmReshade then
  begin
    if Assigned(MainForm.FVkBasaltMissingBanner) then
      MainForm.FVkBasaltMissingBanner.Visible := False;
    if (not MainForm.IsReShadeInstalled) or (not TConfigManager.IsModuleEnabled(MODULE_RESHADE)) then
    begin
      if not Assigned(MainForm.FReshadeMissingBanner) then
        MainForm.FReshadeMissingBanner := MainForm.CreateDependencyWarningBanner(
          FBgPanel,
          'ReShade',
          '',
          'reshade',
          @MainForm.RecheckDependenciesClick,
          @MainForm.ViewStatusClick
        );
      MainForm.FReshadeMissingBanner.Parent := FBgPanel;
      MainForm.FReshadeMissingBanner.BringToFront;
      MainForm.FReshadeMissingBanner.Visible := True;
    end
    else
    begin
      if Assigned(MainForm.FReshadeMissingBanner) then
        MainForm.FReshadeMissingBanner.Visible := False;
    end;
    if IsPostProcessingActive then
      MainForm.SetSaveBtnEnabled(True);
  end
  else
  begin
    if Assigned(MainForm.FVkBasaltMissingBanner) then
      MainForm.FVkBasaltMissingBanner.Visible := False;
    if Assigned(MainForm.FReshadeMissingBanner) then
      MainForm.FReshadeMissingBanner.Visible := False;
    if IsPostProcessingActive then
      MainForm.SetSaveBtnEnabled(True);
  end;

  if Assigned(FScrollBox) then
    ReflowReShadeTab(FScrollBox.ClientWidth);
end;

procedure TReshadeTabHelper.ReshadeScrollBoxResize(Sender: TObject);
begin
  if GSuppressLayoutReflow then Exit;
  if Assigned(FScrollBox) then
    ReflowReShadeTab(FScrollBox.ClientWidth);
end;

procedure TReshadeTabHelper.ReflowReShadeTab(AContentW: Integer);
const
  TOP_ROW_H = 132;
  OPTIONS_H = 72;
  STATUS_H  = 126;
  BOTTOM_M  = 4;
var
  W, TargetCardW, CurY, TopRowY, i, CheckW: Integer;
  ClientH, TotalH, ShadersH, CardBottomTop: Integer;
  FixedBelow, BuiltinH, PipelineH, ReshadeH, MinReshadeH, MinShadersH, MinTotalH: Integer;
  PackStep, PackH, PackY, OptLabelW, NoticeH: Integer;
  SlotW, ProxyLeft, ProxyTitleW, ProxyComboLeft, ProxyComboW: Integer;
  MainForm: Tgoverlayform;
  LogoW_None, LogoW_Reshade, LogoW_VkBasalt, LogoW_VkPost: Integer;
  GroupW_None, GroupW_Reshade, GroupW_VkBasalt, GroupW_VkPost: Integer;
  InnerW, X1, X2, X3, X4, RadioY: Integer;
begin
  if not Assigned(FBgPanel) or not Assigned(FScrollBox) then Exit;

  CurY := MARGIN;
  ShadersH := 0;

  W := FScrollBox.ClientWidth;
  if AContentW > 100 then
    W := AContentW
  else if W < 500 then
    W := 500;

  FBgPanel.DisableAutoSizing;
  {$IFDEF LCLqt6}
  if FBgPanel.HandleAllocated then
    QWidget_setUpdatesEnabled(TQtWidget(FBgPanel.Handle).Widget, False);
  {$ENDIF}
  try

  FBgPanel.Width := W;
  TargetCardW := Max(200, W - (MARGIN * 2));

  MainForm := Tgoverlayform(FForm);

  // Ensure vkBasalt cards are parented to FBgPanel if created
  if Assigned(MainForm) and Assigned(MainForm.FVkReshadeCard) and (MainForm.FVkReshadeCard.Parent <> FBgPanel) then
  begin
    MainForm.FVkReshadeCard.Parent := FBgPanel;
    MainForm.FVkBuiltinCard.Parent := FBgPanel;
    MainForm.FVkPipelineCard.Parent := FBgPanel;
    MainForm.FVkToggleCard.Parent := FBgPanel;
  end;

  // Determine available client height
  ClientH := FScrollBox.ClientHeight;
  if ClientH < 400 then
  begin
    if Assigned(FForm) and (FForm.ClientHeight > 150) then
      ClientH := FForm.ClientHeight - 38
    else
      ClientH := 648;
  end;

  // vkBasalt warning banner at top of page (matching vkSumi tab style)
  if (FSelectedMethod = rmVkBasalt) and Assigned(MainForm) and
     Assigned(MainForm.FVkBasaltMissingBanner) and MainForm.FVkBasaltMissingBanner.Visible then
  begin
    MainForm.FVkBasaltMissingBanner.SetBounds(MARGIN, CurY, TargetCardW, 72);
    CurY := CurY + 72 + CARD_GAP;
  end;

  // ReShade warning banner at top of page (matching vkBasalt tab style)
  if (FSelectedMethod = rmReshade) and Assigned(MainForm) and
     Assigned(MainForm.FReshadeMissingBanner) and MainForm.FReshadeMissingBanner.Visible then
  begin
    MainForm.FReshadeMissingBanner.SetBounds(MARGIN, CurY, TargetCardW, 72);
    CurY := CurY + 72 + CARD_GAP;
  end;

  TopRowY := CurY;

  // 1. Method Card (occupies full available horizontal space, 3 selectable cards + header toggle)
  if Assigned(FMethodCard) then
  begin
    FMethodCard.SetBounds(MARGIN, TopRowY, TargetCardW, TOP_ROW_H);

    if Assigned(FMethodToggle) then
    begin
      InnerW := FMethodToggle.GetOptimalWidth;
      if InnerW < 40 then InnerW := 44;
      FMethodToggle.SetBounds(TargetCardW - 16 - InnerW, 8, InnerW, 22);
    end;

    SlotW := Max(72, (TargetCardW - 32 - 10 * 2) div 3);
    for i := 0 to 2 do
      if Assigned(FMethodCards[i]) then
        FMethodCards[i].SetBounds(16 + i * (SlotW + 10), 36, SlotW, 82);

    if Assigned(FReshadeLogoImg) then
    begin
      CalcOpticalLogoSize(FLogoMetrics[0].ImgW, FLogoMetrics[0].ImgH,
        FLogoMetrics[0].ContentW, FLogoMetrics[0].ContentH,
        Max(32, SlotW - 16), 52, LogoW_Reshade, GroupW_Reshade);
      FReshadeLogoImg.SetBounds((SlotW - LogoW_Reshade) div 2, (82 - GroupW_Reshade) div 2, LogoW_Reshade, GroupW_Reshade);
    end;

    if Assigned(FVkBasaltLogoImg) then
    begin
      CalcOpticalLogoSize(FLogoMetrics[1].ImgW, FLogoMetrics[1].ImgH,
        FLogoMetrics[1].ContentW, FLogoMetrics[1].ContentH,
        Max(32, SlotW - 16), 52, LogoW_VkBasalt, GroupW_VkBasalt);
      FVkBasaltLogoImg.SetBounds((SlotW - LogoW_VkBasalt) div 2, (82 - GroupW_VkBasalt) div 2, LogoW_VkBasalt, GroupW_VkBasalt);
    end;

    if Assigned(FVkPostLogoImg) then
    begin
      CalcOpticalLogoSize(FLogoMetrics[2].ImgW, FLogoMetrics[2].ImgH,
        FLogoMetrics[2].ContentW, FLogoMetrics[2].ContentH,
        Max(32, SlotW - 16), 52, LogoW_VkPost, GroupW_VkPost);
      FVkPostLogoImg.SetBounds((SlotW - LogoW_VkPost) div 2, (82 - GroupW_VkPost) div 2, LogoW_VkPost, GroupW_VkPost);
    end;

    for i := 0 to 2 do
      if Assigned(FMethodCards[i]) then
        FMethodCards[i].Invalidate;
  end;

  case FSelectedMethod of
    rmNone:
    begin
      if Assigned(FPlatformNoticePanel) then
        FPlatformNoticePanel.Visible := False;
      if Assigned(FStatusCard) then
        FStatusCard.Visible := False;
      if Assigned(FConfigCard) then
        FConfigCard.Visible := False;
      CurY := TopRowY + TOP_ROW_H + CARD_GAP;
      if Assigned(FNoneNoticeLbl) then
      begin
        FNoneNoticeLbl.SetBounds(MARGIN + 10, CurY + 10, TargetCardW - 20, 40);
        CurY := CurY + 60;
      end;
      TotalH := Max(ClientH, CurY + BOTTOM_M);
    end;

    rmReshade:
    begin
      if Assigned(FStatusCard) then
        FStatusCard.Visible := False;
      CurY := TopRowY + TOP_ROW_H + CARD_GAP;

      if Assigned(FPlatformNoticePanel) then
      begin
        NoticeH := IfThen(TargetCardW < 640, 44, 32);
        FPlatformNoticePanel.Visible := True;
        FPlatformNoticePanel.SetBounds(MARGIN, CurY, TargetCardW, NoticeH);
        CurY := CurY + NoticeH + CARD_GAP;
      end;

      // Options card: compact horizontal bar below Method card
      if Assigned(FConfigCard) then
      begin
        FConfigCard.Visible := True;
        FConfigCard.SetBounds(MARGIN, CurY, TargetCardW, OPTIONS_H);
        if Assigned(FConfigTitleLbl) then
        begin
          FConfigTitleLbl.Caption := 'Options';
          FConfigTitleLbl.SetBounds(CARD_P, 8, 120, 20);
        end;
        if Assigned(FProxyHintLbl) then
          FProxyHintLbl.SetBounds(CARD_P + 130, 9, Max(120, TargetCardW - CARD_P - (CARD_P + 130)), 18);

        OptLabelW := MeasureLabelWidth(FToggleTitleLbl, 55);
        if Assigned(FToggleTitleLbl) then
          FToggleTitleLbl.SetBounds(CARD_P, 38, OptLabelW, 20);
        if Assigned(FToggleBtn) then
          FToggleBtn.SetBounds(CARD_P + OptLabelW + 8, 34, 110, 28);

        ProxyLeft := CARD_P + OptLabelW + 8 + 110 + 36;
        ProxyTitleW := MeasureLabelWidth(FProxyTitleLbl, 75);
        if Assigned(FProxyTitleLbl) then
          FProxyTitleLbl.SetBounds(ProxyLeft, 38, ProxyTitleW, 20);
        if Assigned(FProxyComboBox) then
        begin
          ProxyComboLeft := ProxyLeft + ProxyTitleW + 8;
          ProxyComboW := Min(350, Max(160, TargetCardW - CARD_P - ProxyComboLeft));
          FProxyComboBox.SetBounds(ProxyComboLeft, 34, ProxyComboW, 28);
        end;
      end;

      CurY := CurY + OPTIONS_H + CARD_GAP;
      MinShadersH := 280;
      MinTotalH := CurY + MinShadersH + BOTTOM_M;
      TotalH := Max(ClientH, MinTotalH);
      ShadersH := TotalH - BOTTOM_M - CurY;

      // Shaders card expands vertically to fill reclaimed height
      if Assigned(FShadersCard) then
      begin
        FShadersCard.SetBounds(MARGIN, CurY, TargetCardW, ShadersH);
        if Assigned(FOpenShadersBtn) then
          FOpenShadersBtn.Left := Max(150, TargetCardW - CARD_P - FOpenShadersBtn.Width);
      end;

      CurY := CurY + ShadersH + BOTTOM_M;
    end;

    rmVkBasalt:
    begin
      if Assigned(FPlatformNoticePanel) then
        FPlatformNoticePanel.Visible := False;
      if Assigned(FStatusCard) then
        FStatusCard.Visible := False;
      if Assigned(FConfigCard) then
        FConfigCard.Visible := False;
      if Assigned(MainForm) and Assigned(MainForm.FVkToggleCard) then
        MainForm.FVkToggleCard.Visible := False;

      CurY := TopRowY + TOP_ROW_H + CARD_GAP;
      BuiltinH := 148;
      PipelineH := 72;
      FixedBelow := CARD_GAP + BuiltinH + CARD_GAP + PipelineH + BOTTOM_M;
      MinReshadeH := 110;
      MinTotalH := CurY + MinReshadeH + FixedBelow;
      TotalH := Max(ClientH, MinTotalH);
      ReshadeH := TotalH - CurY - FixedBelow;

      // Reshade effects card expands vertically to take available space directly below Method
      if Assigned(MainForm) and Assigned(MainForm.FVkReshadeCard) then
      begin
        MainForm.FVkReshadeCard.SetBounds(MARGIN, CurY, TargetCardW, ReshadeH);
        CurY := CurY + ReshadeH + CARD_GAP;
      end;

      if Assigned(MainForm) and Assigned(MainForm.FVkBuiltinCard) then
      begin
        MainForm.FVkBuiltinCard.SetBounds(MARGIN, CurY, TargetCardW, BuiltinH);
        CurY := CurY + BuiltinH + CARD_GAP;
      end;

      // Effect Pipeline card anchored at the bottom
      if Assigned(MainForm) and Assigned(MainForm.FVkPipelineCard) then
      begin
        MainForm.FVkPipelineCard.SetBounds(MARGIN, CurY, TargetCardW, PipelineH);
        CurY := CurY + PipelineH + BOTTOM_M;
      end;

      if Assigned(MainForm) then
        MainForm.ReflowVkBasaltTab(TargetCardW);
    end;

    rmVkPost:
    begin
      if Assigned(FPlatformNoticePanel) then
        FPlatformNoticePanel.Visible := False;
      if Assigned(FStatusCard) then
        FStatusCard.Visible := False;
      if Assigned(FConfigCard) then
        FConfigCard.Visible := False;
      CurY := TopRowY + TOP_ROW_H + CARD_GAP;
      MinTotalH := CurY + 300 + CARD_GAP + 82 + BOTTOM_M;
      TotalH := Max(ClientH, MinTotalH);
      if Assigned(FVkPostHelper) then
        CurY := FVkPostHelper.ReflowLayout(MARGIN, TargetCardW, CurY, TotalH - CurY - BOTTOM_M);
      CurY := CurY + BOTTOM_M;
    end;
  end;

  FBgPanel.Height := Max(FScrollBox.ClientHeight, CurY);

  // Status card internal layout
  if Assigned(FStatusCard) then
  begin
    FStatusCard.Width := TargetCardW;
    CheckW := 130;

    // Row 1: ReShade
    if Assigned(FStatDot) then
      FStatDot.SetBounds(CARD_P, 46, 8, 8);
    if Assigned(FStatNameLbl) then
    begin
      FStatNameLbl.Left := CARD_P + 14;
      FStatNameLbl.Top := 42;
    end;
    if Assigned(FStatVerLbl) and Assigned(FStatNameLbl) then
    begin
      FStatVerLbl.Left := FStatNameLbl.Left + FStatNameLbl.Width + 12;
      FStatVerLbl.Top := 42;
      FStatVerLbl.AdjustSize;
    end;
    if Assigned(FUpdateBtn) and Assigned(FStatVerLbl) then
      FUpdateBtn.SetBounds(FStatVerLbl.Left + FStatVerLbl.Width + 16, 36, CheckW, 28);

    // Row 2: vkBasalt (below ReShade)
    if Assigned(FVkStatDot) then
      FVkStatDot.SetBounds(CARD_P, 72, 8, 8);
    if Assigned(FVkStatNameLbl) then
    begin
      FVkStatNameLbl.Left := CARD_P + 14;
      FVkStatNameLbl.Top := 68;
    end;
    if Assigned(FVkStatVerLbl) and Assigned(FVkStatNameLbl) then
    begin
      FVkStatVerLbl.Left := FVkStatNameLbl.Left + FVkStatNameLbl.Width + 12;
      FVkStatVerLbl.Top := 68;
    end;

    // Row 3: vkPost (below vkBasalt)
    if Assigned(FVkPostStatDot) then
      FVkPostStatDot.SetBounds(CARD_P, 98, 8, 8);
    if Assigned(FVkPostStatNameLbl) then
    begin
      FVkPostStatNameLbl.Left := CARD_P + 14;
      FVkPostStatNameLbl.Top := 94;
    end;
    if Assigned(FVkPostStatVerLbl) and Assigned(FVkPostStatNameLbl) then
    begin
      FVkPostStatVerLbl.Left := FVkPostStatNameLbl.Left + FVkPostStatNameLbl.Width + 12;
      FVkPostStatVerLbl.Top := 94;
      FVkPostStatVerLbl.AdjustSize;
    end;
    if Assigned(FVkPostInstallBtn) and Assigned(FVkPostStatVerLbl) then
      FVkPostInstallBtn.SetBounds(FVkPostStatVerLbl.Left + FVkPostStatVerLbl.Width + 16, 88, CheckW, 26);
  end;

  // Shader packs internal layout
  if Assigned(FShadersCard) and (FSelectedMethod = rmReshade) then
  begin
    PackStep := (ShadersH - 36 - 8) div RESHADE_PACK_COUNT;
    if PackStep > 62 then PackStep := 62;
    if PackStep < 46 then PackStep := 46;
    PackH := Min(52, PackStep - 6);
    PackY := 36;

    for i := 0 to Length(FPackPanels) - 1 do
    begin
      if Assigned(FPackPanels[i]) then
      begin
        FPackPanels[i].SetBounds(CARD_P, PackY, TargetCardW - (CARD_P * 2), PackH);
        if Assigned(FPackActionBtns[i]) then
        begin
          FPackActionBtns[i].Left := FPackPanels[i].Width - 120;
          FPackActionBtns[i].Top := (PackH - 28) div 2;
        end;
        if Assigned(FPackStatusLbls[i]) then
        begin
          FPackStatusLbls[i].Left := FPackPanels[i].Width - 230;
          FPackStatusLbls[i].Top := (PackH - 20) div 2;
        end;
        if Assigned(FPackNameLbls[i]) then
        begin
          FPackNameLbls[i].Left := 10;
          FPackNameLbls[i].Top := IfThen(PackH >= 48, 6, 3);
        end;
        if Assigned(FPackDescLbls[i]) then
        begin
          FPackDescLbls[i].Left := 10;
          FPackDescLbls[i].Top := IfThen(PackH >= 48, 26, 20);
          FPackDescLbls[i].Width := Max(100, FPackPanels[i].Width - 250);
        end;
        Inc(PackY, PackStep);
      end;
    end;
  end;
  finally
    {$IFDEF LCLqt6}
    if FBgPanel.HandleAllocated then
      QWidget_setUpdatesEnabled(TQtWidget(FBgPanel.Handle).Widget, True);
    {$ENDIF}
    FBgPanel.EnableAutoSizing;
  end;
end;

procedure TReshadeTabHelper.RefreshStatus;
const
  CLR_OK     = $0044BB44;   // green — library found
  CLR_NONE   = $00666666;   // gray  — not installed
  CYAN_VER   = $00F0BE30;
  CLR_UPDATE = $0044AAFF;   // blue highlight — update available
var
  BinDir, ShadersDir, CheckPath, VkVer, InstalledVer: string;
  i: Integer;
  IsInstalled, HasDll, VkInstalled: Boolean;
begin
  BinDir := IncludeTrailingPathDelimiter(GetReShadeBinPath);
  ShadersDir := IncludeTrailingPathDelimiter(GetReShadeShadersPath);

  // ReShade status
  HasDll := FileExists(BinDir + 'ReShade64.dll') or FileExists(BinDir + 'ReShade32.dll');
  InstalledVer := GetReShadeInstalledVersion;
  if FUpdateAvailable and not IsReShadeUpdateAvailable(InstalledVer, FRemoteVersion) then
    FUpdateAvailable := False;

  if Assigned(FStatDot) and Assigned(FStatVerLbl) then
  begin
    if HasDll then
    begin
      FStatDot.Brush.Color := CLR_OK;
      if FUpdateAvailable and (FRemoteVersion <> '') then
      begin
        FStatVerLbl.Caption := InstalledVer + ' → ' + FRemoteVersion + ' (Add-on Edition)';
        FStatVerLbl.Font.Color := CLR_UPDATE;
        if Assigned(FUpdateBtn) and (not FCheckingUpdate) and FUpdateBtn.Enabled then
          FUpdateBtn.Caption := 'Update';
      end
      else
      begin
        FStatVerLbl.Caption := InstalledVer + ' (Add-on Edition)';
        FStatVerLbl.Font.Color := CYAN_VER;
        if Assigned(FUpdateBtn) and (not FCheckingUpdate) and FUpdateBtn.Enabled then
          FUpdateBtn.Caption := 'Check updates';
      end;
    end
    else
    begin
      FStatDot.Brush.Color := CLR_NONE;
      FStatVerLbl.Caption := '—';
      FStatVerLbl.Font.Color := CLR_NONE;
      if Assigned(FUpdateBtn) and (not FCheckingUpdate) and FUpdateBtn.Enabled then
        FUpdateBtn.Caption := 'Check updates';
    end;
    if Assigned(FStatNameLbl) then
      FStatVerLbl.Left := FStatNameLbl.Left + FStatNameLbl.Width + 12;
    FStatVerLbl.AdjustSize;
    if Assigned(FUpdateBtn) then
      FUpdateBtn.Left := FStatVerLbl.Left + FStatVerLbl.Width + 16;
  end;

  // vkBasalt status
  if Assigned(FVkStatDot) and Assigned(FVkStatVerLbl) then
  begin
    VkVer := '';
    VkInstalled := False;
    if Assigned(FForm) and (FForm is Tgoverlayform) then
    begin
      VkInstalled := Tgoverlayform(FForm).IsVkBasaltInstalled;
      if VkInstalled then
        VkVer := Tgoverlayform(FForm).GetVkBasaltVersion;
    end;

    if VkInstalled then
    begin
      FVkStatDot.Brush.Color := CLR_OK;
      if VkVer <> '' then
        FVkStatVerLbl.Caption := VkVer
      else
        FVkStatVerLbl.Caption := 'Installed';
      FVkStatVerLbl.Font.Color := CYAN_VER;
    end
    else
    begin
      FVkStatDot.Brush.Color := CLR_NONE;
      FVkStatVerLbl.Caption := '—';
      FVkStatVerLbl.Font.Color := CLR_NONE;
    end;
    if Assigned(FVkStatNameLbl) then
      FVkStatVerLbl.Left := FVkStatNameLbl.Left + FVkStatNameLbl.Width + 12;
  end;

  // vkPost status
  if Assigned(FVkPostStatDot) and Assigned(FVkPostStatVerLbl) then
  begin
    VkInstalled := IsVkPostInstalled;
    VkVer := ReadLocalVkPostVersion;
    if VkInstalled then
    begin
      FVkPostStatDot.Brush.Color := CLR_OK;
      if VkVer <> '' then
        FVkPostStatVerLbl.Caption := VkVer
      else
        FVkPostStatVerLbl.Caption := 'Installed';
      FVkPostStatVerLbl.Font.Color := CYAN_VER;
    end
    else
    begin
      FVkPostStatDot.Brush.Color := CLR_NONE;
      FVkPostStatVerLbl.Caption := '—';
      FVkPostStatVerLbl.Font.Color := CLR_NONE;
    end;
    if Assigned(FVkPostStatNameLbl) then
      FVkPostStatVerLbl.Left := FVkPostStatNameLbl.Left + FVkPostStatNameLbl.Width + 12;
    FVkPostStatVerLbl.AdjustSize;
    if Assigned(FVkPostInstallBtn) then
      FVkPostInstallBtn.Left := FVkPostStatVerLbl.Left + FVkPostStatVerLbl.Width + 16;
  end;
  // Shaders status
  for i := 0 to RESHADE_PACK_COUNT - 1 do
  begin
    CheckPath := ShadersDir + 'Shaders' + PathDelim + RESHADE_PACKS[i].CheckFile;
    IsInstalled := FileExists(CheckPath) or (DirectoryExists(ShadersDir + 'Shaders') and (i = 0));
    if not IsInstalled then
    begin
      case i of
        3: IsInstalled := FileExists(ShadersDir + 'Shaders' + PathDelim + 'Clarity.fx') or
                          FileExists(ShadersDir + 'Shaders' + PathDelim + 'BloomingHDR.fx') or
                          FileExists(ShadersDir + 'Shaders' + PathDelim + 'RadiantGI.fx');
        4: IsInstalled := FileExists(ShadersDir + 'Shaders' + PathDelim + 'PD80_01A_RT_Correct_Contrast.fx') or
                          FileExists(ShadersDir + 'Shaders' + PathDelim + 'PD80_01_Color_Gamut.fx') or
                          FileExists(ShadersDir + 'Shaders' + PathDelim + 'prod80_01A_RT_Correct_Color.fx');
      end;
    end;

    FPackActionBtns[i].Enabled := True;
    if IsInstalled then
    begin
      FPackStatusLbls[i].Caption := '✔ Installed';
      FPackStatusLbls[i].Font.Color := clGreen;
      FPackActionBtns[i].Caption := 'Re-install';
    end
    else
    begin
      FPackStatusLbls[i].Caption := 'Not installed';
      FPackStatusLbls[i].Font.Color := clMedGray;
      FPackActionBtns[i].Caption := 'Install';
    end;
  end;
end;

procedure TReshadeTabHelper.OnPackActionClick(Sender: TObject);
var
  Idx: Integer;
  Btn: TBitBtn;
begin
  if not (Sender is TBitBtn) then Exit;
  Btn := TBitBtn(Sender);
  Idx := Btn.Tag;
  if (Idx >= 0) and (Idx < RESHADE_PACK_COUNT) then
  begin
    Btn.Enabled := False;
    Btn.Caption := 'Downloading...';
    TReshadeAsyncInstallThread.Create(Self, Idx, False);
  end;
end;

procedure TReshadeTabHelper.SetUpdateState(AAvailable: Boolean; const ARemoteVer: string);
begin
  FUpdateAvailable := AAvailable;
  FRemoteVersion := Trim(ARemoteVer);
  if Assigned(FUpdateBtn) and (not FCheckingUpdate) then
    FUpdateBtn.Enabled := True;
  RefreshStatus;
  if Assigned(FForm) and (FForm is Tgoverlayform) then
    Tgoverlayform(FForm).RefreshHomeModuleStatus;
  if Assigned(FScrollBox) and (FScrollBox.ClientWidth > 0) then
    ReflowReShadeTab(FScrollBox.ClientWidth);
end;

procedure TReshadeTabHelper.CheckForUpdates(AInteractive: Boolean = False);
var
  BinDir: string;
  HasDll: Boolean;
begin
  if FCheckingUpdate then Exit;

  BinDir := IncludeTrailingPathDelimiter(GetReShadeBinPath);
  HasDll := FileExists(BinDir + 'ReShade64.dll') or FileExists(BinDir + 'ReShade32.dll');
  if (not HasDll) and (not AInteractive) then Exit;

  FCheckingUpdate := True;
  if AInteractive and Assigned(FUpdateBtn) then
  begin
    FUpdateBtn.Enabled := False;
    FUpdateBtn.Caption := 'Checking...';
  end;
  FCheckThread := TReshadeCheckUpdateThread.Create(Self, AInteractive);
end;

procedure TReshadeTabHelper.OnUpdateBtnClick(Sender: TObject);
var
  BinDir: string;
  HasDll: Boolean;
begin
  BinDir := IncludeTrailingPathDelimiter(GetReShadeBinPath);
  HasDll := FileExists(BinDir + 'ReShade64.dll') or FileExists(BinDir + 'ReShade32.dll');

  if FUpdateAvailable or (not HasDll) then
  begin
    FUpdateBtn.Enabled := False;
    FUpdateBtn.Caption := 'Updating...';
    FInstallThread := TReshadeAsyncInstallThread.Create(Self, -1, True);
  end
  else
    CheckForUpdates(True);
end;

procedure TReshadeTabHelper.OnOpenShadersBtnClick(Sender: TObject);
var
  ShadersDir: string;
begin
  ShadersDir := GetReShadeShadersPath;
  EnsureReShadeDirectories;
  ExecuteShellCommand('xdg-open ' + QuotedStr(ShadersDir) + ' &');
end;

procedure TReshadeTabHelper.OnHotkeyChange(Sender: TObject);
begin
  case FHotkeyComboBox.ItemIndex of
    0: FHotkeyValue := '36,0,0,0';       // Home
    1: FHotkeyValue := '113,0,1,0';      // Shift+F2
    2: FHotkeyValue := '35,0,0,0';       // End
    3: FHotkeyValue := '45,0,0,0';       // Insert
    4: FHotkeyValue := '33,0,0,0';       // Page Up
    5: FHotkeyValue := '122,0,0,0';      // F11
  end;
  if Assigned(FToggleBtn) then
    FToggleBtn.Caption := '⌨ ' + ReShadeKeyToDisplayName(FHotkeyValue);
  if FLoading then Exit;
  SaveConfig;
  if Assigned(FForm) and (FForm is Tgoverlayform) and not Tgoverlayform(FForm).FLoadingConfig then
    Tgoverlayform(FForm).StartAutoSaveTimer;
end;

function GetReshadeProxyDllName(Index: Integer): string;
begin
  case Index of
    0: Result := 'dxgi.dll';
    1: Result := 'd3d11.dll';
    2: Result := 'd3d12.dll';
    3: Result := 'd3d9.dll';
    4: Result := 'opengl32.dll';
  else
    Result := 'dxgi.dll';
  end;
end;

function TReshadeTabHelper.GetCurrentProxyDll: string;
begin
  if not Assigned(FProxyComboBox) or (FProxyComboBox.ItemIndex < 0) then
  begin
    Result := 'dxgi.dll';
    Exit;
  end;
  Result := GetReshadeProxyDllName(FProxyComboBox.ItemIndex);
end;

function TReshadeTabHelper.PromptDxgiResolution: Integer;
begin
  if FAutoConfirmProxyResolution <> 0 then
    Result := FAutoConfirmProxyResolution
  else if Application.Title = 'goverlay-gui-tests' then
    Result := mrYes
  else
    Result := MessageDlg('Proxy DLL Conflict',
      'OptiScaler is currently using "dxgi.dll".' + LineEnding + LineEnding +
      'ReShade works best with "dxgi.dll" because it supports both DirectX 11 and DirectX 12 games, whereas other ReShade proxies are tied to a specific DirectX version.' + LineEnding + LineEnding +
      'OptiScaler works reliably with "version.dll".' + LineEnding + LineEnding +
      'Would you like to switch OptiScaler to "version.dll" so ReShade can use "dxgi.dll"?',
      mtConfirmation, [mbYes, mbNo], 0);
end;

procedure TReshadeTabHelper.OnProxyChange(Sender: TObject);
var
  NewDll, OptiDll: string;
  MainForm: Tgoverlayform;
  OptIdx, Res: Integer;
begin
  if FLoading then Exit;

  MainForm := Tgoverlayform(FForm);
  NewDll := GetReshadeProxyDllName(FProxyComboBox.ItemIndex);

  if Assigned(MainForm) and MainForm.IsOptiScalerActive then
  begin
    OptiDll := MainForm.GetOptiScalerProxyDll;
    if (OptiDll <> '') and SameText(NewDll, OptiDll) then
    begin
      if SameText(NewDll, 'dxgi.dll') then
      begin
        Res := PromptDxgiResolution;
        if Res = mrYes then
        begin
          if Assigned(MainForm.filenameComboBox) then
          begin
            OptIdx := MainForm.filenameComboBox.Items.IndexOf('version.dll');
            if OptIdx >= 0 then
              MainForm.filenameComboBox.ItemIndex := OptIdx;
            MainForm.FPreviousFilenameIndex := MainForm.filenameComboBox.ItemIndex;
          end;
          MainForm.SaveOptiScalerConfig(True);
          if not MainForm.FLoadingConfig then
            MainForm.StartAutoSaveTimer;

          FPreviousProxyIndex := FProxyComboBox.ItemIndex;
          SaveConfig;
          if not MainForm.FLoadingConfig then
            MainForm.StartAutoSaveTimer;

          ShowToast(ntSuccess, 'OptiScaler switched to version.dll. ReShade configured with dxgi.dll.', 4000);
          Exit;
        end
        else
        begin
          FProxyComboBox.ItemIndex := FPreviousProxyIndex;
          ShowToast(ntWarning, 'ReShade cannot use dxgi.dll while OptiScaler is using it. Please select a different proxy DLL.', 4000);
          Exit;
        end;
      end
      else
      begin
        FProxyComboBox.ItemIndex := FPreviousProxyIndex;
        ShowToast(ntWarning, Format('Proxy DLL "%s" is already in use by OptiScaler. Choose a different Proxy DLL.', [NewDll]), 4000);
        Exit;
      end;
    end;
  end;

  FPreviousProxyIndex := FProxyComboBox.ItemIndex;
  SaveConfig;
  if Assigned(FForm) and (FForm is Tgoverlayform) and not Tgoverlayform(FForm).FLoadingConfig then
    Tgoverlayform(FForm).StartAutoSaveTimer;
end;

function FindSteamUserRegPath(const AGamePath, AAppId: string): string;
var
  P: Integer;
  Candidate: string;
begin
  Result := '';
  if AAppId = '' then Exit;
  P := Pos('/common/', AGamePath);
  if P > 0 then
  begin
    Candidate := Copy(AGamePath, 1, P - 1) + '/compatdata/' + AAppId + '/pfx/user.reg';
    if FileExists(Candidate) then
      Exit(Candidate);
  end;
  Candidate := GetUserDir + '.local/share/Steam/steamapps/compatdata/' + AAppId + '/pfx/user.reg';
  if FileExists(Candidate) then
    Result := Candidate;
end;

function IsD3DCompiler47Installed(const AGamePath, AAppId: string): Boolean;
var
  UserRegPath, Line: string;
  SL: TStringList;
  i: Integer;
begin
  Result := False;
  if (AGamePath <> '') and FileExists(IncludeTrailingPathDelimiter(AGamePath) + 'd3dcompiler_47.dll') then
    Exit(True);

  UserRegPath := FindSteamUserRegPath(AGamePath, AAppId);
  if UserRegPath = '' then Exit;

  SL := TStringList.Create;
  try
    try
      SL.LoadFromFile(UserRegPath);
      for i := 0 to SL.Count - 1 do
      begin
        Line := LowerCase(Trim(SL[i]));
        // winetricks/protontricks prefix the DLL name with '*'
        if ((Pos('"d3dcompiler_47"', Line) = 1) or (Pos('"*d3dcompiler_47"', Line) = 1)) and
           (Pos('native', Line) > 0) then
          Exit(True);
      end;
    except
      // ignore read errors
    end;
  finally
    SL.Free;
  end;
end;

function RunProtontricksD3DCompiler47(const AAppId: string; out AErrorOutput: string): Boolean;
var
  Proc: TProcess;
  ProgressForm: TForm;
  TitleLbl, StatusLbl: TLabel;
  ProgressBar: TProgressBar;
  OutSL: TStringList;
  Buf: array[0..4095] of Byte;
  BytesRead: Integer;
  RawOut: string;
begin
  Result := False;
  AErrorOutput := '';
  if AAppId = '' then Exit;

  ProgressForm := TForm.Create(nil);
  try
    ProgressForm.Caption := 'Protontricks - d3dcompiler_47';
    ProgressForm.Width := 420;
    ProgressForm.Height := 130;
    ProgressForm.Position := poScreenCenter;
    ProgressForm.BorderStyle := bsDialog;
    ProgressForm.BorderIcons := [];
    ApplyTheme(ProgressForm, CurrentTheme);

    TitleLbl := TLabel.Create(ProgressForm);
    TitleLbl.Parent := ProgressForm;
    TitleLbl.Caption := 'Installing native d3dcompiler_47...';
    TitleLbl.Font.Name := UI_FONT_FAMILY;
    TitleLbl.Font.Size := 10;
    TitleLbl.Font.Style := [fsBold];
    TitleLbl.SetBounds(18, 16, 384, 22);

    StatusLbl := TLabel.Create(ProgressForm);
    StatusLbl.Parent := ProgressForm;
    StatusLbl.Caption := 'Running protontricks for Steam AppID ' + AAppId + '. Please wait...';
    StatusLbl.Font.Name := UI_FONT_FAMILY;
    StatusLbl.Font.Size := 9;
    StatusLbl.Font.Color := CLR_TEXT_MUTED;
    StatusLbl.SetBounds(18, 42, 384, 20);

    ProgressBar := TProgressBar.Create(ProgressForm);
    ProgressBar.Parent := ProgressForm;
    ProgressBar.Style := pbstMarquee;
    ProgressBar.SetBounds(18, 74, 384, 24);

    ProgressForm.Show;
    Application.ProcessMessages;

    RawOut := '';
    Proc := TProcess.Create(nil);
    try
      try
        ConfigureProtontricksProcess(Proc);
        Proc.Parameters.Add(AAppId);
        Proc.Parameters.Add('-q');
        Proc.Parameters.Add('d3dcompiler_47');
        Proc.Options := [poUsePipes, poNoConsole, poStderrToOutPut];
        Screen.Cursor := crHourGlass;
        try
          Proc.Execute;
          while Proc.Running do
          begin
            while Proc.Output.NumBytesAvailable > 0 do
            begin
              BytesRead := Proc.Output.Read(Buf, SizeOf(Buf));
              if BytesRead > 0 then
                RawOut := RawOut + Copy(PAnsiChar(@Buf[0]), 1, BytesRead);
            end;
            Application.ProcessMessages;
            Sleep(50);
          end;
          while Proc.Output.NumBytesAvailable > 0 do
          begin
            BytesRead := Proc.Output.Read(Buf, SizeOf(Buf));
            if BytesRead > 0 then
              RawOut := RawOut + Copy(PAnsiChar(@Buf[0]), 1, BytesRead);
          end;
          Result := Proc.ExitCode = 0;
          if not Result then
          begin
            OutSL := TStringList.Create;
            try
              OutSL.Text := Trim(RawOut);
              if OutSL.Count > 4 then
              begin
                while OutSL.Count > 4 do
                  OutSL.Delete(0);
              end;
              AErrorOutput := Trim(OutSL.Text);
            finally
              OutSL.Free;
            end;
          end;
        finally
          Screen.Cursor := crDefault;
        end;
      except
        on E: Exception do
        begin
          Result := False;
          AErrorOutput := E.Message;
        end;
      end;
    finally
      Proc.Free;
    end;
  finally
    ProgressForm.Close;
    ProgressForm.Free;
  end;
end;

procedure TReshadeTabHelper.LoadConfig;
var
  IniPath, ConfPath, TargetExe, ExePath, WinExePath, RecProxy: string;
  Ini: TIniFile;
  KeyVal, ProxyVal, ReshadeVal, VkBasaltVal, VkPostVal: string;
  LoadedMethod: TReshadeMethod;
  HasExplicitReshadeDll, HasExe, IsNative: Boolean;
  MainForm: Tgoverlayform;
begin
  FLoading := True;
  try
    LoadedMethod := rmNone;
    HasExplicitReshadeDll := False;
    FIsNativeLinuxGame := False;
    FDetectedApi := gapiUnknown;
    TargetExe := '';

    IniPath := IncludeTrailingPathDelimiter(GetReShadeBasePath) + 'ReShade.ini';
    if FileExists(IniPath) then
    begin
      Ini := TIniFile.Create(IniPath);
      try
        KeyVal := Ini.ReadString('INPUT', 'KeyOverlay', Ini.ReadString('GENERAL', 'KeyOverlay', '36,0,0,0'));
        FHotkeyValue := KeyVal;
        SyncHotkeyUI;

        ProxyVal := Ini.ReadString('GOVERLAY', 'DefaultProxy', 'dxgi.dll');
        if SameText(ProxyVal, 'dxgi.dll') then FProxyComboBox.ItemIndex := 0
        else if SameText(ProxyVal, 'd3d11.dll') then FProxyComboBox.ItemIndex := 1
        else if SameText(ProxyVal, 'd3d12.dll') then FProxyComboBox.ItemIndex := 2
        else if SameText(ProxyVal, 'd3d9.dll') then FProxyComboBox.ItemIndex := 3
        else if SameText(ProxyVal, 'opengl32.dll') then FProxyComboBox.ItemIndex := 4
        else FProxyComboBox.ItemIndex := 0;

        if Ini.ReadString('GOVERLAY', 'Enabled', '0') = '1' then
          LoadedMethod := rmReshade;
      finally
        Ini.Free;
      end;
    end
    else
    begin
      FHotkeyValue := '36,0,0,0';
      SyncHotkeyUI;
    end;

    if Assigned(FForm) and (FForm is Tgoverlayform) then
    begin
      MainForm := Tgoverlayform(FForm);
      ConfPath := MainForm.GetEffectiveConfigDir + 'bgmod.conf';
      if FileExists(ConfPath) then
      begin
        Ini := TIniFile.Create(ConfPath);
        try
          ReshadeVal := Ini.ReadString('Config', 'GOVERLAY_RESHADE', '0');
          VkBasaltVal := Ini.ReadString('Config', 'GOVERLAY_VKBASALT', '0');
          VkPostVal := Ini.ReadString('Config', 'GOVERLAY_VKPOST', '0');

          if ReshadeVal = '1' then
            LoadedMethod := rmReshade
          else if VkPostVal = '1' then
            LoadedMethod := rmVkPost
          else if VkBasaltVal = '1' then
            LoadedMethod := rmVkBasalt
          else
            LoadedMethod := rmNone;

          TargetExe := Trim(Ini.ReadString('Config', 'TARGET_EXE', ''));
          ProxyVal := Ini.ReadString('Config', 'RESHADE_DLL', '');
          if ProxyVal <> '' then
          begin
            HasExplicitReshadeDll := True;
            if SameText(ProxyVal, 'dxgi.dll') then FProxyComboBox.ItemIndex := 0
            else if SameText(ProxyVal, 'd3d11.dll') then FProxyComboBox.ItemIndex := 1
            else if SameText(ProxyVal, 'd3d12.dll') then FProxyComboBox.ItemIndex := 2
            else if SameText(ProxyVal, 'd3d9.dll') then FProxyComboBox.ItemIndex := 3
            else if SameText(ProxyVal, 'opengl32.dll') then FProxyComboBox.ItemIndex := 4;
          end;
        finally
          Ini.Free;
        end;
      end;

      if (MainForm.FActiveGameName <> '') and (MainForm.FActiveGamePath <> '') then
      begin
        WinExePath := FindMainGameExecutable(MainForm.FActiveGamePath);
        if InspectGameFolder(MainForm.FActiveGamePath, 2, HasExe, IsNative) then
          FIsNativeLinuxGame := HasExe and IsNative and (WinExePath = '');

        if TargetExe <> '' then
          ExePath := IncludeTrailingPathDelimiter(MainForm.FActiveGamePath) + TargetExe
        else
          ExePath := '';
        if (ExePath = '') or not FileExists(ExePath) then
          ExePath := WinExePath;
        if ExePath <> '' then
          FDetectedApi := DetectPEGraphicsApi(ExePath);
      end;
    end;

    UpdatePlatformNotice;

    RecProxy := RecommendedProxyForApi(FDetectedApi);
    if Assigned(FProxyHintLbl) then
    begin
      if (FDetectedApi <> gapiUnknown) and (RecProxy <> '') then
      begin
        FProxyHintLbl.Caption := 'Detected ' + GraphicsApiDisplayName(FDetectedApi) +
          ' — recommended proxy: ' + RecProxy;
        FProxyHintLbl.Visible := True;
      end
      else
      begin
        FProxyHintLbl.Caption := '';
        FProxyHintLbl.Visible := False;
      end;
    end;

    // For unconfigured per-game profiles, pre-select d3d9.dll when DX9 is detected
    if (not HasExplicitReshadeDll) and (FDetectedApi = gapiDX9) then
      FProxyComboBox.ItemIndex := 3;

    FPreviousProxyIndex := FProxyComboBox.ItemIndex;
    ApplyMethodSelection(LoadedMethod, False);
    if Assigned(FVkPostHelper) and Assigned(FForm) and (FForm is Tgoverlayform) then
    begin
      FVkPostHelper.Version := GVERSION;
      FVkPostHelper.Channel := GCHANNEL;
      FVkPostHelper.ActiveGameName := Tgoverlayform(FForm).FActiveGameName;
      FVkPostHelper.LoadConfig;
    end;
  finally
    FLoading := False;
  end;
end;

procedure TReshadeTabHelper.ResetD3DCompilerPromptState;
begin
  FD3DCompilerDeclinedAppIds.Clear;
  FD3DCompilerShownAppId := '';
end;

procedure TReshadeTabHelper.OfferD3DCompiler47(const AProxyDll: string; AFromApply: Boolean);
var
  MainForm: Tgoverlayform;
  AppId, ErrOut, UserRegPath: string;
  Answer: Integer;
  HasExe, IsNative: Boolean;
begin
  if not (Assigned(FForm) and (FForm is Tgoverlayform)) then Exit;
  MainForm := Tgoverlayform(FForm);
  AppId := MainForm.FActiveGameAppId;

  if SameText(AProxyDll, 'opengl32.dll') or (MainForm.FActiveGameName = '') or (AppId = '') then Exit;
  if FD3DCompilerDeclinedAppIds.IndexOf(AppId) >= 0 then Exit;
  // Changing settings mentions a game once; Apply checks every time
  if (not AFromApply) and (FD3DCompilerShownAppId = AppId) then Exit;
  if IsD3DCompiler47Installed(MainForm.FActiveGamePath, AppId) then Exit;

  UserRegPath := FindSteamUserRegPath(MainForm.FActiveGamePath, AppId);
  if UserRegPath = '' then
  begin
    // A native Linux game has no Proton prefix to install into
    if (MainForm.FActiveGamePath <> '') and
       InspectGameFolder(MainForm.FActiveGamePath, 2, HasExe, IsNative) and HasExe and IsNative and
       (FindMainGameExecutable(MainForm.FActiveGamePath) = '') then Exit;

    FD3DCompilerShownAppId := AppId;
    Inc(FD3DCompilerOfferCount);
    if FD3DCompilerAutoAnswer = 0 then
      ShowMessage('Proton prefix not found for this game yet.' + LineEnding + LineEnding +
        'Launch the game once with Proton in Steam first, then click Apply again to install native d3dcompiler_47 via protontricks.');
    Exit;
  end;

  FD3DCompilerShownAppId := AppId;
  Inc(FD3DCompilerOfferCount);

  if FD3DCompilerAutoAnswer <> 0 then
    Answer := FD3DCompilerAutoAnswer
  else
    Answer := MessageDlg('DirectX Shader Compiler (d3dcompiler_47)',
      'DirectX games require native d3dcompiler_47.dll for ReShade shaders to compile under Proton (otherwise shaders fail with E5002 / E5017).' + LineEnding + LineEnding +
      'Install d3dcompiler_47 into this game''s Proton prefix using protontricks now?',
      mtConfirmation, [mbYes, mbNo], 0);

  if Answer <> mrYes then
  begin
    FD3DCompilerDeclinedAppIds.Add(AppId);
    Exit;
  end;
  if FD3DCompilerAutoAnswer <> 0 then Exit;

  if RunProtontricksD3DCompiler47(AppId, ErrOut) then
    ShowMessage('d3dcompiler_47 installed successfully in the Proton prefix.')
  else if ErrOut <> '' then
    ShowMessage('Could not install d3dcompiler_47 via protontricks:' + LineEnding + LineEnding + ErrOut)
  else
    ShowMessage('Could not install d3dcompiler_47 via protontricks. Make sure protontricks is installed.');
end;

procedure TReshadeTabHelper.OfferD3DCompiler47OnApply;
var
  MainForm: Tgoverlayform;
  ConfPath, ProxyVal: string;
  Ini: TIniFile;
  Enabled: Boolean;
begin
  if not (Assigned(FForm) and (FForm is Tgoverlayform)) then Exit;
  MainForm := Tgoverlayform(FForm);

  // Read the saved profile: the tab may not have been loaded for this game
  ConfPath := MainForm.GetEffectiveConfigDir + 'bgmod.conf';
  if not FileExists(ConfPath) then Exit;
  Ini := TIniFile.Create(ConfPath);
  try
    Enabled := Ini.ReadString('Config', 'GOVERLAY_RESHADE', '0') = '1';
    ProxyVal := Ini.ReadString('Config', 'RESHADE_DLL', '');
  finally
    Ini.Free;
  end;
  if not Enabled then Exit;

  OfferD3DCompiler47(ProxyVal, True);
end;

procedure TReshadeTabHelper.SaveConfig;
var
  IniPath, ConfPath: string;
  Ini: TIniFile;
  KeyVal, ProxyVal: string;
  MainForm: Tgoverlayform;
begin
  if FLoading then Exit;  // Never save while loading — guards against queued Qt events
  if Assigned(FForm) and (FForm is Tgoverlayform) then
    Tgoverlayform(FForm).EnsureActiveGameProfilePromoted;

  IniPath := IncludeTrailingPathDelimiter(GetReShadeBasePath) + 'ReShade.ini';
  EnsureReShadeDirectories;

  case FHotkeyComboBox.ItemIndex of
    0: KeyVal := '36,0,0,0';       // Home
    1: KeyVal := '113,0,1,0';      // Shift+F2
    2: KeyVal := '35,0,0,0';       // End
    3: KeyVal := '45,0,0,0';       // Insert
    4: KeyVal := '33,0,0,0';       // Page Up
    5: KeyVal := '122,0,0,0';      // F11
  else
    if FHotkeyValue <> '' then
      KeyVal := FHotkeyValue
    else
      KeyVal := '36,0,0,0';
  end;
  FHotkeyValue := KeyVal;

  case FProxyComboBox.ItemIndex of
    0: ProxyVal := 'dxgi.dll';
    1: ProxyVal := 'd3d11.dll';
    2: ProxyVal := 'd3d12.dll';
    3: ProxyVal := 'd3d9.dll';
    4: ProxyVal := 'opengl32.dll';
  else
    ProxyVal := 'dxgi.dll';
  end;

  if Assigned(FForm) and (FForm is Tgoverlayform) then
  begin
    MainForm := Tgoverlayform(FForm);
    if (FSelectedMethod = rmReshade) and (MainForm.FActiveGameName <> '') and not MainForm.FLoadingConfig then
    begin
      if (FDetectedApi = gapiDX9) and not SameText(ProxyVal, 'd3d9.dll') then
      begin
        if MessageDlg('DirectX 9 Detected',
          'This game appears to use DirectX 9 (d3d9.dll), but the ReShade proxy is set to "' + ProxyVal + '".' + LineEnding + LineEnding +
          'Switch ReShade proxy to d3d9.dll?',
          mtConfirmation, [mbYes, mbNo], 0) = mrYes then
        begin
          ProxyVal := 'd3d9.dll';
          FLoading := True;
          try
            FProxyComboBox.ItemIndex := 3;
            FPreviousProxyIndex := 3;
          finally
            FLoading := False;
          end;
        end;
      end;

      OfferD3DCompiler47(ProxyVal, False);
    end;
  end;

  Ini := TIniFile.Create(IniPath);
  try
    Ini.WriteString('GENERAL', 'KeyOverlay', KeyVal);
    Ini.WriteString('INPUT', 'KeyOverlay', KeyVal);
    Ini.WriteString('GOVERLAY', 'DefaultProxy', ProxyVal);
    Ini.WriteString('GOVERLAY', 'Enabled', BoolToStr(FSelectedMethod = rmReshade, '1', '0'));
  finally
    Ini.Free;
  end;

  if Assigned(FForm) and (FForm is Tgoverlayform) then
  begin
    ConfPath := Tgoverlayform(FForm).GetGameConfigDir(Tgoverlayform(FForm).FActiveGameName) + 'bgmod.conf';
    ForceDirectories(ExtractFilePath(ConfPath));
    Ini := TIniFile.Create(ConfPath);
    try
      case FSelectedMethod of
        rmReshade:
        begin
          Ini.WriteString('Config', 'GOVERLAY_RESHADE', '1');
          Ini.WriteString('Config', 'GOVERLAY_VKBASALT', '0');
          Ini.WriteString('Config', 'GOVERLAY_VKPOST', '0');
        end;
        rmVkBasalt:
        begin
          Ini.WriteString('Config', 'GOVERLAY_RESHADE', '0');
          Ini.WriteString('Config', 'GOVERLAY_VKBASALT', '1');
          Ini.WriteString('Config', 'GOVERLAY_VKPOST', '0');
        end;
        rmVkPost:
        begin
          Ini.WriteString('Config', 'GOVERLAY_RESHADE', '0');
          Ini.WriteString('Config', 'GOVERLAY_VKBASALT', '0');
          Ini.WriteString('Config', 'GOVERLAY_VKPOST', '1');
        end;
        rmNone:
        begin
          Ini.WriteString('Config', 'GOVERLAY_RESHADE', '0');
          Ini.WriteString('Config', 'GOVERLAY_VKBASALT', '0');
          Ini.WriteString('Config', 'GOVERLAY_VKPOST', '0');
        end;
      end;
      Ini.WriteString('Config', 'RESHADE_DLL', ProxyVal);
    finally
      Ini.Free;
    end;

    if FSelectedMethod = rmVkBasalt then
      Tgoverlayform(FForm).SaveVkBasaltConfig
    else if (FSelectedMethod = rmVkPost) and Assigned(FVkPostHelper) then
      FVkPostHelper.SaveConfig;
    if Assigned(FForm) and (FForm is Tgoverlayform) and (not Tgoverlayform(FForm).FLoadingConfig) then
      Tgoverlayform(FForm).LoadGameToggleStates;
  end;
end;

end.
