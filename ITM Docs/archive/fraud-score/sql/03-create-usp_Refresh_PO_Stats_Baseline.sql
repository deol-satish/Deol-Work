USE [onsitelive-db-dev];
GO

/****** Object:  StoredProcedure [dbo].[usp_Refresh_PO_Stats_Baseline]    ******/
-- This stored procedure refreshes the PO_Stats_Baseline table
-- by recalculating statistics from the source view
-- Run this periodically (e.g., via SQL Agent job) to keep data current

SET ANSI_NULLS ON;
GO

SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE [dbo].[usp_Refresh_PO_Stats_Baseline]
    @FullRefresh BIT = 1  -- 1 = Full refresh (TRUNCATE and reload), 0 = Incremental update
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @StartTime DATETIME2 = GETUTCDATE();
    DECLARE @RowCount INT;
    DECLARE @ErrorMessage NVARCHAR(4000);
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        IF @FullRefresh = 1
        BEGIN
            -- Full refresh: Clear and reload all data
            PRINT 'Starting FULL refresh of PO_Stats_Baseline...';
            PRINT 'Time: ' + CONVERT(VARCHAR, @StartTime, 120);
            
            TRUNCATE TABLE dbo.PO_Stats_Baseline;
            
            PRINT 'Table truncated. Computing statistics from view...';
            
            -- Insert all data from the view (filtering out NULL values)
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
            
            SET @RowCount = @@ROWCOUNT;
            
            PRINT 'Full refresh completed.';
            PRINT 'Rows inserted: ' + CAST(@RowCount AS VARCHAR);
        END
        ELSE
        BEGIN
            -- Incremental refresh: Update existing, insert new
            PRINT 'Starting INCREMENTAL refresh of PO_Stats_Baseline...';
            PRINT 'Time: ' + CONVERT(VARCHAR, @StartTime, 120);
            
            -- Use MERGE to handle updates and inserts (filtering out NULL values)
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
            
            SET @RowCount = @@ROWCOUNT;
            
            PRINT 'Incremental refresh completed.';
            PRINT 'Rows affected: ' + CAST(@RowCount AS VARCHAR);
        END
        
        COMMIT TRANSACTION;
        
        DECLARE @EndTime DATETIME2 = GETUTCDATE();
        DECLARE @DurationSeconds INT = DATEDIFF(SECOND, @StartTime, @EndTime);
        
        PRINT '';
        PRINT '========================================';
        PRINT 'Refresh completed successfully!';
        PRINT 'Duration: ' + CAST(@DurationSeconds AS VARCHAR) + ' seconds';
        PRINT 'End time: ' + CONVERT(VARCHAR, @EndTime, 120);
        PRINT '========================================';
        
        -- Return summary statistics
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
        
        SET @ErrorMessage = ERROR_MESSAGE();
        PRINT 'ERROR: ' + @ErrorMessage;
        
        RAISERROR(@ErrorMessage, 16, 1);
    END CATCH
END
GO

-- Grant execute permissions (adjust as needed for your environment)
-- GRANT EXECUTE ON [dbo].[usp_Refresh_PO_Stats_Baseline] TO [YourAppRole];
GO

