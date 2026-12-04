/****** =================================================================
        FRAUD DETECTION ISOLATED TEST FRAMEWORK - SETUP
        Part 1 of 3: Creates test schema, tables, and procedure
   ================================================================= ******/

PRINT '========================================';
PRINT 'FRAUD DETECTION TEST FRAMEWORK';
PRINT 'Creating isolated test environment...';
PRINT '========================================';
PRINT '';

/*--------------------------------------------------------------
  STEP 1: Create Dedicated Test Schema
--------------------------------------------------------------*/
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'FraudDetectionTest')
BEGIN
    EXEC('CREATE SCHEMA FraudDetectionTest');
    PRINT '✓ Schema [FraudDetectionTest] created';
END
ELSE
BEGIN
    PRINT 'ℹ️  Schema [FraudDetectionTest] already exists';
END
GO

/*--------------------------------------------------------------
  STEP 2: Create Table-Valued Parameter Type (Test)
--------------------------------------------------------------*/
IF NOT EXISTS (SELECT * FROM sys.types WHERE is_table_type = 1 AND name = 'tvp_TestPOLines')
BEGIN
    CREATE TYPE FraudDetectionTest.tvp_TestPOLines AS TABLE
    (
        LineId      INT,
        GL_Code     NVARCHAR(50),
        Supplier    NVARCHAR(100),
        Ordered_By  NVARCHAR(100),
        Qty         INT,
        Line_Total  MONEY
    );
    PRINT '✓ TVP type [tvp_TestPOLines] created';
END
ELSE
BEGIN
    PRINT 'ℹ️  TVP type [tvp_TestPOLines] already exists';
END
GO

/*--------------------------------------------------------------
  STEP 3: Create Test Tables
--------------------------------------------------------------*/
PRINT '';
PRINT 'Creating test tables...';

-- Baseline Statistics Table
IF OBJECT_ID('FraudDetectionTest.BaselineStats', 'U') IS NOT NULL
    DROP TABLE FraudDetectionTest.BaselineStats;

CREATE TABLE FraudDetectionTest.BaselineStats
(
    GL_Code              NVARCHAR(50) NOT NULL,
    Supplier             NVARCHAR(100) NOT NULL,
    TxnCount             BIGINT NOT NULL,
    TotalSpend           MONEY NULL,
    AvgLineTotal         MONEY NULL,
    Median_LineTotal     MONEY NULL,
    MAD_LineTotal        DECIMAL(19,4) NULL,
    StdevLineTotal       DECIMAL(19,4) NULL,
    LastUpdated          DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    
    CONSTRAINT PK_BaselineStats PRIMARY KEY (GL_Code, Supplier)
);

-- Historical PO Orders
IF OBJECT_ID('FraudDetectionTest.POOrders', 'U') IS NOT NULL
    DROP TABLE FraudDetectionTest.POOrders;

CREATE TABLE FraudDetectionTest.POOrders
(
    PO_Number      INT IDENTITY(10000,1) PRIMARY KEY,
    Supplier       NVARCHAR(100) NOT NULL,
    Ordered_By     NVARCHAR(100) NOT NULL,
    Status         NVARCHAR(20) NOT NULL,
    PO_Date        DATETIME NOT NULL
);

-- PO Order Details
IF OBJECT_ID('FraudDetectionTest.POOrderDetails', 'U') IS NOT NULL
    DROP TABLE FraudDetectionTest.POOrderDetails;

CREATE TABLE FraudDetectionTest.POOrderDetails
(
    Detail_ID      INT IDENTITY(1,1) PRIMARY KEY,
    PO_Number      INT NOT NULL,
    GL_Code        NVARCHAR(50) NOT NULL,
    Line_Total     MONEY NOT NULL,
    FOREIGN KEY (PO_Number) REFERENCES FraudDetectionTest.POOrders(PO_Number) ON DELETE CASCADE
);

-- Test Results Log
IF OBJECT_ID('FraudDetectionTest.TestResults', 'U') IS NOT NULL
    DROP TABLE FraudDetectionTest.TestResults;

CREATE TABLE FraudDetectionTest.TestResults
(
    TestID         INT IDENTITY(1,1) PRIMARY KEY,
    TestName       NVARCHAR(200),
    LineId         INT,
    RiskScore      INT,
    RiskBand       NVARCHAR(20),
    ExpectedBand   NVARCHAR(20),
    TestPassed     BIT,
    TestDate       DATETIME2 DEFAULT GETUTCDATE()
);

PRINT '✓ Test tables created';
GO

/*--------------------------------------------------------------
  STEP 4: Populate Baseline Statistics
--------------------------------------------------------------*/
PRINT '';
PRINT 'Populating baseline statistics...';

INSERT INTO FraudDetectionTest.BaselineStats 
(GL_Code, Supplier, TxnCount, TotalSpend, AvgLineTotal, Median_LineTotal, MAD_LineTotal, StdevLineTotal)
VALUES
    -- IT Equipment - Normal baseline
    ('GL-IT-001', 'TECH-SUPPLIER-A', 100, 120000.00, 1200.00, 1100.00, 200.00, 300.00),
    
    -- Office Supplies - Low variance
    ('GL-OFF-001', 'OFFICE-SUPPLIER-B', 200, 100000.00, 500.00, 480.00, 50.00, 75.00),
    
    -- Rare/Quiet Supplier - Low transaction count
    ('GL-RARE-001', 'RARE-SUPPLIER-C', 2, 2500.00, 1250.00, 1250.00, 100.00, 150.00),
    
    -- High Variance Supplier
    ('GL-VAR-001', 'VARIABLE-SUPPLIER-D', 50, 75000.00, 1500.00, 1400.00, 400.00, 600.00),
    
    -- Construction Materials
    ('GL-BUILD-001', 'CONSTRUCTION-E', 150, 225000.00, 1500.00, 1450.00, 250.00, 350.00),
    
    -- Small Purchases
    ('GL-SMALL-001', 'SMALL-SUPPLIER-F', 500, 50000.00, 100.00, 95.00, 15.00, 25.00),
    
    -- Services
    ('GL-SERV-001', 'SERVICE-PROVIDER-G', 75, 112500.00, 1500.00, 1500.00, 300.00, 450.00);

PRINT '✓ Inserted ' + CAST(@@ROWCOUNT AS VARCHAR(10)) + ' baseline records';
GO

/*--------------------------------------------------------------
  STEP 5: Populate Historical Transaction Data
--------------------------------------------------------------*/
PRINT '';
PRINT 'Populating historical transaction data...';

DECLARE @BaseDate DATETIME = GETUTCDATE();

-- User Profiles:
-- 1. Normal User (5 orders in 30 days)
INSERT INTO FraudDetectionTest.POOrders (Supplier, Ordered_By, Status, PO_Date)
VALUES
    ('TECH-SUPPLIER-A', 'normal.user@test.com', 'COMPLETED', DATEADD(DAY, -28, @BaseDate)),
    ('OFFICE-SUPPLIER-B', 'normal.user@test.com', 'COMPLETED', DATEADD(DAY, -21, @BaseDate)),
    ('TECH-SUPPLIER-A', 'normal.user@test.com', 'COMPLETED', DATEADD(DAY, -14, @BaseDate)),
    ('CONSTRUCTION-E', 'normal.user@test.com', 'COMPLETED', DATEADD(DAY, -7, @BaseDate)),
    ('SMALL-SUPPLIER-F', 'normal.user@test.com', 'COMPLETED', DATEADD(DAY, -3, @BaseDate));

-- 2. Busy User (15 orders in 30 days - triggers "busy requester")
INSERT INTO FraudDetectionTest.POOrders (Supplier, Ordered_By, Status, PO_Date)
SELECT 
    'TECH-SUPPLIER-A', 
    'busy.user@test.com', 
    'COMPLETED', 
    DATEADD(DAY, -n, @BaseDate)
FROM (VALUES (1),(3),(5),(7),(9),(11),(13),(15),(17),(19),(21),(23),(25),(27),(29)) AS Days(n);

-- 3. Burst User (5 orders in last 24 hours)
INSERT INTO FraudDetectionTest.POOrders (Supplier, Ordered_By, Status, PO_Date)
VALUES
    ('TECH-SUPPLIER-A', 'burst.user@test.com', 'COMPLETED', DATEADD(HOUR, -23, @BaseDate)),
    ('TECH-SUPPLIER-A', 'burst.user@test.com', 'COMPLETED', DATEADD(HOUR, -20, @BaseDate)),
    ('OFFICE-SUPPLIER-B', 'burst.user@test.com', 'COMPLETED', DATEADD(HOUR, -15, @BaseDate)),
    ('TECH-SUPPLIER-A', 'burst.user@test.com', 'COMPLETED', DATEADD(HOUR, -10, @BaseDate)),
    ('TECH-SUPPLIER-A', 'burst.user@test.com', 'COMPLETED', DATEADD(HOUR, -5, @BaseDate));

-- 4. Supplier Hopper (changed suppliers for same GL code)
INSERT INTO FraudDetectionTest.POOrders (Supplier, Ordered_By, Status, PO_Date)
VALUES
    ('TECH-SUPPLIER-A', 'hopper.user@test.com', 'COMPLETED', DATEADD(DAY, -12, @BaseDate)),
    ('VARIABLE-SUPPLIER-D', 'hopper.user@test.com', 'COMPLETED', DATEADD(DAY, -6, @BaseDate));

-- Add order details for supplier hopper
DECLARE @HopperPO1 INT, @HopperPO2 INT;
SELECT @HopperPO1 = PO_Number FROM FraudDetectionTest.POOrders 
WHERE Ordered_By = 'hopper.user@test.com' AND Supplier = 'TECH-SUPPLIER-A';

SELECT @HopperPO2 = PO_Number FROM FraudDetectionTest.POOrders 
WHERE Ordered_By = 'hopper.user@test.com' AND Supplier = 'VARIABLE-SUPPLIER-D';

INSERT INTO FraudDetectionTest.POOrderDetails (PO_Number, GL_Code, Line_Total)
VALUES 
    (@HopperPO1, 'GL-IT-001', 1200.00),
    (@HopperPO2, 'GL-IT-001', 1500.00);

-- 5. Inactive User (no recent orders)
INSERT INTO FraudDetectionTest.POOrders (Supplier, Ordered_By, Status, PO_Date)
VALUES
    ('OFFICE-SUPPLIER-B', 'inactive.user@test.com', 'COMPLETED', DATEADD(DAY, -90, @BaseDate)),
    ('SMALL-SUPPLIER-F', 'inactive.user@test.com', 'COMPLETED', DATEADD(DAY, -120, @BaseDate));

PRINT '✓ Inserted historical transaction data';
PRINT '  - Normal user: 5 orders';
PRINT '  - Busy user: 15 orders';
PRINT '  - Burst user: 5 orders in 24h';
PRINT '  - Supplier hopper: 2 orders';
PRINT '  - Inactive user: 2 old orders';
GO

/*--------------------------------------------------------------
  STEP 6: Create Fraud Detection Test Procedure
--------------------------------------------------------------*/
PRINT '';
PRINT 'Creating fraud detection test procedure...';
GO

CREATE OR ALTER PROCEDURE FraudDetectionTest.sp_FraudScore_Analyzer
    @NewLines FraudDetectionTest.tvp_TestPOLines READONLY,
    @SamplePct TINYINT = 15,
    @BurstWindowHours INT = 24,
    @BusinessHoursStart TINYINT = 8,
    @BusinessHoursEnd TINYINT = 18
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Validate input
    IF @SamplePct NOT BETWEEN 0 AND 100
    BEGIN
        RAISERROR('@SamplePct must be between 0 and 100.', 16, 1);
        RETURN;
    END

    -- Main fraud detection logic
    ;WITH scored AS
    (
        SELECT
            n.LineId,
            n.GL_Code,
            n.Supplier,
            n.Ordered_By,
            n.Qty,
            n.Line_Total,
            
            -- Baseline statistics
            ISNULL(b.AvgLineTotal, 0) AS AvgLineTotal,
            ISNULL(b.StdevLineTotal, 0) AS StdevLineTotal,
            ISNULL(b.Median_LineTotal, 0) AS Median_LineTotal,
            ISNULL(b.MAD_LineTotal, 0) AS MAD_LineTotal,
            
            -- Modified Z-score
            CASE 
                WHEN b.MAD_LineTotal IS NULL OR b.MAD_LineTotal = 0 THEN 0
                ELSE (n.Line_Total - b.Median_LineTotal) / NULLIF(b.MAD_LineTotal, 0)
            END AS Z_GL_Supplier,
            
            -- User activity (30 days)
            (
                SELECT COUNT(*)
                FROM FraudDetectionTest.POOrders o
                WHERE o.Ordered_By = n.Ordered_By
                    AND o.Status = 'COMPLETED'
                    AND o.PO_Date >= DATEADD(DAY, -30, GETUTCDATE())
            ) AS User_Txn30d,
            
            -- Burst detection
            (
                SELECT COUNT(*)
                FROM FraudDetectionTest.POOrders o
                WHERE o.Ordered_By = n.Ordered_By
                    AND o.Status = 'COMPLETED'
                    AND o.PO_Date >= DATEADD(HOUR, -@BurstWindowHours, GETUTCDATE())
            ) AS Burst_Count,
            
            -- Outside business hours
            CASE 
                WHEN DATEPART(HOUR, GETUTCDATE()) NOT BETWEEN @BusinessHoursStart AND @BusinessHoursEnd 
                THEN 1 ELSE 0 
            END AS Is_OutsideBusinessHours,
            
            -- Round number bias
            CASE 
                WHEN RIGHT(CAST(CAST(n.Line_Total AS INT) AS VARCHAR(10)), 2) IN ('00', '50') 
                THEN 1 ELSE 0 
            END AS Is_RoundNumberAmount,
            
            -- Rapid supplier change
            CASE 
                WHEN EXISTS (
                    SELECT 1
                    FROM FraudDetectionTest.POOrders o1
                    INNER JOIN FraudDetectionTest.POOrderDetails d1 ON o1.PO_Number = d1.PO_Number
                    WHERE o1.Ordered_By = n.Ordered_By
                        AND d1.GL_Code = n.GL_Code
                        AND o1.Status = 'COMPLETED'
                        AND o1.PO_Date >= DATEADD(DAY, -14, GETUTCDATE())
                        AND o1.Supplier <> n.Supplier
                ) THEN 1 ELSE 0
            END AS RapidSupplierChange,
            
            -- Supplier activity
            ISNULL(b.TxnCount, 0) AS TxnLast30d

        FROM @NewLines AS n
        LEFT JOIN FraudDetectionTest.BaselineStats AS b
            ON b.GL_Code = n.GL_Code AND b.Supplier = n.Supplier
    )

    -- Calculate risk scores and return results
    SELECT
        LineId,
        GL_Code,
        Supplier,
        Ordered_By,
        Qty,
        Line_Total,
        Z_GL_Supplier,
        User_Txn30d,
        TxnLast30d,
        Burst_Count,
        Is_OutsideBusinessHours,
        Is_RoundNumberAmount,
        RapidSupplierChange,
        AvgLineTotal,
        Median_LineTotal,
        
        -- Risk score
        (
              (CASE WHEN ABS(Z_GL_Supplier) >= 3 THEN 40 ELSE 0 END)
            + (CASE WHEN User_Txn30d > 10 THEN 25 ELSE 0 END)
            + (CASE WHEN TxnLast30d < 1 THEN 10 ELSE 0 END)
            + (CASE WHEN Burst_Count >= 3 THEN 10 ELSE 0 END)
            + (CASE WHEN Is_OutsideBusinessHours = 1 THEN 10 ELSE 0 END)
            + (CASE WHEN Is_RoundNumberAmount = 1 THEN 5 ELSE 0 END)
            + (CASE WHEN RapidSupplierChange = 1 THEN 10 ELSE 0 END)
        ) AS RiskScore,
        
        -- Risk band
        CASE
            WHEN (
                  (CASE WHEN ABS(Z_GL_Supplier) >= 3 THEN 40 ELSE 0 END)
                + (CASE WHEN User_Txn30d > 10 THEN 25 ELSE 0 END)
                + (CASE WHEN TxnLast30d < 1 THEN 10 ELSE 0 END)
                + (CASE WHEN Burst_Count >= 3 THEN 10 ELSE 0 END)
                + (CASE WHEN Is_OutsideBusinessHours = 1 THEN 10 ELSE 0 END)
                + (CASE WHEN Is_RoundNumberAmount = 1 THEN 5 ELSE 0 END)
                + (CASE WHEN RapidSupplierChange = 1 THEN 10 ELSE 0 END)
            ) >= 60 THEN 'HIGH'
            WHEN (
                  (CASE WHEN ABS(Z_GL_Supplier) >= 3 THEN 40 ELSE 0 END)
                + (CASE WHEN User_Txn30d > 10 THEN 25 ELSE 0 END)
                + (CASE WHEN TxnLast30d < 1 THEN 10 ELSE 0 END)
                + (CASE WHEN Burst_Count >= 3 THEN 10 ELSE 0 END)
                + (CASE WHEN Is_OutsideBusinessHours = 1 THEN 10 ELSE 0 END)
                + (CASE WHEN Is_RoundNumberAmount = 1 THEN 5 ELSE 0 END)
                + (CASE WHEN RapidSupplierChange = 1 THEN 10 ELSE 0 END)
            ) >= 30 THEN 'MEDIUM'
            ELSE 'LOW'
        END AS RiskBand,
        
        -- Random audit
        CASE WHEN ABS(CHECKSUM(NEWID())) % 100 < @SamplePct THEN 'Yes' ELSE 'No' END AS Flag_RandomAudit,
        
        -- Score breakdown
        (CASE WHEN ABS(Z_GL_Supplier) >= 3 THEN 40 ELSE 0 END) AS Score_Outlier,
        (CASE WHEN User_Txn30d > 10 THEN 25 ELSE 0 END) AS Score_BusyUser,
        (CASE WHEN TxnLast30d < 1 THEN 10 ELSE 0 END) AS Score_QuietSupplier,
        (CASE WHEN Burst_Count >= 3 THEN 10 ELSE 0 END) AS Score_Burst,
        (CASE WHEN Is_OutsideBusinessHours = 1 THEN 10 ELSE 0 END) AS Score_AfterHours,
        (CASE WHEN Is_RoundNumberAmount = 1 THEN 5 ELSE 0 END) AS Score_RoundAmount,
        (CASE WHEN RapidSupplierChange = 1 THEN 10 ELSE 0 END) AS Score_SupplierHop

    FROM scored
    ORDER BY RiskScore DESC, LineId;
END
GO

PRINT '✓ Fraud detection procedure created';
PRINT '';
PRINT '========================================';
PRINT '✓ TEST FRAMEWORK SETUP COMPLETE';
PRINT '========================================';
GO

