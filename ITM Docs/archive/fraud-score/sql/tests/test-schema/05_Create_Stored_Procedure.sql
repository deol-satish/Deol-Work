-- ============================================
-- Create Stored Procedure for TestSchema
-- ============================================

SET NOCOUNT ON;

PRINT '========================================';
PRINT 'Creating Stored Procedure';
PRINT '========================================';
PRINT '';

IF OBJECT_ID('TestSchema.sp_PO_FraudScore_Advanced', 'P') IS NOT NULL
    DROP PROCEDURE TestSchema.sp_PO_FraudScore_Advanced;
GO

CREATE PROCEDURE TestSchema.sp_PO_FraudScore_Advanced
    @NewLines TestSchema.tvp_NewPOLines READONLY,
    @SamplePct TINYINT = 15,
    @BurstWindowHours INT = 48,
    @BusinessHoursStart TINYINT = 8,
    @BusinessHoursEnd TINYINT = 18
AS
BEGIN
    SET NOCOUNT ON;

    IF @SamplePct NOT BETWEEN 0 AND 100
    BEGIN
        RAISERROR('@SamplePct must be between 0 and 100.', 16, 1);
        RETURN;
    END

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

                SYSDATETIMEOFFSET() AT TIME ZONE 'UTC' AT TIME ZONE 'AUS Eastern Standard Time' AS CurrentTime,

                ISNULL(b.AvgLineTotal, 0)       AS AvgLineTotal,
                ISNULL(b.StdevLineTotal, 0)     AS StdevLineTotal,
                ISNULL(b.Median_LineTotal, 0)   AS Median_LineTotal,
                ISNULL(b.MAD_LineTotal, 0)      AS MAD_LineTotal,

                CASE 
            WHEN b.MAD_LineTotal IS NULL OR b.MAD_LineTotal = 0 THEN 0
            ELSE  (n.Line_Total - b.Median_LineTotal) / NULLIF(b.MAD_LineTotal, 0)
            END AS Z_GL_Supplier,

                (
                SELECT COUNT(*)
                FROM TestSchema.po_orders o
                WHERE o.ordered_by = n.Ordered_By
                    AND o.status = 'COMPLETED'
                    AND o.po_date >= DATEADD(DAY, -30, GETDATE())
            ) AS User_Txn30d,

                (
                SELECT COUNT(*)
                FROM TestSchema.po_orders o
                WHERE o.ordered_by = n.Ordered_By
                    AND o.status = 'COMPLETED'
                    AND o.po_date >= DATEADD(HOUR, -@BurstWindowHours, GETDATE())
            ) AS Burst_Count,

                CASE 
            WHEN DATEPART(HOUR, SYSDATETIMEOFFSET() AT TIME ZONE 'UTC' 
                          AT TIME ZONE 'AUS Eastern Standard Time')
                 NOT BETWEEN @BusinessHoursStart AND @BusinessHoursEnd 
            THEN 1 ELSE 0 
            END AS Is_OutsideBusinessHours,

                CASE 
            WHEN RIGHT(CAST(CAST(n.Line_Total AS INT) AS VARCHAR(10)), 2) IN ('00', '50') 
            THEN 1 ELSE 0 
            END AS Is_RoundNumberAmount,

                CASE 
            WHEN EXISTS (
                SELECT 1
                FROM TestSchema.po_orders o1
                    INNER JOIN TestSchema.po_orderdetails d1
                    ON o1.po_number = d1.po_number
                WHERE o1.ordered_by = n.Ordered_By
                    AND d1.gl_code = n.GL_Code
                    AND o1.status = 'COMPLETED'
                    AND o1.po_date >= DATEADD(DAY, -14, GETDATE())
                    AND o1.supplier <> n.Supplier
            ) THEN 1 ELSE 0
            END AS RapidSupplierChange,

                (
                SELECT COUNT(d.Line_Total)
                FROM TestSchema.po_orderdetails d
                    INNER JOIN TestSchema.po_orders o
                    ON o.po_number = d.po_number
                WHERE o.supplier = n.Supplier
                    AND o.status = 'COMPLETED'
                    AND o.po_date >= DATEADD(MONTH, -24, GETDATE())
            ) AS TxnLast30d

            FROM @NewLines AS n
                LEFT JOIN TestSchema.PO_Stats_Baseline AS b
                ON b.GL_Code = n.GL_Code
                    AND b.Supplier = n.Supplier
        )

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

        RiskScore =
              (CASE WHEN ABS(Z_GL_Supplier) >= 3 THEN 40 ELSE 0 END)
            + (CASE WHEN User_Txn30d        > 10 THEN 25 ELSE 0 END)
            + (CASE WHEN TxnLast30d         < 1  THEN 10 ELSE 0 END)
            + (CASE WHEN Burst_Count        >= 3 THEN 10 ELSE 0 END)
            + (CASE WHEN Is_OutsideBusinessHours = 1 THEN 10 ELSE 0 END)
            + (CASE WHEN Is_RoundNumberAmount = 1 THEN 5 ELSE 0 END)
            + (CASE WHEN RapidSupplierChange = 1 THEN 10 ELSE 0 END),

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

        Flag_RandomAudit = CASE
                              WHEN ABS(CHECKSUM(NEWID())) % 100 < @SamplePct
                                   THEN 'Yes'
                              ELSE 'No'
                            END

    FROM scored
    ORDER BY RiskScore DESC, LineId;
END
GO

PRINT '✓ Created procedure: TestSchema.sp_PO_FraudScore_Advanced';
PRINT '';

GO

