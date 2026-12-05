# CareMind AI Assistant — Technical & Demo Documentation

CareMind includes a **Voice-First Bilingual (Bengali + English) AI Assistant** designed specifically for elderly users with memory loss and their caregivers. Users can tap the microphone and speak naturally to perform almost every action in the app—without manual typing.

---

## 1. System Architecture

```mermaid
flowchart LR
    U["Mobile App (Voice STT / Text)"] -->|Online| API["Node.js Gateway (/api/ask)"]
    U -->|No Internet| OFF["OfflineAiAssistant (On-Device Cache & Queue)"]
    API --> CMD["Command & Intent Router"]
    CMD -->|Action| DB["TiDB Cloud (Memories, Medicines, Reminders, SOS)"]
    CMD -->|Memory Q&A / Confusion| PY["Python AI Engine (BM25 + Embeddings + NLP)"]
    PY --> API
    API -->|Response + TTS + Action| U
```

| Layer | File Path | Responsibility |
| :--- | :--- | :--- |
| **Mobile UI & Speech** | `apps/mobile/lib/screens/elderly_home_screen.dart`<br>`apps/mobile/lib/screens/elderly_ask_screen.dart` | Speech-to-Text (`bn_BD` / `en_US`), Text-to-Speech, photo display, 1-tap Call buttons, local alarm scheduling |
| **Offline Fallback** | `apps/mobile/lib/services/offline_ai_assistant.dart` | Answers from cached medicines/reminders/memories offline, queues spoken memories, provides `tel:` emergency call |
| **API Orchestrator** | `server/src/routes/ask.js` | Voice command execution (medicines, memories, reminders, SOS, navigation), structured care Q&A, confusion logging |
| **Python NLP Service** | `ai_engine/app.py`, `ai_engine/models.py` | Hybrid BM25 + vector similarity search, intent/category ML models, Bengali locative inflection, Sundowning detection |

---

## 2. Core AI & NLP Techniques Used

1. **Hybrid Grounded Retrieval (Zero Hallucination)**
   - **BM25Okapi + Bengali Suffix Normalization (`_normalize_bn_token`):** Strips common Bengali inflections (`-টা`, `-টি`, `-ের`, `-তে`, `-কে`, `-গুলো`, `-ে`, `-র`) so *"চশমার"* matches *"চশমা"*.
   - **Semantic Similarity (`LightBengaliEmbedder` / `MiniLM`):** 384-dimensional vector cosine similarity (lightweight TF-IDF char n-gram mode on Render 512 MB free tier; `paraphrase-multilingual-MiniLM-L12-v2` in full mode).
   - **Strict Grounding Gate:** Responds **only** from verified user records or abstains honestly instead of fabricating facts.

2. **Morphological Bengali NLG (`inflect_bengali_locative`)**
   - Converts stored noun phrases into grammatically natural Bengali locatives (`টেবিল → টেবিলে`, `আলমারি → আলমারিতে`, `বিছানা → বিছানায়`).

3. **Confusion & Sundowning Detection (Clinical Safety Module)**
   - Tracks semantic similarity across the elderly user's last 24 hours of Q&A queries.
   - Flags confusion if the same topic is repeated **3+ times** (with `cosine >= 0.78` or entity overlap).
   - Automatically detects **Sundowning Syndrome** if confusion spikes between **4:00 PM – 9:30 PM** local time and alerts caregivers via database notification + FCM push.

4. **Trainable Intent & Category Classifiers**
   - `TF-IDF + LogisticRegression` for intent prediction and `TF-IDF + RandomForestClassifier` for auto-categorizing memories (`Medicine`, `Object Location`, `Document Location`, `Person`, `Instruction`, etc.).

---

## 3. Supported Voice Commands & App Actions

Both **Elderly** and **Caregiver** users can operate core app features directly through the AI Assistant:

| Action | Example Voice Commands (Bengali / English) | Backend Effect |
| :--- | :--- | :--- |
| **Auto-Save Memory** | *"আমার ছেলে গতকাল দেখা করতে এসেছিল, এটা সেভ কর"*<br>*"আমার চশমা টেবিলে রেখেছি"* | Strips command words, saves clean memory to `memories`, runs background entity & embedding extraction |
| **Add Medicine + Alarm** | *"রাত ৯টায় নাপা এক্সট্রা 500mg ওষুধ সেভ কর"*<br>*"Add Amlodipine 5mg medicine at 8 AM"* | Creates `medicines`, `medicine_schedules`, today's `medicine_logs`, and schedules local + FCM alarms |
| **Mark Medicine Taken** | *"আমি সকালের ওষুধ খেয়েছি"* / *"Took my medicine"* | Updates pending `medicine_logs` row to `Taken` |
| **Set / Cancel Reminder** | *"বিকাল ৫টায় হাঁটার রিমাইন্ডার দাও"*<br>*"হাঁটার রিমাইন্ডার বন্ধ কর"* | Saves/deactivates in `care_space_reminders` and syncs Android `AlarmManager` |
| **Structured Care Q&A** | *"আমার পরের ওষুধ কোনটা?"* • *"ডাক্তারের নম্বর কী?"*<br>*"ব্লাড গ্রুপ কী?"* • *"আজকের সামারি বলো"* | Queries live `medicine_logs`, `care_space_reminders`, `elderly_profiles`, and `daily_summaries` |
| **Memory Recall + Photo** | *"আমার চশমা কোথায়?"* / *"Where are my keys?"* | Retrieves top matching memory and attaches saved photo (`image_data`) if available |
| **Trigger SOS / Call** | *"জরুরি অ্যালার্ট পাঠাও"* / *"কেয়ারগিভারকে কল দাও"* | Triggers live SOS alert to caregivers and/or shows 1-tap `tel:` call button |
| **Screen Navigation** | *"স্মৃতির টাইমলাইন দেখাও"* / *"ওষুধের তালিকা খোলো"* | Navigates directly to Timeline, Medicines, Profile, or Medical Card |

---

## 4. Offline Behavior ("What if there is no internet?")

1. **Offline Voice Assistant (`OfflineAiAssistant`):** Searches locally cached medicines, reminders, and up to 100 cached memories using Bengali suffix normalization.
2. **Offline Memory Queue:** Spoken memories saved offline are queued on-device (`OfflineCacheService.queuePendingMemory`) and automatically synced to the server when internet returns.
3. **Cellular Fallback for SOS & Alarms:**
   - Scheduled medicine & health reminders still fire offline via Android `AlarmManager` (`alarmClock` mode + boot receiver).
   - If SOS cannot reach the cloud API offline, the app immediately offers a **1-tap direct cellular phone call (`tel:`)** to the caregiver/emergency contact.

---

## 5. Known Limitations & Future Improvements

- **Cloud Free-Tier Constraint (`LIGHT_AI=1`):** Render's 512 MB free tier runs lightweight TF-IDF char n-gram embeddings and rule-based slot extraction instead of a full Transformer/LLM model; therefore, heavily paraphrased synonyms outside training vocabulary rely on keyword normalization.
- **On-Device Speech Recognition Dependency:** Voice-to-Text (`speech_to_text`) relies on Google/Android Speech Services; noisy environments or missing `bn-BD` offline speech packs reduce transcription accuracy.
- **No Generative Conversational Memory:** Responses are template-grounded for clinical safety (zero hallucination), rather than open-ended LLM chat.
- **Future Scope:** Integrating a grounded LLM (e.g., Gemini API over top-$k$ retrieved database context), multi-turn conversation history, and wearable fall-detection sensors.
