-- ============================================
-- Create Test Schema and Tables
-- ============================================
-- This script creates a complete test environment
-- using a TestSchema schema instead of dbo
-- No dependency on existing databases

SET NOCOUNT ON;

PRINT '========================================';
PRINT 'Creating Test Schema and Tables';
PRINT '========================================';
PRINT '';

------------------------------------------------------------
-- 1️⃣ Create Test Schema
------------------------------------------------------------
IF SCHEMA_ID('TestSchema') IS NULL
BEGIN
    EXEC('CREATE SCHEMA TestSchema');
    PRINT '✓ Created schema: TestSchema';
END
ELSE
BEGIN
    PRINT '✓ Schema TestSchema already exists';
END
GO

------------------------------------------------------------
-- 2️⃣ Create Test Tables (mimicking orgotestrepl structure)
------------------------------------------------------------
USE master; -- Switch context to avoid database dependency
GO

-- Drop existing tables if they exist (for clean start)
IF OBJECT_ID('TestSchema.po_orders', 'U') IS NOT NULL
    DROP TABLE TestSchema.po_orders;
GO

IF OBJECT_ID('TestSchema.po_orderdetails', 'U') IS NOT NULL
    DROP TABLE TestSchema.po_orderdetails;
GO

-- Create po_orders table
CREATE TABLE TestSchema.po_orders
(
    po_number BIGINT PRIMARY KEY,
    supplier NVARCHAR(100) NOT NULL,
    status NVARCHAR(20) NOT NULL,
    po_date DATETIME NOT NULL,
    ordered_by NVARCHAR(50) NOT NULL,
    created_date DATETIME DEFAULT GETDATE()
);

-- Create po_orderdetails table
CREATE TABLE TestSchema.po_orderdetails
(
    po_number BIGINT NOT NULL,
    gl_code NVARCHAR(50) NOT NULL,
    line_total DECIMAL(18,2) NOT NULL,
    qty INT NOT NULL,
    FOREIGN KEY (po_number) REFERENCES TestSchema.po_orders(po_number)
);

CREATE INDEX IX_po_orderdetails_po_number ON TestSchema.po_orderdetails(po_number);
CREATE INDEX IX_po_orderdetails_gl_code ON TestSchema.po_orderdetails(gl_code);

PRINT '✓ Created tables: po_orders, po_orderdetails';
GO

------------------------------------------------------------
-- 3️⃣ Create Test View (mimicking v_TestViewPOStats)
------------------------------------------------------------
IF OBJECT_ID('TestSchema.v_TestViewPOStats', 'V') IS NOT NULL
    DROP VIEW TestSchema.v_TestViewPOStats;
GO

CREATE VIEW TestSchema.v_TestViewPOStats
AS
WITH
    Base
    AS
    (
        SELECT
            d.gl_code,
            o.supplier,
            d.line_total
        FROM TestSchema.po_orderdetails AS d
            INNER JOIN TestSchema.po_orders AS o
            ON o.po_number = d.po_number
        WHERE o.status = 'COMPLETED'
    ),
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
GO

PRINT '✓ Created view: TestSchema.v_TestViewPOStats';
GO

------------------------------------------------------------
-- 4️⃣ Create PO_Stats_Baseline Table
------------------------------------------------------------
IF OBJECT_ID('TestSchema.PO_Stats_Baseline', 'U') IS NOT NULL
    DROP TABLE TestSchema.PO_Stats_Baseline;
GO

CREATE TABLE TestSchema.PO_Stats_Baseline
(
    GL_Code              NVARCHAR(50) NOT NULL,
    Supplier             NVARCHAR(100) NOT NULL,
    TxnCount             BIGINT NOT NULL,
    TotalSpend            MONEY NULL,
    AvgLineTotal          MONEY NULL,
    Median_LineTotal      MONEY NULL,
    MAD_LineTotal         DECIMAL(19,4) NULL,
    StdevLineTotal        DECIMAL(19,4) NULL,
    LastUpdated           DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    
    CONSTRAINT PK_PO_Stats_Baseline PRIMARY KEY CLUSTERED 
    (
        GL_Code ASC,
        Supplier ASC
    )
);

CREATE NONCLUSTERED INDEX IX_PO_Stats_Baseline_GL_Supplier 
ON TestSchema.PO_Stats_Baseline 
(
    GL_Code ASC,
    Supplier ASC
)
INCLUDE (AvgLineTotal, StdevLineTotal, Median_LineTotal, MAD_LineTotal);

PRINT '✓ Created table: TestSchema.PO_Stats_Baseline';
GO

------------------------------------------------------------
-- 5️⃣ Create Table Type for Stored Procedure
------------------------------------------------------------
IF TYPE_ID(N'TestSchema.tvp_NewPOLines') IS NOT NULL
    DROP TYPE TestSchema.tvp_NewPOLines;
GO

CREATE TYPE TestSchema.tvp_NewPOLines AS TABLE
(
    LineId     BIGINT,
    GL_Code    NVARCHAR(50),
    Supplier   NVARCHAR(100),
    Ordered_By NVARCHAR(50),
    Qty        INT,
    Line_Total DECIMAL(18,2)
);
GO

PRINT '✓ Created table type: TestSchema.tvp_NewPOLines';
GO

PRINT '';
PRINT '========================================';
PRINT 'Test schema and tables created successfully!';
PRINT '========================================';
PRINT 'Schema: TestSchema';
PRINT 'Tables: po_orders, po_orderdetails, PO_Stats_Baseline';
PRINT 'View: v_TestViewPOStats';
PRINT 'Type: tvp_NewPOLines';
PRINT '';

GO

