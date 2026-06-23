# Play Store Asset Generation — Prompt Pack

Prompts for generating the Google Play Store visual assets for **ചങ്ങായി**
(Ch‌angāyi). Grounded in the app's real design language (palette, fonts, and
hand-drawn iconography pulled from the codebase).

## How to use this

There's a **Master Style Block** below. Paste it at the top of *every* prompt,
then append the specific asset prompt. This keeps all assets visually
consistent. Written for image models like Midjourney, DALL·E 3, Imagen, or
Ideogram (Ideogram / Imagen handle text + Malayalam script best — recommended
for anything with the wordmark).

> ⚠️ **Malayalam script caveat.** Image generators are unreliable with Malayalam
> — they will likely mangle "ചങ്ങായി". For any asset where the wordmark must be
> exact (icon, feature graphic), generate the **background / illustration** with
> these prompts, then **composite the real "ചങ്ങായി" text on top** using the
> actual Chilanka font already in the repo (`assets/fonts/Chilanka-Regular.ttf`).
> Notes below mark where this matters per-asset.

## Brand reference (from the codebase)

- **Fonts:** Chilanka (hand-drawn display / wordmark), Manjari (body text).
- **Aesthetic:** "drawn, not engineered" — wobbly hand-inked lines, warm paper.
- **Hand-drawn motifs:** sprout/seedling, cairn of stacked stones, open book,
  simple person figure.
- **Palette:**

  | Role | Hex |
  |---|---|
  | Paper / cream bg | `#E7E0D1`, `#F8F4ED`, `#FBFAF7` |
  | Ink (near-black charcoal) | `#211D17` |
  | Muted ink / secondary | `#6E665A` |
  | Clay / terracotta accent | `#A6633B`, `#C07A4B` |
  | Sage leaf green | `#7C8A63` |
  | Dark theme bg | `#1A1712` |

---

## MASTER STYLE BLOCK (prepend to every prompt)

```
A calm, handmade, Malayalam-first journaling aesthetic. Warm cream paper
background (#E7E0D1 / #F8F4ED), soft and matte, like aged sketchbook paper with
the faintest grain. All linework is hand-drawn with a fine ink pen — wobbly,
imperfect, organic, "drawn not engineered," never vector-clean. Primary ink is
warm near-black charcoal (#211D17). A single warm terracotta/clay accent
(#A6633B / #C07A4B) used sparingly. Occasional muted sage-leaf green (#7C8A63).
No gradients, no glossy 3D, no neon, no drop shadows, no busy detail. Generous
negative space, quiet and meditative, editorial and minimal. Hand-drawn motifs:
a small sprout/seedling, a cairn of stacked stones, an open book, a simple
person figure — all rendered as loose single-line pencil sketches.
```

---

## 1. App Icon — 512×512 PNG (required, 32-bit, ≤1MB)

> The wordmark must be exact → generate the **mark / background only**, then
> overlay real Chilanka text, OR use a symbol-based icon (safer). Two options:

**Option A — Symbol icon (recommended, most reliable):**

```
[MASTER STYLE BLOCK]
A square app icon, 512x512, centered composition on warm cream paper background.
A single hand-drawn sprout/seedling — two small leaves on a thin curved stem —
sketched in loose charcoal ink with one terracotta leaf. Centered, generous
margin, lots of calm empty space around it. Minimal, iconic, instantly readable
at small sizes. No text. Flat, matte, hand-illustrated.
```

**Option B — Wordmark icon (composite the text yourself):**

```
[MASTER STYLE BLOCK]
A square 512x512 app icon: empty warm cream paper background with a faint
hand-drawn wobbly underline stroke in charcoal near the lower-center, and a tiny
terracotta sprout doodle in one corner. Leave the center empty for text overlay.
```

Then composite **ചങ്ങായി** in Chilanka over the empty center.

---

## 2. Adaptive Icon foreground (Android, transparent PNG, safe zone = center 66%)

```
[MASTER STYLE BLOCK]
A single hand-drawn sprout/seedling motif, charcoal ink with one terracotta
leaf, centered within the middle 66% of the frame (Android adaptive icon safe
zone), transparent background, generous padding so nothing is clipped when masked
to a circle or rounded square. No text. Loose pencil-sketch line.
```

(Background layer is solid `#E7E0D1` — already configured in `pubspec.yaml`.)

---

## 3. Feature Graphic — 1024×500 PNG/JPG (required, shown atop the listing)

> Wordmark must be exact → generate background, composite "ചങ്ങായി" + tagline in
> Chilanka.

```
[MASTER STYLE BLOCK]
A wide 1024x500 banner on warm cream paper. Left two-thirds empty and calm for a
title overlay. On the right third, a loose hand-drawn vignette: a small cairn of
stacked stones, a sprout beside it, and a single bird-stroke in the sky — all
thin charcoal pencil lines with subtle terracotta touches. Soft, editorial,
meditative, lots of breathing room. No text in the image itself.
```

Then overlay **ചങ്ങായി** (large, Chilanka) + a short Malayalam tagline on the
left.

---

## 4. Phone Screenshots — 1080×1920 (min 2, up to 8; highest-impact assets)

> Best practice: **use real in-app screenshots** placed on a branded backdrop
> with a caption. Don't fully AI-generate these — Google wants real UI. Use this
> prompt only for the **backdrop frame**, then composite real screenshots in:

```
[MASTER STYLE BLOCK]
A vertical 1080x1920 marketing backdrop: warm cream paper with a faint hand-drawn
border doodle (tiny sprout in a corner, a wobbly underline). Empty center area
sized to hold a phone screenshot mockup. Space at top for a short hand-lettered
caption. Calm, minimal, lots of margin.
```

For each real screen (Today / Stones / Notes / Settings), drop the actual
screenshot in and add a one-line Malayalam caption in Chilanka, e.g.:

- ഇന്നത്തെ ഒരു ചിന്ത — *Today's thought*
- ഇഷ്ടപ്പെട്ടത് സൂക്ഷിക്കൂ — *Keep what you love*
- നിന്റെ വാക്കുകളിൽ — *In your own words*

---

## 5. (Optional) Promo / social tiles — 1:1 and 9:16

```
[MASTER STYLE BLOCK]
A square 1080x1080 social promo on cream paper. A single short handwritten-style
Malayalam observation, generous margins, a small terracotta sprout doodle and a
wobbly underline. Quiet, contemplative, shareable. (Leave room to overlay real
Chilanka text.)
```

The in-app **ShareCard** already produces exactly this look — those renders are
reusable as promo tiles.

---

## Required asset checklist (Google Play)

| Asset | Spec | Notes |
|---|---|---|
| App icon | 512×512 PNG, ≤1MB | exact wordmark → composite |
| Feature graphic | 1024×500 | required; composite title |
| Phone screenshots | 1080×1920, 2–8 | use real UI, branded backdrop |
| Adaptive icon | foreground PNG + `#E7E0D1` bg | already wired in `pubspec.yaml` |
| 7" / 10" tablet shots | optional | only if tablets are supported |

---

## Action items (independent of the prompts)

1. **The current `assets/icon.png` still says "ചങ്ങായി"** (the old name). It must be
   regenerated to **ചങ്ങായി** (or the symbol icon) and re-run through
   `flutter pub run flutter_launcher_icons`.
2. For **guaranteed-correct Malayalam**, render the wordmark assets directly from
   the app's own Chilanka font instead of relying on an image model — this
   sidesteps the script-mangling problem entirely.
