--Demonstrate at least two rejected inserts that violate your constraints.

/*The purpose of this query is to test our constraints from Routine_01 to make sure they work
with our example data, and any new entries we may generate.*/

/* =============================================
   CONSTRAINT TESTING
   These inserts should all be rejected.
   ============================================= */


/* TEST 1: Due date before start date */

BEGIN TRY

    INSERT INTO Rentals
        (CustomerID, StartDate, DueDate, ReturnDate)
    VALUES
        (1, '2026-12-20', '2026-12-19', NULL);

    PRINT 'TEST 1 FAILED: Invalid rental was accepted.';

END TRY
BEGIN CATCH

    PRINT 'TEST 1 PASSED: Due date constraint rejected insert.';
    PRINT ERROR_MESSAGE();

END CATCH;


/* TEST 2: Return date before start date */

BEGIN TRY

    INSERT INTO Rentals
        (CustomerID, StartDate, DueDate, ReturnDate)
    VALUES
        (1, '2026-12-20', '2026-12-25', '2026-12-19');

    PRINT 'TEST 2 FAILED: Invalid rental was accepted.';

END TRY
BEGIN CATCH

    PRINT 'TEST 2 PASSED: Return date constraint rejected insert.';
    PRINT ERROR_MESSAGE();

END CATCH;


/* TEST 3: Nonpositive equipment daily rate */

BEGIN TRY

    INSERT INTO Equipment
        (CategoryID, EquipmentName, DailyRate)
    VALUES
        (1, 'Invalid Equipment', 0.00);

    PRINT 'TEST 3 FAILED: Invalid equipment was accepted.';

END TRY
BEGIN CATCH

    PRINT 'TEST 3 PASSED: Daily rate constraint rejected insert.';
    PRINT ERROR_MESSAGE();

END CATCH;


/* TEST 4: Duplicate equipment in one rental */

BEGIN TRY

    INSERT INTO RentalItems
        (RentalID, EquipmentID, AgreedDailyRate)
    VALUES
        (1, 1, 180.00);

    PRINT 'TEST 4 FAILED: Duplicate equipment was accepted.';

END TRY
BEGIN CATCH

    PRINT 'TEST 4 PASSED: Unique constraint rejected insert.';
    PRINT ERROR_MESSAGE();

END CATCH;

GO
