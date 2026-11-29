import argparse
import glob
import html
import json
import os
import re
import urllib.request
from datetime import datetime

# Paths
WEB_DIR = os.path.dirname(os.path.abspath(__file__))
ASSETS_JSON_PATH = os.path.join(WEB_DIR, '..', 'assets', 'content.json')
TEMPLATE_PATH = os.path.join(WEB_DIR, 'quote_template.html')
QUOTES_OUT_DIR = os.path.join(WEB_DIR, 'quotes')
SITEMAP_PATH = os.path.join(WEB_DIR, 'sitemap.xml')

BASE_URL = 'https://changayi.vercel.app'
# The same feed the app syncs from (see _kContentUrl in lib/main.dart).
REMOTE_JSON_URL = 'https://changayiapp.web.app/content.json'


def json_string(text):
    """Serialize a Python string for safe embedding inside an HTML <script> JSON-LD block."""
    return json.dumps(text, ensure_ascii=False).replace('<', '\\u003c')


def load_feed_items():
    """Fetch remote observations feed, falling back to bundled assets/content.json."""
    try:
        print(f"Fetching remote content from {REMOTE_JSON_URL}...")
        req = urllib.request.Request(REMOTE_JSON_URL, headers={'User-Agent': 'Mozilla/5.0'})
        with urllib.request.urlopen(req, timeout=10) as response:
            data = json.loads(response.read().decode('utf-8'))
        print("Successfully loaded remote content.")
        return data
    except Exception as e:
        print(f"Network fetch failed ({e}). Falling back to {ASSETS_JSON_PATH}...")
        with open(ASSETS_JSON_PATH, 'r', encoding='utf-8') as f:
            return json.load(f)


def load_existing_items():
    """Extract date and quote text from already-generated web/quotes/*.html files."""
    items = []
    for path in sorted(glob.glob(os.path.join(QUOTES_OUT_DIR, '*.html'))):
        date_str = os.path.splitext(os.path.basename(path))[0]
        with open(path, 'r', encoding='utf-8') as f:
            src = f.read()
        match = (
            re.search(r'<p class="obs-text"[^>]*>(.*?)</p>', src, re.S)
            or re.search(r'<div[^>]*white-space:\s*pre-wrap[^>]*>(.*?)</div>', src, re.S)
        )
        if not match:
            raise ValueError(f"Could not extract quote content from {path}")
        items.append({'date': date_str, 'content': html.unescape(match.group(1))})
    print(f"Loaded {len(items)} existing quote pages from {QUOTES_OUT_DIR}.")
    return items


_ML_MONTHS = [
    'ജനുവരി',
    'ഫെബ്രുവരി',
    'മാർച്ച്',
    'ഏപ്രിൽ',
    'മേയ്',
    'ജൂൺ',
    'ജൂലൈ',
    'ഓഗസ്റ്റ്',
    'സെപ്റ്റംബർ',
    'ഒക്ടോബർ',
    'നവംബർ',
    'ഡിസംബർ',
]


def format_ml_date(date_str):
    """Format YYYY-MM-DD as '18 ജൂലൈ 2026' matching ml_date.dart."""
    try:
        dt = datetime.strptime(date_str, "%Y-%m-%d")
        return f"{dt.day} {_ML_MONTHS[dt.month - 1]} {dt.year}"
    except ValueError:
        return date_str


def render_quote_page(template, date_str, raw_content):
    """Render a single daily observation HTML page from quote_template.html."""
    clean_content = raw_content
    if clean_content.startswith("ചങ്ങായി,\n\n"):
        clean_content = clean_content.replace("ചങ്ങായി,\n\n", "", 1)

    desc_text = re.sub(r'\s+', ' ', clean_content).strip()
    title_text = desc_text[:60] + '...' if len(desc_text) > 60 else desc_text
    title_text = f"{title_text} | ചങ്ങായി"

    # Clean URL matching Vercel cleanUrls: true
    quote_url = f"{BASE_URL}/quotes/{date_str}"

    out = template.replace('{{title}}', html.escape(title_text, quote=True))
    out = out.replace('{{description}}', html.escape(desc_text, quote=True))
    out = out.replace('{{url}}', html.escape(quote_url, quote=True))
    out = out.replace('{{date}}', html.escape(format_ml_date(date_str), quote=False))
    out = out.replace('{{quote_content}}', html.escape(raw_content, quote=False))
    out = out.replace('{{headline_json}}', json_string(title_text))
    out = out.replace('{{description_json}}', json_string(desc_text))
    out = out.replace('{{date_json}}', json_string(date_str))
    out = out.replace('{{url_json}}', json_string(quote_url))
    return out


def write_sitemap(quote_paths, today_str):
    """Write web/sitemap.xml using clean extensionless URLs."""
    lines = [
        '<?xml version="1.0" encoding="UTF-8"?>',
        '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">',
    ]

    def add_url(path, priority="0.5"):
        lines.extend([
            '  <url>',
            f'    <loc>{BASE_URL}{path}</loc>',
            f'    <lastmod>{today_str}</lastmod>',
            f'    <priority>{priority}</priority>',
            '  </url>',
        ])

    add_url('/', priority="1.0")
    add_url('/about', priority="0.8")
    add_url('/privacy', priority="0.8")
    for url_path in quote_paths:
        add_url(url_path, priority="0.6")

    lines.append('</urlset>')
    with open(SITEMAP_PATH, 'w', encoding='utf-8') as f:
        f.write('\n'.join(lines) + '\n')


def main():
    parser = argparse.ArgumentParser(description='Generate static quote pages and sitemap.xml')
    parser.add_argument(
        '--from-existing',
        action='store_true',
        help='Rebuild existing web/quotes/*.html pages using quote_template.html without changing dates/content',
    )
    args = parser.parse_args()

    os.makedirs(QUOTES_OUT_DIR, exist_ok=True)
    with open(TEMPLATE_PATH, 'r', encoding='utf-8') as f:
        template = f.read()

    quotes_data = load_existing_items() if args.from_existing else load_feed_items()
    today_str = datetime.now().strftime("%Y-%m-%d")

    sitemap_urls = []
    for item in quotes_data:
        date_str = item.get('date')
        raw_content = item.get('content', '')
        out_file = os.path.join(QUOTES_OUT_DIR, f"{date_str}.html")
        with open(out_file, 'w', encoding='utf-8') as f:
            f.write(render_quote_page(template, date_str, raw_content))
        sitemap_urls.append(f"/quotes/{date_str}")

    print(f"Generated {len(quotes_data)} quote pages.")
    write_sitemap(sitemap_urls, today_str)
    print("Generated sitemap.xml")


if __name__ == '__main__':
    main()
