-- Silver: Nutzer bereinigen und Spalten vereinheitlichen
select
    cast(user_id as integer) as user_id,
    trim(user_name) as user_name,
    cast(country_id as integer) as country_id,
    cast(platform_id as integer) as platform_id
from {{ ref('raw_users') }}
