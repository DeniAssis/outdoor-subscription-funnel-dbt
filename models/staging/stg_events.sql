-- Silver: Events typisieren, Datum ableiten
select
    cast(event_id as integer) as event_id,
    cast(user_id as integer) as user_id,
    cast(funnel_id as integer) as funnel_id,
    cast(plan_id as integer) as plan_id,
    cast(platform_id as integer) as platform_id,
    cast(event_timestamp as timestamp) as event_timestamp,
    cast(event_timestamp as date) as event_date
from {{ ref('raw_events') }}
