# High-Throughput SQL Server Query Optimization & Concurrency Lab

An advanced database performance engineering portfolio demonstrating optimization strategies for multi-million row datasets. This repository contains targeted laboratory modules focusing on eliminating computational scan patterns, fixing high-cost relational lookups, and resolving transaction-blocking deadlocks under high-concurrency workloads.

## 🛠️ Technology Stack & Environment
* **Database Engine:** Microsoft SQL Server (v16.0 / Modern T-SQL Architecture)
* **Dataset Target:** StackOverflow Core Relational Schema Modifications
* **Automation Automation Tier:** Windows PowerShell (RegEx-driven I/O and Execution Time Metrics Parser)
* **Telemetry Diagnostics:** SQL Server Execution Plans, Dynamic Management Views (`sys.dm_tran_locks`, `sys.dm_exec_requests`)

---

## 💾 Data Source Acknowledgments
The relational test framework utilized in this laboratory is built upon the open-source `StackOverflowMini` database distribution curated and provided by **Brent Ozar Unlimited** (https://www.brentozar.com/). This minimized variation of the real-world StackOverflow schema provides an exceptional, high-fidelity environment for testing indexing strategy, structural optimization, and engine-level transactional isolation patterns.

---

## 📁 Repository Structural Architecture
📂 StackOverflow-QueryTuner/
├── 📂 benchmarks/
│   ├── benchmark_results.csv   # Unified optimization performance baseline log
│   └── parse_metrics.ps1       # Clipboard-parsing metric automation script
└── 📂 scripts/
├── 📂 02_sargability/
│   ├── 01_non_sargable.sql  # Anti-pattern utilizing raw deterministic functions
│   └── 02_sargable_fix.sql  # Optimized boundary queries exploiting B-Tree seeking
├── 📂 03_indexing_lab/
│   ├── 01_missing_indexes.sql # Target triggering heavy Key Lookup constraints
│   └── 02_covering_indexes.sql# Index payload inclusion (INCLUDE clause payload)
└── 📂 04_concurrency/
├── 01_blocking_writer.sql # Explicit uncommitted Exclusive (X) Transaction
├── 02_blocked_reader.sql  # Blocked Shared (S) Transaction baseline request
├── 03_diagnose_locks.sql  # Live DMV inspection script querying locks
└── 04_isolation_fixes.sql # Read Committed Snapshot Isolation (RCSI) deployment


---

## 📈 Hard Benchmark Performance Audit
All raw telemetry figures were parsed directly out of the SQL Server storage engine memory spaces via automated RegEx capture hooks:

| Lab Module | Query Architecture | Status | Scan Count | Logical Reads | CPU Time | Execution Operator | Concurrency Impact |
| :--- | :--- | :--- | :---: | :---: | :---: | :--- | :--- |
| **02_SARGability** | Date Lookup (`YEAR()` Function) | Baseline | 1 | 1,700 | 328 ms | Clustered Index Scan | Heavy Compute Bound |
| **02_SARGability** | Date Lookup (Ranged Predicate) | Optimized | 1 | 418 | 63 ms | Index Seek (Covering) | 75% I/O Memory Savings |
| **03_Indexing** | Score Dashboard (Narrow Index) | Baseline | 1 | 20,784 | 16 ms | Key Lookup (Clustered) | 20k+ Pointer Roundtrips |
| **03_Indexing** | Score Dashboard (Covering Index)| Optimized | 1 | 156 | 16 ms | Index Seek (Covering) | 99.2% I/O Reduction |
| **04_Concurrency**| Read Profile (Pessimistic Default)| Baseline | N/A | N/A | N/A | `LCK_M_S` Contention Wait | Reader Blocked Indefinitely |
| **04_Concurrency**| Read Profile (Optimized RCSI) | Optimized | 1 | Active | 0 ms | Version Store Isolation | Zero Blocking Contention |

---

## 🔬 Core Laboratory Case Studies

### Module 02: Overcoming Non-SARGable Function Overhead
* **The Problem:** Executing scalar operations such as `YEAR(CreationDate) = 2009` forces the query processor to evaluate every row in the storage engine, generating a highly inefficient **Clustered Index Scan**.
* **The Engineering Fix:** Rewrote the query to utilize clean boundary constraints (`>= '2009-01-01' AND < '2010-01-01'`). This matches **Search Argumentable (SARGable)** guidelines, shifting the engine into an instantaneous **Index Seek** that dropped CPU resource requirements by **80%**.

### Module 03: Eliminating the Key Lookup Bottleneck
* **The Problem:** Indexing strictly on the search constraint (`Score`) left additional columns (`Title`, `ViewCount`) missing from the leaf nodes. SQL Server was forced to execute a nested loop back to the primary table storage space **20,784 times** to acquire the payload.
* **The Engineering Fix:** Engineered a non-clustered index containing payload extensions via the `INCLUDE` clause:
  ```sql
  CREATE NONCLUSTERED INDEX IX_Posts_Score_Covering
  ON dbo.Posts (Score) INCLUDE (Title, ViewCount);
This converted the structural lookup pattern into a direct, single-pass covering seek, slashing logical page reads from 20,784 down to just 156.

Module 04: Engineering Around Lock Contention via RCSI
The Problem: Under default pessimistic concurrency models, an open uncommitted write transaction asserts an Exclusive (X) Lock, freezing any inbound analytical readers asserting Shared (S) Locks (LCK_M_S wait state).

The Engineering Fix: Re-architected transactional behavior database-wide by activating row versioning via Read Committed Snapshot Isolation (RCSI):

SQL
ALTER DATABASE StackOverflowMini SET READ_COMMITTED_SNAPSHOT ON WITH ROLLBACK IMMEDIATE;
Inbound concurrent readers are gracefully steered to historical snapshot variations inside tempdb. Writers never block readers, ensuring transactional correctness while maintaining real-time reads without dirty-read hazards.

⚡ Performance Automation Execution
The repository provides an asynchronous parsing tool to streamline query validation metrics. To extract performance numbers straight from the system clipboard, change directories into the project root space and run the automation module:

PowerShell
Set-ExecutionPolicy RemoteSigned -Scope Process
.\benchmarks\parse_metrics.ps1
