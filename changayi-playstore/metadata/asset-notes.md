# Asset notes — visual QA & provenance

Every promotional image in this set is grounded in a **real capture of the real
Changayi Android app** (release build, v1.3.1) running on an emulator. The raw
captures are retained in `raw/` as evidence; the art-directed finals in
`screenshots/` and `feature/` contain those same pixels, placed on the brand's
paper.

## Capture environment (shared by all raws)

| | |
|---|---|
| Build | `flutter build apk --release`, versionName 1.3.1 (build 7), R8/minified — the production configuration |
| Device | Pixel 9 AVD (`Changayi_Pixel_9`), Android 16 (API 36), google_apis arm64 |
| Screen | 1080 × 2424 px @ 420 dpi (20:9), gesture navigation |
| Capture method | `adb exec-out screencap -p` — no host window, no cursor, no overlays |
| Content | The app synced its live production feed; observations shown are what real users received on those dates |
| Clock | Device clock moved to 2026-08-22 / 2026-08-21 to let one user collect stones across three days and read two different mornings; restored to real date afterwards |
| System chrome | Status bar and gesture pill trimmed from every final composition (crop box y120→y2376); all app UI kept intact |

---

## screenshots/01-notice.png

- **Asset:** 1080×1920 PNG, RGB, no alpha
- **Purpose:** NOTICE — communicate the product in one page
- **Actual app screen used:** Today screen, settled state (raw/01-home-real.png)
- **Observation used:** production observation for 2026-08-23 — "ചങ്ങായി, / ഒരേ ആകാശമാണ്. / എന്നാലും / ഓരോ ജനാലയ്ക്കും / അതിന്റേതായ കാഴ്ചയുണ്ട്."
- **Emulator/device:** Pixel 9 AVD, API 36
- **Capture resolution:** 1080×2424 → cropped 1080×2256
- **Final resolution:** 1080×1920
- **Logo:** changayi_logo_charcoal.png as tiny signature only
- **Typography:** headline in Chilanka (the app's own font); app text is the app's own rendering
- **Special considerations:** headline occupies ~7.5% of canvas; nothing covers the app UI
- **Google Play validation:** 1080×1920 (9:16 promo tier ✓), JPEG/24-bit PNG no alpha ✓, tagline <20% ✓, no badge/CTA/claims ✓

## screenshots/02-read.png

- **Asset:** 1080×1920 PNG, RGB
- **Purpose:** READ — the quiet reading experience
- **Actual app screen used:** reading sheet of a saved stone (opened from കല്ലുകൾ), raw/02-reading-real.png
- **Observation used:** saved stone of 2026-08-22 — "എല്ലാ തെറ്റുകളും / നഷ്ടമായി തീരണമെന്നില്ല. / ചിലത് / ദിശ കാണിച്ചുതരും"
- **Capture resolution:** 1080×2424 → 1080×2256 · **Final:** 1080×1920
- **Logo:** charcoal signature · **Typography:** Chilanka headline
- **Google Play validation:** passes (as above)

## screenshots/03-kallukal.png

- **Asset:** 1080×1920 PNG, RGB
- **Purpose:** KEEP — the stone collection
- **Actual app screen used:** കല്ലുകൾ screen with a real three-day collection (raw/03-kallukal-real.png)
- **Observation used:** stones for 2026-08-23 / 22 / 21 with Malayalam dates ("23 ഓഗസ്റ്റ് 2026 · ചങ്ങായി" …)
- **Special considerations:** stones are the real UI — nothing added around them; shelf line "3 കല്ലുകൾ" is the app's own copy
- **Google Play validation:** passes

## screenshots/04-notes.png

- **Asset:** 1080×1920 PNG, RGB
- **Purpose:** WRITE — personal notes
- **Actual app screen used:** കുറിപ്പുകൾ screen (raw/04-notes-real.png)
- **Observation used:** n/a — two short sample notes
- **Special considerations:** `adb input text` cannot type Unicode Malayalam, so the two sample notes were inserted directly into the local SQLite DB before launching (functionally identical to typing them; the composer, cards and dates are 100% real UI). Note contents paraphrase the days' real observations.
- **Google Play validation:** passes

## screenshots/05-share.png

- **Asset:** 1080×1920 PNG, RGB
- **Purpose:** SHARE — the product's sharing behaviour
- **Actual app screen used:** the real share sheet (live preview + six style tiles + format/surface chips) opened from Today via the share action; alongside it rests **the actual generated share card** pulled from the app cache (`app_quote_*.png`) after invoking the real image-share flow
- **Observation used:** today's (2026-08-23) observation; card style താൾ (canonical default), 4:5 light surface
- **Share card verification:** 1080×1350 output pixels, paper #F8F4ED, thaal hMargin 0.110 (measured ink left edge ≈ x124 ✓), footer mark bottom-right ✓, deterministic renderer (no daily drift by design)
- **Evidence:** raw/05-share-real.png (sheet open) and raw/05b-os-share-targets.png (system share targets) prove the flow ran end-to-end
- **Google Play validation:** passes

## screenshots/06-return.png

- **Asset:** 1080×1920 PNG, RGB
- **Purpose:** RETURN — the daily ritual
- **Actual app screen used:** Today screen as it appeared on the morning of 2026-08-22 (raw/06-daily-real.png)
- **Observation used:** production observation for 2026-08-22 — different text from frame 01, same editorial system
- **Special considerations:** closing frame carries the only hand-drawn rule (terracotta) besides frame signatures
- **Google Play validation:** passes

## feature/changayi-feature-graphic.png

- **Asset:** 1024×500 PNG, RGB
- **Purpose:** listing banner
- **Elements:** green logo mark (flat, per logo README), wordmark ചങ്ങായി in Chilanka, tagline "എല്ലാ ദിവസവും ഒരു ചെറിയ കുറിപ്പ്.", one clay hand rule, and a fully-inside glimpse print of the **real** Today capture on the right (measured margins ≈60px to every canvas edge — nothing bleeds or clips; the glimpse crop ends on clean whitespace above the action row, so no icon is ever cut)
- **Google Play validation:** exactly 1024×500 ✓, no alpha ✓, focal content toward centre-left away from edge cutoff zones ✓, no badge/CTA/rating/claims ✓, background not pure white/black ✓

---

## icon/changayi-store-icon.png

- Built by tools/make_store_icon.py from assets/logo/changayi_logo_green.png
  (the same stone as the in-app launcher icon).
- 512 × 512, 32-bit RGB PNG, ~21 KB (Play cap is 1024 KB).
- Full-square paper ground #EEE9DD — the exact ic_launcher_background colour,
  so the listing icon matches the installed app icon.
- Stone centred on the keyline area at ~56% of canvas height (margins
  100 px left/right, 111 px top/bottom); nothing approaches Play's dynamic
  30%-radius mask or its drop shadow.
- No baked corners/shadow (Play applies both), no text, badges or ranking
  symbols — metadata-policy clean. changayi-store-icon-masked-preview.png
  simulates Play's rendering for eyeballing only — upload the unmasked one.

## Honesty ledger (what was touched, and why)

1. **System chrome removal** — status bar and gesture pill cropped out of phone captures (Play asks for clean status bars; these are OS elements, not app UI).
2. **Sample notes** — inserted into local SQLite because adb cannot type Malayalam; disclosed above.
3. **Clock changes** — used only to reach *real* production observations of adjacent days so the collection/morning states are genuine; every pixel shown is the app's own.
4. Everything else — layouts, text, cards, dates, themes — is the application itself.
