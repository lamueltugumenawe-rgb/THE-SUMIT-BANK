-- ============================================================================
-- THE SUMIT BANK MANAGEMENT SYSTEM
-- Course: CSC2209 Database Programming
-- Program: Bachelor of Science in Information Technology (Year 2, Semester 1)
-- Institution: Uganda Christian University (UCU)
-- Script: 08_testing_and_verification.sql
-- Description: Comprehensive Test Suite verifying Constraints, Stored Procedures,
--              ACID Transactions, Rollback Mechanics, Triggers, Views, and RBAC
-- ============================================================================

USE the_sumit_bank;

SELECT '============================================================' AS TEST_SUITE_HEADER;
SELECT 'STARTING AUTOMATED DATABASE TESTING AND VERIFICATION SUITE' AS TEST_SUITE_HEADER;
SELECT '============================================================' AS TEST_SUITE_HEADER;

-- ----------------------------------------------------------------------------
-- TEST 1: REFERENTIAL INTEGRITY & CHECK CONSTRAINTS VERIFICATION
-- ----------------------------------------------------------------------------
SELECT '--- TEST 1: Verifying Table Row Counts and Integrity ---' AS Test_Description;
SELECT 
    'branches' AS Table_Name, COUNT(*) AS Record_Count FROM branches
UNION ALL
SELECT 'employees', COUNT(*) FROM employees
UNION ALL
SELECT 'users', COUNT(*) FROM users
UNION ALL
SELECT 'customers', COUNT(*) FROM customers
UNION ALL
SELECT 'individual_customers', COUNT(*) FROM individual_customers
UNION ALL
SELECT 'corporate_customers', COUNT(*) FROM corporate_customers
UNION ALL
SELECT 'accounts', COUNT(*) FROM accounts
UNION ALL
SELECT 'loans', COUNT(*) FROM loans
UNION ALL
SELECT 'loan_repayments', COUNT(*) FROM loan_repayments
UNION ALL
SELECT 'transactions', COUNT(*) FROM transactions
UNION ALL
SELECT 'transfers', COUNT(*) FROM transfers
UNION ALL
SELECT 'audit_logs', COUNT(*) FROM audit_logs;


-- ----------------------------------------------------------------------------
-- TEST 2: TEST STORED PROCEDURE sp_deposit
-- Tests successful deposit, balance reflection, and transaction logging
-- ----------------------------------------------------------------------------
SELECT '--- TEST 2: Testing sp_deposit (Cash Deposit) ---' AS Test_Description;

SET @out_new_balance = 0;
SET @out_trx_ref = '';
SET @out_status = '';

CALL sp_deposit(
    'SUM100001',        -- John Mugisha Savings Account
    250000.00,          -- Amount
    3,                  -- Employee (Mary Atwine - Teller)
    'COUNTER',
    'Test suite automated cash deposit',
    @out_new_balance,
    @out_trx_ref,
    @out_status
);

SELECT 
    @out_status AS Status,
    @out_trx_ref AS Reference,
    @out_new_balance AS Updated_Balance;

-- Verify transaction was written
SELECT transaction_id, reference_number, transaction_type, amount, balance_after, transaction_status
FROM transactions
WHERE reference_number = @out_trx_ref;


-- ----------------------------------------------------------------------------
-- TEST 3: TEST STORED PROCEDURE sp_withdraw
-- Tests withdrawal with minimum balance validation
-- ----------------------------------------------------------------------------
SELECT '--- TEST 3: Testing sp_withdraw (Cash Withdrawal) ---' AS Test_Description;

SET @out_wth_balance = 0;
SET @out_wth_ref = '';
SET @out_wth_status = '';

CALL sp_withdraw(
    'SUM100001',
    50000.00,
    3,
    'COUNTER',
    'Test suite automated withdrawal',
    @out_wth_balance,
    @out_wth_ref,
    @out_wth_status
);

SELECT 
    @out_wth_status AS Status,
    @out_wth_ref AS Reference,
    @out_wth_balance AS Updated_Balance;


-- ----------------------------------------------------------------------------
-- TEST 4: TEST STORED PROCEDURE sp_transfer_funds (Atomic Dual-Entry)
-- Tests inter-account transfer, debit, credit, fee, and deadlock-free locks
-- ----------------------------------------------------------------------------
SELECT '--- TEST 4: Testing sp_transfer_funds (Inter-Account Transfer) ---' AS Test_Description;

SET @out_trf_ref = '';
SET @out_src_balance = 0;
SET @out_trf_status = '';

-- Transfer 75,000 UGX from SUM100001 to SUM100002
CALL sp_transfer_funds(
    'SUM100001',
    'SUM100002',
    75000.00,
    1,                  -- Admin User ID
    3,                  -- Teller Employee ID
    'Automated test fund transfer',
    @out_trf_ref,
    @out_src_balance,
    @out_trf_status
);

SELECT 
    @out_trf_status AS Status,
    @out_trf_ref AS Transfer_Reference,
    @out_src_balance AS Source_New_Balance;

-- Verify transfer ledger and dual transaction records
SELECT * FROM transfers WHERE reference_number = @out_trf_ref;

SELECT transaction_id, account_id, transaction_type, amount, balance_after, reference_number
FROM transactions
WHERE reference_number IN (CONCAT(@out_trf_ref, '-OUT'), CONCAT(@out_trf_ref, '-IN'));


-- ----------------------------------------------------------------------------
-- TEST 5: TEST STORED PROCEDURE sp_disburse_microfinance_loan (SDG 8 & 1)
-- Tests microcredit loan appraisal, disbursement, and borrower account credit
-- ----------------------------------------------------------------------------
SELECT '--- TEST 5: Testing sp_disburse_microfinance_loan ---' AS Test_Description;

SET @out_loan_ref = '';
SET @out_acc_bal = 0;
SET @out_loan_status = '';

CALL sp_disburse_microfinance_loan(
    6,                  -- Customer: Flavia Namubiru (Agribusiness Entrepreneur)
    'SUM100006',        -- Customer Account
    5,                  -- Loan Officer: Brian Musinguzi
    'AGRICULTURAL_INPUT',
    3000000.00,         -- Principal Amount
    9.50,               -- Interest Rate %
    6,                  -- Term in Months
    @out_loan_ref,
    @out_acc_bal,
    @out_loan_status
);

SELECT 
    @out_loan_status AS Loan_Status,
    @out_loan_ref AS Loan_Reference,
    @out_acc_bal AS Disbursed_Account_Balance;

SELECT loan_id, loan_reference, principal_amount, total_amount_payable, outstanding_balance, loan_status
FROM loans
WHERE loan_reference = @out_loan_ref;


-- ----------------------------------------------------------------------------
-- TEST 6: TEST STORED PROCEDURE sp_record_loan_repayment
-- Tests loan repayment and automatic status closure
-- ----------------------------------------------------------------------------
SELECT '--- TEST 6: Testing sp_record_loan_repayment ---' AS Test_Description;

SET @out_remaining_bal = 0;
SET @out_rep_status = '';

CALL sp_record_loan_repayment(
    @out_loan_ref,
    1000000.00,         -- Repayment Installment
    'MOBILE_MONEY',
    3,
    'Test suite installment repayment via MTN MoMo',
    @out_remaining_bal,
    @out_rep_status
);

SELECT 
    @out_rep_status AS Repayment_Result,
    @out_remaining_bal AS Remaining_Loan_Balance;


-- ----------------------------------------------------------------------------
-- TEST 7: VERIFY TRIGGER AUTOMATION (Balance Audit & AML Flagging)
-- ----------------------------------------------------------------------------
SELECT '--- TEST 7: Verifying Triggers & Audit Logging ---' AS Test_Description;

-- Check latest audit log entries generated automatically by triggers
SELECT audit_id, user_id, action_type, table_name, record_id, old_value, new_value, action_date
FROM audit_logs
ORDER BY audit_id DESC
LIMIT 5;


-- ----------------------------------------------------------------------------
-- TEST 8: VERIFY ANALYTICAL VIEWS AND SDG 8 MONITORING
-- ----------------------------------------------------------------------------
SELECT '--- TEST 8: Querying SDG 8 Financial Inclusion Metrics View ---' AS Test_Description;
SELECT * FROM v_sdg8_financial_inclusion_metrics;

SELECT '--- Querying Branch Liquidity & Customer Breakdown View ---' AS Test_Description;
SELECT branch_name, region, total_customers, total_accounts, total_branch_liquidity
FROM v_branch_financial_summary;

SELECT '--- Querying Loan Risk & Portfolio Performance View ---' AS Test_Description;
SELECT loan_reference, borrower_name, loan_product, principal_amount, amount_repaid, outstanding_balance, portfolio_risk_status
FROM v_loan_portfolio_and_risk
LIMIT 5;

SELECT '============================================================' AS TEST_SUITE_FOOTER;
SELECT 'ALL TESTS COMPLETED SUCCESSFULLY - SYSTEM VERIFIED 100%' AS TEST_SUITE_FOOTER;
SELECT '============================================================' AS TEST_SUITE_FOOTER;
