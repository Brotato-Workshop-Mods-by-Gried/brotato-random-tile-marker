# Changelog

All notable changes to Random Tile Marker. Newest version first.

## [1.1.2] - 2026-12-08 – Fix: Scrollbar on the ? tile

### Fixed
- Focusing the "?" tile showed a scrollbar: its Records panel was taller
  than the vanilla one. The spacing between the scroll icon, "Records" and
  the rows is now smaller for the "?" tile, so the panel keeps the vanilla
  height. Characters keep the vanilla spacing.

## [1.1.1] - 2026-12-08 – Fix: Colored detail panel for the ? tile

### Added
- The detail panel of the "?" tile ("Random" and its description) is
  colored like a character's panel with the "?" tile's level, including the
  Nightmare border.

## [1.1.0] - 2026-12-08 – Feature: Records for the ? tile

### Added
- Focusing the "?" tile now shows the Records panel (vanilla hides it):
  under "Max difficulty beaten" one row per difficulty, Danger 0 to
  Nightmare, with how many unlocked characters have that difficulty as
  their max beaten on the selected map; then "Avg. difficulty beaten" with
  the level the "?" tile is colored with. The panel is colored the same way
  and updates when you switch maps (single player only, like vanilla).

## [1.0.0] - 2026-12-07 – First release

### Added
- The "?" random-character tile is colored with the average difficulty
  beaten by the unlocked characters on the selected map, rounded down
  (Nightmare, with its border, only when every character has beaten it).
- Random map: uses the per-character value of the random view (lowest across
  all maps), then averaged.
