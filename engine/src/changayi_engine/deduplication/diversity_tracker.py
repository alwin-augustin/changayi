from typing import Dict, List, Tuple, Optional
from pathlib import Path
import yaml
from ..config import cfg

class DiversityTracker:
    """Tracks topic frequency and checks against annual saturation limits."""

    def __init__(self, taxonomy_path: Optional[str] = None):
        self.taxonomy_path = Path(taxonomy_path) if taxonomy_path else cfg.bible_dir / "topic_taxonomy.yaml"
        self.saturation_limits: Dict[str, int] = {
            "trees": 20,
            "rain": 15,
            "waiting": 20,
            "tomorrow": 15,
            "time": 25
        }
        self.domains: List[Dict[str, Any]] = []
        self._load()

    def _load(self):
        if self.taxonomy_path.exists():
            with open(self.taxonomy_path, "r", encoding="utf-8") as f:
                data = yaml.safe_load(f) or {}
                self.saturation_limits.update(data.get("saturation_limits", {}))
                self.domains = data.get("domains", [])

    def check_saturation(self, existing_texts: List[str]) -> Dict[str, Dict[str, Any]]:
        """
        Scans existing texts to count topic frequency and flag overproduced tropes.
        """
        counts = {
            "trees": 0,
            "rain": 0,
            "waiting": 0,
            "tomorrow": 0,
            "time": 0
        }
        topic_keywords = {
            "trees": ["മരം", "മരങ്ങൾ", "ചില്ല", "ഇല", "തണൽ"],
            "rain": ["മഴ", "തുള്ളി", "മേഘം", "മണ്ണ്"],
            "waiting": ["കാത്തിരിപ്പ്", "കാത്തു", "സമയം", "വൈകി"],
            "tomorrow": ["നാളെ", "ഭാവി"],
            "time": ["സമയം", "ഘടികാരം", "വർഷങ്ങൾ", "പഴയ"]
        }

        for text in existing_texts:
            for topic, kws in topic_keywords.items():
                if any(kw in text for kw in kws):
                    counts[topic] += 1

        status = {}
        for topic, count in counts.items():
            limit = self.saturation_limits.get(topic, 20)
            status[topic] = {
                "current_count": count,
                "annual_limit": limit,
                "percentage": round((count / limit) * 100, 1) if limit > 0 else 0,
                "is_saturated": count >= limit,
                "warning": count >= (limit * 0.8)
            }
        return status
