// backend/routes/requests.js
const express = require('express');
const router = express.Router();
const db = require('../config/db');
const { auth } = require('../middleware/auth');

// GET /api/requests - All blood requests
router.get('/', auth, async (req, res) => {
    try {
        const [rows] = await db.query(`SELECT * FROM v_pending_requests ORDER BY FIELD(urgency_level,'Critical','Urgent','Normal'), request_date ASC`);
        res.json({ success: true, data: rows });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

// GET /api/requests/all - All requests (any status)
router.get('/all', auth, async (req, res) => {
    try {
        const [rows] = await db.query(`
            SELECT br.*, CONCAT(r.first_name,' ',r.last_name) AS recipient_name,
                   r.blood_type, bb.name AS blood_bank
            FROM blood_requests br
            JOIN recipients r ON br.recipient_id = r.id
            JOIN blood_banks bb ON br.blood_bank_id = bb.id
            ORDER BY br.created_at DESC`);
        res.json({ success: true, data: rows });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

// POST /api/requests - Create blood request
router.post('/', auth, async (req, res) => {
    const { recipient_id, blood_bank_id, blood_type, component_type, units_requested, urgency_level, required_by_date, notes } = req.body;
    if (!recipient_id || !blood_bank_id || !blood_type || !units_requested)
        return res.status(400).json({ success: false, message: 'Required fields missing.' });
    try {
        // Check inventory availability
        const [inv] = await db.query(
            'SELECT units_available, units_reserved FROM blood_inventory WHERE blood_bank_id=? AND blood_type=? AND component_type=?',
            [blood_bank_id, blood_type, component_type || 'Whole Blood']
        );
        if (inv.length === 0 || (inv[0].units_available - inv[0].units_reserved) < units_requested)
            return res.status(400).json({ success: false, message: 'Insufficient blood units available.' });

        const [result] = await db.query(
            'INSERT INTO blood_requests (recipient_id, blood_bank_id, blood_type, component_type, units_requested, urgency_level, required_by_date, notes) VALUES (?,?,?,?,?,?,?,?)',
            [recipient_id, blood_bank_id, blood_type, component_type || 'Whole Blood', units_requested, urgency_level || 'Normal', required_by_date, notes]
        );

        // Reserve the units
        await db.query(
            'UPDATE blood_inventory SET units_reserved = units_reserved + ? WHERE blood_bank_id=? AND blood_type=? AND component_type=?',
            [units_requested, blood_bank_id, blood_type, component_type || 'Whole Blood']
        );

        res.status(201).json({ success: true, message: 'Blood request submitted.', id: result.insertId });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

// PUT /api/requests/:id/status - Approve/Reject/Fulfill
router.put('/:id/status', auth, async (req, res) => {
    const { status, rejection_reason, approved_by } = req.body;
    try {
        let query = 'UPDATE blood_requests SET status=?';
        const params = [status];
        if (status === 'Fulfilled') { query += ', fulfilled_date=NOW()'; }
        if (rejection_reason) { query += ', rejection_reason=?'; params.push(rejection_reason); }
        if (approved_by) { query += ', approved_by=?'; params.push(approved_by); }
        query += ' WHERE id=?';
        params.push(req.params.id);
        await db.query(query, params);
        res.json({ success: true, message: `Request ${status}.` });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

module.exports = router;
