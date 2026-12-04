-- ============================================
-- Test View
-- ============================================
-- Tests the TestSchema.v_TestViewPOStats view

SET NOCOUNT ON;

PRINT '========================================';
PRINT 'Testing TestSchema.v_TestViewPOStats View';
PRINT '========================================';
PRINT '';

------------------------------------------------------------
-- 1️⃣ Check if view exists
------------------------------------------------------------
IF OBJECT_ID('TestSchema.v_TestViewPOStats', 'V') IS NULL
BEGIN
    PRINT 'ERROR: View TestSchema.v_TestViewPOStats does not exist!';
    PRINT 'Please run: 01_Create_Test_Schema_And_Tables.sql first';
    RETURN;
END

PRINT '✓ View exists';
PRINT '';

------------------------------------------------------------
-- 2️⃣ Test view with all data
------------------------------------------------------------
PRINT '========================================';
PRINT 'View Results (All Data)';
PRINT '========================================';
PRINT '';

SELECT 
    gl_code,
    supplier,
    TxnCount,
    CAST(TotalSpend AS DECIMAL(18,2)) AS TotalSpend,
    CAST(AvgLineTotal AS DECIMAL(18,2)) AS AvgLineTotal,
    CAST(Median_LineTotal AS DECIMAL(18,2)) AS Median_LineTotal,
    CAST(MAD_LineTotal AS DECIMAL(18,2)) AS MAD_LineTotal,
    CAST(StdevLineTotal AS DECIMAL(18,2)) AS StdevLineTotal
FROM TestSchema.v_TestViewPOStats
ORDER BY gl_code, supplier;

PRINT '';
PRINT 'Total rows: ' + CAST(@@ROWCOUNT AS VARCHAR);
PRINT '';

------------------------------------------------------------
-- 3️⃣ Verify calculations for specific test group
------------------------------------------------------------
PRINT '========================================';
PRINT 'Manual Calculation Verification';
PRINT '========================================';
PRINT 'For GL_Code: 100.1603.50000.00, Supplier: 1800B001';
PRINT 'Expected values: [1000, 2000, 3000, 4000, 5000, 6000, 7000, 8000]';
PRINT 'Expected Median: 4500 (average of 4000 and 5000)';
PRINT '';

-- Manual calculation for comparison
WITH ManualCalc AS
(
    SELECT
        d.gl_code,
        o.supplier,
        d.line_total
    FROM TestSchema.po_orderdetails AS d
        INNER JOIN TestSchema.po_orders AS o
        ON o.po_number = d.po_number
    WHERE o.status = 'COMPLETED'
      AND d.gl_code = '100.1603.50000.00'
      AND o.supplier = '1800B001'
)
SELECT 
    'Manual Calculation' AS Source,
    COUNT(*) AS TxnCount,
    CAST(SUM(line_total) AS DECIMAL(18,2)) AS TotalSpend,
    CAST(AVG(line_total) AS DECIMAL(18,2)) AS AvgLineTotal,
    CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY line_total) OVER() AS DECIMAL(18,2)) AS Median_LineTotal
FROM ManualCalc;

PRINT '';

SELECT 
    'View Result' AS Source,
    TxnCount,
    CAST(TotalSpend AS DECIMAL(18,2)) AS TotalSpend,
    CAST(AvgLineTotal AS DECIMAL(18,2)) AS AvgLineTotal,
    CAST(Median_LineTotal AS DECIMAL(18,2)) AS Median_LineTotal
FROM TestSchema.v_TestViewPOStats
WHERE gl_code = '100.1603.50000.00'
  AND supplier = '1800B001';

PRINT '';

------------------------------------------------------------
-- 4️⃣ Check for NULL values
------------------------------------------------------------
PRINT '========================================';
PRINT 'NULL Value Check';
PRINT '========================================';
PRINT '';

SELECT 
    'Rows with NULL GL_Code' AS Issue,
    COUNT(*) AS Count
FROM TestSchema.v_TestViewPOStats
WHERE gl_code IS NULL

UNION ALL

SELECT 
    'Rows with NULL Supplier' AS Issue,
    COUNT(*) AS Count
FROM TestSchema.v_TestViewPOStats
WHERE supplier IS NULL

UNION ALL

SELECT 
    'Total rows in view' AS Issue,
    COUNT(*) AS Count
FROM TestSchema.v_TestViewPOStats

UNION ALL

SELECT 
    'Rows ready for table insert' AS Issue,
    COUNT(*) AS Count
FROM TestSchema.v_TestViewPOStats
WHERE gl_code IS NOT NULL AND supplier IS NOT NULL;

PRINT '';

PRINT '========================================';
PRINT 'View test complete!';
PRINT '========================================';
GO

