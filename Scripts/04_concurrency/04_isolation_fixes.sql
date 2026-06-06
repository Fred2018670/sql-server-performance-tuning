
-- ========================================================================
-- Project: StackOverflow-QueryTuner
-- Module: 04_Concurrency
-- Script: 04_isolation_fixes.sql
-- Fix: Enabling Read Committed Snapshot Isolation (RCSI) database-wide
-- ========================================================================

USE master;
GO

-- 1. Switch database to RCSI mode, terminating existing connections gracefully
ALTER DATABASE StackOverflowMini 
SET READ_COMMITTED_SNAPSHOT ON 
WITH ROLLBACK IMMEDIATE;
GO

-- 2. Verify the configuration change took effect
SELECT name, snapshot_isolation_state_desc, is_read_committed_snapshot_on
FROM sys.databases
WHERE name = 'StackOverflowMini';
GO
