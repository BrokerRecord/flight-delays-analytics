{{ config(materialized='table') }}

-- Types et noms propres. Les heures "HHMM" deviennent des minutes depuis minuit.
select
    row_id as flight_id,
    make_date(year::int, month::int, day::int) as flight_date,
    airline as airline_code,
    flight_number,
    origin_airport as origin_raw,
    destination_airport as destination_raw,
    (scheduled_departure::int / 100 % 24) * 60 + scheduled_departure::int % 100 as scheduled_departure_min,
    departure_delay::numeric::int as departure_delay_min,
    arrival_delay::numeric::int as arrival_delay_min,
    distance::numeric::int as distance_miles,
    cancelled::int = 1 as is_cancelled,
    diverted::int = 1 as is_diverted,
    cancellation_reason as cancellation_code,
    air_system_delay::numeric::int as air_system_delay_min,
    security_delay::numeric::int as security_delay_min,
    airline_delay::numeric::int as airline_delay_min,
    late_aircraft_delay::numeric::int as late_aircraft_delay_min,
    weather_delay::numeric::int as weather_delay_min
from {{ source('raw', 'flights') }}
