GO

SET NOCOUNT ON;

------------------------------------------------------------
-- Test Script for sp_PO_FraudScore_Advanced (Optimized Version)
-- This script tests the stored procedure using the precomputed
-- PO_Stats_Baseline table instead of the view
------------------------------------------------------------

PRINT '========================================';
PRINT 'Testing sp_PO_FraudScore_Advanced (Optimized)';
PRINT '========================================';
PRINT '';

------------------------------------------------------------
-- 1️⃣ Parameters
------------------------------------------------------------
DECLARE @SamplePct TINYINT = 15;
-- random audit percentage
DECLARE @BurstWindowHours INT = 24;
-- behavioral burst detection window
DECLARE @BusinessHoursStart TINYINT = 8;
-- 8 AM Sydney local
DECLARE @BusinessHoursEnd TINYINT = 18;
-- 6 PM Sydney local

PRINT 'Parameters:';
PRINT '  SamplePct: ' + CAST(@SamplePct AS VARCHAR);
PRINT '  BurstWindowHours: ' + CAST(@BurstWindowHours AS VARCHAR);
PRINT '  BusinessHours: ' + CAST(@BusinessHoursStart AS VARCHAR) + ':00 - ' + CAST(@BusinessHoursEnd AS VARCHAR) + ':00 (Sydney time)';
PRINT '';

-- Validate parameters
IF @SamplePct NOT BETWEEN 0 AND 100
BEGIN
    RAISERROR('@SamplePct must be between 0 and 100.', 16, 1);
    RETURN;
END;

------------------------------------------------------------
-- 2️⃣ Check if stored procedure exists
------------------------------------------------------------
IF OBJECT_ID('dbo.sp_PO_FraudScore_Advanced', 'P') IS NULL
BEGIN
    PRINT 'ERROR: Stored procedure dbo.sp_PO_FraudScore_Advanced does not exist!';
    PRINT 'Please run: 03_sp_PO_FraudScore_Advanced_Optimized.sql first';
    RETURN;
END

PRINT '✓ Stored procedure exists';
PRINT '';

------------------------------------------------------------
-- 3️⃣ Check if PO_Stats_Baseline table exists and has data
------------------------------------------------------------
IF OBJECT_ID('dbo.PO_Stats_Baseline', 'U') IS NULL
BEGIN
    PRINT 'WARNING: Table dbo.PO_Stats_Baseline does not exist!';
    PRINT 'Please run: 01_Create_PO_Stats_Baseline_Table.sql first';
    PRINT '';
END
ELSE
BEGIN
    DECLARE @TableRowCount INT;
    SELECT @TableRowCount = COUNT(*)
    FROM dbo.PO_Stats_Baseline;

    IF @TableRowCount = 0
    BEGIN
        PRINT 'WARNING: Table dbo.PO_Stats_Baseline is empty!';
        PRINT 'Please run: EXEC dbo.usp_Refresh_PO_Stats_Baseline @FullRefresh = 1;';
        PRINT '';
    END
    ELSE
    BEGIN
        PRINT '✓ Table dbo.PO_Stats_Baseline exists with ' + CAST(@TableRowCount AS VARCHAR) + ' rows';
        PRINT '';
    END
END

------------------------------------------------------------
-- 4️⃣ Simulated Input (matching dbo.tvp_NewPOLines table type)
------------------------------------------------------------
DECLARE @NewLines dbo.tvp_NewPOLines;

-- Insert test data (same as the original test file)
INSERT INTO @NewLines
    (LineId, GL_Code, Supplier, Ordered_By, Qty, Line_Total)
VALUES
    (882364149, '100.1603.50000.00', '1800B001', 'NAOMI.HARRISON', 10, 4500);

PRINT 'Test Data:';
SELECT
    LineId,
    GL_Code,
    Supplier,
    Ordered_By,
    Qty,
    Line_Total
FROM @NewLines;
PRINT '';

------------------------------------------------------------
-- 5️⃣ Execute the stored procedure
------------------------------------------------------------
PRINT '========================================';
PRINT 'Executing stored procedure...';
PRINT '========================================';
PRINT '';

DECLARE @StartTime DATETIME2 = GETUTCDATE();

EXEC dbo.sp_PO_FraudScore_Advanced
    @NewLines = @NewLines,
    @SamplePct = @SamplePct,
    @BurstWindowHours = @BurstWindowHours,
    @BusinessHoursStart = @BusinessHoursStart,
    @BusinessHoursEnd = @BusinessHoursEnd;

DECLARE @EndTime DATETIME2 = GETUTCDATE();
DECLARE @DurationMs INT = DATEDIFF(MILLISECOND, @StartTime, @EndTime);

PRINT '';
PRINT '========================================';
PRINT 'Execution completed';
PRINT 'Duration: ' + CAST(@DurationMs AS VARCHAR) + ' ms';
PRINT '========================================';
PRINT '';

------------------------------------------------------------
-- 6️⃣ Additional diagnostic queries
------------------------------------------------------------
PRINT '========================================';
PRINT 'Diagnostic Information';
PRINT '========================================';
PRINT '';

-- Check baseline stats for the test GL_Code and Supplier
PRINT 'Baseline stats from PO_Stats_Baseline table:';
SELECT
    GL_Code,
    Supplier,
    TxnCount,
    CAST(TotalSpend AS DECIMAL(18,2)) AS TotalSpend,
    CAST(AvgLineTotal AS DECIMAL(18,2)) AS AvgLineTotal,
    CAST(Median_LineTotal AS DECIMAL(18,2)) AS Median_LineTotal,
    CAST(MAD_LineTotal AS DECIMAL(18,2)) AS MAD_LineTotal,
    CAST(StdevLineTotal AS DECIMAL(18,2)) AS StdevLineTotal,
    LastUpdated
FROM dbo.PO_Stats_Baseline
WHERE GL_Code = '100.1603.50000.00'
    AND Supplier = '1800B001';

IF @@ROWCOUNT = 0
BEGIN
    PRINT '  ⚠ No baseline stats found for this GL_Code/Supplier combination';
    PRINT '  This means the stored procedure will use default values (0) for all stats';
END
ELSE
BEGIN
    PRINT '  ✓ Baseline stats found';
END

PRINT '';
PRINT '========================================';
PRINT 'Test completed';
PRINT '========================================';
GO

