--Valid customer with no rental history:

EXEC dbo.usp_GetCustomerRentalHistory
    @CustomerID = 11;
GO
