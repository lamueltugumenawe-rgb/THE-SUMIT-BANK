@echo off
REM ============================================================================
REM THE SUMIT BANK - AUTOMATED DATABASE BACKUP SCRIPT
REM Course: CSC2209 Database Programming - Uganda Christian University
REM ============================================================================

set MYSQL_PATH="C:\Program Files\MySQL\MySQL Server 26.10\bin\mysqldump.exe"
set DB_NAME=the_sumit_bank
set DB_USER=root
set DB_PASS=Alfred@123
set BACKUP_DIR=.\backups
set DUMP_FILE=the_sumit_bank_full_dump.sql

if not exist "%BACKUP_DIR%" mkdir "%BACKUP_DIR%"

for /f "tokens=2-4 delims=/ " %%a in ('date /t') do (set mydate=%%c-%%a-%%b)
for /f "tokens=1-2 delims=/:" %%a in ('time /t') do (set mytime=%%a%%b)
set TIMESTAMPED_FILE=%BACKUP_DIR%\the_sumit_bank_backup_%mydate%_%mytime%.sql

echo ============================================================================
echo Starting Full Database Backup for [%DB_NAME%]...
echo ============================================================================

%MYSQL_PATH% -u %DB_USER% -p%DB_PASS% --databases %DB_NAME% --routines --triggers --events --single-transaction --result-file="%DUMP_FILE%"

if %ERRORLEVEL% EQU 0 (
    copy "%DUMP_FILE%" "%TIMESTAMPED_FILE%" >nul
    echo [SUCCESS] Full Backup generated successfully:
    echo  - Latest Root Dump: %DUMP_FILE%
    echo  - Timestamped Copy: %TIMESTAMPED_FILE%
) else (
    echo [ERROR] Backup failed with exit code %ERRORLEVEL%!
)

echo ============================================================================
