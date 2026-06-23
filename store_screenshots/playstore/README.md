# Play Store graphics — finished assets

Ready-to-upload Play Store assets, rendered on-brand from the raw app captures in `../`.

## Phone screenshots — 1080 × 1920 (9:16)

Each frame: brand wordmark **ചങ്ങായി** (Chilanka) on top, a two-line Malayalam
headline, an English subline, and the app screenshot in a dark device frame.
The phone status bar is cropped out and the full bottom nav is visible.

| File | Screen | Headline (ml) | Subline (en) | Background |
|------|--------|---------------|--------------|------------|
| `1_observation.png` | Today | ദിവസവും ഒരു ചെറിയ കാഴ്ച | One small observation, every morning. | Paper |
| `2_stones.png` | Stones | ഇഷ്ടപ്പെട്ടത് സൂക്ഷിച്ചുവെക്കൂ | Keep the ones that stay with you. | Paper |
| `3_notes.png` | Notes | നിന്റെ വാക്കുകളിൽ | Your own thoughts, in your own words. | Leaf (sage) |
| `4_themes.png` | Themes | നിനക്കിഷ്ടമുള്ള പോലെ | Paper, day, or night. | Paper |
| `5_private.png` | Privacy | ഒന്നും പുറത്തേക്കു പോകുന്നില്ല | Fully private. Always offline. | Night |

## Feature graphic — 1024 × 500 (required)

`feature_graphic_1024x500.png` — the banner at the top of the Play listing.
Wordmark ചങ്ങായി + Malayalam tagline + English subline on warm paper, with a
faint oversized "ച" watermark. Upload under **Store listing → Graphics →
Feature graphic**.

## Design rationale

Built to the Changayi design philosophy (`docs/DesignSystem.md`): typography is
the product, silence is a feature, restraint wins. Each frame:

- Malayalam headline in **Chilanka**, English subline in **Manjari** — same fonts as the app.
- Warm **Paper → Ink** palette with a single **Clay** accent dot. No gradients-as-decoration, no drop-shadow noise beyond one soft device shadow.
- The device screenshot floats in a dark frame and peeks past the bottom edge, so the eye lands on the words first, the UI second.
- Frame 3 uses the Leaf (sage) tint and frame 5 the Night background to give the 5-frame strip a calm rhythm rather than five identical cards.

## How these were generated

Rendered HTML → PNG (no external editor). Template + per-frame files live in
`/tmp/psframes/` during generation; the source template is reproduced in
`EDITING_PROMPTS.md` alongside ChatGPT prompts if you want to tweak or redo any.

## Upload order

Use them in numeric order (1 → 5). Play Console: **Store listing → Phone screenshots**.
Minimum 2, maximum 8. These are within spec (1080×1920, < 8 MB each, PNG).
