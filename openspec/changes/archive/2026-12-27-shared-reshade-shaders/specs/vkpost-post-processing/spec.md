# Spec Delta

## ADDED Requirements

### Requirement: Automatic Shared ReShade Shader Provisioning for vkPost
When `vkPost` is enabled (even when `ReShade` and `vkBasalt` are disabled), Goverlay SHALL automatically provision all five shared ReShade shader packs into `~/.local/share/goverlay/reshade/shaders/` during startup and component setup so the `vkPost` `ReShade FX` tab is populated immediately.

#### Scenario: Startup with only vkPost enabled and shaders missing
- **WHEN** Goverlay starts with `vkPost` enabled, `ReShade` and `vkBasalt` disabled, and the shared shader packs are missing
- **THEN** Goverlay downloads and extracts all five shared ReShade shader packs into `~/.local/share/goverlay/reshade/shaders/`.

## MODIFIED Requirements

### Requirement: vkPost Update Checking and Complete User-Space Uninstallation
Goverlay SHALL query the latest `KowabungaOfficial/vkPost` release tag for update notifications, detect system-wide `vkPost` libraries across `x86_64` and `aarch64` paths (including `/usr/lib/aarch64-linux-gnu/libvkpost.so`), display `vkPost` status on the Home tab, and remove all user-space binaries, manifests, and launcher files when uninstalled while preserving shared shaders if `ReShade` or `vkBasalt` remains enabled.

#### Scenario: System-wide aarch64 vkPost installation detected
- **WHEN** `/usr/lib/aarch64-linux-gnu/libvkpost.so` exists on the system
- **THEN** Goverlay recognizes `vkPost` as system-installed and skips downloading a duplicate user-space copy.

#### Scenario: User uninstalls vkPost module
- **WHEN** the user deselects or uninstalls `vkPost` in Component Setup
- **THEN** Goverlay removes `vkPost.x86_64.json`, `vkPost.x86.json`, `vkPost.aarch64.json`, `~/.local/lib/vkpost/`, `~/.local/lib32/vkpost/`, `~/.local/lib/vkpost-gl/`, and `~/.local/bin/vkpost`.

#### Scenario: Shared shaders preserved when ReShade or vkBasalt remains enabled
- **WHEN** the user uninstalls `vkPost` while `ReShade` or `vkBasalt` is still enabled
- **THEN** `~/.local/share/goverlay/reshade/shaders/` is preserved intact on disk.
