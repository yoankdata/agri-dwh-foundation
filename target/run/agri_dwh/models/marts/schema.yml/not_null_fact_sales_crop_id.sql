
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select crop_id
from "agri_dwh"."mart"."fact_sales"
where crop_id is null



  
  
      
    ) dbt_internal_test