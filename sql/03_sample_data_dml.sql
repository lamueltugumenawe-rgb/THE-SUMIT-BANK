-- ============================================================================
-- THE SUMIT BANK MANAGEMENT SYSTEM
-- Course: CSC2209 Database Programming
-- Program: Bachelor of Science in Information Technology (Year 2, Semester 1)
-- Institution: Uganda Christian University (UCU)
-- Script: 03_sample_data_dml.sql
-- Description: Population of realistic Ugandan banking & microfinance sample data
--              demonstrating all system functions and SDG 8 financial inclusion
-- ============================================================================

USE the_sumit_bank;

SET FOREIGN_KEY_CHECKS = 0;

-- Clean existing data
TRUNCATE TABLE audit_logs;
TRUNCATE TABLE transfers;
TRUNCATE TABLE transactions;
TRUNCATE TABLE loan_repayments;
TRUNCATE TABLE loans;
TRUNCATE TABLE current_accounts;
TRUNCATE TABLE savings_accounts;
TRUNCATE TABLE accounts;
TRUNCATE TABLE corporate_customers;
TRUNCATE TABLE individual_customers;
TRUNCATE TABLE customers;
TRUNCATE TABLE users;
TRUNCATE TABLE employees;
TRUNCATE TABLE branches;

SET FOREIGN_KEY_CHECKS = 1;

-- ----------------------------------------------------------------------------
-- 1. POPULATE BRANCHES (5 Regional Hubs across Uganda)
-- ----------------------------------------------------------------------------
INSERT INTO branches (branch_id, branch_name, branch_code, region, location, phone, email, established_date, branch_status)
VALUES
(1, 'Kampala Main Branch', 'SUM001', 'Central', 'Plot 14 Kimathi Avenue, Kampala', '+256414100101', 'kampala@sumitbank.co.ug', '2024-01-15', 'ACTIVE'),
(2, 'Kabale Branch', 'SUM002', 'Western', 'Plot 8 Kisoro Road, Kabale Town', '+256486100102', 'kabale@sumitbank.co.ug', '2024-06-20', 'ACTIVE'),
(3, 'Mbarara Branch', 'SUM003', 'Western', 'Plot 22 High Street, Mbarara City', '+256485100103', 'mbarara@sumitbank.co.ug', '2024-09-10', 'ACTIVE'),
(4, 'Jinja Branch', 'SUM004', 'Eastern', 'Plot 5 Main Street, Jinja City', '+256434100104', 'jinja@sumitbank.co.ug', '2025-02-14', 'ACTIVE'),
(5, 'Gulu Branch', 'SUM005', 'Northern', 'Plot 11 Acholi Road, Gulu City', '+256471100105', 'gulu@sumitbank.co.ug', '2025-05-18', 'ACTIVE');

-- ----------------------------------------------------------------------------
-- 2. POPULATE EMPLOYEES (Diverse operational roles)
-- ----------------------------------------------------------------------------
INSERT INTO employees (employee_id, branch_id, first_name, last_name, gender, phone, email, position, salary, employment_date, employment_status)
VALUES
(1, 1, 'Peter', 'Kato', 'MALE', '+256702222001', 'peter.kato@sumitbank.co.ug', 'SYSTEM_ADMIN', 4500000.00, '2024-01-15', 'ACTIVE'),
(2, 1, 'Agnes', 'Nanteza', 'FEMALE', '+256702222002', 'agnes.nanteza@sumitbank.co.ug', 'BRANCH_MANAGER', 5200000.00, '2024-02-01', 'ACTIVE'),
(3, 2, 'Mary', 'Atwine', 'FEMALE', '+256702222003', 'mary.atwine@sumitbank.co.ug', 'TELLER', 2200000.00, '2024-07-01', 'ACTIVE'),
(4, 3, 'Robert', 'Byaruhanga', 'MALE', '+256702222004', 'robert.byaruhanga@sumitbank.co.ug', 'TELLER', 2200000.00, '2024-10-01', 'ACTIVE'),
(5, 2, 'Brian', 'Musinguzi', 'MALE', '+256702222005', 'brian.musinguzi@sumitbank.co.ug', 'LOAN_OFFICER', 3100000.00, '2024-07-15', 'ACTIVE'),
(6, 4, 'Grace', 'Nabirye', 'FEMALE', '+256702222006', 'grace.nabirye@sumitbank.co.ug', 'LOAN_OFFICER', 3100000.00, '2025-02-20', 'ACTIVE'),
(7, 1, 'David', 'Otim', 'MALE', '+256702222007', 'david.otim@sumitbank.co.ug', 'AUDITOR', 4800000.00, '2024-03-01', 'ACTIVE'),
(8, 5, 'Florence', 'Auma', 'FEMALE', '+256702222008', 'florence.auma@sumitbank.co.ug', 'BRANCH_MANAGER', 4900000.00, '2025-05-20', 'ACTIVE');

-- ----------------------------------------------------------------------------
-- 3. POPULATE USERS (RBAC Accounts with bcrypt hashes)
-- Passwords:
-- peter_admin: Admin123!
-- agnes_manager: Manager123!
-- mary_teller: Teller123!
-- brian_loan: Loan123!
-- david_auditor: Auditor123!
-- ----------------------------------------------------------------------------
INSERT INTO users (user_id, employee_id, username, password_hash, role, account_status)
VALUES
(1, 1, 'peter_admin', '$2b$10$nzSUzTa481MiJjfDR7wNGeFRt25QaOOW6RuYqWfwL5BhVnHCtHdgS', 'ADMIN', 'ACTIVE'),
(2, 2, 'agnes_manager', '$2b$10$DmEtP2bmJRAY92IZVeZ0Z.5soAROw/fH40O4Gq57s7BIv5pZMFTaC', 'MANAGER', 'ACTIVE'),
(3, 3, 'mary_teller', '$2b$10$KUEqEUnOIzbW2RqejHiVU.aMvcE/Hau1cPUhFCTtx09YSBFsYsHdy', 'TELLER', 'ACTIVE'),
(4, 5, 'brian_loan', '$2b$10$Ex7sMwMGNOeT6ISAihFPX.GTLj.vT2WhDlcRM9pHIHqX2AsLO4l.2', 'LOAN_OFFICER', 'ACTIVE'),
(5, 7, 'david_auditor', '$2b$10$0pqCW1VxdK0RiVyX3RPHZuXQba8ClYljfKLr.Bg51hDjjrmhmrxUy', 'AUDITOR', 'ACTIVE');

-- ----------------------------------------------------------------------------
-- 4. POPULATE CUSTOMERS (Superclass)
-- ----------------------------------------------------------------------------
INSERT INTO customers (customer_id, branch_id, customer_type, phone, email, physical_address, district, registration_date, customer_status)
VALUES
(1, 1, 'INDIVIDUAL', '+256701111001', 'john.mugisha@gmail.com', 'Ntinda Kiwatule Road', 'Kampala', '2025-01-10', 'ACTIVE'),
(2, 2, 'INDIVIDUAL', '+256701111002', 'sarah.nakamya@gmail.com', 'Kigongi Village', 'Kabale', '2025-01-15', 'ACTIVE'),
(3, 3, 'INDIVIDUAL', '+256701111003', 'david.tumusiime@gmail.com', 'Rwebikoona Trading Center', 'Mbarara', '2025-02-05', 'ACTIVE'),
(4, 4, 'INDIVIDUAL', '+256701111004', 'grace.akello@gmail.com', 'Walukuba East', 'Jinja', '2025-03-01', 'ACTIVE'),
(5, 5, 'INDIVIDUAL', '+256701111005', 'emmanuel.okello@gmail.com', 'Pece Division', 'Gulu', '2025-04-12', 'ACTIVE'),
(6, 2, 'INDIVIDUAL', '+256701111006', 'flavia.namubiru@gmail.com', 'Nyakabande Road', 'Kisoro', '2025-04-20', 'ACTIVE'),
-- Corporate / SME Customers (Empowering Local Production & Cooperatives - SDG 8)
(7, 2, 'CORPORATE', '+256701111007', 'info@kigezipotato.org', 'Plot 4 Muhabura Way', 'Kabale', '2025-01-20', 'ACTIVE'),
(8, 3, 'CORPORATE', '+256701111008', 'sales@ankoledairy.co.ug', 'Plot 18 Kakooba Industrial', 'Mbarara', '2025-02-10', 'ACTIVE'),
(9, 4, 'CORPORATE', '+256701111009', 'contact@jinjagrain.co.ug', 'Plot 9 Nile Crescent', 'Jinja', '2025-03-15', 'ACTIVE'),
(10, 1, 'CORPORATE', '+256701111010', 'admin@victoriagreen.co.ug', 'Plot 55 Bugolobi Industrial', 'Kampala', '2025-04-01', 'ACTIVE');

-- ----------------------------------------------------------------------------
-- 5. POPULATE INDIVIDUAL_CUSTOMERS (Subclass)
-- ----------------------------------------------------------------------------
INSERT INTO individual_customers (customer_id, first_name, last_name, gender, date_of_birth, national_id, occupation, monthly_income)
VALUES
(1, 'John', 'Mugisha', 'MALE', '1992-05-12', 'CM92005120001', 'Software Engineer', 3500000.00),
(2, 'Sarah', 'Nakamya', 'FEMALE', '1996-08-20', 'CF96008200002', 'Smallholder Farmer', 850000.00),
(3, 'David', 'Tumusiime', 'MALE', '1988-03-15', 'CM88003150003', 'Produce Wholesaler', 1900000.00),
(4, 'Grace', 'Akello', 'FEMALE', '1995-11-28', 'CF95011280004', 'Market Vendor / Seamstress', 650000.00),
(5, 'Emmanuel', 'Okello', 'MALE', '1990-07-04', 'CM90007040005', 'Secondary School Teacher', 1200000.00),
(6, 'Flavia', 'Namubiru', 'FEMALE', '1998-09-17', 'CF98009170006', 'Agribusiness Entrepreneur', 1400000.00);

-- ----------------------------------------------------------------------------
-- 6. POPULATE CORPORATE_CUSTOMERS (Subclass - SMEs & Cooperatives)
-- ----------------------------------------------------------------------------
INSERT INTO corporate_customers (customer_id, company_name, registration_number, tax_identification_number, business_sector, contact_person_name, contact_person_phone, annual_turnover)
VALUES
(7, 'Kigezi Highland Potato Growers Cooperative', 'COOP-UG-2024-8891', 'TIN1004589201', 'AGRICULTURE', 'Elias Twesigye', '+256772111001', 180000000.00),
(8, 'Ankole Heritage Dairy Processors Ltd', 'BV-UG-2023-1120', 'TIN1005892102', 'AGRICULTURE', 'Juliet Mbabazi', '+256772111002', 450000000.00),
(9, 'Jinja Grain Cleaners & Millers Ltd', 'BV-UG-2024-4412', 'TIN1006123403', 'MANUFACTURING', 'Moses Waiswa', '+256772111003', 320000000.00),
(10, 'Victoria Green Agro-Logistics Ltd', 'BV-UG-2025-0091', 'TIN1007894504', 'SERVICES', 'Brenda Nalubega', '+256772111004', 260000000.00);

-- ----------------------------------------------------------------------------
-- 7. POPULATE ACCOUNTS (Superclass)
-- ----------------------------------------------------------------------------
INSERT INTO accounts (account_id, customer_id, branch_id, account_number, account_type, balance, currency, account_status, date_opened)
VALUES
(1, 1, 1, 'SUM100001', 'SAVINGS', 1500000.00, 'UGX', 'ACTIVE', '2025-01-10 09:30:00'),
(2, 2, 2, 'SUM100002', 'SAVINGS', 680000.00, 'UGX', 'ACTIVE', '2025-01-15 11:15:00'),
(3, 3, 3, 'SUM100003', 'CURRENT', 4200000.00, 'UGX', 'ACTIVE', '2025-02-05 10:00:00'),
(4, 4, 4, 'SUM100004', 'SAVINGS', 350000.00, 'UGX', 'ACTIVE', '2025-03-01 14:20:00'),
(5, 5, 5, 'SUM100005', 'SAVINGS', 950000.00, 'UGX', 'ACTIVE', '2025-04-12 11:00:00'),
(6, 6, 2, 'SUM100006', 'SAVINGS', 1100000.00, 'UGX', 'ACTIVE', '2025-04-20 15:45:00'),
(7, 7, 2, 'SUM200001', 'CURRENT', 14500000.00, 'UGX', 'ACTIVE', '2025-01-20 10:30:00'),
(8, 8, 3, 'SUM200002', 'CURRENT', 28000000.00, 'UGX', 'ACTIVE', '2025-02-10 12:00:00'),
(9, 9, 4, 'SUM200003', 'CURRENT', 18700000.00, 'UGX', 'ACTIVE', '2025-03-15 09:45:00'),
(10, 10, 1, 'SUM200004', 'CURRENT', 22400000.00, 'UGX', 'ACTIVE', '2025-04-01 16:10:00');

-- ----------------------------------------------------------------------------
-- 8. POPULATE SAVINGS_ACCOUNTS (Subclass)
-- ----------------------------------------------------------------------------
INSERT INTO savings_accounts (account_id, interest_rate_percent, minimum_balance, daily_withdrawal_limit)
VALUES
(1, 4.00, 20000.00, 3000000.00),
(2, 4.50, 10000.00, 2000000.00),
(4, 4.50, 10000.00, 1500000.00),
(5, 3.50, 20000.00, 2500000.00),
(6, 4.00, 20000.00, 3000000.00);

-- ----------------------------------------------------------------------------
-- 9. POPULATE CURRENT_ACCOUNTS (Subclass)
-- ----------------------------------------------------------------------------
INSERT INTO current_accounts (account_id, overdraft_limit, monthly_maintenance_fee, has_checkbook)
VALUES
(3, 1000000.00, 12000.00, TRUE),
(7, 5000000.00, 25000.00, TRUE),
(8, 10000000.00, 30000.00, TRUE),
(9, 8000000.00, 25000.00, TRUE),
(10, 8000000.00, 25000.00, TRUE);

-- ----------------------------------------------------------------------------
-- 10. POPULATE LOANS (Microfinance & SME Credit Facilities - SDG 8 & 1)
-- ----------------------------------------------------------------------------
INSERT INTO loans (loan_id, loan_reference, customer_id, account_id, loan_officer_id, loan_product, principal_amount, interest_rate_percent, loan_term_months, total_amount_payable, amount_repaid, outstanding_balance, disbursement_date, due_date, loan_status)
VALUES
(1, 'LOAN-2025-001', 2, 2, 5, 'AGRICULTURAL_INPUT', 2000000.00, 10.00, 6, 2200000.00, 1100000.00, 1100000.00, '2025-02-01', '2025-08-01', 'ACTIVE'),
(2, 'LOAN-2025-002', 4, 4, 6, 'WOMEN_IN_BUSINESS', 1500000.00, 9.00, 6, 1635000.00, 817500.00, 817500.00, '2025-03-05', '2025-09-05', 'ACTIVE'),
(3, 'LOAN-2025-003', 7, 7, 5, 'MSME_GROWTH', 15000000.00, 12.00, 12, 16800000.00, 8400000.00, 8400000.00, '2025-02-15', '2026-02-15', 'ACTIVE'),
(4, 'LOAN-2025-004', 9, 9, 6, 'MSME_GROWTH', 20000000.00, 11.50, 12, 22300000.00, 5575000.00, 16725000.00, '2025-04-01', '2026-04-01', 'ACTIVE'),
(5, 'LOAN-2025-005', 6, 6, 5, 'EMERGENCY_MICRO', 500000.00, 8.00, 3, 540000.00, 540000.00, 0.00, '2025-05-01', '2025-08-01', 'CLOSED');

-- ----------------------------------------------------------------------------
-- 11. POPULATE LOAN_REPAYMENTS
-- ----------------------------------------------------------------------------
INSERT INTO loan_repayments (repayment_id, loan_id, repayment_reference, amount_paid, principal_portion, interest_portion, payment_method, payment_date, received_by, notes)
VALUES
(1, 1, 'REP-2025-001', 550000.00, 500000.00, 50000.00, 'CASH', '2025-03-01 10:15:00', 3, 'Month 1 installment for potato seeds loan'),
(2, 1, 'REP-2025-002', 550000.00, 500000.00, 50000.00, 'MOBILE_MONEY', '2025-04-01 11:30:00', 3, 'Month 2 installment via MTN Mobile Money'),
(3, 2, 'REP-2025-003', 408750.00, 375000.00, 33750.00, 'CASH', '2025-04-05 14:00:00', 4, 'Jinja market stall loan repayment'),
(4, 2, 'REP-2025-004', 408750.00, 375000.00, 33750.00, 'CASH', '2025-05-05 14:30:00', 4, 'Jinja market stall loan repayment 2'),
(5, 3, 'REP-2025-005', 8400000.00, 7500000.00, 900000.00, 'ACCOUNT_DEBIT', '2025-05-15 16:00:00', 3, 'Cooperative working capital half-year settlement'),
(6, 5, 'REP-2025-006', 540000.00, 500000.00, 40000.00, 'CASH', '2025-06-01 09:45:00', 3, 'Full early settlement of emergency micro loan');

-- ----------------------------------------------------------------------------
-- 12. POPULATE TRANSACTIONS (Core ledger)
-- ----------------------------------------------------------------------------
INSERT INTO transactions (transaction_id, account_id, employee_id, transaction_type, amount, balance_after, transaction_date, reference_number, transaction_status, channel, description)
VALUES
(1, 1, 3, 'DEPOSIT', 500000.00, 1500000.00, '2025-01-10 10:00:00', 'TRX-2025-001', 'SUCCESS', 'COUNTER', 'Opening cash deposit'),
(2, 2, 3, 'DEPOSIT', 200000.00, 200000.00, '2025-01-15 11:30:00', 'TRX-2025-002', 'SUCCESS', 'COUNTER', 'Opening cash deposit for farm savings'),
(3, 2, 5, 'LOAN_DISBURSEMENT', 2000000.00, 2200000.00, '2025-02-01 09:00:00', 'TRX-2025-003', 'SUCCESS', 'SYSTEM_JOB', 'Disbursement of Agriculture Loan LOAN-2025-001'),
(4, 2, 3, 'WITHDRAWAL', 1520000.00, 680000.00, '2025-02-02 14:00:00', 'TRX-2025-004', 'SUCCESS', 'COUNTER', 'Cash withdrawal for farm inputs procurement'),
(5, 3, 4, 'DEPOSIT', 4200000.00, 4200000.00, '2025-02-05 10:15:00', 'TRX-2025-005', 'SUCCESS', 'COUNTER', 'Wholesale grain proceeds deposit'),
(6, 7, 3, 'DEPOSIT', 10000000.00, 10000000.00, '2025-01-20 11:00:00', 'TRX-2025-006', 'SUCCESS', 'COUNTER', 'Cooperative member savings deposit'),
(7, 7, 5, 'LOAN_DISBURSEMENT', 15000000.00, 25000000.00, '2025-02-15 10:00:00', 'TRX-2025-007', 'SUCCESS', 'SYSTEM_JOB', 'Disbursement of MSME Loan LOAN-2025-003'),
(8, 7, 3, 'WITHDRAWAL', 10500000.00, 14500000.00, '2025-02-20 12:30:00', 'TRX-2025-008', 'SUCCESS', 'COUNTER', 'Cold storage facility supplier payment'),
(9, 8, 4, 'DEPOSIT', 28000000.00, 28000000.00, '2025-02-10 12:30:00', 'TRX-2025-009', 'SUCCESS', 'COUNTER', 'Bulk dairy sales receipt deposit');

-- ----------------------------------------------------------------------------
-- 13. POPULATE TRANSFERS
-- ----------------------------------------------------------------------------
INSERT INTO transfers (transfer_id, source_account_id, destination_account_id, initiated_by, amount, transfer_fee, transfer_date, reference_number, transfer_status, description)
VALUES
(1, 1, 2, 1, 100000.00, 1000.00, '2025-02-10 15:00:00', 'TRF-2025-001', 'SUCCESS', 'Family support transfer to Kabale branch account'),
(2, 7, 2, 3, 300000.00, 2000.00, '2025-03-01 11:20:00', 'TRF-2025-002', 'SUCCESS', 'Cooperative dividend disbursement to farmer Sarah Nakamya');

-- ----------------------------------------------------------------------------
-- 14. POPULATE AUDIT_LOGS
-- ----------------------------------------------------------------------------
INSERT INTO audit_logs (audit_id, user_id, action_type, table_name, record_id, old_value, new_value, ip_address, action_date)
VALUES
(1, 1, 'SYSTEM_INITIALIZATION', 'system', 0, NULL, 'Initialized The Sumit Bank Database Schema v2.0', '127.0.0.1', '2025-01-01 08:00:00'),
(2, 1, 'USER_CREATED', 'users', 1, NULL, 'Created Administrator peter_admin', '127.0.0.1', '2025-01-01 08:30:00'),
(3, 3, 'CUSTOMER_REGISTERED', 'customers', 2, NULL, 'Onboarded individual farmer Sarah Nakamya', '192.168.1.15', '2025-01-15 11:10:00'),
(4, 4, 'LOAN_DISBURSED', 'loans', 1, 'STATUS: APPROVED', 'STATUS: DISBURSED, AMOUNT: 2000000 UGX', '192.168.1.22', '2025-02-01 09:05:00'),
(5, 3, 'TRANSFER_PROCESSED', 'transfers', 1, 'PENDING', 'SUCCESS: Transferred 100000 UGX from SUM100001 to SUM100002', '192.168.1.15', '2025-02-10 15:02:00');
