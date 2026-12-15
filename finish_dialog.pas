unit finish_dialog;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, ExtCtrls, StdCtrls,
  Buttons, ImgList, LCLIntf, LCLType, Clipbrd, Math, StrUtils;

type

  TFinishPlatform = (fpSteam, fpHeroic, fpLutris, fpBottles);

  { TFinishDialogForm }
  TFinishDialogForm = class(TForm)
  private
    FLaunchCommand:   string;
    FGameTitle:       string;
    FAnimTimer:       TTimer;
    FAnimTick:        Integer;
    FCopiedTick:      Integer;

    // Header & Custom Chrome
    FHeaderPanel:     TPanel;
    FTitleLabel:      TLabel;
    FSubtitleLabel:   TLabel;
    FCloseIconLbl:    TLabel;
    FDragging:        Boolean;
    FDragStart:       TPoint;

    // Platform switcher
    FPlatformImages:  TImageList;
    FSteamBtn:        TSpeedButton;
    FHeroicBtn:       TSpeedButton;
    FLutrisBtn:       TSpeedButton;
    FBottlesBtn:      TSpeedButton;

    // Animation area
    FAnimBox:         TPaintBox;

    // Command area
    FCmdPanel:        TPanel;
    FCmdLabel:        TLabel;
    FCmdPromptLbl:    TLabel;
    FCmdTextLbl:      TLabel;
    FCopyBtn:         TSpeedButton;

    // Section divider panels (for custom paint)
    FDivider1:        TPaintBox;

    procedure BuildUI;
    procedure FormPaint(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure HeaderMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure HeaderMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure HeaderMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure CloseIconMouseEnter(Sender: TObject);
    procedure CloseIconMouseLeave(Sender: TObject);
    procedure CmdPanelPaint(Sender: TObject);
    procedure AnimTimerTick(Sender: TObject);
    procedure AnimBoxPaint(Sender: TObject);
    procedure CopyBtnClick(Sender: TObject);
    procedure CloseBtnClick(Sender: TObject);
    procedure PaintDivider(Sender: TObject);
    procedure UpdateForPlatform;
    procedure ResetCopyBtn;
  public
    FStepsLabel:      TLabel;
    FPlatform:        TFinishPlatform;
    constructor Create(AOwner: TComponent; const ALaunchCommand: string; const AGameTitle: string = ''; AIsNonSteam: Boolean = False); reintroduce;
    destructor Destroy; override;
    function  BuildHeroicCommand: string;
    function  BuildLutrisCommand: string;
    function  BuildBottlesCommand: string;
    procedure PaintAnimSteam(ACanvas: TCanvas; AW, AH: Integer);
    procedure PaintAnimHeroic(ACanvas: TCanvas; AW, AH: Integer);
    procedure PaintAnimLutris(ACanvas: TCanvas; AW, AH: Integer);
    procedure PaintAnimBottles(ACanvas: TCanvas; AW, AH: Integer);
    procedure SteamBtnClick(Sender: TObject);
    procedure HeroicBtnClick(Sender: TObject);
    procedure LutrisBtnClick(Sender: TObject);
    procedure BottlesBtnClick(Sender: TObject);
    property SteamBtn:       TSpeedButton read FSteamBtn;
    property HeroicBtn:      TSpeedButton read FHeroicBtn;
    property LutrisBtn:      TSpeedButton read FLutrisBtn;
    property BottlesBtn:     TSpeedButton read FBottlesBtn;
    property PlatformImages: TImageList   read FPlatformImages;
  end;

procedure ShowFinishDialog(AOwner: TComponent; const ALaunchCommand: string; const AGameTitle: string = ''; AIsNonSteam: Boolean = False);

implementation

// ---------------------------------------------------------------------------
// Theme colours (match GOverlay dark palette)
// ---------------------------------------------------------------------------
const
  CLR_BG       = $221A16;   // #161822
  CLR_SURFACE  = $2E2620;   // #20262E
  CLR_BORDER   = $4A3E32;   // #323E4A
  CLR_ACCENT   = $F0BE30;   // #30BEF0 — cyan accent
  CLR_ACCENT2  = $5AC824;   // #24C85A — green (Heroic)
  CLR_TEXT     = $D4CDC7;   // #C7CDD4
  CLR_MUTED    = $7A726A;   // #6A727A
  CLR_BTN_BG   = $3D332A;   // #2A333D
  CLR_BTN_HV   = $503F30;   // #303F50

// ---------------------------------------------------------------------------
function FindAssetIcon(const AFileName: string): string;
var
  AppDir, BaseDir: string;
begin
  Result := '';
  AppDir := GetEnvironmentVariable('APPDIR');
  if AppDir <> '' then
  begin
    Result := IncludeTrailingPathDelimiter(AppDir) + 'bin/assets/icons/' + AFileName;
    if FileExists(Result) then Exit;
  end;
  BaseDir := ExtractFilePath(ParamStr(0));
  Result := BaseDir + 'assets/icons/' + AFileName;
  if FileExists(Result) then Exit;
  Result := ExtractFilePath(ExtractFileDir(ParamStr(0))) + 'share/goverlay/assets/icons/' + AFileName;
  if FileExists(Result) then Exit;
  Result := 'assets/icons/' + AFileName;
  if FileExists(Result) then Exit;
  Result := '';
end;

procedure LoadPlatformIcon(ABtn: TSpeedButton; const AFileName: string; AImageList: TImageList = nil);
var
  P: string;
  Png: TPortableNetworkGraphic;
  Idx: Integer;
begin
  P := FindAssetIcon(AFileName);
  if (P <> '') and FileExists(P) then
  begin
    Png := TPortableNetworkGraphic.Create;
    try
      Png.LoadFromFile(P);
      if Assigned(AImageList) then
      begin
        Idx := AImageList.AddMultipleResolutions([TRasterImage(Png)]);
        ABtn.Images     := AImageList;
        ABtn.ImageIndex := Idx;
        ABtn.ImageWidth := 20;
      end
      else
        ABtn.Glyph.Assign(Png);
      ABtn.Layout  := blGlyphLeft;
      ABtn.Spacing := 8;
      ABtn.Margin  := -1;
    finally
      Png.Free;
    end;
  end;
end;

// ---------------------------------------------------------------------------
// ShowFinishDialog helper
// ---------------------------------------------------------------------------

procedure ShowFinishDialog(AOwner: TComponent; const ALaunchCommand: string; const AGameTitle: string = ''; AIsNonSteam: Boolean = False);
var
  Dlg: TFinishDialogForm;
begin
  Dlg := TFinishDialogForm.Create(AOwner, ALaunchCommand, AGameTitle, AIsNonSteam);
  try
    Dlg.ShowModal;
  finally
    Dlg.Free;
  end;
end;

// ---------------------------------------------------------------------------
// Constructor / Destructor
// ---------------------------------------------------------------------------

constructor TFinishDialogForm.Create(AOwner: TComponent; const ALaunchCommand: string; const AGameTitle: string = ''; AIsNonSteam: Boolean = False);
begin
  inherited CreateNew(AOwner);
  FLaunchCommand := ALaunchCommand;
  FGameTitle     := AGameTitle;
  if AIsNonSteam then
    FPlatform    := fpHeroic
  else
    FPlatform    := fpSteam;
  FAnimTick      := 0;
  FCopiedTick    := 0;
  FDragging      := False;
  BuildUI;
end;

destructor TFinishDialogForm.Destroy;
begin
  if Assigned(FAnimTimer) then
    FAnimTimer.Enabled := False;
  inherited;
end;

// ---------------------------------------------------------------------------
// BuildUI
// ---------------------------------------------------------------------------

procedure TFinishDialogForm.BuildUI;
const
  DLG_W  = 680;
  DLG_H  = 478;
  PAD    = 18;
  BTN_H  = 34;
var
  Y: Integer;
begin
  // --- Form base style ---
  Caption      := 'Apply Configuration';
  BorderStyle  := bsNone;
  BorderIcons  := [];
  Width        := DLG_W;
  Height       := DLG_H;
  Color        := RGBToColor(22, 26, 40);
  Position     := poMainFormCenter;
  KeyPreview   := True;
  OnKeyDown    := @FormKeyDown;
  OnPaint      := @FormPaint;
  OnMouseDown  := @HeaderMouseDown;
  OnMouseMove  := @HeaderMouseMove;
  OnMouseUp    := @HeaderMouseUp;

  // --- Header Panel ---
  FHeaderPanel             := TPanel.Create(Self);
  FHeaderPanel.Parent      := Self;
  FHeaderPanel.SetBounds(0, 0, DLG_W, 58);
  FHeaderPanel.BevelOuter  := bvNone;
  FHeaderPanel.BevelInner  := bvNone;
  FHeaderPanel.Color       := Color;
  FHeaderPanel.OnMouseDown := @HeaderMouseDown;
  FHeaderPanel.OnMouseMove := @HeaderMouseMove;
  FHeaderPanel.OnMouseUp   := @HeaderMouseUp;

  // Title
  FTitleLabel              := TLabel.Create(Self);
  FTitleLabel.Parent       := FHeaderPanel;
  FTitleLabel.Caption      := 'Apply Configuration';
  FTitleLabel.Font.Name    := 'Noto Sans';
  FTitleLabel.Font.Size    := 13;
  FTitleLabel.Font.Style   := [fsBold];
  FTitleLabel.Font.Color   := clWhite;
  FTitleLabel.Left         := PAD;
  FTitleLabel.Top          := 14;
  FTitleLabel.AutoSize     := True;
  FTitleLabel.OnMouseDown  := @HeaderMouseDown;
  FTitleLabel.OnMouseMove  := @HeaderMouseMove;
  FTitleLabel.OnMouseUp    := @HeaderMouseUp;

  // Subtitle
  FSubtitleLabel             := TLabel.Create(Self);
  FSubtitleLabel.Parent      := FHeaderPanel;
  FSubtitleLabel.Caption     := 'Apply the generated launch command to your game launcher';
  FSubtitleLabel.Font.Name   := 'Noto Sans';
  FSubtitleLabel.Font.Size   := 9;
  FSubtitleLabel.Font.Color  := RGBToColor(140, 150, 168);
  FSubtitleLabel.Left        := PAD;
  FSubtitleLabel.Top         := 36;
  FSubtitleLabel.AutoSize    := True;
  FSubtitleLabel.OnMouseDown := @HeaderMouseDown;
  FSubtitleLabel.OnMouseMove := @HeaderMouseMove;
  FSubtitleLabel.OnMouseUp   := @HeaderMouseUp;

  // Top-Right Close "✕" button
  FCloseIconLbl              := TLabel.Create(Self);
  FCloseIconLbl.Parent       := FHeaderPanel;
  FCloseIconLbl.SetBounds(DLG_W - 38, 14, 24, 24);
  FCloseIconLbl.Font.Name    := 'Noto Sans';
  FCloseIconLbl.Font.Size    := 12;
  FCloseIconLbl.Font.Style   := [fsBold];
  FCloseIconLbl.Font.Color   := RGBToColor(160, 170, 190);
  FCloseIconLbl.Caption      := '✕';
  FCloseIconLbl.Alignment    := taCenter;
  FCloseIconLbl.Cursor       := crHandPoint;
  FCloseIconLbl.OnClick      := @CloseBtnClick;
  FCloseIconLbl.OnMouseEnter := @CloseIconMouseEnter;
  FCloseIconLbl.OnMouseLeave := @CloseIconMouseLeave;

  Y := 68;

  // --- Platform switcher ---
  FPlatformImages := TImageList.Create(Self);
  FPlatformImages.Width  := 20;
  FPlatformImages.Height := 20;

  FSteamBtn             := TSpeedButton.Create(Self);
  FSteamBtn.Parent      := Self;
  FSteamBtn.Caption     := 'Steam';
  FSteamBtn.Font.Name   := 'Noto Sans';
  FSteamBtn.Font.Size   := 10;
  FSteamBtn.Font.Style  := [fsBold];
  FSteamBtn.Font.Color  := clWhite;
  FSteamBtn.Left        := PAD;
  FSteamBtn.Top         := Y;
  FSteamBtn.Width       := 110;
  FSteamBtn.Height      := BTN_H;
  FSteamBtn.Flat        := True;
  FSteamBtn.GroupIndex  := 1;
  FSteamBtn.Down        := True;
  FSteamBtn.OnClick     := @SteamBtnClick;
  LoadPlatformIcon(FSteamBtn, 'steam-gray.png', FPlatformImages);

  FHeroicBtn            := TSpeedButton.Create(Self);
  FHeroicBtn.Parent     := Self;
  FHeroicBtn.Caption    := 'Heroic';
  FHeroicBtn.Font.Name  := 'Noto Sans';
  FHeroicBtn.Font.Size  := 10;
  FHeroicBtn.Font.Style := [fsBold];
  FHeroicBtn.Font.Color := RGBToColor(107, 114, 128);
  FHeroicBtn.Left       := PAD + 116;
  FHeroicBtn.Top        := Y;
  FHeroicBtn.Width      := 110;
  FHeroicBtn.Height     := BTN_H;
  FHeroicBtn.Flat       := True;
  FHeroicBtn.GroupIndex := 1;
  FHeroicBtn.Down       := False;
  FHeroicBtn.OnClick    := @HeroicBtnClick;
  LoadPlatformIcon(FHeroicBtn, 'heroic-gray.png', FPlatformImages);

  FLutrisBtn            := TSpeedButton.Create(Self);
  FLutrisBtn.Parent     := Self;
  FLutrisBtn.Caption    := 'Lutris';
  FLutrisBtn.Font.Name  := 'Noto Sans';
  FLutrisBtn.Font.Size  := 10;
  FLutrisBtn.Font.Style := [fsBold];
  FLutrisBtn.Font.Color := RGBToColor(107, 114, 128);
  FLutrisBtn.Left       := PAD + 232;
  FLutrisBtn.Top        := Y;
  FLutrisBtn.Width      := 110;
  FLutrisBtn.Height     := BTN_H;
  FLutrisBtn.Flat       := True;
  FLutrisBtn.GroupIndex := 1;
  FLutrisBtn.Down       := False;
  FLutrisBtn.OnClick    := @LutrisBtnClick;
  LoadPlatformIcon(FLutrisBtn, 'lutris-gray.png', FPlatformImages);

  FBottlesBtn            := TSpeedButton.Create(Self);
  FBottlesBtn.Parent     := Self;
  FBottlesBtn.Caption    := 'Bottles';
  FBottlesBtn.Font.Name  := 'Noto Sans';
  FBottlesBtn.Font.Size  := 10;
  FBottlesBtn.Font.Style := [fsBold];
  FBottlesBtn.Font.Color := RGBToColor(107, 114, 128);
  FBottlesBtn.Left       := PAD + 348;
  FBottlesBtn.Top        := Y;
  FBottlesBtn.Width      := 110;
  FBottlesBtn.Height     := BTN_H;
  FBottlesBtn.Flat       := True;
  FBottlesBtn.GroupIndex := 1;
  FBottlesBtn.Down       := False;
  FBottlesBtn.OnClick    := @BottlesBtnClick;
  LoadPlatformIcon(FBottlesBtn, 'bottles-gray.png', FPlatformImages);

  Inc(Y, BTN_H + 12);

  // --- Animation box ---
  FAnimBox           := TPaintBox.Create(Self);
  FAnimBox.Parent    := Self;
  FAnimBox.Left      := PAD;
  FAnimBox.Top       := Y;
  FAnimBox.Width     := DLG_W - PAD * 2;
  FAnimBox.Height    := 175;
  FAnimBox.OnPaint   := @AnimBoxPaint;

  Inc(Y, 175 + 12);

  // --- Section divider ---
  FDivider1          := TPaintBox.Create(Self);
  FDivider1.Parent   := Self;
  FDivider1.Left     := PAD;
  FDivider1.Top      := Y;
  FDivider1.Width    := DLG_W - PAD * 2;
  FDivider1.Height   := 1;
  FDivider1.OnPaint  := @PaintDivider;

  Inc(Y, 8);

  // --- Launch command label ---
  FCmdLabel            := TLabel.Create(Self);
  FCmdLabel.Parent     := Self;
  FCmdLabel.Caption    := 'Launch command:';
  FCmdLabel.Font.Name  := 'Noto Sans';
  FCmdLabel.Font.Size  := 9;
  FCmdLabel.Font.Color := RGBToColor(156, 163, 175);
  FCmdLabel.Left       := PAD;
  FCmdLabel.Top        := Y;
  FCmdLabel.AutoSize   := True;

  Inc(Y, 18);

  // --- High-Contrast Terminal Command panel ---
  FCmdPanel              := TPanel.Create(Self);
  FCmdPanel.Parent       := Self;
  FCmdPanel.Left         := PAD;
  FCmdPanel.Top          := Y;
  FCmdPanel.Width        := DLG_W - PAD * 2;
  FCmdPanel.Height       := 44;
  FCmdPanel.Color        := RGBToColor(12, 16, 26);
  FCmdPanel.BevelOuter   := bvNone;
  FCmdPanel.BevelInner   := bvNone;
  FCmdPanel.OnPaint      := @CmdPanelPaint;

  // Terminal prompt symbol
  FCmdPromptLbl           := TLabel.Create(Self);
  FCmdPromptLbl.Parent    := FCmdPanel;
  FCmdPromptLbl.Caption   := '❯_';
  FCmdPromptLbl.Font.Name := 'DejaVu Sans Mono';
  FCmdPromptLbl.Font.Size := 10;
  FCmdPromptLbl.Font.Style:= [fsBold];
  FCmdPromptLbl.Font.Color:= RGBToColor(48, 190, 240);
  FCmdPromptLbl.Left      := 10;
  FCmdPromptLbl.Top       := 0;
  FCmdPromptLbl.Width     := 24;
  FCmdPromptLbl.Height    := FCmdPanel.Height;
  FCmdPromptLbl.Layout    := tlCenter;
  FCmdPromptLbl.AutoSize  := False;

  // Command text inside panel
  FCmdTextLbl           := TLabel.Create(Self);
  FCmdTextLbl.Parent    := FCmdPanel;
  FCmdTextLbl.Name      := 'CmdTextLbl';
  FCmdTextLbl.Font.Name := 'DejaVu Sans Mono';
  FCmdTextLbl.Font.Size := 9;
  FCmdTextLbl.Font.Color:= RGBToColor(230, 242, 255);
  FCmdTextLbl.Left      := 34;
  FCmdTextLbl.Top       := 0;
  FCmdTextLbl.Width     := FCmdPanel.Width - 34 - 92;
  FCmdTextLbl.Height    := FCmdPanel.Height;
  FCmdTextLbl.Caption   := FLaunchCommand;
  FCmdTextLbl.Layout    := tlCenter;
  FCmdTextLbl.AutoSize  := False;
  FCmdTextLbl.WordWrap  := False;

  // Copy button
  FCopyBtn            := TSpeedButton.Create(Self);
  FCopyBtn.Parent     := FCmdPanel;
  FCopyBtn.Caption    := '  Copy';
  FCopyBtn.Font.Name  := 'Noto Sans';
  FCopyBtn.Font.Size  := 9;
  FCopyBtn.Font.Style := [fsBold];
  FCopyBtn.Font.Color := clWhite;
  FCopyBtn.Left       := FCmdPanel.Width - 88;
  FCopyBtn.Top        := 7;
  FCopyBtn.Width      := 80;
  FCopyBtn.Height     := 30;
  FCopyBtn.Flat       := True;
  FCopyBtn.Cursor     := crHandPoint;
  FCopyBtn.OnClick    := @CopyBtnClick;

  Inc(Y, 44 + 12);

  // --- Steps label ---
  FStepsLabel            := TLabel.Create(Self);
  FStepsLabel.Parent     := Self;
  FStepsLabel.Font.Name  := 'Noto Sans';
  FStepsLabel.Font.Size  := 9;
  FStepsLabel.Font.Color := RGBToColor(156, 163, 175);
  FStepsLabel.Left       := PAD;
  FStepsLabel.Top        := Y;
  FStepsLabel.Width      := DLG_W - PAD * 2;
  FStepsLabel.AutoSize   := False;
  FStepsLabel.WordWrap   := True;
  FStepsLabel.Height     := 64;

  // --- Animation timer ---
  FAnimTimer          := TTimer.Create(Self);
  FAnimTimer.Interval := 33;   // ~30 fps
  FAnimTimer.OnTimer  := @AnimTimerTick;
  FAnimTimer.Enabled  := True;

  // Apply initial text
  UpdateForPlatform;
end;

// ---------------------------------------------------------------------------
// Painting, Dragging and Keyboard Events
// ---------------------------------------------------------------------------

procedure TFinishDialogForm.FormPaint(Sender: TObject);
begin
  Canvas.Brush.Style := bsClear;
  Canvas.Pen.Color := RGBToColor(45, 55, 80);
  Canvas.Pen.Width := 2;
  Canvas.Rectangle(0, 0, Width, Height);
end;

procedure TFinishDialogForm.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
  begin
    FAnimTimer.Enabled := False;
    ModalResult := mrCancel;
  end;
end;

procedure TFinishDialogForm.HeaderMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
  begin
    FDragging := True;
    FDragStart := Mouse.CursorPos;
  end;
end;

procedure TFinishDialogForm.HeaderMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  CurPos: TPoint;
begin
  if FDragging then
  begin
    CurPos := Mouse.CursorPos;
    Left := Left + (CurPos.X - FDragStart.X);
    Top := Top + (CurPos.Y - FDragStart.Y);
    FDragStart := CurPos;
  end;
end;

procedure TFinishDialogForm.HeaderMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
    FDragging := False;
end;

procedure TFinishDialogForm.CloseIconMouseEnter(Sender: TObject);
begin
  FCloseIconLbl.Font.Color := clWhite;
end;

procedure TFinishDialogForm.CloseIconMouseLeave(Sender: TObject);
begin
  FCloseIconLbl.Font.Color := RGBToColor(160, 170, 190);
end;

procedure TFinishDialogForm.CmdPanelPaint(Sender: TObject);
var
  BorderClr: TColor;
begin
  FCmdPanel.Canvas.Brush.Color := RGBToColor(12, 16, 26);
  FCmdPanel.Canvas.Brush.Style := bsSolid;
  BorderClr := RGBToColor(80, 80, 80);
  case FPlatform of
    fpSteam:   BorderClr := RGBToColor(48, 140, 220);
    fpHeroic:  BorderClr := RGBToColor(35, 180, 160);
    fpLutris:  BorderClr := RGBToColor(250, 124, 20);
    fpBottles: BorderClr := RGBToColor(43, 138, 157);
  end;

  FCmdPanel.Canvas.Pen.Color := BorderClr;
  FCmdPanel.Canvas.Pen.Width := 1;
  FCmdPanel.Canvas.RoundRect(0, 0, FCmdPanel.Width, FCmdPanel.Height, 6, 6);
end;

// ---------------------------------------------------------------------------
// Platform helpers
// ---------------------------------------------------------------------------

function TFinishDialogForm.BuildHeroicCommand: string;
var
  S: string;
begin
  S := Trim(FLaunchCommand);
  // Heroic "Wrapper" field expects the executable path without %command% suffix
  if EndsText('%command%', S) then
    S := Trim(Copy(S, 1, Length(S) - Length('%command%')));
  if EndsText('%COMMAND%', S) then
    S := Trim(Copy(S, 1, Length(S) - Length('%COMMAND%')));

  // Remove quotes since Heroic treats the wrapper field as a pure binary path
  S := StringReplace(S, '"', '', [rfReplaceAll]);
  S := StringReplace(S, '''', '', [rfReplaceAll]);

  Result := Trim(S);
end;

function TFinishDialogForm.BuildLutrisCommand: string;
var
  S, WrapperPath, Suffix: string;
  BgmodIdx: Integer;
begin
  S := Trim(FLaunchCommand);
  // Lutris "Command prefix" field expects the command line without %command% suffix.
  // Quoting is preserved or applied so paths with spaces survive Lutris's shlex argument parser.
  if EndsText('%command%', S) then
    S := Trim(Copy(S, 1, Length(S) - Length('%command%')));
  if EndsText('%COMMAND%', S) then
    S := Trim(Copy(S, 1, Length(S) - Length('%COMMAND%')));

  // If the command is unquoted and contains a bgmod path with spaces, quote the wrapper path
  BgmodIdx := RPos('bgmod', S);
  if (BgmodIdx > 0) and (not StartsStr('"', S)) then
  begin
    WrapperPath := Copy(S, 1, BgmodIdx + Length('bgmod') - 1);
    Suffix := Copy(S, BgmodIdx + Length('bgmod'), MaxInt);
    if Pos(' ', WrapperPath) > 0 then
      S := '"' + WrapperPath + '"' + Suffix;
  end;

  Result := Trim(S);
end;

function TFinishDialogForm.BuildBottlesCommand: string;
var
  S, WrapperPath, Suffix: string;
  BgmodIdx: Integer;
begin
  S := Trim(FLaunchCommand);
  if S = '' then Exit('');

  // Quote the bgmod wrapper path when unquoted and containing spaces
  BgmodIdx := RPos('bgmod', S);
  if (BgmodIdx > 0) and (not StartsStr('"', S)) then
  begin
    WrapperPath := Copy(S, 1, BgmodIdx + Length('bgmod') - 1);
    Suffix := Copy(S, BgmodIdx + Length('bgmod'), MaxInt);
    if Pos(' ', WrapperPath) > 0 then
      S := '"' + WrapperPath + '"' + Suffix;
  end;

  // Modern Bottles' Launch Arguments field expects %command% (even when
  // opened from a non-Steam card whose GetLaunchCommand omits it).
  if (not EndsText('%command%', S)) and (not EndsText('%COMMAND%', S)) then
    S := S + ' %command%';

  Result := Trim(S);
end;

procedure TFinishDialogForm.UpdateForPlatform;
begin
  case FPlatform of
    fpSteam:
    begin
      FSteamBtn.Down := True;
      FHeroicBtn.Down := False;
      FLutrisBtn.Down := False;
      FBottlesBtn.Down := False;
      FStepsLabel.Caption :=
        '1. Click "Copy" above to copy the launch command.' + LineEnding +
        '2. In Steam, right-click your game › Properties › General.' + LineEnding +
        '3. Paste the command into the "Launch Options" field and close the dialog.';
      FSteamBtn.Font.Color := clWhite;
      FHeroicBtn.Font.Color := RGBToColor(107, 114, 128);
      FLutrisBtn.Font.Color := RGBToColor(107, 114, 128);
      FBottlesBtn.Font.Color := RGBToColor(107, 114, 128);
      if Assigned(FCmdPromptLbl) then
        FCmdPromptLbl.Font.Color := RGBToColor(48, 190, 240);
      if Assigned(FCmdTextLbl) then
      begin
        FCmdTextLbl.Caption := FLaunchCommand;
        FCmdTextLbl.Font.Size := 9;
        if Assigned(FCmdPanel) then
        begin
          FCmdPanel.Canvas.Font.Name := FCmdTextLbl.Font.Name;
          FCmdPanel.Canvas.Font.Size := 9;
          while (FCmdTextLbl.Font.Size > 7) and (FCmdPanel.Canvas.TextWidth(FCmdTextLbl.Caption) > FCmdTextLbl.Width) do
          begin
            FCmdTextLbl.Font.Size := FCmdTextLbl.Font.Size - 1;
            FCmdPanel.Canvas.Font.Size := FCmdTextLbl.Font.Size;
          end;
        end;
      end;
    end;
    fpHeroic:
    begin
      FSteamBtn.Down := False;
      FHeroicBtn.Down := True;
      FLutrisBtn.Down := False;
      FBottlesBtn.Down := False;
      FStepsLabel.Caption :=
        '1. Click "Copy" above to copy the wrapper command.' + LineEnding +
        '2. In Heroic, open game Settings › Advanced › scroll down to "Wrapper Command".' + LineEnding +
        '3. Paste into the "Wrapper" field, click "+", and save.';
      FSteamBtn.Font.Color := RGBToColor(107, 114, 128);
      FHeroicBtn.Font.Color := clWhite;
      FLutrisBtn.Font.Color := RGBToColor(107, 114, 128);
      FBottlesBtn.Font.Color := RGBToColor(107, 114, 128);
      if Assigned(FCmdPromptLbl) then
        FCmdPromptLbl.Font.Color := RGBToColor(85, 235, 216);
      if Assigned(FCmdTextLbl) then
      begin
        FCmdTextLbl.Caption := BuildHeroicCommand;
        FCmdTextLbl.Font.Size := 9;
        if Assigned(FCmdPanel) then
        begin
          FCmdPanel.Canvas.Font.Name := FCmdTextLbl.Font.Name;
          FCmdPanel.Canvas.Font.Size := 9;
          while (FCmdTextLbl.Font.Size > 7) and (FCmdPanel.Canvas.TextWidth(FCmdTextLbl.Caption) > FCmdTextLbl.Width) do
          begin
            FCmdTextLbl.Font.Size := FCmdTextLbl.Font.Size - 1;
            FCmdPanel.Canvas.Font.Size := FCmdTextLbl.Font.Size;
          end;
        end;
      end;
    end;
    fpLutris:
    begin
      FSteamBtn.Down := False;
      FHeroicBtn.Down := False;
      FLutrisBtn.Down := True;
      FBottlesBtn.Down := False;
      FStepsLabel.Caption :=
        '1. Click "Copy" above to copy the command prefix.' + LineEnding +
        '2. In Lutris, right-click your game › Configure › "System options" tab (enable "Advanced").' + LineEnding +
        '3. Paste into the "Command prefix" field and click "Save".';
      FSteamBtn.Font.Color := RGBToColor(107, 114, 128);
      FHeroicBtn.Font.Color := RGBToColor(107, 114, 128);
      FLutrisBtn.Font.Color := clWhite;
      FBottlesBtn.Font.Color := RGBToColor(107, 114, 128);
      if Assigned(FCmdPromptLbl) then
        FCmdPromptLbl.Font.Color := RGBToColor(250, 124, 20);
      if Assigned(FCmdTextLbl) then
      begin
        FCmdTextLbl.Caption := BuildLutrisCommand;
        FCmdTextLbl.Font.Size := 9;
        if Assigned(FCmdPanel) then
        begin
          FCmdPanel.Canvas.Font.Name := FCmdTextLbl.Font.Name;
          FCmdPanel.Canvas.Font.Size := 9;
          while (FCmdTextLbl.Font.Size > 7) and (FCmdPanel.Canvas.TextWidth(FCmdTextLbl.Caption) > FCmdTextLbl.Width) do
          begin
            FCmdTextLbl.Font.Size := FCmdTextLbl.Font.Size - 1;
            FCmdPanel.Canvas.Font.Size := FCmdTextLbl.Font.Size;
          end;
        end;
      end;
    end;
    fpBottles:
    begin
      FSteamBtn.Down := False;
      FHeroicBtn.Down := False;
      FLutrisBtn.Down := False;
      FBottlesBtn.Down := True;
      FStepsLabel.Caption :=
        '1. Click "Copy" above to copy the launch command.' + LineEnding +
        '2. In Bottles, open your game''s Settings › Launch › "Arguments".' + LineEnding +
        '3. Paste into the Arguments field and click "Save" in both dialogs.';
      FSteamBtn.Font.Color := RGBToColor(107, 114, 128);
      FHeroicBtn.Font.Color := RGBToColor(107, 114, 128);
      FLutrisBtn.Font.Color := RGBToColor(107, 114, 128);
      FBottlesBtn.Font.Color := clWhite;
      if Assigned(FCmdPromptLbl) then
        FCmdPromptLbl.Font.Color := RGBToColor(58, 178, 202);
      if Assigned(FCmdTextLbl) then
      begin
        FCmdTextLbl.Caption := BuildBottlesCommand;
        FCmdTextLbl.Font.Size := 9;
        if Assigned(FCmdPanel) then
        begin
          FCmdPanel.Canvas.Font.Name := FCmdTextLbl.Font.Name;
          FCmdPanel.Canvas.Font.Size := 9;
          while (FCmdTextLbl.Font.Size > 7) and (FCmdPanel.Canvas.TextWidth(FCmdTextLbl.Caption) > FCmdTextLbl.Width) do
          begin
            FCmdTextLbl.Font.Size := FCmdTextLbl.Font.Size - 1;
            FCmdPanel.Canvas.Font.Size := FCmdTextLbl.Font.Size;
          end;
        end;
      end;
    end;
  end;
  if Assigned(FCmdPanel) then
    FCmdPanel.Invalidate;
  FAnimBox.Invalidate;
  ResetCopyBtn;
end;

// ---------------------------------------------------------------------------
// Button handlers
// ---------------------------------------------------------------------------

procedure TFinishDialogForm.SteamBtnClick(Sender: TObject);
begin
  FPlatform := fpSteam;
  UpdateForPlatform;
end;

procedure TFinishDialogForm.HeroicBtnClick(Sender: TObject);
begin
  FPlatform := fpHeroic;
  UpdateForPlatform;
end;

procedure TFinishDialogForm.LutrisBtnClick(Sender: TObject);
begin
  FPlatform := fpLutris;
  UpdateForPlatform;
end;

procedure TFinishDialogForm.BottlesBtnClick(Sender: TObject);
begin
  FPlatform := fpBottles;
  UpdateForPlatform;
end;

procedure TFinishDialogForm.CloseBtnClick(Sender: TObject);
begin
  FAnimTimer.Enabled := False;
  ModalResult := mrOK;
end;

procedure TFinishDialogForm.CopyBtnClick(Sender: TObject);
var
  CmdText: string;
begin
  CmdText := '';
  case FPlatform of
    fpSteam:   CmdText := FLaunchCommand;
    fpHeroic:  CmdText := BuildHeroicCommand;
    fpLutris:  CmdText := BuildLutrisCommand;
    fpBottles: CmdText := BuildBottlesCommand;
  end;
  Clipboard.AsText := CmdText;
  FCopiedTick := 90;  // show feedback for ~3 s at 30fps
  FCopyBtn.Caption    := '  Copied!';
  FCopyBtn.Font.Color := RGBToColor(48, 220, 120);
end;

procedure TFinishDialogForm.ResetCopyBtn;
begin
  FCopiedTick := 0;
  FCopyBtn.Caption    := '  Copy';
  FCopyBtn.Font.Color := clWhite;
end;

// ---------------------------------------------------------------------------
// Animation tick
// ---------------------------------------------------------------------------

procedure TFinishDialogForm.AnimTimerTick(Sender: TObject);
begin
  Inc(FAnimTick);
  if FAnimTick > 10000 then FAnimTick := 0;

  if FCopiedTick > 0 then
  begin
    Dec(FCopiedTick);
    if FCopiedTick = 0 then
      ResetCopyBtn;
  end;

  FAnimBox.Invalidate;
end;

// ---------------------------------------------------------------------------
// Animation paint
// ---------------------------------------------------------------------------

procedure TFinishDialogForm.AnimBoxPaint(Sender: TObject);
begin
  case FPlatform of
    fpSteam:   PaintAnimSteam(FAnimBox.Canvas, FAnimBox.Width, FAnimBox.Height);
    fpHeroic:  PaintAnimHeroic(FAnimBox.Canvas, FAnimBox.Width, FAnimBox.Height);
    fpLutris:  PaintAnimLutris(FAnimBox.Canvas, FAnimBox.Width, FAnimBox.Height);
    fpBottles: PaintAnimBottles(FAnimBox.Canvas, FAnimBox.Width, FAnimBox.Height);
  end;
end;

// Draw modern Steam Properties dialog walkthrough animation
procedure TFinishDialogForm.PaintAnimSteam(ACanvas: TCanvas; AW, AH: Integer);
var
  Phase, FadeAlpha: Integer;
  WW, WH, WL, WT, WR, WB: Integer;
  SidebarW: Integer;
  GameTitleStr, CmdPreview: string;
  InputR, CursorR: TRect;
  ArrowX, ArrowY, BounceOff: Integer;
  ToggleL, ToggleT, ToggleW, ToggleH: Integer;
begin
  // Outer background
  ACanvas.Brush.Color := RGBToColor(14, 16, 24);
  ACanvas.Pen.Color   := RGBToColor(14, 16, 24);
  ACanvas.FillRect(Rect(0, 0, AW, AH));

  // --- Modern Steam Properties Window Frame ---
  WW := AW - 24;
  WH := AH - 14;
  WL := (AW - WW) div 2;
  WT := (AH - WH) div 2;
  WR := WL + WW;
  WB := WT + WH;

  // Window Shadow
  ACanvas.Brush.Color := RGBToColor(0, 0, 0);
  ACanvas.Pen.Color   := RGBToColor(0, 0, 0);
  ACanvas.FillRect(Rect(WL + 4, WT + 4, WR + 4, WB + 4));

  // Window main background (Right content panel)
  ACanvas.Brush.Color := RGBToColor(23, 29, 37);
  ACanvas.Pen.Color   := RGBToColor(43, 53, 66);
  ACanvas.Rectangle(WL, WT, WR, WB);

  // Top-right window controls (— □ ✕)
  ACanvas.Font.Name  := 'DejaVu Sans';
  ACanvas.Font.Size  := 7;
  ACanvas.Font.Style := [];
  ACanvas.Font.Color := RGBToColor(143, 152, 160);
  ACanvas.Brush.Style := bsClear;
  ACanvas.TextOut(WR - 38, WT + 4, '—  □  ✕');

  // Left Sidebar
  SidebarW := 125;
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := RGBToColor(19, 25, 34);
  ACanvas.Pen.Color   := RGBToColor(35, 43, 54);
  ACanvas.Rectangle(WL, WT, WL + SidebarW, WB);

  // Game Title at Top of Sidebar
  if Trim(FGameTitle) <> '' then
    GameTitleStr := UpperCase(Trim(FGameTitle))
  else
    GameTitleStr := 'GLOBAL OVERLAY';

  if Length(GameTitleStr) > 16 then
    GameTitleStr := Copy(GameTitleStr, 1, 14) + '..';

  ACanvas.Font.Name  := 'DejaVu Sans';
  ACanvas.Font.Size  := 7;
  ACanvas.Font.Style := [fsBold];
  ACanvas.Font.Color := RGBToColor(26, 159, 255); // Steam Cyan
  ACanvas.Brush.Style := bsClear;
  ACanvas.TextOut(WL + 8, WT + 8, GameTitleStr);

  // Active Menu Item ("General")
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := RGBToColor(43, 57, 71);
  ACanvas.Pen.Color   := RGBToColor(55, 72, 90);
  ACanvas.RoundRect(WL + 6, WT + 25, WL + SidebarW - 6, WT + 43, 4, 4);

  ACanvas.Font.Color := clWhite;
  ACanvas.Font.Size  := 7;
  ACanvas.Font.Style := [fsBold];
  ACanvas.Brush.Style := bsClear;
  ACanvas.TextOut(WL + 12, WT + 28, 'General');

  // Inactive Menu Items
  ACanvas.Font.Style := [];
  ACanvas.Font.Size  := 7;
  ACanvas.Font.Color := RGBToColor(143, 152, 160);
  ACanvas.TextOut(WL + 12, WT + 48, 'Compatibility');
  ACanvas.TextOut(WL + 12, WT + 66, 'Updates');
  ACanvas.TextOut(WL + 12, WT + 84, 'Installed Files');
  ACanvas.TextOut(WL + 12, WT + 102, 'Controller');
  ACanvas.TextOut(WL + 12, WT + 120, 'Privacy');

  // Right Content Area: "General" Title
  ACanvas.Font.Size  := 8;
  ACanvas.Font.Style := [fsBold];
  ACanvas.Font.Color := clWhite;
  ACanvas.TextOut(WL + SidebarW + 12, WT + 8, 'General');

  // Steam Overlay row
  ACanvas.Font.Size  := 7;
  ACanvas.Font.Style := [];
  ACanvas.Font.Color := RGBToColor(215, 222, 228);
  ACanvas.TextOut(WL + SidebarW + 12, WT + 28, 'Enable the Steam Overlay while in-game');

  // Overlay Toggle Switch (Blue active pill)
  ToggleL := WR - 36;
  ToggleT := WT + 28;
  ToggleW := 24;
  ToggleH := 13;
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := RGBToColor(26, 159, 255);
  ACanvas.Pen.Color   := RGBToColor(26, 159, 255);
  ACanvas.RoundRect(ToggleL, ToggleT, ToggleL + ToggleW, ToggleT + ToggleH, 10, 10);

  // Toggle knob (white circle)
  ACanvas.Brush.Color := clWhite;
  ACanvas.Pen.Color   := clWhite;
  ACanvas.Ellipse(ToggleL + 12, ToggleT + 1, ToggleL + 23, ToggleT + 12);

  // Launch Options section
  ACanvas.Font.Size  := 7;
  ACanvas.Font.Style := [fsBold];
  ACanvas.Font.Color := RGBToColor(225, 231, 236);
  ACanvas.Brush.Style := bsClear;
  ACanvas.TextOut(WL + SidebarW + 12, WT + 52, 'Launch Options');

  ACanvas.Font.Size  := 6;
  ACanvas.Font.Style := [];
  ACanvas.Font.Color := RGBToColor(143, 152, 160);
  ACanvas.TextOut(WL + SidebarW + 12, WT + 68, 'Advanced users may choose to enter modifications to their launch options.');

  // Input Box
  InputR := Rect(WL + SidebarW + 12, WT + 84, WR - 14, WT + 110);
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := RGBToColor(14, 20, 27);
  ACanvas.Pen.Color   := RGBToColor(43, 53, 66);
  ACanvas.RoundRect(InputR.Left, InputR.Top, InputR.Right, InputR.Bottom, 4, 4);

  // Pulsing highlight border
  Phase := (FAnimTick mod 90);
  if Phase < 45 then
    FadeAlpha := Phase * 5
  else
    FadeAlpha := (90 - Phase) * 5;
  FadeAlpha := Max(40, Min(220, FadeAlpha));

  ACanvas.Brush.Style := bsClear;
  ACanvas.Pen.Color := RGBToColor(
    26 + (FadeAlpha * (255 - 26)) div 255,
    159 + (FadeAlpha * (255 - 159)) div 510,
    255);
  ACanvas.Pen.Width := 2;
  ACanvas.RoundRect(InputR.Left, InputR.Top, InputR.Right, InputR.Bottom, 4, 4);
  ACanvas.Pen.Width := 1;

  // Truncated command preview inside input box
  CmdPreview := FLaunchCommand;
  if CmdPreview = '' then
    CmdPreview := '"/home/user/.local/share/goverlay/bgmod" %command%';
  if Length(CmdPreview) > 52 then
    CmdPreview := Copy(CmdPreview, 1, 49) + '...';

  ACanvas.Font.Name  := 'DejaVu Sans Mono';
  ACanvas.Font.Size  := 6;
  ACanvas.Font.Style := [];
  ACanvas.Font.Color := RGBToColor(78, 195, 252);
  ACanvas.Brush.Style := bsClear;
  ACanvas.TextOut(InputR.Left + 8, InputR.Top + 7, CmdPreview);

  // Blinking cursor in input box
  if (FAnimTick mod 30) < 18 then
  begin
    CursorR.Left   := InputR.Left + 8 + ACanvas.TextWidth(CmdPreview) + 2;
    CursorR.Top    := InputR.Top + 6;
    CursorR.Right  := CursorR.Left + 2;
    CursorR.Bottom := InputR.Bottom - 6;
    if CursorR.Right < InputR.Right - 4 then
    begin
      ACanvas.Brush.Style := bsSolid;
      ACanvas.Brush.Color := RGBToColor(26, 159, 255);
      ACanvas.Pen.Color   := RGBToColor(26, 159, 255);
      ACanvas.FillRect(CursorR);
    end;
  end;

  // Bouncing guide arrow
  BounceOff := Round(3 * Sin(FAnimTick * 0.12));
  ArrowX := InputR.Left - 10 + BounceOff;
  ArrowY := (InputR.Top + InputR.Bottom) div 2 - 5;
  ACanvas.Font.Name  := 'DejaVu Sans';
  ACanvas.Font.Size  := 10;
  ACanvas.Font.Color := RGBToColor(26, 159, 255);
  ACanvas.Font.Style := [fsBold];
  ACanvas.Brush.Style := bsClear;
  ACanvas.TextOut(ArrowX, ArrowY, '>');
end;

// Draw modern Heroic Games Launcher Settings dialog walkthrough animation
procedure TFinishDialogForm.PaintAnimHeroic(ACanvas: TCanvas; AW, AH: Integer);
var
  Phase, FadeAlpha: Integer;
  WW, WH, WL, WT, WR, WB: Integer;
  GameTitleStr, CmdPreview: string;
  TabX, ArgX, WrapW, ArgW: Integer;
  ScrollTrackR, ScrollThumbR: TRect;
  InputR, ArgInputR, BtnR, CursorR: TRect;
  BounceOff, ArrowX, ArrowY: Integer;
begin
  // Background
  ACanvas.Brush.Color := RGBToColor(14, 16, 24);
  ACanvas.Pen.Color   := RGBToColor(14, 16, 24);
  ACanvas.FillRect(Rect(0, 0, AW, AH));

  // --- Modern Heroic Settings Panel Frame ---
  WW := AW - 24;
  WH := AH - 14;
  WL := (AW - WW) div 2;
  WT := (AH - WH) div 2;
  WR := WL + WW;
  WB := WT + WH;

  // Window Shadow
  ACanvas.Brush.Color := RGBToColor(0, 0, 0);
  ACanvas.Pen.Color   := RGBToColor(0, 0, 0);
  ACanvas.FillRect(Rect(WL + 4, WT + 4, WR + 4, WB + 4));

  // Window Background (Dark Charcoal)
  ACanvas.Brush.Color := RGBToColor(12, 16, 21);
  ACanvas.Pen.Color   := RGBToColor(35, 43, 54);
  ACanvas.Rectangle(WL, WT, WR, WB);

  // Top Title Bar
  if Trim(FGameTitle) <> '' then
    GameTitleStr := Trim(FGameTitle) + ' (Settings)'
  else
    GameTitleStr := 'GLOBAL OVERLAY (Settings)';

  if Length(GameTitleStr) > 32 then
    GameTitleStr := Copy(GameTitleStr, 1, 29) + '...';

  ACanvas.Font.Name  := 'DejaVu Sans';
  ACanvas.Font.Size  := 8;
  ACanvas.Font.Style := [fsBold];
  ACanvas.Font.Color := clWhite;
  ACanvas.Brush.Style := bsClear;
  ACanvas.TextOut(WL + 10, WT + 6, GameTitleStr);

  // Close button ✕
  ACanvas.Font.Size  := 7;
  ACanvas.Font.Style := [];
  ACanvas.Font.Color := RGBToColor(160, 168, 176);
  ACanvas.TextOut(WR - 18, WT + 6, '✕');

  // Horizontal Tabs Bar
  TabX := WL + 10;
  ACanvas.Font.Size  := 7;
  ACanvas.Font.Style := [fsBold];

  // Inactive tabs
  ACanvas.Font.Color := RGBToColor(138, 150, 160);
  ACanvas.TextOut(TabX, WT + 24, 'WINE');
  ACanvas.TextOut(TabX + 42, WT + 24, 'OTHER');

  // Active tab "ADVANCED" in Heroic Cyan (#55EBD8)
  ACanvas.Font.Color := RGBToColor(85, 235, 216);
  ACanvas.TextOut(TabX + 92, WT + 24, 'ADVANCED');

  // Solid Cyan underline indicator
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := RGBToColor(85, 235, 216);
  ACanvas.Pen.Color   := RGBToColor(85, 235, 216);
  ACanvas.FillRect(Rect(TabX + 88, WT + 37, TabX + 154, WT + 39));

  // Remaining inactive tabs
  ACanvas.Brush.Style := bsClear;
  ACanvas.Font.Color := RGBToColor(138, 150, 160);
  ACanvas.TextOut(TabX + 162, WT + 24, 'CLOUD SAVES');
  ACanvas.TextOut(TabX + 242, WT + 24, 'GAMESCOPE');
  ACanvas.TextOut(TabX + 318, WT + 24, 'LEGACY');

  // Divider under horizontal tabs
  ACanvas.Pen.Color := RGBToColor(28, 35, 45);
  ACanvas.MoveTo(WL + 1, WT + 41);
  ACanvas.LineTo(WR - 1, WT + 41);

  // Vertical Scrollbar on Right edge (indicating scrolled-down state)
  ScrollTrackR := Rect(WR - 7, WT + 43, WR - 3, WB - 3);
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := RGBToColor(21, 27, 34);
  ACanvas.Pen.Color   := RGBToColor(21, 27, 34);
  ACanvas.FillRect(ScrollTrackR);

  ScrollThumbR := Rect(WR - 7, WB - 48, WR - 3, WB - 8);
  ACanvas.Brush.Color := RGBToColor(56, 71, 86);
  ACanvas.Pen.Color   := RGBToColor(56, 71, 86);
  ACanvas.RoundRect(ScrollThumbR.Left, ScrollThumbR.Top, ScrollThumbR.Right, ScrollThumbR.Bottom, 2, 2);

  // Scrolled context cue (previous setting row above)
  ACanvas.Font.Name  := 'DejaVu Sans';
  ACanvas.Font.Size  := 6;
  ACanvas.Font.Style := [];
  ACanvas.Font.Color := RGBToColor(90, 102, 115);
  ACanvas.Brush.Style := bsClear;
  ACanvas.TextOut(WL + 12, WT + 47, 'Select a script to run before game starts:');

  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := RGBToColor(24, 30, 38);
  ACanvas.Pen.Color   := RGBToColor(35, 43, 54);
  ACanvas.RoundRect(WL + 12, WT + 59, WR - 16, WT + 73, 3, 3);
  ACanvas.Font.Color := RGBToColor(110, 122, 135);
  ACanvas.Font.Size  := 6;
  ACanvas.Brush.Style := bsClear;
  ACanvas.TextOut(WL + 18, WT + 61, 'Select script...');
  ACanvas.TextOut(WR - 28, WT + 61, '📁');

  // Section Header: "Wrapper Command:"
  ACanvas.Font.Name  := 'DejaVu Sans';
  ACanvas.Font.Size  := 7;
  ACanvas.Font.Style := [fsBold];
  ACanvas.Font.Color := RGBToColor(220, 228, 235);
  ACanvas.Brush.Style := bsClear;
  ACanvas.TextOut(WL + 12, WT + 79, 'Wrapper Command:');

  // Subheaders: "Wrapper" and "Arguments" in Heroic Cyan (#55EBD8)
  WrapW := ((WR - 16 - (WL + 12) - 34) * 55) div 100;
  ArgW  := (WR - 16 - (WL + 12) - 34) - WrapW;
  ArgX  := WL + 12 + WrapW + 8;

  ACanvas.Font.Size  := 7;
  ACanvas.Font.Style := [fsBold];
  ACanvas.Font.Color := RGBToColor(85, 235, 216);
  ACanvas.TextOut(WL + 12, WT + 94, 'Wrapper');
  ACanvas.TextOut(ArgX, WT + 94, 'Arguments');

  // Input Box 1: Wrapper
  InputR := Rect(WL + 12, WT + 108, WL + 12 + WrapW, WT + 132);
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := RGBToColor(30, 37, 45);
  ACanvas.Pen.Color   := RGBToColor(43, 53, 66);
  ACanvas.RoundRect(InputR.Left, InputR.Top, InputR.Right, InputR.Bottom, 4, 4);

  // Pulsing highlight border on Wrapper box
  Phase := (FAnimTick mod 90);
  if Phase < 45 then
    FadeAlpha := Phase * 5
  else
    FadeAlpha := (90 - Phase) * 5;
  FadeAlpha := Max(40, Min(220, FadeAlpha));

  ACanvas.Brush.Style := bsClear;
  ACanvas.Pen.Color := RGBToColor(
    85  + (FadeAlpha * (255 - 85)) div 510,
    235 + (FadeAlpha * (255 - 235)) div 510,
    216 + (FadeAlpha * (255 - 216)) div 510);
  ACanvas.Pen.Width := 2;
  ACanvas.RoundRect(InputR.Left, InputR.Top, InputR.Right, InputR.Bottom, 4, 4);
  ACanvas.Pen.Width := 1;

  // Command preview inside Wrapper box
  CmdPreview := BuildHeroicCommand;
  if CmdPreview = '' then
    CmdPreview := '/home/user/.local/share/goverlay/bgmod';
  if Length(CmdPreview) > 44 then
    CmdPreview := Copy(CmdPreview, 1, 41) + '...';

  ACanvas.Font.Name  := 'DejaVu Sans Mono';
  ACanvas.Font.Size  := 6;
  ACanvas.Font.Style := [];
  ACanvas.Font.Color := RGBToColor(85, 235, 216);
  ACanvas.Brush.Style := bsClear;
  ACanvas.TextOut(InputR.Left + 6, InputR.Top + 6, CmdPreview);

  // Blinking cursor in Wrapper box
  if (FAnimTick mod 30) < 18 then
  begin
    CursorR.Left   := InputR.Left + 6 + ACanvas.TextWidth(CmdPreview) + 2;
    CursorR.Top    := InputR.Top + 5;
    CursorR.Right  := CursorR.Left + 2;
    CursorR.Bottom := InputR.Bottom - 5;
    if CursorR.Right < InputR.Right - 4 then
    begin
      ACanvas.Brush.Style := bsSolid;
      ACanvas.Brush.Color := RGBToColor(85, 235, 216);
      ACanvas.Pen.Color   := RGBToColor(85, 235, 216);
      ACanvas.FillRect(CursorR);
    end;
  end;

  // Input Box 2: Arguments
  ArgInputR := Rect(ArgX, WT + 108, ArgX + ArgW, WT + 132);
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := RGBToColor(30, 37, 45);
  ACanvas.Pen.Color   := RGBToColor(43, 53, 66);
  ACanvas.RoundRect(ArgInputR.Left, ArgInputR.Top, ArgInputR.Right, ArgInputR.Bottom, 4, 4);

  ACanvas.Font.Name  := 'DejaVu Sans';
  ACanvas.Font.Size  := 6;
  ACanvas.Font.Style := [];
  ACanvas.Font.Color := RGBToColor(110, 120, 132);
  ACanvas.Brush.Style := bsClear;
  ACanvas.TextOut(ArgInputR.Left + 6, ArgInputR.Top + 6, 'Wrapper Arguments');

  // Add Button [+] (Heroic Green/Teal #00C9B7)
  BtnR := Rect(WR - 34, WT + 108, WR - 14, WT + 132);
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := RGBToColor(0, 201, 183);
  ACanvas.Pen.Color   := RGBToColor(0, 201, 183);
  ACanvas.RoundRect(BtnR.Left, BtnR.Top, BtnR.Right, BtnR.Bottom, 4, 4);

  ACanvas.Font.Name  := 'DejaVu Sans';
  ACanvas.Font.Size  := 9;
  ACanvas.Font.Style := [fsBold];
  ACanvas.Font.Color := clWhite;
  ACanvas.Brush.Style := bsClear;
  ACanvas.TextOut(BtnR.Left + 5, BtnR.Top + 3, '+');

  // Bouncing guide arrow pointing to Wrapper field
  BounceOff := Round(3 * Sin(FAnimTick * 0.12));
  ArrowX := InputR.Left - 10 + BounceOff;
  ArrowY := (InputR.Top + InputR.Bottom) div 2 - 5;
  ACanvas.Font.Name  := 'DejaVu Sans';
  ACanvas.Font.Size  := 10;
  ACanvas.Font.Color := RGBToColor(85, 235, 216);
  ACanvas.Font.Style := [fsBold];
  ACanvas.Brush.Style := bsClear;
  ACanvas.TextOut(ArrowX, ArrowY, '>');
end;

// Draw modern Lutris Settings dialog walkthrough animation
procedure TFinishDialogForm.PaintAnimLutris(ACanvas: TCanvas; AW, AH: Integer);
var
  Phase, FadeAlpha: Integer;
  WW, WH, WL, WT, WR, WB: Integer;
  SearchW, SearchL, SearchT, SearchH: Integer;
  ToggleL, ToggleT, ToggleW, ToggleH: Integer;
  SaveL, SaveT, SaveW, SaveH: Integer;
  CardL, CardT, CardR, CardB: Integer;
  CmdPreview: string;
  InputR, CursorR: TRect;
  BounceOff, ArrowX, ArrowY: Integer;
begin
  // Outer background
  ACanvas.Brush.Color := RGBToColor(14, 16, 24);
  ACanvas.Pen.Color   := RGBToColor(14, 16, 24);
  ACanvas.FillRect(Rect(0, 0, AW, AH));

  // --- Modern Lutris Window Frame (GTK4 / Libadwaita dark) ---
  WW := AW - 24;
  WH := AH - 14;
  WL := (AW - WW) div 2;
  WT := (AH - WH) div 2;
  WR := WL + WW;
  WB := WT + WH;

  // Window Shadow
  ACanvas.Brush.Color := RGBToColor(0, 0, 0);
  ACanvas.Pen.Color   := RGBToColor(0, 0, 0);
  ACanvas.FillRect(Rect(WL + 4, WT + 4, WR + 4, WB + 4));

  // Window Background
  ACanvas.Brush.Color := RGBToColor(36, 36, 36);
  ACanvas.Pen.Color   := RGBToColor(55, 55, 55);
  ACanvas.RoundRect(WL, WT, WR, WB, 6, 6);

  // --- Header Bar ---
  // "Cancel" button
  ACanvas.Font.Name  := 'DejaVu Sans';
  ACanvas.Font.Size  := 7;
  ACanvas.Font.Style := [];
  ACanvas.Font.Color := RGBToColor(220, 220, 220);
  ACanvas.Brush.Style := bsClear;
  ACanvas.TextOut(WL + 10, WT + 7, 'Cancel');

  // Search box ("🔍 Search Wine options")
  SearchW := 150;
  SearchL := WL + (WW - SearchW) div 2;
  SearchT := WT + 5;
  SearchH := 16;
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := RGBToColor(24, 24, 24);
  ACanvas.Pen.Color   := RGBToColor(50, 50, 50);
  ACanvas.RoundRect(SearchL, SearchT, SearchL + SearchW, SearchT + SearchH, 6, 6);
  ACanvas.Brush.Style := bsClear;
  ACanvas.Font.Size  := 6;
  ACanvas.Font.Color := RGBToColor(140, 140, 140);
  ACanvas.TextOut(SearchL + 6, SearchT + 2, '🔍 Search Wine options');

  // "Advanced" label
  ACanvas.Font.Size  := 7;
  ACanvas.Font.Color := RGBToColor(220, 220, 220);
  ACanvas.TextOut(WR - 110, WT + 7, 'Advanced');

  // Toggle switch (ON: Blue pill #3584E4)
  ToggleL := WR - 58;
  ToggleT := WT + 7;
  ToggleW := 22;
  ToggleH := 12;
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := RGBToColor(53, 132, 228);
  ACanvas.Pen.Color   := RGBToColor(53, 132, 228);
  ACanvas.RoundRect(ToggleL, ToggleT, ToggleL + ToggleW, ToggleT + ToggleH, 8, 8);
  // Switch knob (white circle on right)
  ACanvas.Brush.Color := clWhite;
  ACanvas.Pen.Color   := clWhite;
  ACanvas.Ellipse(ToggleL + 11, ToggleT + 1, ToggleL + 21, ToggleT + 11);

  // "Save" button
  SaveL := WR - 30;
  SaveT := WT + 5;
  SaveW := 24;
  SaveH := 16;
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := RGBToColor(26, 35, 46);
  ACanvas.Pen.Color   := RGBToColor(53, 132, 228);
  ACanvas.RoundRect(SaveL, SaveT, SaveL + SaveW, SaveT + SaveH, 4, 4);
  ACanvas.Brush.Style := bsClear;
  ACanvas.Font.Size  := 6;
  ACanvas.Font.Style := [fsBold];
  ACanvas.Font.Color := clWhite;
  ACanvas.TextOut(SaveL + 4, SaveT + 2, 'Save');

  // Header separator line
  ACanvas.Pen.Color := RGBToColor(48, 48, 48);
  ACanvas.MoveTo(WL, WT + 24);
  ACanvas.LineTo(WR, WT + 24);

  // --- Tabs Bar ---
  // Inactive tab: "Runner options"
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := RGBToColor(30, 30, 30);
  ACanvas.Pen.Color   := RGBToColor(45, 45, 45);
  ACanvas.RoundRect(WL + 8, WT + 27, WL + 88, WT + 41, 3, 3);
  ACanvas.Brush.Style := bsClear;
  ACanvas.Font.Name  := 'DejaVu Sans';
  ACanvas.Font.Size  := 6;
  ACanvas.Font.Style := [];
  ACanvas.Font.Color := RGBToColor(150, 150, 150);
  ACanvas.TextOut(WL + 12, WT + 30, 'Runner options');

  // Active tab: "System options"
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := RGBToColor(48, 48, 48);
  ACanvas.Pen.Color   := RGBToColor(80, 80, 80);
  ACanvas.RoundRect(WL + 92, WT + 27, WL + 180, WT + 41, 3, 3);
  ACanvas.Brush.Style := bsClear;
  ACanvas.Font.Style := [fsBold];
  ACanvas.Font.Color := clWhite;
  ACanvas.TextOut(WL + 96, WT + 30, 'System options');

  // --- Group Card: "Game execution" ---
  CardL := WL + 8;
  CardT := WT + 46;
  CardR := WR - 8;
  CardB := WB - 6;
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := RGBToColor(28, 28, 28);
  ACanvas.Pen.Color   := RGBToColor(50, 50, 50);
  ACanvas.RoundRect(CardL, CardT, CardR, CardB, 4, 4);

  // Group title
  ACanvas.Font.Name  := 'DejaVu Sans';
  ACanvas.Font.Size  := 7;
  ACanvas.Font.Style := [fsBold];
  ACanvas.Font.Color := RGBToColor(210, 210, 210);
  ACanvas.Brush.Style := bsClear;
  ACanvas.TextOut(CardL + 10, CardT + 5, 'Game execution');

  // Row: Locale
  ACanvas.Font.Size  := 6;
  ACanvas.Font.Style := [];
  ACanvas.Font.Color := RGBToColor(160, 160, 160);
  ACanvas.TextOut(CardL + 12, CardT + 21, 'Locale');
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := RGBToColor(20, 20, 20);
  ACanvas.Pen.Color   := RGBToColor(45, 45, 45);
  ACanvas.RoundRect(CardL + 140, CardT + 18, CardR - 12, CardT + 31, 3, 3);
  ACanvas.Brush.Style := bsClear;
  ACanvas.Font.Color := RGBToColor(130, 130, 130);
  ACanvas.TextOut(CardL + 146, CardT + 19, 'System (default)');
  ACanvas.TextOut(CardR - 24, CardT + 19, '⌵');

  // Key Row: Command prefix
  ACanvas.Font.Name  := 'DejaVu Sans';
  ACanvas.Font.Size  := 7;
  ACanvas.Font.Style := [fsBold];
  ACanvas.Font.Color := clWhite;
  ACanvas.Brush.Style := bsClear;
  ACanvas.TextOut(CardL + 12, CardT + 40, 'Command prefix');

  // Input Box for Command prefix
  InputR := Rect(CardL + 140, CardT + 36, CardR - 30, CardT + 54);
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := RGBToColor(20, 20, 20);
  ACanvas.Pen.Color   := RGBToColor(55, 55, 55);
  ACanvas.RoundRect(InputR.Left, InputR.Top, InputR.Right, InputR.Bottom, 3, 3);

  // Pulsing highlight border (Lutris Orange #FA7C14)
  Phase := (FAnimTick mod 90);
  if Phase < 45 then
    FadeAlpha := Phase * 5
  else
    FadeAlpha := (90 - Phase) * 5;
  FadeAlpha := Max(40, Min(220, FadeAlpha));

  ACanvas.Brush.Style := bsClear;
  ACanvas.Pen.Color := RGBToColor(
    250,
    124 + (FadeAlpha * (220 - 124)) div 255,
    20 + (FadeAlpha * (100 - 20)) div 255);
  ACanvas.Pen.Width := 2;
  ACanvas.RoundRect(InputR.Left, InputR.Top, InputR.Right, InputR.Bottom, 3, 3);
  ACanvas.Pen.Width := 1;

  // Command preview inside input box
  CmdPreview := BuildLutrisCommand;
  if CmdPreview = '' then
    CmdPreview := '/home/user/.local/share/goverlay/bgmod';
  if Length(CmdPreview) > 48 then
    CmdPreview := Copy(CmdPreview, 1, 45) + '...';

  ACanvas.Font.Name  := 'DejaVu Sans Mono';
  ACanvas.Font.Size  := 6;
  ACanvas.Font.Style := [];
  ACanvas.Font.Color := RGBToColor(250, 160, 60);
  ACanvas.Brush.Style := bsClear;
  ACanvas.TextOut(InputR.Left + 6, InputR.Top + 4, CmdPreview);

  // Blinking cursor in input box
  if (FAnimTick mod 30) < 18 then
  begin
    CursorR.Left   := InputR.Left + 6 + ACanvas.TextWidth(CmdPreview) + 2;
    CursorR.Top    := InputR.Top + 3;
    CursorR.Right  := CursorR.Left + 2;
    CursorR.Bottom := InputR.Bottom - 3;
    if CursorR.Right < InputR.Right - 4 then
    begin
      ACanvas.Brush.Style := bsSolid;
      ACanvas.Brush.Color := RGBToColor(250, 124, 20);
      ACanvas.Pen.Color   := RGBToColor(250, 124, 20);
      ACanvas.FillRect(CursorR);
    end;
  end;

  // Undo/Revert icon ↩
  ACanvas.Font.Name  := 'DejaVu Sans';
  ACanvas.Font.Size  := 8;
  ACanvas.Font.Style := [];
  ACanvas.Font.Color := RGBToColor(160, 160, 160);
  ACanvas.Brush.Style := bsClear;
  ACanvas.TextOut(CardR - 22, CardT + 38, '↩');

  // Next row: Manual script (context)
  ACanvas.Font.Name  := 'DejaVu Sans';
  ACanvas.Font.Size  := 6;
  ACanvas.Font.Style := [];
  ACanvas.Font.Color := RGBToColor(150, 150, 150);
  ACanvas.TextOut(CardL + 12, CardT + 62, 'Manual script');
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := RGBToColor(20, 20, 20);
  ACanvas.Pen.Color   := RGBToColor(45, 45, 45);
  ACanvas.RoundRect(CardL + 140, CardT + 59, CardR - 50, CardT + 72, 3, 3);
  ACanvas.Brush.Style := bsClear;
  ACanvas.TextOut(CardR - 44, CardT + 60, '••• 📁');

  // Bouncing guide arrow pointing to Command prefix field
  BounceOff := Round(3 * Sin(FAnimTick * 0.12));
  ArrowX := InputR.Left - 10 + BounceOff;
  ArrowY := (InputR.Top + InputR.Bottom) div 2 - 5;
  ACanvas.Font.Name  := 'DejaVu Sans';
  ACanvas.Font.Size  := 10;
  ACanvas.Font.Color := RGBToColor(250, 124, 20);
  ACanvas.Font.Style := [fsBold];
  ACanvas.Brush.Style := bsClear;
  ACanvas.TextOut(ArrowX, ArrowY, '>');
end;

// Draw modern Bottles Libadwaita Game Settings + Launch Arguments walkthrough
procedure TFinishDialogForm.PaintAnimBottles(ACanvas: TCanvas; AW, AH: Integer);
var
  Phase, FadeAlpha: Integer;
  WW, WH, WL, WT, WR, WB: Integer;
  ML, MT, MR, MB: Integer;
  CancelL, CancelT, CancelW, CancelH: Integer;
  SaveL, SaveT, SaveW, SaveH: Integer;
  InputR, CursorR: TRect;
  CmdPreview: string;
  ArrowX, ArrowY, BounceOff: Integer;
begin
  // Outer background
  ACanvas.Brush.Color := RGBToColor(14, 16, 24);
  ACanvas.Pen.Color   := RGBToColor(14, 16, 24);
  ACanvas.FillRect(Rect(0, 0, AW, AH));

  // --- Background Window: Bottles "Game Settings" ---
  WW := AW - 24;
  WH := AH - 14;
  WL := (AW - WW) div 2;
  WT := (AH - WH) div 2;
  WR := WL + WW;
  WB := WT + WH;

  // Window shadow
  ACanvas.Brush.Color := RGBToColor(0, 0, 0);
  ACanvas.Pen.Color   := RGBToColor(0, 0, 0);
  ACanvas.FillRect(Rect(WL + 4, WT + 4, WR + 4, WB + 4));

  // Window background
  ACanvas.Brush.Color := RGBToColor(30, 30, 34);
  ACanvas.Pen.Color   := RGBToColor(54, 54, 60);
  ACanvas.RoundRect(WL, WT, WR, WB, 8, 8);

  // Header bar: Cancel | Game Settings | Save
  CancelL := WL + 8;
  CancelT := WT + 5;
  CancelW := 42;
  CancelH := 16;
  ACanvas.Brush.Color := RGBToColor(52, 52, 58);
  ACanvas.Pen.Color   := RGBToColor(68, 68, 74);
  ACanvas.RoundRect(CancelL, CancelT, CancelL + CancelW, CancelT + CancelH, 5, 5);
  ACanvas.Brush.Style := bsClear;
  ACanvas.Font.Name   := 'DejaVu Sans';
  ACanvas.Font.Size   := 6;
  ACanvas.Font.Style  := [];
  ACanvas.Font.Color  := RGBToColor(210, 210, 215);
  ACanvas.TextOut(CancelL + 7, CancelT + 2, 'Cancel');

  ACanvas.Font.Size   := 7;
  ACanvas.Font.Style  := [fsBold];
  ACanvas.Font.Color  := RGBToColor(215, 215, 220);
  ACanvas.TextOut(WL + (WW - ACanvas.TextWidth('Game Settings')) div 2, WT + 6, 'Game Settings');

  SaveL := WR - 44;
  SaveT := WT + 5;
  SaveW := 36;
  SaveH := 16;
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := RGBToColor(32, 108, 124);
  ACanvas.Pen.Color   := RGBToColor(43, 138, 157);
  ACanvas.RoundRect(SaveL, SaveT, SaveL + SaveW, SaveT + SaveH, 5, 5);
  ACanvas.Brush.Style := bsClear;
  ACanvas.Font.Size   := 6;
  ACanvas.Font.Style  := [fsBold];
  ACanvas.Font.Color  := clWhite;
  ACanvas.TextOut(SaveL + 8, SaveT + 2, 'Save');

  // Subtle background hint of Game Settings rows ("Launch" -> "Arguments")
  ACanvas.Font.Size   := 6;
  ACanvas.Font.Style  := [fsBold];
  ACanvas.Font.Color  := RGBToColor(125, 128, 136);
  ACanvas.TextOut(WL + 14, WT + 26, 'Launch › Arguments');

  // --- Overlaid Sub-Dialog: "Launch Arguments" ---
  ML := WL + 26;
  MT := WT + 36;
  MR := WR - 26;
  MB := WB - 6;

  // Modal shadow
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := RGBToColor(8, 10, 14);
  ACanvas.Pen.Color   := RGBToColor(8, 10, 14);
  ACanvas.RoundRect(ML + 3, MT + 3, MR + 3, MB + 3, 8, 8);

  // Modal surface
  ACanvas.Brush.Color := RGBToColor(38, 38, 43);
  ACanvas.Pen.Color   := RGBToColor(72, 74, 84);
  ACanvas.RoundRect(ML, MT, MR, MB, 8, 8);

  // Modal header: Cancel | Launch Arguments | Save
  CancelL := ML + 8;
  CancelT := MT + 6;
  CancelW := 42;
  CancelH := 16;
  ACanvas.Brush.Color := RGBToColor(56, 56, 62);
  ACanvas.Pen.Color   := RGBToColor(72, 72, 80);
  ACanvas.RoundRect(CancelL, CancelT, CancelL + CancelW, CancelT + CancelH, 5, 5);
  ACanvas.Brush.Style := bsClear;
  ACanvas.Font.Name   := 'DejaVu Sans';
  ACanvas.Font.Size   := 6;
  ACanvas.Font.Style  := [];
  ACanvas.Font.Color  := RGBToColor(225, 225, 230);
  ACanvas.TextOut(CancelL + 7, CancelT + 2, 'Cancel');

  ACanvas.Font.Size   := 7;
  ACanvas.Font.Style  := [fsBold];
  ACanvas.Font.Color  := clWhite;
  ACanvas.TextOut(ML + ((MR - ML) - ACanvas.TextWidth('Launch Arguments')) div 2, MT + 7, 'Launch Arguments');

  SaveL := MR - 44;
  SaveT := MT + 6;
  SaveW := 36;
  SaveH := 16;
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := RGBToColor(43, 138, 157);
  ACanvas.Pen.Color   := RGBToColor(58, 178, 202);
  ACanvas.RoundRect(SaveL, SaveT, SaveL + SaveW, SaveT + SaveH, 5, 5);
  ACanvas.Brush.Style := bsClear;
  ACanvas.Font.Size   := 6;
  ACanvas.Font.Style  := [fsBold];
  ACanvas.Font.Color  := clWhite;
  ACanvas.TextOut(SaveL + 8, SaveT + 2, 'Save');

  // Section title & description
  ACanvas.Font.Size   := 7;
  ACanvas.Font.Style  := [fsBold];
  ACanvas.Font.Color  := clWhite;
  ACanvas.TextOut(ML + 14, MT + 30, 'Arguments');

  ACanvas.Font.Size   := 6;
  ACanvas.Font.Style  := [];
  ACanvas.Font.Color  := RGBToColor(165, 168, 178);
  ACanvas.TextOut(ML + 14, MT + 44, 'Use %command% to run the game through another program (e.g. bgmod %command%)');

  // Input Box for Launch Arguments
  InputR := Rect(ML + 22, MT + 62, MR - 14, MT + 86);
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := RGBToColor(50, 50, 56);
  ACanvas.Pen.Color   := RGBToColor(70, 72, 80);
  ACanvas.RoundRect(InputR.Left, InputR.Top, InputR.Right, InputR.Bottom, 6, 6);

  // Pulsing highlight border (Bottles teal/cyan)
  Phase := (FAnimTick mod 90);
  if Phase < 45 then
    FadeAlpha := Phase * 5
  else
    FadeAlpha := (90 - Phase) * 5;
  FadeAlpha := Max(40, Min(220, FadeAlpha));

  ACanvas.Brush.Style := bsClear;
  ACanvas.Pen.Color := RGBToColor(
    43 + (FadeAlpha * (80 - 43)) div 255,
    138 + (FadeAlpha * (210 - 138)) div 255,
    157 + (FadeAlpha * (230 - 157)) div 255);
  ACanvas.Pen.Width := 2;
  ACanvas.RoundRect(InputR.Left, InputR.Top, InputR.Right, InputR.Bottom, 6, 6);
  ACanvas.Pen.Width := 1;

  // Command preview inside input box
  CmdPreview := BuildBottlesCommand;
  if CmdPreview = '' then
    CmdPreview := '"/home/user/.local/share/goverlay/bgmod" %command%';
  if Length(CmdPreview) > 54 then
    CmdPreview := Copy(CmdPreview, 1, 51) + '...';

  ACanvas.Font.Name   := 'DejaVu Sans Mono';
  ACanvas.Font.Size   := 6;
  ACanvas.Font.Style  := [];
  ACanvas.Font.Color  := RGBToColor(110, 220, 240);
  ACanvas.Brush.Style := bsClear;
  ACanvas.TextOut(InputR.Left + 8, InputR.Top + 6, CmdPreview);

  // Blinking cursor in input box
  if (FAnimTick mod 30) < 18 then
  begin
    CursorR.Left   := InputR.Left + 8 + ACanvas.TextWidth(CmdPreview) + 2;
    CursorR.Top    := InputR.Top + 5;
    CursorR.Right  := CursorR.Left + 2;
    CursorR.Bottom := InputR.Bottom - 5;
    if CursorR.Right < InputR.Right - 22 then
    begin
      ACanvas.Brush.Style := bsSolid;
      ACanvas.Brush.Color := RGBToColor(58, 178, 202);
      ACanvas.Pen.Color   := RGBToColor(58, 178, 202);
      ACanvas.FillRect(CursorR);
    end;
  end;

  // Pencil edit icon on the right of the input box
  ACanvas.Font.Name   := 'DejaVu Sans';
  ACanvas.Font.Size   := 8;
  ACanvas.Font.Style  := [];
  ACanvas.Font.Color  := RGBToColor(210, 210, 215);
  ACanvas.Brush.Style := bsClear;
  ACanvas.TextOut(InputR.Right - 18, InputR.Top + 5, '✎');

  // Bouncing guide arrow pointing to Arguments input box
  BounceOff := Round(3 * Sin(FAnimTick * 0.12));
  ArrowX := InputR.Left - 12 + BounceOff;
  ArrowY := (InputR.Top + InputR.Bottom) div 2 - 5;
  ACanvas.Font.Name   := 'DejaVu Sans';
  ACanvas.Font.Size   := 10;
  ACanvas.Font.Color  := RGBToColor(58, 178, 202);
  ACanvas.Font.Style  := [fsBold];
  ACanvas.Brush.Style := bsClear;
  ACanvas.TextOut(ArrowX, ArrowY, '>');
end;

// ---------------------------------------------------------------------------
// Divider painter
// ---------------------------------------------------------------------------

procedure TFinishDialogForm.PaintDivider(Sender: TObject);
var
  PB: TPaintBox;
begin
  PB := Sender as TPaintBox;
  PB.Canvas.Pen.Color := RGBToColor(46, 52, 74);
  PB.Canvas.MoveTo(0, 0);
  PB.Canvas.LineTo(PB.Width, 0);
end;

end.
