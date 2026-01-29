-- Connexion à votre serveur SQL
-- Exécutez ces requêtes de vérification :

USE RetailDW;
GO

-- Vérifier DimDate
SELECT 
    COUNT(*) AS TotalDates,
    MIN(FullDate) AS FirstDate,
    MAX(FullDate) AS LastDate
FROM DimDate;
-- Attendu : ~4000+ dates entre 2020 et 2030

-- Vérifier DimCustomer
SELECT 
    COUNT(*) AS TotalCustomers,
    COUNT(CASE WHEN IsCurrent = 1 THEN 1 END) AS ActiveCustomers
FROM DimCustomer;
-- Attendu : Au moins 5-100 clients

-- Vérifier DimProduct
SELECT 
    COUNT(*) AS TotalProducts,
    COUNT(DISTINCT CategoryName) AS Categories
FROM DimProduct
WHERE IsCurrent = 1;
-- Attendu : Au moins 8-50 produits, 3-8 catégories

-- Vérifier FactSales (TABLE PRINCIPALE)
SELECT 
    COUNT(*) AS TotalSales,
    COUNT(DISTINCT OrderID) AS TotalOrders,
    SUM(TotalRevenue) AS TotalRevenue,
    SUM(TotalCost) AS TotalCost,
    SUM(GrossProfit) AS TotalProfit,
    MIN(OrderDateKey) AS FirstSale,
    MAX(OrderDateKey) AS LastSale
FROM FactSales;
-- Attendu : Au moins 100-1000+ ventes

-- Vérifier la période de données
SELECT 
    YEAR(d.FullDate) AS Year,
    COUNT(f.SalesKey) AS SalesCount,
    SUM(f.TotalRevenue) AS Revenue
FROM FactSales f
INNER JOIN DimDate d ON f.OrderDateKey = d.DateKey
GROUP BY YEAR(d.FullDate)
ORDER BY Year;
-- Attendu : Données sur 1-3 ans minimum