from typing import Tuple, List

class LengthFilter:
    """Validates word count, line count, and character bounds for Changayi observations."""

    def __init__(self, min_words: int = 5, max_words: int = 35, min_lines: int = 2, max_lines: int = 6):
        self.min_words = min_words
        self.max_words = max_words
        self.min_lines = min_lines
        self.max_lines = max_lines

    def evaluate(self, text: str) -> Tuple[bool, List[str]]:
        reasons = []
        words = text.split()
        word_count = len(words)
        
        lines = [l.strip() for l in text.splitlines() if l.strip()]
        line_count = len(lines)

        if word_count < self.min_words:
            reasons.append(f"Too short ({word_count} words; minimum is {self.min_words})")
        elif word_count > self.max_words:
            reasons.append(f"Too wordy ({word_count} words; maximum is {self.max_words})")

        if line_count < self.min_lines:
            reasons.append(f"Too few lines ({line_count} lines; minimum is {self.min_lines})")
        elif line_count > self.max_lines:
            reasons.append(f"Too many lines ({line_count} lines; maximum is {self.max_lines})")

        passed = len(reasons) == 0
        return passed, reasons
