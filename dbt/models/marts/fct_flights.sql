-- Table de faits : une ligne par vol.
select
    f.flight_id,
    f.flight_date,
    f.airline_code,
    coalesce(o.airport_code, om.airport_code, 'UNK') as origin_code,
    coalesce(d.airport_code, dm.airport_code, 'UNK') as destination_code,
    (f.scheduled_departure_min / 60)::smallint as departure_hour,
    f.departure_delay_min::smallint as departure_delay_min,
    f.arrival_delay_min::smallint as arrival_delay_min,
    f.distance_miles::smallint as distance_miles,
    f.is_cancelled::int::smallint as is_cancelled,
    f.is_diverted::int::smallint as is_diverted,
    -- Définition officielle américaine : en retard = arrivée au moins 15 minutes après l'heure prévue.
    -- NULL si le vol est annulé ou dérouté (aucun retard à l'arrivée mesuré).
    (f.arrival_delay_min >= 15)::int::smallint as is_delayed,
    case f.cancellation_code
        when 'A' then 'Compagnie'
        when 'B' then 'Météo'
        when 'C' then 'Trafic aérien'
        when 'D' then 'Sécurité'
    end as cancellation_reason,
    f.air_system_delay_min::smallint as air_system_delay_min,
    f.security_delay_min::smallint as security_delay_min,
    f.airline_delay_min::smallint as airline_delay_min,
    f.late_aircraft_delay_min::smallint as late_aircraft_delay_min,
    f.weather_delay_min::smallint as weather_delay_min
from {{ ref('stg_flights') }} f
left join {{ ref('stg_airports') }} o on o.airport_code = f.origin_raw
left join {{ ref('stg_airports') }} d on d.airport_code = f.destination_raw
left join {{ ref('int_airport_id_map') }} om on om.airport_id = f.origin_raw
left join {{ ref('int_airport_id_map') }} dm on dm.airport_id = f.destination_raw
