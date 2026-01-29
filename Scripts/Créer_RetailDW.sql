USE master;
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = 'RetailDW')
    DROP DATABASE RetailDW;
GO

DECLARE @DataPath NVARCHAR(512);
SELECT @DataPath = CAST(SERVERPROPERTY('InstanceDefaultDataPath') AS NVARCHAR(512));

DECLARE @SQL NVARCHAR(MAX) = N'
CREATE DATABASE RetailDW
ON PRIMARY (NAME = RetailDW_Data, FILENAME = ''' + @DataPath + N'RetailDW.mdf'', SIZE = 300MB);';
EXEC sp_executesql @SQL;
GO

USE RetailDW;
GO

-- Dimensions
CREATE TABLE DimDate (
    DateKey INT PRIMARY KEY,
    FullDate DATE,
    Year INT,
    MonthNumber INT,
    MonthName NVARCHAR(10),
    Quarter INT,
    DayName NVARCHAR(10)
);

CREATE TABLE DimCustomer (
    CustomerKey INT IDENTITY PRIMARY KEY,
    CustomerID INT,
    CustomerType NVARCHAR(10),
    CompanyName NVARCHAR(200),
    FirstName NVARCHAR(50),
    LastName NVARCHAR(50),
    City NVARCHAR(50),
    CustomerSegment NVARCHAR(50),
    IsCurrent BIT DEFAULT 1
);

CREATE TABLE DimProduct (
    ProductKey INT IDENTITY PRIMARY KEY,
    ProductID INT,
    ProductName NVARCHAR(200),
    CategoryName NVARCHAR(100),
    UnitPrice DECIMAL(10,2),
    CostPrice DECIMAL(10,2),
    IsCurrent BIT DEFAULT 1
);

-- Fact
CREATE TABLE FactSales (
    SalesKey BIGINT IDENTITY PRIMARY KEY,
    OrderDateKey INT,
    CustomerKey INT,
    ProductKey INT,
    OrderID INT,
    Quantity INT,
    UnitPrice DECIMAL(10,2),
    TotalRevenue DECIMAL(10,2),
    TotalCost DECIMAL(10,2),
    GrossProfit AS (TotalRevenue - TotalCost)
);

PRINT '✓ RetailDW créé';
GO