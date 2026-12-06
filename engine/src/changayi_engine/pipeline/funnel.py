from typing import List, Tuple
from ..models.observation import Candidate
from ..filters.regex_filter import RegexFilter
from ..filters.length_filter import LengthFilter
from ..filters.structure_filter import StructureFilter

class FunnelFilter:
    """Tier 1 Cost-Control Deterministic Funnel Filter."""

    def __init__(self):
        self.regex_filter = RegexFilter()
        self.length_filter = LengthFilter()
        self.structure_filter = StructureFilter()

    def filter_candidates(self, candidates: List[Candidate]) -> Tuple[List[Candidate], List[Tuple[Candidate, List[str]]]]:
        passed = []
        rejected = []

        for cand in candidates:
            failures = []
            
            struct_ok, struct_reasons = self.structure_filter.evaluate(cand.text)
            if not struct_ok:
                failures.extend(struct_reasons)

            len_ok, len_reasons = self.length_filter.evaluate(cand.text)
            if not len_ok:
                failures.extend(len_reasons)

            reg_ok, matched_kws = self.regex_filter.evaluate(cand.text)
            if not reg_ok:
                failures.append(f"Forbidden keywords detected: {', '.join(matched_kws)}")

            if failures:
                rejected.append((cand, failures))
            else:
                passed.append(cand)

        return passed, rejected
