-- Eigener Test: Die Funnel-Stufen eines Nutzers müssen zeitlich in der richtigen Reihenfolge liegen.
-- Der Test schlägt fehl, sobald diese Abfrage Zeilen zurückgibt.
with first_event as (
    select
        user_id,
        funnel_id,
        min(event_timestamp) as first_ts
    from {{ ref('fct_funnel_events') }}
    group by user_id, funnel_id
)

select
    cur.user_id,
    cur.funnel_id,
    prev.funnel_id as previous_funnel_id
from first_event as cur
inner join first_event as prev
    on
        cur.user_id = prev.user_id
        and prev.funnel_id = cur.funnel_id - 1
where cur.first_ts < prev.first_ts
