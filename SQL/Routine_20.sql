/*Populate a local temporary table with total agreed rental charges for every customer, including zero totals.
Query it to identify customers whose charges exceed the average of those customer totals. Show the temporary 
table’s contents and the final result.*/


/*
    Routine 20: Use a Temporary Table

    Purpose:
        Calculate total agreed rental charges for every customer,
        including customers with no rental history. Store the results
        in a local temporary table and identify customers whose
        charges exceed the average customer total.

    Database Context:
        Rentals

    Dependencies:
        Customers
        Rentals
        RentalItems

    Important Assumptions:
        - Agreed charges use the historical AgreedDailyRate.
        - Billable days are calculated using StartDate and DueDate.
        - Rentals with less than one billable day are charged for
          one day.
        - Customers without rentals receive a total of $0.00.
        - The average includes every customer, including those
          with zero charges.
        - Taxes, deposits, discounts, and late fees are excluded.

    Expected Results:
        1. A temporary table containing every customer and
           their total agreed rental charges.
        2. A result showing customers whose total charges
           exceed the average across all customers.

    Cleanup Instructions:
        The local temporary table is automatically removed when
        the SQL Server session ends. It is also explicitly dropped
        at the beginning of this script to allow safe reruns.

    Execution:
        Execute the entire script in one SSMS query window.
*/

-- Remove an existing temporary table from a previous execution.
DROP TABLE IF EXISTS #CustomerCharges;


-- STEP 1: Create and populate the temporary table.
SELECT
    C.CustomerID,
    C.FName,
    C.LName,

    CAST(
        COALESCE(
            SUM(
                RI.AgreedDailyRate *
                CASE
                    WHEN DATEDIFF(DAY, R.StartDate, R.DueDate) < 1
                        THEN 1
                    ELSE DATEDIFF(DAY, R.StartDate, R.DueDate)
                END
            ),
            0
        ) AS DECIMAL(12,2)
    ) AS TotalAgreedCharges

INTO #CustomerCharges

FROM Customers C
LEFT JOIN Rentals R
    ON C.CustomerID = R.CustomerID
LEFT JOIN RentalItems RI
    ON R.RentalID = RI.RentalID

GROUP BY
    C.CustomerID,
    C.FName,
    C.LName;


-- STEP 2: Display the contents of the temporary table.
SELECT
    CustomerID,
    FName,
    LName,
    TotalAgreedCharges
FROM #CustomerCharges
ORDER BY TotalAgreedCharges DESC, LName, FName;


-- STEP 3: Identify customers whose charges exceed
--         the average total charges of all customers.
SELECT
    CustomerID,
    FName,
    LName,
    TotalAgreedCharges,

    (SELECT AVG(TotalAgreedCharges)
     FROM #CustomerCharges) AS AverageCustomerCharges

FROM #CustomerCharges

WHERE TotalAgreedCharges >
    (SELECT AVG(TotalAgreedCharges)
     FROM #CustomerCharges)

ORDER BY TotalAgreedCharges DESC, LName, FName;

GO

