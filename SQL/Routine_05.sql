/*Display overdue, unreturned rentals as of your documented reference date. Include customer name, 
equipment name, due date, and days overdue. A rental is overdue when its due date precedes the reference 
date and it has no recorded return date. */
/*
=========================================================
Routine 05: Report Overdue Rentals

Purpose:
Display overdue rentals that have not yet been returned.
Include customer name, equipment name, due date, and
number of days overdue.

Database Context:
Requires the equipment rental database.

Dependencies:
- Customers
- Rentals
- RentalItems
- Equipment

Important Assumptions:
- December 11, 2026, is the fixed reference date.
- A rental is overdue when its DueDate is earlier
  than the reference date.
- A NULL ReturnDate indicates an unreturned rental.
- Each rental may contain multiple equipment items.
- One result row is displayed per equipment item
  included in an overdue rental.

Expected Results:
- Only overdue, unreturned rentals are displayed.
- Customer and equipment names are included.
- Days overdue are calculated relative to
  December 11, 2026.
- Returned and not-yet-overdue rentals are excluded.

Cleanup Instructions:
No cleanup required. This routine only retrieves data.

Execution:
Run the complete SELECT statement in SQL Server
Management Studio.

=========================================================
*/

SELECT
    CONCAT(C.FName, ' ', C.LName) AS CustomerName,
    E.EquipmentName,
    R.DueDate,
    DATEDIFF(DAY, R.DueDate, '2026-12-11') AS DaysOverdue
FROM Rentals R
INNER JOIN Customers C
    ON R.CustomerID = C.CustomerID
INNER JOIN RentalItems RI
    ON R.RentalID = RI.RentalID
INNER JOIN Equipment E
    ON RI.EquipmentID = E.EquipmentID
WHERE R.ReturnDate IS NULL
    AND R.DueDate < '2026-12-11'
ORDER BY
    DaysOverdue DESC,
    CustomerName,
    E.EquipmentName;

GO
