unit sidebar_nav;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, ExtCtrls, Buttons, Graphics, Types, Dialogs, Math, Forms, Menus, IniFiles, StdCtrls, ComCtrls,
  overlayunit;

const
  // Nav rail constants
  NAV_ITEM_H      = 64;   // height of each nav item
  NAV_ITEM_W      = 211;  // width (same as sidebar)
  NAV_INDICATOR_W = 3;    // active indicator bar width
  NAV_ICON_SIZE   = 28;   // icon area size
  NAV_COLOR_BG        = $00281A16; // item bg — matches sidebar body (R=22,G=26,B=40)
  NAV_COLOR_HOVER     = $003A2820; // item hover (R=32,G=40,B=58)
  NAV_COLOR_ACTIVE    = $004C3830; // item active (R=48,G=56,B=76)
  NAV_COLOR_INDICATOR = clHighlight; // active indicator — system accent/selection color
  NAV_IND_GAMES = $0000A5FF;  // amber (R=255,G=165,B=0)  — Games category accent
  NAV_IND_TOOLS = clHighlight; // tools keep the system accent colour
  // Light theme nav colors
  NAV_LIGHT_BG        = $00E8E8E8;
  NAV_LIGHT_HOVER     = $00D0D0D0;
  NAV_LIGHT_ACTIVE    = $00C0C0C0;
  NAV_W_EXPANDED  = 211;
  NAV_W_COLLAPSED = 60;

type
  TSidebarNavHelper = class
  private
    FForm: Tgoverlayform;
    FNavIconActivePics: array of TPicture;
    FNavIconInactivePics: array of TPicture;
  public
    constructor Create(AForm: Tgoverlayform);
    destructor Destroy; override;
    
    procedure BuildNavRail;
    procedure BuildSettingsButton;
    procedure SettingsBtnMouseEnter(Sender: TObject);
    procedure SettingsBtnMouseLeave(Sender: TObject);
    procedure SettingsBtnClick(Sender: TObject);
    procedure CubeAutoLaunchMenuItemClick(Sender: TObject);
    
    procedure BuildNavToolToggles;
    procedure BuildSmallToggleImages;
    procedure NavToolToggleClick(Sender: TObject);
    procedure UpdateNavToolToggleVisibility(AShowLabels: Boolean);
    procedure LoadGameToggleStates;
    function  GetGameToolEnabled(const AGameName: string; AToolIdx: Integer): Boolean;
    procedure SetGameToolEnabled(const AGameName: string; AToolIdx: Integer; AEnabled: Boolean);
    procedure ApplyToolEnabledState(AToolIdx: Integer; AEnabled: Boolean);
    function  ActiveToolIndex: Integer;
    procedure SetSaveBtnEnabled(AEnabled: Boolean);
    procedure SetControlTreeEnabled(ACtrl: TWinControl; AEnabled: Boolean);
    procedure RemoveTweaksFromGameFGMod(const AFGModFile: string);
    procedure RemoveOptiScalerGameFiles(const AGameCfgDir: string);
    procedure CopyOptiScalerGameFiles(const AGameCfgDir: string);
    
    procedure RestoreNavRailColors;
    procedure SetNavActive(AIndex: Integer);
    procedure NavItemClick(Sender: TObject);
    procedure NavItemMouseEnter(Sender: TObject);
    procedure NavItemMouseLeave(Sender: TObject);
    procedure NavItemPaint(Sender: TObject);
    procedure ApplyNavCollapsed;
    procedure NavToggleClick(Sender: TObject);
    procedure NavAnimTick(Sender: TObject);
    procedure ApplyNavWidth(AWidth: Integer);
  end;

implementation

uses
  apputils, themeunit, configmanager, bgmod_resources, StrUtils, overlay_config, FileUtil, optiscaler_update, systemdetector;

constructor TSidebarNavHelper.Create(AForm: Tgoverlayform);
begin
  FForm := AForm;
end;

destructor TSidebarNavHelper.Destroy;
var
  i: Integer;
begin
  for i := 0 to High(FNavIconActivePics) do
    FNavIconActivePics[i].Free;
  for i := 0 to High(FNavIconInactivePics) do
    FNavIconInactivePics[i].Free;
  SetLength(FNavIconActivePics, 0);
  SetLength(FNavIconInactivePics, 0);
  inherited Destroy;
end;

procedure TSidebarNavHelper.BuildNavRail;
const
  // Item definitions: (unicode icon, caption, top offset)
  ITEMS: array[0..4] of record Icon, Caption: string; end = (
    (Icon: '󰊴'; Caption: 'Games'),
    (Icon: '󱁥'; Caption: 'MangoHud'),
    (Icon: '󰏘'; Caption: 'Post processing'),
    (Icon: '󰋮'; Caption: 'Upscalers'),
    (Icon: '󰒓'; Caption: 'Tweaks')
  );
  TOP_START = 108;
var
  i: Integer;
  Item: TPanel;
  Indicator: TShape;
  IconPath, LogoPath: string;
  IconLbl: TLabel;
  CaptionLbl: TLabel;
  TopY: Integer;
  UIStateFile: string;
  SL: TStringList;
begin
  // Hide legacy label widgets
  FForm.mangohudLabel.Visible   := False;
  FForm.vkbasaltLabel.Visible   := False;
  FForm.optiscalerLabel.Visible := False;
  FForm.tweaksLabel.Visible     := False;

  // Load modern branding logo into header goverlayimage
  LogoPath := FForm.GetAppBaseDir + 'data/goverlay_logo.png';
  if not FileExists(LogoPath) then
    LogoPath := FForm.GetAppBaseDir + 'data/goverlay_splash_small.png';
  if FileExists(LogoPath) then
  begin
    FForm.goverlayimage.SetBounds(10, 14, NAV_W_EXPANDED - 20, 50);
    FForm.goverlayimage.Stretch          := True;
    FForm.goverlayimage.Proportional     := True;
    FForm.goverlayimage.Center           := True;
    FForm.goverlayimage.AntialiasingMode := amOn;
    FForm.goverlayimage.Cursor           := crHandPoint;
    FForm.goverlayimage.OnClick          := @FForm.GlobalLogoClick;
    try FForm.goverlayimage.Picture.LoadFromFile(LogoPath); except end;
  end;

  SetLength(FForm.FNavItems,      Length(ITEMS));
  SetLength(FForm.FNavIndicators, Length(ITEMS));
  SetLength(FForm.FNavIcons,      Length(ITEMS));
  SetLength(FForm.FNavImgIcons,   Length(ITEMS));
  SetLength(FForm.FNavIconActive, Length(ITEMS));
  SetLength(FForm.FNavLabels,     Length(ITEMS));
  SetLength(FForm.FNavClickCBs,   Length(ITEMS));
  SetLength(FNavIconActivePics,   Length(ITEMS));
  SetLength(FNavIconInactivePics, Length(ITEMS));

  FForm.FNavClickCBs[0] := @FForm.gamesLabelClick;
  FForm.FNavClickCBs[1] := @FForm.mangohudLabelClick;
  FForm.FNavClickCBs[2] := @FForm.vkbasaltLabelClick;
  FForm.FNavClickCBs[3] := @FForm.optiscalerLabelClick;
  FForm.FNavClickCBs[4] := @FForm.tweaksLabelClick;

  FForm.FNavActive     := -1;
  FForm.FNavHoveredIdx := -1;
  FForm.FNavCollapsed    := False;
  FForm.FCubeAutoLaunch  := False;  // disabled by default

  // Restore sidebar collapsed state from previous session
  UIStateFile := IncludeTrailingPathDelimiter(TConfigManager.GetGoverlayFolder) + 'ui_state';
  if FileExists(UIStateFile) then
  begin
    SL := TStringList.Create;
    try
      SL.LoadFromFile(UIStateFile);
      if (SL.Count > 0) and (SL[0] = '1') then
        FForm.FNavCollapsed := True;
      if (SL.Count > 1) and (SL[1] = '1') then
        FForm.FCubeAutoLaunch := True;
    finally
      SL.Free;
    end;
  end;

  FForm.FNavAnimCurrent := IfThen(FForm.FNavCollapsed, NAV_W_COLLAPSED, NAV_W_EXPANDED) * 10;
  FForm.FNavAnimTarget  := IfThen(FForm.FNavCollapsed, NAV_W_COLLAPSED, NAV_W_EXPANDED);

  FForm.FNavAnimTimer := TTimer.Create(FForm);
  FForm.FNavAnimTimer.Interval := 12;  // ~80fps
  FForm.FNavAnimTimer.Enabled  := False;
  FForm.FNavAnimTimer.OnTimer  := @FForm.NavAnimTick;

  // Toggle button — small discrete arrow, bottom-right of logo area
  FForm.FNavToggleBtn := TSpeedButton.Create(FForm);
  FForm.FNavToggleBtn.Parent  := FForm;
  FForm.FNavToggleBtn.SetBounds(NAV_W_EXPANDED - 28, 68, 24, 20);
  FForm.FNavToggleBtn.Caption    := '«';
  FForm.FNavToggleBtn.Font.Size  := 11;
  FForm.FNavToggleBtn.Font.Color := $00AAAAAA;
  FForm.FNavToggleBtn.Flat    := True;
  FForm.FNavToggleBtn.Cursor  := crHandPoint;
  FForm.FNavToggleBtn.Color   := $00221F1E;
  FForm.FNavToggleBtn.OnClick := @FForm.NavToggleClick;

  // Small app icon shown in collapsed state instead of the full logo
  FForm.FNavSmallIcon := TImage.Create(FForm);
  FForm.FNavSmallIcon.Parent  := FForm;
  FForm.FNavSmallIcon.SetBounds((NAV_W_COLLAPSED - 40) div 2, 8, 40, 40);
  FForm.FNavSmallIcon.Stretch      := True;
  FForm.FNavSmallIcon.Proportional := True;
  FForm.FNavSmallIcon.Center       := True;
  FForm.FNavSmallIcon.Visible      := False;
  FForm.FNavSmallIcon.Cursor       := crHandPoint;
  FForm.FNavSmallIcon.OnClick      := @FForm.GlobalLogoClick;
  // Load icon — try local data dir first, then installed path
  IconPath := FForm.GetAppBaseDir + 'data/icons/128x128/goverlay.png';
  if not FileExists(IconPath) then
    IconPath := GetIconFile();
  if FileExists(IconPath) then
  begin
    FForm.FNavSmallIcon.AntialiasingMode := amOn;
    try FForm.FNavSmallIcon.Picture.LoadFromFile(IconPath); except end;
  end;


  for i := 0 to High(ITEMS) do
  begin
    TopY := TOP_START + i * (NAV_ITEM_H + 4);

    // --- Item panel ---
    Item := TPanel.Create(FForm);
    Item.Parent  := FForm;
    Item.SetBounds(FForm.goverlayPaintBox.Left, FForm.goverlayPaintBox.Top + TopY, NAV_ITEM_W - 1, NAV_ITEM_H);
    Item.BevelOuter := bvNone;
    Item.Caption := '';
    Item.Color   := NAV_COLOR_BG;
    Item.Cursor  := crHandPoint;
    Item.Tag     := i;
    Item.OnClick      := @FForm.NavItemClick;
    Item.OnMouseEnter := @FForm.NavItemMouseEnter;
    Item.OnMouseLeave := @FForm.NavItemMouseLeave;
    Item.OnPaint      := @FForm.NavItemPaint;

    // --- Active indicator bar (left edge) ---
    Indicator := TShape.Create(FForm);
    Indicator.Parent := Item;
    Indicator.SetBounds(8, 16, NAV_INDICATOR_W, NAV_ITEM_H - 32);
    Indicator.Brush.Color := NAV_COLOR_INDICATOR;
    Indicator.Pen.Color   := NAV_COLOR_INDICATOR;
    Indicator.Shape   := stRoundRect;
    Indicator.Visible := False;

    // --- Icon label (Legacy/Hidden placeholder) ---
    IconLbl := TLabel.Create(FForm);
    IconLbl.Parent := Item;
    IconLbl.SetBounds(16, (NAV_ITEM_H - NAV_ICON_SIZE) div 2, NAV_ICON_SIZE, NAV_ICON_SIZE);
    IconLbl.Caption := '';

    // --- PNG Icon Image ---
    FForm.FNavImgIcons[i] := TImage.Create(FForm);
    FForm.FNavImgIcons[i].Parent := Item;
    FForm.FNavImgIcons[i].SetBounds(18, (NAV_ITEM_H - 32) div 2, 32, 32);
    FForm.FNavImgIcons[i].Stretch := True;
    FForm.FNavImgIcons[i].Proportional := True;
    FForm.FNavImgIcons[i].Center := True;
    FForm.FNavImgIcons[i].Cursor := crHandPoint;
    FForm.FNavImgIcons[i].Tag := i;
    FForm.FNavImgIcons[i].OnClick      := @FForm.NavItemClick;
    FForm.FNavImgIcons[i].OnMouseEnter := @FForm.NavItemMouseEnter;
    FForm.FNavImgIcons[i].OnMouseLeave := @FForm.NavItemMouseLeave;

    case i of
      0: IconPath := FForm.GetAppBaseDir + 'assets/icons/games-inactive.png';
      1: IconPath := FForm.GetAppBaseDir + 'assets/icons/mango-inactive.png';
      2: IconPath := FForm.GetAppBaseDir + 'assets/icons/postprocessing-inactive.png';
      3: IconPath := FForm.GetAppBaseDir + 'assets/icons/scale-up2.png';
      4: IconPath := FForm.GetAppBaseDir + 'assets/icons/envvars-inactive.png';
    end;

    FNavIconInactivePics[i] := nil;
    if FileExists(IconPath) then
    begin
      FNavIconInactivePics[i] := TPicture.Create;
      try
        FNavIconInactivePics[i].LoadFromFile(IconPath);
        FForm.FNavImgIcons[i].Picture.Assign(FNavIconInactivePics[i]);
      except
        on E: Exception do
        begin
          WriteLn(StdErr, '[NavIcon] load error (', IconPath, '): ', E.Message);
          FreeAndNil(FNavIconInactivePics[i]);
        end;
      end;
    end;

    case i of
      0: IconPath := FForm.GetAppBaseDir + 'assets/icons/games-active.png';
      1: IconPath := FForm.GetAppBaseDir + 'assets/icons/mango-active.png';
      2: IconPath := FForm.GetAppBaseDir + 'assets/icons/postprocessing-active.png';
      3: IconPath := FForm.GetAppBaseDir + 'assets/icons/scale-up2-active.png';
      4: IconPath := FForm.GetAppBaseDir + 'assets/icons/envvars-active.png';
    end;

    FNavIconActivePics[i] := nil;
    if FileExists(IconPath) then
    begin
      FNavIconActivePics[i] := TPicture.Create;
      try
        FNavIconActivePics[i].LoadFromFile(IconPath);
      except
        on E: Exception do
        begin
          WriteLn(StdErr, '[NavIcon] load error (', IconPath, '): ', E.Message);
          FreeAndNil(FNavIconActivePics[i]);
        end;
      end;
    end;

    if i = 1 then FForm.FMangoHudImg := FForm.FNavImgIcons[1];
    if i = 3 then FForm.FOptiScalerImg := FForm.FNavImgIcons[3];

    // --- Caption label ---
    CaptionLbl := TLabel.Create(FForm);
    CaptionLbl.Parent := Item;
    CaptionLbl.SetBounds(54, (NAV_ITEM_H - 16) div 2, 104, 20);
    CaptionLbl.Caption   := ITEMS[i].Caption;
    CaptionLbl.Font.Size := 9;
    CaptionLbl.Font.Color := $00AAAAAA;
    CaptionLbl.Font.Name  := 'Noto Sans';
    CaptionLbl.Font.Style := [fsBold];
    CaptionLbl.Transparent := True;
    CaptionLbl.Cursor := crHandPoint;
    CaptionLbl.Tag    := i;
    CaptionLbl.OnClick      := @FForm.NavItemClick;
    CaptionLbl.OnMouseEnter := @FForm.NavItemMouseEnter;
    CaptionLbl.OnMouseLeave := @FForm.NavItemMouseLeave;

    FForm.FNavItems[i]      := Item;
    FForm.FNavIndicators[i] := Indicator;
    FForm.FNavIcons[i]      := IconLbl;
    FForm.FNavLabels[i]     := CaptionLbl;
  end;

  // Build per-tool toggle buttons (game mode only)
  BuildNavToolToggles;
  BuildSmallToggleImages;

  // Apply persisted collapsed state (no animation on startup)
  if FForm.FNavCollapsed then
    ApplyNavCollapsed;

  FForm.LoadGlobalThumb;
end;

procedure TSidebarNavHelper.BuildSettingsButton;
const
  BTN_SIZE       = 40;
  BTN_BOTTOM_PAD = 12;
var
  Sep: TMenuItem;
  SteamItem: TMenuItem;
  HeroicItem: TMenuItem;
begin
  // Transparent label — no background, just the gear icon over the sidebar gradient
  FForm.FSettingsIconLbl := TLabel.Create(FForm);
  FForm.FSettingsIconLbl.Parent       := FForm;
  FForm.FSettingsIconLbl.Caption      := '⚙';
  FForm.FSettingsIconLbl.Font.Color   := $00AAAAAA;  // dimmed like inactive nav items
  FForm.FSettingsIconLbl.Font.Height  := -24;
  FForm.FSettingsIconLbl.Font.Quality := fqAntialiased;
  FForm.FSettingsIconLbl.Transparent  := True;
  FForm.FSettingsIconLbl.Cursor       := crHandPoint;
  FForm.FSettingsIconLbl.AutoSize     := False;
  FForm.FSettingsIconLbl.Width        := BTN_SIZE;
  FForm.FSettingsIconLbl.Height       := BTN_SIZE;
  FForm.FSettingsIconLbl.Alignment    := taCenter;

  // Center horizontally inside the sidebar, fixed distance from bottom
  FForm.FSettingsIconLbl.AnchorSideLeft.Control := FForm.goverlayPaintBox;
  FForm.FSettingsIconLbl.AnchorSideLeft.Side    := asrCenter;
  FForm.FSettingsIconLbl.AnchorSideBottom.Control := FForm;
  FForm.FSettingsIconLbl.AnchorSideBottom.Side    := asrBottom;
  FForm.FSettingsIconLbl.BorderSpacing.Bottom     := BTN_BOTTOM_PAD;
  FForm.FSettingsIconLbl.Anchors := [akLeft, akBottom];

  FForm.FSettingsIconLbl.OnMouseEnter := @FForm.SettingsBtnMouseEnter;
  FForm.FSettingsIconLbl.OnMouseLeave := @FForm.SettingsBtnMouseLeave;
  FForm.FSettingsIconLbl.OnClick      := @FForm.SettingsBtnClick;

  // Dependencies status item at the top of the settings menu
  FForm.FDepsMenuItem := TMenuItem.Create(FForm.settingsMenu);
  FForm.FDepsMenuItem.Caption := 'Status';
  FForm.FDepsMenuItem.ImageIndex := 0;
  FForm.FDepsMenuItem.Enabled := True;
  FForm.FDepsMenuItem.OnClick := @FForm.ShowHomeTab;
  FForm.settingsMenu.Items.Insert(0, FForm.FDepsMenuItem);

  // Separator between Status and Wine Prefix
  Sep := TMenuItem.Create(FForm.settingsMenu);
  Sep.Caption := '-';
  FForm.settingsMenu.Items.Insert(1, Sep);

  // Wine Prefix menu item directly below Status
  FForm.FWinePrefixMenuItem := TMenuItem.Create(FForm.settingsMenu);
  FForm.FWinePrefixMenuItem.Caption := 'Wine Prefix';
  FForm.FWinePrefixMenuItem.ImageIndex := 37;
  FForm.FWinePrefixMenuItem.Enabled := True;
  FForm.FWinePrefixMenuItem.OnClick := @FForm.protontricksManagerButtonClick;
  FForm.settingsMenu.Items.Insert(2, FForm.FWinePrefixMenuItem);

  // Separator after Wine Prefix item
  Sep := TMenuItem.Create(FForm.settingsMenu);
  Sep.Caption := '-';
  FForm.settingsMenu.Items.Insert(3, Sep);

  // Auto-launch cube toggle
  FForm.FCubeAutoLaunchItem := TMenuItem.Create(FForm.settingsMenu);
  FForm.FCubeAutoLaunchItem.Caption := 'Auto launch PasCube';
  FForm.FCubeAutoLaunchItem.ImageIndex := 4;
  FForm.FCubeAutoLaunchItem.Checked := FForm.FCubeAutoLaunch;
  FForm.FCubeAutoLaunchItem.Visible := False;
  FForm.FCubeAutoLaunchItem.OnClick := @FForm.CubeAutoLaunchMenuItemClick;
  FForm.settingsMenu.Items.Insert(4, FForm.FCubeAutoLaunchItem);

  // Separator between Auto launch PasCube and Create Steam shortcut
  Sep := TMenuItem.Create(FForm.settingsMenu);
  Sep.Caption := '-';
  FForm.settingsMenu.Items.Insert(5, Sep);

  // Create Steam shortcut
  FForm.FCreateSteamShortcutItem := TMenuItem.Create(FForm.settingsMenu);
  FForm.FCreateSteamShortcutItem.Caption := 'Create Steam shortcut';
  FForm.FCreateSteamShortcutItem.ImageIndex := 3;
  FForm.FCreateSteamShortcutItem.OnClick := @FForm.CreateSteamShortcutMenuItemClick;
  FForm.settingsMenu.Items.Insert(6, FForm.FCreateSteamShortcutItem);

  // Launch splash screen toggle
  FForm.FLaunchSplashItem := TMenuItem.Create(FForm.settingsMenu);
  FForm.FLaunchSplashItem.Caption := 'Show launch splash screen';
  FForm.FLaunchSplashItem.AutoCheck := True;
  FForm.FLaunchSplashItem.Checked := FForm.FShowLaunchSplash;
  FForm.FLaunchSplashItem.OnClick := @FForm.LaunchSplashMenuItemClick;
  FForm.settingsMenu.Items.Insert(7, FForm.FLaunchSplashItem);

  // Automatic game profile selection by the unified bgmod
  FForm.FRuntimeProfileItem := TMenuItem.Create(FForm.settingsMenu);
  FForm.FRuntimeProfileItem.Caption := 'Automatic game profile selection';
  FForm.FRuntimeProfileItem.Hint := 'Use one launch command for all games: bgmod loads the game profile if one exists, otherwise the global profile';
  FForm.FRuntimeProfileItem.AutoCheck := True;
  FForm.FRuntimeProfileItem.Checked := FForm.FRuntimeProfile;
  FForm.FRuntimeProfileItem.OnClick := @FForm.RuntimeProfileMenuItemClick;
  FForm.settingsMenu.Items.Insert(8, FForm.FRuntimeProfileItem);

  // Manage Integrations / Modules
  FForm.FModulesMenuItem := TMenuItem.Create(FForm.settingsMenu);
  FForm.FModulesMenuItem.Caption := 'Manage Integrations / Modules';
  FForm.FModulesMenuItem.ImageIndex := 24;
  FForm.FModulesMenuItem.OnClick := @FForm.ModulesMenuItemClick;
  FForm.settingsMenu.Items.Insert(9, FForm.FModulesMenuItem);

  // Gamepad / controller UI navigation toggle
  FForm.FGamepadNavItem := TMenuItem.Create(FForm.settingsMenu);
  FForm.FGamepadNavItem.Caption := 'Gamepad navigation';
  FForm.FGamepadNavItem.Hint := 'Navigate Goverlay with a gamepad (D-Pad/Stick spatial focus + Right Stick mouse fallback)';
  FForm.FGamepadNavItem.AutoCheck := True;
  FForm.FGamepadNavItem.Checked := FForm.FGamepadNavEnabled;
  FForm.FGamepadNavItem.OnClick := @FForm.GamepadNavMenuItemClick;
  FForm.settingsMenu.Items.Insert(10, FForm.FGamepadNavItem);

  Sep := TMenuItem.Create(FForm.settingsMenu);
  Sep.Caption := '-';
  FForm.settingsMenu.Items.Insert(11, Sep);

  // Video tutorial — submenu with Steam and Heroic
  FForm.FHowToMenuItem := TMenuItem.Create(FForm.settingsMenu);
  FForm.FHowToMenuItem.Caption := 'Video tutorial';
  FForm.FHowToMenuItem.ImageIndex := 18;
  FForm.FHowToMenuItem.Visible := False;

  SteamItem := TMenuItem.Create(FForm.FHowToMenuItem);
  SteamItem.Caption := 'Steam';
  SteamItem.ImageIndex := 3;
  SteamItem.OnClick := @FForm.howtoSteamClick;
  FForm.FHowToMenuItem.Add(SteamItem);

  HeroicItem := TMenuItem.Create(FForm.FHowToMenuItem);
  HeroicItem.Caption := 'Heroic';
  HeroicItem.ImageIndex := 38;
  HeroicItem.OnClick := @FForm.howtoHeroicClick;
  FForm.FHowToMenuItem.Add(HeroicItem);

  FForm.settingsMenu.Items.Insert(12, FForm.FHowToMenuItem);

  Sep := TMenuItem.Create(FForm.settingsMenu);
  Sep.Caption := '-';
  Sep.Visible := False;
  FForm.settingsMenu.Items.Insert(13, Sep);
end;

procedure TSidebarNavHelper.SettingsBtnMouseEnter(Sender: TObject);
begin
  if Assigned(FForm.FSettingsIconLbl) then
    FForm.FSettingsIconLbl.Font.Color := IfThen(CurrentTheme = tmLight, clBlack, clWhite);
end;

procedure TSidebarNavHelper.SettingsBtnMouseLeave(Sender: TObject);
begin
  if Assigned(FForm.FSettingsIconLbl) then
    FForm.FSettingsIconLbl.Font.Color := IfThen(CurrentTheme = tmLight, $00555555, $00AAAAAA);
end;

procedure TSidebarNavHelper.SettingsBtnClick(Sender: TObject);
begin
  FForm.settingsMenu.PopUp;
end;

procedure TSidebarNavHelper.CubeAutoLaunchMenuItemClick(Sender: TObject);
var
  UIStateFile: string;
  SL: TStringList;
begin
  FForm.FCubeAutoLaunch := not FForm.FCubeAutoLaunch;
  FForm.FCubeAutoLaunchItem.Checked := FForm.FCubeAutoLaunch;

  UIStateFile := IncludeTrailingPathDelimiter(TConfigManager.GetGoverlayFolder) + 'ui_state';
  SL := TStringList.Create;
  try
    SL.Add(IfThen(FForm.FNavCollapsed, '1', '0'));
    SL.Add(IfThen(FForm.FCubeAutoLaunch, '1', '0'));
    SL.SaveToFile(UIStateFile);
  finally
    SL.Free;
  end;
end;

procedure TSidebarNavHelper.BuildNavToolToggles;
const
  BTN_SIZE = 32;
var
  i: Integer;
  Btn: TSpeedButton;
begin
  for i := 0 to 3 do
  begin
    FForm.FNavToolEnabled[i] := True;
    Btn := TSpeedButton.Create(FForm);
    Btn.Parent    := FForm.FNavItems[i + 1];  // offset by 1: Games is at index 0
    Btn.SetBounds(162, (NAV_ITEM_H - BTN_SIZE) div 2, BTN_SIZE, BTN_SIZE);
    Btn.Flat      := True;
    Btn.Caption   := '';
    Btn.Images    := FForm.globalbuttonImageList;
    Btn.ImageIndex := 1;  // 1 = ON
    Btn.Cursor    := crHandPoint;
    Btn.Tag       := i;
    Btn.OnClick   := @FForm.NavToolToggleClick;
    Btn.Visible   := False;
    FForm.FNavToolBtns[i] := Btn;
  end;
end;

procedure TSidebarNavHelper.BuildSmallToggleImages;
var
  SrcBmp, DstBmp: TBitmap;
  i: Integer;
begin
  if Assigned(FForm.FNavToolImgListSmall) then
    FreeAndNil(FForm.FNavToolImgListSmall);

  FForm.FNavToolImgListSmall := TImageList.Create(FForm);
  FForm.FNavToolImgListSmall.Width  := 20;
  FForm.FNavToolImgListSmall.Height := 9;

  for i := 0 to 1 do
  begin
    SrcBmp := TBitmap.Create;
    try
      SrcBmp.Width  := FForm.globalbuttonImageList.Width;
      SrcBmp.Height := FForm.globalbuttonImageList.Height;
      SrcBmp.Canvas.Brush.Color := clFuchsia;
      SrcBmp.Canvas.FillRect(0, 0, SrcBmp.Width, SrcBmp.Height);
      FForm.globalbuttonImageList.Draw(SrcBmp.Canvas, 0, 0, i);

      DstBmp := TBitmap.Create;
      try
        DstBmp.Width  := 20;
        DstBmp.Height := 9;
        DstBmp.Canvas.Brush.Color := clFuchsia;
        DstBmp.Canvas.FillRect(0, 0, DstBmp.Width, DstBmp.Height);
        DstBmp.Canvas.StretchDraw(Rect(0, 0, 20, 9), SrcBmp);
        FForm.FNavToolImgListSmall.AddMasked(DstBmp, clFuchsia);
      finally
        DstBmp.Free;
      end;
    finally
      SrcBmp.Free;
    end;
  end;
end;

procedure TSidebarNavHelper.NavToolToggleClick(Sender: TObject);
const
  // Section names: two of them cover more than one tool
  TOOL_NAMES: array[0..3] of string = ('MangoHud', 'Post processing', 'Upscalers', 'Tweaks');
var
  Idx: Integer;
  NewEnabled: Boolean;
  GameCfgDir, ToolName, ActionStr, Msg: string;
  ConfigFiles: array[0..2] of string;
begin
  Idx        := (Sender as TSpeedButton).Tag;
  NewEnabled := not FForm.FNavToolEnabled[Idx];
  FForm.FNavToolEnabled[Idx] := NewEnabled;
  // ImageIndex 1 = ON (green), 0 = OFF (red)
  FForm.FNavToolBtns[Idx].ImageIndex := IfThen(NewEnabled, 1, 0);

  if FForm.FActiveGameName <> '' then
  begin
    FForm.EnsureActiveGameProfilePromoted;
    SetGameToolEnabled(FForm.FActiveGameName, Idx, NewEnabled);
    GameCfgDir := FForm.GetGameConfigDir(FForm.FActiveGameName);
    // Ensure conditional export lines exist in the fgmod for tools that need them.
    // The GOVERLAY_X flag (set above) controls whether each line actually runs.
    if Idx = 0 then
      FForm.PatchGameFGModConditionalExport(GameCfgDir + 'fgmod',
        '[[ "$GOVERLAY_MANGOHUD" == "1" ]] && export MANGOHUD=1',
        'MANGOHUD=1');
    if Idx = 1 then
    begin
      FForm.PatchGameFGModConditionalExport(GameCfgDir + 'fgmod',
        '[[ "$GOVERLAY_VKBASALT" == "1" ]] && export ENABLE_VKBASALT=1',
        'ENABLE_VKBASALT=1');
      FForm.PatchGameFGModConditionalExport(GameCfgDir + 'fgmod',
        '[[ "$GOVERLAY_VKSUMI" == "1" ]] && export ENABLE_VKSUMI=1',
        'ENABLE_VKSUMI=1');
    end;
    // OptiScaler toggle updates wine DLL overrides and seeds template files if enabled
    if Idx = 2 then
    begin
      FForm.PatchGameFGModWineDllOverrides(GameCfgDir + 'fgmod', NewEnabled);
      if NewEnabled then
        CopyOptiScalerGameFiles(GameCfgDir);
    end;
  end
  else
  begin
    SetGameToolEnabled('', Idx, NewEnabled);
    if NewEnabled and (Idx = 2) then
      CopyOptiScalerGameFiles(FForm.GetGameConfigDir(''));
  end;
  ApplyToolEnabledState(Idx, NewEnabled);

  if (Idx >= 0) and (Idx <= 3) then ToolName := TOOL_NAMES[Idx] else ToolName := 'Tool';
  if NewEnabled then ActionStr := 'enabled' else ActionStr := 'disabled';

  if FForm.FActiveGameName <> '' then
    Msg := Format('%s %s for %s', [ToolName, ActionStr, FForm.FActiveGameName])
  else
    Msg := Format('%s %s globally', [ToolName, ActionStr]);

  SendNotification('Goverlay', Msg, GetIconFile());
  FForm.ShowStatusMessage(Msg);
  if NewEnabled and ((Idx = 1) or (Idx = 2)) then
    FForm.WarnIfVkSumiLsfgConflict;
end;

procedure TSidebarNavHelper.UpdateNavToolToggleVisibility(AShowLabels: Boolean);
const
  BTN_FULL   = 32;  // button size in expanded mode
  BTN_SMALL  = 20;  // button size in collapsed mode
  ICON_TOP_C = 8;   // icon top offset in collapsed mode (shifted up to make room)
var
  i: Integer;
  ShouldShow: Boolean;
  BtnLeft, BtnTop, BtnW: Integer;
begin
  ShouldShow := FForm.FNavActive > 0;
  for i := 0 to 3 do
    if Assigned(FForm.FNavToolBtns[i]) then
    begin
      if ShouldShow then
      begin
        if AShowLabels then
        begin
          // Expanded: full-size button on the right side of the nav item
          BtnW    := BTN_FULL;
          BtnLeft := 162;
          BtnTop  := (NAV_ITEM_H - BtnW) div 2;
          FForm.FNavToolBtns[i].Images := FForm.globalbuttonImageList;
        end
        else
        begin
          // Collapsed: small button below the icon, horizontally centred
          BtnW    := BTN_SMALL;
          BtnLeft := (NAV_W_COLLAPSED - BtnW) div 2;
          BtnTop  := ICON_TOP_C + NAV_ICON_SIZE + 4;
          if Assigned(FForm.FNavToolImgListSmall) then
            FForm.FNavToolBtns[i].Images := FForm.FNavToolImgListSmall;
        end;
        FForm.FNavToolBtns[i].SetBounds(BtnLeft, BtnTop, BtnW, BtnW);
      end;
      FForm.FNavToolBtns[i].Visible := ShouldShow;
    end;
end;

procedure TSidebarNavHelper.LoadGameToggleStates;
var
  i: Integer;
  ToolOn: Boolean;
begin
  if FForm.FActiveGameName = '' then
  begin
    // Global mode: load toggle states from global bgmod.conf
    FForm.FNavToolEnabled[0] := GetGameToolEnabled('', 0);
    FForm.FNavToolEnabled[1] := GetGameToolEnabled('', 1);
    FForm.FNavToolEnabled[2] := GetGameToolEnabled('', 2);
    FForm.FNavToolEnabled[3] := GetGameToolEnabled('', 3);
    
    for i := 0 to 3 do
    begin
      if Assigned(FForm.FNavToolBtns[i]) then
        FForm.FNavToolBtns[i].ImageIndex := IfThen(FForm.FNavToolEnabled[i], 1, 0);
      ApplyToolEnabledState(i, FForm.FNavToolEnabled[i]);
    end;
    ApplyNavWidth(IfThen(FForm.FNavCollapsed, NAV_W_COLLAPSED, NAV_W_EXPANDED));
    Exit;
  end;
  for i := 0 to 3 do
  begin
    if FForm.FRuntimeProfile and (not IsGameProfileEnabled(FForm.GetGameConfigDir(FForm.FActiveGameName))) then
      ToolOn := GetGameToolEnabled('', i)
    else
      ToolOn := GetGameToolEnabled(FForm.FActiveGameName, i);
    FForm.FNavToolEnabled[i] := ToolOn;
    if Assigned(FForm.FNavToolBtns[i]) then
      FForm.FNavToolBtns[i].ImageIndex := IfThen(ToolOn, 1, 0);
    ApplyToolEnabledState(i, ToolOn);
  end;
  // Update visibility, button size/position, and icon vertical position
  ApplyNavWidth(IfThen(FForm.FNavCollapsed, NAV_W_COLLAPSED, NAV_W_EXPANDED));
end;

function TSidebarNavHelper.GetGameToolEnabled(const AGameName: string; AToolIdx: Integer): Boolean;
const
  FLAGS: array[0..3] of string = ('GOVERLAY_MANGOHUD', 'GOVERLAY_VKBASALT', 'GOVERLAY_OPTISCALER', 'GOVERLAY_TWEAKS');
var
  ConfigPath, InterpMethod: string;
  Ini: TIniFile;
  DefaultVal: string;
begin
  if AGameName = '' then
  begin
    if AToolIdx = 0 then
      DefaultVal := '1'
    else if AToolIdx = 1 then
      DefaultVal := '0'
    else if AToolIdx = 2 then
      DefaultVal := '0'
    else if AToolIdx = 3 then
      DefaultVal := '1'
    else
      DefaultVal := '0';
  end
  else
    DefaultVal := '0';

  Result := DefaultVal = '1';
  ConfigPath := FForm.GetGameConfigDir(AGameName) + 'bgmod.conf';
  if not FileExists(ConfigPath) then Exit;
  Ini := TIniFile.Create(ConfigPath);
  try
    if AToolIdx = 1 then
      Result := (Ini.ReadString('Config', 'GOVERLAY_VKBASALT', '0') = '1') or
                (Ini.ReadString('Config', 'GOVERLAY_VKPOST', '0') = '1') or
                (Ini.ReadString('Config', 'GOVERLAY_RESHADE', '0') = '1') or
                (Ini.ReadString('Config', 'GOVERLAY_VKSUMI', '0') = '1')
    else if AToolIdx = 2 then
      Result := (Ini.ReadString('Config', 'GOVERLAY_OPTISCALER', DefaultVal) = '1') or
                (Ini.ReadString('Config', 'GOVERLAY_LOSSLESS', '0') = '1') or
                (Ini.ReadString('Config', 'GOVERLAY_VKNEMU', '0') = '1')
    else
      Result := Ini.ReadString('Config', FLAGS[AToolIdx], DefaultVal) = '1';
  finally
    Ini.Free;
  end;
end;

procedure TSidebarNavHelper.SetGameToolEnabled(const AGameName: string; AToolIdx: Integer; AEnabled: Boolean);
const
  FLAGS: array[0..3] of string = ('GOVERLAY_MANGOHUD', 'GOVERLAY_VKBASALT', 'GOVERLAY_OPTISCALER', 'GOVERLAY_TWEAKS');
var
  ConfigPath, InterpMethod: string;
  Ini: TIniFile;
begin
  ConfigPath := FForm.GetGameConfigDir(AGameName) + 'bgmod.conf';
  ForceDirectories(ExtractFilePath(ConfigPath));
  Ini := TIniFile.Create(ConfigPath);
  try
    if AToolIdx = 1 then
    begin
      if AEnabled then
      begin
        if (Ini.ReadString('Config', 'GOVERLAY_RESHADE', '0') <> '1') and
           (Ini.ReadString('Config', 'GOVERLAY_VKBASALT', '0') <> '1') and
           (Ini.ReadString('Config', 'GOVERLAY_VKPOST', '0') <> '1') then
          Ini.WriteString('Config', 'GOVERLAY_RESHADE', '1');
      end
      else
      begin
        Ini.WriteString('Config', 'GOVERLAY_RESHADE', '0');
        Ini.WriteString('Config', 'GOVERLAY_VKBASALT', '0');
        Ini.WriteString('Config', 'GOVERLAY_VKPOST', '0');
        Ini.WriteString('Config', 'GOVERLAY_VKSUMI', '0');
      end;
    end
    else if AToolIdx = 2 then
    begin
      if AEnabled then
      begin
        if Ini.ReadInteger('Config', 'UPSCALER_TYPE', 2) <> 2 then
          Ini.WriteString('Config', 'GOVERLAY_OPTISCALER', '1')
        else
          Ini.WriteString('Config', 'GOVERLAY_OPTISCALER', '0');

        InterpMethod := LowerCase(Trim(Ini.ReadString('Config', 'INTERPOLATION_METHOD', 'none')));
        if (InterpMethod <> 'none') and (InterpMethod <> '') then
          Ini.WriteString('Config', 'GOVERLAY_LOSSLESS', '1')
        else
          Ini.WriteString('Config', 'GOVERLAY_LOSSLESS', '0');
      end
      else
      begin
        Ini.WriteString('Config', 'GOVERLAY_OPTISCALER', '0');
        Ini.WriteString('Config', 'GOVERLAY_LOSSLESS', '0');
        Ini.WriteString('Config', 'GOVERLAY_VKNEMU', '0');
      end;
    end
    else
    begin
      if AEnabled then
        Ini.WriteString('Config', FLAGS[AToolIdx], '1')
      else
        Ini.WriteString('Config', FLAGS[AToolIdx], '0');
    end;
  finally
    Ini.Free;
  end;
end;

// Removed GetGlobalToolEnabled and SetGlobalToolEnabled


procedure TSidebarNavHelper.ApplyToolEnabledState(AToolIdx: Integer; AEnabled: Boolean);
begin
  case AToolIdx of
    0: // MangoHud spans several tab sheets (Classic + Next)
    begin
      FForm.SetControlTreeEnabled(FForm.presetTabSheet,       AEnabled);
      FForm.SetControlTreeEnabled(FForm.visualTabSheet,        AEnabled);
      FForm.SetControlTreeEnabled(FForm.performanceTabSheet,   AEnabled);
      FForm.SetControlTreeEnabled(FForm.metricsTabSheet,       AEnabled);
      FForm.SetControlTreeEnabled(FForm.extrasTabSheet,        AEnabled);
      if Assigned(FForm.benchmarksTabSheet) then
        FForm.SetControlTreeEnabled(FForm.benchmarksTabSheet,  AEnabled);
      if Assigned(FForm.nextPresetTabSheet) then
        FForm.SetControlTreeEnabled(FForm.nextPresetTabSheet, AEnabled);
      if Assigned(FForm.nextDesignerTabSheet) then
        FForm.SetControlTreeEnabled(FForm.nextDesignerTabSheet, AEnabled);
      if Assigned(FForm.nextSettingsTabSheet) then
        FForm.SetControlTreeEnabled(FForm.nextSettingsTabSheet, AEnabled);
    end;
    1:
    begin
      if Assigned(FForm.reshadeTabSheet) then
        FForm.SetControlTreeEnabled(FForm.reshadeTabSheet,     AEnabled);
      FForm.SetControlTreeEnabled(FForm.vkbasaltTabsheet,    AEnabled);
      FForm.SetControlTreeEnabled(FForm.vksumiTabSheet,      AEnabled);
    end;
    2:
    begin
      FForm.SetControlTreeEnabled(FForm.optiscalertabsheet,  AEnabled);
      if Assigned(FForm.losslessScalingTabSheet) then
        FForm.SetControlTreeEnabled(FForm.losslessScalingTabSheet, AEnabled);
      if Assigned(FForm.frameLimiterTabSheet) then
      begin
        // Keep Presets card clickable so users can re-enable vkNemu after selecting OFF
        if Assigned(FForm.FFrameLimiterParamsCard) then
          FForm.SetControlTreeEnabled(FForm.FFrameLimiterParamsCard, AEnabled);
        if Assigned(FForm.FFrameLimiterHeaderCard) then
          FForm.SetControlTreeEnabled(FForm.FFrameLimiterHeaderCard, True);
      end;
      if AEnabled then
      begin
        if Assigned(FForm.nvidiaRadioButton) and FForm.nvidiaRadioButton.Checked then
        begin
          if Assigned(FForm.spoofCheckBox) then FForm.spoofCheckBox.Enabled := False;
          if Assigned(FForm.forcereflexCheckBox) then FForm.forcereflexCheckBox.Enabled := False;
          if Assigned(FForm.reflexComboBox) then FForm.reflexComboBox.Enabled := False;
        end
        else if Assigned(FForm.mesaRadioButton) and FForm.mesaRadioButton.Checked then
        begin
          if Assigned(FForm.spoofCheckBox) then FForm.spoofCheckBox.Enabled := True;
          if Assigned(FForm.forcereflexCheckBox) then
          begin
            FForm.forcereflexCheckBox.Enabled := True;
            if Assigned(FForm.reflexComboBox) then
              FForm.reflexComboBox.Enabled := FForm.forcereflexCheckBox.Checked;
          end;
        end;
      end;
      if Assigned(FForm.noneUpscalerRadioButton) and FForm.noneUpscalerRadioButton.Checked then
      begin
        if Assigned(FForm.FOsGpuCard) then FForm.SetControlTreeEnabled(FForm.FOsGpuCard, False);
        if Assigned(FForm.FOsOptionsCard) then FForm.SetControlTreeEnabled(FForm.FOsOptionsCard, False);
        if Assigned(FForm.optversionComboBox) then FForm.optversionComboBox.Enabled := False;
        if Assigned(FForm.checkupdBitBtn) then FForm.checkupdBitBtn.Enabled := False;
      end
      else if Assigned(FForm.helixsrRadioButton) and FForm.helixsrRadioButton.Checked then
      begin
        if Assigned(FForm.optversionComboBox) then FForm.optversionComboBox.Enabled := False;
      end;
      if Assigned(FForm.dlssenablerToggleBtn) then FForm.dlssenablerToggleBtn.Enabled := False;
    end;
    3: begin
         FForm.SetControlTreeEnabled(FForm.tweaksTabSheet, AEnabled);
         if Assigned(FForm.launchArgsTabSheet) then
           FForm.SetControlTreeEnabled(FForm.launchArgsTabSheet, AEnabled);
       end;
  end;
  // Disable Save when the toggled tool owns the currently visible tab
  if ActiveToolIndex = AToolIdx then
    SetSaveBtnEnabled(AEnabled);
end;

function TSidebarNavHelper.ActiveToolIndex: Integer;
var
  P: TTabSheet;
begin
  P := FForm.goverlayPageControl.ActivePage;
  if (P = FForm.presetTabSheet) or (P = FForm.visualTabSheet) or
     (P = FForm.performanceTabSheet) or (P = FForm.metricsTabSheet) or
     (P = FForm.extrasTabSheet) or (P = FForm.benchmarksTabSheet) or
     (Assigned(FForm.nextPresetTabSheet) and (
       (P = FForm.nextPresetTabSheet) or (P = FForm.nextDesignerTabSheet) or
       (P = FForm.nextSettingsTabSheet)
     )) then
    Result := 0
  else if (P = FForm.reshadeTabSheet) or (P = FForm.vkbasaltTabsheet) or (P = FForm.vksumiTabSheet) then
    Result := 1
  else if (P = FForm.optiscalertabsheet) or (P = FForm.losslessScalingTabSheet) or
          (Assigned(FForm.frameLimiterTabSheet) and (P = FForm.frameLimiterTabSheet)) then
    Result := 2
  else if (P = FForm.tweaksTabSheet) or (P = FForm.launchArgsTabSheet) then
    Result := 3
  else
    Result := -1;
end;

procedure TSidebarNavHelper.SetSaveBtnEnabled(AEnabled: Boolean);
begin
  FForm.saveBitBtn.Enabled := AEnabled;
  FForm.saveBitBtn.Visible := False;
end;

procedure TSidebarNavHelper.SetControlTreeEnabled(ACtrl: TWinControl; AEnabled: Boolean);
var
  VkNemuModEnabled: Boolean;

  function IsAncestorOfVkNemu(C: TControl): Boolean;
  var
    P: TWinControl;
  begin
    Result := False;
    if (not Assigned(FForm.FVkNemuSec)) or (C = nil) then Exit;
    P := FForm.FVkNemuSec.Parent;
    while Assigned(P) and (P <> FForm) do
    begin
      if P = C then Exit(True);
      P := P.Parent;
    end;
  end;

  function IsBannerOrExempt(C: TControl): Boolean;
  begin
    Result := (C = FForm.FMangoHudMissingBanner) or (C = FForm.FVkBasaltMissingBanner) or
              (C = FForm.FReshadeMissingBanner) or
              (C = FForm.FVkSumiMissingBanner) or (C = FForm.FTweaksMissingBanner) or
              (C = FForm.FLosslessMissingBanner) or (C = FForm.FOptiMissingBanner) or
              (C = FForm.FDlssNrMissingBanner) or (C.Tag = 9995);
  end;

  procedure Recurse(ANode: TWinControl);
  var
    i: Integer;
    Child: TControl;
    TargetVal: Boolean;
  begin
    if IsBannerOrExempt(ANode) then
    begin
      if not ANode.Enabled then
        ANode.Enabled := True;
      Exit;
    end;
    if (ANode = FForm.FVkNemuSec) then
    begin
      if ANode.Enabled <> VkNemuModEnabled then
        ANode.Enabled := VkNemuModEnabled;
      if not VkNemuModEnabled then
      begin
        for i := 0 to ANode.ControlCount - 1 do
          if ANode.Controls[i].Enabled then
            ANode.Controls[i].Enabled := False;
      end
      else
      begin
        if Assigned(FForm.FVkNemuToggleBtn) and (not FForm.FVkNemuToggleBtn.Enabled) then
          FForm.FVkNemuToggleBtn.Enabled := True;
        if Assigned(FForm.FVkNemuSectionLbl) and (not FForm.FVkNemuSectionLbl.Enabled) then
          FForm.FVkNemuSectionLbl.Enabled := True;
        if Assigned(FForm.FVkNemuFlowCard) and (not FForm.FVkNemuFlowCard.Enabled) then
          FForm.FVkNemuFlowCard.Enabled := True;
        FForm.VkNemuToggleChange(nil);
      end;
      Exit;
    end;

    if VkNemuModEnabled and IsAncestorOfVkNemu(ANode) then
      TargetVal := True
    else
      TargetVal := AEnabled;
    if ANode.Enabled <> TargetVal then
      ANode.Enabled := TargetVal;

    for i := 0 to ANode.ControlCount - 1 do
    begin
      Child := ANode.Controls[i];
      if IsBannerOrExempt(Child) then
      begin
        if not Child.Enabled then
          Child.Enabled := True;
        Continue;
      end;
      if (Child = FForm.FVkNemuSec) then
      begin
        Recurse(TWinControl(Child));
        Continue;
      end;
      if (Child = FForm.dlssenablerToggleBtn) or (Child.Name = 'FMainDlssNrToggleBtn') then
      begin
        if Child.Enabled then
          Child.Enabled := False;
        Continue;
      end;
      if VkNemuModEnabled and IsAncestorOfVkNemu(Child) then
        TargetVal := True
      else
        TargetVal := AEnabled;
      if Child.Enabled <> TargetVal then
        Child.Enabled := TargetVal;
      if Child is TWinControl then
        Recurse(TWinControl(Child));
    end;
  end;

begin
  if not Assigned(ACtrl) then Exit;
  VkNemuModEnabled := TConfigManager.IsModuleEnabled(MODULE_VKNEMU, False);
  Recurse(ACtrl);
end;

procedure TSidebarNavHelper.RemoveTweaksFromGameFGMod(const AFGModFile: string);
var
  ConfigPath, InterpMethod: string;
  Ini: TIniFile;
begin
  ConfigPath := ExtractFilePath(AFGModFile) + 'bgmod.conf';
  if not FileExists(ConfigPath) then Exit;
  Ini := TIniFile.Create(ConfigPath);
  try
    Ini.WriteString('Config', 'GOVERLAY_TWEAKS', '0');
  finally
    Ini.Free;
  end;
end;

procedure TSidebarNavHelper.RemoveOptiScalerGameFiles(const AGameCfgDir: string);
var
  Dir: string;
  VarsList: TStringList;
  VarsFilePath: string;
  i: Integer;
begin
  Dir := IncludeTrailingPathDelimiter(AGameCfgDir);
  ExecuteShellCommand(
    'rm -f ' +
    QuotedStr(Dir + 'OptiScaler.dll') + ' ' +
    QuotedStr(Dir + 'OptiScaler.ini') + ' ' +
    QuotedStr(Dir + 'fakenvapi.dll') + ' ' +
    QuotedStr(Dir + 'fakenvapi.ini') + ' ' +
    QuotedStr(Dir + 'amd_fidelityfx_framegeneration_dx12.dll') + ' ' +
    QuotedStr(Dir + 'amd_fidelityfx_upscaler_dx12.dll') + ' ' +
    QuotedStr(Dir + 'amd_fidelityfx_vk.dll') + ' ' +
    QuotedStr(Dir + 'amd_fidelityfx_dx12.dll') + ' ' +
    QuotedStr(Dir + 'dlssg_to_fsr3_amd_is_better.dll') + ' ' +
    QuotedStr(Dir + 'libxess.dll') + ' ' +
    QuotedStr(Dir + 'libxess_dx11.dll') + ' ' +
    QuotedStr(Dir + 'libxess_fg.dll') + ' ' +
    QuotedStr(Dir + 'libxell.dll') + ' ' +
    QuotedStr(Dir + 'nvngx.dll') + ' ' +
    QuotedStr(Dir + 'nvngx_dlss.dll') + ' ' +
    QuotedStr(Dir + 'nvngx_dlssd.dll') + ' ' +
    QuotedStr(Dir + 'nvngx_dlssg.dll') + ' ' +
    QuotedStr(Dir + 'setup_linux.sh') + ' ' +
    QuotedStr(Dir + 'setup_windows.bat') + ' ' +
    QuotedStr(Dir + '!! README_EXTRACT ALL FILES TO GAME FOLDER !!.txt') + ' 2>/dev/null');
  ExecuteShellCommand(
    'rm -rf ' +
    QuotedStr(Dir + 'D3D12_OptiScaler') + ' ' +
    QuotedStr(Dir + 'Licenses') + ' ' +
    QuotedStr(Dir + 'plugins') + ' ' +
    QuotedStr(Dir + 'FSR4_LATEST') + ' ' +
    QuotedStr(Dir + 'FSR4_INT8') + ' 2>/dev/null');

  VarsFilePath := Dir + 'goverlay.vars';
  if FileExists(VarsFilePath) then
  begin
    VarsList := TStringList.Create;
    try
      VarsList.LoadFromFile(VarsFilePath);
      for i := VarsList.Count - 1 downto 0 do
      begin
        if SameText(Copy(VarsList[i], 1, 11), 'fsrversion=') or
           SameText(Copy(VarsList[i], 1, 12), 'xessversion=') or
           SameText(Copy(VarsList[i], 1, 12), 'optipatcher=') or
           SameText(Copy(VarsList[i], 1, 12), 'dlssversion=') or
           SameText(Copy(VarsList[i], 1, 18), 'optiscalerversion=') or
           SameText(Copy(VarsList[i], 1, 17), 'fakenvapiversion=') then
          VarsList.Delete(i);
      end;
      VarsList.SaveToFile(VarsFilePath);
    finally
      VarsList.Free;
    end;
  end;
end;

procedure TSidebarNavHelper.CopyOptiScalerGameFiles(const AGameCfgDir: string);
var
  ConfigPath, CacheDir: string;
  Ini: TIniFile;
  OptChannel: Integer;
  UpscalerType: Integer;
  NativeDlss: Integer;
  Settings: TOptiScalerSettings;
  FsrDllSrc, FsrSrcDir, FsrVersionName, FsrFileName: string;
  FsrFiles: TStringList;
  FsrCopied: Boolean;
  Arch: TRDNAArchitecture;
  ModelsDir, ProxyDllName, FFile: string;
  DlssNrSrcDir, DlssNrDstDir: string;
  ManifestList: TStringList;
  i: Integer;
  SavedFsrVer, GameVarsPath, VarsLine, VarsKey: string;
  VarsSL: TStringList;
  VarsSep: Integer;
  VarsFound: Boolean;
begin
  UpscalerType := 0;
  OptChannel := 0;
  NativeDlss := 0;
  ConfigPath := IncludeTrailingPathDelimiter(AGameCfgDir) + 'bgmod.conf';
  if FileExists(ConfigPath) then
  begin
    Ini := TIniFile.Create(ConfigPath);
    try
      UpscalerType := Ini.ReadInteger('Config', 'UPSCALER_TYPE', 0);
      OptChannel := Ini.ReadInteger('Config', 'OPT_CHANNEL', 0);
      NativeDlss := Ini.ReadInteger('Config', 'HELIXSR_NATIVE_DLSS', 0);
    finally
      Ini.Free;
    end;
  end;

  if UpscalerType = 1 then
    CacheDir := GetDlssEnablerPath(OptChannel <> 1)
  else if UpscalerType = 3 then
    CacheDir := GetBGModOriginalHelixSRPath
  else if UpscalerType = 4 then
  begin
    Arch := DetectRDNAArchitecture;
    if LoadOptiScalerConfig(FForm.FActiveGameName, Settings) then
    begin
      if Settings.DlssNrArchIndex = 1 then Arch := rdna4
      else if Settings.DlssNrArchIndex = 2 then Arch := rdna3;
    end;
    CacheDir := GetBGModDlssNrPath(RDNAArchitectureToString(Arch));
  end
  else
    case OptChannel of
      1: CacheDir := GetBGModOriginalEdgePath;
      2: CacheDir := GetBGModOriginalCustomPath;
    else
      CacheDir := GetBGModOriginalPath;
    end;

  GameVarsPath := IncludeTrailingPathDelimiter(AGameCfgDir) + 'goverlay.vars';
  SavedFsrVer := '';
  if FileExists(GameVarsPath) then
  begin
    VarsSL := TStringList.Create;
    try
      VarsSL.LoadFromFile(GameVarsPath);
      for i := 0 to VarsSL.Count - 1 do
      begin
        VarsLine := Trim(VarsSL[i]);
        VarsSep := Pos('=', VarsLine);
        if VarsSep > 0 then
        begin
          VarsKey := Trim(Copy(VarsLine, 1, VarsSep - 1));
          if SameText(VarsKey, 'fsrversion') then
          begin
            SavedFsrVer := Trim(Copy(VarsLine, VarsSep + 1, Length(VarsLine)));
            Break;
          end;
        end;
      end;
    finally
      VarsSL.Free;
    end;
  end;

  WriteLn('[BGMOD] Copying OptiScaler assets from ', CacheDir, ' to ', AGameCfgDir);
  ExecuteShellCommand('cp -rn ' + QuotedStr(IncludeTrailingPathDelimiter(CacheDir) + '.') + ' ' +
    QuotedStr(AGameCfgDir) + ' 2>/dev/null');
  if FileExists(IncludeTrailingPathDelimiter(CacheDir) + 'goverlay.vars') then
    ExecuteShellCommand('cp -f ' + QuotedStr(IncludeTrailingPathDelimiter(CacheDir) + 'goverlay.vars') + ' ' +
      QuotedStr(AGameCfgDir) + ' 2>/dev/null');

  // Preserve the user's selected fsrversion in the game profile goverlay.vars
  // so refreshing component versions from CacheDir never resets it.
  if (SavedFsrVer <> '') and FileExists(GameVarsPath) then
  begin
    VarsSL := TStringList.Create;
    try
      VarsSL.LoadFromFile(GameVarsPath);
      VarsFound := False;
      for i := 0 to VarsSL.Count - 1 do
      begin
        VarsLine := Trim(VarsSL[i]);
        VarsSep := Pos('=', VarsLine);
        if VarsSep > 0 then
        begin
          VarsKey := Trim(Copy(VarsLine, 1, VarsSep - 1));
          if SameText(VarsKey, 'fsrversion') then
          begin
            VarsSL[i] := 'fsrversion=' + SavedFsrVer;
            VarsFound := True;
            Break;
          end;
        end;
      end;
      if not VarsFound then
        VarsSL.Add('fsrversion=' + SavedFsrVer);
      VarsSL.SaveToFile(GameVarsPath);
    finally
      VarsSL.Free;
    end;
  end;

  // OptiScaler.dll runtime binary must match the active channel (force overwrite pre-existing DLL)
  if FileExists(IncludeTrailingPathDelimiter(CacheDir) + 'OptiScaler.dll') then
    CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'OptiScaler.dll',
             IncludeTrailingPathDelimiter(AGameCfgDir) + 'OptiScaler.dll');

  // HelixSR deployment (UPSCALER_TYPE = 3): Native DLSS loader or OptiScaler backend
  if UpscalerType = 3 then
  begin
    if NativeDlss = 1 then
    begin
      if FileExists(IncludeTrailingPathDelimiter(CacheDir) + 'dlss-loader' + PathDelim + 'dxgi.dll') then
        CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'dlss-loader' + PathDelim + 'dxgi.dll',
                 IncludeTrailingPathDelimiter(AGameCfgDir) + 'dxgi.dll');
      if FileExists(IncludeTrailingPathDelimiter(CacheDir) + 'HelixSR-fsrfg' + PathDelim + 'amd_fidelityfx_dx12.dll') then
        CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'HelixSR-fsrfg' + PathDelim + 'amd_fidelityfx_dx12.dll',
                 IncludeTrailingPathDelimiter(AGameCfgDir) + 'nvngx.dll')
      else if FileExists(IncludeTrailingPathDelimiter(CacheDir) + 'amd_fidelityfx_dx12.dll') then
        CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'amd_fidelityfx_dx12.dll',
                 IncludeTrailingPathDelimiter(AGameCfgDir) + 'nvngx.dll');
      if FileExists(IncludeTrailingPathDelimiter(CacheDir) + 'helixsr.ini') then
        CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'helixsr.ini',
                 IncludeTrailingPathDelimiter(AGameCfgDir) + 'helixsr.ini')
      else if FileExists(IncludeTrailingPathDelimiter(CacheDir) + 'HelixSR-fsrfg' + PathDelim + 'helixsr.ini') then
        CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'HelixSR-fsrfg' + PathDelim + 'helixsr.ini',
                 IncludeTrailingPathDelimiter(AGameCfgDir) + 'helixsr.ini');
    end
    else
    begin
      if FileExists(IncludeTrailingPathDelimiter(CacheDir) + 'optiscaler' + PathDelim + 'OptiScaler.dll') then
        CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'optiscaler' + PathDelim + 'OptiScaler.dll',
                 IncludeTrailingPathDelimiter(AGameCfgDir) + 'OptiScaler.dll')
      else if FileExists(IncludeTrailingPathDelimiter(CacheDir) + 'helixsr-scaler' + PathDelim + 'OptiScaler.dll') then
        CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'helixsr-scaler' + PathDelim + 'OptiScaler.dll',
                 IncludeTrailingPathDelimiter(AGameCfgDir) + 'OptiScaler.dll');
      if FileExists(IncludeTrailingPathDelimiter(CacheDir) + 'optiscaler' + PathDelim + 'fakenvapi.dll') then
        CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'optiscaler' + PathDelim + 'fakenvapi.dll',
                 IncludeTrailingPathDelimiter(AGameCfgDir) + 'fakenvapi.dll');
      if (not FileExists(IncludeTrailingPathDelimiter(AGameCfgDir) + 'fakenvapi.ini')) and
         FileExists(IncludeTrailingPathDelimiter(CacheDir) + 'optiscaler' + PathDelim + 'fakenvapi.ini') then
        CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'optiscaler' + PathDelim + 'fakenvapi.ini',
                 IncludeTrailingPathDelimiter(AGameCfgDir) + 'fakenvapi.ini');
      ForceDirectories(IncludeTrailingPathDelimiter(AGameCfgDir) + 'HelixSR');
      if FileExists(IncludeTrailingPathDelimiter(CacheDir) + 'HelixSR-fsrfg' + PathDelim + 'amd_fidelityfx_dx12.dll') then
      begin
        CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'HelixSR-fsrfg' + PathDelim + 'amd_fidelityfx_dx12.dll',
                 IncludeTrailingPathDelimiter(AGameCfgDir) + 'HelixSR' + PathDelim + 'helixsr.dll');
        CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'HelixSR-fsrfg' + PathDelim + 'amd_fidelityfx_dx12.dll',
                 IncludeTrailingPathDelimiter(AGameCfgDir) + 'HelixSR' + PathDelim + 'helixsr_upscaler.dll');
      end
      else if FileExists(IncludeTrailingPathDelimiter(CacheDir) + 'amd_fidelityfx_dx12.dll') then
      begin
        CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'amd_fidelityfx_dx12.dll',
                 IncludeTrailingPathDelimiter(AGameCfgDir) + 'HelixSR' + PathDelim + 'helixsr.dll');
        CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'amd_fidelityfx_dx12.dll',
                 IncludeTrailingPathDelimiter(AGameCfgDir) + 'HelixSR' + PathDelim + 'helixsr_upscaler.dll');
      end;
      if FileExists(IncludeTrailingPathDelimiter(CacheDir) + 'helixsr.ini') then
        CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'helixsr.ini',
                 IncludeTrailingPathDelimiter(AGameCfgDir) + 'HelixSR' + PathDelim + 'helixsr.ini')
      else if FileExists(IncludeTrailingPathDelimiter(CacheDir) + 'HelixSR-fsrfg' + PathDelim + 'helixsr.ini') then
        CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'HelixSR-fsrfg' + PathDelim + 'helixsr.ini',
                 IncludeTrailingPathDelimiter(AGameCfgDir) + 'HelixSR' + PathDelim + 'helixsr.ini');
    end;
  end;

  // DLSS-NR deployment (UPSCALER_TYPE = 4): direct-file copy with manifest
  if UpscalerType = 4 then
  begin
    ManifestList := TStringList.Create;
    try
      ProxyDllName := 'dxgi.dll';
      if LoadOptiScalerConfig(FForm.FActiveGameName, Settings) then
      begin
        if Settings.FilenameItemIndex = 1 then
          ProxyDllName := 'version.dll';
      end;

      if FileExists(IncludeTrailingPathDelimiter(CacheDir) + 'optiscaler' + PathDelim + 'release' + PathDelim + 'OptiScaler.dll') then
      begin
        CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'optiscaler' + PathDelim + 'release' + PathDelim + 'OptiScaler.dll',
                 IncludeTrailingPathDelimiter(AGameCfgDir) + 'OptiScaler.dll');
        CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'optiscaler' + PathDelim + 'release' + PathDelim + 'OptiScaler.dll',
                 IncludeTrailingPathDelimiter(AGameCfgDir) + ProxyDllName);
        ManifestList.Add('OptiScaler.dll');
        ManifestList.Add(ProxyDllName);
      end
      else if FileExists(IncludeTrailingPathDelimiter(CacheDir) + 'optiscaler' + PathDelim + 'OptiScaler.dll') then
      begin
        CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'optiscaler' + PathDelim + 'OptiScaler.dll',
                 IncludeTrailingPathDelimiter(AGameCfgDir) + 'OptiScaler.dll');
        CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'optiscaler' + PathDelim + 'OptiScaler.dll',
                 IncludeTrailingPathDelimiter(AGameCfgDir) + ProxyDllName);
        ManifestList.Add('OptiScaler.dll');
        ManifestList.Add(ProxyDllName);
      end
      else if FileExists(IncludeTrailingPathDelimiter(CacheDir) + 'OptiScaler.dll') then
      begin
        CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'OptiScaler.dll',
                 IncludeTrailingPathDelimiter(AGameCfgDir) + 'OptiScaler.dll');
        CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'OptiScaler.dll',
                 IncludeTrailingPathDelimiter(AGameCfgDir) + ProxyDllName);
        ManifestList.Add('OptiScaler.dll');
        ManifestList.Add(ProxyDllName);
      end;

      // Supporting OptiScaler backend directory
      if DirectoryExists(IncludeTrailingPathDelimiter(CacheDir) + 'optiscaler' + PathDelim + 'release' + PathDelim + 'OptiScaler') then
        ExecuteShellCommand('cp -rf ' + QuotedStr(IncludeTrailingPathDelimiter(CacheDir) + 'optiscaler' + PathDelim + 'release' + PathDelim + 'OptiScaler') + ' ' +
          QuotedStr(AGameCfgDir) + ' 2>/dev/null')
      else if DirectoryExists(IncludeTrailingPathDelimiter(CacheDir) + 'optiscaler' + PathDelim + 'OptiScaler') then
        ExecuteShellCommand('cp -rf ' + QuotedStr(IncludeTrailingPathDelimiter(CacheDir) + 'optiscaler' + PathDelim + 'OptiScaler') + ' ' +
          QuotedStr(AGameCfgDir) + ' 2>/dev/null')
      else if DirectoryExists(IncludeTrailingPathDelimiter(CacheDir) + 'OptiScaler') then
        ExecuteShellCommand('cp -rf ' + QuotedStr(IncludeTrailingPathDelimiter(CacheDir) + 'OptiScaler') + ' ' +
          QuotedStr(AGameCfgDir) + ' 2>/dev/null');

      // OptiScaler.ini template from OptiScaler-NR
      if FileExists(IncludeTrailingPathDelimiter(CacheDir) + 'optiscaler' + PathDelim + 'release' + PathDelim + 'OptiScaler.ini') then
      begin
        if not FileExists(IncludeTrailingPathDelimiter(AGameCfgDir) + 'OptiScaler.ini') then
          CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'optiscaler' + PathDelim + 'release' + PathDelim + 'OptiScaler.ini',
                   IncludeTrailingPathDelimiter(AGameCfgDir) + 'OptiScaler.ini');
      end
      else if FileExists(IncludeTrailingPathDelimiter(CacheDir) + 'optiscaler' + PathDelim + 'OptiScaler.ini') then
      begin
        if not FileExists(IncludeTrailingPathDelimiter(AGameCfgDir) + 'OptiScaler.ini') then
          CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'optiscaler' + PathDelim + 'OptiScaler.ini',
                   IncludeTrailingPathDelimiter(AGameCfgDir) + 'OptiScaler.ini');
      end;

      // 0.0.9 ASI plugin (dlssnr-amd.asi -> <Game>/OptiScaler/plugins/dlssnr-amd.asi for OptiScaler 0.10+)
      if FileExists(IncludeTrailingPathDelimiter(CacheDir) + 'optiscaler' + PathDelim + 'asi' + PathDelim + 'dlssnr-amd.asi') then
      begin
        ForceDirectories(IncludeTrailingPathDelimiter(AGameCfgDir) + 'OptiScaler' + PathDelim + 'plugins');
        CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'optiscaler' + PathDelim + 'asi' + PathDelim + 'dlssnr-amd.asi',
                 IncludeTrailingPathDelimiter(AGameCfgDir) + 'OptiScaler' + PathDelim + 'plugins' + PathDelim + 'dlssnr-amd.asi');
        ManifestList.Add('OptiScaler/plugins/dlssnr-amd.asi');
      end;

      if FileExists(IncludeTrailingPathDelimiter(CacheDir) + 'dlssnr_core.dll') then
      begin
        CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'dlssnr_core.dll',
                 IncludeTrailingPathDelimiter(AGameCfgDir) + 'dlssnr_core.dll');
        ManifestList.Add('dlssnr_core.dll');
      end
      else if FileExists(IncludeTrailingPathDelimiter(CacheDir) + 'optiscaler' + PathDelim + 'dlssnr_core.dll') then
      begin
        CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'optiscaler' + PathDelim + 'dlssnr_core.dll',
                 IncludeTrailingPathDelimiter(AGameCfgDir) + 'dlssnr_core.dll');
        ManifestList.Add('dlssnr_core.dll');
      end;

      if FileExists(IncludeTrailingPathDelimiter(CacheDir) + 'nvngx.dll_dlssnr.dll') then
      begin
        CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'nvngx.dll_dlssnr.dll',
                 IncludeTrailingPathDelimiter(AGameCfgDir) + 'nvngx.dll_dlssnr.dll');
        ManifestList.Add('nvngx.dll_dlssnr.dll');
      end
      else if FileExists(IncludeTrailingPathDelimiter(CacheDir) + 'optiscaler' + PathDelim + 'nvngx.dll_dlssnr.dll') then
      begin
        CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'optiscaler' + PathDelim + 'nvngx.dll_dlssnr.dll',
                 IncludeTrailingPathDelimiter(AGameCfgDir) + 'nvngx.dll_dlssnr.dll');
        ManifestList.Add('nvngx.dll_dlssnr.dll');
      end;

      // Copy the dlssnr-amd runtime directory (weights + Vulkan control layer)
      DlssNrSrcDir := IncludeTrailingPathDelimiter(CacheDir) + 'dlssnr-amd';
      DlssNrDstDir := IncludeTrailingPathDelimiter(AGameCfgDir) + 'dlssnr-amd';
      if DirectoryExists(DlssNrSrcDir) then
        ExecuteShellCommand('cp -rf ' + QuotedStr(IncludeTrailingPathDelimiter(DlssNrSrcDir) + '.') + ' ' +
          QuotedStr(DlssNrDstDir) + ' 2>/dev/null');

      if FileExists(IncludeTrailingPathDelimiter(CacheDir) + 'fakenvapi.dll') then
      begin
        CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'fakenvapi.dll',
                 IncludeTrailingPathDelimiter(AGameCfgDir) + 'fakenvapi.dll');
        ManifestList.Add('fakenvapi.dll');
      end;
      if FileExists(IncludeTrailingPathDelimiter(CacheDir) + 'fakenvapi.ini') then
      begin
        if not FileExists(IncludeTrailingPathDelimiter(AGameCfgDir) + 'fakenvapi.ini') then
          CopyFile(IncludeTrailingPathDelimiter(CacheDir) + 'fakenvapi.ini',
                   IncludeTrailingPathDelimiter(AGameCfgDir) + 'fakenvapi.ini');
        ManifestList.Add('fakenvapi.ini');
      end;

      ModelsDir := GetBGModDlssNrModelsPath;
      if FileExists(IncludeTrailingPathDelimiter(ModelsDir) + 'CC_SMALL_FP8.bin') then
      begin
        ForceDirectories(DlssNrDstDir);
        CopyFile(IncludeTrailingPathDelimiter(ModelsDir) + 'CC_SMALL_FP8.bin',
                 IncludeTrailingPathDelimiter(DlssNrDstDir) + 'CC_SMALL_FP8.bin');
        ManifestList.Add('dlssnr-amd/CC_SMALL_FP8.bin');
      end;
      if FileExists(IncludeTrailingPathDelimiter(ModelsDir) + 'CC_SILVER_AARDWOLD.bin') then
      begin
        ForceDirectories(DlssNrDstDir);
        CopyFile(IncludeTrailingPathDelimiter(ModelsDir) + 'CC_SILVER_AARDWOLD.bin',
                 IncludeTrailingPathDelimiter(DlssNrDstDir) + 'CC_SILVER_AARDWOLD.bin');
        ManifestList.Add('dlssnr-amd/CC_SILVER_AARDWOLD.bin');
      end;
      if FileExists(IncludeTrailingPathDelimiter(ModelsDir) + 'dlssnr-small.bin') then
      begin
        CopyFile(IncludeTrailingPathDelimiter(ModelsDir) + 'dlssnr-small.bin',
                 IncludeTrailingPathDelimiter(AGameCfgDir) + 'dlssnr-small.bin');
        ManifestList.Add('dlssnr-small.bin');
      end;
      if FileExists(IncludeTrailingPathDelimiter(ModelsDir) + 'dlssnr.bin') then
      begin
        CopyFile(IncludeTrailingPathDelimiter(ModelsDir) + 'dlssnr.bin',
                 IncludeTrailingPathDelimiter(AGameCfgDir) + 'dlssnr.bin');
        ManifestList.Add('dlssnr.bin');
      end;

      if FileExists(IncludeTrailingPathDelimiter(AGameCfgDir) + 'dlssnr-amd.ini') then
        ManifestList.Add('dlssnr-amd.ini');

      ManifestList.SaveToFile(IncludeTrailingPathDelimiter(AGameCfgDir) + 'dlssnr-amd-install.txt');
    finally
      ManifestList.Free;
    end;
  end
  else if FileExists(IncludeTrailingPathDelimiter(AGameCfgDir) + 'dlssnr-amd-install.txt') then
  begin
    // Game switched away from DLSS-NR: remove tracked files
    ManifestList := TStringList.Create;
    try
      ManifestList.LoadFromFile(IncludeTrailingPathDelimiter(AGameCfgDir) + 'dlssnr-amd-install.txt');
      for i := 0 to ManifestList.Count - 1 do
      begin
        FFile := Trim(ManifestList[i]);
        if (FFile <> '') and FileExists(IncludeTrailingPathDelimiter(AGameCfgDir) + FFile) then
          DeleteFile(IncludeTrailingPathDelimiter(AGameCfgDir) + FFile);
      end;
      DeleteFile(IncludeTrailingPathDelimiter(AGameCfgDir) + 'dlssnr-amd-install.txt');
    finally
      ManifestList.Free;
    end;
    DlssNrDstDir := IncludeTrailingPathDelimiter(AGameCfgDir) + 'dlssnr-amd';
    if DirectoryExists(DlssNrDstDir) then
      ExecuteShellCommand('rm -rf ' + QuotedStr(DlssNrDstDir) + ' 2>/dev/null');
  end;

  // Copy the correct FSR DLLs based on the saved version configuration for this game profile
  if LoadOptiScalerConfig(FForm.FActiveGameName, Settings) then
  begin
    FsrVersionName := Trim(Settings.FsrVersionName);
    if FsrVersionName = '' then
    begin
      case Settings.FsrversionItemIndex of
        1: FsrVersionName := '4.1.1b';
        2: FsrVersionName := '4.0.2c';
      else
        FsrVersionName := 'Latest';
      end;
    end
    else if SameText(FsrVersionName, '4.0.2c (INT8)') or SameText(FsrVersionName, '4.0.2c INT8') then
      FsrVersionName := '4.0.2c'
    else if SameText(FsrVersionName, 'Latest (FP8)') then
      FsrVersionName := 'Latest';

    // Purge previous FSR DLL variants so multi-DLL builds cannot leave orphans.
    DeleteFile(IncludeTrailingPathDelimiter(AGameCfgDir) + 'amd_fidelityfx_upscaler_dx12.dll');
    DeleteFile(IncludeTrailingPathDelimiter(AGameCfgDir) + 'amdvkffx64.dll');
    DeleteFile(IncludeTrailingPathDelimiter(AGameCfgDir) + 'amdxcffx64.dll');

    FsrCopied := False;
    if not SameText(FsrVersionName, 'Latest') then
    begin
      FsrSrcDir := IncludeTrailingPathDelimiter(GetFSR4BasePath) + FsrVersionName;
      if DirectoryExists(FsrSrcDir) then
      begin
        FsrFiles := FindAllFiles(FsrSrcDir, '*.dll', False);
        try
          for FsrFileName in FsrFiles do
          begin
            if CopyFile(FsrFileName,
                        IncludeTrailingPathDelimiter(AGameCfgDir) + ExtractFileName(FsrFileName)) then
              FsrCopied := True;
          end;
        finally
          FsrFiles.Free;
        end;
      end;
    end;

    if not FsrCopied then
    begin
      // Fallback to Latest if selected alternative DLLs are missing
      FsrDllSrc := IncludeTrailingPathDelimiter(GetFSR4BasePath) + 'Latest' + PathDelim + 'amd_fidelityfx_upscaler_dx12.dll';
      // Fallback to cache root if Latest in central FSR4 is missing
      if not FileExists(FsrDllSrc) then
        FsrDllSrc := IncludeTrailingPathDelimiter(CacheDir) + 'amd_fidelityfx_upscaler_dx12.dll';

      if FileExists(FsrDllSrc) then
      begin
        WriteLn('[BGMOD] CopyOptiScalerGameFiles: Copying Latest FSR DLL fallback to ', AGameCfgDir);
        CopyFile(FsrDllSrc, IncludeTrailingPathDelimiter(AGameCfgDir) + 'amd_fidelityfx_upscaler_dx12.dll');
      end;
    end
    else
      WriteLn('[BGMOD] CopyOptiScalerGameFiles: Copying FSR ', FsrVersionName, ' DLLs to ', AGameCfgDir);
  end;
end;

procedure TSidebarNavHelper.RestoreNavRailColors;
var
  i: Integer;
  BgActive, BgNormal, TextActive, TextInactive, ToggleColor: TColor;
begin
  if Length(FForm.FNavItems) = 0 then Exit;
  if CurrentTheme = tmLight then
  begin
    BgActive    := NAV_LIGHT_ACTIVE;
    BgNormal    := NAV_LIGHT_BG;
    TextActive  := clBlack;
    TextInactive := $00555555;
    ToggleColor := NAV_LIGHT_BG;
  end
  else
  begin
    BgActive    := NAV_COLOR_ACTIVE;
    BgNormal    := NAV_COLOR_BG;
    TextActive  := clWhite;
    TextInactive := $00AAAAAA;
    ToggleColor := $00221F1E;
  end;

  for i := 0 to High(FForm.FNavItems) do
  begin
    if i = FForm.FNavActive then
    begin
      FForm.FNavItems[i].Color       := BgActive;
      FForm.FNavIcons[i].Font.Color  := TextActive;
      FForm.FNavLabels[i].Font.Color := TextActive;
    end
    else
    begin
      FForm.FNavItems[i].Color       := BgNormal;
      FForm.FNavIcons[i].Font.Color  := TextInactive;
      FForm.FNavLabels[i].Font.Color := TextInactive;
    end;
    FForm.FNavItems[i].Invalidate;
  end;
  if Assigned(FForm.FNavToggleBtn) then
  begin
    FForm.FNavToggleBtn.Color := ToggleColor;
    FForm.FNavToggleBtn.Font.Color := IfThen(CurrentTheme = tmLight, $00555555, $00AAAAAA);
  end;
  if Assigned(FForm.FSettingsIconLbl) then
    FForm.FSettingsIconLbl.Font.Color := TextInactive;
end;

procedure TSidebarNavHelper.SetNavActive(AIndex: Integer);
var
  i: Integer;
  IconPath: string;
  IsActive: Boolean;
begin
  DbgLog(Format('  SetNavActive(%d) BEGIN', [AIndex]));
  FForm.FNavActive := AIndex;
  if AIndex >= 0 then
    FForm.goverlayPageControl.BorderSpacing.Bottom := 0;
  for i := 0 to High(FForm.FNavItems) do
  begin
    IsActive := i = AIndex;
    if IsActive then
    begin
      FForm.FNavIndicators[i].Visible     := True;
      FForm.FNavIndicators[i].Brush.Color := IfThen(i = 0, NAV_IND_GAMES, NAV_IND_TOOLS);
      FForm.FNavIndicators[i].Pen.Color   := IfThen(i = 0, NAV_IND_GAMES, NAV_IND_TOOLS);
      FForm.FNavIcons[i].Font.Color   := IfThen(CurrentTheme = tmLight, clBlack, clWhite);
      FForm.FNavLabels[i].Font.Color  := IfThen(CurrentTheme = tmLight, clBlack, clWhite);
    end
    else
    begin
      FForm.FNavIndicators[i].Visible := False;
      FForm.FNavIcons[i].Font.Color   := IfThen(CurrentTheme = tmLight, $00555555, $00AAAAAA);
      FForm.FNavLabels[i].Font.Color  := IfThen(CurrentTheme = tmLight, $00555555, $00AAAAAA);
    end;

    if Assigned(FForm.FNavImgIcons[i]) and (i < Length(FForm.FNavIconActive))
       and (FForm.FNavIconActive[i] <> IsActive) then
    begin
      FForm.FNavIconActive[i] := IsActive;
      if IsActive and (i < Length(FNavIconActivePics)) and Assigned(FNavIconActivePics[i]) then
        FForm.FNavImgIcons[i].Picture.Assign(FNavIconActivePics[i])
      else if (not IsActive) and (i < Length(FNavIconInactivePics)) and Assigned(FNavIconInactivePics[i]) then
        FForm.FNavImgIcons[i].Picture.Assign(FNavIconInactivePics[i])
      else
      begin
        case i of
          0: IconPath := FForm.GetAppBaseDir + 'assets/icons/' + IfThen(IsActive, 'games-active.png', 'games-inactive.png');
          1: IconPath := FForm.GetAppBaseDir + 'assets/icons/' + IfThen(IsActive, 'mango-active.png', 'mango-inactive.png');
          2: IconPath := FForm.GetAppBaseDir + 'assets/icons/' + IfThen(IsActive, 'postprocessing-active.png', 'postprocessing-inactive.png');
          3: IconPath := FForm.GetAppBaseDir + 'assets/icons/' + IfThen(IsActive, 'scale-up2-active.png', 'scale-up2.png');
          4: IconPath := FForm.GetAppBaseDir + 'assets/icons/' + IfThen(IsActive, 'envvars-active.png', 'envvars-inactive.png');
        end;
        if FileExists(IconPath) then
          try FForm.FNavImgIcons[i].Picture.LoadFromFile(IconPath); except end;
      end;
    end;
    FForm.FNavItems[i].Invalidate;
  end;

  if FForm.FNavActive = 1 then
    FForm.StartCube
  else
    FForm.StopCube;
  ApplyNavWidth(IfThen(FForm.FNavCollapsed, NAV_W_COLLAPSED, NAV_W_EXPANDED));
  DbgLog(Format('  SetNavActive(%d) END', [AIndex]));
end;

procedure TSidebarNavHelper.NavItemClick(Sender: TObject);
var
  Idx: Integer;
begin
  Idx := (Sender as TControl).Tag;
  if Assigned(FForm.FNavClickCBs[Idx]) then
    FForm.FNavClickCBs[Idx](FForm.FNavItems[Idx]);
end;

procedure TSidebarNavHelper.NavItemMouseEnter(Sender: TObject);
var
  Idx: Integer;
begin
  Idx := (Sender as TControl).Tag;
  FForm.FNavHoveredIdx := Idx;
  FForm.FNavItems[Idx].Invalidate;
end;

procedure TSidebarNavHelper.NavItemMouseLeave(Sender: TObject);
var
  Idx: Integer;
  Pt: TPoint;
begin
  Idx := (Sender as TControl).Tag;
  if (Idx >= 0) and (Idx < Length(FForm.FNavItems)) and Assigned(FForm.FNavItems[Idx]) then
  begin
    Pt := FForm.FNavItems[Idx].ScreenToClient(Mouse.CursorPos);
    if PtInRect(FForm.FNavItems[Idx].ClientRect, Pt) then
      Exit;
  end;
  FForm.FNavHoveredIdx := -1;
  if (Idx >= 0) and (Idx < Length(FForm.FNavItems)) and Assigned(FForm.FNavItems[Idx]) then
    FForm.FNavItems[Idx].Invalidate;
end;

procedure TSidebarNavHelper.NavItemPaint(Sender: TObject);
var
  P: TPanel;
  Idx: Integer;
  IsActive, IsHovered: Boolean;
  SidebarBg, PillBg, PillBorder: TColor;
  PadX, PadY, CornerR: Integer;
  PillRect: TRect;
begin
  P   := TPanel(Sender);
  Idx := P.Tag;

  IsActive  := (Idx = FForm.FNavActive);
  IsHovered := (Idx = FForm.FNavHoveredIdx);

  if CurrentTheme = tmLight then
    SidebarBg := RGBToColor(238, 238, 238)
  else
    SidebarBg := RGBToColor(22, 26, 40);

  if IsActive then
  begin
    if CurrentTheme = tmLight then
    begin
      PillBg     := NAV_LIGHT_ACTIVE;
      PillBorder := RGBToColor(180, 180, 180);
    end
    else
    begin
      PillBg     := NAV_COLOR_ACTIVE;
      PillBorder := RGBToColor(60, 72, 100);
    end;
  end
  else if IsHovered then
  begin
    if CurrentTheme = tmLight then
    begin
      PillBg     := NAV_LIGHT_HOVER;
      PillBorder := RGBToColor(205, 205, 205);
    end
    else
    begin
      PillBg     := NAV_COLOR_HOVER;
      PillBorder := RGBToColor(42, 50, 72);
    end;
  end
  else
  begin
    PillBg     := SidebarBg;
    PillBorder := SidebarBg;
  end;

  P.Canvas.Brush.Color := SidebarBg;
  P.Canvas.Brush.Style := bsSolid;
  P.Canvas.FillRect(P.ClientRect);

  if IsActive or IsHovered then
  begin
    PadX    := IfThen(FForm.FNavCollapsed, 5, 6);
    PadY    := 5;
    CornerR := 8;
    PillRect := Rect(PadX, PadY, P.ClientWidth - PadX, P.ClientHeight - PadY);
    P.Canvas.Brush.Color := PillBg;
    P.Canvas.Pen.Color   := PillBorder;
    P.Canvas.Pen.Width   := 1;
    P.Canvas.RoundRect(PillRect.Left, PillRect.Top, PillRect.Right, PillRect.Bottom, CornerR * 2, CornerR * 2);
  end;
end;

procedure TSidebarNavHelper.ApplyNavCollapsed;
var
  NavW: Integer;
begin
  NavW := IfThen(FForm.FNavCollapsed, NAV_W_COLLAPSED, NAV_W_EXPANDED);
  FForm.FNavAnimCurrent := NavW * 10;
  ApplyNavWidth(NavW);

  if FForm.FNavCollapsed then
    FForm.FNavToggleBtn.Caption := '»'
  else
    FForm.FNavToggleBtn.Caption := '«';
end;

procedure TSidebarNavHelper.NavToggleClick(Sender: TObject);
var
  UIStateFile: string;
  SL: TStringList;
begin
  FForm.FNavCollapsed  := not FForm.FNavCollapsed;
  FForm.FNavAnimTarget := IfThen(FForm.FNavCollapsed, NAV_W_COLLAPSED, NAV_W_EXPANDED);
  FForm.FNavAnimTimer.Enabled := True;

  // Persist state for next session
  UIStateFile := IncludeTrailingPathDelimiter(TConfigManager.GetGoverlayFolder) + 'ui_state';
  SL := TStringList.Create;
  try
    SL.Add(IfThen(FForm.FNavCollapsed, '1', '0'));
    SL.Add(IfThen(FForm.FCubeAutoLaunch, '1', '0'));
    SL.SaveToFile(UIStateFile);
  finally
    SL.Free;
  end;
end;

procedure TSidebarNavHelper.NavAnimTick(Sender: TObject);
const
  EASE = 0.22; // fraction of remaining distance per tick (ease-out)
var
  PrevW, NextW: Integer;
begin
  PrevW := FForm.FNavAnimCurrent div 10;

  // Ease-out: move a fraction of remaining distance each tick
  FForm.FNavAnimCurrent := FForm.FNavAnimCurrent +
    Round((FForm.FNavAnimTarget * 10 - FForm.FNavAnimCurrent) * EASE);

  NextW := FForm.FNavAnimCurrent div 10;

  // Snap to target when close enough
  if Abs(NextW - FForm.FNavAnimTarget) <= 1 then
  begin
    FForm.FNavAnimCurrent := FForm.FNavAnimTarget * 10;
    FForm.FNavAnimTimer.Enabled := False;
    ApplyNavCollapsed;  // final state: show/hide labels etc.
    Exit;
  end;

  if NextW <> PrevW then
  begin
    DbgLog(Format('NavAnimTick: width %d -> %d', [PrevW, NextW]));
    ApplyNavWidth(NextW);
  end;
end;

procedure TSidebarNavHelper.ApplyNavWidth(AWidth: Integer);
var
  i, PanelLeft, ContentW: Integer;
  ShowLabels: Boolean;
begin
  DbgLog(Format('ApplyNavWidth(%d)', [AWidth]));
  PanelLeft  := AWidth;
  ShowLabels := AWidth > (NAV_W_COLLAPSED + NAV_W_EXPANDED) div 2;

  FForm.goverlayPaintBox.Width := AWidth;
  FForm.goverlayPanel.Left     := PanelLeft;
  FForm.goverlayPanel.Width    := Max(1, FForm.ClientWidth - PanelLeft);

  for i := 0 to High(FForm.FNavItems) do
  begin
    FForm.FNavItems[i].Width   := Max(1, AWidth - 1);
    FForm.FNavIndicators[i].Visible := (i = FForm.FNavActive) and ShowLabels;
    FForm.FNavIndicators[i].SetBounds(8, 16, 3, NAV_ITEM_H - 32);
    FForm.FNavIcons[i].Left    := IfThen(ShowLabels, 18, (AWidth - NAV_ICON_SIZE) div 2);
    // In collapsed+game mode the button sits below the icon, so shift icon up
    FForm.FNavIcons[i].Top     := IfThen(ShowLabels or (FForm.FActiveGameName = ''),
                              (NAV_ITEM_H - NAV_ICON_SIZE) div 2, 8);
    if Assigned(FForm.FNavImgIcons[i]) then
    begin
      FForm.FNavImgIcons[i].Left   := IfThen(ShowLabels, 18, (AWidth - 32) div 2);
      FForm.FNavImgIcons[i].Top    := IfThen(ShowLabels or (FForm.FActiveGameName = ''),
                                       (NAV_ITEM_H - 32) div 2, 4);
      FForm.FNavImgIcons[i].Width  := 32;
      FForm.FNavImgIcons[i].Height := 32;
    end;
    FForm.FNavLabels[i].Left    := 54;
    FForm.FNavLabels[i].Width   := 104;
    FForm.FNavLabels[i].Visible := ShowLabels;
  end;

  // Show/hide the Games↔Tools separator section

  UpdateNavToolToggleVisibility(ShowLabels);

  FForm.FNavToggleBtn.Left := IfThen(ShowLabels, AWidth - 28, AWidth - 26);
  FForm.FNavToggleBtn.Top  := IfThen(ShowLabels, 68, 56);

  FForm.goverlayimage.Visible  := ShowLabels;
  FForm.goverlayimage.Left     := 10;
  FForm.goverlayimage.Width    := Max(1, AWidth - 20);
  FForm.FNavSmallIcon.Visible  := not ShowLabels;
  FForm.FNavSmallIcon.Left     := (AWidth - 40) div 2;

  // dependenciesLabel and dependencieSpeedButton are permanently hidden;
  // dependency status is shown in the settings menu instead.

  // Reflow all content tabs whenever the sidebar width changes
  ContentW := Max(1, FForm.ClientWidth - AWidth);
  FForm.ReflowPresetTab(ContentW);
  FForm.ReflowVisualTab(ContentW, FForm.ClientHeight);
  FForm.ReflowPerformanceTab(ContentW, FForm.ClientHeight);
  FForm.ReflowMetricsTab(ContentW);
  FForm.ReflowExtrasTab(ContentW);
  FForm.ReflowOptiScalerTabNew(ContentW);
  FForm.ReflowVkBasaltTab(ContentW);
  FForm.ReflowVkSumiTab(ContentW);
  if Assigned(FForm.FMangoHudNextUi) then
    FForm.FMangoHudNextUi.Reflow(ContentW, FForm.ClientHeight);
  if FForm.FGamesLoaded then
    FForm.ReflowGamesGrid;

  if Assigned(FForm.FFADock) and FForm.FFADock.Visible then
    FForm.FFADock.BringToFront;
  if Assigned(FForm.FGameProfilePill) then
  begin
    FForm.FGameProfilePill.Reposition;
    if FForm.FGameProfilePill.Visible then
      FForm.FGameProfilePill.BringToFront;
  end;
  FForm.UpdateMangoHudEnginePillUI;

  // Repaint sidebar so the thumbnail scales with the nav width
  FForm.goverlayPaintBox.Invalidate;
end;

end.
