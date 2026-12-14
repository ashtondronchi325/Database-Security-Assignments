/*Display each category’s equipment count and average current daily rate. Sort by average rate from highest to lowest.*/
/*
=========================================================
Routine 04: Summarize Equipment Categories

Purpose:
Display each equipment category's total equipment count
and average current daily rate.

Database Context:
Requires the equipment rental database.

Dependencies:
- Equipment
- EquipmentCategories

Important Assumptions:
- Each Equipment record represents one physical item.
- Current daily rates are stored in Equipment.DailyRate.
- Equipment is associated with a category through CategoryID.
- Average rates are calculated using current rates,
  not historical agreed rental rates.

Expected Results:
- Each equipment category is displayed once.
- EquipmentCount shows the number of physical items
  assigned to each category.
- AverageDailyRate shows the average current daily rate.
- Results are sorted by average daily rate from
  highest to lowest.

Cleanup Instructions:
No cleanup required. This routine only retrieves data.

Execution:
Run the complete SELECT statement in SQL Server
Management Studio.

=========================================================
*/

SELECT
    EC.CategoryName,
    COUNT(E.EquipmentID) AS EquipmentCount,
    AVG(E.DailyRate) AS AverageDailyRate
FROM EquipmentCategories EC
INNER JOIN Equipment E
    ON EC.CategoryID = E.CategoryID
GROUP BY
    EC.CategoryID,
    EC.CategoryName
ORDER BY
    AverageDailyRate DESC;

GO
