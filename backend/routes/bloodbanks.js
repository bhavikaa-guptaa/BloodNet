// backend/routes/bloodbanks.js
const express = require('express');
const router = express.Router();
const db = require('../config/db');
const { auth, adminOnly } = require('../middleware/auth');

// GET /api/bloodbanks
router.get('/', auth, async (req, res) => {
    try {
        const [rows] = await db.query('SELECT * FROM blood_banks WHERE is_active=1 ORDER BY name');
        res.json({ success: true, data: rows });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

// POST /api/bloodbanks
router.post('/', auth, adminOnly, async (req, res) => {
    const { name, address, city, phone, email, license_number, operating_hours } = req.body;
    if (!name || !address || !city || !phone || !email || !license_number)
        return res.status(400).json({ success: false, message: 'Required fields missing.' });
    try {
        const [result] = await db.query(
            'INSERT INTO blood_banks (name, address, city, phone, email, license_number, operating_hours) VALUES (?,?,?,?,?,?,?)',
            [name, address, city, phone, email, license_number, operating_hours]
        );
        res.status(201).json({ success: true, message: 'Blood bank added.', id: result.insertId });
    } catch (err) {
        if (err.code === 'ER_DUP_ENTRY') return res.status(409).json({ success: false, message: 'Email or license already exists.' });
        res.status(500).json({ success: false, message: err.message });
    }
});

module.exports = router;
