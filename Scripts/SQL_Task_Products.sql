-- Execute SQL Task - Generate Products
-- Adapté au schéma: ProductID, ProductName, CategoryID, Brand, UnitPrice, CostPrice, SKU, Weight, IsActive, CreatedDate
USE RetailOLTP;

DECLARE @i INT = 1;
DECLARE @MaxProducts INT = 100;
DECLARE @SKU NVARCHAR(50);
DECLARE @ProductName NVARCHAR(255);
DECLARE @Brand NVARCHAR(100);
DECLARE @CategoryID INT;
DECLARE @UnitPrice DECIMAL(10,2);
DECLARE @CostPrice DECIMAL(10,2);
DECLARE @Weight DECIMAL(10,2);

PRINT '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';
PRINT 'Génération des Produits';
PRINT '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';

-- Table des catégories (IDs de 1 à 8)
DECLARE @Categories TABLE (CategoryID INT);
INSERT INTO @Categories VALUES (1), (2), (3), (4), (5), (6), (7), (8);

-- Marques tunisiennes et internationales
DECLARE @Brands TABLE (BrandName NVARCHAR(100));
INSERT INTO @Brands VALUES 
    ('Samsung'), ('LG'), ('Sony'), ('Apple'),
    ('Nike'), ('Adidas'), ('Puma'), ('Lacoste'),
    ('Delice'), ('Vitalait'), ('Sicam'), ('Yazaki'),
    ('Artisanat'), ('Craftsman'), ('Local Brand'), ('Premium');

-- Noms de produits par catégorie
DECLARE @ProductNames TABLE (ProductName NVARCHAR(255));
INSERT INTO @ProductNames VALUES 
    -- Electronics
    ('Laptop Professional'), ('Smartphone 5G'), ('Tablet 10 inch'), ('Wireless Headphones'),
    ('Smart TV 55 inch'), ('Digital Camera'), ('Gaming Console'), ('Bluetooth Speaker'),
    -- Clothing
    ('T-Shirt Cotton'), ('Jeans Slim Fit'), ('Running Shoes'), ('Winter Jacket'),
    ('Summer Dress'), ('Business Shirt'), ('Sneakers'), ('Casual Pants'),
    -- Food & Beverages
    ('Premium Coffee'), ('Green Tea'), ('Organic Pasta'), ('Basmati Rice'),
    ('Olive Oil Extra Virgin'), ('Honey Pure'), ('Mineral Water'), ('Energy Drink'),
    -- Home & Garden
    ('Office Chair Ergonomic'), ('Dining Table Wood'), ('LED Desk Lamp'), ('Sofa 3-Seater'),
    ('Kitchen Blender'), ('Vacuum Cleaner'), ('Air Purifier'), ('Wall Clock'),
    -- Sports
    ('Football Official Size'), ('Tennis Racket Pro'), ('Mountain Bicycle'), ('Yoga Mat Premium'),
    ('Dumbbells Set'), ('Treadmill'), ('Swimming Goggles'), ('Fitness Tracker'),
    -- Books & Media
    ('Bestseller Novel'), ('Tech Magazine'), ('Comic Book Collection'), ('Educational DVD'),
    ('Art Book'), ('Cookbook'), ('Biography'), ('Travel Guide'),
    -- Health & Beauty
    ('Shampoo Keratin'), ('Body Soap Natural'), ('Toothpaste Whitening'), ('Perfume Luxury'),
    ('Face Cream Anti-Aging'), ('Hair Dryer'), ('Electric Shaver'), ('Moisturizer'),
    -- Toys
    ('Building Blocks Set'), ('Board Game Classic'), ('Action Figure'), ('Doll House'),
    ('RC Car'), ('Puzzle 1000 pieces'), ('Educational Toy'), ('Stuffed Animal');

DECLARE @InsertedCount INT = 0;

WHILE @i <= @MaxProducts
BEGIN
    -- Générer un SKU unique
    SET @SKU = 'TN-' + RIGHT('00000' + CAST(@i AS VARCHAR), 5);
    
    -- ✅ Vérifier si le produit existe déjà
    IF NOT EXISTS (SELECT 1 FROM Products WHERE SKU = @SKU)
    BEGIN
        -- Sélectionner des valeurs aléatoires
        SELECT TOP 1 @ProductName = ProductName FROM @ProductNames ORDER BY NEWID();
        SELECT TOP 1 @Brand = BrandName FROM @Brands ORDER BY NEWID();
        SELECT TOP 1 @CategoryID = CategoryID FROM @Categories ORDER BY NEWID();
        
        -- Calculer les prix
        SET @CostPrice = CAST((ABS(CHECKSUM(NEWID())) % 900 + 50) AS DECIMAL(10,2)); -- Coût entre 50-950 TND
        SET @UnitPrice = CAST(@CostPrice * (1.3 + (ABS(CHECKSUM(NEWID())) % 70) / 100.0) AS DECIMAL(10,2)); -- Marge 30-100%
        
        -- Poids aléatoire entre 0.1 et 50 kg
        SET @Weight = CAST((ABS(CHECKSUM(NEWID())) % 4990 + 10) / 100.0 AS DECIMAL(10,2));
        
        -- Insérer le produit
        INSERT INTO Products (
            ProductName,
            CategoryID,
            Brand,
            UnitPrice,
            CostPrice,
            SKU,
            Weight,
            IsActive,
            CreatedDate
        )
        VALUES (
            @ProductName + ' ' + @SKU,
            @CategoryID,
            @Brand,
            @UnitPrice,
            @CostPrice,
            @SKU,
            @Weight,
            1, -- IsActive = true
            DATEADD(DAY, -ABS(CHECKSUM(NEWID())) % 365, GETDATE()) -- Date aléatoire dernière année
        );
        
        SET @InsertedCount = @InsertedCount + 1;
    END
    ELSE
    BEGIN
        PRINT '⚠ SKU ' + @SKU + ' existe déjà - ignoré';
    END
    
    SET @i = @i + 1;
END

PRINT '✓ Produits insérés: ' + CAST(@InsertedCount AS VARCHAR) + ' / ' + CAST(@MaxProducts AS VARCHAR);
PRINT '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';