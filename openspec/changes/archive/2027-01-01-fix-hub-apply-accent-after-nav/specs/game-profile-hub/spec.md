## ADDED Requirements

### Requirement: Hub Accent Styling Persists Across Navigation

The Profile Hub SHALL render the **Apply** button with Goverlay's cyan accent styling on every visit, and SHALL reapply the Hub's custom widget styles whenever the Hub becomes visible after another tab has been shown.

#### Scenario: User returns to the Game Hub after visiting a sidebar tool tab
- **WHEN** the user opens a Game Profile Hub, navigates to any sidebar tool tab, and returns to the Game Profile Hub from the sidebar or the active-context thumbnail
- **THEN** the **Apply** button is displayed with the cyan accent styling and the Hub's card, badge, and sidebar styles match the initial Hub appearance.

#### Scenario: User returns to the Global Hub after visiting a sidebar tool tab
- **WHEN** the user opens the Global Profile Hub, navigates to any sidebar tool tab, and returns to the Global Profile Hub from the sidebar or the active-context thumbnail
- **THEN** the **Apply** button is displayed with the cyan accent styling and the Hub's card, badge, and sidebar styles match the initial Hub appearance.

#### Scenario: Hub styling persists across repeated Hub entries
- **WHEN** the user switches between the Game Hub, Global Hub, and tool tabs multiple times in the same session
- **THEN** the **Apply** button retains the cyan accent styling on every Hub display without requiring an application restart or theme toggle.
