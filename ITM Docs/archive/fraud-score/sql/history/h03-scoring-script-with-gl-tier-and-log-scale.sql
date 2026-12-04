USE [onsitelive-db-dev];
GO
SET NOCOUNT ON;

------------------------------------------------------------
-- 1️⃣ Parameters
------------------------------------------------------------
DECLARE @SamplePct TINYINT = 5;
-- random audit percentage
DECLARE @BurstWindowHours INT = 4;
-- behavioral burst detection window
DECLARE @BusinessHoursStart TINYINT = 8;
-- 8 AM Sydney local
DECLARE @BusinessHoursEnd TINYINT = 18;
-- 6 PM Sydney local

IF @SamplePct NOT BETWEEN 0 AND 100
BEGIN
    RAISERROR('@SamplePct must be between 0 and 100.', 16, 1);
    RETURN;
END;

------------------------------------------------------------
-- 2️⃣ Simulated Input
------------------------------------------------------------
DECLARE @NewLines TABLE
(
    LineId BIGINT,
    GL_Code NVARCHAR(50),
    Supplier NVARCHAR(50),
    Ordered_By NVARCHAR(50),
    Qty INT,
    Line_Total DECIMAL(18,2)
);

INSERT INTO @NewLines
    (LineId, GL_Code, Supplier, Ordered_By, Qty, Line_Total)
VALUES
    (882364149, '100.1603.50000.00', '1800B001', 'NAOMI.HARRISON', 10, 49500);

------------------------------------------------------------
-- 3️⃣ Main scoring logic (Sydney local time version)
------------------------------------------------------------
;WITH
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

            /* === Sydney local current time =================== */
            SYSDATETIMEOFFSET() AT TIME ZONE 'UTC' AT TIME ZONE 'AUS Eastern Standard Time' AS CurrentTime,

            /* === Baseline stats ============================== */
            ISNULL(b.AvgLineTotal, 0)  AS AvgLineTotal,
            ISNULL(b.StdevLineTotal, 0) AS StdevLineTotal,
            ISNULL(b.Median_LineTotal, 0) AS Median_LineTotal,
            ISNULL(b.TxnLast30d, 0) AS TxnLast30d,

            /* === Z-score by GL/Supplier ====================== */
            CASE 
            WHEN b.StdevLineTotal IS NULL OR b.StdevLineTotal = 0 THEN 0
            ELSE (n.Line_Total - b.AvgLineTotal) / NULLIF(b.StdevLineTotal, 0)
        END AS Z_GL_Supplier,

            /* === Percentile rank ============================= */
            PERCENT_RANK() OVER (
            PARTITION BY b.GL_Code, b.Supplier 
            ORDER BY n.Line_Total
        ) AS Percentile_LineTotal,

            /* === Logarithmic scale =========================== */
            LOG10(1 + n.Line_Total) AS LogSpendScore,

            /* === User's completed orders in last 30 days ===== */
            (
            SELECT COUNT(*)
            FROM ORGOUATRepl.dbo.PO_Orders o
            WHERE o.Ordered_By = n.Ordered_By
                AND o.Status = 'COMPLETED'
                AND o.PO_Date >= DATEADD(day, -30, GETUTCDATE())
        ) AS User_Txn30d,

            /* === Behavioral Burst Detection (past 4h UTC) ==== */
            (
            SELECT COUNT(*)
            FROM ORGOUATRepl.dbo.PO_Orders o
            WHERE o.Ordered_By = n.Ordered_By
                AND o.Status = 'COMPLETED'
                AND o.PO_Date >= DATEADD(hour, -@BurstWindowHours, GETUTCDATE())
        ) AS Burst_Count,

            /* === Outside Business Hours (Sydney local) ======= */
            CASE 
            WHEN DATEPART(HOUR, SYSDATETIMEOFFSET() AT TIME ZONE 'UTC' AT TIME ZONE 'AUS Eastern Standard Time')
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
                INNER JOIN ORGOUATRepl.dbo.PO_OrderDetails d1 ON o1.PO_Number = d1.PO_Number
            WHERE o1.Ordered_By = n.Ordered_By
                AND d1.GL_Code = n.GL_Code
                AND o1.Status = 'COMPLETED'
                AND o1.PO_Date >= DATEADD(day, -14, GETUTCDATE())
                AND o1.Supplier <> n.Supplier
            ) THEN 1 ELSE 0
        END AS RapidSupplierChange,

            /* === GL Code Risk Tier ========================== */
            CASE 
            WHEN n.GL_Code LIKE '%CONSULT%' OR n.GL_Code LIKE '%IT%' THEN 'High'
            WHEN n.GL_Code LIKE '%MAINT%' OR n.GL_Code LIKE '%SERV%' THEN 'Medium'
            ELSE 'Low'
        END AS GL_RiskTier,

            /* === Monthly Supplier Spend ===================== */
            (
            SELECT SUM(d.Line_Total)
            FROM ORGOUATRepl.dbo.PO_OrderDetails d
                INNER JOIN ORGOUATRepl.dbo.PO_Orders o ON o.PO_Number = d.PO_Number
            WHERE o.Supplier = n.Supplier
                AND o.Status = 'COMPLETED'
                AND o.PO_Date >= DATEADD(MONTH, -1, GETUTCDATE())
        ) AS Supplier_MonthlySpend
        FROM @NewLines AS n
            LEFT JOIN dbo.v_TestViewPOStats AS b
            ON b.GL_Code = n.GL_Code
                AND b.Supplier = n.Supplier
    )

------------------------------------------------------------
-- 4️⃣ Composite risk score output
------------------------------------------------------------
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
    GL_RiskTier,
    Supplier_MonthlySpend,

    /* === composite risk score ================================ */
    RiskScore =
          (CASE WHEN ABS(Z_GL_Supplier) >= 3 THEN 40 ELSE 0 END)     -- big $ outlier
        + (CASE WHEN User_Txn30d        > 10 THEN 25 ELSE 0 END)     -- busy requester
        + (CASE WHEN TxnLast30d         < 1  THEN 10 ELSE 0 END)     -- quiet supplier
        + (CASE WHEN Burst_Count        >= 3 THEN 10 ELSE 0 END)     -- behavioral burst
        + (CASE WHEN Is_OutsideBusinessHours = 1 THEN 10 ELSE 0 END) -- after-hours order
        + (CASE WHEN Is_RoundNumberAmount = 1 THEN 5 ELSE 0 END)     -- round-number bias
        + (CASE WHEN RapidSupplierChange = 1 THEN 10 ELSE 0 END)     -- supplier hopping
        + (CASE WHEN GL_RiskTier = 'High' THEN 15 WHEN GL_RiskTier = 'Medium' THEN 5 ELSE 0 END),

    /* === risk band =========================================== */
    RiskBand = CASE
                 WHEN (
                       (CASE WHEN ABS(Z_GL_Supplier) >= 3 THEN 40 ELSE 0 END)
                     + (CASE WHEN User_Txn30d        > 10 THEN 25 ELSE 0 END)
                     + (CASE WHEN TxnLast30d         < 1  THEN 10 ELSE 0 END)
                     + (CASE WHEN Burst_Count        >= 3 THEN 10 ELSE 0 END)
                     + (CASE WHEN Is_OutsideBusinessHours = 1 THEN 10 ELSE 0 END)
                     + (CASE WHEN Is_RoundNumberAmount = 1 THEN 5 ELSE 0 END)
                     + (CASE WHEN RapidSupplierChange = 1 THEN 10 ELSE 0 END)
                     + (CASE WHEN GL_RiskTier = 'High' THEN 15 WHEN GL_RiskTier = 'Medium' THEN 5 ELSE 0 END)
                     ) >= 60 THEN 'HIGH'
                 WHEN (
                       (CASE WHEN ABS(Z_GL_Supplier) >= 3 THEN 40 ELSE 0 END)
                     + (CASE WHEN User_Txn30d        > 10 THEN 25 ELSE 0 END)
                     + (CASE WHEN TxnLast30d         < 1  THEN 10 ELSE 0 END)
                     + (CASE WHEN Burst_Count        >= 3 THEN 10 ELSE 0 END)
                     + (CASE WHEN Is_OutsideBusinessHours = 1 THEN 10 ELSE 0 END)
                     + (CASE WHEN Is_RoundNumberAmount = 1 THEN 5 ELSE 0 END)
                     + (CASE WHEN RapidSupplierChange = 1 THEN 10 ELSE 0 END)
                     + (CASE WHEN GL_RiskTier = 'High' THEN 15 WHEN GL_RiskTier = 'Medium' THEN 5 ELSE 0 END)
                     ) >= 30 THEN 'MEDIUM'
                 ELSE 'LOW'
               END,

    /* === 5 % random audit flag =============================== */
    Flag_RandomAudit = CASE
                          WHEN ABS(CHECKSUM(NEWID())) % 100 < @SamplePct
                               THEN 'Yes'
                          ELSE 'No'
                        END
FROM scored
ORDER BY RiskScore DESC, LineId;  -- most suspicious first
