with dates as (
  select distinct sale_date as date
  from {{ ref('stg_sales') }}
)
select
  {{ dbt_utils.generate_surrogate_key(['date']) }} as date_id,
  date,
  extract(day from date)::int as day,
  extract(month from date)::int as month,
  extract(year from date)::int as year,
  extract(week from date)::int as week,
  to_char(date, 'Day')::text as weekday_name
from dates
