# RetailMart – Task 3: Business Analytics

This folder contains the Oracle SQL analytics queries and query performance investigation for Task 3.

## Files

- `business_analytics.sql` – ten business analytics queries.
- `query_performance.sql` – execution-plan generation, estimated-cost comparison, statistics refresh, and plan inspection.
- `query_performance_report.md` – recorded Q7 plan/cost comparison and its limitations.

## Prerequisites

- Tasks 1 and 2 completed.
- Run using the `RETAILMART` schema.
- `FACT_SALES`, `DIM_DATE`, `DIM_STORE`, `DIM_CUSTOMER`, and `DIM_PRODUCT` populated.
- Oracle SQL Developer or another Oracle SQL client.

## How to run

1. Connect to the `RETAILMART` schema.
2. Open `business_analytics.sql` and execute with **F5 (Run Script)**.
3. Open `query_performance.sql` and execute with **F5** to generate plans and compare estimated costs.
4. Review `query_performance_report.md` for the recorded investigation.

The performance script gathers optimizer statistics. This changes optimizer metadata, not the underlying sales data.

## Notes

- All ten analytics queries are written in Oracle SQL.
- `EXPLAIN PLAN` cost is an estimate, not actual elapsed time.
- Results and optimizer costs can vary with Oracle version, table statistics, data, and environment.
- Do not commit database passwords, connection secrets, or local machine paths.
