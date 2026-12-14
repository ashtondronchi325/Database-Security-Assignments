SELECT
    U.name AS DatabaseUser,
    R.name AS DatabaseRole
FROM sys.database_role_members DRM
INNER JOIN sys.database_principals R
    ON DRM.role_principal_id = R.principal_id
INNER JOIN sys.database_principals U
    ON DRM.member_principal_id = U.principal_id
WHERE U.name = 'RentalReportUser';
GO
