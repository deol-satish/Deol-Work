-- ============================================
-- Revert Everything - Clean Up Test Schema
-- ============================================
-- This script removes all test objects created in TestSchema
-- WARNING: This will delete all test data and objects!

SET NOCOUNT ON;

PRINT '========================================';
PRINT 'Reverting Test Schema - Removing All Test Objects';
PRINT '========================================';
PRINT '';
PRINT 'WARNING: This will delete all test data and objects in TestSchema!';
PRINT 'Press Ctrl+C to cancel, or wait 5 seconds...';
PRINT '';

WAITFOR DELAY '00:00:05';

PRINT '';
PRINT 'Starting cleanup...';
PRINT '';

------------------------------------------------------------
-- 1️⃣ Drop Stored Procedures
------------------------------------------------------------
PRINT 'Dropping stored procedures...';

IF OBJECT_ID('TestSchema.sp_PO_FraudScore_Advanced', 'P') IS NOT NULL
BEGIN
    DROP PROCEDURE TestSchema.sp_PO_FraudScore_Advanced;
    PRINT '  ✓ Dropped: TestSchema.sp_PO_FraudScore_Advanced';
END

IF OBJECT_ID('TestSchema.usp_Refresh_PO_Stats_Baseline', 'P') IS NOT NULL
BEGIN
    DROP PROCEDURE TestSchema.usp_Refresh_PO_Stats_Baseline;
    PRINT '  ✓ Dropped: TestSchema.usp_Refresh_PO_Stats_Baseline';
END

PRINT '';

------------------------------------------------------------
-- 2️⃣ Drop Views
------------------------------------------------------------
PRINT 'Dropping views...';

IF OBJECT_ID('TestSchema.v_TestViewPOStats', 'V') IS NOT NULL
BEGIN
    DROP VIEW TestSchema.v_TestViewPOStats;
    PRINT '  ✓ Dropped: TestSchema.v_TestViewPOStats';
END

PRINT '';

------------------------------------------------------------
-- 3️⃣ Drop Tables (in correct order due to foreign keys)
------------------------------------------------------------
PRINT 'Dropping tables...';

IF OBJECT_ID('TestSchema.PO_Stats_Baseline', 'U') IS NOT NULL
BEGIN
    DROP TABLE TestSchema.PO_Stats_Baseline;
    PRINT '  ✓ Dropped: TestSchema.PO_Stats_Baseline';
END

IF OBJECT_ID('TestSchema.po_orderdetails', 'U') IS NOT NULL
BEGIN
    DROP TABLE TestSchema.po_orderdetails;
    PRINT '  ✓ Dropped: TestSchema.po_orderdetails';
END

IF OBJECT_ID('TestSchema.po_orders', 'U') IS NOT NULL
BEGIN
    DROP TABLE TestSchema.po_orders;
    PRINT '  ✓ Dropped: TestSchema.po_orders';
END

PRINT '';

------------------------------------------------------------
-- 4️⃣ Drop Table Types
------------------------------------------------------------
PRINT 'Dropping table types...';

IF TYPE_ID(N'TestSchema.tvp_NewPOLines') IS NOT NULL
BEGIN
    DROP TYPE TestSchema.tvp_NewPOLines;
    PRINT '  ✓ Dropped: TestSchema.tvp_NewPOLines';
END

PRINT '';

------------------------------------------------------------
-- 5️⃣ Drop Schema (if empty)
------------------------------------------------------------
PRINT 'Checking if schema is empty...';

-- Check if any objects remain in the schema
IF NOT EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE schema_id = SCHEMA_ID('TestSchema')
)
BEGIN
    IF SCHEMA_ID('TestSchema') IS NOT NULL
    BEGIN
        DROP SCHEMA TestSchema;
        PRINT '  ✓ Dropped: TestSchema (schema was empty)';
    END
END
ELSE
BEGIN
    PRINT '  ⚠ Schema TestSchema still contains objects:';
    SELECT 
        OBJECT_SCHEMA_NAME(object_id) AS SchemaName,
        name AS ObjectName,
        type_desc AS ObjectType
    FROM sys.objects
    WHERE schema_id = SCHEMA_ID('TestSchema')
    ORDER BY type_desc, name;
    PRINT '  Please remove these objects manually before dropping the schema.';
END

PRINT '';

------------------------------------------------------------
-- Summary
------------------------------------------------------------
PRINT '========================================';
PRINT 'Cleanup Summary';
PRINT '========================================';
PRINT '';

-- Verify cleanup
DECLARE @RemainingObjects INT;
SELECT @RemainingObjects = COUNT(*)
FROM sys.objects
WHERE schema_id = SCHEMA_ID('TestSchema');

IF @RemainingObjects = 0 AND SCHEMA_ID('TestSchema') IS NULL
BEGIN
    PRINT '✓ SUCCESS: All test objects removed successfully!';
    PRINT '  TestSchema has been completely removed.';
END
ELSE IF @RemainingObjects = 0
BEGIN
    PRINT '✓ SUCCESS: All test objects removed!';
    PRINT '  TestSchema is empty but still exists.';
    PRINT '  You can manually drop it with: DROP SCHEMA TestSchema;';
END
ELSE
BEGIN
    PRINT '⚠ WARNING: Some objects remain in TestSchema:';
    PRINT '  Remaining objects: ' + CAST(@RemainingObjects AS VARCHAR);
    PRINT '  Please review and remove manually if needed.';
END

PRINT '';
PRINT '========================================';
PRINT 'Revert complete!';
PRINT '========================================';
GO

