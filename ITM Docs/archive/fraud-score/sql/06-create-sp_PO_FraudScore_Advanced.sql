USE [onsitelive-db-dev]; 
GO

/****** Enhanced Fraud Detection Stored Procedure (Optimized Version) ******/
-- This version uses the precomputed PO_Stats_Baseline table instead of the view
-- for improved performance

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_PO_FraudScore_Advanced]
    @NewLines dbo.tvp_NewPOLines READONLY,
    -- incoming PO lines
    @SamplePct TINYINT = 15,
    -- % of rows for random QA
    @BurstWindowHours INT = 24,
    -- behavioral burst window (hours)
    @BusinessHoursStart TINYINT = 8,
    -- 8 AM Sydney time
    @BusinessHoursEnd TINYINT = 18
-- 6 PM Sydney time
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
      Main Scoring Logic (Sydney Local Time Version)
      Using precomputed PO_Stats_Baseline table instead of view
    --------------------------------------------------------------*/
    ;
    WITH
        scored
        AS
        (
            SELECT
                n.LineId,
                n.GL_Code,
                n.Supplier,
                n.Ordered_By,
                n.Qty,
                n.Line_Total,

                /* === Sydney Servers local current time =================== */
                SYSDATETIMEOFFSET() AT TIME ZONE 'UTC' AT TIME ZONE 'AUS Eastern Standard Time' AS CurrentTime,

                /* === Baseline stats from precomputed table ====== */
                ISNULL(b.AvgLineTotal, 0)       AS AvgLineTotal,
                ISNULL(b.StdevLineTotal, 0)     AS StdevLineTotal,
                ISNULL(b.Median_LineTotal, 0)   AS Median_LineTotal,
                ISNULL(b.MAD_LineTotal, 0)      AS MAD_LineTotal,

                /* === Modified Z-score by GL/Supplier ============= */
                CASE 
                WHEN b.MAD_LineTotal IS NULL OR b.MAD_LineTotal = 0 THEN 0
                ELSE (n.Line_Total - b.Median_LineTotal) / NULLIF(b.MAD_LineTotal, 0)
            END AS Z_GL_Supplier,

                /* === User's completed orders in last 30 days ===== */
                (
                SELECT COUNT(*)
                FROM ORGOUATRepl.dbo.PO_Orders o
                WHERE o.Ordered_By = n.Ordered_By
                    AND o.Status = 'COMPLETED'
                    AND o.PO_Date >= DATEADD(DAY, -30, GETUTCDATE())
            ) AS User_Txn30d,

                /* === Behavioral Burst Detection (past 24h UTC) ==== */
                (
                SELECT COUNT(*)
                FROM ORGOUATRepl.dbo.PO_Orders o
                WHERE o.Ordered_By = n.Ordered_By
                    AND o.Status = 'COMPLETED'
                    AND o.PO_Date >= DATEADD(HOUR, -@BurstWindowHours, GETUTCDATE())
            ) AS Burst_Count,

                /* === Outside Business Hours (Sydney local) ======= */
                CASE 
                WHEN DATEPART(HOUR, SYSDATETIMEOFFSET() AT TIME ZONE 'UTC' 
                              AT TIME ZONE 'AUS Eastern Standard Time')
                     NOT BETWEEN @BusinessHoursStart AND @BusinessHoursEnd 
                THEN 1 ELSE 0 
            END AS Is_OutsideBusinessHours,

                /* === Round-number bias =========================== */
                CASE 
                WHEN RIGHT(CAST(CAST(n.Line_Total AS INT) AS VARCHAR(10)), 2) IN ('00', '50') 
                THEN 1 ELSE 0 
            END AS Is_RoundNumberAmount,

                /* === Rapid Supplier Change ======================= */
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

                /* === Monthly Supplier Spend (activity) =========== */
                (
                SELECT COUNT(d.Line_Total)
                FROM ORGOUATRepl.dbo.PO_OrderDetails d
                    INNER JOIN ORGOUATRepl.dbo.PO_Orders o
                    ON o.PO_Number = d.PO_Number
                WHERE o.Supplier = n.Supplier
                    AND o.Status = 'COMPLETED'
                    AND o.PO_Date >= DATEADD(MONTH, -24, GETUTCDATE())
            ) AS TxnLast30d

            FROM @NewLines AS n
                LEFT JOIN dbo.PO_Stats_Baseline AS b -- Changed from v_TestViewPOStats to table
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
              (CASE WHEN ABS(Z_GL_Supplier) >= 3 THEN 40 ELSE 0 END)     -- outlier
            + (CASE WHEN User_Txn30d        > 10 THEN 25 ELSE 0 END)     -- busy requester
            + (CASE WHEN TxnLast30d         < 1  THEN 10 ELSE 0 END)     -- quiet supplier
            + (CASE WHEN Burst_Count        >= 3 THEN 10 ELSE 0 END)     -- behavioral burst
            + (CASE WHEN Is_OutsideBusinessHours = 1 THEN 10 ELSE 0 END) -- after-hours
            + (CASE WHEN Is_RoundNumberAmount = 1 THEN 5 ELSE 0 END)     -- round amount
            + (CASE WHEN RapidSupplierChange = 1 THEN 10 ELSE 0 END), -- supplier hopping

        /* === Risk band ====================================== */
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

        /* === Random audit flag ============================== */
        Flag_RandomAudit = CASE
                              WHEN ABS(CHECKSUM(NEWID())) % 100 < @SamplePct
                                   THEN 'Yes'
                              ELSE 'No'
                            END

    FROM scored
    ORDER BY RiskScore DESC, LineId;
-- most suspicious first
END

GO

