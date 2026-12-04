# Onsite PO fraud score

The purchase-requisition fraud score built for Onsite Live in late 2025: what it scored, how the rules evolved, how the final baseline-table design works, and how to set it up and test it. Archived: this work is no longer in use.

## What it was

A SQL Server stored procedure, `dbo.sp_PO_FraudScore_Advanced`, that gave every line of a purchase requisition (PR) a risk score, a risk band and a random-audit flag.

- **Trigger.** Onsite Live called it whenever a PR was created or an existing PR was modified. It did not run for sub-hire PRs or for drafts.
- **Where it lived.** Programmability > Stored Procedures in the `onsitelive-db-uat` database (the handover document says UAT; the development scripts all start with `USE [onsitelive-db-dev]`).
- **Input.** A table-valued parameter of type `dbo.tvp_NewPOLines` with one row per PR line: `LineId BIGINT, GL_Code NVARCHAR(50), Supplier NVARCHAR(100), Ordered_By NVARCHAR(50), Qty INT, Line_Total DECIMAL(18,2)`. The `CREATE TYPE` for `dbo.tvp_NewPOLines` was never saved in these notes; the shape above is the test copy in `sql/tests/test-schema/01_Create_Test_Schema_And_Tables.sql`.
- **History it read.** Completed orders in `ORGOUATRepl.dbo.PO_Orders` and `ORGOUATRepl.dbo.PO_OrderDetails`, and per GL code + supplier statistics from `dbo.PO_Stats_Baseline`. The baseline view `v_TestViewPOStats` reads `orgotestrepl`, not `ORGOUATRepl`, so the baseline and the behavioural rules came from different replicas.
- **Output.** One row per line, most suspicious first: `LineId, GL_Code, Supplier, Qty, Line_Total, Z_GL_Supplier, User_Txn30d, TxnLast30d, Burst_Count, Is_OutsideBusinessHours, Is_RoundNumberAmount, RapidSupplierChange, Median_LineTotal, RiskScore, RiskBand, Flag_RandomAudit`.

Column details for the source tables are in [schema-reference.md](schema-reference.md). The two Word handover documents are in [docs/](docs/).

## Final rule set

Each line starts at 0 and collects points:

| # | Rule | Test | Points |
| - | ---- | ---- | ------ |
| 1 | Big amount outlier | MAD modified Z-score of `Line_Total` against the same GL code + supplier is 3 or more (absolute value) | 40 |
| 2 | Busy requester | The requester has more than 10 completed orders in the last 30 days | 25 |
| 3 | Inactive (quiet) supplier | The supplier has fewer than 1 transaction (see the note below on what the code counts) | 10 |
| 4 | Behavioural burst | The requester has 3 or more completed orders in the last `@BurstWindowHours` (24) | 10 |
| 5 | After hours | Scored outside 08:00 to 18:00 Sydney time | 10 |
| 6 | Round-number bias | The whole-dollar line total ends in 00 or 50 | 5 |
| 7 | Supplier hopping | The requester had a completed order on the same GL code from a different supplier in the last 14 days | 10 |

Bands: total 60 or more is `HIGH` (route to the fraud approver), 30 to 59 is `MEDIUM` (flag for manual review), below 30 is `LOW` (normal approval). Separately, `Flag_RandomAudit = 'Yes'` when `ABS(CHECKSUM(NEWID())) % 100 < @SamplePct` (default 15, so about 15% of lines).

```text
For Each Line Item:
|
+- Is (Median Absolute Deviation) modified Z-Score >= 3?   -- big $ outlier        +40
+- Has user made >10 orders in 30 days?                    -- busy requester       +25
+- Has supplier had <1 transaction in 30 days?             -- inactive supplier    +10
+- Has user placed >=3 orders in past 24 hours?            -- behavioral burst     +10
+- Was order placed outside 8 AM-6 PM (Sydney)?            -- after-hours          +10
+- Does total amount end in "00" or "50"?                  -- round number bias     +5
+- Same GL item ordered from a different supplier in
|  last 14 days?                                           -- supplier hopping     +10
|
+- [Sum All Points] -> Total Score
+- Total Score >= 60? YES -> RiskBand = "HIGH"   (route to fraud approver)
|                     NO  -> Total Score >= 30? YES -> "MEDIUM" (flagged for review)
|                                               NO  -> "LOW"    (normal approval)
+- Random(0-99) < @SamplePct (e.g. 15%)? YES -> Flag_RandomAudit = "Yes", else "No"
```

The thresholds were meant to be tuned. A threshold of 3 for the MAD score follows the Oracle outlier-detection documentation (https://docs.oracle.com/cd/E57185_01/CBREG/ch06s02s10s01.html). Suggested next additions were a monthly spend limit per user, and the same per supplier.

### What the final code actually does

Reading `sql/06-create-sp_PO_FraudScore_Advanced.sql` against the decision tree:

- **Modified Z-score** is `(Line_Total - Median_LineTotal) / MAD_LineTotal`. The test documents quote the textbook form `0.6745 x (Value - Median) / MAD`, and a debug script notes that GPT recommended the 0.6745 scaling "so that we keep using 3 as threshold", but the procedure never applies it. When MAD is 0 or there is no baseline row, the score is 0, so a GL code + supplier pair whose lines mostly share one value can never trigger rule 1.
- **Quiet supplier** uses a column named `TxnLast30d`, but the subquery counts the supplier's completed lines over the last **24 months** (`DATEADD(MONTH, -24, ...)`), not 30 days.
- **After hours** compares the hour at the moment of scoring (`SYSDATETIMEOFFSET()` converted to `AUS Eastern Standard Time`), not the PR's creation time. `NOT BETWEEN 8 AND 18` treats 18:00 to 18:59 as business hours.
- **Round number** casts `Line_Total` to `INT` first, so cents are ignored.
- **Burst and busy requester** count only `COMPLETED` orders, so a run of new, not-yet-completed PRs does not count towards them.
- **`PO_Date` is `nvarchar(50)`** in `PO_Orders`, so every date-window comparison relies on implicit conversion.
- **`RiskBand`** recomputes the whole sum rather than reusing `RiskScore`; a weight change has to be made in three places.

## How the rule set evolved

The notes do not date each step; the order below is reconstructed from the files.

1. **Original procedure, `dbo.sp_PO_FraudScore`** (`sql/history/h01-...`, scripted 24 Oct 2025). Three rules: classic Z-score `(Line_Total - Avg) / Stdev >= 3` (+40), busy requester (+25), quiet supplier from the baseline's `TxnLast30d < 1` (+10). Same bands (60 / 30), random audit default 5%. The baseline was the view `dbo.v_PO_Risk_Baseline` (mean, standard deviation and 30-day count per GL code + supplier; the query is `sql/history/h02-...`).
2. **Brainstorm of additions.** Replace static thresholds with a logarithmic scale; weight recent transactions more; burst checks; total spend per user or supplier per month; suspicious timing; round-number bias; rapid supplier change; a GL code risk tier (for example Consulting, IT Services); replace the Z-score with a percentile rank, or with a modified Z-score based on the median absolute deviation, because mean and standard deviation are distorted by skew and outliers. Longer-term ideas: graph-based anomaly detection over users, suppliers and transactions (community detection, centrality), and an ML model trained on historical fraud.
3. **`sp_PO_FraudScore_Enhanced`, a 13-rule version.** Only GPT's walkthrough of it survives; its SQL is not in the notes. Rules and weights: amount percentile (`PERCENT_RANK`) at or above 0.95 +35, at or above 0.80 +20; user orders in 30 days over 20 +25, over 10 +15, over 5 +8; recency weight `LOG(orders in 7 days + 1) x 0.1`, times 10; burst of 3 or more orders in 2 hours +20; user monthly spend over 100,000 +30; supplier monthly spend over 500,000 +25; quiet supplier +15; outside 08:00 to 18:00 UTC or weekend +10; round number (`% 100` or `% 50`) +8; more than 5 distinct suppliers for the same GL code in 30 days +12; GL tier by keyword, HIGH (CONSULT, IT, SERVICES, SOFTWARE) +20, MEDIUM (TRAVEL, ENTERTAINMENT, MARKETING) +10. Lines whose GL code or supplier contains `SSA` were excluded from random audit. Bands HIGH 80 or more, MEDIUM 40 or more. It read the old `@NewLines` column names (`Id, GlCode, SupplierCode, CreatedByUserName, Quantity, TotalAmount`). The review raised: weekend detection depends on `SET DATEFIRST`; `PERCENT_RANK` ranks the line against the other incoming lines, not against history; `%` on decimals; business hours checked in UTC; repeated score expressions; correlated subqueries per row.
4. **GPT-drafted scoring scripts** (`sql/history/h03-...`). Seven rules on the classic Z-score plus a GL tier (+15 High for `%CONSULT%`/`%IT%`, +5 Medium for `%MAINT%`/`%SERV%`); `LOG10` spend and `PERCENT_RANK` computed but not scored; burst window 4 hours; sample 5%. A second copy with the burst window at 48 hours, sample 15% and no GL tier was the base for the next step (dropped as a duplicate).
5. **MAD Z-score attempt that did not work** (`sql/history/h04-...`). Swapped the classic Z-score for `(Line_Total - Median) / MAD`. The notes do not say why it failed. At that point the baseline query (`Fraud_Score_PR_Stats`) had no MAD column, and its median was `PERCENTILE_CONT` over `SUM(line_total)` partitioned by GL code only, that is the median of per-supplier spend totals rather than of line totals. The likely cause is the baseline, which step 6 fixed.
6. **Multi-stage baseline view.** Median per GL code + supplier with a windowed `PERCENTILE_CONT(0.5)`, absolute deviation from it, then MAD as the median of those deviations; saved as `dbo.v_TestViewPOStats` (`sql/01-...`). The procedure became `sp_PO_FraudScore_Advanced` with the seven rules and the MAD score, joined to the view, burst window 48 hours.
7. **Performance: precomputed baseline.** The view recomputed medians and MADs on every procedure call. Cursor suggested materialising it. A fuller design (`PO_Baseline_Stats` with lookback, minimum transactions, job log and SQL Agent job) was drafted and set aside, see [alternative-design-po-baseline-stats.md](alternative-design-po-baseline-stats.md). The adopted design is the `PO_Stats_Baseline` table plus a refresh procedure, below. The burst window went from 48 to 24 hours in the same change.

### Rapid supplier change, in plain terms

The rule is a correlated `EXISTS`: for the incoming line `n`, is there any completed order in the last 14 days by the same `Ordered_By`, on the same `GL_Code`, from a supplier other than `n.Supplier`? If yes, `RapidSupplierChange = 1`. Example: a requester orders GL `100.1603.50000.00` from supplier A on 25 October and from supplier B on 28 October; both lines are flagged. A requester who stays with one supplier is not. It is a supplier-switching signal used in spend analysis and procurement-fraud detection. Because it runs once per line, a join or CTE would be faster on large batches.

## Final design: baseline table and refresh procedure

| Object | Script | Purpose |
| ------ | ------ | ------- |
| `dbo.v_TestViewPOStats` | `sql/01-create-view-v_TestViewPOStats.sql` | Live statistics per GL code + supplier over completed orders: `TxnCount, TotalSpend, AvgLineTotal, Median_LineTotal, MAD_LineTotal, StdevLineTotal` |
| `dbo.PO_Stats_Baseline` | `sql/02-create-table-PO_Stats_Baseline.sql` | Precomputed copy of the view plus `LastUpdated` |
| `dbo.usp_Refresh_PO_Stats_Baseline` | `sql/03-create-usp_Refresh_PO_Stats_Baseline.sql` | Reloads the table from the view |
| `dbo.sp_PO_FraudScore_Advanced` | `sql/06-create-sp_PO_FraudScore_Advanced.sql` | The scoring procedure, joined to the table instead of the view |

**Why.** The view ran the expensive median and MAD calculations on every scoring call. The table makes each call an indexed lookup, every check in a period uses the same baseline snapshot, and high-volume scoring does not degrade.

**The view** builds the statistics in stages: `Base` (completed lines), `MedianStage` (windowed median per group), `MedianCalc` (wraps it so the median becomes a real column), `DeviationCalc` (absolute deviation from the median), `MADCalc` (median of the deviations), then a final `GROUP BY gl_code, supplier`.

**The table** has a clustered composite primary key `PK_PO_Stats_Baseline` on `(GL_Code, Supplier)` and a nonclustered index `IX_PO_Stats_Baseline_GL_Supplier` on the same two columns that `INCLUDE`s `AvgLineTotal, StdevLineTotal, Median_LineTotal, MAD_LineTotal`, so lookups by GL code and supplier return the statistics without touching the base rows. Since the clustered key is already `(GL_Code, Supplier)` and holds every column, that nonclustered index duplicates it; it costs writes during a refresh and could have been dropped. The create script only creates the table if it does not exist (a commented-out `DROP TABLE` sits above it).

**The refresh procedure** takes `@FullRefresh BIT = 1`:

- `1` truncates the table and reloads every row from the view, inside a transaction.
- `0` runs a `MERGE`: update matched rows, insert new ones. It has no `WHEN NOT MATCHED BY SOURCE`, so a GL code + supplier pair that disappears from the view stays in the table until the next full refresh.
- Both skip view rows where `gl_code` or `supplier` is `NULL`, so the table can hold fewer rows than the view. A pair is only scored against a baseline if both keys exist.
- It prints start time, rows, duration, returns a summary row (`TotalRows, OldestUpdate, NewestUpdate, UniqueGLCodes, UniqueSuppliers`), and on error rolls back and re-raises. A commented `GRANT EXECUTE ... TO [YourAppRole]` was left for deployment.

**Scheduling was never set up.** The plan was a SQL Server Agent job, "Refresh PO Stats Baseline", daily at 02:00 running `EXEC dbo.usp_Refresh_PO_Stats_Baseline @FullRefresh = 1;`. Recommended cadence:

| Frequency | Use case | Method |
| --------- | -------- | ------ |
| Daily | Production with moderate change | Full refresh off-peak |
| Hourly | High volume, frequent new suppliers or GL codes | Incremental refresh |
| Weekly | Low volume | Full refresh at the weekend |

## Setup

Run in order against the target database (the scripts say `onsitelive-db-dev`; change the `USE` line for another database):

1. `sql/01-create-view-v_TestViewPOStats.sql` creates the statistics view.
2. `sql/02-create-table-PO_Stats_Baseline.sql` creates the table, key and index.
3. `sql/03-create-usp_Refresh_PO_Stats_Baseline.sql` creates the refresh procedure.
4. `sql/04-execute-usp_Refresh_PO_Stats_Baseline.sql` runs a full refresh (the incremental call is commented out in it). If the procedure is not wanted, `sql/05-manual-load-PO_Stats_Baseline.sql` does the same load as a plain script, with the `MERGE` variant commented out.
5. `sql/06-create-sp_PO_FraudScore_Advanced.sql` creates or alters the scoring procedure. The type `dbo.tvp_NewPOLines` must already exist.
6. `sql/07-verify-baseline-setup.sql` checks every object exists, that the procedure references the table rather than the view, the row count, freshness (warns after 24 hours), view-versus-table counts, indexes, and shows sample rows.
7. `sql/11-test-sp_PO_FraudScore_Advanced.sql` scores one hard-coded line. See [testing.md](testing.md).

Monitoring queries:

```sql
SELECT
    COUNT(*) AS TotalRows,
    MIN(LastUpdated) AS OldestUpdate,
    MAX(LastUpdated) AS NewestUpdate,
    COUNT(DISTINCT GL_Code) AS UniqueGLCodes,
    COUNT(DISTINCT Supplier) AS UniqueSuppliers
FROM dbo.PO_Stats_Baseline;

SELECT COUNT(*) AS ViewCount FROM dbo.v_TestViewPOStats;
SELECT COUNT(*) AS TableCount FROM dbo.PO_Stats_Baseline;

SELECT
    MAX(LastUpdated) AS LastRefreshTime,
    DATEDIFF(HOUR, MAX(LastUpdated), GETUTCDATE()) AS HoursSinceRefresh
FROM dbo.PO_Stats_Baseline;
```

Troubleshooting:

- **Table empty or stale.** Run `EXEC dbo.usp_Refresh_PO_Stats_Baseline @FullRefresh = 1;`.
- **No speed-up.** Check the indexes with `sp_helpindex 'dbo.PO_Stats_Baseline'`, check the execution plan uses the table, and run `UPDATE STATISTICS dbo.PO_Stats_Baseline;`.
- **Row counts differ between view and table.** Expected when the view has rows with a `NULL` GL code or supplier; `sql/10-check-null-keys-in-view.sql` counts them.

Rollback: point the procedure's join back at the view (`LEFT JOIN dbo.v_TestViewPOStats AS b`); the table can stay or be dropped. Before and after timings were never measured (the setup notes left them as "X seconds" and "Y seconds").

## Things to remember

- `PO_Stats_Baseline` only holds a row when both GL code and supplier exist; anything else scores with zero baseline values.
- A line with no baseline row gets `Z_GL_Supplier = 0`, so it cannot score the 40-point outlier rule.
- The controlled test is `sql/11-test-sp_PO_FraudScore_Advanced.sql`; its input is the hard-coded `INSERT` near line 90 (the handover document says line 91). Edit it to test the procedure in isolation.
- The baseline view reads `orgotestrepl`; the procedure's behavioural rules read `ORGOUATRepl`.

## Files kept

`sql/` (setup, then tests, in run order):

| File | What it holds |
| ---- | ------------- |
| `01-create-view-v_TestViewPOStats.sql` | Multi-stage CTE view computing median, MAD, mean and standard deviation per GL code + supplier |
| `02-create-table-PO_Stats_Baseline.sql` | Baseline table, clustered key and nonclustered index |
| `03-create-usp_Refresh_PO_Stats_Baseline.sql` | Refresh procedure, full (truncate and reload) or incremental (`MERGE`) |
| `04-execute-usp_Refresh_PO_Stats_Baseline.sql` | Wrapper that runs a full refresh with timing output |
| `05-manual-load-PO_Stats_Baseline.sql` | The refresh logic as a standalone script |
| `06-create-sp_PO_FraudScore_Advanced.sql` | Final scoring procedure (seven rules, MAD score, table join, 24-hour burst window) |
| `07-verify-baseline-setup.sql` | Eight-step setup verification |
| `08-query-view-directly.sql` | Lists the view and its summary totals |
| `09-simple-test-queries.sql` | Quick view and table access checks and a side-by-side sample |
| `10-check-null-keys-in-view.sql` | Counts view rows with a `NULL` GL code or supplier |
| `11-test-sp_PO_FraudScore_Advanced.sql` | Single-line test with prerequisite checks and baseline diagnostics |
| `12-test-sp_PO_FraudScore_Advanced-multi-case.sql` | Five cases: normal, high value, round amount, no baseline, batch of three |
| `history/h01-sp_PO_FraudScore-original-3-rules.sql` | First procedure, three rules on mean and standard deviation |
| `history/h02-risk-baseline-mean-stdev.sql` | Baseline query behind the first procedure |
| `history/h03-scoring-script-with-gl-tier-and-log-scale.sql` | GPT-drafted script with GL risk tier, log scale and percentile |
| `history/h04-scoring-script-mad-z-score-not-working.sql` | The MAD Z-score attempt that did not work |
| `tests/` | Three test suites, described in [testing.md](testing.md) |

Other files: [testing.md](testing.md) (test suites and expected values), [schema-reference.md](schema-reference.md) (source table columns), [alternative-design-po-baseline-stats.md](alternative-design-po-baseline-stats.md) (the design not adopted), `docs/Fraud_Score_Calculation_Document.docx` (handover document with the decision tree and the full procedure) and `docs/FraudScroe Calculation Testing.docx` (earlier draft of the same handover, pointing at the `09_` test script).
