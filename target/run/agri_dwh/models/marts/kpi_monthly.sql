
  create view "agri_dwh"."mart"."kpi_monthly__dbt_tmp"
    
    
  as (
    

with sales as (
    select * from "agri_dwh"."mart"."fact_sales"
),
farms as (
    select * from "agri_dwh"."mart"."dim_farm"
)

select
    date_trunc('month', sale_date)::date as month,
    sum(revenue_fcfa) as total_revenue,
    -- Marge brute simulée à 40%
    round((sum(revenue_fcfa) - sum(revenue_fcfa * 0.6)) / sum(revenue_fcfa) * 100, 2) as gross_margin_pct,
    -- Rendement global
    round(sum(quantity_tons) / nullif(sum(f.size_hectares), 0), 2) as avg_yield,
    -- Prix moyen
    round(avg(sale_price_fcfa_per_kg), 0) as avg_market_price
from sales s
join farms f on s.farm_id = f.farm_id
group by 1
order by 1
  );