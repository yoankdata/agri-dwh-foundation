
      
        
        
        delete from "agri_dwh"."mart"."fact_sales" as DBT_INTERNAL_DEST
        where (sale_id) in (
            select distinct sale_id
            from "fact_sales__dbt_tmp100951915386" as DBT_INTERNAL_SOURCE
        );

    

    insert into "agri_dwh"."mart"."fact_sales" ("sale_id", "farm_id", "crop_id", "date_id", "sale_date", "quantity_tons", "sale_price_fcfa_per_kg", "revenue_fcfa")
    (
        select "sale_id", "farm_id", "crop_id", "date_id", "sale_date", "quantity_tons", "sale_price_fcfa_per_kg", "revenue_fcfa"
        from "fact_sales__dbt_tmp100951915386"
    )
  