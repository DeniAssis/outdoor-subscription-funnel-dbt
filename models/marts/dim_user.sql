-- Gold: Nutzerdimension (1 Zeile pro Nutzer)
select
    user_id,
    user_name,
    country_id,
    platform_id as registration_platform_id
from {{ ref('stg_users') }}
