
    
    

with child as (
    select date_id as from_field
    from "agri_dwh"."mart"."fact_sales"
    where date_id is not null
),

parent as (
    select date_id as to_field
    from "agri_dwh"."mart"."dim_time"
)

select
    from_field

from child
left join parent
    on child.from_field = parent.to_field

where parent.to_field is null


