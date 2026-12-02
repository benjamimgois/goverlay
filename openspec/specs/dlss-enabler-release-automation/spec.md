# dlss-enabler-release-automation Specification

## Purpose
Automates agent-assisted DLSS Enabler ingestion from Discord attachment links, GitHub Release publishing, `versions.json` manifest management on `benjamimgois/OptiScaler-builds`, and Goverlay fallback alignment.

## Requirements

### Requirement: DLSS Enabler registration in goverlay-update-auditor (`discord_manifest` mode)
The `goverlay-update-auditor` skill SHALL register `dlss-enabler` in `references/repositories.json` with `audit_mode: "discord_manifest"`. When auditing `dlss-enabler` (individually or via `--all`), `scripts/audit_upstream.py` SHALL fetch `versions.json` from `benjamimgois/OptiScaler-builds` (`nightly-action`), report the currently published `dlssenabler_stable` and `dlssenabler_edge` versions, and emit status `MANUAL_DISCORD_CHECK_REQUIRED` so the agent prompts the user for new Discord attachment link(s).

#### Scenario: Auditing all tools prompts for DLSS Enabler Discord links
- **WHEN** `audit_upstream.py --all` or `--tool dlss-enabler` is executed
- **THEN** the auditor reads `dlssenabler_stable` and `dlssenabler_edge` from `versions.json`, outputs status `MANUAL_DISCORD_CHECK_REQUIRED`, and the agent asks the user to paste any new Discord attachment link(s) or skip

### Requirement: Agent-driven download, validation, and inspection (`publish_dlss_enabler.py`)
The publishing helper `scripts/publish_dlss_enabler.py` SHALL accept either an HTTPS Discord attachment URL or a local `.zip` file path, validate that the downloaded archive exceeds 10 KB, passes ZIP integrity verification (`testzip`), and contains `version.dll` before publishing, and print the archive file inventory for upstream audit inspection.

#### Scenario: Rejecting an invalid or expired Discord link
- **WHEN** a pasted URL returns an HTML error page, an archive smaller than 10 KB, a corrupted ZIP, or a ZIP missing `version.dll`
- **THEN** `publish_dlss_enabler.py` exits non-zero with a clear diagnostic message and does not create a GitHub Release or modify `versions.json`

#### Scenario: Valid archive exposes file inventory for audit
- **WHEN** a valid DLSS Enabler `.zip` is downloaded or supplied locally
- **THEN** `publish_dlss_enabler.py` prints the list of contained files (DLLs, `.ini`, plugins) so the auditor can spot packaging or configuration changes

### Requirement: Channel detection, version normalization, and standardized asset naming
`publish_dlss_enabler.py` SHALL detect channel `stable` (from `STABLE` in filename) or `edge` (from `TRUNK`, `RC`, `BETA`, or `PREVIEW` in filename) with an explicit `--channel` override, extract a pure dotted numeric version string compatible with Goverlay's `CompareVersions()` (e.g., `4.9.0`, `4.10.0`, `4.8.13.6`, mapping `RC<N>` suffixes to a 4th numeric segment when present) with an explicit `--version` override, and normalize the release asset filename without spaces as `DLSS-Enabler-<ver>-STABLE.zip` or `DLSS-Enabler-<ver>-EDGE.zip` under release tag `dlssenabler-stable-<ver>` or `dlssenabler-edge-<ver>`.

#### Scenario: Normalizing a filename with spaces and build metadata
- **WHEN** the input archive is named `DLSS Enabler 4.9.0 STABLE 757 4.9.0 2026-08-31T16-53Z uBF81DmUu.zip`
- **THEN** `publish_dlss_enabler.py` resolves channel `stable`, version `4.9.0`, tag `dlssenabler-stable-4.9.0`, and asset name `DLSS-Enabler-4.9.0-STABLE.zip`

#### Scenario: Normalizing an edge release candidate filename
- **WHEN** the input archive is named `DLSS Enabler 4.8.13.6 RC2 TRUNK.zip` or `DLSS Enabler 4.10.0 RC2.zip`
- **THEN** `publish_dlss_enabler.py` resolves channel `edge` and a pure dotted numeric version (`4.8.13.6` or `4.10.0.2`) so `CompareVersions()` orders newer builds strictly above prior ones

### Requirement: GitHub Release publication and atomic `versions.json` manifest update
`publish_dlss_enabler.py` SHALL create or update the corresponding GitHub Release on `benjamimgois/OptiScaler-builds` via `gh` with SHA256 checksum and original filename recorded in the release notes, and atomically update `versions.json` on branch `nightly-action` via the GitHub Contents API (`sha`-guarded with retry) to set only the matching `dlssenabler_stable` or `dlssenabler_edge` object while preserving `stable`, `edge`, and the sibling DLSS Enabler entry.

#### Scenario: Updating `dlssenabler_edge` preserves OptiScaler and `dlssenabler_stable`
- **WHEN** `publish_dlss_enabler.py` publishes an `edge` release to `benjamimgois/OptiScaler-builds`
- **THEN** `versions.json` on `nightly-action` updates only `dlssenabler_edge.version` and `dlssenabler_edge.url` to the new GitHub Release asset URL while leaving `stable`, `edge`, and `dlssenabler_stable` intact

### Requirement: Migration off `de/` directory and Goverlay fallback alignment
The existing `de/` archives (`4.9.0` STABLE and `4.10.0` TRUNK) SHALL be migrated to GitHub Releases on `benjamimgois/OptiScaler-builds` with `versions.json` populated and legacy `.zip` files removed from `de/`. Goverlay's `optiscaler_update.pas` hardcoded fallback versions and URLs SHALL be updated to reference the migrated GitHub Release URLs, and logic tests SHALL verify `versions.json` parsing for `dlssenabler_stable` / `dlssenabler_edge` and `CompareVersions()`.

#### Scenario: Goverlay reads DLSS Enabler versions from `versions.json` without HTML scraping
- **WHEN** `FetchManifest` parses `versions.json` containing `dlssenabler_stable` and `dlssenabler_edge`
- **THEN** `FDlssStableVersion`, `FDlssStableURL`, `FDlssEdgeVersion`, and `FDlssEdgeURL` are populated directly from the manifest and `CheckAndInstallDlssEnabler` downloads from the GitHub Release URL without scraping `github.com/.../tree/nightly-action/de`
