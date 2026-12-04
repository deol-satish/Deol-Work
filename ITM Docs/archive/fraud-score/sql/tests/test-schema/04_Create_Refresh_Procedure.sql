-- ============================================
-- Create Refresh Procedure for TestSchema
-- ============================================

SET NOCOUNT ON;

PRINT '========================================';
PRINT 'Creating Refresh Procedure';
PRINT '========================================';
PRINT '';

IF OBJECT_ID('TestSchema.usp_Refresh_PO_Stats_Baseline', 'P') IS NOT NULL
    DROP PROCEDURE TestSchema.usp_Refresh_PO_Stats_Baseline;
GO

CREATE PROCEDURE TestSchema.usp_Refresh_PO_Stats_Baseline
    @FullRefresh BIT = 1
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
            PRINT 'Starting FULL refresh of PO_Stats_Baseline...';
            PRINT 'Time: ' + CONVERT(VARCHAR, @StartTime, 120);
            
            TRUNCATE TABLE TestSchema.PO_Stats_Baseline;
            
            PRINT 'Table truncated. Computing statistics from view...';
            
            INSERT INTO TestSchema.PO_Stats_Baseline
            (
                GL_Code, Supplier, TxnCount, TotalSpend,
                AvgLineTotal, Median_LineTotal, MAD_LineTotal, StdevLineTotal, LastUpdated
            )
            SELECT 
                gl_code, supplier, TxnCount, TotalSpend,
                AvgLineTotal, Median_LineTotal, MAD_LineTotal, StdevLineTotal,
                GETUTCDATE() AS LastUpdated
            FROM TestSchema.v_TestViewPOStats
            WHERE gl_code IS NOT NULL 
              AND supplier IS NOT NULL;
            
            SET @RowCount = @@ROWCOUNT;
            
            PRINT 'Full refresh completed.';
            PRINT 'Rows inserted: ' + CAST(@RowCount AS VARCHAR);
        END
        ELSE
        BEGIN
            PRINT 'Starting INCREMENTAL refresh of PO_Stats_Baseline...';
            PRINT 'Time: ' + CONVERT(VARCHAR, @StartTime, 120);
            
            MERGE TestSchema.PO_Stats_Baseline AS target
            USING (
                SELECT * 
                FROM TestSchema.v_TestViewPOStats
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
                    GL_Code, Supplier, TxnCount, TotalSpend,
                    AvgLineTotal, Median_LineTotal, MAD_LineTotal, StdevLineTotal, LastUpdated
                )
                VALUES
                (
                    source.gl_code, source.supplier, source.TxnCount, source.TotalSpend,
                    source.AvgLineTotal, source.Median_LineTotal, source.MAD_LineTotal, source.StdevLineTotal,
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
        PRINT '========================================';
        
        SELECT 
            COUNT(*) AS TotalRows,
            MIN(LastUpdated) AS OldestUpdate,
            MAX(LastUpdated) AS NewestUpdate,
            COUNT(DISTINCT GL_Code) AS UniqueGLCodes,
            COUNT(DISTINCT Supplier) AS UniqueSuppliers
        FROM TestSchema.PO_Stats_Baseline;
        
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

PRINT '✓ Created procedure: TestSchema.usp_Refresh_PO_Stats_Baseline';
PRINT '';

GO

