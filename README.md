# DB-Task3
1. DELETE vs TRUNCATE
DELETE
Removes specific rows or all rows.
Does not support WHERE.
Uses less transaction log space in typical cases.
Resets IDENTITY to its seed value.
Cannot truncate a table referenced by a foreign key.

TRUNCATE
Removes all rows from a table.
Supports WHERE clause.	
Logs row deletions.
Does not reset IDENTITY automatically.
Can be used with tables referenced by foreign keys, subject to constraints.
  
-----------------------------------------------------------------------------
2. Transaction Log Backup
A Transaction Log Backup is a type of SQL Server backup that saves the transaction log records generated since the previous log backup.

Its main purposes are:
- Recover a database to a specific point in time (Point-in-Time Recovery).
- Reduce the risk of losing data.
- Keep the transaction log from growing indefinitely through log truncation.
- Support database recovery and disaster recovery strategies.
--------------------------------------------------------------------------
3. What is a Database Job?
A Database Job in SQL Server is a scheduled task that automatically executes one or more operations at a specific time or at regular intervals.

SQL Server Agent is the service responsible for creating, scheduling, and managing these jobs.

Common uses:
- Taking automatic database backups.
- Running SQL scripts periodically.
- Updating or cleaning database records.
- Performing database maintenance.
- Generating reports automatically.
