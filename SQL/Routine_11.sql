/* Use an appropriate system view to display active user sessions. Include session ID, login name, database 
context where available, and connection time.*/

/*
=========================================================
Routine 11: Display Active User Sessions Using sp_who2

Purpose:
Display SQL Server user sessions using the built-in
sp_who2 system stored procedure.

Database Context:
Requires an existing SQL Server connection.

Dependencies:
None. Uses the built-in sp_who2 stored procedure.

Important Assumptions:
- User sessions are identified by SPID values greater
  than 50.
- System processes are excluded from the results.
- The results represent connected user sessions,
  including sessions that may currently be sleeping.

Expected Results:
- Displays session ID (SPID).
- Displays login name.
- Displays session status.
- Displays database context.
- Displays connection and resource information.
- Excludes SQL Server system processes.

Cleanup Instructions:
None. This routine only retrieves session information
and does not modify database records.

Execution:
Execute the procedure in SQL Server Management Studio.
Review the returned session information.

=========================================================
*/

EXEC sp_who2;
GO
