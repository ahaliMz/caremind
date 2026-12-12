const config = require('./config');

function getAIBase() {
  let raw = (config.aiEngineUrl || 'http://127.0.0.1:5050').trim().replace(/\/+$/, '');
  if (raw.includes('caremind-ai-8t8g')) {
    return 'https://caremind-ai-engine.onrender.com';
  }
  if (!raw.startsWith('http://') && !raw.startsWith('https://')) {
    if (raw.includes('.')) {
      raw = `https://${raw}`;
    } else {
      raw = `https://${raw}.onrender.com`;
    }
  }
  return raw;
}

const TIMEOUT_MS = 15000;

async function postAI(path, body) {
  const base = getAIBase();
  const headers = { 'Content-Type': 'application/json' };
  if (process.env.AI_ENGINE_SECRET) {
    headers['X-AI-Secret'] = process.env.AI_ENGINE_SECRET;
  }
  try {
    const response = await fetch(`${base}${path}`, {
      method: 'POST',
      headers,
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
  const base = getAIBase();
  try {
    const response = await fetch(`${base}/health`, {
      method: 'GET',
      signal: AbortSignal.timeout(TIMEOUT_MS)
    });
    if (response.ok) {
      return await response.json();
    }
  } catch (err) {
    console.error('[AI Engine Health Error]:', err.message);
  }

  // If primary base was not caremind-ai-engine and failed, try caremind-ai-engine
  if (!base.includes('caremind-ai-engine')) {
    try {
      const fbRes = await fetch('https://caremind-ai-engine.onrender.com/health', {
        method: 'GET',
        signal: AbortSignal.timeout(TIMEOUT_MS)
      });
      if (fbRes.ok) return await fbRes.json();
    } catch (_) {}
  }

  return { ok: false, model_loaded: false, tried_url: `${base}/health` };
}

const aiClient = {
  health: getHealth,
  understand: (text) => postAI('/v1/understand', { text }),
  ask: (careSpaceId, question, memoriesSnapshot = [], templates = null, lang = 'bn') =>
    postAI('/v1/ask', { care_space_id: careSpaceId, question, memories_snapshot: memoriesSnapshot, lang, ...(templates ? { templates } : {}) }),
  chat: (question, lang = 'bn') => postAI('/v1/chat', { question, lang }),
  embed: (text) => postAI('/v1/embed', { text }),
  remindParse: (text) => postAI('/v1/remind-parse', { text }),
  detectConfusion: (question, recentQuestions = [], tzOffsetMinutes = 360) =>
    postAI('/v1/detect-confusion', { question, recent_questions: recentQuestions, tz_offset_minutes: tzOffsetMinutes })
};

module.exports = aiClient;
