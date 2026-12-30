# SQL Server Execution Plan Simulator

Mike Fuller · SQL Server Insider

At noon on January 5, two queries ask for orders more than three days old. One returns 93,000 orders. The other returns 93,720. Before I tune the query, I want to know who ordered the other 720.

[Open the simulator](https://sqlinsider.com/sql-server-execution-plan-simulator/) · [Run the three SQL labs](https://sqlinsider.com/labs/sargability-labs/) · [Read the story](https://sqlinsider.com/2025/06/23/turbocharge-sql-the-art-of-keeping-queries-sargable/)

## Run it locally

1. Download the repository ZIP and extract it. Open **simulator.html** in a current browser. The plan viewer runs offline and uses synthetic data.
2. To run the queries yourself, open [01-sargability.sql](01-sargability.sql) in a fresh SSMS window on a SQL Server test instance. I used SQL Server 2025. The setup uses temporary tables, so stay in the same session.
3. Enable Include Actual Execution Plan (Ctrl+M). Run the setup, then the exercises in order. Compare the Execution Plan and Messages tabs. Run the cleanup at the end.

## What to check

| Exercise | Inspect | Expected output |
| --- | --- | --- |
| [Single date](https://sqlinsider.com/sql-server-execution-plan-simulator/?lesson=single-date#spcase) | Compare a date function with a half-open range. | 1,000 orders on each side |
| [Join customers](https://sqlinsider.com/sql-server-execution-plan-simulator/?lesson=join-customers#spcase) | Trace Orders and Customers into the join. | 1,000 joined rows |
| [Join and group](https://sqlinsider.com/sql-server-execution-plan-simulator/?lesson=join-group#spcase) | Follow the join into the aggregate and SELECT. | Four regions with 250 orders each |

## Match the index to the plan

The download starts with the covering index used for all three exercises. In the simulator, pick **Single date** to compare the five saved layouts. The simulator uses Orders and Customers as aliases for the two temporary tables in the lab.

| Layout | Index definition in the capture | A / B access |
| --- | --- | --- |
| Covering | IX_SI_Date on order_date includes CustomerID. OrderID is the clustered key. | Index Scan / Index Seek |
| Heap only | No index | Table Scan / Table Scan |
| Clustered key | CX_SI_Date on order_date | Clustered Index Scan / Clustered Index Seek |
| Noncovering heap | IX_SI_Date_Heap on order_date and OrderID includes CustomerID. Total is absent. | Table Scan / Table Scan |
| Noncovering clustered | IX_SI_Date on order_date includes CustomerID. Total is absent. | Clustered Index Scan / Clustered Index Scan |

Both noncovering examples request Total. SQL Server chose a scan over 1,000 lookups in these captures. Change the selectivity or the row width and the optimizer can make a different choice.

## Where the numbers come from

I used a fixed clock and 100,000 orders. For the opening example, counting midnight crossings stops at midnight on January 2. Subtracting 72 hours stops at noon. That leaves 720 one-minute orders between the cutoffs. Pick the midnight cutoff in B to compare the same result.

Use **Expand full plan** and select a node to see its properties. The saved captures use SQL Server 2025 build 17.0.5075.4. Compatibility and cardinality estimator settings appear with the plan. The captures include elapsed time, CPU and I/O where reported. A zero can reflect timer precision. A dash means no counter was reported. Your server may choose a different plan.

The browser matches supported presets to saved results. Simulated edits use a teaching model. The walkthrough models 100 entries per page. Use SSMS to measure actual reads and duration on your own instance. No database credentials or server connection are required for the browser.
