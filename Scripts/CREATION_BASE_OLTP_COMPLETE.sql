-- ============================================
-- CRÉATION BASE OLTP COMPLÈTE
-- ============================================

USE master;
GO

-- Supprimer si existe
IF EXISTS (SELECT name FROM sys.databases WHERE name = 'RetailOLTP')
BEGIN
    ALTER DATABASE RetailOLTP SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE RetailOLTP;
END
GO

-- Créer avec chemin automatique
DECLARE @DataPath NVARCHAR(512);
SELECT @DataPath = CAST(SERVERPROPERTY('InstanceDefaultDataPath') AS NVARCHAR(512));

DECLARE @SQL NVARCHAR(MAX) = N'
CREATE DATABASE RetailOLTP
ON PRIMARY (
    NAME = RetailOLTP_Data,
    FILENAME = ''' + @DataPath + N'RetailOLTP.mdf'',
    SIZE = 200MB,
    FILEGROWTH = 50MB
)
LOG ON (
    NAME = RetailOLTP_Log,
    FILENAME = ''' + @DataPath + N'RetailOLTP_Log.ldf'',
    SIZE = 100MB,
    FILEGROWTH = 25MB
);';

EXEC sp_executesql @SQL;
GO

USE RetailOLTP;
GO

PRINT '✓ Base RetailOLTP créée';

-- ============================================
-- TABLES PRINCIPALES
-- ============================================

-- Categories
CREATE TABLE dbo.Categories (
    CategoryID INT PRIMARY KEY IDENTITY(1,1),
    CategoryName NVARCHAR(100) NOT NULL,
    ParentCategoryID INT NULL,
    CreatedDate DATETIME DEFAULT GETDATE()
);

-- Customers
CREATE TABLE dbo.Customers (
    CustomerID INT PRIMARY KEY IDENTITY(1,1),
    CustomerType NVARCHAR(10) DEFAULT 'B2C', -- B2B ou B2C
    CompanyName NVARCHAR(200) NULL,
    FirstName NVARCHAR(50) NULL,
    LastName NVARCHAR(50) NULL,
    Email NVARCHAR(100),
    Phone NVARCHAR(20),
    DateOfBirth DATE NULL,
    Gender NVARCHAR(10) NULL,
    RegistrationDate DATETIME DEFAULT GETDATE(),
    CustomerSegment NVARCHAR(50),
    City NVARCHAR(50),
    State NVARCHAR(50),
    Country NVARCHAR(50) DEFAULT 'Tunisia',
    PostalCode NVARCHAR(20),
    IsActive BIT DEFAULT 1,
    CreatedDate DATETIME DEFAULT GETDATE()
);

-- Products
CREATE TABLE dbo.Products (
    ProductID INT PRIMARY KEY IDENTITY(1,1),
    ProductName NVARCHAR(200) NOT NULL,
    CategoryID INT NOT NULL,
    Brand NVARCHAR(100),
    UnitPrice DECIMAL(10,2) NOT NULL,
    CostPrice DECIMAL(10,2) NOT NULL,
    SKU NVARCHAR(50) UNIQUE NOT NULL,
    Weight DECIMAL(10,2),
    IsActive BIT DEFAULT 1,
    CreatedDate DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (CategoryID) REFERENCES dbo.Categories(CategoryID)
);

-- Warehouses
CREATE TABLE dbo.Warehouses (
    WarehouseID INT PRIMARY KEY IDENTITY(1,1),
    WarehouseName NVARCHAR(100) NOT NULL,
    City NVARCHAR(50),
    Country NVARCHAR(50) DEFAULT 'Tunisia',
    IsActive BIT DEFAULT 1
);

-- ShippingMethods
CREATE TABLE dbo.ShippingMethods (
    ShippingMethodID INT PRIMARY KEY IDENTITY(1,1),
    MethodName NVARCHAR(100) NOT NULL,
    BaseCost DECIMAL(10,2),
    EstimatedDays INT,
    IsActive BIT DEFAULT 1
);

-- Orders
CREATE TABLE dbo.Orders (
    OrderID INT PRIMARY KEY IDENTITY(1,1),
    CustomerID INT NOT NULL,
    OrderDate DATETIME NOT NULL DEFAULT GETDATE(),
    ShipDate DATETIME,
    DeliveryDate DATETIME,
    OrderStatus NVARCHAR(50) NOT NULL,
    ShippingMethodID INT,
    TotalAmount DECIMAL(10,2) NOT NULL,
    DiscountAmount DECIMAL(10,2) DEFAULT 0,
    TaxAmount DECIMAL(10,2) DEFAULT 0,
    ShippingCost DECIMAL(10,2) DEFAULT 0,
    CreatedDate DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (CustomerID) REFERENCES dbo.Customers(CustomerID),
    FOREIGN KEY (ShippingMethodID) REFERENCES dbo.ShippingMethods(ShippingMethodID)
);

-- OrderDetails
CREATE TABLE dbo.OrderDetails (
    OrderDetailID INT PRIMARY KEY IDENTITY(1,1),
    OrderID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,
    Discount DECIMAL(5,2) DEFAULT 0,
    LineTotal DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (OrderID) REFERENCES dbo.Orders(OrderID),
    FOREIGN KEY (ProductID) REFERENCES dbo.Products(ProductID)
);

-- Inventory
CREATE TABLE dbo.Inventory (
    InventoryID INT PRIMARY KEY IDENTITY(1,1),
    ProductID INT NOT NULL,
    WarehouseID INT NOT NULL,
    QuantityOnHand INT NOT NULL DEFAULT 0,
    ReorderLevel INT NOT NULL DEFAULT 0,
    ReorderQuantity INT NOT NULL DEFAULT 0,
    LastRestockDate DATE,
    FOREIGN KEY (ProductID) REFERENCES dbo.Products(ProductID),
    FOREIGN KEY (WarehouseID) REFERENCES dbo.Warehouses(WarehouseID)
);

-- Table pour les entreprises sources (data.gov.tn)
CREATE TABLE dbo.EntreprisesSource (
    EntrepriseID INT PRIMARY KEY IDENTITY(1,1),
    NomEntreprise NVARCHAR(200),
    Ville NVARCHAR(100),
    Adresse NVARCHAR(500),
    Telephone NVARCHAR(50),
    Secteur NVARCHAR(100),
    Source NVARCHAR(50) DEFAULT 'data.gov.tn',
    ImportDate DATETIME DEFAULT GETDATE()
);

PRINT '✓ Tables créées';

-- ============================================
-- DONNÉES DE RÉFÉRENCE
-- ============================================

-- Warehouses
INSERT INTO dbo.Warehouses (WarehouseName, City) VALUES
('Entrepôt Tunis Nord', 'Tunis'),
('Entrepôt Sfax', 'Sfax'),
('Entrepôt Sousse', 'Sousse');

-- ShippingMethods
INSERT INTO dbo.ShippingMethods (MethodName, BaseCost, EstimatedDays) VALUES
('Standard', 10.00, 5),
('Express', 20.00, 2),
('Gratuit', 0.00, 7);

-- Categories par défaut
INSERT INTO dbo.Categories (CategoryName) VALUES
('Alimentaire'),
('Textile'),
('Électronique'),
('Artisanat'),
('Hygiène');

PRINT '✓ Données de référence insérées';

-- ============================================
-- INDEX DE PERFORMANCE
-- ============================================

CREATE INDEX IX_Orders_CustomerDate ON dbo.Orders(CustomerID, OrderDate);
CREATE INDEX IX_OrderDetails_Order ON dbo.OrderDetails(OrderID);
CREATE INDEX IX_OrderDetails_Product ON dbo.OrderDetails(ProductID);
CREATE INDEX IX_Customers_City ON dbo.Customers(City);
CREATE INDEX IX_Products_Category ON dbo.Products(CategoryID);

PRINT '✓ Index créés';

-- ============================================
-- VÉRIFICATION
-- ============================================

SELECT 
    'Categories' AS TableName, COUNT(*) AS [RowCount]  FROM dbo.Categories
UNION ALL SELECT 'Warehouses', COUNT(*) FROM dbo.Warehouses
UNION ALL SELECT 'ShippingMethods', COUNT(*) FROM dbo.ShippingMethods;

PRINT '';
PRINT '✅ BASE RetailOLTP PRÊTE POUR SSIS!';
GO