/* SQL to create the audit trigger for our EquipmentAudit table*/
CREATE OR ALTER TRIGGER dbo.trg_Equipment_Audit
ON dbo.Equipment
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.EquipmentAudit
    (
        OperationPerformed,
        EquipmentID,
        OldCategoryID,
        NewCategoryID,
        OldEquipmentName,
        NewEquipmentName,
        OldDailyRate,
        NewDailyRate,
        AuditTimestamp,
        LoginIdentity
    )
    SELECT
        CASE
            WHEN D.EquipmentID IS NULL THEN 'INSERT'
            WHEN I.EquipmentID IS NULL THEN 'DELETE'
            ELSE 'UPDATE'
        END AS OperationPerformed,

        COALESCE(I.EquipmentID, D.EquipmentID),

        D.CategoryID,
        I.CategoryID,

        D.EquipmentName,
        I.EquipmentName,

        D.DailyRate,
        I.DailyRate,

        SYSDATETIME(),
        ORIGINAL_LOGIN()

    FROM inserted I
    FULL OUTER JOIN deleted D
        ON I.EquipmentID = D.EquipmentID;
END;
GO
