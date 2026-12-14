/*Insert:

A category named Outdoor Recreation.
Two equipment items in that category.
A rental containing both items for an existing customer.
Include all insert statements and produce a joined report showing the new rental.*/

/*
=========================================================
Routine 07: Insert a Category, Equipment, and Rental

Purpose:
Insert a new equipment category named Outdoor Recreation,
two equipment items within that category, and a rental
containing both items for an existing customer.

Database Context:
Requires the equipment rental database.

Dependencies:
- Customers
- EquipmentCategories
- Equipment
- Rentals
- RentalItems

Important Assumptions:
- CustomerID 1 is an existing customer.
- Outdoor Recreation does not already exist.
- Each equipment item represents one physical item.
- The agreed daily rates initially match the current
  equipment daily rates.
- The rental uses December 1-4, 2026, and is marked
  returned on December 4, 2026.
- SCOPE_IDENTITY() retrieves newly generated identity IDs.
- All inserts are performed within one transaction.

Expected Results:
- One new equipment category is created.
- Two equipment items are assigned to that category.
- One new rental is created for CustomerID 1.
- Both equipment items are associated with that rental.
- A joined report displays the customer, rental,
  category, equipment names, and agreed daily rates.

Cleanup Instructions:
WARNING: DESTRUCTIVE COMMANDS
To remove this test data, delete its RentalItems records,
then its Rentals record, then its Equipment records,
and finally its EquipmentCategories record.
Use the generated IDs from the results.

Execution:
Run the complete script in SQL Server Management Studio.

=========================================================
*/

BEGIN TRY

    BEGIN TRANSACTION;

    -- Declare variables for generated IDs.
    DECLARE @CustomerID INT = 1;
    DECLARE @CategoryID INT;
    DECLARE @NewRentalID INT;

    -- Store the IDs and rates of the new equipment.
    DECLARE @NewEquipment TABLE
    (
        EquipmentID INT,
        DailyRate DECIMAL(10,2)
    );

    -- Verify that the customer exists.
    IF NOT EXISTS
    (
        SELECT 1
        FROM Customers
        WHERE CustomerID = @CustomerID
    )
        THROW 50001, 'CustomerID does not exist.', 1;

    -- Prevent duplicate category insertion.
    IF EXISTS
    (
        SELECT 1
        FROM EquipmentCategories
        WHERE CategoryName = 'Outdoor Recreation'
    )
        THROW 50002, 'Outdoor Recreation category already exists.', 1;

    -- 1. Insert the new equipment category.
    INSERT INTO EquipmentCategories
        (CategoryName, CategoryDescription)
    VALUES
        ('Outdoor Recreation',
         'Equipment used for outdoor recreational activities.');

    SET @CategoryID = SCOPE_IDENTITY();


    -- 2. Insert two equipment items into the new category.
    INSERT INTO Equipment
        (CategoryID, EquipmentName, DailyRate)
    OUTPUT
        inserted.EquipmentID,
        inserted.DailyRate
    INTO @NewEquipment (EquipmentID, DailyRate)
    VALUES
        (@CategoryID, 'Camping Tent', 35.00),
        (@CategoryID, 'Portable Camping Stove', 15.00);


    -- 3. Insert a rental for the existing customer.
    INSERT INTO Rentals
        (CustomerID, StartDate, DueDate, ReturnDate)
    VALUES
        (@CustomerID, '2026-12-01', '2026-12-04', '2026-12-04');

    SET @NewRentalID = SCOPE_IDENTITY();


    -- 4. Associate both new equipment items with the rental.
    INSERT INTO RentalItems
        (RentalID, EquipmentID, AgreedDailyRate)
    SELECT
        @NewRentalID,
        EquipmentID,
        DailyRate
    FROM @NewEquipment;


    -- Commit all inserts if successful.
    COMMIT TRANSACTION;


    -- 5. Produce a joined report of the new rental.
    SELECT
        R.RentalID,
        C.CustomerID,
        CONCAT(C.FName, ' ', C.LName) AS CustomerName,
        R.StartDate,
        R.DueDate,
        R.ReturnDate,
        EC.CategoryName,
        E.EquipmentName,
        E.DailyRate AS CurrentDailyRate,
        RI.AgreedDailyRate
    FROM Rentals R
    INNER JOIN Customers C
        ON R.CustomerID = C.CustomerID
    INNER JOIN RentalItems RI
        ON R.RentalID = RI.RentalID
    INNER JOIN Equipment E
        ON RI.EquipmentID = E.EquipmentID
    INNER JOIN EquipmentCategories EC
        ON E.CategoryID = EC.CategoryID
    WHERE R.RentalID = @NewRentalID
    ORDER BY E.EquipmentName;


END TRY

BEGIN CATCH

    -- Undo all inserts if an error occurs.
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    SELECT
        ERROR_NUMBER() AS ErrorNumber,
        ERROR_MESSAGE() AS ErrorMessage;

END CATCH;

GO
