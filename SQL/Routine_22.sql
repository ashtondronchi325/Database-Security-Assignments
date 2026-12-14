/*Create a transaction that inserts a rental and its rental items.
Use TRY…CATCH, appropriate rollback handling, and THROW. Demonstrate:
Successful creation of a complete rental.
A deliberate failure that leaves no partially created rental.
Include verification queries for both outcomes.*/


/*
    Routine 22: Demonstrate Transaction Handling

    Purpose:
        Demonstrate transactional insertion of a rental and its
        associated rental items using TRY...CATCH, ROLLBACK,
        COMMIT, and THROW.

    Database Context:
        Rentals

    Dependencies:
        Customers
        Rentals
        Equipment
        RentalItems

    Important Assumptions:
        - CustomerID 1 exists.
        - EquipmentID 1 and 2 exist.
        - Current equipment rates are copied into AgreedDailyRate.
        - A rental and all its items must succeed together.
        - EquipmentID 2147483647 is intentionally invalid for
          the failure demonstration.

    Expected Results:
        1. Successful transaction creates one rental with two items.
        2. Failed transaction creates no rental or rental items.
        3. Verification queries confirm both outcomes.

    Cleanup Instructions:
        The successful rental is retained as demonstration data.
        The failed transaction is rolled back automatically.

    Execution:
        Execute the entire script in one SSMS query window.
*/

USE Rentals;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;


------------------------------------------------------------
-- STEP 1: DECLARE VARIABLES
------------------------------------------------------------

DECLARE @SuccessfulRentalID INT;
DECLARE @FailedRentalID INT;


------------------------------------------------------------
-- STEP 2: SUCCESSFUL TRANSACTION
------------------------------------------------------------

BEGIN TRY

    BEGIN TRANSACTION;

    -- Verify the customer exists.
    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.Customers
        WHERE CustomerID = 1
    )
        THROW 50001, 'CustomerID 1 does not exist.', 1;


    -- Verify both equipment items exist.
    IF
    (
        SELECT COUNT(*)
        FROM dbo.Equipment
        WHERE EquipmentID IN (1, 2)
    ) <> 2
        THROW 50002, 'One or more equipment items do not exist.', 1;


    -- Insert the rental.
    INSERT INTO dbo.Rentals
    (
        CustomerID,
        StartDate,
        DueDate,
        ReturnDate
    )
    VALUES
    (
        1,
        '2026-12-12',
        '2026-12-14',
        NULL
    );

    -- Capture the newly generated RentalID.
    SET @SuccessfulRentalID = SCOPE_IDENTITY();


    -- Insert both associated rental items.
    INSERT INTO dbo.RentalItems
    (
        RentalID,
        EquipmentID,
        AgreedDailyRate
    )
    SELECT
        @SuccessfulRentalID,
        EquipmentID,
        DailyRate
    FROM dbo.Equipment
    WHERE EquipmentID IN (1, 2);


    -- Commit only after all inserts succeed.
    COMMIT TRANSACTION;

    PRINT 'SUCCESS: Rental and both rental items were committed.';

END TRY

BEGIN CATCH

    -- Roll back any incomplete transaction.
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    PRINT 'SUCCESSFUL TRANSACTION FAILED.';
    PRINT ERROR_MESSAGE();

    THROW;

END CATCH;


------------------------------------------------------------
-- STEP 3: DELIBERATELY FAIL A TRANSACTION
------------------------------------------------------------

BEGIN TRY

    BEGIN TRY

        BEGIN TRANSACTION;

        -- Insert a new rental.
        INSERT INTO dbo.Rentals
        (
            CustomerID,
            StartDate,
            DueDate,
            ReturnDate
        )
        VALUES
        (
            1,
            '2026-12-15',
            '2026-12-17',
            NULL
        );

        SET @FailedRentalID = SCOPE_IDENTITY();


        -- Insert one valid rental item first.
        INSERT INTO dbo.RentalItems
        (
            RentalID,
            EquipmentID,
            AgreedDailyRate
        )
        SELECT
            @FailedRentalID,
            EquipmentID,
            DailyRate
        FROM dbo.Equipment
        WHERE EquipmentID = 1;


        -- DELIBERATE FAILURE:
        -- EquipmentID 2147483647 does not exist.
        -- The foreign-key constraint should reject this insert.

        INSERT INTO dbo.RentalItems
        (
            RentalID,
            EquipmentID,
            AgreedDailyRate
        )
        VALUES
        (
            @FailedRentalID,
            2147483647,
            10.00
        );


        -- This should never execute.
        COMMIT TRANSACTION;

        PRINT 'WARNING: The deliberate failure did not occur.';

    END TRY

    BEGIN CATCH

        -- Roll back the rental and the previously inserted item.
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        -- Re-throw the original error.
        THROW;

    END CATCH;

END TRY

BEGIN CATCH

    -- Catch the re-thrown error so the verification queries
    -- can still execute.
    PRINT 'EXPECTED FAILURE: Transaction was rolled back.';
    PRINT ERROR_MESSAGE();

END CATCH;


------------------------------------------------------------
-- STEP 4: VERIFY SUCCESSFUL TRANSACTION
------------------------------------------------------------

PRINT 'VERIFYING SUCCESSFUL TRANSACTION';

SELECT
    R.RentalID,
    R.CustomerID,
    R.StartDate,
    R.DueDate,
    R.ReturnDate,
    E.EquipmentName,
    RI.AgreedDailyRate
FROM dbo.Rentals R
INNER JOIN dbo.RentalItems RI
    ON R.RentalID = RI.RentalID
INNER JOIN dbo.Equipment E
    ON RI.EquipmentID = E.EquipmentID
WHERE R.RentalID = @SuccessfulRentalID
ORDER BY E.EquipmentName;


-- Confirm the successful rental has exactly two items.
SELECT
    @SuccessfulRentalID AS SuccessfulRentalID,
    COUNT(RI.RentalItemID) AS NumberOfRentalItems
FROM dbo.Rentals R
LEFT JOIN dbo.RentalItems RI
    ON R.RentalID = RI.RentalID
WHERE R.RentalID = @SuccessfulRentalID
GROUP BY R.RentalID;


------------------------------------------------------------
-- STEP 5: VERIFY FAILED TRANSACTION
------------------------------------------------------------

PRINT 'VERIFYING FAILED TRANSACTION';

-- The failed rental should not exist.
SELECT
    @FailedRentalID AS FailedRentalID,
    CASE
        WHEN EXISTS
        (
            SELECT 1
            FROM dbo.Rentals
            WHERE RentalID = @FailedRentalID
        )
        THEN 'ERROR: Rental still exists.'
        ELSE 'SUCCESS: Rental was rolled back.'
    END AS RentalVerification;


-- No rental items should remain for the failed rental.
SELECT
    @FailedRentalID AS FailedRentalID,
    COUNT(*) AS RemainingRentalItems
FROM dbo.RentalItems
WHERE RentalID = @FailedRentalID;

GO

