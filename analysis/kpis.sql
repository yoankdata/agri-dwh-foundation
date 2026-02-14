-- 1) Revenue par région (top 10)
select f.region, sum(s.revenue_fcfa) as revenue_fcfa
from {{ ref('fact_sales') }} s
join {{ ref('dim_farm') }} f using (farm_id)
group by 1
order by 2 desc
limit 10;

-- 2) Top cultures par revenu
select c.crop_name, sum(s.revenue_fcfa) as revenue_fcfa
from {{ ref('fact_sales') }} s
join {{ ref('dim_crop') }} c using (crop_id)
group by 1
order by 2 desc
limit 10;

-- 3) Saison (mois) : revenu mensuel
select t.year, t.month, sum(s.revenue_fcfa) as revenue_fcfa
from {{ ref('fact_sales') }} s
join {{ ref('dim_time') }} t using (date_id)
group by 1,2
order by 1,2;
