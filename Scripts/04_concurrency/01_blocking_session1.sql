
-- ========================================================================
-- Project: StackOverflow-QueryTuner
-- Module: 04_Concurrency
-- Script: 01_blocking_session1.sql
-- Role: Session 1 (The Active Writer - Simulating an uncommitted transaction)
-- ========================================================================

USE StackOverflowMini;
GO

-- Start a explicit transaction but do NOT commit it yet.
-- This holds an Exclusive (X) lock on the row.
BEGIN TRANSACTION;

UPDATE dbo.Users
SET Reputation = Reputation + 10
WHERE Id = 1; -- Updating user "Jeff Atwood"

-- Leave this transaction wide open to simulate a slow application or hanging process
PRINT 'Transaction is open and holding an Exclusive Lock. Switch to Session 2 now.';

-- Run this in Session 1 to release the lock safely
ROLLBACK TRANSACTION;
