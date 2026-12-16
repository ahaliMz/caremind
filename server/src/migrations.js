const pool = require('./db');

/**
 * Safely creates an index if it does not already exist
 */
async function ensureIndex(table, indexName, columns) {
  try {
    const [rows] = await pool.execute(
      `SELECT COUNT(*) as cnt 
       FROM information_schema.statistics 
       WHERE table_schema = DATABASE() 
         AND table_name = ? 
         AND index_name = ?`,
      [table, indexName]
    );
    if (rows[0].cnt === 0) {
      await pool.execute(`CREATE INDEX ${indexName} ON ${table} (${columns})`);
      console.log(`[Migration] Created index ${indexName} on ${table}(${columns})`);
    }
  } catch (err) {
    // Ignore if table doesn't exist yet or permission limited
    console.warn(`[Migration Notice] ensureIndex ${indexName}:`, err.message);
  }
}

/**
 * Safely adds a column if it does not already exist
 */
async function ensureColumn(table, column, definition) {
  try {
    const [rows] = await pool.execute(
      `SELECT COUNT(*) as cnt 
       FROM information_schema.columns 
       WHERE table_schema = DATABASE() 
         AND table_name = ? 
         AND column_name = ?`,
      [table, column]
    );
    if (rows[0].cnt === 0) {
      await pool.execute(`ALTER TABLE ${table} ADD COLUMN ${column} ${definition}`);
      console.log(`[Migration] Added column ${column} to ${table}`);
    }
  } catch (err) {
    console.warn(`[Migration Notice] ensureColumn ${table}.${column}:`, err.message);
  }
}

async function ensureUniqueIndex(table, indexName, columns) {
  try {
    const [rows] = await pool.execute(
      `SELECT COUNT(*) as cnt FROM information_schema.statistics
       WHERE table_schema = DATABASE() AND table_name = ? AND index_name = ?`,
      [table, indexName]
    );
    if (rows[0].cnt === 0) {
      await pool.execute(`CREATE UNIQUE INDEX ${indexName} ON ${table} (${columns})`);
      console.log(`[Migration] Created unique index ${indexName} on ${table}(${columns})`);
    }
  } catch (err) {
    console.warn(`[Migration Notice] ensureUniqueIndex ${indexName}:`, err.message);
  }
}

async function backfillFamilyCodes() {
  try {
    const { createUniqueFamilyCode } = require('./utils/familyCode');
    const [spaces] = await pool.execute('SELECT id FROM care_spaces WHERE join_code IS NULL');
    for (const s of spaces) {
      const code = await createUniqueFamilyCode(pool);
      await pool.execute('UPDATE care_spaces SET join_code = ? WHERE id = ? AND join_code IS NULL', [code, s.id]);
    }
    if (spaces.length > 0) console.log(`[Migration] Assigned random family codes to ${spaces.length} care space(s)`);
  } catch (err) {
    console.warn('[Migration Notice] backfillFamilyCodes:', err.message);
  }
}

/**
 * Removes duplicate medicine_logs rows (same schedule + same time) so a unique index
 * can be added. Keeps the row that records what actually happened (Taken/Skipped/...)
 * over a Pending duplicate, otherwise the oldest row.
 */
async function dedupeMedicineLogs() {
  try {
    const [dups] = await pool.execute(
      `SELECT schedule_id, scheduled_for, COUNT(*) AS n
       FROM medicine_logs GROUP BY schedule_id, scheduled_for HAVING COUNT(*) > 1`
    );
    let removed = 0;
    for (const d of dups) {
      const [rows] = await pool.execute(
        'SELECT id, status FROM medicine_logs WHERE schedule_id = ? AND scheduled_for = ? ORDER BY id ASC',
        [d.schedule_id, d.scheduled_for]
      );
      const keep = rows.find(r => r.status !== 'Pending' && r.status !== 'Missed')
        || rows.find(r => r.status === 'Missed')
        || rows[0];
      for (const r of rows) {
        if (r.id !== keep.id) {
          await pool.execute('DELETE FROM medicine_logs WHERE id = ?', [r.id]);
          removed++;
        }
      }
    }
    if (removed > 0) console.log(`[Migration] Removed ${removed} duplicate medicine log row(s)`);
  } catch (err) {
    console.warn('[Migration Notice] dedupeMedicineLogs:', err.message);
  }
}

/**
 * Run Centralized Idempotent Migrations on Server Startup
 */
async function runMigrations() {
  console.log('[Migration] Checking database schema & indexes...');
  try {
    // 1. Ensure memories has image_data column
    await ensureColumn('memories', 'image_data', 'LONGTEXT');

    // 2. Ensure care_space_reminders table exists
    await pool.execute(`
      CREATE TABLE IF NOT EXISTS care_space_reminders (
        id BIGINT AUTO_INCREMENT PRIMARY KEY,
        care_space_id BIGINT NOT NULL,
        title VARCHAR(255) NOT NULL,
        time_of_day VARCHAR(50) NOT NULL,
        repeat_type VARCHAR(50) DEFAULT 'daily',
        elderly_id BIGINT,
        created_by BIGINT,
        is_active BOOLEAN DEFAULT TRUE,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        INDEX (care_space_id)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    `);

    // 3. Ensure user_device_tokens table exists
    await pool.execute(`
      CREATE TABLE IF NOT EXISTS user_device_tokens (
        id BIGINT AUTO_INCREMENT PRIMARY KEY,
        user_id BIGINT NOT NULL,
        fcm_token VARCHAR(500) NOT NULL,
        device_type VARCHAR(50) DEFAULT 'android',
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        UNIQUE KEY uq_user_token (user_id, fcm_token(191)),
        INDEX (user_id)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    `);

    // 4. Create high-performance composite indexes
    await ensureIndex('memories', 'idx_memories_space_id', 'care_space_id, id');
    await ensureIndex('medicine_logs', 'idx_med_logs_space_date', 'care_space_id, scheduled_for, status');
    await ensureIndex('confusion_events', 'idx_conf_space_eld', 'care_space_id, elderly_id, created_at');
    await ensureIndex('emergency_alerts', 'idx_alert_space_status', 'care_space_id, status, created_at');
    await ensureIndex('care_space_members', 'idx_csm_user_space', 'user_id, care_space_id');

    // 5. Ensure elderly_profiles has ICE & clinical fields
    await ensureColumn('elderly_profiles', 'blood_group', 'VARCHAR(10)');
    // The person a caregiver's AI turn was about, so a follow-up reply stays with them.
    await ensureColumn('ai_questions', 'target_elderly_id', 'BIGINT NULL');
    // The command (and any question it interrupted) waiting for a "কার জন্য?" answer.
    await ensureColumn('ai_questions', 'pending_context', 'TEXT NULL');
    await ensureColumn('elderly_profiles', 'allergies', 'TEXT');
    await ensureColumn('elderly_profiles', 'chronic_conditions', 'TEXT');
    await ensureColumn('elderly_profiles', 'emergency_contact_name', 'VARCHAR(100)');
    await ensureColumn('elderly_profiles', 'emergency_contact_phone', 'VARCHAR(50)');
    await ensureColumn('elderly_profiles', 'primary_doctor_name', 'VARCHAR(100)');
    await ensureColumn('elderly_profiles', 'primary_doctor_phone', 'VARCHAR(50)');

    // 6. Ensure memories supports elderly_id attribution & reminders support timezone + dedup
    await ensureColumn('memories', 'elderly_id', 'BIGINT NULL');
    await ensureColumn('medicines', 'tz_offset_minutes', 'INT DEFAULT 360');
    await ensureColumn('care_space_reminders', 'tz_offset_minutes', 'INT DEFAULT 360');
    await ensureColumn('care_space_reminders', 'last_triggered_date', 'VARCHAR(20) NULL');
    await ensureColumn('medicine_logs', 'reminder_sent', 'TINYINT DEFAULT 0');
    // 1 = closed as Missed long after its time, without telling anyone (see closeStalePendingDoses).
    await ensureColumn('medicine_logs', 'auto_closed', 'TINYINT DEFAULT 0');

    // 7. Ensure password_reset_otps table exists for Forgot Password
    await pool.execute(`
      CREATE TABLE IF NOT EXISTS password_reset_otps (
        id BIGINT AUTO_INCREMENT PRIMARY KEY,
        user_id BIGINT NOT NULL,
        otp_hash VARCHAR(255) NOT NULL,
        attempts INT DEFAULT 0,
        used TINYINT DEFAULT 0,
        expires_at DATETIME NOT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        INDEX idx_reset_user_exp (user_id, expires_at)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    `);

    // 7b. Mood check-ins (companion feature): the elderly person's own mood per day
    await pool.execute(`
      CREATE TABLE IF NOT EXISTS mood_checkins (
        id BIGINT AUTO_INCREMENT PRIMARY KEY,
        care_space_id BIGINT NOT NULL,
        elderly_id BIGINT NOT NULL,
        mood VARCHAR(10) NOT NULL,
        note VARCHAR(500) NULL,
        source VARCHAR(10) NOT NULL DEFAULT 'checkin',
        local_date DATE NOT NULL,
        alert_sent TINYINT NOT NULL DEFAULT 0,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        INDEX idx_mood_person_day (care_space_id, elderly_id, local_date)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    `);

    // 7c. Calming sessions (breathing exercise), for the family's engagement view
    await pool.execute(`
      CREATE TABLE IF NOT EXISTS calm_sessions (
        id BIGINT AUTO_INCREMENT PRIMARY KEY,
        care_space_id BIGINT NOT NULL,
        elderly_id BIGINT NOT NULL,
        kind VARCHAR(20) NOT NULL,
        cycles INT NOT NULL DEFAULT 0,
        seconds INT NOT NULL DEFAULT 0,
        completed TINYINT NOT NULL DEFAULT 0,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        INDEX idx_calm_person (care_space_id, elderly_id, created_at)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    `);

    // 7c-2. Brain exercises (short, gentle quizzes), for the same view
    await pool.execute(`
      CREATE TABLE IF NOT EXISTS brain_sessions (
        id BIGINT AUTO_INCREMENT PRIMARY KEY,
        care_space_id BIGINT NOT NULL,
        elderly_id BIGINT NOT NULL,
        total INT NOT NULL DEFAULT 0,
        correct INT NOT NULL DEFAULT 0,
        seconds INT NOT NULL DEFAULT 0,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        INDEX idx_brain_person (care_space_id, elderly_id, created_at)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    `);

    // 7d. Reminiscence: talk about the memories not talked about for longest first
    await ensureColumn('memories', 'last_reminisced_at', 'DATETIME NULL');

    // 8. Random family invite codes (old codes were the guessable CARE-<id>)
    await ensureColumn('care_spaces', 'join_code', 'VARCHAR(20) NULL');
    await backfillFamilyCodes();
    await ensureUniqueIndex('care_spaces', 'uq_care_spaces_join_code', 'join_code');

    // 9. One log row per scheduled dose. Without this, two devices opening "today" at the
    //    same moment create duplicate doses (and duplicate missed-dose alerts).
    await dedupeMedicineLogs();
    await ensureUniqueIndex('medicine_logs', 'uq_med_logs_schedule_time', 'schedule_id, scheduled_for');

    // 10. Lookups by elderly member
    await ensureIndex('memories', 'idx_memories_elderly', 'elderly_id');
    await ensureIndex('care_space_reminders', 'idx_reminders_space_active', 'care_space_id, is_active');

    console.log('[Migration] Schema migrations & index verification complete.');
    return true;
  } catch (err) {
    console.error('[Migration Error]:', err.message);
    return false;
  }
}

module.exports = { runMigrations };
