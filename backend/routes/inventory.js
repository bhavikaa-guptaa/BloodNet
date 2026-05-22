// backend/routes/inventory.js
const express = require('express');
const router = express.Router();
const db = require('../config/db');
const { auth } = require('../middleware/auth');

// GET /api/inventory - Full inventory summary
router.get('/', auth, async (req, res) => {
    try {
        const [rows] = await db.query('CALL GetInventorySummary()');
        res.json({ success: true, data: rows[0] });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

// GET /api/inventory/alerts - Low stock alerts
router.get('/alerts', auth, async (req, res) => {
    try {
        const [rows] = await db.query(`
            SELECT bb.name AS blood_bank, bi.blood_type, bi.component_type,
                   bi.units_available, bi.minimum_threshold, bi.expiry_date,
                   CASE WHEN bi.units_available <= 0 THEN 'Out of Stock'
                        WHEN bi.units_available <= bi.minimum_threshold THEN 'Critical'
                        ELSE 'Low' END AS alert_level
            FROM blood_inventory bi
            JOIN blood_banks bb ON bi.blood_bank_id = bb.id
            WHERE bi.units_available <= bi.minimum_threshold * 2
            ORDER BY bi.units_available ASC`);
        res.json({ success: true, data: rows });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

// PUT /api/inventory/:id - Update inventory units
router.put('/:id', auth, async (req, res) => {
    const { units_available, expiry_date } = req.body;
    try {
        await db.query('UPDATE blood_inventory SET units_available=?, expiry_date=? WHERE id=?',
            [units_available, expiry_date, req.params.id]);
        res.json({ success: true, message: 'Inventory updated.' });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

module.exports = router;
