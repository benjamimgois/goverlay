# Design

## Context

`TGamepadNavManager` currently assumes every focus target is a `TControl`: `CollectFocusableControls` walks `TWinControl.Controls`, `FindBestNeighbor` uses control bounds, `TGamepadFocusRing.AttachTo` takes a control, and `ScrollControlIntoView` walks parent `TScrollBox` controls. Only clickable panels listed in `IsClickableCustomPanel` are treated as custom targets.

The `Tweaks` and `Launch Arguments` tabs render their rows directly on a `TPaintBox`; hidden checkboxes/grid cells are data-only and not visible, so the native traversal sees only the header master `TToggleSwitch`. Meanwhile `IsApplicationActive` requires `Screen.ActiveForm`, which LCL leaves `nil` until some control receives focus; the initial Library tab has no focusable native control, so polling discards all input.

See `proposal.md` for motivation and `specs/gamepad-ui-navigation/spec.md` for the required behavior.

## Goals / Non-Goals

**Goals:**
- Make the active-window guard independent of whether a native child control currently has focus.
- Scan for a controller promptly after startup.
- Add a reusable custom focus-target mechanism to the gamepad navigator that supports geometric navigation, focus-ring rendering, activation, visibility validation, and custom scrolling.
- Integrate `Tweaks` and `Launch Arguments` rows into that mechanism without rewriting their custom-painted UI.

**Non-Goals:**
- Gamepad actions for editing, copying, reordering, deleting or adding tweak/argument rows (stay on mouse/trackpad/right-stick virtual mouse for this pass).
- Replacing custom-painted lists in other tabs (for example the ReShade effect list).
- Introducing native widgets for every painted row.

## Decisions

### Decision 1: Relax the active-window guard without losing unfocused suppression

Change `IsApplicationActive` to rely on `Application.Active` and accept the main form when `Screen.ActiveForm` is unassigned but the main form is visible. `GetActiveTargetForm` already falls back to `FMainForm` when `Screen.ActiveForm` is `nil`, so modal dialogs still target their own form when `Screen.ActiveForm` is set.

**Alternative considered:** calling `SetFocus` on a neutral control during startup. Rejected because it depends on choosing a control that should not show a focus outline and only masks the guard's faulty assumption.

### Decision 2: Kick off controller scanning with a short first poll

Create the gamepad poll timer with a short initial interval instead of `2000 ms`; the first `Poll` performs the scan (existing `FLastScanMs = 0` path), then the existing tick logic selects `16 ms` (connected and active), `500 ms` (connected but inactive), or returns to the `2000 ms` hotplug interval. No blocking work is added to `FormCreate`.

**Alternative considered:** synchronous `TryOpenController` during form creation. Rejected because device probing can touch multiple `/dev/input` nodes and should stay in the event loop.

### Decision 3: Virtual focus targets owned by the gamepad navigator

Add a lightweight custom-target abstraction in `gamepad_nav.pas`. Each target exposes:

- an anchor `TControl` (the paint box; used to resolve the parent form and viewport, and to detect visibility);
- a dynamic bounds callback returning the row rectangle in anchor client coordinates (recomputed after scroll/layout);
- an `IsEnabled` predicate;
- an `Activate` callback returning whether the action was handled;
- an `EnsureVisible` callback that updates the custom scroll position and invalidates the paint box.

The navigator keeps focus as either a native `TControl` or a custom target. Candidate collection merges native controls with custom targets offered by registered providers for the active form. `FindBestNeighbor` uses the same primary/cross-axis scoring over rectangles for both kinds. Validation checks that a custom target is still offered, enabled and visible. `A`/confirm calls `Activate`; `B`/back already returns to the sidebar. The focus ring gains a rectangle-based attach path, and the ring clips against the anchor control's client viewport. Custom providers unregister or return no targets when their tab is inactive.

**Alternative considered:** invisible/transparent proxy panels per row. Rejected because it doubles the widget count, requires persistent synchronization with paint layout and scrolling, and risks intercepting mouse input. **Alternative considered:** rewriting the tabs with real controls. Rejected as a large UI redesign with high regression risk.

### Decision 4: Shared Tweaks layout enumeration and activation

`TTweaksMD3Helper` (or the tweaks helper as provider) registers providers for its paint boxes. Each provider enumerates the same rows that the paint routine draws, using shared geometry helpers so focus rectangles stay aligned with rendering for one- and two-column layouts and variable content heights.

Activation reuses the same state changes as mouse toggling: built-in tweak checkboxes toggle their checkbox and sync state; custom-variable and argument grid rows toggle their enabled cell and trigger auto-save; wrapper/gamemode and conflict guards are respected. Rows that are visually disabled (master toggle OFF, missing gamemode gate, mutually exclusive latency options) are not offered as enabled targets. Master OFF leaves only the real master toggle focusable. `EnsureVisible` adjusts `FTweaksScrollPos`/`FArgsScrollPos` and invalidates the paint box.

**Alternative considered:** making the hidden checkboxes visible and focusing them. Rejected because they are not positioned on the painted rows and would break the custom layout.

## Risks / Trade-offs

- **Focus rects drift from painted rows** → share row geometry helpers between paint, hit-testing and target enumeration; add GUI tests asserting target rects match expected rows and that activation toggles state.
- **Scrolling or deletion invalidates focus** → enumerate targets dynamically on each action and clear focus when the target disappears rather than storing long-lived pointers to row data.
- **Focus ring appears over content outside the paint box viewport** → clip custom-target ring strips to the anchor control rect and hide the ring when the target is fully off-screen before/after scroll.
- **Relaxing the active guard could accept input while a different window is focused** → still require `Application.Active`; keep the existing override-based tests for unfocused suppression and only fall back to the main form when `Screen.ActiveForm` is `nil`.
- **Short initial poll changes startup IO timing** → first scan remains non-blocking in the timer; failure falls back to the existing hotplug interval.
