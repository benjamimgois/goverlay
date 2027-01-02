unit themeunit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Graphics, Controls, StdCtrls, ExtCtrls, Forms, Dialogs, IniFiles, Buttons, ComCtrls, Math,
  IntfGraphics, GraphType, FPImage, configmanager;

type
  TThemeMode = (tmLight, tmDark);
  TUiLabelRole = (lrCardTitle, lrSectionTitle, lrControlLabel, lrMutedHint, lrHighlight, lrStatusOk);
  TOpticalLogoMetric = record
    ImgW: Integer;
    ImgH: Integer;
    ContentW: Integer;
    ContentH: Integer;
  end;

const
  // ── Color Palette Tokens (BGR format) ──────────────────────────────
  DARK_TAB_BG        = $00281A16; // rgb(22, 26, 40)
  DARK_CARD_BG       = $002E1E1A; // rgb(26, 30, 46)
  DARK_CARD_BORDER   = $00342620; // rgb(32, 38, 52)
  DARK_INPUT_BG      = $00482E26; // rgb(38, 46, 72)
  DARK_INPUT_BORDER  = $006C4637; // rgb(55, 70, 108)

  // Dark theme colors
  DarkBackgroundColor = $00281A16; // rgb(22, 26, 40)
  DarkerBackgroundColor = $00232323;
  DarkTextColor = clWhite;

  // Light theme colors
  LightBackgroundColor = clWhite;
  LighterBackgroundColor = $00F5F5F5;
  LightTextColor = clBlack;
  LightBorderColor = $00D0D0D0;
  LightButtonColor = $00E0E0E0;

  // ── Typography Color Tokens ─────────────────────────────────────────
  CLR_TEXT_PRIMARY   = clWhite;   // Title & primary text
  CLR_TEXT_SECONDARY = $00CCAAAA; // Section / Sub-card titles (Cyan-Gray)
  CLR_TEXT_MUTED     = $00AAAAAA; // Secondary hints & muted labels
  CLR_TEXT_HIGHLIGHT = $00F0BE30; // Version tags & key highlights (cyan BGR)
  CLR_TEXT_ACCENT    = $00F0BE30; // Cyan accent
  CLR_TEXT_SUCCESS   = $0066CC44; // Green status

  // ── Typography Scale Tokens ──────────────────────────────────────────
  UI_FONT_FAMILY     = 'Sans';
  FONT_SZ_CARD_HDR   = 10; // Card level 1 title (Bold)
  FONT_SZ_SEC_HDR    = 8;  // Sub-card level 2 title (Bold)
  FONT_SZ_CONTROL    = 9;  // Form controls & labels (Regular)
  FONT_SZ_HINT       = 8;  // Auxiliary hints & badges (Regular)

  // ── Layout Metric Tokens ────────────────────────────────────────────
  LAYOUT_MARGIN      = 4;  // Outer scrollbox margin
  LAYOUT_GAP         = 6;  // Gap between cards & sub-cards
  LAYOUT_PAD         = 12; // Inner card padding
  LAYOUT_HDR_HEIGHT  = 34; // Top card header height
  LAYOUT_ROW_HEIGHT  = 26; // Standard row height for controls
  LAYOUT_BTN_HEIGHT  = 28; // Standard height for buttons
  LAYOUT_COMBO_HEIGHT= 26; // Standard height for comboboxes

var
  CurrentTheme: TThemeMode = tmDark;

/// <summary>
/// Styles a main card panel with background, border, and title header
/// </summary>
procedure StyleMainCard(ACard: TPanel; ATitleLbl: TLabel; const ATitle: string);

/// <summary>
/// Styles a sub-card panel with subtle border and section header
/// </summary>
procedure StyleSubCard(ASubCard: TPanel; AHeaderLbl: TLabel; const ATitle: string);

/// <summary>
/// Styles a label according to its role in the UI hierarchy
/// </summary>
procedure StyleLabel(ALabel: TLabel; ARole: TUiLabelRole);

/// <summary>
/// Measures the rendered pixel width of a TLabel's caption using its active font
/// </summary>
function MeasureLabelWidth(ALabel: TLabel; AMinWidth: Integer = 0; APad: Integer = 4): Integer;

/// <summary>
/// Styles input controls (ComboBox, Edit, SpinEdit)
/// </summary>
procedure StyleInputControl(AControl: TControl);

/// <summary>
/// Styles CheckBoxes and RadioButtons
/// </summary>
procedure StyleToggleControl(AControl: TControl);

/// <summary>
/// Styles Action Buttons (TBitBtn, TSpeedButton)
/// </summary>
procedure StyleActionButton(AButton: TControl);

/// <summary>
/// Applies QSS stylesheet and synchronizes the Qt widget palette
/// (QPaletteButtonText and QPaletteWindowText) for a TBitBtn
/// </summary>
procedure StyleBitBtnTheme(ABtn: TBitBtn; ATextColor: TColor; ABgColor: TColor);

/// <summary>
/// Applies QSS stylesheet and synchronizes palette for dual-state segmented pill format buttons
/// </summary>
procedure StyleSegmentedFormatBtn(ABtn: TBitBtn);

/// <summary>
/// Renders a two-option segmented pill glyph, highlighting the active side
/// </summary>
procedure SetSegmentedPillGlyph(ABtn: TBitBtn; const ALeftText, ARightText: string; AActiveIndex: Integer);

/// <summary>
/// Returns the Active-group QPaletteButtonText colour currently set on the Qt
/// widget of a TBitBtn (used to verify palette synchronisation). Returns
/// clNone when the widget handle or palette is unavailable.
/// </summary>
function GetBitBtnButtonTextColor(ABtn: TBitBtn): TColor;

/// <summary>
/// Recursively applies dark theme colors to all controls in a form
/// </summary>
/// <param name="AControl">The parent control to apply dark theme to</param>
procedure ApplyDarkTheme(AControl: TWinControl);

/// <summary>
/// Recursively applies light theme colors to all controls in a form
/// </summary>
/// <param name="AControl">The parent control to apply light theme to</param>
procedure ApplyLightTheme(AControl: TWinControl);

/// <summary>
/// Applies the specified theme to a control
/// </summary>
/// <param name="AControl">The control to apply theme to</param>
/// <param name="ATheme">The theme to apply (tmLight or tmDark)</param>
procedure ApplyTheme(AControl: TWinControl; ATheme: TThemeMode);

/// <summary>Monotonic revision incremented whenever ApplyTheme runs; used by tab theme caches.</summary>
function GetThemeRevision: Integer;

/// <summary>
/// Toggles between light and dark theme
/// </summary>
/// <param name="AControl">The control to toggle theme on</param>
/// <returns>The new theme mode</returns>
function ToggleTheme(AControl: TWinControl): TThemeMode;

/// <summary>
/// Saves theme preference to config file
/// </summary>
/// <param name="ATheme">The theme to save</param>
procedure SaveThemePreference(ATheme: TThemeMode);

/// <summary>
/// Loads theme preference from config file
/// </summary>
/// <returns>The saved theme mode, or tmDark if not found</returns>
function LoadThemePreference: TThemeMode;

/// <summary>
/// Saves the last selected OptiScaler GPU driver preference
/// </summary>
/// <param name="ADriver">'nvidia' or 'mesa'</param>
procedure SaveOptiScalerDriverPreference(const ADriver: string);

/// <summary>
/// Loads the last selected OptiScaler GPU driver preference
/// </summary>
/// <returns>'nvidia', 'mesa', or empty string if not set</returns>
function LoadOptiScalerDriverPreference: string;

/// <summary>
/// Gets the config file path
/// </summary>
function GetConfigFilePath: string;

/// <summary>
/// Detects if the application is running on GNOME
/// </summary>
/// <returns>True if running on GNOME, False otherwise</returns>
function IsGNOMEDesktop: Boolean;

/// <summary>
/// Centers a form on the screen
/// </summary>
/// <param name="AForm">The form to center</param>
procedure CenterFormOnScreen(AForm: TForm);

/// <summary>
/// Returns the modern semitransparent scrollbar QSS shared across the application
/// </summary>
/// <returns>The QSS stylesheet string</returns>
function GetModernScrollBarStylesheet: WideString;

/// <summary>
/// Applies modern semitransparent scrollbar styling (QSS) to a control
/// </summary>
/// <param name="AWinControl">The wincontrol to apply scrollbar QSS to</param>
procedure ApplyModernScrollBarStylesheet(AWinControl: TWinControl);

/// <summary>
/// Returns the modern QSS stylesheet for QComboBox with custom sleek chevron arrow
/// </summary>
function GetComboBoxStyleSheet(AIsDark: Boolean): string;

/// <summary>
/// Returns the modern QSS stylesheet for QSpinBox/QDoubleSpinBox with custom sleek chevron stepper buttons
/// </summary>
function GetSpinBoxStyleSheet(AIsDark: Boolean): string;

/// <summary>
/// Returns the theme-aware QSS stylesheet for QTabBar / QTabWidget::pane
/// </summary>
function GetTabBarStyleSheet(AIsDark: Boolean): string;

/// <summary>
/// Paints a rounded selectable card (Frame Limiter preset style) with Dark/Light theme support
/// </summary>
procedure PaintSelectableCard(APanel: TPanel; AIsActive: Boolean);

/// <summary>
/// Measures the non-transparent content bounding box of a PNG graphic (Alpha > 0)
/// </summary>
procedure MeasurePngOpaqueSize(APng: TPortableNetworkGraphic; out AContentW, AContentH: Integer);

/// <summary>
/// Computes aspect-ratio-preserving logo dimensions balanced by optical area sqrt(w*h)
/// </summary>
procedure CalcOpticalLogoSize(AImgW, AImgH, AContentW, AContentH, AMaxW, AMaxH: Integer;
  out OutW, OutH: Integer; ATargetOptical: Double = 72.0);

/// <summary>
/// Applies the theme-aware QTabBar / QTabWidget::pane stylesheet to a TPageControl
/// </summary>
procedure ApplyTabBarStyleSheet(APageControl: TPageControl; AIsDark: Boolean);

implementation

uses
  {$IFDEF LCLqt6}
  qt6,
  {$ELSE}
  qt5,
  {$ENDIF}
  qtwidgets, qtobjects, bgmod_resources;

function GetArrowIconPath(const AFileName: string): string;
var
  P: string;
begin
  P := GetAppBaseDir + 'assets/icons/' + AFileName;
  if not FileExists(P) then
    P := 'assets/icons/' + AFileName;
  Result := StringReplace(P, '\', '/', [rfReplaceAll]);
end;

function GetComboBoxStyleSheet(AIsDark: Boolean): string;
var
  IconDown: string;
begin
  if AIsDark then
  begin
    IconDown := GetArrowIconPath('combo_arrow_down.png');
    Result :=
      'QComboBox { background-color: rgb(38,46,72); color: rgb(255,255,255); ' +
      'border: 1px solid rgb(55,70,108); border-radius: 4px; padding: 2px 24px 2px 10px; min-height: 23px; } ' +
      'QComboBox:hover { border: 1px solid rgb(80,110,170); } ' +
      'QComboBox:focus { border: 1px solid rgb(48,190,240); } ' +
      'QComboBox:disabled { background-color: rgb(28,34,54); color: rgb(100,110,130); } ' +
      'QComboBox::drop-down { subcontrol-origin: padding; subcontrol-position: top right; width: 22px; border-left: none; border-top-right-radius: 4px; border-bottom-right-radius: 4px; } ' +
      'QComboBox::down-arrow { image: url(''' + IconDown + '''); width: 12px; height: 12px; } ' +
      'QComboBox QAbstractItemView { background-color: rgb(28,36,60); color: rgb(255,255,255); selection-background-color: rgb(50,90,175); border: 1px solid rgb(55,70,108); }';
  end
  else
    Result := 'QComboBox { background-color: rgb(255,255,255); color: rgb(0,0,0); border: 1px solid rgb(200,200,200); border-radius: 4px; padding: 2px 6px; min-height: 23px; }';
end;

function GetSpinBoxStyleSheet(AIsDark: Boolean): string;
var
  IconUp, IconDown: string;
begin
  if AIsDark then
  begin
    IconUp := GetArrowIconPath('spin_arrow_up.png');
    IconDown := GetArrowIconPath('spin_arrow_down.png');
    Result :=
      'QSpinBox, QDoubleSpinBox, QAbstractSpinBox { background-color: rgb(38,46,72); color: rgb(255,255,255); ' +
      'border: 1px solid rgb(55,70,108); border-radius: 4px; padding-left: 6px; padding-right: 20px; padding-top: 2px; padding-bottom: 2px; } ' +
      'QSpinBox:hover, QDoubleSpinBox:hover, QAbstractSpinBox:hover { border: 1px solid rgb(80,110,170); } ' +
      'QSpinBox:focus, QDoubleSpinBox:focus, QAbstractSpinBox:focus { border: 1px solid rgb(48,190,240); } ' +
      'QSpinBox:disabled, QDoubleSpinBox:disabled, QAbstractSpinBox:disabled { background-color: rgb(28,34,54); color: rgb(100,110,130); } ' +
      'QSpinBox::up-button, QDoubleSpinBox::up-button, QAbstractSpinBox::up-button { subcontrol-origin: border; subcontrol-position: top right; width: 18px; border-left: 1px solid rgb(55,70,108); border-bottom: 1px solid rgb(55,70,108); border-top-right-radius: 4px; background: transparent; } ' +
      'QSpinBox::up-button:hover, QDoubleSpinBox::up-button:hover, QAbstractSpinBox::up-button:hover { background-color: rgb(50,62,96); } ' +
      'QSpinBox::up-button:pressed, QDoubleSpinBox::up-button:pressed, QAbstractSpinBox::up-button:pressed { background-color: rgb(28,34,54); } ' +
      'QSpinBox::down-button, QDoubleSpinBox::down-button, QAbstractSpinBox::down-button { subcontrol-origin: border; subcontrol-position: bottom right; width: 18px; border-left: 1px solid rgb(55,70,108); border-bottom-right-radius: 4px; background: transparent; } ' +
      'QSpinBox::down-button:hover, QDoubleSpinBox::down-button:hover, QAbstractSpinBox::down-button:hover { background-color: rgb(50,62,96); } ' +
      'QSpinBox::down-button:pressed, QDoubleSpinBox::down-button:pressed, QAbstractSpinBox::down-button:pressed { background-color: rgb(28,34,54); } ' +
      'QSpinBox::up-arrow, QDoubleSpinBox::up-arrow, QAbstractSpinBox::up-arrow { image: url(''' + IconUp + '''); width: 9px; height: 9px; } ' +
      'QSpinBox::down-arrow, QDoubleSpinBox::down-arrow, QAbstractSpinBox::down-arrow { image: url(''' + IconDown + '''); width: 9px; height: 9px; }';
  end
  else
    Result := 'QSpinBox, QDoubleSpinBox, QAbstractSpinBox { border: 1px solid rgb(200,200,200); border-radius: 4px; padding: 2px 6px; }';
end;

function GetTabBarStyleSheet(AIsDark: Boolean): string;
begin
  if AIsDark then
    Result := 'QTabBar { background: rgb(22,26,40); } ' +
              'QTabBar::tab { background: rgb(22,26,40); color: rgb(130,140,165); ' +
              'padding: 8px 16px; border: none; ' +
              'border-bottom: 2px solid transparent; ' +
              'font-size: 12px; font-weight: bold; } ' +
              'QTabBar::tab:selected { color: rgb(220,230,255); border-bottom: 2px solid rgb(48,190,240); } ' +
              'QTabBar::tab:hover:!selected { background: rgb(30,36,58); color: rgb(180,192,215); } ' +
              'QTabWidget::pane { border: none; background: rgb(22,26,40); }'
  else
    Result := 'QTabBar { background: rgb(245,246,248); } ' +
              'QTabBar::tab { background: rgb(245,246,248); color: rgb(90,95,105); ' +
              'padding: 8px 16px; border: none; ' +
              'border-bottom: 2px solid transparent; ' +
              'font-size: 12px; font-weight: bold; } ' +
              'QTabBar::tab:selected { color: rgb(0,0,0); border-bottom: 2px solid rgb(0,120,215); } ' +
              'QTabBar::tab:hover:!selected { background: rgb(232,234,238); } ' +
              'QTabWidget::pane { border: none; background: rgb(255,255,255); }';
end;

procedure ApplyTabBarStyleSheet(APageControl: TPageControl; AIsDark: Boolean);
var
  SS: WideString;
  Wdgt: QWidgetH;
begin
  if not Assigned(APageControl) then Exit;
  if not APageControl.HandleAllocated then
    APageControl.HandleNeeded;
  if not APageControl.HandleAllocated then Exit;

  Wdgt := TQtWidget(APageControl.Handle).Widget;
  if Wdgt = nil then Exit;

  SS := WideString(GetTabBarStyleSheet(AIsDark));
  QWidget_setStyleSheet(Wdgt, @SS);
end;

function ColorToRGBString(AColor: TColor): string;
var
  RGBVal: Longint;
begin
  RGBVal := ColorToRGB(AColor);
  Result := Format('rgb(%d,%d,%d)', [Red(RGBVal), Green(RGBVal), Blue(RGBVal)]);
end;

function GetConfigFilePath: string;
begin
  Result := IncludeTrailingPathDelimiter(TConfigManager.GetGoverlayFolder) +
            'goverlay.conf';
end;

function IsGNOMEDesktop: Boolean;
var
  DesktopEnv, CurrentDesktop: string;
begin
  Result := False;

  // Check XDG_CURRENT_DESKTOP environment variable
  CurrentDesktop := UpperCase(GetEnvironmentVariable('XDG_CURRENT_DESKTOP'));
  if (Pos('GNOME', CurrentDesktop) > 0) or
     (Pos('UNITY', CurrentDesktop) > 0) or
     (Pos('PANTHEON', CurrentDesktop) > 0) then
  begin
    Result := True;
    Exit;
  end;

  // Fallback: Check DESKTOP_SESSION
  DesktopEnv := UpperCase(GetEnvironmentVariable('DESKTOP_SESSION'));
  if (Pos('GNOME', DesktopEnv) > 0) or
     (Pos('UNITY', DesktopEnv) > 0) or
     (Pos('PANTHEON', DesktopEnv) > 0) then
  begin
    Result := True;
  end;
end;

function GetModernScrollBarStylesheet: WideString;
var
  HandleNormal, HandleHover, HandlePressed: string;
begin
  if CurrentTheme = tmLight then
  begin
    HandleNormal  := 'rgba(15, 23, 42, 0.25)';
    HandleHover   := 'rgba(15, 23, 42, 0.45)';
    HandlePressed := 'rgba(15, 23, 42, 0.65)';
  end
  else
  begin
    HandleNormal  := 'rgba(255, 255, 255, 0.25)';
    HandleHover   := 'rgba(255, 255, 255, 0.5)';
    HandlePressed := 'rgba(255, 255, 255, 0.75)';
  end;
  Result :=
    'QScrollBar:vertical { border: none; background: transparent; width: 6px; margin: 0px; } ' +
    'QScrollBar::handle:vertical { background: ' + HandleNormal + '; min-height: 20px; border-radius: 3px; } ' +
    'QScrollBar::handle:vertical:hover { background: ' + HandleHover + '; } ' +
    'QScrollBar::handle:vertical:pressed { background: ' + HandlePressed + '; } ' +
    'QScrollBar::sub-line:vertical, QScrollBar::add-line:vertical { border: none; background: none; height: 0px; } ' +
    'QScrollBar::add-page:vertical, QScrollBar::sub-page:vertical { background: none; } ' +
    'QScrollBar:horizontal { border: none; background: transparent; height: 6px; margin: 0px; } ' +
    'QScrollBar::handle:horizontal { background: ' + HandleNormal + '; min-width: 20px; border-radius: 3px; } ' +
    'QScrollBar::handle:horizontal:hover { background: ' + HandleHover + '; } ' +
    'QScrollBar::sub-line:horizontal, QScrollBar::add-line:horizontal { border: none; background: none; width: 0px; } ' +
    'QScrollBar::add-page:horizontal, QScrollBar::sub-page:horizontal { background: none; } ' +
    'QScrollBar::corner { background: transparent; border: none; }';
end;

procedure ApplyModernScrollBarStylesheet(AWinControl: TWinControl);
var
  SS: WideString;
begin
  if not Assigned(AWinControl) then Exit;
  if not AWinControl.HandleAllocated then
    AWinControl.HandleNeeded;
  if not AWinControl.HandleAllocated then Exit;

  SS := GetModernScrollBarStylesheet;
  QWidget_setStyleSheet(TQtWidget(AWinControl.Handle).Widget, @SS);
end;

procedure DoApplyTheme(AControl: TWinControl; ATheme: TThemeMode);
var
  i, j: Integer;
  ctrl: TControl;
  BgColor, TextColor, BtnColor: TColor;
  SS: WideString;
begin
  if ATheme = tmDark then
  begin
    BgColor := DarkBackgroundColor;
    TextColor := DarkTextColor;
    BtnColor := DarkBackgroundColor;
  end
  else
  begin
    BgColor := LightBackgroundColor;
    TextColor := LightTextColor;
    BtnColor := LightButtonColor;
  end;

  if AControl is TForm then
  begin
    TForm(AControl).Color := BgColor;
    ApplyModernScrollBarStylesheet(AControl);
  end;

  for i := 0 to AControl.ControlCount - 1 do
  begin
    ctrl := AControl.Controls[i];

    // Skip controls marked to preserve their custom colors / styling
    if ctrl.Tag = 9999 then
      Continue;

    if ctrl is TScrollBox then
    begin
      if ctrl is TWinControl then
      begin
        ApplyModernScrollBarStylesheet(TWinControl(ctrl));
        DoApplyTheme(TWinControl(ctrl), ATheme);
      end;
    end
    else if ctrl is TMemo then
    begin
      TMemo(ctrl).Font.Color := TextColor;
      if ATheme = tmDark then
        TMemo(ctrl).Color := DarkerBackgroundColor
      else
        TMemo(ctrl).Color := LightBackgroundColor;
      if ctrl is TWinControl then
        ApplyModernScrollBarStylesheet(TWinControl(ctrl));
    end
    else if ctrl is TComboBox then
    begin
      TComboBox(ctrl).Font.Color := TextColor;
      if ATheme = tmDark then
        TComboBox(ctrl).Color := DarkerBackgroundColor
      else
        TComboBox(ctrl).Color := LightBackgroundColor;
    end
    else if ctrl is TEdit then
    begin
      if (ctrl.Name = 'commandEdit') or (ctrl.Name = 'customcommandEdit') then
      begin
        TEdit(ctrl).Font.Color := clWhite;
        TEdit(ctrl).Color := clBlack;
      end
      else if (ATheme = tmLight) and (ctrl.Name = 'logfolderEdit') then
      begin
        TEdit(ctrl).Font.Color := LightTextColor;
        TEdit(ctrl).Color := LighterBackgroundColor;
      end
      else
      begin
        TEdit(ctrl).Font.Color := TextColor;
        if ATheme = tmDark then
          TEdit(ctrl).Color := DarkerBackgroundColor
        else
          TEdit(ctrl).Color := LightBackgroundColor;
      end;
      if TEdit(ctrl).HandleAllocated then
      begin
        SS := WideString('QLineEdit { background-color: ' + ColorToRGBString(TEdit(ctrl).Color) +
              '; color: ' + ColorToRGBString(TEdit(ctrl).Font.Color) + '; }');
        QWidget_setStyleSheet(TQtWidget(TEdit(ctrl).Handle).Widget, @SS);
      end;
    end
    else if ctrl is TLabel then
      TLabel(ctrl).Font.Color := TextColor
    else if ctrl is TCheckBox then
      TCheckBox(ctrl).Font.Color := TextColor
    else if ctrl is TRadioButton then
      TRadioButton(ctrl).Font.Color := TextColor
    else if ctrl is TCheckGroup then
    begin
      TCheckGroup(ctrl).Font.Color := TextColor;
      TCheckGroup(ctrl).Color := BgColor;
      if TCheckGroup(ctrl) is TWinControl then
        DoApplyTheme(TWinControl(ctrl), ATheme);
    end
    else if ctrl is TRadioGroup then
    begin
      TRadioGroup(ctrl).Font.Color := TextColor;
      TRadioGroup(ctrl).Color := BgColor;
    end
    else if ctrl is TPanel then
    begin
      if ctrl.Tag <> 9999 then
      begin
        if ATheme = tmDark then
        begin
          TPanel(ctrl).Color := BgColor;
          TPanel(ctrl).Font.Color := TextColor;
        end
        else
        begin
          TPanel(ctrl).Color := LighterBackgroundColor;
          TPanel(ctrl).Font.Color := TextColor;
        end;
      end;
      if (ctrl.Name = 'mangobarPanel') or (ctrl.Name = 'goverlaybarPanel') then
        TPanel(ctrl).BevelOuter := bvNone;
      if TPanel(ctrl) is TWinControl then
        DoApplyTheme(TWinControl(ctrl), ATheme);
    end
    else if ctrl is TBitBtn then
    begin
      if (ctrl.Name = 'saveBitBtn') or
         (ctrl.Name = 'hubApplyBitBtn') or
         (ctrl.Name = 'gupdateBitBtn') or
         (ctrl.Name = 'updateBitBtn') then
        Continue;
      StyleBitBtnTheme(TBitBtn(ctrl), TextColor, BtnColor);
    end
    else if ctrl is TSpeedButton then
      TSpeedButton(ctrl).Font.Color := TextColor
    else if ctrl is TColorButton then
      TColorButton(ctrl).Color := BgColor
    else if ctrl is TListBox then
    begin
      if ATheme = tmDark then
        TListBox(ctrl).Color := DarkerBackgroundColor
      else
        TListBox(ctrl).Color := LightBackgroundColor;
      TListBox(ctrl).Font.Color := TextColor;
      if ctrl is TWinControl then
        ApplyModernScrollBarStylesheet(TWinControl(ctrl));
    end
    else if ctrl is TListView then
    begin
      if ATheme = tmDark then
        TListView(ctrl).Color := DarkerBackgroundColor
      else
        TListView(ctrl).Color := LightBackgroundColor;
      TListView(ctrl).Font.Color := TextColor;
      if ctrl is TWinControl then
        ApplyModernScrollBarStylesheet(TWinControl(ctrl));
    end
    else if ctrl is TButton then
    begin
      if ATheme = tmDark then
        TButton(ctrl).Color := BgColor
      else
        TButton(ctrl).Color := LighterBackgroundColor;
      TButton(ctrl).Font.Color := TextColor;
    end
    else if ctrl is TTrackBar then
    begin
      TTrackBar(ctrl).TickStyle := tsNone;
      if TTrackBar(ctrl).HandleAllocated then
      begin
        if ATheme = tmDark then
          SS := 'QSlider::groove:horizontal { height: 6px; background: rgb(38,46,72); border-radius: 3px; } ' +
                'QSlider::sub-page:horizontal { background: rgb(48,190,240); border-radius: 3px; } ' +
                'QSlider::handle:horizontal { background: rgb(220,225,240); border: 1px solid rgb(48,190,240); width: 14px; margin-top: -4px; margin-bottom: -4px; border-radius: 7px; } ' +
                'QSlider::handle:horizontal:hover { background: rgb(255,255,255); } ' +
                'QSlider::groove:vertical { width: 6px; background: rgb(38,46,72); border-radius: 3px; } ' +
                'QSlider::add-page:vertical { background: rgb(48,190,240); border-radius: 3px; } ' +
                'QSlider::handle:vertical { background: rgb(220,225,240); border: 1px solid rgb(48,190,240); height: 14px; margin-left: -4px; margin-right: -4px; border-radius: 7px; } ' +
                'QSlider::handle:vertical:hover { background: rgb(255,255,255); }'
        else
          SS := 'QSlider::groove:horizontal { height: 6px; background: rgb(220,220,220); border-radius: 3px; } ' +
                'QSlider::sub-page:horizontal { background: rgb(0,120,215); border-radius: 3px; } ' +
                'QSlider::handle:horizontal { background: rgb(255,255,255); border: 1px solid rgb(180,180,180); width: 14px; margin-top: -4px; margin-bottom: -4px; border-radius: 7px; } ' +
                'QSlider::handle:horizontal:hover { background: rgb(240,240,240); } ' +
                'QSlider::groove:vertical { width: 6px; background: rgb(220,220,220); border-radius: 3px; } ' +
                'QSlider::add-page:vertical { background: rgb(0,120,215); border-radius: 3px; } ' +
                'QSlider::handle:vertical { background: rgb(255,255,255); border: 1px solid rgb(180,180,180); height: 14px; margin-left: -4px; margin-right: -4px; border-radius: 7px; } ' +
                'QSlider::handle:vertical:hover { background: rgb(240,240,240); }';
        QWidget_setStyleSheet(TQtWidget(TTrackBar(ctrl).Handle).Widget, @SS);
      end;
    end
    else if ctrl is TPageControl then
    begin
      for j := 0 to TPageControl(ctrl).PageCount - 1 do
      begin
        if IsGNOMEDesktop then
        begin
          TPageControl(ctrl).Pages[j].Font.Color := clDefault;
          TPageControl(ctrl).Pages[j].ParentFont := False;
        end
        else
          TPageControl(ctrl).Pages[j].Font.Color := TextColor;
      end;
      DoApplyTheme(TWinControl(ctrl), ATheme);
    end
    else if ctrl is TTabSheet then
    begin
      if IsGNOMEDesktop then
      begin
        TTabSheet(ctrl).Font.Color := clDefault;
        TTabSheet(ctrl).ParentFont := False;
      end
      else
        TTabSheet(ctrl).Font.Color := TextColor;
      if TTabSheet(ctrl) is TWinControl then
        DoApplyTheme(TWinControl(ctrl), ATheme);
    end
    else if ctrl is TWinControl then
      DoApplyTheme(TWinControl(ctrl), ATheme);
  end;
end;

procedure ApplyDarkTheme(AControl: TWinControl);
begin
  DoApplyTheme(AControl, tmDark);
end;

procedure ApplyLightTheme(AControl: TWinControl);
begin
  DoApplyTheme(AControl, tmLight);
end;

var
  GThemeRevision: Integer = 0;

function GetThemeRevision: Integer;
begin
  Result := GThemeRevision;
end;

procedure ApplyTheme(AControl: TWinControl; ATheme: TThemeMode);
begin
  CurrentTheme := ATheme;
  Inc(GThemeRevision);

  case ATheme of
    tmLight: ApplyLightTheme(AControl);
    tmDark: ApplyDarkTheme(AControl);
  end;

  // Refresh the control to show changes
  if AControl is TForm then
    TForm(AControl).Invalidate;
end;

function ToggleTheme(AControl: TWinControl): TThemeMode;
begin
  // Toggle between light and dark
  if CurrentTheme = tmDark then
    Result := tmLight
  else
    Result := tmDark;

  // Apply the new theme
  ApplyTheme(AControl, Result);

  // Save preference
  SaveThemePreference(Result);
end;

procedure SaveThemePreference(ATheme: TThemeMode);
var
  IniFile: TIniFile;
  ConfigPath: string;
  ConfigDir: string;
begin
  try
    ConfigPath := GetConfigFilePath;
    ConfigDir := ExtractFilePath(ConfigPath);

    // Create config directory if it doesn't exist
    if not DirectoryExists(ConfigDir) then
      ForceDirectories(ConfigDir);

    IniFile := TIniFile.Create(ConfigPath);
    try
      if ATheme = tmLight then
        IniFile.WriteString('Appearance', 'Theme', 'light')
      else
        IniFile.WriteString('Appearance', 'Theme', 'dark');
    finally
      IniFile.Free;
    end;
  except
    // Silently fail if we can't save the preference
  end;
end;

function LoadThemePreference: TThemeMode;
var
  IniFile: TIniFile;
  ConfigPath: string;
  ThemeStr: string;
begin
  Result := tmDark;  // Default to dark theme

  try
    ConfigPath := GetConfigFilePath;

    if FileExists(ConfigPath) then
    begin
      IniFile := TIniFile.Create(ConfigPath);
      try
        ThemeStr := IniFile.ReadString('Appearance', 'Theme', 'dark');
        if ThemeStr = 'light' then
          Result := tmLight
        else
          Result := tmDark;
      finally
        IniFile.Free;
      end;
    end;
  except
    // Return default if we can't load
    Result := tmDark;
  end;

  CurrentTheme := Result;
end;

procedure CenterFormOnScreen(AForm: TForm);
begin
  AForm.Left := (Screen.Width - AForm.Width) div 2;
  AForm.Top := (Screen.Height - AForm.Height) div 2;
end;

procedure SaveOptiScalerDriverPreference(const ADriver: string);
var
  IniFile: TIniFile;
  ConfigPath: string;
  ConfigDir: string;
begin
  try
    ConfigPath := GetConfigFilePath;
    ConfigDir := ExtractFilePath(ConfigPath);

    if not DirectoryExists(ConfigDir) then
      ForceDirectories(ConfigDir);

    IniFile := TIniFile.Create(ConfigPath);
    try
      IniFile.WriteString('OptiScaler', 'GpuDriver', LowerCase(ADriver));
    finally
      IniFile.Free;
    end;
  except
    // Silently fail if we can't save the preference
  end;
end;

procedure StyleMainCard(ACard: TPanel; ATitleLbl: TLabel; const ATitle: string);
begin
  if not Assigned(ACard) then Exit;
  ACard.BevelOuter := bvNone;
  ACard.BorderStyle := bsNone;
  if CurrentTheme = tmDark then
    ACard.Color := DARK_CARD_BG
  else
    ACard.Color := LightBackgroundColor;

  if Assigned(ATitleLbl) then
  begin
    ATitleLbl.Caption := ATitle;
    ATitleLbl.Font.Name := UI_FONT_FAMILY;
    ATitleLbl.Font.Size := FONT_SZ_CARD_HDR;
    ATitleLbl.Font.Style := [fsBold];
    if CurrentTheme = tmDark then
      ATitleLbl.Font.Color := CLR_TEXT_PRIMARY
    else
      ATitleLbl.Font.Color := LightTextColor;
    ATitleLbl.AutoSize := True;
    ATitleLbl.Transparent := True;
    ATitleLbl.SetBounds(12, 8, 200, 22);
  end;
end;

procedure StyleSubCard(ASubCard: TPanel; AHeaderLbl: TLabel; const ATitle: string);
begin
  if not Assigned(ASubCard) then Exit;
  ASubCard.BevelOuter := bvNone;
  ASubCard.BorderStyle := bsNone;
  if CurrentTheme = tmDark then
    ASubCard.Color := DARK_CARD_BG
  else
    ASubCard.Color := LightBackgroundColor;

  if Assigned(AHeaderLbl) then
  begin
    AHeaderLbl.Caption := ATitle;
    AHeaderLbl.Font.Name := UI_FONT_FAMILY;
    AHeaderLbl.Font.Size := FONT_SZ_SEC_HDR;
    AHeaderLbl.Font.Style := [fsBold];
    if CurrentTheme = tmDark then
      AHeaderLbl.Font.Color := CLR_TEXT_SECONDARY
    else
      AHeaderLbl.Font.Color := LightTextColor;
    AHeaderLbl.AutoSize := True;
    AHeaderLbl.Transparent := True;
    AHeaderLbl.SetBounds(10, 6, Max(100, ASubCard.Width - 20), 16);
  end;
end;

procedure StyleLabel(ALabel: TLabel; ARole: TUiLabelRole);
begin
  if not Assigned(ALabel) then Exit;
  ALabel.Font.Name := UI_FONT_FAMILY;
  case ARole of
    lrCardTitle:
      begin
        ALabel.Font.Size := FONT_SZ_CARD_HDR;
        ALabel.Font.Style := [fsBold];
        if CurrentTheme = tmDark then ALabel.Font.Color := CLR_TEXT_PRIMARY else ALabel.Font.Color := LightTextColor;
      end;
    lrSectionTitle:
      begin
        ALabel.Font.Size := FONT_SZ_SEC_HDR;
        ALabel.Font.Style := [fsBold];
        if CurrentTheme = tmDark then ALabel.Font.Color := CLR_TEXT_SECONDARY else ALabel.Font.Color := LightTextColor;
      end;
    lrControlLabel:
      begin
        ALabel.Font.Size := FONT_SZ_CONTROL;
        ALabel.Font.Style := [];
        if CurrentTheme = tmDark then ALabel.Font.Color := CLR_TEXT_MUTED else ALabel.Font.Color := LightTextColor;
      end;
    lrMutedHint:
      begin
        ALabel.Font.Size := FONT_SZ_HINT;
        ALabel.Font.Style := [];
        if CurrentTheme = tmDark then ALabel.Font.Color := CLR_TEXT_MUTED else ALabel.Font.Color := LightTextColor;
      end;
    lrHighlight:
      begin
        ALabel.Font.Size := FONT_SZ_CONTROL;
        ALabel.Font.Style := [];
        if CurrentTheme = tmDark then ALabel.Font.Color := CLR_TEXT_HIGHLIGHT else ALabel.Font.Color := LightTextColor;
      end;
    lrStatusOk:
      begin
        ALabel.Font.Size := FONT_SZ_CONTROL;
        ALabel.Font.Style := [fsBold];
        if CurrentTheme = tmDark then ALabel.Font.Color := CLR_TEXT_SUCCESS else ALabel.Font.Color := clGreen;
      end;
  end;
end;

function MeasureLabelWidth(ALabel: TLabel; AMinWidth: Integer = 0; APad: Integer = 4): Integer;
begin
  Result := AMinWidth;
  if not Assigned(ALabel) then Exit;
  if ALabel.Caption = '' then Exit;
  ALabel.Canvas.Font.Assign(ALabel.Font);
  Result := Max(AMinWidth, ALabel.Canvas.TextWidth(ALabel.Caption) + APad);
end;

procedure StyleInputControl(AControl: TControl);
var
  SS: WideString;
begin
  if not Assigned(AControl) then Exit;
  AControl.Font.Name := UI_FONT_FAMILY;
  AControl.Font.Size := FONT_SZ_CONTROL;
  if CurrentTheme = tmDark then
  begin
    AControl.Color := DARK_INPUT_BG;
    AControl.Font.Color := CLR_TEXT_PRIMARY;
  end
  else
  begin
    AControl.Color := LightBackgroundColor;
    AControl.Font.Color := LightTextColor;
  end;

  if (AControl is TWinControl) and TWinControl(AControl).HandleAllocated then
  begin
    if CurrentTheme = tmDark then
      SS := WideString(GetComboBoxStyleSheet(True) + ' ' + GetSpinBoxStyleSheet(True) + ' ' +
            'QLineEdit { background-color: rgb(38,46,72); color: rgb(255,255,255); border: 1px solid rgb(55,70,108); border-radius: 4px; padding: 2px 6px; }')
    else
      SS := WideString(GetComboBoxStyleSheet(False) + ' ' + GetSpinBoxStyleSheet(False) + ' ' +
            'QLineEdit { border: 1px solid rgb(200,200,200); border-radius: 4px; padding: 2px 6px; }');
    QWidget_setStyleSheet(TQtWidget(TWinControl(AControl).Handle).Widget, @SS);
  end;
end;

procedure StyleToggleControl(AControl: TControl);
begin
  if not Assigned(AControl) then Exit;
  AControl.Font.Name := UI_FONT_FAMILY;
  AControl.Font.Size := FONT_SZ_CONTROL;
  if AControl is TCheckBox then
  begin
    TCheckBox(AControl).ParentColor := True;
    if CurrentTheme = tmDark then
      TCheckBox(AControl).Font.Color := CLR_TEXT_PRIMARY
    else
      TCheckBox(AControl).Font.Color := LightTextColor;
  end;
  if AControl is TRadioButton then
  begin
    TRadioButton(AControl).ParentColor := True;
    if CurrentTheme = tmDark then
      TRadioButton(AControl).Font.Color := CLR_TEXT_PRIMARY
    else
      TRadioButton(AControl).Font.Color := LightTextColor;
  end;
end;

procedure StyleActionButton(AButton: TControl);
var
  SS: WideString;
begin
  if not Assigned(AButton) then Exit;
  AButton.Font.Name := UI_FONT_FAMILY;
  AButton.Font.Size := FONT_SZ_CONTROL;
  if CurrentTheme = tmDark then
  begin
    AButton.Color := DARK_INPUT_BG;
    AButton.Font.Color := CLR_TEXT_PRIMARY;
    if (AButton is TWinControl) and TWinControl(AButton).HandleAllocated then
    begin
      SS := 'QPushButton, QToolButton { background-color: rgb(38,46,72); color: rgb(255,255,255); border: 1px solid rgb(55,70,108); border-radius: 4px; padding: 3px 8px; } ' +
            'QPushButton:hover, QToolButton:hover { background-color: rgb(50,62,96); border: 1px solid rgb(80,110,170); } ' +
            'QPushButton:pressed, QToolButton:pressed { background-color: rgb(28,34,54); } ' +
            'QPushButton:disabled, QToolButton:disabled { background-color: rgb(28,34,54); color: rgb(100,110,130); border: 1px solid rgb(40,48,70); }';
      QWidget_setStyleSheet(TQtWidget(TWinControl(AButton).Handle).Widget, @SS);
    end;
  end
  else
  begin
    AButton.Color := LightButtonColor;
    AButton.Font.Color := LightTextColor;
  end;
end;

function QtPaletteColorStr(Pal: QPaletteH; AGroup: QPaletteColorGroup; ARole: QPaletteColorRole): string;
var
  QCRead: PQColor;
begin
  Result := 'nil';
  if Pal = nil then Exit;
  QCRead := QPalette_color(Pal, AGroup, ARole);
  if QCRead = nil then Exit;
  Result := Format('%d,%d,%d', [QColor_red(QColorH(QCRead)), QColor_green(QColorH(QCRead)), QColor_blue(QColorH(QCRead))]);
end;

procedure StyleBitBtnTheme(ABtn: TBitBtn; ATextColor: TColor; ABgColor: TColor);
var
  Wdgt: QWidgetH;
  Pal: QPaletteH;
  QC: TQColor;
  QCDis: TQColor;
  CR: Longint;
  SS: WideString;
  IsLight: Boolean;
begin
  if not Assigned(ABtn) then Exit;
  ABtn.Font.Color := ATextColor;
  ABtn.Color := ABgColor;

  if (ABtn.Parent = nil) and not ABtn.HandleAllocated then Exit;
  Wdgt := TQtWidget(ABtn.Handle).Widget;
  if Wdgt = nil then Exit;

  IsLight := (CurrentTheme = tmLight);
  if IsLight then
    SS := 'QPushButton, QToolButton { background-color: rgb(240,240,240); color: rgb(0,0,0); border: 1px solid rgb(210,210,210); border-radius: 6px; padding: 2px 8px; font-weight: 500; } ' +
          'QPushButton:hover, QToolButton:hover { background-color: rgb(225,225,225); } ' +
          'QPushButton:focus { border: 1px solid rgb(14,165,233); } ' +
          'QPushButton:pressed, QToolButton:pressed { background-color: rgb(210,210,210); }'
  else
    SS := 'QPushButton, QToolButton { background-color: rgb(38,46,72); color: rgb(255,255,255); border: 1px solid rgb(55,70,108); border-radius: 6px; padding: 2px 8px; font-weight: 500; } ' +
          'QPushButton:hover, QToolButton:hover { background-color: rgb(50,62,96); border: 1px solid rgb(80,110,170); } ' +
          'QPushButton:focus { border: 1px solid rgb(48,190,240); } ' +
          'QPushButton:pressed, QToolButton:pressed { background-color: rgb(28,34,54); } ' +
          'QPushButton:disabled, QToolButton:disabled { background-color: rgb(28,34,54); color: rgb(100,110,130); border: 1px solid rgb(40,48,70); }';

  QWidget_setStyleSheet(Wdgt, @SS);

  CR := ColorToRGB(ATextColor);
  QColor_fromRgb(@QC, Red(CR), Green(CR), Blue(CR));
  if IsLight then
    CR := RGBToColor(150, 150, 150)
  else
    CR := RGBToColor(120, 125, 140);
  QColor_fromRgb(@QCDis, Red(CR), Green(CR), Blue(CR));
  Pal := QWidget_palette(Wdgt);
  if Pal <> nil then
  begin
    QPalette_setColor(Pal, QPaletteActive, QPaletteButtonText, @QC);
    QPalette_setColor(Pal, QPaletteActive, QPaletteWindowText, @QC);
    QPalette_setColor(Pal, QPaletteActive, QPaletteText, @QC);
    QPalette_setColor(Pal, QPaletteInactive, QPaletteButtonText, @QC);
    QPalette_setColor(Pal, QPaletteInactive, QPaletteWindowText, @QC);
    QPalette_setColor(Pal, QPaletteInactive, QPaletteText, @QC);
    QPalette_setColor(Pal, QPaletteDisabled, QPaletteButtonText, @QCDis);
    QPalette_setColor(Pal, QPaletteDisabled, QPaletteWindowText, @QCDis);
    QPalette_setColor(Pal, QPaletteDisabled, QPaletteText, @QCDis);
    QWidget_setPalette(Wdgt, Pal);
  end;

  if GetEnvironmentVariable('GOVERLAY_DEBUG_THEME') = '1' then
  begin
    WriteLn(StdErr, Format('StyleBitBtnTheme name=%s caption="%s" enabled=%s',
      [ABtn.Name, ABtn.Caption, BoolToStr(ABtn.Enabled, True)]));
    if Pal <> nil then
    begin
      WriteLn(StdErr, Format('  Active   ButtonText=%s WindowText=%s Text=%s',
        [QtPaletteColorStr(Pal, QPaletteActive, QPaletteButtonText),
         QtPaletteColorStr(Pal, QPaletteActive, QPaletteWindowText),
         QtPaletteColorStr(Pal, QPaletteActive, QPaletteText)]));
      WriteLn(StdErr, Format('  Inactive ButtonText=%s WindowText=%s Text=%s',
        [QtPaletteColorStr(Pal, QPaletteInactive, QPaletteButtonText),
         QtPaletteColorStr(Pal, QPaletteInactive, QPaletteWindowText),
         QtPaletteColorStr(Pal, QPaletteInactive, QPaletteText)]));
      WriteLn(StdErr, Format('  Disabled ButtonText=%s WindowText=%s Text=%s',
        [QtPaletteColorStr(Pal, QPaletteDisabled, QPaletteButtonText),
         QtPaletteColorStr(Pal, QPaletteDisabled, QPaletteWindowText),
         QtPaletteColorStr(Pal, QPaletteDisabled, QPaletteText)]));
    end;
  end;
end;

procedure StyleSegmentedFormatBtn(ABtn: TBitBtn);
var
  Wdgt: QWidgetH;
  Pal: QPaletteH;
  QC, QCDis: TQColor;
  CR: Longint;
  SS: WideString;
  IsLight: Boolean;
  TxtColor, DisColor: TColor;
begin
  if not Assigned(ABtn) then Exit;

  IsLight := (CurrentTheme = tmLight);
  if IsLight then
  begin
    TxtColor := LightTextColor;
    DisColor := RGBToColor(140, 150, 165);
    SS := 'QPushButton, QToolButton { background-color: rgb(235,240,248); color: rgb(25,35,55); border: 1px solid rgb(190,202,222); border-radius: 11px; padding: 1px 6px; font-size: 8pt; font-weight: bold; } ' +
          'QPushButton:hover, QToolButton:hover { background-color: rgb(222,230,242); border: 1px solid rgb(140,165,205); } ' +
          'QPushButton:pressed, QToolButton:pressed { background-color: rgb(205,215,230); } ' +
          'QPushButton:disabled, QToolButton:disabled { background-color: rgb(240,243,248); color: rgb(160,170,185); border: 1px solid rgb(215,222,232); }';
  end
  else
  begin
    TxtColor := DarkTextColor;
    DisColor := RGBToColor(100, 110, 130);
    SS := 'QPushButton, QToolButton { background-color: rgb(30,38,60); color: rgb(255,255,255); border: 1px solid rgb(55,72,110); border-radius: 11px; padding: 1px 6px; font-size: 8pt; font-weight: bold; } ' +
          'QPushButton:hover, QToolButton:hover { background-color: rgb(42,54,86); border: 1px solid rgb(80,120,190); color: rgb(255,255,255); } ' +
          'QPushButton:pressed, QToolButton:pressed { background-color: rgb(22,28,44); } ' +
          'QPushButton:disabled, QToolButton:disabled { background-color: rgb(24,30,48); color: rgb(90,100,120); border: 1px solid rgb(40,48,70); }';
  end;

  ABtn.Font.Color := TxtColor;
  ABtn.Font.Size  := 8;
  ABtn.Font.Style := [fsBold];

  if (ABtn.Parent = nil) and not ABtn.HandleAllocated then Exit;
  Wdgt := TQtWidget(ABtn.Handle).Widget;
  if Wdgt = nil then Exit;

  QWidget_setStyleSheet(Wdgt, @SS);

  CR := ColorToRGB(TxtColor);
  QColor_fromRgb(@QC, Red(CR), Green(CR), Blue(CR));
  CR := ColorToRGB(DisColor);
  QColor_fromRgb(@QCDis, Red(CR), Green(CR), Blue(CR));
  Pal := QWidget_palette(Wdgt);
  if Pal <> nil then
  begin
    QPalette_setColor(Pal, QPaletteActive, QPaletteButtonText, @QC);
    QPalette_setColor(Pal, QPaletteActive, QPaletteWindowText, @QC);
    QPalette_setColor(Pal, QPaletteActive, QPaletteText, @QC);
    QPalette_setColor(Pal, QPaletteInactive, QPaletteButtonText, @QC);
    QPalette_setColor(Pal, QPaletteInactive, QPaletteWindowText, @QC);
    QPalette_setColor(Pal, QPaletteInactive, QPaletteText, @QC);
    QPalette_setColor(Pal, QPaletteDisabled, QPaletteButtonText, @QCDis);
    QPalette_setColor(Pal, QPaletteDisabled, QPaletteWindowText, @QCDis);
    QPalette_setColor(Pal, QPaletteDisabled, QPaletteText, @QCDis);
    QWidget_setPalette(Wdgt, Pal);
  end;
end;

procedure SetSegmentedPillGlyph(ABtn: TBitBtn; const ALeftText, ARightText: string; AActiveIndex: Integer);
const
  GAP_W = 7;
var
  Mask, Bmp: TBitmap;
  Src, Dst: TLazIntfImage;
  RawDesc: TRawImageDescription;
  LW, RW, DW, TotalW, H, X, Y, XDiv, XRight, SplitL, SplitR: Integer;
  SrcC, Col: TFPColor;
  Cov: Word;
  ActClr, InClr, DivClr, LeftClr, RightClr, C: TColor;
begin
  if not Assigned(ABtn) then Exit;
  if CurrentTheme = tmLight then
  begin
    ActClr := RGBToColor(14, 140, 200);
    InClr  := LightTextColor;
    DivClr := RGBToColor(160, 172, 192);
  end
  else
  begin
    ActClr := RGBToColor(48, 190, 240);
    InClr  := clWhite;
    DivClr := RGBToColor(90, 105, 140);
  end;
  if AActiveIndex = 0 then begin LeftClr := ActClr; RightClr := InClr; end
  else begin LeftClr := InClr; RightClr := ActClr; end;

  Mask := TBitmap.Create;
  try
    Mask.PixelFormat := pf24bit;
    Mask.SetSize(1, 1);
    Mask.Canvas.Font.Name  := ABtn.Font.Name;
    Mask.Canvas.Font.Size  := 8;
    Mask.Canvas.Font.Style := [fsBold];
    LW := Mask.Canvas.TextWidth(ALeftText);
    RW := Mask.Canvas.TextWidth(ARightText);
    DW := Mask.Canvas.TextWidth('│');
    H  := Mask.Canvas.TextHeight('Hg│') + 2;
    TotalW := 1 + LW + GAP_W + DW + GAP_W + RW + 1;
    Mask.SetSize(TotalW, H);
    Mask.Canvas.Font.Name  := ABtn.Font.Name;
    Mask.Canvas.Font.Size  := 8;
    Mask.Canvas.Font.Style := [fsBold];
    Mask.Canvas.Brush.Style := bsSolid;
    Mask.Canvas.Brush.Color := clBlack;
    Mask.Canvas.FillRect(0, 0, TotalW, H);
    Mask.Canvas.Brush.Style := bsClear;
    Mask.Canvas.Font.Color := clWhite;
    XDiv   := 1 + LW + GAP_W;
    XRight := XDiv + DW + GAP_W;
    Mask.Canvas.TextOut(1, 1, ALeftText);
    Mask.Canvas.TextOut(XDiv, 1, '│');
    Mask.Canvas.TextOut(XRight, 1, ARightText);
    SplitL := XDiv - (GAP_W div 2);
    SplitR := XRight - (GAP_W div 2);

    Src := Mask.CreateIntfImage;
    Dst := TLazIntfImage.Create(0, 0);
    try
      RawDesc.Init_BPP32_B8G8R8A8_BIO_TTB(TotalW, H);
      Dst.DataDescription := RawDesc;
      for Y := 0 to H - 1 do
        for X := 0 to TotalW - 1 do
        begin
          SrcC := Src.Colors[X, Y];
          Cov := Max(SrcC.red, Max(SrcC.green, SrcC.blue));
          if X < SplitL then C := LeftClr
          else if X < SplitR then C := DivClr
          else C := RightClr;
          Col := TColorToFPColor(ColorToRGB(C));
          Col.alpha := Cov;
          Dst.Colors[X, Y] := Col;
        end;
      Bmp := TBitmap.Create;
      try
        Bmp.LoadFromIntfImage(Dst);
        ABtn.Images := nil;
        ABtn.Glyph.Assign(Bmp);
      finally
        Bmp.Free;
      end;
    finally
      Src.Free;
      Dst.Free;
    end;
  finally
    Mask.Free;
  end;
  ABtn.Caption := '';
  ABtn.Layout  := blGlyphLeft;
  ABtn.Margin  := -1;
  ABtn.Spacing := 0;
end;

function GetBitBtnButtonTextColor(ABtn: TBitBtn): TColor;
var
  Wdgt: QWidgetH;
  Pal: QPaletteH;
  QCRead: PQColor;
begin
  Result := clNone;
  if (ABtn = nil) or not ABtn.HandleAllocated then Exit;
  Wdgt := TQtWidget(ABtn.Handle).Widget;
  if Wdgt = nil then Exit;
  Pal := QWidget_palette(Wdgt);
  if Pal = nil then Exit;
  QCRead := QPalette_color(Pal, QPaletteActive, QPaletteButtonText);
  if QCRead = nil then Exit;
  Result := RGBToColor(QColor_red(QColorH(QCRead)), QColor_green(QColorH(QCRead)),
    QColor_blue(QColorH(QCRead)));
end;

procedure PaintSelectableCard(APanel: TPanel; AIsActive: Boolean);
const
  CORNER_R = 10;
var
  IsLight: Boolean;
  OuterBg, FillCol, BrdCol: TColor;
begin
  if APanel = nil then Exit;
  IsLight := CurrentTheme = tmLight;

  if IsLight then
  begin
    OuterBg := RGBToColor(255, 255, 255);
    if AIsActive then
    begin
      FillCol := RGBToColor(224, 242, 254);
      BrdCol  := RGBToColor(14, 165, 233);
    end
    else
    begin
      FillCol := RGBToColor(248, 250, 252);
      BrdCol  := RGBToColor(208, 214, 224);
    end;
  end
  else
  begin
    OuterBg := RGBToColor(26, 30, 46);
    if AIsActive then
    begin
      FillCol := RGBToColor(24, 52, 74);
      BrdCol  := RGBToColor(48, 190, 240);
    end
    else
    begin
      FillCol := RGBToColor(32, 38, 56);
      BrdCol  := RGBToColor(52, 62, 86);
    end;
  end;

  APanel.Canvas.Brush.Color := OuterBg;
  APanel.Canvas.Brush.Style := bsSolid;
  APanel.Canvas.Pen.Color   := OuterBg;
  APanel.Canvas.Pen.Width   := 1;
  APanel.Canvas.FillRect(APanel.ClientRect);

  {$IFDEF LCLqt6}
  if APanel.Canvas.Handle <> 0 then
    TQtDeviceContext(APanel.Canvas.Handle).setRenderHint(QPainterAntialiasing, True);
  {$ENDIF}

  APanel.Canvas.Brush.Color := FillCol;
  APanel.Canvas.Pen.Color   := BrdCol;
  APanel.Canvas.Pen.Width   := IfThen(AIsActive, 2, 1);
  APanel.Canvas.RoundRect(1, 1, APanel.ClientWidth - 1, APanel.ClientHeight - 1, CORNER_R, CORNER_R);
  APanel.Canvas.Pen.Width := 1;
end;

procedure MeasurePngOpaqueSize(APng: TPortableNetworkGraphic; out AContentW, AContentH: Integer);
var
  Intf: TLazIntfImage;
  W, H, x, y, MinX, MinY, MaxX, MaxY: Integer;
  HasOpaque: Boolean;
begin
  AContentW := 0;
  AContentH := 0;
  if (APng = nil) or (APng.Width <= 0) or (APng.Height <= 0) then Exit;

  AContentW := APng.Width;
  AContentH := APng.Height;
  Intf := APng.CreateIntfImage;
  try
    W := Intf.Width;
    H := Intf.Height;
    MinX := W;
    MinY := H;
    MaxX := -1;
    MaxY := -1;
    HasOpaque := False;
    for y := 0 to H - 1 do
      for x := 0 to W - 1 do
        if Intf.Colors[x, y].alpha > 0 then
        begin
          HasOpaque := True;
          if x < MinX then MinX := x;
          if y < MinY then MinY := y;
          if x > MaxX then MaxX := x;
          if y > MaxY then MaxY := y;
        end;
    if HasOpaque and (MaxX >= MinX) and (MaxY >= MinY) then
    begin
      AContentW := MaxX - MinX + 1;
      AContentH := MaxY - MinY + 1;
    end;
  finally
    Intf.Free;
  end;
end;

procedure CalcOpticalLogoSize(AImgW, AImgH, AContentW, AContentH, AMaxW, AMaxH: Integer;
  out OutW, OutH: Integer; ATargetOptical: Double = 72.0);
var
  EffCW, EffCH: Double;
  Scale, Area: Double;
begin
  if (AImgW <= 0) or (AImgH <= 0) then
  begin
    OutW := 0;
    OutH := 0;
    Exit;
  end;
  EffCW := Max(1, AContentW);
  EffCH := Max(1, AContentH);
  if (AContentW <= 0) or (AContentH <= 0) then
  begin
    EffCW := AImgW;
    EffCH := AImgH;
  end;
  Area := Sqrt(EffCW * EffCH);
  if Area <= 0.0 then
    Scale := 1.0
  else
    Scale := ATargetOptical / Area;

  if (AMaxH > 0) and (EffCH * Scale > AMaxH) then
    Scale := AMaxH / EffCH;
  if (AMaxW > 0) and (EffCW * Scale > AMaxW) then
    Scale := AMaxW / EffCW;

  OutW := Max(1, Round(AImgW * Scale));
  OutH := Max(1, Round(AImgH * Scale));
end;

function LoadOptiScalerDriverPreference: string;
var
  IniFile: TIniFile;
  ConfigPath: string;
begin
  Result := '';
  try
    ConfigPath := GetConfigFilePath;
    if FileExists(ConfigPath) then
    begin
      IniFile := TIniFile.Create(ConfigPath);
      try
        Result := LowerCase(Trim(IniFile.ReadString('OptiScaler', 'GpuDriver', '')));
      finally
        IniFile.Free;
      end;
    end;
  except
    Result := '';
  end;
end;

end.
