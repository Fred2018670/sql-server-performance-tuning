
-- ========================================================================
-- Project: StackOverflow-QueryTuner
-- Module: 03_Indexing
-- Script: 02_covering_indexes.sql
-- Fix: Deploying a Covering Index via the INCLUDE clause
-- ========================================================================

USE StackOverflowMini;
GO

-- 1. Create the optimal covering index
-- Score remains the key column for sorting, while Title and ViewCount are payload columns
CREATE NONCLUSTERED INDEX IX_Posts_Score_Covering
ON dbo.Posts (Score)
INCLUDE (Title, ViewCount);
GO

-- Clear cache for a true cold-start test
CHECKPOINT;
DBCC DROPCLEANBUFFERS;
GO

SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

-- Target Query: Run the dashboard query again to leverage our covering index
SELECT Id, Title, Score, ViewCount
FROM dbo.Posts
WHERE Score > 100;
GO

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO

USE StackOverflowMini;
GO

-- Drop the old, non-covering index
DROP INDEX IX_Posts_Score ON dbo.Posts;
GO

