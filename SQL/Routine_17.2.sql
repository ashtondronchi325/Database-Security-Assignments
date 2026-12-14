-- Create the custom database role if it does not exist.
IF DATABASE_PRINCIPAL_ID('RentalReportRole') IS NULL
BEGIN
    CREATE ROLE RentalReportRole;
END;
GO

-- Create the restricted database user if it does not exist.
IF DATABASE_PRINCIPAL_ID('RentalReportUser') IS NULL
BEGIN
    CREATE USER RentalReportUser WITHOUT LOGIN;
END;
GO

-- Add the user to the custom role if not already a member.
IF NOT EXISTS
(
    SELECT 1
    FROM sys.database_role_members DRM
    INNER JOIN sys.database_principals R
        ON DRM.role_principal_id = R.principal_id
    INNER JOIN sys.database_principals U
        ON DRM.member_principal_id = U.principal_id
    WHERE R.name = 'RentalReportRole'
      AND U.name = 'RentalReportUser'
)
BEGIN
    ALTER ROLE RentalReportRole
        ADD MEMBER RentalReportUser;
END;
GO
