const express = require('express');
const PDFDocument = require('pdfkit');
const pool = require('../db');
const auth = require('../middleware/auth');
const requireRole = require('../middleware/requireRole');

const router = express.Router();

/**
 * GET /api/reports/adherence.pdf
 * Generates a clean PDF clinical adherence report for the last 7 days.
 */
router.get('/adherence.pdf', auth, requireRole(['Doctor', 'Caregiver', 'Admin']), async (req, res) => {
  try {
    let careSpaceId = req.user.care_space_id;
    if (req.user.role === 'Admin') {
      careSpaceId = req.query.care_space_id ? parseInt(req.query.care_space_id) : 1;
    }

    if (!careSpaceId) {
      return res.status(400).json({ error: 'care_space_id required' });
    }

    // 1. Get Care Space & Elderly Info
    const [spaceRows] = await pool.execute('SELECT name FROM care_spaces WHERE id = ?', [careSpaceId]);
    const spaceName = spaceRows.length > 0 ? spaceRows[0].name : 'Care Space';

    const [elderlyRows] = await pool.execute(
      `SELECT u.first_name, u.last_name, ep.care_level, ep.medical_notes 
       FROM users u
       JOIN elderly_profiles ep ON u.id = ep.user_id
       WHERE ep.care_space_id = ?
       LIMIT 1`,
      [careSpaceId]
    );
    const elderly = elderlyRows.length > 0 ? elderlyRows[0] : { first_name: 'Patient', last_name: '' };

    // 2. Fetch last 7 days medicine logs
    const [logs] = await pool.execute(
      `SELECT ml.scheduled_for, ml.status, ml.action_time, m.name as medicine_name, m.dosage
       FROM medicine_logs ml
       JOIN medicine_schedules ms ON ml.schedule_id = ms.id
       JOIN medicines m ON ms.medicine_id = m.id
       WHERE ml.care_space_id = ?
         AND ml.scheduled_for >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)
         AND ml.scheduled_for <= NOW()
       ORDER BY ml.scheduled_for DESC`,
      [careSpaceId]
    );

    // 3. Compute stats
    const totalDoses = logs.length;
    const takenDoses = logs.filter(l => l.status === 'Taken' || l.status === 'Taken Late').length;
    const lateDoses = logs.filter(l => l.status === 'Taken Late').length;
    const missedDoses = logs.filter(l => l.status === 'Missed').length;
    const pendingDoses = logs.filter(l => l.status === 'Pending').length;
    const adherenceRate = totalDoses > 0 ? Math.round((takenDoses / totalDoses) * 100) : 100;

    // 4. Fetch confusion events in last 7 days
    const [confusionRows] = await pool.execute(
      `SELECT COUNT(*) as count FROM confusion_events 
       WHERE care_space_id = ? AND created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)`,
      [careSpaceId]
    );
    const confusionCount = confusionRows[0].count || 0;

    // 5. Generate PDF Document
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
       .text(`Generated on: ${new Date().toISOString().split('T')[0]} | Confidential Medical Record`, { align: 'left' });
    
    doc.moveDown(1);
    doc.strokeColor('#cccccc').lineWidth(1).moveTo(50, doc.y).lineTo(545, doc.y).stroke();
    doc.moveDown(1);

    // Patient & Family Details Box
    doc.fillColor('#222222').fontSize(12).text(`Patient Name: ${elderly.first_name} ${elderly.last_name}`);
    doc.fillColor('#444444').fontSize(10).text(`Care Space: ${spaceName} | Care Level: ${elderly.care_level || 'Needs Reminder'}`);
    if (elderly.medical_notes) {
      doc.text(`Medical Notes: ${elderly.medical_notes}`);
    }
    doc.moveDown(1);

    // Key Clinical Metrics Box
    doc.rect(50, doc.y, 495, 60).fillAndStroke('#f0f7f7', '#006666');
    const boxY = doc.y + 12;
    doc.fillColor('#006666').fontSize(16).text(`${adherenceRate}%`, 70, boxY, { width: 100, align: 'center' });
    doc.fontSize(9).fillColor('#333333').text('7-Day Adherence', 70, boxY + 22, { width: 100, align: 'center' });

    doc.fillColor('#222222').fontSize(14).text(`${takenDoses} / ${totalDoses}`, 180, boxY, { width: 100, align: 'center' });
    doc.fontSize(9).fillColor('#333333').text('Doses Taken', 180, boxY + 22, { width: 100, align: 'center' });

    doc.fillColor(lateDoses > 0 ? '#cc6600' : '#222222').fontSize(14).text(`${lateDoses}`, 290, boxY, { width: 90, align: 'center' });
    doc.fontSize(9).fillColor('#333333').text('Late Doses', 290, boxY + 22, { width: 90, align: 'center' });

    doc.fillColor(confusionCount > 0 ? '#b30000' : '#222222').fontSize(14).text(`${confusionCount}`, 390, boxY, { width: 120, align: 'center' });
    doc.fontSize(9).fillColor('#333333').text('Confusion Alerts', 390, boxY + 22, { width: 120, align: 'center' });

    doc.y = boxY + 55;
    doc.moveDown(1.5);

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

    if (logs.length === 0) {
      doc.fillColor('#666666').text('No medicine doses recorded in this 7-day period.', 60, currentY);
      currentY += 20;
    } else {
      logs.slice(0, 15).forEach((log) => {
        const timeStr = new Date(log.scheduled_for).toLocaleString('en-US', {
          month: 'short', day: 'numeric', hour: '2-digit', minute: '2-digit'
        });

        doc.fillColor('#333333').fontSize(9);
        doc.text(timeStr, 60, currentY, { width: 120 });
        doc.text(log.medicine_name || '', 180, currentY, { width: 130 });
        doc.text(log.dosage || '', 320, currentY, { width: 80 });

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
