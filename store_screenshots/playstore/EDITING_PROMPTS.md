# Editing prompts for Play Store screenshots

These are for recreating or tweaking the frames in `playstore/`. Two approaches:
**(A)** ChatGPT / image editor prompts, and **(B)** the exact HTML recipe actually used.

The raw app screenshots are in the parent folder: `1_today_paper.png`, `2_stones.png`,
`3_themes.png`, `4_notes_empty.png`, `5_today_night.png`.

---

## Shared art direction (paste this first, then a per-frame block)

> Create a Google Play Store screenshot, **1080 × 1920 px (9:16 portrait)**.
> Aesthetic: calm, literary, minimal — "a paper journal, not an app store ad."
> Background: a soft warm radial gradient from cream `#F8F4ED` (top) to warm sand
> `#E9E1D2` (bottom). Generous whitespace. No clutter, no badges, no stars, no
> gradients-as-decoration, no neon.
> Top third: a small clay-orange dot (`#C07A4B`, ~14px), then a tiny uppercase
> kicker in clay `#8E5230` with wide letter-spacing, then a large two-line
> **Malayalam headline** in a soft rounded handwriting font (Chilanka) in warm
> near-black `#211D17`, then one quiet **English subline** in a clean sans
> (Manjari) in muted brown-grey `#6E665A`, centered.
> Bottom: place the provided app screenshot inside a dark rounded phone frame
> (corner radius ~46px, thin dark bezel `#1A1712`), centered, large, with the
> bottom of the phone running off the bottom edge of the canvas. One soft drop
> shadow under the phone. Nothing else.
> Fonts: headline = Chilanka (or a soft rounded Malayalam display face),
> subline = Manjari (or a clean humanist sans). Keep Malayalam text exact —
> do not alter glyphs.

### Per-frame text

**1 — Observation** (use `1_today_paper.png`, paper background)
- Kicker: `ചങ്ങായി`
- Headline: `ദിവസവും ഒരു ചെറിയ കാഴ്ച`
- Subline: `One small observation, every morning.`

**2 — Stones** (use `2_stones.png`, paper background)
- Kicker: `കല്ലുകൾ`
- Headline: `ഇഷ്ടപ്പെട്ടത് സൂക്ഷിച്ചുവെക്കൂ`
- Subline: `Keep the ones that stay with you.`

**3 — Notes** (use `4_notes_empty.png`, **sage-green** background: top `#EDEFE4` → bottom `#D7DCC9`)
- Kicker: `കുറിപ്പുകൾ`
- Headline: `നിന്റെ വാക്കുകളിൽ`
- Subline: `Your own thoughts, in your own words.`

**4 — Themes** (use `3_themes.png`, paper background)
- Kicker: `ഞാൻ`
- Headline: `നിനക്കിഷ്ടമുള്ള പോലെ`
- Subline: `Paper, day, or night.`

**5 — Privacy** (use `5_today_night.png`, **dark** background: warm near-black
`#211D17`, headline cream `#F4EEE2`, subline `#C8BFAE`, kicker clay `#C07A4B`)
- Kicker: `സ്വകാര്യം`
- Headline: `ഒന്നും പുറത്തേക്കു പോകുന്നില്ല`
- Subline: `Fully private. Always offline.`

> Tip for ChatGPT image tools: Malayalam glyphs are often rendered incorrectly by
> AI image generators. The HTML recipe below is more reliable because it uses the
> real Manjari/Chilanka font files. Prefer it for the final assets; use the prompts
> above only for ideation or for an editor that lets you type real text.

---

## (B) Exact HTML recipe (what produced these files)

Self-contained: warm gradient, clay dot, Chilanka headline, Manjari subline, dark
device frame with the screenshot peeking past the bottom edge. Render at a
1080×1920 viewport and screenshot full-page.

Backgrounds are switched by a body class:
- `.paper` → cream→sand radial
- `.leaf`  → sage radial (frame 3)
- `.night` → warm near-black radial (frame 5), with light headline/subline

Fonts: `Manjari-Regular.ttf`, `Manjari-Bold.ttf`, `Chilanka-Regular.ttf`
(the same files shipped in the app, in `assets/fonts/`).

Headline font 88px / Chilanka, subline 36px / Manjari, kicker 26px uppercase
clay with 0.32em letter-spacing. Device width 560px, radius 62px outer / 46px
screen, `margin-bottom:-90px` so it bleeds off the canvas bottom.

The full template is checked in at generation time under `/tmp/psframes/frame.html`.
If you need it restored into the repo, ask and I'll drop `frame.html` + the
generator script into this folder.
