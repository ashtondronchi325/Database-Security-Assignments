-- Allow the role to read the reporting view.
GRANT SELECT
ON OBJECT::dbo.vw_RentalReporting
TO RentalReportRole;
GO

-- Prevent modifications to underlying tables.
DENY INSERT, UPDATE, DELETE
ON OBJECT::dbo.Customers
TO RentalReportRole;

DENY INSERT, UPDATE, DELETE
ON OBJECT::dbo.Rentals
TO RentalReportRole;

DENY INSERT, UPDATE, DELETE
ON OBJECT::dbo.RentalItems
TO RentalReportRole;

DENY INSERT, UPDATE, DELETE
ON OBJECT::dbo.Equipment
TO RentalReportRole;

DENY INSERT, UPDATE, DELETE
ON OBJECT::dbo.EquipmentCategories
TO RentalReportRole;
GO
