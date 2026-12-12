import os
if os.environ.get("OFFLINE_MODE") == "1":
    os.environ.setdefault("HF_HUB_OFFLINE", "1")
    os.environ.setdefault("TRANSFORMERS_OFFLINE", "1")
import ast
import json
import operator
import re
import unicodedata
import urllib.parse
import urllib.request
from datetime import datetime, timedelta, timezone
import numpy as np
from rank_bm25 import BM25Okapi
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.ensemble import RandomForestClassifier
from sklearn.pipeline import Pipeline
import joblib

DATA_DIR = os.path.join(os.path.dirname(__file__), 'data')
CACHE_DIR = os.path.join(os.path.dirname(__file__), 'models_cache')
os.makedirs(CACHE_DIR, exist_ok=True)

_KNOWLEDGE_STOPWORDS = {
    'আমার', 'আমি', 'আমাকে', 'তুমি', 'আপনি', 'কি', 'কী', 'কে', 'কেন', 'কোথায়', 'কোথায়', 'কখন', 'কবে', 'কত', 'কিভাবে', 'কীভাবে',
    'না', 'নাই', 'নেই', 'হয়', 'হয়', 'হচ্ছে', 'হচ্ছ', 'করছে', 'করছ', 'কর', 'করে', 'করো', 'করুন', 'কাজ', 'আছে', 'ছিল', 'এই', 'ওই',
    'এবং', 'ও', 'আর', 'একটু', 'খুব', 'বলো', 'বলুন', 'জানাও', 'দাও', 'দিন', 'থেকে', 'জন্য', 'সাথে', 'মত', 'মতো',
    'the', 'is', 'are', 'am', 'a', 'an', 'my', 'me', 'i', 'you', 'what', 'who', 'where', 'when', 'why', 'how', 'not',
    'do', 'does', 'did', 'it', 'this', 'that', 'to', 'of', 'in', 'on', 'and', 'or', 'please', 'tell', 'working', 'work',
}


def _starts_word(text, term):
    """True if `term` occurs in `text` at the start of a word (suffixes allowed)."""
    term = unicodedata.normalize('NFC', (term or '').strip())
    text = unicodedata.normalize('NFC', text or '')
    if not term:
        return False
    start = text.find(term)
    while start != -1:
        if start == 0 or not re.match(r'[\w\u0980-\u09FF]', text[start - 1]):
            return True
        start = text.find(term, start + 1)
    return False


def _normalize_bn_token(word: str) -> str:
    w = unicodedata.normalize('NFC', word.lower().strip())
    for suffix in ('গুলো', 'গুলি', 'টায়', 'টার', 'টির', 'ের', 'তে', 'কে', 'টা', 'টি'):
        if len(w) > len(suffix) + 2 and w.endswith(suffix):
            return w[:-len(suffix)]
    if len(w) > 3 and (w.endswith('ে') or w.endswith('র')):
        return w[:-1]
    return w


# Compare stopwords in the same normalized form the tokenizer produces.
_KNOWLEDGE_STOPWORDS = {_normalize_bn_token(w) for w in _KNOWLEDGE_STOPWORDS} | {
    unicodedata.normalize('NFC', w) for w in _KNOWLEDGE_STOPWORDS
}


def inflect_bengali_locative(location: str) -> str:
    """
    Morphologically inflects Bengali location nouns with standard locative case (সপ্তমী বিভক্তি):
    - টেবিল -> টেবিলে
    - ড্রয়ার -> ড্রয়ারে
    - আলমারি -> আলমারিতে
    - বিছানা -> বিছানায়
    - ফ্রিজ -> ফ্রিজে
    - ব্যাগ -> ব্যাগে
    - পকেট -> পকেটে
    - বালিশের নিচে -> বালিশের নিচে (preserves compound phrases)
    - If already inflected (e.g., 'টেবিলে', 'ড্রয়ারে', 'রান্নাঘরে') -> preserves as-is!
    """
    if not location or not isinstance(location, str):
        return ""
    loc = unicodedata.normalize('NFC', location.strip())
    
    # Strip existing redundant trailing hyphen or '-এ' / '-তে'
    loc = re.sub(r'[-\s]+(?:এ|তে)$', '', loc)

    # If it is a compound prepositional phrase (e.g. 'পাশে', 'উপরে', 'নিচে', 'ভেতরে', 'সামনে', 'মধ্যে')
    compound_markers = ['পাশে', 'উপরে', 'উপর', 'নিচে', 'ভেতরে', 'ভিতরে', 'সামনে', 'মধ্যে', 'কাছে']
    if any(m in loc for m in compound_markers):
        return loc

    # 1. If already inflected with common locative endings
    if loc.endswith('ে') or loc.endswith('তে') or loc.endswith('য়ে') or loc.endswith('ায়') or loc.endswith('য়'):
        return loc
    
    # 2. Ends with 'া' (e.g. বিছানা, সোফা, বারান্দা, আলনা) -> append 'য়'
    if loc.endswith('া'):
        return loc + 'য়'
        
    # 3. Ends with 'ি' or 'ী' (e.g. আলমারি, ডায়েরি) -> append 'তে'
    if loc.endswith('ি') or loc.endswith('ী'):
        return loc + 'তে'
        
    # 4. Ends with 'ু' or 'ূ' (e.g. তাবু) -> append 'তে'
    if loc.endswith('ু') or loc.endswith('ূ'):
        return loc + 'তে'

    # 5. Default consonant-ending Bengali words (টেবিল, ড্রয়ার, ফ্রিজ, ব্যাগ, পকেট, ঘর) -> append 'ে'
    return loc + 'ে'

class LightBengaliEmbedder:
    """Ultra-lightweight Bengali character/word n-gram embedder (< 50MB RAM, instant start)"""
    def __init__(self, dim=384):
        self.dim = dim
        self.vectorizer = TfidfVectorizer(
            analyzer='char_wb',
            ngram_range=(2, 4),
            max_features=dim
        )
        seed_texts = [
            "চশমা কোথায় চশমা টেবিলের উপরে আছে ড্রয়ারে আলমারিতে বালিশের নিচে",
            "ওষুধ কখন খেতে হবে সকাল দুপুর বিকেল সন্ধ্যা রাত প্রেসার ডায়াবেটিস নাপা মেটফরমিন",
            "মেয়ের নাম ছেলের নাম নাতির নাম পরিবার গতকাল দেখা করতে এসেছিল বাসায় এসেছে",
            "চাবি পাসপোর্ট মোবাইল ফোন ব্যাগ মানিব্যাগ টাকা ঘড়ি কাগজপত্র ফাইল",
            "বাঁচাও সাহায্য করো জরুরি কল ডাক্তার হাসপাতাল চেকআপ রিপোর্ট ব্লাড গ্রুপ অ্যালার্জি",
            "কখন ঘুমাতে হবে পানি খাওয়া হাঁটতে যাওয়া খাবারের সময় নাস্তা ভাত রিমাইন্ডার",
            "বই খাতা কলম বালিশ বিছানা বাথরুম রান্নাঘর দরজা জানালা ফ্যান আলো",
            "where are my glasses keys wallet phone medicine doctor appointment reminder",
            "son daughter visited yesterday hospital report blood pressure sugar checkup walk"
        ]
        self.vectorizer.fit(seed_texts)

    def encode(self, texts, normalize_embeddings=True):
        single = isinstance(texts, str)
        input_list = [texts] if single else texts
        try:
            mat = self.vectorizer.transform(input_list).toarray()
        except Exception:
            mat = np.zeros((len(input_list), self.dim), dtype=float)

        if mat.shape[1] < self.dim:
            pad = np.zeros((mat.shape[0], self.dim - mat.shape[1]), dtype=float)
            mat = np.hstack([mat, pad])
        elif mat.shape[1] > self.dim:
            mat = mat[:, :self.dim]

        if normalize_embeddings:
            norms = np.linalg.norm(mat, axis=1, keepdims=True)
            norms[norms == 0] = 1.0
            mat = mat / norms

        return mat[0].tolist() if single else mat

class AIModelManager:
    def __init__(self):
        self.intent_pipeline = None
        self.category_pipeline = None
        self.embedder = None
        self.gazetteer = {"people": [], "objects": [], "locations": [], "relations": []}
        self.knowledge = []
        self.model_loaded = False
        
        self._load_gazetteer()
        self._load_knowledge()
        self._init_intent_classifier()
        self._init_category_classifier()

    def _load_knowledge(self):
        k_file = os.path.join(DATA_DIR, 'knowledge.json')
        if os.path.exists(k_file):
            try:
                with open(k_file, 'r', encoding='utf-8') as f:
                    self.knowledge = json.load(f)
            except Exception as e:
                print(f"[Knowledge Load Error]: {e}")

    def _load_gazetteer(self):
        gaz_file = os.path.join(DATA_DIR, 'gazetteer.json')
        if os.path.exists(gaz_file):
            try:
                with open(gaz_file, 'r', encoding='utf-8') as f:
                    self.gazetteer = json.load(f)
            except Exception as e:
                print(f"[Gazetteer Load Error]: {e}")

    def _init_intent_classifier(self):
        cache_path = os.path.join(CACHE_DIR, 'intent_model.joblib')
        intents_file = os.path.join(DATA_DIR, 'intents.jsonl')
        
        if os.path.exists(cache_path) and (
            not os.path.exists(intents_file)
            or os.path.getmtime(cache_path) >= os.path.getmtime(intents_file)
        ):
            try:
                self.intent_pipeline = joblib.load(cache_path)
                return
            except Exception:
                pass

        if os.path.exists(intents_file):
            texts, labels = [], []
            with open(intents_file, 'r', encoding='utf-8') as f:
                for line in f:
                    if line.strip():
                        item = json.loads(line)
                        texts.append(item['text'])
                        labels.append(item['intent'])

            if texts:
                self.intent_pipeline = Pipeline([
                    ('tfidf', TfidfVectorizer(ngram_range=(1, 2))),
                    ('clf', LogisticRegression(max_iter=500, random_state=42))
                ])
                self.intent_pipeline.fit(texts, labels)
                try:
                    joblib.dump(self.intent_pipeline, cache_path)
                except Exception:
                    pass
                print("[AI Engine] Intent Classifier trained successfully.")

    def _init_category_classifier(self):
        cache_path = os.path.join(CACHE_DIR, 'category_model.joblib')
        cat_file = os.path.join(DATA_DIR, 'categories.jsonl')

        if os.path.exists(cache_path):
            try:
                self.category_pipeline = joblib.load(cache_path)
                return
            except Exception:
                pass

        if os.path.exists(cat_file):
            texts, labels = [], []
            with open(cat_file, 'r', encoding='utf-8') as f:
                for line in f:
                    if line.strip():
                        item = json.loads(line)
                        texts.append(item['text'])
                        labels.append(item['category'])

            if texts:
                self.category_pipeline = Pipeline([
                    ('tfidf', TfidfVectorizer(ngram_range=(1, 2))),
                    ('clf', RandomForestClassifier(n_estimators=100, random_state=42))
                ])
                self.category_pipeline.fit(texts, labels)
                joblib.dump(self.category_pipeline, cache_path)
                print("[AI Engine] Category Classifier trained successfully.")

    def load_embedder(self):
        """Lazy load or initialize sentence transformers or lightweight embedder"""
        if self.embedder is None:
            use_light = os.environ.get("LIGHT_AI", "0") == "1"
            if not use_light:
                try:
                    from sentence_transformers import SentenceTransformer
                    print("[AI Engine] Loading paraphrase-multilingual-MiniLM-L12-v2...")
                    self.embedder = SentenceTransformer('paraphrase-multilingual-MiniLM-L12-v2')
                    self.model_loaded = True
                    print("[AI Engine] Embedding model loaded successfully.")
                    return self.embedder
                except Exception as e:
                    print(f"[AI Engine Notice] SentenceTransformer unavailable ({e}). Falling back to LightBengaliEmbedder.")

            # Ultra-lightweight fallback (< 50MB RAM, sub-second boot for Render Free Tier)
            print("[AI Engine] Loading LightBengaliEmbedder (Ultra-lightweight cloud mode)...")
            self.embedder = LightBengaliEmbedder(dim=384)
            self.model_loaded = True
            print("[AI Engine] LightBengaliEmbedder ready.")

        return self.embedder

    def predict_intent(self, text):
        if not self.intent_pipeline:
            return "question", 1.0
        label = self.intent_pipeline.predict([text])[0]
        try:
            probs = self.intent_pipeline.predict_proba([text])[0]
            conf = float(np.max(probs))
        except Exception:
            conf = 1.0
        return label, conf

    def predict_category(self, text):
        if not self.category_pipeline:
            return "Other"
        return self.category_pipeline.predict([text])[0]

    def extract_entities(self, text):
        entities = []
        text_lower = text.lower()

        def match_phrase(phrase, t):
            pattern = r'(?<![\w\u0980-\u09FF])' + re.escape(phrase.lower()) + r'(?:টা|টি|র|ের|ে|তে|কে|গুলো|গুলি)?(?![\w\u0980-\u09FF])'
            return bool(re.search(pattern, t))

        for person in self.gazetteer.get("people", []):
            if match_phrase(person, text_lower):
                entities.append({"name": person, "type": "PERSON"})

        for obj in self.gazetteer.get("objects", []):
            if match_phrase(obj, text_lower):
                entities.append({"name": obj, "type": "OBJECT"})

        for loc in self.gazetteer.get("locations", []):
            clean_loc = loc.rstrip('ে') if loc.endswith('ে') and len(loc) > 3 else loc
            if match_phrase(loc, text_lower) or match_phrase(clean_loc, text_lower):
                entities.append({"name": clean_loc, "type": "LOCATION"})

        for rel in self.gazetteer.get("relations", []):
            if match_phrase(rel, text_lower):
                entities.append({"name": rel, "type": "RELATION"})

        # Regex for time / dates
        time_matches = re.findall(r'(সকাল|দুপুর|বিকাল|সন্ধ্যা|রাত|\d{1,2}(?::\d{2})?\s*(?:am|pm|টা|টায়))', text_lower)
        for t in time_matches:
            entities.append({"name": t, "type": "DATE_TIME"})

        # Deduplicate
        unique_entities = []
        seen = set()
        for e in entities:
            key = (e['name'], e['type'])
            if key not in seen:
                seen.add(key)
                unique_entities.append(e)

        return unique_entities

    def get_embedding(self, text):
        embedder = self.load_embedder()
        if embedder:
            emb = embedder.encode(text, normalize_embeddings=True)
            if hasattr(emb, 'tolist'):
                return emb.tolist()
            elif isinstance(emb, list):
                return emb
        # Fallback 384-dim dummy vector if model unavailable
        return [0.0] * 384

    def answer_question(self, question, memories, templates=None, lang='bn'):
        """
        Grounded Q&A:
        1. BM25 score (with Bengali suffix normalization)
        2. Cosine score using MiniLM / LightBengaliEmbedder
        3. Direct normalized token overlap + entity overlap
        4. Honest grounding threshold (works even on unseen vocabulary when BM25 + tokens match)
        5. Bilingual Template NLG
        """
        tpl = templates if isinstance(templates, dict) else {}
        is_en = str(lang).lower().startswith('en')
        abstain_text = (
            "I don't have that information saved yet. You can tell me to remember it anytime."
            if is_en
            else (tpl.get("location_abstain") or "এই তথ্য আমার কাছে নেই। আপনি চাইলে আমাকে এখনই বলে সেভ করে রাখতে পারেন।")
        )

        intent, _ = self.predict_intent(question)
        if not memories or len(memories) == 0:
            return {
                "answer": abstain_text,
                "intent": intent,
                "is_grounded": False,
                "matches": []
            }

        # Tokenize for BM25 with Bengali suffix normalization & stop-word removal
        stop_words = {
            'আমার', 'আমি', 'আপনার', 'আপনি', 'তুমি', 'তোমার', 'তোমাকে', 'কি', 'কী', 'কোথায়', 'কোথায়', 'কখন', 'কবে',
            'কে', 'কার', 'কোন', 'কেমন', 'কেন', 'বলো', 'বলুন', 'জানাও', 'আছে', 'আছো', 'আছি', 'ছিল', 'হবে', 'হয়', 'হয়',
            'রেখেছি', 'রাখা', 'হয়েছে', 'করেছি', 'করছো', 'করছ', 'করো', 'করছেন', 'where', 'what', 'when', 'who', 'is', 'are',
            'the', 'my', 'did', 'do', 'doing', 'you', 'your', 'in', 'on', 'at', 'to', 'a', 'an', 'of', 'for'
        }
        tokenized_corpus = []
        memory_texts = []
        corpus_token_sets = []
        for m in memories:
            raw = m.get('raw_text', '')
            memory_texts.append(raw)
            tokens = [_normalize_bn_token(w) for w in re.findall(r'[\w\u0980-\u09FF]+', raw) if len(w) > 1]
            tokenized_corpus.append(tokens if tokens else ['none'])
            corpus_token_sets.append({t for t in tokens if t not in stop_words})

        q_tokens = [_normalize_bn_token(w) for w in re.findall(r'[\w\u0980-\u09FF]+', question) if len(w) > 1]
        q_content_tokens = {t for t in q_tokens if t not in stop_words}
        if not q_content_tokens:
            q_content_tokens = set(q_tokens)

        bm25 = BM25Okapi(tokenized_corpus)
        bm25_scores = bm25.get_scores(q_tokens if q_tokens else ['none'])
        max_raw_bm25 = float(max(bm25_scores)) if len(bm25_scores) > 0 else 0.0
        max_bm25 = max_raw_bm25 if max_raw_bm25 > 0 else 1.0
        norm_bm25 = [float(s) / max_bm25 for s in bm25_scores]

        # Dense Cosine Similarity
        cosine_scores = [0.0] * len(memories)
        embedder = self.load_embedder()
        if embedder:
            try:
                q_emb = embedder.encode(question, normalize_embeddings=True)
                mem_embs = embedder.encode(memory_texts, normalize_embeddings=True)
                cosine_scores = np.dot(mem_embs, q_emb).tolist()
            except Exception as e:
                print(f"[Embedding similarity error]: {e}")

        # Combine BM25, Token Overlap, and Dense Cosine into Hybrid Score
        ranked_matches = []
        for i, m in enumerate(memories):
            c_score = float(cosine_scores[i])
            b_score = float(norm_bm25[i])
            overlap_count = len(q_content_tokens.intersection(corpus_token_sets[i]))
            overlap_ratio = (overlap_count / max(1, len(q_content_tokens))) if q_content_tokens else 0.0
            h_score = 0.45 * b_score + 0.35 * max(0.0, c_score) + 0.20 * overlap_ratio
            retrieved_by = 'Both' if (b_score > 0.2 and c_score > 0.3) else ('FAISS' if c_score > b_score else 'BM25')

            ranked_matches.append({
                "memory_id": m.get('id'),
                "raw_text": m.get('raw_text', ''),
                "bm25_score": round(b_score, 4),
                "raw_bm25": round(float(bm25_scores[i]), 4),
                "overlap_count": overlap_count,
                "overlap_ratio": round(overlap_ratio, 4),
                "cosine_score": round(c_score, 4),
                "hybrid_score": round(h_score, 4),
                "retrieved_by": retrieved_by
            })

        ranked_matches.sort(key=lambda x: x['hybrid_score'], reverse=True)
        best = ranked_matches[0]

        # Grounding check (supports both MiniLM dense match AND unseen Bengali/English BM25 keyword match)
        q_entities = self.extract_entities(question)
        mem_entities = self.extract_entities(best['raw_text'])
        q_names = {e['name'].lower() for e in q_entities}
        mem_names = {e['name'].lower() for e in mem_entities}
        has_entity_match = bool(q_names.intersection(mem_names))

        threshold_met = (
            (best['cosine_score'] >= 0.58) or
            (has_entity_match and (best['overlap_count'] >= 1 or best['cosine_score'] >= 0.25)) or
            (best['raw_bm25'] > 0 and best['overlap_count'] >= 1 and (best['overlap_ratio'] >= 0.34 or best['bm25_score'] >= 0.65))
        )

        if not threshold_met:
            return {
                "answer": abstain_text,
                "intent": intent,
                "is_grounded": False,
                "matches": ranked_matches[:3]
            }

        # Template NLG with Bengali Locative Inflection & Bilingual output
        matched_text = best['raw_text']
        if is_en:
            answer = f"From your saved memories: {matched_text}"
        elif not re.search(r'[\u0980-\u09FF]', matched_text):
            # An English note: Bengali templates would glue Bengali suffixes onto
            # English words ("drawerে"), so quote the note as it was saved.
            answer = f"সংরক্ষিত তথ্য অনুযায়ী: {matched_text}"
        else:
            extracted = self.extract_entities(matched_text)
            objects = [e['name'] for e in extracted if e['type'] == 'OBJECT']
            locations = [e['name'] for e in extracted if e['type'] == 'LOCATION']
            people = [e['name'] for e in extracted if e['type'] == 'PERSON']
            relations = [e['name'] for e in extracted if e['type'] == 'RELATION']

            rel_set = {r.lower() for r in self.gazetteer.get("relations", [])}
            proper_people = [p for p in people if p.lower() not in rel_set and p not in relations]
            is_name_query = bool(re.search(r'(?<![\w\u0980-\u09FF])(?:নাম|কে|পরিচয়|পরিচয়|name|who)(?:টা|টি)?(?![\w\u0980-\u09FF])', question.lower()))

            if objects and locations:
                obj_name = objects[0]
                loc_inflected = inflect_bengali_locative(locations[0])
                if people:
                    loc_tpl = tpl.get("location_found")
                    if loc_tpl and "{object}" in loc_tpl and "{location}" in loc_tpl:
                        try:
                            answer = loc_tpl.format(object=obj_name, location=loc_inflected, person=people[0]).replace("-এ", "")
                        except Exception:
                            answer = f"{obj_name} রাখা আছে {loc_inflected}। {people[0]} রেখেছিলেন।"
                    else:
                        answer = f"{obj_name} রাখা আছে {loc_inflected}। {people[0]} রেখেছিলেন।"
                else:
                    answer = f"{obj_name} রাখা আছে {loc_inflected}।"
            elif relations and proper_people and is_name_query:
                rel_name = relations[0]
                person_name = proper_people[0]
                answer = f"আপনার {rel_name}-এর নাম {person_name}।"
            else:
                answer = f"সংরক্ষিত তথ্য অনুযায়ী: {matched_text}"

        return {
            "answer": answer,
            "intent": intent,
            "is_grounded": True,
            "matches": ranked_matches[:3]
        }

    def detect_confusion(self, current_question, recent_questions, tz_offset_minutes=360):
        """
        Advanced Confusion & Disorientation Detection (Module 5):
        1. Entity and Semantic Cosine Paraphrase Matching.
        2. Rolling window repetition counting (3+ queries).
        3. Sundowning Syndrome Clinical Pattern Analysis (Evening 4:00 PM - 9:30 PM local time).
        4. Triage Categorization & Urgency Prioritization for Caregivers.
        """
        if not recent_questions:
            return {
                "is_confusion": False,
                "topic": "General",
                "count": 1,
                "matched_questions": [],
                "is_sundowning": False,
                "disorientation_type": "None",
                "urgency_level": "Low",
                "clinical_notes": None,
                "action_protocol": None
            }

        q_entities = self.extract_entities(current_question)
        q_names = {e['name'].lower() for e in q_entities}

        # Topic name determination
        if q_names:
            topic_name = next(iter(q_names))
        else:
            words = [w for w in re.findall(r'[\w\u0980-\u09FF]+', current_question) if len(w) > 2]
            topic_name = words[0] if words else "General Query"

        matched = []
        embedder = self.load_embedder()
        q_emb = embedder.encode(current_question, normalize_embeddings=True) if embedder else None

        for prev_q in recent_questions:
            prev_entities = self.extract_entities(prev_q)
            prev_names = {e['name'].lower() for e in prev_entities}
            entity_overlap = bool(q_names.intersection(prev_names))

            cosine_sim = 0.0
            if embedder and q_emb is not None:
                prev_emb = embedder.encode(prev_q, normalize_embeddings=True)
                cosine_sim = float(np.dot(q_emb, prev_emb))

            # Precision-focused matching condition:
            # 1. Direct entity overlap + moderate cosine (>= 0.55)
            # 2. Or very strong semantic paraphrase (>= 0.78) with no conflicting entity
            is_same_topic = False
            if entity_overlap and cosine_sim >= 0.55:
                is_same_topic = True
            elif cosine_sim >= 0.78 and (not q_names or not prev_names or q_names == prev_names):
                is_same_topic = True

            if is_same_topic:
                matched.append({
                    "question": prev_q,
                    "similarity": round(cosine_sim, 4)
                })

        # Count includes current question (1 + len(matched))
        total_count = 1 + len(matched)
        is_confusion = (total_count >= 3)

        # Module 5 Clinical Enhancement: Sundowning & Triage Analysis (in user's local timezone)
        try:
            offset_min = int(tz_offset_minutes)
        except Exception:
            offset_min = 360
        local_dt = datetime.now(timezone.utc) + timedelta(minutes=offset_min)
        now_minutes = local_dt.hour * 60 + local_dt.minute
        # 4:00 PM (960) to 9:30 PM (1290)
        is_sundowning = (960 <= now_minutes <= 1290) and is_confusion

        # Categorize disorientation domain
        topic_lower = topic_name.lower()
        if any(w in topic_lower for w in ["ওষুধ", "ট্যাবলেট", "প্রেসার", "ইনসুলিন", "নাপা", "ডোজ", "medicine"]):
            disorientation_type = "মেডিসিন বা স্বাস্থ্য সংক্রান্ত (Medication Disorientation)"
            urgency_level = "High" if total_count >= 3 else "Moderate"
        elif any(w in topic_lower for w in ["চশমা", "চাবি", "ফোন", "ঘড়ি", "ঘড়ি", "টাকা", "মানিব্যাগ", "কোথায়"]):
            disorientation_type = "স্থান ও বস্তু বিস্মৃতি (Spatial & Object Amnesia)"
            urgency_level = "High" if total_count >= 4 else "Moderate"
        elif any(w in topic_lower for w in ["নাম", "ঠিকানা", "কে", "মেয়ে", "ছেলে", "পরিবার"]):
            disorientation_type = "আত্মস্মৃতি ও পরিচয় বিভ্রান্তি (Identity & Relational Disorientation)"
            urgency_level = "High"
        else:
            disorientation_type = "সাধারণ পুনরাবৃত্তিমূলক জিজ্ঞাসা (General Repetitive Query)"
            urgency_level = "Moderate" if is_confusion else "Low"

        clinical_notes = None
        if is_confusion:
            if is_sundowning:
                clinical_notes = f"বিকেল/সন্ধ্যায় '{topic_name}' নিয়ে ঘন ঘন প্রশ্ন করা সানডাউনিং সিন্ড্রোমের (Sundowning Syndrome) লক্ষণ নির্দেশ করে। রোগীকে শান্ত, উজ্জ্বল আলো ও পরিচিত পরিবেশে রাখার পরামর্শ দেওয়া হচ্ছে।"
            elif urgency_level == "High":
                clinical_notes = f"রোগী অতি স্বল্প সময়ে '{topic_name}' নিয়ে {total_count} বার বিভ্রান্তি প্রকাশ করেছেন। দ্রুত কেয়ারগিভারের সরাসরি তদারকি কাম্য।"
            else:
                clinical_notes = f"গত ২৪ ঘণ্টায় '{topic_name}' নিয়ে {total_count} বার একই প্রশ্ন রেকর্ড হয়েছে।"

        action_protocol = None
        if is_sundowning:
            action_protocol = "রুমের বাতি উজ্জ্বল করে দিন, শান্ত ও পরিচিত কণ্ঠে কথা বলুন এবং প্রিয় স্মৃতিচারণমূলক গান বাজান।"

        return {
            "is_confusion": is_confusion,
            "topic": topic_name,
            "count": total_count,
            "matched_questions": matched,
            "is_sundowning": is_sundowning,
            "disorientation_type": disorientation_type,
            "urgency_level": urgency_level,
            "clinical_notes": clinical_notes,
            "action_protocol": action_protocol
        }

    def _try_solve_math(self, text: str, is_en: bool):
        bn_map = str.maketrans('০১২৩৪৫৬৭৮৯', '0123456789')
        expr = text.translate(bn_map).lower()
        for word, op in [('যোগ', '+'), ('plus', '+'), ('আর', '+'), ('বিয়োগ', '-'), ('বিয়োগ', '-'), ('minus', '-'), ('গুণ', '*'), ('গুন', '*'), ('times', '*'), ('into', '*'), ('ভাগ', '/'), ('divided by', '/')]:
            expr = re.sub(r'(?<!\w)' + re.escape(word) + r'(?!\w)', f' {op} ', expr)
        m = re.search(r'(\d+(?:\.\d+)?(?:\s*[+\-*/]\s*\d+(?:\.\d+)?)+)', expr)
        if not m:
            return None
        candidate = m.group(1).strip()
        ops = {ast.Add: operator.add, ast.Sub: operator.sub, ast.Mult: operator.mul, ast.Div: operator.truediv, ast.USub: operator.neg}

        def _eval(node):
            if isinstance(node, ast.Constant) and isinstance(node.value, (int, float)):
                return float(node.value)
            if isinstance(node, ast.BinOp) and type(node.op) in ops:
                right = _eval(node.right)
                if isinstance(node.op, ast.Div) and right == 0:
                    raise ZeroDivisionError()
                return ops[type(node.op)](_eval(node.left), right)
            if isinstance(node, ast.UnaryOp) and type(node.op) in ops:
                return ops[type(node.op)](_eval(node.operand))
            raise ValueError()

        try:
            res = _eval(ast.parse(candidate, mode='eval').body)
            val_str = str(int(res)) if res.is_integer() else f"{res:.2f}"
            if not is_en:
                en_to_bn = str.maketrans('0123456789', '০১২৩৪৫৬৭৮৯')
                return f"হিসাব অনুযায়ী উত্তর হলো: {val_str.translate(en_to_bn)} ({val_str})।"
            return f"The result is {val_str}."
        except Exception:
            return None

    def _fetch_wikipedia_summary(self, question: str, is_en: bool):
        if os.environ.get("OFFLINE_MODE") == "1":
            return None
        q_lower = question.lower()
        if re.search(r'(?<![\w\u0980-\u09FF])(?:তুমি|তোমার|তোমাকে|আপনি|আপনার|করছো|করছ|করো|করছেন|বলছ|আছো|আছেন|you|your|yourself|doing)(?![\w\u0980-\u09FF])', q_lower):
            if not any(k in q_lower for k in ['সম্পর্কে', 'ইতিহাস', 'মানে', 'about', 'history', 'meaning']):
                return None
        topic = re.sub(
            r'(?:কি|কী|কে|কোথায়|কোথায়|কবে|কখন|কেন|কত|সম্পর্কে|বলো|বলুন|জানাও|বলেন|মানে|কাকে বলে|কাকে|ছিলেন|হলো|হল|হয়|এর|তুমি|তোমার|আমি|আমার|আপনি|করছো|করছ|করো|what is|who is|who was|where is|tell me about|define|meaning of|\?|।)',
            ' ',
            question,
            flags=re.IGNORECASE,
        )
        topic = re.sub(r'\s+', ' ', topic).strip(' ,.!:-')
        if len(topic) < 2:
            return None

        langs = ['en', 'bn'] if is_en else ['bn', 'en']
        headers = {'User-Agent': 'CareMindAI/1.0 (elderly-care-assistant)'}
        for code in langs:
            try:
                search_url = f"https://{code}.wikipedia.org/w/api.php?action=opensearch&search={urllib.parse.quote(topic)}&limit=1&namespace=0&format=json"
                req = urllib.request.Request(search_url, headers=headers)
                with urllib.request.urlopen(req, timeout=4) as resp:
                    data = json.loads(resp.read().decode('utf-8'))
                titles = data[1] if isinstance(data, list) and len(data) > 1 else []
                if not titles:
                    continue
                # opensearch returns the nearest title ("নিলা" -> "নিলাম" = auction); only use an
                # article whose title contains every topic word as a whole word.
                title_words = [w for w in re.split(r'[\s,()\-–]+', unicodedata.normalize('NFC', titles[0]).lower()) if w]
                topic_words = [w for w in unicodedata.normalize('NFC', topic).lower().split() if w]
                if not all(any(t == w or t == _normalize_bn_token(w) for t in title_words) for w in topic_words):
                    continue
                sum_url = f"https://{code}.wikipedia.org/api/rest_v1/page/summary/{urllib.parse.quote(titles[0])}"
                req2 = urllib.request.Request(sum_url, headers=headers)
                with urllib.request.urlopen(req2, timeout=4) as resp2:
                    info = json.loads(resp2.read().decode('utf-8'))
                extract = (info.get('extract') or '').strip()
                if extract:
                    sentences = re.split(r'(?<=[.।!?])\s+', extract)
                    short = ' '.join(sentences[:2]).strip()
                    if len(short) > 420:
                        short = short[:417].rsplit(' ', 1)[0] + '...'
                    return {"answer": short, "source": f"wikipedia:{code}", "title": titles[0]}
            except Exception:
                continue
        return None

    def answer_open_question(self, question: str, lang: str = 'bn'):
        is_en = str(lang).lower().startswith('en')

        # 1. Exact arithmetic solver
        math_ans = self._try_solve_math(question, is_en)
        if math_ans:
            return {"answered": True, "answer": math_ans, "source": "math_solver"}

        # 2. Hybrid BM25 + Embedding matching over CareMind Knowledge Corpus
        if self.knowledge:
            open_stop = {
                'আমার', 'আমি', 'আপনার', 'আপনি', 'তুমি', 'তোমার', 'তোমাকে', 'কি', 'কী', 'কে', 'কেন',
                'কবে', 'কখন', 'কোথায়', 'কোথায়', 'কোন', 'কেমন', 'কত', 'করছো', 'করছ', 'করো', 'করছেন',
                'করে', 'বলো', 'বলুন', 'জানাও', 'শোনাও', 'দাও', 'দিন', 'আছো', 'আছি', 'আছে', 'ছিল',
                'হয়', 'হয়', 'হয়েছে', 'হলো', 'একটা', 'একটি', 'একবার', 'নেই', 'এই', 'ওই', 'সে', 'তার',
                'the', 'is', 'are', 'am', 'you', 'your', 'me', 'my', 'what', 'how', 'who', 'when',
                'where', 'why', 'doing', 'do', 'tell', 'a', 'an', 'to', 'for', 'of', 'in', 'on'
            }
            q_tokens = [
                _normalize_bn_token(w)
                for w in re.findall(r'[\w\u0980-\u09FF]+', question)
                if len(w) > 1 and _normalize_bn_token(w) not in open_stop and w.lower() not in open_stop
            ]
            q_set = set(q_tokens)
            corpus_docs = [
                ' '.join(item.get('tags', [])) + ' ' + item.get('answer_bn', '') + ' ' + item.get('answer_en', '')
                for item in self.knowledge
            ]
            tokenized = [
                [
                    _normalize_bn_token(w)
                    for w in re.findall(r'[\w\u0980-\u09FF]+', d)
                    if len(w) > 1 and _normalize_bn_token(w) not in open_stop and w.lower() not in open_stop
                ]
                for d in corpus_docs
            ]
            tokenized_safe = [t if t else ['none'] for t in tokenized]
            bm25 = BM25Okapi(tokenized_safe)
            b_scores = bm25.get_scores(q_tokens if q_tokens else ['none'])
            max_b = float(max(b_scores)) if len(b_scores) > 0 and max(b_scores) > 0 else 1.0

            cosine_scores = [0.0] * len(self.knowledge)
            embedder = self.load_embedder()
            if embedder and q_tokens:
                try:
                    q_emb = embedder.encode(question, normalize_embeddings=True)
                    doc_embs = embedder.encode([' '.join(item.get('tags', [])) for item in self.knowledge], normalize_embeddings=True)
                    cosine_scores = np.dot(doc_embs, q_emb).tolist()
                except Exception:
                    pass

            best_item = None
            best_score = 0.0
            q_lower = question.lower()
            # Content words only: generic words ("কাজ", "না", "করছে") used to make
            # "my microphone is not working" match the knee-pain answer.
            q_content = {t for t in q_set if t not in _KNOWLEDGE_STOPWORDS}
            for i, item in enumerate(self.knowledge):
                item_id = str(item.get('id', ''))
                tags_lower = [t.lower() for t in item.get('tags', [])]
                # A tag must start a word ("পানি" must not match inside "জাপানি");
                # Bengali suffixes after it are allowed ("মাথাব্যথায়" matches "মাথাব্যথা").
                tag_hit = any(_starts_word(q_lower, t) for t in tags_lower)
                # Entertainment (stories / jokes / riddles) must ONLY match when explicitly requested by tag!
                if item_id.startswith(('story_', 'riddle_')) and not tag_hit:
                    continue
                tag_tokens = {_normalize_bn_token(w) for t in tags_lower for w in re.findall(r'[\w\u0980-\u09FF]+', t) if len(w) > 1}
                overlap = len(q_content.intersection(set(tokenized[i])))
                tag_overlap = len(q_content.intersection(tag_tokens))
                score = (0.4 * (float(b_scores[i]) / max_b)) + (0.4 * max(0.0, float(cosine_scores[i]))) + (0.35 if tag_hit else 0.0) + (0.05 * min(overlap, 3))
                if score > best_score and (tag_hit or (tag_overlap >= 1 and overlap >= 2) or float(cosine_scores[i]) >= 0.6):
                    best_score = score
                    best_item = item

            if best_item and best_score >= 0.42:
                ans = best_item.get('answer_en' if is_en else 'answer_bn') or best_item.get('answer_bn', '')
                return {"answered": True, "answer": ans, "source": f"knowledge:{best_item.get('id')}"}

        # 3. Free Open-World Wikipedia Summary Lookup
        wiki = self._fetch_wikipedia_summary(question, is_en)
        if wiki:
            return {"answered": True, "answer": wiki["answer"], "source": wiki["source"]}

        return {"answered": False, "answer": "", "source": "none"}

