-- Gold: Länderdimension
select
    country_id,
    country_code,
    country_name
from {{ ref('stg_reference') }}
