
  create view "agri_dwh"."mart"."mart_data_quality_metrics__dbt_tmp"
    
    
  as (
    

with metrics as (
    select
        'fact_sales' as table_name,
        count(*) as row_count,
        (sum(case when sale_id is null then 1 else 0 end)::float / count(*)) * 100 as null_pct,
        max(sale_date) as last_updated
    from "agri_dwh"."mart"."fact_sales"
    
    union all
    
    select
        'stg_market_prices',
        count(*),
        (sum(case when market_price_fcfa_per_kg is null then 1 else 0 end)::float / count(*)) * 100,
        max(date)
    from "agri_dwh"."stg"."stg_market_prices"

    union all

    select
        'stg_weather',
        count(*),
        (sum(case when temperature_avg is null then 1 else 0 end)::float / count(*)) * 100,
        max(date)
    from "agri_dwh"."stg"."stg_weather"
)

select * from metrics
  );