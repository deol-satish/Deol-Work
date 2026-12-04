-- ============================================
-- Master Test Script - Run All Tests
-- ============================================
-- Runs all test scripts in the correct order

SET NOCOUNT ON;

PRINT '========================================';
PRINT 'Master Test Script - Complete Test Suite';
PRINT '========================================';
PRINT 'This script will run all tests in sequence:';
PRINT '  1. Create test schema and tables';
PRINT '  2. Insert test data';
PRINT '  3. Test view';
PRINT '  4. Create refresh procedure';
PRINT '  5. Create stored procedure';
PRINT '  6. Test table and refresh';
PRINT '  7. Test stored procedure';
PRINT '';
PRINT 'Press Ctrl+C to cancel, or wait 5 seconds...';
PRINT '';

WAITFOR DELAY '00:00:05';

PRINT '';
PRINT '========================================';
PRINT 'Starting test sequence...';
PRINT '========================================';
PRINT '';

------------------------------------------------------------
-- Step 1: Create Schema and Tables
------------------------------------------------------------
PRINT '';
PRINT '╔════════════════════════════════════════╗';
PRINT '║  STEP 1: Create Schema and Tables     ║';
PRINT '╚════════════════════════════════════════╝';
PRINT '';

:r "Optimise Speed Enhanced SQL Files\Test Scripts\01_Create_Test_Schema_And_Tables.sql"

PRINT '';

------------------------------------------------------------
-- Step 2: Insert Test Data
------------------------------------------------------------
PRINT '';
PRINT '╔════════════════════════════════════════╗';
PRINT '║  STEP 2: Insert Test Data             ║';
PRINT '╚════════════════════════════════════════╝';
PRINT '';

:r "Optimise Speed Enhanced SQL Files\Test Scripts\02_Insert_Test_Data.sql"

PRINT '';

------------------------------------------------------------
-- Step 3: Test View
------------------------------------------------------------
PRINT '';
PRINT '╔════════════════════════════════════════╗';
PRINT '║  STEP 3: Test View                     ║';
PRINT '╚════════════════════════════════════════╝';
PRINT '';

:r "Optimise Speed Enhanced SQL Files\Test Scripts\03_Test_View.sql"

PRINT '';

------------------------------------------------------------
-- Step 4: Create Refresh Procedure
------------------------------------------------------------
PRINT '';
PRINT '╔════════════════════════════════════════╗';
PRINT '║  STEP 4: Create Refresh Procedure     ║';
PRINT '╚════════════════════════════════════════╝';
PRINT '';

:r "Optimise Speed Enhanced SQL Files\Test Scripts\04_Create_Refresh_Procedure.sql"

PRINT '';

------------------------------------------------------------
-- Step 5: Create Stored Procedure
------------------------------------------------------------
PRINT '';
PRINT '╔════════════════════════════════════════╗';
PRINT '║  STEP 5: Create Stored Procedure      ║';
PRINT '╚════════════════════════════════════════╝';
PRINT '';

:r "Optimise Speed Enhanced SQL Files\Test Scripts\05_Create_Stored_Procedure.sql"

PRINT '';

------------------------------------------------------------
-- Step 6: Test Table and Refresh
------------------------------------------------------------
PRINT '';
PRINT '╔════════════════════════════════════════╗';
PRINT '║  STEP 6: Test Table and Refresh       ║';
PRINT '╚════════════════════════════════════════╝';
PRINT '';

:r "Optimise Speed Enhanced SQL Files\Test Scripts\06_Test_Table_And_Refresh.sql"

PRINT '';

------------------------------------------------------------
-- Step 7: Test Stored Procedure
------------------------------------------------------------
PRINT '';
PRINT '╔════════════════════════════════════════╗';
PRINT '║  STEP 7: Test Stored Procedure         ║';
PRINT '╚════════════════════════════════════════╝';
PRINT '';

:r "Optimise Speed Enhanced SQL Files\Test Scripts\07_Test_Stored_Procedure.sql"

PRINT '';

------------------------------------------------------------
-- Summary
------------------------------------------------------------
PRINT '';
PRINT '========================================';
PRINT 'All Tests Complete!';
PRINT '========================================';
PRINT '';
PRINT 'Summary:';
PRINT '  ✓ Test schema and tables created';
PRINT '  ✓ Test data inserted';
PRINT '  ✓ View tested';
PRINT '  ✓ Refresh procedure created';
PRINT '  ✓ Stored procedure created';
PRINT '  ✓ Table populated and verified';
PRINT '  ✓ Stored procedure tested with multiple scenarios';
PRINT '';
PRINT 'To clean up everything, run:';
PRINT '  99_Revert_Everything.sql';
PRINT '';

GO
