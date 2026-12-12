import os
import re
from datetime import datetime, timedelta
from flask import Flask, request, jsonify
from flask_cors import CORS
from models import AIModelManager

app = Flask(__name__)
CORS(app)

@app.before_request
def verify_internal_secret():
    expected = os.environ.get("AI_ENGINE_SECRET", "").strip()
    if expected and request.path.startswith('/v1/'):
        provided = request.headers.get("X-AI-Secret", "")
        if provided != expected:
            return jsonify({"error": "Unauthorized AI engine request"}), 401

# Initialize AI models
manager = AIModelManager()

# Background trigger to pre-load embedder
try:
    manager.load_embedder()
except Exception as e:
    print(f"[Warning] Lazy loading embedder on first request: {e}")

@app.route('/', methods=['GET'])
def index():
    return """<!DOCTYPE html>
<html>
<head>
    <title>CareMind AI Engine</title>
    <style>
        body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; background: #0f172a; color: #f8fafc; padding: 40px; }
        .card { max-width: 600px; margin: 40px auto; background: #1e293b; border-radius: 16px; padding: 32px; border: 1px solid #334155; box-shadow: 0 10px 25px rgba(0,0,0,0.3); }
        .status { display: inline-block; padding: 6px 14px; border-radius: 9999px; font-size: 14px; font-weight: 600; background: #064e3b; color: #34d399; margin-bottom: 20px; }
        h1 { margin: 0 0 12px 0; font-size: 26px; color: #38bdf8; }
        p { color: #94a3b8; line-height: 1.6; }
        .endpoints { background: #0f172a; border-radius: 8px; padding: 16px; margin-top: 20px; font-family: monospace; font-size: 13px; color: #a5f3fc; }
        .endpoints div { margin: 6px 0; }
        a { color: #38bdf8; text-decoration: none; }
    </style>
</head>
<body>
    <div class="card">
        <span class="status">&#9679; AI Engine Active</span>
        <h1>CareMind Python AI Engine</h1>
        <p>Local AI microservice running on port <strong>5050</strong> for grounded memory retrieval, intent classification, entity extraction, and confusion detection.</p>
        <div class="endpoints">
            <div><strong>Active Model:</strong> paraphrase-multilingual-MiniLM-L12-v2 (384-dim)</div>
            <div><strong>Health Check:</strong> <a href="/health">/health</a></div>
            <div><strong>API Endpoints:</strong> /v1/understand, /v1/ask, /v1/embed, /v1/detect-confusion</div>
            <div><strong>Node API Server:</strong> <a href="http://127.0.0.1:4000/">http://127.0.0.1:4000/</a></div>
        </div>
    </div>
</body>
</html>"""

@app.route('/health', methods=['GET'])
def health():
    return jsonify({
        "ok": True,
        "model_loaded": manager.model_loaded,
        "engine": "CareMind Python AI Engine",
        "port": 5050
    })

@app.route('/v1/understand', methods=['POST'])
def understand():
    data = request.get_json(force=True, silent=True) or {}
    text = data.get('text', '').strip()
    if not text:
        return jsonify({"error": "text is required"}), 400

    intent, conf = manager.predict_intent(text)
    category = manager.predict_category(text)
    entities = manager.extract_entities(text)
    
    # Check reminder flag (e.g., if intent is medication or text contains time/reminder keywords)
    reminder_keywords = ["মনে করিয়ে দাও", "সময় হয়েছে", "remind", "alarm", "schedule", "কখন"]
    reminder_flag = any(kw in text.lower() for kw in reminder_keywords) or (intent == "medication")

    return jsonify({
        "success": True,
        "intent": intent,
        "intent_confidence": round(conf, 4),
        "category": category,
        "entities": entities,
        "reminder_flag": reminder_flag
    })

@app.route('/v1/ask', methods=['POST'])
def ask():
    data = request.get_json(force=True, silent=True) or {}
    question = data.get('question', '').strip()
    care_space_id = data.get('care_space_id')
    memories_snapshot = data.get('memories_snapshot', [])
    templates = data.get('templates')
    lang = data.get('lang', 'bn')

    if not question:
        return jsonify({"error": "question is required"}), 400

    result = manager.answer_question(question, memories_snapshot, templates=templates, lang=lang)
    return jsonify({
        "success": True,
        **result
    })

@app.route('/v1/embed', methods=['POST'])
def embed():
    data = request.get_json(force=True, silent=True) or {}
    text = data.get('text', '').strip()
    if not text:
        return jsonify({"error": "text is required"}), 400

    vector = manager.get_embedding(text)
    return jsonify({
        "success": True,
        "vector": vector,
        "dim": len(vector),
        "model_name": "paraphrase-multilingual-MiniLM-L12-v2"
    })

@app.route('/v1/remind-parse', methods=['POST'])
def remind_parse():
    data = request.get_json(force=True, silent=True) or {}
    text = data.get('text', '').strip()
    if not text:
        return jsonify({"error": "text is required"}), 400

    # Convert Bengali digits (০-৯) to ASCII digits (0-9) for time parsing
    bn_digits = str.maketrans('০১২৩৪৫৬৭৮৯', '0123456789')
    text_norm = text.translate(bn_digits)
    text_lower = text_norm.lower()
    title = text
    now = datetime.now()
    target_time = now + timedelta(hours=1)

    # Time detection (Bangla/English)
    hour = 9
    minute = 0
    if "সকাল" in text_lower:
        hour = 8
    elif "দুপুর" in text_lower:
        hour = 13
    elif "বিকাল" in text_lower or "সন্ধ্যা" in text_lower:
        hour = 17
    elif "রাত" in text_lower:
        hour = 21

    match = re.search(r'(\d{1,2})(?::(\d{2}))?\s*(am|pm|টায়|টা)?', text_lower)
    if match:
        h = int(match.group(1))
        m = int(match.group(2)) if match.group(2) else 0
        ampm = match.group(3)
        if ampm == 'pm' and h < 12:
            h += 12
        elif ampm == 'am' and h == 12:
            h = 0
        elif ('বিকাল' in text_lower or 'সন্ধ্যা' in text_lower or 'রাত' in text_lower) and h < 12:
            h += 12
        elif 'দুপুর' in text_lower and h < 6:
            h += 12
        if 0 <= h <= 23 and 0 <= m <= 59:
            hour = h
            minute = m

    target_time = target_time.replace(hour=hour, minute=minute, second=0, microsecond=0)
    if target_time < now:
        target_time += timedelta(days=1)

    rrule = "FREQ=DAILY" if any(w in text_lower for w in ["প্রতিদিন", "daily", "every day", "রোজ"]) else None

    return jsonify({
        "success": True,
        "title": title,
        "when_iso": target_time.isoformat(),
        "rrule": rrule
    })

@app.route('/v1/detect-confusion', methods=['POST'])
def detect_confusion_route():
    data = request.get_json(force=True, silent=True) or {}
    question = data.get('question', '').strip()
    recent_questions = data.get('recent_questions', [])
    tz_offset_minutes = data.get('tz_offset_minutes', 360)

    if not question:
        return jsonify({"error": "question is required"}), 400

    result = manager.detect_confusion(question, recent_questions, tz_offset_minutes=tz_offset_minutes)
    return jsonify({
        "success": True,
        **result
    })


@app.route('/v1/chat', methods=['POST'])
def open_chat():
    data = request.get_json(force=True, silent=True) or {}
    question = data.get('question', '').strip()
    lang = data.get('lang', 'bn')

    if not question:
        return jsonify({"error": "question is required"}), 400

    result = manager.answer_open_question(question, lang=lang)
    return jsonify({
        "success": True,
        **result
    })

if __name__ == '__main__':
    port = int(os.environ.get('PORT', 5050))
    app.run(host='0.0.0.0', port=port)
