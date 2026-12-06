from typing import List, Dict, Any, Optional
from pathlib import Path
from datetime import datetime, timezone
import json
from ..models.decision import ContentItem
from ..config import cfg

class LibraryRepository:
    """Manages the canonical approved content library and interacts with assets/content.json."""

    def __init__(self, content_json_path: Optional[str] = None):
        if content_json_path:
            self.content_path = Path(content_json_path)
        else:
            # Default to flutter project assets/content.json
            self.content_path = cfg.base_dir.parent / "assets" / "content.json"

    def load_library(self) -> List[Dict[str, Any]]:
        if self.content_path.exists():
            with open(self.content_path, "r", encoding="utf-8") as f:
                return json.load(f)
        return []

    def export_item(self, item: ContentItem, bump_schema: bool = False) -> bool:
        """Appends an approved observation to assets/content.json ensuring uniqueness of date."""
        library = self.load_library()
        
        # Check if date exists
        for entry in library:
            if entry.get("date") == item.publish_date:
                # Update existing date entry
                entry["content"] = item.content
                entry["category"] = item.category
                entry["tags"] = item.tags
                break
        else:
            library.append({
                "date": item.publish_date,
                "category": item.category,
                "tags": item.tags,
                "content": item.content,
                "presentation": item.presentation
            })

        self.content_path.parent.mkdir(parents=True, exist_ok=True)
        with open(self.content_path, "w", encoding="utf-8") as f:
            json.dump(library, f, ensure_ascii=False, indent=2)
        return True
