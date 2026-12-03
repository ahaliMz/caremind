function parseTzOffset(raw, fallback = 360) {
  const n = Number(raw);
  return Number.isFinite(n) ? parseInt(raw, 10) : fallback;
}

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

module.exports = { parseTzOffset, getLocalDayBounds, toUtcDateTimeSql };
