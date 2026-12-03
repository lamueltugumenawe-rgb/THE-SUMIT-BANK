# THE SUMIT BANK MANAGEMENT SYSTEM
### Uganda Christian University (UCU) &bull; Faculty of Engineering, Design and Technology
**Course:** CSC2209 Database Programming &bull; **Semester:** Advent 2026 Examination  
**Project Theme:** Banking, Finance & Microfinance  
**UN SDG Alignment:** SDG 8 (Target 8.10) & SDG 1 (Target 1.4) &bull; Financial Inclusion & Microcredit

---

## 1. Quick Start Guide

### Prerequisites
- MySQL Server 8.0+ running on `localhost:3306` (Credentials configured in `.env`)
- Node.js (v18+)

### Step 1: Database Setup & Population
To initialize or restore the database from scratch, run in cmd / powershell:
```bash
# Option A: One-click batch restore from full database dump
.\restore_database.bat

# Option B: Run numbered scripts sequentially
mysql -u root -p < sql/01_database_setup.sql
mysql -u root -p < sql/02_schema_ddl.sql
mysql -u root -p < sql/03_sample_data_dml.sql
mysql -u root -p < sql/04_views_and_reporting.sql
mysql -u root -p < sql/05_stored_procedures_and_triggers.sql
mysql -u root -p < sql/06_security_rbac_and_users.sql
```

### Step 2: Run Verification Test Suite
```bash
mysql -u root -p < sql/08_testing_and_verification.sql
```

### Step 3: Start Web Management System
```bash
npm start
```
Visit in your browser: **`http://localhost:3000`**

#### Quick Staff Credentials for Demonstration:
- **System Admin:** `peter_admin` / `Admin123!`
- **Branch Manager:** `agnes_manager` / `Manager123!`
- **Bank Teller:** `mary_teller` / `Teller123!`
- **Loan Officer:** `brian_loan` / `Loan123!`
- **Compliance Auditor:** `david_auditor` / `Auditor123!`

---

## 2. Examination Milestones Mapping (100% Complete)

| Milestone & Weight | Exam Requirement | Project Implementation & File Links |
|---|---|---|
| **Milestone 1 [20%]** | Project Title, Problem Definition, SDG Mapping, Stakeholders & Info Needs, Requirements Gathering Evidence, Functional & Non-Functional Req. | &bull; [THE_SUMIT_BANK_DOCUMENTATION_REPORT.md](file:///c:/Users/STUDENT/Desktop/THE%20SUMIT%20BANK/THE_SUMIT_BANK_DOCUMENTATION_REPORT.md)<br>&bull; Aligned with UN SDG 8 (Target 8.10) & SDG 1 (Target 1.4)<br>&bull; Detailed stakeholder matrix & 12 Functional Requirements |
| **Milestone 2 [20%]** | Enhanced Entity-Relationship Diagram (EERD) with Specialization/Generalization (Disjoint constraints), Data Dictionary, Referential Integrity (3NF/BCNF). | &bull; [EERD_DIAGRAM.md](file:///c:/Users/STUDENT/Desktop/THE%20SUMIT%20BANK/EERD_DIAGRAM.md)<br>&bull; Specialization: `Customers` -> `Individual_Customers` & `Corporate_Customers` `{d}`<br>&bull; Specialization: `Accounts` -> `Savings_Accounts` & `Current_Accounts` `{d}`<br>&bull; Microfinance entities: `Loans` & `Loan_Repayments` |
| **Milestone 3 [20%]** | DDL creation, PK/FK/CHECK/UNIQUE/DEFAULT/Auto-Increment constraints, Realistic sample data population, DML queries & 7 analytical views. | &bull; [sql/02_schema_ddl.sql](file:///c:/Users/STUDENT/Desktop/THE%20SUMIT%20BANK/sql/02_schema_ddl.sql)<br>&bull; [sql/03_sample_data_dml.sql](file:///c:/Users/STUDENT/Desktop/THE%20SUMIT%20BANK/sql/03_sample_data_dml.sql)<br>&bull; [sql/04_views_and_reporting.sql](file:///c:/Users/STUDENT/Desktop/THE%20SUMIT%20BANK/sql/04_views_and_reporting.sql) (`v_sdg8_financial_inclusion_metrics`, `v_customer_portfolio`, `v_branch_financial_summary`, `v_loan_portfolio_and_risk`, `v_suspicious_aml_transactions`) |
| **Milestone 4 [20%]** | Stored procedures with IN/OUT params, multi-step ACID transactions & deadlock-safe locking, automation triggers, RBAC Least Privilege (5 roles), Backup/Restore. | &bull; [sql/05_stored_procedures_and_triggers.sql](file:///c:/Users/STUDENT/Desktop/THE%20SUMIT%20BANK/sql/05_stored_procedures_and_triggers.sql) (`sp_deposit`, `sp_withdraw`, `sp_transfer_funds`, `sp_disburse_microfinance_loan`, `sp_record_loan_repayment`; triggers for balance, AML, KYC)<br>&bull; [sql/06_security_rbac_and_users.sql](file:///c:/Users/STUDENT/Desktop/THE%20SUMIT%20BANK/sql/06_security_rbac_and_users.sql)<br>&bull; [sql/07_backup_and_recovery.sql](file:///c:/Users/STUDENT/Desktop/THE%20SUMIT%20BANK/sql/07_backup_and_recovery.sql), `backup_database.bat` & `restore_database.bat` |
| **Milestone 5 [20%]** | Concise Academic Report (&le; 10 pages), PowerPoint presentation deck, Verification testing suite, Database dump & compressed submission ZIP. | &bull; [THE_SUMIT_BANK_DOCUMENTATION_REPORT.html](file:///c:/Users/STUDENT/Desktop/THE%20SUMIT%20BANK/THE_SUMIT_BANK_DOCUMENTATION_REPORT.html) (Print-ready)<br>&bull; [THE_SUMIT_BANK_PRESENTATION.pptx](file:///c:/Users/STUDENT/Desktop/THE%20SUMIT%20BANK/THE_SUMIT_BANK_PRESENTATION.pptx)<br>&bull; [sql/08_testing_and_verification.sql](file:///c:/Users/STUDENT/Desktop/THE%20SUMIT%20BANK/sql/08_testing_and_verification.sql) (100% pass rate)<br>&bull; [the_sumit_bank_full_dump.sql](file:///c:/Users/STUDENT/Desktop/THE%20SUMIT%20BANK/the_sumit_bank_full_dump.sql)<br>&bull; [SUMIT_BANK_DATABASE_PROJECT_CSC2209.zip](file:///c:/Users/STUDENT/Desktop/THE%20SUMIT%20BANK/SUMIT_BANK_DATABASE_PROJECT_CSC2209.zip) |

---

## 3. Directory Structure

```
c:\Users\STUDENT\Desktop\THE SUMIT BANK\
├── sql/
│   ├── 01_database_setup.sql                  # Database creation & utf8mb4 collation
│   ├── 02_schema_ddl.sql                      # Complete 3NF/BCNF DDL with EERD Specialization
│   ├── 03_sample_data_dml.sql                 # Rich realistic Ugandan banking sample data
│   ├── 04_views_and_reporting.sql             # 7 analytical & UN SDG 8 monitoring views
│   ├── 05_stored_procedures_and_triggers.sql  # ACID stored procedures & automation triggers
│   ├── 06_security_rbac_and_users.sql         # 5 custom roles & least privilege users
│   ├── 07_backup_and_recovery.sql             # Backup policy, RTO/RPO runbook
│   ├── 08_testing_and_verification.sql        # Comprehensive automated test suite
│   └── the_sumit_bank_full_dump.sql           # Complete exported database dump
├── public/
│   ├── login.html                             # Responsive staff login screen
│   ├── dashboard.html                         # Full core banking interactive portal
│   ├── THE_SUMIT_BANK_DOCUMENTATION_REPORT.html # Printable academic report (<= 10 pages)
│   └── THE_SUMIT_BANK_PRESENTATION.html       # Web presentation slide deck
├── routes/
│   ├── auth.js                                # Authentication & session API
│   ├── operations.js                          # Stored procedure execution API
│   └── reports.js                             # Database views and reporting API
├── config/
│   ├── db.js                                  # MySQL2 connection pool
│   └── session.js                             # Express session configuration
├── backups/                                   # Automated timestamped database backups
├── THE_SUMIT_BANK_DOCUMENTATION_REPORT.md     # Academic Documentation Report
├── THE_SUMIT_BANK_DOCUMENTATION_REPORT.html   # Print-ready HTML Report
├── THE_SUMIT_BANK_PRESENTATION.pptx           # PowerPoint Presentation Deck (15 Slides)
├── EERD_DIAGRAM.md                            # Enhanced ER Diagram & Relational Matrix
├── backup_database.bat                        # One-click automated backup script
├── restore_database.bat                       # One-click automated database restore script
├── the_sumit_bank_full_dump.sql               # Root MySQL database dump file
├── server.js                                  # Node.js Express server
├── package.json                               # Dependencies and scripts
└── SUMIT_BANK_DATABASE_PROJECT_CSC2209.zip    # Final Compressed Moodle Submission Package
```
