import pytest
from changayi_engine.storage.library_repository import LibraryRepository
from changayi_engine.models.decision import ContentItem

def test_library_repository(tmp_path):
    json_path = tmp_path / "content.json"
    repo = LibraryRepository(content_json_path=str(json_path))

    # Empty initially
    items = repo.load_library()
    assert len(items) == 0

    # Add item
    item = ContentItem(
        id="2027-01-01",
        publish_date="2027-01-01",
        content="ചങ്ങായി,\n\nജനാലയ്ക്ക് പുറത്തുള്ള മരം\n\nകുറച്ച് വലുതായിട്ടുണ്ട്.",
        category="notice",
        tags=["tree", "window"]
    )
    repo.export_item(item)

    # Verify loaded
    reloaded = repo.load_library()
    assert len(reloaded) == 1
    assert reloaded[0]["date"] == "2027-01-01"
    assert reloaded[0]["category"] == "notice"
