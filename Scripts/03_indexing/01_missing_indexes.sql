-- ========================================================================
-- Project: StackOverflow-QueryTuner
-- Module: 03_Indexing
-- Script: 01_missing_indexes.sql
-- Anti-Pattern: Triggers a high-cost Key Lookup due to non-covering indexes
-- ========================================================================

USE StackOverflowMini;
GO

-- 1. Create a straightforward index purely on the WHERE clause column
CREATE NONCLUSTERED INDEX IX_Posts_Score
ON dbo.Posts (Score);
GO

-- Clear cache for baseline hardware test
CHECKPOINT;
DBCC DROPCLEANBUFFERS;
GO

SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

-- Target Query: High-scoring posts dashboard
SELECT Id, Title, Score, ViewCount
FROM dbo.Posts
WHERE Score > 100;
GO

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO
