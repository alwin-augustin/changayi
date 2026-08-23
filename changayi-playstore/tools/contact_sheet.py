#!/usr/bin/env python3
"""QA contact sheet: six finals in reading order, feature graphic, raw refs."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
PAPER = (248, 244, 237)
INK = (33, 29, 23)
MUTED = (111, 103, 92)
HAIR = (201, 189, 168)
CHILANKA = str(ROOT.parent / "assets" / "fonts" / "Chilanka-Regular.ttf")

TW = 330          # thumb width
GAP = 36
COLS = 3
PAD = 56

def thumb(p, w=TW):
    im = Image.open(p).convert("RGB")
    h = round(im.height * w / im.width)
    return im.resize((w, h), Image.LANCZOS)

shots = [thumb(ROOT / "screenshots" / f"{n}.png")
         for n in ["01-notice", "02-read", "03-kallukal",
                   "04-notes", "05-share", "06-return"]]
feat = thumb(ROOT / "feature" / "changayi-feature-graphic.png", TW * COLS + GAP * 2 - 0)
raws = [thumb(ROOT / "raw" / f"{n}", 200)
        for n in ["01-home-real.png", "02-reading-real.png", "03-kallukal-real.png",
                  "04-notes-real.png", "05-share-real.png", "06-daily-real.png",
                  "05b-os-share-targets.png"]]

th = shots[0].height
rows = 2
sheet_w = PAD * 2 + COLS * TW + (COLS - 1) * GAP
feat_h = feat.height
raw_row_h = max(r.height for r in raws)
sheet_h = PAD + 40 + rows * th + GAP + 40 + feat_h + GAP + 40 + raw_row_h + 30 + PAD

sheet = Image.new("RGB", (sheet_w, sheet_h), PAPER)
d = ImageDraw.Draw(sheet)
f_head = ImageFont.truetype(CHILANKA, 26)
f_lab = ImageFont.truetype(CHILANKA, 20)

d.text((PAD, PAD - 6), "ചങ്ങായി — Play Store contact sheet",
       font=f_head, fill=INK)

y = PAD + 44
for i, s in enumerate(shots):
    r, c = divmod(i, COLS)
    x = PAD + c * (TW + GAP)
    yy = y + r * (th + GAP + 34)
    sheet.paste(s, (x, yy))
    d.rectangle([x, yy, x + TW - 1, yy + th - 1], outline=HAIR)
    label = f"0{i+1}"
    d.text((x, yy + th + 8), label, font=f_lab, fill=MUTED)

y2 = y + rows * th + GAP * 1 + 34 * 2 - 34 + GAP
y2 = y + 2 * (th + 34) + 18
d.text((PAD, y2), "feature graphic 1024×500", font=f_lab, fill=MUTED)
fy = y2 + 32
sheet.paste(feat, (PAD, fy))
d.rectangle([PAD, fy, PAD + feat.width - 1, fy + feat.height - 1], outline=HAIR)

ry = fy + feat.height + 46
d.text((PAD, ry), "raw emulator captures (ground truth)", font=f_lab, fill=MUTED)
rx = PAD
for rimg in raws:
    sheet.paste(rimg, (rx, ry + 36))
    d.rectangle([rx, ry + 36, rx + rimg.width - 1, ry + 36 + rimg.height - 1], outline=HAIR)
    rx += rimg.width + 24

out = ROOT / "contact-sheet.png"
sheet.save(out, "PNG")
print("wrote", out, sheet.size)
