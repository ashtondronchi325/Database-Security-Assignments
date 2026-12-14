/*Use CASE to classify rentals as:
Open.
Overdue.
Returned on Time.
Returned Late.
Demonstrate all four classifications. Use your reference date to distinguish open rentals from overdue rentals.
*/

/*
=========================================================
Routine 18: Classify Rentals Using CASE

Purpose:
Classify rental records into four categories:
Open, Overdue, Returned on Time, and Returned Late.

Database Context:
Execute within the Rentals database.

Dependencies:
- Rentals
- Customers

Important Assumptions:
- A NULL ReturnDate indicates an open rental.
- An open rental is overdue when its DueDate is earlier
  than December 11, 2026.
- A rental returned on or before its DueDate is
  classified as Returned on Time.
- A rental returned after its DueDate is classified
  as Returned Late.
- December 11, 2026, is the fixed reference date.

Expected Results:
- All four rental classifications are demonstrated.
- Open rentals are distinguished from overdue rentals.
- Returned rentals are classified according to their
  actual return dates.

Cleanup Instructions:
None. This query only retrieves information.

Execution:
Execute the SELECT statement and review the
RentalStatus column.

=========================================================
*/

SELECT
    R.RentalID,
    C.CustomerID,
    CONCAT(C.FName, ' ', C.LName) AS CustomerName,
    R.StartDate,
    R.DueDate,
    R.ReturnDate,

    CASE
        WHEN R.ReturnDate IS NOT NULL
             AND R.ReturnDate <= R.DueDate
            THEN 'Returned on Time'

        WHEN R.ReturnDate IS NOT NULL
             AND R.ReturnDate > R.DueDate
            THEN 'Returned Late'

        WHEN R.ReturnDate IS NULL
             AND R.DueDate < '2026-12-11'
            THEN 'Overdue'

        WHEN R.ReturnDate IS NULL
            THEN 'Open'

    END AS RentalStatus

FROM Rentals R
INNER JOIN Customers C
    ON R.CustomerID = C.CustomerID

ORDER BY
    CASE
        WHEN R.ReturnDate IS NOT NULL
             AND R.ReturnDate <= R.DueDate THEN 1
        WHEN R.ReturnDate IS NOT NULL
             AND R.ReturnDate > R.DueDate THEN 2
        WHEN R.ReturnDate IS NULL
             AND R.DueDate < '2026-12-11' THEN 3
        WHEN R.ReturnDate IS NULL THEN 4
    END,
    R.RentalID;
GO
