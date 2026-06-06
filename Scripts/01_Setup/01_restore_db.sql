
-- View the internal logical file names inside the backup
RESTORE FILELISTONLY 
FROM DISK = 'C:\SQLServerBackups\StackOverflowMini.bak';

-- ========================================================================
-- Project: StackOverflow-QueryTuner
-- Script: 01_restore_db.sql
-- Purpose: Restore the StackOverflowMini database to a local environment
-- ========================================================================

USE master;
GO

-- If the database already exists, kick everyone out and drop it to start clean
IF EXISTS (SELECT name FROM sys.databases WHERE name = N'StackOverflowMini')
BEGIN
    ALTER DATABASE StackOverflowMini SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE StackOverflowMini;
END
GO

-- Restore the database and relocate physical files to our custom lab folder
RESTORE DATABASE StackOverflowMini
FROM DISK = 'C:\SQLServerBackups\StackOverflowMini.bak'
WITH REPLACE,
MOVE 'StackOverflowMini' TO 'C:\SQLServerBackups\StackOverflowMini.mdf',
MOVE 'StackOverflowMini_log' TO 'C:\SQLServerBackups\StackOverflowMini_log.ldf';
GO

-- Verify the database is online and check its size
USE StackOverflowMini;
GO
EXEC sp_spaceused;
GO

