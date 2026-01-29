INSERT INTO DimCustomer (CustomerID, CustomerType, CompanyName, FirstName, LastName, City, CustomerSegment)
SELECT CustomerID, CustomerType, CompanyName, FirstName, LastName, City, CustomerSegment
FROM RetailOLTP.dbo.Customers;