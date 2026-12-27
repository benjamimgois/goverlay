# Spec Delta

## MODIFIED Requirements

### Requirement: Shader Package Management
The system SHALL provide an interface inside the "Shaders" card displaying status and reinstall/update controls for all five shader collections (Standard Effects, SweetFX, qUINT, AstrayFX, Prod80), SHALL provide a button to open `~/.local/share/goverlay/reshade/shaders/`, and SHALL automatically provision all five packs into that shared directory whenever `ReShade`, `vkBasalt`, or `vkPost` is enabled (installing Standard Effects first so `ReShade.fxh` and `ReShadeUI.fxh` are guaranteed).

#### Scenario: Installing optional shader pack
- **WHEN** the user clicks "Install" for an optional shader collection (such as SweetFX or qUINT)
- **THEN** the system downloads the archive, extracts its shaders and textures into the centralized ReShade shaders directory, and updates the collection status to installed.

#### Scenario: Provisioning Standard Effects headers when Shaders directory already exists
- **WHEN** ReShade runtime installation or an optional shader pack installation runs and `Shaders/ReShade.fxh` or `Shaders/ReShadeUI.fxh` is missing even though `Shaders/` exists
- **THEN** the system downloads and extracts Standard Effects (`crosire/reshade-shaders`) so all dependent shaders can resolve `#include "ReShade.fxh"` and `#include "ReShadeUI.fxh"`.

#### Scenario: Opening shaders directory
- **WHEN** the user clicks the "Open Shaders Directory" button in the "Shaders" card
- **THEN** the system opens the file manager at `~/.local/share/goverlay/reshade/shaders/`.

#### Scenario: Automatic 5-pack provisioning when any post-processing engine is enabled
- **WHEN** Goverlay starts or installs with any of `ReShade`, `vkBasalt`, or `vkPost` enabled and any of the five shader packs is missing
- **THEN** Goverlay downloads and extracts the missing packs into `~/.local/share/goverlay/reshade/shaders/` so all three engines share the exact same shader base, and the `Shaders` card displays all five packs as installed.
