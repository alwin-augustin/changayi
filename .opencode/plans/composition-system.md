# Changayi Dynamic Observation Composition & Share Card

## Implementation Plan

> **Goal:** Replace the current static observation/share-card presentation with a deterministic, content-aware composition system. The observation remains the visual product. Typography, whitespace, line rhythm, and a very small vocabulary of hand-drawn marks create the variation.

---

## Architecture

Three clean layers with no cross-contamination:

```
CONTENT LAYER
  Observation + PresentationMetadata
  (family, density, scale, alignment, position, lineSpacing, accent, variation)

COMPOSITION ENGINE (pure Dart, no Flutter widgets)
  resolvePresentation()
  → measures real Malayalam text with TextPainter
  → picks optimal font size for available space
  → applies variation deterministically
  → returns ResolvedComposition

RENDERERS
  Home:    CompositionRenderer widget (replaces FittedBox+ConstrainedBox)
  Share:   ShareCard widget (1080px wide, intrinsic height)
  Preview: same ShareCard in a FittedBox
```

The content says: `{ "family": "quiet", "density": "low", "scale": "large", ... }`
The renderer decides: fontSize, lineHeight, margins, offsets — not stored in content, never per-pixel coordinates.

---

## Phase 1 — Data Layer (no UI changes)

### 1.1 Add `presentation` column to SQLite

**File: `lib/data/tables.dart`**

Add a nullable TEXT column:

```dart
TextColumn get presentation => text().nullable()();
```

Run `dart run build_runner build --delete-conflicting-outputs` to regenerate `database.g.dart`. The Drift codegen will produce:
- `ObservationRow` with a nullable `presentation` field
- `ObservationsCompanion` with a `Value<String?>` for `presentation`

### 1.2 Create `PresentationMetadata` model

**File: `lib/models/presentation.dart`** (new)

A plain Dart class with `fromJson` / `toJson` and full validation:

```dart
class PresentationMetadata {
  final int version;
  final String family;        // 1 of 12
  final String density;       // low | medium | high
  final String scale;         // small | medium | large
  final String alignment;     // left | centerLeft | center
  final String position;      // upper | center | lower | inset
  final String lineSpacing;   // tight | normal | loose | veryLoose
  final String accent;        // none | rule | shortMark | dot | terracottaWord
  final int variation;        // 0–3

  const PresentationMetadata({...});

  factory PresentationMetadata.fromJson(Map<String, dynamic>? json) {
    // Field-by-field validation with safe defaults for any invalid/missing value.
    // Returns fallback if json is null or completely malformed.
  }

  Map<String, dynamic> toJson();

  static const fallback = PresentationMetadata(
    version: 1,
    family: 'balanced', density: 'medium', scale: 'medium',
    alignment: 'left', position: 'center',
    lineSpacing: 'normal', accent: 'none', variation: 0,
  );
}
```

Validation must handle: missing keys, unknown enum values, wrong types, null. Never crash.

### 1.3 Update `Observation` model

**File: `lib/models/observation.dart`**

Add optional field:

```dart
final PresentationMetadata? presentation;
```

Update `fromRow()`:
```dart
factory Observation.fromRow(ObservationRow row) {
  // ... existing tag parsing ...
  final presentation = row.presentation != null
      ? PresentationMetadata.fromJson(jsonDecode(row.presentation!))
      : null;
  return Observation(..., presentation: presentation);
}
```

### 1.4 Update database + migration to v3

**File: `lib/data/database.dart`**

Bump `schemaVersion` from `2` → `3`.

```dart
onUpgrade: (m, from, to) async {
  if (from < 2) { await _importObservationsFromAssets(); }
  if (from < 3) {
    await m.addColumn(observations, observations.presentation);
    await _backfillPresentationFromAssets();
  }
}
```

**`_importObservationsFromAssets()`** — reads `presentation` from JSON, passes to:

```dart
b.insert(observations, ObservationsCompanion.insert(
  id: date,
  // ... existing fields ...
  presentation: Value(presentationJson),  // nullable
), mode: InsertMode.insertOrIgnore);
```

**`_backfillPresentationFromAssets()`** — reads current `assets/content.json`, for each entry does:

```dart
await (update(observations)..where((t) => t.id.equals(date))
    .write(ObservationsCompanion(presentation: Value(presentationJson))));
```

This ensures existing rows get their presentation data on upgrade without rewriting the observation content.

### 1.5 Update remote content sync

**File: `lib/data/content_sync.dart`**

In `_parse()`:
- Accept optional `presentation` key in each JSON entry
- Convert to JSON string: `presentation != null ? jsonEncode(presentation) : null`
- Pass as `Value(presentationJson)` in `ObservationsCompanion.insert()`

### 1.6 Update `ObservationDao.upsertAll`

**File: `lib/data/daos/observation_dao.dart`**

Add `presentation` to the `DoUpdate` clause:

```dart
onConflict: DoUpdate((_) => ObservationsCompanion(
  publishDate: row.publishDate,
  content: row.content,
  category: row.category,
  tags: row.tags,
  presentation: row.presentation,   // NEW
  updatedAt: row.updatedAt,
)),
```

---

## Phase 2 — Composition Engine (pure Dart)

### 2.1 Vocabulary enums

**File: `lib/composition/vocabulary.dart`** (new)

```dart
enum CompositionFamily {
  quiet, balanced, dense, open, split, pause,
  offset, margin, stacked, rule, quietAccent, longRead,
}
enum CompositionDensity { low, medium, high }
enum CompositionScale { small, medium, large }
enum CompositionAlignment { left, centerLeft, center }
enum CompositionPosition { upper, center, lower, inset }
enum CompositionLineSpacing { tight, normal, loose, veryLoose }
enum CompositionAccent { none, rule, shortMark, dot, terracottaWord }
```

### 2.2 ResolvedComposition model

**File: `lib/composition/resolved.dart`** (new)

```dart
enum RendererType { home, share }

class ResolvedComposition {
  final CompositionFamily family;
  final double fontSize;
  final double lineHeight;
  final double maxWidth;
  final TextAlign alignment;
  final EdgeInsets margins;
  final double verticalPosition;   // 0.0=top to 1.0=bottom
  final CompositionAccent accent;
  final int accentVariation;
  final double paragraphSpacing;
}
```

### 2.3 Family template functions

**File: `lib/composition/families.dart`** (new)

12 const-style functions, each mapping metadata + variation → `ResolvedComposition`:

| Family | Text size | Position | Line spacing | Accent | Whitespace |
|---|---|---|---|---|---|
| `quiet` | large | upper-left | very loose | rule | generous |
| `balanced` | medium | center | normal | none | comfortable |
| `dense` | smaller | center | tight | none | reduced |
| `open` | medium | center | loose | dot | very large empty |
| `split` | medium | center | normal | none | large pause between paras |
| `pause` | medium | upper | very loose | none | huge whitespace |
| `offset` | medium | center-left inset | normal | none | asymmetrical |
| `margin` | medium | left-biased | normal | rule | large opposing whitespace |
| `stacked` | medium | center | normal | none | strong line rhythm |
| `rule` | medium | center | normal | shortRule | comfortable |
| `quietAccent` | large | upper-left | loose | terracottaDot | generous |
| `longRead` | scale* | center | tight/normal | none | minimal, text-focused |

*Scale for `longRead`: starts at `medium` but adjusts down via the resolver if text is very long.

`variation` (0–3) adjusts within each family: vertical position nudged ±8px, horizontal inset ±4px, accent mark variant selected, paragraph spacing ±2px.

### 2.4 Composition resolver

**File: `lib/composition/resolver.dart`** (new)

```dart
ResolvedComposition resolvePresentation({
  required String malayalamText,
  required PresentationMetadata meta,
  required double availableWidth,
  required double availableHeight,
  required RendererType rendererType,
});
```

**Text measurement algorithm** — this is how we solve the clipping problem:

```
1. Start with fontSize suggested by family + scale mapping
2. Create a base ResolvedComposition from the family template
3. Measure real text with TextPainter:
     TextPainter(
       text: TextSpan(text: malayalamText, style: TextStyle(
         fontFamily: 'Chilanka',
         fontSize: composed.fontSize,
         height: composed.lineHeight,
       )),
       textDirection: TextDirection.ltr,
       maxLines: null,   // measure all
     )..layout(maxWidth: composed.maxWidth)
4. If measured height <= availableHeight → use this composition
5. If measured height > availableHeight:
     - Step down fontSize by 2px
     - Remeasure
     - Repeat until text fits or minimum is reached
   Minimum font size:
     - Home renderer: 18px  (with tighter line height)
     - Share renderer: 24px (canvas grows; no clipping concern in practice)
6. If minimum still doesn't fit (Home only):
     - Return composition with minimum size + overflowAllowed flag
     - Home renderer wraps in scrollable area
7. For Share renderer: height is always content-driven → measured height + padding = canvas height
```

### 2.5 Design tokens for composition

These map the abstract vocabulary to concrete values:

```dart
// Font size by family + scale
static double fontSizeFor(CompositionFamily f, CompositionScale s) => switch (s) {
  CompositionScale.small  => familyBaseSize(f) - 6,
  CompositionScale.medium => familyBaseSize(f),
  CompositionScale.large  => familyBaseSize(f) + 6,
};

// Line height by spacing
static double lineHeightFor(CompositionLineSpacing s) => switch (s) {
  CompositionLineSpacing.tight      => 1.4,
  CompositionLineSpacing.normal     => 1.55,
  CompositionLineSpacing.loose      => 1.75,
  CompositionLineSpacing.veryLoose  => 2.0,
};
```

### 2.6 Unit tests

**File: `test/composition/resolver_test.dart`** (new)

Coverage:
- Each family resolves to non-null, valid `ResolvedComposition`
- Determinism: same (text, meta, availableSize) returns identical result
- Fallback: `null` metadata → `balanced` family, all defaults
- Fallback: unknown enum value → fallback specific field only
- Text measurement: "ച" (1 char) → large font
- Text measurement: long 200-char Malayalam → smaller font
- Text measurement: single very long unbroken Malayalam word (30+ chars) → maxWidth respected, wraps correctly
- Edge case: empty text → still returns valid composition (no crash)
- Variation: 0/1/2/3 produce distinct but similar results
- Share renderer: availableHeight is always sufficient (canvas grows)

---

## Phase 3 — Home Screen Integration

### 3.1 Build `CompositionRenderer` widget

**File: `lib/composition/home_renderer.dart`** (new)

```dart
class CompositionRenderer extends StatefulWidget {
  final Observation observation;
  final Object seed;
  final VoidCallback onComplete;

  const CompositionRenderer({...});
  @override
  State<CompositionRenderer> createState() => _CompositionRendererState();
}
```

Internal `build()`:

```dart
@override
Widget build(BuildContext context) {
  final theme = Theme.of(context).app;
  final size = MediaQuery.sizeOf(context);
  final isTablet = size.width >= 600;

  // Calculate available space
  final headerHeight = /* wordmark + underline + spacing ≈ 70 phone / 100 tablet */;
  final footerHeight = /* silence(72) + actionBar(48) + padding(28) ≈ 148 */;
  final safeInsets = MediaQuery.paddingOf(context);
  final availableHeight = size.height - headerHeight - footerHeight
      - safeInsets.top - safeInsets.bottom;
  final availableWidth = (isTablet ? 720.0 : AppPrinciples.readingMeasure)
      - AppSpacing.gutter * 2;

  // Resolve
  final meta = observation.presentation ?? PresentationMetadata.fallback;
  final resolved = resolvePresentation(
    malayalamText: observation.content,
    meta: meta,
    availableWidth: availableWidth,
    availableHeight: availableHeight,
    rendererType: RendererType.home,
  );

  // Render
  return Align(
    alignment: Alignment.centerLeft,
    child: Padding(
      padding: resolved.margins + EdgeInsets.only(
        top: resolved.verticalPosition * availableHeight * 0.3,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: resolved.maxWidth),
        child: TypewriterHandwrittenText(
          text: observation.content,
          seed: observation.date,
          onComplete: onComplete,
          style: AppTypography.hand(
            fontSize: resolved.fontSize,
            height: resolved.lineHeight,
          ).copyWith(color: theme.text),
          textAlign: resolved.alignment,
        ),
      ),
    ),
  );
}
```

### 3.2 Modify `TodayScreen`

**File: `lib/screens/today_screen.dart`**

Replace lines 150–189 (the `Expanded` observation block) with:

```dart
Expanded(
  child: CompositionRenderer(
    observation: observation,
    seed: observation.date,
    onComplete: () {
      if (!_readingDone.value) _readingDone.value = true;
    },
  ),
),
```

**Removed code:**
- `FittedBox(BoxFit.scaleDown)` — uniform scaling made long text tiny
- `ConstrainedBox(minHeight: 25%vh, maxHeight: 35%vh)` — hard clamp caused clipping
- `ConstrainedBox(maxWidth: 560/720)` — now handled by composition engine
- `AppTypography.hand(fontSize: 32/38, height: 1.55)` — now from composition

**Kept unchanged:**
- Header (wordmark + HandUnderline)
- Silence gap (72dp)
- ActionBar with fade-in animation
- Bookmark + Share logic
- Analytics tracking
- Tablet layout detection

---

## Phase 4 — Share Card Renderer

### 4.1 Design decisions

| Decision | Value |
|---|---|
| Canvas width | **1080 px** (portrait, WhatsApp-optimized) |
| Canvas height | **Dynamic** — measured content height + padding + footer |
| Date on card | **No** — preserve current design (observations are timeless) |
| Terracotta word accent | **Skipped** for MVP — enum value exists but never assigned |
| Card structure | Paper slip with grain + drop shadow + 0.5° tilt (existing) |
| Footer | Cairn icon + "changayi" wordmark, centered (existing) |
| Paper treatment | Existing `_PaperSlipPainter` + `_GrainPainter`, reused |

### 4.2 Rewrite `ShareCard`

**File: `lib/components/patterns/share_card.dart`** (major rewrite)

```dart
class ShareCard extends StatelessWidget {
  final Observation observation;    // was: String text
  final Object seed;
  final ShareMood mood;

  static const double outputWidth = 1080.0;
  // Height is intrinsic — determined during layout from composition + content

  // Share-optimized available space
  static const double _contentWidth = 800.0;    // 1080 - 2 × 140 margins
  static const double _hPadding = 140.0;
  static const double _vPadding = 120.0;
  static const double _minCanvasHeight = 900.0;

  const ShareCard({...});
}
```

Internal `build()`:

```dart
@override
Widget build(BuildContext context) {
  final palette = _SharePalette.of(mood);
  final meta = observation.presentation ?? PresentationMetadata.fallback;
  final resolved = resolvePresentation(
    malayalamText: observation.content,
    meta: meta,
    availableWidth: _contentWidth,
    availableHeight: double.infinity,  // share card grows to fit
    rendererType: RendererType.share,
  );

  // Measure text at resolved font size using TextPainter
  final lines = observation.content.split('\n')
      .where((l) => l.trim().isNotEmpty)
      .toList();
  final textPainter = /* TextPainter with resolved fontSize + lineHeight */;
  final textHeight = textPainter.height;
  final canvasHeight = max(_minCanvasHeight,
      textHeight + 2 * _vPadding + _footerHeight);

  return Material(
    type: MaterialType.transparency,
    child: Padding(
      padding: const EdgeInsets.all(56),
      child: Transform.rotate(angle: -0.5 * pi / 180),
      child: SizedBox(
        width: outputWidth,
        child: CustomPaint(
          painter: _PaperSlipPainter(...),
          child: SizedBox(
            height: canvasHeight,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: _hPadding, vertical: _vPadding,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: resolved.alignment.toCrossAxisAlignment(),
                children: [
                  ...lines.map((line) => Text(line, style: TextStyle(
                    fontFamily: AppTypography.fontHand,
                    fontSize: resolved.fontSize,
                    height: resolved.lineHeight,
                    color: palette.ink,
                  ))),
                  if (resolved.accent != CompositionAccent.none)
                    _accentWidget(resolved, palette),
                  _Footer(palette: palette),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
```

### 4.3 Hand-drawn mark library

**File: `lib/composition/marks.dart`** (new)

```dart
/// Small vocabulary of hand-drawn editorial marks.
/// Each has subtle deterministic variants seeded by the variation integer.
class CompositionMarks {
  /// A short pencil rule with hand wobble. 3 variants (0-2).
  static CustomPainter shortRule(int variation, Color color);

  /// A longer rule for wider compositions. 3 variants.
  static CustomPainter longRule(int variation, Color color);

  /// A single small ink dot.
  static CustomPainter inkDot(Color color);

  /// A tiny abstract ink mark. 3 variants.
  static CustomPainter smallInkMark(int variation, Color color);

  /// A very small terracotta-toned mark (for quietAccent family).
  /// 3 variants. Uses clay500.
  static CustomPainter tinyTerracottaMark(int variation);
}
```

Each `CustomPainter` uses `Random(variation)` for seeded wobble. Reuses the existing `HandWobble` pattern from `hand_underline.dart`. Variations are extremely subtle — a 2-3px drift in a few control points.

### 4.4 Update share flow

**File: `lib/components/patterns/share_sheet.dart`**

Change `showShareSheet()` signature from:

```dart
// OLD
Future<void> showShareSheet({
  required String text,
  required Object seed,
  ...
})
```

To:

```dart
// NEW
Future<void> showShareSheet({
  required Observation observation,
  required Object seed,
  ...
})
```

Update internal calls:
- `ShareCard(text: ..., seed: ...)` → `ShareCard(observation: ..., seed: ...)`

Update the caller in `today_screen.dart`:

```dart
// OLD:
showShareSheet(context: context, text: observation.content, seed: observation.date, ...)

// NEW:
showShareSheet(context: context, observation: observation, seed: observation.date, ...)
```

### 4.5 Extend share card tests

**File: `test/components/share_card_render_test.dart`**

Add test groups:

```dart
group('composition families', () {
  for (final family in CompositionFamily.values) {
    testWidgets('$family renders without clipping', (tester) async {
      final img = await capture(tester, observationWithPresentation(family));
      expect(img.width, equals(1080));
      // Verify no text overflow
    });
  }
});

group('dynamic height', () {
  testWidgets('short observation produces near-square card', ...);
  testWidgets('long observation produces tall portrait card', ...);
});

group('deterministic output', () {
  testWidgets('same input produces identical pixels', ...);
});

group('fallback', () {
  testWidgets('null presentation renders balanced family', ...);
});
```

---

## Phase 5 — AI Classification & Content Migration

### 5.1 Pilot: 20 representative observations

Select observations covering:
- 1-line (e.g., `"date": "2026-07-20"` — single sentence)
- 2-line with `\n\n` pauses (e.g., `"date": "2026-07-26"`)
- Multi-paragraph (e.g., `"date": "2026-07-19"` — 4 lines)
- Long single sentence (e.g., `"date": "2026-07-22"` — 30+ words)
- Short 3-word observations
- Each category: notice, perspective, relief
- Observations with long Malayalam words (compound characters)
- Punctuation-heavy (chandrakkala, chillu combinations)

For each, classify using the approved vocabulary. The prompt is:

> Given this Changayi observation and the approved composition vocabulary, choose the most appropriate presentation metadata. Do not rewrite, summarize, interpret, or decorate the observation. Return only valid JSON.

```json
{
  "family": "<one of 12>",
  "density": "low|medium|high",
  "scale": "small|medium|large",
  "alignment": "left|centerLeft|center",
  "position": "upper|center|lower|inset",
  "lineSpacing": "tight|normal|loose|veryLoose",
  "accent": "none|rule|shortMark|dot|terracottaWord",
  "variation": 0-3
}
```

After classifying the 20: render Home + Share for each. Review visually. Tune family template constants (`fontSizeFor`, margins, spacing) based on what looks right.

### 5.2 Full 365 migration

Process in batches of 30 (12 batches for 365 entries):
1. Read 30 observation entries
2. Classify each with AI
3. Validate all returned JSON (field existence, enum membership, types)
4. Append `presentation` field to each entry
5. Write batch back, continue to next

Generate final `assets/content.json` with all 365 entries having `presentation`.

Validation report:
```
total: 365
valid with presentation: 365
fallback applied: 0
unknown enums replaced: 0
missing/invalid JSON: 0
```

Diff original vs new `content.json`: confirm only `presentation` field was added, no observation text changed.

### 5.3 Persist to database

For bundled content: the new `assets/content.json` ships with the app. On fresh install → `_importObservationsFromAssets()` includes presentation. On upgrade from v2 → `_backfillPresentationFromAssets()` updates existing rows.

For remotely synced content: the hosted `content.json` at `changayiapp.web.app` will include `presentation` fields. `ContentSyncService._parse()` already handles them (Phase 1.5).

---

## Phase 6 — Database Migration Execution

### 6.1 Code changes

Already detailed in Phase 1.4. Summary:
- `schemaVersion` bump: 2 → 3
- `onUpgrade`: add column + backfill from assets
- `_importObservationsFromAssets`: include `presentation` Value
- `_backfillPresentationFromAssets`: new method

### 6.2 Generated code

Run: `dart run build_runner build --delete-conflicting-outputs`

This regenerates `database.g.dart` with:
- `ObservationRow.presentation` (nullable String)
- `ObservationsCompanion.presentation` (Value<String?>)

### 6.3 Test migration

Extend `test/data/database_test.dart`:

```dart
test('v2 to v3 adds presentation column', () async {
  // Create v2 DB without presentation
  // Upgrade to v3
  // Verify column exists and existing observations have presentation populated
});

test('asset import includes presentation', () async {
  // Fresh install
  // Query observation with presentation
  // Verify PresentationMetadata parses correctly
});
```

---

## Phase 7 — Full QA

### 7.1 Automated checks

| Test | What it verifies |
|---|---|
| `presentation_test.dart` | `fromJson` accepts valid, rejects invalid, applies fallback |
| `resolver_test.dart` | Each family → valid composition, determinism, text measurement |
| `share_card_render_test.dart` | Each family renders at 1080×N, no clipping, deterministic |
| `widget_test.dart` | Home screen renders with composition renderer |
| `database_test.dart` | v2→v3 migration, asset import with presentation |
| `network_allowlist_test.dart` | No new network imports introduced |

### 7.2 Visual QA checklist

Render 30 observations across families side by side and verify:

- [ ] Observation remains the focal point in every composition
- [ ] Whitespace feels intentional, not random
- [ ] Variation is subtle — same family + different variation feels like the same "edition"
- [ ] No two observations look template-identical unless they're in the same family + variation
- [ ] No Malayalam text is clipped, truncated, or overflowed
- [ ] Long observations are readable (not shrunken to illegibility)
- [ ] Short observations have generous breathing room
- [ ] The result looks like "30 pages from the same small Malayalam book"
- [ ] It does NOT look like "30 Canva templates"
- [ ] The share card is worth keeping even without knowing the app

### 7.3 Accessibility

- [ ] Large text accessibility scaling (1.5×): text re-measures and fits or scrolls
- [ ] Screen reader reads observation content in correct order
- [ ] High contrast is maintained within existing theme tokens
- [ ] No text is clipped to preserve visual layout

### 7.4 Platform checks

- [ ] Android: share to WhatsApp, image renders correctly
- [ ] iOS: share to WhatsApp, image renders correctly
- [ ] Tablet: wider measure, composition adjusts to 720px max width
- [ ] Phone (small): 375px screen, composition handles narrow width
- [ ] Offline: sharing works without network

---

## Phase 8 — Cleanup

After the new renderer passes QA, remove dead code:

**`lib/screens/today_screen.dart`:**
- Remove old `FittedBox(BoxFit.scaleDown)` + `ConstrainedBox` statically-sized approach
- Remove hardcoded `fontSize: 32/38, height: 1.55`
- Remove `AppPrinciples.observationVhMin/Max` if no longer referenced (check before removing)

**`lib/components/patterns/share_card.dart`:**
- Remove old `_fittedObservationStyle()` method (the auto-shrink from 46→34)
- Remove old width constants: `_sheetWidth = 880`, `_margin = 56`, `_measure`, `_minReadingHeight`
- Remove old `ShareCard.text` property (replaced by `observation`)
- Keep `_PaperSlipPainter`, `_GrainPainter`, `_ScratchPainter`, `_SharePalette`, `_Footer` — they are reused

**`lib/components/patterns/share_sheet.dart`:**
- Update `showShareSheet()` constructor (already done in Phase 4.4)

**`lib/components/patterns/action_bar.dart`:**
- No changes needed (passes `observation.date` as seed, unchanged)

**`lib/theme/tokens.dart`:**
- `AppPrinciples.observationVhMin/Max` may become unused — remove if confirmed

---

## Files Summary

### New files (8)

| File | Purpose |
|---|---|
| `lib/models/presentation.dart` | `PresentationMetadata` class with `fromJson`/`toJson` + validation + fallback |
| `lib/composition/vocabulary.dart` | 6 enums defining the composition language |
| `lib/composition/resolved.dart` | `ResolvedComposition` data class + `RendererType` enum |
| `lib/composition/resolver.dart` | `resolvePresentation()` — text measurement + composition calculation |
| `lib/composition/families.dart` | 12 family template functions, each mapping metadata → `ResolvedComposition` |
| `lib/composition/marks.dart` | Hand-drawn mark widget library (rule, dot, terracotta mark) |
| `lib/composition/home_renderer.dart` | `CompositionRenderer` widget for Home screen |
| `test/composition/resolver_test.dart` | Unit tests for composition engine |

### Modified files (10)

| File | Change |
|---|---|
| `lib/data/tables.dart` | +`presentation` TEXT nullable column |
| `lib/data/database.dart` | Bump to `schemaVersion: 3`, v3 migration, `_backfillPresentationFromAssets()` |
| `lib/data/database.g.dart` | Regenerated by Drift build_runner |
| `lib/data/content_sync.dart` | Parse + pass `presentation` field |
| `lib/data/daos/observation_dao.dart` | Include `presentation` in upsert `DoUpdate` |
| `lib/models/observation.dart` | +`presentation` optional field |
| `lib/screens/today_screen.dart` | Replace static layout with `CompositionRenderer` |
| `lib/components/patterns/share_card.dart` | Major rewrite: 1080px, composition-driven, dynamic height |
| `lib/components/patterns/share_sheet.dart` | Pass `Observation` instead of raw `String text` |
| `assets/content.json` | +`presentation` on all 365 entries |
| `test/components/share_card_render_test.dart` | Extend with all 12 families, dynamic height, determinism |

---

## Implementation Order

```
Phase 1 (data layer)
    ↓
Phase 2 (composition engine)
    ↓
    ├── Phase 3 (Home integration)
    └── Phase 4 (Share card renderer)
    ↓
Phase 5 (AI classification + migration)
    ↓
Phase 6 (database migration execution)
    ↓
Phase 7 (full QA)
    ↓
Phase 8 (cleanup)
```

Phases 3 and 4 can run in parallel after Phase 2. Phase 5 (AI classification) can overlap with Phases 1-4 development — classifying observations doesn't depend on the engine being built. Phase 6 awaits Phase 5's output (updated content.json).

---

## Boundaries

| In scope | Out of scope |
|---|---|
| Presentation metadata on every observation | Rewriting observations |
| Deterministic composition engine (12 families) | AI-generated illustrations |
| Shared rendering model for Home + Share | Random layouts |
| Variant determinism (seed-based, not random) | User-selectable templates |
| 1080×dynamic share canvas | Per-pixel coordinate storage |
| Hand-drawn marks (rule, dot, ink) | Terracotta word accent (deferred) |
| Text measurement + anti-clipping | Date on share card |
| Golden/snapshot tests | Cloud/backend changes |
| Safe fallback for all invalid metadata | Separate share design system |
| Offline sharing | Redesigning the editorial pipeline |
