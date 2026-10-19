import os
if os.environ.get("OFFLINE_MODE") == "1":
    os.environ.setdefault("HF_HUB_OFFLINE", "1")
    os.environ.setdefault("TRANSFORMERS_OFFLINE", "1")
import json
import re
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

class AIModelManager:
    def __init__(self):
        self.intent_pipeline = None
        self.category_pipeline = None
        self.embedder = None
        self.gazetteer = {"people": [], "objects": [], "locations": [], "relations": []}
        self.model_loaded = False
        
        self._load_gazetteer()
        self._init_intent_classifier()
        self._init_category_classifier()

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
        
        if os.path.exists(cache_path):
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
                joblib.dump(self.intent_pipeline, cache_path)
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
        """Lazy load or initialize sentence transformers"""
        if self.embedder is None:
            try:
                from sentence_transformers import SentenceTransformer
                print("[AI Engine] Loading paraphrase-multilingual-MiniLM-L12-v2...")
                self.embedder = SentenceTransformer('paraphrase-multilingual-MiniLM-L12-v2')
                self.model_loaded = True
                print("[AI Engine] Embedding model loaded successfully.")
            except Exception as e:
                print(f"[AI Engine Embedder Load Error]: {e}")
                self.model_loaded = False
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

        # Regex for time / dates
        time_matches = re.findall(r'(সকাল|দুপুর|বিকাল|সন্ধ্যা|রাত|\d{1,2}(?::\d{2})?\s*(?:am|pm|টা|টায়))', text_lower)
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
            return emb.tolist()
        # Fallback 384-dim dummy vector if model unavailable
        return [0.0] * 384

    def answer_question(self, question, memories):
        """
        Grounded Q&A:
        1. BM25 score
        2. Cosine score using MiniLM embeddings
        3. Hybrid score
        4. Strict threshold: if not confident -> Abstain (Never hallucinate)
        5. Template NLG
        """
        intent, _ = self.predict_intent(question)
        if not memories or len(memories) == 0:
            return {
                "answer": "এই তথ্য আমার কাছে নেই। নতুন করে বলে রাখুন।",
                "intent": intent,
                "is_grounded": False,
                "matches": []
            }

        # Tokenize for BM25
        tokenized_corpus = []
        memory_texts = []
        for m in memories:
            raw = m.get('raw_text', '')
            memory_texts.append(raw)
            tokens = [w.lower() for w in re.findall(r'\b\w+\b', raw) if len(w) > 1]
            tokenized_corpus.append(tokens if tokens else ['none'])

        q_tokens = [w.lower() for w in re.findall(r'\b\w+\b', question) if len(w) > 1]
        bm25 = BM25Okapi(tokenized_corpus)
        bm25_scores = bm25.get_scores(q_tokens if q_tokens else ['none'])
        max_bm25 = max(bm25_scores) if max(bm25_scores) > 0 else 1.0
        norm_bm25 = [s / max_bm25 for s in bm25_scores]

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

        # Combine into Hybrid Score
        ranked_matches = []
        for i, m in enumerate(memories):
            c_score = float(cosine_scores[i])
            b_score = float(norm_bm25[i])
            h_score = 0.5 * b_score + 0.5 * max(0.0, c_score)
            retrieved_by = 'Both' if (b_score > 0.2 and c_score > 0.3) else ('FAISS' if c_score > b_score else 'BM25')
            
            ranked_matches.append({
                "memory_id": m.get('id'),
                "raw_text": m.get('raw_text', ''),
                "bm25_score": round(b_score, 4),
                "cosine_score": round(c_score, 4),
                "hybrid_score": round(h_score, 4),
                "retrieved_by": retrieved_by
            })

        ranked_matches.sort(key=lambda x: x['hybrid_score'], reverse=True)
        best = ranked_matches[0]

        # Strict grounding threshold (Abstain if no grounded support)
        q_entities = self.extract_entities(question)
        mem_entities = self.extract_entities(best['raw_text'])
        q_names = {e['name'].lower() for e in q_entities}
        mem_names = {e['name'].lower() for e in mem_entities}
        has_entity_match = bool(q_names.intersection(mem_names))

        # Grounding condition:
        # 1. High semantic similarity (> 0.65)
        # 2. Or entity match (e.g. asking for glasses and glasses in memory) + moderate cosine >= 0.45
        # 3. Or significant BM25 keyword overlap + cosine >= 0.40
        threshold_met = (
            (best['cosine_score'] >= 0.65) or
            (has_entity_match and best['cosine_score'] >= 0.45) or
            (best['bm25_score'] >= 0.4 and best['cosine_score'] >= 0.40)
        )

        if not threshold_met:
            return {
                "answer": "এই তথ্য আমার কাছে নেই। নতুন করে বলে রাখুন।",
                "intent": intent,
                "is_grounded": False,
                "matches": ranked_matches[:3]
            }

        # Template NLG
        matched_text = best['raw_text']
        extracted = self.extract_entities(matched_text)
        
        objects = [e['name'] for e in extracted if e['type'] == 'OBJECT']
        locations = [e['name'] for e in extracted if e['type'] == 'LOCATION']
        people = [e['name'] for e in extracted if e['type'] == 'PERSON']

        if objects and locations:
            obj_name = objects[0]
            loc_name = locations[0]
            if people:
                answer = f"{obj_name} রাখা আছে {loc_name}-এ। {people[0]} রেখেছিলেন।"
            else:
                answer = f"{obj_name} রাখা আছে {loc_name}-এ।"
        else:
            answer = f"সংরক্ষিত তথ্য অনুযায়ী: {matched_text}"

        return {
            "answer": answer,
            "intent": intent,
            "is_grounded": True,
            "matches": ranked_matches[:3]
        }

    def detect_confusion(self, current_question, recent_questions):
        """
        Confusion detection (Module 5):
        If the same topic is asked 3+ times in rolling 24h, flag confusion.
        Precision matters more than recall. Never confuse distinct topics.
        """
        if not recent_questions:
            return {
                "is_confusion": False,
                "topic": "General",
                "count": 1,
                "matched_questions": []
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

        return {
            "is_confusion": is_confusion,
            "topic": topic_name,
            "count": total_count,
            "matched_questions": matched
        }

