// backend/routes/recipients.js
const express = require('express');
const router = express.Router();
const db = require('../config/db');
const { auth } = require('../middleware/auth');

// GET /api/recipients
router.get('/', auth, async (req, res) => {
    try {
        const { search, blood_type, urgency } = req.query;
        let query = 'SELECT * FROM recipients WHERE 1=1';
        const params = [];
        if (search) { query += ' AND (first_name LIKE ? OR last_name LIKE ?)'; const s = `%${search}%`; params.push(s, s); }
        if (blood_type) { query += ' AND blood_type = ?'; params.push(blood_type); }
        if (urgency) { query += ' AND urgency_level = ?'; params.push(urgency); }
        query += ' ORDER BY FIELD(urgency_level,"Critical","Urgent","Normal"), created_at DESC';
        const [rows] = await db.query(query, params);
        res.json({ success: true, data: rows });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

// POST /api/recipients - Register recipient
router.post('/', auth, async (req, res) => {
    const { first_name, last_name, email, phone, date_of_birth, gender, blood_type, hospital_name, doctor_name, medical_condition, urgency_level, units_required } = req.body;
    if (!first_name || !last_name || !phone || !date_of_birth || !gender || !blood_type)
        return res.status(400).json({ success: false, message: 'Required fields missing.' });
    try {
        const [result] = await db.query(
            'INSERT INTO recipients (first_name, last_name, email, phone, date_of_birth, gender, blood_type, hospital_name, doctor_name, medical_condition, urgency_level, units_required) VALUES (?,?,?,?,?,?,?,?,?,?,?,?)',
            [first_name, last_name, email, phone, date_of_birth, gender, blood_type, hospital_name, doctor_name, medical_condition, urgency_level || 'Normal', units_required || 1]
        );
        res.status(201).json({ success: true, message: 'Recipient registered.', id: result.insertId });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

module.exports = router;
