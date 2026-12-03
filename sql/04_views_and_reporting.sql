-- ============================================================================
-- THE SUMIT BANK MANAGEMENT SYSTEM
-- Course: CSC2209 Database Programming
-- Program: Bachelor of Science in Information Technology (Year 2, Semester 1)
-- Institution: Uganda Christian University (UCU)
-- Script: 04_views_and_reporting.sql
-- Description: Analytical Views answering Stakeholder Needs and UN SDG 8 / SDG 1
--              Monitoring (Financial Inclusion, Risk Assessment, Teller Balancing)
-- ============================================================================

USE the_sumit_bank;

-- ----------------------------------------------------------------------------
-- VIEW 1: v_customer_portfolio
-- Provides a 360-degree unified view of all bank customers (Individuals & SMEs)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_customer_portfolio AS
SELECT 
    c.customer_id,
    c.customer_type,
    CASE 
        WHEN c.customer_type = 'INDIVIDUAL' THEN CONCAT(i.first_name, ' ', i.last_name)
        WHEN c.customer_type = 'CORPORATE' THEN corp.company_name
        ELSE 'UNKNOWN'
    END AS customer_display_name,
    CASE 
        WHEN c.customer_type = 'INDIVIDUAL' THEN i.gender
        ELSE 'CORPORATE_ENTITY'
    END AS gender_or_entity,
    CASE 
        WHEN c.customer_type = 'INDIVIDUAL' THEN i.national_id
        WHEN c.customer_type = 'CORPORATE' THEN corp.tax_identification_number
    END AS national_id_or_tin,
    c.phone,
    c.email,
    c.district,
    b.branch_name,
    a.account_number,
    a.account_type,
    a.balance AS current_balance,
    a.currency,
    a.account_status
FROM customers c
LEFT JOIN individual_customers i ON c.customer_id = i.customer_id
LEFT JOIN corporate_customers corp ON c.customer_id = corp.customer_id
JOIN branches b ON c.branch_id = b.branch_id
LEFT JOIN accounts a ON c.customer_id = a.customer_id;

-- ----------------------------------------------------------------------------
-- VIEW 2: v_branch_financial_summary
-- Aggregates branch performance: liquidity, account count, average balances
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_branch_financial_summary AS
SELECT 
    b.branch_id,
    b.branch_name,
    b.region,
    b.location,
    COUNT(DISTINCT c.customer_id) AS total_customers,
    COUNT(DISTINCT a.account_id) AS total_accounts,
    COALESCE(SUM(CASE WHEN a.account_type = 'SAVINGS' THEN a.balance ELSE 0 END), 0) AS total_savings_deposits,
    COALESCE(SUM(CASE WHEN a.account_type = 'CURRENT' THEN a.balance ELSE 0 END), 0) AS total_current_deposits,
    COALESCE(SUM(a.balance), 0) AS total_branch_liquidity,
    ROUND(COALESCE(AVG(a.balance), 0), 2) AS average_account_balance
FROM branches b
LEFT JOIN customers c ON b.branch_id = c.branch_id
LEFT JOIN accounts a ON b.branch_id = a.branch_id
GROUP BY b.branch_id, b.branch_name, b.region, b.location;

-- ----------------------------------------------------------------------------
-- VIEW 3: v_daily_transaction_summary
-- Daily ledger trends categorized by transaction type, channel, and volume
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_daily_transaction_summary AS
SELECT 
    DATE(t.transaction_date) AS transaction_day,
    t.transaction_type,
    t.channel,
    COUNT(*) AS transaction_count,
    SUM(t.amount) AS total_volume_ugx,
    ROUND(AVG(t.amount), 2) AS average_amount_ugx,
    MIN(t.amount) AS min_amount_ugx,
    MAX(t.amount) AS max_amount_ugx
FROM transactions t
WHERE t.transaction_status = 'SUCCESS'
GROUP BY DATE(t.transaction_date), t.transaction_type, t.channel;

-- ----------------------------------------------------------------------------
-- VIEW 4: v_loan_portfolio_and_risk
-- Tracks microfinance lending performance, repayments, and risk grading
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_loan_portfolio_and_risk AS
SELECT 
    l.loan_id,
    l.loan_reference,
    CASE 
        WHEN c.customer_type = 'INDIVIDUAL' THEN CONCAT(i.first_name, ' ', i.last_name)
        WHEN c.customer_type = 'CORPORATE' THEN corp.company_name
    END AS borrower_name,
    c.customer_type,
    l.loan_product,
    l.principal_amount,
    l.interest_rate_percent,
    l.total_amount_payable,
    l.amount_repaid,
    l.outstanding_balance,
    ROUND((l.amount_repaid / l.total_amount_payable) * 100, 2) AS repayment_rate_percentage,
    l.disbursement_date,
    l.due_date,
    DATEDIFF(l.due_date, CURDATE()) AS days_remaining,
    CASE 
        WHEN l.loan_status = 'CLOSED' THEN 'FULLY_REPAID'
        WHEN DATEDIFF(l.due_date, CURDATE()) < 0 AND l.outstanding_balance > 0 THEN 'OVERDUE_DEFAULT_RISK'
        WHEN DATEDIFF(l.due_date, CURDATE()) <= 30 AND l.outstanding_balance > 0 THEN 'DUE_SOON_ATTENTION'
        ELSE 'PERFORMING_GOOD'
    END AS portfolio_risk_status,
    CONCAT(e.first_name, ' ', e.last_name) AS assigned_loan_officer
FROM loans l
JOIN customers c ON l.customer_id = c.customer_id
LEFT JOIN individual_customers i ON c.customer_id = i.customer_id
LEFT JOIN corporate_customers corp ON c.customer_id = corp.customer_id
JOIN employees e ON l.loan_officer_id = e.employee_id;

-- ----------------------------------------------------------------------------
-- VIEW 5: v_sdg8_financial_inclusion_metrics
-- UN SDG 8 (Target 8.10) & SDG 1 (Target 1.4) Specific Performance Indicators:
-- Measures access to microfinance, women entrepreneurship, and rural reach
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_sdg8_financial_inclusion_metrics AS
SELECT 
    'Microfinance Credit Disbursed to Smallholders & SMEs' AS indicator_title,
    COUNT(l.loan_id) AS total_loans_issued,
    SUM(l.principal_amount) AS total_credit_disbursed_ugx,
    SUM(l.amount_repaid) AS total_repaid_ugx,
    ROUND((SUM(l.amount_repaid) / SUM(l.total_amount_payable)) * 100, 2) AS overall_recovery_rate_pct,
    SUM(CASE WHEN l.loan_product IN ('AGRICULTURAL_INPUT', 'WOMEN_IN_BUSINESS', 'EMERGENCY_MICRO') THEN 1 ELSE 0 END) AS vulnerable_groups_loan_count,
    ROUND(SUM(CASE WHEN l.loan_product IN ('AGRICULTURAL_INPUT', 'WOMEN_IN_BUSINESS', 'EMERGENCY_MICRO') THEN l.principal_amount ELSE 0 END) / SUM(l.principal_amount) * 100, 2) AS grassroots_inclusion_share_pct
FROM loans l;

-- ----------------------------------------------------------------------------
-- VIEW 6: v_teller_daily_activity
-- Daily cash balancing sheet for frontline tellers (operational audit)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_teller_daily_activity AS
SELECT 
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS teller_name,
    b.branch_name,
    DATE(t.transaction_date) AS transaction_date,
    COUNT(t.transaction_id) AS total_transactions_handled,
    COALESCE(SUM(CASE WHEN t.transaction_type = 'DEPOSIT' THEN t.amount ELSE 0 END), 0) AS total_cash_received,
    COALESCE(SUM(CASE WHEN t.transaction_type = 'WITHDRAWAL' THEN t.amount ELSE 0 END), 0) AS total_cash_disbursed,
    (COALESCE(SUM(CASE WHEN t.transaction_type = 'DEPOSIT' THEN t.amount ELSE 0 END), 0) - 
     COALESCE(SUM(CASE WHEN t.transaction_type = 'WITHDRAWAL' THEN t.amount ELSE 0 END), 0)) AS net_counter_cash_position
FROM employees e
JOIN branches b ON e.branch_id = b.branch_id
JOIN transactions t ON e.employee_id = t.employee_id
WHERE e.position = 'TELLER'
GROUP BY e.employee_id, teller_name, b.branch_name, DATE(t.transaction_date);

-- ----------------------------------------------------------------------------
-- VIEW 7: v_suspicious_aml_transactions
-- Anti-Money Laundering & Compliance View: flags transactions > 5,000,000 UGX
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_suspicious_aml_transactions AS
SELECT 
    t.transaction_id,
    t.reference_number,
    t.transaction_date,
    t.transaction_type,
    t.amount AS amount_ugx,
    t.channel,
    a.account_number,
    CASE 
        WHEN c.customer_type = 'INDIVIDUAL' THEN CONCAT(i.first_name, ' ', i.last_name)
        WHEN c.customer_type = 'CORPORATE' THEN corp.company_name
    END AS account_holder,
    c.customer_type,
    b.branch_name,
    'LARGE_TRANSACTION_AML_THRESHOLD_EXCEEDED' AS compliance_flag
FROM transactions t
JOIN accounts a ON t.account_id = a.account_id
JOIN customers c ON a.customer_id = c.customer_id
LEFT JOIN individual_customers i ON c.customer_id = i.customer_id
LEFT JOIN corporate_customers corp ON c.customer_id = corp.customer_id
JOIN branches b ON a.branch_id = b.branch_id
WHERE t.amount >= 5000000.00;
