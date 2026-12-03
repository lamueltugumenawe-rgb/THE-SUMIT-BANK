-- ============================================================================
-- THE SUMIT BANK MANAGEMENT SYSTEM
-- Course: CSC2209 Database Programming
-- Program: Bachelor of Science in Information Technology (Year 2, Semester 1)
-- Institution: Uganda Christian University (UCU)
-- Script: 01_database_setup.sql
-- Description: Database creation with appropriate character set & collation
-- ============================================================================

DROP DATABASE IF EXISTS the_sumit_bank;

CREATE DATABASE the_sumit_bank
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE the_sumit_bank;

-- Verify database creation
SELECT 
    DATABASE() AS current_database,
    @@character_set_database AS default_charset,
    @@collation_database AS default_collation;
