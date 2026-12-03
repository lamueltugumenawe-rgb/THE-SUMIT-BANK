# Enhanced Entity-Relationship Diagram (EERD) & Architectural Specification
## THE SUMIT BANK MANAGEMENT SYSTEM
**Course:** CSC2209 Database Programming  
**Institution:** Uganda Christian University (UCU), Faculty of Engineering, Design and Technology  
**Program:** Bachelor of Science in Information Technology (Year 2, Semester 1)  

---

### 1. Conceptual Design & Generalization/Specialization Hierarchies

To reflect real-world banking and microfinance operations under **UN SDG 8 (Decent Work & Economic Growth - Target 8.10)** and **SDG 1 (No Poverty - Target 1.4)**, the database architecture incorporates Enhanced Entity-Relationship (EER) modeling concepts:

1. **Customer Superclass & Subclass Specialization (Disjoint `{d}`, Total Participation):**
   - **Superclass:** `Customers` (holds shared contact, registration, and branch association attributes).
   - **Subclasses:**
     - `Individual_Customers`: Captures personal KYC (National Identification Number `NIN`, Date of Birth, Gender, Occupation, Monthly Income).
     - `Corporate_Customers`: Captures SME, Agricultural Cooperative, and Enterprise KYC (URSB Registration Number, Tax Identification Number `TIN`, Business Sector, Annual Turnover).
   - **Constraint:** Disjoint `{d}` — a customer entity cannot simultaneously be an individual and a registered corporate entity.

2. **Account Superclass & Subclass Specialization (Disjoint `{d}`, Total Participation):**
   - **Superclass:** `Accounts` (holds core depository attributes: Account Number, Balance, Currency, Status, Date Opened).
   - **Subclasses:**
     - `Savings_Accounts`: Captures interest rate percentage, mandatory minimum balance reserve, and daily withdrawal limits.
     - `Current_Accounts`: Captures overdraft limits, monthly maintenance fees, and checkbook issuance status.

3. **Microfinance & SME Lending Facility:**
   - `Loans`: Represents microcredit facilities extended to individual smallholders or corporate cooperatives.
   - `Loan_Repayments`: Represents scheduled or mobile money repayment installments.

---

### 2. Mermaid Enhanced Entity-Relationship Diagram (EERD)

```mermaid
erDiagram
    BRANCHES ||--|{ EMPLOYEES : "employs"
    BRANCHES ||--|{ CUSTOMERS : "registers"
    BRANCHES ||--|{ ACCOUNTS : "domiciles"

    EMPLOYEES ||--o| USERS : "authenticates as"
    EMPLOYEES ||--o{ TRANSACTIONS : "processes"
    EMPLOYEES ||--o{ LOANS : "appraises"
    EMPLOYEES ||--o{ LOAN_REPAYMENTS : "collects"

    CUSTOMERS ||--|| INDIVIDUAL_CUSTOMERS : "specializes into (d)"
    CUSTOMERS ||--|| CORPORATE_CUSTOMERS : "specializes into (d)"
    CUSTOMERS ||--|{ ACCOUNTS : "owns"
    CUSTOMERS ||--o{ LOANS : "borrows"

    ACCOUNTS ||--|| SAVINGS_ACCOUNTS : "specializes into (d)"
    ACCOUNTS ||--|| CURRENT_ACCOUNTS : "specializes into (d)"
    ACCOUNTS ||--o{ TRANSACTIONS : "records ledger in"
    ACCOUNTS ||--o{ TRANSFERS : "source / destination"
    ACCOUNTS ||--o{ LOANS : "receives disbursement"

    LOANS ||--o{ LOAN_REPAYMENTS : "serviced by"

    USERS ||--o{ TRANSFERS : "authorizes"
    USERS ||--o{ AUDIT_LOGS : "generates forensic log"

    BRANCHES {
        int branch_id PK
        string branch_name
        string branch_code UK
        string region
        string location
        string phone
        string email UK
        date established_date
        string branch_status
    }

    EMPLOYEES {
        int employee_id PK
        int branch_id FK
        string first_name
        string last_name
        string gender
        string phone UK
        string email UK
        string position
        decimal salary
        date employment_date
        string employment_status
    }

    USERS {
        int user_id PK
        int employee_id FK,UK
        string username UK
        string password_hash
        string role
        string account_status
        datetime created_at
        datetime last_login
    }

    CUSTOMERS {
        int customer_id PK
        int branch_id FK
        string customer_type
        string phone UK
        string email UK
        string physical_address
        string district
        date registration_date
        string customer_status
    }

    INDIVIDUAL_CUSTOMERS {
        int customer_id PK,FK
        string first_name
        string last_name
        string gender
        date date_of_birth
        string national_id UK
        string occupation
        decimal monthly_income
    }

    CORPORATE_CUSTOMERS {
        int customer_id PK,FK
        string company_name
        string registration_number UK
        string tax_identification_number UK
        string business_sector
        string contact_person_name
        string contact_person_phone
        decimal annual_turnover
    }

    ACCOUNTS {
        int account_id PK
        int customer_id FK
        int branch_id FK
        string account_number UK
        string account_type
        decimal balance
        string currency
        string account_status
        datetime date_opened
    }

    SAVINGS_ACCOUNTS {
        int account_id PK,FK
        decimal interest_rate_percent
        decimal minimum_balance
        decimal daily_withdrawal_limit
    }

    CURRENT_ACCOUNTS {
        int account_id PK,FK
        decimal overdraft_limit
        decimal monthly_maintenance_fee
        boolean has_checkbook
    }

    LOANS {
        int loan_id PK
        string loan_reference UK
        int customer_id FK
        int account_id FK
        int loan_officer_id FK
        string loan_product
        decimal principal_amount
        decimal interest_rate_percent
        int loan_term_months
        decimal total_amount_payable
        decimal amount_repaid
        decimal outstanding_balance
        date disbursement_date
        date due_date
        string loan_status
    }

    LOAN_REPAYMENTS {
        int repayment_id PK
        int loan_id FK
        string repayment_reference UK
        decimal amount_paid
        decimal principal_portion
        decimal interest_portion
        string payment_method
        datetime payment_date
        int received_by FK
        string notes
    }

    TRANSACTIONS {
        int transaction_id PK
        int account_id FK
        int employee_id FK
        string transaction_type
        decimal amount
        decimal balance_after
        datetime transaction_date
        string reference_number UK
        string transaction_status
        string channel
        string description
    }

    TRANSFERS {
        int transfer_id PK
        int source_account_id FK
        int destination_account_id FK
        int initiated_by FK
        decimal amount
        decimal transfer_fee
        datetime transfer_date
        string reference_number UK
        string transfer_status
        string description
    }

    AUDIT_LOGS {
        int audit_id PK
        int user_id FK
        string action_type
        string table_name
        int record_id
        text old_value
        text new_value
        string ip_address
        datetime action_date
    }
```

---

### 3. Structural Multiplicities & Integrity Matrix

| Parent Entity | Child Entity | Relationship Multiplicity | Business Rule & Constraint |
|---|---|---|---|
| `Branches` | `Employees` | 1 to Many (1..N) | An employee must be assigned to exactly one branch. `ON DELETE RESTRICT` protects operational personnel. |
| `Branches` | `Customers` | 1 to Many (1..N) | A customer is registered at their primary home branch. |
| `Branches` | `Accounts` | 1 to Many (1..N) | Depository accounts belong to the opening branch for regional liquidity accounting. |
| `Customers` | `Individual_Customers` | 1 to 1 (0..1) | Disjoint ISA hierarchy. Total customer entity links to either individual or corporate subclass. |
| `Customers` | `Corporate_Customers` | 1 to 1 (0..1) | Disjoint ISA hierarchy. Subclass record deleted if customer root is deleted (`ON DELETE CASCADE`). |
| `Customers` | `Accounts` | 1 to Many (1..N) | A customer may own multiple savings and current accounts. |
| `Customers` | `Loans` | 1 to Many (0..N) | A customer can borrow multiple microcredit facilities over time. |
| `Accounts` | `Transactions` | 1 to Many (0..N) | Immutable financial ledger. Records cannot be purged if account is active (`RESTRICT`). |
| `Accounts` | `Transfers` (Source) | 1 to Many (0..N) | Source account debited atomically. `source_id <> destination_id` enforced. |
| `Accounts` | `Transfers` (Dest) | 1 to Many (0..N) | Destination account credited atomically. |
| `Loans` | `Loan_Repayments` | 1 to Many (0..N) | Multiple installment repayments decrease `outstanding_balance` until closed. |
| `Employees` | `Users` | 1 to 1 (0..1) | Bank staff members are provisioned user authentication credentials with strict RBAC. |
| `Users` | `Audit_Logs` | 1 to Many (0..N) | System and trigger-generated security events capture user ID, table, and old/new values. |
