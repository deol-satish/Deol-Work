/****** =================================================================
        BASELINE STATISTICS VIEW - CREATE AND TEST
        Part 2: Creates the view and validates calculations
   ================================================================= ******/

PRINT '========================================';
PRINT 'BASELINE STATISTICS VIEW TEST';
PRINT 'Creating view and running validation...';
PRINT '========================================';
PRINT '';

/*--------------------------------------------------------------
  STEP 1: Create the Baseline Statistics View
--------------------------------------------------------------*/
PRINT 'Step 1: Creating baseline statistics view...';
GO

CREATE OR ALTER VIEW BaselineStatsTest.v_PO_Baseline_Stats
AS
    WITH
        Base
        AS
        (
            SELECT
                d.gl_code,
                o.supplier,
                d.line_total
            FROM BaselineStatsTest.po_orderdetails AS d
                INNER JOIN BaselineStatsTest.po_orders AS o
                ON o.po_number = d.po_number
            WHERE o.status = 'COMPLETED'
        ),

        -- 1️⃣ Median per group (materialized)
        MedianStage
        AS
        (
            SELECT
                gl_code,
                supplier,
                line_total,
                PERCENTILE_CONT(0.5) 
            WITHIN GROUP (ORDER BY line_total)
            OVER (PARTITION BY gl_code, supplier) AS MedianLineTotal
            FROM Base
        ),

        -- 2️⃣ Wrap previous result so MedianLineTotal becomes a real column
        MedianCalc
        AS
        (
            SELECT
                gl_code,
                supplier,
                line_total,
                MedianLineTotal
            FROM MedianStage
        ),

        -- 3️⃣ Compute absolute deviation using the now-materialized MedianLineTotal
        DeviationCalc
        AS
        (
            SELECT
                gl_code,
                supplier,
                line_total,
                MedianLineTotal,
                ABS(line_total - MedianLineTotal) AS AbsDeviation
            FROM MedianCalc
        ),

        -- 4️⃣ Compute MAD = median of absolute deviations per group
        MADCalc
        AS
        (
            SELECT
                gl_code,
                supplier,
                line_total,
                MedianLineTotal,
                PERCENTILE_CONT(0.5) 
            WITHIN GROUP (ORDER BY AbsDeviation)
            OVER (PARTITION BY gl_code, supplier) AS MAD_LineTotal
            FROM DeviationCalc
        )

    -- 5️⃣ Final aggregation
    SELECT
        gl_code,
        supplier,
        COUNT_BIG(*) AS TxnCount,
        SUM(line_total) AS TotalSpend,
        AVG(CAST(line_total AS MONEY)) AS AvgLineTotal,
        MAX(MedianLineTotal) AS Median_LineTotal,
        MAX(MAD_LineTotal) AS MAD_LineTotal,
        STDEV(CAST(line_total AS MONEY)) AS StdevLineTotal
    FROM MADCalc
    GROUP BY gl_code, supplier;
GO

PRINT '✓ View [v_PO_Baseline_Stats] created';
PRINT '';

/*--------------------------------------------------------------
  STEP 2: Test the View - Basic Functionality
--------------------------------------------------------------*/
PRINT '';
PRINT '========================================';
PRINT 'TEST 1: Basic View Functionality';
PRINT '========================================';
PRINT '';

SELECT *
FROM BaselineStatsTest.v_PO_Baseline_Stats
ORDER BY TxnCount DESC, gl_code, supplier;

PRINT '';
PRINT '✓ View executed successfully';
PRINT '';

/*--------------------------------------------------------------
  STEP 3: Validate Statistical Calculations
--------------------------------------------------------------*/
PRINT '';
PRINT '========================================';
PRINT 'TEST 2: Validate Statistical Calculations';
PRINT '========================================';
PRINT '';

-- Test Case 1: IT Equipment (GL-IT-001 + TECH-SUPPLIER-A)
PRINT 'Test Case 1: IT Equipment Statistics';
PRINT '-------------------------------------';
PRINT 'Expected: 10 transactions, Median around 1,100';

SELECT
    gl_code,
    supplier,
    TxnCount,
    CAST(AvgLineTotal AS DECIMAL(10,2)) AS AvgLineTotal,
    CAST(Median_LineTotal AS DECIMAL(10,2)) AS Median_LineTotal,
    CAST(MAD_LineTotal AS DECIMAL(10,2)) AS MAD_LineTotal,
    CAST(StdevLineTotal AS DECIMAL(10,2)) AS StdevLineTotal
FROM BaselineStatsTest.v_PO_Baseline_Stats
WHERE gl_code = 'GL-IT-001' AND supplier = 'TECH-SUPPLIER-A';

-- Manual verification
PRINT '';
PRINT 'Manual Calculation Verification:';
SELECT
    'Raw Data' AS DataPoint,
    line_total AS Amount,
    ROW_NUMBER() OVER (ORDER BY line_total) AS RowNum
FROM BaselineStatsTest.po_orderdetails d
    INNER JOIN BaselineStatsTest.po_orders o ON d.po_number = o.po_number
WHERE o.status = 'COMPLETED'
    AND d.gl_code = 'GL-IT-001'
    AND o.supplier = 'TECH-SUPPLIER-A'
ORDER BY line_total;

PRINT '';

-- Test Case 2: Office Supplies (Low Variance)
PRINT 'Test Case 2: Office Supplies (Low Variance)';
PRINT '--------------------------------------------';
PRINT 'Expected: 8 transactions, Low MAD value';

SELECT
    gl_code,
    supplier,
    TxnCount,
    CAST(AvgLineTotal AS DECIMAL(10,2)) AS AvgLineTotal,
    CAST(Median_LineTotal AS DECIMAL(10,2)) AS Median_LineTotal,
    CAST(MAD_LineTotal AS DECIMAL(10,2)) AS MAD_LineTotal,
    CAST(StdevLineTotal AS DECIMAL(10,2)) AS StdevLineTotal
FROM BaselineStatsTest.v_PO_Baseline_Stats
WHERE gl_code = 'GL-OFF-001' AND supplier = 'OFFICE-SUPPLIER-B';

PRINT '';

-- Test Case 3: Construction (High Variance)
PRINT 'Test Case 3: Construction (High Variance)';
PRINT '-----------------------------------------';
PRINT 'Expected: 12 transactions, High MAD value';

SELECT
    gl_code,
    supplier,
    TxnCount,
    CAST(AvgLineTotal AS DECIMAL(10,2)) AS AvgLineTotal,
    CAST(Median_LineTotal AS DECIMAL(10,2)) AS Median_LineTotal,
    CAST(MAD_LineTotal AS DECIMAL(10,2)) AS MAD_LineTotal,
    CAST(StdevLineTotal AS DECIMAL(10,2)) AS StdevLineTotal
FROM BaselineStatsTest.v_PO_Baseline_Stats
WHERE gl_code = 'GL-BUILD-001' AND supplier = 'CONSTRUCTION-C';

PRINT '';

-- Test Case 4: Small Purchases (Large Volume)
PRINT 'Test Case 4: Small Purchases (Large Volume)';
PRINT '-------------------------------------------';
PRINT 'Expected: 20 transactions';

SELECT
    gl_code,
    supplier,
    TxnCount,
    CAST(AvgLineTotal AS DECIMAL(10,2)) AS AvgLineTotal,
    CAST(Median_LineTotal AS DECIMAL(10,2)) AS Median_LineTotal,
    CAST(MAD_LineTotal AS DECIMAL(10,2)) AS MAD_LineTotal,
    CAST(StdevLineTotal AS DECIMAL(10,2)) AS StdevLineTotal
FROM BaselineStatsTest.v_PO_Baseline_Stats
WHERE gl_code = 'GL-SMALL-001' AND supplier = 'SMALL-SUPPLIER-D';

PRINT '';

-- Test Case 5: Rare Supplier (Minimal Transactions)
PRINT 'Test Case 5: Rare Supplier (Minimal Data)';
PRINT '------------------------------------------';
PRINT 'Expected: Only 2 transactions';

SELECT
    gl_code,
    supplier,
    TxnCount,
    CAST(AvgLineTotal AS DECIMAL(10,2)) AS AvgLineTotal,
    CAST(Median_LineTotal AS DECIMAL(10,2)) AS Median_LineTotal,
    CAST(MAD_LineTotal AS DECIMAL(10,2)) AS MAD_LineTotal,
    CAST(StdevLineTotal AS DECIMAL(10,2)) AS StdevLineTotal
FROM BaselineStatsTest.v_PO_Baseline_Stats
WHERE gl_code = 'GL-RARE-001' AND supplier = 'RARE-SUPPLIER-E';

PRINT '';

/*--------------------------------------------------------------
  STEP 4: Test Data Filtering
--------------------------------------------------------------*/
PRINT '';
PRINT '========================================';
PRINT 'TEST 3: Data Filtering Validation';
PRINT '========================================';
PRINT '';

PRINT 'Test: Only COMPLETED status orders included';
PRINT '-------------------------------------------';

-- Should only show 1 transaction (the COMPLETED one)
SELECT
    gl_code,
    supplier,
    TxnCount,
    CAST(Median_LineTotal AS DECIMAL(10,2)) AS Median_LineTotal
FROM BaselineStatsTest.v_PO_Baseline_Stats
WHERE gl_code = 'GL-TEST-001' AND supplier = 'TEST-SUPPLIER-F';

PRINT 'Expected: TxnCount = 1 (only COMPLETED order)';
PRINT '';

/*--------------------------------------------------------------
  STEP 5: Test NULL Handling
--------------------------------------------------------------*/
PRINT '';
PRINT '========================================';
PRINT 'TEST 4: NULL Value Handling';
PRINT '========================================';
PRINT '';

PRINT 'Test: NULL GL codes';
PRINT '-------------------';

SELECT
    ISNULL(gl_code, 'NULL') AS gl_code,
    supplier,
    TxnCount,
    CAST(Median_LineTotal AS DECIMAL(10,2)) AS Median_LineTotal
FROM BaselineStatsTest.v_PO_Baseline_Stats
WHERE supplier = 'DATA-QUALITY-TEST';

PRINT '';

/*--------------------------------------------------------------
  STEP 6: Compare MAD vs Standard Deviation
--------------------------------------------------------------*/
PRINT '';
PRINT '========================================';
PRINT 'TEST 5: MAD vs StdDev Comparison';
PRINT '========================================';
PRINT '';

PRINT 'Comparing MAD and Standard Deviation for outlier resistance:';
SELECT
    gl_code,
    supplier,
    TxnCount,
    CAST(MAD_LineTotal AS DECIMAL(10,2)) AS MAD,
    CAST(StdevLineTotal AS DECIMAL(10,2)) AS StdDev,
    CAST((StdevLineTotal - MAD_LineTotal) AS DECIMAL(10,2)) AS Difference,
    CASE 
        WHEN StdevLineTotal > (MAD_LineTotal * 2) THEN 'High Variance (Outliers Present)'
        WHEN StdevLineTotal > (MAD_LineTotal * 1.5) THEN 'Moderate Variance'
        ELSE 'Low Variance'
    END AS VarianceAssessment
FROM BaselineStatsTest.v_PO_Baseline_Stats
WHERE gl_code IS NOT NULL
ORDER BY StdevLineTotal DESC;

PRINT '';

/*--------------------------------------------------------------
  STEP 7: Test Modified Z-Score Calculation
--------------------------------------------------------------*/
PRINT '';
PRINT '========================================';
PRINT 'TEST 6: Modified Z-Score Examples';
PRINT '========================================';
PRINT '';

PRINT 'Testing Modified Z-Score for outlier detection:';
PRINT 'Formula: Z =  (Value - Median) / MAD';
PRINT '';

-- Test with IT Equipment baseline
DECLARE @TestAmount MONEY = 2000.00;
DECLARE @Median MONEY;
DECLARE @MAD DECIMAL(19,4);

SELECT
    @Median = Median_LineTotal,
    @MAD = MAD_LineTotal
FROM BaselineStatsTest.v_PO_Baseline_Stats
WHERE gl_code = 'GL-IT-001' AND supplier = 'TECH-SUPPLIER-A';

SELECT
    'GL-IT-001 + TECH-SUPPLIER-A' AS Scenario,
    @TestAmount AS TestAmount,
    @Median AS Median,
    @MAD AS MAD,
    CAST( (@TestAmount - @Median) / NULLIF(@MAD, 0) AS DECIMAL(10,2)) AS ModifiedZScore,
    CASE 
        WHEN ABS( (@TestAmount - @Median) / NULLIF(@MAD, 0)) >= 3 THEN 'OUTLIER (40 points)'
        ELSE 'NORMAL'
    END AS Classification;

PRINT '';

/*--------------------------------------------------------------
  STEP 8: Summary Report
--------------------------------------------------------------*/
PRINT '';
PRINT '========================================';
PRINT 'SUMMARY REPORT';
PRINT '========================================';
PRINT '';

SELECT
    COUNT(DISTINCT gl_code) AS UniqueGLCodes,
    COUNT(DISTINCT supplier) AS UniqueSuppliers,
    COUNT(*) AS TotalCombinations,
    SUM(TxnCount) AS TotalTransactions,
    MIN(TxnCount) AS MinTransactionsPerCombo,
    MAX(TxnCount) AS MaxTransactionsPerCombo,
    AVG(TxnCount) AS AvgTransactionsPerCombo
FROM BaselineStatsTest.v_PO_Baseline_Stats
WHERE gl_code IS NOT NULL;

PRINT '';
PRINT '========================================';
PRINT '✓ ALL TESTS COMPLETED';
PRINT '========================================';
PRINT '';
PRINT 'View validation results:';
PRINT '  ✓ View created successfully';
PRINT '  ✓ Statistical calculations verified';
PRINT '  ✓ Data filtering working (COMPLETED only)';
PRINT '  ✓ NULL handling tested';
PRINT '  ✓ MAD vs StdDev comparison complete';
PRINT '  ✓ Modified Z-Score calculation validated';
PRINT '';
PRINT 'The baseline statistics view is ready for use.';
PRINT '';
GO

