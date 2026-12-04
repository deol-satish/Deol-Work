/****** =================================================================
        BASELINE STATISTICS VIEW TEST FRAMEWORK - SETUP
        Part 1: Creates source tables and populates test data
   ================================================================= ******/

PRINT '========================================';
PRINT 'BASELINE STATISTICS VIEW TEST';
PRINT 'Creating source tables and test data...';
PRINT '========================================';
PRINT '';

/*--------------------------------------------------------------
  STEP 1: Create Test Schema
--------------------------------------------------------------*/
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'BaselineStatsTest')
BEGIN
    EXEC('CREATE SCHEMA BaselineStatsTest');
    PRINT '✓ Schema [BaselineStatsTest] created';
END
ELSE
BEGIN
    PRINT 'ℹ️  Schema [BaselineStatsTest] already exists';
END
GO

/*--------------------------------------------------------------
  STEP 2: Create Source Tables (mimicking orgotestrepl.dbo)
--------------------------------------------------------------*/
PRINT '';
PRINT 'Creating source tables...';

-- PO Orders Table
IF OBJECT_ID('BaselineStatsTest.po_orders', 'U') IS NOT NULL
    DROP TABLE BaselineStatsTest.po_orders;

CREATE TABLE BaselineStatsTest.po_orders
(
    po_number      INT PRIMARY KEY,
    supplier       NVARCHAR(100) NOT NULL,
    status         NVARCHAR(20) NOT NULL,
    po_date        DATETIME NOT NULL,
    ordered_by     NVARCHAR(100) NULL
);

-- PO Order Details Table
IF OBJECT_ID('BaselineStatsTest.po_orderdetails', 'U') IS NOT NULL
    DROP TABLE BaselineStatsTest.po_orderdetails;

CREATE TABLE BaselineStatsTest.po_orderdetails
(
    detail_id      INT IDENTITY(1,1) PRIMARY KEY,
    po_number      INT NOT NULL,
    gl_code        NVARCHAR(50) NOT NULL,
    line_total     MONEY NOT NULL,
    FOREIGN KEY (po_number) REFERENCES BaselineStatsTest.po_orders(po_number) ON DELETE CASCADE
);

PRINT '✓ Source tables created';
GO

/*--------------------------------------------------------------
  STEP 3: Populate Test Data for Statistical Analysis
--------------------------------------------------------------*/
PRINT '';
PRINT 'Populating test data for statistical analysis...';
PRINT '';

-- Scenario 1: IT Equipment - Normal Distribution
PRINT 'Scenario 1: IT Equipment (Normal Distribution)';
INSERT INTO BaselineStatsTest.po_orders (po_number, supplier, status, po_date, ordered_by)
VALUES 
    (1001, 'TECH-SUPPLIER-A', 'COMPLETED', DATEADD(DAY, -90, GETUTCDATE()), 'user1@test.com'),
    (1002, 'TECH-SUPPLIER-A', 'COMPLETED', DATEADD(DAY, -85, GETUTCDATE()), 'user2@test.com'),
    (1003, 'TECH-SUPPLIER-A', 'COMPLETED', DATEADD(DAY, -80, GETUTCDATE()), 'user1@test.com'),
    (1004, 'TECH-SUPPLIER-A', 'COMPLETED', DATEADD(DAY, -75, GETUTCDATE()), 'user3@test.com'),
    (1005, 'TECH-SUPPLIER-A', 'COMPLETED', DATEADD(DAY, -70, GETUTCDATE()), 'user2@test.com'),
    (1006, 'TECH-SUPPLIER-A', 'COMPLETED', DATEADD(DAY, -65, GETUTCDATE()), 'user1@test.com'),
    (1007, 'TECH-SUPPLIER-A', 'COMPLETED', DATEADD(DAY, -60, GETUTCDATE()), 'user3@test.com'),
    (1008, 'TECH-SUPPLIER-A', 'COMPLETED', DATEADD(DAY, -55, GETUTCDATE()), 'user2@test.com'),
    (1009, 'TECH-SUPPLIER-A', 'COMPLETED', DATEADD(DAY, -50, GETUTCDATE()), 'user1@test.com'),
    (1010, 'TECH-SUPPLIER-A', 'COMPLETED', DATEADD(DAY, -45, GETUTCDATE()), 'user3@test.com');

-- Normal distribution around $1,100 median
INSERT INTO BaselineStatsTest.po_orderdetails (po_number, gl_code, line_total)
VALUES 
    (1001, 'GL-IT-001', 900.00),
    (1002, 'GL-IT-001', 1000.00),
    (1003, 'GL-IT-001', 1050.00),
    (1004, 'GL-IT-001', 1100.00),  -- Median will be around here
    (1005, 'GL-IT-001', 1100.00),
    (1006, 'GL-IT-001', 1150.00),
    (1007, 'GL-IT-001', 1200.00),
    (1008, 'GL-IT-001', 1250.00),
    (1009, 'GL-IT-001', 1300.00),
    (1010, 'GL-IT-001', 1400.00);

PRINT '  ✓ Inserted 10 transactions';
PRINT '';

-- Scenario 2: Office Supplies - Low Variance
PRINT 'Scenario 2: Office Supplies (Low Variance)';
INSERT INTO BaselineStatsTest.po_orders (po_number, supplier, status, po_date, ordered_by)
VALUES 
    (2001, 'OFFICE-SUPPLIER-B', 'COMPLETED', DATEADD(DAY, -88, GETUTCDATE()), 'user1@test.com'),
    (2002, 'OFFICE-SUPPLIER-B', 'COMPLETED', DATEADD(DAY, -82, GETUTCDATE()), 'user2@test.com'),
    (2003, 'OFFICE-SUPPLIER-B', 'COMPLETED', DATEADD(DAY, -76, GETUTCDATE()), 'user1@test.com'),
    (2004, 'OFFICE-SUPPLIER-B', 'COMPLETED', DATEADD(DAY, -70, GETUTCDATE()), 'user3@test.com'),
    (2005, 'OFFICE-SUPPLIER-B', 'COMPLETED', DATEADD(DAY, -64, GETUTCDATE()), 'user2@test.com'),
    (2006, 'OFFICE-SUPPLIER-B', 'COMPLETED', DATEADD(DAY, -58, GETUTCDATE()), 'user1@test.com'),
    (2007, 'OFFICE-SUPPLIER-B', 'COMPLETED', DATEADD(DAY, -52, GETUTCDATE()), 'user3@test.com'),
    (2008, 'OFFICE-SUPPLIER-B', 'COMPLETED', DATEADD(DAY, -46, GETUTCDATE()), 'user2@test.com');

-- Very tight distribution (low MAD expected)
INSERT INTO BaselineStatsTest.po_orderdetails (po_number, gl_code, line_total)
VALUES 
    (2001, 'GL-OFF-001', 470.00),
    (2002, 'GL-OFF-001', 480.00),
    (2003, 'GL-OFF-001', 480.00),
    (2004, 'GL-OFF-001', 490.00),  -- Median around here
    (2005, 'GL-OFF-001', 490.00),
    (2006, 'GL-OFF-001', 500.00),
    (2007, 'GL-OFF-001', 510.00),
    (2008, 'GL-OFF-001', 520.00);

PRINT '  ✓ Inserted 8 transactions';
PRINT '';

-- Scenario 3: Construction - High Variance with Outliers
PRINT 'Scenario 3: Construction Materials (High Variance)';
INSERT INTO BaselineStatsTest.po_orders (po_number, supplier, status, po_date, ordered_by)
VALUES 
    (3001, 'CONSTRUCTION-C', 'COMPLETED', DATEADD(DAY, -92, GETUTCDATE()), 'user1@test.com'),
    (3002, 'CONSTRUCTION-C', 'COMPLETED', DATEADD(DAY, -86, GETUTCDATE()), 'user2@test.com'),
    (3003, 'CONSTRUCTION-C', 'COMPLETED', DATEADD(DAY, -80, GETUTCDATE()), 'user3@test.com'),
    (3004, 'CONSTRUCTION-C', 'COMPLETED', DATEADD(DAY, -74, GETUTCDATE()), 'user1@test.com'),
    (3005, 'CONSTRUCTION-C', 'COMPLETED', DATEADD(DAY, -68, GETUTCDATE()), 'user2@test.com'),
    (3006, 'CONSTRUCTION-C', 'COMPLETED', DATEADD(DAY, -62, GETUTCDATE()), 'user3@test.com'),
    (3007, 'CONSTRUCTION-C', 'COMPLETED', DATEADD(DAY, -56, GETUTCDATE()), 'user1@test.com'),
    (3008, 'CONSTRUCTION-C', 'COMPLETED', DATEADD(DAY, -50, GETUTCDATE()), 'user2@test.com'),
    (3009, 'CONSTRUCTION-C', 'COMPLETED', DATEADD(DAY, -44, GETUTCDATE()), 'user3@test.com'),
    (3010, 'CONSTRUCTION-C', 'COMPLETED', DATEADD(DAY, -38, GETUTCDATE()), 'user1@test.com'),
    (3011, 'CONSTRUCTION-C', 'COMPLETED', DATEADD(DAY, -32, GETUTCDATE()), 'user2@test.com'),
    (3012, 'CONSTRUCTION-C', 'COMPLETED', DATEADD(DAY, -26, GETUTCDATE()), 'user3@test.com');

-- Wide distribution with outliers (high MAD expected)
INSERT INTO BaselineStatsTest.po_orderdetails (po_number, gl_code, line_total)
VALUES 
    (3001, 'GL-BUILD-001', 500.00),   -- Low outlier
    (3002, 'GL-BUILD-001', 1000.00),
    (3003, 'GL-BUILD-001', 1200.00),
    (3004, 'GL-BUILD-001', 1400.00),
    (3005, 'GL-BUILD-001', 1450.00),  -- Median around here
    (3006, 'GL-BUILD-001', 1500.00),
    (3007, 'GL-BUILD-001', 1600.00),
    (3008, 'GL-BUILD-001', 1800.00),
    (3009, 'GL-BUILD-001', 2000.00),
    (3010, 'GL-BUILD-001', 2200.00),
    (3011, 'GL-BUILD-001', 2500.00),
    (3012, 'GL-BUILD-001', 3500.00);  -- High outlier

PRINT '  ✓ Inserted 12 transactions';
PRINT '';

-- Scenario 4: Small Purchases - Large Volume
PRINT 'Scenario 4: Small Purchases (Large Volume)';
INSERT INTO BaselineStatsTest.po_orders (po_number, supplier, status, po_date, ordered_by)
SELECT 
    4000 + n, 
    'SMALL-SUPPLIER-D', 
    'COMPLETED', 
    DATEADD(DAY, -(95 - (n * 3)), GETUTCDATE()),
    CASE n % 3 WHEN 0 THEN 'user1@test.com' WHEN 1 THEN 'user2@test.com' ELSE 'user3@test.com' END
FROM (VALUES (1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),(12),(13),(14),(15),(16),(17),(18),(19),(20)) AS Numbers(n);

-- Small consistent purchases
INSERT INTO BaselineStatsTest.po_orderdetails (po_number, gl_code, line_total)
SELECT 
    4000 + n,
    'GL-SMALL-001',
    90 + (n * 2.5)  -- Range: $92.50 to $140
FROM (VALUES (1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),(12),(13),(14),(15),(16),(17),(18),(19),(20)) AS Numbers(n);

PRINT '  ✓ Inserted 20 transactions';
PRINT '';

-- Scenario 5: Rare Supplier - Minimal Transactions
PRINT 'Scenario 5: Rare Supplier (Minimal Data)';
INSERT INTO BaselineStatsTest.po_orders (po_number, supplier, status, po_date, ordered_by)
VALUES 
    (5001, 'RARE-SUPPLIER-E', 'COMPLETED', DATEADD(DAY, -60, GETUTCDATE()), 'user1@test.com'),
    (5002, 'RARE-SUPPLIER-E', 'COMPLETED', DATEADD(DAY, -30, GETUTCDATE()), 'user2@test.com');

INSERT INTO BaselineStatsTest.po_orderdetails (po_number, gl_code, line_total)
VALUES 
    (5001, 'GL-RARE-001', 1200.00),
    (5002, 'GL-RARE-001', 1300.00);

PRINT '  ✓ Inserted 2 transactions';
PRINT '';

-- Scenario 6: Multiple GL Codes - Same Supplier
PRINT 'Scenario 6: Same Supplier, Different GL Codes';
INSERT INTO BaselineStatsTest.po_orders (po_number, supplier, status, po_date, ordered_by)
VALUES 
    (6001, 'TECH-SUPPLIER-A', 'COMPLETED', DATEADD(DAY, -40, GETUTCDATE()), 'user1@test.com'),
    (6002, 'TECH-SUPPLIER-A', 'COMPLETED', DATEADD(DAY, -35, GETUTCDATE()), 'user2@test.com'),
    (6003, 'TECH-SUPPLIER-A', 'COMPLETED', DATEADD(DAY, -30, GETUTCDATE()), 'user3@test.com'),
    (6004, 'TECH-SUPPLIER-A', 'COMPLETED', DATEADD(DAY, -25, GETUTCDATE()), 'user1@test.com'),
    (6005, 'TECH-SUPPLIER-A', 'COMPLETED', DATEADD(DAY, -20, GETUTCDATE()), 'user2@test.com');

-- Different GL codes under same supplier
INSERT INTO BaselineStatsTest.po_orderdetails (po_number, gl_code, line_total)
VALUES 
    (6001, 'GL-IT-002', 2000.00),  -- Software licenses
    (6002, 'GL-IT-002', 2100.00),
    (6003, 'GL-IT-002', 2200.00),
    (6004, 'GL-IT-003', 500.00),   -- IT Supplies
    (6005, 'GL-IT-003', 550.00);

PRINT '  ✓ Inserted 5 transactions across different GL codes';
PRINT '';

-- Scenario 7: Non-COMPLETED Status (Should be excluded from view)
PRINT 'Scenario 7: Non-COMPLETED Orders (Should be excluded)';
INSERT INTO BaselineStatsTest.po_orders (po_number, supplier, status, po_date, ordered_by)
VALUES 
    (7001, 'TEST-SUPPLIER-F', 'PENDING', DATEADD(DAY, -10, GETUTCDATE()), 'user1@test.com'),
    (7002, 'TEST-SUPPLIER-F', 'CANCELLED', DATEADD(DAY, -8, GETUTCDATE()), 'user2@test.com'),
    (7003, 'TEST-SUPPLIER-F', 'COMPLETED', DATEADD(DAY, -5, GETUTCDATE()), 'user3@test.com');

INSERT INTO BaselineStatsTest.po_orderdetails (po_number, gl_code, line_total)
VALUES 
    (7001, 'GL-TEST-001', 1000.00),  -- PENDING - should be excluded
    (7002, 'GL-TEST-001', 1100.00),  -- CANCELLED - should be excluded
    (7003, 'GL-TEST-001', 1200.00);  -- COMPLETED - should be included

PRINT '  ✓ Inserted 3 transactions with mixed statuses';
PRINT '';

-- Scenario 8: NULL GL Codes (Should be handled)
PRINT 'Scenario 8: Data Quality Issues (NULL handling)';
INSERT INTO BaselineStatsTest.po_orders (po_number, supplier, status, po_date, ordered_by)
VALUES 
    (8001, 'DATA-QUALITY-TEST', 'COMPLETED', DATEADD(DAY, -15, GETUTCDATE()), 'user1@test.com'),
    (8002, 'DATA-QUALITY-TEST', 'COMPLETED', DATEADD(DAY, -12, GETUTCDATE()), 'user2@test.com');

INSERT INTO BaselineStatsTest.po_orderdetails (po_number, gl_code, line_total)
VALUES 
    (8001, NULL, 500.00),           -- NULL GL code
    (8002, 'GL-VALID-001', 600.00); -- Valid GL code

PRINT '  ✓ Inserted 2 transactions with data quality issues';
PRINT '';

/*--------------------------------------------------------------
  STEP 4: Display Summary Statistics
--------------------------------------------------------------*/
PRINT '';
PRINT '========================================';
PRINT 'DATA SUMMARY';
PRINT '========================================';

-- Total records
SELECT 
    'Total PO Orders' AS Metric,
    COUNT(*) AS Count
FROM BaselineStatsTest.po_orders
UNION ALL
SELECT 
    'Total PO Details',
    COUNT(*)
FROM BaselineStatsTest.po_orderdetails
UNION ALL
SELECT 
    'COMPLETED Orders',
    COUNT(*)
FROM BaselineStatsTest.po_orders
WHERE status = 'COMPLETED'
UNION ALL
SELECT 
    'Unique GL Codes',
    COUNT(DISTINCT gl_code)
FROM BaselineStatsTest.po_orderdetails
WHERE gl_code IS NOT NULL
UNION ALL
SELECT 
    'Unique Suppliers',
    COUNT(DISTINCT supplier)
FROM BaselineStatsTest.po_orders;

PRINT '';
PRINT 'Breakdown by GL Code + Supplier:';
SELECT 
    ISNULL(d.gl_code, 'NULL') AS GL_Code,
    o.supplier AS Supplier,
    COUNT(*) AS TransactionCount,
    MIN(d.line_total) AS MinAmount,
    MAX(d.line_total) AS MaxAmount,
    AVG(d.line_total) AS AvgAmount
FROM BaselineStatsTest.po_orderdetails d
INNER JOIN BaselineStatsTest.po_orders o ON d.po_number = o.po_number
WHERE o.status = 'COMPLETED'
GROUP BY d.gl_code, o.supplier
ORDER BY COUNT(*) DESC;

PRINT '';
PRINT '========================================';
PRINT '✓ SETUP COMPLETE';
PRINT '========================================';
PRINT '';
PRINT 'Source tables created and populated with test data.';
PRINT 'Ready to create and test the baseline statistics view.';
PRINT '';
GO

