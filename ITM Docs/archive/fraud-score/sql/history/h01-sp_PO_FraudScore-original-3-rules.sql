USE [onsitelive-db-dev]
GO
/****** Object:  StoredProcedure [dbo].[sp_PO_FraudScore]    Script Date: 24/10/2025 3:52:08 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




ALTER   PROCEDURE [dbo].[sp_PO_FraudScore]
    @NewLines  dbo.tvp_NewPOLines READONLY,   -- incoming PO lines
    @SamplePct tinyint = 5                    -- % of rows for random QA
AS
BEGIN
    SET NOCOUNT ON;

    /*--- guardrail ------------------------------------------------*/
    IF @SamplePct NOT BETWEEN 0 AND 100
    BEGIN
        RAISERROR('@SamplePct must be between 0 and 100.', 16, 1);
        RETURN;
    END
    /*--------------------------------------------------------------*/

    ;WITH scored AS
    (
        SELECT
            n.LineId,
            n.GL_Code,
            n.Supplier,
            n.Ordered_By,
            n.Qty,
            n.Line_Total,

            /* === baseline stats =================================== */
            ISNULL(b.AvgLineTotal, 0)  AS AvgLineTotal,
            ISNULL(b.StdevLineTotal,0) AS StdevLineTotal,
            ISNULL(b.TxnLast30d,   0)  AS TxnLast30d,

            /* === z‑score for amount ============================== */
            CASE 
                WHEN b.StdevLineTotal IS NULL OR b.StdevLineTotal = 0
                     THEN 0
                ELSE (n.Line_Total - b.AvgLineTotal) / b.StdevLineTotal
            END AS Z_GL_Supplier,

            /* === user’s own activity past 30 days ================ */
            (
              SELECT COUNT(*)
              FROM ORGOUATRepl.dbo.PO_Orders o
              WHERE o.Ordered_By = n.Ordered_By
                AND o.Status     = 'COMPLETED'
                AND o.PO_Date    >= DATEADD(day,-30, GETUTCDATE())
            ) AS User_Txn30d
        FROM @NewLines              AS n
        LEFT JOIN dbo.v_PO_Risk_Baseline b
               ON  b.GL_Code  = n.GL_Code
               AND b.Supplier = n.Supplier
    )

    SELECT
        LineId,
        GL_Code,
        Supplier,
        Qty,
        Line_Total,

        /* === composite risk score ================================ */
        RiskScore =
              (CASE WHEN ABS(Z_GL_Supplier) >= 3 THEN 40 ELSE 0 END) -- big $ outlier
            + (CASE WHEN User_Txn30d        > 10 THEN 25 ELSE 0 END) -- busy requestor
            + (CASE WHEN TxnLast30d         < 1  THEN 10 ELSE 0 END),-- quiet supplier

        /* === risk band =========================================== */
        RiskBand = CASE
                     WHEN (CASE WHEN ABS(Z_GL_Supplier) >= 3 THEN 40 ELSE 0 END)
                        + (CASE WHEN User_Txn30d        > 10 THEN 25 ELSE 0 END)
                        + (CASE WHEN TxnLast30d         < 1  THEN 10 ELSE 0 END)
                        >= 60 THEN 'HIGH'
                     WHEN (CASE WHEN ABS(Z_GL_Supplier) >= 3 THEN 40 ELSE 0 END)
                        + (CASE WHEN User_Txn30d        > 10 THEN 25 ELSE 0 END)
                        + (CASE WHEN TxnLast30d         < 1  THEN 10 ELSE 0 END)
                        >= 30 THEN 'MEDIUM'
                     ELSE 'LOW'
                   END,

        /* === 5 % random audit flag =============================== */
        Flag_RandomAudit = CASE
                              WHEN ABS(CHECKSUM(NEWID())) % 100 < @SamplePct
                                   THEN 'Yes'
                              ELSE 'No'
                            END
    FROM scored
    ORDER BY RiskScore DESC, LineId;   -- most suspicious first
END
