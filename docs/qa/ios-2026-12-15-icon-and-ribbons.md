# iOS QA round — app icon and category ribbons (2026-12-15)

[Index](README.md) · iOS · M1 · Design QA · `7be5894` · 4 issues · statuses: 4 `fixed`

Found by the repository owner on a physical iPhone during the icon and ribbon work: the app
icon on the home screen in light, dark and tinted, and the category ribbons on the shelf,
filter rows and search. All three are fixed in `211fbd0` (ribbons), `9d85c48` (icon bundle)
and `9b6b933` (dark appearance); the glyph-only icon in item 4 shipped in `357c13d`.

| # | Area | Symptom | Decision | Status |
|---|---|---|---|---|
| 1 | App icon | The mark looked small next to the neighbours on the home screen | Ship the Icon Composer bundle at a 72 % fill, measured against the neighbours | fixed (`9d85c48`) |
| 2 | App icon (dark) | The inverted dark appearance looked larger and more crowded than the light one | Inset the outline stroke so outer edges match the filled tiles | fixed (`9b6b933`) |
| 3 | Ribbons | The category badge was too small, then its glyph still looked undersized | Ribbon 20 → 30 pt, then glyph 12 → 22 pt in the same 30 pt box | fixed (`211fbd0`) |
| 4 | App icon | The tiled mark was tried without tiles: four glyphs alone, ordered 2 × 2 | Drop the tiles, use coloured glyphs on the gradients, scale 10.8, centres 290 apart | fixed (`357c13d`) |

### 1 — The mark looked small next to the other icons

**Symptom.** On the home screen the four-tile mark at the 62 % fill left a wide ring of
background; the neighbouring icons looked fuller.

**Diagnosis.** Measured on the phone: the glyphs of the neighbours with a mark on a plain
field fill 64–77 % of the tile (Phone 64 %, Geocaching 66 %, PS Family 69 %, Presentacions
71 %, FaceTime 72 %, Llibres 74 %). 62 % was below all of them.

**Options.**

| Option | Trade-off |
|---|---|
| 62 % (as shipped then) | smallest of the group |
| 74 % | matched the top of the group; symmetric margins |
| 72 % | between Presentacions (71 %) and Llibres (74 %) — chosen |
| 78 %+ | the squircle starts eating the tile corners |
| Bleed (105 %) | tiles overflowed the frame and clipped the wide glyphs; rejected |

**Final solution.** The icon moved to an Icon Composer bundle (`AppIcon.icon`) with the layers
cropped to the 72 % `viewBox`, in line with the neighbours. The old `AppIcon.appiconset` was
removed.

### 2 — The dark icon looked bigger and tighter than the light one

**Symptom.** In dark mode the inverted icon (hollow coloured tiles with coloured glyphs)
appeared larger than the light one, with visibly less space between the pieces.

**Diagnosis.** The dark outline used a `stroke-width` of 16 centred on the same rectangles as
the filled tiles, so the stroke grew 8 units outwards per edge: the mark was 496 units wide
against 480, and the 28-unit gaps shrank to 12.

**Options.**

| Option | Trade-off |
|---|---|
| Scale the dark layers down | shrinks the tiles as well; gaps stay inconsistent |
| Thinner stroke | keeps the overflow proportional to the width |
| Inset the stroke by half its width — chosen | outer edges match the light tiles exactly, gaps stay 28 |

**Final solution.** `tiles-dark.svg` drew each tile inset by 8 units (width −16, `rx` 28).
`ictool` renders at 512 px gave the same 368 × 368 drawing box for Default and Dark. Superseded
later the same day when the tiles were removed altogether (item 4).

### 3 — The category ribbon was too small, and its glyph too

**Symptom.** The first ribbon built with the new vector glyph was a 20 × 20 pt badge; after
scaling it up, the glyph inside still looked undersized.

**Diagnosis.** The badge was 12 pt glyph + 4 pt padding. After the first fix (18 pt glyph,
6 pt padding, 30 pt badge) the glyphs' own `24 × 24` viewBox padding (the drawing covers only
75–83 % of the box) still left ~25 % empty space inside the badge. AI Studio's guide fixes
only the solid badge and white glyph; inner padding is free.

**Options.**

| Option | Trade-off |
|---|---|
| Keep 20 pt | too small for the cover art |
| 30 pt badge with 18 pt glyph | better, glyph still light |
| 30 pt badge with 22 pt glyph and 4 pt padding — chosen | badge size unchanged, drawing ~18 pt |

**Final solution.** `CategoryRibbon` uses a 22 pt template glyph in a 4 pt padded 30 pt badge
with 12 pt bottom-left radius, background from the category colour set.

### 4 — Icon without tiles: four glyphs ordered 2 × 2

**Symptom.** The tiled mark felt heavy; the owner asked to try only the four category glyphs,
without their tiles, arranged in a 2 × 2 grid and slightly larger and tighter.

**Diagnosis.** Without tiles the white glyphs would vanish, so each glyph takes its former
tile colour. The ribbon glyph paths already share a 24-unit grid, so one scale keeps their
visual weight even; the first preview at 8.2 with 280-unit spacing looked too small.

**Options.**

| Option | Trade-off |
|---|---|
| 8.2, centres 280 apart | balanced but visually small |
| 10.5, centres 300 apart | bolder, still slightly loose |
| 10.8, centres 290 apart — chosen | slightly larger and tighter, all four fit the 72 % crop |

**Final solution.** `Assets/glyphs.svg` and `Assets/glyphs-dark.svg` hold only the four coloured
glyphs (green `#10B981` book, red `#F43F5E` TV, amber `#F59E0B` meeple, blue `#3B82F6` gamepad)
at a shared scale of 10.8, centred at (367, 367), (657, 367), (367, 657) and (657, 657) on the
1024 canvas, inside the 72 % `viewBox`. `icon.json` drops the `tiles` layer; both appearances
share the same coloured glyphs on their gradient backgrounds, and the system derives the
Tinted and Clear renditions. `ictool` renders of the applied bundle match the approved previews
byte for byte in Default and Dark.
