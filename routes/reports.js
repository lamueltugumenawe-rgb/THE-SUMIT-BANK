const express = require('express');
const pool = require('../config/db');

const router = express.Router();

function requireAuth(req, res, next) {
    if (!req.session.user) {
        return res.status(401).json({ status: 'error', message: 'Authentication required' });
    }
    next();
}

// 1. Customer Portfolio View
router.get('/portfolio', requireAuth, async (req, res) => {
    try {
        const [rows] = await pool.query('SELECT * FROM v_customer_portfolio ORDER BY customer_id');
        res.json({ status: 'success', data: rows });
    } catch (error) {
        res.status(500).json({ status: 'error', message: error.message });
    }
});

// 2. Branch Financial Summary View
router.get('/branches', requireAuth, async (req, res) => {
    try {
        const [rows] = await pool.query('SELECT * FROM v_branch_financial_summary ORDER BY branch_id');
        res.json({ status: 'success', data: rows });
    } catch (error) {
        res.status(500).json({ status: 'error', message: error.message });
    }
});

// 3. Microfinance Loan Portfolio View
router.get('/loans', requireAuth, async (req, res) => {
    try {
        const [rows] = await pool.query('SELECT * FROM v_loan_portfolio_and_risk ORDER BY loan_id DESC');
        res.json({ status: 'success', data: rows });
    } catch (error) {
        res.status(500).json({ status: 'error', message: error.message });
    }
});

// 4. UN SDG 8 Financial Inclusion Metrics View
router.get('/sdg-metrics', requireAuth, async (req, res) => {
    try {
        const [rows] = await pool.query('SELECT * FROM v_sdg8_financial_inclusion_metrics');
        res.json({ status: 'success', data: rows[0] || {} });
    } catch (error) {
        res.status(500).json({ status: 'error', message: error.message });
    }
});

// 5. Teller Daily Balancing View
router.get('/teller-activity', requireAuth, async (req, res) => {
    try {
        const [rows] = await pool.query('SELECT * FROM v_teller_daily_activity ORDER BY transaction_date DESC');
        res.json({ status: 'success', data: rows });
    } catch (error) {
        res.status(500).json({ status: 'error', message: error.message });
    }
});

// 6. Security Audit Logs
router.get('/audit', requireAuth, async (req, res) => {
    try {
        const [rows] = await pool.query('SELECT * FROM audit_logs ORDER BY audit_id DESC LIMIT 50');
        res.json({ status: 'success', data: rows });
    } catch (error) {
        res.status(500).json({ status: 'error', message: error.message });
    }
});

// 7. AML Suspicious Transactions View
router.get('/aml', requireAuth, async (req, res) => {
    try {
        const [rows] = await pool.query('SELECT * FROM v_suspicious_aml_transactions ORDER BY transaction_date DESC');
        res.json({ status: 'success', data: rows });
    } catch (error) {
        res.status(500).json({ status: 'error', message: error.message });
    }
});

// 8. Accounts List (for UI Dropdowns)
router.get('/accounts', requireAuth, async (req, res) => {
    try {
        const [rows] = await pool.query(`
            SELECT 
                a.account_id, 
                a.account_number, 
                a.account_type, 
                a.balance, 
                a.currency, 
                a.account_status,
                CASE 
                    WHEN c.customer_type = 'INDIVIDUAL' THEN CONCAT(i.first_name, ' ', i.last_name)
                    WHEN c.customer_type = 'CORPORATE' THEN corp.company_name
                END AS customer_name
            FROM accounts a
            JOIN customers c ON a.customer_id = c.customer_id
            LEFT JOIN individual_customers i ON c.customer_id = i.customer_id
            LEFT JOIN corporate_customers corp ON c.customer_id = corp.customer_id
            WHERE a.account_status = 'ACTIVE'
            ORDER BY a.account_id
        `);
        res.json({ status: 'success', data: rows });
    } catch (error) {
        res.status(500).json({ status: 'error', message: error.message });
    }
});

// 9. Customers List (for Loan dropdowns)
router.get('/customers', requireAuth, async (req, res) => {
    try {
        const [rows] = await pool.query(`
            SELECT 
                c.customer_id,
                c.customer_type,
                CASE 
                    WHEN c.customer_type = 'INDIVIDUAL' THEN CONCAT(i.first_name, ' ', i.last_name)
                    WHEN c.customer_type = 'CORPORATE' THEN corp.company_name
                END AS customer_name,
                c.phone,
                c.district
            FROM customers c
            LEFT JOIN individual_customers i ON c.customer_id = i.customer_id
            LEFT JOIN corporate_customers corp ON c.customer_id = corp.customer_id
            WHERE c.customer_status = 'ACTIVE'
            ORDER BY c.customer_id
        `);
        res.json({ status: 'success', data: rows });
    } catch (error) {
        res.status(500).json({ status: 'error', message: error.message });
    }
});

module.exports = router;
