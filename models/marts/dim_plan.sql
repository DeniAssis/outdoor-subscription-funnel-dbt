-- Gold: Plan-Dimension (Free, Pro, Pro+)
select
    cast(plan_id as integer) as plan_id,
    plan_name,
    cast(price_eur as decimal(8, 2)) as price_eur
from {{ ref('raw_plans') }}
