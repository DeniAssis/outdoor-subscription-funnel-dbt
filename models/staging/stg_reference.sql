-- Silver: Referenzdaten (Länder) bereinigt.
-- Plattformen, Pläne und Funnel-Stufen werden in den Dimensionen direkt aus den Seeds gebaut.
select
    cast(country_id as integer) as country_id,
    upper(trim(country_code)) as country_code,
    trim(country_name) as country_name
from {{ ref('raw_countries') }}
