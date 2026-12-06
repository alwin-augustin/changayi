from typing import List, Tuple, Optional
from pathlib import Path
import yaml
from ..config import cfg

class RegexFilter:
    """Scans candidate text for forbidden motivational words, advice imperatives, and clichés."""

    def __init__(self, patterns_path: Optional[str] = None):
        self.forbidden_keywords: List[str] = []
        path = Path(patterns_path) if patterns_path else cfg.bible_dir / "forbidden_patterns.yaml"
        if path.exists():
            with open(path, "r", encoding="utf-8") as f:
                data = yaml.safe_load(f) or {}
                self.forbidden_keywords = data.get("deterministic_keywords", [])
        else:
            # Fallback default keyword list
            self.forbidden_keywords = [
                "വിജയം", "വിജയിക്കുക", "ലക്ഷ്യം", "തോൽക്കരുത്", "മുന്നോട്ട് കുതിക്കുക",
                "സ്വപ്നം കാണുക", "ശ്രമിച്ചുകൊണ്ടേയിരിക്കുക", "നിനക്ക് സാധിക്കും", "പോസിറ്റീവ്",
                "മോട്ടിവേഷൻ", "കഠിനാധ്വാനം", "നമ്മൾ ചെയ്യണം", "നീ ചെയ്യണം", "മറക്കരുത്",
                "ഓർമ്മിക്കുക", "ശ്രദ്ധിക്കണം", "പഠിക്കണം", "നല്ല മനുഷ്യനാകണം", "എല്ലാം ശരിയാകും",
                "വളർച്ചയ്ക്ക് സമയം വേണം", "ജീവിതം ഒരു യാത്രയാണ്", "എല്ലാം ഒരു കാരണത്തിനാണ്",
                "ജീവിതം അങ്ങനെയാണ്", "അതാണ് ജീവിതം", "അതുകൊണ്ട്", "അതിനാൽ", "മാറ്റം അനിവാര്യമാണ്"
            ]

    def evaluate(self, text: str) -> Tuple[bool, List[str]]:
        """
        Evaluates text for forbidden patterns.
        Returns: (passed: bool, matched_keywords: List[str])
        """
        matched = []
        for kw in self.forbidden_keywords:
            if kw in text:
                matched.append(kw)
        
        passed = len(matched) == 0
        return passed, matched
