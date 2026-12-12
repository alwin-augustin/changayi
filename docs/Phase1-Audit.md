# Changayi — Phase 1 Audit

Date: 2026-12-12. Scope: repository, Flutter app, static website, content feed.
No code was changed in this phase.

---

## 1. Current architecture summary

The repository holds two products and one content feed.

| Part | Path | Size | What it is |
|---|---|---|---|
| Flutter app | `lib/` | 20,714 lines Dart | Android app + Wear OS + tablet/foldable layouts |
| Static website | `web/` | 12 files + 124 quote pages | No build step. Deployed on Vercel with Root Directory = `web` |
| Content feed | `assets/content.json`, `public/content.json`, `content_public/content.json` | 133,419 bytes each | 365 observations |
| Docs | `docs/` | 15 files + `Design system/` (8 files) | Product, editorial and design-system notes |
| Store assets | `changayi-playstore/`, `store_screenshots/` | PNG | Play Store screenshots and graphics |

**App architecture.** Flutter + drift (SQLite, `app.sqlite`) + repository + `AppStateController`.
Layers: `screens/` (4), `components/` (core, forms, motion, navigation, patterns),
`data/` (drift tables, DAOs, `ContentSyncService`), `composition/` (motif resolver),
`share_card/`, `time_index/`, `wrist/`, `theme/` (tokens, layout tokens), `l10n/` (Malayalam).
Firebase provides content sync (`https://changayiapp.web.app/content.json`) and anonymous
analytics. The app is not network-free, although the README says it is.

**Website architecture.** Plain HTML, one shared stylesheet, inline vanilla JS.

```
web/
  index.html            900 lines   landing page + inline app JS
  about.html            140 lines
  privacy.html          170 lines
  quote_template.html   130 lines   template for one observation page
  build_quotes.py       168 lines   generator (remote feed, or --from-existing)
  styles.css          1,424 lines   172 rule blocks, 4 surface themes, 3 breakpoints
  cairn-3d.js           341 lines   optional Three.js cairn, lazy loaded
  quotes/*.html           124 files  one page per date (stale, see §Date audit)
  sitemap.xml           638 lines   3 pages + 124 quote URLs
  robots.txt, site.webmanifest, vercel.json
  assets/  10 PNG (~1.5 MB), fonts/ 3 TTF + 2 OFL (~668 KB)
```

Deployment config: `cleanUrls: true`, no trailing slash, 1-year immutable font cache,
1-hour revalidate for assets, `X-Content-Type-Options` and `Referrer-Policy` headers.

**Build configuration.** `analysis_options.yaml` excludes `web/**`, so the website has no
static analysis. CI runs `flutter analyze`, `flutter test`, and debug APK builds for
`mobile` and `wear`. A separate workflow deploys to Play. The website has no CI check.

---

## 2. Existing functionality inventory

### Website (all working, vanilla JS, no dependencies)

| Feature | Where | Notes |
|---|---|---|
| 4 material surfaces (paper, clay, cotton, charcoal) | header dots + segmented controls | CSS variables on `data-surface`; saved in `localStorage["changayi-surface"]`; updates `theme-color`; runs before paint to avoid a flash |
| Card surface switch (paper / charcoal) | `#styles` | Separate attribute `data-card-surface` |
| Hero 3D flip card | `#hero-card-btn` | Tap to flip front (PNG) to back (live text); `aria-pressed` |
| Reading Room | `#reading-room` | 6 **hardcoded** observations, arrow buttons, ←/→ keys, counter, category chip |
| Save a stone | `#stone-toggle-btn` | In-memory `Set`, not saved; cairn count 3 + saved |
| Margin note | `#margin-note` | `role=status`, 3.2 s auto-hide |
| Hand-drawn motif | `#obs-motif` | 6 inline SVGs copied from `motif_paths.dart` |
| 3D cairn | `cairn-3d.js` | Dynamic `import()` inside `IntersectionObserver` (240 px margin); SVG fallback stays if it fails |
| App tour (4 tabs) | `#experience` | Preload + decode before the swap; fade token guard |
| Style specimens (6) | `#styles` | Pointer tilt ±6.5°, skipped for reduced motion |
| Image retry | global | One retry with a cache-busting query on `error` |
| Idle preload | global | 4 screenshots after `load`, via `requestIdleCallback` |
| Footer year | global | Current year |
| Accessibility | global | `lang="ml"`, `focus-visible`, `aria-pressed`, `aria-live`, `prefers-reduced-motion` block, skip-free but keyboard-navigable Reading Room |
| SEO | head | Canonical, hreflang, OG + Twitter cards, 3-node JSON-LD graph on index, Article JSON-LD on quote pages |
| Quote pages | `/quotes/YYYY-MM-DD` | Generated, clean URLs, Malayalam date, back link |

### App (unchanged this phase)

Today page (typewriter reveal, home widget), Kallukal (stones, time index), Notes,
Settings (4 themes, reading preferences, reminder), Share card (6 styles, 2 ratios,
canvas PNG + text), 7 AM notifications with primer, Wear OS shell, tablet rail shell,
analytics events, content sync on launch and resume.

### Tests

27 test files under `test/`: widgets, tablet/wrist layout, share card and fitter, data
migration, content sync, composition resolver, theme, analytics, network allowlist.

Note: `README.md` refers to `test/no_network_imports_test.dart`, which does not exist
(the file is `test/network_allowlist_test.dart`). The README also says the app makes
zero network requests, but the app syncs content from Firebase and sends analytics.

---

## 3. Content audit (`content.json`, checked programmatically)

All three copies are **byte-identical**.

| Check | Result |
|---|---|
| Entries | **365** |
| Fields per entry | `date`, `category`, `tags`, `content` — no other keys |
| First date | **2026-11-22** |
| Last date | **2027-11-21** |
| Unique dates | 365 |
| Duplicate dates | 0 |
| Gaps in the range | **0** (every day present, span = 365 days) |
| Malformed entries | 0 (date format, empty content, empty tags, tag format, duplicate tags) |
| Tags per entry | exactly 3 for all 365 |
| Distinct tags | 417 |
| Content length | 44–120 characters, mean 78 |
| Entries starting with "ചങ്ങായി," | 114 |

**Categories (6, sum = 365)**

| `category` | Count | Website label in use |
|---|---|---|
| `notice` | 128 | ശ്രദ്ധ |
| `perspective` | 73 | വീക്ഷണം |
| `relief` | 55 | ആശ്വാസം |
| `continue` | 55 | തുടർച്ച |
| `wonder` | 36 | അത്ഭുതം |
| `smile` | 18 | സ്മിതം |

**Entries per month**

2026-11: 9 · 2026-12: 31 · 2027-01: 31 · 2027-02: 28 · 2027-03: 31 · 2027-04: 30 ·
2027-05: 31 · 2027-06: 30 · 2027-07: 31 · 2027-08: 31 · 2027-09: 30 · 2027-10: 31 · 2027-11: 21

**Most used tags.** morning 36, perspective 30, evening 23, habit 22, tea 22, memory 18,
rain 16, kitchen 14, patience 13, time 13, care 12, silence 12, ease 12, sound 11,
night 11, wind 11, walking 10, water 10, window 10.

Two content issues:
- The tag `perspective` (30 entries) has the same name as a category. Tag and category
  cannot share one filter namespace.
- 262 tags appear only once. Fine for search, weak for browsing by tag.

---

## 4. Date consistency audit — the main finding

The content window is **2026-11-22 → 2027-11-21**. The generated quote pages do not
touch that window at all.

| Check | Result |
|---|---|
| Quote pages in `web/quotes/` | 124 |
| Pages dated inside the content window | **0** |
| Pages whose date exists in `content.json` | **0** |
| Pages whose text matches `content.json` | **0** |
| Page date range | 2026-07-18 → 2026-11-18 |
| Content dates with no page | **365** |
| `sitemap.xml` quote URLs | 124 (all stale) |
| Links from `index.html` to `/quotes/` | 0 |

Consequences:
1. All 124 pages are stale. Their text comes from an older feed that is no longer shipped.
2. Every one of the 365 real observations has no web page.
3. `sitemap.xml` advertises 124 wrong URLs and none of the real content.
4. `build_quotes.py` regenerates the problem: with no flag it fetches the remote feed, and
   it writes pages for whatever the feed returns; with `--from-existing` it rebuilds the
   same 124 stale dates. Neither path is tied to the audited 365-entry window.
5. `lastmod` in the sitemap is set to the run date for every URL, so it says nothing true.
6. The Reading Room on the landing page uses 6 hardcoded observations. 5 match entries in
   `content.json` exactly (2026-12-25, 2026-11-28, 2026-12-27, 2026-12-28, 2026-11-26);
   1 is a near-copy of 2026-11-22 with different line breaks. They carry no date and are
   edited by hand, so they will drift again.
7. The app tolerates out-of-range dates by rotating deterministically
   (`AppStateController.observationForDate`), so a missing day does not crash the app. But
   after 2027-11-21 the app has no dated content, and the web must not assume "today" is
   ever inside the window.

Today (2026-12-12) is inside the window, so the site currently has no live feed page for
today.

---

## 5. Comparison with the design reference image

**The reference image was not supplied.** No image is attached to this task, and no new
image file exists in the repository (git status is clean; the newest image commits are the
current site assets). I cannot compare layout, type, colour, spacing or imagery against a
reference I do not have.

What I can state about the current design:

- Editorial "reading room" look: warm paper, one clay accent, Chilanka handwriting for
  display text, Manjari for body.
- Four material surfaces that repaint the whole page through CSS variables.
- Paper metaphor throughout: desk sheet, stacked slips, margin note, cairn of stones,
  share-card specimens.
- Typography is fluid via `clamp()`: hero 3–4.4 rem, section titles 1.85–2.5 rem,
  observation text 1.28–1.58 rem, wordmark 1.55 rem.
- Layout: 1120 px container, 680 px readable column, 560 px measure; two breakpoints at
  960 px and 680 px; charcoal mode swaps the stone logo through a filter.
- Motion: 240/340/600 ms with one paper curve, plus a global reduced-motion override.

Once the reference image is supplied, this section must be replaced with a real
side-by-side: grid, spacing rhythm, type scale, colour, imagery, section order.

---

## 6. Component reuse plan

The website has no components. Reuse means lifting the existing CSS and markup, not
rewriting it.

**Keep as is (high value, no change needed)**

| Asset | Reuse as |
|---|---|
| `:root` + 4 `[data-surface]` token blocks | the single source of colour; keep names |
| Pre-paint surface script | shared head partial on every page |
| `.wrap`, `.readable`, `.section`, `.section-head`, `.hand-underline` | page shell and section head component |
| `.desk-sheet`, `.desk-top`, `.desk-body`, `.desk-actions`, `.obs-text`, `.desk-quote-link` | observation sheet component, reused by the landing page and all quote pages |
| `.stone-mark`, `.wordmark` (green/charcoal swap) | brand lockup |
| `.topbar`, `footer`, `.madein` | site chrome |
| 6 motif SVGs + `motifs` map | observation illustration |
| Image-retry and idle-preload snippets | shared script |
| `vercel.json`, `robots.txt`, `site.webmanifest` | deployment |

**Adapt**

| Item | Change |
|---|---|
| Reading Room `observations` array | replace with data loaded from `content.json`, keyed by date and category |
| `build_quotes.py` | make it the single generator for the audited 365-entry window; stop reading stale pages |
| `quote_template.html` | turn into one template rendered from the same partials as `index.html` |
| `sitemap.xml` | generate from content dates, not from page files; real `lastmod` |
| `cairn-3d.js` | keep; only the count and surface hooks matter |
| `styles.css` (1,424 lines, 172 blocks) | split into `tokens.css`, `base.css`, `chrome.css`, `components/*.css`, `pages/*.css`, `responsive.css` |

**Drop**

- The 124 stale quote pages and their sitemap entries (keep the URLs as redirects if they
  are indexed; check Search Console first).
- Hardcoded observation text in `index.html`.
- The `shot_night.png` duplicate purpose with the card surface switch, unless the reference
  asks for a separate night section (1 asset, 248 KB).

---

## 7. Proposed component architecture

Goal: one source for chrome, one source for the observation sheet, one content source.
Keep the no-build constraint unless the reference demands a framework.

```
web/
  content.json                  copy of the audited feed (or fetch /content.json)
  _partials/
    head.html                   meta, fonts preload, pre-paint surface script
    topbar.html                 brand + nav + surface dots
    footer.html                 brand, links, year
    observation-sheet.html      desk-sheet markup with slots
    section-head.html           title + hand underline + sub
  css/
    tokens.css                  colours, spacing, radii, motion, type scale
    base.css                    reset, body, links, focus, grain
    chrome.css                  topbar, footer, wrap, readable
    components.css              sheet, stone mark, motifs, badges, chips, slips
    responsive.css              3 breakpoints
  js/
    surface.js                  surface switch + persistence
    reading-room.js             data-driven: date picker, next/prev, save, motif, cairn
    tour.js                     tour tabs
    cairn-3d.js
  data/
    observations.json           365 entries, unchanged schema
  quotes/YYYY-MM-DD.html        generated, 365 pages
```

Component boundaries (plain HTML + CSS classes, optional `<template>`):

| Component | Input | Output |
|---|---|---|
| `SiteHead` | title, description, canonical, og image | `<head>` |
| `Topbar` | active section | brand, nav, surface dots |
| `ObservationSheet` | content, category, date, saved | paper sheet with actions |
| `SectionHead` | title, subtitle | h2 + hand underline |
| `SurfaceControl` | mode (`header` dots or `segmented`) | aria-pressed buttons |
| `StyleSlip` | quote, style name | specimen card |
| `Footer` | — | links + year |

Generator: one Python script (`web/build_site.py`) renders `index.html` pieces, the 365
quote pages and `sitemap.xml` from `web/data/observations.json`. Alternative if a build
step is acceptable: Astro, which gives components and still ships static HTML.

---

## 8. Asset requirements

**Present and usable** (`web/assets/`, ~1.5 MB total)

| File | Size | Pixels | Use |
|---|---|---|---|
| `icon.png` | 25 KB | 512×512 | favicon, manifest |
| `logo-green.png` | 8 KB | 120×111 | brand on light surfaces |
| `logo-charcoal.png` | 7 KB | 120×111 | brand on charcoal |
| `og-cover.png` | 160 KB | 1024×500 | social card |
| `share_card_sample.png` | 141 KB | 540×675 | hero flip card front |
| `shot_today.png` | 156 KB | 720×1510 | hero + tour |
| `shot_stones.png` | 244 KB | 720×1510 | tour |
| `shot_notes.png` | 178 KB | 720×1510 | tour |
| `shot_share.png` | 327 KB | 720×1510 | tour |
| `shot_night.png` | 243 KB | 720×1510 | unused section |

Fonts: Manjari Regular + Bold, Chilanka Regular (TTF, 668 KB total) with OFL licences.

**Needed**

1. The design reference image itself, at full resolution.
2. `icon-192.png` and `icon-512-maskable.png` for the manifest (only 512 "any" exists).
3. `apple-touch-icon.png` 180×180 (currently reuses the 512 icon).
4. Favicons 32×32 and 16×16 as PNG or ICO (currently one 512 PNG).
5. One OG image per section if sections get their own URLs (currently one shared cover).
6. Screenshots at 2× for retina tour frames — or WebP/AVIF versions of the existing 5
   (1.5 MB of PNG for a hero + tour is heavy on mobile).
7. Motif SVGs for the 3 categories with no motif yet (`wonder`, `smile`, `continue` map
   only through the 6 hardcoded items — 6 motifs cover 4 of 6 categories).
8. A dated quote-page OG image, or an explicit decision that quote pages share one cover.
9. Confirmation whether any imagery from the reference must be recreated (illustration,
   texture, photograph). I will not generate a substitute without that decision.

---

## 9. Typography and design-system plan

**Families.** Manjari (body, UI) and Chilanka (display, observations) in both app and web.
Chilanka is single-weight: never synthesise bold. Keep the Manjari → Noto Sans Malayalam →
system fallback chain.

**Fixed problems**

| Problem | Fix |
|---|---|
| Type sizes are scattered `clamp()` literals (4 of them) with no scale | one scale in `tokens.css`, one fluid rule per role |
| TTF only, no `font-display` for body copy beyond `swap` | ship WOFF2 + TTF, preload WOFF2, keep TTF fallback |
| Web scale ignores the app's token roles | derive web roles from `AppType` |

**Proposed scale** (from `lib/theme/tokens.dart` `AppType`, made fluid)

| Role | App | Web | Use |
|---|---|---|---|
| `micro` | 12 | `clamp(11px, 0.2vw + 10px, 12px)` | meta, footer fine print |
| `caption` | 14 | `clamp(13px, 0.3vw + 12px, 14px)` | captions, hints |
| `label` | 15 | `clamp(14px, 0.3vw + 13px, 15px)` | buttons, nav |
| `body` | 18 | `clamp(17px, 0.4vw + 16px, 18px)` | lede, policy text |
| `title` | 28 | `clamp(24px, 1.6vw + 18px, 28px)` | card titles |
| `display` | 32 | `clamp(28px, 2.6vw + 20px, 36px)` | section titles |
| `hero` | 34 | `clamp(40px, 5.2vw + 16px, 60px)` | wordmark, hero |
| `wordmark` | 32 | `1.55rem` fixed | topbar and footer only |

**Line height.** Body 1.7, titles 1.3, observation 1.52 (app hero role). Keep the 45
character / 560 px measure and left-aligned observation text.

**Spacing.** Port `AppSpacing` (4, 8, 12, 16, 20, 24, 32, 40, 48, 64, 80, 96) as
`--s1…--s12`. Replace ad-hoc `padding: 64px 0 88px` values with these tokens. Keep the
app's editorial rhythm: observation → 72 px → primary action.

**Colour.** Keep the four surface token sets unchanged; they already match the app. Add
contrast checks for `--text-faint` on charcoal (`#938B7D` on `#2B2723`).

**Motion.** Keep the single curve `cubic-bezier(0.2, 0, 0, 1)` and durations
160/240/340/600 ms. Add the 12 px movement ceiling as a documented rule. Keep the
reduced-motion override as the last block in the cascade.

**Radii and shadow.** Keep `12/16/24/32/999` and the three shadow tokens.

---

## 10. Implementation sequence

1. **Stop the drift.** Freeze one content source. Delete or regenerate the stale quote
   pages. Decide redirect behaviour for the 124 old URLs. Fix the sitemap. No visual change.
2. **Split the CSS** into the six files from §7, no rule changes, then verify the four
   surfaces and three breakpoints still match.
3. **Extract partials** and a single page shell. Rebuild `about.html` and `privacy.html`
   from it. Verify no visual diff.
4. **Data-drive the Reading Room** from the 365-entry feed. Remove the hardcoded array.
   Add a date label and a link to the matching quote page.
5. **Generate 365 quote pages** plus a correct sitemap from the feed. Add the quote page
   link from the Reading Room.
6. **Apply the design reference** — layout, type scale, spacing, imagery — section by
   section, starting with hero, then Reading Room, then tour.
7. **Assets and polish** — WOFF2, icons, responsive images, OG per section, accessibility
   and contrast pass, performance check on a throttled mobile profile.

Steps 1–5 are correctness work and can land before the reference is applied. Step 6 needs
the reference image.

---

## 11. Risks and potential regressions

| # | Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|---|
| 1 | Date drift returns: someone runs `build_quotes.py` and rewrites the 124 stale pages | High | Wrong pages, wrong sitemap | Regenerate from the audited feed; make the script fail if a date is outside 2026-11-22…2027-11-21 |
| 2 | Deleting 124 pages that search engines already indexed | Medium | 404s in search results | Check the index first; add `vercel.json` redirects to `/` or to the matching new date |
| 3 | Hardcoded landing observations diverge from the feed again | High | Wrong content on the main page | Single data source, no inline copy |
| 4 | App and web disagree on "today" outside the window | Medium | Empty state after 2027-11-21 | Both use the same rotation fallback; show a clear end-of-run state |
| 5 | Three copies of `content.json` diverge | Medium | App and web show different text | One file, or a check that compares hashes in CI |
| 6 | 1,424-line CSS split causes cascade regressions | Medium | Broken layout on some surfaces | Split with no rule edits, verify each surface and breakpoint before restyling |
| 7 | Surface switch flash or persistence break during the refactor | Medium | Visual glitch on load | Keep the pre-paint inline script in the head of every page, not in a deferred file |
| 8 | `web/**` is excluded from analysis and has no tests | High (already true) | Silent JS errors in production | Add a smoke check (build + link + JSON validity) to CI |
| 9 | Three.js cairn fails on slow devices | Low | Empty pedestal | SVG fallback already exists; keep it and keep the lazy import |
| 10 | Font swap flash with WOFF2 migration | Medium | Text jumps on load | Preload both faces, keep `font-display: swap`, test on a throttled profile |
| 11 | Mobile payload (1.5 MB of PNG) with the new hero imagery | High if assets grow | Slow first paint | Responsive `srcset`, WebP, lazy loading below the fold |
| 12 | `category` vs tag `perspective` name clash | Low | Wrong filter result | Prefix tag filters or drop `category` as a tag |
| 13 | Reading Room keyboard/screen-reader behaviour lost in the rewrite | Medium | Accessibility regression | Keep `aria-live`, `aria-pressed`, arrow keys, focus rings |
| 14 | Documentation falsehoods (README says zero network, broken test name) | Low | Misleading | Correct the README during implementation |
| 15 | SEO JSON-LD breaks when dates become real | Low | Rich result loss | Validate `Article` JSON-LD with real ISO dates |

---

## Open items before Phase 2

1. **The design reference image is missing.** It is not attached and not in the repo.
   Section 5 cannot be completed without it.
2. Decide whether the refactor keeps the **no-build** static site or adopts a small build
   step (Astro / a Python generator). Steps 3–5 assume a Python generator, no framework.
3. Decide what happens to the 124 old quote URLs (redirect to home, or keep as archive).
4. Decide whether `web/` should get a content copy or fetch `/content.json` at runtime.
