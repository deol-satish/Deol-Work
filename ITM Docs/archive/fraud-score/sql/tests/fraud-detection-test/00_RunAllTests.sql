/****** =================================================================
        FRAUD DETECTION TEST FRAMEWORK - COMPLETE RUN
        Master script that runs setup, tests, and cleanup in sequence
   ================================================================= ******/

PRINT '';
PRINT '========================================';
PRINT 'FRAUD DETECTION TEST FRAMEWORK';
PRINT 'Complete Test Run';
PRINT '========================================';
PRINT '';
PRINT 'This script will:';
PRINT '  1. Setup test environment';
PRINT '  2. Run all test scenarios';
PRINT '  3. Display summary results';
PRINT '  4. Cleanup test objects';
PRINT '';
PRINT 'Starting in 3 seconds...';
WAITFOR DELAY '00:00:03';
PRINT '';
GO

/*--------------------------------------------------------------
  PHASE 1: Setup (from 01_Setup_TestFramework.sql)
--------------------------------------------------------------*/
:r "01_Setup_TestFramework.sql"
GO

/*--------------------------------------------------------------
  PHASE 2: Run Tests (from 02_Run_TestScenarios.sql)
--------------------------------------------------------------*/
:r "02_Run_TestScenarios.sql"
GO

/*--------------------------------------------------------------
  PHASE 3: Cleanup (from 03_Cleanup_RemoveAll.sql)
--------------------------------------------------------------*/
:r "03_Cleanup_RemoveAll.sql"
GO

PRINT '';
PRINT '========================================';
PRINT '✓ COMPLETE TEST RUN FINISHED';
PRINT '========================================';
GO

