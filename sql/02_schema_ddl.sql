-- ============================================================================
-- THE SUMIT BANK MANAGEMENT SYSTEM
-- Course: CSC2209 Database Programming
-- Program: Bachelor of Science in Information Technology (Year 2, Semester 1)
-- Institution: Uganda Christian University (UCU)
-- Script: 02_schema_ddl.sql
-- Description: Complete Relational Schema DDL with Specialization / Generalization,
--              Microfinance Loan Management, Constraints, and Referential Integrity
-- ============================================================================

USE the_sumit_bank;

-- Disable foreign key checks during schema generation
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS audit_logs;
DROP TABLE IF EXISTS transfers;
DROP TABLE IF EXISTS transactions;
DROP TABLE IF EXISTS loan_repayments;
DROP TABLE IF EXISTS loans;
DROP TABLE IF EXISTS current_accounts;
DROP TABLE IF EXISTS savings_accounts;
DROP TABLE IF EXISTS accounts;
DROP TABLE IF EXISTS corporate_customers;
DROP TABLE IF EXISTS individual_customers;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS branches;

SET FOREIGN_KEY_CHECKS = 1;

-- ----------------------------------------------------------------------------
-- 1. BRANCHES TABLE
-- Captures regional bank branches across Uganda
-- ----------------------------------------------------------------------------
CREATE TABLE branches (
    branch_id INT AUTO_INCREMENT PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL,
    branch_code VARCHAR(20) NOT NULL UNIQUE,
    region VARCHAR(50) NOT NULL,
    location VARCHAR(150) NOT NULL,
    phone VARCHAR(25) NOT NULL,
    email VARCHAR(100) UNIQUE,
    established_date DATE NOT NULL,
    branch_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',

    CONSTRAINT chk_branch_status
        CHECK (branch_status IN ('ACTIVE', 'INACTIVE', 'RENOVATION'))
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 2. EMPLOYEES TABLE
-- Captures internal bank personnel assigned to branches
-- ----------------------------------------------------------------------------
CREATE TABLE employees (
    employee_id INT AUTO_INCREMENT PRIMARY KEY,
    branch_id INT NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    gender VARCHAR(10) NOT NULL,
    phone VARCHAR(25) NOT NULL UNIQUE,
    email VARCHAR(100) UNIQUE,
    position VARCHAR(50) NOT NULL,
    salary DECIMAL(15,2) NOT NULL,
    employment_date DATE NOT NULL,
    employment_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',

    CONSTRAINT chk_employee_gender
        CHECK (gender IN ('MALE', 'FEMALE', 'OTHER')),

    CONSTRAINT chk_employee_salary
        CHECK (salary >= 0),

    CONSTRAINT chk_employee_position
        CHECK (position IN ('BRANCH_MANAGER', 'TELLER', 'LOAN_OFFICER', 'AUDITOR', 'SYSTEM_ADMIN')),

    CONSTRAINT chk_employee_status
        CHECK (employment_status IN ('ACTIVE', 'ON_LEAVE', 'TERMINATED', 'SUSPENDED')),

    CONSTRAINT fk_employee_branch
        FOREIGN KEY (branch_id)
        REFERENCES branches(branch_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 3. USERS TABLE
-- Authentication and role-based access for system operations
-- ----------------------------------------------------------------------------
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_id INT UNIQUE,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(30) NOT NULL,
    account_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_login DATETIME NULL,

    CONSTRAINT chk_user_role
        CHECK (role IN ('ADMIN', 'MANAGER', 'TELLER', 'LOAN_OFFICER', 'AUDITOR')),

    CONSTRAINT chk_user_status
        CHECK (account_status IN ('ACTIVE', 'LOCKED', 'DEACTIVATED')),

    CONSTRAINT fk_user_employee
        FOREIGN KEY (employee_id)
        REFERENCES employees(employee_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 4. CUSTOMERS TABLE (Generalization Superclass)
-- Shared attributes for all bank clients (Financial Inclusion & KYC)
-- ----------------------------------------------------------------------------
CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    branch_id INT NOT NULL,
    customer_type VARCHAR(20) NOT NULL,
    phone VARCHAR(25) NOT NULL UNIQUE,
    email VARCHAR(100) UNIQUE,
    physical_address VARCHAR(255) NOT NULL,
    district VARCHAR(50) NOT NULL,
    registration_date DATE NOT NULL,
    customer_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',

    CONSTRAINT chk_customer_type
        CHECK (customer_type IN ('INDIVIDUAL', 'CORPORATE')),

    CONSTRAINT chk_customer_status
        CHECK (customer_status IN ('ACTIVE', 'DORMANT', 'SUSPENDED', 'CLOSED')),

    CONSTRAINT fk_customer_branch
        FOREIGN KEY (branch_id)
        REFERENCES branches(branch_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 5. INDIVIDUAL_CUSTOMERS TABLE (Specialization Subclass)
-- Disjoint specialization capturing personal banking and microcredit KYC
-- ----------------------------------------------------------------------------
CREATE TABLE individual_customers (
    customer_id INT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    gender VARCHAR(10) NOT NULL,
    date_of_birth DATE NOT NULL,
    national_id VARCHAR(30) NOT NULL UNIQUE,
    occupation VARCHAR(100) NOT NULL,
    monthly_income DECIMAL(15,2) NOT NULL DEFAULT 0.00,

    CONSTRAINT chk_ind_gender
        CHECK (gender IN ('MALE', 'FEMALE', 'OTHER')),

    CONSTRAINT chk_ind_income
        CHECK (monthly_income >= 0),

    CONSTRAINT fk_ind_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 6. CORPORATE_CUSTOMERS TABLE (Specialization Subclass)
-- Disjoint specialization capturing SMEs, Cooperatives & Agricultural Groups
-- (Direct alignment with SDG 8 & SDG 1 economic empowerment)
-- ----------------------------------------------------------------------------
CREATE TABLE corporate_customers (
    customer_id INT PRIMARY KEY,
    company_name VARCHAR(150) NOT NULL,
    registration_number VARCHAR(50) NOT NULL UNIQUE,
    tax_identification_number VARCHAR(30) NOT NULL UNIQUE,
    business_sector VARCHAR(50) NOT NULL,
    contact_person_name VARCHAR(100) NOT NULL,
    contact_person_phone VARCHAR(25) NOT NULL,
    annual_turnover DECIMAL(15,2) NOT NULL DEFAULT 0.00,

    CONSTRAINT chk_corp_sector
        CHECK (business_sector IN ('AGRICULTURE', 'RETAIL_COMMERCE', 'MANUFACTURING', 'SERVICES', 'HEALTHCARE', 'EDUCATION')),

    CONSTRAINT chk_corp_turnover
        CHECK (annual_turnover >= 0),

    CONSTRAINT fk_corp_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 7. ACCOUNTS TABLE (Generalization Superclass)
-- Core depository accounts held by customers
-- ----------------------------------------------------------------------------
CREATE TABLE accounts (
    account_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    branch_id INT NOT NULL,
    account_number VARCHAR(30) NOT NULL UNIQUE,
    account_type VARCHAR(20) NOT NULL,
    balance DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    currency CHAR(3) NOT NULL DEFAULT 'UGX',
    account_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    date_opened DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_account_balance
        CHECK (balance >= 0.00),

    CONSTRAINT chk_account_type
        CHECK (account_type IN ('SAVINGS', 'CURRENT', 'FIXED_DEPOSIT')),

    CONSTRAINT chk_account_currency
        CHECK (currency IN ('UGX', 'USD', 'EUR')),

    CONSTRAINT chk_account_status
        CHECK (account_status IN ('ACTIVE', 'DORMANT', 'FROZEN', 'CLOSED')),

    CONSTRAINT fk_account_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_account_branch
        FOREIGN KEY (branch_id)
        REFERENCES branches(branch_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 8. SAVINGS_ACCOUNTS TABLE (Specialization Subclass)
-- Interest-bearing accounts encouraging savings culture (SDG 8.10)
-- ----------------------------------------------------------------------------
CREATE TABLE savings_accounts (
    account_id INT PRIMARY KEY,
    interest_rate_percent DECIMAL(5,2) NOT NULL DEFAULT 3.50,
    minimum_balance DECIMAL(15,2) NOT NULL DEFAULT 20000.00,
    daily_withdrawal_limit DECIMAL(15,2) NOT NULL DEFAULT 5000000.00,

    CONSTRAINT chk_savings_interest
        CHECK (interest_rate_percent >= 0),

    CONSTRAINT chk_savings_min_bal
        CHECK (minimum_balance >= 0),

    CONSTRAINT chk_savings_limit
        CHECK (daily_withdrawal_limit > 0),

    CONSTRAINT fk_savings_account
        FOREIGN KEY (account_id)
        REFERENCES accounts(account_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 9. CURRENT_ACCOUNTS TABLE (Specialization Subclass)
-- Checking and business accounts with overdraft facilities
-- ----------------------------------------------------------------------------
CREATE TABLE current_accounts (
    account_id INT PRIMARY KEY,
    overdraft_limit DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    monthly_maintenance_fee DECIMAL(15,2) NOT NULL DEFAULT 15000.00,
    has_checkbook BOOLEAN NOT NULL DEFAULT FALSE,

    CONSTRAINT chk_current_overdraft
        CHECK (overdraft_limit >= 0),

    CONSTRAINT chk_current_fee
        CHECK (monthly_maintenance_fee >= 0),

    CONSTRAINT fk_current_account
        FOREIGN KEY (account_id)
        REFERENCES accounts(account_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 10. LOANS TABLE (Microfinance & SME Credit Facilities)
-- Tracks loans disbursed to micro-enterprises and smallholders (SDG 8 & 1)
-- ----------------------------------------------------------------------------
CREATE TABLE loans (
    loan_id INT AUTO_INCREMENT PRIMARY KEY,
    loan_reference VARCHAR(50) NOT NULL UNIQUE,
    customer_id INT NOT NULL,
    account_id INT NOT NULL,
    loan_officer_id INT NOT NULL,
    loan_product VARCHAR(50) NOT NULL,
    principal_amount DECIMAL(15,2) NOT NULL,
    interest_rate_percent DECIMAL(5,2) NOT NULL,
    loan_term_months INT NOT NULL,
    total_amount_payable DECIMAL(15,2) NOT NULL,
    amount_repaid DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    outstanding_balance DECIMAL(15,2) NOT NULL,
    disbursement_date DATE NOT NULL,
    due_date DATE NOT NULL,
    loan_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',

    CONSTRAINT chk_loan_principal
        CHECK (principal_amount > 0),

    CONSTRAINT chk_loan_interest
        CHECK (interest_rate_percent >= 0),

    CONSTRAINT chk_loan_term
        CHECK (loan_term_months > 0),

    CONSTRAINT chk_loan_payable
        CHECK (total_amount_payable >= principal_amount),

    CONSTRAINT chk_loan_repaid
        CHECK (amount_repaid >= 0),

    CONSTRAINT chk_loan_balance
        CHECK (outstanding_balance >= 0),

    CONSTRAINT chk_loan_product
        CHECK (loan_product IN ('MSME_GROWTH', 'AGRICULTURAL_INPUT', 'WOMEN_IN_BUSINESS', 'EMERGENCY_MICRO')),

    CONSTRAINT chk_loan_status
        CHECK (loan_status IN ('PENDING', 'APPROVED', 'DISBURSED', 'ACTIVE', 'DEFAULTED', 'CLOSED')),

    CONSTRAINT fk_loan_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_loan_account
        FOREIGN KEY (account_id)
        REFERENCES accounts(account_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_loan_officer
        FOREIGN KEY (loan_officer_id)
        REFERENCES employees(employee_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 11. LOAN_REPAYMENTS TABLE
-- Captures scheduled or ad-hoc loan repayments
-- ----------------------------------------------------------------------------
CREATE TABLE loan_repayments (
    repayment_id INT AUTO_INCREMENT PRIMARY KEY,
    loan_id INT NOT NULL,
    repayment_reference VARCHAR(50) NOT NULL UNIQUE,
    amount_paid DECIMAL(15,2) NOT NULL,
    principal_portion DECIMAL(15,2) NOT NULL,
    interest_portion DECIMAL(15,2) NOT NULL,
    payment_method VARCHAR(30) NOT NULL DEFAULT 'CASH',
    payment_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    received_by INT NOT NULL,
    notes VARCHAR(255) NULL,

    CONSTRAINT chk_repayment_amount
        CHECK (amount_paid > 0),

    CONSTRAINT chk_repayment_portions
        CHECK (principal_portion >= 0 AND interest_portion >= 0),

    CONSTRAINT chk_repayment_method
        CHECK (payment_method IN ('CASH', 'ACCOUNT_DEBIT', 'MOBILE_MONEY', 'CHEQUE')),

    CONSTRAINT fk_repayment_loan
        FOREIGN KEY (loan_id)
        REFERENCES loans(loan_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_repayment_employee
        FOREIGN KEY (received_by)
        REFERENCES employees(employee_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 12. TRANSACTIONS TABLE
-- Immutable operational ledger of all deposits, withdrawals, debits, and credits
-- ----------------------------------------------------------------------------
CREATE TABLE transactions (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    account_id INT NOT NULL,
    employee_id INT NULL,
    transaction_type VARCHAR(30) NOT NULL,
    amount DECIMAL(15,2) NOT NULL,
    balance_after DECIMAL(15,2) NOT NULL,
    transaction_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    reference_number VARCHAR(50) NOT NULL UNIQUE,
    transaction_status VARCHAR(20) NOT NULL DEFAULT 'SUCCESS',
    channel VARCHAR(30) NOT NULL DEFAULT 'COUNTER',
    description VARCHAR(255) NULL,

    CONSTRAINT chk_transaction_type
        CHECK (transaction_type IN ('DEPOSIT', 'WITHDRAWAL', 'TRANSFER_IN', 'TRANSFER_OUT', 'LOAN_DISBURSEMENT', 'LOAN_REPAYMENT', 'INTEREST_CREDIT')),

    CONSTRAINT chk_transaction_amount
        CHECK (amount > 0),

    CONSTRAINT chk_transaction_status
        CHECK (transaction_status IN ('SUCCESS', 'FAILED', 'PENDING', 'REVERSED')),

    CONSTRAINT chk_transaction_channel
        CHECK (channel IN ('COUNTER', 'ATM', 'ONLINE', 'MOBILE_APP', 'SYSTEM_JOB')),

    CONSTRAINT fk_transaction_account
        FOREIGN KEY (account_id)
        REFERENCES accounts(account_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_transaction_employee
        FOREIGN KEY (employee_id)
        REFERENCES employees(employee_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 13. TRANSFERS TABLE
-- Electronic inter-account fund transfers with double-entry tracking
-- ----------------------------------------------------------------------------
CREATE TABLE transfers (
    transfer_id INT AUTO_INCREMENT PRIMARY KEY,
    source_account_id INT NOT NULL,
    destination_account_id INT NOT NULL,
    initiated_by INT NOT NULL,
    amount DECIMAL(15,2) NOT NULL,
    transfer_fee DECIMAL(15,2) NOT NULL DEFAULT 0.00,
    transfer_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    reference_number VARCHAR(50) NOT NULL UNIQUE,
    transfer_status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    description VARCHAR(255) NULL,

    CONSTRAINT chk_transfer_amount
        CHECK (amount > 0),

    CONSTRAINT chk_transfer_fee
        CHECK (transfer_fee >= 0),

    CONSTRAINT chk_transfer_status
        CHECK (transfer_status IN ('SUCCESS', 'FAILED', 'PENDING', 'REVERSED')),

    CONSTRAINT fk_transfer_source
        FOREIGN KEY (source_account_id)
        REFERENCES accounts(account_id)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,

    CONSTRAINT fk_transfer_destination
        FOREIGN KEY (destination_account_id)
        REFERENCES accounts(account_id)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,

    CONSTRAINT fk_transfer_user
        FOREIGN KEY (initiated_by)
        REFERENCES users(user_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 14. AUDIT_LOGS TABLE
-- Security compliance and forensics ledger (Milestone 4 least privilege & audit)
-- ----------------------------------------------------------------------------
CREATE TABLE audit_logs (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NULL,
    action_type VARCHAR(50) NOT NULL,
    table_name VARCHAR(50) NOT NULL,
    record_id INT NULL,
    old_value TEXT NULL,
    new_value TEXT NULL,
    ip_address VARCHAR(45) NULL DEFAULT '127.0.0.1',
    action_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_audit_user
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL
) ENGINE=InnoDB;

-- Indexes for performance optimization on high-frequency search and join columns
CREATE INDEX idx_customers_phone ON customers(phone);
CREATE INDEX idx_accounts_accno ON accounts(account_number);
CREATE INDEX idx_transactions_acc_date ON transactions(account_id, transaction_date);
CREATE INDEX idx_loans_status ON loans(loan_status);
CREATE INDEX idx_audit_table_date ON audit_logs(table_name, action_date);
