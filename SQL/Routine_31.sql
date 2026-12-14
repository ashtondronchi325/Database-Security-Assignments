/*Identify equipment with a current daily rate above the average rate within its own category.
Use a correlated subquery and include equipment name, category, current rate, and category average.*/

/*
============================================================
Routine 31: Identify Equipment Above Its Category Average
============================================================

Purpose:
    Identify equipment with a current daily rate above
    the average rate within its own category.

Database Context:
    Rentals

Dependencies:
    Equipment
    EquipmentCategories

Important Assumptions:
    - Equipment.DailyRate represents the current daily rate.
    - Category averages include all equipment in the
      corresponding category.
    - Only equipment above its category average is returned.

Expected Results:
    Equipment name, category, current daily rate,
    and category average.

Cleanup Instructions:
    None. This query does not modify database records.

Execution:
    Execute the query in the Rentals database.
============================================================
*/

USE Rentals;
GO

SELECT
    E.EquipmentName,
    EC.CategoryName,
    E.DailyRate AS CurrentDailyRate,

    (
        SELECT AVG(E2.DailyRate)
        FROM dbo.Equipment E2
        WHERE E2.CategoryID = E.CategoryID
    ) AS CategoryAverageRate

FROM dbo.Equipment E
INNER JOIN dbo.EquipmentCategories EC
    ON E.CategoryID = EC.CategoryID

WHERE E.DailyRate >
    (
        SELECT AVG(E2.DailyRate)
        FROM dbo.Equipment E2
        WHERE E2.CategoryID = E.CategoryID
    )

ORDER BY
    EC.CategoryName,
    E.DailyRate DESC,
    E.EquipmentName;
GO
