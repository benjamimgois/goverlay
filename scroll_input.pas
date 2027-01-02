unit scroll_input;

{$mode objfpc}{$H+}
{$modeswitch advancedrecords}

// ---------------------------------------------------------------------------
//  Shared normalization for mouse-wheel / touchpad scroll deltas.
//
//  Qt6/LCL on Linux maps only QWheelEvent::angleDelta into LCL's WheelDelta;
//  smooth/high-resolution touchpads (such as the Steam Deck touchpad) can
//  report movement through pixelDelta while angleDelta is zero or very small.
//  The helpers below convert both representations to pixels and accumulate
//  fractional deltas so no movement is lost.
// ---------------------------------------------------------------------------

interface

const
  WHEEL_ANGLE_PER_NOTCH = 120;
  WHEEL_PIXELS_PER_NOTCH = 48;

type
  TWheelDeltaAccumulator = record
    Accum: Double;
    procedure Reset;
    function Feed(AAngleDelta, APixelDelta: Integer): Integer;
  end;

{ Convert a wheel delta to pixels without accumulation. pixelDelta wins when
  present; otherwise angleDelta is scaled to 48 px per 120-unit notch. }
function NormalizeWheelDelta(AAngleDelta, APixelDelta: Integer): Integer;

{ Convert LCL WheelDelta (120 per notch) to pixels, guaranteeing a minimum
  one-pixel step for any non-zero input. }
function WheelDeltaToPixels(AWheelDelta: Integer): Integer;

{ Convert normalized pixels back to LCL WheelDelta units (120 per notch). }
function WheelPixelsToDelta(APixels: Integer): Integer;

{ Positive pixel delta means wheel-up (scroll toward the start), matching Qt's
  angleDelta sign, so the resulting scrollbar position decreases. }
function ScrollPositionAfterWheel(APosition, APixelDelta, AMaxPosition: Integer): Integer;

implementation

uses
  SysUtils, Math;

procedure TWheelDeltaAccumulator.Reset;
begin
  Accum := 0;
end;

function NormalizeWheelDelta(AAngleDelta, APixelDelta: Integer): Integer;
var
  Raw: Double;
begin
  if APixelDelta <> 0 then
    Raw := APixelDelta
  else
    Raw := AAngleDelta * WHEEL_PIXELS_PER_NOTCH / WHEEL_ANGLE_PER_NOTCH;
  Result := Trunc(Raw);
end;

function TWheelDeltaAccumulator.Feed(AAngleDelta, APixelDelta: Integer): Integer;
var
  Raw: Double;
begin
  if (AAngleDelta = 0) and (APixelDelta = 0) then
    Exit(0);

  if APixelDelta <> 0 then
    Raw := APixelDelta
  else
    Raw := AAngleDelta * WHEEL_PIXELS_PER_NOTCH / WHEEL_ANGLE_PER_NOTCH;

  if Raw = 0 then
    Exit(0);

  // A direction reversal discards leftover sub-pixel movement from the
  // opposite direction, avoiding sticky scroll after a flick back.
  if ((Accum > 0) and (Raw < 0)) or ((Accum < 0) and (Raw > 0)) then
    Accum := 0;

  Accum := Accum + Raw;
  Result := Trunc(Accum);
  Accum := Accum - Result;
end;

function WheelDeltaToPixels(AWheelDelta: Integer): Integer;
var
  Raw: Double;
begin
  if AWheelDelta = 0 then
    Exit(0);
  Raw := AWheelDelta * WHEEL_PIXELS_PER_NOTCH / WHEEL_ANGLE_PER_NOTCH;
  if Abs(Raw) < 1.0 then
  begin
    if AWheelDelta > 0 then
      Result := 1
    else
      Result := -1;
  end
  else
    Result := Trunc(Raw);
end;

function WheelPixelsToDelta(APixels: Integer): Integer;
begin
  if APixels = 0 then
    Exit(0);
  Result := Round(APixels * WHEEL_ANGLE_PER_NOTCH / WHEEL_PIXELS_PER_NOTCH);
  if Result = 0 then
  begin
    if APixels > 0 then
      Result := 1
    else
      Result := -1;
  end;
end;

function ScrollPositionAfterWheel(APosition, APixelDelta, AMaxPosition: Integer): Integer;
begin
  if AMaxPosition < 0 then
    AMaxPosition := 0;
  Result := APosition - APixelDelta;
  if Result < 0 then
    Result := 0
  else if Result > AMaxPosition then
    Result := AMaxPosition;
end;

end.
