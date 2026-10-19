# CareMind Database Setup Guide

### Method 1: Automated Setup (Recommended)
Ensure MySQL is running on port 3306 (e.g. via XAMPP), then run:
```bash
node scripts/setup_db.js
```
*(or run `node setup_db.js` from the project root)*

This script automatically recreates the database with `utf8mb4_unicode_ci` and applies all schemas in order:
1. `schema_core.sql` (Core: Users, care spaces, memories, medicines, alerts)
2. `schema_ai_qa.sql` (AI Q&A: Questions, hybrid BM25/Cosine match scoring)
3. `schema_confusion_summary.sql` (Confusion tracking, behavior analyses, daily summaries)
4. `schema_doctor_admin.sql` (Clinical doctor notes, reports, prompt templates, audit logs)
5. `seed_demo_data.sql` (Demo accounts, baseline memories, medicine schedules)

---

### Method 2: Manual Import (phpMyAdmin)
1. Open XAMPP Control Panel and start MySQL.
2. Go to phpMyAdmin: `http://localhost/phpmyadmin`.
3. Create a new database named `caremind` with collation `utf8mb4_unicode_ci`.
4. Import SQL files in sequence:
   - `schema_core.sql`
   - `schema_ai_qa.sql`
   - `schema_confusion_summary.sql`
   - `schema_doctor_admin.sql`
   - `seed_demo_data.sql`

