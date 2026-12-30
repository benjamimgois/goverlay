# Spec Delta

## MODIFIED Requirements

### Requirement: Hero Banner Artwork Resolution and Fallback
The system SHALL resolve hero banner artwork by context: bundled Goverlay artwork in Global mode, Steam `library_hero.jpg` (local cache, then CDN download) for Steam games, and for non-Steam games a local-first cascade (Goverlay hero cache, launcher artwork, and game folder) followed by an async remote fallback cached to disk. When no hero is available, the system SHALL render a zoomed, blurred cover backdrop with a dark gradient overlay.

#### Scenario: Steam game with local hero artwork
- **WHEN** the user opens the Game Profile Hub for a Steam game that has a local `library_hero.jpg` in Steam's cache
- **THEN** the system immediately displays that image in the hero banner with a readability gradient overlay.

#### Scenario: Non-Steam game or missing hero artwork
- **WHEN** the user opens the Game Profile Hub for a non-Steam game or a Steam game whose hero image cannot be found locally or fetched
- **THEN** the system renders a zoomed, blurred backdrop generated from the game's cover artwork with a dark gradient overlay.

#### Scenario: Heroic game with cached launcher hero artwork
- **WHEN** the user opens the Game Profile Hub for a Heroic game whose `art_background` or `art_cover` URL has a matching SHA-256 entry in Heroic's `images-cache/`
- **THEN** the system immediately displays that cached widescreen image in the hero banner with a readability gradient overlay without making any network request.

#### Scenario: Non-Steam game with local Faugus, Lutris, shortcut, or folder hero
- **WHEN** the user opens the Game Profile Hub for a non-Steam game with a matching banner or hero file in Faugus `banners/`, Lutris `banners/`, Steam `userdata/<uid>/config/grid/<id>_hero.*`, or the game install folder (`hero.*`, `banner.*`, `background.*`)
- **THEN** the system immediately displays that local image in the hero banner with a readability gradient overlay.

#### Scenario: Non-Steam game without local hero uses async remote fallback
- **WHEN** the user opens the Game Profile Hub for a non-Steam game with no cached or local hero artwork
- **THEN** the system immediately displays the zoomed, blurred cover backdrop while asynchronously attempting the Heroic artwork URL (if known) and then a validated Steam Store `library_hero.jpg` lookup, caching any valid result (`> 2048` bytes) under Goverlay's hero cache directory and updating the banner when ready.

#### Scenario: Offline or failed remote download falls back cleanly
- **WHEN** remote hero fetching fails, returns a file of `2048` bytes or less, or runs under `GOVERLAY_TEST=1`
- **THEN** the system discards any temporary file without retaining corrupt cache entries and keeps displaying the zoomed, blurred cover backdrop.

#### Scenario: User switches games during async hero download
- **WHEN** an asynchronous hero download completes after the user has already opened a different game or returned to the library
- **THEN** the system ignores the stale download result and does not overwrite the currently displayed hero banner.
