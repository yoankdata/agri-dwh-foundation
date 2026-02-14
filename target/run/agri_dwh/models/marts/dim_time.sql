
  
    

  create  table "agri_dwh"."mart"."dim_time__dbt_tmp"
  
  
    as
  
  (
    with dates as (
  select distinct sale_date as date
  from "agri_dwh"."stg"."stg_sales"
)
select
  md5(cast(coalesce(cast(date as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as date_id,
  date,
  extract(day from date)::int as day,
  extract(month from date)::int as month,
  extract(year from date)::int as year,
  extract(week from date)::int as week,
  to_char(date, 'Day')::text as weekday_name
from dates
  );
  