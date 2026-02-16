
  create view "agri_dwh"."mart"."mart_volatility_analysis__dbt_tmp"
    
    
  as (
    

with market as (
    select * from "agri_dwh"."stg"."stg_market_prices"
),
crops as (
    select * from "agri_dwh"."mart"."dim_crop"
),
sales as (
    select * from "agri_dwh"."mart"."fact_sales"
),
weather as (
    select * from "agri_dwh"."stg"."stg_weather"
),
farms as (
    select * from "agri_dwh"."mart"."dim_farm"
),

volatility as (
    select 
        crop_id,
        stddev(market_price_fcfa_per_kg) as price_stddev
    from market
    group by 1
),

correlations as (
    select
        s.crop_id,
        -- Corrélation pluie vs rendement (rendement = qté / surface)
        corr(w.rainfall_mm, s.quantity_tons / f.size_hectares) as weather_yield_corr
    from sales s
    join farms f on s.farm_id = f.farm_id
    join weather w on f.region = w.region and s.sale_date = w.date
    group by 1
)

select
    c.crop_name as crop,
    coalesce(v.price_stddev, 0) as price_stddev,
    coalesce(corr.weather_yield_corr, 0) as weather_yield_corr,
    case 
        when v.price_stddev > 100 then 'High Risk'
        when v.price_stddev > 50 then 'Medium Risk'
        else 'Low Risk'
    end as risk_category
from crops c
left join volatility v on c.crop_id = v.crop_id
left join correlations corr on c.crop_id = corr.crop_id
  );