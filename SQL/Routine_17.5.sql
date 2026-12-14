EXECUTE AS USER = 'RentalReportUser';

BEGIN TRY

    -- This UPDATE should be denied.
    UPDATE dbo.Equipment
    SET DailyRate = DailyRate + 10.00
    WHERE EquipmentID = 1;

    PRINT 'WARNING: The UPDATE unexpectedly succeeded.';

END TRY
BEGIN CATCH

    PRINT 'Modification denied as expected.';
    PRINT ERROR_MESSAGE();

END CATCH;

REVERT;
GO
