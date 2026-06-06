
-- ========================================================================
-- Project: StackOverflow-QueryTuner
-- Module: 04_Concurrency
-- Script: 02_blocking_session2.sql
-- Role: Session 2 (The Blocked Reader - Simulating a real-time dashboard)
-- ========================================================================

USE StackOverflowMini;
GO

-- Try to read the profile details for the exact user being modified
SELECT Id, DisplayName, Reputation
FROM dbo.Users
WHERE Id = 1;
GO
