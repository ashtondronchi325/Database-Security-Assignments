/*Increase current daily rates for equipment in one category by 8%. Show affected records before and after 
the update. Demonstrate that previously recorded RentalItems rates remain unchanged.*/

/*
=========================================================
Routine 08: Update Current Rental Rates

Purpose:
Increase the current daily rates of all equipment
belonging to the Outdoor Recreation category by 8%.

Display affected equipment records before and after
the update and demonstrate that historical agreed
rental rates remain unchanged.

Database Context:
Requires the equipment rental database.

Dependencies:
- EquipmentCategories
- Equipment
- RentalItems

Important Assumptions:
- The Outdoor Recreation category was created in Routine 07.
- All equipment belonging to this category receives
  an 8% increase.
- Updated rates are rounded to two decimal places.
- Current rates are stored in Equipment.DailyRate.
- Historical agreed rates are stored independently
  in RentalItems.AgreedDailyRate.
- The update is intended to be executed once.

Expected Results:
- All equipment in Outdoor Recreation receives an 8%
  increase in its current daily rate.
- Before-and-after records are displayed.
- Previously recorded RentalItems rates remain unchanged.
- Equipment in other categories is unaffected.

Cleanup Instructions:
WARNING: DATA MODIFICATION
This routine permanently updates Equipment.DailyRate.
It does not modify historical RentalItems rates.
Running the update repeatedly will compound the increase.
Restore original rates manually if necessary.

Execution:
Run the complete script in SQL Server Management Studio.
Requires successful execution of Routine 07.

=========================================================
*/

DECLARE @CategoryName VARCHAR(50) = 'Outdoor Recreation';

-- Verify that the category exists.
IF NOT EXISTS
(
    SELECT 1
    FROM EquipmentCategories
    WHERE CategoryName = @CategoryName
)
BEGIN
    THROW 50001, 'The specified equipment category does not exist.', 1;
END;


-- 1. Display affected equipment BEFORE the update.
SELECT
    EC.CategoryName,
    E.EquipmentID,
    E.EquipmentName,
    E.DailyRate AS OriginalDailyRate
FROM Equipment E
INNER JOIN EquipmentCategories EC
    ON E.CategoryID = EC.CategoryID
WHERE EC.CategoryName = @CategoryName
ORDER BY E.EquipmentName;


-- 2. Increase current daily rates by 8%.
UPDATE E
SET E.DailyRate =
    CAST(ROUND(E.DailyRate * 1.08, 2) AS DECIMAL(10,2))
FROM Equipment E
INNER JOIN EquipmentCategories EC
    ON E.CategoryID = EC.CategoryID
WHERE EC.CategoryName = @CategoryName;


-- 3. Display affected equipment AFTER the update.
SELECT
    EC.CategoryName,
    E.EquipmentID,
    E.EquipmentName,
    E.DailyRate AS UpdatedDailyRate
FROM Equipment E
INNER JOIN EquipmentCategories EC
    ON E.CategoryID = EC.CategoryID
WHERE EC.CategoryName = @CategoryName
ORDER BY E.EquipmentName;


-- 4. Compare current rates against historical agreed rates.
SELECT
    E.EquipmentName,
    E.DailyRate AS CurrentDailyRate,
    RI.AgreedDailyRate AS HistoricalAgreedRate,
    CASE
        WHEN E.DailyRate <> RI.AgreedDailyRate
            THEN 'Historical rate unchanged'
        ELSE 'Rates currently match'
    END AS RateComparison
FROM Equipment E
INNER JOIN EquipmentCategories EC
    ON E.CategoryID = EC.CategoryID
INNER JOIN RentalItems RI
    ON E.EquipmentID = RI.EquipmentID
WHERE EC.CategoryName = @CategoryName
ORDER BY E.EquipmentName;

GO
