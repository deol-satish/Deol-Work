-- ============================================
-- Insert Test Data
-- ============================================
-- Inserts comprehensive test data covering all scenarios

SET NOCOUNT ON;

PRINT '========================================';
PRINT 'Inserting Test Data';
PRINT '========================================';
PRINT '';

------------------------------------------------------------
-- 1️⃣ Insert Test Orders
------------------------------------------------------------
PRINT 'Inserting test orders...';

INSERT INTO TestSchema.po_orders
    (po_number, supplier, status, po_date, ordered_by)
VALUES
    -- Group 1: GL_Code '100.1603.50000.00', Supplier '1800B001' 
    -- 8 transactions for median/MAD calculation: [1000, 2000, 3000, 4000, 5000, 6000, 7000, 8000]
    (900000001, '1800B001', 'COMPLETED', DATEADD(DAY, -10, GETDATE()), 'TESTUSER1'),
    (900000002, '1800B001', 'COMPLETED', DATEADD(DAY, -20, GETDATE()), 'TESTUSER2'),
    (900000003, '1800B001', 'COMPLETED', DATEADD(DAY, -30, GETDATE()), 'TESTUSER3'),
    (900000004, '1800B001', 'COMPLETED', DATEADD(DAY, -40, GETDATE()), 'TESTUSER1'),
    (900000005, '1800B001', 'COMPLETED', DATEADD(DAY, -50, GETDATE()), 'TESTUSER2'),
    (900000006, '1800B001', 'COMPLETED', DATEADD(DAY, -60, GETDATE()), 'TESTUSER3'),
    (900000007, '1800B001', 'COMPLETED', DATEADD(DAY, -70, GETDATE()), 'TESTUSER1'),
    (900000008, '1800B001', 'COMPLETED', DATEADD(DAY, -80, GETDATE()), 'TESTUSER2'),
    
    -- Group 2: GL_Code '100.1603.50000.00', Supplier '1800B002'
    (900000010, '1800B002', 'COMPLETED', DATEADD(DAY, -15, GETDATE()), 'TESTUSER4'),
    (900000011, '1800B002', 'COMPLETED', DATEADD(DAY, -25, GETDATE()), 'TESTUSER4'),
    (900000012, '1800B002', 'COMPLETED', DATEADD(DAY, -35, GETDATE()), 'TESTUSER5'),
    
    -- Group 3: GL_Code '100.1431.60408.00', Supplier '1800B001'
    (900000020, '1800B001', 'COMPLETED', DATEADD(DAY, -12, GETDATE()), 'TESTUSER6'),
    (900000021, '1800B001', 'COMPLETED', DATEADD(DAY, -22, GETDATE()), 'TESTUSER6'),
    (900000022, '1800B001', 'COMPLETED', DATEADD(DAY, -32, GETDATE()), 'TESTUSER7'),
    (900000023, '1800B001', 'COMPLETED', DATEADD(DAY, -42, GETDATE()), 'TESTUSER7'),
    
    -- Group 4: GL_Code '100.1431.60408.00', Supplier '1800B003'
    (900000030, '1800B003', 'COMPLETED', DATEADD(DAY, -5, GETDATE()), 'TESTUSER8'),
    (900000031, '1800B003', 'COMPLETED', DATEADD(DAY, -10, GETDATE()), 'TESTUSER8'),
    
    -- Group 5: Edge cases - Single transaction (for testing new supplier)
    (900000040, 'NEWSUPPLIER', 'COMPLETED', DATEADD(DAY, -1, GETDATE()), 'TESTUSER9'),
    
    -- Group 6: Pending/Draft orders (should NOT appear in view)
    (900000050, '1800B001', 'PENDING', DATEADD(DAY, -5, GETDATE()), 'TESTUSER10'),
    (900000051, '1800B001', 'DRAFT', DATEADD(DAY, -10, GETDATE()), 'TESTUSER10'),
    
    -- Group 7: High-value transactions (for outlier testing)
    (900000060, '1800B001', 'COMPLETED', DATEADD(DAY, -2, GETDATE()), 'TESTUSER11'),
    (900000061, '1800B001', 'COMPLETED', DATEADD(DAY, -3, GETDATE()), 'TESTUSER11');

PRINT '  ✓ Inserted ' + CAST(@@ROWCOUNT AS VARCHAR) + ' orders';
PRINT '';

------------------------------------------------------------
-- 2️⃣ Insert Test Order Details
------------------------------------------------------------
PRINT 'Inserting test order details...';

INSERT INTO TestSchema.po_orderdetails
    (po_number, gl_code, line_total, qty)
VALUES
    -- Group 1: GL_Code '100.1603.50000.00', Supplier '1800B001'
    -- Values for median/MAD: [1000, 2000, 3000, 4000, 5000, 6000, 7000, 8000]
    (900000001, '100.1603.50000.00', 1000.00, 10),
    (900000002, '100.1603.50000.00', 2000.00, 20),
    (900000003, '100.1603.50000.00', 3000.00, 30),
    (900000004, '100.1603.50000.00', 4000.00, 40),
    (900000005, '100.1603.50000.00', 5000.00, 50),
    (900000006, '100.1603.50000.00', 6000.00, 60),
    (900000007, '100.1603.50000.00', 7000.00, 70),
    (900000008, '100.1603.50000.00', 8000.00, 80),
    
    -- Group 2: GL_Code '100.1603.50000.00', Supplier '1800B002'
    (900000010, '100.1603.50000.00', 1500.00, 15),
    (900000011, '100.1603.50000.00', 2500.00, 25),
    (900000012, '100.1603.50000.00', 3500.00, 35),
    
    -- Group 3: GL_Code '100.1431.60408.00', Supplier '1800B001'
    (900000020, '100.1431.60408.00', 4500.00, 10),
    (900000021, '100.1431.60408.00', 5500.00, 11),
    (900000022, '100.1431.60408.00', 6500.00, 12),
    (900000023, '100.1431.60408.00', 7500.00, 13),
    
    -- Group 4: GL_Code '100.1431.60408.00', Supplier '1800B003'
    (900000030, '100.1431.60408.00', 5000.00, 10),
    (900000031, '100.1431.60408.00', 6000.00, 12),
    
    -- Group 5: Edge case - Single transaction
    (900000040, '999.9999.99999.99', 2500.00, 5),
    
    -- Group 6: Pending/Draft (should NOT appear in view)
    (900000050, '100.1603.50000.00', 1000.00, 10),
    (900000051, '100.1603.50000.00', 2000.00, 20),
    
    -- Group 7: High-value (outlier testing)
    (900000060, '100.1603.50000.00', 50000.00, 100),
    (900000061, '100.1603.50000.00', 75000.00, 150);

PRINT '  ✓ Inserted ' + CAST(@@ROWCOUNT AS VARCHAR) + ' order details';
PRINT '';

------------------------------------------------------------
-- 3️⃣ Summary
------------------------------------------------------------
PRINT '========================================';
PRINT 'Test Data Summary';
PRINT '========================================';
PRINT '';

SELECT 
    'Orders' AS TableName,
    COUNT(*) AS TotalRows,
    COUNT(DISTINCT supplier) AS UniqueSuppliers,
    COUNT(DISTINCT status) AS UniqueStatuses,
    SUM(CASE WHEN status = 'COMPLETED' THEN 1 ELSE 0 END) AS CompletedOrders
FROM TestSchema.po_orders;

SELECT 
    'OrderDetails' AS TableName,
    COUNT(*) AS TotalRows,
    COUNT(DISTINCT gl_code) AS UniqueGLCodes,
    COUNT(DISTINCT po_number) AS UniquePONumbers
FROM TestSchema.po_orderdetails;

PRINT '';
PRINT 'Test data inserted successfully!';
PRINT '';

GO

