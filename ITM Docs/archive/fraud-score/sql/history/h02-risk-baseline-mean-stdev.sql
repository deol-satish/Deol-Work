SELECT d.gl_code,
    o.supplier,
    Count_big(*)                             AS TxnCount,
    Sum(d.line_total)                        AS TotalSpend,
    Avg(Cast(d.line_total AS MONEY))         AS AvgLineTotal,
    Stdev(Cast(d.line_total AS MONEY))       AS StdevLineTotal,
    Avg(Cast(d.qty_ord AS DECIMAL(18, 4)))   AS AvgQty,
    Stdev(Cast(d.qty_ord AS DECIMAL(18, 4))) AS StdevQty,
    Sum(CASE
             WHEN o.po_date >= Dateadd(day, -30, Getutcdate()) THEN 1
             ELSE 0
           END)                                 AS TxnLast30d
FROM orgouatrepl.dbo.po_orderdetails AS d
    INNER JOIN orgouatrepl.dbo.po_orders AS o
    ON o.po_number = d.po_number
WHERE  ( o.status = 'COMPLETED' )
GROUP  BY d.gl_code,
          o.supplier 