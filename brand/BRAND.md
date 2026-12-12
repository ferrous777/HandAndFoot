# Brand

Hand and Foot is a scorekeeper for the card game, on the iPad at the table. The look is a
deck of cards: indigo card backs, a cream face, and the red pencil of a tally.

## Mark

A fanned hand of three cards; the front one keeps score in tally marks. `icon.svg` is the
source; the PNGs are rendered from it with `rsvg-convert -w 1024`. The old icon spelled
"SCORE" in the artwork, which is unreadable at icon sizes; the mark carries no words.

| File | Use |
| --- | --- |
| `icon.svg` / `icon.png` | App icon, light |
| `icon-dark.svg` / `icon-dark.png` | App icon, dark appearance |
| `icon-tinted.svg` / `icon-tinted.png` | App icon, tinted appearance |

## Colour

| Role | Light | Dark | Notes |
| --- | --- | --- | --- |
| Primary (card-back indigo) | `#3D4A86` | `#5F6DC4` | The app's tint, and buttons with white labels (4.5:1 or better in both modes) |
| Secondary (tally red) | `#C8372D` | `#EE7A70` | Scores, the winning team |
| Paper (card face) | `#FBF8F2` | `#0F1222` | Background on the icon; the app uses system backgrounds |
| Accent text | `#3D4A86` | `#A9B3EE` | Secondary button labels (`AccentText`), 4.5:1 or better on cards in both modes |
| Ink | `#232A4D` | `#E8EAF5` | Text on the icon |
| Game colours | `GameColor1`–`4` | | One pastel per game in a match, unchanged |

The asset catalog's accent colour holds the primary, and `Theme.default.accentColor` reads it.

## Type

The system sans, with scores in rounded, monospaced digits so columns line up.

## Voice

Table talk: short and friendly. "Add round", "Team 2 wins the match", "Undo last round".
