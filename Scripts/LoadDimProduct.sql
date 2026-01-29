INSERT INTO DimProduct (ProductID, ProductName, CategoryName, UnitPrice, CostPrice)
SELECT p.ProductID, p.ProductName, c.CategoryName, p.UnitPrice, p.CostPrice
FROM RetailOLTP.dbo.Products p
JOIN RetailOLTP.dbo.Categories c ON p.CategoryID = c.CategoryID;