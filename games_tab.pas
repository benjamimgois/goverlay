unit games_tab;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, process, Forms, Controls, Graphics, Dialogs, ExtCtrls, Math,
  unix, BaseUnix, StdCtrls, Spin, ComCtrls, Buttons, ActnList, Menus,
  LCLtype, Clipbrd, LCLIntf, IniFiles, FileUtil, StrUtils, Types, fpjson,
  jsonparser, themeunit, systemdetector, constants, bgmod_resources, hintsunit,
  configmanager, IntfGraphics, LazCanvas, FPImage, FPCanvas, ExtInterpolation, Grids, overlayunit, overlay_config, apputils, overlay_utils, goverlay_strings, game_discovery;

const
  CARD_W      = 150;
  CARD_H      = 215;
  CARD_IMG_H  = 215;
  GRAD_H      = 55;
  CARD_MARGIN = 8;
  SEL_EXPAND  = 3;
  LIB_HERO_H   = 200;
  LIB_FILTER_H = 44;

type
  TGameLibraryFilter = (glfAll, glfSteam, glfHeroic, glfFaugus, glfLocal, glfCustomized);

  TFilterAnimKind = (fakExit, fakMove, fakEnter);

  TFilterAnimItem = record
    Card: TPanel;
    Kind: TFilterAnimKind;
    FromLeft, FromTop: Integer;
    ToLeft, ToTop: Integer;
    DelayMs: Integer;
    Done: Boolean;
  end;

  TNonSteamCoverItem = record
    GameName:  string;
    SubPath:   string;
    CachePath: string;
    CardIndex: Integer;
  end;
  TNonSteamCoverItemArray = array of TNonSteamCoverItem;

  TPortMapping = record
    PortName: string;
    GameName: string;
  end;

  TGamesTabHelper = class;

  TGameDiscoveryThread = class(TThread)
  private
    FHelper: TGamesTabHelper;
    FForm: Tgoverlayform;
    FDisplayGames: TGameDiscoveryArray;
    procedure DoDeliverResults;
  protected
    procedure Execute; override;
  public
    constructor Create(AHelper: TGamesTabHelper; AForm: Tgoverlayform);
  end;

  TCoverDownloadThread = class(TThread)
  private
    FAppIDs:   TStringList;
    FImages:   TList;
    FCacheDir: string;
    FForm:     Tgoverlayform;
    FCurrentImage: TImage;
    FCurrentPath:  string;
    procedure DoUpdateImage;
    procedure DoGenerateFallback;
  protected
    procedure Execute; override;
  public
    constructor Create(AAppIDs: TStringList; AImages: TList;
                       const ACacheDir: string; AForm: Tgoverlayform);
    destructor Destroy; override;
  end;

  TNonSteamCoverThread = class(TThread)
  private
    FItems:     array of TNonSteamCoverItem;
    FForm:      Tgoverlayform;
    FCurrentCardIdx: Integer;
    FCurrentPath:    string;
    FCurrentIsFallback: Boolean;
    procedure DoUpdateImage;
    procedure DoGenerateFallback;
  protected
    procedure Execute; override;
  public
    constructor Create(const AItems: array of TNonSteamCoverItem;
                       AForm: Tgoverlayform);
  end;

  TGamesTabHelper = class
  private
    FForm: Tgoverlayform;
    FModMarkerCache: TStringList;
    FBadgeIconCache: TStringList;
    FPreDiscoveredGames: TGameDiscoveryArray;
    FHasPreDiscoveredGames: Boolean;
    FBuildGames: TGameDiscoveryArray;
    FBuildIndex: Integer;
    FBuildCardsPerRow: Integer;
    FBuildRowMargin: Integer;
    FBuildHomeDir: string;
    FBuildCacheDir: string;
    FBuildNonSteamCacheDir: string;
    FBuildPendingIDs: TStringList;
    FBuildPendingImages: TList;
    FBuildPendingItems: TNonSteamCoverItemArray;
    FBuildPendingCount: Integer;
    FCardBuildGen: PtrInt;
    FIsBuildingCards: Boolean;
    // Library hero banner & dynamic filter pills
    FLibraryHeroPanel: TPanel;
    FLibraryHeroPaintBox: TPaintBox;
    FLibraryHeroBmp: TBitmap;
    FLibraryHeroCompBmp: TBitmap;
    FLibHeroCompW, FLibHeroCompH: Integer;
    FLibHeroCompTheme: TThemeMode;
    FLibHeroTitleLbl: TLabel;
    FLibHeroSubLbl: TLabel;
    FFilterBarPanel: TPanel;
    FActiveFilter: TGameLibraryFilter;
    FFilterPills: array[TGameLibraryFilter] of TPanel;
    FFilterLabels: array[TGameLibraryFilter] of TLabel;
    FFilterCounts: array[TGameLibraryFilter] of Integer;
    FCardSources: array of TGameSource;
    FCardNames: TStringList;
    // Pinned Global profile card (kept separate from FCardPanels so discovery,
    // refresh, badge updates, and counts never treat it as a game).
    FGlobalCardPanel: TPanel;
    FGlobalCardImg: TImage;
    FGlobalCardBmp: TBitmap;
    FGlobalOrigCover: TLazIntfImage;
    // Card-to-sidebar fly animation
    FFlyCardImg: TImage;
    FFlyTimer: TTimer;
    FFlyStartTick: QWord;
    FFlyFromRect, FFlyToRect: TRect;
    FFlyActive: Boolean;
    // Library filter pill reflow animation (exit / move / enter)
    FFilterAnimTimer: TTimer;
    FFilterAnimStartTick: QWord;
    FFilterAnimItems: array of TFilterAnimItem;
    FFilterAnimTargetPanelH: Integer;
    FFilterAnimActive: Boolean;
    procedure InitGlobalCard;
    procedure GlobalCardClick(Sender: TObject);
    procedure StartGlobalCardFlyAnimation(const AFromRect: TRect);
    procedure FlyTimerTick(Sender: TObject);
    procedure SetCardVisualBounds(ACard: TPanel; ALeft, ATop, AWidth, AHeight: Integer);
    procedure CancelFilterAnimation;
    procedure FilterAnimTimerTick(Sender: TObject);
    function  GetLibraryBgColor: TColor;
    procedure InitLibraryHeroAndFilters;
    procedure RebuildLibraryHeroComposite(W, H: Integer);
    procedure LibraryHeroPaint(Sender: TObject);
    procedure FilterPillPaint(Sender: TObject);
    procedure FilterPillClick(Sender: TObject);
    function  MatchesLibraryFilter(AIndex: Integer; AFilter: TGameLibraryFilter): Boolean;
    procedure LayoutLibraryHeroAndFilters(AScrollW: Integer);
    function  GetGridTopOffset: Integer;
    function  LoadCachedBadgeIcon(const AIconPath: string; ATargetImg: TImage): Boolean;
    procedure CreateSingleGameCard(const AGame: TGameDiscoveryItem;
      AIndex, ACardsPerRow, ARowMargin: Integer;
      const AHomeDir, ACacheDir, ANonSteamCacheDir: string;
      APendingIDs: TStringList; APendingImages: TList;
      var APendingItems: TNonSteamCoverItemArray; var APendingCount: Integer);
  public
    constructor Create(AForm: Tgoverlayform);
    destructor Destroy; override;

    procedure InvalidateModMarkerCache(const AGamePath: string = '');
    function  HasInstalledModMarkers(const AGameName, AGamePath: string): Boolean;
    
    procedure InitGamesTab;
    procedure DiscoverSteamGames(var AGames: TGameDiscoveryArray);
    procedure DiscoverSteamShortcuts(var AGames: TGameDiscoveryArray);
    procedure DiscoverHeroicGames(var AGames: TGameDiscoveryArray);
    procedure DiscoverFaugusGames(var AGames: TGameDiscoveryArray);
    procedure DiscoverNonSteamGames(var AGames: TGameDiscoveryArray);
    procedure SortDiscoveredGames(var AGames: TGameDiscoveryArray);
    procedure StartBackgroundDiscovery;
    procedure DiscoveryThreadTerminated(Sender: TObject);
    procedure OnDiscoveryComplete(const AGames: TGameDiscoveryArray);
    procedure EnsureGamesLoadedOnTabOpen;
    procedure StartChunkedCardBuild(const AGames: TGameDiscoveryArray);
    procedure BuildNextGameCardsBatch(AGen: PtrInt);
    procedure CancelPendingGameLoads;
    procedure LoadSteamGames;
    procedure LoadNonSteamFolders(var ACardIndex: Integer; const ACardsPerRow, ARowMargin: Integer);
    procedure CoverThreadTerminated(Sender: TObject);
    procedure DrawCardRibbon(Bmp: TBitmap; BadgeMask: Integer);
    function  SearchSteamStoreGame(const AGameName: string; out AAppId: string): Boolean;
    function  DownloadSteamCover(const AAppId, ACachePath: string): Boolean;
    function  SearchWebCover(const AGameName, ACachePath: string): Boolean;
    procedure RefreshGameCardsAsync(Data: PtrInt);
    procedure LoadGlobalThumb;
    procedure ShowGameThumb(ACard: TPanel);
    procedure ApplyCardBrightness(ACard: TPanel; BrightFactor: Integer);
    procedure ApplyAllCardsDim;
    procedure GameCardClick(Sender: TObject);
    procedure GameCardUninstallClick(Sender: TObject);
    procedure GameCardMouseEnter(Sender: TObject);
    procedure GameCardMouseLeave(Sender: TObject);
    procedure GameCardMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    function  GetCardPanel(AControl: TControl): TPanel;
    procedure ShowGameCardMenu(ACardPanel: TPanel; const AScreenPos: TPoint);
    procedure GameCardMenuButtonClick(Sender: TObject);
    procedure CreateActionPanel(CardPanel: TPanel);
    procedure GameHoverFolderClick(Sender: TObject);
    procedure GameHoverPrefixClick(Sender: TObject);
    procedure GameHoverUninstallClick(Sender: TObject);
    procedure GameCardOpenFolderClick(Sender: TObject);
    procedure GameCardOpenPrefixClick(Sender: TObject);
    procedure AddNonSteamFolderClick(Sender: TObject);
    procedure AddFolderMenuItemClick(Sender: TObject);
    procedure RefreshLibraryMenuItemClick(Sender: TObject);
    procedure RemoveFolderMenuItemClick(Sender: TObject);
    procedure ShowRemoveFoldersMenu(Sender: TObject; X, Y: Integer);
    procedure ShowGamesPopupMenu;
    procedure GamesScrollBoxResize(Sender: TObject);
    procedure GamesEmptySpaceClick(Sender: TObject);
    procedure RefreshGameCards;
    procedure ReflowGamesGrid;
    procedure UpdateGameCardBadge(const AGameName: string);
    procedure StartCardFlyAnimation(const AFromRect: TRect);
    procedure CancelCardFlyAnimation;
    procedure UpdateLibraryHeaderAndFilters;
    procedure ApplyLibraryFilter(AAnimate: Boolean = False);
    procedure ApplyTheme;
    function  CloneGlobalConfigToGame(const AGameName: string; const AGamePath: string = ''): Boolean;
    procedure GameCardCloneGlobalClick(Sender: TObject);
    procedure GameCardGameSpecificClick(Sender: TObject);
    procedure GameCardSetCoverClick(Sender: TObject);
    procedure GameCardSetCoverUrlClick(Sender: TObject);
    procedure GameCardResetCoverClick(Sender: TObject);
    function  GetCardGameInfo(ACard: TPanel; out AGameName, ASubPath, AAppId: string): Boolean; overload;
    function  GetCardGameInfo(ACard: TPanel; out AGameName, ASubPath: string): Boolean; overload;
    procedure UpdateCardCoverImage(ACard: TPanel; const ACoverPath: string);
  end;

procedure ProcessCoverBitmap(Bmp: TBitmap; GradH: Integer);
procedure GenerateFallbackCover(const APath: string; AForm: Tgoverlayform);
procedure DrawCoverAspectFill(ADstBmp: TBitmap; AGraphic: TGraphic);
function FindCustomCover(const AAppId, AGameName: string; out ACoverPath: string): Boolean;
function LoadPictureByMagic(APicture: TPicture; const AFilePath: string): Boolean;
function ResolveNonSteamLocalCover(const AGameName, ASubPath: string;
  out ACoverPath: string): Boolean;
function NormalizeAppImageName(const AFileName: string): string;
function ResolveUnofficialPortName(const AGameName: string): string;

implementation

uses
  {$IFDEF LCLqt6}
  qt6, qtwidgets,
  {$ENDIF}
  lossless_scaling_tab, optiscaler_tab, game_hub;

function NormalizeAppImageName(const AFileName: string): string;
var
  BaseName: string;
  i, p: Integer;
  LowerBase: string;
begin
  BaseName := ChangeFileExt(AFileName, ''); // Strip extension (e.g. .appimage)
  LowerBase := LowerCase(BaseName);
  
  // Find common architecture/platform suffixes
  p := Pos('-linux', LowerBase);
  if p > 0 then BaseName := Copy(BaseName, 1, p - 1);
  
  LowerBase := LowerCase(BaseName);
  p := Pos('_linux', LowerBase);
  if p > 0 then BaseName := Copy(BaseName, 1, p - 1);

  LowerBase := LowerCase(BaseName);
  p := Pos('-x86_64', LowerBase);
  if p > 0 then BaseName := Copy(BaseName, 1, p - 1);
  
  LowerBase := LowerCase(BaseName);
  p := Pos('_x86_64', LowerBase);
  if p > 0 then BaseName := Copy(BaseName, 1, p - 1);

  LowerBase := LowerCase(BaseName);
  p := Pos('-x64', LowerBase);
  if p > 0 then BaseName := Copy(BaseName, 1, p - 1);

  // Strip trailing version suffixes like -v1.4.1 or -1.4.1
  LowerBase := LowerCase(BaseName);
  for i := Length(LowerBase) downto 2 do
  begin
    if (LowerBase[i] in ['0'..'9']) and (LowerBase[i-1] = '.') then
      Continue;
    if (LowerBase[i] = '.') and (LowerBase[i-1] in ['0'..'9']) then
      Continue;
    if (LowerBase[i] in ['0'..'9']) and (LowerBase[i-1] = 'v') and (i >= 3) and (LowerBase[i-2] in ['-', '_']) then
    begin
      BaseName := Copy(BaseName, 1, i - 3);
      Break;
    end;
    if (LowerBase[i] in ['0'..'9']) and (LowerBase[i-1] in ['-', '_']) then
    begin
      BaseName := Copy(BaseName, 1, i - 2);
      Break;
    end;
  end;
  
  Result := Trim(BaseName);
  if Result = '' then
    Result := ChangeFileExt(AFileName, ''); // Fallback to raw filename without extension if empty
end;

const
  STATIC_PORT_MAPPINGS: array[0..38] of TPortMapping = (
    (PortName: 'zelda3'; GameName: 'The Legend of Zelda: A Link to the Past'),
    (PortName: 'ship of harkinian'; GameName: 'The Legend of Zelda: Ocarina of Time'),
    (PortName: '2 ship 2 harkinian'; GameName: 'The Legend of Zelda: Majora''s Mask'),
    (PortName: 'zelda64recomp'; GameName: 'The Legend of Zelda: Ocarina of Time'),
    (PortName: 'dusklight'; GameName: 'The Legend of Zelda: Twilight Princess'),
    (PortName: 'courage reborn'; GameName: 'The Legend of Zelda: Twilight Princess'),
    (PortName: 'smw'; GameName: 'Super Mario World'),
    (PortName: 'sm'; GameName: 'Super Metroid'),
    (PortName: 'mariokart64recomp'; GameName: 'Mario Kart 64'),
    (PortName: 'perfect_dark'; GameName: 'Perfect Dark'),
    (PortName: 'opengoal'; GameName: 'Jak and Daxter'),
    (PortName: 'spacecadetpinball'; GameName: '3D Pinball for Windows - Space Cadet'),
    (PortName: 'cannonball'; GameName: 'Outrun'),
    (PortName: 'dethrace'; GameName: 'Carmageddon'),
    (PortName: 'openmw'; GameName: 'The Elder Scrolls III: Morrowind'),
    (PortName: 'openrct2'; GameName: 'RollerCoaster Tycoon 2'),
    (PortName: 'daggerfall-unity'; GameName: 'The Elder Scrolls II: Daggerfall'),
    (PortName: 'sa2'; GameName: 'Sonic Advance 2'),
    (PortName: 'tmc'; GameName: 'The Legend of Zelda: The Minish Cap'),
    (PortName: 'forest'; GameName: 'Animal Crossing'),
    (PortName: 'pokeplatinum'; GameName: 'Pokémon Platinum'),
    (PortName: 'metaforce'; GameName: 'Metroid Prime'),
    (PortName: 'psydoom'; GameName: 'Doom'),
    (PortName: 'pt for pc'; GameName: 'PT'),
    (PortName: 'rec98'; GameName: 'Touhou 1 - The Highly Responsive to Prayers'),
    (PortName: 'rsdkv5-decompilation'; GameName: 'Sonic Mania'),
    (PortName: 'sonic 3: angel island revisited'; GameName: 'Sonic 3 & Knuckles'),
    (PortName: 'wipeout phantom edition'; GameName: 'Wipeout'),
    (PortName: 'wipeout rewrite'; GameName: 'Wipeout'),
    (PortName: 'star fox 64 recomp'; GameName: 'Star Fox 64'),
    (PortName: 'superman 64 recomp'; GameName: 'Superman: The New Superman Adventures'),
    (PortName: 'dk64 recompiled'; GameName: 'Donkey Kong 64'),
    (PortName: 'banjorecomp'; GameName: 'Banjo-Kazooie'),
    (PortName: 'lighthouse'; GameName: 'Banjo-Kazooie'),
    (PortName: 'fable2recomp'; GameName: 'Fable 2'),
    (PortName: 'openmbu'; GameName: 'Marble Blast Ultra'),
    (PortName: 'openmbg'; GameName: 'Marble Blast Gold'),
    (PortName: 'openmohaa'; GameName: 'Medal of Honor: Allied Assault'),
    (PortName: 'aleph one'; GameName: 'Marathon')
  );

function ResolveUnofficialPortName(const AGameName: string): string;
var
  LowerName: string;
  i: Integer;
begin
  Result := AGameName;
  LowerName := Trim(LowerCase(AGameName));
  if LowerName = '' then Exit;
  
  for i := Low(STATIC_PORT_MAPPINGS) to High(STATIC_PORT_MAPPINGS) do
  begin
    if STATIC_PORT_MAPPINGS[i].PortName = LowerName then
    begin
      Result := STATIC_PORT_MAPPINGS[i].GameName;
      Exit;
    end;
  end;
end;

constructor TGamesTabHelper.Create(AForm: Tgoverlayform);
begin
  inherited Create;
  FForm := AForm;
  FModMarkerCache := TStringList.Create;
  FModMarkerCache.NameValueSeparator := #9;
  FBadgeIconCache := TStringList.Create;
  FBadgeIconCache.OwnsObjects := True;
  FHasPreDiscoveredGames := False;
  FBuildIndex := 0;
  FBuildCardsPerRow := 1;
  FBuildRowMargin := 4;
  FBuildPendingIDs := nil;
  FBuildPendingImages := nil;
  SetLength(FBuildPendingItems, 0);
  FBuildPendingCount := 0;
  FCardBuildGen := 0;
  FIsBuildingCards := False;
  FActiveFilter := glfAll;
  FCardNames := TStringList.Create;
  SetLength(FCardSources, 0);
  FLibraryHeroBmp := nil;
  FLibraryHeroCompBmp := nil;
  FLibHeroCompW := 0;
  FLibHeroCompH := 0;
  FLibHeroCompTheme := tmDark;
  FGlobalCardPanel := nil;
  FGlobalCardImg := nil;
  FGlobalCardBmp := nil;
  FGlobalOrigCover := nil;
  FFlyCardImg := nil;
  FFlyTimer := nil;
  FFlyActive := False;
  FFilterAnimTimer := nil;
  FFilterAnimStartTick := 0;
  SetLength(FFilterAnimItems, 0);
  FFilterAnimTargetPanelH := 0;
  FFilterAnimActive := False;
end;

destructor TGamesTabHelper.Destroy;
begin
  CancelFilterAnimation;
  FreeAndNil(FFilterAnimTimer);
  CancelCardFlyAnimation;
  FreeAndNil(FFlyTimer);
  FreeAndNil(FGlobalCardBmp);
  FreeAndNil(FGlobalOrigCover);
  CancelPendingGameLoads;
  FreeAndNil(FLibraryHeroCompBmp);
  FreeAndNil(FLibraryHeroBmp);
  FreeAndNil(FCardNames);
  SetLength(FCardSources, 0);
  FreeAndNil(FBadgeIconCache);
  FreeAndNil(FModMarkerCache);
  inherited Destroy;
end;

function TGamesTabHelper.GetLibraryBgColor: TColor;
begin
  if CurrentTheme = tmLight then
    Result := RGBToColor(245, 245, 245)
  else
    Result := RGBToColor(22, 26, 40);
end;

procedure TGamesTabHelper.InitLibraryHeroAndFilters;
const
  PILL_CAPTIONS: array[TGameLibraryFilter] of string = (
    'All', 'Steam', 'Heroic', 'Faugus', 'Local', 'Customized'
  );
var
  HeroPath: string;
  Pic: TPicture;
  f: TGameLibraryFilter;
  Pill: TPanel;
  Lbl: TLabel;
begin
  if not Assigned(FForm.FGamesPanel) then Exit;

  FLibraryHeroBmp := TBitmap.Create;
  HeroPath := FForm.GetAppBaseDir + 'data/steam_grid/hero.png';
  if FileExists(HeroPath) then
  begin
    Pic := TPicture.Create;
    try
      try
        Pic.LoadFromFile(HeroPath);
        if (Pic.Width > 0) and (Pic.Height > 0) then
        begin
          FLibraryHeroBmp.SetSize(Pic.Width, Pic.Height);
          FLibraryHeroBmp.PixelFormat := pf32bit;
          FLibraryHeroBmp.Canvas.Draw(0, 0, Pic.Graphic);
        end;
      except
        FLibraryHeroBmp.SetSize(0, 0);
      end;
    finally
      Pic.Free;
    end;
  end;

  FLibraryHeroPanel := TPanel.Create(FForm);
  FLibraryHeroPanel.Parent := FForm.FGamesPanel;
  FLibraryHeroPanel.BevelOuter := bvNone;
  FLibraryHeroPanel.Caption := '';
  FLibraryHeroPanel.Color := GetLibraryBgColor;
  FLibraryHeroPanel.SetBounds(0, 0, Max(400, FForm.FGamesScrollBox.Width), LIB_HERO_H);
  FLibraryHeroPanel.Tag := 9998; // excluded from generic theme overwrite

  FLibraryHeroPaintBox := TPaintBox.Create(FForm);
  FLibraryHeroPaintBox.Parent := FLibraryHeroPanel;
  FLibraryHeroPaintBox.Align := alClient;
  FLibraryHeroPaintBox.OnPaint := @LibraryHeroPaint;

  FLibHeroTitleLbl := TLabel.Create(FForm);
  FLibHeroTitleLbl.Parent := FLibraryHeroPanel;
  FLibHeroTitleLbl.Transparent := True;
  FLibHeroTitleLbl.Caption := 'Games Library';
  FLibHeroTitleLbl.Font.Name := 'Noto Sans';
  FLibHeroTitleLbl.Font.Size := 20;
  FLibHeroTitleLbl.Font.Style := [fsBold];
  FLibHeroTitleLbl.Font.Color := clWhite;
  FLibHeroTitleLbl.SetBounds(24, 58, 380, 36);

  FLibHeroSubLbl := TLabel.Create(FForm);
  FLibHeroSubLbl.Parent := FLibraryHeroPanel;
  FLibHeroSubLbl.Transparent := True;
  FLibHeroSubLbl.Caption := 'Scanning library...';
  FLibHeroSubLbl.Font.Name := 'Noto Sans';
  FLibHeroSubLbl.Font.Size := 9;
  FLibHeroSubLbl.Font.Color := RGBToColor(210, 218, 232);
  FLibHeroSubLbl.SetBounds(26, 98, 420, 20);

  FFilterBarPanel := nil;

  for f := Low(TGameLibraryFilter) to High(TGameLibraryFilter) do
  begin
    Pill := TPanel.Create(FForm);
    Pill.Parent := FLibraryHeroPanel;
    Pill.BevelOuter := bvNone;
    Pill.Caption := '';
    Pill.Color := GetLibraryBgColor;
    Pill.Cursor := crHandPoint;
    Pill.Tag := Ord(f);
    Pill.OnPaint := @FilterPillPaint;
    Pill.OnClick := @FilterPillClick;
    Pill.Visible := (f = glfAll);
    FFilterPills[f] := Pill;

    Lbl := TLabel.Create(FForm);
    Lbl.Parent := Pill;
    Lbl.Transparent := True;
    Lbl.Caption := PILL_CAPTIONS[f];
    Lbl.Alignment := taCenter;
    Lbl.Layout := tlCenter;
    Lbl.Align := alClient;
    Lbl.Font.Name := 'Noto Sans';
    Lbl.Font.Size := 9;
    Lbl.Font.Style := [fsBold];
    Lbl.Cursor := crHandPoint;
    Lbl.Tag := Ord(f);
    Lbl.OnClick := @FilterPillClick;
    FFilterLabels[f] := Lbl;

    Pill.BringToFront;
  end;

  LayoutLibraryHeroAndFilters(FForm.FGamesScrollBox.Width);
end;

procedure TGamesTabHelper.RebuildLibraryHeroComposite(W, H: Integer);
const
  FADE_BOTTOM_H = 68;
  SCRIM_R = 14;
  SCRIM_G = 17;
  SCRIM_B = 28;
var
  Bmp: TBitmap;
  Intf: TLazIntfImage;
  SrcRatio, DstRatio, T, AlphaH, AlphaV, InvA: Double;
  CropW, CropH, x, y: Integer;
  SrcR: TRect;
  BgCol: TColor;
  BgR, BgG, BgB: Integer;
  Col: TFPColor;
  RowAlphaH: array of Double;
begin
  FreeAndNil(FLibraryHeroCompBmp);
  FLibHeroCompW := 0;
  FLibHeroCompH := 0;
  if (W <= 0) or (H <= 0) then Exit;

  Bmp := TBitmap.Create;
  Bmp.SetSize(W, H);
  Bmp.PixelFormat := pf32bit;
  Bmp.Canvas.Brush.Color := RGBToColor(18, 28, 52);
  Bmp.Canvas.FillRect(Rect(0, 0, W, H));

  if Assigned(FLibraryHeroBmp) and (FLibraryHeroBmp.Width > 0) and (FLibraryHeroBmp.Height > 0) then
  begin
    SrcRatio := FLibraryHeroBmp.Width / FLibraryHeroBmp.Height;
    DstRatio := W / H;
    if SrcRatio > DstRatio then
    begin
      CropH := FLibraryHeroBmp.Height;
      CropW := Max(1, Round(FLibraryHeroBmp.Height * DstRatio));
    end
    else
    begin
      CropW := FLibraryHeroBmp.Width;
      CropH := Max(1, Round(FLibraryHeroBmp.Width / DstRatio));
    end;
    SrcR := Bounds((FLibraryHeroBmp.Width - CropW) div 2, (FLibraryHeroBmp.Height - CropH) div 3, CropW, CropH);
    Bmp.Canvas.CopyRect(Rect(0, 0, W, H), FLibraryHeroBmp.Canvas, SrcR);
  end;

  BgCol := GetLibraryBgColor;
  BgR := Red(BgCol) * 257;
  BgG := Green(BgCol) * 257;
  BgB := Blue(BgCol) * 257;

  SetLength(RowAlphaH, W);
  for x := 0 to W - 1 do
  begin
    T := x / Max(1, W - 1);
    if T <= 0.45 then
      AlphaH := 0.88 - (T / 0.45) * 0.28
    else
      AlphaH := 0.60 - ((T - 0.45) / 0.55) * 0.48;
    RowAlphaH[x] := AlphaH;
  end;

  Intf := Bmp.CreateIntfImage;
  try
    for y := 0 to H - 1 do
    begin
      if y >= H - FADE_BOTTOM_H then
      begin
        AlphaV := (y - (H - FADE_BOTTOM_H)) / Max(1, FADE_BOTTOM_H - 1);
        AlphaV := AlphaV * AlphaV;
      end
      else
        AlphaV := 0.0;

      for x := 0 to W - 1 do
      begin
        Col := Intf.Colors[x, y];
        AlphaH := RowAlphaH[x];
        InvA := 1.0 - AlphaH;
        Col.Red   := Round(Col.Red   * InvA + (SCRIM_R * 257) * AlphaH);
        Col.Green := Round(Col.Green * InvA + (SCRIM_G * 257) * AlphaH);
        Col.Blue  := Round(Col.Blue  * InvA + (SCRIM_B * 257) * AlphaH);
        if AlphaV > 0.0 then
        begin
          InvA := 1.0 - AlphaV;
          Col.Red   := Round(Col.Red   * InvA + BgR * AlphaV);
          Col.Green := Round(Col.Green * InvA + BgG * AlphaV);
          Col.Blue  := Round(Col.Blue  * InvA + BgB * AlphaV);
        end;
        Intf.Colors[x, y] := Col;
      end;
    end;
    Bmp.LoadFromIntfImage(Intf);
  finally
    Intf.Free;
  end;

  FLibraryHeroCompBmp := Bmp;
  FLibHeroCompW := W;
  FLibHeroCompH := H;
  FLibHeroCompTheme := CurrentTheme;
end;

procedure TGamesTabHelper.LibraryHeroPaint(Sender: TObject);
var
  PB: TPaintBox;
begin
  PB := TPaintBox(Sender);
  if (PB.Width <= 0) or (PB.Height <= 0) then Exit;
  if (not Assigned(FLibraryHeroCompBmp)) or
     (FLibHeroCompW <> PB.Width) or
     (FLibHeroCompH <> PB.Height) or
     (FLibHeroCompTheme <> CurrentTheme) then
    RebuildLibraryHeroComposite(PB.Width, PB.Height);

  if Assigned(FLibraryHeroCompBmp) then
    PB.Canvas.Draw(0, 0, FLibraryHeroCompBmp);
end;

procedure TGamesTabHelper.FilterPillPaint(Sender: TObject);
var
  P: TPanel;
  IsActive: Boolean;
  BgCol, FillCol, BorderCol: TColor;
begin
  P := TPanel(Sender);
  IsActive := (Ord(FActiveFilter) = P.Tag);
  BgCol := GetLibraryBgColor;
  if IsActive then
  begin
    FillCol := clHighlight;
    BorderCol := clHighlight;
  end
  else if CurrentTheme = tmLight then
  begin
    FillCol := RGBToColor(228, 232, 240);
    BorderCol := RGBToColor(196, 202, 214);
  end
  else
  begin
    FillCol := RGBToColor(34, 40, 58);
    BorderCol := RGBToColor(56, 66, 92);
  end;

  if Assigned(FLibraryHeroCompBmp) and (FLibraryHeroCompBmp.Width > 0) and
     (FLibraryHeroCompBmp.Height > 0) then
    P.Canvas.CopyRect(P.ClientRect, FLibraryHeroCompBmp.Canvas, P.BoundsRect)
  else
  begin
    P.Canvas.Brush.Color := BgCol;
    P.Canvas.Brush.Style := bsSolid;
    P.Canvas.FillRect(P.ClientRect);
  end;

  P.Canvas.Brush.Color := FillCol;
  P.Canvas.Pen.Color := BorderCol;
  P.Canvas.Pen.Width := 1;
  P.Canvas.RoundRect(0, 0, P.ClientWidth, P.ClientHeight, P.ClientHeight, P.ClientHeight);
end;

procedure TGamesTabHelper.FilterPillClick(Sender: TObject);
var
  NewFilter: TGameLibraryFilter;
begin
  NewFilter := TGameLibraryFilter((Sender as TControl).Tag);
  if NewFilter = FActiveFilter then Exit;
  FActiveFilter := NewFilter;
  ApplyLibraryFilter(True);
end;

function TGamesTabHelper.MatchesLibraryFilter(AIndex: Integer; AFilter: TGameLibraryFilter): Boolean;
begin
  if AFilter = glfAll then Exit(True);
  if (AIndex < 0) or (AIndex >= Length(FCardSources)) then Exit(True);
  case AFilter of
    glfSteam:      Result := (FCardSources[AIndex] = gsSteam) or (FCardSources[AIndex] = gsSteamShortcut);
    glfHeroic:     Result := (FCardSources[AIndex] = gsHeroic);
    glfFaugus:     Result := (FCardSources[AIndex] = gsFaugus);
    glfLocal:      Result := (FCardSources[AIndex] = gsLocal);
    glfCustomized: Result := (AIndex < FCardNames.Count) and
                             IsGameProfileEnabled(FForm.GetGameConfigDir(FCardNames[AIndex]));
  else
    Result := True;
  end;
end;

function TGamesTabHelper.GetGridTopOffset: Integer;
begin
  if Assigned(FLibraryHeroPanel) then
    Result := FLibraryHeroPanel.Height
  else
    Result := LIB_HERO_H;
end;

procedure TGamesTabHelper.LayoutLibraryHeroAndFilters(AScrollW: Integer);
const
  PILL_H = 28;
  PILL_GAP = 8;
  PAD_X = 24;
  PILL_START_Y = 142;
var
  W, HeroH, CurX, CurY, PillW: Integer;
  f: TGameLibraryFilter;
  IsActive: Boolean;
begin
  if not Assigned(FLibraryHeroPanel) then Exit;
  W := Max(280, AScrollW);
  if Assigned(FLibHeroTitleLbl) then
    FLibHeroTitleLbl.SetBounds(24, 58, Max(120, W - 48), 36);
  if Assigned(FLibHeroSubLbl) then
    FLibHeroSubLbl.SetBounds(26, 98, Max(120, W - 48), 20);

  CurX := PAD_X;
  CurY := PILL_START_Y;
  for f := Low(TGameLibraryFilter) to High(TGameLibraryFilter) do
  begin
    if not Assigned(FFilterPills[f]) then Continue;
    if not FFilterPills[f].Visible then Continue;
    PillW := Max(62, FFilterLabels[f].Canvas.TextWidth(FFilterLabels[f].Caption) + 28);
    if (CurX > PAD_X) and (CurX + PillW > W - PAD_X) then
    begin
      CurX := PAD_X;
      CurY := CurY + PILL_H + 6;
    end;
    FFilterPills[f].SetBounds(CurX, CurY, PillW, PILL_H);
    IsActive := (f = FActiveFilter);
    if IsActive then
      FFilterLabels[f].Font.Color := clWhite
    else if CurrentTheme = tmLight then
      FFilterLabels[f].Font.Color := RGBToColor(40, 48, 64)
    else
      FFilterLabels[f].Font.Color := RGBToColor(200, 210, 228);
    Inc(CurX, PillW + PILL_GAP);
  end;

  HeroH := Max(LIB_HERO_H, CurY + PILL_H + 18);
  FLibraryHeroPanel.SetBounds(0, 0, W, HeroH);
  FLibraryHeroPanel.Color := GetLibraryBgColor;

  if (not Assigned(FLibraryHeroCompBmp)) or
     (FLibHeroCompW <> W) or
     (FLibHeroCompH <> HeroH) or
     (FLibHeroCompTheme <> CurrentTheme) then
    RebuildLibraryHeroComposite(W, HeroH);

  if Assigned(FLibraryHeroPaintBox) then
    FLibraryHeroPaintBox.Invalidate;
  for f := Low(TGameLibraryFilter) to High(TGameLibraryFilter) do
    if Assigned(FFilterPills[f]) and FFilterPills[f].Visible then
    begin
      FFilterPills[f].BringToFront;
      FFilterPills[f].Invalidate;
    end;
end;

procedure TGamesTabHelper.UpdateLibraryHeaderAndFilters;
const
  BASE_LABELS: array[TGameLibraryFilter] of string = (
    'All', 'Steam', 'Heroic', 'Faugus', 'Local', 'Customized'
  );
var
  i, TotalCount: Integer;
  f: TGameLibraryFilter;
begin
  if not Assigned(FLibraryHeroPanel) then Exit;

  for f := Low(TGameLibraryFilter) to High(TGameLibraryFilter) do
    FFilterCounts[f] := 0;

  TotalCount := FForm.FCardPanels.Count;
  FFilterCounts[glfAll] := TotalCount;
  for i := 0 to TotalCount - 1 do
  begin
    if i < Length(FCardSources) then
    begin
      case FCardSources[i] of
        gsSteam, gsSteamShortcut: Inc(FFilterCounts[glfSteam]);
        gsHeroic: Inc(FFilterCounts[glfHeroic]);
        gsFaugus: Inc(FFilterCounts[glfFaugus]);
        gsLocal:  Inc(FFilterCounts[glfLocal]);
      end;
    end;
    if (i < FCardNames.Count) and IsGameProfileEnabled(FForm.GetGameConfigDir(FCardNames[i])) then
      Inc(FFilterCounts[glfCustomized]);
  end;

  if Assigned(FLibHeroSubLbl) then
  begin
    if FFilterCounts[glfCustomized] > 0 then
      FLibHeroSubLbl.Caption := Format('%d games  -  %d customized', [TotalCount, FFilterCounts[glfCustomized]])
    else
      FLibHeroSubLbl.Caption := Format('%d games', [TotalCount]);
  end;

  for f := Low(TGameLibraryFilter) to High(TGameLibraryFilter) do
  begin
    if Assigned(FFilterLabels[f]) then
      FFilterLabels[f].Caption := Format('%s (%d)', [BASE_LABELS[f], FFilterCounts[f]]);
    if Assigned(FFilterPills[f]) then
      FFilterPills[f].Visible := (f = glfAll) or (FFilterCounts[f] > 0);
  end;

  if (FActiveFilter <> glfAll) and (FFilterCounts[FActiveFilter] = 0) then
    FActiveFilter := glfAll;

  if Assigned(FForm.FGamesScrollBox) then
    LayoutLibraryHeroAndFilters(FForm.FGamesScrollBox.Width);
end;

procedure TGamesTabHelper.SetCardVisualBounds(ACard: TPanel; ALeft, ATop, AWidth, AHeight: Integer);
begin
  if not Assigned(ACard) then Exit;
  ACard.SetBounds(ALeft, ATop, AWidth, AHeight);
  if (ACard = FGlobalCardPanel) and Assigned(FGlobalCardImg) then
    FGlobalCardImg.SetBounds(0, 0, AWidth, AHeight)
  else if (ACard.ControlCount > 0) and (ACard.Controls[0] is TImage) then
    TImage(ACard.Controls[0]).SetBounds(0, 0, AWidth, AHeight);
end;

procedure TGamesTabHelper.CancelFilterAnimation;
var
  i: Integer;
begin
  if Assigned(FFilterAnimTimer) then
    FFilterAnimTimer.Enabled := False;

  if (Length(FFilterAnimItems) > 0) and Assigned(FForm) and Assigned(FForm.FGamesPanel) then
  begin
    FForm.FInReflow := True;
    FForm.FGamesPanel.DisableAlign;
    FForm.FGamesPanel.DisableAutoSizing;
    {$IFDEF LCLqt6}
    if FForm.FGamesPanel.HandleAllocated then
      QWidget_setUpdatesEnabled(TQtWidget(FForm.FGamesPanel.Handle).Widget, False);
    {$ENDIF}
    try
      for i := 0 to High(FFilterAnimItems) do
      begin
        if not Assigned(FFilterAnimItems[i].Card) then Continue;
        if FFilterAnimItems[i].Kind = fakExit then
        begin
          FFilterAnimItems[i].Card.Visible := False;
          SetCardVisualBounds(FFilterAnimItems[i].Card,
            FFilterAnimItems[i].FromLeft, FFilterAnimItems[i].FromTop, CARD_W, CARD_H);
        end
        else
        begin
          FFilterAnimItems[i].Card.Visible := True;
          SetCardVisualBounds(FFilterAnimItems[i].Card,
            FFilterAnimItems[i].ToLeft, FFilterAnimItems[i].ToTop, CARD_W, CARD_H);
        end;
      end;
      if FFilterAnimTargetPanelH > 0 then
        FForm.FGamesPanel.Height := FFilterAnimTargetPanelH;
    finally
      FForm.FInReflow := False;
      {$IFDEF LCLqt6}
      if FForm.FGamesPanel.HandleAllocated then
        QWidget_setUpdatesEnabled(TQtWidget(FForm.FGamesPanel.Handle).Widget, True);
      {$ENDIF}
      FForm.FGamesPanel.EnableAutoSizing;
      FForm.FGamesPanel.EnableAlign;
    end;
  end;

  SetLength(FFilterAnimItems, 0);
  FFilterAnimTargetPanelH := 0;
  FFilterAnimStartTick := 0;
  FFilterAnimActive := False;
end;

procedure TGamesTabHelper.FilterAnimTimerTick(Sender: TObject);
const
  EXIT_MS  = 175;
  MOVE_MS  = 280;
  ENTER_MS = 240;
var
  k, L, TopY, W, H: Integer;
  Elapsed: QWord;
  T, Ease, Scale: Double;
  AllDone: Boolean;
begin
  if (not FFilterAnimActive) or (not Assigned(FForm)) or (not Assigned(FForm.FGamesPanel)) then
  begin
    CancelFilterAnimation;
    Exit;
  end;

  Elapsed := GetTickCount64 - FFilterAnimStartTick;
  AllDone := True;

  FForm.FInReflow := True;
  FForm.FGamesPanel.DisableAlign;
  FForm.FGamesPanel.DisableAutoSizing;
  {$IFDEF LCLqt6}
  if FForm.FGamesPanel.HandleAllocated then
    QWidget_setUpdatesEnabled(TQtWidget(FForm.FGamesPanel.Handle).Widget, False);
  {$ENDIF}
  try
    for k := 0 to High(FFilterAnimItems) do
    begin
      if FFilterAnimItems[k].Done or (not Assigned(FFilterAnimItems[k].Card)) then
        Continue;

      case FFilterAnimItems[k].Kind of
        fakExit:
          begin
            T := Elapsed / EXIT_MS;
            if T >= 1.0 then
            begin
              FFilterAnimItems[k].Card.Visible := False;
              SetCardVisualBounds(FFilterAnimItems[k].Card,
                FFilterAnimItems[k].FromLeft, FFilterAnimItems[k].FromTop, CARD_W, CARD_H);
              FFilterAnimItems[k].Done := True;
            end
            else
            begin
              AllDone := False;
              Ease := T * T;
              Scale := 1.0 - 0.72 * Ease;
              W := Max(8, Round(CARD_W * Scale));
              H := Max(8, Round(CARD_H * Scale));
              L := FFilterAnimItems[k].FromLeft + (CARD_W - W) div 2;
              TopY := FFilterAnimItems[k].FromTop + (CARD_H - H) div 2 + Round(12 * Ease);
              SetCardVisualBounds(FFilterAnimItems[k].Card, L, TopY, W, H);
            end;
          end;

        fakMove:
          begin
            T := Elapsed / MOVE_MS;
            if T >= 1.0 then
            begin
              SetCardVisualBounds(FFilterAnimItems[k].Card,
                FFilterAnimItems[k].ToLeft, FFilterAnimItems[k].ToTop, CARD_W, CARD_H);
              FFilterAnimItems[k].Done := True;
            end
            else
            begin
              AllDone := False;
              Ease := 1.0 - Power(1.0 - T, 3);
              L := Round(FFilterAnimItems[k].FromLeft + (FFilterAnimItems[k].ToLeft - FFilterAnimItems[k].FromLeft) * Ease);
              TopY := Round(FFilterAnimItems[k].FromTop + (FFilterAnimItems[k].ToTop - FFilterAnimItems[k].FromTop) * Ease);
              SetCardVisualBounds(FFilterAnimItems[k].Card, L, TopY, CARD_W, CARD_H);
            end;
          end;

        fakEnter:
          begin
            if Elapsed < QWord(FFilterAnimItems[k].DelayMs) then
            begin
              AllDone := False;
              Continue;
            end;
            T := (Elapsed - QWord(FFilterAnimItems[k].DelayMs)) / ENTER_MS;
            if T >= 1.0 then
            begin
              FFilterAnimItems[k].Card.Visible := True;
              SetCardVisualBounds(FFilterAnimItems[k].Card,
                FFilterAnimItems[k].ToLeft, FFilterAnimItems[k].ToTop, CARD_W, CARD_H);
              FFilterAnimItems[k].Done := True;
            end
            else
            begin
              AllDone := False;
              Ease := 1.0 - Power(1.0 - T, 3);
              Scale := 0.55 + 0.45 * Ease;
              W := Max(8, Round(CARD_W * Scale));
              H := Max(8, Round(CARD_H * Scale));
              L := FFilterAnimItems[k].ToLeft + (CARD_W - W) div 2;
              TopY := FFilterAnimItems[k].ToTop + (CARD_H - H) div 2 + Round(18 * (1.0 - Ease));
              if not FFilterAnimItems[k].Card.Visible then
                FFilterAnimItems[k].Card.Visible := True;
              SetCardVisualBounds(FFilterAnimItems[k].Card, L, TopY, W, H);
            end;
          end;
      end;
    end;
  finally
    FForm.FInReflow := False;
    {$IFDEF LCLqt6}
    if FForm.FGamesPanel.HandleAllocated then
      QWidget_setUpdatesEnabled(TQtWidget(FForm.FGamesPanel.Handle).Widget, True);
    {$ENDIF}
    FForm.FGamesPanel.EnableAutoSizing;
    FForm.FGamesPanel.EnableAlign;
  end;

  if AllDone then
    CancelFilterAnimation;
end;

procedure TGamesTabHelper.ApplyLibraryFilter(AAnimate: Boolean = False);
var
  i, CardCount, CardsPerRow, RowMargin, TotalRows, GridTop, ViewTop, ViewBottom: Integer;
  NewPanelH, EnterIdx, AnimCount: Integer;
  Card: TPanel;
  UseAnim: Boolean;

  procedure AppendAnimItem(ACard: TPanel; AKind: TFilterAnimKind;
    AFromLeft, AFromTop, AToLeft, AToTop, ADelayMs: Integer);
  begin
    SetLength(FFilterAnimItems, AnimCount + 1);
    FFilterAnimItems[AnimCount].Card := ACard;
    FFilterAnimItems[AnimCount].Kind := AKind;
    FFilterAnimItems[AnimCount].FromLeft := AFromLeft;
    FFilterAnimItems[AnimCount].FromTop := AFromTop;
    FFilterAnimItems[AnimCount].ToLeft := AToLeft;
    FFilterAnimItems[AnimCount].ToTop := AToTop;
    FFilterAnimItems[AnimCount].DelayMs := ADelayMs;
    FFilterAnimItems[AnimCount].Done := False;
    Inc(AnimCount);
  end;

  procedure ProcessCard(ACard: TPanel; AWillBeVisible: Boolean);
  var
    OldLeft, OldTop, NewLeft, NewTop, InitW, InitH, InitL, InitT, DelayMs: Integer;
    WasVis, InView: Boolean;
  begin
    if not Assigned(ACard) then Exit;
    OldLeft := ACard.Left;
    OldTop := ACard.Top;
    WasVis := ACard.Visible;
    NewLeft := OldLeft;
    NewTop := OldTop;

    if AWillBeVisible then
    begin
      NewLeft := RowMargin + (CardCount mod CardsPerRow) * (CARD_W + RowMargin);
      NewTop := GridTop + (CardCount div CardsPerRow) * (CARD_H + RowMargin);
      Inc(CardCount);
    end;

    InView := (WasVis and (OldTop + CARD_H >= ViewTop) and (OldTop <= ViewBottom)) or
              (AWillBeVisible and (NewTop + CARD_H >= ViewTop) and (NewTop <= ViewBottom));

    if WasVis and (not AWillBeVisible) then
    begin
      if InView then
      begin
        ACard.SendToBack;
        AppendAnimItem(ACard, fakExit, OldLeft, OldTop, OldLeft, OldTop, 0);
      end
      else
        ACard.Visible := False;
    end
    else if WasVis and AWillBeVisible then
    begin
      if (OldLeft <> NewLeft) or (OldTop <> NewTop) then
      begin
        if InView then
        begin
          ACard.BringToFront;
          AppendAnimItem(ACard, fakMove, OldLeft, OldTop, NewLeft, NewTop, 0);
        end
        else
          SetCardVisualBounds(ACard, NewLeft, NewTop, CARD_W, CARD_H);
      end;
    end
    else if (not WasVis) and AWillBeVisible then
    begin
      if InView then
      begin
        DelayMs := Min(8, EnterIdx) * 16;
        Inc(EnterIdx);
        InitW := Max(8, Round(CARD_W * 0.55));
        InitH := Max(8, Round(CARD_H * 0.55));
        InitL := NewLeft + (CARD_W - InitW) div 2;
        InitT := NewTop + (CARD_H - InitH) div 2 + 18;
        SetCardVisualBounds(ACard, InitL, InitT, InitW, InitH);
        ACard.Visible := (DelayMs = 0);
        ACard.BringToFront;
        AppendAnimItem(ACard, fakEnter, InitL, InitT, NewLeft, NewTop, DelayMs);
      end
      else
      begin
        ACard.Visible := True;
        SetCardVisualBounds(ACard, NewLeft, NewTop, CARD_W, CARD_H);
      end;
    end;
  end;

begin
  CancelFilterAnimation;

  UseAnim := AAnimate and
             (GetEnvironmentVariable('GOVERLAY_TEST') <> '1') and
             Assigned(FForm.FGamesScrollBox) and
             Assigned(FForm.FGamesPanel) and
             Assigned(FForm.gamesTabSheet) and
             FForm.gamesTabSheet.TabVisible;

  if not UseAnim then
  begin
    if Assigned(FForm.FCardPanels) then
      for i := 0 to FForm.FCardPanels.Count - 1 do
      begin
        Card := TPanel(FForm.FCardPanels[i]);
        if Assigned(Card) then
          Card.Visible := MatchesLibraryFilter(i, FActiveFilter);
      end;
    if Assigned(FGlobalCardPanel) then
      FGlobalCardPanel.Visible := (FActiveFilter = glfAll);
    if Assigned(FForm.FGamesScrollBox) then
      LayoutLibraryHeroAndFilters(FForm.FGamesScrollBox.Width);
    ReflowGamesGrid;
    Exit;
  end;

  FForm.FHoveredCard := nil;
  FForm.FHoverBrightness := 0;
  FForm.FHoverDir := 0;
  if Assigned(FForm.FHoverTimer) then
    FForm.FHoverTimer.Enabled := False;

  LayoutLibraryHeroAndFilters(FForm.FGamesScrollBox.Width);

  CardsPerRow := Max(1, FForm.FGamesScrollBox.Width div (CARD_W + CARD_MARGIN));
  RowMargin := (FForm.FGamesScrollBox.Width - CardsPerRow * CARD_W) div (CardsPerRow + 1);
  if RowMargin < 4 then RowMargin := 4;
  GridTop := GetGridTopOffset + RowMargin;
  ViewTop := FForm.FGamesScrollBox.VertScrollBar.Position - CARD_H;
  ViewBottom := FForm.FGamesScrollBox.VertScrollBar.Position + FForm.FGamesScrollBox.ClientHeight + CARD_H;
  CardCount := 0;
  EnterIdx := 0;
  AnimCount := 0;
  SetLength(FFilterAnimItems, 0);

  FForm.FInReflow := True;
  FForm.FGamesPanel.DisableAlign;
  FForm.FGamesPanel.DisableAutoSizing;
  {$IFDEF LCLqt6}
  if FForm.FGamesPanel.HandleAllocated then
    QWidget_setUpdatesEnabled(TQtWidget(FForm.FGamesPanel.Handle).Widget, False);
  {$ENDIF}
  try
    if Assigned(FGlobalCardPanel) then
      ProcessCard(FGlobalCardPanel, FActiveFilter = glfAll);

    if Assigned(FForm.FCardPanels) then
      for i := 0 to FForm.FCardPanels.Count - 1 do
      begin
        if not (TObject(FForm.FCardPanels[i]) is TPanel) then Continue;
        ProcessCard(TPanel(FForm.FCardPanels[i]), MatchesLibraryFilter(i, FActiveFilter));
      end;

    FForm.FGamesPanel.Width := FForm.FGamesScrollBox.Width;
    if CardCount > 0 then
    begin
      TotalRows := (CardCount + CardsPerRow - 1) div CardsPerRow;
      NewPanelH := Max(FForm.FGamesScrollBox.ClientHeight,
        GridTop + TotalRows * (CARD_H + RowMargin));
    end
    else
      NewPanelH := Max(FForm.FGamesScrollBox.ClientHeight, GetGridTopOffset + 120);

    FFilterAnimTargetPanelH := NewPanelH;
    if Length(FFilterAnimItems) > 0 then
      FFilterAnimActive := True;
    FForm.FGamesPanel.Height := Max(FForm.FGamesPanel.Height, NewPanelH);
  finally
    FForm.FInReflow := False;
    {$IFDEF LCLqt6}
    if FForm.FGamesPanel.HandleAllocated then
      QWidget_setUpdatesEnabled(TQtWidget(FForm.FGamesPanel.Handle).Widget, True);
    {$ENDIF}
    FForm.FGamesPanel.EnableAutoSizing;
    FForm.FGamesPanel.EnableAlign;
  end;

  if Length(FFilterAnimItems) = 0 then
  begin
    FForm.FGamesPanel.Height := NewPanelH;
    FFilterAnimTargetPanelH := 0;
    Exit;
  end;

  if not Assigned(FFilterAnimTimer) then
  begin
    FFilterAnimTimer := TTimer.Create(nil);
    FFilterAnimTimer.Interval := 16;
    FFilterAnimTimer.OnTimer := @FilterAnimTimerTick;
  end;
  FFilterAnimStartTick := GetTickCount64;
  FFilterAnimActive := True;
  FFilterAnimTimer.Enabled := True;
end;

procedure TGamesTabHelper.ApplyTheme;
begin
  FreeAndNil(FLibraryHeroCompBmp);
  FLibHeroCompW := 0;
  FLibHeroCompH := 0;
  if Assigned(FForm.FGamesScrollBox) then
  begin
    FForm.FGamesScrollBox.Color := GetLibraryBgColor;
    if Assigned(FForm.FGamesPanel) then
      FForm.FGamesPanel.Color := GetLibraryBgColor;
    LayoutLibraryHeroAndFilters(FForm.FGamesScrollBox.Width);
  end;
  if Assigned(FLibraryHeroPaintBox) then
    FLibraryHeroPaintBox.Invalidate;
end;

{ TGameDiscoveryThread }

constructor TGameDiscoveryThread.Create(AHelper: TGamesTabHelper; AForm: Tgoverlayform);
begin
  inherited Create(True);
  FreeOnTerminate := True;
  FHelper := AHelper;
  FForm := AForm;
  SetLength(FDisplayGames, 0);
  OnTerminate := @AHelper.DiscoveryThreadTerminated;
end;

procedure TGameDiscoveryThread.DoDeliverResults;
begin
  if Terminated or not Assigned(FForm) or (FForm.FGameDiscoveryThread <> Self) then Exit;
  FHelper.OnDiscoveryComplete(FDisplayGames);
end;

procedure TGameDiscoveryThread.Execute;
var
  AllGames: TGameDiscoveryArray;
  j: Integer;
begin
  if Terminated or not Assigned(FHelper) then Exit;
  SetLength(AllGames, 0);
  try
    FHelper.DiscoverSteamGames(AllGames);
    if Terminated then Exit;
    FHelper.DiscoverSteamShortcuts(AllGames);
    if Terminated then Exit;
    FHelper.DiscoverHeroicGames(AllGames);
    if Terminated then Exit;
    FHelper.DiscoverFaugusGames(AllGames);
    if Terminated then Exit;
    FHelper.DiscoverNonSteamGames(AllGames);
    if Terminated then Exit;
    LinkSteamShortcutsToHeroic(AllGames);
    FHelper.SortDiscoveredGames(AllGames);
    // games.index keeps every entry (including linked shortcut AppIds); only the
    // duplicate shortcut cards are suppressed from the visual grid.
    WriteGamesIndex(GetGamesIndexPath, BuildGamesIndexEntries(AllGames));

    SetLength(FDisplayGames, 0);
    for j := 0 to High(AllGames) do
      if not AllGames[j].LinkedToHeroic then
      begin
        SetLength(FDisplayGames, Length(FDisplayGames) + 1);
        FDisplayGames[High(FDisplayGames)] := AllGames[j];
      end;
  except
    on E: Exception do
      WriteLn('[GOVERLAY] Game discovery thread error: ', E.Message);
  end;

  if not Terminated then
    Synchronize(@DoDeliverResults);
end;

function TGamesTabHelper.LoadCachedBadgeIcon(const AIconPath: string; ATargetImg: TImage): Boolean;
var
  Idx: Integer;
  CachedPic: TPicture;
begin
  Result := False;
  if (AIconPath = '') or not Assigned(ATargetImg) then Exit;
  if not Assigned(FBadgeIconCache) then Exit;

  Idx := FBadgeIconCache.IndexOf(AIconPath);
  if Idx >= 0 then
  begin
    CachedPic := TPicture(FBadgeIconCache.Objects[Idx]);
    if Assigned(CachedPic) then
    begin
      ATargetImg.Picture.Assign(CachedPic);
      Result := True;
    end;
    Exit;
  end;

  if not FileExists(AIconPath) then Exit;
  CachedPic := TPicture.Create;
  try
    CachedPic.LoadFromFile(AIconPath);
    FBadgeIconCache.AddObject(AIconPath, CachedPic);
    ATargetImg.Picture.Assign(CachedPic);
    Result := True;
  except
    CachedPic.Free;
    Result := False;
  end;
end;

procedure TGamesTabHelper.InvalidateModMarkerCache(const AGamePath: string = '');
var
  Key: string;
  Idx: Integer;
begin
  if not Assigned(FModMarkerCache) then Exit;
  if AGamePath = '' then
  begin
    FModMarkerCache.Clear;
    Exit;
  end;
  Key := ExcludeTrailingPathDelimiter(AGamePath);
  Idx := FModMarkerCache.IndexOfName(Key);
  if Idx >= 0 then
    FModMarkerCache.Delete(Idx);
end;

function TGamesTabHelper.HasInstalledModMarkers(const AGameName, AGamePath: string): Boolean;
const
  MAX_MOD_SCAN_DEPTH = 3;
  MOD_MARKERS: array[0..10] of string = (
    'goverlay.vars', 'OptiScaler.dll', 'OptiScaler.ini',
    'bgmod-uninstaller.sh', 'fgmod-uninstaller.sh',
    'MangoHud.conf', 'vkBasalt.conf', 'vkSumi.conf',
    'dlssnr_amd.dll', 'dlssnr-amd.ini', 'dlssnr-amd-install.txt'
  );
  SKIPPED_SUBDIRS: array[0..39] of string = (
    'content', 'paks', 'data', 'assets', 'streamingassets',
    'audio', 'sound', 'sounds', 'music', 'textures',
    'shaders', 'localization', 'locales', 'locale', 'lang',
    'languages', 'fonts', 'ui', 'media', 'maps',
    'levels', 'models', 'meshes', 'animations', 'effects',
    'particles', 'workshop', 'saved', 'savegames', 'screenshots',
    'replays', 'backup', 'backups', 'dotnet', 'physx',
    'openal', 'plugins', 'thirdparty', 'node_modules', '__pycache__'
  );
var
  GameCfgDir, CleanRoot: string;
  CacheIdx: Integer;

  function HasModMarkerInDir(const ADir: string): Boolean;
  var
    CleanDir: string;
    k: Integer;
  begin
    CleanDir := IncludeTrailingPathDelimiter(ADir);
    for k := Low(MOD_MARKERS) to High(MOD_MARKERS) do
      if FileExists(CleanDir + MOD_MARKERS[k]) then
        Exit(True);
    Result := False;
  end;

  function IsSkippedSubdir(const ADirName: string): Boolean;
  var
    Lower: string;
    k: Integer;
  begin
    if (ADirName = '') or (ADirName[1] = '.') or IsIgnoredNonGameSubdir(ADirName) then
      Exit(True);
    Lower := LowerCase(ADirName);
    for k := Low(SKIPPED_SUBDIRS) to High(SKIPPED_SUBDIRS) do
      if Lower = SKIPPED_SUBDIRS[k] then
        Exit(True);
    Result := False;
  end;

  function ScanDir(const ADir: string; ADepth: Integer): Boolean;
  var
    SR: TSearchRec;
    CleanDir: string;
  begin
    if HasModMarkerInDir(ADir) then
      Exit(True);
    if ADepth >= MAX_MOD_SCAN_DEPTH then
      Exit(False);

    Result := False;
    CleanDir := IncludeTrailingPathDelimiter(ADir);
    if FindFirst(CleanDir + '*', faAnyFile, SR) = 0 then
    try
      repeat
        if (SR.Name = '.') or (SR.Name = '..') then
          Continue;
        if ((SR.Attr and faDirectory) = 0) or ((SR.Attr and FA_SYMLINK) <> 0) then
          Continue;
        if IsSkippedSubdir(SR.Name) then
          Continue;
        if ScanDir(CleanDir + SR.Name, ADepth + 1) then
          Exit(True);
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;

begin
  // Fast path 1: per-game GOverlay config directory (O(1), always fresh)
  if AGameName <> '' then
  begin
    GameCfgDir := IncludeTrailingPathDelimiter(FForm.GetGameConfigDir(AGameName));
    if FileExists(GameCfgDir + 'bgmod.conf') or
       FileExists(GameCfgDir + 'goverlay.vars') or
       FileExists(GameCfgDir + 'OptiScaler.ini') or
       FileExists(GameCfgDir + 'MangoHud.conf') or
       FileExists(GameCfgDir + 'vkBasalt.conf') or
       FileExists(GameCfgDir + 'vkSumi.conf') or
       FileExists(GameCfgDir + 'dlssnr-amd.ini') or
       FileExists(GameCfgDir + 'fakenvapi.ini') then
      Exit(True);
  end;

  if (AGamePath = '') or not DirectoryExists(AGamePath) then
    Exit(False);

  // Fast path 2: cached install-directory scan result
  CleanRoot := ExcludeTrailingPathDelimiter(AGamePath);
  if Assigned(FModMarkerCache) then
  begin
    CacheIdx := FModMarkerCache.IndexOfName(CleanRoot);
    if CacheIdx >= 0 then
      Exit(FModMarkerCache.ValueFromIndex[CacheIdx] = '1');
  end;

  // Fast path 3: bounded, short-circuiting directory-only scan
  Result := ScanDir(CleanRoot, 0);
  if Assigned(FModMarkerCache) then
  begin
    if Result then
      FModMarkerCache.Values[CleanRoot] := '1'
    else
      FModMarkerCache.Values[CleanRoot] := '0';
  end;
end;


constructor TCoverDownloadThread.Create(AAppIDs: TStringList; AImages: TList;
  const ACacheDir: string; AForm: Tgoverlayform);
begin
  inherited Create(True);
  FAppIDs   := AAppIDs;
  FImages   := AImages;
  FCacheDir := ACacheDir;
  FForm     := AForm;
  FreeOnTerminate := True;
  OnTerminate := @FForm.CoverThreadTerminated;
end;



destructor TCoverDownloadThread.Destroy;
begin
  FAppIDs.Free;
  FImages.Free;
  inherited;
end;



procedure TCoverDownloadThread.DoUpdateImage;
var
  ScaledBmp: TBitmap;
  CardPanel: TPanel;
  CardIdx: Integer;
begin
  if not Assigned(FForm) or (FForm.FCoverThread <> Self) then Exit;
  if not Assigned(FCurrentImage) or not FileExists(FCurrentPath) then Exit;
  // Safety: verify the image's parent panel is still in the active card list
  if not Assigned(FCurrentImage.Parent) or not (FCurrentImage.Parent is TPanel) then Exit;
  if Assigned(FForm) and Assigned(FForm.FCardPanels) and
     (FForm.FCardPanels.IndexOf(FCurrentImage.Parent) < 0) then Exit;
  try
    if not LoadPictureByMagic(FCurrentImage.Picture, FCurrentPath) then Exit;
    if (FCurrentImage.Picture.Graphic = nil) or
       (FCurrentImage.Picture.Graphic.Width = 0) then Exit;
    ScaledBmp := TBitmap.Create;
    try
      ScaledBmp.SetSize(CARD_W, CARD_H);
      DrawCoverAspectFill(ScaledBmp, FCurrentImage.Picture.Graphic);
      ProcessCoverBitmap(ScaledBmp, GRAD_H);
      FCurrentImage.Picture.Bitmap.Assign(ScaledBmp);
      // Update FOrigCovers so hover brightness uses the processed image
      if Assigned(FForm) and Assigned(FForm.FCardPanels) and
         Assigned(FForm.FOrigCovers) and (FCurrentImage.Parent is TPanel) then
      begin
        CardPanel := TPanel(FCurrentImage.Parent);
        CardIdx := FForm.FCardPanels.IndexOf(CardPanel);
        if (CardIdx >= 0) and (CardIdx < FForm.FOrigCovers.Count) then
        begin
          if FForm.FOrigCovers[CardIdx] <> nil then
            TLazIntfImage(FForm.FOrigCovers[CardIdx]).Free;
          FForm.FOrigCovers[CardIdx] := ScaledBmp.CreateIntfImage;
        end;
      end;
    finally
      ScaledBmp.Free;
    end;
    // Dim cover to match the default un-hovered state
    if Assigned(FForm) and (FCurrentImage.Parent is TPanel) then
      FForm.ApplyCardBrightness(TPanel(FCurrentImage.Parent), 100);
  except
  end;
end;

procedure TCoverDownloadThread.DoGenerateFallback;
begin
  GenerateFallbackCover(FCurrentPath, FForm);
end;



procedure GenerateFallbackCover(const APath: string; AForm: Tgoverlayform);
var
  Bmp: TBitmap;
  Png: TPortableNetworkGraphic;
  IconPath: string;
  DestRect: TRect;
  IconSize: Integer;
begin
  if not Assigned(AForm) then Exit;
  IconPath := AForm.GetAppBaseDir + 'assets/icons/goverlay.png';
  if not FileExists(IconPath) then
    IconPath := AForm.GetAppBaseDir + 'data/icons/256x256/goverlay.png';
  if not FileExists(IconPath) then
    IconPath := AForm.GetAppBaseDir + 'data/icons/128x128/goverlay.png';
  if not FileExists(IconPath) then
    IconPath := '/usr/share/icons/hicolor/256x256/apps/io.github.benjamimgois.goverlay.png';
  if not FileExists(IconPath) then
    IconPath := '/usr/share/icons/hicolor/128x128/apps/io.github.benjamimgois.goverlay.png';
  if not FileExists(IconPath) then
    IconPath := '/usr/share/icons/hicolor/128x128/apps/goverlay.png';

  WriteLn(StdErr, '[CoverThread] GenerateFallbackCover APath="', APath, '" IconPath="', IconPath, '" exists=', FileExists(IconPath));

  Bmp := TBitmap.Create;
  try
    Bmp.SetSize(CARD_W, CARD_H);
    Bmp.Canvas.Brush.Color := RGBToColor(32, 36, 44); // #20242C Dark background
    Bmp.Canvas.FillRect(Rect(0, 0, CARD_W, CARD_H));

    if FileExists(IconPath) then
    begin
      Png := TPortableNetworkGraphic.Create;
      try
        Png.LoadFromFile(IconPath);
        IconSize := 84; // 84x84 centered with offset for title
        DestRect := Rect(
          (CARD_W - IconSize) div 2,
          (CARD_H - IconSize) div 2 - 10,
          (CARD_W - IconSize) div 2 + IconSize,
          (CARD_H - IconSize) div 2 - 10 + IconSize
        );
        Bmp.Canvas.StretchDraw(DestRect, Png);
      finally
        Png.Free;
      end;
    end;

    with TJPEGImage.Create do
    try
      Assign(Bmp);
      SaveToFile(APath);
      with TStringList.Create do
      try
        SaveToFile(APath + '.fallback');
      finally
        Free;
      end;
      WriteLn(StdErr, '[CoverThread] GenerateFallbackCover saved successfully to ', APath);
    except
      on E: Exception do
        WriteLn(StdErr, '[CoverThread] Error saving fallback cover: ', E.Message);
    end;
  finally
    Bmp.Free;
  end;
end;

procedure DrawCoverAspectFill(ADstBmp: TBitmap; AGraphic: TGraphic);
var
  DstW, DstH, SrcW, SrcH, ScaledW, ScaledH, OffsetX, OffsetY: Integer;
  Scale, ScaleX, ScaleY: Double;
  DrawRect: TRect;
  SrcBmp: TBitmap;
  SrcIntf, DstIntf: TLazIntfImage;
  DstCanvas: TLazCanvas;
  Interp: TFPCustomInterpolation;
  Resampled: Boolean;
begin
  if not Assigned(ADstBmp) or not Assigned(AGraphic) then Exit;
  DstW := ADstBmp.Width;
  DstH := ADstBmp.Height;
  SrcW := AGraphic.Width;
  SrcH := AGraphic.Height;
  if (DstW <= 0) or (DstH <= 0) or (SrcW <= 0) or (SrcH <= 0) then Exit;

  ScaleX := DstW / SrcW;
  ScaleY := DstH / SrcH;
  if ScaleX > ScaleY then
    Scale := ScaleX
  else
    Scale := ScaleY;

  ScaledW := Round(SrcW * Scale);
  ScaledH := Round(SrcH * Scale);
  if ScaledW < DstW then ScaledW := DstW;
  if ScaledH < DstH then ScaledH := DstH;

  OffsetX := (ScaledW - DstW) div 2;
  OffsetY := (ScaledH - DstH) div 2;

  DrawRect := Rect(-OffsetX, -OffsetY, -OffsetX + ScaledW, -OffsetY + ScaledH);

  Resampled := False;
  SrcBmp := TBitmap.Create;
  SrcIntf := TLazIntfImage.Create(0, 0);
  DstIntf := TLazIntfImage.Create(0, 0);
  DstCanvas := nil;
  Interp := nil;
  try
    try
      SrcBmp.PixelFormat := pf32bit;
      SrcBmp.SetSize(SrcW, SrcH);
      SrcBmp.Canvas.Brush.Color := clBlack;
      SrcBmp.Canvas.FillRect(0, 0, SrcW, SrcH);
      SrcBmp.Canvas.Draw(0, 0, AGraphic);
      SrcIntf.LoadFromBitmap(SrcBmp.Handle, SrcBmp.MaskHandle);

      DstIntf.DataDescription := SrcIntf.DataDescription;
      DstIntf.SetSize(DstW, DstH);

      DstCanvas := TLazCanvas.Create(DstIntf);
      Interp := TMitchelInterpolation.Create;
      DstCanvas.Interpolation := Interp;
      DstCanvas.StretchDraw(DrawRect.Left, DrawRect.Top, ScaledW, ScaledH, SrcIntf);

      ADstBmp.LoadFromIntfImage(DstIntf);
      Resampled := True;
    except
      Resampled := False;
    end;
  finally
    DstCanvas.Free;
    Interp.Free;
    DstIntf.Free;
    SrcIntf.Free;
    SrcBmp.Free;
  end;

  if not Resampled then
    ADstBmp.Canvas.StretchDraw(DrawRect, AGraphic);
end;

function TryLocalCoverFile(const APath: string; out ACoverPath: string): Boolean;
begin
  Result := (APath <> '') and FileExists(APath) and (FileSize(APath) > 2048);
  if Result then
    ACoverPath := APath;
end;

function ConvertWebPToPng(const AWebPPath, APngPath: string): Boolean;
  function TryTool(const AExe: string; const AParams: array of string): Boolean;
  var
    ExePath: string;
    P: TProcess;
    i: Integer;
  begin
    Result := False;
    ExePath := FindDefaultExecutablePath(AExe);
    if ExePath = '' then Exit;
    if FileExists(APngPath) then DeleteFile(APngPath);
    P := TProcess.Create(nil);
    try
      P.Executable := ExePath;
      for i := Low(AParams) to High(AParams) do
        P.Parameters.Add(AParams[i]);
      P.Options := [poWaitOnExit, poUsePipes];
      try
        P.Execute;
        Result := (P.ExitStatus = 0) and FileExists(APngPath) and (FileSize(APngPath) > 0);
      except
        Result := False;
      end;
    finally
      P.Free;
    end;
  end;
begin
  Result := False;
  if (AWebPPath = '') or (not FileExists(AWebPPath)) then Exit;
  if TryTool('dwebp', [AWebPPath, '-o', APngPath]) then Exit(True);
  if TryTool('magick', [AWebPPath, APngPath]) then Exit(True);
  if TryTool('convert', [AWebPPath, APngPath]) then Exit(True);
  if TryTool('ffmpeg', ['-y', '-loglevel', 'error', '-i', AWebPPath, '-frames:v', '1', APngPath]) then Exit(True);
end;

function LoadPictureByMagic(APicture: TPicture; const AFilePath: string): Boolean;
var
  FS: TFileStream;
  Magic: array[0..11] of Byte;
  N: Integer;
  Png: TPortableNetworkGraphic;
  Jpg: TJPEGImage;
  TmpPng: string;
begin
  Result := False;
  if (not Assigned(APicture)) or (AFilePath = '') or (not FileExists(AFilePath)) then
    Exit;

  try
    FS := TFileStream.Create(AFilePath, fmOpenRead or fmShareDenyNone);
    try
      FillChar(Magic, SizeOf(Magic), 0);
      N := FS.Read(Magic[0], SizeOf(Magic));
      FS.Position := 0;
      if (N >= 4) and (Magic[0] = $89) and (Magic[1] = $50) and
         (Magic[2] = $4E) and (Magic[3] = $47) then
      begin
        Png := TPortableNetworkGraphic.Create;
        try
          Png.LoadFromStream(FS);
          APicture.Assign(Png);
          Exit(True);
        finally
          Png.Free;
        end;
      end
      else if (N >= 2) and (Magic[0] = $FF) and (Magic[1] = $D8) then
      begin
        Jpg := TJPEGImage.Create;
        try
          Jpg.LoadFromStream(FS);
          APicture.Assign(Jpg);
          Exit(True);
        finally
          Jpg.Free;
        end;
      end
      else if (N >= 12) and (Magic[0] = Ord('R')) and (Magic[1] = Ord('I')) and
              (Magic[2] = Ord('F')) and (Magic[3] = Ord('F')) and
              (Magic[8] = Ord('W')) and (Magic[9] = Ord('E')) and
              (Magic[10] = Ord('B')) and (Magic[11] = Ord('P')) then
      begin
        TmpPng := IncludeTrailingPathDelimiter(GetTempDir) +
                  'goverlay_webp_' + IntToStr(GetTickCount64) + '.png';
        if ConvertWebPToPng(AFilePath, TmpPng) then
        try
          Png := TPortableNetworkGraphic.Create;
          try
            Png.LoadFromFile(TmpPng);
            APicture.Assign(Png);
            Exit(True);
          finally
            Png.Free;
          end;
        finally
          if FileExists(TmpPng) then DeleteFile(TmpPng);
        end;
        Exit(False);
      end;
    finally
      FS.Free;
    end;

    APicture.LoadFromFile(AFilePath);
    Result := Assigned(APicture.Graphic) and (APicture.Graphic.Width > 0);
  except
    Result := False;
  end;
end;

function FindCustomCover(const AAppId, AGameName: string; out ACoverPath: string): Boolean;
var
  HomeDir, CustomDir, SanitizedName: string;
  Exts: array[0..3] of string;

  function CheckBase(const ABase: string): Boolean;
  var
    e: Integer;
  begin
    Result := False;
    for e := Low(Exts) to High(Exts) do
      if TryLocalCoverFile(ABase + Exts[e], ACoverPath) then
        Exit(True);
  end;

begin
  ACoverPath := '';
  Result := False;

  HomeDir := IncludeTrailingPathDelimiter(GetUserDir);
  CustomDir := IncludeTrailingPathDelimiter(GetGOverlayCacheDir()) + 'custom_covers/';

  Exts[0] := '.png';
  Exts[1] := '.jpg';
  Exts[2] := '.jpeg';
  Exts[3] := '.webp';

  if Trim(AAppId) <> '' then
    if CheckBase(CustomDir + Trim(AAppId)) then Exit(True);

  SanitizedName := SanitizeFileName(AGameName);
  if Trim(AGameName) <> '' then
  begin
    if CheckBase(CustomDir + SanitizedName) then Exit(True);
    if (SanitizedName <> AGameName) and CheckBase(CustomDir + AGameName) then Exit(True);
  end;
end;

function FindSteamLocalCover(const AAppID, AHomeDir: string): string;
var
  Bases: array[0..5] of string;
  i: Integer;
  Candidate: string;
begin
  Result := '';
  if Trim(AAppID) = '' then Exit;

  Bases[0] := IncludeTrailingPathDelimiter(AHomeDir) + '.steam/steam/';
  Bases[1] := IncludeTrailingPathDelimiter(AHomeDir) + '.steam/root/';
  Bases[2] := IncludeTrailingPathDelimiter(AHomeDir) + '.steam/debian-installation/';
  Bases[3] := IncludeTrailingPathDelimiter(AHomeDir) + '.local/share/Steam/';
  Bases[4] := IncludeTrailingPathDelimiter(AHomeDir) + '.var/app/com.valvesoftware.Steam/data/Steam/';
  Bases[5] := IncludeTrailingPathDelimiter(AHomeDir) + '.var/app/com.valvesoftware.Steam/.local/share/Steam/';

  for i := Low(Bases) to High(Bases) do
  begin
    Candidate := Bases[i] + 'appcache/librarycache/' + AAppID + '/library_600x900.jpg';
    if FileExists(Candidate) and (FileSize(Candidate) > 0) then Exit(Candidate);
    Candidate := Bases[i] + 'appcache/librarycache/' + AAppID + '/header.jpg';
    if FileExists(Candidate) and (FileSize(Candidate) > 0) then Exit(Candidate);
  end;

  Candidate := IncludeTrailingPathDelimiter(GetGOverlayCacheDir()) + 'covers/' + AAppID + '.jpg';
  if FileExists(Candidate) and (FileSize(Candidate) > 0) then
    Result := Candidate;
end;

function JsonObjectString(AObj: TJSONObject; const AKey: string): string;
var
  i: Integer;
begin
  Result := '';
  for i := 0 to AObj.Count - 1 do
    if SameText(AObj.Names[i], AKey) and (AObj.Items[i].JSONType = jtString) then
    begin
      Result := AObj.Items[i].AsString;
      Exit;
    end;
end;

function JsonTitleMatches(const ATitle, AGameName: string): Boolean;
begin
  Result := SameText(Trim(ATitle), Trim(AGameName));
end;

function JsonPathsMatch(const APath, ASubPath: string): Boolean;
var
  P1, P2: string;
begin
  P1 := ExcludeTrailingPathDelimiter(Trim(APath));
  P2 := ExcludeTrailingPathDelimiter(Trim(ASubPath));
  Result := (P1 <> '') and (P2 <> '') and
            (SameText(P1, P2) or SameText(ExtractFileName(P1), ExtractFileName(P2)));
end;

function SearchJsonForApp(AData: TJSONData; const AParentKey, AGameName,
  ASubPath: string; out AAppName: string): Boolean;
var
  Obj: TJSONObject;
  Arr: TJSONArray;
  i: Integer;
  AppName, Title, FolderName, InstallPath: string;
begin
  Result := False;
  AAppName := '';
  if AData = nil then Exit;

  if AData.JSONType = jtObject then
  begin
    Obj := TJSONObject(AData);
    AppName     := JsonObjectString(Obj, 'app_name');
    Title       := JsonObjectString(Obj, 'title');
    FolderName  := JsonObjectString(Obj, 'folder_name');
    InstallPath := JsonObjectString(Obj, 'install_path');

    if JsonTitleMatches(Title, AGameName) or
       JsonPathsMatch(FolderName, ASubPath) or
       JsonPathsMatch(InstallPath, ASubPath) then
    begin
      if AppName <> '' then
      begin
        AAppName := AppName;
        Result := True;
        Exit;
      end;
      if AParentKey <> '' then
      begin
        AAppName := AParentKey;
        Result := True;
        Exit;
      end;
    end;

    for i := 0 to Obj.Count - 1 do
      if SearchJsonForApp(Obj.Items[i], Obj.Names[i], AGameName, ASubPath, AAppName) then
      begin
        Result := True;
        Exit;
      end;
  end
  else if AData.JSONType = jtArray then
  begin
    Arr := TJSONArray(AData);
    for i := 0 to Arr.Count - 1 do
      if SearchJsonForApp(Arr.Items[i], '', AGameName, ASubPath, AAppName) then
      begin
        Result := True;
        Exit;
      end;
  end;
end;

function FindAppNameInHeroicJson(const AFileName, AGameName,
  ASubPath: string; out AAppName: string): Boolean;
var
  Lines: TStringList;
  Data: TJSONData;
begin
  Result := False;
  AAppName := '';
  if not FileExists(AFileName) then Exit;

  Lines := TStringList.Create;
  try
    try
      Lines.LoadFromFile(AFileName);
      Data := GetJSON(Lines.Text);
    except
      Data := nil;
    end;
    if Assigned(Data) then
    try
      Result := SearchJsonForApp(Data, '', AGameName, ASubPath, AAppName);
    finally
      Data.Free;
    end;
  finally
    Lines.Free;
  end;
end;

function MakeLutrisSlug(const AName: string): string;
var
  i: Integer;
  C: Char;
  LastWasDash: Boolean;
begin
  Result := LowerCase(AName);
  LastWasDash := False;
  for i := 1 to Length(Result) do
  begin
    C := Result[i];
    if (C >= 'a') and (C <= 'z') or (C >= '0') and (C <= '9') then
    begin
      Result[i] := C;
      LastWasDash := False;
    end
    else if not LastWasDash then
    begin
      Result[i] := '-';
      LastWasDash := True;
    end
    else
      Result[i] := #0;
  end;

  Result := StringReplace(Result, #0, '', [rfReplaceAll]);
  while (Length(Result) > 0) and (Result[1] = '-') do
    Delete(Result, 1, 1);
  while (Length(Result) > 0) and (Result[Length(Result)] = '-') do
    Delete(Result, Length(Result), 1);
end;

function ResolveNonSteamLocalCover(const AGameName, ASubPath: string;
  out ACoverPath: string): Boolean;
var
  HomeDir, SanitizedName: string;
  HeroicDir, FaugusDir, LutrisDir, AppName, Slug, Resolved: string;
  HeroicDirs: array[0..1] of string;
  FaugusDirs: array[0..3] of string;
  LutrisDirs: array[0..1] of string;
  Exts: array[0..3] of string;
  FolderBases: array[0..2] of string;
  i: Integer;
  FaugusGames: TGameDiscoveryArray;
  fg, j: Integer;
  NormSubPath, NonSteamDir, FaugusSearchDir: string;

  function CheckExts(const ABase: string): Boolean;
  var
    e: Integer;
  begin
    Result := False;
    for e := Low(Exts) to High(Exts) do
      if TryLocalCoverFile(ABase + Exts[e], Resolved) then
      begin
        ACoverPath := Resolved;
        Result := True;
        Exit;
      end;
  end;

begin
  ACoverPath := '';
  Result := False;
  if Trim(AGameName) = '' then Exit;

  HomeDir := IncludeTrailingPathDelimiter(GetUserDir);
  Exts[0] := '.png';
  Exts[1] := '.jpg';
  Exts[2] := '.jpeg';
  Exts[3] := '.webp';

  SanitizedName := SanitizeFileName(AGameName);

  // 1. Custom covers and GOverlay's own cover cache (any supported extension)
  if FindCustomCover('', AGameName, ACoverPath) then Exit(True);

  // 2. Artwork shipped inside the game folder
  if (ASubPath <> '') and DirectoryExists(ASubPath) then
  begin
    FolderBases[0] := 'cover';
    FolderBases[1] := 'poster';
    FolderBases[2] := 'folder';
    for i := Low(FolderBases) to High(FolderBases) do
      if CheckExts(IncludeTrailingPathDelimiter(ASubPath) + FolderBases[i]) then
        Exit(True);
    if CheckExts(IncludeTrailingPathDelimiter(ASubPath) + AGameName) then Exit(True);
    if CheckExts(IncludeTrailingPathDelimiter(ASubPath) + SanitizedName) then Exit(True);
  end;

  // 3. Heroic Games Launcher (native and Flatpak)
  HeroicDirs[0] := HomeDir + '.config/heroic/';
  HeroicDirs[1] := HomeDir + '.var/app/com.heroicgameslauncher.hgl/config/heroic/';
  for i := Low(HeroicDirs) to High(HeroicDirs) do
  begin
    HeroicDir := IncludeTrailingPathDelimiter(HeroicDirs[i]);
    if not DirectoryExists(HeroicDir) then Continue;

    if CheckExts(HeroicDir + 'icons/' + AGameName) then Exit(True);
    if CheckExts(HeroicDir + 'icons/' + SanitizedName) then Exit(True);

    AppName := '';
    if FindAppNameInHeroicJson(HeroicDir + 'sideload_apps/library.json',
         AGameName, ASubPath, AppName) or
       FindAppNameInHeroicJson(HeroicDir + 'store_cache/legendary_install_info.json',
         AGameName, ASubPath, AppName) or
       FindAppNameInHeroicJson(HeroicDir + 'store_cache/legendary_library.json',
         AGameName, ASubPath, AppName) or
       FindAppNameInHeroicJson(HeroicDir + 'store_cache/gog_library.json',
         AGameName, ASubPath, AppName) then
    begin
      if CheckExts(HeroicDir + 'icons/' + AppName) then Exit(True);
    end;
  end;

  // 4. Faugus Launcher (native and Flatpak)
  FaugusDirs[0] := HomeDir + '.local/share/faugus-launcher/';
  FaugusDirs[1] := HomeDir + '.config/faugus-launcher/';
  FaugusDirs[2] := HomeDir + '.var/app/io.github.Faugus.faugus-launcher/data/faugus-launcher/';
  FaugusDirs[3] := HomeDir + '.var/app/io.github.Faugus.faugus-launcher/config/faugus-launcher/';
  NormSubPath := NormalizeDiscoveryPath(ASubPath);
  Slug := MakeLutrisSlug(AGameName);
  for i := Low(FaugusDirs) to High(FaugusDirs) do
  begin
    FaugusDir := IncludeTrailingPathDelimiter(FaugusDirs[i]);
    if not DirectoryExists(FaugusDir) then Continue;

    if CheckExts(FaugusDir + 'covers/' + AGameName) then Exit(True);
    if CheckExts(FaugusDir + 'covers/' + SanitizedName) then Exit(True);
    if (Slug <> '') and CheckExts(FaugusDir + 'covers/' + Slug) then Exit(True);
    if CheckExts(FaugusDir + 'banners/' + AGameName) then Exit(True);
    if CheckExts(FaugusDir + 'banners/' + SanitizedName) then Exit(True);
    if (Slug <> '') and CheckExts(FaugusDir + 'banners/' + Slug) then Exit(True);

    if FileExists(FaugusDir + 'games.json') then
    begin
      SetLength(FaugusGames, 0);
      ParseFaugusGamesJson(FaugusDir + 'games.json', FaugusGames);
      for fg := 0 to High(FaugusGames) do
      begin
        if SameText(FaugusGames[fg].Name, AGameName) or
           ((NormSubPath <> '') and (FaugusGames[fg].SubPath = NormSubPath)) then
        begin
          if (FaugusGames[fg].CoverPath <> '') and
             TryLocalCoverFile(FaugusGames[fg].CoverPath, Resolved) then
          begin
            ACoverPath := Resolved;
            Exit(True);
          end;
          if FaugusGames[fg].AppID <> '' then
          begin
            if CheckExts(FaugusDir + 'covers/' + FaugusGames[fg].AppID) then Exit(True);
            if CheckExts(FaugusDir + 'banners/' + FaugusGames[fg].AppID) then Exit(True);
            for j := Low(FaugusDirs) to High(FaugusDirs) do
            begin
              if j = i then Continue;
              FaugusSearchDir := IncludeTrailingPathDelimiter(FaugusDirs[j]);
              if not DirectoryExists(FaugusSearchDir) then Continue;
              if CheckExts(FaugusSearchDir + 'covers/' + FaugusGames[fg].AppID) then Exit(True);
              if CheckExts(FaugusSearchDir + 'banners/' + FaugusGames[fg].AppID) then Exit(True);
            end;
          end;
        end;
      end;
    end;
  end;

  // 5. Lutris (native and Flatpak)
  LutrisDirs[0] := HomeDir + '.local/share/lutris/';
  LutrisDirs[1] := HomeDir + '.var/app/net.lutris.Lutris/data/lutris/';
  for i := Low(LutrisDirs) to High(LutrisDirs) do
  begin
    LutrisDir := IncludeTrailingPathDelimiter(LutrisDirs[i]);
    if not DirectoryExists(LutrisDir) then Continue;

    if Slug <> '' then
    begin
      if CheckExts(LutrisDir + 'coverart/' + Slug) then Exit(True);
      if CheckExts(LutrisDir + 'banners/' + Slug) then Exit(True);
    end;
    if CheckExts(LutrisDir + 'coverart/' + SanitizedName) then Exit(True);
    if CheckExts(LutrisDir + 'banners/' + SanitizedName) then Exit(True);
  end;

  // 6. GOverlay automatic non-Steam cover cache (fallback after launcher covers)
  NonSteamDir := IncludeTrailingPathDelimiter(GetGOverlayCacheDir()) + 'nonsteam_covers/';
  if CheckExts(NonSteamDir + SanitizedName) then Exit(True);
  if (SanitizedName <> AGameName) and CheckExts(NonSteamDir + AGameName) then Exit(True);
end;



procedure TCoverDownloadThread.Execute;
var
  i, j, k, m, n: Integer;
  AppID, GameName, OutPath, Url, TmpFile, JsonStr: string;
  Proc: TProcess;
  CdnUrls, S: TStringList;
begin
  ForceDirectories(FCacheDir);
  WriteLn(StdErr, '[CoverThread] Execute started. FAppIDs.Count=', FAppIDs.Count);
  for i := 0 to FAppIDs.Count - 1 do
  begin
    if Terminated then Break;

    AppID := FAppIDs.Names[i];
    GameName := FAppIDs.ValueFromIndex[i];
    if AppID = '' then
    begin
      AppID := FAppIDs[i];
      GameName := '';
    end;

    OutPath := FCacheDir + AppID + '.jpg';
    WriteLn(StdErr, '[CoverThread] AppID=', AppID, ' GameName="', GameName, '" OutPath="', OutPath, '"');

    if FileExists(OutPath) and (FileSize(OutPath) > 0) then
    begin
      WriteLn(StdErr, '[CoverThread] Cached file exists, using it');
      FCurrentImage := TImage(FImages[i]);
      FCurrentPath  := OutPath;
      Synchronize(@DoUpdateImage);
      Continue;
    end;

    // Try multi-CDN candidate URLs
    CdnUrls := TStringList.Create;
    try
      CdnUrls.Add('https://shared.akamai.steamstatic.com/store_item_assets/steam/apps/' + AppID + '/library_600x900.jpg');
      CdnUrls.Add('https://cdn.cloudflare.steamstatic.com/steam/apps/' + AppID + '/library_600x900.jpg');
      CdnUrls.Add('https://cdn.akamai.steamstatic.com/steam/apps/' + AppID + '/library_600x900.jpg');
      CdnUrls.Add('https://shared.akamai.steamstatic.com/store_item_assets/steam/apps/' + AppID + '/header.jpg');
      CdnUrls.Add('https://cdn.cloudflare.steamstatic.com/steam/apps/' + AppID + '/header.jpg');
      CdnUrls.Add('https://cdn.akamai.steamstatic.com/steam/apps/' + AppID + '/header.jpg');

      for j := 0 to CdnUrls.Count - 1 do
      begin
        Url := CdnUrls[j];
        Proc := TProcess.Create(nil);
        try
          Proc.Executable := 'curl';
          Proc.Parameters.Add('-s');
          Proc.Parameters.Add('-L');
          Proc.Parameters.Add('--connect-timeout');
          Proc.Parameters.Add('3');
          Proc.Parameters.Add('--max-time');
          Proc.Parameters.Add('6');
          Proc.Parameters.Add('--fail');
          Proc.Parameters.Add('-o');
          Proc.Parameters.Add(OutPath);
          Proc.Parameters.Add(Url);
          Proc.Options := [poWaitOnExit, poNoConsole];
          try Proc.Execute; except end;
        finally
          Proc.Free;
        end;

        if FileExists(OutPath) and (FileSize(OutPath) > 0) then
        begin
          WriteLn(StdErr, '[CoverThread] CDN download successful from ', Url);
          Break;
        end
        else
          DeleteFile(OutPath);
      end;
    finally
      CdnUrls.Free;
    end;

    // Fallback to Steam Store API details if direct CDN URLs failed
    if (not FileExists(OutPath)) or (FileSize(OutPath) = 0) then
    begin
      TmpFile := GetTempDir + 'goverlay_steam_api_' + AppID + '_' + IntToStr(GetProcessID) + '.json';
      Proc := TProcess.Create(nil);
      try
        Proc.Executable := 'curl';
        Proc.Parameters.Add('-s');
        Proc.Parameters.Add('-L');
        Proc.Parameters.Add('--connect-timeout');
        Proc.Parameters.Add('3');
        Proc.Parameters.Add('--max-time');
        Proc.Parameters.Add('6');
        Proc.Parameters.Add('-o');
        Proc.Parameters.Add(TmpFile);
        Proc.Parameters.Add('https://store.steampowered.com/api/appdetails?appids=' + AppID);
        Proc.Options := [poWaitOnExit, poNoConsole];
        try Proc.Execute; except end;
      finally
        Proc.Free;
      end;

      if FileExists(TmpFile) then
      begin
        JsonStr := '';
        S := TStringList.Create;
        try
          S.LoadFromFile(TmpFile);
          JsonStr := S.Text;
        finally
          S.Free;
          DeleteFile(TmpFile);
        end;

        k := Pos('"header_image":"', JsonStr);
        if k = 0 then k := Pos('"capsule_image":"', JsonStr);
        if k > 0 then
        begin
          m := PosEx('http', JsonStr, k);
          if m > 0 then
          begin
            n := m;
            while (n <= Length(JsonStr)) and (JsonStr[n] <> '"') do Inc(n);
            Url := Copy(JsonStr, m, n - m);
            Url := StringReplace(Url, '\/', '/', [rfReplaceAll]);
            if Url <> '' then
            begin
              Proc := TProcess.Create(nil);
              try
                Proc.Executable := 'curl';
                Proc.Parameters.Add('-s');
                Proc.Parameters.Add('-L');
                Proc.Parameters.Add('--max-time');
                Proc.Parameters.Add('10');
                Proc.Parameters.Add('--fail');
                Proc.Parameters.Add('-o');
                Proc.Parameters.Add(OutPath);
                Proc.Parameters.Add(Url);
                Proc.Options := [poWaitOnExit, poNoConsole];
                try Proc.Execute; except end;
              finally
                Proc.Free;
              end;
            end;
          end;
        end;
      end;
    end;

    // Fallback to Web search if Steam CDN fails
    if (not FileExists(OutPath)) or (FileSize(OutPath) = 0) then
    begin
      WriteLn(StdErr, '[CoverThread] CDN failed. Web search fallback for GameName="', GameName, '"');
      if GameName <> '' then
      begin
        DeleteFile(OutPath);
        FForm.SearchWebCover(GameName, OutPath);
        WriteLn(StdErr, '[CoverThread] Web search result exists=', FileExists(OutPath));
      end;
    end;

    // Fallback to GOverlay Icon on dark background if web search also fails
    if (not FileExists(OutPath)) or (FileSize(OutPath) = 0) then
    begin
      WriteLn(StdErr, '[CoverThread] CDN & Web search failed. Generating GOverlay fallback');
      DeleteFile(OutPath);
      FCurrentPath := OutPath;
      Synchronize(@DoGenerateFallback);
      WriteLn(StdErr, '[CoverThread] Fallback cover exists=', FileExists(OutPath));
    end;

    if FileExists(OutPath) and (FileSize(OutPath) > 0) then
    begin
      FCurrentImage := TImage(FImages[i]);
      FCurrentPath  := OutPath;
      Synchronize(@DoUpdateImage);
    end;
  end;
end;

// ============================================================================
// TNonSteamCoverThread implementation
// ============================================================================



constructor TNonSteamCoverThread.Create(
  const AItems: array of TNonSteamCoverItem; AForm: Tgoverlayform);
var
  i: Integer;
begin
  inherited Create(True);
  SetLength(FItems, Length(AItems));
  for i := 0 to High(AItems) do
    FItems[i] := AItems[i];
  FForm := AForm;
  FreeOnTerminate := True;
  OnTerminate := @FForm.CoverThreadTerminated;
end;

// ============================================================================
// Cover check timer: polls for downloaded covers and updates UI from main thread
// ============================================================================



procedure TNonSteamCoverThread.DoUpdateImage;
var
  ScaledBmp: TBitmap;
  CardPanel: TPanel;
  CardImage: TImage;
  j: Integer;
begin
  if not Assigned(FForm) or (FForm.FNonSteamCoverThread <> Self) then Exit;
  if not Assigned(FForm.FCardPanels) or not Assigned(FForm.FOrigCovers) then Exit;
  if not FileExists(FCurrentPath) then Exit;
  if (FCurrentCardIdx < 0) or (FCurrentCardIdx >= FForm.FCardPanels.Count) then Exit;

  CardPanel := TPanel(FForm.FCardPanels[FCurrentCardIdx]);
  CardImage := nil;
  for j := 0 to CardPanel.ControlCount - 1 do
    if CardPanel.Controls[j] is TImage then
    begin
      CardImage := TImage(CardPanel.Controls[j]);
      Break;
    end;
  if not Assigned(CardImage) then Exit;

  try
    if not LoadPictureByMagic(CardImage.Picture, FCurrentPath) then Exit;
    ScaledBmp := TBitmap.Create;
    try
      ScaledBmp.SetSize(CARD_W, CARD_H);
      DrawCoverAspectFill(ScaledBmp, CardImage.Picture.Graphic);
      ProcessCoverBitmap(ScaledBmp, GRAD_H);
      CardImage.Picture.Bitmap.Assign(ScaledBmp);
      if (FCurrentCardIdx >= 0) and (FCurrentCardIdx < FForm.FOrigCovers.Count) then
      begin
        if FForm.FOrigCovers[FCurrentCardIdx] <> nil then
          TLazIntfImage(FForm.FOrigCovers[FCurrentCardIdx]).Free;
        FForm.FOrigCovers[FCurrentCardIdx] := ScaledBmp.CreateIntfImage;
      end;
    finally
      ScaledBmp.Free;
    end;
    for j := 0 to CardPanel.ControlCount - 1 do
      if (CardPanel.Controls[j] is TLabel) and (CardPanel.Controls[j].Tag = 9991) then
      begin
        CardPanel.Controls[j].Visible := FCurrentIsFallback;
        Break;
      end;
    FForm.ApplyCardBrightness(CardPanel, 100);
  except
  end;
end;

procedure TNonSteamCoverThread.DoGenerateFallback;
begin
  GenerateFallbackCover(FCurrentPath, FForm);
end;



procedure TNonSteamCoverThread.Execute;
var
  i: Integer;
  AppId, ResolvedCoverPath: string;
  GotCover, IsFallbackCover: Boolean;
  SearchName: string;
begin
  for i := 0 to High(FItems) do
  begin
    if Terminated then Break;

    // Already cached?
    if FileExists(FItems[i].CachePath) then
    begin
      if FileSize(FItems[i].CachePath) <= 2048 then
      begin
        DeleteFile(FItems[i].CachePath);
        DeleteFile(FItems[i].CachePath + '.fallback');
      end
      else
      begin
        if FileExists(FItems[i].CachePath + '.fallback') then
          GenerateFallbackCover(FItems[i].CachePath, FForm);
        FCurrentCardIdx := FItems[i].CardIndex;
        FCurrentPath := FItems[i].CachePath;
        FCurrentIsFallback := FileExists(FItems[i].CachePath + '.fallback');
        Synchronize(@DoUpdateImage);
        Continue;
      end;
    end;

    // Local providers (multi-format cache, game folder, Heroic, Lutris)
    ResolvedCoverPath := '';
    if ResolveNonSteamLocalCover(FItems[i].GameName, FItems[i].SubPath,
         ResolvedCoverPath) then
    begin
      FCurrentCardIdx := FItems[i].CardIndex;
      FCurrentPath := ResolvedCoverPath;
      FCurrentIsFallback := FileExists(ResolvedCoverPath + '.fallback');
      Synchronize(@DoUpdateImage);
      Continue;
    end;

    WriteLn(StdErr, '[NonSteamCoverThread] Processing GameName="', FItems[i].GameName, '" CachePath="', FItems[i].CachePath, '"');

    GotCover := False;
    IsFallbackCover := False;
    SearchName := ResolveUnofficialPortName(FItems[i].GameName);

    // 1st attempt: Steam Store API
    if Assigned(FForm) and not FForm.FClosing then
      if FForm.SearchSteamStoreGame(SearchName, AppId) then
        if FForm.DownloadSteamCover(AppId, FItems[i].CachePath) then
        begin
          GotCover := True;
          DeleteFile(FItems[i].CachePath + '.fallback');
        end;

    // 2nd attempt: Web image search
    if not GotCover and Assigned(FForm) and not FForm.FClosing then
      if FForm.SearchWebCover(SearchName, FItems[i].CachePath) then
      begin
        GotCover := True;
        DeleteFile(FItems[i].CachePath + '.fallback');
      end;

    // 3rd attempt: GOverlay Icon fallback
    if not GotCover or (not FileExists(FItems[i].CachePath)) or
       (FileSize(FItems[i].CachePath) <= 2048) then
    begin
      WriteLn(StdErr, '[NonSteamCoverThread] CDN & Web search failed. Generating GOverlay fallback');
      DeleteFile(FItems[i].CachePath);
      FCurrentPath := FItems[i].CachePath;
      Synchronize(@DoGenerateFallback);
      GotCover := True;
      IsFallbackCover := True;
    end;

    if GotCover or FileExists(FItems[i].CachePath) then
    begin
      WriteLn(StdErr, '[NonSteamCoverThread] Updating image card index=', FItems[i].CardIndex, ' path=', FItems[i].CachePath);
      FCurrentCardIdx := FItems[i].CardIndex;
      FCurrentPath := FItems[i].CachePath;
      FCurrentIsFallback := IsFallbackCover or FileExists(FItems[i].CachePath + '.fallback');
      Synchronize(@DoUpdateImage);
    end;
  end;
end;



procedure ProcessCoverBitmap(Bmp: TBitmap; GradH: Integer);
const
  CORNER_R = 8;
var
  IntfImg: TLazIntfImage;
  ResultBmp: TBitmap;
  Stride, BPP, W, H: Integer;
  Row: PByte;
  x, y, px, DimPct, distSq, dx, dy: Integer;
  dist, factor: Double;
  ThemeBg: TColor;
  BgR, BgG, BgB: Byte;
  IsCorner: Boolean;
begin
  W := Bmp.Width;
  H := Bmp.Height;
  if (W = 0) or (H = 0) then Exit;

  if CurrentTheme = tmLight then
    ThemeBg := LightBackgroundColor
  else
    ThemeBg := RGBToColor(22, 26, 40);
  BgR := Red(ThemeBg);
  BgG := Green(ThemeBg);
  BgB := Blue(ThemeBg);

  IntfImg := TLazIntfImage.Create(W, H);
  try
    IntfImg.LoadFromBitmap(Bmp.Handle, 0);
    Stride := IntfImg.DataDescription.BytesPerLine;
    BPP    := IntfImg.DataDescription.BitsPerPixel div 8;
    if BPP < 3 then Exit;

    for y := 0 to H - 1 do
    begin
      if y >= H - GradH then
        DimPct := Round((y - (H - GradH)) / GradH * 88)
      else if y < 32 then
        DimPct := Round((32 - y) / 32 * 50)
      else
        DimPct := 0;

      Row := IntfImg.PixelData + PtrUInt(y * Stride);
      for x := 0 to W - 1 do
      begin
        px := x * BPP;

        if DimPct > 0 then
        begin
          Row[px]   := Byte(Integer(Row[px])   * (100 - DimPct) div 100);
          Row[px+1] := Byte(Integer(Row[px+1]) * (100 - DimPct) div 100);
          Row[px+2] := Byte(Integer(Row[px+2]) * (100 - DimPct) div 100);
        end;

        IsCorner := False;
        dx := 0; dy := 0;
        if (x < CORNER_R) and (y < CORNER_R) then
        begin
          dx := (CORNER_R - 1) - x;
          dy := (CORNER_R - 1) - y;
          IsCorner := True;
        end
        else if (x >= W - CORNER_R) and (y < CORNER_R) then
        begin
          dx := x - (W - CORNER_R);
          dy := (CORNER_R - 1) - y;
          IsCorner := True;
        end
        else if (x < CORNER_R) and (y >= H - CORNER_R) then
        begin
          dx := (CORNER_R - 1) - x;
          dy := y - (H - CORNER_R);
          IsCorner := True;
        end
        else if (x >= W - CORNER_R) and (y >= H - CORNER_R) then
        begin
          dx := x - (W - CORNER_R);
          dy := y - (H - CORNER_R);
          IsCorner := True;
        end;

        if IsCorner then
        begin
          distSq := dx * dx + dy * dy;
          if distSq >= CORNER_R * CORNER_R then
          begin
            Row[px]   := BgB;
            Row[px+1] := BgG;
            Row[px+2] := BgR;
          end
          else if distSq >= (CORNER_R - 1) * (CORNER_R - 1) then
          begin
            dist := Sqrt(distSq);
            factor := dist - (CORNER_R - 1);
            if factor > 1.0 then factor := 1.0;
            if factor < 0.0 then factor := 0.0;
            Row[px]   := Byte(Round(Row[px]   * (1.0 - factor) + BgB * factor));
            Row[px+1] := Byte(Round(Row[px+1] * (1.0 - factor) + BgG * factor));
            Row[px+2] := Byte(Round(Row[px+2] * (1.0 - factor) + BgR * factor));
          end;
        end;
      end;
    end;

    ResultBmp := TBitmap.Create;
    try
      ResultBmp.LoadFromIntfImage(IntfImg);
      Bmp.Assign(ResultBmp);
    finally
      ResultBmp.Free;
    end;
  finally
    IntfImg.Free;
  end;
end;



procedure TGamesTabHelper.InitGamesTab;
var
  OpenFolderItem: TMenuItem;
  UninstallItem: TMenuItem;
  GamesBgPB: TPaintBox;
  IconPath: string;
  Bmp: TBitmap;
  IconColor: TColor;
  x, y: Integer;
  Clr: TColor;
  Gray: Byte;
begin
  with FForm do
  begin
  FCardPanels := TList.Create;
  FOrigCovers := TList.Create;

  // Right-click context menu for game cards
  FGameCardMenu := TPopupMenu.Create(FForm);

  // Dedicated 16x16 image list for the menu — drawn in greyscale
  FGameMenuImgList := TImageList.Create(FForm);
  FGameMenuImgList.Width := 16;
  FGameMenuImgList.Height := 16;

  IconColor := RGBToColor(180, 180, 180);

  // --- Icon 0: Folder (greyscale) ---
  Bmp := TBitmap.Create;
  try
    Bmp.SetSize(16, 16);
    Bmp.Canvas.Brush.Color := clFuchsia;
    Bmp.Canvas.FillRect(0, 0, 16, 16);
    Bmp.Canvas.Pen.Color := IconColor;
    Bmp.Canvas.Brush.Color := IconColor;
    Bmp.Canvas.Rectangle(2, 3, 8, 6);   // tab
    Bmp.Canvas.Rectangle(2, 5, 14, 13); // body
    FGameMenuImgList.AddMasked(Bmp, clFuchsia);
  finally
    Bmp.Free;
  end;

  // --- Icon 1: Wine prefix (greyscale copy of iconsImageList[38]) ---
  if Assigned(iconsImageList) and (iconsImageList.Count > 38) then
  begin
    Bmp := TBitmap.Create;
    try
      Bmp.SetSize(16, 16);
      Bmp.Canvas.Brush.Color := clFuchsia;
      Bmp.Canvas.FillRect(0, 0, 16, 16);
      iconsImageList.Draw(Bmp.Canvas, 0, 0, 38);
      // Convert every non-mask pixel to greyscale
      for y := 0 to 15 do
        for x := 0 to 15 do
        begin
          Clr := Bmp.Canvas.Pixels[x, y];
          if Clr <> clFuchsia then
          begin
            Gray := (Red(Clr) + Green(Clr) + Blue(Clr)) div 3;
            Bmp.Canvas.Pixels[x, y] := RGBToColor(Gray, Gray, Gray);
          end;
        end;
      FGameMenuImgList.AddMasked(Bmp, clFuchsia);
    finally
      Bmp.Free;
    end;
  end
  else
  begin
    // Fallback: simple wine-glass silhouette
    Bmp := TBitmap.Create;
    try
      Bmp.SetSize(16, 16);
      Bmp.Canvas.Brush.Color := clFuchsia;
      Bmp.Canvas.FillRect(0, 0, 16, 16);
      Bmp.Canvas.Pen.Color := IconColor;
      Bmp.Canvas.Brush.Color := IconColor;
      Bmp.Canvas.RoundRect(4, 2, 12, 7, 6, 6); // bowl
      Bmp.Canvas.Rectangle(7, 7, 9, 12);       // stem
      Bmp.Canvas.Rectangle(4, 12, 12, 14);     // base
      FGameMenuImgList.AddMasked(Bmp, clFuchsia);
    finally
      Bmp.Free;
    end;
  end;

  // --- Icon 2: Trash / Uninstall (greyscale) ---
  Bmp := TBitmap.Create;
  try
    Bmp.SetSize(16, 16);
    Bmp.Canvas.Brush.Color := clFuchsia;
    Bmp.Canvas.FillRect(0, 0, 16, 16);
    Bmp.Canvas.Pen.Color := IconColor;
    Bmp.Canvas.Brush.Color := IconColor;
    Bmp.Canvas.Rectangle(3, 2, 13, 4);  // lid
    Bmp.Canvas.Rectangle(4, 4, 12, 14); // body
    Bmp.Canvas.Pen.Color := clFuchsia;
    Bmp.Canvas.MoveTo(6, 6); Bmp.Canvas.LineTo(6, 12);
    Bmp.Canvas.MoveTo(9, 6); Bmp.Canvas.LineTo(9, 12);
    FGameMenuImgList.AddMasked(Bmp, clFuchsia);
  finally
    Bmp.Free;
  end;

  // --- Icon 3: Clone / Copy (greyscale) ---
  Bmp := TBitmap.Create;
  try
    Bmp.SetSize(16, 16);
    Bmp.Canvas.Brush.Color := clFuchsia;
    Bmp.Canvas.FillRect(0, 0, 16, 16);
    Bmp.Canvas.Pen.Color := IconColor;
    Bmp.Canvas.Brush.Color := clFuchsia;
    Bmp.Canvas.Rectangle(5, 2, 14, 11);
    Bmp.Canvas.Brush.Color := RGBToColor(22, 26, 40);
    Bmp.Canvas.Rectangle(2, 5, 11, 14);
    FGameMenuImgList.AddMasked(Bmp, clFuchsia);
  finally
    Bmp.Free;
  end;

  // --- Icon 4: Image / Picture frame (Set custom cover parent) ---
  Bmp := TBitmap.Create;
  try
    Bmp.SetSize(16, 16);
    Bmp.Canvas.Brush.Color := clFuchsia;
    Bmp.Canvas.FillRect(0, 0, 16, 16);
    Bmp.Canvas.Pen.Color := IconColor;
    Bmp.Canvas.Brush.Color := clFuchsia;
    Bmp.Canvas.Rectangle(2, 2, 14, 14); // outer frame
    // Sun / Moon dot
    Bmp.Canvas.Brush.Color := IconColor;
    Bmp.Canvas.Ellipse(4, 4, 7, 7);
    // Mountain triangle / diagonal lines
    Bmp.Canvas.Polyline([Point(3, 12), Point(7, 7), Point(10, 11), Point(13, 8), Point(13, 12)]);
    FGameMenuImgList.AddMasked(Bmp, clFuchsia);
  finally
    Bmp.Free;
  end;

  // --- Icon 5: Select file (File / document) ---
  Bmp := TBitmap.Create;
  try
    Bmp.SetSize(16, 16);
    Bmp.Canvas.Brush.Color := clFuchsia;
    Bmp.Canvas.FillRect(0, 0, 16, 16);
    Bmp.Canvas.Pen.Color := IconColor;
    Bmp.Canvas.Brush.Color := IconColor;
    Bmp.Canvas.Rectangle(3, 2, 10, 14); // document body
    Bmp.Canvas.Rectangle(9, 2, 13, 6);   // corner fold
    Bmp.Canvas.Pen.Color := clFuchsia;
    Bmp.Canvas.MoveTo(5, 6); Bmp.Canvas.LineTo(9, 6);
    Bmp.Canvas.MoveTo(5, 8); Bmp.Canvas.LineTo(11, 8);
    Bmp.Canvas.MoveTo(5, 10); Bmp.Canvas.LineTo(11, 10);
    FGameMenuImgList.AddMasked(Bmp, clFuchsia);
  finally
    Bmp.Free;
  end;

  // --- Icon 6: Set URL (Globe / Link) ---
  Bmp := TBitmap.Create;
  try
    Bmp.SetSize(16, 16);
    Bmp.Canvas.Brush.Color := clFuchsia;
    Bmp.Canvas.FillRect(0, 0, 16, 16);
    Bmp.Canvas.Pen.Color := IconColor;
    Bmp.Canvas.Brush.Color := clFuchsia;
    Bmp.Canvas.Ellipse(2, 2, 14, 14);     // globe outline
    Bmp.Canvas.MoveTo(2, 8); Bmp.Canvas.LineTo(14, 8); // equator
    Bmp.Canvas.MoveTo(8, 2); Bmp.Canvas.LineTo(8, 14); // meridian
    Bmp.Canvas.Ellipse(5, 2, 11, 14);    // inner curved meridian
    FGameMenuImgList.AddMasked(Bmp, clFuchsia);
  finally
    Bmp.Free;
  end;

  // --- Icon 7: Reset cover art (Refresh / Undo circle) ---
  Bmp := TBitmap.Create;
  try
    Bmp.SetSize(16, 16);
    Bmp.Canvas.Brush.Color := clFuchsia;
    Bmp.Canvas.FillRect(0, 0, 16, 16);
    Bmp.Canvas.Pen.Color := IconColor;
    Bmp.Canvas.Brush.Color := clFuchsia;
    Bmp.Canvas.Arc(3, 3, 13, 13, 0, 270 * 16); // partial circle
    Bmp.Canvas.Brush.Color := IconColor;
    Bmp.Canvas.Polygon([Point(8, 1), Point(8, 5), Point(12, 3)]); // arrow head
    FGameMenuImgList.AddMasked(Bmp, clFuchsia);
  finally
    Bmp.Free;
  end;

  FGameCardMenu.Images := FGameMenuImgList;

  OpenFolderItem := TMenuItem.Create(FGameCardMenu);
  OpenFolderItem.Caption := 'Open install folder';
  OpenFolderItem.ImageIndex := 0;
  OpenFolderItem.OnClick := @GameCardOpenFolderClick;
  FGameCardMenu.Items.Add(OpenFolderItem);

  FOpenPrefixMenuItem := TMenuItem.Create(FGameCardMenu);
  FOpenPrefixMenuItem.Caption := 'Open prefix folder';
  FOpenPrefixMenuItem.ImageIndex := 1;
  FOpenPrefixMenuItem.OnClick := @GameCardOpenPrefixClick;
  FGameCardMenu.Items.Add(FOpenPrefixMenuItem);

  FCloneGlobalMenuItem := TMenuItem.Create(FGameCardMenu);
  FCloneGlobalMenuItem.Caption := 'Clone global configs';
  FCloneGlobalMenuItem.ImageIndex := 3;
  FCloneGlobalMenuItem.OnClick := @GameCardCloneGlobalClick;
  FGameCardMenu.Items.Add(FCloneGlobalMenuItem);

  // Runtime profile selection: does the unified bgmod load this game's profile?
  FGameSpecificMenuItem := TMenuItem.Create(FGameCardMenu);
  FGameSpecificMenuItem.Caption := 'Use game-specific settings';
  FGameSpecificMenuItem.OnClick := @Self.GameCardGameSpecificClick;
  FGameCardMenu.Items.Add(FGameSpecificMenuItem);

  FSetCoverMenuItem := TMenuItem.Create(FGameCardMenu);
  FSetCoverMenuItem.Caption := 'Set custom cover';
  FSetCoverMenuItem.ImageIndex := 4;
  FGameCardMenu.Items.Add(FSetCoverMenuItem);

  FSetCoverFileMenuItem := TMenuItem.Create(FSetCoverMenuItem);
  FSetCoverFileMenuItem.Caption := 'Select file...';
  FSetCoverFileMenuItem.ImageIndex := 5;
  FSetCoverFileMenuItem.OnClick := @GameCardSetCoverClick;
  FSetCoverMenuItem.Add(FSetCoverFileMenuItem);

  FSetCoverUrlMenuItem := TMenuItem.Create(FSetCoverMenuItem);
  FSetCoverUrlMenuItem.Caption := 'Set URL...';
  FSetCoverUrlMenuItem.ImageIndex := 6;
  FSetCoverUrlMenuItem.OnClick := @GameCardSetCoverUrlClick;
  FSetCoverMenuItem.Add(FSetCoverUrlMenuItem);

  FResetCoverMenuItem := TMenuItem.Create(FGameCardMenu);
  FResetCoverMenuItem.Caption := 'Reset cover art';
  FResetCoverMenuItem.ImageIndex := 7;
  FResetCoverMenuItem.OnClick := @GameCardResetCoverClick;
  FGameCardMenu.Items.Add(FResetCoverMenuItem);

  FUninstallSeparatorMenuItem := TMenuItem.Create(FGameCardMenu);
  FUninstallSeparatorMenuItem.Caption := '-';
  FGameCardMenu.Items.Add(FUninstallSeparatorMenuItem);

  FUninstallMenuItem := TMenuItem.Create(FGameCardMenu);
  FUninstallMenuItem.Caption := 'Uninstall changes';
  FUninstallMenuItem.ImageIndex := 2;
  FUninstallMenuItem.OnClick := @GameCardUninstallClick;
  FGameCardMenu.Items.Add(FUninstallMenuItem);

  FGamesScrollBox := TScrollBox.Create(FForm);
  FGamesScrollBox.Parent := gamesTabSheet;
  FGamesScrollBox.Align := alClient;
  FGamesScrollBox.AutoScroll := True;
  FGamesScrollBox.BorderStyle := bsNone;
  FGamesScrollBox.HorzScrollBar.Visible := False;
  FGamesScrollBox.Color := RGBToColor(22, 26, 40);
  FGamesScrollBox.ParentColor := False;
  FGamesScrollBox.OnResize := @GamesScrollBoxResize;
  ApplyModernScrollBarStylesheet(FGamesScrollBox);

  // Navy background paintbox — created before FGamesPanel so it sits behind the cards
  GamesBgPB := TPaintBox.Create(FForm);
  GamesBgPB.Parent  := FGamesScrollBox;
  GamesBgPB.Align   := alClient;
  GamesBgPB.OnPaint := @PresetsBgBoxPaint;

  FGamesPanel := TPanel.Create(FForm);
  FGamesPanel.Parent := FGamesScrollBox;
  FGamesPanel.Caption := '';
  FGamesPanel.BevelOuter := bvNone;
  FGamesPanel.Color := RGBToColor(22, 26, 40);
  FGamesPanel.Left := 0;
  FGamesPanel.Top := 0;
  FGamesPanel.Width := 800;
  FGamesPanel.Height := 100;
  FGamesPanel.OnPaint := @PresetsWrapperPaint;
  FGamesPanel.OnClick := @GamesEmptySpaceClick;
  FGamesScrollBox.OnClick := @GamesEmptySpaceClick;

  InitLibraryHeroAndFilters;
  InitGlobalCard;

  // Cache badge icons for corner ribbon (loaded once, reused per card)
  FMangoIconGfx := TPortableNetworkGraphic.Create;
  IconPath := GetAppBaseDir + 'assets/icons/mango-active.png';
  if FileExists(IconPath) then try FMangoIconGfx.LoadFromFile(IconPath); except end;

  FOptiIconGfx := TPortableNetworkGraphic.Create;
  IconPath := GetAppBaseDir + 'assets/icons/scale-up2-active.png';
  if FileExists(IconPath) then try FOptiIconGfx.LoadFromFile(IconPath); except end;

  // Navy background for the bottom bar
  goverlaybarPanel.OnPaint := @PresetsWrapperPaint;

  // Quick preview button — icon-only, sits immediately left of popupBitBtn.
  FPreviewBtn := TBitBtn.Create(FForm);
  FPreviewBtn.Parent      := goverlaybarPanel;
  // Align height (30) and vertical position (5) with the rest of the bar
  FPreviewBtn.SetBounds(684, 5, 28, 30);
  FPreviewBtn.AnchorSideLeft.Control := nil;
  if Assigned(popupBitBtn) then
  begin
    FPreviewBtn.AnchorSideRight.Control := popupBitBtn;
    FPreviewBtn.AnchorSideRight.Side    := asrLeft;
    FPreviewBtn.BorderSpacing.Right     := 6;
  end;
  FPreviewBtn.Anchors     := [akRight, akBottom];
  FPreviewBtn.Caption     := '▶';
  FPreviewBtn.Color       := $00445566;
  FPreviewBtn.Font.Color  := clWhite;
  FPreviewBtn.Font.Size   := 10;
  FPreviewBtn.Font.Style  := [fsBold];
  FPreviewBtn.Font.Name   := 'Noto Sans';
  FPreviewBtn.Hint        := 'Launch a quick preview cube (pascube / vkcube)';
  FPreviewBtn.ShowHint    := True;
  FPreviewBtn.OnClick     := @PreviewBtnClick;

  // Re-anchor commandPanel so it stops at the left edge of FPreviewBtn,
  // preventing the panel from drawing over the preview button.
  commandPanel.AnchorSideRight.Control := FPreviewBtn;
  commandPanel.AnchorSideRight.Side    := asrLeft;
  commandPanel.BorderSpacing.Right     := 6;

  // Informative hint for the launch-command box
  commandPanel.Hint := 'Copy this command and paste it into the game''s Launch Options in Steam.';
  commandPanel.ShowHint := True;

  end;
end;

procedure TGamesTabHelper.DiscoverSteamGames(var AGames: TGameDiscoveryArray);
var
  Libraries: TStringList;
  i: Integer;
  LibPath, AcfContent, AppID, GameName, InstallDir, LowerName: string;
  SR: TSearchRec;
  AcfFile: TStringList;
begin
  Libraries := TStringList.Create;
  try
    FForm.GetSteamLibraries(Libraries);
    for i := 0 to Libraries.Count - 1 do
    begin
      LibPath := Libraries[i];
      if FindFirst(LibPath + '/appmanifest_*.acf', faAnyFile, SR) = 0 then
      begin
        repeat
          AcfFile := TStringList.Create;
          try
            AcfFile.LoadFromFile(LibPath + '/' + SR.Name);
            AcfContent := AcfFile.Text;
          finally
            AcfFile.Free;
          end;

          AppID      := FForm.ParseAcfValue(AcfContent, 'appid');
          GameName   := FForm.ParseAcfValue(AcfContent, 'name');
          InstallDir := FForm.ParseAcfValue(AcfContent, 'installdir');
          if (AppID = '') or (GameName = '') then
            Continue;

          // Skip non-game Steam entries (runtimes, tools, redistributables)
          LowerName := LowerCase(GameName);
          if (Pos('proton', LowerName) > 0) or
             (Pos('steamworks', LowerName) > 0) or
             (Pos('steam linux runtime', LowerName) > 0) or
             (Pos('redistributable', LowerName) > 0) or
             (Pos('steam sdk', LowerName) > 0) then
            Continue;

          SetLength(AGames, Length(AGames) + 1);
          AGames[High(AGames)] := Default(TGameDiscoveryItem);
          AGames[High(AGames)].Kind := gkSteam;
          AGames[High(AGames)].Source := gsSteam;
          AGames[High(AGames)].Name := GameName;
          AGames[High(AGames)].AppID := AppID;
          AGames[High(AGames)].InstallDir := InstallDir;
          AGames[High(AGames)].LibPath := LibPath;
          AGames[High(AGames)].SubPath := '';
          AGames[High(AGames)].IsAppImage := False;
          AGames[High(AGames)].IsNativeLinux := False;
          AGames[High(AGames)].CoverPath := '';
        until FindNext(SR) <> 0;
        FindClose(SR);
      end;
    end;
  finally
    Libraries.Free;
  end;
end;

procedure TGamesTabHelper.DiscoverSteamShortcuts(var AGames: TGameDiscoveryArray);
const
  USERDATA_BASES: array[0..3] of string = (
    '.local/share/Steam/userdata',
    '.steam/steam/userdata',
    '.steam/root/userdata',
    '.var/app/com.valvesoftware.Steam/.local/share/Steam/userdata'
  );
var
  HomeDir, BaseDir, CandidateVdf, ResolvedVdf: string;
  Visited: TStringList;
  SR: TSearchRec;
  i: Integer;
begin
  HomeDir := IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME'));
  if Trim(HomeDir) = PathDelim then
    HomeDir := IncludeTrailingPathDelimiter(GetUserDir);

  Visited := TStringList.Create;
  Visited.Sorted := True;
  Visited.Duplicates := dupIgnore;
  try
    for i := Low(USERDATA_BASES) to High(USERDATA_BASES) do
    begin
      BaseDir := HomeDir + USERDATA_BASES[i];
      if not DirectoryExists(BaseDir) then Continue;
      if FindFirst(IncludeTrailingPathDelimiter(BaseDir) + '*', faDirectory, SR) = 0 then
      begin
        try
          repeat
            if (SR.Name = '.') or (SR.Name = '..') or ((SR.Attr and faDirectory) = 0) then
              Continue;
            CandidateVdf := IncludeTrailingPathDelimiter(BaseDir) + SR.Name + '/config/shortcuts.vdf';
            if not FileExists(CandidateVdf) then Continue;
            ResolvedVdf := ResolveRealPathSafe(CandidateVdf);
            if ResolvedVdf = '' then ResolvedVdf := CandidateVdf;
            if Visited.IndexOf(ResolvedVdf) >= 0 then Continue;
            Visited.Add(ResolvedVdf);
            ParseSteamShortcutsVdf(ResolvedVdf, AGames);
          until FindNext(SR) <> 0;
        finally
          FindClose(SR);
        end;
      end;
    end;
  finally
    Visited.Free;
  end;
end;

procedure TGamesTabHelper.DiscoverHeroicGames(var AGames: TGameDiscoveryArray);
var
  HomeDir: string;
begin
  HomeDir := IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME'));
  if Trim(HomeDir) = PathDelim then
    HomeDir := IncludeTrailingPathDelimiter(GetUserDir);

  DiscoverHeroicGamesInDir(HomeDir + '.config/heroic/', AGames);
  DiscoverHeroicGamesInDir(HomeDir + '.var/app/com.heroicgameslauncher.hgl/config/heroic/', AGames);
end;

procedure TGamesTabHelper.DiscoverFaugusGames(var AGames: TGameDiscoveryArray);
var
  HomeDir: string;
begin
  HomeDir := IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME'));
  if Trim(HomeDir) = PathDelim then
    HomeDir := IncludeTrailingPathDelimiter(GetUserDir);

  ParseFaugusGamesJson(HomeDir + '.local/share/faugus-launcher/games.json', AGames);
  ParseFaugusGamesJson(HomeDir + '.config/faugus-launcher/games.json', AGames);
  ParseFaugusGamesJson(HomeDir + '.var/app/io.github.Faugus.faugus-launcher/data/faugus-launcher/games.json', AGames);
  ParseFaugusGamesJson(HomeDir + '.var/app/io.github.Faugus.faugus-launcher/config/faugus-launcher/games.json', AGames);
end;

procedure TGamesTabHelper.DiscoverNonSteamGames(var AGames: TGameDiscoveryArray);
var
  NonSteamFile, FolderPath: string;
  Lines: TStringList;
  I: Integer;
begin
  NonSteamFile := IncludeTrailingPathDelimiter(TConfigManager.GetGoverlayFolder) + 'nonsteam_folders.txt';
  if not FileExists(NonSteamFile) then Exit;

  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(NonSteamFile);
    for I := 0 to Lines.Count - 1 do
    begin
      FolderPath := Trim(Lines[I]);
      if (FolderPath = '') or not DirectoryExists(FolderPath) then
        Continue;
      DiscoverNonSteamFolder(FolderPath, AGames, @NormalizeAppImageName);
    end;
  finally
    Lines.Free;
  end;
end;

function CompareGameDiscoveryItems(const ItemA, ItemB: TGameDiscoveryItem): Integer;
begin
  Result := AnsiCompareText(ItemA.Name, ItemB.Name);
  if Result = 0 then
  begin
    if ItemA.Kind <> ItemB.Kind then
    begin
      if ItemA.Kind = gkSteam then Result := -1 else Result := 1;
    end
    else if ItemA.Kind = gkSteam then
      Result := AnsiCompareText(ItemA.AppID, ItemB.AppID)
    else
      Result := AnsiCompareText(ItemA.SubPath, ItemB.SubPath);
  end;
end;

procedure QuickSortGameDiscovery(var AList: TGameDiscoveryArray; L, R: Integer);
var
  I, J: Integer;
  Pivot, Temp: TGameDiscoveryItem;
begin
  if L >= R then Exit;
  I := L;
  J := R;
  Pivot := AList[L + (R - L) div 2];
  repeat
    while CompareGameDiscoveryItems(AList[I], Pivot) < 0 do Inc(I);
    while CompareGameDiscoveryItems(AList[J], Pivot) > 0 do Dec(J);
    if I <= J then
    begin
      Temp := AList[I];
      AList[I] := AList[J];
      AList[J] := Temp;
      Inc(I);
      Dec(J);
    end;
  until I > J;
  if L < J then QuickSortGameDiscovery(AList, L, J);
  if I < R then QuickSortGameDiscovery(AList, I, R);
end;

procedure TGamesTabHelper.SortDiscoveredGames(var AGames: TGameDiscoveryArray);
begin
  if Length(AGames) > 1 then
    QuickSortGameDiscovery(AGames, 0, High(AGames));
end;

procedure TGamesTabHelper.CreateSingleGameCard(const AGame: TGameDiscoveryItem;
  AIndex, ACardsPerRow, ARowMargin: Integer;
  const AHomeDir, ACacheDir, ANonSteamCacheDir: string;
  APendingIDs: TStringList; APendingImages: TList;
  var APendingItems: TNonSteamCoverItemArray; var APendingCount: Integer);
var
  CardX, CardY: Integer;
  AppID, GameName, ImagePath, CustomImagePath, InstallDir, IconPath, SubPath: string;
  LibPath, GameCfgDir, CachePath: string;
  ResolvedCover, CoverMarkerPath: string;
  CardPanel: TPanel;
  CardImage: TImage;
  BdgLbl: TLabel;
  BdgImg: TImage;
  ScaledBmp: TBitmap;
  HasMango, HasVkBasalt, HasOptiScaler, HasTweaks, HasCover, IsAppImage: Boolean;
  TweakLines: TStringList;
  k, BadgeCount: Integer;
  BdgHint: string;
begin
  with FForm do
  begin
    // Reserve slot #0 for the pinned Global card when the All filter is active.
    if Assigned(FGlobalCardPanel) and (FActiveFilter = glfAll) then
    begin
      CardX := ARowMargin + ((AIndex + 1) mod ACardsPerRow) * (CARD_W + ARowMargin);
      CardY := GetGridTopOffset + ARowMargin + ((AIndex + 1) div ACardsPerRow) * (CARD_H + ARowMargin);
    end
    else
    begin
      CardX := ARowMargin + (AIndex mod ACardsPerRow) * (CARD_W + ARowMargin);
      CardY := GetGridTopOffset + ARowMargin + (AIndex div ACardsPerRow) * (CARD_H + ARowMargin);
    end;

    CardPanel := TPanel.Create(FForm);
    CardPanel.Parent := FGamesPanel;
    CardPanel.SetBounds(CardX, CardY, CARD_W, CARD_H);
    CardPanel.BevelOuter := bvNone;
    CardPanel.BevelInner := bvNone;
    CardPanel.BorderWidth := 0;
    CardPanel.Caption := '';
    CardPanel.Color := RGBToColor(22, 26, 40);  // modern card elevation (matches rounded-corner bg)
    CardPanel.ShowHint := True;
    CardPanel.OnMouseEnter := @GameCardMouseEnter;
    CardPanel.OnMouseLeave := @GameCardMouseLeave;
    CardPanel.OnClick := @GameCardClick;
    CardPanel.OnMouseUp := @GameCardMouseUp;

    CardImage := TImage.Create(CardPanel);
    CardImage.Parent := CardPanel;
    CardImage.Tag := 9995;
    CardImage.SetBounds(0, 0, CARD_W, CARD_H);
    CardImage.Stretch := True;
    CardImage.Proportional := False;
    CardImage.Center := False;
    CardImage.AntialiasingMode := amOn;
    CardImage.ShowHint := True;
    CardImage.OnMouseEnter := @GameCardMouseEnter;
    CardImage.OnMouseLeave := @GameCardMouseLeave;
    CardImage.OnClick := @GameCardClick;
    CardImage.OnMouseUp := @GameCardMouseUp;

    HasCover := False;

    if AGame.Kind = gkSteam then
    begin
      AppID      := AGame.AppID;
      GameName   := AGame.Name;
      InstallDir := AGame.InstallDir;
      LibPath    := AGame.LibPath;

      CardPanel.Tag := 9999;  // marker: game card — excluded from theme color override
      CardPanel.Hint := '(' + AppID + ') ' + GameName + LineEnding + LibPath + '/common/' + InstallDir;
      CardImage.Hint := CardPanel.Hint;

      // Steam icon badge (top-left corner, light gray)
      BdgImg := TImage.Create(CardPanel);
      BdgImg.AntialiasingMode := amOn;
      BdgImg.Tag := 1;  // platform badge — preserve on uninstall
      BdgImg.Parent       := CardPanel;
      BdgImg.AutoSize     := False;
      BdgImg.SetBounds(6, 6, 22, 22);
      BdgImg.Stretch      := True;
      BdgImg.Proportional := True;
      BdgImg.Center       := True;
      BdgImg.Transparent  := True;
      IconPath := GetAppBaseDir + 'assets/icons/steam-icon.png';
      LoadCachedBadgeIcon(IconPath, BdgImg);
      BdgImg.Hint         := 'Steam Game';
      BdgImg.ShowHint     := True;
      BdgImg.BringToFront;
      BdgImg.OnMouseEnter := @GameCardMouseEnter;
      BdgImg.OnMouseLeave := @GameCardMouseLeave;
      BdgImg.OnClick      := @GameCardClick;
      BdgImg.OnMouseUp    := @GameCardMouseUp;

      // Look for a custom cover first; otherwise use Steam's local cover and
      // queue a CDN download when neither is available.
      if FindCustomCover(AppID, GameName, CustomImagePath) then
        ImagePath := CustomImagePath
      else
      begin
        ImagePath := AHomeDir + '.steam/steam/appcache/librarycache/' + AppID + '/library_600x900.jpg';
        if not FileExists(ImagePath) then
          ImagePath := AHomeDir + '.steam/steam/appcache/librarycache/' + AppID + '/header.jpg';
        if not FileExists(ImagePath) then
          ImagePath := AHomeDir + '.steam/root/appcache/librarycache/' + AppID + '/library_600x900.jpg';
        if not FileExists(ImagePath) then
          ImagePath := AHomeDir + '.steam/root/appcache/librarycache/' + AppID + '/header.jpg';
        if not FileExists(ImagePath) then
          ImagePath := AHomeDir + '.steam/debian-installation/appcache/librarycache/' + AppID + '/library_600x900.jpg';
        if not FileExists(ImagePath) then
          ImagePath := AHomeDir + '.steam/debian-installation/appcache/librarycache/' + AppID + '/header.jpg';
        if not FileExists(ImagePath) then
          ImagePath := AHomeDir + '.local/share/Steam/appcache/librarycache/' + AppID + '/library_600x900.jpg';
        if not FileExists(ImagePath) then
          ImagePath := AHomeDir + '.local/share/Steam/appcache/librarycache/' + AppID + '/header.jpg';
        if not FileExists(ImagePath) then
          ImagePath := AHomeDir + '.var/app/com.valvesoftware.Steam/data/Steam/appcache/librarycache/' + AppID + '/library_600x900.jpg';
        if not FileExists(ImagePath) then
          ImagePath := AHomeDir + '.var/app/com.valvesoftware.Steam/data/Steam/appcache/librarycache/' + AppID + '/header.jpg';
        if not FileExists(ImagePath) then
          ImagePath := AHomeDir + '.var/app/com.valvesoftware.Steam/.local/share/Steam/appcache/librarycache/' + AppID + '/library_600x900.jpg';
        if not FileExists(ImagePath) then
          ImagePath := AHomeDir + '.var/app/com.valvesoftware.Steam/.local/share/Steam/appcache/librarycache/' + AppID + '/header.jpg';
        // Also check the persistent cache from previous downloads
        if not FileExists(ImagePath) then
          ImagePath := ACacheDir + AppID + '.jpg';
      end;

      if FileExists(ImagePath) and (FileSize(ImagePath) > 0) then
      begin
        if FileExists(ImagePath + '.fallback') then
          GenerateFallbackCover(ImagePath, FForm);
        LoadPictureByMagic(CardImage.Picture, ImagePath);
      end
      else if Assigned(APendingIDs) and Assigned(APendingImages) then
      begin
        // No local image — will be downloaded by background thread
        APendingIDs.Add(AppID + '=' + GameName);
        APendingImages.Add(CardImage);
      end;
    end
    else
    begin
      // Non-Steam Game
      GameName   := AGame.Name;
      SubPath    := AGame.SubPath;
      IsAppImage := AGame.IsAppImage;

      CardPanel.Tag := 9997;  // marker: non-Steam card
      CardPanel.Hint := GameName + LineEnding + SubPath;
      CardImage.Hint := CardPanel.Hint;

      // Platform / launcher badge (top-left corner)
      BdgImg := TImage.Create(CardPanel);
      BdgImg.AntialiasingMode := amOn;
      BdgImg.Tag := 1;  // platform badge — preserve on uninstall
      BdgImg.Parent       := CardPanel;
      BdgImg.AutoSize     := False;
      BdgImg.SetBounds(6, 6, 22, 22);
      BdgImg.Stretch      := True;
      BdgImg.Proportional := True;
      BdgImg.Center       := True;
      BdgImg.Transparent  := True;

      IconPath := '';
      case AGame.Source of
        gsSteamShortcut:
        begin
          IconPath := GetAppBaseDir + 'assets/icons/steam-icon.png';
          if AGame.IsNativeLinux then
            BdgImg.Hint := 'Steam Non-Steam Shortcut (Native Linux)'
          else
            BdgImg.Hint := 'Steam Non-Steam Shortcut';
        end;
        gsHeroic:
        begin
          IconPath := GetAppBaseDir + 'assets/icons/heroic-icon.png';
          if AGame.IsNativeLinux then
            BdgImg.Hint := 'Heroic Games Launcher (Native Linux)'
          else
            BdgImg.Hint := 'Heroic Games Launcher';
        end;
        gsFaugus:
        begin
          IconPath := GetAppBaseDir + 'assets/icons/faugus-icon.png';
          BdgImg.Hint := 'Faugus Launcher';
        end;
      else
        if AGame.IsNativeLinux then
        begin
          IconPath := GetAppBaseDir + 'assets/icons/linux-badge.png';
          BdgImg.Hint := 'Native Linux Game';
        end
        else
          BdgImg.Hint := 'Non-Steam Game (Wine/Proton)';
      end;

      if (IconPath <> '') and LoadCachedBadgeIcon(IconPath, BdgImg) then
      begin
        // Loaded from cache or disk
      end
      else if Assigned(iconsImageList) then
        iconsImageList.GetBitmap(38, BdgImg.Picture.Bitmap)
      else
        LoadCachedBadgeIcon(GetAppBaseDir + 'assets/icons/game.png', BdgImg);

      BdgImg.ShowHint     := True;
      BdgImg.BringToFront;
      BdgImg.OnMouseEnter := @GameCardMouseEnter;
      BdgImg.OnMouseLeave := @GameCardMouseLeave;
      BdgImg.OnClick      := @GameCardClick;
      BdgImg.OnMouseUp    := @GameCardMouseUp;

      // Game name label at bottom
      BdgLbl := TLabel.Create(CardPanel);
      BdgLbl.Parent := CardPanel;
      BdgLbl.AutoSize := False;
      BdgLbl.SetBounds(4, CARD_H - 40, CARD_W - 8, 36);
      BdgLbl.Caption := GameName;
      BdgLbl.Font.Color := clWhite;
      BdgLbl.Font.Size := 9;
      BdgLbl.Font.Style := [fsBold];
      BdgLbl.Alignment := taCenter;
      BdgLbl.Layout := tlCenter;
      BdgLbl.WordWrap := True;
      BdgLbl.Transparent := True;
      BdgLbl.OnMouseEnter := @GameCardMouseEnter;
      BdgLbl.OnMouseLeave := @GameCardMouseLeave;
      BdgLbl.OnClick := @GameCardClick;
      BdgLbl.OnMouseUp := @GameCardMouseUp;
      BdgLbl.Tag := 9991;  // marker: non-Steam card title label
      BdgLbl.Hint := CardPanel.Hint;
      BdgLbl.ShowHint := True;

      // Try local artwork first (cache, game folder, Heroic, Lutris);
      // if missing queue async download.
      CachePath := ANonSteamCacheDir + SanitizeFileName(GameName) + '.jpg';
      HasCover := False;
      ResolvedCover := '';

      // Drop a corrupt/truncated legacy .jpg so resolution can retry.
      if FileExists(CachePath) and (FileSize(CachePath) <= 2048) then
      begin
        DeleteFile(CachePath);
        DeleteFile(CachePath + '.fallback');
      end;

      if FindCustomCover('', GameName, ResolvedCover) or
         ((AGame.CoverPath <> '') and
          TryLocalCoverFile(AGame.CoverPath, ResolvedCover)) or
         ResolveNonSteamLocalCover(GameName, SubPath, ResolvedCover) then
      begin
        if SameFileName(ResolvedCover, CachePath) and
           FileExists(CachePath + '.fallback') then
          GenerateFallbackCover(CachePath, FForm);
        HasCover := LoadPictureByMagic(CardImage.Picture, ResolvedCover);
      end;

      if IsAppImage and not HasCover then
      begin
        GenerateFallbackCover(CachePath, FForm);
        if FileExists(CachePath) and (FileSize(CachePath) > 0) then
          HasCover := LoadPictureByMagic(CardImage.Picture, CachePath);
      end;

      if HasCover then
        CoverMarkerPath := ResolvedCover
      else
        CoverMarkerPath := CachePath;
      BdgLbl.Visible := not (HasCover and not FileExists(CoverMarkerPath + '.fallback'));
    end;

    // Compute badges from game-specific config dir (if user configured it)
    GameCfgDir := GetGameConfigDir(GameName);
    HasMango      := FileExists(GameCfgDir + 'MangoHud.conf');
    HasVkBasalt   := FileExists(GameCfgDir + 'vkBasalt.conf') or FileExists(GameCfgDir + 'vkSumi.conf');
    HasOptiScaler := FileExists(GameCfgDir + 'OptiScaler.ini');
    HasTweaks := False;
    if FileExists(GameCfgDir + 'bgmod.conf') then
    begin
      TweakLines := TStringList.Create;
      try
        TweakLines.LoadFromFile(GameCfgDir + 'bgmod.conf');
        for k := 0 to TweakLines.Count - 1 do
          if Pos('GOVERLAY_TWEAKS=1', StringReplace(TweakLines[k], ' ', '', [rfReplaceAll])) > 0 then
          begin
            HasTweaks := True;
            Break;
          end;
      finally
        TweakLines.Free;
      end;
    end;

    BadgeCount := 0;
    if HasMango      then Inc(BadgeCount, 1);
    if HasVkBasalt   then Inc(BadgeCount, 2);
    if HasOptiScaler then Inc(BadgeCount, 4);
    if HasTweaks     then Inc(BadgeCount, 8);
    if BadgeCount > 0 then
    begin
      GameCfgDir := GetGameConfigDir(GameName);
      if IsGameProfileExplicitlyDisabled(GameCfgDir) then
        BadgeCount := 0;
    end;
    CardPanel.Tag := BadgeCount;

    if BadgeCount > 0 then
    begin
      BdgImg := TImage.Create(CardPanel);
      BdgImg.AntialiasingMode := amOn;
      BdgImg.Tag := 2;  // GOverlay badge — remove on uninstall
      BdgImg.Parent      := CardPanel;
      BdgImg.AutoSize    := False;
      BdgImg.SetBounds(CARD_W - 28, 6, 22, 22);
      BdgImg.BorderSpacing.Right := 6;
      BdgImg.BorderSpacing.Top   := 6;
      BdgImg.AnchorSide[akRight].Control := CardPanel;
      BdgImg.AnchorSide[akRight].Side    := asrBottom;
      BdgImg.AnchorSide[akTop].Control   := CardPanel;
      BdgImg.AnchorSide[akTop].Side      := asrTop;
      BdgImg.Anchors                     := [akTop, akRight];
      BdgImg.Stretch     := True;
      BdgImg.Proportional := True;
      BdgImg.Center      := True;
      BdgImg.Transparent := True;

      IconPath := GetAppBaseDir + 'assets/icons/goverlay.png';
      if not FileExists(IconPath) then
        IconPath := GetAppBaseDir + 'data/icons/128x128/goverlay.png';
      if not FileExists(IconPath) then
        IconPath := GetIconFile();

      LoadCachedBadgeIcon(IconPath, BdgImg);

      BdgHint := 'Enabled Goverlay Tools:';
      if HasMango then BdgHint := BdgHint + LineEnding + '• MangoHud: Enabled';
      if HasVkBasalt then BdgHint := BdgHint + LineEnding + '• vkBasalt: Enabled';
      if HasOptiScaler then BdgHint := BdgHint + LineEnding + '• OptiScaler: Enabled';
      if HasTweaks then BdgHint := BdgHint + LineEnding + '• Tweaks: Enabled';

      CardPanel.Hint := CardPanel.Hint + LineEnding + LineEnding + BdgHint;
      CardImage.Hint := CardPanel.Hint;
      BdgImg.Hint := CardPanel.Hint;
      BdgImg.ShowHint := True;

      BdgImg.BringToFront;
      BdgImg.OnMouseEnter := @GameCardMouseEnter;
      BdgImg.OnMouseLeave := @GameCardMouseLeave;
      BdgImg.OnClick      := @GameCardClick;
      BdgImg.OnMouseUp    := @GameCardMouseUp;
    end;

    // Store card and original image; apply gradient
    FCardPanels.Add(CardPanel);
    SetLength(FCardSources, Length(FCardSources) + 1);
    FCardSources[High(FCardSources)] := AGame.Source;
    FCardNames.Add(AGame.Name);
    if (AGame.Kind = gkSteam) then
    begin
      if (CardImage.Picture.Graphic <> nil) and
         (CardImage.Picture.Graphic.Width > 0) then
      begin
        ScaledBmp := TBitmap.Create;
        try
          ScaledBmp.SetSize(CARD_W, CARD_H);
          DrawCoverAspectFill(ScaledBmp, CardImage.Picture.Graphic);
          ProcessCoverBitmap(ScaledBmp, GRAD_H);
          CardImage.Picture.Bitmap.Assign(ScaledBmp);
          FOrigCovers.Add(ScaledBmp.CreateIntfImage);
        finally
          ScaledBmp.Free;
        end;
        ApplyCardBrightness(CardPanel, 100);
      end
      else
        FOrigCovers.Add(nil);
    end
    else
    begin
      // Non-Steam
      if HasCover then
      begin
        ScaledBmp := TBitmap.Create;
        try
          ScaledBmp.SetSize(CARD_W, CARD_H);
          DrawCoverAspectFill(ScaledBmp, CardImage.Picture.Graphic);
          ProcessCoverBitmap(ScaledBmp, GRAD_H);
          CardImage.Picture.Bitmap.Assign(ScaledBmp);
          FOrigCovers.Add(ScaledBmp.CreateIntfImage);
        finally
          ScaledBmp.Free;
        end;
      end
      else
      begin
        // Solid-colour fallback immediately so UI stays responsive
        ScaledBmp := TBitmap.Create;
        try
          ScaledBmp.SetSize(CARD_W, CARD_H);
          ScaledBmp.Canvas.Brush.Color := $303030;
          ScaledBmp.Canvas.FillRect(Rect(0, 0, CARD_W, CARD_H));
          ProcessCoverBitmap(ScaledBmp, GRAD_H);
          CardImage.Picture.Bitmap.Assign(ScaledBmp);
          FOrigCovers.Add(ScaledBmp.CreateIntfImage);
        finally
          ScaledBmp.Free;
        end;
        // Queue for background cover download thread
        SetLength(APendingItems, APendingCount + 1);
        APendingItems[APendingCount].GameName  := GameName;
        APendingItems[APendingCount].SubPath   := SubPath;
        APendingItems[APendingCount].CachePath := CachePath;
        APendingItems[APendingCount].CardIndex := FCardPanels.Count - 1;
        Inc(APendingCount);
      end;
      ApplyCardBrightness(CardPanel, 100);
    end;

    CreateActionPanel(CardPanel);
  end;
end;

procedure TGamesTabHelper.StartBackgroundDiscovery;
begin
  if not Assigned(FForm) or Assigned(FForm.FGameDiscoveryThread) then Exit;
  FForm.FGameDiscoveryThread := TGameDiscoveryThread.Create(Self, FForm);
  FForm.FGameDiscoveryThread.Start;
end;

procedure TGamesTabHelper.DiscoveryThreadTerminated(Sender: TObject);
begin
  if Assigned(FForm) and (Sender = FForm.FGameDiscoveryThread) then
    FForm.FGameDiscoveryThread := nil;
end;

procedure TGamesTabHelper.OnDiscoveryComplete(const AGames: TGameDiscoveryArray);
begin
  FPreDiscoveredGames := AGames;
  FHasPreDiscoveredGames := True;
  if Assigned(FForm) then
    FForm.FGameDiscoveryThread := nil;
  if Assigned(FForm) and (FForm.goverlayPageControl.ActivePage = FForm.gamesTabSheet) and
     (not FForm.FGamesLoaded) then
    StartChunkedCardBuild(FPreDiscoveredGames);
end;

procedure TGamesTabHelper.EnsureGamesLoadedOnTabOpen;
begin
  if not Assigned(FForm) then Exit;
  if FForm.FGamesLoaded or FIsBuildingCards then Exit;
  if FHasPreDiscoveredGames then
    StartChunkedCardBuild(FPreDiscoveredGames)
  else if not Assigned(FForm.FGameDiscoveryThread) then
    StartBackgroundDiscovery;
end;

procedure TGamesTabHelper.CancelPendingGameLoads;
begin
  CancelFilterAnimation;
  Inc(FCardBuildGen);
  FIsBuildingCards := False;
  FreeAndNil(FBuildPendingIDs);
  FreeAndNil(FBuildPendingImages);
  SetLength(FBuildPendingItems, 0);
  FBuildPendingCount := 0;
  SetLength(FBuildGames, 0);
  FBuildIndex := 0;
  if Assigned(FForm) and Assigned(FForm.FGameDiscoveryThread) then
  begin
    FForm.FGameDiscoveryThread.Terminate;
    FForm.FGameDiscoveryThread := nil; // thread frees itself (FreeOnTerminate = True)
  end;
end;

procedure TGamesTabHelper.StartChunkedCardBuild(const AGames: TGameDiscoveryArray);
var
  TotalRows: Integer;
  NoGamesLabel: TLabel;
begin
  with FForm do
  begin
    if not Assigned(FGamesScrollBox) or not Assigned(FGamesPanel) then
      Exit;

    CancelFilterAnimation;
    Inc(FCardBuildGen);
    FIsBuildingCards := False;
    FreeAndNil(FBuildPendingIDs);
    FreeAndNil(FBuildPendingImages);
    SetLength(FBuildPendingItems, 0);
    FBuildPendingCount := 0;

    FGamesLoaded := True;
    InvalidateModMarkerCache;

    FBuildHomeDir := IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME'));
    FBuildCacheDir := IncludeTrailingPathDelimiter(GetGOverlayCacheDir()) + 'covers/';
    ForceDirectories(FBuildCacheDir);
    FBuildNonSteamCacheDir := IncludeTrailingPathDelimiter(GetGOverlayCacheDir()) + 'nonsteam_covers/';
    ForceDirectories(FBuildNonSteamCacheDir);

    if Length(AGames) = 0 then
    begin
      UpdateLibraryHeaderAndFilters;
      ApplyLibraryFilter;

      NoGamesLabel := TLabel.Create(FForm);
      NoGamesLabel.Parent := FGamesPanel;
      NoGamesLabel.Caption := '󰊴  No games detected in Steam or custom folders.' + LineEnding +
                              'Right-click anywhere in the library to add custom game directories.';
      NoGamesLabel.Font.Color := RGBToColor(140, 150, 175);
      NoGamesLabel.Font.Size := 10;
      NoGamesLabel.Alignment := taCenter;
      NoGamesLabel.Layout := tlCenter;
      NoGamesLabel.SetBounds(0, GetGridTopOffset + CARD_H + 36, FGamesPanel.Width, 60);
      Exit;
    end;

    FBuildCardsPerRow := Max(1, FGamesScrollBox.Width div (CARD_W + CARD_MARGIN));
    FBuildRowMargin := (FGamesScrollBox.Width - FBuildCardsPerRow * CARD_W) div (FBuildCardsPerRow + 1);
    if FBuildRowMargin < 4 then FBuildRowMargin := 4;

    TotalRows := (Length(AGames) + IfThen(Assigned(FGlobalCardPanel) and (FActiveFilter = glfAll), 1, 0) +
                  FBuildCardsPerRow - 1) div FBuildCardsPerRow;
    FGamesPanel.Width := FGamesScrollBox.Width;
    FGamesPanel.Height := GetGridTopOffset + FBuildRowMargin + TotalRows * (CARD_H + FBuildRowMargin);

    FBuildGames := AGames;
    FBuildIndex := 0;
    FBuildPendingIDs := TStringList.Create;
    FBuildPendingImages := TList.Create;
    SetLength(FBuildPendingItems, 0);
    FBuildPendingCount := 0;
    FIsBuildingCards := True;

    Application.QueueAsyncCall(@FForm.BuildNextGameCardsBatchAsync, FCardBuildGen);
  end;
end;

procedure TGamesTabHelper.BuildNextGameCardsBatch(AGen: PtrInt);
var
  StartTick: QWord;
  Built: Integer;
begin
  if (AGen <> FCardBuildGen) or (not FIsBuildingCards) then Exit;
  if not Assigned(FForm) or FForm.FClosing then Exit;
  if not Assigned(FForm.FGamesScrollBox) or not Assigned(FForm.FGamesPanel) then Exit;

  StartTick := GetTickCount64;
  Built := 0;
  while (FBuildIndex < Length(FBuildGames)) and
        ((Built = 0) or (GetTickCount64 - StartTick < 12)) do
  begin
    CreateSingleGameCard(
      FBuildGames[FBuildIndex], FBuildIndex, FBuildCardsPerRow, FBuildRowMargin,
      FBuildHomeDir, FBuildCacheDir, FBuildNonSteamCacheDir,
      FBuildPendingIDs, FBuildPendingImages, FBuildPendingItems, FBuildPendingCount);
    Inc(FBuildIndex);
    Inc(Built);
  end;

  if FBuildIndex < Length(FBuildGames) then
  begin
    Application.QueueAsyncCall(@FForm.BuildNextGameCardsBatchAsync, FCardBuildGen);
    Exit;
  end;

  FIsBuildingCards := False;
  with FForm do
  begin
    // Launch background thread to download missing covers from Steam CDN
    if Assigned(FBuildPendingIDs) and (FBuildPendingIDs.Count > 0) then
    begin
      if Assigned(FCoverThread) then
      begin
        FCoverThread.Terminate;
        FCoverThread := nil;
      end;
      // Thread takes ownership of FBuildPendingIDs and FBuildPendingImages
      FCoverThread := TCoverDownloadThread.Create(
        FBuildPendingIDs, FBuildPendingImages, FBuildCacheDir, FForm);
      FBuildPendingIDs    := nil;
      FBuildPendingImages := nil;
      FCoverThread.Start;
    end;

    // Launch background thread to download missing non-Steam covers
    if FBuildPendingCount > 0 then
    begin
      if Assigned(FNonSteamCoverThread) then
      begin
        FNonSteamCoverThread.Terminate;
        FNonSteamCoverThread := nil;
      end;
      FNonSteamCoverThread := TNonSteamCoverThread.Create(FBuildPendingItems, FForm);
      FNonSteamCoverThread.Start;
    end;

    FreeAndNil(FBuildPendingIDs);
    FreeAndNil(FBuildPendingImages);
    SetLength(FBuildPendingItems, 0);
    FBuildPendingCount := 0;
    SetLength(FBuildGames, 0);
    FBuildIndex := 0;

    UpdateLibraryHeaderAndFilters;
    ApplyLibraryFilter;
  end;
end;

procedure TGamesTabHelper.LoadSteamGames;
var
  DiscoveredGames: TGameDiscoveryArray;
  DisplayGames: TGameDiscoveryArray;
  PendingIDs: TStringList;
  PendingImages: TList;
  PendingItems: TNonSteamCoverItemArray;
  PendingCount: Integer;
  CacheDir, NonSteamCacheDir, HomeDir: string;
  j, CardsPerRow, TotalRows, RowMargin: Integer;
  NoGamesLabel: TLabel;
begin
  with FForm do
  begin
  if not Assigned(FGamesScrollBox) or not Assigned(FGamesPanel) then
    Exit;

  InvalidateModMarkerCache;

  HomeDir := IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME'));
  CacheDir := IncludeTrailingPathDelimiter(GetGOverlayCacheDir()) + 'covers/';
  ForceDirectories(CacheDir);
  NonSteamCacheDir := IncludeTrailingPathDelimiter(GetGOverlayCacheDir()) + 'nonsteam_covers/';
  ForceDirectories(NonSteamCacheDir);

  SetLength(DiscoveredGames, 0);
  DiscoverSteamGames(DiscoveredGames);
  DiscoverSteamShortcuts(DiscoveredGames);
  DiscoverHeroicGames(DiscoveredGames);
  DiscoverFaugusGames(DiscoveredGames);
  DiscoverNonSteamGames(DiscoveredGames);
  LinkSteamShortcutsToHeroic(DiscoveredGames);
  SortDiscoveredGames(DiscoveredGames);
  // games.index keeps every entry (including linked shortcut AppIds); only the
  // duplicate shortcut cards are suppressed from the visual grid.
  WriteGamesIndex(GetGamesIndexPath, BuildGamesIndexEntries(DiscoveredGames));

  SetLength(DisplayGames, 0);
  for j := 0 to High(DiscoveredGames) do
    if not DiscoveredGames[j].LinkedToHeroic then
    begin
      SetLength(DisplayGames, Length(DisplayGames) + 1);
      DisplayGames[High(DisplayGames)] := DiscoveredGames[j];
    end;
  DiscoveredGames := DisplayGames;

  if Length(DiscoveredGames) = 0 then
  begin
    UpdateLibraryHeaderAndFilters;
    ApplyLibraryFilter;

    NoGamesLabel := TLabel.Create(FForm);
    NoGamesLabel.Parent := FGamesPanel;
    NoGamesLabel.Caption := '󰊴  No games detected in Steam or custom folders.' + LineEnding +
                            'Right-click anywhere in the library to add custom game directories.';
    NoGamesLabel.Font.Color := RGBToColor(140, 150, 175);
    NoGamesLabel.Font.Size := 10;
    NoGamesLabel.Alignment := taCenter;
    NoGamesLabel.Layout := tlCenter;
    NoGamesLabel.SetBounds(0, GetGridTopOffset + CARD_H + 36, FGamesPanel.Width, 60);
    Exit;
  end;

  CardsPerRow := Max(1, FGamesScrollBox.Width div (CARD_W + CARD_MARGIN));
  RowMargin := (FGamesScrollBox.Width - CardsPerRow * CARD_W) div (CardsPerRow + 1);
  if RowMargin < 4 then RowMargin := 4;

  PendingIDs    := TStringList.Create;
  PendingImages := TList.Create;
  PendingCount  := 0;
  SetLength(PendingItems, 0);
  try
    for j := 0 to High(DiscoveredGames) do
      CreateSingleGameCard(
        DiscoveredGames[j], j, CardsPerRow, RowMargin,
        HomeDir, CacheDir, NonSteamCacheDir,
        PendingIDs, PendingImages, PendingItems, PendingCount);

    // Update hero counts, dynamic filter pills, active filter visibility, and
    // scroll height (including hero/filter offset and the pinned Global card).
    UpdateLibraryHeaderAndFilters;
    ApplyLibraryFilter;

    // Launch background thread to download missing covers from Steam CDN
    if PendingIDs.Count > 0 then
    begin
      if Assigned(FCoverThread) then
      begin
        FCoverThread.Terminate;
        FCoverThread := nil;
      end;
      // Thread takes ownership of PendingIDs and PendingImages
      FCoverThread := TCoverDownloadThread.Create(
        PendingIDs, PendingImages, CacheDir, FForm);
      PendingIDs    := nil;
      PendingImages := nil;
      FCoverThread.Start;
    end;

    // Launch background thread to download missing non-Steam covers
    if PendingCount > 0 then
    begin
      if Assigned(FNonSteamCoverThread) then
      begin
        FNonSteamCoverThread.Terminate;
        FNonSteamCoverThread := nil;
      end;
      FNonSteamCoverThread := TNonSteamCoverThread.Create(PendingItems, FForm);
      FNonSteamCoverThread.Start;
    end;

  finally
    PendingIDs.Free;
    PendingImages.Free;
  end;
  end;
end;

procedure TGamesTabHelper.LoadNonSteamFolders(var ACardIndex: Integer;
  const ACardsPerRow, ARowMargin: Integer);
begin
  // Deprecated: Steam and non-Steam games are now discovered and sorted together in LoadSteamGames.
end;

// ============================================================================
// Game-specific config helpers
// ============================================================================



function TGamesTabHelper.SearchWebCover(const AGameName, ACachePath: string): Boolean;
var
  SearchName, Url, Html, ImgUrl: string;
  P: TProcess;
  S: TStringList;
  i, j, k: Integer;
  Candidates: TStringList;
  TmpFile: string;
begin
  with FForm do
  begin
  Result := False;
  try
  SearchName := StringReplace(AGameName, ' ', '+', [rfReplaceAll]);
  SearchName := StringReplace(SearchName, '&', '%26', [rfReplaceAll]);

  // Bing image search for game cover art
  Url := 'https://www.bing.com/images/search?q=' + SearchName +
         '+video+game+cover+art+600x900+jpg&form=HDRSC2&first=1';

  TmpFile := GetTempDir + 'goverlay_bing_' + IntToStr(GetProcessID) + '.html';

  P := TProcess.Create(nil);
  try
    P.Executable := 'curl';
    P.Parameters.Add('-s');
    P.Parameters.Add('-L');
    P.Parameters.Add('--connect-timeout');
    P.Parameters.Add('5');
    P.Parameters.Add('--max-time');
    P.Parameters.Add('10');
    P.Parameters.Add('-H');
    P.Parameters.Add('User-Agent: Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36');
    P.Parameters.Add('-o');
    P.Parameters.Add(TmpFile);
    P.Parameters.Add(Url);
    P.Options := [poWaitOnExit, poNoConsole];
    try
      P.Execute;
    except
      Exit;
    end;
  finally
    P.Free;
  end;

  if not FileExists(TmpFile) then Exit;

  S := TStringList.Create;
  try
    S.LoadFromFile(TmpFile);
    Html := S.Text;
  finally
    S.Free;
    DeleteFile(TmpFile);
  end;

  if Html = '' then Exit;

  // Parse HTML for image URLs
  // Bing embeds image data in "murl":"..." patterns
  Candidates := TStringList.Create;
  try
    // Look for "murl":"https://..." pattern
    i := Pos('"murl":"', Html);
    while i > 0 do
    begin
      j := i + Length('"murl":"');
      k := j;
      while (k <= Length(Html)) and (Html[k] <> '"') do
        Inc(k);
      ImgUrl := Copy(Html, j, k - j);
      // Unescape common sequences
      ImgUrl := StringReplace(ImgUrl, '\/', '/', [rfReplaceAll]);
      ImgUrl := StringReplace(ImgUrl, '\u0026', '&', [rfReplaceAll]);
      if (Pos('http', ImgUrl) = 1) and (Candidates.IndexOf(ImgUrl) < 0) then
        Candidates.Add(ImgUrl);
      if Candidates.Count >= 5 then Break;
      i := PosEx('"murl":"', Html, k);
    end;

    // Also try &murl= pattern as fallback
    if Candidates.Count = 0 then
    begin
      i := Pos('murl=http', Html);
      while i > 0 do
      begin
        j := i + Length('murl=');
        k := j;
        while (k <= Length(Html)) and not (Html[k] in ['&', '"', '''', ' ']) do
          Inc(k);
        ImgUrl := Copy(Html, j, k - j);
        // Basic URL decode
        ImgUrl := StringReplace(ImgUrl, '%3A', ':', [rfReplaceAll]);
        ImgUrl := StringReplace(ImgUrl, '%2F', '/', [rfReplaceAll]);
        ImgUrl := StringReplace(ImgUrl, '%3F', '?', [rfReplaceAll]);
        ImgUrl := StringReplace(ImgUrl, '%3D', '=', [rfReplaceAll]);
        ImgUrl := StringReplace(ImgUrl, '%26', '&', [rfReplaceAll]);
        if (Pos('http', ImgUrl) = 1) and (Candidates.IndexOf(ImgUrl) < 0) then
          Candidates.Add(ImgUrl);
        if Candidates.Count >= 5 then Break;
        i := PosEx('murl=http', Html, k);
      end;
    end;

    // Try downloading each candidate until one works
    for i := 0 to Candidates.Count - 1 do
    begin
      ImgUrl := Candidates[i];

      // Skip obviously wrong formats
      if (Pos('.svg', LowerCase(ImgUrl)) > 0) or
         (Pos('.gif', LowerCase(ImgUrl)) > 0) then
        Continue;

      TmpFile := GetTempDir + 'web_cover_' + IntToStr(GetProcessID) + '_' + IntToStr(i) + '.tmp';
      P := TProcess.Create(nil);
      try
        P.Executable := 'curl';
        P.Parameters.Add('-s');
        P.Parameters.Add('-L');
        P.Parameters.Add('--fail');
        P.Parameters.Add('--connect-timeout');
        P.Parameters.Add('5');
        P.Parameters.Add('--max-time');
        P.Parameters.Add('10');
        P.Parameters.Add('-o');
        P.Parameters.Add(TmpFile);
        P.Parameters.Add(ImgUrl);
        P.Options := [poWaitOnExit];
        try
          P.Execute;
          if (P.ExitStatus = 0) and FileExists(TmpFile) and (FileSize(TmpFile) > 2048) then
          begin
            Result := CopyFile(TmpFile, ACachePath, [cffOverwriteFile]);
            DeleteFile(TmpFile);
            if Result then Break;
          end
          else
            DeleteFile(TmpFile);
        except
          DeleteFile(TmpFile);
        end;
      finally
        P.Free;
      end;
    end;
  finally
    Candidates.Free;
  end;
  finally
    if not Result and FileExists(ACachePath) and (FileSize(ACachePath) <= 2048) then
      DeleteFile(ACachePath);
  end;
  end;
end;

// ============================================================================
// Steam Store API cover lookup (no authentication required)
// ============================================================================



function TGamesTabHelper.SearchSteamStoreGame(const AGameName: string; out AAppId: string): Boolean;

  function TrySingleSearch(const Term: string; out FoundId: string): Boolean;
  var
    Url, JsonStr, CurlError: string;
    JData: TJSONData;
    JArray: TJSONArray;
    i, Score, BestScore: Integer;
    ItemObj: TJSONObject;
    ItemName, CandidateId, BestId: string;
  begin
    Result := False;
    FoundId := '';
    BestId := '';
    BestScore := -1;

    Url := 'https://store.steampowered.com/api/storesearch/?term=' +
           StringReplace(Term, ' ', '%20', [rfReplaceAll]) +
           '&l=english&cc=US';

    CaptureCommandOutput('curl', [
      '-s', '-L',
      '--connect-timeout', '5',
      '--max-time', '10',
      '-H', 'Accept: application/json',
      Url], JsonStr, CurlError);

    if JsonStr = '' then Exit;

    try
      JData := GetJSON(JsonStr);
      try
        if not (JData is TJSONObject) then Exit;
        JArray := TJSONArray(JData.FindPath('items'));
        if not Assigned(JArray) or (JArray.Count = 0) then Exit;

        for i := 0 to JArray.Count - 1 do
        begin
          if JArray.Items[i] is TJSONObject then
          begin
            ItemObj := TJSONObject(JArray.Items[i]);
            CandidateId := IntToStr(ItemObj.Get('id', 0));
            ItemName := ItemObj.Get('name', '');
            if (CandidateId <> '0') and (ItemName <> '') then
            begin
              Score := ScoreSteamSearchMatch(Term, ItemName);
              if (Score >= 500) and (Score > BestScore) then
              begin
                BestScore := Score;
                BestId := CandidateId;
              end;
            end;
          end;
        end;
        if BestId <> '' then
        begin
          FoundId := BestId;
          Result := True;
        end;
      finally
        JData.Free;
      end;
    except
      Exit;
    end;
  end;

var
  CleanName, TryName: string;
  Names: TStringList;
  i, p: Integer;
begin
  with FForm do
  begin
  Result := False;
  AAppId := '';

  Names := TStringList.Create;
  try
    // 1. Original name (exact folder name)
    Names.Add(AGameName);

    // 2. Cleaned name (CamelCase -> spaces, etc.)
    CleanName := CleanGameNameForSearch(AGameName);
    if Names.IndexOf(CleanName) < 0 then
      Names.Add(CleanName);

    // 3. Without common edition/suffix markers
    TryName := CleanName;
    TryName := StringReplace(TryName, 'Enhanced', '', [rfReplaceAll, rfIgnoreCase]);
    TryName := StringReplace(TryName, 'Definitive Edition', '', [rfReplaceAll, rfIgnoreCase]);
    TryName := StringReplace(TryName, 'Remastered', '', [rfReplaceAll, rfIgnoreCase]);
    TryName := StringReplace(TryName, 'Remake', '', [rfReplaceAll, rfIgnoreCase]);
    TryName := StringReplace(TryName, 'GOTY', '', [rfReplaceAll, rfIgnoreCase]);
    TryName := StringReplace(TryName, 'Game of the Year', '', [rfReplaceAll, rfIgnoreCase]);
    TryName := StringReplace(TryName, 'Deluxe', '', [rfReplaceAll, rfIgnoreCase]);
    TryName := StringReplace(TryName, 'Standard', '', [rfReplaceAll, rfIgnoreCase]);
    TryName := StringReplace(TryName, 'Complete', '', [rfReplaceAll, rfIgnoreCase]);
    TryName := StringReplace(TryName, 'Ultimate', '', [rfReplaceAll, rfIgnoreCase]);
    TryName := Trim(TryName);
    if (TryName <> '') and (TryName <> CleanName) and (Names.IndexOf(TryName) < 0) then
      Names.Add(TryName);

    // 4. Without subtitle (after " - " or ": ")
    p := Pos(' - ', CleanName);
    if p > 0 then
    begin
      TryName := Trim(Copy(CleanName, 1, p - 1));
      if (TryName <> '') and (Names.IndexOf(TryName) < 0) then
        Names.Add(TryName);
    end;
    p := Pos(': ', CleanName);
    if p > 0 then
    begin
      TryName := Trim(Copy(CleanName, 1, p - 1));
      if (TryName <> '') and (Names.IndexOf(TryName) < 0) then
        Names.Add(TryName);
    end;

    // 5. First significant word (for very long concatenated names)
    if Length(CleanName) > 20 then
    begin
      p := Pos(' ', CleanName);
      if (p > 3) and (p < 15) then
      begin
        TryName := Trim(Copy(CleanName, 1, p - 1));
        if (TryName <> '') and
           (not SameText(TryName, 'the')) and
           (not SameText(TryName, 'a')) and
           (not SameText(TryName, 'an')) and
           (Names.IndexOf(TryName) < 0) then
          Names.Add(TryName);
      end;
    end;

    // Try each variant until one succeeds
    for i := 0 to Names.Count - 1 do
    begin
      if TrySingleSearch(Names[i], AAppId) then
      begin
        Result := True;
        Exit;
      end;
    end;
  finally
    Names.Free;
  end;
  end;
end;



function TGamesTabHelper.DownloadSteamCover(const AAppId, ACachePath: string): Boolean;
var
  ImgUrl, TmpFile: string;
  P: TProcess;
  CurlOk: Boolean;
begin
  with FForm do
  begin
  Result := False;
  if AAppId = '' then Exit;

  ImgUrl := 'https://steamcdn-a.akamaihd.net/steam/apps/' + AAppId + '/library_600x900.jpg';

  ForceDirectories(ExtractFilePath(ACachePath));
  TmpFile := GetTempDir + 'steam_cover_' + AAppId + '_' + IntToStr(GetProcessID) + '.tmp';
  CurlOk := False;
  P := TProcess.Create(nil);
  try
    P.Executable := 'curl';
    P.Parameters.Add('-s');
    P.Parameters.Add('-L');
    P.Parameters.Add('--fail');
    P.Parameters.Add('--connect-timeout');
    P.Parameters.Add('5');
    P.Parameters.Add('--max-time');
    P.Parameters.Add('10');
    P.Parameters.Add('-o');
    P.Parameters.Add(TmpFile);
    P.Parameters.Add(ImgUrl);
    P.Options := [poWaitOnExit];
    try
      P.Execute;
      CurlOk := (P.ExitStatus = 0);
    except
      CurlOk := False;
    end;
  finally
    P.Free;
  end;

  if CurlOk and FileExists(TmpFile) and (FileSize(TmpFile) > 2048) then
  begin
    Result := CopyFile(TmpFile, ACachePath, [cffOverwriteFile]);
    DeleteFile(TmpFile);
    if not Result and FileExists(ACachePath) and (FileSize(ACachePath) <= 2048) then
      DeleteFile(ACachePath);
  end
  else
  begin
    DeleteFile(TmpFile);
    if FileExists(ACachePath) and (FileSize(ACachePath) <= 2048) then
      DeleteFile(ACachePath);
    Result := False;
  end;
  end;
end;



procedure TGamesTabHelper.ShowGameThumb(ACard: TPanel);
var
  i: Integer;
  Img: TImage;
  Bmp: TBitmap;
begin
  with FForm do
  begin
  if ACard = nil then Exit;

  // Find the TImage child of the selected game card
  Img := nil;
  for i := 0 to ACard.ControlCount - 1 do
    if ACard.Controls[i] is TImage then
    begin
      Img := TImage(ACard.Controls[i]);
      Break;
    end;

  FreeAndNil(FGameThumbBmp);

  if Assigned(Img) and Assigned(Img.Picture.Graphic) and
     (Img.Picture.Graphic.Width > 0) then
  begin
    Bmp := TBitmap.Create;
    try
      Bmp.SetSize(Img.Picture.Graphic.Width, Img.Picture.Graphic.Height);
      Bmp.Canvas.Draw(0, 0, Img.Picture.Graphic);
      FGameThumbBmp := Bmp;
    except
      Bmp.Free;
    end;
  end;

  goverlayPaintBox.Invalidate;
  end;
end;



procedure TGamesTabHelper.LoadGlobalThumb;
var
  ImgPath: string;
begin
  with FForm do
  begin
  FreeAndNil(FGameThumbBmp);
  // Load global icon only once
  if not Assigned(FGlobalThumbPng) then
  begin
    ImgPath := GetAppBaseDir + 'assets/icons/global-white.png';
    if FileExists(ImgPath) then
    begin
      FGlobalThumbPng := TPortableNetworkGraphic.Create;
      try
        FGlobalThumbPng.LoadFromFile(ImgPath);
      except
        FreeAndNil(FGlobalThumbPng);
      end;
    end;
  end;
  goverlayPaintBox.Invalidate;
  end;
end;



procedure TGamesTabHelper.ApplyCardBrightness(ACard: TPanel; BrightFactor: Integer);
var
  CardIdx, CtrlIdx: Integer;
  OrigIntf, DimIntf: TLazIntfImage;
  Img: TImage;
  DimBmp: TBitmap;
  SrcRow, DstRow: PByte;
  W, H, Stride, BPP, x, y, px: Integer;
begin
  with FForm do
  begin
  if ACard = FGlobalCardPanel then
    OrigIntf := FGlobalOrigCover
  else
  begin
    if not Assigned(FCardPanels) or not Assigned(FOrigCovers) then Exit;
    CardIdx := FCardPanels.IndexOf(ACard);
    if (CardIdx < 0) or (CardIdx >= FOrigCovers.Count) then Exit;
    OrigIntf := TLazIntfImage(FOrigCovers[CardIdx]);
  end;
  if OrigIntf = nil then Exit;
  if (ACard.ControlCount = 0) then Exit;
  Img := nil;
  for CtrlIdx := 0 to ACard.ControlCount - 1 do
    if (ACard.Controls[CtrlIdx] is TImage) and (ACard.Controls[CtrlIdx].Tag = 9995) then
    begin
      Img := TImage(ACard.Controls[CtrlIdx]);
      Break;
    end;
  if Img = nil then
  begin
    for CtrlIdx := 0 to ACard.ControlCount - 1 do
      if (ACard.Controls[CtrlIdx] is TImage) and (ACard.Controls[CtrlIdx].Tag <> 9990) then
      begin
        Img := TImage(ACard.Controls[CtrlIdx]);
        Break;
      end;
  end;
  if Img = nil then Exit;

  W      := OrigIntf.Width;
  H      := OrigIntf.Height;
  Stride := OrigIntf.DataDescription.BytesPerLine;
  BPP    := OrigIntf.DataDescription.BitsPerPixel div 8;

  DimIntf := TLazIntfImage.Create(W, H);
  DimIntf.DataDescription := OrigIntf.DataDescription;
  DimIntf.CreateData;
  try
    for y := 0 to H - 1 do
    begin
      SrcRow := OrigIntf.PixelData + PtrUInt(y * Stride);
      DstRow := DimIntf.PixelData  + PtrUInt(y * Stride);
      for x := 0 to W - 1 do
      begin
        px := x * BPP;
        DstRow[px]   := Byte(Integer(SrcRow[px])   * BrightFactor div 100);
        DstRow[px+1] := Byte(Integer(SrcRow[px+1]) * BrightFactor div 100);
        DstRow[px+2] := Byte(Integer(SrcRow[px+2]) * BrightFactor div 100);
        if BPP >= 4 then
          DstRow[px+3] := SrcRow[px+3];
      end;
    end;
    DimBmp := TBitmap.Create;
    try
      DimBmp.LoadFromIntfImage(DimIntf);
      Img.Picture.Bitmap.Assign(DimBmp);
      Img.Invalidate;
    finally
      DimBmp.Free;
    end;
  finally
    DimIntf.Free;
  end;
  end;
end;



procedure TGamesTabHelper.ApplyAllCardsDim;
var
  i: Integer;
begin
  with FForm do
  begin
  if not Assigned(FCardPanels) then Exit;
  for i := 0 to FCardPanels.Count - 1 do
    ApplyCardBrightness(TPanel(FCardPanels[i]), 100);
  FHoveredCard     := nil;
  FHoverBrightness := 0;
  end;
end;



procedure TGamesTabHelper.InitGlobalCard;
const
  ICON_SZ = 76;
  GLOW_CX = CARD_W div 2;
  GLOW_CY = 76;
var
  IconPath: string;
  IconPic: TPicture;
  ScaledBmp: TBitmap;
  Intf: TLazIntfImage;
  x, y, Tw: Integer;
  dx, dy, dist, maxDist, t: Double;
  Col: TFPColor;
begin
  if not Assigned(FForm.FGamesPanel) then Exit;

  FGlobalCardPanel := TPanel.Create(FForm);
  FGlobalCardPanel.Parent := FForm.FGamesPanel;
  FGlobalCardPanel.SetBounds(CARD_MARGIN, GetGridTopOffset + CARD_MARGIN, CARD_W, CARD_H);
  FGlobalCardPanel.BevelOuter := bvNone;
  FGlobalCardPanel.BevelInner := bvNone;
  FGlobalCardPanel.BorderWidth := 0;
  FGlobalCardPanel.Caption := '';
  FGlobalCardPanel.Color := RGBToColor(22, 26, 40);
  FGlobalCardPanel.Tag := 9999; // excluded from generic theme overwrite
  FGlobalCardPanel.Cursor := crHandPoint;
  FGlobalCardPanel.Hint := 'Global Config' + LineEnding +
    'Default profile applied to games without custom settings';
  FGlobalCardPanel.ShowHint := True;
  FGlobalCardPanel.OnClick := @GlobalCardClick;
  FGlobalCardPanel.OnMouseEnter := @GameCardMouseEnter;
  FGlobalCardPanel.OnMouseLeave := @GameCardMouseLeave;

  FGlobalCardImg := TImage.Create(FGlobalCardPanel);
  FGlobalCardImg.Parent := FGlobalCardPanel;
  FGlobalCardImg.Tag := 9995;
  FGlobalCardImg.SetBounds(0, 0, CARD_W, CARD_H);
  FGlobalCardImg.Stretch := True;
  FGlobalCardImg.Proportional := False;
  FGlobalCardImg.Center := False;
  FGlobalCardImg.AntialiasingMode := amOn;
  FGlobalCardImg.Cursor := crHandPoint;
  FGlobalCardImg.Hint := FGlobalCardPanel.Hint;
  FGlobalCardImg.ShowHint := True;
  FGlobalCardImg.OnClick := @GlobalCardClick;
  FGlobalCardImg.OnMouseEnter := @GameCardMouseEnter;
  FGlobalCardImg.OnMouseLeave := @GameCardMouseLeave;

  ScaledBmp := TBitmap.Create;
  try
    ScaledBmp.SetSize(CARD_W, CARD_H);
    ScaledBmp.PixelFormat := pf32bit;

    // Smooth dark-navy radial glow backdrop (matches cover.png without baked-in "GOVERLAY" text)
    maxDist := Sqrt(Sqr(CARD_W * 0.65) + Sqr(CARD_H * 0.65));
    Intf := ScaledBmp.CreateIntfImage;
    try
      for y := 0 to CARD_H - 1 do
      begin
        dy := y - GLOW_CY;
        for x := 0 to CARD_W - 1 do
        begin
          dx := x - GLOW_CX;
          dist := Sqrt(dx * dx + dy * dy);
          t := Min(1.0, dist / maxDist);
          t := t * t;
          Col.Red   := Round((20 + (9  - 20) * t) * 257);
          Col.Green := Round((44 + (13 - 44) * t) * 257);
          Col.Blue  := Round((78 + (22 - 78) * t) * 257);
          Col.Alpha := 65535;
          Intf.Colors[x, y] := Col;
        end;
      end;
      ScaledBmp.LoadFromIntfImage(Intf);
    finally
      Intf.Free;
    end;

    // Centered Goverlay symbol in the upper half of the card
    IconPath := FForm.GetAppBaseDir + 'data/icons/128x128/goverlay.png';
    if not FileExists(IconPath) then
      IconPath := GetIconFile();
    if FileExists(IconPath) then
    begin
      IconPic := TPicture.Create;
      try
        try
          IconPic.LoadFromFile(IconPath);
          if (IconPic.Width > 0) and (IconPic.Height > 0) then
            ScaledBmp.Canvas.StretchDraw(
              Bounds((CARD_W - ICON_SZ) div 2, 32, ICON_SZ, ICON_SZ),
              IconPic.Graphic);
        except
        end;
      finally
        IconPic.Free;
      end;
    end;

    // Bake labels directly onto the card bitmap so the Library card, flying card,
    // and bottom-left sidebar thumbnail all render identically.
    ScaledBmp.Canvas.Brush.Style := bsClear;
    ScaledBmp.Canvas.Font.Name := 'Noto Sans';
    ScaledBmp.Canvas.Font.Size := 11;
    ScaledBmp.Canvas.Font.Style := [fsBold];
    ScaledBmp.Canvas.Font.Color := clWhite;
    Tw := ScaledBmp.Canvas.TextWidth('Global Config');
    ScaledBmp.Canvas.TextOut((CARD_W - Tw) div 2, 128, 'Global Config');

    ScaledBmp.Canvas.Font.Size := 8;
    ScaledBmp.Canvas.Font.Style := [fsBold];
    ScaledBmp.Canvas.Font.Color := RGBToColor(150, 200, 255);
    Tw := ScaledBmp.Canvas.TextWidth('DEFAULT');
    ScaledBmp.Canvas.TextOut((CARD_W - Tw) div 2, 154, 'DEFAULT');

    ProcessCoverBitmap(ScaledBmp, GRAD_H);
    FreeAndNil(FGlobalCardBmp);
    FGlobalCardBmp := TBitmap.Create;
    FGlobalCardBmp.Assign(ScaledBmp);

    FreeAndNil(FForm.FGlobalCardThumbBmp);
    FForm.FGlobalCardThumbBmp := TBitmap.Create;
    FForm.FGlobalCardThumbBmp.Assign(ScaledBmp);

    FreeAndNil(FGlobalOrigCover);
    FGlobalOrigCover := ScaledBmp.CreateIntfImage;
    FGlobalCardImg.Picture.Bitmap.Assign(ScaledBmp);
  finally
    ScaledBmp.Free;
  end;

  ApplyCardBrightness(FGlobalCardPanel, 100);
end;

procedure TGamesTabHelper.StartGlobalCardFlyAnimation(const AFromRect: TRect);
var
  ToRect: TRect;
begin
  if not Assigned(FForm) then Exit;
  if (GetEnvironmentVariable('GOVERLAY_TEST') = '1') or
     (not Assigned(FGlobalCardBmp)) or
     (FGlobalCardBmp.Width <= 0) or
     (FGlobalCardBmp.Height <= 0) or
     (AFromRect.Right <= AFromRect.Left) or
     (AFromRect.Bottom <= AFromRect.Top) then
    Exit;

  ToRect := FForm.GetGameThumbRect(FGlobalCardBmp.Width, FGlobalCardBmp.Height);
  OffsetRect(ToRect, FForm.goverlayPaintBox.Left, FForm.goverlayPaintBox.Top);
  if (ToRect.Right <= ToRect.Left) or (ToRect.Bottom <= ToRect.Top) then
    Exit;

  if not Assigned(FFlyCardImg) then
  begin
    FFlyCardImg := TImage.Create(FForm);
    FFlyCardImg.Parent := FForm;
    FFlyCardImg.Stretch := True;
    FFlyCardImg.Proportional := False;
    FFlyCardImg.Center := False;
    FFlyCardImg.AntialiasingMode := amOn;
    FFlyCardImg.Enabled := False;
  end;

  if not Assigned(FFlyTimer) then
  begin
    FFlyTimer := TTimer.Create(FForm);
    FFlyTimer.Enabled := False;
    FFlyTimer.Interval := 14;
    FFlyTimer.OnTimer := @FlyTimerTick;
  end;

  FFlyCardImg.Picture.Bitmap.Assign(FGlobalCardBmp);
  FFlyFromRect := AFromRect;
  FFlyToRect := ToRect;
  FFlyStartTick := GetTickCount64;
  FFlyActive := True;
  FForm.FGameThumbFlying := True;

  FFlyCardImg.SetBounds(AFromRect.Left, AFromRect.Top,
    AFromRect.Right - AFromRect.Left, AFromRect.Bottom - AFromRect.Top);
  FFlyCardImg.Visible := True;
  FFlyCardImg.BringToFront;
  FFlyTimer.Enabled := True;
end;

procedure TGamesTabHelper.GlobalCardClick(Sender: TObject);
var
  StartPt: TPoint;
  StartRect: TRect;
begin
  CancelFilterAnimation;
  if not Assigned(FForm) or not Assigned(FGlobalCardPanel) then Exit;
  StartPt := FForm.ScreenToClient(FGlobalCardPanel.ClientToScreen(Point(0, 0)));
  StartRect := Bounds(StartPt.X, StartPt.Y, FGlobalCardPanel.Width, FGlobalCardPanel.Height);
  FForm.GlobalLogoClick(nil);
  StartGlobalCardFlyAnimation(StartRect);
end;

procedure TGamesTabHelper.StartCardFlyAnimation(const AFromRect: TRect);
var
  ToRect: TRect;
begin
  if not Assigned(FForm) then Exit;
  if (GetEnvironmentVariable('GOVERLAY_TEST') = '1') or
     (not Assigned(FForm.FGameThumbBmp)) or
     (FForm.FGameThumbBmp.Width <= 0) or
     (FForm.FGameThumbBmp.Height <= 0) or
     (AFromRect.Right <= AFromRect.Left) or
     (AFromRect.Bottom <= AFromRect.Top) then
  begin
    FForm.FGameThumbFlying := False;
    FForm.goverlayPaintBox.Invalidate;
    Exit;
  end;

  ToRect := FForm.GetGameThumbRect(FForm.FGameThumbBmp.Width, FForm.FGameThumbBmp.Height);
  OffsetRect(ToRect, FForm.goverlayPaintBox.Left, FForm.goverlayPaintBox.Top);
  if (ToRect.Right <= ToRect.Left) or (ToRect.Bottom <= ToRect.Top) then
  begin
    FForm.FGameThumbFlying := False;
    FForm.goverlayPaintBox.Invalidate;
    Exit;
  end;

  if not Assigned(FFlyCardImg) then
  begin
    FFlyCardImg := TImage.Create(FForm);
    FFlyCardImg.Parent := FForm;
    FFlyCardImg.Stretch := True;
    FFlyCardImg.Proportional := False;
    FFlyCardImg.Center := False;
    FFlyCardImg.AntialiasingMode := amOn;
    FFlyCardImg.Enabled := False;
  end;

  if not Assigned(FFlyTimer) then
  begin
    FFlyTimer := TTimer.Create(FForm);
    FFlyTimer.Enabled := False;
    FFlyTimer.Interval := 14;
    FFlyTimer.OnTimer := @FlyTimerTick;
  end;

  FFlyCardImg.Picture.Bitmap.Assign(FForm.FGameThumbBmp);
  FFlyFromRect := AFromRect;
  FFlyToRect := ToRect;
  FFlyStartTick := GetTickCount64;
  FFlyActive := True;
  FForm.FGameThumbFlying := True;

  FFlyCardImg.SetBounds(AFromRect.Left, AFromRect.Top,
    AFromRect.Right - AFromRect.Left, AFromRect.Bottom - AFromRect.Top);
  FFlyCardImg.Visible := True;
  FFlyCardImg.BringToFront;
  FForm.goverlayPaintBox.Invalidate;
  FFlyTimer.Enabled := True;
end;

procedure TGamesTabHelper.CancelCardFlyAnimation;
begin
  if Assigned(FFlyTimer) then
    FFlyTimer.Enabled := False;
  FFlyActive := False;
  if Assigned(FFlyCardImg) then
    FFlyCardImg.Visible := False;
  if Assigned(FForm) then
  begin
    FForm.FGameThumbFlying := False;
    if Assigned(FForm.goverlayPaintBox) then
      FForm.goverlayPaintBox.Invalidate;
  end;
end;

procedure TGamesTabHelper.FlyTimerTick(Sender: TObject);
const
  FLY_DURATION_MS = 230;
var
  T, Ease: Double;
  L, TopY, W, H: Integer;
begin
  if (not FFlyActive) or (not Assigned(FFlyCardImg)) or (not Assigned(FForm)) then
  begin
    CancelCardFlyAnimation;
    Exit;
  end;

  T := (GetTickCount64 - FFlyStartTick) / FLY_DURATION_MS;
  if T >= 1.0 then
  begin
    CancelCardFlyAnimation;
    Exit;
  end;

  // Smooth cubic ease-out
  Ease := 1.0 - Power(1.0 - T, 3);
  L    := Round(FFlyFromRect.Left   + (FFlyToRect.Left   - FFlyFromRect.Left)   * Ease);
  TopY := Round(FFlyFromRect.Top    + (FFlyToRect.Top    - FFlyFromRect.Top)    * Ease);
  W    := Max(4, Round((FFlyFromRect.Right  - FFlyFromRect.Left) +
                       ((FFlyToRect.Right   - FFlyToRect.Left) -
                        (FFlyFromRect.Right - FFlyFromRect.Left)) * Ease));
  H    := Max(4, Round((FFlyFromRect.Bottom - FFlyFromRect.Top) +
                       ((FFlyToRect.Bottom  - FFlyToRect.Top) -
                        (FFlyFromRect.Bottom - FFlyFromRect.Top)) * Ease));
  FFlyCardImg.SetBounds(L, TopY, W, H);
  FFlyCardImg.BringToFront;
end;

procedure TGamesTabHelper.GameCardClick(Sender: TObject);
var
  Panel: TPanel;
  GameName, GameCfgDir, BGTemplate: string;
  Lines: TStringList;
  p: Integer;
  StartPt: TPoint;
  StartRect: TRect;
begin
  with FForm do
  begin
  if Sender is TPanel then Panel := TPanel(Sender)
  else if Sender is TImage then Panel := TPanel(TImage(Sender).Parent)
  else if Sender is TLabel then Panel := TPanel(TLabel(Sender).Parent)
  else Exit;

  CancelFilterAnimation;

  // Capture the card's current position in form coordinates before ShowGameHub
  // hides the library grid.
  StartPt := FForm.ScreenToClient(Panel.ClientToScreen(Point(0, 0)));
  StartRect := Bounds(StartPt.X, StartPt.Y, Panel.Width, Panel.Height);

  // Extract game name, AppID, and install path from card hint
  FActiveGameAppId := '';
  FActiveGamePath := '';
  Lines := TStringList.Create;
  try
    Lines.Text := Panel.Hint;
    if Lines.Count < 1 then Exit;
    GameName := Lines[0];
    if Lines.Count >= 2 then
      FActiveGamePath := Trim(Lines[1]);
  finally
    Lines.Free;
  end;

  FActiveGameIsNonSteam := False;
  if (Length(GameName) > 0) and (GameName[1] = '(') then
  begin
    p := Pos(') ', GameName);
    if p > 0 then
    begin
      FActiveGameAppId := Copy(GameName, 2, p - 2);
      GameName := Copy(GameName, p + 2, Length(GameName));
    end;
  end
  else
    FActiveGameIsNonSteam := True;

  if Assigned(autoSaveTimer) then
    autoSaveTimer.Enabled := False;
  FLoadingConfig := True;
  try
  FActiveGameName := GameName;
  FGameThumbFlying := True;
  ShowGameThumb(Panel);
  LoadGameToggleStates;

  // Navigate directly to MangoHud game config
  GameCfgDir := GetGameConfigDir(GameName);

  // Keep the recorded install path current for games that already have an
  // identity file. Selecting a card never creates or enables a profile.
  RefreshGameProfileIdentity(GameCfgDir, GameName, FActiveGamePath,
    IfThen(FActiveGameIsNonSteam, '', FActiveGameAppId));

  if (not FRuntimeProfile) or DirectoryExists(GameCfgDir) then
  begin
    if not DirectoryExists(GameCfgDir) then
      ForceDirectories(GameCfgDir);

    // First-selection stable seeding: copy only wrapper scripts from bgmod/
    // template folder. OptiScaler files will be copied only when the
    // OptiScaler toggle is explicitly enabled for this game.
    BGTemplate := IncludeTrailingPathDelimiter(GetBGModPath);
    ExecuteShellCommand('cp -f ' + ShellQuote(BGTemplate + 'bgmod') + ' ' +
      ShellQuote(GameCfgDir + 'bgmod') + ' 2>/dev/null && chmod 755 ' +
      ShellQuote(GameCfgDir + 'bgmod'));
    ExecuteShellCommand('cp -f ' + ShellQuote(BGTemplate + 'bgmod-uninstaller') + ' ' +
      ShellQuote(GameCfgDir + 'bgmod-uninstaller') + ' 2>/dev/null && chmod 755 ' +
      ShellQuote(GameCfgDir + 'bgmod-uninstaller'));
    ExecuteShellCommand('ln -sf bgmod ' + ShellQuote(GameCfgDir + 'fgmod') + ' 2>/dev/null');
    EnsureGameFGModOptiScalerConditional(GameCfgDir + 'bgmod');
  end;

  // Re-point the OptiScaler tab at the active game's config dir when active,
  // or at Global when the game is still using Global settings.
  if Assigned(FOptiscalerUpdate) then
  begin
    if FRuntimeProfile and (not IsGameProfileEnabled(GameCfgDir)) then
      FOptiscalerUpdate.FGModPath := GetGameConfigDir('')
    else
      FOptiscalerUpdate.FGModPath := GameCfgDir;
    try
      FOptiscalerUpdate.LoadVersionsFromFile;
      FOptiscalerUpdate.InitializeTab;
      RefreshOsStatusDots;
    except
      on E: Exception do
        WriteLn('[WARN] GameCardClick: could not reload OptiScaler status - ', E.Message);
    end;
  end;

  SyncActiveConfigFilePaths;

  if Assigned(FLosslessScalingHelper) then
  begin
    try
      TLosslessScalingTabHelper(FLosslessScalingHelper).LoadLosslessConfig;
    except
      on E: Exception do
        WriteLn('[WARN] GameCardClick: could not reload Lossless config - ', E.Message);
    end;
    FLoadingConfig := True;
  end;
  if Assigned(FOptiScalerHelper) then
  begin
    try
      TOptiScalerTabHelper(FOptiScalerHelper).LoadOptiScalerConfig;
    except
      on E: Exception do
        WriteLn('[WARN] GameCardClick: could not reload OptiScaler config - ', E.Message);
    end;
    FLoadingConfig := True;
  end;

  UpdateGameContextLabel;
  FLaunchCommand := GetLaunchCommand;
  if Assigned(commandPaintBox) then
    commandPaintBox.Invalidate;
  UpdateGameProfileStatusUI;
  if Assigned(FGameHubHelper) then
    TGameHubHelper(FGameHubHelper).ShowGameHub(Panel)
  else
    mangohudLabelClick(nil);
  StartCardFlyAnimation(StartRect);
  FLoadingConfig := True;
  finally
    FLoadingConfig := False;
  end;
  if Assigned(autoSaveTimer) then
    autoSaveTimer.Enabled := False;
  end;
end;



procedure TGamesTabHelper.GameCardUninstallClick(Sender: TObject);
var
  Panel: TPanel;
  GameName, GameCfgDir, GamePath, UninstallerBin: string;
  Lines, TargetDirs, MarkerFiles: TStringList;
  i, j: Integer;
begin
  with FForm do
  begin
  Panel := FRightClickedCard;
  if Panel = nil then Exit;

  // Extract game name and install path from Hint:
  // '(AppID) GameName' + LineEnding + 'LibPath/common/InstallDir'
  Lines := TStringList.Create;
  try
    if Panel.Hint = '' then Exit;
    Lines.Text := Panel.Hint;
    if Lines.Count < 2 then Exit;
    i := Pos(') ', Lines[0]);
    if i > 0 then
      GameName := Copy(Lines[0], i + 2, MaxInt)
    else
      GameName := Lines[0];
    GamePath := Lines[1];
  finally
    Lines.Free;
  end;

  if GameName = '' then Exit;

  // Ask user for confirmation before uninstalling changes
  if MessageDlg(rsUninstallChangesTitle,
                Format(rsUninstallChangesPrompt, [GameName]),
                mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;

  GameCfgDir := GetGameConfigDir(GameName);

  // Remove all OptiScaler/FGMod files from the game's install directory and subdirectories.
  if (GamePath <> '') and DirectoryExists(GamePath) then
  begin
    GamePath := IncludeTrailingPathDelimiter(GamePath);
    TargetDirs := TStringList.Create;
    try
      TargetDirs.Duplicates := dupIgnore;
      TargetDirs.Sorted := True;

      MarkerFiles := FindAllFiles(GamePath, 'goverlay.vars', True);
      try
        for j := 0 to MarkerFiles.Count - 1 do
          TargetDirs.Add(ExtractFilePath(MarkerFiles[j]));
      finally
        MarkerFiles.Free;
      end;

      MarkerFiles := FindAllFiles(GamePath, 'OptiScaler.dll', True);
      try
        for j := 0 to MarkerFiles.Count - 1 do
          TargetDirs.Add(ExtractFilePath(MarkerFiles[j]));
      finally
        MarkerFiles.Free;
      end;

      MarkerFiles := FindAllFiles(GamePath, 'OptiScaler.ini', True);
      try
        for j := 0 to MarkerFiles.Count - 1 do
          TargetDirs.Add(ExtractFilePath(MarkerFiles[j]));
      finally
        MarkerFiles.Free;
      end;

      MarkerFiles := FindAllFiles(GamePath, 'bgmod-uninstaller*', True);
      try
        for j := 0 to MarkerFiles.Count - 1 do
          TargetDirs.Add(ExtractFilePath(MarkerFiles[j]));
      finally
        MarkerFiles.Free;
      end;

      MarkerFiles := FindAllFiles(GamePath, 'fgmod-uninstaller*', True);
      try
        for j := 0 to MarkerFiles.Count - 1 do
          TargetDirs.Add(ExtractFilePath(MarkerFiles[j]));
      finally
        MarkerFiles.Free;
      end;

      MarkerFiles := FindAllFiles(GamePath, 'dlssnr-amd-install.txt', True);
      try
        for j := 0 to MarkerFiles.Count - 1 do
          TargetDirs.Add(ExtractFilePath(MarkerFiles[j]));
      finally
        MarkerFiles.Free;
      end;

      // Always include top-level GamePath as baseline
      TargetDirs.Add(GamePath);

      // Invoke the canonical bgmod-uninstaller binary once per candidate
      // directory instead of the legacy inline duplicate (RunFGModUninstallCommands).
      // The binary shares the marker-based IsGOverlayProxyFile logic with bgmod,
      // so cleanup correctness is identical across the launch-wrapper and GUI
      // flows. We pass BGMOD_CONFIG_DIR and BGMOD_BACKUPS_DIR so the uninstaller
      // can locate and restore native file backups before GameCfgDir is deleted.
      UninstallerBin := IncludeTrailingPathDelimiter(GameCfgDir) + 'bgmod-uninstaller';
      if not FileExists(UninstallerBin) then
        UninstallerBin := IncludeTrailingPathDelimiter(GetBGModPath) + 'bgmod-uninstaller';
      if not FileExists(UninstallerBin) then
        UninstallerBin := IncludeTrailingPathDelimiter(GetFGModOriginalPath) + 'bgmod-uninstaller';
      for j := 0 to TargetDirs.Count - 1 do
      begin
        if not DirectoryExists(TargetDirs[j]) then Continue;

        // Clean up DLSS-NR direct deployed files if install manifest is present
        if FileExists(IncludeTrailingPathDelimiter(TargetDirs[j]) + 'dlssnr-amd-install.txt') then
        begin
          Lines := TStringList.Create;
          try
            Lines.LoadFromFile(IncludeTrailingPathDelimiter(TargetDirs[j]) + 'dlssnr-amd-install.txt');
            for i := 0 to Lines.Count - 1 do
              if (Trim(Lines[i]) <> '') and FileExists(IncludeTrailingPathDelimiter(TargetDirs[j]) + Trim(Lines[i])) then
                DeleteFile(IncludeTrailingPathDelimiter(TargetDirs[j]) + Trim(Lines[i]));
            DeleteFile(IncludeTrailingPathDelimiter(TargetDirs[j]) + 'dlssnr-amd-install.txt');
          finally
            Lines.Free;
          end;
        end;

        ExecuteShellCommand(
          'BGMOD_CONFIG_DIR=' + ShellQuote(GameCfgDir) + ' ' +
          'BGMOD_BACKUPS_DIR=' + ShellQuote(IncludeTrailingPathDelimiter(TConfigManager.GetHostDataDir) + 'goverlay/backups/' + SanitizeFileName(GameName)) + ' ' +
          'STEAM_COMPAT_INSTALL_PATH=' + ShellQuote(TargetDirs[j]) + ' ' +
          ShellQuote(UninstallerBin) + ' -- 2>/dev/null');
        ExecuteShellCommand(
          'BGMOD_CONFIG_DIR=' + ShellQuote(GameCfgDir) + ' ' +
          'BGMOD_BACKUPS_DIR=' + ShellQuote(IncludeTrailingPathDelimiter(GameCfgDir) + 'backups') + ' ' +
          'STEAM_COMPAT_INSTALL_PATH=' + ShellQuote(TargetDirs[j]) + ' ' +
          ShellQuote(UninstallerBin) + ' -- 2>/dev/null');
      end;
    finally
      TargetDirs.Free;
    end;
  end;

  if DirectoryExists(IncludeTrailingPathDelimiter(TConfigManager.GetHostDataDir) + 'goverlay/backups/' + SanitizeFileName(GameName)) then
    DeleteDirectory(IncludeTrailingPathDelimiter(TConfigManager.GetHostDataDir) + 'goverlay/backups/' + SanitizeFileName(GameName), False);
  if DirectoryExists(IncludeTrailingPathDelimiter(TConfigManager.GetHostDataDir) + 'goverlay/state/' + SanitizeFileName(GameName)) then
    DeleteDirectory(IncludeTrailingPathDelimiter(TConfigManager.GetHostDataDir) + 'goverlay/state/' + SanitizeFileName(GameName), False);
  UpsertGamesIndexProfileState(GameName, GamePath, '', '', '', False, False);

  // Recursively delete the GOverlay game config directory only after the
  // uninstaller has executed and restored all native backups to the game.
  if (GameCfgDir <> '') and DirectoryExists(GameCfgDir) then
    DeleteDirectory(GameCfgDir, False);

  // Remove badge controls from the card panel.
  // GOverlay badges are tagged 2 at creation time; platform badges
  // (Steam/Wine, top-left) are tagged 1 and must survive uninstall.
  for i := Panel.ControlCount - 1 downto 0 do
  begin
    if (Panel.Controls[i] is TImage) and (Panel.Controls[i].Tag = 2) then
      Panel.Controls[i].Free
    else if (Panel.Controls[i] is TShape) or (Panel.Controls[i] is TLabel) then
      Panel.Controls[i].Free;
  end;

  // Reset badge mask
  Panel.Tag := 0;

  InvalidateModMarkerCache(GamePath);

  SendNotification('Goverlay', 'Changes uninstalled for ' + GameName, GetIconFile);
  end;
end;



procedure TGamesTabHelper.GameCardMouseEnter(Sender: TObject);
var
  Panel: TPanel;
  j: Integer;
begin
  with FForm do
  begin
  if FFilterAnimActive then Exit;
  DbgLog('GameCardMouseEnter: ' + TControl(Sender).Name);
  Panel := GetCardPanel(TControl(Sender));
  if Panel = nil then Exit;

  if Sender is TControl then
    TControl(Sender).Cursor := crHandPoint;

  if Panel = FHoveredCard then
  begin
    // Re-entering same card (e.g. from child control): ensure brightening
    FHoverDir := 1;
    if Assigned(FHoverTimer) and not FHoverTimer.Enabled then
      FHoverTimer.Enabled := True;
    Exit;
  end;

  // Snap previous hovered card back to dim and restore its size instantly.
  if Assigned(FHoveredCard) then
  begin
    ApplyCardBrightness(FHoveredCard, 100);
    for j := 0 to FHoveredCard.ControlCount - 1 do
      if FHoveredCard.Controls[j].Tag = 9990 then
      begin
        FHoveredCard.Controls[j].Visible := False;
        Break;
      end;
    FHoveredCard.SetBounds(
      FHoveredCard.Left + (FHoveredCard.Width - CARD_W) div 2,
      FHoveredCard.Top  + (FHoveredCard.Height - CARD_H) div 2,
      CARD_W, CARD_H);
    for j := 0 to FHoveredCard.ControlCount - 1 do
      if (FHoveredCard.Controls[j] is TImage) and (FHoveredCard.Controls[j].Tag <> 9990) then
      begin
        TImage(FHoveredCard.Controls[j]).SetBounds(0, 0, CARD_W, CARD_H);
        if FHoveredCard.Controls[j].Tag = 9995 then Break;
      end;
  end;

  FHoveredCard     := Panel;
  FHoverBrightness := 0;
  FHoverDir        := 1;
  FHoverBaseLeft   := Panel.Left;
  FHoverBaseTop    := Panel.Top;

  for j := 0 to Panel.ControlCount - 1 do
    if Panel.Controls[j].Tag = 9990 then
    begin
      Panel.Controls[j].Visible := True;
      Panel.Controls[j].BringToFront;
      Break;
    end;

  // Smooth scale-up is driven by HoverTimerTick; just bring to front now
  Panel.BringToFront;

  if not Assigned(FHoverTimer) then
  begin
    FHoverTimer          := TTimer.Create(FForm);
    FHoverTimer.Interval := 16;
    FHoverTimer.OnTimer  := @HoverTimerTick;
  end;
  FHoverTimer.Enabled := True;
  end;
end;



procedure TGamesTabHelper.GameCardMouseLeave(Sender: TObject);
var
  Panel: TPanel;
  j: Integer;
  Pt: TPoint;
begin
  with FForm do
  begin
  DbgLog('GameCardMouseLeave: ' + TControl(Sender).Name);
  Panel := GetCardPanel(TControl(Sender));
  if Panel = nil then Exit;

  if Panel <> FHoveredCard then
  begin
    DbgLog('GameCardMouseLeave: not hovered card, ignoring');
    Exit;
  end;

  if Assigned(FHoveredCard) then
  begin
    Pt := FHoveredCard.ScreenToClient(Mouse.CursorPos);
    if (Pt.X >= 0) and (Pt.Y >= 0) and (Pt.X < FHoveredCard.Width) and (Pt.Y < FHoveredCard.Height) then
      Exit;
  end;

  for j := 0 to Panel.ControlCount - 1 do
    if Panel.Controls[j].Tag = 9990 then
    begin
      Panel.Controls[j].Visible := False;
      Break;
    end;

  // Smooth shrink-back is driven by HoverTimerTick
  FHoverDir := -1;
  if Assigned(FHoverTimer) then
    FHoverTimer.Enabled := True;
  end;
end;



procedure TGamesTabHelper.GameCardMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  Panel: TPanel;
begin
  if Button <> mbRight then Exit;
  if not (Sender is TControl) then Exit;

  Panel := GetCardPanel(TControl(Sender));
  if not Assigned(Panel) then Exit;

  ShowGameCardMenu(Panel, TControl(Sender).ClientToScreen(Point(X, Y)));
end;



function TGamesTabHelper.GetCardPanel(AControl: TControl): TPanel;
var
  Curr: TControl;
begin
  Result := nil;
  Curr := AControl;
  while Assigned(Curr) do
  begin
    if (Curr is TPanel) and Assigned(FForm.FGamesPanel) and (Curr.Parent = FForm.FGamesPanel) then
    begin
      Result := TPanel(Curr);
      Exit;
    end;
    Curr := Curr.Parent;
  end;
end;


procedure TGamesTabHelper.ShowGameCardMenu(ACardPanel: TPanel; const AScreenPos: TPoint);
var
  GameName, GamePath: string;
  Lines: TStringList;
  i: Integer;
  HasMods: Boolean;
begin
  if not Assigned(ACardPanel) then Exit;

  with FForm do
  begin
    FRightClickedCard := ACardPanel;

    if Assigned(FOpenPrefixMenuItem) then
      FOpenPrefixMenuItem.Visible :=
        (ACardPanel.Hint <> '') and (ACardPanel.Hint[1] = '(');

    if Assigned(FGameSpecificMenuItem) then
    begin
      FGameSpecificMenuItem.Visible := FRuntimeProfile;
      if FRuntimeProfile and GetCardGameInfo(ACardPanel, GameName, GamePath) then
        FGameSpecificMenuItem.Checked :=
          IsGameProfileEnabled(GetGameConfigDir(GameName));
    end;

    if Assigned(FUninstallMenuItem) then
    begin
      HasMods := False;
      if ACardPanel.Hint <> '' then
      begin
        Lines := TStringList.Create;
        try
          Lines.Text := ACardPanel.Hint;
          if Lines.Count >= 2 then
          begin
            i := Pos(') ', Lines[0]);
            if i > 0 then
              GameName := Copy(Lines[0], i + 2, MaxInt)
            else
              GameName := Lines[0];
            GamePath := Lines[1];
            HasMods := HasInstalledModMarkers(GameName, GamePath);
          end;
        finally
          Lines.Free;
        end;
      end;
      FUninstallMenuItem.Visible := HasMods;
      if Assigned(FUninstallSeparatorMenuItem) then
        FUninstallSeparatorMenuItem.Visible := HasMods;
    end;

    if GetEnvironmentVariable('GOVERLAY_TEST_SANDBOX_DIR') = '' then
      FGameCardMenu.PopUp(AScreenPos.X, AScreenPos.Y);
  end;
end;


procedure TGamesTabHelper.GameCardMenuButtonClick(Sender: TObject);
var
  Ctrl: TControl;
  Panel: TPanel;
  Pt: TPoint;
begin
  if not (Sender is TControl) then Exit;
  Ctrl := TControl(Sender);
  Panel := GetCardPanel(Ctrl);
  if not Assigned(Panel) then Exit;

  Pt := Ctrl.ClientToScreen(Point(Ctrl.Width, Ctrl.Height));
  ShowGameCardMenu(Panel, Pt);
end;


procedure TGamesTabHelper.CreateActionPanel(CardPanel: TPanel);
var
  ActionBtn: TImage;
  Bmp: TBitmap;
  cx, cy: Integer;
begin
  if not Assigned(CardPanel) then Exit;

  ActionBtn := TImage.Create(CardPanel);
  ActionBtn.Parent := CardPanel;
  ActionBtn.SetBounds(CARD_W - 32, CARD_H - 32, 26, 26);
  ActionBtn.Tag := 9990;
  ActionBtn.Visible := False;
  ActionBtn.Transparent := True;
  ActionBtn.AntialiasingMode := amOn;
  ActionBtn.Cursor := crHandPoint;
  ActionBtn.Hint := 'Game options';
  ActionBtn.ShowHint := True;

  Bmp := TBitmap.Create;
  try
    Bmp.SetSize(26, 26);
    Bmp.Canvas.Brush.Color := clFuchsia;
    Bmp.Canvas.FillRect(0, 0, 26, 26);

    // Dark circular pill
    Bmp.Canvas.Brush.Color := RGBToColor(16, 20, 30);
    Bmp.Canvas.Pen.Style   := psClear;
    Bmp.Canvas.RoundRect(1, 1, 25, 25, 24, 24);

    // 3 white dots
    cx := 13;
    cy := 13;
    Bmp.Canvas.Brush.Color := clWhite;
    Bmp.Canvas.Pen.Style   := psClear;
    Bmp.Canvas.Rectangle(cx - 1, cy - 6, cx + 2, cy - 3);
    Bmp.Canvas.Rectangle(cx - 1, cy - 1, cx + 2, cy + 2);
    Bmp.Canvas.Rectangle(cx - 1, cy + 4, cx + 2, cy + 7);

    ActionBtn.Picture.Bitmap.Assign(Bmp);
    ActionBtn.Picture.Bitmap.TransparentColor := clFuchsia;
    ActionBtn.Picture.Bitmap.Transparent := True;
  finally
    Bmp.Free;
  end;

  ActionBtn.OnClick := @GameCardMenuButtonClick;
  ActionBtn.OnMouseUp := @GameCardMouseUp;
  ActionBtn.OnMouseEnter := @GameCardMouseEnter;
  ActionBtn.OnMouseLeave := @GameCardMouseLeave;
end;


procedure TGamesTabHelper.GameHoverFolderClick(Sender: TObject);
var
  Panel: TPanel;
begin
  Panel := GetCardPanel(TControl(Sender));
  if Assigned(Panel) then
  begin
    FForm.FRightClickedCard := Panel;
    GameCardOpenFolderClick(Sender);
  end;
end;


procedure TGamesTabHelper.GameHoverPrefixClick(Sender: TObject);
var
  Panel: TPanel;
begin
  Panel := GetCardPanel(TControl(Sender));
  if Assigned(Panel) then
  begin
    FForm.FRightClickedCard := Panel;
    GameCardOpenPrefixClick(Sender);
  end;
end;


procedure TGamesTabHelper.GameHoverUninstallClick(Sender: TObject);
var
  Panel: TPanel;
begin
  Panel := GetCardPanel(TControl(Sender));
  if Assigned(Panel) then
  begin
    FForm.FRightClickedCard := Panel;
    GameCardUninstallClick(Sender);
  end;
end;


procedure TGamesTabHelper.GameCardOpenFolderClick(Sender: TObject);
var
  Panel: TPanel;
  GamePath: string;
  Lines: TStringList;
begin
  with FForm do
  begin
  Panel := FRightClickedCard;
  if Panel = nil then Exit;

  Lines := TStringList.Create;
  try
    Lines.Text := Panel.Hint;
    if Lines.Count >= 2 then
      GamePath := Lines[1]
    else
      Exit;
  finally
    Lines.Free;
  end;

  if DirectoryExists(GamePath) then
    ExecuteShellCommand('xdg-open ' + ShellQuote(GamePath));
  end;
end;



procedure TGamesTabHelper.GameCardOpenPrefixClick(Sender: TObject);
var
  Panel: TPanel;
  GamePath: string;
  PrefixPath: string;
  Lines: TStringList;
  AppID: string;
  p: Integer;
begin
  with FForm do
  begin
  Panel := FRightClickedCard;
  if Panel = nil then Exit;

  Lines := TStringList.Create;
  try
    Lines.Text := Panel.Hint;
    if Lines.Count >= 2 then
    begin
      AppID := '';
      if (Length(Lines[0]) > 0) and (Lines[0][1] = '(') then
      begin
        p := Pos(') ', Lines[0]);
        if p > 0 then
          AppID := Copy(Lines[0], 2, p - 2);
      end;
      
      GamePath := Lines[1];
    end
    else
      Exit;
  finally
    Lines.Free;
  end;

  if AppID <> '' then
  begin
    p := Pos('/common/', GamePath);
    if p > 0 then
    begin
      PrefixPath := Copy(GamePath, 1, p - 1) + '/compatdata/' + AppID + '/pfx';
      if DirectoryExists(PrefixPath) then
        ExecuteShellCommand('xdg-open ' + ShellQuote(PrefixPath));
    end;
  end;
  end;
end;

function TGamesTabHelper.CloneGlobalConfigToGame(const AGameName: string; const AGamePath: string): Boolean;
var
  GameCfgDir, GlobalCfgDir, GameLogDir: string;
  GlobalVkBasaltFile, GlobalVkSumiFile, GlobalMangoFile: string;
  BGTemplate: string;
  MangoLines: TStringList;
  I: Integer;
  Ini: TIniFile;
  OptiEnabled: Boolean;
begin
  Result := False;
  if Trim(AGameName) = '' then Exit;

  GameCfgDir := IncludeTrailingPathDelimiter(FForm.GetGameConfigDir(AGameName));
  if not DirectoryExists(GameCfgDir) then
    ForceDirectories(GameCfgDir);

  GlobalCfgDir := IncludeTrailingPathDelimiter(FForm.GetGameConfigDir(''));

  // 1. MangoHud.conf
  GlobalMangoFile := GlobalCfgDir + 'MangoHud.conf';
  if not FileExists(GlobalMangoFile) then
    GlobalMangoFile := IncludeTrailingPathDelimiter(GetMangoHudConfigDir()) + 'MangoHud.conf';
  if FileExists(GlobalMangoFile) then
  begin
    CopyFile(GlobalMangoFile, GameCfgDir + 'MangoHud.conf');
    // Point the cloned profile's CSV output at its dedicated game log folder
    // so logs never share the global folder between games.
    GameLogDir := FForm.GetGameLogDir(AGameName);
    if not DirectoryExists(GameLogDir) then
      ForceDirectories(GameLogDir);
    MangoLines := TStringList.Create;
    try
      MangoLines.LoadFromFile(GameCfgDir + 'MangoHud.conf');
      for I := 0 to MangoLines.Count - 1 do
        if StartsText('output_folder=', MangoLines[I]) then
          MangoLines[I] := 'output_folder=' + GameLogDir;
      MangoLines.SaveToFile(GameCfgDir + 'MangoHud.conf');
    finally
      MangoLines.Free;
    end;
  end;

  // 2. vkBasalt.conf
  GlobalVkBasaltFile := IncludeTrailingPathDelimiter(GetVkBasaltConfigDir()) + 'vkBasalt.conf';
  if FileExists(GlobalVkBasaltFile) then
    CopyFile(GlobalVkBasaltFile, GameCfgDir + 'vkBasalt.conf');

  // 3. vkSumi.conf
  GlobalVkSumiFile := IncludeTrailingPathDelimiter(GetVkSumiConfigDir()) + 'vkSumi.conf';
  if FileExists(GlobalVkSumiFile) then
    CopyFile(GlobalVkSumiFile, GameCfgDir + 'vkSumi.conf');

  // 4. OptiScaler.ini, fakenvapi.ini, goverlay.vars
  if FileExists(GlobalCfgDir + 'OptiScaler.ini') then
    CopyFile(GlobalCfgDir + 'OptiScaler.ini', GameCfgDir + 'OptiScaler.ini');
  if FileExists(GlobalCfgDir + 'fakenvapi.ini') then
    CopyFile(GlobalCfgDir + 'fakenvapi.ini', GameCfgDir + 'fakenvapi.ini');
  if FileExists(GlobalCfgDir + 'goverlay.vars') then
    CopyFile(GlobalCfgDir + 'goverlay.vars', GameCfgDir + 'goverlay.vars');

  // 5. Lossless scaling configs (lsfg.toml, conf.toml)
  if FileExists(GlobalCfgDir + 'lsfg.toml') then
    CopyFile(GlobalCfgDir + 'lsfg.toml', GameCfgDir + 'lsfg.toml');
  if FileExists(GlobalCfgDir + 'conf.toml') then
    CopyFile(GlobalCfgDir + 'conf.toml', GameCfgDir + 'conf.toml');

  // 6. bgmod.conf
  OptiEnabled := False;
  if FileExists(GlobalCfgDir + 'bgmod.conf') then
  begin
    CopyFile(GlobalCfgDir + 'bgmod.conf', GameCfgDir + 'bgmod.conf');
    try
      Ini := TIniFile.Create(GameCfgDir + 'bgmod.conf');
      try
        Ini.WriteString('Env', 'MANGOHUD_CONFIGFILE', GameCfgDir + 'MangoHud.conf');
        // bgmod's resolved-target cache is per game: never inherit it from
        // the global profile. Global custom-item catalogs are inherited at
        // load time and should not be duplicated into per-game configs.
        Ini.DeleteKey('Config', 'TARGET_EXE');
        Ini.DeleteKey('Config', 'MANUAL_TARGET_EXE');
        Ini.DeleteKey('Config', 'GAME_DIR');
        Ini.EraseSection('CustomVariables');
        Ini.EraseSection('CustomArguments');
        Ini.EraseSection('CustomWrappers');
        Ini.EraseSection('CustomPreLaunch');
        Ini.EraseSection('CustomPostLaunch');
        OptiEnabled := Ini.ReadString('Config', 'GOVERLAY_OPTISCALER', '0') = '1';
      finally
        Ini.Free;
      end;
    except
      on E: Exception do
        DbgLog('[WARN] CloneGlobalConfigToGame: error updating bgmod.conf - ' + E.Message);
    end;
  end;

  // 6b. Cloning creates a game profile: enable it and update games.index
  WriteGameProfileIdentity(GameCfgDir, AGameName, AGamePath, True);
  UpsertGamesIndexProfileState(AGameName, AGamePath, '', '', '', False, True);

  // 7. Base wrappers (bgmod, bgmod-uninstaller, fgmod link)
  BGTemplate := IncludeTrailingPathDelimiter(GetBGModPath);
  ExecuteShellCommand('cp -f ' + ShellQuote(BGTemplate + 'bgmod') + ' ' +
    ShellQuote(GameCfgDir + 'bgmod') + ' 2>/dev/null && chmod 755 ' +
    ShellQuote(GameCfgDir + 'bgmod'));
  ExecuteShellCommand('cp -f ' + ShellQuote(BGTemplate + 'bgmod-uninstaller') + ' ' +
    ShellQuote(GameCfgDir + 'bgmod-uninstaller') + ' 2>/dev/null && chmod 755 ' +
    ShellQuote(GameCfgDir + 'bgmod-uninstaller'));
  ExecuteShellCommand('ln -sf bgmod ' + ShellQuote(GameCfgDir + 'fgmod') + ' 2>/dev/null');
  FForm.EnsureGameFGModOptiScalerConditional(GameCfgDir + 'bgmod');

  // 8. If OptiScaler enabled, deploy DLLs
  if OptiEnabled then
  begin
    try
      FForm.CopyOptiScalerGameFiles(GameCfgDir);
    except
      on E: Exception do
        DbgLog('[WARN] CloneGlobalConfigToGame: error deploying OptiScaler files - ' + E.Message);
    end;
  end;

  Result := True;
end;

procedure TGamesTabHelper.GameCardCloneGlobalClick(Sender: TObject);
var
  CardPanel: TPanel;
  GameName, GamePath: string;
  Lines: TStringList;
  i: Integer;
  HasMods: Boolean;
begin
  with FForm do
  begin
    CardPanel := FRightClickedCard;
    if not Assigned(CardPanel) then Exit;

    if CardPanel.Hint = '' then Exit;

    Lines := TStringList.Create;
    try
      Lines.Text := CardPanel.Hint;
      if Lines.Count < 2 then Exit;

      i := Pos(') ', Lines[0]);
      if i > 0 then
        GameName := Copy(Lines[0], i + 2, MaxInt)
      else
        GameName := Lines[0];
      GamePath := Lines[1];
    finally
      Lines.Free;
    end;

    HasMods := HasInstalledModMarkers(GameName, GamePath);

    if HasMods then
    begin
      if MessageDlg('Goverlay',
                    Format('Overwrite existing configuration for "%s" with global settings?', [GameName]),
                    mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
        Exit;
    end;

    if CloneGlobalConfigToGame(GameName, GamePath) then
    begin
      InvalidateModMarkerCache(GamePath);
      UpdateGameCardBadge(GameName);
      SendNotification('Goverlay', 'Global configurations cloned for ' + GameName, GetIconFile);
    end;
  end;
end;

procedure TGamesTabHelper.GameCardGameSpecificClick(Sender: TObject);
var
  GameName, GamePath, GameCfgDir, AppId: string;
  Marker: TStringList;
begin
  with FForm do
  begin
    if not Assigned(FRightClickedCard) then Exit;
    if not GetCardGameInfo(FRightClickedCard, GameName, GamePath, AppId) then Exit;
    GameCfgDir := IncludeTrailingPathDelimiter(GetGameConfigDir(GameName));

    if not IsGameProfileEnabled(GameCfgDir) then
    begin
      if not FileExists(GameCfgDir + 'bgmod.conf') then
        CloneGlobalConfigToGame(GameName, GamePath)
      else
        WriteGameProfileIdentity(GameCfgDir, GameName, GamePath, True,
          IfThen((FRightClickedCard.Hint <> '') and (FRightClickedCard.Hint[1] = '('), AppId, ''));
      if not FileExists(GameCfgDir + 'bgmod.conf') then
      begin
        ForceDirectories(GameCfgDir);
        Marker := TStringList.Create;
        try
          Marker.Add('[Config]');
          Marker.SaveToFile(GameCfgDir + 'bgmod.conf');
        finally
          Marker.Free;
        end;
      end;
      UpsertGamesIndexProfileState(GameName, GamePath,
        IfThen((FRightClickedCard.Hint <> '') and (FRightClickedCard.Hint[1] = '('), 'steam', ''),
        IfThen((FRightClickedCard.Hint <> '') and (FRightClickedCard.Hint[1] = '('), AppId, ''),
        '', False, True);
      SendNotification('Goverlay', GameName + ' now uses its game-specific settings at launch', GetIconFile);
    end
    else
    begin
      WriteGameProfileIdentity(GameCfgDir, GameName, GamePath, False,
        IfThen((FRightClickedCard.Hint <> '') and (FRightClickedCard.Hint[1] = '('), AppId, ''));
      UpsertGamesIndexProfileState(GameName, GamePath,
        IfThen((FRightClickedCard.Hint <> '') and (FRightClickedCard.Hint[1] = '('), 'steam', ''),
        IfThen((FRightClickedCard.Hint <> '') and (FRightClickedCard.Hint[1] = '('), AppId, ''),
        '', False, False);
      SendNotification('Goverlay', GameName + ' now uses the global settings at launch', GetIconFile);
    end;
    UpdateGameCardBadge(GameName);
    if SameText(FActiveGameName, GameName) then
      ReloadActiveProfileUI;
  end;
end;

function TGamesTabHelper.GetCardGameInfo(ACard: TPanel;
  out AGameName, ASubPath, AAppId: string): Boolean; overload;
var
  Lines: TStringList;
  p: Integer;
begin
  Result := False;
  AGameName := '';
  ASubPath := '';
  AAppId := '';
  if not Assigned(ACard) or (ACard.Hint = '') then Exit;

  Lines := TStringList.Create;
  try
    Lines.Text := ACard.Hint;
    if Lines.Count < 1 then Exit;
    if (Lines[0] <> '') and (Lines[0][1] = '(') then
    begin
      p := Pos(') ', Lines[0]);
      if p > 0 then
      begin
        AAppId := Copy(Lines[0], 2, p - 2);
        AGameName := Trim(Copy(Lines[0], p + 2, MaxInt));
      end
      else
        AGameName := Trim(Lines[0]);
    end
    else
      AGameName := Trim(Lines[0]);
    if Lines.Count >= 2 then
      ASubPath := Lines[1];
    AGameName := Trim(AGameName);
    Result := AGameName <> '';
  finally
    Lines.Free;
  end;
end;

function TGamesTabHelper.GetCardGameInfo(ACard: TPanel;
  out AGameName, ASubPath: string): Boolean; overload;
var
  AppId: string;
begin
  Result := GetCardGameInfo(ACard, AGameName, ASubPath, AppId);
end;

procedure TGamesTabHelper.UpdateCardCoverImage(ACard: TPanel;
  const ACoverPath: string);
var
  CardImage: TImage;
  ScaledBmp: TBitmap;
  CardIdx, j: Integer;
begin
  with FForm do
  begin
    if not Assigned(ACard) or not FileExists(ACoverPath) then Exit;

    CardImage := nil;
    for j := 0 to ACard.ControlCount - 1 do
      if (ACard.Controls[j] is TImage) and (ACard.Controls[j].Tag = 9995) then
      begin
        CardImage := TImage(ACard.Controls[j]);
        Break;
      end;
    if CardImage = nil then
      for j := 0 to ACard.ControlCount - 1 do
        if (ACard.Controls[j] is TImage) and (ACard.Controls[j].Tag <> 9990) then
        begin
          CardImage := TImage(ACard.Controls[j]);
          Break;
        end;
    if CardImage = nil then Exit;

    if not LoadPictureByMagic(CardImage.Picture, ACoverPath) then
      Exit;
    if (CardImage.Picture.Graphic = nil) or
       (CardImage.Picture.Graphic.Width <= 0) or
       (CardImage.Picture.Graphic.Height <= 0) then Exit;

    ScaledBmp := TBitmap.Create;
    try
      ScaledBmp.SetSize(CARD_W, CARD_H);
      DrawCoverAspectFill(ScaledBmp, CardImage.Picture.Graphic);
      ProcessCoverBitmap(ScaledBmp, GRAD_H);
      CardImage.Picture.Bitmap.Assign(ScaledBmp);

      if Assigned(FCardPanels) and Assigned(FOrigCovers) then
      begin
        CardIdx := FCardPanels.IndexOf(ACard);
        if (CardIdx >= 0) and (CardIdx < FOrigCovers.Count) then
        begin
          if FOrigCovers[CardIdx] <> nil then
            TLazIntfImage(FOrigCovers[CardIdx]).Free;
          FOrigCovers[CardIdx] := ScaledBmp.CreateIntfImage;
        end;
      end;

      FreeAndNil(FGameThumbBmp);
      FGameThumbBmp := TBitmap.Create;
      try
        FGameThumbBmp.Assign(ScaledBmp);
      except
        FreeAndNil(FGameThumbBmp);
      end;
      if Assigned(goverlayPaintBox) then
        goverlayPaintBox.Invalidate;
    finally
      ScaledBmp.Free;
    end;

    for j := 0 to ACard.ControlCount - 1 do
      if (ACard.Controls[j] is TLabel) and (ACard.Controls[j].Tag = 9991) then
      begin
        ACard.Controls[j].Visible := False;
        Break;
      end;

    ApplyCardBrightness(ACard, 100);
  end;
end;

procedure TGamesTabHelper.GameCardSetCoverClick(Sender: TObject);
var
  CardPanel: TPanel;
  GameName, SubPath, AppId: string;
  CustomCacheDir, NonSteamCacheDir, SanitizedName, Ext, TargetPath, SrcPath: string;
  Dlg: TOpenDialog;
  Exts: array[0..3] of string;
  i: Integer;
begin
  with FForm do
  begin
    CardPanel := FRightClickedCard;
    if not GetCardGameInfo(CardPanel, GameName, SubPath, AppId) then Exit;

    Dlg := TOpenDialog.Create(FForm);
    try
      Dlg.Title := 'Select custom cover image';
      Dlg.Filter := 'Image files (*.png;*.jpg;*.jpeg;*.webp)|*.png;*.jpg;*.jpeg;*.webp|All files (*.*)|*.*';
      Dlg.Options := Dlg.Options + [ofFileMustExist, ofPathMustExist];
      if not Dlg.Execute then Exit;
      SrcPath := Dlg.FileName;
    finally
      Dlg.Free;
    end;

    Ext := LowerCase(ExtractFileExt(SrcPath));
    if (Ext <> '.png') and (Ext <> '.jpg') and (Ext <> '.jpeg') and (Ext <> '.webp') then
    begin
      ShowMessage('Unsupported image format. Please choose a PNG, JPG, JPEG or WebP file.');
      Exit;
    end;

    CustomCacheDir := IncludeTrailingPathDelimiter(GetGOverlayCacheDir()) + 'custom_covers/';
    NonSteamCacheDir := IncludeTrailingPathDelimiter(GetGOverlayCacheDir()) + 'nonsteam_covers/';
    ForceDirectories(CustomCacheDir);
    ForceDirectories(NonSteamCacheDir);
    SanitizedName := SanitizeFileName(GameName);

    Exts[0] := '.png';
    Exts[1] := '.jpg';
    Exts[2] := '.jpeg';
    Exts[3] := '.webp';

    // Purge previous custom cover variants and fallback markers for this game.
    for i := Low(Exts) to High(Exts) do
    begin
      if AppId <> '' then
      begin
        DeleteFile(CustomCacheDir + AppId + Exts[i]);
        DeleteFile(CustomCacheDir + AppId + Exts[i] + '.fallback');
      end;
      DeleteFile(CustomCacheDir + SanitizedName + Exts[i]);
      DeleteFile(CustomCacheDir + SanitizedName + Exts[i] + '.fallback');
      DeleteFile(NonSteamCacheDir + SanitizedName + Exts[i]);
      DeleteFile(NonSteamCacheDir + SanitizedName + Exts[i] + '.fallback');
    end;

    if Ext = '.webp' then
    begin
      TargetPath := CustomCacheDir + SanitizedName + '.png';
      if not ConvertWebPToPng(SrcPath, TargetPath) then
      begin
        ShowMessage('Could not decode WebP image (install webp, imagemagick, or ffmpeg).');
        Exit;
      end;
      Ext := '.png';
    end
    else
    begin
      TargetPath := CustomCacheDir + SanitizedName + Ext;
      if not CopyFile(SrcPath, TargetPath) then
      begin
        ShowMessage('Could not copy the selected cover image.');
        Exit;
      end;
    end;

    if AppId <> '' then
      CopyFile(TargetPath, CustomCacheDir + AppId + Ext);
    CopyFile(TargetPath, NonSteamCacheDir + SanitizedName + Ext);

    UpdateCardCoverImage(CardPanel, TargetPath);
  end;
end;

procedure TGamesTabHelper.GameCardSetCoverUrlClick(Sender: TObject);
var
  CardPanel: TPanel;
  GameName, SubPath, AppId: string;
  CustomCacheDir, NonSteamCacheDir, SanitizedName, Ext, TargetPath, TempFile, UrlStr: string;
  P: TProcess;
  CurlOk: Boolean;
  Exts: array[0..3] of string;
  i: Integer;
  FS: TFileStream;
  HeaderBuf: array[0..15] of Byte;
  BytesRead: Integer;
begin
  with FForm do
  begin
    CardPanel := FRightClickedCard;
    if not GetCardGameInfo(CardPanel, GameName, SubPath, AppId) then Exit;

    UrlStr := '';
    if not InputQuery('Set Custom Cover from URL', 'Enter image URL (PNG, JPG, WebP):', UrlStr) then
      Exit;

    UrlStr := Trim(UrlStr);
    if UrlStr = '' then Exit;

    if (Pos('http://', LowerCase(UrlStr)) <> 1) and (Pos('https://', LowerCase(UrlStr)) <> 1) then
    begin
      ShowMessage('Invalid URL. Please enter an HTTP or HTTPS link.');
      Exit;
    end;

    CustomCacheDir := IncludeTrailingPathDelimiter(GetGOverlayCacheDir()) + 'custom_covers/';
    NonSteamCacheDir := IncludeTrailingPathDelimiter(GetGOverlayCacheDir()) + 'nonsteam_covers/';
    ForceDirectories(CustomCacheDir);
    ForceDirectories(NonSteamCacheDir);
    SanitizedName := SanitizeFileName(GameName);

    TempFile := CustomCacheDir + 'temp_url_cover_' + IntToStr(GetTickCount64);
    if FileExists(TempFile) then DeleteFile(TempFile);

    P := TProcess.Create(nil);
    try
      P.Executable := 'curl';
      P.Parameters.Add('-L');
      P.Parameters.Add('--fail');
      P.Parameters.Add('-s');
      P.Parameters.Add('--connect-timeout');
      P.Parameters.Add('5');
      P.Parameters.Add('--max-time');
      P.Parameters.Add('15');
      P.Parameters.Add('-o');
      P.Parameters.Add(TempFile);
      P.Parameters.Add(UrlStr);
      P.Options := [poWaitOnExit];
      try
        P.Execute;
        CurlOk := (P.ExitStatus = 0);
      except
        CurlOk := False;
      end;
    finally
      P.Free;
    end;

    if not CurlOk or not FileExists(TempFile) or (FileSize(TempFile) <= 2048) then
    begin
      if FileExists(TempFile) then DeleteFile(TempFile);
      ShowMessage('Failed to download cover image from the provided URL. Please verify the link and try again.');
      Exit;
    end;

    // Detect format from magic bytes:
    // PNG: 89 50 4E 47
    // JPG: FF D8 FF
    // WEBP: RIFF....WEBP (52 49 46 46 .... 57 45 42 50)
    Ext := '';
    FillChar(HeaderBuf, SizeOf(HeaderBuf), 0);
    try
      FS := TFileStream.Create(TempFile, fmOpenRead or fmShareDenyNone);
      try
        BytesRead := FS.Read(HeaderBuf, SizeOf(HeaderBuf));
      finally
        FS.Free;
      end;
    except
      BytesRead := 0;
    end;

    if (BytesRead >= 4) and (HeaderBuf[0] = $89) and (HeaderBuf[1] = $50) and
       (HeaderBuf[2] = $4E) and (HeaderBuf[3] = $47) then
      Ext := '.png'
    else if (BytesRead >= 3) and (HeaderBuf[0] = $FF) and (HeaderBuf[1] = $D8) and (HeaderBuf[2] = $FF) then
      Ext := '.jpg'
    else if (BytesRead >= 12) and (HeaderBuf[0] = Ord('R')) and (HeaderBuf[1] = Ord('I')) and
            (HeaderBuf[2] = Ord('F')) and (HeaderBuf[3] = Ord('F')) and
            (HeaderBuf[8] = Ord('W')) and (HeaderBuf[9] = Ord('E')) and
            (HeaderBuf[10] = Ord('B')) and (HeaderBuf[11] = Ord('P')) then
      Ext := '.webp'
    else
    begin
      // Fallback: check extension from URL path
      Ext := LowerCase(ExtractFileExt(UrlStr));
      if Pos('?', Ext) > 0 then
        Ext := Copy(Ext, 1, Pos('?', Ext) - 1);
      if (Ext <> '.png') and (Ext <> '.jpg') and (Ext <> '.jpeg') and (Ext <> '.webp') then
        Ext := '';
    end;

    if Ext = '' then
    begin
      if FileExists(TempFile) then DeleteFile(TempFile);
      ShowMessage('Downloaded file is not a supported image format (PNG, JPG, WebP).');
      Exit;
    end;

    Exts[0] := '.png';
    Exts[1] := '.jpg';
    Exts[2] := '.jpeg';
    Exts[3] := '.webp';

    // Purge previous custom cover variants and fallback markers for this game.
    for i := Low(Exts) to High(Exts) do
    begin
      if AppId <> '' then
      begin
        DeleteFile(CustomCacheDir + AppId + Exts[i]);
        DeleteFile(CustomCacheDir + AppId + Exts[i] + '.fallback');
      end;
      DeleteFile(CustomCacheDir + SanitizedName + Exts[i]);
      DeleteFile(CustomCacheDir + SanitizedName + Exts[i] + '.fallback');
      DeleteFile(NonSteamCacheDir + SanitizedName + Exts[i]);
      DeleteFile(NonSteamCacheDir + SanitizedName + Exts[i] + '.fallback');
    end;

    if Ext = '.webp' then
    begin
      TargetPath := CustomCacheDir + SanitizedName + '.png';
      if not ConvertWebPToPng(TempFile, TargetPath) then
      begin
        if FileExists(TempFile) then DeleteFile(TempFile);
        ShowMessage('Could not decode downloaded WebP image (install webp, imagemagick, or ffmpeg).');
        Exit;
      end;
      if FileExists(TempFile) then DeleteFile(TempFile);
      Ext := '.png';
    end
    else
    begin
      TargetPath := CustomCacheDir + SanitizedName + Ext;
      if not RenameFile(TempFile, TargetPath) then
      begin
        if not CopyFile(TempFile, TargetPath) then
        begin
          if FileExists(TempFile) then DeleteFile(TempFile);
          ShowMessage('Could not save downloaded cover image.');
          Exit;
        end;
        DeleteFile(TempFile);
      end;
    end;

    if AppId <> '' then
      CopyFile(TargetPath, CustomCacheDir + AppId + Ext);
    CopyFile(TargetPath, NonSteamCacheDir + SanitizedName + Ext);

    UpdateCardCoverImage(CardPanel, TargetPath);
  end;
end;

procedure TGamesTabHelper.GameCardResetCoverClick(Sender: TObject);
var
  CardPanel: TPanel;
  GameName, SubPath, AppId, HomeDir: string;
  CustomCacheDir, NonSteamCacheDir, SanitizedName, CachePath, ResolvedPath: string;
  Exts: array[0..3] of string;
  i: Integer;
begin
  with FForm do
  begin
    CardPanel := FRightClickedCard;
    if not GetCardGameInfo(CardPanel, GameName, SubPath, AppId) then Exit;

    HomeDir := IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME'));

    CustomCacheDir := IncludeTrailingPathDelimiter(GetGOverlayCacheDir()) + 'custom_covers/';
    NonSteamCacheDir := IncludeTrailingPathDelimiter(GetGOverlayCacheDir()) + 'nonsteam_covers/';
    SanitizedName := SanitizeFileName(GameName);

    Exts[0] := '.png';
    Exts[1] := '.jpg';
    Exts[2] := '.jpeg';
    Exts[3] := '.webp';
    for i := Low(Exts) to High(Exts) do
    begin
      if AppId <> '' then
      begin
        DeleteFile(CustomCacheDir + AppId + Exts[i]);
        DeleteFile(CustomCacheDir + AppId + Exts[i] + '.fallback');
      end;
      DeleteFile(CustomCacheDir + SanitizedName + Exts[i]);
      DeleteFile(CustomCacheDir + SanitizedName + Exts[i] + '.fallback');
      DeleteFile(NonSteamCacheDir + SanitizedName + Exts[i]);
      DeleteFile(NonSteamCacheDir + SanitizedName + Exts[i] + '.fallback');
    end;

    if AppId <> '' then
    begin
      ResolvedPath := FindSteamLocalCover(AppId, HomeDir);
      if ResolvedPath <> '' then
        UpdateCardCoverImage(CardPanel, ResolvedPath);
      Exit;
    end;

    ResolvedPath := '';
    if ResolveNonSteamLocalCover(GameName, SubPath, ResolvedPath) then
    begin
      UpdateCardCoverImage(CardPanel, ResolvedPath);
      Exit;
    end;

    CachePath := NonSteamCacheDir + SanitizedName + '.jpg';
    ForceDirectories(NonSteamCacheDir);
    GenerateFallbackCover(CachePath, FForm);
    if FileExists(CachePath) then
      UpdateCardCoverImage(CardPanel, CachePath);
  end;
end;



procedure TGamesTabHelper.AddNonSteamFolderClick(Sender: TObject);
var
  FolderDlg: TSelectDirectoryDialog;
  NonSteamFile, SelectedDir: string;
  Lines: TStringList;
  I: Integer;
begin
  with FForm do
  begin
  NonSteamFile := IncludeTrailingPathDelimiter(TConfigManager.GetGoverlayFolder) + 'nonsteam_folders.txt';

  FolderDlg := TSelectDirectoryDialog.Create(FForm);
  try
    FolderDlg.Title := 'Select a non-Steam game or library folder';
    if not FolderDlg.Execute then Exit;
    SelectedDir := FolderDlg.FileName;
  finally
    FolderDlg.Free;
  end;

  // Prevent duplicates
  if FileExists(NonSteamFile) then
  begin
    Lines := TStringList.Create;
    try
      Lines.LoadFromFile(NonSteamFile);
      for I := 0 to Lines.Count - 1 do
        if Trim(Lines[I]) = SelectedDir then
        begin
          ShowMessage(rsFolderAlreadyAdded);
          Exit;
        end;
    finally
      Lines.Free;
    end;
  end;

  // Append to list
  ForceDirectories(ExtractFilePath(NonSteamFile));
  Lines := TStringList.Create;
  try
    if FileExists(NonSteamFile) then
      Lines.LoadFromFile(NonSteamFile);
    Lines.Add(SelectedDir);
    Lines.SaveToFile(NonSteamFile);
  finally
    Lines.Free;
  end;

  Application.QueueAsyncCall(@RefreshGameCardsAsync, 0);
  end;
end;



procedure TGamesTabHelper.RemoveFolderMenuItemClick(Sender: TObject);
var
  FolderPath: string;
  NonSteamFile: string;
  Lines: TStringList;
  I: Integer;
begin
  with FForm do
  begin
  if not (Sender is TMenuItem) then Exit;
  // ShowRemoveFoldersMenu stores the folder in Hint; the caption is the
  // label the user reads and is not parsed back into a path.
  FolderPath := TMenuItem(Sender).Hint;
  if FolderPath = '' then Exit;

  // Ask user if they want to remove that folder
  if MessageDlg(rsRemoveFolderTitle,
                Format(rsRemoveFolderPrompt, [FolderPath]),
                mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    NonSteamFile := IncludeTrailingPathDelimiter(TConfigManager.GetGoverlayFolder) + 'nonsteam_folders.txt';
    Lines := TStringList.Create;
    try
      if FileExists(NonSteamFile) then
      begin
        Lines.LoadFromFile(NonSteamFile);
        for I := Lines.Count - 1 downto 0 do
        begin
          if Trim(Lines[I]) = FolderPath then
            Lines.Delete(I);
        end;
        Lines.SaveToFile(NonSteamFile);
      end;
    finally
      Lines.Free;
    end;

    // Refresh the game cards grid immediately!
    RefreshGameCards;
  end;
  end;
end;



procedure TGamesTabHelper.AddFolderMenuItemClick(Sender: TObject);
begin
  AddNonSteamFolderClick(Sender);
end;

procedure TGamesTabHelper.RefreshLibraryMenuItemClick(Sender: TObject);
begin
  RefreshGameCards;
end;

procedure TGamesTabHelper.ShowGamesPopupMenu;
var
  Pt: TPoint;
  NonSteamFile: string;
  Lines: TStringList;
  I, AddedCount: Integer;
  AddItem, RemoveMenu, SubItem, SepItem, RefreshItem: TMenuItem;
  FolderPath: string;
begin
  with FForm do
  begin
    if not Assigned(FGamesPopupMenu) then
      FGamesPopupMenu := TPopupMenu.Create(FForm)
    else
      FGamesPopupMenu.Items.Clear;

    // 1. Add game folder...
    AddItem := TMenuItem.Create(FGamesPopupMenu);
    AddItem.Caption := 'Add game folder...';
    AddItem.OnClick := @AddFolderMenuItemClick;
    FGamesPopupMenu.Items.Add(AddItem);

    // 2. Remove game folder ▸ (Sub-menu)
    RemoveMenu := TMenuItem.Create(FGamesPopupMenu);
    RemoveMenu.Caption := 'Remove game folder';
    FGamesPopupMenu.Items.Add(RemoveMenu);

    NonSteamFile := IncludeTrailingPathDelimiter(TConfigManager.GetGoverlayFolder) + 'nonsteam_folders.txt';
    Lines := TStringList.Create;
    AddedCount := 0;
    try
      if FileExists(NonSteamFile) then
      begin
        Lines.LoadFromFile(NonSteamFile);
        for I := 0 to Lines.Count - 1 do
        begin
          FolderPath := Trim(Lines[I]);
          if FolderPath = '' then Continue;

          SubItem := TMenuItem.Create(RemoveMenu);
          SubItem.Caption := FolderPath;
          SubItem.Hint := FolderPath;
          SubItem.OnClick := @RemoveFolderMenuItemClick;
          RemoveMenu.Add(SubItem);
          Inc(AddedCount);
        end;
      end;

      if AddedCount = 0 then
      begin
        SubItem := TMenuItem.Create(RemoveMenu);
        SubItem.Caption := '(No custom folders added)';
        SubItem.Enabled := False;
        RemoveMenu.Add(SubItem);
      end;
    finally
      Lines.Free;
    end;

    // 3. Separator
    SepItem := TMenuItem.Create(FGamesPopupMenu);
    SepItem.Caption := '-';
    FGamesPopupMenu.Items.Add(SepItem);

    // 4. Refresh game library
    RefreshItem := TMenuItem.Create(FGamesPopupMenu);
    RefreshItem.Caption := 'Refresh game library';
    RefreshItem.OnClick := @RefreshLibraryMenuItemClick;
    FGamesPopupMenu.Items.Add(RefreshItem);

    Pt := Mouse.CursorPos;
    if GetEnvironmentVariable('GOVERLAY_TEST_SANDBOX_DIR') = '' then
      FGamesPopupMenu.PopUp(Pt.X, Pt.Y);
  end;
end;

procedure TGamesTabHelper.ShowRemoveFoldersMenu(Sender: TObject; X, Y: Integer);
var
  Pt: TPoint;
  NonSteamFile: string;
  Lines: TStringList;
  I, AddedCount: Integer;
  SubItem: TMenuItem;
  FolderPath: string;
begin
  with FForm do
  begin
  if not Assigned(FRemoveFoldersMenu) then
    FRemoveFoldersMenu := TPopupMenu.Create(FForm)
  else
    FRemoveFoldersMenu.Items.Clear;

  NonSteamFile := IncludeTrailingPathDelimiter(TConfigManager.GetGoverlayFolder) + 'nonsteam_folders.txt';
  Lines := TStringList.Create;
  AddedCount := 0;
  try
    if FileExists(NonSteamFile) then
    begin
      Lines.LoadFromFile(NonSteamFile);
      for I := 0 to Lines.Count - 1 do
      begin
        FolderPath := Trim(Lines[I]);
        if FolderPath = '' then Continue;
        
        SubItem := TMenuItem.Create(nil);
        SubItem.Caption := 'Remove: ' + FolderPath;
        // The click handler removes this exact path. It reads it from here
        // rather than from the caption, which is display text.
        SubItem.Hint := FolderPath;
        SubItem.OnClick := @RemoveFolderMenuItemClick;
        FRemoveFoldersMenu.Items.Add(SubItem);
        Inc(AddedCount);
      end;
    end;

    // Check if there are any folders to remove
    if AddedCount = 0 then
    begin
      SubItem := TMenuItem.Create(nil);
      SubItem.Caption := '(No non-Steam folders added)';
      SubItem.Enabled := False;
      FRemoveFoldersMenu.Items.Add(SubItem);
    end;
  finally
    Lines.Free;
  end;

  Pt := TControl(Sender).ClientToScreen(Point(X, Y));
  if GetEnvironmentVariable('GOVERLAY_TEST_SANDBOX_DIR') = '' then
    FRemoveFoldersMenu.PopUp(Pt.X, Pt.Y);
  end;
end;



procedure TGamesTabHelper.GamesScrollBoxResize(Sender: TObject);
begin
  with FForm do
  begin
  if FInReflow then Exit;
  if Assigned(FTabAnimator) and FTabAnimator.Active then
  begin
    if Abs(FGamesScrollBox.Width - FGamesPanel.Width) <= 24 then
      Exit;
    FTabAnimator.CancelAndSnap;
  end;
  if FFilterAnimActive then
  begin
    if Abs(FGamesScrollBox.Width - FGamesPanel.Width) <= 24 then
      Exit;
    CancelFilterAnimation;
  end;
  if FGamesLoaded then
    ReflowGamesGrid;
  end;
end;



procedure TGamesTabHelper.GamesEmptySpaceClick(Sender: TObject);
begin
  with FForm do
  begin
  // Clicking empty space in the games grid
  if FActiveGameName <> '' then
  begin
    if Assigned(autoSaveTimer) then
      autoSaveTimer.Enabled := False;
    FActiveGameName := '';
    FActiveGameAppId := '';
    FActiveGamePath := '';
    MANGOHUDCFGFILE := GetGameConfigDir('') + 'MangoHud.conf';
    VKBASALTCFGFILE := IncludeTrailingPathDelimiter(GetVkBasaltConfigDir()) + 'vkBasalt.conf';
    VKSUMICFGFILE := IncludeTrailingPathDelimiter(GetVkSumiConfigDir()) + 'vkSumi.conf';
    UpdateGameContextLabel;
    HideGameThumb;
    LoadGameToggleStates;  // reset all tools to enabled, hide toggles
    LoadMangoHudConfig;
    FLaunchCommand := GetLaunchCommand;
    if Assigned(commandPaintBox) then
      commandPaintBox.Invalidate;
    UpdateGameProfileStatusUI;
  end;
  end;
end;


// Game name cleaning for better store search matches
// ============================================================================



procedure TGamesTabHelper.CoverThreadTerminated(Sender: TObject);
begin
  with FForm do
  begin
  if Sender = FCoverThread then
    FCoverThread := nil;
  if Sender = FNonSteamCoverThread then
    FNonSteamCoverThread := nil;
  end;
end;



procedure TGamesTabHelper.RefreshGameCards;
var
  i: Integer;
begin
  with FForm do
  begin
  CancelPendingGameLoads;
  FHasPreDiscoveredGames := False;
  SetLength(FPreDiscoveredGames, 0);
  // Stop any running cover download thread (don't WaitFor — blocks UI)
  if Assigned(FCoverThread) then
  begin
    FCoverThread.Terminate;
    FCoverThread := nil;
  end;
  // Stop non-Steam cover download thread (don't WaitFor — blocks UI)
  if Assigned(FNonSteamCoverThread) then
  begin
    FNonSteamCoverThread.Terminate;
    FNonSteamCoverThread := nil;
  end;
  // Kill hover animation — FHoveredCard will point to a destroyed panel after
  // we free the card list, so we must clear it first to prevent a dangling-ptr crash.
  if Assigned(FHoverTimer) then
    FHoverTimer.Enabled := False;
  FHoveredCard     := nil;
  FHoverBrightness := 0;
  FHoverDir        := 0;
  // Flush any pending Synchronize calls before freeing panels
  CheckSynchronize;
  // Free all card panels — they own their children (CardImage, CardLabel, badges)
  // so a single Free call cleans up each card and all its sub-controls.
  if Assigned(FCardPanels) then
  begin
    for i := 0 to FCardPanels.Count - 1 do
      TPanel(FCardPanels[i]).Free;
    FCardPanels.Clear;
  end;
  SetLength(FCardSources, 0);
  if Assigned(FCardNames) then
    FCardNames.Clear;
  UpdateLibraryHeaderAndFilters;
  // Free cached cover bitmaps
  if Assigned(FOrigCovers) then
  begin
    for i := 0 to FOrigCovers.Count - 1 do
      if FOrigCovers[i] <> nil then
        TLazIntfImage(FOrigCovers[i]).Free;
    FOrigCovers.Clear;
  end;
  // Rebuild the grid with up-to-date badge states
  LoadSteamGames;
  end;
end;

// ============================================================================
// Home tab
// ============================================================================



procedure TGamesTabHelper.RefreshGameCardsAsync(Data: PtrInt);
begin
  with FForm do
  begin
  RefreshGameCards;
  end;
end;


procedure TGamesTabHelper.ReflowGamesGrid;
var
  CardCount, CardsPerRow, TotalRows, i, CardX, CardY, RowMargin: Integer;
  Ctrl: TControl;
  WasHovered: TPanel;
begin
  with FForm do
  begin
  if not Assigned(FGamesScrollBox) or not Assigned(FGamesPanel) then
    Exit;

  CancelFilterAnimation;

  // Skip reflow while games tab is not visible — avoids N×SetBounds on every tab switch
  if not gamesTabSheet.TabVisible then
  begin
    DbgLog('  ReflowGamesGrid SKIPPED (tab not visible)');
    Exit;
  end;

  Inc(FReflowCount);
  DbgLog(Format('  ReflowGamesGrid BEGIN #%d scrollW=%d', [FReflowCount, FGamesScrollBox.Width]));

  CardsPerRow := Max(1, FGamesScrollBox.Width div (CARD_W + CARD_MARGIN));
  RowMargin := (FGamesScrollBox.Width - CardsPerRow * CARD_W) div (CardsPerRow + 1);
  if RowMargin < 4 then RowMargin := 4;
  CardCount   := 0;

  // Completely clear hover state before reflow — prevents ChangeBounds loops
  WasHovered := FHoveredCard;
  FHoveredCard := nil;
  FHoverBrightness := 0;
  FHoverDir := 0;
  if Assigned(FHoverTimer) then
    FHoverTimer.Enabled := False;

  // Prevent LCL alignment loops while manually repositioning every card
  FInReflow := True;
  FGamesPanel.DisableAlign;
  FGamesPanel.DisableAutoSizing;
  {$IFDEF LCLqt6}
  if FGamesPanel.HandleAllocated then
    QWidget_setUpdatesEnabled(TQtWidget(FGamesPanel.Handle).Widget, False);
  {$ENDIF}
  try
    LayoutLibraryHeroAndFilters(FGamesScrollBox.Width);

    if Assigned(FGlobalCardPanel) and FGlobalCardPanel.Visible then
    begin
      CardX := RowMargin;
      CardY := GetGridTopOffset + RowMargin;
      if (FGlobalCardPanel.Left <> CardX) or (FGlobalCardPanel.Top <> CardY) or
         (FGlobalCardPanel.Width <> CARD_W) or (FGlobalCardPanel.Height <> CARD_H) then
      begin
        FGlobalCardPanel.SetBounds(CardX, CardY, CARD_W, CARD_H);
        if Assigned(FGlobalCardImg) then
          FGlobalCardImg.SetBounds(0, 0, CARD_W, CARD_H);
      end;
      Inc(CardCount);
    end;

    for i := 0 to FCardPanels.Count - 1 do
    begin
      Ctrl := TControl(FCardPanels[i]);
      if not (Ctrl is TPanel) or (not Ctrl.Visible) then
        Continue;
      CardX := RowMargin + (CardCount mod CardsPerRow) * (CARD_W + RowMargin);
      CardY := GetGridTopOffset + RowMargin + (CardCount div CardsPerRow) * (CARD_H + RowMargin);
      // Only SetBounds if position actually changed (reduces LCL churn)
      if (Ctrl.Left <> CardX) or (Ctrl.Top <> CardY) or
         (Ctrl.Width <> CARD_W) or (Ctrl.Height <> CARD_H) then
      begin
        Ctrl.SetBounds(CardX, CardY, CARD_W, CARD_H);
        if (TPanel(Ctrl).ControlCount > 0) and (TPanel(Ctrl).Controls[0] is TImage) then
          TImage(TPanel(Ctrl).Controls[0]).SetBounds(0, 0, CARD_W, CARD_H);
      end;
      Inc(CardCount);
    end;

    FGamesPanel.Width := FGamesScrollBox.Width;
    if CardCount > 0 then
    begin
      TotalRows := (CardCount + CardsPerRow - 1) div CardsPerRow;
      FGamesPanel.Height := Max(FGamesScrollBox.ClientHeight,
        GetGridTopOffset + RowMargin + TotalRows * (CARD_H + RowMargin));
    end
    else
      FGamesPanel.Height := Max(FGamesScrollBox.ClientHeight, GetGridTopOffset + 120);
  finally
    FInReflow := False;
    {$IFDEF LCLqt6}
    if FGamesPanel.HandleAllocated then
      QWidget_setUpdatesEnabled(TQtWidget(FGamesPanel.Handle).Widget, True);
    {$ENDIF}
    FGamesPanel.EnableAutoSizing;
    FGamesPanel.EnableAlign;
    DbgLog(Format('  ReflowGamesGrid END   #%d', [FReflowCount]));
  end;

  end;
end;



procedure TGamesTabHelper.DrawCardRibbon(Bmp: TBitmap; BadgeMask: Integer);
const
  // Nerd Font glyphs — same as nav rail (rendered via 'Noto Sans' on this system)
  GLYPHS: array[0..3] of string = ('󱁥', '󰏘', '󰋮', '⚙');
  ICN_SZ  = 16;  // icon cell size
  ICN_GAP = 6;   // vertical gap between icons
  PAD_R   = 6;   // right margin from card edge
  PAD_T   = 5;   // top margin from card edge
  FONT_SZ = 13;  // glyph font size
var
  BC: TCanvas;
  BitIdx, Slot, IcoX, IcoY, DX, DY: Integer;
  G: string;
begin
  with FForm do
  begin
  BC := Bmp.Canvas;
  BC.Font.Name  := 'Noto Sans';
  BC.Font.Size  := FONT_SZ;
  BC.Font.Style := [];
  BC.Brush.Style := bsClear;

  IcoX := CARD_W - ICN_SZ - PAD_R;

  Slot := 0;
  for BitIdx := 0 to 3 do
  begin
    if (BadgeMask and (1 shl BitIdx)) = 0 then Continue;
    G    := GLYPHS[BitIdx];
    IcoY := PAD_T + Slot * (ICN_SZ + ICN_GAP);

    // Drop shadow (+2 offset, black)
    BC.Font.Color := clBlack;
    BC.TextOut(IcoX + 2, IcoY + 2, G);

    // 1px black outline — 8 directions
    for DX := -1 to 1 do
      for DY := -1 to 1 do
        if (DX <> 0) or (DY <> 0) then
          BC.TextOut(IcoX + DX, IcoY + DY, G);

    // White icon on top
    BC.Font.Color := clWhite;
    BC.TextOut(IcoX, IcoY, G);

    Inc(Slot);
  end;
  end;
end;

procedure TGamesTabHelper.UpdateGameCardBadge(const AGameName: string);
var
  i, j, k, p: Integer;
  Panel, TargetPanel: TPanel;
  FirstLine, CardGameName: string;
  GameCfgDir, IconPath: string;
  HasMango, HasVkBasalt, HasOptiScaler, HasTweaks: Boolean;
  BadgeCount: Integer;
  TweakLines: TStringList;
  BdgHint, BaseHint, NewHint: string;
  Ctrl: TControl;
  BdgImg, CardImage: TImage;
  BdgLbl: TLabel;
begin
  if (AGameName = '') or not Assigned(FForm) or not Assigned(FForm.FCardPanels) then
    Exit;

  InvalidateModMarkerCache;

  with FForm do
  begin
    for i := 0 to FCardPanels.Count - 1 do
    begin
      Panel := TPanel(FCardPanels[i]);
      if not Assigned(Panel) then Continue;

      FirstLine := Panel.Hint;
      p := Pos(#10, FirstLine);
      if p > 0 then FirstLine := Copy(FirstLine, 1, p - 1);
      p := Pos(#13, FirstLine);
      if p > 0 then FirstLine := Copy(FirstLine, 1, p - 1);
      FirstLine := Trim(FirstLine);

      if (Length(FirstLine) > 0) and (FirstLine[1] = '(') then
      begin
        p := Pos(') ', FirstLine);
        if p > 0 then
          CardGameName := Copy(FirstLine, p + 2, Length(FirstLine))
        else
          CardGameName := FirstLine;
      end
      else
        CardGameName := FirstLine;

      if SameText(CardGameName, AGameName) then
      begin
        TargetPanel := Panel;

        // Query game config directory
        GameCfgDir := GetGameConfigDir(AGameName);
        HasMango := FileExists(GameCfgDir + 'MangoHud.conf');
        HasVkBasalt := FileExists(GameCfgDir + 'vkBasalt.conf') or FileExists(GameCfgDir + 'vkSumi.conf');
        HasOptiScaler := FileExists(GameCfgDir + 'OptiScaler.ini');
        HasTweaks := False;
        if FileExists(GameCfgDir + 'bgmod.conf') then
        begin
          TweakLines := TStringList.Create;
          try
            TweakLines.LoadFromFile(GameCfgDir + 'bgmod.conf');
            for k := 0 to TweakLines.Count - 1 do
              if Pos('GOVERLAY_TWEAKS=1', StringReplace(TweakLines[k], ' ', '', [rfReplaceAll])) > 0 then
              begin
                HasTweaks := True;
                Break;
              end;
          finally
            TweakLines.Free;
          end;
        end;

        BadgeCount := 0;
        if HasMango      then Inc(BadgeCount, 1);
        if HasVkBasalt   then Inc(BadgeCount, 2);
        if HasOptiScaler then Inc(BadgeCount, 4);
        if HasTweaks     then Inc(BadgeCount, 8);

        // Locate child controls
        BdgImg := nil;
        CardImage := nil;
        BdgLbl := nil;
        for j := 0 to TargetPanel.ControlCount - 1 do
        begin
          Ctrl := TargetPanel.Controls[j];
          if (Ctrl is TImage) and (Ctrl.Tag = 2) then
            BdgImg := TImage(Ctrl)
          else if (Ctrl is TImage) and (Ctrl.Tag = 9995) then
            CardImage := TImage(Ctrl)
          else if (Ctrl is TLabel) and (Ctrl.Tag = 9991) then
            BdgLbl := TLabel(Ctrl);
        end;

        // Strip existing badge hint if present
        p := Pos('Enabled Goverlay Tools:', TargetPanel.Hint);
        if p > 0 then
          BaseHint := TrimRight(Copy(TargetPanel.Hint, 1, p - 1))
        else
          BaseHint := TargetPanel.Hint;

        if BadgeCount > 0 then
        begin
          if IsGameProfileExplicitlyDisabled(GameCfgDir) then
            BadgeCount := 0;
        end;

        if BadgeCount > 0 then
        begin
          BdgHint := 'Enabled Goverlay Tools:';
          if HasMango then BdgHint := BdgHint + LineEnding + '• MangoHud: Enabled';
          if HasVkBasalt then BdgHint := BdgHint + LineEnding + '• vkBasalt: Enabled';
          if HasOptiScaler then BdgHint := BdgHint + LineEnding + '• OptiScaler: Enabled';
          if HasTweaks then BdgHint := BdgHint + LineEnding + '• Tweaks: Enabled';
          NewHint := BaseHint + LineEnding + LineEnding + BdgHint;

          if not Assigned(BdgImg) then
          begin
            BdgImg := TImage.Create(TargetPanel);
            BdgImg.Tag := 2;  // GOverlay badge — remove on uninstall / zero tools
            BdgImg.Parent      := TargetPanel;
            BdgImg.AutoSize    := False;
            BdgImg.SetBounds(CARD_W - 28, 6, 22, 22);
            BdgImg.BorderSpacing.Right := 6;
            BdgImg.BorderSpacing.Top   := 6;
            BdgImg.AnchorSide[akRight].Control := TargetPanel;
            BdgImg.AnchorSide[akRight].Side    := asrBottom;
            BdgImg.AnchorSide[akTop].Control   := TargetPanel;
            BdgImg.AnchorSide[akTop].Side      := asrTop;
            BdgImg.Anchors                     := [akTop, akRight];
            BdgImg.Stretch     := True;
            BdgImg.Proportional := True;
            BdgImg.Center      := True;
            BdgImg.Transparent := True;
            BdgImg.AntialiasingMode := amOn;

            IconPath := GetAppBaseDir + 'assets/icons/goverlay.png';
            if not FileExists(IconPath) then
              IconPath := GetAppBaseDir + 'data/icons/128x128/goverlay.png';
            if not FileExists(IconPath) then
              IconPath := GetIconFile();

            if FileExists(IconPath) then
              try BdgImg.Picture.LoadFromFile(IconPath); except on E: Exception do WriteLn(StdErr, '[GOverlayBadge] Load error: ', E.Message); end;

            BdgImg.OnMouseEnter := @GameCardMouseEnter;
            BdgImg.OnMouseLeave := @GameCardMouseLeave;
            BdgImg.OnClick      := @GameCardClick;
            BdgImg.OnMouseUp    := @GameCardMouseUp;
          end
          else
          begin
            if (BdgImg.Picture.Graphic = nil) or (BdgImg.Picture.Graphic.Width = 0) then
            begin
              IconPath := GetAppBaseDir + 'assets/icons/goverlay.png';
              if not FileExists(IconPath) then
                IconPath := GetAppBaseDir + 'data/icons/128x128/goverlay.png';
              if not FileExists(IconPath) then
                IconPath := GetIconFile();
              if FileExists(IconPath) then
                try BdgImg.Picture.LoadFromFile(IconPath); except on E: Exception do WriteLn(StdErr, '[GOverlayBadge] Load error: ', E.Message); end;
            end;
          end;

          BdgImg.Hint := NewHint;
          BdgImg.ShowHint := True;
          BdgImg.BringToFront;
          BdgImg.Visible := True;
        end
        else
        begin
          NewHint := BaseHint;
          for j := TargetPanel.ControlCount - 1 downto 0 do
          begin
            Ctrl := TargetPanel.Controls[j];
            if (Ctrl is TImage) and (Ctrl.Tag = 2) then
              Ctrl.Free;
          end;
        end;

        TargetPanel.Tag := BadgeCount;
        TargetPanel.Hint := NewHint;
        TargetPanel.ShowHint := True;
        if Assigned(CardImage) then
        begin
          CardImage.Hint := NewHint;
          CardImage.ShowHint := True;
        end;
        if Assigned(BdgLbl) then
        begin
          BdgLbl.Hint := NewHint;
          BdgLbl.ShowHint := True;
        end;
      end;
    end;
    UpdateLibraryHeaderAndFilters;
    if FActiveFilter = glfCustomized then
      ApplyLibraryFilter;
  end;
end;

end.
