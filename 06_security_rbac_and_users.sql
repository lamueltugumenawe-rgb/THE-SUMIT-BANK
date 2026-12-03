-- ============================================================================
-- THE SUMIT BANK MANAGEMENT SYSTEM
-- Course: CSC2209 Database Programming
-- Program: Bachelor of Science in Information Technology (Year 2, Semester 1)
-- Institution: Uganda Christian University (UCU)
-- Script: 06_security_rbac_and_users.sql
-- Description: Role-Based Access Control (RBAC), User Management, and Principle
--              of Least Privilege (PoLP) enforcement across stakeholders
-- ============================================================================

USE the_sumit_bank;

-- ----------------------------------------------------------------------------
-- 1. DROP EXISTING USERS AND ROLES IF PRESENT
-- ----------------------------------------------------------------------------
DROP USER IF EXISTS 'admin_user'@'localhost';
DROP USER IF EXISTS 'manager_kampala'@'localhost';
DROP USER IF EXISTS 'teller_kabale'@'localhost';
DROP USER IF EXISTS 'loanofficer_mbarara'@'localhost';
DROP USER IF EXISTS 'compliance_auditor'@'localhost';

DROP ROLE IF EXISTS 'role_bank_admin';
DROP ROLE IF EXISTS 'role_branch_manager';
DROP ROLE IF EXISTS 'role_bank_teller';
DROP ROLE IF EXISTS 'role_loan_officer';
DROP ROLE IF EXISTS 'role_compliance_auditor';

-- ----------------------------------------------------------------------------
-- 2. CREATE ROLES
-- ----------------------------------------------------------------------------
CREATE ROLE 'role_bank_admin';
CREATE ROLE 'role_branch_manager';
CREATE ROLE 'role_bank_teller';
CREATE ROLE 'role_loan_officer';
CREATE ROLE 'role_compliance_auditor';

-- ----------------------------------------------------------------------------
-- 3. GRANT PRIVILEGES TO ROLES (Principle of Least Privilege)
-- ----------------------------------------------------------------------------

-- A. ADMIN ROLE: Full database administration and object management
GRANT ALL PRIVILEGES ON the_sumit_bank.* TO 'role_bank_admin';

-- B. BRANCH MANAGER ROLE: Operational oversight, reporting views, approval
GRANT SELECT ON the_sumit_bank.* TO 'role_branch_manager';
GRANT UPDATE (customer_status) ON the_sumit_bank.customers TO 'role_branch_manager';
GRANT UPDATE (account_status) ON the_sumit_bank.accounts TO 'role_branch_manager';
GRANT UPDATE (loan_status) ON the_sumit_bank.loans TO 'role_branch_manager';
GRANT EXECUTE ON the_sumit_bank.* TO 'role_branch_manager';

-- C. BANK TELLER ROLE: Daily counter deposits, withdrawals, fund transfers
-- Least privilege: Cannot modify schemas, cannot delete, cannot view audit logs
GRANT SELECT ON the_sumit_bank.branches TO 'role_bank_teller';
GRANT SELECT ON the_sumit_bank.customers TO 'role_bank_teller';
GRANT SELECT ON the_sumit_bank.individual_customers TO 'role_bank_teller';
GRANT SELECT ON the_sumit_bank.corporate_customers TO 'role_bank_teller';
GRANT SELECT ON the_sumit_bank.accounts TO 'role_bank_teller';
GRANT SELECT ON the_sumit_bank.savings_accounts TO 'role_bank_teller';
GRANT SELECT ON the_sumit_bank.current_accounts TO 'role_bank_teller';
GRANT SELECT ON the_sumit_bank.transactions TO 'role_bank_teller';
GRANT SELECT ON the_sumit_bank.v_customer_portfolio TO 'role_bank_teller';
GRANT SELECT ON the_sumit_bank.v_teller_daily_activity TO 'role_bank_teller';
GRANT EXECUTE ON PROCEDURE the_sumit_bank.sp_deposit TO 'role_bank_teller';
GRANT EXECUTE ON PROCEDURE the_sumit_bank.sp_withdraw TO 'role_bank_teller';
GRANT EXECUTE ON PROCEDURE the_sumit_bank.sp_transfer_funds TO 'role_bank_teller';

-- D. LOAN OFFICER ROLE: Microfinance loan appraisal, disbursement & repayments (SDG 8)
GRANT SELECT ON the_sumit_bank.customers TO 'role_loan_officer';
GRANT SELECT ON the_sumit_bank.individual_customers TO 'role_loan_officer';
GRANT SELECT ON the_sumit_bank.corporate_customers TO 'role_loan_officer';
GRANT SELECT ON the_sumit_bank.accounts TO 'role_loan_officer';
GRANT SELECT ON the_sumit_bank.loans TO 'role_loan_officer';
GRANT SELECT ON the_sumit_bank.loan_repayments TO 'role_loan_officer';
GRANT SELECT ON the_sumit_bank.v_loan_portfolio_and_risk TO 'role_loan_officer';
GRANT SELECT ON the_sumit_bank.v_sdg8_financial_inclusion_metrics TO 'role_loan_officer';
GRANT EXECUTE ON PROCEDURE the_sumit_bank.sp_disburse_microfinance_loan TO 'role_loan_officer';
GRANT EXECUTE ON PROCEDURE the_sumit_bank.sp_record_loan_repayment TO 'role_loan_officer';

-- E. COMPLIANCE AUDITOR ROLE: Read-only forensics, AML alerts, SDG metric validation
-- Least privilege: Strictly read-only on views and logs, zero data manipulation privileges
GRANT SELECT ON the_sumit_bank.audit_logs TO 'role_compliance_auditor';
GRANT SELECT ON the_sumit_bank.v_suspicious_aml_transactions TO 'role_compliance_auditor';
GRANT SELECT ON the_sumit_bank.v_sdg8_financial_inclusion_metrics TO 'role_compliance_auditor';
GRANT SELECT ON the_sumit_bank.v_daily_transaction_summary TO 'role_compliance_auditor';
GRANT SELECT ON the_sumit_bank.v_branch_financial_summary TO 'role_compliance_auditor';
GRANT SELECT ON the_sumit_bank.v_customer_portfolio TO 'role_compliance_auditor';

-- ----------------------------------------------------------------------------
-- 4. CREATE DATABASE USERS AND ASSIGN PASSWORDS
-- ----------------------------------------------------------------------------
CREATE USER 'admin_user'@'localhost' IDENTIFIED BY 'Admin@Sumit2026!';
CREATE USER 'manager_kampala'@'localhost' IDENTIFIED BY 'Manager@Sumit2026!';
CREATE USER 'teller_kabale'@'localhost' IDENTIFIED BY 'Teller@Sumit2026!';
CREATE USER 'loanofficer_mbarara'@'localhost' IDENTIFIED BY 'Loan@Sumit2026!';
CREATE USER 'compliance_auditor'@'localhost' IDENTIFIED BY 'Auditor@Sumit2026!';

-- ----------------------------------------------------------------------------
-- 5. ASSIGN ROLES TO USERS & ACTIVATE AS DEFAULT
-- ----------------------------------------------------------------------------
GRANT 'role_bank_admin' TO 'admin_user'@'localhost';
GRANT 'role_branch_manager' TO 'manager_kampala'@'localhost';
GRANT 'role_bank_teller' TO 'teller_kabale'@'localhost';
GRANT 'role_loan_officer' TO 'loanofficer_mbarara'@'localhost';
GRANT 'role_compliance_auditor' TO 'compliance_auditor'@'localhost';

SET DEFAULT ROLE 'role_bank_admin' TO 'admin_user'@'localhost';
SET DEFAULT ROLE 'role_branch_manager' TO 'manager_kampala'@'localhost';
SET DEFAULT ROLE 'role_bank_teller' TO 'teller_kabale'@'localhost';
SET DEFAULT ROLE 'role_loan_officer' TO 'loanofficer_mbarara'@'localhost';
SET DEFAULT ROLE 'role_compliance_auditor' TO 'compliance_auditor'@'localhost';

FLUSH PRIVILEGES;

-- ----------------------------------------------------------------------------
-- 6. AUDIT RECORD OF SECURITY CONFIGURATION
-- ----------------------------------------------------------------------------
INSERT INTO audit_logs (
    user_id, action_type, table_name, record_id,
    old_value, new_value, ip_address, action_date
) VALUES (
    1, 'SECURITY_RBAC_ESTABLISHED', 'mysql.user', 0,
    NULL, 'Configured 5 Roles (Admin, Manager, Teller, LoanOfficer, Auditor) adhering to Least Privilege',
    '127.0.0.1', NOW()
);
