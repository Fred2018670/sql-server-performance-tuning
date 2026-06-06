
-- ========================================================================
-- Project: StackOverflow-QueryTuner
-- Script: 02_create_baselines.sql
-- Purpose: Discover schema baseline and check existing indexes
-- ========================================================================

USE StackOverflowMini;
GO

-- 1. Check row counts for our core tables to confirm volume
SELECT 
    t.name AS TableName, 
    p.rows AS RowCounts
FROM sys.tables t
INNER JOIN sys.partitions p ON t.object_id = p.object_id
WHERE p.index_id IN (0, 1) -- 0 = Heap, 1 = Clustered Index
ORDER BY p.rows DESC;
GO

-- 2. Check existing indexes across the database
SELECT 
    OBJECT_NAME(i.object_id) AS TableName,
    i.name AS IndexName,
    i.type_desc AS IndexType
FROM sys.indexes i
INNER JOIN sys.tables t ON i.object_id = t.object_id
WHERE i.is_hypothetical = 0
ORDER BY TableName, IndexType;
GO

