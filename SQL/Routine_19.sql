/*Create a procedure using IF / ELSE IF / ELSE to distinguish:
A nonexistent customer.
An existing customer with no rentals.
An existing customer with rental history.
Demonstrate each outcome.
*/

/*
    Routine 19: Demonstrate Conditional Branching

    Purpose:
        Create a stored procedure that uses IF / ELSE IF / ELSE
        to distinguish between nonexistent customers, existing
        customers without rentals, and customers with rental history.

    Database Context:
        Rentals

    Dependencies:
        Customers table
        Rentals table

    Important Assumptions:
        CustomerID is the primary key of Customers.
        Rentals.CustomerID references Customers.CustomerID.

    Expected Results:
        CustomerID 9999: Nonexistent customer.
        CustomerID 11: Existing customer with no rentals.
        CustomerID 1: Existing customer with rental history.

    Cleanup Instructions:
        The procedure can be removed with:
        DROP PROCEDURE dbo.usp_CheckCustomerRentalHistory;

    Execution:
        Execute the three demonstration calls at the bottom.
*/

USE Rentals;
GO

CREATE OR ALTER PROCEDURE dbo.usp_CheckCustomerRentalHistory
    @CustomerID INT
AS
BEGIN
    SET NOCOUNT ON;

    -- Outcome 1: Customer does not exist.
    IF NOT EXISTS
    (
        SELECT 1
        FROM Customers
        WHERE CustomerID = @CustomerID
    )
    BEGIN
        PRINT 'Customer does not exist.';
    END

    -- Outcome 2: Customer exists but has no rentals.
    ELSE IF NOT EXISTS
    (
        SELECT 1
        FROM Rentals
        WHERE CustomerID = @CustomerID
    )
    BEGIN
        PRINT 'Customer exists, but has no rental history.';
    END

    -- Outcome 3: Customer exists and has rental history.
    ELSE
    BEGIN
        PRINT 'Customer exists and has rental history.';

        SELECT
            R.RentalID,
            R.StartDate,
            R.DueDate,
            R.ReturnDate
        FROM Rentals R
        WHERE R.CustomerID = @CustomerID
        ORDER BY R.StartDate, R.RentalID;
    END
END;
GO

-- Demonstrate all three possible outcomes.

-- 1. Nonexistent customer
EXEC dbo.usp_CheckCustomerRentalHistory
    @CustomerID = 9999;
GO

-- 2. Existing customer with no rentals
EXEC dbo.usp_CheckCustomerRentalHistory
    @CustomerID = 11;
GO

-- 3. Existing customer with rental history
EXEC dbo.usp_CheckCustomerRentalHistory
    @CustomerID = 1;
GO
