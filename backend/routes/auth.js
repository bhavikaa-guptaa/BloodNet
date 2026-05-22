// backend/routes/auth.js
const express = require('express');
const router = express.Router();
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const db = require('../config/db');
require('dotenv').config();

// POST /api/auth/login
router.post('/login', async (req, res) => {
    const { username, password } = req.body;
    if (!username || !password)
        return res.status(400).json({ success: false, message: 'Username and password required.' });
    try {
        const [rows] = await db.query(
            'SELECT * FROM users WHERE username = ? AND is_active = 1', [username]
        );
        if (rows.length === 0)
            return res.status(401).json({ success: false, message: 'Invalid credentials.' });

        const user = rows[0];
        const match = await bcrypt.compare(password, user.password_hash);
        if (!match)
            return res.status(401).json({ success: false, message: 'Invalid credentials.' });

        await db.query('UPDATE users SET last_login = NOW() WHERE id = ?', [user.id]);

        const token = jwt.sign(
            { id: user.id, username: user.username, role: user.role, blood_bank_id: user.blood_bank_id },
            process.env.JWT_SECRET,
            { expiresIn: process.env.JWT_EXPIRES_IN || '24h' }
        );
        res.json({
            success: true,
            token,
            user: { id: user.id, username: user.username, full_name: user.full_name, role: user.role, email: user.email }
        });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
});

// POST /api/auth/register
router.post('/register', async (req, res) => {
    const { username, password, full_name, email, phone, role, blood_bank_id } = req.body;
    if (!username || !password || !full_name || !email)
        return res.status(400).json({ success: false, message: 'Required fields missing.' });
    try {
        const hash = await bcrypt.hash(password, 10);
        await db.query(
            'INSERT INTO users (username, password_hash, full_name, email, phone, role, blood_bank_id) VALUES (?,?,?,?,?,?,?)',
            [username, hash, full_name, email, phone || null, role || 'Staff', blood_bank_id || null]
        );
        res.status(201).json({ success: true, message: 'User created successfully.' });
    } catch (err) {
        if (err.code === 'ER_DUP_ENTRY')
            return res.status(409).json({ success: false, message: 'Username or email already exists.' });
        res.status(500).json({ success: false, message: err.message });
    }
});

module.exports = router;
