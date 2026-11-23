try:
    import pytest
except ImportError:
    pytest = None

import unicodedata
from models import AIModelManager, inflect_bengali_locative

if pytest:
    @pytest.fixture(scope="module")
    def ai():
        manager = AIModelManager()
        return manager

def test_intent_classification(ai):
    intent, conf = ai.predict_intent("মেয়ে চশমা ড্রয়ারে রেখেছে")
    assert intent == "memory_new"
    
    intent, conf = ai.predict_intent("আমার চশমা কোথায়?")
    assert intent == "question"

    intent, conf = ai.predict_intent("আমার সকালের ওষুধ খাওয়ার সময় হয়েছে কি?")
    assert intent == "medication"

    intent, conf = ai.predict_intent("বাঁচাও, আমার খুব খারাপ লাগছে")
    assert intent == "emergency"

def test_category_classification(ai):
    cat = ai.predict_category("প্রেসারের ওষুধ সকালে খাওয়ার পর খেতে হবে")
    assert cat == "Medicine"

    cat = ai.predict_category("চশমা পড়ার টেবিলের উপরের ড্রয়ারে রাখা আছে")
    assert cat == "Object Location"

    cat = ai.predict_category("পাসপোর্ট শোবার ঘরের স্টিলের আলমারির লকারে রাখা")
    assert cat == "Document Location"

def test_entity_extraction(ai):
    entities = ai.extract_entities("মেয়ে চশমা ড্রয়ারে রেখেছে")
    types = [e['type'] for e in entities]
    names = [e['name'] for e in entities]
    assert "OBJECT" in types or "চশমা" in names
    assert "LOCATION" in types or "ড্রয়ার" in names

def test_embedding_dim(ai):
    vector = ai.get_embedding("আমার চশমা কোথায়?")
    assert len(vector) == 384

def test_grounded_qa_abstain(ai):
    # Memories do not contain passport
    memories = [
        {"id": 1, "raw_text": "মেয়ে চশমা ড্রয়ারে রেখেছে"}
    ]
    res = ai.answer_question("আমার পাসপোর্ট কোথায়?", memories)
    assert res['is_grounded'] is False
    assert "এই তথ্য আমার কাছে নেই" in res['answer']

def test_grounded_qa_found(ai):
    memories = [
        {"id": 1, "raw_text": "মেয়ে চশমা ড্রয়ারে রেখেছে"}
    ]
    res = ai.answer_question("আমার চশমা কোথায়?", memories)
    assert res['is_grounded'] is True
    assert "ড্রয়ার" in res['answer'] or "চশমা" in res['answer']
    # Verify no double inflection bug (no '-এ' suffix attached to an already inflected word)
    assert "-এ" not in res['answer']

def test_bengali_locative_inflection():
    def check(word, expected):
        assert unicodedata.normalize('NFC', inflect_bengali_locative(word)) == unicodedata.normalize('NFC', expected)

    check("টেবিল", "টেবিলে")
    check("টেবিলে", "টেবিলে")
    check("ড্রয়ার", "ড্রয়ারে")
    check("ড্রয়ারে", "ড্রয়ারে")
    check("আলমারি", "আলমারিতে")
    check("আলমারিতে", "আলমারিতে")
    check("বিছানা", "বিছানায়")
    check("সোফা", "সোফায়")
    check("পড়ার টেবিল", "পড়ার টেবিলে")
    check("বালিশের নিচে", "বালিশের নিচে")

def test_advanced_confusion_sundowning(ai):
    current = "আমার চশমা কোথায়?"
    recents = [
        "চশমা কোথায় রেখেছি?",
        "আমার চশমা পাচ্ছি না",
    ]
    res = ai.detect_confusion(current, recents)
    assert res['is_confusion'] is True
    assert res['count'] >= 3
    assert res['disorientation_type'] is not None
    assert res['urgency_level'] in ["Moderate", "High"]
    assert res['clinical_notes'] is not None
