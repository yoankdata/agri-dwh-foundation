
  create view "agri_dwh"."mart"."mart_kpi_global__dbt_tmp"
    
    
  as (
    

with sales as (
    select * from "agri_dwh"."mart"."fact_sales"
),
farms as (
    select * from "agri_dwh"."mart"."dim_farm"
)

select
    sum(revenue_fcfa) as total_revenue,
    -- Marge brute simulée à 40% (Revenue - 60% coûts)
    round((sum(revenue_fcfa) - sum(revenue_fcfa * 0.6)) / sum(revenue_fcfa) * 100, 2) as gross_margin_pct,
    -- Rendement moyen (somme tonnes / somme hectares)
    round(sum(quantity_tons) / nullif(sum(f.size_hectares), 0), 2) as avg_yield,
    round(avg(sale_price_fcfa_per_kg), 0) as avg_market_price
from sales s
join farms f on s.farm_id = f.farm_id
  );