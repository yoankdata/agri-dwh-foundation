
    
    

select
    date_id as unique_field,
    count(*) as n_records

from "agri_dwh"."mart"."dim_time"
where date_id is not null
group by date_id
having count(*) > 1


