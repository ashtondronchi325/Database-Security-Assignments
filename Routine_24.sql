/*Create a phone table related to the customers generated in Routine 23.
Requirements:
At least 90% of those customers must have a phone number.
The design must allow multiple phone numbers per customer.
The same phone number cannot be assigned more than once.
All data must be synthetic.
Use queries to verify customer coverage, referential integrity, and phone-number uniqueness.
*/

/*
    Routine 24: Create Related Phone Records

    Purpose:
        Create a phone table related to the synthetic customers
        generated in Routine 23.

    Database Context:
        Rentals

    Dependencies:
        dbo.CustomerTestData (Routine 23)

    Important Assumptions:
        - Every customer receives at least one synthetic phone number.
        - The first 1,000 customers receive a second phone number.
        - Phone numbers are stored as VARCHAR to preserve formatting.
        - The +999 prefix is used as a clearly synthetic,
          non-dialable country-code prefix.
        - Each phone number must be unique.
        - Multiple phone numbers may belong to one customer.

    Expected Results:
        - 10,000 customers covered.
        - 11,000 phone records.
        - 100% customer coverage.
        - No duplicate phone numbers.
        - No orphaned customer references.

    Cleanup Instructions:
        WARNING: The script drops and recreates dbo.CustomerTestPhones.
        Existing phone records in that test table will be deleted.
        CustomerTestData is not modified.

    Execution:
        Execute the entire script in the Rentals database.
*/

USE Rentals;
GO


------------------------------------------------------------
-- STEP 1: CREATE THE PHONE TABLE
------------------------------------------------------------

-- WARNING: Deletes the previous test phone records.
DROP TABLE IF EXISTS dbo.CustomerTestPhones;
GO

CREATE TABLE dbo.CustomerTestPhones
(
    PhoneID INT IDENTITY(1,1) PRIMARY KEY,

    CustomerTestID INT NOT NULL,

    PhoneNumber VARCHAR(25) NOT NULL,

    PhoneType VARCHAR(20) NOT NULL,

    CONSTRAINT FK_CustomerTestPhones_CustomerTestData
        FOREIGN KEY (CustomerTestID)
        REFERENCES dbo.CustomerTestData(CustomerTestID),

    CONSTRAINT UQ_CustomerTestPhones_PhoneNumber
        UNIQUE (PhoneNumber)
);
GO


------------------------------------------------------------
-- STEP 2: GENERATE SYNTHETIC PHONE RECORDS
------------------------------------------------------------

-- Every customer receives one phone number.
-- The first 1,000 customers receive a second number.

INSERT INTO dbo.CustomerTestPhones
(
    CustomerTestID,
    PhoneNumber,
    PhoneType
)

SELECT
    C.CustomerTestID,

    CONCAT(
        '+999-000-',
        RIGHT(
            '0000000' +
            CAST(
                C.CustomerTestID +
                CASE WHEN P.PhoneType = 'Secondary'
                     THEN 10000
                     ELSE 0
                END
                AS VARCHAR(7)
            ),
            7
        )
    ) AS PhoneNumber,

    P.PhoneType

FROM dbo.CustomerTestData C

CROSS JOIN
(
    VALUES
        ('Primary'),
        ('Secondary')
) P(PhoneType)

WHERE
    P.PhoneType = 'Primary'
    OR C.CustomerTestID <= 1000;
GO


------------------------------------------------------------
-- STEP 3: DISPLAY SAMPLE PHONE RECORDS
------------------------------------------------------------

SELECT TOP (20)
    P.PhoneID,
    C.CustomerTestID,
    C.FirstName,
    C.LastName,
    P.PhoneNumber,
    P.PhoneType

FROM dbo.CustomerTestPhones P

INNER JOIN dbo.CustomerTestData C
    ON P.CustomerTestID = C.CustomerTestID

ORDER BY C.CustomerTestID, P.PhoneType;
GO


------------------------------------------------------------
-- STEP 4: VERIFY CUSTOMER COVERAGE
------------------------------------------------------------

SELECT
    (SELECT COUNT(*)
     FROM dbo.CustomerTestData) AS TotalCustomers,

    (SELECT COUNT(DISTINCT CustomerTestID)
     FROM dbo.CustomerTestPhones) AS CustomersWithPhones,

    CAST(
        100.0 *
        (SELECT COUNT(DISTINCT CustomerTestID)
         FROM dbo.CustomerTestPhones) /
        NULLIF(
            (SELECT COUNT(*)
             FROM dbo.CustomerTestData),
            0
        )
        AS DECIMAL(5,2)
    ) AS CustomerCoveragePercentage;
GO


------------------------------------------------------------
-- STEP 5: VERIFY REFERENTIAL INTEGRITY
------------------------------------------------------------

-- This query should return zero orphaned phone records.

SELECT
    P.PhoneID,
    P.CustomerTestID,
    P.PhoneNumber

FROM dbo.CustomerTestPhones P

LEFT JOIN dbo.CustomerTestData C
    ON P.CustomerTestID = C.CustomerTestID

WHERE C.CustomerTestID IS NULL;
GO


-- Display the total number of phone records.
SELECT
    COUNT(*) AS TotalPhoneRecords
FROM dbo.CustomerTestPhones;
GO


------------------------------------------------------------
-- STEP 6: VERIFY PHONE-NUMBER UNIQUENESS
------------------------------------------------------------

-- This query should return no rows.

SELECT
    PhoneNumber,
    COUNT(*) AS DuplicateCount

FROM dbo.CustomerTestPhones

GROUP BY PhoneNumber

HAVING COUNT(*) > 1;
GO


-- Confirm total records equal distinct phone numbers.
SELECT
    COUNT(*) AS TotalPhoneRecords,
    COUNT(DISTINCT PhoneNumber) AS UniquePhoneNumbers
FROM dbo.CustomerTestPhones;
GO


------------------------------------------------------------
-- STEP 7: VERIFY MULTIPLE NUMBERS PER CUSTOMER
------------------------------------------------------------

SELECT
    C.CustomerTestID,
    C.FirstName,
    C.LastName,
    COUNT(P.PhoneID) AS NumberOfPhoneNumbers

FROM dbo.CustomerTestData C

INNER JOIN dbo.CustomerTestPhones P
    ON C.CustomerTestID = P.CustomerTestID

GROUP BY
    C.CustomerTestID,
    C.FirstName,
    C.LastName

HAVING COUNT(P.PhoneID) > 1

ORDER BY C.CustomerTestID;
GO
