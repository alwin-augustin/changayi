#!/usr/bin/env python3
"""Changayi — Play Store asset compositor (v2: handmade material pass).

Art-directs REAL emulator captures (raw/) into the final Play Store set.
v2 changes against v1: layered paper (mottling + fibre + flecks + light
fall-off instead of a binary dither), pen-pressure ink modulation on
handwritten type, tapered hand rules, optical micro-offsets so nothing sits
at mathematically perfect centres. The logo stays untouched (brand rule).
"""
import math
import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[1]
RAW = ROOT / "raw"
OUT = ROOT / "screenshots"
FEAT = ROOT / "feature"
FONT_DIR = ROOT.parent / "assets" / "fonts"
LOGO_CHARCOAL = ROOT.parent / "assets" / "logo" / "changayi_logo_charcoal.png"
LOGO_GREEN = ROOT.parent / "assets" / "logo" / "changayi_logo_green.png"

PAPER      = (248, 244, 237)  # #F8F4ED paper100
INK        = (33, 29, 23)     # #211D17 ink900
INK_MUTED  = (111, 103, 92)   # #6F675C
CLAY       = (166, 99, 59)    # #A6633B clay600
HAIRLINE   = (201, 189, 168)  # ink200 edge

CHILANKA = str(FONT_DIR / "Chilanka-Regular.ttf")

W, H = 1080, 1920
PHONE_CROP = (0, 120, 1080, 2376)   # trims status bar + gesture pill

WORDMARK = "ചങ്ങായി"                                        # ചങ്ങായി
TAGLINE  = "എല്ലാ ദിവസവും ഒരു ചെറിയ കുറിപ്പ്."  # എല്ലാ ദിവസവും ഒരു ചെറിയ കുറിപ്പ്.


# ---------------------------------------------------------------- paper ---
def _field(w, h, cell, rng):
    """Smooth low-frequency value-noise field, upscaled bicubic."""
    gw, gh = w // cell + 2, h // cell + 2
    im = Image.new("L", (gw, gh))
    im.putdata([int(rng.random() * 255) for _ in range(gw * gh)])
    return im.resize((w, h), Image.BICUBIC)


def paper_ground(w=W, h=H, seed=20260823):
    """Warm paper that behaves like a scanned sheet: broad tonal mottling,
    fibre-level variation, fine grain, sparse flecks, gentle light fall-off."""
    rng = random.Random(seed)
    f1, f2, f3 = _field(w, h, 170, rng), _field(w, h, 44, rng), _field(w, h, 7, rng)
    p1, p2, p3 = f1.load(), f2.load(), f3.load()
    im = Image.new("RGB", (w, h))
    px = im.load()
    cx, cy = w / 2.0, h / 2.0
    maxd = math.hypot(cx, cy)
    br, bg, bb = PAPER
    for y in range(h):
        for x in range(w):
            d = ((p1[x, y] / 255 - .5) * 6.2
                 + (p2[x, y] / 255 - .5) * 3.4
                 + (p3[x, y] / 255 - .5) * 2.2)
            t = 1.0 - math.hypot(x - cx, y - cy) / maxd      # 0 edge -> 1 centre
            d += (t - 0.60) * 2.4                            # light fall-off
            px[x, y] = (
                max(0, min(255, int(br + d * 1.08))),
                max(0, min(255, int(bg + d))),
                max(0, min(255, int(bb + d * 0.84))),
            )
    d = ImageDraw.Draw(im)
    for _ in range(int(w * h / 8500)):                       # sparse flecks
        x, y = rng.randrange(w), rng.randrange(h)
        col = rng.choice([(227, 221, 207), (215, 207, 191),
                          (253, 250, 243), (233, 225, 210)])
        d.point((x, y), fill=col)
        if rng.random() < 0.14:
            d.point((x + 1, y), fill=col)
    for _ in range(max(8, int(w * h / 150000))):             # short fibres
        x, y = rng.randrange(w), rng.randrange(h)
        ln = rng.randint(4, 11)
        ang = rng.uniform(0, math.pi)
        col = (230, 224, 210) if rng.random() < 0.5 else (251, 248, 241)
        d.line([(x, y), (x + ln * math.cos(ang), y + ln * math.sin(ang))],
               fill=col, width=1)
    return im


# ------------------------------------------------------------------ ink ---
def chilanka(size):
    return ImageFont.truetype(CHILANKA, size)


def draw_ink_text(canvas, lines, y, size, color=INK, align="center",
                  x_fixed=None, seed=11, leading=1.30):
    """Handwritten text with pen-pressure: stroke density is modulated by a
    slow noise field, so ink pools and thins like a real nib."""
    rng = random.Random(seed)
    layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    font = chilanka(size)
    step = int(size * leading)
    nf = _field(canvas.width, canvas.height, 110, rng).load()
    placed = []
    for i, ln in enumerate(lines):
        bb = d.textbbox((0, 0), ln, font=font)
        tw = bb[2] - bb[0]
        if x_fixed is not None:
            x = x_fixed
        elif align == "center":
            x = (canvas.width - tw) // 2 + rng.randint(-4, 6)   # optical offset
        else:
            x = align
        ly = y + i * step
        d.text((x, ly - bb[1]), ln, font=font, fill=color + (255,))
        placed.append((x, ly, tw))
    box = layer.getbbox()
    if box:
        a = layer.split()[3].load()
        x0, y0, x1, y1 = box
        for yy in range(y0, y1):
            for xx in range(x0, x1):
                v = a[xx, yy]
                if v:
                    a[xx, yy] = int(v * (0.87 + 0.13 * nf[xx, yy] / 255))
        layer.putalpha(layer.split()[3])
    canvas.alpha_composite(layer, (0, 0))
    return y + len(lines) * step, placed


def hand_rule(canvas, cx, y, length=170, color=CLAY, seed=7):
    """Pressure-tapered rule: thicker through the middle, thinning out at the
    ends, with a slow bow. No terminal dots (they read as stickers)."""
    rnd = random.Random(seed)
    d = ImageDraw.Draw(canvas)
    n = 30
    x0 = cx - length / 2
    bow = rnd.uniform(-2.4, 2.4)
    pts = []
    for i in range(n + 1):
        t = i / n
        x = x0 + length * t
        yj = y + bow * math.sin(t * math.pi) + (rnd.random() - .5) * 1.8
        pts.append((x, yj))
    for i in range(n):
        t = (i + .5) / n
        wd = max(1, int(round(3.8 * math.sin(t * math.pi) ** 0.65 + rnd.random())))
        d.line([pts[i], pts[i + 1]], fill=color, width=wd)


# ---------------------------------------------------------------- phone ---
def phone_print(screenshot_path, target_h, radius=30):
    shot = Image.open(screenshot_path).convert("RGB").crop(PHONE_CROP)
    tw = round(shot.width * target_h / shot.height)
    shot = shot.resize((tw, target_h), Image.LANCZOS)
    mask = Image.new("L", (tw, target_h), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [0, 0, tw - 1, target_h - 1], radius, fill=255)
    card = Image.new("RGBA", (tw + 4, target_h + 4), (0, 0, 0, 0))
    card.paste(shot, (2, 2), mask)
    ImageDraw.Draw(card).rounded_rectangle(
        [1, 1, tw + 2, target_h + 2], radius, outline=HAIRLINE, width=1)
    pad = 90
    sh = Image.new("RGBA", (card.width + pad * 2, card.height + pad * 2), (0, 0, 0, 0))
    a1 = Image.new("RGBA", sh.size, (0, 0, 0, 0))
    ImageDraw.Draw(a1).rounded_rectangle(
        [pad + 2, pad + 6, pad + card.width - 2, pad + card.height + 7],
        radius, fill=(33, 29, 23, 21))
    a2 = Image.new("RGBA", sh.size, (0, 0, 0, 0))
    ImageDraw.Draw(a2).rounded_rectangle(
        [pad, pad + 2, pad + card.width, pad + card.height],
        radius, fill=(33, 29, 23, 13))
    sh = Image.alpha_composite(sh, a1)
    sh = Image.alpha_composite(sh, a2).filter(ImageFilter.GaussianBlur(13))
    return card, sh


def paste_phone(canvas, card, sh, cx, top):
    canvas.paste(sh, (cx - sh.width // 2, top - 90), sh)
    canvas.alpha_composite(card, (cx - card.width // 2, top))


def signature(canvas, size=46, cy=None):
    mark = Image.open(LOGO_CHARCOAL).convert("RGBA")
    w = round(mark.width * size / mark.height)
    mark = mark.resize((w, size), Image.LANCZOS)
    if cy is None:
        cy = H - 74 - size // 2
    canvas.alpha_composite(mark, ((W - w) // 2, cy - size // 2))


# ---------------------------------------------------------------- frames ---
def frame(headline, raw_name, out_name, phone_h, headline_size=68,
          rule=False, layout="center", hy=106, seed=11):
    canvas = paper_ground().convert("RGBA")
    end_y, _ = draw_ink_text(canvas, headline.split("|"), hy,
                             headline_size, seed=seed)
    if rule:
        hand_rule(canvas, W // 2 + 3, end_y + 26, seed=seed + 3)
    card, sh = phone_print(RAW / raw_name, phone_h)
    top = max(end_y + (86 if not rule else 74), H - 176 - phone_h)
    if layout == "center":
        paste_phone(canvas, card, sh, W // 2, top)
    elif layout == "share":
        paste_phone(canvas, card, sh, 700, top)
        gen = Image.open(ROOT / "share" / "actual-generated-share-card.png").convert("RGB")
        gw = 452
        gh = round(gen.height * gw / gen.width)
        gen = gen.resize((gw, gh), Image.LANCZOS)
        gm = Image.new("L", (gw, gh), 0)
        ImageDraw.Draw(gm).rectangle([0, 0, gw - 1, gh - 1], fill=255)
        gc = Image.new("RGBA", (gw + 4, gh + 4), (0, 0, 0, 0))
        gc.paste(gen, (2, 2), gm)
        ImageDraw.Draw(gc).rectangle([1, 1, gw + 2, gh + 2],
                                     outline=HAIRLINE, width=1)
        gs = Image.new("RGBA", (gw + 160, gh + 160), (0, 0, 0, 0))
        ImageDraw.Draw(gs).rectangle([80, 86, 80 + gw, 86 + gh],
                                     fill=(33, 29, 23, 19))
        gs = gs.filter(ImageFilter.GaussianBlur(13))
        gx, gy = 118, top + 120
        canvas.paste(gs, (gx - 80, gy - 80), gs)
        canvas.alpha_composite(gc, (gx, gy))
    signature(canvas)
    OUT.mkdir(exist_ok=True)
    final = canvas.convert("RGB")
    final.save(OUT / out_name, "PNG")
    print("wrote", OUT / out_name, final.size)


# ------------------------------------------------------------ feature ------
def feature_graphic():
    w, h = 1024, 500
    canvas = paper_ground(w, h, seed=20260824).convert("RGBA")
    d = ImageDraw.Draw(canvas)
    f_big = chilanka(100)
    f_sub = chilanka(34)
    wb = d.textbbox((0, 0), WORDMARK, font=f_big)
    tb = d.textbbox((0, 0), TAGLINE, font=f_sub)
    wm_h = wb[3] - wb[1]
    tg_w, tg_h = tb[2] - tb[0], tb[3] - tb[1]

    msz = 50
    mark_img = Image.open(LOGO_GREEN).convert("RGBA")
    mw = round(mark_img.width * msz / mark_img.height)
    mark_img = mark_img.resize((mw, msz), Image.LANCZOS)

    gap_mw, gap_wt, gap_tr = 30, 26, 24
    block_h = msz + gap_mw + wm_h + gap_wt + tg_h + gap_tr + 4
    by = (h - block_h) // 2
    bx = 92

    mark_layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    mark_layer.paste(mark_img, (bx, by), mark_img)
    canvas.alpha_composite(mark_layer)

    draw_ink_text(canvas, [WORDMARK], by + msz + gap_mw, 100,
                  x_fixed=bx - 4, seed=21)
    ty = by + msz + gap_mw + wm_h + gap_wt
    draw_ink_text(canvas, [TAGLINE], ty, 34, color=INK_MUTED,
                  x_fixed=bx, seed=22)
    hand_rule(canvas, bx + min(tg_w // 2 + 10, 150), ty + tg_h + gap_tr,
              length=min(tg_w, 190), seed=23)

    shot = Image.open(RAW / "01-home-real.png").convert("RGB").crop((60, 240, 1020, 1940))
    gh = 386
    gw = round(shot.width * gh / shot.height)
    shot = shot.resize((gw, gh), Image.LANCZOS)
    radius = 20
    mask = Image.new("L", (gw, gh), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, gw - 1, gh - 1], radius, fill=255)
    card = Image.new("RGBA", (gw + 2, gh + 2), (0, 0, 0, 0))
    card.paste(shot, (1, 1), mask)
    ImageDraw.Draw(card).rounded_rectangle([0, 0, gw + 1, gh + 1], radius,
                                           outline=HAIRLINE, width=1)
    gx = w - 64 - gw
    gy = (h - gh) // 2
    pad = 44
    gsh = Image.new("RGBA", (gw + pad * 2, gh + pad * 2), (0, 0, 0, 0))
    ImageDraw.Draw(gsh).rounded_rectangle([pad, pad + 5, pad + gw, pad + gh + 7],
                                          radius, fill=(33, 29, 23, 20))
    gsh = gsh.filter(ImageFilter.GaussianBlur(11))
    canvas.paste(gsh, (gx - pad, gy - pad), gsh)
    canvas.alpha_composite(card, (gx, gy))

    FEAT.mkdir(exist_ok=True)
    final = canvas.convert("RGB")
    final.save(FEAT / "changayi-feature-graphic.png", "PNG")
    print("wrote", FEAT / "changayi-feature-graphic.png", final.size)


if __name__ == "__main__":
    # 01 NOTICE
    frame("ഇന്നത്തെ കുറിപ്പ്.",
          "01-home-real.png", "01-notice.png", 1396, headline_size=74, seed=11)
    # 02 READ - "നമുക്കു അറിയാവുന്ന കാര്യങ്ങൽ തന്നെ."
    frame("നമുക്കു അറിയാവുന്ന|"
          "കാര്യങ്ങൽ തന്നെ.",
          "02-reading-real.png", "02-read.png", 1316, headline_size=62, seed=12)
    # 03 KEEP
    frame("ഇഷ്ടപ്പെട്ടത്|"
          "കല്ലുകളായി സൂക്ഷിക്കാം.",
          "03-kallukal-real.png", "03-kallukal.png", 1316, headline_size=62, seed=13)
    # 04 WRITE
    frame("മനസ്സിൽ വന്നത്|"
          "കുറിച്ചുവയ്ക്കാം.",
          "04-notes-real.png", "04-notes.png", 1316, headline_size=62, seed=14)
    # 05 SHARE
    frame("ഇഷ്ടപ്പെട്ട വരി|"
          "ഒരാൽക്കു കൂടി അയക്കാം.",
          "05-share-real.png", "05-share.png", 1236, headline_size=62,
          layout="share", seed=15)
    # 06 RETURN
    frame("നാളെ വീണ്ടും കാണാം",
          "06-daily-real.png", "06-return.png", 1356, headline_size=70,
          rule=True, seed=16)
    feature_graphic()
