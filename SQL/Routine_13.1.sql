/*Create a trigger that records inserts, updates, and deletes on Equipment. The audit information must include:
Operation performed.
Equipment ID.
Relevant old and new values.
Timestamp.
Login identity.
Demonstrate all three operations and show that the trigger handles a single statement affecting multiple rows.*/

/*
=========================================================
Routine 13: Create an Audit Trigger for Equipment

Purpose:
Create an audit table and trigger to record INSERT,
UPDATE, and DELETE operations performed on Equipment.

Database Context:
Execute within the equipment rental assignment database.

Dependencies:
Requires the Equipment table and EquipmentCategories
table from Routine 01.

Important Assumptions:
- EquipmentID is the primary key of Equipment.
- EquipmentID is not modified by this trigger demonstration.
- The audit trigger processes multiple affected rows.
- ORIGINAL_LOGIN() records the original SQL Server
  login identity associated with the connection.

Expected Results:
- EquipmentAudit stores a record for each equipment
  INSERT, UPDATE, and DELETE operation.
- Old and new values are recorded where applicable.
- Each audit record includes a timestamp and login.
- Multi-row statements are handled correctly.

Cleanup Instructions:
The trigger and audit table are persistent database
objects. The demonstration inserts and subsequently
deletes two test equipment records. Audit records remain
available for inspection.

WARNING: DESTRUCTIVE COMMANDS
Dropping the trigger or audit table will remove the
auditing functionality or its stored history.
Do not execute DROP statements unless intentionally
removing these objects.

Execution:
Run the script in order. Review the audit records
after the demonstration operations.

=========================================================
*/

-- Create the audit table if it does not already exist.
IF OBJECT_ID('dbo.EquipmentAudit', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.EquipmentAudit
    (
        AuditID INT IDENTITY(1,1) PRIMARY KEY,
        OperationPerformed VARCHAR(10) NOT NULL,
        EquipmentID INT NOT NULL,

        OldCategoryID INT NULL,
        NewCategoryID INT NULL,

        OldEquipmentName VARCHAR(75) NULL,
        NewEquipmentName VARCHAR(75) NULL,

        OldDailyRate DECIMAL(10,2) NULL,
        NewDailyRate DECIMAL(10,2) NULL,

        AuditTimestamp DATETIME2(0) NOT NULL,
        LoginIdentity SYSNAME NOT NULL
    );
END;
GO
