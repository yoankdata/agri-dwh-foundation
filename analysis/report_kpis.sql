-- KPI 1: Top 10 régions par revenu
select f.region, sum(s.revenue_fcfa) as revenue_fcfa
from {{ ref('fact_sales') }} s
join {{ ref('dim_farm') }} f using (farm_id)
group by 1
order by 2 desc
limit 10;

-- KPI 2: Top 10 cultures par revenu
select c.crop_name, sum(s.revenue_fcfa) as revenue_fcfa
from {{ ref('fact_sales') }} s
join {{ ref('dim_crop') }} c using (crop_id)
group by 1
order by 2 desc
limit 10;

-- KPI 3: Revenu mensuel (saisonnalité)
select t.year, t.month, sum(s.revenue_fcfa) as revenue_fcfa
from {{ ref('fact_sales') }} s
join {{ ref('dim_time') }} t using (date_id)
group by 1,2
order by 1,2;

-- KPI 4: Prix moyen vs prix marché (proxy marge)
-- (écart entre prix vente et prix marché, pondéré par quantité)
select
  c.crop_name,
  round(sum((s.sale_price_fcfa_per_kg - mp.market_price_fcfa_per_kg) * (s.quantity_tons * 1000)) / nullif(sum(s.quantity_tons*1000),0)) as avg_delta_fcfa_per_kg
from {{ ref('fact_sales') }} s
join {{ ref('dim_crop') }} c using (crop_id)
join {{ ref('stg_market_prices') }} mp
  on mp.crop_id = s.crop_id and mp.date = s.sale_date
group by 1
order by 2 desc
limit 10;
