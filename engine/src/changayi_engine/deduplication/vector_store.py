from typing import List, Dict, Any, Tuple, Optional
from pathlib import Path
import json
import numpy as np
from ..config import cfg

class VectorStore:
    """Simple lightweight JSON-persisted vector store for semantic deduplication."""

    def __init__(self, store_path: Optional[str] = None):
        self.store_path = Path(store_path) if store_path else cfg.data_dir / "vector_store.json"
        self.items: List[Dict[str, Any]] = []
        self._load()

    def _load(self):
        if self.store_path.exists():
            try:
                with open(self.store_path, "r", encoding="utf-8") as f:
                    self.items = json.load(f)
            except Exception:
                self.items = []
        else:
            self.items = []

    def save(self):
        self.store_path.parent.mkdir(parents=True, exist_ok=True)
        with open(self.store_path, "w", encoding="utf-8") as f:
            json.dump(self.items, f, ensure_ascii=False, indent=2)

    def add(self, item_id: str, text: str, vector: List[float], metadata: Optional[Dict[str, Any]] = None):
        self.items.append({
            "id": item_id,
            "text": text,
            "vector": vector,
            "metadata": metadata or {}
        })
        self.save()

    def find_most_similar(self, query_vector: List[float], top_k: int = 3) -> List[Tuple[Dict[str, Any], float]]:
        if not self.items:
            return []

        q_vec = np.array(query_vector, dtype=float)
        q_norm = np.linalg.norm(q_vec)
        if q_norm == 0:
            return []

        results = []
        for item in self.items:
            doc_vec = np.array(item["vector"], dtype=float)
            doc_norm = np.linalg.norm(doc_vec)
            if doc_norm == 0:
                continue
            cos_sim = float(np.dot(q_vec, doc_vec) / (q_norm * doc_norm))
            results.append((item, cos_sim))

        results.sort(key=lambda x: x[1], reverse=True)
        return results[:top_k]
