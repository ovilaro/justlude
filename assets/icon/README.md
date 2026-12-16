# App icon — source art

The master artwork for the Recreatium app icon. The iOS build consumes the glyph-only layer SVG
through the Icon Composer bundle in `ios/Mosaic/Resources/AppIcon.icon/` (see below); nothing in
`svg/` is bundled as-is.

**Provenance.** The icon is based on original artwork generated with Google AI Studio (Gemini),
which declines ownership of the output, and was then heavily reworked for the project — the
glyph-only 2 × 2 mark, the light and dark gradients, the vector masters and the layered Icon
Composer bundle are project-specific changes. The project ships it under its own AGPL-3.0
licence (see [`docs/licenses.md`](../../docs/licenses.md)). Earlier drafts (`icon1.png`,
`icon2.png`, `icon3.png`) came from ChatGPT and are kept only as history of the process; they are
not shipped and carry no licence row. Model output may not be protected by copyright at all and
is not unique — someone else could generate something similar — so the repository claims no
authorship over it. The full evolution, with previews in `docs/screenshots/icon-history/`, is in
[`docs/icon-history.md`](../../docs/icon-history.md).

## The masters (`svg/`)

| File | What it is |
|---|---|
| `recreatium-icon-glyphs.svg` | **The shipped iOS mark.** The four glyphs alone in a 2 × 2 grid — green book, red TV, amber meeple, blue gamepad — on the 72 % `viewBox` crop, no tiles. Same content as both `Assets/glyphs*.svg` layers of the icon bundle. |
| `recreatium-icon-master.svg` | The previous tiled mark: four tiles in a square grid with the glyphs knocked out in white. Kept as the legacy fallback source for the old appiconset and `make_appicon.py`; the Android foreground is glyph-only. Flat fills, no shadows or glows. |
| `recreatium-icon-monochrome.svg` | Same mark as a single white shape with the glyphs cut out through a mask. Used by the legacy `make_appicon.py` fallback for the old tiled tinted PNG; not used by the `.icon`, whose tint is system-derived. |
| `recreatium-bg-light.svg` | White → `#E2E8F0` diagonal gradient, default appearance. |
| `recreatium-bg-dark.svg` | `#090D16` → `#1E293B` diagonal gradient, dark appearance. |
| `recreatium-android-foreground-gradient.svg` | Android adaptive-icon foreground: the shipped glyph-only 2 × 2 mark with the per-glyph tonal gradients from the original tiled art. Not used by iOS. |
| `recreatium-icon-bleed-light.svg`, `recreatium-icon-bleed-dark.svg` | Bleeding variant, saved and not shipped (see below). |

The tiled master's mark is a 480 × 480 square at x 272–752, y 272–752 of the 1024 canvas (47 % of
the side). The shipped glyph-only layers place the same four 24-unit glyphs at a shared scale of
10.8 with centres 290 units apart (367 and 657), inside the 72 % `viewBox` crop
(`178.7 178.7 666.7 666.7`). The icon fills it to **72 %** by changing the `viewBox`, not by
scaling a bitmap, so the corners stay crisp at every size.

## Ribbon glyphs (`ribbons/`)

`ic_category_book.svg`, `ic_category_tv.svg`, `ic_category_movie.svg`, `ic_category_boardgame.svg`
and `ic_category_videogame.svg` are the same glyphs as on the tiles, drawn standalone on a 24 × 24
grid in white, plus `colors.json` with each category's ribbon background and foreground. They ship
as vector imagesets with *template* rendering (`CategoryBook`, `CategoryTV`, `CategoryMovie`,
`CategoryBoardGame`, `CategoryVideoGame`) so the app tints them, and the backgrounds as colour sets
(`Ribbon<Name>Background`). Only `book` and `game` exist as data categories today; the other three
are groundwork.

**How to use them in ribbons (iOS):** the glyph is a template, so tint it white (`#FFFFFF`) and
place it inside a solid badge filled with the category's background colour — 22 pt glyph,
4 pt padding, bottom-left radius 12 (`CategoryRibbon`) — so it stays legible over any cover art. `ic_category_tv.svg` and
`ic_category_videogame.svg` rely on `fill-rule="evenodd"`; Xcode handles that natively in SVG —
on Android it has to be mapped to `fillType="evenOdd"` (see below).

## Bleeding variant (saved, not shipped)

The bleed SVGs hold the same mark with the tiles overflowing the frame, so the squircle crops them
and the gaps show the background through. They are self-contained copies (background plus mark)
with `viewBox="283.4 283.4 457.1 457.1"` — the mark at 105 % of the canvas — and they are **not**
what the app ships today: the icon is still the 72 % version. Regenerate them from the master;
do not hand-edit.

## What the iOS app ships (`ios/Mosaic/Resources/AppIcon.icon/`)

The iOS icon is an Icon Composer `.icon` bundle: `icon.json` plus `Assets/glyphs.svg` and its
dark appearance `Assets/glyphs-dark.svg`. The layer SVGs hold only the four glyphs — no tiles —
arranged in a 2 × 2 grid on a `viewBox="178.7 178.7 666.7 666.7"` (the 72 % fill): each ribbon
glyph path on its 24-unit grid at a shared scale of 10.8, centred at (367, 367), (657, 367),
(367, 657) and (657, 657), filled with the colour of its former tile (green `#10B981`, red
`#F43F5E`, amber `#F59E0B`, blue `#3B82F6`). `icon.json` sets a linear-gradient `fill` for the
light background with a `dark` `fill-specializations` entry for the dark one, and one group of a
single `glass` layer (`glyphs`) with `individual` lighting, a neutral shadow at 0.5 and
translucency 0.35. Both appearances use the same coloured glyphs; the dark background makes
them read on their own. The system derives the six renditions — Default, Dark, Tinted light/dark
and Clear light/dark — so there are no hand-made appearance PNGs any more.

XcodeGen includes the bundle as a `wrapper.icon` resource. To review any rendition without the
GUI, use `ictool` from Icon Composer inside Xcode:

```bash
ICT="$(xcode-select -p)/../Applications/Icon Composer.app/Contents/Executables/ictool"
"$ICT" ios/Mosaic/Resources/AppIcon.icon --export-image --output-file out.png \
  --platform iOS --rendition ClearLight --width 512 --height 512 --scale 1
```

`--rendition` accepts `Default`, `Dark`, `TintedLight`, `TintedDark`, `ClearLight`, `ClearDark`
(add `--tint-color` / `--tint-strength` for the tinted ones). To edit by hand:
`open -a "Icon Composer" ios/Mosaic/Resources/AppIcon.icon`.

The flat-SVG rule still applies to the layers: no drop shadows, glows, blurs or fake
highlights baked into the artwork — the system is the only lighting.

### The previous appiconset fallback

The icon shipped until the `.icon` landed as an `AppIcon.appiconset` with three opaque
1024 × 1024 PNGs (light, dark and tinted), rasterised from a combined SVG at the same 72 %
`viewBox`, with the alpha channel flattened because the App Store rejects icons that carry one.
That set was removed from the catalog; `tools/icon-kit/make_appicon.py` rebuilds the same three
tiled PNGs (byte-identical to the removed set, from `recreatium-icon-master.svg`) if the `.icon`
ever has to go back to a plain asset catalog. It does not render the glyph-only mark.

The measuring and preview helpers live in the same `tools/icon-kit/` folder.

## Android (groundwork for AND0 — there is no `android/` module yet)

Android does not run a Liquid Glass shader, so the adaptive icon uses
`recreatium-android-foreground-gradient.svg` — the shipped glyph-only 2 × 2 mark with the original
per-glyph tonal gradients (`g-book`, `g-tv`, `g-board`, `g-game`) — over
`recreatium-bg-light.svg`, with `recreatium-bg-dark.svg` under `drawable-night` if the launcher
honours night resources.

- **Canvas:** the adaptive icon layer is 108 dp; only the central 72 dp is visible and the safe
  circle is 66 dp (61 %). The foreground reproduces the iOS glyph layout scaled by 0.87 around
  the canvas centre (glyph scale 9.396, centres 385.85/638.15), about 43 % of the canvas wide, so
  the glyph corners stay inside the 61 % safe circle. Check any change with
  `tools/icon-kit/iconkit.swift guides`/`measure`; do not enlarge it further or a circular
  launcher clips the outer glyphs. Never pre-mask the shape.
- **`ic_launcher.xml`** lives in `res/mipmap-anydpi-v26/` and declares `<background>`,
  `<foreground>` and `<monochrome>`; older launchers ignore `<monochrome>`.
- **`VectorDrawable` does not support SVG `<mask>`.** The monochrome layer has to be one path with
  `fillType="evenOdd"` (the tiles plus the glyph shapes as holes) or a raster fallback; generate
  it when AND0 starts rather than keeping the SVG's mask.
- **Gradients in VectorDrawable** need `<aapt:attr name="android:fillColor"><gradient …/></aapt:attr>`
  per glyph with absolute start/end coordinates computed from each glyph's box; the SVG
  `objectBoundingBox` percentages do not carry over.
- **Glyphs** map to `android:fillType="evenOdd"` on `ic_category_tv` and `ic_category_videogame`
  (or `PathFillType.EvenOdd` in Compose `ImageVector`).
- The Play Store listing icon is separate: 512 × 512 with alpha, not this foreground.

## Constraints for any replacement

- 1024 × 1024, sRGB, no alpha, full bleed, **no rounded corners or shadow** — iOS applies its
  own mask.
- Keep the content inside the inner 80 % of the canvas for iOS, and inside the 61 % circle for
  Android's adaptive icon; the same SVG serves both, rescaled.
- Check the result at 180 px (the size the system renders) and at 29 px before shipping.
