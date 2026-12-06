import pytest
from changayi_engine.deduplication.embeddings import EmbeddingGenerator
from changayi_engine.deduplication.vector_store import VectorStore
from changayi_engine.deduplication.diversity_tracker import DiversityTracker

@pytest.mark.asyncio
async def test_embeddings_and_vector_store(tmp_path):
    store_file = tmp_path / "test_store.json"
    store = VectorStore(store_path=str(store_file))
    embedder = EmbeddingGenerator()

    vec1 = await embedder.embed_text("മഴ പെയ്യുമ്പോൾ")
    vec2 = await embedder.embed_text("മഴ തോരുമ്പോൾ")
    vec3 = await embedder.embed_text("ഒരു പഴയ പുസ്തകം")

    store.add("item_1", "മഴ പെയ്യുമ്പോൾ", vec1)
    store.add("item_2", "മഴ തോരുമ്പോൾ", vec2)
    store.add("item_3", "ഒരു പഴയ പുസ്തകം", vec3)

    assert len(store.items) == 3

    # Query
    q_vec = await embedder.embed_text("മഴ പെയ്യുമ്പോൾ")
    top_matches = store.find_most_similar(q_vec, top_k=2)
    assert len(top_matches) == 2
    assert top_matches[0][0]["id"] == "item_1"

def test_diversity_tracker():
    tracker = DiversityTracker()
    texts = [
        "ചങ്ങായി, മരം വളരുന്നു.",
        "ചങ്ങായി, മരത്തിന്റെ തണൽ.",
        "ചങ്ങായി, മഴ പെയ്യുന്നു."
    ]
    status = tracker.check_saturation(texts)
    assert "trees" in status
    assert "rain" in status
    assert status["trees"]["current_count"] == 2
    assert status["rain"]["current_count"] == 1
