# CareMind AI evaluation

Two scripted conversations that check what the assistant answers **and** what it writes to the
database (memories, medicines, reminders, SOS alerts). They are slower than unit tests on
purpose: `/api/ask` allows 60 requests per minute, so the harness waits ~1.1 s per question.

| File | Cases | Purpose |
|---|---|---|
| `ai_eval_core.mjs` | 97 | Memory Q&A, hallucination traps, memory saving, medicines, reminders, safety/SOS, profile, small talk, health, knowledge, navigation, ask-back conversations |
| `ai_eval_heldout.mjs` | 47 | Different wording, typos, spoken numbers and multi-turn replies. Written after the core set and **not** used while tuning, to measure generalisation |

## Run

Each run needs a freshly seeded database (fixtures are added on top of `db/seed_demo_data.sql`):

```bash
node scripts/setup_db.js                 # reseed (local only)
cd server && npm start                   # API on :4000 (AI engine on :5050)
node tests/ai_eval/ai_eval_core.mjs      # then reseed again before the next set
node tests/ai_eval/ai_eval_heldout.mjs
```

Environment: `API_URL`, `MYSQL_HOST`, `MYSQL_PORT`, `MYSQL_USER`, `MYSQL_PASSWORD`, `MYSQL_DATABASE`.
Add `--verbose` to print every answer, `--only=mem_trap,askback` to run some categories.

## Results (2026-12-13, local TiDB + AI engine in LIGHT_AI/OFFLINE mode)

| Set | Before fixes | After fixes |
|---|---|---|
| Core | 64/80 (80%) | 97/97 (100%) |
| Held-out | 34/47 (72%) | 47/47 (100%) |

Hallucination traps (questions whose answer is not in memory): 1/5 answered honestly before,
10/10 after — the assistant says "এই তথ্য আমার কাছে নেই" and asks the person to tell it.
