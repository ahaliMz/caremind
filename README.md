# CareMind: Local AI-Powered Digital Memory & Healthcare Assistant for the Elderly

**Capstone Project (CSE 498A)**  
**Department of Computer Science & Engineering**  
**Bangladesh University of Business and Technology (BUBT)**

---

## 📋 Abstract & Executive Summary

**CareMind** is an offline-first, privacy-preserving digital memory and assistive healthcare platform engineered specifically for elderly individuals experiencing cognitive decline, memory impairment, or early-stage dementia. Unlike applications that send personal data to public Large Language Models (LLMs), CareMind runs natural language understanding (NLU), entity recognition and semantic search in **its own AI engine**: no memory is sent to an outside AI company. The server and database run in the cloud (Render and TiDB Cloud), and general knowledge questions may look up the topic on Wikipedia.

### Key Highlights
- **Own AI engine**: embeddings (multilingual MiniLM, or a lightweight built-in embedder on the free cloud plan), TF-IDF classifiers and rules written for Bangla, without sending memories to third-party AI services.
- **Dynamic Dual-Language Support (বাংলা ও English)**: Full interactive bilingual support across all 15 screens with an instant, persistent language toggle (`[বাং / EN]`), making the application equally accessible to non-technical Bengali seniors and English-speaking clinicians.
- **Bangla Natural Language Processing**: Purpose-built training datasets and gazetteers for Bangla conversational queries, object locations, family relationships, and medicine reminders.
- **Strict Grounding & Zero Hallucination**: Employs a strict abstention protocol. If a requested memory is not confirmed in the local vector/relational index, the system explicitly abstains (*"এই তথ্য আমার কাছে নেই"*) rather than hallucinating false information.
- **Cognitive Confusion Detection**: Automatically tracks repeated questions within rolling time windows; detects disorientation patterns and flags alerts to family caregivers.
- **Multi-Role Healthcare Ecosystem**: Role-Based Access Control (RBAC) for elderly people, family caregivers and administrators in the app. Doctors use the API overview and the PDF report; they have no screens in the app yet.
- **Verified Stability**: 12 server test files, 305 Flutter tests and 161 scripted AI conversations (see `server/tests/ai_eval`).

---

## 🏛 System Architecture

```text
┌─────────────────────────────────────────────────────────────────────────────┐
│                       Flutter Cross-Platform Client                         │
│             (Android Release APK / iOS / Web Portal on Port 8080)            │
│  - Bangla Hind Siliguri Typography    - High-Contrast Accessible Design     │
│  - Voice/Text Question Interface       - One-Touch SOS Emergency Button      │
└──────────────────────────────────────┬──────────────────────────────────────┘
                                       │ REST API (Bearer JWT / JSON)
                                       ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                    Node.js & Express API Gateway (:4000)                    │
│  - Multi-Tenant Care Spaces           - BCrypt Authentication & Lockout     │
│  - Role-Based Access Control (RBAC)   - Audit Logging & Compliance Engine   │
│  - Confusion Detection Pipeline       - Daily Summary Generator             │
└──────────────────┬──────────────────────────────────────┬───────────────────┘
                   │ SQL (Connection Pool)                │ HTTP REST (:5050)
                   ▼                                      ▼
┌──────────────────────────────────────┐  ┌───────────────────────────────────┐
│     MySQL / MariaDB Database         │  │      Python AI Engine (:5050)     │
│  - UTF8MB4 Full Bengali Support      │  │  - FastEmbed Embedding Generator  │
│  - Relational Schemas (Core - Ph 10) │  │  - Bengali Intent & Category NLU  │
│  - Daily Summaries & Doctor Notes    │  │  - Offline Fallback Resiliency    │
└──────────────────────────────────────┘  └───────────────────────────────────┘
```

---

## 👥 Demo Accounts for Defense & Evaluation

The database is pre-seeded with realistic scenarios for evaluation. All test accounts share the standard password:

> **Default Password for All Demo Accounts:** `password123`

| Role | Email | Password | Primary Capabilities & Interfaces |
| :--- | :--- | :--- | :--- |
| **Elderly Patient** | `rahim@caremind.app` | `password123` | Voice/Text Q&A, Memory retrieval, Medicine intake checklist, One-touch Emergency SOS. |
| **Family Caregiver** | `nira@caremind.app` | `password123` | Care dashboard, Daily confusion alerts, Real-time SOS notices, Memory addition. |
| **Attending Doctor** | `dr.kamal@caremind.app` | `password123` | 7-day adherence charts, Clinical notes, Confusion trends, Read-only access. |
| **Administrator** | `admin@caremind.app` | `password123` | User lifecycle management, Security audit logs, System prompt template controls. |

---

## 🚀 One-Click Quick Start (Windows)

To start the complete environment (MySQL check, Python AI Engine, and Express API server) at once:

1. Ensure **XAMPP MySQL** is running on default port `3306`.
2. Double-click or execute:
   ```cmd
   scripts\start_all.bat
   ```
3. Run the mobile application or web portal:
   ```cmd
   cd apps\mobile
   flutter run -d chrome
   ```
   *(Or launch the Android release APK on an emulator or physical device).*

---

## 🛠 Manual Installation & Setup

### Prerequisites
- **Node.js**: v18.x or v20.x LTS
- **Python**: v3.11 to v3.14 with `pip`
- **Flutter SDK**: v3.22.x or higher
- **MySQL / MariaDB**: XAMPP or standalone server on port `3306`

### 1. Database Setup
Ensure MySQL is running, then run the automated initializer:
```bash
node scripts/setup_db.js
```
*(This creates the `caremind` database with `utf8mb4_unicode_ci` and loads all schemas & demo seed data automatically).*

### 2. Express API Server
```bash
cd server
npm install
npm run dev
```
*Server starts on `http://127.0.0.1:4000`.*

### 3. Python AI Engine
```bash
cd ai_engine
pip install -r requirements.txt
py -u app.py
```
*AI Engine starts on `http://127.0.0.1:5050`.*

### 4. Flutter Mobile & Web Client
```bash
cd apps/mobile
flutter pub get
flutter run
```

---

## 📱 Android Release APK

A production-ready release APK has been built and tested:
- **Location**: `apps/mobile/build/app/outputs/flutter-apk/app-release.apk`
- **To build a new APK**:
  ```bash
  cd apps/mobile
  flutter build apk --release
  ```

---

## 🧪 Comprehensive Automated Testing

The project maintains an integrated automated testing suite verifying API contracts, authentication, tenant isolation, medical adherence, confusion detection, grounded Q&A, and machine learning models.

### Run All Tests (Node + Python Pytest):
```bash
node tests/run_all.js
```
*Expected Result: `Final Result: ALL TESTS PASSED (assertions=97 suites=8)`*

### Run Mobile Unit Tests:
```bash
cd apps/mobile
flutter test
```
*Expected Result: `All tests passed!`*

---

## 📁 Repository Structure

```text
Caremind_app/
├── ai_engine/               # Python AI/NLU Engine (FastEmbed, classification, grounding)
│   ├── data/                # Training datasets (intents, categories, gazetteers)
│   ├── models_cache/        # Pre-trained joblib classifiers
│   ├── app.py               # REST microservice entrypoint (:5050)
│   ├── models.py            # AIModelManager implementation
│   └── test_engine.py       # Pytest unit tests
├── apps/
│   └── mobile/              # Flutter cross-platform mobile/web application
│       ├── lib/             # Flutter screens, widgets, theme, state management
│       ├── test/            # Widget and unit tests
│       └── android/         # Android native configuration and Gradle build files
├── db/                      # Database DDL schemas and seed scripts
│   ├── schema_core.sql              # Core tables (Users, care spaces, memories, medicines)
│   ├── schema_ai_qa.sql             # AI question answering & hybrid semantic matching
│   ├── schema_confusion_summary.sql # Confusion detection & daily summaries
│   ├── schema_doctor_admin.sql      # Doctor clinical notes, prompt templates & audit logging
│   └── seed_demo_data.sql           # Demo accounts and realistic sample records
├── docs/                    # Technical & Academic Documentation
│   ├── IMPLEMENTATION_GUIDE.md  # Detailed system architecture and phased milestones
│   ├── DEVELOPER_GUIDE.md       # API routing and development conventions
│   ├── FEATURE_STATUS.md        # Feature completion matrix
│   └── DEMO.md                  # Step-by-step viva & defense demonstration script
├── scripts/                 # Utility automation scripts
│   ├── setup_db.js          # All-in-one database initialization script
│   ├── start_all.bat        # Windows one-click service launcher
│   └── run_daily_summary.js # Scheduled summary runner
├── server/                  # Node.js Express API server (:4000)
│   ├── src/                 # Controllers, middleware, database connection
│   └── tests/               # Automated integration and regression test suites
├── tests/                   # Unified test runners
│   ├── run_all.js           # Multi-stack test orchestrator
│   └── run_tests.bat        # Windows batch test runner
├── setup_db.js              # Root wrapper for database setup
├── .gitignore               # Comprehensive multi-stack ignore rules
└── README.md                # Academic project overview & instructions
```

---

## 🔒 Ethical & Privacy Considerations

1. **Elderly-Centric UX**: Large font scale (minimum 16sp), high-contrast palette adhering to WCAG AAA standards, Bengali Hind Siliguri typography, and simplified touch targets.
2. **Data Minimization & Sovereignty**: All inference occurs locally on the caregiver/home host. No voice clips or confidential health records are sent to public cloud AI vendors.
3. **Fail-Safe Medication Protocol**: AI answers regarding medication strictly reference doctor-approved prescription entries stored in the verified SQL database.

---

## 🎓 Academic Submission Details
- **Course**: CSE 498A (Capstone Project)
- **Institution**: Bangladesh University of Business and Technology (BUBT)
- **Project Title**: CareMind — Local AI-Powered Digital Memory & Healthcare Assistant
