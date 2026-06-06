-- ========================================================================
-- Project: StackOverflow-QueryTuner
-- Module: 02_SARGability
-- Script: 01_non_sargable_query.sql
-- Anti-Pattern: Using functions on columns in the WHERE clause
-- ========================================================================

USE StackOverflowMini;
GO

-- Clear the buffer pool (cache) so we get a true cold-start hardware test
-- DO NOT RUN THIS IN PRODUCTION! Only for local benchmarking.
CHECKPOINT;
DBCC DROPCLEANBUFFERS;
GO

-- Enable performance metrics tracking
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

-- Target Query: Find users who created accounts in 2009
SELECT Id, DisplayName, CreationDate, Reputation
FROM dbo.Users
WHERE YEAR(CreationDate) = 2009; -- <--- THE ANTI-PATTERN
GO

-- Turn metrics off
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO
