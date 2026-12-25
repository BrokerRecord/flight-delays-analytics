with days as (
    select generate_series(min(flight_date), max(flight_date), interval '1 day')::date as date_day
    from {{ ref('stg_flights') }}
)

select
    date_day,
    extract(year from date_day)::int as year,
    extract(quarter from date_day)::int as quarter,
    extract(month from date_day)::int as month_number,
    (array['Janv.','Févr.','Mars','Avr.','Mai','Juin','Juil.','Août','Sept.','Oct.','Nov.','Déc.'])
        [extract(month from date_day)::int] as month_name,
    extract(isodow from date_day)::int as weekday_number,
    (array['Lundi','Mardi','Mercredi','Jeudi','Vendredi','Samedi','Dimanche'])
        [extract(isodow from date_day)::int] as weekday_name,
    extract(isodow from date_day) >= 6 as is_weekend
from days
