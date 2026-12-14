/*Create a stored procedure that accepts a customer ID and returns that customer’s rental history.
Provide a meaningful response when the customer does not exist. Demonstrate calls using valid and invalid customer IDs.
*/

/*
=========================================================
Routine 14: Create a Parameterized Rental History Procedure

Purpose:
Create a stored procedure that accepts a CustomerID and
returns the customer's rental history, including rental
dates, equipment, agreed rates, and rental charges.

Database Context:
Execute within the equipment rental assignment database.

Dependencies:
- Customers
- Rentals
- RentalItems
- Equipment

Important Assumptions:
- CustomerID is the primary key of Customers.
- A NULL ReturnDate indicates an open rental.
- Agreed rental charges use the planned rental duration,
  with a minimum of one billable day.
- Historical agreed rates are stored in RentalItems.

Expected Results:
- Valid CustomerID: Returns the customer's rental history.
- Invalid CustomerID: Returns a meaningful error message.
- Customers without rentals receive an appropriate message.
- Multiple equipment items within a rental are displayed
  as separate result rows.

Cleanup Instructions:
The procedure remains stored in the database.
To intentionally remove it, execute:
    DROP PROCEDURE dbo.usp_GetCustomerRentalHistory;

Execution:
Create the procedure, then execute the demonstration
calls provided below.

=========================================================
*/

CREATE OR ALTER PROCEDURE dbo.usp_GetCustomerRentalHistory
    @CustomerID INT
AS
BEGIN
    SET NOCOUNT ON;

    -- Verify that the customer exists.
    IF NOT EXISTS
    (
        SELECT 1
        FROM Customers
        WHERE CustomerID = @CustomerID
    )
    BEGIN
        PRINT CONCAT(
            'Customer ID ',
            @CustomerID,
            ' does not exist.'
        );

        RETURN;
    END;

    -- Return the customer's rental history.
    SELECT
        C.CustomerID,
        CONCAT(C.FName, ' ', C.LName) AS CustomerName,
        R.RentalID,
        R.StartDate,
        R.DueDate,
        R.ReturnDate,

        CASE
            WHEN R.ReturnDate IS NULL THEN 'Not Returned'
            ELSE 'Returned'
        END AS RentalStatus,

        E.EquipmentName,
        RI.AgreedDailyRate,

        CASE
            WHEN DATEDIFF(DAY, R.StartDate, R.DueDate) < 1
                THEN 1
            ELSE DATEDIFF(DAY, R.StartDate, R.DueDate)
        END AS BillableDays,

        RI.AgreedDailyRate *
        CASE
            WHEN DATEDIFF(DAY, R.StartDate, R.DueDate) < 1
                THEN 1
            ELSE DATEDIFF(DAY, R.StartDate, R.DueDate)
        END AS AgreedRentalCharge

    FROM Customers C
    INNER JOIN Rentals R
        ON C.CustomerID = R.CustomerID
    INNER JOIN RentalItems RI
        ON R.RentalID = RI.RentalID
    INNER JOIN Equipment E
        ON RI.EquipmentID = E.EquipmentID

    WHERE C.CustomerID = @CustomerID

    ORDER BY
        R.StartDate DESC,
        R.RentalID,
        E.EquipmentName;

    -- Inform the user if the customer has no rentals.
    IF NOT EXISTS
    (
        SELECT 1
        FROM Rentals
        WHERE CustomerID = @CustomerID
    )
    BEGIN
        PRINT CONCAT(
            'Customer ID ',
            @CustomerID,
            ' exists, but has no rental history.'
        );
    END;
END;
GO
