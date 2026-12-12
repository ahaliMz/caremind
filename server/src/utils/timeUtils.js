function parseTzOffset(raw, fallback = 360) {
  if (raw === undefined || raw === null || raw === '') return fallback;
  const n = Number(raw);
  // Real UTC offsets range from -12:00 to +14:00; anything else is bad input.
  if (!Number.isFinite(n) || n < -720 || n > 840) return fallback;
  return Math.trunc(n);
}

/**
 * Accepts "9:05", "09:05", "09:05:00", "9:05 PM", "21:15" and returns "HH:MM"
 * (24h), or null when the value is not a real clock time.
 */
function normalizeTimeOfDay(raw) {
  const match = String(raw || '').trim().match(/^(\d{1,2}):(\d{2})(?::\d{2})?(?:\s*(AM|PM))?$/i);
  if (!match) return null;
  let h = parseInt(match[1], 10);
  const m = parseInt(match[2], 10);
  const ampm = match[3] ? match[3].toUpperCase() : null;
  if (ampm && (h < 1 || h > 12)) return null;
  if (ampm === 'PM' && h < 12) h += 12;
  if (ampm === 'AM' && h === 12) h = 0;
  if (h < 0 || h > 23 || m < 0 || m > 59) return null;
  return `${String(h).padStart(2, '0')}:${String(m).padStart(2, '0')}`;
}

const REPEAT_TYPES = ['daily', 'weekly', 'once'];

function getLocalDayBounds(tzOffsetMinutes = 360) {
  const offsetMs = tzOffsetMinutes * 60 * 1000;
  const localNow = new Date(Date.now() + offsetMs);
  const y = localNow.getUTCFullYear();
  const m = localNow.getUTCMonth();
  const d = localNow.getUTCDate();
  const localDateStr = `${y}-${String(m + 1).padStart(2, '0')}-${String(d).padStart(2, '0')}`;
  const startUtcMs = Date.UTC(y, m, d, 0, 0, 0) - offsetMs;
  const endUtcMs = startUtcMs + 24 * 60 * 60 * 1000;
  const fmt = (ms) => new Date(ms).toISOString().slice(0, 19).replace('T', ' ');
  return { localDateStr, startUtcSql: fmt(startUtcMs), endUtcSql: fmt(endUtcMs) };
}

function toUtcDateTimeSql(localDateStr, timeSql, tzOffsetMinutes = 360) {
  const [y, m, d] = localDateStr.split('-').map(Number);
  const [hh, mm, ss = 0] = String(timeSql).split(':').map(Number);
  const utcMs = Date.UTC(y, m - 1, d, hh, mm, ss) - tzOffsetMinutes * 60 * 1000;
  return new Date(utcMs).toISOString().slice(0, 19).replace('T', ' ');
}

module.exports = { parseTzOffset, getLocalDayBounds, toUtcDateTimeSql, normalizeTimeOfDay, REPEAT_TYPES };
