/*Open a second connection to your lab database, identify its session ID, and terminate it from another connection.
Show evidence of the result and explain what happens if the terminated connection has an open transaction. 
Terminate only your own designated lab connection.*/

/*
=========================================================
Routine 12: Terminate a Lab Connection Using KILL

Purpose:
Demonstrate how to terminate a designated SQL Server
connection using the KILL command.

Database Context:
Requires two separate connections to the same SQL Server
instance.

Dependencies:
- A second SSMS query window must be open.
- The lab session ID must be identified before execution.

Important Assumptions:
- Only the designated lab connection will be terminated.
- The session ID must belong to your own lab connection.
- Do not terminate your primary working connection or
  another user's session.

Expected Results:
- The designated lab connection is terminated.
- The second query window receives a connection error
  when attempting to execute another statement.
- Any uncommitted transaction in the terminated session
  is rolled back.

Cleanup Instructions:
No database cleanup is required.
Reconnect the second query window if further testing
is necessary.

Execution:
1. Identify the lab session ID in the second window.
2. Replace the example session ID below.
3. Execute KILL from the primary connection.

WARNING:
KILL immediately terminates the specified session.
Verify the session ID before execution.

=========================================================
*/

KILL 51; -- Replace 57 with your designated lab session ID.
GO

EXEC sp_who2
