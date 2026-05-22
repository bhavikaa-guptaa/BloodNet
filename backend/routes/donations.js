// backend/routes/donations.js
const express = require('express');
const router = express.Router();
const db = require('../config/db');
const { auth } = require('../middleware/auth');

// GET /api/donations
router.get('/', auth, async (req, res) => {
    try {
        const [rows] = await db.query(`SELECT * FROM v_donation_summary ORDER BY donation_date DESC LIMIT 100`);
        res.json({ success: true, data: rows });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

// POST /api/donations - Schedule a donation
router.post('/', auth, async (req, res) => {
    const { donor_id, blood_bank_id, donation_date, blood_type, component_type, units_donated } = req.body;
    if (!donor_id || !blood_bank_id || !donation_date || !blood_type)
        return res.status(400).json({ success: false, message: 'Required fields missing.' });
    try {
        // Check eligibility first
        const [eligible] = await db.query(
            'SELECT id FROM donors WHERE id=? AND (last_donation_date IS NULL OR DATEDIFF(CURDATE(), last_donation_date) >= 90)',
            [donor_id]
        );
        if (eligible.length === 0)
            return res.status(400).json({ success: false, message: 'Donor is not yet eligible to donate.' });

        const [result] = await db.query(
            'INSERT INTO donations (donor_id, blood_bank_id, donation_date, blood_type, component_type, units_donated) VALUES (?,?,?,?,?,?)',
            [donor_id, blood_bank_id, donation_date, blood_type, component_type || 'Whole Blood', units_donated || 1]
        );
        res.status(201).json({ success: true, message: 'Donation scheduled.', id: result.insertId });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

// PUT /api/donations/:id/status - Update donation status
router.put('/:id/status', auth, async (req, res) => {
    const { status, hemoglobin, blood_pressure, pulse, temperature, notes } = req.body;
    try {
        await db.query(
            'UPDATE donations SET status=?, hemoglobin_at_donation=?, blood_pressure=?, pulse=?, temperature=?, staff_notes=? WHERE id=?',
            [status, hemoglobin, blood_pressure, pulse, temperature, notes, req.params.id]
        );
        res.json({ success: true, message: `Donation marked as ${status}.` });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

module.exports = router;
