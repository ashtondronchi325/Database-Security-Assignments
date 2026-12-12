--Display of the audit results:

SELECT
    AuditID,
    OperationPerformed,
    EquipmentID,
    OldEquipmentName,
    NewEquipmentName,
    OldDailyRate,
    NewDailyRate,
    AuditTimestamp,
    LoginIdentity
FROM dbo.EquipmentAudit
WHERE
    OldEquipmentName LIKE 'AUDIT_TEST_EQUIPMENT_%'
    OR NewEquipmentName LIKE 'AUDIT_TEST_EQUIPMENT_%'
ORDER BY AuditID;
GO
