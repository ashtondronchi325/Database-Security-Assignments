
/*
=========================================================
Test Data: Add a Third Rental for Customer 1

Purpose:
Create an additional rental for CustomerID 1 so that
Routine 06 can demonstrate its GROUP BY and HAVING logic.

Dependencies:
- Customers
- Rentals
- RentalItems
- Equipment

Assumptions:
- CustomerID 1 exists.
- At least one equipment item exists.
- The new rental uses the selected equipment's current
  daily rate as its agreed daily rate.
- The rental is marked as returned to avoid creating
  another overdue rental.

Expected Results:
- One additional rental is created for CustomerID 1.
- One equipment item is associated with the rental.
- CustomerID 1 should now have three separate rentals.
- Routine 06 should return CustomerID 1.

Cleanup:
To remove this test rental, delete its RentalItems
record first, followed by its Rentals record.
Use the new RentalID displayed by the script.

=========================================================
*/

BEGIN TRY

    BEGIN TRANSACTION;

    DECLARE @CustomerID INT = 1;
    DECLARE @EquipmentID INT;
    DECLARE @AgreedDailyRate DECIMAL(10,2);
    DECLARE @NewRentalID INT;

    -- Verify that the customer exists.
    IF NOT EXISTS
    (
        SELECT 1
        FROM Customers
        WHERE CustomerID = @CustomerID
    )
        THROW 50001, 'CustomerID does not exist.', 1;

    -- Select an existing equipment item and its current rate.
    SELECT TOP (1)
        @EquipmentID = EquipmentID,
        @AgreedDailyRate = DailyRate
    FROM Equipment
    ORDER BY EquipmentID;

    IF @EquipmentID IS NULL
        THROW 50002, 'No equipment is available.', 1;

    -- Create the third rental.
    INSERT INTO Rentals
        (CustomerID, StartDate, DueDate, ReturnDate)
    VALUES
        (@CustomerID, '2026-11-01', '2026-11-04', '2026-11-04');

    SET @NewRentalID = SCOPE_IDENTITY();

    -- Associate equipment with the new rental.
    INSERT INTO RentalItems
        (RentalID, EquipmentID, AgreedDailyRate)
    VALUES
        (@NewRentalID, @EquipmentID, @AgreedDailyRate);

    COMMIT TRANSACTION;

    -- Display the newly created rental.
    SELECT
        R.RentalID,
        R.CustomerID,
        R.StartDate,
        R.DueDate,
        R.ReturnDate,
        E.EquipmentName,
        RI.AgreedDailyRate
    FROM Rentals R
    INNER JOIN RentalItems RI
        ON R.RentalID = RI.RentalID
    INNER JOIN Equipment E
        ON RI.EquipmentID = E.EquipmentID
    WHERE R.RentalID = @NewRentalID;

END TRY

BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    SELECT
        ERROR_NUMBER() AS ErrorNumber,
        ERROR_MESSAGE() AS ErrorMessage;

END CATCH;

GO

SELECT
    CustomerID,
    COUNT(*) AS RentalCount
FROM Rentals
WHERE CustomerID = 1
GROUP BY CustomerID;
