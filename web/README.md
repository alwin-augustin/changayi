# Changayi — landing page & privacy policy

Static site (no build step). Deployed on Vercel.

## Files

- `index.html` — landing page (hero, features, Play badge, footer)
- `privacy.html` — privacy policy (served at `/privacy` via `cleanUrls`)
- `styles.css` — shared styles, tokens ported from the app design system
- `fonts/` — Manjari + Chilanka (same fonts as the app; OFL license files included)
- `assets/` — app icon + store screenshots
- `vercel.json` — clean URLs + caching headers

## Deploy to Vercel

From the repo root:

```bash
npx vercel --cwd web          # preview deploy
npx vercel --cwd web --prod   # production deploy
```

Or in the Vercel dashboard: import the repo, set **Root Directory = `web`**,
Framework Preset = **Other**, leave build/output empty.

The resulting URLs (no custom domain needed):

- Landing: `https://<project>.vercel.app/`
- Privacy: `https://<project>.vercel.app/privacy`

Submit the **privacy URL** to Google Play Console. A custom domain can be added
later on the same project without changing the listing.

## Preview locally

```bash
cd web && python3 -m http.server 8000
# open http://localhost:8000
```
