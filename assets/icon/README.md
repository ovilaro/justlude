# App icon — source art

The master artwork for the Mosaic app icon. The iOS build consumes flattened exports of
these files through `ios/Mosaic/Resources/Assets.xcassets/AppIcon.appiconset/`; nothing here
is bundled as-is.

**Provenance.** Both proposals were generated with ChatGPT (OpenAI) and then exported from
Pixelmator. OpenAI's terms assign the output to the user, and the project ships it under its
own AGPL-3.0 licence (see [`docs/licenses.md`](../../docs/licenses.md)). The output may not
be protected by copyright at all and is not unique — someone else could generate something
similar — so the repository claims no authorship over it.

| File | What it is |
|---|---|
| `icon1.png` | **The master.** The illustrated box of media (book, gamepad, dice, clapperboard, meeple, film reel) with a spark burst, on transparency. |
| `icon-bg-light.png` | Blue radial gradient, default appearance. |
| `icon-bg-dark.png` | Navy radial gradient, dark appearance. |
| `icon2.png` | Earlier proposal without the spark burst, denser inside the box. Kept for reference; not used. |

## How the two shipped PNGs are made

`icon1.png` is composited over each background at 72 % of the canvas width, centred, then
flattened to 1024 × 1024, sRGB, **without an alpha channel** (the App Store rejects app icons
that carry one). The result lands as `mosaic_icon.png` (default) and `mosaic_icon_dark.png`
(dark) in the `AppIcon` set, wired by its `Contents.json`.

No Icon Composer layer file is used: each appearance is one flattened image.

## Constraints for any replacement

- 1024 × 1024, sRGB, no alpha, full bleed, **no rounded corners or shadow** — iOS applies its
  own mask.
- Keep the content inside the inner 80 % of the canvas for iOS, and inside the 61 % circle
  for Android's adaptive icon; the same master serves both, rescaled.
- Check it at 180 px (the size the system actually renders) before shipping: fine detail
  smaller than ~4 px of the master disappears.
- The tinted appearance is not supplied. iOS derives it from the default artwork; a purpose
  made single-tone silhouette would read better if that matters later.
