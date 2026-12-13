/*Create a second database containing equipment maintenance records.
Use three-part object names to join maintenance data to the rental database. Report equipment with both rental 
and maintenance history. Avoid unintentionally multiplying maintenance or rental totals when equipment 
has multiple records in both sources.*/

/*
    Routine 21: Join Tables Across Databases

    Purpose:
        Create a second database containing equipment maintenance
        records and join its data to the Rentals database.

    Database Context:
        Rentals
        EquipmentMaintenance

    Dependencies:
        Rentals.dbo.Equipment
        Rentals.dbo.EquipmentCategories
        Rentals.dbo.Rentals
        Rentals.dbo.RentalItems

    Important Assumptions:
        - EquipmentID identifies the same equipment in both databases.
        - Maintenance records are stored separately from rental records.
        - Rental charges use historical AgreedDailyRate values.
        - Rental and maintenance totals are aggregated separately
          before joining to prevent duplicated totals.
        - Only equipment with both rental and maintenance history
          appears in the final report.

    Expected Results:
        1. A separate EquipmentMaintenance database.
        2. A MaintenanceRecords table with sample records.
        3. A report showing equipment with both rental and
           maintenance history, including their respective totals.

    Cleanup Instructions:
        No cleanup is required for normal execution.
        The maintenance database and its records are retained.

    Execution:
        Execute the entire script in SSMS.
*/


------------------------------------------------------------
-- STEP 1: CREATE THE SECOND DATABASE
------------------------------------------------------------

USE master;
GO

IF DB_ID('EquipmentMaintenance') IS NULL
BEGIN
    CREATE DATABASE EquipmentMaintenance;
END;
GO


------------------------------------------------------------
-- STEP 2: CREATE THE MAINTENANCE RECORDS TABLE
------------------------------------------------------------

USE EquipmentMaintenance;
GO

IF OBJECT_ID('dbo.MaintenanceRecords', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.MaintenanceRecords
    (
        MaintenanceID INT IDENTITY(1,1) PRIMARY KEY,
        EquipmentID INT NOT NULL,
        MaintenanceDate DATE NOT NULL,
        MaintenanceDescription VARCHAR(200) NOT NULL,
        MaintenanceCost DECIMAL(10,2) NOT NULL,

        CONSTRAINT CK_MaintenanceRecords_Cost
            CHECK (MaintenanceCost >= 0)
    );
END;
GO


------------------------------------------------------------
-- STEP 3: INSERT SAMPLE MAINTENANCE RECORDS
------------------------------------------------------------

-- Insert sample records only if the table is empty.
-- The first three equipment items are selected dynamically
-- from the existing Rentals database.

IF NOT EXISTS (SELECT 1 FROM dbo.MaintenanceRecords)
BEGIN

    INSERT INTO dbo.MaintenanceRecords
    (
        EquipmentID,
        MaintenanceDate,
        MaintenanceDescription,
        MaintenanceCost
    )

    SELECT
        E.EquipmentID,
        M.MaintenanceDate,
        M.MaintenanceDescription,
        M.MaintenanceCost

    FROM
    (
        SELECT TOP 3 EquipmentID
        FROM Rentals.dbo.Equipment
        ORDER BY EquipmentID
    ) E

    CROSS JOIN
    (
        VALUES
        (
            CAST('2026-10-15' AS DATE),
            'Routine inspection and cleaning',
            CAST(25.00 AS DECIMAL(10,2))
        ),
        (
            CAST('2026-11-15' AS DATE),
            'Replacement parts and servicing',
            CAST(45.00 AS DECIMAL(10,2))
        )
    ) M
    (
        MaintenanceDate,
        MaintenanceDescription,
        MaintenanceCost
    );

END;
GO


------------------------------------------------------------
-- STEP 4: DISPLAY THE MAINTENANCE RECORDS
------------------------------------------------------------

SELECT
    MaintenanceID,
    EquipmentID,
    MaintenanceDate,
    MaintenanceDescription,
    MaintenanceCost
FROM EquipmentMaintenance.dbo.MaintenanceRecords
ORDER BY EquipmentID, MaintenanceDate;
GO


------------------------------------------------------------
-- STEP 5: JOIN RENTAL AND MAINTENANCE DATA
------------------------------------------------------------

WITH RentalTotals AS
(
    SELECT
        RI.EquipmentID,
        COUNT(DISTINCT R.RentalID) AS RentalAppearances,

        SUM(
            RI.AgreedDailyRate *
            CASE
                WHEN DATEDIFF(DAY, R.StartDate, R.DueDate) < 1
                    THEN 1
                ELSE DATEDIFF(DAY, R.StartDate, R.DueDate)
            END
        ) AS TotalAgreedRentalCharges

    FROM Rentals.dbo.RentalItems RI

    INNER JOIN Rentals.dbo.Rentals R
        ON RI.RentalID = R.RentalID

    GROUP BY RI.EquipmentID
),

MaintenanceTotals AS
(
    SELECT
        EquipmentID,
        COUNT(*) AS MaintenanceRecordCount,
        SUM(MaintenanceCost) AS TotalMaintenanceCost

    FROM EquipmentMaintenance.dbo.MaintenanceRecords

    GROUP BY EquipmentID
)

SELECT
    E.EquipmentID,
    E.EquipmentName,
    EC.CategoryName,

    RT.RentalAppearances,
    RT.TotalAgreedRentalCharges,

    MT.MaintenanceRecordCount,
    MT.TotalMaintenanceCost

FROM Rentals.dbo.Equipment E

INNER JOIN Rentals.dbo.EquipmentCategories EC
    ON E.CategoryID = EC.CategoryID

INNER JOIN RentalTotals RT
    ON E.EquipmentID = RT.EquipmentID

INNER JOIN MaintenanceTotals MT
    ON E.EquipmentID = MT.EquipmentID

ORDER BY E.EquipmentName;

GO
