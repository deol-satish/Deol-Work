-- ============================================
-- Test Table Creation and Refresh
-- ============================================

SET NOCOUNT ON;

PRINT '========================================';
PRINT 'Testing Table Creation and Refresh';
PRINT '========================================';
PRINT '';

------------------------------------------------------------
-- 1️⃣ Verify table exists
------------------------------------------------------------
IF OBJECT_ID('TestSchema.PO_Stats_Baseline', 'U') IS NULL
BEGIN
    PRINT 'ERROR: Table TestSchema.PO_Stats_Baseline does not exist!';
    PRINT 'Please run: 01_Create_Test_Schema_And_Tables.sql first';
    RETURN;
END

PRINT '✓ Table exists';
PRINT '';

------------------------------------------------------------
-- 2️⃣ Test refresh procedure
------------------------------------------------------------
PRINT '========================================';
PRINT 'Testing Refresh Procedure';
PRINT '========================================';
PRINT '';

IF OBJECT_ID('TestSchema.usp_Refresh_PO_Stats_Baseline', 'P') IS NOT NULL
BEGIN
    EXEC TestSchema.usp_Refresh_PO_Stats_Baseline @FullRefresh = 1;
END
ELSE
BEGIN
    PRINT 'Refresh procedure not found, using manual insert...';
    
    BEGIN TRANSACTION;
    
    BEGIN TRY
        TRUNCATE TABLE TestSchema.PO_Stats_Baseline;
        
        INSERT INTO TestSchema.PO_Stats_Baseline
        (
            GL_Code, Supplier, TxnCount, TotalSpend,
            AvgLineTotal, Median_LineTotal, MAD_LineTotal, StdevLineTotal, LastUpdated
        )
        SELECT 
            gl_code, supplier, TxnCount, TotalSpend,
            AvgLineTotal, Median_LineTotal, MAD_LineTotal, StdevLineTotal,
            GETUTCDATE() AS LastUpdated
        FROM TestSchema.v_TestViewPOStats
        WHERE gl_code IS NOT NULL 
          AND supplier IS NOT NULL;
        
        DECLARE @RowCount INT = @@ROWCOUNT;
        
        COMMIT TRANSACTION;
        
        PRINT '✓ Manual insert completed';
        PRINT 'Rows inserted: ' + CAST(@RowCount AS VARCHAR);
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        PRINT 'ERROR: ' + ERROR_MESSAGE();
        THROW;
    END CATCH
END

PRINT '';

------------------------------------------------------------
-- 3️⃣ Verify table contents
------------------------------------------------------------
PRINT '========================================';
PRINT 'Table Contents';
PRINT '========================================';
PRINT '';

SELECT 
    COUNT(*) AS TotalRows,
    COUNT(DISTINCT GL_Code) AS UniqueGLCodes,
    COUNT(DISTINCT Supplier) AS UniqueSuppliers,
    MIN(LastUpdated) AS OldestUpdate,
    MAX(LastUpdated) AS NewestUpdate
FROM TestSchema.PO_Stats_Baseline;

PRINT '';

PRINT 'Sample data (first 10 rows):';
SELECT TOP 10
    GL_Code,
    Supplier,
    TxnCount,
    CAST(TotalSpend AS DECIMAL(18,2)) AS TotalSpend,
    CAST(AvgLineTotal AS DECIMAL(18,2)) AS AvgLineTotal,
    CAST(Median_LineTotal AS DECIMAL(18,2)) AS Median_LineTotal,
    CAST(MAD_LineTotal AS DECIMAL(18,2)) AS MAD_LineTotal,
    LastUpdated
FROM TestSchema.PO_Stats_Baseline
ORDER BY LastUpdated DESC;

PRINT '';

------------------------------------------------------------
-- 4️⃣ Compare view vs table
------------------------------------------------------------
PRINT '========================================';
PRINT 'View vs Table Comparison';
PRINT '========================================';
PRINT '';

SELECT 
    'View' AS Source,
    COUNT(*) AS TotalRows,
    COUNT(DISTINCT gl_code) AS UniqueGLCodes,
    COUNT(DISTINCT supplier) AS UniqueSuppliers
FROM TestSchema.v_TestViewPOStats
WHERE gl_code IS NOT NULL AND supplier IS NOT NULL

UNION ALL

SELECT 
    'Table' AS Source,
    COUNT(*) AS TotalRows,
    COUNT(DISTINCT GL_Code) AS UniqueGLCodes,
    COUNT(DISTINCT Supplier) AS UniqueSuppliers
FROM TestSchema.PO_Stats_Baseline;

PRINT '';

-- Check for specific test data
PRINT 'Test data comparison (GL_Code: 100.1603.50000.00, Supplier: 1800B001):';
SELECT 
    'View' AS Source,
    TxnCount,
    CAST(TotalSpend AS DECIMAL(18,2)) AS TotalSpend,
    CAST(Median_LineTotal AS DECIMAL(18,2)) AS Median_LineTotal
FROM TestSchema.v_TestViewPOStats
WHERE gl_code = '100.1603.50000.00' AND supplier = '1800B001'

UNION ALL

SELECT 
    'Table' AS Source,
    TxnCount,
    CAST(TotalSpend AS DECIMAL(18,2)) AS TotalSpend,
    CAST(Median_LineTotal AS DECIMAL(18,2)) AS Median_LineTotal
FROM TestSchema.PO_Stats_Baseline
WHERE GL_Code = '100.1603.50000.00' AND Supplier = '1800B001';

PRINT '';

PRINT '========================================';
PRINT 'Table creation and refresh test complete!';
PRINT '========================================';
GO

