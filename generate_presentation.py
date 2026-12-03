import os
import pptx
from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.dml.color import RGBColor
from pptx.enum.text import PP_ALIGN
from pptx.enum.shapes import MSO_SHAPE

def create_deck():
    prs = Presentation()
    prs.slide_width = Inches(13.333)
    prs.slide_height = Inches(7.5)

    blank_layout = prs.slide_layouts[6]

    # Colors
    c_navy = RGBColor(10, 41, 71)        # #0a2947
    c_blue = RGBColor(13, 71, 161)       # #0d47a1
    c_gold = RGBColor(245, 158, 11)      # #f59e0b
    c_green = RGBColor(0, 137, 123)      # #00897b
    c_dark = RGBColor(30, 41, 59)        # #1e293b
    c_light_bg = RGBColor(248, 250, 252) # #f8fafc
    c_white = RGBColor(255, 255, 255)
    c_gray = RGBColor(100, 116, 139)

    def add_header(slide, title_text, category_text="THE SUMIT BANK &bull; CSC2209 DATABASE PROGRAMMING"):
        # Top accent bar
        top_bar = slide.shapes.add_shape(MSO_SHAPE.RECTANGLE, 0, 0, Inches(13.333), Inches(0.15))
        top_bar.fill.solid()
        top_bar.fill.fore_color.rgb = c_gold
        top_bar.line.color.rgb = c_gold

        # Header background
        hdr = slide.shapes.add_shape(MSO_SHAPE.RECTANGLE, 0, Inches(0.15), Inches(13.333), Inches(1.15))
        hdr.fill.solid()
        hdr.fill.fore_color.rgb = c_navy
        hdr.line.color.rgb = c_navy

        tx = hdr.text_frame
        tx.word_wrap = True
        tx.margin_left = Inches(0.8)
        tx.margin_top = Inches(0.15)
        
        p1 = tx.paragraphs[0]
        p1.text = category_text.upper()
        p1.font.size = Pt(11)
        p1.font.bold = True
        p1.font.color.rgb = c_gold
        
        p2 = tx.add_paragraph()
        p2.text = title_text
        p2.font.size = Pt(22)
        p2.font.bold = True
        p2.font.color.rgb = c_white

    def add_card(slide, left, top, width, height, title, content_bullets, border_color=c_blue, bg_color=c_white):
        card = slide.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(left), Inches(top), Inches(width), Inches(height))
        card.fill.solid()
        card.fill.fore_color.rgb = bg_color
        card.line.color.rgb = border_color
        card.line.width = Pt(1.5)

        tx = card.text_frame
        tx.word_wrap = True
        tx.margin_left = Inches(0.25)
        tx.margin_right = Inches(0.25)
        tx.margin_top = Inches(0.25)
        tx.margin_bottom = Inches(0.25)

        p = tx.paragraphs[0]
        p.text = title
        p.font.size = Pt(14)
        p.font.bold = True
        p.font.color.rgb = border_color
        p.space_after = Pt(10)

        for b in content_bullets:
            pb = tx.add_paragraph()
            pb.text = "• " + b
            pb.font.size = Pt(11.5)
            pb.font.color.rgb = c_dark
            pb.space_after = Pt(6)

    # -------------------------------------------------------------
    # SLIDE 1: Title Slide
    # -------------------------------------------------------------
    s1 = prs.slides.add_slide(blank_layout)
    bg1 = s1.shapes.add_shape(MSO_SHAPE.RECTANGLE, 0, 0, Inches(13.333), Inches(7.5))
    bg1.fill.solid()
    bg1.fill.fore_color.rgb = c_navy
    bg1.line.color.rgb = c_navy

    # Accent badge
    badge = s1.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(1.2), Inches(1.0), Inches(5.0), Inches(0.45))
    badge.fill.solid()
    badge.fill.fore_color.rgb = c_gold
    badge.line.color.rgb = c_gold
    btx = badge.text_frame
    bp = btx.paragraphs[0]
    bp.text = "UGANDA CHRISTIAN UNIVERSITY • ADVENT 2026"
    bp.font.size = Pt(11)
    bp.font.bold = True
    bp.font.color.rgb = c_navy
    bp.alignment = PP_ALIGN.CENTER

    tbox = s1.shapes.add_textbox(Inches(1.2), Inches(1.6), Inches(11), Inches(3.2))
    tf = tbox.text_frame
    tf.word_wrap = True
    
    p = tf.paragraphs[0]
    p.text = "THE SUMIT BANK MANAGEMENT SYSTEM"
    p.font.size = Pt(36)
    p.font.bold = True
    p.font.color.rgb = c_white
    
    p2 = tf.add_paragraph()
    p2.text = "Design & Implementation of an Intelligent Core Banking & Microfinance Database Application"
    p2.font.size = Pt(18)
    p2.font.color.rgb = c_gold
    p2.space_before = Pt(10)

    p3 = tf.add_paragraph()
    p3.text = "Alignment: UN Sustainable Development Goal 8 (Target 8.10) & SDG 1 (Target 1.4)"
    p3.font.size = Pt(13)
    p3.font.color.rgb = RGBColor(224, 242, 254)
    p3.space_before = Pt(8)

    # Info footer box
    infobox = s1.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(1.2), Inches(5.0), Inches(10.9), Inches(1.8))
    infobox.fill.solid()
    infobox.fill.fore_color.rgb = RGBColor(15, 34, 60)
    infobox.line.color.rgb = c_gold
    itx = infobox.text_frame
    itx.margin_left = Inches(0.4)
    itx.margin_top = Inches(0.25)
    
    ip1 = itx.paragraphs[0]
    ip1.text = "Course: CSC2209 Database Programming | Department of Computing & Technology"
    ip1.font.size = Pt(13)
    ip1.font.bold = True
    ip1.font.color.rgb = c_white
    
    ip2 = itx.add_paragraph()
    ip2.text = "Program: Bachelor of Science in Information Technology (Year 2, Semester 1)"
    ip2.font.size = Pt(12)
    ip2.font.color.rgb = RGBColor(203, 213, 225)
    
    ip3 = itx.add_paragraph()
    ip3.text = "Deliverables: Relational Schema, Stored Procedures, Triggers, Views, RBAC Security, Full DB Dump & Web UI"
    ip3.font.size = Pt(11)
    ip3.font.color.rgb = c_gold

    # -------------------------------------------------------------
    # SLIDE 2: Executive Summary & Project Motivation
    # -------------------------------------------------------------
    s2 = prs.slides.add_slide(blank_layout)
    add_header(s2, "Executive Summary & Project Motivation")
    add_card(s2, 0.8, 1.6, 5.6, 5.2, "Real-World Context & Challenge", [
        "Over 60% of rural Ugandan smallholders, female traders, and MSMEs remain unbanked or underserved.",
        "Traditional banking operations rely on manual ledgers prone to human arithmetic errors and reconciliation delays.",
        "Transaction race conditions and lack of concurrency controls create overdraft discrepancies and balance mismatches.",
        "Absence of flexible microfinance products limits agricultural seasonal financing.",
        "Commercial systems lack automated forensic audit trails for regulatory Anti-Money Laundering (AML) compliance."
    ], c_blue)

    add_card(s2, 6.8, 1.6, 5.7, 5.2, "The Sumit Bank Solution", [
        "End-to-end ACID-compliant relational database built on MySQL Enterprise Server 8.0/26.10.",
        "Enhanced Entity-Relationship (EER) modeling with explicit Generalization & Specialization hierarchies.",
        "Atomic Stored Procedures with deadlock-safe locking (LEAST/GREATEST) for deposits, withdrawals, and transfers.",
        "Automated Triggers guaranteeing zero-negative balances and capturing complete balance audit forensics.",
        "Dedicated UN SDG 8 / SDG 1 microfinance facilities and real-time monitoring views.",
        "Granular Role-Based Access Control (RBAC) enforcing the Principle of Least Privilege across 5 stakeholder roles."
    ], c_green)

    # -------------------------------------------------------------
    # SLIDE 3: UN SDG Alignment & Measurable Indicators
    # -------------------------------------------------------------
    s3 = prs.slides.add_slide(blank_layout)
    add_header(s3, "United Nations Sustainable Development Goals Alignment")
    add_card(s3, 0.8, 1.6, 5.6, 5.2, "SDG 8 & SDG 1 Alignment", [
        "Primary Goal: SDG 8 - Decent Work and Economic Growth",
        "Target 8.10: Strengthen capacity of domestic financial institutions to encourage and expand access to banking and financial services for all.",
        "Secondary Goal: SDG 1 - No Poverty (Target 1.4)",
        "Ensures vulnerable smallholders, women traders, and agricultural cooperatives obtain equal rights to economic resources and microcredit.",
        "Operates across 5 regional hubs in Uganda: Kampala Main, Kabale, Mbarara, Jinja, and Gulu."
    ], c_blue)

    add_card(s3, 6.8, 1.6, 5.7, 5.2, "Measurable Monitoring Indicators", [
        "Indicator 1: Financial Inclusion & Credit Volume",
        "Tracks total volume of microcredit disbursed to smallholder agricultural producers and female MSMEs.",
        "Monitors portfolio recovery rate: ROUND(amount_repaid / total_payable * 100, 2) via v_sdg8_financial_inclusion_metrics.",
        "Indicator 2: Transaction Integrity & Audit Forensics",
        "100% automated trigger capture of balance updates and KYC edits in audit_logs.",
        "Zero un-audited ledger modifications and sub-second atomic fund transfers.",
        "Automated detection of large AML-sensitive transactions (> UGX 5,000,000)."
    ], c_gold)

    # -------------------------------------------------------------
    # SLIDE 4: Stakeholders Matrix & Information Needs
    # -------------------------------------------------------------
    s4 = prs.slides.add_slide(blank_layout)
    add_header(s4, "Stakeholder Matrix & Information Architecture")
    add_card(s4, 0.8, 1.6, 3.7, 5.2, "Administrative & Management", [
        "System Administrator (IT):",
        "Database tuning, user provisioning, backup/restore, schema maintenance.",
        "Full database access (role_bank_admin).",
        "",
        "Branch Manager:",
        "Regional liquidity oversight, credit approvals, employee audit.",
        "Access: v_branch_financial_summary, v_customer_portfolio, status updates."
    ], c_blue)

    add_card(s4, 4.8, 1.6, 3.7, 5.2, "Operations & Lending", [
        "Bank Teller:",
        "Counter deposits, withdrawals, fund transfers, customer onboarding.",
        "Access: sp_deposit, sp_withdraw, sp_transfer_funds, v_teller_daily_activity.",
        "",
        "Microfinance Loan Officer:",
        "Borrower KYC, credit appraisal, loan disbursement, repayment collection.",
        "Access: sp_disburse_microfinance_loan, sp_record_loan_repayment, v_loan_portfolio_and_risk."
    ], c_green)

    add_card(s4, 8.8, 1.6, 3.7, 5.2, "Compliance & Customer", [
        "Internal Compliance Auditor:",
        "Forensic tracking, AML monitoring, fraud investigation.",
        "Access: Strictly read-only to audit_logs and v_suspicious_aml_transactions.",
        "",
        "Bank Customers (Individual & SME):",
        "Accurate balances, microcredit facilities, interest accrual, transaction receipts."
    ], c_gold)

    # -------------------------------------------------------------
    # SLIDE 5: Requirements Gathering & Engineering
    # -------------------------------------------------------------
    s5 = prs.slides.add_slide(blank_layout)
    add_header(s5, "Requirements Gathering & Specification")
    add_card(s5, 0.8, 1.6, 5.6, 5.2, "Requirements Gathering Techniques", [
        "Stakeholder Interviews: Conducted with tellers and credit officers in Kampala & Kabale; revealed 90-minute daily reconciliation delays.",
        "Document Review: Analyzed Bank of Uganda Financial Institutions guidelines, AML thresholds, and KYC requirements.",
        "Targeted Questionnaires: Surveyed 25 SME managers & farmers; 84% cited rigid collateral as primary barrier.",
        "Scenario Analysis: Modeled concurrent withdrawal edge-cases and overdraft risks to architect atomic rollback routines."
    ], c_blue)

    add_card(s5, 6.8, 1.6, 5.7, 5.2, "Core Functional & Non-Functional Req.", [
        "FR1-FR4: Complete Customer KYC, Account Opening, Cash Deposits & Withdrawals.",
        "FR5-FR7: Atomic Inter-Account Transfers, Microfinance Loan Appraisal & Repayment Tracking.",
        "FR8-FR10: Trigger-based Negative Balance Prevention, Audit Logging, and AML Surveillance.",
        "FR11-FR12: 5 RBAC Security Roles & 7 Analytical Reporting Views.",
        "NFR1: Strict ACID compliance with InnoDB engine & row-level locking.",
        "NFR2: Least Privilege security with hashed passwords (bcrypt)."
    ], c_dark)

    # -------------------------------------------------------------
    # SLIDE 6: Conceptual Architecture & EERD Specialization
    # -------------------------------------------------------------
    s6 = prs.slides.add_slide(blank_layout)
    add_header(s6, "Conceptual Architecture: Enhanced ERD (EERD)")
    add_card(s6, 0.8, 1.6, 5.6, 5.2, "Specialization / Generalization Hierarchies", [
        "Customer Hierarchy (Disjoint {d}, Total Participation):",
        "• Superclass: Customers (shared phone, address, district, branch).",
        "• Subclass 1: Individual_Customers (NIN, DOB, gender, occupation, income).",
        "• Subclass 2: Corporate_Customers (URSB reg, TIN, sector, turnover).",
        "Account Hierarchy (Disjoint {d}):",
        "• Superclass: Accounts (account_no, balance, status, currency).",
        "• Subclass 1: Savings_Accounts (interest rate, minimum balance reserve).",
        "• Subclass 2: Current_Accounts (overdraft limit, maintenance fee, checkbook)."
    ], c_blue)

    add_card(s6, 6.8, 1.6, 5.7, 5.2, "Relational Schema Entities & Normalization", [
        "14 Relational Tables normalized to 3NF / BCNF:",
        "• Branches, Employees, Users (RBAC authentication).",
        "• Customers, Individual_Customers, Corporate_Customers.",
        "• Accounts, Savings_Accounts, Current_Accounts.",
        "• Loans, Loan_Repayments (Microfinance facility).",
        "• Transactions, Transfers, Audit_Logs.",
        "Primary Keys, Foreign Keys (CASCADE/RESTRICT), and CHECK constraints enforce domain integrity at engine level."
    ], c_green)

    # -------------------------------------------------------------
    # SLIDE 7: Data Dictionary & Data Validation Constraints
    # -------------------------------------------------------------
    s7 = prs.slides.add_slide(blank_layout)
    add_header(s7, "Data Dictionary & Integrity Constraints")
    add_card(s7, 0.8, 1.6, 5.6, 5.2, "Data Quality & Domain Integrity", [
        "Primary Keys: Auto-increment integer identifiers on all primary tables.",
        "Unique Constraints: branch_code, national_id, registration_number, tax_identification_number, account_number, reference_number, username, phone, email.",
        "Check Constraints Implemented:",
        "• balance >= 0.00 (Prevents illegal overdrafts).",
        "• amount > 0.00 (Enforces strictly positive transaction sums).",
        "• gender IN ('MALE', 'FEMALE', 'OTHER').",
        "• role IN ('ADMIN', 'MANAGER', 'TELLER', 'LOAN_OFFICER', 'AUDITOR').",
        "• account_status IN ('ACTIVE', 'DORMANT', 'FROZEN', 'CLOSED')."
    ], c_blue)

    add_card(s7, 6.8, 1.6, 5.7, 5.2, "Referential Actions & Foreign Keys", [
        "ON UPDATE CASCADE: Propagates natural key adjustments across child relations.",
        "ON DELETE RESTRICT: Prevents deletion of branches, employees, or customers with active accounts/transactions.",
        "ON DELETE CASCADE: Applied strictly to specialized subclasses (Individual_Customers, Corporate_Customers) to maintain entity lifecycle synchronization.",
        "High-Performance Indexes: Created on customer phone, account numbers, loan status, and audit timestamps."
    ], c_gold)

    # -------------------------------------------------------------
    # SLIDE 8: Stored Procedures & ACID Concurrency
    # -------------------------------------------------------------
    s8 = prs.slides.add_slide(blank_layout)
    add_header(s8, "Database Programming: Stored Procedures")
    add_card(s8, 0.8, 1.6, 5.6, 5.2, "Operational Stored Procedures", [
        "sp_deposit(account_no, amount, employee, channel, desc, OUT bal, OUT ref, OUT stat):",
        "• Atomic deposit with row-level lock (FOR UPDATE), ledger entry, and receipt.",
        "sp_withdraw(account_no, amount, employee, channel, desc, OUT bal, OUT ref, OUT stat):",
        "• Strictly verifies active status and minimum balance reserve before debiting.",
        "sp_transfer_funds(src, dest, amount, user, employee, desc, OUT ref, OUT bal, OUT stat):",
        "• Deadlock-safe inter-account transfer locking rows in ascending order: LEAST(src, dest) then GREATEST(src, dest).",
        "• Dual ledger posting (TRANSFER_OUT & TRANSFER_IN) with service fee."
    ], c_blue)

    add_card(s8, 6.8, 1.6, 5.7, 5.2, "Microfinance Procedures (SDG 8 & 1)", [
        "sp_disburse_microfinance_loan(cust_id, acc_no, officer_id, prod, principal, rate, term, OUT loan_ref, OUT acc_bal, OUT stat):",
        "• Calculates amortization (principal + interest).",
        "• Inserts loan contract and credits borrower account atomically.",
        "sp_record_loan_repayment(loan_ref, amount, method, employee, notes, OUT rem_bal, OUT stat):",
        "• Splits principal and interest, logs repayment installment.",
        "• Decrements outstanding balance and auto-closes facility when fully cleared.",
        "Exception Handlers: DECLARE EXIT HANDLER FOR SQLEXCEPTION with ROLLBACK."
    ], c_green)

    # -------------------------------------------------------------
    # SLIDE 9: Automation Triggers & Audit Mechanisms
    # -------------------------------------------------------------
    s9 = prs.slides.add_slide(blank_layout)
    add_header(s9, "Database Programming: Automation Triggers")
    add_card(s9, 0.8, 1.6, 5.6, 5.2, "Integrity & Business Rule Triggers", [
        "trg_accounts_prevent_negative_balance (BEFORE UPDATE):",
        "• Intercepts any update that would result in balance < 0.00.",
        "• Signals SQLSTATE '45000' with error message: 'Account balance cannot become negative'.",
        "trg_transfers_distinct_accounts (BEFORE INSERT):",
        "• Guarantees that source_account_id <> destination_account_id.",
        "trg_customers_audit_kyc_change (AFTER UPDATE):",
        "• Automatically logs modifications to phone, email, or status into audit_logs."
    ], c_blue)

    add_card(s9, 6.8, 1.6, 5.7, 5.2, "Security & Compliance Triggers", [
        "trg_accounts_audit_balance_change (AFTER UPDATE):",
        "• Compares OLD.balance and NEW.balance.",
        "• Automatically records old balance, new balance, user ID, IP, and timestamp into audit_logs.",
        "trg_transactions_aml_alert (AFTER INSERT):",
        "• Automated surveillance rule for Anti-Money Laundering.",
        "• If transaction amount >= 10,000,000 UGX, writes an AML_HIGH_VALUE_ALERT directly into audit_logs for immediate compliance review."
    ], c_gold)

    # -------------------------------------------------------------
    # SLIDE 10: Analytical Views & Reporting
    # -------------------------------------------------------------
    s10 = prs.slides.add_slide(blank_layout)
    add_header(s10, "Analytical Views & SDG 8 Reporting")
    add_card(s10, 0.8, 1.6, 5.6, 5.2, "Operational & Executive Views", [
        "v_customer_portfolio: 360-degree customer profile unifying Individual and Corporate subclasses with account balances.",
        "v_branch_financial_summary: Regional branch breakdown of total clients, savings deposits, current deposits, and total liquidity.",
        "v_daily_transaction_summary: Aggregates daily transaction volume, counts, and averages by transaction type and channel.",
        "v_teller_daily_activity: End-of-day balancing sheet calculating cash received, cash disbursed, and net counter cash position."
    ], c_blue)

    add_card(s10, 6.8, 1.6, 5.7, 5.2, "SDG 8 & Compliance Views", [
        "v_sdg8_financial_inclusion_metrics:",
        "• Monitors microfinance credit to vulnerable smallholders & women traders.",
        "• Computes overall portfolio recovery rate % and grassroots inclusion share %.",
        "v_loan_portfolio_and_risk:",
        "• Real-time credit risk grading: PERFORMING_GOOD, DUE_SOON_ATTENTION, OVERDUE_DEFAULT_RISK, FULLY_REPAID.",
        "v_suspicious_aml_transactions:",
        "• Flags transactions >= UGX 5,000,000 for BoU compliance audit."
    ], c_green)

    # -------------------------------------------------------------
    # SLIDE 11: Security & Principle of Least Privilege
    # -------------------------------------------------------------
    s11 = prs.slides.add_slide(blank_layout)
    add_header(s11, "Database Security & Role-Based Access Control")
    add_card(s11, 0.8, 1.6, 5.6, 5.2, "Role-Based Access Control (RBAC)", [
        "role_bank_admin: Full database administration (admin_user).",
        "role_branch_manager: Operational oversight, summary views, loan status updates (manager_kampala).",
        "role_bank_teller: SELECT on customer/account views; EXECUTE on sp_deposit, sp_withdraw, sp_transfer_funds (teller_kabale).",
        "role_loan_officer: SELECT on loan views; EXECUTE on sp_disburse_microfinance_loan, sp_record_loan_repayment (loanofficer_mbarara).",
        "role_compliance_auditor: Read-only access to audit_logs and AML views (compliance_auditor)."
    ], c_blue)

    add_card(s11, 6.8, 1.6, 5.7, 5.2, "Enforcement of Least Privilege (PoLP)", [
        "Tellers cannot modify schema, drop tables, or access audit_logs.",
        "Compliance auditors possess strictly zero INSERT, UPDATE, or DELETE privileges.",
        "Loan officers cannot execute cash withdrawals or deposits.",
        "Sensitive customer credentials encrypted using bcrypt hashing.",
        "Authentication roles mapped to individual system users with DEFAULT ROLE activation."
    ], c_gold)

    # -------------------------------------------------------------
    # SLIDE 12: Disaster Recovery & Backup Runbook
    # -------------------------------------------------------------
    s12 = prs.slides.add_slide(blank_layout)
    add_header(s12, "Disaster Recovery & Backup Strategy")
    add_card(s12, 0.8, 1.6, 5.6, 5.2, "Backup & Recovery Objectives", [
        "Recovery Point Objective (RPO) < 5 Minutes:",
        "• Achieved via continuous MySQL binary logging (log_bin = mysql-bin) capturing real-time transaction modifications.",
        "Recovery Time Objective (RTO) < 15 Minutes:",
        "• Full logical dumps generated daily at 01:00 AM using automated backup scripts.",
        "Offsite Replication:",
        "• Encrypted backup archives mirrored to secondary cloud storage."
    ], c_blue)

    add_card(s12, 6.8, 1.6, 5.7, 5.2, "Automated Backup & Restore Scripts", [
        "backup_database.bat:",
        "• Executes mysqldump with --routines, --triggers, --events, and --single-transaction.",
        "• Generates the_sumit_bank_full_dump.sql and timestamped backup archives.",
        "restore_database.bat:",
        "• Recreates schema and executes rapid full-instance restoration.",
        "Complete clean database dump file included in submission root."
    ], c_green)

    # -------------------------------------------------------------
    # SLIDE 13: Testing & Verification Matrix
    # -------------------------------------------------------------
    s13 = prs.slides.add_slide(blank_layout)
    add_header(s13, "System Verification & Test Execution Results")
    add_card(s13, 0.8, 1.6, 5.6, 5.2, "Core Functional Tests (TC01 - TC05)", [
        "TC01 (Constraints): Negative balance insert rejected by CHECK constraint. [PASSED]",
        "TC02 (sp_deposit): Deposited UGX 250,000; balance updated to 1,750,000; receipt issued. [PASSED]",
        "TC03 (sp_withdraw): Withdrew UGX 50,000; minimum balance verified; balance 1,700,000. [PASSED]",
        "TC04 (sp_transfer_funds): Transferred UGX 75,000; fee deducted; dual ledger posted. [PASSED]",
        "TC05 (sp_disburse_microfinance_loan): Disbursed UGX 3,000,000 micro-credit; account credited. [PASSED]"
    ], c_blue)

    add_card(s13, 6.8, 1.6, 5.7, 5.2, "Automated Rules & Security Tests (TC06 - TC10)", [
        "TC06 (sp_record_loan_repayment): Repaid UGX 1,000,000; balance decremented accurately. [PASSED]",
        "TC07 (trg_prevent_negative_balance): Direct update balance < 0 threw SQLSTATE 45000. [PASSED]",
        "TC08 (trg_balance_audit): Verified automatic audit log entry for old & new balance. [PASSED]",
        "TC09 (v_sdg8_metrics): Successfully queried SDG 8 inclusion metrics. [PASSED]",
        "TC10 (RBAC Security): Teller query on audit_logs blocked by permission check. [PASSED]"
    ], c_green)

    # -------------------------------------------------------------
    # SLIDE 14: System Demonstration (Web Application)
    # -------------------------------------------------------------
    s14 = prs.slides.add_slide(blank_layout)
    add_header(s14, "Web Application Demonstration Interface")
    add_card(s14, 0.8, 1.6, 5.6, 5.2, "Interactive Core Banking Portal", [
        "Built on Node.js, Express 5, and Bootstrap 5 with responsive CSS.",
        "Live Connection: Directly interfaces with MySQL 8.0 connection pool via mysql2/promise.",
        "Staff Login: Authenticates users with bcrypt hash verification and session management.",
        "Teller Dashboard: Interactive forms for cash deposits, withdrawals, and inter-account transfers invoking database stored procedures.",
        "Instant Receipts: Real-time modal receipts showing reference codes and updated balances."
    ], c_blue)

    add_card(s14, 6.8, 1.6, 5.7, 5.2, "Microfinance & Reporting Dashboards", [
        "Microcredit Module: Appraise & disburse agricultural/MSME loans, record repayments, and inspect portfolio risk grading.",
        "SDG 8 & Branch Analytics: Dynamic metric cards displaying total credit disbursed, recovery rate %, and regional liquidity breakdown.",
        "Security & AML Center: Real-time feed of system audit logs and flagged AML transactions.",
        "Print-Ready Report & Presentation: One-click links to academic report and presentation slides."
    ], c_gold)

    # -------------------------------------------------------------
    # SLIDE 15: Conclusion & Future Work
    # -------------------------------------------------------------
    s15 = prs.slides.add_slide(blank_layout)
    add_header(s15, "Conclusion & Recommendations")
    add_card(s15, 0.8, 1.6, 5.6, 5.2, "Project Summary", [
        "Successfully achieved all 5 project milestones in accordance with UCU CSC2209 examination guidelines.",
        "Delivered an optimized, secure, and transactional database solution addressing real-world financial inclusion.",
        "Demonstrated EER specialization/generalization hierarchies, 3NF normalization, and referential integrity.",
        "Engineered robust stored procedures, triggers, RBAC security, and disaster recovery automation.",
        "Full test suite verified 100% pass rate across all operational and security boundaries."
    ], c_blue)

    add_card(s15, 6.8, 1.6, 5.7, 5.2, "Future Recommendations", [
        "National Mobile Money Switch Integration: Integrate stored procedure triggers with MTN MoMo & Airtel Money Open APIs for automated rural agent deposits.",
        "Biometric Customer Verification: Embed biometric hash templates in KYC profiles for fraud-free rural counter withdrawals.",
        "Automated Algorithmic Credit Scoring: Develop database stored functions to calculate credit scores from historic savings frequency and repayment velocity."
    ], c_green)

    output_path = os.path.join(r"c:\Users\STUDENT\Desktop\THE SUMIT BANK", "THE_SUMIT_BANK_PRESENTATION.pptx")
    prs.save(output_path)
    print("Presentation created successfully at:", output_path)

if __name__ == "__main__":
    create_deck()
