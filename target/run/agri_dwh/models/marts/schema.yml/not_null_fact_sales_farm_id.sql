
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select farm_id
from "agri_dwh"."mart"."fact_sales"
where farm_id is null



  
  
      
    ) dbt_internal_test