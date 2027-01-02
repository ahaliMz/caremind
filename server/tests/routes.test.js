const assert = require('assert');
const Module = require('module');
const path = require('path');

const origLoad = Module._load;

let lastIntent = null;
let lastQuestion = '';
let lastPendingContext = null;
let lastTargetElderlyId = null;
const state = {
  medAdds: 0,
  medUpdates: 0,
  medDeletes: 0,
  memAdds: 0,
  memUpdates: 0,
  memDeletes: 0,
  historyCleared: 0,
  elderlyProfileUpdated: 0,
  todayLogs: null,
  medsList: [{ id: 10, name: 'নাপা', dosage: '500mg' }],
  memsList: [{ id: 22, raw_text: 'চশমা ড্রয়ারে আছে' }],
  remsList: [{ id: 12, care_space_id: 1, title: 'হাঁটা', time_of_day: '08:00', repeat_type: 'daily', elderly_id: 5 }],
};

const fakeConn = {
  beginTransaction: async () => {},
  commit: async () => {},
  rollback: async () => {},
  release: () => {},
  execute: async (sql) => {
    if (sql.includes('care_space_members')) return [[{ id: 5 }]];
    if (sql.includes('INSERT INTO medicines')) { state.medAdds++; return [{ insertId: 44 }]; }
    if (sql.includes('INSERT INTO medicine_schedules')) return [{ insertId: 77 }];
    if (sql.includes('INSERT INTO medicine_logs')) return [{ insertId: 99 }];
    return [[]];
  },
};

const fakePool = {
  getConnection: async () => fakeConn,
  execute: async (sql, params) => {
    if (sql.includes('SELECT ml.status, ml.scheduled_for')) return [state.todayLogs || []];
    if (sql.includes('SELECT intent, question_text, target_elderly_id, pending_context FROM ai_questions')) {
      return [lastIntent ? [{ intent: lastIntent, question_text: lastQuestion, target_elderly_id: lastTargetElderlyId, pending_context: lastPendingContext }] : []];
    }
    if (sql.includes('SELECT intent FROM ai_questions')) return [lastIntent ? [{ intent: lastIntent }] : []];
    if (sql.includes('DELETE FROM ai_questions')) { state.historyCleared++; lastIntent = null; return [{}]; }
    if (sql.includes('INSERT INTO ai_questions')) {
      lastQuestion = params[2];
      lastIntent = params[3];
      lastTargetElderlyId = params[6] || null;
      lastPendingContext = params[7] || null;
      return [{ insertId: 1 }];
    }
    if (sql.includes('DELETE FROM medicines')) { state.medDeletes++; return [{}]; }
    if (sql.includes('FROM medicines WHERE care_space_id')) return [state.medsList];
    if (sql.includes('SELECT id as schedule_id FROM medicine_schedules')) return [[{ schedule_id: 77 }]];
    if (sql.includes('TIME_FORMAT') && sql.includes('FROM medicine_schedules')) return [[{ id: 77, time_of_day: '09:00' }]];
    if (sql.includes('SELECT id FROM medicine_schedules')) return [[{ id: 77 }]];
    if (sql.includes('UPDATE medicine_schedules')) { state.medUpdates++; return [{}]; }
    if (sql.includes('UPDATE care_space_reminders SET time_of_day')) { return [{}]; }
    if (sql.includes('DELETE FROM memories')) { state.memDeletes++; return [{}]; }
    if (sql.includes('UPDATE memories SET raw_text')) { state.memUpdates++; return [{}]; }
    if (sql.includes('INSERT INTO memories')) { state.memAdds++; return [{ insertId: 55 }]; }
    if (sql.includes('FROM memories')) return [state.memsList];
    if (sql.includes('FROM care_space_reminders')) return [state.remsList];
    if (sql.includes('INSERT INTO elderly_profiles')) { state.elderlyProfileUpdated++; return [{}]; }
    if (sql.includes('INSERT INTO mood_checkins')) return [{ insertId: 33 }];
    if (sql.includes('FROM mood_checkins')) return [[{ id: 33, mood: 'good', local_date: '2026-12-31' }]];
    if (sql.includes('UPDATE emergency_alerts SET status')) return [{ affectedRows: 1 }];
    if (sql.includes('UPDATE confusion_events SET status')) return [{ affectedRows: 0 }];
    if (sql.includes('SELECT COUNT(*) AS n FROM emergency_alerts')) return [[{ n: 1 }]];
    if (sql.includes('SELECT COUNT(*) AS n FROM confusion_events')) return [[{ n: 0 }]];
    if (sql.includes('SELECT COUNT(*) AS n FROM medicine_logs')) return [[{ n: 0 }]];
    if (sql.includes('SELECT COUNT(*) as count')) return [[{ count: 1 }]];
    if (sql.includes('SELECT join_code FROM care_spaces')) return [[{ join_code: 'CARE-XYZ123' }]];
    if (sql.includes('JOIN users u ON m.user_id = u.id') && sql.includes('u.role')) return [[{ id: 5 }]];
    if (sql.includes('FROM care_space_members m JOIN users u')) return [[{ first_name: 'রহিম', last_name: 'উদ্দিন', role: 'Elderly' }]];
    if (sql.includes('SELECT first_name')) return [[{ first_name: 'রহিম', last_name: 'উদ্দিন', phone: '01711111111' }]];
    return [[]];
  },
  query: async () => [[{ id: 2, question_text: 'Hi', answer_text: 'Hello', intent: 'chat' }]],
};

Module._load = function (req) {
  if (req === '../db') return fakePool;
  if (req === '../middleware/auth') return (r, s, next) => next();
  if (req === '../middleware/requireRole') return (roles) => (r, s, next) => (roles.includes(r.user.role) ? next() : s.status(403).json({ error: 'Forbidden' }));
  if (req === '../middleware/requireOwned') return () => (r, s, next) => { r.row = r._fakeRow || { id: 10, elderly_id: 5, care_space_id: 1 }; next(); };
  if (req === '../aiClient') return { ask: async () => ({ success: true, intent: 'question', is_grounded: false, answer: '', matches: [] }), chat: async () => ({ success: false, fallback: true }), detectConfusion: async (q) => { confusionCalls.push(q); return { success: false }; }, understand: async () => ({ success: false }), embed: async () => ({ success: false }), remindParse: async () => ({ success: false }) };
  if (req === '../firebase') return { sendAlertPushToCaregivers: async () => {}, sendReminderSyncToElderly: async () => {}, sendSosAlarmToCaregivers: async () => {} };
  return origLoad.apply(this, arguments);
};

const askRouter = require(path.join(__dirname, '../src/routes/ask'));
const { router: medRouter } = require(path.join(__dirname, '../src/routes/medicines'));
const spaceRouter = require(path.join(__dirname, '../src/routes/careSpaces'));

// Questions the confusion check was asked about (the AI client mock records them).
const confusionCalls = [];

function runRoute(router, method, routePath, req) {
  const layer = router.stack.find(l => l.route && l.route.path === routePath && l.route.methods[method]);
  assert.ok(layer, `Route not found: ${method.toUpperCase()} ${routePath}`);
  const fns = layer.route.stack.map(s => s.handle);
  return new Promise((resolve, reject) => {
    let code = 200;
    const res = {
      setHeader() {},
      status(c) { code = c; return this; },
      json(j) { resolve({ code, out: j }); return this; },
    };
    let idx = 0;
    const next = (err) => {
      if (err) return reject(err);
      const fn = fns[idx++];
      if (!fn) return resolve({ code, out: null });
      Promise.resolve(fn(req, res, next)).catch(reject);
    };
    next();
  });
}

(async () => {
  const g = await runRoute(askRouter, 'post', '/', { user: { id: 5, care_space_id: 1, role: 'Elderly' }, body: { question: 'কেমন আছো?', lang: 'bn', tz_offset_minutes: 360 } });
  assert.ok(g.out.answer.includes('ভালো আছি'));

  const act = await runRoute(askRouter, 'post', '/', { user: { id: 5, care_space_id: 1, role: 'Elderly' }, body: { question: 'তুমি কি করছো?', lang: 'bn', tz_offset_minutes: 360 } });
  assert.strictEqual(act.out.intent, 'small_talk_activity');
  assert.ok(act.out.answer.includes('পাশে') || act.out.answer.includes('সাথেই'));
  assert.ok(!act.out.answer.includes('কৃষক'));

  const math = await runRoute(askRouter, 'post', '/', { user: { id: 5, care_space_id: 1, role: 'Elderly' }, body: { question: '১০০ আর ৫০ যোগ করলে কত?', lang: 'bn' } });
  assert.ok(math.out.answer.includes('150'));

  // Repeating a quick question ("what day is it?") is a classic sign of
  // disorientation: the confusion check must run for quick answers too.
  await new Promise((r) => setTimeout(r, 30)); // earlier turns' checks finish first
  confusionCalls.length = 0;
  const day = await runRoute(askRouter, 'post', '/', { user: { id: 5, care_space_id: 1, role: 'Elderly' }, body: { question: 'আজ কি বার?', lang: 'bn', tz_offset_minutes: 360 } });
  assert.strictEqual(day.out.intent, 'date_time_query');
  await new Promise((r) => setTimeout(r, 30));
  assert.deepStrictEqual(confusionCalls, ['আজ কি বার?']);

  // Pleasantries and caregivers' questions are not checked.
  await new Promise((r) => setTimeout(r, 30)); // earlier turns' checks finish first
  confusionCalls.length = 0;
  await runRoute(askRouter, 'post', '/', { user: { id: 5, care_space_id: 1, role: 'Elderly' }, body: { question: 'ধন্যবাদ', lang: 'bn', tz_offset_minutes: 360 } });
  await runRoute(askRouter, 'post', '/', { user: { id: 2, care_space_id: 1, role: 'Caregiver' }, body: { question: 'আজ কি বার?', lang: 'bn', tz_offset_minutes: 360 } });
  await new Promise((r) => setTimeout(r, 30));
  assert.deepStrictEqual(confusionCalls, []);

  const { shouldCheckConfusion } = askRouter;
  assert.strictEqual(shouldCheckConfusion({ success: true, intent: 'user_identity', action_taken: 'chat' }), true);
  assert.strictEqual(shouldCheckConfusion({ success: true, intent: 'question', action_taken: null }), true);
  assert.strictEqual(shouldCheckConfusion({ success: true, intent: 'small_talk_greeting', action_taken: 'chat' }), false);
  assert.strictEqual(shouldCheckConfusion({ success: true, intent: 'awaiting_medicine_details', action_taken: 'ask_medicine_details' }), false);
  assert.strictEqual(shouldCheckConfusion({ success: true, intent: 'save_memory', action_taken: 'memory_saved' }), false);
  assert.strictEqual(shouldCheckConfusion({ success: false, intent: 'question' }), false);
  assert.strictEqual(shouldCheckConfusion({ success: true, intent: 'awaiting_memory_details', action_taken: 'ask_memory_details' }), true);

  const delHist = await runRoute(askRouter, 'delete', '/history', { user: { id: 5, care_space_id: 1, role: 'Elderly' } });
  assert.strictEqual(delHist.code, 200);
  assert.strictEqual(state.historyCleared, 1);

  const addMed = await runRoute(medRouter, 'post', '/', { user: { id: 5, care_space_id: 1, role: 'Elderly' }, body: { name: 'Napa', dosage: '500mg', schedule_times: ['09:00'] } });
  assert.strictEqual(addMed.code, 200);
  assert.strictEqual(state.medAdds, 1);

  const updEld = await runRoute(spaceRouter, 'patch', '/current/elderly', { user: { id: 2, care_space_id: 1, role: 'Caregiver' }, body: { blood_group: 'O+', allergies: 'None' } });
  assert.strictEqual(updEld.code, 200);
  assert.strictEqual(state.elderlyProfileUpdated, 1);

  const blkEld = await runRoute(spaceRouter, 'patch', '/current/elderly', { user: { id: 5, care_space_id: 1, role: 'Elderly' }, body: { blood_group: 'A+' } });
  assert.strictEqual(blkEld.code, 403);

  // A pending dose whose time has passed is "due now", not "upcoming".
  state.todayLogs = [
    { status: 'Pending', scheduled_for: new Date(Date.now() - 10 * 60000), name: 'Napa', dosage: '500mg', time_of_day: '08:00' },
    { status: 'Pending', scheduled_for: new Date(Date.now() + 60 * 60000), name: 'Metformin', dosage: '500mg', time_of_day: '20:00' },
  ];
  const status = await runRoute(askRouter, 'post', '/', { user: { id: 5, care_space_id: 1, role: 'Elderly' }, body: { question: "What's today's medicine status?", lang: 'en', tz_offset_minutes: 360 } });
  assert.ok(status.out.answer.includes('Due now, not taken yet: Napa (500mg - 08:00).'), status.out.answer);
  assert.ok(status.out.answer.includes('Upcoming medicines today: Metformin (500mg - 20:00).'), status.out.answer);
  state.todayLogs = null;
  await new Promise((r) => setTimeout(r, 30));

  const { englishSummary } = require('../src/routes/summaries');
  const facts = { name: 'Rahim', totalDoses: 3, takenDoses: 1, lateDoses: 1, missedDoses: 2, topics: ['glasses'], sosCount: 1, memoryCount: 2 };
  assert.strictEqual(englishSummary(facts), '1 of 3 doses taken today. 1 was taken late. 2 were missed. Repeated questions about "glasses" raised a confusion alert. 1 SOS alert was sent today. 2 new memories were saved.');
  assert.strictEqual(englishSummary({ ...facts, totalDoses: 0, takenDoses: 0, topics: [], sosCount: 0, memoryCount: 0 }), 'No medicine was scheduled for today.');

  // Bangla text gets Bangla digits; English words and phone numbers keep theirs.
  const { withLocalDigits } = require('../src/utils/localDigits');
  assert.strictEqual(withLocalDigits('এখন সময় রাত 1:29, তারিখ 14/12/2026।'), 'এখন সময় রাত ১:২৯, তারিখ ১৪/১২/২০২৬।');
  assert.strictEqual(withLocalDigits('Napa Extra (500mg - 08:00) খাবেন 2 বার'), 'Napa Extra (500mg - ০৮:০০) খাবেন ২ বার');
  assert.strictEqual(withLocalDigits('ফোন করুন 01711111111'), 'ফোন করুন 01711111111');
  assert.strictEqual(withLocalDigits('Due at 08:00'), 'Due at 08:00');
  assert.strictEqual(withLocalDigits(undefined), undefined);

  // The PDF report shows dose times and its date on Bangladesh time, not UTC.
  const reportsRouter = require('../src/routes/reports');
  const plain = (text) => text.replace(/\s/g, ' ');
  assert.strictEqual(plain(reportsRouter.formatReportTime('2026-12-13T14:00:00.000Z')), 'Dec 13, 08:00 PM');
  assert.strictEqual(plain(reportsRouter.formatReportTime('2026-12-13T18:26:00.000Z')), 'Dec 14, 12:26 AM');
  assert.strictEqual(reportsRouter.reportDate(new Date('2026-12-13T18:36:00.000Z')), '2026-12-14');
  assert.strictEqual(reportsRouter.reportDate(new Date('2026-12-13T12:00:00.000Z')), '2026-12-13');

  // Multi-turn clarification follow-up: "ওষুধ মুছে দাও" -> "নাপা"
  state.medsList = [
    { id: 10, name: 'নাপা', dosage: '500mg' },
    { id: 11, name: 'Amlodipine', dosage: '5mg' },
  ];
  const clar = await runRoute(askRouter, 'post', '/', { user: { id: 5, care_space_id: 1, role: 'Elderly' }, body: { question: 'ওষুধ মুছে দাও', lang: 'bn', tz_offset_minutes: 360 } });
  assert.strictEqual(clar.out.intent, 'awaiting_clarification');
  assert.strictEqual(clar.out.action_taken, 'needs_clarification');
  assert.ok(clar.out.suggested_replies.includes('নাপা'));

  const delFollow = await runRoute(askRouter, 'post', '/', { user: { id: 5, care_space_id: 1, role: 'Elderly' }, body: { question: 'নাপা', lang: 'bn', tz_offset_minutes: 360 } });
  assert.strictEqual(delFollow.out.action_taken, 'medicine_deleted');
  assert.deepStrictEqual(delFollow.out.deleted_schedule_ids, [77]);
  state.medsList = [{ id: 10, name: 'নাপা', dosage: '500mg' }];

  // Edit reminder + once repeat_type + full app chatbot actions
  const edRem = await runRoute(askRouter, 'post', '/', { user: { id: 5, care_space_id: 1, role: 'Elderly' }, body: { question: 'একবার হাঁটার রিমাইন্ডার বিকেল ৫টায় বদলে দাও', lang: 'bn', tz_offset_minutes: 360 } });
  assert.strictEqual(edRem.out.action_taken, 'reminder_updated');
  assert.strictEqual(edRem.out.updated_reminder.time_of_day, '17:00');
  assert.strictEqual(edRem.out.updated_reminder.repeat_type, 'once');

  const moodSet = await runRoute(askRouter, 'post', '/', { user: { id: 5, care_space_id: 1, role: 'Elderly' }, body: { question: 'আজ আমার মুড ভালো সেভ করো', lang: 'bn', tz_offset_minutes: 360 } });
  assert.strictEqual(moodSet.out.action_taken, 'mood_recorded');

  const ackRes = await runRoute(askRouter, 'post', '/', { user: { id: 2, care_space_id: 1, role: 'Caregiver' }, body: { question: 'সব অ্যালার্ট একনলেজ করো', lang: 'bn', tz_offset_minutes: 360 } });
  assert.strictEqual(ackRes.out.action_taken, 'alerts_acknowledged');

  const codeRes = await runRoute(askRouter, 'post', '/', { user: { id: 2, care_space_id: 1, role: 'Caregiver' }, body: { question: 'ফ্যামিলি কোড কী?', lang: 'bn', tz_offset_minutes: 360 } });
  assert.ok(codeRes.out.answer.includes('CARE-XYZ123'));

  const profUpd = await runRoute(askRouter, 'post', '/', { user: { id: 2, care_space_id: 1, role: 'Caregiver' }, body: { question: 'রহিমের রক্তের গ্রুপ B+ সেভ করো', lang: 'bn', tz_offset_minutes: 360 } });
  assert.strictEqual(profUpd.out.action_taken, 'profile_updated');

  const profPatch = await runRoute(spaceRouter, 'patch', '/current/elderly', { user: { id: 2, care_space_id: 1, role: 'Caregiver' }, body: { blood_group: 'B+', allergies: 'None' } });
  assert.strictEqual(profPatch.code, 200);

  // Additional E2E regression checks: Banglish medicine + keyword memory edit + adherence report query
  const repQ = await runRoute(askRouter, 'post', '/', { user: { id: 2, care_space_id: 1, role: 'Caregiver' }, body: { question: 'গত ৭ দিনের ওষুধ খাওয়ার রিপোর্ট বলো', lang: 'bn', tz_offset_minutes: 360 } });
  assert.strictEqual(repQ.out.intent, 'report_query');

  const edMem = await runRoute(askRouter, 'post', '/', { user: { id: 5, care_space_id: 1, role: 'Elderly' }, body: { question: 'চশমার স্মৃতিটা এডিট করে লেখো চশমা বিছানার পাশে', lang: 'bn', tz_offset_minutes: 360 } });
  assert.strictEqual(edMem.out.action_taken, 'memory_updated');

  // Photo attachment inside chat saves as photo memory directly
  const prevMemAdds = state.memAdds;
  const photoMem = await runRoute(askRouter, 'post', '/', {
    user: { id: 5, care_space_id: 1, role: 'Elderly' },
    body: { question: 'নাতির সাথে ছবি', image_data: 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAAB', lang: 'bn', tz_offset_minutes: 360 },
  });
  assert.strictEqual(photoMem.out.action_taken, 'memory_saved');
  assert.strictEqual(state.memAdds, prevMemAdds + 1);
  assert.ok(photoMem.out.matched_image_data);

  // Live daily summary check (10B) + Doctor role removal check
  const dailySum = await runRoute(askRouter, 'post', '/', {
    user: { id: 2, care_space_id: 1, role: 'Caregiver' },
    body: { question: 'আজকের সামারি বলো', lang: 'bn', tz_offset_minutes: 360 },
  });
  assert.strictEqual(dailySum.out.intent, 'daily_summary');
  assert.ok(dailySum.out.answer.length > 0);
  assert.strictEqual(require('fs').existsSync(path.join(__dirname, '../src/routes/doctor.js')), false);

  // Synonym memory search: "তালা" matches "চাবি", "ড্রয়ার" matches "আলমারি"
  state.memsList = [{ id: 25, raw_text: 'চাবি আলমারিতে আছে' }];
  const synRes = await runRoute(askRouter, 'post', '/', {
    user: { id: 5, care_space_id: 1, role: 'Elderly' },
    body: { question: 'তালাটা কি ড্রয়ারে?', lang: 'bn', tz_offset_minutes: 360 },
  });
  assert.ok(synRes.out.answer.includes('চাবি আলমারিতে আছে'), synRes.out.answer);
  state.memsList = [{ id: 22, raw_text: 'চশমা ড্রয়ারে আছে' }];

  // Conversational context + pronoun follow-up ("ওটার সময় রাত ১০টা করো")
  state.medsList = [{ id: 10, name: 'নাপা', dosage: '500mg' }, { id: 11, name: 'Amlodipine', dosage: '5mg' }];
  await runRoute(askRouter, 'post', '/', {
    user: { id: 5, care_space_id: 1, role: 'Elderly' },
    body: { question: 'সকাল ৯টায় নাপা সেট করো', lang: 'bn', tz_offset_minutes: 360 },
  });
  const pronEdit = await runRoute(askRouter, 'post', '/', {
    user: { id: 5, care_space_id: 1, role: 'Elderly' },
    body: { question: 'ওটার সময় রাত ১০টা করো', lang: 'bn', tz_offset_minutes: 360 },
  });
  assert.strictEqual(pronEdit.out.action_taken, 'medicine_updated');
  assert.ok(pronEdit.out.answer.includes('নাপা'), pronEdit.out.answer);
  state.medsList = [{ id: 10, name: 'নাপা', dosage: '500mg' }];

  // Multi-action in one message + delete latest memory + switch_space nav
  const multiRes = await runRoute(askRouter, 'post', '/', {
    user: { id: 5, care_space_id: 1, role: 'Elderly' },
    body: { question: 'আজ আমার মুড ভালো সেভ করো আর বিকাল ৫টায় হাঁটার রিমাইন্ডার দাও', lang: 'bn', tz_offset_minutes: 360 },
  });
  assert.strictEqual(multiRes.out.intent, 'multi_action');
  assert.ok(multiRes.out.created_reminder, 'Expected created_reminder from multi-action');

  const delLastMem = await runRoute(askRouter, 'post', '/', {
    user: { id: 5, care_space_id: 1, role: 'Elderly' },
    body: { question: 'আমার শেষ স্মৃতিটি মুছে দাও', lang: 'bn', tz_offset_minutes: 360 },
  });
  assert.strictEqual(delLastMem.out.action_taken, 'memory_deleted');

  const navSpace = await runRoute(askRouter, 'post', '/', {
    user: { id: 5, care_space_id: 1, role: 'Elderly' },
    body: { question: 'কেয়ার স্পেস বদলাও', lang: 'bn', tz_offset_minutes: 360 },
  });
  assert.strictEqual(navSpace.out.action_taken, 'navigate');
  assert.strictEqual(navSpace.out.navigate_to, 'switch_space');

  console.log('SERVER_TEST_SUITE_PASSED');
})();
