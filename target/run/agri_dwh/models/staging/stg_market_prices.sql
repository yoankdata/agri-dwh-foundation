
  create view "agri_dwh"."stg"."stg_market_prices__dbt_tmp"
    
    
  as (
    with src as (
  select * from "agri_dwh"."raw"."market_prices"
)
select
  crop_id::text as crop_id,
  date::date as date,
  market_price_fcfa_per_kg::int as market_price_fcfa_per_kg
from src
  );