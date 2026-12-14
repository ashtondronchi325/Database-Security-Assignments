/*Create a database user and a custom role that can read a reporting view but cannot modify the underlying tables.
Assign the user to the role. Demonstrate an allowed query and a denied modification using that user’s 
security context. Include the SQL used to create the reporting view.*/


/*
=========================================================
Routine 17: Implement Restricted Database Access

Purpose:
Create a reporting view and a custom database role
that permits a designated user to read reporting data
without modifying the underlying tables.

Database Context:
Execute within the Rentals database.

Dependencies:
- Customers
- Rentals
- RentalItems
- Equipment
- EquipmentCategories

Important Assumptions:
- The reporting view is owned by dbo.
- The user will access reporting data through the view.
- The user will not receive direct table modification
  permissions.
- A database user WITHOUT LOGIN is used for testing
  through EXECUTE AS USER.

Expected Results:
- RentalReportRole is created.
- RentalReportUser is created and assigned to the role.
- The user can SELECT from the reporting view.
- The user cannot INSERT, UPDATE, or DELETE records
  in the underlying tables.

Cleanup Instructions:
The role, user, and view remain in the database.
They can be removed intentionally using DROP statements
after the assignment demonstration.

=========================================================
*/

USE Rentals;
GO

CREATE OR ALTER VIEW dbo.vw_RentalReporting
AS
SELECT
    C.CustomerID,
    CONCAT(C.FName, ' ', C.LName) AS CustomerName,
    R.RentalID,
    R.StartDate,
    R.DueDate,
    R.ReturnDate,
    E.EquipmentID,
    E.EquipmentName,
    EC.CategoryName,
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
    END AS AgreedRentalCharge

FROM dbo.Customers C
INNER JOIN dbo.Rentals R
    ON C.CustomerID = R.CustomerID
INNER JOIN dbo.RentalItems RI
    ON R.RentalID = RI.RentalID
INNER JOIN dbo.Equipment E
    ON RI.EquipmentID = E.EquipmentID
INNER JOIN dbo.EquipmentCategories EC
    ON E.CategoryID = EC.CategoryID;
GO
