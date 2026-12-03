-- ============================================================================
-- THE SUMIT BANK MANAGEMENT SYSTEM
-- Course: CSC2209 Database Programming
-- Program: Bachelor of Science in Information Technology (Year 2, Semester 1)
-- Institution: Uganda Christian University (UCU)
-- Script: 07_backup_and_recovery.sql
-- Description: Practical Backup and Disaster Recovery Strategy, Policy, and Runbook
-- ============================================================================

/*
================================================================================
1. BACKUP AND DISASTER RECOVERY POLICY
================================================================================
The Sumit Bank operates as a mission-critical financial institution requiring 99.99%
system availability. In accordance with Bank of Uganda (BoU) regulatory guidelines:

A. Recovery Point Objective (RPO): < 5 minutes
   Maximum permissible data loss in the event of hardware or storage failure.
   Achieved through MySQL Binary Log (binlog) continuous archiving.

B. Recovery Time Objective (RTO): < 15 minutes
   Maximum allowable downtime to restore full database services.
   Achieved through daily full logical dumps and rapid restoration pipelines.

================================================================================
2. BACKUP SCHEDULE ARCHITECTURE
================================================================================
1. Full Database Dump:
   - Schedule: Daily at 01:00 AM (Off-peak hours)
   - Scope: Complete schema (DDL), sample & operational data (DML), Stored Procedures,
            Functions, and Triggers.
   - Command:
     mysqldump -u root -p[password] --databases the_sumit_bank \
               --routines --triggers --events --single-transaction \
               --result-file="backup_the_sumit_bank_YYYYMMDD.sql"

2. Incremental / Point-In-Time Recovery:
   - Scope: MySQL Binary Logs enabled in my.ini (log_bin = mysql-bin).
   - Frequency: Real-time transactional log rotation.
   - Recovery Command:
     mysqlbinlog mysql-bin.000001 mysql-bin.000002 | mysql -u root -p the_sumit_bank

3. Offsite / Redundant Storage:
   - Encrypted copies of dumps transferred daily to secondary cloud storage and
     air-gapped immutable backup vaults.

================================================================================
3. PRACTICAL RESTORATION PROCEDURE (DISASTER RECOVERY RUNBOOK)
================================================================================
Step 1: Terminate active client connections to prevent partial writes.
Step 2: Drop corrupt database instance or initialize recovery target:
        mysql -u root -p -e "DROP DATABASE IF EXISTS the_sumit_bank; CREATE DATABASE the_sumit_bank;"
Step 3: Ingest latest full logical dump:
        mysql -u root -p the_sumit_bank < backup_the_sumit_bank_YYYYMMDD.sql
Step 4: Replay incremental transaction logs from point of dump to point of failure:
        mysqlbinlog --start-datetime="2026-11-21 01:00:00" --stop-datetime="2026-11-21 10:30:00" binlog.000012 | mysql -u root -p the_sumit_bank
Step 5: Run verification queries to ensure row counts, checksums, and view integrity match expected state.
================================================================================
*/

USE the_sumit_bank;

-- Verify binary log status on MySQL Server
SHOW VARIABLES LIKE 'log_bin';

-- Audit logging for backup readiness verification
INSERT INTO audit_logs (
    user_id, action_type, table_name, record_id,
    old_value, new_value, ip_address, action_date
) VALUES (
    1, 'BACKUP_POLICY_VERIFIED', 'system', 0,
    NULL, 'Verified Disaster Recovery RTO < 15m, RPO < 5m with automated mysqldump script',
    '127.0.0.1', NOW()
);
