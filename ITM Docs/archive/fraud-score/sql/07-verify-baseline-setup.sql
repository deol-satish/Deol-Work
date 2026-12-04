USE [onsitelive-db-dev];
GO

/****** Verification Script for PO Stats Baseline Setup ******/
-- Run this script to verify your setup is working correctly

SET NOCOUNT ON;

PRINT '========================================';
PRINT 'PO Stats Baseline - Verification Script';
PRINT '========================================';
PRINT '';

-- 1. Check if table exists
PRINT '1. Checking table existence...';
IF OBJECT_ID('dbo.PO_Stats_Baseline', 'U') IS NOT NULL
BEGIN
    PRINT '   ✓ Table [dbo].[PO_Stats_Baseline] exists';
END
ELSE
BEGIN
    PRINT '   ✗ Table [dbo].[PO_Stats_Baseline] does NOT exist';
    PRINT '   → Run script: 01_Create_PO_Stats_Baseline_Table.sql';
    GOTO EndScript;
END
PRINT '';

-- 2. Check if refresh procedure exists
PRINT '2. Checking refresh procedure...';
IF OBJECT_ID('dbo.usp_Refresh_PO_Stats_Baseline', 'P') IS NOT NULL
BEGIN
    PRINT '   ✓ Procedure [dbo].[usp_Refresh_PO_Stats_Baseline] exists';
END
ELSE
BEGIN
    PRINT '   ✗ Procedure [dbo].[usp_Refresh_PO_Stats_Baseline] does NOT exist';
    PRINT '   → Run script: 02_usp_Refresh_PO_Stats_Baseline.sql';
END
PRINT '';

-- 3. Check if main stored procedure exists and uses table
PRINT '3. Checking main stored procedure...';
IF OBJECT_ID('dbo.sp_PO_FraudScore_Advanced', 'P') IS NOT NULL
BEGIN
    PRINT '   ✓ Procedure [dbo].[sp_PO_FraudScore_Advanced] exists';
    
    -- Check if it uses the table (simple check for table name in definition)
    DECLARE @ProcDefinition NVARCHAR(MAX);
    SELECT @ProcDefinition = OBJECT_DEFINITION(OBJECT_ID('dbo.sp_PO_FraudScore_Advanced'));
    
    IF @ProcDefinition LIKE '%PO_Stats_Baseline%'
    BEGIN
        PRINT '   ✓ Procedure uses PO_Stats_Baseline table';
    END
    ELSE IF @ProcDefinition LIKE '%v_TestViewPOStats%'
    BEGIN
        PRINT '   ⚠ Procedure still uses v_TestViewPOStats view';
        PRINT '   → Run script: 03_sp_PO_FraudScore_Advanced_Optimized.sql';
    END
    ELSE
    BEGIN
        PRINT '   ? Could not determine which source is used';
    END
END
ELSE
BEGIN
    PRINT '   ✗ Procedure [dbo].[sp_PO_FraudScore_Advanced] does NOT exist';
    PRINT '   → Run script: 03_sp_PO_FraudScore_Advanced_Optimized.sql';
END
PRINT '';

-- 4. Check table data
PRINT '4. Checking table data...';
DECLARE @RowCount INT;
SELECT @RowCount = COUNT(*) FROM dbo.PO_Stats_Baseline;

IF @RowCount > 0
BEGIN
    PRINT '   ✓ Table contains ' + CAST(@RowCount AS VARCHAR) + ' rows';
    
    -- Show last update time
    DECLARE @LastUpdate DATETIME2;
    SELECT @LastUpdate = MAX(LastUpdated) FROM dbo.PO_Stats_Baseline;
    PRINT '   ✓ Last updated: ' + CONVERT(VARCHAR, @LastUpdate, 120);
    
    DECLARE @HoursSinceUpdate INT;
    SELECT @HoursSinceUpdate = DATEDIFF(HOUR, @LastUpdate, GETUTCDATE());
    
    IF @HoursSinceUpdate > 24
    BEGIN
        PRINT '   ⚠ Data is older than 24 hours (' + CAST(@HoursSinceUpdate AS VARCHAR) + ' hours old)';
        PRINT '   → Consider running refresh: EXEC dbo.usp_Refresh_PO_Stats_Baseline @FullRefresh = 1;';
    END
    ELSE
    BEGIN
        PRINT '   ✓ Data is fresh (' + CAST(@HoursSinceUpdate AS VARCHAR) + ' hours old)';
    END
END
ELSE
BEGIN
    PRINT '   ✗ Table is empty';
    PRINT '   → Run: EXEC dbo.usp_Refresh_PO_Stats_Baseline @FullRefresh = 1;';
END
PRINT '';

-- 5. Compare view vs table row counts
PRINT '5. Comparing view vs table...';
IF OBJECT_ID('dbo.v_TestViewPOStats', 'V') IS NOT NULL
BEGIN
    DECLARE @ViewCount INT, @TableCount INT;
    
    SELECT @ViewCount = COUNT(*) FROM dbo.v_TestViewPOStats;
    SELECT @TableCount = COUNT(*) FROM dbo.PO_Stats_Baseline;
    
    PRINT '   View row count:  ' + CAST(@ViewCount AS VARCHAR);
    PRINT '   Table row count: ' + CAST(@TableCount AS VARCHAR);
    
    IF @ViewCount = @TableCount
    BEGIN
        PRINT '   ✓ Row counts match';
    END
    ELSE
    BEGIN
        PRINT '   ⚠ Row counts do NOT match - refresh recommended';
        PRINT '   → Run: EXEC dbo.usp_Refresh_PO_Stats_Baseline @FullRefresh = 1;';
    END
END
ELSE
BEGIN
    PRINT '   ? View [dbo].[v_TestViewPOStats] not found - cannot compare';
END
PRINT '';

-- 6. Check indexes
PRINT '6. Checking indexes...';
DECLARE @IndexCount INT;
SELECT @IndexCount = COUNT(*) 
FROM sys.indexes 
WHERE object_id = OBJECT_ID('dbo.PO_Stats_Baseline')
  AND type_desc <> 'HEAP';

IF @IndexCount > 0
BEGIN
    PRINT '   ✓ Table has ' + CAST(@IndexCount AS VARCHAR) + ' index(es)';
END
ELSE
BEGIN
    PRINT '   ⚠ Table has no indexes - performance may be impacted';
END
PRINT '';

-- 7. Sample data preview
PRINT '7. Sample data preview (first 5 rows):';
PRINT '';
SELECT TOP 5
    GL_Code,
    Supplier,
    TxnCount,
    CAST(AvgLineTotal AS DECIMAL(18,2)) AS AvgLineTotal,
    CAST(Median_LineTotal AS DECIMAL(18,2)) AS Median_LineTotal,
    CAST(MAD_LineTotal AS DECIMAL(18,2)) AS MAD_LineTotal,
    LastUpdated
FROM dbo.PO_Stats_Baseline
ORDER BY LastUpdated DESC;
PRINT '';

-- 8. Summary statistics
PRINT '8. Summary statistics:';
SELECT 
    COUNT(*) AS TotalRows,
    COUNT(DISTINCT GL_Code) AS UniqueGLCodes,
    COUNT(DISTINCT Supplier) AS UniqueSuppliers,
    CAST(SUM(TxnCount) AS BIGINT) AS TotalTransactions,
    CAST(SUM(TotalSpend) AS DECIMAL(18,2)) AS TotalSpend,
    MIN(LastUpdated) AS OldestUpdate,
    MAX(LastUpdated) AS NewestUpdate
FROM dbo.PO_Stats_Baseline;
PRINT '';

EndScript:
PRINT '========================================';
PRINT 'Verification complete!';
PRINT '========================================';
GO

