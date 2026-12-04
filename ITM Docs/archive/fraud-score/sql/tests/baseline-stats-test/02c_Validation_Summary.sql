/****** =================================================================
        BASELINE STATISTICS - VALIDATION SUMMARY QUERY
        Quick reference for expected values and validation
   ================================================================= ******/

PRINT '========================================';
PRINT 'BASELINE STATISTICS VALIDATION SUMMARY';
PRINT '========================================';
PRINT '';

/*--------------------------------------------------------------
  Expected Values Reference Table
--------------------------------------------------------------*/
SELECT 
    'Expected Values Reference' AS Section,
    TestScenario,
    GL_Code,
    Supplier,
    CAST(Expected_Median AS DECIMAL(10,2)) AS Median,
    CAST(Expected_MAD AS DECIMAL(10,4)) AS MAD,
    CAST(Expected_Avg AS DECIMAL(10,2)) AS Avg,
    CAST(Expected_StdDev AS DECIMAL(10,4)) AS StdDev,
    Expected_TxnCount AS TxnCount,
    Notes
FROM BaselineStatsTest.ExpectedResults
ORDER BY TestScenario;

PRINT '';
PRINT '========================================';
PRINT 'Actual View Results';
PRINT '========================================';
PRINT '';

SELECT 
    'Actual View Results' AS Section,
    gl_code AS GL_Code,
    supplier AS Supplier,
    CAST(Median_LineTotal AS DECIMAL(10,2)) AS Median,
    CAST(MAD_LineTotal AS DECIMAL(10,4)) AS MAD,
    CAST(AvgLineTotal AS DECIMAL(10,2)) AS Avg,
    CAST(StdevLineTotal AS DECIMAL(10,4)) AS StdDev,
    TxnCount
FROM BaselineStatsTest.v_PO_Baseline_Stats
WHERE gl_code LIKE 'GL-VALID-%'
ORDER BY gl_code, supplier;

PRINT '';
PRINT '========================================';
PRINT 'Validation Status';
PRINT '========================================';
PRINT '';

SELECT 
    e.TestScenario,
    e.GL_Code,
    e.Supplier,
    
    -- Median validation
    CASE 
        WHEN ABS(ISNULL(a.Median_LineTotal, 0) - e.Expected_Median) < 0.01 
        THEN '✓ PASS'
        ELSE '✗ FAIL'
    END AS Median_Status,
    
    -- MAD validation
    CASE 
        WHEN ABS(ISNULL(a.MAD_LineTotal, 0) - e.Expected_MAD) < 0.01 
        THEN '✓ PASS'
        ELSE '✗ FAIL'
    END AS MAD_Status,
    
    -- Average validation
    CASE 
        WHEN ABS(ISNULL(a.AvgLineTotal, 0) - e.Expected_Avg) < 0.01 
        THEN '✓ PASS'
        ELSE '✗ FAIL'
    END AS Avg_Status,
    
    -- StdDev validation (allow for rounding)
    CASE 
        WHEN ABS(ISNULL(a.StdevLineTotal, 0) - e.Expected_StdDev) < 0.1 
        THEN '✓ PASS'
        ELSE '✗ FAIL'
    END AS StdDev_Status,
    
    -- TxnCount validation
    CASE 
        WHEN ISNULL(a.TxnCount, 0) = e.Expected_TxnCount 
        THEN '✓ PASS'
        ELSE '✗ FAIL'
    END AS TxnCount_Status,
    
    -- Overall status
    CASE 
        WHEN ABS(ISNULL(a.Median_LineTotal, 0) - e.Expected_Median) < 0.01 
         AND ABS(ISNULL(a.MAD_LineTotal, 0) - e.Expected_MAD) < 0.01
         AND ABS(ISNULL(a.AvgLineTotal, 0) - e.Expected_Avg) < 0.01
         AND ABS(ISNULL(a.StdevLineTotal, 0) - e.Expected_StdDev) < 0.1
         AND ISNULL(a.TxnCount, 0) = e.Expected_TxnCount
        THEN '✓ ALL PASS'
        ELSE '✗ SOME FAIL'
    END AS Overall_Status,
    
    e.Notes

FROM BaselineStatsTest.ExpectedResults e
LEFT JOIN BaselineStatsTest.v_PO_Baseline_Stats a
    ON a.gl_code = e.GL_Code AND a.supplier = e.Supplier
ORDER BY e.TestScenario;

PRINT '';

/*--------------------------------------------------------------
  Overall Pass Rate
--------------------------------------------------------------*/
SELECT 
    COUNT(*) AS TotalScenarios,
    SUM(CASE 
        WHEN ABS(ISNULL(a.Median_LineTotal, 0) - e.Expected_Median) < 0.01 
         AND ABS(ISNULL(a.MAD_LineTotal, 0) - e.Expected_MAD) < 0.01
         AND ABS(ISNULL(a.AvgLineTotal, 0) - e.Expected_Avg) < 0.01
         AND ABS(ISNULL(a.StdevLineTotal, 0) - e.Expected_StdDev) < 0.1
         AND ISNULL(a.TxnCount, 0) = e.Expected_TxnCount
        THEN 1 ELSE 0 
    END) AS PassedScenarios,
    SUM(CASE 
        WHEN ABS(ISNULL(a.Median_LineTotal, 0) - e.Expected_Median) < 0.01 
         AND ABS(ISNULL(a.MAD_LineTotal, 0) - e.Expected_MAD) < 0.01
         AND ABS(ISNULL(a.AvgLineTotal, 0) - e.Expected_Avg) < 0.01
         AND ABS(ISNULL(a.StdevLineTotal, 0) - e.Expected_StdDev) < 0.1
         AND ISNULL(a.TxnCount, 0) = e.Expected_TxnCount
        THEN 0 ELSE 1 
    END) AS FailedScenarios,
    CAST(
        SUM(CASE 
            WHEN ABS(ISNULL(a.Median_LineTotal, 0) - e.Expected_Median) < 0.01 
             AND ABS(ISNULL(a.MAD_LineTotal, 0) - e.Expected_MAD) < 0.01
             AND ABS(ISNULL(a.AvgLineTotal, 0) - e.Expected_Avg) < 0.01
             AND ABS(ISNULL(a.StdevLineTotal, 0) - e.Expected_StdDev) < 0.1
             AND ISNULL(a.TxnCount, 0) = e.Expected_TxnCount
            THEN 1 ELSE 0 
        END) * 100.0 / COUNT(*)
    AS DECIMAL(5,2)) AS PassRate
FROM BaselineStatsTest.ExpectedResults e
LEFT JOIN BaselineStatsTest.v_PO_Baseline_Stats a
    ON a.gl_code = e.GL_Code AND a.supplier = e.Supplier;

PRINT '';
PRINT '========================================';
PRINT '✓ SUMMARY COMPLETE';
PRINT '========================================';
GO

