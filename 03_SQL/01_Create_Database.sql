-- ============================================================
-- Global Superstore Sales & Profitability Analysis
-- 01_Create_Database.sql
-- Purpose: Create the analytical database
-- ============================================================

DROP DATABASE IF EXISTS global_superstore;
CREATE DATABASE global_superstore
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE global_superstore;

-- Verify
SELECT 'Database global_superstore created successfully' AS status;
