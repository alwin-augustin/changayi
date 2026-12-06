from typing import Tuple, List

class StructureFilter:
    """Ensures observation follows the required verse structure with ചങ്ങായി, greeting."""

    def evaluate(self, text: str) -> Tuple[bool, List[str]]:
        reasons = []
        lines = text.strip().splitlines()
        non_empty_lines = [l.strip() for l in lines if l.strip()]

        if not non_empty_lines:
            return False, ["Observation is completely empty"]

        # Check initial greeting
        first_line = non_empty_lines[0]
        if not (first_line == "ചങ്ങായി," or first_line == "ചങ്ങായി"):
            # If not starting with ചങ്ങായി, check if it contains old identity
            if "അളിയാ" in text or "Aliya" in text:
                reasons.append("Contains deprecated identity അളിയാ instead of ചങ്ങായി,")
            else:
                reasons.append("Observation must start with greeting ചങ്ങായി, on its own line")

        # Check line spacing format (recommend blank line between verse lines)
        if len(non_empty_lines) >= 2 and "\n\n" not in text and len(lines) == len(non_empty_lines):
            # Warning/recommendation: single spaced verse
            pass

        passed = len(reasons) == 0
        return passed, reasons
