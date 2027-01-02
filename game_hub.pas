unit game_hub;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  Buttons, LCLType, LCLIntf, Clipbrd, IniFiles, FileUtil, StrUtils, Math, Types,
  IntfGraphics, LazCanvas, FPImage, FPCanvas, ExtInterpolation, GraphType, process,
  themeunit, configmanager, configkeys, constants, apputils, overlay_utils,
  overlay_config, goverlay_strings, toggle_switch, overlayunit;

type
  THubToolKey = (
    htkMangoHud,
    htkUpscaler,
    htkFrameGen,
    htkVkNemu,
    htkPostProc,
    htkVkSumi,
    htkTweaks
  );

  THubRowUI = record
    ToolKey: THubToolKey;
    SectionIdx: Integer;
    RowPanel: TPanel;
    IconBox: TPanel;
    IconImg: TImage;
    TitleLbl: TLabel;
    BadgePanel: TPanel;
    BadgeLbl: TLabel;
    SummaryLbl: TLabel;
    Toggle: TToggleSwitch;
    ChevronLbl: TLabel;
    VisibleInHub: Boolean;
  end;

  TGameHubHelper = class;

  THeroDownloadThread = class(TThread)
  private
    FHelper: TGameHubHelper;
    FForm: Tgoverlayform;
    FAppId: string;
    FGameName: string;
    FRemoteUrl: string;
    FCachePath: string;
    FGen: PtrInt;
    FSuccess: Boolean;
    procedure DoFinish;
  protected
    procedure Execute; override;
  public
    constructor Create(AHelper: TGameHubHelper; AForm: Tgoverlayform;
      const AAppId, AGameName, ARemoteUrl, ACachePath: string; AGen: PtrInt);
  end;

  TGameHubHelper = class
  private
    FForm: Tgoverlayform;
    FHubScrollBox: TScrollBox;
    FHubContainer: TPanel;

    // Hero banner
    FHeroPaintBox: TPaintBox;
    FHeroBmp: TBitmap;
    FHeroCompositedBmp: TBitmap;
    FHeroCompW, FHeroCompH: Integer;
    FHeroCompTheme: TThemeMode;
    FCoverBmp: TBitmap;
    FBackBtn: TBitBtn;
    FSourcePillPanel: TPanel;
    FSourcePillLbl: TLabel;
    FHeroTitleLbl: TLabel;
    FStatusBadgePanel: TPanel;
    FStatusDotLbl: TLabel;
    FStatusTextLbl: TLabel;
    FHeroSubtitleLbl: TLabel;
    FHeroPrimaryBtn: TBitBtn;
    FHeroCloneBtn: TBitBtn;
    FHeroRevertBtn: TBitBtn;

    // Body columns
    FBodyPanel: TPanel;
    FLeftColPanel: TPanel;
    FRightColPanel: TPanel;
    FRightDivider: TPanel;
    FListHeadingLbl: TLabel;
    FListHintLbl: TLabel;
    FSectionLabels: array[0..3] of TLabel;
    FRows: array[0..6] of THubRowUI;

    // Right sidebar elements
    FSideOriginHdr, FSideOriginVal: TLabel;
    FSideFolderHdr, FSideFolderVal: TLabel;
    FSideOpenFolderBtn: TBitBtn;
    FSidePrefixHdr: TLabel;
    FSideOpenPrefixBtn: TBitBtn;
    FSideModsHdr, FSideModsVal: TLabel;
    FSideUninstallBtn: TBitBtn;
    FSideFoldersHdr: TLabel;
    FSideOpenConfigBtn: TBitBtn;
    FSideOpenLogBtn: TBitBtn;
    FSideExtraHdr, FSideExtraVal: TLabel;

    // State
    FIsGlobalMode: Boolean;
    FUpdatingToggles: Boolean;
    FInReflow: Boolean;
    FLastHubClientW: Integer;
    FHeroLoadGen: PtrInt;
    FActiveThread: THeroDownloadThread;

    procedure SyncContainerScrollPos;

    function  GetHubBgColor: TColor;
    function  GetCardBgColor: TColor;
    function  GetCardHoverBgColor: TColor;
    function  GetBorderColor: TColor;
    function  GetTextColor: TColor;
    function  GetMutedTextColor: TColor;
    function  GetAccentColor: TColor;
    procedure SetQtStyle(ACtrl: TWinControl; const AStyle: string);
    procedure ApplyRowCardStyle(Idx: Integer; AHovered: Boolean);

    function  GetHeroCacheDir: string;
    function  FindLocalSteamHero(const AAppId: string): string;
    function  CreateBlurredCoverHero(ASrcCover: TBitmap): TBitmap;
    function  LoadBitmapFromFile(const AFilePath: string): TBitmap;
    procedure InvalidateHeroComposite;
    procedure RebuildHeroComposite(W, H: Integer);
    procedure StartHeroLoadForGame(const AAppId, AGameName, AGamePath: string; ACover: TBitmap);
    procedure HeroDownloadFinished(const ACachePath: string; AGen: PtrInt; ASuccess: Boolean);
    procedure HeroPaintBoxPaint(Sender: TObject);
    procedure LoadCoverFromCard(ACard: TPanel);
    procedure LoadGlobalArtwork;

    function  ReadActiveGameSourceText: string;
    function  ResolvePrefixPath: string;
    function  FindInstalledModDlls(const AGamePath: string): string;
    function  CountCustomizedGames: Integer;
    function  GetBgmodConfPath: string;
    function  ReadToolFlag(AKey: THubToolKey): Boolean;
    procedure ReadToolSummary(AKey: THubToolKey; AEnabled: Boolean; out ASummary, ABadge: string);
    function  IsToolModuleVisible(AKey: THubToolKey): Boolean;
    procedure WriteToolFlag(AKey: THubToolKey; AEnabled: Boolean);

    procedure BuildHeroUI;
    procedure BuildBodyUI;
    procedure BuildRightSidebarUI;
    procedure LoadRowIcon(AImg: TImage; const AIconName: string);

    procedure BackBtnClick(Sender: TObject);
    procedure ApplyClick(Sender: TObject);
    procedure OpenConfigFolderClick(Sender: TObject);
    procedure OpenLogFolderClick(Sender: TObject);
    procedure CloneGlobalClick(Sender: TObject);
    procedure RevertGlobalClick(Sender: TObject);
    procedure OpenFolderClick(Sender: TObject);
    procedure OpenPrefixClick(Sender: TObject);
    procedure UninstallModsClick(Sender: TObject);
    procedure RowToggleChange(Sender: TObject);
    procedure RowBodyClick(Sender: TObject);
    procedure RowMouseEnter(Sender: TObject);
    procedure RowMouseLeave(Sender: TObject);
    procedure HubScrollBoxResize(Sender: TObject);
    procedure NavigateToTool(AKey: THubToolKey);
    procedure TriggerHubEntranceAnimation;
  public
    constructor Create(AForm: Tgoverlayform);
    destructor Destroy; override;

    procedure InitHub;
    procedure ShowGameHub(ACard: TPanel);
    procedure ShowGlobalHub;
    procedure HideHub;
    function  IsHubVisible: Boolean;
    procedure RefreshHub;
    procedure ReflowLayout;
    procedure ApplyTheme;

    property HubScrollBox: TScrollBox read FHubScrollBox;
  end;

implementation

uses
  {$IFDEF LCLqt6}
  qt6, qtwidgets,
  {$ENDIF}
  games_tab, game_discovery;

const
  HUB_PRIMARY_APPLY_QSS =
    'QPushButton, QToolButton { background-color: rgb(32,120,180); color: white; border: 1px solid rgb(48,190,240); border-radius: 8px; padding: 4px 14px; font-weight: bold; }' +
    'QPushButton:hover, QToolButton:hover { background-color: rgb(43,148,220); border-color: rgb(85,215,255); }' +
    'QPushButton:pressed, QToolButton:pressed { background-color: rgb(24,95,155); border-color: rgb(32,120,180); }';

  HUB_HERO_H = 200;
  HUB_RIGHT_W = 248;
  HUB_STACK_BREAKPOINT = 780;
  HUB_PAD_X = 24;
  HUB_ROW_H = 66;

{ THeroDownloadThread }

constructor THeroDownloadThread.Create(AHelper: TGameHubHelper;
  AForm: Tgoverlayform; const AAppId, AGameName, ARemoteUrl, ACachePath: string;
  AGen: PtrInt);
begin
  inherited Create(True);
  FreeOnTerminate := False;
  FHelper := AHelper;
  FForm := AForm;
  FAppId := AAppId;
  FGameName := AGameName;
  FRemoteUrl := ARemoteUrl;
  FCachePath := ACachePath;
  FGen := AGen;
  FSuccess := False;
  Start;
end;

procedure THeroDownloadThread.Execute;
var
  Urls: TStringList;
  EffectiveAppId: string;
  i: Integer;
  TmpFile, OutStr: string;
  Info: TSearchRec;
begin
  if (GetEnvironmentVariable('GOVERLAY_TEST') = '1') or (FCachePath = '') then
    Exit;

  Urls := TStringList.Create;
  try
    if FRemoteUrl <> '' then
      Urls.Add(FRemoteUrl);

    EffectiveAppId := FAppId;
    if (EffectiveAppId = '') and (FGameName <> '') and Assigned(FForm) and (not Terminated) then
      FForm.SearchSteamStoreGame(FGameName, EffectiveAppId);

    if EffectiveAppId <> '' then
    begin
      Urls.Add('https://shared.akamai.steamstatic.com/store_item_assets/steam/apps/' + EffectiveAppId + '/library_hero.jpg');
      Urls.Add('https://cdn.cloudflare.steamstatic.com/steam/apps/' + EffectiveAppId + '/library_hero.jpg');
    end;

    if Urls.Count = 0 then Exit;

    ForceDirectories(ExtractFilePath(FCachePath));
    TmpFile := FCachePath + '.tmp';

    for i := 0 to Urls.Count - 1 do
    begin
      if Terminated then Exit;
      if FileExists(TmpFile) then DeleteFile(TmpFile);
      OutStr := '';
      if RunCommand('curl', ['-fsSL', '--max-time', '8', '-o', TmpFile, Urls[i]], OutStr) and
         FileExists(TmpFile) then
      begin
        if FindFirst(TmpFile, faAnyFile, Info) = 0 then
        begin
          try
            if Info.Size > 2048 then
            begin
              if FileExists(FCachePath) then DeleteFile(FCachePath);
              if RenameFile(TmpFile, FCachePath) then
              begin
                FSuccess := True;
                Break;
              end;
            end;
          finally
            FindClose(Info);
          end;
        end;
      end;
      if FileExists(TmpFile) then DeleteFile(TmpFile);
    end;
  finally
    Urls.Free;
  end;

  if not Terminated then
    Synchronize(@DoFinish);
end;

procedure THeroDownloadThread.DoFinish;
begin
  if Assigned(FHelper) then
    FHelper.HeroDownloadFinished(FCachePath, FGen, FSuccess);
end;

{ TGameHubHelper }

constructor TGameHubHelper.Create(AForm: Tgoverlayform);
begin
  inherited Create;
  FForm := AForm;
  FHeroLoadGen := 0;
  FActiveThread := nil;
  FHeroCompositedBmp := nil;
  FHeroCompW := 0;
  FHeroCompH := 0;
  FHeroCompTheme := tmDark;
  FIsGlobalMode := False;
  FUpdatingToggles := False;
  FInReflow := False;
  FLastHubClientW := 0;
end;

destructor TGameHubHelper.Destroy;
begin
  Inc(FHeroLoadGen);
  if Assigned(FActiveThread) then
  begin
    FActiveThread.Terminate;
    FActiveThread.WaitFor;
    FreeAndNil(FActiveThread);
  end;
  FreeAndNil(FHeroCompositedBmp);
  FreeAndNil(FHeroBmp);
  FreeAndNil(FCoverBmp);
  inherited Destroy;
end;

procedure TGameHubHelper.SetQtStyle(ACtrl: TWinControl; const AStyle: string);
{$IFDEF LCLqt6}
var
  SS: WideString;
begin
  if not Assigned(ACtrl) then Exit;
  ACtrl.HandleNeeded;
  SS := UTF8Decode(AStyle);
  QWidget_setStyleSheet(TQtWidget(ACtrl.Handle).Widget, @SS);
end;
{$ELSE}
begin
end;
{$ENDIF}

function TGameHubHelper.GetHubBgColor: TColor;
begin
  if CurrentTheme = tmLight then
    Result := RGBToColor(245, 246, 250)
  else
    Result := RGBToColor(22, 26, 40);
end;

function TGameHubHelper.GetCardBgColor: TColor;
begin
  if CurrentTheme = tmLight then
    Result := RGBToColor(255, 255, 255)
  else
    Result := RGBToColor(30, 35, 52);
end;

function TGameHubHelper.GetCardHoverBgColor: TColor;
begin
  if CurrentTheme = tmLight then
    Result := RGBToColor(237, 241, 250)
  else
    Result := RGBToColor(40, 47, 68);
end;

function TGameHubHelper.GetBorderColor: TColor;
begin
  if CurrentTheme = tmLight then
    Result := RGBToColor(214, 218, 228)
  else
    Result := RGBToColor(52, 60, 84);
end;

function TGameHubHelper.GetTextColor: TColor;
begin
  if CurrentTheme = tmLight then
    Result := RGBToColor(24, 28, 38)
  else
    Result := RGBToColor(238, 241, 248);
end;

function TGameHubHelper.GetMutedTextColor: TColor;
begin
  if CurrentTheme = tmLight then
    Result := RGBToColor(96, 104, 122)
  else
    Result := RGBToColor(156, 166, 190);
end;

function TGameHubHelper.GetAccentColor: TColor;
begin
  if CurrentTheme = tmLight then
    Result := RGBToColor(37, 99, 235)
  else
    Result := RGBToColor(79, 148, 255);
end;

procedure TGameHubHelper.ApplyRowCardStyle(Idx: Integer; AHovered: Boolean);
var
  BgCol, BrdCol: TColor;
  BgStr, BrdStr: string;
begin
  if (Idx < 0) or (Idx > High(FRows)) or (not Assigned(FRows[Idx].RowPanel)) then Exit;
  if AHovered then
  begin
    BgCol := GetCardHoverBgColor;
    BrdCol := GetAccentColor;
  end
  else
  begin
    BgCol := GetCardBgColor;
    BrdCol := GetBorderColor;
  end;
  BgStr := Format('rgb(%d,%d,%d)', [Red(BgCol), Green(BgCol), Blue(BgCol)]);
  BrdStr := Format('rgb(%d,%d,%d)', [Red(BrdCol), Green(BrdCol), Blue(BrdCol)]);
  FRows[Idx].RowPanel.Color := BgCol;
  SetQtStyle(FRows[Idx].RowPanel,
    'QFrame { background-color: ' + BgStr + '; border: 1px solid ' + BrdStr + '; border-radius: 10px; }' +
    'QLabel { border: none; background: transparent; }');
  if Assigned(FRows[Idx].Toggle) then
  begin
    SetQtStyle(FRows[Idx].Toggle, 'QFrame, QWidget { border: none; background: transparent; border-radius: 0px; }');
    FRows[Idx].Toggle.Invalidate;
  end;
end;

function TGameHubHelper.GetHeroCacheDir: string;
begin
  Result := IncludeTrailingPathDelimiter(TConfigManager.GetGoverlayFolder) + 'cache/heroes/';
end;

function TGameHubHelper.FindLocalSteamHero(const AAppId: string): string;
var
  HomeDir: string;
  Candidates: array[0..5] of string;
  i: Integer;
begin
  Result := '';
  if AAppId = '' then Exit;
  HomeDir := IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME'));
  Candidates[0] := HomeDir + '.local/share/Steam/appcache/librarycache/' + AAppId + '_library_hero.jpg';
  Candidates[1] := HomeDir + '.local/share/Steam/appcache/librarycache/' + AAppId + '/library_hero.jpg';
  Candidates[2] := HomeDir + '.steam/steam/appcache/librarycache/' + AAppId + '_library_hero.jpg';
  Candidates[3] := HomeDir + '.steam/steam/appcache/librarycache/' + AAppId + '/library_hero.jpg';
  Candidates[4] := HomeDir + '.var/app/com.valvesoftware.Steam/.local/share/Steam/appcache/librarycache/' + AAppId + '_library_hero.jpg';
  Candidates[5] := HomeDir + '.var/app/com.valvesoftware.Steam/.local/share/Steam/appcache/librarycache/' + AAppId + '/library_hero.jpg';

  for i := 0 to High(Candidates) do
    if FileExists(Candidates[i]) then
      Exit(Candidates[i]);
end;

function TGameHubHelper.LoadBitmapFromFile(const AFilePath: string): TBitmap;
var
  Pic: TPicture;
begin
  Result := nil;
  if (AFilePath = '') or (not FileExists(AFilePath)) then Exit;
  Pic := TPicture.Create;
  try
    try
      if not LoadPictureByMagic(Pic, AFilePath) then
        Pic.LoadFromFile(AFilePath);
      if Assigned(Pic.Graphic) and (Pic.Graphic.Width > 0) and (Pic.Graphic.Height > 0) then
      begin
        Result := TBitmap.Create;
        Result.SetSize(Pic.Graphic.Width, Pic.Graphic.Height);
        Result.Canvas.Draw(0, 0, Pic.Graphic);
      end;
    except
      FreeAndNil(Result);
    end;
  finally
    Pic.Free;
  end;
end;

function TGameHubHelper.CreateBlurredCoverHero(ASrcCover: TBitmap): TBitmap;
const
  BW = 160;
  BH = 90;
  RADIUS = 4;
var
  Small: TBitmap;
  Intf, IntfOut: TLazIntfImage;
  SrcRect: TRect;
  SrcRatio, DstRatio: Double;
  CropW, CropH, x, y, dx, pass, RSum, GSum, BSum, Cnt: Integer;
  Col: TFPColor;
begin
  Result := nil;
  if (ASrcCover = nil) or (ASrcCover.Width <= 0) or (ASrcCover.Height <= 0) then Exit;

  Small := TBitmap.Create;
  try
    Small.SetSize(BW, BH);
    Small.PixelFormat := pf32bit;
    SrcRatio := ASrcCover.Width / ASrcCover.Height;
    DstRatio := BW / BH;
    if SrcRatio < DstRatio then
    begin
      CropW := ASrcCover.Width;
      CropH := Max(1, Round(ASrcCover.Width / DstRatio));
    end
    else
    begin
      CropH := ASrcCover.Height;
      CropW := Max(1, Round(ASrcCover.Height * DstRatio));
    end;
    SrcRect := Bounds(
      (ASrcCover.Width - CropW) div 2,
      (ASrcCover.Height - CropH) div 3,
      CropW, CropH);
    Small.Canvas.CopyRect(Rect(0, 0, BW, BH), ASrcCover.Canvas, SrcRect);

    // Fast 2-pass separable box blur on 160x90 buffer
    Intf := Small.CreateIntfImage;
    IntfOut := TLazIntfImage.Create(BW, BH, [riqfRGB]);
    try
      for pass := 0 to 1 do
      begin
        for y := 0 to BH - 1 do
          for x := 0 to BW - 1 do
          begin
            RSum := 0; GSum := 0; BSum := 0; Cnt := 0;
            for dx := -RADIUS to RADIUS do
              if (x + dx >= 0) and (x + dx < BW) then
              begin
                Col := Intf.Colors[x + dx, y];
                RSum := RSum + Col.Red;
                GSum := GSum + Col.Green;
                BSum := BSum + Col.Blue;
                Inc(Cnt);
              end;
            Col.Red := RSum div Cnt;
            Col.Green := GSum div Cnt;
            Col.Blue := BSum div Cnt;
            Col.Alpha := $FFFF;
            IntfOut.Colors[x, y] := Col;
          end;
        for x := 0 to BW - 1 do
          for y := 0 to BH - 1 do
          begin
            RSum := 0; GSum := 0; BSum := 0; Cnt := 0;
            for dx := -RADIUS to RADIUS do
              if (y + dx >= 0) and (y + dx < BH) then
              begin
                Col := IntfOut.Colors[x, y + dx];
                RSum := RSum + Col.Red;
                GSum := GSum + Col.Green;
                BSum := BSum + Col.Blue;
                Inc(Cnt);
              end;
            Col.Red := RSum div Cnt;
            Col.Green := GSum div Cnt;
            Col.Blue := BSum div Cnt;
            Col.Alpha := $FFFF;
            Intf.Colors[x, y] := Col;
          end;
      end;
      Small.LoadFromIntfImage(Intf);
    finally
      IntfOut.Free;
      Intf.Free;
    end;

    Result := Small;
    Small := nil;
  finally
    Small.Free;
  end;
end;

procedure TGameHubHelper.InvalidateHeroComposite;
begin
  FreeAndNil(FHeroCompositedBmp);
  FHeroCompW := 0;
  FHeroCompH := 0;
end;

procedure TGameHubHelper.RebuildHeroComposite(W, H: Integer);
const
  FADE_BOTTOM_H = 68;
  SCRIM_R = 14;
  SCRIM_G = 17;
  SCRIM_B = 28;
var
  Bmp: TBitmap;
  Intf: TLazIntfImage;
  SrcRatio, DstRatio, T, AlphaH, AlphaV, Alpha, InvA: Double;
  CropW, CropH, x, y: Integer;
  SrcR: TRect;
  BgCol: TColor;
  BgR, BgG, BgB, TargetR, TargetG, TargetB: Integer;
  Col: TFPColor;
  RowAlphaH: array of Double;
begin
  InvalidateHeroComposite;
  if (W <= 0) or (H <= 0) then Exit;

  Bmp := TBitmap.Create;
  Bmp.SetSize(W, H);
  Bmp.PixelFormat := pf32bit;

  if FIsGlobalMode then
    Bmp.Canvas.Brush.Color := RGBToColor(18, 28, 52)
  else
    Bmp.Canvas.Brush.Color := RGBToColor(28, 18, 24);
  Bmp.Canvas.FillRect(Rect(0, 0, W, H));

  if Assigned(FHeroBmp) and (FHeroBmp.Width > 0) and (FHeroBmp.Height > 0) then
  begin
    SrcRatio := FHeroBmp.Width / FHeroBmp.Height;
    DstRatio := W / H;
    if SrcRatio > DstRatio then
    begin
      CropH := FHeroBmp.Height;
      CropW := Max(1, Round(FHeroBmp.Height * DstRatio));
    end
    else
    begin
      CropW := FHeroBmp.Width;
      CropH := Max(1, Round(FHeroBmp.Width / DstRatio));
    end;
    SrcR := Bounds((FHeroBmp.Width - CropW) div 2, (FHeroBmp.Height - CropH) div 3, CropW, CropH);
    Bmp.Canvas.CopyRect(Rect(0, 0, W, H), FHeroBmp.Canvas, SrcR);
  end;

  BgCol := GetHubBgColor;
  BgR := Red(BgCol) * 257;
  BgG := Green(BgCol) * 257;
  BgB := Blue(BgCol) * 257;

  // Precompute smooth horizontal scrim alpha per column:
  // 0.92 at x=0 -> 0.68 at 45% -> 0.12 at 100%
  SetLength(RowAlphaH, W);
  for x := 0 to W - 1 do
  begin
    T := x / Max(1, W - 1);
    if T <= 0.45 then
      AlphaH := 0.92 - (T / 0.45) * 0.24
    else
      AlphaH := 0.68 - ((T - 0.45) / 0.55) * 0.56;
    RowAlphaH[x] := AlphaH;
  end;

  Intf := Bmp.CreateIntfImage;
  try
    for y := 0 to H - 1 do
    begin
      if y >= H - FADE_BOTTOM_H then
      begin
        AlphaV := (y - (H - FADE_BOTTOM_H)) / Max(1, FADE_BOTTOM_H - 1);
        AlphaV := AlphaV * AlphaV; // gentle ease-in into bottom bg
      end
      else
        AlphaV := 0.0;

      for x := 0 to W - 1 do
      begin
        Col := Intf.Colors[x, y];
        AlphaH := RowAlphaH[x];
        // Blend dark horizontal scrim first
        InvA := 1.0 - AlphaH;
        Col.Red   := Round(Col.Red   * InvA + (SCRIM_R * 257) * AlphaH);
        Col.Green := Round(Col.Green * InvA + (SCRIM_G * 257) * AlphaH);
        Col.Blue  := Round(Col.Blue  * InvA + (SCRIM_B * 257) * AlphaH);
        // Then blend bottom fade into Hub background color
        if AlphaV > 0.0 then
        begin
          Alpha := AlphaV;
          InvA := 1.0 - Alpha;
          TargetR := BgR; TargetG := BgG; TargetB := BgB;
          Col.Red   := Round(Col.Red   * InvA + TargetR * Alpha);
          Col.Green := Round(Col.Green * InvA + TargetG * Alpha);
          Col.Blue  := Round(Col.Blue  * InvA + TargetB * Alpha);
        end;
        Col.Alpha := $FFFF;
        Intf.Colors[x, y] := Col;
      end;
    end;
    Bmp.LoadFromIntfImage(Intf);
  finally
    Intf.Free;
  end;

  FHeroCompositedBmp := Bmp;
  FHeroCompW := W;
  FHeroCompH := H;
  FHeroCompTheme := CurrentTheme;
end;

procedure TGameHubHelper.StartHeroLoadForGame(const AAppId, AGameName, AGamePath: string; ACover: TBitmap);
var
  LocalPath, RemoteUrl, CachePath, CacheKey: string;
begin
  Inc(FHeroLoadGen);
  if Assigned(FActiveThread) then
  begin
    FActiveThread.Terminate;
    FActiveThread.WaitFor;
    FreeAndNil(FActiveThread);
  end;

  FreeAndNil(FHeroBmp);
  InvalidateHeroComposite;

  RemoteUrl := '';
  if AAppId <> '' then
  begin
    LocalPath := FindLocalSteamHero(AAppId);
    if LocalPath <> '' then
    begin
      FHeroBmp := LoadBitmapFromFile(LocalPath);
      if Assigned(FHeroBmp) then
      begin
        if Assigned(FHeroPaintBox) then FHeroPaintBox.Invalidate;
        Exit;
      end;
    end;

    CachePath := GetHeroCacheDir + AAppId + '.jpg';
    if FileExists(CachePath) then
    begin
      FHeroBmp := LoadBitmapFromFile(CachePath);
      if Assigned(FHeroBmp) then
      begin
        if Assigned(FHeroPaintBox) then FHeroPaintBox.Invalidate;
        Exit;
      end;
    end;
  end
  else if ResolveNonSteamLocalHero(AGameName, AGamePath, GetHeroCacheDir, LocalPath, RemoteUrl, FForm.FActiveGameAppId) then
  begin
    FHeroBmp := LoadBitmapFromFile(LocalPath);
    if Assigned(FHeroBmp) then
    begin
      if Assigned(FHeroPaintBox) then FHeroPaintBox.Invalidate;
      Exit;
    end;
  end;

  FHeroBmp := CreateBlurredCoverHero(ACover);
  if Assigned(FHeroPaintBox) then FHeroPaintBox.Invalidate;

  if GetEnvironmentVariable('GOVERLAY_TEST') = '1' then
    Exit;

  if AAppId <> '' then
    CacheKey := AAppId
  else
    CacheKey := SanitizeFileName(AGameName);

  if (CacheKey <> '') and ((AAppId <> '') or (RemoteUrl <> '') or (AGameName <> '')) then
    FActiveThread := THeroDownloadThread.Create(
      Self, FForm, AAppId, AGameName, RemoteUrl,
      GetHeroCacheDir + CacheKey + '.jpg', FHeroLoadGen);
end;

procedure TGameHubHelper.HeroDownloadFinished(const ACachePath: string; AGen: PtrInt; ASuccess: Boolean);
var
  NewBmp: TBitmap;
begin
  if (AGen <> FHeroLoadGen) or (not ASuccess) or (not IsHubVisible) then
    Exit;
  NewBmp := LoadBitmapFromFile(ACachePath);
  if Assigned(NewBmp) then
  begin
    FreeAndNil(FHeroBmp);
    FHeroBmp := NewBmp;
    InvalidateHeroComposite;
    if Assigned(FHeroPaintBox) then
      FHeroPaintBox.Invalidate;
  end;
end;

procedure TGameHubHelper.LoadCoverFromCard(ACard: TPanel);
var
  i: Integer;
  Img: TImage;
begin
  FreeAndNil(FCoverBmp);
  if Assigned(ACard) then
  begin
    for i := 0 to ACard.ControlCount - 1 do
      if ACard.Controls[i] is TImage then
      begin
        Img := TImage(ACard.Controls[i]);
        if Assigned(Img.Picture.Graphic) and (Img.Picture.Graphic.Width > 0) then
        begin
          FCoverBmp := TBitmap.Create;
          FCoverBmp.SetSize(Img.Picture.Graphic.Width, Img.Picture.Graphic.Height);
          FCoverBmp.Canvas.Draw(0, 0, Img.Picture.Graphic);
          Exit;
        end;
      end;
  end;

  if Assigned(FForm.FGameThumbBmp) and (FForm.FGameThumbBmp.Width > 0) then
  begin
    FCoverBmp := TBitmap.Create;
    FCoverBmp.SetSize(FForm.FGameThumbBmp.Width, FForm.FGameThumbBmp.Height);
    FCoverBmp.Canvas.Draw(0, 0, FForm.FGameThumbBmp);
  end;
end;

procedure TGameHubHelper.LoadGlobalArtwork;
var
  BaseDir: string;
begin
  Inc(FHeroLoadGen);
  if Assigned(FActiveThread) then
  begin
    FActiveThread.Terminate;
    FActiveThread.WaitFor;
    FreeAndNil(FActiveThread);
  end;

  BaseDir := FForm.GetAppBaseDir;
  FreeAndNil(FHeroBmp);
  FreeAndNil(FCoverBmp);
  InvalidateHeroComposite;
  FHeroBmp := LoadBitmapFromFile(BaseDir + 'data/steam_grid/hero.png');
  FCoverBmp := LoadBitmapFromFile(BaseDir + 'data/steam_grid/cover.png');
  if not Assigned(FCoverBmp) then
    FCoverBmp := LoadBitmapFromFile(BaseDir + 'data/goverlay_logo.png');
  if Assigned(FHeroPaintBox) then
    FHeroPaintBox.Invalidate;
end;

procedure TGameHubHelper.HeroPaintBoxPaint(Sender: TObject);
var
  C: TCanvas;
  W, H: Integer;
begin
  C := FHeroPaintBox.Canvas;
  W := FHeroPaintBox.Width;
  H := FHeroPaintBox.Height;
  if (W <= 0) or (H <= 0) then Exit;

  if (not Assigned(FHeroCompositedBmp)) or
     (FHeroCompW <> W) or (FHeroCompH <> H) or (FHeroCompTheme <> CurrentTheme) then
    RebuildHeroComposite(W, H);

  if Assigned(FHeroCompositedBmp) then
    C.Draw(0, 0, FHeroCompositedBmp);
end;

procedure TGameHubHelper.LoadRowIcon(AImg: TImage; const AIconName: string);
var
  P: string;
begin
  if not Assigned(AImg) then Exit;
  P := FForm.GetAppBaseDir + 'assets/icons/' + AIconName;
  if FileExists(P) then
    try AImg.Picture.LoadFromFile(P); except end;
end;

function TGameHubHelper.GetBgmodConfPath: string;
begin
  if FIsGlobalMode or (FForm.FActiveGameName = '') then
    Result := FForm.GetGameConfigDir('') + 'bgmod.conf'
  else if FForm.IsActiveGameUsingCustomProfile then
    Result := FForm.GetGameConfigDir(FForm.FActiveGameName) + 'bgmod.conf'
  else
    Result := FForm.GetGameConfigDir('') + 'bgmod.conf';
end;

function TGameHubHelper.ReadToolFlag(AKey: THubToolKey): Boolean;
var
  Ini: TIniFile;
  Path, DefaultVal, InterpMethod: string;
begin
  Result := False;
  Path := GetBgmodConfPath;

  DefaultVal := '0';

  if not FileExists(Path) then
    Exit(DefaultVal = '1');

  Ini := TIniFile.Create(Path);
  try
    case AKey of
      htkMangoHud: Result := Ini.ReadString('Config', 'GOVERLAY_MANGOHUD', DefaultVal) = '1';
      htkUpscaler: Result := (Ini.ReadString('Config', 'GOVERLAY_OPTISCALER', DefaultVal) = '1') and
                             (Ini.ReadInteger('Config', 'UPSCALER_TYPE', 2) <> 2);
      htkFrameGen:
        begin
          InterpMethod := LowerCase(Trim(Ini.ReadString('Config', 'INTERPOLATION_METHOD', 'none')));
          Result := (Ini.ReadString('Config', 'GOVERLAY_LOSSLESS', '0') = '1') and
                    (InterpMethod <> '') and (InterpMethod <> 'none');
        end;
      htkVkNemu:   Result := Ini.ReadString('Config', 'GOVERLAY_VKNEMU', '0') = '1';
      htkPostProc: Result := (Ini.ReadString('Config', 'GOVERLAY_RESHADE', '0') = '1') or
                             (Ini.ReadString('Config', 'GOVERLAY_VKBASALT', '0') = '1') or
                             (Ini.ReadString('Config', 'GOVERLAY_VKPOST', '0') = '1');
      htkVkSumi:   Result := Ini.ReadString('Config', 'GOVERLAY_VKSUMI', '0') = '1';
      htkTweaks:   Result := Ini.ReadString('Config', 'GOVERLAY_TWEAKS', DefaultVal) = '1';
    end;
  finally
    Ini.Free;
  end;
end;

procedure TGameHubHelper.ReadToolSummary(AKey: THubToolKey; AEnabled: Boolean;
  out ASummary, ABadge: string);
var
  Ini: TIniFile;
  BgPath, CfgDir, Method, DllName, Extra: string;
  UpscalerType, IdleFps, MaxFps, TimeoutVal, DelayVal, R, CommaPos, EnvCount: Integer;
  EnvList: TStringList;
  WakeMode, ProfileName, MangoConfPath, LineStr, FpsStr: string;
  ThemeName, PresetName, OptiIniPath, PrefUpscaler, TomlPath, MultStr: string;
  MultVal: Integer;
  Unfocused, IsAdaptive: Boolean;
  i: Integer;
  FS: TFormatSettings;
begin
  ASummary := rsHubDisabled;
  ABadge := '';
  if not AEnabled then Exit;

  BgPath := GetBgmodConfPath;
  CfgDir := ExtractFilePath(BgPath);
  ASummary := rsHubEnabled;

  try
    case AKey of
      htkMangoHud:
        begin
          if TConfigManager.GetMangoHudEngine(False) = mheNext then
          begin
            ABadge := 'Next';
            ThemeName := '';
            PresetName := '';
            MangoConfPath := TConfigManager.GetMangoHudNextStatePath;
            if FileExists(MangoConfPath) then
            begin
              Ini := TIniFile.Create(MangoConfPath);
              try
                ThemeName  := Trim(Ini.ReadString('Meta', 'ActiveTheme', ''));
                PresetName := Trim(Ini.ReadString('Meta', 'ActivePreset', ''));
              finally
                Ini.Free;
              end;
            end;
            if ThemeName <> '' then
              ASummary := 'Theme: ' + ThemeName + ' • Next'
            else if PresetName <> '' then
            begin
              PresetName := UpperCase(Copy(PresetName, 1, 1)) + Copy(PresetName, 2, Length(PresetName));
              ASummary := 'Preset: ' + PresetName + ' • Next';
            end
            else
              ASummary := 'Engine Next (YAML)';
          end
          else
          begin
            ABadge := 'Classic';
            PresetName := 'Default';
            MangoConfPath := IncludeTrailingPathDelimiter(CfgDir) + 'MangoHud.conf';
            if FileExists(MangoConfPath) then
            begin
              EnvList := TStringList.Create;
              try
                EnvList.LoadFromFile(MangoConfPath);
                for i := 0 to EnvList.Count - 1 do
                begin
                  LineStr := LowerCase(Trim(EnvList[i]));
                  if LineStr = 'fps_only=1' then
                  begin
                    PresetName := 'FPS Only';
                    Break;
                  end
                  else if LineStr = 'legacy_layout=0' then
                    PresetName := 'Horizontal'
                  else if LineStr = 'full' then
                    PresetName := 'Full';
                end;
              finally
                EnvList.Free;
              end;
            end;
            ASummary := 'Preset: ' + PresetName + ' • Classic';
          end;
        end;

      htkVkNemu:
        begin
          IdleFps := 30;
          TimeoutVal := 2;
          DelayVal := 0;
          WakeMode := 'all';
          Unfocused := True;
          if FileExists(BgPath) then
          begin
            Ini := TIniFile.Create(BgPath);
            try
              IdleFps    := Ini.ReadInteger('Config', 'VKNEMU_IDLE_FPS', 30);
              TimeoutVal := Ini.ReadInteger('Config', 'VKNEMU_TIMEOUT', 2);
              DelayVal   := Ini.ReadInteger('Config', 'VKNEMU_DELAY', 0);
              WakeMode   := LowerCase(Trim(Ini.ReadString('Config', 'VKNEMU_INPUT', 'all')));
              Unfocused  := Ini.ReadBool('Config', 'VKNEMU_UNFOCUSED', True);
            finally
              Ini.Free;
            end;
          end;

          MaxFps := 0;
          if TConfigManager.GetMangoHudEngine(False) = mheNext then
          begin
            MangoConfPath := TConfigManager.GetMangoHudNextStatePath;
            if FileExists(MangoConfPath) then
            begin
              Ini := TIniFile.Create(MangoConfPath);
              try
                FS := DefaultFormatSettings;
                FS.DecimalSeparator := '.';
                FpsStr := StringReplace(Trim(Ini.ReadString('Options', 'FpsLimit', '0')), ',', '.', [rfReplaceAll]);
                MaxFps := Max(0, Min(300, Round(StrToFloatDef(FpsStr, 0.0, FS))));
              finally
                Ini.Free;
              end;
            end;
          end
          else
          begin
            MangoConfPath := IncludeTrailingPathDelimiter(CfgDir) + 'MangoHud.conf';
            if FileExists(MangoConfPath) then
            begin
              EnvList := TStringList.Create;
              try
                EnvList.LoadFromFile(MangoConfPath);
                for i := 0 to EnvList.Count - 1 do
                begin
                  LineStr := Trim(EnvList[i]);
                  if Pos('fps_limit=', LowerCase(LineStr)) = 1 then
                  begin
                    FpsStr := Trim(Copy(LineStr, Length('fps_limit=') + 1, Length(LineStr)));
                    CommaPos := Pos(',', FpsStr);
                    if CommaPos > 0 then
                      FpsStr := Trim(Copy(FpsStr, 1, CommaPos - 1));
                    MaxFps := Max(0, Min(300, StrToIntDef(FpsStr, 0)));
                    Break;
                  end;
                end;
              finally
                EnvList.Free;
              end;
            end;
          end;

          R := FForm.GetPrimaryMonitorRefreshHz;
          if (IdleFps = Max(30, Round(R / 2))) and (MaxFps = R) and
             (TimeoutVal = 5) and (DelayVal = 0) and (WakeMode = 'all') and Unfocused then
            ProfileName := 'Gaming'
          else if (IdleFps = Max(30, R - 3)) and (MaxFps = Max(30, R - 3)) and
                  (TimeoutVal = 15) and (DelayVal = 0) and (WakeMode = 'all') and Unfocused then
            ProfileName := 'eSports'
          else if (IdleFps = 20) and (MaxFps = 40) and
                  (TimeoutVal = 3) and (DelayVal = 0) and (WakeMode = 'all') and Unfocused then
            ProfileName := 'Mobile'
          else
            ProfileName := 'Custom';

          ABadge := ProfileName;
          ASummary := Format('Min: %d FPS • Max: %s',
            [IdleFps, IfThen(MaxFps > 0, Format('%d FPS', [MaxFps]), 'Unlimited')]);
        end;

      htkUpscaler:
        begin
          UpscalerType := 0;
          DllName := '';
          if FileExists(BgPath) then
          begin
            Ini := TIniFile.Create(BgPath);
            try
              UpscalerType := Ini.ReadInteger('Config', 'UPSCALER_TYPE', 0);
              DllName := Trim(Ini.ReadString('Config', 'DLL', ''));
              if DllName = '' then
                DllName := Trim(Ini.ReadString('Config', 'PROXY_DLL', ''));
            finally
              Ini.Free;
            end;
          end;

          PrefUpscaler := '';
          OptiIniPath := IncludeTrailingPathDelimiter(CfgDir) + 'OptiScaler.ini';
          if FileExists(OptiIniPath) then
          begin
            Ini := TIniFile.Create(OptiIniPath);
            try
              PrefUpscaler := LowerCase(Trim(Ini.ReadString('Upscalers', 'Dx12Upscaler', '')));
              if PrefUpscaler = '' then
                PrefUpscaler := LowerCase(Trim(Ini.ReadString('Upscalers', 'Dx11Upscaler', '')));
              if PrefUpscaler = '' then
                PrefUpscaler := LowerCase(Trim(Ini.ReadString('Upscalers', 'VulkanUpscaler', '')));
            finally
              Ini.Free;
            end;
          end;
          if PrefUpscaler = 'auto' then PrefUpscaler := 'Auto'
          else if PrefUpscaler = 'xess' then PrefUpscaler := 'XeSS'
          else if PrefUpscaler = 'fsr21' then PrefUpscaler := 'FSR 2.1'
          else if PrefUpscaler = 'fsr22' then PrefUpscaler := 'FSR 2.2'
          else if PrefUpscaler = 'fsr31' then PrefUpscaler := 'FSR 3.1'
          else if PrefUpscaler = 'dlss' then PrefUpscaler := 'DLSS';

          case UpscalerType of
            0: begin ABadge := 'OptiScaler'; ASummary := 'OptiScaler'; end;
            1: begin ABadge := 'DLSS Enabler'; ASummary := 'DLSS Enabler'; end;
            3: begin ABadge := 'HelixSR'; ASummary := 'HelixSR'; end;
            4: begin ABadge := 'DLSS-NR'; ASummary := 'DLSS-NR'; end;
            else begin ABadge := 'Active'; ASummary := 'Upscaler enabled'; end;
          end;
          if (UpscalerType <> 4) and (PrefUpscaler <> '') then
            ASummary := ASummary + ' • ' + PrefUpscaler;
          if DllName <> '' then
            ASummary := ASummary + ' • ' + DllName;
        end;

      htkFrameGen:
        begin
          Method := 'lsfg-vk';
          MultVal := 2;
          if FileExists(BgPath) then
          begin
            Ini := TIniFile.Create(BgPath);
            try
              Method := LowerCase(Trim(Ini.ReadString('Config', 'INTERPOLATION_METHOD', 'lsfg-vk')));
              if Method = 'afmf' then
              begin
                MultVal := Ini.ReadInteger('Config', 'AFMF_MULTIPLIER', 2);
                if not (MultVal in [2, 3, 4]) then
                  MultVal := 2;
              end;
            finally
              Ini.Free;
            end;
          end;

          MultStr := '';
          if Method = 'afmf' then
          begin
            MultStr := IntToStr(MultVal) + 'x';
            ABadge := 'AFMF';
            ASummary := 'AMD Fluid Motion Frames • ' + MultStr;
          end
          else
          begin
            MultVal := 2;
            IsAdaptive := False;
            TomlPath := IncludeTrailingPathDelimiter(CfgDir) + 'conf.toml';
            if not FileExists(TomlPath) then
              TomlPath := IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME')) + '.config/lsfg-vk/conf.toml';
            if FileExists(TomlPath) then
            begin
              EnvList := TStringList.Create;
              try
                EnvList.LoadFromFile(TomlPath);
                for i := 0 to EnvList.Count - 1 do
                begin
                  LineStr := LowerCase(Trim(EnvList[i]));
                  if Pos('mode', LineStr) = 1 then
                  begin
                    if Pos('adaptive', LineStr) > 0 then
                      IsAdaptive := True;
                  end
                  else if Pos('multiplier', LineStr) = 1 then
                  begin
                    CommaPos := Pos('=', LineStr);
                    if CommaPos > 0 then
                      MultVal := Max(1, StrToIntDef(Trim(Copy(LineStr, CommaPos + 1, Length(LineStr))), 2));
                  end;
                end;
              finally
                EnvList.Free;
              end;
            end;
            if IsAdaptive then
              MultStr := 'Adaptive'
            else
              MultStr := Format('%dx', [MultVal]);

            if Method = 'mako' then
            begin
              ABadge := 'MAKO';
              ASummary := 'MAKO Frame Generation • ' + MultStr;
            end
            else
            begin
              ABadge := 'LSFG-VK';
              ASummary := 'Lossless Scaling (LSFG-VK) • ' + MultStr;
            end;
          end;
        end;

      htkPostProc:
        begin
          ABadge := 'ReShade';
          ASummary := 'ReShade post-processing active';
          if FileExists(BgPath) then
          begin
            Ini := TIniFile.Create(BgPath);
            try
              if Ini.ReadString('Config', 'GOVERLAY_VKPOST', '0') = '1' then
              begin
                ABadge := 'vkPost';
                ASummary := 'vkPost shader pipeline active';
              end
              else if Ini.ReadString('Config', 'GOVERLAY_VKBASALT', '0') = '1' then
              begin
                ABadge := 'vkBasalt';
                ASummary := 'vkBasalt Vulkan post-processing active';
              end;
            finally
              Ini.Free;
            end;
          end;
          if (ABadge = 'ReShade') and FileExists(CfgDir + 'ReShadePreset.ini') then
          begin
            Ini := TIniFile.Create(CfgDir + 'ReShadePreset.ini');
            try
              Extra := Trim(Ini.ReadString('', 'Techniques', ''));
              if Extra <> '' then
                ASummary := 'Shaders: ' + Extra;
            finally
              Ini.Free;
            end;
          end;
        end;

      htkVkSumi:
        begin
          ABadge := 'vkSumi';
          ASummary := 'vkSumi color grading layer active';
        end;

      htkTweaks:
        begin
          EnvCount := 0;
          Extra := '';
          if FileExists(BgPath) then
          begin
            Ini := TIniFile.Create(BgPath);
            EnvList := TStringList.Create;
            try
              Ini.ReadSectionValues('Env', EnvList);
              for i := 0 to EnvList.Count - 1 do
              begin
                if Trim(EnvList[i]) = '' then Continue;
                Inc(EnvCount);
                if Extra = '' then
                  Extra := Trim(EnvList[i])
                else if EnvCount <= 2 then
                  Extra := Extra + ', ' + Trim(EnvList[i]);
              end;
            finally
              EnvList.Free;
              Ini.Free;
            end;
          end;
          if EnvCount > 0 then
          begin
            ABadge := Format('%d var(s)', [EnvCount]);
            ASummary := Extra;
          end
          else
          begin
            ABadge := 'Active';
            ASummary := 'Environment & Proton tweaks enabled';
          end;
        end;
    end;
  except
    ASummary := rsHubEnabled;
  end;
end;

function TGameHubHelper.IsToolModuleVisible(AKey: THubToolKey): Boolean;
begin
  case AKey of
    htkMangoHud: Result := TConfigManager.IsModuleEnabled(MODULE_MANGOHUD, True);
    htkUpscaler: Result := TConfigManager.IsModuleEnabled(MODULE_UPSCALERS, True);
    htkFrameGen: Result := TConfigManager.IsModuleEnabled(MODULE_FRAMEGENERATION, True);
    htkVkNemu:   Result := TConfigManager.IsModuleEnabled(MODULE_VKNEMU, True);
    htkPostProc: Result := TConfigManager.IsModuleEnabled(MODULE_RESHADE, True) or
                           TConfigManager.IsModuleEnabled(MODULE_VKBASALT, True) or
                           TConfigManager.IsModuleEnabled(MODULE_POSTPROCESSING, True);
    htkVkSumi:   Result := TConfigManager.IsModuleEnabled(MODULE_VKSUMI, True);
    htkTweaks:   Result := True;
  else
    Result := True;
  end;
end;

procedure TGameHubHelper.WriteToolFlag(AKey: THubToolKey; AEnabled: Boolean);
var
  TargetName, BgPath, GlobalConf, CurMethod: string;
  Ini: TIniFile;
  WasLoading: Boolean;
begin
  if (not FIsGlobalMode) and (FForm.FActiveGameName <> '') then
  begin
    WasLoading := FForm.FLoadingConfig;
    FForm.FLoadingConfig := False;
    try
      if not FForm.IsActiveGameUsingCustomProfile then
      begin
        FForm.EnsureActiveGameProfilePromoted;
        SendNotification('GOverlay', Format(rsHubPromotedNote, [FForm.FActiveGameName]), GetIconFile);
      end;
    finally
      FForm.FLoadingConfig := WasLoading;
    end;
    TargetName := FForm.FActiveGameName;
  end
  else
    TargetName := '';

  BgPath := IncludeTrailingPathDelimiter(FForm.GetGameConfigDir(TargetName)) + 'bgmod.conf';
  ForceDirectories(ExtractFilePath(BgPath));
  Ini := TIniFile.Create(BgPath);
  try
    case AKey of
      htkMangoHud: Ini.WriteString('Config', 'GOVERLAY_MANGOHUD', IfThen(AEnabled, '1', '0'));
      htkUpscaler:
        begin
          if AEnabled then
          begin
            Ini.WriteString('Config', 'GOVERLAY_OPTISCALER', '1');
            // Always select the first method (OptiScaler) when enabling from None
            if Ini.ReadInteger('Config', 'UPSCALER_TYPE', 2) = 2 then
              Ini.WriteInteger('Config', 'UPSCALER_TYPE', 0);
            // Resolve conflict if AFMF is active
            CurMethod := LowerCase(Trim(Ini.ReadString('Config', 'INTERPOLATION_METHOD', 'none')));
            if CurMethod = 'afmf' then
            begin
              Ini.WriteString('Config', 'INTERPOLATION_METHOD', 'none');
              Ini.WriteString('Config', 'GOVERLAY_LOSSLESS', '0');
            end;
          end
          else
          begin
            Ini.WriteString('Config', 'GOVERLAY_OPTISCALER', '0');
            Ini.WriteInteger('Config', 'UPSCALER_TYPE', 2); // None
          end;
        end;
      htkFrameGen:
        begin
          if AEnabled then
          begin
            Ini.WriteString('Config', 'GOVERLAY_LOSSLESS', '1');
            // Always select the first method (LSFG-VK) when enabling from None
            CurMethod := LowerCase(Trim(Ini.ReadString('Config', 'INTERPOLATION_METHOD', 'none')));
            if (CurMethod = '') or (CurMethod = 'none') then
              Ini.WriteString('Config', 'INTERPOLATION_METHOD', 'lsfg-vk');
          end
          else
          begin
            Ini.WriteString('Config', 'GOVERLAY_LOSSLESS', '0');
            Ini.WriteString('Config', 'INTERPOLATION_METHOD', 'none');
          end;
        end;
      htkVkNemu:   Ini.WriteString('Config', 'GOVERLAY_VKNEMU', IfThen(AEnabled, '1', '0'));
      htkPostProc:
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
          end;
        end;
      htkVkSumi:   Ini.WriteString('Config', 'GOVERLAY_VKSUMI', IfThen(AEnabled, '1', '0'));
      htkTweaks:   Ini.WriteString('Config', 'GOVERLAY_TWEAKS', IfThen(AEnabled, '1', '0'));
    end;
  finally
    Ini.Free;
  end;

  if (AKey = htkVkNemu) and (TargetName = '') then
  begin
    GlobalConf := TConfigManager.GetGoverlayFolder + '/goverlay.conf';
    Ini := TIniFile.Create(GlobalConf);
    try
      Ini.WriteString('vkNemu', VKNEMU_KEY_ENABLED, IfThen(AEnabled, '1', '0'));
    finally
      Ini.Free;
    end;
  end;

  FForm.LoadGameToggleStates;
  if (TargetName <> '') and Assigned(FForm.FGamesHelper) then
    TGamesTabHelper(FForm.FGamesHelper).UpdateGameCardBadge(TargetName);
  FForm.FLaunchCommand := FForm.GetLaunchCommand;
  if Assigned(FForm.commandPaintBox) then
    FForm.commandPaintBox.Invalidate;
  RefreshHub;
end;

function TGameHubHelper.ReadActiveGameSourceText: string;
begin
  if FIsGlobalMode then
    Exit(rsHubGlobalDefaultBadge);
  if (not FForm.FActiveGameIsNonSteam) and (FForm.FActiveGameAppId <> '') then
    Exit('Steam • AppID ' + FForm.FActiveGameAppId);
  Result := 'Non-Steam';
end;

function TGameHubHelper.FindInstalledModDlls(const AGamePath: string): string;
const
  DLLS: array[0..4] of string = ('version.dll', 'dxgi.dll', 'winmm.dll', 'd3d12.dll', 'dbghelp.dll');
var
  i: Integer;
  Dir: string;
begin
  Result := '';
  if AGamePath = '' then Exit;
  Dir := IncludeTrailingPathDelimiter(AGamePath);
  if not DirectoryExists(Dir) then Exit;
  for i := 0 to High(DLLS) do
    if FileExists(Dir + DLLS[i]) then
    begin
      if Result <> '' then Result := Result + ', ';
      Result := Result + DLLS[i];
    end;
end;

function TGameHubHelper.CountCustomizedGames: Integer;
var
  GamesRoot: string;
  SR: TSearchRec;
begin
  Result := 0;
  GamesRoot := IncludeTrailingPathDelimiter(TConfigManager.GetHostDataDir) + 'goverlay/gameconfig/';
  if not DirectoryExists(GamesRoot) then Exit;
  if FindFirst(GamesRoot + '*', faDirectory, SR) = 0 then
  begin
    try
      repeat
        if (SR.Name <> '.') and (SR.Name <> '..') and
           ((SR.Attr and faDirectory) <> 0) and
           (not SameText(SR.Name, 'global')) then
        begin
          if IsGameProfileEnabled(IncludeTrailingPathDelimiter(GamesRoot + SR.Name)) then
            Inc(Result);
        end;
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;
end;

procedure TGameHubHelper.BuildHeroUI;
begin
  FHeroPaintBox := TPaintBox.Create(FForm);
  FHeroPaintBox.Parent := FHubContainer;
  FHeroPaintBox.SetBounds(0, 0, 800, HUB_HERO_H);
  FHeroPaintBox.OnPaint := @HeroPaintBoxPaint;

  FBackBtn := TBitBtn.Create(FForm);
  FBackBtn.Parent := FHubContainer;
  FBackBtn.Caption := rsHubBackToLibrary;
  FBackBtn.Font.Size := 9;
  FBackBtn.Font.Style := [fsBold];
  FBackBtn.Cursor := crHandPoint;
  FBackBtn.SetBounds(HUB_PAD_X, 14, 152, 30);
  FBackBtn.OnClick := @BackBtnClick;
  SetQtStyle(FBackBtn,
    'QPushButton { background-color: rgba(14,18,30,185); color: white; border: 1px solid rgba(255,255,255,55); border-radius: 8px; padding: 4px 12px; font-weight: bold; }' +
    'QPushButton:hover { background-color: rgba(28,34,54,220); }');

  FSourcePillPanel := TPanel.Create(FForm);
  FSourcePillPanel.Parent := FHubContainer;
  FSourcePillPanel.BevelOuter := bvNone;
  FSourcePillPanel.Caption := '';
  FSourcePillPanel.Height := 24;
  FSourcePillPanel.Top := 16;
  SetQtStyle(FSourcePillPanel,
    'QFrame { background-color: rgba(14,18,30,185); border: 1px solid rgba(255,255,255,48); border-radius: 12px; }' +
    'QLabel { border: none; background: transparent; color: rgb(225,231,245); }');

  FSourcePillLbl := TLabel.Create(FForm);
  FSourcePillLbl.Parent := FSourcePillPanel;
  FSourcePillLbl.Font.Color := RGBToColor(225, 231, 245);
  FSourcePillLbl.Font.Size := 8;
  FSourcePillLbl.Transparent := True;
  FSourcePillLbl.AutoSize := True;
  FSourcePillLbl.ShowAccelChar := False;
  FSourcePillLbl.Left := 12;
  FSourcePillLbl.Top := 4;

  FHeroTitleLbl := TLabel.Create(FForm);
  FHeroTitleLbl.Parent := FHubContainer;
  FHeroTitleLbl.Font.Color := clWhite;
  FHeroTitleLbl.Font.Size := 20;
  FHeroTitleLbl.Font.Style := [fsBold];
  FHeroTitleLbl.Transparent := True;
  FHeroTitleLbl.AutoSize := False;
  FHeroTitleLbl.ShowAccelChar := False;

  FStatusBadgePanel := TPanel.Create(FForm);
  FStatusBadgePanel.Parent := FHubContainer;
  FStatusBadgePanel.BevelOuter := bvNone;
  FStatusBadgePanel.Caption := '';
  FStatusBadgePanel.Height := 24;

  FStatusDotLbl := TLabel.Create(FForm);
  FStatusDotLbl.Parent := FStatusBadgePanel;
  FStatusDotLbl.Caption := '●';
  FStatusDotLbl.Font.Size := 9;
  FStatusDotLbl.Left := 10;
  FStatusDotLbl.Top := 4;
  FStatusDotLbl.AutoSize := True;

  FStatusTextLbl := TLabel.Create(FForm);
  FStatusTextLbl.Parent := FStatusBadgePanel;
  FStatusTextLbl.Font.Size := 8;
  FStatusTextLbl.Font.Style := [fsBold];
  FStatusTextLbl.Font.Color := clWhite;
  FStatusTextLbl.Left := 24;
  FStatusTextLbl.Top := 5;
  FStatusTextLbl.AutoSize := True;
  FStatusTextLbl.ShowAccelChar := False;

  FHeroSubtitleLbl := TLabel.Create(FForm);
  FHeroSubtitleLbl.Parent := FHubContainer;
  FHeroSubtitleLbl.Font.Color := RGBToColor(218, 224, 238);
  FHeroSubtitleLbl.Font.Size := 9;
  FHeroSubtitleLbl.Transparent := True;
  FHeroSubtitleLbl.AutoSize := True;
  FHeroSubtitleLbl.ShowAccelChar := False;

  FHeroPrimaryBtn := TBitBtn.Create(FForm);
  FHeroPrimaryBtn.Name := 'hubApplyBitBtn';
  FHeroPrimaryBtn.Parent := FHubContainer;
  FHeroPrimaryBtn.Caption := rsHubApply;
  FHeroPrimaryBtn.Font.Size := 9;
  FHeroPrimaryBtn.Font.Style := [fsBold];
  FHeroPrimaryBtn.Cursor := crHandPoint;
  FHeroPrimaryBtn.Height := 32;
  FHeroPrimaryBtn.Width := 124;
  FHeroPrimaryBtn.OnClick := @ApplyClick;
  SetQtStyle(FHeroPrimaryBtn, HUB_PRIMARY_APPLY_QSS);

  FHeroCloneBtn := TBitBtn.Create(FForm);
  FHeroCloneBtn.Parent := FHubContainer;
  FHeroCloneBtn.Caption := rsHubCloneGlobal;
  FHeroCloneBtn.Font.Size := 9;
  FHeroCloneBtn.Cursor := crHandPoint;
  FHeroCloneBtn.Height := 32;
  FHeroCloneBtn.Width := 162;
  FHeroCloneBtn.OnClick := @CloneGlobalClick;
  SetQtStyle(FHeroCloneBtn,
    'QPushButton { background-color: rgba(14,18,30,185); color: white; border: 1px solid rgba(255,255,255,55); border-radius: 8px; padding: 4px 12px; }' +
    'QPushButton:hover { background-color: rgba(28,34,54,220); }');

  FHeroRevertBtn := TBitBtn.Create(FForm);
  FHeroRevertBtn.Parent := FHubContainer;
  FHeroRevertBtn.Caption := rsHubRevertGlobal;
  FHeroRevertBtn.Font.Size := 9;
  FHeroRevertBtn.Cursor := crHandPoint;
  FHeroRevertBtn.Height := 32;
  FHeroRevertBtn.Width := 134;
  FHeroRevertBtn.OnClick := @RevertGlobalClick;
  SetQtStyle(FHeroRevertBtn,
    'QPushButton { background-color: rgba(14,18,30,185); color: rgb(226,232,240); border: 1px solid rgba(255,255,255,50); border-radius: 8px; padding: 4px 12px; }' +
    'QPushButton:hover { background-color: rgba(28,34,54,220); }');
end;

procedure TGameHubHelper.BuildBodyUI;
const
  SECTION_TITLES: array[0..3] of string = (
    rsHubSecMonitoring, rsHubSecPostProc, rsHubSecUpscaling, rsHubSecSystem);
  ROW_KEYS: array[0..6] of THubToolKey = (
    htkMangoHud, htkUpscaler, htkFrameGen, htkVkNemu, htkPostProc, htkVkSumi, htkTweaks);
  ROW_SECTIONS: array[0..6] of Integer = (0, 2, 2, 2, 1, 1, 3);
  ROW_TITLES: array[0..6] of string = (
    rsHubRowMangoHud, rsHubRowUpscaler, rsHubRowFrameGen, rsHubRowVkNemu,
    rsHubRowPostProc, rsHubRowVkSumi, rsHubRowTweaks);
  ROW_ICONS: array[0..6] of string = (
    'mango-active.png', 'scale-up2-active.png', 'framegen-active.png', 'speedometer.png',
    'postprocessing-active.png', 'post.png', 'envvars-active.png');
var
  i: Integer;
begin
  FBodyPanel := TPanel.Create(FForm);
  FBodyPanel.Parent := FHubContainer;
  FBodyPanel.BevelOuter := bvNone;
  FBodyPanel.Caption := '';

  FLeftColPanel := TPanel.Create(FForm);
  FLeftColPanel.Parent := FBodyPanel;
  FLeftColPanel.BevelOuter := bvNone;
  FLeftColPanel.Caption := '';

  FListHeadingLbl := TLabel.Create(FForm);
  FListHeadingLbl.Parent := FLeftColPanel;
  FListHeadingLbl.Caption := rsHubSectionGame;
  FListHeadingLbl.Font.Size := 8;
  FListHeadingLbl.Font.Style := [fsBold];
  FListHeadingLbl.ShowAccelChar := False;
  FListHeadingLbl.Left := 0;
  FListHeadingLbl.Top := 0;

  FListHintLbl := TLabel.Create(FForm);
  FListHintLbl.Parent := FLeftColPanel;
  FListHintLbl.Caption := rsHubHint;
  FListHintLbl.Font.Size := 8;
  FListHintLbl.ShowAccelChar := False;
  FListHintLbl.Top := 0;
  FListHintLbl.AutoSize := True;

  for i := 0 to 3 do
  begin
    FSectionLabels[i] := TLabel.Create(FForm);
    FSectionLabels[i].Parent := FLeftColPanel;
    FSectionLabels[i].Caption := SECTION_TITLES[i];
    FSectionLabels[i].Font.Size := 8;
    FSectionLabels[i].Font.Style := [fsBold];
    FSectionLabels[i].ShowAccelChar := False;
    FSectionLabels[i].AutoSize := True;
  end;

  for i := 0 to 6 do
  begin
    FRows[i].ToolKey := ROW_KEYS[i];
    FRows[i].SectionIdx := ROW_SECTIONS[i];
    FRows[i].VisibleInHub := True;

    FRows[i].RowPanel := TPanel.Create(FForm);
    FRows[i].RowPanel.Parent := FLeftColPanel;
    FRows[i].RowPanel.BevelOuter := bvNone;
    FRows[i].RowPanel.BorderStyle := bsNone;
    FRows[i].RowPanel.Caption := '';
    FRows[i].RowPanel.Tag := i;
    FRows[i].RowPanel.Cursor := crHandPoint;
    FRows[i].RowPanel.Height := HUB_ROW_H;
    FRows[i].RowPanel.OnClick := @RowBodyClick;
    FRows[i].RowPanel.OnMouseEnter := @RowMouseEnter;
    FRows[i].RowPanel.OnMouseLeave := @RowMouseLeave;

    FRows[i].IconBox := TPanel.Create(FForm);
    FRows[i].IconBox.Parent := FRows[i].RowPanel;
    FRows[i].IconBox.BevelOuter := bvNone;
    FRows[i].IconBox.Caption := '';
    FRows[i].IconBox.SetBounds(14, (HUB_ROW_H - 36) div 2, 36, 36);
    FRows[i].IconBox.Tag := i;
    FRows[i].IconBox.Cursor := crHandPoint;
    FRows[i].IconBox.OnClick := @RowBodyClick;
    FRows[i].IconBox.OnMouseEnter := @RowMouseEnter;
    FRows[i].IconBox.OnMouseLeave := @RowMouseLeave;

    FRows[i].IconImg := TImage.Create(FForm);
    FRows[i].IconImg.Parent := FRows[i].IconBox;
    FRows[i].IconImg.SetBounds(7, 7, 22, 22);
    FRows[i].IconImg.Stretch := True;
    FRows[i].IconImg.Proportional := True;
    FRows[i].IconImg.Center := True;
    FRows[i].IconImg.Tag := i;
    FRows[i].IconImg.Cursor := crHandPoint;
    FRows[i].IconImg.OnClick := @RowBodyClick;
    FRows[i].IconImg.OnMouseEnter := @RowMouseEnter;
    FRows[i].IconImg.OnMouseLeave := @RowMouseLeave;
    LoadRowIcon(FRows[i].IconImg, ROW_ICONS[i]);

    FRows[i].TitleLbl := TLabel.Create(FForm);
    FRows[i].TitleLbl.Parent := FRows[i].RowPanel;
    FRows[i].TitleLbl.Caption := ROW_TITLES[i];
    FRows[i].TitleLbl.Font.Size := 10;
    FRows[i].TitleLbl.Font.Style := [fsBold];
    FRows[i].TitleLbl.AutoSize := True;
    FRows[i].TitleLbl.Left := 62;
    FRows[i].TitleLbl.Top := 13;
    FRows[i].TitleLbl.Tag := i;
    FRows[i].TitleLbl.Cursor := crHandPoint;
    FRows[i].TitleLbl.OnClick := @RowBodyClick;
    FRows[i].TitleLbl.OnMouseEnter := @RowMouseEnter;
    FRows[i].TitleLbl.OnMouseLeave := @RowMouseLeave;
    FRows[i].TitleLbl.ShowAccelChar := False;

    FRows[i].BadgePanel := TPanel.Create(FForm);
    FRows[i].BadgePanel.Parent := FRows[i].RowPanel;
    FRows[i].BadgePanel.BevelOuter := bvNone;
    FRows[i].BadgePanel.Caption := '';
    FRows[i].BadgePanel.Height := 19;
    FRows[i].BadgePanel.Top := 13;
    FRows[i].BadgePanel.Tag := i;
    FRows[i].BadgePanel.Cursor := crHandPoint;
    FRows[i].BadgePanel.OnClick := @RowBodyClick;
    FRows[i].BadgePanel.OnMouseEnter := @RowMouseEnter;
    FRows[i].BadgePanel.OnMouseLeave := @RowMouseLeave;

    FRows[i].BadgeLbl := TLabel.Create(FForm);
    FRows[i].BadgeLbl.Parent := FRows[i].BadgePanel;
    FRows[i].BadgeLbl.Font.Size := 7;
    FRows[i].BadgeLbl.Font.Style := [fsBold];
    FRows[i].BadgeLbl.Left := 7;
    FRows[i].BadgeLbl.Top := 3;
    FRows[i].BadgeLbl.Tag := i;
    FRows[i].BadgeLbl.Cursor := crHandPoint;
    FRows[i].BadgeLbl.OnClick := @RowBodyClick;
    FRows[i].BadgeLbl.AutoSize := True;
    FRows[i].BadgeLbl.ShowAccelChar := False;

    FRows[i].SummaryLbl := TLabel.Create(FForm);
    FRows[i].SummaryLbl.Parent := FRows[i].RowPanel;
    FRows[i].SummaryLbl.Font.Size := 8;
    FRows[i].SummaryLbl.Left := 62;
    FRows[i].SummaryLbl.Top := 36;
    FRows[i].SummaryLbl.AutoSize := False;
    FRows[i].SummaryLbl.Height := 18;
    FRows[i].SummaryLbl.Tag := i;
    FRows[i].SummaryLbl.Cursor := crHandPoint;
    FRows[i].SummaryLbl.OnClick := @RowBodyClick;
    FRows[i].SummaryLbl.OnMouseEnter := @RowMouseEnter;
    FRows[i].SummaryLbl.OnMouseLeave := @RowMouseLeave;
    FRows[i].SummaryLbl.ShowAccelChar := False;

    FRows[i].Toggle := TToggleSwitch.Create(FForm);
    FRows[i].Toggle.Parent := FRows[i].RowPanel;
    FRows[i].Toggle.Size := tssNormal;
    FRows[i].Toggle.Width := FRows[i].Toggle.GetOptimalWidth;
    FRows[i].Toggle.Height := 22;
    FRows[i].Toggle.Tag := i;
    FRows[i].Toggle.Cursor := crHandPoint;
    FRows[i].Toggle.OnChange := @RowToggleChange;

    FRows[i].ChevronLbl := TLabel.Create(FForm);
    FRows[i].ChevronLbl.Parent := FRows[i].RowPanel;
    FRows[i].ChevronLbl.Caption := '›';
    FRows[i].ChevronLbl.Font.Size := 15;
    FRows[i].ChevronLbl.Font.Style := [fsBold];
    FRows[i].ChevronLbl.Tag := i;
    FRows[i].ChevronLbl.Cursor := crHandPoint;
    FRows[i].ChevronLbl.OnClick := @RowBodyClick;
    FRows[i].ChevronLbl.AutoSize := True;
  end;
end;

procedure TGameHubHelper.BuildRightSidebarUI;
begin
  FRightDivider := TPanel.Create(FForm);
  FRightDivider.Parent := FBodyPanel;
  FRightDivider.BevelOuter := bvNone;
  FRightDivider.Caption := '';
  FRightDivider.Width := 1;

  FRightColPanel := TPanel.Create(FForm);
  FRightColPanel.Parent := FBodyPanel;
  FRightColPanel.BevelOuter := bvNone;
  FRightColPanel.Caption := '';

  FSideOriginHdr := TLabel.Create(FForm);
  FSideOriginHdr.Parent := FRightColPanel;
  FSideOriginHdr.Font.Size := 8;
  FSideOriginHdr.Font.Style := [fsBold];
  FSideOriginHdr.ShowAccelChar := False;

  FSideOriginVal := TLabel.Create(FForm);
  FSideOriginVal.Parent := FRightColPanel;
  FSideOriginVal.Font.Size := 9;
  FSideOriginVal.WordWrap := True;
  FSideOriginVal.AutoSize := False;
  FSideOriginVal.ShowAccelChar := False;

  FSideFolderHdr := TLabel.Create(FForm);
  FSideFolderHdr.Parent := FRightColPanel;
  FSideFolderHdr.Font.Size := 8;
  FSideFolderHdr.Font.Style := [fsBold];
  FSideFolderHdr.ShowAccelChar := False;

  FSideFolderVal := TLabel.Create(FForm);
  FSideFolderVal.Parent := FRightColPanel;
  FSideFolderVal.Font.Size := 8;
  FSideFolderVal.WordWrap := True;
  FSideFolderVal.AutoSize := False;
  FSideFolderVal.ShowAccelChar := False;

  FSideOpenFolderBtn := TBitBtn.Create(FForm);
  FSideOpenFolderBtn.Parent := FRightColPanel;
  FSideOpenFolderBtn.Caption := rsHubOpenFolder;
  FSideOpenFolderBtn.Height := 30;
  FSideOpenFolderBtn.Cursor := crHandPoint;
  FSideOpenFolderBtn.OnClick := @OpenFolderClick;

  FSidePrefixHdr := TLabel.Create(FForm);
  FSidePrefixHdr.Parent := FRightColPanel;
  FSidePrefixHdr.Caption := rsHubPrefix;
  FSidePrefixHdr.Font.Size := 8;
  FSidePrefixHdr.Font.Style := [fsBold];
  FSidePrefixHdr.ShowAccelChar := False;

  FSideOpenPrefixBtn := TBitBtn.Create(FForm);
  FSideOpenPrefixBtn.Parent := FRightColPanel;
  FSideOpenPrefixBtn.Caption := rsHubOpenPrefix;
  FSideOpenPrefixBtn.Height := 30;
  FSideOpenPrefixBtn.Cursor := crHandPoint;
  FSideOpenPrefixBtn.OnClick := @OpenPrefixClick;

  FSideModsHdr := TLabel.Create(FForm);
  FSideModsHdr.Parent := FRightColPanel;
  FSideModsHdr.Caption := rsHubMods;
  FSideModsHdr.Font.Size := 8;
  FSideModsHdr.Font.Style := [fsBold];
  FSideModsHdr.ShowAccelChar := False;

  FSideModsVal := TLabel.Create(FForm);
  FSideModsVal.Parent := FRightColPanel;
  FSideModsVal.Font.Size := 8;
  FSideModsVal.WordWrap := True;
  FSideModsVal.AutoSize := False;
  FSideModsVal.ShowAccelChar := False;

  FSideUninstallBtn := TBitBtn.Create(FForm);
  FSideUninstallBtn.Parent := FRightColPanel;
  FSideUninstallBtn.Caption := rsHubUninstallMods;
  FSideUninstallBtn.Height := 30;
  FSideUninstallBtn.Cursor := crHandPoint;
  FSideUninstallBtn.OnClick := @UninstallModsClick;

  FSideFoldersHdr := TLabel.Create(FForm);
  FSideFoldersHdr.Parent := FRightColPanel;
  FSideFoldersHdr.Caption := rsHubFolders;
  FSideFoldersHdr.Font.Size := 8;
  FSideFoldersHdr.Font.Style := [fsBold];
  FSideFoldersHdr.ShowAccelChar := False;

  FSideOpenConfigBtn := TBitBtn.Create(FForm);
  FSideOpenConfigBtn.Parent := FRightColPanel;
  FSideOpenConfigBtn.Caption := rsHubOpenConfigFolder;
  FSideOpenConfigBtn.Height := 30;
  FSideOpenConfigBtn.Cursor := crHandPoint;
  FSideOpenConfigBtn.OnClick := @OpenConfigFolderClick;

  FSideOpenLogBtn := TBitBtn.Create(FForm);
  FSideOpenLogBtn.Parent := FRightColPanel;
  FSideOpenLogBtn.Caption := rsHubOpenLogFolder;
  FSideOpenLogBtn.Height := 30;
  FSideOpenLogBtn.Cursor := crHandPoint;
  FSideOpenLogBtn.OnClick := @OpenLogFolderClick;

  FSideExtraHdr := TLabel.Create(FForm);
  FSideExtraHdr.Parent := FRightColPanel;
  FSideExtraHdr.Caption := rsHubCustomGames;
  FSideExtraHdr.Font.Size := 8;
  FSideExtraHdr.Font.Style := [fsBold];
  FSideExtraHdr.ShowAccelChar := False;

  FSideExtraVal := TLabel.Create(FForm);
  FSideExtraVal.Parent := FRightColPanel;
  FSideExtraVal.Font.Size := 9;
  FSideExtraVal.AutoSize := True;
  FSideExtraVal.ShowAccelChar := False;
end;

procedure TGameHubHelper.InitHub;
begin
  if Assigned(FHubScrollBox) then Exit;

  FHubScrollBox := TScrollBox.Create(FForm);
  FHubScrollBox.Parent := FForm.gamesTabSheet;
  FHubScrollBox.Align := alClient;
  FHubScrollBox.AutoScroll := True;
  FHubScrollBox.BorderStyle := bsNone;
  FHubScrollBox.HorzScrollBar.Visible := False;
  FHubScrollBox.VertScrollBar.Tracking := True;
  FHubScrollBox.VertScrollBar.Smooth := True;
  FHubScrollBox.Visible := False;
  FHubScrollBox.OnResize := @HubScrollBoxResize;
  ApplyModernScrollBarStylesheet(FHubScrollBox);

  FHubContainer := TPanel.Create(FForm);
  FHubContainer.Parent := FHubScrollBox;
  FHubContainer.BevelOuter := bvNone;
  FHubContainer.Caption := '';
  FHubContainer.SetBounds(0, 0, 900, 760);

  BuildHeroUI;
  BuildBodyUI;
  BuildRightSidebarUI;
end;

procedure TGameHubHelper.ApplyTheme;
var
  Bg, CardBg, BorderCol, Txt, Muted, Accent: TColor;
  IsLight: Boolean;
  BtnStyle, DestructiveStyle, CodeStyle, IconBoxStyle, BadgeStyle: string;
  i: Integer;
begin
  if not Assigned(FHubScrollBox) then Exit;
  IsLight := CurrentTheme = tmLight;
  Bg := GetHubBgColor;
  CardBg := GetCardBgColor;
  BorderCol := GetBorderColor;
  Txt := GetTextColor;
  Muted := GetMutedTextColor;
  Accent := GetAccentColor;

  FHubScrollBox.Color := Bg;
  FHubContainer.Color := Bg;
  FBodyPanel.Color := Bg;
  FLeftColPanel.Color := Bg;
  FRightColPanel.Color := Bg;
  FRightDivider.Color := BorderCol;

  FListHeadingLbl.Font.Color := Muted;
  FListHintLbl.Font.Color := Muted;

  for i := 0 to 3 do
    FSectionLabels[i].Font.Color := Muted;

  if IsLight then
  begin
    IconBoxStyle := 'QFrame { background-color: rgb(232,237,248); border: 1px solid rgb(206,214,228); border-radius: 8px; }';
    BadgeStyle := 'QFrame { background-color: rgba(37,99,235,24); border: 1px solid rgba(37,99,235,75); border-radius: 6px; } QLabel { border: none; background: transparent; color: rgb(29,78,216); }';
    BtnStyle :=
      'QPushButton { background-color: rgb(255,255,255); color: rgb(24,28,38); border: 1px solid rgb(206,214,228); border-radius: 6px; padding: 3px 10px; }' +
      'QPushButton:hover { background-color: rgb(237,241,250); border-color: rgb(37,99,235); }' +
      'QPushButton:disabled { color: rgb(156,163,175); background-color: rgb(243,244,246); }';
    CodeStyle := 'QFrame { background-color: rgb(236,240,248); border: 1px solid rgb(206,214,228); border-radius: 8px; } QLabel { border: none; background: transparent; color: rgb(30,41,59); }';
  end
  else
  begin
    IconBoxStyle := 'QFrame { background-color: rgb(38,46,72); border: 1px solid rgb(55,66,94); border-radius: 8px; }';
    BadgeStyle := 'QFrame { background-color: rgba(79,148,255,32); border: 1px solid rgba(79,148,255,90); border-radius: 6px; } QLabel { border: none; background: transparent; color: rgb(147,197,253); }';
    BtnStyle :=
      'QPushButton { background-color: rgb(32,38,56); color: rgb(230,236,248); border: 1px solid rgb(56,66,92); border-radius: 6px; padding: 3px 10px; }' +
      'QPushButton:hover { background-color: rgb(44,52,76); border-color: rgb(79,148,255); }' +
      'QPushButton:disabled { color: rgb(110,118,140); background-color: rgb(26,30,44); border-color: rgb(42,48,66); }';
    CodeStyle := 'QFrame { background-color: rgb(16,20,32); border: 1px solid rgb(52,60,84); border-radius: 8px; } QLabel { border: none; background: transparent; color: rgb(214,226,248); }';
  end;

  DestructiveStyle :=
    'QPushButton { background-color: rgba(244,63,94,26); color: rgb(251,113,133); border: 1px solid rgba(244,63,94,115); border-radius: 6px; padding: 3px 10px; font-weight: bold; }' +
    'QPushButton:hover { background-color: rgba(244,63,94,55); border-color: rgb(251,113,133); }';

  for i := 0 to 6 do
  begin
    ApplyRowCardStyle(i, False);
    SetQtStyle(FRows[i].IconBox, IconBoxStyle);
    SetQtStyle(FRows[i].BadgePanel, BadgeStyle);
    FRows[i].TitleLbl.Font.Color := Txt;
    FRows[i].SummaryLbl.Font.Color := Muted;
    FRows[i].BadgeLbl.Font.Color := Accent;
    FRows[i].ChevronLbl.Font.Color := Muted;
  end;

  FSideOriginHdr.Font.Color := Muted;
  FSideOriginVal.Font.Color := Txt;
  FSideFolderHdr.Font.Color := Muted;
  FSideFolderVal.Font.Color := Muted;
  FSidePrefixHdr.Font.Color := Muted;
  FSideModsHdr.Font.Color := Muted;
  FSideFoldersHdr.Font.Color := Muted;
  FSideExtraHdr.Font.Color := Muted;
  FSideExtraVal.Font.Color := Txt;

  if Assigned(FHeroPrimaryBtn) then
    SetQtStyle(FHeroPrimaryBtn, HUB_PRIMARY_APPLY_QSS);
  SetQtStyle(FSideOpenFolderBtn, BtnStyle);
  SetQtStyle(FSideOpenPrefixBtn, BtnStyle);
  SetQtStyle(FSideOpenConfigBtn, BtnStyle);
  SetQtStyle(FSideOpenLogBtn, BtnStyle);
  SetQtStyle(FSideUninstallBtn, DestructiveStyle);

  InvalidateHeroComposite;
  if Assigned(FHeroPaintBox) then
    FHeroPaintBox.Invalidate;
end;

procedure TGameHubHelper.TriggerHubEntranceAnimation;
begin
  if Assigned(FForm.FTabAnimator) and Assigned(FForm.gamesTabSheet) then
    FForm.FTabAnimator.StartForTab(FForm.gamesTabSheet);
end;

procedure TGameHubHelper.ShowGameHub(ACard: TPanel);
begin
  InitHub;
  ApplyTheme;
  FIsGlobalMode := False;
  LoadCoverFromCard(ACard);
  StartHeroLoadForGame(
    IfThen(FForm.FActiveGameIsNonSteam, '', FForm.FActiveGameAppId),
    FForm.FActiveGameName,
    FForm.FActiveGamePath,
    FCoverBmp);

  if Assigned(FForm.FGamesScrollBox) then
    FForm.FGamesScrollBox.Visible := False;
  FHubScrollBox.Visible := True;

  FForm.SetNavActive(0);
  FForm.UpdateGamesNavItemCaption;
  FForm.UpdateGameProfileStatusUI;
  if Assigned(FForm.FFADock) then
    FForm.FFADock.UpdateForTab(False, True, False, False, False, '');

  RefreshHub;
  FHubScrollBox.VertScrollBar.Position := 0;
  SyncContainerScrollPos;
  TriggerHubEntranceAnimation;
end;

procedure TGameHubHelper.ShowGlobalHub;
begin
  InitHub;
  ApplyTheme;
  FIsGlobalMode := True;
  LoadGlobalArtwork;

  if Assigned(FForm.FGamesScrollBox) then
    FForm.FGamesScrollBox.Visible := False;
  FHubScrollBox.Visible := True;

  FForm.SetNavActive(0);
  FForm.UpdateGamesNavItemCaption;
  FForm.UpdateGameProfileStatusUI;
  if Assigned(FForm.FFADock) then
    FForm.FFADock.UpdateForTab(False, True, False, False, False, '');

  RefreshHub;
  FHubScrollBox.VertScrollBar.Position := 0;
  SyncContainerScrollPos;
  FForm.goverlayPaintBox.Invalidate;
  TriggerHubEntranceAnimation;
end;

procedure TGameHubHelper.HideHub;
begin
  if not Assigned(FHubScrollBox) then Exit;
  FHubScrollBox.VertScrollBar.Position := 0;
  FHubScrollBox.Visible := False;
  if Assigned(FForm.FGamesScrollBox) then
    FForm.FGamesScrollBox.Visible := True;
  if Assigned(FForm.FGamesHelper) then
  begin
    TGamesTabHelper(FForm.FGamesHelper).UpdateLibraryHeaderAndFilters;
    TGamesTabHelper(FForm.FGamesHelper).ApplyLibraryFilter;
  end;
  FForm.goverlayPaintBox.Invalidate;
  FForm.UpdateGamesNavItemCaption;
end;

function TGameHubHelper.IsHubVisible: Boolean;
begin
  Result := Assigned(FHubScrollBox) and FHubScrollBox.Visible;
end;

procedure TGameHubHelper.RefreshHub;
var
  i: Integer;
  IsCustom, ToolOn: Boolean;
  Summary, Badge, ModDlls: string;
begin
  if not Assigned(FHubScrollBox) then Exit;

  FBackBtn.Visible := not FIsGlobalMode;
  FSourcePillLbl.Caption := ReadActiveGameSourceText;
  FSourcePillPanel.Width := FSourcePillLbl.Left + FSourcePillLbl.Canvas.TextWidth(FSourcePillLbl.Caption) + 12;

  if FIsGlobalMode then
  begin
    FHeroTitleLbl.Caption := rsHubGlobalTitle;
    SetQtStyle(FStatusBadgePanel,
      'QFrame { background-color: rgba(14,165,233,55); border: 1px solid rgba(56,189,248,110); border-radius: 12px; }' +
      'QLabel { border: none; background: transparent; color: white; }');
    FStatusDotLbl.Font.Color := RGBToColor(125, 211, 252);
    FStatusTextLbl.Caption := rsHubGlobalDefaultBadge;
    FHeroSubtitleLbl.Caption := rsHubGlobalSubtitle;
    FHeroCloneBtn.Caption := rsHubGameLibrary;
    FHeroCloneBtn.Visible := True;
    FHeroRevertBtn.Visible := False;
    FListHeadingLbl.Caption := rsHubSectionGlobal;
  end
  else
  begin
    FHeroTitleLbl.Caption := FForm.FActiveGameName;
    IsCustom := FForm.IsActiveGameUsingCustomProfile;
    if IsCustom then
    begin
      SetQtStyle(FStatusBadgePanel,
        'QFrame { background-color: rgba(16,185,129,55); border: 1px solid rgba(52,211,153,110); border-radius: 12px; }' +
        'QLabel { border: none; background: transparent; color: white; }');
      FStatusDotLbl.Font.Color := RGBToColor(110, 231, 183);
      FStatusTextLbl.Caption := rsHubCustomProfileBadge;
      FHeroSubtitleLbl.Caption := rsHubCustomProfileSubtitle;
      FHeroCloneBtn.Visible := False;
      FHeroRevertBtn.Visible := True;
    end
    else
    begin
      SetQtStyle(FStatusBadgePanel,
        'QFrame { background-color: rgba(245,158,11,55); border: 1px solid rgba(251,191,36,110); border-radius: 12px; }' +
        'QLabel { border: none; background: transparent; color: white; }');
      FStatusDotLbl.Font.Color := RGBToColor(253, 224, 71);
      FStatusTextLbl.Caption := rsHubInheritingGlobalBadge;
      FHeroSubtitleLbl.Caption := rsHubInheritingGlobalSubtitle;
      FHeroCloneBtn.Caption := rsHubCloneGlobal;
      FHeroCloneBtn.Visible := True;
      FHeroRevertBtn.Visible := False;
    end;
    FListHeadingLbl.Caption := rsHubSectionGame;
  end;

  FStatusBadgePanel.Width := FStatusTextLbl.Left + FStatusTextLbl.Canvas.TextWidth(FStatusTextLbl.Caption) + 14;

  // Update granular tool rows
  FUpdatingToggles := True;
  try
    for i := 0 to 6 do
    begin
      FRows[i].VisibleInHub := IsToolModuleVisible(FRows[i].ToolKey);
      FRows[i].RowPanel.Visible := FRows[i].VisibleInHub;
      if not FRows[i].VisibleInHub then Continue;

      ToolOn := ReadToolFlag(FRows[i].ToolKey);
      ReadToolSummary(FRows[i].ToolKey, ToolOn, Summary, Badge);
      FRows[i].Toggle.Checked := ToolOn;
      FRows[i].SummaryLbl.Caption := Summary;
      FRows[i].BadgeLbl.Caption := Badge;
      FRows[i].BadgePanel.Visible := Badge <> '';
      if Badge <> '' then
      begin
        FRows[i].BadgePanel.Width := FRows[i].BadgeLbl.Left + FRows[i].BadgeLbl.Canvas.TextWidth(Badge) + 8;
        FRows[i].BadgePanel.Left := FRows[i].TitleLbl.Left + FRows[i].TitleLbl.Width + 10;
      end;
    end;
  finally
    FUpdatingToggles := False;
  end;

  // Update right-hand details sidebar
  if FIsGlobalMode then
  begin
    FSideOriginHdr.Caption := rsHubScope;
    FSideOriginVal.Caption := rsHubScopeDesc;
    FSideFolderHdr.Visible := False;
    FSideFolderVal.Visible := False;
    FSideOpenFolderBtn.Visible := False;
    FSidePrefixHdr.Visible := False;
    FSideOpenPrefixBtn.Visible := False;
    FSideModsHdr.Visible := False;
    FSideModsVal.Visible := False;
    FSideUninstallBtn.Visible := False;
    FSideExtraHdr.Visible := True;
    FSideExtraVal.Visible := True;
    FSideExtraVal.Caption := Format(rsHubCustomGamesCount, [CountCustomizedGames]);
  end
  else
  begin
    FSideOriginHdr.Caption := rsHubSource;
    FSideOriginVal.Caption := ReadActiveGameSourceText;
    FSideFolderHdr.Visible := True;
    FSideFolderVal.Visible := True;
    FSideOpenFolderBtn.Visible := True;
    FSideFolderHdr.Caption := rsHubInstallFolder;
    if FForm.FActiveGamePath <> '' then
      FSideFolderVal.Caption := FForm.FActiveGamePath
    else
      FSideFolderVal.Caption := '-';
    FSideOpenFolderBtn.Caption := rsHubOpenFolder;
    FSideOpenFolderBtn.Enabled := (FForm.FActiveGamePath <> '') and DirectoryExists(FForm.FActiveGamePath);

    FSidePrefixHdr.Visible := True;
    FSideOpenPrefixBtn.Visible := True;
    FSideOpenPrefixBtn.Enabled := ResolvePrefixPath <> '';

    FSideModsHdr.Visible := True;
    FSideModsVal.Visible := True;
    ModDlls := FindInstalledModDlls(FForm.FActiveGamePath);
    if ModDlls <> '' then
    begin
      FSideModsVal.Caption := Format(rsHubModsDetected, [ModDlls]);
      FSideModsVal.Font.Color := RGBToColor(74, 222, 128);
      FSideUninstallBtn.Visible := True;
    end
    else
    begin
      FSideModsVal.Caption := rsHubModsNone;
      FSideModsVal.Font.Color := GetMutedTextColor;
      FSideUninstallBtn.Visible := False;
    end;

    FSideExtraHdr.Visible := False;
    FSideExtraVal.Visible := False;
  end;

  FForm.FLaunchCommand := FForm.GetLaunchCommand;
  ReflowLayout;
end;

procedure TGameHubHelper.SyncContainerScrollPos;
{$IFDEF LCLqt6}
var
  ScrollY: Integer;
begin
  if Assigned(FHubScrollBox) and Assigned(FHubContainer) and
     FHubScrollBox.HandleAllocated and FHubContainer.HandleAllocated and
     (TQtWidget(FHubScrollBox.Handle) is TQtCustomControl) and
     Assigned(TQtCustomControl(FHubScrollBox.Handle).verticalScrollBar) then
  begin
    ScrollY := TQtCustomControl(FHubScrollBox.Handle).verticalScrollBar.getValue;
    QWidget_move(TQtWidget(FHubContainer.Handle).Widget, 0, -ScrollY);
  end;
end;
{$ELSE}
begin
end;
{$ENDIF}

procedure TGameHubHelper.ReflowLayout;
var
  TotalW, LeftW, RightW, BodyTop, Y, s, i, RowW, ToggleW, RightY, CmdBoxH: Integer;
  Stacked, HasVisibleInSec: Boolean;
  HeroTextX: Integer;
begin
  if (not Assigned(FHubScrollBox)) or (not Assigned(FHubContainer)) or FInReflow then Exit;
  FInReflow := True;
  FHubContainer.DisableAutoSizing;
  {$IFDEF LCLqt6}
  if FHubContainer.HandleAllocated then
    QWidget_setUpdatesEnabled(TQtWidget(FHubContainer.Handle).Widget, False);
  {$ENDIF}
  try
  TotalW := Max(360, FHubScrollBox.ClientWidth);

  // Hero layout
  FHeroPaintBox.SetBounds(0, 0, TotalW, HUB_HERO_H);
  FSourcePillPanel.Left := TotalW - FSourcePillPanel.Width - HUB_PAD_X;

  HeroTextX := HUB_PAD_X;
  FHeroTitleLbl.SetBounds(HeroTextX, 60, Max(120, TotalW - HeroTextX - HUB_PAD_X), 38);
  FStatusBadgePanel.Left := HeroTextX;
  FStatusBadgePanel.Top := 102;
  FHeroSubtitleLbl.Left := FStatusBadgePanel.Left + FStatusBadgePanel.Width + 10;
  FHeroSubtitleLbl.Top := 107;
  FHeroPrimaryBtn.Left := HeroTextX;
  FHeroPrimaryBtn.Top := 142;
  FHeroCloneBtn.Left := FHeroPrimaryBtn.Left + FHeroPrimaryBtn.Width + 10;
  FHeroCloneBtn.Top := 142;
  if FHeroCloneBtn.Visible then
    FHeroRevertBtn.Left := FHeroCloneBtn.Left + FHeroCloneBtn.Width + 10
  else
    FHeroRevertBtn.Left := FHeroPrimaryBtn.Left + FHeroPrimaryBtn.Width + 10;
  FHeroRevertBtn.Top := 142;

  // Body layout
  BodyTop := HUB_HERO_H + 18;
  Stacked := TotalW < HUB_STACK_BREAKPOINT;

  if Stacked then
  begin
    LeftW := TotalW - HUB_PAD_X * 2;
    RightW := LeftW;
  end
  else
  begin
    RightW := HUB_RIGHT_W;
    LeftW := Max(320, TotalW - HUB_PAD_X * 2 - RightW - 28);
  end;

  FBodyPanel.Left := 0;
  FBodyPanel.Top := BodyTop;
  FBodyPanel.Width := TotalW;

  FLeftColPanel.Left := HUB_PAD_X;
  FLeftColPanel.Top := 0;
  FLeftColPanel.Width := LeftW;

  FListHintLbl.Left := Max(0, LeftW - FListHintLbl.Width);

  Y := 24;
  for s := 0 to 3 do
  begin
    HasVisibleInSec := False;
    for i := 0 to 6 do
      if (FRows[i].SectionIdx = s) and FRows[i].VisibleInHub then
        HasVisibleInSec := True;

    FSectionLabels[s].Visible := HasVisibleInSec;
    if not HasVisibleInSec then Continue;

    FSectionLabels[s].Left := 0;
    FSectionLabels[s].Top := Y;
    Inc(Y, 22);

    for i := 0 to 6 do
    begin
      if (FRows[i].SectionIdx <> s) or (not FRows[i].VisibleInHub) then Continue;
      RowW := LeftW;
      FRows[i].RowPanel.SetBounds(0, Y, RowW, HUB_ROW_H);

      FRows[i].ChevronLbl.Left := RowW - 24;
      FRows[i].ChevronLbl.Top := (HUB_ROW_H - 24) div 2;
      ToggleW := FRows[i].Toggle.GetOptimalWidth;
      FRows[i].Toggle.Width := ToggleW;
      FRows[i].Toggle.Left := RowW - 28 - ToggleW - 10;
      FRows[i].Toggle.Top := (HUB_ROW_H - FRows[i].Toggle.Height) div 2;

      if FRows[i].BadgePanel.Visible then
        FRows[i].BadgePanel.Left := FRows[i].TitleLbl.Left + FRows[i].TitleLbl.Width + 10;
      FRows[i].SummaryLbl.Width := Max(80, FRows[i].Toggle.Left - 72);
      Inc(Y, HUB_ROW_H + 8);
    end;
    Inc(Y, 10);
  end;
  FLeftColPanel.Height := Y;

  // Right sidebar layout
  if Stacked then
  begin
    FRightDivider.SetBounds(HUB_PAD_X, Y + 8, RightW, 1);
    FRightColPanel.SetBounds(HUB_PAD_X, Y + 22, RightW, 420);
  end
  else
  begin
    FRightDivider.SetBounds(HUB_PAD_X + LeftW + 14, 0, 1, Max(Y, 380));
    FRightColPanel.SetBounds(HUB_PAD_X + LeftW + 28, 0, RightW, Max(Y, 420));
  end;

  RightY := 0;
  FSideOriginHdr.SetBounds(0, RightY, RightW, 16); Inc(RightY, 17);
  FSideOriginVal.SetBounds(0, RightY, RightW, 22); Inc(RightY, 30);

  if FSideFolderHdr.Visible then
  begin
    FSideFolderHdr.SetBounds(0, RightY, RightW, 16); Inc(RightY, 17);
    FSideFolderVal.SetBounds(0, RightY, RightW, 34); Inc(RightY, 36);
    FSideOpenFolderBtn.SetBounds(0, RightY, RightW, 30); Inc(RightY, 42);
  end;

  if FSidePrefixHdr.Visible then
  begin
    FSidePrefixHdr.SetBounds(0, RightY, RightW, 16); Inc(RightY, 18);
    FSideOpenPrefixBtn.SetBounds(0, RightY, RightW, 30); Inc(RightY, 42);
  end;

  if FSideModsHdr.Visible then
  begin
    FSideModsHdr.SetBounds(0, RightY, RightW, 16); Inc(RightY, 17);
    FSideModsVal.SetBounds(0, RightY, RightW, 30); Inc(RightY, 32);
    if FSideUninstallBtn.Visible then
    begin
      FSideUninstallBtn.SetBounds(0, RightY, RightW, 30); Inc(RightY, 42);
    end
    else
      Inc(RightY, 8);
  end;

  FSideFoldersHdr.SetBounds(0, RightY, RightW, 16); Inc(RightY, 18);
  FSideOpenConfigBtn.SetBounds(0, RightY, RightW, 30); Inc(RightY, 36);
  FSideOpenLogBtn.SetBounds(0, RightY, RightW, 30); Inc(RightY, 42);

  if FSideExtraHdr.Visible then
  begin
    FSideExtraHdr.SetBounds(0, RightY, RightW, 16); Inc(RightY, 18);
    FSideExtraVal.SetBounds(0, RightY, RightW, 22); Inc(RightY, 28);
  end;

  FRightColPanel.Height := RightY + 12;
  if Stacked then
    FBodyPanel.Height := Y + 22 + FRightColPanel.Height + 24
  else
    FBodyPanel.Height := Max(Y, FRightColPanel.Height) + 24;

  FHubContainer.SetBounds(0, 0, TotalW, Max(FHubScrollBox.ClientHeight, BodyTop + FBodyPanel.Height));
  FLastHubClientW := FHubScrollBox.ClientWidth;
  finally
    {$IFDEF LCLqt6}
    if FHubContainer.HandleAllocated then
      QWidget_setUpdatesEnabled(TQtWidget(FHubContainer.Handle).Widget, True);
    {$ENDIF}
    FHubContainer.EnableAutoSizing;
    FInReflow := False;
    SyncContainerScrollPos;
  end;
end;

procedure TGameHubHelper.HubScrollBoxResize(Sender: TObject);
begin
  if GSuppressLayoutReflow then Exit;
  if (not Assigned(FHubScrollBox)) or (not FHubScrollBox.Visible) then Exit;
  if Abs(FHubScrollBox.ClientWidth - FLastHubClientW) <= 1 then Exit;
  ReflowLayout;
end;

procedure TGameHubHelper.BackBtnClick(Sender: TObject);
begin
  // FNavActive is already 0 inside the Hub, so gamesLabelClick(nil) cleanly
  // exits game mode (restoring Global context + hiding the game thumbnail),
  // hides the Hub, updates Library counts/filters, and shows the cached grid.
  FForm.gamesLabelClick(nil);
end;

procedure TGameHubHelper.ApplyClick(Sender: TObject);
begin
  FForm.FLaunchCommand := FForm.GetLaunchCommand;
  FForm.DockFinishClick(nil);
end;

procedure TGameHubHelper.OpenConfigFolderClick(Sender: TObject);
var
  Dir: string;
begin
  Dir := FForm.GetGameConfigDir(IfThen(FIsGlobalMode, '', FForm.FActiveGameName));
  if not DirectoryExists(Dir) then
    ForceDirectories(Dir);
  if DirectoryExists(Dir) then
    ExecuteShellCommand('xdg-open ' + ShellQuote(Dir) + ' >/dev/null 2>&1 &');
end;

procedure TGameHubHelper.OpenLogFolderClick(Sender: TObject);
begin
  FForm.openLogFileMenuItemClick(nil);
end;

procedure TGameHubHelper.CloneGlobalClick(Sender: TObject);
begin
  if FIsGlobalMode then
  begin
    FForm.gamesLabelClick(nil);
    Exit;
  end;

  if FForm.FActiveGameName = '' then Exit;
  if FForm.IsActiveGameUsingCustomProfile then
  begin
    if MessageDlg('GOverlay', Format(rsHubCloneConfirm, [FForm.FActiveGameName]),
         mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Exit;
  end;

  if FForm.CloneGlobalConfigToGame(FForm.FActiveGameName, FForm.FActiveGamePath) then
  begin
    FForm.LoadGameToggleStates;
    if Assigned(FForm.FGamesHelper) then
      TGamesTabHelper(FForm.FGamesHelper).UpdateGameCardBadge(FForm.FActiveGameName);
    FForm.FLaunchCommand := FForm.GetLaunchCommand;
    RefreshHub;
  end;
end;

procedure TGameHubHelper.RevertGlobalClick(Sender: TObject);
begin
  if FIsGlobalMode or (FForm.FActiveGameName = '') then Exit;
  FForm.UseGlobalBtnClick(nil);
  FForm.FLaunchCommand := FForm.GetLaunchCommand;
  RefreshHub;
end;

procedure TGameHubHelper.OpenFolderClick(Sender: TObject);
var
  Dir: string;
begin
  if FIsGlobalMode then
    Dir := TConfigManager.GetGoverlayFolder
  else
    Dir := FForm.FActiveGamePath;
  if (Dir <> '') and DirectoryExists(Dir) then
    ExecuteShellCommand('xdg-open ' + ShellQuote(Dir) + ' >/dev/null 2>&1 &');
end;

function TGameHubHelper.ResolvePrefixPath: string;
var
  HomeDir, Candidate: string;
  p: Integer;
begin
  Result := '';
  if FForm.FActiveGameAppId = '' then Exit;

  // 1. Same Steam library as the game installation path (supports secondary libraries)
  if FForm.FActiveGamePath <> '' then
  begin
    p := Pos('/common/', FForm.FActiveGamePath);
    if p > 0 then
    begin
      Candidate := Copy(FForm.FActiveGamePath, 1, p - 1) + '/compatdata/' + FForm.FActiveGameAppId + '/pfx';
      if DirectoryExists(Candidate) then Exit(Candidate);
      Candidate := Copy(FForm.FActiveGamePath, 1, p - 1) + '/compatdata/' + FForm.FActiveGameAppId;
      if DirectoryExists(Candidate) then Exit(Candidate);
    end;
  end;

  // 2. Default Steam libraries
  HomeDir := IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME'));
  Candidate := HomeDir + '.local/share/Steam/steamapps/compatdata/' + FForm.FActiveGameAppId + '/pfx';
  if DirectoryExists(Candidate) then Exit(Candidate);
  Candidate := HomeDir + '.steam/steam/steamapps/compatdata/' + FForm.FActiveGameAppId + '/pfx';
  if DirectoryExists(Candidate) then Exit(Candidate);
  Candidate := HomeDir + '.var/app/com.valvesoftware.Steam/.local/share/Steam/steamapps/compatdata/' + FForm.FActiveGameAppId + '/pfx';
  if DirectoryExists(Candidate) then Exit(Candidate);
end;

procedure TGameHubHelper.OpenPrefixClick(Sender: TObject);
var
  PrefixDir: string;
begin
  PrefixDir := ResolvePrefixPath;
  if PrefixDir <> '' then
    ExecuteShellCommand('xdg-open ' + ShellQuote(PrefixDir) + ' >/dev/null 2>&1 &');
end;

procedure TGameHubHelper.UninstallModsClick(Sender: TObject);
var
  GameCfgDir, UninstallerBin: string;
begin
  if FForm.FActiveGameName = '' then Exit;
  if MessageDlg(rsUninstallChangesTitle,
       Format(rsUninstallChangesPrompt, [FForm.FActiveGameName]),
       mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Exit;

  GameCfgDir := IncludeTrailingPathDelimiter(FForm.GetGameConfigDir(FForm.FActiveGameName));
  UninstallerBin := GameCfgDir + 'bgmod-uninstaller';
  if FileExists(UninstallerBin) and (FForm.FActiveGamePath <> '') then
  begin
    ExecuteShellCommand(
      'BGMOD_CONFIG_DIR=' + ShellQuote(GameCfgDir) + ' ' +
      'BGMOD_BACKUPS_DIR=' + ShellQuote(IncludeTrailingPathDelimiter(TConfigManager.GetHostDataDir) + 'goverlay/backups/' + SanitizeFileName(FForm.FActiveGameName)) + ' ' +
      'STEAM_COMPAT_INSTALL_PATH=' + ShellQuote(FForm.FActiveGamePath) + ' ' +
      ShellQuote(UninstallerBin) + ' -- 2>/dev/null');
    ExecuteShellCommand(
      'BGMOD_CONFIG_DIR=' + ShellQuote(GameCfgDir) + ' ' +
      'BGMOD_BACKUPS_DIR=' + ShellQuote(GameCfgDir + 'backups') + ' ' +
      'STEAM_COMPAT_INSTALL_PATH=' + ShellQuote(FForm.FActiveGamePath) + ' ' +
      ShellQuote(UninstallerBin) + ' -- 2>/dev/null');
  end;
  RefreshHub;
end;

procedure TGameHubHelper.RowToggleChange(Sender: TObject);
var
  Idx: Integer;
begin
  if FUpdatingToggles or (not (Sender is TToggleSwitch)) then Exit;
  Idx := TToggleSwitch(Sender).Tag;
  if (Idx < 0) or (Idx > High(FRows)) then Exit;
  WriteToolFlag(FRows[Idx].ToolKey, TToggleSwitch(Sender).Checked);
end;

procedure TGameHubHelper.RowBodyClick(Sender: TObject);
var
  Idx: Integer;
begin
  if not (Sender is TControl) then Exit;
  Idx := TControl(Sender).Tag;
  if (Idx < 0) or (Idx > High(FRows)) then Exit;
  NavigateToTool(FRows[Idx].ToolKey);
end;

procedure TGameHubHelper.RowMouseEnter(Sender: TObject);
var
  Idx: Integer;
begin
  if not (Sender is TControl) then Exit;
  Idx := TControl(Sender).Tag;
  if (Idx >= 0) and (Idx <= High(FRows)) then
    ApplyRowCardStyle(Idx, True);
end;

procedure TGameHubHelper.RowMouseLeave(Sender: TObject);
var
  Idx: Integer;
  Pt: TPoint;
begin
  if not (Sender is TControl) then Exit;
  Idx := TControl(Sender).Tag;
  if (Idx < 0) or (Idx > High(FRows)) then Exit;
  Pt := FRows[Idx].RowPanel.ScreenToClient(Mouse.CursorPos);
  if PtInRect(FRows[Idx].RowPanel.ClientRect, Pt) then Exit;
  ApplyRowCardStyle(Idx, False);
end;

procedure TGameHubHelper.NavigateToTool(AKey: THubToolKey);
var
  BgPath: string;
  Ini: TIniFile;
  GoVkBasalt: Boolean;
begin
  HideHub;
  case AKey of
    htkMangoHud:
      FForm.mangohudLabelClick(nil);
    htkUpscaler:
      begin
        FForm.optiscalerLabelClick(nil);
        if Assigned(FForm.optiscalerTabSheet) and FForm.optiscalerTabSheet.TabVisible then
          FForm.goverlayPageControl.ActivePage := FForm.optiscalerTabSheet;
      end;
    htkFrameGen:
      begin
        FForm.optiscalerLabelClick(nil);
        if Assigned(FForm.losslessScalingTabSheet) and FForm.losslessScalingTabSheet.TabVisible then
          FForm.goverlayPageControl.ActivePage := FForm.losslessScalingTabSheet;
      end;
    htkVkNemu:
      begin
        FForm.optiscalerLabelClick(nil);
        if Assigned(FForm.frameLimiterTabSheet) and FForm.frameLimiterTabSheet.TabVisible then
        begin
          FForm.goverlayPageControl.ActivePage := FForm.frameLimiterTabSheet;
          FForm.frameLimiterTabSheetShow(nil);
          FForm.TriggerTabEntranceAnimation;
        end;
      end;
    htkPostProc:
      begin
        GoVkBasalt := False;
        BgPath := GetBgmodConfPath;
        if FileExists(BgPath) then
        begin
          Ini := TIniFile.Create(BgPath);
          try
            GoVkBasalt := (Ini.ReadString('Config', 'GOVERLAY_VKBASALT', '0') = '1') or
                          (Ini.ReadString('Config', 'GOVERLAY_VKPOST', '0') = '1');
          finally
            Ini.Free;
          end;
        end;
        FForm.vkbasaltLabelClick(nil);
        if GoVkBasalt and Assigned(FForm.vkbasaltTabSheet) and FForm.vkbasaltTabSheet.TabVisible then
          FForm.goverlayPageControl.ActivePage := FForm.vkbasaltTabSheet
        else if Assigned(FForm.reshadeTabSheet) and FForm.reshadeTabSheet.TabVisible then
          FForm.goverlayPageControl.ActivePage := FForm.reshadeTabSheet;
      end;
    htkVkSumi:
      begin
        FForm.vkbasaltLabelClick(nil);
        if Assigned(FForm.vksumiTabSheet) and FForm.vksumiTabSheet.TabVisible then
          FForm.goverlayPageControl.ActivePage := FForm.vksumiTabSheet;
      end;
    htkTweaks:
      FForm.tweaksLabelClick(nil);
  end;
end;

end.
