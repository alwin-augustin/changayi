# Changayi Share Card System — Precision Implementation Plan

> **Goal:** Replace today's dynamic-height share slip with six curated, user-selectable typographic compositions on fixed canvases (4:5 and 9:16), so a shared Changayi observation reads as *a small handwritten page that escaped the app* — never as a quote template.
>
> **Supersedes** the share-card portion of the previous revision of this document (old Phases 4–8). The composition-engine work (old Phases 1–3) is **shipped** and stays untouched.

---

## Status: What Already Exists (do not rebuild)

| Shipped | Where |
|---|---|
| Per-observation `presentation` metadata, DB v3 migration, sync | `lib/models/presentation.dart`, `lib/data/*` |
| 12-family home composition engine + resolver + marks | `lib/composition/*` |
| Home renderer integration | `lib/screens/today_screen.dart`, `lib/composition/home_renderer.dart` |
| Overlay capture → PNG → native share pipeline, copy-text action | `lib/utils/share_utils.dart` |
| Chilanka font asset, logo masters (`green`/`charcoal`) | `assets/fonts/`, `assets/logo/`, `lib/components/core/changayi_logo.dart` |

The **home screen keeps using presentation metadata / families / marks exactly as-is.** Share cards stop consuming `presentation`; style choice belongs to the user.

## Approved Decisions

1. This file replaces the old plan entirely.
2. Footer is **logo only** (no "changayi" wordmark), bottom-right, small.
3. User picks the canvas format: **4:5 (1080×1350)** or **9:16 (1080×1920)**; both live from day one, layout recomputed per format (never scaled).
4. Surfaces are an **explicit light/dark paper toggle**; any surface combines with any style. Dark paper defaults on when the app theme is dark, but remains switchable.

---

## 1. Non-Negotiables

- The observation is the hero. No illustrations, icons, decorative marks, borders, badges, gradients, CTA, hashtags, date, category label, quotation marks.
- Malayalam line breaks are editorial data: `\n` breaks stay breaks; `\n\n` pauses stay pauses. Never reflow into paragraphs, never collapse blank lines (today's card does this — fix it here).
- Real Chilanka renders all Malayalam via Flutter text layout. No image-generated text.
- Deterministic output: same (observation, style, format, surface) → identical pixels. Seeded grain only (`seed = observation.id.hashCode`); no randomness elsewhere.
- Local only: Canvas → PNG → native share sheet. Offline. Generation target < 2 s.
- Logo: real asset via `ChangayiLogo`, small (~40–48 px at 1080 scale), bottom-right inside footer safe area, approved variant per surface (`green` light / `light` dark). Never stretched, shadowed, or re-tinted beyond approved variants.

## 2. Architecture — new `lib/share_card/` module

```
lib/share_card/
├── domain/
│   ├── share_card_style.dart      enum {shantham, thaal, kurippu, idavela, ozhukku, ormma}
│   ├── share_card_format.dart     portrait4x5 / story9x16 + dimensions + normalized→px mapping
│   └── share_card_spec.dart       immutable composition spec
├── styles/
│   └── shantham_style.dart … ormma_style.dart   (6 const specs over one base)
├── rendering/
│   ├── text_fitter.dart           pure fitting algorithm (TextPainter, Chilanka)
│   ├── observation_layout.dart    editorial-line model (line vs pause groups) + group placement
│   ├── paper_painter.dart         flat tone + ultra-subtle seeded grain, full bleed
│   └── share_card_view.dart       deterministic widget replacing ShareCard
└── share_style_picker.dart        preview grid embedded in the share sheet
```

Adapt to repo conventions during implementation rather than treating these exact paths as law.

### Palette mapping (verified against `lib/theme/tokens.dart`)

Spec hexes are already app tokens:

```text
#F8F4ED = AppColors.paper100   #FBFAF7 ≈ AppColors.paper50   #E7E0D1 ≈ AppColors.paper300
#211D17 = AppColors.ink900     #6E665A = AppColors.ink500
Dark paper #1A1712 (new const) with dark ink #F8F4ED
```

One background + one ink per card. Per-style tone assignments are tuned optically — subtle variation between styles, never six different themes.

## 3. Domain Model

```dart
enum ShareCardStyle { shantham, thaal, kurippu, idavela, ozhukku, ormma }

enum ShareCardFormat {
  portrait4x5(1080, 1350),
  story9x16(1080, 1920);
}

class ShareCardSpec {
  final Color paper;
  final Color ink;
  final double hMargin;          // normalized fraction of width
  final double topMargin;        // normalized fraction of height
  final double footerSafeArea;   // normalized; logo never enters text zone
  final TextAlign alignment;
  final double verticalPosition; // optical placement of the content block
  final double greetingGapScale; // gap after "ചങ്ങായി," relative to line height
  final double pauseGap;         // extra space at \n\n boundaries
  final double minGroupGap, maxGroupGap; // fitting's adjustable range
  final FontSizeRange sizes;     // per short / medium / long content
  final double lineHeightMin, lineHeightMax;
  final OffsetFn? groupOffset;   // subtle per-group x/y offsets (kurippu, ozhukku)
}

`FontSizeRange` starting values (1080-wide canvas, per spec §21 — validate optically):

```text
short  (≤ ~2 groups): 68–82 px
medium:               58–72 px
long:                 48–62 px
line-height range:    1.35–1.60
```

## 4. Text Fitting Algorithm (`text_fitter.dart`, pure Dart, unit-tested)

Inputs: canvas size, spec, observation content. Output: `{fontSize, lineHeight, groupOffsets, contentBounds}`.

1. Parse content into **editorial groups**: `\n` = line break inside a group; `\n\n` = pause boundary between groups. Groups are atomic layout units (also the unit for ozhukku/kurippu offsets). Preserve every break exactly; trim nothing except trailing whitespace per line.
2. Classify content length → start at spec's preferred size for that class.
3. Measure all groups with `TextPainter` (Chilanka, candidate size, column width = width − 2·hMargin·W). If total height + gaps overflow the content zone:
   1. First compress inter-group gaps toward `minGroupGap` (adjust composition before shrinking type).
   2. Then step font size down by 2 px and remeasure.
   3. Stop at the spec minimum. Never below it, never below `lineHeightMin`, never into margins or footer safe area.
4. Guarantee footer clearance: content zone height = H − topMargin − footerSafeArea before any measurement happens.
5. Deterministic: no random values anywhere in the pipeline.
6. Empty/whitespace-only content still yields a valid card (render the greeting line only; log a warning in debug).

## 5. Renderer Contract

```dart
class ShareCardView extends StatelessWidget {
  final Observation observation;
  final ShareCardStyle style;
  final ShareCardFormat format; // layout recomputed, never scaled
  final bool darkPaper;
}
```

- Full-bleed flat paper via `CustomPaint` (`paper_painter.dart`): tone fill + grain at ~the current alpha levels (≤0.03) so it reads as *paper*, not a texture effect. No rounded corners, no drop shadow, no −0.5° tilt — those die with `_PaperSlipPainter`.
- Greeting "ചങ്ങായി," is the content's first line (verify all `assets/content.json` entries carry it; renderer adds nothing if absent). Same font/size family as the observation — part of the note's voice, not a heading.
- Footer: `ChangayiLogo` alone, bottom-right, anchored inside footerSafeArea on all six styles.
- The same widget renders previews (scaled via `FittedBox`) and the exported image — what you preview is what you share.

## 6. Six Style Compositions (one base system)

| Style | Paper (light) | Alignment | Content block | Character |
|---|---|---|---|---|
| താൾ `thaal` | paper100 | left editorial | greeting → gap → observation → large breath → footer | canonical, built first |
| ശാന്തം `shantham` | paper50 | gently offset / centered | ≤40% of vertical space, largest margins | quiet, sparse |
| കുറിപ്പ് `kurippu` | paper300-ish | left, intimate margins | subtle deterministic vertical-rhythm drift per group | personal note |
| ഇടവേള `idavela` | paper50 | visually isolated | 20–35% of canvas; emptiness is intentional — do not fill | pause |
| ഒഴുക്ക് `ozhukku` | paper100 | asymmetric left | small per-group x-offsets creating downward flow; groups atomic | movement |
| ഓർമ്മ `ormma` | warmest (~paper300) | left editorial | softer ink contrast, slower rhythm | remembered page |

All six share typography, paper system, footer position, and fitting rules — they differ only through spec values. Dark surface overrides: paper #1A1712, ink #F8F4ED, logo variant `light`.

## 7. Share Sheet UI Rewrite (`lib/components/patterns/share_sheet.dart`)

Keep: paper-sheet chrome, close button, hint line, copy-text + share actions, `showPaperSheet` Lift verb, analytics events (extend with `style`/`format`/`surface` params).

Replace:

- `ShareMood` row → three compact controls in the existing restrained idiom (`_MoodChoice`-style ink-fill selection):
  1. **Format toggle** — 4:5 / 9:16
  2. **Surface toggle** — light / dark paper
  3. **Style picker** — six live previews of *today's actual observation* rendered by `ShareCardView` in a `FittedBox`, labeled with exact Malayalam names from l10n.
- Selected state: hairline outline / ink fill only — no bright borders or big checkmarks; `Semantics(selected:)` plus accessible labels per control.
- No free-form editing (font, size, color, margins) — six curated moods, Changayi handles design.
- Export path unchanged: `ShareUtils.shareBuiltWidget(context, RepaintBoundary(ShareCardView(...)))` → PNG → temp file → native sheet; card is laid out in output pixels so `pixelRatio: 1.0` captures exactly.

## 8. l10n

In `lib/l10n/app_ml.arb`: remove `shareMoodPaper` / `shareMoodCharcoal`; add six style names (ശാന്തം താൾ കുറിപ്പ് ഇടവേള ഒഴുക്ക് ഓർമ്മ), format labels, surface labels, and accessibility descriptions. English identifiers stay internal (`shantham`…`ormma`) — never shown as primary UI text.

## 9. Tests & QA

Extend `test/components/share_card_render_test.dart` (font loading + env-var PNG writer already exist):

- All 12 combos (6 styles × 2 formats) × both surfaces render at exact pixel dimensions.
- Determinism: two captures of the same input byte-compare equal.
- Edge cases: empty content, ~200-char single Malayalam word (wrap respected), punctuation/chillu-heavy lines, content missing greeting prefix.
- Footer clearance: assert no text pixels enter footerSafeArea (bounds check from fitter output).

New `test/share_card/text_fitter_test.dart`: break/pause preservation, min-size floor, gap-compression-before-shrink order, determinism.

Picker widget test: six labels render, selection state + semantics toggle correctly.

Visual QA matrix (manual, before release): 30+ observations spanning all categories and length classes × 6 styles × 2 formats, checked against the spec's §49 checklist (typography / composition / branding / philosophy / material). Commit golden PNGs for the 12 style×format combos into a `goldens/` directory for future regression diffs. Measure generation time on a profile build (<2 s budget).

## 10. Cleanup (after new system passes QA)

Delete from share path:

- `ShareMood` enum + `_SharePalette` mood switch (replaced by spec-driven palette)
- `_PaperSlipPainter`, shadow/tilt/rounded-corner code, `_Footer` wordmark block
- `CompositionAccentWidget` usage + dynamic-height math in `share_card.dart`
- Old `outputWidth`-only sizing constants superseded by format dims

Keep untouched: marks library, composition engine, resolver, home renderer, presentation metadata stack (home-only consumers now).

## 11. Phases (execution order)

1. **Foundation:** module skeleton, formats, base spec system, paper painter, editorial-line model + text fitter, logo footer, both canvases.
2. **താൾ canonical:** tune type scale, line-height (1.35–1.60), margins, greeting gap optically against 30+ observations. Do not start other styles until it feels like *the* Changayi page.
3. **Remaining five styles** derived from the base spec, each visually differentiated but unmistakably same-family.
4. **Picker UI + l10n + accessibility.**
5. **Sharing polish:** PNG lifecycle (mostly exists), error handling, perf measurement.
6. **QA:** full matrix, goldens committed, final side-by-side test — same observation in all six styles must read as one product with six personalities; observation first, logo last.

## Boundaries

| In scope | Out of scope |
|---|---|
| Six user-selectable share-card styles on fixed canvases | Home-screen composition changes |
| Editorial line-break preservation incl. pause gaps | Rewriting any observation content |
| Deterministic renderer + golden references | Random variation, seeded jitter on glyphs |
| Light/dark paper surfaces, real logo footer | Wordmark, hashtags, dates, CTA on cards |
| Format + surface toggles in picker | Free-form card editing |
| Local Canvas→PNG→Share Sheet (offline) | Any backend, remote rendering, AI image generation |
