// backend/routes/donors.js
const express = require('express');
const router = express.Router();
const db = require('../config/db');
const { auth } = require('../middleware/auth');

// GET /api/donors - List all donors
router.get('/', auth, async (req, res) => {
    try {
        const { search, blood_type, eligible } = req.query;
        let query = 'SELECT * FROM donors WHERE 1=1';
        const params = [];
        if (search) { query += ' AND (first_name LIKE ? OR last_name LIKE ? OR email LIKE ?)'; const s = `%${search}%`; params.push(s, s, s); }
        if (blood_type) { query += ' AND blood_type = ?'; params.push(blood_type); }
        if (eligible === 'true') { query += ' AND (last_donation_date IS NULL OR DATEDIFF(CURDATE(), last_donation_date) >= 90)'; }
        query += ' ORDER BY created_at DESC';
        const [rows] = await db.query(query, params);
        res.json({ success: true, data: rows, total: rows.length });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

// GET /api/donors/:id - Get single donor
router.get('/:id', auth, async (req, res) => {
    try {
        const [rows] = await db.query('SELECT * FROM donors WHERE id = ?', [req.params.id]);
        if (rows.length === 0) return res.status(404).json({ success: false, message: 'Donor not found.' });
        const [donations] = await db.query('SELECT d.*, bb.name as blood_bank_name FROM donations d JOIN blood_banks bb ON d.blood_bank_id = bb.id WHERE d.donor_id = ? ORDER BY d.donation_date DESC', [req.params.id]);
        res.json({ success: true, data: { ...rows[0], donations } });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

// POST /api/donors - Create donor
router.post('/', auth, async (req, res) => {
    const { first_name, last_name, email, phone, date_of_birth, gender, blood_type, address, city, weight_kg } = req.body;
    if (!first_name || !last_name || !email || !phone || !date_of_birth || !gender || !blood_type)
        return res.status(400).json({ success: false, message: 'Required fields missing.' });
    try {
        const [result] = await db.query(
            'INSERT INTO donors (first_name, last_name, email, phone, date_of_birth, gender, blood_type, address, city, weight_kg) VALUES (?,?,?,?,?,?,?,?,?,?)',
            [first_name, last_name, email, phone, date_of_birth, gender, blood_type, address, city, weight_kg]
        );
        res.status(201).json({ success: true, message: 'Donor registered successfully.', id: result.insertId });
    } catch (err) {
        if (err.code === 'ER_DUP_ENTRY') return res.status(409).json({ success: false, message: 'Email already registered.' });
        res.status(500).json({ success: false, message: err.message });
    }
});

// PUT /api/donors/:id - Update donor
router.put('/:id', auth, async (req, res) => {
    const { first_name, last_name, phone, address, city, weight_kg, is_eligible } = req.body;
    try {
        await db.query(
            'UPDATE donors SET first_name=?, last_name=?, phone=?, address=?, city=?, weight_kg=?, is_eligible=? WHERE id=?',
            [first_name, last_name, phone, address, city, weight_kg, is_eligible, req.params.id]
        );
        res.json({ success: true, message: 'Donor updated successfully.' });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

// GET /api/donors/:id/eligibility - Check eligibility
router.get('/:id/eligibility', auth, async (req, res) => {
    try {
        const [rows] = await db.query('CALL CheckDonorEligibility(?)', [req.params.id]);
        res.json({ success: true, data: rows[0][0] });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

module.exports = router;
