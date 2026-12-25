-- La somme des 5 causes doit être égale au retard à l'arrivée quand elles sont renseignées.
{{ config(severity='warn') }}
select flight_id
from {{ ref('fct_flights') }}
where airline_delay_min is not null
  and arrival_delay_min <> air_system_delay_min + security_delay_min + airline_delay_min
                          + late_aircraft_delay_min + weather_delay_min
