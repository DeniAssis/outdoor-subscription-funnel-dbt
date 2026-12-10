-- Gold: Plattform-Dimension (iOS, Android, Web)
select
    cast(platform_id as integer) as platform_id,
    platform_name
from {{ ref('raw_platforms') }}
