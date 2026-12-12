/*Display customers who have made at least three separate rentals. Include their rental counts and total 
agreed charges. Use GROUP BY and HAVING.*/

/*
=========================================================
Routine 06: Customers with at Least Three Rentals

Purpose:
Display customers who have completed or currently have
at least three separate rentals. Include their rental
counts and total agreed rental charges.

Database Context:
Requires the equipment rental database.

Dependencies:
- Customers
- Rentals
- RentalItems

Important Assumptions:
- Each RentalID represents one separate rental.
- Charges use RentalItems.AgreedDailyRate.
- Billable days use StartDate and DueDate, with a
  minimum of one billable day.
- Historical agreed rates are used rather than
  current equipment rates.
- Only customers with at least three rentals
  are included.

Expected Results:
- Customers are grouped by their CustomerID and name.
- Rental counts represent separate rentals, not
  individual equipment items.
- Total agreed charges include all equipment items
  across the customer's rentals.
- Customers with fewer than three rentals are excluded.

Cleanup Instructions:
No cleanup required. This routine only retrieves data.

Execution:
Run the complete SELECT statement in SQL Server
Management Studio.

=========================================================
*/

SELECT
    C.CustomerID,
    C.FName,
    C.LName,
    COUNT(DISTINCT R.RentalID) AS RentalCount,
    SUM(
        RI.AgreedDailyRate *
        CASE
            WHEN DATEDIFF(DAY, R.StartDate, R.DueDate) < 1
                THEN 1
            ELSE DATEDIFF(DAY, R.StartDate, R.DueDate)
        END
    ) AS TotalAgreedCharges
FROM Customers C
INNER JOIN Rentals R
    ON C.CustomerID = R.CustomerID
INNER JOIN RentalItems RI
    ON R.RentalID = RI.RentalID
GROUP BY
    C.CustomerID,
    C.FName,
    C.LName
HAVING COUNT(DISTINCT R.RentalID) >= 3
ORDER BY
    RentalCount DESC,
    C.LName,
    C.FName;

GO
