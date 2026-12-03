const express = require('express');
const pool = require('../config/db');

const router = express.Router();

// Helper middleware to check authentication
function requireAuth(req, res, next) {
    if (!req.session.user) {
        return res.status(401).json({
            status: 'error',
            message: 'Authentication required. Please log in.'
        });
    }
    next();
}

// 1. CASH DEPOSIT
router.post('/deposit', requireAuth, async (req, res) => {
    try {
        const { account_number, amount, channel, description } = req.body;
        const employee_id = req.session.user.user_id;

        if (!account_number || !amount || Number(amount) <= 0) {
            return res.status(400).json({
                status: 'error',
                message: 'Account number and a valid positive amount are required.'
            });
        }

        await pool.query('SET @bal = 0, @ref = "", @stat = ""');
        await pool.query(
            'CALL sp_deposit(?, ?, ?, ?, ?, @bal, @ref, @stat)',
            [account_number.trim(), amount, employee_id, channel || 'COUNTER', description || 'Counter cash deposit']
        );
        const [rows] = await pool.query('SELECT @bal AS new_balance, @ref AS trx_ref, @stat AS status_message');

        res.json({
            status: 'success',
            message: rows[0].status_message,
            reference: rows[0].trx_ref,
            new_balance: rows[0].new_balance
        });
    } catch (error) {
        console.error('Deposit error:', error.message);
        res.status(400).json({
            status: 'error',
            message: error.sqlMessage || error.message
        });
    }
});

// 2. CASH WITHDRAWAL
router.post('/withdraw', requireAuth, async (req, res) => {
    try {
        const { account_number, amount, channel, description } = req.body;
        const employee_id = req.session.user.user_id;

        if (!account_number || !amount || Number(amount) <= 0) {
            return res.status(400).json({
                status: 'error',
                message: 'Account number and a valid positive amount are required.'
            });
        }

        await pool.query('SET @bal = 0, @ref = "", @stat = ""');
        await pool.query(
            'CALL sp_withdraw(?, ?, ?, ?, ?, @bal, @ref, @stat)',
            [account_number.trim(), amount, employee_id, channel || 'COUNTER', description || 'Counter cash withdrawal']
        );
        const [rows] = await pool.query('SELECT @bal AS new_balance, @ref AS trx_ref, @stat AS status_message');

        res.json({
            status: 'success',
            message: rows[0].status_message,
            reference: rows[0].trx_ref,
            new_balance: rows[0].new_balance
        });
    } catch (error) {
        console.error('Withdrawal error:', error.message);
        res.status(400).json({
            status: 'error',
            message: error.sqlMessage || error.message
        });
    }
});

// 3. INTER-ACCOUNT TRANSFER
router.post('/transfer', requireAuth, async (req, res) => {
    try {
        const { source_account_number, destination_account_number, amount, description } = req.body;
        const user_id = req.session.user.user_id;

        if (!source_account_number || !destination_account_number || !amount || Number(amount) <= 0) {
            return res.status(400).json({
                status: 'error',
                message: 'Source account, destination account, and a positive amount are required.'
            });
        }

        if (source_account_number.trim() === destination_account_number.trim()) {
            return res.status(400).json({
                status: 'error',
                message: 'Source and destination accounts must be different.'
            });
        }

        await pool.query('SET @ref = "", @bal = 0, @stat = ""');
        await pool.query(
            'CALL sp_transfer_funds(?, ?, ?, ?, ?, ?, @ref, @bal, @stat)',
            [source_account_number.trim(), destination_account_number.trim(), amount, user_id, user_id, description || 'Web fund transfer']
        );
        const [rows] = await pool.query('SELECT @ref AS transfer_ref, @bal AS new_source_balance, @stat AS status_message');

        res.json({
            status: 'success',
            message: rows[0].status_message,
            reference: rows[0].transfer_ref,
            new_source_balance: rows[0].new_source_balance
        });
    } catch (error) {
        console.error('Transfer error:', error.message);
        res.status(400).json({
            status: 'error',
            message: error.sqlMessage || error.message
        });
    }
});

// 4. DISBURSE MICROFINANCE LOAN (SDG 8 & 1)
router.post('/disburse-loan', requireAuth, async (req, res) => {
    try {
        const { customer_id, account_number, loan_product, principal, interest_rate, term_months } = req.body;
        const loan_officer_id = req.session.user.user_id;

        if (!customer_id || !account_number || !loan_product || !principal || !interest_rate || !term_months) {
            return res.status(400).json({
                status: 'error',
                message: 'All loan appraisal fields are required.'
            });
        }

        await pool.query('SET @loan_ref = "", @acc_bal = 0, @stat = ""');
        await pool.query(
            'CALL sp_disburse_microfinance_loan(?, ?, ?, ?, ?, ?, ?, @loan_ref, @acc_bal, @stat)',
            [customer_id, account_number.trim(), loan_officer_id, loan_product, principal, interest_rate, term_months]
        );
        const [rows] = await pool.query('SELECT @loan_ref AS loan_ref, @acc_bal AS new_balance, @stat AS status_message');

        res.json({
            status: 'success',
            message: rows[0].status_message,
            loan_reference: rows[0].loan_ref,
            disbursed_account_balance: rows[0].new_balance
        });
    } catch (error) {
        console.error('Loan disbursement error:', error.message);
        res.status(400).json({
            status: 'error',
            message: error.sqlMessage || error.message
        });
    }
});

// 5. RECORD LOAN REPAYMENT
router.post('/repay-loan', requireAuth, async (req, res) => {
    try {
        const { loan_reference, amount, payment_method, notes } = req.body;
        const employee_id = req.session.user.user_id;

        if (!loan_reference || !amount || Number(amount) <= 0) {
            return res.status(400).json({
                status: 'error',
                message: 'Loan reference and a positive repayment amount are required.'
            });
        }

        await pool.query('SET @rem_bal = 0, @rep_stat = ""');
        await pool.query(
            'CALL sp_record_loan_repayment(?, ?, ?, ?, ?, @rem_bal, @rep_stat)',
            [loan_reference.trim(), amount, payment_method || 'CASH', employee_id, notes || 'Web portal installment repayment']
        );
        const [rows] = await pool.query('SELECT @rem_bal AS remaining_balance, @rep_stat AS repayment_status');

        res.json({
            status: 'success',
            repayment_status: rows[0].repayment_status,
            remaining_balance: rows[0].remaining_balance
        });
    } catch (error) {
        console.error('Loan repayment error:', error.message);
        res.status(400).json({
            status: 'error',
            message: error.sqlMessage || error.message
        });
    }
});

module.exports = router;
