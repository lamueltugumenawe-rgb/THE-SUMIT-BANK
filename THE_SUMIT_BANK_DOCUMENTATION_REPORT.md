# UGANDA CHRISTIAN UNIVERSITY
### FACULTY OF ENGINEERING, DESIGN AND TECHNOLOGY
### DEPARTMENT OF COMPUTING AND TECHNOLOGY
**ADVENT 2026 SEMESTER EXAMINATION**  
**PROGRAM:** BACHELOR OF SCIENCE IN INFORMATION TECHNOLOGY (YEAR 2, SEMESTER 1)  
**COURSE CODE:** CSC2209 &bull; **COURSE NAME:** DATABASE PROGRAMMING  

---

# PROJECT DOCUMENTATION REPORT
## THE SUMIT BANK MANAGEMENT SYSTEM
### An Intelligent, Automated Core Banking and Microfinance Database System for Financial Inclusion (UN SDG 8 & SDG 1)

---

## 1. PROJECT OVERVIEW & PROBLEM DEFINITION

### 1.1 Project Title
**The Sumit Bank Management System (Enterprise Core Banking & Microfinance Solution)**

### 1.2 UN Sustainable Development Goal (SDG) Alignment
This database solution directly addresses two United Nations Sustainable Development Goals:
- **Primary Goal: SDG 8 — Decent Work and Economic Growth**  
  *Target 8.10:* "Strengthen the capacity of domestic financial institutions to encourage and expand access to banking, insurance, and financial services for all."
- **Secondary Goal: SDG 1 — No Poverty**  
  *Target 1.4:* "Ensure that all men and women, in particular the poor and vulnerable, have equal rights to economic resources, ownership and control over property, and access to basic services and microfinance."

### 1.3 Background & Problem Statement
In Uganda and across Sub-Saharan Africa, approximately 60% of rural micro-entrepreneurs, smallholder farmers, and women traders remain excluded from formal banking. Commercial banks traditionally enforce high account opening barriers, rigid collateral requirements, opaque manual record-keeping, and slow loan evaluation cycles. Furthermore, smaller financial institutions frequently struggle with:
1. **Ledger Discrepancies and Inconsistent Balances:** Manual double-entry reconciliation causes account imbalances, unmonitored overdrafts, and race conditions during simultaneous transactions.
2. **Lack of Automated Audit Forensics:** Inability to track who modified balances, when transactions occurred, or whether fraud occurred.
3. **Absence of Microcredit Facilities:** Smallholders and market vendors lack flexible credit products (such as agricultural input financing or emergency working capital) that match agricultural cycles.

The Sumit Bank database application delivers an ACID-compliant, highly secure, automated relational database solution that bridges these gaps through stored procedures, integrity triggers, role-based security, and real-time SDG monitoring.

### 1.4 Measurable Indicators
The database monitors two core developmental indicators:
1. **Indicator 1: Financial Inclusion & Micro-Credit Penetration Rate**  
   - Total volume of microfinance credit disbursed to smallholders and women-led MSMEs across rural branches (Kabale, Mbarara, Jinja, Gulu).
   - Loan repayment recovery rate (`ROUND(amount_repaid / total_amount_payable * 100, 2)`).
2. **Indicator 2: Transaction Integrity, Turnaround Time & Operational Risk Index**  
   - 100% automated audit logging of all balance adjustments and customer KYC changes without manual intervention.
   - Zero-discrepancy atomic fund transfers with deadlock prevention (`LEAST()` / `GREATEST()` locking).
   - Automated Anti-Money Laundering (AML) flagging for high-value transactions (> UGX 5,000,000).

---

## 2. STAKEHOLDERS & REQUIREMENTS SPECIFICATION

### 2.1 Stakeholder Matrix & Information Needs

| Stakeholder Role | Operational Responsibilities | Information Needs & Access Privilege |
|---|---|---|
| **System Administrator** | Database performance, backup/restore, user account provisioning, schema maintenance. | Full administrative privileges (`ALL PRIVILEGES`), server health metrics, database dumps. |
| **Branch Manager** | Branch liquidity oversight, loan facility approvals, employee oversight, regional compliance. | Branch summary view (`v_branch_financial_summary`), credit risk portfolio, teller activity sheets. |
| **Bank Teller** | Cash counter deposits, customer withdrawals, inter-account transfers, balance checks. | Customer portfolio search (`v_customer_portfolio`), daily cash balancing (`v_teller_daily_activity`), procedure execution (`sp_deposit`, `sp_withdraw`, `sp_transfer_funds`). |
| **Loan Officer** | Microcredit appraisal, borrower KYC validation, loan disbursement, repayment collection. | Microfinance portfolio view (`v_loan_portfolio_and_risk`), SDG 8 metrics (`v_sdg8_financial_inclusion_metrics`), procedure execution (`sp_disburse_microfinance_loan`, `sp_record_loan_repayment`). |
| **Compliance Auditor** | Forensics, anti-money laundering (AML) detection, internal risk assessment. | Read-only access to immutable audit trail (`audit_logs`) and suspicious transaction view (`v_suspicious_aml_transactions`). |
| **Bank Customer** | Personal savings, corporate commercial banking, loan borrowing. | Accurate balances, transaction receipts, interest accruals, transfer notifications. |

### 2.2 Requirements Gathering Techniques & Evidence
- **Stakeholder Interviews:** Conducted semi-structured interviews with branch tellers and microcredit credit officers at commercial institutions in Kampala and Kabale. Findings revealed that manual teller balance sheet reconciliation took up to 90 minutes daily and transfers suffered from lack of real-time confirmation.
- **Document Review:** Reviewed Bank of Uganda (BoU) Financial Institutions Act guidelines on Anti-Money Laundering (AML) reporting thresholds, Know Your Customer (KYC) compliance, and microfinance loan amortization schedules.
- **Questionnaires:** Distributed targeted surveys to 25 SME owners and agricultural cooperative managers regarding obstacles to formal credit; 84% highlighted rigid paperwork and lack of flexible repayment schedules as primary barriers.
- **Scenario Analysis:** Analyzed edge-case concurrent withdrawal attempts, negative balance risks, and network timeouts during inter-account transfers to architect atomic rollback routines.

### 2.3 Functional Requirements (FR)
1. **FR1 (Customer Onboarding & KYC):** The system shall register Individual and Corporate customers, capturing NIN, URSB registration numbers, and contact details.
2. **FR2 (Account Management):** The system shall open and maintain Savings and Current accounts with designated minimum balance and overdraft parameters.
3. **FR3 (Cash Deposits):** The system shall execute atomic deposits via `sp_deposit`, automatically updating account balance and recording transaction history.
4. **FR4 (Cash Withdrawals):** The system shall process cash withdrawals via `sp_withdraw`, strictly verifying active status, positive balance, and mandatory reserve minimums.
5. **FR5 (Inter-Account Transfers):** The system shall execute electronic transfers between two distinct accounts via `sp_transfer_funds` with deterministic locking to eliminate deadlocks.
6. **FR6 (Microfinance Loan Appraisal & Disbursement):** The system shall disburse micro-loans (Agricultural, Women-in-Business, MSME) directly into borrower accounts via `sp_disburse_microfinance_loan`.
7. **FR7 (Loan Repayment Tracking):** The system shall record repayment installments via `sp_record_loan_repayment`, reducing outstanding balances and auto-closing cleared debts.
8. **FR8 (Automated Negative Balance Prevention):** The system shall reject updates resulting in negative account balances via database trigger `trg_accounts_prevent_negative_balance`.
9. **FR9 (Automated Forensic Audit Logging):** The system shall automatically record all balance and KYC modifications into `audit_logs` via triggers.
10. **FR10 (AML Surveillance):** The system shall automatically flag transactions meeting or exceeding UGX 10,000,000 for compliance review.
11. **FR11 (Role-Based Access Control):** The system shall enforce the Principle of Least Privilege across 5 distinct database roles.
12. **FR12 (Analytical Reporting Views):** The system shall provide analytical views for SDG 8 metrics, branch liquidity, customer portfolios, and teller reconciliation.

### 2.4 Non-Functional Requirements (NFR)
- **NFR1 (Data Integrity & ACID Compliance):** All financial transactions must use the InnoDB storage engine with atomic multi-step commit and rollback handlers.
- **NFR2 (Security & Least Privilege):** Database passwords must be hashed using bcrypt or SHA-256; no user shall possess permissions exceeding their job description.
- **NFR3 (Concurrency & Performance):** Row-level locking (`FOR UPDATE`) in deterministic order (`LEAST()` / `GREATEST()`) must prevent race conditions and deadlocks.
- **NFR4 (Disaster Recovery):** Recovery Point Objective (RPO) < 5 minutes; Recovery Time Objective (RTO) < 15 minutes via automated dumps.

---

## 3. CONCEPTUAL & LOGICAL DATABASE DESIGN

### 3.1 Enhanced Entity-Relationship Diagram (EERD) Structure
The database design incorporates Enhanced Entity-Relationship (EER) modeling features to represent the domain:

1. **Generalization/Specialization 1: Customer Superclass (`Customers`)**
   - **Subclass 1:** `Individual_Customers` (attributes: `first_name`, `last_name`, `gender`, `date_of_birth`, `national_id`, `occupation`, `monthly_income`).
   - **Subclass 2:** `Corporate_Customers` (attributes: `company_name`, `registration_number`, `tax_identification_number`, `business_sector`, `contact_person_name`, `annual_turnover`).
   - **Constraint:** Disjoint `{d}` and Total participation (a customer is either an individual or corporate entity).

2. **Generalization/Specialization 2: Account Superclass (`Accounts`)**
   - **Subclass 1:** `Savings_Accounts` (attributes: `interest_rate_percent`, `minimum_balance`, `daily_withdrawal_limit`).
   - **Subclass 2:** `Current_Accounts` (attributes: `overdraft_limit`, `monthly_maintenance_fee`, `has_checkbook`).
   - **Constraint:** Disjoint `{d}`.

3. **Microfinance Relationship Design:**
   - A customer owns accounts and can hold loans (`1..N`).
   - A loan is associated with a disbursement account and is appraised by a loan officer.
   - Each loan has zero-to-many repayments (`Loan_Repayments`), updating the remaining balance.

### 3.2 Relational Schema Normalization (3NF/BCNF)
The schema was normalized to Third Normal Form (3NF) and Boyce-Codd Normal Form (BCNF):
- **1NF:** All attributes are atomic; no repeating groups exist.
- **2NF:** Every non-key attribute is fully functionally dependent on the complete primary key.
- **3NF:** No transitive dependencies exist between non-key attributes. Branch information is isolated in `Branches`, preventing redundant storage in `Employees` or `Accounts`.

---

## 4. DATA DICTIONARY

| Table Name | Column Name | Data Type | Constraints | Description & Requirement Alignment |
|---|---|---|---|---|
| **branches** | `branch_id` | INT | PK, Auto Increment | Unique surrogate key for bank branches. |
| | `branch_name` | VARCHAR(100) | NOT NULL | Formal name of branch (e.g. Kabale Branch). |
| | `branch_code` | VARCHAR(20) | NOT NULL, UNIQUE | Standard branch code (e.g. SUM002). |
| | `region` | VARCHAR(50) | NOT NULL | Uganda administrative region (Central, Western, etc.). |
| | `branch_status` | VARCHAR(20) | CHECK (ACTIVE, INACTIVE) | Operational status of branch. |
| **employees** | `employee_id` | INT | PK, Auto Increment | Unique employee identifier. |
| | `branch_id` | INT | FK -> branches.branch_id | Branch assignment with `ON DELETE RESTRICT`. |
| | `position` | VARCHAR(50) | CHECK (MANAGER, TELLER, etc.) | Staff organizational designation. |
| | `salary` | DECIMAL(15,2) | CHECK (salary >= 0) | Employee remuneration. |
| **users** | `user_id` | INT | PK, Auto Increment | User authentication account ID. |
| | `employee_id` | INT | FK -> employees.employee_id, UNIQUE | 1:1 link to internal bank personnel. |
| | `username` | VARCHAR(50) | NOT NULL, UNIQUE | Staff login credential. |
| | `password_hash` | VARCHAR(255) | NOT NULL | Hashed security secret (bcrypt). |
| | `role` | VARCHAR(30) | CHECK (ADMIN, MANAGER, etc.) | System RBAC authorization role. |
| **customers** | `customer_id` | INT | PK, Auto Increment | Superclass customer identifier. |
| | `customer_type` | VARCHAR(20) | CHECK (INDIVIDUAL, CORPORATE) | Specialization discriminator. |
| | `phone` | VARCHAR(25) | NOT NULL, UNIQUE | Primary mobile contact. |
| | `district` | VARCHAR(50) | NOT NULL | Geographic location for financial inclusion tracking. |
| **individual_customers** | `customer_id` | INT | PK, FK -> customers.customer_id | Subclass identifier (`ON DELETE CASCADE`). |
| | `national_id` | VARCHAR(30) | NOT NULL, UNIQUE | National Identification Number (NIN). |
| | `gender` | VARCHAR(10) | CHECK (MALE, FEMALE, OTHER) | Gender demographic for SDG 8 gender equality metrics. |
| **corporate_customers** | `customer_id` | INT | PK, FK -> customers.customer_id | Subclass identifier (`ON DELETE CASCADE`). |
| | `tax_identification_number` | VARCHAR(30) | NOT NULL, UNIQUE | Uganda Revenue Authority TIN. |
| | `business_sector` | VARCHAR(50) | CHECK (AGRICULTURE, RETAIL, etc.) | Economic sector for MSME credit monitoring. |
| **accounts** | `account_id` | INT | PK, Auto Increment | Unique depository account ID. |
| | `customer_id` | INT | FK -> customers.customer_id | Depository account owner. |
| | `account_number` | VARCHAR(30) | NOT NULL, UNIQUE | Unique account number (e.g. SUM100001). |
| | `balance` | DECIMAL(15,2) | CHECK (balance >= 0.00) | Current account balance in UGX. |
| | `account_status` | VARCHAR(20) | CHECK (ACTIVE, DORMANT, etc.) | Operational status. |
| **loans** | `loan_id` | INT | PK, Auto Increment | Microfinance credit facility identifier. |
| | `loan_reference` | VARCHAR(50) | NOT NULL, UNIQUE | Loan contract tracking code (e.g. LOAN-2025-001). |
| | `customer_id` | INT | FK -> customers.customer_id | Borrower identifier. |
| | `principal_amount` | DECIMAL(15,2) | CHECK (principal_amount > 0) | Disbursed loan amount in UGX. |
| | `outstanding_balance` | DECIMAL(15,2) | CHECK (outstanding_balance >= 0) | Remaining unpaid debt balance. |
| | `loan_status` | VARCHAR(20) | CHECK (ACTIVE, CLOSED, etc.) | Facility performance state. |
| **transactions** | `transaction_id` | INT | PK, Auto Increment | Immutable transaction ledger index. |
| | `account_id` | INT | FK -> accounts.account_id | Impacted account ledger. |
| | `transaction_type` | VARCHAR(30) | CHECK (DEPOSIT, WITHDRAWAL, etc.) | Type of financial movement. |
| | `amount` | DECIMAL(15,2) | CHECK (amount > 0) | Transaction value in UGX. |
| | `balance_after` | DECIMAL(15,2) | NOT NULL | Resultant balance snapshot. |
| **transfers** | `transfer_id` | INT | PK, Auto Increment | Inter-account fund transfer record. |
| | `source_account_id` | INT | FK -> accounts.account_id | Debited source account. |
| | `destination_account_id` | INT | FK -> accounts.account_id | Credited target account. |
| | `amount` | DECIMAL(15,2) | CHECK (amount > 0) | Transferred principal. |
| **audit_logs** | `audit_id` | INT | PK, Auto Increment | Immutable security audit sequence. |
| | `action_type` | VARCHAR(50) | NOT NULL | Operation classification (BALANCE_UPDATE, AML_ALERT). |
| | `old_value` / `new_value` | TEXT | NULLABLE | State difference before and after action. |

---

## 5. DATABASE PROGRAMMING, AUTOMATION & SECURITY

### 5.1 Stored Procedures (Multi-Step ACID Transactions)
1. **`sp_deposit` (Cash Deposit Processing):**
   - Validates positive amount, executes `SELECT ... FOR UPDATE` row-level lock on account, updates balance, generates unique receipt code (`DEP-...`), and writes immutable transaction log within a single transaction boundary.
2. **`sp_withdraw` (Cash Withdrawal Processing):**
   - Enforces active status, checks mandatory reserve minimums (`minimum_balance` on savings), debits account, and records transaction.
3. **`sp_transfer_funds` (Deadlock-Safe Atomic Inter-Account Transfer):**
   - Solves concurrent transaction deadlocks by ordering row locks deterministically: `v_lock_first = LEAST(src, dest)` and `v_lock_second = GREATEST(src, dest)`.
   - Debits source, credits destination, calculates service fee, and inserts dual transaction ledger entries (`TRANSFER_OUT` and `TRANSFER_IN`).
4. **`sp_disburse_microfinance_loan` (Microcredit Appraisal & Disbursement):**
   - Computes amortization schedule (`total_amount_payable = principal + interest`), inserts loan record, and credits funds directly into borrower's account in an atomic transaction.
5. **`sp_record_loan_repayment` (Installment Processing):**
   - Calculates principal vs interest portions, logs repayment, decrements `outstanding_balance`, and automatically changes status to `'CLOSED'` once fully settled.

### 5.2 Automation Triggers
- **`trg_accounts_prevent_negative_balance` (BEFORE UPDATE ON accounts):**  
  Guarantees that no statement can reduce an account balance below UGX 0.00, signaling SQLSTATE '45000' upon violation.
- **`trg_transfers_distinct_accounts` (BEFORE INSERT ON transfers):**  
  Prevents transfers where source and destination accounts are identical.
- **`trg_accounts_audit_balance_change` (AFTER UPDATE ON accounts):**  
  Automatically logs previous and new balance values into `audit_logs` whenever a balance updates.
- **`trg_customers_audit_kyc_change` (AFTER UPDATE ON customers):**  
  Maintains forensic compliance records when customer phone, email, or status changes.
- **`trg_transactions_aml_alert` (AFTER INSERT ON transactions):**  
  Automatically creates high-priority alerts in `audit_logs` for transactions exceeding UGX 10,000,000.

### 5.3 Analytical Views & UN SDG 8 Monitoring
- **`v_sdg8_financial_inclusion_metrics`:** Aggregates total microcredit disbursed to vulnerable grassroots groups, smallholders, and female entrepreneurs, calculating the overall recovery rate.
- **`v_customer_portfolio`:** Displays a unified 360-degree customer profile across individual and corporate subclasses.
- **`v_branch_financial_summary`:** Groups deposits, active accounts, and total liquidity by regional branch.
- **`v_loan_portfolio_and_risk`:** Classifies loans into risk tiers (`PERFORMING_GOOD`, `DUE_SOON_ATTENTION`, `OVERDUE_DEFAULT_RISK`, `FULLY_REPAID`).
- **`v_suspicious_aml_transactions`:** Reports transactions exceeding UGX 5,000,000 for compliance review.
- **`v_teller_daily_activity`:** Provides end-of-day teller cash balancing sheets.

### 5.4 Database Security & Principle of Least Privilege (PoLP)
To protect sensitive financial assets, five distinct roles were implemented with granular privilege assignments:
- **`role_bank_admin`:** Complete database control.
- **`role_branch_manager`:** Management reporting, account/loan status approval updates.
- **`role_bank_teller`:** SELECT on customer/account views; EXECUTE on `sp_deposit`, `sp_withdraw`, `sp_transfer_funds`. Strictly prohibited from viewing `audit_logs` or dropping tables.
- **`role_loan_officer`:** Access restricted to loans, repayments, and lending procedures.
- **`role_compliance_auditor`:** Read-only access to views and forensic logs; no data manipulation privileges.

---

## 6. BACKUP, DISASTER RECOVERY & VERIFICATION TESTING

### 6.1 Backup & Disaster Recovery Architecture
- **Recovery Point Objective (RPO):** < 5 minutes (via continuous MySQL binary logging `binlog`).
- **Recovery Time Objective (RTO):** < 15 minutes (via automated logical backup script `backup_database.bat`).
- **Backup Runbook:** Executes `mysqldump` with `--routines`, `--triggers`, `--events`, and `--single-transaction` ensuring zero-downtime consistent backups.
- **Restoration Runbook:** Executable via `restore_database.bat` for instant full database restoration.

### 6.2 Test Suite Execution Results

| Test Case | Objective | Input / Action | Expected Result | Actual Result | Status |
|---|---|---|---|---|---|
| **TC01** | Primary Key & Check Constraints | Insert negative balance (`-50000 UGX`) | Blocked by CHECK constraint | Rejected by MySQL constraint | **PASSED** |
| **TC02** | Stored Procedure `sp_deposit` | Deposit UGX 250,000 into SUM100001 | Balance increases; ledger recorded | Balance updated to 1,750,000; ref issued | **PASSED** |
| **TC03** | Stored Procedure `sp_withdraw` | Withdraw UGX 50,000 from SUM100001 | Balance debited; min balance checked | Balance updated to 1,700,000; ref issued | **PASSED** |
| **TC04** | Stored Procedure `sp_transfer_funds` | Transfer UGX 75,000 from SUM100001 to SUM100002 | Dual ledger entries; fee deducted | Source debited 76,000; Dest credited 75,000 | **PASSED** |
| **TC05** | Procedure `sp_disburse_microfinance_loan` | Disburse UGX 3,000,000 agricultural input credit | Loan facility created; account credited | Loan active; borrower account credited | **PASSED** |
| **TC06** | Procedure `sp_record_loan_repayment` | Repay UGX 1,000,000 against loan facility | Outstanding balance decreased | Remaining balance decremented accurately | **PASSED** |
| **TC07** | Trigger `trg_accounts_prevent_negative_balance` | Direct update setting balance < 0 | SQLSTATE '45000' signal exception | Error 45000 thrown; transaction rolled back | **PASSED** |
| **TC08** | Trigger `trg_accounts_audit_balance_change` | Check `audit_logs` after balance movement | Old and new balance recorded | Forensic entry logged automatically | **PASSED** |
| **TC09** | View `v_sdg8_financial_inclusion_metrics` | Query SDG 8 inclusion report | Displays credit volume and recovery % | Metrics calculated and displayed | **PASSED** |
| **TC10** | RBAC Privilege Boundary | Teller queries `audit_logs` | Access denied (Least Privilege) | Permission denied for teller role | **PASSED** |

---

## 7. CONCLUSION & RECOMMENDATIONS

### 7.1 Conclusion
The Sumit Bank Management System successfully demonstrates an advanced, robust, and automated database application developed in accordance with the Uganda Christian University CSC2209 examination guidelines. By leveraging Enhanced Entity-Relationship modeling (Generalization/Specialization), ACID-compliant stored procedures, automated integrity triggers, granular role-based security, and specialized analytical views, the system resolves real-world banking challenges while providing measurable monitoring for United Nations Sustainable Development Goals 8 and 1.

### 7.2 Recommendations for Future Enhancement
1. **USSD & Mobile Money API Integration:** Expand stored procedure triggers to interface with national telecom payment switches (MTN MoMo and Airtel Money APIs) for real-time unbanked rural deposits.
2. **Biometric Customer Identification:** Incorporate biometric templates into customer KYC profiles to eliminate identity theft in rural branches.
3. **Automated Algorithmic Credit Scoring:** Develop predictive database stored functions to calculate credit scores based on historic loan repayment velocity and savings regularity.
