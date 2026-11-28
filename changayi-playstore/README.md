# Changayi — Play Store listing assets (production set)

Six phone screenshots, one feature graphic, and the raw evidence they are
built from. **Every composed asset contains real pixels from the real app** —
release build v1.3.1 running on a Pixel 9 emulator (Android 16), captured with
`adb exec-out screencap`. Nothing is mocked, generated, or redrawn.

## Contents

```
screenshots/   01-notice.png … 06-return.png   1080×1920 · 9:16 · PNG RGB (no alpha)
feature/       changayi-feature-graphic.png  1024×500 · PNG RGB (no alpha)
icon/          changayi-store-icon.png        512×512 · 32-bit PNG · Play listing icon
               (+ masked preview: what Play renders with its own 30% mask)
raw/           the actual emulator captures (ground truth, untouched UI)
share/         actual-generated-share-card.png  ← pulled from the app's own cache
               after invoking the real in-app share flow (style താൾ, 4:5, light)
metadata/      alt-text.md (Malayalam alt text) · asset-notes.md (QA + provenance)
tools/         compose.py · contact_sheet.py   ← deterministic re-render
contact-sheet.png                              ← one-page visual QA sheet
```

## The sequence

| # | frame | screen | says |
|---|-------|--------|------|
| — | feature graphic | wordmark + real Today glimpse | എല്ലാ ദിവസവും ഒരു ചെറിയ കുറിപ്പ്. |
| 01 | NOTICE | Today (2026-08-23) | ഇന്നത്തെ കുറിപ്പ്. |
| 02 | READ | reading sheet of a saved stone | നമുക്ക് അറിയാവുന്ന കാര്യങ്ങൾ തന്നെ. |
| 03 | KEEP | കല്ലുകൾ (3-day collection) | ഇഷ്ടപ്പെട്ടത് കല്ലുകളായി സൂക്ഷിക്കാം. |
| 04 | WRITE | കുറിപ്പുകൾ | മനസ്സിൽ വന്നത് കുറിച്ചുവയ്ക്കാം. |
| 05 | SHARE | share sheet + real generated card | ഇഷ്ടപ്പെട്ട വരി ഒരാൾക്ക് കൂടി അയക്കാം. |
| 06 | RETURN | Today, another morning (08-22) | നാളെ വീണ്ടും കാണാം |

Upload order = numeric order. Minimum 2 required; all six are within spec.

## Provenance & QA

- `metadata/asset-notes.md` documents, per asset: source screen, observation,
  capture device, resolutions, and Play validation.
- OCR (tesseract, `mal`) verified rendered Malayalam on every raw and every
  final; PIL/Chrome shaping cross-check agreed at 95.4% pixel profile.
- Palette stays inside project tokens: paper #F8F4ED family, ink #211D17,
  muted #6F675C, clay #A6633B, logo charcoal/green. Chilanka for every
  Malayalam word; no illustration anywhere; shadows are whisper-level.

## Regenerating

```bash
python3 tools/compose.py          # finals from raw/
python3 tools/contact_sheet.py    # contact sheet
```

Grain is seeded (`20260823`) so re-runs are byte-stable in layout.
