# Changayi — landing page & privacy policy

Static site (no build step). Deployed on Vercel.

## Files

- `index.html` — landing page (cinematic hero, interactive Reading Room, 4-tab app tour, card styles, privacy strip, structured data)
- `about.html` — Malayalam about page (`/about` via `cleanUrls`)
- `privacy.html` — privacy policy (`/privacy` via `cleanUrls`)
- `site-nav.js` — shared masthead behaviour: mobile menu, Escape/outside close, current-page marking
- `cairn-3d.js` — lazy-loaded Three.js 3D stone cairn for the Reading Room (SVG fallback included)
- `styles.css` — design foundation (colour, type, spacing, buttons, surfaces) plus the masthead, hero and every section; 4-material surface tokens ported from the app design system
- `quotes/` + `quote_template.html` + `build_quotes.py` — per-quote static pages (`/quotes/YYYY-MM-DD`) and `sitemap.xml` generator
- `fonts/` — Manjari + Chilanka as WOFF2 with TTF fallback (same fonts as the app; OFL license files included)
- `assets/` — app icon, brand marks, OG cover, share card sample, store screenshots, and the hero photograph (`hero-veranda.jpg`, 1248w, plus a 900w variant)
- `robots.txt`, `sitemap.xml`, `site.webmanifest`, `vercel.json` — SEO metadata, manifest, clean URLs, and caching/security headers

## Deploy to Vercel

From the repo root (`.vercelignore` limits CLI uploads to `web/`, matching the project's **Root Directory = `web`** setting):

```bash
npx vercel --scope remotedays -p changayi          # preview deploy
npx vercel --scope remotedays -p changayi --prod   # production deploy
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
