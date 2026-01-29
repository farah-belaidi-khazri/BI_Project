-- Générer 10,000 clients B2C
DECLARE @i INT = 1;
DECLARE @Villes TABLE (Ville NVARCHAR(50));
INSERT INTO @Villes VALUES ('Tunis'),('Sfax'),('Sousse'),('Ariana'),('Nabeul'),('Bizerte');

WHILE @i <= 10000
BEGIN
    INSERT INTO dbo.Customers (
        CustomerType, FirstName, LastName, Email, Phone, 
        City, Country, CustomerSegment, RegistrationDate
    )
    VALUES (
        'B2C',
        'Client' + CAST(@i AS VARCHAR),
        'Test' + CAST(@i AS VARCHAR),
        'client' + CAST(@i AS VARCHAR) + '@email.tn',
        '+216 ' + CAST(20 + ABS(CHECKSUM(NEWID()) % 80) AS VARCHAR) + ' ' +
        CAST(100 + ABS(CHECKSUM(NEWID()) % 900) AS VARCHAR) + ' ' +
        CAST(100 + ABS(CHECKSUM(NEWID()) % 900) AS VARCHAR),
        (SELECT TOP 1 Ville FROM @Villes ORDER BY NEWID()),
        'Tunisia',
        CASE ABS(CHECKSUM(NEWID()) % 3) 
            WHEN 0 THEN 'Premium'
            WHEN 1 THEN 'Standard'
            ELSE 'Occasional'
        END,
        DATEADD(DAY, -ABS(CHECKSUM(NEWID()) % 1095), GETDATE())
    );
    
    SET @i = @i + 1;
    
    IF @i % 2000 = 0
        PRINT '  ... ' + CAST(@i AS VARCHAR) + ' clients';
END

PRINT '✓ Clients B2C créés: 10000';