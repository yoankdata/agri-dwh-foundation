
  create view "agri_dwh"."stg"."stg_sales__dbt_tmp"
    
    
  as (
    with src as (
  select * from "agri_dwh"."raw"."sales"
)
select
  sale_id::int as sale_id,
  farm_id::text as farm_id,
  crop_id::text as crop_id,
  quantity_tons::numeric(12,2) as quantity_tons,
  sale_price_fcfa_per_kg::int as sale_price_fcfa_per_kg,
  revenue_fcfa::bigint as revenue_fcfa,
  sale_date::date as sale_date
from src
  );