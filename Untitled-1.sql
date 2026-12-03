
USE the_sumit_bank;

INSERT INTO Branches
(branch_name, branch_code, location, phone, email)
VALUES
('Kampala Main Branch', 'SUM001', 'Kampala',
 '+256700111001', 'kampala@sumitbank.com'),

('Kabale Branch', 'SUM002', 'Kabale',
 '+256700111002', 'kabale@sumitbank.com'),

('Mbarara Branch', 'SUM003', 'Mbarara',
 '+256700111003', 'mbarara@sumitbank.com');



USE the_sumit_bank;

INSERT INTO Customers
(first_name, last_name, gender, date_of_birth,
 phone, email, address, national_id, registration_date)
VALUES
('John', 'Mugisha', 'Male', '1998-05-12',
 '+256701111001', 'john.mugisha@gmail.com',
 'Kampala, Uganda', 'CM98005120001', '2026-11-20'),

('Sarah', 'Nakamya', 'Female', '2000-08-20',
 '+256701111002', 'sarah.nakamya@gmail.com',
 'Kabale, Uganda', 'CF00008200002', '2026-11-20'),

('David', 'Tumusiime', 'Male', '1997-03-15',
 '+256701111003', 'david.tumusiime@gmail.com',
 'Mbarara, Uganda', 'CM97003150003', '2026-11-20');


USE the_sumit_bank;

INSERT INTO Employees
(branch_id, first_name, last_name, phone, email,
 position, employment_date, employment_status)
VALUES
(1, 'Peter', 'Kato', '+256702222001',
 'peter.kato@sumitbank.com',
 'MANAGER', '2025-01-10', 'ACTIVE'),

(2, 'Mary', 'Atwine', '+256702222002',
 'mary.atwine@sumitbank.com',
 'TELLER', '2025-03-15', 'ACTIVE'),

(3, 'Robert', 'Byaruhanga', '+256702222003',
 'robert.byaruhanga@sumitbank.com',
 'TELLER', '2025-06-20', 'ACTIVE');


USE the_sumit_bank;

INSERT INTO Users
(employee_id, username, password_hash, role, account_status)
VALUES
(1, 'peter_admin', SHA2('PeterDemo123!', 256),
 'ADMIN', 'ACTIVE'),

(2, 'mary_teller', SHA2('MaryDemo123!', 256),
 'TELLER', 'ACTIVE'),

(3, 'robert_teller', SHA2('RobertDemo123!', 256),
 'TELLER', 'ACTIVE');



INSERT INTO Accounts
(customer_id, branch_id, account_number,
 account_type, balance, currency, account_status)
VALUES
(1, 1, 'SUMIT100001', 'SAVINGS',
 500000.00, 'UGX', 'ACTIVE'),

(2, 2, 'SUMIT100002', 'SAVINGS',
 750000.00, 'UGX', 'ACTIVE'),

(3, 3, 'SUMIT100003', 'CURRENT',
 1200000.00, 'UGX', 'ACTIVE');



SELECT * FROM Accounts;


USE the_sumit_bank;

START TRANSACTION;

-- Record the three transactions
INSERT INTO Transactions
(account_id, employee_id, transaction_type,
 amount, reference_number, transaction_status, description)
VALUES
(1, 1, 'DEPOSIT', 100000.00,
 'SUMTRX001', 'SUCCESS', 'Customer cash deposit'),

(2, 2, 'WITHDRAWAL', 50000.00,
 'SUMTRX002', 'SUCCESS', 'Customer cash withdrawal'),

(3, 3, 'DEPOSIT', 200000.00,
 'SUMTRX003', 'SUCCESS', 'Customer cash deposit');

-- Update the corresponding account balances
UPDATE Accounts
SET balance = balance + 100000.00
WHERE account_id = 1;

UPDATE Accounts
SET balance = balance - 50000.00
WHERE account_id = 2;

UPDATE Accounts
SET balance = balance + 200000.00
WHERE account_id = 3;

COMMIT;



SELECT * FROM Transactions;

SELECT
    account_number,
    account_type,
    balance,
    currency
FROM Accounts;




SELECT * FROM Transactions;

SELECT
    account_number,
    account_type,
    balance,
    currency
FROM Accounts;


USE the_sumit_bank;

START TRANSACTION;

-- Deduct money from John's account
UPDATE Accounts
SET balance = balance - 100000.00
WHERE account_id = 1
AND balance >= 100000.00;

-- Add money to Sarah's account
UPDATE Accounts
SET balance = balance + 100000.00
WHERE account_id = 2;

-- Record the transfer
INSERT INTO Transfers
(source_account_id, destination_account_id,
 initiated_by, amount, reference_number,
 transfer_status, description)
VALUES
(1, 2, 1, 100000.00, 'SUMTRF001',
 'SUCCESS', 'Transfer from John to Sarah');

COMMIT;



SELECT * FROM Transfers;

SELECT
    account_number,
    balance,
    currency
FROM Accounts;



USE the_sumit_bank;

INSERT INTO Audit_Logs
(user_id, action, table_name, record_id,
 old_value, new_value, ip_address)
VALUES
(1, 'REGISTER CUSTOMER', 'Customers',
 1, NULL, 'John Mugisha registered',
 '127.0.0.1'),

(2, 'PROCESS DEPOSIT', 'Transactions',
 1, NULL, 'Deposit of UGX 100000',
 '127.0.0.1'),

(2, 'PROCESS WITHDRAWAL', 'Transactions',
 2, NULL, 'Withdrawal of UGX 50000',
 '127.0.0.1'),

(1, 'INITIATE TRANSFER', 'Transfers',
 1, NULL, 'Transfer of UGX 100000',
 '127.0.0.1');


SELECT * FROM Audit_Logs;



SHOW TABLES;

SELECT 'Branches' AS Table_Name,
COUNT(*) AS Total_Records FROM Branches

UNION ALL

SELECT 'Customers', COUNT(*) FROM Customers

UNION ALL

SELECT 'Employees', COUNT(*) FROM Employees

UNION ALL

SELECT 'Accounts', COUNT(*) FROM Accounts

UNION ALL

SELECT 'Users', COUNT(*) FROM Users

UNION ALL

SELECT 'Transactions', COUNT(*) FROM Transactions

UNION ALL

SELECT 'Transfers', COUNT(*) FROM Transfers

UNION ALL

SELECT 'Audit_Logs', COUNT(*) FROM Audit_Logs;


USE the_sumit_bank;

SELECT
    Customers.customer_id,
    Customers.first_name,
    Customers.last_name,
    Accounts.account_number,
    Accounts.account_type,
    Accounts.balance,
    Accounts.currency,
    Branches.branch_name
FROM Customers

INNER JOIN Accounts
    ON Customers.customer_id = Accounts.customer_id

INNER JOIN Branches
    ON Accounts.branch_id = Branches.branch_id;



SELECT
    Transactions.transaction_id,
    Accounts.account_number,
    Transactions.transaction_type,
    Transactions.amount,
    Transactions.transaction_date,
    Transactions.reference_number,
    Transactions.transaction_status
FROM Transactions

INNER JOIN Accounts
    ON Transactions.account_id = Accounts.account_id

ORDER BY Transactions.transaction_date DESC;



SELECT
    COUNT(*) AS Total_Accounts,
    SUM(balance) AS Total_Bank_Balance,
    AVG(balance) AS Average_Balance,
    MAX(balance) AS Highest_Balance,
    MIN(balance) AS Lowest_Balance
FROM Accounts;



SELECT
    account_type,
    COUNT(*) AS Number_of_Accounts,
    SUM(balance) AS Total_Balance,
    AVG(balance) AS Average_Balance
FROM Accounts
GROUP BY account_type;



SELECT
    account_type,
    SUM(balance) AS Total_Balance
FROM Accounts
GROUP BY account_type
HAVING SUM(balance) > 1000000;



SELECT
    Customers.first_name,
    Customers.last_name,
    Accounts.account_number,
    Accounts.balance
FROM Customers

INNER JOIN Accounts
    ON Customers.customer_id = Accounts.customer_id

WHERE Accounts.balance >
    (SELECT AVG(balance) FROM Accounts);


USE the_sumit_bank;

SHOW FULL TABLES
WHERE Table_type = 'VIEW';


USE the_sumit_bank;

CREATE OR REPLACE VIEW Customer_Account_View AS
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    a.account_number,
    a.account_type,
    a.balance,
    b.branch_name
FROM Customers c
INNER JOIN Accounts a
    ON c.customer_id = a.customer_id
INNER JOIN Branches b
    ON a.branch_id = b.branch_id;


SELECT * FROM Customer_Account_View;



USE the_sumit_bank;

DELIMITER $$

CREATE PROCEDURE Make_Deposit(
    IN p_account_number VARCHAR(30),
    IN p_amount DECIMAL(15,2),
    IN p_employee_id INT,
    IN p_reference_number VARCHAR(50),
    IN p_description VARCHAR(255),
    OUT p_new_balance DECIMAL(15,2)
)
BEGIN
    DECLARE v_account_id INT;
    DECLARE v_balance DECIMAL(15,2);
    DECLARE v_status VARCHAR(20);
    DECLARE v_not_found INT DEFAULT 0;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_not_found = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Deposit amount must be greater than zero';
    END IF;

    START TRANSACTION;

    SELECT account_id, balance, account_status
    INTO v_account_id, v_balance, v_status
    FROM Accounts
    WHERE account_number = p_account_number
    FOR UPDATE;

    IF v_not_found = 1 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Account number does not exist';
    END IF;

    IF v_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Account is not active';
    END IF;

    UPDATE Accounts
    SET balance = balance + p_amount
    WHERE account_id = v_account_id;

    INSERT INTO Transactions (
        account_id,
        employee_id,
        transaction_type,
        amount,
        reference_number,
        transaction_status,
        description
    )
    VALUES (
        v_account_id,
        p_employee_id,
        'DEPOSIT',
        p_amount,
        p_reference_number,
        'SUCCESS',
        p_description
    );

    
USE the_sumit_bank;
    SET p_new_balance = v_balance + p_amount;

    COMMIT;
END$$

DELIMITER ;

SET @new_balance = 0;

CALL Make_Deposit(
    'SUMIT100001',
    50000,
    1,
    'SUMTRX004',
    'Test deposit using stored procedure',
    @new_balance
);

SELECT @new_balance AS Updated_Account_Balance;
