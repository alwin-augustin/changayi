#!/usr/bin/env python3
"""Generate the Google Play store-listing icon from the Changayi stone logo.

Spec compliance (developer.android.com icon-design-specifications):
  - 512 x 512 px, 32-bit PNG, RGB, <= 1024 KB
  - full-square artwork; Google Play applies masking (radius 30%) + shadow
  - no baked-in rounded corners or drop shadows
  - artwork centred on the keyline area rather than forced full-bleed

Metadata policy (support.google.com answer 9898842): plain brand mark, no
text, badges, ranking symbols or misleading indicators; matches the in-app
launcher icon (stone on paper #EEE9DD).
"""
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT.parent / "assets" / "logo" / "changayi_logo_green.png"
OUT = ROOT / "icon"
BG = (238, 233, 221)          # #EEE9DD — same as ic_launcher_background
SIZE = 512
STONE_H = 300                 # ≈59% of canvas: comfortably inside the keyline


def build():
    OUT.mkdir(exist_ok=True)
    canvas = Image.new("RGB", (SIZE, SIZE), BG)

    stone = Image.open(SRC).convert("RGBA")
    w = round(stone.width * STONE_H / stone.height)
    stone = stone.resize((w, STONE_H), Image.LANCZOS)

    # centre optically on the keyline grid
    x = (SIZE - w) // 2
    y = (SIZE - STONE_H) // 2
    canvas.paste(stone, (x, y), stone)

    final = OUT / "changayi-store-icon.png"
    canvas.save(final, "PNG", optimize=True)
    print("wrote", final, f"({final.stat().st_size / 1024:.0f} KB)")

    # QA-only preview: simulate Play's dynamic 30%-radius mask
    mask = Image.new("L", (SIZE, SIZE), 0)
    from PIL import ImageDraw
    r = int(SIZE * 0.30)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, SIZE - 1, SIZE - 1],
                                           radius=r, fill=255)
    prev = Image.new("RGB", (SIZE, SIZE), (250, 250, 250))
    prev.paste(canvas, (0, 0), mask)
    prev.save(OUT / "changayi-store-icon-masked-preview.png", "PNG")
    print("wrote", OUT / "changayi-store-icon-masked-preview.png")


if __name__ == "__main__":
    build()
