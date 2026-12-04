# Fraud score: alternative baseline design (PO_Baseline_Stats, not adopted)

A fuller performance design suggested by Cursor: a PO_Baseline_Stats table with a lookback window, a minimum-transaction filter, a job log table and a daily SQL Agent job. It was not adopted; the simpler PO_Stats_Baseline design in sql/ was used instead. Archived: the fraud-score work is no longer in use. SQL inside the code blocks is kept as Cursor wrote it.

## COMPLETE PERFORMANCE OPTIMIZATION GUIDE

### Step-by-Step Implementation to Improve `sp_PO_FraudScore_Advanced` Performance

---

## STEP 1: CREATE MATERIALIZED BASELINE STATISTICS TABLE

```sql
USE [onsitelive-db-dev];
GO

/****** Step 1: Create the materialized statistics table ******/
CREATE TABLE [dbo].[PO_Baseline_Stats]
(
    -- Primary identifiers
    [GL_Code]           NVARCHAR(100) NOT NULL,
    [Supplier]          NVARCHAR(100) NOT NULL,

    -- Statistical metrics
    [TxnCount]          BIGINT        NOT NULL DEFAULT 0,
    [TotalSpend]        MONEY         NULL,
    [AvgLineTotal]      MONEY         NULL,
    [Median_LineTotal]  DECIMAL(18,2) NULL,
    [MAD_LineTotal]     DECIMAL(18,2) NULL,
    [StdevLineTotal]    MONEY         NULL,

    -- Metadata
    [DataAsOf]          DATE          NOT NULL,
    [LastUpdated]       DATETIME2(7)  NOT NULL DEFAULT GETUTCDATE(),
    [RowCount_Source]   INT           NULL,  -- For quality checks

    -- Primary key
    CONSTRAINT [PK_PO_Baseline_Stats] PRIMARY KEY CLUSTERED
    (
        [GL_Code] ASC,
        [Supplier] ASC
    )
) ON [PRIMARY];
GO

/****** Step 1.1: Create optimized indexes ******/

-- Index for fast lookups during fraud detection
CREATE NONCLUSTERED INDEX [IX_Baseline_Lookup]
ON [dbo].[PO_Baseline_Stats] ([GL_Code], [Supplier])
INCLUDE ([Median_LineTotal], [MAD_LineTotal], [AvgLineTotal], [StdevLineTotal]);
GO

-- Index for queries filtering by supplier
CREATE NONCLUSTERED INDEX [IX_Baseline_Supplier]
ON [dbo].[PO_Baseline_Stats] ([Supplier], [GL_Code])
INCLUDE ([Median_LineTotal], [MAD_LineTotal]);
GO

-- Index for monitoring/admin queries
CREATE NONCLUSTERED INDEX [IX_Baseline_LastUpdated]
ON [dbo].[PO_Baseline_Stats] ([LastUpdated] DESC)
INCLUDE ([GL_Code], [Supplier], [TxnCount]);
GO

PRINT '✓ Step 1 Complete: Materialized table created with indexes';
GO
```

---

## STEP 2: CREATE THE REFRESH STORED PROCEDURE

```sql
USE [onsitelive-db-dev];
GO

/****** Step 2: Create procedure to refresh baseline statistics ******/
CREATE OR ALTER PROCEDURE [dbo].[usp_Refresh_PO_Baseline_Stats]
    @LookbackMonths INT = 24,  -- How many months of history to analyze
    @MinTransactions INT = 3,  -- Minimum transactions to calculate stats
    @DebugMode BIT = 0         -- Set to 1 for verbose output
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @StartTime DATETIME2 = GETUTCDATE();
    DECLARE @RowsInserted INT = 0;
    DECLARE @ErrorMessage NVARCHAR(4000);
    DECLARE @CutoffDate DATETIME;

    BEGIN TRY
        -- Calculate cutoff date
        SET @CutoffDate = DATEADD(MONTH, -@LookbackMonths, GETUTCDATE());

        IF @DebugMode = 1
        BEGIN
            PRINT '========================================';
            PRINT 'Starting Baseline Statistics Refresh';
            PRINT '========================================';
            PRINT 'Start Time: ' + CONVERT(VARCHAR(30), @StartTime, 121);
            PRINT 'Cutoff Date: ' + CONVERT(VARCHAR(30), @CutoffDate, 121);
            PRINT 'Lookback Months: ' + CAST(@LookbackMonths AS VARCHAR(10));
        END

        -- Start transaction
        BEGIN TRANSACTION;

        /*--------------------------------------------------------------
          Step 2.1: Clear existing data
        --------------------------------------------------------------*/
        IF @DebugMode = 1 PRINT 'Truncating existing baseline stats...';

        TRUNCATE TABLE [dbo].[PO_Baseline_Stats];

        /*--------------------------------------------------------------
          Step 2.2: Insert fresh statistics using optimized view logic
        --------------------------------------------------------------*/
        IF @DebugMode = 1 PRINT 'Calculating new baseline statistics...';

        ;WITH
            Base AS
            (
                SELECT
                    d.gl_code,
                    o.supplier,
                    d.line_total
                FROM ORGOUATRepl.dbo.po_orderdetails AS d
                INNER JOIN ORGOUATRepl.dbo.po_orders AS o
                    ON o.po_number = d.po_number
                WHERE o.status = 'COMPLETED'
                  AND o.po_date >= @CutoffDate  -- ✅ Date filter for performance
                  AND d.line_total > 0          -- ✅ Exclude zero/negative amounts
            ),

            -- 1️⃣ Median per group
            MedianStage AS
            (
                SELECT
                    gl_code,
                    supplier,
                    line_total,
                    PERCENTILE_CONT(0.5)
                    WITHIN GROUP (ORDER BY line_total)
                    OVER (PARTITION BY gl_code, supplier) AS MedianLineTotal
                FROM Base
            ),

            -- 2️⃣ Materialize median
            MedianCalc AS
            (
                SELECT
                    gl_code,
                    supplier,
                    line_total,
                    MedianLineTotal
                FROM MedianStage
            ),

            -- 3️⃣ Compute absolute deviation
            DeviationCalc AS
            (
                SELECT
                    gl_code,
                    supplier,
                    line_total,
                    MedianLineTotal,
                    ABS(line_total - MedianLineTotal) AS AbsDeviation
                FROM MedianCalc
            ),

            -- 4️⃣ Compute MAD
            MADCalc AS
            (
                SELECT
                    gl_code,
                    supplier,
                    line_total,
                    MedianLineTotal,
                    PERCENTILE_CONT(0.5)
                    WITHIN GROUP (ORDER BY AbsDeviation)
                    OVER (PARTITION BY gl_code, supplier) AS MAD_LineTotal
                FROM DeviationCalc
            ),

            -- 5️⃣ Final aggregation with quality filter
            AggregatedStats AS
            (
                SELECT
                    gl_code,
                    supplier,
                    COUNT_BIG(*) AS TxnCount,
                    SUM(line_total) AS TotalSpend,
                    AVG(CAST(line_total AS MONEY)) AS AvgLineTotal,
                    MAX(MedianLineTotal) AS Median_LineTotal,
                    MAX(MAD_LineTotal) AS MAD_LineTotal,
                    STDEV(CAST(line_total AS MONEY)) AS StdevLineTotal,
                    COUNT(*) AS RowCount_Source
                FROM MADCalc
                GROUP BY gl_code, supplier
                HAVING COUNT(*) >= @MinTransactions  -- ✅ Quality threshold
            )

        -- Insert into materialized table
        INSERT INTO [dbo].[PO_Baseline_Stats]
        (
            GL_Code,
            Supplier,
            TxnCount,
            TotalSpend,
            AvgLineTotal,
            Median_LineTotal,
            MAD_LineTotal,
            StdevLineTotal,
            DataAsOf,
            LastUpdated,
            RowCount_Source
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
            CAST(GETUTCDATE() AS DATE) AS DataAsOf,
            GETUTCDATE() AS LastUpdated,
            RowCount_Source
        FROM AggregatedStats;

        SET @RowsInserted = @@ROWCOUNT;

        -- Commit transaction
        COMMIT TRANSACTION;

        /*--------------------------------------------------------------
          Step 2.3: Log success and statistics
        --------------------------------------------------------------*/
        DECLARE @Duration INT = DATEDIFF(SECOND, @StartTime, GETUTCDATE());

        PRINT '========================================';
        PRINT '✓ Baseline Statistics Refresh Complete';
        PRINT '========================================';
        PRINT 'Rows Inserted: ' + CAST(@RowsInserted AS VARCHAR(20));
        PRINT 'Duration: ' + CAST(@Duration AS VARCHAR(10)) + ' seconds';
        PRINT 'End Time: ' + CONVERT(VARCHAR(30), GETUTCDATE(), 121);
        PRINT '========================================';

        -- Optional: Insert into audit log table
        INSERT INTO [dbo].[JobExecutionLog] (JobName, Status, RowsProcessed, DurationSeconds, ExecutionTime)
        VALUES ('usp_Refresh_PO_Baseline_Stats', 'SUCCESS', @RowsInserted, @Duration, GETUTCDATE());

    END TRY
    BEGIN CATCH
        -- Rollback on error
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        -- Capture error details
        SET @ErrorMessage =
            'Error refreshing baseline stats: ' + ERROR_MESSAGE() +
            ' (Line ' + CAST(ERROR_LINE() AS VARCHAR(10)) + ')';

        PRINT '❌ ERROR: ' + @ErrorMessage;

        -- Log error
        INSERT INTO [dbo].[JobExecutionLog] (JobName, Status, ErrorMessage, ExecutionTime)
        VALUES ('usp_Refresh_PO_Baseline_Stats', 'FAILED', @ErrorMessage, GETUTCDATE());

        -- Re-throw error
        RAISERROR(@ErrorMessage, 16, 1);

    END CATCH
END
GO

PRINT '✓ Step 2 Complete: Refresh procedure created';
GO
```

---

## STEP 3: CREATE JOB EXECUTION LOG TABLE (Optional but Recommended)

```sql
USE [onsitelive-db-dev];
GO

/****** Step 3: Create audit/logging table ******/
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[JobExecutionLog]'))
BEGIN
    CREATE TABLE [dbo].[JobExecutionLog]
    (
        [LogId]           INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        [JobName]         NVARCHAR(200) NOT NULL,
        [Status]          NVARCHAR(50) NOT NULL,  -- SUCCESS, FAILED, WARNING
        [RowsProcessed]   INT NULL,
        [DurationSeconds] INT NULL,
        [ErrorMessage]    NVARCHAR(MAX) NULL,
        [ExecutionTime]   DATETIME2(7) NOT NULL DEFAULT GETUTCDATE()
    );

    CREATE NONCLUSTERED INDEX [IX_JobLog_JobName_Time]
    ON [dbo].[JobExecutionLog] ([JobName], [ExecutionTime] DESC);

    PRINT '✓ Step 3 Complete: Job execution log table created';
END
ELSE
BEGIN
    PRINT '✓ Step 3 Skipped: Job execution log table already exists';
END
GO
```

---

## STEP 4: INITIAL DATA LOAD

```sql
USE [onsitelive-db-dev];
GO

/****** Step 4: Run initial data load ******/
PRINT 'Starting initial baseline statistics load...';
PRINT 'This may take several minutes depending on data volume.';
PRINT '';

-- Execute with debug mode ON for first run
EXEC [dbo].[usp_Refresh_PO_Baseline_Stats]
    @LookbackMonths = 24,
    @MinTransactions = 3,
    @DebugMode = 1;

-- Verify results
PRINT '';
PRINT 'Verification:';
SELECT
    COUNT(*) AS TotalGLSupplierCombos,
    SUM(TxnCount) AS TotalTransactions,
    MIN(LastUpdated) AS OldestRefresh,
    MAX(LastUpdated) AS LatestRefresh
FROM [dbo].[PO_Baseline_Stats];

PRINT '✓ Step 4 Complete: Initial data loaded';
GO
```

---

## STEP 5: CREATE SQL SERVER AGENT JOB

```sql
USE [msdb];
GO

/****** Step 5: Create SQL Server Agent Job ******/

-- Step 5.1: Create job
DECLARE @jobId BINARY(16);
DECLARE @ReturnCode INT = 0;

-- Check if job already exists
IF EXISTS (SELECT job_id FROM msdb.dbo.sysjobs WHERE name = N'Daily_Refresh_PO_Baseline_Stats')
BEGIN
    PRINT 'Job already exists. Deleting old version...';
    EXEC msdb.dbo.sp_delete_job @job_name = N'Daily_Refresh_PO_Baseline_Stats';
END

-- Create new job
EXEC @ReturnCode = msdb.dbo.sp_add_job
    @job_name = N'Daily_Refresh_PO_Baseline_Stats',
    @enabled = 1,
    @description = N'Refreshes materialized PO baseline statistics for fraud detection. Runs daily at 2:00 AM.',
    @category_name = N'Data Maintenance',
    @owner_login_name = N'sa',  -- Change to appropriate login
    @job_id = @jobId OUTPUT;

IF (@@ERROR <> 0 OR @ReturnCode <> 0)
    GOTO QuitWithRollback;

-- Step 5.2: Add job step
EXEC @ReturnCode = msdb.dbo.sp_add_jobstep
    @job_id = @jobId,
    @step_name = N'Execute Baseline Stats Refresh',
    @step_id = 1,
    @subsystem = N'TSQL',
    @command = N'EXEC [onsitelive-db-dev].[dbo].[usp_Refresh_PO_Baseline_Stats]
    @LookbackMonths = 24,
    @MinTransactions = 3,
    @DebugMode = 0;',
    @database_name = N'onsitelive-db-dev',
    @on_success_action = 1,  -- Quit with success
    @on_fail_action = 2,     -- Quit with failure
    @retry_attempts = 2,     -- Retry twice on failure
    @retry_interval = 5;     -- Wait 5 minutes between retries

IF (@@ERROR <> 0 OR @ReturnCode <> 0)
    GOTO QuitWithRollback;

-- Step 5.3: Set job schedule (Daily at 2:00 AM)
EXEC @ReturnCode = msdb.dbo.sp_add_jobschedule
    @job_id = @jobId,
    @name = N'Daily at 2 AM',
    @enabled = 1,
    @freq_type = 4,              -- Daily
    @freq_interval = 1,          -- Every 1 day
    @freq_subday_type = 1,       -- At specified time
    @freq_subday_interval = 0,
    @freq_recurrence_factor = 1,
    @active_start_time = 020000; -- 02:00:00 AM

IF (@@ERROR <> 0 OR @ReturnCode <> 0)
    GOTO QuitWithRollback;

-- Step 5.4: Set job server
EXEC @ReturnCode = msdb.dbo.sp_add_jobserver
    @job_id = @jobId,
    @server_name = N'(local)';

IF (@@ERROR <> 0 OR @ReturnCode <> 0)
    GOTO QuitWithRollback;

PRINT '✓ Step 5 Complete: SQL Server Agent Job created successfully';
PRINT '  Job Name: Daily_Refresh_PO_Baseline_Stats';
PRINT '  Schedule: Daily at 2:00 AM';
PRINT '  Retry Policy: 2 attempts, 5 minutes apart';
GOTO EndSave;

QuitWithRollback:
    IF (@@TRANCOUNT > 0) ROLLBACK TRANSACTION;
    PRINT '❌ ERROR: Failed to create job';

EndSave:
GO
```

---

## STEP 6: UPDATE THE STORED PROCEDURE

```sql
USE [onsitelive-db-dev];
GO

/****** Step 6: Update fraud detection procedure to use materialized table ******/
ALTER PROCEDURE [dbo].[sp_PO_FraudScore_Advanced]
    @NewLines dbo.tvp_NewPOLines READONLY,
    @SamplePct TINYINT = 15,
    @BurstWindowHours INT = 48,
    @BusinessHoursStart TINYINT = 8,
    @BusinessHoursEnd TINYINT = 18
AS
BEGIN
    SET NOCOUNT ON;

    /*--------------------------------------------------------------
      Guardrails
    --------------------------------------------------------------*/
    IF @SamplePct NOT BETWEEN 0 AND 100
    BEGIN
        RAISERROR('@SamplePct must be between 0 and 100.', 16, 1);
        RETURN;
    END

    /*--------------------------------------------------------------
      Main Scoring Logic (Optimized Version)
    --------------------------------------------------------------*/
    ;WITH
        scored AS
        (
            SELECT
                n.LineId,
                n.GL_Code,
                n.Supplier,
                n.Ordered_By,
                n.Qty,
                n.Line_Total,

                /* === Baseline stats (FROM MATERIALIZED TABLE) ====== */
                ISNULL(b.AvgLineTotal, 0)       AS AvgLineTotal,
                ISNULL(b.StdevLineTotal, 0)     AS StdevLineTotal,
                ISNULL(b.Median_LineTotal, 0)   AS Median_LineTotal,
                ISNULL(b.MAD_LineTotal, 0)      AS MAD_LineTotal,

                /* === Modified Z-score by GL/Supplier =============== */
                CASE
                    WHEN b.MAD_LineTotal IS NULL OR b.MAD_LineTotal = 0 THEN 0
                    ELSE  (n.Line_Total - b.Median_LineTotal) / NULLIF(b.MAD_LineTotal, 0)
                END AS Z_GL_Supplier,

                /* === User's completed orders in last 30 days ======= */
                (
                    SELECT COUNT(*)
                    FROM ORGOUATRepl.dbo.PO_Orders o
                    WHERE o.Ordered_By = n.Ordered_By
                        AND o.Status = 'COMPLETED'
                        AND o.PO_Date >= DATEADD(DAY, -30, GETUTCDATE())
                ) AS User_Txn30d,

                /* === Behavioral Burst Detection (past 48h) ========= */
                (
                    SELECT COUNT(*)
                    FROM ORGOUATRepl.dbo.PO_Orders o
                    WHERE o.Ordered_By = n.Ordered_By
                        AND o.Status = 'COMPLETED'
                        AND o.PO_Date >= DATEADD(HOUR, -@BurstWindowHours, GETUTCDATE())
                ) AS Burst_Count,

                /* === Outside Business Hours (Sydney) =============== */
                CASE
                    WHEN DATEPART(HOUR, SYSDATETIMEOFFSET() AT TIME ZONE 'UTC'
                                  AT TIME ZONE 'AUS Eastern Standard Time')
                         NOT BETWEEN @BusinessHoursStart AND @BusinessHoursEnd
                    THEN 1 ELSE 0
                END AS Is_OutsideBusinessHours,

                /* === Round-number bias ============================ */
                CASE
                    WHEN RIGHT(CAST(CAST(n.Line_Total AS INT) AS VARCHAR(10)), 2) IN ('00', '50')
                    THEN 1 ELSE 0
                END AS Is_RoundNumberAmount,

                /* === Rapid Supplier Change ======================== */
                CASE
                    WHEN EXISTS (
                        SELECT 1
                        FROM ORGOUATRepl.dbo.PO_Orders o1
                        INNER JOIN ORGOUATRepl.dbo.PO_OrderDetails d1
                            ON o1.PO_Number = d1.PO_Number
                        WHERE o1.Ordered_By = n.Ordered_By
                            AND d1.GL_Code = n.GL_Code
                            AND o1.Status = 'COMPLETED'
                            AND o1.PO_Date >= DATEADD(DAY, -14, GETUTCDATE())
                            AND o1.Supplier <> n.Supplier
                    ) THEN 1 ELSE 0
                END AS RapidSupplierChange,

                /* === Supplier Activity (from materialized table) === */
                ISNULL(b.TxnCount, 0) AS TxnLast30d

            FROM @NewLines AS n
            -- ✅ CHANGED: Use materialized table instead of view
            LEFT JOIN [dbo].[PO_Baseline_Stats] AS b
                ON b.GL_Code = n.GL_Code
                AND b.Supplier = n.Supplier
        )

    /*--------------------------------------------------------------
      Composite Risk Scoring Output
    --------------------------------------------------------------*/
    SELECT
        LineId,
        GL_Code,
        Supplier,
        Qty,
        Line_Total,
        Z_GL_Supplier,
        User_Txn30d,
        TxnLast30d,
        Burst_Count,
        Is_OutsideBusinessHours,
        Is_RoundNumberAmount,
        RapidSupplierChange,
        Median_LineTotal,

        /* === Composite risk score ========================== */
        RiskScore =
              (CASE WHEN ABS(Z_GL_Supplier) >= 3 THEN 40 ELSE 0 END)
            + (CASE WHEN User_Txn30d        > 10 THEN 25 ELSE 0 END)
            + (CASE WHEN TxnLast30d         < 1  THEN 10 ELSE 0 END)
            + (CASE WHEN Burst_Count        >= 3 THEN 10 ELSE 0 END)
            + (CASE WHEN Is_OutsideBusinessHours = 1 THEN 10 ELSE 0 END)
            + (CASE WHEN Is_RoundNumberAmount = 1 THEN 5 ELSE 0 END)
            + (CASE WHEN RapidSupplierChange = 1 THEN 10 ELSE 0 END),

        /* === Risk band ===================================== */
        RiskBand = CASE
                     WHEN (
                           (CASE WHEN ABS(Z_GL_Supplier) >= 3 THEN 40 ELSE 0 END)
                         + (CASE WHEN User_Txn30d        > 10 THEN 25 ELSE 0 END)
                         + (CASE WHEN TxnLast30d         < 1  THEN 10 ELSE 0 END)
                         + (CASE WHEN Burst_Count        >= 3 THEN 10 ELSE 0 END)
                         + (CASE WHEN Is_OutsideBusinessHours = 1 THEN 10 ELSE 0 END)
                         + (CASE WHEN Is_RoundNumberAmount = 1 THEN 5 ELSE 0 END)
                         + (CASE WHEN RapidSupplierChange = 1 THEN 10 ELSE 0 END)
                         ) >= 60 THEN 'HIGH'
                     WHEN (
                           (CASE WHEN ABS(Z_GL_Supplier) >= 3 THEN 40 ELSE 0 END)
                         + (CASE WHEN User_Txn30d        > 10 THEN 25 ELSE 0 END)
                         + (CASE WHEN TxnLast30d         < 1  THEN 10 ELSE 0 END)
                         + (CASE WHEN Burst_Count        >= 3 THEN 10 ELSE 0 END)
                         + (CASE WHEN Is_OutsideBusinessHours = 1 THEN 10 ELSE 0 END)
                         + (CASE WHEN Is_RoundNumberAmount = 1 THEN 5 ELSE 0 END)
                         + (CASE WHEN RapidSupplierChange = 1 THEN 10 ELSE 0 END)
                         ) >= 30 THEN 'MEDIUM'
                     ELSE 'LOW'
                   END,

        /* === Random audit flag ============================= */
        Flag_RandomAudit = CASE
                              WHEN ABS(CHECKSUM(NEWID())) % 100 < @SamplePct
                                   THEN 'Yes'
                              ELSE 'No'
                            END

    FROM scored
    ORDER BY RiskScore DESC, LineId;
END
GO

PRINT '✓ Step 6 Complete: Stored procedure updated to use materialized table';
GO
```

---

## STEP 7: TESTING & VALIDATION

```sql
USE [onsitelive-db-dev];
GO

/****** Step 7: Test and validate the implementation ******/

PRINT '========================================';
PRINT 'VALIDATION TESTS';
PRINT '========================================';
PRINT '';

-- Test 1: Check materialized table has data
PRINT 'Test 1: Verify baseline stats table';
SELECT
    'PO_Baseline_Stats' AS TableName,
    COUNT(*) AS TotalRows,
    MIN(TxnCount) AS MinTransactions,
    MAX(TxnCount) AS MaxTransactions,
    AVG(CAST(TxnCount AS FLOAT)) AS AvgTransactions,
    MAX(LastUpdated) AS LastRefreshTime
FROM [dbo].[PO_Baseline_Stats];
PRINT '';

-- Test 2: Check for NULL values that shouldn't exist
PRINT 'Test 2: Data quality check';
SELECT
    'Records with NULL median' AS Issue,
    COUNT(*) AS Count
FROM [dbo].[PO_Baseline_Stats]
WHERE Median_LineTotal IS NULL;

SELECT
    'Records with NULL MAD' AS Issue,
    COUNT(*) AS Count
FROM [dbo].[PO_Baseline_Stats]
WHERE MAD_LineTotal IS NULL;
PRINT '';

-- Test 3: Sample some actual data
PRINT 'Test 3: Sample baseline stats';
SELECT TOP 5
    GL_Code,
    Supplier,
    TxnCount,
    AvgLineTotal,
    Median_LineTotal,
    MAD_LineTotal,
    LastUpdated
FROM [dbo].[PO_Baseline_Stats]
ORDER BY TxnCount DESC;
PRINT '';

-- Test 4: Performance test (simulate fraud check)
PRINT 'Test 4: Performance test - simulated fraud check query';

DECLARE @TestStart DATETIME2 = GETUTCDATE();

-- Simulate 10 lookups
SELECT TOP 10
    b.GL_Code,
    b.Supplier,
    b.Median_LineTotal,
    b.MAD_LineTotal
FROM [dbo].[PO_Baseline_Stats] b
WHERE b.GL_Code IS NOT NULL;

DECLARE @TestDuration INT = DATEDIFF(MILLISECOND, @TestStart, GETUTCDATE());
PRINT 'Query Duration: ' + CAST(@TestDuration AS VARCHAR(10)) + ' ms';
PRINT '';

-- Test 5: Check SQL Agent job
PRINT 'Test 5: Verify SQL Agent job exists';
SELECT
    name AS JobName,
    enabled AS IsEnabled,
    date_created AS Created,
    date_modified AS LastModified
FROM msdb.dbo.sysjobs
WHERE name = 'Daily_Refresh_PO_Baseline_Stats';
PRINT '';

-- Test 6: Check job schedule
PRINT 'Test 6: Verify job schedule';
SELECT
    j.name AS JobName,
    s.name AS ScheduleName,
    CASE s.freq_type
        WHEN 4 THEN 'Daily'
        WHEN 8 THEN 'Weekly'
        ELSE 'Other'
    END AS Frequency,
    STUFF(STUFF(RIGHT('000000' + CAST(s.active_start_time AS VARCHAR(6)), 6), 3, 0, ':'), 6, 0, ':') AS ScheduledTime
FROM msdb.dbo.sysjobs j
INNER JOIN msdb.dbo.sysjobschedules js ON j.job_id = js.job_id
INNER JOIN msdb.dbo.sysschedules s ON js.schedule_id = s.schedule_id
WHERE j.name = 'Daily_Refresh_PO_Baseline_Stats';

PRINT '';
PRINT '========================================';
PRINT '✓ ALL VALIDATION TESTS COMPLETE';
PRINT '========================================';
GO
```

---

## STEP 8: MONITORING & MAINTENANCE QUERIES

```sql
USE [onsitelive-db-dev];
GO

/****** Step 8: Useful monitoring queries ******/

-- Query 1: Check last refresh status
SELECT TOP 10
    JobName,
    Status,
    RowsProcessed,
    DurationSeconds,
    ExecutionTime,
    ErrorMessage
FROM [dbo].[JobExecutionLog]
WHERE JobName = 'usp_Refresh_PO_Baseline_Stats'
ORDER BY ExecutionTime DESC;

-- Query 2: Check data freshness
SELECT
    'Data Freshness' AS Metric,
    MAX(LastUpdated) AS LastRefresh,
    DATEDIFF(HOUR, MAX(LastUpdated), GETUTCDATE()) AS HoursSinceRefresh,
    CASE
        WHEN DATEDIFF(HOUR, MAX(LastUpdated), GETUTCDATE()) > 48 THEN '⚠️ STALE'
        WHEN DATEDIFF(HOUR, MAX(LastUpdated), GETUTCDATE()) > 24 THEN '⚠️ WARNING'
        ELSE '✓ FRESH'
    END AS Status
FROM [dbo].[PO_Baseline_Stats];

-- Query 3: Find GL+Supplier combos with insufficient data
SELECT
    GL_Code,
    Supplier,
    TxnCount,
    'Insufficient transactions for reliable stats' AS Warning
FROM [dbo].[PO_Baseline_Stats]
WHERE TxnCount < 5
ORDER BY TxnCount;

-- Query 4: Performance comparison (before/after)
-- Run this to compare view vs table performance
SET STATISTICS TIME ON;
SET STATISTICS IO ON;

-- Test materialized table (should be FAST)
SELECT COUNT(*)
FROM [dbo].[PO_Baseline_Stats]
WHERE GL_Code LIKE '100%';

-- Test original view (should be SLOW)
SELECT COUNT(*)
FROM [dbo].[v_TestViewPOStats]
WHERE gl_code LIKE '100%';

SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;

-- Query 5: Manual job execution (for testing)
-- EXEC msdb.dbo.sp_start_job @job_name = 'Daily_Refresh_PO_Baseline_Stats';
```

---

## STEP 9: ROLLBACK PLAN (In Case of Issues)

```sql
USE [onsitelive-db-dev];
GO

/****** Step 9: Rollback to original view if needed ******/

-- Revert stored procedure to use view instead of table
/*
ALTER PROCEDURE [dbo].[sp_PO_FraudScore_Advanced]
    @NewLines dbo.tvp_NewPOLines READONLY,
    @SamplePct TINYINT = 15,
    @BurstWindowHours INT = 48,
    @BusinessHoursStart TINYINT = 8,
    @BusinessHoursEnd TINYINT = 18
AS
BEGIN
    -- ... (rest of procedure)
    FROM @NewLines AS n
    LEFT JOIN [dbo].[v_TestViewPOStats] AS b  -- ← Revert to view
        ON b.GL_Code = n.GL_Code
        AND b.Supplier = n.Supplier
    -- ...
END
*/

-- Disable SQL Agent job (don't delete, just disable)
-- EXEC msdb.dbo.sp_update_job @job_name = 'Daily_Refresh_PO_Baseline_Stats', @enabled = 0;
```

---

## EXPECTED PERFORMANCE IMPROVEMENTS

| Metric              | Before (View)     | After (Table)     | Improvement        |
| ------------------- | ----------------- | ----------------- | ------------------ |
| **Single Lookup**   | 500-2000 ms       | 1-5 ms            | **99.5%+ faster**  |
| **10 Line Item PR** | 5-20 seconds      | 0.5-2 seconds     | **90% faster**     |
| **50 Line Item PR** | 25-100 seconds    | 2-5 seconds       | **95% faster**     |
| **Database Load**   | High (continuous) | Low (daily batch) | **Minimal impact** |
| **Staleness**       | Real-time         | Max 24 hours      | **Acceptable**     |

---

## QUICK REFERENCE CHECKLIST

1. Create PO_Baseline_Stats table with indexes
2. Create usp_Refresh_PO_Baseline_Stats procedure
3. Create JobExecutionLog table
4. Run initial data load
5. Create SQL Server Agent job (Daily at 2 AM)
6. Update sp_PO_FraudScore_Advanced to use table
7. Run validation tests
8. Set up monitoring queries
9. Document rollback plan

Steps 1, 2 and 4 were extracted into scripts and one scoring test script was pointed at `[dbo].[PO_Baseline_Stats]`, then the design was set aside (the scripts sat in an `Old Not Using` folder) in favour of the simpler `PO_Stats_Baseline` table. The extracted step 1 script left out the `IX_Baseline_Supplier` index. The performance figures above are Cursor's estimates, not measurements.
