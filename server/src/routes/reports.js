const express = require('express');
const PDFDocument = require('pdfkit');
const pool = require('../db');
const auth = require('../middleware/auth');
const requireRole = require('../middleware/requireRole');
const { signDownloadToken } = require('../utils/tokens');

const router = express.Router();

// Reports are read on Bangladesh time, the same calendar the daily breakdown
// below uses. The database stores UTC.
const REPORT_TIME_ZONE = 'Asia/Dhaka';

/** A dose time as the family reads it, for example "Dec 14, 08:00 PM". */
function formatReportTime(value) {
  return new Date(value).toLocaleString('en-US', {
    timeZone: REPORT_TIME_ZONE,
    month: 'short', day: 'numeric', hour: '2-digit', minute: '2-digit',
  });
}

/** Today's local date as YYYY-MM-DD. */
function reportDate(now = new Date()) {
  return now.toLocaleDateString('en-CA', { timeZone: REPORT_TIME_ZONE });
}

async function getAdherenceData(careSpaceId, targetElderlyId) {
  // 1. Get Care Space Info
  const [spaceRows] = await pool.execute('SELECT name FROM care_spaces WHERE id = ?', [careSpaceId]);
  const spaceName = spaceRows.length > 0 ? spaceRows[0].name : 'Care Space';

  // 2. Elderly Info
  let elderlyQuery = `SELECT u.id, u.first_name, u.last_name, ep.care_level, ep.medical_notes, ep.date_of_birth 
     FROM users u
     JOIN elderly_profiles ep ON u.id = ep.user_id
     WHERE ep.care_space_id = ?`;
  let elderlyParams = [careSpaceId];
  if (targetElderlyId) {
    elderlyQuery += ` AND u.id = ?`;
    elderlyParams.push(targetElderlyId);
  }
  elderlyQuery += ` LIMIT 1`;
  const [elderlyRows] = await pool.execute(elderlyQuery, elderlyParams);
  const elderly = elderlyRows.length > 0 ? elderlyRows[0] : { first_name: 'Patient', last_name: '', care_level: 'Needs Reminder' };

  // 3. Fetch last 7 days medicine logs
  let logsQuery = `SELECT ml.id, ml.scheduled_for, ml.status, ml.action_time, m.name as medicine_name, m.dosage, ms.time_of_day
     FROM medicine_logs ml
     JOIN medicine_schedules ms ON ml.schedule_id = ms.id
     JOIN medicines m ON ms.medicine_id = m.id
     WHERE ml.care_space_id = ?
       AND ml.scheduled_for >= DATE_SUB(UTC_TIMESTAMP(), INTERVAL 7 DAY)
       AND ml.scheduled_for <= UTC_TIMESTAMP()`;
  let logsParams = [careSpaceId];
  if (targetElderlyId) {
    logsQuery += ` AND m.elderly_id = ?`;
    logsParams.push(targetElderlyId);
  }
  logsQuery += ` ORDER BY ml.scheduled_for DESC`;
  const [logs] = await pool.execute(logsQuery, logsParams);

  // 4. Compute stats
  const totalDoses = logs.length;
  const takenDoses = logs.filter(l => l.status === 'Taken' || l.status === 'Taken Late').length;
  const lateDoses = logs.filter(l => l.status === 'Taken Late').length;
  const missedDoses = logs.filter(l => l.status === 'Missed').length;
  const pendingDoses = logs.filter(l => l.status === 'Pending').length;
  const adherenceRate = totalDoses > 0 ? Math.round((takenDoses / totalDoses) * 100) : 100;

  // 5. Fetch confusion events & SOS alerts in last 7 days (scoped to targetElderlyId if set)
  let confQuery = `SELECT COUNT(*) as count FROM confusion_events 
     WHERE care_space_id = ? AND created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)`;
  const confParams = [careSpaceId];
  if (targetElderlyId) {
    confQuery += ` AND elderly_id = ?`;
    confParams.push(targetElderlyId);
  }
  const [confusionRows] = await pool.execute(confQuery, confParams);
  const confusionCount = confusionRows[0].count || 0;

  let sosQuery = `SELECT COUNT(*) as count FROM emergency_alerts 
     WHERE care_space_id = ? AND created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)`;
  const sosParams = [careSpaceId];
  if (targetElderlyId) {
    sosQuery += ` AND triggered_by = ?`;
    sosParams.push(targetElderlyId);
  }
  const [sosRows] = await pool.execute(sosQuery, sosParams);
  const sosCount = sosRows[0].count || 0;

  // 6. 7-Day daily breakdown shifted to Asia/Dhaka (+6h) local calendar day
  const TZ_OFFSET_MS = 6 * 60 * 60 * 1000;
  const dailyMap = {};
  for (let i = 6; i >= 0; i--) {
    const d = new Date(Date.now() + TZ_OFFSET_MS);
    d.setUTCDate(d.getUTCDate() - i);
    const dateKey = d.toISOString().split('T')[0];
    const dayName = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'][d.getUTCDay()];
    dailyMap[dateKey] = { date: dateKey, day: dayName, total: 0, taken: 0, late: 0, missed: 0, pending: 0 };
  }
  logs.forEach(l => {
    const shifted = new Date(new Date(l.scheduled_for).getTime() + TZ_OFFSET_MS);
    const dateKey = shifted.toISOString().split('T')[0];
    if (dailyMap[dateKey]) {
      dailyMap[dateKey].total++;
      if (l.status === 'Taken') dailyMap[dateKey].taken++;
      else if (l.status === 'Taken Late') {
        dailyMap[dateKey].taken++;
        dailyMap[dateKey].late++;
      }
      else if (l.status === 'Missed') dailyMap[dateKey].missed++;
      else if (l.status === 'Pending') dailyMap[dateKey].pending++;
    }
  });
  const dailyBreakdown = Object.values(dailyMap);

  // 7. Actionable Clinical AI recommendations
  let aiRecommendationBn = '';
  let aiRecommendationEn = '';
  if (missedDoses > 0) {
    aiRecommendationBn = `বিগত ৭ দিনে ${missedDoses}টি ওষুধ মিস হয়েছে। রাতের খাবারের সময় কিছুটা এগিয়ে আনলে বা দৈনন্দিন রুটিনের সাথে সমন্বয় করলে ওষুধ সময়মতো খাওয়া সহজ হতে পারে।`;
    aiRecommendationEn = `${missedDoses} doses missed in the last 7 days. Aligning medication times with regular meal routines can significantly reduce omissions.`;
  } else if (lateDoses > 1) {
    aiRecommendationBn = `বিগত ৭ দিনে ${lateDoses}টি ওষুধ নির্ধারিত সময়ের পরে গ্রহণ করা হয়েছে। রিমাইন্ডার অ্যালার্ম ১০ মিনিট আগে দেওয়ার সুপারিশ করা হচ্ছে।`;
    aiRecommendationEn = `${lateDoses} doses were taken late. Consider configuring medication alarms 10 minutes prior to scheduled time.`;
  } else if (adherenceRate >= 90) {
    aiRecommendationBn = `চমৎকার! ৭ দিনের ওষুধ সেবনের নিয়মনিষ্ঠা ${adherenceRate}%। রোগীর শারীরিক ও মানসিক অবস্থা স্থিতিশীল রাখতে এই ধারাবাহিকতা বজায় রাখুন।`;
    aiRecommendationEn = `Excellent! 7-day adherence rate is ${adherenceRate}%. Current care routine maintains high patient stability.`;
  } else {
    aiRecommendationBn = `বর্তমান ওষুধ সেবনের হার ${adherenceRate}%। সময়মতো সেবন নিশ্চিত করতে সেবাকারীর সরাসরি তদারকি প্রয়োজন।`;
    aiRecommendationEn = `Current adherence rate is ${adherenceRate}%. Regular caregiver supervision is recommended.`;
  }

  return {
    spaceName,
    elderly,
    totalDoses,
    takenDoses,
    lateDoses,
    missedDoses,
    pendingDoses,
    adherenceRate,
    confusionCount,
    sosCount,
    logs,
    dailyBreakdown,
    aiRecommendationBn,
    aiRecommendationEn
  };
}

/**
 * GET /api/reports/adherence
 * Returns JSON adherence metrics & logs for in-app display.
 */
router.get('/adherence', auth, requireRole(['Doctor', 'Caregiver', 'Admin']), async (req, res) => {
  try {
    let careSpaceId = req.user.care_space_id;
    if (req.user.role === 'Admin') {
      careSpaceId = req.query.care_space_id ? parseInt(req.query.care_space_id) : (careSpaceId || 1);
    } else if (req.user.role === 'Doctor' && req.query.care_space_id) {
      const qSpaceId = parseInt(req.query.care_space_id, 10);
      const [membership] = await pool.execute(
        'SELECT id FROM care_space_members WHERE care_space_id = ? AND user_id = ?',
        [qSpaceId, req.user.id]
      );
      if (membership.length > 0) {
        careSpaceId = qSpaceId;
      }
    }
    if (!careSpaceId) {
      return res.status(400).json({ error: 'care_space_id required' });
    }
    const targetElderlyId = req.query.elderly_id ? parseInt(req.query.elderly_id) : null;
    const data = await getAdherenceData(careSpaceId, targetElderlyId);
    res.json(data);
  } catch (err) {
    console.error('[Adherence Report JSON Error]:', err);
    res.status(500).json({ error: 'Failed to fetch adherence data' });
  }
});

/**
 * POST /api/reports/adherence-link
 * Returns a PDF URL that works for 2 minutes. The app opens it in the browser, so the
 * long-lived login token never appears in a URL, browser history or server logs.
 */
router.post('/adherence-link', auth, requireRole(['Doctor', 'Caregiver', 'Admin']), (req, res) => {
  const path = `${req.baseUrl}/adherence.pdf`;
  const params = new URLSearchParams();
  for (const key of ['elderly_id', 'care_space_id']) {
    const v = req.body?.[key] ?? req.query?.[key];
    if (v !== undefined && v !== null && v !== '') params.set(key, String(parseInt(v, 10)));
  }
  params.set('token', signDownloadToken(req.user.id, path));
  res.json({ path: `${path}?${params.toString()}`, expires_in: 120 });
});

/**
 * GET /api/reports/adherence.pdf
 * Generates a clean PDF clinical adherence report for the last 7 days.
 */
router.get('/adherence.pdf', auth, requireRole(['Doctor', 'Caregiver', 'Admin']), async (req, res) => {
  try {
    let careSpaceId = req.user.care_space_id;
    if (req.user.role === 'Admin') {
      careSpaceId = req.query.care_space_id ? parseInt(req.query.care_space_id) : (careSpaceId || 1);
    } else if (req.user.role === 'Doctor' && req.query.care_space_id) {
      const qSpaceId = parseInt(req.query.care_space_id, 10);
      const [membership] = await pool.execute(
        'SELECT id FROM care_space_members WHERE care_space_id = ? AND user_id = ?',
        [qSpaceId, req.user.id]
      );
      if (membership.length > 0) {
        careSpaceId = qSpaceId;
      }
    }

    if (!careSpaceId) {
      return res.status(400).json({ error: 'care_space_id required' });
    }

    const targetElderlyId = req.query.elderly_id ? parseInt(req.query.elderly_id) : null;
    const data = await getAdherenceData(careSpaceId, targetElderlyId);

    // Generate PDF Document
    const doc = new PDFDocument({ margin: 50, size: 'A4' });

    res.setHeader('Content-Type', 'application/pdf');
    res.setHeader('Content-Disposition', 'inline; filename="adherence_report.pdf"');

    doc.pipe(res);

    // Header & Title
    doc.fillColor('#006666')
       .fontSize(22)
       .text('CareMind Clinical Adherence Report', { align: 'left' });
    
    doc.fillColor('#555555')
       .fontSize(10)
       .text(`Generated on: ${reportDate()} | Confidential Medical Record`, { align: 'left' });
    
    doc.moveDown(1);
    doc.strokeColor('#cccccc').lineWidth(1).moveTo(50, doc.y).lineTo(545, doc.y).stroke();
    doc.moveDown(1);

    // Safe string helper to prevent PDFKit crash when names/notes contain Bengali/non-ASCII characters
    const safeText = (text, fallback = '') => {
      if (!text) return fallback;
      const clean = String(text).replace(/[^\x20-\x7E]/g, '').trim();
      return clean.length > 0 ? clean : fallback;
    };

    const patientName = safeText(`${data.elderly.first_name} ${data.elderly.last_name}`, 'CareMind Patient');
    const spaceDisplay = safeText(data.spaceName, 'Family Space');
    const careLevelDisplay = safeText(data.elderly.care_level, 'Needs Reminder');
    const medicalNotesDisplay = safeText(data.elderly.medical_notes, '');

    // Patient & Family Details Box
    doc.fillColor('#222222').fontSize(12).text(`Patient Name: ${patientName}`);
    doc.fillColor('#444444').fontSize(10).text(`Care Space: ${spaceDisplay} | Care Level: ${careLevelDisplay}`);
    if (medicalNotesDisplay) {
      doc.text(`Medical Notes: ${medicalNotesDisplay}`);
    }
    doc.moveDown(1);

    // Key Clinical Metrics Box
    doc.rect(50, doc.y, 495, 60).fillAndStroke('#f0f7f7', '#006666');
    const boxY = doc.y + 12;
    doc.fillColor('#006666').fontSize(16).text(`${data.adherenceRate}%`, 70, boxY, { width: 100, align: 'center' });
    doc.fontSize(9).fillColor('#333333').text('7-Day Adherence', 70, boxY + 22, { width: 100, align: 'center' });

    doc.fillColor('#222222').fontSize(14).text(`${data.takenDoses} / ${data.totalDoses}`, 180, boxY, { width: 100, align: 'center' });
    doc.fontSize(9).fillColor('#333333').text('Doses Taken', 180, boxY + 22, { width: 100, align: 'center' });

    doc.fillColor(data.lateDoses > 0 ? '#cc6600' : '#222222').fontSize(14).text(`${data.lateDoses}`, 290, boxY, { width: 90, align: 'center' });
    doc.fontSize(9).fillColor('#333333').text('Late Doses', 290, boxY + 22, { width: 90, align: 'center' });

    doc.fillColor(data.confusionCount > 0 ? '#b30000' : '#222222').fontSize(14).text(`${data.confusionCount}`, 390, boxY, { width: 120, align: 'center' });
    doc.fontSize(9).fillColor('#333333').text('Confusion Alerts', 390, boxY + 22, { width: 120, align: 'center' });

    doc.y = boxY + 55;
    doc.moveDown(1.5);

    // Clinical AI Recommendation in PDF
    if (data.aiRecommendationEn) {
      doc.rect(50, doc.y, 495, 45).fillAndStroke('#fefce8', '#eab308');
      const recY = doc.y + 8;
      doc.fillColor('#854d0e').fontSize(10).text(`AI Clinical Recommendation:`, 60, recY, { bold: true });
      doc.fillColor('#713f12').fontSize(9).text(data.aiRecommendationEn, 60, recY + 14, { width: 475 });
      doc.y = recY + 45;
      doc.moveDown(1);
    }

    // Table of Medicine Logs
    doc.fillColor('#006666').fontSize(13).text('Medicine Dosing Logs (Last 7 Days):');
    doc.moveDown(0.5);

    // Table Header
    const tableTop = doc.y;
    doc.rect(50, tableTop, 495, 20).fill('#e0ecec');
    doc.fillColor('#004d4d').fontSize(9);
    doc.text('Date & Time', 60, tableTop + 5, { width: 120 });
    doc.text('Medicine', 180, tableTop + 5, { width: 130 });
    doc.text('Dosage', 320, tableTop + 5, { width: 80 });
    doc.text('Status', 410, tableTop + 5, { width: 100 });

    let currentY = tableTop + 24;

    if (data.logs.length === 0) {
      doc.fillColor('#666666').text('No medicine doses recorded in this 7-day period.', 60, currentY);
      currentY += 20;
    } else {
      data.logs.slice(0, 15).forEach((log) => {
        const timeStr = formatReportTime(log.scheduled_for);

        const medName = safeText(log.medicine_name, 'Prescription Med');
        const medDose = safeText(log.dosage, '1 dose');
        doc.fillColor('#333333').fontSize(9);
        doc.text(timeStr, 60, currentY, { width: 120 });
        doc.text(medName, 180, currentY, { width: 130 });
        doc.text(medDose, 320, currentY, { width: 80 });

        let statusColor = '#006600';
        if (log.status === 'Taken Late') statusColor = '#cc6600';
        else if (log.status === 'Missed') statusColor = '#b30000';
        else if (log.status === 'Pending') statusColor = '#666666';

        doc.fillColor(statusColor).text(log.status, 410, currentY, { width: 100 });

        currentY += 18;
      });
    }

    // Footer
    doc.fontSize(8).fillColor('#888888').text(
      'CareMind Digital Health Platform - Local AI Grounded Care System (BUBT CSE 498A Capstone)',
      50,
      760,
      { align: 'center', width: 495 }
    );

    doc.end();
  } catch (err) {
    console.error('[Adherence Report PDF Error]:', err);
    res.status(500).json({ error: 'Failed to generate PDF report' });
  }
});

module.exports = router;
module.exports.formatReportTime = formatReportTime;
module.exports.reportDate = reportDate;
