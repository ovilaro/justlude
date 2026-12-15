# icon-kit

Small local toolbox for the app icon: drawing guides, size comparisons, composition and
measurement. It is one self-contained Swift file (`iconkit.swift`, macOS Core Graphics and
Core Text only) plus a helper to rasterise the icon sources.

```bash
swiftc -O tools/icon-kit/iconkit.swift -o /tmp/iconkit
/tmp/iconkit            # prints the command list
```

## Commands

| Command | What it does |
|---|---|
| `guides <out.png> [ghost.png]` | 1024 × 1024 transparent guide sheet: iOS squircle mask, iOS safe square (80 %), Android safe circle (61 %) and 72 dp box, 64 px grid, centre cross. Optional ghost of a glyph. |
| `bench <icon.png> <out.png>` | The icon masked as a squircle at 1024, 180, 120, 60, 40 and 29 px on light and dark panels. |
| `sizes <out.png> "label:light.png:dark.png" …` | Comparison sheet: for each proposal a light row and a dark row at 180, 120, 60, 40 and 29 px. |
| `sheet <out.png> <icon> <label> …` | Contact sheet of masked icons at 240 px. |
| `compose <content.png> <bg.png> <out.png> <fraction 0–1> [dy]` | Scales and centres the content's opaque box over the background at the given fraction of the canvas (no cropping of the shadow's falloff). `dy` shifts it up. |
| `overlay <bg.png> <fg.png> <out.png>` | Draws both 1:1 on 1024, opaque. |
| `opaque <in.png> <out.png>` | Redraws without an alpha channel (App Store rejects icons that carry one). |
| `crop <in.png> <out.png> <x> <y> <side> [zoom]` | Crops a square region (top-left origin), optional pixel zoom. |
| `closeup <icon.png> <out.png>` | Renders the icon at 180 px and enlarges it 4× without interpolation, plus 1:1 sizes. |
| `compare <a.png> <b.png> <out.png>` | Two proposals side by side at 150 and 180/120/60/40/29. |
| `measure <img.png>` | Bounding box of opaque pixels and percentage of the canvas. |
| `mono <content.png> <out.png> <2–5> <detail> [flat] [clean]` | Smoothed posterisation of the art with a fixed grey ramp (`detail` is the downsample size; `flat` flattens the pawn and film reel; `clean` adds a majority filter). |
| `sticker <in.png> <out.png>` | Two-tone: light fills, dark outlines left transparent. |
| `dechecker <in.png> <out.png>` | Flood-fills a baked transparency checkerboard from the edges. |
| `neg <in.png> <out.png>` | Inverts colour, keeping alpha. |
| `bold <in.png> <out.png> <radius>` | Thickens dark strokes (for line art). |

## Icon workflow

The vector sources live in `assets/icon/svg/`; the iOS icon is the Icon Composer bundle
`ios/Mosaic/Resources/AppIcon.icon/` (see `assets/icon/README.md` for the file map and the
Liquid Glass layers).

- **Review a rendition** with `ictool` from Icon Composer inside Xcode:

  ```bash
  ICT="$(xcode-select -p)/../Applications/Icon Composer.app/Contents/Executables/ictool"
  "$ICT" ios/Mosaic/Resources/AppIcon.icon --export-image --output-file out.png \
    --platform iOS --rendition Dark --width 512 --height 512 --scale 1
  ```

  `--rendition`: `Default`, `Dark`, `TintedLight`, `TintedDark`, `ClearLight`, `ClearDark`
  (add `--tint-color` / `--tint-strength` for the tinted ones).

- **Rebuild the flat `AppIcon.appiconset` PNGs** (only needed if the `.icon` ever has to go
  back to a plain asset catalog): `tools/icon-kit/make_appicon.py` builds the combined SVGs at
  the 72 % `viewBox`, rasterises them at 1024 with Quick Look and flattens them with
  `opaque`. It needs no arguments beyond an output directory.

- **Sanity checks before shipping:** `measure` (the mark should be the 72 % of the canvas),
  `sizes` (180 down to 29 px, light and dark), and the `ictool` dark and tinted renditions.

The previews produced during the icon work are not committed; regenerate anything with the
commands above.
