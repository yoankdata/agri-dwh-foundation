select
  crop_id,
  crop_name
from {{ ref('crops') }}
