
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

with child as (
    select farm_id as from_field
    from "agri_dwh"."mart"."fact_sales"
    where farm_id is not null
),

parent as (
    select farm_id as to_field
    from "agri_dwh"."mart"."dim_farm"
)

select
    from_field

from child
left join parent
    on child.from_field = parent.to_field

where parent.to_field is null



  
  
      
    ) dbt_internal_test