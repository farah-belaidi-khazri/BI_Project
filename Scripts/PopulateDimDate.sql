USE RetailDW;

DECLARE @Date DATE = '2022-01-01';
WHILE @Date <= '2024-12-31'
BEGIN
    INSERT INTO DimDate
    VALUES (
        CAST(FORMAT(@Date, 'yyyyMMdd') AS INT),
        @Date,
        YEAR(@Date),
        MONTH(@Date),
        DATENAME(MONTH, @Date),
        DATEPART(QUARTER, @Date),
        DATENAME(WEEKDAY, @Date)
    );
    SET @Date = DATEADD(DAY, 1, @Date);
END