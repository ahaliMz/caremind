const crypto = require('crypto');

// No 0/O/1/I/L so the code is easy to read aloud and type on a phone.
const ALPHABET = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
const CODE_LENGTH = 6;

/**
 * Family (care space) invite codes used to be `CARE-<sequential id>`, which anyone
 * could guess to join another family's care space. Codes are now random.
 */
function generateFamilyCode() {
  const bytes = crypto.randomBytes(CODE_LENGTH);
  let out = '';
  for (let i = 0; i < CODE_LENGTH; i++) out += ALPHABET[bytes[i] % ALPHABET.length];
  return `CARE-${out}`;
}

/** Normalizes user input ("care-ab12cd ", "CARE AB12CD") to "CARE-AB12CD"; null if malformed. */
function normalizeFamilyCode(raw) {
  const cleaned = String(raw || '').trim().toUpperCase().replace(/\s+/g, '').replace(/^CARE-?/, '');
  if (!/^[A-Z0-9]{6,12}$/.test(cleaned)) return null;
  // Purely numeric codes are the old guessable format and are no longer accepted.
  if (/^\d+$/.test(cleaned)) return null;
  return `CARE-${cleaned}`;
}

/** Creates a code that is not used by any other care space yet. */
async function createUniqueFamilyCode(db) {
  for (let attempt = 0; attempt < 8; attempt++) {
    const code = generateFamilyCode();
    const [rows] = await db.execute('SELECT id FROM care_spaces WHERE join_code = ? LIMIT 1', [code]);
    if (rows.length === 0) return code;
  }
  throw new Error('Could not allocate a unique family code');
}

/** Returns the care space's code, creating one if it is missing (older rows). */
async function getFamilyCode(db, careSpaceId) {
  if (!careSpaceId) return null;
  const [rows] = await db.execute('SELECT join_code FROM care_spaces WHERE id = ?', [careSpaceId]);
  if (rows.length === 0) return null;
  if (rows[0].join_code) return rows[0].join_code;
  const code = await createUniqueFamilyCode(db);
  await db.execute('UPDATE care_spaces SET join_code = ? WHERE id = ? AND join_code IS NULL', [code, careSpaceId]);
  const [again] = await db.execute('SELECT join_code FROM care_spaces WHERE id = ?', [careSpaceId]);
  return again[0]?.join_code || code;
}

/** Looks up a care space by invite code. */
async function findSpaceByFamilyCode(db, rawCode) {
  const code = normalizeFamilyCode(rawCode);
  if (!code) return { code: null, space: null };
  const [rows] = await db.execute('SELECT id, name, join_code FROM care_spaces WHERE join_code = ? LIMIT 1', [code]);
  return { code, space: rows[0] || null };
}

module.exports = {
  generateFamilyCode,
  normalizeFamilyCode,
  createUniqueFamilyCode,
  getFamilyCode,
  findSpaceByFamilyCode,
};
