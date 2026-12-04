-- ============================================
-- Test Stored Procedure
-- ============================================

SET NOCOUNT ON;

PRINT '========================================';
PRINT 'Testing Stored Procedure';
PRINT '========================================';
PRINT '';

------------------------------------------------------------
-- Prerequisites Check
------------------------------------------------------------
IF OBJECT_ID('TestSchema.sp_PO_FraudScore_Advanced', 'P') IS NULL
BEGIN
    PRINT '✗ ERROR: Stored procedure does not exist!';
    PRINT 'Please run: 05_Create_Stored_Procedure.sql first';
    RETURN;
END

IF OBJECT_ID('TestSchema.PO_Stats_Baseline', 'U') IS NULL OR 
   (SELECT COUNT(*) FROM TestSchema.PO_Stats_Baseline) = 0
BEGIN
    PRINT '⚠ WARNING: Table is empty. Please run refresh first.';
    PRINT 'Run: EXEC TestSchema.usp_Refresh_PO_Stats_Baseline @FullRefresh = 1;';
END

PRINT '✓ Prerequisites check passed';
PRINT '';

------------------------------------------------------------
-- Test Case 1: Normal transaction
------------------------------------------------------------
PRINT '========================================';
PRINT 'TEST CASE 1: Normal Transaction';
PRINT '========================================';
PRINT '';

DECLARE @NewLines1 TestSchema.tvp_NewPOLines;
INSERT INTO @NewLines1 (LineId, GL_Code, Supplier, Ordered_By, Qty, Line_Total)
VALUES (882364149, '100.1603.50000.00', '1800B001', 'TESTUSER1', 10, 4500);

EXEC TestSchema.sp_PO_FraudScore_Advanced
    @NewLines = @NewLines1,
    @SamplePct = 15,
    @BurstWindowHours = 48,
    @BusinessHoursStart = 8,
    @BusinessHoursEnd = 18;

PRINT '';

------------------------------------------------------------
-- Test Case 2: High-value transaction (outlier)
------------------------------------------------------------
PRINT '========================================';
PRINT 'TEST CASE 2: High-Value Transaction (Outlier)';
PRINT '========================================';
PRINT '';

DECLARE @NewLines2 TestSchema.tvp_NewPOLines;
INSERT INTO @NewLines2 (LineId, GL_Code, Supplier, Ordered_By, Qty, Line_Total)
VALUES (882364150, '100.1603.50000.00', '1800B001', 'TESTUSER1', 100, 50000);

EXEC TestSchema.sp_PO_FraudScore_Advanced
    @NewLines = @NewLines2,
    @SamplePct = 15,
    @BurstWindowHours = 48,
    @BusinessHoursStart = 8,
    @BusinessHoursEnd = 18;

PRINT '';

------------------------------------------------------------
-- Test Case 3: Round number amount
------------------------------------------------------------
PRINT '========================================';
PRINT 'TEST CASE 3: Round Number Amount';
PRINT '========================================';
PRINT '';

DECLARE @NewLines3 TestSchema.tvp_NewPOLines;
INSERT INTO @NewLines3 (LineId, GL_Code, Supplier, Ordered_By, Qty, Line_Total)
VALUES (882364151, '100.1603.50000.00', '1800B001', 'TESTUSER1', 10, 5000.00);

EXEC TestSchema.sp_PO_FraudScore_Advanced
    @NewLines = @NewLines3,
    @SamplePct = 15,
    @BurstWindowHours = 48,
    @BusinessHoursStart = 8,
    @BusinessHoursEnd = 18;

PRINT '';

------------------------------------------------------------
-- Test Case 4: New GL_Code/Supplier (no baseline)
------------------------------------------------------------
PRINT '========================================';
PRINT 'TEST CASE 4: New GL_Code/Supplier (No Baseline)';
PRINT '========================================';
PRINT '';

DECLARE @NewLines4 TestSchema.tvp_NewPOLines;
INSERT INTO @NewLines4 (LineId, GL_Code, Supplier, Ordered_By, Qty, Line_Total)
VALUES (882364152, '999.9999.99999.99', 'NEWSUPPLIER', 'TESTUSER9', 5, 2500);

EXEC TestSchema.sp_PO_FraudScore_Advanced
    @NewLines = @NewLines4,
    @SamplePct = 15,
    @BurstWindowHours = 48,
    @BusinessHoursStart = 8,
    @BusinessHoursEnd = 18;

PRINT '';

------------------------------------------------------------
-- Test Case 5: Multiple lines (batch)
------------------------------------------------------------
PRINT '========================================';
PRINT 'TEST CASE 5: Multiple Lines (Batch)';
PRINT '========================================';
PRINT '';

DECLARE @NewLines5 TestSchema.tvp_NewPOLines;
INSERT INTO @NewLines5 (LineId, GL_Code, Supplier, Ordered_By, Qty, Line_Total)
VALUES 
    (882364153, '100.1603.50000.00', '1800B001', 'TESTUSER1', 10, 4500),
    (882364154, '100.1603.50000.00', '1800B001', 'TESTUSER1', 20, 9000),
    (882364155, '100.1603.50000.00', '1800B002', 'TESTUSER1', 5, 2500);

EXEC TestSchema.sp_PO_FraudScore_Advanced
    @NewLines = @NewLines5,
    @SamplePct = 15,
    @BurstWindowHours = 48,
    @BusinessHoursStart = 8,
    @BusinessHoursEnd = 18;

PRINT '';

PRINT '========================================';
PRINT 'Stored procedure test complete!';
PRINT '========================================';
GO

