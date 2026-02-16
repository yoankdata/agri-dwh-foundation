
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select region
from "agri_dwh"."mart"."logistics_margin"
where region is null



  
  
      
    ) dbt_internal_test