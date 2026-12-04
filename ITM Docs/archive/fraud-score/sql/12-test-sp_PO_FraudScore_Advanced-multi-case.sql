USE [onsitelive-db-dev];
GO

SET NOCOUNT ON;

------------------------------------------------------------
-- Comprehensive Test Script for sp_PO_FraudScore_Advanced
-- Tests multiple scenarios including edge cases
------------------------------------------------------------

PRINT '========================================';
PRINT 'Comprehensive Test: sp_PO_FraudScore_Advanced';
PRINT '========================================';
PRINT '';

------------------------------------------------------------
-- 1️⃣ Parameters
------------------------------------------------------------
DECLARE @SamplePct TINYINT = 15;
DECLARE @BurstWindowHours INT = 48;
DECLARE @BusinessHoursStart TINYINT = 8;
DECLARE @BusinessHoursEnd TINYINT = 18;

------------------------------------------------------------
-- 2️⃣ Test Cases
------------------------------------------------------------

-- Test Case 1: Normal transaction (same as original test)
PRINT '========================================';
PRINT 'TEST CASE 1: Normal Transaction';
PRINT '========================================';
PRINT '';

DECLARE @NewLines1 dbo.tvp_NewPOLines;
INSERT INTO @NewLines1 (LineId, GL_Code, Supplier, Ordered_By, Qty, Line_Total)
VALUES (882364149, '100.1603.50000.00', '1800B001', 'NAOMI.HARRISON', 10, 4500);

EXEC dbo.sp_PO_FraudScore_Advanced
    @NewLines = @NewLines1,
    @SamplePct = @SamplePct,
    @BurstWindowHours = @BurstWindowHours,
    @BusinessHoursStart = @BusinessHoursStart,
    @BusinessHoursEnd = @BusinessHoursEnd;

PRINT '';

-- Test Case 2: High-value transaction (potential outlier)
PRINT '========================================';
PRINT 'TEST CASE 2: High-Value Transaction (Potential Outlier)';
PRINT '========================================';
PRINT '';

DECLARE @NewLines2 dbo.tvp_NewPOLines;
INSERT INTO @NewLines2 (LineId, GL_Code, Supplier, Ordered_By, Qty, Line_Total)
VALUES (882364150, '100.1603.50000.00', '1800B001', 'NAOMI.HARRISON', 100, 500000);

EXEC dbo.sp_PO_FraudScore_Advanced
    @NewLines = @NewLines2,
    @SamplePct = @SamplePct,
    @BurstWindowHours = @BurstWindowHours,
    @BusinessHoursStart = @BusinessHoursStart,
    @BusinessHoursEnd = @BusinessHoursEnd;

PRINT '';

-- Test Case 3: Round number amount (potential bias)
PRINT '========================================';
PRINT 'TEST CASE 3: Round Number Amount (Potential Bias)';
PRINT '========================================';
PRINT '';

DECLARE @NewLines3 dbo.tvp_NewPOLines;
INSERT INTO @NewLines3 (LineId, GL_Code, Supplier, Ordered_By, Qty, Line_Total)
VALUES (882364151, '100.1603.50000.00', '1800B001', 'NAOMI.HARRISON', 10, 5000.00);

EXEC dbo.sp_PO_FraudScore_Advanced
    @NewLines = @NewLines3,
    @SamplePct = @SamplePct,
    @BurstWindowHours = @BurstWindowHours,
    @BusinessHoursStart = @BusinessHoursStart,
    @BusinessHoursEnd = @BusinessHoursEnd;

PRINT '';

-- Test Case 4: New GL_Code/Supplier combination (no baseline stats)
PRINT '========================================';
PRINT 'TEST CASE 4: New GL_Code/Supplier (No Baseline Stats)';
PRINT '========================================';
PRINT '';

DECLARE @NewLines4 dbo.tvp_NewPOLines;
INSERT INTO @NewLines4 (LineId, GL_Code, Supplier, Ordered_By, Qty, Line_Total)
VALUES (882364152, '999.9999.99999.99', 'NEWSUPPLIER', 'NAOMI.HARRISON', 5, 2500);

EXEC dbo.sp_PO_FraudScore_Advanced
    @NewLines = @NewLines4,
    @SamplePct = @SamplePct,
    @BurstWindowHours = @BurstWindowHours,
    @BusinessHoursStart = @BusinessHoursStart,
    @BusinessHoursEnd = @BusinessHoursEnd;

PRINT '';

-- Test Case 5: Multiple lines at once
PRINT '========================================';
PRINT 'TEST CASE 5: Multiple Lines (Batch Processing)';
PRINT '========================================';
PRINT '';

DECLARE @NewLines5 dbo.tvp_NewPOLines;
INSERT INTO @NewLines5 (LineId, GL_Code, Supplier, Ordered_By, Qty, Line_Total)
VALUES 
    (882364153, '100.1603.50000.00', '1800B001', 'NAOMI.HARRISON', 10, 4500),
    (882364154, '100.1603.50000.00', '1800B001', 'NAOMI.HARRISON', 20, 9000),
    (882364155, '100.1603.50000.00', '1800B002', 'NAOMI.HARRISON', 5, 2500);

PRINT 'Processing ' + CAST((SELECT COUNT(*) FROM @NewLines5) AS VARCHAR) + ' lines...';
PRINT '';

EXEC dbo.sp_PO_FraudScore_Advanced
    @NewLines = @NewLines5,
    @SamplePct = @SamplePct,
    @BurstWindowHours = @BurstWindowHours,
    @BusinessHoursStart = @BusinessHoursStart,
    @BusinessHoursEnd = @BusinessHoursEnd;

PRINT '';

------------------------------------------------------------
-- 3️⃣ Summary
------------------------------------------------------------
PRINT '========================================';
PRINT 'All test cases completed';
PRINT '========================================';
PRINT '';
PRINT 'Note: Review the results above to verify:';
PRINT '  - Risk scores are calculated correctly';
PRINT '  - Risk bands (LOW/MEDIUM/HIGH) are appropriate';
PRINT '  - Random audit flags are set';
PRINT '  - Baseline stats are retrieved from PO_Stats_Baseline table';
PRINT '';

GO

