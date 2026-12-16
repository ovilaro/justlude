# App icon and glyphs — change history

How the icon got from the first Mosaic placeholder to the shipped Recreatium `.icon` bundle, with
the commits, the reasons and the files to look at. `assets/icon/README.md` owns the current file
map and build notes; `tools/icon-kit/README.md` documents the guide/measure tools; the design QA
round is [`qa/ios-2026-12-15-icon-and-ribbons.md`](qa/ios-2026-12-15-icon-and-ribbons.md).

## Timeline

| Date | Commit | Change |
|---|---|---|
| 2026-12-09 | `f9e85bd` | IOS0b scaffold: placeholder Mosaic icon in `ios/Mosaic/Resources/Assets.xcassets/AppIcon.appiconset/` (single 1024 px PNG) |
| 2026-12-13 | `85d97c5` | New four-tile icon from Google AI Studio artwork: `mosaic_icon.png` plus `mosaic_icon_dark.png` (light/dark PNGs); drafts `icon1.png`–`icon2.png` and backgrounds saved in `assets/icon/` |
| 2026-12-15 | `ed19302` | Vector masters and category ribbon glyphs added in `assets/icon/svg/` and `assets/icon/ribbons/`; third draft `icon3.png` added to `assets/icon/` |
| 2026-12-15 | `9d85c48` | `AppIcon.appiconset` replaced by a layered Icon Composer bundle `ios/Mosaic/Resources/AppIcon.icon/`: `tiles.svg` + white `glyphs.svg`, one glass group, light/dark linear-gradient fills, neutral shadow at 0.5 and translucency 0.35 |
| 2026-12-15 | `46f5500` | Category glyph imagesets (`Category*.imageset`) and ribbon colour sets (`Ribbon*Background.colorset`) added; ribbons, filter rows and search rows switch from SF Symbols to the vector glyphs |
| 2026-12-15 | `9b6b933` | Dark appearance inverted: hollow coloured tiles with coloured glyphs (`glyphs-dark.svg`, `tiles-dark.svg`), stroke inset by 8 units so edges match the light tiles |
| 2026-12-15 | `a405446` | `tools/icon-kit/` (guide sheets, size benchmarks, measure/compare helpers, fallback `make_appicon.py`) and the icon/ribbon design QA round recorded |
| 2026-12-15 | `357c13d` | **Shipped mark**: tiles dropped entirely; the four coloured glyphs alone in a 2 × 2 grid (`glyphs.svg` / `glyphs-dark.svg` at scale 10.8, centres 290 apart), on the same light and dark gradients |
| 2026-12-16 | `2f784f6` | Renamed to **Recreatium** (decided 2026-12-15, committed 2026-12-16): source files and docs renamed `justlude-*` → `recreatium-*`, icon art unchanged |

Supporting docs commits in the same series: `933dc84` (new icon, ribbons and Android icon
guidance), `80cf378` (ribbon/icon docs aligned with the shipped code), `0f54aa2` (glyph-only icon
recorded in the QA round).

## Gallery

Previews live in `docs/screenshots/icon-history/` at 256 px. The early drafts are
`assets/icon/icon1.png`–`icon3.png`; the tiled PNGs are rebuilt from the master with
`tools/icon-kit/make_appicon.py`; the `.icon` renditions are exported with `ictool`.

<p align="center">
  <img src="screenshots/icon-history/00-placeholder-mosaic.png" width="120" alt="Initial Mosaic placeholder icon">
  <img src="screenshots/icon-history/01-draft-icon1.png" width="120" alt="Early icon draft">
  <img src="screenshots/icon-history/01-draft-icon2.png" width="120" alt="Early icon draft">
  <img src="screenshots/icon-history/01-draft-icon3.png" width="120" alt="Early icon draft">
</p>
<p align="center"><sub>Initial scaffold placeholder, then the three early drafts (2026-12-09 to 2026-12-15)</sub></p>

<p align="center">
  <img src="screenshots/icon-history/02-tiled-light.png" width="120" alt="Tiled light icon, 2026-12-13">
  <img src="screenshots/icon-history/02-tiled-dark.png" width="120" alt="Tiled dark icon, 2026-12-13">
  <img src="screenshots/icon-history/03-liquid-glass-tiles.png" width="120" alt="Layered Liquid Glass tiled icon, 2026-12-15">
  <img src="screenshots/icon-history/04-dark-inverted.png" width="120" alt="Inverted dark appearance, 2026-12-15">
</p>
<p align="center"><sub>Tiled light and dark, the Icon Composer Liquid Glass tiled version, and the inverted dark appearance</sub></p>

<p align="center">
  <img src="screenshots/icon-history/05-glyph-only-light.png" width="120" alt="Shipped glyph-only icon, light">
  <img src="screenshots/icon-history/05-glyph-only-dark.png" width="120" alt="Shipped glyph-only icon, dark">
  <img src="screenshots/icon-history/05-glyph-only-tinted.png" width="120" alt="Shipped glyph-only icon, tinted light">
</p>
<p align="center"><sub>Shipped glyph-only 2 × 2 mark: light, dark and tinted</sub></p>

## What each design QA item changed

From [`qa/ios-2026-12-15-icon-and-ribbons.md`](qa/ios-2026-12-15-icon-and-ribbons.md):

1. **Fill too small** (`9d85c48`) — the mark was at 62 % of the canvas, below every neighbour
   measured on the phone (64–77 %); moved to the 72 % `viewBox` crop.
2. **Dark appearance larger than light** (`9b6b933`) — the 16-unit stroke grew 8 units outwards
   per edge; inset the stroke by half its width. Superseded by item 4.
3. **Ribbon too small** (`211fbd0`) — badge 20 → 30 pt (22 pt template glyph, 4 pt padding,
   bottom-left radius 12) with the category colour set.
4. **Glyph-only mark** (`357c13d`) — tiles dropped, each white glyph takes its former tile
   colour, 2 × 2 grid at 10.8 scale with 290-unit centres; the tiled master is kept as the
   legacy fallback source.

## Current state

- **iOS shipped:** `ios/Mosaic/Resources/AppIcon.icon/` — `icon.json` with one glass layer
  (`glyphs`) and `image-name-specializations` pointing at `Assets/glyphs.svg` (light) and
  `Assets/glyphs-dark.svg` (dark); both hold the same coloured glyphs, while the light and dark
  gradient backgrounds are `fill-specializations` in `icon.json`. The system derives the six
  renditions (Default, Dark, Tinted light/dark, Clear light/dark).
- **Source of the mark:** `assets/icon/svg/recreatium-icon-glyphs.svg` (identical to both layer
  SVGs); the tiled master is `recreatium-icon-master.svg`, with bleed variants saved and not
  shipped.
- **Ribbons:** `assets/icon/ribbons/` (`ic_category_*.svg` + `colors.json`) map to
  `Category*.imageset` and `Ribbon*Background.colorset`.
- **Android (groundwork for AND0):** `assets/icon/svg/recreatium-android-foreground-gradient.svg`
  — the glyph-only 2 × 2 layout with the original per-glyph gradients, scaled 0.87 to fit the
  61 % safe circle, over `recreatium-bg-light.svg` / `recreatium-bg-dark.svg`.
- **Limitations still saved for reference:** the 2026-12-13 tiled PNG set can be rebuilt with
  `tools/icon-kit/make_appicon.py`; earlier drafts `icon1.png`–`icon3.png` are history only.

## Rendering a rendition

```bash
ICT="$(xcode-select -p)/../Applications/Icon Composer.app/Contents/Executables/ictool"
"$ICT" ios/Mosaic/Resources/AppIcon.icon --export-image --output-file out.png \
  --platform iOS --rendition Default --width 512 --height 512 --scale 1
```

`--rendition`: `Default`, `Dark`, `TintedLight`, `TintedDark`, `ClearLight`, `ClearDark` (add
`--tint-color` / `--tint-strength` for the tinted ones).
