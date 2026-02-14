# Agricultural Data Warehouse (Postgres + dbt)

## Problem
Agricultural data (sales, weather, market prices) is often dispersed, inconsistent, and prone to silent failures, making reliability analysis difficult.

## Solution
Reliable **Data Warehouse** built with **PostgreSQL** and **dbt**, following a structured Medallion architecture (Raw → Staging → Marts).

## Architecture
- **Star Schema**: Optimized for analysis with `fact_sales` centered around `dim_time`, `dim_farm`, and `dim_crop`.
- **Incremental Loading**: `fact_sales` uses an idempotent `delete+insert` strategy to handle updates efficiently.

## Data Quality
- **Tests**: `not_null`, `unique`, `relationships` (referential integrity).
- **Cleaning**:
  - Filter out invalid data (e.g., null `farm_id`).
  - **Deduplication**: Robust logic to keep only the latest valid record per sale.

## How to run
```bash
docker compose up -d
dbt seed --full-refresh
dbt run --full-refresh
dbt test --select marts
```

## Sample KPI: Top Regions by Revenue
```sql
select f.region, sum(s.revenue_fcfa) as revenue_fcfa
from mart.fact_sales s
join mart.dim_farm f using (farm_id)
group by 1
order by 2 desc
limit 10;
```
