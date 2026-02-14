

with s as (
  select *
  from "agri_dwh"."stg"."stg_sales"
  where farm_id is not null

  
    and sale_date >= (select coalesce(max(sale_date), '1900-01-01') from "agri_dwh"."mart"."fact_sales")
  
),

dedup as (
  select
    *,
    row_number() over (
      partition by sale_id
      order by sale_date desc, revenue_fcfa desc
    ) as rn
  from s
),

t as (
  select * from "agri_dwh"."mart"."dim_time"
)

select
  d.sale_id,
  d.farm_id,
  d.crop_id,
  t.date_id,
  d.sale_date,
  d.quantity_tons,
  d.sale_price_fcfa_per_kg,
  d.revenue_fcfa
from dedup d
join t
  on d.sale_date = t.date
where d.rn = 1