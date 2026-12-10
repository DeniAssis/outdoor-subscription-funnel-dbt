-- Gold: Funnel-Stufen in fester Reihenfolge
select
    cast(funnel_id as integer) as funnel_id,
    stage_name,
    description
from {{ ref('raw_funnel_stages') }}
