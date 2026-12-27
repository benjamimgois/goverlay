## Purpose

Ensures that selecting a game card immediately updates and synchronizes the generated launch command for that specific game across the entire UI and dialogs.

## Requirements

### Requirement: Immediate launch command update on game card selection
The system SHALL recompute the active launch command immediately when a user clicks on a game card on the Games tab, while opening the Game Profile Hub for that game.

#### Scenario: User clicks game card and opens Finish dialog
- **WHEN** user clicks on a game card on the Games tab
- **THEN** system sets the active game context, opens the Game Profile Hub, and immediately updates `FLaunchCommand` to reference the selected game's `bgmod` path
- **WHEN** user immediately clicks the `[✓ Finish]` button on the floating action dock without changing any settings
- **THEN** the finish configuration dialog displays the launch command pointing to the selected game rather than `global`

### Requirement: MangoHud tab visibility restoration on game card selection
The system SHALL open the Game Profile Hub when a user clicks a game card instead of jumping directly to MangoHud, and SHALL restore visibility for all MangoHud configuration tabs when the user navigates to MangoHud from the Game Profile Hub or sidebar.

#### Scenario: User navigates from other tools to game card
- **WHEN** user visits another tool tab that hides MangoHud tabs (such as Post processing or Upscalers)
- **WHEN** user returns to the Games tab and clicks on any game card
- **THEN** the system displays the Game Profile Hub for that game
- **WHEN** user clicks the MangoHud row in the Game Profile Hub (or the MangoHud sidebar item)
- **THEN** all MangoHud configuration tabs (`presetTabSheet`, `visualTabSheet`, `performanceTabSheet`, `metricsTabSheet`, `extrasTabSheet` or the active Next engine tabs) become visible (`TabVisible = True`)
- **THEN** unrelated tool tabs (`vkbasaltTabSheet`, `vksumiTabSheet`, `optiscalerTabSheet`, `losslessScalingTabSheet`, `tweaksTabSheet`, `gamesTabSheet`, `FHomeTabSheet`) are hidden (`TabVisible = False`)
- **THEN** the main tab bar displays the MangoHud tabs with the Presets tab active
