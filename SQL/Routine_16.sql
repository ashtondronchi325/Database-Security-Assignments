/*Restore the backup under a different database name, preserving the original database.
Use appropriate file locations and verify the restored database with record counts and a sample query.
*/

/*
=========================================================
Routine 16: Restore Database Under a Different Name

Purpose:
Restore the Rentals database backup as a separate
database named Rentals_Restored.

Database Context:
Execute from the master database.

Dependencies:
Requires the completed Rentals.bak full database backup.

Important Assumptions:
- The backup file is located at the specified path.
- Logical file names are obtained using RESTORE FILELISTONLY.
- Restored physical filenames differ from the originals.
- The original Rentals database must remain unchanged.

Expected Results:
- A new database named Rentals_Restored is created.
- The original Rentals database remains available.
- The restored database contains the backed-up data.
- Record counts and sample queries can be compared.

Cleanup Instructions:
The restored database can be removed after testing
if no longer required.

WARNING: DESTRUCTIVE COMMANDS
Do not use WITH REPLACE against the original Rentals
database. This routine deliberately restores under a
different name to preserve the original database.

Execution:
Run the restore statement and then perform the
verification queries.

=========================================================
*/

USE master;
GO

-- Check whether the restored database already exists.
IF DB_ID('Rentals_Restored') IS NOT NULL
BEGIN
    PRINT 'Rentals_Restored already exists. Restore cancelled.';
    RETURN;
END;

-- Restore the backup and create the new database.
RESTORE DATABASE [Rentals_Restored]
FROM DISK = N'C:\Program Files\Microsoft SQL Server\MSSQL16.SQLEXPRESS\MSSQL\Backup\Rentals.bak'
WITH
    MOVE N'Rentals'
        TO N'C:\Program Files\Microsoft SQL Server\MSSQL16.SQLEXPRESS\MSSQL\DATA\Rentals_Restored.mdf',

    MOVE N'Rentals_log'
        TO N'C:\Program Files\Microsoft SQL Server\MSSQL16.SQLEXPRESS\MSSQL\DATA\Rentals_Restored_log.ldf',

    RECOVERY,
    STATS = 10;
GO
