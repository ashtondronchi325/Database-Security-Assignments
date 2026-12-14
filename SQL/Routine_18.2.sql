WITH RentalClassifications AS
(
    SELECT
        CASE
            WHEN ReturnDate IS NOT NULL
                 AND ReturnDate <= DueDate
                THEN 'Returned on Time'

            WHEN ReturnDate IS NOT NULL
                 AND ReturnDate > DueDate
                THEN 'Returned Late'

            WHEN ReturnDate IS NULL
                 AND DueDate < '2026-12-11'
                THEN 'Overdue'

            WHEN ReturnDate IS NULL
                THEN 'Open'
        END AS RentalStatus

    FROM Rentals
)
SELECT
    RentalStatus,
    COUNT(*) AS RentalCount
FROM RentalClassifications
GROUP BY RentalStatus
ORDER BY RentalStatus;
GO
