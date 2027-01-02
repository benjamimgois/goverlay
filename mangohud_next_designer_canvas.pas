unit mangohud_next_designer_canvas;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, Math, Forms, Controls, Graphics, ExtCtrls, LCLType,
  mangohud_next_designer_model, mangohud_next_designer_tokens;

type
  TMhSelectionLevel = (mslNone, mslWindow, mslSection, mslRow, mslChip);
  TCanvasTextMode = (ctmLabels, ctmValues);

  TMhDropZoneKind = (
    dzNone,
    dzNewWindow,
    dzRowInsert,
    dzChipInsert
  );

  TMhDropTarget = record
    Kind: TMhDropZoneKind;
    WinIdx: Integer;
    SecIdx: Integer;
    RowIdx: Integer;
    ChipIdx: Integer;
    CanvasX: Integer;
    CanvasY: Integer;
    IndicatorRect: TRect;
  end;

  TMhChipHitBox = record
    WinIdx, SecIdx, RowIdx, ChipIdx: Integer;
    Rect: TRect;
  end;

  TMhRowHitBox = record
    WinIdx, SecIdx, RowIdx: Integer;
    Rect: TRect;
  end;

  TMhSecHitBox = record
    WinIdx, SecIdx: Integer;
    Rect: TRect;
  end;

  TMhWinHitBox = record
    WinIdx: Integer;
    Rect: TRect;
  end;

  TMhCanvasSelectionEvent = procedure(Sender: TObject) of object;
  TMhCanvasMutatedEvent = procedure(Sender: TObject) of object;
  TMhCanvasMoveEvent = procedure(Sender: TObject; ADir: Integer) of object;

  { TMhDesignerCanvas }
  TMhDesignerCanvas = class(TObject)
  private
    FPaintBox: TPaintBox;
    FDoc: TMhDesignerDoc;
    FResMode: string;
    FRefWidth: Integer;
    FRefHeight: Integer;
    FIsLight: Boolean;
    FShowGrid: Boolean;

    FTextMode: TCanvasTextMode;
    FOnTextModeChanged: TMhCanvasSelectionEvent;

    // Hover (mouse over chip, no drag)
    FHoverWin: Integer;
    FHoverSec: Integer;
    FHoverRow: Integer;
    FHoverChip: Integer;
    FContextDocX: Integer;
    FContextDocY: Integer;
    FContextDocValid: Boolean;

    // Selection
    FSelWin: Integer;
    FSelSec: Integer;
    FSelRow: Integer;
    FSelChip: Integer;

    // Cached layout hitboxes (screen coordinates inside TPaintBox)
    FViewportRect: TRect;
    FScale: Double;
    FWinBoxes: array of TMhWinHitBox;
    FSecBoxes: array of TMhSecHitBox;
    FRowBoxes: array of TMhRowHitBox;
    FChipBoxes: array of TMhChipHitBox;

    // Zoom / pan (Fit keeps the legacy fit-scale; percent mode uses FZoomScale + pan offsets)
    FZoomFit: Boolean;
    FZoomScale: Double;
    FGlobalScale: Double;
    FPanX: Integer;
    FPanY: Integer;
    FScrollAccum: Integer;
    FDraggingPan: Boolean;
    FPanLastMouse: TPoint;

    // Resize-drag state (uniform scale via border/corner handles)
    FResizing: Boolean;
    FResizeWin: Integer;
    FResizeSec: Integer;
    FResizeStartScale: Double;
    FResizeAnchor: TPoint;
    FResizeStartDist: Double;

    // Dragging state
    FDraggingWin: Boolean;
    FDragWinIdx: Integer;
    FDragStartMouse: TPoint;
    FDragStartWinPos: TPoint;
    FHasDragged: Boolean;

    FDraggingChip: Boolean;
    FDragSrcWin, FDragSrcSec, FDragSrcRow, FDragSrcChip: Integer;
    FExternalDragId: string;
    FCurrentDrop: TMhDropTarget;

    FOnSelectionChanged: TMhCanvasSelectionEvent;
    FOnMutated: TMhCanvasMutatedEvent;
    FOnZoomChanged: TMhCanvasSelectionEvent;
    FOnContextRequest: TMhCanvasSelectionEvent;
    FOnUndoRequest: TMhCanvasSelectionEvent;
    FOnRedoRequest: TMhCanvasSelectionEvent;
    FOnDeleteRequest: TMhCanvasSelectionEvent;
    FOnCopyRequest: TMhCanvasSelectionEvent;
    FOnCutRequest: TMhCanvasSelectionEvent;
    FOnPasteRequest: TMhCanvasSelectionEvent;
    FOnMoveRequest: TMhCanvasMoveEvent;

    procedure PaintBoxPaint(Sender: TObject);
    procedure PaintBoxMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure PaintBoxMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure PaintBoxDragOver(Sender, Source: TObject; X, Y: Integer;
      State: TDragState; var Accept: Boolean);
    procedure PaintBoxDragDrop(Sender, Source: TObject; X, Y: Integer);
    procedure PaintBoxMouseLeave(Sender: TObject);
    procedure PaintBoxMouseWheel(Sender: TObject; Shift: TShiftState;
      WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
    function HandleCustomWheel(AControl: TControl; ADeltaX, ADeltaY: Integer): Boolean;

    function SelectedLevelRect(out ARect: TRect): Boolean;
    function ResizeEdgeAt(X, Y: Integer): Integer;
    function BeginResize(X, Y: Integer): Boolean;
    procedure RenderDocToCanvas(ACanvas: TCanvas; const AClientRect: TRect;
      ACaptureHitBoxes, ADrawOverlays: Boolean; AMode: TCanvasTextMode);
    procedure ApplyDropAction(const ATarget: TMhDropTarget; AChip: TMhChip);
  public
    constructor Create(APaintBox: TPaintBox);
    destructor Destroy; override;

    procedure SetDocument(ADoc: TMhDesignerDoc);
    procedure SetResolutionMode(const AMode: string);
    procedure SetTheme(AIsLight: Boolean);
    procedure SetFitZoom;
    procedure SetPercentZoom;
    procedure SetZoomPercent(AValue: Double);
    procedure ZoomStep(ADirection: Integer);
    procedure SetGlobalScale(AScalePercent: Integer);
    procedure SetCanvasTextMode(AMode: TCanvasTextMode);
    function HoverAt(X, Y: Integer): Boolean;
    function TakeContextDoc(out ADocX, ADocY: Integer): Boolean;
    function ResizeHandleAt(X, Y: Integer): Integer;
    function HandleKeyDown(AKey: Word; AShift: TShiftState): Boolean;
    procedure PaintBoxMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure Invalidate;
    procedure ClampSelection;
    procedure Select(AWin, ASec, ARow, AChip: Integer);
    function SelectionLevel: TMhSelectionLevel;

    function HitTest(X, Y: Integer; out AWin, ASec, ARow, AChip: Integer): Boolean;
    function ComputeDropTarget(X, Y: Integer): TMhDropTarget;
    procedure InsertChipFromCatalog(const ACatalogId: string; AAtCursorX: Integer = -1;
      AAtCursorY: Integer = -1);
    procedure BeginExternalDrag(const ACatalogId: string);
    procedure CancelExternalDrag;

    function RenderPreviewPng(AOutStream: TStream; AWidth: Integer = 480;
      AHeight: Integer = 270): Boolean;

    property RefWidth: Integer read FRefWidth;
    property RefHeight: Integer read FRefHeight;
    property ResMode: string read FResMode;
    property SelWin: Integer read FSelWin;
    property SelSec: Integer read FSelSec;
    property SelRow: Integer read FSelRow;
    property SelChip: Integer read FSelChip;
    property ZoomFit: Boolean read FZoomFit;
    property ZoomScale: Double read FZoomScale;
    property GlobalScale: Double read FGlobalScale;
    property CanvasTextMode: TCanvasTextMode read FTextMode write SetCanvasTextMode;
    property HoverWin: Integer read FHoverWin;
    property HoverSec: Integer read FHoverSec;
    property HoverRow: Integer read FHoverRow;
    property HoverChip: Integer read FHoverChip;
    property OnSelectionChanged: TMhCanvasSelectionEvent read FOnSelectionChanged write FOnSelectionChanged;
    property OnZoomChanged: TMhCanvasSelectionEvent read FOnZoomChanged write FOnZoomChanged;
    property OnTextModeChanged: TMhCanvasSelectionEvent read FOnTextModeChanged write FOnTextModeChanged;
    property OnMutated: TMhCanvasMutatedEvent read FOnMutated write FOnMutated;
    property OnContextRequest: TMhCanvasSelectionEvent read FOnContextRequest write FOnContextRequest;
    property OnUndoRequest: TMhCanvasSelectionEvent read FOnUndoRequest write FOnUndoRequest;
    property OnRedoRequest: TMhCanvasSelectionEvent read FOnRedoRequest write FOnRedoRequest;
    property OnDeleteRequest: TMhCanvasSelectionEvent read FOnDeleteRequest write FOnDeleteRequest;
    property OnCopyRequest: TMhCanvasSelectionEvent read FOnCopyRequest write FOnCopyRequest;
    property OnCutRequest: TMhCanvasSelectionEvent read FOnCutRequest write FOnCutRequest;
    property OnPasteRequest: TMhCanvasSelectionEvent read FOnPasteRequest write FOnPasteRequest;
    property OnMoveRequest: TMhCanvasMoveEvent read FOnMoveRequest write FOnMoveRequest;
  end;

procedure DetectPrimaryScreenResolution(out AW, AH: Integer);
procedure ParseResolutionMode(const AMode: string; out AW, AH: Integer);
procedure MeasureDesignerChip(AChip: TMhChip; out AW, AH: Integer; AMode: TCanvasTextMode = ctmValues; AScale: Double = 1.0);
procedure MeasureDesignerSection(ASec: TMhSection; out AW, AH: Integer; AMode: TCanvasTextMode = ctmValues; AWinScale: Double = 1.0);
procedure MeasureDesignerWindow(AWin: TMhWindow; out AW, AH: Integer; AMode: TCanvasTextMode = ctmValues; AGlobalScale: Double = 1.0);
procedure ApplyAnchorToWindow(AWin: TMhWindow; ACanvasW, ACanvasH: Integer);
procedure RecalculateAnchoredWindows(ADoc: TMhDesignerDoc; ACanvasW, ACanvasH: Integer);
function ParseHexToTColor(const AHex: string; AFallback: TColor; out AAlpha: Byte): TColor;

implementation

uses
  scroll_input, scroll_router;

function ParseHexToTColor(const AHex: string; AFallback: TColor; out AAlpha: Byte): TColor;
var
  Clean: string;
  R, G, B: Byte;
begin
  AAlpha := 255;
  Clean := DesignerSanitizeHex(AHex, '');
  if Clean = '' then Exit(AFallback);
  R := StrToIntDef('$' + Copy(Clean, 1, 2), 255);
  G := StrToIntDef('$' + Copy(Clean, 3, 2), 255);
  B := StrToIntDef('$' + Copy(Clean, 5, 2), 255);
  if Length(Clean) = 8 then
    AAlpha := StrToIntDef('$' + Copy(Clean, 7, 2), 255);
  Result := RGBToColor(R, G, B);
end;

procedure DetectPrimaryScreenResolution(out AW, AH: Integer);
begin
  AW := 1920;
  AH := 1080;
  if Assigned(Screen) then
  begin
    if Assigned(Screen.PrimaryMonitor) and
       (Screen.PrimaryMonitor.Width >= 640) and (Screen.PrimaryMonitor.Height >= 400) then
    begin
      AW := Screen.PrimaryMonitor.Width;
      AH := Screen.PrimaryMonitor.Height;
    end
    else if (Screen.Width >= 640) and (Screen.Height >= 400) then
    begin
      AW := Screen.Width;
      AH := Screen.Height;
    end;
  end;
end;

procedure ParseResolutionMode(const AMode: string; out AW, AH: Integer);
var
  Clean, WStr, HStr: string;
  XPos: Integer;
begin
  Clean := LowerCase(Trim(AMode));
  if (Clean = '') or (Clean = 'auto') then
  begin
    DetectPrimaryScreenResolution(AW, AH);
    Exit;
  end;
  if Pos('custom:', Clean) = 1 then
    Delete(Clean, 1, 7);
  XPos := Pos('x', Clean);
  if XPos > 1 then
  begin
    WStr := Trim(Copy(Clean, 1, XPos - 1));
    HStr := Trim(Copy(Clean, XPos + 1, MaxInt));
    AW := StrToIntDef(WStr, 1920);
    AH := StrToIntDef(HStr, 1080);
    if AW < 640 then AW := 1920;
    if AH < 400 then AH := 1080;
  end
  else
  begin
    AW := 1920;
    AH := 1080;
  end;
end;

function MockTextForChip(AChip: TMhChip): string;
begin
  // Single shared mock mapping lives in the model (palette previews reuse it).
  Result := MockSampleTextForChip(AChip);
end;

function CanvasTextForChip(AChip: TMhChip; AMode: TCanvasTextMode): string;
begin
  if (AMode = ctmLabels) and (AChip.Kind = mckMetric) then
    Result := AChip.DisplayLabel
  else
    Result := MockTextForChip(AChip);
end;

procedure MeasureDesignerChip(AChip: TMhChip; out AW, AH: Integer; AMode: TCanvasTextMode = ctmValues; AScale: Double = 1.0);
var
  FS: Integer;
  Txt, MockTxt: string;
begin
  FS := AChip.FontSize;
  if FS <= 0 then FS := 18;
  if AScale <= 0 then AScale := 1.0;
  FS := Max(1, Round(FS * AScale));
  case AChip.Kind of
    mckDivider:
      begin
        AW := Max(8, Round(160 * AScale));
        AH := Max(2, Round(4 * AScale));
      end;
    mckGraph:
      begin
        AW := Max(20, Round(180 * AScale));
        AH := Max(10, Round(38 * AScale));
      end;
    mckProgress:
      begin
        AW := Max(20, Round(170 * AScale));
        AH := Max(10, FS + Round(4 * AScale));
      end;
    mckSpacer:
      begin
        AW := 36;
        AH := Round(FS * 1.2);
      end;
  else
    begin
      Txt := CanvasTextForChip(AChip, AMode);
      if AChip.Truncate > 0 then
        Txt := Copy(Txt, 1, AChip.Truncate);
      // Labels mode paints the catalog label, but name-like values (e.g.
      // CPU_NAME: 'CPU Model' vs the real 36-char model string) drive the
      // engine's column widths; measure by the longer of label/mock so
      // long-name rows inflate their column on canvas like in the preview.
      if (AMode = ctmLabels) and (AChip.Kind = mckMetric) then
      begin
        MockTxt := MockTextForChip(AChip);
        if AChip.Truncate > 0 then
          MockTxt := Copy(MockTxt, 1, AChip.Truncate);
        if Length(MockTxt) > Length(Txt) then
          Txt := MockTxt;
      end;
      AW := Max(28, Round(Length(Txt) * FS * 0.58) + 8);
      AH := Max(16, Round(FS * 1.32));
    end;
  end;
  if AChip.Padding > 0 then
  begin
    AW := AW + Round(AChip.Padding * AScale) * 2;
    AH := AH + Round(AChip.Padding * AScale) * 2;
  end;
end;

type
  TIntArray = array of Integer;

// Widest row column count (sum of ColSpan per row), mirroring MaxRowCols in
// the model unit's YAML export and the engine's table column counting.
function SectionMaxCols(ASec: TMhSection): Integer;
var
  r, c, Sum: Integer;
  Row: TMhRow;
begin
  Result := 0;
  for r := 0 to ASec.RowCount - 1 do
  begin
    Row := ASec.Rows[r];
    Sum := 0;
    for c := 0 to Row.ChipCount - 1 do
      Inc(Sum, Max(1, Row.Chips[c].ColSpan));
    if Sum > Result then Result := Sum;
  end;
end;

// Measured chip width with the engine's value_reserve minimum applied
// (later-column metric cells only): explicit ValueReserve wins, otherwise
// the engine default of 4 '0' characters unless any cell ending in the
// same column carries an override. Approximated with the canvas estimate.
function MeasuredChipWidthWithReserve(AChip: TMhChip; AMode: TCanvasTextMode;
  AScale: Double; ACol: Integer; AColHasOverride: Boolean): Integer;
var
  CW, CH, FS, ReserveChars: Integer;
begin
  MeasureDesignerChip(AChip, CW, CH, AMode, AScale);
  Result := CW;
  if (AChip.Kind <> mckMetric) or (ACol <= 0) then Exit;
  if AChip.ValueReserve >= 0 then
    ReserveChars := AChip.ValueReserve
  else if not AColHasOverride then
    ReserveChars := 4
  else
    ReserveChars := 0;
  if ReserveChars > 0 then
  begin
    FS := AChip.FontSize;
    if FS <= 0 then FS := 18;
    FS := Max(1, Round(FS * AScale));
    Result := Max(Result, Round(ReserveChars * FS * 0.58) + 8);
  end;
end;

// Per-column widths (AScale units) following the engine table model
// (hud_layout.cpp @86674f31): span-1 cells size their column, then
// spanning cells push any deficit onto their last spanned column.
procedure SectionColumnWidths(ASec: TMhSection; AMode: TCanvasTextMode;
  AScale: Double; out AWidths: TIntArray);
var
  r, c, Col, Span, LastCol, CW, CH, GapC, Cols, SpanLen, Available, i: Integer;
  Row: TMhRow;
  HasOverride: array of Boolean;
begin
  Cols := SectionMaxCols(ASec);
  SetLength(AWidths, Cols);
  if Cols = 0 then Exit;
  GapC := Max(2, Round(ASec.ColGap * AScale));
  SetLength(HasOverride, Cols);
  for r := 0 to ASec.RowCount - 1 do
  begin
    Row := ASec.Rows[r];
    Col := 0;
    for c := 0 to Row.ChipCount - 1 do
    begin
      Span := Max(1, Row.Chips[c].ColSpan);
      LastCol := Min(Col + Span - 1, Cols - 1);
      if Row.Chips[c].ValueReserve >= 0 then
        HasOverride[LastCol] := True;
      Inc(Col, Span);
    end;
  end;
  for r := 0 to ASec.RowCount - 1 do
  begin
    Row := ASec.Rows[r];
    Col := 0;
    for c := 0 to Row.ChipCount - 1 do
    begin
      Span := Max(1, Row.Chips[c].ColSpan);
      LastCol := Min(Col + Span - 1, Cols - 1);
      if Span = 1 then
      begin
        CW := MeasuredChipWidthWithReserve(Row.Chips[c], AMode, AScale, Col, HasOverride[Col]);
        if CW > AWidths[Col] then AWidths[Col] := CW;
      end;
      Inc(Col, Span);
    end;
  end;
  for SpanLen := 2 to Cols do
    for r := 0 to ASec.RowCount - 1 do
    begin
      Row := ASec.Rows[r];
      Col := 0;
      for c := 0 to Row.ChipCount - 1 do
      begin
        Span := Max(1, Row.Chips[c].ColSpan);
        LastCol := Min(Col + Span - 1, Cols - 1);
        if Span = SpanLen then
        begin
          Available := GapC * (Span - 1);
          for i := Col to LastCol do
            Inc(Available, AWidths[i]);
          CW := MeasuredChipWidthWithReserve(Row.Chips[c], AMode, AScale, Col, HasOverride[LastCol]);
          if CW > Available then
            AWidths[LastCol] := AWidths[LastCol] + (CW - Available);
        end;
        Inc(Col, Span);
      end;
    end;
end;

procedure MeasureDesignerSection(ASec: TMhSection; out AW, AH: Integer; AMode: TCanvasTextMode = ctmValues; AWinScale: Double = 1.0);
var
  r, c, RowH, CW, CH, GapC, GapR, EffScale1000, PadPx, ContentW: Integer;
  Row: TMhRow;
  EffScale: Double;
  ColWidths: TIntArray;
begin
  if AWinScale <= 0 then AWinScale := 1.0;
  EffScale := AWinScale * IfThen(ASec.Scale > 0, ASec.Scale, 1.0);
  EffScale1000 := Round(EffScale * 1000);
  GapC := Max(2, Round(ASec.ColGap * EffScale));
  GapR := Round(ASec.RowGap * EffScale);
  PadPx := Max(4, Round(ASec.Padding * EffScale));
  SectionColumnWidths(ASec, AMode, EffScale, ColWidths);
  ContentW := 0;
  for c := 0 to High(ColWidths) do
    Inc(ContentW, ColWidths[c]);
  if Length(ColWidths) > 1 then
    Inc(ContentW, GapC * (Length(ColWidths) - 1));
  AW := Max(60, ContentW);
  AH := 0;
  for r := 0 to ASec.RowCount - 1 do
  begin
    Row := ASec.Rows[r];
    RowH := Max(4, Round(16 * EffScale));
    for c := 0 to Row.ChipCount - 1 do
    begin
      MeasureDesignerChip(Row.Chips[c], CW, CH, AMode, EffScale);
      if CH > RowH then RowH := CH;
    end;
    if r > 0 then AH := AH + GapR;
    AH := AH + RowH;
  end;
  if ASec.RowCount = 0 then AH := Max(28, Round(28 * EffScale));
  AW := AW + PadPx * 2;
  AH := AH + PadPx * 2;
  if ASec.AccentEdge in [maeLeft, maeRight] then
    AW := AW + Max(2, Round(ASec.AccentThickness * 2 * EffScale))
  else if ASec.AccentEdge = maeLeftRight then
    AW := AW + Max(4, Round(ASec.AccentThickness * 4 * EffScale))
  else if ASec.AccentEdge = maeTop then
    AH := AH + Max(2, Round(ASec.AccentThickness * 2 * EffScale));
  if EffScale1000 < 0 then AW := AW; // silence unused warning path
end;

procedure MeasureDesignerWindow(AWin: TMhWindow; out AW, AH: Integer; AMode: TCanvasTextMode = ctmValues; AGlobalScale: Double = 1.0);
var
  i, SW, SH: Integer;
  EffWinScale: Double;
begin
  AW := 0;
  AH := 0;
  EffWinScale := IfThen(AWin.Scale > 0, AWin.Scale, 1.0) * IfThen(AGlobalScale > 0, AGlobalScale, 1.0);
  if AWin.SectionCount = 0 then
  begin
    AW := 140;
    AH := 44;
    Exit;
  end;
  for i := 0 to AWin.SectionCount - 1 do
  begin
    MeasureDesignerSection(AWin.Sections[i], SW, SH, AMode, EffWinScale);
    if AWin.SectionDirection = msdHorizontal then
    begin
      if i > 0 then AW := AW + Max(0, Round(AWin.SectionGap * EffWinScale));
      AW := AW + SW;
      if SH > AH then AH := SH;
    end
    else
    begin
      if i > 0 then AH := AH + Max(0, Round(AWin.SectionGap * EffWinScale));
      AH := AH + SH;
      if SW > AW then AW := SW;
    end;
  end;
  if AWin.WindowAccentEdge = maeTop then
    AH := AH + Max(2, Round(AWin.WindowAccentThickness * 2 * EffWinScale));
end;

procedure ApplyAnchorToWindow(AWin: TMhWindow; ACanvasW, ACanvasH: Integer);
var
  WinW, WinH: Integer;
begin
  if (not Assigned(AWin)) or (AWin.Anchor = manNone) then Exit;
  MeasureDesignerWindow(AWin, WinW, WinH);

  case AWin.Anchor of
    manTopLeft, manMidLeft, manBotLeft:
      AWin.PosX := AWin.MarginX;
    manTopCenter, manCenter, manBotCenter:
      AWin.PosX := Max(0, (ACanvasW - WinW) div 2);
    manTopRight, manMidRight, manBotRight:
      AWin.PosX := Max(0, ACanvasW - WinW - AWin.MarginX);
  end;

  case AWin.Anchor of
    manTopLeft, manTopCenter, manTopRight:
      AWin.PosY := AWin.MarginY;
    manMidLeft, manCenter, manMidRight:
      AWin.PosY := Max(0, (ACanvasH - WinH) div 2);
    manBotLeft, manBotCenter, manBotRight:
      AWin.PosY := Max(0, ACanvasH - WinH - AWin.MarginY);
  end;
end;

procedure RecalculateAnchoredWindows(ADoc: TMhDesignerDoc; ACanvasW, ACanvasH: Integer);
var
  i: Integer;
begin
  if not Assigned(ADoc) then Exit;
  ADoc.CanvasWidth := ACanvasW;
  ADoc.CanvasHeight := ACanvasH;
  for i := 0 to ADoc.WindowCount - 1 do
    ApplyAnchorToWindow(ADoc.Windows[i], ACanvasW, ACanvasH);
end;

{ TMhDesignerCanvas }

constructor TMhDesignerCanvas.Create(APaintBox: TPaintBox);
begin
  inherited Create;
  FPaintBox := APaintBox;
  FDoc := nil;
  FResMode := 'auto';
  ParseResolutionMode(FResMode, FRefWidth, FRefHeight);
  FIsLight := False;
  FShowGrid := True;
  FSelWin := 0;
  FSelSec := 0;
  FSelRow := -1;
  FSelChip := -1;
  FScale := 0.5;
  FZoomFit := True;
  FZoomScale := 1.0;
  FGlobalScale := 1.0;
  FTextMode := ctmLabels;
  FHoverWin := -1; FHoverSec := -1; FHoverRow := -1; FHoverChip := -1;
  FContextDocX := 0; FContextDocY := 0; FContextDocValid := False;
  FPanX := 0;
  FPanY := 0;
  FScrollAccum := 0;
  FDraggingPan := False;
  FDraggingWin := False;
  FDraggingChip := False;
  FExternalDragId := '';
  FCurrentDrop.Kind := dzNone;

  if Assigned(FPaintBox) then
  begin
    FPaintBox.OnPaint := @PaintBoxPaint;
    FPaintBox.OnMouseDown := @PaintBoxMouseDown;
    FPaintBox.OnMouseMove := @PaintBoxMouseMove;
    FPaintBox.OnMouseUp := @PaintBoxMouseUp;
    FPaintBox.OnDragOver := @PaintBoxDragOver;
    FPaintBox.OnDragDrop := @PaintBoxDragDrop;
    FPaintBox.OnMouseWheel := @PaintBoxMouseWheel;
    FPaintBox.OnMouseLeave := @PaintBoxMouseLeave;
    ScrollRouter.RegisterCustomScroller(FPaintBox, @HandleCustomWheel);
  end;
end;

destructor TMhDesignerCanvas.Destroy;
begin
  if Assigned(FPaintBox) then
  begin
    ScrollRouter.UnregisterCustomScroller(FPaintBox);
    FPaintBox.OnPaint := nil;
    FPaintBox.OnMouseDown := nil;
    FPaintBox.OnMouseMove := nil;
    FPaintBox.OnMouseUp := nil;
    FPaintBox.OnDragOver := nil;
    FPaintBox.OnDragDrop := nil;
    FPaintBox.OnMouseWheel := nil;
    FPaintBox.OnMouseLeave := nil;
  end;
  inherited Destroy;
end;

procedure TMhDesignerCanvas.SetDocument(ADoc: TMhDesignerDoc);
begin
  FDoc := ADoc;
  ClampSelection;
  Invalidate;
end;

procedure TMhDesignerCanvas.SetResolutionMode(const AMode: string);
begin
  FResMode := Trim(AMode);
  if FResMode = '' then FResMode := 'auto';
  ParseResolutionMode(FResMode, FRefWidth, FRefHeight);
  if Assigned(FDoc) then
    RecalculateAnchoredWindows(FDoc, FRefWidth, FRefHeight);
  Invalidate;
end;

procedure TMhDesignerCanvas.SetTheme(AIsLight: Boolean);
begin
  FIsLight := AIsLight;
  Invalidate;
end;

procedure TMhDesignerCanvas.SetFitZoom;
begin
  FZoomFit := True;
  FPanX := 0;
  FPanY := 0;
  Invalidate;
  if Assigned(FOnZoomChanged) then FOnZoomChanged(Self);
end;

procedure TMhDesignerCanvas.SetPercentZoom;
begin
  FZoomFit := False;
  if FZoomScale <= 0 then FZoomScale := 1.0;
  FZoomScale := Min(4.0, Max(0.1, FZoomScale));
  Invalidate;
  if Assigned(FOnZoomChanged) then FOnZoomChanged(Self);
end;

procedure TMhDesignerCanvas.SetZoomPercent(AValue: Double);
begin
  FZoomScale := Min(4.0, Max(0.1, AValue));
  FZoomFit := False;
  Invalidate;
  if Assigned(FOnZoomChanged) then FOnZoomChanged(Self);
end;

procedure TMhDesignerCanvas.SetCanvasTextMode(AMode: TCanvasTextMode);
begin
  if FTextMode = AMode then Exit;
  FTextMode := AMode;
  Invalidate;
  if Assigned(FOnTextModeChanged) then FOnTextModeChanged(Self);
end;

procedure TMhDesignerCanvas.SetGlobalScale(AScalePercent: Integer);
begin
  if AScalePercent < 50 then AScalePercent := 50
  else if AScalePercent > 200 then AScalePercent := 200;
  FGlobalScale := AScalePercent / 100.0;
  Invalidate;
end;

function TMhDesignerCanvas.HoverAt(X, Y: Integer): Boolean;
var
  W, S, R, C: Integer;
  Changed: Boolean;
begin
  W := -1; S := -1; R := -1; C := -1;
  if Assigned(FDoc) and (FExternalDragId = '') and
     (not FDraggingWin) and (not FDraggingChip) and (not FDraggingPan) then
    HitTest(X, Y, W, S, R, C);
  if C < 0 then
  begin
    W := -1; S := -1; R := -1;
  end;
  Changed := (W <> FHoverWin) or (S <> FHoverSec) or (R <> FHoverRow) or (C <> FHoverChip);
  FHoverWin := W; FHoverSec := S; FHoverRow := R; FHoverChip := C;
  if Changed then Invalidate;
  Result := C >= 0;
end;

function TMhDesignerCanvas.TakeContextDoc(out ADocX, ADocY: Integer): Boolean;
begin
  Result := FContextDocValid;
  ADocX := FContextDocX;
  ADocY := FContextDocY;
  FContextDocValid := False;
end;

procedure TMhDesignerCanvas.PaintBoxMouseLeave(Sender: TObject);
begin
  FPaintBox.Cursor := crDefault;
  if (FHoverChip >= 0) and (not FDraggingChip) and (not FDraggingWin) then
  begin
    FHoverWin := -1; FHoverSec := -1; FHoverRow := -1; FHoverChip := -1;
  FContextDocX := 0; FContextDocY := 0; FContextDocValid := False;
    Invalidate;
  end;
end;

function TMhDesignerCanvas.HandleKeyDown(AKey: Word; AShift: TShiftState): Boolean;
begin
  Result := False;
  if FSelWin < 0 then Exit;
  if (AShift * [ssCtrl, ssAlt]) = [ssCtrl] then
  begin
    if AKey = Ord('Z') then
    begin
      if Assigned(FOnUndoRequest) then FOnUndoRequest(Self);
      Result := True;
    end
    else if AKey = Ord('Y') then
    begin
      if Assigned(FOnRedoRequest) then FOnRedoRequest(Self);
      Result := True;
    end
    else if AKey = Ord('X') then
    begin
      // Cut: copy to the internal clipboard, then remove (undoable).
      if Assigned(FOnCutRequest) then
      begin
        FOnCutRequest(Self);
        Result := True;
      end
      else if Assigned(FOnDeleteRequest) then
      begin
        FOnDeleteRequest(Self);
        Result := True;
      end;
    end
    else if AKey = Ord('C') then
    begin
      if Assigned(FOnCopyRequest) then
      begin
        FOnCopyRequest(Self);
        Result := True;
      end;
    end
    else if AKey = Ord('V') then
    begin
      if Assigned(FOnPasteRequest) then
      begin
        FOnPasteRequest(Self);
        Result := True;
      end;
    end;
    Exit;
  end;
  if (AShift * [ssCtrl, ssAlt]) <> [] then Exit;
  case AKey of
    VK_DELETE, VK_BACK:
      if Assigned(FOnDeleteRequest) then
      begin
        FOnDeleteRequest(Self);
        Result := True;
      end;
    VK_UP:
      if Assigned(FOnMoveRequest) then begin FOnMoveRequest(Self, 0); Result := True; end;
    VK_DOWN:
      if Assigned(FOnMoveRequest) then begin FOnMoveRequest(Self, 1); Result := True; end;
    VK_LEFT:
      if Assigned(FOnMoveRequest) then begin FOnMoveRequest(Self, 2); Result := True; end;
    VK_RIGHT:
      if Assigned(FOnMoveRequest) then begin FOnMoveRequest(Self, 3); Result := True; end;
  end;
end;

procedure TMhDesignerCanvas.ZoomStep(ADirection: Integer);
begin
  if ADirection > 0 then
    FZoomScale := Min(4.0, FZoomScale * 1.1)
  else if ADirection < 0 then
    FZoomScale := Max(0.1, FZoomScale / 1.1)
  else
    Exit;
  FZoomFit := False;
  Invalidate;
  if Assigned(FOnZoomChanged) then FOnZoomChanged(Self);
end;

procedure TMhDesignerCanvas.PaintBoxMouseWheel(Sender: TObject; Shift: TShiftState;
  WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
var
  Pixels: Integer;
begin
  Pixels := WheelDeltaToPixels(WheelDelta);
  if Pixels > 0 then
    ZoomStep(1)
  else if Pixels < 0 then
    ZoomStep(-1)
  else
    Exit;
  Handled := True;
end;

function TMhDesignerCanvas.HandleCustomWheel(AControl: TControl;
  ADeltaX, ADeltaY: Integer): Boolean;
var
  Delta: Integer;
begin
  Result := True;
  if AControl <> FPaintBox then
    Exit(False);
  Delta := ADeltaY;
  if Delta = 0 then
    Delta := ADeltaX;
  if Delta = 0 then
    Exit;
  FScrollAccum := FScrollAccum + Delta;
  // One zoom step per half wheel notch (24 px) keeps touchpad zoom calm.
  while Abs(FScrollAccum) >= 24 do
  begin
    if FScrollAccum > 0 then
    begin
      ZoomStep(1);
      Dec(FScrollAccum, 24);
    end
    else
    begin
      ZoomStep(-1);
      Inc(FScrollAccum, 24);
    end;
  end;
end;

procedure TMhDesignerCanvas.Invalidate;
begin
  if Assigned(FPaintBox) then
    FPaintBox.Invalidate;
end;

procedure TMhDesignerCanvas.ClampSelection;
begin
  if (not Assigned(FDoc)) or (FDoc.WindowCount = 0) then
  begin
    FSelWin := -1; FSelSec := -1; FSelRow := -1; FSelChip := -1;
    Exit;
  end;
  if FSelWin < 0 then
  begin
    // Explicit deselection (e.g. click on empty canvas): preserve
    // "no selection" instead of silently reselecting the first window.
    FSelSec := -1; FSelRow := -1; FSelChip := -1;
    Exit;
  end;
  if FSelWin >= FDoc.WindowCount then FSelWin := FDoc.WindowCount - 1;
  if FDoc.Windows[FSelWin].SectionCount = 0 then
  begin
    FSelSec := -1; FSelRow := -1; FSelChip := -1;
    Exit;
  end;
  if FSelSec < 0 then
  begin
    // Preserve window-level selection (Section = -1) so clicking the
    // window background/gaps can actually select the window.
    FSelRow := -1; FSelChip := -1;
    Exit;
  end;
  if FSelSec >= FDoc.Windows[FSelWin].SectionCount then
    FSelSec := FDoc.Windows[FSelWin].SectionCount - 1;
  if (FSelRow >= FDoc.Windows[FSelWin].Sections[FSelSec].RowCount) then
    FSelRow := FDoc.Windows[FSelWin].Sections[FSelSec].RowCount - 1;
  if FSelRow < 0 then
  begin
    FSelChip := -1;
    Exit;
  end;
  if FSelChip >= FDoc.Windows[FSelWin].Sections[FSelSec].Rows[FSelRow].ChipCount then
    FSelChip := FDoc.Windows[FSelWin].Sections[FSelSec].Rows[FSelRow].ChipCount - 1;
end;

procedure TMhDesignerCanvas.Select(AWin, ASec, ARow, AChip: Integer);
begin
  FSelWin := AWin;
  FSelSec := ASec;
  FSelRow := ARow;
  FSelChip := AChip;
  ClampSelection;
  Invalidate;
  if Assigned(FOnSelectionChanged) then
    FOnSelectionChanged(Self);
end;

function TMhDesignerCanvas.SelectionLevel: TMhSelectionLevel;
begin
  if FSelWin < 0 then Result := mslNone
  else if FSelSec < 0 then Result := mslWindow
  else if FSelRow < 0 then Result := mslSection
  else if FSelChip < 0 then Result := mslRow
  else Result := mslChip;
end;

procedure TMhDesignerCanvas.RenderDocToCanvas(ACanvas: TCanvas; const AClientRect: TRect;
  ACaptureHitBoxes, ADrawOverlays: Boolean; AMode: TCanvasTextMode);
var
  AvailW, AvailH, VpW, VpH, VpX, VpY: Integer;
  wi, si, ri, ci: Integer;
  Win: TMhWindow;
  Sec: TMhSection;
  Row: TMhRow;
  Chip: TMhChip;
  WinW, WinH, SecW, SecH, ChipW, ChipH: Integer;
  CurX, CurY, RowX, RowY, RowH, MaxRowW: Integer;
  UnscaledY, UnscaledRowH, UnscaledGapR: Integer;
  WinR, WinRealR, SecR, RowR, ChipR: TRect;
  WinPadPx: Integer;
  BgCol, AccCol, TxtCol: TColor;
  Alpha: Byte;
  Gx, Gy, GridStep: Integer;
  MockTxt: string;
  BarPct: Double;
  WavePts: array[0..7] of TPoint;
  k: Integer;
  Tok: TMhDesignerTokens;
  WinScale, SecScale, EffScale: Double;
  SecGapPx, SecContentLeft, SecTableW, RowCol, ChipCol, ChipSpan: Integer;
  SecColWidths, SecColX: TIntArray;
  EffAlign: TMhAlign;
  HoverR: TRect;
  HoverFound: Boolean;
  HoverTxt, HoverLbl, HoverEx: string;

  function S(V: Integer): Integer; inline;
  begin
    Result := Round(V * FScale);
  end;

  function SS(V: Integer; AScale: Double): Integer; inline;
  begin
    Result := S(Round(V * AScale));
  end;

  procedure DrawTagLabel(const R: TRect; const ATxt: string; AColor: TColor);
  var
    Txt: string;
    LW, LX, LY: Integer;
  begin
    Txt := ATxt;
    ACanvas.Font.Size := 8;
    ACanvas.Font.Style := [fsBold];
    // TextWidth underestimates rendered width under Qt DPI scaling; pad generously
    LW := Round(ACanvas.TextWidth(Txt) * 1.5) + 16;
    LX := R.Left;
    if LX + LW > FViewportRect.Right - 2 then
      LX := Max(FViewportRect.Left + 2, FViewportRect.Right - LW - 2);
    LY := R.Top - 18;
    if LY < FViewportRect.Top + 2 then
      LY := R.Top + 2;
    ACanvas.Brush.Style := bsSolid;
    ACanvas.Brush.Color := Tok.Accent;
    ACanvas.Pen.Color := Tok.Accent;
    ACanvas.FillRect(Rect(LX, LY, LX + LW, LY + 16));
    ACanvas.Font.Color := RGBToColor(6, 32, 46);
    ACanvas.Brush.Style := bsClear;
    ACanvas.TextOut(LX + 8, LY + 3, Txt);
    ACanvas.Font.Style := [];
  end;

  procedure DrawDimLabel(const R: TRect; AW, AH: Integer; AColor: TColor);
  begin
    DrawTagLabel(R, Format('%d × %d', [AW, AH]), AColor);
  end;

begin
  if ACaptureHitBoxes then
  begin
    SetLength(FWinBoxes, 0);
    SetLength(FSecBoxes, 0);
    SetLength(FRowBoxes, 0);
    SetLength(FChipBoxes, 0);
  end;

  Tok := DesignerTokens(FIsLight);

  // Outer canvas background
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := Tok.Bg;
  ACanvas.FillRect(AClientRect);

  AvailW := Max(100, AClientRect.Right - AClientRect.Left - 16);
  AvailH := Max(80, AClientRect.Bottom - AClientRect.Top - 16);
  if (FRefWidth <= 0) or (FRefHeight <= 0) then
  begin
    FRefWidth := 1920;
    FRefHeight := 1080;
  end;
  // Preview renders (ACaptureHitBoxes=False) always fit; interactive paint honors zoom mode
  if FZoomFit or (not ACaptureHitBoxes) then
    FScale := Min(AvailW / FRefWidth, AvailH / FRefHeight)
  else
    FScale := Min(4.0, Max(0.1, FZoomScale));
  VpW := Max(100, Round(FRefWidth * FScale));
  VpH := Max(80, Round(FRefHeight * FScale));
  VpX := AClientRect.Left + (AClientRect.Right - AClientRect.Left - VpW) div 2;
  VpY := AClientRect.Top + (AClientRect.Bottom - AClientRect.Top - VpH) div 2;
  if (not FZoomFit) and ACaptureHitBoxes then
  begin
    Inc(VpX, FPanX);
    Inc(VpY, FPanY);
  end;
  FViewportRect := Rect(VpX, VpY, VpX + VpW, VpY + VpH);

  // Simulated game screen viewport
  ACanvas.Brush.Color := Tok.ViewportBg;
  ACanvas.Pen.Color := Tok.ViewportBorder;
  ACanvas.Pen.Width := 1;
  ACanvas.Rectangle(FViewportRect);

  // Dot grid (theme-aware)
  if FShowGrid then
  begin
    GridStep := Max(16, S(96));
    ACanvas.Brush.Color := Tok.GridDot;
    Gx := FViewportRect.Left + GridStep;
    while Gx < FViewportRect.Right - 1 do
    begin
      Gy := FViewportRect.Top + GridStep;
      while Gy < FViewportRect.Bottom - 1 do
      begin
        ACanvas.FillRect(Rect(Gx, Gy, Gx + 2, Gy + 2));
        Inc(Gy, GridStep);
      end;
      Inc(Gx, GridStep);
    end;
  end;

  if ADrawOverlays then
  begin
    ACanvas.Font.Size := 8;
    ACanvas.Font.Color := Tok.Muted;
    ACanvas.Brush.Style := bsClear;
    ACanvas.TextOut(FViewportRect.Left + 8, FViewportRect.Bottom - 18,
      Format('%dx%d (%s)', [FRefWidth, FRefHeight, FResMode]));
  end;

  if not Assigned(FDoc) then Exit;

  for wi := 0 to FDoc.WindowCount - 1 do
  begin
    Win := FDoc.Windows[wi];
    WinScale := IfThen(Win.Scale > 0, Win.Scale, 1.0) * IfThen(FGlobalScale > 0, FGlobalScale, 1.0);
    MeasureDesignerWindow(Win, WinW, WinH, AMode, FGlobalScale);
    WinRealR := Rect(
      FViewportRect.Left + S(Win.PosX),
      FViewportRect.Top + S(Win.PosY),
      FViewportRect.Left + S(Win.PosX + WinW),
      FViewportRect.Top + S(Win.PosY + WinH)
    );
    WinR := WinRealR;
    if ADrawOverlays then
    begin
      // Editor-only margin around the window so its background/gaps are
      // actually clickable (sections otherwise fill the window entirely).
      WinPadPx := Max(6, S(Round(10 * WinScale)));
      WinR := Rect(WinR.Left - WinPadPx, WinR.Top - WinPadPx,
                   WinR.Right + WinPadPx, WinR.Bottom + WinPadPx);
    end;

    if ACaptureHitBoxes then
    begin
      SetLength(FWinBoxes, Length(FWinBoxes) + 1);
      FWinBoxes[High(FWinBoxes)].WinIdx := wi;
      FWinBoxes[High(FWinBoxes)].Rect := WinR;
    end;

    if Win.Background then
    begin
      ACanvas.Brush.Style := bsSolid;
      ACanvas.Brush.Color := RGBToColor(14, 18, 26);
      ACanvas.Pen.Color := RGBToColor(45, 55, 72);
      ACanvas.Rectangle(WinRealR);
    end;

    CurX := WinRealR.Left;
    CurY := WinRealR.Top;
    if Win.WindowAccentEdge = maeTop then
    begin
      AccCol := ParseHexToTColor(Win.WindowAccentColor, Tok.Accent, Alpha);
      ACanvas.Brush.Style := bsSolid;
      ACanvas.Brush.Color := AccCol;
      ACanvas.FillRect(Rect(WinRealR.Left, CurY, WinRealR.Right, CurY + Max(2, SS(Win.WindowAccentThickness * 2, WinScale))));
      Inc(CurY, Max(2, SS(Win.WindowAccentThickness * 2, WinScale)));
    end;

    for si := 0 to Win.SectionCount - 1 do
    begin
      Sec := Win.Sections[si];
      SecScale := IfThen(Sec.Scale > 0, Sec.Scale, 1.0);
      EffScale := WinScale * SecScale;
      MeasureDesignerSection(Sec, SecW, SecH, AMode, WinScale);
      SecR := Rect(CurX, CurY, CurX + S(SecW), CurY + S(SecH));

      if ACaptureHitBoxes then
      begin
        SetLength(FSecBoxes, Length(FSecBoxes) + 1);
        FSecBoxes[High(FSecBoxes)].WinIdx := wi;
        FSecBoxes[High(FSecBoxes)].SecIdx := si;
        FSecBoxes[High(FSecBoxes)].Rect := SecR;
      end;

      // Section background
      if Sec.BgColor <> '' then
        BgCol := ParseHexToTColor(Sec.BgColor, RGBToColor(20, 24, 34), Alpha)
      else
        BgCol := RGBToColor(20, 24, 34);
      ACanvas.Brush.Style := bsSolid;
      ACanvas.Brush.Color := BgCol;
      ACanvas.Pen.Color := RGBToColor(42, 52, 70);
      ACanvas.Rectangle(SecR);

      // Section accent edge
      AccCol := ParseHexToTColor(Sec.AccentColor, Tok.Accent, Alpha);
      if Sec.AccentEdge = maeTop then
      begin
        ACanvas.Brush.Color := AccCol;
        ACanvas.FillRect(Rect(SecR.Left, SecR.Top, SecR.Right, SecR.Top + Max(2, SS(Sec.AccentThickness * 2, EffScale))));
      end
      else if Sec.AccentEdge in [maeLeft, maeLeftRight] then
      begin
        ACanvas.Brush.Color := AccCol;
        ACanvas.FillRect(Rect(SecR.Left, SecR.Top, SecR.Left + Max(2, SS(Sec.AccentThickness * 2, EffScale)), SecR.Bottom));
        if Sec.AccentEdge = maeLeftRight then
        begin
          AccCol := ParseHexToTColor(Sec.AccentColor2, AccCol, Alpha);
          ACanvas.Brush.Color := AccCol;
          ACanvas.FillRect(Rect(SecR.Right - Max(2, SS(Sec.AccentThickness * 2, EffScale)), SecR.Top, SecR.Right, SecR.Bottom));
        end;
      end
      else if Sec.AccentEdge = maeRight then
      begin
        ACanvas.Brush.Color := AccCol;
        ACanvas.FillRect(Rect(SecR.Right - Max(2, SS(Sec.AccentThickness * 2, EffScale)), SecR.Top, SecR.Right, SecR.Bottom));
      end;

      // Rows inside section
      UnscaledGapR := Round(Sec.RowGap * EffScale);
      UnscaledY := Max(4, Round(Sec.Padding * EffScale));
      if Sec.AccentEdge = maeTop then
        Inc(UnscaledY, Max(2, Round(Sec.AccentThickness * 2 * EffScale)));

      SectionColumnWidths(Sec, AMode, EffScale, SecColWidths);
      SecGapPx := Max(2, SS(Sec.ColGap, EffScale));
      SecContentLeft := SecR.Left + Max(2, SS(Sec.Padding, EffScale));
      if Sec.AccentEdge in [maeLeft, maeLeftRight] then
        Inc(SecContentLeft, Max(2, SS(Sec.AccentThickness * 2, EffScale)));
      SetLength(SecColX, Length(SecColWidths));
      SecTableW := 0;
      for ci := 0 to High(SecColWidths) do
      begin
        if ci = 0 then
          SecColX[ci] := SecContentLeft
        else
          SecColX[ci] := SecColX[ci - 1] + S(SecColWidths[ci - 1]) + SecGapPx;
        SecTableW := SecColX[ci] + S(SecColWidths[ci]) - SecContentLeft;
      end;

      for ri := 0 to Sec.RowCount - 1 do
      begin
        Row := Sec.Rows[ri];
        RowX := SecContentLeft;

        UnscaledRowH := Max(4, Round(16 * EffScale));
        MaxRowW := 0;
        for ci := 0 to Row.ChipCount - 1 do
        begin
          MeasureDesignerChip(Row.Chips[ci], ChipW, ChipH, AMode, EffScale);
          if ChipH > UnscaledRowH then UnscaledRowH := ChipH;
          if ci > 0 then Inc(MaxRowW, Max(2, SS(Sec.ColGap, EffScale)));
          Inc(MaxRowW, S(ChipW));
        end;
        RowY := SecR.Top + S(UnscaledY);
        RowH := Max(1, (SecR.Top + S(UnscaledY + UnscaledRowH)) - RowY);
        if Length(SecColWidths) > 0 then
          MaxRowW := SecTableW;
        RowCol := 0;

        RowR := Rect(RowX, RowY, RowX + Max(MaxRowW, SS(40, EffScale)), RowY + RowH);
        if ACaptureHitBoxes then
        begin
          SetLength(FRowBoxes, Length(FRowBoxes) + 1);
          FRowBoxes[High(FRowBoxes)].WinIdx := wi;
          FRowBoxes[High(FRowBoxes)].SecIdx := si;
          FRowBoxes[High(FRowBoxes)].RowIdx := ri;
          FRowBoxes[High(FRowBoxes)].Rect := RowR;
        end;

        if Row.BgColor <> '' then
        begin
          ACanvas.Brush.Style := bsSolid;
          ACanvas.Brush.Color := ParseHexToTColor(Row.BgColor, BgCol, Alpha);
          ACanvas.FillRect(Rect(SecR.Left + 2, RowR.Top - 1, SecR.Right - 2, RowR.Bottom + 1));
        end;

        for ci := 0 to Row.ChipCount - 1 do
        begin
          Chip := Row.Chips[ci];
          MeasureDesignerChip(Chip, ChipW, ChipH, AMode, EffScale);
          ChipCol := RowCol;
          ChipSpan := Max(1, Chip.ColSpan);
          if Length(SecColWidths) > 0 then
            ChipR := Rect(SecColX[ChipCol], RowY,
              SecColX[Min(ChipCol + ChipSpan - 1, High(SecColWidths))] +
              S(SecColWidths[Min(ChipCol + ChipSpan - 1, High(SecColWidths))]), RowY + RowH)
          else
            ChipR := Rect(RowX, RowY, RowX + S(ChipW), RowY + RowH);

          if ACaptureHitBoxes then
          begin
            SetLength(FChipBoxes, Length(FChipBoxes) + 1);
            FChipBoxes[High(FChipBoxes)].WinIdx := wi;
            FChipBoxes[High(FChipBoxes)].SecIdx := si;
            FChipBoxes[High(FChipBoxes)].RowIdx := ri;
            FChipBoxes[High(FChipBoxes)].ChipIdx := ci;
            FChipBoxes[High(FChipBoxes)].Rect := ChipR;
          end;

          if Chip.BgColor <> '' then
          begin
            ACanvas.Brush.Style := bsSolid;
            ACanvas.Brush.Color := ParseHexToTColor(Chip.BgColor, BgCol, Alpha);
            ACanvas.FillRect(ChipR);
          end;

          // Editor-only chip piece: makes every chip's cell extents visible
          // (including spacers, which otherwise paint nothing). Preview
          // export renders with overlays off, so pieces never reach it.
          if ADrawOverlays then
          begin
            ACanvas.Brush.Style := bsClear;
            ACanvas.Pen.Color := Tok.Border;
            ACanvas.Pen.Width := 1;
            ACanvas.Rectangle(ChipR);
          end;

          // Per-cell border (runtime feature, also shown in previews):
          // stroked inside the chip rect, under the text.
          if Chip.BorderTop or Chip.BorderBottom or Chip.BorderLeft or Chip.BorderRight then
          begin
            ACanvas.Brush.Style := bsClear;
            ACanvas.Pen.Color := ParseHexToTColor(Chip.BorderColor,
              RGBToColor(255, 255, 255), Alpha);
            ACanvas.Pen.Width := Max(1, SS(Chip.BorderThickness, EffScale));
            if Chip.BorderTop then
              ACanvas.Line(ChipR.Left, ChipR.Top, ChipR.Right, ChipR.Top);
            if Chip.BorderBottom then
              ACanvas.Line(ChipR.Left, ChipR.Bottom - 1, ChipR.Right, ChipR.Bottom - 1);
            if Chip.BorderLeft then
              ACanvas.Line(ChipR.Left, ChipR.Top, ChipR.Left, ChipR.Bottom);
            if Chip.BorderRight then
              ACanvas.Line(ChipR.Right - 1, ChipR.Top, ChipR.Right - 1, ChipR.Bottom);
            ACanvas.Pen.Width := 1;
          end;

          TxtCol := ParseHexToTColor(Chip.Color, RGBToColor(241, 245, 249), Alpha);
          case Chip.Kind of
            mckDivider:
              begin
                ACanvas.Brush.Style := bsSolid;
                ACanvas.Brush.Color := ParseHexToTColor(Chip.Color, RGBToColor(51, 65, 85), Alpha);
                ACanvas.FillRect(Rect(SecR.Left + 4, (ChipR.Top + ChipR.Bottom) div 2,
                  SecR.Right - 4, (ChipR.Top + ChipR.Bottom) div 2 + 1));
              end;
            mckGraph:
              begin
                ACanvas.Brush.Style := bsSolid;
                ACanvas.Brush.Color := RGBToColor(15, 23, 36);
                ACanvas.Pen.Color := Tok.Accent;
                ACanvas.Rectangle(ChipR);
                for k := 0 to 7 do
                begin
                  WavePts[k].X := ChipR.Left + Round((ChipR.Right - ChipR.Left) * (k / 7.0));
                  WavePts[k].Y := ChipR.Bottom - 4 - ((k * 5 + 3) mod Max(6, ChipR.Bottom - ChipR.Top - 6));
                end;
                ACanvas.Polyline(WavePts);
              end;
            mckProgress:
              begin
                ACanvas.Brush.Style := bsSolid;
                ACanvas.Brush.Color := ParseHexToTColor(Chip.BgColor, RGBToColor(26, 44, 61), Alpha);
                ACanvas.FillRect(ChipR);
                BarPct := 0.68;
                ACanvas.Brush.Color := TxtCol;
                ACanvas.FillRect(Rect(ChipR.Left, ChipR.Top,
                  ChipR.Left + Round((ChipR.Right - ChipR.Left) * BarPct), ChipR.Bottom));
              end;
            mckSpacer:
              ; // empty cell
          else
            begin
              MockTxt := CanvasTextForChip(Chip, AMode);
              ACanvas.Brush.Style := bsClear;
              ACanvas.Font.Color := TxtCol;
              ACanvas.Font.Size := Max(7, Round(IfThen(Chip.FontSize > 0, Chip.FontSize, 18) * FScale * 0.65 * EffScale));
              EffAlign := Chip.Align;
              if EffAlign = maDefault then
              begin
                if ChipCol = 0 then EffAlign := maLeft else EffAlign := maRight;
              end;
              if (EffAlign = maRight) and (ChipR.Right - ChipR.Left > ACanvas.TextWidth(MockTxt)) then
                ACanvas.TextOut(ChipR.Right - ACanvas.TextWidth(MockTxt) - 2, ChipR.Top + 1, MockTxt)
              else if EffAlign = maCenter then
                ACanvas.TextOut(ChipR.Left + Max(0, (ChipR.Right - ChipR.Left -
                  ACanvas.TextWidth(MockTxt)) div 2), ChipR.Top + 1, MockTxt)
              else
                ACanvas.TextOut(ChipR.Left + 2, ChipR.Top + 1, MockTxt);
            end;
          end;

          // Selection highlight on chip
          if ADrawOverlays and (wi = FSelWin) and (si = FSelSec) and
             (ri = FSelRow) and (ci = FSelChip) then
          begin
            ACanvas.Brush.Style := bsClear;
            ACanvas.Pen.Color := Tok.SelChip;
            ACanvas.Pen.Width := 2;
            ACanvas.Rectangle(ChipR);
            ACanvas.Pen.Width := 1;
          end;

          Inc(RowX, S(ChipW) + Max(2, SS(Sec.ColGap, EffScale)));
          Inc(RowCol, ChipSpan);
        end;

        // Selection highlight on row (only when no chip below it is selected)
        if ADrawOverlays and (wi = FSelWin) and (si = FSelSec) and
           (ri = FSelRow) and (FSelChip < 0) then
        begin
          ACanvas.Brush.Style := bsClear;
          ACanvas.Pen.Color := Tok.SelRow;
          ACanvas.Pen.Width := 2;
          ACanvas.Rectangle(Rect(RowR.Left - 1, RowR.Top - 1, RowR.Right + 1, RowR.Bottom + 1));
          ACanvas.Pen.Width := 1;
        end
        else if ADrawOverlays and (wi = FSelWin) and (si = FSelSec) and
           (ri = FSelRow) and (FSelChip >= 0) then
        begin
          // Ancestor row of the selected chip: faint row color
          ACanvas.Brush.Style := bsClear;
          ACanvas.Pen.Color := Tok.SelRow;
          ACanvas.Pen.Width := 1;
          ACanvas.Rectangle(Rect(RowR.Left - 1, RowR.Top - 1, RowR.Right + 1, RowR.Bottom + 1));
        end;
        Inc(UnscaledY, UnscaledRowH + UnscaledGapR);
      end;

      // Selection highlight on section
      if ADrawOverlays and (wi = FSelWin) and (si = FSelSec) and (FSelRow < 0) then
      begin
        ACanvas.Brush.Style := bsClear;
        ACanvas.Pen.Color := Tok.Accent;
        ACanvas.Pen.Width := 2;
        ACanvas.Rectangle(SecR);
        ACanvas.Pen.Width := 1;
        DrawDimLabel(SecR, SecW, SecH, Tok.Accent);
      end
      else if ADrawOverlays and (wi = FSelWin) and (si = FSelSec) and (FSelRow >= 0) then
      begin
        // Ancestor section of the selected row/chip: faint accent outline
        ACanvas.Brush.Style := bsClear;
        ACanvas.Pen.Color := Tok.Accent;
        ACanvas.Pen.Width := 1;
        ACanvas.Rectangle(SecR);
      end;

      if Win.SectionDirection = msdHorizontal then
        Inc(CurX, S(SecW) + Max(0, SS(Win.SectionGap, WinScale)))
      else
        Inc(CurY, S(SecH) + Max(0, SS(Win.SectionGap, WinScale)));
    end;

    // Editor-only window boundary + title: makes the Window container
    // visible even when it has no background or sections fill it exactly.
    if ADrawOverlays then
    begin
      ACanvas.Brush.Style := bsClear;
      if (wi = FSelWin) and (FSelSec < 0) then
      begin
        // Window-level selection: violet outline + dimension label
        ACanvas.Pen.Color := Tok.SelWindow;
        ACanvas.Pen.Width := 2;
        ACanvas.Rectangle(Rect(WinR.Left - 2, WinR.Top - 2, WinR.Right + 2, WinR.Bottom + 2));
        ACanvas.Pen.Width := 1;
        DrawDimLabel(WinR, WinW, WinH, Tok.SelWindow);
      end
      else
      begin
        if wi = FSelWin then
          ACanvas.Pen.Color := Tok.SelWindow
        else
          ACanvas.Pen.Color := Tok.Muted;
        ACanvas.Pen.Style := psDash;
        ACanvas.Rectangle(Rect(WinR.Left - 2, WinR.Top - 2, WinR.Right + 2, WinR.Bottom + 2));
        ACanvas.Pen.Style := psSolid;
      end;
      if (Win.Title <> '') and (wi <> FSelWin) then
      begin
        ACanvas.Font.Size := 8;
        ACanvas.Font.Style := [fsBold];
        ACanvas.Font.Color := Tok.Muted;
        ACanvas.Brush.Style := bsClear;
        if WinR.Top - 14 >= FViewportRect.Top + 2 then
          ACanvas.TextOut(WinR.Left, WinR.Top - 14, Win.Title)
        else
          ACanvas.TextOut(WinR.Left + 4, WinR.Top + 3, Win.Title);
        ACanvas.Font.Style := [];
      end;
    end;
  end;

  // Drop target overlay during drag
  if ADrawOverlays and (FCurrentDrop.Kind <> dzNone) then
  begin
    ACanvas.Brush.Style := bsSolid;
    ACanvas.Brush.Color := Tok.Accent;
    ACanvas.Pen.Color := Tok.Accent;
    if FCurrentDrop.Kind = dzNewWindow then
    begin
      ACanvas.Brush.Style := bsClear;
      ACanvas.Pen.Width := 2;
      ACanvas.Rectangle(FCurrentDrop.IndicatorRect);
      ACanvas.Pen.Width := 1;
    end
    else
      ACanvas.FillRect(FCurrentDrop.IndicatorRect);
  end;

  // Hover chip tag: name + example value, hidden during drags / when equal
  if ADrawOverlays and (FHoverChip >= 0) and Assigned(FDoc) and
     (not FDraggingChip) and (not FDraggingWin) and (not FDraggingPan) and
     (FExternalDragId = '') then
  begin
    HoverFound := False;
    for k := 0 to High(FChipBoxes) do
      if (FChipBoxes[k].WinIdx = FHoverWin) and (FChipBoxes[k].SecIdx = FHoverSec) and
         (FChipBoxes[k].RowIdx = FHoverRow) and (FChipBoxes[k].ChipIdx = FHoverChip) then
      begin
        HoverR := FChipBoxes[k].Rect;
        HoverFound := True;
        Break;
      end;
    if HoverFound and (FHoverWin >= 0) and (FHoverWin < FDoc.WindowCount) and
       (FHoverSec >= 0) and (FHoverSec < FDoc.Windows[FHoverWin].SectionCount) and
       (FHoverRow >= 0) and (FHoverRow < FDoc.Windows[FHoverWin].Sections[FHoverSec].RowCount) and
       (FHoverChip < FDoc.Windows[FHoverWin].Sections[FHoverSec].Rows[FHoverRow].ChipCount) then
    begin
      Chip := FDoc.Windows[FHoverWin].Sections[FHoverSec].Rows[FHoverRow].Chips[FHoverChip];
      HoverLbl := Chip.DisplayLabel;
      HoverEx := MockTextForChip(Chip);
      if HoverLbl <> HoverEx then
      begin
        if AMode = ctmLabels then
          HoverTxt := HoverLbl + ' · ' + HoverEx
        else
          HoverTxt := HoverEx + ' · ' + HoverLbl;
        HoverTxt := HoverTxt + ' · ' + Format('%d × %d',
          [HoverR.Right - HoverR.Left, HoverR.Bottom - HoverR.Top]);
        DrawTagLabel(HoverR, HoverTxt, Tok.Accent);
      end;
    end;
  end;
end;

procedure TMhDesignerCanvas.PaintBoxPaint(Sender: TObject);
begin
  if not Assigned(FPaintBox) then Exit;
  RenderDocToCanvas(FPaintBox.Canvas, FPaintBox.ClientRect, True, True, FTextMode);
end;

function TMhDesignerCanvas.HitTest(X, Y: Integer; out AWin, ASec, ARow, AChip: Integer): Boolean;
var
  i: Integer;
  Pt: TPoint;
begin
  Result := False;
  AWin := -1; ASec := -1; ARow := -1; AChip := -1;
  Pt := Point(X, Y);

  for i := High(FChipBoxes) downto 0 do
    if PtInRect(FChipBoxes[i].Rect, Pt) then
    begin
      AWin := FChipBoxes[i].WinIdx;
      ASec := FChipBoxes[i].SecIdx;
      ARow := FChipBoxes[i].RowIdx;
      AChip := FChipBoxes[i].ChipIdx;
      Exit(True);
    end;

  for i := High(FRowBoxes) downto 0 do
    if PtInRect(FRowBoxes[i].Rect, Pt) then
    begin
      AWin := FRowBoxes[i].WinIdx;
      ASec := FRowBoxes[i].SecIdx;
      ARow := FRowBoxes[i].RowIdx;
      Exit(True);
    end;

  for i := High(FSecBoxes) downto 0 do
    if PtInRect(FSecBoxes[i].Rect, Pt) then
    begin
      AWin := FSecBoxes[i].WinIdx;
      ASec := FSecBoxes[i].SecIdx;
      Exit(True);
    end;

  for i := High(FWinBoxes) downto 0 do
    if PtInRect(FWinBoxes[i].Rect, Pt) then
    begin
      AWin := FWinBoxes[i].WinIdx;
      Exit(True);
    end;
end;

function TMhDesignerCanvas.ComputeDropTarget(X, Y: Integer): TMhDropTarget;
var
  i, MidX, MidY, EdgeTol: Integer;
  Pt: TPoint;
  BestSec: Integer;
begin
  Result.Kind := dzNone;
  Result.WinIdx := -1;
  Result.SecIdx := -1;
  Result.RowIdx := -1;
  Result.ChipIdx := -1;
  Result.CanvasX := 32;
  Result.CanvasY := 32;
  Result.IndicatorRect := Rect(0, 0, 0, 0);
  Pt := Point(X, Y);

  // 1) Over an existing chip -> insert beside it in the same row, or new row if near top/bottom edge
  for i := High(FChipBoxes) downto 0 do
    if PtInRect(FChipBoxes[i].Rect, Pt) then
    begin
      Result.WinIdx := FChipBoxes[i].WinIdx;
      Result.SecIdx := FChipBoxes[i].SecIdx;
      Result.RowIdx := FChipBoxes[i].RowIdx;
      EdgeTol := Max(8, (FChipBoxes[i].Rect.Bottom - FChipBoxes[i].Rect.Top) div 3);
      if (Y - FChipBoxes[i].Rect.Top) <= EdgeTol then
      begin
        Result.Kind := dzRowInsert;
        Result.IndicatorRect := Rect(FChipBoxes[i].Rect.Left, FChipBoxes[i].Rect.Top - 2,
          FChipBoxes[i].Rect.Right + 24, FChipBoxes[i].Rect.Top + 2);
        Exit;
      end
      else if (FChipBoxes[i].Rect.Bottom - Y) <= EdgeTol then
      begin
        Result.Kind := dzRowInsert;
        Result.RowIdx := FChipBoxes[i].RowIdx + 1;
        Result.IndicatorRect := Rect(FChipBoxes[i].Rect.Left, FChipBoxes[i].Rect.Bottom - 1,
          FChipBoxes[i].Rect.Right + 24, FChipBoxes[i].Rect.Bottom + 3);
        Exit;
      end;

      Result.Kind := dzChipInsert;
      MidX := (FChipBoxes[i].Rect.Left + FChipBoxes[i].Rect.Right) div 2;
      if X <= MidX then
      begin
        Result.ChipIdx := FChipBoxes[i].ChipIdx;
        Result.IndicatorRect := Rect(FChipBoxes[i].Rect.Left - 2, FChipBoxes[i].Rect.Top,
          FChipBoxes[i].Rect.Left + 2, FChipBoxes[i].Rect.Bottom);
      end
      else
      begin
        Result.ChipIdx := FChipBoxes[i].ChipIdx + 1;
        Result.IndicatorRect := Rect(FChipBoxes[i].Rect.Right - 2, FChipBoxes[i].Rect.Top,
          FChipBoxes[i].Rect.Right + 2, FChipBoxes[i].Rect.Bottom);
      end;
      Exit;
    end;

  // 2) Over a section -> insert a new row between rows
  BestSec := -1;
  for i := High(FSecBoxes) downto 0 do
    if PtInRect(FSecBoxes[i].Rect, Pt) then
    begin
      BestSec := i;
      Break;
    end;

  if BestSec >= 0 then
  begin
    Result.Kind := dzRowInsert;
    Result.WinIdx := FSecBoxes[BestSec].WinIdx;
    Result.SecIdx := FSecBoxes[BestSec].SecIdx;
    Result.RowIdx := 0;
    for i := 0 to High(FRowBoxes) do
      if (FRowBoxes[i].WinIdx = Result.WinIdx) and (FRowBoxes[i].SecIdx = Result.SecIdx) then
      begin
        MidY := (FRowBoxes[i].Rect.Top + FRowBoxes[i].Rect.Bottom) div 2;
        if Y > MidY then
          Result.RowIdx := FRowBoxes[i].RowIdx + 1;
      end;
    Result.IndicatorRect := Rect(FSecBoxes[BestSec].Rect.Left + 4, Y - 2,
      FSecBoxes[BestSec].Rect.Right - 4, Y + 2);
    Exit;
  end;

  // 3) Empty canvas inside viewport -> create new window
  if PtInRect(FViewportRect, Pt) and (FScale > 0) then
  begin
    Result.Kind := dzNewWindow;
    Result.CanvasX := Max(0, Round((X - FViewportRect.Left) / FScale));
    Result.CanvasY := Max(0, Round((Y - FViewportRect.Top) / FScale));
    Result.IndicatorRect := Rect(X, Y, X + 64, Y + 26);
  end;
end;

procedure TMhDesignerCanvas.ApplyDropAction(const ATarget: TMhDropTarget; AChip: TMhChip);
var
  W: TMhWindow;
  S: TMhSection;
  R: TMhRow;
  TargetWin, TargetSec, TargetRow, TargetChip: Integer;
begin
  if (not Assigned(FDoc)) or (not Assigned(AChip)) then Exit;

  case ATarget.Kind of
    dzChipInsert:
      begin
        TargetWin := ATarget.WinIdx;
        TargetSec := ATarget.SecIdx;
        TargetRow := ATarget.RowIdx;
        TargetChip := ATarget.ChipIdx;
        R := FDoc.Windows[TargetWin].Sections[TargetSec].Rows[TargetRow];
        R.InsertChip(TargetChip, AChip);
        Select(TargetWin, TargetSec, TargetRow, TargetChip);
      end;
    dzRowInsert:
      begin
        TargetWin := ATarget.WinIdx;
        TargetSec := ATarget.SecIdx;
        TargetRow := ATarget.RowIdx;
        S := FDoc.Windows[TargetWin].Sections[TargetSec];
        R := TMhRow.Create;
        R.AddChip(AChip);
        S.InsertRow(TargetRow, R);
        Select(TargetWin, TargetSec, TargetRow, 0);
      end;
    dzNewWindow:
      begin
        W := TMhWindow.Create;
        W.Title := 'Window ' + IntToStr(FDoc.WindowCount + 1);
        W.PosX := ATarget.CanvasX;
        W.PosY := ATarget.CanvasY;
        W.Background := True;
        S := TMhSection.Create;
        S.Title := 'Main';
        R := TMhRow.Create;
        R.AddChip(AChip);
        S.AddRow(R);
        W.AddSection(S);
        FDoc.AddWindow(W);
        Select(FDoc.WindowCount - 1, 0, 0, 0);
      end;
  else
    AChip.Free;
  end;
end;

procedure TMhDesignerCanvas.InsertChipFromCatalog(const ACatalogId: string;
  AAtCursorX: Integer; AAtCursorY: Integer);
var
  Chip: TMhChip;
  Target: TMhDropTarget;
  W: TMhWindow;
  S: TMhSection;
  R: TMhRow;
begin
  if not Assigned(FDoc) then Exit;
  Chip := CreateChipFromCatalog(ACatalogId);

  if (AAtCursorX >= 0) and (AAtCursorY >= 0) then
  begin
    Target := ComputeDropTarget(AAtCursorX, AAtCursorY);
    if Target.Kind <> dzNone then
    begin
      ApplyDropAction(Target, Chip);
      if Assigned(FOnMutated) then FOnMutated(Self);
      Exit;
    end;
  end;

  // Double-click / quick insert into active selection
  FDoc.EnsureNonEmpty;
  ClampSelection;
  W := FDoc.Windows[Max(0, FSelWin)];
  if W.SectionCount = 0 then
    W.AddSection(TMhSection.Create);
  S := W.Sections[Max(0, FSelSec)];
  R := TMhRow.Create;
  R.AddChip(Chip);
  if (FSelRow >= 0) and (FSelRow < S.RowCount) then
  begin
    S.InsertRow(FSelRow + 1, R);
    Select(Max(0, FSelWin), Max(0, FSelSec), FSelRow + 1, 0);
  end
  else
  begin
    S.AddRow(R);
    Select(Max(0, FSelWin), Max(0, FSelSec), S.RowCount - 1, 0);
  end;
  if Assigned(FOnMutated) then FOnMutated(Self);
end;

procedure TMhDesignerCanvas.BeginExternalDrag(const ACatalogId: string);
begin
  FExternalDragId := ACatalogId;
end;

procedure TMhDesignerCanvas.CancelExternalDrag;
begin
  FExternalDragId := '';
  FCurrentDrop.Kind := dzNone;
  Invalidate;
end;

function TMhDesignerCanvas.SelectedLevelRect(out ARect: TRect): Boolean;
var
  i: Integer;
begin
  Result := False;
  ARect := Rect(0, 0, 0, 0);
  if not Assigned(FDoc) then Exit;
  if SelectionLevel = mslWindow then
  begin
    for i := 0 to High(FWinBoxes) do
      if FWinBoxes[i].WinIdx = FSelWin then
      begin
        ARect := FWinBoxes[i].Rect;
        Exit(True);
      end;
  end
  else if SelectionLevel = mslSection then
  begin
    for i := 0 to High(FSecBoxes) do
      if (FSecBoxes[i].WinIdx = FSelWin) and (FSecBoxes[i].SecIdx = FSelSec) then
      begin
        ARect := FSecBoxes[i].Rect;
        Exit(True);
      end;
  end;
end;

function TMhDesignerCanvas.ResizeEdgeAt(X, Y: Integer): Integer;
var
  R: TRect;
begin
  Result := 0;
  if FResizing then Exit;
  if not SelectedLevelRect(R) then Exit;
  if (X < R.Left - 6) or (X > R.Right + 6) or (Y < R.Top - 6) or (Y > R.Bottom + 6) then
    Exit;
  if Abs(X - R.Left) <= 6 then Result := Result or 1;
  if Abs(X - R.Right) <= 6 then Result := Result or 2;
  if Abs(Y - R.Top) <= 6 then Result := Result or 4;
  if Abs(Y - R.Bottom) <= 6 then Result := Result or 8;
end;

function TMhDesignerCanvas.ResizeHandleAt(X, Y: Integer): Integer;
begin
  Result := ResizeEdgeAt(X, Y);
end;

function TMhDesignerCanvas.BeginResize(X, Y: Integer): Boolean;
var
  R: TRect;
  Edge: Integer;
  DX, DY: Integer;
begin
  Result := False;
  Edge := ResizeEdgeAt(X, Y);
  if Edge = 0 then Exit;
  if not SelectedLevelRect(R) then Exit;
  if SelectionLevel = mslWindow then
  begin
    if (FSelWin < 0) or (FSelWin >= FDoc.WindowCount) then Exit;
    FResizeStartScale := IfThen(FDoc.Windows[FSelWin].Scale > 0, FDoc.Windows[FSelWin].Scale, 1.0);
    FResizeWin := FSelWin;
    FResizeSec := -1;
  end
  else if SelectionLevel = mslSection then
  begin
    if (FSelWin < 0) or (FSelWin >= FDoc.WindowCount) or
       (FSelSec < 0) or (FSelSec >= FDoc.Windows[FSelWin].SectionCount) then Exit;
    FResizeStartScale := IfThen(FDoc.Windows[FSelWin].Sections[FSelSec].Scale > 0,
      FDoc.Windows[FSelWin].Sections[FSelSec].Scale, 1.0);
    FResizeWin := FSelWin;
    FResizeSec := FSelSec;
  end
  else
    Exit;
  // Anchor = opposite corner from the grabbed edge(s)
  FResizeAnchor := Point(
    IfThen((Edge and 1) <> 0, R.Right, R.Left),
    IfThen((Edge and 4) <> 0, R.Bottom, R.Top));
  DX := X - FResizeAnchor.X;
  DY := Y - FResizeAnchor.Y;
  FResizeStartDist := Sqrt(DX * DX + DY * DY);
  if FResizeStartDist < 8 then Exit;
  FResizing := True;
  FHasDragged := False;
  Result := True;
end;

procedure TMhDesignerCanvas.PaintBoxMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  W, S, R, C: Integer;
begin
  if (not Assigned(FDoc)) then Exit;
  // Move keyboard focus to the canvas panel: PaintBox cannot focus, so
  // without this Delete/Ctrl+Z/Ctrl+X would keep going to (or be blocked
  // by) the last text-entry control that had focus.
  if Assigned(FPaintBox) and Assigned(FPaintBox.Parent) then
    FPaintBox.Parent.SetFocus;
  if Button = mbRight then
  begin
    FContextDocValid := False;
    if FScale > 0 then
    begin
      FContextDocX := Max(0, Round((X - FViewportRect.Left) / FScale));
      FContextDocY := Max(0, Round((Y - FViewportRect.Top) / FScale));
      FContextDocX := (FContextDocX div 8) * 8;
      FContextDocY := (FContextDocY div 8) * 8;
      FContextDocValid := True;
    end;
    if Assigned(FOnContextRequest) then FOnContextRequest(Self);
    Exit;
  end;
  if Button <> mbLeft then Exit;
  if BeginResize(X, Y) then Exit;
  if HitTest(X, Y, W, S, R, C) then
  begin
    Select(W, S, R, C);
    FDragStartMouse := Point(X, Y);
    FHasDragged := False;
    if (ssAlt in Shift) or (C < 0) then
    begin
      FDraggingWin := True;
      FDragWinIdx := W;
      FDragStartWinPos := Point(FDoc.Windows[W].PosX, FDoc.Windows[W].PosY);
    end
    else
    begin
      FDraggingChip := True;
      FDragSrcWin := W;
      FDragSrcSec := S;
      FDragSrcRow := R;
      FDragSrcChip := C;
    end;
  end
  else if not FZoomFit then
  begin
    // Drag on empty canvas pans in percent-zoom mode (plain click still deselects)
    FDraggingPan := True;
    FPanLastMouse := Point(X, Y);
    FHasDragged := False;
  end
  else
    Select(-1, -1, -1, -1);
end;

procedure TMhDesignerCanvas.PaintBoxMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  DX, DY, NewX, NewY, Edge: Integer;
  Win: TMhWindow;
  Dist, NewScale: Double;
begin
  if not Assigned(FDoc) then Exit;
  if FResizing then
  begin
    DX := X - FResizeAnchor.X;
    DY := Y - FResizeAnchor.Y;
    Dist := Sqrt(DX * DX + DY * DY);
    if FResizeStartDist > 1 then
    begin
      NewScale := Round(FResizeStartScale * (Dist / FResizeStartDist) * 20) / 20;
      NewScale := Min(3.0, Max(0.5, NewScale));
      if FResizeSec >= 0 then
        FDoc.Windows[FResizeWin].Sections[FResizeSec].Scale := NewScale
      else
        FDoc.Windows[FResizeWin].Scale := NewScale;
      FHasDragged := True;
      Invalidate;
    end;
  end
  else if FDraggingPan then
  begin
    if (Abs(X - FPanLastMouse.X) > 3) or (Abs(Y - FPanLastMouse.Y) > 3) then
      FHasDragged := True;
    if FHasDragged then
    begin
      Inc(FPanX, X - FPanLastMouse.X);
      Inc(FPanY, Y - FPanLastMouse.Y);
      Invalidate;
    end;
    FPanLastMouse := Point(X, Y);
  end
  else if FDraggingWin and (FDragWinIdx >= 0) and (FDragWinIdx < FDoc.WindowCount) and (FScale > 0) then
  begin
    if (Abs(X - FDragStartMouse.X) > 3) or (Abs(Y - FDragStartMouse.Y) > 3) then
      FHasDragged := True;
    if FHasDragged then
    begin
      Win := FDoc.Windows[FDragWinIdx];
      DX := Round((X - FDragStartMouse.X) / FScale);
      DY := Round((Y - FDragStartMouse.Y) / FScale);
      NewX := Max(0, FDragStartWinPos.X + DX);
      NewY := Max(0, FDragStartWinPos.Y + DY);
      // 8px grid snap
      NewX := (NewX div 8) * 8;
      NewY := (NewY div 8) * 8;
      Win.PosX := NewX;
      Win.PosY := NewY;
      Win.Anchor := manNone;
      Invalidate;
    end;
  end
  else if FDraggingChip then
  begin
    if (Abs(X - FDragStartMouse.X) > 5) or (Abs(Y - FDragStartMouse.Y) > 5) then
      FHasDragged := True;
    if FHasDragged then
    begin
      FCurrentDrop := ComputeDropTarget(X, Y);
      Invalidate;
    end;
  end
  else
  begin
    Edge := ResizeEdgeAt(X, Y);
    if Edge <> 0 then
    begin
      if (Edge = 1) or (Edge = 2) then
        FPaintBox.Cursor := crSizeWE
      else if (Edge = 4) or (Edge = 8) then
        FPaintBox.Cursor := crSizeNS
      else if (Edge = 5) or (Edge = 10) then
        FPaintBox.Cursor := crSizeNWSE
      else
        FPaintBox.Cursor := crSizeNESW;
    end
    else
      FPaintBox.Cursor := crDefault;
    HoverAt(X, Y);
  end;
end;

procedure TMhDesignerCanvas.PaintBoxMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  Target: TMhDropTarget;
  MovedChip: TMhChip;
  SrcRow: TMhRow;
  SrcSec: TMhSection;
begin
  if FResizing then
  begin
    FResizing := False;
    FPaintBox.Cursor := crDefault;
    if Assigned(FOnMutated) then
      FOnMutated(Self);
    Exit;
  end;

  if FDraggingPan then
  begin
    FDraggingPan := False;
    if not FHasDragged then
      Select(-1, -1, -1, -1);
    Exit;
  end;

  if FDraggingWin then
  begin
    FDraggingWin := False;
    if FHasDragged and Assigned(FOnMutated) then
      FOnMutated(Self);
    Exit;
  end;

  if FDraggingChip then
  begin
    FDraggingChip := False;
    if FHasDragged then
    begin
      Target := ComputeDropTarget(X, Y);
      FCurrentDrop.Kind := dzNone;
      if (Target.Kind <> dzNone) and Assigned(FDoc) and
         (FDragSrcWin >= 0) and (FDragSrcWin < FDoc.WindowCount) then
      begin
        SrcSec := FDoc.Windows[FDragSrcWin].Sections[FDragSrcSec];
        SrcRow := SrcSec.Rows[FDragSrcRow];
        MovedChip := SrcRow.Chips[FDragSrcChip].Clone;
        // Adjust target index if moving within same row/section
        if (Target.Kind = dzChipInsert) and
           (Target.WinIdx = FDragSrcWin) and (Target.SecIdx = FDragSrcSec) and
           (Target.RowIdx = FDragSrcRow) and (Target.ChipIdx > FDragSrcChip) then
          Dec(Target.ChipIdx);
        SrcRow.DeleteChip(FDragSrcChip);
        if SrcRow.ChipCount = 0 then
        begin
          if (Target.Kind in [dzChipInsert, dzRowInsert]) and
             (Target.WinIdx = FDragSrcWin) and (Target.SecIdx = FDragSrcSec) and
             (Target.RowIdx > FDragSrcRow) then
            Dec(Target.RowIdx);
          SrcSec.DeleteRow(FDragSrcRow);
        end;
        ApplyDropAction(Target, MovedChip);
        if Assigned(FOnMutated) then FOnMutated(Self);
      end;
      Invalidate;
    end;
  end;
end;

procedure TMhDesignerCanvas.PaintBoxDragOver(Sender, Source: TObject; X, Y: Integer;
  State: TDragState; var Accept: Boolean);
begin
  Accept := (FExternalDragId <> '') and Assigned(FDoc);
  if Accept then
  begin
    if State = dsDragLeave then
      FCurrentDrop.Kind := dzNone
    else
      FCurrentDrop := ComputeDropTarget(X, Y);
    Invalidate;
  end;
end;

procedure TMhDesignerCanvas.PaintBoxDragDrop(Sender, Source: TObject; X, Y: Integer);
var
  Id: string;
begin
  Id := FExternalDragId;
  FExternalDragId := '';
  FCurrentDrop.Kind := dzNone;
  if Id <> '' then
    InsertChipFromCatalog(Id, X, Y)
  else
    Invalidate;
end;

function TMhDesignerCanvas.RenderPreviewPng(AOutStream: TStream; AWidth, AHeight: Integer): Boolean;
var
  Bmp: TBitmap;
  Png: TPortableNetworkGraphic;
begin
  Result := False;
  if (not Assigned(AOutStream)) or (not Assigned(FDoc)) then Exit;
  Bmp := TBitmap.Create;
  Png := TPortableNetworkGraphic.Create;
  try
    Bmp.SetSize(AWidth, AHeight);
    RenderDocToCanvas(Bmp.Canvas, Rect(0, 0, AWidth, AHeight), False, False, ctmValues);
    Png.Assign(Bmp);
    Png.SaveToStream(AOutStream);
    Result := AOutStream.Size > 0;
  finally
    Png.Free;
    Bmp.Free;
  end;
end;

end.
