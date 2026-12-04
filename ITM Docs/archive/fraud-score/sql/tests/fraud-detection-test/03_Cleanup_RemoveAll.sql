/****** =================================================================
        COMPLETE CLEANUP - REMOVE ALL TEST OBJECTS
        Part 3 of 3: Revert and remove all test framework components
   ================================================================= ******/

PRINT '';
PRINT '========================================';
PRINT 'CLEANUP: Removing Test Framework';
PRINT '========================================';
PRINT '';
PRINT 'This script will remove:';
PRINT '  - Stored procedures';
PRINT '  - Table-Valued Parameter types';
PRINT '  - All test tables';
PRINT '  - Test schema';
PRINT '';
PRINT 'Starting cleanup...';
PRINT '';

/*--------------------------------------------------------------
  STEP 1: Drop Stored Procedure
--------------------------------------------------------------*/
PRINT 'Step 1: Dropping stored procedure...';

IF OBJECT_ID('FraudDetectionTest.sp_FraudScore_Analyzer', 'P') IS NOT NULL
BEGIN
    DROP PROCEDURE FraudDetectionTest.sp_FraudScore_Analyzer;
    PRINT '  ✓ Stored procedure [sp_FraudScore_Analyzer] dropped';
END
ELSE
BEGIN
    PRINT '  ℹ️  Stored procedure does not exist (nothing to drop)';
END
GO

/*--------------------------------------------------------------
  STEP 2: Drop Table-Valued Parameter Type
--------------------------------------------------------------*/
PRINT '';
PRINT 'Step 2: Dropping TVP type...';

IF EXISTS (SELECT * FROM sys.types WHERE is_table_type = 1 AND name = 'tvp_TestPOLines' AND schema_id = SCHEMA_ID('FraudDetectionTest'))
BEGIN
    DROP TYPE FraudDetectionTest.tvp_TestPOLines;
    PRINT '  ✓ TVP type [tvp_TestPOLines] dropped';
END
ELSE
BEGIN
    PRINT '  ℹ️  TVP type does not exist (nothing to drop)';
END
GO

/*--------------------------------------------------------------
  STEP 3: Drop Tables (in correct order due to foreign keys)
--------------------------------------------------------------*/
PRINT '';
PRINT 'Step 3: Dropping test tables...';

-- Drop tables with foreign key constraints first
IF OBJECT_ID('FraudDetectionTest.POOrderDetails', 'U') IS NOT NULL
BEGIN
    DROP TABLE FraudDetectionTest.POOrderDetails;
    PRINT '  ✓ Table [POOrderDetails] dropped';
END
ELSE
BEGIN
    PRINT '  ℹ️  Table [POOrderDetails] does not exist';
END

IF OBJECT_ID('FraudDetectionTest.POOrders', 'U') IS NOT NULL
BEGIN
    DROP TABLE FraudDetectionTest.POOrders;
    PRINT '  ✓ Table [POOrders] dropped';
END
ELSE
BEGIN
    PRINT '  ℹ️  Table [POOrders] does not exist';
END

-- Drop other tables
IF OBJECT_ID('FraudDetectionTest.BaselineStats', 'U') IS NOT NULL
BEGIN
    DROP TABLE FraudDetectionTest.BaselineStats;
    PRINT '  ✓ Table [BaselineStats] dropped';
END
ELSE
BEGIN
    PRINT '  ℹ️  Table [BaselineStats] does not exist';
END

IF OBJECT_ID('FraudDetectionTest.TestResults', 'U') IS NOT NULL
BEGIN
    DROP TABLE FraudDetectionTest.TestResults;
    PRINT '  ✓ Table [TestResults] dropped';
END
ELSE
BEGIN
    PRINT '  ℹ️  Table [TestResults] does not exist';
END
GO

/*--------------------------------------------------------------
  STEP 4: Drop Schema
--------------------------------------------------------------*/
PRINT '';
PRINT 'Step 4: Dropping test schema...';

IF EXISTS (SELECT * FROM sys.schemas WHERE name = 'FraudDetectionTest')
BEGIN
    DROP SCHEMA FraudDetectionTest;
    PRINT '  ✓ Schema [FraudDetectionTest] dropped';
END
ELSE
BEGIN
    PRINT '  ℹ️  Schema [FraudDetectionTest] does not exist';
END
GO

/*--------------------------------------------------------------
  STEP 5: Verification
--------------------------------------------------------------*/
PRINT '';
PRINT 'Step 5: Verifying cleanup...';

DECLARE @RemainingObjects TABLE (
    ObjectType VARCHAR(50),
    ObjectName NVARCHAR(200)
);

-- Check for remaining objects
INSERT INTO @RemainingObjects
SELECT 'Schema', name FROM sys.schemas WHERE name = 'FraudDetectionTest'
UNION ALL
SELECT 'Table', name FROM sys.tables WHERE schema_id = SCHEMA_ID('FraudDetectionTest')
UNION ALL
SELECT 'Procedure', name FROM sys.procedures WHERE schema_id = SCHEMA_ID('FraudDetectionTest')
UNION ALL
SELECT 'Type', name FROM sys.types WHERE schema_id = SCHEMA_ID('FraudDetectionTest') AND is_table_type = 1;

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
GO

PRINT '';
PRINT '========================================';
PRINT '✓ CLEANUP COMPLETE';
PRINT '========================================';
PRINT '';
PRINT 'All test framework components have been removed.';
PRINT 'No traces of the test environment remain.';
PRINT '';
PRINT 'Summary:';
PRINT '  ✓ Stored procedures removed';
PRINT '  ✓ Table-Valued Parameter types removed';
PRINT '  ✓ All test tables removed';
PRINT '  ✓ Test schema removed';
PRINT '';
GO

