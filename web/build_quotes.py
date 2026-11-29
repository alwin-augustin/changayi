import json
import os
import urllib.request
import urllib.error
import urllib.parse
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

# Create output directory
os.makedirs(QUOTES_OUT_DIR, exist_ok=True)

# Load JSON
try:
    print(f"Fetching remote content from {REMOTE_JSON_URL}...")
    req = urllib.request.Request(REMOTE_JSON_URL, headers={'User-Agent': 'Mozilla/5.0'})
    with urllib.request.urlopen(req, timeout=10) as response:
        quotes_data = json.loads(response.read().decode('utf-8'))
    print("Successfully loaded remote content.")
except Exception as e:
    print(f"Network fetch failed ({e}). Falling back to {ASSETS_JSON_PATH}...")
    with open(ASSETS_JSON_PATH, 'r', encoding='utf-8') as f:
        quotes_data = json.load(f)

# Load template
with open(TEMPLATE_PATH, 'r', encoding='utf-8') as f:
    template = f.read()

sitemap_urls = []
today_str = datetime.now().strftime("%Y-%m-%d")

# Function to escape HTML
def escape_html(text):
    return text.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace('"', "&quot;").replace("'", "&#039;")

# Process each quote
for item in quotes_data:
    date_str = item.get('date')
    raw_content = item.get('content', '')
    
    # Strip "ചങ്ങായി,\n\n" from the beginning if present for the title/description
    clean_content = raw_content
    if clean_content.startswith("ചങ്ങായി,\n\n"):
        clean_content = clean_content.replace("ചങ്ങായി,\n\n", "", 1)
    
    # Description is the plain text (no newlines)
    desc_text = clean_content.replace('\n', ' ').strip()
    
    # Title is the first 60 characters
    title_text = desc_text[:60] + '...' if len(desc_text) > 60 else desc_text
    title_text = f"{title_text} | ചങ്ങായി"

    # Clean URL matching Vercel cleanUrls: true
    quote_url = f"{BASE_URL}/quotes/{date_str}"

    # Replace placeholders
    html_out = template.replace('{{title}}', escape_html(title_text))
    html_out = html_out.replace('{{description}}', escape_html(desc_text))
    html_out = html_out.replace('{{url}}', escape_html(quote_url))
    html_out = html_out.replace('{{date}}', escape_html(date_str))
    html_out = html_out.replace('{{quote_content}}', escape_html(raw_content))

    out_file = os.path.join(QUOTES_OUT_DIR, f"{date_str}.html")
    with open(out_file, 'w', encoding='utf-8') as f:
        f.write(html_out)

    sitemap_urls.append(f"/quotes/{date_str}")

print(f"Generated {len(quotes_data)} quote pages.")

# Generate sitemap
sitemap_content = ['<?xml version="1.0" encoding="UTF-8"?>']
sitemap_content.append('<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">')

def add_url(path, priority="0.5"):
    sitemap_content.append('  <url>')
    sitemap_content.append(f'    <loc>{BASE_URL}{path}</loc>')
    sitemap_content.append(f'    <lastmod>{today_str}</lastmod>')
    sitemap_content.append(f'    <priority>{priority}</priority>')
    sitemap_content.append('  </url>')

# Main pages (clean URLs)
add_url('/', priority="1.0")
add_url('/about', priority="0.8")
add_url('/privacy', priority="0.8")

# Quote pages
for url_path in sitemap_urls:
    add_url(url_path, priority="0.6")

sitemap_content.append('</urlset>')

with open(SITEMAP_PATH, 'w', encoding='utf-8') as f:
    f.write('\n'.join(sitemap_content))

print("Generated sitemap.xml")
