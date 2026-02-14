
  
    

  create  table "agri_dwh"."mart"."dim_crop__dbt_tmp"
  
  
    as
  
  (
    select
  crop_id,
  crop_name
from "agri_dwh"."raw"."crops"
  );
  