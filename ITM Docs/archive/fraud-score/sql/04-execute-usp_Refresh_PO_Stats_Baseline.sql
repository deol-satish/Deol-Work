GO

DECLARE @StartTime DATETIME2 = GETUTCDATE();

PRINT '========================================';
PRINT 'Executing stored procedure: [dbo].[usp_Refresh_PO_Stats_Baseline]';
PRINT 'Start Time: ' + CONVERT(VARCHAR, @StartTime, 120);
PRINT '========================================';
PRINT '';

-- ========================================
-- Option 1: Full Refresh (truncate and reload all data)
-- ========================================
EXEC dbo.usp_Refresh_PO_Stats_Baseline @FullRefresh = 1;
-- ========================================

-- ========================================
-- Option 2: Incremental Refresh (update/insert only changed rows)
-- Uncomment the below line to use instead:
-- EXEC dbo.usp_Refresh_PO_Stats_Baseline @FullRefresh = 0;
-- ========================================

PRINT '';
PRINT '========================================';
PRINT 'Stored procedure execution completed.';
PRINT 'End Time: ' + CONVERT(VARCHAR, GETUTCDATE(), 120);
PRINT '========================================';
GO
