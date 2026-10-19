# CareMind — Full App Implementation Guide

**Project:** CareMind — AI-powered digital memory and daily care assistant for elderly people
**Course:** CSE 498A Capstone, BUBT
**Date:** 29 September 2026
**Path you chose:** scratch থেকে নতুন বানাও (পুরনো `CareMind_FINAL_2026-08-18.zip` ignore)

এই ডক দুই কাজ করে:

1. তোমাকে বলে **কখন কী করতে হবে**
2. প্রতিটা ধাপের জন্য দেয় **একটা ready prompt** — নতুন Claude / Cursor চ্যাটে পেস্ট করো

পুরো অ্যাপ এক চ্যাটে বানানো যায় না। নিচের ১২টা ফেজ আলাদা আলাদা চালাও। এক ফেজ শেষ না হলে পরের প্রম্পট দিও না।

---

## ০. এই গাইড কীভাবে ব্যবহার করবে

প্রতিটা ফেজের কাজ একই ছক:

1. **Goal** পড়ো — এই ফেজ শেষে কী চলতে হবে
2. **You do** — নিজে যে কমান্ডগুলো চালাবে (Flutter create, XAMPP start)
3. **Prompt** — পুরো ব্লক কপি করে Claude-এ দাও
4. **Done when** — চেকলিস্ট টিক না হলে পরের ফেজে যেও না
5. **Do not** — আগের প্রজেক্টে যে ভুলগুলো হয়েছিল, সেগুলো এখানে আবার করো না

নতুন চ্যাট খুললে প্রম্পটের `CONTEXT` অংশ থাকবেই — তাই Claude আগের সেশন না দেখলেও কাজ করতে পারবে।

কাজের ভাষা: কোড ইংরেজি, UI কপি বাংলা+ইংরেজি (elderly স্ক্রিনে বাংলা বড়, caregiver-এ মিক্স)।

---

## ১. যা বানাচ্ছ — এক পাতায়

চারটা রোল:

| রোল | অ্যাপ কী দেখায় |
|---|---|
| Elderly | বড় বাটন, ভয়েস-ফার্স্ট, মেমোরি Q&A, ওষুধ কনফার্ম, SOS |
| Caregiver | ড্যাশবোর্ড, ওষুধ/রুটিন, AI ডেইলি সামারি, অ্যালার্ট |
| Doctor | রিড-অনলি ক্লিনিক্যাল ভিউ, অ্যাডহেরেন্স রিপোর্ট |
| Admin | ইউজার, লগ, প্রম্পট টেমপ্লেট, ইস্যু |

পাঁচটা AI মডিউল (ক্লাউড LLM না):

1. Memory understanding — spaCy NER + Random Forest ক্যাটাগরি
2. Grounded Q&A — intent → BM25 + FAISS → cosine → template NLG; না পেলে “জানি না”
3. Reminder suggestion — rule-based
4. Daily summary — template NLG
5. Confusion detection — একই প্রশ্ন ২৪ ঘণ্টায় ৩+ বার → caregiver অ্যালার্ট

স্ট্যাক (এটাই ফাইনাল, বদলাবে না):

- Mobile: **Flutter**
- API: **Node.js + Express**
- DB: **MySQL (XAMPP, InnoDB)** — tenant root = `care_spaces`
- AI: **Python Flask** on port **5050**
- Auth: JWT + bcrypt + login rate limit
- Vector: MySQL `memory_embeddings` source of truth + **FAISS** index
- Embedding model: **`paraphrase-multilingual-MiniLM-L12-v2`** (384-dim, Bangla+English)। `all-MiniLM-L6-v2` ব্যবহার করো না — সেটা English-only
- STT: Flutter `speech_to_text` অ্যাপে; Python-এ Whisper/Vosk অপশনাল সার্ভার সাইড
- TTS: Flutter `flutter_tts` অ্যাপে; Python `pyttsx3` শুধু ইঞ্জিন টেস্টের জন্য

যা **করবে না:**

- Firebase / Firestore
- OpenAI / Gemini / কোনো ক্লাউড LLM দিয়ে উত্তর জেনারেট
- UUID প্রাইমারি কি (INT/BIGINT auto-increment)
- IoT স্মার্ট বক্স এখনই (Semester 3, optional — টেবিল রাখলেও UI বাঁধবে না)
- একদিনে ৪৬টা টেবিল ইমপ্লিমেন্ট

---

## ২. মেশিনে যা ইনস্টল থাকতে হবে

কাজ শুরুর আগে এগুলো চালু আছে কিনা দেখো:

| টুল | কেন | চেক |
|---|---|---|
| Flutter SDK (stable) | মোবাইল অ্যাপ | `flutter doctor` |
| Android Studio + emulator **অথবা** একটা ফোন USB debugging | রান | emulator boot হয় |
| Node.js 20 LTS | API | `node -v` |
| Python 3.11 | AI engine | `python --version` |
| XAMPP (MySQL + phpMyAdmin) | ডাটাবেস | MySQL service Start |
| Git | ভার্সন | `git --version` |
| VS Code বা Cursor | এডিট | — |

Windows note: XAMPP-এর MySQL সাধারণত `127.0.0.1:3306`, user `root`, password খালি। পোর্ট 3306 অন্য কিছু দখল করলে XAMPP স্টার্ট হবে না।

ফোল্ডার রাখো এখানে (পুরনো zip-এর পাশে, কিন্তু **ভেতরে না**):

```
D:\Project\caremind\caremind_v2\
  apps\mobile\          ← Flutter
  server\               ← Node/Express
  ai_engine\            ← Python Flask
  db\                   ← SQL dumps
  docs\                 ← this guide, notes
  scripts\              ← start_all.bat
```

পুরনো `CareMind_FINAL_2026-08-18.zip` খুলো না এই ট্রিতে। আর্কিটেকচার মনে রাখার জন্য আলাদা ফোল্ডারে রাখতে পারো, কপি করো না।

---

## ৩. স্ক্রিন ম্যাপ (২২ স্ক্রিন — UI prototype অনুযায়ী)

Onboarding (৪): Splash → Role pick → Login → Care-space join/create

Elderly (৮): Home → Ask (voice/text) → Answer / Not found → Record memory → Confirm extracted fields → Medicines today → Timeline → SOS confirm

Caregiver (৮): Dashboard → Elderly detail → Medicines manager → Memory bank (review) → Alerts → Daily summary → Add reminder → Profile/members

Admin (৪): Users → Logs → Prompt templates → Issues

Doctor: আলাদা মোড না — caregiver-এর read-only ক্লিনিক্যাল ট্যাব হিসেবে ফেজ ১১-এ ঢোকাবে। Prototype-এ ২২; Doctor annex পরে।

Elderly UI নিয়ম: ন্যূনতম ৪৮dp ট্যাপ টার্গেট, কনট্রাস্ট বেশি, এক স্ক্রিনে এক কাজ, SOS সবসময় নিচে ডানদিকে।

---

## ৪. ফেজ প্ল্যান (কী আগে, কী পরে)

```
F0  Tools + folder
F1  Repo skeleton + CLAUDE.md
F2  MySQL core schema (≈16 tables) + seed
F3  Node: auth, RBAC, care_spaces
F4  Node: memories + medicines + SOS
F5  Flutter: theme, login, role router
F6  Flutter: elderly home / ask / record / medicines / SOS
F7  Flutter: caregiver dashboard + medicine manager
F8  Python AI engine (5 modules) + Node bridge on :5050
F9  Confusion + daily summary wired to caregiver
F10 Admin + doctor read-only
F11 Tests, demo script, PDF export, polish
```

IoT, full offline sync_queue, FAISS IVF — F11-এর পরে, thesis demo চালু হলে।

---

# PHASE 0 — মেশিন সেটআপ (প্রম্পট লাগবে না)

### You do

Android Studio খোলো, একটা Pixel emulator বানাও (API 34)। XAMPP Control Panel থেকে **Apache লাগবে না**, শুধু **MySQL Start**। তারপর টার্মিনাল:

```bat
flutter doctor
node -v
python --version
```

`flutter doctor` যদি Android licenses বলে, `flutter doctor --android-licenses` চালাও।

ডিরেক্টরি:

```bat
mkdir D:\Project\caremind\caremind_v2
mkdir D:\Project\caremind\caremind_v2\apps
mkdir D:\Project\caremind\caremind_v2\server
mkdir D:\Project\caremind\caremind_v2\ai_engine
mkdir D:\Project\caremind\caremind_v2\db
mkdir D:\Project\caremind\caremind_v2\docs
mkdir D:\Project\caremind\caremind_v2\scripts
```

### Done when

- `flutter doctor` এ Android toolchain সবুজ (VS Code plugin হলুদ থাকলে চলবে)
- XAMPP-এ MySQL running
- `D:\Project\caremind\caremind_v2` খালি সাবফোল্ডারসহ আছে

---

# PHASE 1 — রিপো স্কেলেটন

### You do

```bat
cd D:\Project\caremind\caremind_v2
git init
flutter create --org app.caremind --project-name caremind apps\mobile
cd server
npm init -y
cd ..
```

`apps\mobile` তৈরি হলে `apps\mobile\lib\main.dart` খুলে দেখো কাউন্টার অ্যাপ আছে। এখন নিচের প্রম্পট দাও।

### Prompt — paste this

```
You are implementing CareMind from scratch on Windows.

CONTEXT
- Capstone app: AI memory + daily care for elderly people. 4 roles: elderly, caregiver, doctor, admin.
- Stack is FIXED: Flutter app, Node.js+Express API, MySQL via XAMPP, Python Flask AI engine on port 5050.
- Do NOT use Firebase, cloud LLMs, UUID primary keys, or IoT in this phase.
- Tenant root is care_spaces. Almost every domain table will have care_space_id.
- Embedding model later: paraphrase-multilingual-MiniLM-L12-v2 (not all-MiniLM-L6-v2).
- TTS in the app is flutter_tts; STT in the app is speech_to_text. Python pyttsx3 is engine-only.
- Repo root: D:\Project\caremind\caremind_v2
  apps/mobile  = Flutter (already created with flutter create)
  server       = Express (npm init already done)
  ai_engine    = Python (empty)
  db           = SQL
  docs, scripts

TASK — scaffolding only, no features yet
1. Write CLAUDE.md at repo root with: stack, ports (API 4000, AI 5050, MySQL 3306), role names, non-negotiables, folder map, how to run.
2. server/: Express skeleton with src/index.js, src/config.js, .env.example, package.json scripts (start, dev), health route GET /health → { ok: true, ai: "unknown" }. Use mysql2, jsonwebtoken, bcryptjs, cors, dotenv, express, morgan. Do not install unused libs.
3. ai_engine/: app.py Flask with GET /health → { ok: true, model_loaded: false }. requirements.txt with flask, flask-cors only for now.
4. db/README.md explaining XAMPP import steps.
5. scripts/start_all.bat that starts MySQL reminder echo, then node server, then python ai_engine (two start commands with notes). Ports MUST be 4000 and 5050 — if you write a port in .env.example it MUST match the default in source. Add a one-line comment in config that tests should compare .env.example to defaults.
6. .gitignore for Node, Flutter, Python, .env, FAISS indexes, __pycache__.
7. Root README.md with 15-line setup for a teammate.

CONSTRAINTS
- Do not write business routes yet.
- Do not touch Flutter UI except leave the default counter; we restyle in Phase 5.
- Every port mentioned in README, .env.example, start_all.bat, and source defaults must be identical.
- After writing, list every file you created and the exact commands I must run (npm install, pip install).

When done, print a "Phase 1 verify" checklist I can tick.
```

### You run after Claude finishes

```bat
cd D:\Project\caremind\caremind_v2\server
npm install
copy .env.example .env
node src\index.js
```

আরেকটা টার্মিনাল:

```bat
cd D:\Project\caremind\caremind_v2\ai_engine
pip install -r requirements.txt
python app.py
```

ব্রাউজার: `http://127.0.0.1:4000/health` এবং `http://127.0.0.1:5050/health`

### Done when

- দুই health JSON ফেরত আসে
- `.env.example`-এ `PORT=4000` এবং `AI_ENGINE_URL=http://127.0.0.1:5050` — সোর্সের ডিফল্টের সাথে হুবহু মিল
- `git status` এ `.env` ignore হয়েছে

### Do not

- AI_ENGINE_URL-এ 5001 লিখো না (আগের প্রজেক্টে এই মিসম্যাচ পুরো ML ইঞ্জিন চুপচাপ বন্ধ করে দিয়েছিল)
- এই ফেজে `pubspec.yaml`-এ speech প্যাকেজ যোগ করো না

---

# PHASE 2 — ডাটাবেস (কোর স্কিমা, পুরো ৪৬ টেবিল না)

প্রথমে যে টেবিলগুলো ছাড়া অ্যাপ চলে না, শুধু সেগুলো। বাকিগুলো ফেজ ৯–১১।

### Core tables (Module 1–4 + SOS + notifications)

```
users
refresh_tokens
login_attempts          ← NO FK to users (unknown emails still count)
device_tokens
care_spaces
elderly_profiles
care_space_members
invitations
memories
memory_entities
memory_attachments
memory_embeddings       ← vector_blob 384 float32; faiss columns later
people
memory_people
tags
memory_tags
medicines
medicine_schedules
medicine_logs           ← denormalised care_space_id
emergency_alerts
alert_recipients
notifications
settings
```

Enums যা আটকে রাখবে:

- `users.role`: Elderly | Caregiver | Doctor | Admin
- `memories.category`: Medicine, Object Location, Document Location, Appointment, Person, Instruction, Health, Family, Personal Event, Other
- medicine log status: Pending → Taken | Taken Late | Skipped | Missed
- alert: Active → Acknowledged → Resolved | False Alarm
- care level: Independent | Needs Reminder | Full Monitor
- PK: INT/BIGINT auto-increment, utf8mb4, InnoDB
- `login_attempts`-এ users FK দিও না
- `memory_embeddings.faiss_id` একার UNIQUE না — পরে `UNIQUE(index_id, faiss_id)`

### You do

phpMyAdmin খোলো → New database `caremind` collation `utf8mb4_unicode_ci`। SQL ফাইল Claude বানালে Import।

### Prompt — paste this

```
CareMind Phase 2: MySQL core schema. Repo: D:\Project\caremind\caremind_v2

CONTEXT
- MySQL 8 / MariaDB via XAMPP, database name caremind, utf8mb4, InnoDB.
- PK INT or BIGINT auto-increment. Never UUID.
- Tenant root: care_spaces. Domain tables carry care_space_id.
- medicines / medicine_schedules / medicine_logs is a 3-level split (what / when / one dose outcome).
- medicine_logs.care_space_id is DENORMALISED on purpose so caregiver dashboards avoid deep joins.
- login_attempts has NO foreign key to users.
- Memory category ENUM must be exactly these 10 values:
  Medicine, Object Location, Document Location, Appointment, Person, Instruction, Health, Family, Personal Event, Other
- Roles: Elderly, Caregiver, Doctor, Admin
- Medicine log: Pending, Taken, Taken Late, Skipped, Missed
- Alert: Active, Acknowledged, Resolved, False Alarm
- Do NOT create vector_indexes, FAISS columns-as-UK, IoT tables, confusion tables, or daily_summaries yet. Leave a SQL comment listing what Phase 9 will add.
- FK column types must match the referenced PK types exactly.

TASK
1. Write db/schema_core.sql that creates all core tables listed below, in FK-safe order, with indexes on (care_space_id, created_at) where it helps dashboards:
   users, refresh_tokens, login_attempts, device_tokens,
   care_spaces, elderly_profiles, care_space_members, invitations,
   memories, memory_entities, memory_attachments, memory_embeddings,
   people, memory_people, tags, memory_tags,
   medicines, medicine_schedules, medicine_logs,
   emergency_alerts, alert_recipients, notifications, settings
2. memory_embeddings.vector_blob is BLOB (384 × float32). Columns: model_name VARCHAR, dim SMALLINT default 384, is_stale TINYINT. No faiss_id yet.
3. Write db/seed_core.sql:
   - One care_space "Rahim Family"
   - Users (bcrypt hash MUST be generated by a small Node script you also write, db/hash_password.js, not a hand-typed 60-char fake):
     rahim@caremind.app / password123  role Elderly
     nira@caremind.app  / password123  role Caregiver
     dr.kamal@caremind.app / password123 role Doctor
     admin@caremind.app / password123 role Admin
   - Memberships: elderly+caregiver+doctor in that space; admin is global (no membership required)
   - 3 medicines for Rahim with morning/evening schedules and today's logs (mix of Taken and Pending)
   - 5 memories in Bangla+English mix, with entities and people (daughter, glasses/drawer, hospital report, son visit, doctor name)
4. Write a verify script db/verify_seed.js that connects with mysql2 and asserts: user count, bcrypt compare for rahim, membership rows, memory count, no login_attempts FK.
5. Do not seed admin into care_space_members.

After writing, tell me the exact phpMyAdmin / mysql CLI import order, then the node commands to generate hashes and verify.
```

### Done when

```bat
cd D:\Project\caremind\caremind_v2
node db\hash_password.js
```

phpMyAdmin-এ `schema_core.sql` তারপর `seed_core.sql`। তারপর:

```bat
node db\verify_seed.js
```

Verify স্ক্রিপ্ট পাস। `users` টেবিলে ৪ রো। `care_space_members`-এ admin নেই।

### Do not

- হাতে bcrypt স্ট্রিং টাইপ করো না — আগে একবার নকল হ্যাশ দিয়ে ডেমো লগইন ভাঙা গিয়েছিল
- category লিস্ট ছোট করো না
- prototype-এর VARCHAR(36) UUID কপি করো না

---

# PHASE 3 — Node auth + care space + RBAC

### Prompt — paste this

```
CareMind Phase 3: Auth and tenancy. Repo D:\Project\caremind\caremind_v2
Read CLAUDE.md and db/schema_core.sql first. Do not invent columns.

CONTEXT
- JWT access token (15 min) + refresh token (7 day) stored hashed in refresh_tokens.
- bcrypt cost 10.
- login_attempts: lock an email for 15 minutes after 5 failures in 15 minutes. Count attempts even when the email does not exist (that is why there is no FK).
- Every protected route loads req.user { id, role, care_space_id? }.
- requireOwned(table, idParam): middleware that SELECTs the row scoped by care_space_id, assigns req.row, and HANDLERS MUST USE req.row instead of re-selecting. Document that req.row is a pre-handler snapshot; after an UPDATE, re-read mutable columns.
- Roles: Elderly sees only own care_space. Caregiver: members of that space. Doctor: read-only on spaces they belong to. Admin: user/logs later, not tenant data fishing.
- Never return another family's memories/medicines. Add a regression test that user A cannot GET user B's memory by id.

TASK
1. src/db.js pool from env (MYSQL_HOST/USER/PASSWORD/DATABASE).
2. src/middleware/auth.js, requireRole.js, requireOwned.js.
3. Routes:
   POST /api/auth/register  (caregiver creates space + elderly invite later; for now register caregiver with new care_space)
   POST /api/auth/login     { email, password } → { accessToken, refreshToken, user }
   POST /api/auth/refresh
   POST /api/auth/logout
   GET  /api/me
   GET  /api/care-spaces/current
   GET  /api/care-spaces/current/members
4. Rate limit login in code (login_attempts table), not only express-rate-limit.
5. tests/test_auth.js using node:test (no jest): login success, bad password, lockout, refresh, and CROSS-FAMILY isolation with a second seeded space. Print assertion count at the end.
6. Update .env.example with JWT_SECRET, MYSQL_*, PORT=4000, AI_ENGINE_URL=http://127.0.0.1:5050. Source defaults must match.

Do not add memory or medicine routes yet.
After coding, run the tests yourself if node is available; if not, give me the exact command.
```

### You run

```bat
cd D:\Project\caremind\caremind_v2\server
node --test tests\test_auth.js
```

Postman/Thunder Client:

```
POST http://127.0.0.1:4000/api/auth/login
{ "email": "rahim@caremind.app", "password": "password123" }
```

### Done when

- লগইন JWT দেয়
- ভুল পাসওয়ার্ড ৫বার → ৪২৯/লক
- অন্য care_space-এর id দিয়ে ৪০৩
- টেস্ট ফাইল নিজে থেকে assertion সংখ্যা প্রিন্ট করে (মনে করে লিখো না)

---

# PHASE 4 — Memories, medicines, SOS API

### Prompt — paste this

```
CareMind Phase 4: Domain API. Repo D:\Project\caremind\caremind_v2
Read schema_core.sql. Use req.row from requireOwned. Do not re-SELECT the same row in the handler unless you just wrote it.

RULES
- All queries filter care_space_id.
- Memory create stores RAW text first, extraction_status='pending'. AI fill-in is Phase 8.
- Medicine log transitions only: Pending→Taken|TakenLate|Skipped; cron/later job may set Missed after 30 min. Elderly may confirm own dose; caregiver may confirm any dose in the space.
- SOS: POST creates emergency_alerts Active + alert_recipients for every Caregiver/Doctor member + notifications rows. Return the alert id.
- List endpoints paginate ?limit=20&before=id
- Bangla text must survive (utf8mb4). Include a test that stores "মেয়ে চশমা ড্রয়ারে রেখেছে" and reads it back identical.

ROUTES
Memories:
  POST   /api/memories
  GET    /api/memories
  GET    /api/memories/:id
  PATCH  /api/memories/:id   (owner or caregiver)
  DELETE /api/memories/:id   (caregiver/admin)
Medicines:
  GET    /api/medicines
  POST   /api/medicines              (caregiver)
  GET    /api/medicines/today        (elderly: own; caregiver: query elderly_id)
  POST   /api/medicine-logs/:id/confirm   { status: Taken|TakenLate|Skipped }
SOS:
  POST   /api/alerts/sos
  GET    /api/alerts
  POST   /api/alerts/:id/ack

Tests tests/test_domain.js: CRUD memory, utf8mb4 roundtrip, confirm dose, SOS creates recipients, elderly cannot create a medicine, caregiver from other space 403.

Do not call the Python engine yet. Leave // PHASE8 stubs in memory create comments.
```

### Done when

- আজকের ওষুধ লিস্ট আসে
- SOS করলে caregiver-এর space-এ অ্যালার্ট রো পড়ে
- বাংলা মেমোরি রাউন্ডট্রিপ টেস্ট পাস

---

# PHASE 5 — Flutter: থিম, লগইন, রোল রাউটার

Elderly স্ক্রিন “কিউট স্বাস্থ্য অ্যাপ” হবে না। দিক: শান্ত, ক্লিনিক-নয়, ঘরের আলো — বড় টাইপ, কম কার্ড, এক স্ক্রিনে এক কাজ। Inter/Source Sans নয় যদি ডিফল্ট লাগে; বাংলা সমর্থন আছে এমন ফন্ট (যেমন Noto Sans Bengali + একটা humanist sans)। ব্যাকগ্রাউন্ড অফ-হোয়াইট ক্রিম ক্লিশে এড়াও; হালকা ওয়ার্ম পেপারের বদলে **কুল মিস্ট গ্রে + ডিপ টিল** (care / water / morning) — terracotta AI-default নয়।

### You do

```bat
cd D:\Project\caremind\caremind_v2\apps\mobile
flutter pub add http provider flutter_secure_storage google_fonts intl
```

API বেস URL এমুলেটরে: `http://10.0.2.2:4000` (হোস্ট মেশিনের localhost)। ফোনে হোস্টের LAN IP।

### Prompt — paste this

```
CareMind Phase 5: Flutter shell. Project apps/mobile.

CONTEXT
- Talks to Express at API_BASE. Android emulator default http://10.0.2.2:4000 — put in a config class, overridable.
- Auth: POST /api/auth/login, store access+refresh in flutter_secure_storage, attach Bearer.
- After login, GET /api/me and route:
  Elderly → /elderly/home
  Caregiver → /caregiver/home
  Doctor → /doctor/home (placeholder scaffold)
  Admin → /admin/home (placeholder scaffold)
- Visual: elderly-first. Cool mist grey background #E8EEF2, ink #16323C, teal action #2E7D8C, danger SOS #B5502A. Huge type for elderly (title 28–32, body 20). Caregiver can be denser.
- Bangla+English copy. Login title: "CareMind" subtitle "মনে রাখি, দেখাশোনা করি".
- No default Material counter leftover. No terracotta, no glassmorphism, no identical rounded shadow cards everywhere.
- Offline: if login fails with socket error, show "সার্ভার পাওয়া যায়নি" and the URL you tried — never a generic "something went wrong".

TASK
1. lib/config.dart, api_client.dart (refresh-once on 401), auth_state.dart
2. Screens: splash, login, elderly/home placeholder (3 big buttons: জিজ্ঞাসা করুন / মনে রাখুন / ওষুধ), caregiver/home placeholder, doctor/admin placeholders
3. SOS is NOT wired yet but reserve a red circular button position on elderly home
4. Run flutter analyze equivalent: at least dart syntax clean. Do not add speech packages yet.

Give me the exact flutter run command for an Android emulator.
```

### Done when

- Emulator-এ `rahim@caremind.app` / `password123` লগইন → বড় তিন বাটনের হোম
- `nira@caremind.app` → caregiver হোম
- ভুল পাসওয়ার্ডে বাংলা এরর

---

# PHASE 6 — Elderly অ্যাপ (আসল ব্যবহার)

### Prompt — paste this

```
CareMind Phase 6: Elderly flows in Flutter. apps/mobile. API already has memories, today-meds, SOS, login.

SCREENS (match the prototype, keep one job per screen)
1. Home — greeting by first name, today's next medicine card (time + name), 3 actions, SOS.
2. Ask — text field + mic button. Mic uses speech_to_text. On submit POST we will use /api/ask in Phase 8; FOR NOW POST /api/memories?q= is wrong. Instead: call GET /api/memories?search= and show the best keyword match as a TEMPORARY answer, labelled "সাধারণ খোঁজ (AI পরে যুক্ত হবে)". Do not fake an LLM.
3. Record memory — text or speech_to_text → POST /api/memories { raw_text } → confirm screen showing raw text (extracted fields will be empty until Phase 8) → Save.
4. Medicines today — list from GET /api/medicines/today, each row Taken / পরে খাব / Skip. Confirm hits POST /api/medicine-logs/:id/confirm.
5. Timeline — GET /api/memories reverse chrono, big dates.
6. SOS confirm sheet — "সাহায্য চাইবেন?" then POST /api/alerts/sos. Success: "আপনার পরিবারকে জানানো হয়েছে".

Add packages: speech_to_text, flutter_tts, permission_handler.
AndroidManifest: RECORD_AUDIO, INTERNET. For Android 13+ nothing extra for mic if using speech_to_text's docs — follow current plugin README, don't guess permissions.

Accessibility: min 48x48 tap targets, don't rely on color alone for Taken vs Missed (icon + text).

Copy is Bangla-first on these screens.

After implementation, list every API call and the AndroidManifest diffs.
```

### You do after code

`flutter pub get` তারপর আসল ফোনে মাইক টেস্ট (এমুলেটরে speech_to_text প্রায়ই ফেল করে)।

### Done when

- মেমোরি টাইপ করে সেভ → টাইমলাইনে বাংলা দেখা যায়
- ওষুধ Taken চাপলে লিস্ট আপডেট
- SOS-এ caregiver API-তে অ্যালার্ট পড়ে (phpMyAdmin বা caregiver স্ক্রিন ফেজ ৭)

---

# PHASE 7 — Caregiver অ্যাপ

### Prompt — paste this

```
CareMind Phase 7: Caregiver Flutter screens.

Home dashboard cards (real numbers from API, not placeholders):
- Today's doses: taken / pending / missed  (compute from GET /api/medicines/today)
- Open alerts count
- Latest 3 memories
- Member names

Screens:
- Elderly detail (profile + care level)
- Medicine manager: add medicine, add schedule times, see logs
- Memory bank: list, edit category (enum of 10), delete
- Alerts: list SOS + (later) confusion; ack button
- Add reminder: for now a structured form (title, time, repeat). Free-text AI parse is Phase 8 module 3.
- Members: list only

Doctor-looking widgets stay out. This is family, not a hospital EHR — dense but human.

If an endpoint is missing, ADD it in the Express server in the same change (don't stub fake numbers in the UI). Then add a test in tests/test_domain.js.

Caregiver must not see another care_space's dashboard — send a token from a second family in a widget test or API test.
```

### Done when

- Nira লগইন করে আজকের ডোজ কাউন্ট দেখে যা Rahim-এর সিডেড ডেটার সাথে মিলে
- নতুন ওষুধ অ্যাড → Rahim-এর today লিস্টে আসে
- SOS অ্যাক আসে

---

# PHASE 8 — Python AI ইঞ্জিন + Node ব্রিজ

এটা ক্যাপস্টোনের মেরুদণ্ড। UI সুন্দর হলেও এই ফেজ ছাড়া ডিফেন্স দুর্বল।

পাইপলাইন (প্রস্তাবের ফ্লোচার্ট):

```
voice/text
  → intent: TF-IDF + Logistic Regression
  → route:
       New memory → spaCy NER → Random Forest category → MiniLM embed → MySQL (+ FAISS if available)
       Question  → MiniLM query → BM25 + FAISS hybrid → cosine rank → template NLG
       Med/routine → rules
       Emergency → already handled in Node
  → behaviour / confusion later (Phase 9)
```

মডেল: `paraphrase-multilingual-MiniLM-L12-v2`

Grounded Q&A নিয়ম: উত্তর **শুধু** স্টোর করা মেমোরি থেকে। টেমপ্লেটের বাইরে বাক্য বানাবে না। ম্যাচ না থাকলে abstain — এটা সাকসেস, ফেইলিউর না।

### Prompt — paste this

```
CareMind Phase 8: Hybrid AI engine. ai_engine/ + server bridge.

NON-NEGOTIABLES
- No cloud LLM. No OpenAI client.
- Embedding model: sentence-transformers paraphrase-multilingual-MiniLM-L12-v2 (384-d).
- Intent: TF-IDF + Logistic Regression (sklearn). Train on a small labeled set you create: ai_engine/data/intents.jsonl covering memory_new, question, medication, emergency, chitchat in Bangla and English.
- NER: spaCy. If bn_core is unavailable, use a multilingual model and a Bangla gazetteer list (people/objects) you ship in data/gazetteer.json. Document the fallback.
- Category: Random Forest on TF-IDF of memory text → the 10-category enum. Train on data/categories.jsonl.
- Retrieval: BM25 (rank-bm25) over memories in that care_space PLUS FAISS IndexFlatIP if the index file exists; else BM25-only with retrieved_by='BM25'. Hybrid score stored later in ai_question_matches (table may not exist yet — write matches into a JSON log AND a new table migration db/schema_phase8.sql with ai_questions + ai_question_matches including bm25_score, cosine_score, retrieved_by ENUM('BM25','FAISS','Both'), hybrid_score, rank_position).
- NLG: template only. Examples:
  FOUND: "{object} রাখা আছে {location}-এ। {date} তারিখে {person} রেখেছিলেন।"
  NOT_FOUND: "এই তথ্য আমার কাছে নেই। নতুন করে বলে রাখুন।"
  Never invent a location.
- Node server/aiClient.js: POST http://127.0.0.1:5050/... with timeout 8s. On connection error, fall back to existing keyword search and set header X-AI-Fallback: 1. NEVER swallow the error without logging.
- Port 5050 everywhere: .env.example, start_all.bat, Python, Node default. Add tests/test_contracts.js that reads .env.example and asserts AI_ENGINE_URL port == 5050 and equals the default in config.js.

FLASK ROUTES
  GET  /health
  POST /v1/understand     { text } → { category, entities[], reminder_flag }
  POST /v1/ask            { care_space_id, question, memories_snapshot? }
                          engine may query MySQL directly with a read-only URL
  POST /v1/embed          { text } → { vector: number[384] }  (for Node to store)
  POST /v1/remind-parse   { text } → { title, when_iso, rrule? } rule-based

NODE ROUTES to add
  POST /api/ask           elderly+caregiver → engine, persist ai_questions
  POST /api/memories      after insert, call /v1/understand + /v1/embed; if engine down, leave pending

TESTS
  tests/test_engine_isolation.js: with AI down, ask still 200 with abstain or keyword + X-AI-Fallback
  tests/test_grounding.js: question whose answer is not in DB must abstain (no fabricated location)
  Python pytest: intent on 10 held-out lines, embedding dim==384

Write requirements.txt pinned reasonably (flask, numpy, scikit-learn, sentence-transformers, faiss-cpu, rank-bm25, spacy). First-run model download is expected (~470MB). Document that in README.

Do not train Random Forest on empty data — ship the jsonl files with at least 80 examples per task, Bangla+English mixed.
```

### You run

প্রথমবার মডেল ডাউনলোড হবে, সময় লাগবে। `GET /health` এ `model_loaded: true` না আসা পর্যন্ত Flutter থেকে Ask চাপবে না।

### Done when

- প্রশ্ন: “চশমা কোথায়?” → ড্রয়ার (সিডেড মেমোরি) টেমপ্লেট উত্তর
- প্রশ্ন: “আমার পাসপোর্ট কোথায়?” (নেই) → “এই তথ্য আমার কাছে নেই”
- Python বন্ধ করে Ask → অ্যাপ ক্র্যাশ নয়, ফলব্যাক হেডার
- `.env.example` পোর্ট টেস্ট পাস

---

# PHASE 9 — Confusion detection + daily summary

### Prompt — paste this

```
CareMind Phase 9: Module 4 and 5.

Confusion
- On every POST /api/ask, TF-IDF the question, compare to question_topics centroid for that care_space (cosine).
- Same topic count in rolling 24h. If count >= 3: insert confusion_events, notify caregivers.
- Precision matters more than recall. Do not flag two different topics (medicine time vs glasses).
- Schema: db/schema_phase9.sql with question_topics, confusion_events, daily_summaries, behavior_analyses, ai_model_registry.

Daily summary
- Job POST /api/cron/daily-summary (protect with CRON_SECRET) or a scripts/run_daily_summary.js to be run by Task Scheduler.
- Template NLG from: medicine_logs of that day, routine if any, confusion_events, SOS, memory count.
- Example tone: "আজ ৫টার মধ্যে ৪টা রুটিন শেষ। সকালের ওষুধ ২৫ মিনিট দেরিতে। হাসপাতাল রিপোর্ট নিয়ে দুবার জিজ্ঞেস করেছেন।"
- Store in daily_summaries. Caregiver screen already has a slot — bind it.

Flutter: caregiver Alerts show confusion rows; Daily summary screen reads GET /api/summaries/today.

Tests: inject 3 paraphrases of "where are my glasses" → one confusion_event; 2 times → none. Summary contains the late-medicine fact you insert in the test DB.
```

### Done when

- একই প্রশ্ন ৩বার (ভিন্ন বাক্য) → Nira-এর অ্যালার্ট
- সামারি স্ক্রিনে সিডেড “late” ওষুধের কথা আছে, হালুসি নেই

---

# PHASE 10 — Admin + Doctor

### Prompt — paste this

```
CareMind Phase 10: Admin and Doctor.

Doctor (read-only)
- Flutter doctor home: adherence % last 7 days, confusion count, last SOS, memory count. No edit buttons.
- GET /api/doctor/overview — role Doctor only, scoped to memberships.
- Optional notes: POST /api/doctor/notes if schema has doctor_notes; otherwise skip writes entirely this phase.

Admin
- User list, disable user, system_logs viewer, issue_reports list, ai_prompt_templates CRUD (the templates the NLG uses — editing them is allowed, free-form model prompts that could hallucinate are not).
- Admin cannot open /api/memories of a random space unless they impersonate via a dedicated, audited route — default deny.

Add db/schema_phase10.sql only for missing tables: doctor_notes, reports, ai_prompt_templates, system_logs, audit_logs, issue_reports.

Audit: every admin action inserts audit_logs.

Keep UI calmer than elderly — denser tables, still the same teal/ink palette, not a different product.
```

### Done when

- Doctor টোকেনে মেমোরি DELETE ৪০৩
- Admin ইউজার ডিসেবল → সেই ইমেইল লগইন ফেল
- audit_logs-এ রো পড়ে

---

# PHASE 11 — টেস্ট, ডেমো, পলিশ

### Prompt — paste this

```
CareMind Phase 11: make it demoable.

1. scripts/start_all.bat starts MySQL check, Node :4000, Flask :5050, prints the demo accounts.
2. tests/run_tests.bat runs node --test and pytest, prints ONE banner line "assertions=N suites=M" computed from the runners, not a hardcoded number.
3. Demo script docs/DEMO.md — 4 minute path:
   Rahim login → ask glasses → not-found passport → record a new memory → ask it back → take morning medicine → SOS
   then Nira login → see SOS, see summary, ack alert
4. PDF export of last 7 days adherence for doctor (PDFKit or similar) GET /api/reports/adherence.pdf
5. flutter_tts reads the Ask answer aloud on elderly (toggle on home).
6. Fix any X-AI-Fallback silent case: if fallback rate > 0 in a session, caregiver dashboard shows "AI engine offline".
7. Take inventory of 26 feature-spec items: Implemented / Partial / Out of scope (IoT). Honest table in docs/FEATURE_STATUS.md — do not mark Implemented unless an API+UI path exists. Count by grepping routes, not from memory.

Also add FAISS build script ai_engine/build_index.py that fills vector_indexes + faiss_id with UNIQUE(index_id, faiss_id) — not unique faiss_id alone.
```

### Demo accounts (সিড)

| ইমেইল | পাসওয়ার্ড | রোল |
|---|---|---|
| rahim@caremind.app | password123 | Elderly |
| nira@caremind.app | password123 | Caregiver |
| dr.kamal@caremind.app | password123 | Doctor |
| admin@caremind.app | password123 | Admin |

ডিফেন্সের আগে প্রতিবার `tests\run_tests.bat` চালাও। ব্যানারের সংখ্যা আগের রানের সাথে না মিললে রিগ্রেশন।

---

## ৫. প্রতিদিনের কাজের ছক (যদি এক ফেজ এক দিন না হয়)

| দিন | কাজ |
|---|---|
| ১ | Phase 0–1, health চেক |
| ২ | Phase 2 schema+seed verify |
| ৩ | Phase 3 auth+isolation test |
| ৪ | Phase 4 domain API |
| ৫–৬ | Phase 5–6 Flutter elderly |
| ৭ | Phase 7 caregiver |
| ৮–১০ | Phase 8 AI (মডেল ডাউনলোড + ট্রেইন + grounding test) |
| ১১ | Phase 9 confusion+summary |
| ১২ | Phase 10 admin/doctor |
| ১৩ | Phase 11 demo rehearsal |
| ১৪ | বাফার / বাগ |

AI ফেজ ৩ দিন ধরো — MiniLM প্রথম রান + ডেটা লেবেল এখানেই আটকায়।

---

## ৬. API সারসংক্ষেপ (ফেজ শেষে যা থাকবে)

```
POST /api/auth/login|refresh|logout|register
GET  /api/me
GET  /api/care-spaces/current[/members]
POST /api/memories   GET /api/memories  GET/PATCH/DELETE /api/memories/:id
POST /api/ask
GET  /api/medicines  POST /api/medicines  GET /api/medicines/today
POST /api/medicine-logs/:id/confirm
POST /api/alerts/sos  GET /api/alerts  POST /api/alerts/:id/ack
GET  /api/summaries/today
GET  /api/doctor/overview
GET  /api/reports/adherence.pdf
```

Flask: `/health` `/v1/understand` `/v1/ask` `/v1/embed` `/v1/remind-parse`

---

## ৭. আগের প্রজেক্ট থেকে যে ভুলগুলো আর করবে না

1. **পোর্ট মিসম্যাচ** — `.env.example` 5001, কোড 5050 → ইঞ্জিন মৃত, ফলব্যাক চুপচাপ। কন্ট্রাক্ট টেস্ট বাধ্যতামূলক।
2. **হাতে লেখা bcrypt** — ৬০ ক্যারেক্টার নকল হ্যাশ। সবসময় `bcrypt.hash` স্ক্রিপ্ট।
3. **`req.row` অ্যাসাইন করে আবার SELECT** — middleware-এর কাজ নষ্ট।
4. **admin-কে `care_space_members`-এ সিড** — গ্লোবাল অ্যাডমিন টেন্যান্ট মেম্বার নয়।
5. **English-only MiniLM** — Bangla কোয়েরি ভাঙবে। multilingual L12-v2।
6. **FAISS `faiss_id` UNIQUE** — দ্বিতীয় ইনডেক্সের ০ রিজেক্ট হবে। কম্পোজিট ইউনিক।
7. **ক্লাউড LLM দিয়ে “সহজ করে” উত্তর** — groundedness নষ্ট, প্রস্তাবের সাথে বিরোধ।
8. **দাবি করার আগে ফাইল না খোলা** — টেস্ট কাউন্ট মনে করে লিখো না, রান করে পড়ো।

---

## ৮. কমন এরর

**Emulator API connection refused**  
`localhost:4000` এমুলেটরের নিজের লুপব্যাক। ব্যবহার করো `http://10.0.2.2:4000`।

**MySQL `ER_NOT_SUPPORTED_AUTH_MODE`**  
XAMPP MariaDB vs caching_sha2। `mysql2` দিয়ে ঠিকমতো user প্লাগইন চেক; দরকার হলে `ALTER USER 'root'@'localhost' IDENTIFIED WITH mysql_native_password BY '';`

**FAISS / torch ইনস্টল ব্যর্থ Windows-এ**  
`faiss-cpu` হুইল না পেলে Phase 8 BM25-only দিয়ে এগোও, `retrieved_by='BM25'` রাখো, FAISS পরে। ডিফেন্সে hybrid বলতে গেলে FAISS লাগবে — WSL2 বা conda-forge দিয়ে আলাদা করে তোলো।

**speech_to_text এমুলেটরে নীরব**  
আসল ফোন। Manifest-এ `RECORD_AUDIO`।

**MiniLM ডাউনলোড টাইমআউট**  
একবার হোস্ট মেশিনে `huggingface` ক্যাশ হলে অফলাইনে চলে। প্রথম রান নেট ছাড়া নয়।

**Bangla গরবাজ**  
কানেকশন স্ট্রিংয়ে charset `utf8mb4`। টেবিল collation `utf8mb4_unicode_ci`। Node `charset: 'utf8mb4'`।

---

## ৯. থিসিস / ডিফেন্সে কী দেখাবে

১ মিনিট সমস্যা: রিমাইন্ডার অ্যাপ জানে না কাজ হয়েছে কিনা, প্রশ্নের উত্তর পারে না।  
২ মিনিট Rahim: চশমা খুঁজে পাওয়া, পাসপোর্ট abstain, ওষুধ Taken, SOS।  
১ মিনিট Nira: অ্যালার্ট, সামারি, grounded match টেবিল (`ai_question_matches`) phpMyAdmin-এ দেখানো — এটাই প্রমাণ উত্তর হালুসি নয়।  
৩০ সেকেন্ড: ইঞ্জিন বন্ধ করে আবার Ask — সিস্টেম বাঁচে, “AI offline” দেখায়।

বাক্য যা মুখস্থ রাখবে: *template-bounded generation makes fabrication architecturally impossible; honest abstention is a success metric.*

---

## ১০. এখনই করো (আজকের ৩০ মিনিট)

1. Phase 0-এর ফোল্ডার বানাও
2. `flutter doctor` পরিষ্কার করো
3. XAMPP MySQL Start
4. Phase 1-এর প্রম্পট নতুন চ্যাটে পেস্ট করো

আটকে গেলে চ্যাটে লিখো শুধু: **“Phase N, এই এরর”** + লগ। পুরো গাইড আবার চেয়ো না — সেই ফেজের `Done when` দিয়ে ডিবাগ করব।
