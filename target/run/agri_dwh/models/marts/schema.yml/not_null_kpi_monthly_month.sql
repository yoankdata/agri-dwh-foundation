
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select month
from "agri_dwh"."mart"."kpi_monthly"
where month is null



  
  
      
    ) dbt_internal_test