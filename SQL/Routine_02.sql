/*Using one SQL statement, display each customer’s name, number of rentals, and total agreed rental charges.
Include customers with no rentals, showing zero for counts and amounts. Do not count a rental multiple times 
because it contains multiple items.
*/

/*
=====================================================
Routine 02: Summarize Rentals by Customer

Purpose:
Display each customer's name, total number of rentals,
and total agreed rental charges.

Database Context:
Requires the equipment rental database.

Dependencies:
Customers, Rentals, and RentalItems tables.

Assumptions:
- Each rental is counted once, regardless of item count.
- Charges use RentalItems.AgreedDailyRate.
- Billable days are calculated using StartDate and DueDate.
- Minimum billable duration is one day.
- Customers without rentals display zero counts and charges.

Expected Results:
- All customers are displayed.
- Customers without rentals show zero.
- Each rental is counted exactly once.
- Charges reflect the agreed historical daily rates.

Cleanup:
No cleanup required. This statement only retrieves data.
=====================================================
*/

WITH RentalTotals AS
(
    -- Calculate the total agreed charges for each rental.
    SELECT
        R.RentalID,
        R.CustomerID,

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
        R.CustomerID
),

CustomerTotals AS
(
    -- Summarize rentals and charges for each customer.
    SELECT
        CustomerID,
        COUNT(*) AS NumberOfRentals,
        SUM(RentalCharge) AS TotalAgreedCharges

    FROM RentalTotals

    GROUP BY CustomerID
)

-- Display every customer, including those without rentals.
SELECT
    C.FName,
    C.LName,

    COALESCE(CT.NumberOfRentals, 0) AS NumberOfRentals,

    COALESCE(CT.TotalAgreedCharges, 0.00)
        AS TotalAgreedCharges

FROM Customers C

LEFT JOIN CustomerTotals CT
    ON C.CustomerID = CT.CustomerID

ORDER BY
    C.LName,
    C.FName;

GO
