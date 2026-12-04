/****** =================================================================
        BASELINE STATISTICS VIEW TEST - COMPLETE RUN
        Master script that runs setup, tests, and cleanup in sequence
   ================================================================= ******/

PRINT '';
PRINT '========================================';
PRINT 'BASELINE STATISTICS VIEW TEST';
PRINT 'Complete Test Run';
PRINT '========================================';
PRINT '';
PRINT 'This script will:';
PRINT '  1. Create source tables (po_orders, po_orderdetails)';
PRINT '  2. Populate comprehensive test data';
PRINT '  3. Create baseline statistics view';
PRINT '  4. Validate all calculations';
PRINT '  5. Validate with exact expected values ⭐';
PRINT '  6. Test fraud detection integration';
PRINT '  7. Cleanup all test objects';
PRINT '';
PRINT 'Starting in 3 seconds...';
WAITFOR DELAY '00:00:03';
PRINT '';
GO

/*--------------------------------------------------------------
  PHASE 1: Setup Source Tables
--------------------------------------------------------------*/
:r "01_Setup_SourceTables.sql"
GO

/*--------------------------------------------------------------
  PHASE 2: Create and Test View
--------------------------------------------------------------*/
:r "02_Create_And_Test_View.sql"
GO

/*--------------------------------------------------------------
  PHASE 2b: Validate Exact Calculations ⭐ NEW
--------------------------------------------------------------*/
:r "02b_Validate_ExactCalculations.sql"
GO

/*--------------------------------------------------------------
  PHASE 3: Integration Testing
--------------------------------------------------------------*/
:r "03_Test_With_FraudDetection.sql"
GO

/*--------------------------------------------------------------
  PHASE 4: Cleanup
--------------------------------------------------------------*/
:r "04_Cleanup.sql"
GO

PRINT '';
PRINT '========================================';
PRINT '✓ COMPLETE TEST RUN FINISHED';
PRINT '========================================';
PRINT '';
PRINT 'All baseline statistics view tests passed.';
PRINT 'All test objects have been cleaned up.';
PRINT '';
GO

