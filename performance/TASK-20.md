# Task 20 — Developer A vs. Developer B

## 1. Same result?
Rows returned by A: 419597   Rows returned by B: 419597   How I proved they are identical: Ran both queries and confirmed identical row count (419,597 rows), matching columns and values, and verified with `EXCEPT` in both directions returning 0 rows.

## 2. Actual execution plans
![Developer A plan](screenshots/01-dev-a-actual-plan.png)
![Developer B plan](screenshots/02-dev-b-actual-plan.png)

## 3. Operators                (every operator: what it does, why SQL Server chose it)
- **Logical vs. Physical Operators:**
  - **Logical operators** describe the relational algebra operation required (`Scan`, `Aggregate`, `Inner Join`, `Sort`, `SELECT`).
  - **Physical operators** describe the concrete execution algorithm SQL Server runs (`Index Scan`, `Hash Match (Aggregate)`, `Bitmap (Bitmap Create)`, `Hash Match (Inner Join)`, `Sort`, `Parallelism (Repartition Streams / Gather Streams)`).
- **Developer A operators:**
  - `Index Scan (NonClustered)` on `[Enrollments].[IX_Enrollment...]` and `[StudentProfiles].[UQ_Studen...]`: Reads the nonclustered indexes to retrieve required columns (`StudentId` on `Enrollments`, and `Id` / `StudentNumber` on `StudentProfiles`) when a scan is estimated cheaper than seeking/looking up rows across the volume.
  - `Parallelism (Repartition Streams)` & `Parallelism (Gather Streams)`: Distributes rows across parallel worker threads for heavy processing and gathers results back into a single stream before final output.
  - `Hash Match (Aggregate)`: Builds a hash table in memory to group/deduplicate `StudentId` values from enrollments; chosen because no pre-sorted input stream is available for a `Stream Aggregate` on this dataset size.
  - `Bitmap (Bitmap Create)`: Creates a bitmap filter to help reduce rows flowing into the join side.
  - `Hash Match (Inner Join)`: Joins the deduplicated enrollment student keys with `identity.StudentProfiles` using hashing because inputs are large/unordered and no pre-sorted merge index is used.
  - `Sort`: Sorts the final 419,597 rows by `StudentNumber, Id` to satisfy the `ORDER BY` clause since hash join output is not ordered that way.
- **Developer B operators:**
  - SQL Server produced the same physical operator pipeline (`Index Scan` on `[Enrollments].[IX_Enrollment...]` and `[StudentProfiles].[UQ_Studen...]`, `Parallelism (Repartition Streams)`, `Hash Match (Aggregate)`, `Bitmap (Bitmap Create)`, `Hash Match (Inner Join)`, `Sort`, `Parallelism (Gather Streams)`) to deduplicate enrollment `StudentId`s early, join with `StudentProfiles`, and sort the final 419,597 rows by `StudentNumber, Id`.

## 4. Duplicate enrollments (where each plan removes them)
- A student with multiple rows in `delivery.Enrollments` can appear repeatedly when scanning enrollment records.
- In both plans, duplicate enrollment rows for the same student are eliminated before final output at the **`Hash Match (Aggregate)`** stage on the `Enrollments` branch (aggregating 2,038,870 scanned rows down to 419,597 distinct `StudentId`s) prior to the `Hash Match (Inner Join)` with `identity.StudentProfiles` and final `Sort`.

## 5. Seek / Scan / Sort / Aggregate (which ones, on which table)
- **Index Seek:** None shown in the actual execution plans.
- **Index Scan:** Nonclustered `Index Scan` on `delivery.Enrollments` (`[IX_Enrollment...]`) and nonclustered `Index Scan` on `identity.StudentProfiles` (`[UQ_Studen...]`).
- **Table Scan:** None shown in the actual execution plans.
- **Aggregate:** `Hash Match (Aggregate)` on the `delivery.Enrollments` branch.
- **Sort:** `Sort` on the combined/joined result set (419,597 rows) ordered by `StudentNumber, Id`.

## 6. STATISTICS IO and TIME
![Developer A statistics](screenshots/03-dev-a-statistics-io-time.png)
![Developer B statistics](screenshots/04-dev-b-statistics-io-time.png)

- **STATISTICS IO:** Both queries returned 419,597 rows with `Enrollments` at 10,520 logical reads (scan count 9, 0 physical reads), `StudentProfiles` at 2,343 logical reads (scan count 9, 0 physical reads), `Worktable` at 0 logical reads (1,260 / 1,263 read-ahead reads, 0 physical reads), and `Workfile` at 384 logical reads (scan count 16, 16 physical reads).
- **STATISTICS TIME:** In the `STATISTICS IO` + `STATISTICS TIME` runs, the second run recorded CPU time = 4640 ms and elapsed time = 5054 ms compared to CPU time = 5171 ms and elapsed time = 6314 ms in the first run.

## 7. Five runs after warm-up
![Five runs results](screenshots/05-five-runs-results.png)

| Run | Order | A elapsed (ms) | B elapsed (ms) |
|-----|-------|----------------|----------------|
| 1   | A -> B | 4647 | 4438 |
| 2   | B -> A | 4108 | 4929 |
| 3   | A -> B | 4785 | 4402 |
| 4   | B -> A | 5353 | 4968 |
| 5   | A -> B | 5315 | 4313 |
| Avg |        | 4861.6 | 4610.0 |

## 8. Comparison
| Metric | Developer A | Developer B |
|--------|-------------|-------------|
| Returned rows | 419597 | 419597 |
| Logical reads | Enrollments: 10520, StudentProfiles: 2343, Worktable: 0, Workfile: 384 | Enrollments: 10520, StudentProfiles: 2343, Worktable: 0, Workfile: 384 |
| Physical reads | 0 on tables/Worktable; 16 on Workfile | 0 on tables/Worktable; 16 on Workfile |
| Average CPU time (ms) | 3979.4 (5-run batch) / 5171 (IO+TIME run) | 4031.6 (5-run batch) / 4640 (IO+TIME run) |
| Average elapsed time (ms) | 4861.6 (5-run batch) / 6314 (IO+TIME run) | 4610.0 (5-run batch) / 5054 (IO+TIME run) |
| Main logical operators | Aggregate, Inner Join, Sort, Scan | Aggregate, Inner Join, Sort, Scan |
| Main physical operators | Hash Match (Aggregate), Hash Match (Inner Join), Sort, Index Scan, Parallelism | Hash Match (Aggregate), Hash Match (Inner Join), Sort, Index Scan, Parallelism |
| Estimated subtree cost | `<fill from SSMS plan tooltip>` | `<fill from SSMS plan tooltip>` |
| Final conclusion | Slightly higher average elapsed time (4861.6 ms) | Lower average elapsed time (4610.0 ms) |

## 9. Conclusion
Which one is faster, why, and could it flip if the data grows or the indexes change?
- **Faster query:** Based on actual measured elapsed time across the five alternating runs after warm-up, **Developer B** is faster on average (**4610.0 ms** average elapsed time vs. **4861.6 ms** for Developer A, and **5054 ms** vs. **6314 ms** in the `STATISTICS IO/TIME` measurement).
- **Why:** SQL Server generated virtually the same execution plan structure and identical logical reads (`10520` on `Enrollments` and `2343` on `StudentProfiles`) for both queries, including `Hash Match (Aggregate)`, `Hash Match (Inner Join)`, and `Sort` with `Workfile` activity. Because both execute similar hash aggregation, join, and sorting work on the same data volume, actual elapsed time differences reflect runtime scheduling, parallelism overhead, and memory/tempdb contention across runs.
- **Could it flip if data grows or indexes change?** Yes. If row counts grow substantially, enrollment distribution per student or student selectivity changes, or indexes are added/modified (such as indexes on `Enrollments(StudentId)` or covering/ordered indexes supporting `StudentNumber, Id`), the optimizer may switch to different join/access/aggregation strategies (such as `Index Seek`, `Merge Join`, `Nested Loops`, or `Stream Aggregate`) and reduce or eliminate sorting/spills, which can reverse which query is faster. Always re-measure with actual plans and `STATISTICS IO/TIME` after data growth or index changes.