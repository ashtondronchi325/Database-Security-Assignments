/*Use TRY…CATCH and an error logging table to capture:
Error number.
Error message.
Severity and state.
Procedure and line number.
Timestamp.
Login identity.
*/
/*
============================================================
Routine 27: Create Reusable Error Logging
============================================================

Purpose:
    Create an ErrorLog table and reusable stored procedure
    that captures SQL Server error information.

Database Context:
    Rentals

Dependencies:
    None. This script creates the required table and
    stored procedures if they do not already exist.

Important Assumptions:
    - Error logging is performed inside a CATCH block.
    - SQL Server ERROR_*() functions provide the error
      information associated with the caught exception.
    - Optional parameters provide additional context
      about the operation that encountered the error.

Expected Results:
    - ErrorLog table exists.
    - spu_ErrorLog stored procedure exists.
    - A deliberate test error is captured.
    - The error details can be retrieved from ErrorLog.

Cleanup Instructions:
    No automatic cleanup. Error records are retained
    for future review.

Execution:
    Execute the complete script in the Rentals database.
============================================================
*/

USE Rentals;
GO

/*============================================================
  PART 1: CREATE ERROR LOGGING TABLE IF NEEDED
============================================================*/

IF OBJECT_ID('dbo.ErrorLog', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.ErrorLog
    (
        ErrorLogID BIGINT IDENTITY(1,1) NOT NULL
            PRIMARY KEY CLUSTERED,

        ErrorDateTime DATETIME2(3) NOT NULL,
        ErrorNumber INT NULL,
        ErrorSeverity INT NULL,
        ErrorState INT NULL,
        ErrorProcedure NVARCHAR(128) NULL,
        ErrorLine INT NULL,
        ErrorMessage NVARCHAR(MAX) NULL,

        LoginName NVARCHAR(128) NULL,
        CurrentLogin NVARCHAR(128) NULL,
        DatabaseUser NVARCHAR(128) NULL,
        HostName NVARCHAR(128) NULL,
        ApplicationName NVARCHAR(128) NULL,
        SessionID INT NULL,
        ClientIPAddress VARCHAR(48) NULL,

        DatabaseName NVARCHAR(128) NULL,
        ServerName NVARCHAR(128) NULL,
        TransactionCount INT NULL,
        XactState INT NULL,

        ProcessName NVARCHAR(255) NULL,
        CorrelationID UNIQUEIDENTIFIER NULL,
        AdditionalInfo NVARCHAR(MAX) NULL
    );

    PRINT 'ErrorLog table created.';
END
ELSE
BEGIN
    PRINT 'ErrorLog table already exists.';
END;
GO


/*============================================================
  PART 2: CREATE OR ALTER REUSABLE ERROR LOGGING PROCEDURE
============================================================*/

CREATE OR ALTER PROCEDURE dbo.spu_ErrorLog
    @ProcessName NVARCHAR(255) = NULL,
    @CorrelationID UNIQUEIDENTIFIER = NULL,
    @AdditionalInfo NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.ErrorLog
    (
        ErrorDateTime,
        ErrorNumber,
        ErrorSeverity,
        ErrorState,
        ErrorProcedure,
        ErrorLine,
        ErrorMessage,
        LoginName,
        CurrentLogin,
        DatabaseUser,
        HostName,
        ApplicationName,
        SessionID,
        ClientIPAddress,
        DatabaseName,
        ServerName,
        TransactionCount,
        XactState,
        ProcessName,
        CorrelationID,
        AdditionalInfo
    )
    VALUES
    (
        SYSDATETIME(),
        ERROR_NUMBER(),
        ERROR_SEVERITY(),
        ERROR_STATE(),
        ERROR_PROCEDURE(),
        ERROR_LINE(),
        ERROR_MESSAGE(),

        ORIGINAL_LOGIN(),
        SUSER_SNAME(),
        USER_NAME(),
        HOST_NAME(),
        APP_NAME(),
        @@SPID,

        CONVERT(VARCHAR(48),
            CONNECTIONPROPERTY('client_net_address')),

        DB_NAME(),
        @@SERVERNAME,
        @@TRANCOUNT,
        XACT_STATE(),

        COALESCE(@ProcessName, APP_NAME()),
        COALESCE(@CorrelationID, NEWID()),
        @AdditionalInfo
    );
END;
GO


/*============================================================
  PART 3: CREATE A TEST PROCEDURE TO GENERATE AN ERROR
============================================================*/

CREATE OR ALTER PROCEDURE dbo.usp_TestErrorLogging
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        DECLARE @Numerator INT = 1;
        DECLARE @Denominator INT = 0;

        -- Deliberately generate a division-by-zero error.
        SELECT @Numerator / @Denominator AS TestResult;

    END TRY

    BEGIN CATCH

        -- Send the caught error to the reusable logger.
        EXEC dbo.spu_ErrorLog
            @ProcessName = N'Routine 27 Error Logging Test',
            @AdditionalInfo =
                N'Intentional division-by-zero error for demonstration.';

        PRINT 'Error captured and inserted into ErrorLog.';

    END CATCH
END;
GO


/*============================================================
  PART 4: EXECUTE THE TEST PROCEDURE
============================================================*/

EXEC dbo.usp_TestErrorLogging;
GO


/*============================================================
  PART 5: VERIFY THE LOGGED ERROR
============================================================*/

SELECT TOP 10
    ErrorLogID,
    ErrorDateTime,
    ErrorNumber,
    ErrorMessage,
    ErrorSeverity,
    ErrorState,
    ErrorProcedure,
    ErrorLine,
    LoginName,
    CurrentLogin,
    ApplicationName,
    SessionID,
    ClientIPAddress,
    ProcessName,
    CorrelationID,
    AdditionalInfo
FROM dbo.ErrorLog
ORDER BY ErrorLogID DESC;
GO
