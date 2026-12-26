# appimage-self-update Specification

## Purpose

Enables Goverlay running as an AppImage to download, verify, atomically apply updates in place, and restart into the new version without leaving the application, backed by published SHA-256 checksum artifacts in release workflows.

## Requirements

### Requirement: Detect Writable AppImage Runtime for Self-Update
The system SHALL offer in-app self-update only when running from an AppImage whose `$APPIMAGE` environment variable points to an existing regular file with writable file and parent directory permissions; otherwise, clicking the update action SHALL fall back to opening the GitHub Release URL in the user's browser.

#### Scenario: Writable AppImage runtime
- **WHEN** `APPIMAGE` is set, points to an existing file, and both the file and its parent directory are writable
- **THEN** clicking the update button starts the in-app self-update workflow instead of opening a browser

#### Scenario: Read-only AppImage directory
- **WHEN** `APPIMAGE` is set to a path inside a read-only directory (for example `/usr/local/bin`)
- **THEN** clicking the update button falls back to opening the GitHub Release URL in the browser

#### Scenario: Non-AppImage runtime
- **WHEN** Goverlay is running as a native distro package or Flatpak (`APPIMAGE` is empty)
- **THEN** clicking the update button opens the GitHub Release URL in the browser as before

### Requirement: Resolve Release Asset URL and SHA-256 Checksum
The system SHALL query the GitHub Releases API for the target release tag, select the AppImage asset matching the host architecture (`x86_64` or `aarch64`), and obtain its expected SHA-256 checksum from either the matching `.AppImage.sha256` release asset or the API asset `digest` field.

#### Scenario: Matching asset and checksum found
- **WHEN** the target release contains `goverlay-<version>-<arch>.AppImage` and a SHA-256 checksum (via `.sha256` asset or API `digest`)
- **THEN** the updater proceeds to download the asset and records the expected SHA-256 digest

#### Scenario: Missing architecture asset or checksum
- **WHEN** the release does not provide a matching AppImage asset for the current architecture or no checksum can be resolved
- **THEN** the updater displays a clear error message and offers to open the release page in the browser

### Requirement: Staged Download with Progress and Cancellation
The system SHALL download the new AppImage to a sibling temporary file (`<APPIMAGE>.new`) in the same directory as `$APPIMAGE`, display download progress in the UI, and allow the user to cancel the download cleanly.

#### Scenario: Progress updates during download
- **WHEN** the new AppImage is being downloaded
- **THEN** the UI shows progress percentage (or bytes downloaded if total size is unknown) and keeps the window responsive

#### Scenario: User cancels download
- **WHEN** the user clicks Cancel while downloading
- **THEN** the download stops, the temporary `<APPIMAGE>.new` file is deleted, and the existing `$APPIMAGE` remains untouched

### Requirement: Integrity Verification Before Replacement
The system SHALL verify the downloaded `<APPIMAGE>.new` file before modifying `$APPIMAGE` by checking that its size is greater than zero, its first four bytes match the ELF magic header (`7F 45 4C 46`), and its SHA-256 digest matches the expected digest case-insensitively.

#### Scenario: Valid downloaded AppImage
- **WHEN** `<APPIMAGE>.new` is non-empty, starts with the ELF magic header, and matches the expected SHA-256 digest
- **THEN** verification succeeds and the updater proceeds to replace `$APPIMAGE`

#### Scenario: Checksum mismatch or corrupt file
- **WHEN** the SHA-256 digest does not match, the file is empty, or the ELF magic header is invalid
- **THEN** the updater deletes `<APPIMAGE>.new`, leaves `$APPIMAGE` untouched, and displays an error message

### Requirement: Atomic In-Place Swap and Restart Prompt
The system SHALL set executable permissions on `<APPIMAGE>.new`, atomically replace `$APPIMAGE` while preserving the exact filename and path, and prompt the user to restart Goverlay using the updated AppImage.

#### Scenario: Successful atomic replacement
- **WHEN** verification succeeds
- **THEN** `<APPIMAGE>.new` is marked executable (`0755`), renamed over `$APPIMAGE` preserving the exact path so `.desktop` and Steam shortcuts remain valid, and the user is offered a button to restart Goverlay immediately

#### Scenario: User chooses to restart now
- **WHEN** the user confirms restarting after the update completes
- **THEN** Goverlay launches the updated `$APPIMAGE` and terminates the current process

### Requirement: Release Workflow Publishes AppImage Checksums
The stable release workflow (`.github/workflows/release.yml`) SHALL generate and upload `.sha256` sidecar checksum files alongside every published `*.AppImage` asset.

#### Scenario: Stable release publishes checksums
- **WHEN** `.github/workflows/release.yml` builds and publishes release assets for `x86_64` and `aarch64`
- **THEN** each `goverlay-<version>-<arch>.AppImage` is accompanied by a corresponding `goverlay-<version>-<arch>.AppImage.sha256` file in the GitHub Release
