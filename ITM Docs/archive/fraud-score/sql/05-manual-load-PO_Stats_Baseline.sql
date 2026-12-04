USE [onsitelive-db-dev];
GO

/****** Manual Query to Populate PO_Stats_Baseline Table ******/
-- This is the extracted query from the stored procedure
-- You can run this directly without creating the stored procedure first

SET NOCOUNT ON;

-- OPTION 1: Full Refresh (TRUNCATE and reload)
-- WARNING: This will delete all existing data first!

BEGIN TRANSACTION;

BEGIN TRY
    -- Step 1: Clear existing data
    TRUNCATE TABLE dbo.PO_Stats_Baseline;
    
    PRINT 'Table truncated successfully.';
    
    -- Step 2: Insert all data from the view (filtering out NULL values)
    INSERT INTO dbo.PO_Stats_Baseline
    (
        GL_Code,
        Supplier,
        TxnCount,
        TotalSpend,
        AvgLineTotal,
        Median_LineTotal,
        MAD_LineTotal,
        StdevLineTotal,
        LastUpdated
    )
    SELECT 
        gl_code,
        supplier,
        TxnCount,
        TotalSpend,
        AvgLineTotal,
        Median_LineTotal,
        MAD_LineTotal,
        StdevLineTotal,
        GETUTCDATE() AS LastUpdated
    FROM dbo.v_TestViewPOStats
    WHERE gl_code IS NOT NULL 
      AND supplier IS NOT NULL;  -- Filter out rows with NULL keys
    
    DECLARE @RowCount INT = @@ROWCOUNT;
    
    COMMIT TRANSACTION;
    
    PRINT 'Insert completed successfully!';
    PRINT 'Rows inserted: ' + CAST(@RowCount AS VARCHAR);
    
    -- Show summary
    SELECT 
        COUNT(*) AS TotalRows,
        MIN(LastUpdated) AS OldestUpdate,
        MAX(LastUpdated) AS NewestUpdate,
        COUNT(DISTINCT GL_Code) AS UniqueGLCodes,
        COUNT(DISTINCT Supplier) AS UniqueSuppliers
    FROM dbo.PO_Stats_Baseline;
    
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    
    PRINT 'ERROR: ' + ERROR_MESSAGE();
    THROW;
END CATCH

GO

-- ============================================
-- OPTION 2: Incremental Update (MERGE)
-- This updates existing records and inserts new ones
-- Use this if you want to preserve existing data
-- ============================================

/*
BEGIN TRANSACTION;

BEGIN TRY
    MERGE dbo.PO_Stats_Baseline AS target
    USING (
        SELECT * 
        FROM dbo.v_TestViewPOStats
        WHERE gl_code IS NOT NULL 
          AND supplier IS NOT NULL
    ) AS source
    ON target.GL_Code = source.gl_code 
       AND target.Supplier = source.supplier
    WHEN MATCHED THEN
        UPDATE SET
            TxnCount = source.TxnCount,
            TotalSpend = source.TotalSpend,
            AvgLineTotal = source.AvgLineTotal,
            Median_LineTotal = source.Median_LineTotal,
            MAD_LineTotal = source.MAD_LineTotal,
            StdevLineTotal = source.StdevLineTotal,
            LastUpdated = GETUTCDATE()
    WHEN NOT MATCHED BY TARGET THEN
        INSERT 
        (
            GL_Code,
            Supplier,
            TxnCount,
            TotalSpend,
            AvgLineTotal,
            Median_LineTotal,
            MAD_LineTotal,
            StdevLineTotal,
            LastUpdated
        )
        VALUES
        (
            source.gl_code,
            source.supplier,
            source.TxnCount,
            source.TotalSpend,
            source.AvgLineTotal,
            source.Median_LineTotal,
            source.MAD_LineTotal,
            source.StdevLineTotal,
            GETUTCDATE()
        );
    
    DECLARE @RowCount INT = @@ROWCOUNT;
    
    COMMIT TRANSACTION;
    
    PRINT 'Merge completed successfully!';
    PRINT 'Rows affected: ' + CAST(@RowCount AS VARCHAR);
    
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    
    PRINT 'ERROR: ' + ERROR_MESSAGE();
    THROW;
END CATCH
*/

GO

