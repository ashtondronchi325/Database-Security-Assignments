/*Create two customer lists with overlapping entries. Combine them using UNION and then UNION ALL. 
Show the results and row counts, and explain the difference in duplicate handling.*/

/*
    Routine 28: Compare UNION and UNION ALL

    Purpose:
        Demonstrate the difference between UNION and UNION ALL
        by combining two customer lists containing overlapping
        customer records.

    Database Context:
        Rentals

    Dependencies:
        dbo.Customers

    Important Assumptions:
        - List A contains CustomerID values 1 through 7.
        - List B contains CustomerID values 5 through 10.
        - CustomerID values 5, 6, and 7 appear in both lists.
        - Both lists return the same columns in the same order.

    Expected Results:
        UNION returns 10 unique customers.
        UNION ALL returns 13 rows, including duplicates.

    Cleanup Instructions:
        No cleanup required. This routine only reads data.

    Execution:
        Execute the entire script in the Rentals database.
*/

USE Rentals;
GO


------------------------------------------------------------
-- STEP 1: COMBINE CUSTOMER LISTS USING UNION
------------------------------------------------------------

SELECT
    CustomerID,
    FName,
    LName
FROM dbo.Customers
WHERE CustomerID BETWEEN 1 AND 7

UNION

SELECT
    CustomerID,
    FName,
    LName
FROM dbo.Customers
WHERE CustomerID BETWEEN 5 AND 10

ORDER BY CustomerID;
GO


------------------------------------------------------------
-- STEP 2: COUNT ROWS RETURNED BY UNION
------------------------------------------------------------

SELECT COUNT(*) AS UnionRowCount
FROM
(
    SELECT CustomerID, FName, LName
    FROM dbo.Customers
    WHERE CustomerID BETWEEN 1 AND 7

    UNION

    SELECT CustomerID, FName, LName
    FROM dbo.Customers
    WHERE CustomerID BETWEEN 5 AND 10
) AS UnionResults;
GO


------------------------------------------------------------
-- STEP 3: COMBINE CUSTOMER LISTS USING UNION ALL
------------------------------------------------------------

SELECT
    CustomerID,
    FName,
    LName
FROM dbo.Customers
WHERE CustomerID BETWEEN 1 AND 7

UNION ALL

SELECT
    CustomerID,
    FName,
    LName
FROM dbo.Customers
WHERE CustomerID BETWEEN 5 AND 10

ORDER BY CustomerID;
GO


------------------------------------------------------------
-- STEP 4: COUNT ROWS RETURNED BY UNION ALL
------------------------------------------------------------

SELECT COUNT(*) AS UnionAllRowCount
FROM
(
    SELECT CustomerID, FName, LName
    FROM dbo.Customers
    WHERE CustomerID BETWEEN 1 AND 7

    UNION ALL

    SELECT CustomerID, FName, LName
    FROM dbo.Customers
    WHERE CustomerID BETWEEN 5 AND 10
) AS UnionAllResults;
GO
