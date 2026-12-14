/*Use ROW_NUMBER() to return the most recent rental for each customer who has rental history.
Include a tie-breaker so results remain deterministic when rental dates match.*/

/*
============================================================
Routine 30: Find Each Customer's Most Recent Rental
============================================================

Purpose:
    Return the most recent rental for every customer who
    has rental history.

Database Context:
    Rentals

Dependencies:
    Customers
    Rentals

Important Assumptions:
    - StartDate determines how recent a rental is.
    - RentalID is used as a tie-breaker when multiple
      rentals have the same StartDate.
    - Customers without rental history are excluded.

Expected Results:
    One row per customer with rental history.
    Each row displays that customer's most recent rental.

Cleanup Instructions:
    None. This query does not modify database records.

Execution:
    Execute the query in the Rentals database.
============================================================
*/

USE Rentals;
GO

WITH RankedRentals AS
(
    SELECT
        C.CustomerID,
        C.FName,
        C.LName,
        R.RentalID,
        R.StartDate,
        R.DueDate,
        R.ReturnDate,

        ROW_NUMBER() OVER
        (
            PARTITION BY C.CustomerID
            ORDER BY R.StartDate DESC, R.RentalID DESC
        ) AS RentalRank

    FROM dbo.Customers C
    INNER JOIN dbo.Rentals R
        ON C.CustomerID = R.CustomerID
)

SELECT
    CustomerID,
    FName,
    LName,
    RentalID,
    StartDate,
    DueDate,
    ReturnDate
FROM RankedRentals
WHERE RentalRank = 1
ORDER BY LName, FName, CustomerID;
GO
