# CareMind AI-powered Memory & Care Assistant

## Stack
- Mobile: Flutter
- API: Node.js + Express
- AI Engine: Python Flask
- Database: MySQL (XAMPP, InnoDB)

## Ports
- API: 4000
- AI Engine: 5050
- MySQL: 3306

## Role Names
- Elderly
- Caregiver
- Doctor
- Admin

## Non-negotiables
- No Firebase, cloud LLMs, UUID primary keys, or IoT.
- Tenant root is `care_spaces`. Almost every domain table will have `care_space_id`.
- Embedding model: `paraphrase-multilingual-MiniLM-L12-v2`.
- TTS in app: `flutter_tts`. STT in app: `speech_to_text`. Python `pyttsx3` is engine-only.

## Folder Map
- `apps/mobile`: Flutter app
- `server`: Express API
- `ai_engine`: Python Flask AI engine
- `db`: SQL schemas and seed files
- `docs`: Documentation and notes
- `scripts`: Utility scripts

## How to run
1. Start XAMPP (MySQL).
2. Run `scripts\start_all.bat`.
3. Connect emulator and run Flutter app.
