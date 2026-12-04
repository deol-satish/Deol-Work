USE [onsitelive-db-dev];
GO

/****** Query to View v_TestViewPOStats Directly ******/
-- This query executes the view and shows all the statistics
-- Use this to see what data would be loaded into the table

SET NOCOUNT ON;

-- Simple query to see all data from the view
SELECT 
    gl_code,
    supplier,
    TxnCount,
    TotalSpend,
    AvgLineTotal,
    Median_LineTotal,
    MAD_LineTotal,
    StdevLineTotal
FROM dbo.v_TestViewPOStats
ORDER BY gl_code, supplier;

GO

-- Optional: See summary statistics
SELECT 
    COUNT(*) AS TotalRows,
    COUNT(DISTINCT gl_code) AS UniqueGLCodes,
    COUNT(DISTINCT supplier) AS UniqueSuppliers,
    CAST(SUM(TxnCount) AS BIGINT) AS TotalTransactions,
    CAST(SUM(TotalSpend) AS DECIMAL(18,2)) AS TotalSpend
FROM dbo.v_TestViewPOStats;

GO

