CREATE OR ALTER VIEW dbo.v_TestViewPOStats
AS
    WITH
        Base
        AS
        (
            SELECT
                d.gl_code,
                o.supplier,
                d.line_total
            FROM orgotestrepl.dbo.po_orderdetails AS d
                INNER JOIN orgotestrepl.dbo.po_orders AS o
                ON o.po_number = d.po_number
            WHERE o.status = 'COMPLETED'
        ),

        -- 1️⃣ Median per group (materialized)
        MedianStage
        AS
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

        -- 2️⃣ Wrap previous result so MedianLineTotal becomes a real column
        MedianCalc
        AS
        (
            SELECT
                gl_code,
                supplier,
                line_total,
                MedianLineTotal
            FROM MedianStage
        ),

        -- 3️⃣ Compute absolute deviation using the now-materialized MedianLineTotal
        DeviationCalc
        AS
        (
            SELECT
                gl_code,
                supplier,
                line_total,
                MedianLineTotal,
                ABS(line_total - MedianLineTotal) AS AbsDeviation
            FROM MedianCalc
        ),

        -- 4️⃣ Compute MAD = median of absolute deviations per group
        MADCalc
        AS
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
        )

    -- 5️⃣ Final aggregation
    SELECT
        gl_code,
        supplier,
        COUNT_BIG(*) AS TxnCount,
        SUM(line_total) AS TotalSpend,
        AVG(CAST(line_total AS MONEY)) AS AvgLineTotal,
        MAX(MedianLineTotal) AS Median_LineTotal,
        MAX(MAD_LineTotal) AS MAD_LineTotal,
        STDEV(CAST(line_total AS MONEY)) AS StdevLineTotal
    FROM MADCalc
    GROUP BY gl_code, supplier;
