-- Dans Execute SQL Task
USE RetailOLTP;

-- Créer clients B2B à partir des entreprises sources
INSERT INTO dbo.Customers (
    CustomerType, CompanyName, Email, Phone, City, 
    Country, CustomerSegment, RegistrationDate
)
SELECT 
    'B2B' AS CustomerType,
    NomEntreprise AS CompanyName,
    'contact@' + REPLACE(LOWER(LEFT(NomEntreprise, 20)), ' ', '') + '.tn' AS Email,
    Telephone AS Phone,
    Ville AS City,
    'Tunisia' AS Country,
    'B2B-Corporate' AS CustomerSegment,
    DATEADD(DAY, -ABS(CHECKSUM(NEWID()) % 1825), GETDATE()) AS RegistrationDate
FROM dbo.EntreprisesSource
WHERE NomEntreprise IS NOT NULL;

PRINT '✓ Clients B2B créés: ' + CAST(@@ROWCOUNT AS VARCHAR);