-- ========================================================================
-- Project: StackOverflow-QueryTuner
-- Module: 02_SARGability
-- Script: 02_sargable_fix.sql
-- Fix: Rewriting predicate to raw ranges (SARGable) + Index Tuning
-- ========================================================================

USE StackOverflowMini;
GO

-- Clear cache for a clean hardware comparison
CHECKPOINT;
DBCC DROPCLEANBUFFERS;
GO

SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

-- PHASE 1: The SARGable Rewrite
-- Even without a non-clustered index yet, this allows SQL Server to evaluate bounds efficiently.
SELECT Id, DisplayName, CreationDate, Reputation
FROM dbo.Users
WHERE CreationDate >= '2009-01-01 00:00:00.000'
  AND CreationDate < '2010-01-01 00:00:00.000';
GO

-- ------------------------------------------------------------------------
-- PHASE 2: Deploying the Perfect Supporting Index
-- Now that the query is SARGable, an index on CreationDate can actually be sought.
-- We will INCLUDE the other columns to make it a "Covering Index" so it doesn't do Key Lookups.
-- ------------------------------------------------------------------------
CREATE NONCLUSTERED INDEX IX_Users_CreationDate_Covering
ON dbo.Users (CreationDate)
INCLUDE (DisplayName, Reputation);
GO

-- Clear cache again to test the new index with a cold start
CHECKPOINT;
DBCC DROPCLEANBUFFERS;
GO

-- Run the optimized query again with our new index active
SELECT Id, DisplayName, CreationDate, Reputation
FROM dbo.Users
WHERE CreationDate >= '2009-01-01 00:00:00.000'
  AND CreationDate < '2010-01-01 00:00:00.000';
GO

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO
