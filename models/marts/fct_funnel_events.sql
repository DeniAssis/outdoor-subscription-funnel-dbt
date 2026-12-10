{{
    config(
        materialized='incremental',
        unique_key='event_id',
        on_schema_change='fail'
    )
}}

-- Gold: Faktentabelle (1 Zeile pro Funnel-Event).
-- Inkrementell: Bei jedem Lauf werden nur Events geladen, die neuer sind als der letzte Stand.
select
    event_id,
    user_id,
    funnel_id,
    plan_id,
    platform_id,
    event_date,
    event_timestamp
from {{ ref('stg_events') }}

{% if is_incremental() %}
    where event_timestamp > (select max(t.event_timestamp) from {{ this }} as t)
{% endif %}
