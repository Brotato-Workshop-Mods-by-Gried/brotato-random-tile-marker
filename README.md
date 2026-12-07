# Random Tile Marker (Brotato)

Colors the **?** (random character) tile in character selection the same way
the game colors character tiles: background for Danger 0–5, plus the border
for Nightmare.

The color is the **average** of the highest difficulty each **unlocked**
character has beaten on the selected map, **rounded down**. It updates when
you switch maps.

- A character that hasn't beaten any difficulty counts as "-" (-1, plain
  background).
- Rounding down means a level only shows once the average reaches it:
  **Nightmare** only when every character has beaten Nightmare, **Danger 0**
  only when every character has won at least once.
- **Random map:** each character uses the value the random view shows for it
  (its lowest result across all maps), then the average is taken.
- Locked characters are not counted.

Examples:

| Values (sorted)        | ? tile      |
|------------------------|-------------|
| `-, 0, 0, 1, 1, 1, 5`  | Danger 1    |
| `1, 1, 1, 3, 3, 3`     | Danger 2    |
| `-, -, -, 0`           | "-" (plain) |
| `6, 6, 6, 5`           | Danger 5    |
| `6, 6, 6, 6`           | Nightmare   |
