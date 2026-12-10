-- Gold: Datumsdimension mit Jahreszeit (wichtig, da Outdoor-Nutzung stark saisonal ist).
-- Hinweis: generate_series ist DuckDB-Syntax; bei Fabric/T-SQL durch eine Datumstabelle ersetzen.
with days as (
    select cast(d as date) as date_day
    from generate_series(date '2024-01-01', date '2026-12-31', interval 1 day) as t (d)
)

select
    date_day,
    year(date_day) as year,
    month(date_day) as month,
    strftime(date_day, '%Y-%m') as year_month,
    quarter(date_day) as quarter,
    case
        when month(date_day) in (12, 1, 2) then 'Winter'
        when month(date_day) in (3, 4, 5) then 'Frühling'
        when month(date_day) in (6, 7, 8) then 'Sommer'
        else 'Herbst'
    end as season
from days
