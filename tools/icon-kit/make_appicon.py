#!/usr/bin/env python3
"""Build flattened 1024x1024 AppIcon PNGs (light, dark, tinted) from the SVG sources.

Usage: make_appicon.py [output_dir] [--fraction 0.72]

Needs macOS with Quick Look (qlmanage) and the Swift toolchain. The icon the app ships today
is the .icon bundle under ios/Mosaic/Resources/AppIcon.icon/; this script is the fallback that
rebuilds the old AppIcon.appiconset PNGs at the same fill fraction.
"""

import argparse
import pathlib
import re
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parents[2]
SVG = ROOT / "assets" / "icon" / "svg"
MARK = 480  # the mark is a 480 x 480 square centred in the 1024 canvas
KIT = pathlib.Path(__file__).resolve().parent / "iconkit.swift"


def inner(path: pathlib.Path) -> str:
    text = path.read_text()
    m = re.match(r"(?s)^\s*<svg[^>]*>(.*)</svg>\s*$", text)
    if not m:
        sys.exit(f"not an SVG: {path}")
    return m.group(1)


def defs(fragment: str) -> str:
    m = re.search(r"(?s)(<defs>.*?</defs>)", fragment)
    return m.group(1) if m else ""


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("out", nargs="?", default=".", help="output directory")
    parser.add_argument("--fraction", type=float, default=0.72,
                        help="mark size as a fraction of the canvas (default 0.72)")
    args = parser.parse_args()

    out = pathlib.Path(args.out).resolve()
    out.mkdir(parents=True, exist_ok=True)
    mark = inner(SVG / "recreatium-icon-master.svg")
    mono = inner(SVG / "recreatium-icon-monochrome.svg")
    bg_light = inner(SVG / "recreatium-bg-light.svg")
    bg_dark = inner(SVG / "recreatium-bg-dark.svg")

    side = MARK / args.fraction
    vb = f"{512 - side / 2:.1f} {512 - side / 2:.1f} {side:.1f} {side:.1f}"

    with tempfile.TemporaryDirectory() as tmp:
        work = pathlib.Path(tmp)
        kit = work / "iconkit"
        subprocess.run(["swiftc", "-O", str(KIT), "-o", str(kit)], check=True)
        jobs = {
            "mosaic_icon.png": (bg_light, mark),
            "mosaic_icon_dark.png": (bg_dark, mark),
            "mosaic_icon_tinted.png": (bg_dark, mono),
        }
        for name, (bg, art) in jobs.items():
            svg = work / f"{name}.svg"
            svg.write_text(
                f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{vb}" width="2048" height="2048">'
                f"{defs(bg)}{defs(art)}{bg}{art}</svg>"
            )
            subprocess.run(["timeout", "40", "qlmanage", "-t", "-s", "1024", "-o", str(work), str(svg)],
                           check=False, capture_output=True)
            rendered = work / f"{name}.svg.png"
            if not rendered.exists():
                sys.exit(f"Quick Look did not render {svg}")
            subprocess.run([str(kit), "opaque", str(rendered), str(out / name)], check=True)
    print(f"written to {out}")


if __name__ == "__main__":
    main()
