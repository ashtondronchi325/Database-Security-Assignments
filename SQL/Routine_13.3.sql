--Demonstration of INSERT, UPDATE and DELETE within our audit trigger

-- Select an existing category for the test equipment.
DECLARE @TestCategoryID INT;

SELECT TOP (1)
    @TestCategoryID = CategoryID
FROM dbo.EquipmentCategories
ORDER BY CategoryID;

IF @TestCategoryID IS NULL
BEGIN
    THROW 50001, 'No equipment category exists for the audit test.', 1;
END;


-- =========================================
-- TEST 1: INSERT TWO EQUIPMENT RECORDS
-- =========================================

INSERT INTO dbo.Equipment
(
    CategoryID,
    EquipmentName,
    DailyRate
)
VALUES
    (@TestCategoryID, 'AUDIT_TEST_EQUIPMENT_1', 25.00),
    (@TestCategoryID, 'AUDIT_TEST_EQUIPMENT_2', 40.00);


-- =========================================
-- TEST 2: UPDATE BOTH RECORDS
-- =========================================

UPDATE dbo.Equipment
SET DailyRate = DailyRate + 10.00
WHERE EquipmentName IN
(
    'AUDIT_TEST_EQUIPMENT_1',
    'AUDIT_TEST_EQUIPMENT_2'
);


-- =========================================
-- TEST 3: DELETE BOTH RECORDS
-- =========================================

DELETE FROM dbo.Equipment
WHERE EquipmentName IN
(
    'AUDIT_TEST_EQUIPMENT_1',
    'AUDIT_TEST_EQUIPMENT_2'
);
GO
