-- Test to flag negative net margins in logistics view
-- This is a "warn" severity test usually, as negative margin is possible but should be monitored.

select
    region,
    net_margin
from "agri_dwh"."mart"."logistics_margin"
where net_margin < 0