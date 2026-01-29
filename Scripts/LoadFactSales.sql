INSERT INTO FactSales (OrderDateKey, CustomerKey, ProductKey, OrderID, Quantity, UnitPrice, TotalRevenue, TotalCost)
SELECT 
    CAST(FORMAT(o.OrderDate, 'yyyyMMdd') AS INT),
    dc.CustomerKey,
    dp.ProductKey,
    o.OrderID,
    od.Quantity,
    od.UnitPrice,
    od.LineTotal,
    od.Quantity * dp.CostPrice
FROM RetailOLTP.dbo.Orders o
JOIN RetailOLTP.dbo.OrderDetails od ON o.OrderID = od.OrderID
JOIN DimCustomer dc ON o.CustomerID = dc.CustomerID
JOIN DimProduct dp ON od.ProductID = dp.ProductID;