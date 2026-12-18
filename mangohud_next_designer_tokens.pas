unit mangohud_next_designer_tokens;

{$mode objfpc}{$H+}

interface

uses
  Graphics;

type
  TMhDesignerTokens = record
    Bg: TColor;
    Panel: TColor;
    Border: TColor;
    Text: TColor;
    Muted: TColor;
    Accent: TColor;
    GridDot: TColor;
    ViewportBg: TColor;
    ViewportBorder: TColor;
    SelWindow: TColor;
    SelRow: TColor;
    SelChip: TColor;
  end;

function DesignerTokens(AIsLight: Boolean): TMhDesignerTokens;

implementation

function DesignerTokens(AIsLight: Boolean): TMhDesignerTokens;
begin
  if AIsLight then
  begin
    Result.Bg := RGBToColor(241, 245, 249);
    Result.Panel := RGBToColor(255, 255, 255);
    Result.Border := RGBToColor(200, 200, 200);
    Result.Text := RGBToColor(30, 41, 59);
    Result.Muted := RGBToColor(100, 116, 139);
    Result.Accent := RGBToColor(14, 165, 233);
    Result.GridDot := RGBToColor(203, 213, 225);
    Result.ViewportBg := RGBToColor(248, 250, 252);
    Result.ViewportBorder := RGBToColor(203, 213, 225);
    Result.SelWindow := RGBToColor(124, 58, 237);
    Result.SelRow := RGBToColor(22, 163, 74);
    Result.SelChip := RGBToColor(217, 119, 6);
  end
  else
  begin
    Result.Bg := RGBToColor(15, 23, 42);
    Result.Panel := RGBToColor(24, 34, 56);
    Result.Border := RGBToColor(55, 70, 108);
    Result.Text := RGBToColor(255, 255, 255);
    Result.Muted := RGBToColor(148, 163, 184);
    Result.Accent := RGBToColor(48, 190, 240);
    Result.GridDot := RGBToColor(38, 55, 84);
    Result.ViewportBg := RGBToColor(18, 22, 32);
    Result.ViewportBorder := RGBToColor(55, 70, 108);
    Result.SelWindow := RGBToColor(167, 139, 250);
    Result.SelRow := RGBToColor(74, 222, 128);
    Result.SelChip := RGBToColor(251, 191, 36);
  end;
end;

end.
