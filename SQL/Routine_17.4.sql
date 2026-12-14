-- Switch to the restricted user's security context.
EXECUTE AS USER = 'RentalReportUser';

-- This SELECT should succeed.
SELECT *
FROM dbo.vw_RentalReporting
ORDER BY CustomerName, RentalID;

-- Return to the original security context.
REVERT;
GO
