# CareMind — 4-Minute Presentation & Defense Walkthrough Script

> The current demo steps, questions and answers are in [VIVA_GUIDE.md](VIVA_GUIDE.md).

**Project:** CareMind — AI-powered digital memory and care assistant for elderly people  
**Course:** CSE 498A Capstone, BUBT  
**Duration:** Exactly 4 Minutes  
**Key Principle to State:** *"Template-bounded generation makes fabrication architecturally impossible; honest abstention is a success metric."*

---

## Pre-Demo Checklist (1 Minute Before Presentation)
1. Start XAMPP MySQL.
2. Double-click `scripts\start_all.bat` (Port 4000 & 5050 will launch).
3. Connect emulator or Android device and run the Flutter mobile app.

---

## 4-Minute Walkthrough Flow

### Part 1: Problem & Architecture Hook (0:00 - 0:45)
- **Speaker:** *"Traditional reminder apps only sound an alarm, but they don't know whether the elderly person actually took the medicine, and they cannot answer daily life questions. CareMind is a local AI-powered assistant designed for elderly people and their caregivers without relying on cloud LLMs."*
- **Architecture Highlight:** Local MiniLM (384-dim multilingual embeddings), TF-IDF + Logistic Regression, and strictly template-bounded generation guaranteeing zero hallucination.

---

### Part 2: Elderly Experience — Rahim (0:45 - 2:30)
*Login as:* `rahim@caremind.app` / `password123`

1. **Grounded Memory Retrieval (Glasses):**
   - Tap **"কিছু জিজ্ঞেস করুন (Ask)"**.
   - Speak or Type: `চশমা কোথায়?`
   - **Result:** *"চশমা রাখা আছে ড্রয়ার-এ। মেয়ে রেখেছিলেন।"*
   - **Defense Point:** Point out grounded retrieval from seeded database memories.

2. **Honest Abstention (Zero Hallucination):**
   - In Ask, type: `আমার পাসপোর্ট কোথায়?`
   - **Result:** *"এই তথ্য আমার কাছে নেই। নতুন করে বলে রাখুন।"*
   - **Defense Point:** Emphasize that because the passport location is not in the database, the system abstains instead of inventing a fabricated answer.

3. **Record a New Memory & Ask Back:**
   - Tap **"স্মৃতি জমা রাখুন (Record Memory)"**.
   - Input: `আলমারির উপরের তাকে দলিল রাখা আছে`
   - Save memory. The local AI engine classifies it as `Document Location`.
   - Go back to Ask: `দলিল কোথায়?`
   - **Result:** *"দলিল রাখা আছে আলমারির উপরের তাক-এ।"*

4. **Medicine Compliance Confirmation:**
   - Tap **"আজকের ওষুধ (Medicines Today)"**.
   - Tap **"খেয়েছি (Take)"** for the morning dose (Napa Extra).
   - Dose changes from **Pending** to **Taken** with timestamp recorded.

5. **Emergency SOS Alert:**
   - Tap the prominent red **"জরুরি সাহায্য (SOS)"** button.
   - Confirm SOS. The app plays confirmation and records an emergency event.

---

### Part 3: Caregiver Oversight — Nira (2:30 - 3:30)
*Logout and Login as:* `nira@caremind.app` / `password123`

1. **Emergency & Confusion Alerts Screen:**
   - Tap **"অ্যালার্ট (Alerts)"**.
   - Caregiver sees the active **Emergency SOS** triggered by Rahim.
   - Tap **"গৃহীত / সমাধান (Acknowledge)"** to resolve.

2. **Daily AI Care Summary:**
   - On the caregiver home dashboard, observe the **AI Daily Care Summary**:
   - *"আজ ৩টির মধ্যে ১টি ওষুধ সম্পন্ন হয়েছে। সকালের ওষুধ গ্রহণ সম্পন্ন। হাসপাতাল রিপোর্ট নিয়ে প্রশ্ন করা হয়েছে।"*
   - Completely generated on-the-fly via template NLG from verified logs.

3. **Memory Bank Review:**
   - Open **"মেমোরি ব্যাংক (Memory Bank)"** to review the newly recorded document memory.

---

### Part 4: Doctor, Admin & Offline Resilience (3:30 - 4:00)
1. **Clinical Adherence Report:**
   - As Nira, open **Report** on the dashboard.
   - View the 7-day adherence score and open the PDF for the doctor.

2. **Local AI Engine Isolation (Resilience Demo):**
   - Close the Python AI Engine window.
   - Perform an Ask query on the app.
   - App does **not** crash; it gracefully falls back with `X-AI-Fallback: true` and shows *"AI engine offline"*.

---

## Demo Accounts Reference Table
| Role | Email | Password | Primary Feature |
|---|---|---|---|
| **Elderly** | `rahim@caremind.app` | `password123` | Large Button UI, Ask Q&A, Memory Record, Medicine Take, SOS |
| **Caregiver** | `nira@caremind.app` | `password123` | Dashboard, Daily Care Summary, SOS & Confusion Alerts, Memory Bank |
| **Doctor** | `dr.kamal@caremind.app` | `password123` | 7-Day Adherence %, Clinical Notes, PDF Adherence Report |
| **Admin** | `admin@caremind.app` | `password123` | User Enable/Disable, Audit Logs, NLG Prompt Templates Editor |
