const config = require('./config');

const AI_BASE = (config.aiEngineUrl || 'http://127.0.0.1:5050').trim().replace(/\/+$/, '');
const TIMEOUT_MS = 15000;

async function postAI(path, body) {
  try {
    const response = await fetch(`${AI_BASE}${path}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(body),
      signal: AbortSignal.timeout(TIMEOUT_MS)
    });
    if (!response.ok) {
      console.error(`[AI Engine] ${path} returned HTTP ${response.status}`);
      return { success: false, status: response.status, error: `HTTP ${response.status}`, fallback: true };
    }
    const data = await response.json();
    return { success: true, ...data, fallback: false };
  } catch (err) {
    console.error(`[AI Engine Error] Failed calling ${path}:`, err.message);
    return { success: false, error: err.message, fallback: true };
  }
}

async function getHealth() {
  try {
    const response = await fetch(`${AI_BASE}/health`, {
      method: 'GET',
      signal: AbortSignal.timeout(TIMEOUT_MS)
    });
    if (!response.ok) return { ok: false, model_loaded: false };
    return await response.json();
  } catch (err) {
    console.error('[AI Engine Health Error]:', err.message);
    return { ok: false, model_loaded: false, error: err.message };
  }
}

const aiClient = {
  health: getHealth,
  understand: (text) => postAI('/v1/understand', { text }),
  ask: (careSpaceId, question, memoriesSnapshot = []) =>
    postAI('/v1/ask', { care_space_id: careSpaceId, question, memories_snapshot: memoriesSnapshot }),
  embed: (text) => postAI('/v1/embed', { text }),
  remindParse: (text) => postAI('/v1/remind-parse', { text }),
  detectConfusion: (question, recentQuestions = []) =>
    postAI('/v1/detect-confusion', { question, recent_questions: recentQuestions })
};

module.exports = aiClient;
