# Spec Delta

## ADDED Requirements

### Requirement: Cached per-tab theme application
Tab show paths SHALL cache applied theme state per tab and SHALL skip repeated card/control theme-color and Qt stylesheet application when the active theme and theme revision are unchanged. Applying a new application theme SHALL invalidate the cache and reapply styling on the next update or show.

#### Scenario: Revisiting a tab with unchanged theme
- **WHEN** a user switches away from and back to the Visual, Performance, Metrics, Extras, vkBasalt, or ReShade tab without changing the application theme
- **THEN** the tab's theme/QSS application pass is skipped while data/toggle synchronization still runs

#### Scenario: Theme change invalidates styling cache
- **WHEN** the user changes the application theme or `ApplyTheme` runs
- **THEN** cached theme state no longer matches and the next tab update/show reapplies theme colors and styles

### Requirement: Batched sidebar visibility updates
Sidebar section switches SHALL batch tab visibility and active-page updates inside a single update-disabled/alignment-disabled region, coalescing intermediate page-control layout and repaint work while preserving the final visible tab set and active page.

#### Scenario: Switching sidebar sections updates visibility in one batch
- **WHEN** the user selects a different sidebar section
- **THEN** intermediate visibility changes do not trigger repeated page-control repaints/layouts, and after the switch only the section's allowed tabs are visible with the correct active page
