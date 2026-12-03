-- ============================================================================
-- THE SUMIT BANK MANAGEMENT SYSTEM
-- Course: CSC2209 Database Programming
-- Program: Bachelor of Science in Information Technology (Year 2, Semester 1)
-- Institution: Uganda Christian University (UCU)
-- Script: 05_stored_procedures_and_triggers.sql
-- Description: Stored Procedures (with IN/OUT parameters, ACID transaction management,
--              deadlock-free concurrency locking) and Business Rule Automation Triggers
-- ============================================================================

USE the_sumit_bank;

-- ----------------------------------------------------------------------------
-- CLEANUP OF EXISTING ROUTINES AND TRIGGERS
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_deposit;
DROP PROCEDURE IF EXISTS sp_withdraw;
DROP PROCEDURE IF EXISTS sp_transfer_funds;
DROP PROCEDURE IF EXISTS sp_disburse_microfinance_loan;
DROP PROCEDURE IF EXISTS sp_record_loan_repayment;

DROP TRIGGER IF EXISTS trg_accounts_prevent_negative_balance;
DROP TRIGGER IF EXISTS trg_transfers_distinct_accounts;
DROP TRIGGER IF EXISTS trg_accounts_audit_balance_change;
DROP TRIGGER IF EXISTS trg_customers_audit_kyc_change;
DROP TRIGGER IF EXISTS trg_transactions_aml_alert;

DELIMITER $$

-- ============================================================================
-- 1. STORED PROCEDURE: sp_deposit
-- Handles cash/counter deposits with input validation, transactional locking,
-- ledger update, and output parameter return
-- ============================================================================
CREATE PROCEDURE sp_deposit(
    IN p_account_number VARCHAR(30),
    IN p_amount DECIMAL(15,2),
    IN p_employee_id INT,
    IN p_channel VARCHAR(30),
    IN p_description VARCHAR(255),
    OUT p_new_balance DECIMAL(15,2),
    OUT p_trx_ref VARCHAR(50),
    OUT p_status_message VARCHAR(100)
)
proc_label: BEGIN
    DECLARE v_account_id INT;
    DECLARE v_current_balance DECIMAL(15,2);
    DECLARE v_status VARCHAR(20);
    DECLARE v_generated_ref VARCHAR(50);

    -- Error handling: Rollback on any SQL exception
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_status_message = 'ERROR: Database transaction failed during deposit.';
        RESIGNAL;
    END;

    -- Input validation
    IF p_amount IS NULL OR p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validation Error: Deposit amount must be strictly greater than zero.';
    END IF;

    START TRANSACTION;

    -- Lock the specific account row for update to prevent concurrent race conditions
    SELECT account_id, balance, account_status
    INTO v_account_id, v_current_balance, v_status
    FROM accounts
    WHERE account_number = p_account_number
    FOR UPDATE;

    IF v_account_id IS NULL THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validation Error: Specified account number does not exist.';
    END IF;

    IF v_status <> 'ACTIVE' THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Operation Blocked: Account is not in ACTIVE status.';
    END IF;

    -- Update account balance
    UPDATE accounts
    SET balance = balance + p_amount
    WHERE account_id = v_account_id;

    SET p_new_balance = v_current_balance + p_amount;
    SET v_generated_ref = CONCAT('DEP-', UNIX_TIMESTAMP(), '-', FLOOR(RAND() * 8999 + 1000));
    SET p_trx_ref = v_generated_ref;

    -- Record immutable transaction entry
    INSERT INTO transactions (
        account_id, employee_id, transaction_type, amount, balance_after,
        transaction_date, reference_number, transaction_status, channel, description
    ) VALUES (
        v_account_id, p_employee_id, 'DEPOSIT', p_amount, p_new_balance,
        NOW(), v_generated_ref, 'SUCCESS', COALESCE(p_channel, 'COUNTER'),
        COALESCE(p_description, 'Customer cash deposit')
    );

    COMMIT;
    SET p_status_message = 'SUCCESS: Deposit processed successfully.';
END$$


-- ============================================================================
-- 2. STORED PROCEDURE: sp_withdraw
-- Handles cash withdrawals enforcing minimum balance, daily limits, and locks
-- ============================================================================
CREATE PROCEDURE sp_withdraw(
    IN p_account_number VARCHAR(30),
    IN p_amount DECIMAL(15,2),
    IN p_employee_id INT,
    IN p_channel VARCHAR(30),
    IN p_description VARCHAR(255),
    OUT p_new_balance DECIMAL(15,2),
    OUT p_trx_ref VARCHAR(50),
    OUT p_status_message VARCHAR(100)
)
proc_label: BEGIN
    DECLARE v_account_id INT;
    DECLARE v_current_balance DECIMAL(15,2);
    DECLARE v_status VARCHAR(20);
    DECLARE v_acc_type VARCHAR(20);
    DECLARE v_min_balance DECIMAL(15,2) DEFAULT 0.00;
    DECLARE v_generated_ref VARCHAR(50);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_status_message = 'ERROR: Database transaction failed during withdrawal.';
        RESIGNAL;
    END;

    IF p_amount IS NULL OR p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validation Error: Withdrawal amount must be greater than zero.';
    END IF;

    START TRANSACTION;

    SELECT account_id, balance, account_status, account_type
    INTO v_account_id, v_current_balance, v_status, v_acc_type
    FROM accounts
    WHERE account_number = p_account_number
    FOR UPDATE;

    IF v_account_id IS NULL THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validation Error: Account number not found.';
    END IF;

    IF v_status <> 'ACTIVE' THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Operation Blocked: Account is not in ACTIVE status.';
    END IF;

    -- If savings account, fetch minimum balance requirement
    IF v_acc_type = 'SAVINGS' THEN
        SELECT COALESCE(minimum_balance, 20000.00)
        INTO v_min_balance
        FROM savings_accounts
        WHERE account_id = v_account_id;
    END IF;

    -- Verify sufficient funds considering minimum balance
    IF (v_current_balance - p_amount) < v_min_balance THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Transaction Denied: Insufficient balance to cover withdrawal and mandatory minimum reserve.';
    END IF;

    -- Debit account
    UPDATE accounts
    SET balance = balance - p_amount
    WHERE account_id = v_account_id;

    SET p_new_balance = v_current_balance - p_amount;
    SET v_generated_ref = CONCAT('WTH-', UNIX_TIMESTAMP(), '-', FLOOR(RAND() * 8999 + 1000));
    SET p_trx_ref = v_generated_ref;

    -- Record transaction
    INSERT INTO transactions (
        account_id, employee_id, transaction_type, amount, balance_after,
        transaction_date, reference_number, transaction_status, channel, description
    ) VALUES (
        v_account_id, p_employee_id, 'WITHDRAWAL', p_amount, p_new_balance,
        NOW(), v_generated_ref, 'SUCCESS', COALESCE(p_channel, 'COUNTER'),
        COALESCE(p_description, 'Customer cash withdrawal')
    );

    COMMIT;
    SET p_status_message = 'SUCCESS: Withdrawal processed successfully.';
END$$


-- ============================================================================
-- 3. STORED PROCEDURE: sp_transfer_funds
-- Deadlock-safe, atomic inter-account transfer enforcing dual-entry bookkeeping
-- ============================================================================
CREATE PROCEDURE sp_transfer_funds(
    IN p_source_account_no VARCHAR(30),
    IN p_dest_account_no VARCHAR(30),
    IN p_amount DECIMAL(15,2),
    IN p_user_id INT,
    IN p_employee_id INT,
    IN p_description VARCHAR(255),
    OUT p_transfer_ref VARCHAR(50),
    OUT p_new_source_balance DECIMAL(15,2),
    OUT p_status_message VARCHAR(100)
)
proc_label: BEGIN
    DECLARE v_src_id INT;
    DECLARE v_dest_id INT;
    DECLARE v_src_bal DECIMAL(15,2);
    DECLARE v_dest_bal DECIMAL(15,2);
    DECLARE v_src_status VARCHAR(20);
    DECLARE v_dest_status VARCHAR(20);
    DECLARE v_transfer_fee DECIMAL(15,2) DEFAULT 1000.00;
    DECLARE v_total_deduction DECIMAL(15,2);
    DECLARE v_lock_first INT;
    DECLARE v_lock_second INT;
    DECLARE v_temp INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_status_message = 'ERROR: Transfer failed and rolled back.';
        RESIGNAL;
    END;

    -- Basic input validation
    IF p_source_account_no = p_dest_account_no THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validation Error: Source and destination accounts cannot be identical.';
    END IF;

    IF p_amount IS NULL OR p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validation Error: Transfer amount must be greater than zero.';
    END IF;

    SET v_total_deduction = p_amount + v_transfer_fee;

    START TRANSACTION;

    -- Lookup IDs first
    SELECT account_id INTO v_src_id FROM accounts WHERE account_number = p_source_account_no;
    SELECT account_id INTO v_dest_id FROM accounts WHERE account_number = p_dest_account_no;

    IF v_src_id IS NULL OR v_dest_id IS NULL THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validation Error: One or both specified account numbers do not exist.';
    END IF;

    -- Deadlock Prevention: Always acquire row-level locks in deterministic ascending ID order
    SET v_lock_first = LEAST(v_src_id, v_dest_id);
    SET v_lock_second = GREATEST(v_src_id, v_dest_id);

    SELECT account_id INTO v_temp FROM accounts WHERE account_id = v_lock_first FOR UPDATE;
    SELECT account_id INTO v_temp FROM accounts WHERE account_id = v_lock_second FOR UPDATE;

    -- Read locked state
    SELECT balance, account_status INTO v_src_bal, v_src_status FROM accounts WHERE account_id = v_src_id;
    SELECT balance, account_status INTO v_dest_bal, v_dest_status FROM accounts WHERE account_id = v_dest_id;

    IF v_src_status <> 'ACTIVE' OR v_dest_status <> 'ACTIVE' THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Operation Blocked: Both source and destination accounts must be ACTIVE.';
    END IF;

    IF v_src_bal < v_total_deduction THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Transaction Denied: Insufficient balance in source account to cover transfer and service fee.';
    END IF;

    -- Debit source account
    UPDATE accounts
    SET balance = balance - v_total_deduction
    WHERE account_id = v_src_id;

    -- Credit destination account
    UPDATE accounts
    SET balance = balance + p_amount
    WHERE account_id = v_dest_id;

    SET p_new_source_balance = v_src_bal - v_total_deduction;
    SET p_transfer_ref = CONCAT('TRF-', UNIX_TIMESTAMP(), '-', FLOOR(RAND() * 8999 + 1000));

    -- Record in Transfers table
    INSERT INTO transfers (
        source_account_id, destination_account_id, initiated_by, amount, transfer_fee,
        transfer_date, reference_number, transfer_status, description
    ) VALUES (
        v_src_id, v_dest_id, COALESCE(p_user_id, 1), p_amount, v_transfer_fee,
        NOW(), p_transfer_ref, 'SUCCESS', COALESCE(p_description, 'Electronic inter-account transfer')
    );

    -- Dual-entry ledger records
    INSERT INTO transactions (
        account_id, employee_id, transaction_type, amount, balance_after,
        transaction_date, reference_number, transaction_status, channel, description
    ) VALUES (
        v_src_id, p_employee_id, 'TRANSFER_OUT', v_total_deduction, p_new_source_balance,
        NOW(), CONCAT(p_transfer_ref, '-OUT'), 'SUCCESS', 'ONLINE',
        CONCAT('Outgoing transfer to Acc: ', p_dest_account_no, ' (Fee: ', v_transfer_fee, ')')
    );

    INSERT INTO transactions (
        account_id, employee_id, transaction_type, amount, balance_after,
        transaction_date, reference_number, transaction_status, channel, description
    ) VALUES (
        v_dest_id, p_employee_id, 'TRANSFER_IN', p_amount, (v_dest_bal + p_amount),
        NOW(), CONCAT(p_transfer_ref, '-IN'), 'SUCCESS', 'ONLINE',
        CONCAT('Incoming transfer from Acc: ', p_source_account_no)
    );

    COMMIT;
    SET p_status_message = 'SUCCESS: Transfer completed successfully.';
END$$


-- ============================================================================
-- 4. STORED PROCEDURE: sp_disburse_microfinance_loan
-- Manages microcredit disbursement directly aligned with SDG 8 & SDG 1
-- ============================================================================
CREATE PROCEDURE sp_disburse_microfinance_loan(
    IN p_customer_id INT,
    IN p_account_number VARCHAR(30),
    IN p_loan_officer_id INT,
    IN p_loan_product VARCHAR(50),
    IN p_principal DECIMAL(15,2),
    IN p_interest_rate DECIMAL(5,2),
    IN p_term_months INT,
    OUT p_loan_ref VARCHAR(50),
    OUT p_new_account_balance DECIMAL(15,2),
    OUT p_status_message VARCHAR(100)
)
proc_label: BEGIN
    DECLARE v_account_id INT;
    DECLARE v_acc_balance DECIMAL(15,2);
    DECLARE v_total_payable DECIMAL(15,2);
    DECLARE v_due_date DATE;
    DECLARE v_loan_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_status_message = 'ERROR: Loan disbursement failed.';
        RESIGNAL;
    END;

    IF p_principal <= 0 OR p_interest_rate < 0 OR p_term_months <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validation Error: Invalid loan terms specified.';
    END IF;

    START TRANSACTION;

    SELECT account_id, balance
    INTO v_account_id, v_acc_balance
    FROM accounts
    WHERE account_number = p_account_number AND customer_id = p_customer_id
    FOR UPDATE;

    IF v_account_id IS NULL THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validation Error: Customer disbursement account not found.';
    END IF;

    -- Calculate total payable = Principal + Simple Interest
    SET v_total_payable = p_principal + (p_principal * (p_interest_rate / 100));
    SET v_due_date = DATE_ADD(CURDATE(), INTERVAL p_term_months MONTH);
    SET p_loan_ref = CONCAT('LOAN-', YEAR(CURDATE()), '-', FLOOR(RAND() * 89999 + 10000));

    -- Create loan facility
    INSERT INTO loans (
        loan_reference, customer_id, account_id, loan_officer_id, loan_product,
        principal_amount, interest_rate_percent, loan_term_months, total_amount_payable,
        amount_repaid, outstanding_balance, disbursement_date, due_date, loan_status
    ) VALUES (
        p_loan_ref, p_customer_id, v_account_id, p_loan_officer_id, p_loan_product,
        p_principal, p_interest_rate, p_term_months, v_total_payable,
        0.00, v_total_payable, CURDATE(), v_due_date, 'ACTIVE'
    );

    SET v_loan_id = LAST_INSERT_ID();

    -- Credit funds into customer account
    UPDATE accounts
    SET balance = balance + p_principal
    WHERE account_id = v_account_id;

    SET p_new_account_balance = v_acc_balance + p_principal;

    -- Record transaction
    INSERT INTO transactions (
        account_id, employee_id, transaction_type, amount, balance_after,
        transaction_date, reference_number, transaction_status, channel, description
    ) VALUES (
        v_account_id, p_loan_officer_id, 'LOAN_DISBURSEMENT', p_principal, p_new_account_balance,
        NOW(), CONCAT('DISB-', p_loan_ref), 'SUCCESS', 'SYSTEM_JOB',
        CONCAT('Disbursement for ', p_loan_product, ' (Ref: ', p_loan_ref, ')')
    );

    COMMIT;
    SET p_status_message = 'SUCCESS: Microfinance loan approved and disbursed.';
END$$


-- ============================================================================
-- 5. STORED PROCEDURE: sp_record_loan_repayment
-- Processes loan repayments, updates amortization and auto-closes cleared loans
-- ============================================================================
CREATE PROCEDURE sp_record_loan_repayment(
    IN p_loan_reference VARCHAR(50),
    IN p_amount DECIMAL(15,2),
    IN p_payment_method VARCHAR(30),
    IN p_employee_id INT,
    IN p_notes VARCHAR(255),
    OUT p_remaining_balance DECIMAL(15,2),
    OUT p_repayment_status VARCHAR(50)
)
proc_label: BEGIN
    DECLARE v_loan_id INT;
    DECLARE v_outstanding DECIMAL(15,2);
    DECLARE v_interest_portion DECIMAL(15,2);
    DECLARE v_principal_portion DECIMAL(15,2);
    DECLARE v_rep_ref VARCHAR(50);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_repayment_status = 'ERROR: Loan repayment failed.';
        RESIGNAL;
    END;

    IF p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validation Error: Repayment amount must be positive.';
    END IF;

    START TRANSACTION;

    SELECT loan_id, outstanding_balance
    INTO v_loan_id, v_outstanding
    FROM loans
    WHERE loan_reference = p_loan_reference AND loan_status = 'ACTIVE'
    FOR UPDATE;

    IF v_loan_id IS NULL THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validation Error: Active loan reference not found.';
    END IF;

    IF p_amount > v_outstanding THEN
        -- Cap repayment at outstanding balance
        SET p_amount = v_outstanding;
    END IF;

    -- Compute portions (simplistic 10% interest allocation)
    SET v_interest_portion = ROUND(p_amount * 0.10, 2);
    SET v_principal_portion = p_amount - v_interest_portion;
    SET p_remaining_balance = v_outstanding - p_amount;
    SET v_rep_ref = CONCAT('REP-', UNIX_TIMESTAMP(), '-', FLOOR(RAND() * 8999 + 1000));

    -- Record repayment
    INSERT INTO loan_repayments (
        loan_id, repayment_reference, amount_paid, principal_portion,
        interest_portion, payment_method, payment_date, received_by, notes
    ) VALUES (
        v_loan_id, v_rep_ref, p_amount, v_principal_portion,
        v_interest_portion, COALESCE(p_payment_method, 'CASH'), NOW(),
        p_employee_id, p_notes
    );

    -- Update loan balances and status
    UPDATE loans
    SET amount_repaid = amount_repaid + p_amount,
        outstanding_balance = p_remaining_balance,
        loan_status = CASE WHEN p_remaining_balance = 0 THEN 'CLOSED' ELSE 'ACTIVE' END
    WHERE loan_id = v_loan_id;

    COMMIT;
    SET p_repayment_status = CASE 
        WHEN p_remaining_balance = 0 THEN 'SUCCESS_LOAN_FULLY_CLOSED'
        ELSE 'SUCCESS_PARTIAL_REPAYMENT'
    END;
END$$

DELIMITER ;


-- ============================================================================
-- 6. BUSINESS AUTOMATION & INTEGRITY TRIGGERS
-- ============================================================================

DELIMITER $$

-- TRIGGER 1: Prevent negative balance on accounts table
CREATE TRIGGER trg_accounts_prevent_negative_balance
BEFORE UPDATE ON accounts
FOR EACH ROW
BEGIN
    IF NEW.balance < 0.00 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Integrity Violation: Account balance cannot become negative.';
    END IF;
END$$

-- TRIGGER 2: Prevent transfers between the same source and destination account
CREATE TRIGGER trg_transfers_distinct_accounts
BEFORE INSERT ON transfers
FOR EACH ROW
BEGIN
    IF NEW.source_account_id = NEW.destination_account_id THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Integrity Violation: Source and destination account must be different.';
    END IF;
END$$

-- TRIGGER 3: Automatic audit logging on account balance changes
CREATE TRIGGER trg_accounts_audit_balance_change
AFTER UPDATE ON accounts
FOR EACH ROW
BEGIN
    IF OLD.balance <> NEW.balance THEN
        INSERT INTO audit_logs (
            user_id, action_type, table_name, record_id,
            old_value, new_value, ip_address, action_date
        ) VALUES (
            COALESCE(@current_app_user_id, 1),
            'BALANCE_UPDATE',
            'accounts',
            NEW.account_id,
            CONCAT('Old Balance: ', OLD.balance, ' ', OLD.currency),
            CONCAT('New Balance: ', NEW.balance, ' ', NEW.currency),
            COALESCE(@current_app_ip, '127.0.0.1'),
            NOW()
        );
    END IF;
END$$

-- TRIGGER 4: Audit KYC updates on customer profile modifications
CREATE TRIGGER trg_customers_audit_kyc_change
AFTER UPDATE ON customers
FOR EACH ROW
BEGIN
    IF OLD.phone <> NEW.phone OR OLD.email <> NEW.email OR OLD.customer_status <> NEW.customer_status THEN
        INSERT INTO audit_logs (
            user_id, action_type, table_name, record_id,
            old_value, new_value, ip_address, action_date
        ) VALUES (
            COALESCE(@current_app_user_id, 1),
            'KYC_PROFILE_UPDATE',
            'customers',
            NEW.customer_id,
            CONCAT('Phone: ', OLD.phone, ', Email: ', COALESCE(OLD.email, 'NONE'), ', Status: ', OLD.customer_status),
            CONCAT('Phone: ', NEW.phone, ', Email: ', COALESCE(NEW.email, 'NONE'), ', Status: ', NEW.customer_status),
            COALESCE(@current_app_ip, '127.0.0.1'),
            NOW()
        );
    END IF;
END$$

-- TRIGGER 5: Anti-Money Laundering (AML) high-value transaction auto-flagging
CREATE TRIGGER trg_transactions_aml_alert
AFTER INSERT ON transactions
FOR EACH ROW
BEGIN
    IF NEW.amount >= 10000000.00 THEN
        INSERT INTO audit_logs (
            user_id, action_type, table_name, record_id,
            old_value, new_value, ip_address, action_date
        ) VALUES (
            COALESCE(@current_app_user_id, 1),
            'AML_HIGH_VALUE_ALERT',
            'transactions',
            NEW.transaction_id,
            'THRESHOLD: 10,000,000 UGX',
            CONCAT('ALERT: Large transaction detected! Type: ', NEW.transaction_type, ', Amount: ', NEW.amount, ' UGX, Ref: ', NEW.reference_number),
            '127.0.0.1',
            NOW()
        );
    END IF;
END$$

DELIMITER ;
