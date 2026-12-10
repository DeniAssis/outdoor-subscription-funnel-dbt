-- Gold: Zeit von der Registrierung bis zur ersten Tour (Median) nach Plattform.
with reg as (
    select
        user_id,
        min(event_timestamp) as registered_at
    from {{ ref('fct_funnel_events') }}
    where funnel_id = 2
    group by user_id
),

act as (
    select
        user_id,
        min(event_timestamp) as activated_at
    from {{ ref('fct_funnel_events') }}
    where funnel_id = 3
    group by user_id
)

select
    p.platform_name,
    count(*) as activated_users,
    median(date_diff('day', reg.registered_at, act.activated_at)) as median_days_to_activation
from reg
inner join act on reg.user_id = act.user_id
inner join {{ ref('dim_user') }} as u on reg.user_id = u.user_id
inner join {{ ref('dim_platform') }} as p on u.registration_platform_id = p.platform_id
group by p.platform_name
order by p.platform_name
