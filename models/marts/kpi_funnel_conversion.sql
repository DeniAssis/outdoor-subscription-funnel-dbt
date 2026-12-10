-- Gold: Funnel-KPIs pro Stufe.
-- Konversion zur Vorstufe und zum Besuch (Overall Funnel Conversion).
with users_per_stage as (
    select
        f.funnel_id,
        d.stage_name,
        count(distinct f.user_id) as users
    from {{ ref('fct_funnel_events') }} as f
    inner join {{ ref('dim_funnel') }} as d on f.funnel_id = d.funnel_id
    group by f.funnel_id, d.stage_name
)

select
    funnel_id,
    stage_name,
    users,
    round(100.0 * users / lag(users) over (order by funnel_id), 1) as conversion_from_previous_pct,
    round(100.0 * users / first_value(users) over (order by funnel_id), 1) as conversion_from_visit_pct,
    users - lead(users) over (order by funnel_id) as dropped_before_next_stage
from users_per_stage
order by funnel_id
