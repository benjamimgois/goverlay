# appimage-desktop-steam-integration Specification

## Purpose

Guides AppImage users on first launch to install Goverlay at a stable path with desktop menu integration and an optional Steam Deck Gaming Mode shortcut complete with grid artwork, reducing manual setup on immutable Linux distributions.

## Requirements

### Requirement: First-Launch Integration Prompt Eligibility
The system SHALL show the AppImage integration prompt on startup only when all of the following conditions hold: `APPIMAGE` is set, the running AppImage is not already located at `~/Applications/Goverlay.AppImage`, no existing desktop entry already references the current AppImage (including Gear Lever-managed entries), and `IntegrationPromptDismissed` is not set to `true` under `[AppImage]` in `goverlay.conf`.

#### Scenario: Freshly downloaded AppImage in Downloads
- **WHEN** the user launches Goverlay from `~/Downloads/goverlay-1.8-x86_64.AppImage` with no prior integration or dismissal flag
- **THEN** the integration dialog is displayed after startup initialization

#### Scenario: Already integrated or Gear Lever-managed AppImage
- **WHEN** the user launches Goverlay from `~/Applications/Goverlay.AppImage` or from an AppImage referenced by an existing `.desktop` file in `~/.local/share/applications/`
- **THEN** the integration dialog is not shown

#### Scenario: User previously dismissed the prompt
- **WHEN** `[AppImage] IntegrationPromptDismissed=true` is set in `goverlay.conf`
- **THEN** the integration dialog is not shown on subsequent launches

### Requirement: Integration Dialog Options and Dismissal Persistence
The integration dialog SHALL present optional checkboxes for Desktop Integration (enabled by default) and Steam Gaming Mode Shortcut (visible and enabled when Steam is detected), plus a "Don't ask again" option persisted to `goverlay.conf` under `[AppImage]`.

#### Scenario: Steam detected on host
- **WHEN** the integration dialog is shown and a Steam installation directory is detected
- **THEN** the Steam Gaming Mode shortcut checkbox is shown and explains that Steam Deck grid artwork will be configured

#### Scenario: User checks Don't ask again and skips
- **WHEN** the user checks "Don't ask again" and dismisses the dialog
- **THEN** `IntegrationPromptDismissed=true` is written under `[AppImage]` in `goverlay.conf`

### Requirement: Desktop Integration to Stable Path
When Desktop Integration is selected, the system SHALL copy the running `$APPIMAGE` to `~/Applications/Goverlay.AppImage`, set executable permissions (`0755`), install the application icon to `~/.local/share/icons/hicolor/512x512/apps/io.github.benjamimgois.goverlay.png`, and write `~/.local/share/applications/io.github.benjamimgois.goverlay.desktop` pointing to `~/Applications/Goverlay.AppImage`.

#### Scenario: Successful desktop integration
- **WHEN** the user confirms Desktop Integration
- **THEN** `~/Applications/Goverlay.AppImage` exists and is executable, the 512x512 icon is installed, and `~/.local/share/applications/io.github.benjamimgois.goverlay.desktop` launches `~/Applications/Goverlay.AppImage`

#### Scenario: Copy failure leaves original intact
- **WHEN** copying `$APPIMAGE` to `~/Applications/Goverlay.AppImage` fails (for example due to insufficient disk space)
- **THEN** the original AppImage is not deleted, no broken `.desktop` entry is written, and an error message is shown

### Requirement: Steam Gaming Mode Shortcut and Artwork Integration
When Steam Gaming Mode Shortcut is selected, the system SHALL invoke the existing `assets/goverlay-steam-shortcut.py add` helper with the stable AppImage path (`~/Applications/Goverlay.AppImage` if Desktop Integration ran, otherwise `$APPIMAGE`), the 512x512 icon (`data/icons/512x512/goverlay.png`), and the `data/steam_grid` artwork directory so Gaming Mode library images are registered consistently.

#### Scenario: Shortcut created with Gaming Mode artwork
- **WHEN** Steam is not running and the user confirms Steam Gaming Mode Shortcut alongside Desktop Integration
- **THEN** the helper registers the non-Steam shortcut pointing to `~/Applications/Goverlay.AppImage` and installs the `data/steam_grid` artwork for its generated AppID

#### Scenario: Missing Python 3 or helper script
- **WHEN** `python3` or `assets/goverlay-steam-shortcut.py` is unavailable
- **THEN** Desktop Integration still succeeds and a clear message informs the user that the Steam shortcut could not be created automatically

### Requirement: Handle Running Steam Process During Integration
When Steam is running and the user selects Steam Gaming Mode Shortcut, the system SHALL inform the user that Steam must be closed before modifying `shortcuts.vdf` and offer to close Steam cleanly (`steam -shutdown` and wait for exit) or skip Steam shortcut creation for now with guidance to run *Create Steam Shortcut* later.

#### Scenario: User allows closing Steam
- **WHEN** Steam is running and the user agrees to close Steam automatically
- **THEN** Goverlay runs `steam -shutdown`, waits for the Steam process to exit (with a timeout), and runs the shortcut helper once Steam has exited

#### Scenario: User defers Steam shortcut
- **WHEN** Steam is running and the user chooses to keep Steam open
- **THEN** Desktop Integration completes without modifying `shortcuts.vdf` and informs the user to use *Create Steam Shortcut* after closing Steam

### Requirement: Post-Integration Relaunch Notice
When Desktop Integration copies the running AppImage to `~/Applications/Goverlay.AppImage`, the system SHALL offer to relaunch Goverlay from `~/Applications/Goverlay.AppImage` so subsequent self-updates operate on the integrated path.

#### Scenario: User accepts relaunch
- **WHEN** Desktop Integration finishes and the user accepts relaunching
- **THEN** Goverlay starts `~/Applications/Goverlay.AppImage` and exits the current instance
