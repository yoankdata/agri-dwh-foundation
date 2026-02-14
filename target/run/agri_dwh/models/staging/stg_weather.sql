
  create view "agri_dwh"."stg"."stg_weather__dbt_tmp"
    
    
  as (
    with src as (
  select * from "agri_dwh"."raw"."weather"
)
select
  date::date as date,
  region::text as region,
  rainfall_mm::numeric(10,1) as rainfall_mm,
  temperature_avg::numeric(10,1) as temperature_avg
from src
  );