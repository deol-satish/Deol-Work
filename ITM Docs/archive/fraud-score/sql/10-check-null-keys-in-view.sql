USE [onsitelive-db-dev];
GO

/****** Check for NULL Values in View ******/
-- This query helps identify why NULL values are appearing in the view
-- Run this to diagnose data quality issues

SET NOCOUNT ON;

-- Check for NULL values in the view
PRINT 'Checking for NULL values in v_TestViewPOStats...';
PRINT '';

SELECT 
    'Rows with NULL GL_Code' AS Issue,
    COUNT(*) AS Count
FROM dbo.v_TestViewPOStats
WHERE gl_code IS NULL

UNION ALL

SELECT 
    'Rows with NULL Supplier' AS Issue,
    COUNT(*) AS Count
FROM dbo.v_TestViewPOStats
WHERE supplier IS NULL

UNION ALL

SELECT 
    'Rows with NULL in both' AS Issue,
    COUNT(*) AS Count
FROM dbo.v_TestViewPOStats
WHERE gl_code IS NULL AND supplier IS NULL

UNION ALL

SELECT 
    'Total rows in view' AS Issue,
    COUNT(*) AS Count
FROM dbo.v_TestViewPOStats

UNION ALL

SELECT 
    'Rows that will be inserted (non-NULL)' AS Issue,
    COUNT(*) AS Count
FROM dbo.v_TestViewPOStats
WHERE gl_code IS NOT NULL AND supplier IS NOT NULL;

GO

-- Show sample rows with NULL values
PRINT '';
PRINT 'Sample rows with NULL GL_Code:';
SELECT TOP 5
    gl_code,
    supplier,
    TxnCount,
    AvgLineTotal
FROM dbo.v_TestViewPOStats
WHERE gl_code IS NULL;

PRINT '';
PRINT 'Sample rows with NULL Supplier:';
SELECT TOP 5
    gl_code,
    supplier,
    TxnCount,
    AvgLineTotal
FROM dbo.v_TestViewPOStats
WHERE supplier IS NULL;

GO

