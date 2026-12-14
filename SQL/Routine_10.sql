/*Display the three equipment items with the highest total agreed rental charges. Include equipment name, 
category, number of rental appearances, and total charges. Use a secondary sort to make the result deterministic 
when totals tie.*/

/*
=========================================================
Routine 10: Identify the Highest-Earning Equipment

Purpose:
Display the three equipment items that generated the
highest total agreed rental charges.

Database Context:
Requires the equipment rental database.

Dependencies:
- Equipment
- EquipmentCategories
- RentalItems
- Rentals

Important Assumptions:
- Historical agreed rates are stored in RentalItems.
- Each RentalItems record represents one equipment
  appearance in a rental.
- Billable days use StartDate and DueDate, with a
  minimum of one billable day.
- Total charges are calculated using the historical
  agreed rate multiplied by billable rental days.
- Equipment that has never been rented is excluded.
- EquipmentName and EquipmentID provide deterministic
  secondary sorting when totals tie.

Expected Results:
- The three equipment items with the highest total
  agreed rental charges are displayed.
- Each item includes its name, category, rental
  appearance count, and total agreed charges.
- Tied totals are sorted consistently.

Cleanup Instructions:
No cleanup required. This routine only retrieves data.

Execution:
Run the complete SELECT statement in SQL Server
Management Studio.

=========================================================
*/

SELECT TOP 3
    E.EquipmentName,
    EC.CategoryName,
    COUNT(RI.RentalItemID) AS RentalAppearances,

    SUM(
        RI.AgreedDailyRate *
        CASE
            WHEN DATEDIFF(DAY, R.StartDate, R.DueDate) < 1
                THEN 1
            ELSE DATEDIFF(DAY, R.StartDate, R.DueDate)
        END
    ) AS TotalAgreedCharges

FROM Equipment E
INNER JOIN EquipmentCategories EC
    ON E.CategoryID = EC.CategoryID
INNER JOIN RentalItems RI
    ON E.EquipmentID = RI.EquipmentID
INNER JOIN Rentals R
    ON RI.RentalID = R.RentalID

GROUP BY
    E.EquipmentID,
    E.EquipmentName,
    EC.CategoryName

ORDER BY
    TotalAgreedCharges DESC,
    E.EquipmentName ASC,
    E.EquipmentID ASC;

GO
