/****** =================================================================
        BASELINE STATISTICS VIEW TEST - CLEANUP
        Part 4: Remove all test objects
   ================================================================= ******/

PRINT '';
PRINT '========================================';
PRINT 'CLEANUP: Removing Baseline Test Objects';
PRINT '========================================';
PRINT '';

/*--------------------------------------------------------------
  STEP 1: Drop Stored Procedures
--------------------------------------------------------------*/
PRINT 'Step 1: Dropping stored procedures...';

IF OBJECT_ID('BaselineStatsTest.sp_Test_FraudDetection', 'P') IS NOT NULL
BEGIN
    DROP PROCEDURE BaselineStatsTest.sp_Test_FraudDetection;
    PRINT '  ✓ Procedure [sp_Test_FraudDetection] dropped';
END

/*--------------------------------------------------------------
  STEP 2: Drop Views
--------------------------------------------------------------*/
PRINT '';
PRINT 'Step 2: Dropping views...';

IF OBJECT_ID('BaselineStatsTest.v_PO_Baseline_Stats', 'V') IS NOT NULL
BEGIN
    DROP VIEW BaselineStatsTest.v_PO_Baseline_Stats;
    PRINT '  ✓ View [v_PO_Baseline_Stats] dropped';
END

/*--------------------------------------------------------------
  STEP 3: Drop TVP Types
--------------------------------------------------------------*/
PRINT '';
PRINT 'Step 3: Dropping TVP types...';

IF EXISTS (SELECT * FROM sys.types WHERE is_table_type = 1 AND name = 'tvp_IntegratedTest' AND schema_id = SCHEMA_ID('BaselineStatsTest'))
BEGIN
    DROP TYPE BaselineStatsTest.tvp_IntegratedTest;
    PRINT '  ✓ TVP type [tvp_IntegratedTest] dropped';
END

/*--------------------------------------------------------------
  STEP 4: Drop Tables
--------------------------------------------------------------*/
PRINT '';
PRINT 'Step 4: Dropping tables...';

-- Drop detail table first (has foreign key)
IF OBJECT_ID('BaselineStatsTest.po_orderdetails', 'U') IS NOT NULL
BEGIN
    DROP TABLE BaselineStatsTest.po_orderdetails;
    PRINT '  ✓ Table [po_orderdetails] dropped';
END

-- Drop orders table
IF OBJECT_ID('BaselineStatsTest.po_orders', 'U') IS NOT NULL
BEGIN
    DROP TABLE BaselineStatsTest.po_orders;
    PRINT '  ✓ Table [po_orders] dropped';
END

-- Drop validation table
IF OBJECT_ID('BaselineStatsTest.ExpectedResults', 'U') IS NOT NULL
BEGIN
    DROP TABLE BaselineStatsTest.ExpectedResults;
    PRINT '  ✓ Table [ExpectedResults] dropped';
END

/*--------------------------------------------------------------
  STEP 5: Drop Schema
--------------------------------------------------------------*/
PRINT '';
PRINT 'Step 5: Dropping schema...';

IF EXISTS (SELECT * FROM sys.schemas WHERE name = 'BaselineStatsTest')
BEGIN
    DROP SCHEMA BaselineStatsTest;
    PRINT '  ✓ Schema [BaselineStatsTest] dropped';
END

/*--------------------------------------------------------------
  STEP 6: Verification
--------------------------------------------------------------*/
PRINT '';
PRINT 'Step 6: Verifying cleanup...';

DECLARE @RemainingObjects TABLE (
    ObjectType VARCHAR(50),
    ObjectName NVARCHAR(200)
);

INSERT INTO @RemainingObjects
SELECT 'Schema', name FROM sys.schemas WHERE name = 'BaselineStatsTest'
UNION ALL
SELECT 'Table', name FROM sys.tables WHERE schema_id = SCHEMA_ID('BaselineStatsTest')
UNION ALL
SELECT 'View', name FROM sys.views WHERE schema_id = SCHEMA_ID('BaselineStatsTest')
UNION ALL
SELECT 'Procedure', name FROM sys.procedures WHERE schema_id = SCHEMA_ID('BaselineStatsTest')
UNION ALL
SELECT 'Type', name FROM sys.types WHERE schema_id = SCHEMA_ID('BaselineStatsTest') AND is_table_type = 1;

IF EXISTS (SELECT 1 FROM @RemainingObjects)
BEGIN
    PRINT '  ⚠️  WARNING: Some objects still exist:';
    SELECT '    - ' + ObjectType + ': ' + ObjectName AS RemainingObject 
    FROM @RemainingObjects;
END
ELSE
BEGIN
    PRINT '  ✓ All test objects successfully removed';
END

PRINT '';
PRINT '========================================';
PRINT '✓ CLEANUP COMPLETE';
PRINT '========================================';
PRINT '';
PRINT 'All baseline statistics test objects removed:';
PRINT '  ✓ Stored procedures removed';
PRINT '  ✓ Views removed';
PRINT '  ✓ TVP types removed';
PRINT '  ✓ Source tables removed (po_orders, po_orderdetails)';
PRINT '  ✓ Validation tables removed (ExpectedResults)';
PRINT '  ✓ Schema removed';
PRINT '';
GO

