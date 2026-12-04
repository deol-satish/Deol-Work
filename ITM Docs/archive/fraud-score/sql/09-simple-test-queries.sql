USE [onsitelive-db-dev];
GO

/****** Simple Test Queries ******/
-- Quick queries to test and verify your setup

SET NOCOUNT ON;

-- 1. Check if view exists and can be queried
PRINT '1. Testing view access...';
IF OBJECT_ID('dbo.v_TestViewPOStats', 'V') IS NOT NULL
BEGIN
    SELECT TOP 5 
        gl_code,
        supplier,
        TxnCount,
        CAST(AvgLineTotal AS DECIMAL(18,2)) AS AvgLineTotal,
        CAST(Median_LineTotal AS DECIMAL(18,2)) AS Median_LineTotal
    FROM dbo.v_TestViewPOStats
    ORDER BY gl_code, supplier;
    
    PRINT '✓ View is accessible';
END
ELSE
BEGIN
    PRINT '✗ View dbo.v_TestViewPOStats does not exist';
END
GO

-- 2. Check if table exists
PRINT '';
PRINT '2. Testing table access...';
IF OBJECT_ID('dbo.PO_Stats_Baseline', 'U') IS NOT NULL
BEGIN
    SELECT TOP 5 
        GL_Code,
        Supplier,
        TxnCount,
        CAST(AvgLineTotal AS DECIMAL(18,2)) AS AvgLineTotal,
        CAST(Median_LineTotal AS DECIMAL(18,2)) AS Median_LineTotal,
        LastUpdated
    FROM dbo.PO_Stats_Baseline
    ORDER BY LastUpdated DESC;
    
    PRINT '✓ Table is accessible';
END
ELSE
BEGIN
    PRINT '✗ Table dbo.PO_Stats_Baseline does not exist';
    PRINT '  → Run: 01_Create_PO_Stats_Baseline_Table.sql first';
END
GO

-- 3. Compare row counts
PRINT '';
PRINT '3. Comparing view vs table row counts...';
IF OBJECT_ID('dbo.v_TestViewPOStats', 'V') IS NOT NULL 
   AND OBJECT_ID('dbo.PO_Stats_Baseline', 'U') IS NOT NULL
BEGIN
    SELECT 
        (SELECT COUNT(*) FROM dbo.v_TestViewPOStats) AS ViewRowCount,
        (SELECT COUNT(*) FROM dbo.PO_Stats_Baseline) AS TableRowCount,
        CASE 
            WHEN (SELECT COUNT(*) FROM dbo.v_TestViewPOStats) = 
                 (SELECT COUNT(*) FROM dbo.PO_Stats_Baseline)
            THEN 'Match ✓'
            ELSE 'Mismatch ⚠'
        END AS Status;
END
GO

-- 4. Sample comparison (if both exist)
PRINT '';
PRINT '4. Sample data comparison...';
IF OBJECT_ID('dbo.v_TestViewPOStats', 'V') IS NOT NULL 
   AND OBJECT_ID('dbo.PO_Stats_Baseline', 'U') IS NOT NULL
BEGIN
    SELECT TOP 3
        'VIEW' AS Source,
        gl_code AS GL_Code,
        supplier AS Supplier,
        TxnCount,
        CAST(AvgLineTotal AS DECIMAL(18,2)) AS AvgLineTotal
    FROM dbo.v_TestViewPOStats
    UNION ALL
    SELECT TOP 3
        'TABLE' AS Source,
        GL_Code,
        Supplier,
        TxnCount,
        CAST(AvgLineTotal AS DECIMAL(18,2)) AS AvgLineTotal
    FROM dbo.PO_Stats_Baseline
    ORDER BY Source, GL_Code, Supplier;
END
GO

