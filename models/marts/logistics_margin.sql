{{ config(materialized='view') }}

with sales as (
    select * from {{ ref('fact_sales') }}
),
farms as (
    select * from {{ ref('dim_farm') }}
)

select
    f.region,
    -- Coût logistique estimé variable selon la région
    sum(
        case 
            when f.region = 'Nord' then s.revenue_fcfa * 0.20
            when f.region = 'Ouest' then s.revenue_fcfa * 0.15
            else s.revenue_fcfa * 0.10
        end
    ) as logistic_cost,
    
    -- Marge Nette = Rev - Coût Prod (60%) - Coût Logistique
    sum(
        s.revenue_fcfa 
        - (s.revenue_fcfa * 0.60) 
        - (
            case 
                when f.region = 'Nord' then s.revenue_fcfa * 0.20
                when f.region = 'Ouest' then s.revenue_fcfa * 0.15
                else s.revenue_fcfa * 0.10
            end
        )
    ) as net_margin
from sales s
join farms f on s.farm_id = f.farm_id
group by 1
order by net_margin desc
