@echo off
REM ============================================================================
REM THE SUMIT BANK - AUTOMATED DATABASE RESTORE SCRIPT
REM Course: CSC2209 Database Programming - Uganda Christian University
REM ============================================================================

set MYSQL_EXE="C:\Program Files\MySQL\MySQL Server 26.10\bin\mysql.exe"
set DB_NAME=the_sumit_bank
set DB_USER=root
set DB_PASS=Alfred@123
set DUMP_FILE=the_sumit_bank_full_dump.sql

if not exist "%DUMP_FILE%" (
    echo [ERROR] Dump file '%DUMP_FILE%' not found!
    pause
    exit /b 1
)

echo ============================================================================
echo WARNING: This will restore and overwrite database [%DB_NAME%] from %DUMP_FILE%!
echo ============================================================================

%MYSQL_EXE% -u %DB_USER% -p%DB_PASS% < "%DUMP_FILE%"

if %ERRORLEVEL% EQU 0 (
    echo [SUCCESS] Database [%DB_NAME%] successfully restored!
) else (
    echo [ERROR] Restore operation failed with exit code %ERRORLEVEL%!
)

echo ============================================================================
