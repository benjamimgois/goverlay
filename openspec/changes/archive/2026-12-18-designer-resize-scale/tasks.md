# Tasks

## 1. Scale Model and Measurement

- [x] 1.1 Add `Scale` (default 1.0) to `TMhWindow`/`TMhSection` with JSON round-trip (omitted when 1.0), `Clone`/`Assign` copying; verify a scale value survives save/load and legacy JSON without the field loads as 1.0.
- [x] 1.2 Thread composed scale through `MeasureDesignerChip/Section/Window` (effective font, chip padding, section padding/gaps, window section gap) and the render font-size formula; verify at scale 1.5 a section's chips measure/render 1.5× and sibling sections are unchanged, and scale 1.0 rendering is unchanged.

## 2. YAML Bake-In

- [x] 2.1 Pass the global base font size into `CompileHudYaml` and bake scale into chip `font_size` emission (explicit when chip font set or composed scale ≠ 1.0), section padding/gaps, window section gap, and accent thicknesses; verify compiled YAML for a 2.0-scaled window shows doubled font sizes and for an unscaled document is byte-identical to before (assert in test).

## 3. Drag Resizing and Inspector Spin

- [x] 3.1 Implement border/corner handle hit-zones on the selected window/section (6px, priority corners > edges > interior drags), uniform-scale drag state machine (clamp 0.5–3.0, snap 0.05, anchor-opposite-corner math), resize cursors on hover, and single undo commit on mouse-up; verify a corner drag changes only that level's scale, chip reorder still works by interior drag, and one Undo restores pre-drag scale.
- [x] 3.2 Add `Scale %` spins (50–300) to Window and Section Basic groups wired through the scoped inspector write path with undo coalescing, synced from canvas state; verify spin edit rescales on canvas and a drag updates the spin to the matching percent.

## 4. Verification

- [x] 4.1 Build (`lazbuild goverlay.lpi --ws=qt6`) and run the GUI test project with new asserts (default scale, JSON round-trip, YAML bake-in + scale-1 identity, spin/drag sync surface); verify all tests pass including prior zoom/keyboard/labels asserts.
- [x] 4.2 Visual pass: screenshot the Designer with a window corner-dragged larger (contents scaled, handles/cursor visible) and confirm the compiled preview/preset PNG reflects the scale.
