
-- ========================================================================
-- Project: StackOverflow-QueryTuner
-- Module: 04_Concurrency
-- Script: 03_diagnose_blocking.sql
-- Purpose: Expose active blocking sessions, lock types, and wait requests
-- ========================================================================

USE master;
GO

SELECT 
    blocking.session_id AS Blocker_SPID,
    blocked.session_id AS Blocked_SPID,
    blocked.wait_type AS Wait_Reason,
    blocked.wait_time AS Wait_Duration_MS,
    blocked_text.text AS Blocked_Query_Text
FROM sys.dm_exec_requests AS blocked
INNER JOIN sys.dm_exec_requests AS blocking 
    ON blocked.blocking_session_id = blocking.session_id
CROSS APPLY sys.dm_exec_sql_text(blocked.sql_handle) AS blocked_text;
GO

-- Deep dive into the specific locks currently held in the database
SELECT 
    request_session_id AS Session_ID,
    resource_type AS Lock_Resource,
    request_mode AS Lock_Mode,
    request_status AS Lock_Status
FROM sys.dm_tran_locks
WHERE resource_database_id = DB_ID('StackOverflowMini')
  AND request_session_id IN (SELECT session_id FROM sys.dm_exec_sessions WHERE is_user_process = 1);
GO
