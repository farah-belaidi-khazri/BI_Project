-- Execute SQL Task - ATTENTION: Script long!
USE RetailOLTP;

DECLARE @OrderID INT = 1;
DECLARE @CustomerID INT;
DECLARE @OrderDate DATETIME;
DECLARE @NumItems INT;
DECLARE @ProductID INT;
DECLARE @Qty INT;
DECLARE @UnitPrice DECIMAL(10,2);
DECLARE @Total DECIMAL(10,2);
DECLARE @Tax DECIMAL(10,2);
DECLARE @Shipping DECIMAL(10,2);
DECLARE @OrderDetailID INT = 1;

PRINT 'Génération de 50,000 commandes...';

WHILE @OrderID <= 50000
BEGIN
    -- Date aléatoire entre 2022 et 2024
    SET @OrderDate = DATEADD(DAY, 
        -ABS(CHECKSUM(NEWID()) % 1095), 
        GETDATE()
    );
    
    -- Client aléatoire
    SET @CustomerID = (SELECT TOP 1 CustomerID FROM dbo.Customers ORDER BY NEWID());
    
    -- Nombre d'items (1-5)
    SET @NumItems = (ABS(CHECKSUM(NEWID()) % 5) + 1);
    SET @Total = 0;
    
    -- Créer l'order
    INSERT INTO dbo.Orders (CustomerID, OrderDate, ShipDate, DeliveryDate, OrderStatus, ShippingMethodID, TotalAmount, DiscountAmount, TaxAmount, ShippingCost)
    VALUES (@CustomerID, @OrderDate, NULL, NULL, 'Pending', 1, 0, 0, 0, 0);
    
    -- Order details
    DECLARE @ItemCount INT = 0;
    WHILE @ItemCount < @NumItems
    BEGIN
        SET @ProductID = (SELECT TOP 1 ProductID FROM dbo.Products WHERE IsActive = 1 ORDER BY NEWID());
        SET @UnitPrice = (SELECT UnitPrice FROM dbo.Products WHERE ProductID = @ProductID);
        SET @Qty = (ABS(CHECKSUM(NEWID()) % 3) + 1);
        
        INSERT INTO dbo.OrderDetails (OrderID, ProductID, Quantity, UnitPrice, Discount, LineTotal)
        VALUES (@OrderID, @ProductID, @Qty, @UnitPrice, 0, @Qty * @UnitPrice);
        
        SET @Total = @Total + (@Qty * @UnitPrice);
        SET @ItemCount = @ItemCount + 1;
    END
    
    -- Update order totals
    SET @Tax = @Total * 0.19;
    SET @Shipping = CASE WHEN @Total > 100 THEN 0 ELSE 10 END;
    
    UPDATE dbo.Orders 
    SET TotalAmount = @Total,
        TaxAmount = @Tax,
        ShippingCost = @Shipping,
        ShipDate = DATEADD(DAY, 2, @OrderDate),
        DeliveryDate = DATEADD(DAY, 5, @OrderDate),
        OrderStatus = CASE WHEN ABS(CHECKSUM(NEWID()) % 10) = 0 THEN 'Cancelled' ELSE 'Delivered' END
    WHERE OrderID = @OrderID;
    
    SET @OrderID = @OrderID + 1;
    
    IF @OrderID % 5000 = 0
        PRINT '  ... ' + CAST(@OrderID AS VARCHAR) + '/50000';
END

PRINT '✓ 50,000 commandes créées';