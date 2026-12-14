/*Display available connection information, including login, session ID, application name, and client network 
address. Explain why the client address may be unavailable and why an application name does not reliably 
identify the person operating the connection.*/

/*
============================================================
Routine 32: Examine Connection Metadata
============================================================

Purpose:
    Display available connection metadata, including
    login, session ID, application name, and client
    network address.

Database Context:
    Rentals

Dependencies:
    SQL Server system views:
        sys.dm_exec_sessions
        sys.dm_exec_connections

Important Assumptions:
    - The query examines the current SQL Server session.
    - Some connection metadata may be NULL or unavailable.
    - Application names are supplied by the connecting
      client and are not verified user identities.

Expected Results:
    One row displaying the current connection information.

Cleanup Instructions:
    None. This query does not modify database records.

Execution:
    Execute the query in the Rentals database.
============================================================
*/

USE Rentals;
GO

SELECT
    S.login_name AS LoginName,
    S.session_id AS SessionID,
    S.host_name AS HostName,
    S.program_name AS ApplicationName,
    C.client_net_address AS ClientNetworkAddress,
    C.client_tcp_port AS ClientTCPPort,
    S.login_time AS LoginTime,
    S.status AS SessionStatus

FROM sys.dm_exec_sessions S
LEFT JOIN sys.dm_exec_connections C
    ON S.session_id = C.session_id

WHERE S.session_id = @@SPID;
GO
