const crypto = require('crypto');
const jwt = require('jsonwebtoken');
const config = require('../config');

const ACCESS_TTL_SECONDS = 15 * 60;

/**
 * Every token carries a `typ` claim so a long-lived refresh token can never be
 * replayed as an API access token (and vice versa).
 * Tokens issued before this change have no `typ`; they are classified by lifetime
 * (access tokens lived 15 minutes, refresh tokens 7 days).
 */
function signAccessToken(userId) {
  return jwt.sign({ id: userId, typ: 'access' }, config.jwtSecret, { expiresIn: ACCESS_TTL_SECONDS });
}

function signRefreshToken(userId) {
  // jti keeps two refresh tokens issued in the same second distinct.
  return jwt.sign({ id: userId, typ: 'refresh', jti: crypto.randomUUID() }, config.jwtSecret, { expiresIn: '7d' });
}

/** Short-lived, single-path token for links opened outside the app (e.g. the PDF report). */
function signDownloadToken(userId, path) {
  return jwt.sign({ id: userId, typ: 'download', path }, config.jwtSecret, { expiresIn: 120 });
}

function lifetime(payload) {
  return Number(payload.exp || 0) - Number(payload.iat || 0);
}

function isAccessPayload(payload) {
  if (!payload || !payload.id) return false;
  if (payload.typ) return payload.typ === 'access';
  return lifetime(payload) <= ACCESS_TTL_SECONDS;
}

function isRefreshPayload(payload) {
  if (!payload || !payload.id) return false;
  if (payload.typ) return payload.typ === 'refresh';
  return lifetime(payload) > ACCESS_TTL_SECONDS;
}

function verify(token) {
  return jwt.verify(token, config.jwtSecret);
}

module.exports = {
  signAccessToken,
  signRefreshToken,
  signDownloadToken,
  isAccessPayload,
  isRefreshPayload,
  verify,
};
