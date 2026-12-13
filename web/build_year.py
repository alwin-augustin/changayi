"""Inline assets/content.json into web/index.html as a compact #year-data JSON block.

Each row in the embedded JSON array uses the shape [date, category, text, tags],
matching web/store.js. Running this script updates index.html in place whenever
assets/content.json changes.
"""

import argparse
import json
import os
import re

WEB_DIR = os.path.dirname(os.path.abspath(__file__))
DEFAULT_INPUT = os.path.normpath(os.path.join(WEB_DIR, "..", "assets", "content.json"))
DEFAULT_HTML = os.path.join(WEB_DIR, "index.html")

SCRIPT_PATTERN = re.compile(
    r'(<script\s+id="year-data"\s+type="application/json">).*?(</script>)',
    re.DOTALL,
)


def build_rows(items):
    """Convert raw observation dicts into sorted [date, category, text, tags] rows."""
    rows = []
    for item in items:
        date = item.get("date")
        text = item.get("content")
        if not isinstance(date, str) or not isinstance(text, str):
            continue
        category = str(item.get("category") or "")
        tags = [t for t in (item.get("tags") or []) if isinstance(t, str)]
        rows.append([date, category, text, tags])
    rows.sort(key=lambda row: row[0])
    return rows


def embed_year_data(html_text, rows):
    """Replace the #year-data script body inside html_text with serialized rows."""
    if not SCRIPT_PATTERN.search(html_text):
        raise ValueError('Could not find <script id="year-data" type="application/json"> in HTML.')
    # Escape '<' as \u003c so embedded strings can never terminate the <script> tag.
    payload = json.dumps(rows, ensure_ascii=False, separators=(",", ":")).replace("<", "\\u003c")
    return SCRIPT_PATTERN.sub(lambda m: m.group(1) + payload + m.group(2), html_text, count=1)


def main():
    parser = argparse.ArgumentParser(description="Embed assets/content.json into web/index.html.")
    parser.add_argument("--input", default=DEFAULT_INPUT, help="Path to content.json")
    parser.add_argument("--html", default=DEFAULT_HTML, help="Path to target index.html")
    args = parser.parse_args()

    with open(args.input, "r", encoding="utf-8") as f:
        items = json.load(f)

    rows = build_rows(items)
    if not rows:
        raise ValueError(f"No valid observations found in {args.input}")

    with open(args.html, "r", encoding="utf-8") as f:
        html_text = f.read()

    updated_html = embed_year_data(html_text, rows)
    with open(args.html, "w", encoding="utf-8") as f:
        f.write(updated_html)

    print(f"Embedded {len(rows)} observations ({rows[0][0]} .. {rows[-1][0]}) into {args.html}")


if __name__ == "__main__":
    main()
