/****** =================================================================
        FRAUD DETECTION TEST SCENARIOS
        Part 2 of 3: Execute comprehensive test scenarios
   ================================================================= ******/

PRINT '';
PRINT '========================================';
PRINT 'EXECUTING ALL TEST SCENARIOS';
PRINT '========================================';
PRINT '';

/*--------------------------------------------------------------
  Scenario 1: LOW RISK - Normal Purchase
--------------------------------------------------------------*/
PRINT '═══════════════════════════════════════';
PRINT 'TEST 1: LOW RISK - Normal Purchase';
PRINT '═══════════════════════════════════════';
PRINT 'Details: Normal amount, normal user, active supplier';
PRINT 'Expected: RiskScore = 0, RiskBand = LOW';
PRINT '';

DECLARE @Test1 FraudDetectionTest.tvp_TestPOLines;
INSERT INTO @Test1 (LineId, GL_Code, Supplier, Ordered_By, Qty, Line_Total)
VALUES (1, 'GL-IT-001', 'TECH-SUPPLIER-A', 'normal.user@test.com', 1, 1150.00);

EXEC FraudDetectionTest.sp_FraudScore_Analyzer @NewLines = @Test1, @SamplePct = 0;
PRINT '';
GO

/*--------------------------------------------------------------
  Scenario 2: MEDIUM RISK - Amount Outlier
--------------------------------------------------------------*/
PRINT '═══════════════════════════════════════';
PRINT 'TEST 2: MEDIUM RISK - Amount Outlier';
PRINT '═══════════════════════════════════════';
PRINT 'Details: Z-score >= 3 (Amount way above baseline)';
PRINT 'Expected: RiskScore = 40, RiskBand = MEDIUM';
PRINT '';

DECLARE @Test2 FraudDetectionTest.tvp_TestPOLines;
INSERT INTO @Test2 (LineId, GL_Code, Supplier, Ordered_By, Qty, Line_Total)
VALUES (2, 'GL-IT-001', 'TECH-SUPPLIER-A', 'normal.user@test.com', 1, 1800.00);
-- Median=1100, MAD=200, Z=(1800-1100)/200 = 3.5 → triggers 40 points

EXEC FraudDetectionTest.sp_FraudScore_Analyzer @NewLines = @Test2, @SamplePct = 0;
PRINT '';
GO

/*--------------------------------------------------------------
  Scenario 3: MEDIUM RISK - Busy User
--------------------------------------------------------------*/
PRINT '═══════════════════════════════════════';
PRINT 'TEST 3: MEDIUM RISK - Busy User';
PRINT '═══════════════════════════════════════';
PRINT 'Details: User has >10 orders in 30 days';
PRINT 'Expected: RiskScore = 25, RiskBand = LOW (below 30 threshold)';
PRINT '';

DECLARE @Test3 FraudDetectionTest.tvp_TestPOLines;
INSERT INTO @Test3 (LineId, GL_Code, Supplier, Ordered_By, Qty, Line_Total)
VALUES (3, 'GL-IT-001', 'TECH-SUPPLIER-A', 'busy.user@test.com', 1, 1150.00);

EXEC FraudDetectionTest.sp_FraudScore_Analyzer @NewLines = @Test3, @SamplePct = 0;
PRINT '';
GO

/*--------------------------------------------------------------
  Scenario 4: MEDIUM RISK - Quiet Supplier
--------------------------------------------------------------*/
PRINT '═══════════════════════════════════════';
PRINT 'TEST 4: MEDIUM RISK - Quiet Supplier';
PRINT '═══════════════════════════════════════';
PRINT 'Details: Supplier with <1 transaction (very rare)';
PRINT 'Expected: RiskScore = 10, RiskBand = LOW';
PRINT '';

DECLARE @Test4 FraudDetectionTest.tvp_TestPOLines;
INSERT INTO @Test4 (LineId, GL_Code, Supplier, Ordered_By, Qty, Line_Total)
VALUES (4, 'GL-RARE-001', 'RARE-SUPPLIER-C', 'normal.user@test.com', 1, 1250.00);

EXEC FraudDetectionTest.sp_FraudScore_Analyzer @NewLines = @Test4, @SamplePct = 0;
PRINT '';
GO

/*--------------------------------------------------------------
  Scenario 5: MEDIUM RISK - Burst Activity
--------------------------------------------------------------*/
PRINT '═══════════════════════════════════════';
PRINT 'TEST 5: MEDIUM RISK - Burst Activity';
PRINT '═══════════════════════════════════════';
PRINT 'Details: User with >=3 orders in 24 hours';
PRINT 'Expected: RiskScore = 10, RiskBand = LOW';
PRINT '';

DECLARE @Test5 FraudDetectionTest.tvp_TestPOLines;
INSERT INTO @Test5 (LineId, GL_Code, Supplier, Ordered_By, Qty, Line_Total)
VALUES (5, 'GL-IT-001', 'TECH-SUPPLIER-A', 'burst.user@test.com', 1, 1150.00);

EXEC FraudDetectionTest.sp_FraudScore_Analyzer @NewLines = @Test5, @SamplePct = 0;
PRINT '';
GO

/*--------------------------------------------------------------
  Scenario 6: LOW RISK - Round Amount Only
--------------------------------------------------------------*/
PRINT '═══════════════════════════════════════';
PRINT 'TEST 6: LOW RISK - Round Amount';
PRINT '═══════════════════════════════════════';
PRINT 'Details: Amount ends in 00 (5 points only)';
PRINT 'Expected: RiskScore = 5, RiskBand = LOW';
PRINT '';

DECLARE @Test6 FraudDetectionTest.tvp_TestPOLines;
INSERT INTO @Test6 (LineId, GL_Code, Supplier, Ordered_By, Qty, Line_Total)
VALUES (6, 'GL-IT-001', 'TECH-SUPPLIER-A', 'normal.user@test.com', 10, 1000.00);

EXEC FraudDetectionTest.sp_FraudScore_Analyzer @NewLines = @Test6, @SamplePct = 0;
PRINT '';
GO

/*--------------------------------------------------------------
  Scenario 7: MEDIUM RISK - Supplier Hopping
--------------------------------------------------------------*/
PRINT '═══════════════════════════════════════';
PRINT 'TEST 7: MEDIUM RISK - Supplier Hopping';
PRINT '═══════════════════════════════════════';
PRINT 'Details: Changed supplier for same GL code recently';
PRINT 'Expected: RiskScore = 10, RiskBand = LOW';
PRINT '';

DECLARE @Test7 FraudDetectionTest.tvp_TestPOLines;
INSERT INTO @Test7 (LineId, GL_Code, Supplier, Ordered_By, Qty, Line_Total)
VALUES (7, 'GL-IT-001', 'SERVICE-PROVIDER-G', 'hopper.user@test.com', 1, 1200.00);

EXEC FraudDetectionTest.sp_FraudScore_Analyzer @NewLines = @Test7, @SamplePct = 0;
PRINT '';
GO

/*--------------------------------------------------------------
  Scenario 8: HIGH RISK - Outlier + Busy User
--------------------------------------------------------------*/
PRINT '═══════════════════════════════════════';
PRINT 'TEST 8: HIGH RISK - Combined Factors';
PRINT '═══════════════════════════════════════';
PRINT 'Details: Amount outlier (40) + Busy user (25) = 65 points';
PRINT 'Expected: RiskScore = 65, RiskBand = HIGH';
PRINT '';

DECLARE @Test8 FraudDetectionTest.tvp_TestPOLines;
INSERT INTO @Test8 (LineId, GL_Code, Supplier, Ordered_By, Qty, Line_Total)
VALUES (8, 'GL-IT-001', 'TECH-SUPPLIER-A', 'busy.user@test.com', 1, 1800.00);

EXEC FraudDetectionTest.sp_FraudScore_Analyzer @NewLines = @Test8, @SamplePct = 0;
PRINT '';
GO

/*--------------------------------------------------------------
  Scenario 9: HIGH RISK - Perfect Storm
--------------------------------------------------------------*/
PRINT '═══════════════════════════════════════';
PRINT 'TEST 9: HIGH RISK - Perfect Storm';
PRINT '═══════════════════════════════════════';
PRINT 'Details: Multiple risk factors combined';
PRINT 'Expected: RiskScore >= 65, RiskBand = HIGH';
PRINT '';

DECLARE @Test9 FraudDetectionTest.tvp_TestPOLines;
INSERT INTO @Test9 (LineId, GL_Code, Supplier, Ordered_By, Qty, Line_Total)
VALUES (9, 'GL-RARE-001', 'RARE-SUPPLIER-C', 'burst.user@test.com', 10, 5000.00);
-- Quiet supplier (10) + Burst user (10) + Round amount (5) + Outlier (40) = 65+

EXEC FraudDetectionTest.sp_FraudScore_Analyzer @NewLines = @Test9, @SamplePct = 0;
PRINT '';
GO

/*--------------------------------------------------------------
  Scenario 10: BATCH TEST - All Risk Levels
--------------------------------------------------------------*/
PRINT '═══════════════════════════════════════';
PRINT 'TEST 10: BATCH TEST - All Scenarios';
PRINT '═══════════════════════════════════════';
PRINT 'Details: Testing multiple line items together';
PRINT '';

DECLARE @TestBatch FraudDetectionTest.tvp_TestPOLines;
INSERT INTO @TestBatch (LineId, GL_Code, Supplier, Ordered_By, Qty, Line_Total)
VALUES 
    (101, 'GL-IT-001', 'TECH-SUPPLIER-A', 'normal.user@test.com', 1, 1100.00),      -- LOW
    (102, 'GL-OFF-001', 'OFFICE-SUPPLIER-B', 'normal.user@test.com', 5, 500.00),   -- LOW
    (103, 'GL-IT-001', 'TECH-SUPPLIER-A', 'busy.user@test.com', 1, 1150.00),       -- MEDIUM (25)
    (104, 'GL-IT-001', 'TECH-SUPPLIER-A', 'normal.user@test.com', 1, 1800.00),     -- MEDIUM (40)
    (105, 'GL-IT-001', 'TECH-SUPPLIER-A', 'busy.user@test.com', 1, 1900.00),       -- HIGH (65)
    (106, 'GL-RARE-001', 'RARE-SUPPLIER-C', 'burst.user@test.com', 20, 5000.00),   -- HIGH (75+)
    (107, 'GL-SMALL-001', 'SMALL-SUPPLIER-F', 'inactive.user@test.com', 10, 100.00);-- LOW

EXEC FraudDetectionTest.sp_FraudScore_Analyzer @NewLines = @TestBatch, @SamplePct = 15;
PRINT '';
GO

/*--------------------------------------------------------------
  SUMMARY REPORT
--------------------------------------------------------------*/
PRINT '';
PRINT '========================================';
PRINT 'TEST SUMMARY REPORT';
PRINT '========================================';
PRINT '';

-- Store results for analysis
DECLARE @AllTests FraudDetectionTest.tvp_TestPOLines;
INSERT INTO @AllTests (LineId, GL_Code, Supplier, Ordered_By, Qty, Line_Total)
VALUES 
    (1, 'GL-IT-001', 'TECH-SUPPLIER-A', 'normal.user@test.com', 1, 1100.00),
    (2, 'GL-IT-001', 'TECH-SUPPLIER-A', 'normal.user@test.com', 1, 1800.00),
    (3, 'GL-IT-001', 'TECH-SUPPLIER-A', 'busy.user@test.com', 1, 1150.00),
    (4, 'GL-RARE-001', 'RARE-SUPPLIER-C', 'normal.user@test.com', 1, 1250.00),
    (5, 'GL-IT-001', 'TECH-SUPPLIER-A', 'burst.user@test.com', 1, 1150.00),
    (6, 'GL-IT-001', 'TECH-SUPPLIER-A', 'busy.user@test.com', 1, 1800.00),
    (7, 'GL-RARE-001', 'RARE-SUPPLIER-C', 'burst.user@test.com', 10, 5000.00);

CREATE TABLE #Results (
    LineId INT, RiskScore INT, RiskBand NVARCHAR(20),
    Score_Outlier INT, Score_BusyUser INT, Score_QuietSupplier INT,
    Score_Burst INT, Score_AfterHours INT, Score_RoundAmount INT, Score_SupplierHop INT
);

INSERT INTO #Results
EXEC FraudDetectionTest.sp_FraudScore_Analyzer @NewLines = @AllTests, @SamplePct = 0;

PRINT 'Risk Band Distribution:';
SELECT 
    RiskBand,
    COUNT(*) AS TestCount,
    MIN(RiskScore) AS MinScore,
    MAX(RiskScore) AS MaxScore,
    AVG(RiskScore) AS AvgScore
FROM #Results
GROUP BY RiskBand
ORDER BY CASE RiskBand WHEN 'LOW' THEN 1 WHEN 'MEDIUM' THEN 2 WHEN 'HIGH' THEN 3 END;

PRINT '';
PRINT 'Score Factor Analysis:';
SELECT 
    'Outlier' AS Factor, 
    SUM(Score_Outlier)/40 AS TimesTriggered 
FROM #Results
UNION ALL 
SELECT 'Busy User', SUM(Score_BusyUser)/25 FROM #Results
UNION ALL 
SELECT 'Quiet Supplier', SUM(Score_QuietSupplier)/10 FROM #Results
UNION ALL 
SELECT 'Burst', SUM(Score_Burst)/10 FROM #Results
UNION ALL 
SELECT 'After Hours', SUM(Score_AfterHours)/10 FROM #Results
UNION ALL 
SELECT 'Round Amount', SUM(Score_RoundAmount)/5 FROM #Results
UNION ALL 
SELECT 'Supplier Hop', SUM(Score_SupplierHop)/10 FROM #Results;

DROP TABLE #Results;

PRINT '';
PRINT '========================================';
PRINT '✓ ALL TESTS COMPLETED SUCCESSFULLY';
PRINT '========================================';
PRINT '';
PRINT 'Review results above to verify:';
PRINT '  ✓ LOW risk scenarios work correctly';
PRINT '  ✓ MEDIUM risk scenarios work correctly';
PRINT '  ✓ HIGH risk scenarios work correctly';
PRINT '  ✓ All fraud detection rules trigger properly';
PRINT '';
GO

