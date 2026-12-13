/*Using a set-based method, generate at least 10,000 synthetic customers in a separate test table.
Requirements:
Every full name must be unique.
At least five surnames must each occur 100–249 times.
Include address, city, state or province, and country.
Include validation queries proving the row count, full-name uniqueness, and required surname frequencies.
*/
/*
    Routine 23: Generate a Large Customer Dataset

    Purpose:
        Generate 10,000 synthetic customer records using a
        set-based method and store them in a separate test table.

    Database Context:
        Rentals

    Dependencies:
        None beyond the existing Rentals database.

    Important Assumptions:
        - The test table is separate from the production Customers table.
        - 100 synthetic first names are paired with 100 synthetic
          surnames.
        - Each surname occurs exactly 100 times.
        - Every first-name/surname combination is unique.
        - All generated addresses use United States locations.

    Expected Results:
        - 10,000 customer records.
        - 10,000 unique full-name combinations.
        - 100 surnames, each occurring exactly 100 times.
        - Address, city, state/province, and country populated
          for every record.

    Cleanup Instructions:
        WARNING: The script drops and recreates dbo.CustomerTestData.
        Existing data in that test table will be deleted.
        The original dbo.Customers table is not modified.

    Execution:
        Execute the entire script in the Rentals database.
*/


USE Rentals;
GO


------------------------------------------------------------
-- STEP 1: CREATE THE SEPARATE TEST TABLE
------------------------------------------------------------

-- WARNING: Deletes the previous test dataset if it exists.
DROP TABLE IF EXISTS dbo.CustomerTestData;
GO

CREATE TABLE dbo.CustomerTestData
(
    CustomerTestID INT IDENTITY(1,1) PRIMARY KEY,
    FirstName VARCHAR(30) NOT NULL,
    LastName VARCHAR(30) NOT NULL,
    StreetAddress VARCHAR(100) NOT NULL,
    City VARCHAR(50) NOT NULL,
    StateProvince VARCHAR(50) NOT NULL,
    Country VARCHAR(50) NOT NULL,

    CONSTRAINT UQ_CustomerTestData_FullName
        UNIQUE (FirstName, LastName)
);
GO


------------------------------------------------------------
-- STEP 2: GENERATE 10,000 CUSTOMERS USING A SET-BASED METHOD
------------------------------------------------------------

;WITH NumberSequence AS
(
    SELECT TOP (10000)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1 AS N
    FROM sys.all_objects A
    CROSS JOIN sys.all_objects B
)

INSERT INTO dbo.CustomerTestData
(
    FirstName,
    LastName,
    StreetAddress,
    City,
    StateProvince,
    Country
)

SELECT
    -- 100 distinct synthetic first names.
    CONCAT(
        'TestFirst',
        RIGHT('000' + CAST((N % 100) + 1 AS VARCHAR(3)), 3)
    ) AS FirstName,

    -- 100 distinct synthetic surnames.
    -- Each surname is assigned to exactly 100 customers.
    CONCAT(
        'TestSurname',
        RIGHT('000' + CAST((N / 100) + 1 AS VARCHAR(3)), 3)
    ) AS LastName,

    -- Generate a unique street number.
    CONCAT(N + 1, ' Synthetic Street') AS StreetAddress,

    -- Distribute customers among ten cities.
    CASE N % 10
        WHEN 0 THEN 'Grand Rapids'
        WHEN 1 THEN 'Lansing'
        WHEN 2 THEN 'Detroit'
        WHEN 3 THEN 'Holland'
        WHEN 4 THEN 'Muskegon'
        WHEN 5 THEN 'Kalamazoo'
        WHEN 6 THEN 'Ann Arbor'
        WHEN 7 THEN 'Traverse City'
        WHEN 8 THEN 'Flint'
        WHEN 9 THEN 'Wyoming'
    END AS City,

    'MI' AS StateProvince,

    'United States' AS Country

FROM NumberSequence;
GO


------------------------------------------------------------
-- STEP 3: VALIDATE THE TOTAL NUMBER OF CUSTOMERS
------------------------------------------------------------

SELECT
    COUNT(*) AS TotalCustomerRecords
FROM dbo.CustomerTestData;
GO


------------------------------------------------------------
-- STEP 4: VALIDATE FULL-NAME UNIQUENESS
------------------------------------------------------------

-- This query should return no rows if every full name is unique.

SELECT
    FirstName,
    LastName,
    COUNT(*) AS DuplicateCount
FROM dbo.CustomerTestData
GROUP BY FirstName, LastName
HAVING COUNT(*) > 1;
GO


-- Compare total records against distinct full-name combinations.

SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT CONCAT(FirstName, '|', LastName))
        AS UniqueFullNames
FROM dbo.CustomerTestData;
GO


------------------------------------------------------------
-- STEP 5: VALIDATE SURNAME FREQUENCIES
------------------------------------------------------------

-- Display surnames occurring between 100 and 249 times.

SELECT
    LastName,
    COUNT(*) AS SurnameFrequency
FROM dbo.CustomerTestData
GROUP BY LastName
HAVING COUNT(*) BETWEEN 100 AND 249
ORDER BY SurnameFrequency DESC, LastName;
GO


-- Count how many surnames meet the required frequency range.

SELECT
    COUNT(*) AS QualifyingSurnameCount
FROM
(
    SELECT LastName
    FROM dbo.CustomerTestData
    GROUP BY LastName
    HAVING COUNT(*) BETWEEN 100 AND 249
) AS SurnameCounts;
GO


------------------------------------------------------------
-- STEP 6: VERIFY ADDRESS INFORMATION
------------------------------------------------------------

SELECT TOP (10)
    CustomerTestID,
    FirstName,
    LastName,
    StreetAddress,
    City,
    StateProvince,
    Country
FROM dbo.CustomerTestData
ORDER BY CustomerTestID;
GO
