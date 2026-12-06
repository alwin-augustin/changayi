import pytest
from changayi_engine.filters.regex_filter import RegexFilter
from changayi_engine.filters.length_filter import LengthFilter
from changayi_engine.filters.structure_filter import StructureFilter

def test_regex_filter_flags_forbidden_keywords():
    f = RegexFilter()
    # Motivational / advice cliché
    bad_text = "ചങ്ങായി,\n\nഎല്ലാം ശരിയാകും. നിന്റെ ലക്ഷ്യം മറക്കരുത്."
    passed, matched = f.evaluate(bad_text)
    assert passed is False
    assert "എല്ലാം ശരിയാകും" in matched or "ലക്ഷ്യം" in matched

    # Clean observation
    good_text = "ചങ്ങായി,\n\nജനാലയ്ക്ക് പുറത്തുള്ള മരം\n\nകുറച്ച് വലുതായിട്ടുണ്ട്."
    passed_good, matched_good = f.evaluate(good_text)
    assert passed_good is True
    assert len(matched_good) == 0

def test_length_filter():
    f = LengthFilter(min_words=5, max_words=25, min_lines=2, max_lines=5)
    
    # Valid verse
    valid_text = "ചങ്ങായി,\n\nജനാലയ്ക്ക് പുറത്തുള്ള മരം\n\nകുറച്ച് വലുതായിട്ടുണ്ട്."
    passed, reasons = f.evaluate(valid_text)
    assert passed is True

    # Too short
    short_text = "ചങ്ങായി,\n\nമരം."
    passed_short, reasons_short = f.evaluate(short_text)
    assert passed_short is False
    assert any("Too short" in r for r in reasons_short)

def test_structure_filter():
    f = StructureFilter()

    # Valid structure
    valid_text = "ചങ്ങായി,\n\nഒരേ പാട്ട്\n\nവേറെ ദിവസങ്ങളിൽ\n\nവേറെ കഥ പറയും."
    passed, reasons = f.evaluate(valid_text)
    assert passed is True

    # Missing greeting
    invalid_text = "ഒരേ പാട്ട് വേറെ ദിവസങ്ങളിൽ വേറെ കഥ പറയും."
    passed_inv, reasons_inv = f.evaluate(invalid_text)
    assert passed_inv is False
    assert any("ചങ്ങായി," in r for r in reasons_inv)

    # Deprecated 'Aliya' identity
    aliya_text = "അളിയാ,\n\nഒരേ പാട്ട് വേറെ ദിവസങ്ങളിൽ വേറെ കഥ പറയും."
    passed_aliya, reasons_aliya = f.evaluate(aliya_text)
    assert passed_aliya is False
    assert any("അളിയാ" in r for r in reasons_aliya)
