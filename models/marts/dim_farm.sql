select
  farm_id,
  region,
  size_hectares::numeric(10,1) as size_hectares
from {{ ref('farms') }}
