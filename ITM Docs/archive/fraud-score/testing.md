# Fraud score: testing

How the fraud-score procedure and its baseline statistics were tested: the quick tests against the real tables, three isolated test suites, and the expected values the statistics checks use. Archived: the fraud-score work is no longer in use.

## Quick tests against the real objects

These run against `dbo` objects in `onsitelive-db-dev` and the replica tables, after the setup in [README.md](README.md#setup).

| Script | What it does |
| ------ | ------------ |
| `sql/11-test-sp_PO_FraudScore_Advanced.sql` | Checks the procedure and `PO_Stats_Baseline` exist and are populated, scores one hard-coded line (`882364149`, GL `100.1603.50000.00`, supplier `1800B001`, requester `NAOMI.HARRISON`, qty 10, total 4500) with burst window 24, prints the duration in ms, then shows the baseline row for that GL code + supplier or warns that none exists. Edit the `INSERT` near line 90 to test other inputs. |
| `sql/12-test-sp_PO_FraudScore_Advanced-multi-case.sql` | Five cases through the procedure with burst window 48: a normal line (4500), a high-value outlier (500,000, qty 100), a round amount (5000.00), a GL code + supplier with no baseline (`999.9999.99999.99` / `NEWSUPPLIER`), and a batch of three lines. Review the output by eye: scores, bands, audit flags, and that the baseline came from the table. |
| `sql/07-verify-baseline-setup.sql` to `sql/10-check-null-keys-in-view.sql` | Setup checks; see the README file list. |

The real-data example used throughout was that requester ordering on GL `100.1603.50000.00` from supplier `1800B001`; early drafts used a line total of 49,500, later ones 4,500. The example baseline row recorded for supplier `1800B001` (on GL `100.1431.60408.00`) had 9 transactions between 47,000 and 52,000, average 49,500, standard deviation 1,561.25. Debug queries listed that supplier's completed lines and the requester's orders from other suppliers on the same GL code over 60 days, to check the supplier-hopping rule.

## Test suites

There are three suites, all in `sql/tests/`. The last two are the most complete and are fully isolated in their own schemas: they create their own tables and data, never touch `dbo` or production tables, run on any database, and remove everything with one script.

| Suite | Folder | Tests | Schema |
| ----- | ------ | ----- | ------ |
| TestSchema suite | `tests/test-schema/` | View, refresh procedure, table and scoring procedure on a copy of the PO tables | `TestSchema` |
| BaselineStatsTest | `tests/baseline-stats-test/` | Accuracy of the median, MAD, mean and standard deviation calculations | `BaselineStatsTest` |
| FraudDetectionTest | `tests/fraud-detection-test/` | All seven rules, the bands and the random audit, end to end | `FraudDetectionTest` |

The master scripts use SQLCMD `:r` includes, so run them in SQLCMD mode in SSMS (or with `sqlcmd`). The two framework masters include files by bare name and work from inside their folder. The TestSchema master includes paths of the form `"Optimise Speed Enhanced SQL Files\Test Scripts\<file>"`, from the folder it used to live in; correct those paths before running it. File names inside the suites are unchanged so the includes still match.

Coverage:

| Feature | FraudDetectionTest | BaselineStatsTest |
| ------- | ------------------ | ----------------- |
| Baseline statistics | Uses pre-populated values | Tests the calculation |
| Median, MAD | No | Yes |
| Modified Z-score | Yes | Yes |
| User activity, burst, business hours, round numbers, supplier hopping | Yes | No |
| Risk bands | Yes | Partly |
| Random audit | Yes | No |

To understand the system, start with BaselineStatsTest (how baselines and the modified Z-score are computed), then FraudDetectionTest (how they feed the score). For a major change, run both. They can also be set up side by side (BaselineStatsTest `01` and `02`, then FraudDetectionTest `01`) for cross-testing, then cleaned up with both cleanup scripts.

Check nothing is left behind:

```sql
SELECT 'Schema' AS ObjectType, name AS ObjectName
FROM sys.schemas
WHERE name IN ('FraudDetectionTest', 'BaselineStatsTest')

UNION ALL

SELECT 'Table', name
FROM sys.tables
WHERE schema_id IN (SCHEMA_ID('FraudDetectionTest'), SCHEMA_ID('BaselineStatsTest'));
```

### TestSchema suite

`00_Run_All_Tests.sql` waits 5 seconds, then runs `01` to `07` in order:

1. `01_Create_Test_Schema_And_Tables.sql` creates `TestSchema`, copies of `po_orders` and `po_orderdetails`, the view `TestSchema.v_TestViewPOStats`, the table `TestSchema.PO_Stats_Baseline` and the type `TestSchema.tvp_NewPOLines`. It runs `USE master;` after creating the schema, so the tables land in `master` unless that line is removed.
2. `02_Insert_Test_Data.sql` inserts orders 900000001 to 900000061 (the range 900000000 to 900000999 was reserved for test data).
3. `03_Test_View.sql`, `04_Create_Refresh_Procedure.sql`, `05_Create_Stored_Procedure.sql`, `06_Test_Table_And_Refresh.sql`, `07_Test_Stored_Procedure.sql` test the view, create the refresh and scoring procedures in `TestSchema`, refresh the table, and run the scoring cases.

`99_Revert_Everything.sql` waits 5 seconds, then drops every `TestSchema` object.

Test data (completed orders unless stated):

| Group | GL code | Supplier | Line totals |
| ----- | ------- | -------- | ----------- |
| 1 | `100.1603.50000.00` | `1800B001` | 1000, 2000, 3000, 4000, 5000, 6000, 7000, 8000 (median 4500) |
| 2 | `100.1603.50000.00` | `1800B002` | 1500, 2500, 3500 |
| 3 | `100.1431.60408.00` | `1800B001` | 4500, 5500, 6500, 7500 |
| 4 | `100.1431.60408.00` | `1800B003` | 5000, 6000 |
| 5 | `999.9999.99999.99` | `NEWSUPPLIER` | 2500 (single transaction) |
| 6 | `100.1603.50000.00` | `1800B001` | 1000, 2000, `PENDING` and `DRAFT`, must not appear in the view |
| 7 | `100.1603.50000.00` | `1800B001` | 50000, 75000 (outliers) |

An earlier version of this suite inserted the same data straight into `orgotestrepl.dbo.po_orders` and `po_orderdetails` and tested the `dbo` objects; it was replaced by this self-contained one. Its cleanup was:

```sql
DELETE FROM orgotestrepl.dbo.po_orderdetails
WHERE po_number BETWEEN 900000000 AND 900000999;

DELETE FROM orgotestrepl.dbo.po_orders
WHERE po_number BETWEEN 900000000 AND 900000999;
```

### FraudDetectionTest

`00_RunAllTests.sql` waits 3 seconds, then runs setup, scenarios and cleanup. Run the parts on their own to keep the objects for inspection:

1. `01_Setup_TestFramework.sql` creates the schema, tables, test data, the type `FraudDetectionTest.tvp_TestPOLines` and the procedure `FraudDetectionTest.sp_FraudScore_Analyzer` (the same seven rules as the final procedure, burst window 24 hours).
2. `02_Run_TestScenarios.sql` runs the scenarios and a summary report.
3. `03_Cleanup_RemoveAll.sql` drops it all. If a drop fails because the type is in use or on a foreign key, run the cleanup again or drop the tables by hand first.

Test data: baselines for 7 GL code + supplier pairs with precomputed median, MAD, average and standard deviation; about 20 to 25 historical orders; five requesters:

| Requester | Pattern |
| --------- | ------- |
| `normal.user@test.com` | 5 orders in 30 days |
| `busy.user@test.com` | 15 orders in 30 days |
| `burst.user@test.com` | 5 orders in the last 24 hours |
| `hopper.user@test.com` | Changed supplier recently |
| `inactive.user@test.com` | No recent orders |

Scenarios and expected results (from the script):

| Test | Expected score | Expected band |
| ---- | -------------- | ------------- |
| 1 Normal purchase | 0 | LOW |
| 2 Amount outlier | 40 | MEDIUM |
| 3 Busy user | 25 | LOW (under 30) |
| 4 Quiet supplier | 10 | LOW |
| 5 Burst activity | 10 | LOW |
| 6 Round amount | 5 | LOW |
| 7 Supplier hopping | 10 | LOW |
| 8 Outlier plus busy user | 65 | HIGH |
| 9 Perfect storm | 65 or more | HIGH |
| 10 Batch of mixed lines | | all bands present |

The script titles tests 3, 4, 5 and 7 "MEDIUM RISK" although their expected band is LOW; the expected band is the one to trust. After-hours adds 10 to any test run outside 08:00 to 18:00 Sydney time, so expected scores only hold during business hours.

Ad hoc use:

```sql
DECLARE @Test FraudDetectionTest.tvp_TestPOLines;
INSERT INTO @Test (LineId, GL_Code, Supplier, Ordered_By, Qty, Line_Total)
VALUES (1, 'GL-IT-001', 'TECH-SUPPLIER-A', 'normal.user@test.com', 1, 1150.00);

EXEC FraudDetectionTest.sp_FraudScore_Analyzer @NewLines = @Test, @SamplePct = 0;
```

### BaselineStatsTest

`00_RunAllTests.sql` waits 3 seconds, then runs `01`, `02`, `02b`, `03` and `04`. The quick check (about 5 minutes) is `01`, then `02b`, then `02c`.

| Script | Purpose |
| ------ | ------- |
| `01_Setup_SourceTables.sql` | Creates `po_orders` and `po_orderdetails` in the schema and about 50 orders across eight scenarios |
| `02_Create_And_Test_View.sql` | Creates `BaselineStatsTest.v_PO_Baseline_Stats` (the same staged CTE as the real view) and checks it |
| `02b_Validate_ExactCalculations.sql` | Seven scenarios with known answers and automatic pass or fail |
| `02c_Validation_Summary.sql` | Pass rate summary |
| `03_Test_With_FraudDetection.sql` | `BaselineStatsTest.sp_Test_FraudDetection` on top of the view: normal purchase, outlier, new GL code with no baseline, low-variance and high-variance baselines |
| `04_Cleanup.sql` | Drops everything, including the `ExpectedResults` table |

Data scenarios in `01`: IT equipment, normal spread (10 lines, 900 to 1,400, median about 1,100, expect MAD about 150 to 200, standard deviation about 200 to 300); office supplies, low variance (8 lines, 470 to 520, expect MAD about 10 to 15, standard deviation about 15 to 20); construction, high variance with outliers (12 lines, 500 to 3,500, expect MAD about 400 to 600, standard deviation about 700 to 900); small purchases, 20 lines; a rare supplier with only 2 lines; one supplier on several GL codes (statistics must be per GL code + supplier); a mix of `COMPLETED`, `PENDING` and `CANCELLED` (only completed counted); `NULL` GL codes.

Exact-value scenarios in `02b`:

| Scenario | Data | Median | MAD | Average | Std dev | Count |
| -------- | ---- | ------ | --- | ------- | ------- | ----- |
| 1 Simple 5 | 100, 200, 300, 400, 500 | 300 | 100 | 300 | 158.1139 | 5 |
| 2 Even 6 | 50, 100, 150, 200, 250, 300 | 175 | 75 | 175 | 93.5414 | 6 |
| 3 Outlier | 100, 100, 100, 100, 5000 | 100 | 0 | 1080 | 2191.3466 | 5 |
| 4 Symmetric | 100, 200, 300, 400, 500, 400, 300, 200, 100 | 300 | 100 | 277.78 | 139.4433 | 9 |
| 5 Single | 500 | 500 | 0 | 500 | 0 or `NULL` | 1 |
| 6 Two values | 300, 700 | 500 | 200 | 500 | 282.8427 | 2 |
| 7 Normal | 1000, 1100, 1200, 1200, 1200, 1300, 1400 | 1200 | 100 | 1200 | 129.0994 | 7 |

Tolerances: median, MAD and average within 0.01; standard deviation within 1.0 (floating point and square roots); count exact. Target: every scenario shows `ALL PASS`, 100% pass rate.

Manual check of a scenario:

```sql
SELECT line_total
FROM BaselineStatsTest.po_orderdetails d
INNER JOIN BaselineStatsTest.po_orders o ON d.po_number = o.po_number
WHERE d.gl_code = 'GL-VALID-001'
ORDER BY line_total;
```

This should return 100, 200, 300, 400, 500 for scenario 1.

## The standard deviation correction (5 Nov 2025)

The first run of `02b` failed scenarios 1, 3, 4 and 7 on standard deviation (differences 79.06, 641.51, 1.98 and 53.47). The expected values were wrong, not the view: they had divided the variance by n - 1 twice. For scenario 1, variance = 100000 / 4 = 25000; the wrong value was the square root of 25000 / 4, 79.06; the right value is the square root of 25000, 158.11.

| Scenario | Wrong | Corrected | SQL Server returns |
| -------- | ----- | --------- | ------------------ |
| 1 | 79.06 | 158.11 | 158.1139 |
| 2 | 93.54 | 93.54 | 93.5414 |
| 3 | 1549.84 | 2191.35 | 2191.3466 |
| 4 | 141.42 | 139.44 | 139.4433 |
| 5 | 0.00 | 0.00 | `NULL` |
| 6 | 282.84 | 282.84 | 282.8427 |
| 7 | 182.57 | 129.10 | 129.0994 |

The fix corrected the expected values, added `GO` batch separators to `02b`, raised the standard deviation tolerance from 0.01 to 1.0, and made `04_Cleanup.sql` drop the `ExpectedResults` table. All seven scenarios then passed.

Lessons:

- SQL Server's `STDEV()` is the sample standard deviation, the square root of the sum of squared deviations divided by n - 1 (Bessel's correction). It returns `NULL` for a single value. `STDEVP()` divides by n. For 100 to 500 the sample value is 158.11 and the population value is 141.42.
- Scenario 3 is the argument for MAD: one outlier leaves MAD at 0 but inflates the standard deviation to 2191.35, and the average (1080) is pulled far from the median (100). A mean and standard deviation baseline is skewed by the very outliers it should catch. (One reference table in the old notes still quoted the uncorrected 1549.84 for scenario 3.)
- Document tolerances: tight for exact statistics, looser for derived ones.

## Formulas

```text
Median   odd n:  middle value when sorted
         even n: (value[n/2] + value[n/2 + 1]) / 2
MAD      median of |value - median|
Average  sum(values) / count(values)
Std dev  sqrt( sum((x - mean)^2) / (n - 1) )        -- SQL Server STDEV()
Modified Z-score (textbook)  0.6745 x (value - median) / MAD, outlier if |Z| >= 3
Modified Z-score (as coded)  (value - median) / MAD
```
