
USE the_sumit_bank;
ALTER TABLE transactions
DROP CHECK chk_transaction_type,
ADD CONSTRAINT chk_transaction_type
CHECK (
    transaction_type IN (
        'DEPOSIT',
        'WITHDRAWAL',
        'TRANSFER'
    )
);

DELIMITER //

CREATE PROCEDURE sp_transfer(
    IN p_source_account_id INT,
    IN p_destination_account_id INT,
    IN p_user_id INT,
    IN p_employee_id INT,
    IN p_amount DECIMAL(15,2),
    IN p_reference_number VARCHAR(50),
    IN p_description VARCHAR(255)
)
BEGIN
    DECLARE v_source_balance DECIMAL(15,2);
    DECLARE v_destination_balance DECIMAL(15,2);
    DECLARE v_source_status VARCHAR(20);
    DECLARE v_destination_status VARCHAR(20);
    DECLARE v_source_currency CHAR(3);
    DECLARE v_destination_currency CHAR(3);
    DECLARE v_lock_id INT;
    DECLARE v_found INT DEFAULT 1;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_found = 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_source_account_id IS NULL
       OR p_destination_account_id IS NULL
       OR p_source_account_id = p_destination_account_id THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid source or destination account';
    END IF;

    IF p_amount IS NULL OR p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Transfer amount must be greater than zero';
    END IF;

    IF p_reference_number IS NULL
       OR p_reference_number = ''
       OR CHAR_LENGTH(p_reference_number) > 46 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid transfer reference number';
    END IF;

    -- Lock both accounts in ascending ID order
    SET v_found = 1;

    SELECT account_id INTO v_lock_id
    FROM accounts
    WHERE account_id = LEAST(
        p_source_account_id,
        p_destination_account_id
    )
    FOR UPDATE;

    IF v_found = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Source or destination account does not exist';
    END IF;

    SET v_found = 1;

    SELECT account_id INTO v_lock_id
    FROM accounts
    WHERE account_id = GREATEST(
        p_source_account_id,
        p_destination_account_id
    )
    FOR UPDATE;

    IF v_found = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Source or destination account does not exist';
    END IF;

    -- Read source account
    SET v_found = 1;

    SELECT balance, account_status, currency
    INTO v_source_balance, v_source_status, v_source_currency
    FROM accounts
    WHERE account_id = p_source_account_id;

    IF v_found = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Source account does not exist';
    END IF;

    -- Read destination account
    SET v_found = 1;

    SELECT balance, account_status, currency
    INTO v_destination_balance, v_destination_status,
         v_destination_currency
    FROM accounts
    WHERE account_id = p_destination_account_id;

    IF v_found = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Destination account does not exist';
    END IF;

    IF v_source_status <> 'ACTIVE'
       OR v_destination_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Both accounts must be active';
    END IF;

    IF v_source_currency <> v_destination_currency THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Account currencies must match';
    END IF;

    IF v_source_balance < p_amount THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient account balance';
    END IF;

    -- Debit sender
    UPDATE accounts
    SET balance = balance - p_amount
    WHERE account_id = p_source_account_id;

    -- Credit receiver
    UPDATE accounts
    SET balance = balance + p_amount
    WHERE account_id = p_destination_account_id;

    -- Record transfer
    INSERT INTO transfers (
        source_account_id,
        destination_account_id,
        initiated_by,
        amount,
        transfer_date,
        reference_number,
        transfer_status,
        description
    )
    VALUES (
        p_source_account_id,
        p_destination_account_id,
        p_user_id,
        p_amount,
        NOW(),
        p_reference_number,
        'SUCCESS',
        p_description
    );

    -- Record sender transaction
    INSERT INTO transactions (
        account_id,
        employee_id,
        transaction_type,
        amount,
        transaction_date,
        reference_number,
        transaction_status,
        description
    )
    VALUES (
        p_source_account_id,
        p_employee_id,
        'TRANSFER',
        p_amount,
        NOW(),
        CONCAT(p_reference_number, '-OUT'),
        'SUCCESS',
        'Outgoing transfer'
    );

    -- Record receiver transaction
    INSERT INTO transactions (
        account_id,
        employee_id,
        transaction_type,
        amount,
        transaction_date,
        reference_number,
        transaction_status,
        description
    )
    VALUES (
        p_destination_account_id,
        p_employee_id,
        'TRANSFER',
        p_amount,
        NOW(),
        CONCAT(p_reference_number, '-IN'),
        'SUCCESS',
        'Incoming transfer'
    );

    COMMIT;

END //

DELIMITER ;

SHOW PROCEDURE STATUS
WHERE Db = 'the_sumit_bank';

CALL sp_transfer(
    1,
    2,
    1,
    1,
    10000.00,
    'SUMTRF002',
    'Procedure testing transfer'
);

SELECT
    account_id,
    account_number,
    balance
FROM accounts
WHERE account_id IN (1, 2);

SELECT *
FROM transfers
WHERE reference_number = 'SUMTRF002';

SELECT
    transaction_id,
    account_id,
    transaction_type,
    amount,
    reference_number,
    transaction_status,
    description
FROM transactions
WHERE reference_number IN (
    'SUMTRF002-OUT',
    'SUMTRF002-IN'
);

SELECT
    t.transaction_id,
    c.first_name,
    c.last_name,
    a.account_number,
    t.transaction_type,
    t.amount,
    t.reference_number,
    t.transaction_status,
    t.transaction_date
FROM transactions t
JOIN accounts a
    ON t.account_id = a.account_id
JOIN customers c
    ON a.customer_id = c.customer_id
ORDER BY t.transaction_date DESC;

SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    c.phone,
    a.account_number,
    a.account_type,
    a.balance,
    a.currency,
    a.account_status
FROM customers c
JOIN accounts a
    ON c.customer_id = a.customer_id
ORDER BY c.customer_id;

SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    c.phone,
    a.account_number,
    a.account_type,
    a.balance,
    a.currency,
    a.account_status
FROM customers c
JOIN accounts a
    ON c.customer_id = a.customer_id
ORDER BY c.customer_id;

SELECT
    DATE(transaction_date) AS transaction_day,
    transaction_type,
    COUNT(*) AS total_transactions,
    SUM(amount) AS total_amount
FROM transactions
GROUP BY
    DATE(transaction_date),
    transaction_type
ORDER BY transaction_day DESC;

DESCRIBE audit_logs;

INSERT INTO audit_logs (
    user_id,
    action,
    table_name,
    record_id,
    old_value,
    new_value,
    ip_address
)
VALUES (
    1,
    'TEST AUDIT LOG',
    'accounts',
    1,
    'Balance: 505000.00',
    'Balance: 495000.00',
    '127.0.0.1'
);

SELECT *
FROM audit_logs
ORDER BY audit_id DESC
LIMIT 1;

DELIMITER //

CREATE TRIGGER trg_account_balance_audit
AFTER UPDATE ON accounts
FOR EACH ROW
BEGIN
    IF OLD.balance <> NEW.balance THEN
        INSERT INTO audit_logs (
            user_id,
            action,
            table_name,
            record_id,
            old_value,
            new_value,
            ip_address
        )
        VALUES (
            1,
            'ACCOUNT BALANCE UPDATED',
            'accounts',
            NEW.account_id,
            CONCAT('Balance: ', OLD.balance),
            CONCAT('Balance: ', NEW.balance),
            '127.0.0.1'
        );
    END IF;
END //

DELIMITER ;

UPDATE accounts
SET balance = balance + 1
WHERE account_id = 1;

SELECT *
FROM audit_logs
WHERE table_name = 'accounts'
  AND record_id = 1
ORDER BY audit_id DESC
LIMIT 1;

SELECT *
FROM audit_logs
WHERE table_name = 'accounts'
  AND record_id = 1
ORDER BY audit_id DESC
LIMIT 1;

UPDATE accounts
SET balance = 495000.00
WHERE account_id = 1
AND balance = 495001.00;

SELECT account_id, account_number, balance
FROM accounts
WHERE account_id = 1;

SELECT audit_id, action, old_value, new_value, action_date
FROM audit_logs
WHERE table_name = 'accounts'
  AND record_id = 1
ORDER BY audit_id DESC
LIMIT 3;

SHOW TRIGGERS
FROM the_sumit_bank;

SELECT user_id, username, role
FROM users;

DESCRIBE users;

SET @current_user_id = 1;

SELECT @current_user_id AS current_logged_in_user;

DROP TRIGGER IF EXISTS trg_account_balance_audit;

DELIMITER //

CREATE TRIGGER trg_account_balance_audit
AFTER UPDATE ON accounts
FOR EACH ROW
BEGIN
    IF OLD.balance <> NEW.balance THEN
        INSERT INTO audit_logs (
            user_id,
            action,
            table_name,
            record_id,
            old_value,
            new_value,
            ip_address
        )
        VALUES (
            COALESCE(@current_user_id, 1),
            'ACCOUNT BALANCE UPDATED',
            'accounts',
            NEW.account_id,
            CONCAT('Balance: ', OLD.balance),
            CONCAT('Balance: ', NEW.balance),
            '127.0.0.1'
        );
    END IF;
END //

DELIMITER ;

SET @current_user_id = 2;

UPDATE accounts
SET balance = balance + 1
WHERE account_id = 1;

SELECT
    audit_id,
    user_id,
    action,
    table_name,
    record_id,
    old_value,
    new_value
FROM audit_logs
ORDER BY audit_id DESC
LIMIT 1;

UPDATE accounts
SET balance = 495000.00
WHERE account_id = 1
AND balance = 495001.00;

SELECT
    audit_id,
    user_id,
    action,
    old_value,
    new_value,
    action_date
FROM audit_logs
WHERE record_id = 1
ORDER BY audit_id DESC
LIMIT 3;

SHOW PROCEDURE STATUS
WHERE Db = 'the_sumit_bank';

SHOW TRIGGERS
FROM the_sumit_bank;