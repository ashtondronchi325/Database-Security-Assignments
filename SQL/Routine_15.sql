--Back up your lab database using T-SQL.
--Identify the backup location, explain which account requires permission to write there, and show 
--evidence of successful completion.


BACKUP DATABASE [Rentals] TO  DISK = N'C:\Program Files\Microsoft SQL Server\MSSQL16.SQLEXPRESS\MSSQL\Backup\Rentals.bak' WITH NOFORMAT, NOINIT,  NAME = N'EquipmentRental_FullBackup', SKIP, NOREWIND, NOUNLOAD,  STATS = 10
GO
