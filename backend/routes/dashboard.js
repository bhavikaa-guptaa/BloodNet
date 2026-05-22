// backend/routes/dashboard.js
const express = require('express');
const router = express.Router();
const db = require('../config/db');
const { auth } = require('../middleware/auth');

// GET /api/dashboard/stats
router.get('/stats', auth, async (req, res) => {
    try {
        const [[donors]] = await db.query('SELECT COUNT(*) as total FROM donors');
        const [[recipients]] = await db.query('SELECT COUNT(*) as total FROM recipients');
        const [[donations]] = await db.query("SELECT COUNT(*) as total FROM donations WHERE status='Completed'");
        const [[pending]] = await db.query("SELECT COUNT(*) as total FROM blood_requests WHERE status IN ('Pending','Approved')");
        const [[critical]] = await db.query("SELECT COUNT(*) as total FROM blood_requests WHERE urgency_level='Critical' AND status='Pending'");
        const [[totalUnits]] = await db.query('SELECT SUM(units_available - units_reserved) as total FROM blood_inventory');
        const [lowStock] = await db.query('SELECT COUNT(*) as total FROM blood_inventory WHERE units_available <= minimum_threshold');
        const [bloodTypeSummary] = await db.query(
            'SELECT blood_type, SUM(units_available) as total_units FROM blood_inventory GROUP BY blood_type ORDER BY blood_type'
        );
        const [recentDonations] = await db.query(
            'SELECT * FROM v_donation_summary WHERE status="Completed" ORDER BY donation_date DESC LIMIT 5'
        );
        res.json({
            success: true,
            data: {
                total_donors: donors.total,
                total_recipients: recipients.total,
                total_donations: donations.total,
                pending_requests: pending.total,
                critical_requests: critical.total,
                available_units: totalUnits.total || 0,
                low_stock_count: lowStock[0].total,
                blood_type_summary: bloodTypeSummary,
                recent_donations: recentDonations
            }
        });
    } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

module.exports = router;
