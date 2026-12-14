/*Display equipment that has never appeared in a rental. Include equipment name, category, and current daily rate.*/

/*
=========================================================
Routine 03: Identify Equipment Never Rented

Purpose:
Display equipment that has never been included in a
rental. Include the equipment name, category name,
and current daily rate.

Database Context:
Requires the equipment rental database.

Dependencies:
- Equipment
- EquipmentCategories
- RentalItems

Important Assumptions:
- Each Equipment record represents one physical item.
- RentalItems records equipment associated with rentals.
- Equipment without a matching RentalItems record
  has never been rented.
- Current rates are retrieved from Equipment.DailyRate.

Expected Results:
- Only equipment that has never appeared in a rental
  is displayed.
- Results include equipment name, category, and
  current daily rate.
- Equipment that has been rented at least once
  is excluded.

Cleanup Instructions:
No cleanup required. This routine only retrieves data.

Execution:
Run the complete SELECT statement in SQL Server
Management Studio.

=========================================================
*/

SELECT
    E.EquipmentName,
    EC.CategoryName,
    E.DailyRate
FROM Equipment E
INNER JOIN EquipmentCategories EC
    ON E.CategoryID = EC.CategoryID
WHERE NOT EXISTS
(
    SELECT *
    FROM RentalItems RI
    WHERE RI.EquipmentID = E.EquipmentID
)
ORDER BY EC.CategoryName, E.EquipmentName;

GO
