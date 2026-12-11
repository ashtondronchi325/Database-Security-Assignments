/*The purpose of this routine is to verify our tables' information as per the competencies 
of our assignment*/

/* =============================================
   VERIFY INITIAL DATA COUNTS
   ============================================= */

SELECT 'Customers' AS TableName, COUNT(*) AS TotalRecords
FROM Customers

UNION ALL

SELECT 'EquipmentCategories', COUNT(*)
FROM EquipmentCategories

UNION ALL

SELECT 'Equipment', COUNT(*)
FROM Equipment

UNION ALL

SELECT 'Rentals', COUNT(*)
FROM Rentals

UNION ALL

SELECT 'RentalItems', COUNT(*)
FROM RentalItems;


/* =============================================
   CUSTOMERS WITHOUT RENTALS
   ============================================= */

SELECT
    C.CustomerID,
    C.FName,
    C.LName
FROM Customers C
LEFT JOIN Rentals R
    ON C.CustomerID = R.CustomerID
WHERE R.RentalID IS NULL;


/* =============================================
   EQUIPMENT NEVER RENTED
   ============================================= */

SELECT
    E.EquipmentID,
    E.EquipmentName
FROM Equipment E
LEFT JOIN RentalItems RI
    ON E.EquipmentID = RI.EquipmentID
WHERE RI.RentalItemID IS NULL;


/* =============================================
   OVERDUE RENTALS
   Fixed reference date: December 11, 2026
   ============================================= */

SELECT
    RentalID,
    CustomerID,
    StartDate,
    DueDate,
    ReturnDate
FROM Rentals
WHERE ReturnDate IS NULL
    AND DueDate < '2026-12-11';


/* =============================================
   AGREED RENTAL CHARGES
   ============================================= */

SELECT
    R.RentalID,
    RI.EquipmentID,
    R.StartDate,
    R.DueDate,
    RI.AgreedDailyRate,

    CASE
        WHEN DATEDIFF(DAY, R.StartDate, R.DueDate) < 1
            THEN 1
        ELSE DATEDIFF(DAY, R.StartDate, R.DueDate)
    END AS BillableDays,

    RI.AgreedDailyRate *
    CASE
        WHEN DATEDIFF(DAY, R.StartDate, R.DueDate) < 1
            THEN 1
        ELSE DATEDIFF(DAY, R.StartDate, R.DueDate)
    END AS AgreedCharge

FROM Rentals R
INNER JOIN RentalItems RI
    ON R.RentalID = RI.RentalID
ORDER BY R.RentalID, RI.EquipmentID;

GO
