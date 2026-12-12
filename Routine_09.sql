/*Display rental count and total agreed charges by the year and month of the rental start date.
Do not combine the same month from different years or count a rental more than once.*/

/*
=========================================================
Routine 09: Produce a Monthly Rental Summary

Purpose:
Display the number of rentals and total agreed rental
charges grouped by the year and month of each rental's
StartDate.

Database Context:
Requires the equipment rental database.

Dependencies:
- Rentals
- RentalItems

Important Assumptions:
- StartDate determines the reporting month.
- Each RentalID represents one separate rental.
- Each rental may contain multiple equipment items.
- Historical agreed rates are stored in RentalItems.
- Billable days use StartDate and DueDate, with a
  minimum of one billable day.
- Rentals without associated items are counted with
  zero agreed charges.

Expected Results:
- Results are grouped by year and month.
- The same month from different years appears separately.
- Each rental is counted exactly once.
- Total agreed charges include all equipment items
  associated with each rental.
- Results are sorted chronologically.

Cleanup Instructions:
No cleanup required. This routine only retrieves data.

Execution:
Run the complete SELECT statement in SQL Server
Management Studio.

=========================================================
*/

WITH RentalTotals AS
(
    SELECT
        R.RentalID,
        YEAR(R.StartDate) AS RentalYear,
        MONTH(R.StartDate) AS RentalMonth,

        COALESCE(
            SUM(
                RI.AgreedDailyRate *
                CASE
                    WHEN DATEDIFF(DAY, R.StartDate, R.DueDate) < 1
                        THEN 1
                    ELSE DATEDIFF(DAY, R.StartDate, R.DueDate)
                END
            ), 0
        ) AS RentalCharge

    FROM Rentals R
    LEFT JOIN RentalItems RI
        ON R.RentalID = RI.RentalID

    GROUP BY
        R.RentalID,
        YEAR(R.StartDate),
        MONTH(R.StartDate)
)

SELECT
    RentalYear,
    RentalMonth,
    COUNT(*) AS RentalCount,
    SUM(RentalCharge) AS TotalAgreedCharges

FROM RentalTotals

GROUP BY
    RentalYear,
    RentalMonth

ORDER BY
    RentalYear,
    RentalMonth;

GO
